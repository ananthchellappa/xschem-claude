# Receipt — crew A, close 1: the verifier's findings 1, 2 and 3 on issue 1916

First close agent of crew A, 2026-12-05, on the uncommitted work of the fix agent in
`/home/analog/gopw`. Base build `/home/analog/gb15` (`63d9e547f`), run and never edited. My
probes and logs are `/home/analog/gbs15/A/c1_*`; the fix agent's files and the verifier's
`v_*` files there were run and not written. Every build, suite and probe ran through
`nice -n 15 ionice -c 3`, one at a time; xschem ran only through `run_suites.sh` and
`gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`. No commit, no full regression,
no sub-agent. One throwaway copy `/home/analog/gopwx` was made for the breaks (C: 184G free,
15 GiB of memory available) and removed.

My list was the verifier's three findings graded should. All three are cured, each with rows
seen red first. The verifier's notes 1 to 6 are the second close agent's.

## 1. After the hierarchical print every line was drawn thicker

Cause, as the verifier read it: `create_ps()` gives the window back after every page with
`change_linewidth(xctx->lw)`, and `change_linewidth()` writes a width given by its figure into
the floor `xctx->min_lw`. The print left the floor at the width of a page, and every later
`change_linewidth(-1.)` computed a thicker line from it.

Changed, `src/spice_netlist.c`: `Hier_win` carries `lw` and `min_lw`; `hier_win_keep()` takes
`xctx->lw` and `xctx->min_lw`; `hier_win_back()` puts both back and calls
`change_linewidth(-1.)` with `xctx->change_lw` held at 0, so nothing is computed from the zoom
and the GCs and the drawing area are set for the width the window drew with. One mechanism
for the list, the print and a print given up. It also keeps a width the user set by hand
(`xschem line_width 7`), which the walk used to replace by the width of the zoom.

The print itself is untouched: the floor still moves from page to page while it runs, so the
pages are printed as before (`test_hier_pdf_links_1333` and `test_ps_valid_1350` pass, below).

Measured in the clone: `v_lw2.tcl` (`c1_lw2_gopw.log`, and once more after the last build,
`c1_lw2_gopw_2.log`) reads `lw=18.75 min_lw=0` before the print, after it and at the next
zoom (it read `33.75` and `5` before the cure); `v_px.tcl` on the display
(`c1_px_gopw.log`): see "The verifier's probes" below.

Rows, in `tests/headless/test_walks_leave_window_1916.tcl`:

- `w_state` reads `xschem get line_width` and `xschem get min_lw`, and `same_rows` has the
  row "the line width the window draws with, and the floor of it" for bands L (both undo
  engines), P and C, on both arms.
- Band P, display arm: the old row "a redraw changes no pixel" is replaced by "P the window
  shows the picture it showed before the print, and a redraw gives that picture again:
  pixels that differ". The first snapshot is taken BEFORE the print, the second as the print
  left the window, the third after the user's next redraw; both differences must be 0.
- Band C (a print given up at its file dialog) has the same row.
- Band L has the same row, and "L a line width the user set by hand is the width after the
  list too, not the width of the zoom".

A trap I fell into and repaired, now a lesson in `doc/claude/TEST_LESSONS.md`: my first L
picture row took its redraw after the fixture row, whose `whole_sheet` helper calls
`xschem zoom_full` and `xschem set view`; any zoom computes the line width again, so the row
was green with the width line taken out (break set 2). The redraw's snapshot is now taken
right after the list, before any row zooms, and break set 3 turns it red.

## 2. Three guards no row held

- `change_linewidth(-1.)` in `hier_win_back()`. Held now by the picture rows of bands L, P
  and C (the GCs) and by the line-width rows (the value): break sets 2 and 3 below.
- The hierarchy-path half of the test in `ase::design_trip_home`. New row in band R: "R the
  end of the trip gives nothing to the same block's sheet reached through another instance,
  and the selection to the instance's sheet it was taken from" (`x1` and `x2` of the fixture
  are both `blk.sch`), with its fixture row "the same block's sheet under two instances is
  one file under two hierarchy paths".
- The line of `undo_push_drop()` that gives `head_undo_ptr` back. New rows in band N, read by
  the new `n_hist`: four wires, two Undo, the netlist, then the user's next Undo and four
  Redo (`2 1 2 3 4 4`); and two wires, nothing undone, the netlist, then a Redo, the
  instances gone from the sheet, Undo, Undo, Redo (`2 0 1 0 1`). For a netlist that cannot
  open its file, hierarchical and current-level, each of the five formats, both undo engines.

## 3. A current-level netlist that writes its file left a step on the undo stack

