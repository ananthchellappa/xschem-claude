# Receipt — crew H, verify: issue 1923 (a netlist keeps the selection on the sheet shown)

Verify agent of crew H, night of 2026-12-06, on `/home/analog/gopw` at `660f9cafb` (clean,
built; `make -C src -n` names no compile). Base build `/home/analog/gb15`, run and not
edited. Probes and logs: `/home/analog/gbs15/H/`, every file of mine prefixed `v_`, every
log written through an absolute path (`v_run.sh`, `v_vg.sh`, `v_netcmp.sh`). Everything ran
through `nice -n 15 ionice -c 3`, one process at a time; xschem ran through
`gated_xschem.sh` and `run_suites.sh` under `env -u DISPLAY AUDIT_DISPLAY=private` (a
private Xvfb with openbox from `:200`, or `--nogui`), and under valgrind without a display
with a HOME inside the probe folder. Never `:0`, `:99` or the user's screen. I changed no
product code and no suite; this file is my only write in the clone. The full regression
was not run. The throwaway copy `/home/analog/gopwx` was made twice (one build each) and is
removed.

## One blocker

**ASE-L's Netlist > Recreate and Netlist and Run, pressed in the session window while the
design window shows the design's own level, still unselect everything**, with the state
as `ase::state_default` gives it (an `op` analysis, "Save device OP parameters" on, which
is the default since issue 0927). The netlist itself keeps the selection; the by-product
right behind it does not: `ase::netlist_in_place` calls `ase::op_cards_capture`, which
calls `op_annot::save_cards`, and that proc starts with `xschem unselect_all` and walks
the hierarchy with `select instance` and `descend`.

- `v_p2.tcl` (`v_p2_gopw.log`), the doors `ase::ui::do_netlist_recreate` and
  `ase::ui::do_run`, both undo engines: at the design's level 8 selected, 0 after
  Recreate (952 pixels differ), 0 after Netlist and Run; the move after it moves nothing.
  From a lower sheet the same doors keep the three selected objects (0 pixels after
  Recreate), because there `ase::with_design_current` parks the selection as a value
  around the whole script.
- `v_p2b.tcl`: every `xschem` call that changes the count of selected objects is written
  down. Six selections (the eight kinds, one instance, one wire, one pin, one rectangle,
  two instances), two rounds each: every time `unselect_all` inside `op_annot::save_cards`
  is the call that takes them.
- `v_p2c.tcl`: Recreate, Recreate, Run, Recreate, Run in a row. With OP saving on: 2
  selected, 0 after, five of five. With `save_op_params 0` in the state: 2 after, five of
  five.
- The size of the cure, measured without a product change (`v_p2d.tcl`): the selection
  parked as a value around `ase::op_cards_capture` (`xschem selection_park`,
  `selection_unpark`, six lines of Tcl in a wrapper of the probe) gives 2 selected after
  each of the five presses. `v_p6.tcl` (the `V6c` lines), with the eight kinds and both
  undo engines: the selection is the same, and 2830 pixels differ right after the door, 0
  after the next redraw. The walk of `save_cards` draws the sheet with the selection off
  it, so the cure needs the one draw `netlist_sel_back()` makes.

Why the suite is green: band R reaches the design's level through
`ase::with_design_current $TOP [list netlist_to r.top]`, a script of its own, so
`ase::netlist_in_place` and its by-product are never run there. The row to add presses
`ase::ui::do_netlist_recreate` and `ase::ui::do_run` at the design's level with the
default state. The tip-of-the-day question `netlist-keeps-selection` names "Netlist and
Run" among the doors that keep the selection; today that is false at the design's level.

One line of `v_p2.tcl` reads the other way: there the one instance Find in design had
selected on the top sheet stayed selected over a Recreate. `v_p6b.tcl` repeats it on a
sheet as loaded, with nothing and with the eight kinds selected before Find, and after a
run: the instance is gone in all three, by the same arm (`ase::netlist_in_place`, then
`save_cards`). In `v_p2.tcl` two moves and their Undos came before that Find; I did not
chase which state of the sheet makes the capture leave its walk out.

## What holds

**The promise at the editor's own doors, on a display** (`v_p1.tcl`, `v_p1_gopw.log`,
`v_p1_gb15.log`). Selected: an instance, a wire, a text, a rectangle, a line, an arc, a
pin of an instance and the two right points of the polygon. Doors: the `n` key and Shift-N
through `xschem callback`, the menubar's Netlist entry, the toolbar's Netlist button (both
invoked), and the verb on its three roads. Five formats, both undo engines: 70 cases. In
the clone 70 of 70: the same selection (kinds, places, first-selected object, `ui_state`),
0 pixels differ, the modified flag as before, a move then moves exactly what the same
selection moves with no netlist before it, the first Undo takes that move and the second
takes the edit made before the netlist, no file of the fixture written, no modal box. On
the base build 0 of 70.

