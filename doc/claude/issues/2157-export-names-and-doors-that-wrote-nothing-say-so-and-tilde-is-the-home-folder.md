# 2157 — The names and doors at which an export still wrote nothing say so, and `~` is the home folder

**STAMP:** `v1 claim=fixed tree=3dc409451 stamped=2026-12-10 fix=taken open=4`

Item Y of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`exports-that-still-write-nothing-without-a-word` (issue 2060, Limits), answered `say`: "These
doors say it too, and `~` is taken as your home folder". Receipt:
`doc/claude/left_1915_batch/receipts/R11-Y-fix.md`.

## What a designer did and saw

Issue 2060 made File > Image export say `Nothing was written` for a folder that is not there.
Four things were left, each measured again on the code before this change (the suite's rows
H1 to H4, K1, K4, K5, K6, B1, B5, B6 and C2 red on it):

1. In the file dialog, the name `~/pics/t.png` typed in the `File:` field and the `OK` button:
   the export said that the folder `<the folder in view>/~/pics` was not there. (Return in the
   field already took `~` as the home folder; the button did not.)
2. `PNG Export` onto a name that is a link whose target lies in a folder that is not there:
   nothing written, nothing said. (`SVG Export` onto such a link said that the file could not
   be written in the link's own folder, which is there.)
3. `PDF/PS Export` with a name that holds a brace (`a{b.pdf`), in a folder that is there:
   nothing written, nothing said.
4. The start line's print with a window (`xschem --pdf --plotfile <a folder that is not
   there>/x.pdf <sheet> -q`): the sentence went to the Command window, which `-q` closes at
   once; nothing on the terminal.

## What it does now

1. **`~` is the home folder at the `OK` button too** (`file_dialog_getresult`): a `~` at the
   start of the typed name, at every door that uses this file dialog (the exports, File >
   `Open`, `Save as`, the symbol chooser). `~/r11try_y/pics/t.png` and `OK` writes the picture
   in that folder of the home folder; with a folder that is not there the sentence names the
   folder of the home folder.
2. **A link is said as a link.** The look before the write (`export_refused`) asks the folder
   the link's target lies in (`export_lands_in`), and the sentence says what the name is:
   `Nothing was written: dang.png is a link to /home/analog/r11try_y/nowhere/gone.png, and the folder /home/analog/r11try_y/nowhere is not there. Export again and choose another name (export)`,
   on the status line `Nothing was written: the name is a link into a folder that is not there (export)`.
   A link to a file that cannot be written: `... is a link to <file>, which cannot be written.
   Export again and choose another name (export)`. The link is left as it was. `SVG Export`
   says the same sentences. A link whose target can be written takes the picture through the
   link, as before.
3. **A brace is said as a brace.** `PDF/PS Export` and the typed `xschem print pdf` (and, by
   the same look, the print key and `Hierarchical PDF/PS Export`: the road of issue 2060's
   rows, not driven with a brace) with a name the PDF and PostScript writer
   cannot be handed (`export_name_braces`: a brace without its pair, a backslash that takes a
   brace away): nothing is drawn or written, and
   `Nothing was written: the name a{b.pdf holds a brace or a backslash that a PDF or PostScript export cannot write. Export again and choose a name without them (export)`,
   on the status line `Nothing was written: the name holds a brace or a backslash (export)`.
   A name with a pair of braces (`a{b}c.ps`), a space, a dollar or brackets is written as
   before; `PNG Export` takes a brace as before (so does `SVG Export`, whose writer opens the
   name itself: read, not driven).
4. **The start line's print says its sentence on the terminal also with a window**
   (`export_refused` reads a mark the start line's print sets): `-q` or not. With `--nogui`
   it already did (see Limits).

The Selection entries (`PNG Selection Export`, `PDF Selection Export` and the others) look at
the link and at the brace before the engine is asked (`export_selection`), as they look at the
folder: what is selected stays selected at such a refusal. Before, the engine unselected
first and then wrote nothing.

Each way on was followed right after the refusal, in the user's form off screen at 1366x768:
the same entry again with another name writes the file.

After the second reading (repair pass 1):

- `~` alone, `~/` and `~/<a folder>` typed in the `File:` field and `OK`: the dialog goes
  into that folder and stays, as at Return (`file_dialog_ok_goes_in` asks
  `file_dialog_entry_enter`); nothing is asked and nothing is answered. After the first cut
  `OK` asked `Overwrite <home>?` and answered the home FOLDER as the file.
- A link that leads nowhere (a link to itself, a pair of links to each other, more links in
  a row than the system follows): `PNG Export`, `SVG Export`, their Selection entries and the
  typed `xschem print png|svg` say `Nothing was written: <name> is a link that leads back to
  itself or through too many links. Export again and choose another name (export)`
  (`export_link_loops`). Before, a picture wrote nothing without a word, and `SVG Export`
  named a cause that was not the true one. `export_lands_in` follows 40 links, as the system
  does when it opens a file: 34 links in a row into a folder that is not there are followed
  to the end and said with that folder.
- `PNG Export` onto a dangling link that lies in a folder that cannot be written, its
  target's folder writable: before this issue it was refused, with a cause that was not true
  (`<name> cannot be written in <the link's folder>`); now the picture is written through
  the link, as `SVG Export` did before and does now (the folder asked is the one the link
  leads to). To undo: ask the link's own folder too in `export_refused`.

## Limits

- Where the start line's sentence shows, and where it does not. It shows on a terminal
  (`--pdf --plotfile`, with a window since this issue, with `--nogui` since issue 2060) and
  with `--pipe`. It does NOT show where the start line's output goes to a file or a pipe
  without `--pipe` (a makefile, `&`): no line on either stream and exit 0, with a window and
  with `--nogui`, as before this issue: xschem started off the foreground of a terminal
  sends its whole standard output and error to nowhere, every message of the start line with
  it. That is the form the card's "Today" was measured in, and it is not changed (Open 1).
- `--png --plotfile` and `--svg --plotfile` with a window do not end and write no file, into
  a folder that is there too, on the code before this issue as well: the sentence cannot be
  reached at those two doors (defect card Y-D1 in the receipt).
- A typed name that is a folder and does NOT start with `~` (`/tmp`, `sub`) at the `OK`
  button stays as it was: it is asked about as a file (`Overwrite <folder>?`), where Return
  goes into it. Older.
- A PDF or PostScript export onto a link that leads back to itself puts a file in the link's
  place, as onto any link (row S3): a file was written, nothing is said.
- The exit code of a start line's print that wrote nothing stays 0, as before (Open 1).
- What a script is answered stays as it was: the typed `xschem print` answers empty when
  nothing was written as when the file was (Open 2).
- A PDF or PostScript export onto a link still puts a file in the link's place and leaves the
  link's target as it was, where a picture goes through the link (Open 3). A file was
  written, so nothing is said.
- `~name/` (another user's home folder) is read by the dialog as Tcl reads it; a folder that
  is really called `~` under the folder in view is reached as `./~/...`.
- The start line's `--svg --plotfile` with `--nogui` into a folder that is not there was read,
  not driven: the SVG writer prints its own line (`can not open file: ...`) and asks
  `export_not_written`.
- A folder that goes away between the look and the write, and a disk that is full, still
  write nothing (or a cut file) without a word, as before.

## Open (the user's to decide)

1. An exit code that is not 0 when the start line's print wrote nothing (the start line's
   netlist ends with 10 on an error, a print without a file name with 1; a PNG print without
   a display ends with 0).
2. The typed `xschem print` could answer a script 0 or 1, or raise, when nothing was written.
3. A PDF or PostScript export onto a link could write through the link, as a picture does.
4. A brace in a PDF name could be written instead of refused (the name handed on as data).

## Suite

`tests/headless/test_export_names_say_nothing_written_2157.tcl` (both arms; the file dialog,
the pictures and the start line with a window need a display). Rows H5, H6, K7, K7b, K8 and
S3 came with repair pass 1.
