# Receipt D-verify — stage D (issue 1919), the verifier

2026-12-05, 19:43 to 20:24 by the machine's clock. Clone `/home/analog/gopw` at `e9a2c521a`;
crew D's work is `9b4a84d25` and `e9a2c521a` on top of `2dabc8d4a`. Base build
`/home/analog/gb15` (`63d9e547f`), run and never written. My probes and logs are in
`/home/analog/gbs15/D/`, every one prefixed `v_`. I changed nothing in the clone but this
file. Nothing is committed.

The machine: load average 6 to 10 all through, 17 to 18 GiB of memory available. Every run
went through `nice -n 15 ionice -c 3`, one heavy process at a time. `run_suites.sh` was given
`SUITE_TIMEOUT=1200` from the start (the brief's allowance for a loaded machine); no suite
came near 200 s. The stage was wider than my box: the first, third and fourth attack lines
are done in full, the rest is sampled, and "What I did not do" says what.

## Verdict

The repairs hold. Every repaired suite is green in the clone on both arms; the rows I broke
the product for turned red for their own reason; all 116 newly registered case-and-arm
pairs pass the driver's rule when started the way the driver starts a case. One of them
leaves a file in the tree (finding 1). No row was repaired by asserting less than its
subject, with one hole and two judgement calls named below. The abort is located.

## Findings

1. **blocker for the gate by the driver's rule (a file left in the tree); a "should" by the
   brief's grading.** `test_scripted_shape_undo`, new in `hcases`, leaves
   `tests/untitled~.sch` (89 bytes) when it is started as `tests/run_regression.tcl` starts
   a headless case: working directory and `$PWD` both `tests/`. It edits the untitled
   buffer and sets no `autosave_backup`. Probe: `v_t1.sh h v_added_hcases.txt h1`, line
   `test_scripted_shape_undo h rc=0 0.2s T1-PASS ... | LITTER: > !! tests/untitled~.sch` in
   `v_t1_h1.txt`. I removed the file. Why the fix pass did not see it: its `t1arm.sh`
   starts through `gated_xschem.sh`, which hands xschem a private `$PWD`
   (`suite_cwd_for`), and the stand-in kept it; the driver's headless loop has `$PWD` =
   `tests/`, and that is where the product puts an untitled buffer's autosave. What the
   driver should know before grading it: the base tree's own run leaves the same path,
   written by cases that were registered before this stage
   (`/home/analog/gopa/tests/untitled~.sch`, 631 bytes, 13:03 today; the same in
   `/home/analog/gb15/tests/`), and `test_no_untitled_litter`'s header calls the class
   open. So `git status --short --ignored | /usr/bin/grep '~'` is not empty after a gate
   with or without this suite; this stage adds one writer to it and says in the issue file
   that a suite which leaves a file in the tree is a defect. Cure: `set ::autosave_backup 0`
   at the head of the suite (it never descends) and its name in the list
   `test_no_untitled_litter` holds.
2. **should.** `t9_byword` arm (e) (`test_results_select`, SEL462/SEL476) has a hole one
   step wide: a by-word read of a list-wrapped capture through an alias is not flagged.
   `set txt [lindex $after 0]` followed by `lindex $txt 3`, and `lassign $after blob cur`
   followed by `lindex $blob 3`, give 0 hits in the clone and 1 on the base (the base
   flagged the first line for the wrong reason, but it flagged it). Probe:
   `tclsh v_sel_holes.tcl`, output in `v_sel_holes.out`: base `alias=1 lassign=1`, clone
   `alias=0 lassign=0`; the direct form (`control-direct=1`) and `lassign [lindex $after 0]
   n f t` still fire. Cure: a `set X [lindex $v 0]` or `lassign $v X ...` on a listed name
   puts `X` on the plain list, with two fixtures in SEL476.
3. **should.** The second attempt of `tests/headless/run_suites.sh` (a suite that says
   `RESULT: SKIP (no log` is run again with a private `--logdir`) is held by no row.
   Probe: in the throwaway copy the `continue` of that block was replaced by `break`;
   see "Breaks made on purpose", C.
4. **should.** `test_dialog_answer` (`tests/headless/scratch.tcl`) does not bound a dialog
   that opens in ANOTHER toplevel than the ones its buttons name. At the bound it sets
   `timeout`, destroys the named toplevels and stops polling; the script goes on waiting
   on the dialog nobody named, and the outcome is never delivered. Probe: `v_dlg.tcl`,
   shape V4 (`v_dlg.log`): bound 2 s, and 15 s later `V4 NOT BOUNDED: ... toplevels up:
   ... .g`. Only the suite's watchdog (900 s) or the driver's timeout ends it then. This
   is the case the helper is most wanted for: the product raising a dialog a row did not
   expect. Cure: at the bound, take down every toplevel that was not there when the call
   began. The other shapes are as documented: no dialog `nodialog 0 0`; a script that
   waits 600 ms and opens nothing `nodialog 600 0`; two dialogs in a row `answered 156 2`;
   two dialogs with two buttons, both named, `answered 205 2`; the named toplevel with
   another button `timeout 2008 0` and the script returns.
5. **note (a judgement the fix agent asked for).** BK29: the literal table length (72)
   was dropped and the third element now counts the rows of the live table that name the
   action. What the row was written for (the action is bound once, on a chord that takes
   no canvas row for keysym 53) is still asserted, and more directly. What is lost is
   less than the fix receipt fears: for KEY rows the same suite's BK17 compares
   `src/keybindings.csv` byte for byte with a fresh generation from the live table, and
   it turned red when I added a binding (break A below). Only a binding of another device
   (a button or the wheel) added or removed by something else is now seen by no row of
   this suite. I agree with the repair and with leaving a count oracle to the user
   (decision 2 of `D-fix.md`): the literal was stale by nine rows.
   BK31 (length before the unbind, one less, the same again, with the guard that the
   dump was read) is the right form for a row about an unbind and a rebind; nothing lost.
6. **note (the other judgement).** SEL468/SEL469 resolving `{function arm}` where they
   resolved a line range: not a weakening. The subject of both rows is "the comment's
   pointer to the printer resolves", the two product comments already point by symbol,
   and a row that pins line numbers is what CLAUDE.md asks not to write. The rows turn
   red when a comment names another branch (shown below, on the real suite), when it goes
   back to a line range, and when the printer leaves the branch (the fix agent's
   `redfirst_sel468.tcl`, re-run: `0 0 0` in each case). SEL475 holds the resolver itself.
7. **note.** Under the driver the display cases share one `--logdir`
   (`tests/results/.actionlogs`), and two newly registered suites leave things there:
   `test_selflog_output` writes `selflog_gen.sch`, `selflog_gen~.sch` and
   `selflog_lcc.sch` beside the action log, `test_undo_link_symbols` a folder
   `undo_link_child`. Seen in my run's shared log folder `v_logdir_d1`. `git status` shows
   the folder `tests/results/` as one ignored line, so the gate's `~` check does not see
   them; a second run in the same tree finds them there (see "Registrations": both suites
   pass again with the leftovers present).
8. **note.** `pcall` of `test_raw_read_dispatch` now answers `.alert.b1` for every call
   and prints a `note:` line when a dialog was met; only SC06c and SYMP06b assert an
   outcome. An alert nobody expected, in any other call, is pressed away and counted by
   no row. It matters only on a display, where the suite is not registered (the abort);
   when it is, one row should hold the list of calls that met a dialog.
9. **note.** `test_undo_selection` is one of the seven suites given `source scratch.tcl`
   as a stall bound; with `XSCHEM_SUITE_WATCHDOG_MS=1` it still ends `ALL PASS` on a
   display (the other six end with exit 124 at once), so it never serves a timer and the
   watchdog cannot end it. Nothing is wrong today; its bound is the driver's 900 s.

## 1. The repaired rows

**Green in the clone, both arms** (`v_a_nogui.log`, `v_a_gui.log`; `run_suites.sh`, without
a display and on a private Xvfb with openbox): `test_results_select` 377 and 377;
`test_wave_sigbrowser_keys` 25 and 49; `test_wave_sigbrowser_0312` 20 and 69;
`test_ase_log_seam_0207` skip (needs Tk) and 49, the 49 being its second attempt with a
log; `test_selflog_output` skip and 89; `test_undo_link_symbols` 56 and 56;
`test_key_graph_context` skip and 75; `test_no_untitled_litter` 19 and 19;
`test_wave_subwindows` 302 and 610; `test_preview_name_inject_1601` 20 and 38;
`test_opa_window` skip and 126; `test_paste_modify_flag_0244` 445 and 445;
`test_placement_preview_doors` 210 and 211; `test_raw_read_dispatch` 139 and exit 134 (the
product abort, section 6); `test_netlist_log` ALL PASS on both, each time as its second
attempt. `tests/wire_stub_netlabel.tcl` in the clone (`v_wsn.log`): 78 ok, 0 FAIL,
`OVERALL: ok (78 checks)`, no work folder left.

**Red on the base build with the base's suite text** (a worktree of `63d9e547f` inside the
throwaway copy, binary and Tcl of `/home/analog/gb15`; `v_b1_nogui.log`, `v_b1_gui.log`,
`v_b1_wsn.log`):