**Netlists that fail** (the second half of `v_p1.tcl`): a netlist directory that cannot be
written, a symbol with no schematic (the alert answered by a stand-in that counts: 30
boxes, all "Unable to open file"), a symbol whose pins are not its schematic's (the ERC
stop, the Netlist button red). 150 cases, five formats, both engines, five doors: the
selection is the same in 150 of 150 and the window is at level 0. Twenty of them showed
272 pixels of difference; that was my probe (see "A lesson" below), and with the key
events given at an empty corner the same cases show 0 (`v_p1c.tcl`). Base: 98 of 150 lose
the selection.

**A second window on the same design, both idle** (`v_p4.tcl`, `v_p4_gopw.log` with the
tabbed interface off, `v_p4t_gopw.log` with it on): two objects selected in the first
window, the eight kinds in the second; a netlist in the second, then one in the first;
`n`, Shift-N, the menubar, the verb hierarchical and current level; SPICE and Verilog; both
engines. 20 of 20 and 20 of 20: each window keeps its own, the netlist ends in the window
it was asked in, 0 pixels, the move after it takes the eight.

**ASE-L from a lower sheet, with the simulation** (`v_p2.tcl`): Recreate and Netlist and
Run pressed with three objects selected on the block's sheet (an instance, a wire, a pin);
the netlist is written, the run starts and ends (`ngspice` of PATH,
`/home/analog/.local/bin/ngspice`; `done=1`), the selection is the same right after the
door and after the run's end. 48 pixels differ after the run's end with the same
selection; I take that for what the run draws and did not look. Find in design: first use
on the top sheet, a Recreate, Find next goes into the block; base stops at "the element
found last is not the one selection".

**A selection that is one pin and nothing else** (`v_p5.tcl`): kept, six of six.

**The bytes** (`v_net.tcl`, `v_netcmp.sh`, `v_net/verdict.txt`), a sample of my own: five
examples (poweramp, mos_power_ampli, cmos_example, LCC_instances, rom8k) and five benches
(tb_bandgap_opamp, tb_charge_pump, test_comparator, test_carry_lookahead, LACG), five
formats, three roads, both undo engines, with a selection standing that is not
"everything" (every other instance, every third wire, the first text): 300 netlists per
run. Base with the selection standing against the clone with it, and against the clone
with nothing selected: 0 lines differ, no empty file. In the clone the selection is the
same after 300 of 300; on the base after 84.

**Memory** (valgrind without a display, `--leak-check=full`, one at a time).
`v_vg1.tcl` (`v_vg1.log`, `v_vg1.vg`): 175 objects selected on poweramp, three roads, SPICE
and Verilog, both engines (175 after each); the fixture's eight kinds, the value of
`selection_park` put back; eight values it did not give; 80 netlists that fail. No invalid
read or write, no block of the parking lost. `v_vg3.tcl` (`v_vg3.vg`): the netlister comes
back with another window's context current, by the suite's stand-in, which runs without a
display too (a second context exists there, `v_w0.tcl`): eight cases, current level and
`-internal`; the other window's two objects untouched, the asked window left with
nothing, no invalid access, nothing of the parked block lost. The reproduction
`/home/analog/gbs15/D/v_rrd_cut.tcl` needs a display (`winfo`, the alert), and the brief
allows valgrind without one only, so the abort itself was not run under valgrind; the
stand-in is what I have.

**A gesture under way is exactly as before** (`v_p3.tcl`, `v_p3_gopw.log`,
`v_p3_gb15.log`, `v_p3_diff.txt` empty): 132 cases, base and clone print the same lines.
The table is under "For the close pass".

**The fix agent's breaks**: I read `x1_gui.log` and `x2_gui.log` and did not repeat them.

## Guards taken out (the throwaway copy)

Six at once, `v_makex1.log` (no warning), the suite on both arms (`v_x1_gui.log`,
`v_x1_nogui.log`):

- (k) Shift-N's `netlist_sel_back(sel_kept)` out: "D Shift-N by its key ..." reads
  `{1 8 0 3167}` four times. On the arm without a display no row turns red (93 pass): the
  Shift-N door has no row there.
- (h) the sheet-and-level test of `netlist_sel_back()` out: no row.
- (i) the `ui_state` word given back (the line that keeps what the window is doing now):
  no row.
- (l) `rebuild_selected_array()` at the head of `netlist_sel_keep()` out: no row.
- (p) a six-element value of `selection_park` refused: no row. In the copy the value is
  refused (`v_x2.tcl`, `v_x2_gopwx.log`); in the clone it gives 7 of the 8 back.
