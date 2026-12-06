# Receipt — crew H, fix: issue 1923 (a netlist keeps the selection on the sheet shown)

Fix agent of crew H, night of 2026-12-06, in `/home/analog/gopw` on top of `432ac6b13`. Base
build `/home/analog/gb15` (`63d9e547f`), run and not edited (one slip, below). Probes and
logs: `/home/analog/gbs15/H/`. Every build, suite and probe ran through `nice -n 15 ionice
-c 3`, one heavy process at a time; xschem ran through `run_suites.sh` and
`gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private` (a private Xvfb with openbox,
from `:200`), and in three other forms, each without the user's display: the golden cases
(`env -u DISPLAY tests/headless/run.sh`, which starts xschem with `--nogui`), one valgrind
run (`env -u DISPLAY HOME=<a folder of mine> valgrind -q ./src/xschem --nogui ...`), and
the driver-shaped runs (arm h under `env -u DISPLAY`, arm d under `xvfb-run -n 380`).
Never on `:0`, `:99` or the user's screen. Nothing is committed. The full regression was
not run. The throwaway copy `/home/analog/gopwx` was made and is removed.

The user's ruling, not reopened: "A netlist keeps the selection everywhere".

## Part 1: what was measured before anything changed

`m1.tcl` (`m1_gb15.log`, `m1_gopw.log`): a three-sheet fixture in the probe folder; on the
top sheet one object of each of eight kinds selected (an instance, a wire, a text, a
rectangle, a line, an arc, a polygon, a pin of an instance); `xschem netlist -noalert` in
each of the five formats on each of the three roads, on both undo engines: thirty cases.
Each case also writes the same netlist with nothing selected and compares the bytes.

On the base build:

- hierarchical and `-internal`: 8 selected before, 0 after, `xschem get ui_state` 8 to 0,
  in all five formats on both engines;
- `-nohier`: 0 after in Verilog and VHDL; **8 after in SPICE, Spectre and tEDAx** (their
  drivers unselect only inside `if(global)`). Shift-N unselects in every format, the key
  does it itself before the driver (`callback()`);
- the netlist with the selection is the same bytes as the one without, 30 of 30.

Why the drivers unselect, by reading: each `unselect_all(1)` of the five
`global_*_netlist()` stands right before a `remove_symbols()` and a `pop_undo(2, 0)` or
`pop_undo(4, 0)`, the sheet cleared and read back; the selection names objects by their
place in arrays that are freed. Who reads the selection while a netlist is made:
`verilog_netlist()` and `vhdl_netlist()` print only the selected instances when
`xctx->lastsel` is not zero, and both drivers unselect before their first call of it (the
sub-sheets they load later have nothing selected); `prepare_netlist_structs()` ends on
`rebuild_selected_array()`, which only counts. Nothing else on the road reads `.sel`,
`sel_array` or `lastsel`: none in the five netlister files beside those two, none in
`token.c` and `node_hash.c`, none in the bodies of `get_additional_symbols()`,
`auto_spec_begin()`, `auto_spec_end()`, `sym_vs_sch_pins()`, `traverse_node_hash()`,
`propagate_hilights()`, `draw_hilight_net()`, `record_global_node()`; the readers in
`hilight.c` and `check.c` are commands of the user (`hilight_net()`, `logic_set()`,
`break_wires_at_pins()` and their like), which a netlist does not call.

**Found by this measurement, on the base build with the memory undo engine** (`m2.tcl`,
`m2_gb15.log`): after a hierarchical netlist `xschem get lastsel` says 0, and the user's
next click on one more instance gives 8 selected: the instance and seven of the eight
objects that were selected before the netlist (all but the pin). The memory engine's
snapshot is a copy of the objects with their `.sel`; the netlister pushes it before it
unselects, and both `pop_undo()` bring the flags back while `lastsel` stays 0. On the disk
engine the same click gives 1. `m4.tcl` (`m4_gb15.log`): until that click, Delete and a
move take nothing on both engines. In the clone the click gives 9 on both engines (the
eight and the new one): the snapshot is taken with the selection parked.

