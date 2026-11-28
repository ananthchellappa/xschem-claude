/* File: store.c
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


void check_wire_storage(void)
{
 if(xctx->wires >= xctx->maxw)
 {
  xctx->maxw=(1+xctx->wires / CADMAXWIRES)*CADMAXWIRES;
  my_realloc(_ALLOC_ID_, &xctx->wire, sizeof(xWire)*xctx->maxw);
 }
}

void check_selected_storage(void)
{
 if(xctx->lastsel >= xctx->maxsel)
 {
  xctx->maxsel=(1+xctx->lastsel / MAXGROUP) * MAXGROUP;
  my_realloc(_ALLOC_ID_, &xctx->sel_array, sizeof(Selected)*xctx->maxsel);
 }
}

void check_text_storage(void)
{
 if(xctx->texts >= xctx->maxt)
 {
  xctx->maxt=(1 + xctx->texts / CADMAXTEXT) * CADMAXTEXT;
  my_realloc(_ALLOC_ID_, &xctx->text, sizeof(xText)*xctx->maxt);
 }
}

void check_symbol_storage(void)
{
 if(xctx->symbols >= xctx->maxs)
 {
  dbg(1, "check_symbol_storage(): more than maxs, %s\n",
        xctx->sch[xctx->currsch] );
  xctx->maxs=(1 + xctx->symbols / ELEMDEF) * ELEMDEF;
  my_realloc(_ALLOC_ID_, &xctx->sym, sizeof(xSymbol)*xctx->maxs);
 }

}

#undef ZERO_REALLOC

void check_inst_storage(void)
{
 if(xctx->instances >= xctx->maxi)
 {
  int i, old = xctx->maxi;

  xctx->maxi=(1 + xctx->instances / ELEMINST) * ELEMINST;
  my_realloc(_ALLOC_ID_, &xctx->inst, sizeof(xInstance)*xctx->maxi);
  #ifdef ZERO_REALLOC
  memset(xctx->inst + xctx->instances, 0, sizeof(xInstance) * (xctx->maxi - xctx->instances));
  #endif
  /* clear all flag bits (to avoid random data in bit 8, that can not be cleraed
   * by set_inst_flags() */
  for(i = old; i < xctx->maxi; i++) xctx->inst[i].flags = 0;
 }
}

void check_arc_storage(int c)
{
 if(xctx->arcs[c] >= xctx->maxa[c])
 {
  xctx->maxa[c]=(1 + xctx->arcs[c] / CADMAXOBJECTS) * CADMAXOBJECTS;
  my_realloc(_ALLOC_ID_, &xctx->arc[c], sizeof(xArc)*xctx->maxa[c]);
  #ifdef ZERO_REALLOC
  memset(xctx->arc[c] + xctx->arcs[c], 0, sizeof(xArc) * (xctx->maxa[c] - xctx->arcs[c]));
  #endif
 }
}

void check_box_storage(int c)
{
 if(xctx->rects[c] >= xctx->maxr[c])
 {
  xctx->maxr[c]=(1 + xctx->rects[c] / CADMAXOBJECTS) * CADMAXOBJECTS;
  my_realloc(_ALLOC_ID_, &xctx->rect[c], sizeof(xRect)*xctx->maxr[c]);
  #ifdef ZERO_REALLOC
  memset(xctx->rect[c] + xctx->rects[c], 0, sizeof(xRect) * (xctx->maxr[c] - xctx->rects[c]));
  #endif
 }
}

void check_line_storage(int c)
{
 if(xctx->lines[c] >= xctx->maxl[c])
 {
  xctx->maxl[c]=(1 + xctx->lines[c] / CADMAXOBJECTS) * CADMAXOBJECTS;
  my_realloc(_ALLOC_ID_, &xctx->line[c], sizeof(xLine)*xctx->maxl[c]);
  #ifdef ZERO_REALLOC
  memset(xctx->line[c] + xctx->lines[c], 0, sizeof(xLine) * (xctx->maxl[c] - xctx->lines[c]));
  #endif
 }
}