- `test_results_select`, without a display: 5 FAILED (370 passed). SEL462 `got
  'test_calc_pick.tcl:4 1'`, SEL468 `got '0 0 0'`, SEL469 `got '0 0 0'`: the three of the
  receipt, for its reasons. The other two, SEL80 and SEL81 (the generated install rule),
  are my worktree's: it has no generated `src/Makefile`. Not a red of the base.
- `test_wave_sigbrowser_keys`: without a display 1 FAILED (24 passed), BK22; on the
  display 3 FAILED (46 passed), BK22, BK29, BK31.
- `test_wave_sigbrowser_0312`, display: 2 FAILED (67 passed), BF21a and BF24a.
- `test_ase_log_seam_0207`, plain display arm: 19 FAILED (12 passed), then `FATAL: bad
  window path name ".ciw"`; its first red is `PS0 action log open (needs --logdir)`.
- `tests/wire_stub_netlabel.tcl`: 54 ok, five `B5 ... (got '' want 'n'): FAIL`, then
  `Tcl_AppInit() error ... add_pin_stubs: schematic is read-only (use Edit > Make
  Editable ...)`: the script dies there, as the receipt says.

The rows that were red only under load or with the pointer in a certain place
(`test_wave_subwindows` SWK17, `test_preview_name_inject_1601` B14 and B16,
`test_opa_window` L13 and L14b) and the three suites that sat in a dialog are green or
endless on the base by themselves; for those I read the fix agent's substitution probes
and logs (`l_swk17_A.log`, `l_pvinj_early1.log`, `l_opa_late1.log`, `l_pmf_gui1.log`) and
did not repeat them.

