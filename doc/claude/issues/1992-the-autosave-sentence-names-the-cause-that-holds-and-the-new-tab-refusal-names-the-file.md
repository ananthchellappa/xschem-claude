# 1992 — The autosave sentence names the cause that holds, and the refusal of a new tab names the file that cannot be written

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item A of the ninth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`sentence-for-a-read-only-autosave-file-names-a-full-disk-or-a-folder-that-takes-no-file`,
option `repair`, found while the look steps were rehearsed;
`read-only-autosave-file-blamed-on-another-session-at-new-tab`, option `words`, found at the
last reading of issue 1982). The receipt is `doc/claude/left_1915_batch/receipts/R9-A-fix.md`;
the probes and logs are in `/home/analog/gbs15/R9/A/` (the user's form: `reh/`). A second
reader read it (`/home/analog/gbs15/driver/verify9_A.md`) and a repair pass followed the
driver's rulings (`/home/analog/gbs15/R9/rulings9_A.md`). This file describes the last state.

## What a user did and saw

**The sentence gave two causes, and neither held.** With the autosave file of an edited sheet
made read-only (`chmod a-w <cell>~.sch`) in a folder that takes files, the next edit said in the
Command window `... the autosave file of this edit could not be written in <folder> (the disk is
full, or the folder takes no file) ...`. It was the file itself that could not be written. The
sentence said the same two causes whatever had happened.

**A refusal blamed a session that is not there.** The same state, a block selected, and the
Descend form's `New tab` (or File > `Open selected schematic in new window`): the way down was
refused, and the status line of the window read `Not going down: save the other session and
Reload here, or close it and Save here.` No other xschem session was there: the file was this
session's own. (A tab opened beside the sheet takes the sheet's edits from the autosave file and
writes it; with the file read-only that write failed, the file was then not the new tab's own,
and a file that is not the window's own was always taken for another session's.)

## What it does now

**The sentence names the cause that was measured.** The editor notes why the write failed at
the call that failed, and the sentence is worded from that. As the product says it:

- the autosave file is there and read-only:
  `'tb_bandgap.sch': the autosave file of this edit could not be written: tb_bandgap~.sch in
  <folder> is read-only. This edit and the ones after it are in the window only, and a crash
  would lose them. To keep them: File > Save (the save removes that file, and the next edit
  makes a new one); or make that file writable, and the next edit writes it.`
  Status line: `Autosave file is read-only: File > Save.`
  Where the folder takes no file either, the save cannot take the file away, and the words in
  the parenthesis are not said: `To keep them: File > Save; or make that file writable, and the
  next edit writes it.`
- a symbolic link stands under the autosave file's name (issue 1990):
  `'tb.sch': the autosave file of this edit could not be written: a symbolic link stands under
  its name (tb~.sch in <folder>), and nothing is written through a link. ... To keep them: File
  > Save (the save removes the link, and the next edit makes a new autosave file); or remove
  that link, and the next edit writes the file.`
  Status line: `Autosave file not written, a link stands under its name: File > Save.`
- a folder stands under the autosave file's name:
  `'tb.sch': the autosave file of this edit could not be written: a folder stands under its
  name (tb~.sch in <folder>). ... To keep them: File > Save; or remove that folder, and the
  next edit writes the file.`
  Status line: `Autosave file not written, a folder stands under its name: File > Save.`
  A save cannot take a folder away; the sentence is said once for it, not again at the first
  edit after every save (it is said again when the sheet is opened anew).
- no space, or a quota (at the making of the hidden file, at the write, the flush or the close):
  `... could not be written in <folder>: the disk is full, or a quota stops the write. ... To
  keep them: File > Save, or File > Save as into a folder that has room.`
  Status line: `Autosave file not written: File > Save, or Save as into a folder with room.`
- the folder takes no new file, and there is no autosave file to write into:
  `... could not be written: the folder <folder> takes no new file (it is read-only). ... To
  keep them: File > Save, or File > Save as into another Library that can be written.`
  Status line: `Autosave file not written, folder read-only: File > Save, or Save as.`
- anything else, in the system's own words:
  `... could not be written in <folder> (the system says: File exists). ... To keep them: File >
  Save, or File > Save as into another Library.`
  Status line: `Autosave file not written: File > Save, or File > Save as.`

It is said once, at the first edit the file does not hold, as before (issue 1974).

**At the two doors the refusal names the file and File > Save.** With the sheet's autosave file
read-only, the Descend form's `New tab` and File > `Open selected schematic in new window` are
refused with the status line `Not going down: File > Save first (autosave file not writable).`
and, in the Command window, `Descend: not going down. 'tb_bandgap.sch' has unsaved edits and its
autosave file cannot be written (<folder>/tb_bandgap~.sch): File > Save first, or make that file
and its folder writable, then go down again. The way back up would lose the edits. The sheet is
as it was.` No tab is left, and the sheet, its `*`, its autosave file and the selected block are
as they were.

