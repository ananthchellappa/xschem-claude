# 2167 — The limits' sentence stands in the property form too, and a size set back is said as a count is

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=10`

Item B, part 2, of the twelfth round of the batch `doc/claude/left_1915_batch/`: two cards of
the batch's decision page, both answered by their recommendation (the user, 2026-12-10: "just
go with your recommendation for all"):
`the-property-form-opened-by-q-can-lie-over-the-status-line-that-carries-its-sentence`
(`repair`: "The sentence also stands in the form, by the field it is about") and
`a-correction-of-the-limits-is-said-in-the-status-line-for-a-count-only-and-not-in-the-form`
(`both`: "Every correction of the limits in the status line, and one line in the form under
its fields as well"). They are issue 2154's Open 1 and Open 4 and the rehearsal's finding F1
there. The receipt is `doc/claude/left_1915_batch/receipts/R12-B-fix.md` (its `# Part 2`); the
probes and logs are in `/home/analog/gbs15/R12/B/p2/`. This file describes the last state, after
the repair pass on the second reading (the receipt's `## Part 2, repair pass (rulings12_B4)`).

## What a designer did and saw

`q` on a sky130 resistor, `5000` typed into `ns`, Tab. The field shows `1000` and an orange
dot. Why was said in two places (issue 2154): the Command window (`warning: R6
(res_high_po_0p35): ns=5000 must be a whole number from 1 to 1000; ns set to 1000`) and the
schematic window's status line (`In the form: ns set to 1000 on R6: ns=5000 must be a whole
number from 1 to 1000`). Neither is where the eye is:

- the form `q` opens comes up by the pointer and can lie over the status line: of the
  sentence one read `In the form:` until the form was dragged aside;
- with a schematic window taller than the screen (the user's saved window, 1040 high, on a
  screen 768 or 1080 high) the status line is under the screen's edge (measured in the
  user's start: at y=1099), and the Command window lies under the schematic window.

And a SIZE the limits set back (a length typed below its minimum) was said in the Command
window alone; the status line said a count's correction only.

## What it does now

**Every correction of the limits has the status line's short form**, what the value now is
first, a size in the count's shape (`devlim::corrections`; said by `devlim::say`):

- a count: `ns set to 1000 on R6: ns=5000 must be a whole number from 1 to 1000`
- a size: `L set to 0.5 on R6: L=0.1 is below the minimum 0.5`
- a finger count that is not whole: `m set to 3 on R9: m=2.5 must be a whole number >= 1`
- a rule that sets two values names both first: `nf set to 10, w set to 10u on M1: nf=20 is
  more fingers than fit: at least 1u each and at most 10u in all allows 10`

It is said at every door that corrects: the property form, the typed `xschem setprop
instance <name> <attribute> <value>` and its whole-string form, and anything else that goes
through the limits (the OP Analyzer's Apply). The Command window's warning is as it was.
Without a display the whole sentence is on the standard error, once, as built (issue 2154),
and the editor's own record of the status line (`xschem get statusmsg`) holds the short form.

**A line in the property form says the same sentence**, under the fields and above `Prev`
and `Next` (`slickprop::limits_line`):

- when a field is left (Tab, a click in another field) and the limits correct it: the field
  shows the corrected value, and the line reads what the status line reads, `In the form: ns
  set to 1000 on R6: ns=5000 must be a whole number from 1 to 1000` (nothing is on the sheet
  yet);
- after `Apply` pressed with the keyboard still in the field: the form stays, and the line
  says what `Apply` itself corrected, as the status line does: `ns set to 1000 on R6: ns=7000
  must be a whole number from 1 to 1000` (the sheet's value is set, so no `In the form:`);
- after `OK`, or Return, which is `OK`, pressed with the keyboard still in the field: the
  corrected value is written to the sheet, as ever, and **the form stays up**: the field
  shows the corrected value and the line says the sentence. A second `OK`, with nothing more
  to correct, closes the form as any `OK` does; `Cancel` closes it and what was written stays
  written. An `OK` that corrected nothing closes at once, also after Tab had already
  corrected the field (`slickprop::ok`). The form stays at EVERY `OK` that corrects, not
  once. With nothing selected (a click on the empty sheet: the form keeps its device) it is
  the same: the fields are shown anew by the device the form shows
  (`slickprop::after_apply`), so the second `OK` closes, and an `Apply` there no longer
  writes, warns and logs again at every press.

**Several corrections at one press are all said**, by one rule for the form's line and the
status line (`devlim::press_order`, `devlim::press_texts`): those of the device the form
shows first, and of these the field that was typed in before a value that followed from it;
then the other devices'. The form's line holds the first two sentences in full, each on a
line of its own, and for more a closing `and <n> more: see the Command window`; the status
line holds the first sentence and ` (+<n> more)`; the Command window has every warning, as
before. So under `Apply to` = `All Selected` the form that shows R6 names R6 first, and
`2.5` typed into a MOSFET's `nf` says that `nf` became 3 and that the width was set. One
correction reads word for word as it did. The typed command's whole-string form follows the
same rule for one device (`m set to 3 on R9: ... (+1 more)`).

The line wraps to the form's width. It goes

- when the form shows its fields anew: `Prev`, `Next`, a click on another device, an `Apply`
  that wrote something, another cell typed into Library, Cell or View;
- when the field it is about is left with another value (`500` typed into `ns` and Tab);
- with the form (`Cancel`, Escape, the corner, an `OK` that corrects nothing).

It stands while other fields are left, while the form loses the keyboard, and at a press of
`Apply` that wrote nothing and corrected nothing (a double click on `Apply` leaves the
sentence in view).

**The form grows DOWN by the line, its upper left corner where it is, and gives the height
back when the line goes.**

- A form with room under it is not moved at all, to the pixel.
- Only where the grown form would pass the screen's lower edge is it moved up, by exactly
  the pixels that are missing, judged with no tolerance and with the frame counted: the form
  ends on the screen's edge and `OK`, `Apply`, `Cancel` are whole on the screen, with a
  window manager and without one. Measured in the user's start (the look card): see the
  receipt.
- Its place along x and its width are never changed by the line: a form dragged half past a
  side edge stays there, and the long hint of `All Selected` in the button row does not make
  the form wider (the smallest height is read again with the line and without it, the
  smallest width is kept).
- A form the screen cannot hold at the new height does not grow and is not moved: the line
  takes its room from the field area, which scrolls, and the field the line is about is
  scrolled into view.
- Dragged short with the line up, the form stops with the line, two rows of fields, `Prev`,
  `Next`, `OK`, `Apply` and `Cancel` whole (issue 2155).
- `OK` and `Cancel` keep, for the next form of the session, the size the form has WITHOUT
  the line.

Nothing else is changed: when the check runs, what it corrects, what is stored, the undo
(the line pushes no step and writes nothing into the session log; an `OK` that stays logs
the one write, the second `OK` nothing), and the Command window's words.

## Limits

- **The question at a click on another device** (`Apply your changes to ... before
  switching?`, `Yes`): what that apply corrects is said in the status line and the Command
  window; the form then shows the other device and has no line for it (Open 7). While the
  question is up, the line of the field just left stands in the form under it.
- **The status line keeps `In the form:` after the value is written** where the field was
  corrected at a leave and written later with nothing more to correct (Tab and then `OK` or
  `Apply`; `Yes` at the question): the write says nothing, so the older sentence stands by
  the status line's own rule. Not repaired: the write is `slickprop::do_apply`, reached by
  three roads, and the sentence must also still be true of the field (more than one
  condition at the write).
- After an `OK` that stayed, the keyboard is in the form, not in the field that was typed in
  (the fields were shown anew, as after `Apply`); Return there is the second `OK`.
- The line of a field that was left reads `In the form: ... set to ...` until one of the
  things above takes it down: after the form's `Cancel` it is gone with the form; the status
  line's copy stands by its own rule (issue 2154, Limits).
- After `Apply` or a staying `OK` the line names no field of the form and stands until the
  fields are shown anew or the form closes, also when the count is typed again and taken.
- After `u` on the sheet with the form up, a line `Apply` put up still reads `set to`, as
  the status line's does (issue 2154, Limits): nothing takes it down at an undo.
- A form moved up by the missing pixels does not move down again when the line goes.
- The frame counted under the form is what issue 2155's `screen_frame_drawn` answers: the
  title bar and the SIDE border. Measured by the closing reader with the X server's own
  answer for the frame: openbox draws 20 pixels above a form, 1 at each side and **5 under
  it**; the rule counts 1 under it. So with openbox the form goes up by 4 pixels less than
  the frame needs (36, 11, 41 where the frame-true figures are 40, 15, 45), its frame ends 4
  pixels under the screen's edge, and openbox lifts the window by those 4 pixels when it
  next grows by itself (the look card: from y=167 to 163 at the second line), where it then
  stays. `OK`, `Apply` and `Cancel` are whole on the screen in every state measured. With
  no window manager the figures are exact. Not built: the count is issue 2155's proc, which
  other forms use.
- **A form the user put past the screen's LOWER edge comes up whole at the first line** (the
  grown form ends on the edge: the buttons in view win, the user's rule for forms) and stays
  there when the line goes; a form past a side edge or the upper edge stays where it is, x
  and y.
- **A double click on `OK`, or Return twice, is two `OK`s**: the first writes the corrected
  value and keeps the form, the second closes it; the sentence is then in the Command window
  and the status line only.
- The form's size is set by the line (as a form dragged by hand has it): from then on the
  form no longer grows by itself when `Prev` or `Next` shows a device with more rows above
  the fields; its field area gives way instead, as in every later form of the session.
- The form grows by the whole line or not at all: a form with less room than the line on a
  screen that cannot hold it higher up keeps its height (the field area gives the room).
- A size typed as `1/4`, `0.1u`, `100n` or a word is not judged by the limits: it is written
  as typed and nothing is said (older; Open 8).
- `Apply to` = `All Selected` over devices of two cells writes only those of the cell the
  form shows and says nothing of the rest (older; Open 9).
- The check that says the sentence runs as built: also when the whole form loses the
  keyboard (a click on the sheet, another window), and for the device the form shows only.
  Both are the ground of the owed ruling `device_limit_focus_scope`, which this issue does
  not answer and does not change.
- The pin's form (`Edit Pin`), the text's form and the forms of wires and shapes have no
  limits and no such line.
- Not measured: the user's Windows X server (the look card L-B4 of the receipt).

## Open (the user's to decide)

1. **Where the line stands** (built; to confirm): under the fields, above `Prev` and `Next`;
   the sentence names the field and the field carries the orange dot. The other way: in the
   row of the field itself, inside the area that scrolls (the fields under it move down, and
   the line can be scrolled out of view).
2. **The form grows down by the line and moves up only by the pixels that are missing**
   (built; to confirm), never sideways and never wider. The other way: the form never
   changes size or place, and the line always takes its room from the field area (of the
   smallest form's 66 pixels of fields a two-line sentence would leave 21). A form the user
   put past the LOWER edge comes up whole at the first line (the buttons in view win); past a
   side or the upper edge it stays.
3. **How long the line stands** (built; to confirm): until the fields are shown anew, the
   field it is about is left with another value, or the form closes; a press of `Apply` that
   wrote nothing leaves it. The other ways: gone after some seconds, as the status line's;
   or standing until the form closes.
4. **Several corrections at one press** (built; to confirm): the device the form shows
   first, the typed field first; two sentences in the form's line and `and <n> more: see the
   Command window`; the status line the first and ` (+<n> more)`. The other way: one
   sentence with a count only.
5. **The words for a size** (built; to confirm): `L set to 0.5 on R6: L=0.1 is below the
   minimum 0.5`, the count's shape with the rule's own words; two values of one rule in one
   sentence; a finger count that is not whole is said too.
6. **Every `OK` that corrects keeps the form up** (built: `stay`; to confirm); an `OK` with
   nothing to correct closes. The other way, `leave`: the form closes and the sentence is in
   the status line and the Command window only, which on a screen lower than the schematic
   window are out of view. A double click on `OK`, or Return twice, is two `OK`s: the form
   closes at the second and the sentence is then in those two places only.
7. **The question at a click on another device** (not built): at `Yes` the correction is
   said in the status line and the Command window only. Ways: `say` it in the form's line
   over the next device's fields; `leave` (recommended: the line would be about a device the
   form no longer shows).
8. **A size typed as `1/4`, `0.1u`, `100n` or `abc`** (older, not built): written unjudged,
   nothing said (the second reading measured it: `1/4` is under the minimum and stays). Ways:
   `judge` what can be read as a number with a unit or an expression; `leave` (recommended:
   the limits judge plain numbers).
9. **`Apply to` = `All Selected` over devices of two cells** (older, not built): only the
   devices of the cell the form shows are written, and nothing is said of the rest (the
   second reading: R7 kept its count). Ways: `build` a sentence that names how many were
   left as they are (recommended, with the form's other cards of the second batch);
   `leave`.

10. **`Apply to` = `All Selected`, then a click on the empty sheet, then `OK`** (older, not
    built): nothing is written, the form closes and the typed value is dropped with no word
    (the closing reader: R6 and R24 keep 2). Ways: `stay and say` (with something typed and
    nothing to write to, the form stays and says one sentence; recommended, second batch,
    with Open 9); `leave`.

## Suite

`tests/headless/test_limits_line_in_form_2167.tcl` (both lists; the form's rows with a
display, the session log's rows with `--logdir`). Rows Z read the status line and the
standard error on both arms, and the rule for several corrections; F the form's line at each
door, `OK` and Return that stay (also with nothing selected: F17), and several corrections; G issue 2155's rule with the line
in the form, in a room of 1366x768; K the form's place and width when the line comes (a
later form of the session near the lower edge, a form with room under it, forms past a side
edge, the long hint); L the session log. The rows of issue 2154's suite that pinned what
this issue replaces (K3, JN2, JN3, JN4, F2, G2; JN5 reworded) were turned with their reason.
No row makes a netlist or saves a sheet.
