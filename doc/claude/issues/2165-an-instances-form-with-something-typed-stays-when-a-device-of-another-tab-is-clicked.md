# 2165 — An instance's form with something typed stays when a device of another tab is clicked

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=4`

Item B, part 1, of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card of
the batch's decision page (`an-instances-form-with-a-typed-value-and-a-click-on-a-device-in-another-tab-loses-the-value-at-yes-and-at-no`,
option `stay`, the recommendation the user took on 2026-12-10; the look of the eleventh
round, finding F5). The receipt is `doc/claude/left_1915_batch/receipts/R12-B-fix.md`; the
probes and logs are in `/home/analog/gbs15/R12/B/`. This file describes the last state.

## What a user did and saw

Two tabs. In tab A a click on a device, `q`: the form `Edit Properties` shows it. A value
typed into a field, not applied. A click on tab B (the form stays up, as it should), and a
click on a device there. A box came: `Apply your changes to ... before switching?`, and the
name in it was a device of tab B (the one that has the first device's number in that
sheet), not the device the changes were typed for.

- `Yes`: nothing was written, the Command window said that nothing was changed because
  another tab came in front, and the form went over to the device clicked. What was typed
  was gone, and going back to tab A and pressing `OK` gave the same sentence again.
- `No`: the form went over to the device clicked. What was typed was gone.
- `Cancel`: the form kept what was typed, but in tab B the device selected was the one with
  the old number, not the one clicked.

Prev and Next of the form, pressed with the other tab in front, asked the same question,
and at `Yes` the form showed a device of the OTHER tab; the typed value was gone.

Why: the form follows the selection of whatever tab is in front (`slickprop::on_selection_changed`,
`slickprop::nav`), and asks its question there (`slickprop::maybe_apply_then`), where the
number it holds names another device.

The same harm at the form of a pin placed on the sheet. `q` on an input, output or inout pin
opens `Edit Pin` in place of `Edit Properties`. A name typed there, a click on another tab,
`OK` (or `Apply`, or Return): the form closed, and the typed name was written into the pin
of the SAME NAME in the tab in front, which was marked edited; the pin the form was opened
for kept its name. Nothing was said.

Why: `Edit Pin` floats as the instance's form does, and `schpin::apply` addresses the pin
by its name in the sheet in front. Issue 2078 gave its guard for another tab in front to
the instance's form and to the forms that wait; this form had none.

## What it does now

The form belongs to a SHEET: one window (tab), one level, one file. With something typed and
not applied, the form does not leave its device while its own sheet is not in front: a click
on a device of another tab selects that device there and nothing else happens to the form;
Prev and Next of the form do not step. No box asks, nothing is written into any device,
nothing is selected again. One sentence says where to go; in the Command window, whole:

    Edit properties: the form holds changes for x1 that are not applied. Go back to its tab and press OK or Cancel there.

and in the status line of the schematic window its short form, the way out first:

    Go back to the form's own tab and press OK or Cancel there: it holds changes for x1

(`x1` is the device the form shows, by the name it had when the form loaded it.) Followed as
it reads: a click on tab A, then `OK` writes what was typed into that device and closes the
form; `Cancel` closes it and nothing is written.

The sentence is said once, not at every click in the other tab. It is said again after the
form's own sheet took a click that changes the selection there (the click that asks the
form's question), or after the form loaded a device anew (`Apply` does that too).

`OK`, `Apply` and Return pressed in the form while another tab is in front write nothing,
say issue 2078's sentence, and the form stays with its device and what was typed. That holds
for a READ-ONLY tab in front too (before, the form then closed without a word at `OK`, and
showed a device of that tab at `Apply`): the form's own sheet is asked first, the read-only
state of the sheet in front after it.

One level down in the form's own tab (the way down into a block, a click on a device
there): the form stays the same way, and the sentences say `sheet` where they say `tab`:

    Edit properties: the form holds changes for x1 that are not applied. Go back to its sheet and press OK or Cancel there.
    Edit properties: nothing was changed, because another sheet came in front while the form was open. Go back to the form's own sheet and press OK there.

The form's own tab CLOSED while it holds something typed: there is nowhere to go back to.
At the next click on a device the typed changes are given up, one sentence says so, and
the form follows that click as a form with nothing typed does:

    Edit properties: the changes typed for x1 were not applied, because its tab was closed.

`OK` and `Apply` pressed in that state write nothing, say that sentence and close the form
as `Cancel` does.

With nothing typed the form follows a click in another tab as before, and is then that
tab's form. In the form's own sheet everything is as before: a click on another device with
something typed asks `Apply your changes to ... before switching?`, with the right name.

Where it is: `slickprop::home_away` answers where the form's own sheet is (in front; another
tab; another level; another file; closed); `slickprop::stays_elsewhere`, asked first by
`slickprop::maybe_apply_then`, and the head of `slickprop::do_apply` ask it;
`slickprop::refind`, called there, finds a device made anew by its name
(`src/property_form.tcl`). "Something typed and not applied" is `slickprop::is_dirty`, the
test the question was asked by.

`Edit Pin` (the form of a pin placed on the sheet) is under the same rule. With another tab
in front, one level down in a block, or another sheet loaded into the form's own tab by a
typed `xschem load <file>`: `OK`, `Apply` and Return write nothing, and the form stays up
with the name typed. The sentence is issue 2078's; in the Command window:

    Edit Pin: nothing was changed, because another tab came in front while the form was open. Go back to the form's own tab and press OK there.

(`another sheet` and `the form's own sheet` one level down and for a sheet loaded in place),
and in the status line:

    Go back to the form's own tab and press OK there: nothing was changed (Edit Pin)

