# 2041 — One bench under two spellings of its path is one file: whose an autosave file is, is asked of the file itself

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=2`

Item E of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`second-tab-through-a-linked-folder-quit-asks-and-yes-yes-writes-over-its-save`, answered by
the user on 2026-12-08 with `one-file` ("Tell the two spellings as one file, by the file
itself and not by its path, so that nothing is asked there, as with one spelling"). Receipt:
`doc/claude/left_1915_batch/receipts/R10-E-fix.md`. First written down in issue 1999 (Limits
and Open 7).

## What a designer did and saw

One xschem. The bench is edited in the first tab (a device deleted) and left for its block.
The same bench is opened in a second tab through a LINKED folder (a symbolic link to its
library: another spelling of the same file); another device is deleted there, and File >
`Save`. Measured on a display on the code before this change:

- From inside its block the first tab counted its bench, File > `Quit Xschem` asked about it,
  and its way up said `... is gone, and this xschem did not remove it: most likely another
  xschem session that has this cell open has saved it or closed it`. This xschem had removed
  it: the save in the second tab did.
- With the second tab's edit NOT saved, the first tab's way up blamed `another xschem session
  that is editing this cell`, and the next way down was refused in the words about another
  session.
- In the second tab the bench's autosave file, which held the first tab's unsaved edit, was
  not known as a file a tab of this xschem holds (`xschem backup mine` read 0), so the offer
  `Recover unsaved changes?` was made for it there; its `No` removes the file.

With ONE spelling of the path none of that happened. Why: where one tab asks about the
autosave file of another, the two paths were compared as they are spelled.

## What it does now

The question is asked of the file itself (`backup_same_file()`): the same spelling; or both
paths are there and are one file (device and inode, links followed); or neither is there (not
written yet, or removed a moment ago) and they are the same name in one folder. It is asked
at every place where a window or tab of this xschem asks about the file of another:
`backup_note_identity()`, `level_backup_removed_here()` and `backup_claimed_elsewhere()` (the
three issue 1999 named), `backup_held_by_a_window()` and `backup_disown_unheld()` (the same
comparison, at the offer of an earlier session's file), and issue 2040's own
`level_backup_taken()`.

So the bench opened through the link does what the bench opened by its own path does:

- The second tab saved it: the first tab is told that a tab of this xschem removed the file
  (issue 2040's sentence: `... is gone: another tab or window of this xschem has removed it,
  by a save there or when its own edits were thrown away. ...`), shows its own
  bench, and is asked about that bench at Quit from inside its block. Every answer is the
  one a single spelling gives.
- The second tab edited it and did not save: the first tab's way up speaks of another tab,
  and its next way down is refused in the words about the other tab.
- The offer `Recover unsaved changes?` is not made in the second tab for the file the first
  tab holds.
- A file that is not there yet: saved through the link (the file gone), then edited again
  there (the file made anew): the first tab is told that a tab wrote it.

## Limits

- "NOTHING IS ASKED THERE, AS WITH ONE SPELLING" DOES NOT HOLD ANY MORE, FOR EITHER SPELLING.
  The card was written while a save in a second tab threw the first tab's edit of the bench
  away. Issue 2040, chosen the same day, keeps that edit; so from inside its block the first
  tab is asked about its bench at Quit, with one spelling and with two alike, and `Yes`
  followed by `Yes` at `Has been changed since opening. Save anyway?` writes the first tab's
  bench over what the second tab saved. The two spellings do the same; what they do is issue
  2040's (its Open 1).
  (Since issue 2096 a hand reads the question about the other tab's save there instead.)
- A path that ENDS in a link (a link to the cell itself, `lnk_tb.sch -> tb.sch`) is another
  cell name with another autosave file (`lnk_tb~.sch`): the two tabs do not meet in a file,
  and each tab's way up reads its own, with nothing said. A save through such a link is not
  looked at here.
- The box `Already open` at the second tab compares paths as before (the doors into a second
  tab are item T's of this round): through a linked folder it is not put up.
- Without `__unix__` the spelling alone is compared, as before.
- A cell reached through a mounted copy that is another device (two files with the same
  bytes) is two files.

## Open (the user's to decide)

1. What two tabs on one bench do at Quit is now the same for one spelling and for two, and it
   asks (issue 2040, Open 1). Say there if nothing should be asked.
2. The box `Already open` through a linked folder (Limits): not built here.

## Suite

`tests/headless/test_two_spellings_one_file_2041.tcl` (the display arm: two tabs need a
display).
