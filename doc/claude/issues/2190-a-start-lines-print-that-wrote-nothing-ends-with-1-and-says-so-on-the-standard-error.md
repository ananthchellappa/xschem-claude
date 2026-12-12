# 2190 — A start line's print that wrote nothing ends with 1, and says so where the standard error goes

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=2`

Item M of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`the-exit-code-of-a-start-lines-print-that-wrote-nothing` of the batch's decision page,
answered `one` ("Exit 1 when the start line's print wrote nothing, and the sentence wherever
the standard error goes") under the user's words of 2026-12-10, "just go with your
recommendation for all". First written down as Open 1 of issue 2157 and as the card Y-O1 of
the eleventh round's item Y. Receipt: `doc/claude/left_1915_batch/receipts/R12-M-fix.md`.

## What a designer did and saw

A makefile line `xschem -q --pdf --plotfile out/top.pdf top.sch > log 2>&1` whose folder
`out` is not there: no file, no line in the log, and exit code 0, with a window and with
`--nogui`. The makefile went on as if the sheet had been printed.

Two causes. The code: the start line ended with 0 whatever its print did (only a netlist
with an error, 10, and a print with no sheet named, 1, said otherwise). The sentence: an
xschem that is not started on the foreground of a terminal (a makefile, an output sent to a
file) sends its whole standard output and standard error to nowhere (`main()`), the sentence
of issue 2157 with them.

## What it does now

**A print of the start line that wrote nothing ends with 1** (with `-q`), and **its sentence
is written where the standard error goes**: the terminal, or the file or pipe a makefile
sent it to. The codes, before and now (each measured as a makefile starts it):

| the start line's print | before | now |
|---|---|---|
| a print that wrote its file (`--pdf`; `--svg` with `--nogui`) | 0 | 0 |
| `--png` or `--svg` with a window that wrote its file | never ended (issue 2189) | 0 |
| `--pdf --plotfile <a folder that is not there>/a.pdf`, window or `--nogui` | 0, no line | 1, the sentence |
| `--svg --plotfile <a folder that is not there>/a.svg`, `--nogui` | 0, no line | 1, the sentence |
| `--png` or `--svg` with a window into a folder that is not there | never ended (issue 2189) | 1, the sentence |
| a file that cannot be written (a folder or a file without the right to write) | 0, no line | 1, the sentence |
| `--svg` (`--nogui`) or `--png` (window) onto a device with no room left (`/dev/full`) | 0, no line | 1, the start line's own line (below) |
| `--png` with `--nogui` (no picture without a display) | 0, no line | 1, `xschem: can not do a png export if no X11 present / Xserver running (check if DISPLAY set).` |
| a print of a sheet that is not there, or that cannot be read (`--pdf`, `--svg`, `--png`) | `--nogui`: 0 and a picture of an empty sheet; with a window: stood at the box `Unable to open file` (`--pdf`), or never ended | 1, no box, no file, one line that names the sheet (below) |
| a print that wrote nothing, then a good netlist by `--command` or `--script` | 0 | 1 |
| a print with no sheet named | 1, no line | 1, `xschem: can't do a print without a filename` |
| a netlist with an error (`-n`), with or without a print | 10 | 10 |

The sentence is the one of issues 2060 and 2157, as the product prints it:

    Nothing was written: the folder /home/analog/gbs15/R12/M/w/p1_after_gui/no is not there. Export again and choose another folder (export)
    Nothing was written: a.pdf cannot be written in /home/analog/gbs15/R12/M/w/p1_after_gui/ro. Export again and choose another folder (export)

It is said once. The `--svg` print says it too now (before, the SVG writer left only its own
line `can not open file: <file>`, which is still printed beside it).

Where no writer wrote and none said a word (a device with no room left: the writers' own
failure is silent, in a session too), the start line says one line of its own, so that the
code does not come alone:

    Nothing was written: the write into /dev/full did not end well. Check that the folder is there, that it can be written and that the device has room, then export again (export)

**A start line that asks a print and names a sheet that is not there** (a misspelt name in a
makefile), or one that is there and cannot be read: no box, no file, the start ends with 1
(with `-q` and without it, with a window and without a display), and one line names the
sheet with its whole path and what to check:

    Nothing was written: the sheet /home/user/proj/tpo.sch is not there or cannot be read. Check its name and the folder xschem is started in (export)

The answer is the load's own: where a print is asked `load_schematic()` is told to put up no
box, and the line is said when it answers that it could not open the sheet. So every name
the load takes is loaded and printed as before the round: a name with a blank or a tab after
it, a sheet a generator makes (`schematicgen.tcl(inv)`), a sheet from the web (rows X5 to
X7; the web read from the code, not driven). A first cut of this cure opened the file itself
before the load and refused those sheets with "is not there"; the closing reader found it.
A start line that asks NO print and has neither `-q` nor `-n` is as it was: with a window
it stands at the box `Unable to open file` (row X3). With `-n`, or with `-q` and nothing
that runs after the load (no `--script`, no `--command`, no simulation, no waves), it says a
line of its own and ends with 1 since issue 2238 (row X4); with `-q` and a script or a
command after the load it is as it was.

**The print's 1 is kept under a later netlist.** `--command` and `--script` run after the
print and before the `-q` exit, and every netlister starts from 0: a netlist asked there
took the print's 1 away. The print's verdict is now held apart (`start_line_print_code`) and
joined at the `-q` exit where nothing later gave a code of its own; a later netlist with an
error still ends with its 10 (rows L1 to L3).

A print that wrote its file leaves a makefile's standard error empty. (`--nogui --svg` used
to leave two lines of a wait that cannot be asked without a display, `tcleval(): evaluation
of script: tkwait visibility .drw failed`; that wait is no longer asked there: issue 2189.)

