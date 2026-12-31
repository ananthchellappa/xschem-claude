/* File: spice_netlist.c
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

static Str_hashtable model_table = {NULL, 0}; /* safe even with multiple schematics */

/* issue 2405 (R449): the blocks a placement netlists from; defined beside veriloga_block_ask() */
static void veriloga_use_begin(void);
static int veriloga_use_end(void);
static void veriloga_use_drop(void);
static int veriloga_use_again(void);
static int veriloga_use_mark(const char *name);
static void veriloga_cell_mark(int inst);
static void veriloga_empty_say(void);
static void veriloga_empty_one(const char *name);
static void veriloga_calls_free(void);
static int veriloga_calls_own(const char *name);

static const char *hier_psprint_mtime(const char *file_name)
{
  static char date[200];
  struct stat time_buf;
  struct tm *tm;
  my_strncpy(date, "xxxxxxxx_xxxxxx", S(date));
  if(!stat(file_name , &time_buf)) {
    tm=localtime(&(time_buf.st_mtime) );
    strftime(date, sizeof(date), "%Y%m%d_%H%M%S", tm);
  }
  dbg(1, "hier_psprint_mtime(): file_name=%s, date=%s\n", file_name, date);
  return date;
}

/* --------------------------------------------------------------------------
 * ⚠ THE ISSUE NUMBERS IN THIS FILE'S HIERARCHICAL-PDF COMMENTS ARE THE `op-wcard`
 * BRANCH'S NUMBERING, NOT THIS TREE'S.  DO NOT FOLLOW ONE INTO doc/claude/issues/.
 *
 * This code was ported to `fluid-editing` on 2026-09-24 from a finished batch on the
 * `op-wcard` branch. That batch's directory (doc/claude/hier_pdf_links_batch/) and its
 * eighteen issue files stayed there and are NOT in this clone -- deliberately, because
 * EVERY number they use, 1333 through 1360, is already taken HERE by a completely
 * unrelated defect: 1333 here is an op-dump reader with no caller, 1342 a simcaps
 * count, 1350 an annotation-order dump. A reader who follows one of these numbers into
 * this tree's doc/claude/issues/ will find a real file about something else entirely.
 * Read the real ones on the branch that has them:
 *     git -C <an op-wcard clone> show op-wcard:doc/claude/issues/1334-*.md
 *     git -C <an op-wcard clone> show \
 *         op-wcard:doc/claude/hier_pdf_links_batch/DECISIONS.md
 * Nothing has been renumbered, on purpose: the eighteen colliding files are committed
 * in both trees and cited from source comments and commit messages in both. Who moves,
 * if anyone, is the USER'S ruling -- carried as issue 1400 in this tree and issue 1347
 * on op-wcard, both still open.
 * ------------------------------------------------------------------------ */
/* ---------------------------------------------------------------------------
 * ISSUE 1334, THE PAGE-DESTINATION NAME SET.  Item H1b of
 * the op-wcard branch's doc/claude/hier_pdf_links_batch/, ruling DD-6.
 *
 * psprint.c's pdfmark emitter writes a `/Dest /<name> /Subtype /Link` annotation
 * for every subcircuit/primitive instance it draws, and until this set existed it
 * had no way to know whether the export would contain a page of that name. When it
 * does not, the click is a silent no-op: Ghostscript neither warns nor drops the
 * annotation, so to a reviewer the document simply reads as broken.
 *
 * TWO EARLIER ATTEMPTS ASKED THE WRONG QUESTION AND WERE BOTH REFUTED. They asked
 * "would this cell pass hier_psprint()'s page filter?" and re-derived the filter
 * (type / noprint_libs / default_schematic) from the instance's BASE symbol -- but
 * get_additional_symbols() (actions.c:5451) MINTS a separate symbol for every
 * instance-level `schematic=` override and deletes its default_schematic
 * (actions.c:5583-5587), and it is the MINTED symbol the loop below pages. Reading
 * one object and vetting the other fails in both directions, and it deleted LIVE
 * links from shipped files (xschem_library/examples/tb_test_evaluated_param.sch
 * went 2 live links -> 0 while still printing both its pages).
 *
 * SO DO NOT ASK THAT QUESTION. Ask the one that is true by construction:
 *
 *     emit a link only if this export really does contain a page whose
 *     destination name equals this link's destination name.
 *
 * Both names are minted by the SAME call, get_cell_w_ext(sanitize(...)):
 * psprint.c:1657 for the page anchor, psprint.c's pdfmark block for the link. So
 * the walk is run once in a collect-only mode (`what & 4`) that takes every branch
 * the print pass takes -- same noprint_libs filter, same subckt_table dedup, same
 * load_schematic() -- but records the anchor name instead of drawing the page. The
 * printer then does a hash lookup. Nothing reasons about WHY a page is absent, so
 * there is no second copy of the filter to drift out of agreement and no
 * base-vs-minted ambiguity left to get wrong.
 *
 * The set is deliberately keyed on exactly what the PDF keys on: a /Dest name is a
 * flat basename, so two cells of the same name in different libraries share one
 * destination. If any of them gets a page, the link DOES navigate, and keeping it
 * is correct -- the lookup can therefore never suppress a link that works.
 *
 * The cost is one extra hierarchy walk per hierarchical print (the pages are not
 * drawn; the schematics are loaded). Measured in receipts/H1b.md.
 *
 * pspage_set_valid is 0 for every caller that is not a hierarchical print, and
 * hier_psprint_dest_exists() then answers "yes" so single-page `xschem print`
 * (ps_draw(7,...), which emits no pdfmarks at all) and any future caller keep
 * today's behaviour rather than silently losing every link. */
static Str_hashtable pspage_table = {NULL, 0};
static int pspage_set_valid = 0;
/* how many distinct pages this export will contain. Item H6 needs it: a hierarchical print
 * of a schematic with no printable children is a ONE-PAGE document, and a Back button on a
 * one-page document is ink with nowhere to go. Counted here rather than by walking the hash,
 * because XINSERT_NOREPLACE already tells us whether the insert was new. */
static int pspage_count = 0;

/* ---------------------------------------------------------------------------
 * RULE-1 / ISSUE 1338, THE SCOPED HIGHLIGHT.  Item H4 of
 * the op-wcard branch's doc/claude/hier_pdf_links_batch/.  The USER RULED, 2026-09-10, verbatim:
 *
 *     "Only a symbol for a non-PDK cell that has real hierarchy (worth
 *      descending into) should have the clickable link highlight in the PDF"
 *
 * Item H3 shipped the border invisible (`ps_link_border 0`) pending exactly that
 * ruling, so this is the first change in the batch that deliberately alters what
 * a user's export looks like. Mechanically:
 *
 *     advertise a link iff its TARGET page itself contains at least one
 *     instance that also gets a page, AND the target is not in an excluded
 *     (PDK) library.
 *
 * ⚠ THE HIGHLIGHT IS SCOPED; THE LINK IS NOT. Removing the unadvertised links
 * would recreate issue 1335 (a page nothing links to) and break H1b's invariant
 * that a link exists iff a page of that name does -- the control every item in
 * this batch has been judged on. A leaf page stays clickable; it is simply not
 * advertised. Rows S82/S85 of tests/headless/test_hier_pdf_links_1333.tcl
 * assert the link set and page set are untouched.
 *
 * WHY IT LIVES HERE AND NOT IN psprint.c. Condition A is a question about the
 * DOCUMENT -- "does the target page have a paged child?" -- and the only thing
 * that knows the document is the walk that builds it. The `what & 4` collect
 * pass (issue 1334, above) already visits every page exactly once; while it is
 * standing on a page it also records one edge per instance that could carry a
 * link. Once the walk is done and the page set is complete, the edges are
 * resolved in one pass: a page is hierarchical iff one of its edges names a
 * page. NO THIRD WALK, and no second copy of any filter (DD-2): the edge's
 * child name is minted by hier_psprint_inst_dest() below, which is the SAME
 * function psprint.c's emitter calls to mint the /Dest it writes. If the two
 * ever disagreed the emitter would link one cell and the scope would reason
 * about another, which is the base-vs-minted confusion that refuted H1 and H1-2
 * (ruling DD-6). One function, two callers, so they cannot drift.
 *
 * ALIASING, STATED RATHER THAN LEFT IMPLICIT. Every table here is keyed on the
 * flat /Dest basename, because that is what a PDF destination IS -- two
 * same-named cells from different libraries share one destination. In practice
 * one destination gets exactly one page (the `subckt_table` dedup in the loop
 * below), so the question is nearly academic; where it is not, the union is
 * taken across homonyms and it is taken SEPARATELY for the two halves. A page
 * that is hierarchical under either name is worth descending into, and a
 * destination reachable under a non-excluded name is advertised. Both are the
 * permissive direction, i.e. the direction that shows a reviewer a box rather
 * than hiding one; nothing here can suppress a link, only its border.
 *
 * THE LIBRARY TEST is matched against the target page's SCHEMATIC path, not its
 * symbol path -- a page is a schematic, and this way the top page and every
 * child are tested identically with no special case. A `noprint_libs`-style
 * library pattern (`/sky130_fd_pr/`) matches either path; a pattern anchored on
 * `\.sym$` would not, and that is the one behavioural difference from
 * `noprint_libs` a reader has to know. Default list and the reasoning for it:
 * src/xschem.tcl, beside `set_ne ps_link_border`. */
static Str_hashtable psedge_table = {NULL, 0}; /* "<parent dest>\n<child dest>" */
static Str_hashtable pshier_table = {NULL, 0}; /* dests that qualify for the highlight */

/* ---------------------------------------------------------------------------
 * ITEM H6 -- THE PARENT MAP, AND WHY IT IS NOT A NEW WALK.  The user asked for
 * this twice and until now it did not exist:
 *
 *     "How difficult to add references on a child cell to have links to parent
 *      schematics?" ... "did we succeed in putting Back buttons? I know Alt-Left
 *      is a back button, but a clickable button means user can keep one hand on
 *      the mouse"
 *
 * Every link this feature wrote was one-way, symbol -> child. psprint.c now draws
 * a navigation strip on every page: a Back button (a PDF named action, which is
 * the viewer's own history Back) and a list of the sheets that instantiate this
 * cell. The list is a LIST because a cell instantiated in five places has five
 * parents -- on sky130_tests_ase/tb_bandgap, `not` is instantiated in `bandgap`
 * AND in `bandgap_opamp`, and a design that assumed one parent gets that wrong.
 *
 * THE RELATION IS ALREADY COMPUTED. psedge_table above holds one edge per
 * instance per page, recorded by item H4 to answer "does this page have paged
 * children?" -- condition A of RULE-1. Read the other way round, the SAME edge
 * set IS the parent map, so this item adds no walk, no load and no second copy of
 * hier_psprint_inst_dest()'s rule (DD-2). It resolves both directions in the one
 * pass that already existed.
 *
 * ⚠ ONE THING HAD TO MOVE, AND IT IS THE ONLY BEHAVIOURAL RISK IN THIS FILE.
 * Item H4 skipped recording edges AT ALL for a page in an excluded (PDK) library,
 * because condition B needs no edges and the library test then costs one Tcl call
 * per page instead of one per edge. That is right for the HIGHLIGHT and wrong for
 * the PARENT MAP: a child instantiated only by an excluded page would lose the
 * reference to the page that really contains it, which is a structural fact, not
 * an advertisement. So the edge is now always recorded and the exclusion travels
 * in the entry's VALUE ("x"), which hier_psprint_resolve_hier() reads for
 * condition A and the parent map ignores. The Tcl call stays once per page.
 * Suite rows S81a-S81e are the fence on condition A being unchanged by this. */
static Str_hashtable psparent_table = {NULL, 0}; /* child dest -> "\n"-joined parents */

/* `ps_hier_nav`: 0 = no strip, 1 = Back button only, 2 = parent references only,
 * 3 = both.  THE SHIPPED DEFAULT IS 0 -- the user ruled on 2026-09-24 that this
 * branch takes the export FIX with the new visible navigation OFF, because its
 * presentation is unratified. The long note beside `set_ne ps_hier_nav none` in
 * src/xschem.tcl is the record; do not flip either of them alone.
 * Read ONCE PER EXPORT beside ps_link_border, never once per page or per link
 * (issue 1346). */
static int psnav_mode = 0;

/* 0 = no border on any link, 1 = the ruling, 2 = a border on every link.
 * READ ONCE PER EXPORT, in hier_psprint() below, NOT once per link -- issue 1346
 * records that H3's two preferences are read from Tcl once per annotation
 * (313 Tcl round trips on 0_examples_top) and this item was told not to make
 * that worse. It does not: it makes it better by one, because the border string
 * psprint.c used to build with tclgetboolvar() per link now comes from
 * hier_psprint_link_border() with no Tcl at all. `ps_link_bbox` is still read
 * per link; that is 1346's, not this item's, and it is untouched here. */
static int pslink_border_mode = 1;

/* Does `path` match any regexp in $ps_link_noborder_libs?  Deliberately the same
 * shape as check_lib() (netlist.c:616-640) -- same llength/lindex/regexp idiom,
 * so a user who knows noprint_libs knows this one. It is NOT check_lib(8, ...)
 * because ruling DD-1 does not let this batch touch netlist.c: the batch's whole
 * value is that it cherry-picks onto `fluid-editing` without a source conflict.
 * If this outlives the batch it belongs in check_lib() as another bit.
 * Called once per PAGE, not once per link. */
static int ps_link_lib_excluded(const char *path)
{
  int range, i, found = 0;
  char str[PATH_MAX + 512];
  if(!path || !path[0]) return 0;
  /* guarded: psprint.c and xschem.tcl are two files, and an emitter that landed
   * without the `set_ne` line must not raise a Tcl error per page. */
  tcleval("if {[info exists ps_link_noborder_libs]} {llength $ps_link_noborder_libs} else {expr {0}}");
  range = atoi(tclresult());
  for(i = 0; i < range; ++i) {
    my_snprintf(str, S(str), "lindex $ps_link_noborder_libs %d", i);
    tcleval(str);
    my_snprintf(str, S(str), "regexp {%s} {%s}", tclresult(), path);
    tcleval(str);
    if(tclresult()[0] == '1') found = 1;
  }
  dbg(1, "ps_link_lib_excluded(): %s -> %d\n", path, found);
  return found;
}

/* THE ONE PLACE A LINK'S DESTINATION NAME IS MINTED.  Returns the /Dest name the
 * pdfmark emitter would write for instance `n`, or NULL if that instance can
 * carry no link at all. psprint.c's ps_link_pdfmark() calls it to build the
 * annotation it writes; hier_psprint_record_dest() below calls it to build the
 * parent->child edges condition A is resolved from. Two callers, one rule --
 * ruling DD-2, and the reason H4 could not simply re-ask "is this cell
 * hierarchical?" at the emitter.
 *
 * The three tests are H1a's and H1b's, unchanged and in their order:
 *   - `type` guarded, because a symbol with no `type=` attribute used to
 *     segfault the whole export (issue 1333);
 *   - subcircuit OR primitive, because hier_psprint() pages both (issue 1335);
 *   - the file resolved from the INSTANCE via get_sch_from_sym(..., n, ...),
 *     because get_additional_symbols() mints a separate symbol for every
 *     instance-level `schematic=` override and it is the MINTED symbol that gets
 *     paged. Passing -1 here asks the base symbol, which is exactly the
 *     base-vs-minted confusion that refuted H1 and H1-2 (DD-6) -- and now it
 *     would ALSO mis-scope the highlight. Suite row S84.
 * INST_UNBOUND is checked first: ps_draw_symbol() returns on it long before the
 * emitter, but the collect pass walks every instance and xctx->sym[-1] is a
 * read off the front of the array (issue 0498's shape). */
const char *hier_psprint_inst_dest(int n)
{
  static char dest[PATH_MAX];
  char fname[PATH_MAX];
  const char *type;

  if(n < 0 || n >= xctx->instances) return NULL;
  if(INST_UNBOUND(n)) return NULL;
  type = xctx->sym[xctx->inst[n].ptr].type;
  if(!type) return NULL;                                                /* issue 1333 */
  if(strcmp(type, "subcircuit") && strcmp(type, "primitive")) return NULL; /* issue 1335 */
  get_sch_from_sym(fname, xctx->inst[n].ptr + xctx->sym, n, 0);
  my_strncpy(dest, get_cell_w_ext(sanitize(fname), 0), S(dest));
  return dest;
}

/* Record the destination name ps_draw(2, ...) mints for the page now loaded.
 * MUST use the same expression as psprint.c's /DEST anchor, or the set will not
 * match what the emitter looks up.
 *
 * ALSO records this page's outgoing edges (RULE-1, condition A). The page's own
 * instances are loaded right now -- this is the only moment in the whole export
 * at which they are -- so the edges cost no extra load and no extra walk. They
 * cannot be RESOLVED yet: page 1's children are paged later, so membership of
 * the destination set is only decidable once the walk has finished. That is what
 * hier_psprint_resolve_hier() does.
 *
 * A page in an excluded library records NO edges, which is condition B: no
 * edges, no hierarchy, no highlight. Doing it here rather than at resolution
 * time means the library test runs once per page (a handful of Tcl calls)
 * instead of once per edge. */
static void hier_psprint_record_dest(void)
{
  char dest[PATH_MAX];
  int i, excl;
  my_strncpy(dest, get_cell_w_ext(sanitize(xctx->current_name), 0), S(dest));
  dbg(1, "hier_psprint_record_dest(): |%s|\n", dest);
  if(str_hash_lookup(&pspage_table, dest, "", XINSERT_NOREPLACE) == NULL) ++pspage_count;
  excl = ps_link_lib_excluded(xctx->sch[xctx->currsch]);         /* RULE-1 condition B */
  for(i = 0; i < xctx->instances; ++i) {
    const char *child = hier_psprint_inst_dest(i);
    if(child && child[0]) {
      char edge[PATH_MAX * 2];
      my_snprintf(edge, S(edge), "%s\n%s", dest, child);
      /* ITEM H6: the edge is recorded either way and the exclusion rides in the value.
       * Condition A skips an "x" edge, so the highlight is exactly what H4 shipped; the
       * parent map reads them all, because "which sheet contains this cell" is a fact
       * about the document and not an advertisement. */
      str_hash_lookup(&psedge_table, edge, excl ? "x" : "", XINSERT_NOREPLACE);
    }
  }
}

static int ps_edge_cmp(const void *a, const void *b)
{
  return strcmp(*(char * const *)a, *(char * const *)b);
}

/* Resolve the edges once the destination set is complete. TWO answers out of ONE
 * pass over the edges item H4 already records:
 *   condition A (the highlight) -- a page is worth descending into iff at least one
 *     of its own instances also gets a page. An "x" edge (a page in an excluded
 *     library, item H6's note above) does not count, which is exactly H4's rule.
 *   the PARENT MAP (item H6) -- the same edges read backwards, child -> parents.
 * Runs once per export, over a few hundred edges.
 *
 * The parent lists are SORTED, and that is not cosmetic: hash iteration order is
 * arbitrary, and an arbitrary order would put a different name first in the printed
 * strip depending on where a cell happened to land in the table. It also makes the
 * export reproducible, which is what every byte-comparison control in this batch
 * rests on. */
static void hier_psprint_resolve_hier(void)
{
  int b, i, n = 0;
  char **arr = NULL;
  char cur[PATH_MAX];
  char *val = NULL;

  str_hash_free(&pshier_table);
  str_hash_init(&pshier_table, HASHSIZE);
  str_hash_free(&psparent_table);
  str_hash_init(&psparent_table, HASHSIZE);
  for(b = 0; b < psedge_table.size; ++b) {
    Str_hashentry *e;
    for(e = psedge_table.table[b]; e; e = e->next) {
      const char *sep = strchr(e->token, '\n');
      if(!sep) continue;
      if(!(e->value && e->value[0] == 'x') &&
         str_hash_lookup(&pspage_table, sep + 1, "", XLOOKUP)) {
        char parent[PATH_MAX];
        size_t len = (size_t)(sep - e->token);
        if(len >= sizeof(parent)) len = sizeof(parent) - 1;
        memcpy(parent, e->token, len);
        parent[len] = '\0';
        dbg(1, "hier_psprint_resolve_hier(): |%s| is hierarchical\n", parent);
        str_hash_lookup(&pshier_table, parent, "", XINSERT_NOREPLACE);
      }
      ++n;
    }
  }
  if(n <= 0) return;
  arr = my_malloc(_ALLOC_ID_, sizeof(char *) * (size_t)n);
  i = 0;
  for(b = 0; b < psedge_table.size; ++b) {
    Str_hashentry *e;
    for(e = psedge_table.table[b]; e; e = e->next) {
      const char *sep = strchr(e->token, '\n');
      char parent[PATH_MAX], inv[PATH_MAX * 2];
      size_t len;
      if(!sep || i >= n) continue;
      len = (size_t)(sep - e->token);
      if(len >= sizeof(parent)) len = sizeof(parent) - 1;
      memcpy(parent, e->token, len);
      parent[len] = '\0';
      my_snprintf(inv, S(inv), "%s\n%s", sep + 1, parent); /* child \n parent */
      arr[i] = NULL;
      my_strdup(_ALLOC_ID_, &arr[i], inv);
      ++i;
    }
  }
  n = i;
  qsort(arr, (size_t)n, sizeof(char *), ps_edge_cmp);
  cur[0] = '\0';
  for(i = 0; i < n; ++i) {
    char *sep = arr[i] ? strchr(arr[i], '\n') : NULL;
    if(!sep) continue;
    *sep = '\0';
    if(strcmp(arr[i], cur)) {
      if(cur[0]) str_hash_lookup(&psparent_table, cur, val ? val : "", XINSERT);
      my_free(_ALLOC_ID_, &val);
      my_strncpy(cur, arr[i], S(cur));
    }
    if(val) my_strcat(_ALLOC_ID_, &val, "\n");
    my_strcat(_ALLOC_ID_, &val, sep + 1);
  }
  if(cur[0]) str_hash_lookup(&psparent_table, cur, val ? val : "", XINSERT);
  my_free(_ALLOC_ID_, &val);
  for(i = 0; i < n; ++i) my_free(_ALLOC_ID_, &arr[i]);
  my_free(_ALLOC_ID_, &arr);
}

/* ITEM H6. The sheets that instantiate the page whose destination name is `dest`,
 * newline separated and sorted, or NULL when there are none -- which is what the TOP
 * page of every export gets, and why it shows no `Up:` line. NULL for any caller that
 * is not a hierarchical print, so a single-page `xschem print` is untouched. */
const char *hier_psprint_page_parents(const char *dest)
{
  Str_hashentry *e;
  if(!pspage_set_valid || !dest || !dest[0]) return NULL;
  e = str_hash_lookup(&psparent_table, dest, "", XLOOKUP);
  if(!e || !e->value || !e->value[0]) return NULL;
  return e->value;
}

/* `ps_hier_nav`: none | back | up | both, with the boolean spellings accepted at the
 * two ends. THE SHIPPED DEFAULT IS `none` (src/xschem.tcl) -- the user's 2026-09-24
 * ruling, because the strip's presentation is unratified.
 *
 * ⚠ UNSET AND UNRECOGNISED ARE NOT THE SAME ANSWER, deliberately:
 *   - UNSET or EMPTY -> `none`. Nobody asked for the strip, so nothing new appears on
 *     an exported page. This is the only route by which the shipped default could be
 *     bypassed (an xschemrc doing `unset ps_hier_nav` after xschem.tcl's set_ne), and
 *     it must land on the same answer the set_ne does or "off by default" is not true.
 *     Row N24.
 *   - UNRECOGNISED (`sideways`, a typo) -> `both`. Here the user DID ask for the strip
 *     and mistyped which half, so silently deleting the navigation would hide their own
 *     request from them (H4's row S91, same rule). Row N14.
 * Read ONCE PER EXPORT (issue 1346). */
static void hier_psprint_read_nav_mode(void)
{
  const char *m = tclgetvar("ps_hier_nav");
  if(!m || !m[0]) psnav_mode = 0;
  else if(!strcmp(m, "none") || !strcmp(m, "0") || !strcmp(m, "no") ||
          !strcmp(m, "off")  || !strcmp(m, "false")) psnav_mode = 0;
  else if(!strcmp(m, "back")) psnav_mode = 1;
  else if(!strcmp(m, "up"))   psnav_mode = 2;
  else psnav_mode = 3;
  dbg(1, "hier_psprint_read_nav_mode(): |%s| -> %d\n", m ? m : "(unset)", psnav_mode);
}

/* 0 unless a hierarchical print owns a destination set: the SAME gate the /Link
 * emitter uses, so `xschem print` and every non-hierarchical caller keep exactly
 * today's output.
 *
 * ⚠ AND 0 ON A ONE-PAGE EXPORT, WHICH IS TWO THIRDS OF THE SHIPPED TREE. `xschem
 * hier_psprint` on a schematic with no printable children produces ONE page: there is
 * nothing to go back to, nothing above it, and a Back button there is ink that can never
 * do anything. Measured over 321 sheets: 216 of them are single-page, so without this the
 * feature would have put a dead button on two thirds of every export anyone runs -- and
 * the FIRST version of this item shipped exactly that, with 23 rows passing, because every
 * fixture in the suite was hierarchical. Row N23. It also means a one-page export stays
 * byte-identical to the pre-H6 binary. */
int hier_psprint_nav_mode(void)
{
  return (pspage_set_valid && pspage_count > 1) ? psnav_mode : 0;
}

/* `ps_link_border`: THREE states, not two, and the spelling is argued in
 * the op-wcard branch's doc/claude/hier_pdf_links_batch/receipts/H4.md.
 *   none / 0  -- no border on any link. H3's shipped default, and the way back.
 *   hier      -- the ruling. THE NEW DEFAULT.
 *   all  / 1  -- a border on every link. H3's `ps_link_border 1`, byte for byte.
 * `0` and `1` still parse, so an xschemrc written against H3 keeps meaning what
 * it meant. Anything unrecognised takes the default rather than silently
 * disabling the feature. Read ONCE PER EXPORT (issue 1346). */