**Does the new row still catch its defect?** By reading the diff of every repaired row,
and by the breaks below.

- SEL462, SEL476: the detector keeps arms (a) to (d); arm (e) narrows what is flagged
  for a list-wrapped capture to reads of its element 0. Hole: finding 2.
- SEL468, SEL469, SEL475: finding 6. Element 1 of SEL469 is stronger than it was (the two
  citations must be equal AND not empty).
- BK22: counts the id in `callback.c` with `/* */` comments cut out; the cutter has its
  own control element. `tclsh v_bk22.tcl`: clone, whole file 3, code only 2; the copy
  with a second binding site, code only 3; no line of `callback.c` has `/*` inside a
  string literal, so the cutter eats no code.
- BK29, BK31: finding 5.
- BF21a, BF24a: the row text is unchanged; the fixture toplevel is asked for the width
  the row's first element needs, with a bounded wait. Not broken on purpose.
- `test_ase_log_seam_0207`: its rows are unchanged; it now says SKIP without a log and
  runs with one (49 checks on the display through plain `run_suites.sh`, and as a
  display case of the driver).
- `tests/wire_stub_netlabel.tcl` band B5: the count rows read the wires the call added
  (`{{} n}`), which is the sheet and not the answer; the refusal row asserts the error
  and its cure, and the row after it ("no mutation") still reads the sheet.
- SWK17: the row and its expectation are unchanged; the pointer is parked first and a new
  row counts readings taken with the pointer over a window.
- B14, B16: the same condition; `drv` waits for the list to hold the file, with a
  deadline, and names what was missing.
- L13, L14b: unchanged; L13a and L14c are new rows above them that say what answered and
  where the focus was.

