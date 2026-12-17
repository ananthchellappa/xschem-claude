# 2311 — The same-cell key (Ctrl-Alt-h) writes one line into the session log for each device it selects

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-16 fix=taken open=2`

Item N of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the decision `same-cell-key-replays-its-selection` (taken by the batch's driver on the live
page of decisions, under the user's words of 11 December 2026; first written down as a Limit
of issue 2278: "`select_same_cell` writes its deselect and none of its selects"). Receipt:
`doc/claude/left_1915_batch/receipts/R15-N-fix.md`. Suite:
`tests/headless/test_same_cell_key_selects_2311.tcl` (registered, both lists; row K runs on
every arm, rows L, N, F, R and V read the session log and run with `--logdir`). Three more
doors of the same family were cured in the repair pass of 17 December, on the rulings of the
batch's driver after the second reading (`Repair pass (17 December)` in the receipt), and
the report of Check and Save was made to select and write by number in the last pass of that
day, after the closing read (`Last pass (17 December)` there).

## What a user did and saw

In the Cadence key set, Ctrl-Alt-h selects every instance of the selected device's cell on
the sheet (`select_same_cell`, `utils/select_same_cell.tcl`, sourced by
`src/cadence_style_rc`).

One resistor clicked, then Ctrl-Alt-h: the two resistors of the sheet are selected, and the
Delete key after it deletes both. The session log held the click's line and `xschem
unselect_all`, the deselect the key makes before it selects, and no line for what it
selected. Given again (Tools > `Replay action log...`), the log ended with nothing selected,
and the Delete key after it deleted nothing: the replay did not end where the session ended.

Three more doors select devices one by one for the designer, behind a deselect or beside the
selection, and left a selection the log did not hold (driven by the second reader and by rows
F1 to F3, R1 and V1 before the cure):

- **The Find form** (`find_helper::apply_selection`, `utils/find_helper.tcl`). In place of
  what was selected: R1 clicked, V1 and RD found; the file held the click's line and the
  deselect, and the log given again ended with nothing selected. Added to the selection: the
  file held the click's line alone, and the replay ended with R1 alone. Taken off the
  selection: a rectangle round two columns, then V1 taken off; the file held the rectangle's
  line alone, the replay ended with V1 still selected, and the Delete key after it deleted V1
  in the replay only.
- **The report of Check and Save**, "select what a finding points at" (`chksave::show`,
  `src/xschem.tcl`): the file held the deselect alone; the replay ended with nothing
  selected, and the Delete key took the two devices in the session only.
- **ASE-L's Find of a variable, going to a use** (`ase::ui::var_find_goto`,
  `src/ase_window.tcl`): the proc answered `ok` with V1 selected; the file held the deselect
  alone, the log given again ended with nothing selected, and the Delete key took V1 in the
  session only.

## What it does now

**The key's helper writes one line for each device it takes**, behind its deselect, by the
device's number on the sheet (the suite's bench, R1 clicked):

    xschem select_at 199.7850376 -0.1871528745 -pick 9.034039955
    xschem unselect_all
    xschem select instance 3
    xschem select instance 7

The log given again ends with the same devices selected as the session, and the next key
acts on them: the Delete key takes both resistors in the session and in the replays, `u`
brings them back, the redo takes them again (row L1; one device of a cell, row L2; eight net
labels, row L3).

**The three other doors write the same one line in the loop that selects.**

- `find_helper::apply_selection`, in its three modes: in place of what was selected, behind
  its deselect one `xschem select instance <n>` for each device found (row F1); added to the
  selection, the lines alone (row F2); taken off the selection, `xschem select instance <n>
  clear` for each (row F3: the Delete key now leaves V1 on the sheet in the replays too).
- `chksave::show`: it selects every instance the finding is about BY ITS NUMBER on the
  sheet, and behind its deselect it writes one `xschem select instance <n>` for each, as the
  key and the Find form do (`chksave::numbers`: a finding names its instances by name, as
  every finding the check itself makes does, or by number, or names a symbol; rows R1 to
  R3). A finding about a name that several devices carry ("Instance name R1 is used 2
  times") selects ALL of them: it is about all of them. Before the last pass the report
  selected, and wrote, by the NAME: on a sheet that holds a text that floats on a device a
  name finds one device after a draw and another straight after an edit
  (`get_instance()`), the click took one of the two, and the log given again in a fresh
  xschem without a display took the OTHER, which the Delete key after it then deleted (the
  closing read's finding; rows R2 and R3, seen red).
- `ase::ui::var_find_goto`: behind its deselect, `xschem select instance <n>` for the
  instance of the use, once the proc has seen it selected (row V1).

Each log given again, in the same xschem and in a fresh one, ends with the session's
selection, and the Delete key after it takes the same devices.

**The lines go to the log's file alone.** The Command window is told what it was told
before, once: `selected <how many> instance(s) of <the cell>` (in the user's form, with a
voltage source clicked on the bandgap bench: `selected 5 instance(s) of
devices/vsource/symbol`, and five `xschem select instance <n>` in the file). The deselect's
line stays in the file and out of the window, as issue 2278 built it.

**Where the key selects nothing, it writes nothing**: with nothing selected and no Library
Manager open, and with devices of two cells selected, the helper says why in the Command
window, changes nothing and writes no line (rows N1, N2).

## Limits

- **The devices are named by their number on the sheet**, as the lines a selection rectangle
  writes for single objects (issue 2251): given again on a sheet whose devices stand in
  another order the lines take others.
- **One line for each device**: on a sheet with a thousand instances of one cell the key
  writes a thousand lines into the file. None of them is shown.
- **The key pressed with nothing selected and a cell picked in the Library Manager** takes
  the instances of that cell; its lines are written by the same loop. The suite does not
  open the Library Manager; the second reader drove that road in the user's form, the cell
  picked in the manager's own panes: three select lines, no deselect, the replay ends as
  the session.
- **The key itself is not pressed in the suite**: the rows call the proc its binding runs.
  The second reader and the closing read pressed the real key (`Ctrl-Alt-h` through the
  sheet's own bindings) in the user's form, and so did the look step of the receipt.
- **A second tab or window**: the lines are written in the order of the session's other
  lines, with no word of their own about the window. Not driven.
- **A log written before this issue** holds the deselect alone and replays as it did, with
  nothing selected after the key.
- **`wviewer::hier_stay`** (`src/wave_viewer.tcl`, the wave viewer staying on a level) has
  the same shape, a deselect and then a select the file does not hold. Read by the second
  reader, not driven, and not changed here.
- **A finding about a name that several devices carry selects all of them**, where the
  report selected one before the last pass: Delete after the click now takes every device of
  that name. A finding names a device by a word of digits as a number (as `xschem select
  instance` reads it), so a device whose NAME is digits alone is not found by its name.
- **`ase::ui::var_find_goto` on another sheet**: the walk that takes the window to the use's
  sheet writes what it wrote before (`xschem descend -inst x1`); only the line of the select
  is new. The suite drives the top sheet (row V1); the closing read drove a use one level
  down: the replay, in the same xschem and in a fresh one, ends in the block with its
  device selected, and the Delete key, `u` and the redo the same.
- **The forms themselves are not clicked in the suite**: the rows call the procs the Find
  form's button, the report's line and ASE-L's Find run. The closing read drove them in
  the user's form by key and pointer: the Find form by `Ctrl-Shift-G`, the name typed and
  Run pressed, in its three modes; the report by `Shift-X` and a click on its line. Both
  replays ended as the session. (The report's click on a sheet with two devices of one name
  was driven there before the last pass; after it, rows R2 and R3 hold that case.)
- `toggle_pins_netlabels` is not of this family: it writes its own line, and its log given
  again ends as the session (driven by the second reader).

## Open (the user's to decide)

1. **The lines are not shown in the Command window** (built: the file alone; the window's
   one sentence with the count stands). The other option: show them, as the property form
   shows the lines of the selection it puts back.
2. **By number, not by name** (built: `xschem select instance 7`, as a rectangle's lines).
   The other option: by the device's name where the name finds it again
   (`xschem select instance R1`, as the property form writes its lines), which survives a
   sheet whose devices changed their order and needs a rule for a device with no name or
   with a name that two devices share.