- (r) the bounds of the polygon index in a value out: no row. In the copy a value whose
  index is past the end ends the program with signal 11; in the clone it is refused.

Rows for the two the brief names, tried: `v_x3.tcl`, in the clone (`v_x3_gopw.log`) and
in a second build of the copy with only (h) and (i) out (`v_makex2.log`,
`v_x3_gopwx.log`), both undo engines.

- (h) A top sheet and a block with the same counts of objects (else the population test
  of `hier_sel_unpark()` hides the guard), the eight kinds selected on the top sheet, a
  current-level netlist, and band W's stand-in descending into the block instead of
  switching windows. Clone: the netlist comes back on the block's sheet at level 1 with 0
  selected. Guard out: 8 selected there, the top sheet's flags written onto another
  sheet's objects.
- (i) Two objects selected, a current-level netlist, the stand-in pressing `w` on the
  canvas while the netlist runs. Clone: `ui_state` 8 before, 1 inside, 9 after (the wire
  and the selection). Guard out: 8 after, the wire the window had started is forgotten.

## The fix agent's defects

1. `xschem netlist` drops the tEDAx driver's answer: **confirmed**, base and clone
   (`v_vg1.log`, the `VG1B rodir` lines: 1 in four formats, 0 in tEDAx). The dispatcher
   calls `global_tedax_netlist(hier_netlist, alert);` with no `err =`. One line, and the
   suite's "F fixture" row leaves tEDAx out by a comment.
2. A current-level Verilog or tEDAx netlist keeps its `subckt_table`: **confirmed** by
   valgrind: 1,518,096 bytes in 6 blocks from `global_verilog_netlist`, 506,032 in 2 from
   `global_tedax_netlist` (253,016 each, `str_hash_init`). Both free the table inside
   `if(global)` only. Two lines.
3. Hidden selection flags on the memory engine when a gesture was under way:
   **confirmed** in the clone (`v_m5_gopw.log`, the fix agent's `m5.tcl`: 3 selected after
   one more click, 1 on the disk engine). A netlist that refuses while a gesture is under
   way takes the case away.
4. `xschem move_objects dx dy` with nothing selected sets the modified flag:
   **confirmed**, base and clone (`v_d4.tcl`: 0 to 1, the sheet the same). An early return
   in the `move_objects` branch; not on this stage's road.

## For the close pass: the netlist that refuses while a gesture is under way

What each road does today, base and clone alike (`v_p3.tcl`; two objects selected before
the move, the copy and the wire):

| under way | hierarchical, `-internal`, `n`, Shift-N, menubar, ASE-L Recreate | SPICE `-nohier` | Verilog `-nohier` |
|---|---|---|---|
| a move | ended, unselected, netlist written | left alone | ended, unselected |
| a copy | ended, unselected, netlist written | left alone, the copy lands | ended, unselected |
| a placement | torn down by `leave_placement_for()`, netlist written | the same | the same |
| a wire being drawn | ended, unselected | left alone, the wire lands | ended, unselected |
| a selection box | left alone (nothing is selected), netlist written | the same | the same |

Every one of the 130 cases writes its netlist. What a refusal changes:

- **ASE-L.** `ase::netlist_in_place` deletes the last netlist before it calls
  `xschem netlist -noalert`, and reads only whether the file exists. A refusal leaves no
  netlist and the sentence "ase: netlist not produced", which names no cure: Netlist and
  Run pressed while a move hangs in the design window stops there, where today it runs.
  The refusal's own sentence has to reach the CIW, and the old netlist should not be
  deleted before the netlister agreed to run. Find in design
  (`ase::ui::var_find_netlist_write`) would say "the netlister wrote no file".
- **`op_annot::_oracle_run`** tests only whether a deck exists.
- **The two `xschem netlist -keep_symbols -noalert` calls of `xschem.tcl`** (the cell
  view) read no answer: a refusal there is silent.
- **A script.** `xschem netlist` answers 0 or 1 (or the info text under `-messages`). A
  script that does not read the answer goes on to simulate the netlist that was there
  before. The stock Simulate button makes no netlist and is not touched.
- **The window that idles with a word of `ui_state`.** With the user's option
  `persistent_command` on, the window stands at `ui_state` 1 after a wire was drawn and
  ended by its click, until Esc (`v_p3`, the `V3I` lines; `v_p5.tcl`). A refusal by "any
  word beside SELECTION" refuses every netlist of that user. With `infix_interface` off,
  the `w` key and no click yet give 65536, a word the test of `xschem hier_instances` does
  not hold.
