# 2030 — A typed load of a file that is there and cannot be read is refused, and a recent-file entry says the sentence of File > Open

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=1`

Item B of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`typed-load-of-a-file-that-is-there-and-cannot-be-read-gives-an-empty-sheet`, answered `there`
by the user on 2026-12-08 (issue 1995, "What is as it was" and Open 3). The receipt is
`doc/claude/left_1915_batch/receipts/R10-B-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/B/`. Issues 2029 and 2031 are the same item's other two cards.

## What a designer did and saw

- `xschem load -inplace <file>` typed in the Command window (or a plain `xschem load <file>`
  typed in the Execute TCL dialog, or a helper typed by name that loads a file) for a file
  that is there and may not be read: on an edited sheet `save file?` came first; then the
  window showed an EMPTY sheet under that file's name, with no alert.
- A recent-file entry whose file cannot be opened, and a plain `xschem load <file>` typed in
  the Command window: the alert `Unable to open file: <path>`, which names no cure.

## What it does now

**A load typed by hand of a file that is there and cannot be read is refused before any
question.** The sheet in the window, its unsaved edits, its mark, its undo list and its
autosave file are as they were. The sentence, in an alert and in the Command window:

> Open: the file cannot be read:
> /path/of/locked.sch
>
> Nothing was opened. The sheet in the window is as it was.
>
> To open it: make the file and the folders of its path readable (their permissions), then open it again.

A file in a folder that cannot be searched is there and cannot be read too: it is refused
with the same sentence (it gave the empty sheet). The cure the sentence names was followed:
the folder made readable, the same line typed again, `save file?`, and the sheet opens. A
FOLDER that stands under the name is refused with a sentence of its own:

> Open: this is a folder, not a sheet:
> /path/of/the/folder
>
> Nothing was opened. The sheet in the window is as it was.

Inside a block the refusal comes before the questions about the sheets above.

**A new name still starts a cell**, as before: on an edited sheet `save file?` first, then an
empty sheet under the name. A link that leads nowhere is a new name.

**A recent-file entry, and every other door that runs `xschem load -gui`** (a plain load typed
in the Command window is run that way), says the same sentence in the place of `Unable to open
file`. For a name that is not there it reads:

> Open: there is no such file:
> /path/of/gone.sch
>
> Nothing was opened. The sheet in the window is as it was.
>
> To make a new cell: File > Clear Schematic, then File > Save as.

No tab is made and the window is as it was, as before.

## What is as it was

- A load a script makes, a typed load in a session started with `--pipe`, and any load with
  no display: an empty sheet under the name, no alert.
- `xschem load_new_window <file>` given a file that cannot be read: a new tab with an empty
  sheet under the name, no alert. It takes no window's sheet.
- File > `Open` and File > `Open in new window` (issue 1995): their sentence, with its line
  about the folder the file dialog shows, is unchanged.

## How it is built

`load_refused_there()` (actions.c) answers 1 for a file that `stat()` finds and
`load_schematic()`'s own test (`my_fopen()`) cannot open, and for a name at which `stat()`
fails with a permission error (`EACCES`: a folder of the path cannot be searched); a name
that is not there (`ENOENT`, `ENOTDIR`) answers 0. The `load` branch of the dispatcher
asks it for a typed load (`typed_load_asks()`, issue 1994) before it asks anything else. The
sentence is `load_refused_words` with the door `load` (xschem.tcl), said by
`load_refused_say`; the `-gui` arm of the same branch says it where it built the older alert.

## Limits

- The sentence at these doors ends on the cure of the case; File > `Open`'s line about the
  folder the file dialog shows is left out, since no file dialog is in play. The sentence for
  a folder under the name names no cure: there is none but another name.
- File > `Open` and File > `Reload` (issue 1995) are not changed: a name inside a folder that
  cannot be searched reads `there is no such file` there.
- A typed load that is refused goes into the action log as a comment (`# declined: <the
  line>`, issue 2029): a replay of that log, which is a script, would load the file as a
  script does. A plain load typed in the Command window is logged as `xschem load -gui
  <file>`, and a replay of it is refused again with the alert.
- A file of 0 bytes, and a file that holds something and is no sheet, load what they loaded.
- The refusal's alert does not come when there is no display, and without a display a load is
  never taken for a typed one.
- A typed `xschem load -window <window> <file>` puts the question about that window's sheet
  first, as before, and is then refused; not driven by a row.
- `xschem load_new_window <file>` typed in an empty untitled window loads through the plain
  load and is refused there too; in a window that holds a sheet it makes the tab, as before.

## Open (the user's to decide)

1. `xschem load_new_window <file>` of a file that cannot be read still makes a tab with an
   empty sheet under its name and says nothing. It could say the sentence and make no tab.
   **Built on 10 December 2026 as issue 2112** (the card answered `say`): a line a person
   typed says the sentence and makes no tab; a script's line is as it was.

## Suite

`tests/headless/test_typed_load_unreadable_refused_2030.tcl` (both registration lists): rows L
(the typed doors: an edited bench, a bench with no edit, a folder, a sheet in a folder that
cannot be searched and the cure followed, inside a block; a new name,
a link that leads nowhere, a file that can be read, a script, a session started with
`--pipe`), G (a recent-file entry invoked from the menu, `xschem load -gui`, `xschem
load_new_window`), X (the product's own alert answered with a generated click, the lines typed
in the Command window). Row O10b of
`tests/headless/test_unreadable_file_is_not_loaded_1995.tcl` said the empty sheet and now says
the refusal. A tip-of-the-day question (`typed-load-of-unreadable-file-is-refused`, topic
`Opening a sheet`).
