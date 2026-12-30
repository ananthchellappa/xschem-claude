/* File: node_hash.c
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
static Node_hashentry *node_hash_lookup(const char *token, const char *dir,int what,int port,
       char *sig_type, char *verilog_type, char *value, char *class, const char *orig_tok)
/*    token        dir et all      what           ... action ...
 * --------------------------------------------------------------------------
 * "whatever"     "in"/"out"    0,XINSERT insert in hash table if not in and return NULL
 *                                        if already present just return entry address
 *                                        and update in/out fields sum up port field
 *                                        return NULL otherwise
 *
 * "whatever"     whatever      2,XDELETE  delete entry if found return NULL
 * "whatever"     whatever      1,XLOOKUP  only look up element, dont insert */
{
 unsigned int hashcode, index;
 Node_hashentry **preventry;
 Drivers d;

 if(token==NULL || token[0]==0 ) return NULL;
 dbg(3, "node_hash_lookup(): called with: %s dir=%s what=%d port=%d\n",
        token, dir, what, port);
 d.in=d.out=d.inout=0;
 if(dir && dir[0]) {
   if(!strcmp(dir,"in") )  d.in=1;
   else if(!strcmp(dir,"out") ) d.out=1;
   else if(!strcmp(dir,"inout") ) d.inout=1;
 }
 d.port=port;
 hashcode=str_hash(token);
 index=hashcode % HASHSIZE;
 preventry=&xctx->node_table[index];
 while(1)
 {
  if( !(*preventry) )                  /* empty slot */
  {
   if( what==XINSERT )          /* insert data */
   {
    Node_hashentry *entry = (Node_hashentry *)my_malloc(_ALLOC_ID_, sizeof( Node_hashentry ));
    entry->next = NULL;
    entry->token = entry->sig_type = entry->verilog_type =
                   entry->value = entry->class = entry->orig_tok = NULL;
    my_strdup(_ALLOC_ID_, &(entry->token),token);
    if(sig_type &&sig_type[0]) my_strdup(_ALLOC_ID_,  &(entry->sig_type), sig_type);
    if(verilog_type &&verilog_type[0]) my_strdup(_ALLOC_ID_,  &(entry->verilog_type), verilog_type);
    if(class && class[0]) my_strdup(_ALLOC_ID_,  &(entry->class), class);
    if(orig_tok && orig_tok[0]) my_strdup(_ALLOC_ID_,  &(entry->orig_tok), orig_tok);
    if(value && value[0]) my_strdup(_ALLOC_ID_,  &(entry->value), value);
    entry->d.port=d.port;
    entry->d.in=d.in;
    entry->d.out=d.out;
    entry->d.inout=d.inout;
    entry->hash=hashcode;
    *preventry=entry;
    dbg(3, "node_hash_lookup(): hashing %s : value=%s\n\n",
           entry->token, entry->value? entry->value:"<NULL>");
    dbg(3, "node_hash_lookup(): hashing %s in=%d out=%d inout=%d port=%d\n",
                token, d.in, d.out, d.inout, d.port);
   }
   return NULL; /* whether inserted or not return NULL since it was not in */
  }
  if( (*preventry) -> hash==hashcode && strcmp(token,(*preventry)->token)==0 ) /* found matching tok */
  {
   if(what==XDELETE)                /* remove token from the hash table ... */
   {
    Node_hashentry *saveptr=(*preventry)->next, *entry = *preventry;
    my_free(_ALLOC_ID_, &entry->token);
    my_free(_ALLOC_ID_, &entry->verilog_type);
    my_free(_ALLOC_ID_, &entry->sig_type);
    my_free(_ALLOC_ID_, &entry->class);
    my_free(_ALLOC_ID_, &entry->orig_tok);
    my_free(_ALLOC_ID_, &entry->value);
    my_free(_ALLOC_ID_, &entry);
    *preventry=saveptr;
    return NULL;
   }
   else /* found matching entry, return the address and update in/out count */
   {
    Node_hashentry *entry = *preventry;
    entry->d.port+=port;
    entry->d.in+=d.in;
    entry->d.out+=d.out;
    entry->d.inout+=d.inout;
    if(sig_type && sig_type[0] !='\0')
      my_strdup(_ALLOC_ID_,  &(entry->sig_type), sig_type);
    if(verilog_type && verilog_type[0] !='\0')
      my_strdup(_ALLOC_ID_,  &(entry->verilog_type), verilog_type);
    if(value && value[0] !='\0')
      my_strdup(_ALLOC_ID_,  &(entry->value), value);
    if(class && class[0] !='\0')
      my_strdup(_ALLOC_ID_,  &(entry->class), class);
    dbg(3, "node_hash_lookup(): hashing %s : value=%s\n\n",
           entry->token, entry->value? entry->value:"<NULL>");
    return entry;
   }
  }
  preventry=&(*preventry)->next; /* descend into the list. */
 }
}