void check_polygon_storage(int c)
{
 if(xctx->polygons[c] >= xctx->maxp[c])
 {
  xctx->maxp[c]=(1 + xctx->polygons[c] / CADMAXOBJECTS) * CADMAXOBJECTS;
  my_realloc(_ALLOC_ID_, &xctx->poly[c], sizeof(xPoly)*xctx->maxp[c]);
  #ifdef ZERO_REALLOC
  memset(xctx->poly[c] + xctx->polygons[c], 0, sizeof(xPoly) * (xctx->maxp[c] - xctx->polygons[c]));
  #endif
 }
}

/* issue 1719 -- the INSERT POSITION of every store factory below (store_arc(), store_poly(),
 * storeobject(), wire_store()). Each makes room for ONE more object at the end of its array
 * (check_*_storage()), shifts the array up from 'pos' and writes slot 'pos'; so a slot is only
 * ever -1 (append) or 0 .. count (count itself is the append slot). A position past the count
 * left the slot at the count unwritten and stored the object where nothing reads it; one past
 * the capacity, or below -1, wrote outside the array.
 * A position outside that range is a caller's bug. It is CLAMPED to an append, and said through
 * dbg(0): not refused, because every caller goes on to use the object it asked for (the count
 * went up by one, wire_store() returns the index it stored at, a verb reads slot count-1 back),
 * and a store that silently did nothing would send those callers to slot -1 of an array that
 * did not grow. place_symbol() (actions.c) clamps its own position the same way. The Tcl doors
 * refuse a bad position before they get here (scheduler_insert_pos(), scheduler.c).
 * 'who' names the factory for the message. Returns the position to use.
 * Rows: band S of tests/headless/test_obj_pos_bounds_1719.tcl. */
static int store_insert_pos(const char *who, int pos, int count)
{
  if(pos == -1 || (pos >= 0 && pos <= count)) return pos;
  dbg(0, "%s: insert position %d is outside 0..%d, the object is appended instead\n",
      who, pos, count);
  return -1;
}

void store_arc(int pos, double x, double y, double r, double a, double b,
               unsigned int rectc, unsigned short sel, const char *prop_ptr)
{
  int n, j;
  const char *dash, *fill_ptr;
  check_arc_storage(rectc);
  pos = store_insert_pos("store_arc()", pos, xctx->arcs[rectc]);
  if(pos==-1) n=xctx->arcs[rectc];
  else
  {
   for(j=xctx->arcs[rectc];j>pos;j--)
   {
    xctx->arc[rectc][j]=xctx->arc[rectc][j-1];
   }
   n=pos;
  }
  xctx->arc[rectc][n].x = x;
  xctx->arc[rectc][n].y = y;
  xctx->arc[rectc][n].r = r;
  xctx->arc[rectc][n].a = a;
  xctx->arc[rectc][n].b = b;
  xctx->arc[rectc][n].prop_ptr = NULL;
  my_strdup(_ALLOC_ID_, &xctx->arc[rectc][n].prop_ptr, prop_ptr);
  xctx->arc[rectc][n].sel = sel;
  if(sel == SELECTED) set_first_sel(ARC, n, rectc);

  fill_ptr = get_tok_value(xctx->arc[rectc][n].prop_ptr,"fill",0);
  if(!strcmp(fill_ptr, "full") )
    xctx->arc[rectc][n].fill = 2; /* bit 1: solid fill (not stippled) */
  else if(!strboolcmp(fill_ptr, "true") )
    xctx->arc[rectc][n].fill = 1;
  else
    xctx->arc[rectc][n].fill = 0;
  dash = get_tok_value(xctx->arc[rectc][n].prop_ptr,"dash",0);
  if( strcmp(dash, "") ) {
    int d = atoi(dash);
    xctx->arc[rectc][n].dash = (char) (d >= 0 ? d : 0);
  } else
    xctx->arc[rectc][n].dash = 0;
  xctx->arc[rectc][n].bus = get_attr_val(get_tok_value(xctx->arc[rectc][n].prop_ptr,"bus",0));
  gfx_register(ARC, rectc, n);
}

