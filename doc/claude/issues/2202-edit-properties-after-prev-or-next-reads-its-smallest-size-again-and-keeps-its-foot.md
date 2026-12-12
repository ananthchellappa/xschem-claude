# 2202 — Edit Properties after Prev or Next reads its smallest size again and keeps its foot where it was

**STAMP:** `v1 claim=fixed tree=e167d3484 stamped=2026-12-12 fix=taken open=0`

Item T of the second batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`edit-properties-after-prev-or-next-onto-a-device-with-more-rows-grows-downwards-and-is-not-brought-inside-again`,
option `replace` ("read the smallest size again and bring the form inside again ... The
form moves up by what it gained when its foot would pass the edge; a form dragged shorter
than the new smallest size grows to it at that press"). First written down as two Limits of
issue 2155. Receipt: `doc/claude/left_1915_batch/receipts/R12-T-fix.md`.

## What a user did and saw

A plain resistor and a sky130 resistor selected, the pointer low on a 1366x768 screen, key
`q`. Opened on the plain resistor the form stood with its foot at 711 of 768: the rule that
places a form keeps 48 pixels free under it for a task bar. `Prev` onto the sky130
resistor, whose form has the rows Library, Cell and View where the other has the one row
Symbol: the form was 40 pixels taller and had grown DOWNWARDS, its foot at 751 and `OK`'s
at 746, inside that band, the buttons 40 pixels away from the pointer that pressed `Prev`.
The form's smallest size stayed the first device's (297 where the sky130 resistor's form
asks 337): dragged short there, the field area kept 26 pixels instead of its two rows. The
same after the master was changed in the form's Symbol field.

## What it does now

After `Prev`, `Next`, a change of the master in the form and a press on another device on
the sheet (`slickprop::nav`, `slickprop::on_identity_changed`,
`slickprop::on_selection_changed`; the press was added at the repair pass, ruled `build`),
once the fields are shown anew (`slickprop::fit_again`):

- **The smallest size is read again** (the height; the width is kept): 337 after that
  `Prev`, 297 again after `Next` back. A form dragged shorter than the new smallest size
  grows to it at that press, and its field area keeps the room it had.
- **Where growing down would take the form's foot into the band kept for a task bar, the
  form moves up by what it gained.** Its foot, and the buttons under the pointer, stay
  where they were: measured, the foot at 711 before and after that `Prev`, the upper edge
  from 311 to 271, which is where the form stands when it is opened on that device alone.
  What is drawn round the form (the title bar, the border) counts in the foot.
- The form's place along x and its width are never changed BY THIS RULE: between devices
  whose forms are equally wide, a form put half past a side edge by hand stays there. (What
  an older rule does when the form's width changes is a Limit below.)
- A form that fills the screen's height (issue 2203) has nowhere to go: the rows it gains
  are taken from its field area, which scrolls, and the buttons stay in view.
- A place the user chose past an edge stays the user's: a form put with its foot past the
  screen's foot keeps its foot there and all its rows, and a form whose top is above the
  screen's top is not moved at all.

## Limits

- A form that gains rows without its foot reaching that band grows downwards as before.
- Back on the first device the form gives the height back at its foot: it then stands
  higher by what it had gained (311 became 271 above). At the next `Prev` it grows down
  again, and where that takes its foot into the band it steps up by the gain once more:
  with devices of three heights in the set the form steps up at more than one press and
  settles once its foot is clear of the band (measured at the second reading over four
  devices: the upper edge from 349 to 244, the foot from 749 to 684). The five buttons are
  whole and under the pointer at every step.
- A form put low BY HAND, its foot inside the band, moves up by MORE than it gained: this
  rule moves it by the gain and the older rule that keeps a form inside the screen moves
  it too, and the two add up (measured at the closing read, a gain of 40: the upper edge
  from 46 to 0 at 1366x768, from 358 to 284 at 1920x1080). "The foot stays where it was"
  holds for the place the placing rule gave. The five buttons are whole and on the screen
  at every step.
- Older, the same before this issue: where `Prev` or `Next` changes the form's WIDTH (a
  device named by its file with a long Symbol text: 689 wide where it was 539), a window
  manager stands the wider form elsewhere along x (under openbox at 675 where it was 819,
  and at 675 where a hand had put it at 1097), and it does not go back. With no window
  manager x stays.
- A form that has a size of its own (dragged to a size, or opened at the size it was left
  at earlier in the session) does not grow at `Prev` and `Next`: its field area gives the
  rows, as before, and only the smallest size acts on it.
- The band is the one the placing rule keeps: a CONSTANT of 48 pixels (`screen_usual
  taskbar`), not read from the screen or the window manager; it is 48 on a screen with no
  task bar too. Whether a task bar covers that band on a Windows X server is not known here.
- A line of a corrected value (issue 2167) keeps its own rule (the form grows down by the
  line, up only by what is missing): rows P8 here and G1 to G7 of
  `test_limits_line_in_form_2167`. A line that stood at the press goes with the fields
  shown anew, as before, and the form is then not moved.
- The new size is read where Tk waits for the display's answer; a display that does not
  answer in that time leaves the form where it is.
- The rule of issue 1955 still looks at a form again while its size changes, for 1.5 s from
  its first appearance: a `Prev` pressed that fast is seen by both.
- Nothing of issue 1955's open question (how far past an edge a place may stand, the owed
  ruling `rule 1955`) is decided here: a place the user chose is never judged.

## Ruled at the second reading (the driver's rulings, `/home/analog/gbs15/R13/rulings13_T.md`)

- **"The edge" is the upper edge of the band kept for a task bar, not the screen's own
  foot**: confirmed as built. The card's words are "moves up by what it gained when its
  foot would pass the edge". Measured first: the placing rule puts a form 48 pixels clear of
  the screen's foot and a device gains 40, so against the screen's own foot the card's case
  (711 to 751 of 768) would not move at all, and the Limit of issue 2155 it answers ("its
  foot then stands in the band the rule keeps free for a task bar") would stand.
- **A press on another device** (the form then shows that device) gained the same rows and
  still grew downwards (the foot from 711 to 751, the smallest size not read again): ruled
  `build`, and built: row `T2202-P11`.
