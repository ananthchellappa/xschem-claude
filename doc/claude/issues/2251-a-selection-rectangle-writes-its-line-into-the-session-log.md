# 2251 — A selection rectangle writes its line into the session log, and Escape that lets the selection go writes its line

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=4`

Item B, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the decision `selection-rectangle-line-third-batch` (D50, taken on the live page of decisions
under the user's words of 11 December 2026; first written down in the Open list of issue 2241),
and the ruling on the second reading of part 1 of this item: every gesture that lets the
selection go writes a line. Receipt: `doc/claude/left_1915_batch/receipts/R14-B-fix.md`.
Suite: `tests/headless/test_rectangle_line_2251.tcl` (registered, both lists; rows K run on
every arm, rows L, F and E read the session log and run with `--logdir`).

## What a user did and saw

A rectangle dragged over the sheet selects what it holds. It wrote nothing into the session
log, on every build:

- **R1 clicked, then a rectangle dragged round V1, its two labels and its two wires, then the
  Delete key.** The session deletes those five objects. The log held the click's line, the
  line of the press on the empty sheet (`xschem unselect_all`, issue 2242) and `xschem
  delete`; Tools > `Replay action log...` on those lines deleted nothing of the five (measured
  by a reader with two xschem on another bench: the replay deleted one device where the
  session deleted five other objects).
- **R1 clicked, then a rectangle on the empty sheet with Ctrl held.** It takes nothing and
  lets R1 go, with no line: the replay kept R1 selected, and the next key acted on it. The
  same with Alt held over R1 (the rectangle that unselects), and with Escape where the setting
  `escape_deselects` is on.
- **In the profile without the Cadence keys, R1 clicked, then a drag begun on V1 with Ctrl
  held.** A drag is a rectangle there: the session ends with V1 alone; the replay ended with
  R1 and V1 (the press's line says `add` since issue 2249, and nothing said that the
  rectangle let both go). The same on a read-only sheet and one level down in a block.

## What it does now

**A rectangle that took or let go something writes its line at its release**: the command a
script has for an area, with the words that say what the hand's rectangle did.

    xschem select_inside -60.02363704 -129.8202912 59.84633603 129.9883835 replace nostretch

- `replace`: in place of the selection (the plain rectangle lets the selection go first).
  Without it the rectangle added (Shift held, or a rectangle of a few pixels, which lets
  nothing go).
- `touch`: it took what it touches (dragged to the left with `select_touch` on). Else it took
  what it holds, and the ends of wires and shapes that lie inside it for a stretch
  (`stretch`: the setting `enable_stretch`, turned round by Ctrl) or not (`nostretch`).
- `0` in place of those words: the rectangle with Alt held, which takes what it holds off
  the selection (`0 touch` dragged to the left).

The four figures are the rectangle on the sheet, so the line takes the same wires, devices
and shapes in any view (row L4: given again zoomed in 5 steps and out 3; for a text see the
Limit on its box). And the words say what the rectangle
did, so a replay does not read the settings the session's rectangle read: a session with
`incremental_select` off, with `select_touch` off or with `enable_stretch` on, given again
in an xschem that has the settings as shipped, ends as the session (rows L17 to L19).

**The line is proved before it is written.** What a rectangle ends with is not only what its
last shape holds: with `incremental_select` on it keeps what it held on the way (dragged out
and back), its steps are each given the stretch of their moment (Ctrl held or not), a Shift
rectangle begun on an object takes that object off again, a rectangle of a few pixels lets
nothing go. So before every step of the rectangle its shape and its stretch are noted, and
at the release the command of a line is carried out on the selection as it stood before the
rectangle and compared with what the session has. The lines that are tried, in this order:

1. the **last shape** and the **largest shape the way reached** (the largest first where the
   steps took what they held: an unselecting rectangle; or `incremental_select` on AND the
   rectangle dragged to the right or taking what it touches. With `incremental_select` on, a
   rectangle dragged to the left that takes only what it holds tries its last shape first);
2. each with the **stretch of the release** and, where the steps were given both, with the
   **other one**;
3. each in place of the selection (`replace`) or added to what was selected.

The first line that gives the session's end is written, alone, and shown. A rectangle dragged
out over two columns and back to one writes the one line of its largest shape (row L10); a
rectangle dragged with Ctrl held whose Ctrl is let go a moment before the button writes
`replace stretch`, the word of its steps (rows L23u, L23s; the mirror with `enable_stretch`
on, row L24); an end or a polygon's corners taken on the way out are taken by the largest
shape's line (rows L22, L28):

    xschem select_inside 150.1533157 -59.99064503 249.8635414 60.34928253 replace stretch

**Where no one line gives the session's end** (a way that is no one shape; a Shift rectangle
begun on an object, which takes that object off again), the line that leaves the fewest
objects to name is written, followed by one `xschem select <kind> <n>` or `xschem select
<kind> <n> clear` for every object that differs, ALL INTO THE LOG'S FILE ALONE, and the
Command window is shown ONE line that says how many objects are selected after the rectangle
and how many lines of the file say which (rows L11, L26). For a Shift rectangle begun on V1
with the stock mouse, where R1 was selected, the file gains

    xschem select_inside 0.1825485279 -0.1871528745 99.98379307 60.01903269 nostretch
    xschem select instance 0 clear
    # a selection rectangle: 1 object(s) selected after it; 2 line(s) in the file of the session log say which

and the Command window is shown the third line alone. That shown line counts the objects
SELECTED AFTER the rectangle (15 after an Alt rectangle that took some away from a larger
selection), not what the rectangle itself took. Showing every one of those lines was tried
and taken out: a rectangle dragged out and back over the tree's largest sheet wrote 6,302
lines into the window and its release took 0.8 s; it now writes one line (the figures are in
the receipt).

**A rectangle that takes nothing and lets the selection go writes its line too** (`... replace
stretch` for the Ctrl rectangle on the empty sheet, rows L8u, L8s; `... 0` for the Alt
rectangle, rows L7u, L7s). A rectangle that changed nothing writes none (row L9; row L20: a
rectangle of a few pixels with Ctrl held, which lets nothing go). The line is
written on a read-only sheet and one level down in a block as well (rows L14, L15), and a
drag begun on an object with Ctrl held, where it is a rectangle, ends in the replay as in the
session in three profiles (rows F).

**A pin that is selected rides beside the objects**: a rectangle with Shift held keeps it (the
adding form of the line), and a rectangle that lets everything go lets the pin go too (the
`replace` form does that in the replay) (row L21).

**A rectangle given up by Escape before its release** writes the line of what it had taken
until then, found the same way: the shape of its last step or the largest shape of its way,
with the stretch of its steps (one line, rows L13 and L25); where none gives it, the lines
go to the file alone and one line is shown, as at a release. See the Limit on Escape below.

**Escape that lets the selection go writes `xschem unselect_all`** (the setting
`escape_deselects` on; it is off unless you switch it on): after the Escape, and only when
something was selected before and nothing is now (rows E1 to E4). With the setting off Escape
lets nothing go and writes nothing, as before.

**The command.** `xschem select_inside x1 y1 x2 y2 [0] [replace] [touch] [stretch|nostretch]`.
Without the new words it is what it always was: it adds what the area holds, and
`enable_stretch` decides the stretch (row K1; every script of the tree that calls it is
unchanged). `stretch` and `nostretch` decide whatever the setting says (row K5). `0`
unselects only as the FIRST word behind the four figures; the words are read as written, so
`REPLACE` and `-replace` are no words of the command (row K7). The usage sentence of a call
with too few figures names the words (row K6).

Where one line gives the session's end, it is a line of the user's own gesture and shows in
the Command window's pane. Where none does, the pane shows the count line in its place: the
rectangle's line and the lines that name single objects after it go to the file alone
(above).

## Limits

- **The line names the objects of the fallback by kind and number** (`xschem select instance
  4`), as the lines of issues 2225 and 2243 do: given again on a sheet whose objects stand in
  another order it takes others.
- **An end or a point that only a step took, on a way that is no one shape, has no line.**
  With Ctrl held (or `enable_stretch` on) a step of the rectangle can take ONE END of a wire
  or a shape, or some corners of a polygon. Where the rectangle went straight out and back,
  the largest shape of its way takes the same and the line is right (rows L22, L28). Where
  the way is no one shape (out over the end, then away beside the wire so that the largest
  shape holds the WHOLE wire, which no step did), neither shape takes exactly that end with
  either stretch word, and no command names an end. The file then holds the line that comes
  nearest and one comment line saying how many such objects there are (`# 1 object(s) of
  the selection rectangle keep one end or some points taken for a stretch where the line(s)
  above take the whole object, another end or nothing: no line of the log names an end or a
  point`), the Command window's one line says it too, and the replay has that wire selected
  otherwise than the session (pinned as measured by row L22b). Open 3. That comment is said
  FROM THE MARKS (an object whose mark differs from the line's by an end or by points), not
  from a replay: for two Ctrl gestures over shapes it is written although the replay and a
  move after it end as the session (measured: the gestures `ob-shapes` and `ob-shapes-ell`
  of the probe `c1_rect.tcl` named in the receipt). It can say too much, never too little.
- **With `enable_stretch` on, a rectangle takes the END of a LOCKED wire and a move stretches
  it; the command of the line takes nothing of a locked wire** (older, measured with the
  setting on: the session's move turned the wire `N 300 300 400 300
  {lock=true}` into two wires, the replay's `select_inside ... replace stretch` took nothing;
  the comment line is written). Which of the two is right is the user's: Open 4. Not built.
- **A rectangle whose release goes to another tab writes no line** (the tab switched under
  the drag, by a key or a script while the button is down): what the rectangle took on the
  way stays selected in the tab it left, with the rectangle still open there, and the log has
  no line for it. Measured; the receipt says what the code before the issue does there.
- **A text is held by its box, and the box of a text follows the font and the zoom**: a
  replay without a display, with another font, or AT ANOTHER ZOOM can hold a text the
  session's rectangle did not, or the other way round. Measured: the
  right edge at which an area takes the bench's text moves from 681.66 to 683.57 sheet units
  between two zoom steps (the lower edge by 1.03); a rectangle of the hand whose right edge
  lay at 681.73 took the text, and its line given again three zoom steps away did not. So a
  rectangle whose edge lies within about two sheet units of a text's edge can replay
  otherwise at another zoom; wires, devices and shapes are held by their coordinates and do
  not move. The same Limit as issue 2250's (`select_inside()`, `text_bbox()`).
- **The largest shape's ONE line, proved in the session's view, can replay otherwise at
  another zoom where its edge lies on the edge of a text** (the Limit above, met by the line
  that the search for one line picks): measured with the gesture `ob-textedge-z` of the probe
  `c1_rect.tcl` named in the receipt, 1 gesture of 29, in 4 of 5 profiles. The proof is made
  in the session's view; nothing proves the line at another zoom. Not built here. BUILT
  SINCE (issue 2310): behind the rectangle's line the log's file names by itself every text
  the rectangle's area holds or touches, and every text within an eighth of its own width
  and height outside it, each with the mark the session ended with. A rectangle that takes
  what it holds then ends as the session, for the sheet's texts, at another zoom and in a
  window of another size. What is left is that issue's first Limit: a rectangle that takes
  what it TOUCHES and a text further from it than that eighth at the session's view, which
  a view with a larger box brings to touch (the figures are in that issue).
- **What the release costs.** The line is proved at the release, so the release of a
  rectangle costs about twice the time it cost before this issue (measured in the same
  minutes on the build before and after: 22.5 ms against 12.9 ms for a whole-sheet rectangle
  on the tree's sheet with the most devices, `show_all_syms.sch`; 89.2 ms against 54.9 ms on
  a made-up sheet of 1,851 file lines). An UNSELECTING rectangle (Alt held) on an L-shaped
  way costs more: 27 ms against 3 ms on that sheet of the tree, 220 ms against 24 ms on the
  made-up one. NO COUNT BOUNDS IT: the cost follows the number of objects on the sheet and
  the number of lines tried. The whole table is in the receipt.
- **A layer switched off** is left out by the rectangle and by the command alike: a replay
  with other layers switched off takes other shapes. Read, not driven.
- **After Escape with `escape_deselects` off (the setting as shipped) the Delete key does
  nothing, though the objects stay shown as selected** (older, not this issue's; measured on
  the build before and after: R1 clicked, Escape, the Delete key: R1 stays, marked and
  listed, and the window's selection bit is off until the next click). The log has no line
  for that Escape and none for that Delete key, so a replay ends with the same objects on the
  sheet; a key pressed BY HAND after the replay finds the selection whole, where the same
  key after the session's Escape found the bit off. Reported in the receipt; nothing of
  Escape is changed here.
- **The band of a pick mode** (ASE-L's Direct Plot rectangle, `xschem pick_band`) selects
  nothing and writes no line here, as before.
- **A typed `xschem select_inside`** writes the line that was typed, as before; nothing is
  proved for it.
- **A press on the empty sheet** still writes `xschem unselect_all` when it lets something go
  (issue 2242); the rectangle that follows writes its own line only if it took something.
- **A log written before this issue** has no line for a rectangle and replays as it did.
- **An xschem of before this issue** reads the new line's four figures and ignores the words
  it does not know: `replace` is then an addition, `touch` what the area holds.

## Open (the user's to decide)

1. **The words of the line** (`replace`, `touch`, `stretch`, `nostretch`): bare words behind
   the four figures, as `add` and `nodraw` are on `xschem select_at`. The other spelling
   considered: dashed options (`-replace`).
2. **Every rectangle's line says `stretch` or `nostretch`**, also where the setting would have
   said the same, so that a replay under another setting takes the same ends. The other
   option: the word only where Ctrl turned the setting round (a shorter line; a replay under
   another `enable_stretch` then differs).
3. **An end or a point that only a step took, on a way that is no one shape** (the Limit
   above, row L22b; the straight way out and back and Ctrl let go before the button are
   cured and are not part of this point): the file says it in a
   comment and the replay has that object selected otherwise (built). The other option: a
   new word of `xschem select` that names an end of a wire, a line, an arc or a rectangle,
   or the points of a polygon, written after the rectangle's line; it is a new word of a
   command, so it is not built without a ruling.
4. **The end of a LOCKED wire inside a rectangle, with `enable_stretch` on** (the Limit
   above; older): the hand's rectangle takes it and a move stretches the locked wire; the
   command `xschem select_inside ... stretch` takes nothing of a locked wire. Built: neither
   is touched, the comment line says the replay differs. The options: the rectangle leaves a
   locked wire's end alone, as the command does (a locked wire is then never stretched by
   an area); or the command takes it, as the rectangle does.

## Suite

`tests/headless/test_rectangle_line_2251.tcl`, registered in both lists of
`tests/run_regression.tcl`; the helper `tests/headless/press_lines_2249.tcl` starts the fresh
xschem. Rows K (every arm: the command's words), L (the rectangle's line and the log given
again in this xschem and in a fresh one, with the Delete key and the key `m` after it; L16
under the classic selection look; L17 to L20 the settings and the small rectangle; L21 a
pin selected; L22 an end taken on the way out, now taken by the largest shape's line; L22b
the limit that is left, pinned as measured; L23 to L26: Ctrl let go before the button in
two profiles, its mirror, a rectangle given up by Escape with an end taken, and what the
Command window is SHOWN where no one line gives the end; L28 a polygon's corners; L29 an
unselecting rectangle on a way that is no one shape), F (a drag begun on an object with Ctrl held, three profiles), E (Escape with
`escape_deselects` on). K7: `0` only as the first word, `REPLACE` and `-replace`. Row
B2249-L4 of the suite of issue 2249 was turned with it.
