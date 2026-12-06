# 1919 — Suites red on an untouched build, rows that need a quiet machine, and suites no list runs

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=6`

Stage D of the batch `doc/claude/left_1915_batch/`. It cures item 13 of issue 1915 and what
crews A, B and C of the same batch handed over (suites that leave files in the tree they run
in, suites that give no verdict under `tests/headless/run_suites.sh`). Item 14 of issue 1915
and the two suites of the driver's baseline run are the second pass of this stage: they are
**open** here, see "Open" below.

Nothing under `src/` changed. Every red row of this stage turned out to be the row, its
fixture or its launcher, with one exception that is the product and is the user's to decide
(`G2sens`, below). The measurements, the probes and the runs are in
`doc/claude/left_1915_batch/receipts/D-fix.md`.

## Item 13: for each red row, the product or the row

Each suite was run in the clone and with the binary of the untouched build first; every row
named below was red on both.

- **`test_results_select`, row SEL462: the row.** Its detector of a by-word reader of
  `xschem raw info` (`t9_byword`) took any variable set on a line that names the command for
  the blob itself. `test_calc_pick.tcl` captures `list <blob> <another answer>` and reads
  element 0 by line, which is the correct way. The detector now keeps such a variable apart
  (arm (e) in its header) and fires only when element 0 is taken apart by word. New row
  SEL476 holds both directions.
- **`test_results_select`, rows SEL468 and SEL469: the rows.** The two comments they check
  (above `wviewer::rawinfo_parse` and `ase::raw_indices`) had already been restated to cite
  the printer by symbol, `extra_rawfile()`'s `what == 4` arm in `src/save.c`; the rows still
  looked for a line range and found none. `t9_cite` now reads the symbol citation and
  `t9_savec` cuts that branch of that function out of `src/save.c`; the rows are red when the
  printer leaves the branch, when the function is renamed, when a comment names another
  branch or goes back to a line range. They no longer pin a line of `src/save.c`. New row
  SEL475 is the resolver's own control.
- **`test_wave_sigbrowser_keys`, row BK22: the row.** It counted the action id in the whole
  of `src/callback.c`, comments included; a later comment that explains the neighbouring
  chords names the id. The count is now taken over the code (C comments cut out), with a
  control for the cutter. A third site in code still reds it.
- **`test_wave_sigbrowser_keys`, rows BK29 and BK31: the rows.** Both carried the length of
  the whole binding table as a literal from the day the item shipped; every binding added
  since moved it. BK29 now counts the rows of the live table that name the action (exactly
  one); BK31 reads the two lengths against the length measured before its own unbind (one
  less, then the same again). **This is the one place where a literal was dropped rather
  than restated**: the verifier should judge it.
- **`test_wave_sigbrowser_0312`, rows BF21a and BF24a (display arm): the fixture.** The
  bar's requirement had grown past the fixed width of the fixture's toplevel, so the frame
  could not be given the width the rows ask for. The toplevel's width is now derived from
  the same requirement, with a bounded wait for the window manager. The rows assert what
  they asserted.
- **`test_ase_dialogs`, row G2sens (display arm): the product, and the user's decision.**
  Not changed. See "Open", item 3.
- **`test_ase_log_seam_0207`: the launcher.** The suite needs an action log. Started with
  `--nolog` (the plain display arm of `run_suites.sh`) it read 19 FAILED and died; with
  `--logdir` it is green on both builds. It now skips itself whole without a log, naming
  the spelling that runs it, and `run_suites.sh` answers such a skip by running the suite
  again with a log (below).

## The harness: `tests/headless/run_suites.sh`

- A suite that skips itself for want of an action log (`RESULT: SKIP (no log)` or
  `RESULT: SKIP (needs --logdir ...)`) is run a second time on the same arm with a private
  `--logdir`, and a note under its verdict says so. Before, `test_netlist_log` and the
  other suites of that shape were reported as skipped on both arms and the one documented
  command never ran them.
- The SKIP line carries the suite's own reason. It used to say "no X" whatever the reason
  was.

## Suites that said ALL PASS and had checked nothing

Found while measuring: thirty suites (`test_actionlog_suppress_gate` and the
`test_perform_action_*` family) printed `RESULT: ALL PASS` after the line "deferred (no
--logdir ...)" when no log was open, with no row run. That arm now prints
`RESULT: SKIP (no log)`, so `run_suites.sh` runs them again with a log. All thirty are green
that way on the display arm.

The second attempt on the `--nogui` arm (a log and no Tk) is an arm these suites had never
been run on. Seven of the family were red or died there
(`test_perform_action_break_wires`, `_image`, `_wire_cut`, `_redo`, `_toggle_ignore`,
`_undo`, `test_toggle_editmode_log`); they were written for a display and a log, and each
now has a Tk gate before its log gate, as others of the family already had. The whole
family through plain `run_suites.sh` afterwards: every suite passes on the display; without
one each passes or says `RESULT: SKIP (no Tk)`.

## Suites that left files in the tree they ran in

**The autosave is the product's, and it is the intended one.** `set_modify()` calls
`write_backup()`, which writes `<name>~.sch` beside a sheet that has unsaved edits and
removes it on a save or when the user declines to keep the edits. A sheet that is only
opened gets none (measured: `test_key_graph_context` loads its example a second time without
editing it and nothing is written). Every file below came from a suite that EDITS a sheet
of the tree and exits with the edits unsaved, which is what a crash looks like to the
product. So these are defects of the suites.

- `test_undo_link_symbols`, `test_selflog_output` (`xschem_library/examples/nand2~.sch`) and
  `test_key_graph_context` (`tb_test_evaluated_param~.sch`): each now edits a copy in its
  scratch folder, with two rows at its foot (none beside the example in the tree; the
  autosave is beside the copy, which is the control). `test_key_graph_context` also has row
  FX0: the copy has the example's instances and wires and every symbol with its type. Its
  full-view zoom is not the example's, because the title block prints the sheet's own path.
- `tests/from_user/before_3~.sch` came from **both** `test_fluid_loop_0088` and
  `test_fluid_reversal_0089`; `before_5~.sch` from **both** `test_fluid_reversal_0096` and
  `test_drag_keeps_selection`. The same holds for every suite that drags a fixture of
  `tests/from_user`, the shared `tests/headless/fixture_0105_pre.sch`, or (one suite) a
  sheet of the SANDBOX library: they all left an autosave on the display arm. Each now
  sets `::autosave_backup 0` before its first load, the guard `test_no_untitled_litter`
  already owns for the untitled buffer. A copy was not used here: these suites measure
  wiring at screen positions, and a copy has another extent.
- `test_no_untitled_litter` has a new section F: F1 the control (an unguarded edit of a
  named sheet does leave its autosave), F2 the guard, F3 every suite that loads such a
  fixture sets the guard before the load (the population is derived from the suites'
  text), F4 four of them re-run as children, one per fixture folder, leaving nothing.
- Five suites of the action-log family got the same guard: `test_actionlog_suppress_gate`,
  `test_perform_action_image`, `test_key_make_sch_from_sel_log`, `test_shape_setprop_log`
  and `test_toggle_editmode_log`. Once they really ran under `run_suites.sh` (above) they
  left `nand2~.sch` and `image_embedded~.sch`. Row F3 does not see these five: they are
  not of the fixtures it derives its population from.
- `tests/wire_stub_netlabel.tcl`: **the rows.** `xschem add_pin_stubs` answers nothing on
  success since it goes through `perform_action()` (the count was given up on purpose,
  `run_core()`'s arm says so), and a read-only sheet refuses with an error that names the
  cure. The script still compared the answer with the count (five rows of band B5, two of
  B7) and expected a quiet 0 from the refusal, where it died: bands B6 and B7 had not run
  at all, and the folder of band B5 stayed where the script was started. The count is now
  read from the sheet (wires added) beside the empty answer, the refusal row asserts the
  error and its words, the work folders are in scratch, and rows HY1 and HY2 hold that.
- `test_selflog_output` gave no verdict under `run_suites.sh`: it raised on its first read
  of a log that was not open. It now skips itself the way its family does, and has a Tk
  gate (without Tk it ran into four red rows and died). With a log it had six red key rows
  on both builds: **the rows.** The sheet was empty when they ran (the `xschem redo` that
  ends section 3 takes the delete of section 1 again), and a transform key with nothing
  selected rightly logs nothing; and Alt-F and Alt-R on more than one object are a group
  transform that logs `xschem flip <x> <y>` / `xschem rotate <x> <y>`
  (`act_flip_in_place`, `act_rotate_in_place`, `standalone_group_transform`), where the
  rows expected the `_in_place` line. The sheet is loaded again before the keys (row K0)
  and both forms are asserted, each on the selection that gives it.
- `test_key_graph_context` printed no verdict without Tk; it now says it did not run.

## Suites no list ran: what is registered now

`tests/run_regression.tcl` gained a block at the end of each list (the comment above
`set hcases` and the one above `set dcases` describe it). A suite went in when it passed
`regression_case_failed` of `tests/banner_rule.tcl` on the arm, started as the driver starts
it. Most needed the whole-line `OVERALL: ok` banner first (their `RESULT: ALL PASS` alone
does not satisfy the driver); seven needed a stall bound for row W20h of
`test_suite_watchdog_1403` and got `scratch.tcl`'s.

In both lists: `test_no_untitled_litter`, `test_results_select`, `test_undo_link_symbols`,
`test_undo_selection`, `test_scripted_shape_undo`, `test_hilight_case_senders`,
`test_wave_hilight`, `test_raw_case_mode`, `test_raw_read_failure_0306`,
`test_results_dialog`, `test_gf180_ase_defaults`, `test_waves_gate`, the ASE-L suites
`test_ase_bus_bits_0159`, `_cosim`, `_current_repair`, `_final`, `_final_gf180`,
`_hier_pick_0161`, `_hier_plot_0168`, `_launch`, `_locked_wire_pick_0160`,
`_print_bracket_0167`, `_result_case`, `_savestate_adopt`, `_simchoice_1395`, `_sod_case`,
`_unnamed_net`, `_view`, and the viewer suites `test_wave_axis_zoom`, `_casemode`,
`_clear_all`, `_cursor_crossdb`, `_drag_preview`, `_empty_strips`, `_legend`, `_modes`,
`_sigsearch`, `_snap`, `_split_strip`, `test_wave_sigbrowser_0312`, `_0315`, `_0318`,
`_0319`, `_2pane`, `_digital`, `_i11`, `_i12`, `_i1315`, `_i14`, `_keys`, `_sea`.

On the display arm alone (they skip themselves on the other: no Tk, or no action log):
`test_apply_hilight_log`, `test_ase_dirty`, `test_ase_log_seam_0207`,
`test_graph_box_zoom_xy`, `test_key_graph_context`, `test_netlist_log`,
`test_perform_action_redo`, `test_perform_action_undo`, `test_selflog_output`,
`test_wave_viewer_geometry`.

`test_ase_final` is the one of these that runs a simulation of some length: about a second
on the user's ngspice build, about a minute and a half per arm on the distribution's 45.2.
The seven that touch a simulator were green with either one first on PATH.

## Not registered, and why

- `test_wave_markers`: issue 1488 (it times out under `run_suites.sh`); not run here.
- `test_rdw_seam_1245`: row G3b red on both arms.
- `test_rdw_window_1245`: rows K7 and K8 red on the display arm (its tooltip rows are a
  known flake besides).
- `test_raw_read_dispatch`: green without a display, did not end in 400 s on the display
  arm (killed by the bound).
- `test_close_with_viewer`, `test_viewer_title`: skip themselves without Tk; on a display
  they die copying a fixture whose path is empty (a results file that is not in the tree).
- `test_graph_context`: green on a display, no verdict without one (a Tcl error), no
  banner.
- `test_hi_descend`: prints a sentence of its own and no `RESULT:` or `OVERALL:` line.
- `test_undo_move_keep_selection`: green on both arms, but its verdict is printed by
  `we_result` of `tests/headless/wireedit/fixtures.tcl`, a helper it shares, which prints
  no banner.
- `test_ase_dialogs` is in `hcases` already; its display arm stays out while G2sens is red.
- The suites of other families that no list names (wiring, the library manager, the
  editor's gestures and the rest) were not measured. `tests/wire_stub_netlabel.tcl` is green
  and prints the banner now, and was left out of the lists: it is not of these families.

## Limits

- Row F3 of `test_no_untitled_litter` knows the fixtures by two names (`from_user`,
  `fixture_0105_pre`) and one suite by its own name. A suite that edits another sheet of
  the tree in place is not seen by it.
- The registrations were measured one suite at a time, on a private display, with the
  machine loaded as it was. Not under the driver itself, which this stage may not run.
- BK29 no longer says how long the binding table is.

## Open

1. **Second pass of this stage, part 3 (item 14 of issue 1915): OPEN.** Rows that read the
   clock or the pointer: `test_wave_subwindows` SWK17, `test_placement_preview_doors`,
   `test_paste_modify_flag_0244`.
2. **Second pass of this stage, part 4: OPEN.** `test_opa_window` rows L13 and L14b,
   `test_preview_name_inject_1601` rows B14 and B16.
3. **`test_ase_dialogs` row G2sens is still red on the display arm, and it is the product.**
   The Choose Analyses form for `sens` shows the four AC boxes (sweep, points, start, stop)
   whatever the mode is, because `ase::ui::chana_show` builds every field that is not
   `advanced` and does not read a field's `depends`. With the mode on DC those boxes take
   input that cannot reach the deck. Issue 1436 filed it as a decision: hide the boxes,
   grey them, or leave them and restate the row. It is the user's.
4. **`test_rotate_stretch_short_0104` has one red row on the display arm, on both builds**
   ("rot180-ip (-30,70): no NEW dangling endpoints": one new dangling end at (-120,-50)).
   Found while curing its autosave; not looked into; no list runs the suite.
5. The suites under "Not registered" that are red or give no verdict.
6. The suites of other families that no list names have not been checked for an autosave
   left in the tree, for a verdict that says ALL PASS with nothing run, or for the banner.
