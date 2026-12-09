# 1980 — Edits thrown away by an answer are not offered back at the next open

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=6`

Item A of the eighth round of the batch `doc/claude/left_1915_batch/`: the card
`edits-thrown-away-are-offered-back-as-another-sessions` of the batch's decision page (issue 1959,
Open 10), answered by the user with `remove`: "The autosave file is removed at those two discards.
The edits you threw away are then not offered again." Receipt:
`doc/claude/left_1915_batch/receipts/R8-A-fix.md`.

**The one rule (the driver's ruling of 8 December 2026, after the second reader's report):
the autosave file is removed only when (a) the user answered that the edits may go, (b) the
load that follows has SUCCEEDED, and (c) the file is beyond doubt still the one this window
wrote. Otherwise it stays, as before.**

## What a designer did and saw

An edit on a bench (a source deleted): the title gets its `*` and the autosave file
`<cell>~.sch` is written beside the bench. Then one of:

- File > `Open`, `No` at `save file?`, another sheet picked in the file dialog;
- File > `Reload`, `Yes` at `Are you sure you want to reload?`.

The edits were dropped, as asked. The autosave file stayed beside the bench. Since issue 1959 the
next File > `Open` of that bench then asked `Recover unsaved changes?` about that file, in words
about an earlier session that ended without a save or another session that has the sheet open:
the edits the designer had just thrown away, offered back as somebody else's. Measured in the
user's form on the code before this change (`/home/analog/gbs15/R8/A/logs/saveno.B.log`,
`reload.B.log`): after both discards the file is there, with the bytes of the dropped edit.

## What it does now

The answer that throws the edits away removes their autosave file, as soon as the load that
follows has given a sheet:

- File > `Open`, the toolbar's Open and Ctrl-o (`ask_new_file()`): after `No` at `save file?`,
  once the picked sheet has loaded in place of the edited one. `Cancel` at the question, a
  cancelled file dialog and `Cancel` at the `Already open` box leave the sheet, its edit and the file.
- File > `Reload` and the toolbar's Reload answered `Yes` (`reload_discard_backup`), and the
  reload key answered `OK` (the stock Alt-s, in `callback()`), once the reload has given the sheet.
- `No` at `save file?` of a load over the window: Toggle view (Alt-2) at the top level, and
  `xschem load -window` (the `load` branch of the dispatcher).

The next open of the sheet offers nothing; the sheet comes as saved. A crash right after the
discard loses nothing the designer wanted: the saved sheet is what they chose.

The file STAYS, by the three parts of the rule:

- (a) No answer: a script's or a typed `xschem reload` asks nothing and removes nothing. The
  sheet is as saved and the file with the dropped edit stays; the next edit replaces it, and an
  open by hand before that offers it, as before. The answer is noted for the load that follows
  it and for no other: a door that loads without an answer of its own forgets a note that
  stands (one left by a typed `xschem backup discard_note`, or by a script that stopped
  between its two calls).
- (b) The load gave no sheet. File > `Reload` answered `Yes` (or the reload key, `OK`) on a sheet
  whose own file is gone from the disk or cannot be read, or on an untitled sheet that was never
  saved: the window comes back empty (that is older), and the autosave file, the only copy of the
  sheet left, stays. The same when the sheet's own file is there and is no sheet (0 bytes, what
  a save that failed on a full disk leaves): the file opens, the window is empty, the autosave
  file stays. File > `Open`, `No`, then a name that cannot be opened: the window shows an
  empty sheet under that name (older), the bench's autosave file stays, and the next File >
  `Open` of the bench offers the edits (`Recover unsaved changes?`).
- (c) The file is not, beyond doubt, the one this window wrote (`remove_backup_file_if_owned()`):
  - a file another tab or window of this session still relies on (a tab that went down from the
    sheet with its own unsaved edits, or that wrote the file last): the window gives up its
    claim, the file stays. Since issue 2040 a tab below the sheet relies on the file only
    while the file holds ITS sheet (or one line of edits with it): when this window has
    written a sheet of its own into the file, the file goes with that sheet, and the tab
    below keeps its own bench and shows it at its way up;
  - a file an earlier session or another session left beside the sheet (a sheet edited with the
    autosave off wrote none: the file found there is left, byte for byte);
  - a file ANOTHER SESSION has written since this window wrote it. Two sessions on one bench
    write one file; the second session's first edit replaces it. What the file was (device,
    inode, size, time) is noted where this session writes it or takes it over, and a file that
    is no longer that is left, with the other session's edits in it. Driven with a real second
    xschem, still running, on a scratch copy. This part of the rule sits in the removal every
    discard by ownership uses, so it also holds for the `No` of a quit, of Ctrl-w and of the way
    up, and for `xschem backup drop`; for the removal a quit or Ctrl-w makes after its saves
    (issue 1978: `xschem backup droppable`, `hierarchy_drop_later`; rows J1 of
    `tests/headless/test_quit_asks_first_1978.tcl`); and, for the sheet on screen, at the `OK` of a close's
    question (`UNSAVED data: want to exit?`) and at File > `Clear Schematic` (both driven with
    the second xschem).

Inside a block, File > `Reload` is about the block on screen: its file goes, the file of the
bench above stays, and the way up gives the bench with its edit and its `*`.

An earlier session's edits TAKEN with `Yes` at `Recover unsaved changes?` are this window's
from then on: File > `Reload` answered `Yes` (the question there reads `Are you sure you want
to reload?`, buttons `Yes` and `No`) gives the sheet as saved and removes their file (Open 5).

## The other doors that drop edits by an answer (read in the code, not changed)

- The `OK` of a close's question (`ask_drop_unsaved()`): removes the files of every level the
  window holds with unsaved edits, by the same ownership rule.
- The `No` of Ctrl-w and of File > `Quit Xschem` on the top sheet (`hierarchy_close`: `xschem
  backup drop`) and the `No` of the way up (`go_back()`): remove the file, same rule.
- File > `Clear Schematic` (`clear_schematic()`: `drop_owned_backup()`): removes the file this
  window wrote.

## Limits

- Without a display File > `Open` asks nothing and loads nothing (as before); the reload rows of
  the suite run on both arms.
- (Cured by issue 1999, `doc/claude/issues/1999-*.md`: a level above now has a note of what
  its file is, and the way up shows this window's own sheet. What follows is the state this
  issue left.) THE LEVELS ABOVE at the `OK` of a close: a tab one level down below an edited bench, another
  session replaces the bench's file, the tab is closed with `OK`: the bench's file is removed
  with the other session's edits in it (`ask_drop_unsaved()` goes by `sch_backup_mine[]`, which
  has no note of what the file is; it needs a note per level, taken where the way down writes
  the file). Measured by the second reader, not built: a card. The same at the `No` of File >
  `Quit Xschem` and of Ctrl-w from one level down: the way up reads the other session's file as
  this window's (`load_backup_mine()`), and the `No` for the bench then removes it.
- Where the system gives no time below the second, a file another session rewrote in place
  within the same second and to the same size is not told apart.
- One level down below an edited bench, File > `Open` asks only about the block on screen and
  then shows the picked sheet at the top level: the bench above is in no window, its edit in its
  autosave file, which is offered at the next open of the bench. That is the road the look of
  issue 1954 (Open 6) named beside Alt-2; this issue does not change it.

## Open (the user's to decide)

1. Beyond the card's two discards the same answer was cured at its siblings: the toolbar's Reload,
   the reload key, `No` at `save file?` of Toggle view at the top level and of `xschem load
   -window`. Keep, or narrow to File > `Open` and File > `Reload`.
2. A script's `xschem reload` leaves the autosave file (no answer was given). Should a reload
   that nobody answered remove it too?
3. File > `Open` one level down below an edited bench (Limits): ask about the bench as a close
   does, or open in a new tab as Alt-2 does since issue 1981.
4. The offer's words when a file IS left by a road with no answer (a script's reload, then an open
   by hand): still "an earlier session ... or another session". The card's option `name` (the box
   names edits this session dropped) was not chosen.
5. An earlier session's edits taken with `Yes` at the offer, then File > `Reload` `Yes` to see the
   saved sheet again: the file goes (kept as built: taken edits are this window's). The second
   reader's alternative: a file that came from the offer is left by a reload until this session
   has made an edit of its own.
6. File > `Open` of a name that cannot be opened leaves an empty sheet under that name (older,
   not built here): refuse the open and keep the sheet in the window instead. On the same card:
   after a reload that gave no sheet (the sheet's file gone or unreadable) the autosave file
   stays, but the window shows an empty sheet under the bench's name, and the FIRST device
   placed there replaces the autosave file: the bench is then in no file. The cure is the same:
   a reload whose file cannot be read says so and does not empty the window.

## Suite

`tests/headless/test_discard_removes_autosave_1980.tcl` (both arms; the rows of File > `Open`
and of the boxes need a display).
