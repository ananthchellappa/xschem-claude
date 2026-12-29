/* File: netlist.c
 *
 * This file is part of XSCHEM,
 * a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
 * simulation.
 * Copyright (C) 1998-2024 Stefan Frederik Schippers
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA
 */

#include "xschem.h"

static int for_netlist = 0;
static int netlist_lvs_ignore = 0;
/* issue 0230: the ERC double-print gate, hoisted from a local of
 * name_nodes_of_pins_labels_and_propagate() to file scope so signal_short() can read it.
 * Assigned once per prepare_netlist_structs() run at its single site below (search print_erc =),
 * inside the FIRST naming pass prepare_netlist_structs calls (:1776), i.e. before any
 * signal_short() call in the same run. Safe as hidden cross-call state on the same grounds
 * `startlevel` already is: netlisting is not interruptable. */
static int print_erc = 0;
/* issue 0230: `incr_hilight` cached per run instead of read per short. signal_short() owns no
 * loop of its own (six call sites inside the per-object naming walk), so it cannot hoist the
 * lookup the way traverse_node_hash() does at node_hash.c:200-202; upstream 0805802b already
 * removed one per-short Tcl call from this function for exactly this reason. Refreshed beside
 * netlist_lvs_ignore in prepare_netlist_structs(). */
static int erc_incr_hilight = 0;

/* issue 0498: the undo shield.
 *
 * Every hierarchy walk in this program (the five global_*_netlist drivers and hier_psprint)
 * restores the user's document by exactly ONE mechanism: its own xctx->push_undo() at the
 * top paired with xctx->pop_undo(2, 0) / xctx->pop_undo(4, 0) after the descent. That pair
 * is NOT editing undo -- it is the walk's save/restore. xctx->no_undo makes BOTH halves
 * silent no-ops (save.c push_undo()/pop_undo(), in_memory_undo.c mem_push_undo()/
 * mem_pop_undo()), so a caller that leaks `xschem set no_undo 1` -- and the shipped PDK
 * walks do leak it on any raise, see issue 0431 -- makes the walk descend and never come
 * back. Measured consequences: the top-level buffer is silently replaced by a sub-sheet
 * under the original cell's name (75 instances -> 13, rc=0, no warning), and when the
 * sub-sheet holds MORE instances than the top, the stored_flags restore loop reads past
 * its allocation and draw_hilight_net() dereferences xctx->sym[-1] -> SIGSEGV.
 *
 * So the walk shields its own pair: clear no_undo for the duration, restore the caller's
 * value on every exit path including the early error returns (invariant I6, spec
 * doc/claude/specs/op_annotation.md section 5). With no_undo already 0 -- every normal run --
 * both functions are assignments of the same value and no code path changes.
 */
int undo_shield_push(void)
{
  int saved = xctx->no_undo;
  xctx->no_undo = 0;
  return saved;
}

void undo_shield_pop(int saved)
{
  xctx->no_undo = saved;
}

/* issue 1916: a netlister calls push_undo() before it opens its file, and reads that step
 * back with pop_undo(4, 0) only at the end of a hierarchical run. On its two other ways out
 * the step stayed on the undo stack, and the user's first Undo afterwards changed nothing:
 * the return for a file that cannot be opened, and the end of a current-level run (`xschem
 * netlist -nohier`, Shift-N). undo_push_keep() before the push notes where the three
 * pointers stand; undo_push_drop() on those two ways out puts them back by hand, as
 * hier_instances() does (its note says why that is the whole of a push: the slot the
 * pointer stood on holds the sheet as it is, and the slots a redo reads are above it), so
 * the Redo history is the one from before the netlist too.
 * The tail only upwards: a push at the head of a full ring has overwritten the oldest slot.
 * Nothing moves when the push did not take (undo switched off for a current-level run). */
void undo_push_keep(int *ptr)
{
  ptr[0] = xctx->cur_undo_ptr;
  ptr[1] = xctx->head_undo_ptr;
  ptr[2] = xctx->tail_undo_ptr;
}

void undo_push_drop(const int *ptr)
{
  if(xctx->cur_undo_ptr != ptr[0] + 1) return;
  xctx->cur_undo_ptr = ptr[0];
  xctx->head_undo_ptr = ptr[1];
  if(xctx->tail_undo_ptr < ptr[2]) xctx->tail_undo_ptr = ptr[2];
}

static void instdelete(int n, int x, int y)
{
  Instentry *saveptr, **prevptr, *ptr;

  prevptr = &xctx->inst_spatial_table[x][y];
  ptr = *prevptr;
  while(ptr) {
    if(ptr->n == n) {
      saveptr = ptr->next;
      my_free(_ALLOC_ID_, &ptr);
      *prevptr = saveptr;
      return;
    }
    prevptr = &ptr->next;
    ptr = *prevptr;
  }
}

static void instinsert(int n, int x, int y)
{
  Instentry *ptr, *newptr;
  ptr=xctx->inst_spatial_table[x][y];
  newptr=my_malloc(_ALLOC_ID_, sizeof(Instentry));
  newptr->next=ptr;
  newptr->n=n;
  xctx->inst_spatial_table[x][y]=newptr;
  dbg(2, "instinsert(): inserting object %d at %d,%d\n",n,x,y);
}

static Instentry *delinstentry(Instentry *t)
{
  Instentry *tmp;
  while( t ) {
    tmp = t->next;
    my_free(_ALLOC_ID_, &t);
    t = tmp;
  }
  return NULL;
}

void del_inst_table(void)
{
  int i,j;

  for(i=0;i<NBOXES; ++i)
    for(j=0;j<NBOXES; ++j)
      xctx->inst_spatial_table[i][j] = delinstentry(xctx->inst_spatial_table[i][j]);
  xctx->prep_hash_inst=0;
  dbg(1, "del_inst_table(): cleared object hash table\n");
}

/* what:
 * 0, XINSERT : add to hash
 * 1, XDELETE : remove from hash
 */
void hash_inst(int what, int n) /* 20171203 insert object bbox in spatial hash table */
{
  int tmpi,tmpj, counti,countj,i,j;
  double tmpd;
  double x1, y1, x2, y2;
  int x1a, x2a, y1a, y2a;

  x1=xctx->inst[n].x1;
  x2=xctx->inst[n].x2;
  y1=xctx->inst[n].y1;
  y2=xctx->inst[n].y2;
  /* ordered bbox */
  if( x2 < x1) { tmpd=x2;x2=x1;x1=tmpd;}
  if( y2 < y1) { tmpd=y2;y2=y1;y1=tmpd;}

  /* calculate square 4 1st bbox point of object[k] */
  x1a=(int)floor(x1/BOXSIZE);
  y1a=(int)floor(y1/BOXSIZE);

  /* calculate square 4 2nd bbox point of object[k] */
  x2a=(int)floor(x2/BOXSIZE);
  y2a=(int)floor(y2/BOXSIZE);

  /*loop thru all squares that intersect bbox of object[k] */
  counti=0;
  for(i=x1a; i<=x2a && counti < NBOXES; ++i)
  {
   ++counti;
   tmpi=i%NBOXES; if(tmpi<0) tmpi+=NBOXES;
   countj=0;
   for(j=y1a; j<=y2a && countj < NBOXES; ++j)
   {
    ++countj;
    tmpj=j%NBOXES; if(tmpj<0) tmpj+=NBOXES;
    /* insert object_ptr[n] in region [tmpi, tmpj] */
    if(what == XINSERT) instinsert(n, tmpi, tmpj);
    else instdelete(n, tmpi, tmpj);
   }
  }
}

void hash_instances(void) /* 20171203 insert object bbox in spatial hash table */
{
 int n;

 if(xctx->prep_hash_inst) return;
 del_inst_table();
 for(n=0; n<xctx->instances; ++n) {
   hash_inst(XINSERT, n);
 }
 xctx->prep_hash_inst=1;
}


/* START HASH ALL OBJECTS */

static Objectentry *delobjectentry(Objectentry *t)
{
  Objectentry *tmp;
  while( t ) {
    tmp = t->next;
    my_free(_ALLOC_ID_, &t);
    t = tmp;
  }
  return NULL;
}

void del_object_table(void)
{
  int i,j;

  for(i=0;i<NBOXES; ++i)
    for(j=0;j<NBOXES; ++j)
      xctx->object_spatial_table[i][j] = delobjectentry(xctx->object_spatial_table[i][j]);
  xctx->prep_hash_object=0;
  xctx->n_hash_objects = 0;
  dbg(1, "del_object_table(): cleared object hash table\n");
}



static void objectdelete(int type, int n, int c, int x, int y)
{
  Objectentry *saveptr, **prevptr, *ptr;

  prevptr = &xctx->object_spatial_table[x][y];
  ptr = *prevptr;
  while(ptr) {
    if(ptr->n == n && ptr->type == type && ptr->c == c ) {
      saveptr = ptr->next;
      my_free(_ALLOC_ID_, &ptr);
      *prevptr = saveptr;
      return;
    }
    prevptr = &ptr->next;
    ptr = *prevptr;
  }
}

static void objectinsert(int type, int n, int c, int x, int y)
{
  Objectentry *ptr, *newptr;
  ptr=xctx->object_spatial_table[x][y];
  newptr=my_malloc(_ALLOC_ID_, sizeof(Instentry));
  newptr->next=ptr;
  newptr->type=type;
  newptr->n=n;
  newptr->c=c;
  xctx->object_spatial_table[x][y]=newptr;
  dbg(2, "objectnsert(): inserting object %d %d %d at %d,%d\n",type, n, c, x, y);
}

/* what:
 * 0, XINSERT : add to hash
 * 1, XDELETE : remove from hash
 */
void hash_object(int what, int type, int n, int c)
{
  int tmpi,tmpj, counti,countj,i,j;
  double tmpd;
  double x1, y1, x2, y2;
  int x1a, x2a, y1a, y2a;
  int skip = 0;
  char *estr = NULL;

  switch(type) {
    case ELEMENT:
      x1=xctx->inst[n].x1;
      x2=xctx->inst[n].x2;
      y1=xctx->inst[n].y1;
      y2=xctx->inst[n].y2;
      break;
    case xRECT:
      x1 = xctx->rect[c][n].x1;
      y1 = xctx->rect[c][n].y1;
      x2 = xctx->rect[c][n].x2;
      y2 = xctx->rect[c][n].y2;
      break;
    case WIRE:
      x1 = xctx->wire[n].x1;
      y1 = xctx->wire[n].y1;
      x2 = xctx->wire[n].x2;
      y2 = xctx->wire[n].y2;
      break;
    case LINE:
      x1 = xctx->line[c][n].x1;
      y1 = xctx->line[c][n].y1;
      x2 = xctx->line[c][n].x2;
      y2 = xctx->line[c][n].y2;
      break;
    case POLYGON:
      polygon_bbox(xctx->poly[c][n].x, xctx->poly[c][n].y, xctx->poly[c][n].points, &x1, &y1, &x2, &y2);
      break;
    case ARC:
      arc_bbox(xctx->arc[c][n].x, xctx->arc[c][n].y, xctx->arc[c][n].r,
              xctx->arc[c][n].a, xctx->arc[c][n].b, &x1, &y1, &x2, &y2);
      break;
    case xTEXT:
      estr = my_expand(get_text_floater(n), tclgetintvar("tabstop"));
      text_bbox(estr,
           xctx->text[n].xscale, xctx->text[n].yscale, xctx->text[n].rot, xctx->text[n].flip,
           xctx->text[n].hcenter, xctx->text[n].vcenter,
           xctx->text[n].x0, xctx->text[n].y0,
           &x1,&y1, &x2,&y2, &tmpi, &tmpd);
      my_free(_ALLOC_ID_, &estr);
      break;
    default:
      skip = 1;
      x1 = 0.0;
      y1 = 0.0;
      x2 = 0.0;
      y2 = 0.0;
      break;
  }
  if(skip) return;
  xctx->n_hash_objects++; /* total number of objects in spatial hash table */
  /* ordered bbox */
  if( x2 < x1) { tmpd=x2;x2=x1;x1=tmpd;}
  if( y2 < y1) { tmpd=y2;y2=y1;y1=tmpd;}

  /* calculate square 4 1st bbox point of object[k] */
  x1a=(int)floor(x1/BOXSIZE);
  y1a=(int)floor(y1/BOXSIZE);

  /* calculate square 4 2nd bbox point of object[k] */
  x2a=(int)floor(x2/BOXSIZE);
  y2a=(int)floor(y2/BOXSIZE);

  /*loop thru all squares that intersect bbox of object[k] */
  counti=0;
  for(i=x1a; i<=x2a && counti < NBOXES; ++i)
  {
   ++counti;
   tmpi=i%NBOXES; if(tmpi<0) tmpi+=NBOXES;
   countj=0;
   for(j=y1a; j<=y2a && countj < NBOXES; ++j)
   {
    ++countj;
    tmpj=j%NBOXES; if(tmpj<0) tmpj+=NBOXES;
    /* insert object_ptr[n] in region [tmpi, tmpj] */
    if(what == XINSERT) objectinsert(type, n, c, tmpi, tmpj);
    else objectdelete(type, n, c, tmpi, tmpj);
   }
  }
}

void hash_objects(void) /* 20171203 insert object bbox in spatial hash table */
{
  int n, c;

  if(xctx->prep_hash_object) return;
  del_object_table();
  for(n=0; n<xctx->instances; ++n) {
    hash_object(XINSERT, ELEMENT, n, 0);
  }
  for(n=0; n<xctx->wires; ++n) {
    hash_object(XINSERT, WIRE, n, 0);
  }
  for(n=0; n<xctx->texts; ++n) {
    hash_object(XINSERT, xTEXT, n, 0);
  }
  for(c=0;c<cadlayers; ++c)
  {
    for(n=0; n<xctx->rects[c]; n++) {
      hash_object(XINSERT, xRECT, n, c);
    }
    for(n=0; n<xctx->lines[c]; n++) {
      hash_object(XINSERT, LINE, n, c);
    }
    for(n=0; n<xctx->arcs[c]; n++) {
      hash_object(XINSERT, ARC, n, c);
    }
    for(n=0; n<xctx->polygons[c]; n++) {
      hash_object(XINSERT, POLYGON, n, c);
    }

  }
  xctx->prep_hash_object=1;
}

/* END HASH ALL OBJECTS */

static void instpindelete(int n,int pin, int x, int y)
{
  Instpinentry *saveptr, **prevptr, *ptr;

  prevptr = &xctx->instpin_spatial_table[x][y];
  ptr = *prevptr;
  while(ptr) {
    if(ptr->n == n && ptr->pin == pin) {
      saveptr = ptr->next;
      my_free(_ALLOC_ID_, &ptr);
      *prevptr = saveptr;
      return;
    }
    prevptr = &ptr->next;
    ptr = *prevptr;
  }
}

/*                                      --pin coordinates--  -square coord- */
static void instpininsert(int n,int pin, double x0, double y0, int x, int y)
{
 Instpinentry *ptr, *newptr;

 ptr=xctx->instpin_spatial_table[x][y];
 newptr=my_malloc(_ALLOC_ID_, sizeof(Instpinentry));
 newptr->next=ptr;
 newptr->n=n;
 newptr->x0=x0;
 newptr->y0=y0;
 newptr->pin=pin;
 xctx->instpin_spatial_table[x][y]=newptr;
 dbg(2, "instpininsert(): inserting inst %d at %d,%d\n",n,x,y);
}


static Instpinentry *delinstpinentry(Instpinentry *t)
{
  Instpinentry *tmp;

  while(t) {
    tmp = t->next;
    my_free(_ALLOC_ID_, &t);
    t = tmp;
  }
  return NULL;
}

static void del_inst_pin_table(void)
{
 int i,j;

 for(i=0;i<NBOXES; ++i)
  for(j=0;j<NBOXES; ++j)
   xctx->instpin_spatial_table[i][j] = delinstpinentry(xctx->instpin_spatial_table[i][j]);
}


static void wiredelete(int n, int x, int y)
{
  Wireentry *saveptr, **prevptr, *ptr;

  prevptr = &xctx->wire_spatial_table[x][y];
  ptr = *prevptr;
  while(ptr) {
    if(ptr->n == n) {
      saveptr = ptr->next;
      my_free(_ALLOC_ID_, &ptr);
      *prevptr = saveptr;
      return;
    }
    prevptr = &ptr->next;
    ptr = *prevptr;
  }
}

static void wireinsert(int n, int x, int y)
{
  Wireentry *ptr, *newptr;

  ptr=xctx->wire_spatial_table[x][y];
  newptr=my_malloc(_ALLOC_ID_, sizeof(Wireentry));
  newptr->next=ptr;
  newptr->n=n;
  xctx->wire_spatial_table[x][y]=newptr;
  dbg(2, "wireinsert(): inserting wire %d at %d,%d\n",n,x,y);
}

static Wireentry *delwireentry(Wireentry *t)
{
  Wireentry *tmp;

  while( t ) {
    tmp = t->next;
    my_free(_ALLOC_ID_, &t);
    t = tmp;
  }
  return NULL;
}

void del_wire_table(void)
{
 int i,j;

 for(i=0;i<NBOXES; ++i)
  for(j=0;j<NBOXES; ++j)
   xctx->wire_spatial_table[i][j] = delwireentry(xctx->wire_spatial_table[i][j]);
 xctx->prep_hash_wires=0;
}

void get_square(double x, double y, int *xx, int *yy)
{
 int xa, xb, ya, yb;

 xa=(int)floor(x/BOXSIZE) ;
 xb=xa % NBOXES; if(xb<0) xb+=NBOXES;
 ya=(int)floor(y/BOXSIZE) ;
 yb=ya % NBOXES; if(yb<0) yb+=NBOXES;

 *xx=xb;
 *yy=yb;
}

/* what:
 * 0, XINSERT : add to hash
 * 1, XDELETE : remove from hash
 *
 *                                 inst   pin */
static int hash_inst_pin(int what, int i, int j)
{
  int err = 0;
  xRect *rct;
  char *prop_ptr;
  double x0, y0, rx1, ry1;
  short rot, flip;
  int sqx, sqy;
  int rects;

  rects=(xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER] ;
  if(j>=rects)  /* generic pins */
  {
    rct=(xctx->inst[i].ptr+ xctx->sym)->rect[GENERICLAYER];
    x0=(rct[j-rects].x1+rct[j-rects].x2)/2;
    y0=(rct[j-rects].y1+rct[j-rects].y2)/2;
    prop_ptr = rct[j-rects].prop_ptr;
  }
  else
  {
    rct=(xctx->inst[i].ptr+ xctx->sym)->rect[PINLAYER];
    x0=(rct[j].x1+rct[j].x2)/2;
    y0=(rct[j].y1+rct[j].y2)/2;
    prop_ptr = rct[j].prop_ptr;
  }


  if(xctx->netlist_count && for_netlist && j<rects &&
     (!prop_ptr || !get_tok_value(prop_ptr, "name",0)[0] || !get_tok_value(prop_ptr, "dir",0)[0]) ) {
    char str[2048];
    my_snprintf(str, S(str), "Error: instance %s, symbol %s: missing all or name or dir attributes on pin "
        " %d\n"
        "attribute string:\n%s",
        xctx->inst[i].instname, xctx->inst[i].name, j, prop_ptr ? prop_ptr : "<NULL>");
    statusmsg(str,2);
    err |= 1;
    xctx->inst[i].color = -PINLAYER;
    xctx->hilight_nets=1;
  }
  rot=xctx->inst[i].rot;
  flip=xctx->inst[i].flip;
  ROTATION(rot, flip, 0.0,0.0,x0,y0,rx1,ry1);
  x0=xctx->inst[i].x0+rx1;
  y0=xctx->inst[i].y0+ry1;
  get_square(x0, y0, &sqx, &sqy);
  if( what == XINSERT ) instpininsert(i, j, x0, y0, sqx, sqy);
  else                 instpindelete(i, j, sqx, sqy);
  return err;
}

