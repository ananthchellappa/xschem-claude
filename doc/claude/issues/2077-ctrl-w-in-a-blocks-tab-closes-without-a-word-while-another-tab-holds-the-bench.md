# 2077 — Ctrl-w in a block's tab closes without a word while another tab still holds the bench

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=1`

Item T of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`ctrl-w-in-a-blocks-tab-asks-about-the-bench-another-tab-still-edits` (the look of the ninth
round, `/home/analog/gbs15/driver/look9_N.md`, finding F1), answered `silent` by the user on
2026-12-08: "The tab that holds the edit asks; the block's tab closes without a word". The
receipt is `doc/claude/left_1915_batch/receipts/R10-T-fix.md`.

## What a user did and saw

The bench edited, then one of its blocks opened in a second tab (File > `Open selected
schematic in new window`, or the Descend form's `New tab`; the box `Already open` comes
first, `OK`). The new tab shows the block, one level down. Ctrl-w in that tab asked

`Schematic "tb.sch" has unsaved changes.` / `Save changes before closing?`

about a sheet the tab does not show and the first tab is still editing. `Cancel` left both
tabs. `No` closed the tab and dropped nothing. `Yes` closed the tab and saved the bench as
the first tab had last autosaved it, while the first tab went on reading `*`. Measured on
the code before this change: one question, at both doors, on both arms
(`tests/headless/test_block_tab_closes_without_a_word_2077.tcl` against that build).

## What it does now

**The tab that holds the edit asks.** Ctrl-w in the block's tab closes it at once, with no
question and no box. The first tab is in front on the bench, with its `*` and its edits; the
bench's autosave file is untouched (its bytes and its time). The first tab goes on as
before: its next edit is in the autosave file, its way down and back up keeps its edits, and
Ctrl-w there (or File > `Quit Xschem`) asks about the bench.

File > `Close schematic` and the tab menu's `Close tab` in the block's tab do the same: they
asked `tb.sch: UNSAVED data: want to exit?` (OK / Cancel) about the bench, and now close the
tab with no box, under the same conditions.

**The session log.** A silent close writes the tab's way up into the session log before its
close line (`xschem go_back 0`, one line for each level the tab is down), as a close that asks
does when it walks the tab up. The tab itself is not walked. The log replayed (Tools > `Replay
action log...`) on the bench as saved then ends on the bench with the edit, as the session
did; without those lines it ended inside the block.

The tab closes without a word only when all of this holds:

- the sheet it shows has no unsaved edit;
- every sheet above it that holds unsaved edits was given to the tab by the door (taken from
  the other tab's autosave file, or copied from the tab the door was pressed in) and the tab
  never went up to it;
- another tab or window still holds each of those sheets with its edits: it shows the sheet
  with its `*`, or went down from it with the edits in the autosave file.

**The tab went up to the bench and came down again (the follow-up of this round's join; this
issue's Open 1, answered by the card's own rule).** With NOTHING edited on the bench while the
tab was up, Ctrl-w and the close button on a tab close it without a question too: the bench
stays with the first tab, with its `*` and its autosave file, and is asked about at that
tab's own close and at Quit. It used to ask, and `Yes` there wrote the bench from the block's
tab and removed the autosave file while the first tab still read `*`. The way up takes this
issue's mark off, so the rule could not be applied there; it is now applied where the close
asks: `carried_level()` (`src/save.c`) also leaves out a level whose mark of issue 2040 says
that it shares one line of edits with another tab (`sch_backup_tab[]` is 3) and that the
window came up to as a sheet it had only been given and left again with no edit
(`sch_backup_from_tab[]` is 2: `go_back()`, `src/actions.c`; `level_from_tab()`). With the
bench EDITED in the block's tab while it was up, the close asks about the bench, as before.
The two menu entries (File > `Close schematic`, the tab menu's `Close tab`) ask the engine's box
in that state, as before (read from `carried_levels_release()`, which still knows this
issue's own mark alone; not driven).

In every other case the close asks as before (Ctrl-w its `Ask Save`, the two menu entries
the engine's box):

- the tab went up to the bench (Ctrl-e), edited it there and came down again;
- the block itself was edited in the tab (the block is asked about, alone: Limits);
- the first tab edited the bench and went down into the block itself, and the door's tab then
  went up to that bench: the FIRST tab's close inside the block asks about the bench it
  edited (issue 2040's mark is put on its level from outside there; row G1c);
- the first tab is gone (closed with `No` for the bench): the block's tab asks about the
  bench, as before; so does each of two tabs that the door opened on the block when the
  first tab is gone (they do not stand for each other);
- a walk of the hierarchy is under way in some window.

When the bench was saved in the first tab meanwhile, nothing is unsaved and the block's tab
closes with nothing asked, as it always did: this holds for a block's tab that never went
up, and for one that went up and came down BEFORE that save. It does not hold when the save
comes while the block's tab is up on the bench (first Limit).

**The cause.** The door gives the new tab the bench with its unsaved edits and goes down in
it, and the way down marks the bench as a sheet whose edits are in a file of this window. So
the close counted the bench as the tab's own unsaved work. The way down now also notes when
the sheet it leaves was taken from another tab's autosave file and never edited in this
window (`level_from_tab()`, `src/save.c`), and Ctrl-w's road asks first whether the tab holds
nothing but such sheets that another tab still holds (`close_without_a_word`,
`src/xschem.tcl`; `xschem backup carried_release`, `carried_levels_release()`,
`src/save.c`). When it does, the tab lets go of its record of them and closes; no file is
read, written or removed. The `exit` command without `closewindow` and without `force` (File >
`Close schematic`, the tab menu's `Close tab`) asks the same function before it looks for edits.

## Limits

- **OPEN, HIGH, older than this issue (measured the same before the round): the first tab
  SAVES the bench while the block's tab is up on it.** The first tab deletes a device; File >
  `Open selected schematic in new window`; the block's tab goes up to the bench (Ctrl-e); the
  first tab deletes another device and saves (its autosave file is removed; the block's tab
  still shows the bench as it took it, with its `*`). Then (1) Ctrl-w in the block's tab,
  still on the bench, asks about the bench, and `Yes` writes the older bench over the first
  tab's saved edit; (2) or the block's tab goes down first: its way down writes the autosave
  file anew with that older bench, its Ctrl-w asks, and `Yes` does the same. Nothing says that
  the file was saved meanwhile, and the first tab reads clean. (3) With no save in the first
  tab, the way down of the block's tab alone puts the older bench in the autosave file while
  the first tab reads `*` (the first tab keeps its sheet, and its next edit or way down writes
  the file again). Not cured: leaving out the write at that way down was tried and takes away
  (2) and (3), but not (1), and it brings an edit that the first tab answered `No` back into
  the block's tab with nothing said. The first open card of
  `doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md`.
  SINCE ISSUE 2096 THE SAVE ITSELF ASKS on (1) and (2), at any pace: `Yes` at the question
  about the bench is followed by `Another tab or window of this xschem has saved 'tb.sch'
  since this tab read it.` / `Save this tab's sheet over it?`; `No` writes nothing and the tab
  stays. (3) is issue 2097.
