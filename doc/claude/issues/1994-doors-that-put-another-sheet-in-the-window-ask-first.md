# 1994 — Doors that put another sheet in the window ask first: a typed load, a read-only sheet with edits, the bench above a block

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=6`

Item B of the ninth round of the batch `doc/claude/left_1915_batch/`: three cards of the
batch's decision page, answered by the user on the morning of 2026-12-08
(`typed-xschem-load-replaces-an-edited-sheet-with-no-question`,
`edited-sheet-made-read-only-is-dropped-unasked-at-file-open`,
`file-open-inside-a-block-drops-the-edited-bench-above`, each with the option `ask`). The
receipt is `doc/claude/left_1915_batch/receipts/R9-B-fix.md`; the probes and logs are in
`/home/analog/gbs15/R9/B/`. Issues 1995 (a file that cannot be read) and 1996 (a wire begun)
are the same item's other two cards.

## What a designer did and saw

Three ways to lose unsaved edits with no question, all at a door that puts another sheet in
the window. File > `Open` and Ctrl-o ask `save file?` first; these did not.

1. **A plain `xschem load <file>` typed by hand.** On a bench with an unsaved edit, the
   command typed in the Execute TCL dialog, or typed in the Command window with `-inplace`,
   put the other file in the window and asked nothing. The edit was gone from the window; its
   autosave file stayed beside the bench. (A plain `xschem load <file>` typed in the Command
   window is run there as `xschem load -gui <file>`: when the window holds a sheet it opens
   the file in a new tab and the edited sheet stays in its tab. Measured in the user's form on
   the code before this change and after it; that road never lost anything.)
2. **A sheet edited and then made read-only.** File > `Open` put no question and the edit was
   gone when the picked sheet loaded. File > `Clear Schematic` did the same.
3. **File > `Open` inside a block, below an edited bench.** The question was put only about
   the block on screen. The picked sheet then came at the top level of the window, and the
   bench above, with its unsaved edits, was in no window. Its edits were in its autosave
   file, offered at the next open of the bench.
4. **File > `Clear Schematic`, Ctrl-n and File > `Clear Symbol` inside a block, below an
   edited bench** (found by the item's second reader; older than the item). No question; the
   window became an empty untitled sheet at the top level and the bench's autosave file was
   REMOVED: the bench's edit was in no window and in no file.

## What it does now

1. **A person who types `xschem load <file>` is asked `save file?`** before the load replaces
   an edited sheet, as at File > `Open`: `Yes` saves and then loads, `No` drops the edits
   (and their autosave file goes once the other sheet has loaded, by issue 1980's rule),
   `Cancel` and the box closed by its corner load nothing and leave the sheet, its edits, its
   mark and its undo list as they were. A `Yes` whose save does not happen loads nothing.
   A load that a script makes is not asked, as before; nor is a typed load in a session that
   was started with `--pipe`, a line handed in on the pipe or the port, or any load when
   there is no display.
2. **A read-only sheet with unsaved edits is asked about too**, at every door that asks
   `save file?` (File > `Open`, Ctrl-o, the toolbar's Open, File > `Clear Schematic`, a load
   over the window, a typed load, the way down into an embedded symbol). `save file?` cannot
   be the question there, since `Yes` cannot write a read-only sheet. The box is titled
   `Read-only sheet with edits` and says:

   > 'tb.sch' is read-only in this window and holds unsaved edits. They cannot be saved into its file from here.
   >
   > To keep the edits: answer Cancel, then File > Save as, and give another name.
   >
   > OK drops the edits and goes on. Cancel leaves everything as it is.

   `Cancel` is the default. `OK` is the user's own "No": the door goes on, and the autosave
   file of the dropped edits goes when the other sheet has loaded. The cure the box names was
   followed by hand right after a `Cancel`: File > `Save as` under another name writes the
   sheet with its edits, and the window is then on the new cell and can be edited.
   File > `Reload` already asked `Are you sure you want to reload?` on such a sheet, and the
   recent files open a new tab when the window holds a sheet; both are as they were.
3. **Inside a block, File > `Open` asks about every edited sheet above too**, with the
   question a close asks in this door's own words, BEFORE the one about the sheet on screen (`save file?` saves at its
   `Yes`; asked last, nothing is saved before the last answer, and a `Cancel` at either
   question leaves all as it was). This is the reverse of a close and of a Quit, which ask
   about the sheet in front first; and the last question, `save file?`, is the only one that
   names no sheet: it is about the sheet in front. The questions about the sheets above read:

   > Schematic "tb.sch" has unsaved changes.
   >
   > Save changes before another sheet is opened in this window?

   (at File > `Clear Schematic`, its key and File > `Clear Symbol`: `Save changes before the
   window is cleared?`; a close and a Quit read as they did: `before closing?`, `before
   quitting?`.)

   `Yes` saves that sheet, `No` drops its edits, `Cancel` stops the open: the window is still
   in the block and everything is as it was. The answers about the sheets above are not
   carried out at the answer: they are carried out when a file that can be read has been
   picked (not after a cancelled file dialog, not for a name that cannot be read), by the
   close's own walk: every save first, then what was answered `No` is dropped with its
   autosave file. A `Yes` whose sheet cannot be written stops the open before anything is
   moved or dropped. The sheet on screen answered `Yes` at `save file?` is written at that
   answer, as at the top level, also when the file dialog is then cancelled.
   The same question is put at a typed `xschem load` inside a block, at the keys and menu
   entries that load over the window, and at Highlight > `Swap compare schematics`. A
   script's load, also with `-gui`, asks what it asked.
4. **File > `Clear Schematic`, Ctrl-n and File > `Clear Symbol` inside a block ask about
   every edited sheet above in the same way**, before anything is cleared or removed, one
   level down and deeper (a question for each edited sheet above, the nearer one first),
   then `save file?` about the sheet on screen. `Cancel` and the box closed by its corner
   leave the sheet, the level, the undo list and the files beside the cells as they were;
   `No` drops that sheet's edits with their autosave file; `Yes` saves it. `xschem clear
   force` asks nothing, and a typed or scripted `xschem clear schematic` asks what it asked
   (see Limits).

## How it is built

- `typed_load_by_hand` (xschem.tcl) reads issue 1930's mark as it stands (`typed_mark_on`,
  set by the Command window's `ciw_exec` and by the Execute TCL dialog) and answers 1 only
  with a display, in a session not started with `--pipe`, and not while script text is being
  handed in. `typed_load_asks()` (actions.c) asks it; the dispatcher's `load` branch then
  asks `save file?` for a plain load too.
- `save()` (actions.c) calls `readonly_edits_ask` (xschem.tcl) for a read-only sheet with
  edits when its caller asks and there is a display; `OK` is noted as a `No`.
- `open_asks_above()` and `open_carries_above()` (actions.c) call `open_asks_above` and
  `open_carries_above` (xschem.tcl), which call the close's own `hierarchy_ask` and
  `hierarchy_carry` with the door's word (`open`; `clear` from `clear_asks_above`; noted in
  `::open_above_door` for the carrying). `hierarchy_door_words` (xschem.tcl) gives the close's
  procs the words of each door: what follows `Save changes before`, the head of the sentence
  of a walk that stops, and what that sentence says was not done; `close` and `quit` read as
  they did. `ask_new_file()` and the dispatcher's `load` branch
  call them. `clear_schematic()` asks through `clear_asks_above()` (actions.c) and
  `clear_asks_above` (xschem.tcl), which answers only under the mark of a door a hand uses
  (the menu entry, the key: issue 1954's `hand_mark_push`), and carries out with the same
  `open_carries_above()`. A key's handler marks its window busy, and `xschem go_back` does
  nothing under that mark: the mark stays on during the walk, and the walk's own way up is
  let through by `go_back_let_through()` (actions.c), asked in the `go_back` branch of the
  dispatcher: the window must be the one `open_carries_above()` noted, and the command must
  run below that very call of the Tcl proc (`walk_up_token`, xschem.tcl, finds the token C
  handed to the proc in the frames above its caller). So while a box of the walk waits, a
  click on another tab, a key, a tab switch and a typed `xschem go_back` do nothing, as at
  the top level.

## Limits

- When a `Yes` for a sheet above cannot be written, the door stops before anything is saved,
  loaded, cleared or dropped, the save's own alert comes, and the Command window says, at an
  open: `Open: stopped before anything was opened or dropped. 'tb.sch', a sheet above the one
  on screen, was answered Yes and its file cannot be written. Go up to it (Ctrl-e), then File
  > Save as; or answer No for it.` (at a clear: `Clear: stopped before anything was cleared or
  dropped. ...`). Both cures were followed (rows D14, D15). The sentence is in the Command
  window only; the alert is the save's.
- File > `Reload` inside a block asks nothing about a sheet above: it reads the sheet on
  screen again and the sheets above stay above, with their edits (row K9 of
  `tests/headless/test_level_file_of_another_session_1999.tcl`).
- `xschem clear schematic` typed by hand or run by a script inside a block below an edited
  bench still clears with no question about the bench and removes the bench's autosave file:
  only the menu entries and the key ask.
- The sheets above are asked about before the sheet on screen, the reverse of a close, and
  the last question (`save file?`) names no sheet.
- The sheet in front answered `Yes` at `save file?` stays saved when the file dialog is then
  cancelled, as at the top level and as before this issue.
- A typed load is told from a script by the mark the Command window and the Execute TCL
  dialog set. A command typed at another prompt (the terminal xschem was started from, a
  line sent to the pipe or the port) is script text and is not asked.
- A script's `xschem load` over an edited sheet, inside a block or not, still replaces the
  sheet with no question and leaves the autosave files of the edits beside the cells.
- With `Yes` for a sheet above, the walk up to it is seen on the screen before the picked
  sheet comes, as at a close.
- Without a display nothing is asked at any of these doors, as before.

## Open (the user's to decide)

1. The words of the door (`hierarchy_door_words`, xschem.tcl): `Save changes before another
   sheet is opened in this window?` at an open, `Save changes before the window is cleared?`
   at a clear, and `Open:` / `Clear:` at the head of the sentence of a walk that stops. They
   were chosen when this item was joined with the close's; other words are a change of that
   one proc.
2. The box about a read-only sheet has `OK` and `Cancel`. It could offer `Save as...` as a
   third button that opens the form.
3. A typed load in a session started with `--pipe` is not asked, the rule of issue 1974's
   `Save an empty sheet?`. A person can type in the Command window of such a session too.
4. File > `Clear Schematic` and the way down into an embedded symbol now put the read-only
   box as well (they ask `save file?` through the same function). If the box is wanted only
   at the doors issue 1959 lists, it has to be told which door calls.
5. `xschem reload` typed by hand over an edited sheet asks nothing and drops the edit
   (File > `Reload`, the toolbar and the key ask). It could ask as the menu does; the
   command's own purpose is to drop the edits, so it was left.
6. Ctrl-n pressed twice, or held, answers its own question `No`: the question's box takes
   the key `n` for its `No` button. Older than this issue at the top level (`save file?`);
   since this issue the same key also answers `No` to the question about the bench inside a
   block, and the bench's edit is dropped. Not repaired: a held key should not be an answer.

## Suite

`tests/headless/test_doors_ask_before_sheet_goes_1994.tcl` (both registration lists): rows T
(the typed load), R (the read-only sheet), B (the bench above), C (the clears, one level down
and two), each read after the answer and after the next action, with the files beside the
cells read from the disk; rows X answer the product's own boxes with generated clicks and
type the load in the Command window; rows D read each door's words (the question at the
menu entries, the keys, a typed load and Swap compare; the sentence of a walk that stops and
both cures it names; the product's own box, whole and inside the screen; a close's and a
Quit's words as they were); rows N press another tab and run `xschem go_back` while
a box of the walk waits inside the key's handler, and read every tab afterwards.
