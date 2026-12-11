# 2099 — The sentence of an edit beside another tab's autosave file speaks of the other tab

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=4`

Item B of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`edit-in-a-second-tab-beside-the-first-tabs-read-only-autosave-file-is-told-file-save-which-removes-that-file`
(issue 2076, Limits, fourth point, and Open 1; item T's defect card T9), answered `other-tab`
by the user on 2026-12-09. The receipt is `doc/claude/left_1915_batch/receipts/R11-B-fix.md`.

## What a designer did and saw

Two tabs of one xschem on one bench: a device deleted in the first tab; the bench's block
opened in a second tab by File > `Open selected schematic in new window`; the way up there
(Edit > `Pop`: the second tab shows the bench with the first tab's edit); the bench's autosave file made
read-only; a device deleted in the second tab. The Command window read

`'tb.sch': the autosave file of this edit could not be written: tb~.sch in <folder> is read-only. This edit and the ones after it are in the window only, and a crash would lose them. To keep them: File > Save (the save removes that file, and the next edit makes a new one); or make that file writable, and the next edit writes it.`

and the status line `Autosave file is read-only: File > Save.` Following it, File > `Save`
in the second tab wrote the cell from that tab and removed the autosave file; the first tab
still read `tb.sch*`, and its edits were in its window only. The way down from the same tab
already spoke of the other tab (issue 2076). Measured on the code before the change
(`/home/analog/gbs15/R11/B/logs/m1_o.log`).

## What it does now

Where the autosave file holds the edits of another tab or window of this xschem on the same
sheet, the sentence of the edit names the two ways the way down names there, in the way
down's own words, and not File > Save:

`'tb.sch': the autosave file of this edit could not be written: tb~.sch in <folder> is read-only. This edit and the ones after it are in the window only, and a crash would lose them. That file holds the edits of another tab or window of this session on the same sheet. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either save in the other tab and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. A save here while the other tab is open removes that autosave file, and the other tab's edits are then in its window only.`

The status line reads `Autosave file is read-only: save in the other tab and Reload here, or
close it and Save here.` The edit itself is made, as before: no edit is stopped for its
autosave file.

"Another tab's" is asked as the way down asks it (`autosave_file_is_another_tabs()`,
`src/save.c`): the file is this tab's by its name while another tab or window relies on it
and holds the sheet with edits of its own; or the file is not this tab's and another tab or
window holds it. So it is said in the card's state and also in a second tab that opened the
bench itself and edits it beside the first tab's file. With separate windows instead of
tabs the sentence is the same.

WHEN THE OTHER TAB IS DOWN IN A BLOCK below this sheet (no other tab shows the sheet with
edits), a save in that tab would save the block, and the Reload the sentence names next
would drop this tab's edit while the other tab's edits are not in the cell. The whole
sentence then begins its first way with the way up there:

`... only one of them can keep the sheet: either go up to this sheet in the other tab (it is down in a block, and a save there now saves the block), save it there and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. A save here while the other tab is open removes that autosave file, and the other tab's edits are then in its window only.`

The short form in the status line is the same in both states. Followed as it says (the
other tab goes up, File > Save there, File > Reload here), the cell holds the other tab's
edit and both tabs show it; this tab's own edit is given up by the Reload, as the words
say (the second way keeps both).

Both ways were followed after the sentence: File > Save in the first tab, then File >
Reload in the second (the cell holds the first tab's edit, the second tab shows that cell);
and the first tab closed with `No`, then File > Save in the second (the cell holds the
second tab's sheet). Neither leaves an edit in a window alone, and no autosave file is left.

The words are in `autosave_failed_tab_way`, `autosave_failed_words` and
`autosave_failed_short` (`src/xschem.tcl`).

## Limits

- With NO other tab on the sheet the sentence is as it was and names `File > Save`.
- A full disk, a link and a folder under the autosave file's name keep their own ways out
  beside another tab too, as at the way down; where the file is not this tab's, the way
  down speaks of the other tab for a link as well and the edit's sentence does not.
- A tab that takes the bench itself from the file (`xschem load_backup`, a door that opens
  the sheet in a new tab: `load_backup_as()`) and holds no edit of its own is told the file
  and `File > Save` when it takes the sheet, as before, and as the way down from it says
  (issue 1992). The tab of the card's own door (the block opened in a new tab, then Edit >
  `Pop`) with the file read-only before the `Pop` is told the OTHER-TAB words when it takes
  the sheet, as its way down says them. In both, the tab's first own edit says nothing new:
  the sentence is said once while the sheet is ahead of its file.
- The way down's own sentence (issue 2076) does not say to go up in the other tab first
  when that tab is down in a block: only the edit's sentence does.
- In a narrow window the short form is cut at its end in the status line; the whole
  sentence is in the Command window.
- THE OTHER TAB TOOK THE SHEET, MADE NO EDIT AND WENT DOWN AGAIN (the tab a door made came
  up to the bench with Edit > `Pop` and went down into the block again), and the edit that
  fails is in the first tab: every edit is then THIS tab's. The way down from this tab
  speaks of the other tab in that state, before and after this issue (issues 2076 and 2077:
  a tab that left the sheet after a way up counts as holding it), so the edit's sentence
  does too, in the words for a tab that is down in a block: one state, one set of words.
  Its first line (`That file holds the edits of another tab`) is not so there, and its
  first way gives up this tab's last edit; the SECOND way (close the other tab without
  saving, then File > `Save` here) keeps both edits in the cell. Before this issue the
  edit's sentence named `File > Save.` there, which kept both in one press.
- File > `Open selected schematic in new window` leaves no line in the session log that
  makes the tab (issue 2077's Limits; older), so a replay of the log of these roads stops
  at that door and does not end as the session did.
- Where the cell's own file cannot be written (a read-only library) the two ways still end
  with `File > Save here`; the way down names File > Save as there.
- With the autosave off no sentence is said at an edit, as before.

## Open (the user's to decide)

1. The first own edit of a tab that took the sheet with no edit of its own (Limits, third
   point): say the tab's words once more there, or leave it (the way down from it speaks of
   the other tab from then on).
2. The save named beside a cell that cannot be written (Limits: a read-only library): hand the way
   down's own save words to the edit's sentence, or leave it.
3. The short form keeps the cause in front (`Autosave file is read-only:`) and then the way
   down's two ways. The other way: the way down's short form alone.
4. The short form stays in the status line after the way it names has been done (the other
   tab closed, File > Save here; or the save there and the Reload here), and after the next
   edit, whose autosave file is written; so did `Autosave file is read-only: File > Save.`
   before, with one tab too. Take such a line down when its cause is gone, or leave it
   (one class with issue 2103's Open 3; older).
   (2026-12-11: answered `take-down` and built: issue 2174. The line comes down at the save
   that works and at the next write of the autosave file that works.)

## Suite

`tests/headless/test_edit_beside_other_tabs_file_2099.tcl` (both arms). A1 the card's road;
A2 the way down pressed next says the same two ways, word for word; A3 `u`; A4, A5 the two
ways followed; B1 a second tab that opened the bench itself; B2 the tab a door gave the
sheet; C1 no other tab; C2 the words by their causes; C3 the procs as they were called
before; D1 the other tab down in a block (the whole sentence, the short form, the way
down's sentence as it was); D2 the first way followed as those words say; D3 the other
tab took the sheet, made no edit and went down again, the edit in the first tab (the words
as built, the way down's words, the second way followed: both edits kept). Row `B2101-S7`
of issue 2041's suite: the sentence under a second spelling of the bench's path. The tip-of-the-day question is `edit-beside-other-tabs-autosave-file`.
