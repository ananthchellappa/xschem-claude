/* File: hilight.c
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

static unsigned int hi_hash(const char *tok)
{
  register unsigned int hash = 5381;
  register char *str;
  register int c;

  if(xctx->sch_path_hash[xctx->currsch] == 0) {
    str=xctx->sch_path[xctx->currsch];
    while ( (c = (unsigned char)*str++) ) {
      hash += (hash << 5) + c;
    }
    xctx->sch_path_hash[xctx->currsch] = hash;
  } else {
    hash = xctx->sch_path_hash[xctx->currsch];
  }
  while ( (c = (unsigned char)*tok++) ) {
    hash += (hash << 5) + c;
  }
  return hash;
}

static void hilight_hash_free_entry(Hilight_hashentry *entry)
{
  Hilight_hashentry *tmp;
  while(entry) {
    tmp = entry->next;
    my_free(_ALLOC_ID_, &entry->token);
    my_free(_ALLOC_ID_, &entry->path);
    my_free(_ALLOC_ID_, &entry);
    entry = tmp;
  }
}

static void hilight_hash_free(void) /* remove the whole hash table  */
{
 int i;

 dbg(2, "hilight_hash_free(): removing hash table\n");
 for(i=0;i<HASHSIZE; ++i)
 {
  hilight_hash_free_entry( xctx->hilight_table[i] );
  xctx->hilight_table[i] = NULL;
 }
}

/* Monotonic apply-order counter for the buried-net cue (see compute_buried_hilights).
 * Bumped each time a highlight entry's value is set, so the most recently applied
 * buried net can be identified by max seq. Process-global ordering is sufficient;
 * copy_hilights() carries the stamp across descend so recency survives. */
static unsigned int hilight_apply_seq = 0;

/* Screen-px outset of the buried-net cue rectangle beyond the symbol bbox. Shared by the
 * draw (draw_hilight_net) and the animation redraw-region scan (scan_animating_hilights) so
 * the region always fully covers what's drawn. See doc/claude/specs/buried_net_hilight.md */
#define BURIED_CUE_OUTSET_PX 4.0

static Hilight_hashentry *hilight_hash_lookup(const char *token, int value, int what)
/*    token           what       ... what ...
 * --------------------------------------------------------------------------
 * "whatever"         XINSERT    insert in hash table if not in and return NULL. If already present update
 *                               value if not NULL, retun new value, return NULL otherwise
 * "whatever"  XINSERT_NOREPLACE same as XINSERT but do not replace existing value, return NULL if not found.
 * "whatever"         XDELETE    delete entry if found, return NULL
 * "whatever"         XLOOKUP    only look up element, dont insert, return NULL if not found.
 */
{
  unsigned int hashcode, index;
  Hilight_hashentry **preventry;

  if(token==NULL) return NULL;
  hashcode=hi_hash(token);
  index=hashcode % HASHSIZE;
  preventry=&xctx->hilight_table[index];
  while(1) {
    if( !(*preventry) ) { /* empty slot */
      size_t lent = strlen(token) + 1;
      size_t lenp = strlen(xctx->sch_path[xctx->currsch]) + 1;
      if( what==XINSERT || what == XINSERT_NOREPLACE) { /* insert data */
        Hilight_hashentry *entry = (Hilight_hashentry *)my_malloc(_ALLOC_ID_, sizeof( Hilight_hashentry ));
        entry->next = NULL;
        entry->token = my_malloc(_ALLOC_ID_, lent);
        memcpy(entry->token, token, lent);
        entry->path = my_malloc(_ALLOC_ID_, lenp);
        memcpy(entry->path, xctx->sch_path[xctx->currsch], lenp);
        entry->oldvalue = value-1000; /* no old value, set different value anyway*/
        entry->value = value;
        entry->time = xctx->hilight_time;
        entry->seq = ++hilight_apply_seq; /* recency stamp for the buried-net cue */
        entry->own = 0; /* issue 1918: hilight_inst_own() says otherwise */
        entry->hash = hashcode;
        *preventry = entry;
        xctx->hilight_nets = 1; /* some nets should be hilighted ....  07122002 */
      }
      return NULL; /* whether inserted or not return NULL since it was not in */
    }
    if( (*preventry) -> hash==hashcode && !strcmp(token,(*preventry)->token) &&
         !strcmp(xctx->sch_path[xctx->currsch], (*preventry)->path)  ) { /* found matching tok */
      if(what==XDELETE) {              /* remove token from the hash table ... */
        Hilight_hashentry *saveptr;
        saveptr=(*preventry)->next;
        my_free(_ALLOC_ID_, &(*preventry)->token);
        my_free(_ALLOC_ID_, &(*preventry)->path);
        my_free(_ALLOC_ID_, &(*preventry));
        *preventry=saveptr;
      } else if(what == XINSERT ) {
        (*preventry)->oldvalue =(*preventry)->value;
        (*preventry)->value = value;
        (*preventry)->time=xctx->hilight_time;
        (*preventry)->seq = ++hilight_apply_seq; /* re-applied: refresh recency */
      }
      return (*preventry); /* found matching entry, return the address */
    }
    preventry=&(*preventry)->next; /* descend into the list. */
  }
}

/* wrapper function to hash highlighted instances, avoid clash with net names */
Hilight_hashentry *inst_hilight_hash_lookup(int i,  int value, int what)
{
  const char *token = xctx->inst[i].instname;
  char *inst_tok = NULL;
  size_t len = strlen(token) + 3; /* token plus two more character and \0 */
  int label = 0;
  Hilight_hashentry *entry;
  if(IS_LABEL_SH_OR_PIN( (xctx->inst[i].ptr+xctx->sym)->type )) label = 1;
  dbg(1, "inst_hilight_hash_lookup: token=%s value=%d what=%d\n", token, value, what);
  inst_tok = my_malloc(_ALLOC_ID_, len);
  /* instance name uglyfication: add a space at beginning so it will never match a valid net name */
  /* use 2 spaces for pins/labels to distinguish from other instances */
  if(label) my_snprintf(inst_tok, len, "  %s", token);
  else my_snprintf(inst_tok, len, " %s", token);
  entry = hilight_hash_lookup(inst_tok, value, what);
  my_free(_ALLOC_ID_, &inst_tok);
  return entry;
}

/* issue 1918: THE USER HIGHLIGHTS INSTANCE `i` BY ITSELF, in colour `value` (the selected
 * device and the highlight key or command, `xschem hilight_instname`, a search that
 * highlights what it finds). The row is entered as before, and marked as the user's own.
 *
 * The table could not tell such a row from the one propagate_hilights() and drill_hilight()
 * enter for a device that takes the colour of a net it sits on (`highlight=true` with the
 * option en_hilight_conn_inst), nor from the one they enter for a net label or a pin. So the
 * first pass that cleared a net took the user's highlight with it, and so did every reload
 * of the sheet (the way back from a descend, an undo, a netlist), which sets the colours
 * again from the nets alone.
 *
 * A row that stood there because of a net becomes the user's, in the user's colour; a row
 * that was the user's already keeps the colour it has (a highlight is not replaced by a
 * second one, as for a net). The caller sets inst[i].color. */
void hilight_inst_own(int i, int value)
{
  Hilight_hashentry *entry;
  inst_hilight_hash_lookup(i, value, XINSERT_NOREPLACE);
  entry = inst_hilight_hash_lookup(i, 0, XLOOKUP);
  if(!entry || entry->own) return;
  entry->value = value;
  entry->own = 1;
}

/* issue 1918: the colour of the user's own highlight of instance `i` in *value, and 1; or 0
 * when the user did not highlight it by itself. */
static int hilight_inst_own_value(int i, int *value)
{
  Hilight_hashentry *entry = inst_hilight_hash_lookup(i, 0, XLOOKUP);
  if(!entry || !entry->own) return 0;
  *value = entry->value;
  return 1;
}