Back on the form's own sheet `OK` writes the pin the form was opened for and closes the
form; `Cancel` closes it and nothing is written. Its tab closed: `OK`, `Apply` and Return
write nothing, say `Edit Pin: the changes typed for p1 were not applied, because its tab was
closed.` and close the form. In its own sheet the form is as before. Where it is:
`schpin::apply` (it asks `slickprop::home_away` and answers -1; `schpin::edit_form` notes
the sheet and closes the form at `OK` and Return only after an apply that was taken),
`src/xschem.tcl`.

## Limits

- **After the way down and up again the form finds its device by name, under three guards**
  (rows DN3 to DN5, GD1 to GD3). The way down and up makes the sheet's devices anew, and the
  form holds its device by the session's own number. Back on the form's own sheet, `OK`,
  `Apply` and Return write the typed values into the device of the form's NAME, only when
  (1) exactly one instance of the sheet carries that name, (2) its symbol is the one the
  form loaded, and (3) its stored properties are, character for character, the ones the form
  loaded. One `u` takes the change back. If one of the three fails, the answer is the box
  `The object being edited no longer exists (it was regenerated or undone). Your changes
  were NOT applied.`: nothing is written, the form stays with what was typed, `Cancel` is
  the way out. Only the device the form SHOWS is found again: after the way up, Prev and Next
  to the others of a selection made before the way down move the form's counter but not its
  fields; the form goes on showing, and `OK` writes, the device its heading names (not held
  by a row). The device is known by its name, its symbol and its stored text only: two
  devices that changed names by typed commands while the form was up are not told apart.
  With `Apply to` on `All Selected` the device is NOT looked for (the way down and up leaves
  nothing selected, and the form would close over what was typed without a word): the box,
  nothing written, the form stays with what was typed (row GD4). (`Edit Pin` holds its pin
  by name: after the way down and up its `OK` writes the pin, row PD2.)
- An undo (`u`) with the form up (row UN1, the code before and now alike): a change of
  another device taken back by `u`, then `OK`: the typed values are written into the form's
  device and no box comes; the device kept its number through that undo. Where an undo makes
  the devices anew (the undo kept on disk; not driven), the same three guards decide.
- **Another file in the form's own tab and level** (the way up and then down into another
  cell; a sheet loaded in place by a typed `xschem load <file>`) is another sheet: with
  something typed the form stays and says `sheet`, at a click and at `OK`, `Apply` and
  Return, and nothing is written into that file, also where it holds a device of the same
  name, symbol and text (rows FL1, FL2). Back on the form's own sheet `OK` writes, under the
  three guards above. `Edit Pin` refuses with the sentence that says `sheet`; the form's own sheet
  loaded again, `OK` writes its pin (rows PL1, PL2). A sheet saved under another name with
  `Edit Pin` up is "another sheet" to that form: `Cancel` and open it again.
- A click in the other tab on the device that has the shown device's NUMBER there was never
  taken for a change of the selection: the form stays as before, typed or not, and nothing
  is said for it.
- With nothing typed, Prev and Next pressed with another tab in front still look their
  device up in the sheet in front (older; nothing typed can be lost there). Open 2.
- The sentences name a tab also where the sheets are in windows of their own.
- The form can lie over the status line (issue 2154, Open 1); the Command window has the
  whole sentence. With the Command window closed the whole sentence is in no window, and
  the status line has the short form.
- `Edit Pin` says its sentence at every `OK`, `Apply` and Return pressed with another sheet
  in front (a press asks for an answer), where the instance's form says its own once for a
  visit. It does not follow the selection and has no Prev and Next: a click on a device of
  another tab does nothing to it, typed or not.

## Open

1. How often the sentence is said (a choice made to build at all): once, and again only
   after the form's own tab took a click that changes the selection there or the form
   loaded a device anew. The other reading: at every click in the other tab.
2. With nothing typed and another tab in front, Prev and Next show a device of the tab in
   front by its number (older, beside the card). Options: `stay` the form does not step
   while another tab is in front; `leave`.
3. `Edit Pin` with another sheet in front (a choice made to build at all; the card names the
   instance's form and a click): `OK`, `Apply` and Return write nothing, say issue 2078's
   sentence, and the form stays with what was typed. The other reading: say the sentence
   and close the form, as the forms that wait do (what was typed is then gone).
4. The instance's form after the way down and up (a choice made to build at all): the form
   finds its device again by its name, under three guards (Limits), so that the cure the
   sentence names works. The other option: the box as before, nothing written.
