# 2154 — A count the limits correct is said where you look: the status line says it too

**STAMP:** `v1 claim=fixed tree=4c8391c43 stamped=2026-12-10 fix=taken open=2`

Item W of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`property-form-still-corrects-a-count-that-is-no-number-with-a-warning-in-the-command-window-alone`
(issue 2062, Limits; met at the tenth round's reading), answered `say`: "The correction is
said where you look: the form's road says the sentence too, and still corrects." The option
`refuse` was not chosen: the OP Analyzer's Apply goes this road and must not stop. Receipt:
`doc/claude/left_1915_batch/receipts/R11-W-fix.md`.

## What a designer did and saw

The property form (`q`) and the whole-string form of the typed command (`xschem setprop
instance <name> allprops {...}`) correct a count the limits keep (a sky130 resistor's `ns`):
what is no number goes back to what the count held (the count of the instance the form
SHOWS: Limits, the scope of several), a number that is not whole is rounded, a count below
the minimum or above the ceiling (issue 2153) is brought inside. The only word of
it was one line in the Command window, `warning: RD2 (res_high_po_0p35): ns=abc must be a
whole number from 1 to 1000; ns set to 2`. In the user's layout the Command window lies under
the schematic window: `abc` typed into the form's `ns` field and `OK` left a count that was
not what was typed, with nothing said in view. Measured on the code before the change: the
status line of the schematic window was as it was after each of these.

## What it does now

The road still corrects, and answers as before. Beside the Command window's line, the status
line of the schematic window says a short form of the same sentence, what the count now is
first (issue 1988's rule, `xschem::field_say`):

`ns set to 2 on RD2: ns=abc must be a whole number from 1 to 1000`

It is said for every correction of a count:

- in the property form, when the `ns` field is left (Tab, a click on another field): the
  field shows the corrected count and the status line says it as a thing of the form,
  because nothing is on the sheet yet: `In the form: ns set to 2 on RD2: ns=abc must be a
  whole number from 1 to 1000`. On a read-only sheet the field is corrected and said the
  same way;
- at `OK` or `Apply` with the keyboard still in the field: the count is stored corrected, and
  the line (`ns set to 1000 on RD2: ...`) stands in the status line, after `OK` with the form
  gone. It is said once, not once for the field and once for the button;
- the whole-string form of the typed command;
- the typed `xschem setprop instance <name> ns <value>` with a number the limits correct
  (`2.5`, `0`, a count above the ceiling), which goes the same way through the limits.

The line is the editor's held line: the next click, the next thing the editor says, or a few
seconds and a move of the pointer take it down (issue 1970). The Command window keeps the
whole sentence, once, as the record.

A count that is taken says nothing and leaves the status line as it is. The session log holds
no line of the status line: a replay runs the logged command, which corrects again.

## Limits

- Since issue 2167 EVERY correction of the limits is said in the status line, a size (a
  width below its minimum, a length off the list) and a finger count that is not whole as a
  count is, and the same sentence stands in one line of the property form (Open 1 and 4
  below, built there). Until then only a count's was, and a size's was said in the Command
  window alone.
- The typed `xschem setprop instance <name> ns abc` (what is no number) is not taken at all
  and raises its own sentence (issue 2062); nothing of it goes to the status line.
- What a script reads back is as before: the instance's name, and the corrected count.
- With several instances in the form's `Apply to` scope, each corrected count has its line in
  the Command window; the status line holds the one said last. What is no number typed in
  the count there gives EVERY instance of the scope the count the SHOWN instance held, not
  its own (older than this issue, and a defect card of the round: instances that held 3,
  5000, 7 and 1000 all get the shown one's 2); one `u` gives them all back.
- After `u`, after the form's `Cancel` and after `No` at a question of the form, a line
  that still stands still reads `set to` (the last is the ground of the owed ruling
  `device_limit_focus_scope`, which this issue does not answer).
- On a read-only sheet the field is corrected and the status line gets the form's sentence
  (`In the form: ...`), though nothing can be stored.
- With another tab or window in front when the field is left, the sentence stands in THAT
  one's status line; its first words `In the form:` keep it true there.
- With the main window taller than the screen the status line is out of view; the sentence
  stands in the property form too since issue 2167 (Open 4). An `OK` that itself corrects a
  value keeps the form up once, with the sentence in its line (issue 2167, Open 6).
- The line says what was done at that moment, in the Command window's own words (`set to`).
  On leaving the field it is the form's field that is set, and the status line says `In the
  form:` first; the Command window's line there has no such word, as before. `Cancel` after
  it leaves the count on the sheet as it was. After `u`, or after a later edit of the count
  that is taken, a line that still stands still reads `set to ...`, until the editor's own
  rule takes it down.
- The status line is one label that cuts what does not fit at its end; the count and the
  instance come first.
- Without a display there is no status line to read; the editor's own record of the line
  (`xschem get statusmsg`) holds the short form, and the whole sentence is written once on
  the standard error (`warning: RD2 (res_high_po_0p35): ns=5000 must be a whole number from
  1 to 1000; ns set to 1000`), for every number the limits correct. Nothing is added to the
  standard output, and with a display nothing is added at all.

## Open (the user's to decide)

1. **Every correction of the limits, not only a count's**: BUILT in issue 2167 (the card
   `a-correction-of-the-limits-is-said-in-the-status-line-for-a-count-only-and-not-in-the-form`,
   answered `both`): a width or a length the limits set back is said in the status line in
   the count's shape.
2. **The typed one-token command is said in the status line too** (built; to confirm): `xschem
   setprop instance RD2 ns 2.5` typed in the Command window corrects through the same place as
   the form, so the schematic window's status line says the short form as well. The other
   way: only the form and the whole-string form say it there.
3. **The words of the short form** (built; to confirm): `ns set to 1000 on RD2: ns=5000 must
   be a whole number from 1 to 1000`, with `In the form:` in front where it is the form's
   field that was set. It stays as said after `u`, `Cancel` and `No`, on a read-only sheet,
   and in the status line of whichever tab or window is in front (Limits).
4. **The sentence is said where the form is not**: BUILT in issue 2167 (the same card, and
   `the-property-form-opened-by-q-can-lie-over-the-status-line-that-carries-its-sentence`,
   answered `repair`): one line in the form under its fields says it as well as the two
   places of before.

## Suite

`tests/headless/test_count_correction_said_2154.tcl` (both lists; the form's rows with a
display, the session log's rows with `--logdir`). Rows E read the standard error without a
display; M1 and G1 the unsaved mark; G2 Return and Escape in the field; G3 a click as the
way out; C1 a scope of several; G4 another tab in front; F5 a read-only sheet. No row makes
a netlist.