/* warning, in case of buses return only pointer to first found bus element */
Hilight_hashentry *bus_hilight_hash_lookup(const char *token, int value, int what)
{
  char *start, *string_ptr, c;
  char *string=NULL;
  Hilight_hashentry *ptr1=NULL, *ptr2=NULL;
  int mult;

  dbg(1, "bus_hilight_hash_lookup(): token=%s value=%d what=%d\n",
       token ? token : "<NULL>", value, what);
  xctx->some_nets_added = 0;
  if(token==NULL) return NULL;
  /* if( token[0] == '#' || !strpbrk(token, "*[],.:")) { */
  if( token[0] == '#' || !strpbrk(token, "*,.:")) {
    dbg(2, "bus_hilight_hash_lookup(): inserting: %s, value:%d\n", token, value);
    ptr1=hilight_hash_lookup(token, value, what);
    if(!ptr1) xctx->some_nets_added = 1;
    return ptr1;
  }
  my_strdup(_ALLOC_ID_, &string, expandlabel(token,&mult));
  if(string==NULL) {
    return NULL;
  }
  string_ptr = start = string;
  while(1) {
    c=(*string_ptr);
    if(c==','|| c=='\0') {
      *string_ptr='\0';  /* set end string at comma position.... */
      /* insert one bus element at a time in hash table */
      dbg(2, "bus_hilight_hash_lookup(): inserting: %s, value:%d\n", start,value);
      ptr1=hilight_hash_lookup(start, value, what);
      if(!ptr1) xctx->some_nets_added = 1;
      if(ptr1 && !ptr2) {
        ptr2=ptr1; /*return first non null entry */
        if(what==XLOOKUP) break; /* 20161221 no need to go any further if only looking up element */
      }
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

/* highlight an arbitrary hierarchic net */
Hilight_hashentry *hier_hilight_hash_lookup(const char *token, int value, const char *path, int what)
{
  Hilight_hashentry *entry;
  char *oldpath = xctx->sch_path[xctx->currsch];
  xctx->sch_path_hash[xctx->currsch] = 0;
  xctx->sch_path[xctx->currsch] = NULL;
  my_strdup2(_ALLOC_ID_, &xctx->sch_path[xctx->currsch], path);
  entry = bus_hilight_hash_lookup(token, value, what);
  my_free(_ALLOC_ID_, &xctx->sch_path[xctx->currsch]);
  xctx->sch_path[xctx->currsch] = oldpath;
  xctx->sch_path_hash[xctx->currsch] = 0;
  return entry;
}

/* copy hilight hash table to new created schematic. Used for Alt-e descend */
void copy_hilights(void)
{
  int i;
  Hilight_hashentry **entry, **new_entry;
  Xschem_ctx *old_xctx = get_old_xctx();

  /* ISSUE 1492 (row corrected): there may be no previous context to copy FROM.
   * `old_xctx` (xinit.c) is set only when a window or tab switch happens, so it is NULL
   * in any session that has never opened a second one, and the loop below dereferenced it
   * unconditionally. This is NOT a display defect -- it crashes identically with a full
   * GUI and has_x 1, and this function touches no X call at all; 1492 pairs it with
   * create_gc() by a transcription slip that the item-A map re-took and corrected. The
   * Tcl-reachable route (`xschem copy_hilights`) reports the refusal through the error
   * path in scheduler.c; this guard covers any future C caller.
   * See doc/claude/issues/1492-*.md */
  if(!old_xctx) return;

  for(i=0;i<HASHSIZE; ++i) {
    entry = &old_xctx->hilight_table[i];
    new_entry = &xctx->hilight_table[i];
    while(entry && *entry) {
      Hilight_hashentry *new = (Hilight_hashentry *)my_calloc(_ALLOC_ID_, 1, sizeof( Hilight_hashentry ));

      if(*new_entry) (*new_entry) = new;
      xctx->hilight_nets = 1;

      my_strdup2(_ALLOC_ID_, &(new->token), (*entry)->token);
      my_strdup2(_ALLOC_ID_, &(new->path), (*entry)->path);
      new->hash = (*entry)->hash;
      new->oldvalue = (*entry)->oldvalue;
      new->value = (*entry)->value;
      new->time = (*entry)->time;
      new->seq = (*entry)->seq; /* preserve buried-cue recency across descend copy */
      new->own = (*entry)->own; /* issue 1918 */
      new->next = NULL;

      *new_entry = new;
      entry = &(*entry)->next;
      new_entry = &(*new_entry)->next;
    }
    if(*new_entry) (*new_entry)->next = NULL;
  }
}

/* what:
 *  1: list only nets
 *  2: list only intances
 *  3: list all
 */
void display_hilights(int what, char **str)
{
  int i;
  int first = 1;
  int instance = 0;
  const char *ptr;
  Hilight_hashentry *entry;
  for(i=0;i<HASHSIZE; ++i) {
    entry = xctx->hilight_table[i];
    while(entry) {
      ptr = entry->token;
      if(ptr[0] == ' ' && ptr[1] == ' ' ) goto skip; /* do not list net labels / pins / net_show */
      if(ptr[0] == ' ') instance = 1;
      else instance = 0;
      dbg(1, "what=%d, instance=%d, token=%s\n", what, instance, ptr);
      if( ((what & 1) && !instance)  || ((what & 2) && instance) ) {
        if(instance) ptr++; /* skip uglyfication space */
        if(!first) my_strcat(_ALLOC_ID_, str, " ");
        my_strcat(_ALLOC_ID_, str,"{");
        my_strcat(_ALLOC_ID_, str, entry->path+1);
        my_strcat(_ALLOC_ID_, str, ptr);
        my_strcat(_ALLOC_ID_, str,"}");
        first = 0;
      }
      skip:
      entry = entry->next;
    }
  }
}

static int there_are_hilights()
{
  register int i;
  register xInstance * inst =  xctx->inst;
  register Hilight_hashentry **hiptr = xctx->hilight_table;
  for(i=0;i<HASHSIZE; ++i) {
    if(hiptr[i]) return 1;
  }
  for(i = 0; i < xctx->instances; ++i) {
    if(inst[i].color != -10000) return 1;
  }
  return 0;
}

/* ===========================================================================
 * THE CASE A CROSS-PROBE QUERY IS SPELLED IN -- casemode batch item 4.
 * doc/claude/specs/raw_case_mode.md section 11, PLAN.md section 3b item 4.
 * ===========================================================================
 * Ctrl-K ("highlight and send to the waveform viewer") and Ctrl-Shift-X
 * (create_plot_cmd) build a query out of the SCHEMATIC's own spelling and hand
 * it to a plotter: our own graph, gaw, or bespice. Every one of those queries
 * used to be strtolower()ed unconditionally, which was right only while
 * read_dataset() folded every stored name too -- item 1 deleted that fold, so a
 * `preserve` database now really does hold v(MidNode) and a lowercased query
 * reaches it only through get_raw_index()'s folded rung, which `distinguish`
 * switches OFF (spec sections 2 and 9). Folding a query into a database that
 * was told not to fold is how a cross-probe silently plots nothing.
 *
 * FOUR input states, not two (DECISIONS.md B2b), in this rank order:
 *   1. the four ranked sources answer `fold`      -> lowercase, as before
 *      ... `preserve` / `distinguish` / `upper`   -> send the schematic's own
 *                                                    spelling, verbatim
 *   2. they answer `unknown` but the LOOKUP IS CASE-SENSITIVE
 *                                                 -> treat as `distinguish`
 *   3. they answer `unknown` and it is not        -> the GLOBAL FLOOR
 *                                                    (sim_case_mode, default
 *                                                    fold) decides
 *
 * WHY case_sensitive IS RANKED HERE AND NOT HIGHER, which is the whole of it.
 * `Raw.case_sensitive` is set by exactly one thing -- `xschem raw read ... -case
 * distinguish` -- and it does exactly one thing: it switches OFF rung 2 of
 * get_raw_index(), the folded rung that rescues a wrong-case query (spec
 * sections 2 and 9). So on such a database a folded query is not "probably
 * fine", it is unrescuable, and raw_add_vector() turns the miss into a silent
 * all-zero column (0418). That makes it far too strong to sit under a global
 * default the user may never have looked at -- so it BEATS THE FLOOR.
 *
 * But it is weaker than the four sources, and the difference is measurable, not
 * stylistic. `case_sensitive` is a statement about the LOOKUP; the four sources
 * read the file's actual BYTES. Read tr_fold.raw (which holds v(in), v(midnode),
 * i(vs)) with `-case distinguish` and the two disagree: the lookup will not
 * fold, and the stored names are folded. There the folded query is the ONLY one
 * that resolves --
 *     xschem raw index {v(midnode)} ->  2        the folded query hits
 *     xschem raw index {v(MidNode)} -> -1        the verbatim one cannot
 * -- so a blanket "never fold when case_sensitive" would break the very case it
 * was written to protect. Evidence about the bytes wins; check `CS83`.
 *
 * THE FLOOR is legitimate here and nowhere near the file resolver: item 3 ruled
 * that `sim_case_mode` may never leak into a *file's* verdict, because that
 * would assert a fact about somebody else's bytes. A cross-probe is a request
 * about a RUN's data -- "which spelling will the thing I am about to talk to
 * understand?" -- which is exactly what the floor answers, and it is the only
 * answer available when gaw is reading a file we never loaded.
 *
 * PERFORMANCE. raw_resolve_case_mode()'s third source walks every instance and
 * wire of the schematic: 147 ms at 2000 instances x 500 names (item 3 receipt
 * section 5), now primed once at raw-read time (Raw.sch_case_mode). So it is
 * resolved ONCE PER GESTURE, and only for the viewers that can actually use the
 * answer -- never once per selected net, and never from a redraw.
 * hilight_graph_node() is on the redraw path and deliberately takes no mode at
 * all (section 11 of the spec). */
static int hilight_sender_case_mode(void)
{
  int mode = raw_resolve_case_mode(xctx->raw, NULL);
  if(mode != RAW_CASE_UNKNOWN) return mode;
  if(xctx->raw && xctx->raw->case_sensitive) return RAW_CASE_DISTINGUISH;
  return sim_case_mode_floor();
}

/* 1 when a query built from the schematic's spelling must be lowercased. */
static int sender_folds_lower(int case_mode)
{
  return case_mode == RAW_CASE_FOLD;
}

/* 1 when the Xyce arm of create_plot_cmd() must UPPERCASE. That arm asserts in
 * code what section 5 declined to assert about a *file* -- "Xyce uppercases" --
 * and the two are reconciled rather than left contradicting each other:
 *   - section 5 is about identifying an unknown file. There is no measured way
 *     to do it, so a destructive fold gated on a guess was refused.
 *   - here the simulator's identity is not guessed: `sim_is_xyce` reports the
 *     CONFIGURED simulator command, a property of the session the user set up.
 * So the convention survives as a FALLBACK, not as an assertion: positive
 * evidence that this database keeps its case (preserve/distinguish) overrides
 * it, and `upper` -- the verdict the schematic comparison reaches when a net
 * drawn MidNode arrived as V(MIDNODE) -- confirms it. Unverified Xyce stays
 * exactly as it was whenever nothing is known, so this changes no behaviour on
 * the path nobody has measured. */
static int sender_folds_upper(int case_mode)
{
  return case_mode != RAW_CASE_PRESERVE && case_mode != RAW_CASE_DISTINGUISH;
}

/* NGSPICE'S HIERARCHICAL-CURRENT PREFIX, AND IT IS NOT ALWAYS `v.`.
 *
 * A subcircuit device current is written by ngspice as
 * `i(<L>.<path>.<device>)` where <L> is the DEVICE'S OWN FIRST CHARACTER, not a
 * fixed letter -- and case-folding applies to the constructed name as a whole.
 * Measured 2026-08-16 on the batch's case-capable build (ver_50,
 * /home/qflow/dev/ngspice_test/build-ver_50/src/ngspice), one `.subckt SubX`
 * holding one vsource, bare `write`:
 *
 *   deck says `Vs`  -D casemode=fold        ->  i(v.x1.vs)
 *   deck says `Vs`  -D casemode=preserve    ->  i(V.X1.Vs)     <- UPPERCASE V.
 *   deck says `Vs`  -D casemode=distinguish ->  i(V.X1.Vs)
 *   deck says `vs`  -D casemode=preserve    ->  i(v.X1.vs)     <- lowercase v.
 *   deck says `vs`  -D casemode=distinguish ->  i(v.X1.vs)
 *
 * The prefix therefore TRACKS THE TOKEN and needs no mode branch of its own:
 * take the first character of the token as this sender is about to emit it.
 * Under `fold` the token is already lowercased, so this yields the literal `v.`
 * the code emitted before item 4 -- byte-for-byte unchanged on the stock path.
 * Under `preserve`/`distinguish` it yields whatever ngspice will have written.
 *
 * The earlier claim here -- "`v.` is ngspice's own prefix, not a user name, so
 * it stays lowercase in every mode" -- was FALSE and is deleted, not softened:
 * it sent `i(v.X1.Vs)` into a database holding `i(V.X1.Vs)`, which resolves to
 * -1 under `distinguish` (rung 2 off) and only by luck under `preserve`. For
 * gaw, which has no folded rung at all, it was wrong in both. Checks
 * `CS72`/`CS72b`/`CS75`/`CS75b`. */
static const char *sender_current_prefix(const char *t, char *buf)
{
  buf[0] = (t && t[0]) ? t[0] : 'v';
  buf[1] = '.';
  buf[2] = '\0';
  return buf;
}

int hilight_graph_node(const char *node, int col)
{
  int current = 0;
  const char *path;
  const char *path3;
  const char *path_skip;
  int skip = 0;
  char *path2 = NULL;
  char *n = NULL;
  char *nptr, *ptr, *ptr2;
  Hilight_hashentry  *entry;
  int start_level = sch_waves_loaded();

  path_skip = path = xctx->sch_path[xctx->currsch];
  path_skip++; /* skip initial '.' */
  /* skip path components that are above the level where raw file was loaded */
  while(*path_skip && skip < start_level) {
    if(*path_skip == '.') skip++;
    ++path_skip;
  }

  my_strdup2(_ALLOC_ID_, &n, node);
  nptr = n;

  dbg(1, "hilight_graph_node(): path_skip=%s, %s: %d\n", path_skip, node, col);
  /* THE RECEIVER-SIDE TWIN of get_raw_index()'s rung 4 -- casemode item 4,
   * spec section 11. A graph's node= is a simulator name and this turns it back
   * into a (path, net-or-device) pair. It had the two defects item 2 fixed on
   * the reader side, plus one item 2 could not have:
   *
   *  ANCHORED. strstr() matched the prefix at ANY offset while nptr advanced a
   *  fixed 2 or 4 from the START, so a hit anywhere else sliced the name at the
   *  wrong place -- the same shape as the old `strstr(inode, "i(v.x")` whose
   *  rewrite clobbered inode[2..3] regardless (spec section 9).
   *
   *  CASE-BLIND, not case-ENUMERATED. The six arms spelled out pure-lower and
   *  pure-UPPER only, so a MIXED `i(V.X1.Vd)` fell through to the `i(` arm and
   *  advanced 2 instead of 4: path `.V.X1.` instead of `.X1.`. Before item 1
   *  that spelling was unreachable; under `preserve` it is what a case-capable
   *  ngspice writes, and item 4's senders now emit it.
   *
   *  FOUR characters, not the reader's five, and that is NOT the same
   *  disagreement. Both drop the two characters `v.`; the reader keeps the `x`
   *  because it REWRITES `i(v.x` -> `i(x` and needs it in the result, while
   *  this arm SKIPS the prefix and hands the rest on. Requiring the `x` here
   *  would push `i(v.foo)` into the `i(` arm, which then splits a bogus path
   *  component `v` off the front of it -- strictly worse than treating it as
   *  the current of `foo`. See the spec for the round trip against
   *  send_current_to_graph(), which is what writes these names.
   *
   * NO MODE HERE, deliberately: this is called per graph node per REDRAW
   * (draw.c, auto_hilight_graph_nodes) and must not touch the uncached
   * resolver. It is a parse, and the parse is the same in every mode. */
  if(!my_strncasecmp(n, "i(v.", 4)) {current = 1; nptr += 4;}
  else if(!my_strncasecmp(n, "i(", 2)) {current = 1; nptr += 2;}
  else if(!my_strncasecmp(n, "v(", 2)) {nptr += 2;}
  if((ptr = strrchr(n, ')'))) *ptr = '\0';

  if((ptr2 = strrchr(nptr, '.'))) {
    *ptr2 = '\0';
    path3 = nptr;
    nptr = ptr2 + 1;
    if(!strstr(path_skip, path3))
      my_mstrcat(_ALLOC_ID_, &path2, path, path3, ".", NULL);
    else
      my_strdup2(_ALLOC_ID_, &path2, path);
  }
  else {
    my_strdup2(_ALLOC_ID_, &path2, path);
  }
  if(current) {
    nptr--;
    *nptr = ' ';
  }
  entry = hier_hilight_hash_lookup(nptr, -col, path2, XLOOKUP);
  if(!entry || entry->value != -col ) {
    hier_hilight_hash_lookup(nptr, -col, path2, XINSERT);
    dbg(1, "hilight_graph_node(): propagate_hilights(), col=%d\n", col);
    propagate_hilights(1, 0, XINSERT_NOREPLACE);
  }
  my_free(_ALLOC_ID_, &n);
  my_free(_ALLOC_ID_, &path2);
  return 1;
}

/* by default:
 * xctx->active_layer[0] = 7
 * xctx->active_layer[1] = 8
 * xctx->active_layer[2] = 10  if 9 is disabled it is skipped
 * ...
 * if a layer is disabled (not viewable) it is skipped
 * xctx->n_active_layers is the total number of layers for hilights.
 * standard xschem conf: cadlayers=22, xctx->n_active_layers=15 if no disabled layers.
 */
static int net_hilight_style_animates(NetHilightStyle *st); /* defined with the Pass 2a/2b code below */
static double net_hilight_compute_dash_period(NetHilightStyle *st); /* caches st->period at build */

/* Cheap global predicate for net_hilight_anim_update()'s short-circuit (issue 0032): nonzero iff
 * the LAST-built style table contains at least one animating (blink or marching) style. The source
 * net_hilight_style var is global, so this is window-independent; recomputed at the end of every
 * build_net_hilight_styles(). When 0 (the default table has no blink/march styles), no highlight in
 * any window can animate, so the per-window borrow+scan fan-out is skipped entirely. */
static int net_hilight_has_anim_style = 0;

/* free the current style table (styles hold no heap members) */
static void free_net_hilight_styles(void)
{
  my_free(_ALLOC_ID_, &xctx->net_hilight_style);
  xctx->n_net_hilight_styles = 0;
}

/* layer-derived default table: one style per active layer (color_layer=active_layer[i]),
 * width 1, solid. Reproduces the legacy layer-color cycling, so highlighting is unchanged
 * when the user provides no 'net_hilight_style' table. */
static void default_net_hilight_styles(void)
{
  int i, n = xctx->n_active_layers > 0 ? xctx->n_active_layers : 1;
  xctx->net_hilight_style = my_calloc(_ALLOC_ID_, n, sizeof(NetHilightStyle));
  xctx->n_net_hilight_styles = n;
  for(i = 0; i < n; ++i) {
    NetHilightStyle *s = &xctx->net_hilight_style[i];  /* my_calloc zeroes the rest */
    s->index = i;
    s->color_layer = (xctx->n_active_layers > 0) ? xctx->active_layer[i]
                                                 : (cadlayers > 5 ? 5 : cadlayers - 1);
    s->width = 1;
  }
}

/* Emit a one-line net_hilight_style warning to the log and, if the GUI is up, the CIW.
 * msg must be engine-controlled text (it is substituted into the eval, so it must not
 * contain Tcl-special chars) — all callers build it from integers only. */
static void hilight_style_warn(const char *msg)
{
  dbg(0, "%s\n", msg);
  if(has_x) tclvareval("if {[info procs ciw_echo] ne {}} {ciw_echo {", msg, "}}", NULL);
}

/* Materialize the layer-derived default table into the 'net_hilight_style' Tcl variable so
 * the user can inspect the active highlight setup and edit individual rows
 * (`lset net_hilight_style 2 {...}; xschem update_net_hilight_style`) without first having
 * to reproduce the default. Called only when the variable is EMPTY (see
 * build_net_hilight_styles), so it writes the variable once rather than churning it on
 * every per-context rebuild. Default styles are layer-colored, width 1, solid, so each row
 * is the fixed form {index layer 1 {} 0 0 none 0}. Once materialized the variable is a
 * normal table and is no longer regenerated on layer changes; set it back to {} + update
 * to re-derive from the current active layers. */
static void publish_net_hilight_styles_to_tcl(void)
{
  int i, n = xctx->n_net_hilight_styles, off = 0;
  size_t sz;
  char *s;
  if(!interp || n <= 0) return;
  sz = (size_t)n * 40 + 1;          /* "  {NNN LLL 1 {} 0 0 none 0}\n" is well under 40 */
  s = my_malloc(_ALLOC_ID_, sz);
  for(i = 0; i < n; ++i) {
    NetHilightStyle *st = &xctx->net_hilight_style[i];
    off += my_snprintf(s + off, sz - off, "  {%d %d 1 {} 0 0 none 0}\n",
                       st->index, st->color_layer);
  }
  tclsetvar("net_hilight_style", s);
  my_free(_ALLOC_ID_, &s);
}

/* Parse the user 'net_hilight_style' Tcl table: a list of rows, each row a list
 *   {index  color  width  dash-pattern  stripe-angle-deg  blink_ms  anim  rate_persec}
 * color: a layer index in [0,cadlayers) OR an X color name / #rrggbb (resolved to a pixel).
 * dash-pattern: a list of on/off run lengths ({} = solid). stripe-angle clamped to [-45,45]
 * (warned; negative tilts the opposite way). blink_ms/anim/rate_persec stored for Pass 2 (inert in Pass 1).
 * Returns 1 if a non-empty table was built, 0 otherwise (caller falls back to default). */
static int parse_net_hilight_styles(const char *tab)
{
  Tcl_Size nrows = 0; /* Tcl_Size, NOT int: Tcl 9's Tcl_SplitList writes a ptrdiff_t count here (issue 0041) */
  int j;
  const char **rows = NULL;
  if(!interp) return 0;
  if(Tcl_SplitList(interp, tab, &nrows, &rows) != TCL_OK) return 0;
  if(nrows <= 0) { Tcl_Free((char *)rows); return 0; }
  xctx->net_hilight_style = my_calloc(_ALLOC_ID_, nrows, sizeof(NetHilightStyle));
  xctx->n_net_hilight_styles = nrows;
  for(j = 0; j < nrows; ++j) {
    NetHilightStyle *s = &xctx->net_hilight_style[j]; /* my_calloc zeroed all fields */
    Tcl_Size nf = 0; const char **f = NULL; /* Tcl_Size: Tcl 9 ABI (issue 0041) */
    s->index = j;
    s->color_layer = cadlayers > 5 ? 5 : cadlayers - 1; /* sane default until parsed */
    s->width = 1;
    if(Tcl_SplitList(interp, rows[j], &nf, &f) != TCL_OK) continue;
    if(nf > 0) s->index = atoi(f[0]);
    if(nf > 1) { /* color: a pure integer is a layer index (clamped); else a name / #rrggbb */
      char *endp; long lv = strtol(f[1], &endp, 10);
      if(*endp == '\0' && f[1][0]) { /* whole token is an integer -> layer index, clamped */
        if(lv < 0) lv = 0;
        if(lv >= cadlayers) lv = cadlayers - 1;
        s->color_layer = (int)lv;
      } else {
        /* resolve a color name/#rrggbb to a pixel; needs X (skip when headless: no
         * rendering happens there, and find_best_color() would deref a NULL display) */
        s->color = has_x ? find_best_color((char *)f[1]) : 0;
        s->color_layer = -1;
      }
    }
    if(nf > 2) { s->width = atoi(f[2]); if(s->width < 1) s->width = 1; if(s->width > 100) s->width = 100; }
    if(nf > 3 && f[3][0]) { /* dash pattern: list of on/off run lengths */
      Tcl_Size nd = 0; int k; const char **dd = NULL; /* Tcl_Size: Tcl 9 ABI (issue 0041) */
      if(Tcl_SplitList(interp, f[3], &nd, &dd) == TCL_OK) {
        for(k = 0; k < nd && s->dash_len < (int)sizeof(s->dash_arr); ++k) {
          int dv = atoi(dd[k]); if(dv < 1) dv = 1; if(dv > 255) dv = 255;
          s->dash_arr[s->dash_len++] = (char)dv;
        }
        Tcl_Free((char *)dd);
      }
    }
    if(nf > 4) { /* stripe-angle-deg: clamp to [-45,45] with a warning (render: Pass 1.5).
                  * Negative tilts the stripes the opposite way from positive; 0 = perpendicular. */
      int ang = atoi(f[4]);
      if(ang < -45 || ang > 45) {
        int cl = ang < -45 ? -45 : 45;
        char msg[200];
        my_snprintf(msg, S(msg),
          "net_hilight_style: style %d stripe-angle %d out of range [-45,45], clamped to %d",
          s->index, ang, cl);
        hilight_style_warn(msg);
        ang = cl;
      }
      s->angle = ang;
    }
    if(nf > 5) s->blink_ms = atoi(f[5]);                        /* Pass 2 (stored, inert) */
    if(nf > 6) {                                                 /* Pass 2 (stored, inert) */
      if(!strcmp(f[6], "march_fwd")) s->anim = 1;
      else if(!strcmp(f[6], "march_rev")) s->anim = 2;
    }
    if(nf > 7) {
      s->rate_persec = atoi(f[7]);                              /* marching scroll rate (Pass 2b) */
      /* direction is set by the march_fwd/march_rev keyword; rate_persec is a magnitude, so a
       * negative rate is invalid. Clamp to 0 (static) + warn, so a march_fwd style can never
       * silently scroll backward (net_hilight_march_offset would otherwise see a negative phase). */
      if(s->rate_persec < 0) {
        char msg[200];
        my_snprintf(msg, S(msg),
          "net_hilight_style: style %d has negative rate_persec %d; clamped to 0 (use march_rev "
          "for reverse direction)", s->index, s->rate_persec);
        hilight_style_warn(msg);
        s->rate_persec = 0;
      }
    }
    /* a stripe angle only manifests through dash bands; with no dash pattern there is
     * nothing to tilt, so warn that the angle has no effect (rather than silently ignore) */
    if(s->angle != 0 && s->dash_len == 0) {
      char msg[200];
      my_snprintf(msg, S(msg),
        "net_hilight_style: style %d has stripe-angle %d but no dash pattern; angle has no "
        "effect (stripes need a dash pattern)", s->index, s->angle);
      hilight_style_warn(msg);
    }
    /* marching ants (anim) scrolls the dash pattern at rate_persec periods/sec; it needs BOTH a
     * dash pattern and a positive rate, else there is nothing to scroll / no motion — warn rather
     * than silently ignore (mirrors the stripe-angle-needs-dash warning above; see
     * net_hilight_style_animates, which excludes both cases from the animation tick). NOTE: these
     * warn only about the marching dimension; such a style may still blink if blink_ms>0, hence
     * "nothing to scroll" / "will not scroll", not "the whole style is inert". */
    if(s->anim != 0 && s->dash_len == 0) {
      char msg[200];
      my_snprintf(msg, S(msg),
        "net_hilight_style: style %d has marching animation but no dash pattern; nothing to "
        "scroll (marching needs a dash pattern)", s->index);
      hilight_style_warn(msg);
    }
    else if(s->anim != 0 && s->rate_persec <= 0) {
      char msg[200];
      my_snprintf(msg, S(msg),
        "net_hilight_style: style %d has marching animation but rate_persec %d; will not scroll "
        "(set rate_persec > 0)", s->index, s->rate_persec);
      hilight_style_warn(msg);
    }
    Tcl_Free((char *)f);
  }
  Tcl_Free((char *)rows);
  return 1;
}

/* (Re)build the net highlight style table from the 'net_hilight_style' Tcl variable.
 * A non-empty variable is the active table (the user's, or the default materialized into
 * it earlier) and is parsed verbatim — color names / #rrggbb survive, and a malformed
 * table renders the layer default WITHOUT overwriting the variable, so the user keeps their
 * text to fix. An empty variable derives the default from the active layers and
 * materializes it into the variable (once) so it can be inspected/edited
 * (publish_net_hilight_styles_to_tcl). Called from enable_layers() and from
 * 'xschem update_net_hilight_style'. Note: once materialized the table no longer tracks
 * the active-layer set; set the variable to {} + update to re-derive it. */
void build_net_hilight_styles(void)
{
  const char *tab;
  free_net_hilight_styles();
  tab = interp ? tclgetvar("net_hilight_style") : NULL;
  if(tab && tab[0]) {
    /* render the layer default on a parse failure, but leave the variable intact */
    if(!parse_net_hilight_styles(tab)) default_net_hilight_styles();
  } else {
    default_net_hilight_styles();
    publish_net_hilight_styles_to_tcl();
  }
  dbg(1, "build_net_hilight_styles(): %d styles\n", xctx->n_net_hilight_styles);
  { /* one pass to cache each style's dash period (so the ~30fps marching tick reads it O(1) instead
     * of re-summing dash_arr per wire per frame -- issue-0030 review [3]/[4]) and to cache "does any
     * style animate?" for net_hilight_anim_update's fan-out short-circuit (issue 0032). */
    int i;
    net_hilight_has_anim_style = 0;
    for(i = 0; i < xctx->n_net_hilight_styles; ++i) {
      NetHilightStyle *st = &xctx->net_hilight_style[i];
      st->period = net_hilight_compute_dash_period(st);
      if(net_hilight_style_animates(st)) net_hilight_has_anim_style = 1;
    }
  }
#if HAS_CAIRO==0
  { /* tilted stripes need cairo; warn once if a style asks for a nonzero angle (Xlib-only
     * builds render those as plain perpendicular dashes) */
    static int warned = 0;
    int i;
    for(i = 0; !warned && i < xctx->n_net_hilight_styles; ++i) {
      if(xctx->net_hilight_style[i].angle != 0) {
        hilight_style_warn("net_hilight_style: nonzero stripe angle needs a cairo build; "
                           "rendering as perpendicular dashes");
        /* only latch once the message actually reached the CIW; if styles are (re)built
         * headless during early init (has_x false), don't suppress the GUI warning later */
        if(has_x) {
          warned = 1;
        }
      }
    }
  }
#endif
}

/* Invalidate the compiled net-highlight style table in EVERY open context EXCEPT the current one
 * (the caller has just rebuilt that one), so each lazily rebuilds from the just-edited GLOBAL
 * `net_hilight_style` Tcl var on its next use. The source var is global but the compiled C table
 * is per-xctx, and `update_net_hilight_style` rebuilds only the current window; without this, other
 * windows keep a stale table and wrap a new style's index onto an old row -- e.g. a blink style
 * added in window B renders static (or as the wrong row) in window A (issue 0031). Frees each
 * other context's table directly (my_free NULLs the pointer) so get_hilight_style()'s
 * `!net_hilight_style` guard rebuilds it; the caller also runs net_hilight_anim_update(), so an
 * animating window re-arms and rebuilds at once, while a static one rebuilds on its next draw.
 * Edits each context's fields directly -- NO borrow/switch of the global xctx, no draw, no GUI
 * side effects -- so it is safe to call synchronously. Includes background tabs (each has its own
 * per-xctx table, even though they share the .drw canvas). */
void net_hilight_invalidate_other_styles(void)
{
  int i;
  Xschem_ctx *ctx;
  if(!has_x) return;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    ctx = get_window_ctx(i, NULL);
    /* skip a NULL slot and the current window (the caller just rebuilt it); get_window_ctx maps the
     * sole-schematic slot 0 to xctx, so this also covers that case. */
    if(!ctx || ctx == xctx) continue;
    my_free(_ALLOC_ID_, &ctx->net_hilight_style);    /* frees + NULLs; get_hilight_style rebuilds */
    ctx->n_net_hilight_styles = 0;
  }
}

/* Resolve a net-hilight value (>= 0) to its style, wrapping modulo the table size.
 * Negative values are sim logic levels and never index the style table (see get_color). */
NetHilightStyle *get_hilight_style(int value)
{
  int n;
  if(!xctx->net_hilight_style || xctx->n_net_hilight_styles <= 0) build_net_hilight_styles();
  n = xctx->n_net_hilight_styles;
  /* sim logic levels (value < 0) are resolved to a color via get_color(), never here;
   * map any stray negative to 0 (avoids signed-negation UB for INT_MIN, stays in bounds) */
  if(value < 0) value = 0;
  return &xctx->net_hilight_style[value % n];
}

int get_color(int value)
{
  NetHilightStyle *s;
  if(value < 0) return (-value) % cadlayers ; /* sim logic level: unchanged */
  s = get_hilight_style(value);
  /* get_color() must return a valid layer index: it feeds layer-indexed consumers
   * (SVG/PS export, ngspice plot colors). A custom-RGB style has no layer
   * (color_layer < 0); fall back to a sane layer there. On-screen rendering uses the
   * exact pixel via get_hilight_pixel() instead. */
  if(s->color_layer >= 0) return s->color_layer;
  return cadlayers > 5 ? 5 : cadlayers - 1;
}

/* For the layer-indexed exporters (SVG/PS): get_color() collapses a custom-RGB hilight style
 * (color_layer < 0) to a fallback layer, losing the color, so the exported wire/symbol would render
 * in that fallback layer's color instead of the on-screen one. This fills 8-bit r/g/b with the style's
 * actual color and returns 1 iff 'value' resolves to such a custom style AND its RGB could be resolved;
 * the caller then paints the highlighted element in r/g/b (SVG: an inline style override of the class
 * color; PS: a temporary palette repoint, mirroring the on-screen GC repoint). Returns 0 for a
 * layer-index style, a sim logic level (value < 0), or when the pixel can't be resolved (no X). */
int hilight_custom_rgb8(int value, unsigned char *r, unsigned char *g, unsigned char *b)
{
  NetHilightStyle *st;
  if(value < 0) return 0;
  st = get_hilight_style(value);
  if(!st || st->color_layer >= 0) return 0;
  resolve_hilight_style_rgb(st);
  if(!st->rgb_resolved) return 0;
  *r = (unsigned char)(st->cr >> 8);
  *g = (unsigned char)(st->cg >> 8);
  *b = (unsigned char)(st->cb >> 8);
  return 1;
}

/* Pixel for a hilight value given its already-resolved style (st may be NULL when
 * value < 0). Single source of truth for value->pixel, shared by get_hilight_pixel()
 * and the draw_hilight_net() hot loop (which resolves the style once):
 *  - value < 0  : sim logic level -> layer (-value)%cadlayers color (legacy)
 *  - layer style: color_index[color_layer]   (theme-aware)
 *  - custom style: the style's pre-resolved RGB pixel (color_layer < 0) */
static unsigned int hilight_pixel_of(int value, NetHilightStyle *st)
{
  if(value < 0) return xctx->color_index[(-value) % cadlayers];
  /* a layer's pixel is the dim one inside a dim draw (sel_dim_apply(), xinit.c); a style's own
   * colour is in no layer's table and is dimmed here */
  return (st->color_layer >= 0) ? xctx->color_index[st->color_layer] : sel_dim_pixel(st->color);
}

/* Resolve a net hilight value to its X pixel color (used for both the wire body and
 * its junction dots so they never diverge). */
unsigned int get_hilight_pixel(int value)
{
  return hilight_pixel_of(value, value >= 0 ? get_hilight_style(value) : NULL);
}

/* Resolve a custom-color style's pixel (color_layer < 0) to cached 16-bit RGB, once.
 * No-op for layer-index styles, NULL, already-resolved, or headless. Shared by the wire
 * stripe path (draw.c) and the symbol-highlight path (draw_hilight_net), both of which
 * need the style's RGB to recolor through cairo. */
void resolve_hilight_style_rgb(NetHilightStyle *st)
{
  XColor xc;
  if(!st || st->color_layer >= 0 || st->rgb_resolved || !has_x) return;
  xc.pixel = st->color;
  XQueryColor(display, colormap, &xc);
  st->cr = xc.red; st->cg = xc.green; st->cb = xc.blue;
  st->rgb_resolved = 1;
}

void incr_hilight_color(void)
{
  int n = xctx->n_net_hilight_styles > 0 ? xctx->n_net_hilight_styles : 1;
  xctx->hilight_color = (xctx->hilight_color + 1) % n;
  dbg(1, "incr_hilight_color(): xctx->hilight_color=%d\n", xctx->hilight_color);
}

/* Step the style cursor back one (wrapping), the manual counterpart of the
 * automatic incr_hilight_color() so a user can re-apply a recently used style to
 * the next highlight. Bound to ALT-minus via cadence_style_rc.
 * See doc/claude/specs/hilight_style_decrement.md */
void decr_hilight_color(void)
{
  int n = xctx->n_net_hilight_styles > 0 ? xctx->n_net_hilight_styles : 1;
  xctx->hilight_color = (xctx->hilight_color - 1 + n) % n;
  dbg(1, "decr_hilight_color(): xctx->hilight_color=%d\n", xctx->hilight_color);
}

static void set_rawfile_for_bespice()
{
  char raw_file[PATH_MAX];
  char netlist_file[PATH_MAX];
  tcleval("file tail [file rootname [xschem get schname 0]].raw");
  my_strncpy(raw_file, tclresult(), S(raw_file));
  tcleval("file tail [file rootname [xschem get schname 0]].spice");
  my_strncpy(netlist_file, tclresult(), S(netlist_file));

  /* (1) make sure that the raw file has been opened */
  tclvareval("puts $bespice_server_getdata(sock) ",
              "{open_file \"", raw_file, "\"}",
              NULL);
  /* (2) create curves for electrically equivalent nodes (pins of spice subcircuits) */
  tclvareval("puts $bespice_server_getdata(sock) ",
              "{create_equivalent_nets \"", raw_file, "\" \"", netlist_file, "\"}",
              NULL);
  /* (3) make sure that the raw file is used for commands plotting voltages and currents
            this is important if more than one file has been opened. */
  tclvareval("puts $bespice_server_getdata(sock) ",
              "{use_file_for_link_to_schematic \"", raw_file, "\"}",
              NULL);
}

/* print all highlight signals which are not ports (in/out/inout). */
void create_plot_cmd(void)
{
  int i, c, idx, first;
  Hilight_hashentry *entry;
  Node_hashentry *node_entry;
  char *tok;
  char plotfile[PATH_MAX];
  char color_str[30];
  FILE *fd = NULL;
  char *str = NULL;
  int viewer = 0;
  int exists = 0;
  char *viewer_name = NULL;
  char tcl_str[200];
  char rawfile[PATH_MAX];
  int simtype;
  /* casemode item 4: resolved ONCE per gesture -- source 3
   * of the resolution walks the whole schematic and has no cache.
   * RAW_CASE_UNKNOWN is the never-reached-a-sender value. */
  int case_mode = RAW_CASE_UNKNOWN;

  tcleval("sim_is_xyce");
  simtype = atoi( tclresult() );
  tcleval("file tail [file rootname [xschem get schname 0]].raw");
  my_strncpy(rawfile, tclresult(), S(rawfile));
  tcleval("info exists sim");
  if(tclresult()[0] == '1') exists = 1;
  xctx->enable_drill = 0;
  if(exists) {
    viewer = tclgetintvar("sim(spicewave,default)");
    my_snprintf(tcl_str, S(tcl_str), "sim(spicewave,%d,name)", viewer);
    my_strdup(_ALLOC_ID_, &viewer_name, tclgetvar(tcl_str));
    dbg(1,"create_plot_cmd(): viewer_name=%s\n", viewer_name);
    if(strstr(viewer_name, "Gaw")) viewer=GAW;
    else if(strstr(viewer_name, "Bespice")) viewer=BESPICE;
    else if(strstr(viewer_name, "Ngspice")) viewer=NGSPICE;
    my_free(_ALLOC_ID_, &viewer_name);
  }
  if(!exists || !viewer) return;
  my_snprintf(plotfile, S(plotfile), "%s/xplot", tclgetvar("netlist_dir"));
  if(viewer == NGSPICE) {
    if(!(fd = fopen(plotfile, "w"))) {
      fprintf(errfp, "create_plot_cmd(): error opening xplot file for writing\n");
      return;
    }
    fprintf(fd, "*ngspice plot file\n.control\n");
  }
  if(viewer == GAW) tcleval("setup_tcp_gaw");
  if(tclresult()[0] == '0')  return;
  /* casemode item 4: resolved here, ONCE, and only where the answer can be
   * used. The GAW arm below is the only one that consults it -- the NGSPICE arm
   * writes `tok` verbatim and the BESPICE arm folds nothing -- and this sits
   * after the socket check, so a gaw that is configured but not running pays
   * nothing either. Before the highlight loop, so the loop does not pay per
   * net. */
  if(viewer == GAW) case_mode = hilight_sender_case_mode();
  if(viewer == BESPICE) set_rawfile_for_bespice();
  idx = 1;
  first = 1;
  for(i=0;i<HASHSIZE; ++i) /* set ngspice colors */
  {
    entry = xctx->hilight_table[i];
    while(entry) {
      tok = entry->token;
      node_entry = bus_node_hash_lookup(tok, "", XLOOKUP, 0, "", "", "", "");
      if(tok[0] == '#') tok++;
      if(node_entry && !strcmp(xctx->sch_path[xctx->currsch], entry->path) &&
         (node_entry->d.port == 0 || !strcmp(entry->path, ".") )) {
        c = get_color(entry->value);
        ++idx;
        if(viewer == NGSPICE) {
          sprintf(color_str, "%02x/%02x/%02x",
            xctx->xcolor_array[c].red>>8, xctx->xcolor_array[c].green>>8, xctx->xcolor_array[c].blue>>8);
          if(idx > 9) {
            idx = 2;
            fprintf(fd, "%s", str);
            fprintf(fd, "\n");
            first = 1;
            my_free(_ALLOC_ID_, &str);
          }
          fprintf(fd, "set color%d=rgb:%s\n", idx, color_str);
          if(first) {
            my_strcat(_ALLOC_ID_, &str, "plot ");
            first = 0;
          }
          my_strcat(_ALLOC_ID_, &str, "\"");
          my_strcat(_ALLOC_ID_, &str, (entry->path)+1);
          my_strcat(_ALLOC_ID_, &str, tok);
          my_strcat(_ALLOC_ID_, &str, "\" ");
        }
        if(viewer == GAW) {
          char *t=NULL, *p=NULL;
          sprintf(color_str, "%02x%02x%02x",
            xctx->xcolor_array[c].red>>8, xctx->xcolor_array[c].green>>8, xctx->xcolor_array[c].blue>>8);
          my_strdup(_ALLOC_ID_, &t, tok);
          my_strdup2(_ALLOC_ID_, &p, (entry->path)+1);
          if(simtype == 0 ) { /* spice */
            /* casemode item 4: BOTH halves are gated, never just the token. A
             * path folded beside a verbatim token is a half-fix that looks
             * green on a flat schematic and misses the moment anything is
             * hierarchical. */
            if(sender_folds_lower(case_mode)) { strtolower(p); strtolower(t); }
            tclvareval("puts $gaw_fd {copyvar v(", p, t,
                        ") sel #", color_str, "}\nvwait gaw_fd\n", NULL);
          } else { /* Xyce */
            char *c=p;
            while(*c){
              if(*c == '.') *c = ':'; /* Xyce uses : as path separator */
              ++c;
            }
            /* casemode item 4: the uppercase is now a FALLBACK, not an
             * assertion -- see sender_folds_upper(). */
            if(sender_folds_upper(case_mode)) { strtoupper(p); strtoupper(t); }
            tclvareval("puts $gaw_fd {copyvar ", p, t,
                        " sel #", color_str, "}\nvwait gaw_fd\n", NULL);
          }
          my_free(_ALLOC_ID_, &p);
          my_free(_ALLOC_ID_, &t);
        }
        if(viewer == BESPICE) {
          char *t=NULL, *p=NULL;
          sprintf(color_str, "#%02x%02x%02x",
            xctx->xcolor_array[c].red>>8, xctx->xcolor_array[c].green>>8, xctx->xcolor_array[c].blue>>8);
          my_strdup(_ALLOC_ID_, &t, tok);
          my_strdup2(_ALLOC_ID_, &p, (entry->path)+1);

          /* bespice command syntax :
                add_voltage_on_spice_node_to_plot <plot name> <section name> <hierarchical spice node name> <flag clear> [<color>]
                    plot name is "*" => automatic
                    section name is empty => automatic or user defined
          */
          tclvareval(
              "puts $bespice_server_getdata(sock) ",
              "{add_voltage_on_spice_node_to_plot * \"\" \"",
              p, t, "\" 0 ", color_str, "}",
              NULL);
          my_free(_ALLOC_ID_, &p);
          my_free(_ALLOC_ID_, &t);
        }
      }
      entry = entry->next;
    }
  }
  if(viewer == NGSPICE) {
    fprintf(fd, "%s", str);
    fprintf(fd, "\nremcirc\n.endc\n");
    my_free(_ALLOC_ID_, &str);
    fclose(fd);
  }
  if(viewer == GAW) {
     tcleval("vwait gaw_fd; close $gaw_fd; unset gaw_fd\n");
  }
}

void clear_all_hilights(void)
{
  int i;
  xctx->hilight_color=0;
  if(!xctx->hilight_nets) return;
  hilight_hash_free();
  xctx->hilight_nets=0;
  for(i=0;i<xctx->instances; ++i) {
    xctx->inst[i].color = -10000 ;
    xctx->inst[i].buried_hilight = -1; /* derived buried-net cue: cleared with the table.
      * This path does not call propagate_hilights(), so reset it directly here. */
  }
  dbg(1, "clear_all_hilights(): clearing\n");
}

void hilight_net_pin_mismatches(void)
{
  int i,j,k;
  xSymbol *symbol;
  int npin;
  char *type=NULL;
  char *labname=NULL;
  char *lab=NULL;
  char *netname=NULL;
  int mult;
  xRect *rct;
  int incr_hi;

  incr_hi = tclgetboolvar("incr_hilight");
  rebuild_selected_array();
  prepare_netlist_structs(0);
  for(k=0; k<xctx->lastsel; ++k) {
    if(xctx->sel_array[k].type!=ELEMENT) continue;
    j = xctx->sel_array[k].n ;
    my_strdup(_ALLOC_ID_, &type,(xctx->inst[j].ptr+ xctx->sym)->type);
    if( type && IS_LABEL_SH_OR_PIN(type)) break;
    symbol = xctx->sym + xctx->inst[j].ptr;
    npin = symbol->rects[PINLAYER];
    rct=symbol->rect[PINLAYER];
    dbg(1, "hilight_net_pin_mismatches(): \n");
    for(i=0;i<npin; ++i) {
      my_strdup(_ALLOC_ID_, &labname,get_tok_value(rct[i].prop_ptr,"name",0));
      my_strdup(_ALLOC_ID_, &lab, expandlabel(labname, &mult));
      my_strdup(_ALLOC_ID_, &netname, net_name(j,i, &mult, 0, 0));
      dbg(1, "hilight_net_pin_mismatches(): i=%d labname=%s explabname = %s  net = %s\n", i,
          labname ? labname : "", lab ? lab : "", netname ? netname : "");
      /* issue 2392: a pin with no name= has no name its net could differ from. `lab` is
       * NULL for it (my_strdup() frees its destination for an empty source), strcmp() was
       * handed that NULL and the program ended with signal 11. Such a pin is passed over. */
      if(netname && lab && strcmp(lab, netname)) {
        dbg(1, "hilight_net_pin_mismatches(): hilight: %s\n", netname);
        bus_hilight_hash_lookup(netname, xctx->hilight_color, XINSERT_NOREPLACE);
        if(incr_hi) incr_hilight_color();
      }
    }
  }
  my_free(_ALLOC_ID_, &type);
  my_free(_ALLOC_ID_, &labname);
  my_free(_ALLOC_ID_, &lab);
  my_free(_ALLOC_ID_, &netname);
  if(xctx->hilight_nets) propagate_hilights(1, 0, XINSERT_NOREPLACE);
  redraw_hilights(0);
}

/* Issue 2452: the instance of the sheet that is shown through which the level below it was
 * entered (go_back(), actions.c), or -1. descend_schematic() notes its place in the list, but
 * the sheet above is read from its file again on the way up, and the file may have been written
 * meanwhile (another tab, another xschem, a version-control tool): with fewer instances the noted
 * place was past the end of the list and the program ended with a signal, with others the colour
 * went to the nets of another device. The instance is known by the name the path has for it; the
 * noted place is only where it is looked for first. */
static int parent_instance(int inst_number)
{
  int n, i, len, mult;
  int noted = xctx->previous_instance[xctx->currsch];
  const char *above = xctx->sch_path[xctx->currsch], *below = xctx->sch_path[xctx->currsch + 1];
  const char *name;

  if(!above || !below || strncmp(below, above, strlen(above))) return -1;
  below += strlen(above);
  for(n = -1; n < xctx->instances; ++n) {
    i = n < 0 ? noted : n;
    if(i < 0 || i >= xctx->instances || xctx->inst[i].ptr < 0) continue;
    name = xctx->inst[i].instname ? xctx->inst[i].instname : "";
    if(strpbrk(name, "[,*:")) name = find_nth(expandlabel(name, &mult), ",", "", 0, inst_number);
    len = (int)strlen(name);
    if(!strncmp(below, name, len) && !strcmp(below + len, ".")) return i;
  }
  return -1;
}

void hilight_parent_pins(void)
{
 int rects, i, j, k;
 Hilight_hashentry *entry;
 const char *pin_name;
 char *pin_node = NULL;
 char *net_node=NULL;
 int mult, net_mult, inst_number;

 if(!xctx->hilight_nets) return;
 prepare_netlist_structs(0);
 inst_number = xctx->sch_inst_number[xctx->currsch];

 /* may be set to -1 by descend_symbol to notify we are
  * descending into a smbol from an instance with no embed flag set
  * this is used when descending into symbols created from generators */
 if(inst_number == -1) inst_number = 1;
 i = parent_instance(inst_number);

 dbg(1, "hilight_parent_pins(): previous_instance=%d\n", xctx->previous_instance[xctx->currsch]);
 dbg(1, "hilight_parent_pins(): inst_number=%d\n", inst_number);

 rects = i < 0 ? 0 : (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER];

 /* propagate global nets */
 for(j=0;j<HASHSIZE; ++j) {
   entry=xctx->hilight_table[j];
   for( entry=xctx->hilight_table[j]; entry; entry = entry->next) {
     if(entry->token[0] == ' ') continue; /* skip instances, process only nets */
     if(record_global_node(3, NULL, entry->token)) {
       dbg(1, "entry token=%s, value=%d\n", entry->token, entry->value);
       bus_hilight_hash_lookup(entry->token,  entry->value, XINSERT);
     }
   }
 }

 for(j=0;j<rects; ++j)
 {
  char *p_n_s1, *p_n_s2;
  if(!xctx->inst[i].node || !xctx->inst[i].node[j]) continue;
  my_strdup(_ALLOC_ID_, &net_node, expandlabel(xctx->inst[i].node[j], &net_mult));
  dbg(1, "hilight_parent_pins(): net_node=%s\n", net_node);
  pin_name = get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][j].prop_ptr,"name",0);
  dbg(1, "pin_name=%s\n", pin_name);
  if(!pin_name[0]) continue;
  my_strdup(_ALLOC_ID_, &pin_node, expandlabel(pin_name, &mult));
  dbg(1, "hilight_parent_pins(): pin_node=%s\n", pin_node);

  p_n_s1 = pin_node;
  dbg(1, "p_n_s1=%s\n", p_n_s1);
  for(k = 1; k<=mult; ++k) {
    xctx->currsch++;
    entry = bus_hilight_hash_lookup(my_strtok_r(p_n_s1, ",", "", 0, &p_n_s2), 0, XLOOKUP);
    p_n_s1 = NULL;
    xctx->currsch--;
    if(entry)
    {
      dbg(1, "found hilight entry in child: %s\n", entry->token);
      bus_hilight_hash_lookup(find_nth(net_node, ",", "", 0,
          ((inst_number - 1) * mult + k - 1) % net_mult + 1), entry->value, XINSERT);
    }
    else
    {
      /* This causes deleting a parent node hilight if two or more child pins
       * (where only one or some of them hilighted) are attached to the same parent net
       * Commenting out below two lines will never unhilight parent nets when going up
       * in the hierarchy. If you want to see how child pins propagate upstream
       * you should unhilight all net probes, hilight the desired child pins and then go up */

      /*
       * bus_hilight_hash_lookup(find_nth(net_node, ",", "", 0,
       *     ((inst_number - 1) * mult + k - 1) % net_mult + 1), 0, XDELETE);
       */
    }
  }
 }
 my_free(_ALLOC_ID_, &pin_node);
 my_free(_ALLOC_ID_, &net_node);
}

void hilight_child_pins(void)
{
 int j, k, rects;
 const char *pin_name;
 char *pin_node = NULL;
 char *net_node=NULL;
 Hilight_hashentry *entry;
 int mult, net_mult, i, inst_number;

 i = xctx->previous_instance[xctx->currsch-1];
 if(!xctx->hilight_nets) {
   return;
 }
 prepare_netlist_structs(0);
 rects = (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER];
 inst_number = xctx->sch_inst_number[xctx->currsch-1];

 /* propagate global nets */
 for(j=0;j<HASHSIZE; ++j) {
   entry=xctx->hilight_table[j];
   for( entry=xctx->hilight_table[j]; entry; entry = entry->next) {
     if(entry->token[0] == ' ') continue; /* skip instances, process only nets */
     if(record_global_node(3, NULL, entry->token)) {
       dbg(1, "entry token=%s, value=%d\n", entry->token, entry->value);
       bus_hilight_hash_lookup(entry->token,  entry->value, XINSERT);
     }
   }
 }

 /* may be set to -1 by descend_symbol to notify we are
  * descending into a smbol from an instance with no embed flag set
  * this is used when descending into symbols created from generators */
 if(inst_number == -1) inst_number = 1;

 for(j=0;j<rects; ++j)
 {
  char *p_n_s1, *p_n_s2;
  dbg(1, "hilight_child_pins(): inst_number=%d\n", inst_number);

  if(!xctx->inst[i].node || !xctx->inst[i].node[j]) continue;
  my_strdup(_ALLOC_ID_, &net_node, expandlabel(xctx->inst[i].node[j], &net_mult));
  dbg(1, "hilight_child_pins(): net_node=%s\n", net_node);
  pin_name = get_tok_value(xctx->sym[xctx->inst[i].ptr].rect[PINLAYER][j].prop_ptr,"name",0);
  if(!pin_name[0]) continue;
  my_strdup(_ALLOC_ID_, &pin_node, expandlabel(pin_name, &mult));
  dbg(1, "hilight_child_pins(): pin_node=%s\n", pin_node);
  p_n_s1 = pin_node;
  for(k = 1; k<=mult; ++k) {
    dbg(1, "hilight_child_pins(): looking nth net:%d, k=%d, inst_number=%d, mult=%d\n",
                               (inst_number-1)*mult+k, k, inst_number, mult);
    xctx->currsch--;
    entry = bus_hilight_hash_lookup(find_nth(net_node, ",", "", 0,
      ((inst_number - 1) * mult + k - 1) % net_mult + 1), 0, XLOOKUP);
    xctx->currsch++;
    if(entry) {
      bus_hilight_hash_lookup(my_strtok_r(p_n_s1, ",", "", 0, &p_n_s2), entry->value, XINSERT_NOREPLACE);
    }
    else {
      bus_hilight_hash_lookup(my_strtok_r(p_n_s1, ",", "", 0, &p_n_s2), 0, XDELETE);
    }
    p_n_s1 = NULL;
  } /* for(k..) */
 }
 my_free(_ALLOC_ID_, &pin_node);
 my_free(_ALLOC_ID_, &net_node);
}


static int bus_search(const char*s)
{
 int c, bus=0;
 while( (c=*s++) ) {
   if(c=='[')  bus=1;
   if( (c==':') || (c==',') ) {bus=0; break;}
 }
 return bus;
}

#ifndef __unix__
int win_regexec(const char *options, const char *pattern, const char *name)
{
  if (options!=NULL)
    tclvareval("regexp {", options,"} {", pattern, "} {", name, "}", NULL);
  else
    tclvareval("regexp {", pattern, "} {", name, "}", NULL);
  int ret = atoi(tclresult());
  if (ret > 0)
      return 1;
  return 0;
}
#endif

/* sel: -1 --> unselect
 *       1 --> select
 *       0 --> highlight
 * sub:
 *       0 : regex search
 *       1 : exact search
 */
