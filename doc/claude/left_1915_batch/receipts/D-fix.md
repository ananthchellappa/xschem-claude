# Receipt — crew D, first fix pass (stage D, issue 1919, parts 1, 2, 5 and 6)

2026-12-05, 18:04 to 19:05 by the machine's clock. Clone `/home/analog/gopw` at
`2dabc8d4a`; base build `/home/analog/gb15` (`63d9e547f`), run and never written; probes,
logs and helper scripts in `/home/analog/gbs15/D/`. Nothing is committed. Parts 3 and 4 of
the stage (the rows that need a quiet machine) were not started: they are the second
agent's.

No file under `src/` changed, so there was no build. Every row of this pass that was red
turned out to be the row, its fixture or its launcher; the one exception is `G2sens`, which
is the product and the user's decision, and which I left red.

The machine: load average between 6 and 9.5 all through, 17 GiB of memory available. Every
run went through `nice -n 15 ionice -c 3`, one at a time. `run_suites.sh` was given
`SUITE_TIMEOUT=900` from the start (the brief's allowance for a loaded machine); no suite of
this pass came near 200 s except the ones named below.

## What changed, in one place

112 tracked files, all tests and documents (`git diff --numstat`: 108 suites under
`tests/headless/`, and the four named last here).

- Rows and fixtures repaired: `tests/headless/test_results_select.tcl` (`t9_byword` arm (e),
  `t9_cite`, `t9_savec`, rows SEL468, SEL469, new SEL475 and SEL476),
  `test_wave_sigbrowser_keys.tcl` (BK22, BK29 with `bk_nact`, BK31),
  `test_wave_sigbrowser_0312.tcl` (the fixture toplevel before BF21a),
  `test_ase_log_seam_0207.tcl` (skip without a log, banner), `test_selflog_output.tcl` (Tk
  gate, skip without a log, a scratch copy, `keydelta1`, row K0, the Alt-F and Alt-R rows,
  HY1, HY2, banner), `test_undo_link_symbols.tcl` (the child churns a scratch copy, HY1,
  HY2, banner), `test_key_graph_context.tcl` (Tk gate, scratch copy, `kg_sheet`, FX0, HY1,
  HY2, banner), `test_no_untitled_litter.tcl` (section F: F1 to F4, `f_code`, `f_tildes`,
  banner).
- `set ::autosave_backup 0` before the first load: the 26 suites that drag a fixture of
  `tests/from_user`, `tests/headless/fixture_0105_pre.sch` or the SANDBOX sheet, and five
  suites of the action-log family that edit a tree sheet: `test_actionlog_suppress_gate.tcl`,
  `test_perform_action_image.tcl`, `test_key_make_sch_from_sel_log.tcl`,
  `test_shape_setprop_log.tcl`, `test_toggle_editmode_log.tcl`.
- `RESULT: ALL PASS` of a no-log arm turned into `RESULT: SKIP (no log)`: thirty suites.
- A Tk gate (`RESULT: SKIP (no Tk)`) before the log gate: `test_perform_action_break_wires`,
  `_image`, `_wire_cut`, `_redo`, `_toggle_ignore`, `_undo` and `test_toggle_editmode_log`.
- The `OVERALL: ok` line before `RESULT: ALL PASS`: the suites that are registered now and
  did not print it.
- `source scratch.tcl` as a stall bound: seven suites (named under part 2).
- `tests/headless/run_suites.sh`: the second attempt with `--logdir`, the SKIP reason.
- `tests/run_regression.tcl`: `hcases` +51, `dcases` +61, two comment blocks.
- `tests/wire_stub_netlabel.tcl`: `add_stubs`, the refusal row, scratch folders, HY1, HY2,
  banner.
- `doc/claude/TEST_LESSONS.md`: four lessons at the end of section 5.
- New: `doc/claude/issues/1919-*.md`, this receipt.

## How things were run

`/home/analog/gbs15/D/rs.sh <tree> <binary tree> <nogui|gui|logdir> <log> <suite>...` is
`env -u DISPLAY AUDIT_DISPLAY=private XSCHEM=<binary tree>/src/xschem
tests/headless/run_suites.sh [--nogui|--logdir] <suite>...` at low priority, started in the
clone's root. "With the base build" below means the clone's suite file and the binary (and
therefore the Tcl) of `/home/analog/gb15`; nothing is written into that tree this way.
`gx.sh` is the same for `gated_xschem.sh`, keeping the whole output.

For the registrations I needed the two arms as `tests/run_regression.tcl` starts them, which
`run_suites.sh` does not do (it starts in the repository root and passes `--nolog`).
`/home/analog/gbs15/D/t1arm.sh` starts each suite through `gated_xschem.sh` with a stand-in
for the binary (`xs_in_tests.py`) that changes to `tests/` and then becomes the real binary:
arm h is no DISPLAY (`AUDIT_DISPLAY=none`), `--nogui --pipe -q --script`; arm d is a private
Xvfb with openbox, `--pipe -q --logdir <dir> --script`. The verdict of each arm is
`regression_case_failed` of `tests/banner_rule.tcl` over the captured output
(`verdict.tcl`). This is not the driver itself (I may not run it), and it runs one suite at
a time on a private display, not two lanes.

A mistake of mine on the way, repaired: the first stand-in was a bash script, and bash
replaces an inherited `$PWD` that is not its working directory, so the private start
directory `gated_xschem.sh` hands down was lost and one run wrote `untitled~.sch` into the
clone's root (18:21:08, during `test_wave_hilight` or `test_wave_legend`). I removed that
file and rewrote the stand-in in Python. The first measurement (files `m_c1.txt`,
`m_c2.txt`) was taken with the bash one; every suite that is registered was measured again
with the Python one (`m_r1.txt`, `m_r2.txt`, `m_final.txt`).

## Part 1: item 13, row by row

Before any change, clone and base build, `run_suites.sh` (`p1_clone_nogui.log`,
`p1_clone_gui.log`, `p1_base_gui.log`, `p1_base_logdir.log`, `p1_clone_logdir.log`). The
clone and the base build gave the same answers everywhere, so stages A to C moved nothing
here:

- `test_results_select`: 3 FAILED (372 passed) on both arms: SEL462, SEL468, SEL469.
- `test_wave_sigbrowser_keys`: without a display 1 FAILED (24 passed), BK22; on the display
  3 FAILED (46 passed), BK22, BK29, BK31.
- `test_wave_sigbrowser_0312`: ALL PASS (20) without a display; on the display 2 FAILED
  (67 passed), BF21a and BF24a.
- `test_ase_dialogs`: ALL PASS (37) without a display; on the display 1 FAILED (390
  passed), G2sens.
- `test_ase_log_seam_0207`: skips itself without Tk; on the plain display arm 19 FAILED
  (12 passed) and then `FATAL: bad window path name ".ciw"`; with `--logdir` ALL PASS (49)
  on both builds.

What each was, and what I did (the issue file has the same in fewer words):

**SEL462, the row.** `t9_byword` in `tests/headless/test_results_select.tcl` tainted any
variable set on a line naming `xschem raw info`. `test_calc_pick.tcl` sets `info0`, `after`
and `setup` to `list <blob> <calc::wave_dest_cur>` and then reads `lindex $after 0` (the
whole blob, split by line) and `lindex [lindex $after 1] 1` (the other element): four hits,
none a by-word read (`byword.tcl` prints them). I added arm (e): a capture of the form
`list [<blob command>] ...` puts the name on a second list, and a hit for such a name is a
by-word read of its element 0 (`lindex [lindex $v 0] n`, a three-variable `foreach` over
`[lindex $v 0]`, and the other `l*` verbs). New row SEL476 with five fixtures: the
`test_calc_pick` shape (0 hits), two by-word reads of element 0 (1 each), the same helper
returning the blob bare (1, still arm (d)), and the scope (0 in the next proc). Red first:
`redfirst_sel476.tcl` runs the five fixtures through the base suite's detector and the
clone's: base `2 1 1 1 0`, clone `0 1 1 1 0`; on `test_calc_pick.tcl` base 4 hits, clone 0.

**SEL468 and SEL469, the rows.** The comments above `wviewer::rawinfo_parse`
(`src/wave_viewer.tcl`) and `ase::raw_indices` (`src/ase.tcl`) already cite "extra_rawfile()'s
what == 4 arm in src/save.c", by symbol, and say why. The rows still parsed
`save.c:<a>-<b>`, got nothing, and read `0 0 0`. `t9_cite` now returns `{function arm}`
from that wording and `t9_savec` returns the text of that branch of that function (from the
function's definition line to the first `}` at column 0; the branch from its
`if(what == <n>` to the next `} else`). SEL468 is as before in its first two elements (the
cited place holds `" current` and `sim_type ?`); its third, which was "the old line range
does not hold the printer", is now "the neighbouring branch (3) of the same function does
not". SEL469: both comments cite the same thing and it is not empty, it resolves, and
branch 5 does not hold the printer. New row SEL475: the neighbouring branch is found and is
another text; a function `src/save.c` does not define, a branch the function does not have,
and a comment with a line range all resolve to nothing. Red first, three broken variants
computed with the clone's two procs outside xschem (`redfirst_sel468.tcl`,
`redfirst_sel468.out`): the comment back to a line range gives SEL468 `0 0 0`; the comment
naming branch 3 gives `0 0 0`; a copy of `save.c` with the branch test renumbered gives
SEL468 `0 0 0` and SEL469 `1 0 0`. The real tree gives `1 1 0` and `1 1 0`.
*For the verifier:* this replaces a line-range check by a symbol check, as CLAUDE.md asks
and as the product's comments already did. The rows no longer notice lines put in above the
printer, which is what they were written to notice; they notice the printer leaving the
branch.