A move under way (`m1.tcl`, the `M1MOVE` lines): base build, `xschem move_objects start`,
then the netlist. Hierarchical: `ui_state` 40 to 0, nothing selected, the move's end moves
nothing. `-nohier` (SPICE): `ui_state` stays 40, the move's end moves the instance. The
clone prints the same four lines.

## What I changed

`src/spice_netlist.c`. New `Netlist_sel`, `netlist_sel_keep()`, `netlist_sel_back()` with
the block of comment that says what the drivers need the selection off for. `keep` answers
NULL when nothing is selected or when `xctx->ui_state` holds more than `SELECTION` (a
gesture under way); else it parks the selection with `hier_sel_park()` and notes the
context (`xctx`), the level, the sheet and `draw_count`. `back` puts the selection back
with `hier_sel_unpark()` only when `xctx` is the context noted and shows the same sheet at
the same level, gives back only the `SELECTION` word of `ui_state`, and calls `draw()` once
when `draw_count` moved in between; else it frees what was parked (`hier_sel_free()`).
`Hier_sel` got `pts`, `npts`, `polys`: `hier_sel_park()` copies the `selected_point` array
of every polygon of which only some points are selected, `hier_sel_walk()` (two more
arguments) gives them back when the polygon still has as many points, `hier_sel_free()`
frees them. `selection_park()` writes them as a seventh element of its value,
`selection_unpark()` reads six or seven elements.

`src/scheduler.c`, the `netlist` branch: `sel_kept = netlist_sel_keep()` after
`leave_placement_for()`, `leave_merge_for()` and `sim_buttons_keep()`, right before the
driver; `netlist_sel_back(sel_kept)` right after it. The help text of `netlist` and of
`selection_park` (also in `doc/xschem_man/developer_info.html`).

`src/callback.c`, the Shift-N key: the key's `unselect_all(1)` runs only when
`netlist_sel_keep()` answered NULL; `netlist_sel_back()` after the driver and after the
alert for a directory that cannot be written.

`src/xschem.h`: the two declarations.

`src/startup_quiz_bank.tcl`: question `netlist-keeps-selection` (tf, kind `myth`, answer
false, topic Hierarchy, which had four). A false one on purpose: row A11 of
`test_startup_quiz` wants at least a third of the true/false questions false, and one more
true question would have left that row on its edge (23 of 69).

`tests/headless/test_netlist_keeps_selection_1923.tcl` (new), registered in `hcases` and
`dcases` of `tests/run_regression.tcl` before `headless/test_no_untitled_litter`, with a
note under each list.

`doc/claude/issues/1923-a-netlist-keeps-the-selection-on-the-sheet-shown.md` (new;
`ISSUE-STAMP: ok (0 problems)`), `doc/claude/specs/ase_l.md` (the paragraph "A netlist
keeps the selection on the sheet shown", and two sentences that said a netlist unselects
or that a partly selected polygon comes back unselected), one sentence each in issues 1909
and 1916 (the polygon limit, lifted), `doc/claude/TEST_LESSONS.md` (three lessons in
section 1, two in section 6).

Not changed: the five drivers themselves (their `unselect_all()` calls stay and find
nothing to do), `xinit.c`'s batch netlist (`xschem -n`: nothing is selected there),
`ase.tcl`, `ase_window.tcl`.

## Decisions I took inside the stage, and why

- **At the two doors, not inside the five drivers.** Each driver has two returns; the
  doors have one way in and one way out, so a failed netlist is covered by construction.
- **Nothing parked while a gesture is under way.** Parked, the move survives a
  hierarchical netlist at the level of the flags (break b below: `ui_state` 40 and the
  instance selected after it), but the sheet under it is cleared and read back, and what
  the move holds about its objects (the fluid snapshot, its own counts) was not looked
  at. So that case is left exactly as it was, held by band G, and written down as Open 1
  of the issue. It is the user's to rule (below).