int search(const char *tok, const char *val, int sub, int sel, int match_case, int dr)
{
 int save_draw;
 int i,c, col = 7,tmp,bus=0;
 const char *str;
 char *type;
 size_t has_token;
 const char *empty_string = "";
 char *tmpname=NULL;
 int found = 0;
 int(*comparefn)(const char *,const char *) = strcmp;
 char *(*substrfn)(const char *,const char *) = strstr;
 #ifdef __unix__
 int cflags = REG_NOSUB | REG_EXTENDED;
 regex_t re;
 #else
 char *regexp_options = NULL;
 #endif

 if(!val) {
   fprintf(errfp, "search(): warning: null val key\n");
   return TCL_ERROR;
 }
 save_draw = xctx->draw_window;
 xctx->draw_window=1;
 /* replace strcmp and strstr with my_strcasecmp and my_strcasestr
  * if SPICE or VHDL (case insensitive) netlist mode is set */
 if(!match_case) {
   comparefn = my_strcasecmp;
   substrfn = my_strcasestr;
 }
 #ifdef __unix__
 if(!match_case) {
   cflags |= REG_ICASE; /* ignore case for Spice and VHDL (these are case insensitive netlists) */
 }
 if(regcomp(&re, val , cflags)) return TCL_ERROR;
 #else
 if(!match_case) {
   my_strdup(_ALLOC_ID_, &regexp_options, "-nocase");
 }
 #endif
 dbg(1, "search():val=%s\n", val);
 if(!sel) {
   col=xctx->hilight_color;
 }
 has_token = 0;
 prepare_netlist_structs(0);
 bus=bus_search(val); /* searching for a single bit in a bus, like val -> "DATA[13]" */
 for(i=0;i<xctx->instances; ++i) {
   if(!strcmp(tok,"cell::name")) {
     has_token = (xctx->inst[i].name != NULL) && xctx->inst[i].name[0];
     str = xctx->inst[i].name;
   } else if(!strcmp(tok,"cell::propstring")) {
     has_token = (str = (xctx->inst[i].ptr+ xctx->sym)->prop_ptr) ? 1 : 0;
   } else if(!strncmp(tok,"cell::", 6)) { /* cell::xxx looks for xxx in global symbol attributes */
     my_strdup(_ALLOC_ID_, &tmpname,get_tok_value(xctx->sym[xctx->inst[i].ptr].prop_ptr,tok+6,0));
     has_token = xctx->tok_size;
     if(tmpname) {
       str = tmpname;
     } else {
       str = empty_string;
     }
   } else if(!strcmp(tok,"propstring")) {
     has_token = (xctx->inst[i].prop_ptr != NULL) && xctx->inst[i].prop_ptr[0];
     str = xctx->inst[i].prop_ptr;
   } else {
     str = get_tok_value(xctx->inst[i].prop_ptr, tok,0);
     has_token = xctx->tok_size;
   }
   dbg(1, "search(): inst=%d, tok=%s, val=%s \n", i,tok, str);

   if(bus && sub) {
    dbg(1, "search(): doing substr search on bus sig:%s inst=%d tok=%s val=%s\n", str,i,tok,val);
    str=expandlabel(str,&tmp);
   }
   if(str && has_token) {
     #ifdef __unix__
     if( (!sub && !regexec(&re, str,0 , NULL, 0) ) ||           /* 20071120 regex instead of strcmp */
         (sub && !bus && !comparefn(str, val)) || (sub && bus && substrfn(str,val)))
     #else
     if( (!sub && win_regexec(regexp_options, val, str)) ||
         (sub && !bus && !comparefn(str, val)) || (sub && bus && substrfn(str,val)))
     #endif
     {
       if(!sel) {
         type = (xctx->inst[i].ptr+ xctx->sym)->type;
         if( !strcmp(tok, "lab") && type && xctx->inst[i].node && IS_LABEL_SH_OR_PIN(type) ) {
           bus_hilight_hash_lookup(xctx->inst[i].node[0], col, XINSERT_NOREPLACE); /* sets xctx->hilight_nets=1; */
         } else {
           dbg(1, "search(): setting hilight flag on inst %d\n",i);
           /* xctx->hilight_nets=1; */  /* done in hilight_hash_lookup() */
           xctx->inst[i].color = col;
           hilight_inst_own(i, col); /* issue 1918: found by name, highlighted by itself */
         }
       }
       if(sel==1) {
         xctx->inst[i].sel = SELECTED;
         set_first_sel(ELEMENT, i, 0);
         xctx->need_reb_sel_arr=1;
       }
       if(sel==-1) { /* 20171211 unselect */
         xctx->inst[i].sel = 0;
         xctx->need_reb_sel_arr=1;
      }
      found  = 1;
     }
   }
 }
 for(i=0;i<xctx->wires; ++i) {
   str = get_tok_value(xctx->wire[i].prop_ptr, tok,0);
   if(xctx->tok_size ) {
     #ifdef __unix__
     if(   (!regexec(&re, str,0 , NULL, 0) && !sub )  ||       /* 20071120 regex instead of strcmp */
           ( !comparefn(str, val) &&  sub ) )
     #else
       if(   (win_regexec(regexp_options, val, str) && !sub )  ||       /* 20071120 regex instead of strcmp */
           ( !comparefn(str, val) &&  sub ) )

     #endif
     {
       if(!sel) {
         bus_hilight_hash_lookup(xctx->wire[i].node, col, XINSERT_NOREPLACE); /* sets xctx->hilight_nets = 1 */
       }
       if(sel==1) {
         xctx->wire[i].sel = SELECTED;
         set_first_sel(WIRE, i, 0);
         xctx->need_reb_sel_arr=1;
       }
       if(sel==-1) {
         xctx->wire[i].sel = 0;
         xctx->need_reb_sel_arr=1;
       }
       found = 1;
     }
     else {
       dbg(2, "search():  not found wire=%d, tok=%s, val=%s search=%s\n", i,tok, str,val);
     }
   }
 }
 if(!sel && xctx->hilight_nets) propagate_hilights(1, 0, XINSERT_NOREPLACE);
 if(sel) for(c = 0; c < cadlayers; ++c) for(i=0;i<xctx->lines[c]; ++i) {
   str = get_tok_value(xctx->line[c][i].prop_ptr, tok,0);
   if(xctx->tok_size) {
     #ifdef __unix__
     if( (!regexec(&re, str,0 , NULL, 0) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #else
     if( (win_regexec(regexp_options, val, str) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #endif
     {
       if(sel==1) {
         xctx->line[c][i].sel = SELECTED;
         set_first_sel(LINE, i, c);
         xctx->need_reb_sel_arr=1;
       }
       if(sel==-1) {
         xctx->line[c][i].sel = 0;
         xctx->need_reb_sel_arr=1;
       }
       found = 1;
     }
     else {
       dbg(2, "search(): not found line=%d col=%d, tok=%s, val=%s search=%s\n",
                           i, c, tok, str, val);
     }
   }
 }
 if(sel) for(c = 0; c < cadlayers; ++c) for(i=0;i<xctx->rects[c]; ++i) {
   str = get_tok_value(xctx->rect[c][i].prop_ptr, tok,0);
   if(xctx->tok_size) {
     #ifdef __unix__
     if( (!regexec(&re, str,0 , NULL, 0) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #else
     if( (win_regexec(regexp_options, val, str) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #endif
     {
         if(sel==1) {
           xctx->rect[c][i].sel = SELECTED;
           set_first_sel(xRECT, i, c);
           xctx->need_reb_sel_arr=1;
         }
         if(sel==-1) {
           xctx->rect[c][i].sel = 0;
           xctx->need_reb_sel_arr=1;
         }
         found = 1;
     }
     else {
       dbg(2, "search(): not found rect=%d col=%d, tok=%s, val=%s search=%s\n",
                           i, c, tok, str, val);
     }
   }
 }

 if(sel) for(c = 0; c < cadlayers; ++c) for(i=0;i<xctx->arcs[c]; ++i) {
   str = get_tok_value(xctx->arc[c][i].prop_ptr, tok,0);
   if(xctx->tok_size) {
     #ifdef __unix__
     if( (!regexec(&re, str,0 , NULL, 0) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #else
     if( (win_regexec(regexp_options, val, str) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #endif
     {
         if(sel==1) {
           xctx->arc[c][i].sel = SELECTED;
           set_first_sel(ARC, i, c);
           xctx->need_reb_sel_arr=1;
         }
         if(sel==-1) {
           xctx->arc[c][i].sel = 0;
           xctx->need_reb_sel_arr=1;
         }
         found = 1;
     }
     else {
       dbg(2, "search(): not found arc=%d col=%d, tok=%s, val=%s search=%s\n",
                           i, c, tok, str, val);
     }
   }
 }

 if(sel) for(c = 0; c < cadlayers; ++c) for(i=0;i<xctx->polygons[c]; ++i) {
   str = get_tok_value(xctx->poly[c][i].prop_ptr, tok,0);
   if(xctx->tok_size) {
     #ifdef __unix__
     if( (!regexec(&re, str,0 , NULL, 0) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #else
     if( (win_regexec(regexp_options, val, str) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #endif
     {
         if(sel==1) {
           xctx->poly[c][i].sel = SELECTED;
           set_first_sel(POLYGON, i, c);
           xctx->need_reb_sel_arr=1;
         }
         if(sel==-1) {
           xctx->poly[c][i].sel = 0;
           xctx->need_reb_sel_arr=1;
         }
         found = 1;
     }
     else {
       dbg(2, "search(): not found arc=%d col=%d, tok=%s, val=%s search=%s\n",
                           i, c, tok, str, val);
     }
   }
 }


 if(sel) for(i=0;i<xctx->texts; ++i) {
   str = get_tok_value(xctx->text[i].prop_ptr, tok,0);
   if(xctx->tok_size) {
     #ifdef __unix__
     if( (!regexec(&re, str,0 , NULL, 0) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #else
     if( (win_regexec(regexp_options, val, str) && !sub ) ||
         ( !comparefn(str, val) &&  sub ))
     #endif
     {
         if(sel==1) {
           xctx->text[i].sel = SELECTED;
           set_first_sel(xTEXT, i, 0);
           xctx->need_reb_sel_arr=1;
         }
         if(sel==-1) {
           xctx->text[i].sel = 0;
           xctx->need_reb_sel_arr=1;
         }
         found = 1;
     }
     else {
       dbg(2, "search(): not found text=%d, tok=%s, val=%s search=%s\n",
                           i, tok, str, val);
     }
   }
 }

 if(found) {
  if(tclgetboolvar("incr_hilight")) incr_hilight_color();
   if(sel == -1) {
     if(dr) draw();
   }
   if(sel) {
     rebuild_selected_array(); /* sets or clears xctx->ui_state SELECTION flag */
     if(dr) draw_selection(xctx->gc[SELLAYER], 0);
   }
   else redraw_hilights(0);
 }
 #ifdef __unix__
 regfree(&re);
#else
 my_free(_ALLOC_ID_, &regexp_options);
 #endif
 xctx->draw_window = save_draw;
 my_free(_ALLOC_ID_, &tmpname);
 return found;
}

/* "drill" option (pass through resistors or pass gates or whatever elements with  */
/* 'propag' properties set on pins) */
static void drill_hilight(int mode)
{
  char *netname=NULL, *propagated_net=NULL, *propagate_str = NULL;
  const char *netbitname;
  int found, i, j, k, npin, en_hi, propagate, hilight_connected_inst;
  int /* pinmult = 0, instmult = 0, */ mult = 0, mult2 = 0;
  xSymbol *symbol;
  xRect *rct;
  Hilight_hashentry *entry, *propag_entry;

  en_hi = tclgetboolvar("en_hilight_conn_inst");
  prepare_netlist_structs(0);
  while(1) {
    found=0;
    for(i=0; i<xctx->instances; ++i) {
      /* expandlabel(xctx->inst[i].instname, &instmult); */
      symbol = xctx->inst[i].ptr+xctx->sym;
      npin = symbol->rects[PINLAYER];
      rct=symbol->rect[PINLAYER];
      hilight_connected_inst = en_hi &&
       ((xctx->inst[i].flags & HILIGHT_CONN) || (symbol->flags & HILIGHT_CONN));
      for(j=0; j<npin; ++j) {

        if(xctx->inst[i].node && xctx->inst[i].node[j] &&
           strstr(xctx->inst[i].node[j], "#net") == xctx->inst[i].node[j]) {
          my_strdup2(_ALLOC_ID_, &netname,xctx->inst[i].node[j]);
        } else {
          /* mult here will be set to pin multiplicity */
          my_strdup2(_ALLOC_ID_, &netname, net_name(i, j, &mult, 1, 0));
        }
        /* mult here will be set to net multiplicity */
        expandlabel(netname, &mult);
        dbg(1, "inst=%s, pin=%d, netname=%s, mult=%d\n", xctx->inst[i].instname, j, netname, mult);
        for(k = 1; k <= mult; ++k) {
          netbitname = find_nth(netname, ",", "", 0, k);
          dbg(1, "netbitname=%s\n", netbitname);
          if( (entry=bus_hilight_hash_lookup(netbitname, 0, XLOOKUP)) ) {
            if( hilight_connected_inst || (symbol->type && IS_LABEL_SH_OR_PIN(symbol->type)) ) {
              int own_value;
              /* issue 1918: the user's own highlight of the instance stands */
              if(hilight_inst_own_value(i, &own_value)) xctx->inst[i].color = own_value;
              else {
                xctx->inst[i].color = entry->value;
                inst_hilight_hash_lookup(i, entry->value, XINSERT_NOREPLACE);
              }
            }
            my_strdup(_ALLOC_ID_, &propagate_str, get_tok_value(rct[j].prop_ptr, "propag", 0));
            if(propagate_str) {
              int n = 1;
              const char *propag;
              dbg(1, "drill_hilight(): inst=%d propagate_str=%s\n", i, propagate_str);
              while((propag = find_nth(propagate_str, ",", "", 0, n++))[0]) {
                propagate = atoi(propag);

                if(propagate < 0 || propagate >= npin) {
                   dbg(0, "Error: inst: %s, pin %d, propag set to %s <<%d>>\n",
                     xctx->inst[i].instname, j, propagate_str, propagate);
                     continue;
                }
                /* expandlabel(rct[propagate].name, &pinmult); */
                /* get net to propagate hilight to...*/

                if(xctx->inst[i].node && xctx->inst[i].node[propagate] &&
                   strstr(xctx->inst[i].node[propagate], "#net") == xctx->inst[i].node[propagate]) {
                  my_strdup2(_ALLOC_ID_, &propagated_net,xctx->inst[i].node[propagate]);
                } else {
                  my_strdup2(_ALLOC_ID_, &propagated_net, net_name(i, propagate, &mult2, 1, 0));
                }
                netbitname = find_nth(propagated_net, ",", "", 0, k);
                dbg(1, "netbitname=%s\n", netbitname);
                /* add net to highlight list */
                if(!netbitname[0]) continue;
                propag_entry = bus_hilight_hash_lookup(netbitname, entry->value, mode);
                if(!propag_entry) found=1; /* keep looping until no more nets are found. */
              }
            }
          } /* if(entry) */
        } /* for(k = 1; k <= mult; ++k) */
      } /* for(j...) */
    } /* for(i...) */
    if(!found) break;
  } /* while(1) */
  my_free(_ALLOC_ID_, &netname);
  if(propagated_net) my_free(_ALLOC_ID_, &propagated_net);
  if(propagate_str) my_free(_ALLOC_ID_, &propagate_str);
}

/* if fast is set you need to do a propagate_hilights() at the end to finalize the operation */
int hilight_netname(const char *name, int fast)
{
  Node_hashentry *node_entry;
  prepare_netlist_structs(0);
  dbg(1, "hilight_netname(): entering\n");
  rebuild_selected_array();
  node_entry = bus_node_hash_lookup(name, "", XLOOKUP, 0, "", "", "", "");
                    /* sets xctx->hilight_nets=1 */
  if(node_entry && !bus_hilight_hash_lookup(name, xctx->hilight_color, XINSERT_NOREPLACE)) {
    if(!fast) {
      propagate_hilights(1, 0, XINSERT_NOREPLACE);
      if(tclgetboolvar("incr_hilight")) incr_hilight_color();
      redraw_hilights(0);
      net_hilight_anim_update(); /* Pass 2a: a blinking style may have just been applied */
      net_hilight_sync_descend_windows(); /* issue 0073: push into linked descend children */
    }
  }
  return node_entry ? 1 : 0;
}

/* The reverse of hilight_netname() (issue 1903): take the highlight off net `name`, the
 * net's token on its sheet (a bus token takes all its bits). `path` NULL or the path of the
 * sheet shown: that sheet's net, and the sheet is repainted unless `fast`. Any other path: the
 * entry of that sheet goes and nothing is drawn; the sheet reads the table when it is shown.
 * With `fast` the caller finishes: nothing is drawn and the windows linked by a descend are
 * not told (the next highlight command without it does both), as for hilight_netname().
 * ONE SHEET'S ENTRY, as the editor's own unhighlight takes one: a net that reaches further
 * sheets through ports keeps the entries it has there, and going back up from a sheet that
 * still holds one colours the sheet above again (hilight_parent_pins()).
 * Returns 1 if a highlight was removed. */
int unhilight_netname(const char *name, const char *path, int fast)
{
  int here, found;
  if(!name || !name[0]) return 0;
  here = (!path || !path[0] || !strcmp(path, xctx->sch_path[xctx->currsch]));
  prepare_netlist_structs(0);
  if(here) {
    found = bus_hilight_hash_lookup(name, 0, XLOOKUP) ? 1 : 0;
    if(found) bus_hilight_hash_lookup(name, 0, XDELETE);
  } else {
    found = hier_hilight_hash_lookup(name, 0, path, XLOOKUP) ? 1 : 0;
    if(found) hier_hilight_hash_lookup(name, 0, path, XDELETE);
  }
  if(found) {
    if(here) propagate_hilights(0, 1, XINSERT_NOREPLACE); /* the labels and pins the net lit */
    if(!fast) {
      if(here) draw();
      net_hilight_anim_update();
      net_hilight_sync_descend_windows(); /* a linked window may show the sheet that lost it */
    }
  }
  return found;
}

/* Is net `name` highlighted on the sheet at `path` (NULL: the sheet shown)? A bus token answers
 * for any of its bits. Read-only: it names the nets and looks the token up. */
int netname_hilighted(const char *name, const char *path)
{
  if(!name || !name[0]) return 0;
  prepare_netlist_structs(0);
  if(!path || !path[0] || !strcmp(path, xctx->sch_path[xctx->currsch]))
    return bus_hilight_hash_lookup(name, 0, XLOOKUP) ? 1 : 0;
  return hier_hilight_hash_lookup(name, 0, path, XLOOKUP) ? 1 : 0;
}

/* ...and is instance index `inst`: a net label or a pin by its net, any other by itself; an
 * instance whose symbol is not loaded (INST_UNBOUND) is not. */
int instname_hilighted(int inst)
{
  char *type;
  if(inst < 0 || inst >= xctx->instances || INST_UNBOUND(inst)) return 0;
  prepare_netlist_structs(0);
  type = (xctx->inst[inst].ptr + xctx->sym)->type;
  if(type && xctx->inst[inst].node && IS_LABEL_SH_OR_PIN(type)) {
    int own_value;
    if(bus_hilight_hash_lookup(xctx->inst[inst].node[0], 0, XLOOKUP)) return 1;
    return hilight_inst_own_value(inst, &own_value); /* issue 1918: found by a search */
  }
  return inst_hilight_hash_lookup(inst, 0, XLOOKUP) ? 1 : 0;
}

/* ...and of `xschem hilight_instname` for instance index `inst`: a net label or a pin loses
 * the highlight of its net, any other instance its own. An instance whose symbol is not
 * loaded (INST_UNBOUND) carries none. Returns 1 if a highlight was removed. */
int unhilight_instname(int inst, int fast)
{
  char *type;
  int found;
  if(inst < 0 || inst >= xctx->instances || INST_UNBOUND(inst)) return 0;
  prepare_netlist_structs(0);
  type = (xctx->inst[inst].ptr + xctx->sym)->type;
  if(type && xctx->inst[inst].node && IS_LABEL_SH_OR_PIN(type)) {
    int own_value;
    found = bus_hilight_hash_lookup(xctx->inst[inst].node[0], 0, XLOOKUP) ? 1 : 0;
    if(found) bus_hilight_hash_lookup(xctx->inst[inst].node[0], 0, XDELETE);
    /* issue 1918: ...and the label's or pin's own highlight (a search on its name), which
     * no pass over the nets takes away any more */
    if(hilight_inst_own_value(inst, &own_value)) {
      inst_hilight_hash_lookup(inst, 0, XDELETE);
      found = 1;
    }
  } else {
    found = inst_hilight_hash_lookup(inst, 0, XLOOKUP) ? 1 : 0;
    if(found) inst_hilight_hash_lookup(inst, 0, XDELETE);
  }
  if(found) {
    xctx->inst[inst].color = -10000;
    propagate_hilights(0, 1, XINSERT_NOREPLACE);
    if(!fast) {
      draw();
      net_hilight_anim_update();
      net_hilight_sync_descend_windows();
    }
  }
  return found;
}

static void send_net_to_bespice(int simtype, const char *node)
{
  int c, k, tok_mult;
  Node_hashentry *node_entry;
  const char *expanded_tok;
  const char *tok;
  char color_str[30];

  set_rawfile_for_bespice();

  if(!node || !node[0]) return;
  tok = node;
  node_entry = bus_node_hash_lookup(tok, "", XLOOKUP, 0, "", "", "", "");
  if(tok[0] == '#') tok++;
  if(node_entry  && (node_entry->d.port == 0 || !strcmp(xctx->sch_path[xctx->currsch], ".") )) {
    char *t=NULL, *p=NULL;
    c = get_color(xctx->hilight_color);
    sprintf(color_str, "#%02x%02x%02x", xctx->xcolor_array[c].red>>8, xctx->xcolor_array[c].green>>8,
                                       xctx->xcolor_array[c].blue>>8);
    expanded_tok = expandlabel(tok, &tok_mult);
    my_strdup2(_ALLOC_ID_, &p, xctx->sch_path[xctx->currsch]+1);
    for(k=1; k<=tok_mult; ++k) {
      my_strdup(_ALLOC_ID_, &t, find_nth(expanded_tok, ",", "", 0, k));
      /* bespice command syntax :
            add_voltage_on_spice_node_to_plot <plot name> <section name> <hierarchical spice node name> <flag clear> [<color>]
                plot name is "*" => automatic
                section name is empty => automatic or user defined
      */
      tclvareval(
              "puts $bespice_server_getdata(sock) ",
              "{add_voltage_on_spice_node_to_plot * \"\" \"",
              p, t, "\" 0 ", color_str, "}",
              NULL);
    }
    my_free(_ALLOC_ID_, &p);
    my_free(_ALLOC_ID_, &t);
  }
}

/* casemode item 4: `case_mode` is the gesture's resolved mode -- see
 * hilight_sender_case_mode(). It is a parameter and not a call because
 * hilight_net() sends one query per selected net and the resolution is
 * uncached. Spec doc/claude/specs/raw_case_mode.md section 11. */
static void send_net_to_graph(char **s, int simtype, const char *tok, int case_mode)
{
  int c, k, tok_mult;
  char ss[1024] = "";
  char *t=NULL;
  char *fqnet;

  if(!tok || !tok[0]) return;
  if(tok[0] == '#') tok++;
  c = get_color(xctx->hilight_color);
  fqnet = resolved_net(tok);
  if(!fqnet) return;
  tok_mult = count_items(fqnet, ",", "");
  for(k=1; k<=tok_mult; ++k) {
    my_strdup(_ALLOC_ID_, &t, find_nth(fqnet, ",", "", 0, k));
    if(!t) continue;
    if(sender_folds_lower(case_mode)) strtolower(t);
    if(simtype == 0 ) { /* ngspice */
      dbg(1, "s color=%d\n", t, c);
      my_snprintf(ss, S(ss), "%s %d ", t, c);
      my_strcat(_ALLOC_ID_, s, ss);
    } else { /* Xyce */
      my_snprintf(ss, S(ss), "%s %d", t, c);
      my_strcat(_ALLOC_ID_, s, ss);
    }

  }
  my_free(_ALLOC_ID_, &t);
  my_free(_ALLOC_ID_, &fqnet);
}

static void send_net_to_gaw(int simtype, const char *node, int case_mode)
{
  int c, k, tok_mult;
  Node_hashentry *node_entry;
  const char *expanded_tok;
  const char *tok;
  char color_str[8];

  if(!node || !node[0]) return;
  tok = node;
  node_entry = bus_node_hash_lookup(tok, "", XLOOKUP, 0, "", "", "", "");
  if(tok[0] == '#') tok++;
  if(node_entry  && (node_entry->d.port == 0 || !strcmp(xctx->sch_path[xctx->currsch], ".") )) {
    char *t=NULL, *p=NULL;
    char *path;
    c = get_color(xctx->hilight_color);
    sprintf(color_str, "%02x%02x%02x", xctx->xcolor_array[c].red>>8, xctx->xcolor_array[c].green>>8,
                                       xctx->xcolor_array[c].blue>>8);
    expanded_tok = expandlabel(tok, &tok_mult);
    tcleval("setup_tcp_gaw");
    if(tclresult()[0] == '0') return;
    my_strdup2(_ALLOC_ID_, &p, xctx->sch_path[xctx->currsch]+1);
    path = p;
    /* casemode item 4: the PATH is gated too, not only the token. */
    if(sender_folds_lower(case_mode)) strtolower(path);
    for(k=1; k<=tok_mult; ++k) {
      my_strdup(_ALLOC_ID_, &t, find_nth(expanded_tok, ",", "", 0, k));
      if(sender_folds_lower(case_mode)) strtolower(t);
      if(simtype == 0 ) { /* ngspice */
        tclvareval("puts $gaw_fd {copyvar v(", path, t,
                    ") sel #", color_str, "}\nvwait gaw_fd\n", NULL);
      } else { /* Xyce */
        tclvareval("puts $gaw_fd {copyvar v(", path, t,
                    ") sel #", color_str, "}\nvwait gaw_fd\n", NULL);
      }
    }
    my_free(_ALLOC_ID_, &p);
    my_free(_ALLOC_ID_, &t);
  }
}

static void send_current_to_bespice(int simtype, const char *node)
{
  int c, k, tok_mult;
  const char *expanded_tok;
  const char *tok;
  char color_str[30];
  char *t=NULL, *p=NULL;

  set_rawfile_for_bespice();

  if(!node || !node[0]) return;
  tok = node;
  /* c = PINLAYER; */
  c = get_color(xctx->hilight_color);
  sprintf(color_str, "#%02x%02x%02x", xctx->xcolor_array[c].red>>8, xctx->xcolor_array[c].green>>8,
                                     xctx->xcolor_array[c].blue>>8);
  expanded_tok = expandlabel(tok, &tok_mult);
  my_strdup2(_ALLOC_ID_, &p, xctx->sch_path[xctx->currsch]+1);
  for(k=1; k<=tok_mult; ++k) {
    my_strdup(_ALLOC_ID_, &t, find_nth(expanded_tok, ",", "", 0, k));
    /* bespice command syntax :
        add_current_through_spice_device_to_plot <plot name> <section name> <hierarchical spice device name> <flag clear> [<color>]
            plot name is "*" => automatic
            section name is empty => automatic or user defined
    */
    tclvareval(
          "puts $bespice_server_getdata(sock) ",
          "{add_current_through_spice_device_to_plot * \"\" \"",
          p, t, "\" 0 ", color_str, "}",
          NULL);
  }
  my_free(_ALLOC_ID_, &p);
  my_free(_ALLOC_ID_, &t);
}

static void send_current_to_graph(char **s, int simtype, const char *node, int case_mode)
{
  int c, k, tok_mult, start_level, there_is_hierarchy;
  const char *expanded_tok;
  const char *tok;
  char *t=NULL, *p=NULL, *path;
  char ss[1024] = "";
  char vdot[3];

  if(!node || !node[0]) return;
  tok = node;
  c = get_color(xctx->hilight_color);
  expanded_tok = expandlabel(tok, &tok_mult);
  my_strdup2(_ALLOC_ID_, &p, xctx->sch_path[xctx->currsch]+1);
  path = p;
  start_level = sch_waves_loaded();
  if(path) {
    int skip = 0;
    /* skip path components that are above the level where raw file was loaded */
    while(*path && skip < start_level) {
      if(*path == '.') skip++;
      ++path;
    }
  }
  /* casemode item 4: the PATH is gated too. */
  if(sender_folds_lower(case_mode)) strtolower(path);
  there_is_hierarchy = (strstr(path, ".") != NULL);
  for(k=1; k<=tok_mult; ++k) {
    my_strdup(_ALLOC_ID_, &t, find_nth(expanded_tok, ",", "", 0, k));
    if(sender_folds_lower(case_mode)) strtolower(t);
    if(!simtype) { /* ngspice */
      /* the prefix follows the token's own first character -- see
       * sender_current_prefix(), which records the measurement */
      my_snprintf(ss, S(ss), "i(%s%s%s) %d",
                  there_is_hierarchy ? sender_current_prefix(t, vdot) : "", path, t, c);
      my_strcat(_ALLOC_ID_, s, ss);
    } else { /* Xyce */
      /*
      my_snprintf(ss, S(ss), "%s%s%s#branch %d", there_is_hierarchy ? "v." : "",
                  path, (there_is_hierarchy ? t+1 : t) , c);
      */
      my_snprintf(ss, S(ss), "i(%s%s) %d", path, t, c);
      my_strcat(_ALLOC_ID_, s, ss);
    }
  }
  my_free(_ALLOC_ID_, &p);
  my_free(_ALLOC_ID_, &t);
}

static void send_current_to_gaw(int simtype, const char *node, int case_mode)
{
  int c, k, tok_mult, there_is_hierarchy;
  const char *expanded_tok;
  const char *tok;
  char color_str[8];
  char *t=NULL, *p=NULL, *path;
  char vdot[3];

  if(!node || !node[0]) return;
  tok = node;
  /* c = PINLAYER; */
  c = get_color(xctx->hilight_color);
  sprintf(color_str, "%02x%02x%02x", xctx->xcolor_array[c].red>>8, xctx->xcolor_array[c].green>>8,
                                     xctx->xcolor_array[c].blue>>8);
  expanded_tok = expandlabel(tok, &tok_mult);
  tcleval("setup_tcp_gaw");
  if(tclresult()[0] == '0') return;
  my_strdup2(_ALLOC_ID_, &p, xctx->sch_path[xctx->currsch]+1);
  path = p;
  /* casemode item 4: path and token both gated. NOTE, observed and deliberately
   * NOT changed here: this function's Xyce arm LOWERCASES (it shares these two
   * calls with the spice arm) while create_plot_cmd()'s Xyce arm UPPERCASES.
   * That divergence predates this item and unifying it is not item 4's scope --
   * recorded in spec section 11 so it is a known hole, not a surprise. */
  if(sender_folds_lower(case_mode)) strtolower(path);
  there_is_hierarchy = (xctx->currsch > 0);
  for(k=1; k<=tok_mult; ++k) {
    my_strdup(_ALLOC_ID_, &t, find_nth(expanded_tok, ",", "", 0, k));
    if(sender_folds_lower(case_mode)) strtolower(t);
    if(!simtype) { /* spice */
      /* the prefix follows the token -- see sender_current_prefix() */
      tclvareval("puts $gaw_fd {copyvar i(",
                  there_is_hierarchy ? sender_current_prefix(t, vdot) : "", path, t,
                  ") sel #", color_str, "}\nvwait gaw_fd\n", NULL);
    } else {       /* Xyce */
      char *c=p;
      while(*c){
        if(*c == '.') *c = ':'; /* Xyce uses : as path separator */
        ++c;
      }
      /*
      tclvareval("puts $gaw_fd {copyvar ", there_is_hierarchy ? "V:" : "",
                  path,  there_is_hierarchy ? t+1 : t , "#branch",
                  " sel #", color_str, "}\nvwait gaw_fd\n", NULL);
      */
      tclvareval("puts $gaw_fd {copyvar i(", path, t ,")",
                  " sel #", color_str, "}\nvwait gaw_fd\n", NULL);
    }
  }
  my_free(_ALLOC_ID_, &p);
  my_free(_ALLOC_ID_, &t);
}

/* Compare instance name 'inst' (which may carry a [..] vector suffix, e.g. x_d[1:0])
 * against a hierarchy-path component 'comp' of length 'clen' (which, for a vector
 * instance, is an EXPANDED slice name like x_d[1]). Match on the base name, i.e. the
 * text before any '['. See doc/claude/specs/buried_net_hilight.md §8.4 — exact
 * per-slice matching for vector instances is a documented v1 approximation. */
static int buried_name_match(const char *inst, const char *comp, int clen)
{
  int a, b;
  if(!inst) return 0;
  for(a = 0; inst[a] && inst[a] != '['; ++a);
  for(b = 0; b < clen && comp[b] != '['; ++b);
  return a == b && !strncmp(inst, comp, (size_t)a);
}

/* Is instance i shown as highlighted at the CURRENT level through one of its pins?
 * Mirrors the pin scan in propagate_hilights() but read-only and independent of
 * inst[].color, so the buried-cue exclusion is robust on every code path. */
static int buried_inst_pin_hilighted(int i)
{
  xSymbol *sym;
  const char *type;
  int j, rects;
  if(xctx->inst[i].ptr < 0) return 0;
  sym = xctx->inst[i].ptr + xctx->sym;
  type = sym->type;
  if(!type || !xctx->inst[i].node) return 0;
  if(IS_LABEL_SH_OR_PIN(type)) {
    return xctx->inst[i].node[0] &&
           bus_hilight_hash_lookup(xctx->inst[i].node[0], 0, XLOOKUP) != NULL;
  }
  rects = sym->rects[PINLAYER];
  for(j = 0; j < rects; ++j) {
    if(xctx->inst[i].node[j] &&
       bus_hilight_hash_lookup(xctx->inst[i].node[j], 0, XLOOKUP)) return 1;
  }
  return 0;
}

/* Buried-net highlight cue (see doc/claude/specs/buried_net_hilight.md).
 * Mark each instance at the current level whose subtree contains a highlighted net
 * that is NOT exposed at the instance's pins, so a highlight buried below survives
 * ascending. inst[i].buried_hilight holds the style index of such a net (the lowest
 * among several), or -1 for none.
 *
 * Derived state recomputed from xctx->hilight_table here (in propagate_hilights, on
 * every highlight change / descend / ascend) — NEVER per draw or per animation frame.
 * A buried net is identified by its hierarchy path being STRICTLY deeper than the
 * current path through some child instance; this is inherently recursive over depth
 * (the same deep net flags x_d at C, x_c at B, x_b at A) via prefix matching against
 * the current path alone. */
static void compute_buried_hilights(void)
{
  int i, k;
  const char *P = xctx->sch_path[xctx->currsch];
  int lp = (int) strlen(P);
  Hilight_hashentry *e;
  unsigned int *bseq; /* per-instance apply-seq of the winning (most recent) buried net */

  for(i = 0; i < xctx->instances; ++i) xctx->inst[i].buried_hilight = -1;
  if(xctx->instances <= 0) return;
  bseq = my_calloc(_ALLOC_ID_, xctx->instances, sizeof(unsigned int));

  for(i = 0; i < HASHSIZE; ++i) {
    for(e = xctx->hilight_table[i]; e; e = e->next) {
      const char *rest, *dot;
      int clen, style;
      if(e->value < 0) continue;                  /* sim logic level, not a style cue */
      if(!e->token || e->token[0] == ' ') continue; /* skip instance/label entries (derived
                                                     * from nets; the net entry carries style) */
      if(!e->path || (int) strlen(e->path) <= lp) continue; /* at/above level: not buried */
      if(strncmp(e->path, P, (size_t)lp)) continue;         /* not under current level */
      rest = e->path + lp;                        /* immediate child component + tail */
      dot = strchr(rest, '.');
      clen = dot ? (int)(dot - rest) : (int) strlen(rest);
      if(clen <= 0) continue;
      style = e->value;
      for(k = 0; k < xctx->instances; ++k) {
        if(!buried_name_match(xctx->inst[k].instname, rest, clen)) continue;
        if(buried_inst_pin_hilighted(k)) continue; /* visible here via a pin: no cue */
        /* most-recently-applied buried net wins the cue style (per the spec); -1 = unset */
        if(xctx->inst[k].buried_hilight == -1 || e->seq >= bseq[k]) {
          xctx->inst[k].buried_hilight = style;
          bseq[k] = e->seq;
        }
      }
    }
  }
  my_free(_ALLOC_ID_, &bseq);
}

/* hilight/clear pin/label instances attached to hilight nets, or instances with "highlight=true"
 * attr if en_hilight_conn_inst option is set
 */
void propagate_hilights(int set, int clear, int mode)
{
  int i, hilight_connected_inst;
  Hilight_hashentry *entry;
  char *type;
  int en_hi;
  int own_value;

  dbg(1, "propagate_hilights() for %s\n", xctx->current_name);
  en_hi = tclgetboolvar("en_hilight_conn_inst");

  prepare_netlist_structs(0);
  for(i = 0; i < xctx->instances; ++i) {
    if(xctx->inst[i].ptr < 0 ) {
      dbg(0, "propagate_hilights(): .ptr<0, unbound symbol: inst %d, name=%s sch=%s\n",
          i, xctx->inst[i].instname, xctx->current_name);
      continue;
    }
    type = (xctx->inst[i].ptr+ xctx->sym)->type;
    hilight_connected_inst = en_hi &&
      ((xctx->inst[i].flags & HILIGHT_CONN) || ((xctx->inst[i].ptr+ xctx->sym)->flags & HILIGHT_CONN));
    /* issue 1918: an instance the user highlighted by itself keeps that colour, whatever
     * its nets do: its row is the user's own (hilight_inst_own()) and no pass over the nets
     * takes it away or paints over it. This is the arm every reload of the sheet comes
     * through (the way back from a descend, an undo, the end of a netlist), where the
     * colours have been reset and the table is all there is. Whatever the symbol is: one
     * that states no type had its highlight set once and never again. In a pass that only
     * clears as well: the colour of such an instance is its row's, whatever the pass is. */
    if(hilight_inst_own_value(i, &own_value)) xctx->inst[i].color = own_value;
    /* hilight/clear instances with highlight=true attr set and en_hilight_conn_inst option is set ... */
    else if(type && !IS_LABEL_SH_OR_PIN(type)) {
      if (hilight_connected_inst) {
        int rects, j, nohilight_pins;
        if( (rects = (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER]) > 0 ) {
          nohilight_pins = 1;
          for(j=0;j<rects; ++j) {
            if( xctx->inst[i].node && xctx->inst[i].node[j]) {
              entry=bus_hilight_hash_lookup(xctx->inst[i].node[j], 0, XLOOKUP);
              if(entry) {
                /* at least one connected net is hilighted: keep instance hilighted. issue
                 * 1918: also in a pass that sets and clears at once, which every reload
                 * of the sheet is; there the colour set here was taken off again below. */
                nohilight_pins = 0;
                /* ...and in a pass that only clears, a device left with no colour takes
                 * its net's: the user took the device's own highlight off while a net it
                 * sits on is highlighted (unhilight_net(), unhilight_instname()) */
                if(set || (clear && xctx->inst[i].color == -10000)) {
                  xctx->inst[i].color=entry->value;
                  inst_hilight_hash_lookup(i, entry->value, XINSERT_NOREPLACE);
                }
                break;
              }
            }
          }
          if(nohilight_pins && clear) {
            /* issue 1911: ...and its row goes with it, as the row of a label or pin
             * below: no net it is connected to is highlighted any more */
            xctx->inst[i].color=-10000;
            inst_hilight_hash_lookup(i, 0, XDELETE);
          }
        }
      }
      else {
        entry=inst_hilight_hash_lookup(i, 0, XLOOKUP);
        if (entry && set) xctx->inst[i].color=entry->value;
      }
    /* ... else hilight/clear pin/label instances attached to hilight nets */
    } else if(type && xctx->inst[i].node && IS_LABEL_SH_OR_PIN(type) ) {
      entry=bus_hilight_hash_lookup( xctx->inst[i].node[0], 0, XLOOKUP);
      if(entry && set) {
        xctx->inst[i].color = entry->value;
        inst_hilight_hash_lookup(i, entry->value, XINSERT_NOREPLACE);
      }
      else if(!entry && clear) {
        /* issue 1911: the row the set arm above entered for this label or pin goes with
         * its net's. Left in the table it kept hilight_nets at 1 with nothing coloured,
         * and kept its old value when the net was highlighted again in another colour
         * (the set arm enters it with XINSERT_NOREPLACE). */
        xctx->inst[i].color = -10000;
        inst_hilight_hash_lookup(i, 0, XDELETE);
      }
    }
  }
  xctx->hilight_nets = there_are_hilights();
  if(xctx->hilight_nets && xctx->enable_drill && set) drill_hilight(mode);
  /* recompute the buried-net cue from the (now final, post-drill) highlight table */
  compute_buried_hilights();
}

/* use negative values to bypass the normal hilight color enumeration */
#define LOGIC_0      -12  /* 0 */
#define LOGIC_1      -5   /* 1 */
#define LOGIC_X      -1   /* 2 */
#define LOGIC_Z      -13  /* 3 */
#define LOGIC_NOUP    0   /* 4 don't update */

#define STACKMAX 200

static int get_logic_value(int inst, int n)
{
  int /* mult, */ val = 2; /* LOGIC_X */
  Hilight_hashentry *entry;
  /* char *netname = NULL; */

  if(!xctx->inst[inst].node || !xctx->inst[inst].node[n]) return val;
  /* fast option: dont use net_name() (no expandlabel though) */
  /* THIS MUST BE DONE TO HANDLE VECTOR INSTANCES/BUSES */
  /* my_strdup(xxxx, &netname, net_name(inst, n, &mult, 1, 0)); */
  entry=hilight_hash_lookup(xctx->inst[inst].node[n], 0, XLOOKUP);
  if(entry) {
    val = entry->value;
    val = (val == LOGIC_0) ? 0 : (val == LOGIC_1) ? 1 : (val == LOGIC_Z) ? 3 : 2;
    /* dbg(1, "get_logic_value(): inst=%d pin=%d net=%s val=%d\n", inst, n, netname, val); */
  }
  /* my_free(xxxx, &netname); */
  return val;
}

static int eval_logic_expr(int inst, int output)
{
  int stack[STACKMAX];
  int pos = 0, i, s, sp = 0;
  char *str;
  int res = 0;

  stack[0] = 2; /* default if nothing is calculated: LOGIC_X */
  str = xctx->simdata[inst].pin[output].function;
  dbg(1, "eval_logic_expr(): inst=%d pin=%d function=%s\n", inst, output, str ? str : "<NULL>");
  if(!str) return 2; /* no logic function defined, return LOGIC_X */
  while(str[pos]) {
    switch(str[pos]) {
      case 'd': /* duplicate top element*/
        if(sp > 0 && sp < STACKMAX) {
          stack[sp] = stack[sp - 1];
          ++sp;
        }
        break;
      case 'r': /* rotate down: bottom element goes to top */
        if(sp > 1) {
          s = stack[0];
          for(i = 0 ; i < sp - 1; ++i) stack[i] = stack[i + 1];
          stack[sp - 1] = s;
        }
        break;
      case 'x': /* exchange top 2 operands */
        if(sp > 1) {
           s = stack[sp - 2];
           stack[sp - 2] =  stack[sp - 1];
           stack[sp - 1] = s;
        }
        break;
      case '~': /* negation operator */
        if(sp > 0) {
          sp--;
          if(stack[sp] < 2) stack[sp] = !stack[sp];
          else stack[sp] = 2;
          ++sp;
        }
        break;
      case  'z': /* Tristate driver [signal,enable,'z']-> signal if z==1, Z (3) otherwise */
        if(sp > 1) {
          s = stack[sp - 1];
          stack[sp - 2] = (s > 1) ? 2 : (s == 1 ) ? stack[sp - 2] : 3;
          sp--;
        }
        break;
      case 'R': /* resolution operator, resolve output based on 2 inputs */
        if(sp > 1) {
          s = stack[sp - 1];
          i = stack[sp - 2];
          if(s == 2 || i == 2) res = 2;  /*    s 0 1 X Z   */
          else if(s == 3)      res = i;  /*  i   -------   */
          else if(i == 3)      res = s;  /*  0 | 0 X X 0   */
          else if(i == s)      res = i;  /*  1 | X 1 X 1   */
          else                 res = 2;  /*  X | X X X X   */
          stack[sp - 2] = res;           /*  Z | 0 1 X Z   */
          sp--;
        }
        break;
      case 'M': /* mux operator */
        if(sp > 2) {
          s = stack[sp - 1];
          if(s < 2) {
            stack[sp - 3] = (s == 0) ? stack[sp - 3] : (s == 1) ? stack[sp - 2] : 2;
          }
          else stack[sp - 3] = 2; /* setting to 2 (X) may lead to simulation deadlocks */
          sp -=2;
        }
        break;
      case 'm': /* mux operator , lower priority*/
        if(sp > 2) {
          s = stack[sp - 1];
          stack[sp - 3] = (stack[sp - 3] == 2) ? 4 : stack[sp - 3]; /* if LOGIC_X set to don't update */
          stack[sp - 2] = (stack[sp - 2] == 2) ? 4 : stack[sp - 2]; /* if LOGIC_X set to don't update */
          if(s < 2) {
            stack[sp - 3] = (s == 0) ? stack[sp - 3]  : stack[sp - 2];
          }
          else stack[sp - 3] = 4; /* don't update, to avoid deadlocks */
          sp -=2;
        }
        break;
      case '|': /* or operator */
        if(sp > 1) {
          res = 0;
          for(i = sp - 2; i < sp; ++i) {
            if(stack[i] == 1) {
              res = 1;
              break;
            } else if(stack[i] > 1) {
              res = 2;
            }
          }
          stack[sp - 2] = res;
          sp--;
        }
        break;
      case '&': /* and operator */
        if(sp > 1) {
          res = 1;
          for(i = sp - 2; i < sp; ++i) {
            if(stack[i] == 0) {
              res = 0;
              break;
            } else if(stack[i] > 1) {
              res = 2;
            }
          }
          stack[sp - 2] = res;
          sp--;
        }
        break;
      case '^': /* xor operator */
        if(sp > 1) {
          res = 0;
          for(i = sp - 2; i < sp; ++i) {
            if(stack[i] < 2) {
              res = res ^ stack[i];
            }
            else {
              res = 2;
              break;
            }
          }
          stack[sp - 2] = res;
          sp--;
        }
        break;
      case 'L': /* logic low (0) */
        if(sp < STACKMAX) {
          stack[sp++] = 0;
        }
        break;
      case 'H': /* logic high (1) */
        if(sp < STACKMAX) {
          stack[sp++] = 1;
        }
        break;
      case 'Z': /* logic Z (3) */
        if(sp < STACKMAX) {
          stack[sp++] = 3;
        }
        break;
      case 'U': /* Do not assign to node */
        if(sp < STACKMAX) {
          stack[sp++] = 4;
        }
        break;
      default:
        break;
    } /* switch */
    if(isdigit(str[pos])) {
      if(sp < STACKMAX) {
        char *num = str + pos;
        while(isdigit(str[++pos])) ;
        pos--; /* push back last non digit character */
        stack[sp++] = get_logic_value(inst, atoi(num));
      }
      else dbg(0, "eval_logic_expr(): stack overflow!\n");
    }
    ++pos;
  } /* while */
  dbg(1, "eval_logic_expr(): inst %d output %d, returning %d\n", inst, output, stack[0]);
  return stack[0];
}


/* fast access to symbol "function#" and symbol pin "clock" and "goto" attributes
 * to minimize get_token_value() lookups in simulation loops
 */

static void create_simdata(void)
{
  int i, j;
  const char *str;
  free_simdata();
  my_realloc(_ALLOC_ID_, &xctx->simdata, xctx->instances * sizeof(Simdata));
  xctx->simdata_ninst =  xctx->instances;
  for(i = 0; i < xctx->instances; ++i) {
    xSymbol *symbol = xctx->inst[i].ptr + xctx->sym;
    int npin = symbol->rects[PINLAYER];
    xctx->simdata[i].pin = NULL;
    if(npin) my_realloc(_ALLOC_ID_, &xctx->simdata[i].pin, npin * sizeof(Simdata_pin));
    xctx->simdata[i].npin = npin;
    for(j = 0; j < npin; ++j) {
      char function[20];
      xctx->simdata[i].pin[j].function=NULL;
      xctx->simdata[i].pin[j].go_to=NULL;
      my_snprintf(function, S(function), "function%d", j);
      my_strdup(_ALLOC_ID_, &xctx->simdata[i].pin[j].function, get_tok_value(symbol->prop_ptr, function, 0));
      my_strdup(_ALLOC_ID_, &xctx->simdata[i].pin[j].go_to,
                get_tok_value(symbol->rect[PINLAYER][j].prop_ptr, "goto", 0));
      str = get_tok_value(symbol->rect[PINLAYER][j].prop_ptr, "clock", 0);
      xctx->simdata[i].pin[j].clock = str[0] ? str[0] - '0' : -1;
    }
  }
}

void free_simdata(void)
{
  int i, j;

  if(xctx->simdata) {
    for(i = 0; i < xctx->simdata_ninst; ++i) { /* can not use xctx->instances if a new sch is loaded */
      int npin = xctx->simdata[i].npin;
      for(j = 0; j < npin; ++j) {
        my_free(_ALLOC_ID_, &xctx->simdata[i].pin[j].function);
        my_free(_ALLOC_ID_, &xctx->simdata[i].pin[j].go_to);
      }
      if(npin) my_free(_ALLOC_ID_, &xctx->simdata[i].pin);
    }
    my_free(_ALLOC_ID_, &xctx->simdata);
  }
  xctx->simdata_ninst = 0;
}

static void propagate_logic()
{
  /* char *propagated_net=NULL; */
  int found, iter = 0 /* , mult */;
  int i, j, npin;
  int propagate;
  Hilight_hashentry  *entry;
  int val, newval;
  static const int map[] = {LOGIC_0, LOGIC_1, LOGIC_X, LOGIC_Z, LOGIC_NOUP};

  prepare_netlist_structs(0);
  if(!xctx->simdata) create_simdata();

  for(i=0; i<xctx->instances; ++i)
    for(j=0;j < xctx->simdata[i].npin; ++j)
      xctx->simdata[i].pin[j].value=-10000;
  tclvareval(xctx->top_path, ".statusbar.12 configure -text {*BUSY*}", NULL);
  while(1) {
    dbg(1, "propagate_logic(): main loop iteration\n");
    found=0;
    for(i=0; i<xctx->instances; ++i) {
      npin = xctx->simdata[i].npin;
      for(j=0; j<npin; ++j) {
        if(xctx->simdata && xctx->simdata[i].pin && xctx->simdata[i].pin[j].go_to) {
          int n = 1;
          const char *propag;
          int clock_pin, clock_val, clock_oldval;
          clock_pin = xctx->simdata[i].pin[j].clock;
          if(clock_pin != -1) {
            /* no bus_hilight_lookup --> no bus expansion */
            entry = NULL;
            if(xctx->inst[i].node && xctx->inst[i].node[j]) {
              entry = hilight_hash_lookup(xctx->inst[i].node[j], 0, XLOOKUP); /* clock pin */
            }
            clock_val =  (!entry) ? LOGIC_X : entry->value;
            clock_oldval =  (!entry) ? LOGIC_X : entry->oldvalue;
            if(entry) {
                if(clock_pin == 0) { /* clock falling edge */
                  if( clock_val == clock_oldval) continue;
                  if( clock_val != LOGIC_0) continue;
                  if(entry && (entry->time < xctx->hilight_time)) continue;
                } else if(clock_pin == 1) { /* clock rising edge */
                  if( clock_val == clock_oldval) continue;
                  if( clock_val != LOGIC_1) continue;
                  if(entry && (entry->time < xctx->hilight_time)) continue;
                } else if(clock_pin == 2) { /* set/clear active low */
                  if( clock_val != LOGIC_0) continue;
                } else if(clock_pin == 3) { /* set/clear active high */
                  if( clock_val != LOGIC_1) continue;
                }
            }
          }
          dbg(1, "propagate_logic(): inst=%d pin %d, goto=%s\n", i,j, xctx->simdata[i].pin[j].go_to);
          while(1) {
            propag = find_nth(xctx->simdata[i].pin[j].go_to, ",", "", 0, n);
            ++n;
            if(!propag[0]) break;
            propagate = atoi(propag);
            if(propagate < 0 || propagate >= npin) {
               dbg(1, "Error: inst: %s, pin %d, goto set to %s <<%d>>\n",
                 xctx->inst[i].instname, j, xctx->simdata[i].pin[j].go_to, propagate);
                 continue;
            }
            if(!xctx->inst[i].node[propagate]) {
              dbg(1, "Error: inst %s, output in %d unconnected\n", xctx->inst[i].instname, propagate);
              break;
            }
            /* get net to propagate hilight to...*/
            /* fast option: dont use net_name() (no expandlabel though) */
            /* THIS MUST BE DONE TO HANDLE VECTOR INSTANCES/BUSES */
            /* my_strdup(xxx, &propagated_net, net_name(i, propagate, &mult, 1, 0)); */
            /* dbg(1, "propagate_logic(): inst %d pin %d propag=%s n=%d\n", i, j, propag, n);
             * dbg(1, "propagate_logic(): inst %d pin %d propagate=%d\n", i, j, propagate);
             * dbg(1, "propagate_logic(): propagated_net=%s\n", propagated_net); */
            /* add net to highlight list */
            /* no bus_hilight_lookup --> no bus expansion */
            newval = eval_logic_expr(i, propagate);
            val =  map[newval];

            if(newval != 4 && xctx->simdata[i].pin[propagate].value != val ) {
              found=1; /* keep looping until no more nets are found. */
              xctx->simdata[i].pin[propagate].value = val;
              dbg(1, "propagate_logic(): DRIVERS inst %s pin %d, net %s --> value %d\n",
                  xctx->inst[i].instname, j, xctx->inst[i].node[propagate], val);
            }
          } /* while( ith-goto )  */
        } /* if((xctx->simdata && xctx->simdata[i].pin && xctx->simdata[i].pin[j].go_to) */
      } /* for(j...) */
    } /* for(i...) */

    xctx->hilight_time++;

    /* update all values */
    for(i=0; i<xctx->instances; ++i) {
      for(j=0;j < xctx->simdata[i].npin; ++j) {
        if(xctx->simdata[i].pin[j].value != -10000) {
          if(!xctx->inst[i].node || !xctx->inst[i].node[j]) continue;
          entry = hilight_hash_lookup(xctx->inst[i].node[j], 0, XLOOKUP);
          if(!entry || xctx->hilight_time != entry->time) {
            hilight_hash_lookup(xctx->inst[i].node[j], xctx->simdata[i].pin[j].value, XINSERT);
            dbg(1, "propagate_logic(): UPDATE1 inst %s pin %d, net %s --> value %d\n",
                xctx->inst[i].instname, j, xctx->inst[i].node[j], xctx->simdata[i].pin[j].value);
          } else if(entry->value != xctx->simdata[i].pin[j].value &&
                     xctx->simdata[i].pin[j].value != LOGIC_Z) {
            hilight_hash_lookup(xctx->inst[i].node[j], xctx->simdata[i].pin[j].value, XINSERT);
            dbg(1, "propagate_logic(): UPDATE2 inst %s pin %d, net %s --> value %d\n",
                xctx->inst[i].instname, j, xctx->inst[i].node[j], xctx->simdata[i].pin[j].value);
          } else {
            dbg(1, "propagate_logic(): UPDATE3 inst %s pin %d, net %s --> value %d NOT assigned\n",
                xctx->inst[i].instname, j, xctx->inst[i].node[j], xctx->simdata[i].pin[j].value);
          }
        }
      }
    }
    if(!found) break;
    /* get out from infinite loops (circuit is oscillating) */
    tclvareval("update; expr {$::tclstop == 1}", NULL);
    if( tclresult()[0] == '1') break;
    ++iter;
  } /* while(1) */
  tclvareval(xctx->top_path, ".statusbar.12 configure -text {}", NULL);
  /* my_free(_ALLOC_ID_, &propagated_net); */
}

void logic_set(int value, int num, const char *net_name)
{
  int i, j, n, newval;
  char *type;
  xRect boundbox;
  int big =  xctx->wires> 2000 || xctx->instances > 2000 ;
  static const int map[] = {LOGIC_0, LOGIC_1, LOGIC_X, LOGIC_Z, LOGIC_NOUP};
  Hilight_hashentry  *entry;

  tclsetvar("tclstop", "0");
  prepare_netlist_structs(0);
  if(!xctx->simdata) create_simdata();
  rebuild_selected_array();
  newval = value;
  if(!xctx->no_draw && !big) {
    calc_drawing_bbox(&boundbox, 2);
    bbox(START, 0.0 , 0.0 , 0.0 , 0.0);
    bbox(ADD, boundbox.x1, boundbox.y1, boundbox.x2, boundbox.y2);
  }
  for(j = 0; j < num; ++j) {
    if(net_name) {
      if(value == -1) { /* toggle */
        entry = bus_hilight_hash_lookup(net_name, 0, XLOOKUP);
        if(entry)
          newval = (entry->value == LOGIC_1) ? 0 : (entry->value == LOGIC_0) ? 1 : 2;
        else newval = 2;
      }
      bus_hilight_hash_lookup(net_name, map[newval], XINSERT);
    } else for(i=0;i<xctx->lastsel; ++i)
    {
      char *node = NULL;
      n = xctx->sel_array[i].n;
      switch(xctx->sel_array[i].type) {
        case WIRE:
          node = xctx->wire[n].node;
          break;
        case ELEMENT:
          type = (xctx->inst[n].ptr+ xctx->sym)->type;
          if( type && xctx->inst[n].node && IS_LABEL_SH_OR_PIN(type) ) { /* instance must have a pin! */
            node = xctx->inst[n].node[0];
          }
          break;
        default:
          break;
      }
      if(node) {
        if(value == -1) { /* toggle */
          entry = bus_hilight_hash_lookup(node, 0, XLOOKUP);
          if(entry)
            newval = (entry->value == LOGIC_1) ? 0 : (entry->value == LOGIC_0) ? 1 : 2;
          else newval = 2;
        }
        bus_hilight_hash_lookup(node, map[newval], XINSERT);
      }
    }
    propagate_logic();
    propagate_hilights(1, 0, XINSERT);
  }
  if(!xctx->no_draw && !big) {
    calc_drawing_bbox(&boundbox, 2);
    bbox(ADD, boundbox.x1, boundbox.y1, boundbox.x2, boundbox.y2);
    bbox(SET , 0.0 , 0.0 , 0.0 , 0.0);
  }
  draw();
  if(!xctx->no_draw && !big) bbox(END , 0.0 , 0.0 , 0.0 , 0.0);
  tcleval("if { [info exists gaw_fd] } {close $gaw_fd; unset gaw_fd}\n");
}


void hilight_net(int viewer)
{
  int i, n;
  char *type;
  int sim_is_xyce;
  int incr_hi;
  char *s = NULL;
  /* hilight_replace (Cadence interactive 9/8): re-style an already-hilighted net instead
   * of leaving it (XINSERT vs XINSERT_NOREPLACE) and always advance the style cursor, so
   * pressing 9 again on the same net steps to the next style (spec net_hilight_styles §5.4) */
  int what = xctx->hilight_replace ? XINSERT : XINSERT_NOREPLACE;
  int adv  = xctx->hilight_replace; /* force per-net advance even when nothing newly added */
  /* casemode item 4: ONE resolution for the whole gesture, and only for the two
   * viewers that consult it. Source 3 of raw_resolve_case_mode() walks every
   * instance and wire (147 ms at 2000 instances), while this loop can send one
   * query per selected net -- and `viewer == 0` is the plain `xschem hilight` /
   * key-9 path, which sends nothing at all. The three send_*_to_bespice() arms
   * fold nothing and take no mode, so BESPICE must not pay for one either.
   * RAW_CASE_UNKNOWN is the unreachable-by-a-sender value. */
  int case_mode = RAW_CASE_UNKNOWN;
  incr_hi = tclgetboolvar("incr_hilight");
  prepare_netlist_structs(0);
  dbg(1, "hilight_net(): entering\n");
  rebuild_selected_array();
  tcleval("sim_is_xyce");
  sim_is_xyce = atoi( tclresult() );
  if(viewer == XSCHEM_GRAPH || viewer == GAW) case_mode = hilight_sender_case_mode();
  for(i=0;i<xctx->lastsel; ++i) {
   n = xctx->sel_array[i].n;
   switch(xctx->sel_array[i].type) {
    case WIRE:
         /* sets xctx->hilight_nets=1 */
     if(!xctx->wire[n].node) break;
     dbg(1, "hilight_net(): wire[n].node=%s, incr_hi=%d\n", xctx->wire[n].node, incr_hi);
     if(!bus_hilight_hash_lookup(xctx->wire[n].node, xctx->hilight_color, what)) {
       if(viewer == XSCHEM_GRAPH) {
         send_net_to_graph(&s, sim_is_xyce, xctx->wire[n].node, case_mode);
         dbg(1, "1 hilight_net(): send_net_to_graph() sets s=%s\n", s);
         dbg(1, "hilight_net(): wire[n].node=%s\n", xctx->wire[n].node);
       } else if(viewer == GAW) send_net_to_gaw(sim_is_xyce, xctx->wire[n].node, case_mode);
       else if(viewer == BESPICE) send_net_to_bespice(sim_is_xyce, xctx->wire[n].node);
     }
     if((xctx->some_nets_added || adv) && incr_hi) {
       incr_hilight_color();
     }
     break;
    case ELEMENT:
     type = (xctx->inst[n].ptr+ xctx->sym)->type;
     if( type && xctx->inst[n].node && IS_LABEL_SH_OR_PIN(type) ) { /* instance must have a pin! */
           /* sets xctx->hilight_nets=1 */
       dbg(1, "hilight_net(): node[0]=%s, incr_hi=%d\n", xctx->inst[n].node[0], incr_hi);
       if(!bus_hilight_hash_lookup(xctx->inst[n].node[0], xctx->hilight_color, what)) {
         if(viewer == XSCHEM_GRAPH) {
           send_net_to_graph(&s, sim_is_xyce, xctx->inst[n].node[0], case_mode);
           dbg(1, "2 hilight_net(): send_net_to_graph() sets s=%s\n", s);
           dbg(1, "hilight_net(): inst[n].node[0]=%s\n", xctx->inst[n].node[0]);
         }
         else if(viewer == GAW) send_net_to_gaw(sim_is_xyce, xctx->inst[n].node[0], case_mode);
         else if(viewer == BESPICE) send_net_to_bespice(sim_is_xyce, xctx->inst[n].node[0]);
       }
       if((xctx->some_nets_added || adv) && incr_hi) {
         incr_hilight_color();
       }
     } else {
       dbg(1, "hilight_net(): setting hilight flag on inst %d\n",n);
       /* xctx->hilight_nets=1; */  /* done in hilight_hash_lookup() */
       xctx->inst[n].color = xctx->hilight_color;
       hilight_inst_own(n, xctx->hilight_color); /* issue 1918 */
       if(type &&  (!strcmp(type, "ammeter") || !strcmp(type, "vsource")) ) {
         if(viewer == XSCHEM_GRAPH) send_current_to_graph(&s, sim_is_xyce, xctx->inst[n].instname, case_mode);
         else if(viewer == GAW) send_current_to_gaw(sim_is_xyce, xctx->inst[n].instname, case_mode);
         else if(viewer == BESPICE) send_current_to_bespice(sim_is_xyce, xctx->inst[n].instname);
       }
       if(incr_hi) incr_hilight_color();
     }
     break;
    default:
     break;
   }
  }
  if( viewer == XSCHEM_GRAPH && s) {
    tcl_call("graph_add_nodes_from_list", s, NULL, NULL); /* net names are .sch text, 0817 Z.4 */
    my_free(_ALLOC_ID_, &s);
  }
  if(!incr_hi) incr_hilight_color();
  if(xctx->hilight_nets) propagate_hilights(1, 0, XINSERT_NOREPLACE);
  tcleval("if { [info exists gaw_fd] } {close $gaw_fd; unset gaw_fd}\n");
}

/* Highlight the current selection Cadence-style (interactive key 9 / click-in-mode):
 * re-style nets that are already highlighted and advance the style cursor per net.
 * Forces incr_hilight on for the duration. Shared by the scheduler command and the
 * callback click handler so both behave identically. */
void hilight_net_styled(void)
{
  int save = tclgetboolvar("incr_hilight");
  tclsetboolvar("incr_hilight", 1);
  xctx->hilight_replace = 1;
  hilight_net(0);
  xctx->hilight_replace = 0;
  tclsetboolvar("incr_hilight", save);
  net_hilight_anim_update(); /* Pass 2a: a blinking style may have just been applied */
  net_hilight_sync_descend_windows(); /* issue 0073: push into linked descend children */
}

void unhilight_net(int keep_sel)
{
  int i,n;
  char *type;

  rebuild_selected_array();
  prepare_netlist_structs(0);
  dbg(1, "unhilight_net(): entering\n");
  for(i=0;i<xctx->lastsel; ++i) {
   n = xctx->sel_array[i].n;
   switch(xctx->sel_array[i].type) {
    case WIRE:
      bus_hilight_hash_lookup(xctx->wire[n].node, xctx->hilight_color, XDELETE);
     break;
    case ELEMENT:
     type = (xctx->inst[n].ptr+ xctx->sym)->type;
     if( type) {
       if( xctx->inst[n].node && IS_LABEL_SH_OR_PIN(type) ) { /* instance must have a pin! */
         bus_hilight_hash_lookup(xctx->inst[n].node[0], xctx->hilight_color, XDELETE);
         /* issue 1918: and the label's or pin's own highlight, if it has one (a row that
          * follows the net goes with the net in the pass below) */
         inst_hilight_hash_lookup(n, xctx->hilight_color, XDELETE);
       } else {
         inst_hilight_hash_lookup(n, xctx->hilight_color, XDELETE);
       }
     }
     xctx->inst[n].color = -10000;
     break;
    default:
     break;
   }
  }
  propagate_hilights(0, 1, XINSERT_NOREPLACE); /* will also clear xctx->hilight_nets if nothing left hilighted */
  draw();
  net_hilight_anim_update(); /* Pass 2a: removing the last blinking net must stop the tick */
  net_hilight_sync_descend_windows(); /* issue 0073: clear-through into linked descend children */

  if(!keep_sel) unselect_all(1); /* keep_sel: leave the selection intact (Cadence key 8) */
}

/* redraws the whole affected rectangle, this avoids artifacts due to antialiased text */
void redraw_hilights(int clear)
{
  if(!has_x) return;
  if(clear) clear_all_hilights();
  draw();
}


void select_hilight_net(void)
{
 char *type=NULL;
 int i;
 Hilight_hashentry *entry;
 int hilight_connected_inst;
 int en_hi;

 if(!xctx->hilight_nets) return;
 en_hi = tclgetboolvar("en_hilight_conn_inst");
 prepare_netlist_structs(0);
 for(i=0;i<xctx->wires; ++i) {
   if( (entry = bus_hilight_hash_lookup(xctx->wire[i].node, 0, XLOOKUP)) ) {
      xctx->wire[i].sel = SELECTED;
      set_first_sel(WIRE, i, 0);
   }
 }
 for(i=0;i<xctx->instances; ++i) {

  type = (xctx->inst[i].ptr+ xctx->sym)->type;
  hilight_connected_inst = en_hi &&
    ((xctx->inst[i].flags & HILIGHT_CONN) || ((xctx->inst[i].ptr+ xctx->sym)->flags & HILIGHT_CONN));
  if( xctx->inst[i].color != -10000) {
    dbg(1, "select_hilight_net(): instance %d flags & HILIGHT_CONN true\n", i);
     xctx->inst[i].sel = SELECTED;
     set_first_sel(ELEMENT, i, 0);
  }
  else if(hilight_connected_inst) {
    int rects, j;
    if( (rects = (xctx->inst[i].ptr+ xctx->sym)->rects[PINLAYER]) > 0 ) {
      for(j=0;j<rects; ++j) {
        if( xctx->inst[i].node && xctx->inst[i].node[j]) {
          entry=bus_hilight_hash_lookup(xctx->inst[i].node[j], 0, XLOOKUP);
          if(entry) {
            xctx->inst[i].sel = SELECTED;
            set_first_sel(ELEMENT, i, 0);
            break;
          }
        }
      }
    }
  } else if( type && xctx->inst[i].node && IS_LABEL_SH_OR_PIN(type) ) {
    entry=bus_hilight_hash_lookup(xctx->inst[i].node[0], 0, XLOOKUP);
    if(entry) {
      xctx->inst[i].sel = SELECTED;
      set_first_sel(ELEMENT, i, 0);
    }
  }
 }
 xctx->need_reb_sel_arr = 1;
 rebuild_selected_array(); /* sets or clears xctx->ui_state SELECTION flag */
 redraw_hilights(0);

}


/* 'extra' is a symbol's extra= attribute: the whitespace separated list of attribute
 * names the netlister treats as NODES rather than as instance parameters -- see
 * src/token.c ("extra is the list of attributes NOT to consider as instance
 * parameters"), where print_spice_subckt_nodes() emits them as subckt ports and
 * get_sym_template() keeps them out of the parameter list. Measured on the stock
 * library: xschem_library/rom8k/lvnot.sym carries extra="VCCPIN VSSPIN" and netlists
 * as `.subckt lvnot y a VCCPIN VSSPIN` / `x10 FN DDN vcc vss lvnot`.
 * Those, and only those, are the attributes that may rebind a net name in
 * resolved_net() -- see doc/claude/issues/0163-resolved-net-instance-attribute-lookup.md
 * The match is on WHOLE tokens, unlike the strstr() the netlister uses internally, so a
 * net named "EXTRA" can not be let through by an "EXTRANET" entry.
 *
 * Not static: token.c's netlister-side ERC check (issue 0165) must decide "is this
 * @token an extra=-declared NODE, or an ordinary instance parameter?" using exactly
 * the same rule, and two copies of that rule would drift. */
int attr_is_extra_node(const char *extra, const char *name)
{
  size_t l;
  const char *p;

  if(!extra || !name || !name[0]) return 0;
  l = strlen(name);
  p = extra;
  while(*p) {
    while(*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r') ++p;
    if(!*p) break;
    if(!strncmp(p, name, l) &&
       (p[l] == '\0' || p[l] == ' ' || p[l] == '\t' || p[l] == '\n' || p[l] == '\r')) return 1;
    while(*p && *p != ' ' && *p != '\t' && *p != '\n' && *p != '\r') ++p;
  }
  return 0;
}

/* returns the full path name of "net" recursively resolving port connections
 * propagating lower level nets to upper levels.
 * "net" can be a bussed net.
 * caller *MUST* free returned string */
char *resolved_net(const char *net)
{
  return resolved_net_from(net, -1);
}

/* Same, with an EXPLICIT top of the resolution: the returned name is measured from
 * hierarchy level "from_level" instead of from wherever a raw file happens to be
 * loaded. from_level < 0 keeps the shipped behavior (sch_waves_loaded(), i.e. the
 * level the current raw was loaded at, else the top).
 *
 * ASE-L needs the explicit form (issue 0168): a Direct Plot pick made while
 * descended must be named the way the SESSION's deck names it, and that deck's top
 * is the session's design -- which is a property of the session, not of whatever
 * raw the schematic window has loaded. With no raw loaded the two agree (both 0),
 * which is why every shipped caller can keep passing -1.
 * caller *MUST* free returned string */
char *resolved_net_from(const char *net, int from_level)
{
  char *rnet = NULL;
  Str_hashentry *entry;

  /* global node ? return as is */
  if(net && record_global_node(3, NULL, net)) {
    my_strdup(_ALLOC_ID_, &rnet, net);
    return rnet;
  }
  if(net) {
    char *n_s1, *n_s2;
    int k, mult, skip = 0;
    char *exp_net = NULL;
    char *resolved_net = NULL;
    int level = xctx->currsch;
    int start_level;
    char *path = xctx->sch_path[level] + 1, *path2 = NULL, *path2_ptr = NULL;

    dbg(1, "resolved_net(): net=%s\n", net);
    if(from_level >= 0) start_level = from_level;
    else start_level = sch_waves_loaded();
    if(start_level == -1) start_level = 0;
    if(start_level > xctx->currsch) start_level = xctx->currsch;
    if(path) {
      /* skip path components that are above the level where raw file was loaded */
      while(*path && skip < start_level) {
        if(*path == '.') skip++;
        ++path;
      }
    }
    dbg(1, "path=%s\n", path);
    my_strdup2(_ALLOC_ID_, &exp_net, expandlabel(net, &mult));
    n_s1 = exp_net;
    for(k = 0; k < mult; k++) {
      char *net_name = my_strtok_r(n_s1, ",", "", 0, &n_s2);
      level = xctx->currsch;
      n_s1 = NULL;
      /* strip the auto-net marker PER ELEMENT. This used to run once on the whole
       * token before expandlabel(), so only element 0 ever lost its '#'
       * ({D,#net1} -> D,#net1; descended, the '#' even landed mid-name as
       * X1.#net1) -- issue 0158. expandlabel() keeps '#' ('#' is in parselabel.l's
       * label character class) and distributes it over bracket bits, so #a[1:0]
       * still yields a[1],a[0]. The test stays LOOSE rather than using
       * is_auto_net_name(): a user-authored lab=#foo netlists as plain 'foo', so
       * this output-strip site must match that (issue 0156). Never strip a bare
       * "#" to the empty string -- the "," below is written regardless, which
       * would emit a stray separator. */
      if(net_name && net_name[0] == '#' && net_name[1]) net_name++;
      my_strdup2(_ALLOC_ID_, &resolved_net, net_name);
      dbg(1, "resolved_net(): resolved_net=%s\n", resolved_net);
      while(level > start_level) { /* check if net passed by attribute instead of by port */
        const char *ptr;
        /* ONLY an attribute the parent symbol declares in its extra= list may rebind a
         * net. hier_attr[].prop_ptr is the parent instance's ENTIRE property string, so
         * an ungated get_tok_value() let ANY attribute spelled like the net replace it:
         * a child net `value` came back as the instance's value=1k, `spice_ignore` as
         * false, `name` as the instance name, `m`/`wn` as device parameters. Measured on
         * the stock library too: rom8k/rom2_predec1's x9[15:0] carries a stray
         * VSSBPIN=VSS that lvnor2.sym's extra= does not list, and lvnor2.sch's VSSBPIN
         * wires (local nets, no such subckt port) resolved to VSS -- issue 0163.
         * sym_extra is captured next to prop_ptr at every write site (actions.c,
         * save.c, spice_netlist.c, spectre_netlist.c) and was, until now, read nowhere. */
        if(!attr_is_extra_node(xctx->hier_attr[level - 1].sym_extra, resolved_net)) break;
        ptr = get_tok_value(xctx->hier_attr[level - 1].prop_ptr, resolved_net, 0);
        /* When the INSTANCE does not carry the attribute at all, the node comes from the
         * symbol TEMPLATE default, and the netlister says so: translate() does exactly
         * this two-step (token.c ~5206). Without it an instance relying on
         * template="... VCCPIN=VCC" resolved to X1.VCCPIN while the netlist said VCC, and
         * the trace was silently not found -- issue 0164.
         * The guard is `!xctx->tok_size`, i.e. "the token is ABSENT from the instance
         * attributes", NOT "its value is empty", again mirroring translate(). Measured:
         * an instance carrying VCCPIN="" gets NO node in the netlist -- it does not
         * inherit the default -- so a present-but-empty attribute must stop the walk here
         * rather than fall through to the template.
         * get_tok_value() returns a pointer into a STATIC buffer, so this call invalidates
         * the previous one; that is fine because the previous value is known empty, but do
         * not rewrite this as `a[0] ? a : b` with both calls live at once. */
        if(!xctx->tok_size) ptr = get_tok_value(xctx->hier_attr[level - 1].templ, resolved_net, 0);
        if(ptr && ptr[0]) {
          /* Do NOT strip a leading '#' off the value here, unlike the input strip above
           * and unlike the portmap path (actions.c:3594-3599). MEASURED, ngspice-42: an
           * extra= value is passed onto the subckt call line VERBATIM (`X1 topn #hfoo c`),
           * and ngspice names that node `#hfoo`. A wire LABELLED `#hfoo` netlists as plain
           * `hfoo` -- so in one deck the two are DIFFERENT, unconnected nodes:
           *   hfoo 0.0V (from the label)   #hfoo 1.0V (from the binding)
           * Stripping here would therefore not clean up a name, it would name the wrong
           * node, and get_raw_index() -- which never strips '#' -- would resolve it to that
           * wrong node rather than fail. Each path must follow its OWN path's netlist: the
           * portmap strips because a pin-passed `#net1` really is `net1` downstream; this
           * one must not. Issue 0163 shipped a strip here on the opposite premise and it
           * was reverted once measured. */
          my_strdup2(_ALLOC_ID_, &resolved_net, ptr);
          dbg(1, "lcc[%d].prop_ptr=%s\n", level - 1, xctx->hier_attr[level - 1].prop_ptr);
          dbg(1, "resolved_net(): resolved_net=%s\n", resolved_net);
        } else {
          break;
        }
        level--;
      }
      while(level > start_level) { /* get net from parent nets attached to port if resolved_net is a port */
        entry = str_hash_lookup(&xctx->portmap[level], resolved_net, NULL, XLOOKUP);
        if(entry) {
          my_strdup2(_ALLOC_ID_, &resolved_net, entry->value);
          dbg(1, "resolved_net(): while loop: resolved_net=%s\n", resolved_net);
        }
        else break;
        level--;
      }
      my_strdup2(_ALLOC_ID_, &path2, path);
      skip = start_level;
      path2_ptr = path2;
      if(level == start_level) path2_ptr[0] = '\0';
      else while(*path2_ptr) {
        if(*path2_ptr == '.') skip++;
        if(skip == level) {
          *(path2_ptr +1) = '\0';
          break;
        }
        path2_ptr++;
      }
      dbg(1, "path2=%s level=%d start_level=%d\n", path2, level, start_level);

      if(record_global_node(3, NULL, resolved_net)) {
        /* a global net is flat: append it WITHOUT the path2 hierarchy prefix. Must
         * APPEND -- my_strdup2() here REPLACED the accumulator, so any global at
         * k>0 discarded every bus element resolved before it (issue 0157). */
        my_mstrcat(_ALLOC_ID_, &rnet, resolved_net, NULL);
      } else {
        my_mstrcat(_ALLOC_ID_, &rnet, path2, resolved_net, NULL);
      }
      if(k < mult - 1) my_strcat(_ALLOC_ID_, &rnet, ",");
    }
    if(resolved_net) my_free(_ALLOC_ID_, &resolved_net);
    my_free(_ALLOC_ID_, &path2);
    my_free(_ALLOC_ID_, &exp_net);
  }
  dbg(1, "resolved_net(): got %s, return %s\n", net, rnet);
  return rnet;
}

/* ===== Pass 2a: net-highlight animation (blink) ==================================== *
 * blink_ms makes a highlighted net's highlight toggle on/off in real time. The shared
 * foundation here (wall-clock source + ON/OFF gate + regional redraw + start/stop
 * predicate) is reused by Pass 2b (marching ants), which additionally animates the
 * anim/rate_persec columns. See doc/claude/specs/net_hilight_styles.md §2 and
 * doc/claude/suggestions/plan_net_hilight_styles.md "Pass 2". */

/* ui_state bits meaning a drawing gesture is in progress: pause animation during these
 * (a regional redraw mid-gesture would fight the gesture's own rubber-band drawing). */
#define HILIGHT_ANIM_BUSY (STARTWIRE | STARTRECT | STARTLINE | STARTSELECT | STARTMOVE | \
  STARTCOPY | STARTZOOM | STARTMERGE | STARTPAN | STARTPOLYGON | STARTARC | START_SYMPIN)

/* Wall-clock milliseconds driving the blink phase. Portable via Tcl_GetTime() (the
 * codebase avoids sys/time.h, and time() is seconds-only -> too coarse for blink). The
 * test hook (xschem net_hilight_test_now <ms>) forces a fixed time so a render can
 * deterministically sample an ON-phase vs OFF-phase frame ([[green-but-hollow]]). */
double net_hilight_now_ms(void)
{
  Tcl_Time t;
  if(xctx->net_hilight_test_active) return xctx->net_hilight_test_ms;
  Tcl_GetTime(&t);
  return (double)t.sec * 1000.0 + (double)t.usec / 1000.0;
}

/* NET_HILIGHT_TICK_MIN/MAX/BUSY moved to xschem.h (the redraw_hilight_region busy path in
 * scheduler.c reuses NET_HILIGHT_TICK_BUSY for its retry cadence). */
#define NET_HILIGHT_FRAME_MS  33.0   /* Pass 2b marching cadence: ~30fps (continuous scroll, no edge) */

/* Blink gate: ON if the style does not blink (blink_ms<=0), else a 50% duty cycle of
 * period blink_ms. 'now' is wall-clock ms from net_hilight_now_ms(). */
int net_hilight_style_on_now(NetHilightStyle *st, double now)
{
  double half;
  if(!st || st->blink_ms <= 0) return 1;
  half = st->blink_ms / 2.0;
  /* even half-period index -> ON (50% duty). Use fmod/floor, not an integer cast: 'now' is
   * epoch wall-clock ms (~1.7e12), which overflows a 32-bit long (Windows/ILP32). */
  return fmod(floor(now / half), 2.0) < 0.5;
}

/* Does this style do marching ants? Needs an anim direction, a dash pattern to scroll, and a
 * positive rate — the exact conditions under which net_hilight_march_offset returns nonzero.
 * Single source of truth so the animation gate, the frame cadence, and the offset all agree
 * (a marching-no-dash or rate<=0 style is warned about at parse and does NOT march). */
static int net_hilight_style_marches(NetHilightStyle *st)
{
  return st && st->anim != 0 && st->dash_len > 0 && st->rate_persec > 0;
}

/* Does this style drive the animation tick? Two independent animators (which compose):
 * blink (blink_ms>0, Pass 2a) and marching ants (Pass 2b, net_hilight_style_marches). */
static int net_hilight_style_animates(NetHilightStyle *st)
{
  return st && (st->blink_ms > 0 || net_hilight_style_marches(st));
}

/* Time (ms) until style st's next BLINK phase edge, given wall-clock 'now' (in (0, blink_ms/2]);
 * a non-blinking style has no edge -> the ceiling (also avoids a blink_ms==0 divide-by-zero,
 * mirroring net_hilight_style_on_now's guard). This is the only animator that applies to symbol
 * instances (marching is wire-only), so the instance scan uses this directly. */
static double net_hilight_blink_edge_ms(NetHilightStyle *st, double now)
{
  double half;
  if(st->blink_ms <= 0) return NET_HILIGHT_TICK_MAX;
  half = st->blink_ms / 2.0;
  return (floor(now / half) + 1.0) * half - now;
}

/* Time (ms) until style st's next visible change on a WIRE — min of the blink edge and, if the
 * style marches, the marching cadence. Marching scrolls at rate_persec*P pixels/sec (P = dash
 * period); the change-detection signature only flips when (int)offset advances a whole pixel, so
 * the useful wake interval is one dash-pixel-time = 1000/(rate*P) ms -- wake that far apart (every
 * wake then actually redraws) rather than a flat 30fps poll that mostly no-ops for slow scrolls.
 * Floored at NET_HILIGHT_FRAME_MS so fast marching is capped at ~30fps, and the caller clamps the
 * result into [TICK_MIN, TICK_MAX]. Lets the tick sleep to the next change instead of polling. */
static double net_hilight_next_edge_ms(NetHilightStyle *st, double now)
{
  double edge = net_hilight_blink_edge_ms(st, now);
  if(net_hilight_style_marches(st)) {
    double P = net_hilight_dash_period(st);          /* cached O(1) */
    double px_ms = (P > 0.0) ? 1000.0 / ((double)st->rate_persec * P) : NET_HILIGHT_TICK_MAX;
    double march = px_ms > NET_HILIGHT_FRAME_MS ? px_ms : NET_HILIGHT_FRAME_MS;
    if(march < edge) edge = march;
  }
  return edge;
}

/* Compute a style's dash repeat period, in dash-length units. = sum(dash_arr), DOUBLED when
 * dash_len is odd because XSetDashes flips the on/off roles each pass, so an odd-length pattern
 * only truly repeats after two passes. Returns 0 for an empty / all-zero pattern. Walked ONCE per
 * style at build time (net_hilight_compute_periods); callers read the cached value via
 * net_hilight_dash_period -- the ~30fps marching tick must not re-walk this per wire per frame. */
static double net_hilight_compute_dash_period(NetHilightStyle *st)
{
  int i, sum = 0;
  if(!st || st->dash_len <= 0) return 0.0;
  for(i = 0; i < st->dash_len; ++i) sum += (unsigned char)st->dash_arr[i];
  if(sum <= 0) return 0.0;
  return (st->dash_len & 1) ? 2.0 * sum : (double)sum;
}

/* Dash repeat period of a highlight style (cached st->period, set by net_hilight_compute_periods
 * when the table is built). O(1) so the marching-offset math here and the Pass-1.5 tilted-stripe
 * renderer (draw_hilight_wire_striped) share one definition without re-summing dash_arr per wire.
 * 0 for an empty / all-zero pattern (caller treats that as "no dash, nothing to scroll"). */
double net_hilight_dash_period(NetHilightStyle *st)
{
  return st ? st->period : 0.0;
}

/* Pass 2b marching-ants scroll offset, in dash-length units, in [0, P) where P =
 * net_hilight_dash_period(st). The dash pattern is shifted by this amount each frame so it
 * appears to crawl along the wire (fed to XSetDashes' dash_offset / cairo_set_dash offset by the
 * Phase-C render). Model: the pattern advances rate_persec full periods per second, so the phase
 * (turns elapsed) is rate_persec * now_sec; off = P * frac(phase), mirrored to P*(1-frac) for
 * march_rev (anim==2) with 0 mapping to 0. We reduce to the fractional turn BEFORE scaling by P:
 * 'now' is wall-clock epoch ms (~1.7e12), and the old fmod(rate*P*now, P) lost dash-unit precision
 * at that magnitude (the same 64-bit trap net_hilight_style_on_now dodges by reducing first).
 * Returns 0 for a non-marching style, an empty dash, or rate_persec<=0 (rate 0 = static; negative
 * rates are clamped away at parse, so a march_fwd style can never scroll backward). */
double net_hilight_march_offset(NetHilightStyle *st, double now)
{
  double P, turns, frac;
  if(!net_hilight_style_marches(st)) return 0.0;
  P = net_hilight_dash_period(st);                  /* cached O(1) */
  if(P <= 0.0) return 0.0;
  turns = (double)st->rate_persec * (now / 1000.0); /* periods elapsed; >= 0 (rate, now >= 0) */
  frac = turns - floor(turns);                      /* fractional turn in [0, 1) */
  if(st->anim == 2 && frac > 0.0) frac = 1.0 - frac; /* march_rev: mirror; 0 stays 0 (no -0.0) */
  return P * frac;                                  /* in [0, P): frac < 1, and >= 0, never -0.0 */
}

/* Single source of truth for "which highlighted objects animate": walks the highlighted
 * wires + instances and, for each whose style animates, optionally folds its on/off phase
 * into *sig, grows the union bbox (*bx1.. in schematic units), tracks the widest style
 * (*maxw), and the soonest next blink edge (*next_ms, the min across all animating styles).
 * Any out-param may be NULL; when ALL are NULL this is a pure predicate and it early-exits on
 * the first animating object. Returns nonzero iff at least one animating object exists. Shared
 * by net_hilight_has_animation() and draw_hilight_region() so the two never drift (esp. once
 * Pass 2b extends net_hilight_style_animates). */
static int scan_animating_hilights(double now, unsigned int *sig, int *maxw, double *next_ms,
                                   double *bx1, double *by1, double *bx2, double *by2,
                                   int *only_waves)
{
  int i, found = 0, waves = 0, others = 0;
  int predicate = (!sig && !maxw && !next_ms && !bx1); /* only wants "does any animate?" */
  Hilight_hashentry *entry;
  if(only_waves) *only_waves = 0;
  /* issue 2412: asked from a binding or a timer while prepare_netlist_structs() is at work
   * on this sheet: the nets below are not there to be read. Nothing animates for now; the
   * next change of a highlight, or the window coming into view, asks again. */
  if(xctx->netlist_prep_running) return 0;
  prepare_netlist_structs(0);
  for(i = 0; i < xctx->wires; ++i) {
    NetHilightStyle *st;
    double a, b;
    if(!(entry = bus_hilight_hash_lookup(xctx->wire[i].node, 0, XLOOKUP)) || entry->value < 0) continue;
    st = get_hilight_style(entry->value);
    if(!net_hilight_style_animates(st)) continue;
    if(predicate) return 1;
    if(sig) {
      /* fold the blink on/off phase AND (wire-only) the whole-pixel marching offset, so the tick
       * redraws exactly when something visibly changes: a blink edge, or the dashes scrolling >=1px.
       * (int) matches the flat path's whole-pixel XSetDashes phase, so sub-pixel scroll costs no
       * redraw. Marching is wire-only (symbols are colored, never marched), so the instance loop
       * below folds the blink phase only. The dash period both helpers need is the cached st->period
       * (net_hilight_dash_period), so re-calling them per wire no longer re-walks dash_arr. */
      unsigned int term = (unsigned int)(st->index * 2 + net_hilight_style_on_now(st, now));
      term = term * 31u + (unsigned int)(int)net_hilight_march_offset(st, now);
      *sig = *sig * 1000003u + term;
    }
    if(maxw && st->width > *maxw) *maxw = st->width;
    if(next_ms) { double d = net_hilight_next_edge_ms(st, now); if(d < *next_ms) *next_ms = d; }
    if(bx1) {
      a = xctx->wire[i].x1; b = xctx->wire[i].x2; if(a > b) { double t = a; a = b; b = t; }
      if(!found || a < *bx1) *bx1 = a;
      if(!found || b > *bx2) *bx2 = b;
      a = xctx->wire[i].y1; b = xctx->wire[i].y2; if(a > b) { double t = a; a = b; b = t; }
      if(!found || a < *by1) *by1 = a;
      if(!found || b > *by2) *by2 = b;
    }
    found = 1;
    others = 1;
  }
  for(i = 0; i < xctx->instances; ++i) {
    NetHilightStyle *st;
    int val = xctx->inst[i].color;
    if(val == -10000 || val < 0) continue;
    st = get_hilight_style(val);
    /* marching is wire-only (symbols are colored, never marched), so an instance animates ONLY if
     * its style blinks. Gating on blink (not net_hilight_style_animates, which also admits marching)
     * keeps a marching-but-non-blinking net whose only highlighted objects are instances from arming
     * the ~30fps tick to redraw nothing. Hence the blink-only signature term + blink edge below. */
    if(!(st && st->blink_ms > 0)) continue;
    if(predicate) return 1;
    if(sig)  *sig = *sig * 1000003u + (unsigned int)(st->index * 2 + net_hilight_style_on_now(st, now));
    if(maxw && st->width > *maxw) *maxw = st->width;
    if(next_ms) { double d = net_hilight_blink_edge_ms(st, now); if(d < *next_ms) *next_ms = d; }
    if(bx1) {
      if(!found || xctx->inst[i].x1 < *bx1) *bx1 = xctx->inst[i].x1;
      if(!found || xctx->inst[i].y1 < *by1) *by1 = xctx->inst[i].y1;
      if(!found || xctx->inst[i].x2 > *bx2) *bx2 = xctx->inst[i].x2;
      if(!found || xctx->inst[i].y2 > *by2) *by2 = xctx->inst[i].y2;
    }
    found = 1;
    others = 1;
  }
  /* Buried-net cue (doc/claude/specs/buried_net_hilight.md): the ancestor-instance rectangle is
   * drawn as styled wire edges (draw_hilight_net), so unlike a colored symbol it can BOTH blink
   * AND march. The wire/instance scans above never see it — the animated net is buried in a child,
   * not a wire at this level — so without this a window whose ONLY animated element is a buried cue
   * would report "no animation", never arm the tick, and the rectangle would stay static. */
  for(i = 0; i < xctx->instances; ++i) {
    NetHilightStyle *st;
    int val = xctx->inst[i].buried_hilight;
    double m;
    if(val < 0) continue;
    st = get_hilight_style(val);
    if(!net_hilight_style_animates(st)) continue;   /* blink OR march (cue is wire-drawn) */
    if(predicate) return 1;
    if(sig) {
      unsigned int term = (unsigned int)(st->index * 2 + net_hilight_style_on_now(st, now));
      term = term * 31u + (unsigned int)(int)net_hilight_march_offset(st, now);
      *sig = *sig * 1000003u + term;
    }
    if(maxw && st->width > *maxw) *maxw = st->width;
    if(next_ms) { double d = net_hilight_next_edge_ms(st, now); if(d < *next_ms) *next_ms = d; }
    if(bx1) { /* the outset cue rectangle, matching draw_hilight_net's BURIED_CUE_OUTSET_PX */
      m = (xctx->mooz > 0.0) ? BURIED_CUE_OUTSET_PX / xctx->mooz : 0.0;
      if(!found || xctx->inst[i].xx1 - m < *bx1) *bx1 = xctx->inst[i].xx1 - m;
      if(!found || xctx->inst[i].yy1 - m < *by1) *by1 = xctx->inst[i].yy1 - m;
      if(!found || xctx->inst[i].xx2 + m > *bx2) *bx2 = xctx->inst[i].xx2 + m;
      if(!found || xctx->inst[i].yy2 + m > *by2) *by2 = xctx->inst[i].yy2 + m;
    }
    found = 1;
    others = 1;
  }
  /* THE FOURTH LOOP: highlighted waveform TRACES
   * (doc/claude/specs/wave_trace_hilight.md §6). A trace overlay is stroked as
   * a polyline, so like the buried cue it can BOTH blink AND march -- hence
   * net_hilight_style_animates and the wire loop's two-term signature, not the
   * blink-only instance form.
   *
   * ⚠ The bbox contribution is the STRIP'S CONTAINER RECT, not its plot box.
   * The box is a strict subset of the rect, so the union is still a correct
   * clip -- and it is FREE, where the plot box would cost a setup_graph_data()
   * per animating trace per frame, plus landmine 37's hcursor bracket, on the
   * one path this design exists to keep cheap. It is used only when the frame
   * has to go through draw() anyway (a schematic window that embeds a graph AND
   * animates a wire); the trace-only frame never reads it. */
  for(i = 0; i < xctx->wave_hilight_n; ++i) {
    NetHilightStyle *st;
    int gi = xctx->wave_hilight_gi[i];
    st = get_hilight_style(xctx->wave_hilight_style[i]);
    if(!net_hilight_style_animates(st)) continue;
    if(predicate) return 1;
    if(sig) {
      unsigned int term = (unsigned int)(st->index * 2 + net_hilight_style_on_now(st, now));
      term = term * 31u + (unsigned int)(int)net_hilight_march_offset(st, now);
      *sig = *sig * 1000003u + term;
    }
    if(maxw && st->width > *maxw) *maxw = st->width;
    if(next_ms) { double d = net_hilight_next_edge_ms(st, now); if(d < *next_ms) *next_ms = d; }
    if(bx1 && gi >= 0 && gi < xctx->rects[GRIDLAYER]) {
      xRect *r = &xctx->rect[GRIDLAYER][gi];
      double a = r->x1, b = r->x2;
      if(a > b) { double tt = a; a = b; b = tt; }
      if(!found || a < *bx1) *bx1 = a;
      if(!found || b > *bx2) *bx2 = b;
      a = r->y1; b = r->y2; if(a > b) { double tt = a; a = b; b = tt; }
      if(!found || a < *by1) *by1 = a;
      if(!found || b > *by2) *by2 = b;
    }
    found = 1;
    waves = 1;
  }
  /* "only traces animate here" is what lets draw_hilight_region take the cheap
   * frame. It is deliberately NOT computed in predicate mode: that mode returns
   * on the first animating object of any kind, and its one caller
   * (net_hilight_has_animation) does not ask. */
  if(only_waves) *only_waves = (waves && !others);
  return found;
}

/* Phase A (multi-window net-highlight animation): the context-borrow primitive.
 *
 * Repoint the global `xctx` at window `win_path`'s context so a context-specific read or a
 * regional redraw evaluates THAT window, then restore it exactly. Unlike switch_window()
 * (xinit.c) this has NO GUI side effects -- no raise/focus/title, no Tcl save_ctx/restore_ctx,
 * no layer-button reconfigure: it is the minimal pointer swap and nothing else, so it is safe
 * to use synchronously inside an animation tick callback. The draw-path globals that live
 * OUTSIDE Xschem_ctx are audited in plan_net_hilight_multiwindow_anim.md (Phase A3) before any
 * borrow is used to draw (Phase C); a read-only borrow (Phase A/B) touches none of them.
 *
 * Returns the Xschem_ctx* that was current (pass it to net_hilight_restore_ctx), or NULL when
 * NO borrow happened -- either `win_path` is unknown/empty, or it is already the current
 * window. A NULL return means "do not switch and do not restore": callers treat it as a no-op,
 * so a stale/unknown win path safely degrades to operating on the front context.
 *
 * Re-entrant safety (Phase E2): borrow/restore are a balanced stack -- each call saves the
 * current xctx and the matching restore puts it back -- and every caller restores synchronously
 * within one command/tick with NO vwait/update between borrow and restore. So even if borrows
 * nested they would unwind correctly (stack), and in practice the single-threaded Tcl event loop
 * runs each tick callback to completion before the next, so two windows' ticks never interleave
 * mid-borrow. The net effect: any sequence of borrowed reads/draws leaves the global xctx exactly
 * as it found it. (Phase E2 exercised this with an interleaving probe; the per-command
 * current_win_path-stability checks in the multi-window tests are the standing guard.) */
Xschem_ctx *net_hilight_borrow_ctx(const char *win_path)
{
  int i, n = -1;
  Xschem_ctx *target, **save_xctx = get_save_xctx();
  if(!win_path || !win_path[0]) return NULL;
  /* fast path: asking for the window we are already on -> no swap, no restore */
  if(xctx && xctx->current_win_path && !strcmp(win_path, xctx->current_win_path)) return NULL;
  /* Match ONLY an exact window path (.drw, .x1.drw, ...). Deliberately NOT
   * get_tab_or_window_number(): its cell-name fallback would resolve a borrow ambiguously
   * when two windows show the same cell, silently targeting whichever slot is found first.
   * Every borrow key is a window path (the per-window tick keys by path), so the cell-name
   * match is unwanted here. */
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    if(!strcmp(win_path, get_window_path(i))) { n = i; break; }
  }
  if(n < 0) return NULL;
  /* single-schematic caveat: with only one schematic open the front context is the live
   * `xctx`, not save_xctx[0] (see get_tab_or_window_number()/create_new_window(), xinit.c). */
  if(get_window_count() == 0 && n == 0) target = xctx;
  else target = save_xctx[n];
  if(!target || target == xctx) return NULL; /* unallocated, or already current */
  {
    Xschem_ctx *prev = xctx;
    xctx = target;
    return prev;
  }
}

/* Restore the global `xctx` saved by net_hilight_borrow_ctx(). A NULL arg (meaning no borrow
 * happened) is a no-op, so a borrow/restore pair is always balanced regardless of outcome. */
void net_hilight_restore_ctx(Xschem_ctx *saved)
{
  if(saved) xctx = saved;
}

/* 1 iff win_path names a currently-open window (the current window, or an exact .drw window
 * path). net_hilight_borrow_ctx() returns NULL for BOTH "already the current window" and
 * "unknown/stale window"; a <win>-addressed command must tell those apart (operate on the
 * current context vs. refuse/stop) -- this is that test. Matches the borrow's own exact-path
 * rule (NOT get_tab_or_window_number's cell-name fallback). */
int net_hilight_win_known(const char *win_path)
{
  int i;
  if(!win_path || !win_path[0]) return 0;
  if(xctx && xctx->current_win_path && !strcmp(win_path, xctx->current_win_path)) return 1;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i)
    if(!strcmp(win_path, get_window_path(i))) return 1;
  return 0;
}

/* 1 iff the CURRENT window has an operation in progress (gesture OR a held semaphore) so its
 * OWN net-highlight animation frame must not draw now. Per-context "is THIS window busy?" check
 * (draw_hilight_region, net_hilight_has_animation). Includes the semaphore because a window must
 * not redraw its own animation while one of its own operations runs. */
int net_hilight_ctx_busy(void)
{
  return xctx->semaphore || (xctx->ui_state & HILIGHT_ANIM_BUSY);
}

/* 1 iff the CURRENT window has a drawing GESTURE in progress (rubber-band wire/rect/move/select/
 * pan/...). This is the CROSS-window guard (multi-window anim E1): never borrow + draw another
 * window's frame while the focused window is mid-gesture -- the borrow would swap xctx out from
 * under the in-flight rubber-band draw / shared draw buffers. Deliberately does NOT include the
 * semaphore (unlike net_hilight_ctx_busy): the semaphore is also held by PASSIVE operations such
 * as a modal dialog (`xctx->semaphore++` around a tk_messageBox, xinit.c) -- those must not
 * freeze OTHER windows' animation, only a real gesture must. */
int net_hilight_ctx_gesturing(void)
{
  return (xctx->ui_state & HILIGHT_ANIM_BUSY) != 0;
}

/* True iff the current window should be running the animation tick: animation globally
 * enabled, on-screen, not mid-gesture, and >=1 highlighted net/instance uses an animating
 * style. Drives `xschem get net_hilight_animated` and the Tcl start/stop logic.
 *
 * Gating uses net_hilight_ctx_gesturing() (a real rubber-band gesture), NOT the semaphore-inclusive
 * net_hilight_ctx_busy(): this is a "should the tick RUN?" question, not "is it safe to DRAW a frame
 * right now?". net_hilight_anim_update() — the C re-arm called after every highlight/style change —
 * almost always runs from INSIDE a GUI callback(), which holds xctx->semaphore for the whole event
 * (callback.c). If this predicate counted that held semaphore as busy it would answer 0, so the Tcl
 * net_hilight_anim_update would CANCEL the tick instead of arming it, and interactively highlighting a
 * blinking/marching net (key 'k', or the verb-noun '9' click) would freeze the animation until a later
 * semaphore-free re-arm on a schematic-level switch. The frame-draw safety (don't paint mid-callback)
 * stays in draw_hilight_region, which keeps the semaphore-inclusive net_hilight_ctx_busy() and merely
 * skips that frame (returns 2 = keep ticking) rather than stopping. */
int net_hilight_has_animation(void)
{
  /* ⚠ `!xctx->hilight_nets` alone would make the whole trace-highlight feature
   * silently dead in the ONLY window that has it: an ASE waveform viewer has no
   * highlighted NETS, ever. The `wave_hilight_n` term is what lets a viewer arm
   * its tick (doc/claude/specs/wave_trace_hilight.md §6); draw_hilight_region()
   * carries the twin of this line and both are load-bearing. */
  if(!has_x || (!xctx->hilight_nets && !xctx->wave_hilight_n)) return 0;
  if(!tclgetboolvar("net_hilight_animate")) return 0;
  if(net_hilight_ctx_gesturing()) return 0;
  return scan_animating_hilights(0.0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL) > 0;
}

/* One animation frame (the tick's only C call). Regional-redraws just the union bbox of the
 * *animating* highlighted objects (steady highlights keep their pixels). Change-detection:
 * fold each in-use blinking style's current on/off phase into a signature; if it matches the
 * last frame (no blink edge), skip the redraw (a 1 Hz blink -> 2 redraws/s, not 20).
 * Tri-state return so the tick needs no separate predicate call:
 *   0 = nothing animates here -> the tick should stop (don't reschedule)
 *   1 = redrew (a blink edge)
 *   2 = animating but no redraw this frame (busy, or no edge) -> keep ticking
 * *next_ms (may be NULL) returns the suggested delay until the next tick: the soonest blink
 * edge (clamped to [MIN,MAX]) so the tick sleeps to the next visible change instead of polling
 * at a fixed rate; a short retry while paused. Reused by Pass 2b (which redraws every frame). */
int draw_hilight_region(double *next_ms)
{
  int maxw = 1;
  int only_waves = 0;
  double now, x1u = 0.0, y1u = 0.0, x2u = 0.0, y2u = 0.0, marg;
  double next = NET_HILIGHT_TICK_MAX; /* min next-edge across animating styles (scan lowers it) */
  unsigned int sig = 2166136261u; /* FNV offset basis: a nonzero seed so a real signature
                                   * never collides with the 0 "no frame drawn yet" sentinel
                                   * (e.g. a single OFF-phase style-0 net would hash to 0) */
  if(next_ms) *next_ms = NET_HILIGHT_TICK_BUSY;
  /* ⚠ the twin of net_hilight_has_animation()'s gate, and it fails the same
   * way: a viewer has no highlighted NETS, so without the wave term this
   * returns 0, the Tcl tick reads 0 as "stop, do not reschedule", and a
   * marching trace overlay never advances a frame. */
  if(!has_x || (!xctx->hilight_nets && !xctx->wave_hilight_n)) return 0;
  /* a borrowed background window (multi-window anim) may not have been exposed/sized yet, so its
   * save_pixmap is still 0; draw() would then XFillRectangle into Drawable 0 (BadDrawable). Stop
   * the tick until the window is drawn at least once. (The front window always has one.) */
  if(!xctx->save_pixmap) return 0;
  /* self-guard the kill-switch: the Tcl tick already checks net_hilight_animate, but a direct
   * `xschem redraw_hilight_region` call must not bypass it (and must stop the tick -> 0). */
  if(!tclgetboolvar("net_hilight_animate")) return 0;
  now = net_hilight_now_ms();
  if(!scan_animating_hilights(now, &sig, &maxw, &next, &x1u, &y1u, &x2u, &y2u,
                              &only_waves)) return 0; /* stop */
  /* pause (but keep ticking, retrying soon) while a draw is in progress or a gesture owns the
   * screen -- keep *next_ms at the short busy retry so we resume promptly after the gesture. */
  if(net_hilight_ctx_busy()) return 2;
  /* sleep until the next blink edge (clamped); after a full draw invalidates the signature the
   * MAX ceiling bounds how long a reconcile can lag. */
  if(next < NET_HILIGHT_TICK_MIN) next = NET_HILIGHT_TICK_MIN;
  if(next > NET_HILIGHT_TICK_MAX) next = NET_HILIGHT_TICK_MAX;
  if(next_ms) *next_ms = next;
  if(sig == xctx->net_hilight_anim_sig) return 2; /* no blink edge since the last frame */
  xctx->net_hilight_anim_sig = sig;
  /* ⚠ THE FRAME SPLIT, and it is the reason this feature is not a 50-line patch
   * (doc/claude/specs/wave_trace_hilight.md §6). Everything below this block
   * renders a frame as bbox(SET) + draw() -- a CLIPPED FULL REDRAW. A wire's
   * bbox is small, so that is cheap for the shipped feature. A TRACE's bbox is
   * the whole strip, so reusing it would re-walk every sample of every trace on
   * that strip, every tick -- precisely the cost the envelope design exists to
   * avoid. So when the animating set contains ONLY trace highlights, paint the
   * window-only overlay directly and never call draw().
   *
   * in_hilight_anim_frame is set around it for the same reason draw() sets it:
   * it is what tells draw_wave_hilight() to advance the blink/march phase (an
   * ordinary redraw renders the overlay steady, i.e. deterministic).
   *
   * The MIXED case -- possible only in a schematic window that embeds a graph
   * and also animates a wire, an instance or a buried cue -- falls through to
   * the draw() frame below, and needs no extra re-stroke here: draw()'s own
   * tail calls draw_wave_hilight(0) as its very last act, which is what "the
   * overlay is always painted last" means. */
  if(only_waves) {
    xctx->in_hilight_anim_frame = 1;
    draw_wave_hilight(1);   /* erase each entry's previous bbox, then re-stroke */
    xctx->in_hilight_anim_frame = 0;
    return 1;
  }
  /* Grow the clip (schematic units) by the widest in-use highlight half-width + endpoint dot
   * radius so thick highlights and dots are fully covered. mooz = screen px / schematic unit. */
  marg = xctx->cadhalfdotsize + (INT_BUS_WIDTH(xctx->lw) * (double)maxw) / (2.0 * xctx->mooz);
  /* gate the blink only for this frame's draw(): ordinary/interactive redraws and hardcopy
   * export keep highlights steady (deterministic), so only the tick blinks them. */
  xctx->in_hilight_anim_frame = 1;
  bbox(START, 0.0, 0.0, 0.0, 0.0);
  bbox(ADD, x1u - marg, y1u - marg, x2u + marg, y2u + marg);
  bbox(SET, 0.0, 0.0, 0.0, 0.0);
  draw();
  bbox(END, 0.0, 0.0, 0.0, 0.0);
  xctx->in_hilight_anim_frame = 0;
  return 1;
}

/* (Re)evaluate whether EACH open window's animation tick should run, after any change to the
 * highlight set or styles. Delegates start/stop to the Tcl per-window `after` loop (it owns the
 * after-ids). The tick is self-terminating, so the STOP side is mostly self-healing; this exists
 * chiefly to START the loop when a blinking highlight first appears.
 *
 * Phase D (multi-window anim): arm/cancel EVERY open window, not just the front. The per-window
 * Tcl `net_hilight_anim_update {win}` forwards <win> to `get net_hilight_animated`, which borrows
 * that window's context, so each window arms on its OWN animation state and visibility. Iteration
 * mirrors `xschem windows` (save_xctx[]; the sole schematic still lives in the live xctx). The
 * borrow inside the Tcl call restores xctx before returning, so the loop's xctx stays stable. */
void net_hilight_anim_update(void)
{
  int i;
  Xschem_ctx *ctx;
  if(!has_x) return;
  /* Cheap global short-circuits before the O(open_windows) borrow+scan fan-out (issue 0032). In
   * BOTH cases no window can be animating, so there is no tick to (re)start, and any tick already
   * running self-terminates (net_hilight_anim_tick / draw_hilight_region recheck the same two
   * conditions and stop). This turns the common case -- animation disabled, or the default table
   * with no blink/march styles -- from up to MAX_NEW_WINDOWS C<->Tcl round-trips (each a context
   * borrow + net scan) into one boolean read.
   *   (a) no compiled style animates at all: safe regardless of caller -- if nothing can animate
   *       there is nothing to cancel either (a window with a running tick must have had an
   *       animating style, so this flag would be set);
   *   (b) the global kill-switch is off: the per-window Tcl proc already early-returns on it before
   *       the borrow, so skipping here only drops the cheap `after cancel`; the running ticks still
   *       stop on their next fire (they recheck net_hilight_animate), and net_hilight_animate_changed
   *       has already issued a full redraw to restore steady highlights. */
  if(!net_hilight_has_anim_style) return;
  if(!tclgetboolvar("net_hilight_animate")) return;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp;
    ctx = get_window_ctx(i, &wp);
    if(!ctx) continue;
    /* Skip a BACKGROUND TAB: a tab (empty top_path) shares the single .drw canvas and is shown
     * only when it is the front context. Animating a non-front tab would scribble its highlights
     * onto .drw while a DIFFERENT (front) tab is displayed -- and slot 0's path is the literal
     * ".drw", which is always `winfo viewable`, so the Tcl-side gate can't catch it. The front
     * context (ctx==xctx) and every detached window (own top_path/canvas) DO animate (LOCKED:
     * tabs stay front-only). */
    /* a NULL/empty win path would truncate tclvareval's va_arg list and run the unbalanced
     * fragment "net_hilight_anim_update {"; skip such a slot. */
    if(!wp || !wp[0]) continue;
    /* Skip only a HIDDEN background tab: empty top_path AND not the tab currently shown on .drw.
     * The main window / front tab (get_drw_front_win()) stays visible on .drw even when a DETACHED
     * window has focus, so it must be (re)armed too -- issue 0073 animated-highlight. */
    if(ctx != xctx && (!ctx->top_path || !ctx->top_path[0]) && strcmp(wp, get_drw_front_win())) continue;
    tclvareval("net_hilight_anim_update {", wp, "}", NULL);
  }
}

/* After a GLOBAL style-table edit, repaint every OTHER detached window so its highlights show the
 * new style immediately (issue-0031 review [0]): update_net_hilight_style only draw()s the current
 * window, and net_hilight_invalidate_other_styles() refreshes other windows' DATA (their compiled
 * table) but not their PIXELS -- so a STATIC (non-animating) detached window would keep showing the
 * old color/width/dash until it independently repainted (pan/zoom/expose). (Animating windows
 * already repaint via their own tick, armed by net_hilight_anim_update.)
 *
 * Borrows each qualifying window and draw()s it, with the SAME proven cross-window-draw guards as
 * redraw_hilight_region (Phase C/E): never while the focused window is mid-GESTURE (a borrow would
 * swap xctx out from under an in-flight rubber-band draw and the shared draw batch buffers); skip a
 * background TAB (empty top_path -- it shares the front .drw canvas and repaints on switch); skip a
 * window with no backing pixmap yet (unexposed -- draw() would XFillRectangle into Drawable 0). The
 * borrow wraps a COMPLETE, synchronous draw() with no vwait/update, the condition the A3 audit
 * requires for the draw.c file-scope batch buffers to stay safe under a context swap. The current
 * window is excluded -- the caller's own draw() repaints it. A no-op when no detached window exists. */
void net_hilight_redraw_other_windows(void)
{
  int i;
  if(!has_x) return;
  if(net_hilight_ctx_gesturing()) return; /* focused window mid-gesture: don't touch any canvas */
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp;
    Xschem_ctx *saved, *ctx = get_window_ctx(i, &wp);
    if(!ctx || ctx == xctx) continue;                 /* empty slot, or the current window */
    if(!wp || !wp[0]) continue;
    /* skip only a HIDDEN background tab (empty top_path AND not the tab shown on .drw); the main
     * window / front tab stays visible and must be repainted -- issue 0073 animated-highlight */
    if((!ctx->top_path || !ctx->top_path[0]) && strcmp(wp, get_drw_front_win())) continue;
    saved = net_hilight_borrow_ctx(wp);
    if(!saved) continue;                              /* couldn't borrow (already current / unknown) */
    if(xctx->save_pixmap) draw();                     /* skip an unexposed window (no backing pixmap) */
    net_hilight_restore_ctx(saved);
  }
}

/* ---------------------------------------------------------------------------
 * issue 0073: keep a linked descend-NEW-WINDOW child in sync with a highlight
 * applied LATER in an ancestor window.
 *
 * Highlights live per window context (xctx->hilight_table). A descend-new-window
 * child receives a ONE-TIME copy at descend time (xschem copy_hilights) plus the
 * descend's hilight_child_pins()/propagate_hilights(); a highlight applied to the
 * parent AFTERWARDS never reaches the child. These helpers re-run that same
 * translation on every highlight change: for each open window that sits exactly one
 * hierarchy level below the changed (source) window through a subcircuit instance,
 * rebuild the child's table from the source's table plus the source instance's
 * highlighted pin nets — computable entirely from the SOURCE context (inst.node[] +
 * the symbol pin names), exactly as hilight_child_pins() does, so the child schematic
 * need not be reloaded — then propagate + redraw the child. Recurses down consecutive
 * -level chains, so a whole descend-window chain updates from a single change.
 * The parent<-child (ascend) direction is not yet handled (see issue 0073 §5). */

/* Copy the hilight_table of `src` into the CURRENT context (the current table must have been
 * cleared by the caller). If `tp` is NULL, copy every entry verbatim (all paths). If `tp` is a
 * path, copy only entries whose path is an ANCESTOR-OR-SELF of `tp` -- entries at `tp`'s level or
 * shallower -- and DROP every deeper (sub-`tp`) entry. Dropping sub-target entries is what the
 * orphan mop-up needs (§9c): reproducing a deep entry in a shallower window would manufacture a
 * buried-net cue on the containing instance that we cannot validate without the intermediate
 * netlist -- and it is wrong exactly when the deep net actually SURFACES to a real net higher up
 * (a deep OUT that connects to CTRL1 at the top: the top should light CTRL1, not slap a "buried"
 * rectangle on the instance). Paths are '.'-terminated, so a component-aligned prefix test is
 * ancestor-or-self. */
static void net_hilight_copy_table_from(Xschem_ctx *src, const char *tp)
{
  int i;
  size_t tplen = tp ? strlen(tp) : 0;
  Hilight_hashentry *e;
  for(i = 0; i < HASHSIZE; ++i) {
    for(e = src->hilight_table[i]; e; e = e->next) {
      Hilight_hashentry *n;
      if(tp) { /* ancestor-or-self filter: keep only entries at tp's level or shallower */
        size_t plen = e->path ? strlen(e->path) : 0;
        if(!e->path || plen > tplen || strncmp(tp, e->path, plen)) continue;
      }
      n = (Hilight_hashentry *)my_calloc(_ALLOC_ID_, 1, sizeof(Hilight_hashentry));
      my_strdup2(_ALLOC_ID_, &n->token, e->token);
      my_strdup2(_ALLOC_ID_, &n->path, e->path);
      n->hash = e->hash;
      n->oldvalue = e->oldvalue;
      n->value = e->value;
      n->time = e->time;
      n->seq = e->seq;
      n->own = e->own; /* issue 1918 */
      n->next = xctx->hilight_table[i];
      xctx->hilight_table[i] = n;
    }
  }
  /* hilight_nets is recomputed by the propagate_hilights() the caller runs next. */
}

/* True iff the CURRENT (borrowed) context should actually repaint now: it must own a pixmap
 * AND be visible -- either a DETACHED window (its own canvas) or the FRONT TAB of the shared
 * .drw canvas. The main window / front tab has an EMPTY top_path but IS visible, so an
 * empty-top_path context repaints ONLY when it is the front-of-.drw. Without the front-of-.drw
 * arm, syncing a highlight UP into the main window (the usual parent) would update its table
 * but skip the draw(), leaving the buried-net cue invisible until an unrelated expose (mouse
 * move) repainted it (issue 0073 child->parent bug; same root as the §8b anim-freeze fix). */
static int net_hilight_ctx_visible(const char *wp)
{
  if(!xctx->save_pixmap) return 0;
  if(xctx->top_path && xctx->top_path[0]) return 1;  /* detached window: its own canvas */
  return !strcmp(wp, get_drw_front_win());           /* tab: only when it is the front tab */
}

/* Windows reconciled by the full ±1-level translation this pass, keyed by save_xctx[] slot, so
 * the orphan mop-up (net_hilight_sync_orphans) does NOT re-touch them with the coarser verbatim
 * copy. Reset at the top of every net_hilight_sync_descend_windows(); safe as file-scope static
 * because the whole sync runs to completion synchronously in the single-threaded Tcl loop. */
static char nh_sync_visited[MAX_NEW_WINDOWS];

/* 1 iff windows `a` and `b` sit on the SAME hierarchy branch at DIFFERENT depths -- one's
 * current sch_path is a (component-aligned) prefix of the other's, AND they show the same
 * schematic at their shared (shallower) level. This is the ancestor/descendant test the orphan
 * mop-up uses to decide "these two windows are linked views of one hierarchy". */
static int net_hilight_prefix_related(Xschem_ctx *a, Xschem_ctx *b)
{
  const char *ap, *bp, *shortp, *longp;
  int al, bl, shl, minc;
  if(a->currsch < 0 || b->currsch < 0) return 0;
  if(a->currsch == b->currsch) return 0;              /* same depth -> not ancestor/descendant */
  ap = a->sch_path[a->currsch]; bp = b->sch_path[b->currsch];
  if(!ap || !bp) return 0;
  al = (int)strlen(ap); bl = (int)strlen(bp);
  if(al < bl) { shortp = ap; shl = al; longp = bp; } else { shortp = bp; shl = bl; longp = ap; }
  if(strncmp(longp, shortp, (size_t)shl)) return 0;   /* shorter is a prefix (paths end in '.') */
  minc = a->currsch < b->currsch ? a->currsch : b->currsch; /* the shared (shallower) level */
  if(!a->sch[minc] || !b->sch[minc]) return 0;
  return !strcmp(a->sch[minc], b->sch[minc]);         /* same design on the shared branch */
}

/* issue 1724: the clear-all-highlights key takes the pin markers of the windows
 * LINKED to the current one as well -- the windows net_hilight_prefix_related()
 * answers 1 for, which are the ones net_hilight_sync_descend_windows() clears
 * the net colours of. One key press therefore removes both cues of a pick in
 * every window on this hierarchy branch, where clearing the current context
 * alone left the ellipses of the other window standing beside nets that had
 * just lost their colour. A window that is not on this branch keeps its
 * markers. Only the lists are touched here: the caller's sync repaints the
 * windows it reaches. Answers how many markers went. */
int pin_marker_clear_linked_windows(void)
{
  int i, n = 0;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    Xschem_ctx *ctx = get_window_ctx(i, NULL);
    if(!ctx || ctx == xctx) continue;
    if(!net_hilight_prefix_related(xctx, ctx)) continue;
    n += pin_marker_clear_in(ctx, NULL);
  }
  return n;
}

/* The clear-all-highlights key (`xschem unhilight_all`) without its line in the action log:
 * the net and instance colours of the current window, its pin markers whatever their tag, and
 * both of the windows linked to it by a descend. This context's markers go before the draw(),
 * which is what erases them. The linked windows lose theirs with it: the sync clears their
 * net colours and repaints them. In the middle of a gesture that sync leaves the linked
 * windows alone, so their markers are left with their net colours: a list emptied here would
 * leave an ellipse on a screen nothing repaints (issue 1724). With `fast` the current window
 * is not redrawn. */
void unhilight_all_linked(int fast)
{
  xctx->enable_drill = 0;
  clear_all_hilights();
  pin_marker_clear(NULL);
  if(!net_hilight_ctx_gesturing()) pin_marker_clear_linked_windows();
  /* undraw_hilight_net(1); */
  if(!fast) draw();
  net_hilight_anim_update(); /* Pass 2a: clearing all highlights stops the tick */
  net_hilight_sync_descend_windows(); /* issue 0073: clear-through into linked descend children */
}

/* ---------------------------------------------------------------------------
 * issue 1906: THE HIGHLIGHTS OF A DESIGN'S WINDOWS AS A VALUE, taken and put back.
 *
 * A pick mode of ASE-L shows its own colours on the sheet (the nets a session saves, the
 * traces a plot will draw) and must not mix them with what the user had highlighted before:
 * it takes the highlights that stand, clears the sheet, and puts them back when it ends
 * with nothing to show for itself. The value is a Tcl list the caller keeps, so nothing of
 * it lives in a context and a window that is closed takes nothing with it:
 *
 *   <window path> {file <the window's top sheet> path <the sheet shown> color <the style
 *                  cursor> drill <0|1>
 *                  nets {{<path> <token> <value> <oldvalue> <time> <seq>} ...}
 *                  markers {{<path> <instance> <pin> <layer> <tag>} ...}
 *                  own {{<path> <token>} ...}} ...
 *
 * one record for the current window, first, and one for each other window whose TOP SHEET
 * IS THE SAME FILE: the windows of one design, whichever of its sheets each shows. `nets`
 * is the highlight table as it stands, every sheet of the hierarchy and the instance
 * entries with it, in the table's own order; `markers` are the pin markers; `own` names the
 * rows of `nets` that are an instance the user highlighted by itself (issue 1918,
 * Hilight_hashentry.own). The mark travels in a key of its own and not as a word of the
 * row, because the value must read in a build without issue 1918 too, in both directions:
 * such a build skips a key it does not know (hilight_snapshot_parts()) and refuses a row of
 * `nets` that has not exactly six words (hilight_snapshot_record_ok()). Every window
 * of the design has a record, so a window of the design that has none when the value is
 * put back was opened, or filled with the design, since.
 * -------------------------------------------------------------------------- */
static void hilight_snapshot_ctx(Tcl_DString *ds, Xschem_ctx *ctx, const char *key)
{
  int i, k;
  char num[64];
  Tcl_DStringAppendElement(ds, key);
  Tcl_DStringStartSublist(ds);
  Tcl_DStringAppendElement(ds, "file");
  Tcl_DStringAppendElement(ds, ctx->sch[0] ? ctx->sch[0] : "");
  Tcl_DStringAppendElement(ds, "path");
  Tcl_DStringAppendElement(ds, (ctx->currsch >= 0 && ctx->sch_path[ctx->currsch]) ?
                               ctx->sch_path[ctx->currsch] : "");
  Tcl_DStringAppendElement(ds, "color");
  my_snprintf(num, S(num), "%d", ctx->hilight_color);
  Tcl_DStringAppendElement(ds, num);
  Tcl_DStringAppendElement(ds, "drill");
  Tcl_DStringAppendElement(ds, ctx->enable_drill ? "1" : "0");
  Tcl_DStringAppendElement(ds, "nets");
  Tcl_DStringStartSublist(ds);
  if(ctx->hilight_table) for(i = 0; i < HASHSIZE; ++i) {
    Hilight_hashentry *e;
    for(e = ctx->hilight_table[i]; e; e = e->next) {
      Tcl_DStringStartSublist(ds);
      Tcl_DStringAppendElement(ds, e->path ? e->path : "");
      Tcl_DStringAppendElement(ds, e->token ? e->token : "");
      my_snprintf(num, S(num), "%d", e->value);    Tcl_DStringAppendElement(ds, num);
      my_snprintf(num, S(num), "%d", e->oldvalue); Tcl_DStringAppendElement(ds, num);
      my_snprintf(num, S(num), "%d", e->time);     Tcl_DStringAppendElement(ds, num);
      my_snprintf(num, S(num), "%u", e->seq);      Tcl_DStringAppendElement(ds, num);
      Tcl_DStringEndSublist(ds);
    }
  }
  Tcl_DStringEndSublist(ds);
  Tcl_DStringAppendElement(ds, "markers");
  Tcl_DStringStartSublist(ds);
  for(k = 0; k < ctx->pin_markers; ++k) {
    const Pin_marker *m = &ctx->pin_marker[k];
    Tcl_DStringStartSublist(ds);
    Tcl_DStringAppendElement(ds, m->path ? m->path : "");
    Tcl_DStringAppendElement(ds, m->instname ? m->instname : "");
    my_snprintf(num, S(num), "%d", m->pin);   Tcl_DStringAppendElement(ds, num);
    my_snprintf(num, S(num), "%d", m->layer); Tcl_DStringAppendElement(ds, num);
    Tcl_DStringAppendElement(ds, m->tag ? m->tag : "");
    Tcl_DStringEndSublist(ds);
  }
  Tcl_DStringEndSublist(ds);
  /* issue 1918: whose a row is, last, so that the words before it are what they were */
  Tcl_DStringAppendElement(ds, "own");
  Tcl_DStringStartSublist(ds);
  if(ctx->hilight_table) for(i = 0; i < HASHSIZE; ++i) {
    Hilight_hashentry *e;
    for(e = ctx->hilight_table[i]; e; e = e->next) {
      if(!e->own) continue;
      Tcl_DStringStartSublist(ds);
      Tcl_DStringAppendElement(ds, e->path ? e->path : "");
      Tcl_DStringAppendElement(ds, e->token ? e->token : "");
      Tcl_DStringEndSublist(ds);
    }
  }
  Tcl_DStringEndSublist(ds);
  Tcl_DStringEndSublist(ds);
}

/* The word a window's record is kept under: the context's own window path, and the slot's
 * where a context has none. */
static const char *hilight_snapshot_key(const Xschem_ctx *ctx, const char *slot_wp)
{
  if(ctx->current_win_path && ctx->current_win_path[0]) return ctx->current_win_path;
  return slot_wp ? slot_wp : "";
}

/* 1 when two windows show sheets of one design: their top sheets are the same file. */
static int hilight_same_design(const Xschem_ctx *a, const Xschem_ctx *b)
{
  if(!a || !b || !a->sch[0] || !b->sch[0]) return 0;
  return !strcmp(a->sch[0], b->sch[0]);
}

/* Take the value: the current window, then the other windows of its design. The caller
 * frees the string. Read-only. */
void hilight_snapshot(Tcl_DString *ds)
{
  int i;
  hilight_snapshot_ctx(ds, xctx, hilight_snapshot_key(xctx, ".drw"));
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp;
    Xschem_ctx *ctx = get_window_ctx(i, &wp);
    if(!ctx || ctx == xctx || !wp || !wp[0]) continue;
    if(!hilight_same_design(xctx, ctx)) continue;
    hilight_snapshot_ctx(ds, ctx, hilight_snapshot_key(ctx, wp));
  }
}

/* ...and clear what was taken: the current window and the windows linked to it as the
 * clear-all key clears them (unhilight_all_linked()), then whatever another window of the
 * design still holds -- a window on the same level, which that key does not reach, and
 * every one of them where there is no display or a gesture is under way and the key's sync
 * stood back. Such a window is repainted when it is on screen and no gesture is under way
 * in the current one; otherwise it shows at its next redraw. */
void hilight_clear_design(void)
{
  int i, gest;
  Xschem_ctx *front = xctx;
  unhilight_all_linked(0);
  gest = net_hilight_ctx_gesturing();
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp;
    Xschem_ctx *saved, *ctx = get_window_ctx(i, &wp);
    if(!ctx || ctx == front || !wp || !wp[0]) continue;
    if(!hilight_same_design(front, ctx)) continue;
    if(!ctx->hilight_nets && ctx->pin_markers <= 0) continue;
    saved = net_hilight_borrow_ctx(wp);
    if(!saved) continue;
    xctx->enable_drill = 0;
    clear_all_hilights();
    pin_marker_clear(NULL);
    if(has_x && !gest && net_hilight_ctx_visible(wp)) draw();
    net_hilight_restore_ctx(saved);
  }
}

/* One table entry asked for, put or taken on the sheet at `path`, with no bus expansion:
 * the token is a stored one, a single bit or an instance's word. hilight_hash_lookup()'s
 * answer. */
static Hilight_hashentry *hilight_raw_at(const char *path, const char *token, int value, int what)
{
  Hilight_hashentry *e;
  char *oldpath = xctx->sch_path[xctx->currsch];
  xctx->sch_path[xctx->currsch] = (char *)path; /* read and copied, never kept (hilight_hash_lookup) */
  xctx->sch_path_hash[xctx->currsch] = 0;
  e = hilight_hash_lookup(token, value, what);
  xctx->sch_path[xctx->currsch] = oldpath;
  xctx->sch_path_hash[xctx->currsch] = 0;
  return e;
}

/* THE DESCEND'S TRANSLATION, FOR A TABLE THAT WAS NOT THERE AT THE DESCEND. A descend gives
 * the sheet it lands on the colours of the nets its ports sit on (hilight_child_pins()),
 * from the table that is live at that moment. A table put back afterwards never had that
 * done: its nets of the sheet above would not show on the ports of the sheet shown until
 * the next descend. This does it from what a descend leaves behind, the port map of each
 * level (xctx->portmap[]: the pin's bit and the net of the sheet above it sits on; an
 * unnamed net is kept there without its '#', and with an index in brackets behind it when
 * the pin has several bits -- descend_schematic()): level by level from the top, a port
 * whose net is highlighted on the sheet above gets that colour on its own sheet, unless it
 * has one. And a global net highlighted anywhere shows on the sheet shown, as after a
 * descend. Nothing is taken away. */
static void hilight_fill_levels(void)
{
  int L, j, n = 0, cap = 0, c;
  char **gt = NULL;
  int *gv = NULL;
  for(L = 1; L <= xctx->currsch && L < CADMAXHIER; ++L) {
    Str_hashtable *pm = &xctx->portmap[L];
    const char *ppath = xctx->sch_path[L - 1], *cpath = xctx->sch_path[L];
    if(!pm->table || !ppath || !cpath) continue;
    for(j = 0; j < pm->size; ++j) {
      Str_hashentry *pe;
      for(pe = pm->table[j]; pe; pe = pe->next) {
        Hilight_hashentry *he;
        int val;
        if(!pe->token || !pe->token[0] || !pe->value || !pe->value[0]) continue;
        he = hilight_raw_at(ppath, pe->value, 0, XLOOKUP);
        if(!he) {
          char *unnamed = NULL, *br;
          size_t len;
          my_mstrcat(_ALLOC_ID_, &unnamed, "#", pe->value, NULL);
          he = hilight_raw_at(ppath, unnamed, 0, XLOOKUP);
          len = strlen(unnamed);
          if(!he && len > 3 && unnamed[len - 1] == ']' && (br = strrchr(unnamed, '['))) {
            *br = '\0'; /* a bit of a several-bit pin on an unnamed net: the net is one entry */
            he = hilight_raw_at(ppath, unnamed, 0, XLOOKUP);
          }
          my_free(_ALLOC_ID_, &unnamed);
        }
        if(!he) continue;
        val = he->value; /* the insert below may move the table under `he` */
        hilight_raw_at(cpath, pe->token, val, XINSERT_NOREPLACE);
      }
    }
  }
  /* the global nets: gathered first, the table is not walked while it grows */
  for(j = 0; j < HASHSIZE; ++j) {
    Hilight_hashentry *e;
    for(e = xctx->hilight_table[j]; e; e = e->next) {
      if(!e->token || e->token[0] == ' ') continue; /* an instance's entry */
      if(!record_global_node(3, NULL, e->token)) continue;
      for(c = 0; c < n; ++c) if(!strcmp(gt[c], e->token)) break;
      if(c < n) continue;
      if(n >= cap) {
        cap = cap ? cap * 2 : 8;
        my_realloc(_ALLOC_ID_, &gt, cap * sizeof(char *));
        my_realloc(_ALLOC_ID_, &gv, cap * sizeof(int));
      }
      gt[n] = NULL;
      my_strdup2(_ALLOC_ID_, &gt[n], e->token);
      gv[n] = e->value;
      ++n;
    }
  }
  for(c = 0; c < n; ++c) {
    hilight_raw_at(xctx->sch_path[xctx->currsch], gt[c], gv[c], XINSERT_NOREPLACE);
    my_free(_ALLOC_ID_, &gt[c]);
  }
  if(gt) my_free(_ALLOC_ID_, &gt);
  if(gv) my_free(_ALLOC_ID_, &gv);
}

/* A whole number of a value, inside lo..hi: 1 and *out, or 0. */
static int hilight_snapshot_int(Tcl_Interp *ip, const char *word, int lo, int hi, int *out)
{
  int v;
  if(Tcl_GetInt(ip, word, &v) != TCL_OK) return 0;
  if(v < lo || v > hi) return 0;
  *out = v;
  return 1;
}

/* The words of one window's record, split: 1 when `body` reads as one, with its parts.
 * `path`, `drill` and `own` may be missing (NULL); a value written by a build without issue
 * 1918 has no `own`. A key that is none of these is skipped. The caller frees `*parts`
 * (Tcl_Free). */
static int hilight_snapshot_parts(Tcl_Interp *ip, const char *body, const char ***parts,
                                  const char **file, const char **path, const char **color,
                                  const char **drill, const char **nets, const char **markers,
                                  const char **own)
{
  int n, k;
  *parts = NULL; *file = *path = *color = *drill = *nets = *markers = *own = NULL;
  if(Tcl_SplitList(ip, body, &n, parts) != TCL_OK) return 0;
  for(k = 0; k + 1 < n; k += 2) {
    if(!strcmp((*parts)[k], "file")) *file = (*parts)[k + 1];
    else if(!strcmp((*parts)[k], "path")) *path = (*parts)[k + 1];
    else if(!strcmp((*parts)[k], "color")) *color = (*parts)[k + 1];
    else if(!strcmp((*parts)[k], "drill")) *drill = (*parts)[k + 1];
    else if(!strcmp((*parts)[k], "nets")) *nets = (*parts)[k + 1];
    else if(!strcmp((*parts)[k], "markers")) *markers = (*parts)[k + 1];
    else if(!strcmp((*parts)[k], "own")) *own = (*parts)[k + 1];
  }
  if(!*file || !*color || !*nets || !*markers) {
    Tcl_Free((char *)*parts);
    *parts = NULL;
    return 0;
  }
  return 1;
}

/* Does one window's record read, numbers and all? The highlight values a table can hold are
 * a style index or, negative, a layer or a logic level; anything far outside is refused
 * (the colour arithmetic does not survive the largest negative number). */
#define HILIGHT_SNAP_MAXVAL 1000000
static int hilight_snapshot_record_ok(Tcl_Interp *ip, const char *body)
{
  const char **parts, *file, *path, *color, *drill, *nets, *markers, *own, **rows;
  int nr, r, v, ok = 1;
  if(!hilight_snapshot_parts(ip, body, &parts, &file, &path, &color, &drill, &nets, &markers, &own))
    return 0;
  if(!hilight_snapshot_int(ip, color, 0, HILIGHT_SNAP_MAXVAL, &v)) ok = 0;
  if(ok && drill && !hilight_snapshot_int(ip, drill, 0, 1, &v)) ok = 0;
  if(ok) {
    if(Tcl_SplitList(ip, nets, &nr, &rows) != TCL_OK) ok = 0;
    else {
      for(r = 0; r < nr && ok; ++r) {
        int nw; const char **w;
        if(Tcl_SplitList(ip, rows[r], &nw, &w) != TCL_OK) { ok = 0; break; }
        if(nw != 6 ||
           !hilight_snapshot_int(ip, w[2], -HILIGHT_SNAP_MAXVAL, HILIGHT_SNAP_MAXVAL, &v) ||
           !hilight_snapshot_int(ip, w[3], -HILIGHT_SNAP_MAXVAL, HILIGHT_SNAP_MAXVAL, &v) ||
           !hilight_snapshot_int(ip, w[4], -HILIGHT_SNAP_MAXVAL, HILIGHT_SNAP_MAXVAL, &v) ||
           !w[5][0] || strspn(w[5], "0123456789") != strlen(w[5]) || strlen(w[5]) > 10 ||
           strtoul(w[5], NULL, 10) > 4294967295UL) ok = 0;
        Tcl_Free((char *)w);
      }
      Tcl_Free((char *)rows);
    }
  }
  if(ok) {
    if(Tcl_SplitList(ip, markers, &nr, &rows) != TCL_OK) ok = 0;
    else {
      for(r = 0; r < nr && ok; ++r) {
        int nw; const char **w;
        if(Tcl_SplitList(ip, rows[r], &nw, &w) != TCL_OK) { ok = 0; break; }
        if(nw != 5 || !hilight_snapshot_int(ip, w[2], 0, HILIGHT_SNAP_MAXVAL, &v) ||
           !hilight_snapshot_int(ip, w[3], 1, cadlayers - 1, &v)) ok = 0;
        Tcl_Free((char *)w);
      }
      Tcl_Free((char *)rows);
    }
  }
  /* issue 1918: the rows that are the user's own, a path and a token each; no `own` at
   * all is a value of a build without the mark, and reads */
  if(ok && own) {
    if(Tcl_SplitList(ip, own, &nr, &rows) != TCL_OK) ok = 0;
    else {
      for(r = 0; r < nr && ok; ++r) {
        int nw; const char **w;
        if(Tcl_SplitList(ip, rows[r], &nw, &w) != TCL_OK) { ok = 0; break; }
        if(nw != 2) ok = 0;
        Tcl_Free((char *)w);
      }
      Tcl_Free((char *)rows);
    }
  }
  Tcl_Free((char *)parts);
  return ok;
}

/* The rows of a record put into the current window, which the caller has cleared: its table
 * entries -- all of them, or with `tp` only those of the sheet at `tp` and of the sheets
 * above it (the rule of net_hilight_copy_table_from(): an entry of a deeper sheet would
 * make a cue on an instance that nothing here can check) -- and, with `markers`, its pin
 * markers; then the style cursor, kept inside the styles there are. With `own` (issue
 * 1918) the entries it names, of those just put, are marked as the user's own; one it names
 * that was not put marks nothing. */
static void hilight_snapshot_apply(Tcl_Interp *ip, const char *nets, const char *own,
                                   const char *markers, const char *color, const char *tp)
{
  const char **rows;
  int nr, r;
  size_t tplen = tp ? strlen(tp) : 0;
  if(Tcl_SplitList(ip, nets, &nr, &rows) == TCL_OK) {
    for(r = 0; r < nr; ++r) {
      int nw; const char **w;
      if(Tcl_SplitList(ip, rows[r], &nw, &w) != TCL_OK) continue;
      if(nw == 6 && (!tp || (strlen(w[0]) <= tplen && !strncmp(tp, w[0], strlen(w[0]))))) {
        Hilight_hashentry *e;
        hilight_raw_at(w[0], w[1], atoi(w[2]), XINSERT);
        e = hilight_raw_at(w[0], w[1], 0, XLOOKUP);
        if(e) {
          e->oldvalue = atoi(w[3]);
          e->time = atoi(w[4]);
          e->seq = (unsigned int)strtoul(w[5], NULL, 10);
        }
      }
      Tcl_Free((char *)w);
    }
    Tcl_Free((char *)rows);
  }
  if(own && Tcl_SplitList(ip, own, &nr, &rows) == TCL_OK) {
    for(r = 0; r < nr; ++r) {
      int nw; const char **w;
      if(Tcl_SplitList(ip, rows[r], &nw, &w) != TCL_OK) continue;
      if(nw == 2) {
        Hilight_hashentry *e = hilight_raw_at(w[0], w[1], 0, XLOOKUP);
        if(e) e->own = 1;
      }
      Tcl_Free((char *)w);
    }
    Tcl_Free((char *)rows);
  }
  if(markers && Tcl_SplitList(ip, markers, &nr, &rows) == TCL_OK) {
    for(r = 0; r < nr; ++r) {
      int nw; const char **w;
      if(Tcl_SplitList(ip, rows[r], &nw, &w) != TCL_OK) continue;
      if(nw == 5) pin_marker_add(w[0], w[1], atoi(w[2]), atoi(w[3]), w[4]);
      Tcl_Free((char *)w);
    }
    Tcl_Free((char *)rows);
  }
  xctx->hilight_color = atoi(color);
  if(xctx->n_net_hilight_styles > 0) xctx->hilight_color %= xctx->n_net_hilight_styles;
}

/* Put the value back.
 *
 * EVERY WINDOW THE VALUE HAS A RECORD FOR that is still open and still has the top sheet it
 * was taken with gets its highlights and pin markers exactly as they were: what stands
 * there now is cleared first. A window whose top sheet is another file now is left alone
 * (another document filled it and its highlights went with the old one), and so is one
 * that is gone. Where the window shows another sheet than it did when the value was taken
 * (a descend in between), the sheet shown gets what a descend would have given it
 * (hilight_fill_levels()).
 *
 * A WINDOW OF THE SAME DESIGN THAT HAS NO RECORD was opened, or filled with the design,
 * since the value was taken -- every window of the design had one then -- and shows copies
 * of what stood meanwhile. It is given what a window opened now would show: the entries of
 * the value's first record, the window the value was taken in, that lie on its own sheet
 * or above, and the descend's translation; its pin markers go. From the record and not
 * from that window, which may be gone.
 *
 * Each window that is on screen is redrawn; with `fast` the current one is not. In the
 * middle of a gesture of the current window no other window is drawn (the same rule as
 * net_hilight_redraw_other_windows()); its table is still put back, and it shows on that
 * window's next redraw.
 *
 * Returns how many windows were put back as they were, -1 when `snap` does not read as a
 * snapshot (the interpreter's result then says why, and nothing was changed). */
int hilight_restore_snapshot(Tcl_Interp *ip, const char *snap, int fast)
{
  int n = 0, i, k, restored = 0, gest;
  const char **pairs = NULL;
  char done[MAX_NEW_WINDOWS];
  Xschem_ctx *front = xctx;

  if(Tcl_SplitList(ip, snap, &n, &pairs) != TCL_OK) {
    Tcl_SetResult(ip, "xschem hilight_restore: not a snapshot (it is not a list)", TCL_STATIC);
    return -1;
  }
  if(n % 2) {
    Tcl_Free((char *)pairs);
    Tcl_SetResult(ip, "xschem hilight_restore: not a snapshot (an odd number of words)", TCL_STATIC);
    return -1;
  }
  /* read everything before anything is touched: a value that does not read changes nothing */
  for(k = 0; k < n; k += 2) {
    if(!hilight_snapshot_record_ok(ip, pairs[k + 1])) {
      Tcl_Free((char *)pairs);
      Tcl_SetResult(ip, "xschem hilight_restore: not a snapshot (a window's record does not read)",
                    TCL_STATIC);
      return -1;
    }
  }
  gest = net_hilight_ctx_gesturing();
  memset(done, 0, sizeof(done));
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp, *key, **parts, *file, *path, *color, *drill, *nets, *markers, *own;
    int moved;
    Xschem_ctx *saved = NULL, *ctx = get_window_ctx(i, &wp);
    if(!ctx || !wp || !wp[0]) continue;
    key = hilight_snapshot_key(ctx, wp);
    for(k = 0; k < n; k += 2) if(!strcmp(pairs[k], key)) break;
    if(k >= n) continue;
    if(!hilight_snapshot_parts(ip, pairs[k + 1], &parts, &file, &path, &color, &drill, &nets, &markers,
                               &own))
      continue;
    if(strcmp(ctx->sch[0] ? ctx->sch[0] : "", file)) { Tcl_Free((char *)parts); continue; }
    if(ctx != front) {
      saved = net_hilight_borrow_ctx(wp);
      if(!saved) { Tcl_Free((char *)parts); continue; }
    }
    /* xctx is `ctx` from here to the restore below */
    xctx->enable_drill = 0; /* the table holds what a drill added: nothing is drilled again */
    clear_all_hilights();
    pin_marker_clear(NULL);
    hilight_snapshot_apply(ip, nets, own, markers, color, NULL);
    moved = (path && xctx->currsch >= 0 && xctx->sch_path[xctx->currsch] &&
             strcmp(path, xctx->sch_path[xctx->currsch])) ? 1 : 0;
    if(moved) hilight_fill_levels();
    /* the instances of the sheet shown take their colours from the table again */
    propagate_hilights(1, 1, XINSERT_NOREPLACE);
    if(drill) xctx->enable_drill = atoi(drill) ? 1 : 0;
    Tcl_Free((char *)parts);
    if(ctx == front) {
      if(!fast) draw();
    } else if(has_x && !gest && net_hilight_ctx_visible(wp)) {
      draw();
    }
    net_hilight_restore_ctx(saved);
    done[i] = 1;
    ++restored;
  }
  /* ...and the windows of the design that have no record: filled from the first one */
  if(n >= 2) {
    const char **parts, *file, *path, *color, *drill, *nets, *markers, *own;
    if(hilight_snapshot_parts(ip, pairs[1], &parts, &file, &path, &color, &drill, &nets, &markers,
                              &own)) {
      for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
        const char *wp, *key;
        Xschem_ctx *saved = NULL, *ctx = get_window_ctx(i, &wp);
        if(!ctx || done[i] || !wp || !wp[0]) continue;
        if(!file[0] || strcmp(ctx->sch[0] ? ctx->sch[0] : "", file)) continue; /* another design */
        key = hilight_snapshot_key(ctx, wp);
        for(k = 0; k < n; k += 2) if(!strcmp(pairs[k], key)) break;
        if(k < n) continue; /* it has a record that could not be put back: left as it is */
        if(ctx != front) {
          saved = net_hilight_borrow_ctx(wp);
          if(!saved) continue;
        }
        xctx->enable_drill = 0;
        clear_all_hilights();
        pin_marker_clear(NULL);
        if(xctx->currsch >= 0 && xctx->sch_path[xctx->currsch]) {
          hilight_snapshot_apply(ip, nets, own, NULL, color, xctx->sch_path[xctx->currsch]);
          hilight_fill_levels();
        }
        propagate_hilights(1, 1, XINSERT_NOREPLACE);
        if(drill) xctx->enable_drill = atoi(drill) ? 1 : 0;
        if(ctx == front) {
          if(!fast) draw();
        } else if(has_x && !gest && net_hilight_ctx_visible(wp)) {
          draw();
        }
        net_hilight_restore_ctx(saved);
      }
      Tcl_Free((char *)parts);
    }
  }
  Tcl_Free((char *)pairs);
  net_hilight_anim_update(); /* a style put back may blink; one taken away stops the tick */
  Tcl_ResetResult(ip);
  return restored;
}

/* Direction/depth-agnostic reconcile for a linked window `wp` MORE than one level from `src` with
 * no intermediate window to relay through: clear it, then copy only `src`'s ancestor-or-self
 * entries (net_hilight_copy_table_from with the target path as filter), propagate, guarded redraw.
 * The exact cross-level net
 * cannot be re-derived (needs the unloaded intermediate netlist -- deferred), so populating never
 * crosses the gap; but CLEARING does (an emptied `src` clears the target at any depth -> no stale
 * highlight), which is the property that must hold. Dropping the sub-target entries is what keeps
 * a surfacing deep net from painting a bogus buried cue on the ancestor instance. issue 0073 §9c. */
static void net_hilight_reconcile_verbatim(Xschem_ctx *src, const char *wp)
{
  Xschem_ctx *saved = net_hilight_borrow_ctx(wp);
  if(saved) {
    const char *tp = xctx->sch_path[xctx->currsch]; /* the borrowed target's current-level path */
    clear_all_hilights();                           /* drop the target's own table + inst cues */
    net_hilight_copy_table_from(src, tp);           /* re-add only ancestor-or-self src entries */
    propagate_hilights(1, 1, XINSERT_NOREPLACE);
    if(net_hilight_ctx_visible(wp)) draw();
    net_hilight_restore_ctx(saved);
  }
}

/* ---------------------------------------------------------------------------
 * issue 0073 §9c FIX: the deep-gap relay. Light the EXACT cross-level net in a linked window that is
 * MORE than one hierarchy level from the changed (source) window, where the intermediate netlist is
 * loaded in NO window (e.g. primary at ".", secondary descended into x1 in a new window then IN PLACE
 * into x4 -> ".x1.x4.", with nothing loaded at ".x1."). The ±1 relay cannot reach it and the orphan
 * mop-up (net_hilight_reconcile_verbatim) only clears through / drops deep entries (missing-not-wrong).
 * This relay loads each intermediate schematic transiently into a windowless scratch context and
 * translates the highlight one hop at a time -- the SAME per-pin/bus mapping hilight_child_pins() /
 * hilight_parent_pins() and net_hilight_sync_one_child()/_one_parent() use -- then reconciles the
 * target with the translated net PLUS the verbatim source table. Loading the intermediate netlist is
 * exactly the computation that decides surface-vs-buried, so this RESOLVES the §9c hazard instead of
 * reviving it: a surfacing deep net now supplies its real shallow net (buried_inst_pin_hilighted()
 * suppresses the would-be false cue on the containing instance), and a genuinely buried net produces
 * an empty translation and keeps its correct buried cue. See
 * doc/claude/code_analysis/net_highlight_linked_windows_agent_guide.md §7.
 * -------------------------------------------------------------------------- */

/* issue 0073 deep-gap relay enable / kill-switch (also the test sabotage seam). Default on. */
static int net_hilight_relay_enable = 1;
void net_hilight_set_relay_enable(int v) { net_hilight_relay_enable = v ? 1 : 0; }
int  net_hilight_get_relay_enable(void) { return net_hilight_relay_enable; }

/* TEST-ONLY: force net_hilight_sync_descend_windows() to run under --nogui (has_x==0), so the whole
 * cross-window sync + deep-gap relay can be exercised HEADLESS over logical contexts (Tier C of
 * doc/claude/code_analysis/net_highlight_linked_windows_agent_guide.md §8). The sync's only draw() is
 * separately gated by net_hilight_ctx_visible() (needs a save_pixmap, which no headless context has),
 * so bypassing the outer guard runs the TABLE reconciliation while every draw self-skips -- no
 * BadDrawable risk. Never set in production; mirrors net_hilight_test_active. Default off. */
static int net_hilight_sync_force_headless = 0;
void net_hilight_set_sync_force_headless(int v) { net_hilight_sync_force_headless = v ? 1 : 0; }

/* Extract the single hierarchy component of child_path immediately below parent_path (e.g. parent
 * ".x1." child ".x1.x4." -> "x4"). Mirrors the extraction in net_hilight_sync_children_rec(). Returns
 * 1 on success (buf filled, NUL-terminated), 0 otherwise. */
static int nh_path_component(const char *parent_path, const char *child_path, char *buf, int bufsize)
{
  int plen, complen;
  const char *rest, *dot;
  if(!parent_path || !child_path) return 0;
  plen = (int)strlen(parent_path);
  if(strncmp(child_path, parent_path, (size_t)plen)) return 0;
  rest = child_path + plen;
  dot = strchr(rest, '.');
  if(!dot) return 0;
  complen = (int)(dot - rest);
  if(complen <= 0 || complen >= bufsize) return 0;
  memcpy(buf, rest, (size_t)complen);
  buf[complen] = '\0';
  return 1;
}

/* One hierarchy hop of the relay. The CURRENT xctx must have the PARENT schematic (the one CONTAINING
 * inst_idx) loaded and prepare_netlist_structs() run. Translate the working set of highlighted net
 * bits (in_tok/in_val, n_in) across the boundary of instance inst_idx (vector slice inst_number):
 * down!=0 maps parent-net bits -> child pin-net bits; down==0 maps child pin-net bits -> parent-net
 * bits. Same pin/bus arithmetic as net_hilight_sync_one_child()/_one_parent(). The output arrays are
 * freshly allocated (caller frees them). */
static void nh_hop(int inst_idx, int inst_number, int down,
                   char **in_tok, int *in_val, int n_in,
                   char ***out_tok, int **out_val, int *n_out)
{
  int j, k, rects, mult, net_mult, n = 0, cap = 0, c;
  const char *pin_name;
  char *pin_node = NULL, *net_node = NULL, *p_n_s1, *p_n_s2;
  char **ot = NULL;
  int *ov = NULL;
  xSymbol *sym;

  *out_tok = NULL; *out_val = NULL; *n_out = 0;
  if(inst_idx < 0 || inst_idx >= xctx->instances || xctx->inst[inst_idx].ptr < 0) return;
  sym = xctx->inst[inst_idx].ptr + xctx->sym;
  rects = sym->rects[PINLAYER];
  if(inst_number <= 0) inst_number = 1;

  for(j = 0; j < rects; ++j) {
    if(!xctx->inst[inst_idx].node || !xctx->inst[inst_idx].node[j]) continue;
    my_strdup(_ALLOC_ID_, &net_node, expandlabel(xctx->inst[inst_idx].node[j], &net_mult));
    if(net_mult <= 0) continue;
    pin_name = get_tok_value(sym->rect[PINLAYER][j].prop_ptr, "name", 0);
    if(!pin_name[0]) continue;
    my_strdup(_ALLOC_ID_, &pin_node, expandlabel(pin_name, &mult));
    p_n_s1 = pin_node;
    for(k = 1; k <= mult; ++k) {
      char *childbit = my_strtok_r(p_n_s1, ",", "", 0, &p_n_s2); /* advance every k */
      char *parentbit = find_nth(net_node, ",", "", 0, ((inst_number - 1) * mult + k - 1) % net_mult + 1);
      const char *key, *produced;
      p_n_s1 = NULL;
      if(!childbit || !childbit[0] || !parentbit || !parentbit[0]) continue;
      if(down) { key = parentbit; produced = childbit; } /* parent bit in set -> child pin net */
      else     { key = childbit;  produced = parentbit; } /* child pin net in set -> parent net */
      for(c = 0; c < n_in; ++c) if(!strcmp(in_tok[c], key)) break;
      if(c >= n_in) continue;                             /* this bit is not in the working set */
      if(n >= cap) {
        cap = cap ? cap * 2 : 16;
        my_realloc(_ALLOC_ID_, &ot, cap * sizeof(char *));
        my_realloc(_ALLOC_ID_, &ov, cap * sizeof(int));
      }
      ot[n] = NULL;
      my_strdup2(_ALLOC_ID_, &ot[n], produced); /* find_nth/strtok reuse static buffers: copy now */
      ov[n] = in_val[c];
      ++n;
    }
  }
  my_free(_ALLOC_ID_, &net_node);
  my_free(_ALLOC_ID_, &pin_node);
  *out_tok = ot; *out_val = ov; *n_out = n;
}

/* Relay the highlight from `src` to the orphan window `tgt` (window path tgt_wp) across a gap of
 * more than one hierarchy level, translating hop by hop through transiently-loaded intermediate
 * schematics. Returns 1 if the target was reconciled with the translated net, 0 to tell the caller
 * to fall back to net_hilight_reconcile_verbatim (clear-through-only) -- e.g. an intermediate
 * schematic could not be loaded or an instance did not resolve. On return xctx == the entry context
 * (== src) and has_x is restored. */
static int net_hilight_relay_reconcile(Xschem_ctx *src, Xschem_ctx *tgt, const char *tgt_wp)
{
  Xschem_ctx *entry = xctx;                     /* == src at call time */
  Xschem_ctx *deep, *shallow, *saved, *b;
  int down, dS, dD, L, ok = 1, hi, m, save_has_x;
  char **W = NULL;
  int *Wv = NULL, nW = 0;
  const char *lvlpath;
  Hilight_hashentry *e;

  if(src->currsch == tgt->currsch) return 0;
  if(src->currsch < tgt->currsch) { down = 1; shallow = src; deep = tgt; }
  else                            { down = 0; shallow = tgt; deep = src; }
  dS = shallow->currsch; dD = deep->currsch;
  if(dD - dS < 2) return 0;                      /* ±1 is handled elsewhere; nothing to relay */
  if(dS < 0 || dD >= CADMAXHIER) return 0;

  /* Initial working set W = the SOURCE's highlighted net bits at its own current level. */
  lvlpath = src->sch_path[src->currsch];
  if(!lvlpath) return 0;
  for(hi = 0; hi < HASHSIZE; ++hi) {
    for(e = src->hilight_table[hi]; e; e = e->next) {
      if(!e->token || e->token[0] == ' ') continue;      /* nets only (skip instance/label entries) */
      if(!e->path || strcmp(e->path, lvlpath)) continue; /* the source's own level only */
      my_realloc(_ALLOC_ID_, &W,  (nW + 1) * sizeof(char *));
      my_realloc(_ALLOC_ID_, &Wv, (nW + 1) * sizeof(int));
      W[nW] = NULL;
      my_strdup2(_ALLOC_ID_, &W[nW], e->token);
      Wv[nW] = e->value;
      ++nW;
    }
  }
  if(nW == 0) return 0; /* nothing to populate (e.g. a clear): let the caller clear-through verbatim
                         * (no scratch load needed -- reconcile_verbatim empties the target) */

  /* Translate hop by hop through the intermediate schematics, loaded transiently into a windowless
   * scratch context with has_x forced 0 (so no GC/pixmap path is taken -- the headless netlist path). */
  saved = xctx;                                 /* == src / entry */
  save_has_x = has_x;
  has_x = 0;
  L = down ? dS : (dD - 1);
  while(ok) {
    char instname[256];
    const char *fn;
    int slice, inst_idx, lok;
    char **nt = NULL;
    int *nv = NULL, nn = 0;

    if(down) { if(L > dD - 1) break; } else { if(L < dS) break; }
    fn = deep->sch[L];
    slice = deep->sch_inst_number[L];
    if(!fn || !fn[0] ||
       !nh_path_component(deep->sch_path[L], deep->sch_path[L + 1], instname, (int)sizeof(instname))) {
      ok = 0; break;
    }
    if(L == dS) {
      /* The shallow-end schematic (level dS) is loaded LIVE in a window -- the source for a down
       * relay (already the current xctx), the target for an up relay. Read that live context instead
       * of reloading sch[dS] from disk: the on-disk copy is STALE after unsaved connectivity edits
       * (rewire / net rename / pin remap) in that window, which would mistranslate the highlight; and
       * it saves a redundant load. (prepare_netlist_structs is idempotent; the borrow is a pure
       * pointer swap, valid with has_x forced 0.) */
      Xschem_ctx *lb = NULL;                    /* down: use saved(=src, current); up: borrow tgt */
      if(!down) { lb = net_hilight_borrow_ctx(tgt_wp); if(!lb) ok = 0; }
      if(ok) {
        prepare_netlist_structs(0);
        inst_idx = get_instance(instname);      /* resolves against the live shallow window */
        if(inst_idx >= 0) nh_hop(inst_idx, slice, down, W, Wv, nW, &nt, &nv, &nn);
        else ok = 0;
      }
      if(lb) net_hilight_restore_ctx(lb);
      xctx = saved;                             /* down: no-op; up: restore already did it */
    } else {
      alloc_scratch_xschem_ctx();               /* xctx := fresh windowless scratch */
      lok = load_schematic(1, fn, 0, 0);        /* load symbols, keep undo, silent (no alert popup) */
      if(lok) {
        prepare_netlist_structs(0);
        inst_idx = get_instance(instname);      /* resolves against the scratch's inst[] */
        if(inst_idx >= 0) nh_hop(inst_idx, slice, down, W, Wv, nW, &nt, &nv, &nn);
        else ok = 0;
      } else ok = 0;
      free_scratch_xschem_ctx();                /* frees the scratch xctx */
      xctx = saved;                             /* back to src between hops */
    }
    if(!ok) {
      for(m = 0; m < nn; ++m) my_free(_ALLOC_ID_, &nt[m]);
      if(nt) my_free(_ALLOC_ID_, &nt);
      if(nv) my_free(_ALLOC_ID_, &nv);
      break;
    }
    for(m = 0; m < nW; ++m) my_free(_ALLOC_ID_, &W[m]); /* adopt the translated set */
    if(W) my_free(_ALLOC_ID_, &W);
    if(Wv) my_free(_ALLOC_ID_, &Wv);
    W = nt; Wv = nv; nW = nn;
    if(nW == 0) break;                          /* net does not propagate further: stop (target clears
                                                 * / keeps its correct buried cue on the verbatim copy) */
    L += down ? 1 : -1;
  }
  has_x = save_has_x;
  xctx = entry;                                 /* == src */

  if(!ok) {                                     /* caller falls back to clear-through verbatim */
    for(m = 0; m < nW; ++m) my_free(_ALLOC_ID_, &W[m]);
    if(W) my_free(_ALLOC_ID_, &W);
    if(Wv) my_free(_ALLOC_ID_, &Wv);
    return 0;
  }

  /* Reconcile the target: the verbatim source table (safe now -- the translated net accompanies any
   * deep entry, so a surfacing net suppresses the would-be false buried cue) + the translated nets at
   * the target's own level. Byte-matches a fully-open descend chain. */
  b = net_hilight_borrow_ctx(tgt_wp);
  if(!b) {                                        /* target unknown/stale: could not reconcile it here.
                                                   * Return 0 so the caller falls back to the verbatim
                                                   * reconcile (honors the contract; harmless either way
                                                   * -- that path also borrows and no-ops on a dead win). */
    for(m = 0; m < nW; ++m) my_free(_ALLOC_ID_, &W[m]);
    if(W) my_free(_ALLOC_ID_, &W);
    if(Wv) my_free(_ALLOC_ID_, &Wv);
    return 0;
  }
  clear_all_hilights();
  net_hilight_copy_table_from(src, NULL);
  for(m = 0; m < nW; ++m) bus_hilight_hash_lookup(W[m], Wv[m], XINSERT_NOREPLACE);
  propagate_hilights(1, 1, XINSERT_NOREPLACE);
  if(net_hilight_ctx_visible(tgt_wp)) draw();
  net_hilight_restore_ctx(b);
  for(m = 0; m < nW; ++m) my_free(_ALLOC_ID_, &W[m]);
  if(W) my_free(_ALLOC_ID_, &W);
  if(Wv) my_free(_ALLOC_ID_, &Wv);
  return 1;
}

/* In the SOURCE (current) context, rebuild the highlight table of the child window
 * `child_wp` that descended into instance `inst_idx` (vector slice `inst_number`):
 * source table (ancestor-level + global entries) + the child-level nets of that
 * instance whose parent-side net is highlighted, then propagate + (guarded) redraw. */
static void net_hilight_sync_one_child(Xschem_ctx *src, int inst_idx, int inst_number,
                                       const char *child_wp)
{
  int j, k, rects, mult, net_mult, npairs = 0, cap = 0, m;
  const char *pin_name;
  char *pin_node = NULL, *net_node = NULL, *p_n_s1, *p_n_s2;
  char **pairnet = NULL;
  int *pairval = NULL;
  Hilight_hashentry *entry;
  xSymbol *sym;
  Xschem_ctx *saved;

  if(inst_idx < 0 || inst_idx >= xctx->instances || xctx->inst[inst_idx].ptr < 0) return;
  prepare_netlist_structs(0);
  sym = xctx->inst[inst_idx].ptr + xctx->sym;
  rects = sym->rects[PINLAYER];
  if(inst_number <= 0) inst_number = 1;

  /* Phase A: collect (child-net-bit, value) for highlighted pins, reading the SOURCE. */
  for(j = 0; j < rects; ++j) {
    if(!xctx->inst[inst_idx].node || !xctx->inst[inst_idx].node[j]) continue;
    my_strdup(_ALLOC_ID_, &net_node, expandlabel(xctx->inst[inst_idx].node[j], &net_mult));
    if(net_mult <= 0) continue;
    pin_name = get_tok_value(sym->rect[PINLAYER][j].prop_ptr, "name", 0);
    if(!pin_name[0]) continue;
    my_strdup(_ALLOC_ID_, &pin_node, expandlabel(pin_name, &mult));
    p_n_s1 = pin_node;
    for(k = 1; k <= mult; ++k) {
      char *childbit = my_strtok_r(p_n_s1, ",", "", 0, &p_n_s2); /* advance every k, like hilight_child_pins */
      char *parentbit = find_nth(net_node, ",", "", 0, ((inst_number - 1) * mult + k - 1) % net_mult + 1);
      p_n_s1 = NULL;
      if(!childbit || !childbit[0]) continue;
      entry = bus_hilight_hash_lookup(parentbit, 0, XLOOKUP); /* source table, source level */
      if(entry) {
        if(npairs >= cap) {
          cap = cap ? cap * 2 : 16;
          my_realloc(_ALLOC_ID_, &pairnet, cap * sizeof(char *));
          my_realloc(_ALLOC_ID_, &pairval, cap * sizeof(int));
        }
        pairnet[npairs] = NULL;
        my_strdup2(_ALLOC_ID_, &pairnet[npairs], childbit);
        pairval[npairs] = entry->value;
        ++npairs;
      }
    }
  }
  my_free(_ALLOC_ID_, &net_node);
  my_free(_ALLOC_ID_, &pin_node);

  /* Phase B: borrow the child, rebuild its table, propagate, redraw. */
  saved = net_hilight_borrow_ctx(child_wp);
  if(saved) { /* borrowed a real, different, known window */
    clear_all_hilights();             /* free child table + reset inst colors/buried cue */
    net_hilight_copy_table_from(src, NULL); /* whole parent table verbatim (ancestor-level + global) */
    for(m = 0; m < npairs; ++m)
      bus_hilight_hash_lookup(pairnet[m], pairval[m], XINSERT_NOREPLACE); /* at child level */
    propagate_hilights(1, 1, XINSERT_NOREPLACE); /* colors pins/labels, buried cue, sets hilight_nets */
    /* redraw only a real, exposed, front window (skip a hidden background tab, and an unexposed
     * window with no pixmap); the front tab / main window draws too (net_hilight_ctx_visible) */
    if(net_hilight_ctx_visible(child_wp)) draw();
    net_hilight_restore_ctx(saved);
  }
  for(m = 0; m < npairs; ++m) my_free(_ALLOC_ID_, &pairnet[m]);
  if(pairnet) my_free(_ALLOC_ID_, &pairnet);
  if(pairval) my_free(_ALLOC_ID_, &pairval);
}

/* Sync the current window's highlights into every window exactly one level below it
 * through an instance, then recurse so a consecutive-level chain fully updates. */
static void net_hilight_sync_children_rec(int depth)
{
  int i;
  Xschem_ctx *src = xctx;
  const char *Spath;
  int Slen;

  if(depth >= CADMAXHIER) return;
  if(!src->sch_path[src->currsch]) return;
  Spath = src->sch_path[src->currsch];
  Slen = (int)strlen(Spath);

  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp = NULL;
    Xschem_ctx *C = get_window_ctx(i, &wp);
    const char *cpath, *rest, *dot;
    char instname[256];
    int inst_idx, inst_number, complen;

    if(!C || C == src) continue;
    if(!wp || !wp[0]) continue;
    if(C->currsch != src->currsch + 1) continue;      /* exactly one level below the source */
    if(!C->sch_path[C->currsch]) continue;
    cpath = C->sch_path[C->currsch];
    if(strncmp(cpath, Spath, (size_t)Slen)) continue; /* child path is under the source path */
    rest = cpath + Slen;                              /* the extra component, e.g. "x1." */
    dot = strchr(rest, '.');
    if(!dot || dot[1] != '\0') continue;              /* exactly one trailing '.'-terminated component */
    complen = (int)(dot - rest);
    if(complen <= 0 || complen >= (int)sizeof(instname)) continue;
    memcpy(instname, rest, (size_t)complen);
    instname[complen] = '\0';
    /* the source must currently show the child's parent schematic, so the instance
     * name resolves against the SOURCE's loaded inst[] array */
    if(!src->sch[src->currsch] || !C->sch[C->currsch - 1]) continue;
    if(strcmp(src->sch[src->currsch], C->sch[C->currsch - 1])) continue;
    inst_idx = get_instance(instname);                /* resolves against the current (source) xctx */
    if(inst_idx < 0) continue;
    inst_number = C->sch_inst_number[C->currsch - 1];

    net_hilight_sync_one_child(src, inst_idx, inst_number, wp);
    nh_sync_visited[i] = 1;                            /* full-translation; exclude from mop-up */

    /* the just-updated child becomes a source for ITS one-level children */
    {
      Xschem_ctx *sv = net_hilight_borrow_ctx(wp);
      if(sv) { net_hilight_sync_children_rec(depth + 1); net_hilight_restore_ctx(sv); }
    }
  }
}

/* Reverse of net_hilight_sync_one_child (issue 0073 child->parent / ascend). The changed
 * (source) window `src` sits exactly one level BELOW the parent window `parent_wp`, reached
 * through subcircuit instance `instname` (vector slice `inst_number`). Rebuild the parent's
 * table so it mirrors the child: the child table VERBATIM (which already carries the parent's
 * own ancestor-level highlights that the down-sync copied down, plus the child's internal
 * entries) PLUS, for every pin of `instname` whose child-side net is highlighted in `src` at
 * `src_level_path`, the PARENT net that pin connects to. That is the same translation
 * hilight_parent_pins() runs on go_back, but spanning two window contexts: the instance
 * node[] map + symbol pins live only in the PARENT (target) context, while the highlighted
 * child nets live only in the SOURCE (child) table. So collect the child's highlighted nets
 * from `src` directly (a plain read, no borrow), then borrow the parent to resolve the
 * instance, map pins up, and rebuild + (guarded) redraw. Byte-matches the single-window
 * "highlight-inside then go_back" table. */
static void net_hilight_sync_one_parent(Xschem_ctx *src, const char *src_level_path,
                                        const char *instname, int inst_number,
                                        const char *parent_wp)
{
  int j, k, rects, mult, net_mult, npairs = 0, cap = 0, m;
  int nchild = 0, ccap = 0, inst_idx;
  const char *pin_name;
  char *pin_node = NULL, *net_node = NULL, *p_n_s1, *p_n_s2;
  char **pairnet = NULL, **childtok = NULL;
  int *pairval = NULL, *childval = NULL;
  xSymbol *sym;
  Xschem_ctx *saved;

  /* Phase A0: snapshot the SOURCE (child) highlighted NET tokens at its own current level
   * path. Read src->hilight_table directly -- src need not be the current xctx. */
  {
    int hi;
    Hilight_hashentry *e;
    for(hi = 0; hi < HASHSIZE; ++hi) {
      for(e = src->hilight_table[hi]; e; e = e->next) {
        if(e->token[0] == ' ') continue;                          /* skip instances, nets only */
        if(!e->path || strcmp(e->path, src_level_path)) continue; /* only the child's own level */
        if(nchild >= ccap) {
          ccap = ccap ? ccap * 2 : 16;
          my_realloc(_ALLOC_ID_, &childtok, ccap * sizeof(char *));
          my_realloc(_ALLOC_ID_, &childval, ccap * sizeof(int));
        }
        childtok[nchild] = NULL;
        my_strdup2(_ALLOC_ID_, &childtok[nchild], e->token);
        childval[nchild] = e->value;
        ++nchild;
      }
    }
  }

  /* Phase B: borrow the parent; resolve the instance THERE, map its highlighted child pins up. */
  saved = net_hilight_borrow_ctx(parent_wp);
  if(saved) {
    inst_idx = get_instance(instname);                            /* resolves against the parent xctx */
    if(inst_idx >= 0 && inst_idx < xctx->instances && xctx->inst[inst_idx].ptr >= 0) {
      prepare_netlist_structs(0);
      sym = xctx->inst[inst_idx].ptr + xctx->sym;
      rects = sym->rects[PINLAYER];
      if(inst_number <= 0) inst_number = 1;

      /* Phase A: collect (parent-net-bit, value) for each pin whose child net is highlighted. */
      for(j = 0; j < rects; ++j) {
        if(!xctx->inst[inst_idx].node || !xctx->inst[inst_idx].node[j]) continue;
        my_strdup(_ALLOC_ID_, &net_node, expandlabel(xctx->inst[inst_idx].node[j], &net_mult));
        if(net_mult <= 0) continue;
        pin_name = get_tok_value(sym->rect[PINLAYER][j].prop_ptr, "name", 0);
        if(!pin_name[0]) continue;
        my_strdup(_ALLOC_ID_, &pin_node, expandlabel(pin_name, &mult));
        p_n_s1 = pin_node;
        for(k = 1; k <= mult; ++k) {
          char *childbit = my_strtok_r(p_n_s1, ",", "", 0, &p_n_s2); /* advance every k, like hilight_parent_pins */
          char *parentbit = find_nth(net_node, ",", "", 0, ((inst_number - 1) * mult + k - 1) % net_mult + 1);
          int found = -1, c;
          p_n_s1 = NULL;
          if(!childbit || !childbit[0]) continue;
          for(c = 0; c < nchild; ++c) if(!strcmp(childtok[c], childbit)) { found = c; break; }
          if(found < 0) continue;                                 /* this pin's child net not highlighted */
          if(npairs >= cap) {
            cap = cap ? cap * 2 : 16;
            my_realloc(_ALLOC_ID_, &pairnet, cap * sizeof(char *));
            my_realloc(_ALLOC_ID_, &pairval, cap * sizeof(int));
          }
          pairnet[npairs] = NULL;
          my_strdup2(_ALLOC_ID_, &pairnet[npairs], parentbit); /* find_nth may reuse a static buffer: copy now */
          pairval[npairs] = childval[found];
          ++npairs;
        }
      }
      my_free(_ALLOC_ID_, &net_node);
      my_free(_ALLOC_ID_, &pin_node);

      /* Phase B write: rebuild the parent table from the child, add the mapped-up parent nets. */
      clear_all_hilights();              /* free parent table + reset inst colors/buried cue */
      net_hilight_copy_table_from(src, NULL);  /* child table verbatim (ancestor-level + child entries) */
      for(m = 0; m < npairs; ++m)
        bus_hilight_hash_lookup(pairnet[m], pairval[m], XINSERT_NOREPLACE); /* at the parent level */
      propagate_hilights(1, 1, XINSERT_NOREPLACE); /* colors pins/labels, buried cue, sets hilight_nets */
      /* redraw only a real, exposed, front window; the front tab / main window (empty top_path
       * but visible) draws too -- the parent synced UP is usually the main window (§8b root) */
      if(net_hilight_ctx_visible(parent_wp)) draw();
    }
    net_hilight_restore_ctx(saved);
  }
  for(m = 0; m < npairs; ++m) my_free(_ALLOC_ID_, &pairnet[m]);
  if(pairnet) my_free(_ALLOC_ID_, &pairnet);
  if(pairval) my_free(_ALLOC_ID_, &pairval);
  for(m = 0; m < nchild; ++m) my_free(_ALLOC_ID_, &childtok[m]);
  if(childtok) my_free(_ALLOC_ID_, &childtok);
  if(childval) my_free(_ALLOC_ID_, &childval);
}

/* Sync the current window's highlights UP into every window exactly one level ABOVE it through
 * the instance this one descended from, then recurse so a consecutive-level chain fully updates
 * (mirror of net_hilight_sync_children_rec, reversed). Only sibling-less up-chains are followed;
 * pushing back DOWN to a common parent's OTHER children is out of scope (not the reported
 * topology -- issue 0073 §5). */
static void net_hilight_sync_parents_rec(int depth)
{
  int i;
  Xschem_ctx *src = xctx;
  const char *Cpath;
  int Ccurr, inst_number;

  if(depth >= CADMAXHIER) return;
  if(src->currsch <= 0) return;                     /* top level has no parent window above it */
  if(!src->sch_path[src->currsch]) return;
  Cpath = src->sch_path[src->currsch];
  Ccurr = src->currsch;
  inst_number = src->sch_inst_number[Ccurr - 1];    /* which slice of the instance we descended */

  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp = NULL;
    Xschem_ctx *P = get_window_ctx(i, &wp);
    const char *ppath, *rest, *dot;
    char instname[256];
    int complen, plen;

    if(!P || P == src) continue;
    if(!wp || !wp[0]) continue;
    if(P->currsch != Ccurr - 1) continue;           /* exactly one level above the source */
    if(!P->sch_path[P->currsch]) continue;
    ppath = P->sch_path[P->currsch];
    plen = (int)strlen(ppath);
    if(strncmp(Cpath, ppath, (size_t)plen)) continue; /* child path is under the parent path */
    rest = Cpath + plen;                            /* the extra component, e.g. "xi." */
    dot = strchr(rest, '.');
    if(!dot || dot[1] != '\0') continue;            /* exactly one trailing '.'-terminated component */
    complen = (int)(dot - rest);
    if(complen <= 0 || complen >= (int)sizeof(instname)) continue;
    memcpy(instname, rest, (size_t)complen);
    instname[complen] = '\0';
    /* the parent must currently show the schematic that CONTAINS the instance -- the child's
     * recorded parent-level schematic (mirror of net_hilight_sync_children_rec, reversed) */
    if(!P->sch[P->currsch] || !src->sch[Ccurr - 1]) continue;
    if(strcmp(P->sch[P->currsch], src->sch[Ccurr - 1])) continue;

    net_hilight_sync_one_parent(src, Cpath, instname, inst_number, wp);
    nh_sync_visited[i] = 1;                            /* full-translation; exclude from mop-up */

    /* the just-updated parent becomes a source for ITS one-level parent (up-chain) */
    {
      Xschem_ctx *sv = net_hilight_borrow_ctx(wp);
      if(sv) { net_hilight_sync_parents_rec(depth + 1); net_hilight_restore_ctx(sv); }
    }
  }
}

/* Mop-up pass (issue 0073 §9b): reconcile every linked window the ±1-level recursion did NOT
 * reach -- i.e. an ancestor/descendant window MORE than one level from `src` with no intermediate
 * window to relay through (the reported "descend the secondary a second level in place" topology).
 * The exact cross-level net cannot be re-derived without the unloaded intermediate netlist (that
 * stays deferred), but a VERBATIM reconcile keeps the pair consistent: clear-through reaches any
 * depth (no stale highlight) and buried-net cues on ancestor instances stay correct. Skips windows
 * already given the full translation (nh_sync_visited) so a fully-open descend chain still uses the
 * precise per-level relay. */
static void net_hilight_sync_orphans(Xschem_ctx *src)
{
  int i;
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) {
    const char *wp = NULL;
    Xschem_ctx *C = get_window_ctx(i, &wp);
    if(!C || C == src) continue;
    if(nh_sync_visited[i]) continue;                  /* already reconciled with full translation */
    if(!wp || !wp[0]) continue;
    if(!net_hilight_prefix_related(src, C)) continue; /* same branch, different (non-adjacent) depth */
    /* issue 0073 §9c fix: for a gap of more than one level, relay the EXACT net through the
     * intermediate netlists (loaded transiently). On any failure fall back to the clear-through-only
     * verbatim reconcile, so clear-through never regresses and no unvalidatable cue is drawn. */
    if(net_hilight_relay_enable &&
       (src->currsch - C->currsch >= 2 || C->currsch - src->currsch >= 2)) {
      if(net_hilight_relay_reconcile(src, C, wp)) continue;
    }
    net_hilight_reconcile_verbatim(src, wp);
  }
}

/* Batch guard (issue 0073 §9d / review perf): a bulk-highlight loop (e.g. applying a style to a whole
 * bus, net_hilight_apply_style at xschem.tcl) calls hilight_netname once per net, and each call
 * would otherwise sync -- borrow + clear + copy + propagate + draw() -- every linked descend window,
 * so M nets repaint each child M times (a visible stall). Bracketing the loop with
 * net_hilight_sync_suspend()/net_hilight_sync_resume() suppresses the per-net sync and runs ONE sync
 * at the end (the child's final state is identical -- the sync is a full rebuild, not incremental,
 * so only the last one matters). A counter (not a bool) so nested brackets compose. */
static int net_hilight_sync_suspend_count = 0;

void net_hilight_sync_suspend(void) { net_hilight_sync_suspend_count++; }

void net_hilight_sync_resume(void)
{
  if(net_hilight_sync_suspend_count > 0) net_hilight_sync_suspend_count--;
  if(net_hilight_sync_suspend_count == 0) net_hilight_sync_descend_windows(); /* one sync for the batch */
}

/* Called after a highlight set/clear in the current window (issue 0073). Cheap when no
 * descendant window exists. Skipped mid rubber-band gesture (borrow/draw would swap the
 * context out from under an in-flight draw), mirroring net_hilight_redraw_other_windows. */
void net_hilight_sync_descend_windows(void)
{
  Xschem_ctx *src;
  int i;
  if(!has_x && !net_hilight_sync_force_headless) return; /* headless: skip, unless a test forces it */
  if(net_hilight_sync_suspend_count) return; /* inside a bulk-highlight batch: defer to resume() */
  if(net_hilight_ctx_gesturing()) return;
  src = xctx;                                          /* the window that just changed */
  for(i = 0; i < MAX_NEW_WINDOWS; ++i) nh_sync_visited[i] = 0;
  net_hilight_sync_children_rec(0);
  net_hilight_sync_parents_rec(0); /* issue 0073: also push UP into a linked ancestor window */
  net_hilight_sync_orphans(src);   /* issue 0073 §9b: verbatim-reconcile deeper/higher orphans */
  /* Re-arm every window's animation tick NOW THAT the children's tables are populated.
   * The caller's own net_hilight_anim_update() ran BEFORE this sync, when the child tables
   * were still empty, so a child with a freshly-synced blink/march highlight would have been
   * left un-armed (drawn once, then static) until the next highlight change happened to re-arm
   * it. Re-running the fan-out here arms each child on its own now-current animation state.
   * Cheap (one boolean read) when no compiled style animates. (issue 0073 animated-highlight) */
  net_hilight_anim_update();
}

void draw_hilight_net(int on_window)
{
 int save_draw;
 int i,c;
 double anim_now = 0.0; /* Pass 2a: ms for the blink phase (read once per frame, only if gating) */
 int anim_on;           /* Pass 2a: blink gate active this draw? (animation frame + enabled) */
 double x1,y1,x2,y2;
 xSymbol *symptr;
 int use_hash;
 Wireentry *wireptr;
 Instentry *instanceptr;
 Hilight_hashentry *entry;
 Iterator_ctx ctx;
 int dimmed;

 if(!xctx->hilight_nets) return;
 /* called on its own (a net just highlighted) over a frame that was painted dim: the highlight
  * is part of that frame and takes its colours (selection dim, sel_dim_enter() in xinit.c).
  * Inside draw() the dim colours are in already and this does nothing. A frame that is dim
  * around the highlights keeps them in their own colours, inside draw() and here. */
 dimmed = (xctx->sel_dim_drawn == 2) ? 0 : sel_dim_enter(); /* 2: dim AROUND the highlights */
 dbg(3, "draw_hilight_net(): xctx->prep_hi_structs=%d\n", xctx->prep_hi_structs);
 prepare_netlist_structs(0);
 /* Pass 2a blink gate: a style's OFF-phase nets are skipped so the (already-redrawn) underlying
  * wire shows. Gated ONLY in an animation frame (the tick's draw_hilight_region) or under the
  * test hook -- both are cheap C-field checks, so ordinary/interactive/hardcopy draws pay no
  * Tcl lookup here and render highlights steady (deterministic). */
 anim_on = 0;
 if((xctx->in_hilight_anim_frame || xctx->net_hilight_test_active) &&
    has_x && tclgetboolvar("net_hilight_animate")) {
   anim_on = 1;
   anim_now = net_hilight_now_ms();
 } else {
   /* An ordinary (non-animation) draw paints every highlight steady-ON but does not advance
    * the blink phase signature. Invalidate it so the next animation tick performs one regional
    * redraw to reconcile the true current phase, instead of seeing a stale-matching signature
    * and skipping -- which would otherwise leave a blink stuck ON after a pan/zoom/redraw that
    * landed during an OFF phase. */
   xctx->net_hilight_anim_sig = 0;
 }
 save_draw = xctx->draw_window;
 xctx->draw_window = on_window;
 x1 = X_TO_XSCHEM(xctx->areax1);
 y1 = Y_TO_XSCHEM(xctx->areay1);
 x2 = X_TO_XSCHEM(xctx->areax2);
 y2 = Y_TO_XSCHEM(xctx->areay2);
 use_hash = (xctx->wires> 2000 || xctx->instances > 2000 ) &&  (x2 - x1  < ITERATOR_THRESHOLD);
 if(use_hash) {
   hash_wires();
   hash_instances();
 }
 if(use_hash) init_wire_iterator(&ctx, x1, y1, x2, y2);
 else i = -1;
 while(1) {
   if(use_hash) {
     if( !(wireptr = wire_iterator_next(&ctx))) break;
     i = wireptr->n;
   }
   else {
     ++i;
     if(i >= xctx->wires) break;
   }
   if( (entry = bus_hilight_hash_lookup(xctx->wire[i].node, 0, XLOOKUP)) ) {
     /* Resolve the style once, then derive one pixel for both body and dots (handles
      * logic levels, layer-index styles and custom RGB styles). The style supplies
      * width + dash (NULL for logic levels -> width 1 solid). Width 1 solid reproduces
      * the legacy rendering exactly. */
     NetHilightStyle *st = (entry->value >= 0) ? get_hilight_style(entry->value) : NULL;
     unsigned int fg;
     double dash_off;
     if(anim_on && !net_hilight_style_on_now(st, anim_now)) continue; /* blink OFF: skip wire+dots */
     fg = hilight_pixel_of(entry->value, st);
     /* Pass 2b marching ants: nonzero dash-scroll offset ONLY in an animation frame (anim_on);
      * 0 on ordinary/hardcopy draws keeps export deterministic. net_hilight_march_offset returns
      * 0 for non-marching styles, so this is a no-op for blink-only / static highlights. */
     dash_off = anim_on ? net_hilight_march_offset(st, anim_now) : 0.0;
     draw_hilight_wire(fg, st, dash_off,
          xctx->wire[i].x1, xctx->wire[i].y1, xctx->wire[i].x2, xctx->wire[i].y2, xctx->wire[i].bus);
     if(xctx->cadhalfdotsize*xctx->mooz>=0.7) {
       if( xctx->wire[i].end1 >1 ) draw_hilight_dot(fg, xctx->wire[i].x1, xctx->wire[i].y1, xctx->cadhalfdotsize);
       if( xctx->wire[i].end2 >1 ) draw_hilight_dot(fg, xctx->wire[i].x2, xctx->wire[i].y2, xctx->cadhalfdotsize);
     }
   }
 }
#if HAS_CAIRO==1
 /* commit any tilted-stripe (draw_hilight_wire_striped) cairo fills to the surface(s) once,
  * here after the wire loop: before the Xlib instance/pin highlights below draw over them
  * (preserving the wire-then-symbol layering) and before draw()'s pixmap->window blit. A
  * per-segment flush would force an X round-trip on every striped wire. */
 if(xctx->draw_window && xctx->cairo_ctx) cairo_surface_flush(xctx->cairo_sfc);
 if(xctx->draw_pixmap && xctx->cairo_save_ctx) cairo_surface_flush(xctx->cairo_save_sfc);
#endif
 for(c=0;c<cadlayers; ++c) {
   if(xctx->draw_single_layer!=-1 && c != xctx->draw_single_layer) continue;
   if(use_hash) init_inst_iterator(&ctx, x1, y1, x2, y2);
   else i = -1;
   while(1) {
     if(use_hash) {
       if( !(instanceptr = inst_iterator_next(&ctx))) break;
       i = instanceptr->n;
     }
     else {
       ++i;
       if(i >= xctx->instances) break;
     }
     /* issue 0498: an instance whose symbol never got linked (.ptr < 0) makes the
      * symptr assignment below (sym[] indexed by that .ptr) read xctx->sym[-1] and SEGFAULT.
      * propagate_hilights() above already guards this and only prints; this loop -- the
      * copy that actually dereferences sym[] -- never got the guard. One int compare,
      * placed before the color gate so the hash and the linear iteration are both covered
      * (the color values themselves can be garbage: the netlisters' stored_flags restore
      * loop can overrun its allocation when the walk left more instances than it found). */
     if(INST_UNBOUND(i)) continue;
     if(xctx->inst[i].color != -10000)
     {
      int val = xctx->inst[i].color;
      int col;
      NetHilightStyle *st = (val >= 0) ? get_hilight_style(val) : NULL;
      XColor save_xc;
      int custom = 0;
      if(anim_on && !net_hilight_style_on_now(st, anim_now)) continue; /* blink OFF: skip symbol */
      col = get_color(val);
      /* A custom-RGB style (color_layer < 0) has no layer, so get_color() returns a
       * fallback layer and the highlighted symbol — including its net-label / pin-name
       * text — would render in that fallback color instead of the style's color. Briefly
       * repoint the fallback layer's GC (symbol graphics, non-cairo text) and xcolor_array
       * (cairo text) to the style's exact pixel so the symbol takes the style COLOR. Only
       * the color is applied; width/dash/angle are wire-only (symbols are not striped). */
      if(st && st->color_layer < 0 && has_x) {
        /* inside a dim draw the style's colour is dimmed as the layers' are (selection dim,
         * sel_dim_pixel() and sel_dim_rgb16() in xinit.c; both leave it alone outside one) */
        unsigned int cpix = sel_dim_pixel(st->color);
        unsigned short cr, cg, cb;
        resolve_hilight_style_rgb(st);
        cr = st->cr; cg = st->cg; cb = st->cb;
        sel_dim_rgb16(&cr, &cg, &cb);
        save_xc = xctx->xcolor_array[col];
        XSetForeground(display, xctx->gc[col], cpix);
        xctx->xcolor_array[col].pixel = cpix;
        xctx->xcolor_array[col].red   = cr;
        xctx->xcolor_array[col].green = cg;
        xctx->xcolor_array[col].blue  = cb;
        custom = 1;
      }
      symptr = (xctx->inst[i].ptr+ xctx->sym);
      if( c==0 || /*draw_symbol call is needed on layer 0 to avoid redundant work (outside check) */
          symptr->lines[c] || symptr->rects[c] || symptr->arcs[c] || symptr->polygons[c] ||
          ((c == cadlayers - 1) && symptr->texts)) {
        draw_symbol(ADD, col, i, c, 0, 0, 0.0, 0.0);
        if(c == cadlayers - 1) draw_symbol(ADD, col, i, c + 1, 0, 0, 0.0, 0.0); /* draw texts */
      }
      filledrect(col, END, 0.0, 0.0, 0.0, 0.0, 2, -1, -1); /* last parameter must be 2! */
      drawarc(col, END, 0.0, 0.0, 0.0, 0.0, 0.0, 0, 0.0, 0);
      drawrect(col, END, 0.0, 0.0, 0.0, 0.0, 0.0, 0, -1, -1);
      drawline(col, END, 0.0, 0.0, 0.0, 0.0, 0.0, 0, NULL);
      if(custom) { /* restore the borrowed fallback layer's GC + color */
        XSetForeground(display, xctx->gc[col], xctx->color_index[col]);
        xctx->xcolor_array[col] = save_xc;
      }
     }
   }
 }
 /* Buried-net highlight cue: a styled rectangle around each instance whose subtree
  * holds a highlighted net NOT exposed at its pins (set by compute_buried_hilights();
  * see doc/claude/specs/buried_net_hilight.md). Drawn here, in the highlight pass, so it
  * inherits the SAME blink/march gates as the highlighted wires above. The four bbox
  * edges are drawn as styled "wires" so color/width/dash/march match the buried net
  * exactly. inst[].xx1..yy2 is the schematic-coord symbol bbox (without text); off-screen
  * edges are dropped by draw_hilight_wire()'s clip(). Iterates all instances (the flagged
  * few are sparse), independent of the spatial-hash visibility iterator above. */
 for(i = 0; i < xctx->instances; ++i) {
   int val = xctx->inst[i].buried_hilight;
   NetHilightStyle *st;
   unsigned int fg;
   double dash_off, bx1, by1, bx2, by2;
   if(val < 0) continue;
   st = get_hilight_style(val);
   if(anim_on && !net_hilight_style_on_now(st, anim_now)) continue; /* blink OFF: skip cue */
   fg = hilight_pixel_of(val, st);
   dash_off = anim_on ? net_hilight_march_offset(st, anim_now) : 0.0;
   /* outset a few screen px (mooz = px/schematic-unit) so the cue clearly SURROUNDS the
    * instance rather than tracing its outline; xx1<=xx2, yy1<=yy2 (symbol_bbox order). */
   { double m = (xctx->mooz > 0.0) ? BURIED_CUE_OUTSET_PX / xctx->mooz : 0.0;
     bx1 = xctx->inst[i].xx1 - m; by1 = xctx->inst[i].yy1 - m;
     bx2 = xctx->inst[i].xx2 + m; by2 = xctx->inst[i].yy2 + m; }
   draw_hilight_wire(fg, st, dash_off, bx1, by1, bx2, by1, 0.0); /* top    */
   draw_hilight_wire(fg, st, dash_off, bx1, by2, bx2, by2, 0.0); /* bottom */
   draw_hilight_wire(fg, st, dash_off, bx1, by1, bx1, by2, 0.0); /* left   */
   draw_hilight_wire(fg, st, dash_off, bx2, by1, bx2, by2, 0.0); /* right  */
 }
#if HAS_CAIRO==1
 /* commit any tilted-stripe cairo fills produced by angled-style cue edges */
 if(xctx->draw_window && xctx->cairo_ctx) cairo_surface_flush(xctx->cairo_sfc);
 if(xctx->draw_pixmap && xctx->cairo_save_ctx) cairo_surface_flush(xctx->cairo_save_sfc);
#endif
 xctx->draw_window = save_draw;
 sel_dim_leave(dimmed);
}

/* show == 0   ==> create pins from highlight nets */
/* show == 1   ==> print list of highlight net */
/* show == 2   ==> create labels with i prefix from hilight nets */
/* show == 3   ==> print list of highlight net with path and label expansion  */
/* show == 4   ==> create labels without i prefix from hilight nets */
void print_hilight_net(int show)
{
 int i;
 FILE *fd;
 Hilight_hashentry *entry;
 Node_hashentry *node_entry;
 char cmd[2*PATH_MAX];  /* 20161122 overflow safe */
 char cmd2[2*PATH_MAX];  /* 20161122 overflow safe */
 char cmd3[2*PATH_MAX];  /* 20161122 overflow safe */
 char *a = "create_pins";
 char *b = "add_lab_prefix";
 char *b1 = "add_lab_no_prefix";
 char *filetmp1 = NULL;
 char *filetmp2 = NULL;
 char *filename_ptr;

 prepare_netlist_structs(1); /* use full prepare_netlist_structs(1)  to recognize pin direction */
                             /* when creating pins from hilight nets 20171221 */
 if(!(fd = open_tmpfile("hilight2_", "", &filename_ptr)) ) {
   fprintf(errfp, "print_hilight_net(): can not create tmpfile %s\n", filename_ptr);
   return;
 }
 my_strdup(_ALLOC_ID_, &filetmp2, filename_ptr);
 fclose(fd);
 if(!(fd = open_tmpfile("hilight1_", "", &filename_ptr))) {
   fprintf(errfp, "print_hilight_net(): can not create tmpfile %s\n", filename_ptr);
   my_free(_ALLOC_ID_, &filetmp2);
   return;
 }
 my_strdup(_ALLOC_ID_, &filetmp1, filename_ptr);
 my_snprintf(cmd, S(cmd), "awk -f \"%s/order_labels.awk\"", tclgetvar("XSCHEM_SHAREDIR"));
 my_snprintf(cmd2, S(cmd2), "%s %s > %s", cmd, filetmp1, filetmp2);
 my_snprintf(cmd3, S(cmd3), "awk -f \"%s/sort_labels.awk\" %s", tclgetvar("XSCHEM_SHAREDIR"), filetmp1);
 for(i=0;i<HASHSIZE; ++i) {
   entry=xctx->hilight_table[i];
   while(entry) {
     dbg(1, "print_hilight_net(): (hilight_hashentry *)entry->token=%s\n", entry->token);
     node_entry = bus_node_hash_lookup(entry->token, "", XLOOKUP, 0, "", "", "", "");
     /* 20170926 test for not null node_entry, this may happen if a hilighted net name has been changed */
     /* before invoking this function, in this case --> skip */
     if(node_entry && !strcmp(xctx->sch_path[xctx->currsch], entry->path)) {
       if(show==3) {
         if(xctx->netlist_type == CAD_SPICE_NETLIST)
           fprintf(fd, ".save v(%s%s)\n",
              entry->path + 1,
              entry->token[0] == '#' ? entry->token + 1 : entry->token  );
         else
           fprintf(fd, "%s%s\n",
              entry->path + 1,
              entry->token[0] == '#' ? entry->token + 1 : entry->token  );
       } else if(show==1) {
         fprintf(fd, "%s\n",  entry->token);
       } else {
         if(node_entry->d.out==0 && node_entry->d.inout==0 )
           fprintf(fd, "%s   %s\n",  entry->token, "ipin");
         else if(node_entry->d.in==0 && node_entry->d.inout==0 )
           fprintf(fd, "%s   %s\n",  entry->token, "opin");
         else
           fprintf(fd, "%s   %s\n",  entry->token, "iopin");
       }
     }
     entry = entry ->next ;
   }
 }
 fclose(fd);
 if(show != 3) {
   tclsetvar("filetmp",filetmp2);
   if(system(cmd2)==-1) { /* order_labels.awk filetmp1 > filetmp2 */
     fprintf(errfp, "print_hilight_net(): error executing cmd2\n");
   }
   if(show==2) { /* create labels from hilight pins with 'i' prefix */
     tcleval(b); /* add_lab_prefix */
   }
   if(show==4) { /* create labels from hilight pins without 'i' prefix */
     tcleval(b1); /* add_lab_no_prefix */
   }
   if(show==1) {
     my_snprintf(cmd, S(cmd), "set tctx::retval [ read_data_nonewline %s ]", filetmp2);
     tcleval(cmd);
     tcleval("viewdata $tctx::retval");
   }
 } else { /* show == 3 */
   tclsetvar("filetmp",filetmp1);
   if(system(cmd3)==-1) {  /* sort_labels.awk filetmp1 (writes changes into filetmp1) */
     fprintf(errfp, "print_hilight_net(): error executing cmd3\n");
   }
   my_snprintf(cmd, S(cmd), "set tctx::retval [ read_data_nonewline %s ]", filetmp1);
   tcleval(cmd);
   tcleval("viewdata $tctx::retval");
 }
 if(show==0)  {
   tcleval(a); /* create_pins */
 }
 if(debug_var == 0 ) {
   xunlink(filetmp2);
   xunlink(filetmp1);
 }
 /* 20170323 this delete_netlist_structs is necessary, without it segfaults when going back (ctrl-e)  */
 /* from a schematic after placing pins (ctrl-j) and changing some pin direction (ipin -->iopin) */
 xctx->prep_hi_structs=0;
 xctx->prep_net_structs=0;

 my_free(_ALLOC_ID_, &filetmp1);
 my_free(_ALLOC_ID_, &filetmp2);
}

void list_hilights(int all)
{
 int i, first = 1;
 Hilight_hashentry *entry;
 Node_hashentry *node_entry;

 Tcl_ResetResult(interp);
 prepare_netlist_structs(1); /* use full prepare_netlist_structs(1)  to recognize pin direction */
                             /* when creating pins from hilight nets 20171221 */
 if(all) {
   for(i=0;i<HASHSIZE; ++i) {
     entry=xctx->hilight_table[i];
     for( entry=xctx->hilight_table[i]; entry; entry = entry->next) {
       if(all == 1 &&  entry->token[0] == ' ') continue;
       if(all == 2 &&  entry->token[0] != ' ') continue;
       Tcl_AppendResult(interp,  entry->path, "  ",
          entry->token, "  ", my_itoa(entry->value), "\n", NULL);
     }
   }
 } else
 for(i=0;i<HASHSIZE; ++i) {
   entry=xctx->hilight_table[i];
   while(entry) {
     node_entry = bus_node_hash_lookup(entry->token, "", XLOOKUP, 0, "", "", "", "");
     if(node_entry  && (node_entry->d.port == 0 || !strcmp(xctx->sch_path[xctx->currsch], ".") )) {
       if(!first) Tcl_AppendResult(interp, " ", NULL);
       Tcl_AppendResult(interp,  entry->path + 1,
          entry->token[0] == '#' ? entry->token + 1 : entry->token, NULL);
       first = 0;
     }
     entry = entry ->next;
   }
 }
}
