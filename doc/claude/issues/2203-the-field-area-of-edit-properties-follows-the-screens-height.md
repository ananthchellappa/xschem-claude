# 2203 — The field area of Edit Properties follows the screen's height, and a question box has a smallest size

**STAMP:** `v1 claim=fixed tree=e167d3484 stamped=2026-12-12 fix=taken open=1`

Item T of the second batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`at-1024x600-edit-properties-of-a-symbol-with-many-attributes-has-its-buttons-below-the-screen`,
option `build` ("The field area's height follows the screen's height ... one line gives the
question box a smallest size"). First written down as a Limit of issue 2155 (card D-X2).
Receipt: `doc/claude/left_1915_batch/receipts/R12-T-fix.md`.

## What a user did and saw

On a screen of 1024x600, key `q` on a device whose symbol has 30 attributes. The form's
field area took its cap of 460 pixels whatever the screen: the form was 731 high (with the
rows Library, Cell and View; 691 with the one row Symbol) and came up with its foot at 752
of 600. `OK`, `Apply`, `Cancel`, `Prev` and `Next`, at its foot, were below the screen.

Beside it: a question (`Yes`, `No`) or a word (`OK`) of `alert_` could be dragged so short
that its buttons were cut (asked to be 60 pixels high, it was).

## What it does now

- **The field area takes what the screen leaves** (`slickprop::fields_room`): what its
  fields ask for, up to the cap as before, and no more than the screen's height less
  everything else the form asks for and what stands round it (the frame). On 1024x600 the area is
  308 pixels, the form 579, its foot at 600 and `OK`'s at 595: the five buttons are whole
  and in view, with the pointer high, in the middle or low. The fields beyond the area
  scroll: the last one comes into view with the wheel or the scrollbar. The area never
  goes below its two rows.
- On 1366x768 and 1920x1080 the same form is as it was (the area at its cap).
- After `Prev` or `Next` onto a device with more rows such a form stays inside the screen:
  the rows are taken from the field area (issue 2202).
- **The box of `alert_` stops at the size it asks for**: dragged short, `Yes` and `No`
  (or `OK`) stay whole.

## Limits

- The form then fills the screen's height to its foot: no band is kept free for a task bar
  there (Open 1). On 1366x768 the same form stood with its foot 4 to 16 pixels above the
  screen's before, and does now.
- Where the frame round the form reads as nothing (no window manager, a display that hands
  back the window's own area) the placing rule keeps a title bar free above a form and
  counts a border, and the area follows the screen less those two: measured with no window
  manager, the buttons are whole and in view at 1024x600, and on 1366x768 the area of the
  form of 30 attributes is 459 against 460, the form with the two filling the screen to
  the pixel (row `T2203-S2` says which of the two it saw).
- A form opened at the size it was left at earlier in the session keeps that size.
- A screen too low for the rest of the form and two rows of fields cannot hold it: the
  two rows are kept and the buttons pass the foot.
- `save file?` (`ask_save`) already had a smallest size (360x110) and buttons that stay in
  view: measured, nothing changed there.
- A question with more text than the screen is high asks for that height and cannot be
  made smaller; it can be moved.
- The other forms are not touched: the sheet's own properties (749 high, its buttons at
  its top), the forms of a text, a wire and a pin.

## Open (the user's to decide)

1. **No band for a task bar under a form that fills the screen.** The placing rule keeps 48
   pixels free under a form it has to move. Built: the field area follows the screen's own
   height, so that the screens the user's card named (1366x768, 1920x1080) are exactly as
   they were. The alternative: the area follows the screen less that band; on 1366x768 the
   form of 30 attributes would then show 41 pixels less of its fields than before.