/* wrapper to node_hash_lookup that handles buses */
/* warning, in case of buses return only pointer to first bus element */
Node_hashentry *bus_node_hash_lookup(const char *token, const char *dir, int what, int port,
       char *sig_type,char *verilog_type, char *value, char *class)
{
 char *start, *string_ptr, c;
 int mult;
 char *string=NULL;
 Node_hashentry *ptr1=NULL, *ptr2=NULL;

 if(token==NULL || token[0] == 0) return NULL;
 if( token[0] == '#')
 {
   my_strdup(_ALLOC_ID_, &string, token);
 }
 else
 {
   dbg(3, "bus_node_hash_lookup(): expanding node: %s\n", token);
   my_strdup(_ALLOC_ID_, &string, expandlabel(token,&mult));
   dbg(3, "bus_node_hash_lookup(): done expanding node: %s\n", token);
 }
 if(string==NULL) return NULL;
 string_ptr = start = string;
 while(1)
 {
  c=(*string_ptr);
  if(c==','|| c=='\0')
  {
    *string_ptr='\0';  /* set end string at comma position.... */
    /* insert one bus element at a time in hash table */
    ptr1=node_hash_lookup(start, dir, what,port, sig_type, verilog_type, value, class, token);
    if(!ptr2) ptr2=ptr1;
    dbg(3, "bus_node_hash_lookup(): processing node: %s\n", start);
    *string_ptr=c;     /* ....restore original char */
    start=string_ptr+1;
  }
  if(c==0) break;
  string_ptr++;
 }
 /* if something found return first pointer */
 my_free(_ALLOC_ID_, &string);
 return ptr2;
}

static void node_hash_free_entry(Node_hashentry *entry)
{
  Node_hashentry *tmp;

  while(entry) {
    tmp = entry->next;
    my_free(_ALLOC_ID_, &entry->token);
    my_free(_ALLOC_ID_, &entry->verilog_type);
    my_free(_ALLOC_ID_, &entry->sig_type);
    my_free(_ALLOC_ID_, &entry->class);
    my_free(_ALLOC_ID_, &entry->orig_tok);
    my_free(_ALLOC_ID_, &entry->value);
    my_free(_ALLOC_ID_, &entry);
    entry = tmp;
  }
}

void node_hash_free(void) /* remove the whole hash table  */
{
 int i;

 dbg(2, "node_hash_free(): removing hash table\n");
 for(i=0;i<HASHSIZE; ++i)
 {
  node_hash_free_entry( xctx->node_table[i] );
  xctx->node_table[i] = NULL;
 }
}

/* ISSUE 2408: A BUS TAP IS A CONNECTOR, NOT A CONNECTION.
 * A bus tap (type=bus_tap) takes bits off a bus: its `bus` pin stands on the bus, its `tap`
 * pin on the bits it takes, and both pins are entered in the node table with their direction
 * (set_inst_node(), netlist.c; `inout` on the symbol of the devices library). So every bit
 * of a tapped bus had one connection more than it has pins, and the bits tapped two: a
 * converter's eight outputs on T[7:0] with a tap that takes T[4:0] to a load were, for
 * traverse_node_hash(), eight nets with two connections or more, and the three bits that
 * drive nothing were not said. The same sheet wired by name says `open net: T[5]`, `T[6]`,
 * `T[7]`.
 * tap_pins_count() counts, for every net, the pins of bus taps on it, by direction, under
 * the keys `i<net>`, `o<net>` and `b<net>` (in, out, inout), reading each tap's nets as
 * bus_node_hash_lookup() entered them (a name that begins with `#` whole, any other
 * expanded). It answers the number of tap pins it counted, and makes the table only when
 * there is one. traverse_node_hash() takes those off a net's counts before it judges the net.
 * The node table itself is as it was: print_hilight_net() (hilight.c) reads the same counts
 * to tell an input from an output, and the netlist writers read nothing of them.
 * ISSUE 2409 (ruling R509): the pin of a no-connect that is of another width than its net is
 * counted here too (noconn_waives_nothing(), netlist.c): it waives nothing, so the nets it
 * sits on are judged without it. */