Changed, `src/spice_netlist.c`, `src/spectre_netlist.c`, `src/verilog_netlist.c`,
`src/vhdl_netlist.c`, `src/tedax_netlist.c`: `global_spice_netlist()`,
`global_spectre_netlist()`, `global_verilog_netlist()`, `global_vhdl_netlist()` and
`global_tedax_netlist()` end on `if(!global) undo_push_drop(undo_ptrs);`, before the undo
shield is given back. `src/netlist.c`: the note above `undo_push_keep()` names both ways out.
The dispatcher's `netlist` branch and the Shift-N key (`callback()`, which calls the five
drivers with `global` 0 itself) both reach it.

Measured: `p8.tcl` in the clone (`c1_p8_gopw.log`) reads `1 0 0` on every line, both engines
(the `good_netlist_nohier` lines read `2 1 0` before). `v_undo.tcl` in the clone
(`c1_undo_gopw.log`): all ten `good_nohier` lines are now the same as no netlist
(`3 2 1 0 0 1 2 3 3`), with the twenty lines of a netlist that cannot open its file; the ten
lines of a hierarchical netlist that writes its file read `2 1 0 0 0 1 2 2 2` as on the base
build: its next Undo takes the last edit, and the Redo owed before it is gone, which is the
user's ruling on item 2 of issue 1915 ("Leave it"). I did not touch that road.

Rows, band N, both undo engines, each of the five formats: "a current-level netlist that
wrote its file (`xschem netlist -nohier`) ...: the user's next Undo takes their last edit,
the two edits undone before it can still be redone, and with nothing undone a Redo does
nothing" (`n_hist`, with a fixture row that all ten files were written); "a hierarchical
netlist that wrote its file ...: the user's next Undo takes their last edit and a Redo brings
it back" (the first three readings only, so the row does not fence the ruled limit; it is
green on the base build too, a control); and on the display arm "N Shift-N on the disk and on
the memory undo engine: of the user's two wires the next Undo takes the last, and a Redo
brings it back", sent as the key (`xschem callback <win> 2 0 0 78 0 0 0`), with a fixture
row that the key wrote a netlist.