**Breaks made on purpose** (throwaway copy `/home/analog/gopwx`, the clone's suite text):

- A. A second `set_input_binding(DEV_KEY, 'b', ControlMask|Mod1Mask|ShiftMask,
  ACTX_CANVAS, "wave.show_in_signal_browser")` in `src/callback.c`, rebuilt (no warning;
  `v_make.log`; the copy's binary read the copy's Tcl, `v_share.log`).
  `test_wave_sigbrowser_keys` on the display (`v_b2_gui.log`): 4 FAILED (45 passed): BK22
  (three mentions in code), BK29 (two rows name the action), and also BK16 (my chord is
  on keysym 98, which that row lists) and BK17 (`src/keybindings.csv` is no longer
  byte-identical to a fresh generation from the live table). BK31 stays green, as it
  should: the unbind and the rebind still move the table by one. BK17 matters for
  finding 5.
- B. Text only, `test_results_select` without a display (`v_b2_nogui.log`): 2 FAILED
  (375 passed). The comment above `ase::raw_indices` made to cite `what == 5 arm`: SEL469
  `got '0 0 0'`, SEL468 green (its comment was not touched). A by-word read of a
  list-wrapped capture put into `tests/headless/test_calc_pick.tcl` (`set vbad [lindex
  [lindex $vprobe 0] 3]`): SEL462 `got 'test_calc_pick.tcl:1 1'`.
- C. `tests/headless/run_suites.sh` with the second attempt taken out (`continue` made
  `break`), without a display (`v_b3_nogui.log`): `test_netlist_log` is `SKIP ... (no
  log)` again, and `test_audit_classifier` is still ALL PASS (75 checks). No suite of the
  tree names `nogui_logdir` or `_relog` (grep). `test_home_isolation` showed 1 FAILED
  there, row G2, and that is my copy's: it lists the scripts under the worktree `base/` I
  had put inside it (`v_b3_home.log`); in the clone the suite is green. So no row turns
  red: finding 3.
- D. `set mvst normal` in the trace menu builder of `src/wave_viewer.tcl` (the Move entry
  live on a strip with one trace, the defect of issue 1662). `test_wave_subwindows` on the
  display (`v_b2_gui.log`): 2 FAILED (608 passed), both SWK17 rows, reading `{Move to
  Separate Strip} normal`; the new pointer row stays green.

## 2. The suites that now set `autosave_backup` 0

`git diff 2dabc8d4a e9a2c521a` adds the line in 32 files: the 31 suites and
`test_no_untitled_litter`, which holds the guard's rows (`v_autosave31.txt` lists them with
their subject line). 26 are the fluid-drag, rotate-stretch and drag-selection suites (wire
routing after a drag), 5 are action-log suites (`test_actionlog_suppress_gate`,
`test_perform_action_image`, `test_key_make_sch_from_sel_log`, `test_shape_setprop_log`,
`test_toggle_editmode_log`). None is about the autosave, backup files, emergency saves or
the modified flag as a subject. What the switch gates in the product, by reading
`src/save.c`: `write_backup()`, and also `load_backup_as()` and `hierarchy_modified()`,
which act when the user goes down and up the hierarchy with unsaved edits. So the switch
is not safe for a suite that descends; none of the 31 does (`descend` appears in three of
them only inside the fixture's name `test_hier_descend_etc`). `test_perform_action_image`
asserts `xschem get modified` at one level, which the switch does not touch, and passes
with a log on the display (below). No finding.

## 3. The suites that say SKIP where they said ALL PASS, and `run_suites.sh`

The 30 suites (`v_skip30.txt` has 31 names: the 30 and `test_selflog_output`, whose skip is
new too), all through plain `run_suites.sh`:

- on the display (`v_skip30_gui.log`): 31 of 31 PASS, each with the note that the verdict
  is its run with `--logdir`. 30 end `RESULT: ALL PASS` with no count in the line,
  `test_selflog_output` with 89 checks.
- without a display (`v_skip30_nogui.log`): 24 PASS (each on its second attempt, a log
  and no Tk), 7 SKIP: six `(no Tk)`, one `(needs Tk/X ...)`. None red, none without a
  verdict.

Because the banner of these suites carries no count, I counted the rows of three of them
in a run with a log (`v_cnt_*.log`, `gated_xschem.sh --logdir`): `test_perform_action_wire_cut`
29 `ok` lines on the display and `SKIP (no Tk)` without one;
`test_actionlog_suppress_gate` 19 on the display and 19 without one;
`test_perform_action_undo` 47 on the display and `SKIP (no Tk)` without one. So the second
attempt runs the rows, on both arms where the suite has both.

The driver: of these only `test_perform_action_redo`, `test_perform_action_undo` and
`test_selflog_output` are registered, in `dcases` alone, where the driver passes
`--logdir`; so a registered one gets its log there. If one were scored without a log it
would be a counted failure and not a pass: `RESULT: SKIP` carries no whole-line
`OVERALL: ok`, and `regression_case_failed` wants one. In my driver-shaped run
(section 4) the three end `OVERALL: ok` with the shared log folder. `full_audit.sh` names
all 31 in its `logdir_tests` list, so it runs them with a log as before; where it used to
count a false ALL PASS for one started without a log it now counts a skip.

`test_audit_classifier`: ALL PASS (75 checks) on both arms, so section K still locks the
launchers' pass and death rules to `tests/banner_rule.tcl`, and C44 the skip predicate to
`full_audit.sh`'s. The stage did not touch those expressions; it added a second grep for
the two skip reasons and the loop around the run, which no row holds (finding 3).

## 4. The registrations

`tests/run_regression.tcl`: `hcases` 189 to 242 (+53), `dcases` 114 to 177 (+63), no
entry twice, every entry names a file (`v_lists.tcl`). That is 64 suites: 52 on both
arms, `test_raw_read_dispatch` headless alone, 11 on the display alone; 116
case-and-arm pairs. `planned_cases` of the next run is 3 + 242 + 177 + 1 = 423.

**`t1arm.sh`, read critically.** It differs from the driver in three ways that matter:
(1) on the headless arm xschem gets a private `$PWD` from `gated_xschem.sh`, where the
driver's headless loop has `tests/` (this hid finding 1); (2) the script is named by its
absolute path, where the driver names it `headless/<t>.tcl` relative to `tests/`; (3)
every case gets a new HOME, a new X server and a new log folder, where a lane of the
driver has one of each for all its cases (this hid finding 7). So I did not rely on it.

**My runner**, `v_t1.sh` with the stand-in `v_xs.py`, still through `gated_xschem.sh`
(the brief's spelling): working directory `tests/`, the script named `headless/<t>.tcl`;
headless arm: no DISPLAY, `--nogui --pipe -q --script`, `$PWD` = `tests/`, one HOME for
all cases; display arm: `--pipe -q --logdir <one folder for all> --script`, `$PWD` one
lane folder, one HOME for all, and ONE Xvfb with openbox for all 63 cases (the whole loop
under one `xvfb-run -n 330`, each case with `AUDIT_DISPLAY=$DISPLAY GUI_GATE=0`). Verdict
per case by `regression_case_failed` of the clone's `tests/banner_rule.tcl`; after each
case the new lines of `git status --short --ignored`. Bound 900 s a case, as the
driver's. It is still not the driver: one lane at a time, and the headless rows that ask
`devdisplay.sh status` for a display skipped (the driver hands them its private one).

**Result** (`v_t1_h1.txt`, `v_t1_d1.txt`; logs `v_m/<suite>.<arm>.<tag>.log`): 53 of 53
headless and 63 of 63 display cases `T1-PASS`: exit 0, a whole-line `OVERALL: ok`, no
death marker. Every check count equals the fix agents' final figures (`m_final.txt`,
`m_l_t1.txt`); none differs. Seven pass without a count in their banner
(`test_apply_hilight_log`, `test_netlist_log`, `test_perform_action_redo`,
`test_perform_action_undo`, `test_scripted_shape_undo`, `test_undo_selection`,
`test_wave_viewer_geometry`). One file left in the tree: finding 1. The 53 headless cases
took 34 s together, the 63 display cases 88 s (load average 6 to 10).

**The slowest ten** (seconds, suite, arm): 6.3 `test_no_untitled_litter` d; 6.2
`test_wave_viewer_geometry` d; 6.2 `test_wave_sigbrowser_i1315` d; 4.6
`test_ase_simchoice_1395` d; 4.5 `test_wave_axis_zoom` d; 4.3 `test_ase_simchoice_1395` h;
2.8 `test_wave_sigbrowser_sea` d; 2.8 `test_results_select` d; 2.8
`test_placement_preview_doors` d; 2.8 `test_no_untitled_litter` h. None is near 200 s.

**What one-at-a-time runs cannot show**, by reading the 64 suites (`v_static.txt`):

- No suite's text says `T1 LANES: runs alone`.
- A fixed path under `/tmp`: none is written. `test_apply_hilight_log` and
  `test_netlist_log` use `/tmp/..._[pid]`; every other `/tmp/...` literal in these suites
  is a name handed to a proc, not a file. Work files go through `test_scratch` or a
  variable derived from it (sampled: the five suites that write without naming
  `test_scratch`).
- A fixed path in the tree: the shared log folder, finding 7.
- The same suite on both arms at the same moment (52 of them): each lane has its own
  HOME, and scratch folders carry the process id; I found no name shared by the two.
- A simulator is started by `test_ase_cosim`, `test_ase_final`, `test_ase_final_gf180`,
  `test_ase_print_bracket_0167`, `test_ase_simchoice_1395`, `test_ase_view` (and the
  results and highlight suites name ngspice in fixtures). They passed here in 1 to 5 s
  each with the user's `ngspice`; two lanes can run two of them side by side, which my
  run does not measure.
- The pointer: `test_apply_hilight_log` and `test_wave_sigbrowser_i12` read or move it;
  both passed on the shared server after 40 other cases. The focus: 18 suites use
  `focus -force`; all passed on the shared server with openbox.
- The dev display: no suite needs it; the four that name `devdisplay.sh` do so in their
  header comment.
- `test_raw_read_dispatch` (headless) compares the listing of the repository root before
  and after (SC06b); a display case that wrote into the root at that moment would redden
  it. My litter check saw no display case write there.

**A second run in the same folders.** With the leftovers of finding 7 in the shared log
folder, `test_selflog_output` and `test_undo_link_symbols` were started twice more on the
display arm (`v_t1.sh d v_two.txt d1`, the last four lines of `v_t1_d1.txt`): `T1-PASS`
each time, 89 and 56 checks.

## 5. `test_dialog_answer` and the stall bounds

Finding 4 has the helper's four shapes. `test_suite_watchdog_1403`: ALL PASS (40 checks)
on both arms. The seven suites that were given `source scratch.tcl` as their stall bound,
with `XSCHEM_SUITE_WATCHDOG_MS=1` on the display with a log (`v_wd7.log`): six end at once
with exit 124 (`run_suites.sh` prints its fixed `TIMEOUT ... (after 300s)` for that code;
the seven took 2 s together), `test_undo_selection` ends `ALL PASS` (finding 9). Each
sources it as its first statement, by `[file dirname [info script]]`, which holds for the
driver's relative script name (they pass in section 4).

## 6. The abort inside `xschem netlist`

Located. Not cured, and not of this batch (the base build does the same).

**The stack** (valgrind on a private X server, the driver's spelling, the suite itself as
the probe; `v_vg.sh`, `v_vg1.log`):

```
Invalid free() / delete / delete[] / realloc()
   at free
   by my_free
   by global_spice_netlist
   by xschem_cmds_n          (the `netlist` arm of the dispatcher)
   by xschem
   by TclInvokeStringCommand ...
 Address 0x9 is not stack'd, malloc'd or (recently) free'd
```

Without valgrind glibc stops there (`free(): invalid pointer`, exit 134). Under valgrind
the run goes on and dies a little later with `Invalid read of size 1` in `strcmp` called
by `set_modify()`, address 0x0, then `FATAL: signal 11 ... while editing: (null)`.

**The function that frees** is `global_spice_netlist()` (`src/spice_netlist.c`), in its
tail after the loop over the symbols: `my_free` of `xctx->hier_attr[xctx->currsch -
1].templ`, `.prop_ptr` and `.sym_extra`. **Nothing allocated the block**: 0x9 is not a
block, it is what lies in front of `hier_attr[0]`, read with `currsch` 0.

**Why `currsch` is 0 there.** The netlister raises `xctx->currsch` to 1 and calls
`spice_block_netlist()` for each symbol; for a symbol with no schematic
`load_schematic()` (`src/save.c`) runs `tcleval("update")` and then the alert. That
`update` serves an Expose (X event 12) of ANOTHER window's canvas. `callback()`'s
`handle_window_switching()` borrows that window's context to redraw it
(`new_schematic("switch_no_tcl_ctx", ...)`) and then goes back; the way back is refused
by `new_schematic()`'s switch arm, because the context it came from has no widget
(`Tk_NameToWindow` answers NULL; this is the line `Warning: .x4.drw has been destroyed`).
So `xctx` stays on the other window, whose `currsch` is 0, and the netlister returns into
it: it frees `hier_attr[-1]`, would then free that window's `sch[0]` and take its
`currsch` to -1 (the later SIGSEGV).

Measured, not inferred: an instrumented cut of the suite (its first 869 lines and a 20 ms
trace; `v_rrd_cut.tcl`, logs `v_rrd_cut_plain.log`, `v_rrd_cut_d1.log` with `-d 1`):

```
V: before netlist: current=.x4.drw sch=symp_ok.sch currsch=0 ... ptr_over=.x2.drw
V: toplevels: .infotext .menubar .x2
load_schematic(): unable to open file: .../symp_lib/sy m.sch
handle_window_switching(): event=12, ui_state=0 win_path=.x2.drw
callback(): switching window context for redraw ONLY: .x4.drw --> .x2.drw
callback(): semaphore >=2 restoring window context: .x4.drw <-- .x2.drw
new_schematic("switch",...): Warning: .x4.drw has been destroyed
V: ... alert=0 current=.x2.drw sch=HOST_SC06; list {a currsch=0
V: ... alert=1 current=.x2.drw ...
free(): invalid pointer
```

The context has moved before the alert exists; the alert and its answer are not the
cause, only the reason an event loop runs there. `.x2` is the window the suite's row E13
opened (`hi_descend ... target=new_window`); `.x4.drw` is the context left current by rows
SC07 and SC08 (`xschem load_new_window` and `xschem new_schematic create` of a name that
cannot be opened), which has no toplevel of its own.

**The smallest reproduction I have** is that cut: copy `/home/analog/gbs15/D/v_rrd_cut.tcl`
into a tree's `tests/headless/` and run `env -u DISPLAY AUDIT_DISPLAY=private timeout 120
tests/headless/gated_xschem.sh --pipe -q --nolog --script tests/headless/v_rrd_cut.tcl`
(exit 134, three runs of three; with `-d 1` it prints the lines above). Three reduced probes
end alive and write the netlist: `v_abort_min.tcl` (a second context by
`load_new_window`, then one of a file that is not there, then the netlist; with and
without the failed load) and `v_abort_small.tcl` with `V_STEP=none` (two windows, the
alert answered). What the reduction lacks is the pair the suite has: a current context
with no widget AND a separate window that is exposed while the netlister waits. I
stopped there.

**Does a user meet it?** Not by the plain case. A netlist of a design with a missing
schematic, in a window of its own, the alert answered: ends well (control above, netlist
written). The abort needs the current context to be one that has no widget, which the
menus do not produce and a script does (the suite's two rows; a user's own script with
`xschem load_new_window` of a file that is not there, followed by a netlist, while
another xschem window is on the screen). So: reachable from scripts, not shown from the
GUI. The defect behind it is wider than the netlister: `handle_window_switching()`'s
redraw-only borrow leaves `xctx` on the borrowed window whenever the way back is refused,
whatever was running, and `global_spice_netlist()` (like `hier_psprint()`, same shape)
trusts `xctx` across an event loop.

**One more thing seen there, not understood.** `v_abort_small.tcl` with `V_STEP=focus`
(the other window's canvas is given the focus while the alert is up) or `V_STEP=enter`
(an `<Enter>` on it): xschem stops serving events, the alert's OK is never taken, and the
run is killed at its 60 s bound (rc 124; two of two each; with `-d 1` one `MyXCopyArea`
line and then nothing). No context switch is printed. `alert_` takes no grab and has a
`<Visibility>` binding that raises it above `.drw`; whether this is the product (a user
who clicks the other window while the alert is up) or my probe, I did not settle.
Reproduction: `cd /home/analog/gopw && env -u DISPLAY AUDIT_DISPLAY=private V_STEP=focus
timeout 60 tests/headless/gated_xschem.sh --pipe -q --nolog --script
/home/analog/gbs15/D/v_abort_small.tcl`.

## 7. `test_opa_window` L13 and L14b, and the rebuild of 12:53

The rebuild does not explain them.

- Every file of the simulator's install has the time 12:53:29 and none a later one (30
  files under the stage folder that `~/.local/bin/ngspice` points into, binary, code
  models and `spinit` among them; read with `find -newermt`, nothing written there by me).
- The case ran later. The baseline's shared log folder
  (`/home/analog/gopa/tests/results/.actionlogs`) still holds the action log whose launch
  line names `headless/test_opa_window.tcl`: last written 13:03:38. The log of the display
  case before it in the list (`test_wire_drag_junction_1740`) was last written 13:01:33.
  So the case started after 13:01:33, eight minutes after the install was complete, and
  the ngspice its analyzer used was started from the complete new build.
- That ngspice answered rows L1 to L12 of the same run before L13 went red
  (`/home/analog/gopa/tests/headless/test_opa_window.disp.log`), and the rows after L14b.

An indication about the other candidate, not a proof: the case lasted at most about two
minutes (13:01:33 to 13:03:38), under a load at which the triage measured 144 s for the
suite alone. A solve that had waited for this suite's 60 s limit does not fit into that,
so the answer that did not come was more likely a refused solve or an ngspice that ended
than a limit that ran out. I found nothing shared between the two lanes that would end
it: `test_opa_engine` (the other lane at that minute) ends only its own child, by the
process id it reads from `/proc/<guard>/task/<guard>/children`; both suites keep their
saved decks under their own scratch folder; pipes and work folders carry the process id.
Why no answer came is still not known. Row L13a now states it the next time.

## Suites run, with counts

Without a display (`v_a_nogui.log`, 18 of 18 passed, 6 skipped themselves) and on a
private Xvfb with openbox (`v_a_gui.log`, 23 of 24), `SUITE_TIMEOUT=1200` set and never
needed:

- the repaired suites: section 1;
- `test_perform_action_undo`, `test_perform_action_redo`: skip (no Tk) and ALL PASS;
- `test_home_isolation` 123 and 123; `test_audit_classifier` 75 and 75;
  `test_regression_concurrency_1476` 70 and 70; `test_t1_display_arm` 29 and 29;
  `test_suite_watchdog_1403` 40 and 40; `test_no_untitled_litter` 19 and 19;
  `test_startup_quiz` 322 and 407; `test_issue_stamp` 102 and 102;
- the one that is not green: `test_raw_read_dispatch` on the display, exit 134.

After them `git status --short --ignored | /usr/bin/grep '~'` printed nothing
(`v_a_tilde.txt`, empty), and again at the end.

## What I did not do, or only sampled

- The driver itself was not run (constraint 2). Two lanes side by side, the dev display,
  and the load of a whole run are not measured; section 4 says what my runner shares
  with the driver and what it does not.
- Red on the base with the old text: done for the rows that are red there by themselves.
  Not repeated for SWK17, B14/B16, L13/L14b (they need the pointer, a race or a late
  answer: the fix agent's substitution probes were read, not re-run) nor for the three
  suites that sat in a dialog (its logs show 239 s and 419 s of nothing).
- Breaks on purpose: BK22, BK29, SEL462, SEL469 and SWK17 on the real suites. Not made
  for BK31, BF21a/BF24a, B14/B16, L13/L14b, the wire-stub rows and the rows HY1/HY2: judged
  by the diff.
- The 64 suites were read by grep for the hazards of section 4, not line by line.
- The abort was not reduced below the cut of the suite, and the stop described at the end
  of section 6 was not looked into.
- `full_audit.sh` was not run.

## Decisions that are the user's

None new. Decision 2 of `D-fix.md` (a count oracle for the binding table) stands as the
fix agent put it; finding 5 has my view.

## New defects, beside the stage

1. `handle_window_switching()` (`src/callback.c`) leaves `xctx` on the window it borrowed
   for a redraw when `new_schematic()` refuses the way back (a current context with no
   widget); `global_spice_netlist()` then frees through a wrong index. Section 6:
   stack, trace and reproduction. Reached from a script; not shown from the GUI.
2. Perhaps: xschem stops serving events when another window's canvas gets the focus or
   an `<Enter>` while the netlister's alert is up. Section 6, last paragraph. Not settled.
3. `xschem load_new_window` and `xschem new_schematic create` of a name that cannot be
   opened leave a context current that has no widget (seen in the trace: `current=.x4.drw`,
   toplevels `.infotext .menubar .x2`). It is the precondition of defect 1.

## The clone and the machine afterwards

Nothing is committed. `git status --short` shows this receipt and the driver's
`CREW_BRIEF.md` as untracked and nothing modified. `git status --short --ignored |
/usr/bin/grep '~'` prints nothing. `tests/headless/.scratch` is empty.
`/home/analog/gopwx` is removed. `/home/analog/gb15` was run and not written.

Files my runs made in the clone and I removed, each by its own path:
`tests/untitled~.sch` (finding 1); under `tests/headless/.scratch/` the folders of the
probes that were killed or died (`_rawdisp_1645642` of the valgrind run,
`_suitecwd_*` and `_vabort_*` of the stopped small probes). In `/tmp`, removed by the
names my logs printed: five `xschem_emergencysave_sub_*` folders of the stopped small
probes, the two work folders the 1 ms watchdog probe left
(`atom15_apply_hilight_log_work.1986146`, `atom14_netlist_work_1986225`), and the three
`tmp.*` folders that were the HOME of my two `xvfb-run` loops and of the valgrind run.
Left where they are: the other `xschem_emergencysave_*` folders (not mine, the newest is
of 2026-12-01), and about two dozen `xschem_undo_*` and `xschem_web_*` folders with times
inside my session; those of my aborted and stopped probes are among them, but I cannot
tell them by name from another session's, so I removed none.

A mistake of mine on the way, without effect on a result: the first form of
`v_abort_small.tcl` pressed the alert's OK from the same timer that made the step, so
when the step did not return the probe waited on itself; the second form presses through
`test_dialog_answer`. The stop described at the end of section 6 is of the second form.