static int tap_pins_count(Int_hashtable *table)
{
  int i, j, rects, mult, n = 0;
  int lvs_ignore = tclgetboolvar("lvs_ignore");
  const char *type, *node, *dir;
  char *names = NULL, *key = NULL, *p, *start, c, which[2];
  Int_hashentry *e;

  which[1] = '\0';
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0 || !xctx->inst[i].node) continue;
    type = xctx->sym[xctx->inst[i].ptr].type;
    if(!type) continue;
    /* issue 2409: a no-connect of another width than its net waives nothing: its pin is
     * taken off the counts as a tap's are */
    if(strcmp(type, "bus_tap") && !(!strcmp(type, "noconn") && noconn_waives_nothing(i))) continue;
    /* an instance the format in use ignores was entered with no direction */
    if(skip_instance(i, 1, lvs_ignore)) continue;
    rects = xctx->sym[xctx->inst[i].ptr].rects[PINLAYER];
    for(j = 0; j < rects; ++j) {
      node = xctx->inst[i].node[j];
      if(!node || !node[0]) continue;
      dir = get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][j].prop_ptr, "dir", 0);
      if(!strcmp(dir, "in")) which[0] = 'i';
      else if(!strcmp(dir, "out")) which[0] = 'o';
      else if(!strcmp(dir, "inout")) which[0] = 'b';
      else continue;
      if(node[0] == '#') my_strdup2(_ALLOC_ID_, &names, node);
      else my_strdup2(_ALLOC_ID_, &names, expandlabel(node, &mult));
      if(!n) int_hash_init(table, HASHSIZE);
      for(start = p = names; ; ++p) {
        c = *p;
        if(c == ',' || c == '\0') {
          *p = '\0';
          my_free(_ALLOC_ID_, &key);
          my_mstrcat(_ALLOC_ID_, &key, which, start, NULL);
          e = int_hash_lookup(table, key, 1, XINSERT_NOREPLACE);
          if(e) e->value++;
          ++n;
          *p = c;
          start = p + 1;
        }
        if(c == '\0') break;
      }
    }
  }
  my_free(_ALLOC_ID_, &names);
  my_free(_ALLOC_ID_, &key);
  return n;
}

/* how many pins of bus taps with direction `which` (i, o, b) stand on net `token` */
static int tap_pins_on(Int_hashtable *table, char which, const char *token)
{
  char *key = NULL, w[2];
  Int_hashentry *e;
  int r;

  w[0] = which;
  w[1] = '\0';
  my_mstrcat(_ALLOC_ID_, &key, w, token, NULL);
  e = int_hash_lookup(table, key, 0, XLOOKUP);
  r = e ? e->value : 0;
  my_free(_ALLOC_ID_, &key);
  return r;
}

