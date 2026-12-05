# Receipt — crew A, fix: issue 1916 (items 1, 3, 5, 6 and 7 of issue 1915)

Fix agent of crew A, 2026-12-05, in `/home/analog/gopw` on top of `fb282632b`. Base build
`/home/analog/gb15` (`63d9e547f`), run and never edited. Probes and logs:
`/home/analog/gbs15/A/`. Every build, suite and probe ran through `nice -n 15 ionice -c 3`,
one at a time; xschem ran only through `run_suites.sh` and `gated_xschem.sh` with
`env -u DISPLAY AUDIT_DISPLAY=private` (a private Xvfb from `:200`, openbox), never on `:0`,
`:99` or the user's screen. Nothing is committed. The full regression was not run.

## What I measured before changing anything (item 1, never measured)

`/home/analog/gbs15/A/p1.tcl`, display arm, on the base build (`p1_base.log`): a
two-level fixture, an ASE-L session window on the test bench, the design window descended
into a block, a zoom box, an instance and a wire selected. Then Netlist > Recreate
(`ase::ui::do_netlist_recreate`), and Netlist and Run (`ase::ui::do_run`, the simulator
found on PATH as `/home/analog/.local/bin/ngspice`), read right after the call returned
and again after the run had ended.

All three readings on the base build say the same: the sheet, the hierarchy path, the
level, the modified flag, the read-only flag and the sheet's directory come back; the
view does not (before `-40 60 0.404...`, after `-62.6 122.4 1.252...`, which is the
whole-sheet view the probe printed on arriving); the selection does not (2 objects
before, 0 after). The run itself changes nothing more. In the clone after the change
(`p1_clone.log`) the view is the same to the last digit and the two objects are selected,
at all three readings.

So item 1 is wider than issue 1915 wrote it: the round trip loses the selection of the
lower sheet as well as the view. Both are cured, in the proc every door goes through.

## What I changed

`src/ase.tcl`. `ase::with_design_current` takes `xschem get sch_path`, `xschem get view`
and `xschem selection_park` on the round-trip road (after the refusal for an unsaved sheet
with autosave off, so a refusal still moves nothing; not on the road where the design is
already current), and calls the new `ase::design_trip_home` after the unsaved edits are
read back and before `no_draw` is given back and the one repaint. `ase::design_trip_home
sheet path view parked` puts the view (`xschem set view`) and the selection
(`xschem selection_unpark`) back only when the window shows that sheet under that path.

`src/ase_window.tcl`. A comment only, in the note above `ase::ui::var_find_hold`: Find's
own hold of the view and the selection stays (its selection must be off the sheet before
the netlister runs in place), and the note says the round trip now does it for every door.

`src/spice_netlist.c`. New `Hier_win`, `hier_win_keep()`, `hier_win_back()`: the view, the
boxes and flags of the instances, `current_dirname`, the selection (`hier_sel_park()`,
`hier_sel_unpark()`), the two button colours (`sim_buttons_keep()`). `hier_psprint()`
calls the pair for the list and for the print (`what & 3`), also on the return for a print
given up at its file dialog, where it also gives `xctx->do_copy_area` back; the back
comes after the print's trailer, which zooms the
sheet whole once more (found by a red row of my own suite). The list's `zoom_full()` for
a loaded sheet no longer draws (`what != 2`). New `hier_seen_file()`; `hier_instances()`
uses it for the sheet shown, the top and every lower sheet, and its `top_is_shown` test
is gone (it was the same question asked a second way). `hier_instances()` refuses while
`STARTSELECT` is set. `global_spice_netlist()`: the return for a file that cannot be
opened frees `subckt_table` and `model_table` and calls `undo_push_drop()`.

`src/spectre_netlist.c`, `src/verilog_netlist.c`, `src/vhdl_netlist.c`,
`src/tedax_netlist.c`: the same return in `global_spectre_netlist()` (two tables),
`global_verilog_netlist()`, `global_vhdl_netlist()`, `global_tedax_netlist()` (one each).

`src/netlist.c`, `src/xschem.h`: new `undo_push_keep()`, `undo_push_drop()`.

`src/scheduler.c`, `doc/xschem_man/developer_info.html`: the help text of
`hier_instances`, `hier_psprint` and `list_hierarchy`. No code of the dispatcher changed.

