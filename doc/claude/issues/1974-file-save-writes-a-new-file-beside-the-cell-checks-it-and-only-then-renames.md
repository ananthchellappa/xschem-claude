# 1974 — File > Save writes a new file beside the cell, checks it, and only then puts it in the saved one's place

**STAMP:** `v1 claim=fixed tree=7d7b1da00 stamped=2026-12-08 fix=taken open=8`

Item S of the eighth round of the batch `doc/claude/left_1915_batch/`: the second half of the
card `full-disk-click-empties-the-sheet-and-save-writes-it`, answered `both` by the user on
2026-12-07 (the first half is issue 1973). Measured before it was built by the look
`/home/analog/gbs15/driver/look7_L2.md`, part 1. The receipt is
`doc/claude/left_1915_batch/receipts/R8-S-fix.md`; probes and logs are in `/home/analog/gbs15/R8/S/`.

## What a user did and saw

With the cell's folder on a full disk, an edit that makes the sheet one block longer, then
File > `Save`: the saved design was cut at the end of its last block, the title lost its `*`,
the autosave file was removed, and nothing was said. File > `Quit Xschem` then asked nothing,
and its `Yes` cut the file the same way. With a sheet that a full `/tmp` had emptied (issue
1973), File > `Save` wrote an empty sheet of 74 bytes over the design.

Measured again for this issue on the code before it, on a file system filled to the last block
(`/home/analog/gbs15/R8/S/ns.sh`): a cell of 3890 bytes, an edit, Save: the file on the disk is
4096 bytes with no device left in it, `modified=0`, no alert.

Why: `save_schematic()` opened the cell's file for writing, which empties it first; it checked
neither the write nor the close; and `set_modify(0)` and `remove_backup()` followed whatever
had happened.

## What it does now

- The sheet is written to a new, hidden file beside the cell (`.<cell>.sch.<process>.part`),
  flushed and closed; it takes the saved file's group and permission bits; and only a whole
  file is renamed over the saved one. Every save door goes through it: File > `Save`, Ctrl-s, the toolbar, the
  tab menu, Check and Save, Save as, the `Yes` of the questions at a close, at Quit and on the
  way back up, a symbol's save.
- A write that fails leaves the saved file byte for byte as it was, keeps the `*`, the autosave
  file and the sheet, removes the part file, and says so in an alert (and in the Command window):
  `'tb_bandgap.sch' was NOT saved: the new file could not be written in full. The disk of its folder (<folder>) is full, or a quota stops the write. The file on the disk is the one of the last good save. The unsaved edits are still in the window, and the title keeps its *.`
  `To keep them, free some space there and save again (File > Save), or save the sheet in a folder that has room: File > Save as, and choose another Library in the form.`
  For a sheet with no unsaved edit (a Save as of a clean sheet) the third sentence reads
  `The sheet in the window is as it was.` and the last begins `To save it,`. For a name that
  had no file (a Save as to a new cell) `No file was made.` stands in place of the sentence
  about the last good save, and the folders the Save as form made for the new cell are taken
  away again (issue 1975). With no display the same sentence goes to the terminal, on one line.
  Both ways were followed after the failure: Save again with room saves; Save as into a folder
  with room gives a whole copy and the window goes on under that name.
- The `Yes` of the question at Quit, at a close and on the way back up does not go on when the
  save failed (the way back up: issue 1975). The same at File > `New` and at an open in place:
  a `Yes` whose save did not happen stops there, as Cancel does (File > `New` used to clear the
  sheet and remove its autosave file right after the alert). That holds for a save that failed
  and for `No` at the question about an empty sheet (below). Check and Save of a symbol whose save failed says
  `Check and Save: symbol NOT saved` in the status line (it said `symbol saved` whatever
  happened).
- A question before an EMPTY sheet goes over a file that holds a design. Title
  `Save an empty sheet?`, buttons Yes and No, No is the default:
  `The sheet in this window is EMPTY, and 'tb_bandgap.sch' on the disk holds a design.`
  `Saving now writes the empty sheet over that file. If the sheet was emptied by mistake, answer No and press u (Edit > Undo).`
  `Write the empty sheet over the file?`
  No leaves the file as it was and the `*` in the title; `u` after it gave the design back in
  the trial. At a door that had asked `save file?` and was answered Yes (File > `New`, File >
  `Open` in place, Quit, the way back up), No at this question stops the door: the emptied sheet stays in its window, under its name, with its
  undo list and its autosave file, so that `u` brings the design back where the box says it
  (in the first cut File > `New` went on, and `u` then brought the design back into an
  untitled window). It is asked only with a display, only in a session a person drives (one
  started with `--pipe` saves as before) and only of a hand (a menu, a key, the toolbar, a
  command typed in the Command window); a file read as a script is not asked and gets the save
  it asked for, as before. A sheet whose file holds no object is not asked.