void store_poly(int pos, double *x, double *y, int points, unsigned int rectc,
                unsigned short sel, char *prop_ptr)
{
  int n, j;
  const char *dash, *fill_ptr;
  check_polygon_storage(rectc);
  pos = store_insert_pos("store_poly()", pos, xctx->polygons[rectc]);
  if(pos==-1) n=xctx->polygons[rectc];
  else
  {
   for(j=xctx->polygons[rectc];j>pos;j--)
   {
    xctx->poly[rectc][j]=xctx->poly[rectc][j-1];
   }
   n=pos;
  }
  dbg(2, "store_poly(): storing POLYGON %d\n",n);

  xctx->poly[rectc][n].x=NULL;
  xctx->poly[rectc][n].y=NULL;
  xctx->poly[rectc][n].selected_point=NULL;
  xctx->poly[rectc][n].prop_ptr=NULL;
  xctx->poly[rectc][n].x= my_calloc(_ALLOC_ID_, points, sizeof(double));
  xctx->poly[rectc][n].y= my_calloc(_ALLOC_ID_, points, sizeof(double));
  xctx->poly[rectc][n].selected_point= my_calloc(_ALLOC_ID_, points, sizeof(unsigned short));
  my_strdup(_ALLOC_ID_, &xctx->poly[rectc][n].prop_ptr, prop_ptr);
  for(j=0;j<points; ++j) {
    xctx->poly[rectc][n].x[j] = x[j];
    xctx->poly[rectc][n].y[j] = y[j];
  }
  xctx->poly[rectc][n].points = points;
  xctx->poly[rectc][n].sel = sel;
  if(sel == SELECTED) set_first_sel(POLYGON, n, rectc);

  fill_ptr = get_tok_value(xctx->poly[rectc][n].prop_ptr,"fill",0);
  if(!strcmp(fill_ptr, "full") )
    xctx->poly[rectc][n].fill = 2; /* bit 1: solid fill (not stippled) */
  else if(!strboolcmp(fill_ptr, "true") )
    xctx->poly[rectc][n].fill = 1;
  else
    xctx->poly[rectc][n].fill = 0;
  dash = get_tok_value(xctx->poly[rectc][n].prop_ptr,"dash",0);
  if( strcmp(dash, "") ) {
    int d = atoi(dash);
    xctx->poly[rectc][n].dash = (char) (d >= 0 ? d : 0);
  } else {
    xctx->poly[rectc][n].dash = 0;
  }
  xctx->poly[rectc][n].bus = get_attr_val(get_tok_value(xctx->poly[rectc][n].prop_ptr,"bus",0));

  gfx_register(POLYGON, rectc, n);
}