static void hier_psprint_read_border_mode(void)
{
  const char *m = tclgetvar("ps_link_border");
  if(!m || !m[0]) pslink_border_mode = 1;
  else if(!strcmp(m, "none") || !strcmp(m, "0") || !strcmp(m, "no") ||
          !strcmp(m, "off")  || !strcmp(m, "false")) pslink_border_mode = 0;
  else if(!strcmp(m, "all")  || !strcmp(m, "1") || !strcmp(m, "yes") ||
          !strcmp(m, "on")   || !strcmp(m, "true"))  pslink_border_mode = 2;
  else pslink_border_mode = 1;
  dbg(1, "hier_psprint_read_border_mode(): |%s| -> %d\n", m ? m : "(unset)", pslink_border_mode);
}

/* The /Border (and /C) keys psprint.c's ONE pdfmark fprintf writes for a link to
 * `dest`. No Tcl, no computation: the scope decision was made once per export by
 * the collect pass, and this is a hash lookup.
 *
 * `all` deliberately ignores the library list. It is the escape hatch -- "give me
 * H3's behaviour" -- not a second scope, and a hatch that quietly applied half a
 * filter would not be one. Suite row S87.
 *
 * With no valid destination set (no hierarchical export owns one) the `hier` mode
 * cannot know what the document contains, so it answers "not advertised": the
 * conservative direction, and exactly H3's shipped output. */
const char *hier_psprint_link_border(const char *dest)
{
  if(pslink_border_mode == 2) return "/Border [0 0 1] /C [0 0 1] ";
  if(pslink_border_mode == 1 && pspage_set_valid && dest && dest[0] &&
     str_hash_lookup(&pshier_table, dest, "", XLOOKUP) != NULL) {
    return "/Border [0 0 1] /C [0 0 1] ";
  }
  return "/Border [0 0 0] ";
}

/* The only question psprint.c's pdfmark emitter asks. */
int hier_psprint_dest_exists(const char *dest)
{
  if(!pspage_set_valid) return 1; /* no walk owns a set: today's behaviour */
  if(!dest || !dest[0]) return 0;
  return str_hash_lookup(&pspage_table, dest, "", XLOOKUP) != NULL;
}

/* issue 1916: what the walk owes the window beyond the sheet (the block above hier_win_keep()) */
static void *hier_win_keep(void);
static void hier_win_back(void *kept, int redraw);

/* A gesture is under way in the window: a move, a copy, a placement, a drawing, a selection
 * box or a zoom box (a pan, a merge, a grab of the screen: whatever sets a bit of
 * xctx->ui_state that is not named below).
 * A walk that reads the sheet back ends such a gesture, as it always did: the objects the
 * gesture holds are selected ones, and a selection parked around the walk would come back
 * with the gesture's bits on a sheet that was cleared and read again, where the object that
 * rode the pointer is an ordinary object of the sheet.
 *
 * NO GESTURE, the window is idle for a walk and everything is kept:
 *  - SELECTION;
 *  - MENUSTART alone, a menu command that waits for its first click (the block above
 *    netlist_sel_keep() says why);
 *  - NET_HILIGHT, NET_UNHILIGHT and DESEL_MODE (the second repair pass): the net highlight
 *    and unhighlight modes and the mode that deselects one object at a time wait for clicks
 *    until Esc. Nothing rides the pointer and no rubber band is up; the mode's bit is in
 *    xctx->ui_state after the walk as before it (hier_sel_unpark() puts the word back,
 *    netlist_sel_back() adds SELECTION to the word the window holds), so the mode still
 *    waits for its click.
 * The COMPLEMENT form is meant: a bit nobody listed here stays a gesture, which is what the
 * list, the print and the netlisters did with it before issues 1916 and 1923 (nothing
 * parked). One function for the three of them. */
static int hier_gesture_under_way(void)
{
  return (xctx->ui_state &
          ~(SELECTION | MENUSTART | NET_HILIGHT | NET_UNHILIGHT | DESEL_MODE)) != 0;
}

/*
 * what:
 * 1 : ps/pdf print
 * 2 : list hierarchy
 * 4 : collect the page destination names a `what & 1` run would emit (H1b, above).
 *     Draws nothing and writes no file; takes the print pass's noprint_libs filter.
 *
 * issue 1916: the print and the list (`what & 3`) leave the window as they found it: the view,
 * the selection, current_dirname and the colours of the Netlist and Simulate buttons come back
 * with the sheet (hier_win_keep(), hier_win_back()). The list draws nothing; the print draws
 * every page's sheet on the window, as it always did, and the user's sheet once at the end.
 *
 * NOT WHILE A GESTURE IS UNDER WAY (the repairs after the review pass;
 * hier_gesture_under_way()): then nothing is kept and nothing is given back, and the list and
 * the print do what they did before issue 1916 (the gesture is ended, the selection is off,
 * the view is the last sheet's). netlist_sel_keep() has the same rule for the netlisters.
 * The net highlight and unhighlight modes and the deselect mode are no gesture: with one of
 * them armed the window is kept as at rest, the mode included.
 */
void hier_psprint(char **res, int what)  /* netlister driver */
{
  int i, save;
  void *win = NULL; /* issue 1916 */
  char *subckt_name;
  char filename[PATH_MAX];
  char *abs_path = NULL;
  struct stat buf;
  Str_hashtable subckt_table = {NULL, 0};
  int save_prev_mod = xctx->prev_set_modify;
  /* issue 1913: load_schematic() with reset_undo 0 zeroes this for every sheet the walk
   * loads; kept, so the next save still asks about a file another writer changed on disk */
  time_t save_mtime = xctx->time_last_modify;
  /* issue 0498: caller's xctx->no_undo, parked while this walk owns the undo slot */
  int undo_saved;

  /* before the collect pass below, whose unselect_all() would take the selection first */
  if((what & 3) && !hier_gesture_under_way()) win = hier_win_keep();
  if(what & 1) {
    /* issue 1334: collect the destination names this export will really emit, BEFORE the
     * first page is drawn -- the links on page 1 point at children paged later, so the set
     * cannot be built as we go.
     *
     * THE SAVE/RESTORE AROUND IT IS LOAD-BEARING AND WAS FOUND BY MEASUREMENT, not by
     * reading, and it is what makes this pass a READ. There is a pre-existing fixed point
     * between the zoom and the instance bounding boxes: symbol_bbox() computes the
     * text-inflated inst[].x1..y2 at the CURRENT zoom, calc_drawing_bbox() unions those, and
     * zoom_full() then derives the next zoom from that union -- so walking the hierarchy once
     * moves the whole system one iteration along and it settles somewhere else. It is not
     * this item's doing: on the UNCHANGED binary, `xschem list_hierarchy` (the same walk)
     * immediately before `xschem hier_psprint` already rescales every page, and `xschem
     * netlist` or `xschem reload` move it too. Measured on greycnt.sch, DD-3's control:
     *   fresh session            14 rects at 61.487 x 35.135 pt   <- DD-3's number
     *   after ONE prior walk     14 rects at 61.452 x 35.116 pt   (and stable thereafter)
     * A pre-pass that left that behind would rescale every hierarchical PDF anyone prints,
     * for a set it only READS. So the zoom (save_restore_zoom, which also carries xrect[0],
     * lw and areax1..areay2) and every instance's cached bounding box are put back exactly.
     * With both restored the control is 61.487 x 35.135 again, to the digit. The underlying
     * fixed-point instability is real and is left for its own issue; it is NOT hidden here,
     * it is fenced -- suite row S13b is the fence. */
    Zoom_info pre_zi;
    double *pre_bb = NULL;
    int *pre_fl = NULL;
    char pre_name[PATH_MAX];
    int pre_n = xctx->instances, bi;
    my_strncpy(pre_name, xctx->current_name, S(pre_name));
    save_restore_zoom(1, &pre_zi);
    if(pre_n > 0) {
      pre_bb = my_malloc(_ALLOC_ID_, sizeof(double) * 8 * (size_t)pre_n);
      pre_fl = my_malloc(_ALLOC_ID_, sizeof(int) * (size_t)pre_n);
      for(bi = 0; bi < pre_n; ++bi) {
        pre_bb[8*bi+0] = xctx->inst[bi].x1;  pre_bb[8*bi+1] = xctx->inst[bi].y1;
        pre_bb[8*bi+2] = xctx->inst[bi].x2;  pre_bb[8*bi+3] = xctx->inst[bi].y2;
        pre_bb[8*bi+4] = xctx->inst[bi].xx1; pre_bb[8*bi+5] = xctx->inst[bi].yy1;
        pre_bb[8*bi+6] = xctx->inst[bi].xx2; pre_bb[8*bi+7] = xctx->inst[bi].yy2;
        pre_fl[bi] = xctx->inst[bi].flags;
      }
    }
    str_hash_free(&pspage_table);
    str_hash_init(&pspage_table, HASHSIZE);
    str_hash_free(&psedge_table);       /* RULE-1 / issue 1338: the H4 scope tables */
    str_hash_init(&psedge_table, HASHSIZE);
    pspage_set_valid = 0;
    pspage_count = 0;                                                  /* ITEM H6 */
    hier_psprint(NULL, 4);   /* the same walk; `what & 1` is clear, so it cannot recurse */
    pspage_set_valid = 1;
    /* RULE-1: the destination set is complete only now, so the edges the collect
     * pass recorded can finally be resolved. Once per export, before the prolog. */
    hier_psprint_resolve_hier();
    hier_psprint_read_border_mode();
    hier_psprint_read_nav_mode();      /* ITEM H6, once per export beside the other */
    save_restore_zoom(0, &pre_zi);
    if(pre_bb) {
      if(xctx->instances == pre_n) for(bi = 0; bi < pre_n; ++bi) {
        xctx->inst[bi].x1  = pre_bb[8*bi+0]; xctx->inst[bi].y1  = pre_bb[8*bi+1];
        xctx->inst[bi].x2  = pre_bb[8*bi+2]; xctx->inst[bi].y2  = pre_bb[8*bi+3];
        xctx->inst[bi].xx1 = pre_bb[8*bi+4]; xctx->inst[bi].yy1 = pre_bb[8*bi+5];
        xctx->inst[bi].xx2 = pre_bb[8*bi+6]; xctx->inst[bi].yy2 = pre_bb[8*bi+7];
        xctx->inst[bi].flags = pre_fl[bi];
      }
      my_free(_ALLOC_ID_, &pre_bb);
      my_free(_ALLOC_ID_, &pre_fl);
    }
    /* the walk's tail rewrites current_name to rel_sym_path(); page 1's title
     * (`ps_page_title`) prints it verbatim, so it is part of the output too. */
    my_strncpy(xctx->current_name, pre_name, S(xctx->current_name));
  }
  save = xctx->do_copy_area;
  xctx->do_copy_area = 0;
  if((what & 1)  && !ps_draw(1, 1, 0)) { /* prolog */
    /* issue 1916: a print given up at the file dialog. The flag zeroed one line above is
     * given back: with it left at 0 no redraw of this window reached the screen any more
     * (draw() copies its pixmap to the window only while the flag is set).
     * The window is drawn once (the repairs after the review pass): the collect pass above
     * drew every lower sheet into the window's pixmap (zoom_full() draws; only the copy to
     * the screen is held back), so the screen still showed the user's sheet and the pixmap
     * the last lower sheet, which the next Expose (the dialog going away, another window
     * moved across) copied onto the screen piece by piece. */
    xctx->do_copy_area = save;
    hier_win_back(win, 1);
    return;
  }
  /* issue 0498: shield this walk's own save/restore pair from a leaked `xschem set no_undo 1`
   * (see undo_shield_push(), netlist.c). UNCONDITIONAL: hier_psprint always descends, so the
   * pop_undo(2, 0) / pop_undo(4, 0) below are always owed. The one early return above this
   * point is before the push, so the tail is the only exit that must drop the shield. */
  undo_saved = undo_shield_push();
  xctx->push_undo();
  str_hash_init(&subckt_table, HASHSIZE);
  zoom_full(0, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
  if(what & 1) ps_draw(2, 1, 0); /* page */
  if(what & 4) hier_psprint_record_dest(); /* issue 1334 */
  if(what & 2) { /* print cellname */
    my_strcat(_ALLOC_ID_, res, hier_psprint_mtime(xctx->sch[xctx->currsch]));
    my_strcat(_ALLOC_ID_, res, "  {");
    my_strcat(_ALLOC_ID_, res, xctx->sch[xctx->currsch]);
    my_strcat(_ALLOC_ID_, res, "}\n");
  }
  dbg(1,"--> %s\n", get_cell(xctx->sch[xctx->currsch], 0) );
  unselect_all(1);
  remove_symbols(); /* ensure all unused symbols purged before descending hierarchy */
  /* reload data without popping undo stack, this populates embedded symbols if any */
  xctx->pop_undo(2, 0);
  /* link_symbols_to_instances(-1); */ /* done in xctx->pop_undo() */
  my_strdup(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], xctx->sch_path[xctx->currsch]);
  my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], "->netlisting");
  xctx->sch_path_hash[xctx->currsch+1] = 0;
  xctx->currsch++;
  subckt_name=NULL;
  get_additional_symbols(1);
  for(i=0;i<xctx->symbols; ++i)
  {
    int flag;
    /* for printing we process also symbols that have *_ignore attribute */
    if(!xctx->sym[i].type || !xctx->sym[i].name || !xctx->sym[i].name[0]) continue; /* can not descend into */
    my_strdup2(_ALLOC_ID_, &abs_path, abs_sym_path(tcl_hook2(xctx->sym[i].name), ""));
    /* `what & 4` is the issue-1334 collect pass and must see exactly what the print
     * pass sees; `xschem list_hierarchy` (what == 2) keeps its own nolist_libs. */
    if(what & 5) flag = check_lib(2, abs_path); /* noprint_libs */
    else flag = check_lib(4, abs_path); /* nolist_libs */
    if(flag && (!strcmp(xctx->sym[i].type, "subcircuit") || !strcmp(xctx->sym[i].type, "primitive")))
    {
      /* xctx->sym can be SCH or SYM, use hash to avoid writing duplicate subckt */
      my_strdup(_ALLOC_ID_, &subckt_name, get_cell(xctx->sym[i].name, 0));
      get_sch_from_sym(filename, xctx->sym + i, -1, 0);
      if (str_hash_lookup(&subckt_table, subckt_name, "", XINSERT_NOREPLACE)==NULL)
      {
        const char *default_schematic;
        /* do not insert symbols with default_schematic attribute set to ignore in hash since these symbols
         * will not be processed by *_block_netlist() */
        default_schematic = get_tok_value(xctx->sym[i].prop_ptr, "default_schematic", 0);
        if(!strcmp(default_schematic, "ignore")) {
          continue;
        }
        if(is_generator(filename) || !stat(filename, &buf)) {
          if(str_hash_lookup(&subckt_table, get_cell_w_ext(filename, 0), "", XINSERT_NOREPLACE)==NULL) {
            /* for printing we go down to bottom regardless of spice_stop attribute */
            dbg(1, "hier_psprint(): loading file: |%s|\n", filename);
            load_schematic(1,filename, 0, 1);
            get_additional_symbols(1);
            /* do a zoom with draw, this is needed to load embedded images into r->extraptr
             *        |
             * issue 1916: the list (`what == 2`) prints no image and draws no sheet */
            zoom_full(what != 2, 0, 1 + 2 * tclgetboolvar("zoom_full_center"), 0.97);
            if(what & 1) ps_draw(2, 1, 0); /* page */
            if(what & 4) hier_psprint_record_dest(); /* issue 1334 */
            if(what & 2) { /* print cellname */
              my_strcat(_ALLOC_ID_, res, hier_psprint_mtime(xctx->sch[xctx->currsch]));
              my_strcat(_ALLOC_ID_, res, "  {");
              my_strcat(_ALLOC_ID_, res, xctx->sch[xctx->currsch]);
              my_strcat(_ALLOC_ID_, res, "}\n");
            }
            dbg(1,"--> %s\n", get_cell(xctx->sch[xctx->currsch], 0) );
          }
        }
      }
    }
  }
  /* can not free additional syms since load_schematic() above may have loaded additional syms */
  /* get_additional_symbols(0); */
  my_free(_ALLOC_ID_, &abs_path);
  str_hash_free(&subckt_table);
  my_free(_ALLOC_ID_, &subckt_name);
  my_free(_ALLOC_ID_, &xctx->sch[xctx->currsch]);
  xctx->currsch--;
  unselect_all(1);
  remove_symbols();
  xctx->pop_undo(4, 0);
  xctx->prev_set_modify = save_prev_mod;
  xctx->time_last_modify = save_mtime; /* issue 1913 */
  my_strncpy(xctx->current_name, rel_sym_path(xctx->sch[xctx->currsch]), S(xctx->current_name));
  undo_shield_pop(undo_saved); /* issue 0498: every exit path, I6 */
  xctx->do_copy_area = save;
  if(what & 1) ps_draw(4, 1, 0); /* trailer */
  if(what & 1) { /* issue 1334: the set belongs to this export only */
    pspage_set_valid = 0;
    str_hash_free(&pspage_table);
    str_hash_free(&psedge_table);       /* RULE-1 / issue 1338 */
    str_hash_free(&pshier_table);
    str_hash_free(&psparent_table);     /* ITEM H6 */
  }
  /* issue 1916: last, after the trailer, which shows the sheet whole once more */
  hier_win_back(win, what & 1);
}

/* ------------------------------------------------------------------------------------------
 * issue 1909 (ASE-L, Find in design): `xschem hier_instances [top]`, the hierarchy as a LIST,
 * read without moving the window.
 *
 * The walk is hier_psprint()'s, the one `xschem list_hierarchy` rides: the walk's own
 * save/restore pair under the undo shield (undo_shield_push(), push_undo(), pop_undo(2, 0),
 * the pseudo level, and the sheet back at the end), get_additional_symbols(1) after every
 * load, and one flat pass over xctx->sym[] that loads each schematic a symbol stands for,
 * once.
 *
 * What differs from that walk, each for a word of the promise "the window is as it was":
 *  - no zoom_full() and no draw: hier_psprint() zooms every sheet it loads, and its zoom is
 *    the user's afterwards (the comment in hier_psprint() on the fixed point says why);
 *  - the SELECTION is parked and put back (hier_sel_park()): unselect_all() is never called
 *    with something selected, because it draws, clears the first-selected object and the pin
 *    selections, zeroes ui_state and removes the user's .selection.sch;
 *  - current_name, current_dirname and time_last_modify are put back as they were:
 *    load_schematic() with reset_undo 0 rewrites the first two and zeroes the third;
 *  - the sheet comes back with pop_undo(2, 0) and the undo pointers are put back by hand,
 *    not with pop_undo(4, 0): the REDO history is kept (the note in hier_instances());
 *  - the colours of the Netlist and Simulate buttons are put back (sim_buttons_keep()).
 *
 * WHERE IT DESCENDS: where a SPICE netlist of the design expands a subcircuit, and nowhere
 * else (hier_instances_expands()). hier_psprint() goes into `primitive` symbols and through
 * spice_stop; a netlist does not, and Find must not name an instance the deck never held.
 * ------------------------------------------------------------------------------------------ */

/* The parked selection: every object's .sel in one fixed order, the population it was read
 * from, the pin selections, and the three words unselect_all() would have destroyed. */
typedef struct {
  int *pop;               /* wires, instances, texts, then per layer rects lines polygons arcs */
  int npop;
  unsigned short *sel;    /* one flag per object, in hier_sel_walk()'s order */
  unsigned char **pin;    /* per instance: its pin_sel array, or NULL */
  int *pin_size;
  int pins;               /* instances the two arrays above were sized for */
  unsigned short **pts;   /* per polygon, in hier_sel_walk()'s order: a copy of its selected_point
                           * array when only SOME of its points were selected, else NULL (issue 1923) */
  int *npts;              /* and the number of points that copy was taken from */
  int polys;              /* polygons the two arrays above were sized for */
  Selected first;
  unsigned int ui_state;
  int pin_active;
} Hier_sel;

static int hier_sel_pop(int *pop)
{
  int c, k = 0;
  pop[k++] = xctx->wires; pop[k++] = xctx->instances; pop[k++] = xctx->texts;
  for(c = 0; c < cadlayers; ++c) {
    pop[k++] = xctx->rects[c]; pop[k++] = xctx->lines[c];
    pop[k++] = xctx->polygons[c]; pop[k++] = xctx->arcs[c];
  }
  return k;
}

/* put 0: read every flag into buf (when given) and clear it. put 1: write them back.
 * A polygon taken whole gets its points back. One of which only some points were selected
 * gets back the points hier_sel_park() copied (pts[], npts[], one entry per polygon in this
 * walk's order; issue 1923), when it still has as many points; with no copy to give (a
 * caller that passes none) it comes back unselected. */
static void hier_sel_walk(unsigned short *buf, int put, unsigned short **pts, const int *npts)
{
  int i, c, j, q = 0;
  size_t k = 0;
  for(i = 0; i < xctx->wires; ++i, ++k) {
    if(put) xctx->wire[i].sel = buf[k];
    else { if(buf) buf[k] = xctx->wire[i].sel; xctx->wire[i].sel = 0; }
  }
  for(i = 0; i < xctx->instances; ++i, ++k) {
    if(put) xctx->inst[i].sel = buf[k];
    else { if(buf) buf[k] = xctx->inst[i].sel; xctx->inst[i].sel = 0; }
  }
  for(i = 0; i < xctx->texts; ++i, ++k) {
    if(put) xctx->text[i].sel = buf[k];
    else { if(buf) buf[k] = xctx->text[i].sel; xctx->text[i].sel = 0; }
  }
  for(c = 0; c < cadlayers; ++c) {
    for(i = 0; i < xctx->rects[c]; ++i, ++k) {
      if(put) xctx->rect[c][i].sel = buf[k];
      else { if(buf) buf[k] = xctx->rect[c][i].sel; xctx->rect[c][i].sel = 0; }
    }
    for(i = 0; i < xctx->lines[c]; ++i, ++k) {
      if(put) xctx->line[c][i].sel = buf[k];
      else { if(buf) buf[k] = xctx->line[c][i].sel; xctx->line[c][i].sel = 0; }
    }
    for(i = 0; i < xctx->polygons[c]; ++i, ++k, ++q) {
      xPoly *p = &xctx->poly[c][i];
      if(put) {
        if(buf[k] && buf[k] != SELECTED && pts && pts[q] && npts[q] == p->points && p->selected_point) {
          p->sel = buf[k];
          for(j = 0; j < p->points; ++j) p->selected_point[j] = pts[q][j];
        } else {
          p->sel = (buf[k] == SELECTED) ? SELECTED : 0;
          if(p->selected_point) for(j = 0; j < p->points; ++j) p->selected_point[j] = p->sel ? 1 : 0;
        }
      } else {
        if(buf) buf[k] = p->sel;
        p->sel = 0;
        if(p->selected_point) for(j = 0; j < p->points; ++j) p->selected_point[j] = 0;
      }
    }
    for(i = 0; i < xctx->arcs[c]; ++i, ++k) {
      if(put) xctx->arc[c][i].sel = buf[k];
      else { if(buf) buf[k] = xctx->arc[c][i].sel; xctx->arc[c][i].sel = 0; }
    }
  }
}

/* Take the selection off the sheet WITHOUT unselect_all(): no draw, no status line, the
 * user's .selection.sch left where it is. After this unselect_all() finds nothing to do. */
static void hier_sel_park(Hier_sel *s)
{
  int i, c, q;
  size_t n;

  s->npop = 3 + 4 * cadlayers;
  s->pop = my_malloc(_ALLOC_ID_, sizeof(int) * (size_t)s->npop);
  hier_sel_pop(s->pop);
  n = (size_t)xctx->wires + (size_t)xctx->instances + (size_t)xctx->texts;
  for(c = 0; c < cadlayers; ++c)
    n += (size_t)xctx->rects[c] + (size_t)xctx->lines[c] + (size_t)xctx->polygons[c] + (size_t)xctx->arcs[c];
  s->sel = n ? my_malloc(_ALLOC_ID_, sizeof(unsigned short) * n) : NULL;
  s->first = xctx->first_sel;
  s->ui_state = xctx->ui_state;
  s->pin_active = xctx->pin_sel_active;
  s->pins = xctx->instances;
  s->pin = NULL;
  s->pin_size = NULL;
  if(xctx->pin_sel_active && xctx->instances > 0) {
    s->pin = my_calloc(_ALLOC_ID_, (size_t)xctx->instances, sizeof(unsigned char *));
    s->pin_size = my_calloc(_ALLOC_ID_, (size_t)xctx->instances, sizeof(int));
    for(i = 0; i < xctx->instances; ++i) {
      /* the array changes owner: the instance gets it back in hier_sel_unpark() */
      s->pin[i] = xctx->inst[i].pin_sel;
      s->pin_size[i] = xctx->inst[i].pin_sel_size;
      xctx->inst[i].pin_sel = NULL;
      xctx->inst[i].pin_sel_size = 0;
    }
  }
  xctx->pin_sel_active = 0;
  /* a polygon of which only some points are selected: the points, before the walk clears them */
  s->polys = 0;
  s->pts = NULL;
  s->npts = NULL;
  for(c = 0; c < cadlayers; ++c) s->polys += xctx->polygons[c];
  q = 0;
  for(c = 0; c < cadlayers; ++c) for(i = 0; i < xctx->polygons[c]; ++i, ++q) {
    xPoly *p = &xctx->poly[c][i];
    if(!p->sel || p->sel == SELECTED || !p->selected_point || p->points <= 0) continue;
    if(!s->pts) {
      s->pts = my_calloc(_ALLOC_ID_, (size_t)s->polys, sizeof(unsigned short *));
      s->npts = my_calloc(_ALLOC_ID_, (size_t)s->polys, sizeof(int));
    }
    s->pts[q] = my_malloc(_ALLOC_ID_, sizeof(unsigned short) * (size_t)p->points);
    memcpy(s->pts[q], p->selected_point, sizeof(unsigned short) * (size_t)p->points);
    s->npts[q] = p->points;
  }
  hier_sel_walk(s->sel, 0, NULL, NULL);
  xctx->lastsel = 0;
  xctx->ui_state &= ~SELECTION;
  xctx->need_reb_sel_arr = 1;
}