**BK22, the row.** `src/callback.c` names `wave.show_in_signal_browser` three times: the
registry row, the `set_input_binding` call, and a comment about the Ctrl-R, Ctrl-V and
Ctrl-Alt-V chords. The row wanted exactly two in the whole file. It now counts in the file
with `/* */` comments cut out, and a third element checks the cutter on a two-mention
string. I did not reword the comment in `callback.c`: that would have been a C change for a
row's sake.

**BK29 and BK31, the rows.** Both held the table's length as literals (72, and 71 after the
unbind); the live table has 81 rows today (`p1_full_keys.log`). I looked for something in
the tree that says how long the table should be and found nothing: `src/keybindings.csv`
has 68 key rows, `src/callback.c` has 62 `set_input_binding(` sites. So BK29's third
element is now the number of rows of the live table that name the action (one), and BK31
measures the length before its unbind and asserts one less and the same again, with a guard
that an unreadable dump reds the row. *For the verifier:* this is the one place of this
pass where a literal was dropped and not restated. What is lost: the row no longer notices
a binding added to or removed from the table by something else.

**BF21a and BF24a, the fixture.** `bf_width` sets the frame's width to
`BFNEED + reqwidth(err) + 40`; the frame is packed in a toplevel fixed at 900 px; the bar's
requirement is 645 px today and the wide target passed 900, so the first element ("the bar
really got the width") was 0 while flat, order and mapped were right
(`p1_full_0312.log`). The toplevel is now asked for the target plus 60, with a bounded
wait (3 s at most, ends when the width is reached), and prints what it got. Row text
unchanged.

**G2sens, the product; not changed.** See "Decisions that are the user's".

**`test_ase_log_seam_0207`, the launcher.** Its header says it must have `--logdir`; the
plain display arm of `run_suites.sh` passes `--nolog`. The suite now prints a `skip:` line
and `RESULT: SKIP (needs --logdir; ...)` when no log is open, and `run_suites.sh` runs it
again with a log. It also prints the `OVERALL: ok` banner and is registered on the display
arm, where the driver passes `--logdir`.

After (`e1_ressel_nogui.log`, `e2_gui.log`, `e3_nogui.log`, `e4_gui_base.log`,
`m_final.txt`): `test_results_select` ALL PASS (377) on both arms; `test_wave_sigbrowser_keys`
25 without a display and 49 on it; `test_wave_sigbrowser_0312` 20 and 69;
`test_ase_log_seam_0207` 49 on the display through plain `run_suites.sh` (second attempt),
skip without Tk. With the base build's binary on the display: `test_results_select` 377,
`test_wave_sigbrowser_keys` 49, `test_wave_sigbrowser_0312` 69, `test_selflog_output` 89
(`e4_gui_base.log`), which is what "the row was wrong, not the product" predicts.

## `tests/headless/run_suites.sh`

Two changes. (1) The body of the per-suite run is in a `while :; do ... break; done` that
goes round a second time, once, when the suite skipped itself and its output has a line
`RESULT: SKIP (no log` or `RESULT: SKIP (needs --logdir`: the second attempt keeps the arm
and swaps `--nolog` for a private `--logdir` (a new internal mode `nogui_logdir` for the
`--nogui` arm). A `note:` line under the verdict says the verdict is the second attempt's.
(2) The SKIP line prints the suite's own first skip line where it printed "no X". The skip
predicate that `test_audit_classifier` row C44 compares with `full_audit.sh` is untouched;
the header (which is the `--help` text) says what the second attempt is.
`full_audit.sh` is not changed: it has its own list of suites that need `--logdir`.

Seen working: `test_netlist_log` now reads `PASS ... RESULT: ALL PASS` with the note on
both arms (`e2_gui.log`, `e3_nogui.log`); before it was `SKIP (self-skipped: no X)` on both.

## A family found on the way: ALL PASS with nothing run

`test_perform_action_undo` and `_redo` looked green on both arms in the first measurement.
Without a log they print "deferred (no --logdir; ...)" and then `RESULT: ALL PASS`, having
run no row. Thirty suites carry that block (`test_actionlog_suppress_gate` and 29
`test_perform_action_*`; `deferred.txt`). In each I changed that one line to
`RESULT: SKIP (no log)`, so `run_suites.sh` now runs them with a log. Result on the display
(`k_deferred_gui.log`): 30 of 30 ALL PASS. Two of them then left files, which is the
subject of the next part.

The whole family that skips itself without a log is 46 suites (`nolog_family.txt`: every
suite with a line `RESULT: SKIP (no log`). All 46 through plain `run_suites.sh` on the
display (`z_nolog_gui.log`): 46 of 46 pass, each on its second attempt. Without a display
(`z_nolog_nogui.log`) the second attempt, which has a log and no Tk, was an arm nobody had
ever run: 3 FAIL (`test_perform_action_break_wires` 1 row, `_image` 2, `_wire_cut` 9) and
4 with no verdict (`test_perform_action_redo`, `_toggle_ignore`, `_undo`,
`test_toggle_editmode_log`). These seven were written for a display and a log (their
headers name `full_audit.sh`'s list of log suites), so I gave each a Tk gate before its log
gate, as nine suites of the family already have. After that, without a display
(`y_nolog_nogui.log`): 30 pass, 16 skip with `(no Tk)`, none red. That run also showed
`xschem_library/examples/nand2~.sch` once more (written 18:57:51, on the display run):
three more suites of this family load `nand2.sch` from the tree and edit it
(`test_key_make_sch_from_sel_log`, `test_shape_setprop_log`, `test_toggle_editmode_log`).
They got the autosave guard; the nine suites touched last were run again on both arms
(`y_ten_gui.log` 9 of 9 pass, `y_ten_nogui.log` 1 pass and 8 skip) and the clone was clean.

## Parts 5 and 6: files left in the tree

**Whose doing the autosave is.** `write_backup()` (`src/save.c`) is called from
`set_modify()` when a sheet becomes modified, and writes `<name>~.sch` beside the sheet
unless the Tcl variable `autosave_backup` is false; `remove_backup()` runs on a save,
`remove_backup_if_owned()` when the user declines the edits at a close or quit (by reading,
not driven). A sheet that is only loaded gets none: `test_key_graph_context` now loads its
example, measures it, and loads the copy, and row HY1 finds no autosave beside the example.
So the user would meet the file only beside a sheet they edited and did not save, after a
crash or a kill; all the files below came from suites that edit a tree sheet and call
`exit`. That is the product working as meant, and a defect of each suite.

**Which suite wrote what** (each run alone on the display arm, the folder listed after each;
loop in this session, logs `f_<suite>_<arm>.log`). Without a display all of these skip
themselves and leave nothing.

- `tests/from_user/before_3~.sch`: `test_fluid_loop_0088` and `test_fluid_reversal_0089`,
  each of them.
- `tests/from_user/before_5~.sch`: `test_fluid_reversal_0096` and
  `test_drag_keeps_selection`, each of them.
- `tests/from_user/before_39~.sch`: `test_fluid_compact_named_crossbar_0138`,
  `test_fluid_diagonal_shove_throughbody_0135`, `test_fluid_jog_separated_trunk_0136`,
  `test_fluid_second_gesture_body_cross_0139`.
- `tests/from_user/before_7~.sch`: `test_rotate_stretch_short_0104` (seen when I ran its
  committed text), and by the same code its three siblings.
- `tests/headless/fixture_0105_pre~.sch` and
  `xschem_libs_newsym/SANDBOX/test_hier_descend_etc/schematic/test_hier_descend_etc~.sch`:
  left by the run of all 26 after the first 18 had the guard, so by one or more of the
  seven suites that load `fixture_0105_pre.sch` and by `test_fluid_rotate_second_drag_0132`.
- `xschem_library/examples/tb_test_evaluated_param~.sch`: `test_key_graph_context`
  (`kgc_before.log`; the file was 1984 bytes, the example is 1923).
- `xschem_library/examples/nand2~.sch`: `test_undo_link_symbols` (its child), and
  `test_selflog_output`, and `test_actionlog_suppress_gate` once it really ran.
- `tests/headless/fixtures/image/image_embedded~.sch`: `test_perform_action_image`, once it
  really ran.

I removed every one of these files after the run that made it, by its own path.

**The cures.**

- Copy in scratch, for the three suites whose rows do not depend on where things are on
  the screen: `test_undo_link_symbols` (the child loads `$tmp/nand2.sch`), `test_selflog_output`
  (`$NAND2`, seven loads; it also stops using a path relative to the repository root, which
  is why it could not have run from `tests/`), `test_key_graph_context` (copy of the example
  and of `test_evaluated_param.sym`). Rows at the foot of each: HY1 no autosave beside the
  example in the tree (one that stood there before the run is named in a `note:` and not
  counted), HY2 the autosave is beside the copy (the control: a run that wrote none would
  pass HY1 for the wrong reason). `test_key_graph_context` also got FX0 (the copy has the
  example's instances, wires, and each instance's symbol name and type) and a Tk gate.
  Its 72 older rows pass on the copy; the full-view zoom differs from the example's
  (1.43 against 1.11), and `p_kgc_zoom.tcl` shows why: the zoom grows with the length of
  the copy's path (1.32 at 58 characters, 1.95 at 117), the symbols being the same, so it
  is the path the title block prints.
- `set ::autosave_backup 0` before the first load, for the 26 suites that drag a fixture of
  `tests/from_user`, `fixture_0105_pre.sch` or the SANDBOX sheet (`git diff --stat` names
  them: the `test_fluid_*` and `test_rotate_stretch_*` suites and
  `test_drag_keeps_selection`), and for `test_actionlog_suppress_gate` and
  `test_perform_action_image`. This is the guard `test_no_untitled_litter` already keeps
  for nine suites. I did not use a copy here because these suites measure routing at
  screen positions and a copy has another extent (above).
- `test_no_untitled_litter` section F: F1 control, F2 guard, F3 the derived source row, F4
  four children (`test_fluid_loop_0088`, `test_drag_keeps_selection`,
  `test_fluid_collinear_backbone_short_0105`, `test_fluid_rotate_second_drag_0132`), each
  must say ALL PASS and the three fixture folders must gain no `~` file; a child that
  skips itself gives a `skip:` line. Red first for F3: `redfirst_f3.tcl` runs the row's own
  loop over the base tree's suites: 26 load such a sheet, 26 without the guard; over the
  clone's: 26 and 0. F4's red is the list above. The suite is now in both lists.
- After the cures, all 26 in one `run_suites.sh` call on the display
  (`g_fromuser_gui.log`, and again at the end, below): 25 ALL PASS, 1 FAIL (see "New
  defects", 1), and no `~` file anywhere in the clone.

**`tests/wire_stub_netlabel.tcl`: the rows.** Crew A's logs
(`/home/analog/gbs15/A/c2_t_wire_stub_netlabel.log` and `..._base.log`) show 54 ok lines,
5 FAIL lines (`got ''` where a count was wanted) and then the script dying at its line 322
with "xschem add_pin_stubs: schematic is read-only (use Edit > Make Editable to enable
editing)". Both are the product's present contract, not defects: `run_core()`'s
`add_pin_stubs` arm says the count is no longer answered (the boundary clears the result on
success), and `perform_action()` refuses on a read-only sheet with an error. The script was
never updated, bands B6 and B7 never ran, and `wire_stub_work5/` stayed because the line
that removes it comes after the death. Now: a helper `add_stubs` returns the answer and
the wires added, and the nine count rows assert `{{} n}`; the refusal row asserts the error
and that it names Make Editable; the work folders are under `test_scratch`; HY1 (no
`wire_stub_work*` left in the start directory or the repository root, compared with what
stood there before) and HY2; an `OVERALL: ok` line. Run with the clone's binary and the
base build's (`wsn_after_gopw.log`, `wsn_after_gb15.log`): 78 ok, 0 FAIL, both. Break on
purpose: `wsn_leak.tcl`, a copy with band B5's folder back in `./` and its removal taken
out, turns HY1 red (`got '/home/analog/gopw/wire_stub_work5'`); I removed that folder.
I did not register this script: it is not of the families the plan names.

**`test_selflog_output`.** No verdict under `run_suites.sh` because it raised on
`open [xschem get actionlog_filename]` with no log. Now: a Tk gate, then
`RESULT: SKIP (no log)`. With a log on the display it had six red rows on both builds
(the receipt `A3-fix.md` says so; I saw them at `e2_gui.log`). Probes `p_keys.tcl`,
`p_selflog_ctx.tcl`, `p_keys2.tcl` (the last on both builds, same answers):

- At the key rows the sheet has 0 instances and 0 wires. The walk of sections 1 to 3 is
  delete, undo, redo, cut, undo, undo, redo, which ends on the deleted state
  (`14/20 del:0/0 undo:14/20 redo:0/0 cut:0/0 undo:14/20 undo:14/20 redo:0/0`). With nothing
  selected a transform key arms "click an object" and logs nothing. That is right.
- With a sheet: Shift-F, Shift-R, Shift-V log `xschem flip|rotate|flipv <x> <y>`; Alt-V
  logs `xschem flipv_in_place`; Alt-F and Alt-R log `xschem flip_in_place` /
  `rotate_in_place` for ONE selected object and `xschem flip 610 -260` /
  `xschem rotate 610 -260` for many, which is `standalone_group_transform` (the group form
  of `act_flip_in_place` and `act_rotate_in_place`).

So the rows: the sheet is loaded again before the keys (row K0 asserts it is not empty),
the two Alt rows are asserted on one object, and two new rows assert the group form on
many objects together with no `_in_place` line; one more row for Alt-V on one object.
ALL PASS (89) on the display with a log, in the clone and with the base build's binary.
Registered on the display arm.

## Part 2: registrations

`unreg.tcl` compares `tests/headless/test_*.tcl` with the names in the lists of
`tests/run_regression.tcl`: 307 of 526 suites were in no list before this pass, 246 after.
Of the families the plan names I took 68 by name (`family.txt`: `test_wave_*`,
`test_waves_gate`, `test_ase_*`, `test_results_*`, `test_raw_*`, `test_rdw_*`,
`test_graph_*`, `test_key_graph_context`, `test_gf180_ase_defaults`, `test_viewer_title`,
`test_close_with_viewer`, `test_hi_descend`, and every name with `undo`, `redo`, `hilight`
or `selflog_output`), plus `test_no_untitled_litter` because it now holds this stage's
rows.

**What the first measurement showed** (`m_c1.txt`, `m_c2.txt`, `m_class.txt`): only ten
suites passed the driver's rule as they were (the `test_wave_sigbrowser_*` ones that end
through `wvbs_finish`). Thirty-nine printed `RESULT: ALL PASS` on both arms and no
`OVERALL: ok` line, `test_wave_axis_zoom` among them, which the plan names as ready: the
driver would have scored every one a failure. Four more passed on the display and skipped
themselves without one.

**What I did.** `banner.tcl` adds `puts "OVERALL: ok ..."` just before a suite's own
`RESULT: ALL PASS` line, only when the suite has exactly one such code line and it is not
skip-shaped: 43 suites that way, `test_ase_bus_bits_0159` by hand, and the suites I edited
anyway. Then every candidate again on both arms (`m_r1.txt`), the registration
(`hcases` +51, `dcases` +61), then `test_suite_watchdog_1403`: row W20h red, naming seven
of them that reach the event loop with no stall bound (`test_apply_hilight_log`,
`test_graph_box_zoom_xy`, `test_netlist_log`, `test_perform_action_redo`,
`test_perform_action_undo`, `test_undo_selection`, `test_wave_viewer_geometry`). Each got
`source scratch.tcl` before its first statement; W20h green (40 checks); the seven measured
again (`m_r2.txt`).

**The final measurement** (`m_final.txt`, every registered suite, both arms, final file
states): 61 of 61 pass on arm d, and the 51 of `hcases` pass on arm h. Check counts,
h/d: ase_bus_bits_0159 23/43, ase_cosim 342/342, ase_current_repair 51/54, ase_final 82/82,
ase_final_gf180 35/35, ase_hier_pick_0161 22/22, ase_hier_plot_0168 31/31, ase_launch
28/44, ase_locked_wire_pick_0160 17/17, ase_print_bracket_0167 9/9, ase_result_case 3/3,
ase_savestate_adopt 13/27, ase_simchoice_1395 31/31, ase_sod_case 53/53, ase_unnamed_net
29/29, ase_view 32/36, gf180_ase_defaults 18/18, hilight_case_senders 21/30,
no_untitled_litter 16/19, raw_case_mode 277/277, raw_read_failure_0306 63/63,
results_dialog 31/57, results_select 377/377, undo_link_symbols 55/56, wave_axis_zoom
200/370, wave_casemode 74/134, wave_clear_all 3/76, wave_cursor_crossdb 93/93,
wave_drag_preview 43/94, wave_empty_strips 28/98, wave_hilight 139/196, wave_legend 68/79,
wave_modes 212/489, wave_sigbrowser_0312 20/69, _0315 16/28, _0318 5/17, _0319 24/35,
_2pane 108/108, _digital 26/82, _i11 50/74, _i12 40/126, _i1315 89/192, _i14 56/109, _keys
25/49, _sea 6/79, wave_sigsearch 146/250, wave_snap 64/106, wave_split_strip 80/223,
waves_gate 33/42; scripted_shape_undo and undo_selection pass on both without a count.
Display arm only: ase_dirty 41, ase_log_seam_0207 49, graph_box_zoom_xy 10,
key_graph_context 75, selflog_output 89, and apply_hilight_log, netlist_log,
perform_action_redo, perform_action_undo, wave_viewer_geometry without a count.

**The planned case count moves by +112**: `countlists.tcl` gives `tcases=3 hcases=189
dcases=114` for the file as committed and `tcases=3 hcases=240 dcases=175` now, and the
header's figure is their sum plus one, so 307 becomes 419. `skips=` will move too (for
example `test_no_untitled_litter` prints three `skip:` lines without a display, and
`test_ase_cosim` one on each arm); I did not derive it.

