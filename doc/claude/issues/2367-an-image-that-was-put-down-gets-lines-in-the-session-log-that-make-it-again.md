# 2367 — An image that was put down gets lines in the session log that make it again

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=4`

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
  until the view shows it. Where no display is nothing is drawn and the data is not read.

## Rows

`tests/headless/test_image_put_down_gets_its_lines_2367.tcl`: the image put down after the
menu's entry and after the palette's (the commands the log gains, the image on the sheet and
selected); each log given again in a fresh xschem with a display (the chooser left by
Cancel; for the menu's log also answered with the file) and with none; a rectangle that was
the selection when the door was taken (given again it keeps its layer and the image alone
is selected); a graph put down and a screen grab put down (the comment, no line of a
rectangle); the lines written by hand and given again without a display; nothing left
beside the fixture; the test home and the pointer as the suite found them.
`tests/headless/test_selflog_grep_guard.tcl` gains the two manifest rows of the new writer.

## Open

1. **Five lines for one put-down.** Built from the commands there are. The other way: one
   line, which needs a form of `add_image` that takes the file and the place and asks
   nothing (a new form of a command).
2. **The opening's line** (the first limit): left as it is. The other way belongs to the
   entries that open a form or a chooser (issue 2364's family): no live line for the
   opening.
3. **A screen grab.** Left with the comment. The other way: the picture's data in the log
   (the whole picture as text in one line).
4. **The layer's turn is in the log.** `xschem set rectcolor` moves the layer that is
   current for the lines' time and puts it back. A replay that stops between the two lines
   leaves the image's layer current.