/* what:
 * 0, XINSERT : add to hash
 * 1, XDELETE : remove from hash
 */
void hash_wire(int what, int n, int incremental)
{
  int tmpi,tmpj, counti,countj,i,j;
  double tmpd;
  double x1, y1, x2, y2;
  int x1a, x2a, y1a, y2a;
  Wireentry *wptr;
  xWire * const wire = xctx->wire;
  if(skip_wire(n)) return;
  dbg(1, "hash_wire(): what=%d n=%d incremental=%d\n",  what, n, incremental);
  wire[n].end1 = wire[n].end2=-1;
  x1=wire[n].x1;
  x2=wire[n].x2;
  y1=wire[n].y1;
  y2=wire[n].y2;
  /* ordered bbox */
  if( x2 < x1) { tmpd=x2;x2=x1;x1=tmpd;}
  if( y2 < y1) { tmpd=y2;y2=y1;y1=tmpd;}

  /* calculate square 4 1st bbox point of wire[k] */
  x1a=(int)floor(x1/BOXSIZE) ;
  y1a=(int)floor(y1/BOXSIZE) ;

  /* calculate square 4 2nd bbox point of wire[k] */
  x2a=(int)floor(x2/BOXSIZE);
  y2a=(int)floor(y2/BOXSIZE);

  /*loop thru all squares that intersect bbox of wire[k] */
  counti=0;
  for(i=x1a; i<=x2a && counti < NBOXES; ++i)
  {
   ++counti;
   tmpi=i%NBOXES; if(tmpi<0) tmpi+=NBOXES;
   countj=0;
   for(j=y1a; j<=y2a && countj < NBOXES; ++j)
   {
    ++countj;
    tmpj=j%NBOXES; if(tmpj<0) tmpj+=NBOXES;
    /* insert wire[n] in region [tmpi, tmpj] */
    if(what==XINSERT) wireinsert(n, tmpi, tmpj);
    else  wiredelete(n, tmpi, tmpj);

    /* reset ends of all wires that *could* touch wire[n] */
    if(incremental) for(wptr = xctx->wire_spatial_table[tmpi][tmpj] ; wptr ; wptr = wptr->next) {
      wire[wptr->n].end1 = wire[wptr->n].end2 = -1;
    }
   }
  }
}

void hash_wires(void)
{
 int n;
 if(xctx->prep_hash_wires) return;
 del_wire_table();

 for(n=0; n<xctx->wires; ++n) hash_wire(XINSERT, n, 0);
 xctx->prep_hash_wires=1;
}

/* return 0 if library path of s matches any lib name in tcl variable $xschem_libs */
/* what:
 * 1: netlist exclude pattern
 * 2: hierarchical print exclude pattern
 * 4: hierarchical cell listing exclude pattern
 */
int check_lib(int what, const char *s)
{
 int range,i, found;
 char str[PATH_MAX + 512]; /* overflow safe 20161122 */

 found=0;
 if(what & 1) tcleval("llength $xschem_libs");
 if(what & 2) tcleval("llength $noprint_libs");
 if(what & 4) tcleval("llength $nolist_libs");
 range = atoi(tclresult());
 dbg(1, "check_lib(): s=%s, range=%d\n", s, range);

 for(i=0;i<range; ++i){
  if(what & 1 ) my_snprintf(str, S(str), "lindex $xschem_libs %d",i);
  if(what & 2 ) my_snprintf(str, S(str), "lindex $noprint_libs %d",i);
  if(what & 4 ) my_snprintf(str, S(str), "lindex $nolist_libs %d",i);
  tcleval(str);
  dbg(1, "check_lib(): %s -> %s\n", str, tclresult());
  my_snprintf(str, S(str), "regexp {%s} {%s}", tclresult(), s);
  dbg(1, "check_lib(): str=%s\n", str);
  tcleval(str);
  if( tclresult()[0] == '1') found=1;
 }
 if(found) return 0;
 else return 1;
}

void netlist_options(int i)
{
  const char * str;
  str = get_tok_value(xctx->inst[i].prop_ptr, "bus_replacement_char", 0);
  if(str[0] && str[1] && strlen(str) ==2) {
    bus_char[0] = str[0];
    bus_char[1] = str[1];
    /* tclsetvar("bus_replacement_char", str); */
  }
  /* fprintf(errfp, "netlist_options(): bus_char=%s\n", str); */

  str = get_tok_value(xctx->inst[i].prop_ptr, "lvs_ignore", 0);
  if(str[0]) {
    /* fprintf(errfp, "netlist_options(): prop_ptr=%s\n", xctx->inst[i].prop_ptr); */
    if(!strboolcmp(str, "true")) tclsetintvar("lvs_ignore", 1);
    else tclsetintvar("lvs_ignore", 0);
  }
  str = get_tok_value(xctx->inst[i].prop_ptr, "lvs_netlist", 0);
  if(str[0]) {
    /* fprintf(errfp, "netlist_options(): prop_ptr=%s\n", xctx->inst[i].prop_ptr); */
    if(!strboolcmp(str, "true")) {
      tclsetintvar("lvs_netlist", 1);
      my_strdup(_ALLOC_ID_, &xctx->format, "lvs_format");
    }
    else {
     tclsetintvar("lvs_netlist", 0);
     my_strdup(_ALLOC_ID_, &xctx->format, xctx->custom_format);
    }
  }

  str = get_tok_value(xctx->inst[i].prop_ptr, "top_is_subckt", 0);
  if(str[0]) {
    /* fprintf(errfp, "netlist_options(): prop_ptr=%s\n", xctx->inst[i].prop_ptr); */
    if(!strboolcmp(str, "true")) tclsetintvar("top_is_subckt", 1);
    else tclsetintvar("top_is_subckt", 0);
  }

  str = get_tok_value(xctx->inst[i].prop_ptr, "spiceprefix", 0);
  if(str[0]) {
    /* fprintf(errfp, "netlist_options(): prop_ptr=%s\n", xctx->inst[i].prop_ptr); */
    if(!strboolcmp(str, "false")) tclsetvar("spiceprefix", "0");
    else tclsetvar("spiceprefix", "1");
  }

  str = get_tok_value(xctx->inst[i].prop_ptr, "hiersep", 0);
  if(str[0]) {
    my_snprintf(xctx->hiersep, S(xctx->hiersep), "%s", str);
  }
}

void set_tcl_netlist_type(void)
{
    if(xctx->netlist_type == CAD_SPICE_NETLIST) {
      tclsetvar("netlist_type", "spice");
    }  else if(xctx->netlist_type == CAD_VERILOG_NETLIST) {
      tclsetvar("netlist_type", "verilog");
    } else if(xctx->netlist_type == CAD_VHDL_NETLIST) {
      tclsetvar("netlist_type", "vhdl");
    } else if(xctx->netlist_type == CAD_SPECTRE_NETLIST) {
      tclsetvar("netlist_type", "spectre");
    } else if(xctx->netlist_type == CAD_TEDAX_NETLIST) {
      tclsetvar("netlist_type", "tedax");
    } else if(xctx->netlist_type == CAD_SYMBOL_ATTRS) {
      tclsetvar("netlist_type", "symbol");
    } else {
      tclsetvar("netlist_type", "unknown");
    }
}

/* used only for debug */
#if 0
static void print_wires(void)
{
 int i,j;
 Wireentry *ptr;
 for(i=0;i<NBOXES; ++i) {
   for(j=0;j<NBOXES; ++j)
   {
    dbg(1, "print_wires(): %4d%4d :\n",i,j);
    ptr=xctx->wire_spatial_table[i][j];
    while(ptr)
    {
     dbg(1, "print_wires(): %6d\n", ptr->n);
     ptr=ptr->next;
    }
    dbg(1, "print_wires(): \n");
   }
 }
 ptr=xctx->wire_spatial_table[0][1];
 while(ptr)
 {
  select_wire(ptr->n,SELECTED, 1, 1);
  rebuild_selected_array();
  ptr=ptr->next;
 }
 draw();
}
#endif

/* store list of global nodes (global=1 set in symbol props) to be printed in netlist 28032003
 * what:
 *      0: print list of global nodes
 *      1: add entry
 *      4: add ground entry (it is also a global). for Spectre
 *      2: delete list only, no print
 *      3: look if node is a global
 * return value:
 * 1: global
 * 2: ground (and global)
 */
int record_global_node(int what, FILE *fp, const char *node)
{
 int i;

 if( what == 1 || what == 3 || what == 4) {
    if(!node) return 0;
    if(!strcmp(node, "0")) return 2;
    for(i = 0;i < xctx->max_globals; ++i) {
      if( !strcmp(node, xctx->globals[i] )) {
         if(xctx->global_type[i] == 1) return 2; /* node is a ground and global */
         else return 1; /* node is a global */
      }
    }
    if(what == 3) return 0; /* node is not a global */
    if(xctx->max_globals >= xctx->size_globals) {
       xctx->size_globals+=CADCHUNKALLOC;
       my_realloc(_ALLOC_ID_, &xctx->globals, xctx->size_globals*sizeof(char *) );
       my_realloc(_ALLOC_ID_, &xctx->global_type, xctx->size_globals*sizeof(int) );
    }
    xctx->globals[xctx->max_globals] = NULL;
    if(what == 4) xctx->global_type[xctx->max_globals] = 1; /* ground and global (for Spectre) */
    else xctx->global_type[xctx->max_globals] = 0; /* global */
    my_strdup(_ALLOC_ID_, &xctx->globals[xctx->max_globals], node);
    xctx->max_globals++;
 } else if(what == 0) {
    for(i = 0;i < xctx->max_globals; ++i) {
       if(xctx->netlist_type == CAD_SPICE_NETLIST) fprintf(fp, ".GLOBAL %s\n", xctx->globals[i]);
       if(xctx->netlist_type == CAD_SPECTRE_NETLIST) {
         if(xctx->global_type[i] == 1) fprintf(fp, "ground %s\n", xctx->globals[i]);
         else fprintf(fp, "global %s\n", xctx->globals[i]);
       }
       if(xctx->netlist_type == CAD_TEDAX_NETLIST) fprintf(fp, "__GLOBAL__ %s\n", xctx->globals[i]);
    }
 } else if(what == 2) {
    for(i=0;i<xctx->max_globals; ++i) {
       my_free(_ALLOC_ID_, &xctx->globals[i]);
    }
    my_free(_ALLOC_ID_, &xctx->globals);
    my_free(_ALLOC_ID_, &xctx->global_type);
    xctx->size_globals = xctx->max_globals=0;

 }
 return 0;
}

void get_inst_pin_coord(int i, int j, double *x, double *y)
{
  xRect *rct;
  int rects, rot, flip;
  double x0, y0, rx1, ry1;
  xInstance * const inst = xctx->inst;
  rects = (inst[i].ptr+ xctx->sym)->rects[PINLAYER];
  if(j < rects) {
    rct=(inst[i].ptr+ xctx->sym)->rect[PINLAYER];
    x0=(rct[j].x1+rct[j].x2)/2;
    y0=(rct[j].y1+rct[j].y2)/2;
    rot=inst[i].rot;
    flip=inst[i].flip;
    ROTATION(rot, flip, 0.0,0.0,x0,y0,rx1,ry1);
    *x=inst[i].x0+rx1;
    *y=inst[i].y0+ry1;
  } else {
    /* Out-of-range pin index. The (0,0) answer is silent and looks like a real coordinate: every
     * caller that then asks "is there copper here?" gets the answer for the WORLD ORIGIN, so a
     * symbol with fewer PINLAYER rects than the caller assumed reads as connected on any
     * schematic with a wire through (0,0). Callers must gate on rects[PINLAYER] themselves (the
     * flyline.c:80-83 pattern); this makes the ones that forgot findable.
     * See doc/claude/specs/wire_label_ride.md S0. */
    dbg(1, "get_inst_pin_coord(): pin %d out of range on instance %d (%s, %d PINLAYER pins) -- "
           "returning (0,0)\n", j, i, inst[i].instname ? inst[i].instname : "?", rects);
    *x = 0;
    *y = 0;
  }
}

/* Is `s` the engine's own auto-generated net name, i.e. exactly "#net" followed by at least
 * one digit? (issue 0156)
 *
 * '#' is the engine's PRIVATE marker for an auto-named net: set_unnamed_net() / set_unnamed_inst()
 * mint "#net<N>" via get_unnamed_node(1,...), and the netlisters strip the '#' again. But nothing
 * stops a user typing lab=#foo, nor a hand edit or a format converter putting an arbitrary '#'
 * name in a file -- and '#' names round-trip through disk (the shipped libraries carry thousands
 * of committed lab=#netN records). A bare `name[0]=='#'` test therefore does NOT mean "auto-named".
 *
 * Use this wherever the answer feeds atoi(name + 4): "#foo" + 4 lands on the NUL (or past it for a
 * shorter name) and "#12345" + 4 silently yields 45, corrupting an unrelated node's multiplicity.
 * Sites that merely STRIP the marker on the way to a netlist/display name are left alone -- they
 * are cosmetic and correct for any '#' name. */
int is_auto_net_name(const char *s)
{
  if(!s || s[0] != '#') return 0;
  if(strncmp(s, "#net", 4)) return 0;
  if(!isdigit((unsigned char)s[4])) return 0;   /* "#net" with no index is not an auto name */
  return 1;
}

/* what==0 -> initialize  */
/* what==1 -> get new node name, net##   */
/* what==2 -> update multiplicity   */
/* what==3 -> get node multiplicity */
int get_unnamed_node(int what, int mult,int node)
{
  dbg(2, "get_unnamed_node(): what=%d mult=%d node=%d\n", what, mult, node);
  if(what==0) { /* initialize unnamed node data structures */
    xctx->new_node=0;
    my_free(_ALLOC_ID_, &xctx->node_mult);
    xctx->node_mult_size=0;
    return 0;
  }
  else if(what==1) { /* get a new unique unnamed node */
    char tmp_str[30];
    do {
      ++xctx->new_node;
      my_snprintf(tmp_str, S(tmp_str), "net%d", xctx->new_node);
    /* JL avoid autonamed nets clash with user defined 'net#' names */
    } while (bus_node_hash_lookup(tmp_str, "", XLOOKUP, 0, "", "", "", "")!=NULL);
    if(xctx->new_node >= xctx->node_mult_size) { /* enlarge array and zero it */
      int oldsize = xctx->node_mult_size;
      xctx->node_mult_size = xctx->new_node + CADCHUNKALLOC;
      my_realloc(_ALLOC_ID_, &xctx->node_mult, sizeof(xctx->node_mult[0]) * xctx->node_mult_size );
      memset(xctx->node_mult + oldsize, 0, (xctx->node_mult_size - oldsize) * sizeof(xctx->node_mult[0]));
    }
    xctx->node_mult[xctx->new_node]=mult;
    return xctx->new_node;
  }
  /* Guard the node_mult[] accesses below (issue 0156). `node` is derived from a net NAME --
   * atoi(name + 4) at the call sites -- so it is user-reachable and completely unvalidated.
   * Two crashes came through here:
   *   - node_mult is NULL whenever what==1 has not run yet. prepare_netlist_structs() frees it
   *     (what==0) at its start and only refills it in name_unlabeled_nets(), which runs AFTER
   *     name_nodes_of_pins_labels_and_propagate() -- so a second label on a wire already named
   *     '#something' reached what==2 with node_mult == NULL. NULL deref.
   *   - a large well-formed name (lab=#net99999999) indexes far past node_mult_size in the
   *     vhdl/verilog declaration pass (node_hash.c, what==3). Out-of-bounds read.
   * Returning 0 is the existing "unknown multiplicity" answer -- an in-range but never-assigned
   * entry is 0 too (the array is zeroed on growth), and callers already treat mult<=1 as scalar. */
  else if(what>=2) {   /* what>=2 == every path below that indexes node_mult */
    if(!xctx->node_mult || node < 0 || node >= xctx->node_mult_size) {
      dbg(1, "get_unnamed_node(): what=%d: node %d out of range (size=%d, mult=%s) -- ignored\n",
             what, node, xctx->node_mult_size, xctx->node_mult ? "set" : "NULL");
      return 0;
    }
  }
  if(what==2) { /* update node multiplicity if given mult is lower */
    if(xctx->node_mult[node]==0) xctx->node_mult[node]=mult;
    else if(mult < xctx->node_mult[node]) xctx->node_mult[node]=mult;
    return 0;
  }
  else { /* what=3 , return node multiplicity */
    dbg(2, "get_unnamed_node(): returning mult=%d\n", xctx->node_mult[node]);
    return xctx->node_mult[node];
  }
}

static void name_generics()
{
  xRect *rct;
  double x0, y0;
  short rot = 0;
  short flip = 0;
  int sqx, sqy;
  double rx1,ry1;
  Instpinentry *iptr;
  int i,j, rects, generic_rects;
  char *type=NULL;
  char *sig_type=NULL;
  xInstance * const inst = xctx->inst;
  int const instances = xctx->instances;

  /* name generic pins from attached labels */
  dbg(2, "name_generics(): naming generics from attached labels\n");
  if(for_netlist) for (i=0;i<instances; ++i) { /* ... assign node fields on all (non label) instances */
    if(skip_instance(i, 0, netlist_lvs_ignore)) continue;
    my_strdup(_ALLOC_ID_, &type,(inst[i].ptr+ xctx->sym)->type);
    if(type && !IS_LABEL_OR_PIN(type) ) {
      if((generic_rects = (inst[i].ptr+ xctx->sym)->rects[GENERICLAYER]) > 0) {
        rects = (inst[i].ptr+ xctx->sym)->rects[PINLAYER];
        for (j=rects;j<rects+generic_rects; ++j) {
          if(!inst[i].node) continue;
          if(inst[i].node[j]) continue; /* already named node */
          rct=(inst[i].ptr+ xctx->sym)->rect[GENERICLAYER];
          x0=(rct[j-rects].x1+rct[j-rects].x2)/2;
          y0=(rct[j-rects].y1+rct[j-rects].y2)/2;
          rot=inst[i].rot;
          flip=inst[i].flip;
          ROTATION(rot, flip, 0.0,0.0,x0,y0,rx1,ry1);
          x0=inst[i].x0+rx1;
          y0=inst[i].y0+ry1;
          get_square(x0, y0, &sqx, &sqy);

          for(iptr=xctx->instpin_spatial_table[sqx][sqy]; iptr; iptr = iptr ->next) {
            int p = iptr->pin;
            int n = iptr->n;
            if(n == i) continue;
            if(!inst[n].node) continue;
            if((iptr->x0==x0) && (iptr->y0==y0)) {
              if((inst[n].ptr+ xctx->sym)->type && inst[n].node[p] != NULL &&
                 !strcmp((inst[n].ptr+ xctx->sym)->type, "label")) {
                dbg(2, "name_generics(): naming generic %s\n", inst[n].node[p]);
                my_strdup(_ALLOC_ID_,  &inst[i].node[j], get_tok_value(inst[n].prop_ptr,"value",0) );
                if(!for_netlist) {
                  my_strdup(_ALLOC_ID_, &sig_type,"");
                  bus_node_hash_lookup(inst[n].node[p],"", XINSERT, 1, sig_type,"", "","");
                } else {
                  my_strdup(_ALLOC_ID_, &sig_type,
                    get_tok_value(xctx->sym[inst[i].ptr].rect[GENERICLAYER][j-rects].prop_ptr, "sig_type", 0));
                  /* insert generic label in hash table as a port so it will not */
                  /* be declared as a signal in the vhdl netlist. this is a workaround */
                  /* that should be fixed 25092001 */
                  bus_node_hash_lookup(inst[n].node[p],
                    get_tok_value(xctx->sym[inst[i].ptr].rect[GENERICLAYER][j-rects].prop_ptr, "dir",0),
                    XINSERT, 1, sig_type,"", "","");
                }
              } /* end if(inst[iptr->n].node[iptr->pin] != NULL) */
            } /* end if( (iptr->x0==x0) && (iptr->y0==y0) ) */
          } /* end for(iptr=xctx->instpin_spatial_table[sqx][sqy]; iptr; iptr = iptr ->next) */
        } /* end for(j=0;j<rects; ++j) */
      } /* end if( rects=...>0) */
    } /* end if(type not a label nor pin)... */
  } /* end for(i...) */
  if(type) my_free(_ALLOC_ID_, &type);
}

