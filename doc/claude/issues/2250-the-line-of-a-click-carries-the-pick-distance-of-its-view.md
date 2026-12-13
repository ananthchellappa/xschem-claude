# 2250 — The session log's line of a click carries the pick distance of its view, so a replay finds what the click found at any zoom

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=3`

Item B, part 1, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `session-log-with-the-stock-settings-a-click-beside-a-wire-is-not-found-again-in-a-
zoomed-view` (O24; first written down in the Limits of issue 2225), answered by its
recommendation under the user's words of 10 December 2026 ("The click's line carries the pick
distance of the session's view. A replay then finds what the click found at any zoom").
Receipt: `doc/claude/left_1915_batch/receipts/R14-B-fix.md`. Suite:
`tests/headless/test_click_line_pick_distance_2250.tcl` (registered, both lists; rows W run on
every arm, rows C read the session log and run with `--logdir`).

## What a user did and saw

With the stock settings (no crosshair standing for the pointer) the line of a click names the
arrow's own place since issue 2225; with the crosshair standing for the pointer it names the
snap point. A wire is picked within a few pixels of that place, so on the sheet that distance
follows the zoom, and the view is not in the log.

- A click 3 beside a wire, then the Delete key: the wire is deleted. The log held

      xschem select_at 2.894538869 -59.85094037
      xschem delete

  Given again in a view zoomed in 7 steps or more (measured at 7, 10 and 15 steps), the first
  line found nothing and the Delete deleted nothing. Given again at the view of the whole sheet
  and zoomed out 5 and 10 steps it found the wire.
- With the crosshair standing for the pointer, in a view zoomed out 3 steps: a click whose
  snap point, (10,-60), lies 10 beside the wire takes the wire, and Delete deletes it. The log
  held `xschem select_at 10 -60`. Given again at the view of the whole sheet, or zoomed in 3
  steps or more, it found nothing and the Delete deleted nothing (on the suites' bench 18 of
  240 such replays lost their object: a click beside a wire's middle and beside its free end).
- The other way round, measured while this was built: in a view zoomed in 5 steps, a click on
  the device V1 at a place inside its box and 7 from the end of the wire above it takes V1,
  and the Delete deletes V1. Given again at the view of the whole sheet, or zoomed out, the
  same line took the WIRE (it is the closer of the two once the distance reaches it), and the
  Delete deleted the wire and kept V1. This one is older than issue 2225.

## What it does now

**The line of every click ends with the pick distance of the view it was made in**, in the
sheet's units:

    xschem select_at 2.894538869 -59.85094037 -pick 9.034039955
    xschem delete

and **`xschem select_at x y -pick <d>` looks within that distance of the place**, whatever the
view. Given again in this xschem and in fresh ones zoomed in 7, 10 and 15 steps and out 5 and
10 steps, and in this xschem with its window made 760x560 and the view zoomed in 12 steps, the
two lines delete the wire the session deleted and nothing else; `u` gives it back (rows C1 to
C3). The click on V1 beside the wire's end, made zoomed in 5 steps, deletes V1 and not the wire
at the view of the whole sheet, zoomed out 5 steps and zoomed in 10 (row C5). A click of the
net highlight mode beside a wire highlights the same net at any zoom (row C8).

The word is written on every click's line, whatever the click found: which object is the
closest depends on what else the distance reaches.

**With the crosshair standing for the pointer the line names the snap point, as it always
did, and ends with the word too**:

    xschem select_at 10 -60 -pick 15.61082104
    xschem delete

Given again at the view of the whole sheet and in fresh xschems zoomed in 3, 5 and 10 steps
the wire is deleted as in the session (row C9); ten kinds of click made at four views and
given again at six find what they found in all 240 replays (row C10); every snap point of the
sheet clicked at three views, each line of a click that found something given again at eight
(row C11: none finds another object; the only replays that lose theirs are clicks on the edge
of a text's box, the Limit below). The place the line names is byte for byte what it was; the
line is longer by the word.

**The command.** `-pick <d>` may stand before or after `add`; the command answers the row it
always answered. A `<d>` that is no number above 0 (`-pick` alone, `abc`, `0`, `-3`, `5x`,
`nan`) is refused with `xschem select_at: -pick needs a distance above 0.` and lets nothing go
(row W6). The distance is read by that one command and not kept (row W4). The command's own
line names the place and the distance as they were given, so a log given again by a typed
`source` writes a log with the same word (row C7); a command without the word writes its line
without it and reads the view's distance, as it did.

## Limits

- **A log written before this issue has no word and replays as it did**: the line reads the
  distance of the view it is given in (row C6: the wire is deleted at the view of the whole
  sheet and not in a view zoomed in 10 steps).
- **A typed `xschem select_at x y` without the word** reads the view's distance and writes its
  line without it: a script's line is what the script said.
- **A text is found by its box, and the box of a text is not the same in every view**: a
  click on the very edge of a text can find it in one view and not in another. Measured in row
  C11: clicks on the right edge of the bench's text, made at one view, found nothing at one of
  the eight views they were given again at and the text at the other seven, with the word or
  without it (fewer than one replay in a hundred; the row counts them apart). Read, not
  proved: the letters are as wide as the view's font makes them. The distance does not reach
  it; only a line that names the text by its number would.
- **A click that takes a pin** writes `xschem select pin <n> <pin>` (issue 2225), by number,
  and needs no distance. The pin's own pick distance is the view's.
- **The word is new to an xschem of before this issue**: there the command ignores words it
  does not know, so a log written now replays there as a log of before did (a word that is no
  distance is ignored there too, where this xschem refuses the line and a replay stops at it).
- **The distance is read as a number.** A typed `-pick 0x10` is taken as 16 and its line says
  `-pick 16`; a figure with more than ten digits is written with ten. A distance above 0 too
  small to reach anything (`-pick 1e-200`) is taken: the command then finds nothing and, as a
  click on the empty sheet does, lets the selection go. `-PICK` in capitals is a word the
  command does not know and is ignored.
- **The distance is the view's whole pick distance, not the click's own distance from the
  object.** On the sheet as the session had it the line finds the same object. On a sheet
  that DIFFERS it finds whatever is the closest within that distance, as the click would have.

## Open (the user's to decide)

1. **The crosshair's line carries the word (built; a decision of 13 December 2026 made under
   the user's standing words, which the user can overrule).** Measured by the second reader
   of part 1 on the suites' bench with a free wire, a text and a launcher added (the receipt
   names the report): of 3,207 lines of clicks on snap points that
   found something, 1,015 could lose their object at some zoom without the word (all beside a
   wire). The other options: leave the line as it had always been (those clicks are then not
   found again zoomed in three steps or more); or write the word only where what was found
   does not lie exactly under the point (1,007 of the 3,207 lines gain the word, 2,200 stay
   byte for byte, and 8 of those 2,200 are still wrong: a place inside a device's box near
   the end of a wire).
2. The word is written on EVERY click's line, also where the click found a device. Options:
   keep it (built: the case of the device beside a wire's end was measured wrong without it);
   or write it only where the click found a wire, a line, an arc, a polygon or a rectangle's
   border, which leaves a device's line as it was and that case uncured.
3. The word's name and its place in the line: `-pick <d>`, last. The other spelling
   considered: a bare number after the place.

## Suite

`tests/headless/test_click_line_pick_distance_2250.tcl`, registered in both lists of
`tests/run_regression.tcl`; the helper `tests/headless/press_lines_2249.tcl` (shared with the
suite of issue 2249) starts the fresh xschem. Rows W (every arm: the command's word at six
zooms, a line and a rectangle's border, the refusals; W9 the rows' own readers of a click's
line, `allpick` and `nopick`, which take only a number above 0 for a distance), C (the
click's line and its replays; C4 and C9 to C11 the crosshair's line).
Rows of three older suites that quote a click's line were turned with it: SA8b of
`test_select_at`, RD2241-R1 and RD2241-R3 of `test_log_ends_as_session_2241`.