static void hier_sel_free(Hier_sel *s)
{
  int i;
  if(s->pin) for(i = 0; i < s->pins; ++i) if(s->pin[i]) my_free(_ALLOC_ID_, &s->pin[i]);
  if(s->pts) for(i = 0; i < s->polys; ++i) if(s->pts[i]) my_free(_ALLOC_ID_, &s->pts[i]);
  if(s->pts) my_free(_ALLOC_ID_, &s->pts);
  if(s->npts) my_free(_ALLOC_ID_, &s->npts);
  if(s->pop) my_free(_ALLOC_ID_, &s->pop);
  if(s->sel) my_free(_ALLOC_ID_, &s->sel);
  if(s->pin) my_free(_ALLOC_ID_, &s->pin);
  if(s->pin_size) my_free(_ALLOC_ID_, &s->pin_size);
}

/* The sheet is back: give it the selection it had, and answer 1. Only when the population
 * is the one the flags were read from. The walk's own restore guarantees that; a caller of
 * `xschem selection_unpark` cannot (the sheet may have been edited or left in between), and
 * then nothing is selected and the answer is 0. */
static int hier_sel_unpark(Hier_sel *s)
{
  int i, same = 1;
  int *now = my_malloc(_ALLOC_ID_, sizeof(int) * (size_t)s->npop);

  hier_sel_pop(now);
  for(i = 0; i < s->npop; ++i) if(now[i] != s->pop[i]) { same = 0; break; }
  hier_sel_walk(NULL, 0, NULL, NULL); /* the memory undo engine brings stale flags back with the sheet */
  if(same) {
    if(s->sel) hier_sel_walk(s->sel, 1, s->pts, s->npts);
    xctx->first_sel = s->first;
    xctx->ui_state = s->ui_state;
    if(s->pin) for(i = 0; i < s->pins; ++i) {
      if(!s->pin[i]) continue;
      if(xctx->inst[i].pin_sel) my_free(_ALLOC_ID_, &xctx->inst[i].pin_sel);
      xctx->inst[i].pin_sel = s->pin[i];
      xctx->inst[i].pin_sel_size = s->pin_size[i];
      s->pin[i] = NULL;
    }
    xctx->pin_sel_active = s->pin_active;
  } else {
    xctx->ui_state = s->ui_state & ~SELECTION;
  }
  xctx->need_reb_sel_arr = 1;
  rebuild_selected_array();
  my_free(_ALLOC_ID_, &now);
  hier_sel_free(s);
  return same;
}

/* ------------------------------------------------------------------------------------------
 * `xschem selection_park` and `xschem selection_unpark` (issue 1909): the parking above, for a
 * caller in Tcl that has to run something that unselects (ASE-L's Find, when it asks the
 * netlist) and owes the user the window as it was. unselect_all() with something selected
 * draws, forgets the first-selected object and the pin selections and removes the user's
 * .selection.sch; with the selection parked it finds nothing to do.
 *
 * The parked selection is a VALUE, not a state of the engine, so nothing is left behind when
 * the caller never comes back:
 *   {<population>} {<object> <flag> ...} {<instance> {<pin flag> ...} ...}
 *   {<first-selected type> <n> <col>} <was anything selected> <pin selections active>
 *   {<polygon> {<point flag> ...} ...}
 * `object` counts in hier_sel_walk()'s order, `polygon` counts the polygons in that order.
 * The last element (issue 1923) holds the polygons of which only some points were selected;
 * a value without it (one taken by a build before) is read as "none".
 * ------------------------------------------------------------------------------------------ */
void selection_park(Tcl_DString *ds)
{
  Hier_sel s;
  int i, j;
  size_t k, n = 0;
  char num[64];

  hier_sel_park(&s);
  Tcl_DStringStartSublist(ds);
  for(i = 0; i < s.npop; ++i) {
    n += (size_t)s.pop[i];
    my_snprintf(num, S(num), "%d", s.pop[i]);
    Tcl_DStringAppendElement(ds, num);
  }
  Tcl_DStringEndSublist(ds);
  Tcl_DStringStartSublist(ds);
  if(s.sel) for(k = 0; k < n; ++k) if(s.sel[k]) {
    my_snprintf(num, S(num), "%lu", (unsigned long)k);
    Tcl_DStringAppendElement(ds, num);
    my_snprintf(num, S(num), "%u", (unsigned int)s.sel[k]);
    Tcl_DStringAppendElement(ds, num);
  }
  Tcl_DStringEndSublist(ds);
  Tcl_DStringStartSublist(ds);
  if(s.pin) for(i = 0; i < s.pins; ++i) {
    if(!s.pin[i] || s.pin_size[i] <= 0) continue;
    my_snprintf(num, S(num), "%d", i);
    Tcl_DStringAppendElement(ds, num);
    Tcl_DStringStartSublist(ds);
    for(j = 0; j < s.pin_size[i]; ++j) Tcl_DStringAppendElement(ds, s.pin[i][j] ? "1" : "0");
    Tcl_DStringEndSublist(ds);
  }
  Tcl_DStringEndSublist(ds);
  Tcl_DStringStartSublist(ds);
  my_snprintf(num, S(num), "%u", (unsigned int)s.first.type);
  Tcl_DStringAppendElement(ds, num);
  my_snprintf(num, S(num), "%d", s.first.n);
  Tcl_DStringAppendElement(ds, num);
  my_snprintf(num, S(num), "%u", s.first.col);
  Tcl_DStringAppendElement(ds, num);
  Tcl_DStringEndSublist(ds);
  Tcl_DStringAppendElement(ds, (s.ui_state & SELECTION) ? "1" : "0");
  Tcl_DStringAppendElement(ds, s.pin_active ? "1" : "0");
  Tcl_DStringStartSublist(ds);
  if(s.pts) for(i = 0; i < s.polys; ++i) {
    if(!s.pts[i] || s.npts[i] <= 0) continue;
    my_snprintf(num, S(num), "%d", i);
    Tcl_DStringAppendElement(ds, num);
    Tcl_DStringStartSublist(ds);
    for(j = 0; j < s.npts[i]; ++j) Tcl_DStringAppendElement(ds, s.pts[i][j] ? "1" : "0");
    Tcl_DStringEndSublist(ds);
  }
  Tcl_DStringEndSublist(ds);
  hier_sel_free(&s);
}

/* 1: the selection is back. 0: the sheet's population is not the one the value was parked
 * from, and nothing is selected. -1: the value does not read as a parked selection, and
 * nothing was changed (the reason is the interpreter's result). */
int selection_unpark(Tcl_Interp *interp, const char *snap)
{
  Hier_sel s;
  int i, j, ok = 1, ret;
  int nparts = 0, npop = 0, nsel = 0, npin = 0, nfirst = 0, nbytes = 0, npts = 0;
  const char **parts = NULL, **pop = NULL, **sel = NULL, **pin = NULL, **first = NULL, **bytes = NULL;
  const char **pts = NULL;
  size_t n = 0;
  long v, f;
  char *end;

  memset(&s, 0, sizeof(s));
  if(Tcl_SplitList(interp, snap, &nparts, &parts) != TCL_OK) return -1;
  if((nparts != 6 && nparts != 7) ||
     Tcl_SplitList(interp, parts[0], &npop, &pop) != TCL_OK ||
     Tcl_SplitList(interp, parts[1], &nsel, &sel) != TCL_OK ||
     Tcl_SplitList(interp, parts[2], &npin, &pin) != TCL_OK ||
     Tcl_SplitList(interp, parts[3], &nfirst, &first) != TCL_OK ||
     (nparts == 7 && Tcl_SplitList(interp, parts[6], &npts, &pts) != TCL_OK) ||
     npop != 3 + 4 * cadlayers || (nsel & 1) || (npin & 1) || (npts & 1) || nfirst != 3) ok = 0;
  if(ok) {
    s.npop = npop;
    s.pop = my_malloc(_ALLOC_ID_, sizeof(int) * (size_t)npop);
    for(i = 0; i < npop; ++i) {
      v = strtol(pop[i], &end, 10);
      if(*end || end == pop[i] || v < 0 || v > INT_MAX) { ok = 0; v = 0; }
      s.pop[i] = (int)v;
      n += (size_t)v;
    }
  }
  if(ok) {
    s.sel = n ? my_calloc(_ALLOC_ID_, n, sizeof(unsigned short)) : NULL;
    for(i = 0; i < nsel; i += 2) {
      v = strtol(sel[i], &end, 10);
      if(*end || end == sel[i] || v < 0 || (size_t)v >= n) { ok = 0; break; }
      f = strtol(sel[i + 1], &end, 10);
      if(*end || end == sel[i + 1] || f < 0 || f > 65535) { ok = 0; break; }
      s.sel[v] = (unsigned short)f;
    }
  }
  if(ok && npin) {
    s.pins = s.pop[1];
    s.pin = my_calloc(_ALLOC_ID_, (size_t)(s.pins > 0 ? s.pins : 1), sizeof(unsigned char *));
    s.pin_size = my_calloc(_ALLOC_ID_, (size_t)(s.pins > 0 ? s.pins : 1), sizeof(int));
    for(i = 0; i < npin && ok; i += 2) {
      v = strtol(pin[i], &end, 10);
      if(*end || end == pin[i] || v < 0 || v >= s.pins || s.pin[v] ||
         Tcl_SplitList(interp, pin[i + 1], &nbytes, &bytes) != TCL_OK) { ok = 0; break; }
      if(nbytes > 0) {
        s.pin[v] = my_calloc(_ALLOC_ID_, (size_t)nbytes, sizeof(unsigned char));
        s.pin_size[v] = nbytes;
        for(j = 0; j < nbytes; ++j) s.pin[v][j] = (unsigned char)(strcmp(bytes[j], "0") ? 1 : 0);
      }
      Tcl_Free((char *)bytes);
      bytes = NULL;
    }
  }
  if(ok && npts) {
    /* the polygons of which only some points were selected (issue 1923) */
    for(i = 0; i < cadlayers; ++i) s.polys += s.pop[3 + 4 * i + 2];
    s.pts = my_calloc(_ALLOC_ID_, (size_t)(s.polys > 0 ? s.polys : 1), sizeof(unsigned short *));
    s.npts = my_calloc(_ALLOC_ID_, (size_t)(s.polys > 0 ? s.polys : 1), sizeof(int));
    for(i = 0; i < npts && ok; i += 2) {
      v = strtol(pts[i], &end, 10);
      if(*end || end == pts[i] || v < 0 || v >= s.polys || s.pts[v] ||
         Tcl_SplitList(interp, pts[i + 1], &nbytes, &bytes) != TCL_OK) { ok = 0; break; }
      if(nbytes > 0) {
        s.pts[v] = my_calloc(_ALLOC_ID_, (size_t)nbytes, sizeof(unsigned short));
        s.npts[v] = nbytes;
        for(j = 0; j < nbytes; ++j) s.pts[v][j] = (unsigned short)(strcmp(bytes[j], "0") ? 1 : 0);
      }
      Tcl_Free((char *)bytes);
      bytes = NULL;
    }
  }
  if(ok) {
    s.first.type = (unsigned short)strtol(first[0], NULL, 10);
    s.first.n = (int)strtol(first[1], NULL, 10);
    s.first.col = (unsigned int)strtol(first[2], NULL, 10);
    /* only the word that says "something is selected": what else the window is doing now
     * is the window's, not the value's */
    s.ui_state = (xctx->ui_state & ~SELECTION) | (strcmp(parts[4], "0") ? SELECTION : 0);
    s.pin_active = strcmp(parts[5], "0") ? 1 : 0;
  }
  if(parts) Tcl_Free((char *)parts);
  if(pop) Tcl_Free((char *)pop);
  if(sel) Tcl_Free((char *)sel);
  if(pin) Tcl_Free((char *)pin);
  if(first) Tcl_Free((char *)first);
  if(pts) Tcl_Free((char *)pts);
  if(!ok) {
    hier_sel_free(&s);
    Tcl_SetResult(interp, "xschem selection_unpark: the value is not one `xschem selection_park` gave", TCL_STATIC);
    return -1;
  }
  ret = hier_sel_unpark(&s);
  return ret;
}

/* The colours of the window's Netlist and Simulate buttons say what the user's last netlist
 * and simulation came to. Every sheet a walk brings back resets them, as an edit does
 * (delete_netlist_structs() ends in set_modify(-2)). A walk that leaves the sheet as it was
 * owes them back: put 0 reads them into kept[2], put 1 writes them and frees kept[].
 * The colour is read from tctx::<window>_netlist and _simulate, which set_modify() and the
 * `netlist` branch of the dispatcher write beside every change of the button; a window
 * whose buttons were never coloured has neither, and is left to the reset (the same grey). */
void sim_buttons_keep(int put, char **kept)
{
  static const char *btn[2] = {"Netlist", "Simulate"};
  static const char *var[2] = {"_netlist", "_simulate"};
  char name[PATH_MAX + 64];
  const char *v;
  int k;

  if(!has_x || !(xctx->top_path[0] == '\0' || strstr(xctx->top_path, ".x") == xctx->top_path)) {
    if(!put) kept[0] = kept[1] = NULL;
    return;
  }
  for(k = 0; k < 2; ++k) {
    my_snprintf(name, S(name), "tctx::%s%s", xctx->current_win_path, var[k]);
    if(!put) {
      kept[k] = NULL;
      v = tclgetvar(name);
      if(v && v[0]) my_strdup(_ALLOC_ID_, &kept[k], v);
    } else if(kept[k]) {
      tclvareval("catch {", xctx->top_path, ".menubar entryconfigure ", btn[k], " -background {", kept[k], "}}", NULL);
      tclsetvar(name, kept[k]);
      my_free(_ALLOC_ID_, &kept[k]);
    }
  }
}

/* ------------------------------------------------------------------------------------------
 * issue 1916: what a walk that loads sheets and comes back owes the window it ran in, beyond
 * the sheet itself (the walk's own push_undo() and pop_undo() pair gives that back):
 *  - the view. hier_psprint() zooms every sheet it loads to its full extent, and the sheet it
 *    started from before the first one, so the zoom and origin afterwards were those of the
 *    last sheet loaded;
 *  - the line width the window drew with (it follows the zoom, or the user set it by hand)
 *    and its floor (xctx->min_lw), which the print raises with every page (the note in
 *    hier_win_back());
 *  - every instance's cached bounding box and flags: the sheet comes back while the last
 *    sheet's zoom is in force, and the boxes of the texts are measured at the zoom in force
 *    (the note on the fixed point in hier_psprint(), whose collect pass keeps the same);
 *  - the selection, parked (hier_sel_park()), so that unselect_all() finds nothing to do;
 *  - current_dirname: load_schematic() leaves the directory of the last sheet loaded;
 *  - the colours of the Netlist and Simulate buttons (sim_buttons_keep()).
 * hier_win_keep() before anything moves, hier_win_back() when the sheet is back. `redraw`:
 * the walk drew other sheets on the window, so the user's sheet is drawn once.
 * The Redo history is NOT kept here (the user's ruling on item 2 of issue 1915: leave it).
 * ------------------------------------------------------------------------------------------ */
typedef struct {
  double xorigin, yorigin, zoom;
  double lw;              /* the line width the window drew with */
  int min_lw;             /* and its floor */
  double *bb;             /* per instance x1 y1 x2 y2 xx1 yy1 xx2 yy2 */
  int *fl;                /* per instance flags */
  int n;                  /* instances the two arrays above were sized for */
  char dirname[PATH_MAX];
  Hier_sel sel;
  char *buttons[2];
} Hier_win;

static void *hier_win_keep(void)
{
  Hier_win *w = my_calloc(_ALLOC_ID_, 1, sizeof(Hier_win));
  int i;

  w->xorigin = xctx->xorigin;
  w->yorigin = xctx->yorigin;
  w->zoom = xctx->zoom;
  w->lw = xctx->lw;
  w->min_lw = xctx->min_lw;
  w->n = xctx->instances;
  if(w->n > 0) {
    w->bb = my_malloc(_ALLOC_ID_, sizeof(double) * 8 * (size_t)w->n);
    w->fl = my_malloc(_ALLOC_ID_, sizeof(int) * (size_t)w->n);
    for(i = 0; i < w->n; ++i) {
      w->bb[8*i+0] = xctx->inst[i].x1;  w->bb[8*i+1] = xctx->inst[i].y1;
      w->bb[8*i+2] = xctx->inst[i].x2;  w->bb[8*i+3] = xctx->inst[i].y2;
      w->bb[8*i+4] = xctx->inst[i].xx1; w->bb[8*i+5] = xctx->inst[i].yy1;
      w->bb[8*i+6] = xctx->inst[i].xx2; w->bb[8*i+7] = xctx->inst[i].yy2;
      w->fl[i] = xctx->inst[i].flags;
    }
  }
  my_strncpy(w->dirname, xctx->current_dirname, S(w->dirname));
  sim_buttons_keep(0, w->buttons);
  hier_sel_park(&w->sel);
  return w;
}

static void hier_win_back(void *kept, int redraw)
{
  Hier_win *w = (Hier_win *)kept;
  int i;

  if(!w) return;
  xctx->xorigin = w->xorigin;
  xctx->yorigin = w->yorigin;
  xctx->zoom = w->zoom;
  xctx->mooz = 1 / w->zoom;
  /* The line width the window drew with, and its floor: put back as they were, not computed
   * again. The walk's zooms leave the width of the last sheet's whole view in xctx->lw and in
   * the GCs; and create_ps() gives the window back after every page with
   * change_linewidth(xctx->lw), which writes a width given by its figure into xctx->min_lw:
   * after a hierarchical print the floor was the width of a page, and every line of the
   * window was drawn thicker from then on, at every zoom. linewidth_back() (xinit.c) computes
   * nothing: it sets the GCs and the drawing area for the width kept. (Not
   * change_linewidth(-1.) with xctx->change_lw held at 0: XLINEWIDTH reads that flag, and a
   * line thinner than one pixel was then given to the X server as width 0 instead of 1.) */
  linewidth_back(w->lw, w->min_lw);
  if(w->bb) {
    if(xctx->instances == w->n) for(i = 0; i < w->n; ++i) {
      xctx->inst[i].x1  = w->bb[8*i+0]; xctx->inst[i].y1  = w->bb[8*i+1];
      xctx->inst[i].x2  = w->bb[8*i+2]; xctx->inst[i].y2  = w->bb[8*i+3];
      xctx->inst[i].xx1 = w->bb[8*i+4]; xctx->inst[i].yy1 = w->bb[8*i+5];
      xctx->inst[i].xx2 = w->bb[8*i+6]; xctx->inst[i].yy2 = w->bb[8*i+7];
      xctx->inst[i].flags = w->fl[i];
    }
    my_free(_ALLOC_ID_, &w->bb);
    my_free(_ALLOC_ID_, &w->fl);
  }
  my_strncpy(xctx->current_dirname, w->dirname, S(xctx->current_dirname));
  hier_sel_unpark(&w->sel);
  sim_buttons_keep(1, w->buttons);
  my_free(_ALLOC_ID_, &w);
  if(redraw) draw();
}

/* ------------------------------------------------------------------------------------------
 * issue 1923: a netlist keeps the selection on the sheet shown (the user's ruling of
 * 2026-12-05 on Open 1 of issue 1916: "A netlist keeps the selection everywhere").
 *
 * WHAT THE NETLISTERS NEED THE SELECTION OFF FOR. The five drivers call unselect_all(1)
 * before each remove_symbols() and pop_undo(2, 0) or pop_undo(4, 0): the sheet is cleared
 * and read back, and every word of the selection that names an object by its place
 * (xctx->sel_array, xctx->first_sel, xctx->lastsel, the pin selections) would name an object
 * that is gone. Nothing they write depends on it: verilog_netlist() and vhdl_netlist() hold a
 * branch that prints only the selected instances, and it is never taken, since both drivers
 * unselect before their first call of it. The SPICE, Spectre and tEDAx drivers do not
 * unselect on the current-level road (`global` 0), where no sheet is read back.
 *
 * So the selection is PARKED around the driver (hier_sel_park(), hier_sel_unpark(), as the
 * hierarchy list and the print do since issue 1916): the drivers' unselect_all() finds
 * nothing to do, which also means it draws nothing, keeps the first-selected object and
 * leaves the user's .selection.sch where it is; push_undo() saves a sheet with no selection
 * flag in it (the memory undo engine copies the flags, and brought them back with the
 * sheet); and the flags go back by kind and place when the driver has returned, whatever it
 * answered (no file, a netlist directory that cannot be written, an ERC error).
 *
 * netlist_sel_keep() answers NULL, and the netlist then does what it always did, when
 *  - nothing is selected (also after `xschem selection_park`: ASE-L's Find and the round
 *    trip of ase::with_design_current park the selection themselves, so nothing is put back
 *    twice);
 *  - a gesture is under way (a move, a copy, a placement, a drawing, a selection box or a
 *    zoom box: hier_gesture_under_way(), which names the bits of xctx->ui_state that are
 *    none). A hierarchical netlist ends such a gesture, as before; to keep it alive over a
 *    sheet that is read back is not this issue.
 *
 * THE MODES THAT WAIT FOR CLICKS UNTIL ESC (the net highlight mode, the net unhighlight mode,
 * the mode that deselects one object at a time) are no gesture either: the selection is
 * parked, the driver's unselect_all() finds nothing selected and leaves ui_state alone, and
 * netlist_sel_back() gives SELECTION back beside the mode's bit. So the selection is kept and
 * the mode still waits: in deselect mode the next click on a selected object deselects it.
 * Without the parking a netlist asked in deselect mode unselected everything and ended the
 * mode.
 *
 * A MENU COMMAND THAT WAITS FOR ITS FIRST CLICK (MENUSTART alone; which command is in
 * xctx->ui_state2) is not a gesture: nothing is begun, no object rides the pointer and no
 * rubber band is up. The window is idle for this purpose: with the selection parked the
 * driver meets what it meets when such a command waits and nothing is selected, where its
 * unselect_all() leaves ui_state alone (it zeroes the word only with something selected), and
 * netlist_sel_back() gives the SELECTION bit back beside the word the window holds then. So
 * the selection is kept AND the command still waits: the next click starts the wire, or the
 * move of what is selected. Without the parking the netlist unselected and dropped the
 * command (ui_state zeroed).
 * NOT the wire command of `persistent_command` after a segment was placed: new_wire(PLACE)
 * begins the next segment at the click, so STARTWIRE stays up with a rubber band behind the
 * pointer, the very word of a wire being drawn, and it is left as before. That command AT
 * REST (after Esc: xctx->last_command, no bit of ui_state) is parked like any idle window.
 *
 * netlist_sel_back() puts the selection back only into the window's context it was taken
 * from, showing the sheet it was taken from at the same level. A driver that ends in another
 * window's context (issue 1919, Open 1) gets nothing: the parked selection is freed. When a
 * draw() ran while the selection was off the sheet (a modal box of the driver lets the
 * window repaint) the window is drawn once, so that it shows what is selected; else nothing
 * is drawn.
 * ------------------------------------------------------------------------------------------ */
typedef struct {
  Xschem_ctx *ctx;        /* the context of the window the selection was taken from */
  int currsch;            /* the level it showed, */
  char *sheet;            /* and the sheet */
  unsigned int draws;     /* draw_count when the selection was taken off */
  Hier_sel sel;
} Netlist_sel;

void *netlist_sel_keep(void)
{
  Netlist_sel *k;

  rebuild_selected_array();
  if(!(xctx->ui_state & SELECTION) && !xctx->lastsel && !xctx->pin_sel_active) return NULL;
  if(hier_gesture_under_way()) return NULL;
  k = my_calloc(_ALLOC_ID_, 1, sizeof(Netlist_sel));
  k->ctx = xctx;
  k->currsch = xctx->currsch;
  my_strdup2(_ALLOC_ID_, &k->sheet, xctx->sch[xctx->currsch]);
  k->draws = draw_count;
  hier_sel_park(&k->sel);
  return k;
}

void netlist_sel_back(void *kept)
{
  Netlist_sel *k = (Netlist_sel *)kept;

  if(!k) return;
  if(xctx == k->ctx && xctx->currsch == k->currsch && xctx->sch[xctx->currsch] &&
     !strcmp(xctx->sch[xctx->currsch], k->sheet)) {
    /* only the word that says "something is selected": what else the window is doing now
     * is the window's (as in selection_unpark()) */
    k->sel.ui_state = (xctx->ui_state & ~SELECTION) | (k->sel.ui_state & SELECTION);
    hier_sel_unpark(&k->sel);
    if(has_x && draw_count != k->draws) draw();
  } else {
    hier_sel_free(&k->sel);
  }
  my_free(_ALLOC_ID_, &k->sheet);
  my_free(_ALLOC_ID_, &k);
}

/* issue 1916: has the walk of hier_instances() met this FILE already? Asked by what the file
 * is, its device and inode, where a file has them, so that one sheet reached under two
 * spellings (a `..` on the way, a symbolic link) is one sheet whether it is the sheet shown,
 * the top or a lower one. A generator, a file that is not there and a system without inodes
 * are told apart by their spelling. Answers 1 when it was met before; else notes it. */
static int hier_seen_file(Str_hashtable *seen, const char *filename)
{
  char key[PATH_MAX + 80];
#ifdef __unix__
  struct stat st;
  if(!is_generator(filename) && !stat(filename, &st)) {
    my_snprintf(key, S(key), "%lu:%lu", (unsigned long)st.st_dev, (unsigned long)st.st_ino);
  } else
#endif
  {
    my_snprintf(key, S(key), "name:%s", filename);
  }
  return str_hash_lookup(seen, key, "", XINSERT_NOREPLACE) != NULL;
}

/* Does a SPICE netlist of the design write the INSIDE of symbol i? The conditions are the
 * netlister's, in its order:
 *  global_spice_netlist()  the symbol is not spice_ignore'd or shorted (and not lvs_ignore'd
 *                          in an LVS run); its type is `subcircuit`; its library is not one
 *                          of xschem_libs (check_lib(1)); its `spice_primitive` is not true;
 *  spice_block_netlist()   it has a `format`; its default_schematic is not `ignore`; it has
 *                          no `spice_sym_def` (the definition is written instead of the
 *                          sheet); it is not `spice_stop` (the sheet's instances are not
 *                          written then: spice_netlist() skips them all). */