static int signal_short( const char *tag, const char *n1, const char *n2)
{
 int err = 0;
 char str[2048];
 /* issue 0230: gate on print_erc, not on netlist_count.
  * `xctx->netlist_count &&` (upstream 590b6fb3, "better ERC messaging") was a stand-in for "this
  * is not the second, re-name-only pass over the reloaded top level". It over-fires as a
  * suppressor: netlist_count stays 0 for the WHOLE run whenever the hierarchy is not descended
  * -- `xschem netlist -nohier` (scheduler.c:8145) and the Shift-N current-level netlist
  * (callback.c:6561) -- so those two paths merged two differently-named nets and said nothing.
  * print_erc is the flag that actually means "first ERC-bearing pass" and it is already computed
  * for every run; it also carries the `&& for_netlist` term, so the prepare_netlist_structs(0)
  * callers (fluid engine, hilight) stay silent exactly as they do today.
  * The inner `if(!xctx->netlist_count)` below is LEFT ALONE deliberately: it now means "highlight
  * only on the top-level pass", which is what it was written for. Under the old outer gate the
  * two conditions were mutually exclusive and the highlight was unreachable dead code. */
 if( print_erc && n1 && n2 && strcmp( n1, n2) )
 {
   err |= 1;
   my_snprintf(str, S(str), "Error: %s shorted: %s - %s", tag, n1, n2);
   dbg(1, "signal_short(): signal_short: shorted: %s - %s", n1, n2);
   statusmsg(str,2);
   if(!xctx->netlist_count) {
      bus_hilight_hash_lookup(n1, xctx->hilight_color, XINSERT);
      if(erc_incr_hilight) incr_hilight_color();
      bus_hilight_hash_lookup(n2, xctx->hilight_color, XINSERT);
      if(erc_incr_hilight) incr_hilight_color();
   }
 }
 return err;
}

/* if pin or label has missing lab=... attribute get and set from attached nets */
static void set_lab_or_pin_inst_attr(int i, int j, const char *node)
{

  int port = 0;
  char *dir=NULL;
  char *sig_type=NULL;
  char *verilog_type=NULL;
  char *value=NULL;
  char *class=NULL;


  if(!node || !node[0]) return;
  if(node[0] == '#') {
    node++;
  }
  /* issue 1603: IS_LABEL_OR_PIN expands to four UNGUARDED strcmp() on `type` inside
   * xschem.h, so a pattern sweep for `strcmp(...type...)` cannot see this site at all.
   * `type` is NULL for a symbol whose global-attribute record is empty or absent.
   * All seven other uses of this macro in src/*.c write `type && IS_LABEL_OR_PIN(type)`;
   * this was the only one that did not. MEANING: a typeless symbol is neither a label nor
   * a pin, so it gets no lab= back-annotation -- the same answer the macro gives for any
   * other type. See the note on set_sym_flags() in actions.c: prepare_netlist_structs()
   * normalises NULL to "" before this runs, so this guard is defence in depth -- but it is
   * MEASURED defence, not style: with that normalisation flipped to my_strdup this is the
   * FIRST of two segfaults reached by an ordinary `xschem netlist`. */
  if(j == 0 && xctx->sym[xctx->inst[i].ptr].type &&
     IS_LABEL_OR_PIN(xctx->sym[xctx->inst[i].ptr].type)) {
    if(!xctx->inst[i].lab || !xctx->inst[i].lab[0]) {
      my_strdup(_ALLOC_ID_, &xctx->inst[i].prop_ptr, subst_token(xctx->inst[i].prop_ptr, "lab", node));
      set_inst_flags(&xctx->inst[i]);

      if(for_netlist) {
        /* issue 1603: DO NOT "fix" this strcmp. It is dominated by the guard above -- `type`
         * has already compared equal to one of label/ipin/opin/iopin to get here, so it
         * cannot be NULL. And a blanket guard would have to read `type ? strcmp(type,
         * "label") : 1`, i.e. "typeless => not a label => it IS a port", which is false. */
        if(strcmp(xctx->sym[xctx->inst[i].ptr].type,"label")) port = 1;
        my_strdup(_ALLOC_ID_, &sig_type,get_tok_value(xctx->inst[i].prop_ptr,"sig_type",0));
        my_strdup(_ALLOC_ID_, &verilog_type,get_tok_value(xctx->inst[i].prop_ptr,"verilog_type",0));
        my_strdup(_ALLOC_ID_, &value,get_tok_value(xctx->inst[i].prop_ptr,"value",0));
        my_strdup(_ALLOC_ID_, &class,get_tok_value(xctx->inst[i].prop_ptr,"class",0));
        my_strdup2(_ALLOC_ID_, &dir,
              get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][0].prop_ptr, "dir",0));
      }

      bus_node_hash_lookup(xctx->inst[i].node[0],    /* insert node in hash table */
         dir, XINSERT, port, sig_type, verilog_type, value, class);

      if(dir) my_free(_ALLOC_ID_, &dir);
      if(sig_type) my_free(_ALLOC_ID_, &sig_type);
      if(verilog_type) my_free(_ALLOC_ID_, &verilog_type);
      if(value) my_free(_ALLOC_ID_, &value);
      if(class) my_free(_ALLOC_ID_, &class);
    }
  }
}

static void set_inst_node(int i, int j, const char *node)
{
  xInstance * const inst = xctx->inst;
  int inst_mult;
  xRect *rect = (inst[i].ptr + xctx->sym)->rect[PINLAYER];
  int skip;

  if(!node || !node[0]) return;
  if(!inst[i].node) return;
  if(!inst[i].instname) return;
  dbg(1, "set_inst_node(): inst %s pin %d <-- %s\n", inst[i].instname, j, node);
  expandlabel(inst[i].instname, &inst_mult);
  my_strdup(_ALLOC_ID_,  &inst[i].node[j], node);
  skip = skip_instance(i, 1, netlist_lvs_ignore);
  if(!for_netlist || skip) {
    bus_node_hash_lookup(inst[i].node[j],"", XINSERT, 0,"","","","");
  } else {
    const char *dir = get_tok_value(rect[j].prop_ptr, "dir",0);
    bus_node_hash_lookup(inst[i].node[j], dir, XINSERT, 0,"","","","");
  }

  set_lab_or_pin_inst_attr(i, j, node);

  /* update multiplicity of unnamed node. STRICT test (issue 0156): only the engine's own
   * "#net<N>" carries an index at +4. A user-authored '#foo' used to land here too, and
   * atoi("#12345" + 4) == 45 would silently retune an unrelated node's multiplicity. */
  if(is_auto_net_name(inst[i].node[j])) {
    int pin_mult;
    expandlabel(get_tok_value(rect[j].prop_ptr, "name", 0), &pin_mult);
    get_unnamed_node(2, pin_mult * inst_mult, atoi((inst[i].node[j]) + 4));
  }
}

static int instcheck(int n, int p);

static int name_attached_inst_to_net(int k, int sqx, int sqy)
{
  int err = 0;
  xInstance * const inst = xctx->inst;
  xWire * const wire = xctx->wire;
  Instpinentry *iptr;
  for(iptr = xctx->instpin_spatial_table[sqx][sqy]; iptr; iptr = iptr->next) {
    int n = iptr->n;
    int p = iptr->pin;
    double x0 = iptr->x0;
    double y0 = iptr->y0;
    int rects=(inst[n].ptr+ xctx->sym)->rects[PINLAYER];
    if(p >= rects) continue; /* generic pins are handled in name_generics() */
    if(!inst[n].node) continue;
    if(touch(wire[k].x1, wire[k].y1, wire[k].x2, wire[k].y2, x0, y0)) {
      if(!inst[n].node[p]) {
        dbg(1, "name_attached_inst_to_net(): inst %s, pin %d <-- %s\n",
              inst[n].instname, p, wire[k].node ? wire[k].node : "<NULL>");
        set_inst_node(n, p, wire[k].node);
        err |= instcheck(n, p);
      } else {
        if(for_netlist>0) err |= signal_short("net to named instance pin", wire[k].node, inst[n].node[p]);
      }
    }
  }
  return err;
}

static int wirecheck(int k)    /* recursive routine */
{
  int err = 0;
  int tmpi, tmpj, counti, countj, i, j, touches, x1a, x2a, y1a, y2a;
  double x1, y1, x2, y2;
  Wireentry *wptr;
  xWire * const wire = xctx->wire;
  if(skip_wire(k)) return err;
  dbg(1, "wirecheck: %d\n", k);
  x1 = wire[k].x1; y1 = wire[k].y1;
  x2 = wire[k].x2; y2 = wire[k].y2;
  /* ordered bbox */
  RECTORDER(x1, y1, x2, y2);
  /* calculate square 4 1st bbox point of wire[k] */
  x1a = (int)floor(x1 / BOXSIZE);
  y1a = (int)floor(y1 / BOXSIZE);
  /* calculate square 4 2nd bbox point of wire[k] */
  x2a = (int)floor(x2 / BOXSIZE);
  y2a = (int)floor(y2 / BOXSIZE);
  /*loop thru all squares that intersect bbox of wire[k] */
  counti = 0;
  for(i = x1a; i <= x2a && counti < NBOXES; ++i) {
    ++counti;
    tmpi = i % NBOXES; if(tmpi < 0) tmpi += NBOXES;
    countj = 0;
    for(j = y1a; j <= y2a && countj < NBOXES; ++j) {
      ++countj;
      tmpj = j % NBOXES; if(tmpj < 0) tmpj += NBOXES;
      /*check if wire[k]  touches wires in square [tmpi, tmpj] */
      for(wptr = xctx->wire_spatial_table[tmpi][tmpj]; wptr; wptr = wptr->next) {
        int n = wptr->n;
        if(skip_wire(n)) continue;
        if(n == k) { /* itself */
          err |= name_attached_inst_to_net(k, tmpi, tmpj);
          continue;
        }
        touches =
          touch(wire[k].x1, wire[k].y1, wire[k].x2, wire[k].y2, wire[n].x1, wire[n].y1) ||
          touch(wire[k].x1, wire[k].y1, wire[k].x2, wire[k].y2, wire[n].x2, wire[n].y2) ||
          touch(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2, wire[k].x1, wire[k].y1) ||
          touch(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2, wire[k].x2, wire[k].y2);
        if( touches ) {
          if(!wire[n].node) {
            my_strdup(_ALLOC_ID_, &wire[n].node, wire[k].node);
            my_strdup(_ALLOC_ID_, &wire[n].prop_ptr, subst_token(wire[n].prop_ptr, "lab", wire[n].node));
            err |= name_attached_inst_to_net(n, tmpi, tmpj);
            err |= wirecheck(n); /* recursive check */
          } else {
            if(for_netlist>0) err |= signal_short("Net to net", wire[n].node, wire[k].node);
          }
        }
      }
    }
  }
  return err;
}

static int name_attached_nets(double x0, double y0, int sqx, int sqy, const char *node)
{
  int err = 0;
  xWire * const wire = xctx->wire;
  Wireentry *wptr;
  for(wptr = xctx->wire_spatial_table[sqx][sqy]; wptr; wptr = wptr->next) {
    int n = wptr->n;
    if(skip_wire(n)) continue;
    if(touch(wire[n].x1, wire[n].y1, wire[n].x2, wire[n].y2, x0,y0)) {
      if(!wire[n].node) {
        my_strdup(_ALLOC_ID_,  &wire[n].node, node);
        my_strdup(_ALLOC_ID_, &wire[n].prop_ptr, subst_token(wire[n].prop_ptr, "lab", wire[n].node));
        err |= wirecheck(n);
      } else {
        if(for_netlist>0) err |= signal_short("Net", wire[n].node, node);
      }
    }
  }
  return err;
}

static int name_attached_inst(int i, double x0, double y0, int sqx, int sqy, const char *node)
{
  int err = 0;
  xInstance * const inst = xctx->inst;
  Instpinentry *iptr;
  for(iptr = xctx->instpin_spatial_table[sqx][sqy]; iptr; iptr = iptr->next) {
    int n = iptr->n;
    int p = iptr->pin;
    int rects=(inst[n].ptr+ xctx->sym)->rects[PINLAYER];
    if(i == n) continue; /* itself -> skip */
    if(p >= rects) continue; /* generic pins are handled in name_generics() */
    if(!inst[n].node) continue;
    if(iptr->x0 == x0 && iptr->y0 == y0 ) {
      if(!inst[n].node[p]) {
        set_inst_node(n, p, node);
        err |= instcheck(n, p);
      } else {
        if(for_netlist>0) err |= signal_short("Instance pin", inst[n].node[p], node);
      }
    }
  }
  return err;
}

int shorted_instance(int i, int lvs_ignore)
{
  xInstance * const inst = xctx->inst;
  xSymbol * const sym = xctx->sym;
  int shorted = 0;

  if(inst[i].ptr < 0) shorted = 0;
  else if(lvs_ignore) {
    if((inst[i].flags & LVS_IGNORE_SHORT) || (sym[inst[i].ptr].flags & LVS_IGNORE_SHORT) ) shorted = 1;
  }
  if(xctx->netlist_type == CAD_SPICE_NETLIST) {
    if((inst[i].flags & SPICE_SHORT) || (sym[inst[i].ptr].flags & SPICE_SHORT) ) shorted = 1;
  } else if(xctx->netlist_type == CAD_VERILOG_NETLIST) {
    if((inst[i].flags & VERILOG_SHORT) || (sym[inst[i].ptr].flags & VERILOG_SHORT) ) shorted = 1;
  } else if(xctx->netlist_type == CAD_SPECTRE_NETLIST) {
    if((inst[i].flags & SPECTRE_SHORT) || (sym[inst[i].ptr].flags & SPECTRE_SHORT) ) shorted = 1;
  } else if(xctx->netlist_type == CAD_VHDL_NETLIST) {
    if((inst[i].flags & VHDL_SHORT) || (sym[inst[i].ptr].flags & VHDL_SHORT) ) shorted = 1;
  } else if(xctx->netlist_type == CAD_TEDAX_NETLIST)
    if((inst[i].flags & TEDAX_SHORT) || (sym[inst[i].ptr].flags & TEDAX_SHORT) ) shorted = 1;

  return shorted;
}

static int skip_wire2(int i, int lvs_ignore, int mask)
{ 
  int skip = 0;
  if(xctx->wire[i].flags & mask) skip = 1;
  else if(lvs_ignore && (xctx->wire[i].flags & LVS_IGNORE)) skip = 1;
  return skip;
} 

int skip_wire(int i)
{ 
  int skip = 0;
  if(xctx->netlist_type == CAD_SPICE_NETLIST)
      skip =  skip_wire2(i, netlist_lvs_ignore, SPICE_IGNORE);
  else if(xctx->netlist_type == CAD_VERILOG_NETLIST)
      skip =  skip_wire2(i, netlist_lvs_ignore, VERILOG_IGNORE);
  else if(xctx->netlist_type == CAD_SPECTRE_NETLIST)
      skip =  skip_wire2(i, netlist_lvs_ignore, SPECTRE_IGNORE);
  else if(xctx->netlist_type == CAD_VHDL_NETLIST)
      skip =  skip_wire2(i, netlist_lvs_ignore, VHDL_IGNORE);
  else if(xctx->netlist_type == CAD_TEDAX_NETLIST)
      skip =  skip_wire2(i, netlist_lvs_ignore, TEDAX_IGNORE);
  else skip = 0;

  dbg(1, "skip_wire(): wire %d skip=%d\n", i, skip);
  return skip;
}   

static int skip_instance2(int i, int lvs_ignore, int mask)
{
  int skip = 0;
  if(xctx->inst[i].flags & mask) skip = 1;
  else if(xctx->sym[xctx->inst[i].ptr].flags & mask) skip = 1;
  else if(lvs_ignore && (xctx->inst[i].flags & LVS_IGNORE)) skip = 1;
  else if(lvs_ignore && (xctx->sym[xctx->inst[i].ptr].flags & LVS_IGNORE)) skip = 1;
  return skip;
}

int skip_instance(int i, int skip_short, int lvs_ignore)
{
  int skip = 0;
  if(xctx->inst[i].ptr < 0) skip = 1;
  else if(xctx->netlist_type == CAD_SPICE_NETLIST)
      skip =  skip_instance2(i, lvs_ignore, (skip_short ? SPICE_SHORT : 0) | SPICE_IGNORE);
  else if(xctx->netlist_type == CAD_VERILOG_NETLIST)
      skip =  skip_instance2(i, lvs_ignore, (skip_short ? VERILOG_SHORT : 0) | VERILOG_IGNORE);
  else if(xctx->netlist_type == CAD_SPECTRE_NETLIST)
      skip =  skip_instance2(i, lvs_ignore, (skip_short ? SPECTRE_SHORT : 0) | SPECTRE_IGNORE);
  else if(xctx->netlist_type == CAD_VHDL_NETLIST)
      skip =  skip_instance2(i, lvs_ignore, (skip_short ? VHDL_SHORT : 0) | VHDL_IGNORE);
  else if(xctx->netlist_type == CAD_TEDAX_NETLIST)
      skip =  skip_instance2(i, lvs_ignore, (skip_short ? TEDAX_SHORT : 0) | TEDAX_IGNORE);
  else skip = 0;

  dbg(1, "skip_instance(): instance %d skip=%d\n", i, skip);
  return skip;
}


/* what:
 * Determine if given "ninst" instance has pass-through pins
 * 0: initialize
 * 1: query
 * 2: cleanup
 */
static int find_pass_through_symbols(int what, int ninst)
{
  int i, j, k;
  xInstance * const inst = xctx->inst;
  int const instances = xctx->instances;
  Int_hashtable table = {NULL, 0};
  static int *pt_symbol = NULL; /* pass-through symbols, symbols with duplicated ports */
  int *symtable = NULL;

  if(what == 0 ) { /* initialize */
    pt_symbol = my_calloc(_ALLOC_ID_, xctx->symbols, sizeof(int));
    symtable = my_calloc(_ALLOC_ID_,  xctx->symbols, sizeof(int));
    for(i = 0; i < instances; ++i) {
      k = inst[i].ptr;
      if( k < 0 || symtable[k] ) continue;
      symtable[k] =1;
      int_hash_init(&table, 37);
      for(j = 0; j < xctx->sym[k].rects[PINLAYER]; ++j) {
        const char *pin_name = get_tok_value(xctx->sym[k].rect[PINLAYER][j].prop_ptr, "name", 0);
        if(int_hash_lookup(&table, pin_name, j, XINSERT_NOREPLACE)) {
          dbg(1, "   pass thru symbol found\n");
          pt_symbol[k] = 1;
        }
      }
      int_hash_free(&table);
      if(pt_symbol[k]) dbg(1, "duplicated pins: %s\n", xctx->sym[k].name);
    }
    my_free(_ALLOC_ID_, &symtable);
  } else if(what ==1) { /* query */
    k = inst[ninst].ptr;
    if(k >=0 && pt_symbol[k]) return 1;
    return 0;
  } else if(what ==2) { /* cleanup */
    my_free(_ALLOC_ID_, &pt_symbol);
  }
  return -1;
}

/*
 * Given an instance pin (inst n, pin p) propagate electrical information through
 * other pins with identical "name" attribute (pass-through symbols)
 */
