# Receipt — crew A, close 2: the print's siblings and the verifier's notes on issue 1916

Second close agent of crew A, 2026-12-05, on the uncommitted work of the fix agent and the
first close agent in `/home/analog/gopw`. Base build `/home/analog/gb15` (`63d9e547f`), run
and never edited. My probes and logs are `/home/analog/gbs15/A/c2_*`; the earlier files there
were run and not written. Every build, suite and probe ran through `nice -n 15 ionice -c 3`,
one at a time (two chains, `c2_post.sh` and then `c2_final.sh`, each one process after the
other, ran while I wrote the records; nothing ran beside them). Not through them: the copy
of the clone for the breaks (`cp -a`, once) and the `diff -r` of the netlist check. xschem
ran only through `run_suites.sh` and `gated_xschem.sh` with `env -u DISPLAY
AUDIT_DISPLAY=private`. No commit,
no full regression, no sub-agent. One throwaway copy `/home/analog/gopwx` was made for the
breaks (C: 184G free, 16 GiB of memory available) and removed.

All five things on my list are done. Four are cures with rows seen red first; the fourth of
the list (the boxes after the round trip) is a row that records what is so and a line under
Limits, as the driver allowed, because the helper of the list and the print cannot be
reached from the Tcl trip. One sibling with the cause of the prints' defect is cured in the
same pass (section 6: the view that shows only the probes), and so are the older lines of
the round trip's unwinding that were not tied to the window either (section 2).

## 1. Every print verb gives the line width and its floor back

Measured first, in the clone as I found it, `c2_print.tcl` (`c2_print_nogui_before.log`):
fourteen forms of `xschem print`, each with nothing selected and with an instance selected.
The nine forms with a size (`ps`, `pdf`, `svg`, `png`, each by `<w> <h>` and by a box, and
`ps <file> 0 0`) and the two whole-sheet forms (`ps_full`, `pdf_full`) raise the floor: from
a view close in, `18.75/0` (width/floor) before, `18.75/18` after, `82.5/18` at the user's
next zoom to the same box. 22 lines of 28 differ; the 6 that do not are the three forms
without a size. `png` raises it without a display too, where it writes no file.

Changed:

- `src/xinit.c`: `change_linewidth()` is split. `linewidth_apply()` (static) is the half that
  sets the GCs, the selection GCs, the drawing area and the cairo contexts for `xctx->lw`;
  `change_linewidth()` computes or takes the width and calls it, as before. New
  `linewidth_back(double lw, int min_lw)`: the width and the floor put back as kept, then
  `linewidth_apply()`; nothing is computed and the floor is not written from the width.
  Declared in `src/xschem.h`.
- `src/scheduler.c`, the dispatcher's `print` branch: the three arms keep
  `save_min_lw = xctx->min_lw` beside `save_lw`, and the six `change_linewidth(save_lw)`
  are `linewidth_back(save_lw, save_min_lw)`.
- `src/psprint.c`: `create_ps()` keeps the floor where it keeps the zoom (`save_min_lw`,
  static like `zi`) and ends a whole-sheet print on `linewidth_back(zi.savelw, save_min_lw)`;
  `ps_embedded_graph()` the same (that block is compiled only with libjpeg, which this build
  does not have: read, not run).
- `src/spice_netlist.c`: `hier_win_back()` calls `linewidth_back(w->lw, w->min_lw)` in place
  of the first close agent's `change_linewidth(-1.)` with `xctx->change_lw` held at 0. That
  form had a flaw I met while building the helper: `XLINEWIDTH` (`src/xschem.h`) reads
  `xctx->change_lw`, so a line thinner than one pixel was given to the X server as width 0
  instead of 1. `c2_boxes.tcl` on the display (`c2_boxes_before.log`): at a view far out
  (`xschem get line_width` 0.05) the user's next redraw after `xschem list_hierarchy`
  changed 5 pixels; 0 after the change (`c2_boxes_after.log`).