static int hier_instances_expands(int i, int lvs_ignore)
{
  xSymbol *sym = xctx->sym + i;
  char *abs_path = NULL;
  int in_netlist;

  if(sym->flags & (SPICE_IGNORE | SPICE_SHORT)) return 0;
  if(lvs_ignore && (sym->flags & LVS_IGNORE)) return 0;
  if(!sym->type || strcmp(sym->type, "subcircuit")) return 0;
  if(!sym->name || !sym->name[0]) return 0;
  /* issue 2152: a copy of the path, as global_spice_netlist() keeps one. abs_sym_path() answers
   * Tcl's own result string, and check_lib() (netlist.c) evaluates Tcl before it reads its
   * argument: what it read then was Tcl's last answer, each pattern of xschem_libs itself, so
   * with any pattern in that list every block counted as left out of the netlist. */
  my_strdup2(_ALLOC_ID_, &abs_path, abs_sym_path(sym->name, ""));
  /* spelled with the index, as global_spice_netlist() spells it: row P3 of
   * tests/headless/test_vhdl_component_index_1611.tcl reads which symbol every such line of the
   * netlisters tests. The type was tested above already; it stands a second time for that row. */
  in_netlist = (strcmp(xctx->sym[i].type, "subcircuit") == 0 && check_lib(1, abs_path));
  my_free(_ALLOC_ID_, &abs_path);
  if(!in_netlist) return 0;
  if(!strboolcmp(get_tok_value(sym->prop_ptr, "spice_primitive", 0), "true")) return 0;
  if(!strcmp(get_tok_value(sym->prop_ptr, "format", 0), "")) return 0;
  if(!strcmp(get_tok_value(sym->prop_ptr, "default_schematic", 0), "ignore")) return 0;
  if(get_tok_value(sym->prop_ptr, "spice_sym_def", 0)[0]) return 0;
  if(!strboolcmp(get_tok_value(sym->prop_ptr, "spice_stop", 0), "true")) return 0;
  return 1;
}

/* One element of the answer for the sheet in memory: its file, then its instances. */
static void hier_instances_sheet(Tcl_DString *ds, int lvs_ignore)
{
  int i, p, nsym = xctx->symbols;
  int *exp = NULL;
  char filename[PATH_MAX];
  char *fmt = NULL;
  struct stat buf;
  xSymbol *sym;

  if(nsym > 0) {
    exp = my_malloc(_ALLOC_ID_, sizeof(int) * (size_t)nsym);
    for(i = 0; i < nsym; ++i) exp[i] = -1;
  }
  Tcl_DStringStartSublist(ds);
  Tcl_DStringAppendElement(ds, xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "");
  Tcl_DStringStartSublist(ds);
  for(i = 0; i < xctx->instances; ++i) {
    p = xctx->inst[i].ptr;
    sym = (p >= 0 && p < nsym) ? xctx->sym + p : NULL;
    filename[0] = '\0';
    if(sym) {
      if(exp[p] < 0) exp[p] = hier_instances_expands(p, lvs_ignore);
      if(exp[p]) {
        /* the file a descend into THIS instance loads: its own `schematic` attribute first */
        get_sch_from_sym(filename, sym, i, 0);
        if(!is_generator(filename) && stat(filename, &buf)) filename[0] = '\0';
      }
      spice_format_of_instance(i, &fmt);
    }
    Tcl_DStringStartSublist(ds);
    Tcl_DStringAppendElement(ds, xctx->inst[i].instname ? xctx->inst[i].instname : "");
    Tcl_DStringAppendElement(ds, xctx->inst[i].name ? xctx->inst[i].name : "");
    Tcl_DStringAppendElement(ds, (sym && sym->type) ? sym->type : "");
    Tcl_DStringAppendElement(ds, filename);
    Tcl_DStringAppendElement(ds, xctx->inst[i].prop_ptr ? xctx->inst[i].prop_ptr : "");
    Tcl_DStringAppendElement(ds, (sym && sym->templ) ? sym->templ : "");
    Tcl_DStringAppendElement(ds, (sym && fmt) ? fmt : "");
    Tcl_DStringEndSublist(ds);
    if(fmt) my_free(_ALLOC_ID_, &fmt);
  }
  Tcl_DStringEndSublist(ds);
  Tcl_DStringEndSublist(ds);
  if(exp) my_free(_ALLOC_ID_, &exp);
}

/* `top`: NULL or "" for "the sheet shown and what is under it"; else a schematic file that
 * is listed second (read from disk) when it is not the sheet shown, with what is under it.
 * Returns 0, or 1 when it refused, with the reason in *why (static storage): a
 * placement or a selection box under way, a top that is not a readable schematic file. A busy
 * window is refused by the caller before it holds the window for this walk (issue 1924). */
int hier_instances(Tcl_DString *ds, const char *top, const char **why)
{
  int i;
  char filename[PATH_MAX];
  char save_name[PATH_MAX];
  char save_dirname[PATH_MAX];
  char *abs_top = NULL;
  struct stat buf;
  Str_hashtable seen = {NULL, 0};
  int save_prev_mod = xctx->prev_set_modify;
  time_t save_mtime = xctx->time_last_modify;
  int lvs_ignore = tclgetboolvar("lvs_ignore");
  int undo_saved;
  Hier_sel parked;
  char *save_format = NULL;
  static char whybuf[2 * PATH_MAX + 300];
  int save_cur, save_head, save_tail, pushed;
  char *buttons[2];

  *why = "";
  /* a busy window is refused by the caller, the `hier_instances` arm of the dispatcher
   * (scheduler.c), which then holds the window while this walk runs (issue 1924) */
  if(xctx->ui_state & (STARTWIRE | STARTRECT | STARTLINE | STARTPOLYGON | STARTARC | STARTMOVE |
                       STARTCOPY | STARTMERGE | PLACE_SYMBOL | PLACE_TEXT | START_SYMPIN)) {
    *why = "xschem hier_instances: a placement, a move or a drawing is under way in this window; "
           "end it or press Esc, then ask again";
    return 1;
  }
  /* issue 1916: a selection box being dragged is a gesture under way like those above; the
   * walk parks the selection the box is about to add to, and the release would land on a
   * sheet that was read back in between */
  if(xctx->ui_state & STARTSELECT) {
    *why = "xschem hier_instances: a selection box is being dragged in this window; "
           "let the mouse button go or press Esc, then ask again";
    return 1;
  }
  /* the top, checked before anything moves: load_schematic() reads a symbol or a directory as
   * an (empty) schematic and the answer would list it as one */
  if(top && top[0]) {
    my_strdup2(_ALLOC_ID_, &abs_top, abs_sym_path(top, ""));
    if(!is_generator(abs_top)) {
      const char *ext = strrchr(abs_top, '.');
      const char *bad = NULL;
      if(stat(abs_top, &buf)) bad = "there is no such file";
      else if(S_ISDIR(buf.st_mode)) bad = "it is a directory";
      else if(!S_ISREG(buf.st_mode)) bad = "it is not a file";
      else if(ext && !strcmp(ext, ".sym")) bad = "it is a symbol";
#ifdef __unix__
      else if(access(abs_top, R_OK)) bad = "it cannot be read";
#endif
      if(bad) {
        my_snprintf(whybuf, S(whybuf), "xschem hier_instances: the top '%s' is not a readable schematic "
                    "file (%s%s%s); give the schematic file of the design's top cell", top, bad,
                    strcmp(top, abs_top) ? ": looked for as " : "", strcmp(top, abs_top) ? abs_top : "");
        my_free(_ALLOC_ID_, &abs_top);
        *why = whybuf;
        return 1;
      }
      /* the sheet shown under another spelling (a `..` on the way, a symbolic link) is the
       * sheet shown: listed once, from memory. So is a lower sheet (issue 1916): every sheet
       * of the walk is told apart by hier_seen_file(). */
    }
  }
  sim_buttons_keep(0, buttons);
  my_strncpy(save_name, xctx->current_name, S(save_name));
  my_strncpy(save_dirname, xctx->current_dirname, S(save_dirname));
  /* the format attribute a SPICE netlist would be written through NOW, as
   * global_spice_netlist() chooses it (resolve_netlist_format() reads xctx->format, which
   * otherwise holds what the last netlist of this window left there) */
  my_strdup(_ALLOC_ID_, &save_format, xctx->format);
  if(tclgetboolvar("lvs_netlist")) my_strdup(_ALLOC_ID_, &xctx->format, "lvs_format");
  else my_strdup(_ALLOC_ID_, &xctx->format, xctx->custom_format);
  /* the same shield, for the same reason, as hier_psprint(): see undo_shield_push() */
  undo_saved = undo_shield_push();
  /* THE REDO HISTORY IS KEPT. The walk's push_undo() writes the sheet into the slot the
   * pointer stands on, which is where that very sheet already is when edits were undone
   * (after an undo or a redo the sheet IS that slot), so the slots above it, the ones a redo
   * reads, are not touched. What ends the redo history in the other hierarchy walks is the
   * pointers: push_undo() brings head down to the pointer, and pop_undo(4, 0) leaves it
   * there (the memory engine's also pushes the walk's last sheet into the first redo slot).
   * So the sheet is read back with pop_undo(2, 0), which moves nothing, and the three
   * pointers are put back by hand. The tail only upwards: a push at the head of a full ring
   * has overwritten the oldest slot. */
  save_cur = xctx->cur_undo_ptr;
  save_head = xctx->head_undo_ptr;
  save_tail = xctx->tail_undo_ptr;
  xctx->push_undo();
  pushed = (xctx->cur_undo_ptr == save_cur + 1);
  hier_sel_park(&parked);
  str_hash_init(&seen, HASHSIZE);
  remove_symbols(); /* ensure all unused symbols purged before descending hierarchy */
  /* reload data without popping undo stack, this populates embedded symbols if any */
  xctx->pop_undo(2, 0);
  hier_instances_sheet(ds, lvs_ignore); /* the sheet shown, as it is in memory */
  hier_seen_file(&seen, xctx->sch[xctx->currsch] ? xctx->sch[xctx->currsch] : "");
  my_strdup(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], xctx->sch_path[xctx->currsch]);
  my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], "->netlisting");
  xctx->sch_path_hash[xctx->currsch+1] = 0;
  xctx->currsch++;
  get_additional_symbols(1);
  if(abs_top) {
    if(!hier_seen_file(&seen, abs_top)) {
      load_schematic(1, abs_top, 0, 0);
      get_additional_symbols(1);
      hier_instances_sheet(ds, lvs_ignore);
    }
    my_free(_ALLOC_ID_, &abs_top);
  }
  for(i = 0; i < xctx->symbols; ++i) {
    if(!hier_instances_expands(i, lvs_ignore)) continue;
    get_sch_from_sym(filename, xctx->sym + i, -1, 0);
    if(!filename[0]) continue;
    if(!is_generator(filename) && stat(filename, &buf)) continue;
    if(hier_seen_file(&seen, filename)) continue;
    dbg(1, "hier_instances(): loading file: |%s|\n", filename);
    load_schematic(1, filename, 0, 0);
    get_additional_symbols(1);
    hier_instances_sheet(ds, lvs_ignore);
  }
  /* can not free additional syms since load_schematic() above may have loaded additional syms */
  str_hash_free(&seen);
  my_free(_ALLOC_ID_, &xctx->sch[xctx->currsch]);
  xctx->currsch--;
  remove_symbols();
  if(pushed) {
    xctx->pop_undo(2, 0);
    xctx->cur_undo_ptr = save_cur;
    xctx->head_undo_ptr = save_head;
    if(xctx->tail_undo_ptr < save_tail) xctx->tail_undo_ptr = save_tail;
  } else {
    xctx->pop_undo(4, 0); /* the push did not take: what every other walk does */
  }
  xctx->prev_set_modify = save_prev_mod;
  xctx->time_last_modify = save_mtime;
  my_strncpy(xctx->current_name, save_name, S(xctx->current_name));
  my_strncpy(xctx->current_dirname, save_dirname, S(xctx->current_dirname));
  hier_sel_unpark(&parked);
  sim_buttons_keep(1, buttons);
  my_strdup(_ALLOC_ID_, &xctx->format, save_format);
  my_free(_ALLOC_ID_, &save_format);
  undo_shield_pop(undo_saved); /* issue 0498: every exit path, I6 */
  return 0;
}

static char *model_name_result = NULL; /* safe even with multiple schematics */

/* THE MODEL DEDUP KEY -- casemode item 14(b). doc/claude/specs/raw_case_mode.md
 * section 14. `keep_case` is 1 only under `distinguish`.
 *
 * The fold is CORRECT under fold/preserve and stays: SPICE model and subckt
 * identity really is case-insensitive there, so `.SUBCKT NAND2` is callable as
 * `nand2` and two device_model attributes spelling one model differently must
 * hash to one entry and be emitted once. Only `distinguish` makes `NAND2` and
 * `nand2` two different models, and there emitting one of them would drop a
 * model the deck needs.
 *
 * The narrowing is deliberately partial: the CARD KEYWORD is still located on a
 * folded copy, so `.SUBCKT`/`.Model` are recognised in every mode. Only the
 * IDENTITY -- the model name and the token after it, which is what the key is
 * built from -- follows the mode. Two spellings of one card keyword name the
 * same model, so merging them is right whatever the mode; two spellings of one
 * model NAME do not, under `distinguish`.
 *
 * Note the fold used to feed the sscanf() parse as well as the key, which is why
 * the literal `.subckt ` in the format string is gone: with a verbatim source
 * string a `.SUBCKT` card would not match that literal, sscanf would return 0,
 * and the whole card would become the key. The keyword is skipped by LENGTH
 * instead -- strtolower() is byte-wise and length-preserving, so the offset
 * found in the folded copy is the offset in the original. */
static char *model_name(const char *m, int keep_case)
{
  char *m_lower = NULL;
  char *modelname = NULL;
  char *ptr;
  const char *src;
  int n;
  size_t l = strlen(m) + 1;
  my_strdup(_ALLOC_ID_, &m_lower, m);
  strtolower(m_lower);
  src = keep_case ? m : m_lower;   /* what the KEY is built from */
  my_realloc(_ALLOC_ID_, &modelname, l);
  my_realloc(_ALLOC_ID_, &model_name_result, l);
  if((ptr = strstr(m_lower, ".subckt"))) {
    n = sscanf(src + (ptr - m_lower) + 7, " %s %s", model_name_result, modelname);
  } else if((ptr = strstr(m_lower, ".model"))) {
    n = sscanf(src + (ptr - m_lower) + 6, " %s %s", model_name_result, modelname);
  } else {
     n = sscanf(src, " %s %s", model_name_result, modelname);
  }
  if(n<2) my_strncpy(model_name_result, src, l);
  else {
    /* build a hash key value with no spaces to make device_model attributes with different spaces equivalent*/
    my_strcat(_ALLOC_ID_, &model_name_result, modelname);
  }
  my_free(_ALLOC_ID_, &modelname);
  my_free(_ALLOC_ID_, &m_lower);
  return model_name_result;
}

static int spice_netlist(FILE *fd, int spice_stop )
{
  int err = 0;
  int i, flag = 0;
  const char *type;
  int lvs_netlist =  tclgetboolvar("lvs_netlist");
  int top_sub = lvs_netlist || tclgetboolvar("top_is_subckt");
  int lvs_ignore = tclgetboolvar("lvs_ignore");
  /* casemode item 14(b): the dedup key keeps its fold unless `distinguish`.
   * Resolved once per level rather than per instance -- it reads a Tcl var. */
  int keep_model_case = (netlist_case_mode() == RAW_CASE_DISTINGUISH);
  if(lvs_netlist) my_strdup(_ALLOC_ID_, &xctx->format, "lvs_format");
  else my_strdup(_ALLOC_ID_, &xctx->format, xctx->custom_format);
  if(!spice_stop) {
    /* sizes outside what a device allows, named with this cell in the CIW (issue 1788) */
    drc_check_cell();
    dbg(1, "spice_netlist(): invoke prepare_netlist_structs for %s\n", xctx->current_name);
    xctx->prep_net_structs = 0;
    err |= prepare_netlist_structs(1);
    err |= traverse_node_hash();  /* print all warnings about unconnected floatings etc */
    /* casemode item 14(a): warn where xschem and the simulator disagree about how
     * many nets this level has. Here and not inside traverse_node_hash() for two
     * reasons: this is the per-LEVEL spice pass, so a collision confined to a
     * subcircuit body is reported (the one upstream misses under `fold`), and
     * traverse_node_hash() is also the interactive show_unconnected_pins() pass,
     * where a question about a simulator run has no business firing.
     * WARN, NOT ERROR (C2): the count is deliberately not OR-ed into `err`. */
    netlist_case_collision_check();
    for(i=0;i<xctx->instances; ++i) /* print first ipin/opin defs ... */
    {
     if(skip_instance(i, 1, lvs_ignore)) continue;
     type = (xctx->inst[i].ptr+ xctx->sym)->type;
     if( type && IS_PIN(type) ) {
       if(top_sub && !flag) {
         fprintf(fd, "*.PININFO ");
         flag = 1;
       }
       if(top_sub) {
         int d = 'X';
         if(!strcmp(type, "ipin")) d = 'I';
         if(!strcmp(type, "opin")) d = 'O';
         if(!strcmp(type, "iopin")) d = 'B';
         fprintf(fd, "%s:%c ",xctx->inst[i].lab, d);
       } else {
         print_spice_element(fd, i) ;  /* this is the element line  */
       }
     }
    }
    if(top_sub) fprintf(fd, "\n");
    for(i=0;i<xctx->instances; ++i) /* ... then print other lines */
    {
     if(skip_instance(i, 1, lvs_ignore)) continue;
     type = (xctx->inst[i].ptr+ xctx->sym)->type;

     if( type && !IS_LABEL_OR_PIN(type) ) {
       /* already done in global_spice_netlist */
       if(!strcmp(type,"netlist_commands") && xctx->netlist_count==0) continue;
       if(xctx->netlist_count &&
          !strboolcmp(get_tok_value(xctx->inst[i].prop_ptr, "only_toplevel", 0), "true")) continue;
       if(!strcmp(type,"netlist_commands")) {
         fprintf(fd,"**** begin user architecture code\n");
         print_spice_element(fd, i) ;  /* this is the element line  */
         fprintf(fd,"**** end user architecture code\n");
       } else {
         char *val = NULL;
         const char *m;
         if(print_spice_element(fd, i)) {
           fprintf(fd, "**** end_element\n");
         }
         /* issue 2405 (R449): a placement that netlists from its symbol's own block */
         if(!strcmp(type, "subcircuit") && !get_tok_value(xctx->inst[i].prop_ptr, "schematic", 0)[0])
           err |= veriloga_use_mark(xctx->sym[xctx->inst[i].ptr].name);
         if(!strcmp(type, "subcircuit")) veriloga_cell_mark(i); /* issue 2431 */
        name_share_call(i); /* issue 2433 */
         /* hash device_model attribute if any */
         my_strdup2(_ALLOC_ID_, &val, get_tok_value(xctx->inst[i].prop_ptr, "device_model", 2));
         m = val;
         if(strchr(val, '@')) m = translate(i, val);
         else m = tcl_hook2(m);
         if(m[0]) str_hash_lookup(&model_table, model_name(m, keep_model_case), m, XINSERT);
         else {
           my_strdup2(_ALLOC_ID_, &val,
               get_tok_value(xctx->sym[xctx->inst[i].ptr].prop_ptr, "device_model", 2));
           m = val;
           if(strchr(val, '@')) m = translate(i, val);
           else m = tcl_hook2(m);
           if(m[0]) str_hash_lookup(&model_table, model_name(m, keep_model_case), m, XINSERT);
         }
         my_free(_ALLOC_ID_, &model_name_result);
         my_free(_ALLOC_ID_, &val);
       }
     }
    }
  }
  if(!spice_stop && !xctx->netlist_count) redraw_hilights(0); /* draw_hilight_net(1); */
  return err;
}

/* Issue 2094: A NETLIST OF ONE LEVEL SAYS WHAT IT IS, in one comment line under its title line.
 * The key for a netlist of the current level (Shift-N in the stock key set) and `xschem netlist -nohier` write the
 * sheet on screen alone, under the name and into the folder of the whole netlist: the file an
 * ASE-L session with no run directory of its own simulates at `Run`. The simulator then stops
 * at the first block (`unknown subckt`) and nothing named the cause: the file did not say what
 * it was. It says it now when the sheet holds a block that the whole netlist expands below the
 * sheet and this one does not; the test is the whole netlist's own (an instance that is
 * netlisted, of a symbol of type subcircuit that is not spice_primitive, of a library that is
 * netlisted). The line says what the file IS (the netlist of this sheet alone), not that a
 * definition is missing: a sheet may bring its block's netlist in itself. A sheet with no such
 * block gives a netlist that is whole: it is written as before, and so is every whole netlist. The words are Tcl's (the proc
 * netlist_one_level_comment, src/xschem.tcl), beside the proc that reads them back from the
 * file (netlist_one_level_file_why): no brace and no quote, and shorter than the width at
 * which src/break.awk breaks a line. SPICE only: a netlist of one level in another format is
 * as it was. */
static void netlist_one_level_note(FILE *fd, int lvs_ignore)
{
  int i, sym_i, blocks = 0;
  char *abs_path = NULL;

  if(!interp) return;
  for(i = 0; i < xctx->instances && !blocks; ++i) {
    xSymbol *sym;
    if(skip_instance(i, 1, lvs_ignore)) continue;
    sym_i = xctx->inst[i].ptr; /* this loop walks the instances: the symbol's own index is sym_i */
    sym = xctx->sym + sym_i;
    if(!sym->type || strcmp(sym->type, "subcircuit")) continue; /* (first: no path is looked up for a device) */
    if(!strboolcmp(get_tok_value(sym->prop_ptr, "spice_primitive", 0), "true")) continue;
    my_strdup2(_ALLOC_ID_, &abs_path, abs_sym_path(sym->name, ""));
    /* the line as global_spice_netlist() spells it, with the symbol's index on it: row P3 of
     * tests/headless/test_vhdl_component_index_1611.tcl reads which symbol a check_lib line asks
     * about. The type was tested above already; it stands here a second time for that row. */
    if(strcmp(xctx->sym[sym_i].type, "subcircuit") == 0 && check_lib(1, abs_path)) blocks = 1;
  }
  my_free(_ALLOC_ID_, &abs_path);
  if(!blocks) return;
  /* (a share directory older than this binary has no such proc: then no line, not an error's text) */
  if(tcleval("info procs netlist_one_level_comment")[0] == '\0') return;
  fprintf(fd, "* %s\n", tcleval("netlist_one_level_comment"));
}

