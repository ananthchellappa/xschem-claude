# 2189 — The start line's `--png` and `--svg` print with a window write their file and end

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=2`

Item M of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`the-start-lines-png-and-svg-print-with-a-window-never-end-and-write-no-file` of the batch's
decision page, answered `build` ("Wait only while the window is not yet in view") under the
user's words of 2026-12-10, "just go with your recommendation for all". First written down in
the Limits of issue 2157 and as the card Y-D1 of the eleventh round's item Y. Receipt:
`doc/claude/left_1915_batch/receipts/R12-M-fix.md`.

## What a designer did and saw

`xschem -q --norecent --png --plotfile pics/x.png top.sch`, on a machine with a display, in a
terminal or in a makefile: no picture was written and xschem never ended; a makefile stood
there until somebody stopped it. `--svg --plotfile pics/x.svg` did the same. Without `-q` the
window came up and no file was ever written, without a word. (`--pdf` printed and ended;
with `--nogui` the SVG and the PDF printed and ended.)

Why: the start line's print waited for the drawing to come into view before it printed
(`tkwait visibility .drw`, in the block `if(cli_opt_do_print)` of `Tcl_AppInit()`). By then
the drawing was in view already, so the change of visibility it waited for had happened and
never came again.

Measured on the code before this issue, off screen (a private display, with a window
manager), as a makefile starts it and with `--pipe`: every such start was ended by the
trial's own time limit, no file (rows W1 to W4 of the suite red on it).

## What it does now

With `--plotfile` the wait is made only while the drawing is not yet in view. `--png
--plotfile <file>` and `--svg --plotfile <file>` write their file from the start line:

- with `-q` xschem then ends, with 0 (a third of a second off screen);
- without `-q` the file is written and the window stays, as with `--pdf`.

The picture is the sheet as the window shows it at the start (the whole sheet, zoomed to the
window): byte for byte the export the session itself makes on that start (`xschem print`),
for the PNG and for the SVG (row W3).

**Without a display `--svg` prints the sheet too.** `--nogui -q --svg --plotfile <file>
<sheet>` (and `-x` in place of `--nogui`) wrote the background rectangle alone, the same
3096 bytes for every sheet, and ended with 0: nothing had set the drawing's area and its
zoom there (the PDF arm sets both; a window does it when it comes up). The SVG arm now asks
the full zoom when there is no display, on the area the engine has there. With a window the
bytes are what they were (measured on two sheets before and after the change). The file
holds the sheet's devices, wires and texts; its graphs are not in it (the first Limit).

A print into a folder that is not there says its sentence and ends with 1: issue 2190.

## Limits

- Without a display `--pdf` prints as before, `--svg` now prints the sheet (above), `--png`
  cannot (it says so; its exit code is issue 2190's). The SVG without a display is drawn on
  the engine's own area there (1000 by 700), not on a window's. Its devices, wires and texts
  are the window's (the same count of `<text` and `<path` elements on nine of ten sheets,
  one text less on the tenth); the bytes are not. **The sheet's graphs are not in it**: the
  SVG a start with a window writes holds each graph as one `<image>`, the file without a
  display holds none of them (`cmos_example.sch`: 2 of the window's 9 `<image>`, the two
  that are pictures; `LCC_instances.sch`: 0 of 3), and it ends with 0 (since issue 2238
  the start line says one sentence with their count; before: without a word). A test
  bench printed by a makefile comes out without its waves. Older, the SVG writer's without a
  display: `xschem print svg` typed in a `--nogui` session before the round gives the same
  file. Open 2. `--nogui --svg` also asked for the
  wait, where there is no drawing to wait for, and left two lines on the standard error on
  every print (`tcleval(): evaluation of script: tkwait visibility .drw failed`): the wait is
  no longer asked without a display and the lines are gone.
- A start line that names a sheet that is not there: issue 2190 (one line, 1, no file).
- A window that never comes into view (a start that the window manager keeps minimized)
  still waits, as before (read from the code, not driven).
- `--png` and `--svg` with a window and NO `--plotfile` write `plot.png` / `plot.svg` in
  the folder xschem was started in, since issue 2238 (before: the start never ended and
  wrote nothing). `--pdf` with a window and no `--plotfile` asks for a name in the dialog
  `Select destination file`, as before (Open 1).
- The start line was tried off screen only (a private display at 1920x1080 and at 1366x768
  under openbox, on a terminal of the trial's own and as a makefile starts it), never on a
  designer's own screen.

## Open (the user's to decide)

1. `--png` or `--svg` with a window and no `--plotfile`: today the start never ends. It
   could write `plot.png` / `plot.svg` in the folder xschem was started in (as `--svg` and
   `--pdf` do without a display), or ask for a name in the dialog `Select destination file`
   (as `--pdf` with a window does today; a makefile then stands at the dialog).
   Built: issue 2238 (`plot.png` / `plot.svg` in the start folder).
2. Without a display `--svg` leaves out the sheet's graphs and says nothing (the first
   Limit; measured on five sheets with graphs). It could say one sentence where graphs were
   left out, or draw them. Recommended: build, in the second batch. Built: issue 2238
   (the sentence).

## Suite

`tests/headless/test_start_line_png_svg_end_2189.tcl` (both arms; the rows with a window
need a display).
