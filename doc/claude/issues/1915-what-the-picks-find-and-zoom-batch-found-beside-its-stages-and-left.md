# 1915 — what the picks, Find and zoom batch found beside its stages and left

**STAMP:** `v1 claim=partial tree=1df1941f1 stamped=2026-12-06 fix=taken open=2 by=left-1915-driver`

Seen on 2026-12-04 and 2026-12-05 by the three crews of the batch
`doc/claude/picks_find_zoom_batch/` (issues 1907 to 1914) while they measured the
neighbours of their stages, and by its driver. None is cured here: each is outside the
stage that met it. The receipt that holds the measurement is named with each item; the
probes are kept under `/home/analog/gbs/` on the machine the batch ran on, which is no
part of this tree.

## The editor and ASE-L

1. **`ase::with_design_current` does not give the view back on a lower sheet.** Its header
   says the user is put back exactly where they were; the sheet and the level are, the zoom
   and origin are not (the descend that ends the round trip shows the sheet whole). Find in
   design repairs it for itself (`ase::ui::var_find_hold`, `ase::ui::var_find_release`).
   Netlist and Run started from a lower sheet go through the same proc and were not
   measured. (`receipts/B2-fix.md`, new defects 3.)
2. **Every hierarchy walk ends the Redo history.** After `xschem list_hierarchy` or any
   netlist, an edit that was undone can no longer be redone, on both undo engines. A user
   who undoes, netlists and wants to redo has lost the step. `xschem hier_instances`
   (issue 1909) shows how a walk can keep it; a Find that asks the netlist still ends it.
   (`receipts/B-verify.md`, finding 2; `receipts/B2-fix.md`, new defects 4.)
3. **`xschem list_hierarchy` leaves the window changed**: the selection is dropped, the
   zoom and origin are those of the last sheet it loaded, and `current_dirname` is the last
   sheet's. Measured on `xschem_library/examples/poweramp.sch`. (`receipts/B-fix.md`.)
4. **A device with `highlight=true` that the user highlighted by itself loses its colour**
   at the first pass that clears a net: `propagate_hilights()` clears the instance's colour
   when none of its nets is highlighted. (`receipts/A-verify.md`.)
5. **`xschem hier_instances` does not refuse while a rubber-band selection is under way**;
   it refuses a placement, a move and a drawing. (`receipts/B-verify.md`, finding 10.)
6. **A top given under another spelling than a lower sheet's is listed twice** by
   `xschem hier_instances` (the sheet shown is told apart by device and inode, a lower
   sheet by its spelling). (`receipts/B2-fix.md`, left.)
7. **`xschem netlist -internal` keeps the two button colours it read** (`sim_buttons_keep()`)
   and frees them only when a netlist was written: two short strings stay allocated when
   the netlist directory cannot be written. (The driver, reading the dispatcher.)
8. **The memory undo engine, a loss per walk.** The fix agent of stage B reported about
   seventy bytes lost per hierarchy walk on that engine (`mem_pop_undo()` pushes before it
   pops for `redo == 4`); the verifier's valgrind run did not show it. Not settled.
   (`receipts/B-fix.md`, `receipts/B-verify.md`.)

## The Waveform Viewer

9. **A right-button box zoom let go with Shift down writes a reversed window**, and with
   Alt down the zoom is dropped. The swap under Shift is written in `waves_callback()` on
   purpose; what a reversed window is for in the viewer is not written anywhere.
   (`receipts/C2-fix.md`, new defects 1.)
10. **One Y zoom step fixes the windows of the other strips of the subwindow**: a strip on
    automatic range gets the drawn window written into its model. Ctrl-wheel over the Y
    numbers does the same. (`receipts/C-verify.md`, finding 11.)
11. **A wheel zoom is no step of the viewer's own undo, and no wheel gesture is logged.**
    `wviewer::undo` after a zoom takes back the last plot. (`receipts/C-verify.md`,
    findings 8 and 9.)
