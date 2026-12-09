# 2070 — ASE-L: a folder of saved results that cannot be read gets a sentence in the three Results dialogs

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=1`

Item R of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`results-delete-and-save-on-a-folder-that-cannot-be-read-show-a-raw-error-box`, option
`say`; first written down in issue 2015, Open 1). Receipt:
`doc/claude/left_1915_batch/receipts/R10-R-fix.md`. Suite:
`tests/headless/test_ase_saved_folder_unreadable_2070.tcl`.

## What a designer did and saw

The folder of the saved results (`<run directory>/saved/<library>/<cell>`, or the same under
the Directory the session names) is there and cannot be read: its mode took the read right
away. Measured on the code before this issue (the suite's rows, red there):

- Results > `Delete…` and Results > `Save…`: the entry raised `couldn't read directory "…":
  permission denied`, which the toolkit shows in its own box titled `Application Error`; the
  Delete dialog stood behind it with an empty list and an empty line, the Save dialog built
  in part.
- Results > `Select…`: no box. The Saved list was empty, without even `Last run`, and nothing
  was said.
- `OK` in a Save dialog that was already open: `Save failed: couldn't read directory "…":
  permission denied`.

## What it does now

No box of the toolkit comes. Each dialog opens whole and its line says one sentence that
names the folder and the cure:

- Results > `Delete…`: the list is empty and the line reads

  > The folder of the saved results, …/saved/glib/bench, cannot be read, so its saved results
  > are not listed: make that folder readable, then choose Results > Delete… again.

  `Delete` with nothing to select asks nothing, and the sentence stays. The cure followed as
  written (the folder made readable, Results > `Delete…` chosen again): the results are
  listed and the sentence is gone.
- Results > `Select…`: the Saved list shows `Last run` alone (it does not live in that
  folder) and the line reads the same sentence, ending `… then choose Results > Select…
  again.` After the cure the list is whole and the line says what it says of the result in
  view.
- Results > `Save…`: the dialog opens whole and its line reads

  > The folder of the saved results, …/saved/glib/bench, cannot be read, so nothing can be
  > saved there: make that folder readable, or name another Directory, then press OK.

  `OK` on such a folder says the same sentence, the dialog stays and nothing is written
  (whether the name is taken there cannot be known). The cure followed (the folder made
  readable, `OK` again): saved, and the dialog closes.

In each dialog the line and the buttons are in view, at 1920x1080 and at 1366x768. The Select
and the Delete dialog open at the size they always have and the sentence wraps inside (the
lists give the room): the sentence waits for the dialog to be on the screen. The Save dialog
opens taller by the sentence's lines.

A folder that becomes unreadable under a Delete dialog that already lists it: `Delete`, `OK`
on a selected row answers as issue 2015 built (`Delete failed: the folder of the saved
results, …, cannot be read: make that folder readable, then press Delete again.`, the row
still selected, nothing removed); Results > `Delete…` chosen again then empties the list and
says the sentence above.

## Limits

- Only a folder that is there and cannot be read. A folder above it that cannot be entered
  reads as "no saved results", as before; a listing that fails for another reason still
  raises.
- The folder readable but not searchable (mode 0444): `Delete…` lists nothing and its line is
  empty, `Select…` lists `Last run` alone with no word, and `OK` in `Save…` answers `Save
  failed: can't create directory "…/.<name>.partial.<n>": permission denied`. As before.
- ONE saved result whose own folder cannot be read is left out of both lists without a word
  (the others are listed). As before.
- A dangling link, or a file, in the folder's place: nothing is listed and nothing is said;
  `OK` in `Save…` answers `Save failed: can't create directory …: no such file or directory`
  (or `file already exists`). As before. In none of the three is anything written or deleted,
  and no box of the toolkit comes.
- In Results > `Select…` the line is also the line of the row that is armed: a row clicked
  after the sentence takes the line for its own words, and the Saved list then shows `Last
  run` alone with nothing saying why until the entry is chosen again.
- The name Results > `Save…` offers on such a folder is the plain one (it cannot be told
  from the names taken there).
- The sentence is said at each fill of a list (when the dialog opens, when its entry is
  chosen again, when its Directory is changed), not at the moment the folder changes.

## Open

1. Whether Results > `Select…` should keep the sentence in view while a row is armed (a
   second line, or the title of its Saved region).
