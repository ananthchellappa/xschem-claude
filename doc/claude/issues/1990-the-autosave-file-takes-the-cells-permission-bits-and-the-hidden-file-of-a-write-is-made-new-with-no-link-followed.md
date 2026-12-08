# 1990 — The autosave file takes the cell's permission bits, and the hidden file of a write is made new, with no link followed

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=5`

Item A of the ninth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`autosave-file-of-a-cell-of-mode-600-is-made-with-mode-644`, option `cell`;
`link-planted-under-the-hidden-name-of-a-save-is-written-through`, option `repair`; both found
beside issue 1974). The receipt is `doc/claude/left_1915_batch/receipts/R9-A-fix.md`; the probes
and logs are in `/home/analog/gbs15/R9/A/`. A second reader read it
(`/home/analog/gbs15/driver/verify9_A.md`) and a repair pass followed the driver's rulings
(`/home/analog/gbs15/R9/rulings9_A.md`). This file describes the last state.

## What a user did and saw

**A private cell, an unsaved sheet that everybody could read.** A cell file that only its owner
may read and write (`chmod 600`) got, at the first edit, an autosave file beside it
(`<cell>~.sch`) with the bits any new file gets: on this machine `cell 00600 ; autosave file
00644`. Anybody who can enter the folder could read the unsaved sheet for as long as it had
unsaved edits. Measured on the code before this change with cells of mode 600, 640, 664 and
755: the autosave file was 644 every time.

**A link under the hidden name was written through.** A save writes the sheet to a hidden file
beside the cell, `.<cell>.sch.<process number>.part`, and then puts it in the cell's place; the
autosave file is written the same way (`.<cell>~.sch.<process number>.part`). When that hidden
name was already there as a symbolic link, the write followed the link: the file the link led to
was emptied and filled with the sheet, and the link itself was then put under the cell's name
(measured: after File > Save the cell was a link, and the other file held the sheet). Nothing
in the editor makes such a link; in a library folder that a group can write, another person
can. A plain file left under that name was written into as well.

**A link under the autosave file's own name was written through, into the saved cell too.** A
symbolic link standing under `<cell>~.sch` beside an unedited cell, and one edit: the file the
link led to held the sheet. When the link led to the cell itself, the saved cell on the disk
held the unsaved edit: no save was asked for, the title kept its `*`, nothing was said.

## What it does now

**The autosave file has the cell's group and bits.** At every write of the autosave file, when
a file stands under the cell's name, the hidden file is made readable and writable by its owner
alone, is given the cell's group and then the cell's read, write and execute bits before a
byte goes in, and keeps them when it takes the autosave file's name: a cell of mode 600 has an
autosave file of mode 600; a cell of mode 640 in the group `users` has an autosave file of mode
640 in the group `users`, as the save's hidden file has. The write at the way down and the one before a new tab
are the same write. The saved cell itself keeps its bits, owner and group through a save, as
before (issue 1974).

- **A cell this session may not write (mode 444, made editable in the window):** the autosave
  file gets the cell's bits *and the owner's read and write bits* (644), so the next edit can
  write it again.
- **A sheet whose cell has no file yet** (a new sheet, `untitled.sch`): the bits any new file
  gets, as before.
- **Where the cell's group cannot be given** (the user is not in it: a colleague's cell in a
  shared library): the group's and the others' bits are left off the autosave file. It is
  never readable by more people than the cell. No edit is stopped for it.
- **The owner** is not touched: the autosave file is the user's own.
- **An autosave file that was there and is not this window's** (an earlier session's, taken
  over by an edit) is written in place, as before, and stays the same file; where it is the
  user's own file it gets the cell's group and bits at that write.

**The hidden file is made new, for that write alone.** Whatever stands under the hidden name is
removed first, and the file is then made in a way that never follows a link and never opens a
file that is already there. A link planted under the name leads nowhere any more: the file it
pointed at is byte for byte as it was, and the cell (or the autosave file) is a plain file that
holds the sheet. The bits and the group are given to the new file through the open file, never
through its name, and before the finished file takes the cell's place the editor checks that
the name still is the file it made. This holds for File > Save, File > Save as, the autosave
write, Make schematic from symbol and the schematic made from a selection, which share the road.

- The hidden name carries this process' number, so what is removed is never the file of another
  running xschem. A hidden file of a process that lives is left alone, as before (issue 1958).
- **A folder under the hidden name** cannot be cleared. The save is then refused with the alert
  of a file that cannot be made; the saved file, the edit, its `*` and the autosave file are as
  they were, and nothing in that folder is removed.

**No link is followed under the autosave file's own name either.**
- A link that leads to a file, standing there when this window first writes: it is not this
  window's file and stays (issue 1974's rule). Nothing is written through it: the file it leads
  to keeps its bytes and its bits, and when it leads to the cell the saved cell is as it was.
  The edit is made, and one sentence says why its autosave file was not written (issue 1992):
  `... could not be written: a symbolic link stands under its name (tb~.sch in <folder>), and
  nothing is written through a link. ...` File > Save saves the sheet and takes the link away;
  the next edit then has a plain autosave file.
- A link that leads nowhere, or one put where this window's own autosave file stood: replaced
  by the new file, as before; nothing is made or changed where it led.
- In a folder that takes no new file the autosave file is written in place; with a link under
  its name nothing is written, and the sentence says so.
- Group and bits are never given to a file that is reached through a link.

**The cell itself a symbolic link:** as before (issue 1974). The link is kept: the hidden file
is made beside the file the link leads to and put in that file's place. A cell that is a link
is the user's own arrangement and is followed; only the hidden name is not.

## Limits

- **Nothing is given or written by a name.** The group, the bits and the bytes go through an
  open descriptor at the three places where a name could be swapped for a link during a write:
  the hidden file of a save, the hidden file of the autosave file, and an autosave file that
  is written in place (opened once, with a link not followed). Measured on 2026-12-08, by the
  builder and by the second reader, with a second process that swaps the name for a link to a
  file elsewhere for one minute at each place: that file kept its bits, its group and its
  bytes. The same harness on the state before, where the group and the bits went by the name
  right after a look, did change that file. The harness and the logs are outside the tree
  (`/home/analog/gbs15/R9/Av/race/`, `/home/analog/gbs15/R9/A/race/logs/`); no figure is
  quoted here, because nothing in the tree measures one again.
- **A swap between the last look and the rename still puts the link itself in place.** At a
  save the cell is then a link to the other file, and the file the editor had written is gone
  with the swapped name. The save answers 1 and takes the `*` off, so the sheet is in the
  window only, unmarked. Nothing is given or written to the other file by that save; the next
  load shows what the link leads to, and the next save writes that file (issue 1974's rule for
  a cell that is a link). It is no more than a person with write access to the folder can do
  by replacing the cell after a save: a folder that others can write is not protected by this.
  Under the autosave file's name the next edit's rename replaces the link; a session that ends
  first leaves the link there, and the next opening of the cell would offer what it leads to
  as unsaved changes (read, not driven).
- `src/save.c` asks for the feature level of POSIX 2008 at its head (on unix, not where the
  system declares everything by itself), because the build's own level declares neither the
  calls that work through a descriptor nor the flag that does not follow a link. A build that
  names another level on the compiler's command line would see the name defined twice.
- The code keeps a fallback for a unix whose headers do not give the flag that does not
  follow a link even at that level: the flag then does nothing, and an autosave file written
  in place is opened there without that guard (a link put under its name during the write
  would be followed). Such a build goes on as it did; none was met here.
- An autosave file that is written in place and belongs to **another user** keeps the group and
  the bits it has: the system does not let this user change them.
- The bits and the group are the cell's at the moment of each write. A cell whose bits are
  changed while the sheet has unsaved edits gets them on the autosave file at the next edit.
- On a file system whose file numbers are not steady from one call to the next (some network
  and user-space file systems) the look would take the editor's own file for another, and
  every save and every autosave write there would be refused. Not driven; the disks here are
  steady.
- Two xschem processes with the same process number (in two containers that share the folder)
  would take each other's hidden name for their own.
- **A door for the checks stands in the product:** the Tcl variable `::part_file_full_for_test`
  names one hidden file whose writes then go to `/dev/full`, once. Nothing in the product sets
  it.
- **Windows was not built here.** Everything of this issue is inside the unix part of the
  code; the other part makes the hidden file as it did before.

## Open (the user's to decide)

1. **A cell of mode 444.** Chosen: the autosave file gets the cell's bits plus the owner's read
   and write bits (644). The alternative: exactly the cell's bits, and then every edit after
   the first could not write the file and would say so.
2. **The umask is not asked.** The autosave file takes the cell's bits also where the umask
   would give a new file fewer (a cell of mode 644 under a umask of 077: the autosave file is
   644, it was 600). It is never readable by more people than the cell. The alternative: the
   cell's bits, less what the umask takes away.
3. **Execute bits are copied too** (a cell of mode 755 has an autosave file of mode 755), as
   the save does for the cell. The alternative: read and write bits only.
4. **The group.** The autosave file takes the cell's group; where it cannot be given, the
   group's and the others' bits come off. The alternative: the group any new file gets, with
   the cell's bits (the members of that group could then read an unsaved sheet of a cell they
   cannot read).
5. **The door for the checks** (Limits) stays in the product. The alternative: run those checks
   inside a namespace with a small file system of their own, outside the regression.

## Rows

`tests/headless/test_autosave_mode_and_new_hidden_file_1990.tcl`, registered on both arms.
Rows M: the bits (four modes, the moment the hidden file is made, the way down and back, owner
and group, a save, mode 444, a cell with no file, a file that is not this window's). Rows G:
a cell in a second group of the user. Rows N: a link under the autosave file's own name (to a
file elsewhere, to the cell itself, in a folder that takes no new file, put there later,
leading nowhere), and File > Save followed. Rows L: a
link under the hidden name of a save and of the autosave file, a plain file left there, the
hidden name of a process that lives, a folder there, and the name swapped for a link while the
sheet is written (at a save and at an autosave write). Rows S: the stand-in.
The checks of issues 1974, 1975 and 1978 that stood in for a full disk with a link use the new
stand-in (`test_save_written_beside_and_renamed_1974`, `test_other_writes_say_it_1975`,
`test_quit_asks_first_1978`).
