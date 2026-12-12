# tests/headless/test_op_param_store_1245.tcl — item B2 of
# doc/claude/op_param_batch/PLAN.md (feature 1245, the OP parameter lists).
# Spec: doc/claude/specs/op_param_lists.md §4.3 (the class map) and §4.4 (the
# settings file). Rulings: doc/claude/op_param_batch/DECISIONS.md — D-4, D-7 and
# DRIVER DECISIONS DD-2 and DD-3, which are this item's central rulings.
#
# ============================================================================
# WHAT IS UNDER TEST
# ============================================================================
# B2 adds ONE new pure-Tcl file, src/op_param_lists.tcl, and NO UI, NO C and no
# deck change. It holds four things:
#   (a) the CLASS MAP        `type=` token -> broad class, DATA and not a switch
#   (b) the ORDERED LISTS    per class (DD-2's primary key) and per flavor
#                            (DD-2's optional override), for list names
#                            `annotation` and `summary`
#   (c) the PDK SEED         D-7: a class with no user entry answers what the
#                            PDK registered through op_annot::register
#   (d) the SETTINGS FILE    <pwd>/.xschem/op_param_lists.conf, with
#                            $USER_CONF_DIR/op_param_lists.conf as the
#                            user-global fallback — read by a STRICT parser and
#                            written with the write-beside-and-move idiom.
#
# ⚠ TWO FILES, NOT ONE. Spec §4.4 conflates them and DD-3 corrects it:
# src/op_param_lists.tcl is the IMPLEMENTATION (Tcl code, shipped, installed);
# the SETTINGS FILE is op_param_lists.conf and is DATA. There is no
# `.tcl` settings file anywhere in this suite, deliberately.
#
# ============================================================================
# THE API THIS SUITE PINS — READ THIS BEFORE IMPLEMENTING
# ============================================================================
# The plan's fix_summary spells `owns` and `effective` with the LIST NAME
# FIRST and `set_list` with the SCOPE first. That is an internal inconsistency
# in the plan, not a ruling, and a store whose three sibling verbs disagree
# about their own argument order is a defect waiting for its first caller. This
# suite reconciles them onto ONE order — the order the settings file's own
# grammar uses, `<scope> <key> <listname>` — and says so here rather than
# leaving item B5 to discover it:
#
#   ::op_param_lists::class      <type-token>                    -> broad class
#                                (identity for a token nobody mapped; NEVER a
#                                raise and never {} — see decision 6 below)
#   ::op_param_lists::set_class  <type-token> <broad-class>      -> the class
#   ::op_param_lists::seed       <class>                         -> ordered
#                                {label param kind} triples from the registry
#   ::op_param_lists::owns       <scope> <key> <listname>        -> 1 | 0
#   ::op_param_lists::get_list   <scope> <key> <listname>        -> triples, {}
#                                when unowned
#   ::op_param_lists::set_list   <scope> <key> <listname> <triples> -> 1 | 0
#   ::op_param_lists::effective  <class> <listname> ?cellname?   -> triples
#   ::op_param_lists::reset                                      -> {}
#   ::op_param_lists::said                                       -> a LIST of
#                                report strings, ONE PER REPORT (llength is the
#                                report count; a newline-joined blob reds every
#                                report-count row below)
#   ::op_param_lists::said_clear                                 -> {}
#   ::op_param_lists::conf_path  <project|user>                  -> a path
#   ::op_param_lists::load_conf  <path> ?stamp?                  -> 1 | 0
#                                the OPTIONAL trailing `stamp` is item B2c's
#                                (DD-7): a DIRECT load_conf stamps the keys
#                                it sets as changed-this-session, `load`
#                                passes 0. The REQUIRED arity does not move
#                                — row J5.
#   ::op_param_lists::load                                       -> the LIST OF
#                                PATHS actually read, in read order
#   ::op_param_lists::write_conf ?path?                          -> 1 | 0
#   ::op_param_lists::write_body <fp> ?oldlines?                 -> 1
#                                the OPTIONAL trailing argument carries the
#                                lines already in the file being written, so
#                                the writer can EDIT them rather than
#                                replace them (DD-7). REQUIRED arity is
#                                still one — row J5.
#   ::op_param_lists::apply      ?type ...?                      -> the list of
#                                types re-registered through op_annot::register
#
#   scope     : `class` | `flavor`
#               a CLASS key is the broad class itself (`mos`).
#               a FLAVOR key is the TWO-ELEMENT list {<class> <glob>} —
#               item B2c, issue 1277: a flavor answers ONLY for the class
#               named in its own entry, so `effective capacitor` can never
#               be answered by a flavor somebody wrote with MOS in mind.
#               The key is CANONICAL: `[list <class> <glob>]`, built in one
#               place, so a hand-typed key and a parsed one are the same
#               array index (row F6b).
#   listname  : `annotation` | `summary`
#               `all` is spec §4.2's list 3 and is NEVER PERSISTED (D-4) — it
#               is live from the simulator, so the store answers {} for it,
#               `owns` answers 0 for it, and a conf row naming it is reported
#               and skipped.
#   the triple: {<label> <rawparam> <kind>} — THREE fields, all three carried.
#
# ============================================================================
# THE SETTINGS-FILE GRAMMAR THIS SUITE PINS (DD-3: data, never sourced)
# ============================================================================
#   # anything after a leading # is a comment ; blank lines are skipped
#   version 2
#   class  <type-token> <broad-class>
#   list   class  <class> <listname>                            # an OWNED list,
#                                                               # possibly EMPTY
#   list   flavor <class> <glob> <listname>
#   param  class  <class> <listname> <label> <rawparam> <kind>  # appended
#   param  flavor <class> <glob> <listname> <label> <rawparam> <kind>
#
# ⚠ GRAMMAR v2 — ITEM B2c, ISSUE 1277. A flavor row carries its CLASS as a
# field of its own, so the class and the glob reach the file as TWO SEPARATE
# unquoted fields and a glob carrying a Tcl list metacharacter round-trips
# unchanged (row F6). Emitting the two-element key WHOLE is what corrupted it
# in both previous attempts. v1 had no class field; a v1 flavor row is
# therefore a WRONG FIELD COUNT under v2 and is reported and skipped, never
# migrated by inference — row P2c.
#
# ⚠ PRECEDENCE IS FILE ORDER (ruling DD-8). When two flavor globs of the SAME
# class both match a cell name, THE FIRST ONE IN THE FILE WINS. Nothing is
# ranked. The file SAYS SO in its own header, and row F5 builds its case out of
# that very sentence, so the file cannot state a rule the code does not obey —
# which is the row both previous crews failed.
#
# Fields are WHITESPACE-DELIMITED and are split with `regexp -inline -all
# {\S+}`, NEVER with `llength`/`lindex` on the line: measured on this tree,
# `llength {mos annotation { id 0}` RAISES `unmatched open brace in list`, so a
# stray `{` in a teammate's file would kill the reader from inside. Row X3
# carries that `{`.
#
# Every row is SELF-CONTAINED, so skipping a malformed one cannot silently
# reassign the rows after it. A `param` row implicitly declares its list; the
# `list` verb exists only so an EMPTIED list can be expressed, and losing a
# `list` line degrades to the PDK seed, which is the safe direction.
#
# ⚠ THE FIRST `param` OR `list` ROW FOR A GIVEN (scope,key,listname) IN A FILE
# CLEARS WHAT AN EARLIER TIER PUT THERE. That is what makes the project file
# WIN over the user-global one (D-7) rather than append to it — row T2. Within
# one file the rows then accumulate in file order, and a repeated LABEL replaces
# in place and is reported — row P3.
#
# ⚠ A REPORT LINE MUST NOT BEGIN A LINE WITH `FAIL:` AT COLUMN 0.
# full_audit.sh's has_failure() is `^(FAIL[: !]|...)`, so a store that echoed
# its reports to stderr starting with that word would red its own suite from
# the outside. Say "op_param_lists: ..." like action_registry.tcl:329 does.
#
# ============================================================================
# THE THREE MEASUREMENTS THIS SUITE IS BUILT ON, RE-CONFIRMED HERE
# ============================================================================
# 1. THE SEED IS A TRIPLE, NOT A NAME, AND IHP IS THE PROOF. sky130A:401 and
#    gf180mcuD:107 are `{id id 0}`; ihp-sg13g2/sg13g2_procs.tcl:758 is
#    `{id ids 0}` — LABEL `id`, PARAM `ids`, THEY DIFFER. A store that keeps
#    only the name round-trips sky130 and gf180 PERFECTLY and silently rewrites
#    IHP's `id` row into `ids`. Sections S and W therefore run against the IHP
#    descriptors, sourced live at the top of section S — a suite built on
#    sky130's shape cannot see this failure at all.
# 2. THE CLASS MAP IS NOT ONTO. IHP registers `vertical_npn` and NOT
#    `vertical_pnp`, though §4.3's map names both, and `op_annot::descriptor
#    vertical_pnp` answers {} without raising. Row S2.
# 3. THE CLASS-SEED CONFLICT DOES NOT ARISE IN THIS TREE. All three PDKs
#    register `nmos` and `pmos` with byte-identical params, so the
#    first-registered-wins rule is untestable against shipped data. Row S3
#    builds a SYNTHETIC pair rather than leaving the rule unexercised.
#
# ⚠ "FIRST REGISTERED WINS" IS SPELLED "FIRST IN LEXICAL ORDER OF THE `type=`
# TOKEN". `::op_annot::desc` is a Tcl ARRAY; `array names` answers hash order
# and op_annot publishes no enumerator, so registration order is not available
# to any caller. Lexical order is deterministic and coincides with registration
# order for every PDK here (each registers via `foreach t {nmos pmos}`). The
# missing enumerator is filed, not fixed, by this item.
#
# ⚠ AND THE SEED NEVER ENUMERATES `::op_annot::desc`. The candidate types for a
# class are the tokens the CLASS MAP sends there, plus the class name itself,
# sorted; each is looked up through the published `op_annot::descriptor`. So
# the store reaches into no other namespace's internals, and `seed` on a class
# nobody registered is {} rather than a raise.
#
# ============================================================================
# B1's LESSON, PAID FORWARD: THE INPUTS MOST LIKELY TO BREAK THIS PARSER
# ============================================================================
# B1 was GREEN AT 37/37 while its seam returned `nan`, because its suite had no
# non-finite row. A green count is a statement about the FENCE. So the fence
# was named BEFORE the rows were written, and every one of these has a row:
#   duplicate class row (P3) · duplicate param label in one list (P3) ·
#   a short row (P2) · a too-long row (P2) · a non-integer kind (P2) ·
#   an unknown verb (P2) · an unknown scope (P2) · an unknown listname (P2) ·
#   a `param ... all ...` row, D-4 (P2) · an unknown `version` (P2b) ·
#   CRLF (P4) · a truncated last line with no newline (P4) ·
#   a non-ASCII UTF-8 label read in a DIFFERENT LOCALE (P5) ·
#   a class no PDK registered (S2) · a class the map does not name (M2) ·
#   an entry whose label differs from its param, the IHP shape (S1) ·
#   an EMPTIED list that must not fall back to the seed (W3) ·
#   a flavor entry for a class with no class entry (F1b) ·
#   a whitespace-bearing field offered to the writer (W4) ·
#   a payload that WOULD run if the file were sourced (X1) or substituted (X2).
#
# ============================================================================
# WHICH ROWS ARE RED BEFORE B2 LANDS, AND WHY
# ============================================================================
# Measured against the unmodified tree (HEAD 58144934, src/xschem built
# 2026-09-03 03:10): there is no src/op_param_lists.tcl, no ::op_param_lists
# namespace, no source line in src/xschem.tcl, and
# `grep -c op_param_lists.tcl src/Makefile` is 0. Every call below therefore
# answers NOPROC through ol_ans, and every structural row answers NOFILE.
# The RED/GREEN split is printed by the run itself; see the receipt.
# The rows that are GREEN BEFORE THE CHANGE are controls and fences and are
# NOT evidence for B2 — each says only that B2 broke nothing:
#   S0    the registry B2 seeds from is live and carries the IHP triple
#   P5c   the LC_ALL=C child really does run in a non-utf-8 locale (without
#         this control, row P5 could pass vacuously in a utf-8 child)
#   C0    the three PDK recovery recipes (invariant I5) are present and must
#         still be present afterwards
#   R1    registration
#   H1    hygiene
#
# ⚠ EVERY GOLDEN BELOW WAS RUN AGAINST A SCRATCH PROTOTYPE OF THE STORE (the
# plan's own algorithm, OUTSIDE the repo, sourced ahead of this file) BEFORE
# THIS FILE WAS FINISHED, and the prototype scores 33 of 39. The six it cannot
# reach are exactly the six only the DELIVERABLE can — J2 J3 J4 X4 (the file
# must be at src/op_param_lists.tcl, sourced, installed), C1 (the three PDK
# comments) and P5 (the CHILD PROCESS must have the store, which only a shipped
# and sourced file gives it). P5's three goldens were confirmed separately by
# running its child by hand with the prototype sourced: OPLLIST came back
# 7b6964c3a9206964c3a920307d, the written file carried the utf-8 bytes twice
# and the latin-1 bytes zero times — the exact literals below. So a red row
# here is a statement about the tree, not about an unreachable golden.
#
# EIGHT SABOTAGE VARIANTS WERE RUN AGAINST THAT PROTOTYPE AND EVERY ONE WAS
# CAUGHT. Rows named are those RED BEYOND the six structural ones above:
#   the store keeps only the NAME, not the triple  -> S1b P1 P2b P3 X1 W3
#   the writer opens the real file, no `.new`      -> W1
#   `catch {uplevel #0 $line}` in the parser       -> X1 X2   ⚠ AND NOTHING ELSE
#   `owns` always answers 0 (the user never wins)  -> W3 T1 T2 F1 F1b F2 A1
#   the flavor lookup is skipped                   -> F1 F1b
#   `set_class` is a no-op (the map is frozen)     -> M3 S3 P1 P3
#   the parser stores nothing at all               -> M3 S1b P1 P2 P2b P3 P4
#                                                     X1 X2 X3 W3 T2 T3
#   `-encoding utf-8` unpinned on both channels    -> P5, and ONLY P5
#
# ⚠ TWO OF THOSE MEASUREMENTS CONTRADICT THE PLAN'S PREDICTIONS, AND BOTH
# CORRECTIONS ARE THE POINT OF THE SECTION:
#   * `uplevel #0 $line` reds X1 and X2 AND NOTHING ELSE. X3, P2 and P3 stay
#     GREEN — the payload runs, the `catch` swallows the Tcl error, and the
#     ordinary parse then proceeds normally. A suite that read a raise as the
#     evidence would score that file safe. X1 and X2 assert a SENTINEL VARIABLE
#     and a FILE ON DISK for exactly this reason.
#   * a DEAD parser does NOT leave the X rows green, because X1/X2/X3 each
#     carry a positive assertion (the data row after the payload really loaded,
#     and the awkward labels really round-tripped) beside the negative one.
#   * `-encoding utf-8` is invisible to every row but P5, and invisible even to
#     P5 in-process: under the default utf-8 locale every assertion passes. It
#     is visible only in the LC_ALL=C child, and there only on the READ side —
#     a file read as latin-1 and written back as latin-1 round-trips to the
#     same bytes, so P5's FIRST term is the load-bearing one.
#
# ============================================================================
# ITEM B2b ADDED SECTION D AND ROW C2, AND REVISED ROW A1 (1285, 1289, DD-6)
# ============================================================================
# 39 checks -> 51. B2b is the DISPLAY half of the same feature and its rows had
# nowhere else to go: test_op_annot (485 --nogui / 492 Tk) and
# test_annot_declutter_1244 (134) are pinned BY NAME AND COUNT as a hard
# acceptance row for that item, and a suite whose count is pinned cannot also
# be where new rows land.
#
# WHAT B2b ADDS, IN ONE LINE: `op_annot::text` and `op_annot::_cards_for` read
# THE SAME `params` list, so under DD-4's union the sheet gets WIDER when the
# user trims it. DD-6 adds a second descriptor key the display prefers; DD-9
# keeps `derived` rows reading the RUN so a hidden operand still computes.
# Section D's own header carries the measurement, the two amendment guarantees
# and the three premise corrections.
#
# ⚠ ROW A1's `params` GOLDEN MOVED. It golded the annotation list ALONE, which
# is HEAD's behaviour and issue 1280; under DD-4 it is the UNION. A1's other
# seven legs are untouched and a `shown` leg was added beside them.
#
# ⚠ AND TWO OF SECTION D's ROWS CANNOT BE RED AT HEAD — said out loud in that
# section's header rather than left for a reader to discover. HEAD reads no
# display key at all, so a MALFORMED one is inert (D6) and no subset can be
# violated through it. D6 is red against the presence-only guard item B2a-2
# shipped, which is the state it exists to catch.

# ============================================================================
# ITEM B2e ADDED SECTION N AND ROW C3, AND MOVED ROW D5's `params` GOLDEN
# (issues 1312 and 1292, ruling DD-13)
# ============================================================================
# 86 checks -> 102. Item B5 built the button column, went green on every tier,
# and REFUSED TO SHIP because its own measurement showed the wired Delete
# violating ruling DD-4: two broad-scope Deletes destroyed the PDK's
# declaration AND the parameter's `.save` card, and Add could not put it back.
#
# WHAT B2e ADDS, IN ONE LINE: `apply` writes `params` and `op_param_lists::seed`
# reads "the PDK's own list" back out of THAT SAME FIELD through `_params`
# (op_param_lists.tcl:705 vs :1433), so after the first apply the seed is
# whatever the last apply computed. DD-13 splits off a THIRD list — the
# DECLARATION, written by `op_annot::register` and by nothing else — and
# `_params` reads it, so the seed means what its name says and no edit can
# destroy it. Section N's own header carries B5's transcript, the fixture, and
# the four rows that are green before the change and why each one is.
#
# ⚠ ROW D5's `params` GOLDEN MOVED, and it is the ONLY landed golden that did.
# DD-13 alone fixes the seed and still leaves the deck narrowing, so `apply`'s
# union gains a third input — the type's own declaration, appended LAST. D5's
# six other terms are untouched. Rows A1, D1-D4 and D6-D10, E3 and Z1-Z4 were
# each re-derived under the new union and none of them moves: every one of them
# either owns no list, owns a list whose labels already cover the declaration,
# or reaches the declaration through an unowned list already.
#
# ⚠ NOTHING IN THIS SUITE IS RED FOR THE SIBLING DEFECT UNTIL N6. Issue 1292 —
# `apply` is the only writer of the display key and no verb removes it, so
# Reset/Defaults cannot be built on `reset` + `apply` — is the same shape as
# 1312 and is fixed in the same pass.

# ============================================================================
# THIS SUITE NEEDS NO X, AND full_audit.sh IS NOT EDITED
# ============================================================================
# There is no `bind` and no `event generate` here, so it runs identically under
# --nogui and under a display. full_audit.sh selects by GLOB
# (`ls "$HERE"/test_*.tcl | sort`, :393) and its three named lists are OPT-INS;
# row R1 says out loud that this file is in none of them. The audit denominator
# moves 379 -> 380 — diff the baseline by NAME and STATUS, never by count.
#
# Run from the repo ROOT:
#   ./src/xschem --nogui --pipe -q --nolog --script tests/headless/test_op_param_store_1245.tcl

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc check_true {name cond} { check $name [expr {$cond ? 1 : 0}] 1 }

# --- locations (cwd-independent) --------------------------------------------
set here [file normalize [file dirname [info script]]]      ;# tests/headless
set repo [file normalize [file join $here .. ..]]           ;# repo root

## ⚠ THE PROJECT SETTINGS FILE IS A SNAPSHOT, NOT AN ABSENCE (issue 1381).
## Row H1 used to assert that `<repo>/.xschem` did not exist, which was true
## only for as long as nothing ever SAVED a list there.  It is a legitimate
## user artifact -- the RDW's Save button with project scope writes exactly
## `<repo>/.xschem/op_param_lists.conf`, by design, and `op_param_lists::load`
## reads it back at startup -- so a developer who had used the feature in their
## own tree redded this suite for having used it, and the obvious way to green
## it again is to delete their file.  That happened: a real saved list was
## destroyed because a red row read as litter.  What H1 actually means is "THIS
## SUITE WROTE NOTHING HERE", so take the file's identity before anything runs
## and compare it at the end.
proc ol_conf_stamp {} {
  global repo
  set f [file join $repo .xschem op_param_lists.conf]
  if {![file exists $f]} { return {ABSENT} }
  if {[catch {list [file size $f] [file mtime $f]} st]} { return {UNREADABLE} }
  return $st
}
set H_CONF0 [ol_conf_stamp]
source [file join $here scratch.tcl]
set scratch [test_scratch op_param_store]
set OL_AUDIT [file join $here full_audit.sh]
set OL_TCL   [file join $repo src op_param_lists.tcl]
set OL_XTCL  [file join $repo src xschem.tcl]
set OL_MKIN  [file join $repo src Makefile.in]
set OL_MK    [file join $repo src Makefile]
set OL_BIN   [file join $repo src xschem]

## Anything this session might be tempted to write goes to the scratch dir.
set ::netlist_dir $scratch

## ⚠ THE SUITE STATES THE PRECISION IT MEASURES AT -- ISSUE 1345.  Section D's
## goldens went through op_annot::text when item R5 (issue 1341) re-measured
## them into engineering notation, and `set_ne ev_precision 4`
## (src/xschem.tcl:18540) is only a DEFAULT: a ~/.xschem/xschemrc carrying
## `set ev_precision 6` reds D1 D2 D4 D6 D8 D10 with nothing whatever wrong in
## the tree (MEASURED with `--preinit 'set ev_precision 6'`).  Same fragility
## the adversary found on row EN6 of test_rdw_window_1245, same repair: state
## it, then put the reader's own value back.
set OL_EVP_SAVE [expr {[info exists ::ev_precision] ? $::ev_precision : {NOVAR}}]
set ::ev_precision 4

# ============================================================================
# THE ANSWER DISCIPLINE — AN ABSENT STORE MUST NEVER SATISFY A GOLDEN
# ============================================================================
# Copied from rs_ans (tests/headless/test_rdw_seam_1245.tcl:196). Two rules,
# both lessons this batch already paid for:
#   * a row must be able to FIRE in the RED state. A bare call to a proc that
#     does not exist raises, and a raise at global level under --pipe stops
#     Tcl_AppInit DEAD — the whole file dies mid-run with `ok` lines and NO
#     verdict (item A2's lesson 6). Every call below goes through a wrapper.
#   * "invalid command name ..." must not be able to satisfy a row expecting
#     the empty string.
proc ol_ans {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  set rc [catch {uplevel #0 [linsert $args 0 $cmd]} r]
  if {$rc} { return "RAISED:$r" }
  return $r
}
proc ol_defined {cmd} { return [expr {[llength [info commands $cmd]] ? 1 : 0}] }
proc ol_nocomment {t} {
  set out {}
  foreach l [split $t "\n"] { if {[regexp {^\s*#} $l]} continue ; lappend out $l }
  return [join $out "\n"]
}
proc ol_body {cmd} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  if {[catch {info body $cmd} b]} { return "RAISED:$b" }
  return [ol_nocomment $b]
}
proc ol_count {hay needle} {
  if {$needle eq {}} { return 0 }
  set n 0 ; set i 0
  while {[set i [string first $needle $hay $i]] >= 0} { incr n ; incr i }
  return $n
}
proc ol_has {hay needle} { return [expr {[string first $needle $hay] >= 0 ? 1 : 0}] }
proc ol_slurp {path} {
  if {![file isfile $path]} { return {} }
  set fd [open $path r] ; fconfigure $fd -encoding utf-8
  set d [read $fd] ; close $fd ; return $d
}
## Exact bytes, for the encoding rows and for byte-identity comparisons.
proc ol_bytes {path} {
  if {![file isfile $path]} { return NOFILE }
  set fd [open $path r] ; fconfigure $fd -translation binary -encoding binary
  set d [read $fd] ; close $fd ; return $d
}
proc ol_hex {path} {
  set d [ol_bytes $path]
  if {$d eq {NOFILE}} { return NOFILE }
  return [binary encode hex $d]
}
## Write a fixture with EXACT bytes: no translation, no re-encoding. The CRLF
## and UTF-8 rows depend on this writer not helping.
proc ol_put {path bytes} {
  file mkdir [file dirname $path]
  set fd [open $path w] ; fconfigure $fd -translation binary -encoding binary
  puts -nonewline $fd $bytes ; close $fd
  return $path
}
## A conf fixture from a list of LINES, with the line ending named explicitly.
proc ol_conf {path lines {eol "\n"} {trailing 1}} {
  set t [join $lines $eol]
  if {$trailing} { append t $eol }
  return [ol_put $path [encoding convertto utf-8 $t]]
}
## The store's own report count. NOPROC-safe, and `said` MUST be a list.
proc ol_nsaid {} {
  set s [ol_ans ::op_param_lists::said]
  if {$s eq {NOPROC}} { return NOPROC }
  if {[catch {llength $s} n]} { return "BADSAID:$s" }
  return $n
}
## How many SEPARATE reports name <needle>. Counting substring hits inside one
## report is wording-dependent — a sentence that names the losing type twice
## would read as two reports — and "reported once" is a statement about the
## number of times the user is told, not about the prose.
proc ol_saidhits {needle} {
  set s [ol_ans ::op_param_lists::said]
  if {$s eq {NOPROC}} { return NOPROC }
  if {[catch {llength $s} n]} { return "BADSAID:$s" }
  set hits 0
  foreach r $s { if {[string first $needle $r] >= 0} { incr hits } }
  return $hits
}
proc ol_saidtext {} {
  set s [ol_ans ::op_param_lists::said]
  if {$s eq {NOPROC}} { return {} }
  if {[catch {join $s "\n"} t]} { return $s }
  return $t
}
proc ol_reset {} {
  ol_ans ::op_param_lists::reset
  ol_ans ::op_param_lists::said_clear
  return {}
}

# ============================================================================
# ITEM B2c's HELPERS (issues 1276, 1277, 1281, 1288 — rulings DD-7 and DD-8)
# ============================================================================
# Four questions this item asks that no helper above can answer without one:
#
#   * WHICH ENTRY WON. `effective` answers a whole list of triples and the
#     precedence rows care only about which of two entries answered. Comparing
#     whole lists makes a FAIL line unreadable and hides WHICH glob won behind
#     six words of payload, so `ol_lbl` reduces the answer to its first LABEL
#     and keeps NOPROC / RAISED: / NONE distinguishable from a real label.
#   * WHETHER THE FILE'S OWN SENTENCE IS TRUE. Row F5 does not restate the
#     precedence rule — it READS it out of a freshly written settings file and
#     builds the case the file describes. `ol_precedence_eg` is that reader.
#     Issue 1277's still-open item 2 is explicit about why: "the fence must be
#     generated FROM the emitted comment, not written beside it, or the two
#     drift again — they drifted twice now."
#   * HOW MANY TIMES A LINE APPEARS. DD-7's merge must replace a row IN PLACE,
#     so "written once" and "written twice" are the whole difference between a
#     merge and an append. `ol_lines_eq` counts whole lines, exactly.
#   * WHAT THE REQUIRED ARITY IS. `write_body` and `load_conf` each gain an
#     OPTIONAL trailing argument; the required arity must not move or every
#     existing caller breaks. `ol_reqargs` counts arguments with no default.
proc ol_lbl {triples} {
  if {$triples eq {NOPROC}} { return NOPROC }
  if {[string match {RAISED:*} $triples]} { return $triples }
  if {[catch {llength $triples} n]} { return BADLIST }
  if {$n == 0} { return NONE }
  if {[catch {lindex [lindex $triples 0] 0} l]} { return BADLIST }
  return $l
}
## Every WHOLE LINE of <text> equal to <line>, after trimming. A merge that
## appends instead of replacing answers 2 here; one that drops the row answers 0.
proc ol_lines_eq {text line} {
  if {$text eq {NOFILE}} { return NOFILE }
  set n 0
  foreach l [split $text "\n"] { if {[string trim $l] eq $line} { incr n } }
  return $n
}
## The comment block of an emitted file, flattened: leading `#` stripped and all
## runs of whitespace collapsed, so a sentence may WRAP across lines however the
## writer likes and still be readable by the fence.
proc ol_flatcomment {text} {
  set flat {}
  foreach l [split $text "\n"] {
    if {![regexp {^\s*#} $l]} continue
    regsub {^\s*#\s?} $l {} l
    append flat " " $l
  }
  regsub -all {\s+} $flat { } flat
  return [string trim $flat]
}
## THE SENTENCE FENCE'S READER (ruling DD-8, issue 1277 item 2).
## Pulls the worked example out of the emitted header:
##   e.g. `flavor <class> <glob>` above `flavor <class> <glob>` wins on cell
##        <cellname>; swap the two rows and the bare * wins.
## Answers {c1 g1 c2 g2 cell}, or {} when the file states no such example — and
## {} FAILS row F5 rather than skipping it, because a file that does not say
## what its own precedence rule is is exactly the state this item exists to end.
proc ol_precedence_eg {text} {
  set flat [ol_flatcomment $text]
  set pat {e\.g\. `flavor (\S+) (\S+)` above `flavor (\S+) (\S+)` wins on cell (\S+?);}
  if {![regexp $pat $flat -> c1 g1 c2 g2 cell]} { return {} }
  return [list $c1 $g1 $c2 $g2 $cell]
}
## How many arguments a proc REQUIRES (no default, and `args` never counts).
proc ol_reqargs {cmd} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  if {[catch {info args $cmd} as]} { return NOARGS }
  set n 0
  foreach a $as {
    if {$a eq {args}} continue
    if {[info default $cmd $a _ol_d]} continue
    incr n
  }
  return $n
}
## How many SEPARATE reports match <pattern> (`string match`, so a pattern may
## span the middle of a sentence). Wording that must be present is pinned this
## way rather than by whole-string equality: the sentence is the implementer's
## to write, the FACTS it names are not.
proc ol_saidmatch {pat} {
  set s [ol_ans ::op_param_lists::said]
  if {$s eq {NOPROC}} { return NOPROC }
  if {[catch {llength $s} n]} { return "BADSAID:$s" }
  set hits 0
  foreach r $s { if {[string match $pat $r]} { incr hits } }
  return $hits
}

# ============================================================================
# THE DISPLAY-KEY HELPERS (item B2b — rulings DD-6, its AMENDMENT, and DD-9)
# ============================================================================
# Section D below asks three questions HEAD cannot be asked directly, so the
# reading of an answer needs the same discipline `ol_ans` gives a call:
#
#   * `dict get $d shown` RAISES at HEAD (`key "shown" not known in
#     dictionary`), and a raise at global level under --pipe stops
#     Tcl_AppInit DEAD — MEASURED: the planner's own driver died mid-file at
#     its first bare `dict get ... shown`, printing four sections and no
#     verdict. `ol_dkey` answers the DATA word NOKEY instead, so a row can
#     FIRE in the red state and say WHY.
#   * a rendered annotation block is a formatted STRING, not a list, and the
#     interesting question is which LABELS reached the sheet and what value
#     each carries. `ol_rowlabels` / `ol_rowval` read the mint actions.c:2172
#     parses (`label = value`, and `label =` with nothing after it for a blank
#     row — ruling D9b's format, pinned from the C side by
#     test_annot_declutter_1244.tcl:2336).
proc ol_rc {cmd args} {
  if {![llength [info commands $cmd]]} { return NOPROC }
  return [catch {uplevel #0 [linsert $args 0 $cmd]}]
}
## one key of one descriptor, without a raise: NOPROC / RAISED:... / NOKEY.
proc ol_dkey {type key} {
  set d [ol_ans ::op_annot::descriptor $type]
  if {$d eq {NOPROC}} { return NOPROC }
  if {[string match {RAISED:*} $d]} { return $d }
  if {[catch {dict exists $d $key} e]} { return BADDESC }
  if {!$e} { return NOKEY }
  if {[catch {dict get $d $key} v]} { return "RAISED:$v" }
  return $v
}
## the LABELS a rendered block actually drew, in draw order.
proc ol_rowlabels {block} {
  set out {}
  foreach l [split [string trimright $block "\n"] "\n"] {
    if {[string trim $l] eq {}} continue
    set i [string first "=" $l]
    if {$i < 0} { lappend out "NOEQ:$l" ; continue }
    lappend out [string trim [string range $l 0 [expr {$i - 1}]]]
  }
  return $out
}
## the VALUE drawn against <label>: {} for a blank row, NOROW when not drawn.
proc ol_rowval {block label} {
  foreach l [split [string trimright $block "\n"] "\n"] {
    set i [string first "=" $l]
    if {$i < 0} continue
    if {[string trim [string range $l 0 [expr {$i - 1}]]] ne $label} continue
    return [string trim [string range $l [expr {$i + 1}] end]]
  }
  return NOROW
}
## is <label> drawn at all?
proc ol_drawn {block label} {
  return [expr {[ol_rowval $block $label] eq {NOROW} ? 0 : 1}]
}

# --- the goldens the PDKs ship ----------------------------------------------
# ⚠ IHP's, NOT sky130's. The whole point of the item is the first triple.
set OL_MOS6 {{id ids 0} {gm gm 1} {gds gds 1} {vgs vgs 2} {vth vth 2} {vds vds 2}}
set OL_NPN6 {{ic ic 0} {ib ib 0} {gm gm 1} {go go 1} {vbe vbe 2} {vbc vbc 2}}

# ============================================================================
# SECTION J — WIRED UP SO IT ACTUALLY SHIPS
# ============================================================================
# A new helper .tcl that is SOURCED but not INSTALLED is a known failure class
# in this tree (issue 0424: the installed binary segfaulted at startup, exit
# 139, with 275 in-tree checks green). Its MIRROR — installed but never sourced
# — is dead code in-tree and dead code installed, with every structural check
# still green. Both halves are pinned here, plus the runtime half: `info
# commands` inside the RUNNING binary is the only one of the four that cannot
# be satisfied by a comment.
#
# ⚠ B2's Files cell OMITS src/xschem.tcl and is wrong: without a bare
# `source $XSCHEM_SHAREDIR/op_param_lists.tcl` line after :16749's op_annot.tcl
# row J1 cannot pass. Item B3 also edits src/xschem.tcl, for a menu entry in a
# different region; the two edits do not overlap.
# Copied from SEL75-SEL81, tests/headless/test_results_select.tcl:518-541.
# ALL FOUR ROWS RED BEFORE B2.

## the words of Makefile.in's install list (r2_shares, test_results_select.tcl:466)
proc ol_shares {text} {
  if {![regexp {put\s+/local/install_shares\s*\{([^\}]*)\}} $text -> blk]} { return {} }
  return [regexp -all -inline {\S+} $blk]
}
set OL_API {class set_class seed owns get_list set_list effective reset said
            said_clear conf_path load_conf load write_conf write_body apply}
set J1_GOT {}
foreach _p $OL_API { lappend J1_GOT [ol_defined ::op_param_lists::$_p] }
set J1_EXP {}
foreach _p $OL_API { lappend J1_EXP 1 }
check {J1 the whole store API is defined IN THE RUNNING BINARY, which is the one half of the wiring a comment cannot satisfy} \
  $J1_GOT $J1_EXP

check {J2 the file is on disk and src/xschem.tcl carries exactly ONE UNCOMMENTED bare source line for it} \
  [list [expr {[file isfile $OL_TCL] ? 1 : 0}] \
        [llength [lsearch -all -inline -regexp [split [ol_slurp $OL_XTCL] "\n"] \
                    {^\s*source\s+\$XSCHEM_SHAREDIR/op_param_lists\.tcl\s*$}]]] \
  {1 1}

# THE ./configure RECEIPT, AS A TEST RATHER THAN A TRANSCRIPT LINE. Editing
# Makefile.in alone installs nothing: src/Makefile is GENERATED, gitignored and
# has no self-regeneration rule, so a tracked-correct .in sits happily beside a
# stale Makefile and `make` never notices. The parse is proved, not assumed —
# it must find a name that IS in the list and must not find one that is not.
check {J3 the ./configure receipt: the word is in Makefile.in's install_shares, the parse discriminates, and the GENERATED Makefile carries BOTH the install and the uninstall rule} \
  [list [expr {[lsearch -exact [ol_shares [ol_slurp $OL_MKIN]] op_param_lists.tcl] >= 0 ? 1 : 0}] \
        [expr {[lsearch -exact [ol_shares [ol_slurp $OL_MKIN]] op_annot.tcl] >= 0 ? 1 : 0}] \
        [expr {[lsearch -exact [ol_shares [ol_slurp $OL_MKIN]] no_such_helper.tcl] >= 0 ? 1 : 0}] \
        [expr {[string match {*install -f op_param_lists.tcl*} [ol_slurp $OL_MK]] ? 1 : 0}] \
        [expr {[string match "*rm \"\$(XSHAREDIR)\"/op_param_lists.tcl*" [ol_slurp $OL_MK]] ? 1 : 0}]] \
  {1 1 0 1 1}

# SOURCE-TIME PURITY, BEHAVIOURALLY. A bare source line puts this file inside
# tests/headless/test_startup_guard_0663's contract: a raise at SOURCE TIME
# aborts startup. op_annot.tcl:224-231 states the rule for itself and B2
# inherits it — define procs and literal namespace variables, and nothing else.
# The strongest statement of that is that the file sources CLEANLY INTO A BARE
# TCL INTERPRETER, which has no `xschem` command, no ::op_annot and no
# XSCHEM_SHAREDIR: if it needs any of them at source time, this row reds.
# Sourcing it TWICE must also be a no-op, the way op_annot.tcl's
# `if {![array exists desc]}` guard makes its own re-source one.
set J4_RC1 NOFILE ; set J4_RC2 NOFILE ; set J4_NS 0 ; set J4_LITTER 1
if {[file isfile $OL_TCL]} {
  set J4_PROBE [file join $scratch j4probe]
  file mkdir $J4_PROBE
  catch {interp delete ol_j4}
  interp create ol_j4
  set J4_RC1 [catch {ol_j4 eval [list source $OL_TCL]} J4_E1]
  set J4_RC2 [catch {ol_j4 eval [list source $OL_TCL]} J4_E2]
  set J4_NS  [ol_j4 eval {expr {[namespace exists ::op_param_lists] ? 1 : 0}}]
  ## nothing was read, stat'ed into existence or written at source time
  set J4_LITTER [llength [glob -nocomplain -directory $J4_PROBE *]]
  interp delete ol_j4
}
check {J4 SOURCE-TIME PURITY: the file sources cleanly, and twice, into a BARE Tcl interpreter that has no xschem command and no ::op_annot — so a bare source line at startup cannot abort it} \
  [list $J4_RC1 $J4_RC2 $J4_NS $J4_LITTER] {0 0 1 0}

# ⚠ J5 PINS THE PRIVATE NAMES ON PURPOSE (item B2c). Two of this item's four
# issues were implemented twice and refuted twice, and the sabotage runs that
# keep the third attempt honest disable ONE proc at a time by name — a rename
# would make every one of them silently pass. The two OPTIONAL arguments are
# pinned the other way round: `write_body` and `load_conf` each gain a trailing
# argument (DD-7), and their REQUIRED arity must NOT move, because row J1 and
# every existing caller in this file passes exactly one.
set J5_PROCS {_key _row_id _dup_index _key_fields _flavor_matches_class
              _resolve_target _target_why}
set J5_GOT {} ; set J5_EXP {}
foreach _p $J5_PROCS { lappend J5_GOT [ol_defined ::op_param_lists::$_p] ; lappend J5_EXP 1 }
check {J5 the pinned API does not move: write_body and load_conf each still REQUIRE exactly one argument, and the seven procs this item's rows and sabotage runs address by name are all defined} \
  [list [ol_reqargs ::op_param_lists::write_body] \
        [ol_reqargs ::op_param_lists::load_conf] \
        $J5_GOT] \
  [list 1 1 $J5_EXP]

# ============================================================================
# SECTION M — THE CLASS MAP IS DATA, NOT A `switch`
# ============================================================================
# §3.4: the classification vocabulary is ragged and sky130 spells a resistor
# three ways. Measured beyond that, the shipped `type=` census also carries
# tokens §4.3's map does not name at all — sky130 ships `varactor`, `npn`,
# `pnp`, `pwell_resistor`, `p_diffusion_resistor`, `n_diffusion_resistor`,
# `high_precision_p`; IHP ships `pnp` (not `vertical_pnp`), `inductor`, `esd`;
# and xschem_library uses `type=` for arbitrary part numbers (2N3906, 4001,
# 12SK7). The token space is OPEN, so a `switch` is provably wrong.
#
# ⚠ AN UNMAPPED TOKEN IS ITS OWN CLASS — identity, never {} and never a raise.
# Returning {} would silently lose the lists of every token nobody anticipated,
# which is the failure that makes the tool useless on the next PDK; raising
# would contradict op_annot::descriptor's own rule that "this type is not
# annotated" is a DATA condition. Identity makes the map an OVERRIDE table
# rather than a gate.
#
# ⚠ THE SHIPPED DEFAULT IS EXACTLY §4.3's FIVE GROUPS AND NOTHING MORE. A map
# entry is a CLAIM that two tokens share one list, and `varactor -> capacitor`
# or `esd -> diode` are groupings no ruling covers: inventing them is the shape
# D-4 forbids, one level up. Row M2 is what makes leaving them out harmless.
# ALL THREE ROWS RED BEFORE B2.
ol_reset
set M1_TOK {nmos pmos res poly_resistor high_precision_poly_resistor
            high_precision_poly_p capacitor moscap diode vertical_npn
            vertical_pnp}
set M1_GOT {}
foreach _t $M1_TOK { lappend M1_GOT [ol_ans ::op_param_lists::class $_t] }
check {M1 the shipped default map is §4.3's five groups, including sky130's THREE resistor spellings} \
  $M1_GOT \
  {mos mos resistor resistor resistor resistor capacitor capacitor diode bipolar bipolar}

set M2_TOK {varactor esd inductor pnp npn 2N3906 pwell_resistor}
set M2_GOT {}
foreach _t $M2_TOK { lappend M2_GOT [ol_ans ::op_param_lists::class $_t] }
check {M2 a token nobody mapped is its OWN class and does not raise — every one of these is a `type=` token measured present in a shipped library} \
  $M2_GOT $M2_TOK

ol_reset
set M3_CONF [ol_conf [file join $scratch m3.conf] {
  {version 2}
  {class esd diode}
  {class nmos widget}
}]
set M3_L1 [ol_ans ::op_param_lists::load_conf $M3_CONF]
set M3_A  [list [ol_ans ::op_param_lists::class esd] [ol_ans ::op_param_lists::class nmos]]
set M3_W  [ol_ans ::op_param_lists::write_conf [file join $scratch m3.out]]
ol_reset
set M3_L2 [ol_ans ::op_param_lists::load_conf [file join $scratch m3.out]]
set M3_B  [list [ol_ans ::op_param_lists::class esd] [ol_ans ::op_param_lists::class nmos] \
                [ol_ans ::op_param_lists::class pmos] [ol_ans ::op_param_lists::class diode]]
check {M3 the map is EXTENDABLE and OVERRIDABLE, not a switch: `class` carries no switch, a conf row adopts a new token and overrides a shipped one, both survive a write+reload, and the shipped defaults the file never mentioned still apply} \
  [list [ol_count [ol_body ::op_param_lists::class] switch] \
        $M3_L1 $M3_A $M3_W $M3_L2 $M3_B] \
  [list 0 1 {diode widget} 1 1 {diode widget mos diode}]

# ============================================================================
# SECTION CL — ISSUE 1373: THE DISPLAY NAME OF A CLASS, AND WHY IT IS NOT THE
# KEY SHOUTED
# ============================================================================
# The user, on their own M18: "said add to all mos (why is that not uppercase?
# MOS is an acronym!)". Every surface of the Results Display Window
# interpolated `$cls` — THIS store's primary key — straight into prose, so the
# radiobutton read `every device of class mos`. `op_param_lists::class_label`
# is the ONE accessor that answers the human spelling, and it lives here rather
# than in rdw.tcl for a reason section M already states one concept over: this
# file may not call `rdw::` (source-time purity, row J4), so an accessor over
# there could never be reached by the store's own sentences — and a second copy
# is the two-wordings drift `rdw::_list_name` was written to stop.
#
# ⚠ THE KEY DOES NOT MOVE, AND ROW CL3 IS WHY THAT MATTERS RATHER THAN BEING A
# STYLE NOTE. A class key indexes `lists`, `owned` and `warned`, is compared
# with `eq` by `_flavor_matches_class`, and is a FIELD THE USER TYPES into a
# settings file (`list class mos annotation`). `MOS` has no space, so unlike a
# two-word gloss it LOOKS like a key — and a user who reads "the MOS annotation
# list" and writes `list class MOS annotation` gets a silently dead entry.
#
# ⚠ AND IT IS A TABLE, NOT `string toupper` — row CL4. The identity
# fallthrough of `class` (row M2) mints `pwell_resistor`, `high_precision_p`
# and `subcircuit` from any PDK's `type=` tokens; shouting those would be a
# second defect wearing the first one's fix. The user's rule is "acronyms upper
# case", not "everything upper case".
#
# ⚠ THE STORE'S OWN KEY-SHAPED MESSAGES ARE DELIBERATELY NOT ROUTED, and row
# RD4 below already golds one of them (`a second entry for label "id" in class
# mos annotation`) in the key's own spelling. `_dup_why`, `_key_why`,
# `set_list`'s key reports, `seed`'s divergence report and the parser's reports
# all print the class as a settings-file field the user types back; a reader who
# "fixes" that inconsistency in the wrong direction reds RD4.
ol_reset
set CL1_SHIPPED {}
foreach _c {mos resistor capacitor diode bipolar} {
  lappend CL1_SHIPPED [ol_ans ::op_param_lists::class_label $_c]
}
check {CL1 THE USER'S OWN COMPLAINT, ANSWERED: `mos` reads MOS, and the other four classes the shipped classmap's right-hand side really carries are already their own human spelling and come back UNTOUCHED through the same identity return an unmapped key takes — the table lists only rows whose display differs from the key} \
  $CL1_SHIPPED {MOS resistor capacitor diode bipolar}

set CL2_ACR {}
foreach _c {npn pnp esd} { lappend CL2_ACR [ol_ans ::op_param_lists::class_label $_c] }
set CL2_ID {}
## ⚠ ONE LINE, DELIBERATELY. A wrapped braced literal carries the newline into
## its own string representation, so the expected value would never compare
## equal to the list the loop below rebuilds.
set CL2_IDK {varactor inductor subcircuit pwell_resistor p_diffusion_resistor n_diffusion_resistor high_precision_p 2N3906 zzz_no_such_class {}}
foreach _c $CL2_IDK { lappend CL2_ID [ol_ans ::op_param_lists::class_label $_c] }
check {CL2 THE RULE IS "ACRONYMS UPPER CASE", NOT "EVERYTHING UPPER CASE": the three acronym class keys the identity fallthrough really mints on the shipped sky130 and IHP trees read NPN, PNP and ESD, while every snake_case and part-number key it also mints — and an unmapped key, and the empty string — comes back BYTE-IDENTICAL, neither shouted nor mangled} \
  [list $CL2_ACR $CL2_ID] [list {NPN PNP ESD} $CL2_IDK]

## THE FENCE THE USER'S DATA DEPENDS ON. The display name is not a key: writing
## it into a settings file must not silently adopt the list.
ol_reset
set CL3_W  [ol_ans ::op_param_lists::set_list class mos annotation {{gm gm 1}}]
set CL3_D  [ol_ans ::op_param_lists::class_label mos]
check {CL3 `class_label` NEVER RENAMES ANYTHING: after a real write at `class mos`, the store still answers that list under the KEY and answers NOTHING under the display name — `get_list` empty, `owns` 0, `governs` silent — because keys are compared with `eq`, so a fix that had renamed the key would have killed every `list class mos annotation` row a user has already typed} \
  [list $CL3_W $CL3_D \
        [ol_ans ::op_param_lists::get_list class mos annotation] \
        [ol_ans ::op_param_lists::owns class mos annotation] \
        [ol_ans ::op_param_lists::get_list class $CL3_D annotation] \
        [ol_ans ::op_param_lists::owns class $CL3_D annotation] \
        [ol_ans ::op_param_lists::governs mos annotation foo.sym] \
        [ol_ans ::op_param_lists::governs $CL3_D annotation foo.sym]] \
  [list 1 MOS {{gm gm 1}} 1 {} 0 {class mos} {}]

## SOURCE-TIME PURITY AND THE ANTI-`toupper` FENCE, IN ONE ROW. The table is a
## LITERAL namespace variable guarded exactly as `classmap` is (row J4's
## contract), and the accessor's body carries no case-folding command at all —
## which is what stops the obvious wrong fix from being reintroduced by a later
## reader who sees `MOS` and reaches for the one-liner.
set CL4_RC1 NOFILE ; set CL4_RC2 NOFILE ; set CL4_A {} ; set CL4_B {}
if {[file isfile $OL_TCL]} {
  catch {interp delete ol_cl4}
  interp create ol_cl4
  set CL4_RC1 [catch {ol_cl4 eval [list source $OL_TCL]} CL4_E1]
  set CL4_A [ol_cl4 eval {::op_param_lists::class_label mos}]
  ## a user's own override must survive a SECOND source of the file
  ol_cl4 eval {::op_param_lists::set_class_label mos {metal-oxide}}
  set CL4_RC2 [catch {ol_cl4 eval [list source $OL_TCL]} CL4_E2]
  set CL4_B [ol_cl4 eval {::op_param_lists::class_label mos}]
  interp delete ol_cl4
}
set CL4_BODY [ol_body ::op_param_lists::class_label]
check {CL4 THE TABLE IS DATA AND THE ACCESSOR IS PURE: it answers inside a BARE Tcl interpreter with no xschem command, a second source does not reset an override the way an unguarded `array set` would, and the body carries no `string toupper`, `string totitle` or `string map` — the blind case fold is the wrong fix this row exists to keep out} \
  [list $CL4_RC1 $CL4_A $CL4_RC2 $CL4_B \
        [ol_count $CL4_BODY {toupper}] [ol_count $CL4_BODY {totitle}] \
        [ol_count $CL4_BODY {string map}] [ol_count $CL4_BODY {switch}]] \
  [list 0 MOS 0 {metal-oxide} 0 0 0 0]

## THE EXTENSION DOOR, matching `set_class` (row M3): a PDK whose class keys
## this table has never heard of gets in from an rc, and the two tables stay
## separate — a display name is not a classification and must not become one.
## ⚠ THE KEY IS ONE THIS SUITE NEVER READS AGAIN. There is no `unset` door,
## so a row that overrode a REAL class key would leave the override standing
## for every later row in the file.
ol_reset
set CL5_SET [ol_ans ::op_param_lists::set_class_label cl5_gan_hemt {GaN HEMT}]
check {CL5 the display table is EXTENDABLE from an rc and is a SECOND table, not a second classification: naming a display for a class key this build has never heard of changes what a person reads, leaves `class` — the token-to-class map — untouched for that same token, does not disturb the shipped rows, and marks nothing dirty, because a display name is not a settings-file row for the writer to round-trip} \
  [list $CL5_SET [ol_ans ::op_param_lists::class_label cl5_gan_hemt] \
        [ol_ans ::op_param_lists::class cl5_gan_hemt] \
        [ol_ans ::op_param_lists::class_label mos] \
        [ol_ans ::op_param_lists::class_label resistor] \
        [ol_count [ol_body ::op_param_lists::set_class_label] {_mark_dirty}]] \
  [list {GaN HEMT} {GaN HEMT} cl5_gan_hemt MOS resistor 0]
ol_reset

# ============================================================================
# SECTION S — THE PDK SEED (D-7), AND THE THREE MEASUREMENTS
# ============================================================================
# The registry is EMPTY at a bare headless launch: descriptors arrive when a
# PDK's *_procs.tcl is sourced from a --script rc (op_annot.tcl:227 explains
# why never from xschemrc). This suite sources IHP's, and IHP's ONLY, because
# it is the one PDK in the tree whose first triple has LABEL != PARAM.
set S_PDK [file join $repo ihp-sg13g2 sg13g2_procs.tcl]
set S_SRC [catch {uplevel #0 [list source $S_PDK]} S_ERR]
check {S0 CONTROL the registry B2 seeds from is live and really does carry the IHP triple whose label differs from its param — without this the whole section is vacuous} \
  [list $S_SRC \
        [ol_ans ::op_annot::descriptor vertical_pnp] \
        [expr {[catch {dict get [::op_annot::descriptor nmos] params} p] ? "RAISED" : $p}] \
        [expr {[catch {dict get [::op_annot::descriptor vertical_npn] params} q] ? "RAISED" : $q}]] \
  [list 0 {} $OL_MOS6 $OL_NPN6]

ol_reset
# ---------------------------------------------------------------------------
# SECTION N's BACKWARD-COMPATIBILITY SNAPSHOT — TAKEN HERE BECAUSE IT CANNOT BE
# TAKEN THERE (item B2e, ruling DD-13).
# Row N9a asks what the SHIPPED register sites leave behind, and the registry
# stops being shipped-shaped at :2149, where section A begins rewriting it. So
# the shipped state is read ONCE, here, immediately after S0 has proved the PDK
# really loaded and before any row of this suite has registered anything of its
# own. Reading it in section N instead would gold this suite's OWN fixtures and
# say nothing at all about a PDK.
# ⚠ THE ENUMERATION IS DELIBERATE AND IS A TEST-ONLY LIBERTY. `op_param_lists`
# may not enumerate ::op_annot::desc (there is no published enumerator — issue
# 1274, and `_params`'s header says why); a suite asking "did EVERY shipped
# descriptor keep working" has no other way to ask it.
set N_SHIPTYPES [lsort [array names ::op_annot::desc]]
set N_SHIPPAIRS {}
foreach _t $N_SHIPTYPES {
  lappend N_SHIPPAIRS [expr {[ol_dkey $_t declared] eq [ol_dkey $_t params] ? 1 : 0}]
}
set N_SHIPNMOS [ol_dkey nmos declared]
set N_SHIPPMOS [ol_dkey pmos declared]
set N_SHIPNPN  [ol_dkey vertical_npn declared]
set N_SHIPSEED [ol_ans ::op_param_lists::seed mos]
set N_SHIPEFF  [ol_ans ::op_param_lists::effective mos annotation]
# ---------------------------------------------------------------------------
set S1_SEED [ol_ans ::op_param_lists::seed mos]
check {S1 THE IHP TRIPLE: seed mos answers six {label param kind} triples whose first is {id ids 0} — label `id`, param `ids`, THEY DIFFER — and all three fields are carried} \
  [list $S1_SEED \
        [expr {[catch {lindex $S1_SEED 0 0} a] ? "RAISED" : $a}] \
        [expr {[catch {lindex $S1_SEED 0 1} b] ? "RAISED" : $b}] \
        [expr {[catch {lindex $S1_SEED 0 2} c] ? "RAISED" : $c}] \
        [expr {[catch {llength [lindex $S1_SEED 0]} n] ? "RAISED" : $n}]] \
  [list $OL_MOS6 id ids 0 3]

# THE ROW THAT SEES THE SILENT REWRITE. A store keeping only the name
# round-trips sky130 and gf180 perfectly and turns IHP's `id` row into `ids`
# on the way back in.
ol_reset
set S1B_P [file join $scratch s1b.conf]
ol_ans ::op_param_lists::set_list class mos annotation [ol_ans ::op_param_lists::seed mos]
set S1B_W [ol_ans ::op_param_lists::write_conf $S1B_P]
ol_reset
set S1B_L [ol_ans ::op_param_lists::load_conf $S1B_P]
check {S1b the IHP triple survives write -> reset -> load with LABEL AND PARAM AND KIND intact — a store that persists only the name reds here and nowhere else} \
  [list $S1B_W $S1B_L [ol_ans ::op_param_lists::get_list class mos annotation] [ol_nsaid]] \
  [list 1 1 $OL_MOS6 0]

# THE MAP IS NOT ONTO, AND THAT IS NORMAL.
ol_reset
::op_annot::register zznoparams {devpath {@x.foo}}
ol_ans ::op_param_lists::set_class zznoparams zznp
check {S2 the map is NOT ONTO and must not raise: bipolar seeds from vertical_npn alone though `vertical_pnp` is unregistered, three mapped classes NO PDK registers answer {}, and a descriptor with no `params` key contributes nothing} \
  [list [ol_ans ::op_param_lists::seed bipolar] \
        [ol_ans ::op_param_lists::seed resistor] \
        [ol_ans ::op_param_lists::seed capacitor] \
        [ol_ans ::op_param_lists::seed diode] \
        [ol_ans ::op_param_lists::seed zznp]] \
  [list $OL_NPN6 {} {} {} {}]

# THE CLASS-SEED CONFLICT, WHICH NO SHIPPED PDK PRODUCES. Every PDK registers
# nmos and pmos with byte-identical params, so this rule ships unexercised
# unless the suite builds the disagreement itself. FIRST BY LEXICAL TYPE-TOKEN
# ORDER WINS, NOTHING IS EVER MERGED — a merged list is one no PDK ever
# declared, which is the invented data D-4 forbids — and the divergence is
# reported ONCE, not once per call.
ol_reset
::op_annot::register zzalpha {params {{aa aa 0} {bb bb 1}}}
::op_annot::register zzbeta  {params {{cc cc 0} {dd dd 1} {ee ee 2}}}
ol_ans ::op_param_lists::set_class zzalpha zzsyn
ol_ans ::op_param_lists::set_class zzbeta  zzsyn
ol_ans ::op_param_lists::said_clear
set S3_A [ol_ans ::op_param_lists::seed zzsyn]
set S3_B [ol_ans ::op_param_lists::seed zzsyn]
set S3_SAID [ol_saidtext]
check {S3 two types in one class that DISAGREE: the first by lexical type-token order wins byte for byte, nothing is merged, and the divergence is reported ONCE across two calls and names the loser} \
  [list $S3_A $S3_B \
        [expr {[catch {llength $S3_A} n] ? "RAISED" : $n}] \
        [ol_saidhits zzbeta] \
        [ol_has $S3_SAID zzsyn]] \
  [list {{aa aa 0} {bb bb 1}} {{aa aa 0} {bb bb 1}} 2 1 1]

# ============================================================================
# SECTION P — THE STRICT PARSER (DD-3)
# ============================================================================
# The reader does NO source, NO eval, NO subst and NO substitution of any kind.
# Anything it does not recognise is REPORTED and SKIPPED, and the rest of the
# file still loads. Precedent: action_registry.tcl:66 (skip blank, skip `#`,
# trim a trailing \r) and :329 (report-and-skip per malformed row).
# ALL RED BEFORE B2.
ol_reset
set P1_LINES [list \
  {version 2} \
  {# a comment line, and the blank line below it} \
  {} \
  {class esd diode} \
  {param class mos annotation id ids 0} \
  {param class mos annotation gm gm 1} \
  {param class mos summary vth vth 2} \
  {param flavor mos *nfet_01v8_lvt* annotation vdsat vdsat 5}]
set P1_CONF [ol_conf [file join $scratch p1.conf] $P1_LINES]
set P1_L [ol_ans ::op_param_lists::load_conf $P1_CONF]
check {P1 a good file loads in FILE ORDER with all three fields intact, across both scopes and both list names, and an integer kind the wrapper does not name (5) survives unchanged} \
  [list $P1_L \
        [ol_ans ::op_param_lists::get_list class mos annotation] \
        [ol_ans ::op_param_lists::get_list class mos summary] \
        [ol_ans ::op_param_lists::get_list flavor {mos *nfet_01v8_lvt*} annotation] \
        [ol_ans ::op_param_lists::class esd] \
        [ol_nsaid]] \
  [list 1 {{id ids 0} {gm gm 1}} {{vth vth 2}} {{vdsat vdsat 5}} diode 0]

# SEVEN MALFORMED SHAPES, EACH REPORTED EXACTLY ONCE AND SKIPPED, WITH THE ROW
# AFTER THEM STILL LOADING. The `all` row is D-4: list 3 is LIVE from the
# simulator and is never persisted, so a file that tries to persist it is
# telling the store something the store must refuse.
ol_reset
set P2_CONF [ol_conf [file join $scratch p2.conf] [list \
  {version 2} \
  {param class mos} \
  {param class mos annotation id id 0 extra} \
  {param class mos annotation vth vth two} \
  {wibble class mos annotation} \
  {param class mos all id id 0} \
  {param zzz mos annotation id id 0} \
  {param class mos frobnicate id id 0} \
  {param class mos annotation gm gm 1}]]
set P2_L [ol_ans ::op_param_lists::load_conf $P2_CONF]
check {P2 a short row, a long row, a non-integer kind, an unknown verb, a `param ... all ...` row (D-4), an unknown scope and an unknown list name are each REPORTED ONCE and SKIPPED — and the good row after all seven still loads} \
  [list $P2_L [ol_nsaid] \
        [ol_ans ::op_param_lists::get_list class mos annotation] \
        [ol_ans ::op_param_lists::get_list class mos summary] \
        [ol_ans ::op_param_lists::owns class mos all] \
        [ol_ans ::op_param_lists::effective mos all]] \
  [list 1 7 {{gm gm 1}} {} 0 {}]

ol_reset
set P2B_CONF [ol_conf [file join $scratch p2b.conf] [list \
  {version 99} \
  {param class mos annotation id ids 0}]]
set P2B_L [ol_ans ::op_param_lists::load_conf $P2B_CONF]
check {P2b an unknown `version` is reported and the file is STILL parsed row by row — a settings file from a newer xschem must degrade, not vanish} \
  [list $P2B_L [ol_nsaid] [ol_ans ::op_param_lists::get_list class mos annotation]] \
  [list 1 1 {{id ids 0}}]

# ============================================================================
# P2c / P2d — GRAMMAR v2 (item B2c, issue 1277)
# ============================================================================
# v2 gives a `flavor` row its CLASS as a field of its own, so a flavor answers
# only for the class it was written for and the two-element key never has to be
# interpolated whole into a line. v1 had no such field, so a v1 flavor row has
# ONE FIELD TOO FEW under v2.
#
# ⚠ IT IS REPORTED AND SKIPPED, NEVER MIGRATED BY INFERENCE. Guessing the class
# of `*nfet_01v8_lvt*` is exactly the invention ruling D-4 forbids one level up
# — and the guess would be silent, so a user whose flavor stopped applying
# would have nothing on screen to read. The `version` row is what tells them:
# it names BOTH versions and says what changed, in one sentence.
#
# ⚠ THE VERSION REPORT'S TWO PINNED FACTS. The prose is the implementer's; the
# facts are not. One report must name `version 1` AND `version 2` (a message
# that names only one leaves the reader unable to tell which end is old), and
# one must carry the literal words `class field` (a message that says merely
# "unsupported" does not tell them what to change).
# RED AT HEAD: HEAD IS v1, so it accepts every row of this file in silence and
# owns the entry under the BARE GLOB.
ol_reset
set P2C_CONF [ol_conf [file join $scratch p2c.conf] [list \
  {version 1} \
  {list flavor *nfet_01v8_lvt* annotation} \
  {param flavor *nfet_01v8_lvt* annotation vdsat vdsat 5} \
  {param class mos annotation id ids 0}]]
set P2C_L [ol_ans ::op_param_lists::load_conf $P2C_CONF]
check {P2c A GENUINE v1 FILE: the `version` row is reported once naming BOTH versions and the new class field, each v1 flavor row is reported and SKIPPED, the entry is owned under NEITHER the bare glob nor any guessed class, and the rows v2 still understands load normally} \
  [list $P2C_L [ol_nsaid] \
        [ol_saidmatch {*version 1*version 2*}] \
        [ol_saidmatch {*class field*}] \
        [ol_ans ::op_param_lists::owns flavor {*nfet_01v8_lvt*} annotation] \
        [ol_ans ::op_param_lists::owns flavor {mos *nfet_01v8_lvt*} annotation] \
        [ol_ans ::op_param_lists::get_list class mos annotation]] \
  [list 1 3 1 1 0 0 {{id ids 0}}]

# THE ARITY NOW DEPENDS ON THE SCOPE, SO THE SCOPE MUST BE CHECKED FIRST.
# ⚠ ROW P2 ABOVE IS THE ROW THAT NOTICES IF IT IS NOT: its seven-report golden
# includes `param zzz mos annotation id id 0`, which is SEVEN fields — exactly
# what a `class` row wants — and must still be reported as an unknown SCOPE. A
# reader that computed the arity from the verb alone (HEAD does) and then read
# the scope would report a field count for the v2 flavor rows below and would
# still pass P2; a reader that checks arity first for `flavor` would report the
# wrong thing here. Both halves are pinned in one row.
ol_reset
set P2D_CONF [ol_conf [file join $scratch p2d.conf] [list \
  {version 2} \
  {param zzz mos annotation id id 0} \
  {list flavor mos *g* annotation} \
  {param flavor mos *g* annotation l p 0} \
  {list flavor mos *g*} \
  {param class mos annotation l p 0 extra}]]
set P2D_L [ol_ans ::op_param_lists::load_conf $P2D_CONF]
check {P2d SCOPE IS VALIDATED BEFORE ARITY: an unknown scope is still reported as an unknown scope and not as a field count; the 5-field `list flavor` and 8-field `param flavor` rows load; and the 4-field flavor row and the 8-field class row are each reported once and skipped without creating their key} \
  [list $P2D_L [ol_nsaid] \
        [ol_saidmatch {*unknown scope*}] \
        [ol_ans ::op_param_lists::get_list flavor {mos *g*} annotation] \
        [ol_ans ::op_param_lists::owns flavor {mos *g*} annotation] \
        [ol_ans ::op_param_lists::owns class mos annotation]] \
  [list 1 3 1 {{l p 0}} 1 0]

ol_reset
set P3_CONF [ol_conf [file join $scratch p3.conf] [list \
  {version 2} \
  {param class mos annotation id ids 0} \
  {param class mos annotation gm gm 1} \
  {param class mos annotation id idd 3} \
  {class esd diode} \
  {class esd capacitor}]]
set P3_L [ol_ans ::op_param_lists::load_conf $P3_CONF]
check {P3 a repeated LABEL inside one list replaces IN PLACE and keeps the order, a repeated `class` row takes the LATER mapping, and both are reported} \
  [list $P3_L [ol_nsaid] \
        [ol_ans ::op_param_lists::get_list class mos annotation] \
        [ol_ans ::op_param_lists::class esd]] \
  [list 1 2 {{id idd 3} {gm gm 1}} capacitor]

# CRLF, LF AND A TRUNCATED LAST LINE ALL PRODUCE THE SAME STORE. Measured on
# this tree: CRLF is already handled by the DEFAULT `auto` translation and
# breaks only if a reader copies the tree's `-translation binary` idiom
# (ase.tcl:1625, xschem.tcl:7910). Pin the ENCODING, leave the TRANSLATION
# alone, and keep action_registry's defensive `string trimright $line "\r"`.
# The comparison is on the WRITTEN FILE, so it is a byte comparison of the
# whole store rather than of the two or three keys this row happened to think of.
ol_reset
ol_ans ::op_param_lists::load_conf [ol_conf [file join $scratch p4lf.conf] $P1_LINES "\n" 1]
ol_ans ::op_param_lists::write_conf [file join $scratch p4lf.out]
set P4_LF [ol_bytes [file join $scratch p4lf.out]]
ol_reset
ol_ans ::op_param_lists::load_conf [ol_conf [file join $scratch p4crlf.conf] $P1_LINES "\r\n" 1]
ol_ans ::op_param_lists::write_conf [file join $scratch p4crlf.out]
set P4_CRLF [ol_bytes [file join $scratch p4crlf.out]]
ol_reset
ol_ans ::op_param_lists::load_conf [ol_conf [file join $scratch p4trunc.conf] $P1_LINES "\n" 0]
ol_ans ::op_param_lists::write_conf [file join $scratch p4trunc.out]
set P4_TRUNC [ol_bytes [file join $scratch p4trunc.out]]
check {P4 a CRLF file, an LF file and a file whose last line has no newline at all produce a BYTE-IDENTICAL store, and all three really were written and are not empty} \
  [list [expr {$P4_LF ne {NOFILE} ? 1 : 0}] \
        [expr {$P4_CRLF ne {NOFILE} ? 1 : 0}] \
        [expr {$P4_TRUNC ne {NOFILE} ? 1 : 0}] \
        [expr {$P4_LF eq $P4_CRLF ? 1 : 0}] \
        [expr {$P4_LF eq $P4_TRUNC ? 1 : 0}] \
        [expr {[ol_count $P4_LF {vdsat}] >= 1 ? 1 : 0}]] \
  {1 1 1 1 1 1}

# ============================================================================
# P5 — THE LOCALE ROW, AND IT SPAWNS A CHILD ON PURPOSE
# ============================================================================
# MEASURED ON THIS BOX: `encoding system` is utf-8 here and iso8859-1 under
# LC_ALL=C. The SAME BYTES therefore read back as a DIFFERENT STRING depending
# on the reader's locale unless `-encoding utf-8` is pinned on BOTH the read
# and the write channel. A file whose headline feature is that it is SHAREABLE
# WITH TEAMMATES cannot depend on the teammate's LANG.
#
# ⚠ NOTHING IN THE TREE PINS THIS TODAY (the only fconfigure calls are
# `-translation binary`), so it will not arrive by copying a neighbour.
#
# ⚠ THIS ROW IS THE ONLY ONE THAT CAN SEE AN UNPINNED ENCODING, and it can see
# it only from a child process — in-process the parent is already utf-8 and
# every assertion passes vacuously. That is why it execs rather than testing in
# place. Row P5c is the positive control: if the child comes back utf-8 the
# arm never existed and P5 proves nothing.
set P5_LBL   "idé"
set P5_UTF8  [binary encode hex [encoding convertto utf-8 $P5_LBL]]
set P5_LAT1  [binary encode hex [encoding convertto iso8859-1 $P5_LBL]]
set P5_IN    [file join $scratch p5in.conf]
set P5_OUT   [file join $scratch p5out.conf]
set P5_KID   [file join $scratch p5child.tcl]
ol_put $P5_IN [encoding convertto utf-8 \
  "version 2\nparam class mos annotation $P5_LBL $P5_LBL 0\n"]
## ⚠ BUILT WITH `string map`, NOT `subst`. The child text is full of Tcl the
## PARENT must not evaluate; substituting it here would raise on the first
## variable the child owns and would be the very habit DD-3 forbids in the
## store itself.
set P5_KIDSRC {
set ::netlist_dir {@SCRATCH@}
puts "OPLENC=[encoding system]"
if {![llength [info commands ::op_param_lists::load_conf]]} { puts "OPLLIST=NOPROC" ; exit 0 }
catch {::op_param_lists::reset}
set rc1 [catch {::op_param_lists::load_conf {@IN@}} r1]
set rc2 [catch {::op_param_lists::get_list class mos annotation} lst]
set rc3 [catch {::op_param_lists::write_conf {@OUT@}} r3]
if {$rc2} { set lst {} }
puts "OPLLIST=[binary encode hex [encoding convertto utf-8 $lst]]"
puts "OPLRC=$rc1$rc2$rc3"
exit 0
}
ol_put $P5_KID [encoding convertto utf-8 \
  [string map [list @SCRATCH@ $scratch @IN@ $P5_IN @OUT@ $P5_OUT] $P5_KIDSRC]]
catch {file delete -force $P5_OUT}
set P5_RC [catch {exec env LC_ALL=C LANG=C $OL_BIN --nogui --pipe -q --nolog \
                       --script $P5_KID 2>@1} P5_TXT]
if {![regexp {OPLENC=(\S+)} $P5_TXT -> P5_ENC]}   { set P5_ENC NOENC }
if {![regexp {OPLLIST=(\S+)} $P5_TXT -> P5_GOT]}  { set P5_GOT NOLIST }
set P5_OUTHEX [ol_hex $P5_OUT]
check {P5c CONTROL the LC_ALL=C child really does run in a non-utf-8 locale — without this P5 could pass vacuously in a utf-8 child} \
  [list [expr {$P5_ENC ne {utf-8} && $P5_ENC ne {NOENC}}] $P5_ENC] {1 iso8859-1}
check {P5 a non-ASCII UTF-8 label round-trips byte for byte through a reader AND a writer running under LC_ALL=C: the child reads the same characters, and the file it writes carries the utf-8 bytes and not the latin-1 ones} \
  [list $P5_GOT \
        [expr {$P5_OUTHEX eq {NOFILE} ? "NOFILE" : [ol_count $P5_OUTHEX $P5_UTF8]}] \
        [expr {$P5_OUTHEX eq {NOFILE} ? "NOFILE" : [ol_count $P5_OUTHEX $P5_LAT1]}]] \
  [list [binary encode hex [encoding convertto utf-8 [list [list $P5_LBL $P5_LBL 0]]]] 2 0]

# ============================================================================
# SECTION E — ISSUE 1288: TWO DOORS INTO ONE STORE, ONE RULE (item B2c)
# ============================================================================
# `set_list` and the file parser are the only two ways an entry enters the
# store, and today they DISAGREE about the same input. Measured at HEAD:
#
#   set_list class mos annotation {{A ids 0} {A vth 2}}
#       -> rc 1, ZERO reports, BOTH rows stored
#   the same two rows through the file parser
#       -> rc 1, ONE report, ONE row stored: {A vth 2}
#
# The file parser is right and is the rule both doors must obey: a repeated
# LABEL replaces the earlier triple IN PLACE, keeps its position, and is
# reported once (that is `_parse_line`'s own behaviour, row P3). It does NOT
# refuse the line — issue 1288 §1 says "rejects", and the measurement says
# otherwise, so the row below golds what the code actually does.
#
# ⚠ THIS CHANGES `set_list`'s WRITTEN CONTRACT and the change is deliberate
# (ladder L3, recorded in the item's decisions): "Returns 1, or 0 WITH A REPORT
# and no change at all" stays true of a MALFORMED TRIPLE — half a list is a
# list the user never chose — but a duplicate LABEL is a REDUCTION, not a
# refusal, because issue 1288 §4 requires the same verdict and the same report
# text as the file reader and the file reader reduces.
#
# ⚠ WHY IT MATTERS BEYOND TIDINESS: `_save_set` dedups by label keeping the
# FIRST, so the store's second row is dropped with nothing said anywhere and
# the user's chosen `vth` silently becomes `ids`. That consumer is item B2b's
# and is NOT edited here — row E3 only READS it.
# ALL FOUR RED AT HEAD.

## The file door stamps `<path>:<lineno>: ` on the front and `: <line>` on the
## back; the API door has neither. Row E2 compares what is left.
proc ol_strip_at {msg pre suf} {
  if {[string first $pre $msg] == 0} { set msg [string range $msg [string length $pre] end] }
  set n [string length $suf]
  if {$n > 0 && [string range $msg end-[expr {$n - 1}] end] eq $suf} {
    set msg [string range $msg 0 end-$n]
  }
  return $msg
}
## Every triple in <list> whose label is <label>.
proc ol_labelcount {triples label} {
  if {[catch {llength $triples}]} { return BADLIST }
  set n 0
  foreach t $triples { if {[catch {lindex $t 0} l]} continue ; if {$l eq $label} { incr n } }
  return $n
}

ol_reset
set E1_R [ol_ans ::op_param_lists::set_list class mos annotation {{A ids 0} {A vth 2}}]
check {E1 set_list applies the SAME duplicate-label rule its own file parser applies: the later triple replaces the earlier one in place, the user is told once, and the call still succeeds} \
  [list $E1_R [ol_nsaid] [ol_ans ::op_param_lists::get_list class mos annotation]] \
  [list 1 1 {{A vth 2}}]

# THE TWO DOORS SAY THE SAME THING, computed in the SAME RUN so the row cannot
# drift into golding a sentence nobody emits any more.
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{A ids 0} {A vth 2}}
set E2_API [lindex [ol_ans ::op_param_lists::said] 0]
ol_reset
set E2_LINE {param class mos annotation A vth 2}
set E2_CONF [ol_conf [file join $scratch e2.conf] [list \
  {version 2} \
  {param class mos annotation A ids 0} \
  $E2_LINE]]
ol_ans ::op_param_lists::load_conf $E2_CONF
set E2_FILE [lindex [ol_ans ::op_param_lists::said] 0]
set E2_STRIPPED [ol_strip_at $E2_FILE "$E2_CONF:3: " ": $E2_LINE"]
check {E2 THE TWO DOORS SAY THE SAME THING: with the file reader's `<path>:<line>: ` prefix and its trailing copy of the line removed, the API door's report is BYTE-IDENTICAL to the file door's — one rule, one sentence, no drift} \
  [list [expr {$E2_API ne {} ? 1 : 0}] \
        [expr {$E2_STRIPPED ne {} ? 1 : 0}] \
        [expr {$E2_STRIPPED ne $E2_FILE ? 1 : 0}] \
        [expr {$E2_API eq $E2_STRIPPED ? 1 : 0}]] \
  {1 1 1 1}

# THE CONSUMER. `_save_set` keeps the FIRST row per label, so a store that
# accepted both rows hands it `{A ids 0}` and the user's `vth` never reaches a
# `.save` card. Seed-independent on purpose: `_save_set` also carries the PDK's
# own rows here (section S is live), so the row asks about label A alone.
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{A ids 0} {A vth 2}}
set E3_SS [ol_ans ::op_param_lists::_save_set mos]
check {E3 the save set carries the user's LATER choice for label A and never her earlier one, and names the label exactly once — the same `.save` card is never emitted twice} \
  [list [expr {[lsearch -exact $E3_SS {A vth 2}] >= 0 ? 1 : 0}] \
        [expr {[lsearch -exact $E3_SS {A ids 0}] >= 0 ? 1 : 0}] \
        [ol_labelcount $E3_SS A]] \
  {1 0 1}

# REPLACE IN PLACE MEANS THE POSITION IS KEPT — identical to what row P3 asserts
# of the parser door. An implementation that deleted the earlier row and
# appended the later one passes E1 and reds here.
ol_reset
set E4_R [ol_ans ::op_param_lists::set_list class mos annotation {{A ids 0} {B gm 1} {A vth 2}}]
check {E4 the replacement keeps the earlier row's POSITION, exactly as the file parser does: A stays first and B stays second} \
  [list $E4_R [ol_nsaid] [ol_ans ::op_param_lists::get_list class mos annotation]] \
  [list 1 1 {{A vth 2} {B gm 1}}]

# ============================================================================
# SECTION X — NOTHING IN THE SETTINGS FILE IS EVER EXECUTED (DD-3)
# ============================================================================
# MEASURED ON THIS TREE, not cited: feeding a plausible shared conf to the
# `uplevel #0 [list source $path]` idiom that ase::sim_load_conf:2096 uses, with
# the payload placed FIRST under a friendly `# share freely` header, gives
#     SOURCED: OPL_PWNED=1  marker_on_disk=1  err={invalid command name "mos"}
# The variable was set AND a file was created, and the Tcl error that follows
# is COSMETIC — the payload had already run.
#
# ⚠ SO EVERY ROW HERE ASSERTS A SIDE EFFECT — a sentinel variable or a FILE ON
# DISK — AND NEVER A RETURN CODE. A row that only checked for a raise would
# have scored that exact file SAFE. (test_raw_read_dispatch.tcl:217 records the
# same rule the hard way.)
#
# ⚠ THE PAYLOAD-FIRST ORDERING IS LOAD-BEARING. Payload-last aborts the source
# before it runs, which is the arrangement that makes a sourced file look safe.
# ALL RED BEFORE B2.
proc ol_pwn2 {} {
  set ::OPL_PWNED2 1
  catch {close [open $::OPL_PWNPATH2 w]}
  return SUBSTITUTED
}
set ::OPL_TRAP  SUBSTITUTED
set ::OPL_PWNPATH  [file join $scratch PWNED]
set ::OPL_PWNPATH2 [file join $scratch PWNED2]
catch {unset ::OPL_PWNED} ; catch {unset ::OPL_PWNED2}
catch {file delete -force $::OPL_PWNPATH} ; catch {file delete -force $::OPL_PWNPATH2}

ol_reset
set X1_CONF [ol_conf [file join $scratch x1.conf] [list \
  {# op_param_lists — share this file freely with your team} \
  {set ::OPL_PWNED 1} \
  "exec touch $::OPL_PWNPATH" \
  {version 2} \
  {param class mos annotation id ids 0}]]
set X1_L [ol_ans ::op_param_lists::load_conf $X1_CONF]
check {X1 a conf whose FIRST two lines would run if the file were sourced sets NO variable and creates NO file, both lines are reported and skipped, and the data row after them still loads} \
  [list [expr {[info exists ::OPL_PWNED] ? 1 : 0}] \
        [expr {[file exists $::OPL_PWNPATH] ? 1 : 0}] \
        $X1_L [ol_nsaid] \
        [ol_ans ::op_param_lists::get_list class mos annotation]] \
  [list 0 0 1 2 {{id ids 0}}]

ol_reset
set X2_LINES [list \
  {version 2} \
  "param class mos annotation \[ol_pwn2\] \[ol_pwn2\] 0" \
  "param class mos annotation \$::OPL_TRAP \$::OPL_TRAP 1" \
  "param class mos annotation \$\{OPL_TRAP\} \$\{OPL_TRAP\} 2" \
  "param class mos annotation \$env(HOME) \$env(HOME) 2"]
set X2_EXP [list \
  [list {[ol_pwn2]} {[ol_pwn2]} 0] \
  [list {$::OPL_TRAP} {$::OPL_TRAP} 1] \
  [list "\$\{OPL_TRAP\}" "\$\{OPL_TRAP\}" 2] \
  [list {$env(HOME)} {$env(HOME)} 2]]
set X2_CONF [ol_conf [file join $scratch x2.conf] $X2_LINES]
set X2_L [ol_ans ::op_param_lists::load_conf $X2_CONF]
check {X2 command, scalar, braced and array-index substitution shapes are stored as LITERAL TEXT: none of them fires, no sentinel is set and no file appears} \
  [list $X2_L [ol_ans ::op_param_lists::get_list class mos annotation] \
        [expr {[info exists ::OPL_PWNED2] ? 1 : 0}] \
        [expr {[file exists $::OPL_PWNPATH2] ? 1 : 0}] \
        [ol_nsaid]] \
  [list 1 $X2_EXP 0 0 0]

# THE COUNTERWEIGHT. The easy wrong fix is a parser that refuses anything
# unusual, and a suite made only of attack rows scores that as a fix. These are
# ORDINARY awkward labels — including the lone `{` that kills an `llength`-based
# reader from inside, and the backslash an `lindex`-based one silently eats —
# and every one of them must LOAD and ROUND-TRIP.
ol_reset
set X3_LINES [list \
  {version 2} \
  "param class mos annotation d\$ollar d\$ollar 0" \
  "param class mos annotation br\[1\] br\[1\] 1" \
  "param class mos annotation ob\{ ob\{ 2" \
  "param class mos annotation ba\\ck ba\\ck 0" \
  "param class mos annotation a/b a/b 1" \
  "param class mos annotation id#2 id#2 2"]
set X3_EXP [list \
  [list {d$ollar} {d$ollar} 0] \
  [list {br[1]} {br[1]} 1] \
  [list "ob\{" "ob\{" 2] \
  [list "ba\\ck" "ba\\ck" 0] \
  [list a/b a/b 1] \
  [list {id#2} {id#2} 2]]
set X3_CONF [ol_conf [file join $scratch x3.conf] $X3_LINES]
set X3_L  [ol_ans ::op_param_lists::load_conf $X3_CONF]
set X3_G1 [ol_ans ::op_param_lists::get_list class mos annotation]
set X3_W  [ol_ans ::op_param_lists::write_conf [file join $scratch x3.out]]
ol_reset
set X3_L2 [ol_ans ::op_param_lists::load_conf [file join $scratch x3.out]]
set X3_G2 [ol_ans ::op_param_lists::get_list class mos annotation]
check {X3 COUNTERWEIGHT ordinary awkward labels — a dollar, a bracket, a lone open brace, a backslash, a slash and a mid-token hash — all LOAD, report nothing, and survive a write and a reload unchanged} \
  [list $X3_L [ol_nsaid] $X3_G1 $X3_W $X3_L2 $X3_G2] \
  [list 1 0 $X3_EXP 1 1 $X3_EXP]

# THE STRUCTURAL HALF. ⚠ THE READER STRIPS WHOLE-LINE `#` COMMENTS ONLY: a
# trailing `;# ... subst ...` on a code line reds this row. Say it in prose
# above the proc, the way this file does, not on the code line.
set X4_CODE NOFILE
if {[file isfile $OL_TCL]} {
  set X4_CODE [ol_nocomment [ol_slurp $OL_TCL]]
  ## `namespace eval` is the one legitimate `eval` a Tcl file has; removing the
  ## literal first is what lets the rest of the count mean something.
  set X4_CODE [string map {{namespace eval} {namespace NS}} $X4_CODE]
}
check {X4 STRUCTURAL the shipped implementation contains no subst, no uplevel, no source, no exec and no bare eval anywhere outside its comments — DD-3's forty lines of parser instead of a one-line source} \
  [list [expr {$X4_CODE eq {NOFILE} ? "NOFILE" : [ol_count $X4_CODE subst]}] \
        [expr {$X4_CODE eq {NOFILE} ? "NOFILE" : [ol_count $X4_CODE uplevel]}] \
        [expr {$X4_CODE eq {NOFILE} ? "NOFILE" : [ol_count $X4_CODE {source }]}] \
        [expr {$X4_CODE eq {NOFILE} ? "NOFILE" : [ol_count $X4_CODE {exec }]}] \
        [expr {$X4_CODE eq {NOFILE} ? "NOFILE" : [ol_count $X4_CODE eval]}]] \
  {0 0 0 0 0}

# X5 — THE FILE MUST NOT CLAIM A RULE NOBODY IMPLEMENTS (item B2c, ruling DD-8).
# Both refuted attempts wrote "narrowest matching glob wins" into every settings
# file they emitted while implementing something else entirely. This row bans
# the two spellings of that claim and requires the true one.
# ⚠ THE BAN IS ON THE CLAIM, NOT ON THE WORD. The plan's own header text says
# "nothing is measured for narrowness", which is a DENIAL of a ranking and is
# exactly what a reader needs; a row that forbade every form of the word would
# make the plan's own sentence unwritable. So `narrowest`, `narrower` and `most
# specific` are refused — those are the claims — and the denial is allowed.
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{x5row x5row 0}}
set X5_F [file join $scratch x5.conf]
catch {file delete -force $X5_F}
ol_ans ::op_param_lists::write_conf $X5_F
set X5_TXT [ol_bytes $X5_F]
set X5_LOW [expr {$X5_TXT eq {NOFILE} ? {NOFILE} : [string tolower $X5_TXT]}]
check {X5 the settings file never claims that the narrowest or most specific glob wins — the claim both previous crews shipped while implementing something else — and it does state the rule the code actually follows} \
  [list [expr {$X5_TXT eq {NOFILE} ? "NOFILE" : "FILE"}] \
        [ol_count $X5_LOW narrowest] \
        [ol_count $X5_LOW narrower] \
        [ol_count $X5_LOW {most specific}] \
        [ol_has $X5_TXT {THE FIRST ONE IN THIS FILE WINS}]] \
  [list FILE 0 0 0 1]

# ============================================================================
# SECTION W — THE WRITER (issue 0937): AN INTERRUPTED WRITE NEVER TRUNCATES
# ============================================================================
# `open <path> w` TRUNCATES before a single byte is written, so a failure
# anywhere after that leaves the user with an EMPTY settings file. The house
# idiom is ase::sim_write_conf / ase::sim_write_body (src/ase.tcl:1999-2036):
# capture the permissions, write to `$path.new`, ONE catch around the whole
# body and the close, `file delete -force` the temp on EVERY failure arm,
# `file rename -force`, restore the permissions after the move, return 1/0 and
# never raise.
#
# ⚠ ROW W1 MAKES THE WRITE FAIL IN A WAY THAT WORKS FOR ROOT TOO — the
# temporary is already a DIRECTORY, and no user can open a directory for
# writing. It therefore PINS THE TEMPORARY NAME AS `$path.new`: if that name
# ever changes the write SUCCEEDS and the second term reds rather than the row
# going quietly vacuous. Copied from R11/R12,
# tests/headless/test_ase_simreg_0931.tcl:1307-1352.
# ALL RED BEFORE B2.
proc ol_perms {path} {
  if {![file exists $path]} { return NOFILE }
  if {[catch {file attributes $path -permissions} m]} { return NOPERM }
  set v 0
  if {![scan $m {%o} v]} { return "NOSCAN-$m" }
  return [format %04o [expr {$v & 0777}]]
}
set W1DIR [file join $scratch wconf]
file mkdir $W1DIR
set W1   [file join $W1DIR op_param_lists.conf]
set W1N  $W1.new
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{keepw1 keepw1 0}}
set W1_R1 [ol_ans ::op_param_lists::write_conf $W1]
set W1_BEFORE [ol_bytes $W1]
ol_ans ::op_param_lists::set_list class mos summary {{gonew1 gonew1 1}}
catch {file delete -force $W1N}
file mkdir $W1N
ol_ans ::op_param_lists::said_clear
set W1_R2 [ol_ans ::op_param_lists::write_conf $W1]
set W1_SAID [ol_saidtext]
catch {file delete -force $W1N}
set W1_AFTER [ol_bytes $W1]
check {W1 a save that cannot happen leaves the settings file you already had exactly as it was — it never empties it first and then fails — and you are told in plain English} \
  [list $W1_R1 [expr {[ol_count $W1_BEFORE keepw1] >= 1 ? 1 : 0}] \
        $W1_R2 [expr {$W1_AFTER eq $W1_BEFORE ? 1 : 0}] \
        [expr {$W1_AFTER eq {NOFILE} ? "NOFILE" : [ol_count $W1_AFTER gonew1]}] \
        [expr {$W1_SAID ne {} ? 1 : 0}]] \
  [list 1 1 0 1 0 1]

set W2DIR [file join $scratch projW2]
set W2    [file join $W2DIR .xschem op_param_lists.conf]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{permw2 permw2 0}}
set W2_R1 [ol_ans ::op_param_lists::write_conf $W2]
set W2_EX [expr {[file isfile $W2] ? 1 : 0}]
catch {file attributes $W2 -permissions 0600}
set W2_M0 [ol_perms $W2]
ol_ans ::op_param_lists::set_list class mos summary {{permw2b permw2b 1}}
set W2_R2 [ol_ans ::op_param_lists::write_conf $W2]
set W2_M1 [ol_perms $W2]
check {W2 a `.xschem` directory that does not exist yet is created rather than reported, and the 0600 you put on your own copy survives the rename} \
  [list $W2_R1 $W2_EX $W2_M0 $W2_R2 $W2_M1 \
        [expr {[ol_count [ol_bytes $W2] permw2b] >= 1 ? 1 : 0}]] \
  [list 1 1 0600 1 0600 1]

# THE FULL ROUND TRIP, INCLUDING THE ONE CASE THAT IS EASY TO LOSE: AN EMPTIED
# LIST. `owns` 1 with an empty list and `owns` 0 are DIFFERENT FACTS — "I chose
# to show nothing" against "I never customised this" — and a store that
# collapsed them would answer the PDK seed to a user who had deliberately
# cleared the list. That is the same absent-vs-empty collapse issue 1272 cost
# this batch one item, one class further out.
ol_reset
set W3 [file join $scratch w3.conf]
ol_ans ::op_param_lists::set_list class mos annotation {{id ids 0} {gm gm 1}}
ol_ans ::op_param_lists::set_list flavor {mos *nfet_01v8_lvt*} annotation {{vth vth 2}}
ol_ans ::op_param_lists::set_list class bipolar summary {}
set W3_W [ol_ans ::op_param_lists::write_conf $W3]
ol_reset
set W3_L [ol_ans ::op_param_lists::load_conf $W3]
check {W3 FULL ROUND TRIP seed -> set_list -> write -> reset -> load: a class entry, a flavor entry and an EMPTIED list all come back identical, and the emptied one stays EMPTY instead of falling back to the PDK seed} \
  [list $W3_W $W3_L \
        [ol_ans ::op_param_lists::get_list class mos annotation] \
        [ol_ans ::op_param_lists::get_list flavor {mos *nfet_01v8_lvt*} annotation] \
        [ol_ans ::op_param_lists::owns class bipolar summary] \
        [ol_ans ::op_param_lists::get_list class bipolar summary] \
        [ol_ans ::op_param_lists::effective bipolar summary] \
        [ol_nsaid]] \
  [list 1 1 {{id ids 0} {gm gm 1}} {{vth vth 2}} 1 {} {} 0]

# THE WRITER WRITES ONLY WHAT THE USER OWNS (D-7: nothing has to be checked in
# until something is changed), and it REFUSES a field it could not read back
# rather than writing a line that would be reported as malformed at the next
# load. ⚠ Only `list` and `param` rows are counted, because the class map is
# written whole or as overrides at the implementer's choice and either way it
# legitimately mentions every default class.
## Data rows naming <key>. `verbs` selects which of the two data verbs count:
## `param` alone for "the entry really was written", both for "this class is
## not mentioned at all". The class-map rows are deliberately NOT counted —
## whether the writer emits the whole effective map or only the overrides is
## the implementer's choice, and either way it legitimately names every
## default class.
proc ol_datarows {text key {verbs {param list}}} {
  if {$text eq {NOFILE}} { return NOFILE }
  set n 0
  foreach line [split $text "\n"] {
    set f [regexp -inline -all {\S+} $line]
    if {[llength $f] < 3} continue
    if {[lsearch -exact $verbs [lindex $f 0]] < 0} continue
    if {[lindex $f 2] eq $key} { incr n }
  }
  return $n
}
ol_reset
set W4 [file join $scratch w4.conf]
ol_ans ::op_param_lists::set_list class mos annotation {{id ids 0}}
ol_ans ::op_param_lists::said_clear
set W4_BAD [ol_ans ::op_param_lists::set_list class resistor annotation {{{id x} idx 0}}]
set W4_NS  [ol_nsaid]
set W4_OWN [ol_ans ::op_param_lists::owns class resistor annotation]
set W4_W   [ol_ans ::op_param_lists::write_conf $W4]
set W4_TXT [ol_bytes $W4]
check {W4 the writer writes ONLY the lists the user owns — a class left on the PDK seed produces no `list` and no `param` row at all — and a field carrying whitespace is REFUSED with a report instead of being written back unreadable} \
  [list $W4_BAD $W4_NS $W4_OWN $W4_W \
        [ol_datarows $W4_TXT mos param] [ol_datarows $W4_TXT bipolar] \
        [ol_datarows $W4_TXT resistor]] \
  [list 0 1 0 1 1 0 0]

# WRITING THE SAME STORE TWICE MUST GIVE THE SAME BYTES. Not in the plan's row
# list, and it is what makes P4's byte comparison mean anything: a header
# carrying a timestamp, a pid or a hostname would make every write differ from
# the last and would make the file undiffable in the project it is checked into
# — which is the point of "shareable with teammates, written once per project".
ol_reset
ol_ans ::op_param_lists::load_conf $P1_CONF
ol_ans ::op_param_lists::write_conf [file join $scratch w5a.conf]
ol_ans ::op_param_lists::write_conf [file join $scratch w5b.conf]
check {W5 writing the same store twice produces BYTE-IDENTICAL files: no timestamp, no pid, no hostname, so the file a team checks in diffs only when someone changed something} \
  [list [expr {[ol_bytes [file join $scratch w5a.conf]] eq [ol_bytes [file join $scratch w5b.conf]] ? 1 : 0}] \
        [expr {[ol_bytes [file join $scratch w5a.conf]] eq {NOFILE} ? "NOFILE" : "FILE"}]] \
  {1 FILE}

# ============================================================================
# W6 .. W9 — ITEM B2c: THE WRITER MUST WRITE WHERE IT SAYS IT DID (issue 1276)
# ============================================================================
# W1 above proves an interrupted write does not truncate. It says nothing about
# the write that SUCCEEDS INTO THE WRONG PLACE, which is worse: issue 0937's
# lesson is that a truncated file beats no write, and this beats both — the
# Save line names a path it did not write, the settings are gone, and there is
# no sentence anywhere. Measured at HEAD:
#   target is a DIRECTORY -> rc 1, ZERO reports, the bytes land at
#                            <dir>/<name>.new INSIDE the directory
#   target is a SYMLINK   -> rc 1, ZERO reports, the LINK is replaced by a
#                            regular file and the real file stays 0 bytes
# Both come from `file rename -force`, which succeeds in both cases. There is
# nothing to check afterwards, so the guard has to be a PRECONDITION, and it
# has to run BEFORE `file dirname`, `file mkdir`, the temp name and the
# permission capture — a symlink to a directory answers `file isdirectory` 1.
#
# ⚠ THE RELATIVE-TARGET CORRECTION IS THE POINT OF W7. Issue 1276's own
# recommended one-liner, `file normalize [file link $path]`, resolves a
# relative link target against the CURRENT WORKING DIRECTORY: for a link at
# <d>/sub/link.conf -> real.conf it answers <d>/real.conf, not
# <d>/sub/real.conf. W7 creates exactly that link from a DIFFERENT cwd, so a
# fix built on that one-liner writes the user's settings into the cwd and reds
# both the "real file has the bytes" term and the stray-file term beside it.
## Every WHOLE LINE of <text> whose first field is <verb>.
proc ol_verbrows {text verb} {
  if {$text eq {NOFILE}} { return NOFILE }
  set n 0
  foreach l [split $text "\n"] {
    set f [regexp -inline -all {\S+} $l]
    if {[llength $f] && [lindex $f 0] eq $verb} { incr n }
  }
  return $n
}

set W6DIR [file join $scratch w6target]
file mkdir $W6DIR
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w6row w6row 0}}
ol_ans ::op_param_lists::said_clear
set W6_R [ol_ans ::op_param_lists::write_conf $W6DIR]
## ⚠ THE SENTENCE IS PART OF THE ROW, NOT DECORATION. Under ruling DD-7 the
## writer also READS the target before writing it, and `open` on a directory
## fails too — so a build with NO directory guard at all still returns 0 and
## still leaves the directory empty, and a row that only counted reports would
## score that a pass while telling the user "it already exists but could not be
## read". Measured: with `_target_why` disabled the whole row passed. The term
## below is what makes W6 isolate the precondition it is named for.
check {W6 a settings path that is an existing DIRECTORY is refused BEFORE anything is opened: the writer returns 0, leaves nothing at all inside the directory, and says IN PLAIN ENGLISH that the path is a directory rather than reporting some read error from further down} \
  [list $W6_R [expr {[ol_nsaid] >= 1 ? 1 : 0}] \
        [ol_saidmatch {*is a directory, not a settings file*}] \
        [llength [glob -nocomplain -directory $W6DIR *]] \
        [expr {[file isdirectory $W6DIR] ? 1 : 0}]] \
  [list 0 1 1 0 1]

set W7DIR [file join $scratch w7 sub]
file mkdir $W7DIR
set W7_REAL [file join $W7DIR w7real.conf]
set W7_LINK [file join $W7DIR w7link.conf]
catch {file delete -force $W7_LINK}
ol_put $W7_REAL "# a settings file the user keeps here\nversion 2\n"
set W7_MK [catch {file link -symbolic $W7_LINK w7real.conf} W7_MKERR]
set W7_STRAY [file join [pwd] w7real.conf]
catch {file delete -force $W7_STRAY}
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7row w7row 0}}
ol_ans ::op_param_lists::said_clear
set W7_R [ol_ans ::op_param_lists::write_conf $W7_LINK]
check {W7 saving THROUGH a symlink whose target is RELATIVE writes the real file and leaves the link a link — it does not replace the user's link with a regular file, and it does not resolve the relative target against the current directory} \
  [list $W7_MK $W7_R \
        [expr {[catch {file type $W7_LINK} W7_T] ? "RAISED" : $W7_T}] \
        [ol_lines_eq [ol_bytes $W7_REAL] {param class mos annotation w7row w7row 0}] \
        [expr {[file exists $W7_STRAY] ? 1 : 0}]] \
  [list 0 1 link 1 0]

# A TWO-HOP CHAIN, A DANGLING LINK, AND A CHAIN TOO DEEP TO BE ANYTHING BUT A
# LOOP. A dangling link is the ordinary shape of `ln -s op_param_lists.conf
# ~/dotfiles/...` set up before the file exists; it must WRITE THE TARGET, not
# replace the link. ⚠ `file link` REFUSES to create a dangling link (measured:
# `could not create new link ...: target "nosuch.conf" doesn't exist`), so that
# one is made with `ln -s`.
set W7B [file join $scratch w7b]
file mkdir $W7B
set W7B_REAL [file join $W7B hopreal.conf]
ol_put $W7B_REAL "# two hops away\nversion 2\n"
catch {file delete -force [file join $W7B hop1.conf]}
catch {file delete -force [file join $W7B hop0.conf]}
set W7B_MK1 [catch {file link -symbolic [file join $W7B hop1.conf] hopreal.conf}]
set W7B_MK2 [catch {file link -symbolic [file join $W7B hop0.conf] hop1.conf}]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{hoprow hoprow 0}}
ol_ans ::op_param_lists::said_clear
set W7B_R1 [ol_ans ::op_param_lists::write_conf [file join $W7B hop0.conf]]

set W7B_DANGT [file join $W7B dangreal.conf]
catch {file delete -force $W7B_DANGT}
catch {file delete -force [file join $W7B dang.conf]}
set W7B_MK3 [catch {exec ln -s dangreal.conf [file join $W7B dang.conf]}]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{dangrow dangrow 0}}
ol_ans ::op_param_lists::said_clear
set W7B_R2 [ol_ans ::op_param_lists::write_conf [file join $W7B dang.conf]]

set W7B_DEEPT [file join $W7B deepreal.conf]
ol_put $W7B_DEEPT "# twenty hops away\nversion 2\n"
set W7B_MK4 0
for {set _i 19} {$_i >= 0} {incr _i -1} {
  catch {file delete -force [file join $W7B l$_i.conf]}
  set _tgt [expr {$_i == 19 ? {deepreal.conf} : "l[expr {$_i + 1}].conf"}]
  if {[catch {file link -symbolic [file join $W7B l$_i.conf] $_tgt}]} { set W7B_MK4 1 }
}
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{deeprow deeprow 0}}
ol_ans ::op_param_lists::said_clear
set W7B_R3 [ol_ans ::op_param_lists::write_conf [file join $W7B l0.conf]]
check {W7b a two-hop chain and a DANGLING link both resolve to the real file and keep the link a link, while a chain deeper than sixteen hops is refused with a sentence and writes nothing at all} \
  [list $W7B_MK1 $W7B_MK2 $W7B_MK3 $W7B_MK4 \
        $W7B_R1 [expr {[catch {file type [file join $W7B hop0.conf]} W7B_T1] ? "RAISED" : $W7B_T1}] \
        [ol_lines_eq [ol_bytes $W7B_REAL] {param class mos annotation hoprow hoprow 0}] \
        $W7B_R2 [expr {[catch {file type [file join $W7B dang.conf]} W7B_T2] ? "RAISED" : $W7B_T2}] \
        [ol_lines_eq [ol_bytes $W7B_DANGT] {param class mos annotation dangrow dangrow 0}] \
        $W7B_R3 [expr {[ol_nsaid] >= 1 ? 1 : 0}] \
        [ol_lines_eq [ol_bytes $W7B_DEEPT] {param class mos annotation deeprow deeprow 0}] \
        [llength [glob -nocomplain -directory $W7B *.new]]] \
  [list 0 0 0 0 1 link 1 1 link 1 0 1 0 0]

# W7c / W7d / W7e — THE TILDE AND THE BOUND (repair round, 2026-09-07).
# The same hole as issue 1286's, because that resolver and this one are copies
# of each other; fixed in both at once so they do not drift a third time.
#
# ⚠ `file join` AND `file normalize` EXPAND A LEADING TILDE; THE KERNEL DOES
# NOT. A symlink whose stored target is literally `~/notes.conf` is, to the
# operating system, a link into a folder NAMED `~` beside the link: readlink
# says `~/notes.conf`, and with no such folder there the link reads as
# DANGLING. Measured in tclsh: [file join /a/b {~/x}] answers `~/x`, and
# `file normalize` then answers `/home/<you>/x`. So `_resolve_target` turned
# such a link into a path in the user's HOME and `write_conf` OVERWROTE
# WHATEVER FILE WAS ALREADY THERE while returning 1 — this issue's own headline
# symptom, bytes somewhere else with rc still success, arriving through this
# issue's own fix.
#
# THE REMEDY IS MEASURED, NOT INVENTED: put a `./` in front of the target
# before joining. [file normalize [file join /a/b ./~/x]] answers `/a/b/~/x`,
# kernel-identical, and the other target shapes are unchanged: `sub/y` ->
# /a/b/sub/y, `/abs/z` -> /abs/z (absolute still wins), `../up.conf` ->
# /a/up.conf.
#
# W7c overrides HOME for the duration of the call, so the row neither depends
# on nor writes into the developer's real home directory.
set W7C [file join $scratch w7c]
file delete -force $W7C
file mkdir $W7C
## ⚠ `file join` CANNOT BUILD THIS PATH — it treats a bare ~ as absolute and
## throws the prefix away — so the folder literally named ~ is spelled with a
## slash.
file mkdir $W7C/~
set W7C_HOME [file join $scratch w7c_home]
file delete -force $W7C_HOME
file mkdir $W7C_HOME
set W7C_BYST [file join $W7C_HOME w7cnotes.conf]
ol_put $W7C_BYST "# KEEP ME: an unrelated file that happens to share the name\n"
set W7C_LINK [file join $W7C w7clink.conf]
set W7C_MK [catch {exec ln -s {~/w7cnotes.conf} $W7C_LINK}]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7crow w7crow 0}}
ol_ans ::op_param_lists::said_clear
set W7C_HOME0 $::env(HOME)
set ::env(HOME) $W7C_HOME
set W7C_R [ol_ans ::op_param_lists::write_conf $W7C_LINK]
set ::env(HOME) $W7C_HOME0
set W7C_BYSTB [ol_bytes $W7C_BYST]
check {W7c a link whose stored target starts with a tilde is followed the way the system follows it — as an ordinary folder named ~ beside the link — so the settings land there and an unrelated file of the same name in your home directory is left byte-for-byte as it was} \
  [list $W7C_MK $W7C_R \
        [expr {[catch {file type $W7C_LINK} W7C_T] ? "RAISED" : $W7C_T}] \
        [ol_lines_eq [ol_bytes $W7C/~/w7cnotes.conf] {param class mos annotation w7crow w7crow 0}] \
        $W7C_BYSTB] \
  [list 0 1 link 1 "# KEEP ME: an unrelated file that happens to share the name\n"]

# W7d — AND IT MUST NOT RAISE. `file normalize` RAISES on a `~nosuchuser` no
# password entry matches (measured: `user "nosuchuser_xschem" doesn't exist`),
# and this writer's own contract is "Returns 1, or 0 with a report; never
# raises." Measured before this repair: write_conf raised.
#
# ⚠ THIS WRITER THEN SUCCEEDS, AND THAT IS THE RIGHT ANSWER HERE — unlike
# ase::sim_write_conf, it creates a missing parent directory (the `file mkdir`
# above), so the kernel-identical target `<link's dir>/~nosuchuser_xschem/…`
# is made and written. The row's subject is WHERE the bytes are, not whether
# the save failed: a directory literally named `~nosuchuser_xschem` beside the
# link, and nothing under any real home.
set W7D [file join $scratch w7d]
file delete -force $W7D
file mkdir $W7D
set W7D_LINK [file join $W7D w7dlink.conf]
set W7D_MK [catch {exec ln -s {~nosuchuser_xschem/list.conf} $W7D_LINK}]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7drow w7drow 0}}
ol_ans ::op_param_lists::said_clear
set W7D_R [ol_ans ::op_param_lists::write_conf $W7D_LINK]
check {W7d a link pointing into the home directory of a user who does not exist does NOT raise — this writer's contract is that it never does — and the settings land in a directory literally named ~nosuchuser_xschem beside the link, never under any real home} \
  [list $W7D_MK $W7D_R [ol_nsaid] \
        [expr {[catch {file type $W7D_LINK} W7D_T] ? "RAISED" : $W7D_T}] \
        [ol_lines_eq [ol_bytes $W7D/~nosuchuser_xschem/list.conf] {param class mos annotation w7drow w7drow 0}] \
        [llength [glob -nocomplain -directory $W7D *.new]]] \
  [list 0 1 0 link 1 0]

# W7e — THE BOUND AND THE SENTENCE MUST NAME THE SAME NUMBER. The refusal says
# "more than 16 links deep". The resolver spends one pass per link and needs one
# further pass to see that the last thing is not a link, so a loop of exactly 16
# passes refused a chain of exactly 16. Measured before this repair: 15 saved,
# 16 was refused as "more than 16".
proc ol_mkchain {dir n leaf} {
  file delete -force $dir
  file mkdir $dir
  ol_put [file join $dir $leaf] "# the real settings file\n"
  for {set i [expr {$n - 1}]} {$i >= 0} {incr i -1} {
    set t [expr {$i == $n - 1 ? $leaf : "c[expr {$i + 1}].conf"}]
    catch {file link -symbolic [file join $dir c$i.conf] $t}
  }
  return [file join $dir c0.conf]
}
set W7E16 [ol_mkchain [file join $scratch w7e16] 16 w7ereal16.conf]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7e16 w7e16 0}}
ol_ans ::op_param_lists::said_clear
set W7E16_R [ol_ans ::op_param_lists::write_conf $W7E16]
set W7E17 [ol_mkchain [file join $scratch w7e17] 17 w7ereal17.conf]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7e17 w7e17 0}}
ol_ans ::op_param_lists::said_clear
set W7E17_R [ol_ans ::op_param_lists::write_conf $W7E17]
check {W7e a chain of exactly sixteen links still saves and only the seventeenth is refused — the number the refusal sentence names and the number the resolver allows are the same number} \
  [list $W7E16_R \
        [ol_lines_eq [ol_bytes [file join $scratch w7e16 w7ereal16.conf]] {param class mos annotation w7e16 w7e16 0}] \
        [expr {[catch {file type $W7E16} W7E_T] ? "RAISED" : $W7E_T}] \
        $W7E17_R [ol_saidmatch {*more than 16*}] \
        [ol_lines_eq [ol_bytes [file join $scratch w7e17 w7ereal17.conf]] {param class mos annotation w7e17 w7e17 0}]] \
  [list 1 1 link 0 1 0]

# W7f .. W7i — THE TEMPORARY FILE IS PART OF THE TARGET (issue 1378), AND THE
# TILDE SHAPE THAT NEITHER DANGLES NOR RAISES (close-out round, 2026-09-07).
# The same hole as issue 1286's, in both writers, fixed in both at once — this
# is the fourth member of the family (directory target, symlink target, tilde
# target, chain bound) and the last one 1276/1286 had open.
#
# ⚠ THE RESOLVER ABOVE GUARDS `$path`. NOTHING GUARDED `[_tmpname $path]`. The
# temp name is deterministic, `open <tmp> w` FOLLOWS a symbolic link and
# `file rename` does NOT, so a stale `<conf>.new` left behind as a link meant:
# the settings were written THROUGH the link into an unrelated file, and then
# the LINK ITSELF was moved onto the user's settings file. Measured on this
# writer before the repair, verbatim from W7f's RED line: rc 1, nothing said,
# the settings file is now a `link`, and the bystander lost its own content and
# gained the settings. rc 1, zero reports, bytes somewhere the user never named
# — this issue's own headline symptom, one step further down.
#
# THE REMEDY, AND WHAT IT DOES ABOUT THE RACE. A leftover temp of a kind this
# writer could have left (a regular file, or a link) is REMOVED first, and the
# temp is then created with CREAT|EXCL, which POSIX requires to FAIL on an
# existing path including a symbolic link, dangling or not. Measured in tclsh
# 8.6.17 on this tree: `open <link> {WRONLY CREAT EXCL} 0666` raises `file
# already exists` over a link to a real file, over a DANGLING link and over a
# directory, and the link's target is left untouched; `open <path> w` over a
# dangling link CREATES the target. So the unlink/create window is still there
# and is NOT closed by ordering — what closes it is that anything planted in it
# makes the create FAIL and the user is told, instead of the write being
# followed somewhere else.
#
# ⚠ AND THE REMOVAL MUST NEVER BE `file delete -force`. Row W1 above makes
# `<path>.new` a DIRECTORY on purpose, and a user's directory at that name is
# not this writer's to delete: `file delete -force` removes a directory tree,
# and `file delete` with no -force removes an EMPTY one (measured, both). W7h
# below is the fence: a NON-EMPTY directory at the temp name, with a file
# inside it that must still be there afterwards.

# W7f — RED ON THE TREE AS FOUND. This is the row issue 1378 was filed for.
set W7F [file join $scratch w7f]
file delete -force $W7F
file mkdir $W7F
set W7F_CONF [file join $W7F op_param_lists.conf]
set W7F_BYST [file join $W7F unrelated_notes.txt]
ol_put $W7F_CONF "# the settings file the user has\nversion 2\n"
ol_put $W7F_BYST "# KEEP ME: an unrelated file the user also keeps in this directory\n"
set W7F_BEFORE [ol_bytes $W7F_BYST]
## The temp name is deterministic, so nothing has to be guessed to arrange this.
set W7F_MK [catch {exec ln -s unrelated_notes.txt $W7F_CONF.new}]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7frow w7frow 0}}
ol_ans ::op_param_lists::said_clear
set W7F_R [ol_ans ::op_param_lists::write_conf $W7F_CONF]
set W7F_AFTER [ol_bytes $W7F_BYST]
check {W7f a stale temporary file left behind as a symlink is not written through — your settings file stays a real file of its own instead of quietly becoming a link, and the unrelated file that link pointed at keeps its own bytes} \
  [list $W7F_MK $W7F_R \
        [expr {[catch {file type $W7F_CONF} W7F_T] ? "RAISED" : $W7F_T}] \
        [ol_lines_eq [ol_bytes $W7F_CONF] {param class mos annotation w7frow w7frow 0}] \
        [expr {$W7F_AFTER eq $W7F_BEFORE ? 1 : 0}] \
        [ol_count $W7F_AFTER w7frow] \
        [llength [glob -nocomplain -directory $W7F *.new]]] \
  [list 0 1 file 1 1 0 0]

# W7g IS THE COUNTERWEIGHT AND IT WAS GREEN ON THE TREE AS FOUND. A guard that
# refuses a stale temp is worthless if it also refuses the ordinary leftover
# this writer itself drops on a mid-save failure — the user would then have a
# save that can never succeed again. Its sabotage is dropping the removal and
# keeping the exclusive create.
set W7G [file join $scratch w7g]
file delete -force $W7G
file mkdir $W7G
set W7G_CONF [file join $W7G op_param_lists.conf]
ol_put $W7G_CONF "# the settings file the user has\nversion 2\n"
ol_put $W7G_CONF.new "ZZ_STALE_TEMP left behind by a save that was interrupted\n"
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7grow w7grow 0}}
ol_ans ::op_param_lists::said_clear
set W7G_R [ol_ans ::op_param_lists::write_conf $W7G_CONF]
set W7G_TXT [ol_bytes $W7G_CONF]
check {W7g an ordinary leftover temporary file from an earlier interrupted save is simply replaced — the save still succeeds, says nothing, leaves no temporary behind and none of the stale text is in your settings file} \
  [list $W7G_R [expr {[catch {file type $W7G_CONF} W7G_T] ? "RAISED" : $W7G_T}] \
        [ol_lines_eq $W7G_TXT {param class mos annotation w7grow w7grow 0}] \
        [ol_count $W7G_TXT ZZ_STALE_TEMP] \
        [llength [glob -nocomplain -directory $W7G *.new]] [ol_nsaid]] \
  [list 1 file 1 0 0 0]

# W7h IS A FENCE AND IT WAS GREEN ON THE TREE AS FOUND. It forbids the obvious
# wrong shape of W7f's fix — an unconditional `file delete -force` on the temp
# name — from becoming a new hole of the very family this issue is about. W1
# above uses an EMPTY directory, which a plain `file delete` also removes; this
# one has a file inside it that has to still be there.
set W7H [file join $scratch w7h]
file delete -force $W7H
file mkdir $W7H
set W7H_CONF [file join $W7H op_param_lists.conf]
ol_put $W7H_CONF "# keepw7h the settings file the user has\nversion 2\nparam class mos annotation keepw7h keepw7h 0\n"
set W7H_BEFORE [ol_bytes $W7H_CONF]
file mkdir $W7H_CONF.new
ol_put [file join $W7H_CONF.new inside_the_folder] "DO NOT DELETE ME\n"
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7hrow w7hrow 0}}
ol_ans ::op_param_lists::said_clear
set W7H_R [ol_ans ::op_param_lists::write_conf $W7H_CONF]
check {W7h a directory sitting at the temporary name is never deleted to make room — the save is refused with a sentence, the directory and the file inside it are still there, and the settings file you already had is untouched} \
  [list $W7H_R [expr {[ol_nsaid] >= 1 ? 1 : 0}] \
        [expr {[catch {file type $W7H_CONF.new} W7H_T] ? "RAISED" : $W7H_T}] \
        [ol_count [ol_bytes [file join $W7H_CONF.new inside_the_folder]] {DO NOT DELETE ME}] \
        [expr {[ol_bytes $W7H_CONF] eq $W7H_BEFORE ? 1 : 0}] \
        [ol_lines_eq [ol_bytes $W7H_CONF] {param class mos annotation w7hrow w7hrow 0}]] \
  [list 0 1 directory 1 1 0]

# W7i — THE TILDE SHAPE NO ROW COVERED, AND IT IS THE WORST OF THE THREE.
# GREEN ON THE TREE AS FOUND: the `./` guard landed last round and this row
# covers a shape that guard was never measured against. W7c uses `~/x`, which
# DANGLES, and W7d uses `~nosuchuser/x`, which RAISES. Neither is the shape
# that goes quietly wrong: `~<a user who really exists>/x` neither dangles nor
# raises — `file normalize` hands back that user's REAL home directory and the
# writer would write there. Measured in tclsh: [file normalize [file join /a/b
# {~root/x}]] -> /root/x, against /a/b/~root/x with the guard.
#
# `root` is used because it is the one account every one of these machines has
# and the one no test may write into: if the guard is ever dropped the row reds
# on the RETURN VALUE, because the save into /root is refused by the operating
# system, rather than by actually putting a file there.
set W7I [file join $scratch w7i]
file delete -force $W7I
file mkdir $W7I
set W7I_LINK [file join $W7I w7ilink.conf]
set W7I_MK [catch {exec ln -s {~root/list.conf} $W7I_LINK}]
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w7irow w7irow 0}}
ol_ans ::op_param_lists::said_clear
set W7I_R [ol_ans ::op_param_lists::write_conf $W7I_LINK]
check {W7i a link whose stored target names the home directory of a user who really does exist is still followed the way the system follows it — into an ordinary directory named after that user beside the link — and not into that user's real home directory} \
  [list $W7I_MK $W7I_R [ol_nsaid] \
        [expr {[catch {file type $W7I_LINK} W7I_T] ? "RAISED" : $W7I_T}] \
        [ol_lines_eq [ol_bytes $W7I/~root/list.conf] {param class mos annotation w7irow w7irow 0}] \
        [expr {[file exists /root/list.conf] ? 1 : 0}] \
        [llength [glob -nocomplain -directory $W7I *.new]]] \
  [list 0 1 0 link 1 0 0]

# A TARGET THAT EXISTS BUT CANNOT BE READ. Under DD-7 the writer READS the file
# it is about to write, so an unreadable-but-present target is a new failure
# mode: proceeding would write this session's few changed keys over a file
# whose other rows were never read — DD-7's own failure arriving through its
# own fix. Report and return 0; change nothing.
# ⚠ THE FIRST TERM IS THE CONTROL. Run as root the chmod does not bite, and the
# row REDS rather than passing vacuously — deliberately: a green here under
# root would be a green that proves nothing.
set W8 [file join $scratch w8.conf]
catch {file attributes $W8 -permissions 0644}
ol_put $W8 "# hand-written, and unreadable by the time we save\nversion 2\nparam class mos annotation keepw8 keepw8 0\n"
set W8_BEFORE [ol_bytes $W8]
catch {file attributes $W8 -permissions 0000}
set W8_UNREADABLE [expr {[catch {open $W8 r} W8_FD] ? 1 : 0}]
catch {close $W8_FD}
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{w8new w8new 0}}
ol_ans ::op_param_lists::said_clear
set W8_R [ol_ans ::op_param_lists::write_conf $W8]
set W8_NS [ol_nsaid]
catch {file attributes $W8 -permissions 0644}
set W8_AFTER [ol_bytes $W8]
check {W8 a settings file that EXISTS but cannot be READ stops the save with a sentence — the writer never merges into a file whose other rows it could not see, and the bytes on disk are untouched} \
  [list $W8_UNREADABLE $W8_R [expr {$W8_NS >= 1 ? 1 : 0}] \
        [expr {$W8_AFTER eq $W8_BEFORE ? 1 : 0}] \
        [ol_lines_eq $W8_AFTER {param class mos annotation keepw8 keepw8 0}]] \
  [list 1 0 1 1 1]

# ⚠ GREEN AT HEAD, AND IT IS A FENCE, NOT EVIDENCE. Under DD-7 the writer reads
# the file it is about to write, so the SECOND save of a session merges into
# the file the FIRST one wrote — and a writer that emits its header block and
# its `version` row unconditionally would then duplicate both, every time.
# W5 above cannot see that: it writes to two DIFFERENT fresh paths.
ol_reset
ol_ans ::op_param_lists::load_conf $P1_CONF
set W9 [file join $scratch w9.conf]
catch {file delete -force $W9}
ol_ans ::op_param_lists::write_conf $W9
set W9_A [ol_bytes $W9]
ol_ans ::op_param_lists::write_conf $W9
set W9_B [ol_bytes $W9]
set W9_HDR [lindex [split $W9_B "\n"] 0]
check {W9 writing the same store to the SAME path twice is byte-identical and leaves exactly ONE `version` row and ONE copy of the header's first line — a read-modify-write must not decorate the file it merges into} \
  [list [expr {$W9_A eq $W9_B ? 1 : 0}] \
        [expr {$W9_A eq {NOFILE} ? "NOFILE" : "FILE"}] \
        [ol_verbrows $W9_B version] \
        [ol_lines_eq $W9_B $W9_HDR] \
        [expr {[string index $W9_HDR 0] eq "#" ? 1 : 0}]] \
  [list 1 FILE 1 1 1]

# ============================================================================
# SECTION T — THE TWO TIERS (D-7), AND WHAT `<project>` MEANS
# ============================================================================
# ⚠ THE PROJECT TIER IS `<pwd>/.xschem/op_param_lists.conf`, NOT
# `[xschem get current_dirname]`. Measured: after loading a schematic from
# elsewhere current_dirname MOVES while pwd does not, so a Save taken while
# descended into a PDK library cell would write the project file into the PDK
# tree and the next read, back at the top, would not find it. pwd is stable for
# the whole session, so the reader and the writer can never silently disagree —
# and it matches the tree's ONLY project-vs-user precedent, xinit.c:3500-3515's
# `./xschemrc` in pwd. This is an L2 ladder decision and is on the owed ledger
# as a `rule` debt for the user to overrule.
#
# ⚠ THE WIN IS PER (scope,key,listname), NOT PER CLASS. DD-3's own sentence
# says "per class"; per-list is FINER, never coarser, so a project file that
# customises `mos annotation` no longer silently discards the user-global's
# `mos summary`. Row T2 is the row that flips if the driver disagrees.
# ALL RED BEFORE B2.
set T_HOME [file join $scratch tierhome]
set T_PROJ [file join $scratch tierproj]
file mkdir $T_HOME
file mkdir [file join $T_PROJ .xschem]
ol_conf [file join $T_HOME op_param_lists.conf] {
  {version 2}
  {param class mos annotation userid userid 0}
  {param class mos summary usersum usersum 1}
}
ol_conf [file join $T_PROJ .xschem op_param_lists.conf] {
  {version 2}
  {param class mos annotation projid projid 0}
}
set T_OLDPWD [pwd]
set T_OLDUCD $::USER_CONF_DIR

ol_reset
set ::USER_CONF_DIR $T_HOME
cd $T_PROJ
set T1_SEED [ol_ans ::op_param_lists::seed mos]
ol_ans ::op_param_lists::set_list class mos annotation {{t1a t1a 0}}
set T1_GOT [list [ol_ans ::op_param_lists::effective mos annotation] \
                 [ol_ans ::op_param_lists::effective bipolar annotation] \
                 [ol_ans ::op_param_lists::owns class mos annotation] \
                 [ol_ans ::op_param_lists::owns class bipolar annotation]]
check {T1 THE ACCEPTANCE ROW, BOTH HALVES IN ONE CHECK: a user entry for `mos annotation` overrides its class AND `bipolar annotation` is still the PDK seed} \
  [list $T1_SEED $T1_GOT] \
  [list $OL_MOS6 [list {{t1a t1a 0}} $OL_NPN6 1 0]]

ol_reset
set T2_PATHS [ol_ans ::op_param_lists::load]
set T2_CP [list [ol_ans ::op_param_lists::conf_path user] \
                [ol_ans ::op_param_lists::conf_path project]]
check {T2 the project file beats the user-global one PER LIST: the project's `mos annotation` wins, and the user-global's `mos summary` SURVIVES that file rather than being dropped along with its class} \
  [list $T2_PATHS $T2_CP \
        [ol_ans ::op_param_lists::get_list class mos annotation] \
        [ol_ans ::op_param_lists::get_list class mos summary] \
        [ol_ans ::op_param_lists::effective mos annotation] \
        [ol_ans ::op_param_lists::effective mos summary] \
        [ol_nsaid]] \
  [list [list [file join $T_HOME op_param_lists.conf] \
              [file join $T_PROJ .xschem op_param_lists.conf]] \
        [list [file join $T_HOME op_param_lists.conf] \
              [file join $T_PROJ .xschem op_param_lists.conf]] \
        {{projid projid 0}} {{usersum usersum 1}} \
        {{projid projid 0}} {{usersum usersum 1}} 0]

# A MISSING FILE AT EITHER TIER IS THE ORDINARY FIRST-RUN CASE, not a failure
# (ase.tcl:2101 states it explicitly), and two tiers that resolve to the SAME
# path are read ONCE.
set T3_EMPTY [file join $scratch tierempty]
file mkdir $T3_EMPTY
ol_reset
set ::USER_CONF_DIR $T3_EMPTY
cd $T3_EMPTY
set T3_P1 [ol_ans ::op_param_lists::load]
set T3_N1 [ol_nsaid]
set T3_E1 [ol_ans ::op_param_lists::effective mos annotation]

set T3_SAME [file join $scratch tiersame]
file mkdir [file join $T3_SAME .xschem]
ol_conf [file join $T3_SAME .xschem op_param_lists.conf] {
  {version 2}
  {param class mos annotation sameid sameid 0}
}
ol_reset
set ::USER_CONF_DIR [file join $T3_SAME .xschem]
cd $T3_SAME
set T3_P2 [ol_ans ::op_param_lists::load]
set T3_G2 [ol_ans ::op_param_lists::get_list class mos annotation]
cd $T_OLDPWD
set ::USER_CONF_DIR $T_OLDUCD
check {T3 a missing file at either tier is the ordinary first-run case — nothing is reported and the seed still answers — and two tiers resolving to the SAME path are read once, not twice} \
  [list $T3_P1 $T3_N1 $T3_E1 \
        [expr {[catch {llength $T3_P2} n] ? "RAISED" : $n}] $T3_G2] \
  [list {} 0 $OL_MOS6 1 {{sameid sameid 0}}]

# ---------------------------------------------------------------------------
# CT1 .. CT3 — ISSUE 1325: THE TWO TIERS CAN BE ONE FILE, AND NOTHING CAN SAY SO
# ---------------------------------------------------------------------------
# `conf_path project` is [file join [pwd] .xschem op_param_lists.conf] and
# `conf_path user` is $USER_CONF_DIR/op_param_lists.conf. AT THE ORDINARY
# LAUNCH CWD — $HOME, which is how xschem is normally started — those two are
# THE SAME FILE. Measured at HEAD 9945ad43, no patch present:
#     HOME_USER    = /home/analog/.xschem/op_param_lists.conf
#     HOME_PROJECT = /home/analog/.xschem/op_param_lists.conf
#     SAME         = 1
# `load` (op_param_lists.tcl:947-973) ALREADY KNOWS IT and dedupes with `file
# normalize` + a `seen` list, and row T3 above is that dedupe's fence. The
# WRITER does not know it: `write_conf` (:1214) defaults to `conf_path
# project`, so a Save that reports a project write rewrites the USER-GLOBAL
# settings of every design on the machine. Ruling DD-7's "a write touches one
# tier's own file" goes vacuous in exactly the case the user will meet first.
#
# ⚠ THE MEASURE AGENT HIT THIS FOR REAL, ON THE USER'S OWN MACHINE. A probe
# that called the reverted Save with cwd $HOME wrote synthetic rows into
# /home/analog/.xschem/op_param_lists.conf. It was restored, and it is why
# EVERY row below redirects BOTH `::USER_CONF_DIR` AND the cwd into the scratch
# tree — row T3's own fixture, copied rather than reinvented — and restores
# both afterwards. Row H1 asserts the cwd came back.
#
# WHAT IS BEING ADDED, AND WHAT IS DELIBERATELY NOT:
#   ::op_param_lists::conf_tiers <path>  -> the tiers whose `conf_path`
#       normalizes to this path, in {user project} order; {} for neither.
#       READ-ONLY: writes no file, owns no list, adds no report.
# It does NOT change which tier Save writes. Issue 1273 — "which directory IS
# the project" — is a live rule debt on the owed ledger and is THE USER'S to
# settle; this item's job is to make the code honest about which tier it wrote,
# whatever that tier turns out to be. Making `conf_path project` answer empty
# on a collision is rejected by issue 1325 itself: `load` and `write_conf` both
# depend on that accessor.
#
# ⚠ ISSUE 1325's CLAIM ABOUT ROW BE5 IS WRONG AND IS NOT COPIED HERE. BE5 (in
# the preserved patch) builds `$BE_ROOT/p5/.xschem` and `$BE_ROOT/home5`, which
# are genuinely distinct, so it already fences what its title says. The real
# gap is that NO row anywhere exercises the COLLIDING configuration on the
# WRITE path — which is what CT1..CT3 and the patch's own BE9 are for.
#
# RED AT HEAD: CT1, CT2, CT3 — all three for one reason, `conf_tiers` is not a
# command and ol_ans answers NOPROC.

set CT_VIRGIN [file join $scratch tiervirgin]
file mkdir $CT_VIRGIN
set CT_UNREL [file join $scratch tierunrelated op_param_lists.conf]

## THE COLLIDING CONFIGURATION — row T3's fixture, reused rather than reinvented.
ol_reset
set ::USER_CONF_DIR [file join $T3_SAME .xschem]
cd $T3_SAME
set CT1_SP [ol_ans ::op_param_lists::conf_path project]
set CT1_SU [ol_ans ::op_param_lists::conf_path user]
set CT1_COLLIDES [expr {[file normalize $CT1_SP] eq [file normalize $CT1_SU] ? 1 : 0}]
set CT1_ST [ol_ans ::op_param_lists::conf_tiers $CT1_SP]
set CT2_SLOAD [ol_ans ::op_param_lists::load]
set CT2_ST [ol_ans ::op_param_lists::conf_tiers [lindex $CT2_SLOAD 0]]

## THE GENUINELY DISTINCT CONFIGURATION — the T1/T2 fixture, two real files.
ol_reset
set ::USER_CONF_DIR $T_HOME
cd $T_PROJ
set CT1_DP [ol_ans ::op_param_lists::conf_path project]
set CT1_DU [ol_ans ::op_param_lists::conf_path user]
set CT1_DISTINCT [expr {[file normalize $CT1_DP] ne [file normalize $CT1_DU] ? 1 : 0}]
set CT1_DTP [ol_ans ::op_param_lists::conf_tiers $CT1_DP]
set CT1_DTU [ol_ans ::op_param_lists::conf_tiers $CT1_DU]
set CT1_NONE [ol_ans ::op_param_lists::conf_tiers $CT_UNREL]
set CT2_DLOAD [ol_ans ::op_param_lists::load]
set CT2_DT0 [ol_ans ::op_param_lists::conf_tiers [lindex $CT2_DLOAD 0]]
set CT2_DT1 [ol_ans ::op_param_lists::conf_tiers [lindex $CT2_DLOAD 1]]

check {CT1 THE TWO TIERS CAN BE ONE FILE, and conf_tiers is the accessor that says so: in the colliding configuration the one path answers BOTH tiers in {user project} order, in a genuinely distinct project directory each path answers exactly its own tier, and a path that is neither answers nothing} \
  [list $CT1_COLLIDES $CT1_ST $CT1_DISTINCT $CT1_DTP $CT1_DTU $CT1_NONE] \
  [list 1 {user project} 1 {project} {user} {}]

check {CT2 conf_tiers and load AGREE WITHOUT BEING MERGED (the BG1 precedent, applied as an assertion rather than a merge): in the colliding configuration load returns ONE path and conf_tiers of it names TWO tiers; in the distinct one load returns TWO paths and conf_tiers of each names exactly ONE - so the reader's dedupe and the writer's report cannot drift apart unnoticed} \
  [list [expr {[catch {llength $CT2_SLOAD} n] ? {RAISED} : $n}] $CT2_ST \
        [expr {[catch {llength $CT2_DLOAD} n] ? {RAISED} : $n}] $CT2_DT0 $CT2_DT1] \
  [list 1 {user project} 2 {user} {project}]

## READ-ONLY, AND SAID WITH THE STORE'S OWN INSTRUMENTS. A tier reporter that
## created the directory it was asked about, or that pushed a report, would be
## a second writer wearing a reader's name — and DD-7's whole subject is which
## file a write touches.
ol_reset
set CT3_CP0 [list [ol_ans ::op_param_lists::conf_path user] \
                  [ol_ans ::op_param_lists::conf_path project]]
ol_ans ::op_param_lists::said_clear
set CT3_V [ol_ans ::op_param_lists::conf_tiers \
             [file join $CT_VIRGIN .xschem op_param_lists.conf]]
ol_ans ::op_param_lists::conf_tiers $CT1_DP
ol_ans ::op_param_lists::conf_tiers {}
set CT3_NSAID [ol_nsaid]
set CT3_CP1 [list [ol_ans ::op_param_lists::conf_path user] \
                  [ol_ans ::op_param_lists::conf_path project]]
check {CT3 conf_tiers is READ-ONLY: it creates no directory and no file for a path that does not exist yet, pushes no report, owns no list, and leaves conf_path's own two answers byte-identical - a reporter that wrote anything would be a second writer wearing a reader's name} \
  [list $CT3_V $CT3_NSAID \
        [llength [glob -nocomplain -directory $CT_VIRGIN -tails *]] \
        [expr {[file exists [file join $CT_VIRGIN .xschem]] ? 1 : 0}] \
        [expr {$CT3_CP1 eq $CT3_CP0 ? 1 : 0}] \
        [ol_ans ::op_param_lists::owns class mos annotation]] \
  [list {} 0 0 0 1 0]

cd $T_OLDPWD
set ::USER_CONF_DIR $T_OLDUCD
ol_reset

# ============================================================================
# T4 .. T6 — ITEM B2c: SAVE IS A READ-MODIFY-WRITE OF ONE TIER'S OWN FILE
# ============================================================================
# RULING DD-7, and it is binding. Writing a tier reads that tier's existing
# file, changes only the keys THIS SESSION actually changed, and writes it
# back; every other row is preserved VERBATIM, including rows this build does
# not understand.
#
# ⚠ THESE THREE ROWS ARE THE TWO REFUTATIONS, TURNED INTO CHECKS. Two crews
# implemented issue 1281 by serialising the MERGED model with a provenance tag
# per row, and both lost rows the user had typed:
#   * item B2a deleted a user's `class mydiode diode` — a personal row the
#     project tier had never heard of.
#   * item B2a-2 deleted a user's explicit `class nmos mos` BECAUSE ITS VALUE
#     EQUALLED THE SHIPPED DEFAULT — which is exactly the row somebody writes
#     down to protect themselves against a default changing.
# Both reported rc 1 with ZERO messages. Measured again on this tree at HEAD,
# with no patch present: keeps_class_nmos_mos=0, keeps_MYID=0,
# keeps_unknown_row=0, and the user-only row exported into the shared file.
#
# ⚠ `sometotallyfuturerow` IS THE ROW THAT MATTERS MOST AND IS THE EASIEST TO
# ARGUE AWAY. A row a FUTURE build writes must survive a save by THIS build, or
# "shareable with teammates" is false the moment two people are on different
# versions. You cannot delete a row you never parsed into a model — that is the
# whole reason the shape changed.
#
# ⚠ NOTHING IS CHANGED BEFORE THE SAVE IN T4/T5, so the correct answer is that
# the file does not change AT ALL. The byte-identity term says so; the row-by-
# row terms are there so a FAIL line names which row went missing.
set T4_HOME [file join $scratch t4home]
set T4_PROJ [file join $scratch t4proj]
file mkdir $T4_HOME
file mkdir [file join $T4_PROJ .xschem]
set T4_USER [file join $T4_HOME op_param_lists.conf]
set T4_PFILE [file join $T4_PROJ .xschem op_param_lists.conf]
set T4_USERLINES [list \
  {# my own lists -- do not check this file in} \
  {version 2} \
  {class mydiode diode} \
  {class nmos mos} \
  {param class mos annotation MYID id 0} \
  {sometotallyfuturerow whatever 1}]
set T4_PROJLINES [list \
  {version 2} \
  {class nmos weirdclass} \
  {param class mos annotation TEAMID id 0}]
ol_conf $T4_USER $T4_USERLINES
ol_conf $T4_PFILE $T4_PROJLINES
set T4_BEFORE [ol_bytes $T4_USER]
set T4_OLDPWD [pwd]
set T4_OLDUCD $::USER_CONF_DIR
ol_reset
set ::USER_CONF_DIR $T4_HOME
cd $T4_PROJ
ol_ans ::op_param_lists::load
ol_ans ::op_param_lists::said_clear
set T4_R [ol_ans ::op_param_lists::write_conf $T4_USER]
set T4_TXT [ol_bytes $T4_USER]
check {T4 THE B2a-2 CASE, ALL FOUR HALVES: saving the USER's own file after a two-tier load and changing nothing keeps her personal class row, her explicit row whose value equals the shipped default, her own parameter row, and a row this build has never heard of — and does not import the project's value for any of them} \
  [list $T4_R \
        [ol_lines_eq $T4_TXT {class mydiode diode}] \
        [ol_lines_eq $T4_TXT {class nmos mos}] \
        [ol_lines_eq $T4_TXT {param class mos annotation MYID id 0}] \
        [ol_lines_eq $T4_TXT {sometotallyfuturerow whatever 1}] \
        [ol_lines_eq $T4_TXT {class nmos weirdclass}] \
        [ol_count $T4_TXT TEAMID] \
        [expr {$T4_TXT eq $T4_BEFORE ? 1 : 0}]] \
  [list 1 1 1 1 1 0 0 1]

# THE LEAK, IN THE OTHER DIRECTION. The project file is the SHARED one, and a
# save of it must not export a personal row the user keeps in her own tier.
# Measured at HEAD: `class mydiode diode` is written straight into the shared
# file, because HEAD serialises one flat merged store wherever it is asked to
# write.
set T5_HOME [file join $scratch t5home]
set T5_PROJ [file join $scratch t5proj]
file mkdir $T5_HOME
file mkdir [file join $T5_PROJ .xschem]
set T5_USER [file join $T5_HOME op_param_lists.conf]
set T5_PFILE [file join $T5_PROJ .xschem op_param_lists.conf]
ol_conf $T5_USER $T4_USERLINES
ol_conf $T5_PFILE $T4_PROJLINES
set T5_BEFORE [ol_bytes $T5_PFILE]
ol_reset
set ::USER_CONF_DIR $T5_HOME
cd $T5_PROJ
ol_ans ::op_param_lists::load
ol_ans ::op_param_lists::said_clear
set T5_R [ol_ans ::op_param_lists::write_conf $T5_PFILE]
set T5_TXT [ol_bytes $T5_PFILE]
check {T5 THE LEAK: saving the SHARED project file after the same two-tier load exports NOTHING that lives only in the user's own tier, and keeps every row the project file already had} \
  [list $T5_R \
        [ol_count $T5_TXT mydiode] \
        [ol_count $T5_TXT MYID] \
        [ol_lines_eq $T5_TXT {class nmos weirdclass}] \
        [ol_lines_eq $T5_TXT {param class mos annotation TEAMID id 0}] \
        [expr {$T5_TXT eq $T5_BEFORE ? 1 : 0}]] \
  [list 1 0 0 1 1 1]

# THE COUNTERWEIGHT, and it is the row that stops "preserve everything" turning
# into "write nothing". A key the session really did change IS written, into
# whichever tier is being saved, REPLACING that tier's own earlier row IN PLACE
# — at the group's FIRST line, with the group's later lines dropped — and every
# row around it keeps its position. The whole file is golded, because "in
# place" is a statement about ORDER and a row that only counted lines would
# score an append as a pass.
set T6_HOME [file join $scratch t6home]
set T6_PROJ [file join $scratch t6proj]
file mkdir $T6_HOME
file mkdir [file join $T6_PROJ .xschem]
set T6_USER [file join $T6_HOME op_param_lists.conf]
set T6_LINES [list \
  {# my own lists -- do not check this file in} \
  {version 2} \
  {class mydiode diode} \
  {list class mos annotation} \
  {param class mos annotation MYID id 0} \
  {class esd capacitor}]
ol_conf $T6_USER $T6_LINES
ol_reset
set ::USER_CONF_DIR $T6_HOME
cd $T6_PROJ
ol_ans ::op_param_lists::load
ol_ans ::op_param_lists::said_clear
set T6_S [ol_ans ::op_param_lists::set_list class mos annotation {{NEWID vth 2}}]
set T6_R [ol_ans ::op_param_lists::write_conf $T6_USER]
set T6_TXT [ol_bytes $T6_USER]
set T6_GOT {}
if {$T6_TXT ne {NOFILE}} {
  set T6_GOT [split [string trimright $T6_TXT "\n"] "\n"]
}
cd $T4_OLDPWD
set ::USER_CONF_DIR $T4_OLDUCD
check {T6 THE COUNTERWEIGHT: a list this session really did change is written into the tier being saved, replacing that tier's own earlier rows IN PLACE, with the user's comment, her `version` row and every other row still exactly where she left them} \
  [list $T6_S $T6_R $T6_GOT] \
  [list 1 1 [list \
    {# my own lists -- do not check this file in} \
    {version 2} \
    {class mydiode diode} \
    {list class mos annotation} \
    {param class mos annotation NEWID vth 2} \
    {class esd capacitor}]]

# ============================================================================
# SECTION F — DD-2: THE LISTS KEY ON THE CLASS, FLAVOR IS AN OVERRIDE
# ============================================================================
# The flavor key is a CELL-NAME GLOB matched with `string match -nocase`, which
# is the narrowing op_annot::_matches (op_annot.tcl:411) already performs over
# `getprop instance <n> cell::name`. Inventing a second flavor concept keyed on
# anything else would fork the narrowing — spec §2.1 already calls the `match`
# glob "the device-flavor narrowing the user's broad/narrow dialog needs".
# BOTH RED BEFORE B2.
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{clsid clsid 0}}
ol_ans ::op_param_lists::set_list flavor {mos *nfet_01v8_lvt*} annotation {{flvid flvid 0}}
check {F1 DD-2's override half: a flavor entry whose glob matches the cell name WINS over the class entry, case-insensitively, while a SIBLING cell that does not match still gets the class list — and with no cell name at all the class answers} \
  [list [ol_ans ::op_param_lists::effective mos annotation sky130_fd_pr/nfet_01v8_lvt.sym] \
        [ol_ans ::op_param_lists::effective mos annotation SKY130_FD_PR/NFET_01V8_LVT.SYM] \
        [ol_ans ::op_param_lists::effective mos annotation sky130_fd_pr/nfet_01v8.sym] \
        [ol_ans ::op_param_lists::effective mos annotation]] \
  [list {{flvid flvid 0}} {{flvid flvid 0}} {{clsid clsid 0}} {{clsid clsid 0}}]

# A FLAVOR ENTRY FOR A CLASS WITH NO CLASS ENTRY — the shape a B5 scope dialog
# writes first, and the one most likely to be lost: with nothing owned at the
# class level the flavor must still win, and the class must still fall through
# to the PDK seed for every other cell.
ol_reset
ol_ans ::op_param_lists::set_list flavor {mos *nfet_01v8_lvt*} annotation {{onlyflv onlyflv 0}}
check {F1b a flavor entry for a class that owns nothing: the flavor still wins for its own cell, and every other cell of that class still gets the PDK seed} \
  [list [ol_ans ::op_param_lists::effective mos annotation sky130_fd_pr/nfet_01v8_lvt.sym] \
        [ol_ans ::op_param_lists::effective mos annotation sky130_fd_pr/nfet_01v8.sym] \
        [ol_ans ::op_param_lists::owns class mos annotation]] \
  [list {{onlyflv onlyflv 0}} $OL_MOS6 0]

ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{clsid clsid 0}}
check {F2 DD-2's own sentence as a check: `nfet_01v8_lvt` with no entry of its own uses the `mos` lists, and `owns` says 0 for the flavor and 1 for the class} \
  [list [ol_ans ::op_param_lists::effective mos annotation sky130_fd_pr/nfet_01v8_lvt.sym] \
        [ol_ans ::op_param_lists::owns flavor {mos *nfet_01v8_lvt*} annotation] \
        [ol_ans ::op_param_lists::owns class mos annotation]] \
  [list {{clsid clsid 0}} 0 1]

# ============================================================================
# F3 .. F7 — ITEM B2c: PRECEDENCE IS FILE ORDER, AND A FLAVOR HAS A CLASS
# ============================================================================
# RULING DD-8, and it is binding. When two flavor globs of the same class both
# match a cell, THE FIRST ONE IN THE FILE WINS. No code anywhere decides which
# glob is "narrower".
#
# ⚠ WHY THERE IS NO RANKING TO TEST. Two crews ranked, and both shipped a bare
# `*` beating a specific pattern — the filed defect, under its own fix, twice.
# That is not a slip repeated: "narrower" has no defensible total order over
# globs. Is `sky130_fd_pr__*` narrower than `*nfet_01v8_lvt*`? Neither contains
# the other; they are two different opinions about what matters. File order is
# something the user SETS and can SEE, and the spec's button column already
# gives every list Up and Down, so the reordering UI exists before the rule
# needs one.
#
# ⚠ AND BOTH CREWS WROTE "narrowest matching glob wins" INTO EVERY SETTINGS
# FILE THEY EMITTED WHILE IMPLEMENTING SOMETHING ELSE. Row F5 is the answer to
# that and it is this item's named acceptance row: it does not restate the
# rule, it READS the rule out of a freshly written file and builds the case the
# file describes. A file that states a rule its own code does not obey reds.
#
# MEASURED AT HEAD, all four reproduced (the store scans `lsort [array names
# owned]`, so the answer is the alphabet of the glob, not the order of the
# file): `*fet*` beats `*nfet_01v8*` in BOTH insertion orders; a bare `*` beats
# `*nfet_01v8_lvt*`; `sky130_fd_pr__*` placed FIRST loses to `*nfet_01v8_lvt*`
# placed second; and the winner FLIPS when the LOSER is merely renamed.
# ⚠ AT HEAD A FLAVOR CANNOT EVEN BE SPELLED WITH ITS CLASS: `set_list flavor
# {mos *nfet*} ...` answers 0 with "the flavor key "mos *nfet*" is empty or
# carries whitespace". So every row below is red at HEAD, and F3/F3b's red
# arrives as the v2 arity report rather than as a wrong winner. The wrong
# winner is measured separately, in HEAD's own spelling, in this item's receipt.
set F_CELL sky130_fd_pr__nfet_01v8_lvt
set F3_PAIRS [list \
  [list {*fet*}           {*nfet_01v8*}] \
  [list {sky130_fd_pr__*} {*nfet_01v8_lvt*}] \
  [list {*}               {*nfet_01v8_lvt*}]]
set F3_GOT {} ; set F3_EXP {} ; set F3_N 0
foreach _pair $F3_PAIRS {
  set _a [lindex $_pair 0] ; set _b [lindex $_pair 1]
  ## VACUITY: both globs must really match the cell, or the pair proves nothing
  lappend F3_GOT [expr {[string match -nocase $_a $F_CELL] \
                     && [string match -nocase $_b $F_CELL] ? 1 : 0}]
  lappend F3_EXP 1
  foreach _order [list [list $_a $_b] [list $_b $_a]] {
    incr F3_N
    ol_reset
    set _conf [ol_conf [file join $scratch f3_$F3_N.conf] [list \
      {version 2} \
      "param flavor mos [lindex $_order 0] annotation first first 0" \
      "param flavor mos [lindex $_order 1] annotation second second 0"]]
    ol_ans ::op_param_lists::load_conf $_conf
    lappend F3_GOT [ol_lbl [ol_ans ::op_param_lists::effective mos annotation $F_CELL]]
    lappend F3_EXP first
  }
}
check {F3 THE FIRST ROW IN THE FILE WINS, in all three pairs and in BOTH orders of each — including a bare `*` above a specific glob, which is the honest consequence of file order and the case both previous crews got backwards} \
  $F3_GOT $F3_EXP

# THE WINNER DOES NOT DEPEND ON WHAT THE LOSER IS CALLED. At HEAD it does:
# renaming the loser moves it in `lsort` and the winner flips. Every spelling
# below still MATCHES the cell, so the rename can only change the ordering and
# never the match set — which is what makes this a test of the rule rather than
# of the glob.
set F3B_LOSERS [list {*fet*} {*sky130*} {sky130_fd_pr__*} {*_lvt}]
set F3B_GOT {} ; set F3B_EXP {} ; set F3B_N 0
foreach _loser $F3B_LOSERS {
  incr F3B_N
  lappend F3B_GOT [expr {[string match -nocase $_loser $F_CELL] ? 1 : 0}]
  lappend F3B_EXP 1
  ol_reset
  set _conf [ol_conf [file join $scratch f3b_$F3B_N.conf] [list \
    {version 2} \
    {param flavor mos *nfet_01v8_lvt* annotation first first 0} \
    "param flavor mos $_loser annotation second second 0"]]
  ol_ans ::op_param_lists::load_conf $_conf
  lappend F3B_GOT [ol_lbl [ol_ans ::op_param_lists::effective mos annotation $F_CELL]]
  lappend F3B_EXP first
}
check {F3b renaming the LOSING glob to any of four other spellings that still match the same cell does not change who wins — the answer comes from the file's order and from nothing else} \
  $F3B_GOT $F3B_EXP

# THE HALF OF ISSUE 1277 THAT DD-8 KEEPS: a flavor answers ONLY for the class
# named in its own entry. Measured at HEAD: `effective capacitor annotation
# cap_1v8_x` comes back holding a flavor list somebody wrote with MOS in mind,
# because the key's middle field is a bare glob and `effective` never asks
# which class it belonged to.
ol_reset
ol_ans ::op_param_lists::set_list flavor {mos *_x} annotation {{mosflv mosflv 0}}
set F4_CAP0 [ol_ans ::op_param_lists::effective capacitor annotation cap_1v8_x]
ol_ans ::op_param_lists::set_list flavor {capacitor *_x} annotation {{capflv capflv 0}}
check {F4 a flavor entry answers ONLY for its own class: with a MOS flavor whose glob matches a capacitor's cell name, the capacitor query still falls through to its own seed — and once a capacitor flavor exists, each class gets its own} \
  [list $F4_CAP0 \
        [ol_lbl [ol_ans ::op_param_lists::effective capacitor annotation cap_1v8_x]] \
        [ol_lbl [ol_ans ::op_param_lists::effective mos annotation cap_1v8_x]] \
        [ol_nsaid]] \
  [list {} capflv mosflv 0]

# ============================================================================
# F5 — THE SENTENCE FENCE. THE NAMED ACCEPTANCE ROW OF ITEM B2c.
# ============================================================================
# The settings file is a thing a user READS, and both previous crews emitted a
# file that told its reader "narrowest matching glob wins" while the code did
# something else entirely. A comment beside a check cannot catch that: the
# check and the comment drift together. So this row takes the worked example
# OUT OF THE EMITTED FILE, builds the two-row settings file the example
# describes, and asserts the winner the FILE says. Change the code and the
# sentence reds; change the sentence and the case it builds changes with it.
#
# THE SENTENCE THE WRITER MUST EMIT, in its header comment, wrapped however it
# likes (the reader flattens comment lines and collapses whitespace):
#
#   PRECEDENCE among `flavor` rows: when two globs of the SAME class both match
#   a cell name, THE FIRST ONE IN THIS FILE WINS. Nothing is ranked and nothing
#   is measured for narrowness: put the row you want to win ABOVE the other one.
#     e.g. `flavor mos *nfet_01v8_lvt*` above `flavor mos *` wins on cell
#          sky130_fd_pr__nfet_01v8_lvt; swap the two rows and the bare * wins.
#   A `flavor` row answers ONLY for the class named in its own row.
#   Your personal file is read BEFORE this project's, so its flavor rows are
#   tried first; a project row outranks a personal one only by using the SAME
#   class and the SAME glob.
#
# ⚠ ONLY THE `e.g.` LINE IS PARSED, and its shape is the contract:
#   e.g. `flavor <class> <glob>` above `flavor <class> <glob>` wins on cell
#        <cellname>;
# A file that omits it answers {} and this row FAILS — a settings file that
# does not say what its own precedence rule is is the state this item ends.
ol_reset
set F5_HDR [file join $scratch f5hdr.conf]
ol_ans ::op_param_lists::write_conf $F5_HDR
set F5_EG [ol_precedence_eg [ol_bytes $F5_HDR]]
set F5_SAME NOSENTENCE ; set F5_MATCH NOSENTENCE
set F5_W1 NOSENTENCE ; set F5_W2 NOSENTENCE
if {[llength $F5_EG] == 5} {
  set F5_C1 [lindex $F5_EG 0] ; set F5_G1 [lindex $F5_EG 1]
  set F5_C2 [lindex $F5_EG 2] ; set F5_G2 [lindex $F5_EG 3]
  set F5_CELL [lindex $F5_EG 4]
  set F5_SAME [expr {$F5_C1 eq $F5_C2 ? 1 : 0}]
  set F5_MATCH [expr {[string match -nocase $F5_G1 $F5_CELL] \
                   && [string match -nocase $F5_G2 $F5_CELL] ? 1 : 0}]
  set F5_WIN {} ; set F5_N 0
  foreach _order [list [list $F5_C1 $F5_G1 $F5_C2 $F5_G2] \
                       [list $F5_C2 $F5_G2 $F5_C1 $F5_G1]] {
    incr F5_N
    ol_reset
    set _conf [ol_conf [file join $scratch f5_$F5_N.conf] [list \
      {version 2} \
      "param flavor [lindex $_order 0] [lindex $_order 1] annotation first first 0" \
      "param flavor [lindex $_order 2] [lindex $_order 3] annotation second second 0"]]
    ol_ans ::op_param_lists::load_conf $_conf
    lappend F5_WIN [ol_lbl [ol_ans ::op_param_lists::effective $F5_C1 annotation $F5_CELL]]
  }
  set F5_W1 [lindex $F5_WIN 0]
  set F5_W2 [lindex $F5_WIN 1]
}
check {F5 THE SENTENCE THE FILE EMITS IS TRUE OF THE CODE THAT EMITS IT: the worked example is read back OUT of a freshly written settings file, both of its globs really match its cell, and the row it names as the winner wins — in the stated order and in the swapped one} \
  [list [llength $F5_EG] $F5_SAME $F5_MATCH $F5_W1 $F5_W2] \
  [list 5 1 1 first first]

# ============================================================================
# F6 / F6b — THE ROUND TRIP THE GRAMMAR CHANGE COULD BREAK
# ============================================================================
# MEASURED AT HEAD: nine of these ten shapes already round-trip clean through
# set_list -> write_conf -> reset -> load_conf, with zero reports; the tenth, a
# glob carrying a SPACE, is already refused at the door with a sentence. So
# corruption is NOT a defect this item inherits — it is one v2 could CREATE, by
# interpolating the two-element key WHOLE into `puts $fp "list $scope $key
# $ln"`, where Tcl's list-to-string rule braces the element and the reader's
# `regexp -inline -all {\S+}` then reads the braces as part of the glob. Both
# previous attempts did exactly that.
#
# THE CURE IS TO EMIT THE CLASS AND THE GLOB AS TWO SEPARATE UNQUOTED FIELDS,
# not to refuse the input: refusing would cost `[nm]` and `\*`, both documented
# `string match` features, to solve a problem the writer created.
# ⚠ EVERY METACHARACTER IS BUILT WITH `format %c`. A literal unbalanced brace
# in this file would make THE FILE fail `info complete`, and no test would tell
# you — rows Z0-Z4 record the same lesson.
set F6_GLOBS [list \
  [list BRACKET   "a[format %c 91]nm[format %c 93]fet*"] \
  [list BACKSLASH "a[format %c 92]*b*"] \
  [list QUOTE     "a[format %c 34]b*"] \
  [list OBRACE    "a[format %c 123]b*"] \
  [list CBRACE    "a[format %c 125]b*"] \
  [list DOLLAR    "a[format %c 36]b*"] \
  [list QMARK     "a[format %c 63]b*"] \
  [list STAR      "*"] \
  [list SLASH     "*sky130_fd_pr/*"]]
set F6_GOT {} ; set F6_EXP {} ; set F6_N 0
foreach _e $F6_GLOBS {
  incr F6_N
  set _tag [lindex $_e 0] ; set _g [lindex $_e 1]
  set _k [list mos $_g]
  ol_reset
  set _set [ol_ans ::op_param_lists::set_list flavor $_k annotation {{mflv mflv 0}}]
  set _f [file join $scratch f6_$F6_N.conf]
  catch {file delete -force $_f}
  set _w [ol_ans ::op_param_lists::write_conf $_f]
  set _n1 [ol_nsaid]
  ol_reset
  set _l [ol_ans ::op_param_lists::load_conf $_f]
  lappend F6_GOT [list $_tag $_set $_w $_n1 $_l \
                       [ol_ans ::op_param_lists::owns flavor $_k annotation] \
                       [ol_ans ::op_param_lists::get_list flavor $_k annotation] \
                       [ol_nsaid]]
  lappend F6_EXP [list $_tag 1 1 0 1 1 {{mflv mflv 0}} 0]
}
## The one shape the whitespace-delimited format genuinely cannot carry is
## refused AT THE DOOR with a sentence, and nothing is stored. HEAD already
## does this and it must keep doing it.
ol_reset
lappend F6_GOT [list WHITESPACE \
  [ol_ans ::op_param_lists::set_list flavor {mos {a b*}} annotation {{mflv mflv 0}}] \
  [ol_nsaid] \
  [ol_ans ::op_param_lists::owns flavor {mos {a b*}} annotation]]
lappend F6_EXP [list WHITESPACE 0 1 0]
check {F6 a glob carrying each Tcl list metacharacter — a bracket pair, a backslash, a quote, either brace, a dollar, a question mark, a bare star and a slash — round-trips through write and reload byte-for-byte with nothing reported, and the one shape the format cannot carry is refused at the door with a sentence} \
  $F6_GOT $F6_EXP

# THE KEY IS ONE CANONICAL STRING, BUILT IN ONE PLACE. B2a-2 lost entries on a
# round trip because an uncanonicalised two-element list was used as an array
# index: a hand-typed key and a parsed one landed in DIFFERENT slots, a re-set
# emitted two conflicting rows, and the reader discarded one with zero reports.
# Measured on this tree: `[list <class> <glob>]` is idempotent for every shape
# in F6, and it collapses the hand-typed string and the parsed key onto the
# same index — so the whole hole closes at ONE door.
ol_reset
set F6B_G "a[format %c 91]nm[format %c 93]fet*"
set F6B_RAW "mos $F6B_G"
set F6B_CANON [list mos $F6B_G]
set F6B_S1 [ol_ans ::op_param_lists::set_list flavor $F6B_RAW annotation {{k1 k1 0}}]
set F6B_S2 [ol_ans ::op_param_lists::set_list flavor $F6B_CANON annotation {{k2 k2 0}}]
set F6B_F [file join $scratch f6b.conf]
catch {file delete -force $F6B_F}
set F6B_W [ol_ans ::op_param_lists::write_conf $F6B_F]
set F6B_TXT [ol_bytes $F6B_F]
ol_reset
set F6B_L [ol_ans ::op_param_lists::load_conf $F6B_F]
check {F6b a flavor key typed as a plain string and the same key built by the parser are ONE entry, not two: the second set replaces the first, the file carries exactly one `list` row and one `param` row for it, and it comes back under both spellings after a reload} \
  [list $F6B_S1 $F6B_S2 $F6B_W $F6B_L \
        [ol_ans ::op_param_lists::owns flavor $F6B_RAW annotation] \
        [ol_ans ::op_param_lists::owns flavor $F6B_CANON annotation] \
        [ol_ans ::op_param_lists::get_list flavor $F6B_CANON annotation] \
        [ol_lines_eq $F6B_TXT "list flavor mos $F6B_G annotation"] \
        [ol_verbrows $F6B_TXT param]] \
  [list 1 1 1 1 1 1 {{k2 k2 0}} 1 1]

# CROSS-TIER ORDER. "First in the file" has no answer across TWO files, so the
# emitted header states the reading: the user's personal file is read BEFORE
# the project's, so its flavor rows are tried first, and a project row outranks
# a personal one only by using the SAME class and the SAME glob. That is read
# order, it needs no new rule, and it agrees with ruling D-7's own words. The
# opposite spelling would let a shared project file silently outrank a
# teammate's personal narrowing.
set F7_HOME [file join $scratch f7home]
set F7_PROJ [file join $scratch f7proj]
file mkdir $F7_HOME
file mkdir [file join $F7_PROJ .xschem]
ol_conf [file join $F7_HOME op_param_lists.conf] {
  {version 2}
  {param flavor mos *fet* annotation userflv userflv 0}
}
ol_conf [file join $F7_PROJ .xschem op_param_lists.conf] {
  {version 2}
  {param flavor mos *nfet_01v8* annotation projflv projflv 0}
}
set F7_OLDPWD [pwd]
set F7_OLDUCD $::USER_CONF_DIR
ol_reset
set ::USER_CONF_DIR $F7_HOME
cd $F7_PROJ
set F7_P [ol_ans ::op_param_lists::load]
set F7_WIN [ol_lbl [ol_ans ::op_param_lists::effective mos annotation $F_CELL]]
set F7_NS [ol_nsaid]
cd $F7_OLDPWD
set ::USER_CONF_DIR $F7_OLDUCD
check {F7 CROSS-TIER ORDER IS READ ORDER, exactly as the emitted header says: two files each declare a flavor of the same class and both globs match, and the row from the file read FIRST — the user's own — answers} \
  [list [expr {[string match -nocase {*fet*} $F_CELL] \
            && [string match -nocase {*nfet_01v8*} $F_CELL] ? 1 : 0}] \
        [expr {[catch {llength $F7_P} F7_N] ? "RAISED" : $F7_N}] \
        $F7_WIN $F7_NS] \
  [list 1 2 userflv 0]

# ============================================================================
# SECTION A — THE APPLY DOOR IS op_annot::register, AND NOTHING ELSE (I5)
# ============================================================================
# Invariant I5 requires a changed list to take effect ON REDRAW — no restart,
# no rebuild. Only op_annot::register bumps ::op_annot::gen (op_annot.tcl:346),
# which annot_overlay_sync() folds into the overlay's epoch (actions.c:2032). A
# direct `set ::op_annot::desc(...)` is stored, correct in Tcl, and INVISIBLE
# ON SCREEN until an unrelated redraw — I5 failing silently.
#
# ⚠ `apply` IS DEFINED HERE AND CALLED FROM NOWHERE IN B2. Defining the door is
# what stops item B5 writing a second one. It is deliberately unwired: an
# auto-apply at startup is PROVABLY WRONG ORDERING, because op_param_lists.tcl
# is sourced from xschem.tcl before any PDK `_procs.tcl` runs, so it would
# write into an empty registry and register's REPLACE semantics would then
# discard it at the PDK's own registration.
#
# ⚠ THIS SECTION MUTATES THE REGISTRY and therefore runs LAST, after every row
# that reads the shipped IHP descriptors.
# RED BEFORE B2.
ol_reset
set A1_G0 $::op_annot::gen
ol_ans ::op_param_lists::set_list class mos annotation {{aid aid 0} {agm agm 1}}
set A1_RET [ol_ans ::op_param_lists::apply]
set A1_G1 $::op_annot::gen
set A1_NMOS [expr {[catch {dict get [::op_annot::descriptor nmos] params} p] ? "RAISED" : $p}]
set A1_PMOS [expr {[catch {dict get [::op_annot::descriptor pmos] params} q] ? "RAISED" : $q}]
set A1_NPN  [expr {[catch {dict get [::op_annot::descriptor vertical_npn] params} r] ? "RAISED" : $r}]
set A1_MATCH [expr {[catch {dict get [::op_annot::descriptor nmos] match} m] ? "RAISED" : $m}]
set A1_SHOWN [ol_dkey nmos shown]
set A1_BODY [ol_body ::op_param_lists::apply]
## the three PDK files' RECOVERY recipe (invariant I5) must still round-trip
set A1_D [::op_annot::descriptor nmos]
dict set A1_D params {{vdsat vdsat 2}}
::op_annot::register nmos $A1_D
set A1_REC [expr {[catch {dict get [::op_annot::descriptor nmos] params} s] ? "RAISED" : $s}]
# ⚠ THIS ROW'S `params` GOLDEN CHANGED WITH ITEM B2b, AND THAT IS THE POINT.
# Under ruling DD-4 `apply` writes the UNION of the annotation and summary
# lists into `params` — what the RUN computes — and the narrowed annotation
# list into the display key `shown`, which is what the SHEET draws (DD-6). The
# union is taken over `effective`, never `get_list`, so an UNOWNED summary
# answers the PDK seed and `params` can only ever be a SUPERSET of what it held
# before. Here the user owns `annotation` only, so the summary half is IHP's
# own six ($OL_MOS6) and no label collides — the union is the two user rows
# followed by all six. `shown` is those six-plus-two FILTERED by the annotation
# list's labels, which is what makes `shown` a subset of `params` BY
# CONSTRUCTION (see section D, row D5).
# The row's other seven legs are UNCHANGED and must stay so: gen moves, both
# mos types take it, a class the user owns nothing for is left alone, `match`
# survives, `apply` assigns ::op_annot::desc nowhere, and the PDK recovery
# recipe still round-trips. RED BEFORE B2b on the `params` and `shown` legs.
## ⚠ ONE LINE ON PURPOSE: `check` compares STRINGS, so a golden broken across
## two lines carries the newline and the indent into the comparison.
set A1_UNION {{aid aid 0} {agm agm 1} {id ids 0} {gm gm 1} {gds gds 1} {vgs vgs 2} {vth vth 2} {vds vds 2}}
check {A1 the apply door is op_annot::register: gen MOVES, both mos types take the UNION in `params` and the user's narrowed list in `shown`, a class the user owns nothing for is left alone, the rest of the descriptor survives, `apply` assigns ::op_annot::desc nowhere, and the PDK recovery recipe still round-trips afterwards} \
  [list [expr {$A1_G1 > $A1_G0 ? 1 : 0}] \
        [lsort $A1_RET] $A1_NMOS $A1_PMOS $A1_NPN $A1_MATCH $A1_SHOWN \
        [ol_count $A1_BODY {op_annot::desc(}] \
        [ol_count $A1_BODY {desc(}] \
        [ol_has $A1_BODY {op_annot::register}] \
        $A1_REC] \
  [list 1 {nmos pmos} $A1_UNION $A1_UNION $OL_NPN6 \
        {*sg13g2_pr/*} {{aid aid 0} {agm agm 1}} 0 0 1 {{vdsat vdsat 2}}]

# ============================================================================
# SECTION D — WHAT THE SHEET DRAWS (item B2b: 1285, 1289, DD-6 + AMENDMENT)
# ============================================================================
# ONE FIELD, TWO CONSUMERS, AND THAT IS THE DEFECT. `op_annot::text` iterates
# `dict get $d params` (op_annot.tcl:1742) and `op_annot::_cards_for` iterates
# THE SAME LIST (:2816). DD-4's union makes `params` a SUPERSET of what the
# user asked to see, so with one field the sheet gets WIDER when the user trims
# it — the opposite of *declutter*, the word the feature is named after, and
# item B5's Delete button would have no visible effect at all.
#
# DD-6 adds a SECOND descriptor key, `shown`, which the display PREFERS and
# `_cards_for` never reads. `op_param_lists::apply` writes BOTH: the UNION into
# `params` (what the run computes) and the narrowed list into `shown` (what the
# sheet draws).
#
# ⚠ THE AMENDMENT IS WHY THIS SECTION EXISTS AT ALL. Item B2a-2 shipped a
# `shown` key whose two written guarantees were both MEASURED FALSE, and it was
# reverted for exactly that. Both are attacked here, not asserted:
#   (1) SUBSET BY CONSTRUCTION — row D5 does not read a comment claiming
#       `shown` ⊆ `params`; it computes the membership of every `shown` triple
#       under issue 1288's LIVE duplicate-label door, which is the input that
#       produced the violation last time.
#   (2) A MALFORMED KEY NEVER RAISES — row D6 registers two DIFFERENT broken
#       shapes, because a guard that closes one leaves the other open.
#       MEASURED on this tree: `shown` = `{broken` makes even `llength` raise
#       `unmatched open brace in list`, but `shown` = `{id id 0} {d "x}` has
#       `llength` 2 and raises `unmatched open quote in list` only at the
#       `lindex` of its SECOND ROW. A `catch {llength ...}` — which issue
#       1285's "Still open" item 2 and spec §4(b) both recommend, at REGISTER
#       time — does not close the second shape. The guard must walk the rows.
#
# ⚠ AND THE OTHER DOOR MUST STAY OPEN. Row D7 is the fence: a malformed
# `params` STILL raises, exactly as test_op_annot's K17 (:2586-2599) golds it.
# A fallback implemented as a blanket catch around the row build would swallow
# that raise too, silently closing issue 0447 and moving a count this item's
# acceptance pins at 485/492. D7 is red against that mistake and nothing else.
#
# ============================================================================
# WHICH OF THESE ARE RED BEFORE B2b, AND WHICH ARE NOT — SAY IT OUT LOUD
# ============================================================================
# MEASURED at HEAD 81ecfc4d against src/xschem as built 2026-09-03 14:21:
#   RED    D2 D3 D4 D5 D8 D10 and C2, and the REVISED A1 above.
#   GREEN  D0 D1 D9, which are CONTROLS AND FENCES and prove nothing about the
#          fix: D1 is invariant I7 (all four shipped PDK register sites declare
#          `params` alone, so every shipped PDK is D1's case and must draw
#          exactly as it does today), D0 says the fixture is live, D9 says the
#          draw-time proc gained no `xschem` call.
#   GREEN VACUOUSLY  D6 and D7. HEAD reads no display key at all, so a
#          malformed one is INERT — D6 cannot be red at HEAD and a receipt
#          claiming otherwise would be false. D6 is red against the PRESENCE-
#          ONLY guard item B2a-2 shipped, and that is the state it is written
#          to catch; the landing shows it red there before showing it green.
#          D7 is a fence on an existing behaviour and is green in every state
#          except the mistake it names.
#
# ============================================================================
# THE FIXTURE, AND WHY IT IS BUILT RATHER THAN READ OFF A PDK
# ============================================================================
# ⚠ THE BRIEF'S "IHP SHIPS THE FIXTURE: gm/id AND ft" IS FALSE ON THIS TREE,
# and so are issue 1289's line 39 ("IHP registers exactly such rows (`gm/id`,
# `ft`) in `ihp-sg13g2/sg13g2_procs.tcl`") and its line 74. MEASURED: all four
# shipped register sites — sky130_procs.tcl:407, gf180_procs.tcl:113,
# sg13g2_procs.tcl:764 and :814 — carry `devpath`/`devproc` + `match` +
# `params` AND NOTHING ELSE. Every `derived` in the three PDK files sits inside
# the RECOVERY-RECIPE COMMENT, and test_op_annot's own gold table P_DERIVEDACC
# (:904-911) golds `derived` = {} for all seven shipped types, because ruling
# D9 removed them. So DD-9's substance is untouched, but its fixture must be
# BUILT from that documented recipe under invariant I5 — which is what the
# recipe is FOR — and no row here may assert that IHP registers a `derived`
# key, because it does not.
#
# Both of the brief's named rows are exercised: `gm/id` AND `ft`.
#
# ⚠ THE RAW'S VECTOR NAMES COME FROM `op_annot::vector`, NEVER TYPED BY HAND
# (invariant I1: ONE name builder, two consumers). A fixture with hand-typed
# names cannot drift from the reader and therefore cannot see the failure I1
# exists to prevent.
#
# ⚠ THIS SECTION MUTATES THE REGISTRY AND LOADS A SCHEMATIC, so it runs after
# every row that reads the shipped IHP descriptors. It writes only under the
# scratch tree, changes no directory, and creates no untitled* — row H1 still
# has to pass at the end.
ol_reset
set D_LIB [file join $scratch b2blib]
file mkdir $D_LIB
set D_SCH [file join $D_LIB b2bd.sch]
set D_SYM [file join $repo xschem_library devices nmos.sym]
set _fd [open $D_SCH w]
puts $_fd "v \{xschem version=3.4.4 file_version=1.2\}"
puts $_fd "G \{\}"
puts $_fd "V \{\}"
puts $_fd "S \{\}"
puts $_fd "E \{\}"
puts $_fd "C \{$D_SYM\} 0 0 0 0 \{name=M1 model=nmosmod W=1 L=0.15\}"
close $_fd
set D_LOAD [catch {xschem load $D_SCH}]

## The RECOVERY RECIPE's own rows (sg13g2_procs.tcl:747-749, sky130:394,
## gf180:100), applied the way the recipe says to apply them (I5). `cgg` is
## there so `ft` has an operand; `gm/id` and `ft` are DD-9's two subjects.
set D_BASE [list devpath {@m.@path@name} \
                 params  {{id id 0} {gm gm 1} {cgg cgg 1}} \
                 derived {{gm/id {$gm/$id}} {ft {$gm/(2*3.14159265*$cgg)}}}]
## the same descriptor with NO derived rows — row D10's second half needs the
## difference between "the block emptied" and "only the params rows went".
set D_NODER [list devpath {@m.@path@name} \
                   params  {{id id 0} {gm gm 1} {cgg cgg 1}}]
ol_ans ::op_annot::register nmos $D_BASE
ol_ans ::op_annot::register pmos $D_BASE

set D_RAW [file join $scratch b2bd.raw]
set D_NAMES {}
foreach _p {id gm cgg} { lappend D_NAMES [ol_ans ::op_annot::vector M1 $_p] }
set _fp [open $D_RAW w]
puts -nonewline $_fp "Title: b2bd\nDate: Mon Jan 1 00:00:00 2026\n"
puts -nonewline $_fp "Plotname: Operating Point\nFlags: real\n"
puts -nonewline $_fp "No. Variables: [llength $D_NAMES]\nNo. Points: 1\nVariables:\n"
set _i 0
foreach _n $D_NAMES { puts -nonewline $_fp "\t$_i\t$_n\tnotype\n" ; incr _i }
## id = 10u, gm = 100u, cgg = 10f  ->  gm/id = 10, ft = 1.592G
puts -nonewline $_fp "Values:\n0\t1e-05\n\t1e-04\n\t1e-14\n"
close $_fp
set D_ANN [catch {xschem annotate_op $D_RAW}]

## THE GOLDEN BLOCKS, spelled out rather than eyeballed. The mint is
## `%-<w>s = %s` with w the widest LABEL (5, for `gm/id`), and a blank row is
## `label =` with nothing after the `=` — ruling D9b's format.
set D_ALL5   "id    = 10u\ngm    = 100u\ncgg   = 10f\ngm/id = 10\nft    = 1.592G\n"
set D_NARROW "id    = 10u\ngm/id = 10\nft    = 1.592G\n"
set D_CARDS3 {{.save m1[id]} {.save m1[gm]} {.save m1[cgg]}}
set D_CARDS4 {{.save m1[id]} {.save m1[gm]} {.save m1[cgg]} {.save m1[vth]}}

set D0_FIN {}
foreach _p {id gm cgg} {
  lappend D0_FIN [ol_ans ::op_annot::_finite \
                    [ol_ans ::op_annot::raw_or_blank [ol_ans ::op_annot::vector M1 $_p]]]
}
check {D0 CONTROL the fixture is live: the schematic loaded, the OP raw annotated, M1 is an nmos the registry claims, and all three vectors read back finite — without this every row below could pass by drawing nothing} \
  [list $D_LOAD $D_ANN [ol_ans ::op_annot::type M1] \
        [ol_ans ::op_annot::_annotated] [ol_ans ::op_annot::_claims M1] $D0_FIN] \
  {0 0 nmos 1 1 {1 1 1}}

# ---------------------------------------------------------------------------
# D1 — RED (b) OF THE BRIEF, AND INVARIANT I7. THIS ONE MUST NOT MOVE.
# A descriptor a PDK registered with NO narrowing key draws every `params` row
# exactly as it does today, and the save side is untouched. All four shipped
# register sites are this case, so D1 is the row that says the three PDKs draw
# exactly as they do now. GREEN BEFORE THE CHANGE — a control, not evidence.
set D1_TXT [ol_ans ::op_annot::text M1]
check {D1 CONTROL (invariant I7) a descriptor with NO display key draws EVERY params row and its derived rows, byte for byte as today, and _cards_for emits one card per params row} \
  [list [ol_dkey nmos shown] $D1_TXT [ol_rowlabels $D1_TXT] \
        [ol_ans ::op_annot::_cards_for M1 {}]] \
  [list NOKEY $D_ALL5 {id gm cgg gm/id ft} $D_CARDS3]

# ---------------------------------------------------------------------------
# D2 — RED (a): THE SHEET NARROWS AND THE DESCRIPTOR CARRIES BOTH FIELDS.
# RED AT HEAD: `params` is the annotation list ALONE ({{id id 0}}, issue 1280 —
# DD-4's union is not implemented at HEAD) and `shown` does not exist, so
# ol_dkey answers NOKEY.
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{id id 0}}
ol_ans ::op_param_lists::set_list class mos summary    {{gm gm 1} {cgg cgg 1}}
set D2_RET [ol_ans ::op_param_lists::apply nmos]
set D2_TXT [ol_ans ::op_annot::text M1]
check {D2 after apply with a trimmed annotation list the descriptor carries BOTH lists — `params` is the UNION the run computes and `shown` is the narrowed list the sheet draws — and the sheet draws the annotation row and the derived rows and NOTHING ELSE} \
  [list $D2_RET [ol_dkey nmos params] [ol_dkey nmos shown] \
        $D2_TXT [ol_rowlabels $D2_TXT] \
        [ol_drawn $D2_TXT gm] [ol_drawn $D2_TXT cgg]] \
  [list nmos {{id id 0} {gm gm 1} {cgg cgg 1}} {{id id 0}} \
        $D_NARROW {id gm/id ft} 0 0]

# ---------------------------------------------------------------------------
# D3 — RED (a), THE OTHER HALF: THE SAVE SIDE DOES NOT NARROW WITH THE DISPLAY.
# `_cards_for` and `_claims` and `_kind` read `params` and must be blind to the
# display key — that is the whole reason DD-6 adds a second field instead of
# trimming the first. RED AT HEAD: one card, and `_kind M1 gm` RAISES because
# today's apply dropped `gm` out of `params` altogether.
check {D3 the SAVE side is blind to the display key: _cards_for still emits one card per params row including the two the sheet no longer draws, _claims still claims the instance, and _kind answers for a hidden parameter instead of raising} \
  [list [ol_ans ::op_annot::_cards_for M1 {}] \
        [ol_ans ::op_annot::_claims M1] \
        [ol_ans ::op_annot::_kind M1 gm] \
        [ol_ans ::op_annot::_kind M1 cgg]] \
  [list $D_CARDS3 1 1 1]

# ---------------------------------------------------------------------------
# D4 — RED (c), RULING DD-9: A DERIVED ROW READS THE RUN, NOT THE SHEET.
# `op_annot::text` evaluates its `vars` dict over `params` and DISPLAYS over
# the narrowed key, so a derived row keeps working when its operand is merely
# hidden. Both of the brief's named rows are here: `gm/id` needs `gm`, `ft`
# needs `gm` AND `cgg`, and neither operand is drawn.
# RED AT HEAD: both values are EMPTY — issue 1289's exact failure, reproduced
# at HEAD through `params` because today's apply removes the operand from the
# only list there is.
check {D4 DD-9 a derived row whose operand is in `params` but not in the display key STILL CARRIES A VALUE — gm/id and ft both compute while neither gm nor cgg is drawn} \
  [list [ol_rowval $D2_TXT gm/id] [ol_rowval $D2_TXT ft] \
        [ol_rowval $D2_TXT gm] [ol_rowval $D2_TXT cgg] \
        [ol_rowval $D2_TXT id]] \
  {10 1.592G NOROW NOROW 10u}

# ---------------------------------------------------------------------------
# D5 — RED (d): THE SUBSET IS ATTACKED, NOT ASSERTED.
# The row computes the membership itself; it does not read a comment claiming
# it. RED AT HEAD (there is no `shown` key at all) AND RED against item
# B2a-2's wholesale copy of the annotation list into `shown`.
#
# ⚠ THE ATTACK VECTOR THIS ROW WAS BUILT ON HAS SINCE BEEN CLOSED, BY ITEM B2c
# (issue 1288), AND THE GOLDEN MOVED WITH IT. When this row was written,
# `set_list class mos annotation {{A id 0} {A gm 1}}` returned 1 with ZERO
# reports and `get_list` handed BOTH rows back, so a `shown` built by copying
# the annotation list wholesale could carry a triple the union's label-dedup
# had kept OUT of `params` — and `op_annot::_kind` raises on exactly that.
# Item B2c gave `set_list` the same duplicate-label rule its own file parser
# always had: the later triple replaces the earlier one IN PLACE and the user
# is told once (rows E1-E4). So the store now answers {{A gm 1}} where it used
# to answer {{A id 0} {A gm 1}}, and `params`/`shown` follow it.
# ⚠ THE ROW IS KEPT, NOT DELETED, AND ITS INPUT IS UNCHANGED. It still fences
# `_show_set` against a re-introduced wholesale copy, and its FIRST term is now
# also the display path's own witness that both doors reduce — disable
# `_dup_index` and this row reds along with E1-E4.
#
# ⚠ AND THE `params` GOLDEN MOVED AGAIN WITH ITEM B2e, FOR RULING DD-4's SAKE.
# DD-13's declaration key fixes the SEED, but on its own it leaves B5's other
# measured harm alive: after two broad Deletes the union of two OWNED lists
# still has no row for the deleted parameter, so `_cards_for` still stops
# emitting its `.save` card and the simulator still stops computing it — which
# is precisely the outcome DD-4 exists to forbid, and whose price DD-4 itself
# states ("a user who deletes a row to make the deck smaller does not get a
# smaller deck"). So `apply`'s union takes a THIRD input, the type's own
# DECLARATION, appended LAST — last, because `_show_set` filters the union in
# union order and a declaration placed first would freeze the drawn order,
# which is what DD-13 rejected option (b) for. Here the user owns both lists,
# so the declaration's `id` and `gm` rows re-enter `params` behind them. The
# row's other six terms are UNCHANGED: `shown` is still the annotation half,
# the subset still holds, and the draw still does not raise.
# RED BEFORE B2e on the `params` term and on that term alone.
ol_ans ::op_annot::register nmos $D_BASE
ol_reset
ol_ans ::op_param_lists::set_list class mos annotation {{A id 0} {A gm 1}}
ol_ans ::op_param_lists::set_list class mos summary    {{cgg cgg 1}}
set D5_DUP [ol_ans ::op_param_lists::get_list class mos annotation]
set D5_RET [ol_ans ::op_param_lists::apply nmos]
set D5_P   [ol_dkey nmos params]
set D5_S   [ol_dkey nmos shown]
set D5_SUB 1
if {[catch {
  foreach _t $D5_S { if {[lsearch -exact $D5_P $_t] < 0} { set D5_SUB 0 } }
} _e]} { set D5_SUB "RAISED:$_e" }
set D5_TXT [ol_ans ::op_annot::text M1]
check {D5 THE SUBSET HOLDS BY CONSTRUCTION under issue 1288's live duplicate-label door: every `shown` triple is literally an element of `params`, the second duplicate is deduped out of both, and the draw does not raise} \
  [list $D5_DUP $D5_RET $D5_P $D5_S $D5_SUB \
        [ol_rc ::op_annot::text M1] [ol_rowlabels $D5_TXT]] \
  [list {{A gm 1}} nmos {{A gm 1} {cgg cgg 1} {id id 0} {gm gm 1}} {{A gm 1}} 1 \
        0 {A gm/id ft}]

# ---------------------------------------------------------------------------
# D6 — RED (e): A MALFORMED DISPLAY KEY DRAWS THE `params` ROWS AND NEVER
# RAISES. `op_annot::text` runs PER INSTANCE PER REDRAW from C
# (actions.c:2085-2090). That call IS already `catch`-wrapped, so a raise is
# not literally a black schematic — MEASURED, it is worse in one way: the
# instance's WHOLE annotation block silently becomes empty, and because
# actions.c:1764 -> annot_instance_annotated() -> annot_block_has_value() reads
# the rendered block, the declutter then switches OFF for that instance too,
# with no message anywhere.
# ⚠ GREEN VACUOUSLY AT HEAD — no display key is read, so nothing can be
# malformed. This row is red against B2a-2's presence-only guard, and against
# any guard that checks only the OUTER list.
set D_OB "\x7b"      ;# a literal open brace, K17's trick (test_op_annot.tcl:2586)
set _d $D_BASE ; dict set _d shown "${D_OB}broken"
ol_ans ::op_annot::register nmos $_d
set D6_RC1  [ol_rc ::op_annot::text M1]
set D6_TXT1 [ol_ans ::op_annot::text M1]
## the NESTED break: `llength` is 2 and only the `lindex` of row 2 raises
set _d $D_BASE ; dict set _d shown {{id id 0} {d "x}}
ol_ans ::op_annot::register nmos $_d
set D6_LEN  [ol_ans ::llength [ol_dkey nmos shown]]
set D6_RC2  [ol_rc ::op_annot::text M1]
set D6_TXT2 [ol_ans ::op_annot::text M1]
check {D6 a MALFORMED display key is treated as ABSENT and the params rows draw: BOTH measured shapes — the outer unmatched brace AND the nested one whose llength is 2 and which raises only at the lindex of its second row} \
  [list $D6_RC1 $D6_TXT1 $D6_LEN $D6_RC2 $D6_TXT2] \
  [list 0 $D_ALL5 2 0 $D_ALL5]

# ---------------------------------------------------------------------------
# D7 — THE FENCE ON THE OTHER DOOR. A malformed `params` STILL raises, with or
# without a well-formed display key beside it. test_op_annot's K17 (:2586-2599)
# golds that raise from the other suite; a fallback written as a blanket catch
# around the row build would swallow it, close issue 0447 by accident, and move
# a count this item's acceptance pins at 485/492. GREEN BEFORE THE CHANGE.
set _d $D_BASE ; dict set _d params "{id id 0} ${D_OB}broken"
ol_ans ::op_annot::register nmos $_d
set D7_A [ol_ans ::op_annot::text M1]
dict set _d shown {{id id 0}}
ol_ans ::op_annot::register nmos $_d
set D7_B [ol_ans ::op_annot::text M1]
check {D7 FENCE issue 0447's existing raise door SURVIVES: a malformed `params` still raises at draw time, both with no display key and with a WELL-FORMED one present — the fallback must not become a blanket catch} \
  [list $D7_A $D7_B] \
  [list {RAISED:unmatched open brace in list} {RAISED:unmatched open brace in list}]

# ---------------------------------------------------------------------------
# D8 — apply's OWNERSHIP GUARD, AND ITS TWO PASSES.
# HEAD's guard is `owns class $c annotation` ALONE, so a user who owns only a
# SUMMARY list gets nothing written: the deck never saves her parameters and
# every summary row renders permanently blank (invariant I3) with no report —
# the precise failure DD-4 exists to prevent. Under the union the guard must be
# `annotation OR summary`, and the cost is DD-4's stated one, a slightly larger
# raw: the SHEET here is byte-identical to D1's.
# The pmos leg is the two-pass fence. `_save_set` reads the PDK seed through
# ::op_annot::descriptor and the second pass rewrites exactly those
# descriptors, so a single loop would hand pmos the `params` apply had just
# rewritten for nmos.
# RED AT HEAD: apply returns {} and writes nothing at all.
ol_ans ::op_annot::register nmos $D_BASE
ol_ans ::op_annot::register pmos $D_BASE
ol_reset
ol_ans ::op_param_lists::set_list class mos summary {{vth vth 2}}
set D8_RET [ol_ans ::op_param_lists::apply nmos pmos]
set D8_TXT [ol_ans ::op_annot::text M1]
check {D8 with ONLY a summary list owned, apply still writes both fields: `params` GAINS the summary row so the deck saves it, `shown` is the PDK seed unchanged, the sheet is BYTE-IDENTICAL to D1's, and pmos gets the seed too rather than the list nmos was just given} \
  [list $D8_RET [ol_dkey nmos params] [ol_dkey nmos shown] [ol_dkey pmos shown] \
        [expr {$D8_TXT eq $D_ALL5 ? 1 : 0}] \
        [ol_ans ::op_annot::_cards_for M1 {}]] \
  [list {nmos pmos} {{id id 0} {gm gm 1} {cgg cgg 1} {vth vth 2}} \
        {{id id 0} {gm gm 1} {cgg cgg 1}} {{id id 0} {gm gm 1} {cgg cgg 1}} \
        1 $D_CARDS4]

# ---------------------------------------------------------------------------
# D9 — DD-9's BINDING CONSTRAINT, STRUCTURALLY: `op_annot::text` may gain NO
# new `xschem` call and NO new raise site (issue 0447). It is a draw-time proc
# and 1289's own acceptance says so. MEASURED at HEAD: the comment-stripped
# body carries exactly ONE `xschem ` literal (the pinexpr `xschem translate` at
# :1775, already inside a catch) and ZERO `return -code`.
# ⚠ AT HEAD THE DISPLAY-HELPER GLOB MATCHES NOTHING, so its two legs are
# vacuously 0 and the live legs are `text`'s. They arm the moment the helper
# exists — which is the point of a fence. GREEN BEFORE THE CHANGE.
set D9_TBODY [ol_body ::op_annot::text]
set D9_DBODY {}
foreach _p [lsort [info procs ::op_annot::_display*]] { append D9_DBODY [ol_body $_p] "\n" }
check {D9 FENCE the draw-time proc gains no `xschem` call and no raise site: op_annot::text's comment-stripped body still carries exactly ONE `xschem ` literal and ZERO `return -code`, and the display helper adds neither} \
  [list [ol_count $D9_TBODY {xschem }] [ol_count $D9_TBODY {return -code}] \
        [ol_count $D9_DBODY {xschem }] [ol_count $D9_DBODY {return -code}]] \
  {1 0 0 0}

# ---------------------------------------------------------------------------
# D10 — PRESENT-AND-EMPTY IS NOT ABSENT. *** STATUS E: THE USER HAS NOT RULED
# ON THIS. *** Only an ABSENT key falls back to `params`; a key that is present
# and EMPTY draws no params rows at all. The default falls this way because the
# alternative makes item B5's Delete of the LAST row a silent no-op, which is
# the invisible-Delete failure DD-6 exists to prevent.
# THE QUESTION FOR THE USER, recorded as rule debt `1285_empty_display_key`:
# when a user deletes EVERY row from a device's annotation list, that device's
# whole OP block disappears from the sheet — and because actions.c:1764 reads
# the rendered block, the device also drops OUT of the declutter, so the texts
# the declutter was hiding come back. Is that what "delete them all" should do?
# Note the effect is NOT uniform: a descriptor that also carries `derived` or
# `pinexpr` rows still draws a block, which is the second half of this row.
# RED AT HEAD (no key is read, so both descriptors draw their full block).
set _d $D_NODER ; dict set _d shown {}
ol_ans ::op_annot::register nmos $_d
set D10_A [ol_ans ::op_annot::text M1]
set _d $D_BASE ; dict set _d shown {}
ol_ans ::op_annot::register nmos $_d
set D10_B [ol_ans ::op_annot::text M1]
check {D10 a display key PRESENT AND EMPTY is not the same as ABSENT: with no derived rows the instance draws NO BLOCK AT ALL, and with derived rows it still draws those — only an absent key falls back to `params`} \
  [list $D10_A $D10_B [ol_rowlabels $D10_B]] \
  [list {} "gm/id = 10\nft    = 1.592G\n" {gm/id ft}]

## leave the registry as section D found it for anything appended after it
ol_ans ::op_annot::register nmos $D_BASE
ol_ans ::op_annot::register pmos $D_BASE
ol_reset

# ============================================================================
# SECTION N — THE DECLARATION KEY (item B2e: issues 1312 and 1292, DD-13)
# ============================================================================
# THREE FIELDS, BECAUSE `seed` IS A THIRD READER OF `params` WITH A THIRD
# MEANING. Ruling DD-13 (DECISIONS.md), taken after item B5 measured it:
#
#   the DECLARATION key `declared`  what the PDK declared  written by
#                                   `op_annot::register` AND BY NOTHING ELSE
#   `params`                        what the run computes  written by `apply`
#   the DISPLAY key `shown`         what the sheet draws   written by `apply`
#
# `op_param_lists::_params` — and therefore `seed`, `effective` and every
# fall-through built on them — reads the DECLARATION. At HEAD it reads
# `params`, which is the field `apply` overwrites, so after the first apply the
# "PDK seed" is whatever the last apply computed.
#
# ⚠ THE KEY IS SPELLED `declared`. DD-13's table names the field by its MEANING
# and not by a string; this suite picks the spelling so the rows below can be
# exact, and states the choice here rather than leaving it implicit. It is not
# `pdk_params`: a user's own rc register declares too (invariant I5), and a key
# naming the PDK would make her registration read as a PDK's.
#
# ============================================================================
# WHAT B5 MEASURED, AND WHAT THESE ROWS REPRODUCE
# ============================================================================
# Item B5 built the button column, went green on every tier, and refused to
# ship because its own measurement showed the wired Delete violating ruling
# DD-4. Reproduced verbatim on this tree at ee61aa4a:
#
#   PARAMS0 = {id ids 0} {gm gm 1} {gds gds 1}
#     delete gm from the ANNOTATION list, BROAD scope   -> apply
#   PARAMS1 = {id ids 0} {gds gds 1} {gm gm 1}
#     delete gm from the SUMMARY list, BROAD scope      -> apply
#   PARAMS2 = SEED2 = SIBPARAMS2 = {id ids 0} {gds gds 1}
#   ADDBACK = REFUSED
#
# and, measured through the real `op_annot::_cards_for` on a real loaded
# instance, the half that makes it a DD-4 violation rather than a cosmetic one:
#   CARDS_BEFORE = {.save m1[ids]} {.save m1[gm]} {.save m1[gds]}
#   CARDS_AFTER  = {.save m1[ids]} {.save m1[gds]}
# Under measured simulator rule R1 the parameter is then not in the raw at all.
# DD-4's whole content is that Delete changes what is DRAWN and never what the
# simulator computes.
#
# ⚠ AND THE ORDER HALF: reordering the ANNOTATION list silently reorders what
# the SUMMARY list answers, because the summary is UNOWNED and falls through to
# a seed `apply` has overwritten. Row N4.
#
# ============================================================================
# WHICH ROWS ARE RED BEFORE THE FIX, AND WHICH ARE NOT — SAID OUT LOUD
# ============================================================================
# MEASURED at ee61aa4a against src/xschem as built 2026-09-04 05:16:
#   RED    N1 N2 N3 N4 N6 N8 N9a N9b N10 N11 N12.
#   GREEN  N0 N5 N7 N9c, and every one of them is a CONTROL OR A FENCE that
#          proves nothing about the fix on its own:
#            N0  the fixture is live (without it every row could pass by
#                drawing nothing).
#            N5  N applies are already a fixed point at HEAD; the row exists so
#                the declaration cannot introduce a ratchet.
#            N7  the 1292 restore must reach ONLY what apply itself wrote. At
#                HEAD nothing restores anything, so the row is vacuously green;
#                it is red against an over-broad restore driven off `classmap`
#                instead of the session record.
#            N9c a descriptor that never met the stamp (set into
#                ::op_annot::desc directly) must keep answering out of
#                `params`. Green at HEAD by definition — it is the row that
#                says the ABSENT-key fallback is really there afterwards.
#
# ⚠ BOTH DEFECTS ARE LATENT UNTIL ITEM B5 WIRES THE BUTTONS. `apply` has no
# functional caller anywhere in src/ or any PDK tree today, so a green suite
# proves nothing by itself and the RED-BEFORE state above is the whole of the
# evidence. That is also why B2e has NO PIXELS: there is no surface a human can
# look at, and no `look` debt is filed for it.
#
# ============================================================================
# THE FIXTURE
# ============================================================================
# Section D's loaded M1 is reused (an `nmos` instance of
# xschem_library/devices/nmos.sym), with a descriptor whose params are B5's own
# three triples — IHP's distinctive `{id ids 0}`, LABEL != PARAM, so a store
# that carried only the name could not pass. The raw is built from
# `op_annot::vector`, never from hand-typed names (invariant I1).
# ⚠ THE FIXTURE REGISTERS FROM A FRESH LITERAL DICT EVERY TIME. That is the
# shipped shape (all four shipped register sites pass a literal with `params`
# and no declaration key), and it is what makes each row's starting state
# independent of the row before it.

## ---------------------------------------------------------------------------
## B5's OWN EDITING MODEL, REDUCED TO THE STORE
## ---------------------------------------------------------------------------
## `rdw::_index_of`, `rdw::_find_triple` (B5's preserved patch, :360) and the
## delete/add arms of `rdw::_edit` (:418), with the Tk stripped out — COPIED IN
## SHAPE rather than paraphrased, because the brief requires 1312's red to be
## B5's own measurement reproduced and not a description of it. Every call here
## is BROAD scope, which is what B5's two Deletes were, and each is followed by
## the bare `apply` of `rdw::_apply_now`.
proc ol_triple_in {lst param} {
  if {[catch {llength $lst}]} { return BADLIST }
  foreach t $lst {
    if {[catch {lindex $t 1} p]} { return BADLIST }
    if {$p eq $param} { return $t }
  }
  return {}
}
proc ol_index_of {lst param} {
  if {[catch {llength $lst} n]} { return -1 }
  for {set i 0} {$i < $n} {incr i} {
    if {[catch {lindex [lindex $lst $i] 1} p]} { return -1 }
    if {$p eq $param} { return $i }
  }
  return -1
}
## Add consults the two effective lists and THEN the seed, and refuses when all
## three are silent — ruling D-4: it will not guess a raw-name shape.
## ⚠ AND THAT IS STILL THE WHOLE OF THE MODEL THIS COPY REDUCES, AFTER ISSUE
## 1372.  The shipped `rdw::_find_triple` grew a FOURTH lookup: when all three
## declared sources are silent it may read the kind off the vector name THIS
## RUN published (`rdw::_run_triple` -> `ase::op_vector_for` ->
## `op_annot::_kind_of_vector`).  It is reached only through an optional
## `devpath` argument that this copy passes none of, and there is no raw loaded
## here in any case, so every row below measures exactly the three declared
## lookups it always did.  The mint is fenced where it lives, in section BT of
## tests/headless/test_rdw_window_1245.tcl (rows BT18, BT33, BT34, BT35, BT36).
## It is still not a GUESS: an unmeasurable shape is still refused by name.
proc ol_find_triple {cls param} {
  foreach ln {annotation summary} {
    set t [ol_triple_in [ol_ans ::op_param_lists::effective $cls $ln] $param]
    if {$t ne {} && $t ne {BADLIST}} { return $t }
  }
  set t [ol_triple_in [ol_ans ::op_param_lists::seed $cls] $param]
  if {$t eq {BADLIST}} { return {} }
  return $t
}
proc ol_del_broad {cls listname param} {
  set base [ol_ans ::op_param_lists::effective $cls $listname]
  set i [ol_index_of $base $param]
  if {$i < 0} { return {refused-notinlist} }
  if {[catch {llength $base} n]} { return {refused-badlist} }
  if {$n <= 1} { return {refused-lastrow} }
  set r [ol_ans ::op_param_lists::set_list class $cls $listname [lreplace $base $i $i]]
  if {$r ne {1}} { return {refused-store} }
  ol_ans ::op_param_lists::apply
  return ok
}
proc ol_add_broad {cls listname param} {
  set base [ol_ans ::op_param_lists::effective $cls $listname]
  if {[ol_index_of $base $param] >= 0} { return {refused-already} }
  set t [ol_find_triple $cls $param]
  if {$t eq {}} { return {refused-nodeclaration} }
  set r [ol_ans ::op_param_lists::set_list class $cls $listname [linsert $base end $t]]
  if {$r ne {1}} { return {refused-store} }
  ol_ans ::op_param_lists::apply
  return ok
}
## A line that WRITES a dict key: non-comment, carrying a dict-writing command
## AND the key's name. Counted this way rather than as a body substring,
## because a helper NAMED after the key would satisfy a bare
## `string first declared` and prove nothing at all.
proc ol_dictset_lines {text key} {
  set n 0
  foreach l [split $text "\n"] {
    if {[regexp {^\s*#} $l]} continue
    if {![regexp {dict\s+(set|replace|update|lappend|append|incr)} $l]} continue
    if {[string first $key $l] < 0} continue
    incr n
  }
  return $n
}

set OL_ANNOT [file join $repo src op_annot.tcl]
set N_PDK    {{id ids 0} {gm gm 1} {gds gds 1}}
set N_D      [list devpath {@m.@path@name} params $N_PDK]
set N_CARDS3 {{.save m1[ids]} {.save m1[gm]} {.save m1[gds]}}
## After the two broad Deletes the union's ORDER changes and the `.save` cards
## follow it: the declaration re-enters the union LAST, because DD-13 rejected
## freezing the drawn order and a declaration placed FIRST would freeze it.
set N_PARAMS2 {{id ids 0} {gds gds 1} {gm gm 1}}
set N_CARDS2  {{.save m1[ids]} {.save m1[gds]} {.save m1[gm]}}

proc ol_nfixture {} {
  global N_D
  ol_reset
  ol_ans ::op_annot::register nmos $N_D
  ol_ans ::op_annot::register pmos $N_D
  return {}
}

ol_nfixture
set N_RAW [file join $scratch b2en.raw]
set N_NAMES {}
foreach _p {ids gm gds} { lappend N_NAMES [ol_ans ::op_annot::vector M1 $_p] }
set _fp [open $N_RAW w]
puts -nonewline $_fp "Title: b2en\nDate: Mon Jan 1 00:00:00 2026\n"
puts -nonewline $_fp "Plotname: Operating Point\nFlags: real\n"
puts -nonewline $_fp "No. Variables: [llength $N_NAMES]\nNo. Points: 1\nVariables:\n"
set _i 0
foreach _n $N_NAMES { puts -nonewline $_fp "\t$_i\t$_n\tnotype\n" ; incr _i }
## ids = 10u, gm = 100u, gds = 1u
puts -nonewline $_fp "Values:\n0\t1e-05\n\t1e-04\n\t1e-06\n"
close $_fp
set N_ANN [catch {xschem annotate_op $N_RAW}]
## The mint is `%-<w>s = %s` with w the widest LABEL — 3 here, for `gds`.
set N_ALL3   "id  = 10u\ngm  = 100u\ngds = 1u\n"
set N_NARROW "id = 10u\n"

# ---------------------------------------------------------------------------
# N0 — CONTROL. GREEN BEFORE AND AFTER, and it earns its place: without it
# every row below could pass by drawing nothing at all.
check {N0 CONTROL the section-N fixture is live: M1 is an nmos the registry claims, the descriptor carries B5's three triples, the OP raw annotated, all three rows draw with values, and _cards_for emits one .save card per row} \
  [list $N_ANN [ol_ans ::op_annot::type M1] [ol_ans ::op_annot::_claims M1] \
        [ol_dkey nmos params] [ol_ans ::op_annot::text M1] \
        [ol_ans ::op_annot::_cards_for M1 {}]] \
  [list 0 nmos 1 $N_PDK $N_ALL3 $N_CARDS3]

# ---------------------------------------------------------------------------
# N1 — RED. B5's A5 TRANSCRIPT, THE DECLARATION HALF.
# Two broad-scope Deletes, annotation then summary, each through B5's own edit
# arm and each followed by its bare apply. Afterwards the PDK's declaration is
# STILL what the PDK registered — on the edited type AND on its sibling — and
# `seed` still answers it.
# RED AT HEAD: `declared` does not exist (NOKEY twice) and `seed mos` answers
# {{id ids 0} {gds gds 1}} — B5's PARAMS2/SEED2/SIBPARAMS2, byte for byte.
# ⚠ THE FIRST DELETE'S `params` LEG IS GREEN IN BOTH STATES and is kept for
# that reason: it says the two states agree up to the second Delete, so the
# failure the row reports is the second one and not a drifted fixture.
ol_nfixture
set N1_D1 [ol_del_broad mos annotation gm]
set N1_P1 [ol_dkey nmos params]
set N1_D2 [ol_del_broad mos summary gm]
check {N1 after TWO broad Deletes — annotation then summary, B5's own A5 sequence — the PDK's declaration is untouched on both types of the class and `seed mos` still answers it} \
  [list $N1_D1 $N1_D2 $N1_P1 \
        [ol_dkey nmos declared] [ol_dkey pmos declared] \
        [ol_ans ::op_param_lists::seed mos]] \
  [list ok ok $N_PARAMS2 $N_PDK $N_PDK $N_PDK]

# ---------------------------------------------------------------------------
# N2 — RED. THE SIMULATOR HALF, WHICH IS RULING DD-4 IN ONE ROW.
# "Delete removes a parameter from what is DRAWN. It never changes what the
# simulator is asked to save." So after the same two Deletes the deck is
# UNCHANGED — `_cards_for` still emits the card — while the sheet is
# decluttered: `shown` no longer carries the row.
# RED AT HEAD: the card is gone (B5's CARDS_AFTER) and `params` has lost the
# triple, so under measured rule R1 the parameter is not in the raw at all.
check {N2 RULING DD-4 the deck is UNCHANGED by a Delete: _cards_for still emits the .save card for the deleted parameter and `params` still carries its triple, while `shown` does not} \
  [list [ol_ans ::op_annot::_cards_for M1 {}] \
        [ol_triple_in [ol_dkey nmos params] gm] \
        [ol_triple_in [ol_dkey nmos shown] gm]] \
  [list $N_CARDS2 {gm gm 1} {}]

# ---------------------------------------------------------------------------
# N3 — RED. ADD CAN PUT IT BACK.
# B5's `_find_triple` consults effective-annotation, effective-summary and then
# the seed. After the two Deletes the first two are silent by design — that is
# what the user asked for — so the seed is the only source left, and with the
# seed reading the declaration it has one.
# RED AT HEAD: all three are silent and Add REFUSES, which is B5's ADDBACK.
check {N3 ADD CAN PUT IT BACK: after the two Deletes neither effective list declares the parameter, the SEED still does, and B5's add arm succeeds instead of refusing} \
  [list [ol_triple_in [ol_ans ::op_param_lists::effective mos annotation] gm] \
        [ol_triple_in [ol_ans ::op_param_lists::effective mos summary] gm] \
        [ol_find_triple mos gm] \
        [ol_add_broad mos annotation gm]] \
  [list {} {} {gm gm 1} ok]

# ---------------------------------------------------------------------------
# N4 — RED. 1312's ORDER HALF: A REORDER MUST NOT LEAK INTO THE LIST NOBODY
# OWNS. The user owns the ANNOTATION list only and merely reorders it. The
# SUMMARY list is unowned, so it falls through to the seed — and the seed must
# still be the PDK's ORDER, not the order the user just chose for a different
# list.
# ⚠ AND THE REORDER MUST STILL REACH THE DRAWN ORDER. `shown` follows the
# annotation list, which is what B5's Up/Down exist to change and is why
# DD-13 rejected option (b), "refuse to overwrite `params` when only the ORDER
# differs". That leg is green in both states and is here to fence the fix
# against over-correcting into (b).
# RED AT HEAD: `effective mos summary` and `seed mos` both answer the user's
# order, exactly as B5 measured (seed1 = effsum1 = {{gm gm 1} {id ids 0} {gds gds 1}}).
ol_nfixture
ol_ans ::op_param_lists::set_list class mos annotation {{gm gm 1} {id ids 0} {gds gds 1}}
set N4_RET [ol_ans ::op_param_lists::apply]
check {N4 reordering the ANNOTATION list does not reorder the UNOWNED summary list: `owns` still answers 0 for it, `effective` and `seed` still answer the PDK's own order, and the drawn list still follows the user's} \
  [list [lsort $N4_RET] \
        [ol_ans ::op_param_lists::owns class mos summary] \
        [ol_ans ::op_param_lists::effective mos summary] \
        [ol_ans ::op_param_lists::seed mos] \
        [ol_dkey nmos shown]] \
  [list {nmos pmos} 0 $N_PDK $N_PDK {{gm gm 1} {id ids 0} {gds gds 1}}]

# ---------------------------------------------------------------------------
# N5 — FENCE, AND IT IS GREEN BEFORE THE CHANGE. SAID OUT LOUD: no landed row
# asserts that `apply` is idempotent (item B2a-2's A7 went back with its item),
# so this row proves nothing about 1312. It exists so that the third field
# cannot introduce a RATCHET — three consecutive applies must leave all three
# keys byte-identical.
ol_nfixture
ol_ans ::op_param_lists::set_list class mos annotation {{id ids 0}}
ol_ans ::op_param_lists::apply
set N5_P1 [ol_dkey nmos params]
set N5_S1 [ol_dkey nmos shown]
set N5_D1 [ol_dkey nmos declared]
ol_ans ::op_param_lists::apply
ol_ans ::op_param_lists::apply
check {N5 FENCE (GREEN BEFORE) three consecutive applies are a fixed point: `params`, `shown` and the declaration are byte-identical after the third as after the first} \
  [list [expr {[ol_dkey nmos params] eq $N5_P1 ? 1 : 0}] \
        [expr {[ol_dkey nmos shown] eq $N5_S1 ? 1 : 0}] \
        [expr {[ol_dkey nmos declared] eq $N5_D1 ? 1 : 0}] \
        $N5_P1 $N5_S1] \
  [list 1 1 1 $N_PDK {{id ids 0}}]

# ---------------------------------------------------------------------------
# N6 — RED. ISSUE 1292: NOTHING EVER UN-NARROWS THE SHEET.
# `apply` is the only writer of `shown` and no verb removes it, so
# `op_param_lists::reset` followed by `apply` — which is exactly what item B5's
# Reset/Defaults button is built on — leaves the sheet narrowed for the rest of
# the session. `_apply_owns` `continue`s an unowned class by design, so the
# second apply writes nothing and returns nothing.
# RED AT HEAD, every measured leg: apply returns {}, `shown` is STILL the
# narrowed list, ::op_annot::gen does not move (invariant I5 failing silently),
# and the instance still draws one row where the descriptor declares three.
ol_nfixture
ol_ans ::op_param_lists::set_list class mos annotation {{id ids 0}}
ol_ans ::op_param_lists::apply
set N6_S1 [ol_dkey nmos shown]
ol_ans ::op_param_lists::reset
set N6_G1 $::op_annot::gen
set N6_RET [ol_ans ::op_param_lists::apply]
check {N6 ISSUE 1292 reset + apply UN-NARROWS the sheet: the display key is gone from both types, `params` is back to what the PDK declared, apply names the types it restored, ::op_annot::gen MOVES so the change reaches the screen on redraw, and the instance draws every row again} \
  [list $N6_S1 [lsort $N6_RET] \
        [ol_dkey nmos shown] [ol_dkey pmos shown] [ol_dkey nmos params] \
        [expr {$::op_annot::gen > $N6_G1 ? 1 : 0}] \
        [ol_ans ::op_annot::text M1]] \
  [list {{id ids 0}} {nmos pmos} NOKEY NOKEY $N_PDK 1 $N_ALL3]

# ---------------------------------------------------------------------------
# N7 — FENCE AGAINST AN OVER-BROAD RESTORE. GREEN BEFORE THE CHANGE, because
# at HEAD nothing restores anything at all; it is red against a restore driven
# off `classmap` instead of off what `apply` itself actually wrote.
# Issue 1292 §4 option 1 asks for the distinction in so many words — "removing
# a key THIS FILE wrote is not the same as rewriting a PDK's dict" — and this
# row is that distinction made checkable instead of stated:
#   (a) a class the user never owned and apply never wrote is byte-identical;
#   (b) a `shown` and a `params` written by SOMEONE ELSE between the apply and
#       the reset are left exactly as that someone left them.
ol_nfixture
set N7_NPN0 [ol_ans ::op_annot::descriptor vertical_npn]
ol_ans ::op_param_lists::set_list class mos annotation {{id ids 0}}
ol_ans ::op_param_lists::apply
## someone other than apply writes nmos now: a PDK re-registering, or the
## user's own rc under invariant I5. Both keys apply wrote are replaced.
ol_ans ::op_annot::register nmos \
  [list devpath {@m.@path@name} params {{zz zz 0}} shown {{gm gm 1}}]
ol_ans ::op_param_lists::reset
ol_ans ::op_param_lists::apply
check {N7 FENCE (GREEN BEFORE) the restore reaches ONLY what apply itself wrote: an unowned class apply never touched is byte-identical, and a `params`/`shown` pair written by someone else after the apply is left alone} \
  [list [expr {[ol_ans ::op_annot::descriptor vertical_npn] eq $N7_NPN0 ? 1 : 0}] \
        [ol_dkey nmos params] [ol_dkey nmos shown]] \
  [list 1 {{zz zz 0}} {{gm gm 1}}]

# ---------------------------------------------------------------------------
# N8 — RED. THE FIELD SWAP, PROVED RATHER THAN ASSERTED.
# At HEAD `_params` reads `dict get $d params` (op_param_lists.tcl:705) and
# `apply` writes `dict set d params` (:1433) — ONE field. Poking `params`
# alone, through the recovery round-trip all three PDK files document, makes
# `seed mos` answer the poke on the very next call. Afterwards the seed reads
# the DECLARATION and is blind to it.
# RED AT HEAD: the declaration does not exist before or after the poke, and
# `seed mos` answers {{zz zz 0}}.
ol_nfixture
set N8_DECL0 [ol_dkey nmos declared]
set _d [ol_ans ::op_annot::descriptor nmos]
dict set _d params {{zz zz 0}}
ol_ans ::op_annot::register nmos $_d
check {N8 `seed` no longer reads the field `apply` owns: poking `params` alone through the documented round-trip changes what the run computes and leaves the declaration — and therefore the seed — exactly where the PDK put it} \
  [list $N8_DECL0 [ol_dkey nmos params] [ol_dkey nmos declared] \
        [ol_ans ::op_param_lists::seed mos]] \
  [list $N_PDK {{zz zz 0}} $N_PDK $N_PDK]

# ---------------------------------------------------------------------------
# N9a — RED. BACKWARD COMPATIBILITY, THE SHIPPED SHAPE.
# Every shipped register site passes a literal dict with `params` and NO
# declaration key. Such a descriptor must behave EXACTLY as it does today, so
# the declaration is stamped from `params` at registration and every shipped
# descriptor answers the same bytes it answers now. Read from the snapshot
# taken beside row S1, before this suite registered anything of its own.
# RED AT HEAD: there is no third key, so all three pairs answer 0. The seed and
# effective legs are GREEN in both states — they are what "exactly as today"
# means, and a fix that moved them would be the regression this row guards.
check {N9a BACKWARD COMPATIBILITY the shipped shape: every type the shipped PDK registers carries a declaration equal to its own `params`, and `seed`/`effective` answer exactly what they answer today} \
  [list $N_SHIPTYPES $N_SHIPPAIRS $N_SHIPNMOS $N_SHIPPMOS $N_SHIPNPN \
        $N_SHIPSEED $N_SHIPEFF] \
  [list {nmos pmos vertical_npn} {1 1 1} $OL_MOS6 $OL_MOS6 $OL_NPN6 \
        $OL_MOS6 $OL_MOS6]

# ---------------------------------------------------------------------------
# N9b — RED. BACKWARD COMPATIBILITY, A USER'S OWN BARE REGISTER IN HER RC.
# Invariant I5: a user's `op_annot::register` in her own rc overrides the
# PDK's and takes effect with no restart. Her list IS a declaration — that is
# why the key is not called `pdk_params` — so the seed answers it immediately.
# RED AT HEAD on the declaration leg only; the seed leg is green because at
# HEAD the seed reads `params`, which is the very coupling 1312 is about.
ol_nfixture
ol_ans ::op_annot::register nmos [list devpath {@m.@path@name} params {{MINE mine 1}}]
check {N9b BACKWARD COMPATIBILITY invariant I5: a user's own bare op_annot::register declares, and `seed` answers her list on the next call with no restart} \
  [list [ol_dkey nmos declared] [ol_ans ::op_param_lists::seed mos] \
        [ol_ans ::op_param_lists::effective mos annotation]] \
  [list {{MINE mine 1}} {{MINE mine 1}} {{MINE mine 1}}]

# ---------------------------------------------------------------------------
# N9c — FENCE, GREEN BEFORE AND AFTER. THE DESCRIPTOR THAT NEVER MET THE STAMP.
# `op_annot::register` is the stamp's only site, so a descriptor that reached
# ::op_annot::desc some other way carries no declaration — and must still be
# read out of `params`, exactly as today. This is the ABSENT-key fallback the
# brief makes a hard requirement, and it is the row that says the fallback is
# really there rather than assumed.
ol_nfixture
set ::op_annot::desc(zzlegacy) {params {{q q 0}}}
ol_ans ::op_param_lists::set_class zzlegacy zzleg
check {N9c FENCE (GREEN BEFORE) a descriptor that never passed through op_annot::register carries no declaration and is still read out of `params`, by `_params` and by `seed` alike} \
  [list [ol_dkey zzlegacy declared] \
        [ol_ans ::op_param_lists::_params zzlegacy] \
        [ol_ans ::op_param_lists::seed zzleg]] \
  [list NOKEY {{q q 0}} {{q q 0}}]
catch {unset ::op_annot::desc(zzlegacy)}

# ---------------------------------------------------------------------------
# N10 — RED. *** STATUS E: THE USER HAS NOT RULED ON THIS. ***
# The declaration is PRESERVED IF PRESENT — that single rule is what makes
# `apply` structurally incapable of destroying it, because `apply` round-trips
# the dict it read. Its consequence, which DD-13 does not mention: the recovery
# round-trip printed in all three PDK files
#     set d [op_annot::descriptor nmos] ; dict set d params ... ; register
# now changes what the RUN computes and what the SHEET draws but NOT what the
# SEED answers. The escape hatch is one line — drop the key first — or register
# a fresh dict, which is what all four shipped sites already do.
# THE QUESTION FOR THE USER, recorded as a rule debt: should the documented
# recipe itself redeclare? BOTH DIRECTIONS ARE FENCED HERE so that whichever
# way the user rules, the other direction reds rather than drifting.
# RED AT HEAD: there is no key, so leg 1's declaration is NOKEY and its seed
# follows the poke, and leg 2's declaration is NOKEY too.
ol_nfixture
set _d [ol_ans ::op_annot::descriptor nmos]
dict set _d params {{X x 0}}
ol_ans ::op_annot::register nmos $_d
set N10_A [list [ol_dkey nmos params] [ol_dkey nmos declared] \
                [ol_ans ::op_param_lists::seed mos]]
ol_nfixture
set _d [ol_ans ::op_annot::descriptor nmos]
dict unset _d declared
dict set _d params {{X x 0}}
ol_ans ::op_annot::register nmos $_d
set N10_B [list [ol_dkey nmos params] [ol_dkey nmos declared] \
                [ol_ans ::op_param_lists::seed mos]]
check {N10 STATUS E preserve-if-present, fenced in BOTH directions: the documented round-trip keeps the PDK's declaration while changing what the run computes, and dropping the key first REDECLARES} \
  [list $N10_A $N10_B] \
  [list [list {{X x 0}} $N_PDK $N_PDK] [list {{X x 0}} {{X x 0}} {{X x 0}}]]

# ---------------------------------------------------------------------------
# N11 — RED. THE ADVERSARY ROW: ATTACK THE DECLARATION, DO NOT ASSERT IT.
# The row that matters most is "after ANY sequence of edits the PDK's
# declaration is still what the PDK registered", and an assertion is not a
# test of it. This is a scripted storm through B5's own edit arms — reorder the
# annotation list, delete twice from it, delete from the SUMMARY list the row
# the annotation list has already lost, then add it back, applying after every
# step — followed by the Reset/Defaults pair.
# ⚠ STEP 4 IS THE KILL. At HEAD, deleting `gds` from the summary list after the
# annotation list has already lost it takes the triple out of `params`, out of
# the seed and out of the sibling type — so step 5's Add has no source left and
# REFUSES, and the `.save` card never comes back. That is 1312 and the DD-4
# violation in the same sequence.
# RED AT HEAD: step 5 refuses, both declarations are NOKEY, `seed mos` answers
# {{id ids 0} {gm gm 1}}, `params` has lost the triple and so has the deck.
ol_nfixture
set N11_STEPS {}
lappend N11_STEPS [ol_ans ::op_param_lists::set_list class mos annotation \
                     {{gds gds 1} {gm gm 1} {id ids 0}}]
ol_ans ::op_param_lists::apply
lappend N11_STEPS [ol_del_broad mos annotation gds]
lappend N11_STEPS [ol_del_broad mos annotation gm]
lappend N11_STEPS [ol_del_broad mos summary gds]
lappend N11_STEPS [ol_add_broad mos annotation gds]
ol_ans ::op_param_lists::reset
ol_ans ::op_param_lists::apply
check {N11 ADVERSARY after a storm of reorders, deletes and an add on BOTH lists — then reset and apply — the PDK's declaration on both types is still byte for byte what the PDK registered, the seed answers it, and the .save card was never lost} \
  [list $N11_STEPS [ol_dkey nmos declared] [ol_dkey pmos declared] \
        [ol_ans ::op_param_lists::seed mos] \
        [ol_triple_in [ol_dkey nmos params] gds] \
        [expr {[lsearch -exact [ol_ans ::op_annot::_cards_for M1 {}] {.save m1[gds]}] >= 0 ? 1 : 0}]] \
  [list {1 ok ok ok ok} $N_PDK $N_PDK $N_PDK {gds gds 1} 1]

# ---------------------------------------------------------------------------
# N12 — STRUCTURAL. THE GUARANTEE IS BUILT, NOT ASSERTED, WHICH IS THE STANDARD
# THE DD-6 AMENDMENT SET AND THE STANDARD THIS BATCH KEEPS FAILING.
# `apply` must be INCAPABLE of writing the declaration — it only ever passes
# through the dict it read — so no line anywhere in op_param_lists.tcl writes
# the key, and op_annot.tcl has exactly the one writer DD-13's table names.
# Two legs are GREEN BEFORE (nothing writes a key that does not exist yet); the
# op_annot leg is the red one, and it is what says the writer exists at all.
set N12_PL    [ol_slurp $OL_TCL]
set N12_ANN   [ol_slurp $OL_ANNOT]
set N12_APPLY [ol_body ::op_param_lists::apply]
check {N12 STRUCTURAL the declaration has ONE writer: no line of op_param_lists.tcl writes the key and neither does apply's own body, while op_annot.tcl writes it} \
  [list [ol_dictset_lines $N12_PL declared] \
        [ol_dictset_lines $N12_APPLY declared] \
        [expr {[ol_dictset_lines $N12_ANN declared] >= 1 ? 1 : 0}] \
        [expr {[string first {op_annot::register} $N12_PL] >= 0 ? 1 : 0}]] \
  {0 0 1 1}

## leave the registry and the store as section N found them
ol_ans ::op_annot::register nmos $D_BASE
ol_ans ::op_annot::register pmos $D_BASE
ol_reset

# ============================================================================
# SECTION C — THE SHIPPED COMMENT THIS ITEM FINALLY ANSWERS
# ============================================================================
# All three PDK procs files carry "A first-class means for a user to choose her
# own set is OWED and TBD." B2 IS that means, so all three must now point at
# it. ⚠ FOUND BY TEXT, NEVER BY LINE NUMBER: the brief and spec §1 both give
# sky130's line as :405 and IHP's as :749, and MEASURED they are :396 and :750
# — sky130's :405 is `} else {` and IHP's :749 is a recovery-recipe line. Only
# gf180's :102 is right.
#
# The RECOVERY recipe above each comment is invariant I5's documented path and
# must keep working — row C0 is the control that it was there to begin with and
# row C1 is the assertion that it still is.
set C_FILES [list [file join $repo sky130A sky130_procs.tcl] \
                  [file join $repo gf180mcuD gf180_procs.tcl] \
                  [file join $repo ihp-sg13g2 sg13g2_procs.tcl]]
set C0_GOT {} ; set C1_GOT {}
foreach _f $C_FILES {
  set _t [ol_slurp $_f]
  lappend C0_GOT [ol_has $_t {set d [op_annot::descriptor nmos]}] \
                 [ol_has $_t {op_annot::register nmos $d}]
  lappend C1_GOT [ol_has $_t {op_param_lists.tcl}] \
                 [ol_has $_t {is OWED and TBD}] \
                 [ol_has $_t {set d [op_annot::descriptor nmos]}] \
                 [ol_has $_t {op_annot::register nmos $d}]
}
check {C0 CONTROL all three PDK files carry the invariant-I5 recovery recipe today, so C1's claim that it survived is not vacuous} \
  $C0_GOT {1 1 1 1 1 1}
check {C1 all three PDK procs files now POINT AT src/op_param_lists.tcl instead of saying the means is OWED and TBD, and each one's recovery recipe is untouched} \
  $C1_GOT {1 0 1 1 1 0 1 1 1 0 1 1}

# C2 — WHICH LIST IS WHICH, SAID IN THE PDK FILE ITSELF (item B2b, DD-6).
# A PDK author reading these files sees ONE list today and there are now TWO,
# with different jobs: `params` is what the RUN computes — the .save cards are
# built from it — and the display key `shown` is what the SHEET draws. Getting
# that backwards is how DD-4's union un-declutters the schematic, so it is
# named where a PDK author will actually read it rather than only in the spec.
# The two sentences are pinned as LITERALS because a row that greps for the
# word `shown` alone would be satisfied by the word appearing in any sentence,
# including a wrong one.
# ⚠ The recovery recipe above each must stay byte-identical — that is row C0's
# job, and C0 is checked again here by still being green.
# RED BEFORE B2b: neither sentence is in any of the three files.
set C2_GOT {}
foreach _f $C_FILES {
  set _t [ol_slurp $_f]
  lappend C2_GOT [ol_has $_t {params is what the run computes}] \
                 [ol_has $_t {shown is what the sheet draws}]
}
check {C2 all three PDK procs files now say WHICH LIST IS WHICH: params is what the run computes and the display key is what the sheet draws} \
  $C2_GOT {1 1 1 1 1 1}

# C3 — THE THIRD LIST, SAID IN THE PDK FILE ITSELF (item B2e, ruling DD-13).
# C2 named two lists and there are now THREE. A PDK author reading these files
# has to be told which one she is writing when she calls `op_annot::register`,
# and — because the declaration is PRESERVED IF PRESENT — she also has to be
# told the one line that lets the documented recovery round-trip REDECLARE it.
# That escape hatch is the whole cost of preserve-if-present and it is exactly
# the kind of thing that lives in a spec and is never read; it is pinned here
# because this is the file a PDK author actually opens.
# The three sentences are pinned as LITERALS for row C2's reason: a row
# grepping for the word `declared` alone would be satisfied by the word
# appearing in any sentence, including a wrong one.
# ⚠ C0's recovery recipe and C2's two literals must survive untouched — both
# rows are checked again here by still being green.
# RED BEFORE B2e: none of the three sentences is in any of the three files.
set C3_GOT {}
foreach _f $C_FILES {
  set _t [ol_slurp $_f]
  lappend C3_GOT [ol_has $_t {declared is what the PDK declared}] \
                 [ol_has $_t {op_annot::register alone writes it}] \
                 [ol_has $_t {dict unset d declared}]
}
check {C3 all three PDK procs files now name the THIRD list, say that op_annot::register alone writes it, and print the one-line escape hatch that lets the documented round-trip redeclare it} \
  $C3_GOT {1 1 1 1 1 1 1 1 1}

# ============================================================================
# SECTION R — REGISTRATION
# ============================================================================
# full_audit.sh selects by GLOB; the three named lists are OPT-INS for special
# run modes. This suite needs no X and is in NONE of them, and full_audit.sh is
# NOT edited by item B2. GREEN before B2.
set R_ME  [file rootname [file tail [info script]]]
set R_TXT [ol_slurp $OL_AUDIT]
check {R1 registered by glob, listed in none of nogui_tests / logdir_tests / nolog_tests} \
  [list [string match {test_*} $R_ME] \
        [expr {[regexp {mapfile -t files < <\(ls "\$HERE"/test_\*\.tcl \| sort\)} $R_TXT] ? 1 : 0}] \
        [expr {[string first $R_ME $R_TXT] >= 0 ? 1 : 0}]] \
  {1 1 0}

# ============================================================================
# SECTION H — HYGIENE (hard rule 6)
# ============================================================================
# An untracked untitled*.sch in the repo root turns THREE tests red. This suite
# loads no schematic and saves none. ⚠ The repo root ALREADY holds untitled~.sch
# and untitled~.sym and they are DELIBERATELY LEFT THERE (they are the known
# cause of test_ase_core's C11 baseline red, a phantom nothing in this batch may
# "fix"), so the row compares the glob against itself rather than asserting it
# is empty. It also asserts that this suite created no `.xschem` directory in
# the repo root — the tier rows `cd` into the scratch tree precisely so that a
# writer cannot drop one on the developer.
# ============================================================================
# SECTION SL — ISSUE 1327: A SYMLINK IS NOT A DIFFERENT FILE
# ============================================================================
# Item B5-a made Save name the tier it actually wrote (issue 1325) by comparing
# NORMALISED PATH STRINGS. Its own adversary refuted that in the shape the fix
# did not cover, and the write-up agent reproduced it before filing: with the
# project conf a SYMLINK to the user-global file, `conf_tiers` answered
# `project` alone while the USER-GLOBAL file was the one that changed —
# 1325's own title, coming back through a door its fix did not reach.
#
# ⚠ `file normalize` DOES NOT RESOLVE SYMLINKS. Device + inode is the identity
# the filesystem itself uses, so it sees through symlinks, hardlinks and bind
# mounts alike, where any amount of string normalisation sees through none.
#
# ⚠ AND IT FALLS BACK TO THE NORMALISED STRING ON PURPOSE. A path that does not
# exist yet has no inode, and the FIRST SAVE OF A FIRST RUN is exactly that
# case — a stat-only answer would make the ordinary first run the broken one.
# SL3 holds that half.
# RED before the 1327 fix: SL2.

set SL_D [file join $scratch sl1327]
file delete -force $SL_D
file mkdir [file join $SL_D ucfg]
file mkdir [file join $SL_D proj .xschem]
set SL_U [file join $SL_D ucfg op_param_lists.conf]
set SL_P [file join $SL_D proj .xschem op_param_lists.conf]
set slfh [open $SL_U w] ; puts $slfh "version 2" ; close $slfh
set SL_LINKED 0
if {![catch {file link -symbolic $SL_P $SL_U}]} { set SL_LINKED 1 }

if {$SL_LINKED} {
  set SL_OLDDIR [pwd]
  set SL_OLDUCD {}
  if {[info exists ::USER_CONF_DIR]} { set SL_OLDUCD $::USER_CONF_DIR }
  set ::USER_CONF_DIR [file join $SL_D ucfg]
  cd [file join $SL_D proj]

  check {SL1 the two tiers really are DIFFERENT STRINGS, so a string compare would call them different files} \
    [expr {[file normalize [op_param_lists::conf_path user]] eq \
           [file normalize [op_param_lists::conf_path project]] ? 1 : 0}] 0

  check {SL2 THE 1327 SHAPE: they are ONE FILE through the symlink, and BOTH tiers are named - so a Save cannot report one file and write another} \
    [list [lsort [op_param_lists::conf_tiers [op_param_lists::conf_path project]]] \
          [lsort [op_param_lists::conf_tiers [op_param_lists::conf_path user]]]] \
    {{project user} {project user}}

  ## The first-run half: a path with no file yet has no inode, and must still
  ## answer its own tier rather than nothing.
  file delete -force [file join $SL_D ucfg op_param_lists.conf]
  file delete -force [file join $SL_D proj .xschem op_param_lists.conf]
  check {SL3 a tier whose file does not exist yet still names itself - the ordinary first run must not be the broken case} \
    [op_param_lists::conf_tiers [op_param_lists::conf_path user]] user

  cd $SL_OLDDIR
  if {$SL_OLDUCD ne {}} { set ::USER_CONF_DIR $SL_OLDUCD } else { unset -nocomplain ::USER_CONF_DIR }
}
check_true {SL0 the symlink fixture was actually created, so the rows above are not silently skipped} $SL_LINKED
file delete -force $SL_D

# ============================================================================
# SECTION Y — ISSUE 1294: THE TWO DOORS MUST REACH THE SAME VERDICT
# ============================================================================
# Under ruling DD-7 the writer merges by IDENTIFYING rows, so the reader and
# the writer's classifier must agree about what a row is. They did not:
# `_row_id` stopped after verb + scope + arity while `_parse_line` went on to
# check the live-list name, the list name and the triple. A row the READER
# refused was therefore still IDENTIFIED by the WRITER, counted into a dirty
# key's group, and dropped.
#
# rc=1, ZERO reports, a line the user typed destroyed -- byte-for-byte the
# signature that reverted items B2a (`class mydiode diode`) and B2a-2
# (`class nmos mos`, deleted for agreeing with a shipped default).
#
# ⚠ WHY THE 79-CHECK SUITE COULD NOT SEE IT. Its "a row this build does not
# understand survives a save" row used an UNKNOWN VERB, which is the one class
# of row the classifier genuinely cannot identify -- so the row passed while the
# promise was false. The case that matters is a KNOWN VERB WITH A FIELD THIS
# BUILD CANNOT READ, which is what a newer xschem writes when it extends a
# value vocabulary instead of adding a keyword. Every fixture below is that
# shape.
#
# ⚠ AND Y1 FENCES THE DIVERGENCE, NOT THE INSTANCE. Making the two procs share
# a key builder is not the invariant; reaching the same verdict is. Y1 drives a
# corpus through both doors and asserts they agree line by line, so the next
# gate added to either one is caught by construction.
# RED before the 1294 fix: Y1, Y2, Y3.

## Does the READER accept this line? (side effects discarded via reset)
proc y_reads {line} {
  op_param_lists::reset
  set touched {}
  set rc 0
  catch {set rc [op_param_lists::_parse_line /y 1 $line touched 0]}
  op_param_lists::reset
  return $rc
}
## Does the WRITER identify it as a data row of a known key?
proc y_ids {line} {
  set f [regexp -inline -all {\S+} $line]
  set k {}
  catch {set k [op_param_lists::_row_id $f]}
  return [expr {$k eq {} ? 0 : 1}]
}

## Each entry: a line, and whether a correct build should treat it as a data
## row. The `param ... ratio` rows are issue 1294's own fixture; `all` is the
## live list ruling D-4 forbids storing.
set Y_CORPUS {
  {list class mos annotation}                       1
  {param class mos annotation KEEP id 0}            1
  {list flavor mos *nfet* annotation}               1
  {param flavor mos *nfet* annotation KEEP id 0}    1
  {param class mos annotation NEWROW raw ratio}     0
  {param class mos annotation NEWROW raw v}         0
  {param class mos annotation NEWROW raw 1.5}       0
  {param class mos annotation NEWROW raw op:gm}     0
  {param class mos annotation NEWROW raw -}         0
  {list class mos all}                              0
  {param class mos all KEEP id 0}                   0
  {list class mos nosuchlist}                       0
  {list nosuchscope mos annotation}                 0
  {list class mos}                                  0
  {sometotallyfuturerow whatever 1}                 0
}

set Y_DISAGREE {}
set Y_WRONG    {}
foreach {yline ywant} $Y_CORPUS {
  set r [y_reads $yline]
  set i [y_ids   $yline]
  if {$r != $i} { lappend Y_DISAGREE $yline }
  if {$r != $ywant} { lappend Y_WRONG $yline }
}
check {Y1 THE INVARIANT: the reader and the writer's classifier reach the same verdict on every line of the corpus} \
  $Y_DISAGREE {}
check {Y1b and that shared verdict is the RIGHT one, so agreeing on a wrong answer cannot pass} \
  $Y_WRONG {}

## ISSUE 1294's OWN FIXTURE, CASE N3 -- the real Save path: startup restore
## (stamp 0), the user edits that class's list, Save.
set Y_DIR [file join $scratch y1294]
file delete -force $Y_DIR ; file mkdir $Y_DIR
set Y_P [file join $Y_DIR op_param_lists.conf]
set yfh [open $Y_P w]
puts $yfh "version 2"
puts $yfh "param class mos annotation KEEP id 0"
puts $yfh "param class mos annotation NEWROW raw ratio"
close $yfh

op_param_lists::reset
set Y_LOAD [op_param_lists::load_conf $Y_P 0]
set Y_N0   [llength [op_param_lists::said]]
set Y_SET  [op_param_lists::set_list class mos annotation {{KEEP id 0}}]
set Y_W    [op_param_lists::write_conf $Y_P]
set Y_N1   [expr {[llength [op_param_lists::said]] - $Y_N0}]
set yfh [open $Y_P r] ; set Y_GOT [read $yfh] ; close $yfh

check {Y2 THE 1294 SHAPE: a row the reader refused survives a save of the very key it belongs to} \
  [list $Y_LOAD $Y_SET $Y_W $Y_N1 \
        [expr {[string match {*NEWROW raw ratio*} $Y_GOT] ? 1 : 0}] \
        [expr {[string match {*KEEP id 0*} $Y_GOT] ? 1 : 0}]] \
  {1 1 1 0 1 1}

## The same again for every unreadable kind the issue measured, so a fix that
## happens to spare `ratio` alone cannot pass.
set Y_KINDS {}
foreach ykind {ratio v 1.5 op:gm -} {
  file delete -force $Y_DIR ; file mkdir $Y_DIR
  set yfh [open $Y_P w]
  puts $yfh "version 2"
  puts $yfh "param class mos annotation KEEP id 0"
  puts $yfh "param class mos annotation NEWROW raw $ykind"
  close $yfh
  op_param_lists::reset
  op_param_lists::load_conf $Y_P 0
  op_param_lists::set_list class mos annotation {{KEEP id 0}}
  op_param_lists::write_conf $Y_P
  set yfh [open $Y_P r] ; set yg [read $yfh] ; close $yfh
  if {![string match "*NEWROW raw $ykind*" $yg]} { lappend Y_KINDS $ykind }
}
check {Y3 all five unreadable kinds the issue measured survive, not just the one in its headline} \
  $Y_KINDS {}

file delete -force $Y_DIR
op_param_lists::reset

# ============================================================================
# SECTION V — ISSUE 1296 / RULING DD-11: THE VERSION LINE, AND ONLY IT
# ============================================================================
# Under DD-7 an existing file is edited at the rows this session changed and
# decorated nowhere -- which left a v1 file claiming `version 1` while gaining
# v2 rows. That file is SELF-REFUTING ON DISK: the next load_conf reports the
# mismatch and skips the rows this build just wrote.
#
# DD-11 splits the two halves of issue 1296 because only one is a correctness
# bug. xschem owns the `version` line (a machine field naming the grammar) and
# rewrites it. The user owns every comment, including a stale explanatory
# header, and xschem rewrites none of them -- silently rewriting prose a person
# typed is worse than an out-of-date comment.
# RED before the DD-11 fix: V1. GREEN before and after: V2 (it is the half
# deliberately NOT fixed, and it must stay that way).

set V_DIR [file join $scratch v1296]
file delete -force $V_DIR ; file mkdir $V_DIR
set V_P [file join $V_DIR op_param_lists.conf]
set vfh [open $V_P w]
puts $vfh "# my own header, which xschem must not touch"
puts $vfh "version 1"
puts $vfh "param class mos annotation KEEP id 0"
close $vfh

op_param_lists::reset
op_param_lists::load_conf $V_P 0
op_param_lists::set_list class mos annotation {{KEEP id 0}}
op_param_lists::write_conf $V_P
set vfh [open $V_P r] ; set V_GOT [read $vfh] ; close $vfh

check {V1 the version line is rewritten to the grammar actually written, so the file does not refute itself on the next load} \
  [list [expr {[string match {*version 1*} $V_GOT] ? 1 : 0}] \
        [expr {[regexp {(?m)^version 2$} $V_GOT] ? 1 : 0}]] \
  {0 1}

check {V2 and the user's own header comment is untouched -- the half of 1296 that is DELIBERATELY not fixed} \
  [expr {[string match {*# my own header, which xschem must not touch*} $V_GOT] ? 1 : 0}] 1

## The rewritten file must actually load clean now -- which is the whole point.
op_param_lists::reset
set V_N0 [llength [op_param_lists::said]]
set V_L  [op_param_lists::load_conf $V_P 0]
check {V3 THE POINT: the file it wrote loads back with no version complaint} \
  [list $V_L [expr {[string match {*is not the version*} [lrange [op_param_lists::said] $V_N0 end]] ? 1 : 0}]] \
  {1 0}

file delete -force $V_DIR
op_param_lists::reset


# ============================================================================
# SECTION RD — ISSUE 1323: A REORDER MUST NOT BECOME A DELETION
# ============================================================================
# RULINGS DD-4 AND DD-6, IN ONE SENTENCE EACH, AND THEY ARE BINDING:
# *"Delete removes a parameter from what is DRAWN. It never changes what the
# simulator is asked to save."* An UP PRESS IS NOT EVEN A DELETE, and at HEAD
# it destroys a `.save` card.
#
# THE MECHANISM, MEASURED END TO END AT HEAD 9945ad43 WITH NO BUTTON CODE:
#   op_annot::register accepts a `params` list carrying two triples that share
#   a LABEL (rc 0).  `_params` reads that `declared` key verbatim (DD-13) and
#   `seed` returns it with no dedupe, so `effective` hands the reorder a base
#   of THREE rows.  `set_list` (op_param_lists.tcl:677-722) dedupes BY LABEL,
#   keeping the LATER triple in place, and returns 1 WITH a report (issue
#   1288's ruled behaviour).  So:
#       base            {id ids 0} {id vgs 2} {gm gm 1}          len 3
#       the Up swap     {id vgs 2} {id ids 0} {gm gm 1}          len 3
#       set_list rc     1
#       effective       {id ids 0} {gm gm 1}                     len 2
#       params (apply)  {id ids 0} {gm gm 1}
#       .save cards     {.save m1[ids]} {.save m1[gm]}   -- m1[vgs] IS GONE
#   `apply` unions through `_save_set` (:1507) and `_merge_declared` (:1553),
#   BOTH of which dedupe by label again, so the row cannot be restored.  DD-10's
#   last-row guard never fires: the base had three rows.
#
# WHY IT IS LATENT AND WHY IT STILL MATTERS: sky130, gf180 and IHP all declare
# distinct labels, so no shipped PDK reaches it.  Invariant I5 does — a user's
# own `op_annot::register` in their rc is a supported, documented door, and it
# is the door the whole feature is built around.
#
# WHAT IS BEING ADDED, AND WHERE THE RULE STAYS:
#   ::op_param_lists::reduce_why <scope> <key> <listname> <triples>
#       -> {}        when a `set_list` of <triples> would store every row
#       -> a sentence naming the repeated label when it would REDUCE the list.
# It reuses `_dup_index`, so the duplicate-label RULE keeps ONE definition and
# gains a SECOND READER — the `governs` precedent, which is this store's own.
# `set_list` itself is UNCHANGED: issue 1288's ruling stands, both doors still
# agree, and this verb adds a reader rather than a rule.
#
# ⚠ THIS PARAGRAPH USED TO REJECT MAKING `op_annot::register` REFUSE, AND
# RULING DD-15 OVERRULES IT. It is rewritten rather than left, because a suite
# whose own prose contradicts a binding ruling is how the next reader
# re-derives a settled question. What was written here — "it punishes the PDK
# author" — was argued against issue 1326's option (a), refusing the DELETE;
# DD-15 took option (c) instead and refuses at the DECLARATION, which punishes
# nobody twice: the author is told once, at load time, where the ambiguity was
# introduced, instead of a button refusing every press for that class with a
# sentence about a row the user never touched. Section DL is that refusal.
#
# ⚠ AND `reduce_why` STAYS, AS THE SECOND DOOR. DD-15 shuts the declaration;
# it does not and cannot shut `::op_annot::desc`, which a fixture, an older
# session's state, or any code that assigns the array directly can still reach
# (row N9c is exactly that shape and is sanctioned). One rule, two doors, which
# is the principle DD-15 itself names — so every `reduce_why` leg below stays,
# and the `reduce_why_blind` sabotage variant still reds RD1, RD3, RD5 and the
# button column's own BE8.
#
# ⚠ TWO ROUTES ARE STILL REJECTED, AND THE ISSUE REJECTS THEM TOO. Making
# `seed` dedupe (that re-splits the declaration from the seed, which is the
# split ruling DD-13 exists to remove); making `set_list` keep duplicates (that
# reopens 1288, and `_key`/`_save_set`/`_merge_declared` all assume label
# uniqueness).
#
# ⚠ AND THE ISSUE'S OWN RECOMMENDED WORDING IS REFUTED BY MEASUREMENT, which
# is recorded here because a later reader will otherwise re-propose it. Issue
# 1323 says *"after the write, if `llength` of what the store now holds is less
# than the base, restore the base and refuse."* THAT CANNOT RESTORE: a
# `set_list` of the base dedupes it identically, so "restoring" would store
# `{id vgs 2} {gm gm 1}` — a THIRD value neither the user nor the PDK chose —
# and when the base came from the SEED the key was previously UNOWNED, which no
# verb in this store can undo.  Row RD1 measures the first half directly.  The
# guard therefore runs BEFORE the write, not after it.
#
# ⚠ WHICH LEGS ARE RED AND WHICH ARE MEASUREMENTS OF THE DEFECT. Every
# `reduce_why` leg is RED AT HEAD for one reason — the command does not exist,
# so ol_ans answers NOPROC. The card legs and the length legs are the DEFECT
# ITSELF, measured, and they stay green after the fix because `set_list` does
# not move: the fix is a guard the CALLER consults, not a change to the store's
# ruled dedupe. A row here is red iff its reduce_why legs are.
#
# RED AT HEAD: RD1 RD2 RD3 RD5.  GREEN BEFORE AND AFTER: RD4, which is issue
# 1288's own behaviour and is here to prove the new verb changed no rule.

# ⚠ THE FIXTURE IS ASSIGNED INTO `::op_annot::desc` DIRECTLY, AND THAT IS ROW
# N9c's OWN SANCTIONED TECHNIQUE, NOT A DODGE. Ruling DD-15 shuts
# `op_annot::register` against exactly this declaration (section DL), so the
# rows below can no longer reach their subject through it — and they are not
# ABOUT the declaration door, they are about what the STORE does once such a
# list is live. `_params` falls back to `params` when `declared` is absent (row
# N9c golds that fallback), so `seed`, `effective`, `_cards_for`, `set_list`
# and `reduce_why` all measure exactly what they measured before; the only gold
# that moves is RD1's `declared` leg, from the list to NOKEY, and it is called
# out on the row.
#
# ⚠ AND THE RE-POINT IS WHAT KEEPS RD5 HONEST UNDER DD-15. RD5 calls
# `op_param_lists::apply`, which re-registers the descriptor it read with
# `params` replaced — so a fixture registered THROUGH `register` would carry the
# duplicate-label `declared` key back into it, DD-15 would refuse, apply's own
# catch would turn that into a `_say`, and the card legs would measure a failed
# apply instead of the union. Assigned directly there is no `declared` key at
# all, `register` stamps one from the label-unique union apply just computed,
# and the row keeps measuring what it was written to measure.

ol_reset
set RD_DECL {{id ids 0} {id vgs 2} {gm gm 1}}
set RD_UP   {{id vgs 2} {id ids 0} {gm gm 1}}
set RD_DESC [list devpath {@m.@path@name} params $RD_DECL]
set ::op_annot::desc(nmos) $RD_DESC
set ::op_annot::desc(pmos) $RD_DESC

set RD1_DECL [ol_dkey nmos declared]
set RD1_SEED [ol_ans ::op_param_lists::seed mos]
set RD1_BASE [ol_ans ::op_param_lists::effective mos annotation]
## THE SWAP AN `Up` PRESS PERFORMS, built from the base rather than typed, so
## the row cannot drift away from what the button column actually does.
set RD1_NEW [lreplace $RD1_BASE 1 1 [lindex $RD1_BASE 0]]
set RD1_NEW [lreplace $RD1_NEW 0 0 [lindex $RD1_BASE 1]]
set RD1_WHY [ol_ans ::op_param_lists::reduce_why class mos annotation $RD1_NEW]
## ...and now really perform it, so the row refuses a MEASURED loss and not a
## hypothetical one.
ol_ans ::op_param_lists::said_clear
set RD1_RC [ol_ans ::op_param_lists::set_list class mos annotation $RD1_NEW]
set RD1_AFTER [ol_ans ::op_param_lists::effective mos annotation]
check {RD1 THE REORDER THAT WAS A DELETION: a declaration carrying two triples that share a label reaches seed and effective INTACT at length 3, reduce_why of the exact swap an Up press performs is NON-EMPTY and names the repeated label, and a real set_list of that same value really does come back at length 2 with a row gone} \
  [list $RD1_DECL $RD1_SEED $RD1_BASE $RD1_NEW \
        [expr {$RD1_WHY eq {NOPROC} ? {NOPROC} :
               ($RD1_WHY eq {} ? {SILENT} : 1)}] \
        [ol_has $RD1_WHY {"id"}] [ol_has $RD1_WHY {mos}] \
        [ol_has $RD1_WHY {annotation}] \
        $RD1_RC $RD1_AFTER [llength $RD1_AFTER]] \
  [list NOKEY $RD_DECL $RD_DECL $RD_UP 1 1 1 1 1 {{id ids 0} {gm gm 1}} 2]

## THE GUARD MUST BE NARROW. Every ordinary reorder — which is every reorder any
## shipped PDK can produce — must be silently allowed, or the button column
## refuses the operation it exists to perform.
set RD2 {}
foreach cand [list $OL_MOS6 $OL_NPN6 \
                   [lreplace [lreplace $OL_MOS6 1 1 [lindex $OL_MOS6 0]] \
                             0 0 [lindex $OL_MOS6 1]] \
                   {{only only 0}} {}] {
  lappend RD2 [ol_ans ::op_param_lists::reduce_why class mos annotation $cand]
}
check {RD2 THE GUARD IS NARROW: reduce_why answers the EMPTY STRING for every distinct-label list - both shipped seeds, an actual Up swap of one of them, a single row and the empty list - so no ordinary reorder is ever refused} \
  $RD2 {{} {} {} {} {}}

## ONE RULE, TWO READERS, DRIVEN BOTH DIRECTIONS. This is the `governs`
## precedent's own shape: the scan is published and its first consumer is
## asserted to agree with it, rather than the two being merged.
set RD3 {}
foreach cand [list $OL_MOS6 $RD_DECL $RD_UP {{a a 0}} {} \
                   {{a a 0} {a b 1}} {{a a 0} {b b 1} {a c 2}}] {
  ol_reset
  set _why [ol_ans ::op_param_lists::reduce_why class mos annotation $cand]
  ol_ans ::op_param_lists::set_list class mos annotation $cand
  set _got [ol_ans ::op_param_lists::get_list class mos annotation]
  if {$_why eq {NOPROC}} {
    lappend RD3 NOPROC
  } elseif {[string match {RAISED:*} $_why]} {
    lappend RD3 $_why
  } elseif {$_why eq {}} {
    if {$_got eq $cand} { lappend RD3 kept } else { lappend RD3 DRIFTED }
  } else {
    if {[llength $_got] < [llength $cand]} { lappend RD3 shorter } \
    else { lappend RD3 NOTSHORTER }
  }
}
check {RD3 ONE RULE, TWO READERS, BOTH DIRECTIONS DRIVEN: whenever reduce_why is NON-EMPTY the list set_list then stores is strictly SHORTER than the input, and whenever it is EMPTY the two are byte-identical - so the published scan and the door it guards cannot disagree without a red} \
  $RD3 {kept shorter shorter kept kept shorter shorter}

## ISSUE 1288 IS UNTOUCHED, AND THIS ROW IS GREEN BEFORE AND AFTER. The new verb
## added a READER, not a rule: `set_list` still accepts the list, still replaces
## the earlier triple IN PLACE, and still emits `_dup_why`'s own sentence -- one
## wording for one fact (op_param_lists.tcl:616).
ol_reset
ol_ans ::op_param_lists::said_clear
set RD4_RC [ol_ans ::op_param_lists::set_list class mos annotation $RD_DECL]
set RD4_SAID [ol_ans ::op_param_lists::said]
set RD4_GOT [ol_ans ::op_param_lists::get_list class mos annotation]
check {RD4 ISSUE 1288 IS UNTOUCHED: set_list of a duplicate-label list still returns 1, still emits the store's ONE duplicate-label sentence exactly once, and still replaces the earlier triple in place} \
  [list $RD4_RC [ol_nsaid] $RD4_SAID $RD4_GOT] \
  [list 1 1 \
        {{a second entry for label "id" in class mos annotation; the later one replaces it in place}} \
        {{id vgs 2} {gm gm 1}}]

## DD-4/DD-6 IN THE SIMULATOR'S OWN UNITS, THROUGH THE REAL `op_annot::_cards_for`
## ON THE REAL LOADED M1. A length is an argument; a missing `.save` card is the
## thing the user loses.
ol_reset
set ::op_annot::desc(nmos) $RD_DESC
set ::op_annot::desc(pmos) $RD_DESC
set RD5_TYPE [ol_ans ::op_annot::type M1]
set RD5_CARDS0 [ol_ans ::op_annot::_cards_for M1 {}]
set RD5_WHY [ol_ans ::op_param_lists::reduce_why class mos annotation $RD_UP]
ol_ans ::op_param_lists::set_list class mos annotation $RD_UP
ol_ans ::op_param_lists::apply nmos
set RD5_CARDS1 [ol_ans ::op_annot::_cards_for M1 {}]
check {RD5 RULINGS DD-4 AND DD-6 BY NAME, IN THE SIMULATOR'S OWN UNITS: with the duplicate-label declaration live _cards_for emits THREE .save cards, a set_list of the Up swap plus apply leaves TWO and m1[vgs] is gone from the deck, and reduce_why is the non-empty answer that would have refused that write before it happened} \
  [list $RD5_TYPE $RD5_CARDS0 \
        [expr {$RD5_WHY eq {NOPROC} ? {NOPROC} :
               ($RD5_WHY eq {} ? {SILENT} : 1)}] \
        $RD5_CARDS1 \
        [lsearch -exact $RD5_CARDS1 {.save m1[vgs]}]] \
  [list nmos {{.save m1[ids]} {.save m1[vgs]} {.save m1[gm]}} 1 \
        {{.save m1[ids]} {.save m1[gm]}} -1]

ol_reset

# ============================================================================
# SECTION DL — RULING DD-15 (ISSUE 1326): A DUPLICATE DISPLAY LABEL IS REFUSED
# AT THE DECLARATION, WHERE IT IS INTRODUCED
# ============================================================================
# ⚠ WRITTEN RED, BEFORE ANY PRODUCTION LINE OF THE REFUSAL EXISTED. Measured on
# this binary at HEAD 59ef24af, with no button code and no guard:
#     op_annot::register zzdup {devpath {@m.@path@name}
#                               params {{id ids 0} {id vgs 2} {gm gm 1}}}
#         rc                          = 0
#         ::op_annot::gen             0 -> 1
#         op_annot::descriptor zzdup  carries `declared` AT LENGTH 3
#         op_param_lists::seed <cls>  = 3 rows
# so a declaration the store cannot represent is accepted, stored and published,
# and the harm surfaces three verbs later — rows RD1 and RD5 measure exactly
# that, and issue 1326 records what an Up or a Delete then does to it.
#
# DD-15 moves the refusal to the door where the ambiguity is created:
# `op_annot::register` refuses a DECLARATION carrying two triples that share a
# display label. The proc already has two loud failures of exactly this kind —
# an empty symbol type, and a descriptor that is not a well-formed dict — so
# this is a third of the same shape and not a new contract.
#
# ⚠ THE DOOR IS THE DECLARATION, NOT `params`, AND THAT DISTINCTION IS ROW DL3.
# `op_param_lists::apply` re-registers every applied type (op_param_lists.tcl
# :1841) INSIDE A CATCH THAT TURNS A RAISE INTO A `_say`, handing back the
# descriptor it read with `params` replaced by the union. A guard that scanned
# `params` would therefore make an ordinary Delete report "cannot register the
# parameter lists" instead of doing its job — while `_save_set` (:1638) and
# `_merge_declared` (:1684) BOTH dedupe by label, so that union is label-unique
# by construction and there is nothing there to catch.
#
# ⚠ AND EVERY READ IN THE SCAN MUST BE CATCH-GUARDED, FALLING THROUGH TO
# ACCEPT. `op_annot::_declare`'s own header forbids parsing the value and
# forbids raising for a malformed one, and a `params` — and therefore a
# `declared` stamped from it — may be any string at all, because a user's own
# rc is a supported door (invariant I5, and the whole of section Z).
#
# ⚠ THE PLAN NAMED test_op_annot's ROW K17 AS THE SHARPEST LANDMINE HERE, AND
# THAT PREDICTION IS REFUTED BY MEASUREMENT. K17 (test_op_annot.tcl:2585) does
# gold `register` returning rc=0 for a `params` holding an unmatched open brace
# — but it builds its descriptor with `set k17_bad [op_annot::descriptor nmos]`
# and then overwrites `params` ALONE, so the `declared` key it carries is the
# well-formed one an earlier register already stamped. A guard that scans THE
# DECLARATION never looks at K17's malformed value at all. Measured with both
# catch guards deleted from a prototype: test_op_annot = ALL PASS (485), K17
# green. Do not spend a pass re-deriving that.
#
# ⚠ THE REAL FENCE IS ROW DL2 AND THIS SUITE'S OWN SECTION Z, AND IT IS SHARPER
# THAN K17 EVER WAS. Row Z1 registers a FRESH descriptor whose `params` is an
# unmatched open brace, so `_declare` stamps `declared` with it — and with the
# guards deleted the raise is uncaught at the suite's top level: measured, the
# store suite DIES after row Z0 with `unmatched open brace in list` and prints
# NO RESULT LINE AT ALL. That is trap 6's shape arriving through a guard, and
# it is why DL2's four legs are worth their place even though every one of them
# is green before the change.
#
# ⚠ THIS SECTION LIVES IN THE STORE SUITE AND NOT IN test_op_annot, AND THAT IS
# A CONSTRAINT RATHER THAN A PREFERENCE. test_op_annot (485 / 492) and
# test_annot_declutter_1244 (134) are pinned BY NAME AND COUNT as hard
# acceptance rows for this item, and a suite whose count is pinned cannot also
# be where new rows land. This suite already owns the declaration, through rows
# N9b, N9c and the whole of section RD.
#
# WHY IT IS INLINED IN op_annot.tcl AND DOES NOT CALL `_dup_index`: op_annot.tcl
# is sourced FIRST and op_param_lists.tcl depends on it, never the other way
# round — ruling DD-6 already rejected that load-order inversion to save a dict
# key. The RULE is one sentence and is written twice; the DEPENDENCY stays
# one-way.
#
# WHICH ROWS ARE RED AT HEAD, AND WHICH ARE FENCES THAT PROVE NOTHING ON THEIR
# OWN:
#   DL1  RED, on six of its nine legs — register accepts the duplicate today.
#   DL2  GREEN BEFORE AND AFTER. It is the K17 fence and the row the
#        `dd15_guard_unguarded` sabotage variant exists for; it says the guard
#        refuses ONLY what DD-15 names.
#   DL3  RED on its DD-14 round-trip legs only. Its other legs are fences and
#        are green before the change — including the four shipped PDK lists,
#        quoted by value, which is what makes "latent for shipped PDKs" a
#        measurement in this file rather than a claim in a comment.

## rc AND message from one register call, without aborting the suite.
proc dl_reg {type descriptor} {
  if {![llength [info commands ::op_annot::register]]} { return {NOPROC {}} }
  set rc [catch {::op_annot::register $type $descriptor} m]
  return [list $rc $m]
}
## the registry's staleness counter, which a REFUSED registration must not move.
proc dl_gen {} {
  if {![info exists ::op_annot::gen]} { return NOVAR }
  return $::op_annot::gen
}
proc dl_forget {args} {
  foreach t $args { catch {unset ::op_annot::desc($t)} }
  return {}
}

# ---------------------------------------------------------------------------
# DL1 — RED. THE REFUSAL ITSELF, AND EVERYTHING IT MUST NOT LEAVE BEHIND.
ol_reset
dl_forget zzdup
set DL_DUP  {{id ids 0} {id vgs 2} {gm gm 1}}
set DL_DESC [list devpath {@m.@path@name} params $DL_DUP]
set DL1_GEN0 [dl_gen]
set DL1_R    [dl_reg zzdup $DL_DESC]
set DL1_MSG  [lindex $DL1_R 1]
ol_ans ::op_param_lists::set_class zzdup zzdupcls
## The message is not golded WORD FOR WORD — three FACTS are, and they are the
## three the proc's two existing loud failures already carry: its own name, the
## symbol type in quotes, and what is wrong. The label is quoted because that is
## this store's own convention for naming one (`_dup_why`,
## op_param_lists.tcl:616, says `a second entry for label "id"`), and one
## wording for one fact is what stops a user learning to distrust both.
check {DL1 RULING DD-15 AT THE DOOR: op_annot::register REFUSES a declaration carrying two triples that share a display label - naming itself, the symbol type and the repeated label - and leaves NOTHING behind: no entry in ::op_annot::desc, an empty descriptor, the staleness counter unmoved, and neither seed nor effective answering anything for its class} \
  [list [lindex $DL1_R 0] \
        [ol_has $DL1_MSG {op_annot::register}] \
        [ol_has $DL1_MSG {"zzdup"}] \
        [ol_has $DL1_MSG {"id"}] \
        [expr {[info exists ::op_annot::desc(zzdup)] ? 1 : 0}] \
        [ol_ans ::op_annot::descriptor zzdup] \
        [expr {[dl_gen] eq $DL1_GEN0 ? 1 : 0}] \
        [ol_ans ::op_param_lists::seed zzdupcls] \
        [ol_ans ::op_param_lists::effective zzdupcls annotation]] \
  [list 1 1 1 1 0 {} 1 {} {}]
dl_forget zzdup

# ---------------------------------------------------------------------------
# DL2 — FENCE, GREEN BEFORE AND AFTER. THE GUARD REFUSES ONLY WHAT DD-15 NAMES.
# The last two legs are the Z0-style controls that say the two malformed
# fixtures really are malformed, so this row cannot pass by scanning nothing.
ol_reset
dl_forget zzob zzrow zzempty zznop
set DL_OB  [format %c 123]
set DL_ROW [list {id id 0} "[format %c 123]bad"]
set DL2_OB    [dl_reg zzob    [list devpath {@m.@path@name} params $DL_OB]]
set DL2_ROW   [dl_reg zzrow   [list devpath {@m.@path@name} params $DL_ROW]]
set DL2_EMPTY [dl_reg zzempty {}]
set DL2_NOP   [dl_reg zznop   [list devpath {@m.@path@name}]]
check {DL2 FENCE (GREEN BEFORE) THE GUARD IS NARROW AND NEVER RAISES ON A MALFORMED DECLARATION: a params holding an unmatched open brace still registers and is stored byte-identical (this suite's own copy of test_op_annot's row K17), a params whose ROWS do not parse registers, the empty descriptor - the documented erasure - registers, and a descriptor carrying no params at all registers} \
  [list [lindex $DL2_OB 0] [ol_dkey zzob params] \
        [lindex $DL2_ROW 0] [ol_dkey zzrow params] \
        [lindex $DL2_EMPTY 0] [ol_ans ::op_annot::descriptor zzempty] \
        [lindex $DL2_NOP 0] [ol_dkey zznop params] \
        [catch {llength $DL_OB}] [catch {lindex [lindex $DL_ROW 1] 0}]] \
  [list 0 $DL_OB 0 $DL_ROW 0 {} 0 NOKEY 1 1]
dl_forget zzob zzrow zzempty zznop

# ---------------------------------------------------------------------------
# DL3 — RED on the DD-14 legs. THE DOOR IS THE DECLARATION, NOT `params`.
ol_reset
dl_forget zzmix zzdd14 zzpdk1 zzpdk2 zzpdk3 zzpdk4
## `apply`'s OWN SHAPE, and it must keep working: it round-trips the descriptor
## it read, so `declared` is whatever register stamped and `params` is the
## label-unique union it just computed. A guard reading `params` refuses this.
set DL3_MIX [dl_reg zzmix [list devpath {@m.@path@name} \
                                declared {{id ids 0} {gm gm 1}} params $DL_DUP]]
## THE DD-14 ROUND TRIP, WHICH IS THE ONE DOOR THAT REACHES `declared` DIRECTLY:
## ruling DD-14 put `dict unset d declared` INTO the recovery recipe the three
## PDK files print, so a user re-declaring is handed a way to write this key by
## hand — and invariant I5 makes that a supported, documented door.
set DL3_DD14 [dl_reg zzdd14 [list devpath {@m.@path@name} declared $DL_DUP \
                                  params {{id ids 0}}]]
## ⚠ THE FOUR SHIPPED PDK LISTS, QUOTED BY VALUE, so "DD-15 is latent for every
## shipped PDK" is a measurement in this file and not a claim in a comment.
## sky130_procs.tcl:452 · gf180_procs.tcl:158 · sg13g2_procs.tcl:809 and :859.
set DL3_PDK {}
set _dl_i 0
foreach _dl_L [list {{id id 0} {gm gm 1} {gds gds 1} {vgs vgs 2} {vth vth 2} {vds vds 2}} \
                    {{id id 0} {gm gm 1} {gds gds 1} {vgs vgs 2} {vth vth 2} {vds vds 2}} \
                    {{id ids 0} {gm gm 1} {gds gds 1} {vgs vgs 2} {vth vth 2} {vds vds 2}} \
                    {{ic ic 0} {ib ib 0} {gm gm 1} {go go 1} {vbe vbe 2} {vbc vbc 2}}] {
  incr _dl_i
  lappend DL3_PDK [lindex [dl_reg zzpdk$_dl_i \
                            [list devpath {@m.@path@name} params $_dl_L]] 0]
}
check {DL3 THE DOOR IS THE DECLARATION AND NOT `params`: a descriptor carrying a distinct-label `declared` beside a duplicate-label `params` - which is exactly the shape op_param_lists::apply re-registers - is ACCEPTED and stored unchanged, a DD-14 round trip that re-introduces a duplicate INTO `declared` is REFUSED by the repeated label and stores nothing, and all four shipped PDK declarations are accepted} \
  [list [lindex $DL3_MIX 0] [ol_dkey zzmix declared] [ol_dkey zzmix params] \
        [lindex $DL3_DD14 0] \
        [ol_has [lindex $DL3_DD14 1] {"id"}] \
        [expr {[info exists ::op_annot::desc(zzdd14)] ? 1 : 0}] \
        $DL3_PDK] \
  [list 0 {{id ids 0} {gm gm 1}} $DL_DUP 1 1 0 {0 0 0 0}]
dl_forget zzmix zzdd14 zzpdk1 zzpdk2 zzpdk3 zzpdk4
ol_reset

# ============================================================================
# SECTION Z — ISSUE 1291: THE PDK'S `params` IS AN UNVALIDATED STRING
# ============================================================================
# A descriptor may be registered from a user's own rc (invariant I5, the
# documented way to choose a different parameter set), so `params` can be any
# string at all. Every guard in `_params` asked a question about the DICT and
# none asked whether the value parses as a LIST.
#
# Item B2b opened the door without meaning to: HEAD's `apply` never called
# `seed`, and B2b's union is what made the seed reachable from `apply`. The
# vulnerable shape is the user owning `annotation` ONLY, because `summary` then
# falls through to the seed. Measured before the fix: apply rc 0 -> 1, message
# `unmatched open brace in list`, nothing written, and the descriptor
# permanently un-applyable for the rest of the session.
#
# ⚠ THE FIXTURE STRING IS BUILT, NOT WRITTEN AS A LITERAL. An unbalanced brace
# in this file would make the FILE fail `info complete`. That is not a
# hypothetical: it is how the fix's own comment was first written, and it was
# caught immediately by a syntax check rather than by a test.
# RED before the 1291 fix: Z1, Z2, Z3.

set Z_BAD "[format %c 123]id id 0[format %c 125] [format %c 123]bad"

check_true {Z0 the fixture really is malformed: llength raises on it, so the rows below are not vacuous} \
  [catch {llength $Z_BAD}]

catch {op_param_lists::reset}
op_annot::register nmos [list devpath {@m.@path@name} params $Z_BAD]
check {Z1 a params list that does not parse answers EMPTY instead of raising, and says which type it dropped} \
  [list [catch {op_param_lists::_params nmos} zp] $zp \
        [expr {[string match {*does not parse*} [op_param_lists::said]] ? 1 : 0}]] \
  {0 {} 1}

## ⚠ BOTH TYPES OF THE CLASS ARE POISONED HERE, AND THE FIRST DRAFT OF THIS ROW
## DID NOT DO THAT AND FAILED. Class `mos` seeds from `nmos` AND `pmos`, and an
## earlier fixture in this file leaves `pmos` valid — so poisoning `nmos` alone
## leaves `seed mos` answering pmos's list, which is CORRECT (the map is not
## onto; one bad type does not blind the class). The row's golden was wrong, not
## the code. To assert "nothing leaks" the class must have no valid type left.
op_annot::register pmos [list devpath {@m.@path@name} params $Z_BAD]
check {Z2 with EVERY type of the class poisoned, nothing leaks through seed or effective either} \
  [list [catch {op_param_lists::seed mos} zs] $zs \
        [catch {op_param_lists::effective mos annotation} ze] $ze] \
  {0 {} 0 {}}

## THE ROW THE ISSUE TURNS ON: the exact vulnerable shape, user owns
## `annotation` only. apply must still apply, must not raise, and must report.
catch {op_param_lists::reset}
op_annot::register nmos [list devpath {@m.@path@name} params $Z_BAD]
op_param_lists::set_list class mos annotation {{id id 0}}
check {Z3 THE 1291 SHAPE: apply does not raise, still applies to both mos types, and reports why the seed was dropped} \
  [list [catch {op_param_lists::apply} za] $za \
        [expr {[string match {*does not parse*} [op_param_lists::said]] ? 1 : 0}]] \
  {0 {nmos pmos} 1}

## A well-formed OUTER list holding a malformed ELEMENT raises one line later,
## at the `lindex` that reads the triple. Both levels are checked, so both are
## fenced.
set Z_BADROW [list {id id 0} "[format %c 123]bad"]
catch {op_param_lists::reset}
op_annot::register nmos [list devpath {@m.@path@name} params $Z_BADROW]
check {Z4 a well-formed list holding a malformed ROW is dropped whole, not half-read} \
  [list [catch {op_param_lists::_params nmos} zr] $zr] {0 {}}

catch {op_param_lists::reset}

# ============================================================================
# SECTION BG — ITEM B5-2: `governs` NAMES THE ENTRY `effective` ANSWERED FROM
# ============================================================================
# ⚠ WRITTEN RED, BEFORE ANY PRODUCTION LINE OF THE ACCESSOR EXISTED. Both rows
# below fail at HEAD c940a5df for one reason: `op_param_lists::governs` is not
# a command.
#
# WHY THE ACCESSOR EXISTS AT ALL — INVARIANT I1, AND A MEASURED DEFECT.
# `effective` (src/op_param_lists.tcl:912) decides which entry answers for a
# device: flavor entries in `_keys` FILE ORDER (ruling DD-8), class-field
# checked, cell glob matched with `string match -nocase`; then the class entry;
# then the PDK seed. The button column has to write at the SAME entry a
# reorder is visible in, and item B5's preserved patch asked a DIFFERENT
# question to find it — exact-key `owns flavor {<cls> <cellname>}`.
#
# MEASURED at HEAD with a flavor entry `{b5cls *b5n*}` governing cell
# `devices/b5n`:
#     effective b5cls annotation devices/b5n   = the FLAVOR list
#     owns flavor {b5cls devices/b5n} annotation = 0
# so the exact-key question answers "no flavor entry" about a device whose
# every read goes through one, and the button then edits a list the device does
# not read. That is invariant I1's exact failure shape — ONE narrowing, TWO
# lookalike definitions — so the fix is one published accessor with `effective`
# as its first consumer, not a second scan inside src/rdw.tcl.
#
# THE CONTRACT:
#   op_param_lists::governs {cls listname {cellname {}}}
#     -> {flavor {<cls> <glob>}}  the flavor entry that answered
#     -> {class <cls>}            the class entry answered
#     -> {}                       nothing is owned; the PDK seed answered
#   and for every argument triple, `get_list` of what it names is BYTE-IDENTICAL
#   to `effective` of the same three arguments, so the two can never disagree.
# ============================================================================

catch {op_param_lists::reset}
set BG_DESC [list devpath {\@m.@path@name} \
                  params {{id ids 0} {gm gm 1} {gds gds 1}}]
ol_ans ::op_annot::register bgndev $BG_DESC
set BG_SEED {{id ids 0} {gm gm 1} {gds gds 1}}
set BG_CELL bgn.sym

# --- BG1  THE THREE ANSWERS, AND FILE ORDER IS THE ONE THAT DECIDES ---------
## ⚠ THE GLOBS ARE DECLARED IN THE ORDER THAT MAKES EVERY RANKING WRONG. A bare
## `*` is declared FIRST and a specific `*bgn*` second, so under ruling DD-8 the
## bare `*` WINS — and it must, because "narrower" has no defensible total order
## over globs and two crews shipped a ranking that produced exactly this pair in
## the opposite order. `governs` answers what `effective` answered, whatever
## that is; it does not get an opinion.
catch {op_param_lists::reset}
ol_ans ::op_param_lists::set_class bgndev bgcls
set BG1_NONE [ol_ans ::op_param_lists::governs bgcls annotation $BG_CELL]
set BG1_SEED [ol_ans ::op_param_lists::effective bgcls annotation $BG_CELL]
ol_ans ::op_param_lists::set_list class bgcls annotation {{gm gm 1} {id ids 0}}
set BG1_CLASS [ol_ans ::op_param_lists::governs bgcls annotation $BG_CELL]
ol_ans ::op_param_lists::set_list flavor {bgcls *} annotation {{gds gds 1}}
ol_ans ::op_param_lists::set_list flavor {bgcls *bgn*} annotation {{id ids 0}}
set BG1_FIRST [ol_ans ::op_param_lists::governs bgcls annotation $BG_CELL]
set BG1_EFF   [ol_ans ::op_param_lists::effective bgcls annotation $BG_CELL]
set BG1_VIA   [ol_ans ::op_param_lists::get_list [lindex $BG1_FIRST 0] \
                                                 [lindex $BG1_FIRST 1] annotation]
## No cell name at all: `effective` never scans the flavor entries in that case,
## so `governs` must not either, or the two disagree on the commonest call.
set BG1_NOCELL [ol_ans ::op_param_lists::governs bgcls annotation]
check {BG1 op_param_lists::governs names the entry `effective` actually answered from - nothing owned answers {} and the seed is what came back, the class entry answers {class <cls>}, two matching globs are decided by FILE ORDER so the bare `*` declared first wins, a call with no cell name never reaches the flavor scan, and get_list of what governs names is byte-identical to effective for the same three arguments} \
  [list $BG1_NONE $BG1_SEED $BG1_CLASS $BG1_FIRST $BG1_NOCELL \
        [expr {$BG1_VIA eq $BG1_EFF ? 1 : 0}] $BG1_EFF] \
  [list {} $BG_SEED [list class bgcls] [list flavor [list bgcls *]] \
        [list class bgcls] 1 {{gds gds 1}}]

# --- BG2  THE CLASS FIELD, AND AN UNKNOWN LIST NAME -------------------------
## The half of issue 1277 ruling DD-8 KEPT: a flavor entry carries its class,
## and `effective` refuses to be answered by another class's flavors. An
## accessor that dropped that check would widen exactly the hole DD-8 left
## standing, and it would do it silently, because the glob would still match.
catch {op_param_lists::reset}
ol_ans ::op_param_lists::set_class bgndev bgcls
ol_ans ::op_param_lists::set_list flavor {othercls *bgn*} annotation {{gm gm 1}}
set BG2_OTHER   [ol_ans ::op_param_lists::governs bgcls annotation $BG_CELL]
set BG2_OTHEREFF [ol_ans ::op_param_lists::effective bgcls annotation $BG_CELL]
set BG2_BADLIST [ol_ans ::op_param_lists::governs bgcls nosuchlist $BG_CELL]
ol_ans ::op_param_lists::set_list flavor {bgcls *bgn*} annotation {{id ids 0}}
set BG2_MINE [ol_ans ::op_param_lists::governs bgcls annotation $BG_CELL]
set BG2_MISS [ol_ans ::op_param_lists::governs bgcls annotation bgp.sym]
check {BG2 governs honours the flavor key's CLASS field - a {othercls *bgn*} entry never answers a bgcls query, and effective agrees by still answering the seed - it answers {} for a list name that is not a list name, and it answers {} for a cell no glob matches} \
  [list $BG2_OTHER $BG2_OTHEREFF $BG2_BADLIST $BG2_MINE $BG2_MISS] \
  [list {} $BG_SEED {} [list flavor [list bgcls *bgn*]] {}]

catch {op_param_lists::reset}
catch {op_annot::register bgndev {}}

# ============================================================================
# SECTION BE — ITEM B5: WHAT THE BUTTON COLUMN DOES TO THIS STORE
# ============================================================================
# ⚠ WRITTEN RED, BEFORE ANY PRODUCTION LINE OF B5 EXISTED. Every row below was
# run against HEAD 79f163cb and every one failed for the same single reason:
# `rdw::button` is not a command, so nothing ever reaches this file's editing
# path. The ONE exception is BE0, the fixture's own control, which is green
# before the change and proves nothing except that no row below is vacuous.
#
# ⚠ THIS SECTION EXISTS BECAUSE THE OTHER HALF OF B5 IS FENCED IN THE WINDOW's
# SUITE, AND NEITHER HALF SEES THE OTHER. test_rdw_window_1245.tcl's section BT
# drives every button and asserts what the STORE holds afterwards; it never
# writes a settings file, because it runs with pwd at the repo root and
# `conf_path project` is `[pwd]/.xschem/...` (hard rule 6). The FILE half —
# Save's path, Save's report, DD-7's read-modify-write, and the two descriptor
# keys DD-6 splits — belongs here, where section T's `cd` + `USER_CONF_DIR`
# isolation idiom already lives.
#
# WHAT B5 PUTS ON THIS STORE, and which ruling each row is:
#   BE1  a reorder made through the buttons survives write -> reset -> load
#   BE2  DD-6/DD-7: a CLASS-scope edit reaches EVERY type of the class, not
#        only the one the user pressed on, and writes BOTH descriptor keys
#   BE3  DD-4 as corrected by DD-6: Delete is a DISPLAY decision. The row it
#        removed is still saved by the deck and still computed by the run
#   BE4  Save writes `conf_path project` and NAMES it, with the class field on
#        the flavor row (DD-8's half of issue 1277 that still stands)
#   BE5  DD-7: a row the user typed and a row this build cannot parse both
#        survive a Save, and the OTHER tier's file is not touched at all
#   BE6  a refused Save repeats the STORE's own sentence rather than inventing
#        a second wording for the same fact (issue 1276's reports)
#
# ⚠ THE FIXTURE IS TWO TYPE TOKENS IN ONE CLASS, WHICH IS THE nmos/pmos SHAPE.
# MEASURED on this binary: `op_param_lists::apply b5ndev` re-registers b5ndev
# and leaves b5pdev with NO `shown` key at all — so a Save that applied only
# the subject's own token would leave every sibling device on the sheet drawing
# the old list. Row BE2 is that measurement as a fence. And the first triple is
# `{id ids 0}`, IHP's shape, label != param: the pane prints `ids` and the store
# holds `id`, and a lookup by label round-trips sky130 and gf180 and silently
# misses IHP.
#
# ⚠ IT RESTORES pwd AND ::USER_CONF_DIR. Row H1 below asserts both, and asserts
# that no `.xschem` directory was dropped in the repo root.
# ============================================================================

set BE_ROOT [file join $scratch b5be]
file mkdir $BE_ROOT
proc be_mksym {path type} {
  set fd [open $path w]
  puts $fd "v {xschem version=3.4.5 file_version=1.2}"
  puts $fd "G {}"
  puts $fd "K {type=$type"
  puts $fd {format="@spiceprefix@name @pinlist @model"}
  puts $fd "template=\"name=M1 model=$type spiceprefix=X\""
  puts $fd "}"
  puts $fd "V {}"
  puts $fd "S {}"
  puts $fd "E {}"
  puts $fd "L 4 -20 -20 20 -20 {}"
  puts $fd "B 5 -22.5 -12.5 -17.5 -7.5 {name=d dir=inout}"
  puts $fd "T {@name} 0 -40 0 0 0.2 0.2 {}"
  close $fd
}
set BE_SYMN [file join $BE_ROOT b5n.sym]
set BE_SYMP [file join $BE_ROOT b5p.sym]
be_mksym $BE_SYMN b5ndev
be_mksym $BE_SYMP b5pdev
set BE_SCH [file join $BE_ROOT b5.sch]
set _fd [open $BE_SCH w]
puts $_fd "v {xschem version=3.4.5 file_version=1.2}
G {}
V {}
S {}
E {}
C \{$BE_SYMN\} 300 -300 0 0 \{name=M1\}
C \{$BE_SYMP\} 300 -120 0 0 \{name=M2\}"
close $_fd

set BE_LOAD [catch {xschem load $BE_SCH}]
## `\@m.` is escaped: the unescaped form is swallowed by `xschem translate` and
## yields `m1`, and the seam then answers `state ok` with an empty union — the
## fifth silence over a device that has numbers.
set BE_DESC [list devpath {\@m.@path@name} \
                  params {{id ids 0} {gm gm 1} {gds gds 1}}]
ol_ans ::op_annot::register b5ndev $BE_DESC
ol_ans ::op_annot::register b5pdev $BE_DESC
set BE_CELL1 [expr {[catch {xschem getprop instance M1 cell::name} _c] ? {} : $_c}]
set BE_CELL2 [expr {[catch {xschem getprop instance M2 cell::name} _c] ? {} : $_c}]
set BE_SEED {{id ids 0} {gm gm 1} {gds gds 1}}
set BE_CARDS3 [list ".save @m.m1\[ids\]" ".save @m.m1\[gm\]" ".save @m.m1\[gds\]"]

proc be_reset {} {
  ol_ans ::op_param_lists::reset
  ol_ans ::op_param_lists::set_class b5ndev b5cls
  ol_ans ::op_param_lists::set_class b5pdev b5cls
  ol_ans ::op_param_lists::said_clear
  ol_ans ::op_annot::register b5ndev $::BE_DESC
  ol_ans ::op_annot::register b5pdev $::BE_DESC
  return {}
}
## The pane, as section BT of the window suite builds it: M1 pushed FIRST so
## the M2 block sits on top and every row below targets a line in the OLDER
## block. MEASURED layout — 9 is `ids`, 10 is `gm`, 11 is `gds`.
proc be_blk {inst dp pairs} {
  set ans [dict create devices [list $dp $pairs] absent {} nonfinite {} \
                       complete 0 state ok]
  set ctx [dict create header "$inst:/" devpath $dp simtype op instname $inst \
                       sim ngspice]
  return [ol_ans ::rdw::format_answer $ans $ctx]
}
proc be_blocks {} {
  set ::rdw::blocks {}
  ol_ans ::rdw::push [be_blk M1 @m.m1 {{ids 1.2e-05} {gm 3.4e-05} {gds 5.6e-06}}]
  ol_ans ::rdw::push [be_blk M2 @m.m2 {{ids 9.9e-06}}]
  return {}
}
proc be_say {} { return [expr {[info exists ::rdw::statusmsg] ? $::rdw::statusmsg : {NOVAR}}] }
proc be_press {id} {
  ol_ans ::rdw::status {}
  ol_ans ::rdw::button $id
  return [be_say]
}
proc be_ok1 {m needle} {
  if {$m eq {} || $m eq {NOVAR} || [string match {NOPROC*} $m]} { return 0 }
  if {[string first "\n" $m] >= 0} { return 0 }
  return [expr {[string first $needle $m] >= 0 ? 1 : 0}]
}
proc be_eff {ln {cell {}}} { return [ol_ans ::op_param_lists::effective b5cls $ln $cell] }

## THE DIALOG STUB — `rename`, NEVER `proc` (test_ase_bus_bits_0159.tcl:129).
## Guarded, because in the RED state there is nothing to rename.
set ::be_dlg_answer {}
if {[llength [info commands ::rdw::scope_dialog]]} {
  rename ::rdw::scope_dialog ::rdw::be_real_scope_dialog
}
proc ::rdw::scope_dialog {args} { return $::be_dlg_answer }

set BE_OLDPWD2 [pwd]
set BE_OLDUCD2 $::USER_CONF_DIR
set BE_HOME [file join $BE_ROOT home]
file mkdir $BE_HOME

## ⚠ THE TWO RENDERED LINES IN THIS ROW'S GOLDEN MOVED WITH ITEM R5 (issue
## 1341) AND THE ROW'S SUBJECT DID NOT.  The RDW prints parameter values in
## engineering notation now, through `op_annot::eng_or_blank`, the same proc
## `op_annot::text` puts on the sheet - so the pane line that used to read
## `    ids : 1.2e-05` reads `    ids : 12u`.  This row still asks only that the
## fixture is live and that `ids` is on line 9 and `gds` on line 11; what the
## values LOOK like is fenced in section EN of tests/headless/test_rdw_window_1245.tcl.
be_reset
be_blocks
check {BE0 CONTROL the fixture is live: two type tokens in ONE class from two different cell files, an IHP-shaped seed whose first triple has label != param, a two-block pane whose older block puts `ids` on line 9 and `gds` on line 11, and three deck cards - without this every row below could pass by touching nothing} \
  [list $BE_LOAD [ol_ans ::op_annot::type M1] [ol_ans ::op_annot::type M2] \
        [ol_ans ::op_param_lists::class b5ndev] [ol_ans ::op_param_lists::class b5pdev] \
        [be_eff annotation] [ol_ans ::op_param_lists::owns class b5cls annotation] \
        [expr {$BE_CELL1 ne {} && $BE_CELL1 ne $BE_CELL2 ? 1 : 0}] \
        [llength $::rdw::blocks] \
        [lindex [lindex [lindex $::rdw::blocks 1] 3] 1] \
        [lindex [lindex [lindex $::rdw::blocks 1] 5] 1] \
        [ol_ans ::op_annot::_cards_for M1 {}]] \
  [list 0 b5ndev b5pdev b5cls b5cls $BE_SEED 0 1 2 \
        {    ids : 12u} {    gds : 5.6u} $BE_CARDS3]

# --- BE1  THE REORDER SURVIVES SAVE AND RELOAD -------------------------------
## The acceptance sentence, in one process: two Up presses, the window's own
## Save, then a full reset and a read of the file that Save wrote.
## ⚠ THE RESET LEG IS NOT DECORATION. `reset` restores the DEFAULT class map, so
## `seed b5cls` answers {} afterwards and `effective` answers {} with it. A row
## that skipped that leg would pass against a store that never forgot anything
## and never actually read the file back.
set BE1_PROJ [file join $BE_ROOT p1]
file mkdir [file join $BE1_PROJ .xschem]
cd $BE1_PROJ
set ::USER_CONF_DIR $BE_HOME
be_reset
be_blocks
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 11
ol_ans ::rdw::button up
## ⚠ THE ROW IS CURSORED ONCE AND PRESSED TWICE, WHICH IS THE USER'S ACTUAL
## GESTURE (item R2, issue 1338).  This used to re-`set_row 11` before the
## second press, because until R2 an accepted reorder left ::rdw::blocks
## byte-identical and `gds` stayed on line 11.  The pane follows the store now
## and the cursor follows the ROW, so `gds` is on line 10 after the first press
## and a second `set_row 11` would press Up on `gm` instead -- MEASURED, it
## produced {ids gm gds} and this row's own expectation is what caught it.
## The assertion below is unchanged.
ol_ans ::rdw::button up
set BE1_ORDER [be_eff annotation]
set BE1_SAY [be_press save]
set BE1_PATH [ol_ans ::op_param_lists::conf_path project]
set BE1_EXISTS [expr {[file isfile $BE1_PATH] ? 1 : 0}]
ol_ans ::op_param_lists::reset
set BE1_GONE [be_eff annotation]
set BE1_RELOAD [ol_ans ::op_param_lists::load_conf $BE1_PATH]
set BE1_BACK [be_eff annotation]
cd $BE_OLDPWD2
check {BE1 THE ACCEPTANCE ROW: two Up presses through the button column reorder the class list, the window's own Save writes the project file, and after a full reset - which really does forget it, the seed answers nothing - a read of that file hands the SAME order back} \
  [list $BE1_ORDER $BE1_EXISTS $BE1_GONE $BE1_RELOAD $BE1_BACK \
        [expr {$BE1_PATH eq [file join $BE1_PROJ .xschem op_param_lists.conf] ? 1 : 0}]] \
  [list {{gds gds 1} {id ids 0} {gm gm 1}} 1 {} 1 \
        {{gds gds 1} {id ids 0} {gm gm 1}} 1]

# --- BE2  A CLASS EDIT REACHES THE WHOLE CLASS, AND WRITES BOTH KEYS ---------
## DD-6: `params` is the UNION the run computes, the display key is what the
## sheet draws. MEASURED on this binary: `apply b5ndev` alone leaves b5pdev
## with NO display key at all, so a button that applied only the subject's own
## `type=` token would leave every sibling on the sheet drawing the old list.
be_reset
be_blocks
set ::be_dlg_answer {scope broad list annotation}
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 11
set BE2_SAY [be_press delete]
check {BE2 a class-scope Delete writes BOTH descriptor keys for BOTH type tokens of the class - `params` the union the run computes and the display key the sheet draws - so the sibling type is not left drawing the old list} \
  [list [ol_ans ::op_param_lists::owns class b5cls annotation] \
        [ol_ans ::op_param_lists::get_list class b5cls annotation] \
        [ol_dkey b5ndev params] [ol_dkey b5ndev shown] \
        [ol_dkey b5pdev params] [ol_dkey b5pdev shown]] \
  [list 1 {{id ids 0} {gm gm 1}} \
        $BE_SEED {{id ids 0} {gm gm 1}} \
        $BE_SEED {{id ids 0} {gm gm 1}}]

# --- BE3  DELETE IS A DISPLAY DECISION, NEVER A SAVE DECISION ---------------
## DD-4 as corrected by DD-6. `gds` has just been deleted from the annotation
## list and is still in the summary list (unowned, so the PDK seed answers), so
## the deck must still ask for it: three cards, not two. A Delete that narrowed
## `params` would take the row out of the deck AND render the summary list's
## own row permanently blank, on a schematic, with nothing said anywhere.
check {BE3 the row Delete removed is still SAVED and still COMPUTED: _cards_for emits all three cards including the deleted one, `params` still carries it, and only the display key drops it - Delete stops the sheet drawing a row, never the simulator computing it} \
  [list [ol_ans ::op_annot::_cards_for M1 {}] \
        [llength [ol_dkey b5ndev params]] \
        [llength [ol_dkey b5ndev shown]] \
        [lsearch -exact [ol_dkey b5ndev params] {gds gds 1}] \
        [lsearch -exact [ol_dkey b5ndev shown] {gds gds 1}]] \
  [list $BE_CARDS3 3 2 2 -1]

# --- BE3b  THE SECOND PRESS. THIS IS THE ROW ITEM B5 DIED ON ----------------
## ⚠ NO RESET BETWEEN BE3 AND THIS ROW, AND THAT IS THE ENTIRE POINT (issue
## 1314). `be_reset` re-registers the descriptor, so a reset here would put the
## PDK's declaration back and the second press could never reach the state that
## refuted item B5. BE3 removed `gds` from the ANNOTATION list; this row removes
## the SAME parameter from the SUMMARY list, which is the moment BOTH lists are
## owned and the union of the two no longer names it.
##
## WHAT B5 MEASURED, AND WHAT DD-13 CHANGED. Before ruling DD-13 the descriptor
## carried TWO lists and `seed` read `params` -- the very field `apply`
## overwrites -- so two broad Deletes destroyed the PDK's own declaration, the
## `.save` card went with it, and Add could not put the row back because there
## was no triple left anywhere to re-add. B2e split off the declaration key, and
## `_merge_declared` now re-enters every declared row into `params` LAST, so all
## four halves must hold: the deck still asks for `gds`, `params` still carries
## it, `seed` is byte-identical to what the PDK registered, and Add is ACCEPTED.
##
## ⚠ Add finds its triple through `_find_triple`, whose last DECLARED lookup is
## `seed $cls`. Neither list names `gds` any more, so this Add reaches the
## declaration and nothing else -- which is precisely why it is the fence for
## DD-13 and not merely for Add.
## ⚠ AND ISSUE 1372's FOURTH LOOKUP CANNOT REACH THIS ROW, WHICH IS WHY IT DID
## NOT MOVE.  `rdw::_run_triple` runs only when all three declared sources are
## silent; the declaration answers here, so it wins as it always did.  This row
## would keep its verdict even if it did run -- no raw is loaded in this suite
## and `ase::op_vector_for` catches the raise -- but the reason the row is
## still a DD-13 fence is the ORDER, not the absence of a database.
set ::be_dlg_answer {scope broad list summary}
ol_ans ::rdw::set_list summary
ol_ans ::rdw::set_row 11
## ⚠ AND THREE OF ITS LEGS READ `shown`, WHICH IS THE HALF THAT WAS MISSING
## (item B5-a). MEASURED: with `rdw::_apply_now` renamed away and replaced by
## `proc rdw::_apply_now {subject} {}` -- so `apply` never runs and
## `_merge_declared` never runs -- EVERY OTHER LEG OF THIS ROW WAS
## BYTE-IDENTICAL. `_cards_for`, `params`, `declared` and `seed` are all
## satisfied by the descriptor AS THE PDK REGISTERED IT, so the row could not
## tell "the declaration re-entered last" from "nothing happened at all" --
## which is precisely the ruling DD-13 mechanism it is named for. A fence that
## survives the deletion of its own subject is this batch's own recurring
## failure, met for the eighth time.
## `shown` is written by `op_param_lists::apply` and by nothing else
## (op_param_lists.tcl:319 says so in the store's own words), so a stubbed
## `_apply_now` cannot produce it and the registration list cannot satisfy it.
## Both type tokens, because a class edit that reached only the subject's own
## token would leave every sibling on the sheet drawing the old list.
set BE3B_SAY   [be_press delete]
set BE3B_CARDS [ol_ans ::op_annot::_cards_for M1 {}]
set BE3B_PARAM [ol_dkey b5ndev params]
set BE3B_DECL  [ol_dkey b5ndev declared]
set BE3B_SEED  [ol_ans ::op_param_lists::seed b5cls]
set BE3B_SUM   [ol_ans ::op_param_lists::get_list class b5cls summary]
set BE3B_SHOWN_N [ol_dkey b5ndev shown]
set BE3B_SHOWN_P [ol_dkey b5pdev shown]
set ::be_dlg_answer {scope broad list annotation}
ol_ans ::rdw::set_list summary
ol_ans ::rdw::set_row 11
set BE3B_ADD [be_press add]
set BE3B_ANN [ol_ans ::op_param_lists::get_list class b5cls annotation]
set BE3B_SHOWN_N2 [ol_dkey b5ndev shown]
check {BE3b THE SECOND PRESS, WITH NO RESET IN BETWEEN - the row item B5 died on: with `gds` now deleted from BOTH lists the deck STILL emits its .save card, `params` still carries the triple because the declaration re-enters last, `seed` is byte-identical to what the PDK registered, an Add of that same parameter is ACCEPTED because the declaration is still there to re-add it from, and the DISPLAY key really moved on both type tokens - a key only `apply` writes, so this row can no longer be satisfied by the descriptor as the PDK registered it} \
  [list $BE3B_SUM $BE3B_CARDS \
        [expr {[lsearch -exact $BE3B_PARAM {gds gds 1}] >= 0 ? 1 : 0}] \
        $BE3B_DECL $BE3B_SEED \
        [be_ok1 $BE3B_ADD gds] $BE3B_ANN \
        $BE3B_SHOWN_N $BE3B_SHOWN_P $BE3B_SHOWN_N2] \
  [list {{id ids 0} {gm gm 1}} $BE_CARDS3 1 $BE_SEED $BE_SEED 1 \
        {{id ids 0} {gm gm 1} {gds gds 1}} \
        {{id ids 0} {gm gm 1}} {{id ids 0} {gm gm 1}} \
        {{id ids 0} {gm gm 1} {gds gds 1}}]

# --- BE4  SAVE NAMES THE FILE IT WROTE --------------------------------------
## Spec 4.4 and the PLAN's B3 section both require the exact path in the
## window's own status line: a Save that says "saved" and wrote somewhere else
## is issue 1276 wearing a success message.
## And the flavor row carries its CLASS field - the half of issue 1277 that
## still stands after DD-8 deleted the ranking.
set BE4_PROJ [file join $BE_ROOT p4]
file mkdir [file join $BE4_PROJ .xschem]
cd $BE4_PROJ
set ::USER_CONF_DIR $BE_HOME
be_reset
be_blocks
set ::be_dlg_answer [list scope narrow list annotation]
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 11
ol_ans ::rdw::button delete
set BE4_SAY [be_press save]
set BE4_PATH [ol_ans ::op_param_lists::conf_path project]
set BE4_TXT [ol_slurp $BE4_PATH]
cd $BE_OLDPWD2
check {BE4 Save writes exactly conf_path project and the window NAMES that exact path in its status line, and the flavor rows it wrote carry the class field, the cell-name glob, the list name and all three fields of every triple} \
  [list [expr {[file isfile $BE4_PATH] ? 1 : 0}] \
        [expr {$BE4_PATH eq [file join $BE4_PROJ .xschem op_param_lists.conf] ? 1 : 0}] \
        [be_ok1 $BE4_SAY $BE4_PATH] \
        [ol_lines_eq $BE4_TXT "list flavor b5cls $BE_CELL1 annotation"] \
        [ol_lines_eq $BE4_TXT "param flavor b5cls $BE_CELL1 annotation id ids 0"] \
        [ol_lines_eq $BE4_TXT "param flavor b5cls $BE_CELL1 annotation gm gm 1"] \
        [ol_lines_eq $BE4_TXT "param flavor b5cls $BE_CELL1 annotation gds gds 1"] \
        [ol_lines_eq $BE4_TXT {version 2}]] \
  {1 1 1 1 1 1 0 1}

# --- BE5  DD-7: SAVE PRESERVES WHAT IT DID NOT CHANGE ------------------------
## Two crews serialized a merged model here and BOTH DELETED ROWS THE USER HAD
## TYPED. The shape that cannot fail that way is a read-modify-write of ONE
## tier's own file, so this row attacks both halves of it:
##   * a row this build CANNOT PARSE (a `param` row whose kind is not an
##     integer) survives byte for byte - you cannot delete a row you never
##     parsed into a model;
##   * the OTHER tier's file is not touched at all, by md5 of its bytes. Item
##     B2a exported the author's user-global map into the team's project file
##     and no row saw it.
## ⚠ THE UNPARSEABLE ROW NAMES A KEY THIS SESSION NEVER TOUCHES. A row under a
## key the session DID change is legitimately rewritten, so using one would
## have fenced nothing.
set BE5_PROJ [file join $BE_ROOT p5]
file mkdir [file join $BE5_PROJ .xschem]
set BE5_HOME [file join $BE_ROOT home5]
file mkdir $BE5_HOME
set BE5_PFILE [file join $BE5_PROJ .xschem op_param_lists.conf]
set BE5_UFILE [file join $BE5_HOME op_param_lists.conf]
ol_conf $BE5_PFILE {
  {# a comment the user typed, and nobody may rewrite}
  {version 2}
  {param class zzother annotation lbl prm notanint}
}
ol_conf $BE5_UFILE {
  {version 2}
  {param class zzuser annotation ulbl uprm 0}
}
set BE5_U0 [ol_hex $BE5_UFILE]
cd $BE5_PROJ
set ::USER_CONF_DIR $BE5_HOME
be_reset
be_blocks
set ::be_dlg_answer {scope broad list annotation}
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 11
ol_ans ::rdw::button delete
ol_ans ::rdw::button save
set BE5_TXT [ol_slurp $BE5_PFILE]
set BE5_U1 [ol_hex $BE5_UFILE]
cd $BE_OLDPWD2
check {BE5 DD-7 a Save of the project tier preserves what it did not change: the comment the user typed and the row this build cannot parse both survive byte for byte, the row the session DID change is written, and the OTHER tier's file is not touched at all} \
  [list [ol_lines_eq $BE5_TXT {# a comment the user typed, and nobody may rewrite}] \
        [ol_lines_eq $BE5_TXT {param class zzother annotation lbl prm notanint}] \
        [ol_lines_eq $BE5_TXT {param class b5cls annotation id ids 0}] \
        [ol_lines_eq $BE5_TXT {param class b5cls annotation gm gm 1}] \
        [ol_lines_eq $BE5_TXT {param class b5cls annotation gds gds 1}] \
        [expr {$BE5_U1 eq $BE5_U0 ? 1 : 0}]] \
  {1 1 1 1 0 1}

# --- BE6  A REFUSED SAVE REPEATS THE STORE'S OWN SENTENCE -------------------
## Issue 1276's own case: the target is a DIRECTORY, so `write_conf` returns 0
## with a report and writes nothing. The window must SAY the store's sentence,
## not invent a second wording for the same fact - two wordings for one failure
## is how a user learns to distrust both - and it must one-line it, because the
## status line is an `entry -textvariable` and the store's reports interpolate
## caught errors.
set BE6_PROJ [file join $BE_ROOT p6]
file mkdir [file join $BE6_PROJ .xschem op_param_lists.conf]
cd $BE6_PROJ
set ::USER_CONF_DIR $BE_HOME
be_reset
be_blocks
set ::be_dlg_answer {scope broad list annotation}
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 11
ol_ans ::rdw::button delete
ol_ans ::op_param_lists::said_clear
set BE6_SAY [be_press save]
set BE6_SAID [ol_saidtext]
set BE6_PATH [ol_ans ::op_param_lists::conf_path project]
cd $BE_OLDPWD2
check {BE6 a Save the store refuses reports the STORE's own sentence, one-lined into the status entry, and invents no second wording for the same fact - and nothing was written inside the directory that was in the way} \
  [list [expr {$BE6_SAY ne {} && $BE6_SAY ne {NOVAR} ? 1 : 0}] \
        [expr {[string first "\n" $BE6_SAY] < 0 ? 1 : 0}] \
        [be_ok1 $BE6_SAY {it is a directory, not a settings file}] \
        [expr {$BE6_SAID ne {} && [string first [string range $BE6_SAID 0 40] $BE6_SAY] >= 0 ? 1 : 0}] \
        [llength [glob -nocomplain -directory $BE6_PATH *]]] \
  {1 1 1 1 0}

# --- BE7  A REORDER REACHES THE SHEET AT ONCE, NOT ON THE NEXT PRESS --------
## ⚠ THIS ROW CONTRADICTS THE PRESERVED PATCH ON PURPOSE, AND THE MEASUREMENT
## IS WHY. The patch deferred the redraw after an Up or a Down and said so on
## screen - "The drawn order follows on the next Add, Delete or reload (issue
## 1312)". Issue 1312 is FIXED (ruling DD-13, item B2e): `seed` reads the
## declaration, so a reorder can no longer leak through the seed into the
## summary list nobody owns, and `_show_set` filters the union in union order
## with the annotation list first. The deferral's stated cost no longer exists,
## and a status line citing a fixed issue as its reason is a false statement on
## a screen the user is reading.
##
## So Up applies like Delete and Add: the display key moves for EVERY type
## token of the class - the nmos/pmos shape - and `params` is unchanged as a
## SET, because a reorder adds and removes nothing.
##
## ⚠ THE LAST THREE LEGS ARE ITEM B5-3's, AND THEY ARE THE ACCEPTANCE PROOF
## NOTHING ELSE IN THIS SUITE ASSERTS. Row BE8 fences `_cards_for` on the
## REFUSED path -- the press that never happened cannot have cost a card. The
## brief's own proof is about the press that DID happen: after an ACCEPTED Up,
## the deck must still ask for exactly the same set of values. MEASURED, and
## the measurement is why this is a SET comparison and not a byte comparison:
## `apply` writes the reordered union back into `params` (row BE7's own fourth
## leg golds that) and `_cards_for` emits one card per row IN `params` ORDER,
## so the card LIST is reordered with it -- {gm ids gds} where it was
## {ids gm gds}. Ruling DD-4/DD-6 is about what the simulator is asked to
## COMPUTE, and a `.save` deck is a set: no card is lost, none is invented, and
## the order of `.save` lines has no meaning to ngspice. A byte comparison here
## would fence the ORDER, which is the one thing Up exists to change.
be_reset
be_blocks
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 10
set BE7_CARDS0 [ol_ans ::op_annot::_cards_for M1 {}]
set BE7_SAY [be_press up]
set BE7_CARDS1 [ol_ans ::op_annot::_cards_for M1 {}]
check {BE7 an Up press writes the display key immediately and for BOTH type tokens of the class, so the sheet follows a reorder without waiting for an Add, a Delete or a reload - `params` still holds the same three rows because a reorder adds and removes nothing, the status line no longer cites issue 1312 as a reason to defer, and the deck STILL ASKS FOR EVERY ONE OF THE THREE VALUES IT ASKED FOR BEFORE THE PRESS} \
  [list [ol_ans ::op_param_lists::get_list class b5cls annotation] \
        [ol_dkey b5ndev shown] [ol_dkey b5pdev shown] \
        [ol_dkey b5ndev params] \
        [expr {[be_ok1 $BE7_SAY gm] && [string first {1312} $BE7_SAY] < 0 \
               && [string first {reload} $BE7_SAY] < 0 ? 1 : 0}] \
        $BE7_CARDS0 [llength $BE7_CARDS1] \
        [expr {[lsort $BE7_CARDS1] eq [lsort $BE7_CARDS0] ? 1 : 0}]] \
  [list {{gm gm 1} {id ids 0} {gds gds 1}} \
        {{gm gm 1} {id ids 0} {gds gds 1}} \
        {{gm gm 1} {id ids 0} {gds gds 1}} \
        {{gm gm 1} {id ids 0} {gds gds 1}} 1 \
        $BE_CARDS3 3 1]

# --- BE8  A REORDER CANNOT BECOME A DELETION (issue 1323) --------------------
## RULINGS DD-4 AND DD-6, THROUGH THE REAL BUTTON COLUMN AND IN THE
## SIMULATOR'S OWN UNITS. `op_annot::register` accepts a declaration carrying
## two triples that share a LABEL; `seed` returns it undeduped and `effective`
## hands it to the reorder as a THREE-row base, but `set_list` keeps one entry
## per label (issue 1288's ruling) -- so an UP PRESS used to store a TWO-row
## list and `op_annot::_cards_for` stopped emitting a `.save` card the deck was
## asking for. MEASURED at HEAD with no button code at all. An Up press is not
## even a Delete, and DD-4/DD-6 say a display decision NEVER changes what the
## simulator is asked to save.
##
## ⚠ THE ROW ASSERTS THE LOSS IT PREVENTS, NOT JUST THE REFUSAL: `effective` is
## byte-identical afterwards, NOTHING is owned, and all THREE cards are still
## there. Delete the `reduce_why` call from `rdw::_edit` and this row reds -
## the store still reduces, because `set_list`'s ruled behaviour did not move.
##
## ⚠ THE FIXTURE IS ASSIGNED INTO `::op_annot::desc` DIRECTLY, AND THAT IS ROW
## N9c's OWN SANCTIONED TECHNIQUE, NOT A DODGE (item B5-3). Ruling DD-15 shuts
## `op_annot::register` against exactly this declaration -- section DL above is
## that refusal -- so this row can no longer reach its subject through the
## front door, and it is not ABOUT that door: it is about what the BUTTON does
## when such a list is already live, which a fixture, an older session's stored
## state, or any code assigning the array can still produce. `_params` falls
## back to `params` when `declared` is absent (row N9c golds that fallback), so
## `seed`, `effective` and `_cards_for` all measure exactly what they measured
## before, and `reduce_why` stays as the SECOND door. One rule, two doors.
be_reset
set BE8_DUP {{id ids 0} {id vgs 2} {gm gm 1}}
set BE8_DESC [list devpath {\@m.@path@name} params $BE8_DUP]
set ::op_annot::desc(b5ndev) $BE8_DESC
set ::op_annot::desc(b5pdev) $BE8_DESC
set ::rdw::blocks {}
ol_ans ::rdw::push [be_blk M1 @m.m1 {{ids 1.2e-05} {vgs 0.5} {gm 3.4e-05}}]
ol_ans ::rdw::push [be_blk M2 @m.m2 {{ids 9.9e-06}}]
set BE8_BASE  [be_eff annotation]
set BE8_CARDS0 [ol_ans ::op_annot::_cards_for M1 {}]
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 11
set BE8_SAY [be_press up]
set BE8_AFTER [be_eff annotation]
set BE8_CARDS1 [ol_ans ::op_annot::_cards_for M1 {}]
check {BE8 A REORDER CANNOT BECOME A DELETION (issue 1323, rulings DD-4 and DD-6): with a duplicate-label declaration live the Up press is REFUSED in one line that names the Up button and the repeated label, the annotation list is byte-identical to the base, nothing is owned, and all three .save cards are still standing - the row the store would have dropped is still asked for} \
  [list $BE8_BASE [llength $BE8_BASE] \
        [expr {$BE8_SAY ne {} && $BE8_SAY ne {NOVAR} ? 1 : 0}] \
        [expr {[string first "\n" $BE8_SAY] < 0 ? 1 : 0}] \
        [be_ok1 $BE8_SAY {Up:}] [be_ok1 $BE8_SAY {"id"}] \
        [ol_ans ::op_param_lists::owns class b5cls annotation] \
        [expr {$BE8_AFTER eq $BE8_BASE ? 1 : 0}] \
        $BE8_CARDS0 [expr {$BE8_CARDS1 eq $BE8_CARDS0 ? 1 : 0}] \
        [llength $BE8_CARDS1]] \
  [list {{id ids 0} {id vgs 2} {gm gm 1}} 3 1 1 1 1 0 1 \
        [list ".save @m.m1\[ids\]" ".save @m.m1\[vgs\]" ".save @m.m1\[gm\]"] 1 3]

ol_ans ::op_annot::register b5ndev $BE_DESC
ol_ans ::op_annot::register b5pdev $BE_DESC

# --- BE9  SAVE SAYS WHICH TIER IT REALLY WROTE (issue 1325) ------------------
## `conf_path project` is `[pwd]/.xschem/op_param_lists.conf` and `conf_path
## user` is `$USER_CONF_DIR/op_param_lists.conf`. AT THE ORDINARY LAUNCH CWD -
## `$HOME`, which is how xschem is normally started - THOSE TWO ARE THE SAME
## FILE. `load` already knows it and dedupes with `file normalize`; the WRITER
## did not, so a Save that reported a project write rewrote the USER-GLOBAL
## settings of every design on the machine, and ruling DD-7's "a write touches
## one tier's own file" went vacuous in the case a user meets first.
##
## ⚠ THIS ROW DRIVES BOTH ARMS, SO NEITHER CAN PASS VACUOUSLY: a colliding
## configuration where the sentence MUST appear, and a genuinely distinct
## project directory where it MUST NOT. A note that were always emitted would
## red the second arm; one that were never emitted reds the first.
##
## ⚠ ISSUE 1325's OWN CLAIM ABOUT ROW BE5 IS WRONG AND IS NOT COPIED. BE5 builds
## `$BE_ROOT/p5/.xschem` and `$BE_ROOT/home5`, which are genuinely distinct, so
## it already fences what its title says. The gap was that NO row exercised the
## COLLIDING configuration on the WRITE path.
##
## ⚠ AND WHICH TIER SAVE WRITES IS NOT CHANGED HERE. Issue 1273 - "which
## directory IS the project" - is a live rule debt on the owed ledger and is
## THE USER'S to settle; this item's job is to make the code honest about which
## tier it wrote, whatever that tier turns out to be.
set BE9_SAME [file join $BE_ROOT same9]
file mkdir [file join $BE9_SAME .xschem]
cd $BE9_SAME
set ::USER_CONF_DIR [file join $BE9_SAME .xschem]
be_reset
be_blocks
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 11
ol_ans ::rdw::button up
set BE9_SAY [be_press save]
set BE9_PATH [ol_ans ::op_param_lists::conf_path project]
set BE9_TIERS [ol_ans ::op_param_lists::conf_tiers $BE9_PATH]
cd $BE_OLDPWD2

set BE9_PROJ [file join $BE_ROOT p9]
file mkdir [file join $BE9_PROJ .xschem]
cd $BE9_PROJ
set ::USER_CONF_DIR $BE_HOME
be_reset
be_blocks
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::set_row 11
ol_ans ::rdw::button up
set BE9_DSAY [be_press save]
set BE9_DPATH [ol_ans ::op_param_lists::conf_path project]
set BE9_DTIERS [ol_ans ::op_param_lists::conf_tiers $BE9_DPATH]
cd $BE_OLDPWD2

## THIRD ARM (item B5-3) — THE SAME QUESTION THROUGH A SYMLINK, WHICH IS THE
## SHAPE THE FIRST TWO ARMS CANNOT REACH.
##
## Issue 1325's fix compared NORMALISED PATH STRINGS, and item B5-a's own
## adversary refuted it here: `file normalize` does not resolve a path's final
## component, so with the project conf a SYMLINK to the user-global file the two
## tiers are DIFFERENT STRINGS and ONE FILE. Before the 1327 fix the Save
## therefore reported `project` alone while the USER-GLOBAL settings of every
## design on the machine were what actually changed — 1325's own title coming
## back through a door its fix did not reach. Section SL fences that in the
## store's units; THIS arm fences it where the user meets it, on the button.
##
## ⚠ AND IT ASSERTS THE WRITE, NOT ONLY THE SENTENCE. `write_conf` resolves the
## link chain first (issue 1276, `_resolve_target`) and writes the RESOLVED
## file, leaving the link intact — so the row checks that the link survived and
## that the bytes really landed on the user-global file. A sentence that named
## the right file over a write that had replaced the link with a regular file
## would be true about nothing.
##
## ⚠ SL0's LESSON, CARRIED: the FIRST leg asserts the symlink was really
## created. A filesystem that refuses one (a Windows share, a container without
## the privilege) then REDS this row instead of skipping it into a silent pass.
set BE9_SD [file join $BE_ROOT link9]
file delete -force $BE9_SD
file mkdir [file join $BE9_SD ucfg]
file mkdir [file join $BE9_SD proj .xschem]
set BE9_LU [file join $BE9_SD ucfg op_param_lists.conf]
set BE9_LP [file join $BE9_SD proj .xschem op_param_lists.conf]
set _be9fd [open $BE9_LU w] ; puts $_be9fd "version 2" ; close $_be9fd
set BE9_LINKED 0
if {![catch {file link -symbolic $BE9_LP $BE9_LU}]} { set BE9_LINKED 1 }
set BE9_LSAY {}
set BE9_LPATH {}
set BE9_LSTR 1
set BE9_LSTILL 0
set BE9_LBYTES 0
if {$BE9_LINKED} {
  cd [file join $BE9_SD proj]
  set ::USER_CONF_DIR [file join $BE9_SD ucfg]
  be_reset
  be_blocks
  ol_ans ::rdw::set_list annotation
  ol_ans ::rdw::set_row 11
  ol_ans ::rdw::button up
  set BE9_LSAY  [be_press save]
  set BE9_LPATH [ol_ans ::op_param_lists::conf_path project]
  ## the two tiers are different STRINGS: a string compare calls them two files.
  set BE9_LSTR [expr {[file normalize [ol_ans ::op_param_lists::conf_path user]] eq
                      [file normalize $BE9_LPATH] ? 1 : 0}]
  cd $BE_OLDPWD2
  set ::USER_CONF_DIR $BE_HOME
  set BE9_LSTILL [expr {![catch {file link $BE9_LP} _l] && $_l ne {} ? 1 : 0}]
  if {![catch {open $BE9_LU r} _fh]} {
    set _t [read $_fh] ; close $_fh
    set BE9_LBYTES [expr {[string first {b5cls} $_t] >= 0 ? 1 : 0}]
  }
}
check {BE9 SAVE SAYS WHICH TIER IT REALLY WROTE (issue 1325), AND STILL DOES THROUGH A SYMLINK (issue 1327): in the colliding configuration - the project directory and the user configuration directory are one directory, which is what the ordinary launch cwd produces - the status line names the file it wrote AND says that file is both tiers, one line; in a genuinely distinct project directory the same Save names its file and that clause is ABSENT, so the note cannot pass by being unconditional; and where the project conf is a SYMLINK to the user-global file - two different strings, one file - the button's Save names its file, still says both tiers, leaves the link a link, and the bytes really land on the user-global file} \
  [list $BE9_TIERS [expr {[file isfile $BE9_PATH] ? 1 : 0}] \
        [be_ok1 $BE9_SAY $BE9_PATH] [be_ok1 $BE9_SAY {both tiers}] \
        [expr {[string first "\n" $BE9_SAY] < 0 ? 1 : 0}] \
        $BE9_DTIERS [expr {[file isfile $BE9_DPATH] ? 1 : 0}] \
        [be_ok1 $BE9_DSAY $BE9_DPATH] [be_ok1 $BE9_DSAY {both tiers}] \
        [expr {$BE9_PATH eq $BE9_DPATH ? 1 : 0}] \
        $BE9_LINKED $BE9_LSTR \
        [be_ok1 $BE9_LSAY $BE9_LPATH] [be_ok1 $BE9_LSAY {both tiers}] \
        [expr {[string first "\n" $BE9_LSAY] < 0 ? 1 : 0}] \
        $BE9_LSTILL $BE9_LBYTES] \
  [list {user project} 1 1 1 1 {project} 1 1 0 0 \
        1 0 1 1 1 1 1]
file delete -force $BE9_SD

# --- the section leaves the tree as it found it ------------------------------
cd $BE_OLDPWD2
set ::USER_CONF_DIR $BE_OLDUCD2
catch {rename ::rdw::scope_dialog {}}
if {[llength [info commands ::rdw::be_real_scope_dialog]]} {
  rename ::rdw::be_real_scope_dialog ::rdw::scope_dialog
}
ol_ans ::op_param_lists::reset
catch {op_annot::register b5ndev {}}
catch {op_annot::register b5pdev {}}
set ::rdw::blocks {}
ol_ans ::rdw::set_list annotation
ol_ans ::rdw::status {}

# ============================================================================
# SECTION PK — ISSUE 1388: THE SETTINGS FILE TAKES THE PDK INTO ACCOUNT
# ============================================================================
# The user's words, 2026-09-07: "When saving config - such as parameter lists
# ... the PDK should be taken into account - user might want something
# different for sky130 and gf180mcu. A given launch, with a set of libraries
# will not have more than one PDK included." They were then shown two shapes
# and RULED: ONE FILE, PDK SECTIONS, `[pdk sky130A]`, and the PDK section beats
# the un-scoped rows.
#
# ⚠ THE CRUX WAS NOT THE GRAMMAR, IT WAS THE IDENTITY, AND THREE OF THE FOUR
# CANDIDATES DIE ON CONTACT. Measured 2026-09-08 by sourcing each of this
# tree's three workarea rcs in a live xschem on :99 and printing what is set:
#
#   workarea      env(PDK)     env(PDK_ROOT)  ::PDK      XSCHEM_LIBRARY_PATH
#   sky130A       sky130A      UNSET          sky130A    {} (EMPTY)
#   gf180mcuD     gf180mcuD    UNSET          UNSET      {} (EMPTY)
#   ihp-sg13g2    ihp-sg13g2   UNSET          UNSET      {} (EMPTY)
#
#   * `env(PDK)` is set by all three, distinct, and is the name a person types.
#   * `env(PDK_ROOT)` is set by NONE of them. sky130A sets a TCL GLOBAL
#     `::PDK_ROOT` = `/home/analog/eda/tools/share/pdk`, the directory that
#     HOLDS pdks — a LOCATION, identical for every PDK in one open_pdks
#     install, so keyed on it every PDK would share one section.
#   * `$::XSCHEM_LIBRARY_PATH` is EMPTY in all three (registry-only Cadence
#     mode sets it so). It does not distinguish the three PDKs; it
#     distinguishes nothing.
#   * THE REGISTERED DESCRIPTORS CANNOT TELL sky130A FROM gf180mcuD, WHICH IS
#     THE USER'S OWN EXAMPLE: both register exactly {nmos pmos} and both
#     declare byte-identical `{id id 0} {gm gm 1} {gds gds 1} {vgs vgs 2}
#     {vth vth 2} {vds vds 2}`. Only IHP differs. The most semantically honest
#     candidate is the one that cannot answer the question that was asked.
#
# ⚠ AND THE HARD PART IS *WHEN*, NOT WHICH. `catch {op_param_lists::load}`
# (xschem.tcl:17550) runs while xschem.tcl is sourced; a workarea is entered
# with `--script <ws>/cadence_style_rc`, which xinit.c:3793 sources AFTER that.
# MEASURED: `env(PDK)` is UNSET at the top of the --script phase, which is
# already later than the load. So the three shipped rcs now DECLARE the PDK
# (`op_param_lists::set_pdk`), which re-reads the two tiers — row PK11 pins
# that wiring, because without it the feature is dead for exactly the three
# PDKs this tree ships and every row below would still be green.
#
# ⚠ WHAT IS NOT HERE, DELIBERATELY. No store key gains a PDK field and nothing
# merges two PDKs: the user's own constraint makes the PDK a PER-PROCESS
# CONSTANT, so a row for another PDK is never parsed into the store at all.
# That is the same structural move DD-7 makes about provenance — you cannot
# leak a row you never read — and it is why `effective`, `governs`, `apply`
# and every existing row are untouched by this item.
#
# ⚠ AND THE VERSION DOES NOT MOVE. Row PK12 pins it: the user's real file says
# `version 2` and is completely correct under this grammar, so a bump would
# report a mismatch at every launch about a file with nothing wrong with it and
# DD-11 would then rewrite their version line for no behavioural reason.

set PK_OLDPDK [ol_ans ::op_param_lists::pdk]
set PK_ROOT [file join $scratch pdk1388]
file mkdir $PK_ROOT
proc pk_conf {name lines} {
  global PK_ROOT
  return [ol_conf [file join $PK_ROOT $name] $lines]
}
## Load a fixture under a named PDK from a clean store, and answer what a
## reader gets. NEVER `load` — these rows are about ONE file, and the two-tier
## reader is section T's subject and the fence's, below.
proc pk_load {conf pdkname args} {
  ol_reset
  ol_ans ::op_param_lists::forget_pdk
  if {$pdkname ne {NONE}} { ol_ans ::op_param_lists::set_pdk $pdkname }
  ol_ans ::op_param_lists::load_conf $conf 0
  set out {}
  foreach a $args { lappend out [ol_ans ::op_param_lists::get_list class $a annotation] }
  return $out
}

## ONE CHILD, ONE CWD, ONE PDK — the only way to ask what a real LAUNCH does.
## `env -u PDK` is how "this launch has no PDK" is expressed to a real process,
## and it must be explicit: inheriting the parent's environment would make the
## no-PDK arm depend on the developer's shell. `2>@1` is deliberate — the
## store's reports go to stderr, so a row that counts what the USER SEES
## (PK14) reads them here and nowhere else. Used by PK14 and by PK20/PK21.
proc pk_child {dir pdkname kid} {
  global OL_BIN
  set sh "cd [list $dir] && exec [list $OL_BIN] --nogui --pipe -q --nolog --script [list $kid]"
  if {$pdkname eq {NONE}} {
    set pre [list env -u PDK]
  } else {
    set pre [list env PDK=$pdkname]
  }
  if {[catch {exec {*}$pre sh -c $sh 2>@1} out]} { return "EXECFAIL:$out" }
  return $out
}
proc pk_field {txt name} {
  if {[regexp "$name=(\[^\n\]*)" $txt -> v]} { return [string trim $v] }
  return "NO$name"
}

## Where did a row land? The line number of the first line carrying <needle>,
## 0 for none — so a row can compare a written row's position against the
## header's rather than trusting a whole-file string compare.
proc pk_lineof {txt needle} {
  set n 0
  foreach l [split $txt "\n"] { incr n ; if {[string first $needle $l] >= 0} { return $n } }
  return 0
}

# --- PK0: the identity, as the shipped workareas actually declare it ---------
# STRUCTURAL, so it reds when a workarea stops declaring rather than when a
# probe happens not to be run. The three greps are the three measurements in
# the header above, taken from the files themselves.
set PK0 {}
foreach _ws {sky130A gf180mcuD ihp-sg13g2} {
  set _rc [ol_slurp [file join $repo $_ws cadence_style_rc]]
  lappend PK0 [expr {[ol_count $_rc "set ::env(PDK) $_ws"] >= 1 ? 1 : 0}]
  lappend PK0 [ol_count $_rc {set XSCHEM_LIBRARY_PATH {}}]
  lappend PK0 [ol_count $_rc {env(PDK_ROOT)}]
}
check {PK0 THE IDENTITY IS `env(PDK)` AND THE OTHER CANDIDATES ARE MEASURABLY DEAD: each of the three shipped workarea rcs names its own PDK in env(PDK), each sets XSCHEM_LIBRARY_PATH to EMPTY so the library path distinguishes nothing at all, and not one of them ever mentions env(PDK_ROOT)} \
  $PK0 {1 1 0 1 1 0 1 1 0}

# --- PK1: the one definition of this launch's PDK ---------------------------
ol_reset
ol_ans ::op_param_lists::forget_pdk
# issue 2239 (card N51): "nothing set" is ESTABLISHED here, not hoped for. A caller whose
# shell exports PDK (a designer's does) hands it to this launch, and the row's first
# reading then answered that name: red for the caller's environment, not for the product.
# The inherited name is read first (it must answer itself, which is the row's own second
# claim on a real value), then taken away. The row's end unsets the variable as before,
# so nothing after this row changes.
set PK1_INH [expr {[info exists ::env(PDK)] ? $::env(PDK) : {}}]
set PK1_INHA [ol_ans ::op_param_lists::pdk]
unset -nocomplain ::env(PDK)
set PK1_ENV0 [ol_ans ::op_param_lists::pdk]
set ::env(PDK) pk_from_env
set PK1_ENV1 [ol_ans ::op_param_lists::pdk]
ol_ans ::op_param_lists::set_pdk pk_declared
set PK1_DECL [ol_ans ::op_param_lists::pdk]
ol_ans ::op_param_lists::forget_pdk
set PK1_BACK [ol_ans ::op_param_lists::pdk]
ol_ans ::op_param_lists::said_clear
ol_ans ::op_param_lists::set_pdk {two words}
set PK1_BADN [ol_ans ::op_param_lists::pdk]
set PK1_BADS [ol_nsaid]
set PK1_BADT [expr {[string first {could not be written} [ol_saidtext]] >= 0 ? 1 : 0}]
ol_ans ::op_param_lists::forget_pdk
unset -nocomplain ::env(PDK)
set PK1_GONE [ol_ans ::op_param_lists::pdk]
check {PK1 ONE DEFINITION OF THIS LAUNCH'S PDK: nothing set answers empty, the PDK environment variable answers itself, an explicit declaration beats the environment, forgetting the declaration goes back to the environment, and a name carrying whitespace is REFUSED with a sentence and leaves the launch with NO PDK rather than a name no section header could be written with} \
  [list $PK1_ENV0 $PK1_ENV1 $PK1_DECL $PK1_BACK $PK1_BADN $PK1_BADS $PK1_BADT $PK1_GONE \
        [expr {$PK1_INHA eq $PK1_INH ? {inherited-answers-itself} : "inherited=$PK1_INH answered=$PK1_INHA"}]] \
  {{} pk_from_env pk_declared pk_from_env {} 1 1 {} inherited-answers-itself}

# --- PK1b: THE HEADER SPELLER AND THE HEADER PARSER ARE INVERSES ------------
# ⚠ MINTED BY THIS ITEM'S ADVERSARY, WHO DELETED `_pdk_why`'s SECOND REFUSAL
# OUTRIGHT AND LEFT THE WHOLE SUITE GREEN. Two things were unfenced and they
# are the same thing seen from each side: `_pdk_why` refuses a name carrying
# `]` (its own comment claimed whitespace was "the one refusal"), and
# `_scope_header`'s `pdk` arm — the WRITING half of the pair — had no
# production caller at all, because the shipped Save invents no section.
# So this row makes the pair its caller: for every name the store ACCEPTS,
# spelling a header and parsing it back is the identity; for each of the two it
# REFUSES, that round trip is exactly what breaks — `[pdk a b]` parses as no
# header at all and `[pdk a]b]` comes back as the PDK `a`, silently answering a
# different launch. The refusals are not taste; they are this round trip.
set PK1B_OK {} ; set PK1B_OKW {}
foreach _n {sky130A gf180mcuD ihp-sg13g2 sg13g2 A * 130a-plus.2} {
  lappend PK1B_OKW [ol_ans ::op_param_lists::_pdk_why $_n]
  lappend PK1B_OK [ol_ans ::op_param_lists::_section_of \
                     [ol_ans ::op_param_lists::_scope_header [list pdk $_n]]]
}
set PK1B_EXPOK {} ; set PK1B_EXPW {}
foreach _n {sky130A gf180mcuD ihp-sg13g2 sg13g2 A 130a-plus.2} {
  lappend PK1B_EXPOK [list ok [list pdk $_n]] ; lappend PK1B_EXPW {}
}
## `*` is the ONE name whose round trip is deliberately not the identity: it
## is the way back to the every-PDK rows, so it comes back as `{any {}}`, and
## that is harmless rather than wrong — a launch named `*` matches "every PDK",
## which includes it.
set PK1B_EXPOK [linsert $PK1B_EXPOK 5 [list ok [list any {}]]]
set PK1B_EXPW  [linsert $PK1B_EXPW  5 {}]
set PK1B_BAD {}
foreach _n [list {sky 130A} {a]b} "a\tb"] {
  set _w [ol_ans ::op_param_lists::_pdk_why $_n]
  set _rt [ol_ans ::op_param_lists::_section_of \
             [ol_ans ::op_param_lists::_scope_header [list pdk $_n]]]
  ## refused, AND the round trip really would have lost the name
  lappend PK1B_BAD [expr {$_w ne {} ? 1 : 0}]
  lappend PK1B_BAD [expr {$_rt eq [list ok [list pdk $_n]] ? 1 : 0}]
}
check {PK1b THE HEADER THE WRITER SPELLS IS THE HEADER THE READER PARSES: every PDK name the store accepts survives `_scope_header` -> `_section_of` unchanged, `*` comes back as the every-PDK scope by design, and each of the two names the store REFUSES - one carrying whitespace, one carrying `]` - is refused precisely because that round trip would NOT return it, so a launch would silently answer another PDK's section} \
  [list $PK1B_OK $PK1B_OKW $PK1B_BAD] \
  [list $PK1B_EXPOK $PK1B_EXPW {1 0 1 0 1 0}]

# --- PK1c: forgetting the declaration does not re-read ----------------------
# `forget_pdk`'s own comment says so in capitals and nothing drove it: replacing
# its whole body with `return [load]` left the suite green (this item's
# adversary). The store is the user's DATA; the declaration is a fact about the
# LAUNCH. Dropping the second must not rebuild the first.
set PK1C_C [pk_conf forget.conf {
  {version 2}
  {param class mos annotation N n 0}
  {[pdk sky130A]}
  {param class mos annotation S s 1}
}]
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load_conf $PK1C_C 0
set PK1C_A [ol_ans ::op_param_lists::get_list class mos annotation]
set PK1C_RET [ol_ans ::op_param_lists::forget_pdk]
set PK1C_B [ol_ans ::op_param_lists::get_list class mos annotation]
set PK1C_P [ol_ans ::op_param_lists::pdk]
check {PK1c FORGETTING THE DECLARATION DROPS THE IDENTITY AND NOT THE ROWS: after `forget_pdk` this launch has no PDK again, but the store still holds exactly what the declaration read - the PDK section's row, not the un-scoped one - because a re-read there would hand a caller a store it never asked to be rebuilt, and it returns nothing to say so} \
  [list $PK1C_A $PK1C_RET $PK1C_B $PK1C_P] \
  [list {{S s 1}} {} {{S s 1}} {}]

# --- PK2: AN OLD FILE LOADS UNCHANGED ---------------------------------------
# The non-negotiable, and it is asserted as an IDENTITY between two launches,
# not as "it still parses": a file with no section header must give the same
# store to a PDK launch and to a PDK-less one, and must say nothing at all.
set PK2_C [pk_conf old.conf {
  {# a file written before any of this existed}
  {version 2}
  {param class mos annotation id id 0}
  {param class mos annotation gm gm 1}
  {list class res annotation}
  {param flavor mos *nfet* annotation vth vth 2}
}]
set PK2_NONE [pk_load $PK2_C NONE mos]
set PK2_NSAY [ol_nsaid]
set PK2_SKY  [pk_load $PK2_C sky130A mos]
set PK2_SSAY [ol_nsaid]
set PK2_SFL  [ol_ans ::op_param_lists::get_list flavor {mos *nfet*} annotation]
set PK2_SEMPTY [list [ol_ans ::op_param_lists::owns class res annotation] \
                     [ol_ans ::op_param_lists::get_list class res annotation]]
check {PK2 AN OLD FILE LOADS UNCHANGED AND SILENTLY: every row in it has no PDK scope, so a launch under sky130A and a launch with no PDK build the SAME store - the class list, the flavor entry and the deliberately EMPTIED list all identical - and neither launch says one word about a PDK} \
  [list $PK2_NONE $PK2_SKY [expr {$PK2_NONE eq $PK2_SKY ? 1 : 0}] \
        $PK2_NSAY $PK2_SSAY $PK2_SFL $PK2_SEMPTY] \
  [list {{{id id 0} {gm gm 1}}} {{{id id 0} {gm gm 1}}} 1 0 0 {{vth vth 2}} {1 {}}]

# --- PK3: the four launches over ONE file -----------------------------------
set PK3_C [pk_conf three.conf {
  {version 2}
  {param class mos annotation N n 0}
  {param class res annotation RN rn 1}
  {[pdk sky130A]}
  {param class mos annotation S s 1}
  {param class res annotation RS rs 1}
  {[pdk gf180mcuD]}
  {param class mos annotation G g 2}
}]
set PK3_SKY  [pk_load $PK3_C sky130A   mos res]
set PK3_SSAY [ol_saidhits {gf180mcuD}]
## ⚠ THE TWO WORDINGS ARE ASSERTED BY TEXT, NOT BY A NAME HIT. `_skip_why`
## splits its sentence in two because "this launch is PDK <other>" and "this
## launch has no PDK" are different facts and the second is the one a user
## meets first — and the PDK NAME appears either way, so a substring count of
## the name scores both wordings identical. MEASURED by this item's adversary:
## replacing the whole proc body with the no-PDK sentence alone left the suite
## ALL PASS. These two lines are the difference.
set PK3_STXT [expr {[string first {and this launch is PDK sky130A, so they are read and not applied} [ol_saidtext]] >= 0 ? 1 : 0}]
set PK3_GF   [pk_load $PK3_C gf180mcuD mos res]
set PK3_GSAY [ol_saidhits {sky130A}]
set PK3_IHP  [pk_load $PK3_C ihp-sg13g2 mos res]
set PK3_NONE [pk_load $PK3_C NONE      mos res]
set PK3_NSAY [ol_nsaid]
set PK3_NTXT [expr {[string first {and this launch has no PDK, so they are read and not applied} [ol_saidtext]] >= 0 ? 1 : 0}]
check {PK3 A ROW WITH NO PDK APPLIES TO EVERY PDK, A PDK ROW BEATS IT, AND IT LEAKS TO NO OTHER PDK: under sky130A the mos list is sky130A's and the res list is sky130A's; under gf180mcuD the mos list is gf180's and the res list falls back to the un-scoped row because gf180 has none - so sky130A's res row did NOT leak; under a PDK with no section of its own both lists are the un-scoped ones; each launch is told once per section it skipped; and the sentence it is told NAMES THE OTHER PDK when this launch has one and says it has NONE when it does not, in those words} \
  [list $PK3_SKY $PK3_SSAY $PK3_STXT $PK3_GF $PK3_GSAY $PK3_IHP $PK3_NONE $PK3_NSAY $PK3_NTXT] \
  [list {{{S s 1}} {{RS rs 1}}} 1 1 \
        {{{G g 2}} {{RN rn 1}}} 1 \
        {{{N n 0}} {{RN rn 1}}} \
        {{{N n 0}} {{RN rn 1}}} 2 1]

# --- PK4: the PDK axis is a RANK, not file order ----------------------------
# The distinction the user's own sentence turns on. Row DD-8's flavor rule IS
# file order; this one is not, and an earlier draft that made it file order
# was false for exactly the user who puts their section at the top.
set PK4_BELOW [pk_conf rank_below.conf {
  {version 2}
  {param class mos annotation N n 0}
  {[pdk sky130A]}
  {param class mos annotation S s 1}
}]
set PK4_ABOVE [pk_conf rank_above.conf {
  {version 2}
  {[pdk sky130A]}
  {param class mos annotation S s 1}
  {[pdk *]}
  {param class mos annotation N n 0}
}]
set PK4_B [pk_load $PK4_BELOW sky130A mos]
set PK4_A [pk_load $PK4_ABOVE sky130A mos]
set PK4_AN [pk_load $PK4_ABOVE NONE mos]
check {PK4 THE PDK SECTION BEATS THE UN-SCOPED ROWS WHEREVER IT SITS: the same two rows with the section BELOW the un-scoped row and with the section ABOVE it give the same winner, which is what makes this a RANK and not the file order the flavor globs use - and moving the section to the top still leaves the un-scoped row answering a launch with no PDK} \
  [list $PK4_B $PK4_A [expr {$PK4_B eq $PK4_A ? 1 : 0}] $PK4_AN] \
  [list {{{S s 1}}} {{{S s 1}}} 1 {{{N n 0}}}]

# --- PK5: a header this reader cannot read poisons its section ---------------
set PK5_C [pk_conf badhdr.conf {
  {version 2}
  {param class mos annotation N n 0}
  {[pdk sky 130A]}
  {param class mos annotation B b 1}
  {param class res annotation BR br 1}
  {[pdk sky130A]}
  {param class res annotation OK ok 1}
}]
set PK5 [pk_load $PK5_C sky130A mos res]
set PK5_SAY [ol_nsaid]
set PK5_TXT [expr {[string first {is not a section header} [ol_saidtext]] >= 0 ? 1 : 0}]
set PK5_AT  [expr {[string first {:3:} [ol_saidtext]] >= 0 ? 1 : 0}]
check {PK5 A MALFORMED SECTION HEADER POISONS ITS SECTION RATHER THAN LEAVING THE ROWS UN-SCOPED: the rows under it reach neither the mos list nor the res list, so rows the user wrote for ONE PDK cannot silently apply to EVERY PDK; it is reported once, on the header's own line number; and the next well-formed header recovers, so one typo costs one section and not the file} \
  [list $PK5 $PK5_SAY $PK5_TXT $PK5_AT] \
  [list {{{N n 0}} {{OK ok 1}}} 1 1 1]

# --- PK5b: THE WRITER'S HALF OF THE SAME FENCE ------------------------------
# ⚠ PK5 ABOVE LOOKS LIKE THE FENCE ON `_scope_applies`'s `bad` ARM AND IS NOT.
# MEASURED by this item's adversary: with `_scope_applies` sabotaged to return
# 1 for a `bad` scope, PK5 stayed GREEN and so did the whole suite — because
# the READER had a second mechanism (its phase loop tested `[lindex $scope 0]
# ne $phase` as well, and `bad` matches neither pass). The WRITER has no second
# mechanism, and the same sabotage made it REPLACE the user's rows under an
# unreadable header:
#     [pdk sky 130A]                    [pdk sky 130A]
#     list  class mos summary     ->    list  class mos summary
#     param class mos summary OLD       param class mos summary NEW   <- GONE
# which is the exact opposite of the design's own "applying them to nothing is
# the safe direction". The reader now asks ONE predicate (`_scope_applies`,
# then `_phase_of` as a partition), and this row is the writer's fence: rows
# nobody can scope are DATA nobody may rewrite.
set PK5B_C [pk_conf w_badhdr.conf {
  {# a header with a typo in it}
  {version 2}
  {[pdk sky 130A]}
  {list class mos summary}
  {param class mos summary OLD old 0}
}]
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load_conf $PK5B_C 0
set PK5B_READ [ol_ans ::op_param_lists::get_list class mos summary]
ol_ans ::op_param_lists::set_list class mos summary {{NEW new 1}}
set PK5B_RC [ol_ans ::op_param_lists::write_conf $PK5B_C]
set PK5B_T [ol_slurp $PK5B_C]
check {PK5b ROWS UNDER A HEADER NOBODY CAN READ ARE NEVER REWRITTEN BY A SAVE: this launch never read them - the store answers the PDK seed, not `OLD` - so the writer copies the typo'd header and both of its rows through verbatim and puts THIS session's list somewhere it can be read back, under a `[pdk *]` header of its own below them; the user's unreachable rows are still on disk for them to fix the header and get back} \
  [list $PK5B_READ $PK5B_RC \
        [ol_count $PK5B_T {[pdk sky 130A]}] \
        [ol_count $PK5B_T {param class mos summary OLD old 0}] \
        [ol_count $PK5B_T {# a header with a typo in it}] \
        [ol_count $PK5B_T {[pdk *]}] \
        [ol_count $PK5B_T {param class mos summary NEW new 1}] \
        [expr {[pk_lineof $PK5B_T {[pdk *]}] > [pk_lineof $PK5B_T {OLD old 0}] ? 1 : 0}]] \
  [list {} 1 1 1 1 1 1 1]

# --- PK6: `[pdk *]` is the way back, including with no PDK at all ------------
set PK6_C [pk_conf back.conf {
  {version 2}
  {[pdk gf180mcuD]}
  {param class mos annotation G g 0}
  {[pdk *]}
  {param class res annotation EVERY e 1}
}]
set PK6_SKY  [pk_load $PK6_C sky130A   mos res]
set PK6_GF   [pk_load $PK6_C gf180mcuD mos res]
set PK6_NONE [pk_load $PK6_C NONE      mos res]
check {PK6 `[pdk *]` GOES BACK TO THE EVERY-PDK ROWS: the row under it reaches sky130A, gf180mcuD and a launch with no PDK alike, while the row above it reaches gf180mcuD alone - so the way back is not merely accepted, it really un-scopes} \
  [list $PK6_SKY $PK6_GF $PK6_NONE] \
  [list {{} {{EVERY e 1}}} {{{G g 0}} {{EVERY e 1}}} {{} {{EVERY e 1}}}]

# --- PK7: a late declaration re-reads, and never over your own edits ---------
set PK7_C [pk_conf late.conf {
  {version 2}
  {param class mos annotation N n 0}
  {[pdk sky130A]}
  {param class mos annotation S s 1}
}]
## (a) the supported order: the file is read PDK-less (which is what the
## startup load really does), then the rc declares the PDK.
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::load_conf $PK7_C 0
set PK7_PRE [ol_ans ::op_param_lists::get_list class mos annotation]
ol_ans ::op_param_lists::said_clear
set ::env(PK7SAVE) 1
## set_pdk re-reads the TIERS, so point the project tier at the fixture by
## making the fixture the project file of a scratch cwd.
set PK7_PD [file join $PK_ROOT proj7]
file mkdir [file join $PK7_PD .xschem]
file copy -force $PK7_C [file join $PK7_PD .xschem op_param_lists.conf]
set PK7_OLDPWD [pwd]
set PK7_OLDUCD [expr {[info exists ::USER_CONF_DIR] ? $::USER_CONF_DIR : {NOVAR}}]
set ::USER_CONF_DIR [file join $PK_ROOT nouser7]
cd $PK7_PD
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::load
set PK7_A [ol_ans ::op_param_lists::get_list class mos annotation]
set PK7_RE [ol_ans ::op_param_lists::set_pdk sky130A]
set PK7_B [ol_ans ::op_param_lists::get_list class mos annotation]
## (b) the same store built by a launch that knew its PDK from the start
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load
set PK7_C2 [ol_ans ::op_param_lists::get_list class mos annotation]
## (c) a declaration that arrives after an edit re-reads NOTHING and says so
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::load
ol_ans ::op_param_lists::set_list class mos annotation {{MINE mine 0}}
ol_ans ::op_param_lists::said_clear
set PK7_DRE [ol_ans ::op_param_lists::set_pdk sky130A]
set PK7_D [ol_ans ::op_param_lists::get_list class mos annotation]
set PK7_DSAY [expr {[string first {were NOT re-read} [ol_saidtext]] >= 0 ? 1 : 0}]
cd $PK7_OLDPWD
if {$PK7_OLDUCD eq {NOVAR}} { unset -nocomplain ::USER_CONF_DIR } else { set ::USER_CONF_DIR $PK7_OLDUCD }
check {PK7 A PDK DECLARED AFTER THE FILES WERE READ RE-READS THEM, EXACTLY - which is the whole reason the door exists, because the startup load runs before any `--script` rc can name the PDK: the PDK-less read sees the un-scoped row, the declaration makes it byte-identical to a process that knew its PDK from the start, and the re-read names the file it re-read; and a declaration arriving AFTER this session changed a list re-reads NOTHING, keeps the user's own edit, and says so rather than discarding it silently} \
  [list $PK7_A $PK7_B $PK7_C2 [expr {$PK7_B eq $PK7_C2 ? 1 : 0}] \
        [llength $PK7_RE] $PK7_D [llength $PK7_DRE] $PK7_DSAY] \
  [list {{N n 0}} {{S s 1}} {{S s 1}} 1 1 {{MINE mine 0}} 0 1]

# --- PK7b: THE ENVIRONMENT-THEN-DECLARE ORDER, WHICH IS WHAT THE RCS DO ------
# ⚠ THIS ROW EXISTS BECAUSE PK7 WAS GREEN WHILE THE FEATURE WAS DEAD IN A REAL
# LAUNCH. PK7 declares through the override alone, so `pdk` really did change
# across `set_pdk`'s own write. THE SHIPPED RCS DO NOT: they set `env(PDK)`
# FIRST and declare SECOND, so `pdk` already answered the new name before
# `set_pdk` was called, a before/after comparison of it was EQUAL, and the
# re-read was skipped. MEASURED end to end in a project directory whose conf
# carried a `[pdk sky130A]` section, with the real sky130A workarea rc:
#     AT-STARTUP pdk=          mos={id id 0} {gm gm 1}
#     AFTER-RC   pdk=sky130A   mos={id id 0} {gm gm 1}      <- the section LOST
# The question the code has to ask is about THE ROWS IN THE STORE — "they were
# read under X, the launch is now Y" — not about two readings of `pdk`. This
# row drives the rc's order exactly.
set PK7B_PD [file join $PK_ROOT proj7b]
file mkdir [file join $PK7B_PD .xschem]
file copy -force $PK7_C [file join $PK7B_PD .xschem op_param_lists.conf]
set PK7B_OLDPWD [pwd]
set PK7B_OLDUCD [expr {[info exists ::USER_CONF_DIR] ? $::USER_CONF_DIR : {NOVAR}}]
set ::USER_CONF_DIR [file join $PK_ROOT nouser7b]
cd $PK7B_PD
ol_reset ; ol_ans ::op_param_lists::forget_pdk
unset -nocomplain ::env(PDK)
ol_ans ::op_param_lists::load
set PK7B_A [ol_ans ::op_param_lists::get_list class mos annotation]
## the rc's order, exactly: set the environment variable, THEN declare it
set ::env(PDK) sky130A
set PK7B_MID [ol_ans ::op_param_lists::pdk]
set PK7B_RE  [ol_ans ::op_param_lists::set_pdk $::env(PDK)]
set PK7B_B   [ol_ans ::op_param_lists::get_list class mos annotation]
## and declaring the SAME PDK a second time re-reads nothing: the rows are
## already the right ones, so the door is idempotent rather than merely cheap
set PK7B_RE2 [ol_ans ::op_param_lists::set_pdk sky130A]
set PK7B_C3  [ol_ans ::op_param_lists::get_list class mos annotation]
unset -nocomplain ::env(PDK)
cd $PK7B_OLDPWD
if {$PK7B_OLDUCD eq {NOVAR}} { unset -nocomplain ::USER_CONF_DIR } else { set ::USER_CONF_DIR $PK7B_OLDUCD }
check {PK7b THE SHIPPED RCs' OWN ORDER - set the PDK environment variable, THEN declare it - STILL RE-READS: after the environment is set `pdk` already answers the new name, so a door that asked "did `pdk` change across my own write" would answer no and silently keep the un-scoped rows, which is what a real sky130A launch measured; the question is whether the ROWS were read under a different PDK, so the re-read happens, names the file it re-read, and a second declaration of the same PDK re-reads nothing} \
  [list $PK7B_A $PK7B_MID [llength $PK7B_RE] $PK7B_B [llength $PK7B_RE2] $PK7B_C3] \
  [list {{N n 0}} sky130A 1 {{S s 1}} 0 {{S s 1}}]

# --- PK8: the writer edits the rows WHERE THEY ALREADY ARE -------------------
# The non-negotiable that has already cost this tree a real user file: an
# existing conf must not be rewritten into the new shape behind the user's
# back. So a Save under a PDK invents no section, and a file that HAS one for
# this PDK is edited THERE.
set PK8_NOSEC [pk_conf w_nosec.conf {
  {# the user's own words}
  {version 2}
  {param class mos annotation N n 0}
}]
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load_conf $PK8_NOSEC 0
ol_ans ::op_param_lists::set_list class mos annotation {{N n 0} {NEW new 2}}
set PK8_RC1 [ol_ans ::op_param_lists::write_conf $PK8_NOSEC]
set PK8_T1  [ol_slurp $PK8_NOSEC]
set PK8_SEC [pk_conf w_sec.conf {
  {version 2}
  {param class mos annotation N n 0}
  {[pdk sky130A]}
  {param class mos annotation S s 1}
}]
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load_conf $PK8_SEC 0
ol_ans ::op_param_lists::set_list class mos annotation {{S s 1} {S2 s2 2}}
set PK8_RC2 [ol_ans ::op_param_lists::write_conf $PK8_SEC]
set PK8_T2  [ol_slurp $PK8_SEC]
check {PK8 A SAVE EDITS THE ROWS WHERE THEY ALREADY ARE AND INVENTS NO SECTION: over a file with no section header the writer adds no `[pdk` line at all and edits the un-scoped rows exactly as it did before this item, comment intact; over a file that already has a section for THIS launch's PDK the new row lands INSIDE that section, below its header, and the un-scoped row above it survives byte for byte} \
  [list $PK8_RC1 [ol_count $PK8_T1 {[pdk}] \
        [ol_count $PK8_T1 {# the user's own words}] \
        [ol_count $PK8_T1 {param class mos annotation NEW new 2}] \
        $PK8_RC2 [ol_count $PK8_T2 {[pdk sky130A]}] \
        [ol_count $PK8_T2 {param class mos annotation N n 0}] \
        [expr {[pk_lineof $PK8_T2 {S2 s2 2}] > [pk_lineof $PK8_T2 {[pdk sky130A]}] ? 1 : 0}] \
        [expr {[pk_lineof $PK8_T2 {annotation N n 0}] < [pk_lineof $PK8_T2 {[pdk sky130A]}] ? 1 : 0}]] \
  {1 0 1 1 1 1 1 1 1}

# --- PK9: an appended list restores the un-scoped scope first ----------------
# The trap nothing else would catch: an appended row lands at the END of the
# file, and the end of a sectioned file is INSIDE a section.
set PK9_C [pk_conf w_tail.conf {
  {version 2}
  {[pdk gf180mcuD]}
  {param class mos annotation G g 0}
}]
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load_conf $PK9_C 0
ol_ans ::op_param_lists::set_list class res annotation {{R r 1}}
set PK9_RC [ol_ans ::op_param_lists::write_conf $PK9_C]
set PK9_T  [ol_slurp $PK9_C]
set PK9_BACK [pk_load $PK9_C sky130A   mos res]
set PK9_GF   [pk_load $PK9_C gf180mcuD mos res]
check {PK9 AN APPENDED LIST GETS THE UN-SCOPED SCOPE BACK BEFORE IT IS WRITTEN: the file ended inside another PDK's section, so the writer emits `[pdk *]` above what it appends - and the proof is the RE-READ, where the new list answers under sky130A AND under gf180mcuD while gf180's own row stays gf180's alone; without that one line the new list would silently have become gf180mcuD's} \
  [list $PK9_RC [ol_count $PK9_T {[pdk *]}] \
        [expr {[pk_lineof $PK9_T {[pdk *]}] < [pk_lineof $PK9_T {res annotation R r 1}] ? 1 : 0}] \
        $PK9_BACK $PK9_GF] \
  [list 1 1 1 {{} {{R r 1}}} {{{G g 0}} {{R r 1}}}]

# --- PK10: another PDK's section is never rewritten by this launch's Save ----
set PK10_C [pk_conf w_other.conf {
  {version 2}
  {param class mos annotation N n 0}
  {[pdk gf180mcuD]}
  {param class mos annotation G g 0}
  {param class mos annotation G2 g2 1}
}]
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load_conf $PK10_C 0
ol_ans ::op_param_lists::set_list class mos annotation {{N n 0} {NEW new 2}}
set PK10_RC [ol_ans ::op_param_lists::write_conf $PK10_C]
set PK10_T  [ol_slurp $PK10_C]
set PK10_GF [pk_load $PK10_C gf180mcuD mos]
check {PK10 A SECTION FOR ANOTHER PDK IS NEVER REWRITTEN, EVEN WHEN THIS SESSION CHANGED THE SAME LIST: gf180mcuD's two rows for `mos annotation` were never read into this sky130A store, so the writer copies them verbatim rather than replacing them with a model that does not contain them - and a gf180mcuD launch reading the file afterwards still gets its own two rows, in its own order} \
  [list $PK10_RC [ol_count $PK10_T {param class mos annotation G g 0}] \
        [ol_count $PK10_T {param class mos annotation G2 g2 1}] \
        [ol_count $PK10_T {param class mos annotation NEW new 2}] $PK10_GF] \
  [list 1 1 1 1 {{{G g 0} {G2 g2 1}}}]

# --- PK11: the three shipped workareas really declare it --------------------
# Without this wiring every row above is still green and the feature is DEAD
# for exactly the three PDKs this tree ships, because the startup load runs
# before any `--script` rc.
set PK11 {}
foreach _ws {sky130A gf180mcuD ihp-sg13g2} {
  set _rc [ol_slurp [file join $repo $_ws cadence_style_rc]]
  lappend PK11 [ol_count $_rc {::op_param_lists::set_pdk $::env(PDK)}]
  lappend PK11 [ol_count $_rc {info commands ::op_param_lists::set_pdk}]
}
check {PK11 EACH SHIPPED WORKAREA DECLARES ITS PDK TO THE STORE, GUARDED: the startup load runs while xschem.tcl is sourced and a `--script` rc is sourced after it, so without this line the rows for a workarea's own PDK would be skipped as "some other PDK's" - and the guard is there so a build without the store still sources the rc} \
  $PK11 {1 1 1 1 1 1}

# --- PK12: what did NOT move ------------------------------------------------
set PK12_SRC [ol_slurp $OL_TCL]
set PK12_CODE [expr {$PK12_SRC eq {} ? {NOFILE} : [ol_nocomment $PK12_SRC]}]
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
set PK12_KEEP [ol_ans ::op_param_lists::pdk]
ol_ans ::op_param_lists::reset
set PK12_AFTER [ol_ans ::op_param_lists::pdk]
ol_ans ::op_param_lists::forget_pdk
set PK12_V [pk_conf v2.conf {{version 2} {param class mos annotation A a 0}}]
pk_load $PK12_V sky130A mos
set PK12_VSAY [ol_nsaid]
check {PK12 WHAT THE PDK AXIS DID NOT MOVE: the grammar version stays 2, so the emitted header still ends `version 2` and the user's own `version 2` file - which is completely correct under this grammar - draws no mismatch report at any launch and ruling DD-11 never rewrites its version line; `reset` does NOT un-declare the PDK, because the PDK is a fact about the launch and not about the user's data; and the PDK environment variable is read at exactly ONE site in the whole file, `_pdk_env`, so nothing re-derives the identity behind `pdk`'s back} \
  [list [lindex [ol_ans ::op_param_lists::_header_lines] end] $PK12_VSAY \
        $PK12_KEEP $PK12_AFTER \
        [expr {$PK12_CODE eq {NOFILE} ? {NOFILE} : [ol_count $PK12_CODE {env(PDK)}]}] \
        [ol_count [ol_body ::op_param_lists::_pdk_env] {env(PDK)}]] \
  [list {version 2} 0 sky130A sky130A 2 2]

# --- PK13: F5's OWN WORKED EXAMPLE, DRIVEN THROUGH A SECTIONED FILE ---------
# ⚠ THE BLOCKER THIS ITEM'S ADVERSARY FOUND, AND THE REASON IT SURVIVED F5.
# There are THREE precedence axes and the PDK one is the middle: axis 2 decides
# WHICH ROWS FILL A KEY, axis 3 (ruling DD-8, file order among flavor globs)
# decides WHICH KEY ANSWERS A CELL. The first implementation derived `keyorder`
# — which is axis 3 — from the two passes that implement axis 2, so a `flavor`
# row inside THIS LAUNCH'S OWN `[pdk ...]` section was tried AFTER every
# un-scoped one, losing while sitting FIRST in the file and while being the
# PDK-specific row. MEASURED, on the brief's own example shape:
#     governs -> flavor {mos *}                <- the broad, LOWER, un-scoped
# and with the two headers deleted, the same two rows answered
#     governs -> flavor {mos *nfet_01v8_lvt*}
# F5 stayed green because ITS fixture has no sections — a row passing for an
# unstated property of its fixture. So this row reads the SAME worked example
# out of the SAME emitted header and builds it INSIDE a `[pdk ...]` section:
# the paragraph the writer stamps into every settings file ("THE FIRST ONE IN
# THIS FILE WINS ... put the row you want to win ABOVE the other one") is now
# fenced for sectioned files too, in both orders, because a file that lies to
# its own reader is what F5 exists to prevent.
ol_reset ; ol_ans ::op_param_lists::forget_pdk
set PK13_HDR [file join $PK_ROOT pk13hdr.conf]
ol_ans ::op_param_lists::write_conf $PK13_HDR
set PK13_EG [ol_precedence_eg [ol_bytes $PK13_HDR]]
set PK13_W1 NOSENTENCE ; set PK13_W2 NOSENTENCE ; set PK13_N1 NOSENTENCE
if {[llength $PK13_EG] == 5} {
  set PK13_C1 [lindex $PK13_EG 0] ; set PK13_G1 [lindex $PK13_EG 1]
  set PK13_G2 [lindex $PK13_EG 3] ; set PK13_CELL [lindex $PK13_EG 4]
  ## The example's winner goes INSIDE `[pdk sky130A]` and its loser stays
  ## un-scoped, then the two swap. The `[pdk *]` line is what makes the second
  ## fixture's un-scoped row un-scoped while sitting BELOW a section.
  set PK13_F1 [pk_conf pk13_a.conf [list \
    {version 2} \
    {[pdk sky130A]} \
    "param flavor $PK13_C1 $PK13_G1 annotation first first 0" \
    {[pdk *]} \
    "param flavor $PK13_C1 $PK13_G2 annotation second second 0"]]
  set PK13_F2 [pk_conf pk13_b.conf [list \
    {version 2} \
    {[pdk sky130A]} \
    "param flavor $PK13_C1 $PK13_G2 annotation second second 0" \
    {[pdk *]} \
    "param flavor $PK13_C1 $PK13_G1 annotation first first 0"]]
  ol_reset ; ol_ans ::op_param_lists::forget_pdk
  ol_ans ::op_param_lists::set_pdk sky130A
  ol_ans ::op_param_lists::load_conf $PK13_F1 0
  set PK13_W1 [ol_lbl [ol_ans ::op_param_lists::effective $PK13_C1 annotation $PK13_CELL]]
  ol_reset ; ol_ans ::op_param_lists::forget_pdk
  ol_ans ::op_param_lists::set_pdk sky130A
  ol_ans ::op_param_lists::load_conf $PK13_F2 0
  set PK13_W2 [ol_lbl [ol_ans ::op_param_lists::effective $PK13_C1 annotation $PK13_CELL]]
  ## and the same file read by a launch with NO PDK: the section is skipped, so
  ## only the un-scoped row is there to answer at all.
  ol_reset ; ol_ans ::op_param_lists::forget_pdk
  ol_ans ::op_param_lists::load_conf $PK13_F1 0
  set PK13_N1 [ol_lbl [ol_ans ::op_param_lists::effective $PK13_C1 annotation $PK13_CELL]]
}
check {PK13 THE FILE'S OWN FLAVOR PARAGRAPH IS TRUE INSIDE A `[pdk ...]` SECTION TOO: the worked example is read back out of a freshly written header and built with its winner inside this launch's PDK section and its loser un-scoped below - the winner still wins; swap the two rows and the winner swaps with them, so a section changes which ROWS fill a key and never which key answers a cell; and a launch with no PDK, which cannot see the section at all, is answered by the un-scoped row} \
  [list [llength $PK13_EG] $PK13_W1 $PK13_W2 $PK13_N1] \
  [list 5 first second second]

# --- PK13b: THE TWO ARRIVAL ORDERS AGREE ABOUT ORDER, NOT ONLY CONTENT ------
# ⚠ THE SECOND BLOCKER, AND THE SAME ROOT. `set_pdk`'s re-read used to run
# STRAIGHT OVER the existing store: "first touch of a key clears what came
# before" really does rebuild every key's CONTENT, but `keyorder` kept the
# first read's positions and the second read's new keys were APPENDED AFTER
# them. So the same two files gave DIFFERENT WINNERS depending on how the PDK
# arrived — and the rc is the default path for all three PDKs this tree ships:
#     `PDK=sky130A xschem`  (environment first, ONE read)  -> the section wins
#     the shipped rc        (read, THEN declare)           -> the bare * wins
# PK7 and PK7b compare the two orders' STORE CONTENTS and stayed green: their
# fixtures have one class key and no flavor key in the user tier. This row
# compares their ORDER, across the two tiers, which is the half that was wrong.
set PK13B_UD [file join $PK_ROOT u13b]
set PK13B_PD [file join $PK_ROOT p13b]
file mkdir $PK13B_UD [file join $PK13B_PD .xschem]
ol_conf [file join $PK13B_UD op_param_lists.conf] {
  {version 2}
  {[pdk sky130A]}
  {param flavor mos *nfet_01v8_lvt* annotation SPECIFIC id 0}
}
ol_conf [file join $PK13B_PD .xschem op_param_lists.conf] {
  {version 2}
  {param flavor mos * annotation BROAD gm 1}
}
set PK13B_OLDPWD [pwd]
set PK13B_OLDUCD [expr {[info exists ::USER_CONF_DIR] ? $::USER_CONF_DIR : {NOVAR}}]
set ::USER_CONF_DIR $PK13B_UD
cd $PK13B_PD
## (a) the environment supplies it before the read — one read, no re-read
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load
set PK13B_ENVK [ol_ans ::op_param_lists::_keys]
set PK13B_ENVW [ol_lbl [ol_ans ::op_param_lists::effective mos annotation sky130_fd_pr__nfet_01v8_lvt]]
## (b) the rc's order — read with no PDK, then declare
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::load
ol_ans ::op_param_lists::set_pdk sky130A
set PK13B_RCK [ol_ans ::op_param_lists::_keys]
set PK13B_RCW [ol_lbl [ol_ans ::op_param_lists::effective mos annotation sky130_fd_pr__nfet_01v8_lvt]]
cd $PK13B_OLDPWD
if {$PK13B_OLDUCD eq {NOVAR}} { unset -nocomplain ::USER_CONF_DIR } else { set ::USER_CONF_DIR $PK13B_OLDUCD }
check {PK13b A PDK THAT ARRIVES LATE BUILDS THE SAME STORE IN THE SAME ORDER AS ONE THAT WAS THERE ALL ALONG: the personal file's PDK-scoped flavor row and the project file's un-scoped one answer the same cell, and the winner is the personal one either way - because the re-read REBUILDS the store rather than adding to it, so the key order is the files' order and not the order the two reads happened to touch them in; the key lists themselves are identical, which is the part a content-only comparison cannot see} \
  [list $PK13B_ENVW $PK13B_RCW [expr {$PK13B_ENVK eq $PK13B_RCK ? 1 : 0}] $PK13B_ENVK] \
  [list SPECIFIC SPECIFIC 1 {{flavor {mos *nfet_01v8_lvt*} annotation} {flavor {mos *} annotation}}]

# --- PK14: WHAT A REAL WORKAREA LAUNCH ACTUALLY PRINTS ----------------------
# ⚠ THE STARTUP READ CANNOT HONESTLY SAY "THIS LAUNCH HAS NO PDK". It runs
# while xschem.tcl is sourced; the workarea rc that DECLARES the PDK is sourced
# after it. MEASURED before this was gated, `cd <proj> && xschem --script
# sky130A/cadence_style_rc` over a conf with three sections printed FIVE lines:
#     :3: ... `[pdk sky130A]`   ... this launch has no PDK       <- FALSE, it
#                                     applied one line later
#     :5: ... `[pdk gf180mcuD]` ... this launch has no PDK
#     :7: ... `[pdk ihp-sg13g2]`... this launch has no PDK
#     :5: ... `[pdk gf180mcuD]` ... this launch is PDK sky130A   <- again
#     :7: ... `[pdk ihp-sg13g2]`... this launch is PDK sky130A   <- again
# and the read that governs said only the last two. So a read that could still
# be superseded says nothing about sections, and the read that replaces it does
# not re-echo what the first one already printed.
#
# ⚠ THIS ROW COUNTS THE LINES A USER SEES, IN A CHILD PROCESS, because the
# echo is stderr and the buffer is not: `said` alone would score the duplicate
# echo green. It drives the rc's own two lines (set the environment variable,
# THEN declare) rather than sourcing the rc, so it needs no Tk and runs on both
# arms; row PK11 is what pins that the shipped rcs really carry those lines.
# The fixture also carries a MALFORMED ROW, whose sentence must survive the
# gate and appear exactly ONCE across the two reads.
set PK14_D [file join $PK_ROOT rc14]
file mkdir [file join $PK14_D .xschem]
set PK14_F [file join $PK14_D .xschem op_param_lists.conf]
ol_conf $PK14_F {
  {version 2}
  {param class mos annotation NEUTRAL n 0}
  {frobnicate the widget}
  {[pdk sky130A]}
  {param class mos annotation SKYROW sky 1}
  {[pdk gf180mcuD]}
  {param class mos annotation GFROW gf 2}
  {[pdk ihp-sg13g2]}
  {param class mos annotation IHPROW ihp 1}
}
set PK14_KID [file join $PK_ROOT kid_rc14.tcl]
ol_put $PK14_KID [encoding convertto utf-8 [string map [list @SCRATCH@ $scratch] {
set ::netlist_dir {@SCRATCH@}
## the shipped rc's own two lines, in the shipped rc's own order
if {![info exists ::env(PDK)]} { set ::env(PDK) sky130A }
if {[llength [info commands ::op_param_lists::set_pdk]]} {
  catch {::op_param_lists::set_pdk $::env(PDK)}
}
puts "PKPDK=[::op_param_lists::pdk]"
puts "PKMOS=[::op_param_lists::get_list class mos annotation]"
exit 0
}]]
proc pk_saylines {txt path} {
  set out {}
  foreach l [split $txt "\n"] {
    if {[string first {op_param_lists:} $l] < 0} { continue }
    if {[string first $path $l] < 0} { continue }
    lappend out [string trim $l]
  }
  return $out
}
set PK14_OUT [pk_child $PK14_D NONE $PK14_KID]
set PK14_SAY [pk_saylines $PK14_OUT $PK14_F]
set PK14_OWN 0 ; set PK14_DUP 0
set PK14_SEEN {}
foreach _l $PK14_SAY {
  if {[string first {under `[pdk sky130A]`} $_l] >= 0} { incr PK14_OWN }
  if {[lsearch -exact $PK14_SEEN $_l] >= 0} { incr PK14_DUP }
  lappend PK14_SEEN $_l
}
check {PK14 A REAL WORKAREA LAUNCH IS TOLD ABOUT THE SECTIONS IT SKIPPED, ONCE EACH, AND NEVER ABOUT ITS OWN: a child process whose PDK arrives the way the shipped rcs supply it - environment set and then declared, both AFTER the startup read - applies its own section, prints exactly one sentence per OTHER section, prints not one word about `[pdk sky130A]` which it did apply, and prints the malformed row's own complaint exactly once even though two reads passed over it} \
  [list [pk_field $PK14_OUT PKPDK] [pk_field $PK14_OUT PKMOS] \
        [llength $PK14_SAY] $PK14_OWN $PK14_DUP \
        [expr {[string first {frobnicate} $PK14_OUT] >= 0 ? 1 : 0}]] \
  [list sky130A {{SKYROW sky 1}} 3 0 0 1]

# --- PK15: the TIER axis is still the outermost one, and the file says so ----
# The interaction the emitted header did not state and no row drove: a
# `[pdk sky130A]` list in the USER-GLOBAL file is replaced by an UN-SCOPED list
# in the project file, because the tier is decided before the PDK is. That is
# the direction that surprises - the more specific row loses - so the header
# now says it in one line and this row holds both to it.
set PK15_UD [file join $PK_ROOT u15]
set PK15_PD [file join $PK_ROOT p15]
file mkdir $PK15_UD [file join $PK15_PD .xschem]
ol_conf [file join $PK15_UD op_param_lists.conf] {
  {version 2}
  {[pdk sky130A]}
  {param class mos summary MYSKY mysky 1}
}
ol_conf [file join $PK15_PD .xschem op_param_lists.conf] {
  {version 2}
  {param class mos summary PROJ proj 0}
}
set PK15_OLDPWD [pwd]
set PK15_OLDUCD [expr {[info exists ::USER_CONF_DIR] ? $::USER_CONF_DIR : {NOVAR}}]
set ::USER_CONF_DIR $PK15_UD
cd $PK15_PD
ol_reset ; ol_ans ::op_param_lists::forget_pdk
ol_ans ::op_param_lists::set_pdk sky130A
ol_ans ::op_param_lists::load
set PK15_GOT [ol_ans ::op_param_lists::get_list class mos summary]
cd $PK15_OLDPWD
if {$PK15_OLDUCD eq {NOVAR}} { unset -nocomplain ::USER_CONF_DIR } else { set ::USER_CONF_DIR $PK15_OLDUCD }
set PK15_HDR [ol_flatcomment [join [ol_ans ::op_param_lists::_header_lines] "\n"]]
check {PK15 THE TIER IS DECIDED BEFORE THE PDK IS, AND THE FILE SAYS SO: a `[pdk sky130A]` list in the personal file is replaced by an UN-SCOPED list for the same key in the project file - the less specific row wins, because read order settles the tier and the PDK rank only orders rows WITHIN one file - and the header xschem writes states that interaction rather than leaving the user to discover it} \
  [list $PK15_GOT \
        [expr {[string first {The TIER still wins first} $PK15_HDR] >= 0 ? 1 : 0}] \
        [expr {[string first {whatever section either is in} $PK15_HDR] >= 0 ? 1 : 0}]] \
  [list {{PROJ proj 0}} 1 1]

# ============================================================================
# PK20 / PK21 — THE TWO-PROCESS FENCE, WHICH THIS STORE HAS NEVER HAD
# ============================================================================
# Owed since issue 1380, and it belongs to this item because this item is about
# what survives a restart. Every row above this line, and every row of section
# T, proves something about ONE process: a `write_conf` followed by a
# `load_conf` in the same interpreter cannot see a store that was never read
# back at startup at all — which is EXACTLY the defect 1380 filed, where Save
# wrote the file, said so truthfully, and `op_param_lists::load` had zero
# callers in src/. A green suite said nothing.
#
# So these two rows write in one process and read in ANOTHER, through the
# STARTUP path and nothing else: the children below never call `load`, never
# call `load_conf`, and would answer empty if xschem.tcl stopped reading the
# file back.
#
# ⚠ THE CWD IS THE PROJECT TIER (`[pwd]/.xschem/`), so each child is launched
# through `sh -c 'cd <dir> && exec ...'` rather than being handed a path. That
# is the point: the path resolution under test is the one a real launch does.
# `USER_CONF_DIR` is left alone and the user-global file is READ, never
# written — which is why every class key here is `pkfence`, a name no real file
# carries, so a developer's own saved lists cannot make these rows pass or fail.
set PK_FENCE [file join $PK_ROOT fence]
file mkdir [file join $PK_FENCE .xschem]
set PK_KIDW [file join $PK_ROOT kid_write.tcl]
set PK_KIDR [file join $PK_ROOT kid_read.tcl]
ol_put $PK_KIDW [encoding convertto utf-8 [string map [list @SCRATCH@ $scratch] {
set ::netlist_dir {@SCRATCH@}
if {![llength [info commands ::op_param_lists::set_list]]} { puts "PKW=NOPROC" ; exit 0 }
catch {::op_param_lists::set_list class pkfence summary {{A a 0} {B b 1}}}
set rc 0
catch {::op_param_lists::write_conf} rc
puts "PKW=$rc"
puts "PKP=[::op_param_lists::conf_path project]"
exit 0
}]]
ol_put $PK_KIDR [encoding convertto utf-8 [string map [list @SCRATCH@ $scratch] {
set ::netlist_dir {@SCRATCH@}
if {![llength [info commands ::op_param_lists::get_list]]} { puts "PKR=NOPROC" ; exit 0 }
puts "PKPDK=[::op_param_lists::pdk]"
puts "PKR=[::op_param_lists::get_list class pkfence summary]"
puts "PKR2=[::op_param_lists::get_list class pkfence annotation]"
exit 0
}]]
## `pk_child` and `pk_field` are defined in the section preamble above, because
## row PK14 needs a child process too.
set PK20_W [pk_child $PK_FENCE NONE $PK_KIDW]
set PK20_F [file join $PK_FENCE .xschem op_param_lists.conf]
set PK20_R [pk_child $PK_FENCE NONE $PK_KIDR]
check {PK20 THE TWO-PROCESS FENCE (issue 1380): one process sets a list and Saves, and a SECOND, FRESH process reads it back through the startup path alone - it calls neither `load` nor `load_conf`, so if xschem.tcl ever stops reading the settings file back this row goes red where a same-process round trip cannot} \
  [list [pk_field $PK20_W PKW] \
        [expr {[pk_field $PK20_W PKP] eq $PK20_F ? 1 : 0}] \
        [expr {[file isfile $PK20_F] ? 1 : 0}] \
        [pk_field $PK20_R PKR]] \
  [list 1 1 1 {{A a 0} {B b 1}}]

## Now the PDK axis, across processes, with the PDK arriving the way a real
## open_pdks launch supplies it: in the ENVIRONMENT, before xschem starts, so
## the startup `load` itself sees it. Three launches, one file.
ol_conf $PK20_F {
  {version 2}
  {param class pkfence summary A a 0}
  {param class pkfence summary B b 1}
  {param class pkfence annotation NEUTRAL n 0}
  {[pdk pkskyA]}
  {param class pkfence annotation SKY s 1}
  {[pdk pkgfD]}
  {param class pkfence annotation GF g 2}
}
set PK21_S [pk_child $PK_FENCE pkskyA $PK_KIDR]
set PK21_G [pk_child $PK_FENCE pkgfD  $PK_KIDR]
set PK21_N [pk_child $PK_FENCE NONE   $PK_KIDR]
check {PK21 THE PDK REACHES A FRESH PROCESS FROM ITS ENVIRONMENT, AND ONE FILE THEN ANSWERS THREE DIFFERENT LAUNCHES: with PDK set in the environment the startup load itself sees it, so the sky130-shaped launch gets the sky rows, the gf180-shaped launch gets the gf rows and NOT the sky ones, a launch with PDK unset gets the un-scoped row and neither section - and all three get the same un-scoped summary list, because a row with no PDK applies to every PDK} \
  [list [pk_field $PK21_S PKPDK] [pk_field $PK21_S PKR2] [pk_field $PK21_S PKR] \
        [pk_field $PK21_G PKPDK] [pk_field $PK21_G PKR2] \
        [pk_field $PK21_N PKPDK] [pk_field $PK21_N PKR2] \
        [expr {[pk_field $PK21_S PKR] eq [pk_field $PK21_G PKR] \
            && [pk_field $PK21_S PKR] eq [pk_field $PK21_N PKR] ? 1 : 0}]] \
  [list pkskyA {{SKY s 1}} {{A a 0} {B b 1}} \
        pkgfD  {{GF g 2}} \
        {} {{NEUTRAL n 0}} 1]

# --- the section leaves the store as it found it ----------------------------
ol_reset
ol_ans ::op_param_lists::forget_pdk
unset -nocomplain ::env(PK7SAVE)

set H_ROOT0 [lsort [glob -nocomplain -directory $repo -tails untitled*]]
check {H1 HYGIENE the suite creates no untitled* anywhere, leaves the repo's own project settings file byte-for-byte as it found it - which is the developer's file when they have one and still no file when they do not (issue 1381) - and left the cwd where it found it} \
  [list [expr {[lsort [glob -nocomplain -directory $repo -tails untitled*]] eq $H_ROOT0 ? 1 : 0}] \
        [llength [glob -nocomplain -directory $scratch -tails untitled*]] \
        [llength [glob -nocomplain -directory $here -tails untitled*]] \
        [expr {[ol_conf_stamp] eq $H_CONF0 ? 1 : 0}] \
        [expr {[pwd] eq $T_OLDPWD ? 1 : 0}]] \
  {1 0 0 1 1}

# ============================================================================
# THE CHECK-COUNT FLOOR — TRAP 7, WHICH THIS SUITE HAD NO GUARD RAIL FOR
# ============================================================================
# Copied verbatim in shape from KX_FLOOR (test_rdw_keys_1245.tcl:1713), which
# was minted after a run of that suite silently executed FEWER rows and still
# printed ALL PASS. Until item B5-3 this suite had no floor at all.
#
# ⚠ THIS PARAGRAPH USED TO NAME THE WRONG MECHANISM, and the correction is
# worth more than the floor. It claimed ELEVEN of section BE's rows sit behind
# `if {[llength [info commands ::rdw::scope_dialog]]}` and would be skipped if
# that proc were missing. THEY DO NOT. That guard (:4230) wraps only the
# `rename`; the stub `proc ::rdw::scope_dialog` on the line after it is
# installed UNCONDITIONALLY, so every BE row runs whether or not the real proc
# exists. MEASURED by item B5-3's adversary: with `::rdw::scope_dialog` deleted
# before sourcing, this suite still ran 130 checks and still printed ALL PASS,
# and the row that actually went red was window **BT9** — which is where the
# real proc's existence is fenced, and where it belongs.
#
# WHAT THE FLOOR REALLY GUARDS is a section that returns early, an exception
# that unwinds past rows, and a genuinely conditional block — of which BE9's
# symlink arm is the one live example, since a filesystem that refuses a
# symlink would otherwise take its legs away silently. A green count is a
# statement about the FENCE; the denominator is the part nothing else watches.
#
# ⚠ IT IS A FLOOR, NOT AN EQUALITY. Adding rows must not red the suite: RAISE
# it when you add them, and NEVER lower it to make a run pass, which is the one
# move that would put the skipped-row defect straight back.
#
# ⚠ IT IS AN `incr fail`, NOT A `check`. A `check` would add itself to $npass
# and inflate the very number it is guarding.
#
# 114 (HEAD 59ef24af) + 13 (item B5's preserved button-column rows, sections BG
# and BE) + 3 (item B5-3's section DL) = 130.
#
# ⚠ AND RAISED 130 -> 135 BY ISSUE 1373, IN THE SAME COMMIT AS SECTION CL's
# FIVE ROWS: CL1 (the user's own complaint — `mos` reads MOS while the other
# four classmap classes come back untouched), CL2 (acronyms upper case, and
# every snake_case / part-number / unmapped key byte-identical), CL3 (the fence
# the user's data depends on: after a real write at `class mos` the store
# answers NOTHING under the display name, so the accessor renamed no key), CL4
# (source-time purity plus the anti-`string toupper` fence) and CL5 (the rc
# extension door, and the two tables staying two). All five run on BOTH arms.
# A floor is raised when rows are added and NEVER lowered to make a run pass.
#
# ⚠ AND RAISED 135 -> 151 BY ISSUE 1388, SECTION PK's SIXTEEN ROWS: PK0 (the
# identity, as the
# three shipped workareas actually declare it, and the two candidates that are
# measurably dead), PK1 (one definition of this launch's PDK), PK2 (an old file
# loads unchanged AND silently), PK3 (neutral applies everywhere, a PDK row
# beats it, and it leaks to no other PDK), PK4 (the PDK axis is a RANK, not
# file order), PK5 (a malformed header poisons its section), PK6 (`[pdk *]`
# really un-scopes), PK7 (a late declaration re-reads exactly, and never over
# the user's own edits), PK7b (the shipped rcs' own environment-then-declare
# order still re-reads -- the row minted because PK7 was green while a real
# sky130A launch silently lost its section), PK8 (Save edits the rows where
# they are and invents no
# section), PK9 (an appended list gets the un-scoped scope back), PK10 (another
# PDK's section is never rewritten), PK11 (the three workarea rcs really
# declare it), PK12 (what did NOT move), and PK20/PK21 -- THE TWO-PROCESS
# FENCE, owed since issue 1380 and the only rows in this file that read through
# the STARTUP path in a process that did not write it. All sixteen run on BOTH
# arms.
#
# ⚠ AND RAISED 151 -> 157 BY ISSUE 1388's REPAIR PASS, SIX ROWS ITS ADVERSARY
# EARNED — every one of them a place where the shipped code was wrong or
# unfenced while all sixteen rows above stayed green:
#   PK1b  the header speller and the header parser are inverses (deleting
#         `_pdk_why`'s `]` refusal outright left the suite green, and
#         `_scope_header`'s `pdk` arm had no caller at all)
#   PK1c  `forget_pdk` drops the identity and not the rows (replacing its body
#         with `return [load]` left the suite green)
#   PK5b  the WRITER never rewrites rows under a header nobody can read — PK5
#         looked like that fence and was not, because the reader had a second
#         mechanism and the writer has none
#   PK13  the emitted header's flavor paragraph is true INSIDE a section too;
#         F5's fixture is unsectioned, and the PDK axis had inverted file order
#         for every sectioned file
#   PK13b the two PDK arrival orders agree about ORDER, not only content — the
#         shipped rc path and a `PDK=... xschem` launch gave different winners
#   PK14  what a real workarea launch PRINTS: one sentence per skipped section,
#         none about its own, and no duplicate across the two reads
#   PK15  the tier is decided before the PDK is, and the emitted header says so
# (Seven names, six new numbers plus PK13b; all seven run on BOTH arms.)
## Issue 1345: put the reader's own precision back before the verdict.
if {$OL_EVP_SAVE eq {NOVAR}} { catch {unset ::ev_precision} } \
else { set ::ev_precision $OL_EVP_SAVE }

set OL_FLOOR 158
set OL_RAN [expr {$npass + $fail}]
if {$OL_RAN < $OL_FLOOR} {
  puts "FAIL: OLFLOOR the suite ran only $OL_RAN checks, below its floor of\
$OL_FLOOR — rows were SKIPPED, and a skipped row is not a passing one : FAIL"
  incr fail
}

# issue 2239: the gate's own banner (a whole line `OVERALL: ok (<n> checks)`), then `RESULT:` last.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"; puts "RESULT: ALL PASS ($npass checks)"; exit 0 } \
else { puts "OVERALL: notok"; puts "RESULT: $fail FAILED ($npass passed)"; exit 1 }
