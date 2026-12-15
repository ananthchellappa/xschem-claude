# 2300 — A session does not remove or write over, unseen, an autosave file that it did not write

**STAMP:** `v1 claim=fixed tree=330153c7f stamped=2026-12-14 fix=taken open=9`

Item U of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`. Two
cards of the round's decisions page (`two-xschem-on-one-sheet-share-one-autosave-file`,
`save-removes-an-earlier-sessions-autosave-file-with-the-autosave-off`), which the user has NOT
answered: built on the driver's recommendation, under the user's standing delegation, and open
for the user on that page. It stands on issue 2291 (its Limits and its Open 6 were this). The
third card of the item is issue 2301. The receipt is
`doc/claude/left_1915_batch/receipts/R14-U-fix.md`; probes and logs are in
`/home/analog/gbs15/R14/U/`.

## What a user did and saw

**A save, with the autosave switched off.** An earlier session left unsaved work in the
autosave file beside a sheet (`tb~.sch` beside `tb.sch`, newer than it), and the sheet was
opened on a road that does not ask `Recover unsaved changes?` (a script's open, a start with
`--pipe`, the way down into a block). With the autosave on, the first edit keeps that file
aside (issue 2291). With the autosave off no edit touches it, and the next File > Save removed
it: nothing kept, nothing said. The save removed the autosave file by its NAME, whoever wrote
it.

**Two xschem on one sheet.** Both have `tb.sch` open and both are edited, in turns. They share
one autosave file. Each kept the other's file aside once, at its first edit (issue 2291); from
then on the file was "this window's own" by its name. So the second session's unsaved work was
written over at the first session's next edit, and when the second session then ended without
a save its work was in no file of the folder.

Measured on the code before (`/home/analog/gbs15/R14/U/logs/turns_before.txt`: two xschem that
both live through ten turns each): one kept file in all, made at the second session's first
edit; after the second session ended unsaved, this window's next edit left its last sheet in no
file. And `/home/analog/gbs15/R14/U/logs/2300_nogui_before_2.log`: the rows of this issue's suite
on that code.

## What it does now

**A file is this window's own only while it still is the file this window wrote.** After each
write of the autosave file the window notes what the file is (device, inode, size, time of
writing) and a sum of its bytes. At every later edit, and at a save, the file under the name
is compared with that note. Where the note differs, THE BYTES DECIDE: a file that holds the
very bytes this window wrote last (something gave it another time, or put the same bytes
there again as a new file: a touch, a restore, a tool that copies a folder) is this window's
own, nothing is kept and nothing is said (rows `U2300-T11` to `T14`). A file with other
bytes was written by somebody else since, and it is treated as any file this window was never
asked about, however alike it looks (`T1`, `T3`, `T15`: the same size, the time put back to
the same second; `T16`: a time older than the cell). The file is read only when the note
differs; every other edit looks with one `stat()`.

**The same for a level the window went down from.** The autosave file of a level above is
compared at the way up with the note taken at the way down (issue 1999). Where that note
differs and the file holds, byte for byte, the sheet the window kept of that level, the file
is that level's own (`level_backup_as_noted()`, `src/save.c`): the way up takes it and says
nothing, the next edit keeps nothing aside and says nothing, and a discard from inside the
block removes it as the window's own. Before, a touch of that file while the window was in
the block made the way up say `... shows this window's own edits; its autosave file is not
this window's`, and the next edit kept a copy of the window's own sheet aside as another
session's work. Rows `U2300-T17` (one level down) and `T18` (two levels down, the files of
both levels touched). A file with other bytes, also of the same size, is said at the way up
and kept aside at the next edit, as it was (`T19`).

**At an edit** (thing 2 of the item; rows `U2300-T1` to `T9`, the last one level down): such a
file is kept aside first, beside the cell, as
issue 2291 keeps an earlier session's file: `tb_unsaved_<date>_<time>.sch`, the date and time
being the file's own; then this window's sheet goes into the autosave file, and the edit's
sentence says where the other work is:

- status line: `Earlier unsaved work kept as tb_unsaved_20261214_120455.sch (File > Open in
  new window)`;
