# 1919 — Suites red on an untouched build, rows that need a quiet machine, and suites no list runs

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=6`

Stage D of the batch `doc/claude/left_1915_batch/`. It cures item 13 of issue 1915 and what
crews A, B and C of the same batch handed over (suites that leave files in the tree they run
in, suites that give no verdict under `tests/headless/run_suites.sh`). Item 14 of issue 1915
and the two suites of the driver's baseline run are the second pass of this stage: see
"Second pass" below.

Nothing under `src/` changed, in either pass. Every red row of this stage turned out to be
the row, its fixture or its launcher, with three exceptions that are the product: `G2sens`
(the user's to decide), an abort the second pass ran into, and what the OP Analyzer does
with a solve that is not answered (both under "Open"). The measurements, the probes and the runs are in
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
- `test_raw_read_dispatch` on the display arm: it no longer stalls (second pass, below)
  and now dies in a product abort (Open, item 1). It is registered in `hcases` alone.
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

## Limits

- Row F3 of `test_no_untitled_litter` knows the fixtures by two names (`from_user`,
  `fixture_0105_pre`) and one suite by its own name. A suite that edits another sheet of
  the tree in place is not seen by it.
- The registrations were measured one suite at a time, on a private display, with the
  machine loaded as it was. Not under the driver itself, which this stage may not run.
- BK29 no longer says how long the binding table is.

## Open

1. **On a display, `xschem netlist` aborts inside `test_raw_read_dispatch` once the alert
   about a missing schematic is answered** (`free(): invalid pointer`, after the line
   `new_schematic("switch",...): Warning: .x4.drw has been destroyed`). The untouched base
   build does the same with the suite of this pass. The reproduction is the suite itself:
   `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh
   test_raw_read_dispatch`. The same netlist with one window, or with a second window
   opened first, ends well (probe `l_alert_netlist.tcl` of the receipt), so it takes the
   windows the suite has opened and closed by then. Not looked into further: the brief
   allows a debugger only without a display, and the abort needs one.
2. **OP Analyzer: a solve that is not answered undoes the user's last choice, and the
   sentence that says so is gone one solve later.** Measured: with ID chosen and the
   request not answered, the window is back at VGS given, and the status line reads
   `solved in 9.7 ms` within the same wait; "that point could not be solved (...): inputs
   put back, loading again ..." was on it only while the models loaded. Two decisions that
   are the user's: whether that sentence stays until the next change (as the sentence of a
   size the models refuse does when ngspice kept its circuit), and whether the limit stays
   a fixed 5 s of wall time (`solve_timeout_ms` in `src/opa.tcl`) or follows the simulator
   (its own processor time, or its being alive).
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
   left in the tree, for a verdict that says ALL PASS with nothing run, for the banner, or
   for a modal dialog nobody answers on the display arm.
