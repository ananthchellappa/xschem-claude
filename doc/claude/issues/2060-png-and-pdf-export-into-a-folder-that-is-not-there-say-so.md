# 2060 — `PNG Export` and `PDF/PS Export` into a folder that is not there say so

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item M of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`png-and-pdf-export-into-a-folder-that-is-not-there-say-nothing` (issue 2004, What it does now;
Limits), answered `say`: "`PNG Export` and `PDF/PS Export` say the same two sentences. They look
at the folder before they write, as the Selection entries do." Receipt:
`doc/claude/left_1915_batch/receipts/R10-M-fix.md`.

## What a designer did and saw

File > Image export > `PNG Export` or `PDF/PS Export`, and in the file dialog a name in a
folder that is not there (or one that cannot be written): nothing was written and nothing was
said, in the Command window, on the status line or on the standard error. The print keys (`*`
and Ctrl+`*`) and `Hierarchical PDF/PS Export` did the same. Measured again on the code before
the change (`tests/headless/test_png_pdf_export_no_folder_said_2060.tcl` run on it: rows D1,
D3, G1, G3, K1, K3 and T2 red; the status line went on showing the line of the selection).

Why: `print_image()` handed the name to the picture writer, and `ps_draw()` wrote a temporary
PostScript file and handed it to `convert_to_pdf`, whose `file rename` raised inside a call
nobody listened to.

## What it does now

The two writers look before they write (`export_refused`, `src/action_registry.tcl`, asked by
`print_image()` and by the prolog of `ps_draw()`). A picture is written into its file: a file
that is there is asked about itself, the folder for a new name (the rule of the Selection
entries). A PDF or PostScript file is put in place by a rename, which asks the folder alone: a
folder that can be written takes the export also over a file that cannot (as before), a folder
that cannot be written refuses it also over a file that can. A name that is itself a folder
takes no export (before: a picture wrote nothing there without a word, and a PDF or
PostScript file was put inside that folder under a temporary name). When nothing can be written,
nothing is drawn or written (no temporary file either), and it is said once with the two
sentences of the Selection entries and of `SVG Export`:

- in the Command window, in the error colour:
  `Nothing was written: the folder /home/analog/r10try_m/nowhere is not there. Export again and choose another folder (export)`
- on the status line: `Nothing was written: the folder is not there (export)`
- for a folder that is there and cannot be written:
  `Nothing was written: new.ps cannot be written in <folder>. Export again and choose another folder (export)`
  and `Nothing was written: the file cannot be written there (export)`
- without a display the first sentence goes to the standard error.

The way on that the sentence names was followed right after the refusal: the same entry again
asks for a file again, and with a folder that is there it writes the picture. The device
selected before is still selected,
the grid, the sheet's modified mark and the undo list are as they were.

The same look is taken at every door of the two writers: the print keys `*` (PDF/PS) and
Ctrl+`*` (PNG), File > Image export > `Hierarchical PDF/PS Export` and `PDF/PS Export Full`,
and the typed `xschem print png|pdf|ps|eps ...` and `xschem hier_psprint <file>`. A typed
command into a folder that is there writes as before and answers as before.

In the session log a refused export is one comment, `# nothing was written: export to <file>`,
in place of the pick's or the typed line's own words; an export that wrote is logged as before
(`xschem print png_view`).

## Limits

- Where it is read. In the saved place of the user's main window (1307x1040) the status line
  lies below the screen's edge at 1366x768 (by 352 pixels) and at 1920x1080 (by 40): the
  sentence is read in the Command window, which Alt+F5 brings to the front (measured on both
  screens). In a window that fits the screen the status line shows it.
- The short sentence is held on the status line until the pointer moves in the sheet, as every
  held line is: an export that worked right after the refused one does not take it down by
  itself.
  Since issue 2158 an export that writes its file takes it down.
- The name field of the file dialog does not take `~`: `~/pics/x.png` is read as a folder
  called `~` under the folder xschem was started in, and the export says that this folder is
  not there. Older; type the whole path.
  Since issue 2157 the `OK` button takes `~` as the home folder, as Return in the field did.
- On the start line (`xschem --pdf --plotfile <file>`, `--png`, `--svg`) a plot file in a
  folder that is not there still ends with exit 0 and no message: the look is not loaded yet
  when that print is made (measured before and after).
  Measured again for issue 2157: on a terminal the sentence was printed; the trial's output
  went to a file, and xschem then sends all its output to nowhere. Since issue 2157 the print
  with a window says it on the terminal too; the exit code is still 0.
- A PDF or PostScript export onto a file that is there, in a folder that cannot be written,
  is refused and said; before, it wrote nothing without a word. A PNG export onto such a file
  writes it, as before. A PNG export onto a file that cannot be written says so (before:
  nothing written, nothing said); a PDF or PostScript export takes such a file's place where
  the folder can be written, as before.
- The session log's comment is written by these two writers only: a refused `SVG Export` or
  Selection entry is in the log as the pick's own words, as before.
- Three kinds of name still fail without a word, as before: a PNG export onto a link whose
  target is not there; a PDF or PostScript export whose name holds a brace (`a{b.pdf`), in a
  folder that is there; and a PDF or PostScript export onto a link puts a file in the link's
  place, the link's target as it was (a PNG export writes through the link).
  Since issue 2157 the first two say their sentence; the third is as it was.
- A folder that goes away between the look and the write still writes nothing without a word.
- Not looked at: a disk that is full (the folder is there and can be written).

## Open (the user's to decide)

1. The held short sentence after an export that then worked: take it down at the next export
   that writes (it is the status line's rule for every held line, not only this one). Built: issue 2158.
2. The file dialog's name field and `~`. Built: issue 2157.
3. The session log's comment for a refused `SVG Export` and for the Selection entries too.

## Suite

`tests/headless/test_png_pdf_export_no_folder_said_2060.tcl` (both arms; the PNG rows, the keys
and the file dialog need a display; rows L with `--logdir`).
