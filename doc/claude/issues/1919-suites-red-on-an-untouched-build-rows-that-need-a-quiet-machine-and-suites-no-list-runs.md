# 1919 — Suites red on an untouched build, rows that need a quiet machine, and suites no list runs

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-06 fix=taken open=6`

Stage D of the batch `doc/claude/left_1915_batch/`. It cures item 13 of issue 1915 and what
crews A, B and C of the same batch handed over (suites that leave files in the tree they run
in, suites that give no verdict under `tests/headless/run_suites.sh`). Item 14 of issue 1915
and the two suites of the driver's baseline run are the second pass of this stage: see
"Second pass" below.

Nothing under `src/` changed, in either pass. Every red row of this stage turned out to be
the row, its fixture or its launcher, with three exceptions that are the product: `G2sens`
(the user's to decide), an abort the second pass ran into, and what the OP Analyzer does
with a solve that is not answered (all three under "Open"; the first and the third are
closed there since the second round). The measurements, the probes and the runs are in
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
  Not changed in this stage. Decided and built since: see "Open", item 3.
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
- `test_raw_read_dispatch` on the display arm: it no longer stalls (second pass, below)
  and now dies in a product abort (Open, item 1, which says where). It is registered in
  `hcases` alone.
- `test_close_with_viewer`, `test_viewer_title`: skip themselves without Tk; on a display
  they die copying a fixture whose path is empty (a results file that is not in the tree).
- `test_graph_context`: green on a display, no verdict without one (a Tcl error), no
  banner.
- `test_hi_descend`: prints a sentence of its own and no `RESULT:` or `OVERALL:` line.
- `test_undo_move_keep_selection`: green on both arms, but its verdict is printed by
  `we_result` of `tests/headless/wireedit/fixtures.tcl`, a helper it shares, which prints
  no banner.
- `test_ase_dialogs` was in `hcases` alone while G2sens was red on the display arm. It is
  in `dcases` too since item K1 of the second round (Open, item 3, which says what was
  built): green there three runs of three.
- The suites of other families that no list names (wiring, the library manager, the
  editor's gestures and the rest) were not measured. `tests/wire_stub_netlabel.tcl` is green
  and prints the banner now, and was left out of the lists: it is not of these families.

## Second pass: rows that need a quiet machine

Item 14 of issue 1915, the two suites of the driver's baseline run, and
`test_raw_read_dispatch`. For each the question was: does the row wait a fixed time for
something that is slower on a loaded machine, read the pointer or the clock, or does the
product give up too early? The probes, the runs and the load beside each run are in
`doc/claude/left_1915_batch/receipts/D1b-fix.md`.

- **`test_placement_preview_doors` and `test_paste_modify_flag_0244` did not finish on the
  display arm: the suites, and it was never the load.** Each sat in a modal dialog nobody
  answered: the text dialog of `xschem place_text` (`enter_text`; rows B6 and E2), and in
  the doors suite Tk's file chooser of `xschem add_image` as well (row B9). The rows were
  written on the arm without a display, where the dialog cannot open, and their comments
  say so ("the cancelled dialog case"). Measured: the second suite sat in `tkwait` from its
  second second until the bound killed it. New helper `test_dialog_answer`
  (`tests/headless/scratch.tcl`): it runs the command while a poll in the event loop
  presses the dialog's button once it has been on the screen for two polls. The wait ends
  when the button is there; a command that has not returned within the bound is the
  outcome `timeout`, and the poll then takes the dialog down. The three rows press Cancel,
  which is the case they are about, and each has a new row beside it that says which of
  the two happened (`answered` on a display, `nodialog` without one), so neither arm
  passes by the dialog not being there. Both suites end in a few seconds on a display.
  Section H of the doors suite holds the helper itself: `nodialog` for a script that
  opens none, an error of the script raised again, `timeout` when the button never comes,
  and no poll left behind in any of the three.
- **`test_raw_read_dispatch` did not end on the display arm: the suite twice, and behind
  that the product.** It sat in the `alert_` of a `saveas` that cannot write (row SC06;
  `save_schematic()`), and behind that in the alert of a netlist over a symbol whose
  schematic is not there (SYMP06). Its `pcall` now answers an alert through the same
  helper, for every call it makes, with the real `alert_` still running; rows SC06c and
  SYMP06b assert the outcome on both arms. With both alerts answered the suite reaches a
  product defect on the display arm (Open, item 1).
- **`test_wave_subwindows` row SWK17: the row read the pointer.** An entry of a posted
  menu that lies under the real pointer reads `active`; `tk_popup` maps the menu where the
  click was, and the row's events are synthetic and move no pointer. `sk_park` takes the
  pointer to a corner of the screen with no window of the application in it; `sk_rmb` parks
  before it posts, looks again once the menu is up, and a new row counts the readings that
  could not be taken that way. The block puts the pointer back where it found it. Shown
  red on the committed text by leaving the real pointer where the Delete entry comes up
  (`{Delete Trace} active` on the first strip), green with the same pointer after the cure.
  The count the suite expects on the display arm moved by the one row.
- **`test_preview_name_inject_1601` rows B14 and B16: a fixed 100 ms, not the 6 s.** The
  helper `drv` started 100 ms after it was scheduled and took the Open dialog as it found
  it. `load_file_dialog` creates the file list long before `setglob` fills it, and its
  construction enters the event loop in between; when the 100 ms end in there `drv` finds
  the list without the file, records NOTLISTED and closes the dialog. Shown by starting
  `drv` at once: the same two rows red as in the baseline run, nothing else. `drv` now
  waits for what a person needs before the click, the list on the screen with the file in
  it, with a bound, and records by name what was missing when the bound ends (NODIALOG,
  NOTSHOWN, NOTLISTED); B14's got side carries that name.
- **`test_opa_window` rows L13 and L14b: the path is confirmed, the 5 s guess is not.**
  The suite gives its analyzers 60 s for a solve (`::opa::solve_timeout_ms` at its head,
  since before this batch), not the product's 5. As the machine was, the solve after
  choosing ID was answered in about 10 ms. With that one request's limit set to 1 ms the
  suite reads exactly what the baseline run scored: L13 `{normal readonly 0.850}`, L14
  green, L14b `{0 1}`, nothing else red. So the path is an answer that did not come:
  `opa::_solved` puts the inputs back to the last that solved (VGS given) and starts
  ngspice again, and the window reads as before the choice. Why no answer came in that run
  is not known. A solve slower than its limit is ruled out as an effect of load by three
  orders of magnitude; an ngspice that ended is what is left, and the triage notes that
  the simulator was rebuilt during that run. The rows now say what they wait for: `L13a`
  (the analyzer ready and the selector live before the choice; afterwards the same ngspice
  with one more solve to its name) and `L14c` (the focus on the ID field and ID the given
  quantity before the wheel turns). `focus_on` waits for the keyboard focus with a bound
  where one `update` was assumed to bring it; `settle` answers what `opa::wait` said.
  Shown red with the 1 ms limit: `L13a` reads `{{ready normal} ready {0 0}}`. What the
  product does there is under Open, item 2.

**Registered in this pass** (measured as `tests/run_regression.tcl` starts them):
`test_placement_preview_doors` in both lists (it was in none, and got the whole-line
banner), `test_paste_modify_flag_0244` in `dcases` (it was in `hcases` alone, because its
display arm never ended), `test_raw_read_dispatch` in `hcases` (banner added; its display
arm dies in the abort of Open, item 1).

## Third pass: the close, after the verifier

The verifier's receipt is `doc/claude/left_1915_batch/receipts/D-verify.md`; what was done
about it, with the runs, is in `receipts/D2-fix.md`. Nothing under `src/` changed.

- **Registered suites that left a file in the tree when started as the driver starts a
  case.** `tests/run_regression.tcl` starts a headless case with `$PWD` = `tests/`, and
  `$PWD` is where xschem puts the autosave of an untitled buffer. `gated_xschem.sh` and
  `run_suites.sh` hand a private `$PWD`, so under them none of this shows: that is how
  `test_scripted_shape_undo` was registered leaving `tests/untitled~.sch`, and how suites
  registered long before had been leaving it after every run (the untouched build's own
  run leaves the same path). Every case of both lists was started the driver's way, one
  at a time, with a look at the whole tree after each.
  - The suite edits its untitled buffer: `set ::autosave_backup 0` at its head, and its
    name in the list `test_no_untitled_litter` holds (row S1).
    `test_scripted_shape_undo`, `test_getprop_index_bounds`, `test_wire_split`,
    `test_label_strand_oracle`, `test_label_ride`, `test_dblclick_connected_grow`,
    `test_check_and_save`, `test_sch_add_pin`, `test_find_helper`,
    `test_backannotate_digital`, `test_calc_wave_dest`, `test_wave_subwindows`,
    `test_drag_tclvar_reads`, `test_wire_drag_junction_1740`, `test_wave_cursor_crossdb`,
    `test_wave_hilight`, `test_placement_preview_doors`. On the display arm alone, where
    the file lands in the startup directory of the display cases (the lane's own in a
    run with two lanes, `tests/` in a run with one): `test_select_same_net_by_label`,
    `test_fluid_editing`, `test_hover_highlight`, `test_cadence_q_scope`,
    `test_libmgr_raise_1738`, `test_netlist_log`, `test_perform_action_redo`,
    `test_perform_action_undo`.
  - A CHILD the suite starts edits its own untitled buffer and inherited the suite's
    `$PWD`: the child is handed a startup directory of its own (`env PWD=...` on the
    exec). `test_ev_precision_bound_1606` (`child`) and `test_select_log_1620`. Both the
    guard and the child's directory were needed in `test_replay_door_1619`,
    `test_node_token_split` (`nd_leak`), `test_wave_axis_zoom`, `test_apply_hilight_log`
    (display arm) and `test_divis_zero_1628`
    (`run_child`; there the child is also started IN that directory, because `valgrind`
    is a wrapper that puts `$PWD` back to the working directory).
  - The suite needs the autosave on and removes its own file at its foot, with a row
    (Z9): `test_fluid_capture_1817` (its rows compare backups and one goes down the
    hierarchy) and `test_opa_engine`, which left `test_inv~.sch` beside the sky130 bench
    of the tree (its rows one level down need the backup).
  - `test_t1_display_arm` left the file through the three suites its row TD11 starts;
    it is clean since they are.
  - **For the future:** `test_no_untitled_litter` is now the LAST entry of `hcases` and
    of `dcases` (row G0), and its row G1 fails when the startup directory of the arm's
    cases holds an autosave file: a registered suite that writes one and leaves it is a
    counted failure of the same run. The row names the file and the way to find the
    writer.
- **`test_results_select`, the detector `t9_byword` (rows SEL462, SEL476).** Arm (e) no
  longer saw a by-word read one name away from element 0 of a list-wrapped capture. A
  name set from `[lindex $v 0]` or unpacked first by `lassign $v` is the blob from the
  next line on; a `foreach` over `[lindex $v 0]` is a hit with any number of variables;
  an index, range or replace of `$v` past the elements the wrapping `list` has is a hit.
  New row SEL477, four shapes that fire and one control that does not. On the verifier's
  table of shapes the detector now says what the one before arm (e) said, and the reads
  that arm was made for stay silent.
- **`tests/headless/run_suites.sh`, the second attempt.** No row held it. New row TL12 of
  `test_t1_display_arm`, where the launchers are run with a stand-in binary: two starts
  (`--nolog`, then `--logdir`), the verdict PASS and the note, for both wordings of the
  skip; one start and a SKIP with its own reason for a suite that skips for another.
- **`test_dialog_answer` (`tests/headless/scratch.tcl`).** At its bound it took down the
  toplevels it had been told and stopped polling; a dialog under another name kept the
  script waiting and `timeout` was never delivered. At the bound it now takes down every
  viewable toplevel that was not there when the call began (a window of the editor, one
  with a `.drw`, is named and left), goes on doing so until the script returns, and the
  answer has a fourth element that names what was up: path, title, first words. New row
  H4 of `test_placement_preview_doors`.
- **The shared log folder of the display cases.** `test_selflog_output` wrote its two
  generated sheets and their autosave beside the action log, and `test_undo_link_symbols`
  left its work folder there; under the driver that folder is one for all display cases.
  The sheets are in the suite's scratch folder now and the work folder is removed at the
  foot; row HY3 in each.
- **`test_undo_selection`**: its comment said scratch.tcl's watchdog bounds it. It does
  not: the suite only calls `update idletasks`, which runs no timers. The comment says so
  now; nothing waits in the event loop there, and the driver's timeout is its bound.

## Limits

- Row F3 of `test_no_untitled_litter` knows the fixtures by two names (`from_user`,
  `fixture_0105_pre`) and one suite by its own name. A suite that edits another sheet of
  the tree in place is not seen by it.
- The registrations were measured one suite at a time, on a private display, with the
  machine loaded as it was. Not under the driver itself, which this stage may not run.
- BK29 no longer says how long the binding table is.
- Row G1 of `test_no_untitled_litter` sees the startup directory, not the tree: an
  autosave left beside a NAMED sheet (the `test_inv~.sch` kind) is found only by the run
  described above, one case at a time. And a second regression run live in the same tree
  shares `tests/` with the first, so a file its case has not removed yet can show there.
- `test_dialog_answer` cannot end a wait on a variable that nothing sets and that hangs
  on no window; the suite watchdog is the bound then.
- The driver-shaped runs of the close start one case at a time through a stand-in
  (`/home/analog/gbs15/D/c_t1.sh`); the driver itself was not run, and its three `tcases`
  were read and not run (each opens a named file; none edits an untitled buffer).

## Open

1. **The product: on a display, `xschem netlist` aborts inside `test_raw_read_dispatch`
   once the alert about a missing schematic is answered** (`free(): invalid pointer`, exit
   134, after the line `new_schematic("switch",...): Warning: .x4.drw has been destroyed`).
   The untouched base build does the same. The verifier located it (stack, trace and
   reading in `receipts/D-verify.md`, section 6); it is not a defect of the suite and was
   not cured in this stage, which changes no product code. What happens: the netlister
   raises `xctx->currsch` and, for a symbol with no schematic, `load_schematic()` runs an
   `update` before its alert. That `update` serves an Expose of ANOTHER window's canvas;
   `handle_window_switching()` (`src/callback.c`) borrows that window's context for the
   redraw and cannot go back, because `new_schematic()` refuses to switch to a context
   that has no widget. `xctx` stays on the other window, whose `currsch` is 0, and the
   tail of `global_spice_netlist()` (`src/spice_netlist.c`) frees
   `xctx->hier_attr[xctx->currsch - 1]`, which is no block. The precondition is a current
   context with no widget, which `xschem load_new_window` and `xschem new_schematic
   create` of a name that cannot be opened leave behind (the suite's rows SC07 and SC08).
   Reached from a script; not shown from the menus. Reproduction: copy
   `/home/analog/gbs15/D/v_rrd_cut.tcl` into `tests/headless/` and run
   `env -u DISPLAY AUDIT_DISPLAY=private timeout 120 tests/headless/gated_xschem.sh --pipe
   -q --nolog --script tests/headless/v_rrd_cut.tcl` (exit 134), or the suite itself:
   `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh
   test_raw_read_dispatch`. **This is why `test_raw_read_dispatch` is registered in
   `hcases` alone**: on the display arm it dies there. For the user: the defect is wider
   than the netlister (any code that trusts `xctx` across an event loop while a window
   with no widget is current; `hier_psprint()` has the same shape).
   **Correction of 6 December (item N of the second round; issue 1924,
   `doc/claude/issues/1924-*.md`):** "not shown from the menus" was wrong twice over. A
   hand reaches the abort with no script at all: two xschem windows, Netlist on the menu
   bar, the pointer passing over the other window while the alert is up, OK. That road
   needs no context without a widget (the Enter makes a real switch of the window while
   the netlister waits), and it is cured there: the `netlist` arm of the dispatcher, the
   hierarchy list, the hierarchical print and `hier_instances` now hold the window they
   were asked in (`window_hold()`, `src/scheduler.c`). The precondition named above, a
   current context with no widget, is reached by hand as well (two tabs detached, one
   closed with Ctrl-W) and is NOT cured: it is Open 1 of issue 1924. With the guard
   `test_raw_read_dispatch` ends ALL PASS on a display (three runs of three, receipt
   `receipts/N-fix.md`); it stays in `hcases` alone until item 8 below is done.
2. **Closed (item K2 of the second round, 6 December): OP Analyzer: a solve that is not
   answered undoes the user's last choice, and the sentence that said so was gone one
   solve later.** Measured before: with ID chosen and the request not answered, the window
   was back at VGS given, and the status line read `solved in 9.7 ms` within the same
   wait; "that point could not be solved (...): inputs put back, loading again ..." was on
   it only while the models loaded. The sentence of a size the models refuse was as
   short-lived when ngspice had lost its circuit, and stayed when ngspice had kept it.
   Two decisions were the user's, and both are taken. **The sentence stays until the next
   change: built.** What was put back is now the engine's held sentence (`opa::note`,
   set in `opa::_solved`): after the load and the solve that follow, the line reads "that
   point could not be solved (no answer within 5000 ms): inputs put back to the last point
   that solved", or "the models have no device for L = 500: put back" with either
   ngspice, and the user's next change takes it off. Rows E10b to E10e and E12c to E12f
   of `test_opa_engine`, L13p and L13q of `test_opa_window`; the tip `opa-put-back`; the
   spec's section 3.4. **The limit: decided, a fixed 5 s of wall time**
   (`solve_timeout_ms` in `src/opa.tcl`); nothing was built for it, and it does not follow
   the simulator's own processor time or its being alive. Receipt:
   `doc/claude/left_1915_batch/receipts/K2-fix.md`. The close pass after a second
   reading (same receipt, "Close pass"): the sentence is written only when inputs really
   went back (a solve that is not answered with nothing to put back, such as the first
   solve in another corner, says "ngspice did not answer (...): loading again ..." while
   the models load and nothing afterwards; row E13e); a trial of the search that is not
   answered leaves it (row DZ17d); switching design mode off takes it away like every
   other change of the user's (row DZ17e); with design mode on it stands in front of
   what the search says, because the line is cut at the right (row DZ17c). This item is
   not counted in the stamp's `open=` any more.
3. **Closed (item K1 of the second round, 6 December): `test_ase_dialogs` row G2sens was
   red on the display arm, and it was the product.** The Choose Analyses form for `sens`
   showed the four AC boxes (sweep, points, start, stop) whatever the mode was, because
   `ase::ui::chana_show` built every field that is not `advanced` and did not read a
   field's `depends`. Issue 1436 filed it as a decision: hide the boxes, grey them, or
   leave them and restate the row. Decided: hide them. The form now follows a field's
   `depends` (`ase::ui::chana_depends_apply` in `src/ase_window.tcl`, for every field of
   the catalogue that has one, so noise's "Report every N points" follows its checkbox
   too): the four rows are shown with the mode on AC and not with it on DC, at once when
   the mode is changed with the form open; what was typed is kept in the box and in the
   stored row; a hidden value does not reach the deck and does not stop OK, as before. Row
   G2sens reads what is shown, row DEP1 lists every field that has a `depends`, and the
   suite is registered on the display arm. Receipt:
   `doc/claude/left_1915_batch/receipts/K1-fix.md`. This item is not counted in the
   stamp's `open=` any more; the numbers of the other items are kept, because the text
   above cites them.
4. **`test_rotate_stretch_short_0104` has one red row on the display arm, on both builds**
   ("rot180-ip (-30,70): no NEW dangling endpoints": one new dangling end at (-120,-50)).
   Found while curing its autosave; no list runs the suite.
   **Looked into on 6 December (the second round, nothing built): the row is right and the
   product is wrong**, with about nine chances in ten (the pass could not be switched off
   to confirm it, since nothing was to be changed). Step 13 of the pipeline,
   `fluid_manhattanize_relay_diagonals`: its sub-pass of issue 0132,
   `fluid_reroute_body_crossing_feeds`, lays the lower terminal's relay wire again as a
   route of three legs to that wire's own stale far end, and the stale-feed prune of issue
   0108 then removes only the last leg, because the next free end was not a junction at
   the start. What is left is a new wire from (-150,-50) to (-120,-50) on a riser of 10
   from the terminal: a hook that ends in the air. One and three turns are accepted before
   that step and never reach it. One Undo restores the sheet and the Spice netlist is
   unchanged. By hand: `tests/from_user/before_7.sch`, R18, `m`, Alt-R twice, 30 left and
   70 down. Seen beside it and not pursued: on a sheet with a lone resistor the same drop
   leaves pin P with no wire at all. Whether the step is repaired is the user's (a card of
   the decisions page); `doc/claude/WIRING.md` is not changed by this look.
5. The suites under "Not registered" that are red or give no verdict.
6. The suites of other families that no list names have not been checked for an autosave
   left in the tree, for a verdict that says ALL PASS with nothing run, for the banner, or
   for a modal dialog nobody answers on the display arm.
7. **Settled on 6 December: the stall was the probe's, not the product's** (the
   investigation `M1` of the second round; issue 1924). The probe opened its second sheet
   as a TAB and then named a canvas that no widget has; `focus -force` on it raised a Tcl
   error inside a timer, and Tk's own error dialog waited for a button nobody pressed.
   With a second window that is a real window the gesture did worse than stall: it ended
   xschem, which is issue 1924 and is cured there. The text of the item as it was written:
   xschem stops serving events when
   another window's canvas is given the focus, or gets an `<Enter>`, while the netlister's
   alert is up; the alert's OK is then never taken. Whether that is the product (a user
   who clicks the other window while the alert is up) or the probe is not known.
   Reproduction: `cd` to the clone and `env -u DISPLAY AUDIT_DISPLAY=private V_STEP=focus
   timeout 60 tests/headless/gated_xschem.sh --pipe -q --nolog --script
   /home/analog/gbs15/D/v_abort_small.tcl` (ends at the 60 s bound, rc 124).
8. `pcall` of `test_raw_read_dispatch` answers the alert of every call it makes and only
   rows SC06c and SYMP06b assert one; an alert nobody expected in another call is pressed
   away with a `note:` line and counted by no row. It matters only on a display, where
   the suite dies in item 1 before its end. When item 1 is cured, one row should hold the
   list of calls that met a dialog, and the suite can go into `dcases`.
9. **A decision about the driver, not taken here.** The headless arm of
   `tests/run_regression.tcl` keeps `tests/` as the startup directory of its cases, and
   row VL9 of `test_regression_concurrency_1476` holds that on purpose. The three
   launchers hand every run a private one (issue 1486: the write is the harness's to
   contain), and so does the driver's display lane. Handing the headless arm one too
   would end the class of the third pass in one place, for suites not yet written as
   well; the per-suite cures and row G1 are what this stage did instead.
