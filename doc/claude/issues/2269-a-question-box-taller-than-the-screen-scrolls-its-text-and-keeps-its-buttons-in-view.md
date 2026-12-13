# 2269 — A question box whose text is taller than the screen scrolls its text and keeps its buttons in view

**STAMP:** `v1 claim=fixed tree=c81bc62c2 stamped=2026-12-13 fix=taken open=4`

Item G of the third batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`a-question-box-whose-text-is-taller-than-the-screen-keeps-its-buttons-in-view`, option
`build` ("The text scrolls and the buttons stay in view"): the card's own recommendation,
taken under the user's standing words of 10 and 11 December 2026 ("just go with your
recommendation for all"; "keep following your recommendation on any decision point"), not
answered by the user card by card; the user can overrule it. The user's words of 6 December
on forms: a dialog keeps its buttons in view or scrolls. What the
box's smallest size is then was decided by the driver on 12 December
(`/home/analog/gbs15/R14/rulings14_plan.md`, point 10: "the floor follows"), under the
user's words of 11 December; the user can overrule it. First written down as open card T-11
of `doc/claude/left_1915_batch/receipts/R12-T-fix.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R14-G-fix.md`. Suite:
`tests/headless/test_tall_question_box_scrolls_2269.tcl`.

## What a designer saw

A question or an alert whose text has more lines than the screen is high (a long list of
names in a message, a long error text): the box was as tall as its text, taller than the
screen, and its buttons, at its foot, were under the screen's lower edge. Return and Escape
still answered it, for someone who thought of them. Since issue 2203 the box could not be
dragged smaller than that either. The same held for the box `Ask Save` with such a text.

## What it does now

