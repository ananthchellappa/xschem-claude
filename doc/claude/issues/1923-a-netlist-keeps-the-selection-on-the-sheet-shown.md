# 1923 — A netlist keeps the selection on the sheet shown

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=1`

Stage H of the batch `doc/claude/left_1915_batch/` (the repairs of issue 1915). It builds
the user's ruling of 2026-12-05 on Open 1 of issue 1916, in their words on the page of the
batch: **"A netlist keeps the selection everywhere"**. The measurements and the breaks made
on purpose are in `doc/claude/left_1915_batch/receipts/H-fix.md`.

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
a display: the picture of the window before and after, the draws, Shift-N by its key), E
(nothing saved, no autosave file, no modal box).

## Limits

- **A gesture under way.** With a move, a copy, a drawing, a selection box or a menu
  command that waits for its click under way (any word of `xctx->ui_state` beside
  `SELECTION`), nothing is parked and the netlist does what it did before: a
  current-level SPICE, Spectre or tEDAx netlist leaves the gesture alone and it ends
  where the user drops it; every other netlist ends the gesture and unselects (and, on
  the memory undo engine, leaves the hidden flags described above). Band G holds both.
  See Open 1.
- While the netlist runs, the window shows the sheet with nothing selected: the netlister
  draws the sheet during its top-level pass, and the selection is off it then. It is
  drawn again when the netlist ends. On a design whose netlist takes seconds this is
  seen.
- The selection comes back by kind and place. A netlist does not change what the sheet
  holds; were the population another one afterwards, nothing would be selected
  (`hier_sel_unpark()`).
- The batch netlist of the command line (`xschem -n`) is not touched: it runs before any
  script and nothing is selected there.
- The command does not hand on what the tEDAx driver answers (`xschem netlist` answers 0
  for a tEDAx netlist that could not open its file). Older than this issue, and left.

## Open

1. A hierarchical netlist asked while a move or a copy is under way still ends the gesture
   and unselects. To keep it, the gesture would have to live through a sheet that is
   cleared and read back (the move's own records of what it carries, the fluid snapshot).
   Whether that is wanted, or whether such a netlist should rather be refused with a
   sentence ("drop the move first"), is the user's to say; neither was built.