- **Issue 0263.** The comment in the `netlist` branch records a decision not to end a
  wire or a shape being drawn ("Ending an in-flight draw on every `n` would be
  user-visible harm"). That holds today only when nothing is selected: with two objects
  selected the hierarchical netlist ends the wire (`ui_state` 9 to 0). A selection box
  alone lives through every netlist today.
- **The placement.** `leave_placement_for("Netlist")` and `leave_merge_for("Netlist")`
  tear a placement down and the netlist runs; `test_placement_preview_doors` holds that.
  A refusal placed before them turns those rows red.
- **The suite and the question.** Band G holds today's behaviour and the question's proof
  holds the literal `if(xctx->ui_state & ~SELECTION) return NULL;`.

## Findings

- **blocker** — ASE-L's Recreate and Netlist and Run at the design's own level unselect
  (above). `v_p2.tcl`, `v_p2b.tcl`, `v_p2c.tcl`; cure measured in `v_p2d.tcl`.
- **should** — no row presses ASE-L's doors at the design's level; band R is green with
  the by-product left out. Same probes.
- **should** — the question `netlist-keeps-selection` names Netlist and Run.
- **should** — guards no row holds: h, i, l, p, r above, and Shift-N's door on the arm
  without a display. `v_x1_gui.log`, `v_x1_nogui.log`, `v_x2.tcl`.
- **should** — with `persistent_command` on, or a menu command waiting for its click, the
  selection is not parked and the netlist unselects as before (`v_p5.tcl`: 9 to 0 and
  65544 to 0, 2 selected to 0, by `n`, Shift-N and the verb). The issue's limit speaks of
  a gesture; this window is idle.
- **should** — defects 1 and 2 above are on the road of every netlist of this stage and
  cost one and two lines.
- **note** — defects 3 and 4 above.
- **note** — the base build left one step too many in the undo history after a
  current-level SPICE netlist with something selected (an edit, the netlist, a move, two
  Undos: the edit is still there; `v_p1d.tcl`, `v_p1d_gb15.log`). In the clone the two
  Undos take both. Cured in passing; I did not look for the cause.
- **note** — band W's `skip:` line says there is one window only without a display; a
  second context exists there and the stand-in runs (`v_w0.tcl`, `v_vg3.tcl`).
- **note** — in `v_p3` a move under way over a SPICE `-nohier` netlist ended on its click
  with the sheet as it was and the modified flag set, base and clone alike. The control
  (`v_p6.tcl`, the `V6a` lines) lands the same move with and without that netlist. So
  something in `v_p3`'s own set-up (the session window open, an `update` before the
  click) is the cause, not the netlist; I did not find which.

## A lesson from my own probe

`xschem callback .drw 2 0 0 <key> ...` puts the pointer at the window's corner. On a
sheet zoomed to its full extent an object lies there, and the next draw gives it the
look of the object under the pointer: 272 pixels in my case, with or without a selection
(`v_p1b.tcl`). The suite's Shift-N row gives its key at `0 0` too; it is green because
the rectangle there is selected.

## Suites I ran

Without a display (`v_o_nogui.log`, 5 of 5): `test_netlist_keeps_selection_1923` 93 with
4 `skip:` lines, `test_undo_selection`, `test_ase_netlist_display` 5,
`test_startup_quiz` 326, `test_issue_stamp` 102. On the private Xvfb (`v_o_gui.log`, 5 of
5): `test_netlist_keeps_selection_1923` 106, `test_walks_leave_window_1916` 160,
`test_ase_find_var_1909` 296, `test_ase_netlist_display` 6, `test_undo_selection`. No
timeout. The fix agent's own runs are all later than its last build (01:46) and its last
edit of the suite; I did not rerun the golden cases (`tests/headless/run.sh`, its
`o_gold.log` of 01:49) nor the fences of the registration lists.

## Not measured

- The abort of issue 1919 under valgrind (it needs a display).
- The picture while a long netlist runs: the selection is off the sheet until the netlist
  ends. For the user's eyes.
- ASE-L's doors with a gesture under way: Recreate only, SPICE only.
- The golden cases, as said.

## Decisions that are the user's

1. The refusal while a gesture is under way is decided by the driver; what is the
   user's inside it: whether a window idling in the persistent wire command counts as a
   gesture, and whether a wire being drawn with nothing selected, which a netlist leaves
   alone today by the ruling of issue 0263, is refused too.
2. Whether "Save device OP parameters" may walk the hierarchy in the design window at
   every netlist of ASE-L at all, or only its unselecting is cured.
3. The fix agent's second one stands: the selection is off the picture while the netlist
   runs.

## Time

02:03 to 02:27 by the clock, inside the box of 40. The load was 9 to 10 throughout and no
run came near its bound, so nothing was repeated with a longer one.