int traverse_node_hash()
{
 int i;
 int err = 0;
 Node_hashentry *entry;
 char str[2048]; /* 20161122 overflow safe */
 int incr_hi;
 Int_hashtable taps = {NULL, 0};
 int ntaps, d_in, d_out, d_inout, t_in, t_out, t_inout;

 incr_hi = tclgetboolvar("incr_hilight");
 ntaps = tap_pins_count(&taps); /* issue 2408 */
 for(i=0;i<HASHSIZE; ++i)
 {
  entry = xctx->node_table[i];
  while(entry)
  {
   if( !record_global_node(3, NULL, entry->token)) {
     /* issue 2408: the pins of bus taps do not count on a net that has a pin of another
      * kind: a net is open with ONE such pin, undriven with inputs alone, whatever taps
      * stand on it. A net that only taps are on has no pin to say this of, and is judged
      * by all its pins, as it always was (the tapped end of a tap that leads nowhere is
      * an open net). Issue 2409: so with a no-connect of another width than its net. */
     d_in = entry->d.in;
     d_out = entry->d.out;
     d_inout = entry->d.inout;
     if(ntaps) {
       t_in = tap_pins_on(&taps, 'i', entry->token);
       t_out = tap_pins_on(&taps, 'o', entry->token);
       t_inout = tap_pins_on(&taps, 'b', entry->token);
       if(d_in + d_out + d_inout > t_in + t_out + t_inout) {
         d_in -= t_in;
         d_out -= t_out;
         d_inout -= t_inout;
       }
     }
     if(d_out ==0  && d_inout == 0)
     {
       my_snprintf(str, S(str), "Error: undriven node: %s", entry->token);
       if(!xctx->netlist_count) bus_hilight_hash_lookup(entry->token, xctx->hilight_color, XINSERT_NOREPLACE);
       if(incr_hi) incr_hilight_color();
       statusmsg(str, 2);
       err |= 1;
     }
     else if(d_out + d_inout + d_in == 1)
     {
       my_snprintf(str, S(str), "Warning: open net: %s", entry->token);
       if(!xctx->netlist_count) bus_hilight_hash_lookup(entry->token, xctx->hilight_color, XINSERT_NOREPLACE);
       if(incr_hi) incr_hilight_color();
       statusmsg(str,2);
       if(tclgetboolvar("erc_open_net_is_error")) err |= 1;
     }
     else if(d_out >=2 && entry->d.port>=0)  /*  era d.port>=2   03102001 */
     {
       my_snprintf(str, S(str), "Warning: shorted output node: %s", entry->token);
       if(!xctx->netlist_count) bus_hilight_hash_lookup(entry->token, xctx->hilight_color, XINSERT_NOREPLACE);
       if(incr_hi) incr_hilight_color();
       statusmsg(str,2);
       if(tclgetboolvar("erc_shorted_output_is_error")) err |= 1;
     }
     else if(d_in ==0 && d_inout == 0)
     {
       my_snprintf(str, S(str), "Warning: node: %s goes nowhere", entry->token);
       if(!xctx->netlist_count) bus_hilight_hash_lookup(entry->token, xctx->hilight_color, XINSERT_NOREPLACE);
       if(incr_hi) incr_hilight_color();
       statusmsg(str,2);
     }
     else if(d_out >=2 && d_inout == 0 && entry->d.port>=0)  /*  era d.port>=2   03102001 */
     {
       my_snprintf(str, S(str), "Warning: shorted output node: %s", entry->token);
       if(!xctx->netlist_count) bus_hilight_hash_lookup(entry->token, xctx->hilight_color, XINSERT_NOREPLACE);
       if(incr_hi) incr_hilight_color();
       statusmsg(str,2);
       if(tclgetboolvar("erc_shorted_output_is_error")) err |= 1;
     }
   }
   dbg(1, "traverse_node_hash(): node: %s in=%d out=%d inout=%d port=%d\n",
        entry->token, entry->d.in, entry->d.out, entry->d.inout, entry->d.port);

   entry = entry->next;
  }
 }
 if(ntaps) int_hash_free(&taps);
 return err;
}

