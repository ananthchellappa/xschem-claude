# Receipt — crew A, verify: issue 1916 (items 1, 3, 5, 6 and 7 of issue 1915)

Verify agent of crew A, 2026-12-05, on the fix agent's uncommitted work in `/home/analog/gopw`
(on top of `fb282632b`). Base build `/home/analog/gb15` (`63d9e547f`), run and never edited.
I changed no product code and no suite; this file is my only write in the clone. My probes and
logs are `/home/analog/gbs15/A/v_*` (the fix agent's files there are untouched). Every build,
suite and probe ran through `nice -n 15 ionice -c 3`, one at a time; xschem ran only through
`run_suites.sh` and `gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`. No commit,
no full regression, no sub-agent. A throwaway copy `/home/analog/gopwx` was made three times
for breaks (C: 184G free, 14 to 17 GiB of memory available each time) and removed each time.

No blocker. Three findings graded should, six notes.

## Netlists: the base build and the clone write the same bytes

`v_net.tcl`, driven by `v_netcmp.sh` and `v_netcmp2.sh`, without a display: every schematic of
`xschem_library/examples` (56) and every `schematic/*.sch` under
`sky130A/xschem_libs/sky130_tests_ase` (49), each in the five formats, each by three roads
(`xschem netlist -noalert`, `-noalert -nohier`, `-noalert -internal`), written into
`/home/analog/gbs15/A/v_net/` and never into a tree. 840 netlists per build for the examples
and 735 per build for the benches. Each build read its own tree, so the tree's path was
replaced in the base build's output before `diff -r`.

Examples: four files differ, in one line each, and the line names the output folder itself
(`.include .../v_net/gb15.examples/model_test_ne555.txt` against `.../gopw.examples/...`).
Benches: five files differ, in one line each, and the line names the throwaway HOME of the run
(`pre_osdi /tmp/xschem-test-home.<pid>...`). Nothing else differs. The two `_results.txt`
files (per netlist: the return code, the answer, the modified flag, the counts of instances
and wires, the level, the sheet, the count of selected objects afterwards) are identical
between the builds for both sets (`cmp`). Verdicts: `v_net/verdict.txt` (examples) and
`v_net/verdict2.txt` (benches); the differences: `v_net/diff.examples.txt`,
`v_net/diff.sky130.txt`. I removed the netlists themselves afterwards and kept the verdicts,
the differences, the logs and the result files.

My first pass over the benches was void and I say so in `verdict.txt`: I sourced the
workarea's rc without a display, it failed on `bind`, and every block came up MISSING in both
builds (`tb_bandgap` was 369 bytes). The second pass sets the library registry by its three
variables; `tb_bandgap.spice.hier` is then 14040 bytes with 8 `.subckt` lines, and one bench
of 49 (`top`) still names a missing symbol, in both builds alike.

## The undo and redo history around a netlist

`v_undo.tcl`, without a display, both builds (`v_undo_base.log`, `v_undo_clone.log`): the
suite's fixture, three wires added (unsaved), one Undo (so one Redo is owed), then nothing, or
a netlist that cannot open its file (hierarchical and `-nohier`), or one that writes its file
(hierarchical and `-nohier`); then the user's next Redo, four Undo and four Redo, read as the
wires on the sheet. Both undo engines, each of the five formats: 50 lines per build.

In the clone a netlist that cannot open its file leaves exactly what no netlist leaves
(`3 2 1 0 0 1 2 3 3`), hierarchical and current-level, in all five formats on both engines
(20 of 20). On the base build all 20 differ (`2 2 1 0 0 1 2 2 2`: the Redo is gone and the
first Undo does nothing). A netlist that writes its file reads the same in the base build and
in the clone, all 20 lines: the stage did not change that road. The modified flag is 1 before
and after in every case. With 85 edits (more than the ring holds) and a failed netlist, 79
Undo steps change the sheet with or without the netlist in the clone (78 on the base build).

## The list, the print and a print given up, on the display

`v_gui.tcl` on a private Xvfb with openbox, in the clone with the tabbed interface off and on
(`v_gui_clone_t0.log`, `v_gui_clone_t1.log`) and with the base build, tabs off
(`v_gui_base_t0.log`). Before each walk the window has an unsaved wire (modified), an
instance, a wire and a pin selected, a highlighted net, a zoom box, and on the top sheet a
coloured Netlist button. Compared before and after: the sheet with its path and level, the
names and the directory, the view, the selection, the boxes of the instances, the modified
flag, the objects, the button colours, the highlights (`xschem list_hilights`, nets and
instances), the read-only flag, `ui_state` and the window path.

In the clone, in both tab modes, `xschem list_hierarchy`, `xschem hier_psprint <file>` and
`xschem hier_psprint` with the file dialog answered empty leave all of that the SAME: started
on the top sheet, on a lower sheet (one level down), in a read-only window on the top and on
the lower sheet, and with a second window on the same design, the walks run first in one
window and then in the other, both windows compared each time (16 comparisons per tab mode,
16 SAME). After the three walks a zoom still changes the pixels of the window, and the user's
next Undo takes the unsaved wire. With the base build the same probe reads `DIFF in: names
view sel boxes buttons ui` for the list and `view boxes` for the print: item 3 is there on the
base build and gone in the clone.

The same probe once more with the memory undo engine (`V_ENG=memory`, tabs off,
`v_gui_clone_mem.log`): 16 SAME again, and the same lines for the round trip.

Memory: `v_leak.tcl` on the display with the tree's allocation log (`-d 3 -l`), the list, the
print to a file and the print given up, each once and each four times, with an instance, a
wire and a pin selected: `src/track_memory.awk` gives the same total for both
(`v_leak_totals.txt`). `hier_win_keep()` and `hier_win_back()` keep nothing, on the road of a
print given up too. valgrind was not run.

Not run: a print given up at a real file dialog. The probe and the suite replace
`save_file_dialog` by a proc that answers empty at once, so the event loop never runs while
the selection is parked.

## The round trip of `ase::with_design_current`

Same probe. Called directly from one level down, with a highlight and an unsaved edit: in the
clone everything is the same afterwards except the boxes of the instances (note 3 below); on
the base build the view, the selection and `ui_state` differ as well. Item 1 is there on the
base build and gone in the clone. Netlist > Recreate and Netlist and Run from a lower sheet
are the suite's R rows: green in the clone on the display arm in my run, red in the fix
agent's `base_gui.log`, which I read and did not run again.

The user changes sheet during the trip (the script descends into the other instance of the
same block, `x2`): the window is left there, nothing is given (0 selected, the view not
given). `ase::design_trip_home` holds that by the hierarchy path, since the file is the same.

The window is closed during the trip while another window shows the same sheet under the same
path: see note 2.

A design open in two windows, through ASE-L's own door (`v_ase2.tcl`, `v_ase2_clone.log`): a
session on the test bench, the first window one level down in `x1` with an instance and a
wire selected, the second one level down in `x2` with another view and another instance
selected. Netlist > Recreate (`ase::ui::do_netlist_recreate`) asked with the second window
current and then with the first: the netlist is written both times, the current window is
the one it was, and both windows are the SAME afterwards (sheet, path, view, selection,
boxes, modified flag, objects, buttons).

Not measured: Netlist and Run with two windows (Recreate goes through the same proc);
Convergence Aids' highlight from a lower sheet beyond its own suite, which passed.

## Findings

**1. should — after the hierarchical print the window is not drawn as it was: every line is
thicker.** `v_px.tcl` on the display, in the clone (`v_px_gopw.log`): the window before
`xschem hier_psprint <file>` and after it, both after a redraw, at the same view, differ in
12151 pixels; the line width goes from 1.56 to 4.06 and `xschem get min_lw` from 0 to 9. After
`xschem list_hierarchy` 0 pixels differ. `v_lw2.tcl` without a display (`v_lw2_gopw.log`,
`v_lw2_gb15.log`): after the print the line width at the same zoom box is 33.75 against 18.75,
and it stays so at the user's next zoom, in the clone and on the base build alike. The cause
is older than the stage: `create_ps()` (what `ps_draw()` runs) gives the window back with
`change_linewidth(xctx->lw)` when it printed the whole sheet (`fullzoom`), and
`ps_embedded_graph()` has the same call; a width given explicitly is written into the floor
`xctx->min_lw` (`change_linewidth()`). Which of the two calls raises it here I did not
separate. `hier_win_back()` then calls `change_linewidth(-1.)` with that floor. On the base build the user ended on the whole sheet
and met the thicker lines at the next zoom; in the clone the user's own view comes back and is
drawn thicker at once. The suite's row "P the window shows the user's sheet again: a redraw
changes no pixel" is green with it: it compares the picture after the print with a redraw
after the print, never with the picture before the print. A cure that fits `hier_win_keep()`:
keep `xctx->min_lw` beside the zoom and put it back before `change_linewidth(-1.)`; the row
takes its first snapshot before the print. The single-sheet print (`xschem print ps`) does
not raise the floor, on either build (`v_print1.tcl`, `v_print1_gopw.log`): the cause is on
the road only the hierarchical print takes (a print of the whole sheet, `fullzoom`).

**2. should — three guards of the change that no row holds.** Shown in the throwaway copy.
First copy (`v_breaks.py`, `v_breaks_nogui.log` 3 FAILED of 74, `v_breaks_gui.log` 3 FAILED of
110), four breaks at once; the three red rows are the two "N ... in each of the five formats"
rows and "N a netlist that cannot open its file keeps no memory", which belong to the two
breaks that ARE held (below). The other two turned nothing red on either arm:

- `change_linewidth(-1.)` out of `hier_win_back()`. With it out, `xschem list_hierarchy`
  leaves the line width of the last sheet's whole view (4.52 for 18.75 at the same view,
  `v_lw_gopwx.log`; the clone reads 18.75, `v_lw_gopw.log`). The suite reads the view, not the
  width the window draws with.
