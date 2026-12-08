# 2015 — ASE-L: Results > `Delete…` of a saved result that is already gone says so

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=1`

Item R of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`delete-of-a-result-removed-elsewhere-says-it-exists`, option `words`; found beside issue
1984). Receipt: `doc/claude/left_1915_batch/receipts/R9-R-fix.md`. Suite:
`tests/headless/test_ase_delete_gone_result_2015.tcl`.

## What a designer did and saw

Results > `Delete…` with a saved result selected that another ASE-L session window (or a
shell) had removed after the dialog's list was filled; `Delete`, `OK`. The dialog's line read

> fourth exists and is not a saved result.

(`fourth` was the result's name). It does not exist any more. The row left the list and
nothing stayed selected, as it should; only the words were wrong.

## What it does now

> fourth is already gone: it was removed somewhere else after this list was filled, and
> nothing was deleted now.

One sentence, wrapped in the dialog, over its buttons. The row leaves the list and nothing is
selected, as before; `Delete` once more answers `Nothing selected.` Of two results asked with
one still there, the one is deleted and the other is said as gone, in one line (`Deleted 1
saved result. fourth is already gone: …`).

A folder that IS there and is no saved result any more (its description file is missing or
damaged, or a file of that name stands in its place) keeps the sentence it had,
`third exists and is not a saved result.`, and nothing of it is touched.

The other answers of a delete for a name that is not on the list, each one sentence:

- The folder of the saved results cannot be read (the delete raised `couldn't read directory
  …: permission denied` out of the button's press): `Delete failed: the folder of the
  saved results, …/saved/glib/bench, cannot be read: make that folder readable, then press
  Delete again.` Nothing is removed and the row stays selected; followed as written (the
  folder made readable, `Delete`, no click in the list): `Deleted 1 saved result.`
- A script that asks `ase::saved_delete` for a name of its own (it has no list): `No saved
  result is named neversaved: nothing was deleted.`
- An empty name, or a name with a path in it: `'../x' is no name of a saved result (a name
  has 1 to 64 characters and no / or \): nothing was deleted.`
- A name asked twice in one delete is deleted once and not spoken of again.

## Limits

- Whether a result is gone is asked of the folder of the saved results at the moment of the
  delete: its own folder (the folder a result of that name is given) is not there, or holds
  ANOTHER saved result. A folder of a like name beside it (`<name>-2`) does not count: a
  result that was saved into such a folder and lost its description reads as gone, and that
  folder is left on the disk.
- Of several results that are gone the line names the first, as it does for any other refusal
  of a delete.
- The Delete dialog tells the delete that its names come from a list; any other caller is
  answered as a script.
- Only a folder of the saved results that cannot be read is answered with its sentence; a
  listing that fails for another reason still raises, as before.

## Open

1. The lists of the Select, Save and Delete dialogs are filled by a listing that still
   raises when the folder of the saved results cannot be read (older; read in the code, not
   driven): a dialog opened on such a folder shows no sentence.