/* THE FOLD-COLLISION CHECK -- casemode item 14(a).
 * DECISIONS.md C2, doc/claude/specs/raw_case_mode.md section 14.
 *
 * WHAT IT IS NOT: "you named two nets similarly". Two names differing only in
 * case are two perfectly good nets, and xschem really does hold them as two --
 * node_hash_lookup() above compares with strcmp() (line 82), so `Out` and `OUT`
 * hash to two entries and every pass downstream treats them as two nets.
 *
 * WHAT IT IS: xschem and the simulator DISAGREE about how many nets the design
 * has. That is why the gate runs the way it does, and the original option text
 * had it backwards:
 *
 *   fold         ngspice sees one net,  xschem sees two  -> disagree, WARN
 *   preserve     ngspice sees one net,  xschem sees two  -> disagree, WARN
 *   distinguish  ngspice sees two nets, xschem sees two  -> agree, SILENT
 *
 * `distinguish` is the only mode that agrees with what the schematic shows, so
 * it is the one mode with nothing to report -- and a warning that fires when
 * nothing is wrong teaches people to ignore warnings.
 *
 * WARN, NEVER ERROR, and C2 gives the reason: our netlister cannot see nets
 * arriving through an `.include`d PDK file, so a blocking error built on an
 * admittedly incomplete check is a bad thing to ship. The return value is a
 * count for the caller's benefit; it is deliberately not OR-ed into `err`.
 *
 * The complement is the relayed ngspice line (spec section 14): measured on
 * build-ver_50, upstream's own warning does NOT fire at all under `fold` for a
 * collision confined to a subcircuit body, which is exactly the case this pass
 * catches, while it DOES see `.include`d cards that this pass cannot. Neither
 * one subsumes the other.
 *
 * WHAT THE USER ACTUALLY SEES, and the fix round's finding 1. The detail lines go
 * to xctx->infowindow_text (statusmsg(str, 2)), the ERC/info window every other
 * netlist warning goes to -- but that window is only DEICONIFIED when the pref
 * `show_infowindow_after_netlist` is `always` or when err != 0, and the shipped
 * default is `onerror` (xschem.tcl). A warning that (correctly, C2) leaves
 * err == 0 therefore reaches nobody through that window alone: measured, `xschem
 * netlist -erc` on a colliding design left `wm state .infotext` = withdrawn while
 * the same command on a design with a real ERC error gave `normal`. So this pass
 * does what its five siblings in traverse_node_hash() above do, and one thing
 * more:
 *
 *   1. the CANVAS CUE -- both spellings are entered in the highlight table, so
 *      the two nets are painted exactly as "open net" / "goes nowhere" paint
 *      theirs. Those two are warnings that leave err == 0 as well, so the canvas
 *      is precisely the established channel for this class, and it is the one
 *      channel the `onerror` default cannot hide. Guarded by !netlist_count like
 *      every sibling: below the top level the nets are not on the drawing.
 *   2. ONE SUMMARY LINE on the status bar (statusmsg(str, 1)) naming the count,
 *      the cell and the mode, so the highlight explains itself and the user knows
 *      to open the info window for the list. Same function, one line per level
 *      that has a collision (last writer wins on the field, and the line names
 *      its own cell so it is never ambiguous). This is not a third message
 *      channel: statusmsg() is the netlister's own, and the relay's `ciw_echo` is
 *      about a RUN, minutes later. */
int netlist_case_collision_check(void)
{
  int i, n = 0, mode;
  int incr_hi;
  Node_hashentry *entry;
  Str_hashtable fold_table = {NULL, 0};
  Str_hashentry *hit;
  char *key = NULL;
  char str[2048];

  if(!xctx) return 0;
  mode = netlist_case_mode();
  if(mode == RAW_CASE_DISTINGUISH) return 0;   /* C2: the two agree, so be silent */
  incr_hi = tclgetboolvar("incr_hilight");
  str_hash_init(&fold_table, HASHSIZE);
  for(i = 0; i < HASHSIZE; ++i) {
    entry = xctx->node_table[i];
    while(entry) {
      if(entry->token && entry->token[0]) {
        /* the fold key is ASCII-only, like every other fold key in the tree:
         * strtolower() is a tolower() loop over BYTES and there is no setlocale
         * anywhere in src/ (spec section 12's ruling). */
        my_strdup2(_ALLOC_ID_, &key, entry->token);
        strtolower(key);
        hit = str_hash_lookup(&fold_table, key, entry->token, XINSERT_NOREPLACE);
        /* A hit means some other entry already claimed this folded key. Entries
         * are unique by strcmp, so the two spellings always differ -- the
         * strcmp() below is belt and braces, not a filter for the byte-identical
         * duplicates a raw file can carry (spec section 9's D2 note). */
        if(hit && hit->value && strcmp(hit->value, entry->token)) {
          /* THE DIAGNOSTIC COMES FIRST, and that is the fix round's finding 2, not
           * a style choice: net names are unbounded and str[] is not. MEASURED on
           * a pair of 973-character names (this tree's my_snprintf is the hand
           * rolled one, util.c, which on overflow drops the whole conversion that
           * does not fit rather than cutting mid-way): with both names ahead of the
           * phrase the emitted line was 1990 chars and contained neither `differ
           * only in case` nor `(casemode=...)` -- the entire diagnostic half was
           * gone, and so was the grep every test and every user relies on. Every
           * sibling above puts its phrase first for the same reason. In this order
           * an overflow can only cost the second NAME, never the meaning. */
          my_snprintf(str, S(str),
            "Warning: (casemode=%s) net names in cell %s differ only in case and "
            "the simulator will merge them into ONE node: '%s' and '%s'",
            raw_case_mode_word(mode), get_cell(xctx->current_name, 0), hit->value, entry->token);
          statusmsg(str, 2);
          /* the canvas cue, sibling-exact (see the header comment): both spellings,
           * one colour per pair, top level only. */
          if(!xctx->netlist_count) {
            bus_hilight_hash_lookup(hit->value, xctx->hilight_color, XINSERT_NOREPLACE);
            bus_hilight_hash_lookup(entry->token, xctx->hilight_color, XINSERT_NOREPLACE);
            if(incr_hi) incr_hilight_color();
          }
          ++n;
        }
      }
      entry = entry->next;
    }
  }
  my_free(_ALLOC_ID_, &key);
  str_hash_free(&fold_table);
  /* the summary line -- the channel the `onerror` default cannot hide. Written
   * even when !has_x: statusmsg() records it in xctx->statusmsg_text before its
   * own has_x return (issue 0248), which is this half's headless seam
   * (`xschem get statusmsg`). */
  if(n) {
    my_snprintf(str, S(str),
      "Warning: (casemode=%s) %d net name pair%s in cell %s differ only in case and the simulator "
      "will merge each pair into ONE node -- highlighted; see the netlist info window for the list",
      raw_case_mode_word(mode), n, n == 1 ? "" : "s", get_cell(xctx->current_name, 0));
    statusmsg(str, 1);
  }
  dbg(1, "netlist_case_collision_check(): mode=%s collisions=%d\n", raw_case_mode_word(mode), n);
  return n;
}