Without `-q` the session goes on after the print: the sentence is said the same way, and the
exit code is whatever ends the session later. What the session says after the print goes
where it went before.

How: the writers say when their file is there (`export_wrote`, which sets the start line's
mark to `wrote`); the block `if(cli_opt_do_print)` of `Tcl_AppInit()` reads the mark after
the print and sets the exit code. `main()` keeps where the standard error went when a print
is on the start line, and `start_line_stderr()` puts it back for the time of the print.

## Limits

- Only the start line. What a print TYPED in a session answers (`xschem print pdf <file>`
  answers empty whether the file was written or not) is not changed: issue 2157, Open 2.
- Only the print's own lines reach a makefile's standard error. Everything else an xschem
  off a terminal's foreground says still goes to nowhere, as before.
- A PDF whose PostScript could not be converted counts as not written: 1 (before: 0 and no
  word). Driven by the closing reader with the converter set to a command that answers 1
  (`--tcl 'set to_pdf false'`): no PDF, and three lines: `tcleval(): evaluation of script:
  convert_to_pdf {/tmp/psplot_<x>.ps} {<file>} failed`, `: error renaming
  "/tmp/psplot_<x>.pdf": no such file or directory`, then the start line's own line. The
  PostScript stays in `/tmp`, not beside the PDF, and none of the three things the own line
  asks to check is the cause there.
- A build without cairo writes a picture through a converter that answers nothing: there
  `--png` with a window keeps its code (0), written or not.
- On Windows the sentence is not kept for a start off a console (the code is).
- The kept standard error was taken with a plain `dup()`: on a start whose standard input
  or output was CLOSED (`<&-`, `>&-`, or both) it took descriptor 0 or 1. On a display the
  print wrote its file whole and then aborted; without a display, and for a sheet that is
  not there, the print's own line or sentence was lost with the exit code kept (exit 1 and
  an empty log). With the standard error closed alone and the session log on, the print's
  lines were written into the session log as a command. Found by the readers of issue
  2238 and cured there: the descriptor is taken at 3 or above, and `main()` opens /dev/null
  on each standard stream that is closed before any file is opened (rows C3, C6 and C7 of
  `tests/headless/test_start_line_three_things_2238.tcl`).
- With `-l <file>` the engine's own lines (`can not open file`, `can not do a png export`)
  go to that file, as every line of the engine does; the sentence goes to the standard error.
- `--pdf` with a window and no `--plotfile` asks for a name in a dialog, as before; a
  dialog given up there writes nothing and ends with 1 under `-q`, with the line `Nothing
  was written: the print did not end well. Check that the folder is there, that it can be
  written and that the device has room, then export again (export)` (read from the code,
  not driven). `--png` and `--svg` with no `--plotfile`: issue 2189, Limits.
- For the time of the print everything xschem writes on the standard error goes where it
  went: the print's lines, and also the lines of an xschem that is ended by a signal while
  its print waits (`FATAL: signal 15`).
- A folder that goes away between the look and the write, and a disk that is full: the
  print ends with 1 and the start line's own line (driven for `--svg` and `--png` onto
  `/dev/full`; a PDF is put in place by a rename and was not driven onto a device). The
  line names three things to check; it does not know which is the cause.

- A name that starts with `~` and a user that is not there (`--plotfile '~nosuchuser/x.pdf'`):
  1, and beside the start line's own line the log holds raw lines of the look before the
  write (`tcleval(): evaluation of script: export_refused ... failed` / `user "nosuchuser"
  doesn't exist`, the same pair for `convert_to_pdf`). They come from `export_refused`, a
  neighbour's ground (the second batch); not cured here.
- For the time of the print the engine's own lines reach the log too, also on a print that
  WROTE: of thirty prints of ten sheets one left a line (`get_surface_from_b64data(): failure
  creating image surface from "image_data" attribute`, for a sheet with an embedded image;
  exit 0, the picture written). Accepted (card M-C3).
- A start line with NO print and a sheet that is not there was not changed here (Open 2).
  Measured then, as a makefile starts it: `--nogui -q <sheet>`: exit 0, nothing on either
  stream; `--nogui -q -n -o <folder> <sheet>`: exit 1, no netlist, nothing on either stream
  (the line `load_schematic(): unable to open file` goes to nowhere); with a window either
  stood at the box `Unable to open file`. Since issue 2238 both say one line and end with
  1, with no box; a start line with a script or a command after the load is as it was.
- A folder given as the sheet's name counts as not there (the load takes regular files
  only; driven by the closing reader). A sheet from the web that the load cannot get ends
  the same way, the line and 1 (read from the code, not driven).
- A `--command` or `--script` that ends xschem itself gives its own code: after a print that
  wrote nothing `--command 'xschem exit closewindow force'` still ends with 0, as before the
  round, and `--command 'exit 3'` with 3. The print's 1 is joined only at the `-q` exit.

## Open (the user's to decide)

1. The other failures of the start line could get a code too (a `--tcl` or `--command`
   script that raises, a simulation that could not start; read from the code, not driven):
   only the netlist, the print and a sheet that cannot be loaded for a netlist set one today.
2. A start line with `-q` or `-n` and NO print that names a sheet that is not there: with a
   window it stands at a box, and `--nogui -q` ends with 0 and no word (measured, in the
   Limits). It could get the print's cure (one line where the standard error went, 1, no
   box). Recommended: build, in the second batch. Built: issue 2238.

## Suite

`tests/headless/test_start_line_print_exit_code_2190.tcl` (both arms; the rows with a window
need a display). Rows C1 and C2 of `test_export_names_say_nothing_written_2157.tcl` pinned
the exit code 0 and now read 1.