- the hierarchy-path half of the test in `ase::design_trip_home` (`$pnow ne $path`). The row
  "R the end of the trip gives nothing to a window that shows another sheet" stages another
  file AND another path, so either half alone keeps it green. The case that needs the path is
  one block used twice (`x1` and `x2` of the fixture are both `blk.sch`); my probe shows the
  guard working in the clone, and by reading, without it the selection parked on `x1`'s sheet
  is given to `x2`'s.

Second copy (`v_breaks2.py`): the line of `undo_push_drop()` that gives `head_undo_ptr` back.
The suite without a display is ALL PASS, 74 checks, with the line out
(`v_breaks2_nogui.log`). What the line is for, `v_undo2.tcl` in a third copy
(`v_undo2_gopwx.log` against `v_undo2_gopw.log`): four wires, two Undo, a netlist that cannot
open its file, three Redo read `2 3 3 3` for `2 3 4 4` (a Redo lost); two wires, no Undo, the
failed netlist, one Redo: the disk engine brings a wire from an older history (`2 3 3`) and
the memory engine empties the sheet (0 instances). The suite's row does Undo, Undo, Redo after
two edits, which reads `2 1 0 1` with or without the line. So the sentence of the issue file
"the Redo history is kept on that road too" is true in the clone (above) and held by no row.