void print_vhdl_signals(FILE *fd)
{
  Node_hashentry *ptr;
  int i, found;
  int mult,j;
  char *class=NULL;

  found=0;
  for(i=0;i<HASHSIZE; ++i) {
    ptr = xctx->node_table[i];
    while(ptr) {
      if(strstr(ptr->token, ".")) {
        dbg(2, "print_vhdl_signals(): record field, skipping: %s\n", ptr->token);
        ptr = ptr->next;
        continue; /* signal is a record field, no declaration */
      }
      if(ptr->d.port == 0 ) {
        found = 1;
        if(is_auto_net_name(ptr->token)) {   /* STRICT: only "#net<N>" indexes at +4 (issue 0156) */
          mult=get_unnamed_node(3, 0,  atoi((ptr->token)+4) );
        }
        else {
          mult=1;
        }
        dbg(2, "print_vhdl_signals(): node: %s mult: %d value=%s \n\n",
              ptr->token,mult, ptr->value?ptr->value:"<NULL>");
        if( ptr->class && ptr->class[0] )
          my_strdup(_ALLOC_ID_, &class, ptr->class);
        else
          my_strdup(_ALLOC_ID_, &class, "signal");
        if(mult>1) {
          for(j=mult-1;j>=0;j--) {
            fprintf(fd, "%s %s[%d] : ", class, ptr->token[0]=='#' ? ptr->token+1 : ptr->token,j);
            if(ptr->sig_type && ptr->sig_type[0]) {
              fprintf(fd, "%s", ptr->sig_type);
            }
            else {
             fprintf(fd, "std_logic");
            }
            if(ptr->value && ptr->value[0]) fprintf(fd, " := %s ", ptr->value);
            fprintf(fd, " ; %s\n", ptr->orig_tok);
          }
        }
        else {
          fprintf(fd, "%s %s : ", class, ptr->token[0]=='#' ? ptr->token+1 : ptr->token);
          if(ptr->sig_type && ptr->sig_type[0]) {
            fprintf(fd, "%s", ptr->sig_type);
          }
          else {
            fprintf(fd, "std_logic");
          }
          if(ptr->value && ptr->value[0]) fprintf(fd, " := %s ", ptr->value);
          fprintf(fd, " ; %s\n", ptr->orig_tok);
        }
      }
      ptr = ptr->next;
    }
  }
  if(found) fprintf(fd, "\n" );
  my_free(_ALLOC_ID_, &class);
}