- A sentence at the first edit whose autosave file could not be written, in the Command window,
  with the short form `Autosave file not written: File > Save, or Save as into a folder with room.`
  in the status line:
  `'cell.sch': the autosave file of this edit could not be written in <folder> (the disk is full, or the folder takes no file). This edit and the ones after it are in the window only, and a crash would lose them. To keep them: File > Save, or File > Save as into a folder that has room.`
  It is said once, and again only after a write or a save has caught up.

## What is kept, measured

The rule (the driver's ruling on the second reading): the new save is never worse for the file
than the save before it. What a new file cannot keep goes in place, and a disk that is full
never goes in place. The second reader's table of file kinds (`kinds.tcl`) reads the same
after a save as on the code before this issue, kind by kind: mode, owner, group, number of
names, content.

- The permission bits of the saved file (0640 stays 0640), its owner, and its GROUP: the new
  file is given the saved file's group and its permission bits right after it is made, before
  anything is written to it (a file with a group other than the user's first one; a file in a
  folder with the set-group-id bit; a cell of mode 0600, whose new content is never readable
  under the part name with wider bits). For the time of the write the part file also has the
  owner's own read and write bits, whatever the saved file's are (a file with a second name
  and mode 0200 is saved as before); nothing is added for the group or for others, and the
  file that ends under the name has the saved file's exact bits.
- A linked cell file: the link stays a link, and the file it leads to is the one replaced (the
  part file is made beside that file).
- THE FILE ITSELF STAYS, and nothing is written into it before the new sheet is whole: a file
  with a second name (a hard link), a file that belongs to another user, a file whose group the
  user cannot give to a new file. The sheet goes to the part file like any other; only when it
  is whole are its bytes put into the old file. On a full disk it is the part file that fails:
  the saved file is byte for byte as it was, under every name it has.
- A new file that is whole and cannot take the file's place (a file that is a mount point of its
  own: the rename is refused): its bytes are put in place, and the save is made. No alert.
- Written IN PLACE through the name, as every save was before this issue, with the write
  checked: a file that is not a plain file, a link that leads nowhere, a name too long for a
  part name, and a folder that takes no new file (the system answered that the folder may not
  be written, that the file system is read-only, or that the name is too long). A write that
  fails there can still cut the file; the alert then says
  `The file on the disk may now be INCOMPLETE: do not close this window before the sheet is saved somewhere.`
  the `*` and the autosave file stay, and File > `Save` after it is not asked whether the file
  "has been changed since opening" (it was this window that changed it). A NEW file written in
  place and cut (a Save as to a name too long for a part name, on a full disk) is not left
  behind: the cut file is removed and the alert says `No file was made.` What is removed is
  the file the write made, never the name: a cell that is a symbolic link to a file that is not
  there keeps its link, and the cut file it led to goes.
- A disk so full that not even the NAME of a new file can be made (no inode left, an inode
  quota) is NOT such a folder: the save is refused with the alert of a failed write and the
  saved file is byte for byte as it was. (In the first cut this went in place and cut the
  file.) Any other answer of the system at that point is refused the same way and said in its
  own words: `Its folder (<folder>) did not take the new file: <the system's reason>.`
- A read-only file in a folder that can be written is refused with issue 1960's alert, as before
  (a rename would have replaced it).