Held, and shown by the same first copy: `undo_push_drop()` out of the returns of the SPICE,
Spectre, Verilog and VHDL netlisters turns the first four places of both Undo rows red
(`{2 2 1 2}` four times, then tedax's `{2 1 0 1}`), each format by its place; and
`str_hash_free(&model_table)` out of `global_spice_netlist()`'s return turns the memory row
red (1012947 against 253899). With the fix agent's two breaks that covers all five undo drops
by place. Of the seven table frees two were broken alone (VHDL's `subckt_table`, SPICE's
`model_table`); the five others were not, and the row compares totals exactly, each table
being one block of the same size per try.

**3. should — a current-level netlist that writes its file leaves a step on the undo stack
(the fix agent's new defect 1). Met by the stage, not made, not worsened.** `v_undo.tcl`,
the `good_nohier` lines: `2 2 1 0 0 1 2 2 2` in all five formats on both engines, identical
on the base build and in the clone. The first Undo after Shift-N does nothing and an edit
that was undone can no longer be redone. I grade it should because the cause is the one this
stage cured on the other return (a `push_undo()` with nothing read back) and the cure built
here fits it (`undo_push_drop()` at the end of a run with `global` 0; the Verilog and VHDL
netlisters read the sheet back with `pop_undo(2, 0)` first). It is a change on a road every
current-level netlist takes, so the netlist comparison above would have to be run again after
it. The fix agent left it as "the road of another verb"; whether it belongs to this stage is
the driver's call.

Notes.

1. `xschem netlist -noalert` with a netlist directory that cannot be made (the fix agent's new
   defect 2): reproduced, `v_boxes.tcl` on the display with `tk_messageBox` and `alert_`
   counted instead of shown. Three boxes per call (two `tk_messageBox` "can't create
   directory", then `alert_` "Can not write into the netlist directory"), the same on the base
   build and in the clone (`v_boxes_gb15.log`, `v_boxes_gopw.log`), and the same with
   `-internal` and with `-nohier`. Met, not made, not worsened. `-internal` is the netlist
   ASE-L's Find asks for.
2. Made by the stage, in a case I could reach only by script: the end of the trip is not tied
   to the window. A second window on the design, both windows one level down on the same
   block; the trip runs in the second and its script closes that window. Afterwards the FIRST
   window has the closed window's view and selection (`v_gui_clone_t0.log`, last lines: view
   `0 0 0.144` to `-40 60 0.404`, selection `R1` to `R3` and a wire; both tab modes). With the
   base build that window is the SAME. It needs the trip's window to die while the script
   runs; the doors run the netlister without the event loop as far as I read them, and I did
   not prove that no door can. The lines before it in `ase::with_design_current`
   (`xschem set readonly`, `xschem load_backup`) are not tied to the window either, and they
   are older. One comparison of `xschem get current_win_path`, taken at entry, would close it.
3. The round trip leaves the boxes of the instances as the descend measured them
   (`DIFF in: boxes`, both tab modes); the list and the print give them back. No row reads
   them after the trip. I did not show an effect on the user.
4. Item 7 "is not there": confirmed by reading `63d9e547f`. In the dispatcher's `netlist`
   branch the read `sim_buttons_keep(0, buttons)` sits inside the branch that sets
   `done_netlist`, and the write runs on `done_netlist`; `hier_instances()` has no return
   between its read and its write. I did not repeat the fix agent's allocation measurement.
5. `hier_seen_file()` and Find, by reading only: `ase::ui::var_find_order` looks a sheet up
   by `file normalize` of its name, which does not follow a symbolic link in the last
   component. A lower sheet that the walk lists once under the spelling of the sheet shown,
   and that the design reaches only under another link name, would not be found by that
   lookup. I built no fixture for it.
6. The fix agent's new defect 3 (`test_undo_link_symbols` leaves `nand2~.sch`): I did not run
   that suite, so it is not reproduced here.

## Suites, in the clone, after the fix agent's last change

Without a display (`v_s_nogui.log`, 5 of 5 passed): test_walks_leave_window_1916 ALL PASS 74
checks, 13 `skip:` lines (buttons, pixels, the file dialog, the two ASE-L doors);
test_issue_stamp 102; test_startup_quiz 320; test_undo_dir_fail_1725 28;
test_mem_undo_header_1914 20.

On the private Xvfb (`v_s_gui.log`, 4 of 4 passed): test_walks_leave_window_1916 ALL PASS 110
checks, no `skip:` line; test_ase_find_var_1909 296 (its seven `skip:` lines are about the
action log); test_hier_pdf_links_1333 89; test_ase_conv_gui_1460 105.

No suite hit a timeout. Not run by me (the fix agent ran them): test_ase_core,
test_ase_window, test_ps_valid_1350, test_walk_keeps_file_time_1913,
test_vhdl_component_index_1611, test_undo_link_symbols, test_netlist_case_collision,
test_home_isolation, test_suite_watchdog_1403; and test_placement_preview_doors, which
neither of us ran.

## What I did not do

valgrind (the tree's allocation log was the instrument, for the walks above; the fix agent's
measurement of the netlist return I did not repeat). A real file dialog for the print.
`xschem list_hierarchy` or a print asked during a move, a placement or a drawing. Each of the
five remaining table frees alone. Nothing ran on `:0` or `:99`; nothing was judged by eye.

## The clone afterwards

`git status --short` lists the same 20 entries as before my work (this receipt sits in the
receipts folder, which was untracked already).
`git status --short --ignored | /usr/bin/grep '~'` lists the two files of 01:50 today that
the fix agent named (`tests/untitled~.sch`,
`sky130A/xschem_libs/sky130_tests_ase/test_inv/schematic/test_inv~.sch`); none is mine.
`/home/analog/gopwx` is gone. `/home/analog/gb15` shows only its marker file.

## Decisions that are the user's

None new. The fix agent's four stand as written.

## Time

Start 13:36, end about 13:56 by the machine's clock, inside the box of 45 minutes. The two
netlist comparisons and the suites ran in the background, one at a time, while I read code;
no two heavy processes ran together.