- **The polygon's points.** The limit of `hier_sel_walk()` ("a polygon of which only some
  points were selected comes back unselected") would have made SPICE `-nohier`, which
  kept such a polygon before, lose it. It is lifted in the parking itself, so the list,
  the print, `hier_instances`, the round trip and Find have it too, and the value of
  `xschem selection_park` carries the points.
- **The draw.** The netlister draws the sheet during its top-level pass
  (`redraw_hilights()`), on the base build too. With the selection parked that picture
  shows nothing selected, so `netlist_sel_back()` draws once when a draw ran in between.
  Without it the window showed the sheet without its selection until the user's next
  redraw (break d: 2611 pixels).

## The suite, red first

`tests/headless/test_netlist_keeps_selection_1923.tcl`. In the clone: without a display
ALL PASS, 93 checks, 4 `skip:` lines (bands D and W and the count of modal boxes); on the
private Xvfb ALL PASS, 106 checks, no `skip:` line (`s_nogui_5.log`, `s_gui_5.log`;
through `run_suites.sh` on both arms: `o_nogui.log`, `o_gui.log`). Started as the
regression driver starts a case (`h_t1.sh`, a copy of `/home/analog/gbs15/E/e_t1.sh` that
writes into my folder, with `h_xs.py`, the list given by its absolute path): arm h
`T1-PASS banner=1` 93 checks, arm d `T1-PASS banner=1` 106 checks, no new file in the
tree, in the start folder or in the log folder (`e_t1_h1.txt`, `e_t1_d1.txt`). The suite
sets `::autosave_backup 0`, works on a fixture in its scratch folder and replaces
`alert_` and `tk_messageBox` by counters.

The same file run by the base build (`base_nogui.log`, `base_gui.log`): without a display
60 FAILED (33 passed), on the private Xvfb 67 FAILED (39 passed). Rows that are green on
the base build too, and why they are there:

- the fixture rows;
- "K ... nohier" for SPICE, Spectre and tEDAx on both engines: those drivers did not
  unselect on that road (the row holds that the parking does not lose what was kept);
- "K the netlist ... is the same bytes" on both engines: the control of part 1;
- "U ... the Undo after that takes the wire": the undo history was right before;
- "F a netlist directory that is there and cannot be written" and "that cannot be made":
  the drivers return before they unselect, or are not started. They hold the road
  park, early return, unpark;
- band G, both rows: a gesture under way is as before, on purpose;
- "W the window the netlister ended in keeps its own selection": the base build parks
  nothing; the row is red only with the context test taken out (break c);
- the rows of band E about files.

Breaks made on purpose in the throwaway copy, rebuilt, the suite on the display arm:

- `x1_gui.log`, four guards out at once, 10 FAILED:
  (b) `if(xctx->ui_state & ~SELECTION) return NULL;` out: "G the limit ..." reads
  `{40 1} {40 1}`;
  (d) the `draw()` of `netlist_sel_back()` out: the four D rows (2611 pixels differ right
  after the netlist, 0 after the next redraw, one draw fewer) and the Shift-N row (3167);
  (g) the seventh element of the value not written: the two "P `xschem selection_park`"
  rows and "R Find in design's hold";
  (c) `xctx == k->ctx` out: "W the window the netlister ended in keeps its own selection"
  reads the other window's eight objects.
- `x2_gui.log`, two more, 14 FAILED:
  (e) the points not given back by `hier_sel_walk()`: the twelve P rows (netlist,
  `selection_park`, `list_hierarchy`, both engines) and "R Find in design's hold";
  (f) the Shift-N key unselecting as it did: the Shift-N row.

No row holds: the test for the sheet and the level in `netlist_sel_back()` (I know no road
that ends in the same context on another sheet), and that only the `SELECTION` word of
`ui_state` is given back.