/* alert: if set show alert if file missing */
int global_spice_netlist(int global, int alert)  /* netlister driver */
{
 int undo_ptrs[3]; /* issue 1916: where the undo pointers stood before push_undo() */
 int err = 0;
 int first;
 FILE *fd;
 const char *str_tmp;
 int multip;
 unsigned int *stored_flags;
 /* issue 0498: stored_flags is sized at the ENTRY instance count but was read back
  * over the CURRENT one. Nothing but pop_undo() enforces "those two are equal", and
  * xctx->no_undo silently disables pop_undo -- so a leaked no_undo turned the restore
  * loop below into a heap over-read that fed garbage into xctx->inst[].color and took
  * draw_hilight_net() down. Keep the size the loop must respect. */
 int stored_flags_n;
 /* issue 0498: caller's xctx->no_undo, parked while this walk owns the undo slot */
 int undo_saved;
 int i;
 const char *type;
 char *place=NULL;
 char netl_filename[PATH_MAX]; /* overflow safe 20161122 */
 char cellname[PATH_MAX]; /* 20081211 overflow safe 20161122 */
 char *subckt_name;
 char *abs_path = NULL;
 int split_f;
 Str_hashtable subckt_table = {NULL, 0};
 Str_hashentry *model_entry;
 int save_prev_mod = xctx->prev_set_modify;
 /* issue 1913: load_schematic() with reset_undo 0 zeroes this for every sheet the walk
  * loads; kept, so the next save still asks about a file another writer changed on disk */
 time_t save_mtime = xctx->time_last_modify;
 struct stat buf;
 char *top_symbol_name = NULL;
 /* if top level has a symbol use it for pin ordering
  * top_symbol_name == 1: a symbol file matching schematic has been found.
  * top_symbol_name == 3: the found symbol has type=subcircuit and has ports */
 int found_top_symbol = 0;
 int npins = 0; /* top schematic number of i/o ports */
 Sch_pin_record *pinnumber_list = NULL; /* list of top sch i/o ports ordered wrt sim_pinnumber attr */
 int uppercase_subckt = tclgetboolvar("uppercase_subckt");
 int lvs_netlist =  tclgetboolvar("lvs_netlist");
 int top_sub = lvs_netlist || tclgetboolvar("top_is_subckt");
 int lvs_ignore = tclgetboolvar("lvs_ignore");

 if(lvs_netlist) my_strdup(_ALLOC_ID_, &xctx->format, "lvs_format");
 else  my_strdup(_ALLOC_ID_, &xctx->format, xctx->custom_format);
 exit_code = 0; /* reset exit code */
 /* issue 2405: the sentences of the cells whose Verilog-A view was refused in THIS netlist
  * (veriloga_block_ask() adds them; ase::netlist_in_place reads them) */
 tclsetvar("veriloga_refused", "");
 drc_check_netlist_begin();
 split_f = tclgetboolvar("split_files");
 dbg(1, "global_spice_netlist(): invoking push_undo()\n");
 /* issue 0498: shield this walk's own save/restore pair from a leaked
  * `xschem set no_undo 1` (see undo_shield_push(), netlist.c). Gated on `global`:
  * a non-global run owes no pop_undo, so it must not be made to push either. */
 undo_saved = global ? undo_shield_push() : xctx->no_undo;
 undo_push_keep(undo_ptrs); /* issue 1916 */
 xctx->push_undo();
 xctx->netlist_unconn_cnt=0; /* unique count of unconnected pins while netlisting */
 statusmsg("",2);  /* clear infowindow */
 str_hash_init(&subckt_table, HASHSIZE);
 str_hash_init(&model_table, HASHSIZE);
 record_global_node(2, NULL, NULL); /* delete list of global nodes */
 bus_char[0] = bus_char[1] = '\0';
 xctx->hiersep[0]='.'; xctx->hiersep[1]='\0';
 str_tmp = tclgetvar("bus_replacement_char");
 if(str_tmp && str_tmp[0] && str_tmp[1]) {
   bus_char[0] = str_tmp[0];
   bus_char[1] = str_tmp[1];
 }
 xctx->netlist_count=0;
 my_snprintf(netl_filename, S(netl_filename), "%s/.%s_%d",
   tclgetvar("netlist_dir"), get_cell(xctx->sch[xctx->currsch], 0), getpid());
 dbg(1, "global_spice_netlist(): opening %s for writing\n",netl_filename);
 fd=fopen(netl_filename, "w");
 if(fd==NULL) {
   dbg(0, "global_spice_netlist(): problems opening netlist file\n");
   /* issue 1916: the netlist file cannot be opened: nothing was written, nothing is kept */
   str_hash_free(&subckt_table);
   str_hash_free(&model_table);
   undo_push_drop(undo_ptrs);
   undo_shield_pop(undo_saved); /* issue 0498: every exit path, I6 */
   veriloga_use_drop(); /* R521: a second pass that cannot open its file ends here */
   return 1;
 }
 if(global) veriloga_use_begin(); /* R449: the blocks a placement netlists from, from here on */
 name_share_begin(CAD_SPICE_NETLIST, global); /* issue 2433 */
 fprintf(fd, "** sch_path: %s\n", xctx->sch[xctx->currsch]);
 if(!global) netlist_one_level_note(fd, lvs_ignore); /* issue 2094: a netlist of one level says what it is */

 if(xctx->netlist_name[0]) {
   my_snprintf(cellname, S(cellname), "%s", get_cell_w_ext(xctx->netlist_name, 0));
 } else {
   my_snprintf(cellname, S(cellname), "%s.spice", get_cell(xctx->sch[xctx->currsch], 0));
 }

 first = 0;
 for(i=0;i<xctx->instances; ++i) /* print netlist_commands of top level cell with 'place=header' property */
 {
  if(skip_instance(i, 1, lvs_ignore)) continue;
  type = (xctx->inst[i].ptr+ xctx->sym)->type;
  my_strdup(_ALLOC_ID_, &place,get_tok_value(xctx->sym[xctx->inst[i].ptr].prop_ptr,"place",0));
  if( type && !strcmp(type,"netlist_commands") ) {
   if(!place) {
     my_strdup(_ALLOC_ID_, &place,get_tok_value(xctx->inst[i].prop_ptr,"place",0));
   }
   if(place && !strcmp(place, "header" )) {
     if(first == 0) fprintf(fd,"**** begin user header code\n");
     ++first;
     print_spice_element(fd, i) ;  /* this is the element line  */
   }
  }
 }
 if(first) fprintf(fd,"**** end user header code\n");

 /* netlist_options */
 for(i=0;i<xctx->instances; ++i) {
   if(skip_instance(i, 1, lvs_ignore)) continue;
   if(!(xctx->inst[i].ptr+ xctx->sym)->type) continue;
   if( !strcmp((xctx->inst[i].ptr+ xctx->sym)->type,"netlist_options") ) {
     netlist_options(i);
   }
 }
 if(!top_sub) fprintf(fd,"**");
 if(uppercase_subckt)
   fprintf(fd,".SUBCKT %s", get_cell(xctx->sch[xctx->currsch], 0));
 else
   fprintf(fd,".subckt %s", get_cell(xctx->sch[xctx->currsch], 0));
 pinnumber_list = sort_schematic_pins(&npins); /* sort pins according to sim_pinnumber attr */

 /* print top subckt ipin/opins */
 my_strdup2(_ALLOC_ID_, &top_symbol_name, abs_sym_path(add_ext(xctx->current_name, ".sym"), ""));
 if(!stat(top_symbol_name, &buf)) { /* if top level has a symbol use the symbol for pin ordering */
   dbg(1, "found top level symbol %s\n", top_symbol_name);
   load_sym_def(top_symbol_name, NULL);
   found_top_symbol = 1;
   if(xctx->sym[xctx->symbols - 1].type != NULL &&
     /* only use the symbol if it has pins and is a subcircuit ? */
     /* !strcmp(xctx->sym[xctx->symbols - 1].type, "subcircuit") && */
       xctx->sym[xctx->symbols - 1].rects[PINLAYER] > 0) {
     fprintf(fd," ");
     print_spice_subckt_nodes(fd, xctx->symbols - 1);
     found_top_symbol = 3;
     err |= sym_vs_sch_pins(xctx->symbols - 1);
   }
   remove_symbol(xctx->symbols - 1);
 }
 my_free(_ALLOC_ID_, &top_symbol_name);
 if(found_top_symbol != 3) {
   for(i=0;i<npins; ++i) {
     int n = pinnumber_list[i].n;
     str_tmp = expandlabel ( (xctx->inst[n].lab ? xctx->inst[n].lab : ""), &multip);
     /*must handle  invalid node names */
     fprintf(fd, " %s", str_tmp ? str_tmp : "<NULL>" );
   }
 }
 my_free(_ALLOC_ID_, &pinnumber_list);
 fprintf(fd,"\n");

 /* ISSUE 1201, GUARD AS-MODE. Everything between here and auto_spec_end() at
  * the tail of this function is the ONE window in which the netlister may write
  * a specialised copy of a cell for a setting a designer typed on one copy of
  * it. It is opened here and nowhere else: the GUI, descend, hier_psprint()
  * (printing a hierarchy is not writing a deck) and the Spectre, VHDL, Verilog
  * and tEDAx netlisters all keep exactly today's behaviour.
  *
  * ⚠ IT MUST OPEN BEFORE THIS LINE, NOT AT get_additional_symbols() BELOW, and
  * that is measured, not stylistic. spice_netlist() here writes the TOP sheet's
  * own call lines, and the cell name on a call line comes from get_sym_name().
  * Opened any later, the deck grew the specialised cell bodies while every call
  * line above them still named the plain cell -- bodies nothing called, and the
  * designer's setting still nowhere. spice_block_netlist()'s own
  * get_additional_symbols(1) and spice_netlist() are both inside this window,
  * so sub-sheets specialise too. See src/actions.c.
  *
  * ISSUE 1204, AND IT IS WHY THE ARGUMENT IS `global` AND NOT 1. `global` is 0
  * when the user asked for a netlist of just the sheet on screen -- Shift-N, or
  * `xschem netlist -nohier`: that run writes THIS sheet and stops. The
  * specialised cell bodies are written further down by get_additional_symbols(1)
  * inside the `if(global)` block, so a single-sheet run that minted names would
  * put call lines into the deck naming cell bodies that run never writes -- a
  * deck no simulator accepts, and a regression on a mode that worked before this
  * feature. So the window still OPENS on both arms, because the classification
  * and its caches are wanted on both, but on the single-sheet arm it mints no
  * names: GUARD AS-WHOLE, src/actions.c. The batch `xschem -n` CLI netlist
  * passes 1 and is unaffected.
  *
  * ISSUE 1218: the door named here used to be a checkbutton this build does not
  * have. The real doors are the two above -- name what the user can see. */
 auto_spec_begin(global);
 err |= spice_netlist(fd, 0);

 first = 0;
 for(i=0;i<xctx->instances; ++i) /* print netlist_commands of top level cell with no 'place=end' property
                                   and no place=header */
 {
  if(skip_instance(i, 1, lvs_ignore)) continue;
  type = (xctx->inst[i].ptr+ xctx->sym)->type;
  my_strdup(_ALLOC_ID_, &place,get_tok_value(xctx->sym[xctx->inst[i].ptr].prop_ptr,"place",0));
  if( type && !strcmp(type,"netlist_commands") ) {
   if(!place) {
     my_strdup(_ALLOC_ID_, &place,get_tok_value(xctx->inst[i].prop_ptr,"place",0));
   }
   if(!place || (strcmp(place, "end") && strcmp(place, "header")) ) {
     if(first == 0) fprintf(fd,"**** begin user architecture code\n");
     ++first;
     print_spice_element(fd, i) ;  /* this is the element line  */
   }
  }
 }

 xctx->netlist_count++;

 if(xctx->schprop && xctx->schprop[0]) {
   if(first == 0) fprintf(fd,"**** begin user architecture code\n");
   ++first;
   fprintf(fd, "%s\n", xctx->schprop);
 }
 if(first) fprintf(fd,"**** end user architecture code\n");
 /* /20100217 */

 if(!top_sub) fprintf(fd,"**");
 if(uppercase_subckt)
   fprintf(fd, ".ENDS\n");
 else
   fprintf(fd, ".ends\n");


 if(split_f) {
   int save;
   fclose(fd);
   save = xctx->netlist_type;
   xctx->netlist_type = CAD_SPICE_NETLIST;
   set_tcl_netlist_type();
   tcl_call_mid("netlist", netl_filename, "noshow", cellname);
   xctx->netlist_type = save;
   set_tcl_netlist_type();

   if(debug_var==0) xunlink(netl_filename);
 }

 /* warning if two symbols perfectly overlapped */
 err |= warning_overlapped_symbols(0);
 /* preserve current level instance flags before descending hierarchy for netlisting, restore later */
 stored_flags_n = xctx->instances;
 stored_flags = my_calloc(_ALLOC_ID_, stored_flags_n, sizeof(unsigned int));
 for(i=0;i<stored_flags_n; ++i) stored_flags[i] = xctx->inst[i].color;

 if(global)
 {
   int saved_hilight_nets = xctx->hilight_nets;
   int web_url = is_from_web(xctx->current_dirname);
   char *current_dirname_save = NULL;

   my_strdup2(_ALLOC_ID_, &current_dirname_save, xctx->current_dirname);
   unselect_all(1);
   /* ensure all unused symbols purged before descending hierarchy */
   if(!tclgetboolvar("keep_symbols")) remove_symbols();
   /* reload data without popping undo stack, this populates embedded symbols if any */
   dbg(1, "global_spice_netlist(): invoking pop_undo(2, 0)\n");
   xctx->pop_undo(2, 0);
   /* link_symbols_to_instances(-1); */ /* done in xctx->pop_undo() */
   my_strdup(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], xctx->sch_path[xctx->currsch]);
   my_strcat(_ALLOC_ID_, &xctx->sch_path[xctx->currsch+1], "->netlisting");
   xctx->sch_path_hash[xctx->currsch+1] = 0;
   xctx->currsch++;
   subckt_name=NULL;
   dbg(2, "global_spice_netlist(): last defined symbol=%d\n",xctx->symbols);
   get_additional_symbols(1);
   for(i=0;i<xctx->symbols; ++i)
   {
    if(xctx->sym[i].flags & (SPICE_IGNORE | SPICE_SHORT)) continue;
    if(lvs_ignore && (xctx->sym[i].flags & LVS_IGNORE)) continue;
    if(!xctx->sym[i].type) continue;
    /* store parent symbol template attr (before descending into it) and parent instance prop_ptr
     * into xctx->hier_attr[0].templ and xctx->hier_attr[0.prop_ptr,
     * to resolve subschematic instances with model=@modp in format string,
     * modp will be first looked up in instance prop_ptr string, and if not found
     * in parent symbol template string */
    my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch - 1].templ,
              tcl_hook2(xctx->sym[i].templ));
    /* only additional symbols (created with instance schematic=... attr) will have this attribute */
    my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch - 1].prop_ptr,
              tcl_hook2(xctx->sym[i].parent_prop_ptr));
    my_strdup(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch - 1].sym_extra,
      get_tok_value(xctx->sym[i].prop_ptr, "extra", 0));
    my_strdup(_ALLOC_ID_, &abs_path, abs_sym_path(xctx->sym[i].name, ""));
    if(strcmp(xctx->sym[i].type,"subcircuit")==0 && check_lib(1, abs_path))
    {
      if(!web_url) {
        tcl_call("get_directory", xctx->sch[xctx->currsch - 1], NULL, NULL);
        my_strncpy(xctx->current_dirname, tclresult(),  S(xctx->current_dirname));
      }
      /* xctx->sym can be SCH or SYM, use hash to avoid writing duplicate subckt */
      my_strdup(_ALLOC_ID_, &subckt_name, get_cell(xctx->sym[i].name, 0));
      dbg(1, "global_spice_netlist(): subckt_name=%s\n", subckt_name);
      if (str_hash_lookup(&subckt_table, subckt_name, "", XLOOKUP)==NULL)
      {
        /* do not insert symbols with default_schematic attribute set to ignore in hash since these symbols
         * will not be processed by *_block_netlist() */
        if(strcmp(get_tok_value(xctx->sym[i].prop_ptr, "default_schematic", 0), "ignore")) {
          str_hash_lookup(&subckt_table, subckt_name, "", XINSERT);
          name_share_block(subckt_name, i); /* issue 2433 */
        }
        if( split_f && strboolcmp(get_tok_value(xctx->sym[i].prop_ptr,"vhdl_netlist",0),"true")==0 )
          err |= vhdl_block_netlist(fd, i, alert);
        else if(split_f && strboolcmp(get_tok_value(xctx->sym[i].prop_ptr,"verilog_netlist",0),"true")==0 )
          err |= verilog_block_netlist(fd, i, alert);
        else if(split_f && strboolcmp(get_tok_value(xctx->sym[i].prop_ptr,"spectre_netlist",0),"true")==0 )
          err |= spectre_block_netlist(fd, i, alert);
        else
          if( strboolcmp(get_tok_value(xctx->sym[i].prop_ptr,"spice_primitive",0),"true") )
            err |= spice_block_netlist(fd, i, alert);
      }
    }
   }
   if(xctx->hier_attr[xctx->currsch - 1].templ)
     my_free(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch - 1].templ);
   if(xctx->hier_attr[xctx->currsch - 1].prop_ptr)
     my_free(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch - 1].prop_ptr);
   if(xctx->hier_attr[xctx->currsch - 1].sym_extra)
     my_free(_ALLOC_ID_, &xctx->hier_attr[xctx->currsch - 1].sym_extra);
   my_free(_ALLOC_ID_, &abs_path);
   /* get_additional_symbols(0); */
   if(!veriloga_use_again()) name_share_say(); /* issue 2433 */
   name_share_free();
   my_free(_ALLOC_ID_, &subckt_name);
   /*clear_drawing(); */
   my_free(_ALLOC_ID_, &xctx->sch[xctx->currsch]);
   xctx->currsch--;
   unselect_all(1);
   dbg(1, "global_spice_netlist(): invoking pop_undo(0, 0)\n");
   /* symbol vs schematic pin check, we do it here since now we have ALL symbols loaded */
   err |= sym_vs_sch_pins(-1);
   if(!tclgetboolvar("keep_symbols")) remove_symbols();
   xctx->pop_undo(4, 0);
   xctx->prev_set_modify = save_prev_mod;
   xctx->time_last_modify = save_mtime; /* issue 1913 */
   if(web_url) {
     my_strncpy(xctx->current_dirname, current_dirname_save, S(xctx->current_dirname));
   } else {
     tcl_call("get_directory", xctx->sch[xctx->currsch], NULL, NULL);
     my_strncpy(xctx->current_dirname, tclresult(),  S(xctx->current_dirname));
   }
   my_strncpy(xctx->current_name, rel_sym_path(xctx->sch[xctx->currsch]), S(xctx->current_name));
   dbg(1, "spice_netlist(): invoke prepare_netlist_structs for %s\n", xctx->current_name);
   err |= prepare_netlist_structs(1); /* so 'lab=...' attributes for unnamed nets are set */
   if(!xctx->hilight_nets) xctx->hilight_nets = saved_hilight_nets;
   my_free(_ALLOC_ID_, &current_dirname_save);
 }
 /* restore hilight flags from errors found analyzing top level before descending hierarchy */
 for(i=0; i<stored_flags_n && i<xctx->instances; ++i)
   if(!xctx->inst[i].color) xctx->inst[i].color = stored_flags[i];
 propagate_hilights(1, 0, XINSERT_NOREPLACE);
 draw_hilight_net(1);
 my_free(_ALLOC_ID_, &stored_flags);

 /* print globals nodes found in netlist 28032003 */
 if(!split_f) {
   record_global_node(0,fd,NULL);
   /* record_global_node(2, NULL, NULL); */ /* delete list --> do it in xwin_exit() */
 }

 /* =================================== 20121223 */
 first = 0;
 if(!split_f) {
   for(i=0;i<xctx->instances; ++i) /* print netlist_commands of top level cell with 'place=end' property */
   {
    if(skip_instance(i, 1, lvs_ignore)) continue;
    type = (xctx->inst[i].ptr+ xctx->sym)->type;
    my_strdup(_ALLOC_ID_, &place,get_tok_value(xctx->sym[xctx->inst[i].ptr].prop_ptr,"place",0));
    if( type && !strcmp(type,"netlist_commands") ) {
     if(place && !strcmp(place, "end" )) {
       if(first == 0) fprintf(fd,"**** begin user architecture code\n");
       ++first;
       print_spice_element(fd, i) ;
     } else {
       my_strdup(_ALLOC_ID_, &place,get_tok_value(xctx->inst[i].prop_ptr,"place",0));
       if(place && !strcmp(place, "end" )) {
         if(first == 0) fprintf(fd,"**** begin user architecture code\n");
         ++first;
         print_spice_element(fd, i) ;
       }
     }
    } /* netlist_commands */
   }

 }
 /* print device_model attributes */
 for(i=0;i<model_table.size; ++i) {
   model_entry=model_table.table[i];
   while(model_entry) {
     if(first == 0) fprintf(fd,"**** begin user architecture code\n");
     ++first;
     fprintf(fd, "%s\n",  model_entry->value);
     model_entry = model_entry->next;
   }
 }
 str_hash_free(&model_table);
 str_hash_free(&subckt_table);
 if(first) fprintf(fd,"**** end user architecture code\n");


 /* 20150922 added split_files check */
 if( !top_sub && !split_f) fprintf(fd, ".end\n");

 dbg(1, "global_spice_netlist(): starting awk on netlist!\n");


 if(!split_f) {
   fclose(fd);
   if(global && veriloga_use_again()) {
     /* R521: this pass is run once more (below): what it wrote is not the netlist */
   }
   else if(tclgetboolvar("netlist_show")) {
    tcl_call_mid("netlist", netl_filename, "show", cellname);
   }
   else {
    tcl_call_mid("netlist", netl_filename, "noshow", cellname);
   }
   if(!debug_var) xunlink(netl_filename);
 }
 /* ISSUE 1201: close the window and throw away everything it remembered,
  * including the answers read off disk about which cell drawing uses which
  * setting -- a file may be edited between two netlist runs of one session, and
  * an answer kept past the end of a run is an answer about a file that no
  * longer says that. The only return between auto_spec_begin() above and here
  * is the fopen failure, which is upstream of the begin. */
 auto_spec_end();
 my_free(_ALLOC_ID_, &place);
 xctx->netlist_count = 0;
 if(global && !veriloga_use_again()) veriloga_empty_say(); /* issue 2431 */
 if(!(global && veriloga_use_again())) /* R521: the second pass says what there is to say */
   tclvareval("show_infotext ", my_itoa(err), NULL); /* critical error: force ERC window showing */
 exit_code = err ? 10 : 0;
 /* issue 1916: a current-level run reads nothing back with pop_undo(4, 0), so the step
  * push_undo() made above is taken off here (undo_push_drop(), netlist.c): the user's next
  * Undo takes their last edit, and what they had undone can still be redone */
 if(!global) undo_push_drop(undo_ptrs);
 /* R521: a cell with a Verilog-A view was used by a placement met behind the cell's own turn,
  * so its block stands in this pass's file with nothing inside: the pass is run ONCE more by
  * itself, knowing what this one used, and the answer and the file are the second pass's (its
  * messages too: statusmsg("",2) above clears the first pass's; the dialogs of a schematic that
  * is not there were shown already) */
 i = global ? veriloga_use_end() : 0;
 undo_shield_pop(undo_saved); /* issue 0498: every exit path, I6 */
 if(i) return global_spice_netlist(global, 0);
 return err;
}

/* issue 2431: the subcircuits the placements of a pass call (veriloga_cell_mark()): one entry
 * for {the block the placement is in, "" for the sheet the netlist is made for; the subcircuit
 * called; the placement's symbol and its `schematic`}, the first placement met. */
typedef struct {
  char *from, *to, *sym, *sch;
  char *who;        /* `x2 of lb/vamp.sym on the sheet t.sch` */
  char *inst;       /* `x2` */
  int missing;      /* the schematic the placement names is not there */
  int def;          /* the placement has a spice_sym_def of its own */
  int reached;      /* the block it is in is itself called, from the top down */
} Veriloga_call;
static Veriloga_call *veriloga_calls = NULL;
static int veriloga_ncalls = 0, veriloga_maxcalls = 0;
static int veriloga_calls_on = 0;           /* the list is being made */
static Str_hashtable veriloga_calls_met = {NULL, 0};
static const char *veriloga_from = "";      /* the block whose sheet spice_netlist() is on */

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

/* What the five formats call the block, the attribute of the symbol that carries the block's
 * own text, and the one that leaves the block out of that format's netlist (the cure for a
 * cell that is described elsewhere). tEDAx has neither: default_schematic=ignore leaves the
 * block out of EVERY format, and the sentence says so. */
static void empty_block_words(int fmt, const char **block, const char **def, const char **attr)
{
  switch(fmt) {
    case CAD_SPECTRE_NETLIST: *block = "subckt"; *def = "spectre_sym_def"; *attr = "spectre_primitive=true"; break;
    case CAD_VERILOG_NETLIST: *block = "module"; *def = "verilog_sym_def"; *attr = "verilog_primitive=true"; break;
    case CAD_VHDL_NETLIST:    *block = "entity"; *def = "vhdl_sym_def"; *attr = "vhdl_primitive=true"; break;
    case CAD_TEDAX_NETLIST:   *block = "block"; *def = NULL; *attr = "default_schematic=ignore"; break;
    default:                  *block = "subcircuit"; *def = "spice_sym_def"; *attr = "spice_primitive=true"; break;
  }
}

/* The cell's Verilog-A view, for a symbol whose schematic is not there: "" when it has none.
 * Asked only for such a symbol. */
static const char *veriloga_use_name(const char *name);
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
  const char *block, *def, *attr, *name;
  char *view = NULL, *msg = NULL;
  int lvs;

  if(!xctx || i < 0 || i >= xctx->symbols || !block_schematic_missing(filename)) return;
  lvs = (fmt == CAD_SPICE_NETLIST && tclgetboolvar("lvs_netlist"));
  empty_block_words(fmt, &block, &def, &attr);
  name = xctx->sym[i].name ? xctx->sym[i].name : "";
  my_strdup2(_ALLOC_ID_, &view, empty_block_view(name));
  if(fmt == CAD_SPICE_NETLIST && !lvs && view && view[0]) {
    /* a SPICE netlist takes the cell's Verilog-A view for a block that a placement netlists
     * from (issue 2405). This block is written as it always was because NO placement does
     * (each names a schematic of its own, or is left out of the netlist): nothing is lacking */
    my_free(_ALLOC_ID_, &view);
    return;
  }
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
  /* (not in a flat netlist, which refuses a cell that netlists from its view: issue 2405) */
  if(fmt == CAD_SPICE_NETLIST && !lvs && !(view && view[0]) && !tclgetboolvar("flat_netlist"))
    my_mstrcat(_ALLOC_ID_, &msg, " give the cell a Verilog-A view, or", NULL);
  if(def)
    my_mstrcat(_ALLOC_ID_, &msg, " write the ", block, " into ", def, " on the symbol, or", NULL);
  my_mstrcat(_ALLOC_ID_, &msg, " set ", attr, " on the symbol if the cell is described in a file "
    "that the netlist includes (no ", block, " is written then", def ? "" : ", in any format", ").", NULL);
  statusmsg(msg, 2);
  my_free(_ALLOC_ID_, &msg);
  my_free(_ALLOC_ID_, &view);
}

/* For `xschem check_schematic` (File > Check and Save): the same line for every symbol of
 * THIS sheet whose block the netlister of the sheet's format would write with nothing
 * inside. It asks what the loop over the symbols in global_*_netlist() and the head of the
 * format's block writer ask, in their order; the netlister itself is not run. A SPICE
 * netlist that is not for LVS takes a cell's Verilog-A view (issue 2405): nothing is
 * lacking there, but for what issue 2431's line says (veriloga_empty_one(), told of the
 * placements of THIS sheet). Not seen from here: a block met only below this sheet, and a schematic
 * that one placement names for itself (the `schematic` attribute; the netlister makes a
 * symbol of its own for it). */
void erc_empty_blocks(void)
{
  int i, j, fmt, lvs_ignore, lvs_netlist, called = 0;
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
    /* (the symbol's index is spelled on this line for row P3 of test_vhdl_component_index_1611) */
    if(strcmp(xctx->sym[i].type, "subcircuit") || !check_lib(1, abs_path)) continue;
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
    if(fmt == CAD_SPICE_NETLIST && !lvs_netlist && empty_block_view(xctx->sym[i].name)[0]) {
      if(!called) { /* issue 2431: what the placements of this sheet call */
        called = 1;
        veriloga_calls_free();
        veriloga_calls_on = 1;
        for(j = 0; j < xctx->instances; ++j) {
          if(xctx->inst[j].ptr < 0 || skip_instance(j, 1, lvs_ignore)) continue;
          prop = xctx->sym[xctx->inst[j].ptr].type;
          if(prop && !strcmp(prop, "subcircuit")) veriloga_cell_mark(j);
        }
      }
      /* the view is taken where a placement netlists from the symbol itself */
      if(!veriloga_calls_own(xctx->sym[i].name)) veriloga_empty_one(xctx->sym[i].name);
      continue;
    }
    netlist_empty_block_say(i, filename, fmt);
  }
  if(called) veriloga_calls_free();
  str_hash_free(&table);
  my_free(_ALLOC_ID_, &abs_path);
  my_free(_ALLOC_ID_, &cell);
}