int storeobject(int pos, double x1,double y1,double x2,double y2,
                 unsigned short type, unsigned int rectc,
                 unsigned short sel, const char *prop_ptr)
{
 int n, j, modified = 0;
 const char *attr, *fill_ptr;
    if(type == LINE)
    {
     check_line_storage(rectc);
     pos = store_insert_pos("storeobject() LINE", pos, xctx->lines[rectc]);
     if(pos==-1) n=xctx->lines[rectc];
     else
     {
      for(j=xctx->lines[rectc];j>pos;j--)
      {
       xctx->line[rectc][j]=xctx->line[rectc][j-1];
      }
      n=pos;
     }
     dbg(2, "storeobject(): storing LINE %d\n",n);
     xctx->line[rectc][n].x1=x1;
     xctx->line[rectc][n].x2=x2;
     xctx->line[rectc][n].y1=y1;
     xctx->line[rectc][n].y2=y2;
     xctx->line[rectc][n].prop_ptr=NULL;
     my_strdup(_ALLOC_ID_, &xctx->line[rectc][n].prop_ptr, prop_ptr);
     xctx->line[rectc][n].sel=sel;
     if(sel == SELECTED) set_first_sel(LINE, n, rectc);
     xctx->line[rectc][n].bus = 0.0;
     if(prop_ptr) {
        xctx->line[rectc][n].bus = get_attr_val(get_tok_value(prop_ptr, "bus", 0));
     }
     if(prop_ptr && (attr = get_tok_value(prop_ptr,"dash",0))[0]) {
       int d = atoi(attr);
       xctx->line[rectc][n].dash = (char) (d >= 0 ? d : 0);
     } else
       xctx->line[rectc][n].dash = 0;
     gfx_register(LINE, rectc, n);
     modified = 1;
    }
    if(type == xRECT)
    {
     check_box_storage(rectc);
     pos = store_insert_pos("storeobject() xRECT", pos, xctx->rects[rectc]);
     if(pos==-1) n=xctx->rects[rectc];
     else
     {
      for(j=xctx->rects[rectc];j>pos;j--)
      {
       xctx->rect[rectc][j]=xctx->rect[rectc][j-1];
      }
      n=pos;
     }
     dbg(2, "storeobject(): storing RECT %d\n",n);
     xctx->rect[rectc][n].x1=x1;
     xctx->rect[rectc][n].x2=x2;
     xctx->rect[rectc][n].y1=y1;
     xctx->rect[rectc][n].y2=y2;
     xctx->rect[rectc][n].prop_ptr=NULL;
     xctx->rect[rectc][n].extraptr=NULL;
     my_strdup(_ALLOC_ID_, &xctx->rect[rectc][n].prop_ptr, prop_ptr);
     xctx->rect[rectc][n].sel=sel;
     if(sel == SELECTED) set_first_sel(xRECT, n, rectc);
     xctx->rect[rectc][n].bus = 0.0;
     if(prop_ptr) {
        xctx->rect[rectc][n].bus = get_attr_val(get_tok_value(prop_ptr, "bus", 0));
     }
     if(prop_ptr && (attr = get_tok_value(prop_ptr,"dash",0))[0]) {
       int d = atoi(attr);
       xctx->rect[rectc][n].dash = (char) (d >= 0 ? d : 0);
     } else
       xctx->rect[rectc][n].dash = 0;

     if(prop_ptr && (attr = get_tok_value(prop_ptr,"ellipse",0))[0]) {
       int a;
       int b;
       if(sscanf(attr, "%d%*[ ,]%d", &a, &b) != 2) {
         a = 0;
         b = 360;
       }
       xctx->rect[rectc][n].ellipse_a = a;
       xctx->rect[rectc][n].ellipse_b = b;
     } else {
       xctx->rect[rectc][n].ellipse_a = -1;
       xctx->rect[rectc][n].ellipse_b = -1;
     }

     fill_ptr = get_tok_value(xctx->rect[rectc][n].prop_ptr, "fill", 0);
     if(!strcmp(fill_ptr, "full") )
       xctx->rect[rectc][n].fill = 2;
     else if(!strboolcmp(fill_ptr,"false") )
       xctx->rect[rectc][n].fill = 0;
     else
       xctx->rect[rectc][n].fill = 1;
     set_rect_flags(&xctx->rect[rectc][n]); /* set cached .flags bitmask from on attributes */
     if(rectc == GRIDLAYER && (xctx->rect[rectc][n].flags & 1024)) {
        xRect *r = &xctx->rect[GRIDLAYER][n];
        draw_image(0, r, &r->x1, &r->y1, &r->x2, &r->y2, 0, 0);
     }
     gfx_register(xRECT, rectc, n);
     modified = 1;
    }
    if(type == WIRE)
    {
     wire_store(pos, x1, y1, x2, y2, sel, prop_ptr);
     modified = 1;
    }
    return modified;
}