**Both simulators.** The seven candidates that touch a simulator (`test_ase_cosim`,
`_final`, `_final_gf180`, `_print_bracket_0167`, `_view`, `_simchoice_1395`,
`test_gf180_ase_defaults`) were run once more with `PATH=/usr/bin:/bin:$PATH`, which puts
ngspice 45.2 first (`m_r45.txt`): all pass on both arms. `test_ase_final` took 86 s and
98 s there, 1 s and 2 s on the user's build.

**Not registered, and why**: in the issue file, section "Not registered, and why".
From the measurement: `test_rdw_seam_1245` 1 FAILED (48 passed) on both arms, row G3b;
`test_rdw_window_1245` 214 pass without a display, 2 FAILED (270 passed) on it, K7 and K8;
`test_raw_read_dispatch` 137 pass without a display, killed at 400 s on the display
(`FATAL: signal 15`, last line "while editing: HOST_SC06"); `test_close_with_viewer` and
`test_viewer_title` die on the display with `error copying ""`; `test_graph_context` dies
without Tk at its line 9; `test_hi_descend` ends with "hi_descend headless: all checks
passed" and no banner; `test_undo_move_keep_selection` passes on both and ends through
`we_result`. I repaired none of these.

## Suites run at the end

Without a display, `run_suites.sh --nogui` (`z_req_nogui.log`): `test_home_isolation` ALL
PASS (123), `test_audit_classifier` (75), `test_regression_concurrency_1476` (70),
`test_startup_quiz` (322), `test_issue_stamp` (102), `test_suite_watchdog_1403` (40),
`test_results_select` (377). `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.
On the display (`z_req_gui.log`): `test_home_isolation` (123), `test_audit_classifier`
(75), `test_startup_quiz` (407), `test_issue_stamp` (102), `test_suite_watchdog_1403` (40),
`test_regression_concurrency_1476` (70), all ALL PASS. The 26 fixture-dragging suites on
the display, in their final state (`z_fromuser_gui.log`): 25 pass, 1 FAIL
(`test_rotate_stretch_short_0104`, new defect 1), nothing left in the tree. After the last
edits (the Tk gates and three guards) once more without a display (`y_last_nogui.log`):
`test_results_select` (377), `test_suite_watchdog_1403` (40), `test_audit_classifier` (75),
`test_home_isolation` (123), `test_issue_stamp` (102); and `m_last.txt`:
`test_perform_action_undo`, `_redo` and `test_selflog_output` pass on arm d and skip on arm
h, `test_no_untitled_litter` passes on both (16 and 19 checks).

`test_ase_dialogs` was run before any change and not touched: 37 without a display, 1
FAILED (390 passed) on it. `test_wave_grid` was not run: `src/wave_viewer.tcl` is not
touched.

## What I did not do, or could not measure

- Parts 3 and 4 of the stage: not started, by the brief.
- The driver itself (`tests/run_regression.tcl`) was not run, by constraint 2. The
  registrations are measured by a stand-in for its two arms, one suite at a time, on a
  private display. What two lanes, the dev display or the load of a whole run do to 112
  more cases is not measured.
- `full_audit.sh` was not run and not changed.
- The suites of other families that no list names (about 240) were not measured: not for
  an autosave left in the tree, not for an ALL PASS with nothing run, not for the banner.
- `G2sens` is not repaired (below).
- The six red rows of the unregistered suites named above are not looked into.
- No break on purpose for the rows HY1/HY2 of `test_undo_link_symbols`,
  `test_selflog_output` and `test_key_graph_context`: their red is the file each suite
  left before the change (reproduced for `test_key_graph_context`, reported by three
  earlier receipts for the other two). No throwaway copy of the clone was made.
- The remove-on-save and remove-on-decline halves of the autosave are from reading
  `src/save.c`, not driven.

## Decisions that are the user's

1. **`test_ase_dialogs` row G2sens: what the Choose Analyses form shows for a field whose
   `depends` is not met.** Reproduction: `env -u DISPLAY AUDIT_DISPLAY=private
   tests/headless/run_suites.sh test_ase_dialogs`, on either build: `{1 1 0 1 0 Entry Entry
   normal}` where the row wants `{1 1 0 0 0 ...}`; the fourth element is "a Stop box
   exists". For the analysis `sens` the form shows Output, Parameters, the mode, and the
   four AC boxes (sweep type, points, start, stop) always, because `ase::ui::chana_show`
   builds every field that is not `advanced`; with the mode on DC what is typed there
   never reaches the deck (`depends {mode ac}`). Issue 1436 (measured 2026-09-12) filed this
   as a decision: hide the boxes until the mode is AC (what ADE's form does with dependent
   fields, and it needs no new wording), grey them (new wording), or leave the form and
   restate the row. I did not take it: it changes what the user sees in the form, it would
   want a tip and a spec change, and it is not small in `chana_show` (the form would have
   to be rebuilt when the mode changes). The row is left as it is, red on the display arm;
   the suite's display arm is in no list, so the driver's run does not see it.
2. **BK29: whether a suite should hold the length of the binding table.** I dropped the
   literal (see part 1). If the user wants a count oracle for the table, it needs a source
   in the tree that the row can read, and there is none today.

## New defects, beside the stage

1. **`test_rotate_stretch_short_0104`, one row red on the display arm, both builds**:
   "rot180-ip (-30,70): no NEW dangling endpoints", post has one more end, `{-120 -50}`.
   Same with the suite's committed text and with the guard added (two runs each,
   `h_rss0104_head_*.log`, `h_rss0104_mine_*.log`), and with the base build's binary
   (`h_rss0104_base.log`). Reproduction: `env -u DISPLAY AUDIT_DISPLAY=private
   tests/headless/run_suites.sh test_rotate_stretch_short_0104`. Wiring; no list runs the
   suite; not looked into.
2. **Thirty suites reported ALL PASS with nothing run** when started without a log. Cured
   here (the line now says SKIP), described above; named so the driver knows the family
   existed: any earlier "ALL PASS" of a `test_perform_action_*` suite from plain
   `run_suites.sh` was this line.
3. **`full_audit.sh` and the SKIP wording.** I changed `run_suites.sh` only. If
   `full_audit.sh` prints a fixed reason for a self-skip too, it has the same fault; not
   read.
4. **`test_raw_read_dispatch` does not end on the display arm** (400 s, then killed); it
   passes without one in 3 s. Not looked into.

## The clone afterwards

`git status --short` lists 112 modified files (the suites, `tests/headless/run_suites.sh`,
`tests/run_regression.tcl`, `tests/wire_stub_netlabel.tcl`, `doc/claude/TEST_LESSONS.md`)
and the two untracked files of this stage (`doc/claude/issues/1919-*.md`, this receipt)
beside `CREW_BRIEF.md`.
`git status --short --ignored | /usr/bin/grep '~'` is empty. `/home/analog/gopwx` was not
made. `/home/analog/gb15` was not written (`git status --short` there lists its marker
file only). `/tmp` holds `xschem_undo_link_<pid>` folders of earlier runs of
`test_undo_link_symbols` by others; the suite now removes its own, and I left the old ones
where they are.

Files I removed from the clone, each by its own path, each made by a run of mine:
`untitled~.sch` (my first measuring stand-in), `xschem_library/examples/nand2~.sch` (twice),
`xschem_library/examples/tb_test_evaluated_param~.sch`, `tests/from_user/before_3~.sch`,
`before_5~.sch`, `before_39~.sch` (during the search for their writers), `before_7~.sch`,
`tests/headless/fixture_0105_pre~.sch`, the SANDBOX sheet's `~` file,
`tests/headless/fixtures/image/image_embedded~.sch`, and the folder `wire_stub_work5/` of
the break made on purpose.
