# 1923 — A netlist keeps the selection on the sheet shown

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-06 fix=taken open=4`

Stage H of the batch `doc/claude/left_1915_batch/` (the repairs of issue 1915). It builds
the user's ruling of 2026-12-05 on Open 1 of issue 1916, in their words on the page of the
batch: **"A netlist keeps the selection everywhere"**. The measurements and the breaks made
on purpose are in `doc/claude/left_1915_batch/receipts/H-fix.md`; the verifier's attack is
in `receipts/H-verify.md` there, and the close pass that answers it in `receipts/H2-fix.md`.

## What the user met

A netlist asked on the sheet shown unselected everything: `xschem netlist`, the Netlist
button, the `n` key, Shift-N, and ASE-L's Netlist and Run and Netlist > Recreate when the
design window shows the design's own level (where `ase::with_design_current` makes no
round trip). Since issue 1916 the same netlist asked from a lower sheet through ASE-L gave
the selection back, so the two cases differed.

Measured on the build before (`63d9e547f`), one object of each of eight kinds selected (an
instance, a wire, a text, a rectangle, a line, an arc, a polygon, a pin of an instance),
each of the five formats on each of the three roads, on both undo engines:

- hierarchical and `-internal`: nothing selected afterwards, in all five formats;
- current level only (`-nohier`): nothing selected afterwards in Verilog and VHDL; all
  eight still selected in SPICE, Spectre and tEDAx (their drivers do not unselect on that
  road). Shift-N unselected in every format (the key did it itself before the driver).
- **With the memory undo engine the selection was not gone, only hidden.** After a
  hierarchical netlist the engine said nothing was selected, and the user's next click on
  one more instance selected that instance and everything that had been selected before
  the netlist (all but the pin): the netlister's own snapshot carried the selection
  flags, and the sheet came back with them.

## What the netlisters need the selection off for (part 1 of the stage)

The five drivers call `unselect_all(1)` before each `remove_symbols()` and
`pop_undo(2, 0)` or `pop_undo(4, 0)`: the sheet is cleared and read back, and the words of
the selection that name an object by its place (`xctx->sel_array`, `xctx->first_sel`,
`xctx->lastsel`, the pin selections of the instances) would name objects that are gone.
`global_spice_netlist()`, `global_spectre_netlist()` and `global_tedax_netlist()` do it
twice, inside their `if(global)` block only; `global_verilog_netlist()` and
`global_vhdl_netlist()` three times, the first before their top-level pass on every road.

Does anything read the selection while a netlist is made? Two places, and neither is
reached with something selected: `verilog_netlist()` and `vhdl_netlist()` print only the
selected instances when `xctx->lastsel` is not zero, and both drivers unselect before
their first call of it. `prepare_netlist_structs()` ends on `rebuild_selected_array()`,
which only counts. Measured: the netlist written with eight objects selected is the same
bytes as the one written with nothing selected, in each of the thirty cases (five
formats, three roads, two undo engines) on the build before and in the clone, and for
every example schematic and every bench of `sky130A/xschem_libs/sky130_tests_ase` with
everything on the sheet selected (the receipt has the figures).

## What was built

- `netlist_sel_keep()` and `netlist_sel_back()` (`src/spice_netlist.c`, declared in
  `src/xschem.h`): the selection is parked before the driver runs and put back when it
  has returned, over `hier_sel_park()` and `hier_sel_unpark()`, the pair the hierarchy
  list and the print use since issue 1916. The drivers' `unselect_all()` then finds
  nothing to do: it draws nothing, keeps the first-selected object and the pin
  selections, and leaves the user's `.selection.sch` where it is. `push_undo()` saves a
  sheet without selection flags. The flags go back by kind and place, whatever the
  driver answered: a netlist file that cannot be opened, a netlist directory that cannot
  be written, an ERC error.
- The two doors that reach the drivers with a window: the `netlist` branch of the
  dispatcher (`src/scheduler.c`), after `leave_placement_for()` and `leave_merge_for()`
  and around the driver only; and the Shift-N key (`callback()` in `src/callback.c`),
  where the key's own `unselect_all(1)` now runs only when nothing was parked.
- `netlist_sel_back()` puts the selection back only into the window's context it was
  taken from (`xctx` itself is compared), showing the same sheet at the same level; else
  the parked selection is freed. When a `draw()` ran while the selection was off the
  sheet (the netlister draws the sheet itself, `redraw_hilights()`), the window is drawn
  once so that it shows the selection again.
- `hier_sel_walk()`, `hier_sel_park()`, `hier_sel_unpark()` and `hier_sel_free()`: the
  parked selection carries the points of a polygon of which only some were selected
  (`Hier_sel.pts`, `npts`, `polys`). `selection_park()` writes them as a seventh element
  of its value and `selection_unpark()` reads a value with six or seven elements. This
  lifts the limit recorded under issues 1909 and 1916 ("a polygon of which only some
  points were selected comes back unselected") for every user of the parking: the
  netlist, `xschem list_hierarchy`, the hierarchical print, `xschem hier_instances`,
  ASE-L's round trip and Find in design.
- A tip-of-the-day question, `netlist-keeps-selection` (`src/startup_quiz_bank.tcl`), and
  the paragraph "A netlist keeps the selection on the sheet shown" in
  `doc/claude/specs/ase_l.md`.

The roads that park the selection themselves are unchanged and put nothing back twice:
ASE-L's round trip (`ase::with_design_current`, `ase::design_trip_home`) and Find in
design (`ase::ui::var_find_hold`, `ase::ui::var_find_release`) take the selection off the
sheet as a value before the netlister runs; `netlist_sel_keep()` then finds nothing
selected and answers NULL.

## The close pass (what the verifier found, and what was built for it)

**ASE-L's own doors still unselected at the design's level.** The promise above was true
of the netlist and false of the by-product right behind it: with "Save device OP
parameters" on, which is the default, `ase::netlist_in_place` calls
`ase::op_cards_capture`, that calls `op_annot::save_cards`, and its walk started with
`xschem unselect_all` (`descend` acts on the selection). Netlist > Recreate and Netlist
and Run asked while the design window showed the design's own level left nothing
selected. Built:

- `op_annot::sel_keep` and `op_annot::sel_back` (`src/op_annot.tcl`): the selection comes
  off the sheet as a value (`xschem selection_park`) with the window, the sheet, the
  hierarchy path and the level it was taken at, and goes back only there
  (`xschem selection_unpark`), followed by one redraw when the window draws. Nothing is
  parked when the engine says nothing is selected or when a gesture is under way (the
  test of `netlist_sel_keep()`).
- `ase::netlist_in_place` (`src/ase.tcl`) brackets its whole body with the pair: the
  netlist and both by-products. The netlister and the walk then find nothing selected,
  so the selection goes off the picture once and comes back once.
- `op_annot::save_cards` brackets its oracle netlist and its walk with the same pair, for
  the callers that do not pass ASE-L's door (the Create .save file command,
  `op_annot::write_save_file`). Behind the door's bracket it finds nothing to park; from
  a lower sheet the round trip holds the selection and neither bracket parks anything.
  One selection, one holder.

**A window that holds a word of `ui_state` while the user does nothing.** A menu command
that waits for its first click (`MENUSTART`; the `w` key with `infix_interface` off, the
menu's Insert wire) is idle for this purpose: `netlist_sel_keep()` parks beside that
word. The driver then meets what it meets when such a command waits and nothing is
selected, where its `unselect_all()` leaves `ui_state` alone, and `netlist_sel_back()`
gives the `SELECTION` word back beside the word the window holds. Measured on a display
(the probe `c_p5.tcl` of the close receipt): after `xschem netlist`, the `n` key and Shift-N the
two objects are selected, the command still waits, the next click starts the wire and
the one after it places it; the build before unselected and dropped the command.

**The answer of a tEDAx netlist, and a table kept.** The `netlist` branch of the
dispatcher dropped what `global_tedax_netlist()` answers, so a tEDAx netlist that could
not open its file answered 0 (and the Netlist button turned green); it is handed on now.
`global_verilog_netlist()` and `global_tedax_netlist()` freed their `subckt_table` inside
`if(global)` only, so every current-level netlist of those two formats kept it; it is
freed on that road too. Measured with the allocation log (`-d 3 -l`,
`src/track_memory.awk`): the receipt has the figures
before and after.

## Rows

`tests/headless/test_netlist_keeps_selection_1923.tcl`, registered in `hcases` and
`dcases` before `headless/test_no_untitled_litter`. Band K (the selection before and after
`xschem netlist`: five formats, three roads, both undo engines; and the bytes of the
netlist with and without a selection), U (the user's next action: one more object
selected, a move, Delete and Undo, the Undo of the last edit), P (a selection of parts:
one end of a wire and of a line, one side of a rectangle, two points of a polygon, after
a netlist, after `xschem selection_park` and `selection_unpark`, after `xschem
list_hierarchy`), F (a netlist that fails: a directory that cannot be written, one that
cannot be made, an ERC error), S (the user's `.selection.sch`), G (a move under way), R
(ASE-L's round trip from the design's level and from a lower sheet, Find's hold), W (on
a display, two windows on the same sheet: a netlister that ends in another window's
context, by a stand-in for the abort of issue 1919, puts nothing into that window), D (on
a display: the picture of the window before and after, the draws), E (nothing saved, no
autosave file, no modal box). Added by the close pass: A (ASE-L's own doors: Netlist >
Recreate at the design's own level with the OP capture on and off, the user's next
action after it, the capture called by itself, one holder per selection, a walk that
leaves the window on another sheet; on a display Netlist and Run to its end, the picture
and the draws, the door from a lower sheet, Find in design and then Recreate), I (a menu
command that waits for its click; the persistent wire command at rest; the limit with a
segment begun), H (the guards: the sheet-and-level test of `netlist_sel_back()`, the
`ui_state` word it gives back, a selection made with `fast`, a six-element value, and
the polygon index of a value, each call of the last in a process of its own,
`tests/headless/netlist_keeps_selection_child.tcl`), N (Shift-N by its key, on both arms).
Band W runs on both arms: a second context exists without a display too. Band F holds
the tEDAx answer.

## Limits

- **A gesture under way.** With a move, a copy, a placement, a drawing, a selection box
  or a zoom box under way (any word of `xctx->ui_state` beside `SELECTION`, `MENUSTART`
  and the three modes that wait for clicks until Esc, `NET_HILIGHT`, `NET_UNHILIGHT`
  and `DESEL_MODE`: `hier_gesture_under_way()`, the repairs after the review), nothing
  is parked
  and the netlist does what it did before: a current-level SPICE, Spectre or tEDAx
  netlist leaves the gesture alone and it ends where the user drops it; every other
  netlist ends the gesture and unselects (and, on the memory undo engine, leaves the
  hidden flags described above). Band G holds both, band A the same at ASE-L's door.
  See Open 1.
- **The wire command of `persistent_command` once a segment was placed.** The click that
  places a segment begins the next one at the same point (`new_wire()` with `PLACE` and
  no `END`): `STARTWIRE` stays up with a rubber band behind the pointer. That is the
  engine's word for a wire being drawn, the same word as a wire the user is in the
  middle of, so it is a gesture under way and is left as before (band I holds it). The
  command at rest, after Esc, holds no word of `ui_state` (`xctx->last_command` only)
  and is parked like any idle window.
- **Behind ASE-L's doors with the OP capture on, a menu command that waited for its
  click is ended.** The selection is kept; the capture's walk selects an instance and
  descends, and that ends the waiting command, with and without a selection (the same on
  the build before: `c_p5.tcl`, the `wait-wire nosel asel` line). With the capture off
  the command still waits. The net highlight, the net unhighlight and the deselect mode
  are ended by that walk in the same way; the selection is kept there too
  (`op_annot::sel_keep` names the same resting words as the engine since the third read
  of the repairs; band A holds both halves).
- While the netlist runs, the window shows the sheet with nothing selected: the netlister
  draws the sheet during its top-level pass, and the selection is off it then. It is
  drawn again when the netlist ends. On a design whose netlist takes seconds this is
  seen.
- The selection comes back by kind and place. A netlist does not change what the sheet
  holds; were the population another one afterwards, nothing would be selected
  (`hier_sel_unpark()`).
- The batch netlist of the command line (`xschem -n`) is not touched: it runs before any
  script and nothing is selected there.
- No row holds the `rebuild_selected_array()` at the head of `netlist_sel_keep()`: every
  selector reached from Tcl that was read either sets the `SELECTION` word itself (the
  `select` verb, with `fast` too) or rebuilds the array before it returns, so no door
  was found that reaches the netlist with flags on the objects and the engine's word
  not yet set.

## Open

1. **A netlist asked while a gesture is under way is not refused, and is not made to keep
   the gesture.** Decided by the driver on 2026-12-06: it stays exactly as on the build
   before (the 132 cases of the probe `v_p3.tcl` of the verify receipt print the same lines
   on both builds). A hierarchical netlist ends a move, a copy or a wire being drawn and
   unselects; a current-level SPICE, Spectre or tEDAx netlist leaves them alone; a
   placement is torn down first. For the next reader, what a refusal ("drop the move
   first") would break, from the verifier's list:
   - ASE-L. `ase::netlist_in_place` deletes the last netlist before it asks for a new one
     and reads only whether the file exists. A refusal leaves no netlist and the sentence
     "ase: netlist not produced", which names no cure: Netlist and Run pressed while a
     move hangs in the design window would stop there, where today it runs. Find in
     design (`ase::ui::var_find_netlist_write`) would say the netlister wrote no file.
   - `op_annot::_oracle_run` tests only whether a deck exists.
   - The two `xschem netlist -keep_symbols -noalert` calls of `src/xschem.tcl` (the cell
     view) read no answer: a refusal there is silent.
   - A script. `xschem netlist` answers 0 or 1; a script that does not read the answer
     goes on to simulate the netlist that was there before.
   - A user of `persistent_command`. After a wire is placed the window stands in
     `STARTWIRE` until Esc; a refusal by "any word beside SELECTION" refuses every
     netlist of that user. With `infix_interface` off a menu command that waits for its
     click is another such word.
   - Issue 0263. The `netlist` branch records the decision not to end a wire or a shape
     being drawn at every netlist; with nothing selected such a draw lives through the
     netlist today, and a selection box does always.
   - The placement. `leave_placement_for()` and `leave_merge_for()` tear a placement down
     and the netlist runs; `test_placement_preview_doors` holds that, and a refusal placed
     before them turns those rows red.
   - Band G of the suite and the proof of the tip-of-the-day question hold today's
     behaviour.
2. **Hidden selection flags on the memory undo engine when a gesture was under way.** A
   netlist that ends a move and unselects leaves the flags on the objects while the
   engine says nothing is selected; the user's next click on one more object brings them
   back (the probe `m5.tcl` of the fix receipt: 3 selected after one more click, 1 on the disk
   engine). Cured for an idle window by the parking; open here. The holders of the close
   pass ask the engine's own word and do not take such flags up.
3. **`xschem move_objects <dx> <dy>` with nothing selected sets the modified flag** (the
   sheet is the same). Older than this issue and not on its road
   (the probe `v_d4.tcl` of the verify receipt).
4. **On the memory undo engine, with a move under way, a Recreate with the OP capture on
   saves no OP cards below a block of the sheet where the move was left hanging.** The
   netlist ends the move and leaves its mark on the moved device; the capture's walk then
   cannot go down into a block of that sheet and says so in the session window. Older
   than this issue; found by the close pass (`receipts/H2-fix.md`, new defects) and not
   cured.
