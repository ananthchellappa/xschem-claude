# 2180 — The note under the Measurements form is written anew at every click of a row and when a field of the row's kind is left

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-10 fix=taken open=1`

Item H of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`a-click-on-the-measurements-row-already-shown-does-not-write-the-forms-note-anew` (->
`repair`) and the first thing of the card
`four-older-low-things-of-the-measurements-form-and-the-campaigns-table` (-> `three`), answered
by the user on 2026-12-10 ("just go with your recommendation for all"). The first is a fault of
the eleventh round's own sentence (issue 2136), found at the rehearsal of its look card
(`/home/analog/gbs15/R11/reh/c/rehearsal.md`, F2, case 1); the second is older (Defect M10 of
`R11-M-fix.md`). The receipt is `doc/claude/left_1915_batch/receipts/R12-H-fix.md`; probes and
logs are in `/home/analog/gbs15/R12/H/`.

## What a user did and saw

1. Before the bench's first netlist in the session, Outputs > `Measurements…` with `vbg` = the
   average of `v(vbg)` and `top` = the maximum of `v(vbg)` behind it. The sentence of issue 2136
   is said there only while the editor is on the bench's own sheet. With the row `vbg` shown and
   its note empty (right after `Load State` the editor stands on the Waveforms window), the
   pointer taken over the schematic window and the row `vbg` clicked again: the note stayed
   empty, at every further click. Another row clicked, then `vbg`: the sentence.
2. With the sentence standing at the row `vbg` and a netlist in hand: its `Signal` emptied and
   the field left: the sentence still stood, where the row's own refusal (`'vbg' needs a value
   for Signal`) belongs. `Signal` typed again and the field left: the refusal still stood. Each
   went when the row was shown again.

## Why

The note was written when a row is SHOWN, when the row's Analysis or its Enable changes, and
when the Name field is left (`ase::ui::meas_name_left`, issue 2136). A click on the row that is
shown already selects nothing new, so the list sends no selection and `ase::ui::meas_pick` does
nothing for the row it shows; and the fields of the row's kind had no leave of their own.

## What it does now

- A click on a row of the form's list writes the note anew when that row is the one shown
  (`ase::ui::meas_row_clicked`, bound to the release of the first mouse button on the list):
  what is in the form is read into the working copy as at every rebuild, the note is written,
  and the form is given the height it asks for, as when a row is shown. A click that selects
  another row shows that row, as it always did.
- So, before the bench's first netlist, after the pointer has been over the schematic window a
  click on the row `vbg` brings the sentence; and a click made while the editor is on another
  window (the Waveforms window) writes what is true then: an empty note.
- When a field of the row's kind (`Signal`, `Value`, a picker of the kind) is left for another
  field of the form, the note is written as at a leave of the Name field: the form keeps its
  size and its place, nothing is said at a key, and nothing is done when the keyboard only
  goes to another window. So the refusal stands alone once `Signal` is emptied and left, and
  the sentence is back once it is typed and left.
- The eleventh round's sentence is word for word what it was.

Suite: `tests/headless/test_ase_meas_note_anew_2180.tcl` (row `H2180-N1` on both arms, rows
`H2180-F` click and type in the form).

## Limits

- The click is the first mouse button's on the list. The keyboard's Up and Down show another
  row; a key pressed on the row that is shown writes nothing.
- The picker `Measured on` and the Kind have no leave of their own: a Kind picked rebuilds the
  form (and writes the note), `Measured on` is read at the next harvest.
- The built choice of issue 2136 stands (its Open 4): before the first netlist the drawn sheet
  is asked only while the editor is on the bench's own sheet at its top. With the pointer over
  the Waveforms window on the way back to the form, a click writes an empty note again: the
  rehearsal's F2, case 2, which is that card's `today`, not a fault of the click.
- At a leave of a field the note keeps the height it has: a sentence that needs more lines
  shows its first line there and the note's tip holds the whole, until the next rebuild or
  click on the row (issue 2136's rule for the Name field).

## Open

1. Before the first netlist, a click made with the editor on another window empties the note
   (the nets are not known there). Issue 2136's Open 4 holds the three ways (as built; nothing
   until a netlist; step into the window that holds the bench for the asking); it is still the
   user's.