12. **A graph embedded in a schematic does not know the two chords of issue 1910**:
    Ctrl-Shift-wheel there is the Shift-wheel X zoom, by 0.8 in and 1.2 out, so one step
    in and one out do not come back; Alt-Shift-wheel goes to the canvas, where
    `src/cadence_style_rc` gives it the bus index step of the selection.
    (`receipts/C-fix.md`, report only.)

## Suites

13. **Red on the base build (`7f86348f4`) under `tests/headless/run_suites.sh`, not made by
    the batch:** `test_results_select` rows SEL462, SEL468, SEL469 and
    `test_wave_sigbrowser_keys` rows BK22, BK29, BK31 (both suites are in no list of
    `tests/run_regression.tcl`); `test_wave_sigbrowser_0312` rows BF21a and BF24a and
    `test_ase_dialogs` row G2sens on the display arm. `test_wave_axis_zoom` is ALL PASS on
    both arms since issue 1910 (its row CV2c was the plot box that changed height) and is
    in no list either.
14. **Rows that read the clock or the pointer and went red under load** (load average 10
    to 14, other sessions' simulations): row W7 of `test_ase_window` ("simulator produced
    output before Stop": it waits fifty times 100 ms, and was red on the base build at the
    same hour); row SWK17 of `test_wave_subwindows` once (it read a menu entry as `active`,
    the state of the entry under the pointer); `test_placement_preview_doors` and
    `test_paste_modify_flag_0244` did not finish in 900 s on the display arm, on the base
    build either. A row that needs a quiet machine to pass is a row that will be read as a
    defect of the next change.

## The user's ruling of 2026-12-05

Entered on the rulings page (https://claude.ai/artifact/AG2pnXSP6Mm7duD1yeTiap), card "Fourteen things found beside the work and left": **"Repair all fourteen"**, as
a batch of its own.

Two of the fourteen had their own cards on the same page, and there the user chose not to
build them: item 2 (card "Find in design and the Redo history": "Leave it") and item 12
(card "The two zoom chords outside the Waveform Viewer": "The viewer only"). The driver's
reading, told to the user the same day: the card of the item wins. Items 2 and 12 are left
by the user's ruling and the other twelve are repaired, in the batch
`doc/claude/left_1915_batch/`.

## The user's rulings of 2026-12-05, on the page of the repair batch

Entered on the page of the repair batch (https://claude.ai/artifact/AnFMqNShwHJzeLTudMYgbn), card "Twelve of the fourteen are repaired; items 2 and 12 stay left": **"Yes:
twelve"**. The driver's reading above is the user's.

## Where each item went (the repair batch `doc/claude/left_1915_batch/`, 2026-12-06)

Twelve items are repaired, each in the issue of its stage, which holds the cure, its rows
and what it left open. Two are left by the user's ruling and are what this file still
counts as open.

| item | where | state |
|---|---|---|
| 1 | issue 1916 | repaired: `ase::with_design_current` gives the view back on a lower sheet |
| 2 | (none) | **left by the user's ruling** ("Leave it"): a hierarchy walk still ends the Redo history |
| 3 | issue 1916 | repaired: `xschem list_hierarchy` and the print leave the window as they found it |
| 4 | issue 1918 | repaired |
| 5 | issue 1916 | repaired: `xschem hier_instances` refuses while a selection box is dragged |
| 6 | issue 1916 | repaired: one sheet under two spellings is one sheet |
| 7 | issue 1916 | repaired |
| 8 | issue 1918 | settled and repaired: the memory undo engine frees what it holds |
| 9 | issue 1917 | repaired |
| 10 | issue 1917 | repaired; a tab switch and a hidden tab follow the same rule since issue 1922 |
| 11 | issue 1917 | repaired for the wheel; the box, an axis drag and Fit are undo steps since issue 1922 |
| 12 | (none) | **left by the user's ruling** ("The viewer only"): an embedded graph does not know the two chords |
| 13 | issue 1919 | repaired |
| 14 | issue 1919 | repaired |

What the batch found beside these and the user ruled on has issues of its own: 1920 (the
user's own ngspice build as the default simulator), 1921 (an undo defect, filed and left by
the user's ruling), 1922 (Fit leaves the axes automatic; every zoom is an undo step) and
1923 (a netlist keeps the selection on the sheet shown).
