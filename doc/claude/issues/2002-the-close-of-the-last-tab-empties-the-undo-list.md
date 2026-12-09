# 2002 — The close of the last tab empties the undo list

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=2`

Item T of the ninth round of the batch `doc/claude/left_1915_batch/`: the card
`u-after-the-last-tab-was-closed-brings-the-closed-sheet-back`, answered `empty` by the
user on the morning of 2026-12-08. The receipt is
`doc/claude/left_1915_batch/receipts/R9-T-fix.md`; probes and logs are in
`/home/analog/gbs15/R9/T/`.

## What a user did and saw

In the user's start (`tb_bandgap`): click `V4`, Delete; Ctrl-w; `No` at
`Save changes before closing?`. The window showed an empty `untitled.sch`. Then `u`: the
bench was back in the window, with `V4`, under the title `untitled.sch*`; Shift-u made it
empty again. The close of the last tab cleared the sheet and left its undo list as it was,
so one key brought a sheet that had just been given up back under the name of a new one.

The same happened after `Yes` (the bench was saved and closed, and `u` then walked the
steps of the saved bench into the untitled window), after File > `Close schematic` and a
typed `xschem exit`, with a read-only sheet that held an edit, and at the tab menu's
`Close`, which runs the same command. With the undo kept on disk (the default) the step
files of the closed sheet stayed in the session's undo folder as well.

## What it does now

The close of the last tab gives the sheet up, and its undo list goes with it. After Ctrl-w
and `No` (or `Yes`) the window is an empty new sheet, and `u` and Shift-u do nothing
there: the sheet stays empty, its title stays `untitled.sch` with no mark of an edit.
The step files of the closed sheet are removed from the disk, with their folder; the next
edit starts a new list (and, on disk, a new folder).

It is the same at every door that closes the last tab: Ctrl-w (`close_schematic_window`),
File > `Close schematic` and a typed `xschem exit`, the tab menu's `Close tab` (`tab_ctx_cmd`);
from inside a block (the questions about the block and the bench come first, as before);
and, with the tabbed interface off, the close of the only window when it leaves an empty
sheet (probes `probe/block-mine.txt`, `probe/doors-gui.txt` line S2). The cause was one: `clear_schematic()` empties the sheet and keeps the undo list,
and the close called nothing else. The close now calls `last_sheet_given_up()` right after
it, which runs the undo engine's own delete (both engines: the steps kept on disk, the
steps kept in memory).

## What did not change

- A tab that is not the last, and a window that is not the last: they are closed as
  before, and the tab that stays keeps its own undo list (row G2).
- An edit made in the empty window afterwards is taken back by `u` and put back by Shift-u
  as ever, and no further `u` reaches the closed sheet (row G1).
- The question at the close, what `No` and `Yes` do with the file and with the autosave
  file.

## Limits

- **File > `Clear Schematic` (Ctrl+N) and `Clear Symbol` keep the undo list, as before**:
  they end in the same `clear_schematic()` through the command `xschem clear`, and `u`
  after them still brings the sheet that was there back under the new name (measured:
  `probe/doors-gui.txt`, line S1). Not changed here: the card names the close of the last
  tab, and `xschem clear` is the command the suites of this tree use between their rows
  (see Open 1).
- A sheet closed with `No` cannot be brought back by a key any more. The file as it was
  saved is opened again with File > `Open`; the edits answered `No` are gone, as the
  question said.

## Rows

`tests/headless/test_last_tab_close_empties_undo_2002.tcl`, registered in both lists of
`tests/run_regression.tcl`. Every group runs twice, on the undo kept on disk and on the
undo kept in memory.

- U1 (Ctrl-w's road, `No`), U1b (the step files on disk), U2 (`Yes`: saved, closed),
  U3 (`xschem exit force`), U4 (the tab menu's `Close tab`; a display): after each, `u` until
  nothing changes and Shift-u until nothing changes leave the empty sheet as it is. Red on
  the code before this issue.
- G1: two wires drawn in the empty window: `u` takes back those two steps and no more,
  Shift-u puts both back. Red on the code before this issue (five presses of `u` changed
  something, the last three walking the closed bench).
- G2 (guard): a tab that is not the last is closed, and the tab that stays walks its own
  three steps.

## Open

1. File > `Clear Schematic` / `Clear Symbol` (`xschem clear`): the same key brings the sheet
   that was replaced back under the new sheet's name. Whether those two entries empty the
   undo list too is the user's to say; it was left because the card names the close, and
   because the command is used by the tree's suites between rows.
2. A way to get a tab closed by mistake back (a "reopen closed tab") does not exist for
   the last tab's edits; File > `Open` and the recent files reopen the saved file.