After the change `c2_print.tcl` reads SAME on all 28 lines, without a display and with one
(`c2_print_nogui_after.log`, `c2_print_gui_after.log`); the first close agent's
`c1_print1.tcl` and `c1_print2.tcl` and the verifier's `v_print1.tcl` read `18.75/0` before,
after and at the next zoom (`c2_c1print1_gopw.log`, `c2_c1print2_gopw.log`,
`c2_vprint1_gopw.log`).

Rows, new band V of `tests/headless/test_walks_leave_window_1916.tcl`, both arms: one row
per verb, ten of them ("V xschem print ps_full <file>: the line width and its floor after
the print, and at the user's next zoom to the same box, are those of before"), a fixture row
(every print starts from a line two pixels wide or more with the floor at 0, and every print
wrote its file; a `png` only with a display, a `pdf` only with `ps2pdf`), and on the display
arm "V the window at the user's next zoom to the same box shows the picture from before the
print: pixels that differ, verb by verb". Band L, display arm, both undo engines: "L a view
far out, where a line is thinner than one pixel: the list changes no pixel, and neither does
the user's next redraw".

Not changed, and for the user to rule (below): after `xschem print ps_full` and `pdf_full`
the window shows the whole sheet, as it always did (`create_ps()` ends on `zoom_full()`),
and the line width is the one of the view before (`19.49` with a display in
`c2_print_gui_after.log`) until the next zoom.

## 2. The round trip knows the window it left

Changed, `src/ase.tcl`: `ase::with_design_current` takes `xschem get current_win_path` with
the view and the selection; after the script it asks again, and when the window is another
one (`gone`), nothing of the unwinding runs: not `ase::hier_redescend`, not
`xschem set readonly`, not `xschem load_backup`, not `xschem set no_draw` and the redraw.
`ase::design_trip_home` has a fifth argument `win` (empty means "do not ask", the four-word
form of the suite's older rows still works) and gives nothing when the current window is not
that one.

The older lines of the unwinding were the same defect and worse than the verifier's case, so
they are in the cure (a sibling with the same cause): with the trip's window one level
further down than the other window, the other window was walked down by the trip's instance
names. Row R5, second case, before the change: the other window, on `blk.sch` under `.x1.`,
ended on `sub.sch` under `.x1.xs.` with the closed window's view and selection, and its
read-only flag cleared.

Rows, band R, display arm (group R5), two cases, each with its fixture row: "R a trip whose
window was closed in the middle, the same sheet under the same path: the other window keeps
its sheet and level, its zoom and origin, its line width, its selection and its read-only
flag" and the same "one level further down". Without a display there is one window: a
`skip:` line.

`v_gui.tcl` after the change, tabs off, tabs on and with the memory undo engine
(`c2_vgui_t0.log`, `c2_vgui_t1.log`, `c2_vgui_mem.log`): the closed-window line reads SAME
in all three (it read `DIFF in: view lw sel`); 17 SAME and one DIFF each, the DIFF being
the boxes after a trip with an unsaved edit (4 below).

## 3. `xschem netlist -noalert` raises no modal box

Changed:

- `src/xschem.tcl`, `set_netlist_dir`: a third argument `quiet` (default 0). With it the two
  `tk_messageBox` for a directory that cannot be made are not raised; the reason still goes
  to stderr and the answer is still empty.
- `src/actions.c`: `set_netlist_dir_alert(what, dir, alert)` passes it; `set_netlist_dir()`
  is that with `alert` 1, so its other callers are as they were. Declared in `src/xschem.h`.
- `src/scheduler.c`, the `netlist` branch: the options are read before the directory is
  first asked for; the four calls are `set_netlist_dir_alert(..., alert)`; the `alert_` box
  "Can not write into the netlist directory" is raised only without `-noalert`. With the
  flag (and without a display) a sentence goes to stderr: "xschem netlist: can not write
  into the netlist directory '<dir>': it is not there and could not be made. Set another one
  (Simulation > Set netlist Dir), or give the netlist a file name in a directory that is
  there or can be made." The command now ANSWERS on that road: `1`, and the sentence under
  `-messages`. Before, it answered rc 0 with the name of the netlist directory it had given
  back (whatever the last Tcl call inside had left). The answer `1` is the same with and
  without `-noalert`. The comment above the branch and
  `doc/xschem_man/developer_info.html` say what `-noalert` does.

The callers of `set_netlist_dir` that keep their boxes, because they are the user's own
doors: the Simulation menu's Set netlist Dir and its local-directory choices
(`build_widgets`), the procs `simulate`, `waves` and `edit_netlist`, the `simulate` verb,
the Shift-N key (`callback()`), the start of the program (`xinit.c`); and `xschem netlist`
without `-noalert`. `save.c` asks with `what` 2, which never raises one.

Rows, band N: "N a netlist directory that cannot be made, `xschem netlist -noalert` (plain,
-internal, -nohier), asked twice each: modal boxes raised" (display arm; `{6 6 6}` before,
`{0 0 0}` after), "... the answer is 1, and with -messages it names the directory and the
way out" (both arms), and "N after them the netlist directory setting is the user's still".