Netlists, byte for byte: `c1_net.tcl` driven by `c1_netcmp.sh` (the verifier's method):
twelve schematics of `xschem_library/examples` (cmos_example, poweramp, mos_power_ampli,
greycnt, loading, LCC_instances, test_ne555, tb_symbol_include, test_lvs_ignore,
test_bus_tap, classD_amp, flop), five formats, three roads (`-noalert`, `-noalert -nohier`,
`-noalert -internal`), 180 netlists per build, none empty, written into
`/home/analog/gbs15/A/c1_net/` (removed afterwards; the verdict, the difference, the logs
and the two result files are kept). After the base build's tree path is replaced: two files
differ, in one line each, and the line names the output folder itself
(`.include .../c1_net/gb15/model_test_ne555.txt` against `.../gopw/...`), as in the
verifier's run. The two `_results.txt` are identical (`cmp`). Verdict:
`c1_net/verdict.txt`; the difference: `c1_net/diff.txt`.

## Red first

The suite file run by the base build (`c1_base_nogui.log` 44 FAILED and 47 passed,
`c1_base_gui.log` 61 FAILED and 70 passed; that run was of the suite before the L picture
row was added). Every new row of mine is
red there except three, named below: the line-width rows of L and P, the by-hand row, the
picture rows of P (13328 pixels) and C (480), the four `n_hist` rows per engine for a netlist
that cannot open its file and for the current-level one that writes, and Shift-N
(`{2 2 2} {2 2 2}`). Not red on the base build: the L picture row (not in that run), the R
row (band R is abandoned there, `ase::design_trip_home` does not exist) and the control row
of the hierarchical netlist. The first two are shown by the breaks.

Breaks, in the throwaway copy, `c1_breaks.py` and `c1_breaks.sh`, three sets, each from the
clone's own files, one serial build each, the suite on both arms:

- Set 1 (`c1_breaks1_nogui.log` 8 FAILED of 93, `c1_breaks1_gui.log` 9 FAILED of 135).
  `xctx->min_lw = w->min_lw;` out of `hier_win_back()`, which is the print with my cure
  taken out: "P the line width ... and the floor of it" (floor 4 without a display, 9 with
  one) and, on the display, "P the window shows the picture it showed before the print"
  with 12151 pixels, the verifier's figure. The path half out of `ase::design_trip_home`:
  the new R row (`{1 {1 0} 1 1 R3}`: the selection and the view were given to `x2`'s
  sheet). The `head_undo_ptr` line out of `undo_push_drop()`: the three `n_hist` rows of
  each engine (`2 1 2 3 3 3`, a Redo lost; and on the memory engine the sheet's fifteen
  instances gone after a Redo with nothing to redo).
- Set 2 (`c1_breaks2_nogui.log` 7 FAILED, `c1_breaks2_gui.log` 8 FAILED). `xctx->lw = w->lw;`
  out: the line-width rows of L on both engines and of P, the two by-hand rows, and the P
  picture row. `if(!global) undo_push_drop(undo_ptrs);` out of the Verilog and the tedax
  netlister: the row of the current-level netlist that writes, on both engines, with the
  third and the fifth of its five places reading `{2 2 2 2 2 2} {2 0 2 1 2}`.
- Set 3 (`c1_breaks3_nogui.log` 2 FAILED, `c1_breaks3_gui.log` 7 FAILED). The
  `change_linewidth(-1.)` call out of `hier_win_back()`: the picture rows of L on both
  engines (6395 pixels after the redraw), of P (11619) and of C (5460); nothing without a
  display, where there are no GCs. The drop out of the SPICE netlister: the same row with
  its first place red, and the Shift-N row.

Each break turned its own rows red and no other. Not broken alone: the drop in the Spectre
and the VHDL netlister (the row lists the formats by place, as the verifier showed for the
other return).

## The verifier's probes, run again in the clone

- `v_lw2.tcl` and `v_lw.tcl`, without a display (`c1_lw2_gopw_2.log`, `c1_lw_gopw.log`):
  the line width after the list and after the print is the one before (18.75) with the
  floor 0, and at the next zoom to the same box too. The verifier read 33.75 and 5.
- `v_px.tcl` on the display (`c1_px_gopw.log`): 0 pixels differ after the list and 0 after
  the print (12151 before the cure); the line width 1.5609375 before and after, the floor 0.
- `v_undo2.tcl` (`c1_undo2_gopw.log`): a netlist that cannot open its file reads as no
  netlist on both engines (`2 3 4 4`; `2 2 2` with the fifteen instances on the sheet).
- `v_undo.tcl` (`c1_undo_gopw_2.log`): 40 lines are the same as no netlist (a netlist that
  cannot open its file on both roads, and the current-level one that writes), 10 differ:
  the hierarchical netlist that writes, as on the base build. The ring at its end: 79 steps
  with and without the failed netlist.
- `p8.tcl` (`c1_p8_gopw_2.log`): `1 0 0` on all ten lines.
- `v_gui.tcl` on the display, tabs off and on (`c1_gui_t0.log`, `c1_gui_t1.log`): 16 SAME in
  each, and the two `DIFF` lines the verifier had: its note 3 (the boxes after the round
  trip) and its note 2 (a window closed during the trip; the line now also names `lw`, the
  width following the view that window is given). Both are on the second close agent's list.
- `v_ase2.tcl` on the display (`c1_ase2_gopw.log`): 4 SAME, no DIFF.
- `v_boxes.tcl` on the display (`c1_boxes_gopw.log`): three boxes per call on the three
  roads, as before (the verifier's note 1, not on my list).
- `v_leak.tcl` on the display with the allocation log, one and four rounds
  (`c1_leak_totals.txt`): the same total, 1013342, the verifier's figure. The two fields
  added to `Hier_win` allocate nothing.
- Not run again: `v_net.tcl` over all 105 schematics (the twelve-schematic run above stands
  for it), `v_print1.tcl` (my `c1_print1.tcl` asks the same command and its sized forms),
  `v_breaks.py` and `v_breaks2.py` as written (their breaks c, e and f are in my sets 3 and
  1; their breaks a and b, held already, I did not repeat).

## Suites, in the clone, after the last build

Without a display, `run_suites.sh --nogui` with `SUITE_TIMEOUT=600` (`c1_o_nogui.log`, 14 of
14 passed, one self-skip): test_walks_leave_window_1916 ALL PASS 93 checks (14 `skip:`
lines: the buttons, the pixels, the file dialog, the two ASE-L doors, Shift-N);
test_mem_undo_header_1914 20; test_walk_keeps_file_time_1913 38; test_undo_dir_fail_1725
28; test_startup_quiz 320; test_hier_pdf_links_1333 89; test_ps_valid_1350 28;
test_netlist_case_collision 40; test_vhdl_component_index_1611 18; test_undo_link_symbols
ALL PASS (it prints no count); test_ase_find_var_1909 184; test_ase_core 695;
test_home_isolation 123; test_suite_watchdog_1403 40. test_netlist_log skipped itself ("no
X -- nothing ran"). test_placement_preview_doors, alone (`c1_o_ppd.log`): ALL PASS 206.

On the private Xvfb, `run_suites.sh` (`c1_o_gui.log`, 8 of 8 passed, one self-skip):
test_walks_leave_window_1916 ALL PASS 135 checks, no `skip:` line;
test_mem_undo_header_1914 20; test_walk_keeps_file_time_1913 38; test_undo_dir_fail_1725
30; test_startup_quiz 405; test_hier_pdf_links_1333 89; test_ps_valid_1350 28;
test_ase_find_var_1909 296. test_netlist_log skipped itself on this arm too, with the same
words.

After the last build (a comment in `src/netlist.c`), `c1_s_nogui_3.log` and
`c1_s_gui_3.log`: test_walks_leave_window_1916 93 and 135 again, test_issue_stamp 102 on
both arms. After the last change of all (the suite's header comment), `c1_s_nogui_4.log`
and `c1_s_gui_4.log`: 93 and 135 once more. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. The build prints no warning (`c1_make2.log`).

No suite hit a timeout; the machine's load was about 10 to 12 during the work. Not run:
test_placement_preview_doors on the display arm (item 14 of issue 1915 says it does not
finish there); test_wave_grid (`src/wave_viewer.tcl` is not touched); the full regression.

## What I did not do, and what is left

- No tip-of-the-day question: the user sees nothing new, two things work as they were
  expected to (Undo after Shift-N; the window after a print). `test_startup_quiz` passes, so
  no existing question became wrong.
- The print's own road is as it was. While a hierarchical print runs, the floor of the line
  width still moves from page to page; whether that changes the width the later pages are
  printed with I read (`create_ps()`, `zoom_full()`, `change_linewidth()`) and did not
  measure in a PostScript file.
- Not run: a print given up at a real file dialog (the suite answers `save_file_dialog`);
  the tabbed interface off for the new rows beyond the verifier's probe; valgrind.
- test_netlist_log, the one older suite that sends Shift-N, ran no row on either arm under
  `run_suites.sh` (it skips itself with "no X"). Shift-N is held by my own row.
- The single-sheet prints that raise the same floor (new defects 1 and 2 below) are not
  cured: they are the dispatcher's `print` branch, another verb, and suites that take
  several sized pictures in one session may hold golden files drawn with the raised floor,
  which only the full regression would show.

## Decisions that are the user's

1. After a current-level netlist the Redo history is now kept (an edit undone before
   Shift-N can still be redone), as after a netlist that cannot open its file. After a
   hierarchical netlist it still ends, by the ruling on item 2 of issue 1915. If the user
   wants the two alike, the current-level one can be made to end it too (one line of
   `undo_push_drop()`'s caller), or the hierarchical one built, which the ruling left.

## New defects, beside the stage

1. **`xschem print ps_full <file>` (and `pdf_full`) raises the floor of the line width, as
   the hierarchical print did.** The same call in `create_ps()` (`fullzoom` 1).
   `/home/analog/gbs15/A/c1_print2.tcl`, without a display, the same on the base build and
   in the clone (`c1_print2_gb15.log`, `c1_print2_gopw.log`): from a zoom box with line
   width 18.75 and floor 0, after the print the floor is 18, the window shows the whole
   sheet, and the user's next zoom to the same box draws with 82.5. Until the session ends.
2. **`xschem print ps|pdf|png|svg <file> <w> <h>` raises it too** (by measurement for `ps`
   with `800 600` and with `0 0`; by reading for the three others): the dispatcher's
   `print` branch gives the window back with `change_linewidth(save_lw)`, six times.
   `/home/analog/gbs15/A/c1_print1.tcl` (`c1_print1_gb15.log`, `c1_print1_gopw.log`): floor
   0 to 18, the next zoom to the same box 82.5 for 18.75, on both builds. The form without
   a size does not (the verifier's `v_print1.tcl`). A cure that fits both: one helper that
   puts a width and its floor back without writing the floor (what `hier_win_back()` does
   with `xctx->change_lw` held at 0), used at those places; with the full regression after
   it, for the golden pictures.
3. **`test_netlist_log` runs nothing under `run_suites.sh`, with or without a display**: it
   prints its self-skip "no X" on the private Xvfb too (`c1_o_gui.log`). Reproduction:
   `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh test_netlist_log`. I
   did not look for the cause.

## The clone afterwards

`git status --short` lists the entries it listed before my work (this receipt is in the
receipts folder, untracked already). `git status --short --ignored | /usr/bin/grep '~'`
lists the two files of 01:50 today the fix agent named; `xschem_library/examples/nand2~.sch`,
which test_undo_link_symbols left again (the fix agent's new defect 3), I removed.
`/home/analog/gopwx` is gone. `/home/analog/gb15` shows only its marker file.

## Time

Start 13:56, end about 14:16 by the machine's clock, inside the box of 45 minutes. One heavy
process at a time throughout; the neighbour suites ran as one chain while I wrote the
records.
