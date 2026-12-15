# 2309 — The line of a refused Quit goes from the status line at Apply

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=3`

Item E of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`form-up-line-of-a-refused-quit-stays-on-the-status-line-after-apply` of the live page of
decisions (issue 2265; seen at the rehearsal of the second landing's look cards). The card's
chosen option was "not now"; what is built is the cure the card's own text names ("take the
line down at Apply too"), on the driver's recommendation, under the user's standing
delegation of 11 December 2026, and open for the user on the decisions page. Receipt:
`doc/claude/left_1915_batch/receipts/R15-E-fix.md`; logs in `/home/analog/gbs15/R15/E/`.

## What a user did and saw

Nothing is unsaved. The form `Edit Properties` of a device is up and a value is typed in it.
File > `Quit Xschem` (or Ctrl-q, Ctrl-w, the main window's close button where it ends
xschem) closes nothing and says, since issue 2265:

    Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Quit)

in the status line and in the form's own line. The user then pressed `Apply` in the form.
The value was written and nothing typed was left in the form; the form's own line went, but
the status line still told them to press OK or Cancel first. It went only when the form was
closed or at the next door. The same after `Apply` in the form `Edit Pin` of a pin placed
on a sheet, which has no line of its own. Where `Apply` had nothing to write (the typed
value taken back by hand), the line stayed in both places.

## What it does now

`Apply` takes that line down when the form holds nothing typed any more: from the status
line of the window in front, and from the form's own line where it still stands there. This
is the `Apply` of the instance's form `Edit Properties` and the `Apply` of the form `Edit
Pin`. It is the one line `Press OK or Cancel in the form ... first: nothing was closed
(...)`, with `(Quit)` or `(Close)`, told by its words. Nothing else of the press changed:
what `Apply` writes, what it says, the one undo step it makes.

`Prev` and `Next` in the instance's form take it down too, where the form's own question
`Apply your changes to ... before switching?` was answered `Yes` (the change is written) or
`No` (it is given up): the form goes on to the other device and nothing typed is left in
it. Before, the form's own line had gone there and the status line kept the line. `Cancel`
at that question keeps the typed value, and the line stays in both places.

The status line then holds one blank (an empty text would only release the line's hold and
leave its words standing, as issue 2265 found).

Where it is: `form_line_applied` in `src/xschem.tcl`, asked at the end of
`slickprop::apply_now` (`src/property_form.tcl`), by the `Apply` button of
`schpin::edit_form` (`src/xschem.tcl`), and at the end of `slickprop::maybe_apply_then`
(`src/property_form.tcl`) where the question was asked at `Prev` or `Next` and answered
`Yes` or `No`.

Measured on the code before (`tests/headless/test_refused_close_line_goes_at_apply_2309.tcl`
against the unrepaired tree, on a private display at 1920x1080): after `Apply` the status
line still read the line at File > `Quit Xschem`, at Ctrl-w and at the close button's road,
for both forms; the form's own line had gone where `Apply` wrote and stood where it wrote
nothing.

## Limits

- **Only the line of a change that was not applied.** The other line of issue 2265, `Close
  the form ... first: nothing was closed (...)` (a sheet is unsaved and the question cannot
  be asked while the form is open), stays at `Apply`: its cure, closing the form, still
  holds (row K1). So does the line of another door (`... a question could not be asked,
  nothing was done`) and every sentence of another kind (row K2).
- **Only where nothing typed is left.** An `Apply` that is refused because another tab came
  in front (issue 2078) leaves the form with what was typed, and the line is not taken down
  by this issue; that refusal says its own sentence in the status line. Read in the code,
  not driven.
- **The status line of the window in front.** Where the Quit was refused in another window
  (separate windows instead of tabs), that window's status line keeps the line until its
  next message, as at the form's close (issue 2265's Limit). Not driven.
- **`OK` is as it was.** An `OK` closes the form, and the line goes with the form (issue
  2265). An `OK` that keeps the form up (a number the limits corrected, issue 2167; devices
  of another cell left unwritten, issue 2226) says its own sentence in the status line,
  which takes the place of this line. Read in the code, not driven.
- **`Prev` and `Next`, not a change of the selection.** The same question is asked when the
  selection is changed behind the form (`slickprop::on_selection_changed`), and nothing was
  built for it. Seen once with real keys in the user's form at 1920x1080: with the line up,
  a click on an empty place of the sheet raised `Apply your changes to V1 before
  switching?`; answered `Yes` by Return, the form stayed up and the line was gone from the
  form and from the status line. Its `No`, and a click on another device, were not driven.
  A `Prev` or `Next` that asks nothing (nothing typed is left because the value was taken
  back by hand) leaves the line; `Apply` takes it down there.
- Where the status line is seen: issue 2265's Limits hold (in the user's saved layout it is
  under the screen's edge at 1366x768 and at 1920x1080, in view at 2560x1440). The rows read
  the status line's text, not a picture.
- Without a display no form comes up; the take-down itself is asked there with no form (rows
  D1 and D2) and changes only a status line that reads this line.

## Open

1. Confirm that `Apply` takes the line down only where nothing typed is left, and that the
   line `Close the form ... first` stays at `Apply`. The other option: every line `...
   nothing was closed (...)` of issue 2265 goes at `Apply`.
2. Confirm the sibling built with it: the `Apply` of the form `Edit Pin`, and an `Apply`
   that had nothing to write (the typed value taken back by hand). The card names the
   instance's form after an `Apply` that wrote.
3. Confirm the second sibling: `Prev` and `Next`, the form's question answered `Yes` or
   `No`. Built for those two buttons alone; the other option adds the same question asked
   at a change of the selection behind the form.

## Suite

`tests/headless/test_refused_close_line_goes_at_apply_2309.tcl` (both lists). D1 and D2 the
take-down itself with no form up (both arms); A1 to A3 the instance's form after File >
`Quit Xschem`, after Ctrl-w and after the close button's road; A4 an `Apply` that had
nothing to write; P1 and P2 the form `Edit Pin`; N1 to N3 `Next` answered `Yes` and `No`
and `Prev` answered `Yes`, with the product's own question box pressed; N4 `Cancel` there
(the line stays); K1 and K2 what stays; U1 one key further (the Quit again, then `u`). The tip-of-the-day question is `refused-quit-line-goes-at-apply`.