static int instcheck(int n, int p)
{
  int err = 0;
  xInstance * const inst = xctx->inst;
  xSymbol * const sym = xctx->sym;
  int j, sqx, sqy;
  double x0, y0;
  /* ISSUE 1613: `k` is declared FIRST, and the two initialisers below are guarded by it,
   * because this function used to dereference xctx->sym[inst[n].ptr] three times here and
   * then test `k >= 0` five times a few lines down -- once per netlist back end. The
   * function was stating in its own body that ptr may be negative while assuming here that
   * it cannot be, and only the guarded half can be right: `k >= 0` is dead weight otherwise.
   *
   * The `k < 0` values are chosen to PRESERVE BEHAVIOUR, not to bail out: an unlinked symbol
   * has no pins and is not a bus tap, and the five back-end tests below deliberately let
   * `k < 0` fall through as "not ignored". An early return here would skip them instead.
   *
   * LATENT, and deliberately fixed anyway. match_symbol() (token.c) never returns -1 -- it
   * loads systemlib/missing.sym, giving a valid placeholder with rects[PINLAYER] == 0 --
   * link_symbols_to_instances() dereferences the same expression unguarded right after
   * assigning it, ptr == -1 lives only inside windows no user action can interrupt, and this
   * site is reached only through instpin_spatial_table, whose sole writer hash_inst_pin() has
   * one caller, the guarded reset_node_data_and_rehash(). ⚠ Sibling sites in this class are
   * still unguarded -- name_attached_inst_to_net() and name_attached_inst() in this file, and
   * break_wires_at_pins() in check.c, while break_wires_at_attach_points() in that same file
   * guards the identical expression. Per issue 1611's lesson (two sibling loops there needed
   * OPPOSITE index spellings and a pattern fix would have broken one), that family is NOT to
   * be resolved by pattern. See doc/claude/issues/1613-*.md */
  int k = inst[n].ptr;
  int rects = (k >= 0) ? xctx->sym[k].rects[PINLAYER] : 0;
  /* issue 1603: a declaration initialiser, so it runs before every early return in this
   * function. `type` is NULL for a symbol whose global-attribute record is empty or absent
   * (`K {}`, or no G/K record), and a typeless symbol is not a bus tap -- short-circuit to
   * false. Second of the two segfaults reached with set_sym_flags()'s normalisation flipped
   * (see the note there in actions.c). */
  int bus_tap = (k >= 0) && xctx->sym[k].type &&
                !strcmp(xctx->sym[k].type, "bus_tap");
  int shorted_inst = shorted_instance(n, netlist_lvs_ignore);

  if(!inst[n].node) return 0;

  if( xctx->netlist_type == CAD_VERILOG_NETLIST &&
       ((inst[n].flags & VERILOG_IGNORE) ||
       (k >= 0 && (sym[k].flags & VERILOG_IGNORE))) ) return 0;

  if( xctx->netlist_type == CAD_SPECTRE_NETLIST &&
       ((inst[n].flags & SPECTRE_IGNORE) ||
       (k >= 0 && (sym[k].flags & SPECTRE_IGNORE))) ) return 0;

  if( xctx->netlist_type == CAD_SPICE_NETLIST &&
       ((inst[n].flags & SPICE_IGNORE) ||
       (k >= 0 && (sym[k].flags & SPICE_IGNORE))) ) return 0;

  if( xctx->netlist_type == CAD_VHDL_NETLIST &&
       ((inst[n].flags & VHDL_IGNORE) ||
       (k >= 0 &&(sym[k].flags & VHDL_IGNORE))) ) return 0;

  if( xctx->netlist_type == CAD_TEDAX_NETLIST &&
       ((inst[n].flags & TEDAX_IGNORE) ||
       (k >= 0 && (sym[k].flags & TEDAX_IGNORE))) ) return 0;

  if( netlist_lvs_ignore &&
       ((inst[n].flags & LVS_IGNORE_OPEN) ||
       (k >= 0 && (sym[k].flags & LVS_IGNORE_OPEN))) ) return 0;

  /* process bus taps : type = bus_tap
   * node 1 connects to bus (DATA[15:0]) , node 0 is the tap ([2:0]) */
  if(rects > 1 && bus_tap && p == 1) {
    char *node_base_name = NULL;
    const char *tap;
    if(inst[n].node && inst[n].node[0] && inst[n].node[0][0] == '#') {
      my_free(_ALLOC_ID_, &inst[n].node[0]); /* bus tap forces net name on pin 0 (the tap) */
    }                                        /* delete any previously set unnamed net */
    if(!inst[n].node[0]) { /* still unnamed */
      /* tap = get_tok_value(inst[n].prop_ptr, "lab", 0); */
      tap = inst[n].lab;
      /* Check if this is a bus slice and must be appended to bus base name */
      if(tap[0] == '[' || isonlydigit(tap)) {
        /* find bus basename, from beginning or first character after ',' and ' ' */
        char *nptr = strchr(inst[n].node[p], '[');
        if(nptr) {
           while(nptr > inst[n].node[p]) {
             nptr--;
             if(*nptr == ',') {
               while(*(++nptr) ==' ');
               break;
             }
           }
        } else {
          nptr = inst[n].node[p];
        }
        node_base_name = my_malloc(_ALLOC_ID_, strlen(inst[n].node[p]) + 1);
        sscanf(nptr, "%[^[]", node_base_name);
        my_strcat(_ALLOC_ID_, &node_base_name, tap);
      }
      else {
        my_strdup2(_ALLOC_ID_, &node_base_name, tap);
      }
      set_inst_node(n, 0, node_base_name);
      get_inst_pin_coord(n, 0, &x0, &y0);
      get_square(x0, y0, &sqx, &sqy);
      err |= name_attached_nets(x0, y0, sqx, sqy, inst[n].node[0]);
      err |= name_attached_inst(n, x0, y0, sqx, sqy, inst[n].node[0]);
    } else {
      if(for_netlist>0) err |= signal_short("Bus tap", inst[n].node[p], inst[n].node[0]);
    }
    dbg(1, "instcheck: bus tap node: p=%d, %s, tap=%s\n", p, inst[n].node[p], inst[n].node[0]);
    my_free(_ALLOC_ID_, &node_base_name);
  }


  /* should process only symbols with pass-through pins */
  else if(shorted_inst || find_pass_through_symbols(1, n)) {
    int k = inst[n].ptr;
    char *pin_name = NULL;
    my_strdup(_ALLOC_ID_, &pin_name, get_tok_value(xctx->sym[k].rect[PINLAYER][p].prop_ptr, "name", 0));
    if(p >= rects) return 1;
    for(j = 0; j < rects; ++j) {
      const char *other_pin;
      if(j == p) continue;
      if(shorted_inst) {
        other_pin = get_tok_value(xctx->sym[k].rect[PINLAYER][p].prop_ptr, "name", 0);
      } else {
        other_pin = get_tok_value(xctx->sym[k].rect[PINLAYER][j].prop_ptr, "name", 0);
      }
      /* ISSUE 2392: A PIN WITH NO NAME HAS NO TWIN. my_strdup() frees its destination for an
       * empty source, so `pin_name` is NULL for a pin rectangle that carries no name=, and
       * strcmp() was handed that NULL: the program ended with signal 11 at the first net
       * extraction after a wire came to touch such a pin, on any symbol that holds two of
       * them (find_pass_through_symbols() counts two empty names as one name twice) and on
       * any shorted instance. That is how a connected move ended the program on the sheets
       * of xschem_library/viewdraw_import: their symbols draw each pin as a bare box on the
       * pin layer beside the named one, a wire stretched along its own line has no length
       * at the moved pin until the move's end drops it (place_moved_wire(), move.c), and
       * touch() (clip.c) takes such a wire to touch every pin of its row.
       * Two pins are the two ends of one pass-through only where both carry the SAME name
       * that somebody wrote; a box with no name passes its net to nothing, so three bare
       * boxes on a transistor's drain, gate and source stay three nets. A shorted instance
       * joins every pin, named or not: there the name was never the test (the line above
       * reads the name of pin `p` itself).
       * See doc/claude/issues/2392-a-pin-with-no-name-ended-the-program.md */
      if(shorted_inst || (pin_name && !strcmp(other_pin, pin_name))) {
        dbg(1, "instcheck: inst %s pin %s(%d) <--> pin %s(%d)\n", inst[n].instname,
            pin_name ? pin_name : "", p, other_pin, j);
        dbg(1, "instcheck: node: %s\n", inst[n].node[p]);
        if(!inst[n].node[j]) {
          set_inst_node(n, j, inst[n].node[p]);
          get_inst_pin_coord(n, j, &x0, &y0);
          get_square(x0, y0, &sqx, &sqy);
          err |= name_attached_nets(x0, y0, sqx, sqy, inst[n].node[j]);
          err |= name_attached_inst(n, x0, y0, sqx, sqy, inst[n].node[j]);
        } else {
          if(for_netlist>0) err |= signal_short("Pass_through symbol", inst[n].node[p], inst[n].node[j]);
        }
      }
    }
    my_free(_ALLOC_ID_, &pin_name);
  }
  return err;
}

/* starting from labels, ipins, opins, iopins propagate electrical
 * nodes to attached nets and instances
 */
static int name_nodes_of_pins_labels_and_propagate()
{
  int err = 0;
  int i, sqx, sqy;
  double x0, y0;
  int port;
  char *dir=NULL;
  char *type=NULL;
  char *sig_type=NULL;
  char *verilog_type=NULL;
  char *value=NULL;
  char *class=NULL;
  char *global_node=NULL;
  xInstance * const inst = xctx->inst;
  int const instances = xctx->instances;
  static int startlevel = 0; /* safe to keep even with multiple schematic windows, netlist is not interruptable */

  if(xctx->netlist_count == 0 ) startlevel = xctx->currsch;
  dbg(2, "name_nodes_of_pins_labels_and_propagate(): naming pins from attrs\n");
  /* print_erc is 1 the first time prepare_netlist_structs() is called on top level while
   * doing the netlist, when netlist of sub blocks is completed and toplevel is reloaded
   * a second prepare_netlist_structs() is called to name unnamed nets, in this second call
   * print_erc must be set to 0 to avoid double erc printing
   */
  print_erc =  (xctx->netlist_count == 0 || startlevel < xctx->currsch) && for_netlist;
  for (i=0;i<instances; ++i) {
    /* name ipin opin label node fields from prop_ptr attributes */
    if(skip_instance(i, 0, netlist_lvs_ignore)) continue;
    my_strdup(_ALLOC_ID_, &type,(inst[i].ptr+ xctx->sym)->type);
    if(print_erc && (!inst[i].instname || !inst[i].instname[0]) &&
      !get_tok_value(xctx->sym[inst[i].ptr].templ, "name", 0)[0]
        ) {
      char str[2048];
      if(  type &&  /* list of devices that do not have a name= in template attribute */
           strcmp(type, "package") &&
           strcmp(type, "port_attributes") &&
           strcmp(type, "architecture") &&
           strcmp(type, "arch_declarations") &&
           strcmp(type, "attributes") &&
           strcmp(type, "netlist_options") &&
           strcmp(type, "use")) {
        my_snprintf(str, S(str), "Warning: instance: %s (%s): no name attribute set",
          inst[i].instname, inst[i].name);
        statusmsg(str,2);
        inst[i].color = -PINLAYER;
        xctx->hilight_nets=1;
      }
    }
    if(print_erc && (!type || !type[0]) ) {
      char str[2048];
      my_snprintf(str, S(str), "Warning: Symbol: %s: no type attribute set", inst[i].name);
      statusmsg(str,2);
      inst[i].color = -PINLAYER;
      xctx->hilight_nets=1;
    }
    if(type && inst[i].node && IS_LABEL_OR_PIN(type) ) { /* instance must have a pin! */
      port=0;
      my_strdup2(_ALLOC_ID_, &dir, "");
      if(strcmp(type,"label")) {  /* instance is a port (not a label) */
        port=1;
        /* 20071204 only define a dir property if instance is not a label */
        /* The enclosing guard tests inst[i].node, which reset_node_data_and_rehash()
         * (netlist.c:1636-1640) allocates when rects[PINLAYER] + rects[GENERICLAYER] > 0.
         * A pin-type symbol carrying ONLY generic rects therefore has a node array but no
         * rect[PINLAYER] at all, and rect[PINLAYER][0] is an unconditional deref of a NULL
         * array -- a hard SIGSEGV on `xschem list_nets` / netlist. `dir` is already "" from
         * the my_strdup2 above, which is what a pin with no pin rect should report.
         * See doc/claude/issues/0181-pin-symbol-no-pinlayer-rect-null-deref.md */
        if(for_netlist && xctx->sym[inst[i].ptr].rects[PINLAYER] > 0)
          my_strdup2(_ALLOC_ID_, &dir,
              get_tok_value(xctx->sym[inst[i].ptr].rect[PINLAYER][0].prop_ptr, "dir",0));
      }
      else {
        /* handle global nodes (global=1 set as symbol property) 28032003 */
        my_strdup(_ALLOC_ID_, &global_node,get_tok_value(inst[i].prop_ptr,"global",0));
        if(!xctx->tok_size) {
          my_strdup(_ALLOC_ID_, &global_node,get_tok_value(xctx->sym[inst[i].ptr].prop_ptr,"global",0));
        }
        /*20071204 if instance is a label dont define a dir property for more precise erc checking */
      }
      /* obtain ipin/opin/label signal type (default: std_logic) */
      if(for_netlist) {
        my_strdup(_ALLOC_ID_, &sig_type,get_tok_value(inst[i].prop_ptr,"sig_type",0));
        my_strdup(_ALLOC_ID_, &verilog_type,get_tok_value(inst[i].prop_ptr,"verilog_type",0));
        my_strdup(_ALLOC_ID_, &value,get_tok_value(inst[i].prop_ptr,"value",0));
        my_strdup(_ALLOC_ID_, &class,get_tok_value(inst[i].prop_ptr,"class",0));
      }


      my_strdup(_ALLOC_ID_, &inst[i].node[0], inst[i].lab);

      /* '#' is reserved for the engine's auto names (issue 0156). A user-authored '#' label
       * collides with that private namespace: it is excluded from fly-lines (rule A6), it is
       * read as "regenerable" by the fluid-editing label guards, and its '#' is stripped on the
       * way to the netlist, so it can silently alias a different net. Warn once per schematic,
       * on the same print_erc gate and in the same style as the other checks in this loop. */
      if(print_erc && inst[i].node[0] && inst[i].node[0][0] == '#' &&
         !is_auto_net_name(inst[i].node[0])) {
        char str[2048];
        my_snprintf(str, S(str),
          "Warning: instance: %s: net name '%s' starts with '#', which is reserved for "
          "auto-named nets", inst[i].instname ? inst[i].instname : "?", inst[i].node[0]);
        statusmsg(str,2);
        inst[i].color = -PINLAYER;
        xctx->hilight_nets=1;
      }

      /* A label whose expansion COLLAPSES to nothing -- a re-multiplied zero-multiplicity
       * list ("2*(0*a)", "0*a*2") or a bus range with a zero/negative repetition count
       * ("a[3:0:1:0]", "a[3:0:1:-1]") -- used to segfault expandlabel(). It now falls back
       * to the original label text with multiplicity -1 (parselabel.l:150-153), which is
       * silent: the node the label was meant to name simply never appears. Warn once per
       * schematic, on the same print_erc gate and in the same style as the checks above.
       * expandlabel_collapsed (parselabel.l) is set ONLY by the new guards, never by the
       * long-standing harmless forms ("0*a", "a*0", "0*a,b", "(a,b)*0"), so schematics that
       * work today are not nagged. See doc/claude/issues/
       * 0182-expandlabel-zero-negative-multiplicity-crash.md */
      if(print_erc && inst[i].node[0]) {
        int collapse_mult;
        expandlabel(inst[i].node[0], &collapse_mult);
        if(expandlabel_collapsed) {
          char str[2048];
          my_snprintf(str, S(str),
            "Warning: instance: %s: net name '%s' has a zero-width sub-expression and "
            "expands to nothing; it names no node",
            inst[i].instname ? inst[i].instname : "?", inst[i].node[0]);
          statusmsg(str,2);
          inst[i].color = -PINLAYER;
          xctx->hilight_nets=1;
        }
      }

      /* do not assign node if pin/label has no 'lab' attribute */
      #if 0
      if(!(inst[i].node[0])) {
        my_strdup(_ALLOC_ID_, &inst[i].node[0], get_tok_value(xctx->sym[inst[i].ptr].templ, "lab",0));
        dbg(1, "name_nodes_of_pins_labels_and_propagate(): no lab attr on instance, pick from symbol: %s\n",
                inst[i].node[0]);
      }
      #endif

      if(inst[i].node[0]) {
        /* handle global nodes (global=1 set as symbol property) 28032003 */
        if(!strcmp(type,"label") && global_node) {
          if( !strcmp(global_node, "ground")) {
            dbg(1, "name_nodes_of_pins_labels_and_propagate(): ground node: %s\n",inst[i].node[0]);
            record_global_node(4,NULL, inst[i].node[0]);
          }
          else if( !strboolcmp(global_node, "true")) {
            dbg(1, "name_nodes_of_pins_labels_and_propagate(): global node: %s\n",inst[i].node[0]);
            record_global_node(1,NULL, inst[i].node[0]);
          }
        }

        /* do not count multiple labels/pins with same name */
        bus_node_hash_lookup(inst[i].node[0],    /* insert node in hash table */
           dir, XINSERT, port, sig_type, verilog_type, value, class);

        get_inst_pin_coord(i, 0, &x0, &y0);
        get_square(x0, y0, &sqx, &sqy);
        /* name nets that touch ioin opin alias instances */
        err |= name_attached_nets(x0, y0, sqx, sqy, inst[i].node[0]);
        /* name instances that touch ioin opin alias instances */
        err |= name_attached_inst(i, x0, y0, sqx, sqy, inst[i].node[0]);
      }
    } /* if(type && ... */
  } /* for(i=0;i<instances... */
  if(dir) my_free(_ALLOC_ID_, &dir);
  if(type) my_free(_ALLOC_ID_, &type);
  if(global_node) my_free(_ALLOC_ID_, &global_node);
  if(for_netlist) {
    if(sig_type) my_free(_ALLOC_ID_, &sig_type);
    if(verilog_type) my_free(_ALLOC_ID_, &verilog_type);
    if(value) my_free(_ALLOC_ID_, &value);
    if(class) my_free(_ALLOC_ID_, &class);
  }
  return err;
}

static int set_unnamed_net(int i)
{
  int err = 0;
  char tmp_str[30];
  if(skip_wire(i)) return err;
  my_snprintf(tmp_str, S(tmp_str), "#net%d", get_unnamed_node(1,0,0));
  my_strdup(_ALLOC_ID_, &xctx->wire[i].node, tmp_str);
  my_strdup(_ALLOC_ID_, &xctx->wire[i].prop_ptr, subst_token(xctx->wire[i].prop_ptr, "lab", tmp_str));
  /* insert unnamed wire name in hash table */
  bus_node_hash_lookup(tmp_str, "", XINSERT, 0,"","","","");
  err |= wirecheck(i);
  return err;
}

static int name_unlabeled_nets()
{
  int err = 0;
  int i;
  /* name nets that do not touch ipin opin alias instances */
  dbg(2, "name_unlabeled_nets(): naming nets that dont touch labels\n");
  for (i = 0; i < xctx->wires; ++i)
  {
    if(skip_wire(i)) continue;
    if(xctx->wire[i].node == NULL)
    {
      err |= set_unnamed_net(i);
    }
  }
  return err;
}