`v_boxes.tcl` after the change (`c2_vboxes_gopw.log`): `boxes=0` and `res=1` on the three
roads, the netlist directory given back.

## 4. The boxes of the instances after the round trip: a record and a limit

Measured, `c2_boxes.tcl` and `c2_boxes2.tcl` on both arms (`c2_boxes_before.log`,
`c2_boxes2_gui_before.log`, `c2_boxes2_nogui_before.log`): from a SAVED sheet the boxes
after the trip are the boxes before it, all seven, with or without a highlight. From a sheet
with an UNSAVED edit six of seven differ, in one or two corners each, by 0.13 to 1.59 units
of the sheet with a display and by 0.37 to 1.32 without one (the boxes are 20 to 65 units
across): `xschem load_backup` reads the edits back
while the zoom of the trip's own descend is in force, and the box of an instance holds its
texts, measured at the zoom in force. The user's next redraw does not measure them again. I
did not show an effect on the user (a box is what a click is tested against and what a
redraw of the instance clears).

The helper of the list and the print (`hier_win_keep()`, `hier_win_back()`) is static inside
`src/spice_netlist.c` and keeps the boxes of a sheet that comes back unread; the trip is Tcl
and reads the sheet again. Reaching it would take a new verb, so this is the driver's second
branch: two rows and a limit. "R one level down, a saved sheet: the boxes of the instances
are those of before" (a true "as it was" row), and "R a sheet with an unsaved edit (a
limit): the boxes of the instances are measured again, as many as before and each corner
within 3 units of where it was". Both are green before and after my change: they record,
they were not red. The issue file names the limit.

## 5. A symbolic link as the last path component, run

`c2_link.tcl` (`c2_link_before.log`), a link made in the suite's scratch folder: the window
on the block's sheet opened BY THE LINK, the design's top given. `xschem hier_instances
<top>` lists three sheets, the block's once under the link's name (the sheet shown):
`hier_seen_file()` does what it says. Find's lookup does not: `ase::ui::var_find_order` gave
ONE sheet of three (`{tb.sch {}}`), and `ase::ui::var_find_uses` for a value that stands on
the sheet inside the block found nothing. So the verifier's note 5 is a defect: Find in
design asked from a window that shows a sheet through a link missed that sheet and every
sheet below it.

