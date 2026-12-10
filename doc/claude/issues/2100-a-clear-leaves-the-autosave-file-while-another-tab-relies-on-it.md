# 2100 — A clear leaves the autosave file while another tab relies on it

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=4`

Item B of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`sheet-cleared-in-a-doors-tab-removes-the-autosave-file-the-first-tab-relies-on` (item E's
defect card E6 of the tenth round), answered `keep-file` by the user on 2026-12-09. The
receipt is `doc/claude/left_1915_batch/receipts/R11-B-fix.md`.

## What a designer did and saw

A device deleted on the bench in the first tab; the bench's block opened in a second tab by
File > `Open selected schematic in new window`; a second device deleted in the first tab,
which then went down into the block; the second tab went up to the bench (Edit > `Pop`); there
`xschem clear` typed in the Command window and `No` at `save file?`. The second tab showed
an empty `untitled.sch`, and no autosave file was left beside the cell. Ctrl-e in the first
tab: the bench came back as saved, both devices on it, no `*`, nothing said. The two edits
were gone. The same with `xschem clear force` (nothing is asked) and with File > `Clear
Schematic`. Measured on the code before the change (`/home/analog/gbs15/R11/B/logs/m1_o.log`).

The cause: a clear removes the autosave file this window wrote last
(`drop_owned_backup()`, `src/save.c`), and it was the one removal that did not ask whether
another tab or window still relies on the file.

## What it does now

A clear leaves the autosave file while another open window or tab relies on it
(`backup_claimed_elsewhere()`, the test every other removal by ownership makes) AND the tab
that is cleared is of that tab's own line of edits: it took its sheet from that file (the
tab a door opened beside the sheet, `xschem load_backup`, a way up into a level the two
share), or it is the tab the sheet was taken from (`xctx->backup_line_of`,
`backup_line_note()`, `src/save.c`). The tab that is cleared gives up its claim. The first
tab then comes up to the bench with both edits and its `*`, and goes on: its next edit is in the file with the two before, and its
way down and back up keeps all three. Driven for `xschem clear` (`No`), `xschem clear force`
and File > `Clear Schematic` (`No`).

In the cleared tab `u` brings nothing back: every clear empties the undo list (issue 2031,
a kept choice). The saved cell is not touched.

A tab that opened the bench AGAIN FROM ITS OWN FILE is of another line of edits: what it
writes into the autosave file is its own sheet, and its clear removes that file, as before
this issue and as its close does: the clear of such a tab does not leave a file that holds
only the sheet that was thrown away. The record goes when the tab reads the cell from its own file again
(File > `Reload`, File > `Open`: `backup_line_read()` in `load_schematic()`).

## Limits

- With NO other tab or window on the sheet the file goes with the clear, as before (issue
  1980).
- `Yes` at the clear's `save file?` is a save: it writes the bench from the tab that is
  cleared and removes the autosave file, as every save does; the first tab comes up to that
  cell.
- A tab relies on the file as issue 2040 says it: a tab whose record says that the file
  holds ANOTHER tab's sheet does not, and a clear then removes the file as a close of that
  tab does (issue 2040, Open 2, which stays the user's).
- A file that stays for another tab is that tab's to save, drop or keep; when that tab ends
  without either, the next open of the sheet offers it, as after a crash.
- A clear typed inside a block's tab still asks about the bench above that the tab only
  carries (issue 2029's question; issue 2077's rule is a close's). `No` there leaves the
  file, before and after this change.
- ONE LINE OF EDITS, AN EDIT THROWN AWAY: when the tab that is cleared is of the first tab's
  line and held an edit of its own, the file stays with that edit in it, and the first tab
  comes up with its own edits AND the one that was thrown away, and is told so (`... comes
  back with the edits that another tab or window of this xschem has made to it ...`). That
  is what the close of such a tab does since issue 2040 (its Open 3, side (a), the user's to
  turn); the clear follows the close.
- THREE TABS, one of them from the cell's own file: the first tab went down with its edits,
  a second tab took the sheet from the file, and a THIRD tab opened the bench again (the
  saved cell) and edits it. That edit's autosave write replaces the file that held the
  first tab's edits, with or without any clear, before and after this issue: the first tab
  then comes up with the third tab's sheet and is told that the sheet comes back with
  another tab's edits; its own edits are in the second tab's window only (issue 2040's
  ground; the box `Already open` says that two tabs on one sheet do not keep their edits
  apart). When that third tab is then cleared its file goes with the clear, and the first
  tab comes up to the cell AS SAVED, with NO sentence in the status line or the Command
  window, as before this issue (not to the sheet that was thrown away). The first tab's
  edits left the file at the third tab's EDIT, before the clear; the second tab's window
  still shows them. Where the tab that edits and is cleared is the one that had taken them
  (the door's tab after File > `Reload`), no other tab shows them: they are then in no
  window and no file.
- File > `Open selected schematic in new window` leaves no line in the session log that
  makes the tab (issue 2077's Limits; older), so a replay of the log of these roads stops
  at that door and does not end as the session did.

## Open (the user's to decide)

1. The question about a bench the tab only carries, at a clear typed inside a block's tab
   (Limits: a clear typed inside a block's tab): ask as now, or leave the bench out as
   Ctrl-w does (issue 2077).
2. One sentence at such a clear ("the autosave file of '<cell>' stays: another tab holds
   it") was not built: the clear says nothing about the file, as before.
3. An edit thrown away at the clear of a tab of the same line comes back in the first tab
   (Limits: ONE LINE OF EDITS). It follows issue 2040's Open 3: if side (b) is chosen there, the
   clear follows.
4. Three tabs (Limits, the point THREE TABS): a third tab that opens the bench again from
   its own file and edits it takes the first tab's edits out of the autosave file, and
   after its clear the first tab comes up as saved with nothing said. Older (the same
   before this issue). Leave it (the box `Already open` warns; issue 2040's five open
   questions all stay as they are: a tab of ANOTHER line is none of them, its Open 3 is
   about a tab of the SAME line), or keep the first tab's edits apart from a tab of another
   line.

## Suite

`tests/headless/test_clear_leaves_other_tabs_autosave_2100.tcl` (both arms). K1 to K3 the
card's road by its three doors, K1b to K3b the first tab goes on; N1, N1f no other tab; N2
the first tab still on the bench; N3 `Yes` at `save file?`. The line of edits: T3b a third
tab that took the sheet is cleared, then the second (the file stays); T3c a third tab from
the cell's own file edits and is cleared (its file goes); T3n the second tab cleared after
it; T2o two tabs from the cell's own file; T1e the cleared tab held an edit of its own; T1o
the tab the sheet was taken from is cleared; T4n a netlist in the tab that took a block's
sheet and in the first tab, then the clear (the file stays). Row `B2101-S6` of issue 2041's suite: the
clear under a second spelling of the bench's path. The tip-of-the-day question is
`clear-leaves-other-tabs-autosave-file`.
