# 2031 — File > Clear Schematic and File > Clear Symbol empty the undo list

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=1`

Item B of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`clear-schematic-keeps-the-undo-list-and-u-brings-the-cleared-sheet-back`, answered `empty` by
the user on 2026-12-08 (issue 2002, Limits and Open 1; issue 2008, Limits). The receipt is
`doc/claude/left_1915_batch/receipts/R10-B-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/B/`. Issues 2029 and 2030 are the same item's other two cards.

## What a designer did and saw

File > `Clear Schematic` (Ctrl+N in the stock keys) on a bench, `No` at `save file?`: the
window showed an empty `untitled.sch`. Then `u`: the bench was back in the window, with its
devices, under the title `untitled.sch*`. Steps made on the new sheet went on top of the old
list, and `u` pressed past them reached the cleared sheet. The same after File > `Clear
Symbol` and after `xschem clear force`. With the undo kept on disk the step files of the
cleared sheet stayed in the session's undo folder.

## What it does now

A clear gives the sheet up, and its undo list goes with it, as at the close of the last tab
(issue 2002). After File > `Clear Schematic`, its key, File > `Clear Symbol` and the command
behind them (`xschem clear`, also with `force`), `u` and Shift-u do nothing on the new sheet:
it stays empty and its title stays `untitled.sch` with no mark of an edit. The step files of
the cleared sheet are removed from the disk with their folder; the next edit starts a new
list.

- Both undo kinds (Options > `Undo buffer on Disk` ticked or not).
- `Cancel` at `save file?`, or at a question about a sheet above, clears nothing and the undo
  list is as it was: `u` takes the last edit back.
- An edit made on the new sheet is taken back by `u` and put back by Shift-u as ever, and no
  further `u` reaches the cleared sheet.
- Inside a block the clear takes the window to its top level, and the lists kept for the
  sheets above across the look (issue 2008) are emptied too, with their step files.

The cause was one: `clear_schematic()` emptied the sheet and kept the undo list. It now ends
with the call the close of the last tab makes after it (`last_sheet_given_up()`, actions.c),
which runs the undo engine's own delete.

## Limits

- A sheet cleared by mistake cannot be brought back by a key. Its file as it was saved is
  opened again with File > `Open`; edits answered `No` are gone, as the question said. Edits
  of a sheet ABOVE that a clear inside a block left are in that sheet's autosave file
  (issue 2029).
- A script's `xschem clear force` empties the list as well. The suites of this tree call it
  between their steps; the suites of this feature's family were run and none moved, and the
  whole regression is the batch driver's run.

## Open (the user's to decide)

1. A way to get a cleared sheet back (a "reopen what was cleared") does not exist; File >
   `Open` and the recent files reopen the saved file.

## Suite

`tests/headless/test_clear_empties_undo_2031.tcl` (both registration lists), every group on
the undo kept on disk and in memory: U1 to U3 (`xschem clear schematic`, `clear symbol`,
`clear force`), U1b (the step files), U4 and U4b (the File menu's entry; the key Ctrl-n, then
the keys `u` and Shift-u), U5 (inside a block, the bench's list put aside by the way down),
G1 (two wires on the new sheet walk as two steps), G2 (`Cancel` keeps the list), G3 (a sheet
loaded after a clear has its own list). A tip-of-the-day question
(`clear-schematic-undo-empty`, topic `New sheet`).
