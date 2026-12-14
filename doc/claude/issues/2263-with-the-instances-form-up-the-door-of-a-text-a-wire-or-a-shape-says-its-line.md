# 2263 — With the instance's form up, the door of a text, a wire or a shape says its line

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=1`

Item F, part 1, of the third batch of the twelfth round of `doc/claude/left_1915_batch/`:
the card `older-with-the-instances-form-up-q-or-properties-edit-for-a-text-a-wire-or-a-shape-does-nothing-and-says-nothing`,
option `say` (the card's recommendation, taken under the user's words of 10 December 2026:
"just go with your recommendation for all"). First written down as Open 1 of issue 2166.
Receipt: `doc/claude/left_1915_batch/receipts/R14-F-fix.md`; probes and logs in
`/home/analog/gbs15/R14/F/`. This file describes the last state.

## What a user did and saw

The form `Edit Properties` of a device is up; it floats, so the sheet stays free under it.
A text is selected (or a wire, or a rectangle) and `q` is pressed, or Properties > `Edit`.
Nothing came and nothing was said in the windows. The terminal xschem was started from got
a raw line for the text (`tcleval(): evaluation of script: enter_text {text:} normal
failed`); for a wire, a shape and the sheet's own property not even that.

Why: every one of those forms is the same window as the instance's form. With that window
taken, the form of the text could not be made, and the form of a wire or a shape returned
at once. Issue 2166 made the doors say a line under every other form; this one stayed
silent because the instance's form was left out of that question whole.

## What it does now

With the instance's form up, `q` and Properties > `Edit` for a text, a wire, a shape, or
with nothing selected (the sheet's own property) ask for no form and say the line of issue
2166, in the instance's form's own line (under its fields, where issues 2167 and 2226
speak), in the status line of the schematic window and in the Command window:

    Close the form that is open first

The form's own line is there because the form is the one place in view on a small screen
(the driver's ruling R1 of 13 December 2026 on the second reading, `verify14_F1.md`).

The form that is up keeps what was typed, and its `OK` writes it into its device. Followed
as it reads: `OK` or `Cancel` in the form, then the door opens the form it always opened.

The door is still the form's own while a DEVICE is among what is selected: `q` pressed once
more on the device, or with a text and a device selected together, refreshes the form and
says nothing, as before.

Where it is: `edit_property_refused()` in `src/editprop.c`, the one question every door
into the properties asks first (`edit_property()` calls it); it asks `form_up_say`
(`src/xschem.tcl`) a second time, with a second word, once it knows that no device is
among what is selected; `form_up_say` then also writes the line into the form
(`slickprop::limits_line`).

Measured on the code before (the rows D of
`tests/headless/test_other_form_door_says_2263.tcl`, all red there): nothing said; the
form of the text asked for and failed, the form of a wire, a rectangle and the sheet's own
property asked for and returned.

## Limits

- **The view doors and the editor are as they were** with the instance's form up:
  Properties > `View` and Ctrl+Shift+Q open `View data` beside the form, `Edit with
  editor` does what it did. The card names `q` and Properties > `Edit`.
- **A pin of a device** (one pin selected) opens its read-only viewer, a window of its
  own, as before.
- **A pin placed on the sheet, or another device, selected with the form up** is a device:
  the door is the form's own and was not changed (the form follows its devices).
- **Where the line is seen, measured.** The second reader measured the user's layout (the
  saved main window is 1307x1040) without raising the Command window: at 1366x768 and at
  1920x1080 the status line is under the screen's edge and the Command window lies wholly
  under the main window; at 2560x1440 the status line is in view. So on the two smaller
  screens the form's own line is the one place in view. Rehearsed on
  13 December 2026 in a copy of the user's settings with a real pointer and real keys,
  the Command window never raised (`/home/analog/gbs15/R14/F/look/out/l3.txt` at 1366x768,
  `l4.txt` at 1920x1080): the form of a block up, a click on a wire, `q`: the form's own
  line read `Close the form that is open first` and was in view at both sizes; the status
  line read the same under the screen's edge.
- In the status line it is a held line, as issue 2166's (issue 2166, Open 4: it stands
  there after the form is closed). The form's own line holds it until the form says
  something else or is closed; a sentence that stood there (issue 2167, issue 2226) gives
  way to it.
- A hand's click on a text, a wire or a shape while the form holds something typed first
  brings the form's own box `Apply your changes to <name> before switching?` (older); the
  second reader answered `No` there and pressed `q`: the line. No row drives that road.
- With pin selection on (the user's setting) a click near a device's pin selects the PIN,
  and `q` then opens the pin's read-only viewer, as before: no line is due there.
- With another tab in front the line is said in the window in front (row D7).
- The session log: Properties > `Edit` refused this way leaves the comment `# declined:
  xschem edit_prop`, as under every other form (issue 2192); the key writes no line.
- Without a display no form comes up and the doors answer nothing, as before.
- A line, an arc and a polygon take the road of the rectangle and say the same line (row
  D8, by `q`; Properties > `Edit` for them was read, not driven).

## Open

1. With nothing selected the door is the sheet's own property, which no card names; it had
   the same cause and the same silence, so it says the same line. Options: `keep`
   (recommended, built); `leave` it silent as it was.
