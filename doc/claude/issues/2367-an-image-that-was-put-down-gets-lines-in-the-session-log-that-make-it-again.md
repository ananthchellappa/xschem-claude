# 2367 — An image that was put down gets lines in the session log that make it again

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=3`

Tools > `Insert JPG/PNG/SVG image`, a file chosen, the image put down by a click: the session
log held the comment of a thing that is not recorded, and the log given again had no image.
Now the put-down writes lines that make the image again, out of commands the log already
knows. Suite: `tests/headless/test_image_put_down_gets_its_lines_2367.tcl` (registered, both
lists).

## What a designer did and saw

| door | the log held | given again |
|---|---|---|
| the Tools menu's entry | `xschem add_image`, `xschem abort_operation 1`, `# place symbol pin (pin not cleanly recordable)` | the file chooser comes; whatever is answered, no image is on the sheet at the end |
| the entry run from the Command palette | the comment alone | no image |

A rectangle that was the selection when the door was taken was let go by the session and was
still the selection after the replay.

## Why

`add_image` (the dispatcher's arm) stores a rectangle on the image layer, selected, with the
attributes `flags=image,unscaled`, `alpha` and `image=<file>`, and takes it in hand as a pin
of a form is taken. The click that puts it down comes through the pin's arm of
`end_move_copy_logged`, which knows a symbol's pin and an instance and wrote its comment for
anything else.

## What is built (`src/callback.c`, `log_placed_image`)

Where the one thing put down is a rectangle of the image layer that is an image and names
its file, the arm writes

    xschem unselect_all
    xschem getprop rect 2 <the place before its own> flags      (only where its place is 1 or more)
    xschem set rectcolor 2
    xschem rect <x1> <y1> <x2> <y2> <its place in the layer's list> {<attributes>} 0
    xschem set rectcolor <the layer that was current>
    xschem select rect 2 <its place>

- `rect` makes a rectangle with attributes on the layer that is current, so the lines turn
  to the image's layer and back (not written where that layer is current already).
- The selection is let go first: the door did that in the session with no line of its own,
  and `set rectcolor` with something selected moves THAT to the layer.
- The image is selected last, as the session leaves it, so that a Delete or a move made next
  acts on the image in the replay too.
- The attributes are written without `image_data` (the file's whole content, which the
  first draw reads into them). The line given again reads the image's file, as the
  session's door did. It writes no file.
- The rectangle is made with its draw off (`rect` draws an outline); the image comes at the
  next redraw.
- **The reading line.** Where the image is not the first of its layer's list, the lines
  begin (after the selection is let go, before the layer is turned) with a reading of the
  place before the image's own. It changes nothing. A `rect` line is refused for its place
  exactly where the place before it is not there, and the reading raises there, so a log
  given again on a sheet whose list is too short stops at the reading, with the session's
  layer current, where it stopped at the `rect` line with the image's layer current. The
  first place of a list is never refused and gets no such line.

No command is new, and what the put-down stores is as it was.

## Limits

- **The opening's line stays.** The menu's entry writes `xschem add_image` when it is
  picked, and that line given again shows the file chooser to a hand. Left by Cancel or
  answered with a file, the sheet ends as the session's: the log's own `xschem
  abort_operation 1` gives up what the chooser put in hand, and the lines above make the
  one image. A session through the Command palette has no such line and asks nothing.
- **The file must be there** when the log is given again; with no file the rectangle is
  made and shows no picture.
- **A screen grab keeps the comment.** Its picture is in no file: the rectangle's attributes
  hold the data alone, and a line without the data would make an image of nothing. A graph
  taken in hand comes through the same arm and keeps the comment too.
- **The picture's data is read at the first redraw that shows the image**, as for an image
  of a sheet that is opened: after the lines the rectangle names the file and holds no data
  until the view shows it. Without a display both were measured, with different start
  lines: this suite's rows hold the data not read there; a session started as a designer
  starts it held the data after the whole sheet was shown. The lines and the sheet they
  make do not depend on it.
- **Behind a graph or a screen grab the replay stops at the image.** Both keep the comment,
  so when the log is given again the image layer's list is shorter than it was in the
  session and the image's place is not there. The replay stops at the image's reading line
  and says so with that command's own sentence (`xschem getprop: rect not found: 2 0`); no
  later line is carried out, no rectangle is made, and the layer that was current in the
  session is current. The same follows an image whose file's name holds a `"` (its put-down
  keeps the comment). Before this issue such a log ran to its end and said nothing, with no
  graph and no image. The stop is the right side and stays.
  A log written before the reading line (the lines of this issue as they first were) stops
  one line later, at the `rect` line, with the `rect` command's sentence and THE IMAGE'S
  LAYER (2) LEFT CURRENT: what is drawn next is drawn on layer 2 until the layer is chosen
  again. The append form of the `rect` line stays out: the place would then be asked by
  `xschem select rect` alone, which at a place that is not there selects nothing, says
  nothing and lets the replay go on (row N2).
- **An image in hand and a click on another tab's button** leaves the image lying on the
  first tab's sheet with no line: the log holds `xschem add_image` and the tab's line, and
  a replay has no image there. Older than this issue, not built.
- **Two things selected at the put-down**: the lines are written for an image that is the
  one selection; with a second thing selected beside it the put-down keeps the comment. No
  road of a hand to that state was found (the row selects the second thing by script).

## Rows

`tests/headless/test_image_put_down_gets_its_lines_2367.tcl`: the image put down after the
menu's entry and after the palette's (the commands the log gains, the image on the sheet and
selected); each log given again in a fresh xschem with a display (the chooser left by
Cancel; for the menu's log also answered with the file) and with none; a rectangle that was
the selection when the door was taken (given again it keeps its layer and the image alone
is selected); a graph put down and a screen grab put down (the comment, no line of a
rectangle); an image whose file's name holds a space, a `$`, brackets with a command and a
brace with no partner, put down on a sheet that holds an image already (the rectangle's
line is one command of nine words, it names the last place of its layer's list, given again
without a display the two rectangles name the two files and nothing ran); a second thing
selected beside the image at the put-down (the comment, no line); the lines written by
hand and given again without a display; `xschem select rect` at a place that is not there,
given again (nothing selected, the replay goes on); an image put down after a graph (the
lines begin with the reading of the graph's place; that log given again without a display
stops at the reading with the session's layer current, and the wire after it is not
drawn); by hand, the lines of an image at place 1 on a sheet with no rectangle of that
layer, as a log of before the reading line holds them (the replay stops at the `rect` line,
the image's layer is left current), with the reading line first (it stops there, the layer
that was current is current), and with the place there (the lines run to their end, the
image is made and selected); nothing left beside the fixture; the test home and the pointer as the suite
found them.
`tests/headless/test_selflog_grep_guard.tcl` gains the two manifest rows of the new writer.

## Open

1. **Five lines for one put-down, six where the image is not the first of its layer** (the
   two lines that turn the layer and turn it back, and the reading line that keeps a replay
   from stopping between them). Built from the commands there are. The other way: one line,
   which needs a form of `add_image` that takes the file and the place and asks nothing (a
   new form of a command).
2. **The opening's line** (the first limit): left as it is. The other way belongs to the
   entries that open a form or a chooser (issue 2364's family): no live line for the
   opening.
3. **A screen grab.** Left with the comment. The other way: the picture's data in the log
   (the whole picture as text in one line).