static int set_unnamed_inst(int i, int j)
{
  int err = 0;
  char tmp_str[30];
  xInstance * const inst = xctx->inst;
  int sqx, sqy;
  double x0, y0;
  my_snprintf(tmp_str, S(tmp_str), "#net%d", get_unnamed_node(1,0,0));
  dbg(1, "set_unnamed_inst(): inst %s pin %d, net %s\n", inst[i].instname, j, tmp_str);
  set_inst_node(i, j, tmp_str);
  get_inst_pin_coord(i, j, &x0, &y0);
  get_square(x0, y0, &sqx, &sqy);
  if(inst[i].node && inst[i].node[j]) err |= name_attached_inst(i, x0, y0, sqx, sqy, inst[i].node[j]);
  return err;
}

static int name_unlabeled_instances()
{
  int err = 0;
  int i, j;
  xInstance * const inst = xctx->inst;
  int const instances = xctx->instances;
  int rects;

  dbg(2, "name_unlabeled_instances(): naming nets that dont touch labels\n");
  for (i = 0; i < instances; ++i)
  {
    if(!inst[i].node) continue;
    if(skip_instance(i, 0, netlist_lvs_ignore)) continue;
    if(inst[i].ptr != -1) {
      rects=(inst[i].ptr+ xctx->sym)->rects[PINLAYER];
      for(j = 0; j < rects; ++j) {
        if(inst[i].node[j] == NULL)
        {
          err |= set_unnamed_inst(i, j);
        }
      }
    }
  }
  return err;
}

/* the n-th (from 0) name of a comma separated list, as expandlabel() answers one; "" past the end */
static void erc_nth(const char *list, int n, char **dest)
{
  const char *p = list ? list : "", *q;
  size_t l;

  while(n > 0 && (q = strchr(p, ',')) != NULL) { p = q + 1; --n; }
  if(n > 0) p = "";
  q = strchr(p, ',');
  l = q ? (size_t)(q - p) : strlen(p);
  my_realloc(_ALLOC_ID_, dest, l + 1);
  memcpy(*dest, p, l);
  (*dest)[l] = '\0';
}

/* is every name of a comma separated list (of two or more) the same name? `3*VCC` is */
static int erc_one_net(const char *list)
{
  const char *p, *q;
  size_t l;

  if(!list || (p = strchr(list, ',')) == NULL) return 0;
  l = (size_t)(p - list);
  for(++p; ; p = q + 1) {
    q = strchr(p, ',');
    if((q ? (size_t)(q - p) : strlen(p)) != l || strncmp(p, list, l)) return 0;
    if(!q) return 1;
  }
}

/* the nets a pin stands on, as the netlist writes them: how many, 0 where that is not known
 * (a range that holds a parameter or does not parse). `node` is the pin's node as the pass
 * before named it; *netname gets the name to say, *nets the expanded list. An unnamed net is
 * as wide as the narrowest pin on it (set_inst_node()), and the netlist writes it as
 * net<N>_[<w-1>..0] (net_name()). The caller has silenced the parser's box. */
static int erc_width_unknown(const char *s); /* a parameter in the name: defined with erc_refused() */

static int erc_nets_of(const char *node, char **netname, char **nets)
{
  int w, ti;
  char num[40];

  if(node[0] == '#') {
    w = is_auto_net_name(node) ? get_unnamed_node(3, 0, atoi(node + 4)) : 1;
    if(w < 1) return 0;
    if(w > 1) {
      my_snprintf(num, S(num), "_[%d..0]", w - 1);
      my_free(_ALLOC_ID_, netname);
      my_mstrcat(_ALLOC_ID_, netname, node + 1, num, NULL);
    } else my_strdup2(_ALLOC_ID_, netname, node + 1);
    my_strdup2(_ALLOC_ID_, nets, expandlabel(*netname, &ti));
    if(ti != w) return 0;
  } else {
    /* ruling R537: a list with a piece that holds a parameter (`a,b[N:0],c,d`) is answered
     * by the parser with the count of the pieces it could read, not with "cannot read": that
     * count is no width. The width of such a net is not known here */
    if(erc_width_unknown(node)) return 0;
    my_strdup2(_ALLOC_ID_, netname, node);
    my_strdup2(_ALLOC_ID_, nets, expandlabel(node, &w));
    if(w < 1) return 0;
  }
  return w;
}

/* ISSUE 2409: A NO-CONNECT IS AS WIDE AS ITS NET, OR IT IS SAID.
 * A no-connect (type=noconn) says "this net is left alone on purpose": its one pin is entered
 * in the node table as any pin, on EVERY net its net name stands for, so the nets have a
 * second connection and are not said to be open. One bussed no-connect covers a bus if it is
 * as wide as the bus: `lnc[2:0]` on `T[7:5]`, a plain one on a net of one. A no-connect of
 * another width is ONE error line with its cure. AT THE NETLIST RUN it still waives the bits
 * it sits on (rulings R437, R466, R526): no bit is said again for it and no count of
 * traverse_node_hash() changes, so a sheet that netlisted clean keeps its answer (the
 * tree's own sheets put one plain no-connect on a whole bus). IN CHECK AND SAVE it waives
 * nothing (ruling R509): chksave::run reads this line and leaves that no-connect out of
 * its count, so the row of what floats under it stands beside the error row.
 * erc_noconn() answers 1 for a no-connect that does not fit, with its own width in *t and
 * its net's in *w and the net's name in *netname. A width that is not known here (a name or
 * a net that holds a parameter or does not parse, a name with a line end: issue 2403) fits.
 * On an unnamed net the net is as wide as the narrowest pin on it, the no-connect among
 * them: a no-connect narrower than the pin it sits on fits that net, and the PIN is then the
 * one that does not (erc_width_mismatch()).
 * The caller has silenced the parser's box. */
static int erc_noconn(int i, int *t, int *w, char **netname)
{
  xInstance * const inst = xctx->inst;
  const char *node, *pinname;
  char *nets = NULL;
  int im, pm;

  *t = *w = 0;
  if(inst[i].ptr < 0 || !inst[i].node || !inst[i].instname || !inst[i].instname[0]) return 0;
  if(xctx->sym[inst[i].ptr].rects[PINLAYER] < 1) return 0;
  if(strpbrk(inst[i].instname, "\n\r")) return 0;
  node = inst[i].node[0];
  if(!node || !node[0]) return 0;
  pinname = get_tok_value(xctx->sym[inst[i].ptr].rect[PINLAYER][0].prop_ptr, "name", 0);
  /* the cheap question first: a plain no-connect on a plain net fits */
  if(!strpbrk(inst[i].instname, "*,.:") && !strpbrk(node, "*,.:") && !strpbrk(pinname, "*,.:")) return 0;
  if(erc_width_unknown(pinname) || erc_width_unknown(inst[i].instname)) return 0; /* R537 */
  expandlabel(pinname, &pm);
  if(pm < 1) return 0;
  expandlabel(inst[i].instname, &im);
  if(im < 1) return 0;
  *w = erc_nets_of(node, netname, &nets);
  my_free(_ALLOC_ID_, &nets);
  *t = im * pm;
  return *w > 0 && *w != *t;
}

/* is the net bundle `node` on a pin other than pin `pin` of instance `self`? A label, a pin
 * of the sheet and a bus tap are no pins here: they name the net or take bits off it. */
static int erc_net_shared(const char *node, int self, int pin)
{
  xInstance * const inst = xctx->inst;
  int k, j, rects;
  const char *type;

  for(k = 0; k < xctx->instances; ++k) {
    if(inst[k].ptr < 0 || !inst[k].node) continue;
    type = xctx->sym[inst[k].ptr].type;
    if(type && (IS_LABEL_SH_OR_PIN(type) || !strcmp(type, "bus_tap"))) continue;
    rects = xctx->sym[inst[k].ptr].rects[PINLAYER];
    for(j = 0; j < rects; ++j) {
      if(k == self && j == pin) continue;
      if(inst[k].node[j] && !strcmp(inst[k].node[j], node)) return 1;
    }
  }
  return 0;
}

/* the instance of a plain no-connect (a name of one element) that sits on the unnamed net
 * `node`, when it and pin `self` are the ONLY two pins there; -1 otherwise. `any` set: when
 * it sits there at all, whatever else does. */
static int erc_plain_noconn_on(const char *node, int self, int any)
{
  xInstance * const inst = xctx->inst;
  int k, j, rects, found = -1, pins = 0;
  const char *type;

  for(k = 0; k < xctx->instances; ++k) {
    if(inst[k].ptr < 0 || !inst[k].node) continue;
    type = xctx->sym[inst[k].ptr].type;
    if(type && IS_LABEL_SH_OR_PIN(type)) continue;
    rects = xctx->sym[inst[k].ptr].rects[PINLAYER];
    for(j = 0; j < rects; ++j) {
      if(!inst[k].node[j] || strcmp(inst[k].node[j], node)) continue;
      ++pins;
      if(k != self && found < 0 && type && !strcmp(type, "noconn") && inst[k].instname &&
         inst[k].instname[0] && !strpbrk(inst[k].instname, "*,.:[\n\r")) found = k;
    }
  }
  if(found >= 0 && !any && pins != 2) found = -1;
  return found;
}

/* the instance of a bus tap whose `bus` pin (its second) stands on the unnamed net `node`; -1
 * if none does */
static int erc_tap_on(const char *node)
{
  xInstance * const inst = xctx->inst;
  int k;
  const char *type;

  for(k = 0; k < xctx->instances; ++k) {
    if(inst[k].ptr < 0 || !inst[k].node) continue;
    type = xctx->sym[inst[k].ptr].type;
    if(!type || strcmp(type, "bus_tap") || xctx->sym[inst[k].ptr].rects[PINLAYER] < 2) continue;
    if(inst[k].node[1] && !strcmp(inst[k].node[1], node)) return k;
  }
  return -1;
}

/* ISSUE 2401: A NET BUNDLE THAT DOES NOT FIT ITS PIN IS SAID; ISSUE 2409: AS AN ERROR, AND
 * ONLY TWO WIDTHS FIT.
 * A pin takes T nets: the elements of its instance (`RA[3..0]`: 4) times its own bits (`P`: 1,
 * `D[3..0]`: 4). The bundle on it has W nets. The netlist hands the bundle out net by net and,
 * when it is at its end, starts again from the first (spice.awk, spectre.awk, verilog.awk: bit
 * l of the i-th written element gets net `(l + bits*(i-1)) mod W`).
 * RIGHT are only (issue 2409, which replaces the rule of issue 2401):
 *   - W equal to T: one net for every bit of every element;
 *   - on a vector instance, W equal to the pin's own bits: every element shares the bundle
 *     (one net for a pin of one bit, as `VCC` on the four elements of `RA[3..0]`).
 * Everything else is an `Error:` line, on a named net as on an unnamed one: a bundle that
 * runs out in the middle of the pin and starts again, a bundle with nets left over, and also
 * the bundle that only DIVIDES the pin, which issue 2401 passed over as "the same nets for
 * every group of elements": eight elements on a bundle of two, a pin of five bits on a rail
 * (written `5*LO`; the netlist is the same, the sheet says what is meant), `3*VCC` on four
 * elements. The cure the sentence names is what is right, AND IT WORKS WHERE THE WIRE IS
 * SHARED (ruling R505): a wire has one name, so a source of one bit and a pin of five bits
 * on one wire labelled `LO` (or `5*LO`) cannot both fit, and 256 elements on the 32 nets
 * that a pin of 32 bits is on cannot be cured by a new width of that wire (the error only
 * moves to the other pin). Three wordings, on a net with a name:
 *   - the pin takes k times the nets of its net (the nets repeat whole; a rail is the case
 *     of one net): `put this pin on a net of its own, with the label k*<net>` (`5*LO`,
 *     `8*S2[31:0]`); the netlist is the same and the sheet says what is meant;
 *   - else, the net is on no other pin: `Make the net N wide` (on a vector: or as wide as
 *     the pin, every element then shares it);
 *   - else: `put this pin on a net of its own, with ...` a label N wide (for a pin of one
 *     net: the first net of the bundle, the one the netlist hands it).
 * A no-connect is asked by its own rule (erc_noconn()): it fits only a net of its own width.
 * TWO CASES ON A NET WITH NO NAME, which is as wide as the narrowest pin on it:
 *   - a bus tap's `bus` pin is one wide. A tap on a bus with no name makes the bus ONE net,
 *     and the netlist puts every bit of the pins on that bus on it. Each such PIN has its
 *     line (ruling R508: one row per pin, as every other width row; a click selects the
 *     instance), and the cure it names is the one that works: the bus gets a label
 *     (`Make the pins on this net the same width` cannot be followed: the tap cannot be
 *     widened). The tap keeps its own warning in Check and Save (`its bus end is on an
 *     unnamed net`). Where no pin on that net is wider than it, the netlist is right and
 *     nothing is said.
 *   - a plain no-connect put straight on a pin of a vector instance makes a net of one that
 *     every element is then on. "As wide as the pin itself" is right on a vector where the
 *     elements are MEANT to share (a rail, a net with other pins); a net that only the pin
 *     and a plain no-connect are on is the short of the outputs it looks like, and is said
 *     as the same on a pin of several bits is.
 * The netlist is not changed by one byte: this reads what the pass before it named and what
 * the element printers will read (net_name()), and says one sentence per pin, in the netlist's
 * messages, where the neighbouring messages of this file are. It is asked on the pass that
 * says those (print_erc), once every pin of the sheet has its net. The line begins `Error:`
 * and is an ERROR row of Check and Save; it is NOT counted among the netlister's errors
 * (prepare_netlist_structs() answers what it answered).
 *
 * WHAT IS PASSED OVER, each for what was measured (netlist_line_of_instance(), token.c, holds
 * the list of the instances and pins that are on no netlist line): a label and a pin of the
 * sheet (its one pin IS the net), an instance the format in use ignores, an instance or a pin
 * that is on no line with the instance's name, the tEDAx netlist (it expands nothing; a
 * no-connect is asked there too), and every width that is not known here: a name, a pin or a
 * net whose range holds a parameter or does not parse (expandlabel() answers -1), an unnamed
 * net of no known width, and an instance whose name holds a line end. That is what a name
 * script that failed leaves (`?` and a line end): the name the instance was meant to have,
 * and so its width, is not known, and `Make the net 1 wide` would be the wrong cure for a net
 * drawn for the vector the script should have named. Check and Save has a line of its own
 * for such an instance (issue 2403).
 *
 * WHAT THE SENTENCE SAYS OF THE NETLIST is said only where the hand-out above was measured to
 * be the one that writes the line (`exact`): SPICE without a spice_sym_def, Spectre, the
 * Verilog port list (a module with no verilog_format), a pin of ONE bit on a line made from
 * verilog_format unless ONE element stands on too many nets, and a pin of one bit in VHDL.
 * Where another printer writes the line it says the two widths and the cure, and not which
 * element gets which net: a pin of several bits on a line made from verilog_format (ONE
 * element gets the bundle whole, `{d2,d1,d0}`; a vector gets ONE net for each element), every
 * pin of several bits in VHDL (one net, or a range), a subcircuit read from spice_sym_def.
 *
 * No box: expandlabel() raises a modal box at the first name of a netlist run that does not
 * parse. The names read here are read again by the netlist itself, which then says so; a check
 * (`xschem check_schematic`) read none of the pins' names before and must not start to ask. */