- THE AUTOSAVE FILE follows the same two rules (it is written by `write_backup()`, on issue
  1958's road). A disk with no room for the name of its part file leaves the autosave file of
  the last good write byte for byte (it went in place and an edit cut that file); only a folder
  that takes no new file is written in place. An autosave file that is there and is NOT this
  window's (a session that crashed left it) is no longer emptied at the first edit: the sheet
  goes to the part file first, and its bytes are put into that file only when whole (it is
  never renamed over). In both cases the editor knows the sheet is ahead of the file: the
  sentence of a failed autosave is said and the way down is refused.
- The time of the file the editor remembers: a second save in a row is not asked whether the
  file changed since opening.
- The file format is untouched (`write_xschem_file()` is the same call).

## Limits

- A program that holds the old file open (a `tail -f`, an editor that watches the inode) keeps
  the old content: the saved file is a new file under the old name. Programs that open the file
  by name see the new one, and never a half-written one.
- A save that fails after it began drops the selection, as every save does.
- A part file left by a process that was killed is removed at the next good save of that cell;
  a part file of a process that lives is left alone.
- The question is not asked without a display, not of a script and not in a session started
  with `--pipe`: there the empty sheet is written as before.
- On Windows the save is made in place, with the write checked.
- An access list or an extended attribute of the saved file is not carried to a new file (not
  measured: this machine has no tool for either). A file with a second name, of another user or
  with a group the user cannot give keeps them, because that file itself stays.
- No `fsync`: after a power loss right after the rename, a file system that does not force a
  renamed file's data out can show an empty file (ext4 with its default options does force it).
  Before this issue the window for that was the whole write.
- Every save now needs room for a second copy of the sheet. On a disk with no room a save that
  fitted in place before (a sheet no larger than its file) is refused, said, with nothing lost.
  The same holds for Make schematic from symbol over a schematic that is there, and for the
  autosave file. It follows from the card's choice.
- A folder that takes no new file is still written in place; on a full disk that write can cut
  the file (said, `INCOMPLETE`).
- For the kinds whose file itself stays (a second name, another user's file, a group that
  cannot be given, an autosave file that is not this window's) and for a new file that cannot
  take the file's place, the part file is removed before its bytes are written into the file.
  Another process that takes the freed room in that very moment leaves the file cut under every
  name it has. It is said (`INCOMPLETE`), with the `*` and the autosave file kept. Measured by
  the second reader with a process that takes every byte that comes free: one run of three.
- A part NAME that is already there as a symbolic link is written through: the open follows
  the link and empties what it leads to, and the rename puts the link under the cell's name.
  Nothing in the editor makes such a link; in a library folder that a group can write, another
  person can. Not changed (Open 8).

## Open (the user's to decide)

1. Whether a file of another user in a shared library should be replaced by a new file of the
   saver (changes the owner) instead of kept as that user's file (as built: the sheet goes to
   the part file first and its bytes into that file only when whole).
2. Whether the question should also be asked when the sheet is not empty but has lost most of
   its objects (not built: only a sheet with nothing on it asks).
3. Whether `xschem save` typed by a script should raise when the save failed (it answers
   nothing, as before; the `*` tells).
4. The alert of a failed write names the folder's disk or a quota; it cannot tell which.
5. Whether the sentence of a failed autosave should be a box (it is a line in the Command
   window and the status line; an edit is not stopped for it).
6. The question was not driven by me with the Tip of the day on or with the ASE-L window
   minimized (the second reader drove it so: it comes up above the Tip window).
7. `No` at `Save an empty sheet?` after `Yes` to `save file?` STOPS File > `New`, File > `Open`
   in place, Quit and the way back up (the driver's ruling on the second reading; driven by the
   second reader at each). The other reading: the door goes on without saving, as after `No`
   to `save file?`. (The way down into an embedded symbol cannot meet the question: an empty
   sheet has no instance to go down into. Close schematic and the window's close button offer
   no save.)
8. Whether the part file should be made so that a name planted as a symbolic link cannot be
   written through (Limits): an exclusive create that follows no link.

(Not open, for the record: a `Yes` at File > `New` or at an open in place whose save FAILED
stops the door. `No` to "Has been changed since opening. Save anyway?" goes on without saving,
as before. SINCE ISSUE 2096 (a ruling of 2026-12-09, taken on the user's behalf) that `No` stops
the door too: File > `Clear Schematic` and File > `Open` went on after it, and at a clear the
edit was then in no file.)

## Rows

`tests/headless/test_save_written_beside_and_renamed_1974.tcl`, registered in both lists of
`tests/run_regression.tcl`. Bands L (the write is checked; Quit's Yes), F (beside and renamed),
P (permissions, the group, links, a second name, the refusal of issue 1960, the remembered
time, a symbol, part files of other processes), Q and N (the question; `No` stops File > New),
E (the sentence at the first edit whose autosave failed; the autosave file on the save's
rules), F6 (a new file that cannot take the file's place), T (the terminal), D (the form's
folders). The full disk of the suite is a
stand-in at the same call (`/dev/full`); the disk with no room for a name and the failed rename
are stand-ins too (a part name that leads to itself; a place that is a folder). The real ones
were driven by hand in a namespace (`/home/analog/gbs15/R8/S/ns.sh`, `fulldisk.tcl`,
`p2_ns.sh` with the second reader's `ino.tcl`, `bm.tcl`, `hl2.tcl`; `p2_grp.sh`).
