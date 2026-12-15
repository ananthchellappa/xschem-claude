# R14-U: a session does not remove or write over, unseen, an autosave file that it did not write, and a window notes its file's time at every load (issues 2300, 2301)

Item U of the third batch of the twelfth round (second half, third landing). Builder's receipt;
nothing is committed. Base: `330153c7f` (the copy's head and the `tree=` of both new stamps).
Copy: `/home/analog/g14u`; the code before, built, read only: `/home/analog/g14m`. Probes, logs,
pictures: `/home/analog/gbs15/R14/U/`. The three cards
(`two-xschem-on-one-sheet-share-one-autosave-file`,
`save-removes-an-earlier-sessions-autosave-file-with-the-autosave-off`,
`earlier-work-lost-after-a-quiet-walk-and-a-new-file-time`) are NOT answered by the user: the
item is built on the driver's recommendation, and every choice in it is open (see "Decisions
that are the user's").

**Procs and functions changed or added (full names):**

- changed: `backup_aside_due()` (one argument more, `disk`; the test of "this window's own"),
  `backup_aside_say()` (one argument more, `how`), `write_backup()` (two lines: the call and
  `keep`), `save_schematic()` (three lines: a variable, the look, the call in the place of
  `remove_backup()`), `load_schematic()` (the time is noted whatever `reset_undo` is)
  (`src/save.c`); `compile_font()` (`src/font.c`: one line, the window holds no time after the
  font's sheet); `::autosave_failed_words` (its arm `keep-*`: the cause from a helper, the
  words about File > Save), `::autosave_failed_short` (one string), `::autosave_aside_words`
  (`this save removed` / `this edit replaced`) (`src/xschem.tcl`).
- added: `save_backup_look()`, `save_backup_done()` and the type `Save_backup_look`
  (`src/save.c`); `::autosave_keep_cause`, `::autosave_left_words`, `::autosave_left_short`,
  `::autosave_left_say` (`src/xschem.tcl`). Tcl variables set by C and read by these procs:
  `::autosave_aside_how`, `::autosave_left_why`, `::autosave_left_sys` (and
  `::autosave_aside_wanted`, `::autosave_aside_cell`, which were there); the words said are
  kept in `::autosave_left_said`.
- not changed: `remove_backup()` (its comment only), `backup_keep_aside()`,
  `backup_aside_write()`, `backup_aside_same()`, `backup_is_as_noted()`,
  `backup_note_identity()`, `backup_answer_note()`, every `level_backup_*`, `carry_check()`,
  `go_back()`, the dispatcher (`src/scheduler.c`), `src/actions.c`, `src/callback.c`,
  `src/xinit.c`. Comments only in `src/xschem.h` (two fields).
- tests: new `tests/headless/test_autosave_file_not_this_windows_2300.tcl` and
  `tests/headless/test_quiet_load_notes_file_time_2301.tcl`, each registered in both lists of
  `tests/run_regression.tcl` (before `headless/test_no_untitled_litter`, which stays last);
  rows `S2291-A15b` and `S2291-A22c` of `tests/headless/test_start_offer_not_given_up_2290.tcl`
  turned, each with its old claim beside the new one.
- papers: `doc/claude/issues/2300-*.md`, `doc/claude/issues/2301-*.md`; issue 2291's file (its
  Limits, the sentences it quotes, its Open list: 6 and 7 moved to the new issues, `open=5`);
  one question in `src/startup_quiz_bank.tcl` (`save-keeps-earlier-work-aside`, topic `Earlier
  unsaved work`, the third of that topic); two bullets in `doc/claude/TEST_LESSONS.md`
  (section 6, after the bullet about a second xschem); this receipt; the look card `/home/analog/gbs15/R14/U/U_look.md`.

## What is built

### Thing 1: a real save (issue 2300)