static void erc_width_mismatch(void)
{
  xInstance * const inst = xctx->inst;
  int const instances = xctx->instances;
  int i, j, k, rects, im, pm, t, w, exact, left, pos, rail;
  int saved_parse_error = yyparse_error;
  int const tedax = (xctx->netlist_type == CAD_TEDAX_NETLIST);
  char *pins = NULL, *elems = NULL, *bits = NULL, *nets = NULL, *netname = NULL;
  char *one = NULL, *two = NULL, *three = NULL, *msg = NULL, *prefix = NULL;
  const char *node, *pinname, *type;

  yyparse_error = -1;
  for(i = 0; i < instances; ++i) {
    if(inst[i].ptr < 0 || !inst[i].node || !inst[i].instname || !inst[i].instname[0]) continue;
    if(strpbrk(inst[i].instname, "\n\r")) continue; /* issue 2403: no name to go by */
    type = xctx->sym[inst[i].ptr].type;
    if(!type || IS_LABEL_SH_OR_PIN(type)) continue;
    rects = xctx->sym[inst[i].ptr].rects[PINLAYER];
    if(rects <= 0) continue;
    /* the cheap question first: a scalar name whose pins and nets are all scalar fits */
    if(!strpbrk(inst[i].instname, "*,.:")) {
      for(j = 0; j < rects; ++j) {
        node = inst[i].node[j];
        if(!node) continue;
        if(strpbrk(node, "*,.:")) break;
        if(strpbrk(get_tok_value(xctx->sym[inst[i].ptr].rect[PINLAYER][j].prop_ptr, "name", 0), "*,.:")) break;
      }
      if(j >= rects) continue;
    }
    if(skip_instance(i, 1, netlist_lvs_ignore)) continue;
    if(!strcmp(type, "noconn")) {
      /* issue 2409: a no-connect of another width than its net is said, once */
      if(!erc_noconn(i, &t, &w, &netname)) continue;
      node = inst[i].node[0];
      my_free(_ALLOC_ID_, &msg);
      my_mstrcat(_ALLOC_ID_, &msg, "Error: instance: ", inst[i].instname,
        ": width mismatch: the no-connect is ", my_itoa(t), " wide and ", NULL);
      if(node[0] == '#') {
        my_mstrcat(_ALLOC_ID_, &msg, "the unnamed net on it is as wide as the narrowest pin on it, ",
          my_itoa(w), NULL);
      } else {
        my_mstrcat(_ALLOC_ID_, &msg, "its net ", netname, " has ", my_itoa(w), NULL);
      }
      my_mstrcat(_ALLOC_ID_, &msg, ". Make the no-connect ", my_itoa(w), " wide", NULL);
      if(w > 1 && !strpbrk(inst[i].instname, "*,.:[")) {
        my_mstrcat(_ALLOC_ID_, &msg, ": name it ", inst[i].instname, "[", my_itoa(w - 1), ":0]", NULL);
      }
      statusmsg(msg, 2);
      inst[i].color = -PINLAYER;
      xctx->hilight_nets = 1;
      continue;
    }
    if(tedax) continue;
    my_realloc(_ALLOC_ID_, &pins, rects);
    if(!netlist_line_of_instance(i, pins, &prefix)) continue;
    if(erc_width_unknown(inst[i].instname)) continue; /* R537: no width to go by */
    my_strdup2(_ALLOC_ID_, &elems, expandlabel(inst[i].instname, &im));
    if(im < 1) continue;
    for(j = 0; j < rects; ++j) {
      if(!pins[j]) continue;
      node = inst[i].node[j];
      if(!node || !node[0]) continue;
      pinname = get_tok_value(xctx->sym[inst[i].ptr].rect[PINLAYER][j].prop_ptr, "name", 0);
      if(erc_width_unknown(pinname)) continue; /* R537 */
      my_strdup2(_ALLOC_ID_, &bits, expandlabel(pinname, &pm));
      if(pm < 1) continue;
      t = im * pm;
      w = erc_nets_of(node, &netname, &nets);
      if(w < 1) continue;
      /* issue 2409: right are a net for every bit of every element, and, on a vector, the
       * pin's own width for every element to share */
      if(w == t) continue;
      if(im > 1 && w == pm && !(node[0] == '#' && w == 1 && erc_plain_noconn_on(node, i, 0) >= 0)) continue;
      left = (w > t);
      if(node[0] == '#' && !left && (k = erc_tap_on(node)) >= 0) {
        /* ruling R508: a tap on a bus with no name: the PIN's line, with the cure that works */
        pinname = get_tok_value(xctx->sym[inst[i].ptr].rect[PINLAYER][j].prop_ptr, "name", 0);
        my_free(_ALLOC_ID_, &msg);
        my_mstrcat(_ALLOC_ID_, &msg, "Error: instance: ", inst[i].instname, ": width mismatch: pin ",
          pinname, " takes ", my_itoa(t), " nets (", NULL);
        my_mstrcat(_ALLOC_ID_, &msg, my_itoa(im), im == 1 ? " element of " : " elements of ", NULL);
        my_mstrcat(_ALLOC_ID_, &msg, my_itoa(pm), pm == 1 ? " bit) and " : " bits) and ", NULL);
        my_mstrcat(_ALLOC_ID_, &msg, "the bus on it has no name: with the bus tap ",
          inst[k].instname ? inst[k].instname : "", " on it the netlist writes the bus as ONE net (",
          netname, ") and connects all of them to it. ", NULL);
        my_mstrcat(_ALLOC_ID_, &msg, "Give the bus a label ", my_itoa(t), " wide", NULL);
        statusmsg(msg, 2);
        inst[i].color = -PINLAYER;
        xctx->hilight_nets = 1;
        continue;
      }
      exact = 1;
      if(xctx->netlist_type == CAD_SPICE_NETLIST) {
        if(get_tok_value(inst[i].prop_ptr, "spice_sym_def", 0)[0] ||
           get_tok_value(xctx->sym[inst[i].ptr].prop_ptr, "spice_sym_def", 0)[0]) exact = 0;
      } else if(xctx->netlist_type == CAD_VHDL_NETLIST) {
        if(pm > 1) exact = 0;
      } else if(xctx->netlist_type == CAD_VERILOG_NETLIST) {
        if((pm > 1 || (left && im == 1)) && (get_tok_value(inst[i].prop_ptr, "verilog_format", 0)[0] ||
           get_tok_value(xctx->sym[inst[i].ptr].prop_ptr, "verilog_format", 0)[0])) exact = 0;
      }
      /* a bundle of ONE net (`LO`, `3*VCC`): every bit the pin takes is on that net */
      rail = (w == 1 || erc_one_net(nets));
      pinname = get_tok_value(xctx->sym[inst[i].ptr].rect[PINLAYER][j].prop_ptr, "name", 0);
      my_free(_ALLOC_ID_, &msg);
      my_mstrcat(_ALLOC_ID_, &msg, "Error: instance: ", inst[i].instname, ": width mismatch: pin ",
        pinname, " takes ", my_itoa(t), t == 1 ? " net (" : " nets (", NULL);
      my_mstrcat(_ALLOC_ID_, &msg, my_itoa(im), im == 1 ? " element of " : " elements of ", NULL);
      my_mstrcat(_ALLOC_ID_, &msg, my_itoa(pm), pm == 1 ? " bit) and " : " bits) and ", NULL);
      if(node[0] == '#') {
        my_mstrcat(_ALLOC_ID_, &msg, "the unnamed net on it is as wide as the narrowest pin on it, ",
          my_itoa(w), NULL);
      } else {
        my_mstrcat(_ALLOC_ID_, &msg, "its net ", netname, " has ", my_itoa(w), NULL);
      }
      if(!exact) {
        my_mstrcat(_ALLOC_ID_, &msg, "; the netlist does not connect the two bit for bit", NULL);
      } else if(rail) {
        /* whatever is handed out is that one net */
        erc_nth(nets, 0, &one);
        my_mstrcat(_ALLOC_ID_, &msg, "; the netlist connects ", t == 1 ? "it" : "all of them", " to ", one, NULL);
      } else if(left) {
        /* the first t nets are handed out to this pin, the rest never reaches it */
        erc_nth(nets, t, &one);
        if(w - t == 1) {
          my_mstrcat(_ALLOC_ID_, &msg, "; the last one, ", one, ", is not connected to this pin", NULL);
        } else {
          erc_nth(nets, w - t == 2 ? t + 1 : w - 1, &two);
          my_mstrcat(_ALLOC_ID_, &msg, "; the last ", my_itoa(w - t), " (", one,
            w - t == 2 ? ", " : " to ", two, ") are not connected to this pin", NULL);
        }
      } else {
        /* the hand-out starts again at position w: bit (w mod pm) of element (w / pm) */
        pos = w;
        erc_nth(elems, pos / pm, &one);
        erc_nth(nets, 0, &two);
        my_mstrcat(_ALLOC_ID_, &msg, "; the nets repeat from the first, so ", NULL);
        if(pm > 1) {
          erc_nth(bits, pos % pm, &three);
          my_mstrcat(_ALLOC_ID_, &msg, "bit ", three, " of ", NULL);
        }
        my_mstrcat(_ALLOC_ID_, &msg, prefix, one, " gets ", two, NULL);
      }
      if(node[0] == '#') {
        my_mstrcat(_ALLOC_ID_, &msg, ". Make the pins on this net the same width", NULL);
        /* the usual case: a plain no-connect put on a pin of several bits. It makes the
         * unnamed net one wide; named with as many elements as the pin takes, it fits */
        if(!left && (k = erc_plain_noconn_on(node, i, 1)) >= 0) {
          my_mstrcat(_ALLOC_ID_, &msg, ": the no-connect ", inst[k].instname, " on it is named ",
            inst[k].instname, "[", my_itoa(t - 1), ":0]", NULL);
        }
      } else {
        /* the cure names what is right, and works on a wire another pin is on (ruling R505) */
        my_mstrcat(_ALLOC_ID_, &msg, ". Make the net ", my_itoa(t), " wide", NULL);
        if(rail) {
          /* a rail (`LO`, `5*LO`) on a pin of another width: one wire has one name, so the pin
           * comes off that wire and gets a label of its own that is as wide as it is (`5*LO`
           * on five bits, `LO` on one). A label put on the pin while the wire still ends on it
           * is two names on one net */
          erc_nth(nets, 0, &one);
          my_mstrcat(_ALLOC_ID_, &msg, ": put this pin on a net of its own, with the label ", NULL);
          if(t > 1) my_mstrcat(_ALLOC_ID_, &msg, my_itoa(t), "*", NULL);
          my_mstrcat(_ALLOC_ID_, &msg, one, NULL);
          if(im > 1) {
            /* on a vector the elements may share the rail: a label as wide as the pin */
            my_mstrcat(_ALLOC_ID_, &msg, ", or ", NULL);
            if(pm > 1) my_mstrcat(_ALLOC_ID_, &msg, my_itoa(pm), "*", NULL);
            my_mstrcat(_ALLOC_ID_, &msg, one, " (every element then shares it)", NULL);
          }
        } else if(!left && t % w == 0) {
          /* the nets repeat whole, k times: the label that says so, on a net of the pin's own */
          my_mstrcat(_ALLOC_ID_, &msg, ": put this pin on a net of its own, with the label ",
            my_itoa(t / w), "*", NULL);
          if(strpbrk(netname, ",*")) my_mstrcat(_ALLOC_ID_, &msg, "(", netname, ")", NULL);
          else my_mstrcat(_ALLOC_ID_, &msg, netname, NULL);
        } else if(!erc_net_shared(node, i, j)) {
          if(im > 1) {
            my_mstrcat(_ALLOC_ID_, &msg, ", or ", my_itoa(pm), " wide (every element then shares it)", NULL);
          }
        } else {
          /* the net is on another pin too: a new width of it would only move the error */
          my_mstrcat(_ALLOC_ID_, &msg, ": put this pin on a net of its own, with ", NULL);
          if(t == 1) {
            erc_nth(nets, 0, &one);
            my_mstrcat(_ALLOC_ID_, &msg, "the label ", one, NULL);
          } else {
            my_mstrcat(_ALLOC_ID_, &msg, "a label ", my_itoa(t), " wide", NULL);
            if(im > 1) {
              my_mstrcat(_ALLOC_ID_, &msg, ", or ", my_itoa(pm), " wide (every element then shares it)", NULL);
            }
          }
        }
      }
      statusmsg(msg, 2);
      /* marked for the highlight, as the warnings of this file mark theirs. The mark is drawn
       * at the next redraw, and a netlist run does not keep it (issue 2401, Still open) */
      inst[i].color = -PINLAYER;
      xctx->hilight_nets = 1;
    }
  }
  yyparse_error = saved_parse_error;
  my_free(_ALLOC_ID_, &pins);
  my_free(_ALLOC_ID_, &elems);
  my_free(_ALLOC_ID_, &bits);
  my_free(_ALLOC_ID_, &nets);
  my_free(_ALLOC_ID_, &netname);
  my_free(_ALLOC_ID_, &one);
  my_free(_ALLOC_ID_, &two);
  my_free(_ALLOC_ID_, &three);
  my_free(_ALLOC_ID_, &msg);
  my_free(_ALLOC_ID_, &prefix);
}

/* issue 2407 (ruling R445): A NAME THE PARSER REFUSES, IN A NET LABEL OR IN A PIN, IS SAID.
 *
 * The label parser hands a name it cannot read back as it stands: a net label `B[3..` is
 * the net `B[3..` (one with a comma is written as its pieces). The parser says so once in a
 * run, in its box and on the terminal, and names no instance; the netlister's messages and
 * File > Check and Save said nothing of it. Here every such name gets ONE line,
 *   Error: instance: l3: name the parser cannot read: the net label B[3.. ...
 *   Error: instance: x1: name the parser cannot read: pin D[3.. of symbol oddpin ...
 * once for a name (a net name on several labels: the first label, and how many more; a pin:
 * the first instance of its symbol), with the parser's own reason where it has one (a step
 * of zero, too many names, a piece too long). Check and Save makes an ERROR row of it whose
 * click selects that instance (chksave::erc_findings).
 * The line is NOT counted among the netlister's errors, as the width lines are not, and it
 * raises no box: the parser's own box comes as it did (issue 2412), not once more.
 * A name that expands to nothing (`0*a`, issue 0182) is not a refused name, and neither is
 * one whose range holds a PARAMETER (`D[width-1:0]`, `A[max:0]`) or whose multiplier is one
 * (`n*VCC`: ruling R541): the parser refuses it too, but it is meant, the width being set
 * where the cell is used (a generic of the tree's own `ram` and `nd2`). It is passed over
 * here as erc_width_mismatch() passes it over.
 * The line says what the name is and the cure, and not what the netlist makes of it (ruling
 * R540): a refused name with a comma is written as its pieces, not as one net. */
extern const char *expandlabel_why; /* parselabel.l */

/* does a range of the name hold a parameter, a word between its brackets? */
static int erc_has_parameter(const char *s)
{
  const char *p, *q;

  for(p = strchr(s, '['); p; p = strchr(q + 1, '[')) {
    q = strchr(p + 1, ']');
    if(!q) return 0; /* a range that does not end is no parameter */
    for(++p; p < q; ++p) if(isalpha((unsigned char)*p) || *p == '_') return 1;
  }
  return 0;
}

/* does the name hold a multiplier that is a word (`n*VCC`, `@n*VCC`)? That is a parameter
 * too (ruling R541): the count is set where the cell is used. A number before the star is
 * no word (`2*B[3..` is said). */
static int erc_word_multiplier(const char *s)
{
  const char *p, *q;

  for(p = strchr(s, '*'); p; p = strchr(p + 1, '*')) {
    for(q = p; q > s && !strchr(",(* ", q[-1]); --q) ; /* where the piece before the star begins */
    for(; q < p; ++q) if(!isdigit((unsigned char)*q)) return 1;
  }
  return 0;
}

/* 1 for a name the parser would have to read (it holds one of `*,.:`) whose width is not
 * known when the sheet is checked: a parameter stands in it, as a word between brackets or
 * as a multiplier. Asked by the width check too (ruling R537): for a LIST with such a piece
 * the parser answers a count of what it could read, which is no width. */
static int erc_width_unknown(const char *s)
{
  if(!s || !strpbrk(s, "*,.:")) return 0;
  return erc_has_parameter(s) || erc_word_multiplier(s);
}

/* 1 where the label parser refuses the name s (the caller holds the parser's box down) */
static int erc_refused(const char *s)
{
  int m = 0;

  if(!s || !s[0] || s[0] == '$' || !strpbrk(s, "*,.:")) return 0; /* nothing to parse */
  expandlabel(s, &m);
  return m == -1 && !expandlabel_collapsed && !erc_width_unknown(s);
}

/* the name as the line writes it: cut where it is very long */
static void erc_refused_name(char **msg, const char *name)
{
  char head[64];
  size_t len = strlen(name);

  if(len > 120) {
    memcpy(head, name, 60);
    head[60] = '\0';
    my_mstrcat(_ALLOC_ID_, msg, head, "... (", my_itoa((int)len), " characters)", NULL);
  } else my_mstrcat(_ALLOC_ID_, msg, name, NULL);
}

static void erc_refused_names(void)
{
  xInstance * const inst = xctx->inst;
  int const instances = xctx->instances;
  int const symbols = xctx->symbols;
  Int_hashtable table = {NULL, 0};
  Int_hashentry *entry;
  int i, j, k, rects;
  int saved_parse_error = yyparse_error;
  int *more = NULL;   /* for the first label of a refused net name: the labels that repeat it */
  char *first = NULL; /* 1 for the first label of a refused net name */
  int *user = NULL;   /* for a symbol: its first instance that the netlist takes, or -1 */
  char *msg = NULL;
  const char *type, *name;

  if(instances <= 0) return;
  yyparse_error = -1; /* no box and no terminal line from here: see erc_width_mismatch() */
  more = my_calloc(_ALLOC_ID_, instances, sizeof(int));
  first = my_calloc(_ALLOC_ID_, instances, sizeof(char));
  user = my_malloc(_ALLOC_ID_, (symbols > 0 ? symbols : 1) * sizeof(int));
  for(k = 0; k < symbols; ++k) user[k] = -1;
  int_hash_init(&table, HASHSIZE);
  for(i = 0; i < instances; ++i) {
    if(inst[i].ptr < 0 || inst[i].ptr >= symbols) continue;
    if(!inst[i].instname || !inst[i].instname[0] || strpbrk(inst[i].instname, "\n\r")) continue;
    type = xctx->sym[inst[i].ptr].type;
    if(!type) continue;
    if(skip_instance(i, 1, netlist_lvs_ignore)) continue;
    if(IS_LABEL_OR_PIN(type)) {
      name = inst[i].lab;
      if(!erc_refused(name)) continue;
      entry = int_hash_lookup(&table, name, i, XINSERT_NOREPLACE);
      if(entry) more[entry->value]++;
      else first[i] = 1;
    } else if(user[inst[i].ptr] < 0) user[inst[i].ptr] = i;
  }
  int_hash_free(&table);
  for(i = 0; i < instances; ++i) {
    if(!first[i]) continue;
    name = inst[i].lab;
    erc_refused(name); /* the parser's reason for THIS name */
    my_free(_ALLOC_ID_, &msg);
    my_mstrcat(_ALLOC_ID_, &msg, "Error: instance: ", inst[i].instname,
      ": name the parser cannot read: the net label ", NULL);
    erc_refused_name(&msg, name);
    my_mstrcat(_ALLOC_ID_, &msg, " on it.", NULL);
    if(expandlabel_why) my_mstrcat(_ALLOC_ID_, &msg, " ", expandlabel_why, NULL);
    my_mstrcat(_ALLOC_ID_, &msg, " Correct the label", NULL);
    if(more[i] == 1) my_mstrcat(_ALLOC_ID_, &msg, " (and 1 more label with this name)", NULL);
    else if(more[i] > 1) my_mstrcat(_ALLOC_ID_, &msg, " (and ", my_itoa(more[i]), " more labels with this name)", NULL);
    statusmsg(msg, 2);
    inst[i].color = -PINLAYER;
    xctx->hilight_nets = 1;
  }
  for(k = 0; k < symbols; ++k) {
    if((i = user[k]) < 0) continue;
    rects = xctx->sym[k].rects[PINLAYER];
    for(j = 0; j < rects; ++j) {
      name = get_tok_value(xctx->sym[k].rect[PINLAYER][j].prop_ptr, "name", 0);
      if(!erc_refused(name)) continue;
      my_free(_ALLOC_ID_, &msg);
      my_mstrcat(_ALLOC_ID_, &msg, "Error: instance: ", inst[i].instname,
        ": name the parser cannot read: pin ", NULL);
      /* get_tok_value()'s answer does not outlive the next call: the name is written first */
      erc_refused_name(&msg, name);
      my_mstrcat(_ALLOC_ID_, &msg, " of symbol ", get_cell(xctx->sym[k].name, 0), ".", NULL);
      if(expandlabel_why) my_mstrcat(_ALLOC_ID_, &msg, " ", expandlabel_why, NULL);
      my_mstrcat(_ALLOC_ID_, &msg, " Correct the pin's name in the symbol", NULL);
      statusmsg(msg, 2);
      inst[i].color = -PINLAYER;
      xctx->hilight_nets = 1;
    }
  }
  my_free(_ALLOC_ID_, &msg);
  my_free(_ALLOC_ID_, &more);
  my_free(_ALLOC_ID_, &first);
  my_free(_ALLOC_ID_, &user);
  yyparse_error = saved_parse_error;
}

/* ISSUE 2402: A NAME USED TWICE ONCE THE VECTOR NAMES ARE EXPANDED IS SAID.
 * The netlist writes one device for every element of a vector name (`RB[3..0]`: RB3 to RB0),
 * so a second instance named `RB2`, or `RB[1..0]`, puts a second device of that name into the
 * netlist, as two instances that are both written `R1` do. Nothing said so: the netlist held
 * the two devices and the simulator met them.
 * Names are compared the way check_unique_names() and hash_names() (token.c) compare them,
 * every element of the expanded name, and without regard to case where the netlist's language
 * has none (SPICE, VHDL; Verilog and Spectre tell R1 from r1, and nothing is said of such a
 * pair there). They are compared AS THE NETLIST WRITES THEM: a line made from
 * `@spiceprefix@name` writes M1 as XM1, which is no second M1 beside a plain transistor of
 * that name and is a second XM1 beside a device written XM1. ONE sentence for an instance, at
 * its first element that an instance before it holds, however many elements the two share;
 * or at its first element that it holds twice itself (`RA,RA` is two devices named RA).
 * Asked only of an instance whose name is on a netlist line of the format in use
 * (netlist_line_of_instance(), token.c): two labels, two `noconn`, a title and a code block
 * may carry one name, it reaches no netlist. The tEDAx netlist writes a vector name as it
 * stands, so nothing is said there. An instance whose name holds a line end (a name script
 * that failed) has no name to compare: see erc_width_mismatch().
 * The netlist is not changed, and the answer of the netlister (its error flag, the colour of
 * the Netlist button) is what it was: a sheet that netlisted and ran before does so now. */