The two procs that make these boxes, `alert_` (every alert with `OK` and every Yes/No
question it asks: File > Reload's, `Overwrite <file>?`, the messages the engine shows) and
`ask_save` (`Ask Save`, and the boxes made from it under another title), ask `box_text_scrolls`
once the box is built:

- **A box that fits the screen is not touched**: it looks as it did, keeps its smallest
  size as built (the size it asks for, for `alert_`; 360 by 110 for `ask_save`), and takes
  the road to the screen it always took: it is placed before it is shown (issue 1955's
  rule), is put on the screen once, and ends at the same pixel as before, also where it is
  asked with the pointer by an edge of the screen (rows G: each of the four ordinary boxes
  against the same box with the rule taken out).
- **A box that would be taller than the screen** (its height, with what the window manager
  draws round it, is more than the screen's) shows its text in a field that scrolls, with a
  scrollbar at its right, in the label's own font and colours. The box is then as tall as
  the screen allows: the screen's height less what the rule of issue 1955 keeps free round a
  window that has to move (the title bar and a task bar's height; `screen_frame`), in whole
  lines of the text. Its buttons are whole and in view. It too is put on the screen once,
  at the size it ends with, and near the pointer as every box is (rows H: by the lower right
  corner and by the upper left one; without a line of `box_text_scrolls` that tells the
  window its place again once the field is in, the box came up at the screen's upper left
  corner under openbox, wherever the pointer was: measured).
- The text is moved by the wheel over it, by the scrollbar, and by Page Up, Page Down, Up and
  Down where the box has the keyboard: on a button, in the text field (where a click into
  the text puts it: Down and Up move the text one line) and on the scrollbar (where Tab
  puts it: one press of Down moves ONE line; row U1). **Return, Escape and the letters
  answer as they did.**
- **The smallest size of such a box of `alert_` is what it then asks for** (the box with its
  field), so it still cannot be dragged smaller than it asks, and what it asks fits the
  screen. The box `Ask Save` keeps the smallest size it always had: dragged short, its
  buttons stay and the field gets shorter (row S2).

(`box_text_lines`, `box_text_scrolls` in `src/xschem.tcl`; one call each in `alert_` and
`ask_save`.)

## Limits

- **Only the two boxes above.** A box of Tk's own (`tk_messageBox`) and the forms of the
  editor are not changed.
- "Taller than the screen" is asked of the screen as Tk reports it (`screen_room`: on a
  Windows X server that shows several monitors as one screen, all of them together), with the
  frame as it is measured on the main window. A box that is taller than what is left beside a
  task bar and still fits the screen is left as it is, as before.
- The field is never less than three lines high, also on a screen too short for them.
- The text in the field wraps at the field's width, which is the label's width in whole
  characters: a line can break at another word than it did in the label.
- With the keyboard in the text field (where a click into the text puts it) Escape still
  answers the box (rows E), and so do Return and the letters `y` and `n`, from the field and
  from the scrollbar (typed with real keys by the second reader's probe, not rows of the
  suite).
- Tab now stops on the scrollbar of a tall box on its way round the buttons (a box that
  fits has none).
- With the keyboard in a line of text when the box is asked (issue 2227's rule: the box
  does not take it) the keys go to that line; the wheel and the scrollbar move the text.
- Not measured on the user's own X server.

## Open (to decide)

1. CONFIRM. Which boxes: `alert_` and `ask_save`. The card's measurement was a question of
   `alert_`; the box `Ask Save` had the same fault (measured, rows S of the suite, red on
   the code before) and is cured by the same proc. The other side: `alert_` alone.
   Recommended: as built. Undo: the `box_text_scrolls` line of `ask_save` is taken out.
2. CONFIRM. How tall: the screen's height less the frame and a task bar's height (the
   margins of issue 1955's rule), not the whole screen. Recommended: as built. Undo:
   `box_text_scrolls` hands `box_text_lines` the screen's height in place of the room of
   `screen_room` and the frame of `screen_frame`.
3. CONFIRM. The smallest size: for `alert_` what the box with its field asks for (the
   driver's point 10); for `Ask Save` the 360 by 110 it always had. Recommended: as built.
   Undo: nothing was built for it and there is nothing to take out (the floor is the one
   `dialog_minsize_floor` gives `alert_` and `ask_save`'s own `wm minsize`); another floor
   would be a `wm minsize` line at the end of `box_text_scrolls`.
4. CONFIRM. The keys Page Up, Page Down, Up and Down move the text where the box has the
   keyboard, in its text field and on its scrollbar too. The other side: the wheel and the
   scrollbar alone. Recommended: as built. Undo: the `bind` lines for `Next`, `Prior`,
   `Down` and `Up` in `box_text_scrolls` are taken out.

## Rows

`tests/headless/test_tall_question_box_scrolls_2269.tcl`: `P1` the arithmetic (both arms);
on a display, for a room of 1024x600, 1366x768 and 1920x1080 (the smaller rooms by standing
in for `screen_room`, each also run for real with `AUDIT_SCREEN`): `A-<room>` a Yes/No
question of 150 lines (the field, the box inside the room, the buttons whole and on top, the
wheel, Page Down, the scrollbar, the smallest size; Return is Yes), `E-<room>` Escape is No,
`S-<room>` the box `Ask Save` (Escape is Cancel); `S2` that box dragged short (its buttons
stay whole, the field gets shorter); `F1`, `F2` boxes that fit are as they were; `F3` an
alert with `OK` alone. On the code before, every row but `F1` and `F2` is red. `G-<room>`
the four ordinary boxes asked with the pointer 25 pixels from the room's lower right corner:
how often each is put on the screen, its place and size then, where it moves afterwards and
where it ends, against the same box asked with `box_text_scrolls` stood in for by a proc that
does nothing; `H-<room>` a tall question and a tall `Ask Save` by the lower right corner and
a tall question by the upper left one: put on the screen once, at the size they end with,
at the pointer's side of the room;
`U1` Down and Up in the text field, Down on the scrollbar. Rows G, H and U1 were red on the
first cut of this issue (the box was shown before it was placed: an alert appeared 53 pixels
lower and moved, `Ask Save` by the lower edge ended 14 pixels higher than before, a tall box
appeared at its full height first; Down in the field moved nothing and Down on the scrollbar
moved two lines).
