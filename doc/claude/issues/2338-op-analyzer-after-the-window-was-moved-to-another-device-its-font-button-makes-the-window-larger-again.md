# 2338 — OP Analyzer: after the window was moved to another device its font button makes the window larger again

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=2`

Item M of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
Found on 17 December 2026 by the closing reader of issues 2315 and 2316, beside that
item, and built on the driver's brief of that day under the standing delegation of 11
December. The fault is older than that round. Receipt:
`doc/claude/left_1915_batch/receipts/R15-M-fix.md`. Suite:
`tests/headless/test_opa_font_step_after_device_change_2338.tcl`.

## What a designer did and saw before

The button `aA` of the OP Analyzer's toolbar makes the text one size larger (with
Control one size smaller), and the window grows with its content: 940x561, then
1019x609, then 1108x633 on a screen of 1366x768. That held only until the window was
moved to another device. After Tools > `OP Analyzer` on a second transistor (the window
that is open is then built again for that device), and also after going back to the
first one, the button still changed the text and the window kept the size it had: it
stayed 940x561 while its content asked for 1019x609 and then 1108x633, so the larger
text had to make do with the smaller window.

**The cause.** `opaw::build` ends with `raise_toplevel` (`src/xschem.tcl`). For a window
that is on the screen already, that proc reads the window's geometry, takes the window
off the screen and puts it back (the way a window is brought to the front here), and
writes the geometry it read back to the window. A size written that way is a size GIVEN
to the window, as a drag of its frame gives one, and from then on the window no longer
takes the size its content asks for. A window opened for the first time is not on the
screen yet when `opaw::build` ends: the proc takes its other branch and writes nothing,
which is why the button worked until the first device change.

## What it does now

`opaw::build` notes, before it builds the window again, whether the window is as large
as its content asks, that is, whether nobody gave it a size. If so, the size
`raise_toplevel` wrote is taken back after it (the place stays), so the window follows
its content as it did before: after a device change `aA` makes it 1019x609 and 1108x633
again, and Ctrl+`aA` smaller again, the same sizes as before any device change.

Kept, each measured before the change and held by a row:

* **A size given in both directions stays** (a drag of the frame's corner, or a size a
  script writes). Before any device change a window made 1000x640 (or 900x500) keeps
  that size at every press of `aA` and Ctrl+`aA`. It keeps it when the window is moved
  to another device, and at the button there too.
* **In view at 1366x768.** The window grown by two presses ends at 257,130 with its
  right edge at 1365 and its status line's bottom at 759, on a screen of 1366x768
  under openbox, after a device change exactly as before one (the window manager moves
  a window that grows towards the screen's edge).
* **No other size on the way.** While the window is moved to another device it has only
  the size it had and the size the new content asks for.
* **A second analyzer window** (only a script can make one) keeps its place and its size
  when the first is moved to another device; the font button changes the text of both,
  as before, and both grow.

## Limits

* "Nobody gave it a size" is read as: the window is exactly as large as its content
  asks at the moment it is built again, and its last change of size gave it what its
  content asked at that moment (`opaw::_sized`). A window dragged back to exactly that
  size counts as not dragged. A window whose size is still on its way when the device
  changes (the button pressed and Tools > `OP Analyzer` at once, before the window has
  taken its new size), or one the window manager holds smaller than its content asks (a
  content larger than the screen), counts as sized by hand and keeps the size it has, as
  before this change.
* **A window made wider or narrower at ONE edge is not cured.** Tk keeps the two
  directions apart: a drag of one edge gives the window a width and leaves its height to
  the content. Before a device change such a window keeps its width and follows the text
  in height (871x561, then 871x609 at `aA`). After a device change it keeps both
  (871x561 stays while its content asks for 1019x609): for it the fault of this issue is
  still there in the other direction. `opaw::build` takes it as sized by hand and leaves
  the size `raise_toplevel` wrote, which holds both directions, and a script has no way
  to give one direction alone back. It goes with the family below. A window made WIDER
  does the same as one made narrower, whatever was done between: its table asks for the
  width it has as soon as a style of the toolkit is set anywhere in the program (ASE-L
  sets one), such a window is then as large as its content asks, and so the size a
  window got by hand is remembered from the moment it gets it, not read off the sizes
  at the next Tools > `OP Analyzer`.
* **The family is not cured.** `raise_toplevel` writes the size back for every window it
  brings to the front, and the windows that follow their content stop doing so there:
  the Results Display Window from its first print on (893x498 stays where its content
  asks for 890x493), the forms `Add Pin` and `Add Wire Label` after their key was
  pressed a second time while they are up, the Command window, ASE-L's session window
  after Select On Design. The cure at the cause (the place written back, never the
  size) was tried in a probe and NOT built, because two other windows then change in a
  way a designer sees: the forms take the width of their next message (`Add Pin`
  539x133 becomes 498x133, `Add Wire Label` 616x154 becomes 396x154, as a NEW form
  does today), and a design window that had a size written before it was maximized (by
  a script; by reading, also one whose place was saved) and is then brought to the
  front through the window list comes back 1366x689 where today it comes back 1366x719;
  one maximized from the size it came with comes back 1366x719 either way (the closing
  read's probe). `raise_toplevel` is as it was. The Library Manager, the Waveforms
  window at the size it comes with and a design window of 1307x1040 are the same either
  way (they have a size of their own). NOT measured: the Waveforms window after a real
  drag of its frame, at either of its two doors (the drag did not take off screen).
* A window sized by hand that stood where the window manager had pushed it up to stay
  on the screen comes back some pixels lower after a device change: 1000x640 at
  257,123, then at 257,130 on a screen of 1366x768 (its status line's bottom 766 of
  768); on 1920x1080 at 102,435, then at 102,447, its status line's bottom 3 pixels
  under the screen. So before this change too; it is the place `raise_toplevel` writes
  back.
* A window sized by hand keeps its size when the text grows, as before this change, and
  then cuts its content at the right: 871x601 by a drag, text size 12, the content asks
  for 1108x633 and the Environment row ends at `T` (the corner box is out of view).
  Ctrl+`aA` or a drag puts it right.
* After `aA`, `aA`, Ctrl+`aA`, Ctrl+`aA` the window is as high as at first and wider:
  1079x561 where it began at 940x561 (the table's columns keep their larger widths).
  So before and after a device change alike, before this change too; not cured here.
* The Calculator is not in the family: its door does not go through `raise_toplevel`,
  and it writes its own size.

## Open (to decide; the receipt has it as a card)

1. How a size made by hand is told (the window is not as large as its content asks:
   built), against a record kept at each drag of the frame.
2. The family, for a later part: the shared proc writing the place only, with what each
   window that then follows its content again should do (the two forms and their
   messages; the maximized design window), and the analyzer's content laid out before
   its raise (else the window is a strip 59 pixels high for a moment at every device
   change). Two facts for that part, as the closing read measured them: the form `Add
   Wire Label`, brought forward a second time after a name was typed, cuts its message
   today (395 of the 616 pixels it asks) and shows it whole with the place alone; the
   maximized design window differs only where it had a size written before it was
   maximized. Still to measure there: the Waveforms window after a real drag.