`src/startup_quiz_bank.tcl`: question `hier-round-trip-keeps-view` (tf, shipped, topic
Hierarchy, which had three). The older question `ase-run-key-on-design` says "you are left
where you were"; it was true of the sheet and is now true of the view too, so it stays.

`tests/headless/test_walks_leave_window_1916.tcl` (new), registered in `hcases` and
`dcases` of `tests/run_regression.tcl` with a note in each list.

`tests/headless/test_ase_find_var_1909.tcl`: one row of band P turned round. It was a
control that asserted the defect ("`xschem list_hierarchy`, the same walk, moves the view,
drops the selection and leaves the window in the last sheet's directory"); it went red in
the clone, as it had to, and now holds that the walk leaves the three.

`doc/claude/issues/1916-...md` (new, stamp checked: `ISSUE-STAMP: ok (0 problems)`),
`doc/claude/specs/ase_l.md` (the round trip; `hier_instances`; a paragraph for the other
walks and one for a netlist that cannot open its file), `doc/claude/TEST_LESSONS.md` (two
lessons in section 4).

## Item 7: the item as written is not there; what is there

Issue 1915 says `xschem netlist -internal` keeps the two strings of `sim_buttons_keep()`
when the netlist directory cannot be written. Reading the dispatcher at `63d9e547f`: the
read (`sim_buttons_keep(0, buttons)`) sits inside the branch that sets `done_netlist`, and
the give-back runs whenever `done_netlist` is set, so no road reads without freeing.
Measured on the base build, display arm, a Green Netlist button, allocation log on
(`p7.tcl`, `-d 3 -l`, `src/track_memory.awk`): with a directory that cannot be made, one
call and nine calls end on the same figures (42 pointers, 883 bytes). No code was changed
for it.

The same measurement with a directory that is there and read-only did not end on the same
figures: 44 pointers and 506915 bytes after one call, 60 pointers and 4555171 bytes after
nine. Two blocks of 253016 bytes per call: the two tables `global_spice_netlist()` makes
before it opens its file, which its return for a file that cannot be opened did not free.
The other four netlisters have the same return. Cured in all five. `p8.tcl` then showed
the second thing that return kept: the step `push_undo()` had put on the undo stack (two
wires, a netlist into the read-only directory, three Undo: the wires left read `2 1 0` on
the base build and `1 0 0` with no netlist, on both undo engines). Cured with the three
pointers put back by hand, the way `hier_instances()` does it.

## A window that stopped repainting (found on the road of item 3, cured)

`hier_psprint()` saves `xctx->do_copy_area` and zeroes it one line before its return for
a print given up at the file dialog, and that return did not give it back. `draw()` copies
its pixmap to the window only while the flag is set. Measured on the base build, display
arm (`p9.tcl`, `p9_base.log`): going from a zoom box to the whole sheet changes 10479
pixels of the window before, and 0 pixels after `xschem hier_psprint` with the file dialog
answered empty. The design window is frozen from then on (File > hierarchical print,
Cancel). The return now gives the flag back; row "C the window still repaints after it".

## The suite, red first

`tests/headless/test_walks_leave_window_1916.tcl`. In the clone: without a display
ALL PASS, 74 checks, 13 `skip:` lines (the rows about buttons, pixels, the file dialog and
the two ASE-L doors); on the private Xvfb ALL PASS, 110 checks, no `skip:` line (through
`run_suites.sh` on both arms: `s_nogui_8.log`, `s_gui_8.log`).

The same file run by the base build (the brief's command, `base_nogui.log`,
`base_gui.log`): without a display 33 FAILED (41 passed), on the private Xvfb 47 FAILED
(63 passed). Red on the base build, by band: L, for both undo
engines, the zoom and origin, the selection, the sheet's directory, the boxes of the
instances (disk engine; the memory engine brings its own boxes back), "nothing was drawn"
(display arm), "asked twice more" and the next Delete; P the same words and the button
colours; C the selection, the directory and the next Delete; R the zoom and the selection
after the direct call from one level and from two, with an unsaved edit, with a script
that raises, after Netlist > Recreate, and after Netlist and Run at both readings, and
`ase::design_trip_home` is not there; H the two spellings of a lower sheet (a `..`, a
symbolic link) and the refusal of a selection box; N the allocation totals (7085331
bytes after four tries of each format against 1771995 after one) and the Undo rows (the
wires left after the netlist, two Undo and a Redo read `2 2 1 2` in each format where
`2 1 0 1` is owed); C also "the window still repaints after it".

Rows that are green on the base build too, and why they are there: the fixture rows; the
sheet, level, objects and modified flag (the walks kept those); "L the colours of the
buttons" (the list did not reset them on the base build, the print did: the P row is the
red one); "C the zoom" (the collect pass put the zoom back already); "P a redraw changes
no pixel" (see the breaks below); the other rows of band N (item 7 as written has
nothing to cure); "H the refusal moved nothing" and "H the button let go".

