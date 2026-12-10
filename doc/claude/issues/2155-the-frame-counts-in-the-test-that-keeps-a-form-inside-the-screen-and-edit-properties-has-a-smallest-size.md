# 2155 — The frame counts in the test that keeps a form inside the screen, and Edit Properties has a smallest size

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=3`

Item X of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`edit-properties-form-opened-low-on-the-screen-is-cut-by-the-screens-lower-edge`, option
`frame`; first written down by look L of the tenth round, finding F1). The receipt is
`doc/claude/left_1915_batch/receipts/R11-X-fix.md`; the probes and logs are in
`/home/analog/gbs15/R11/X/`. This file describes the last state.

**A look on the user's own screen is owed** (the card asks for it; see "Not measured").

## What a user did and saw

`q` on a device with the pointer low on the sheet. On a 1920x1080 screen, in the user's form
(the bench `tb_bandgap`, down into `bandgap`, made editable, a click on `x8`, `q`), the Edit
Properties form came up with its lower edge 13 pixels below the screen: the words of `OK`,
`Apply` and `Cancel` could be read, the lowest 9 of their 41 pixels were cut. Closed with
`Cancel`, the form left that place to the session, and every later form opened there. Dragged
down to 150 pixels high, the form drew no button at all.

The cause, by proc. The rule of issue 1955 that keeps a form inside the screen
(`geom_inside_screen`, called for a form through `place_inside_screen`) took the place
`wm geometry` answers and the window's OWN height. Under a window manager that draws a frame,
that place is the frame's corner, and the window ends a title bar lower (20 pixels under
openbox): a form whose lower edge was 1 to 20 pixels past the screen was judged inside and
left there. The form set no smallest size, and its fixed rows are packed before its button
row, so a form dragged shorter than those rows had nothing left for the buttons.

## What it does now

- **The frame is counted in that one test.** Where the place is the frame's corner, the span
  tested is the window's own size and what is drawn round it: a border on each side; the title
  bar, the window's menu bar and the lower border (`screen_frame_drawn`, read from the display
  by `screen_frame_read`, the reading `screen_frame` already took for its margins). A form
  whose frame passes an edge at all is moved back just far enough, as a form further out
  always was: it ends with its own area 58 pixels above the lower edge (the room the rule of
  issue 1955 keeps for a frame and a task bar).
- **A form that fits is where it was, to the pixel.** Measured on the code before and after, at
  1920x1080 and at 1366x768, for Edit Properties, the form of a pin, a question and the sheet's
  own properties, each opened by the pointer with room on every side, 30 pixels and 1 pixel
  above the lower edge, exactly at it, 1, 2, 10 and 21 pixels past it, and in the screen's
  corner: every form whose frame was inside the screen (also one that ends exactly at the
  edge) and every form in the corner came up at the same place; the only ones that moved are
  those whose frame passed the lower edge by 1 to 21 pixels.
- **Where the frame reads as nothing, nothing changes.** On a display that reports the
  window's own area (no window manager; the reading issue 1955 has of the user's own X
  server), what is drawn is nothing, the own size is the whole span, and every answer is the
  one of issue 1955, character for character.
- **The session no longer keeps a place past the edge for its later forms**: the first form
  is moved in, and that is the place `Cancel` or `OK` leaves.
- **Edit Properties has a smallest size** (`slickprop::min_size`). Dragged short, the field
  area gives way and scrolls, down to two rows of fields (66 pixels, all of the fields where
  they are less: `slickprop::min_fields`); there the form stops, with `Prev`, `Next`, `OK`,
  `Apply` and `Cancel` whole. Its smallest width is the button row's. For the form of `x8`
  (539x530) the smallest size is 539x337; for a MOSFET of the `sky130` library (539x731) it
  is 539x337 too, and for the read-only form of `x8` (491x557, with its red line) 491x364.
- **The form `q` opens on a pin has a smallest size too**: the size it asks for (it has no
  part that can give way).

Measured in the user's form after the change (off screen, openbox): at 1920x1080 the forms of
`x8`, `x2`, `x9` in `bandgap` and of `V2`, `V5` on the bench end 58 pixels above the screen's
lower edge; the form of `x10` (604 high) and of a MOSFET (731 high) end 5 pixels above it, as
before (they grow after they are shown and the window manager lifts them). At 1366x768: `x8`,
`x2`, `x9`, `Q1` 58 pixels above, `x10` and the MOSFET's form 5 pixels above (the MOSFET's
own area is 32 to 763 of 768). No button below the screen in any of them.

## Which windows go through the test

Every window issue 1955 lists: the main window, a second schematic window, a detached tab and
the Waveform Viewer (`set_geom`), the Calculator, the forms that open by the pointer
(`place_inside_screen`), the forms opened where they were left earlier in the session
(`geom_remembered_inside`), and now the `Info window` (issue 2156).

## Not measured

- **The user's own X server and window manager.** Issue 1955's notes say it reports a
  window's own area, not the frame. If so, there is no band there and nothing changes there;
  what could hide the buttons on that screen is the task bar, which this cure does not
  address (the card's second cure, not chosen). The look asked on the card: on your own
  screen, `q` on `x8` inside `bandgap` with the pointer low on the sheet; are `OK`, `Apply`
  and `Cancel` whole, cut, or under the task bar?
- A window manager other than openbox; a second monitor.
- A drag by hand: the smallest size is given to the window manager as a hint and the window
  manager stops the drag. Measured here is a size asked for by the program, which Tk holds to
  the smallest size itself.

## Limits

- The frame is read on the main window (it has stood long enough for its reading to be
  true), and the lower border is taken to be as wide as the left one. A window manager that
  draws another frame round a form than round the main window is off by the difference.
  Where the main window has no title bar of its own (full screen), the frame reads as
  nothing and a form by the pointer is tested on its own size, as before this change (the
  reading was measured in full screen; a form was not opened there). Where the main window
  is not on the screen (minimised), the frame is read on the form itself. Measured by the
  second reader of the round: Edit Properties, which is on the screen when it is placed,
  reads its own frame and is brought in whole; a window that is not shown yet reads nothing
  and is tested on its own size, as before this change.
- A saved place of a window is tested with its frame as well. Under a window manager that
  draws a frame, a main window saved with its frame 17 pixels or more past the lower edge
  (and its own area inside, or within the tolerance of 16) is now brought inside when it is
  loaded; before, it stayed until its own area passed the edge by more than the tolerance.
  Measured on the main window under openbox (a title bar of 20, a menu bar of 30, a border
  of 1): a saved place whose frame passes the lower edge by 17, 30 and 60 pixels is brought
  inside, where each of the three was kept before; by 16 pixels or less it is kept, as
  before. Where nothing is on the screen yet to read the frame on (the start), the frame
  reads as nothing and the test is the one of issue 1955.
- A form whose own area ends exactly at the screen's edge has its lower border past it by one
  pixel and is moved up like any other.
- **Eight forms that stood whole before now come up 53 pixels higher when opened low.** The
  question (`alert_`), the sheet's own properties, the wire's form, the text form, Search,
  attach labels, `save file?` and the one-line question, opened by the pointer with their
  frame's lower edge 1 to 21 pixels past the screen, were lifted by openbox itself and stood
  with their own lower edge 5 pixels above the screen's (763 of 768, 1075 of 1080). The rule
  now moves them first: 58 above (710 of 768, 1022 of 1080). At the right edge, frame 1
  past: 6 to 7 pixels further left. Nothing was or is out of view; only Edit Properties and
  the pin's form were cut. Measured by the second reader of the round at 1366x768 and
  1920x1080 under openbox.
- On a screen 600 pixels high Edit Properties of a symbol with 30 attributes (691 high, the
  field area at its cap) is taller than the screen and its buttons are 112 pixels below it;
  the sheet's own properties (749 high) pass a 768 screen by 2, with their buttons at the
  top. Older, measured by the second reader at 1024x600; not cured here (the card's second
  cure, the field area following the screen, is what would).
- A form that grows past the screen after it is shown is lifted by the window manager, not by
  this rule, and ends 5 pixels above the edge under openbox: as before.
- The smallest size is read when the form is built. `Prev` and `Next` onto a device whose
  form has other fixed rows do not read it again. Measured at the round's join (a form opened
  on a plain resistor, `Prev` onto a library resistor, whose form has the Library, Cell and
  View rows where the other has the one Symbol row): dragged to its smallest the form keeps `OK`, `Apply`, `Cancel`, `Prev` and `Next`
  whole and inside the screen, and its field area keeps less than the two rows (row JN6 of
  `test_count_correction_said_2154` holds the buttons; the other way round the form only
  stops higher than it need). At that `Prev` the form grows downwards by the rows it gains
  and is not brought inside again (the Limit above): opened by a pointer low on the screen
  its foot then stands in the band the rule keeps free for a task bar. Both are one open
  card of the join (`doc/claude/left_1915_batch/receipts/R11-JOIN-JN.md`, O1). A sentence
  about a corrected count (issue 2154) stands in the schematic window's status line and adds
  no line to the form (rows JN4 and JN5 there).
- The questions (`alert_`) have no smallest size: a question asked to be 60 pixels high has
  its `Yes` and `No` cut (measured: `/home/analog/gbs15/R11/X/probes/p_short.tcl`). The forms
  for a text and a wire stop at the size they ask for, the sheet's own properties at 40 lines
  of 90 characters: all three were so before. Not measured for a smallest size: the text
  editor form, the "unsaved changes" question, the search and attach-labels forms, a one-line
  question.
- The card's second cure (a task bar's height kept free under a form by the pointer, the
  field area following the screen) and its third (a place of its own for the form) are not
  built.

## Open (the user's to decide)

1. **The form of a pin has a smallest size too** (the size it asks for). The card names Edit
   Properties; `q` on a pin opens this form through the same door, and it lost its three
   buttons the same way. The alternative: leave it without one.
2. **Two rows of fields stay at the smallest size** (66 pixels). The alternatives: one row, or
   no field at all (the form then stops at its buttons).
3. **A saved or remembered place is tested with its frame** (see Limits). It is one question
   with issue 1955's Open 1 (how far past an edge a place may stand) and the owed ruling
   `rule 1955`: this change moves what that tolerance is measured on. The one test is
   shared, so the saved place of a main window, a Waveform Viewer or the Calculator, and the
   place a form was left at earlier in the session, are read the same way as a form's by the
   pointer. The alternative: count the frame only for a place the program chose (a form by
   the pointer), and leave a saved place to the own size.