/* The single entry point for storing a wire into xctx->wire[] ("birth door"
 * of the wire lifecycle funnel — see doc/claude/code_analysis/wire_lifecycle_census.md).
 * pos == -1 appends, pos >= 0 inserts shifting up every index >= pos; a pos
 * outside -1, 0 .. xctx->wires appends too (issue 1719, store_insert_pos()).
 * Returns the array index the wire was stored at. */
int wire_store(int pos, double x1, double y1, double x2, double y2,
               unsigned short sel, const char *prop_ptr)
{
 int n, j;
 check_wire_storage();
 pos = store_insert_pos("wire_store()", pos, xctx->wires);
 if(pos==-1) n=xctx->wires;
 else
 {
  for(j=xctx->wires;j>pos;j--)
  {
   xctx->wire[j]=xctx->wire[j-1];
  }
  n=pos;
 }
 dbg(2, "wire_store(): storing WIRE %d\n",n);
 xctx->wire[n].x1=x1;
 xctx->wire[n].y1=y1;
 xctx->wire[n].x2=x2;
 xctx->wire[n].y2=y2;
 xctx->wire[n].prop_ptr=NULL;
 xctx->wire[n].node=NULL;
 xctx->wire[n].end1=0;
 xctx->wire[n].end2=0;
 my_strdup(_ALLOC_ID_, &xctx->wire[n].prop_ptr, prop_ptr);
 xctx->wire[n].bus = 0.0;
 if(prop_ptr) {
   xctx->wire[n].bus = get_attr_val(get_tok_value(prop_ptr,"bus",0));
 }
 xctx->wire[n].sel=sel;
 set_wire_flags(&xctx->wire[n]);
 xctx->wire[n].id = ++xctx->wire_id_counter;
 if(sel == SELECTED) set_first_sel(WIRE, n, 0);
 xctx->wires++;
 return n;
}

/* Birth door for connectivity-engine wire splits (census sites B3-B6,
 * see doc/claude/code_analysis/wire_lifecycle_census.md): append a new wire that is
 * the [x1,y1]..[x0,y0] head of wire src, inheriting prop_ptr, bus, node,
 * flags and end1 from src; end2 (the split point) is a junction.
 * Hashes the new wire incrementally like all call sites do. The caller
 * updates src's own endpoint/sel/end fields and any selection bookkeeping
 * (set_first_sel / need_reb_sel_arr) afterwards.
 * Returns the new wire's array index. */
int wire_store_split(int src, double x0, double y0, unsigned short sel)
{
 int n;
 check_wire_storage();
 n = xctx->wires;
 dbg(1, "wire_store_split(): new wire %d from %d: %g %g %g %g\n",
     n, src, xctx->wire[src].x1, xctx->wire[src].y1, x0, y0);
 xctx->wire[n].x1 = xctx->wire[src].x1;
 xctx->wire[n].y1 = xctx->wire[src].y1;
 xctx->wire[n].x2 = x0;
 xctx->wire[n].y2 = y0;
 xctx->wire[n].end1 = xctx->wire[src].end1;
 xctx->wire[n].end2 = 1;
 xctx->wire[n].flags = xctx->wire[src].flags;
 xctx->wire[n].sel = sel;
 xctx->wire[n].prop_ptr = NULL;
 my_strdup(_ALLOC_ID_, &xctx->wire[n].prop_ptr, xctx->wire[src].prop_ptr);
 xctx->wire[n].bus = xctx->wire[src].bus;
 xctx->wire[n].node = NULL;
 my_strdup(_ALLOC_ID_, &xctx->wire[n].node, xctx->wire[src].node);
 xctx->wire[n].id = ++xctx->wire_id_counter; /* a split segment is a birth: fresh id;
                                              * src keeps its id (H6 semantics) */
 hash_wire(XINSERT, n, 0);  /* insertion happens at beginning of list */
 xctx->wires++;
 return n;
}