## Breaks made on purpose

For the rows that are green on the base build because the base build never reaches the
line they hold, a throwaway copy (`/home/analog/gopwx`, made after reading `df -h /mnt/c`
184G free and `free -g` 16 available, rebuilt serially, removed afterwards) with four
lines taken out by `/home/analog/gbs15/A/breaks.py`, one build, the suite on both arms
(`breaks_nogui.log` 4 FAILED of 74, `breaks_gui.log` 5 FAILED of 110). Each break turned
its own row red and no other:

- `if(redraw) draw();` out of `hier_win_back()`: "P the window shows the user's sheet
  again: a redraw changes no pixel" (24076 pixels differ; display arm).
- `undo_push_drop(undo_ptrs);` out of `global_tedax_netlist()`: "N disk ..." and
  "N memory after a netlist that could not open its file, in each of the five formats",
  with the fifth of the five lists reading `2 2 1 2`.
- `str_hash_free(&subckt_table);` out of the same return of `global_vhdl_netlist()`: "N a
  netlist that cannot open its file keeps no memory" (1012947 against 253899).
- the line of `ase::design_trip_home` that asks whether the window shows the sheet the
  view and the selection were taken from: "R the end of the trip gives nothing to a
  window that shows another sheet".

The other guards are held by rows that are red on the base build, where the guard is
absent: the view, the boxes, the selection, `current_dirname` and the button colours of
`hier_win_back()`; its call on the return for a print given up at the file dialog and
the flag given back there; `zoom_full(what != 2, ...)` ("L nothing was drawn"); the
`STARTSELECT` refusal; `hier_seen_file()`; the view and the selection of the round trip.
Not broken one by one: the four other table frees and the four other `undo_push_drop()`
calls (the Undo row names each format by its place; the totals row sums all five).

## Other suites run in the clone (after the last change)

Without a display, through `run_suites.sh --nogui` with `SUITE_TIMEOUT=900`
(`o_nogui_2.log`, 15 of 15 passed; run before the one line for `do_copy_area`, which only a
file dialog reaches): test_ase_find_var_1909 184 checks, test_startup_quiz 320,
test_ase_core 695, test_hier_pdf_links_1333 89, test_ps_valid_1350 28,
test_walk_keeps_file_time_1913 38, test_mem_undo_header_1914 20,
test_vhdl_component_index_1611 18, test_undo_link_symbols ALL PASS (it prints no count),
test_undo_dir_fail_1725 28, test_netlist_case_collision 40, test_home_isolation 123 (row
G2 with the new suite's child processes in the tree), test_issue_stamp 102,
test_ase_conv_gui_1460 45, test_suite_watchdog_1403 40 (row W20h with the new suite
registered). test_startup_quiz once more after the last Tcl change: 320.

On the private Xvfb, through `run_suites.sh` (`o_gui_2.log`, 10 of 10 passed, with the
final binary): test_ase_find_var_1909 296, test_startup_quiz 405,
test_walk_keeps_file_time_1913 38, test_mem_undo_header_1914 20, test_undo_dir_fail_1725
30, test_ase_conv_gui_1460 105, test_hier_pdf_links_1333 89, test_ps_valid_1350 28,
test_issue_stamp 102, test_ase_window 392 (it runs the simulator; no row was odd, nothing
had to be run twice).

No suite hit a timeout. The one `TIMEOUT` of this stage was my own suite's first display
run, which sat on the modal box of new defect 2 until band N answered it.

Not run: test_placement_preview_doors (it names `global_spice_netlist` in a comment; issue
1915 item 14 says it does not finish in 900 s on the display arm under load) and
test_wave_grid (`src/wave_viewer.tcl` is not touched). The full regression: the driver's.

One suite I ran leaves a file in the tree: test_undo_link_symbols writes
`xschem_library/examples/nand2~.sch` (an autosave of the example it edits). I removed the
one my run made. Two other ignored `~` files in the clone are from 01:50 today, before
this stage, and I left them: `tests/untitled~.sch` and
`sky130A/xschem_libs/sky130_tests_ase/test_inv/schematic/test_inv~.sch`.

## What I did not measure or chose not to do

- The round trip through Convergence Aids' highlight (`ase::ui::conv_highlight`'s
  caller): it goes through `ase::with_design_current` and has no row of its own for the
  view; `test_ase_conv_gui_1460` ran as a neighbour.