- Ctrl-w, File > `Close schematic` and the tab menu's `Close tab`. File > `Quit Xschem` asks
  about the bench in each tab that holds it, as before, and a window's own close button is
  not changed by this issue.
- At the question about the bench that still comes (the tab went up, EDITED the bench and
  came down) `Cancel` leaves the tab and `No` closes it; both leave the first tab its `*`,
  its own sheet and an autosave file (row G2n). After `No` that file still holds the bench
  of the block's tab, WITH the edit that was answered `No`, while the first tab shows its own
  sheet; the first tab's next edit or way down writes it again. `Yes` saves the bench as the
  block's tab has it, with that tab's own edit, and removes the autosave file while the first
  tab still reads `*`; the first tab's own `Yes` afterwards writes its sheet over that saved
  edit with no word (an open card of the receipt). Since issue 2096 that save asks first.
- A tab that went up to the bench and came down again with nothing edited there closes
  without a word through Ctrl-w and the close button on a tab only; File > `Close
  schematic` and the tab menu's `Close tab` ask the engine's box there, as before.
- With the block edited in its tab the close asks about the block alone (the join of this
  round with issue 2050, rows G5n and G5y): Ctrl-w and the close button on a tab left the
  bench in their questions, and `Yes` there wrote the bench from the block's tab and removed
  the autosave file the first tab relies on. The bench is left out for each sheet above that
  the tab took from another tab, never edited, and that the other tab still holds with its
  edits (`hierarchy_level_carried`, `src/xschem.tcl`; `carried_level()`, `src/save.c`), and
  the tab lets its record of it go before it walks up (`xschem backup carried_release
  above`: no file is touched). File > `Quit Xschem` and the doors that put another sheet in
  the window (File > `Open`, File > `Clear Schematic`) ask about the bench there as before.
- Two tabs are told to hold one sheet by the path as it is spelled. The same bench under two
  spellings of its path: asked, as before.
- With the autosave off the door gives the new tab the bench as saved, and nothing was ever
  asked there. Not driven.
- The making of the door's tab is not in the session log (older): a replay of the log goes
  down in the tab it runs in, and comes back up there.
  **Repaired in the twelfth round (2026-12-11) as issue 2171**: the door writes the line
  that makes its tab.
- With separate windows instead of tabs Ctrl-w in the block's window closes it the same way
  (row B8.window of `tests/headless/test_close_other_window_1720.tcl`); the window's own
  close button is not one of these doors.

## Open (the user's to decide)

1. ANSWERED at the follow-up of the round's join (9 December), by this issue's own rule: a
   block's tab that went up to the bench and down again, with nothing edited there, closes
   without a word while the other tab holds the bench (it asked, and its `Yes` removed the
   first tab's autosave file while that tab still read `*`). The other way, not built: the
   question stays and its `Yes` leaves the autosave file while another tab holds the sheet.
   A confirm card of `doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md`.

## Rows

`tests/headless/test_block_tab_closes_without_a_word_2077.tcl`, registered on both arms. K1,
K3: the block's tab opened by each door, Ctrl-w: no question, the tab closed, the first tab
and the autosave file as they were. K2, K4: the first tab's next edit, its way down and back
up, and its own Ctrl-w, which asks. K5, K6 (a display): File > `Close schematic` (the File
menu's own command) and the tab menu's `Close tab` in the block's tab: no box. L1, L2 (a display, the action log open): the session's
log after a silent close by Ctrl-w and by File > `Close schematic`, replayed on the bench as
saved, ends on the bench at level 0 with the edit. The tab that went up and down with
nothing edited (the follow-up of the join): G1 (no question, the tab closed), G1n (`No`
armed: nothing asked, the first tab's edit and its autosave file stay), G1s (`Yes` armed:
nothing asked, written or removed; the first tab's own Ctrl-w asks about the bench). Guards:
G2 (it edited the bench: asked; G2n: `Cancel` and `No` there leave the first tab its `*` and
an autosave file), G1c (the first tab edited the bench and went down itself, the door's tab
went up: the first tab's close asks), G3 (the first tab closed first), G4 (two tabs on
the block, the first tab closed), G5 (the block edited: asked, Cancel leaves the tab; G5n:
ONE question, about the block, `No` drops the block's edit; G5y: `Yes` saves the block, and
the bench's file, the first tab's edit and its autosave file are as they were), G6 (the
bench saved meanwhile).