## Part 3: the netlists are the same bytes

`h_net.tcl`, `h_netcmp.sh`, `h_netpost.sh` (the stage A verifier's `v_net.tcl` with one
thing more: with `V_SEL=1` everything on the sheet is selected before each netlist, and
the count before and after is written down). Three runs per set: the base build with
nothing selected, the clone with nothing selected, the clone with everything selected.
Every schematic of `xschem_library/examples` (56) and every bench of
`sky130A/xschem_libs/sky130_tests_ase` (48), five formats, three roads: 840 and 720
netlists per run, none empty.

Result, with the final build (`h_net/verdict.txt`, `h_net/verdict_post.txt`; a first pass
with the build before the last small change, `h_net_first/`, gave the same):

- base, nothing selected, against clone, nothing selected: 840 and 720 netlists, 0 lines
  differ;
- base, nothing selected, against clone, everything selected: 840 and 720 netlists, 0
  lines differ;
- clone against itself, nothing selected and everything selected: 0 lines differ;
- in the clone with everything selected the count of selected objects after the netlist
  is the count before it in 840 of 840 and 720 of 720 netlists.

Beside that, `m1.tcl`: the thirty netlists of the fixture (two engines) are the same
bytes on the base build and in the clone, and the same with and without the eight
selected objects (`diff -r` of `m1_gb15/net` and `m1_gopw/net` after the paths are made
equal: nothing).

What names a run is taken out before the comparison: the tree's path, the run's output
folder (a deck holds `.include <netlist dir>/...`: two examples) and the run's throwaway
HOME (`pre_osdi <home>/.xschem/...`: two benches). The base tree holds an autosave file
`sky130A/xschem_libs/sky130_tests_ase/test_inv/schematic/test_inv~.sch` dated 2026-12-05
01:50 (not of this stage; the close of issue 1919 lists it); its fifteen netlists exist on
the base side only and are left out.

The committed golden cases (`tests/headless/run.sh`): `== HARNESS: PASS ==` (`o_gold.log`).

## Part 4: the roads that park the selection themselves

By construction: `xschem selection_park` clears the flags, `lastsel`, the `SELECTION` word
and the pin selections, so `netlist_sel_keep()` answers NULL behind it. Band R: on the
design's own level (no round trip) the eight objects are selected after
`ase::with_design_current`; from a lower sheet the netlist runs on the top sheet with
nothing selected there and the block's three objects are back; Find's hold, `xschem
netlist -internal`, the release: 0 selected while held and after the netlist, then the
same six objects (parts and a pin) and the same stretch at the next move.

## Issue 1919, Open 1 (a netlister that ends in another window's context)

Not cured, as asked. How this stage behaves there:

- By reading: `netlist_sel_back()` compares `xctx` with the context it parked in. When
  they differ it writes nothing into the context it finds and frees the parked block (the
  flags, the pin arrays whose ownership had moved to it, the polygon points, the sheet's
  name). Nothing is freed twice: `hier_sel_park()` sets the instances' `pin_sel` to NULL
  when it takes them. The window the netlist was asked in is left with nothing selected,
  as before this stage.
- By a stand-in, band W of the suite (display arm): two windows on the same sheet, the
  Tcl proc `netlist` (which the driver calls before it returns) replaced by one that
  leaves the other window current. The other window keeps its own selection; with the
  context test out it gets the eight objects of the netlist's window (break c).
- By the reproduction, in the throwaway copy with the final code:
  `/home/analog/gbs15/D/v_rrd_cut.tcl` as it is (`h_rrd_a.log`) and with one object
  selected in the netlist's own context before the netlist (`h_rrd_b.log`, `ui_state` 8,
  so the selection was parked), `timeout 120`: both end with `free(): invalid pointer`,
  exit 134, as today. The abort is in the driver's tail, before `netlist_sel_back()` is
  reached, so this stage neither helps nor adds to it.

## What the parking keeps allocated