- Command window (the terminal with no display): `'tb.sch': this edit replaced the autosave
  file tb~.sch, which held unsaved work this window was never asked about (an earlier
  session's, or another session's that has this sheet open). That work was kept first, as
  /the/folder/tb_unsaved_20261214_120455.sch: to see it, File > Open in new window and choose
  that file (it opens beside this sheet). Nothing removes it but you.`

The line names File > Open in new window since 14 December 2026 (it said `File > Open that
file to see it`, issue 2291's words): the sheet it is said on has just been edited, and File >
Open there asks `save file?` first, whose `Yes` writes this window's sheet over the cell.
Driven on a display in the user's form (two xschem on one sheet, the kept file's path typed
into the form `Load file`, at 1366x768 and 1920x1080): File > Open in new window asks
nothing, the kept file opens in a second tab, and the first tab keeps its edit, its `*` and
its autosave file byte for byte.

**At a save** (thing 1): before the cell is written the save asks the question the first edit
asks (`backup_aside_due()`). A file the edit would keep aside is kept aside by the save too,
in the same way and under the same name; then the save removes the autosave file, as a save
does, and says the same sentence with `this save removed` in the place of `this edit
replaced`. Measured at File > Save (the menu entry, in the user's form: the look card), at a
script's `xschem save` (rows `U2300-S1` to `S3`), at the save of a symbol (`S12`), with no
display (`S11`), and at `xschem saveas` onto another cell beside which such a file stands
(`S9`, and `S20` with the autosave on; there "newer than the cell" is asked of that cell's
file on the disk), at `xschem save fast` (`S21`), at the way up answered `Yes` (`T10`), at
File > `Quit Xschem` answered `Yes` (`S23`, and in the user's form) and at the main window's
close button answered `Yes` (in the user's form). File > `Close schematic` on the only tab
asks `<cell>: UNSAVED data: want to exit?` with `OK` and `Cancel`: no answer of that box
saves, so no save's line arises there (driven in the user's form; `OK` was not pressed). The
`Yes` of File > Open and of New go through the same function, `save_schematic()`: read in the
code, not driven.

**A file that holds the very bytes the save has just written into the cell is never kept**:
that work is in the cell (row `S19`).

**A save's line stays when the session ends at that save.** The two lines a save can say
about the autosave file (the kept file's, the left file's) are printed on the terminal too,
with a display as without one, and written into the session log as a comment (`# ...`), at
every save that says one: Quit and the close button answered `Yes` end the application the
Command window and the status line belong to. Measured in the user's form, in a terminal of
its own: one line in the terminal at Quit answered `Yes` and at the close button answered
`Yes`; row `S23` (a session of its own, on the display arm with the display), row `S24` (the
session log, on the `--logdir` arm). An xschem started with `&`, or otherwise not in the
foreground of its terminal, lets go of the terminal at its start (as before): there the
line is in the session log only.

**Every other file goes at the save as before**: this window's own file; a file the question
was answered about (Cancel counts as an answer: issue 2291, Open 1); a file a tab of this
session holds; a file older than the cell, and an empty one.

**Where no copy can be made the file is left, and nothing of this window touches it until
it is moved away or removed.** At an edit that is issue 2291's refusal (the edit is not
autosaved, one sentence). At a save the file is left as it is, the save goes on, and one
sentence says so, once for that file and that cause:

- Command window and terminal: `'tb.sch': the autosave file tb~.sch in /the/folder holds
  unsaved work this window was never asked about (an earlier session's, or another session's
  that has this sheet open) and no copy of it could be made beside it (the name
  tb_unsaved_20261214_115739.sch and its numbered ones (_2 to _99) are all taken by other
  files), so this save left it as it is, and this window keeps no autosave file of this sheet
  until that file is moved away or removed. To keep that work, move tb~.sch away (the next
  edit is then autosaved again).`
- status line: `Save left the autosave file: it holds earlier unsaved work. Move it away to
  keep that.` (in a folder that takes no new file: `... Copy it elsewhere to keep that.`, and
  the sentence names a copy into another folder.)

The window notes which file it left. While the file under the name still is that file, the
state is the one of a first edit whose copy cannot be made (issue 2291), across saves: the
next save leaves the file again and says nothing more; the next edit with the autosave on is
refused with issue 2291's sentence and status line (`Autosave file not written: it holds
earlier unsaved work. Move it away to keep that.`), said once for the file and the cause; the
way down by hand from the edited sheet answers as it does in that state (row `U2300-S17`:
the same in both, not made, nothing asked). Rows `S8`, `S13` (two saves and three autosaved
edits later the file holds the earlier bytes), `S15` (a folder that takes no new file), `S16`
(a file that cannot be read). When the file is moved away the next edit writes the autosave
file as ever (`S14`). When the copy can be made at a later edit or save (a name got free),
it is made then and the file goes as any file that was kept.

**The file a save left is work not yet asked about for every window and every session.** The
save has just written the cell, so the file it left was OLDER than the cell from then on, and
an older file is what every other window and every later session takes for a file that is
done with: a second tab's first edit wrote over it with no word, the next session's first
edit did the same, and no start asked about it (measured on 14 December 2026: a second tab of
the same session, the question at an open, and the next start on the look card's bench). The
save therefore gives the file it leaves a time one second after the saved cell's
(`backup_left_gets_save_time()`, `src/save.c`: both places compare whole seconds and take only
a NEWER file for work to ask about); its bytes are not touched, and the window notes the file
as it is after that, so it still knows the file it left. The rules that exist do the rest: a
start or an open asks `Recover unsaved changes?`; the first edit of another tab or of the
next session tries the copy, makes it where it can be made by then, and where it still cannot
is refused with issue 2291's sentence. The save's sentence then ends with `The file's time is
now this save's, so that another window or a later session does not take it for an older file
and write over it.` Rows `U2300-S25` (a second tab's first edit: the file holds the earlier
bytes, the edit is refused), `S26` (the question is asked), `S27` (the next session, the
folder taking files again: its first edit keeps the earlier work in a kept file).

**Yes at that question about a file that cannot be read takes nothing.** A file a save left
because it cannot be read (the cause `keep-unread`) is asked about from then on like the
others, and `Yes` loaded it: the alert `Unable to open file`, then an EMPTY sheet under the
cell's name, marked unsaved; a save after that wrote the empty sheet over the cell and removed
the autosave file too (measured on 14 December 2026; the load of a file that cannot be read is
older than this issue, the roads to it after such a save are this issue's). Now `Yes` about a
file that is there and cannot be opened for reading loads nothing: the sheet stays as it was
(the cell's own content, not marked unsaved), the answer is not noted for the window (the file
stays one it was never asked about, so a save leaves it and an edit is refused as before), and
one line says so in the Command window, with a short form on the status line: `'tb.sch': the
autosave file tb~.sch in <folder> cannot be read, so the edits in it were not taken: nothing
was loaded, the sheet is as it was, and that file is left as it is. Make it readable and open
the sheet again (File > Open) to be asked about it again.` The question is still asked; `No`
and `Cancel` are as for any file. `::xschem_recover_backup`, `::backup_offer_can_read`,
`::backup_offer_unread_say` (`src/xschem.tcl`). Rows `U2300-S28` (after `Yes`: nothing else
put up, the sheet's devices, no unsaved mark, the file there, the line said once), `S29` (a
save after it: the cell on the disk as it was saved, the file there with the earlier bytes)
and `S30` (the file made readable, the question again, `Yes`: the earlier work is the sheet).

**The sentences of issue 2291 that spoke of the save** say what the save does now. The
refusal of an edit whose copy cannot be made ended `File > Save ends this too, but the save
removes tb~.sch and the work in it.`; it ends `File > Save saves the sheet and does not end
this: the save tries the copy again and, where it still cannot be made, leaves tb~.sch as it
is, and the edits after it are not autosaved either.` Its status line was `... Move it away to
keep that; File > Save removes it.` and is `Autosave file not written: it holds earlier
unsaved work. Move it away to keep that.` (in a folder that takes no new file it ended `...,
then File > Save.` and ends `... Copy it elsewhere to keep that.`).

**What two sessions see who edit one sheet in turns** (measured with two xschem that both live,
ten turns each, two edits of this window a turn: `/home/analog/gbs15/R14/U/logs/turns_after.txt`):
the first edit of a turn keeps one file and says one sentence; the later edits of the turn keep
nothing and say nothing. Twenty turns made nineteen kept files (the very first edit found no
file); every sheet a session held when the other wrote over its file is in one of them, and
when the second session ended unsaved, this window's next edit kept its last sheet. Two kept
files of one second are told apart by `_2`.

The functions: `backup_aside_due()`, `backup_file_sum()`, `backup_holds_noted_bytes()`,
`backup_note_identity()`, `write_backup()`, `backup_aside_say()`, `save_backup_look()`,
`save_backup_done()`, `backup_bytes_are_the_cells()`, `save_backup_log()`, `save_schematic()`,
`level_backup_as_noted()`, `backup_left_gets_save_time()` in `src/save.c`; `autosave_keep_cause`, `autosave_aside_words`, `autosave_aside_short`,
`autosave_aside_say`, `autosave_save_terminal`, `autosave_left_words`, `autosave_left_short`,
`autosave_left_say`, `backup_offer_can_read`, `backup_offer_unread_say`, the `Yes` arm of
`xschem_recover_backup`, and the arms `keep-*` of `autosave_failed_words` and
`autosave_failed_short` in `src/xschem.tcl`. The suite is
`tests/headless/test_autosave_file_not_this_windows_2300.tcl`; rows `S2291-A2`, `A3`,
`A15b`, `A17b`, `A22b` and `A22c` of issue 2291's suite were turned.

## Limits

- **The kept files pile up as fast as two sessions take turns**: one file a turn, each a whole
  sheet, until one of the two saves. Nothing in xschem removes a kept file (issue 2291).
- **A file system that gives a file another time or another inode after the write** (a
  network mount, a folder that a tool keeps in step) was not measured: every run was on the
  local disk. There the note differs at every edit, so every edit reads the autosave file
  once to compare its bytes (the cost of one read of the file an edit), and as long as the
  bytes are this window's own nothing is kept and nothing is said.
- **A file that is this window's own and whose bytes were changed by something else** (a
  tool that rewrites the file with other bytes) is not this window's from then on: it is
  kept aside once at the next edit, with the sentence (a copy too many, never one too few).
  This does not hold in one shape: other bytes of the SAME size written in place, with the
  file's time put back whole, to the fraction of a second. The note then does not differ,
  the file is not read, the next edit writes over those bytes and the next save removes them
  (measured on 14 December 2026 with `touch -r`; with the time put back to the same second
  only, the bytes are kept: row `U2300-T15`). No xschem session can make that shape. Read in
  the code, not measured: on a file system whose file times carry no fraction of a second, a
  second xschem that writes a sheet of the same length within the same second gives the same
  note.
- **While a file that a save left stands, this window keeps no autosave file of that sheet**:
  the edits are in the window only until they are saved, and a crash would lose them. The
  sentence of the save and the refusal of the next edit say so. In a folder that takes no
  new file the file cannot be moved away or removed there, so the state lasts as long as the
  folder is closed. (Open 2.)
- **The file a save left keeps its own time in two cases, and is then safe from the window
  that left it only**: where its time cannot be set (not this user's file, a file system
  that refuses; read in the code, not measured), and where it was left because every kept
  name of its time is taken (a kept copy's name is made of the file's time: another time
  would free a name, the next edit would make the copy, and what the save's sentence and
  the refused edit's sentence say of that file would not hold). There the file is OLDER than
  the saved cell: a second tab's first edit and the next session's first edit write over it
  with no word, and no start asks about it, as any older file (issue 1959, Open 2). That is
  what was measured on 14 December 2026 before the time was given: a second tab on the
  sheet, the question at an open, and the next start on the look card's bench.
- **The time of the earlier work goes with it**: the file a save left carries the save's
  time, and a copy made of it later is named by that time, not by the earlier session's.
- **After such a save an open of the same sheet by a hand asks in this window too**: the file
  is newer than the cell and not this window's, so File > Open of the same sheet on a display
  asks `Recover unsaved changes?` about it. A Reload does not ask (`xschem reload` and File >
  Reload's own door put up no box): the file holds the earlier bytes and the next edit is
  refused. With no display no door asks and the edit after it is refused. Measured on 14
  December 2026 (the question's proc called as the file dialog's code calls it; the dialog
  itself was not driven).
- **At that open, after `Cancel`, and after `No` where the folder refuses the removal, this
  window's first edit writes over the file in place**, also in a folder that takes no new
  file, with nothing said at the edit: it is what the box's own words say (`the first edit
  made here replaces it`). Until the file a save left was given the save's time, that door
  asked nothing and the edit was refused. The save's sentence ("keeps no autosave file of
  this sheet until that file is moved away or removed") holds until that answer, not after it.
- **Only the question's `Yes` is kept from a file that cannot be read.** `xschem load_backup`
  called by a script about such a file is as it was: the alert, then an empty sheet marked
  unsaved (older than this issue; not changed here). `No` about such a file removes it where
  the folder lets it, as for any file.
- **The sentence of an edit whose autosave file is read-only** (cause `file`, issue 1992's
  words: `File > Save (the save removes that file, and the next edit makes a new one)`) is
  untrue for one file: an earlier session's file, never asked about, that this user cannot
  read or write (mode 000). The save leaves that file and says so. The words were not
  changed: rows of issues 1992 and 2099 pin them.
- **A file older than the cell, an empty file, a file a tab of this session holds and a file
  the question was answered about (Cancel counts) are removed by a save as before**, though
  this window did not write them. (Open 3.)
- **`xschem backup remove` removes the file by its name**, as before: it is a script's own
  instruction, and nothing of the product calls it.
- **After an autosave write of this window that failed in place** (a folder that takes no new
  file, the write cut short): where the file was not this window's before that write, it is
  this window's by its name until a write works, as before (the window has no note of a file
  it did not finish). Where it was this window's own, the note is of the file before the
  cut, and the cut file's bytes are not the noted ones: it is kept aside once at the next
  edit. Read in the code; nobody measured it (a write in place that fails after the open
  needs a full disk).
- **A link under the autosave file's name** is removed by the save as before (the link, not
  what it leads to), and nothing is kept: nothing is lost with it.
- **With no display** the sentences are on the terminal (row `U2300-S11`); a save's two
  sentences are there with a display too.
- **With three live sessions on one sheet** the kept files come one for every edit of each
  session (measured on 14 December 2026 by a probe with three live sessions, not by a row
  of the suite; a session ended by its own `timeout` likewise).
- **Where the sentence is seen** is as for issue 2291: the status line, the Command window,
  the terminal with no display; its limit about a main window taller than the screen holds
  here too.
- A second xschem on the sheet is not told when a save here removes its autosave file (its
  work is in the kept file, and its own next edit writes a new autosave file).

## Open (the user's to decide)

1. **The whole item**: a save keeps aside, before it removes, an autosave file this window
   did not write and was never asked about; an edit keeps aside a file another session wrote
   under this window's name, every time it finds one. The other ways: leave both as written
   limits of issue 2291; or build one of the two only.
2. **Where no copy can be made, nothing of this window touches the file until it is moved
   away or removed**: the save leaves it, the next save leaves it again, and no edit of the
   sheet is autosaved until then. The other way (how it stood on 14 December 2026 until rows
   `U2300-S8` and `S13` were turned): the save leaves it once, and the next autosaved edit
   writes over it and the next save removes it, said in the save's sentence.
3. **A save still removes, with nothing kept, a file that the first edit would not keep**:
   one older than the cell, an empty one, one held by another tab of this session, one the
   question was answered about with Cancel. The other way: a save removes only a file this
   window wrote, or one that was answered about.
4. **The save removes the file after it kept the copy** (one copy of that work is left, under
   the kept name, as after an edit). The other way: the copy is made and the autosave file is
   left where it is too.
5. **Save as onto another cell asks about that cell's autosave file** by that cell's file on
   the disk. The other way: only File > Save under the sheet's own name asks.
6. **One file and one sentence a turn** for two sessions on one sheet (with three, one file
   for every edit of each). The other ways: say it once a session; or refuse the second
   session's edits.
7. **The bytes decide whether a file under this window's name is this window's own.** The
   other way (how it stood on 14 December 2026 until rows `U2300-T11` to `T14` were added):
   the file's device, inode, size and time alone, so that its own file with another time is
   kept aside as somebody else's.
8. **A save's line about the autosave file goes to the terminal and into the session log at
   every save that says one.** The other way: only at a save that ends the session (a Quit,
   a close).
9. **The file a save leaves gets a time one second after the saved cell's**, so that another
   window or a later session asks about it or keeps it before writing. The other way: leave
   its time, and write as a limit that a second tab's first edit and the next session write
   over it with no word.
