# 2191 — A file whose name starts with `~` no longer keeps the file dialog away

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=1`

Item M of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`a-folder-that-holds-a-file-whose-name-starts-with-a-tilde-keeps-the-file-dialog-from-coming-up`
of the batch's decision page, answered `build` ("The dialog reads such a name as a plain
name") under the user's words of 2026-12-10, "just go with your recommendation for all".
First written down as the card Y-D4 of the eleventh round's item Y. Receipt:
`doc/claude/left_1915_batch/receipts/R12-M-fix.md`.

## What a designer did and saw

A folder that holds a file whose name starts with `~`: a file `~x`, or the lock file Word
leaves beside an open document (`~$name.docx`). With that folder in view a file dialog
raised `user "x" doesn't exist` (for Word's file: `user "$name.docx" doesn't exist`) and no
dialog came. The error names no file.

Which dialogs, measured on the code before this issue (the card said "File > `Open`, `Save
as` and every export dialog"; it is each dialog whose list holds the file):

- `Save as` and File > `Merge` list every file: any such file took them away, Word's lock
  file included.
- File > `Open` lists the files that end in `.sch`, `.sym` or `.tcl`, an export's dialog the
  files of its own ending: these came up beside Word's lock file, and were taken away by a
  `~` file with a listed ending (`~x.sch`; `~n.png` for `PNG Export`), or as soon as the
  `Search:` field was cleared.

Why: the dialog's list of the folder (`setglob`) hands each name to `is_backup_file`, which
asked `file tail` of it; Tcl reads a name that starts with `~` as a user's home folder.

## What it does now

The dialog reads a name of the folder's list as a plain name:

- File > `Open`, `Save as`, `Merge` and the export dialogs come up in such a folder, and
  the list shows the files it showed nothing of before (`~x`, `~$name.docx` in `Save as`
  and `Merge`; `~x.sch` in `Open`); an autosave file (`cell~.sch`) is still not listed.
- A click on such a file puts its name in the `File:` field, and `OK`, Return in the field
  or a double click takes THAT file of the folder in view. This holds also for a file
  called `~`, and for one called `~` and the name of a user that is there (`~root`): before
  issue 2157's rule could have read those as a home folder.
- The `Fuzzy:` field works in such a folder (it raised the same error at the first letter
  in a dialog that lists by extension), and finds a file inside a folder called `~dir`
  under that folder's name.

Two older faults in the same procs were cured with it (one line each):

- **A folder that cannot be read**, typed in the `File:` field and Return (or `~root` and
  `OK`, which issue 2157 reads as that user's home folder), raised a Tk error box
  (`couldn't read directory ...: permission denied`). The dialog now goes there with an
  empty list, and the Command window says `The folder <folder> cannot be read: its list is
  empty. Choose another folder (file dialog)`, once while that folder stands (not again at
  every key typed in `Search:`), and again when the folder is met again (`setglob`; rows
  T5, U1).
- **The `Fuzzy:` field listed an autosave file** (`cell~.sch`), which the plain list never
  shows. It is left out there too (`fuzzy_filter_files2`; row T4).

The same holds at Insert symbol's dialog (the one that does not wait): it comes up in such a
folder, lists `~s.sym`, and a click puts that name in the field (driven by the second
reader; the placing itself not driven).

A name the designer TYPES with `~` in front is still their home folder (issue 2157): `~`,
`~/` and `~/pics` go into that folder, `~/pics/x.png` is the file there.

How the two are told apart: the click notes the name it put in the field
(`file_dialog_right_listboxselect`), and `file_dialog_typed_home` answers "typed" for a name
with `~` in front that is not that name. The note is forgotten when the list is made again
(another folder, `Up`, `Home`, a search).

## Limits

- A name typed by hand that is, letter for letter, the name the last click put in the field
  is read as that file of the list.
- A double click on a file called `~` or `~` and a user's name (`~root`) does nothing: the
  dialog stays, and `OK` or Return in the `File:` field then takes the file (driven). That
  door asks first whether the name in the field is a folder, the way it always did; Return
  with the keyboard in the list asks the same (read from the code). A file `~x` where `x`
  is no user is taken by a double click too.
- `~name` typed where no user `name` is: a plain name of the folder in view, as before.
- A click on a file called `~` (or `~` and a user's name), then a letter in `Search:` or in
  `Fuzzy:` (the list is made again and the note of the click is forgotten), then `OK` with
  the `File:` field untouched: the field still reads `~` and is now read as typed, so the
  dialog goes into the home folder and the file is not taken. Nothing is opened or written
  in a wrong place; a second click on the file takes it. (Measured by the second reader.)
- A sheet called `~x.sch`, which the dialog can now open, reads `./~x.sch` in the window's
  title and in `Save as`'s `File:` field, and `Save as` asks `Overwrite <folder>/./~x.sch?`:
  Tcl's `file tail` of such a name, older. The right file is written.
- Only the file dialog's own list was cured (`is_backup_file`, `fuzzy_walk`,
  `fuzzy_filter_files2`). Other places that list a folder were not driven with such a file.

## Open (the user's to decide)

1. A double click on a file called `~` or `~root` could take the file as `OK` does.

## Suite

`tests/headless/test_file_dialog_tilde_names_2191.tcl` (both arms; the dialog's rows need a
display).