/* Death door of the wire lifecycle funnel (census sites D1-D4): delete every
 * wire for which doomed() returns nonzero, compacting the array in place
 * with an order-preserving shift. Frees prop_ptr and node of deleted wires.
 * Incremental hash maintenance is impossible here (deletions change wire
 * indexes in the array), so callers must invalidate/rebuild the wire hash
 * and any other derived state when the returned deletion count is nonzero. */
int wire_delete_compact(int (*doomed)(int n, void *arg), void *arg)
{
 int i, j = 0;
 for(i = 0; i < xctx->wires; ++i)
 {
   if((*doomed)(i, arg)) {
     ++j;
     my_free(_ALLOC_ID_, &xctx->wire[i].prop_ptr);
     my_free(_ALLOC_ID_, &xctx->wire[i].node);
     continue;
   }
   if(j) {
     xctx->wire[i-j] = xctx->wire[i];
   }
 }
 xctx->wires -= j;
 return j;
}

/* Resolve a session-stable wire id (stamped by the birth doors above) back to
 * its current array index, or -1 if no live wire carries that id (deleted,
 * or invalidated by a disk-undo restore). Deliberately a linear scan and not
 * a maintained map: the id travels inside the struct, so the array itself is
 * the authoritative id->index relation under every census mutation
 * (compaction shift, pos>=0 insert, change_elem_order swap, mem-undo bulk
 * replace, clear) with zero coherence machinery to go stale. Queries arrive
 * at Tcl/script speed over arrays of typically O(100) wires; if this ever
 * shows up in a profile, a rebuild-on-miss cache can hide behind this same
 * signature. */
int wire_index_from_id(unsigned int id)
{
 int i;
 if(id == 0) return -1;
 for(i = 0; i < xctx->wires; ++i)
 {
  if(xctx->wire[i].id == id) return i;
 }
 return -1;
}

/* Bulk-reset channel of the wire lifecycle funnel (census site Z1): free all
 * wire heap data and empty the wire array. Callers own derived-state
 * invalidation, as with the other funnel doors. */
void wire_storage_reset(void)
{
 int i;
 for(i=0;i<xctx->wires; ++i)
 {
  my_free(_ALLOC_ID_, &xctx->wire[i].prop_ptr);
  my_free(_ALLOC_ID_, &xctx->wire[i].node);
 }
 xctx->wires = 0;
}

/* ---- instance lifecycle funnel (stable-object-handles step 2) ----
 * See doc/claude/code_analysis/instance_lifecycle_census.md. Mirrors the wire funnel
 * above. Instance births are heterogeneous (place_symbol / load_inst /
 * merge_inst / move-copy each init fields differently), so there is no single
 * birth *factory* like wire_store; instead every birth funnels its count
 * increment through inst_register() (the chokepoint where identity will be
 * stamped), and the uniform death and bulk-reset idioms are funneled here. */

/* Death door of the instance lifecycle funnel (census site ID1): delete every
 * instance for which doomed() returns nonzero, compacting the array in place
 * with an order-preserving shift. Frees each deleted instance's prop_ptr,
 * node (via delete_inst_node), name, instname and lab. As with the wire death
 * door, incremental hash maintenance is impossible here (deletions change
 * instance indexes), so callers must invalidate/rebuild the instance hash and
 * other derived state when the returned deletion count is nonzero. */
int inst_delete_compact(int (*doomed)(int n, void *arg), void *arg)
{
 int i, j = 0;
 for(i = 0; i < xctx->instances; ++i)
 {
   if((*doomed)(i, arg)) {
     ++j;
     my_free(_ALLOC_ID_, &xctx->inst[i].prop_ptr);
     delete_inst_node(i);
     my_free(_ALLOC_ID_, &xctx->inst[i].pin_sel); /* transient pin selection (pin_selection.md) */
     xctx->inst[i].pin_sel_size = 0;
     my_free(_ALLOC_ID_, &xctx->inst[i].name);
     my_free(_ALLOC_ID_, &xctx->inst[i].instname);
     my_free(_ALLOC_ID_, &xctx->inst[i].lab);
     continue;
   }
   if(j) {
     xctx->inst[i-j] = xctx->inst[i];
   }
 }
 xctx->instances -= j;
 return j;
}