/* ISSUE 2405, the repair pass (R449): THE VIEW IS ASKED ONLY FOR A BLOCK THAT A PLACEMENT
 * NETLISTS FROM. A symbol's own block is written for every symbol a sheet holds, also when
 * each of its placements names a schematic of its own (`schematic=` on the placement) or is
 * left out of the netlist: then nothing uses the block, the code before wrote it with nothing
 * inside, and so it is written now, with no compile, no refusal and no word.
 * veriloga_use: the symbols a placement of THIS pass netlists from (spice_netlist() marks
 *   one at the placement's own line, so a sheet's placements are known before the turn of the
 *   symbols it brought in).
 * veriloga_empty: the symbols with a view whose block was written unasked in this pass.
 * R521: a symbol's turn can come before the first placement that uses it (a sheet above
 *   places it only with a schematic of its own or switched off, a sheet read later places it
 *   plainly): its block is then in the file with nothing inside. The placement's line sets
 *   veriloga_late, and global_spice_netlist() runs the whole pass once more with
 * veriloga_known: what the first pass used. The second pass walks the same sheets (a block
 *   written unasked has no sheet below it), so it uses what the first one used; should it
 *   still meet a block written with nothing inside, the placement's line says one `Error:`
 *   sentence and the netlist counts as failed.
 * Nothing of this is left between two netlists (the tables are freed where the netlist ends,
 * as model_table is; row V2 of test_own_hilight_stays_1918 reads the memory left at exit
 * after a hierarchical netlist), and nothing is remembered from one netlist to the next. */
static Str_hashtable veriloga_use = {NULL, 0};
static Str_hashtable veriloga_empty = {NULL, 0};
static Str_hashtable veriloga_known = {NULL, 0};
/* (veriloga_empty's value: the symbol's name as the sheet has it, issue 2431) */
static int veriloga_late = 0;   /* this pass met a placement of a block written with nothing inside */
static int veriloga_second = 0; /* the pass under way (or about to start) is the second one */

static void veriloga_use_begin(void)
{
  if(veriloga_use.table) str_hash_free(&veriloga_use);
  if(veriloga_empty.table) str_hash_free(&veriloga_empty);
  veriloga_calls_free();
  if(!veriloga_second && veriloga_known.table) str_hash_free(&veriloga_known);
  str_hash_init(&veriloga_use, HASHSIZE);
  str_hash_init(&veriloga_empty, HASHSIZE);
  veriloga_calls_on = 1;
  veriloga_late = 0;
}

/* everything let go (the end of a netlist, and a pass that could not start) */
static void veriloga_use_drop(void)
{
  if(veriloga_use.table) str_hash_free(&veriloga_use);
  if(veriloga_empty.table) str_hash_free(&veriloga_empty);
  veriloga_calls_free();
  if(veriloga_known.table) str_hash_free(&veriloga_known);
  veriloga_late = 0;
  veriloga_second = 0;
}

/* is the pass under way to be run once more? */
static int veriloga_use_again(void)
{
  return veriloga_late && !veriloga_second;
}

/* the pass is whole. Answers 1 when it is to be run once more: what it used is then kept
 * for the second pass (veriloga_known), and everything else is let go. */
static int veriloga_use_end(void)
{
  if(veriloga_use_again()) {
    if(veriloga_known.table) str_hash_free(&veriloga_known);
    veriloga_known = veriloga_use; /* the table changes hands */
    veriloga_use.table = NULL;
    veriloga_use.size = 0;
    if(veriloga_empty.table) str_hash_free(&veriloga_empty);
    veriloga_calls_free();
    veriloga_late = 0;
    veriloga_second = 1;
    return 1;
  }
  veriloga_use_drop();
  return 0;
}

/* ISSUE 2425: the name a symbol has in the three tables: its own without `.sym`. A sheet can
 * hold `lib/cell` (as the Library Manager places it) and `lib/cell.sym` for ONE symbol, and the
 * name changes DURING a netlist: the top sheet is written to the undo file and read back before
 * the blocks come up, and for a sheet of file version 1.0 (or with no version line) save_inst()
 * puts `.sym` on every name. The placement was marked as `lib/cell`, the block asked for
 * `lib/cell.sym`: it was written with nothing inside, as one that no placement uses.
 * ISSUE 2431: a name with a `./` or `../` in it is taken by the file it leads to, which
 * abs_sym_path() finds from the working folder and the search path: the same all through a
 * netlist, so one name never has two keys. */
static const char *veriloga_use_name(const char *name)
{
  static char key[PATH_MAX];
  size_t len;

  if(strstr(name, "./")) my_strncpy(key, rel_sym_path(abs_sym_path(name, "")), S(key));
  else my_strncpy(key, name, S(key));
  len = strlen(key);
  if(len > 4 && !strcmp(key + len - 4, ".sym")) key[len - 4] = '\0';
  return key;
}

static int veriloga_use_known(const char *name)
{
  if(!name || !veriloga_use.table) return 1; /* no netlist of the whole hierarchy under way: ask */
  name = veriloga_use_name(name);
  if(str_hash_lookup(&veriloga_use, name, "", XLOOKUP)) return 1;
  /* used by the first pass of this netlist */
  if(veriloga_known.table && str_hash_lookup(&veriloga_known, name, "", XLOOKUP)) return 1;
  return 0;
}

/* a placement that netlists from the symbol's own block. When that block was written with
 * nothing inside before this placement was met: the first pass notes it (the pass is run once
 * more); the second pass answers 1 and says the sentence. */
static int veriloga_use_mark(const char *name)
{
  char *msg = NULL;
  const char *key;

  if(!name || !veriloga_use.table) return 0;
  key = veriloga_use_name(name); /* issue 2425 */
  if(str_hash_lookup(&veriloga_use, key, "", XLOOKUP)) return 0;
  str_hash_lookup(&veriloga_use, key, "", XINSERT);
  if(!veriloga_empty.table || !str_hash_lookup(&veriloga_empty, key, "", XLOOKUP)) return 0;
  if(!veriloga_second) {
    veriloga_late = 1;
    return 0;
  }
  my_mstrcat(_ALLOC_ID_, &msg, "Error: Symbol ", name, ": the cell has no schematic and a Verilog-A view, "
    "and its subcircuit was written with nothing inside before a placement that uses it was met, in a "
    "second pass over the sheets too. The netlist is not right: place the cell once on the top sheet "
    "(a placement that netlists from the cell's own symbol), then netlist again.", NULL);
  statusmsg(msg, 2);
  my_free(_ALLOC_ID_, &msg);
  tcleval("lappend ::veriloga_refused {a cell with a Verilog-A view was met too late in two passes}");
  return 1;
}

/* ISSUE 2431: A CELL WITH A VERILOG-A VIEW IS NOT WRITTEN EMPTY WITHOUT A WORD.
 * veriloga_use goes by the symbol, and a netlist holds ONE subcircuit of a name. So the block
 * of `la/vamp`, whose placements name a schematic elsewhere, was written with nothing inside
 * as one that nothing uses, and it was the block that a placement of `lb/vamp` called; the
 * same where a placement's `schematic` attribute names the cell's own schematic, which is not
 * there. The netlist stays what it was: filling the
 * block could take the wrong library's model. One line says it, for a block that is empty,
 * whose cell has a view and that something calls.
 *
 * A call counts only where the block it stands in is called itself, from the top sheet down: a
 * block that only a switched-off placement brings in is written, and nothing uses it. */
static void veriloga_calls_free(void)
{
  int i;

  for(i = 0; i < veriloga_ncalls; ++i) {
    my_free(_ALLOC_ID_, &veriloga_calls[i].from);
    my_free(_ALLOC_ID_, &veriloga_calls[i].to);
    my_free(_ALLOC_ID_, &veriloga_calls[i].sym);
    my_free(_ALLOC_ID_, &veriloga_calls[i].sch);
    my_free(_ALLOC_ID_, &veriloga_calls[i].who);
    my_free(_ALLOC_ID_, &veriloga_calls[i].inst);
  }
  if(veriloga_calls) my_free(_ALLOC_ID_, &veriloga_calls);
  veriloga_ncalls = veriloga_maxcalls = 0;
  if(veriloga_calls_met.table) str_hash_free(&veriloga_calls_met);
  veriloga_calls_on = 0;
}

/* placement `inst` of the sheet in the context calls a subcircuit */
static void veriloga_cell_mark(int inst)
{
  char *to = NULL, *sch = NULL, *key = NULL;
  const char *sym;
  int def;
  Veriloga_call *c;

  if(!veriloga_calls_on || xctx->inst[inst].ptr < 0) return;
  sym = xctx->sym[xctx->inst[inst].ptr].name;
  my_strdup2(_ALLOC_ID_, &sch, get_tok_value(xctx->inst[inst].prop_ptr, "schematic", 0));
  if(sch[0]) my_strdup2(_ALLOC_ID_, &to, get_sym_name(inst, 0, 0, 0));
  else my_strdup2(_ALLOC_ID_, &to, get_cell(sym, 0));
  def = get_tok_value(xctx->inst[inst].prop_ptr, "spice_sym_def", 0)[0] != '\0';
  my_mstrcat(_ALLOC_ID_, &key, veriloga_from, "\n", to, "\n", sym, "\n", sch, def ? "\n1" : "", NULL);
  if(!veriloga_calls_met.table) str_hash_init(&veriloga_calls_met, HASHSIZE);
  if(to[0] && !str_hash_lookup(&veriloga_calls_met, key, "", XLOOKUP)) {
    str_hash_lookup(&veriloga_calls_met, key, "", XINSERT);
    if(veriloga_ncalls >= veriloga_maxcalls) {
      veriloga_maxcalls += 256;
      my_realloc(_ALLOC_ID_, &veriloga_calls, veriloga_maxcalls * sizeof(Veriloga_call));
    }
    c = veriloga_calls + veriloga_ncalls++;
    memset(c, 0, sizeof(Veriloga_call));
    my_strdup2(_ALLOC_ID_, &c->from, veriloga_from);
    my_strdup2(_ALLOC_ID_, &c->to, to);
    my_strdup2(_ALLOC_ID_, &c->sym, sym);
    my_strdup2(_ALLOC_ID_, &c->sch, sch);
    my_strdup2(_ALLOC_ID_, &c->inst, xctx->inst[inst].instname ? xctx->inst[inst].instname : "");
    my_mstrcat(_ALLOC_ID_, &c->who, c->inst, " of ", sym, sch[0] ? " with schematic=" : "", sch,
      " on the sheet ", get_cell_w_ext(xctx->current_name, 0), NULL);
    c->def = def;
    if(sch[0]) {
      char filename[PATH_MAX];
      get_sch_from_sym(filename, xctx->sym + xctx->inst[inst].ptr, inst, 0);
      c->missing = block_schematic_missing(filename);
      /* (`schematic=la/vamp`, with no `.sch`) */
      if(!c->missing && !is_generator(filename)) {
        char *full = NULL;
        my_strdup2(_ALLOC_ID_, &full, add_ext(filename, ".sch"));
        c->missing = block_schematic_missing(abs_sym_path(full, ""));
        my_free(_ALLOC_ID_, &full);
      }
    }
  }
  my_free(_ALLOC_ID_, &key);
  my_free(_ALLOC_ID_, &to);
  my_free(_ALLOC_ID_, &sch);
}

/* does a placement netlist from the symbol `name` itself? (Check and Save) */
static int veriloga_calls_own(const char *name)
{
  int i;
  char *key = NULL;

  my_strdup2(_ALLOC_ID_, &key, veriloga_use_name(name));
  for(i = 0; i < veriloga_ncalls; ++i)
    if(!veriloga_calls[i].sch[0] && !strcmp(veriloga_use_name(veriloga_calls[i].sym), key)) break;
  my_free(_ALLOC_ID_, &key);
  return i < veriloga_ncalls;
}

/* which calls stand in a block that is called itself (or on the top sheet) */
static void veriloga_calls_reach(void)
{
  int i, more = 1;
  Str_hashtable met = {NULL, 0};

  str_hash_init(&met, HASHSIZE);
  while(more) {
    more = 0;
    for(i = 0; i < veriloga_ncalls; ++i) {
      Veriloga_call *c = veriloga_calls + i;
      if(c->reached || (c->from[0] && !str_hash_lookup(&met, c->from, "", XLOOKUP))) continue;
      c->reached = more = 1;
      str_hash_lookup(&met, c->to, "", XINSERT);
    }
  }
  str_hash_free(&met);
}

/* are the two symbols one file (two names, a symbolic link)? */
static int veriloga_one_symbol(const char *a, const char *b)
{
  struct stat sa, sb;
  char *key = NULL;
  int r;

  my_strdup2(_ALLOC_ID_, &key, veriloga_use_name(a));
  r = !strcmp(key, veriloga_use_name(b));
  my_free(_ALLOC_ID_, &key);
  if(!r && !stat(abs_sym_path(a, ".sym"), &sa) && !stat(abs_sym_path(b, ".sym"), &sb))
    r = sa.st_ino == sb.st_ino && sa.st_dev == sb.st_dev && sa.st_ino != 0;
  return r;
}

/* The line for the symbol `name`, whose block is empty: what is empty and which placement calls
 * it, a placement of another symbol before one of this. ONE advice, and only where following it
 * is enough and leads to no other fault (the wrong library's body in the block, which nothing
 * says): every call is a plain placement of one other cell, or every call is a placement of
 * this symbol that names a schematic that is not there. A flat netlist takes no Verilog-A view
 * and gets none. No word `instance`: see netlist_empty_block_say(). */
static void veriloga_empty_one(const char *name)
{
  int i, other = 1, own = 1;
  Veriloga_call *c, *say = NULL, *first = NULL;
  char *msg = NULL, *cell = NULL;

  my_strdup2(_ALLOC_ID_, &cell, get_cell(name, 0));
  if(veriloga_ncalls && !veriloga_calls[0].reached) veriloga_calls_reach();
  for(i = 0; i < veriloga_ncalls; ++i) {
    int same;
    c = veriloga_calls + i;
    if(!c->reached || strcmp(c->to, cell)) continue;
    same = veriloga_one_symbol(c->sym, name);
    if(!say) say = c;
    if(!same && !first) first = c;
    if(same || c->sch[0] || !veriloga_one_symbol(c->sym, first->sym)) other = 0;
    if(!same || !c->sch[0] || !c->missing || c->def) own = 0;
  }
  if(first) say = first;
  if(say) {
    my_mstrcat(_ALLOC_ID_, &msg, "Warning: Symbol ", name, ": its subcircuit '", cell, "' has nothing inside, and ",
      say->who, " calls it.", NULL);
    if(say->missing && !say->def) my_mstrcat(_ALLOC_ID_, &msg, " That schematic is not there.", NULL);
    if(!tclgetboolvar("flat_netlist")) {
      if(other) my_mstrcat(_ALLOC_ID_, &msg,
        " A netlist holds one subcircuit of a name: rename one of the two cells.", NULL);
      else if(own) my_mstrcat(_ALLOC_ID_, &msg, " Take the schematic attribute off ", say->inst,
        " (the cell's Verilog-A view is netlisted then), or draw the schematic.", NULL);
    }
    statusmsg(msg, 2);
    my_free(_ALLOC_ID_, &msg);
  }
  my_free(_ALLOC_ID_, &cell);
}

/* at the end of a netlist */
static void veriloga_empty_say(void)
{
  int i;
  Str_hashentry *e;

  if(!veriloga_empty.table) return;
  for(i = 0; i < veriloga_empty.size; ++i) for(e = veriloga_empty.table[i]; e; e = e->next) {
    /* used by a placement of its own: the second pass has said its `Error:` line */
    if(!str_hash_lookup(&veriloga_use, e->token, "", XLOOKUP)) veriloga_empty_one(e->value);
  }
}

/* ISSUE 2433: TWO CELLS OF ONE NAME SHARE ONE BLOCK OF THE NETLIST: SAID. A netlist holds one
 * block of a name (the table of the names met in each global_*_netlist()): the first symbol of
 * a name is written, and every later one is passed over, whichever library it is of. A sheet
 * that uses `la/amp` and `lb/amp` ran both placements on the first one's schematic, with no
 * word. The netlist stays what it was; one line for a name says which placement calls a block
 * that is not its own, and where both come from.
 *
 * All five formats go through here: name_share_call() for each placement as its line is
 * written, name_share_block() for each name that enters the table, name_share_say() when all
 * blocks are written and the symbols are still there. Check and Save asks the same of the sheet
 * in the window (erc_name_share()).
 *
 * What is NOT said: a symbol passed over that no placement of a used block calls; a placement whose
 * line names no block of the netlist (share_call_text()); a second name of the same files (a relative
 * path, a symbolic link, a schematic placed as a symbol); a copy that gives the same block
 * (share_same_text()), and one whose parameters differ where the netlist is right all the same
 * (share_params()): the block written does for it what its own would. */
typedef struct {
  char *from;    /* the block the placement stands in, "" for the sheet the netlist is made for */
  char *to;      /* the block it calls */
  char *sym;     /* the symbol whose block that would be: its own, or the one made for its `schematic` */
  char *base;    /* its symbol */
  char *attr;    /* its `schematic` attribute */
  char *file;    /* the file that attribute names, "" when it is not there */
  char *inst, *sheet;
  char *text;    /* what its line is made from (share_call_text()) */
  int named;     /* that text names the cell */
  int reached, differs;
  int wrong;     /* it calls a block that is not its own (kept, where `differs` is taken off) */
} Share_call;

/* what `differs` says of a call */
#define SHARE_PLACE 1    /* the two blocks come from two places */
#define SHARE_PINS 2     /* one schematic, the pins of two symbols */
#define SHARE_NONE 3     /* the first cell of the name writes no block */
#define SHARE_OUTSIDE 4  /* the cell called writes none: it is described outside the netlist */
#define SHARE_PARAMS 5   /* one schematic, the parameters of two symbols */

typedef struct {
  int sym;                /* the symbol whose pins and parameters the block has */
  const char *base;       /* the name of the symbol's own cell */
  const char *def;        /* the block's own text (spice_sym_def...), or "" */
  int missing;            /* `place` is not there */
  int chosen;             /* a `schematic` attribute of a placement names it */
  char place[PATH_MAX];   /* the schematic, or the Verilog-A view that is netlisted in its place */
} Share_src;

static Share_call *share_calls = NULL;
static int share_ncalls = 0, share_maxcalls = 0;
static int share_on = 0;
static int share_fmt = 0;
static char *share_from = NULL;                    /* the block being written */
static Int_hashtable share_met = {NULL, 0};        /* the calls listed */
static Int_hashtable share_blocks = {NULL, 0};     /* name -> symbol the block was written from */
static int *share_of_inst = NULL;                  /* Check and Save: the call each placement makes, or -1 */

void name_share_free(void)
{
  int i;

  for(i = 0; i < share_ncalls; ++i) {
    my_free(_ALLOC_ID_, &share_calls[i].from);
    my_free(_ALLOC_ID_, &share_calls[i].to);
    my_free(_ALLOC_ID_, &share_calls[i].sym);
    my_free(_ALLOC_ID_, &share_calls[i].base);
    my_free(_ALLOC_ID_, &share_calls[i].attr);
    my_free(_ALLOC_ID_, &share_calls[i].file);
    my_free(_ALLOC_ID_, &share_calls[i].inst);
    my_free(_ALLOC_ID_, &share_calls[i].sheet);
    my_free(_ALLOC_ID_, &share_calls[i].text);
  }
  if(share_calls) my_free(_ALLOC_ID_, &share_calls);
  if(share_from) my_free(_ALLOC_ID_, &share_from);
  if(share_met.table) int_hash_free(&share_met);
  if(share_blocks.table) int_hash_free(&share_blocks);
  share_ncalls = share_maxcalls = 0;
  share_on = 0;
}

/* `fmt`: the format of the netlist. A netlist of one level writes no block: nothing is noted. */
void name_share_begin(int fmt, int global)
{
  name_share_free();
  if(!global) return;
  share_fmt = fmt;
  share_on = 1;
  int_hash_init(&share_met, HASHSIZE);
  int_hash_init(&share_blocks, HASHSIZE);
  my_strdup2(_ALLOC_ID_, &share_from, "");
}

/* the name a symbol is looked up by: a sheet can hold `lib/cell` and `lib/cell.sym` for one symbol,
 * and an old sheet's names get `.sym` during the netlist (issue 2425); a generator's name comes out of
 * get_sym_name() with its dots replaced */
static const char *share_key(const char *name)
{
  static char key[PATH_MAX];
  size_t len;

  my_strncpy(key, get_cell_w_ext(name, 9999), S(key));
  len = strlen(key);
  if(len > 4 && !strcmp(key + len - 4, ".sym")) key[len - 4] = '\0';
  return key;
}

/* does `s` hold the word `word`? A name in front of a `=` is the name of an attribute and none. */
static int share_word(const char *s, const char *word)
{
  const char *p;
  size_t n = strlen(word);

  for(p = s; n && (p = strstr(p, word)); p += n) {
    int a = p > s ? (unsigned char)p[-1] : ' ', b = (unsigned char)p[n];
    if(!isalnum(a) && a != '_' && !isalnum(b) && b != '_' && b != '=') return 1;
  }
  return 0;
}

/* What the line of placement `inst` is made from: its format, or, where a VHDL or a Verilog netlist
 * writes the line by itself, the attributes the placement has (those of its symbol's parameters are
 * handed on). 0: no line is written, or one that calls no block (`verilog_format="assign ..."`).
 * `*named`: the line names the cell. */
static int share_call_text(int inst, const char *to, char **text, int *named)
{
  const char *def, *attr = NULL, *props[2];
  int i, k, spice = share_fmt == CAD_SPICE_NETLIST || share_fmt == CAD_SPECTRE_NETLIST;

  def = share_fmt == CAD_SPICE_NETLIST ? "format" : share_fmt == CAD_SPECTRE_NETLIST ? "spectre_format" :
        share_fmt == CAD_VERILOG_NETLIST ? "verilog_format" : share_fmt == CAD_VHDL_NETLIST ? "vhdl_format" :
        "tedax_format";
  if(share_fmt != CAD_TEDAX_NETLIST)
    attr = spice && tclgetboolvar("lvs_netlist") ? "lvs_format" : xctx->custom_format;
  if(!attr) attr = def;
  props[0] = xctx->inst[inst].prop_ptr;
  props[1] = xctx->sym[xctx->inst[inst].ptr].prop_ptr;
  my_strdup2(_ALLOC_ID_, text, "");
  for(k = 0; k < 2; ++k) {
    for(i = 0; i < 2; ++i) {
      my_strdup2(_ALLOC_ID_, text, get_tok_value(props[i], attr, 2));
      if(xctx->tok_size) break;
    }
    if(i < 2 || !strcmp(attr, def)) break;
    attr = def;
  }
  *named = 1;
  if((*text)[0]) {
    *named = strstr(*text, "@sym") || share_word(*text, to);
    return spice || *named;
  }
  if(spice) return 0;
  if(share_fmt != CAD_TEDAX_NETLIST) my_strdup2(_ALLOC_ID_, text, list_tokens(props[0], 0));
  return 1;
}

/* placement `inst` of the sheet in the context is written. The number of its call, -1 for none. */
int name_share_call(int inst)
{
  char *attr = NULL, *key = NULL, *sym = NULL, *text = NULL, *to = NULL;
  const char *base, *type;
  int made, named, r = -1;
  Share_call *c;
  Int_hashentry *e;

  if(!share_on || xctx->inst[inst].ptr < 0) return -1;
  type = xctx->sym[xctx->inst[inst].ptr].type;
  base = xctx->sym[xctx->inst[inst].ptr].name;
  if(!type || strcmp(type, "subcircuit") || !base) return -1;
  my_strdup2(_ALLOC_ID_, &attr, get_tok_value(xctx->inst[inst].prop_ptr, "schematic", 0));
  /* a copy that is specialised for its settings (issue 1201) has a block of its own too */
  made = attr[0] || (!xctx->tok_size && auto_spec_name(inst));
  my_strdup2(_ALLOC_ID_, &sym, made ? get_sym_name(inst, 9999, 1, 0) : base);
  my_strdup2(_ALLOC_ID_, &to, get_cell(sym, 0));
  if(share_call_text(inst, to, &text, &named)) {
    my_mstrcat(_ALLOC_ID_, &key, share_from, "\n", base, "\n", sym, made ? "\n1\n" : "\n0\n", text, NULL);
    e = int_hash_lookup(&share_met, key, share_ncalls, XINSERT_NOREPLACE);
    if(e) r = e->value;
  }
  if(key && r < 0) {
    r = share_ncalls;
    if(share_ncalls >= share_maxcalls) {
      share_maxcalls += 256;
      my_realloc(_ALLOC_ID_, &share_calls, share_maxcalls * sizeof(Share_call));
    }
    c = share_calls + share_ncalls++;
    memset(c, 0, sizeof(Share_call));
    my_strdup2(_ALLOC_ID_, &c->from, share_from);
    my_strdup2(_ALLOC_ID_, &c->to, to);
    my_strdup2(_ALLOC_ID_, &c->text, text);
    c->named = named;
    my_strdup2(_ALLOC_ID_, &c->sym, sym);
    my_strdup2(_ALLOC_ID_, &c->base, base);
    my_strdup2(_ALLOC_ID_, &c->attr, attr);
    my_strdup2(_ALLOC_ID_, &c->inst, xctx->inst[inst].instname ? xctx->inst[inst].instname : "");
    my_strdup2(_ALLOC_ID_, &c->sheet, get_cell_w_ext(xctx->current_name, 0));
    my_strdup2(_ALLOC_ID_, &c->file, "");
    if(attr[0]) {
      char filename[PATH_MAX];
      get_sch_from_sym(filename, xctx->sym + xctx->inst[inst].ptr, inst, 0);
      if(!block_schematic_missing(filename)) my_strdup2(_ALLOC_ID_, &c->file, filename);
    }
  }
  my_free(_ALLOC_ID_, &attr);
  if(key) my_free(_ALLOC_ID_, &key);
  my_free(_ALLOC_ID_, &sym);
  my_free(_ALLOC_ID_, &text);
  my_free(_ALLOC_ID_, &to);
  return r;
}

/* the block `cell` is written from symbol `i` (its placements come next) */
void name_share_block(const char *cell, int i)
{
  if(!share_on) return;
  my_strdup2(_ALLOC_ID_, &share_from, cell);
  int_hash_lookup(&share_blocks, cell, i, XINSERT_NOREPLACE);
}

/* does symbol `i` write no block in this format? */
static int share_writes_none(int i)
{
  const char *block, *def, *attr;
  char prim[64], *p;

  if((share_fmt == CAD_SPICE_NETLIST || share_fmt == CAD_SPECTRE_NETLIST) &&
     !get_tok_value(xctx->sym[i].prop_ptr, "format", 0)[0]) return 1;
  if(share_fmt == CAD_TEDAX_NETLIST) return 0;
  empty_block_words(share_fmt, &block, &def, &attr);
  my_strncpy(prim, attr, S(prim));
  if((p = strchr(prim, '='))) *p = '\0';
  return !strboolcmp(get_tok_value(xctx->sym[i].prop_ptr, prim, 0), "true");
}

