# 2291 — An earlier session's autosave file that was never asked about is kept aside before the first edit writes over it

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-14 fix=taken open=5`

Item S of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`. The
second half of the card `autosave-offer-lost-at-start-when-is-it-repaired` of the round's
decisions page; chosen on the round's decisions page; answered OK there on 13 December 2026. The
first half (the question is not given up) is issue 2290. The receipt is
`doc/claude/left_1915_batch/receipts/R14-S-fix.md`; probes, logs and pictures are in
`/home/analog/gbs15/R14/S/`.

## What a user did and saw

An earlier session left unsaved work in the autosave file beside a sheet (`tb~.sch` beside
`tb.sch`, newer than it). The sheet is opened again on a road that does not ask `Recover unsaved
changes?`, or that could not ask before the first edit came:

- a start that declines the offer (`--pipe`, `--command`, a script in the sheet's place) or
  whose question was still waiting (the window not on screen, a thing in hand);
- a script's `xschem load` or `xschem load_new_window`;
- the way down into a block that has such a file beside it (issue 1717; issue 1959, Limits);
- a sheet whose FILE gets another time on the disk: the next event in the window marks the
  sheet changed and writes its autosave file, with no edit made.

The first edit (or that mark) wrote this session's sheet into the autosave file. The earlier
session's work was gone at that moment: nothing was left beside the sheet from which it could
be had back, and nothing was said (issue 1717; `/home/analog/gbs15/driver/verify14_J1.md`, F1).

Measured by this item on the code before it (`/home/analog/gbs15/R14/S/logs/roads_before.txt`,
14 December 2026): on each of these roads the autosave file held this session's sheet after the
first edit and the folder held the sheet's file and that file only. **On the last road too**:
with the file's time moved by one second and the pointer moved once, the sheet was marked
changed and the earlier session's bytes were gone, with no edit made and no word said.

## What it does now

Before this session's sheet goes into such a file, the file's bytes are copied into a new file
beside the cell, and one sentence says where they are:

- in the status line of the window: `Earlier unsaved work kept as tb_unsaved_20261213_184210.sch
  (File > Open in new window)`;
- in the Command window (on the terminal in a session with no display): `'tb.sch': this edit
  replaced the autosave file tb~.sch, which held unsaved work this window was never asked about
  (an earlier session's, or another session's that has this sheet open). That work was kept
  first, as /the/folder/tb_unsaved_20261213_184210.sch: to see it, File > Open in new window
  and choose that file (it opens beside this sheet). Nothing removes it but you.`

**14 December 2026, reworded with issue 2300.** These two lines said `File > Open that file to
see it` and `(File > Open)`. They are said on a sheet that has just been edited, and File >
Open there asks `save file?` first (its `Yes` writes this window's sheet over the cell).
File > Open in new window asks nothing and opens the kept file in a second tab; the first
tab keeps its edit, its `*` and its autosave file (driven on a display in the user's form:
issue 2300's file). Rows `S2291-A2` and `A3` were turned. The other sentence of this family
that names File > Open, `Open the sheet again (File > Open) to be asked about the file as it
is now` (`backup_offer_changed_say`), is said on a sheet with no edit and stays. The words of
the refusal about File > Save and the two status lines below were reworded the same day, for
what a save does since that issue.

**Which file is kept** (`backup_aside_due()`, `src/save.c`): a plain file that holds something;
that is not the file this window wrote or took last, nor one a window or tab of this session
holds (`xschem backup mine`); that is newer than the sheet's file AS THIS WINDOW READ IT, or
stands beside a sheet with no file; and about which the question was not answered in this
window. "As this window read it": the time is the one the window noted when it read the sheet
(`xctx->time_last_modify`, the figure `callback()` compares the file's time with); where the
window holds none (a sheet that had no file when it was read) it is the file's time on the
disk. Since issue 2301 every load notes that time, a quiet one too. So a sheet's file that gets the time of NOW under the open
sheet does not make the earlier work "older". **An answer is the user's word**: after Cancel
the first edit replaces the file, as the box says; after No the file is removed; after Yes the
sheet is that file. A file that another session writes after the answer is another file, and
is kept: the file answered about is known by its device, inode, size, time of writing and time
of change (rows `S2291-A10`, `A27`, `A28`).

**The name** (`backup_keep_aside()`): the cell's name, `_unsaved_`, the date and the time of the
autosave file itself (the earlier session's last edit), and the cell's extension:
`tb_unsaved_20261213_184210.sch`. Why this one: it keeps the extension, so File > `Open` lists
it and opens it as a sheet; it has no `~`, so nothing takes it for an autosave file, offers it
or removes it; it begins with the cell's name, so it stands beside the cell in a list; and its
date tells two of them apart. The file is made new and never written over: when the name is
taken by a file with the same bytes that file is the copy (an edit tried again), otherwise the
name gets `_2`, `_3` and so on. It is as readable as the autosave file was, never more.

**One place**: `write_backup()` (`src/save.c`), where every edit writes the autosave file. The
roads above go through it, and each was measured in these shapes (the receipt has the rows):

- a script's `xschem load` then an edit (`S2291-A1`); `load_new_window` (`A19`); a start with
  no display (`A16`); the way down into a block (`A18`); a sheet with no file (`A13b`); a
  cell's name with a blank (`A24`);
- an edit while the start line's question waits behind a minimized window (`S2290-B6`);
- the sheet's FILE given another time, the pointer moved once, no edit: with the file moved
  by ONE SECOND, still older than the earlier work (`A20`), and with the file given the time
  of NOW, newer than the earlier work, as a touch, a checkout or another program's save gives
  it (`A20b`; the same with a script's edit, `A25`; the same while the question is due and
  waiting, `S2290-B10`). (A comparison against the file's time at the moment of the write
  loses the second shape: measured on an earlier build of this item and in the user's form.)

**This session's own work is never kept aside**: the file this window wrote, the file of a
sheet left on the way up with its edits in it, the file a tab of this session holds. Row
`S2291-A21` walks it (an edit at the top, the way down, two edits in the block, the way up,
an edit at the top again: nothing kept, nothing said). **Another xschem that is alive on the
same sheet counts as an earlier session**: its file is kept aside at this window's first edit
over it (seen in issue 1999's suite, before its row U7), and since issue 2300 at every later
edit that finds a file this window did not write: the file is this window's while it still is
the one it wrote, not by its name.

The functions: `write_backup()`, `backup_aside_due()`, `backup_keep_aside()`,
`backup_aside_write()`, `backup_aside_same()`, `backup_aside_say()`, `backup_aside_refused()`,
`backup_answer_note()` (`xschem backup answered`) in `src/save.c` and `src/scheduler.c`;
`autosave_aside_say`, `autosave_aside_words`, `autosave_aside_short`, the arms `keep-*` of
`autosave_failed_words` and `autosave_failed_short`, and one line of `xschem_recover_backup`
in `src/xschem.tcl`.

## Limits

- **Nothing in xschem removes a kept file.** It is a sheet of its own beside the cell, under a
  name of its own, until the user removes it.
- **Where no copy can be made the earlier file is left as it is and this edit's autosave write
  is refused** (one way for every cause): the kept name and its `_2` to `_99`
  all taken by other files (no hundredth name is tried; row `S2291-A22`), an earlier file that
  cannot be read (`A23`), a copy cut short by the system, which leaves no half file (`A26`), a
  folder that takes no new file (`A17`), a name that would be too long and a disk with no
  room (read in the code). One sentence says so, once for the file and the cause: `'tb.sch':
  the autosave file tb~.sch in <folder> holds unsaved work this window was never asked about
  (an earlier session's, or another session's that has this sheet open) and no copy of it
  could be made beside it (<the cause>), so it is left as it is and this edit and the later
  ones are not autosaved. To keep that work, move tb~.sch away (its work is then kept, and
  the next edit is autosaved again). File > Save saves the sheet and does not end this: the
  save tries the copy again and, where it still cannot be made, leaves tb~.sch as it is, and
  the edits after it are not autosaved either.` Status line: `Autosave file not written: it
  holds earlier unsaved work. Move it away to keep that.` **This session has no autosave file
  until then. No EDIT destroys the earlier work, and since issue 2300 no save removes it**:
  the save keeps it aside where a copy can be made by then, and leaves it and says so where
  none can; nothing of this window touches the file until it is moved away or removed
  (`save_backup_done()`, `backup_aside_due()`; the words of this sentence about the save
  were changed by that issue: they said `but the save removes tb~.sch and the work in it`,
  and the status line `File > Save removes it`). Row `A22c` reads the file BETWEEN the save
  and the next edit (still there; before issue 2300: gone), row `A22b` after that edit (still
  the earlier bytes: that edit is refused as the first one was).
- **In a folder that takes no new file nothing is moved away or removed either**, so the
  sentence names what can be done there: `... are not autosaved. To keep that work, copy
  tb~.sch into another folder (it cannot be moved away from this one). File > Save writes the
  sheet in place and does not end this: tb~.sch stays through the save, and the edits after
  it are not autosaved either.` Status line: `Autosave file not written: it holds earlier
  unsaved work. Copy it elsewhere to keep that.` Row `A17b` reads the file between the save
  and the next edit (as it was) and after that edit (as it was: issue 2300). The move refused there was
  measured by the review's probe `/home/analog/gbs15/R14/Sv/c2/t4.tcl`, row `folder/move`.
- **Where the sentence of a kept file is seen, and the refusal's**: the status line of the
  window (held), the Command window, the terminal with no display. The refusal's sentence goes
  the same way (`autosave_failed_say`: its short form in the status line, the whole sentence in
  the Command window and on the terminal). With the user's saved main window (1307x1040) on a
  screen of 768 or 1080 rows the status line is below the screen's edge and the Command window
  stands behind the main window (measured in the user's form; accepted as it is): either line
  is read after a click on the sheet and Alt+F5. A screen that holds the window whole shows the
  status line.
- **With the autosave switched off nothing is written and nothing is kept at an edit, and
  the earlier file stays until the next real save.** That save removed it with nothing said
  (measured first by the review's probe `Sv/c2/wd.tcl`, row `save-with-the-autosave-off`);
  since issue 2300 the save keeps it aside first and says so (row `S2291-A15b`, turned by
  that issue).
- **The file that was answered about is known by its device, inode, size, time of writing and
  time of change.** A file written again with other bytes of the same length in the same second
  is another file and is kept (rows `A27`, `A28`). The change time also moves with a chmod, a
  rename and a link made or removed: the file answered about with Cancel is then kept aside
  once more at the first edit (a copy too many, never one too few).
- **After a quiet walk the window held no time of its cell**, and "newer than the sheet's
  file" was then asked of the file's time on the disk. A quiet walk is `xschem go_back 2` (the
  hierarchy walks, the operating point's walk, the cell view dialog); `xschem load
  -noundoreset` left the same state. There a sheet's file that got the time of NOW before
  the first edit made the earlier work "older", and it was written over with nothing kept (the
  review's probe `Sv/c2/t1.tcl`, rows Q). Cured by issue 2301: every load notes the time.
- **The way down after the refusal is refused in the words of another case.** With the earlier
  file left and this sheet's edits not autosaved, the way down from the sheet says `Not going
  down: save the other session and Reload here, or close it and Save here.`, the refusal for
  another xschem that is editing the cell. No other session is there to save; what to do is in
  the edit's own sentence (above). Not built: words that are true there need the cause of the
  refused write where the way down chooses its words, and the folder cause apart from the
  others, which is more than one condition (`carry_check()`, `src/save.c`). The review's probe
  `Sv/c2/wd.tcl`, row `way-down-with-no-copy-possible-names-taken`.
- **The autosave switched on while the sheet is already ahead of its file: the refusal is not
  said.** A failed autosave write is said at the step from "not ahead" to "ahead" (issue 1974,
  `set_modify()`); with the autosave off for one edit and on again, the later edits are
  refused with no word, the earlier file as it was. The review's probe `Sv/c2/t4.tcl`, row
  `off-then-on`. Not built.
- An earlier file of the SAME SECOND as the sheet's file is not newer: not asked about, not
  kept (the look card's first pass met it: a bench copied in the second of the earlier edit).
- A file that is OLDER than the sheet's file is never asked about and is written over as before
  (issue 1959, Open 2).
- The status line holds the sentence against the pointer's readout for the time any held line
  has (`STATUSMSG_HOLD_MS`, `src/scheduler.c`), or until the next line or a click; the Command
  window keeps it.
- A Yes with something selected reads the sheet again as any load does (issue 2290).

- **Two xschem on one sheet at the same time: the second session's unsaved work was written
  over at the first session's next edit, nothing kept, nothing said** (cured by issue 2300:
  each keeps the other's file aside every time it finds one). "This window's own" was decided
  by the file's NAME: a file the other
  session wrote over the file this window wrote was this window's by its name. Measured in the
  batch's review with a real second xschem (`/home/analog/gbs15/R14/Sv/probes/hunt.tcl`, logs
  `Sv/logs/hunt_after.txt`, `hunt_before.txt`): row H1c: this window deletes R1; a second
  xschem on the same `tb.sch` deletes `l1` and ends unsaved (it kept THIS window's file aside
  first, since this item); then this window's next edit: `tb~.sch` holds this window's sheet
  and the second session's work is in no file of the folder; row H1a: the same with the other
  session's bytes put into the file in place: lost. Both on the code before this item and
  after it. So of two sessions each kept the other's file aside once, at its first edit, and
  never again, until issue 2300.

Read in the code, not forced by a row of this item:

- An empty autosave file is not kept.
- The edits this session itself threw away (File > `Open` on an edited sheet answered `No`
  leaves the autosave file behind: issue 1959, Open 10) are an earlier file like any other when
  a script opens that sheet again and edits it: they are kept aside too.
- The sentence of an answer that comes after an edit made under the box (`... was edited while
  the question 'Recover unsaved changes?' stood ... Nothing was loaded`, issue 1959) is as it
  was; the edit's own sentence, with the kept file's name, comes before it in the Command window.

## Open (the user's to decide)

1. **Cancel counts as an answer**: after it the first edit replaces the file with nothing kept,
   as the box says in its own words. The other way: keep the file aside after Cancel too, and
   take that sentence out of the box.
2. **The name** `<cell>_unsaved_<date>_<time>.<ext>` beside the cell, where File > `Open`
   and `git status` show it. The other ways: a hidden name, or a folder of its own.
3. **A sheet with no file yet** (an untitled sheet in the folder xschem was started in): an
   earlier session's `untitled~.sch` is kept aside like any other, since the question asks
   about it too. The other way: only beside a sheet that has a file.
4. **Where no copy can be made** (a folder that takes no new file among the causes): the
   earlier file is left and this edit's autosave write is refused, with one sentence. The
   other way: write over it and say that the earlier work is gone.
5. **Kept files are never removed by xschem.** The other way: remove a kept file at the save
   that follows, or offer it at the next start.
Two more points stood here and were built on the driver's recommendation, with the choice
still the user's in the issue that built each: a session that removes or writes over an
autosave file it did not write (issue 2300), and a sheet read by a quiet walk, which held no
time of its file (issue 2301).