static void erc_duplicate_names(void)
{
  xInstance * const inst = xctx->inst;
  int const instances = xctx->instances;
  Int_hashtable table = {NULL, 0};
  Int_hashentry *entry;
  int i, k, n, m, km, kn, said, nocase;
  int saved_parse_error = yyparse_error;
  char *names = NULL, *up = NULL, *knames = NULL, *kup = NULL;
  char *mine = NULL, *theirs = NULL, *msg = NULL;
  char *prefix = NULL, *kprefix = NULL, *key = NULL, *kkey = NULL;
  char *ptr, *state, *single, *kptr, *kstate, *ksingle;

  if(xctx->netlist_type == CAD_TEDAX_NETLIST) return;
  /* SPICE and VHDL take R1 and r1 for one name; Verilog and Spectre tell them apart */
  nocase = (xctx->netlist_type == CAD_SPICE_NETLIST || xctx->netlist_type == CAD_VHDL_NETLIST);
  yyparse_error = -1; /* no box for a name that does not parse: see erc_width_mismatch() */
  int_hash_init(&table, HASHSIZE);
  for(i = 0; i < instances; ++i) {
    if(inst[i].ptr < 0 || !inst[i].instname || !inst[i].instname[0]) continue;
    if(strpbrk(inst[i].instname, "\n\r")) continue; /* issue 2403: no name to go by */
    if(skip_instance(i, 1, netlist_lvs_ignore)) continue;
    if(!netlist_line_of_instance(i, NULL, &prefix)) continue;
    my_strdup2(_ALLOC_ID_, &names, expandlabel(inst[i].instname, &m));
    my_strdup2(_ALLOC_ID_, &up, names);
    ptr = up;
    n = 0;
    said = 0;
    while((single = my_strtok_r(ptr, ",", "", 0, &state)) != NULL) {
      ptr = NULL;
      /* the name as the netlist writes it: what the line puts in front of it, and the element */
      my_free(_ALLOC_ID_, &key);
      my_mstrcat(_ALLOC_ID_, &key, prefix, single, NULL);
      if(nocase) strtoupper(key);
      entry = int_hash_lookup(&table, key, i, XINSERT_NOREPLACE);
      if(entry && entry->value == i && !said) {
        /* this instance holds the name already: its own earlier element, as it is written */
        said = 1;
        erc_nth(names, n, &mine);
        my_strdup2(_ALLOC_ID_, &kup, names);
        kptr = kup;
        kn = 0;
        while((ksingle = my_strtok_r(kptr, ",", "", 0, &kstate)) != NULL) {
          kptr = NULL;
          my_free(_ALLOC_ID_, &kkey);
          my_mstrcat(_ALLOC_ID_, &kkey, prefix, ksingle, NULL);
          if(nocase) strtoupper(kkey);
          if(!strcmp(kkey, key)) break;
          ++kn;
        }
        erc_nth(names, kn, &theirs);
        my_free(_ALLOC_ID_, &msg);
        my_mstrcat(_ALLOC_ID_, &msg, "Error: instance: ", inst[i].instname,
          ": name used twice: the netlist holds ", NULL);
        my_free(_ALLOC_ID_, &key);
        my_mstrcat(_ALLOC_ID_, &key, prefix, mine, NULL);
        my_free(_ALLOC_ID_, &kkey);
        my_mstrcat(_ALLOC_ID_, &kkey, prefix, theirs, NULL);
        if(strcmp(key, kkey)) {
          my_mstrcat(_ALLOC_ID_, &msg, kkey, " and ", key, ", which ",
            xctx->netlist_type == CAD_VHDL_NETLIST ? "VHDL" : "SPICE", " takes for one name: ", NULL);
        } else {
          my_mstrcat(_ALLOC_ID_, &msg, "two devices named ", key, ": ", NULL);
        }
        my_mstrcat(_ALLOC_ID_, &msg, "both are elements of this instance. Rename one of the two elements", NULL);
        statusmsg(msg, 2);
        inst[i].color = -PINLAYER;
        xctx->hilight_nets = 1;
      } else if(entry && entry->value != i && !said) {
        said = 1;
        k = entry->value;
        erc_nth(names, n, &mine);
        /* the element of the earlier instance that is this name, as that instance writes it */
        netlist_line_of_instance(k, NULL, &kprefix);
        my_strdup2(_ALLOC_ID_, &knames, expandlabel(inst[k].instname, &km));
        my_strdup2(_ALLOC_ID_, &kup, knames);
        kptr = kup;
        kn = 0;
        while((ksingle = my_strtok_r(kptr, ",", "", 0, &kstate)) != NULL) {
          kptr = NULL;
          my_free(_ALLOC_ID_, &kkey);
          my_mstrcat(_ALLOC_ID_, &kkey, kprefix, ksingle, NULL);
          if(nocase) strtoupper(kkey);
          if(!strcmp(kkey, key)) break;
          ++kn;
        }
        erc_nth(knames, kn, &theirs);
        my_free(_ALLOC_ID_, &msg);
        my_mstrcat(_ALLOC_ID_, &msg, "Error: instance: ", inst[i].instname,
          ": name used twice: the netlist holds ", NULL);
        /* the two names as the netlist writes them: the same, or the same but for the case */
        my_free(_ALLOC_ID_, &key);
        my_mstrcat(_ALLOC_ID_, &key, prefix, mine, NULL);
        my_free(_ALLOC_ID_, &kkey);
        my_mstrcat(_ALLOC_ID_, &kkey, kprefix, theirs, NULL);
        if(strcmp(key, kkey)) {
          my_mstrcat(_ALLOC_ID_, &msg, key, " and ", kkey, ", which ",
            xctx->netlist_type == CAD_VHDL_NETLIST ? "VHDL" : "SPICE", " takes for one name: ", NULL);
        } else {
          my_mstrcat(_ALLOC_ID_, &msg, "two devices named ", key, ": ", NULL);
        }
        if(strcmp(names, mine)) my_mstrcat(_ALLOC_ID_, &msg, "element ", mine, " of this instance and ", NULL);
        else my_mstrcat(_ALLOC_ID_, &msg, "this instance and ", NULL);
        if(!strcmp(inst[i].instname, inst[k].instname)) {
          my_mstrcat(_ALLOC_ID_, &msg, "another instance of the same name", NULL);
        } else if(strcmp(knames, theirs)) {
          my_mstrcat(_ALLOC_ID_, &msg, "element ", theirs, " of instance ", inst[k].instname, NULL);
        } else {
          my_mstrcat(_ALLOC_ID_, &msg, "instance ", inst[k].instname, NULL);
        }
        my_mstrcat(_ALLOC_ID_, &msg, ". Rename one of the two instances", NULL);
        statusmsg(msg, 2);
        inst[i].color = -PINLAYER;
        inst[k].color = -PINLAYER;
        xctx->hilight_nets = 1;
      }
      ++n;
    }
  }
  int_hash_free(&table);
  yyparse_error = saved_parse_error;
  my_free(_ALLOC_ID_, &names);
  my_free(_ALLOC_ID_, &up);
  my_free(_ALLOC_ID_, &knames);
  my_free(_ALLOC_ID_, &kup);
  my_free(_ALLOC_ID_, &mine);
  my_free(_ALLOC_ID_, &theirs);
  my_free(_ALLOC_ID_, &msg);
  my_free(_ALLOC_ID_, &prefix);
  my_free(_ALLOC_ID_, &kprefix);
  my_free(_ALLOC_ID_, &key);
  my_free(_ALLOC_ID_, &kkey);
}

static int reset_node_data_and_rehash()
{
  int err = 0;
  int i,j, rects;
  xInstance * const inst = xctx->inst;
  int const instances = xctx->instances;

  /* reset wire & inst node labels */
  dbg(2, "reset_node_data_and_rehash(): rehashing wires and instance pins in spatial hash table\n");
  hash_wires();
  for (i=0;i<instances; ++i)
  {
    if(inst[i].ptr<0) continue;
    rects=(inst[i].ptr+ xctx->sym)->rects[PINLAYER] +
          (inst[i].ptr+ xctx->sym)->rects[GENERICLAYER];
    if(rects > 0)
    {
      inst[i].node = my_malloc(_ALLOC_ID_, sizeof(char *) * rects);
      for (j=0;j<rects; ++j)
      {
        inst[i].node[j]=NULL;
        err |= hash_inst_pin(XINSERT, i, j);
      }
    }
  }
  return err;
}

/* add lab_show.sym to instance pins that are not connected to wires / labels / other instances.
 * Issue 2384: answers 1 where it returned for want of one of the labels (the sentence has
 * been said, nothing was selected or attached), 0 in every other case. */
int show_unconnected_pins(void)
{
  int i;
  /* issue 2384: THE LABELS' SYMBOLS ARE ASKED BEFORE THE SELECTION IS TOUCHED, under this
   * command's own name. Found nowhere, nothing is selected, attached or let go: what the
   * designer had selected stays selected, and the sentence names the entry they picked
   * (it named `Attach net labels to component instance`, whose core this command shares,
   * and the selection was gone). */
  if(!attach_labels_symbols_found("Show labels on unconnected instance pins")) return 1;
  for(i = 0; i < xctx->instances; ++i)
  {
    select_element(i, SELECTED, 1, 0);
  }
  rebuild_selected_array();
  if(xctx->prep_net_structs == 0) {
    prepare_netlist_structs(1);
  }
  if(xctx->hilight_nets == 0) {
    traverse_node_hash();
  }
  attach_labels_to_inst(2);
  unselect_all(1);
  return 0;
}

void auto_set_wire_bus(int start, int end)
{
  int i, bus = 0;
  double oldbus;
  regex_t re;
  int cc;

  if(xctx->netlist_count) return; /* do this only in top level */
  if(end > xctx->wires) return;
  if(start < 0) return;
  
  prepare_netlist_structs(0); /* update all wires .node fields */
  cc = WIRELAYER; if(xctx->only_probes) cc = GRIDLAYER;
  regcomp(&re, "(.+\\[.+(:|\\.\\.)[^.]+\\])|(,)", REG_NOSUB | REG_EXTENDED);

  for(i = start;i < end; ++i) {
    bus = 0;
    oldbus = xctx->wire[i].bus;
    if(!xctx->wire[i].node) continue;
    if(!regexec(&re, xctx->wire[i].node, 0 , NULL, 0) ) bus = 1;
    if( (oldbus == 0.0 && bus == 1) || (oldbus == -1.0 && bus == 0) ) {
      dbg(1, "auto_set_wire_bus(): i=%d, oldbus=%g bus=%d\n", i, oldbus, bus);
      set_modify(1);
      dbg(1, "auto_set_wire_bus():  wire[%d].prop_ptr=%s\n", i, xctx->wire[i].prop_ptr);
      my_strdup(_ALLOC_ID_, &xctx->wire[i].prop_ptr,
         subst_token(xctx->wire[i].prop_ptr, "bus", bus ? "1" : NULL));
      xctx->wire[i].bus = bus ? -1.0 : 0.0;
      dbg(1, "auto_set_wire_bus():  wire[%d].bus=%g, lab=%s\n", i, xctx->wire[i].bus, xctx->wire[i].node);
      dbg(1, "auto_set_wire_bus():  wire[%d].prop_ptr=%s\n", i, xctx->wire[i].prop_ptr);
      if(xctx->wire[i].bus == -1.0) {
        if(skip_wire(i))
          drawline(GRIDLAYER, THICK, xctx->wire[i].x1,xctx->wire[i].y1,
            xctx->wire[i].x2,xctx->wire[i].y2, xctx->wire[i].bus, 2, NULL);
        else 
          drawline(cc, THICK, xctx->wire[i].x1,xctx->wire[i].y1,
            xctx->wire[i].x2,xctx->wire[i].y2, xctx->wire[i].bus, 0, NULL);
      }
      else if(skip_wire(i))
       drawline(GRIDLAYER, NOW, xctx->wire[i].x1,xctx->wire[i].y1,
          xctx->wire[i].x2,xctx->wire[i].y2, xctx->wire[i].bus, 2, NULL);
      else  
        drawline(cc, ADD, xctx->wire[i].x1,xctx->wire[i].y1,
          xctx->wire[i].x2,xctx->wire[i].y2, xctx->wire[i].bus, 0, NULL);


    }
  }

  regfree(&re);
}

int prepare_netlist_structs(int for_netl)
{
  int err = 0;
  char nn[PATH_MAX+30];
  /* issue 2412: NOT ENTERED A SECOND TIME FOR THE SHEET IT IS AT WORK ON. Whatever runs the
   * event loop from inside this function (a box in a callee, an `update` in a Tcl proc it
   * comes to call) lets a binding or a timer call it again; that second call deleted and
   * rebuilt the structures, and the first one went on with pointers that were freed
   * (signal 11). A second call while the mark stands returns at once, before it touches
   * the file's own state (for_netlist) or anything of the sheet: its caller gets the
   * structures as far as the first call has made them. The mark is set after the two
   * returns below and cleared at the one way out at the end.
   * See doc/claude/issues/2412-second-netlist-with-an-unreadable-name-ends-the-program.md */
  if(xctx->netlist_prep_running) return 0;
  netlist_lvs_ignore=tclgetboolvar("lvs_ignore");
  erc_incr_hilight=tclgetboolvar("incr_hilight");   /* issue 0230: once per run, not per short */
  for_netlist = for_netl;
  if(for_netlist>0 && xctx->prep_net_structs) return 0;
  else if(!for_netlist && xctx->prep_hi_structs) return 0;

  dbg(1, "prepare_netlist_structs(): extraction: %s\n", xctx->sch[xctx->currsch]);
  xctx->netlist_prep_running = 1; /* issue 2412 */

  reset_caches(); /* update cached flags: necessary if some tcleval() is used for cached attrs */

  /* S9b: this reset is MAINTENANCE of derived data, not a document change, and
   * it runs INSIDE svg_draw()/create_ps() (both call prepare_netlist_structs(0)
   * after their instance loop) as well as inside draw(). Letting it reach the
   * OP-annotation cache made one `load` + one export flush that cache twice --
   * discarding the blocks the export had just built. Held, not removed: the
   * floater reset below is unaffected, and every path that can get here with
   * stale netlist structs has already invalidated the overlay itself. */
  annot_invalidate_hold(1);
  set_modify(-2); /* to reset floater cached values */
  annot_invalidate_hold(0);
  /* delete instance pins spatial hash, wires spatial hash, node_hash, wires and inst nodes.*/
  if(for_netlist) {
    my_snprintf(nn, S(nn), "-----------%s", xctx->sch[xctx->currsch]);
    statusmsg(nn,2);
  }
  delete_netlist_structs();
  free_simdata(); /* invalidate simulation cache */
  err |= reset_node_data_and_rehash();
  get_unnamed_node(0,0,0); /*initializes node multiplicity data struct */
  find_pass_through_symbols(0, 0); /* initialize data struct to quickly find pass-through syms */
  err |= name_nodes_of_pins_labels_and_propagate();
  err |= name_unlabeled_nets();
  err |= name_unlabeled_instances();
  name_generics();
  if(print_erc) {
    erc_width_mismatch();   /* issue 2401: every pin has its net now */
    erc_duplicate_names();  /* issue 2402 */
    erc_refused_names();    /* issue 2407, ruling R445 */
  }
  /* name_non_label_inst_pins(); */

  find_pass_through_symbols(2, 0); /* cleanup data */
  rebuild_selected_array();
  if(for_netlist>0) {
    xctx->prep_net_structs=1;
    xctx->prep_hi_structs=1;
  } else xctx->prep_hi_structs=1;
  dbg(1, "prepare_netlist_structs(): returning\n");
  /* avoid below call: it in turn calls prepare_netlist_structs(), too many side effects */
  /* propagate_hilights(1, 0, XINSERT_NOREPLACE);*/
  /* Leave the interp result CLEAN (issue 0155). The side-effect Tcl evals above -- notably
   * set_modify(-2)'s has_x-gated tclvareval("catch {...}") menu recolor in actions.c -- leave
   * "0" (the value of `catch`) in the result, so every `xschem` verb that calls prep and then
   * APPENDS its answer emitted a stray leading "0" on its first (cold) call under a GUI:
   * `resolved_net OUT` -> "0OUT", `list_hilights` -> "0OUT", `instance_nodemap V1` -> "0V1 p ...".
   * Fixing it here rather than at each caller kills the class: commit c99beb26 patched
   * `net` / `nets` / `net_members` one at a time and missed three more sites. Nothing in this
   * function's chain sets a result any caller reads (netlist.c has no Tcl_SetResult /
   * Tcl_AppendResult at all), and the early returns at the top never dirtied the result, so
   * this is a clean-up, not a contract change.
   * See doc/claude/issues/0155-prep-netlist-structs-interp-result-contamination.md */
  Tcl_ResetResult(interp);
  xctx->netlist_prep_running = 0; /* issue 2412: the one way out after the mark was set */
  return err;
}

void delete_inst_node(int i)
{
   int j, rects;
   if( xctx->inst[i].ptr == -1 || !xctx->inst[i].node) return;
   rects = (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER] +
           (xctx->inst[i].ptr+ xctx->sym)->rects[GENERICLAYER];
   if( rects > 0 )
   {
     for(j=0;j< rects ; ++j)
       my_free(_ALLOC_ID_, &xctx->inst[i].node[j]);
     my_free(_ALLOC_ID_, &xctx->inst[i].node );
   }
}

void delete_netlist_structs(void)
{
 int i;
  /* erase node data structures */
   dbg(1, "delete_netlist_structs(): begin erasing\n");
  for(i=0;i<xctx->instances; ++i)
  {
   delete_inst_node(i);
  }
  for(i=0;i<xctx->wires; ++i)
  {
    my_free(_ALLOC_ID_, &xctx->wire[i].node);
  }
  /* erase inst and wire topological hash tables */
  del_inst_pin_table();
  node_hash_free();
  dbg(1, "delete_netlist_structs(): end erasing\n");
  xctx->prep_net_structs=0;
  xctx->prep_hi_structs=0;
}

int warning_overlapped_symbols(int sel)
{
  int err = 0;
  int i;
  Int_hashtable table = {NULL, 0};
  Int_hashentry *found;
  char str[2048];
  char s[512];

  int_hash_init(&table, HASHSIZE);
  for(i = 0; i < xctx->instances; ++i) {
    dbg(1, "instance:%s: %s\n", xctx->inst[i].instname, xctx->inst[i].name);
    my_snprintf(s, S(s), "%g %g %g %g",
       xctx->inst[i].xx1, xctx->inst[i].yy1, xctx->inst[i].xx2, xctx->inst[i].yy2);

    dbg(1, "  bbox: %g %g %g %g\n", xctx->inst[i].xx1, xctx->inst[i].yy1, xctx->inst[i].xx2, xctx->inst[i].yy2);
    dbg(1, "  s=%s\n", s);
    found =  int_hash_lookup(&table, s, i, XINSERT_NOREPLACE);
    if(found) {
      if(sel == 0) {
        xctx->inst[i].color = -PINLAYER;
        xctx->hilight_nets=1;
      } else {
        xctx->inst[i].sel = SELECTED;
        set_first_sel(ELEMENT, i, 0);
        xctx->need_reb_sel_arr = 1;
      }
      my_snprintf(str, S(str), "Error: overlapped instance found: %s(%s) -> %s\n",
            xctx->inst[i].instname, xctx->inst[i].name, xctx->inst[found->value].instname);
      statusmsg(str,2);
      err |= 1;
    }
  }
  int_hash_free(&table);
  if(sel && xctx->need_reb_sel_arr) rebuild_selected_array();
  return err;
}

/* A back end that declares a symbol's ports with their directions (Verilog, VHDL) writes a
 * pin with no dir= as inout, the one direction that connects either way (issue 2392). This
 * is the one sentence the netlist's info text gets for such a symbol (never the status
 * line): how many pins, the first by name, and the cure.
 * first: the name of the first such pin, empty for a pin that has no name either. */
void no_dir_msg(const char *symname, int n, const char *first)
{
  char str[2048];
  my_snprintf(str, S(str), "Symbol %s: %d pin%s with no direction, written as inout (the first: %s). "
      "Give each pin dir=in, dir=out or dir=inout.",
      symname ? symname : "", n, n == 1 ? "" : "s",
      (first && first[0]) ? first : "a pin with no name");
  statusmsg(str, 2);
}

/* ISSUE 2406: A BLOCK WRITTEN WITH NOTHING INSIDE IS SAID. A symbol of type subcircuit whose
 * schematic is not there was written as its header and its end (`.subckt x a b` and `.ends`
 * at once; a module, an entity, a tEDAx block the same way) with no word: load_schematic()
 * of a file that is not there gives an empty sheet. Only the editor's own Netlist showed a
 * box (`Unable to open file`), once for a block; a netlist asked with -noalert (ASE-L,
 * every script) said nothing at all.
 *
 * 1 when the file a block writer is about to load is a local file that is not there. A
 * generator and a sheet from the web are made or fetched by the load itself. */
int block_schematic_missing(const char *filename)
{
  struct stat buf;

  if(!xctx || !filename || !filename[0]) return 0;
  if(is_generator(filename) || is_from_web(filename) || is_from_web(xctx->current_dirname)) return 0;
  return stat(filename, &buf) ? 1 : 0;
}

/* What the five formats call the block, and the attribute of the symbol that leaves the
 * block out of that format's netlist (the cure for a cell that is described elsewhere).
 * tEDAx has no such attribute: default_schematic=ignore leaves the block out of every format. */