`m6.tcl` with `-d 3 -l <log>` and `src/track_memory.awk`: rounds of a selection of whole
objects, of parts and of a pin; a SPICE netlist on four roads (hierarchical, `-nohier`,
`-internal`, into a directory that cannot be written), a hierarchical Verilog and VHDL
one; the selection parked as a value and put back; the hierarchy list; on both undo
engines. One round and four rounds end on the same figures: 42 pointers, 883 bytes, which
is what a session that only loads the sheet ends on (the figure of the stage A receipt).
The selection was the same after 14 of 14 and 56 of 56 steps. The same script under
`valgrind -q` without a display (`m6_valgrind.log`): no error line, exit 0.

The first form of that probe did grow, by 253016 bytes twice a round, and that is not the
parking: see new defect 2 below (`m7.tcl`, `m7_totals.txt`).

## Suites run

Without a display, through `run_suites.sh --nogui` (`o_nogui.log`, 9 of 9 passed):
`test_netlist_keeps_selection_1923` 93, `test_walks_leave_window_1916` 109,
`test_ase_find_var_1909` 184, `test_ase_netlist_display` 5, `test_startup_quiz` 326,
`test_issue_stamp` 102, `test_netlist_case_collision` 40, `test_netlist_log` (no count
printed), `test_placement_preview_doors` 210.

On the private Xvfb, through `run_suites.sh` (`o_gui.log`, 5 of 5 passed):
`test_netlist_keeps_selection_1923` 106, `test_walks_leave_window_1916` 160,
`test_ase_find_var_1909` 296, `test_ase_netlist_display` 6,
`test_placement_preview_doors` 212.

Also without a display (`o_nogui2.log`, 9 passed, 1 self-skip): the fences that read the
registration lists and the suites of the selection after an undo:
`test_registered_banner_1626` 10, `test_suite_watchdog_1403` 40, `test_home_isolation`
123, `test_no_untitled_litter` 21, `test_scratch_home_note` 22, `test_selflog_grep_guard`
391, `test_undo_selection`, `test_perform_action_undo` (self-skip: no Tk), and the two of
the brief once more after the last edit of the bank and the issue files. On the private
Xvfb (`o_gui2.log`, 3 of 3): `test_no_untitled_litter` 21, `test_perform_action_undo`,
`test_undo_selection`.

Those are the suites that name issue 1916 or a function I changed (`/usr/bin/grep -l` for
`hier_sel_walk`, `hier_sel_park`, `hier_sel_unpark`, `selection_park`, `selection_unpark`
gives the first three), the one `test_ase_netlist_*`, the two suites named after the
netlist, the suite of the placement doors (it rides `leave_placement_for()` in the same
branch and compares golden netlists), and the two the brief names. No suite timed out.

The build: `make.log` (everything recompiled after `xschem.h`), `make2.log`: only the
`discards 'const' qualifier` warnings of the base tree.

## Not measured, or not done

- The `n` key and the Netlist button were not pressed: both run `xschem netlist`, the
  branch the rows drive. Shift-N was pressed by its key.
- ASE-L's Netlist and Run and Netlist > Recreate at the design's own level were driven
  through `ase::with_design_current`, not through the session window's doors, and no
  simulation was run after them. The suite of issue 1916 presses those doors from a lower
  sheet and passes.
- A second window on the same design, both idle: not a row (band W is the abnormal
  case). By reading, the parking is per context.
- The tabbed interface: not run.
- A move under way was driven with `xschem move_objects start`; a placement and a paste
  under way are torn down by `leave_placement_for()` and `leave_merge_for()` before the
  parking, as before; no row of this suite (the placement suite passes).
- valgrind over a hierarchical netlist with a display: not run (the brief allows valgrind
  without a display only).

## Time

About 45 minutes by the clock (01:18 to 02:03), inside the box of 75. The machine's load
was between 5 and 11 the whole time; no suite came near its bound (the new suite takes a
few seconds on either arm), so no run was repeated with a longer timeout.