Changed, `src/ase_window.tcl`: `ase::ui::var_find_order` looks sheets up by
`ase::ui::var_find_file_key` (new: `file normalize` of a name inside the path, so that a link
which is the last component is followed too) and answers, as before, the name the design
reaches the sheet by (that is what `ase::ui::var_find_goto` compares with the sheet it
arrived on, and what the netlist's subcircuit sections are matched with). After:
`{tb.sch {}} {blk.sch x1} {sub.sch {x1 xs}}`, three sheets read, the use found
(`c2_link_after.log`).

Row, band H, both arms: "H the window shows a lower sheet opened by a symbolic link, the
design reaches it by its own name: listed once, and Find in design's lookup reads all three
sheets, each through its instance" (a `skip:` line on a file system without links). The row
that was there ("H the top given is a symbolic link to a lower sheet") already ran
`hier_seen_file()` with a link as the top.

## Red first

The suite with my new rows, run in the clone BEFORE any of my changes to the product (the
binary and the Tcl of the first close agent): `c2_red_nogui.log` 12 FAILED (97 passed),
`c2_red_gui.log` 18 FAILED (141 passed). Red without a display: the ten V rows
(`{0 {18.75 18} {82.5 18}}`), the H row (`{{tb.sch {}}}`), the N answer row (rc 0 and the
directory's name). Red on the display besides those: the V picture row (55666 pixels differ
for each of the ten verbs), the two L far-out rows (`{1 0 3}`), the two R5 rows, the N box
row (`{6 6 6}`). Not red, and not meant to be: the fixture rows, the two box rows of 4, and
"N after them the netlist directory setting is the user's still".

After the changes: `c2_s_nogui_1.log` ALL PASS 109 checks, `c2_s_gui_1.log` ALL PASS 159.

## 6. The same cause outside the prints: the view that shows only the probes

Found while I listed the callers of `change_linewidth()` for the helper, not by a hunt: the
only other caller that gives the window its width back by its figure is `draw()`, around
the highlights of the only-probes view (`xschem only_probes`). `c2_probes.tcl` on the display
(`c2_probes_gui_before.log`): from a view close in, `19.49/0` before; with the view on
`19.49/19`; a zoom to the same box while it is on `25.68/25`; off again `25.68/25`; the next
zoom to the same box `100/25` (the largest width there is). The floor is written at every
draw of that view and stays after it is switched off. It is the cause of the prints' defect,
so it is cured in the same pass.

Changed, `src/draw.c`, `draw()`: the two calls are `linewidth_back(3.0, xctx->min_lw)` and
`linewidth_back(xctx->save_lw, xctx->min_lw)`. The highlights are drawn 3 wide as before
(with the floor at 3 before and as the user has it now; they differ only for a floor above
3, which was lowered to 3 for that draw).

Row, band V, display arm: "V the view that shows only the probes (xschem only_probes),
switched on and off again at a view close in: the line width and its floor while it is on,
and at the user's next zoom to the same box, are those of before". Seen red on the build
before the change (`c2_red2_gui.log`, 1 FAILED of 160: `{19.490625 19} {89.656875 19}`).
Without a display nothing is drawn and the width is not touched: a `skip:` line. After the
change `c2_probes.tcl` reads `19.49/0` on all five readings (`c2_probes_gui_after.log`).

What still writes the floor is what is meant to: `xschem line_width`, `xschem set
line_width`, Ctrl-plus and Ctrl-minus, and the start-up option. I changed none of them.

## The pages of a hierarchical print

Because `create_ps()` no longer writes the floor after a page, I measured what the pages of
a hierarchical print are printed with, base build against clone, `c2_pages.tcl` (the first
`setlinewidth` of each page of the fixture's three sheets, the window on a close view and on
the whole sheet): with a display, the base build prints
`1.75691 1.992 5.01228` when the window stood on a close view and `0.381937 1.66 4.1769`
when it stood on the whole sheet; the clone prints `0.381937 1.66 4.1769` both times.
Without a display: `1.6975 1.81521 4.51564` and `0.385795 1.51267 3.76303` on the base
build, `0.385795 1.51267 3.76303` both times in the clone (`c2_pages_gb15_gui.log`,
`c2_pages_gb15_nogui.log`, `c2_pages_gopw_gui.log`, `c2_pages_gopw_nogui.log`). So the
pages of a hierarchical print no longer depend on the view the window had when it was
asked; they are the pages the base build printed from the whole sheet, and from a close
view they are thinner than before (the first page 0.38 for 1.76). That is the floor and
nothing else: the widths from the whole sheet are the same digits in both builds. No suite
holds a golden file of it; `test_hier_pdf_links_1333` and `test_ps_valid_1350` pass on both
arms. The issue file's old limit "the floor still moves from page to page" is gone with it.

## Breaks made on purpose

In the throwaway copy `/home/analog/gopwx` (`c2_breaks.py`; Tcl only, so no build), the suite
after each set:

- Set 1, three guards at once (`c2_breaks1_nogui.log` 1 FAILED of 109, `c2_breaks1_gui.log`
  3 FAILED of 160). The window test out of `ase::design_trip_home`: "R a trip whose window
  was closed in the middle, the same sheet under the same path" (the other window got the
  view, the width and the selection; its read-only flag stayed, which the other guard
  holds). `ase::ui::var_find_file_key` answering the spelling: the H row, on both arms
  (`{{tb.sch {}}}`). The `quiet` test out of the second box of `set_netlist_dir`: "N ...
  modal boxes raised" reads `{2 2 2}`.