/* what the block of symbol `i` is made from. `file`: the schematic when it is known, else "";
 * `*def` holds the text s->def points to and is the caller's to free. */
static void share_source(Share_src *s, int i, const char *file, char **def)
{
  const char *block, *defname, *attr;

  empty_block_words(share_fmt, &block, &defname, &attr);
  s->sym = i;
  s->base = xctx->sym[i].base_name ? xctx->sym[i].base_name : xctx->sym[i].name;
  s->chosen = xctx->sym[i].base_name != NULL;
  my_strdup2(_ALLOC_ID_, def, defname ? get_tok_value(xctx->sym[i].prop_ptr, defname, 0) : "");
  s->def = *def;
  if(file[0]) my_strncpy(s->place, file, S(s->place));
  else get_sch_from_sym(s->place, xctx->sym + i, -1, 0);
  s->missing = block_schematic_missing(s->place);
  if(s->missing && !s->def[0] && share_fmt == CAD_SPICE_NETLIST && !tclgetboolvar("lvs_netlist")) {
    const char *view = empty_block_view(xctx->sym[i].name); /* issue 2405 */
    if(view[0]) {
      my_strncpy(s->place, view, S(s->place));
      s->missing = 0;
    }
  }
}

/* the text of a file, NULL when it cannot be read; the caller's to free */
static char *share_read(const char *name)
{
  FILE *f;
  struct stat st;
  char *s = NULL;
  size_t n;

  if(stat(name, &st) || !S_ISREG(st.st_mode) || !(f = fopen(name, "rb"))) return NULL;
  s = my_malloc(_ALLOC_ID_, (size_t)st.st_size + 1);
  n = fread(s, 1, (size_t)st.st_size, f);
  s[n] = '\0';
  fclose(f);
  return s;
}

/* record `s` of a schematic file: is it nothing to a block of this format? Lines, boxes, texts and the
 * like are, the texts for the other formats, and a placement that is not written there: one
 * for the top sheet only (`only_toplevel`: a test bench's own commands in a cell), one that
 * this format ignores, a title, a launcher. A wire's attributes are what the last save made of its
 * labels: they are cut off. */
static int share_record_idle(char *s)
{
  char *sym, *attr, *p;
  char ignore[64];
  const char *cell, *block, *def, *a;
  int depth = 0;

  if(s[0] == 'N') {
    if((p = strchr(s, '{')) && !strstr(p, "ignore")) *p = '\0';
    return 0;
  }
  if(strchr("SFVGE", s[0])) {
    int own = share_fmt == CAD_SPICE_NETLIST ? 'S' : share_fmt == CAD_SPECTRE_NETLIST ? 'F' :
              share_fmt == CAD_VERILOG_NETLIST ? 'V' : share_fmt == CAD_VHDL_NETLIST ? 'G' : 'E';
    return s[0] != own;
  }
  if(s[0] != 'C') return strchr("vKLBPAT", s[0]) != NULL;
  if(!(sym = strchr(s, '{')) || !(p = strchr(sym, '}')) || !(attr = strchr(p, '{'))) return 0;
  *p = '\0';
  cell = get_cell(sym + 1, 0);
  /* (of the library `devices`: a designer's own cell can have such a name) */
  if(!strchr(sym, '/') || strstr(sym, "devices/")) depth = !strcmp(cell, "title") || !strncmp(cell, "title-", 6) || !strcmp(cell, "launcher");
  *p = '}';
  if(depth) return 1;
  /* (the last brace is the record's own) */
  p = attr + strlen(attr) - 1;
  if(p <= attr || *p != '}') return 0;
  *p = '\0';
  if(share_fmt != CAD_VERILOG_NETLIST && share_fmt != CAD_VHDL_NETLIST &&
     !strboolcmp(get_tok_value(attr + 1, "only_toplevel", 0), "true")) depth = 1;
  if(share_fmt == CAD_TEDAX_NETLIST) my_strncpy(ignore, "tedax_ignore", S(ignore));
  else {
    empty_block_words(share_fmt, &block, &def, &a);
    my_strncpy(ignore, a, S(ignore));
    if(strstr(ignore, "_primitive")) my_strncpy(strstr(ignore, "_primitive"), "_ignore", 8);
  }
  if(!strboolcmp(get_tok_value(attr + 1, ignore, 0), "true")) depth = 1;
  *p = '}';
  return depth;
}

static int share_record_cmp(const void *a, const void *b)
{
  return strcmp(*(char * const *)a, *(char * const *)b);
}

/* cuts the text of a schematic file into its records, those that matter to a block, in one order
 * for any order in the file */
static char **share_records(char *s, int *n)
{
  char **r = NULL;
  int size = 0, depth = 0, embedded = 0;
  char *start = s, *p;

  *n = 0;
  for(p = s; ; ++p) {
    if(*p == '\\' && p[1]) { ++p; continue; }
    if(*p == '{') ++depth;
    else if(*p == '}') --depth;
    if(*p && !(*p == '\n' && depth <= 0)) continue;
    {
      int last = !*p;
      char *end = p;
      while(end > start && (end[-1] == '\r' || end[-1] == ' ')) --end;
      *end = '\0';
      if(start[0] == '[') embedded = 1;
      if(start[0] && (embedded || !share_record_idle(start))) {
        if(*n >= size) {
          size += 1024;
          my_realloc(_ALLOC_ID_, &r, size * sizeof(char *));
        }
        r[(*n)++] = start;
      }
      if(start[0] == ']') embedded = 0;
      if(last) break;
      start = p + 1;
      depth = 0;
    }
  }
  if(*n) qsort(r, *n, sizeof(char *), share_record_cmp);
  return r;
}

/* would the two files give one block? A schematic is compared by what is written of it; any other
 * file (a Verilog-A view, a generator) letter for letter. */
static int share_same_text(const char *a, const char *b)
{
  char *s, *t, **r, **q;
  int i, n, m, same = 0;
  size_t l = strlen(a);

  s = share_read(a);
  t = share_read(b);
  if(s && t) {
    same = !strcmp(s, t);
    if(!same && l > 4 && !strcmp(a + l - 4, ".sch")) {
      r = share_records(s, &n);
      q = share_records(t, &m);
      if(n == m) {
        for(i = 0; i < n && !strcmp(r[i], q[i]); ++i) ;
        same = i == n;
      }
      if(r) my_free(_ALLOC_ID_, &r);
      if(q) my_free(_ALLOC_ID_, &q);
    }
  }
  if(s) my_free(_ALLOC_ID_, &s);
  if(t) my_free(_ALLOC_ID_, &t);
  return same;
}

/* do the two give one block: one file, or two of the same content? */
static int share_one_file(const char *a, const char *b)
{
  char fa[PATH_MAX], fb[PATH_MAX], *p;
  struct stat sa, sb;

  if(!strcmp(a, b)) return 1;
  /* a file from the web is not looked at */
  if(is_from_web(a) || is_from_web(b) || is_from_web(xctx->current_dirname)) return 1;
  my_strncpy(fa, a, S(fa));
  my_strncpy(fb, b, S(fb));
  /* two generators: their arguments are in the block's name, which is one */
  if(is_generator(fa) && is_generator(fb)) {
    if((p = strchr(fa, '('))) *p = '\0';
    if((p = strchr(fb, '('))) *p = '\0';
    my_strncpy(fa, abs_sym_path(fa, ""), S(fa));
    my_strncpy(fb, abs_sym_path(fb, ""), S(fb));
    if(!strcmp(fa, fb)) return 1;
  }
  if(stat(fa, &sa) || stat(fb, &sb)) return 0;
  if(sa.st_ino == sb.st_ino && sa.st_dev == sb.st_dev && sa.st_ino != 0) return 1;
  return share_same_text(fa, fb);
}

/* the pins of symbol `i`, in the order a line of the netlist gives them, and the nodes of its `extra` */
static void share_pins(char **s, int i)
{
  int j;
  const char *p;
  char c[2];

  my_strdup2(_ALLOC_ID_, s, "");
  for(j = 0; j < xctx->sym[i].rects[PINLAYER]; ++j) {
    const char *prop = xctx->sym[i].rect[PINLAYER][j].prop_ptr;
    my_mstrcat(_ALLOC_ID_, s, get_tok_value(prop, "name", 0), "\n", NULL);
    my_mstrcat(_ALLOC_ID_, s, get_tok_value(prop, "sim_pinnumber", 0), "\n", NULL);
  }
  c[1] = '\0';
  for(p = get_tok_value(xctx->sym[i].prop_ptr, "extra", 0); (c[0] = *p); ++p)
    if(!isspace((unsigned char)c[0])) my_strcat(_ALLOC_ID_, s, c);
    else if(p[1] && !isspace((unsigned char)p[1])) my_strcat(_ALLOC_ID_, s, " ");
}

/* one value, but for its blanks? */
static int share_same_value(const char *a, const char *b)
{
  for(;; ++a, ++b) {
    while(isspace((unsigned char)*a)) ++a;
    while(isspace((unsigned char)*b)) ++b;
    if(*a != *b) return 0;
    if(!*a) return 1;
  }
}

/* The block of `w` in the netlist and the call `c`, whose own block would be `a`'s, have one schematic and two
 * symbols: which parameters give the call another circuit than its own? `*names` lists them, "" for none.
 * A parameter does where it is not of one value in the two templates, the schematic uses it, and the
 * call does not hand its value to a block that takes it. A value xschem itself puts into the block
 * (`@gain` on a device of the schematic) is the first symbol's whatever a call says. A parameter
 * nobody uses may stand on a call or not: ngspice takes both. */
static void share_params(char **names, const Share_src *w, const Share_src *a, const Share_call *c)
{
  char *text = NULL, *used = NULL, *list = NULL, *extra[2], *vw = NULL, *tok, *save, **r;
  int k, i, n, spice = share_fmt == CAD_SPICE_NETLIST || share_fmt == CAD_SPECTRE_NETLIST;
  size_t l;

  my_strdup2(_ALLOC_ID_, names, "");
  my_strdup2(_ALLOC_ID_, &used, w->def);
  if(!w->def[0] && (text = share_read(w->place))) {
    l = strlen(w->place);
    if(l > 4 && !strcmp(w->place + l - 4, ".sch")) { /* what the block holds of it */
      r = share_records(text, &n);
      for(i = 0; i < n; ++i) { /* not the letter of the record, nor the path of a symbol; a wire has nothing */
        char *q = r[i] + 1, *b;
        if(r[i][0] == 'N') continue;
        if(r[i][0] == 'C' && (b = strchr(q, '{')) && (b = strchr(b, '}')) && (b = strchr(b, '{'))) q = b;
        my_mstrcat(_ALLOC_ID_, &used, q, "\n", NULL);
      }
      if(r) my_free(_ALLOC_ID_, &r);
    } else my_strdup2(_ALLOC_ID_, &used, text);
    my_free(_ALLOC_ID_, &text);
  }
  extra[0] = extra[1] = NULL;
  my_strdup2(_ALLOC_ID_, &extra[0], get_tok_value(xctx->sym[w->sym].prop_ptr, "extra", 0));
  my_strdup2(_ALLOC_ID_, &extra[1], get_tok_value(xctx->sym[a->sym].prop_ptr, "extra", 0));
  for(k = 0; k < 2; ++k) {
    my_strdup2(_ALLOC_ID_, &list, list_tokens(xctx->sym[k ? a->sym : w->sym].templ, 0));
    for(tok = my_strtok_r(list, " ", "", 0, &save); tok; tok = my_strtok_r(NULL, " ", "", 0, &save)) {
      const char *va;
      int in_w, in_a, model = !strcmp(tok, "model") && spice;
      if(!strcmp(tok, "name") || !strcmp(tok, "spiceprefix") || share_word(extra[k], tok)) continue;
      my_strdup2(_ALLOC_ID_, &vw, get_tok_value(xctx->sym[w->sym].templ, tok, 0));
      in_w = xctx->tok_size > 0;
      va = get_tok_value(xctx->sym[a->sym].templ, tok, 0);
      in_a = xctx->tok_size > 0;
      if(k && in_w) continue; /* seen */
      if(in_w && in_a && share_same_value(vw, va)) continue;
      if(!model) { /* (`model` is the name of the block itself) */
        int put = format_uses_token(used, tok);
        if(share_fmt == CAD_TEDAX_NETLIST ? !put : !share_word(used, tok)) continue;
        if(!put && in_w && share_fmt != CAD_TEDAX_NETLIST &&
           (spice ? format_uses_token(c->text, tok) : share_word(c->text, tok))) continue;
      }
      my_mstrcat(_ALLOC_ID_, names, (*names)[0] ? ", " : "", tok, NULL);
    }
  }
  my_free(_ALLOC_ID_, &used);
  my_free(_ALLOC_ID_, &list);
  my_free(_ALLOC_ID_, &extra[0]);
  my_free(_ALLOC_ID_, &extra[1]);
  if(vw) my_free(_ALLOC_ID_, &vw);
}

/* `w` the block in the netlist, `a` the one the call `c` would have: 0 when the call gets its own circuit, else
 * SHARE_PLACE, SHARE_PINS (a VHDL and a Verilog netlist connects by the pins' names: their order is nothing
 * there) or SHARE_PARAMS, with the parameters in `*names` */
static int share_differ(const Share_src *w, const Share_src *a, const Share_call *c, char **names)
{
  char *x = NULL, *y = NULL;
  int one, r = 0;

  one = veriloga_one_symbol(w->base, a->base);
  /* one cell, placed twice (a name that is a relative path can lead to another place beside the symbol) */
  if(one && !w->chosen && !a->chosen) return 0;
  if(!one && (w->def[0] || a->def[0])) {
    if(strcmp(w->def, a->def)) return SHARE_PLACE;
  } else if(!(w->def[0] && !strcmp(w->def, a->def))) {
    if(!(w->missing && a->missing) && !share_one_file(w->place, a->place)) return SHARE_PLACE;
  }
  if(one) return 0;
  if(share_fmt != CAD_VERILOG_NETLIST && share_fmt != CAD_VHDL_NETLIST) {
    share_pins(&x, w->sym);
    share_pins(&y, a->sym);
    if(strcmp(x, y)) r = SHARE_PINS;
    my_free(_ALLOC_ID_, &x);
    my_free(_ALLOC_ID_, &y);
  }
  if(!r) {
    share_params(names, w, a, c);
    if((*names)[0]) r = SHARE_PARAMS;
  }
  return r;
}

/* the source of call `c`, `i` its symbol and `b` that of its cell. A `schematic` attribute that names
 * no file gives the cell's own schematic under a new name. */
static void share_call_source(Share_src *s, const Share_call *c, int i, int b, char **def)
{
  int own = i >= 0 && !strcmp(share_key(xctx->sym[i].base_name ? xctx->sym[i].base_name : xctx->sym[i].name), c->base);

  share_source(s, own ? i : b, c->file, def);
  s->base = xctx->sym[b].name;
  s->chosen = c->attr[0] != '\0';
}

static void share_place(char **msg, const Share_src *s)
{
  const char *block, *def, *attr;

  empty_block_words(share_fmt, &block, &def, &attr);
  if(s->def[0]) my_mstrcat(_ALLOC_ID_, msg, "the text in ", def, " of ", s->base, NULL);
  else my_mstrcat(_ALLOC_ID_, msg, s->place, s->missing ? " (which is not there)" : "", NULL);
}

/* The lines. Said while the symbols the blocks were written from are still in the context.
 * No word `instance`: see netlist_empty_block_say(). */
void name_share_say(void)
{
  int i, j, any = 0, more = 1;
  Int_hashtable names = {NULL, 0}, met = {NULL, 0};
  Int_hashentry *e;
  char *key = NULL, *da = NULL, *db = NULL, *names_of = NULL;
  int *isym, *ibase;
  Share_src a, w;

  if(!share_on || !share_ncalls) return;
  isym = my_calloc(_ALLOC_ID_, share_ncalls, sizeof(int));
  ibase = my_calloc(_ALLOC_ID_, share_ncalls, sizeof(int));
  int_hash_init(&names, HASHSIZE);
  for(i = 0; i < xctx->symbols; ++i)
    if(xctx->sym[i].name) int_hash_lookup(&names, share_key(xctx->sym[i].name), i, XINSERT_NOREPLACE);
  for(i = 0; i < share_ncalls; ++i) {
    Share_call *c = share_calls + i;
    int outside;
    if(!(e = int_hash_lookup(&share_blocks, c->to, 0, XLOOKUP))) continue;
    j = e->value;
    e = int_hash_lookup(&names, share_key(c->base), 0, XLOOKUP);
    ibase[i] = e ? e->value : -1;
    e = int_hash_lookup(&names, share_key(c->sym), 0, XLOOKUP);
    isym[i] = e ? e->value : -1;
    if(ibase[i] < 0) continue;
    /* its own block, as nearly every call */
    if(!c->attr[0] && isym[i] == j && !xctx->sym[j].base_name) continue;
    outside = share_writes_none(ibase[i]) ||
      (!c->attr[0] && !strcmp(get_tok_value(xctx->sym[ibase[i]].prop_ptr, "default_schematic", 0), "ignore"));
    if(outside && (!c->named || share_writes_none(j))) continue;
    my_strdup2(_ALLOC_ID_, &key, share_key(c->base));
    my_strdup2(_ALLOC_ID_, &c->base, key);
    if(isym[i] == j && xctx->sym[j].base_name && !strcmp(share_key(xctx->sym[j].base_name), c->base)) continue;
    share_source(&w, j, "", &da);
    share_call_source(&a, c, isym[i], ibase[i], &db);
    if(share_writes_none(j)) c->differs = SHARE_NONE;
    else c->differs = share_differ(&w, &a, c, &names_of);
    if(outside) { /* a file outside the netlist describes it; its schematic, where it has one, tells whether as this block */
      if(veriloga_one_symbol(w.base, a.base) || (!c->differs && !a.missing)) c->differs = 0;
      else c->differs = SHARE_OUTSIDE;
    }
    if(c->differs) any = 1;
  }
  int_hash_free(&names);
  if(any) {
    /* a call counts where the block it stands in is called itself, from the top sheet down */
    int_hash_init(&met, HASHSIZE);
    while(more) {
      more = 0;
      for(i = 0; i < share_ncalls; ++i) {
        Share_call *c = share_calls + i;
        if(c->reached || (c->from[0] && !int_hash_lookup(&met, c->from, 0, XLOOKUP))) continue;
        c->reached = more = 1;
        int_hash_lookup(&met, c->to, 1, XINSERT_NOREPLACE);
      }
    }
    int_hash_free(&met);
    for(i = 0; i < share_ncalls; ++i) share_calls[i].wrong = share_calls[i].differs && share_calls[i].reached;
  }
  for(i = 0; any && i < share_ncalls; ++i) {
    Share_call *c = share_calls + i;
    const char *block, *defname, *attr;
    char *msg = NULL, *s1 = NULL;
    int k, many = 0, empty = 0;
    if(!c->differs || !c->reached) continue;
    e = int_hash_lookup(&share_blocks, c->to, 0, XLOOKUP);
    j = e->value;
    share_source(&w, j, "", &da);
    share_call_source(&a, c, isym[i], ibase[i], &db);
    /* a block that is written empty beside its Verilog-A view: issue 2431 has said the line */
    if(share_fmt == CAD_SPICE_NETLIST && !w.def[0] && !tclgetboolvar("lvs_netlist")) {
      char filename[PATH_MAX];
      get_sch_from_sym(filename, xctx->sym + j, -1, 0);
      if(block_schematic_missing(filename) && !w.missing) {
        my_strdup2(_ALLOC_ID_, &key, veriloga_use_name(xctx->sym[j].name));
        for(k = 0, empty = 1; empty && k < share_ncalls; ++k)
          if(!share_calls[k].attr[0] && !strcmp(veriloga_use_name(share_calls[k].base), key)) empty = 0;
      }
    }
    /* the other calls of this block: one line for a name */
    for(j = i + 1; j < share_ncalls; ++j) {
      Share_call *d = share_calls + j;
      if(!d->differs || !d->reached || strcmp(d->to, c->to)) continue;
      if(!many && !empty) {
        Share_src o;
        char *dd = NULL;
        share_call_source(&o, d, isym[j], ibase[j], &dd);
        if(c->differs == SHARE_OUTSIDE || d->differs == SHARE_OUTSIDE) many = !veriloga_one_symbol(a.base, o.base);
        else many = share_differ(&a, &o, d, &names_of);
        my_free(_ALLOC_ID_, &dd);
      }
      d->differs = 0;
    }
    if(empty) continue;
    empty_block_words(share_fmt, &block, &defname, &attr);
    my_mstrcat(_ALLOC_ID_, &msg, "Warning: Symbol ", a.base, ": ", c->inst, c->attr[0] ? " (schematic=" : "",
      c->attr, c->attr[0] ? ")" : "", " on the sheet ", c->sheet, " calls the ", block, " '", c->to, "', and the ", NULL);
    if(c->differs == SHARE_NONE) {
      my_mstrcat(_ALLOC_ID_, &msg, "netlist holds none: ", w.base, ", the first cell of that name, writes none, "
        "and the one from ", NULL);
      share_place(&msg, &a);
      my_mstrcat(_ALLOC_ID_, &msg, " is left out", NULL);
    } else if(c->differs == SHARE_PINS || c->differs == SHARE_PARAMS) {
      my_strdup2(_ALLOC_ID_, &s1, abs_sym_path(w.base, ".sym"));
      my_mstrcat(_ALLOC_ID_, &msg, "one in the netlist has the ", c->differs == SHARE_PINS ? "pins" : "parameters",
        " of another symbol: those of ", s1, NULL);
      my_strdup2(_ALLOC_ID_, &s1, abs_sym_path(a.base, ".sym"));
      my_mstrcat(_ALLOC_ID_, &msg, ", not those of ", s1, NULL);
      if(c->differs == SHARE_PARAMS) {
        share_params(&names_of, &w, &a, c);
        my_mstrcat(_ALLOC_ID_, &msg, " (", names_of, ")", NULL);
      }
    } else if(c->differs == SHARE_OUTSIDE) {
      my_mstrcat(_ALLOC_ID_, &msg, "one in the netlist is another cell's: it comes from ", NULL);
      share_place(&msg, &w);
      my_mstrcat(_ALLOC_ID_, &msg, ". ", a.base, " writes none of its own (",
        share_writes_none(ibase[i]) ? attr : "default_schematic=ignore", ": the cell is described elsewhere)", NULL);
    } else {
      my_mstrcat(_ALLOC_ID_, &msg, "one in the netlist is not its own: it comes from ", NULL);
      share_place(&msg, &w);
      my_mstrcat(_ALLOC_ID_, &msg, ", not from ", NULL);
      share_place(&msg, &a);
    }
    my_mstrcat(_ALLOC_ID_, &msg, ". A netlist holds one ", block, " of a name: ", NULL);
    if(many) my_mstrcat(_ALLOC_ID_, &msg, "give each of them a name of its own.", NULL);
    else if(c->attr[0] && !c->file[0])
      my_mstrcat(_ALLOC_ID_, &msg, "give ", c->inst, " another name in its schematic attribute.", NULL);
    else if(c->attr[0] || xctx->sym[w.sym].base_name)
      my_mstrcat(_ALLOC_ID_, &msg, "rename one of the two schematics.", NULL);
    else my_mstrcat(_ALLOC_ID_, &msg, "rename one of the two cells.", NULL);
    statusmsg(msg, 2);
    if(share_of_inst) { /* the placements this line is about, for its row (chksave::erc_findings) */
      Tcl_DString ds;
      Tcl_DStringInit(&ds);
      for(k = 0; k < xctx->instances; ++k) {
        const Share_call *d = share_of_inst[k] < 0 ? NULL : share_calls + share_of_inst[k];
        if(d && d->wrong && !strcmp(d->to, c->to) && xctx->inst[k].instname)
          Tcl_DStringAppendElement(&ds, xctx->inst[k].instname);
      }
      Tcl_SetVar2(interp, "name_share_rows", msg + strlen("Warning: "), Tcl_DStringValue(&ds), TCL_GLOBAL_ONLY);
      Tcl_DStringFree(&ds);
    }
    my_free(_ALLOC_ID_, &msg);
    if(s1) my_free(_ALLOC_ID_, &s1);
  }
  my_free(_ALLOC_ID_, &isym);
  my_free(_ALLOC_ID_, &ibase);
  my_free(_ALLOC_ID_, &key);
  my_free(_ALLOC_ID_, &da);
  my_free(_ALLOC_ID_, &db);
  my_free(_ALLOC_ID_, &names_of);
}

/* symbol `i` of the sheet in the window, met by erc_name_share() */
static void share_erc_block(int i, unsigned int ign, int lvs_ignore)
{
  char *cell = NULL, *abs_path = NULL;

  if(xctx->sym[i].flags & ign) return;
  if(lvs_ignore && (xctx->sym[i].flags & LVS_IGNORE)) return;
  if(!xctx->sym[i].type || strcmp(xctx->sym[i].type, "subcircuit") || !xctx->sym[i].name) return;
  if(!strcmp(get_tok_value(xctx->sym[i].prop_ptr, "default_schematic", 0), "ignore")) return;
  my_strdup2(_ALLOC_ID_, &cell, get_cell(xctx->sym[i].name, 0));
  my_strdup2(_ALLOC_ID_, &abs_path, abs_sym_path(xctx->sym[i].name, ""));
  /* (the symbol's index is spelled on this line for row P3 of test_vhdl_component_index_1611) */
  if(strcmp(xctx->sym[i].type, "subcircuit") == 0 && check_lib(1, abs_path)) name_share_block(cell, i);
  my_free(_ALLOC_ID_, &abs_path);
  my_free(_ALLOC_ID_, &cell);
}

/* For `xschem check_schematic` (File > Check and Save): the same lines for the placements of the sheet
 * in the window. The netlister itself is not run: the blocks are taken in its order, the symbols, then
 * those made for a `schematic` attribute. The netlister reads its symbols anew, in the order the placements bring
 * them in; with the undo in memory, or with `keep_symbols`, it has all the window ever took in, in that
 * order, also one that no placement uses any more. Each symbol is asked about once. The placements each line is about go to the Tcl array
 * name_share_rows, by the line's text. Two cells of one name
 * of which one stands on a sheet below are seen by the netlister only. */
