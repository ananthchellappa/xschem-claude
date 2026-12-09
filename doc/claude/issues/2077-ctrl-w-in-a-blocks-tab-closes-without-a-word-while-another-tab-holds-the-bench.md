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

File > `Close schematic` and the tab menu's `Close` in the block's tab do the same: they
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

In every other case the close asks as before (Ctrl-w its `Ask Save`, the two menu entries
the engine's box):

- the tab went up to the bench (Ctrl-e) and came down again, with or without an edit there;
- the block itself was edited in the tab;
- the first tab is gone (closed with `No` for the bench): the block's tab asks about the
  bench, as before; so does each of two tabs that the door opened on the block when the
  first tab is gone (they do not stand for each other);
- a walk of the hierarchy is under way in some window.

When the bench was saved in the first tab meanwhile, nothing is unsaved and the block's tab
closes with nothing asked, as it always did.

**The cause.** The door gives the new tab the bench with its unsaved edits and goes down in
it, and the way down marks the bench as a sheet whose edits are in a file of this window. So
the close counted the bench as the tab's own unsaved work. The way down now also notes when
the sheet it leaves was taken from another tab's autosave file and never edited in this
window (`level_from_tab()`, `src/save.c`), and Ctrl-w's road asks first whether the tab holds
nothing but such sheets that another tab still holds (`close_without_a_word`,
`src/xschem.tcl`; `xschem backup carried_release`, `carried_levels_release()`,
`src/save.c`). When it does, the tab lets go of its record of them and closes; no file is
read, written or removed. The `exit` command without `closewindow` and without `force` (File >
`Close schematic`, the tab menu's `Close`) asks the same function before it looks for edits.

## Limits

- Ctrl-w, File > `Close schematic` and the tab menu's `Close`. File > `Quit Xschem` asks
  about the bench in each tab that holds it, as before, and a window's own close button is
  not changed by this issue.
- At the question about the bench that still comes (the tab went up to the bench and came
  down again) `No` closes the tab and leaves the first tab's edit and its autosave file, as
  before; `Yes` saves the bench from the block's tab as the first tab last autosaved it and
  removes that autosave file while the first tab still reads `*`, as before (the cell then
  holds those edits; an open card of the join's receipt, with Open 1 below).
- A tab that went up to the bench and came down again asks even when nothing was edited
  there: the editor does not compare the two tabs' sheets.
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
- With separate windows instead of tabs Ctrl-w in the block's window closes it the same way
  (row B8.window of `tests/headless/test_close_other_window_1720.tcl`); the window's own
  close button is not one of these doors.

## Open (the user's to decide)

1. A block's tab that went up to the bench and down again, with nothing edited there, asks
   about the bench (built: in doubt it asks). The alternative: it closes without a word
   while the other tab holds the bench, whatever the tab looked at.

## Rows

`tests/headless/test_block_tab_closes_without_a_word_2077.tcl`, registered on both arms. K1,
K3: the block's tab opened by each door, Ctrl-w: no question, the tab closed, the first tab
and the autosave file as they were. K2, K4: the first tab's next edit, its way down and back
up, and its own Ctrl-w, which asks. K5, K6 (a display): File > `Close schematic` (the File
menu's own command) and the tab menu's `Close` in the block's tab: no box. L1, L2 (a display, the action log open): the session's
log after a silent close by Ctrl-w and by File > `Close schematic`, replayed on the bench as
saved, ends on the bench at level 0 with the edit. Guards: G1 (the
tab went up and down; G1n: `No` there closes the tab and leaves the first tab's edit and its
autosave file), G2 (it edited the bench), G3 (the first tab closed first), G4 (two tabs on
the block, the first tab closed), G5 (the block edited: asked, Cancel leaves the tab; G5n:
ONE question, about the block, `No` drops the block's edit; G5y: `Yes` saves the block, and
the bench's file, the first tab's edit and its autosave file are as they were), G6 (the
bench saved meanwhile).
