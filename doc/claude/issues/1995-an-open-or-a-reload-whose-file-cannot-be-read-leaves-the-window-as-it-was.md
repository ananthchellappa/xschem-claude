# 1995 — An open or a reload whose file cannot be read says so and leaves the window as it was

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=3`

Item B of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`open-or-reload-of-a-file-that-cannot-be-read-empties-the-window`, option `refuse`; issue
1980, What it does now (b) and Open 6). The receipt is
`doc/claude/left_1915_batch/receipts/R9-B-fix.md`; the probes and logs are in
`/home/analog/gbs15/R9/B/`. Issues 1994 and 1996 are the same item's other cards.

## What a designer did and saw

- File > `Open`, `No` at `save file?`, and a name typed that does not exist
  (`tb_bandgap_typo.sch`; or the bench's own name typed without its folder, which is looked
  for in the folder the file dialog shows): the alert `Unable to open file: ...`, and then an
  EMPTY sheet under the typed name in the window. The bench was gone from the window.
- File > `Reload` answered `Yes` on a sheet whose own file was gone or could not be read: the
  same alert, and an empty, unmarked window under the bench's name. A sheet that was never
  saved was emptied by a Reload too.
- The autosave file of the edits stayed in these cases. But in the empty window after such
  a Reload, the first device placed replaced that autosave file: it then held that one
  device and nothing of the bench, and the bench was in no file.

## What it does now

Such an open and such a reload are refused before anything is taken down. The sheet in the
window, its unsaved edits, its mark (`*`), its undo list and its autosave file are as they
were, and an edit made afterwards writes the whole sheet into the autosave file as ever.

File > `Open` (also the toolbar's Open and Ctrl-o) and File > `Open in new window` (Alt+O),
for a name the file dialog gave, in the window and into a new tab alike (no tab is made for
the name). The sentence, in an alert and in the Command window:

> Open: there is no such file:
> /path/typed/tb_bandgap_typo.sch
>
> Nothing was opened. The sheet in the window is as it was.
>
> A name typed without a folder is looked for in the folder the file dialog shows. To make a new cell: File > Clear Schematic, then File > Save as.

For a file that is there and cannot be read the first line is `Open: the file cannot be
read:`. A `No` given at `save file?` before the refusal drops nothing: nothing was loaded.
Inside a block, the answers about the sheets above (issue 1994) are not carried out either.

File > `Reload`, the toolbar's Reload, the reload key, and `xschem reload` typed or run by a
script:

> Reload: 'tb.sch' has no file on the disk (it was never saved, or its file is gone):
> /path/of/tb.sch
>
> Nothing was reloaded. The sheet in the window, its unsaved edits and its undo list are as they were.
>
> To put the sheet on the disk: File > Save as.

For a file that cannot be read the first line is `Reload: the file of 'tb.sch' cannot be
read:`; for a file of 0 bytes it is `Reload: the file of 'tb.sch' is empty (a save that
failed can leave an empty file):`; for a file that holds something and is no sheet it is
`Reload: the file of 'tb.sch' does not read as a schematic or symbol:`. The cure the sentence names was followed by hand right after the
refusal: File > `Save as` under the bench's own name puts the sheet, with its edits, on the
disk again; the mark goes off and no autosave file is left.

## What is as it was

- A script's `xschem load <new name>` still gives an empty sheet under that name with no
  alert: scripts make a new cell that way. So does a load TYPED by hand (Execute TCL,
  `-inplace` in the Command window, a proc typed by name), of a new name and of a file that
  is there and cannot be read: the card names File > `Open` and File > `Reload`, and a typed
  load is only asked `save file?` first (issue 1994). So does `xschem load_new_window <name>`
  given the name. The start line's handling of a name is not
  changed either.
- File > `Open` of a file that is there, can be read and is not a schematic is not tested
  here; it loads what it loaded.

## How it is built

`load_refused_unreadable()` (actions.c) makes the test `load_schematic()` itself makes
(`my_fopen()`), and for a reload also `is_xschem_file`'s; it is called by `ask_new_file()`,
the dispatcher's `reload` branch and the reload key before anything is unselected or taken
down. The sentence is `load_refused_words`, said by `load_refused_say` (xschem.tcl). A
generator and a sheet from the web are not local files and are not tested.

## Limits

- The refusal's alert does not come when there is no display; the sentence is then written
  on the terminal (and in the Command window's log when there is one).
- The alert is the product's plain alert (`OK`); it does not offer to make the cell.
- A file of 0 bytes is refused at a reload only. File > `Open` of such a file gives an empty
  sheet under its name, as before.
- "No sheet" at a reload is `is_xschem_file`'s answer 0: the file has no line `v {xschem
  version=... file_version=...}`, does not begin with `#!`, and holds four or fewer lines
  that read as xschem records (the `G`, `K`, `V`, `S`, `E`, `F`, `T` lines, boxes, lines,
  wires, devices). An old, nearly empty sheet without the version line is therefore refused
  at a reload too.
- A name typed without a folder in the file dialog's `File:` field is still looked for in
  the folder the dialog shows, not in the folder of the sheet in the window; the sentence
  says so and shows the path that was tried.

## Open (the user's to decide)

1. File > `Open` of a name that does not exist used to give an empty sheet under that name,
   after the alert, in an empty window too. It is refused everywhere now, as `xschem load
   -gui` already refused it. If making a new cell that way is wanted, it could be allowed in
   an empty untitled window only, or asked (`Make a new cell <name>?`).
2. A script's `xschem reload` of a sheet with no readable file is refused as well. It could
   be left to empty the window for scripts.
3. `xschem load -gui` of a name that cannot be read (a recent-file entry, a plain load typed
   in the Command window) keeps its older words (`Unable to open file: <path>`), which name
   no cure; it could say the sentence above.

## Suite

`tests/headless/test_unreadable_file_is_not_loaded_1995.tcl` (both registration lists): rows
O (File > Open, File > Open in new window, what a typed and a scripted load still do) and L
(the reloads), each read after the refusal and after the next action (`u`, an edit), with
the files beside the cell read from the disk; rows X answer the product's own alert with a
generated click and type `xschem reload` in the Command window. Rows L1 to L8 of
`tests/headless/test_discard_removes_autosave_1980.tcl` were about the same cases and now say
that the sheet stays.