void print_verilog_signals(FILE *fd)
{
  Node_hashentry *ptr;
  int i, found;
  int mult,j;

  dbg(2, " print_verilog_signals(): entering routine\n");
  found=0;
  for(i=0;i<HASHSIZE; ++i) {
    ptr = xctx->node_table[i];
    while(ptr) {
      if(ptr->d.port == 0 ) {
        found = 1;
        if(is_auto_net_name(ptr->token)) {   /* STRICT: only "#net<N>" indexes at +4 (issue 0156) */
         mult=get_unnamed_node(3, 0,  atoi((ptr->token)+4) );
        }
        else {
         mult=1;
        }
        dbg(2, " print_verilog_signals(): node: %s mult: %d value=%s \n\n",
               ptr->token,mult, ptr->value?ptr->value:"<NULL>");
        if(mult>1) {
          for(j=mult-1;j>=0;j--) {
            if(ptr->verilog_type && ptr->verilog_type[0]) {
              fprintf(fd, "%s ", ptr->verilog_type);
            }
            else {
              fprintf(fd, "wire ");
            }
            fprintf(fd, "%s[%d] ", ptr->token[0]=='#' ? ptr->token+1 : ptr->token,j);
            if(ptr->value && ptr->value[0]) fprintf(fd, "= %s ", ptr->value);
            fprintf(fd, "; // %s\n", ptr->orig_tok);
          }
        }
        else {
          if(ptr->verilog_type && ptr->verilog_type[0]) {
            fprintf(fd, "%s ", ptr->verilog_type);
          } else {
            fprintf(fd, "wire ");
          }
          fprintf(fd, "%s ", ptr->token[0]=='#' ? ptr->token+1 : ptr->token);
          if(ptr->value && ptr->value[0]) fprintf(fd, "= %s ", ptr->value);
          fprintf(fd, "; // %s\n", ptr->orig_tok);
        }
      }
      ptr = ptr->next;
    }
  }
  if(found) fprintf(fd, "\n" );
}

void list_nets(char **result)
{
  Node_hashentry *ptr;
  int i;
  int netlist_lvs_ignore=tclgetboolvar("lvs_ignore");
  char *type = NULL;
  int mult, k;
  char *pin_node = NULL;
  char *p_n_s1, *p_n_s2, *lab;

  prepare_netlist_structs(1);
  for(i = 0; i < xctx->instances; i++) {
    if(skip_instance(i, 0, netlist_lvs_ignore)) continue;
    my_strdup(_ALLOC_ID_, &type,(xctx->inst[i].ptr+ xctx->sym)->type);
    if(type && xctx->inst[i].node && IS_PIN(type)) {
      my_strdup2(_ALLOC_ID_, &pin_node, expandlabel(xctx->inst[i].lab, &mult));
      p_n_s1 = pin_node;
      for(k = 1; k <= mult; ++k) {
        lab = my_strtok_r(p_n_s1, ",", "", 0, &p_n_s2);
        p_n_s1 = NULL;
        /* my_mstrcat() reads a NULL argument as its END-OF-LIST SENTINEL, not as empty
         * data, so a NULL `lab` here would append only "{" and drop the rest of the row --
         * `result` goes straight to Tcl (scheduler.c:6338) and the caller gets an unbalanced
         * brace that kills any llength/foreach over it. `lab` IS NULL whenever the token
         * cursor runs dry before `mult` is exhausted: an empty inst.lab expands to "" with
         * mult == 1 (parselabel.l:105-113), and my_strtok_r returns NULL for a token-less
         * string (util.c:189).
         *
         * DROP the row rather than emit `{ <type>}`: this output is consumed as {name type}
         * TUPLES (tests/stable_handles/net_body.tcl NC1a asserts llength == 2 per row), and
         * a row with an empty name has llength 1 -- that would trade an unbalanced brace for
         * a malformed tuple in the same consumer. A pin with no name is not a net.
         * See doc/claude/issues/0180-list-nets-null-token-truncates-tcl-list.md */
        if(!lab) continue;
        my_mstrcat(_ALLOC_ID_, result, "{", lab, " ", type, "}\n", NULL);
      }
    }
    if(pin_node) my_free(_ALLOC_ID_, &pin_node);
  }
  if(type) my_free(_ALLOC_ID_, &type);

  for(i=0;i<HASHSIZE; ++i) {
    ptr = xctx->node_table[i];
    while(ptr) {
      if(!ptr->d.port) {
        my_mstrcat(_ALLOC_ID_, result,
          "{", ptr->token, " ", "net", "}\n", NULL);
      }
      ptr = ptr->next;
    }
  }
}