/* Bulk-reset channel of the instance lifecycle funnel (census site IZ1): free
 * all instance heap data and empty the instance array. Callers own
 * derived-state invalidation, as with the other funnel doors. */
void inst_storage_reset(void)
{
 int i;
 for(i = 0; i < xctx->instances; ++i)
 {
  my_free(_ALLOC_ID_, &xctx->inst[i].prop_ptr);
  my_free(_ALLOC_ID_, &xctx->inst[i].name);
  my_free(_ALLOC_ID_, &xctx->inst[i].instname);
  my_free(_ALLOC_ID_, &xctx->inst[i].lab);
  my_free(_ALLOC_ID_, &xctx->inst[i].pin_sel); /* transient pin selection (pin_selection.md) */
  xctx->inst[i].pin_sel_size = 0;
  delete_inst_node(i);
 }
 xctx->instances = 0;
}

/* Birth chokepoint of the instance lifecycle funnel: register the instance
 * just built at slot n as live (bump the count). All four birth sites
 * (place_symbol, load_inst, merge_inst, move-copy) funnel their count
 * increment through here — the single place instance identity will be stamped
 * (step-2 Phase D). Unlike wires there is no birth factory: each site fills
 * the fields itself (they diverge — symbol linking, file parse, struct copy),
 * and two sites increment mid-flow (translate / symbol_bbox need the updated
 * count), so this owns only the increment, kept at each site's existing point.
 * Slot n is the just-filled slot — xctx->instances for the append births
 * (every place_symbol caller passes pos=-1, so n == xctx->instances there too). */
void inst_register(int n)
{
 xctx->inst[n].id = ++xctx->inst_id_counter; /* session-stable identity, stamped
   * here at the one birth chokepoint the Phase C funnel created — never reused
   * within a context's lifetime, not persisted (step-2 Phase D). */
 xctx->inst[n].buried_hilight = -1; /* derived buried-net-highlight cue, none at birth;
   * recomputed in propagate_hilights(). memset() at slot growth zeroes this field, and
   * 0 is a valid style index, so it MUST be stamped here, not left to memset.
   * See doc/claude/specs/buried_net_hilight.md */
 xctx->instances++;
}

/* Resolve a session-stable instance id (stamped by inst_register above) back to
 * its current array index, or -1 if no live instance carries that id (deleted,
 * or invalidated by a disk-undo restore). Deliberately a linear scan and not a
 * maintained map, exactly like wire_index_from_id: the id travels inside the
 * struct, so the array itself is the authoritative id->index relation under
 * every census mutation (compaction shift ID1, change_elem_order swap IR2,
 * mem-undo bulk replace, clear IZ1) with zero coherence machinery to go stale.
 * Queries arrive at Tcl/script speed over arrays of typically O(100) instances;
 * a rebuild-on-miss cache can later hide behind this same signature if needed. */
int inst_index_from_id(unsigned int id)
{
 int i;
 if(id == 0) return -1;
 for(i = 0; i < xctx->instances; ++i)
 {
  if(xctx->inst[i].id == id) return i;
 }
 return -1;
}

/* ---- graphical-object lifecycle funnel (stable-object-handles step 3) ----
 * See doc/claude/code_analysis/graphical_lifecycle_census.md. rect/line/poly/arc live in
 * PER-LAYER arrays (xctx->rect[c][n] etc., count xctx->rects[c]); an object is
 * addressed by the pair (layer c, index n). As with instances there is no
 * single birth factory — store/merge/load init the structs differently — so
 * every birth funnels its per-layer count increment through gfx_register(),
 * the chokepoint where identity is stamped (Phase D). The death/bulk doors are
 * NOT funneled here: the id rides inside the struct, so the linear-scan
 * resolver stays authoritative under compaction/swap/undo with nothing to
 * stamp at death — consolidating the four type-specific delete frees is a
 * separate cleanup with no identity payoff. */

