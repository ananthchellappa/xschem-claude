# 2038 — After `Yes` at the own-schematic question the status line says what was done first

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=2`

Item D of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`sentence-after-yes-at-the-own-schematic-question-is-cut-in-the-status-line` (finding F2 of the
ninth round's rehearsal, `/home/analog/gbs15/R9/reh/b/rehearsal.md`), answered `short` by the
user on 2026-12-08. The receipt is `doc/claude/left_1915_batch/receipts/R10-D-fix.md`; probes
and logs are in `/home/analog/gbs15/R10/D/`. The other two cards of the item are issues 2037
and 2039.

## What a user did and saw

A block whose `schematic` attribute names a file that is not there, while the cell's own
schematic is: `e`, `OK` in the form, `Yes` at `Do you want to open this cell's own schematic
instead?`. The window went down into the cell's own schematic and the status line held `The
copy named x8 on this sheet is set to open the schematic file nothere.sch, but that file is
not there. This cell's own schematic file is bandgap_opamp.sch. Opened the cell's own
schematic instead.`: 1402 pixels of text in a line of 874 at 1366x768, so the last words, the
ones that say what was done, were out of view. The Command window had the command's line
alone.

## What it does now

- On a display the status line holds a short form that says what was done first: `Opened the
  cell's own schematic, bandgap.sch: 'schematic' on 'x1' names nothere.sch, which is not
  there.` Run as typed at 1366x768 with a copy of the user's settings: 750 pixels in the line
  of 874, whole.
- The Command window has the whole sentence, as it was worded, once, under the command's line:
  `The copy named x1 on this sheet is set to open the schematic file nothere.sch, but that
  file is not there. This cell's own schematic file is bandgap.sch. Opened the cell's own
  schematic instead.` It is written when the sheet has been opened, so a way down that is
  still refused after `Yes` (the autosave is off and the bench holds an edit) leaves no line
  about a sheet that was not opened.
- The same at every door that asks the question: the key, the form's `OK`, Edit > `Push
  schematic`, the toolbar.
- `No` is as it was: the refusal of issue 2009.

## Limits

- Without a display nobody is asked and there is no Command window: the cell's own schematic
  is opened and the status text is the whole sentence, as before (a script's road; row N1).
- At 1366x768 with the user's saved main window (1307x1040) the status line lies below the
  screen's edge; the sentence is then read in the Command window, which Alt+F5 brings in
  front. On a taller screen the status line is in view.
- For long names and in a narrow window the short form is cut at its end; what was done and
  the name of the sheet that was opened come first. Measured by the second reader: in a main
  window 1110 pixels wide the status line has 677 pixels and `Opened the cell's own schematic,
  blk.sch: 'schematic' on 'x9' names gone.sch, which is not there.` needs 688, so the last
  word is cut; in a window 700 wide the line has 267 pixels.
- A walk that goes down quietly (no window title asked for) says nothing in the Command
  window, by the rule of the refusals.
- The sentence in the Command window is not a line of the action log.
- Older, not changed: the session log records this way down as `xschem descend -inst x1`,
  with no flag. Replayed, the line goes down into the file that is not there: the replay
  ends one level down on an empty sheet under that file's name (`load-failed`), where the
  session stood on the cell's own schematic. The same before this issue; defect card X1 of
  the receipt.

## Open (the user's to decide)

1. The words of the short form.
2. The whole sentence stands in the Command window in the colour of a notice. The
   alternative: plain, like the command's line.

## Tests

`tests/headless/test_short_form_after_yes_2038.tcl`, registered on both arms. Rows Y (`Yes` at
every door: the short form, the whole sentence once, after the sheet is open), P (the short
form's pixels beside the old sentence's, in the status line's font), R (nothing is said of a
sheet that was not opened), T (a second tab: the line is that tab's), N (without a display,
as before). The rows Y, P, R and T need a display and are named in a `skip:` line without one.