- Set 2, the `gone` guard of `ase::with_design_current` alone (`c2_breaks2_gui.log` 2 FAILED
  of 160): both R5 rows; in the first the other window's read-only flag is cleared (view and
  selection are still held by `ase::design_trip_home`), in the second it ends on `sub.sch`
  under `.x1.xs.`.

Each break turned its own rows red and no other. Not broken alone: the first of the two
boxes of `set_netlist_dir` and the `alert_` of the dispatcher (the row counts all three and
read `{6 6 6}` before the change).

The C sites are held by the red run before the change, which is the same code with every
site out at once: each of the six sites of the `print` branch and `create_ps()` has its own
row by verb (`ps` by size and by box, `pdf` the same two sites again, `svg` two, `png` two,
`ps_full` and `pdf_full`), `hier_win_back()`'s width for a thin line the L far-out row, and
`draw()` the only-probes row. I did not take them out one by one.

## The probes of the whole crew, run again in the clone (`c2_post.sh`, `c2_final.sh`)

- `p1.tcl` on the display (`c2_p1_gopw.log`): the lines are those of the fix agent's run in
  the clone (`p1_clone.log`), compared without the scratch folder's number: sheet, view,
  highlight, modified flag, read-only flag and directory SAME after Recreate, after the run
  started and after it ended; the selection line reads CHANGED only in the net's name the
  wire carries after a netlist (`#net1` before, `MID` after), as in the fix agent's run.
- `p3.tcl` (`c2_p3_gopw.log`): as before (modified 1, 7 wires).
- `p7.tcl` with the allocation log, a directory that cannot be made and one that cannot be
  written, 1 and 9 netlists each: the same total, 883, four times (my `nodir_msg` string is
  given back).
- `p8.tcl` (`c2_p8_gopw.log`): `1 0 0` on all ten lines, the lines of the first close agent's
  run.
- `p9.tcl` on the display (`c2_p9_gopw.log`): 10479 pixels move with a change of view before
  and after a print given up at its dialog.
- `v_lw.tcl`, `v_lw2.tcl` (`c2_vlw_gopw.log`, `c2_vlw2_gopw.log`): `18.75` and floor 0
  before the list and the print, after them and at the next zoom.
- `v_px.tcl` on the display (`c2_vpx_gopw.log`): 0 pixels differ after the list and after
  the print; `1.5609375` and floor 0.
- `v_undo.tcl` (`c2_vundo_gopw.log`): the 50 lines of the first close agent's run, 40 the
  same as no netlist. `v_undo2.tcl` (`c2_vundo2_gopw.log`): `2 3 4 4` and `2 2 2` with the
  fifteen instances, with and without the failed netlist, both engines.
- `v_gui.tcl` on the display, tabs off, tabs on, and the memory undo engine: 17 SAME and 1
  DIFF each (section 2).
- `v_ase2.tcl` on the display (`c2_vase2_gopw.log`): 4 SAME, no DIFF.
- `v_boxes.tcl` on the display (`c2_vboxes_gopw.log`): 0 boxes on the three roads (3 before).
- `v_leak.tcl` on the display with the allocation log, one and four rounds: 1013342 both,
  the verifier's figure.
- `v_print1.tcl`, `c1_print1.tcl`, `c1_print2.tcl`: section 1.
- The netlists, the first close agent's `c1_net.tcl` once more into another folder
  (`c2_net/verdict.txt`, `c2_net/diff.txt`): 180 netlists per build, none empty; two files
  differ, in one line each, and the line names the output folder; the two result files are
  identical (`cmp`). That run was before the last build, which changed `draw()` and a
  comment.
- Not run again: `v_net.tcl` over all 105 schematics (the twelve-schematic run stands for
  it), `v_breaks.py`, `v_breaks2.py`, `c1_breaks.py` (their guards are held by rows that
  passed above).