- `xschem list_hierarchy` or a print asked while a placement, a move or a drawing is
  under way: not measured. The base walk unselects with a preview on the sheet (the note
  on issue 0263 in the dispatcher's `netlist` branch describes what that does); the walk
  now parks the selection instead. `hier_instances()` refuses these states; the list and
  the print do not.
- The tabbed interface off, a second window on the same design, a read-only window: not
  run for the new rows (the plan gives them to the verifier).
- Each of the five table frees and each of the five `undo_push_drop()` calls alone: one
  row holds each family (the allocation totals; the Undo row, which lists the five
  formats one by one, so a format that is left out shows by its place).
- The collect pass of the print (`hier_psprint()`, `what & 4`) keeps its own copy of the
  zoom and of the boxes; I did not fold it into `hier_win_keep()`.
- valgrind: not run. The allocation log of the tree was the instrument for item 7.
- Nothing ran on `:0`; no row was judged by eye.

## Decisions that are the user's

1. The round trip now gives the selection back as well as the view. Issue 1915 named the
   view only; the selection has the same cause and was measured gone. If the user wants
   the selection dropped after Netlist and Run from a lower sheet (as a netlist asked on
   the sheet shown drops it), it is one line of `ase::design_trip_home`.
2. Whether the user's own `xschem netlist` should keep the selection of the sheet shown.
   It unselects everything, as it always did; after this stage the same netlist asked
   from a lower sheet through ASE-L keeps that sheet's selection.
3. `xschem list_hierarchy` no longer draws the sheets it loads (it used to flash each one
   on the window). I took this as part of "leaves the window as it found it".
4. The sentence of the new refusal: "xschem hier_instances: a selection box is being
   dragged in this window; let the mouse button go or press Esc, then ask again".

## New defects, beside the stage

(The two defects found on the road and cured in this stage are above: a netlist that
cannot open its file kept its tables and an undo step; a print given up at its file dialog
left the window unable to repaint.)

1. **A current-level netlist that writes its file leaves a step on the undo stack.**
   `/home/analog/gbs15/A/p8.tcl` (run from a clone's root with the brief's `gated_xschem.sh
   --nogui` line): two wires, `xschem netlist -noalert -nohier <file>`, three Undo: the
   wires left read `2 1 0`, against `1 0 0` with no netlist or with a hierarchical one,
   on both undo engines, on the base build and in the clone (`p8_base.log`,
   `p8_clone.log`). The netlisters call `push_undo()` for every run and read the sheet
   back only when the run is hierarchical. Shift-N is this run.
2. **`xschem netlist -noalert` raises modal boxes when the netlist directory cannot be
   made.** `set_netlist_dir` (in `src/xschem.tcl`) calls `tk_messageBox` when `file mkdir`
   fails, once when the directory is set from the file's path and once more when it is
   asked for, and the dispatcher then raises `alert_ {Can not write into the netlist
   directory. Please check}`. `-noalert` is asked by none of the three. Reproduction: on a
   display, `xschem netlist -noalert /some/file/that/is/not/a/dir/x.spice` (band N of the
   new suite answers the boxes and counts on them; my first display run of the suite sat
   on the box until `run_suites.sh` stopped it at 200 s).
3. **`test_undo_link_symbols` leaves `xschem_library/examples/nand2~.sch` in the tree it
   runs in** (the user's tree holds one dated 2026-12-04). Reproduction:
   `tests/headless/run_suites.sh --nogui test_undo_link_symbols`, then
   `git status --short --ignored | /usr/bin/grep '~'`. A suite defect, for stage D or a
   later one.

## Time

Start 12:56, end of the work about 13:36 by the machine's clock, inside the box of 75
minutes; the two groups of neighbour suites ran in the background while I wrote the
records, never two heavy processes at once.
