# 2238 — Three things of the start line a makefile meets: `plot.png`, a sheet that is not there, graphs left out

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=6`

Item XA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `four-things-of-the-start-line-left-as-they-are-the-second-batchs-unless-you-say-otherwise`
of the batch's decision page (an open card of the first batch, answered by its own
recommendation, `build`, under the user's words of 2026-12-10, "just go with your
recommendation for all"). First written down as Open 1 and 2 of issue 2189 and Open 1 and 2
of issue 2190. Its fourth thing is NOT built (Open 1). Receipt:
`doc/claude/left_1915_batch/receipts/R12-XA-fix.md`.

## What a designer did and saw

Each as a makefile starts it (both outputs sent to a file), on the code before:

1. `xschem -q --png top.sch` or `xschem -q --svg top.sch` on a machine with a display, with
   no `--plotfile`: no file, and xschem never ended (rows P1 and P2: ended by the row's time
   limit).
2. `xschem -q tpo.sch` with the sheet's name misspelt: with a window it stood at the box
   `Unable to open file`; `--nogui -q`: exit 0 and no word; `--nogui -q -n -o out tpo.sch`:
   exit 1, no netlist, no word.
3. `xschem --nogui -q --svg --plotfile top.svg top.sch` on a sheet with graphs: the file
   holds the devices, wires and texts and none of the graphs, exit 0, no word. A test bench
   printed by a makefile came out without its waves and nothing said so.

## What it does now

**(1) `--png` and `--svg` with a window and no `--plotfile`** write `plot.png` / `plot.svg`
in the folder xschem was started in, as `--svg` and `--pdf` write theirs without a display;
with `-q` xschem then ends with 0, without `-q` the window stays (rows P1, P2, P4). The
file is the export the session itself makes on that start, byte for byte (row P3). Started
in a folder that cannot be written, the start ends with 1 and says ONE line, the sentence
of issue 2190, which names the file and the folder, for the picture and for the SVG (row
P5; the SVG writer's own older line `can not open file` is held back on this road):

    Nothing was written: plot.png cannot be written in /home/user/proj/ro. Export again and choose another folder (export)

No dialog is asked from such a start line. `--pdf` with a window and no `--plotfile` still
asks for a name in the dialog `Select destination file` (row P7).

**(2) A start line that asks no print and names a sheet that is not there**, or one that
cannot be read, with `-n`, or with `-q` and nothing that runs after the load (no `--script`,
no `--command`, no simulation, no waves): no box, one line where the standard error goes
(the terminal, or the file a makefile sent it to), and the start ends with 1, with a window
and without a display (rows S1 to S5, S8, S9). The line names the sheet with its whole path:

    Nothing was done: the sheet /home/user/proj/tpo.sch is not there or cannot be read. Check its name and the folder xschem is started in (start line)
    No netlist was written: the sheet /home/user/proj/tpo.sch is not there or cannot be read. Check its name and the folder xschem is started in (start line)

The second is said where `-n` is on the line. The answer is the load's own, as for a print
(issue 2190): the load is told to put up no box, and the line is said when it answers that
it could not open the sheet; every name the load takes is loaded as before.

**(3) Without a display `--svg` says that the graphs are not in the file**, with their
count, where the standard error goes; the file is written and the start ends with 0:

    top.svg was written without the sheet's 3 graphs: a graph is drawn only where there is a display. Print it again from a start with a display (no --nogui, no -x) to have them in the picture (export)

The file is named as it was typed after `--plotfile` (`plot.svg` where none was given).
On the five library sheets the limit was measured on the count is the one of the files: the
SVG a start with a window writes holds that many `<image>` more (rows G1 and G2). A sheet
without a graph leaves a makefile's log empty, as before (row G3). The graphs are not
drawn: a graph is painted into a picture of the display and copied from there
(`svg_embedded_graph()`), and there is none without a display.

How: all in `Tcl_AppInit()` (the block `if(cli_opt_do_print)` and the load of the start
line's sheet); `main()` keeps where the standard error went for a start line with `-q` or
`-n` too, and `Tcl_AppInit()` closes it again after the load where no print is asked. The
kept descriptor is xschem's own: a program the start leaves running does not inherit it, so
a makefile's `2>&1 | tee log` ends when xschem ends (row S12). That holds for a start line
with a print too, which kept the standard error since issue 2190 and held such a pipe open
until the program ended (row S12b).

**A start whose standard input or output is closed.** The kept descriptor is taken at 3 or
above (`main()`; `start_line_stderr()` takes its own the same way). Taken with a plain
`dup()` it had the number of a standard input or output that the start had CLOSED (`<&-`,
`>&-` in a recipe or a wrapper script), and the close of it later closed xschem's own
descriptor 0 or 1. For a start with `-q` or `-n` that was this issue's own first cut, found
by the second reader: `xschem -n -s -q -o net top.sch <&-` wrote an EMPTY netlist and ended
with 0 (the SPICE and the tEDAx netlist), with a display `xschem -q top.sch <&-` aborted,
and the line of (2) and the sentence of (3) were lost. For a start line's print it stood
since issue 2190: on a display, with the input closed, the output closed or both, the print
wrote its file whole and then aborted; without a display, and for a sheet that is not
there, the print's own line or sentence was lost with the exit code kept (exit 1 and an
empty log). One cure for both. With the input closed, the output closed, or both, the netlist
has the bytes of the run with all three open, the line and the sentence arrive where the
standard error went, and nothing aborts (rows C1, C2, C3, C5, C6: each netlist row reads
the file's size and first line).

**No file takes a standard stream's number.** Before anything opens a file, `main()` opens
/dev/null on each of the three standard streams that is closed. The session log is the
first file xschem opens, and on such a start it took the closed stream's number. With the
standard error closed alone (`2>&-`) and the session log on, the kept copy was then a copy
of the LOG: the line of (2), the sentence of (3) and the print's own lines were written
into the session log as a command, which a log given again would run (found by the closing
reader; the print's half since issue 2190). And with any of the three closed, a start off
a terminal lost every line of its session log after the header (older). Now, where the
standard error was closed what is kept is a copy of that /dev/null: nothing is said
anywhere, the session log holds no line of the start line's (row C7), the log keeps its
lines (row C8), and each start ends with the code it has with it open (row C4). `--pipe`
with the input closed is as it was (row C9).

## Limits

- (2) is not built where a `--script` or a `--command` runs after the load, where a
  simulation (`-S`) or the waves (`-W`) are asked, and where the line has neither `-q` nor
  `-n`: there the start is as it was (with a window the box `Unable to open file`; the
  script or the command then runs on the empty sheet of that name; rows S7, S10, S11). A
  script that makes a new sheet by naming it on the start line works as before. Row WL13
  of `tests/headless/test_workarea_launch_sheet_1900.tcl` pins that road. Open 2.
- (2): a start line that names no sheet is as it was.
- (3) is said by the start line's print alone. `xschem print svg <file>` typed in a session
  without a display writes the same file and says nothing, as before (what a typed print
  answers is issue 2157, Open 2, the user's by name).
- (3): `--pdf` leaves the graphs out as well and says nothing. Driven on this build, which
  is configured without libjpeg: the PostScript of a sheet with two graphs holds no picture
  with a window and none without a display. Where libjpeg is built in, the graphs are in
  the PDF with a window and not without a display (read from `ps_embedded_graph()`). Not in
  the card. Open 3.
- (1): the name is `plot.png` / `plot.svg` whatever the sheet is called, as the print
  without a display names it, and a file of that name that is already in the start folder
  is written over without a question, as `--plotfile` writes over its file and as that
  print writes over its `plot.svg` (rows P8, P8c): a makefile's print replaces its own
  target. Two starts in one folder leave one file, the later one's.
- (3): in a build without cairo the SVG holds no graph with a window either (read from
  `svg_embedded_graph()`, not driven): the way on the sentence names does not help there.
- A start line whose print is asked AND whose sheet is not there: issue 2190 (its line
  begins `Nothing was written:`).
- Without a display a start-line `--svg` with no `--plotfile` into a start folder that
  cannot be written says two lines, as before (`can not open file: plot.svg` and the
  sentence of a print that did not end well, which names neither the file nor the folder).
  Open 6.
- A start with `-n`, no `-q` and no display never ends on a sheet that is there, as before
  (it waits for commands that cannot come). Open 5.
- Tried off screen only (a private display at 1920x1080, as a makefile starts it and with
  the outputs kept).

## Open (the user's to decide)

1. **The other failures of the start line** (a `--tcl` or `--command` script that raises, a
   simulation that does not start) end with 0: the card's fourth thing, not built; nothing
   was measured there.
2. **A sheet that is not there with `-q` and a script or a command after the load** (not
   built; in the Limits). It could say the line and go on, or end with 1 before the script
   runs; a script that makes the sheet it names would then stop.
3. **`--pdf` and the sheet's graphs** (not built): a sentence where a PDF is written
   without them (without a display; in a build without libjpeg, always), or leave it.
4. **The words** (built; to confirm): `Nothing was done:` for `-q`, `No netlist was
   written:` for `-n`, each with `(start line)` at its end; `... was written without the
   sheet's N graphs: ...` for (3), the code 0.