/* Birth chokepoint: register the rect/line/poly/arc just built at slot n on
 * layer c as live (bump the per-layer count). All three birth doors (store
 * factories, merge/paste, load) funnel through here. 'type' is one of
 * xRECT/LINE/POLYGON/ARC; slot n is the just-filled slot. */
void gfx_register(int type, int c, int n)
{
 switch(type) {
   case xRECT:   xctx->rect[c][n].id = ++xctx->gfx_id_counter; xctx->rects[c]++;    break;
   case LINE:    xctx->line[c][n].id = ++xctx->gfx_id_counter; xctx->lines[c]++;    break;
   case POLYGON: xctx->poly[c][n].id = ++xctx->gfx_id_counter; xctx->polygons[c]++; break;
   case ARC:     xctx->arc[c][n].id  = ++xctx->gfx_id_counter; xctx->arcs[c]++;     break;
   default: break;
 }
}

/* Resolve a session-stable graphical-object id (stamped by gfx_register above)
 * to its current location, returning the per-layer index and setting *layer_out
 * to the layer, or -1 (and *layer_out = -1) if no live object of that 'type'
 * carries the id (deleted, layer-changed -> reconstructed with a new id, or
 * invalidated by a disk-undo restore). A deliberate linear scan over ALL layers
 * of the type, not a maintained map — the id travels inside the struct so the
 * array is the authoritative id->location relation under every census mutation
 * (per-layer compaction, pos>=0 insert, change_elem_order swap, mem-undo bulk
 * replace, clear) with zero coherence machinery to go stale, exactly as for
 * wires and instances. 'type' is one of xRECT/LINE/POLYGON/ARC; the resolver is
 * type-scoped (an id belonging to another type returns -1), but the id space is
 * shared so values never collide across types. */

/* Birth chokepoint of the text lifecycle funnel (step-3, 7th type): register
 * the text just built at slot n as live and stamp its session-stable id. text
 * is a flat array, so this mirrors inst_register: all four text births
 * (create_text, merge_text, the move-copy path, load_text) funnel their count
 * increment through here. text has its own id counter (it is not a graphical
 * per-layer type), monotonic and never reused. */
void text_register(int n)
{
 xctx->text[n].id = ++xctx->text_id_counter;
 xctx->texts++;
}

/* Resolve a session-stable text id back to its current array index, or -1 if no
 * live text carries that id (deleted, or invalidated by a disk-undo restore).
 * Deliberately a linear scan, exactly like wire_index_from_id: the id rides in
 * the struct, so the flat array is the authoritative id->index relation under
 * every mutation with nothing to go stale. */
int text_index_from_id(unsigned int id)
{
 int i;
 if(id == 0) return -1;
 for(i = 0; i < xctx->texts; ++i)
 {
  if(xctx->text[i].id == id) return i;
 }
 return -1;
}

int gfx_index_from_id(int type, unsigned int id, int *layer_out)
{
 int c, i, cnt;
 if(layer_out) *layer_out = -1;
 if(id == 0) return -1;
 for(c = 0; c < cadlayers; ++c)
 {
   switch(type) {
     case xRECT:   cnt = xctx->rects[c];    break;
     case LINE:    cnt = xctx->lines[c];    break;
     case POLYGON: cnt = xctx->polygons[c]; break;
     case ARC:     cnt = xctx->arcs[c];     break;
     default:      return -1;
   }
   for(i = 0; i < cnt; ++i)
   {
     unsigned int oid;
     switch(type) {
       case xRECT:   oid = xctx->rect[c][i].id; break;
       case LINE:    oid = xctx->line[c][i].id; break;
       case POLYGON: oid = xctx->poly[c][i].id; break;
       case ARC:     oid = xctx->arc[c][i].id;  break;
       default:      oid = 0; break;
     }
     if(oid == id) { if(layer_out) *layer_out = c; return i; }
   }
 }
 return -1;
}