`save_schematic()` called `remove_backup()`, which removes the autosave file beside the saved
cell by its name. Now `save_backup_look()` asks, before the cell is written, the question the
first edit asks (`backup_aside_due()`), and `save_backup_done()` stands where `remove_backup()`
stood: a file that is due is kept aside by `backup_keep_aside()` (the same name, never written
over), then removed, and `backup_aside_say()` says the kept file's sentence with `this save
removed`. Where no copy can be made the file is left, this window gives up the name, and
`::autosave_left_say` says one sentence. A file that is not due goes as before. The file is
looked at again right before it goes: one that was not there, or was another file, before the
cell was written is kept too.

### Thing 2: two xschem on one sheet (issue 2300)

`backup_aside_due()` answered 0 for any file under the name this window wrote last. Now it
answers 0 for that name only while `backup_is_as_noted()` holds (device, inode, size, time of
writing, as noted after this session's last write of the file); a file that is no longer that
is due, whatever a window of this session says of the name and whatever its time. In
`write_backup()` such a file takes the road of a file that is not this window's (`keep`: its
bytes are kept aside, then the sheet's bytes are put into it in place).

### Thing 3: the time at every load (issue 2301)

`load_schematic()` set `xctx->time_last_modify` to 0 when `reset_undo` was 0 (a quiet way down
and up, `xschem load -noundoreset`). It now notes the file's time on every load. The walks
that read other sheets through the window and come back by the undo (the netlisters,
`hier_instances()`) put the window's own time back themselves (issue 1913); `compile_font()`
reads the font's sheet through the window at the start and now clears the time after it.

### Every road that removes or writes the autosave file

| road | whose file it can meet | what it does with one that is not this window's |
|---|---|---|
| `write_backup()`: every edit, undo and redo (`set_modify()`) | an earlier session's; a live second xschem's; another tab's of this session | CHANGED (thing 2). Never asked about and newer than the cell as read (issue 2291), or under this window's name and no longer the file it wrote (issue 2300): kept aside first, one sentence; no copy: left, the edit not autosaved, one sentence. Older than the cell, answered about, held by a tab of this session: written in place, nothing kept (as before) |
| `write_backup_leaving()`: the way down by hand, `xschem backup write` (the quiet walks, ASE-L's trips, a door into a new window), No at a save's question (issue 2098) | the same | the same, through `write_backup()` |
| `load_backup_as()`: a sheet taken from the file (Yes of the offer, the way up, a door's new tab) | the file it takes | as before: the sheet IS those bytes, nothing is kept (`backup_being_taken`) |
| `save_schematic()` -> `save_backup_done()`: File > Save, Save as (the new place), every `Yes` that saves (close, quit, way up, File > Open, New), `hierarchy_carry_saves`, a symbol's save, `xschem save`, the cell view dialog's `xschem save fast` | the same three | CHANGED (thing 1). Due as at an edit: kept aside, then removed, one sentence; no copy: left, one sentence. Not due (older than the cell, empty, answered about, held by a tab of this session): removed, nothing kept (as before). A link under the name: the link removed (as before) |
| `save_schematic()`, a Save as that worked: the OLD place (`remove_backup_file_if_owned()`) | the old cell's file | as before: only this window's own, as noted, that no other tab relies on |
| `remove_backup_if_owned()`: No at the way up, `xschem backup drop` (No of a close or quit), `discard_backup_done()` (File > Open's No, Reload's Yes), the Escape of a cut pasted on a clean sheet (`callback.c`) | any | as before: left (own, as noted, not claimed elsewhere, or nothing) |
| `drop_owned_backup()`: `clear_schematic()` (File > New, `xschem clear`) | any | as before: left |
| `ask_drop_unsaved()`: a close from inside a block, the levels above | any | as before: left (`level_backup_as_noted()`) |
| `xschem_recover_backup`, No: `file delete -force` | the file the question was asked about | as before: removed only when it still is the file offered |
| `hierarchy_drop_later`: `file delete` | a file noted by its stamp | as before: removed only when it still is that |
| `xschem backup remove` -> `remove_backup()` | any | as before: removed by its name. No caller in the product (`/usr/bin/grep -rn 'backup remove' src/*.tcl` finds none); two suites call it. Named in issue 2300's Limits |
| `xschem backup held <file>` (`level_backup_held_write()`) | none | as before: writes only a name that is not there yet |
| `backup_part_sweep()`: the hidden part files `.cell~.sch.<pid>.part` | a killed process's | as before: removed only when its process number names no process that lives |
| the emergency save (`main.c`, `/tmp/xschem_emergencysave_*`) | none | writes in its own folder, not beside the cell (read in the code) |

### Rows, and how each was seen red

`tests/headless/test_autosave_file_not_this_windows_2300.tcl`, on the code before
(`XSCHEM=/home/analog/g14m/src/xschem tests/headless/run_suites.sh --nogui ...`, log
`/home/analog/gbs15/R14/U/logs/2300_nogui_before_2.log`: `16 check(s) FAILED (6 passed)`): RED
`U2300-S1`, `S2`, `S3`, `S7`, `S9`, `S10`, `S11`, `S12`, `T1`, `T2`, `T3`, `T5`, `T6`, `T7`,
`T9`, `T10`. GREEN before and after, as they must be (what a save and an edit do as before):
`S4` (a file answered about), `S5` (an older file), `S6` (this window's own), `S8` (the edit
after a save: on the code before the file was gone at the save, so the row says nothing there
alone; it is the follow-on of `S7`), `T4` (own file, three edits and an undo), `T8` (two tabs
of this session). `S2d` (the status line) runs on a display only. The sentences as the
product prints them: `logs/2300_nogui_after_full.txt` (the suite's `note:` lines).

`tests/headless/test_quiet_load_notes_file_time_2301.tcl`, on the code before (logs
`2301_arm--nogui_before.log`, `2301_arm_before.log`): RED `U2301-Q1` to `Q6` on both arms;
GREEN `Q7` (a hand's way down and up), `Q8` (an older file), `Q9` (the netlister's walk).

Turned rows of issue 2291's suite: `S2291-A15b` (old: "the save removes the earlier session's
file, keeps nothing aside and says nothing", `{1 0 {} {} {}}`; new: kept aside, removed, said)
and `S2291-A22c` (old: the sentence says "the save removes tb~.sch and the work in it", the
file between the save and the next edit is gone, `{0 1 1 0}`; new, as the code does it now:
the sentence says of File > Save that it does not end this, the save leaves the file and the
edits after it are not autosaved either, and the file is still there). `A22b` and `A17b` were
turned as well: the edit after the save does not write over the file left, it is refused, and
the file holds the earlier bytes (their old and new values are under `## Repair pass`, "Rows
turned in this pass").

### What was measured

- **Ten turns of two xschem that both live** (`probes/turns.tcl`: this xschem and a child on a
  pipe, each one edit a turn, this one two): after (`logs/turns_after.txt`) the first edit of
  a turn keeps ONE file and says ONE sentence, the second edit of the turn none; twenty turns,
  nineteen kept files (the very first edit found no file), a twentieth at this window's next
  edit after the child ended unsaved; each kept file is the sheet the other session held.
  Before (`logs/turns_before.txt`): one kept file in all, and the child's last sheet in no
  file after this window's next edit. One sentence and one file a turn: not more.
- **Cost of an edit** (`probes/cost.tcl`, a sheet of 20000 devices, 1066364 bytes, this
  window's own autosave file, 5 rounds of 40 writes, twice on each code, under a 4 GB
  ceiling): before 7.90 to 8.31 ms and 6.61 to 7.48 ms a write; after 6.92 to 7.49 ms and 6.82
  to 7.46 ms. No difference outside the spread between two runs of one code. Read in the
  code, as it is now: one `stat()` more a write (`backup_is_as_noted()`), and the autosave
  file is read once after every write of it (`backup_note_identity()` ->
  `backup_file_sum()`); the figures of the build that reads it are under `## Repair pass`,
  thing 1.
- **The look card**, typed off screen in the user's form at 1366x768 and 1920x1080 on the
  build before the last one (`reh/logs/a1.txt` to `b3.txt`) and once more at 1366x768 on the
  last build (`c1.txt` to `c3.txt`, 12:54: the same sights): see
  `/home/analog/gbs15/R14/U/U_look.md`, its last section.

### The family and the fences on three arms (the last build)

The list is `/home/analog/gbs15/R14/U/run_list.txt` (the autosave and earlier-work family, the
suites the respelled sentences are read by, and the fences `test_home_isolation`,
`test_issue_stamp`, `test_no_untitled_litter`, `test_registered_banner_1626`,
`test_startup_quiz`); one suite at a time through `tests/headless/run_suites.sh`, each start
behind the guard (`/home/analog/gbs15/R14/U/final_runs.sh`). The binary is the last build
(`make3.log`, rc 0, 12:23:26, 2126840 bytes); nothing under `src/` or `tests/` was changed
after it. The counts are read from the logs `logs/final_f1_nogui.log`, `final_f1_disp.log`,
`final_f1_logdir.log`:

| arm | suites | PASS | not PASS | `skip:` lines | ended |
|---|---|---|---|---|---|
| `--nogui` | 107 | 103 | 4 SKIP (no display; none ran a row) | 219 | 12:27:55 |
| the display (a private Xvfb with openbox) | 107 | 107 | none | 40 | 12:37:27 |
| `--logdir` (on that display) | 107 | 107 | none | 12 | 12:49:37 |

No FAIL, no TIMEOUT, no NORESULT on any arm. The four that skip themselves whole with no
display: `test_close_other_window_1720`, `test_opa_window`,
`test_tab_way_up_shows_own_bench_2040`, `test_two_spellings_one_file_2041` (each PASS on the
other two arms). This item's own:

| suite | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_autosave_file_not_this_windows_2300` | ALL PASS (22), `skip: U2300-S2d the status line (this arm has no display)` | ALL PASS (23) | ALL PASS (23) |
| `test_quiet_load_notes_file_time_2301` | ALL PASS (9) | ALL PASS (9) | ALL PASS (9) |
| `test_start_offer_not_given_up_2290` (two rows turned) | ALL PASS (30), its four `skip:` lines name `S2291-A3`, `S2291-A19` with `A20` and `A20b`, `S2290-B1` to `B11`, `S2290-C1` (the status line, the pointer's motion, the start line's offer, a window minimized: a display only) | ALL PASS (46) | ALL PASS (46) |

Every file under `src/` and `tests/` has a time of change before 12:23:47, when the first arm
of this table started (the newest is the binary's). The same list ran twice before
(`logs/family_nogui_1.log`, `family_disp_1.log`: 103 PASS and 4 SKIP; 107 PASS), while I was
still changing files (`src/xschem.tcl` during the first; `src/font.c`, `src/xschem.h`,
`src/save.c` and the new suite of issue 2300 during the second, on the binary of the second
build): those two say nothing of the last state and are named only so that their logs are
not read for it. The full regression was not run (the driver's gate).

## What changed that nobody asked for (against the code before)

1. After a quiet walk a sheet whose file gets a new time is marked changed at the pointer's
   next motion, and File > Save over it asks `Has been changed since opening`: as after a
   hand's load (rows `U2301-Q5`, `Q6`). Before: neither. Card U-O4.
2. A Save as onto another cell keeps aside an earlier session's file that stands beside THAT
   cell (row `U2300-S9`). Before: removed. Card U-O6.
3. `xschem save` on a sheet with no edit writes nothing on both builds, and the earlier file
   stays, nothing kept, nothing said (the command saves only a sheet that is marked). What
   keeps aside without a hand's edit is a save of a sheet that is MARKED: `xschem set_modify
   1 ; xschem save` (row `U2300-S12`, a symbol: its earlier file is kept as `.sym`) and
   `xschem save fast` after an edit, the cell view dialog's road (row `U2300-S21`). Before:
   removed. (Corrected after the second reading: this point said that a save with no edit
   keeps aside.)
4. Two sessions on one sheet: one kept file and one sentence a turn, where there was one file
   in all. Card U-O7.
5. The words of two sentences of issue 2291 (the refusal of an edit whose copy cannot be made:
   its last clause, and its status line).
6. (As first built: this window's own autosave file that another program gives another time
   was kept aside once more at the next edit. Not so any more: the bytes decide, see "Repair
   pass".)
7. After a quiet walk `xschem check_symbols` no longer calls every symbol "newer than
   schematic", and `xschem get file_gone` (the box `Ask Save`) names a sheet whose file is
   gone since the quiet load: both read the same time (driven by the second reader's probe
   `/home/analog/gbs15/R14/Uv/probes/extra.tcl`, rows `E1`, `E2`).
8. `xschem save fast` (the cell view dialog's road) keeps aside too, a symbol's file as
   `.sym` (rows `U2300-S21`, `S12`).
9. At File > `Quit Xschem` answered `Yes` a kept file is made; its line is on the terminal
   and in the session log now ("Repair pass", the fourth thing).
10. Where no copy can be made the earlier file outlives every save and every edit of this
    window until it is moved away or removed, and meanwhile this window keeps no autosave file
    of that sheet (before the item: gone at the first save). "Repair pass", the first thing.
11. A file under this window's name that another session wrote is written IN PLACE (the same
    inode) after its bytes were kept, where it was renamed over before (U-C2; row
    `U2300-T16`). A designer does not see it.
12. With three live sessions on one sheet the kept files come one for every edit of each
    session (the second reader's probe `turns2.tcl`; no row of the suite).

## Cards

### Decisions that are the user's

Open cards (nothing here is the user's ruling; each is built in its narrower reading):

- **U-O1 (the item itself).** Built on the driver's recommendation. The other ways: leave the
  three as written limits; build a part.
- **U-O2 (the save removes the file after the copy).** Asked: what a save does with a file it
  kept aside. Built: removes it, so one copy of that work is left, as after an edit. The other
  way (the brief's words "removes afterwards only a file that is this window's own", read to
  the letter): the copy is made and the autosave file stays too; it is then older than the
  saved cell, is never offered, and the next autosaved edit writes over it.
- **U-O3 (what a save still removes with nothing kept).** Built: only a file the first edit
  would keep is kept; four kinds go at the save as before: a file older than the cell, an
  empty one, one held by another tab of this session, and one the question was answered
  about with Cancel (issues 1959 Open 2, 2099, 2291 Open 1; rows `U2300-S4`, `S5`, `S22`).
  The other way: a save removes only what this window wrote or what was answered about.
- **U-O4 (thing 3 by the window's one time).** Built as the brief names it: the quiet roads
  note `time_last_modify`, so the mark at the pointer's motion and the question at File > Save
  follow. The other way: a note of its own that only the keeping aside reads.
- **U-O5 (where no copy can be made at a save).** TURNED in the repair pass: nothing of this
  window touches such a file until it is moved away or removed (the save leaves it, the next
  save leaves it again, no edit of the sheet is autosaved meanwhile). The other way, as
  first built: the file is left once, and the next autosaved edit writes over it and the
  next save removes it.
- **U-O6 (Save as onto another cell).** Built: asked of that cell's file on the disk. The
  other way: only a save under the sheet's own name asks.
- **U-O7 (one file and one sentence a turn).** The other ways: once a session; refuse the
  second session's edits.

Confirm cards (choices made to build at all):

- **U-C1.** Every load notes the time, in `load_schematic()` itself (one place), not at the
  two roads the card names: the quiet way DOWN is then cured too (row `U2301-Q3`; ASE-L's way
  home ends on such a level). `compile_font()` clears the time after the font's sheet.
- **U-C2.** A file under this window's name is kept whatever its TIME is (it was written
  after this window's own), and it is written in place after the copy, as any file that is
  not this window's (issue 1958's rule), not renamed over.
- **U-C3.** After an autosave write of this window that failed in place the file is this
  window's by its name, as before (the window has no note of it).
- **U-C4.** The save looks before the cell is written and acts after the write worked: a save
  that fails keeps nothing aside and removes nothing.
- **U-C5.** The status line of the refused edit lost its clause about File > Save (it said
  `File > Save removes it`); the whole sentence says what the save does.
- **U-C6.** The kept file's sentence is the edit's, with `this save removed` for `this edit
  replaced` (a variable, `::autosave_aside_how`; the proc's arguments are as they were).

### Confirm cards of the repair pass (choices its seven things do not spell out)

Each stays a confirm card. The driver ruled on them on 14 December 2026 (the driver's
rulings, not answers of the user): R-C1 to R-C8 and R-C11 as built; R-C9 and R-C10 left as
they are, with a line each under Limits below. What the driver asked about R-C2 and R-C7 is
measured under each.

- **R-C1 (how the window knows its bytes).** A sum taken by reading the file once after each
  write of it (two sums of 32 bits and the size), compared only when the note differs. The
  other option: keep the written bytes in memory and compare them exactly (no chance of two
  files with one sum; the sheet's text once more in memory for every window). Driver's
  ruling of 14 December 2026: as built.
- **R-C2 (whose note is renewed).** For every window of this session whose autosave name is
  that file, and, since the piece above, for the record a window keeps of a level it went
  down from (issue 1999). Driver's ruling of 14 December 2026: as built for the windows, and
  BUILD for the level (the bytes decide there too). What the code does now: a level's own
  autosave file that got another time while the window was below, and holds the bytes the
  window kept of that level, is the window's own after the way up: nothing is said, the
  next edit keeps nothing aside (rows `U2300-T17`, `T18`). With other bytes in the file the
  way up says `... its autosave file is not this window's` and the next edit keeps those
  bytes aside (`T19`), as before. What it did before the piece (`probes/levels_r.tcl`,
  `logs/levels_r.txt`): after a touch the way up said that sentence and the next edit kept
  a copy of the window's own sheet aside. The other option: leave it as a limit.
- **R-C3 (how long the window remembers the file it left).** One note a window, by what the
  file is; it holds until the file is another file or is gone. Since the last pass the file
  a save leaves gets a time one second after the saved cell's and the note is of the file as
  it is after that: a new session, another window or a tab that opens the sheet afterwards
  finds a file NEWER than the cell that it was never asked about, so a start or an open asks
  about it and a first edit tries the copy or is refused (rows `U2300-S25`, `S26`, `S27`).
  Until then such a tab's first edit wrote over the file with no word (measured in the
  closing read on 14 December 2026); that still holds where the time cannot be set and for
  the cause "every kept name taken" (the last pass's limits). The other option: a mark on
  the disk beside the file. Driver's ruling of 14 December 2026: as built, then the cure of
  the last pass.
- **R-C4 (how often it is said).** The save's sentence once for a file and a cause (the
  second save leaves the file and says nothing); the edit's refusal once for a file and a
  cause as before this pass (issue 1992's rule: not again at the first edit after every
  save). The other option: at every save, and at the first refused edit after every save.
  Driver's ruling of 14 December 2026: as built.
- **R-C5 (the terminal and the log at every save that says one).** The ruling's second form.
  The other option: only at Quit and the close answered `Yes`. Driver's ruling of 14
  December 2026: as built.
- **R-C6 (the same words at an edit and at a save).** The kept file's sentence names File >
  Open in new window at a save too, where the sheet is clean and File > Open would ask
  nothing. The other option: two wordings. Driver's ruling of 14 December 2026: as built.
- **R-C7 (a file with the cell's bytes at a save).** It is removed with nothing kept and
  nothing said, also when another session wrote it. The other option: leave such a file.
  Driver's ruling of 14 December 2026: as built. Measured for the driver's question (the
  same probe; the start question `Recover unsaved changes?` answered `Yes`, then File >
  Save): the file is removed, nothing is kept, nothing is said; the same after a touch of
  the file between the `Yes` and the save. When another session has put OTHER bytes into
  the file between the `Yes` and the save, the save keeps those bytes first (one kept file
  that holds them, the sentence `this save removed the autosave file tb~.sch ...`) and then
  removes the autosave name, as every save of this item does with a file that is not this
  window's (card U-O2: the copy is made, the name is removed); it is left under its own
  name only where no copy can be made.
  The driver confirmed this on 14 December 2026: that is what "never just removed" means.
- **R-C8 (the status line of the refused edit in a folder that takes no new file)** lost `,
  then File > Save.` (a save does not end that state any more). Driver's ruling of 14
  December 2026: as built.
- **R-C9 (the sentence of a read-only autosave file, cause `file`)** was left as it is,
  though it is untrue for an earlier file of mode 000 that was never asked about (above).
  The other option: reword it and turn the rows of issues 1992 and 2099 that pin it.
  Driver's ruling of 14 December 2026: left as it is (Limits).
- **R-C10 (File > `Close schematic` on the only tab)**: its box has no answer that saves, so
  nothing was built for it; `OK` was not pressed. Driver's ruling of 14 December 2026: left
  as it is (Limits).
- **R-C11 (the suite renames one file)** through `inside_scratch_rename`, which refuses a
  path outside the suite's scratch folder (rows `U2300-S14`, `T14`); the suite's header
  says so. Driver's ruling of 14 December 2026: as built.

### Confirm cards of the last pass (choices its rulings do not spell out)

- **L-C1 (which time the file left gets).** One second after the saved cell's time, not the
  clock's: the two places that decide (`backup_aside_due()`, `::xschem_recover_backup`)
  compare whole seconds and take only a file that is NEWER than the cell. The other option:
  the clock's time (a file left within the second of the save is then not newer, and the
  cure does nothing for it). The way back: one line of `backup_left_gets_save_time()`.
- **L-C2 (the cause "every kept name of the file's time is taken" keeps the file's time).** A
  kept copy's name is made of the file's time: with another time a name is free, the next
  edit makes the copy and autosaving goes on, and the save's sentence ("keeps no autosave
  file of this sheet until that file is moved away or removed") and the refused edit's
  ("the edits after it are not autosaved either") are untrue. Measured in this pass with the
  time given for every cause: `U2300-S8`, `S8d`, `S13`, `S14`, `S17` and `S2291-A22b` red for
  that reason (two runs of this pass whose records the next runs wrote over; the rows and
  their values are in this session's own record only). So that cause is left out, those rows stand as
  they were, and for it the file stays safe from the window that left it only (the Limit).
  The other option: give it the time too, reword the two sentences for that cause and turn
  those rows (the work is then kept at the next edit under the save's time). The way back:
  one condition in `save_backup_done()`.
- **L-C3 (the save's sentence says that the time was set).** Where it was, the sentence ends
  with `The file's time is now this save's, so that another window or a later session does
  not take it for an older file and write over it.` The other option: leave the sentence,
  which then says "left it as it is" of a file whose time the save changed. The way back:
  the fourth argument of `::autosave_left_words`.
- **L-C4 (the refused edit's sentence was left).** `::autosave_failed_words`, its `keep-*`
  arms, still say that the save "leaves tb~.sch as it is": said of the work in the file; its
  time moves at such a save. Row `S2291-A22c` pins the words. The other option: reword and
  turn that row.
- **L-C5 (an open of the same sheet by a hand asks in this window after such a save).** The
  file is newer than the cell and not this window's, so File > Open of the same sheet on a
  display asks `Recover unsaved changes?`. A Reload does NOT ask (`xschem reload` and File >
  Reload's own door put up no box; the bytes are held and the next edit is refused): this
  card first said that it does, read in the code and wrong; the second closing read measured
  it on 14 December 2026. At that open, after Cancel, and after No where the folder refuses
  the removal, this window's first edit writes over the file in place, as the box's own
  words say; before the last pass that door asked nothing and the edit was refused (the
  driver's ruling of 14 December 2026: as built, one Limit line in issue 2300). The other
  option: that door stays silent about the file this window left (a test of the window's
  note in the offer).
- **L-C6 (what the three rows drive).** `U2300-S25` accepts either outcome at a second tab:
  asked at the tab's door, or the first edit refused with the file's bytes kept (on both
  arms of this pass the door did not ask and the edit was refused). `S26` calls the
  question's own proc, not a real start; a real start is the look card's step 18. `S27`'s
  next session runs with no display on every arm (no question there; its first edit keeps
  the work). The other option: a child with the display for `S27`.
- **L-C7 (Yes about a file that cannot be read is not noted as an answer).** The guard
  stands before the line that notes the answer for the window, so the file stays one this
  window was never asked about: a save after it leaves the file, an edit is refused with
  issue 2291's sentence (row `U2300-S29` for the save). It holds only for a file that is
  there; a file gone while the box stood goes the road it went (the sentence about a file
  that changed). The other option: note the answer (this window's next edit then writes
  over the file where it can, and a save removes it). The way back: move the guard below
  that line of `::xschem_recover_backup`.
- **L-C8 (the line names the cure).** After the sentence the ruling asks for, one more: `Make
  it readable and open the sheet again (File > Open) to be asked about it again.` Row
  `U2300-S30` asks again through the question's own proc, not through the file dialog. The
  other option: the first sentence alone.
- **L-C9 (where the line is said).** In the Command window, with a short form on the status
  line, as the line about a file that changed while the box stood
  (`::backup_offer_changed_say`); no box. The other option: a box.

## What I searched before building (point 76)

`/usr/bin/grep -rln -i "RULING IS STILL THE USER'S\|for me\b" doc/claude/issues` joined with the
words autosave, backup file, `~.sch`, two xschem, another session, second session: four files
(0628, 0632, 0682, 0891); none is about a save that removes another session's file, two
sessions on one sheet or a quiet walk's file time (0628 and 0632 are the operating point walk's
refusal and its autosave writes; they quote "leave 0861 and 0299 for me", which names other
issues). `bash tests/headless/owed.sh show` (read only; `sh` cannot run it): no entry on this
ground. Issue 2291's Open 6 and 7 were the only place the three points stood.

## Neighbouring states tried

- the autosave off (rows `S1` to `S5`, `S7`, `S10`, `S12`); no display (`S11`, `T7`; the whole
  suites on `--nogui`); a second tab of this session on the sheet (`T8`); a block one level
  down (`T9`, `U2301-Q3`); the way up answered `Yes` (`T10`); a symbol (`S12`); a folder that
  takes no new file (`S10`); the names all taken (`S7`, `T6`); an undo and a redo after the
  keep (`T2`); a second save (`S3`); a real second xschem that ends (`T7`) and one that lives
  (the turns probe).
- NOT driven (read in the code): a read-only sheet (no edit and no save reach these roads);
  a second ASE-L session window and a campaign under way (they do not write the autosave
  file but through `xschem backup write`, which is `write_backup()`); the session log given
  again (the item writes no log line); a disk with no room (the cause `keep-full` is issue
  2291's, not forced here).

## Join

- `src/save.c` is this item's alone in the third landing as far as the brief says. In
  `src/xschem.tcl` the procs above only (`autosave_*`): none is a `replay_*` proc. In
  `src/startup_quiz_bank.tcl` the new entry stands right after `earlier-work-kept-aside`; its
  proof quotes `save_backup_done(&bklook);` (`src/save.c`) and `this save removed`
  (`::autosave_aside_words`), both this item's alone. In `tests/run_regression.tcl` two lines
  in each list, before `"headless/test_no_untitled_litter"]`.
- A neighbour that changes `save_schematic()` keeps the call `save_backup_look(schname,
  renamed, &bklook);` right before `beside_open()` (after the three questions) and
  `save_backup_done(&bklook);` where `remove_backup();` stood: `/usr/bin/grep -n
  'bklook' src/save.c` must show three lines in that order (the variable, the look, the done).
- A neighbour that calls `load_schematic()` with `reset_undo` 0 through a window and comes
  back without a load puts `xctx->time_last_modify` back, as the netlisters do.

## About my own runs

- Started 11:43:14; this section written at 12:53:21. The guard (`ok_to_run.sh`) stood before
  every build, suite, probe and rehearsal start and waited 0 s in all (it prints a line only
  when it waited; every guard log of this item is empty: `guard_build.log`, `logs/*.guard`,
  `reh/logs/guard.txt` in `/home/analog/gbs15/R14/U/`).
- Three builds, each serial, each rc 0: `configure.log` and `make.log` (11:44:27, 2126760
  bytes, the size of the code before), `make2.log` (11:54:55, 2126840 bytes), `make3.log`
  (12:23:26, 2126840 bytes: the binary of the three-arm tables above).
  No warning in `src/save.c` or `src/font.c`.
- One run of mine died for a cause of my own: the turns probe's first start, whose child
  xschem was started with `--pipe -q` and ended at once (the parent got "broken pipe" at its
  first flush). Repaired by leaving `-q` out of the child's line; the lesson is one of the two
  new bullets of `doc/claude/TEST_LESSONS.md`. No run stood at a dialog, and none ended at its
  `timeout`.
- Files named `*~.sch` and `*~.sym` in the copy: 0 at the start, 0 at the end (also 0 under
  `tests/headless/.scratch`). No `*_unsaved_2*` file in the copy. `git status --short` shows
  the nine changed files and the five new ones named at the top, nothing else.
- The shared session logs: the newest `/tmp/Xschem.log*` was `/tmp/Xschem.log.3` of the 13th,
  19:49:04, at the start and is that at the end; no file of that name is newer than my start.
  Every start carried `TMPDIR=/home/analog/t14/u`; the `Xschem.log*` files the look card's
  rehearsals wrote THERE (eight, then four) were removed by their full names, and the folder
  is empty.
- `/tmp/xschem_emergencysave_*`: 257 folders (232 of a cell `tb`, 25 of a cell `blk`) were
  made between my start and 12:50 (`logs/emergencysave_since_start.txt`): 252 in the minutes
  of my five runs of the list, five at 11:45 and 11:46, when no log of mine shows a start
  (other sessions run suites on this machine too). Which suites of the list make them was
  not measured. This item's three suites, each run alone afterwards on `--nogui` and on the
  display, made none (`logs/last_*.log`). None was removed.
- `df -h /mnt/c`: 117G free at the end. Nothing was committed; no copy of a tree was made;
  the bench copies of the rehearsal stand under `/home/analog/gbs15/R14/U/reh/`.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify14_U1.md`: 0 HIGH, 4 MEDIUM, 5 LOW)
and the driver's seven things to build (`/home/analog/gbs15/R14/rulings14_U1.md`; nothing in
it is answered by the user). Same copy, uncommitted on `330153c7f`. Started 15:03:59 by
`date`; the family's display arm then stood 5040 s at the guard, a hand-back of what there
was went out at 17:15, and the pass was taken up again at 17:16:26 for what was left (the
log arm, the tips' suite with no display, row S24 red, the look card's rehearsal, this
section). Order of the building: the file that stays (thing 2), the bytes (1), the words and
the terminal (3, 4), then rows, papers and the look card (5 to 7).

**Procs and functions of this pass (full names).** Changed: `backup_note_identity()` (it
takes the sum too), `backup_aside_due()` (the bytes; the file a save left),
`save_backup_done()` (the cell's bytes; the left note; said once; the session log)
(`src/save.c`); `::autosave_failed_words` and `::autosave_failed_short` (their `keep-*`
arms), `::autosave_aside_words`, `::autosave_aside_short`, `::autosave_aside_say`,
`::autosave_left_words`, `::autosave_left_say` (`src/xschem.tcl`). Added:
`backup_file_sum()`, `backup_holds_noted_bytes()`, `backup_bytes_are_the_cells()`,
`save_backup_log()` (`src/save.c`); `::autosave_save_terminal` (`src/xschem.tcl`); the fields
`backup_owned_sum`, `backup_owned_summed`, `backup_left_st`, `backup_left_nsec`,
`backup_left_known`, `backup_left_why` of the window (`src/xschem.h`). Not changed:
`write_backup()`, `backup_keep_aside()`, `backup_aside_refused()`, `set_modify()`,
`save_say_terminal`, `backup_offer_changed_say`, `src/font.c`. Two tips reworded in
`src/startup_quiz_bank.tcl` (`earlier-work-kept-aside`, `save-keeps-earlier-work-aside`).

### Thing 2 (done first): where no copy can be made, nothing of this window touches the file

The save that leaves the file notes which file it left (`xctx->backup_left_st`).
`backup_aside_due()` answers "due" for that file while it still is that file, though the save
has made the cell newer than it. So the next save tries the copy again and leaves the file
again, and the next edit goes down the road of issue 2291's refused edit
(`write_backup()` -> `backup_keep_aside()` -> `backup_aside_refused()`): the same sentence,
the same status line, the sheet ahead of its file, the way down by hand as that state has it.
It is ONE state: no second code path refuses. When the file is moved away or removed the
next edit writes the autosave file as ever; when a copy can be made later it is made then.

Rows of `test_autosave_file_not_this_windows_2300` (the reader's row beside each):
`U2300-S7` (N1; its words turned), `S8` (N1c; TURNED), `S8d` (the status line), `S13` (N1b
and on: two saves and three autosaved edits), `S14` (the file moved away), `S10` and `S15`
(N2, N2b, N2c: a folder that takes no new file), `S16` (N3, N3b, N3c: a file that cannot be
read), `S17` (the way down by hand in the state of a first edit and in the state after a
save: the same in both; measured: the refusal said, the sheet ahead, `xschem descend` answers
0, level 0, nothing asked, no box).

Every sentence that said the next edit writes over the file or the next save removes it,
found by `/usr/bin/grep -n 'writes over it\|next save removes\|the save removes\|next edit
after the save\|takes the file next\|away now\|File > Save ends this' src/*.c src/*.h
src/*.tcl` and reworded:

| where | it said | it says |
|---|---|---|
| `::autosave_left_words` (the save's sentence) | `To keep that work, move tb~.sch away now: the next edit of this sheet that is autosaved writes over it, and the next save removes it.` | `..., so this save left it as it is, and this window keeps no autosave file of this sheet until that file is moved away or removed. To keep that work, move tb~.sch away (the next edit is then autosaved again).` |
| the same, a folder that takes no new file | `copy tb~.sch into another folder now (...): the next edit of this sheet that is autosaved writes over it.` | `copy tb~.sch into another folder (it cannot be moved away from this one).` |
| `::autosave_failed_words`, arm `keep-*` (the refused edit) | `File > Save ends this too: the save tries the copy again and, where it still cannot be made, leaves tb~.sch as it is; the next edit after the save writes over it.` | `File > Save saves the sheet and does not end this: the save tries the copy again and, where it still cannot be made, leaves tb~.sch as it is, and the edits after it are not autosaved either.` |
| the same, `keep-folder` | `File > Save writes the sheet in place and tb~.sch stays through the save; the next edit after the save writes over it.` | `File > Save writes the sheet in place and does not end this: tb~.sch stays through the save, and the edits after it are not autosaved either.` |
| `::autosave_failed_short`, `keep-folder` (status line) | `... Copy it elsewhere to keep that, then File > Save.` | `... Copy it elsewhere to keep that.` |
| the comments above `backup_aside_due()`, `save_backup_look()`, `::autosave_left_words`, `::autosave_failed_words` | the next edit writes over it, the next save removes it | what the code does now |

One sentence of the family was NOT reworded and is untrue for one file (confirm card R-C9):
the refusal of an edit whose autosave file is read-only (cause `file`, issue 1992's words)
says `File > Save (the save removes that file, and the next edit makes a new one)`; for an
earlier file of mode 000 that was never asked about the save leaves the file. Rows of issues
1992 and 2099 pin those words (`W8` of `test_autosave_sentence_names_the_cause_1992`, the
`OLDWAY` of `test_edit_beside_other_tabs_file_2099`).

### Thing 1: the bytes decide

`backup_note_identity()` takes a sum of the file's bytes with the note (`backup_file_sum()`:
the file read once after the write; two sums of 32 bits over its words, and the size).
`backup_aside_due()` reads the file only when the note differs: a file under this window's
name with another time or another inode whose bytes are the noted ones is this window's own
(`backup_holds_noted_bytes()`: nothing kept, nothing said, the note renewed). At a save a
file that holds the very bytes just written into the cell is never kept
(`backup_bytes_are_the_cells()`).

Rows: `U2300-T11` (the reader's Sp, Sp2, Sp3: a touch, an edit, one more edit, a save), `T12`
(N7: a touch before each of three edits, the third an undo), `T13` (Sp4: a touch, then a
save), `T14` (the same bytes as a NEW file, another inode), `S19` (at a save, a file that
holds the cell's bytes). What stays kept: `T1`, `T3` (as they were), `T15` (the reader's E3:
the same size, the time put back to the same second) and `T16` (N6: a time older than the
cell, written in place afterwards).

Time of an edit and of a save, the reader's way (`probes/cost2.tcl`, a copy of
`Uv/probes/cost.tcl` with my folders; a sheet of 20000 devices, 1066364 bytes, this window's
own autosave file, under a 4 GB ceiling, three pairs run one after the other, the load 6.5
to 6.8): one autosave write, smallest to largest of 5 rounds of 40: this build 8.53-9.22,
9.06-9.60, 8.24-9.80 ms; the code before the item 9.10-11.27, 7.99-8.66, 7.69-9.01 ms. One
save with the autosave file there: this build 9.6-12.1, 8.8-9.5, 9.0-9.4 ms; before
11.8-13.8, 8.0-8.9, 8.9-9.8 ms. The reader's figures for the copy as it stood, at a load of
11 to 13: 12.2-14.5, 12.0-15.1, 10.4-13.3 ms a write. No difference outside the spread
between two runs of one build; read in the code, the sum adds one read of the autosave file
after each write of it.

### Thing 3: the kept file's line names File > Open in new window

Driven first, on a display in the user's form (the user's start line through
`tests/headless/gated_xschem.sh`, a copy of the user's settings, the tip of the day on, window
1307x1040; two xschem on one sheet as the look card has them, so that the line is said on an
EDITED sheet): File > `Open in new window` (the menu entry) brings the form `Load file` with
no question first; the kept file's path put into the form's `File:` field and `OK` pressed:
the kept file opens in a second tab, in front; the first tab holds `tb_bandgap.sch`,
modified 1, the block there; this window's autosave file has the same size, time and md5
before and after, and so has the cell. The same drive is step
11 of the look card and ran again in the card's rehearsal at both screens (runs `m3` at
1366x768, `n3` at 1920x1080): no question, the form whole on screen, the kept file in a
second tab in front, the first tab's sheet, its autosave file and the cell untouched.

Words: `... That work was kept first, as <path>: to see it, File > Open in new window and
choose that file (it opens beside this sheet). Nothing removes it but you.`; status line
`Earlier unsaved work kept as <file> (File > Open in new window)`. Rows `U2300-S2d` (TURNED),
`S2w`; `S2291-A2`, `A3` (TURNED).

Siblings: `/usr/bin/grep -n 'File > Open' src/*.tcl` (comments and the tips' bank apart)
finds these sentences only:

| sentence | where | said on | kept or reworded |
|---|---|---|---|
| the kept file's sentence | `::autosave_aside_words` | an edited sheet (an edit), a saved one (a save) | reworded, the same words for both |
| its status line | `::autosave_aside_short` | the same | reworded |
| `Open the sheet again (File > Open) to be asked about the file as it is now.` and its status line `...; File > Open again (...)` | `::backup_offer_changed_say`, its arm for a sheet that was NOT edited | a sheet with no edit (the arm for an edited sheet names no door) | kept: File > Open asks nothing there |
| the tip `earlier-work-kept-aside` (`File > Open shows it`, `Open it with File > Open`) | `src/startup_quiz_bank.tcl` | after the first edit | reworded |
| `... type  xschem backup held <file>  in the Command window to write them into a new file of that name, which File > Open then shows.` | `level_backup_return()` (`src/save.c`), its arm for edits held in a copy that could not be read back; found by `/usr/bin/grep -n 'File > Open' src/*.c`, which the list above did not run | a way up to a sheet that is then shown as saved (no edit on it) | kept: on a sheet with no edit File > Open asks nothing; that road was not driven |

The start line's question (`::xschem_recover_backup`, its box) and the replay door's
sentence (`::replay_unsaved_words`) name no File > Open (the same grep).

### Thing 4: a save's sentence stays when the session ends at that save

Built in the form the ruling allows where the doors cannot be told apart in one place (Quit,
the close button and the tab's close reach `save_schematic()` by three roads): at EVERY save
that says one of the two sentences (the kept file's with `this save removed`, the left
file's) the sentence is also printed on the standard error, with a display as without one
(`::autosave_save_terminal`), and written into the session log as a comment
(`save_backup_log()`: `# <the sentence>`, the form of issue 2096's note, the wrapper's own
line of the save still written after it). No other sentence of a session is printed there;
`::save_say_terminal` is as it was.

Rows: `U2300-S23` (a session of its own that ends at File > `Quit Xschem` answered `Yes`; on
the display arm the child has the display: the sentence is on its standard error once),
`S24` (the session log holds the sentence once, as a comment, on the `--logdir` arm).

In the user's form, in a terminal of its own (a pseudo-terminal, the session in its
foreground: an xschem that is not in the foreground of its terminal lets go of it at the
start, `cli_opt_detach` in `main()`, and then nothing it prints is seen; the reader's and my
first records were of that kind and empty for that reason):

| door | the box | what the terminal holds |
|---|---|---|
| File > `Quit Xschem`, `Yes` (run `g4`) | `Ask Save`: `Schematic "tb_bandgap.sch" has unsaved changes. Save changes before quitting?`, `Yes` `Cancel` `No` | the sentence once; xschem ends; the folder: the bench and one kept file, no `~` file |
| the main window's close button (`main_window_close`, as the window manager runs it), `Yes` (run `g5`) | the same box | the sentence once; xschem ends; the same folder |
| File > `Close schematic` on the only tab (run `g7`) | a Tk box `tb_bandgap.sch: UNSAVED data: want to exit?` with `OK` and `Cancel` | nothing: no answer of that box saves (`OK` was not pressed: it ends the session without a save) |

The session logs of runs `g1` and `g4` held the comment once each, and so did the logs of
the look card's last rehearsal, read before they went: the kept file's comment once in the
log of each session that saved (runs `n2`, `n5`), the left file's comment once in each of
`m7` and `n7` (all in my own temp folder, whose files were removed by name at the end).

### Thing 5: rows

| what | row |
|---|---|
| the touch | `U2300-T11`, `T12`, `T13`, `T14` |
| Quit answered `Yes` | `U2300-S23` |
| Save as with the autosave ON (the reader's Sh2, Sh2b) | `U2300-S20` |
| `xschem save fast` (Sl) | `U2300-S21` |
| a file answered about (as Cancel notes it), then an EDIT, then a save | `U2300-S22` |

Three live sessions, and a session ended by its own `timeout`, stay the reader's probe
(`/home/analog/gbs15/R14/Uv/probes/turns2.tcl`): no row of the suite drives them.

**Taken red on the copy as it stood** (the binary of 12:23:26 and `src/xschem.tcl` as it was
before this pass, put back for these runs from a copy and replaced by the new file after
them; logs `logs/r_stood_*`): 2300 on `--nogui`: `14 check(s) FAILED (25 passed)`: `S2w`,
`S7`, `S8`, `S13`, `S14`, `S10`, `S15`, `S16`, `S19`, `T11`, `T12`, `T13`, `T14`, `S17`; on
the display `17 check(s) FAILED (24 passed)`: those and `S2d`, `S8d`, `S23`. 2290 on
`--nogui` `4 FAILED`: `A2`, `A17b`, `A22b`, `A22c`; on the display `5 FAILED`: those and `A3`.
Green there as they must be: `S20`, `S21`, `S22` (roads the first build already cured or
that keep as before), `T15`, `T16` (what must stay kept), and `S23` with no display (the
sentence was on the terminal there already). `S24` was not taken red: the `--logdir` arm was
not run on the copy as it stood.

**Rows turned in this pass, old claim against new:**

- `U2300-S2d`: old `Earlier unsaved work kept as <file> (File > Open)`; new `... (File > Open
  in new window)`.
- `U2300-S7`: old: the sentence says `move tb~.sch away now` (`... 1 {} {}`); new: it says
  `keeps no autosave file of this sheet until that file is moved away or removed`, and no
  `away now`, `writes over it` or `next save removes` (`... 1 0 {} {}`).
- `U2300-S8`: old "the next edit that is autosaved writes over the file left (this window's
  sheet: V1, no R1), nothing more is kept" (`{1 0 99 {}}`); new: the file still holds the
  earlier bytes, nothing more is kept, the sheet is ahead of its file, the refusal of an edit
  whose copy cannot be made is said (`{1 99 1 1 1 1 {} {}}`).
- `U2300-S10`: old last figure `copy tb~.sch into another folder now`; new `copy tb~.sch into
  another folder (it cannot be moved away`, and no clause about what takes the file.
- `S2291-A2`: old `File > Open that file` in the sentence (`{1 1 1}`); new `File > Open in
  new window and choose that file`, the old words absent (`{1 1 0 1}`).
- `S2291-A3`: the status line, as `U2300-S2d`.
- `S2291-A17b`: old "the file read between the save and the next edit is as it was; that edit
  writes over it, as said" (after the edit `{1 0 0}`); new: it is as it was after that edit
  too (`{0 1 1}`), and the sentence says `stays through the save, and the edits after it are
  not autosaved either`.
- `S2291-A22b`: old "File > Save, then an edit: the autosave file is this window's sheet
  again" (`{1 0 99 0}`); new: it still holds the earlier session's bytes (`{0 1 1 99 0}`).
- `S2291-A22c`: old: the sentence says `leaves tb~.sch as it is; the next edit after the save
  writes over it`; new: `leaves tb~.sch as it is, and the edits after it are not autosaved
  either`, and neither `the save removes` nor `writes over it`.

### Things 6 and 7: papers, the look card

The receipt's third change is said as both builds do it; the tip says "newer than the sheet's
file"; U-O3 names four kinds; the list of changes has 8 to 12 (above, in place). Issue
2300's file says what is built now (the bytes, the file that stays, the words, the terminal
and the log), its Limits and its Open list follow; issue 2291's file has a dated paragraph
for the reworded lines; issue 2301's file says what the review's probe measured where it
said "read in the code". `doc/claude/TEST_LESSONS.md`: one bullet corrected (the bytes), one
new (a session's terminal is read in a terminal).

The look card `/home/analog/gbs15/R14/U/U_look.md` is the reader's corrected card (single
steps, what the code before did on each), with the words of thing 3 in steps 4 and 10, a
step that follows them (11: File > Open in new window, the kept file chosen), a part for a
save that ends the session (13, 14: Quit answered `Yes`, the terminal read) and a part where
no copy can be made (15 to 17: `chmod a-w` on the bench's folder, two plain commands, no
shell trick). Rehearsed whole, in its order, on one bench copy at 1366x768
and at 1920x1080, off screen in the user's form (the card's last section has the table and
what stood in for a hand).

**The first rehearsal found that the card as first written did not run as written** (runs
`h1` to `h7`, 1366x768). Its lines deleted `instance 0`; after step 3's save the title
block is out of the bench and the first device is the block `x1`, the device the earlier
session's line deletes. Two sessions that make the same edit write the same bytes: by
thing 1's rule the file is then this window's own, so step 9 kept no third file and said
nothing, step 14's `Yes` kept nothing and printed nothing, and step 16 had no file to leave
(step 14 had saved the bench without `x1`). The product did what thing 1 rules; the card
was wrong. Every line of the card now names a device of its own (`x1` the earlier session's;
`l1`, `p1`, `p2`, `p3`), the card says why, and the corrected card ran as written at both
screens (runs `m1` to `m7` at 1366x768, `n1` to `n7` at 1920x1080): one kept file after step
3, three after step 9, the form and the second tab of step 11, the box and `No` of step 12,
four kept files and the line once in the terminal at step 14, the file left and the line in
the Command window and once in the terminal at step 16, no question at steps 5 and 17.

### The suites on three arms, the lists, the stamps (this pass's last state)

The binary is the one built at 15:23:23 (`make_r1.log`, rc 0, 2130984 bytes, no warning in
`src/save.c`); `make -q -C src` answered 0 after the last C change. After that build only
`src/xschem.tcl` (put back to this pass's text after the red runs), `src/startup_quiz_bank.tcl`
(15:39) and papers changed.

| suite, run alone | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_autosave_file_not_this_windows_2300` | ALL PASS (39 checks) | ALL PASS (41 checks) | ALL PASS (42 checks) |
| `test_quiet_load_notes_file_time_2301` | ALL PASS (9 checks) | ALL PASS (9 checks) | ALL PASS (9 checks) |
| `test_start_offer_not_given_up_2290` | ALL PASS (30 checks) | ALL PASS (46 checks) | ALL PASS (46 checks) |

(`--nogui` skips `U2300-S2d`, `S8d` and `S24`; the display arm skips `S24`.)

The family and the fences: the reader's list and the suites that use
`new_tab_doors_fixture_2109` (`/home/analog/gbs15/R14/U/run_list_r.txt`, one suite a line),
one suite at a time through `tests/headless/run_suites.sh` on a private display, each start
behind the guard (`final_runs_r.sh r1`; logs `logs/final_r1_{nogui,disp,logdir}.log`):

| arm | ended | verdict lines |
|---|---|---|
| `--nogui` | 15:38:06 | 116 PASS, 4 SKIP (no display: `test_close_other_window_1720`, `test_opa_window`, `test_tab_way_up_shows_own_bench_2040`, `test_two_spellings_one_file_2041`), 1 FAIL |
| display | 17:12:24 | 121 PASS, nothing else |
| `--logdir` | 17:26:23 | 121 PASS, nothing else |

The one FAIL: `test_startup_quiz` row A9, two explanations of this pass's tips over the
bank's 420 characters (`earlier-work-kept-aside`, `save-keeps-earlier-work-aside`). Both were
shortened at 15:39, before the other two arms reached the suite (ALL PASS, 866 checks, on
each); the suite alone on `--nogui` afterwards: ALL PASS (781 checks)
(`logs/quiz_nogui_r.txt`, 17:26:44). The other 120 suites of the `--nogui` arm ran before
that change of the tips' bank; nothing but the bank and papers changed after it. The five
fences are in the list and pass on the three arms (`test_home_isolation` 123 checks,
`test_issue_stamp` 102, `test_no_untitled_litter` 30 and 31, `test_registered_banner_1626`
10, `test_startup_quiz` as said).

`tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14u` (17:33): `hcases: 565
entries, last=headless/test_no_untitled_litter, dups=0`, `dcases: 548 entries, ... dups=0`,
`quiz: complete=1 questions=584 dups=`, `stray entries outside the lists: 0`.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### One more piece: the bytes decide for a level the window went down from

Built after the hand-back of this pass, on the driver's ruling of 14 December 2026 on R-C2
(the driver's, not the user's): thing 1's rule at the level stack, the same cause and the
same cure.

`level_backup_as_noted()` (`src/save.c`), the one place that says whether the autosave file
of a level above still is the file noted at the way down: where the note differs, the file
is compared with the bytes the window kept of that level (`level_backup_same_bytes()`, which
was there); the same bytes: the level's note is renewed and the file is that level's own.
Its three callers follow, and nothing else was changed: the way up takes the file and says
nothing (`level_backup_replaced()`), the sentence of a way up that does say something
chooses its word `tab` as before (`level_backup_return()`), and a discard from inside the
block removes the file as the window's own (`ask_drop_unsaved()`).

Rows of `test_autosave_file_not_this_windows_2300` (group "T, a level the window went down
from"): `U2300-T17` (one level down, the bench's file touched: the way up silent, the bench
with its edit, the next edit keeps nothing aside and says nothing, the file holds the bench
as it is now), `T18` (two levels down, the files of both levels touched: the same at each
way up, the block saved by the second way up's `Yes`), `T19` (other bytes of the same size,
one byte changed: said at the way up, kept aside at the next edit; this is what must stay).

Red on the copy as it stood before this piece (the binary of 15:23:23;
`logs/r2_stood_2300_nogui.txt`): `2 check(s) FAILED (40 passed)`: `T17` (`{0 1 kept 1}` at
the way up, one file `top2_unsaved_...` kept, the sentence `this edit replaced the autosave
file top2~.sch`) and `T18` (the same at the way up to the block, one `mid_unsaved_...` file);
`T19` green there. On the new build: ALL PASS (42 checks) with no display
(`logs/r2_new_2300_nogui.txt`).

Build: `make_r2.log`, serial, rc 0 at 17:46:57, 2130984 bytes, no warning; `make -q -C src`
answers 0. The suites after it (`final_runs_r2.sh r2`, one suite at a time behind the
guard; logs `logs/final_r2_{nogui,disp,logdir}.log`):

| arm | which suites | ended | verdict lines |
|---|---|---|---|
| `--nogui` | the 84 suites of the family that name a level or a way up (`run_list_r2_nogui.txt`: those whose text holds `go_back`, `way_up`, `xschem descend`, `unsaved_levels`, `foreign-autosave-file`, `level_backup` or `currsch`), with the item's three and `test_startup_quiz` | 17:50:05 | 81 PASS, 3 SKIP (no display), nothing else |
| display | the whole family, 121 suites | 18:01:40 | 120 PASS, 0 SKIP, 1 FAIL |
| `--logdir` | the whole family | 18:16:31 | 121 PASS, 0 SKIP, nothing else |

The item's suites in those runs (`--nogui` / display / `--logdir`): 2300 ALL PASS 42 / 44 /
45 checks; 2301 9 / 9 / 9; 2290 30 / 46 / 46; `test_startup_quiz` 781 / 866 / 866. The
`--nogui` skips (no display): `test_close_other_window_1720`,
`test_tab_way_up_shows_own_bench_2040`, `test_two_spellings_one_file_2041`. The other suites of the family were not run again with no display
after this piece.

The one FAIL of the display arm is this piece's own new row `U2300-T19`: it looked for the way up's
words `this window's`, and in a window that shows tabs the product says `this tab's` (issue
2102). The row was made to accept either word, and the suite ran again alone on the display:
ALL PASS (44 checks) (`logs/r2_2300_disp_again.txt`); the `--logdir` arm, which has a display
too, ran the corrected row. In the line above the display's figure for 2300 is that second
run's; with no display the corrected suite ran again as well: ALL PASS (42 checks)
(`logs/r2_2300_nogui_again.txt`).

Not measured for this piece: a discard from inside the block after a touch of the level's
file (`ask_drop_unsaved()`; read in the code only, no row), and a level's file replaced by
a NEW file with the same bytes (another inode; the comparison is the same one). The look
card has no step on a way up; it ran again whole on this build at both screens (runs `p1`
to `p7` at 1366x768, `q1` to `q7` at 1920x1080, 18:16 to 18:20), every step as written
(`reh/check_card.sh` reads the records against the card's table).

The confirm cards of this pass (R-C1 to R-C11) stand under `## Cards`.

### Limits of this pass

- The sentence of an edit refused for a read-only autosave file (cause `file`, issue 1992's
  words) still says `File > Save (the save removes that file, and the next edit makes a new
  one)`; for an earlier session's file of mode 000 that was never asked about the save
  leaves the file (R-C9; left as it is by the driver's ruling of 14 December 2026).
- File > `Close schematic` on the only tab asks `<cell>: UNSAVED data: want to exit?` with
  `OK` and `Cancel`; neither answer saves, so no save's sentence is said at that door
  (R-C10; left as it is by the driver's ruling of 14 December 2026).
- A level's own autosave file that got another time while the window is below it: cured in
  the piece above (it was a limit of this pass until then).
- Two sessions that make the SAME edit on one sheet write the same bytes; the second one's
  file is then this window's own by the bytes rule, nothing is kept and nothing is said
  (seen in the look card's first rehearsal of this pass, below; the work is the same work).

### What is not built or not measured in this pass

- A file system that gives a file another time after the write: not measured; issue 2300's
  Limits say what the bytes rule does there.
- The left file's sentence on the terminal WITH a display has no row of the suite (the kept
  file's has: `S23`); it is read in the look card's rehearsal (step 16).
- The `Yes` of File > Open and of New as boxes; `hierarchy_carry_saves`: not driven.
- `S24` was seen red only in a scratch copy of the suite (`probes/s24_red.tcl`: the same
  suite, in which the sentence's variable is emptied right after the sentence is said, so
  that the engine finds nothing to write into the log): `U2300-S24 ... -> {0 0} (exp {1 0})`,
  `1 check(s) FAILED (39 passed)` on `--nogui --logdir` (`logs/s24_red.txt`), while the
  same log holds the comment for the earlier saves of that run. That shows the row reads the
  log's line; it does not show the row red on a binary without `save_backup_log()` (no such
  binary was built). U-C3 (a write in place that fails after the open) is still measured by
  nobody.
- For the piece at the level stack: a discard from inside the block after a touch, and a
  level's file replaced by a new file of the same bytes, have no row.
- The 120 other suites of the family's `--nogui` arm were not run again after the tips' bank
  changed at 15:39; only `test_startup_quiz` was.
- The look card's steps were not driven on the code before; a real click and the user's own
  screen were not used.
- The full regression was not run (the driver's gate).

### About my own runs in this pass

- Times by `date`: started 15:03:59; taken up again 17:16:26; this section written at
  17:36. The guard stood before every build, suite, probe and rehearsal start. It waited
  twice: 5040 s before one suite of the family's display arm (`logs/final_r1.guard`; the
  hold of another tree's regression), and 121 s before one start of the last rehearsal
  (`reh/logs/guard.txt`; the load). Every other guard log of this pass is empty.
- One build, serial, rc 0: `make_r1.log` (15:23:23, 2130984 bytes). The red runs on the copy
  as it stood used the binary of 12:23:26 before that build, with `src/xschem.tcl` as it was
  before this pass put back from a copy of mine and replaced by this pass's file after them
  (`work/swap/`: both files and the six pairs).
- **One start of mine ran without `TMPDIR`**: `reh/run2.sh g3` at 15:29:00. A comment with an
  apostrophe inside a quoted `sh -c '...'` block of that script cut the line with the
  environment off, and `tests/headless/gated_xschem.sh` ran as a bare command: no `TMPDIR`,
  no `XSCHEM=`, no sheet, 25 s on the launcher's own private Xvfb (not the user's screen),
  in a throwaway home the launcher made and removed. It wrote the shared session log
  `/tmp/Xschem.log.5` (launch `/home/analog/g14u/src/xschem`). That file was not deleted,
  moved or edited. `run2.sh` now exports `TMPDIR` and `AUDIT_DISPLAY=private` and unsets
  `DISPLAY` at its top, reads itself whole first (`sh -n "$0"`), has no quoted `sh -c`, and
  checks both values right before the start; `typed2.sh` refuses when `TMPDIR` is not mine;
  `after_family.sh` is made the same way. No other start lacked it.
- A terminal's record was empty in two runs for a cause of my own (a session that is not in
  the foreground of its terminal lets go of it; then an end of input on a terminal ended
  the session at once); the lesson is the new bullet of `doc/claude/TEST_LESSONS.md`. No run
  stood at a dialog, and none ended at its `timeout`.
- Files named `*~.sch`, `*~.sym` or `*_unsaved_2*` in the copy: none at the end. `git status
  --short`: the nine changed files and the five new ones named at the top, nothing else.
  Nothing was committed; no copy of a tree was made (one more bench copy, `reh/bk`, was made
  with `cp -rp` of the bench's folder).
- The shared session logs at the end: the newest `/tmp/Xschem.log*` are `/tmp/Xschem.log.5`
  (the 14th, 15:29:00, the start named above) and `/tmp/Xschem.log.3` (the 13th, 19:49:04).
  The `Xschem.log*` files my rehearsals wrote in `/home/analog/t14/u` (ten names, used over
  and over) were removed by their full names, and that folder is empty.
- `/tmp/xschem_emergencysave_*`: 3042 before the family run (15:33:48), 3294 at 17:36;
  other sessions run suites on this machine too, and which share is this pass's was not
  measured. None was removed.
- `df -h /mnt/c`: 117G free at the end. No process of this pass was left running.
- The piece at the level stack: started 17:40:45 by `date`. One more build (`make_r2.log`,
  17:46:57, rc 0). The guard waited 300 s before the run on the copy as it stood (the load;
  `logs/r2.guard`); no other start of this piece waited there (`logs/final_r2.guard` is empty). The files as they stood before the piece are kept in
  `work/before_r2/` of my folder. My temp folder was empty again at the end, and no process
  of mine was left running.

## Last pass

After the closing read of the repair pass (`/home/analog/gbs15/driver/verify14_U2.md`: 0 HIGH,
0 MEDIUM, 5 LOW; the rule holds on every road driven) and the driver's four rulings
(`/home/analog/gbs15/R14/rulings14_U2.md`; nothing in them is answered by the user). Same
copy, uncommitted on `330153c7f`. Started 18:56:48 by `date`.

### Ruling 1: the file a save left is work not yet asked about for every window and session (BUILT)

`save_backup_done()` (`src/save.c`), its branch for a file that is left because no copy can be
made: the file gets a time one second after the saved cell's
(`backup_left_gets_save_time()`, new: `utime()`, the time of reading kept, the bytes never
opened for writing), and the window's note of the file it left (`xctx->backup_left_st`) is
taken after that, so the window still knows the file. Nothing else changed in C. The rules
that exist do the rest: `backup_aside_due()` finds the file newer than the cell in another
tab and in the next session; `::xschem_recover_backup` finds it newer at a start and at an
open. Where the time cannot be set nothing else is done; the cause "every kept name of the
file's time is taken" is left out (card L-C2). `::autosave_left_words` (`src/xschem.tcl`)
takes a fourth argument and ends with one more sentence when the time was set (card L-C3);
`::autosave_left_say` passes it (`::autosave_left_timed`, set by the save).

Rows of `test_autosave_file_not_this_windows_2300`, group "S, the file a save left, for
another tab and the next session" (the closing read's probe beside each):

| row | what | on the copy as it stood | now |
|---|---|---|---|
| `U2300-S25` (X4) | a second tab of this session on the sheet after the save, one edit there | `{1 0 0 {} 0}`: the file not newer, written over, nothing said | `{1 1 1 {} 1}`: newer, the earlier bytes held, the edit refused with the sentence |
| `U2300-S26` (X3) | the question that a start and an open ask | `{{} 0 1 0}`: not asked | `{{{Recover unsaved changes?}} 0 1 0}`: asked |
| `U2300-S27` (the next start on the look card's bench) | a session of its own, the folder taking files again, one edit with the autosave on | `{0 0}`: nothing kept, the file written over | `{1 1}`: the earlier work whole in one kept file |

Red on the copy as it stood (the binary of 17:46:57): `3 check(s) FAILED (43 passed)` with no
display, `3 check(s) FAILED (46 passed)` on the display, those three and no other
(`logs/r3_stood_2300_nogui.txt`, `r3_stood_2300_disp.txt`). What stays, unchanged and green:
`U2300-S7`, `S8`, `S8d`, `S13` to `S17`, `T1` to `T19`, and issue 2291's rows (2290).

The sentences this window says at such a save, read against the code as it is now: the
save's sentence says "left it as it is" and, where the time was set, says so in its last
sentence (card L-C3); its status line (`Save left the autosave file: it holds earlier
unsaved work. ...`) holds; "this window keeps no autosave file of this sheet until that file
is moved away or removed" holds for every cause (the cause for which it would not is left
out, card L-C2); the refused edit's sentence is card L-C4.

### Rulings 2 and 3: papers

Issue 2300: the Limit about a file whose bytes were changed says the one shape where it does
not hold (other bytes of the same size written in place, the time put back whole; a file
system whose times carry no fraction of a second: read in the code, not measured); "(as first
built)" and "the second reader's probe" are gone (the date and what was measured stand in
their place); what the code does now for the file a save left, its three new Limits, and
Open 9 (`open=9` in the stamp). This receipt: the first part says what the code does now in
the two places the closing read named ("Rows, and how each was seen red"; "What was
measured"); the C sentence of `level_backup_return()` is in the list of the sentences that
name File > Open, with its reason for staying; the two lists of cards stand under one
heading, `## Cards`, with this pass's own; the card R-C3 says what is true now.
`doc/claude/TEST_LESSONS.md` gains one bullet nobody asked for (a row that takes every kept
name of one time stands on that time; a row on the words of a way up accepts `window` or
`tab`); no suite opens that file (its name stands in comments of suites only).

### Ruling 4: one group of rows for the two cases of the level piece that no row covered

In the group "T, a level the window went down from": `U2300-T20` (the closing read's L4: the
bench's file touched while the window is in the block, then a discard from inside the block,
the question about unsaved data answered OK: the file is removed as the window's own; its
question needs a display, so the row is a `skip:` with none) and `T21` (L5: the bench's file
replaced by a new file, another inode, with the same bytes: the way up silent, the next edit
keeps nothing aside). Both are green on the copy as it stood (they pin the piece of the
repair pass). `U2300-S24` stays as it is (seen red in a scratch copy of the suite only).

### The look card

`/home/analog/gbs15/R14/U/U_look.md`: step 16's line carries its new last sentence, and a new
step 18 (a plain start after step 17: the start asks `Recover unsaved changes?`).
Rehearsed on the build of 19:05:04 at 1366x768, off screen, on a fresh copy of the bench
(`reh/bn`), in the user's form (`./sky130A/run.sh ... --norecent`), runs `r1` to `r3` between
19:19 and 19:20 by `date` of the 14th (`reh/logs/r1.txt` to `r3.txt`, `tty_r2.txt`): step 16
(the save in a folder that takes no new file): the status line reads `Save left the autosave
file: it holds earlier unsaved work. Copy it elsewhere to keep that.`; the line with its new
last sentence is in view in the Command window and stands once in the terminal's record;
`tb_bandgap~.sch` is one second newer than `tb_bandgap.sch` afterwards (its bytes were not
compared in the rehearsal; row `U2300-S25` does that). Step 18 (a plain start after step 17): the box `Recover unsaved changes?` is on the
screen 0.8 s after the start, whole on the screen, with the text and
the detail as the card quotes them and the buttons Yes, No, Cancel; `Cancel` pressed; the tip
of the day comes after it; the bench is as saved (not modified), `tb_bandgap~.sch` is still
in the folder; Quit asks nothing; rc 0. NOT rehearsed on this build: steps 1 to 15 and 17
(the two whole runs of the card, 18:16 to 18:20, are of the build of 17:46:57, and the last
change touches only the branch step 16 takes), step 18 at 1920x1080, a real click, the user's
screen.

### The suites, the lists, the stamps (this pass's last state)

Build: `make_r3.log`, serial, rc 0 at 19:05:04, 2131024 bytes, no warning; `make -q -C src`
answers 0. `final_runs_r3.sh r3`, one suite at a time behind the guard (logs
`logs/final_r3_{nogui,disp,logdir}.log`):

| suite | `--nogui` / display / `--logdir` |
|---|---|
| `test_autosave_file_not_this_windows_2300` | ALL PASS 46 / 49 / 50 checks |
| `test_quiet_load_notes_file_time_2301` | ALL PASS 9 / 9 / 9 |
| `test_start_offer_not_given_up_2290` | ALL PASS 30 / 46 / 46 |
| `test_startup_quiz` | ALL PASS 781 / 866 / 866 |

The family on the display arm (`run_list_r.txt`, the same suites as in the repair pass):
121 PASS, 0 SKIP, nothing else, ended 19:17:29. (`--nogui` ended 19:05:41, `--logdir`
19:19:32.) `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14u` and `tclsh
tests/headless/issue_stamp.tcl`: `terminators: 2 (want 2)`, `hcases: 565 entries ... dups=0`, `dcases: 548 entries ...
dups=0`, `quiz: complete=1 questions=584 dups=`, `stray entries outside the lists: 0`;
`ISSUE-STAMP: ok (0 problems)` (both run again at 19:23 after the last change to a paper
they read).

### What is not built or not measured in the last pass

- The cure where the time cannot be set (another user's file, a file system that refuses):
  read in the code, not measured; the Limit says what happens there.
- The cause "every kept name taken": left out (card L-C2); the Limit names what was measured
  before the cure (a second tab, the question, the next start).
- This window's own doors after such a save on a display (card L-C5): not driven by me; the
  second closing read drove them (see "After the second closing read" below).
- A second WINDOW (not a tab), and a start WITH a display by a row (the look card's step 18
  stands in).
- The family with no display and with a session log was not run again after this pass's
  change; the full regression is the driver's.

### About my own runs in the last pass

- Started 18:56:48 by `date`. Green on the item's three suites (three arms) and on the
  family's display arm at 19:19:32 (the end of the last arm), 22.7 minutes after the start:
  inside ruling 1's bound of 40 minutes of work, so nothing came out. The guard waited 0 s in
  this pass (`logs/r3.guard` and `logs/final_r3.guard` are empty). This section written at
  19:24:09.
- Two builds, serial, through the guard: at 19:01:55 (the cure with the time given for every
  cause; replaced, its log written over) and at 19:05:04 (`make_r3.log`, the one that
  stands). Between them two runs of suite 2300 and one of 2290 were red with the first form
  of the cure (card L-C2); their records were written over by the next runs of the same
  names.
- Every start of this pass carried `TMPDIR=/home/analog/t14/u`; none wrote a
  `/tmp/Xschem.log*` (the newest there is still `/tmp/Xschem.log.5` of 15:29:00, untouched).
  Nothing under `/tmp` was removed by me (`/tmp/xschem_emergencysave_*`: 3879 at 19:23,
  other sessions run too). My temp folder held three session logs of the rehearsal
  (`Xschem.log`, `Xschem.log.1`, `Xschem.log.2`), removed by their full names at the end.
- One more copy of the bench for the rehearsal (`reh/bn`, by `cp -rp` of the bench's folder,
  in my folder). The files as they stood before this pass are in
  `/home/analog/gbs15/R14/U/work/before_r3/` (the way back of ruling 1: copy `save.c`,
  `xschem.tcl` and the suite from there WITHOUT `-p`, so that `make` sees them, and build).
- Nothing committed; no agent started; no `kill`; nothing refused by a permission check; no
  process of mine left running. `df -h /mnt/c`: 117G free.

### After the second closing read: three points

The second closing read of the last pass (`/home/analog/gbs15/driver/verify14_U3.md`: 0 HIGH,
1 MEDIUM that is older and has two more roads since the last pass, 2 LOW; the cure of ruling
1 holds on every road it drove) and the driver's three rulings of 14 December 2026 on it
(nothing in them is answered by the user). Started 19:46:26 by `date`.

**Point 1 (the MEDIUM), BUILT, one place.** `::xschem_recover_backup` (`src/xschem.tcl`): `Yes`
about an autosave file that is there and cannot be opened for reading loads nothing; the
sheet stays as it was, the answer is not noted (card L-C7), and one line says so
(`::backup_offer_unread_say`; `::backup_offer_can_read`). No C changed: no build, and `make -q
-C src` answers 0. Green on suite 2300 on two arms at 19:49:22, three minutes after the
start, inside the bound of 20 minutes; so the other way (the cause `keep-unread` keeping its
time) was NOT taken and that cause still gets the save's time. Rows of
`test_autosave_file_not_this_windows_2300`, group "S, Yes at the question about a file that
cannot be read":

| row | what | on the copy as it stood | now |
|---|---|---|---|
| `U2300-S28` | after a save that left a file of mode 000, the question answered Yes | answer 1, the sheet not the cell's (V1 gone), marked unsaved, no line; on the display the alert as well | answer 0, the question and nothing else put up, the cell's devices, not marked, the file there, the line said once |
| `U2300-S29` | then File > Save's command | `{0 0 0 {}}`: the cell written over, the autosave file gone | `{1 1 1 {}}`: the cell as saved, the file there with the earlier bytes |
| `U2300-S30` | then the file made readable and the question again, Yes | `{{} 0 0 0 0}`: nothing to ask about | asked, the earlier work is the sheet, marked unsaved |

Red on the copy as it stood: `3 check(s) FAILED (46 passed)` with no display and `3 check(s)
FAILED (49 passed)` on the display, those three and no other (`logs/r4_stood_2300_nogui.txt`,
`r4_stood_2300_disp.txt`). The count of the line ("said once") joined `S28` after that red
run. The group records the alert of a failed load instead of showing it (the product's alert
puts up a window on a display and waits unless its caller asks otherwise; it was not let
through to see which).

**Point 2 (LOW, papers).** Issue 2300's Limit and card L-C5 said that a Reload asks after
such a save. It does not; only an open of the same sheet by a hand asks. Both corrected.

**Point 3 (LOW), as built.** One Limit line in issue 2300: at that open, after Cancel, and
after No where the folder refuses the removal, this window's first edit writes over the file
in place, as the box's own words say.

**The figure.** The box's position is gone from this receipt and from the look card (my own
record holds two positions of the box, at its first sight and at the press; the closing read
measured the first).

**The look card** gained no step: none of its steps has a file that cannot be read. The new
line was NOT rehearsed in the user's form on a display; row `U2300-S28` runs on the display
arm through the question's own proc.

**Runs** (`final_runs_r3.sh r4`, one suite at a time behind the guard; logs
`logs/final_r4_{nogui,disp,logdir}.log`):

| suite | `--nogui` / display / `--logdir` |
|---|---|
| `test_autosave_file_not_this_windows_2300` | ALL PASS 49 / 52 / 53 checks |
| `test_quiet_load_notes_file_time_2301` | ALL PASS 9 / 9 / 9 |
| `test_start_offer_not_given_up_2290` | ALL PASS 30 / 46 / 46 |
| `test_startup_quiz` | ALL PASS 781 / 866 / 866 |

The family on the display arm, run though no C moved (`run_list_r.txt`): 121 PASS, 0
SKIP, nothing else, ended 20:01:28. (`--nogui` ended 19:50:00, `--logdir` 20:03:31.)
`tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14u` and `tclsh
tests/headless/issue_stamp.tcl`, run after the last change to a paper they read:
`terminators: 2 (want 2)`, `hcases: 565 entries ... dups=0`, `dcases: 548 entries ...
dups=0`, `quiz: complete=1 questions=584 dups=`, `stray entries outside the lists: 0`;
`ISSUE-STAMP: ok (0 problems)`.

**Not measured here:** the line in the user's form on a display; File > Open's own dialog
after the file is made readable (row `S30` calls the question's proc); `No` about a file
that cannot be read (as it was); `xschem load_backup` by a script about such a file (as it
was: a Limit in issue 2300); the family with no display and with a session log.

**About my own runs here.** The guard waited 0 s (`logs/r4.guard`, `logs/final_r4.guard` and
`logs/last_r4.guard` are empty). After the runs above one comment of suite 2300 was reworded,
and the suite was run again alone on the three arms (`logs/last_r4_2300.log`: 49 / 52 / 53
checks, ended 20:03:56). Every start carried `TMPDIR=/home/analog/t14/u`; that folder is
empty; no `/tmp/Xschem.log*` was written (the newest is still /tmp/Xschem.log.5 of 15:29:00, untouched); nothing
under `/tmp` was removed by me (`/tmp/xschem_emergencysave_*`: 4008 at 20:04:10, other
sessions run too). No build (no C changed). The files as they stood before these points are
in `/home/analog/gbs15/R14/U/work/before_r4/`. Nothing committed; no agent started; no
`kill`; nothing refused by a permission check; no process of mine left running. `df -h
/mnt/c`: 117G free. Written at 20:04:10 by `date`.

## Gaps I know of

- The look card's step 4 (File > `Quit Xschem` and its question) and a real click were not
  rehearsed; the user's own screen was not used. At 1920x1080 the card was typed on the build
  before the last one only (the last build added one line in `compile_font()`, two `#ifdef
  __unix__` and comments). (Since the repair pass: the card was written anew and rehearsed
  whole at both screens on that pass's build, Quit and its question with it; a real click
  and the user's own screen still were not used. And see the repair pass's own list of what
  is not built, above.)
- `keep-full`, `keep-long`, `keep-unread` at a SAVE are not forced by a row (the cause's words
  come from the helper the edit's refusal uses, whose rows are issue 2291's).
- Thing 3's two side effects are pinned by rows on both arms, not looked at on a screen.
- A file system that gives a file another time or another inode after the write (a sync
  tool) would make every edit keep a copy: not measured, written as a limit.

## Findings

None of the code before on this item's road beyond the three the cards name.

## What the driver must decide

Each is a card above ("Decisions that are the user's"); nothing here is answered by the user.

1. **U-O2**: a save REMOVES the file after it kept the copy. The brief's letter ("removes
   afterwards only a file that is this window's own") is the other way: copy made, file left.
2. **U-O3**: a save still removes, with nothing kept, a file the first edit would not keep
   (older than the cell, empty, held by another tab of this session).
3. **U-O4 with U-C1**: thing 3 is the window's one time, noted in `load_schematic()` at every
   load: after a quiet walk the sheet is marked changed at the pointer's motion and File >
   Save asks `Has been changed since opening`, as after a hand's load; one line in
   `compile_font()`.
4. **U-O5**: TURNED in the repair pass (`## Repair pass`, thing 2): where no copy can be made
   at a save the file is left, and nothing of this window touches it until it is moved away
   or removed.
5. **U-O7 and U-O6**: two sessions in turns make one kept file and one sentence a turn; a
   Save as onto another cell asks about that cell's autosave file.
6. **Repair pass, R-C2**: built on the driver's ruling (`## Repair pass`, "One more piece");
   R-C7 confirmed by the driver as built.
7. **Repair pass, R-C1 to R-C11**: the confirm cards and the driver's rulings of 14 December
   2026 on them (`## Cards`; the Limits under `## Repair pass`).
8. **Last pass, L-C1 to L-C6**: the choices the four rulings do not spell out (`## Cards`),
   above all L-C2 (the cause "every kept name taken" keeps the file's time) and L-C5 (after
   such a save an open of the same sheet by a hand asks in this window too; a Reload does
   not).
9. **After the second closing read, L-C7 to L-C9**: Yes about a file that cannot be read is
   not noted as an answer; the line names the cure; it is said in the Command window and on
   the status line (`## Cards`).

The look card `/home/analog/gbs15/R14/U/U_look.md` is the driver's to file (`owed.sh add
look`); this builder filed nothing in the ledger.