5. **A start with `-n`, no `-q` and no display never ends** (not built; older, both trees;
   found by the second reader): a makefile line that forgets `-q` hangs with no word.
   Options: leave | end after the netlist where there is no display and the start is off a
   terminal | say one line and stay. Recommended: end after the netlist (nothing is there
   to stay for, and the grave side is a makefile that never ends).
6. **`--svg` without a display into a start folder that cannot be written** (not built;
   older, the first batch's; found by the closing reader): two lines, and the sentence
   names neither the file nor the folder. Options: leave | the one sentence of the road
   with a window (`plot.svg cannot be written in <folder>`). Recommended: the one sentence,
   in the third batch.

## Suite

`tests/headless/test_start_line_three_things_2238.tcl` (both arms; the rows with a window
need a display). Rows X3 and X4 of `tests/headless/test_start_line_print_exit_code_2190.tcl`
pinned a start line with `-q` and no print as it was: X3 now drives the start with neither
`-q` nor `-n`, X4 reads the line and 1.

What the rows can see. P3, P4, P5 and P8 are red on the code before for P1's reason alone
(the start never ends there); what each names beyond that is shown by the controls P3c,
P4c, P5c and P8c, the same start with `--plotfile`, which the code before passes: the new
road gives `plot.png` / `plot.svg` what a named file already had. S12 and S12b see a
program left by `--tcl`, without a display, with the outputs into `2>&1 | cat`; neither
sees a start on a display or a program the print itself starts. Group C is the closed
streams, without a display and with one. Its helper closes each stream on xschem itself,
after `timeout` (a tool between the close and the program can hand /dev/null on in the
stream's place; row C0 proves the helper on a stand-in at every run). C1 and C5 are green
on the code before the item: they pin the item's own first cut. On the code before, C6 is
red by the first batch's abort (the output closed, both closed) and C7 by the print's line
in the session log.