## Suites

Every suite that calls `xschem print` (`/usr/bin/grep -l 'xschem print' tests/headless/*.tcl`:
24 suites and the child script of test_undo_dir_fail_1725, which I ran through its parent),
in the clone, `SUITE_TIMEOUT=600`, no timeout hit, load 9 to 13.

Without a display (`c2_o_print_nogui.log`): 19 passed: test_hier_pdf_links_1333 89,
test_ps_valid_1350 28, test_snprintf_fmt_1608 48, test_op_annot 486,
test_workarea_launch_sheet_1900 (no count), test_selection_dim_1769 34,
test_ev_precision_bound_1606 68, test_wave_grid 508, test_wave_crossdb_trace 56,
test_svg_export_fail_1614 8, test_callback_argc 50, test_zero_point_raw_0836 74,
test_zero_point_pos_at_0852 41, test_spice_get_node_0861 23, test_sky130_res_series 23,
test_sky130_fet_pin_voltage 17, test_selflog_grep_guard 391, test_add_wire_label 234,
test_undo_dir_fail_1725 28. Two skipped themselves ("no X"): test_nh_export_custom_color,
test_selection_look_pixels. Four reported nothing (`NORESULT`, exit 0):
test_annot_declutter_1244, test_nh_angle_render and test_key_graph_context, which are
display suites and pass there, and test_selflog_output (below).

On the private Xvfb (`c2_o_print_gui.log`): 24 passed: test_hier_pdf_links_1333 89,
test_ps_valid_1350 28, test_snprintf_fmt_1608 48, test_op_annot 493,
test_annot_declutter_1244 134, test_workarea_launch_sheet_1900, test_selection_dim_1769 92,
test_ev_precision_bound_1606 68, test_wave_grid 762, test_wave_crossdb_trace 130,
test_svg_export_fail_1614 8, test_callback_argc 36, test_nh_export_custom_color,
test_zero_point_raw_0836 74, test_zero_point_pos_at_0852 41, test_spice_get_node_0861 23,
test_sky130_res_series 34, test_sky130_fet_pin_voltage 17, test_selflog_grep_guard 391,
test_selection_look_pixels 201, test_nh_angle_render, test_key_graph_context,
test_add_wire_label 223, test_undo_dir_fail_1725 30. test_selflog_output reported nothing
under plain `run_suites.sh` on either arm: it reads the action log and its header asks for
`--logdir`; with `run_suites.sh --logdir` it is red (`RESULT: FAIL`, six lines about keys: Shift-F, Alt-F,
Shift-R, Alt-R, Shift-V and Alt-V "logs flip ..."), and the same six lines are red with the
base build's binary (`XSCHEM=/home/analog/gb15/src/xschem`, `c2_o_selflog_base.log`): not from
this crew's change (`c2_o_selflog_gui.log`).

