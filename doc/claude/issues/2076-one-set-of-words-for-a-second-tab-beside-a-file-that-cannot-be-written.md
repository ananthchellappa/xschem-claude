# 2076 — A tab beside another tab's autosave file that cannot be written is told one set of words

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=1`

Item T of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`second-tab-two-corners-where-the-words-about-the-other-tab-are-not-the-ones-said` (issue
1992, Limits and Open 4), answered `same` by the user on 2026-12-08. The receipt is
`doc/claude/left_1915_batch/receipts/R10-T-fix.md`.

## What a user did and saw

The way down has three sets of words for an autosave file that is there and is not the
window's own: about the file (it cannot be written, and `File > Save first`), about another
tab of this session (`save in the other tab and Reload here, or close it and Save here`),
and about another xschem session. Two corners said the wrong set, both with the first tab's
autosave file read-only; measured on the code before this change
(`tests/headless/test_one_set_of_words_second_tab_2076.tcl` against that build):

1. A tab that was opened beside the bench and holds the first tab's edits and none of its
   own. Its way down is refused in the words about the file. When a walk of the editor (the
   hierarchy traversal) was tried in it first, the walk was refused in its own words, and
   after that the way down spoke of the other tab: `Not going down: save in the other tab
   and Reload here, or close it and Save here.` Nothing had been edited in between. The same
   happened when the way down was simply pressed a second time in that tab: its own first
   try had taken the mark off.
2. A second tab on the same bench that holds an edit of its own. Its way down speaks of the
   other tab. File > `Open selected schematic in new window` and the Descend form's `New
   tab` from that tab were refused with `Not going down: File > Save first (autosave file
   not writable).` A save in the second tab removes the autosave file that holds the first
   tab's edits.

Each of these was a refusal; the sheets were as they were.

## What it does now

**One state, one set of words.**

1. The tab that holds no edit of its own is told about the file before and after a walk,
   and at every press of the way down:
   `Not going down: File > Save first (autosave file not writable).` Only an edit made in
   that tab, or a write of the file that worked, makes it a tab with edits of its own.
2. From a second tab with an edit of its own the two doors say what the way down from that
   tab says, in the status line:

   `Not going down: save in the other tab and Reload here, or close it and Save here.`

   and in the Command window (it begins `Open in new window:` at the File menu's door and
   `Descend:` at the Descend form's doors and at the key):

   `Descend: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it
   (tb~.sch) holds the edits of another tab or window of this session on the same sheet. Two
   tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep
   the sheet: either save in the other tab and take its sheet here (File > Reload, which
   gives up this tab's edits), or close the other tab without saving and then File > Save
   here. A save here while the other tab is open removes that autosave file, and the other
   tab's edits are then in its window only. Nothing was changed.`

   The refusal comes before the box `Already open` (issue 2075): nothing is asked, no tab is
   made, and the file is as it was.

**The cause.** (1) The mark that says where a tab's edits came from (`backup_carried`) was
taken off at the start of every write of the autosave file, before the write knew whether it
could be made; the walk's write failed and the mark was gone. A write of a moment that
leaves the sheet (`write_backup_leaving()`, `src/save.c`: a walk, the way down, `xschem
backup write`) now puts the mark back when it did not write; an edit still takes it off.
(2) The doors made a third tab that took the sheet from the first tab's file, and that tab's
own way down was refused in the words for a tab with no edit of its own. The doors now ask
for the window they are pressed in, before anything is made (`newwin_refused_first`,
`src/xschem.tcl`; `door_unwritable_check()`, `src/save.c`).

## Limits

- **A second tab that a hand makes with the door itself** (cured at the join of this round
  with issue 2040; rows F1 to F4). The bench edited; File > `Open selected schematic in new
  window`, `OK`; Edit > `Pop` in the new tab (it shows the bench with the first tab's edit);
  the autosave file made read-only; an edit of its own there. The way down, File > `Open
  selected schematic in new window` and the Descend form's `New tab` said `Not going down:
  File > Save first (autosave file not writable).`, and that save removes the autosave file
  the first tab relies on. They now say the words about the other tab (`Not going down: save
  in the other tab and Reload here, or close it and Save here.`), and so does the first tab
  when it is edited again beside it: `carry_check()` (`src/save.c`) asks, for a file this
  tab names as its own, whether another tab relies on the file (`backup_claimed_elsewhere()`,
  issue 2040's test) and holds the sheet with edits of its own
  (`sheet_edits_held_elsewhere()`, issue 2077's test). What stays: both tests must say yes,
  and the second compares the sheets' paths as they are spelled, so the same bench under two
  spellings is still told `File > Save first`; a full disk, a link and a folder under the
  autosave file's name keep their own words; and File > Save pressed by hand in a second tab
  removes the shared autosave file as it always did (the sentence says so).
- The state of corner 1 (a tab that holds the first tab's edits and none of its own, beside a
  file that cannot be written) is no longer made by the door when the file is read-only at
  that moment (issue 2075 refuses first); the rows make it with the typed commands such a
  door runs (`xschem new_schematic create`, `xschem load_backup`), as the card drove it.
- A walk whose write was not tried (the autosave off) leaves the mark as well.
- The door from a second tab speaks of the other tab only where the file cannot be written.
  Where it can, this item leaves the door as it was (the second tab's sheet is written into
  the file the two tabs share and the block opens); issue 2040 of this round changes that
  door.
- With a device that is no block selected (a resistor), File > `Open selected schematic in new
  window` says the way down's refusal with the other door's first word (`Descend: not going
  down. 'R1' is not a block: ...`): it comes from the test that says a way down is sure to be
  refused, older than this issue, and is not one of the refusals about the autosave file.
- The sentence an EDIT in the second tab says when its autosave cannot be written still
  names `File > Save` first (issue 1992's sentence): not one of the card's two corners.

## Open (the user's to decide)

1. The sentence of an edit in a second tab beside the first tab's read-only autosave file
   names `File > Save`, which removes that file (Limits, fourth point). It could speak of
   the other tab as the way down does. (Built as issue 2099.)
   When that other tab is down in a block, the edit's sentence says to go up there first
   (issue 2099); the way down's own sentence does not.

## Rows

`tests/headless/test_one_set_of_words_second_tab_2076.tcl`, registered on both arms. C1: the
tab a door opened, a walk, then the way down; C1b: the way down pressed again. C3, C4: the two doors from a second tab with an
edit of its own (the File menu's own command; the Descend form's door), each with its first
words. Guards: G1 (an edit
of its own in the first kind of tab: the way down speaks of the other tab), C2 (the file made
writable: a walk, then the way down goes), G2 (the way down from the second tab says the
same words as its doors). The join with issue 2040, rows F: the tab the door made, gone up
with Edit > `Pop`, the file read-only, an edit of its own: the way down (F1), the File menu's
own command and the Descend form's door, each with its first words (F2, F3), and the first
tab edited again beside it (F4).