static void empty_block_words(int fmt, const char **block, const char **attr)
{
  switch(fmt) {
    case CAD_SPECTRE_NETLIST: *block = "subckt"; *attr = "spectre_primitive=true"; break;
    case CAD_VERILOG_NETLIST: *block = "module"; *attr = "verilog_primitive=true"; break;
    case CAD_VHDL_NETLIST:    *block = "entity"; *attr = "vhdl_primitive=true"; break;
    case CAD_TEDAX_NETLIST:   *block = "block"; *attr = "default_schematic=ignore"; break;
    default:                  *block = "subcircuit"; *attr = "spice_primitive=true"; break;
  }
}

/* The cell's Verilog-A view, for a symbol whose schematic is not there: "" when it has none.
 * Asked only for such a symbol. */
static const char *empty_block_view(const char *symname)
{
  if(!interp || !symname || !symname[0]) return "";
  tclsetvar("veriloga_block(symbol)", symname);
  return tcleval("if {[catch {cellview_sibling_path $veriloga_block(symbol) veriloga} veriloga_block(view)] "
                 "|| ![file isfile $veriloga_block(view)]} {set veriloga_block(view) {}}; "
                 "set veriloga_block(view)");
}

/* Called by each of the five block writers right before it loads the block's schematic
 * (`fmt`: the format that writer writes), and by erc_empty_blocks() for Check and Save. ONE
 * line for a symbol: the symbol, the file looked for, what a designer can do. The netlist
 * and the netlister's answer are what they were. The sentence holds no word `instance`:
 * Check and Save reads the word after it as a name (chksave::erc_findings), and takes the
 * symbol's own name from the line's start to select every instance of it. */
void netlist_empty_block_say(int i, const char *filename, int fmt)
{
  const char *block, *attr, *name;
  char *view = NULL, *msg = NULL;
  int lvs;

  if(!xctx || i < 0 || i >= xctx->symbols || !block_schematic_missing(filename)) return;
  lvs = (fmt == CAD_SPICE_NETLIST && tclgetboolvar("lvs_netlist"));
  empty_block_words(fmt, &block, &attr);
  name = xctx->sym[i].name ? xctx->sym[i].name : "";
  my_strdup2(_ALLOC_ID_, &view, empty_block_view(name));
  my_mstrcat(_ALLOC_ID_, &msg, "Warning: Symbol ", name, ": its schematic is not there (", filename, ")", NULL);
  if(view && view[0]) {
    /* a view that this netlist does not use: issue 2405 uses it in a SPICE netlist only, and
     * not in one made for LVS */
    my_mstrcat(_ALLOC_ID_, &msg, fmt == CAD_SPICE_NETLIST ?
      " and a netlist for LVS does not use the cell's Verilog-A view (" :
      " and only a SPICE netlist uses the cell's Verilog-A view (", view, ")", NULL);
  }
  my_mstrcat(_ALLOC_ID_, &msg, ": the netlist holds its ", block, " with nothing inside. "
    "Draw the schematic of the cell, or", NULL);
  if(fmt == CAD_SPICE_NETLIST && !lvs && !(view && view[0]))
    my_mstrcat(_ALLOC_ID_, &msg, " give the cell a Verilog-A view, or", NULL);
  my_mstrcat(_ALLOC_ID_, &msg, " set ", attr, " on the symbol if the cell is described in a file "
    "that the netlist includes (no ", block, " is written then).", NULL);
  statusmsg(msg, 2);
  my_free(_ALLOC_ID_, &msg);
  my_free(_ALLOC_ID_, &view);
}

/* For `xschem check_schematic` (File > Check and Save): the same line for every symbol of
 * THIS sheet whose block the netlister of the sheet's format would write with nothing
 * inside. It asks what the loop over the symbols in global_*_netlist() and the head of the
 * format's block writer ask, in their order; the netlister itself is not run. A SPICE
 * netlist that is not for LVS takes a cell's Verilog-A view (issue 2405): nothing is
 * lacking there. Not seen from here: a block met only below this sheet, and a schematic
 * that one placement names for itself (the `schematic` attribute; the netlister makes a
 * symbol of its own for it). */
void erc_empty_blocks(void)
{
  int i, fmt, lvs_ignore, lvs_netlist;
  unsigned int ign;
  const char *prim, *def, *prop;
  char filename[PATH_MAX];
  char *abs_path = NULL, *cell = NULL;
  Str_hashtable table = {NULL, 0};

  if(!xctx || !interp) return;
  fmt = xctx->netlist_type;
  switch(fmt) {
    case CAD_SPICE_NETLIST:   ign = SPICE_IGNORE | SPICE_SHORT; prim = "spice_primitive"; def = "spice_sym_def"; break;
    case CAD_SPECTRE_NETLIST: ign = SPECTRE_IGNORE | SPECTRE_SHORT; prim = "spectre_primitive"; def = "spectre_sym_def"; break;
    case CAD_VERILOG_NETLIST: ign = VERILOG_IGNORE | VERILOG_SHORT; prim = "verilog_primitive"; def = "verilog_sym_def"; break;
    case CAD_VHDL_NETLIST:    ign = VHDL_IGNORE | VHDL_SHORT; prim = "vhdl_primitive"; def = "vhdl_sym_def"; break;
    case CAD_TEDAX_NETLIST:   ign = TEDAX_IGNORE | TEDAX_SHORT; prim = NULL; def = NULL; break;
    default: return;
  }
  lvs_ignore = tclgetboolvar("lvs_ignore");
  lvs_netlist = tclgetboolvar("lvs_netlist");
  str_hash_init(&table, HASHSIZE);
  for(i = 0; i < xctx->symbols; ++i) {
    if(xctx->sym[i].flags & ign) continue;
    if(lvs_ignore && (xctx->sym[i].flags & LVS_IGNORE)) continue;
    if(!xctx->sym[i].type || strcmp(xctx->sym[i].type, "subcircuit") || !xctx->sym[i].name) continue;
    my_strdup2(_ALLOC_ID_, &abs_path, abs_sym_path(tcl_hook2(xctx->sym[i].name), ""));
    if(!check_lib(1, abs_path)) continue;
    /* one block for a cell name, as the netlister's table of the blocks met has it */
    my_strdup2(_ALLOC_ID_, &cell, get_cell(xctx->sym[i].name, 0));
    if(str_hash_lookup(&table, cell, "", XLOOKUP)) continue;
    prop = xctx->sym[i].prop_ptr;
    if(!strcmp(get_tok_value(prop, "default_schematic", 0), "ignore")) continue;
    str_hash_lookup(&table, cell, "", XINSERT);
    if(prim && !strboolcmp(get_tok_value(prop, prim, 0), "true")) continue;
    if((fmt == CAD_SPICE_NETLIST || fmt == CAD_SPECTRE_NETLIST) &&
       !strcmp(get_tok_value(prop, "format", 0), "")) continue;
    if(def && get_tok_value(prop, def, 0)[0]) continue;
    get_sch_from_sym(filename, xctx->sym + i, -1, 0);
    if(!block_schematic_missing(filename)) continue;
    if(fmt == CAD_SPICE_NETLIST && !lvs_netlist && empty_block_view(xctx->sym[i].name)[0]) continue;
    netlist_empty_block_say(i, filename, fmt);
  }
  str_hash_free(&table);
  my_free(_ALLOC_ID_, &abs_path);
  my_free(_ALLOC_ID_, &cell);
}

/* all: -1: check all symbols, otherwise check only indicated symbol */
int sym_vs_sch_pins(int all)
{
  int err = 0;
  char **lab_array =NULL;
  int lab_array_size = 0;
  int i, j, k, symbol, pin_cnt=0, pin_match, mult;
  struct stat buf;
  char name[PATH_MAX];
  char *type = NULL;
  char *tmp = NULL;
  char *lab=NULL;
  char *pin_name=NULL;
  char *pin_dir=NULL;
  double tmpd;
  FILE *fd;
  int tmpi;
  short tmps;
  int endfile;
  char tag[1];
  char filename[PATH_MAX];
  char f_version[100];
  int start = 0;
  int end = xctx->symbols;
  int n_syms = xctx->symbols;
  if(all >= 0 && all < xctx->symbols) {
    start = all;
    end = all + 1;
  }
  for(i = start; i < end; ++i)
  {
    if( xctx->sym[i].type && !strcmp(xctx->sym[i].type,"subcircuit")) {
      int rects = xctx->sym[i].rects[PINLAYER];
      /* Determine if symbol has pass-through pins (pins with identical name)
       * if any is found do not check with schematic */
      Int_hashtable pin_table = {NULL, 0};
      int p;
      int unique_pins = 0;
      int_hash_init(&pin_table, HASHSIZE);
      for(p = 0; p < rects; p++) {
        const char *pname = get_tok_value(xctx->sym[i].rect[PINLAYER][p].prop_ptr, "name", 0);
        if(!int_hash_lookup(&pin_table, pname, i, XINSERT_NOREPLACE)) {
          unique_pins++;
        }
      }
      dbg(1, "%s: rects=%d, unique_pins=%d\n", xctx->sym[i].name, rects, unique_pins);
      int_hash_free(&pin_table);
      /* pass through symbols, duplicated pins: do not check with schematic */
      if(rects > unique_pins) continue;
      get_sch_from_sym(filename, xctx->sym + i, -1, 0);
      if(!stat(filename, &buf) && (fd = my_fopen(filename, fopen_read_mode))) {
        pin_cnt = 0;
        endfile = 0;
        f_version[0] = '\0';
        while(!endfile) {
          if(fscanf(fd," %c",tag)==EOF) break;
          switch(tag[0]) {
            case 'v':
             load_ascii_string(&tmp, fd);
             my_snprintf(f_version, S(f_version), "%s",
                         get_tok_value(tmp, "file_version", 0));
            break;

            case 'E':
            case 'S':
            case 'V':
            case 'K':
            case 'G':
              load_ascii_string(&tmp, fd);
              break;
            case '#':
              read_line(fd, 1);
              break;
            case 'F': /* extension for future symbol floater labels */
              read_line(fd, 1);
              break;
            case 'L':
            case 'B':
              if(fscanf(fd, "%d",&tmpi)< 1) {
                 fprintf(errfp,"sym_vs_sch_pins(): WARNING:  missing fields for LINE/BOX object, ignoring\n");
                 read_line(fd, 0);
                 break;
              }
            case 'N':
              if(fscanf(fd, "%lf %lf %lf %lf ",&tmpd, &tmpd, &tmpd, &tmpd) < 4) {
                 fprintf(errfp,"sym_vs_sch_pins(): WARNING:  missing fields for LINE/BOX object, ignoring\n");
                 read_line(fd, 0);
                 break;
              }
              load_ascii_string(&tmp, fd);
              break;
            case 'P':
              if(fscanf(fd, "%d %d",&tmpi, &tmpi)<2) {
                fprintf(errfp,"sym_vs_sch_pins(): WARNING: missing fields for POLYGON object, ignoring.\n");
                read_line(fd, 0);
                break;
              }
              for(j=0;j<tmpi; ++j) {
                if(fscanf(fd, "%lf %lf ",&tmpd, &tmpd)<2) {
                  fprintf(errfp,"sym_vs_sch_pins(): WARNING: missing fields for POLYGON points, ignoring.\n");
                  read_line(fd, 0);
                }
              }
              load_ascii_string( &tmp, fd);
              break;
            case 'A':
              if(fscanf(fd, "%d",&tmpi)< 1) {
                 fprintf(errfp,"sym_vs_sch_pins(): WARNING:  missing fields for ARC object, ignoring\n");
                 read_line(fd, 0);
                 break;
              }
              if(fscanf(fd, "%lf %lf %lf %lf %lf ",&tmpd, &tmpd, &tmpd, &tmpd, &tmpd) < 5) {
                fprintf(errfp,"sym_vs_sch_pins(): WARNING:  missing fields for ARC object, ignoring\n");
                read_line(fd, 0);
                break;
              }
              load_ascii_string(&tmp, fd);
              break;
            case 'T':
              load_ascii_string(&tmp,fd);
              if(fscanf(fd, "%lf %lf %hd %hd %lf %lf ", &tmpd, &tmpd, &tmps, &tmps, &tmpd, &tmpd) < 6 ) {
                fprintf(errfp,"sym_vs_sch_pins(): WARNING:  missing fields for TEXT object, ignoring\n");
                read_line(fd, 0);
                break;
              }
              load_ascii_string(&tmp,fd);
              break;
            case 'C':
              load_ascii_string(&tmp, fd);
              /* my_strncpy(name, tmp, S(name)); */
              my_strncpy(name, tcl_hook2(tmp), S(name));

              if(!strcmp(f_version,"1.0") ) {
                dbg(1, "sym_vs_sch_pins(): add_ext(name,\".sym\") = %s\n", add_ext(name, ".sym") );
                my_strncpy(name, add_ext(name, ".sym"), S(name));
              }

              if(fscanf(fd, "%lf %lf %hd %hd", &tmpd, &tmpd, &tmps, &tmps) < 4) {
                fprintf(errfp,"sym_vs_sch_pins() WARNING: missing fields for INST object, filename=%s\n",
                  filename);
                read_line(fd, 0);
                break;
              }
              load_ascii_string(&tmp,fd);

              /* generators or names with @ characters in general need translate() to process
               * arguments. This can not be done in this context (the current schematic we are looking
               * into is not loaded), so skip test */
              if( strchr(name, '@')) {
                dbg(1, "sym_vs_sch_pins(): symbol reference %s skipped (need to translate() tokens)\n",
                   name);
                break;
              }

              symbol = match_symbol(name);
              my_strdup(_ALLOC_ID_, &type, xctx->sym[symbol].type);
              if(type && IS_PIN(type)) {
                my_strdup(_ALLOC_ID_, &lab, expandlabel(get_tok_value(tmp, "lab", 0), &mult));
                if(pin_cnt >= lab_array_size) {
                  lab_array_size += CADCHUNKALLOC;
                  my_realloc(_ALLOC_ID_, &lab_array, lab_array_size * sizeof(char *));
                }
                lab_array[pin_cnt] = NULL;
                my_strdup(_ALLOC_ID_, &(lab_array[pin_cnt]), lab);
                pin_cnt++;
                pin_match = 0;
                for(j=0; j < rects; ++j) {
                  my_strdup(_ALLOC_ID_, &pin_name,
                    expandlabel(get_tok_value(xctx->sym[i].rect[PINLAYER][j].prop_ptr, "name", 0), &mult));
                  my_strdup(_ALLOC_ID_, &pin_dir, get_tok_value(xctx->sym[i].rect[PINLAYER][j].prop_ptr, "dir", 0));


                  if( pin_name && !strcmp(pin_name, lab)) {
                    if(!pin_dir) {
                      char str[2048];
                      my_snprintf(str, S(str), "Error: Symbol %s: No direction given for pin %s",
                                xctx->sym[i].name, lab);
                      statusmsg(str,2);
                      my_snprintf(str, S(str), "    %s <--> ???", type);
                      statusmsg(str,2);
                      err |= 1;
                    }
                    else if(!(
                          ( !strcmp(type, "ipin") && !strcmp(pin_dir, "in") ) ||
                          ( !strcmp(type, "opin") && !strcmp(pin_dir, "out") ) ||
                          ( !strcmp(type, "iopin") && !strcmp(pin_dir, "inout") )
                        )
                      ) {
                      char str[2048];
                      my_snprintf(str, S(str), "Error: Symbol %s: Unmatched subcircuit schematic pin direction: %s",
                                  xctx->sym[i].name, lab);
                      statusmsg(str,2);
                      my_snprintf(str, S(str), "    %s <--> %s", type, pin_dir);
                      statusmsg(str,2);
                      err |= 1;
                      for(j = 0; j < xctx->instances; ++j) {
                        if(!xctx->x_strcmp(get_sym_name(j, 9999, 1, 0), xctx->sym[i].name)) {
                          xctx->inst[j].color = -PINLAYER;
                          xctx->hilight_nets=1;
                        }
                      }
                    }
                    pin_match++;
                    break;
                  }
                }
                if(!pin_match) {
                  char str[2048];
                  /* fprintf(errfp, "  unmatched sch / sym pin: %s\n", lab); */
                  my_snprintf(str, S(str), "Error: Symbol %s: schematic pin: %s not in symbol",
                              xctx->sym[i].name, lab);
                  statusmsg(str,2);
                  err |= 1;
                  for(j = 0; j < xctx->instances; ++j) {
                    dbg(1, "inst.name=%s, sym.name=%s\n", tcl_hook2(xctx->inst[j].name), xctx->sym[i].name);
                    if(!xctx->x_strcmp(get_sym_name(j, 9999, 1, 0), xctx->sym[i].name)) {
                      xctx->inst[j].color = -PINLAYER;
                      xctx->hilight_nets=1;
                    }
                  }
                }
              }
              break;
            case '[':
              load_sym_def(name, fd);
              break;
            case ']':
              read_line(fd, 0);
              endfile=1;
              break;
            default:
              if( tag[0] == '{' ) ungetc(tag[0], fd);
              read_record(tag[0], fd, 0);
              break;
          }
          read_line(fd, 0); /* discard any remaining characters till (but not including) newline */
          if(!f_version[0]) {
            my_snprintf(f_version, S(f_version), "1.0");
            dbg(1, "sym_vs_sch_pins(): no file_version, assuming file_version=%s\n", f_version);
          }
        } /* while(!endfile) */
        fclose(fd);
        if(pin_cnt != rects) {
          char str[2048];
          my_snprintf(str, S(str), "Error: Symbol %s has %d pins, its schematic has %d pins",
                      xctx->sym[i].name, rects, pin_cnt);
          statusmsg(str,2);
          err |= 1;
          for(j = 0; j < xctx->instances; ++j) {
            if(!xctx->x_strcmp(get_sym_name(j, 9999, 1, 0), xctx->sym[i].name)) {
              xctx->inst[j].color = -PINLAYER;
              xctx->hilight_nets=1;
            }
          }
        }
        for(j=0; j < rects; ++j) {
          my_strdup(_ALLOC_ID_, &pin_name,
             expandlabel(get_tok_value(xctx->sym[i].rect[PINLAYER][j].prop_ptr, "name", 0), &mult));
          pin_match = 0;
          for(k=0; k<pin_cnt; ++k) {
            if(pin_name && !strcmp(lab_array[k], pin_name)) {
              pin_match++;
              break;
            }
          }
          if(!pin_match) {
            char str[2048];
            /* fprintf(errfp, "  unmatched sch / sym pin: %s\n", lab); */
            my_snprintf(str, S(str), "Error: Symbol %s: symbol pin: %s not in schematic",
                        xctx->sym[i].name, pin_name ? pin_name : "<NULL>");
            statusmsg(str,2);
            err |= 1;
            for(k = 0; k < xctx->instances; ++k) {
              if(!xctx->x_strcmp(get_sym_name(k, 9999, 1, 0), xctx->sym[i].name)) {
                xctx->inst[k].color = -PINLAYER;
                xctx->hilight_nets=1;
              }
            }
          }
        }
      }
      if(lab_array_size) {
        for(k=0;k<pin_cnt; ++k) {
          my_free(_ALLOC_ID_, &(lab_array[k]));
        }
        my_free(_ALLOC_ID_, &lab_array);
        lab_array_size = 0;
        pin_cnt=0;
      }
    } /* if( ... "subcircuit"... ) */
    my_free(_ALLOC_ID_, &type);
    my_free(_ALLOC_ID_, &tmp);
    my_free(_ALLOC_ID_, &lab);
    my_free(_ALLOC_ID_, &pin_name);
    my_free(_ALLOC_ID_, &pin_dir);
  } /* for(i=0;i<n_syms; ++i) */

  if(all == -1) while(xctx->symbols > n_syms) remove_symbol(xctx->symbols - 1);
  return err;
}