**No golden picture differs**: no suite of the list is red, so there was nothing to keep in
`c2_gold_old/` (the folder is empty) and nothing to regenerate. The two scripts under
`tests/` that take sized pictures in a row, run under xschem without a display as their
headers say: `tests/pin_name_text.tcl` 141 ok lines and no FAIL
(`c2_t_pin_name_text.log`); `tests/wire_stub_netlabel.tcl` 54 ok lines and 5 FAIL lines, all
in its band B5 (`got ''`), the same five with the base build's binary
(`c2_t_wire_stub_netlabel_base.log`), so not from this change. The launcher starts xschem in
the clone's root where the script's header asks for `tests/`, which may be the reason; I did
not look further. It left `wire_stub_work5/` in the clone's root, which I removed. `tests/xschemtest.tcl` prints without a size, a road I did not change;
I did not run it (it is the regression's own harness). `tests/run_regression.tcl` is the
full regression.

The neighbours, in the clone (`c2_o_neigh_nogui.log`, `c2_o_neigh_gui.log`). Without a
display: test_walks_leave_window_1916 109, test_issue_stamp 102, test_startup_quiz 320,
test_ase_find_var_1909 184, test_mem_undo_header_1914 20, test_walk_keeps_file_time_1913
38, test_ase_window 72, test_ase_core 695, test_home_isolation 123, test_ase_predeck_1439
78, test_ase_preflight 381, test_ase_rundir_1704 40, test_ase_simcaps_0948 211,
test_ase_simdlg_0937 5, test_waves_gate 33, test_input_line_inject_1352 13,
test_selection_look_plumbing 29, test_netlist_case_collision 40,
test_vhdl_component_index_1611 18, test_undo_link_symbols (no count),
test_suite_watchdog_1403 40; test_netlist_log skipped itself ("no X"). On the display:
test_walks_leave_window_1916 159, test_issue_stamp 102, test_startup_quiz 405,
test_ase_find_var_1909 296, test_mem_undo_header_1914 20, test_walk_keeps_file_time_1913
38, test_ase_window 392, test_ase_core 695, test_home_isolation 123, test_ase_predeck_1439
78, test_ase_preflight 381, test_ase_rundir_1704 62, test_ase_simcaps_0948 211,
test_ase_simdlg_0937 55, test_waves_gate 42, test_input_line_inject_1352 58,
test_selection_look_plumbing 29, test_netlist_case_collision 41,
test_vhdl_component_index_1611 18, test_undo_link_symbols, test_suite_watchdog_1403 40;
test_netlist_log skipped itself with the same words (the first close agent's new defect 3).

Two reds among the neighbours, neither on a row of mine:

- **test_ase_run_seed, 1 FAILED of 14 on both arms**: "RS5 with the seed line two runs draw
  the same value; without it they differ" reads `{1 0}`: two runs WITHOUT a seed line drew
  the same value. Three more runs in the clone and three
  with the base build (`c2_o_runseed_gopw.log`, `c2_o_runseed_gb15.log`): red every time, in
  both. Not from this stage; the `ngspice` on PATH changed today (PLAN.md), stage D's ground.
- **test_results_select, 3 FAILED of 375 on both arms** (a suite the regression's lists do
  not hold): SEL462 (`test_calc_pick.tcl:4`), SEL468 and SEL469 (citations that do not
  resolve), rows that scan text. The same three are red with the base
  build (`c2_o_ressel_gb15.log`): not from this stage.

After the LAST build (the `draw()` change and the dispatcher's comment; `c2_make2.log`: no
warning), `c2_s_nogui_2.log` and `c2_s_gui_2.log`: test_walks_leave_window_1916 ALL PASS
109 checks without a display (21 `skip:` lines) and 160 on the display (no `skip:` line);
test_issue_stamp 102 and 102; test_startup_quiz 320 and 405; test_selection_dim_1769 (the
one other suite that uses the only-probes view) 34 and 92; test_selection_look_pixels 201
on the display; test_hier_pdf_links_1333 89 and 89; test_ps_valid_1350 28 and 28. The print
probe on that build: SAME on 28 lines of 28 on both arms. And once more after the last
change of all (a comment in the suite, the issue file, the spec): `c2_s_nogui_3.log` and
`c2_s_gui_3.log`, 109 and 160, test_issue_stamp 102 on both.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## What I did not do, and what is left

- The view after `xschem print ps_full` and `pdf_full` (decision 1 below): the window shows
  the whole sheet, as on the base build, and until the next zoom it is drawn with the line
  width of the view before (read as `xschem get line_width`, not looked at).
- `ps_embedded_graph()` is compiled only with libjpeg, which this build lacks: its two
  lines are read, not run.
- The six sites of the `print` branch, `create_ps()` and `draw()` were not taken out one by
  one in the throwaway copy; the red run before the change is the evidence for them.
- The round trip and a script that leaves ANOTHER window current while the trip's own window
  is still open: by reading, the trip's window then stays where the script left it, with
  drawing held (`xschem get no_draw` 1), as it did before my change; the other window is no
  longer walked. No door of ASE-L does that as far as the verifier and I read them. Not
  staged, not cured: giving the window back would mean switching windows inside the trip
  (`switch_window()`, `switch_tab()`), which is more than this list. It is a limit in the
  issue file.
- Row R5 runs with the interface the suite starts with; the tabbed interface on is covered
  by the verifier's `v_gui.tcl` (above), not by a row.
- No tip-of-the-day question: nothing new to see, things work as they were expected to
  (lines keep their width after a print and after the only-probes view; Find reads a design
  from a sheet opened through a link; a flag keeps its promise). `test_startup_quiz` passes
  on both arms, so no existing question became wrong; its proof of the round trip
  (`P_body ... {ase::design_trip_home $entrysch $entrypath $view $parked}`) still matches,
  the new word follows it.
- Not run: valgrind; `tests/xschemtest.tcl`; the two scripts under `tests/` on a display; a
  print given up at a real file dialog; the full regression.

## Decisions that are the user's

1. **After `xschem print ps_full` or `pdf_full` the window shows the whole sheet** (it
   always did), now with the line width and the floor of the view before. Either the print
   leaves the user's view as it was, as the hierarchical print does since this stage (the
   window as it was found), or it keeps showing the whole sheet and draws it with that
   view's own width. I took neither: the list asked for the width and its floor, and the
   view is something the user sees change.
2. `xschem netlist` into a netlist directory that cannot be made now answers `1` also
   without `-noalert` (it answered the name of the directory it gave back, by accident). I
   took that as a repair of an answer nobody could have relied on; if a script of the
   user's reads it, say so.

The first close agent's decision (the Redo history after a current-level netlist) and the
fix agent's four stand as written.

## New defects, beside the stage

1. **Two more suites leave an autosave file in the tree**, on the display arm:
   `xschem_library/examples/tb_test_evaluated_param~.sch` appeared at 14:38:54 while
   `test_key_graph_context` ran (it loads that example), and
   `xschem_library/examples/nand2~.sch` at 14:37:02, while `test_op_annot`,
   `test_annot_declutter_1244` or `test_selflog_output` ran (the last two name nand2), before
   `test_undo_link_symbols` had run at all. Reproduction:
   `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh test_key_graph_context`,
   then `git status --short --ignored | /usr/bin/grep '~'`. I removed both files.
2. **`test_selflog_output` reports nothing under plain `run_suites.sh`** (`NORESULT`, exit
   0), with or without a display; it needs `--logdir`, and no list of the regression holds
   it. Run with `--logdir` it is red on six rows about keys (Shift-F, Alt-F, Shift-R,
   Alt-R, Shift-V, Alt-V), the same six with the base build's binary.
3. **`test_ase_run_seed` row RS5 and `test_results_select` rows SEL462, SEL468 and SEL469
   are red** in the clone; what the base build says is in "Suites" above.
4. **Seen, not looked into**: in `c2_print.tcl` an instance selected with
   `xschem select instance` was still selected after `xschem print ps <file> 800 600`
   (`lastsel-after=1`), where the branch unselects when it prints a selection's box. I did
   not read what the print took for its box.
5. **By reading, older than the stage**: the round trip and a script that leaves another
   window current (under "What I did not do").

## The clone afterwards

`git status --short` lists the entries it listed before my work and five more modified
files (`src/actions.c`, `src/draw.c`, `src/psprint.c`, `src/xinit.c`, `src/xschem.tcl`); this
receipt is in the receipts folder, untracked already. `git status --short --ignored | /usr/bin/grep '~'` lists two files, the ones
of 01:50 today that the three agents before me named (`tests/untitled~.sch` and
`sky130A/xschem_libs/sky130_tests_ase/test_inv/schematic/test_inv~.sch`; the base build's
tree holds the same two). I left them: no run of this crew made them, and the driver named
one file to remove. I removed what my runs left: `xschem_library/examples/nand2~.sch` (it
came back once more with my last run of test_selflog_output),
`xschem_library/examples/tb_test_evaluated_param~.sch` and `wire_stub_work5/`.
`/home/analog/gopwx` is gone. `/home/analog/gb15` shows only its marker file and the two
autosave files of 01:50 it had. `/home/analog/gbs15/A/c2_gold_old/` is empty: no golden file
changed.

## Time

Start 14:17, end about 14:57 by the machine's clock, inside the box of 60 minutes. Load 9 to 16
from other sessions (another tree's regression ran beside the last chain); no suite hit a
timeout and none was repeated with a longer one.