**Who holds the file decides the words of the way down.** For an autosave file that is there
and is not this window's own:
- the tab a door has just opened beside the sheet, with no edit of its own, when the file
  cannot be written and the window the door was pressed in holds it: the words above;
- another tab or window of this session holds the file with edits of its own (a second tab on
  the same bench that was edited too, the way down from it): refused with the status line `Not
  going down: save in the other tab and Reload here, or close it and Save here.` and, in the
  Command window, `Descend: not going down. 'tb.sch' has unsaved edits, and the autosave file
  beside it (tb~.sch) holds the edits of another tab or window of this session on the same
  sheet. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can
  keep the sheet: either save in the other tab and take its sheet here (File > Reload, which
  gives up this tab's edits), or close the other tab without saving and then File > Save here.
  A save here while the other tab is open removes that autosave file, and the other tab's
  edits are then in its window only. Nothing was changed.`
- no window of this session holds it: another session's file, refused in the words about
  another xschem session, as before.

**A walk of the product is not the way down.** The hierarchy traversal, SKY130 > `Create FET
.save file`, Simulation > Graphs > `Create device OP .save file`, ASE-L's netlist and the doors
into a new tab ask before they write the autosave file, and are refused beside another
session's file only (issue 1999). The three cases above are not asked of them: from a tab
beside a file that another tab of this session holds, a walk does what it did before this
issue. Its question writes nothing and says nothing, so the tab a door has opened is still
told about the file that cannot be written at its next way down.

**One failure, one cause.** The refusal of the way down takes the cause the write measured. On
a full disk it reads `Not going down: disk full. Free some space, or File > Save as into
another library.` and `Descend: not going down. 'tb.sch' has unsaved edits and its autosave
file cannot be written (<folder>/tb~.sch): the disk is full, or a quota stops the write. Free
some space there, or save the sheet in a folder that has room (File > Save as, and choose
another Library), then go down again. The way back up would lose the edits. The sheet is as it
was.` A link or a folder under the autosave file's name is named there too. A read-only file
and a folder that takes no file are worded as before.

**The ways out, followed in the user's form** (1920x1080, the start line, a copy of the
settings): after the sentence, File > Save saved the bench and removed the read-only file, and
the next edit had a new autosave file with nothing said. After the refusal, File > Save and then
`New tab` again opened the block in a second tab.

## Limits

- At both doors the box `Already open` comes first, as before, and the refusal after its OK.
  The Command window then shows two sentences: the autosave sentence (said for the write the
  new tab tried) and the refusal.
- The words about another tab are said whenever another window or tab of this session holds
  the file and this window's sheet has an edit of its own; the editor does not look at what
  the other tab's edits are.
- Of the two ways out the sentence about the other tab names, one was followed: a save in the
  second tab (the cell then holds that tab's sheet, the autosave file is gone, the first tab
  keeps its `*` with its edit in its window only, as the sentence says). File > Reload in the
  other tab and the close of the other tab were not followed by hand.
- The cause is the one the system gave at the first call that failed. A write that fails with
  no answer from the system is said without a cause.
- A read-only file that no window of this session holds is still refused in the words about
  another session.
- A walk that is tried in the tab a door has opened beside a read-only file is refused in the
  walk's own words (its write of that file fails). The tab then counts as one that tried to
  write an edit of its own: its next way down is refused in the words about the other tab,
  no longer in the words about the file.

## Open (the user's to decide)

1. **The words** of the sentences and of the short forms.
2. **File > Save is named first for a read-only autosave file.** The save writes the cell and
   removes that file. The other way out, making the file writable, is named second.
3. **The autosave sentence at the doors** (Limits, first point) is said for the tab that is
   then taken down; in the window the user is back on the edit is in the file. It could be
   kept out of the Command window there.
4. **What a second tab is told.** The way down from a second tab that has an edit of its own
   is refused with the choice between the two tabs. The alternative: let it go down and leave
   the two tabs to write one autosave file in turn, as they do when the file can be written.

## Rows

`tests/headless/test_autosave_sentence_names_the_cause_1992.tcl`, registered on both arms. Rows
W: the sentence and the short form for the causes, the ways out followed for a read-only file
and for a folder that takes no file, the read-only file in a folder that takes no file, the
way down after an edit on a full disk, a folder under the autosave file's name said once. Rows
D: the two doors (the words, the window as it was), the ways out followed, a second tab with an
edit of its own (the file read-only; the autosave off), and the refusal that stays for another
session's file, writable and read-only. Rows J (the join with issue 1999): the walk's question
from a second tab with an edit of its own (it answers nothing, the file is the first tab's
byte for byte, the way down is still refused in the words about the other tab, a walk is
not refused), the same with the file read-only (the walk's own sentence), the tab a door
opened (the question writes and says nothing, the next way down names the file), and beside
another session's file, writable and read-only (the way down's sentence, nothing written). The link under the autosave file's name is in the
suite of issue 1990 (rows N).