## Slips of mine

- The first red-first run was started with relative log names; my runner changes
  directory first, so two logs were written into `/home/analog/gb15` (`base_nogui.log`,
  `base_gui.log`) and one into the clone's root. I moved all three into the probe folder;
  `git status` of the base tree shows only its own marker file again. Nothing else was
  written there.
- That base run on the display arm sat in a modal box (the base build is the one before
  issue 1916 cured `-noalert` for a netlist directory that cannot be made). I ended it by
  the pid of my own `timeout` and gave the suite its counters for the two procs that
  raise a box.
- I edited the runner while a run of it was under way; `sh` then ran half a line of the
  new text (one error line, nothing started). Both are lessons in `TEST_LESSONS.md`.
- The driver-shaped run of arm h was started from a shell whose `DISPLAY` is the
  inherited one; the case itself runs under `env -u DISPLAY ... --nogui` (the script's own
  line), so nothing was opened there. The script prints the inherited value in its header.

## Decisions that are the user's

1. **A hierarchical netlist asked while a move or a copy is under way** still ends the
   gesture and unselects (Open 1 of issue 1923). Three ways: leave it; refuse such a
   netlist with a sentence ("drop the move first"), as `xschem hier_instances` refuses;
   keep the gesture alive over the netlist (the flags survive, break b; whether the move
   then ends right was not examined). Reproduction: band G of the suite, or
   `m1.tcl`'s `M1MOVE` lines.
2. **For the user's eyes: the selection is off the screen while the netlist runs.** The
   netlister's own redraw shows the sheet with nothing selected, and the selection is
   drawn again when the netlist ends. On the fixtures that is milliseconds; on a design
   whose netlist takes seconds it is seen as the selection going away and coming back.
   Whether that is acceptable, or the netlister's redraw should wait, is a look.

## New defects, beside the stage (not cured, not filed)

1. **`xschem netlist` does not hand on what the tEDAx driver answers.** The dispatcher
   calls `global_tedax_netlist(hier_netlist, alert);` without `err =`, so a tEDAx netlist
   that cannot open its file answers 0 (and, by reading, turns the Netlist button green).
   Reproduction:
   `xschem set netlist_type tedax ; xschem netlist -noalert <a directory that is there
   and cannot be written>/x` answers 0 where the four other formats answer 1 (the first
   run of band F, `s_nogui_1.log`: `{0 0} {0 1}`). The Shift-N key does read the answer.
2. **A current-level Verilog or tEDAx netlist keeps a table of 253016 bytes, every time.**
   `global_verilog_netlist()` and `global_tedax_netlist()` free their `subckt_table` only
   inside `if(global)`. Measured with nothing selected, on the base build and in the
   clone alike (`m7.tcl`, `m7_totals.txt`): after one `xschem netlist -nohier` 253899
   bytes are left, after four 1012947; SPICE, Spectre and VHDL leave 883 after one and
   after four. By reading, Shift-N in those two formats does the same. The sibling stage A cured (a
   netlist that cannot open its file) is another return of the same functions.
3. **On the memory undo engine a netlist that unselects leaves the selection flags on the
   objects** (part 1 above). Cured by this stage for an idle window; still there when a
   gesture is under way, where the netlist unselects as before. `m5.tcl`, base build and
   clone alike: a move of two objects under way, a hierarchical netlist, 0 selected; one
   more click on another instance gives 3 selected on the memory engine and 1 on the disk
   engine.
4. **`xschem move_objects <dx> <dy>` with nothing selected sets the modified flag.** Base
   build and clone. Reproduction: `m4.tcl` on the base build, the lines "the next move
   took R1 from 200 0 to 200 0 modified=1" (nothing moved, the sheet says modified).
5. The base tree `/home/analog/gb15` holds the autosave file named under part 3. It is not
   mine and I left it; a comparison that globs the benches there meets it.