void erc_name_share(void)
{
  int i, n, lvs_ignore;
  unsigned int ign;

  if(!xctx || !interp) return;
  Tcl_UnsetVar(interp, "name_share_rows", TCL_GLOBAL_ONLY);
  switch(xctx->netlist_type) {
    case CAD_SPICE_NETLIST:   ign = SPICE_IGNORE | SPICE_SHORT; break;
    case CAD_SPECTRE_NETLIST: ign = SPECTRE_IGNORE | SPECTRE_SHORT; break;
    case CAD_VERILOG_NETLIST: ign = VERILOG_IGNORE | VERILOG_SHORT; break;
    case CAD_VHDL_NETLIST:    ign = VHDL_IGNORE | VHDL_SHORT; break;
    case CAD_TEDAX_NETLIST:   ign = TEDAX_IGNORE | TEDAX_SHORT; break;
    default: return;
  }
  lvs_ignore = tclgetboolvar("lvs_ignore");
  name_share_begin(xctx->netlist_type, 1);
  share_of_inst = my_malloc(_ALLOC_ID_, (xctx->instances + 1) * sizeof(int));
  for(i = 0; i < xctx->instances; ++i) share_of_inst[i] = skip_instance(i, 1, lvs_ignore) ? -1 : name_share_call(i);
  n = xctx->symbols;
  get_additional_symbols(1);
  if(xctx->undo_type || tclgetboolvar("keep_symbols")) {
    for(i = 0; i < n; ++i) share_erc_block(i, ign, lvs_ignore);
  } else {
    int *seen = my_calloc(_ALLOC_ID_, n + 1, sizeof(int));
    for(i = 0; i < xctx->instances; ++i) {
      int j = xctx->inst[i].ptr;
      if(j < 0 || seen[j]) continue;
      seen[j] = 1;
      share_erc_block(j, ign, lvs_ignore);
    }
    my_free(_ALLOC_ID_, &seen);
  }
  for(i = n; i < xctx->symbols; ++i) share_erc_block(i, ign, lvs_ignore);
  name_share_say();
  get_additional_symbols(0);
  my_free(_ALLOC_ID_, &share_of_inst);
  name_share_free();
}

/* What veriloga_block_netlist asks of the symbol xctx->sym[i], in the Tcl array veriloga_block:
 * its pins, the nodes and the parameters of its `.subckt` line, its name */
static void veriloga_block_symbol(int i)
{
  Tcl_DString ds;
  int j, mult;
  char *nodes = NULL, *extra = NULL;

  Tcl_DStringInit(&ds);
  for(j = 0; j < xctx->sym[i].rects[PINLAYER]; ++j) {
    const char *prop = xctx->sym[i].rect[PINLAYER][j].prop_ptr;
    if(!strboolcmp(get_tok_value(prop, "spice_ignore", 0), "true")) continue;
    Tcl_DStringStartSublist(&ds);
    Tcl_DStringAppendElement(&ds, get_tok_value(prop, "name", 0));
    Tcl_DStringAppendElement(&ds, expandlabel(get_tok_value(prop, "name", 0), &mult));
    Tcl_DStringAppendElement(&ds, get_tok_value(prop, "dir", 0));
    Tcl_DStringEndSublist(&ds);
  }
  tclsetvar("veriloga_block(pins)", Tcl_DStringValue(&ds));
  Tcl_DStringFree(&ds);
  nodes = spice_subckt_nodes(i);
  tclsetvar("veriloga_block(nodes)", nodes ? nodes : "");
  if(nodes) my_free(_ALLOC_ID_, &nodes);
  my_strdup(_ALLOC_ID_, &extra, get_tok_value(xctx->sym[i].prop_ptr, "extra", 0));
  tclsetvar("veriloga_block(params)", get_sym_template(xctx->sym[i].templ, extra));
  my_free(_ALLOC_ID_, &extra);
  tclsetvar("veriloga_block(symbol)", xctx->sym[i].name ? xctx->sym[i].name : "");
}

/* `xschem veriloga_symbol <symbol>` (issue 2443): the same, of a symbol file that no sheet need
 * hold, for the check of a Verilog-A view against its symbol (veriloga_check_symbol,
 * src/library_defs.tcl). The file is read anew, as a netlist reads it, and leaves the window as
 * it was. The caller has seen that the file is there. Also ::veriloga_block(type). */
void veriloga_symbol_read(const char *name)
{
  char *save_format = NULL;
  int i;

  my_strdup(_ALLOC_ID_, &save_format, xctx->format);
  my_strdup(_ALLOC_ID_, &xctx->format, xctx->custom_format); /* as global_spice_netlist() chooses it */
  load_sym_def(name, NULL);
  i = xctx->symbols - 1;
  tclsetvar("veriloga_block(type)", xctx->sym[i].type ? xctx->sym[i].type : "");
  veriloga_block_symbol(i);
  remove_symbol(i);
  my_strdup(_ALLOC_ID_, &xctx->format, save_format);
  my_free(_ALLOC_ID_, &save_format);
}

/* ISSUE 2405: A CELL WITH A SYMBOL AND A VERILOG-A VIEW AND NO SCHEMATIC NETLISTS FROM THAT
 * VIEW. spice_block_netlist() wrote the `.subckt` line of such a cell, loaded a schematic that
 * is not there (an empty sheet) and wrote `.ends`: a box with nothing in it, and the simulator
 * ran. Asked where the file get_sch_from_sym() names is not there (a file; a generator and a
 * sheet of the web are not asked about), and never for a netlist made for LVS (lvs_netlist:
 * that one holds no simulator command and no compiled device, the box is written as it was).
 * The answer is Tcl's (veriloga_block_netlist, src/library_defs.tcl: the view, its module's
 * ports and parameters, the compile):
 *   0  the cell has no Verilog-A view: the block is written as before
 *   1  ::veriloga_block(body) holds the lines between `.subckt` and `.ends` (one device, one
 *      model) and ::veriloga_block(load) the line that loads the compiled file
 *   2  the view cannot be used: its `Error:` line and what follows it are said here, as the
 *      netlister's other errors are (the ERC text), and the caller writes no subcircuit
 * A share directory older than this binary has no such proc: 0. */
static int veriloga_block_ask(int i, const char *filename)
{
  int r = 0;
  char *say = NULL, *line, *next;
  const char *answer;

  if(!interp || !filename || !filename[0] || tclgetboolvar("lvs_netlist")) return 0;
  if(!block_schematic_missing(filename)) return 0;
  if(!veriloga_use_known(xctx->sym[i].name)) {
    /* R449: no placement netlists from this block: it is written as the code before wrote it */
    if(xctx->sym[i].name && veriloga_empty.table && empty_block_view(xctx->sym[i].name)[0])
      str_hash_lookup(&veriloga_empty, veriloga_use_name(xctx->sym[i].name), xctx->sym[i].name, XINSERT);
    return 0;
  }
  if(tcleval("info procs veriloga_block_netlist")[0] == '\0') return 0;
  veriloga_block_symbol(i);
  tclsetvar("veriloga_block(dir)", tclgetvar("netlist_dir"));
  /* the schematic that was looked for, and the one the symbol names itself (or none) */
  tclsetvar("veriloga_block(sch)", filename);
  tclsetvar("veriloga_block(schattr)", get_tok_value(xctx->sym[i].prop_ptr, "schematic", 0));
  answer = tcleval("if {[catch {veriloga_block_netlist} veriloga_block(answer)]} {"
                   "set veriloga_block(say) [list \"Error: Symbol $veriloga_block(symbol): its Verilog-A "
                   "view could not be worked out: $veriloga_block(answer). No subcircuit is written for it.\"]; "
                   "set veriloga_block(answer) error}; "
                   /* a caller that must not go on to a simulator (ase::netlist_in_place) reads this list */
                   "if {$veriloga_block(answer) eq {error}} {lappend ::veriloga_refused "
                   "[join $veriloga_block(say) \\n]}; set veriloga_block(answer)");
  if(!strcmp(answer, "ok")) r = 1;
  else if(!strcmp(answer, "error")) r = 2;
  /* what is to be said: one line each, a line of the list at a time */
  my_strdup2(_ALLOC_ID_, &say, tcleval("join $veriloga_block(say) \\n"));
  for(line = say; line && *line; line = next) {
    next = strchr(line, '\n');
    if(next) *next++ = '\0';
    if(*line) statusmsg(line, 2);
  }
  my_free(_ALLOC_ID_, &say);
  return r;
}

/* alert: if set show alert if file missing */
int spice_block_netlist(FILE *fd, int i, int alert)
{
  int err = 0;
  int spice_stop=0;
  char netl_filename[PATH_MAX];
  char cellname[PATH_MAX];
  char filename[PATH_MAX];
  /* int j; */
  /* int multip; */
  char *extra=NULL;
  int split_f;
  char *sym_def = NULL;
  char *name = NULL, *block = NULL;
  const char *default_schematic;
  int uppercase_subckt = tclgetboolvar("uppercase_subckt");
  int va = 0; /* issue 2405: 1 the body is the cell's Verilog-A view, 2 that view cannot be used */

  split_f = tclgetboolvar("split_files");

  if(!strboolcmp( get_tok_value(xctx->sym[i].prop_ptr,"spice_stop",0),"true") )
     spice_stop=1;
  else
     spice_stop=0;
  if(!strcmp(get_tok_value(xctx->sym[i].prop_ptr, "format", 0), "")) {
    /* issue 2091: a format that Tcl could not take (a brace without its partner) is said */
    netlist_unworked_block(split_f ? NULL : fd, i, "*");
    return err;
  }
  get_sch_from_sym(filename, xctx->sym + i, -1, 0);
  default_schematic = get_tok_value(xctx->sym[i].prop_ptr, "default_schematic", 0);
  if(!strcmp(default_schematic, "ignore")) {
    return err;
  }
  my_strdup(_ALLOC_ID_, &name, tcl_hook2(xctx->sym[i].name));

  dbg(1, "spice_block_netlist(): filename=%s\n", filename);
  if(split_f) {
    my_snprintf(netl_filename, S(netl_filename), "%s/.%s_%d",
         tclgetvar("netlist_dir"), get_cell(name, 0), getpid());
    dbg(1, "spice_block_netlist(): split_files: netl_filename=%s\n", netl_filename);
    fd=fopen(netl_filename, "w");
    if(!fd) {
      dbg(0, "spice_block_netlist(): unable to write file %s\n", netl_filename);
      err = 1;
      goto err;
    }
    my_snprintf(cellname, S(cellname), "%s.spice", get_cell(name, 0));
  }
  fprintf(fd, "\n* expanding   symbol:  %s # of pins=%d\n", name,xctx->sym[i].rects[PINLAYER] );
  if(xctx->sym[i].base_name) fprintf(fd, "** sym_path: %s\n", abs_sym_path(xctx->sym[i].base_name, ""));
  else fprintf(fd, "** sym_path: %s\n", sanitized_abs_sym_path(name, ""));
  my_strdup(_ALLOC_ID_, &sym_def, get_tok_value(xctx->sym[i].prop_ptr,"spice_sym_def",0));
  if(sym_def) {
    char *symname_attr = NULL;
    const char *translated_sym_def;
    my_mstrcat(_ALLOC_ID_, &symname_attr, "symname=", get_cell(name, 0), NULL);
    translated_sym_def = translate3(sym_def, 1, xctx->sym[i].templ, symname_attr, NULL, NULL);
    my_free(_ALLOC_ID_, &symname_attr);
    fprintf(fd, "%s\n", translated_sym_def);
    my_free(_ALLOC_ID_, &sym_def);
  } else if((va = veriloga_block_ask(i, filename)) == 2) {
    /* issue 2405: the cell's Verilog-A view cannot be used. No subcircuit is written (an
     * empty one would be simulated without a word); a comment stands where it would, and the
     * netlist counts as failed. The `Error:` line is said already (veriloga_block_ask()). */
    const char *s = get_tok_value(xctx->sym[i].templ, "model",0);
    if(!s[0]) s = get_cell(sanitize(name), 0);
    fprintf(fd, "* the subcircuit %s is NOT written: the Verilog-A view of its cell cannot be used\n", s);
    fprintf(fd, "* (the netlister's messages say why)\n\n");
    err |= 1;
  } else {
    const char *s = get_tok_value(xctx->sym[i].templ, "model",0);
    if(!s[0]) s = get_cell(sanitize(name), 0);
    fprintf(fd, "** sch_path: %s\n", sanitized_abs_sym_path(filename, ""));
    if(uppercase_subckt)
      fprintf(fd, ".SUBCKT %s ", s);
     else
      fprintf(fd, ".subckt %s ", s);
    print_spice_subckt_nodes(fd, i);

    my_strdup(_ALLOC_ID_, &extra, get_tok_value(xctx->sym[i].prop_ptr,"extra",0) );
    /* this is now done in print_spice_subckt_nodes */
    /*
     * fprintf(fd, "%s ", extra ? extra : "" );
     */

    /* 20081206 new get_sym_template does not return token=value pairs where token listed in extra */
    /* issue 2405 (R446): the compiled device takes the placement's multiplier as the
     * subcircuit's parameter `m`, and ngspice knows that parameter only in a subcircuit that
     * some line calls with one: the line of a Verilog-A block declares it, as `m={1}` (spice.awk
     * takes a plain `m=1` off a `.subckt` line; veriloga_block_netlist wrote the parameters) */
    if(va == 1) fprintf(fd, "%s", tclgetvar("veriloga_block(subparams)"));
    else fprintf(fd, "%s", get_sym_template(xctx->sym[i].templ, extra));
    my_free(_ALLOC_ID_, &extra);
    fprintf(fd, "\n");

    if(va == 1) {
      /* issue 2405: the body is the cell's Verilog-A module: one device, one model. No sheet
       * is loaded for this block: there is none */
      fprintf(fd, "%s\n", tclgetvar("veriloga_block(body)"));
    } else {
      netlist_empty_block_say(i, filename, CAD_SPICE_NETLIST); /* issue 2406 */
      my_strdup2(_ALLOC_ID_, &block, get_cell(xctx->sym[i].name, 0)); /* issue 2431 */
      spice_stop ? load_schematic(0,filename, 0, alert) : load_schematic(1,filename, 0, alert);
      get_additional_symbols(1);
      veriloga_from = block;
      err |= spice_netlist(fd, spice_stop);  /* 20111113 added spice_stop */
      veriloga_from = "";
      my_free(_ALLOC_ID_, &block);
      err |= warning_overlapped_symbols(0);
      if(xctx->schprop && xctx->schprop[0]) {
        fprintf(fd,"**** begin user architecture code\n");
        fprintf(fd, "%s\n", xctx->schprop);
        fprintf(fd,"**** end user architecture code\n");
      }
    }
    if(uppercase_subckt)
      fprintf(fd, ".ENDS\n\n");
    else
      fprintf(fd, ".ends\n\n");
    if(va == 1) {
      /* issue 2405: the netlist loads the compiled module itself, so that a Simulate and an
       * ASE-L run need no setup. ngspice runs a `pre_` command of any block of commands
       * before it reads the circuit; between these two marker lines no awk script of the
       * netlist's way to its file changes or breaks a line. */
      fprintf(fd, "**** begin user architecture code\n");
      fprintf(fd, ".control\n%s\n.endc\n", tclgetvar("veriloga_block(load)"));
      fprintf(fd, "**** end user architecture code\n\n");
    }
  }
  if(split_f) {
    int save;
    fclose(fd);
    save = xctx->netlist_type;
    xctx->netlist_type = CAD_SPICE_NETLIST;
    set_tcl_netlist_type();
    tcl_call_mid("netlist", netl_filename, "noshow", cellname);
    xctx->netlist_type = save;
    set_tcl_netlist_type();
    if(debug_var==0) xunlink(netl_filename);
  }
  err:
  xctx->netlist_count++;
  my_free(_ALLOC_ID_, &name);
  return err;
}

/* GENERIC PURPOSE HASH TABLE */


/*    token        value      what    ... what ...
 * --------------------------------------------------------------------------
 * "whatever"    "whatever"  XINSERT     insert in hash table if not in.
 *                                      if already present update value if not NULL,
 *                                      return entry address if found and updated, else NULL.
 * "whatever"    "whatever"  XINSERT_NOREPLACE   same as XINSERT but do not replace existing value
 *                                      return NULL if not found.
 * "whatever"    "whatever"  XLOOKUP     lookup in hash table,return entry addr.
 *                                      return NULL if not found
 * "whatever"    "whatever"  XDELETE     delete entry if found,return NULL
 */
Str_hashentry *str_hash_lookup(Str_hashtable *hashtable, const char *token, const char *value, int what)
{
  unsigned int hashcode, idx;
  Str_hashentry **preventry;
  int size = hashtable->size;
  Str_hashentry **table = hashtable->table;

  if(token==NULL || size == 0 || table == NULL) return NULL;
  hashcode=str_hash(token);
  idx=hashcode % size;
  preventry=&table[idx];
  while(1)
  {
    if( !(*preventry) )          /* empty slot */
    {
      if(what==XINSERT || what == XINSERT_NOREPLACE)            /* insert data */
      {
        Str_hashentry *entry = (Str_hashentry *)my_malloc(_ALLOC_ID_, sizeof( Str_hashentry ));
        entry->next=NULL;
        entry->token=NULL;
        entry->value=NULL;
        my_strdup2(_ALLOC_ID_, &entry->token, token);
        my_strdup2(_ALLOC_ID_, &entry->value, value);
        entry->hash=hashcode;
        *preventry=entry;
      }
      return NULL; /* if element inserted return NULL since it was not in table */
    }
    if( (*preventry) -> hash==hashcode && strcmp(token,(*preventry)->token)==0 ) /* found a matching token */
    {
      if(what==XDELETE)             /* remove token from the hash table ... */
      {
        Str_hashentry *saveptr;
        saveptr=(*preventry)->next;
        my_free(_ALLOC_ID_, &(*preventry)->token);
        my_free(_ALLOC_ID_, &(*preventry)->value);
        my_free(_ALLOC_ID_, &(*preventry));
        *preventry=saveptr;
      }
      else if(value && what == XINSERT ) {
        my_strdup2(_ALLOC_ID_, &(*preventry)->value, value);
      }
      return (*preventry);   /* found matching entry, return the address */
    }
    preventry=&(*preventry)->next; /* descend into the list. */
  }
}

void str_hash_init(Str_hashtable *hashtable, int size)
{
  if(hashtable->size !=0 || hashtable->table != NULL) {
    dbg(0, "str_hash_init(): Warning hash table not empty, possible data leak\n");
  }
  hashtable->size = size;
  hashtable->table = my_calloc(_ALLOC_ID_, size, sizeof(Str_hashentry *));
}

static void str_hash_free_entry(Str_hashentry *entry)
{
  Str_hashentry *tmp;
  while( entry ) {
    tmp = entry -> next;
    my_free(_ALLOC_ID_, &(entry->token));
    my_free(_ALLOC_ID_, &(entry->value));
    my_free(_ALLOC_ID_, &entry);
    entry = tmp;
  }
}


void str_hash_free(Str_hashtable *hashtable)
{
  if(hashtable->table) {
    int i;
    Str_hashentry **table = hashtable->table;
    for(i=0;i < hashtable->size; ++i)
    {
      str_hash_free_entry( table[i] );
      table[i] = NULL;
    }
    if(hashtable->table) my_free(_ALLOC_ID_, &(hashtable->table));
    hashtable->size = 0;
  }
}

/* GENERIC PURPOSE INT HASH TABLE */

/*    token        value      what    ... what ...
 * --------------------------------------------------------------------------
 * "whatever"    "whatever"  XINSERT     insert in hash table if not in.
 *                                       if already present update value if not NULL,
 *                                       return new entry address.
 * "whatever"    "whatever"  XINSERT_NOREPLACE   same as XINSERT but do not replace existing value
 *                                       return NULL if not found.
 * "whatever"    "whatever"  XLOOKUP     lookup in hash table,return entry addr.
 *                                       return NULL if not found
 * "whatever"    "whatever"  XDELETE     delete entry if found,return NULL
 */
Int_hashentry *int_hash_lookup(Int_hashtable *hashtable, const char *token, const int value, int what)
{
  unsigned int hashcode, idx;
  Int_hashentry **preventry;
  int size = hashtable->size;
  Int_hashentry **table = hashtable->table;

  if(token==NULL || size == 0 || table == NULL) return NULL;
  hashcode=str_hash(token);
  idx=hashcode % size;
  preventry=&table[idx];
  while(1)
  {
    if( !(*preventry) )          /* empty slot */
    {
      if(what==XINSERT || what == XINSERT_NOREPLACE)            /* insert data */
      {
        Int_hashentry *entry = (Int_hashentry *)my_malloc(_ALLOC_ID_, sizeof( Int_hashentry ));
        entry->next=NULL;
        entry->token=NULL;
        my_strdup2(_ALLOC_ID_, &entry->token, token);
        entry->value = value;
        entry->hash=hashcode;
        *preventry=entry;
      }
      return NULL; /* if element inserted return NULL since it was not in table */
    }
    if( (*preventry) -> hash==hashcode && strcmp(token,(*preventry)->token)==0 ) /* found a matching token */
    {
      if(what==XDELETE)             /* remove token from the hash table ... */
      {
        Int_hashentry *saveptr;
        saveptr=(*preventry)->next;
        my_free(_ALLOC_ID_, &(*preventry)->token);
        my_free(_ALLOC_ID_, &(*preventry));
        *preventry=saveptr;
      }
      else if(what == XINSERT ) {
        (*preventry)->value = value;
      }
      return *preventry;   /* found matching entry, return the address */
    }
    preventry=&(*preventry)->next; /* descend into the list. */
  }
}

void int_hash_init(Int_hashtable *hashtable, int size)
{
  if(hashtable->size !=0 || hashtable->table != NULL) {
    dbg(0, "int_hash_init(): Warning hash table not empty, possible data leak\n");
  }
  hashtable->size = size;
  hashtable->table = my_calloc(_ALLOC_ID_, size, sizeof(Int_hashentry *));
}

static void int_hash_free_entry(Int_hashentry *entry)
{
  Int_hashentry *tmp;
  while( entry ) {
    tmp = entry -> next;
    my_free(_ALLOC_ID_, &(entry->token));
    my_free(_ALLOC_ID_, &entry);
    entry = tmp;
  }
}


void int_hash_free(Int_hashtable *hashtable)
{
  if(hashtable->table) {
    int i;
    Int_hashentry **table = hashtable->table;
    for(i=0;i < hashtable->size; ++i)
    {
      int_hash_free_entry( table[i] );
      table[i] = NULL;
    }
    my_free(_ALLOC_ID_, &(hashtable->table));
    hashtable->size = 0;
  }
}



/* GENERIC PURPOSE PTR HASH TABLE */

/*    token        value      what    ... what ...
 * --------------------------------------------------------------------------
 * "whatever"    "whatever"  XINSERT     insert in hash table if not in.
 *                                       if already present update value if not NULL,
 *                                       return new entry address.
 * "whatever"    "whatever"  XINSERT_NOREPLACE   same as XINSERT but do not replace existing value
 *                                       return NULL if not found.
 * "whatever"    "whatever"  XLOOKUP     lookup in hash table,return entry addr.
 *                                       return NULL if not found
 * "whatever"    "whatever"  XDELETE     delete entry if found,return NULL
 */
Ptr_hashentry *ptr_hash_lookup(Ptr_hashtable *hashtable, const char *token, void *const value, int what)
{
  unsigned int hashcode, idx;
  Ptr_hashentry **preventry;
  int size = hashtable->size;
  Ptr_hashentry **table = hashtable->table;

  if(token==NULL || size == 0 || table == NULL) return NULL;
  hashcode=str_hash(token);
  idx=hashcode % size;
  preventry=&table[idx];
  while(1)
  {
    if( !(*preventry) )          /* empty slot */
    {
      if(what==XINSERT || what == XINSERT_NOREPLACE)            /* insert data */
      {
        Ptr_hashentry *entry = (Ptr_hashentry *)my_malloc(_ALLOC_ID_, sizeof( Ptr_hashentry ));
        entry->next=NULL;
        entry->token=NULL;
        my_strdup2(_ALLOC_ID_, &entry->token, token);
        entry->value = value;
        entry->hash=hashcode;
        *preventry=entry;
      }
      return NULL; /* if element inserted return NULL since it was not in table */
    }
    if( (*preventry) -> hash==hashcode && strcmp(token,(*preventry)->token)==0 ) /* found a matching token */
    {
      if(what==XDELETE)             /* remove token from the hash table ... */
      {
        Ptr_hashentry *saveptr;
        saveptr=(*preventry)->next;
        my_free(_ALLOC_ID_, &(*preventry)->token);
        my_free(_ALLOC_ID_, &(*preventry));
        *preventry=saveptr;
      }
      else if(what == XINSERT ) {
        (*preventry)->value = value;
      }
      return (*preventry);   /* found matching entry, return the address */
    }
    preventry=&(*preventry)->next; /* descend into the list. */
  }
}

void ptr_hash_init(Ptr_hashtable *hashtable, int size)
{
  if(hashtable->size !=0 || hashtable->table != NULL) {
    dbg(0, "ptr_hash_init(): Warning hash table not empty, possible data leak\n");
  }
  hashtable->size = size;
  hashtable->table = my_calloc(_ALLOC_ID_, size, sizeof(Ptr_hashentry *));
}

static void ptr_hash_free_entry(Ptr_hashentry *entry)
{
  Ptr_hashentry *tmp;
  while( entry ) {
    tmp = entry -> next;
    my_free(_ALLOC_ID_, &(entry->token));
    my_free(_ALLOC_ID_, &entry);
    entry = tmp;
  }
}


void ptr_hash_free(Ptr_hashtable *hashtable)
{
  if(hashtable->table) {
    int i;
    Ptr_hashentry **table = hashtable->table;
    for(i=0;i < hashtable->size; ++i)
    {
      ptr_hash_free_entry( table[i] );
      table[i] = NULL;
    }
    my_free(_ALLOC_ID_, &(hashtable->table));
    hashtable->size = 0;
  }
}
