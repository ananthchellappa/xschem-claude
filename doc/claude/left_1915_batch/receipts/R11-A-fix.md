# R11-A: two tabs on one bench: the save asks when another tab of this xschem saved the file since this tab read it

Eleventh round, item A. This file holds PART 1 (issue **2096**, the two `ask` cards). Part 2
(issues 2097 and 2098) is built later in the same copy and adds its own heading below.

# PART 1 (issue 2096)

Tree `/home/analog/g11a` (a linked worktree, detached at `ce551a8a6`), uncommitted. Probes,
logs and the rehearsal: `/home/analog/gbs15/R11/A/` (`probe/`, `logs/`, `reh/`). The Before
build is `/home/analog/g11o` (read-only, same commit): this copy's probes and suite were run
against its binary with `XSCHEM=/home/analog/g11o/src/xschem` (that binary reads its own
Tcl).

## Procs and C functions changed or added (full names, for the join)

C, `src/save.c`:
- `save_schematic()`: in its "same filename" arm, the `Save anyway?` return sets
  `save_was_declined`; one new `else if` arm under it asks the new question
  (`save_saved_elsewhere_ask`) and answers 0 with `save_did_fail = 3`; after `/* update time
  stamp */` one line, `save_tell_other_tabs(schname);`.
- `save_tell_other_tabs()` (new, static), `save_schematic_declined()` (new), the static
  `save_was_declined`, all right after `save_schematic_failed()`.
- `load_schematic()`: one line after the `time_last_modify` lines of the named-file arm and
  one in the no-name arm: `xctx->sch_saved_elsewhere[xctx->currsch] = 0`.
- `load_backup_as_1()` (static): a local `told`, one line before its `load_schematic()` call
  and one after `annot_show_backup_load(0);`.
- `backup_holder_saved_elsewhere()` (new, static), right before `load_backup_as_1()`.
- `level_backup_return()`: a local `told`, and one line in its `if(ok)` block.
- `backup_note_identity()` (static): one `else if` after its `if(c != xctx &&
  c->sch_backup_tab[i] != 3)` block.

C, `src/actions.c`: `copy_hierarchy_data()`: one `if` after `level_backup_copy_to(to, from, i);`
(the levels above the sheet on screen take what the source was told).
`go_back()`, `save()`, `save_schematic_asked()`, `descend_schematic()` are NOT changed.

C, `src/scheduler.c`: `xschem_cmds_s()`, the `save` arm: `save_schematic_declined(1);` before
`saved = (save(0, fast) == 1);`, and the log line `if(!fast) log_action("xschem save");` is
now the `else` of `if(save_schematic_declined(1)) { ...comment... }` (the line itself is
unchanged: row S1 of `test_selflog_grep_guard` pins it).

C, `src/callback.c`: `handle_key_press()`, the Ctrl-s arm: the same two changes around
`save(0, 0);` and `if(!xctx->readonly) log_action("xschem save");`.

CHANGED AGAIN IN REPAIR PASS 1 (see `## Repair pass 1`): `save_schematic()` (the same-name
arm rewritten: the new question first, the older box under it with its mark for Escape and
`save_did_fail = 4`; a local `over`), `save_tell_other_tabs()` (a second argument `over`, and
the mark of the other tab: BOTH TAKEN OUT AGAIN in the closing pass), `xschem_cmds_e()`'s `edit_file` arm in `src/scheduler.c` (new in
the pass), `ask_save` (the pack order; the Escape arm reads `::ask_save_escape_is_no`; a new
arm on `::ask_save_return_is_no`), `save_saved_elsewhere_ask` (answers `unasked`; sets the two
marks), three quiz questions in place of one.

CHANGED IN THE CLOSING PASS (see `## Closing pass`):
- `src/save.c`: `save_tell_other_tabs()` has ONE argument again and is, line for line, the
  first cut's (`/home/analog/gbs15/R11/snap_A1/src/save.c`); `save_schematic()`: the call is
  `save_tell_other_tabs(schname);` again, and under it one block `if(over) { ... }` that says
  the note (`save_over_other_tab_say`) and writes it to the session log as a comment
  (`log_action_noecho`), keeping `actionlog_cmd_logged` and the Tcl result as they were;
  `save_schematic_failed_forget()` (new, after `save_schematic_failed()`).
- `src/actions.c`: `door_stop_begin()`, `door_stop_log()` (new, static, above
  `typed_load_asks()`); `ask_new_file()` (the two calls around its `save(1, 0)`);
  `clear_schematic()` (one call before `cancel=save(1, 0);`, one line after the typed line).
  `go_back()` is NOT touched.
- `src/xschem.h`: `extern void save_schematic_failed_forget(void);`.
- `src/xschem.tcl`: `save_over_other_tab_words`, `save_over_other_tab_say` (new, after
  `save_saved_elsewhere_ask`).
- `src/startup_quiz_bank.tcl`: the proof of `save-asks-after-another-tabs-save` quotes the
  function's one-argument line again.

C, `src/xschem.h`: `Xschem_ctx.sch_saved_elsewhere[CADMAXHIER]` (new field, after
`sch_backup_tab`); `extern int save_schematic_declined(int clear);`.

Tcl, `src/xschem.tcl`:
- `save_saved_elsewhere_words` (new), `save_saved_elsewhere_ask` (new), after
  `save_empty_over_design_ask`.
- `ask_save`: one `elseif` arm under `if {$cancel} { bind .dialog <Escape> ... }`: with two
  buttons and `::ask_save_escape_no` set, Escape answers No. Its argument list is unchanged.

`src/startup_quiz_bank.tcl`: one question, `save-asks-after-another-tabs-save`, topic `The box
Ask Save` (it held one question; the cap is six).
`tests/run_regression.tcl`: the suite in `hcases` and `dcases`, before
`test_no_untitled_litter`.
New: `tests/headless/test_save_asks_after_another_tabs_save_2096.tcl`,
`doc/claude/issues/2096-*.md`.

## Join (for items B, C, E, X and for part 2; the state after the closing pass)

**The question.** Proc `save_saved_elsewhere_ask {f}` (words: `save_saved_elsewhere_words {f}`),
called from ONE place, `save_schematic()` (`src/save.c`), only with a display, whenever the
level's note `sch_saved_elsewhere` is set and the file is there, WHATEVER the file's time. It
answers `yes`, `no` or `unasked` (not a hand: a file read as a script, a `--pipe` session);
on `unasked` the older test on the file's time runs as before. The box is `ask_save $msg 0`
(two buttons) with two marks set for the length of the call: `::ask_save_escape_is_no` and
`::ask_save_return_is_no`. Its exact words, for `tb.sch`:

    Another tab or window of this xschem has saved 'tb.sch' since this tab read it.

    Save this tab's sheet over it?

    No leaves the file as it was saved there and this tab's sheet as it is; File > Save as then writes this tab's sheet under another name.

The Command window after a No (`note`):

    Not saved: another tab or window of this xschem has saved 'tb.sch' since this tab read it. The file is as it was saved there, and this tab keeps its sheet. To keep both, save this tab's sheet under another name (File > Save as).

**What each answer leaves.**
- `Yes` (the button, the key `y`): `save_schematic()` goes on as for any save; after the write
  `save_tell_other_tabs(schname)` takes this tab's note off and tells the other tabs (it sets
  `sch_saved_elsewhere` and NOTHING else: the mark of the other tab that repair pass 1 built
  was taken out in the closing pass), and ONE note is said: Tcl `save_over_other_tab_say {f}`
  (words: `save_over_other_tab_words`) to the Command window, and the same words as a comment
  in the session log, written by `save_schematic()` with `log_action_noecho()` and with
  `actionlog_cmd_logged` put back, so that the door's wrapper still writes the door's own
  line. `xschem save [asked]` answers 1. The note's words, for `tb.sch`:

      Saved over what another tab or window of this xschem had saved in 'tb.sch'. A tab or window that still shows that sheet holds it in its window alone: closing it, or a Quit, may not ask about it. File > Save as there keeps it under another name.

- `No` (the button, `n`, Return, Escape, the corner, an answer given after another window
  came in front): `save_schematic()` answers 0, `save_schematic_failed()` answers 3,
  `save_schematic_declined()` answers 1 until the dispatcher's `save` arm, the Ctrl-s arm or
  the `edit_file` arm has read it. `xschem save [asked]` answers 0; `save()` answers -1 to a
  door that asked; `hierarchy_ask`, `hierarchy_carry_saves`, `hierarchy_carry_drops`,
  `quit_carry` and `go_back()` read that as they read any save that did not happen (they are
  NOT changed). The sheet, its `*`, its autosave file, its undo list and its selection are as
  they were; nothing was written.
- **The older box** (`Has been changed since opening.` / `Save anyway?`) is asked only when
  the new question was not (no note, or `unasked`) and the file's time differs. Around its
  `ask_save` call `save_schematic()` sets `::ask_save_escape_is_no` (Escape is `No` there).
  Its `No` now sets `save_did_fail = 4` and `save_was_declined`: `save()` answers -1 to a door
  that asked, so File > `Clear Schematic` and File > `Open` stop.

**`save_schematic_failed()`**: 1 a write that failed, 2 the empty-sheet question's No, 3 the
new question's No, 4 `Save anyway?` answered No. 0: nothing was to do.

**For item X (forms keep their buttons in view): DONE HERE for `Ask Save`, do not do it
twice.** In `ask_save` the buttons' row `.dialog.f1` is packed FIRST, `-side bottom`, and the
label after it: a box dragged to its least height (`wm minsize` 360x110) keeps its buttons
and cuts its text. Row B4 (the ten-line box), B5 (a door's box). `wm minsize` is unchanged.

**For part 2.**
- Issue 2098 (the autosave file after a `No`): a Quit stops in `quit_carry` at
  `hierarchy_carry_saves` answering 0. `save_schematic_failed()` is 3 or 4 after a `No` at
  either box. The same hole stands after a `No` at Ctrl-w, Ctrl-s and File > `Save` on the
  first card's first road, not only at a Quit (the reader's F5, `Av/logs/r1s.txt`,
  `r1a2.txt`: the tab stands with its `*` and its carried bench and no `tb~.sch`, because
  the first tab's save removed it): the ruling gives it to part 2's brief.
- After a `No` under Ctrl-w pressed in a block the tab stands on the BENCH (the close walked
  up to save it): the reader's F8, in the issue's Limits. The ruling: if part 2's way-down
  step can put the tab back in the block after a `No`, part 2 does it.
- Issue 2097 (the way down): `xctx->sch_saved_elsewhere[]` is index-by-level;
  `descend_schematic()` and `go_back()` need no line for it: the level's entry stays while
  the window is below, `load_schematic()` takes it off whenever the level's sheet is read
  anew, and `load_backup_as_1()` / `level_backup_return()` put it back when the level comes
  back from its file or its bytes. A way-down change that makes a level come back without a
  load must carry the note as `level_backup_return()` does.

**For E** (what is given up before a box; `go_back()`). `go_back()` is NOT changed. The
question is asked inside `save_schematic()`, that is AFTER `save_schematic_asked()` has given
up what was in hand; a `No` then leaves the sheet without it. At the way up `save_ok` is 0
and `go_back()` says its own line after mine; read together in the user's form
(`logs/reh_p1366.txt`):

    Not saved: another tab or window of this xschem has saved 'bandgap.sch' since this tab read it. The file is as it was saved there, and this tab keeps its sheet. To keep both, save this tab's sheet under another name (File > Save as).
    Not going up: 'bandgap.sch' was not saved, and its unsaved edits are still in the window. Save it under another name (File > Save as), or go up again and answer No to drop the edits.

Both name File > Save as; they do not contradict. FOR E, OLDER, NOT MINE TO CHANGE: after that
`No` at Edit > `Pop` the session log holds the live line `xschem go_back` (the menu's wrapper
writes it because `go_back()` returned before its own `log_action`), though the way up was
not made; the same after `Save anyway?` answered `No` and after a save that failed there. A
replay then goes up. The cure is one comment line in `go_back()`'s `save_ok == 0` branch
(`log_action("# not going up: xschem go_back")`), which is E's function this round.

**For C** (the words of Quit's question, the guard under a Quit's form). This question is not
one of Quit's own: it comes in Quit's second pass (`quit_carry`), from the save. It names the
file, not the tab. A guard that keeps other doors out while a Quit's form waits must let
`ask_save` through. One bench in two tabs with an edit in each, `Yes` at every box: three
boxes (C's question twice, this one once) and xschem ends (row Q1; a neighbour's change to
Quit's look-again loop must keep it green).
C must not set `::ask_save_escape_is_no` or `::ask_save_return_is_no`.

**For B** (words at the way down and at an edit in a second tab; two spellings at the
silent close). `load_backup_as_1()` gained a local and two lines: the second must stay right
after `annot_show_backup_load(0);`, before `backup_note_identity(bak)` and `set_modify(1)`
run. `backup_note_identity()` gained one `else if`. Two spellings go through
`backup_same_file()`.

**What a neighbour must not change.** In `save_schematic()`: the new question FIRST, the
older box under `if(!asked && ...)`, both inside `if(!stat(...))`, each `No` setting
`save_was_declined` and its `save_did_fail`; `save_tell_other_tabs(schname)` and the note after the
write that worked. The two lines in `load_schematic()`. In `ask_save`: its two arguments
(suites stand in for it with two), the pack order, the line `bind .dialog <Return>
{ask_save_key .dialog.f1.b1 %K %t 0}` (a quiz proof and every other box need it; this box
rebinds Return after it), the two arms on the marks. The text of the two log lines
`if(!fast) log_action("xschem save");` and `if(!xctx->readonly) log_action("xschem save");`
(`test_selflog_grep_guard`).

**The stopped doors and the session log (closing pass, C2).** `clear_schematic()` and
`ask_new_file()` (`src/actions.c`) each call `door_stop_begin()` before their `save(1, 0)` and
`door_stop_log("<the door's line>")` when it answers -1 (both new, static, above
`typed_load_asks()`): a comment in the log in place of the wrapper's live line. `go_back()`
is not touched (my P1 stays E's). `save_schematic_failed_forget()` is new in `src/save.c`.

**Rows a join must keep green**: every `A2096-*` row; the suite stands in for `ask_save`,
`alert_`, `tk_messageBox`, `ciw_echo`, `load_file_dialog`, `edit_file` (one row) and `exit`.
A neighbour that rewords `Schematic "<cell>" has unsaved changes.` or `save file?` does not
touch this suite; one that rewords `Has been changed since opening.` or `Save anyway?` turns
rows X1 and B7.

## What is built

**What the user saw and why (by function).** Two tabs of one xschem on one bench each hold a
sheet of their own; `save_schematic()` writes the sheet of the tab that saves. Its one guard
was the box `Has been changed since opening.` / `Save anyway?`, which compares the file's
time in whole seconds with `xctx->time_last_modify`. Nothing changes another tab's
`time_last_modify` at a save (`save_schematic()` sets only the saver's), so that box does come
for a tab that read the file a while before the other tab's save. It does not come:
- when the tab took the time anew without reading the file: `load_backup_as_1()` sets
  `time_last_modify` to the file's time of that moment for a level that shares its line of
  edits with another tab (`sch_backup_tab[]` 3) and for a sheet taken from another tab's
  file. That is the way up the close of a block's tab makes (`hierarchy_carry_saves`): the
  first card's second road, at any pace;
- when the other tab's save falls in the second the tab knows.

**Today, measured first** on the unrepaired build (`XSCHEM=/home/analog/g11o/src/xschem`,
display arm, probe `/home/analog/gbs15/R11/A/probe/t1.tcl`, log `logs/t1_today_gui.log`; the
same probe on the changed build: `logs/t1_after_gui.log`). "Apart": the bench file is 100 s
old when the tabs take it. "One second": after the other tab's save the file gets the time
it had before (what two saves in one second leave; no race with the clock).

| road | before | after (repair pass 1) |
|---|---|---|
| card 1, road one (tab 2 stays up on the bench), apart | the door's question, then `Save anyway?` | the door's question, then the new question |
| card 1, road one, one second | the door's question; `Yes` wrote R1 back | the door's question, then the new question |
| card 1, road two (tab 2 goes down again), apart AND one second | the door's question; `Yes` wrote R1 back | the door's question, then the new question |
| card 1, road three (no save in tab 1) | nothing asked, the tab closes; the autosave file holds the older bench | the same (issue 2097, part 2) |
| card 2 (both edited), tab 1's File > Save, apart | `Save anyway?` | the new question |
| card 2, one second | nothing; tab 1's sheet written over tab 2's save | the new question |
| one tab, the file changed by another program | `Save anyway?` | `Save anyway?` |

So the cards' `Today` ("nothing says that the file was saved meanwhile") holds at any pace on
road two only; on road one and on the second card a hand that saved a while later was asked
`Save anyway?`, a box that does not say who changed the file. The first cut left that box
there ("apart": the same); by ruling R1 of the repair pass the new question now comes
whenever the session knows that another tab saved the file, and the older box only for a
change no tab of this session is known to have made.

**What changed.** The session's own record: `Xschem_ctx.sch_saved_elsewhere[level]`, 1 when
another tab or window of this xschem has saved that level's cell file since this window read
it (the sheet on screen is level `currsch`).
- set: `save_tell_other_tabs()`, called by `save_schematic()` after a write that worked, for
  every other context and every level `<= currsch` whose `sch[]` is the saved file
  (`backup_same_file()`: issue 2041's test, two spellings are one file); it takes the
  saver's own off.
- taken off: `load_schematic()`, whenever a sheet is read at that level (the netlisters' walks
  load one level further down, so the sheet on screen keeps its note: row M1).
- kept: `load_backup_as_1()` and `level_backup_return()` put it back after their load, because
  the level comes back from its autosave file or from the bytes kept, not from the cell.
- handed on: `backup_note_identity()` gives a level that shares the line of edits the note of
  the tab that has just written the file (that level will take this file at its way up: row
  M5, the other tab's later sheet is not older); `backup_holder_saved_elsewhere()` gives a
  tab that takes another tab's file that tab's note (row M8); `copy_hierarchy_data()` copies
  the notes of the levels above into a door's tab.
- asked: `save_schematic()`, in the arm of a save under the same name, FIRST and only for a
  file that is there: Tcl `save_saved_elsewhere_ask` (box `Ask Save`, two buttons). `no`:
  answers 0 with `save_did_fail = 3`, nothing written. `unasked` (not a hand), or no note:
  the older box, when the file's time differs.
- the log: a save answered No at either box is the comment `# not saved, answered No: xschem
  save` (`save_schematic_declined()`), at the dispatcher's `save` arm and at Ctrl-s.

**What a designer notices** (the user's start line on a scratch copy of the bench folder
`tb_bandgap`, a copy of the user's settings, the Tip of the day up, 1366x768 and 1920x1080,
openbox; `reh/reh.sh`, `reh/reh1.tcl`, logs `logs/reh_a1366.txt`, `reh_b1920.txt`,
`reh_c1366.txt`; the doors by menu entry and by the Ctrl-w key on the drawing window, the
boxes read and answered by their own buttons, Escape and corner; the two deletions and the
tab switches by command):
- V5 deleted; File > `Open selected schematic in new window` on x1 (`Already open`, OK); the
  new tab goes up (it shows the bench without V5, `*`); tab 1 deletes V4 and File > `Save`.
- ROAD ONE, tab 2 still on the bench, Ctrl-w: `Schematic "tb_bandgap.sch" has unsaved
  changes.` / `Save changes before closing?`, Yes; then `Schematic file: <path>` / `Has been
  changed since opening.` / `Save anyway?` (the older box: the saves lay seconds apart), No:
  the tab stays, the disk holds V4 deleted.
- ROAD TWO, tab 2 goes down into x1, Ctrl-w, Yes; then the new box, 457x215 at +412+352 on
  1366x768 (+966+352 on 1920x1080), in front, holding the keyboard and the grab, the Tip of
  the day behind it; ten lines of text, `Yes` and `No` at y 550..579. Escape, the corner and
  `No` each: the tab stands on the bench (the close walked up) with V4 and its `*`, the disk
  holds V4 deleted, the Command window says the `Not saved:` sentence (and under it the log's
  line `# not saved, answered No: xschem save`).
- The same with `Yes`: the bench is written as tab 2 has it (V4 back, as the user said), the
  tab closes, tab 1 comes in front and reads `*` (its file changed under it); its next File >
  `Save` asks `Save anyway?`, No: nothing written.
- THE CURE THE BOX NAMES, followed right after a No (`reh_c1366.txt`): `xschem saveas
  <folder>/tb_other.sch schematic` answers 1, the tab is `tb_other.sch` with no `*`, the bench
  on the disk is as tab 1 saved it, no autosave file is left beside it; one more File > `Save`
  there asks nothing.

**States beside the cards** (probe `probe/t2.tcl`, log `logs/t2_after_gui.log`, the fixture of
the suite, as a hand): the autosave OFF in the second tab: asked, No writes nothing (N1). The
second tab made read-only with its edit: not asked, the read-only sentence of issue 1950
(N2). The second tab with NO edit: Ctrl-s asks nothing and writes nothing; after an edit it
asks (N3). An edit made while the question is up (the stand-in deleted V1), Yes: the sheet as
it is at the write is written (N4). The file gone at that moment: not asked, the file is
made, as before (N5). Another tab in front while the question is up, Yes: nothing written,
the asking tab keeps its `*` (N6). Separate windows (tabs off): asked in the second window,
No and Yes as in a tab (N7). Twenty tabs: asked in the twentieth (N8). File > `Clear
Schematic` with `save file?` Yes and then No at the question: the sheet stays (N10). A move
under way at Ctrl-s: the move is given up before the question, as before every save a hand
asks for (`Move given up, as Escape does`), No writes nothing (N11). Not driven: a second
ASE-L session window, a campaign or `Re-run Point` under way (no code of theirs saves a
sheet: `grep 'xschem save' src/ase*.tcl` finds nothing); a sheet of a read-only library (a
read-only sheet is refused before the question: N2).

**Undo.** A `No` pushes and takes nothing: `u` brings back the device the tab deleted, `U`
takes it out again (row U1). A `Yes` is a save as any other.

**An older file / an older log.** No stored format changed. A session log written before
holds `xschem save` for a save answered `No` at `Save anyway?`; replayed, it writes as it
always did.

**Time and memory.** One `int` per level in each context (`CADMAXHIER` ints). A save that
worked makes at most two `stat` calls per level of every other tab; nothing is added to an
edit, a redraw or a load beyond one assignment.

## Rows and how each was seen red

`tests/headless/test_save_asks_after_another_tabs_save_2096.tcl`, in `hcases` and `dcases`
before `test_no_untitled_litter`. On the changed build: `--nogui` 4 checks, the display 53,
`--logdir` 56, all PASS (`logs/s2096_final_arm--nogui.log`, `s2096_final_arm.log`,
`s2096_final_arm--logdir.log`). On the unrepaired build (`XSCHEM=/home/analog/g11o/src/xschem`,
the same suite file; `logs/s2096_before_final_arm*.log`): the display 39 FAILED (12 passed),
`--logdir` 42 FAILED (12 passed), `--nogui` ALL PASS (4).
- RED on the unrepaired build: R1, R1w, R1y, R2, R2y, C1, C2, D1 to D8 and their `x` rows,
  D9, D9y, Y1, Y3, Y4, U1, M1, M2, M3, M4, M6, M8, M9, M10, S2, group B (aborted: no such
  proc), and with the log on L1, L2, L3.
- GREEN on both builds, as controls of what must not change: R3 (no save in tab 1: nothing
  asked), C3, Y2 (the tab that wrote last is asked nothing), O1 to O3 (the older box alone),
  M5 (the other tab's later sheet), M7 (a tab opened after the save), S1 (a script's save
  writes and answers 1, both arms), Z1, E1, E2.
- EACH LINE OF THE RECORD SWITCHED OFF IN TURN on the changed build (`probe/mut.sh`,
  `probe/mut.py`, `logs/mut.txt`; the copy built and the suite run on the display arm each
  time, the source put back and compiled again after it; the last build is the unchanged
  source, the suite green on it):
  | line switched off | rows that went red |
  |---|---|
  | the `else if` in `backup_note_identity()` | M5 |
  | `backup_holder_saved_elsewhere()` in `load_backup_as_1()` | M8 |
  | the line after the load in `load_backup_as_1()` | R2, R2y, M2, M3, M8, M9 |
  | the line of the named-file arm of `load_schematic()` | R3, C1, M3 |
  | the line in `copy_hierarchy_data()` | M9 |
  | the line in `level_backup_return()` | M10 |
  So M5, which is green on the unrepaired build (nothing asks there), was seen red for its
  own line. The first run of this check listed two rounds wrong: a source restored with its
  old time is not compiled again (`doc/claude/TEST_LESSONS.md`, section 6, the last bullet);
  the table is the run after that was cured.
- `skip:` lines: with no display the suite says `A2096-R A2096-C A2096-D A2096-Y A2096-O
  A2096-M A2096-B the question is asked only with a display`, `A2096-S2 ...` and `A2096-L1
  A2096-L2 A2096-L3 ...`; on the display arm without the log `A2096-L1 A2096-L2 A2096-L3`.
  The L rows ran on `--logdir` (the regression's display lane runs that way).
- The suite's polls: one, `box_poll` in group B. It notes what it saw before it acts, acts
  once and does not come again (it ends by its own count after 400 rounds and closes the box
  by its corner if a box it did not expect stands there).

## Decisions that are the user's

All of them are cards under `## Cards` below: four `delegated` (taken by the driver on the
user's behalf on 2026-12-09 and built), one OPEN (D5, withdrawn in the closing pass), two
`confirm`.

## Cards

Every card's steps start from the user's start line on a copy of the bench:
`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`.
THE COMMON STEPS (driven: `logs/reh_a1366r.txt`, `reh_fw1366.txt`; the deletions and the tab
switches by command there, everything else by menu entry, key and button): click V5, press
Delete. Click the block x1; File > `Open selected schematic in new window`; `OK` at `Already
open`. In the new tab: Edit > `Pop` (the bench comes, with `*`). Click the first tab; click
V4, press Delete; File > `Save`. Click the second tab.

**D1 (delegated, built; ruling R1; was confirm card 4): the question about another tab's save
comes at ANY pace.**
- Before the pass: with the two saves a while apart (a hand's pace) the box was the older
  `Schematic file: <path>` / `Has been changed since opening.` / `Save anyway?`, which does
  not say that another tab saved the file.
- Now: `Another tab or window of this xschem has saved 'tb_bandgap.sch' since this tab read
  it.` at any pace; the older box only for a change no tab of this xschem made.
- To try: the common steps; then, the pointer on the sheet, Ctrl-w; `Yes` at `Save changes
  before closing?`. The box that follows names the file and the other tab. `No`.
- The other option: the older box first when the file's time differs. Undo: the order of the
  two arms in `save_schematic()` (`src/save.c`).

**D2 (delegated, built; ruling R2; the reader's F1, older): `Save anyway?` answered `No` stops
every door.**
- Before: at File > `Clear Schematic` that `No` cleared the sheet and the edit was in no
  file; at File > `Open` the Load form came.
- Now: the sheet stays with its `*` and its autosave file, no form comes (door table
  `av/logs/dold_tabs.txt`, with windows `dold_win.txt`; rows X2, X3).
- To try (one tab; the file must change outside xschem): open the bench, click V5, press
  Delete; in a terminal `touch` the bench's file; File > `Clear Schematic`; `No` at `Save
  anyway?`: the sheet is still there with its `*`.
- The other option: leave it (that `No` goes on and the edit is in no file). Undo: the line
  `save_did_fail = 4;` in `save_schematic()`.

**D3 (delegated, built; ruling R3; was open card 1): Return answers `No` in the new box.**
- Tab then Return still answers `No` there: Tab moves the keyboard to `Yes`, the ring stays on
  `No` and Return goes by the ring (the closing reader's `Av/c1/logs/keysnew_a.txt`).
- Now: in this one box Return is `No` and the default ring is on `No`; `y` answers `Yes`, `n`
  `No`; the buttons keep their order (`Yes`, `No`). Every other `Ask Save` box is as it was
  (rows B5, B6, B7: the keys of a door's box, of the way down's two-button box and of `Save
  anyway?`, read from the boxes).
- To try: the common steps; click x1, press Ctrl-x (the way down); Ctrl-w; press the Return
  key at `Save changes before closing?` and the Return key again at the box that follows:
  nothing is written, the tab stays (driven: `logs/reh_fw1366.txt`, step 5).
- The other option: Return is `Yes`, as in every `Ask Save` box. Undo: the arm on
  `::ask_save_return_is_no` in `ask_save` (`src/xschem.tcl`).

**D4 (delegated, built; ruling R4; the reader's F2, older): Escape answers `No` in the box
`Save anyway?`.**
- Before: Escape did nothing there (that box has no `Cancel`). Now it is the answer `No`,
  which after D2 is safe at every door. Row B7.
- The other callers of `ask_save` with two buttons, NOT changed: one, `descend_schematic()`'s
  question about a view that is not there (`... Do you want to open this cell's own schematic
  instead? Yes opens it. No leaves you on the sheet you are on now.`): Escape does nothing;
  `No` and the corner leave the user on the sheet (row B6 reads its keys). The boxes with
  three buttons (`save file?`, the doors' `has unsaved changes`, the way up's): Escape is
  `Cancel`, as before (row B5).
- To try: as D2, and press Escape at `Save anyway?`.
- The other option: Escape stays dead there. Undo: the two `tclsetvar("ask_save_escape_is_no",
  ...)` lines in `save_schematic()`.

**D5: WITHDRAWN. In its place an OPEN card, NOT built:
`the-other-tab-after-a-yes-reads-as-saved-and-closing-it-asks-nothing`** (issue 2040, its open
item 3 (b); `rule 2040` is in the user's queue, so this question is the user's and was not
the driver's to take: COMMON point 76).
- Today: after a `Yes` at the question, with both tabs standing, the tab whose save was
  written over still shows the sheet it had saved and reads as saved. A File > `Quit Xschem`
  pressed in another tab closes it with nothing asked; its own close asks only after its
  window has seen that the file's time moved. ONE note at the `Yes` says so and names File >
  `Save as` (`Saved over what another tab or window of this xschem had saved in '<cell>'. ...`;
  rows Y5, Y6, Y8).
- `leave` (recommended): as now, with the note.
- `mark`: that tab reads `*` and is asked at its close and at a Quit. Built in repair pass 1
  and taken out: measured costs (the closing reader, `Av/c1/logs/q2plain_a.txt`,
  `three_a.txt`, `core_a.txt`): File > `Quit Xschem` answered `Yes` at every box never ended
  (199 boxes, the file written at each round) and must be cured with it; a tab that only
  looked at the bench is asked about changes nobody made; the mark was not on the label
  until the tab was clicked.
- To try (today's state): the common steps; File > `Save` in the second tab; the button `Yes`
  at the question. The Command window says the note. Without clicking the first tab: File >
  `Quit Xschem` in the second tab: nothing is asked about the first tab and xschem ends. (If
  the first tab is clicked first and the pointer moved on its sheet, it reads `*` and File >
  `Quit Xschem` asks about it: so on this build and on the unrepaired one alike.) Rehearsed
  in the user's form at 1366x768, `logs/reh_cq1366.txt`, `logs/reh_cv1366.txt`, and on the
  unrepaired build `logs/reh_co1366.txt`.

**Confirm card 2 (built in the first cut, stays).** A script, a session started with `--pipe`
and a session with no display are asked nothing and are as before; a line typed in the
Command window is a hand's and is asked.
- To try (the reader's `Av/logs/typa.txt`): the common steps; click V3, press Delete; in the
  Command window type `xschem save` and Return: the question; `No`: the line answers `0`;
  again, `Yes`: `1`.
- The other way: where nobody can be asked the save is refused and answers 0.

**Confirm card 3 (built in the first cut, stays).** A save answered `No` at either box is
written into the session log as a comment (`# not saved, answered No: xschem save`); it was
the live line `xschem save` after `Save anyway?` answered `No`, and a replay wrote the file.
- To try (the reader's `Av/logs/bwa.txt` bw6 against `bwo.txt` bw6): after any `No` read the
  Command window's last line.
- The other way: only the new question's `No` is a comment.

**The user's cards.**
- `two-tabs-on-one-bench-the-tab-that-only-looked-writes-its-older-bench-over-what-the-other-tab-saved`
  -> `ask`: PART 1 BUILT (the question at the write, on roads one and two, at any pace; road
  three has no save and is part 2's).
- `two-tabs-that-both-edited-the-bench-the-later-yes-writes-over-the-other-tabs-saved-edit`
  -> `ask`: BUILT, at any pace.
- `after-a-quit-stopped-at-save-anyway-no-the-tabs-edit-is-in-no-file` -> `write`: part 2,
  not touched.

## Suites run (the changed build; `probe/runfam.sh`, verdict lines in `logs/fam_1.txt`)

One run each, serial, behind the guard, 21:18 to 21:25 by `date`: `--nogui` 24 of 24 PASS, the
display 22 of 22 PASS, `--logdir` 14 of 14 PASS. Checks per suite (`--nogui` / display /
`--logdir`; `-` where the suite is not in that arm's list):
- the family: `test_tab_way_up_shows_own_bench_2040` - / 32 / 32;
  `test_two_spellings_one_file_2041` - / 7 / 7; `test_one_set_of_words_second_tab_2076` 13 /
  15 / 15; `test_block_tab_closes_without_a_word_2077` 18 / 21 / 23;
  `test_level_file_of_another_session_1999` 58 / 89 / 89; `test_quit_asks_first_1978` 23 / 38 /
  38; `test_quit_asks_again_1998` 11 / 34 / 34; `test_ask_save_file_gone_2053` 11 / 12 / 12;
  `test_save_looks_at_the_name_once_more_2036` 17 / 17 / 17; `test_xschem_save_answers_1993`
  17 / 17 / 17; `test_save_written_beside_and_renamed_1974` 38 / 46 / 46;
  `test_doors_ask_before_sheet_goes_1994` 3 / 94 / 94; `test_discard_removes_autosave_1980` 17
  / 41 / 41.
- the fences of points 15, 47 and 55: `test_issue_stamp` 102, `test_home_isolation` 123,
  `test_registered_banner_1626` 10, `test_ase_saved_results_1705` 79, `test_ase_simchoice_1395`
  31, `test_fluid_capture_1817` PASS (all `--nogui`); `test_startup_quiz` 575 / 660;
  `test_no_untitled_litter` 21 / 21.
- found by a grep of `tests/` for the functions and lines I changed (point 68):
  `test_selflog_grep_guard` 391 (`--nogui`; its rows pin the two `log_action("xschem save")`
  lines, which is why those lines are unchanged and the comment is logged from a line of its
  own), `test_selflog_output` 90 (display), `test_ask_save_key_pressed_afresh_2035` 23
  (display; `ask_save`), `test_walk_keeps_file_time_1913` 38 / 38,
  `test_close_button_tab_asks_2050` 12 (display), `test_typed_reload_and_clear_ask_2029` 11 /
  57, `test_save_as_removes_old_autosave_1991` 12 / 13.
After the family run the suite gained rows M9 and M10 and the source was restored after the
switch-off check: the suite's three arms were run again (above), and the fences once more
(below, `logs/fam_2.txt`).

## Gaps I know of

(The first cut's list. Closed by repair pass 1, see there: the way down by the key Ctrl-x,
the cure by the Save as form, the way up from an edited block in the user's form, the log of
road two replayed for a `No`.)

- In the user's form the DOORS driven were File > `Open selected schematic in new window`,
  Edit > `Pop`, File > `Save` (menu entries) and Ctrl-w (the key, on the drawing window, the
  user's key set); the boxes were read and answered by their own buttons, Escape and corner.
  By command, not by hand: the two deletions (`xschem delete`), the tab switches (`xschem
  new_schematic switch`), the way down (`xschem descend`: Edit > `Push schematic` and its
  form were not driven), and the cure's `xschem saveas <file>` (the Save as form was not
  driven). File > `Quit Xschem`, the window's close button, Ctrl-s, File > `Clear Schematic`,
  a typed load and the way up from a block were driven in the suite and the probes, with
  stand-ins for the boxes, not in the user's form.
- The ASE-L window: minimized during every box of one run in a scratch copy of the workarea
  (`reh/reh2.sh`, `logs/reh_w1366.txt`: it stays minimized, the box is in front); not driven
  with a second session window, a campaign or `Re-run Point` under way.
- A symbol sheet (`.sym`) held in two tabs: not driven (`save_schematic()` is the one writer
  for both kinds).
- Without `__unix__` `backup_same_file()` compares spellings only: two spellings of one file
  are then two files for this test too (issue 2041's own limit).
- The session log of ROAD TWO answered `No` was not replayed as a row (rows L1 to L3 replay
  the log of File > Save answered `No`).
- The full regression was not run (the driver's).
- `reh/reh2.sh` copies the workarea folder `sky130A` of this copy (18 MB) into
  `/home/analog/gbs15/R11/A/reh/` for the length of one run and removes it; `reh/reh.sh`
  copies the one bench folder. Three scratch bench folders (`reh/bench.*`, 28 KB each) are
  left there with the rehearsal's files, for the reader.

## Findings

### F1 MEDIUM, OLDER: CURED IN REPAIR PASS 1 (ruling R2): `Save anyway?` answered `No` let File > `Clear Schematic` and File > `Open` go on
As first written here it named "a typed load" as the second door: WRONG for the user's
settings. A line typed in the Command window that loads another sheet opens it beside the
sheet (a new tab; with the tabs switched off a new window: `av/logs/tl_tabs_old.txt`,
`tl_win_old.txt`, the same on the unrepaired build, `tl_win_old_before.txt`): it saves
nothing and asks nothing. The two doors that went on were File > `Clear Schematic` (the
sheet cleared, the edit in no file) and File > `Open` (the Load form came), as the reader's
door table has it. Both stop now; see `## Repair pass 1`.

### F2 LOW: the two cards' `Today` holds only in part at a hand's pace
See the table under `## What is built`: on road one and on the second card a tab that saves
a while after the other tab's save was already asked `Save anyway?`; nothing was asked on
road two (any pace) and when both saves fell in one second. The cards' text for the page
should say which box comes.

### F3 LOW: Return answers `Yes` in the new box (open card 1)

### F4 LOW: after a `Yes`, the tab whose save was written over shows its own sheet
With the saves a while apart it reads `*` at its next event (the file changed under it) and
its next save asks `Save anyway?`; in one second it reads clean and its next save asks the
new question (row Y3). The brief: no reload there; in the issue's Limits.

### F5 LOW: the Command window's last line after a `No` is the log's line
With the action log on (the user's sessions), the sentence `Not saved: ...` is followed by
the echo of the logged line `# not saved, answered No: xschem save`.

## What the driver must decide

(After the first cut; all five were ruled on, `rulings11_A1.md`.) What is left after repair
pass 1:
1. P1 (older, E's function): the live `xschem go_back` line of a way up that was not made;
   one comment line in `go_back()`'s `save_ok == 0` branch, for E or for the join.
2. The four delegated cards D1 to D4, the open card in D5's place and confirm cards 2 and 3
   go on the page as written.
3. Part 2 starts from this copy as it is: built, the suite green on three arms, nothing
   committed. Its brief gains the reader's F5 and F8 (`## Join`, for part 2).

## Files changed (`git status --short`)

     M doc/claude/TEST_LESSONS.md
     M doc/claude/issues/1974-file-save-writes-a-new-file-beside-the-cell-checks-it-and-only-then-renames.md   (repair pass 1)
     M doc/claude/issues/2040-two-tabs-of-one-xschem-on-one-bench-a-tabs-way-up-shows-its-own-bench.md   (repair pass 1)
     M doc/claude/issues/2041-one-bench-under-two-spellings-of-its-path-is-one-file.md   (repair pass 1)
     M doc/claude/issues/2077-ctrl-w-in-a-blocks-tab-closes-without-a-word-while-another-tab-holds-the-bench.md
     M src/actions.c
     M src/callback.c
     M src/save.c
     M src/scheduler.c
     M src/startup_quiz_bank.tcl
     M src/xschem.h
     M src/xschem.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2096-a-save-asks-first-when-another-tab-of-this-xschem-saved-the-file-since-this-tab-read-it.md
    ?? doc/claude/left_1915_batch/receipts/R11-A-fix.md
    ?? tests/headless/test_save_asks_after_another_tabs_save_2096.tcl

Papers beside the code: `doc/claude/issues/2077-*.md` (its Limits name issue 2096 at the two
places that described this loss); since repair pass 1 also `2040-*.md` and `2041-*.md` (where
they say that a save after the other tab's save asks `Save anyway?`: a hand now reads the new
question there) and `1974-*.md` (its record that `No` at `Save anyway?` goes on: it stops
now); `doc/claude/TEST_LESSONS.md` (section 6: two saves "in one second" by the file's time;
a restored source is touched before `make`; section 2: a loop variable of a group is a
global). Issue numbers 2097
and 2098 are not used by part 1.

## The last run, and the time

After the last change to the suite and the papers (`logs/fam_2.txt`, 21:32 to 21:36 by
`date`): 22 of 22 PASS. `--nogui`: `test_issue_stamp` 102, `test_home_isolation` 123,
`test_startup_quiz` 575, `test_registered_banner_1626` 10, `test_selflog_grep_guard` 391,
`test_ase_saved_results_1705` 79, `test_block_tab_closes_without_a_word_2077` 18,
`test_level_file_of_another_session_1999` 58, this suite 4, `test_no_untitled_litter` 21. The
display: `test_tab_way_up_shows_own_bench_2040` 32, `test_two_spellings_one_file_2041` 7,
`test_block_tab_closes_without_a_word_2077` 21, `test_level_file_of_another_session_1999` 89,
`test_quit_asks_first_1978` 38, `test_quit_asks_again_1998` 34, `test_startup_quiz` 660, this
suite 53, `test_no_untitled_litter` 21. `--logdir`: `test_block_tab_closes_without_a_word_2077`
23, `test_tab_way_up_shows_own_bench_2040` 32, this suite 56.

Started 19:55:37 by `date`. The driver's HOLD stood from 19:57 to 21:03 (its own text: the
other tree's full regression); the guard let the first start through at 21:04: about 67
minutes waited, in which the code, the suite, the probes, the rehearsal scripts and the
first draft of the papers were written and nothing was started. The first build was at
21:04; the last run ended at 21:36. No run was started at a load of 14 or more; one process
tree at a time. One rehearsal run stood for its whole 300 s (its poll did not answer the box
`Already open`; cured in the probe, `reh/reh1.tcl`).

## Repair pass 1 (the rulings `/home/analog/gbs15/R11/rulings11_A1.md` on the reading `/home/analog/gbs15/driver/verify11_A1.md`)

Started 22:18:31 by `date`. Everything above is brought to the state after the pass where it
described the first cut (`## Join`, the table of roads, `## Cards`, F1); the sections `## Rows
and how each was seen red`, `## Suites run` and `## The last run, and the time` above are the
FIRST cut's record and stand as that.

### What changed, by ruling

- **R1 (delegated, card D1): the new question at any pace.** `save_schematic()`: the arm of a
  save under the same name asks the new question FIRST when the level's note is set, whatever
  the file's time; the older box comes under `if(!asked && ...)`. `save_saved_elsewhere_ask`
  answers `unasked` for a script and a `--pipe` session, and then the older test runs as
  before, so a script's saves are byte for byte what they were (the family's suites, which
  are scripts, did not move). Rows O1 to O3 TURNED (they pinned `old`; now `new`), O4 to O7
  new (Ctrl-w, File > Clear Schematic, File > Open and road one, the saves a while apart).
  In the user's form: `logs/reh_a1366r.txt` (road one, the saves a while apart: the door's
  box, then the new box).
- **R2 (delegated, card D2): `Save anyway?` answered `No` stops every door.** One line,
  `save_did_fail = 4;`, with `save_was_declined = 1`, at that `No`. Rows X1 to X5 (one tab,
  the file's time moved by another program): X2 File > Clear Schematic and X3 File > Open
  stop, the edit is on the sheet with its `*` and in the autosave file, the Load form does not
  come; X4 Ctrl-s and X5 (`Yes` at File > Clear Schematic writes and clears) are controls.
  THE READER'S DOOR TABLE AGAIN (its probe `Av/pd.tcl`, `Av/lib.tcl`, `Av/run.sh`, copied to
  `/home/analog/gbs15/R11/A/av/` with the folder's name changed, plus a line for windows and
  two doors; logs `av/logs/`), the older box answered `No`, 1366x768:

  | door | with tabs (`dold_tabs.txt`) | with windows (`dold_win.txt`) |
  |---|---|---|
  | Ctrl-s | the older box alone; stopped; sheet (`*`), autosave file | the same |
  | File > `Save` | the older box alone; stopped | the same |
  | File > `Reload` | its own alert, not this box | the same |
  | File > `Open` | the older box alone; **STOPPED: no Load form** (it came) | the same |
  | the menu bar's `Netlist` | no box | the same |
  | File > `Clear Schematic` | the older box alone; **STOPPED: the sheet stays** (`*`), autosave file there (it was cleared, the edit nowhere) | the same |
  | Ctrl-w, a second tab or window open | `Save changes before closing?` Yes, the older box; stopped | the same |
  | File > `Quit Xschem` (`qold.txt`) | `Save changes before quitting?` Yes, the older box; stopped, the session lives | not driven |
  | `xschem edit_file` (`ef_old.txt`) | the older box; stopped: no editor window comes | not driven |
  | a line typed in the Command window, `xschem load other.sch` (`tl_tabs_old.txt`, `tl_win_old.txt`; before: `tl_win_old_before.txt`) | no box; the other sheet in a NEW TAB; the bench's tab keeps its sheet and `*` | no box; the other sheet in a NEW WINDOW; the first window keeps its sheet and `*` (the same on the unrepaired build) |

  The same doors at the NEW question (`dnew_tabs.txt`, `ef_new.txt`): Ctrl-s, File > Save,
  File > Open (`save file?` Yes, the question, No: no form), `xschem edit_file`: stopped,
  nothing written. So the first cut's sentence about a typed load was wrong and is
  corrected (F1 above, the issue's Limits): typed in the Command window a load never
  replaces the sheet in the user's form.
- **R3 (delegated, card D3): Return answers `No` in the new box**, the default ring is on
  `No`, `y` is `Yes`, `n` is `No`, the buttons keep their order. `ask_save`: one arm on
  `::ask_save_return_is_no`, set by `save_saved_elsewhere_ask` alone, AFTER the line that
  binds Return to `Yes` (kept as it is: a quiz proof reads it, every other box needs it).
  THE KEYS OF EVERY CALLER'S BOX, read from the real boxes (rows B3, B5, B6, B7):

  | box (caller) | Return | Escape | y | n | default ring |
  |---|---|---|---|---|---|
  | the new question (`save_saved_elsewhere_ask`) | No | No | Yes | No | on No |
  | a door's box with three buttons (`hierarchy_ask`, `hierarchy_carry_saves`, `hierarchy_carry_drops`, `save()`'s `save file?`, `go_back()`'s, `descend_symbol()`'s) | Yes | Cancel | Yes | No | none |
  | `Save anyway?` (`save_schematic()`) | Yes | No (R4; it did nothing) | Yes | No | none |
  | the way down's question about a view that is not there (`descend_schematic()`, two buttons) | Yes | nothing | Yes | No | none |

  In the user's form (`logs/reh_fw1366.txt`, step 5, 1366x768): Ctrl-w, the door's box
  answered by the Return key, the new box (457x225, ring on `No`, buttons at y 550..589)
  answered by the Return key again: nothing written, the tab stays, the `Not saved:` line.
- **R4 (delegated, card D4): Escape answers `No` in `Save anyway?`.** `save_schematic()` sets
  `::ask_save_escape_is_no` around that one `ask_save` call; the arm in `ask_save` reads it.
  Row B7 (the real box, put up by the save itself). The one other caller with two buttons is
  in the table above and in card D4; it is not changed (row B6).
- **R5 (repair): `Ask Save` keeps its buttons in view when dragged short.** `ask_save`: the
  buttons' row is packed first, `-side bottom`. Rows B4 (the ten-line box dragged to the
  least height its `wm minsize` allows: both buttons in view) and B5 (a door's box, three
  buttons). Measured under openbox at 1920x1080 (the suite's display arm) and at 1366x768
  (`AUDIT_SCREEN=1366x768x24`, `logs/r1_final_1366.log`: PASS).
- **R6: BUILT, READ, TAKEN OUT in the closing pass.** Measured first (`probe/t4.tcl`,
  `logs/t4_before_r6.log`): the other tab's sheet was lost with nothing asked at a Quit
  pressed in the saving tab, and at its own close when both saves fell in one second. The
  cure, 11 lines in `save_tell_other_tabs()` and `save_schematic()`, looked small and was
  built (`logs/t4_after_r6.log`; rows Y5, Y6 as they then were). The closing reader found it
  is not small: the mark and Quit's look-again loop feed each other (F1: one bench in two
  tabs, `Yes` at every box, 199 boxes and no end), the mark was not on screen (F2), a tab
  that only looked was marked (F3), and it is the state of issue 2040's open item 3 (b),
  which the user keeps (`rule 2040`, F6). By the ruling's own stop rule and COMMON point 76
  it is out again; see `## Closing pass`.
- **R7**: one line in the issue's Limits; `## Join`, for part 2. **R8**: `## Join`, for part 2.
- **R9.**
  - `xschem edit_file` (it saves the sheet, then opens the editor on the file): after a `No`
    at either box the editor was opened on the file the user had declined to write. Now it
    is not (`xschem_cmds_e()`, the `edit_file` arm: `save_schematic_declined()` read after
    the save). Row Y7; in the user's form `av/logs/ef_old.txt`, `ef_new.txt` (no editor
    window comes).
  - The cure the box names, by its FORM, as typed (`reh/reh3.tcl` variant `form`, in a
    scratch copy of the workarea so that the form's library is there; `logs/reh_fw1366.txt`,
    1366x768): after the `No`, File > `Save as` opens `Save As (schematic)` (506x204, Library
    `sky130_tests_ase`, Cell `tb_bandgap`, View `schematic`; `Save`, `Legacy Xschem`, `Cancel`
    at y 686..714, in view); the cell name `tb_other` typed, `Save` pressed: the tab is
    `tb_other.sch` with no `*`, its file is there, the bench on the disk is as the other tab
    saved it, nothing was asked; one more edit and File > `Save` there asks nothing.
  - The way up from an edited block (`reh3.tcl` variant `pop`, `logs/reh_p1366.txt`): two tabs
    in the block `bandgap`, both made editable (Edit > `Make Editable`); tab 1 deletes l26
    and saves; tab 2 deletes l27; Edit > `Pop`: `Schematic "bandgap" has unsaved changes.` /
    `Save changes to this cell before returning to the upper level?`, Yes; the new box; `No`:
    the tab stays in the block with its `*`, the block on the disk is as tab 1 saved it, and
    the Command window reads the two sentences quoted in `## Join` (for E), which agree.
    Again with `Yes`, `Yes`: the block is written as tab 2 has it, the tab is on the bench.
  - The open card's steps read "click x1, press Ctrl-x" (card D3); confirm cards 2 and 3 have
    steps.

### The rows of the pass and how each was seen red

Suite `test_save_asks_after_another_tabs_save_2096` (registered as before). New or turned in
the pass: O1 to O3 (turned), O4 to O7, X1 to X5, Y5 to Y7, B3 (turned: Return), B4 to B8, L4.
- On the unrepaired build (`XSCHEM=/home/analog/g11o/src/xschem`, `logs/r1_before_arm*.log`):
  the display 50 FAILED (13 passed), `--logdir` 54 FAILED (13 passed; the closing reader's
  `Av/c1/logs/suite_o_logdir.txt`: L1 to L4 red there; my `logs/r1_before_arm--logdir.log` was
  taken before row L4 was added and holds 53), `--nogui` ALL PASS (4).
  Red there, of the pass's rows: O1, O2, O4 to O7, X2, X3, Y5, Y6, Y7, group B (aborted: no
  such proc). Green there, as controls: O3, X1 (the older box comes for an outside change),
  X4 (Ctrl-s stopped before too), X5.
- ON THE FIRST CUT, by switching each line of the pass off in turn on the changed build
  (`probe/mut2.sh`, `probe/mut2.py`, `logs/mut2.txt`; the copy built and the suite run on the
  display arm each time; every source put back, TOUCHED and compiled again after it; the
  last build is the unchanged source, three files compiled, the suite green on it):

  | line switched off | rows that went red |
  |---|---|
  | R2: `save_did_fail = 4;` (0 in its place) | X2, X3 |
  | R5: the pack order of `ask_save` (the label first, as it was) | B4 |
  | R6: the mark of the other tab | Y5, Y6 |
  | R1: the new question only where the file's time does not differ | O1, O2, O4, O5, O6, O7 |
  | R3: the line that binds Return to `No` | B3 |
  | R4: `::ask_save_escape_is_no` set to 0 at `Save anyway?` | B7 |
  | R9: the `edit_file` arm's test | Y7 |

  B5 (a door's three-line box at its least height) is green on both pack orders: that box is
  low enough to keep its buttons at 110 pixels; B4 is the witness of R5.
- The suite's polls: `box_poll` in group B, as before (it notes what it saw before it acts,
  acts once, does not come again; a key the box does not take is followed by the corner
  after 300 ms, so a box that should have closed and did not ends the row red, not the
  suite hung). Row B4's wait for the window manager's resize is a bounded loop (60 rounds of
  50 ms) that ends as soon as the height has changed.

### Findings of the pass (for the driver)

- **P1 LOW, OLDER, E's function: a way up that was NOT made is in the session log as the live
  line `xschem go_back`.** `logs/reh_p1366.txt`, step 4: Edit > `Pop` from an edited block,
  Yes, `No` at the question: the Command window's last line is the log's `xschem go_back`
  (the menu's wrapper writes it, because `go_back()` returned before its own line). The same
  after `Save anyway?` answered `No` and after a save that failed there (by reading: one
  branch, `save_ok == 0`). A replay then goes up. The cure is one comment line in that
  branch of `go_back()`; `go_back()` is E's this round, so it is not built here (`## Join`).
- **P2 LOW, OLDER: the session log holds no switch of tabs**, so the log of a two-tab session
  replays in one tab (see L5 below). Not this item's; in the issue's Limits.

### The delegated rulings checked against what the user kept (the driver's rule of 23:02)

Before leaving R1 to R4 and R6 built I looked for a question the user kept for themselves:
- `doc/claude/issues/`: the words `THE RULING IS STILL THE USER'S`, `leave ... for me`,
  `Status: OPEN` over every issue file that names the box, the tabs or the two doors. The
  issues the user kept (`leave 0861 and 0299 for me`) are about a result's values; no open
  issue asks which box a save between two tabs brings, what `No` at `Save anyway?` does at a
  clear or an open, Return or Escape in an `Ask Save` box, or the other tab after a `Yes`.
- `tests/headless/owed.sh show` (read only; nothing added or cleared): the family's issues
  each have a `rule` entry that points at the issue's Open list (1974, 1994, 1999, 2029, 2035,
  2040, 2053, 2077). I read those lists: none holds one of the five questions.
- What the user DID answer nearby, and how the rulings sit with it: the card
  `has-been-changed-since-opening-compares-whole-seconds` was LEFT (R1 does not touch that
  comparison: the older box and its whole seconds are as they were, it only comes second);
  `return-at-the-close-buttons-box-on-a-tab-now-saves` was KEPT, with the reason "its Return
  is the one that loses nothing" (R3 leaves that box alone, row B5, and gives the new box
  the Return that loses nothing); `review-a-yes-no-question-closed-by-its-corner-or-escape-
  answers-no` was KEPT (R4 is that rule in one more box);
  `two-tabs-on-one-bench-each-is-asked-about-its-own-bench-at-quit-...` was KEPT (R6 makes
  one more tab asked about its own bench). Issue 1974 recorded, as NOT open, that `No` at
  `Save anyway?` "goes on without saving, as before": R2 changes that record, and the issue
  file now says so.
So none of the five was taken out THEN. That was not quite so for R6: the closing reader
read `rule 2040` and issue 2040's open item 3, whose option (b) names as its cost the very
state R6 brought ("a save in one tab leaves the other tab of the pair asked at Quit about a
bench that is saved already"). I had read that list and missed it. R6 is out (closing pass).

### What the pass did not do, and why

- The replay "in a fresh xschem": row L4 replays the log in the same xschem, after the bench
  is put back as saved in one tab (as issue 2077's row L1 does). A suite may not start a
  second xschem unarmed (row G2 of `test_home_isolation`), and the fresh xschem would be the
  same one tab.
- The log of road two answered `Yes` (L5) is measured and printed as a `skip:` line, not
  asserted: the session's cell holds R1 (its `Yes` wrote the tab's sheet), the replay's cell
  does not (RD=0, R1=0), because the session log holds no switch of tabs and the replay
  makes both of the session's saves in one tab. Finding P2; older.
- File > `Quit Xschem` and `xschem edit_file` at the older box were driven with tabs, not
  with windows. The recent files, a drop, and a run were not driven (the reader's list).
- The first rehearsal of card D5 pressed `y` while the keyboard was in the Library Manager
  (the probe pressed the menu by command, so the main window never had the keyboard): the
  key went there and the box stayed. A hand that clicks the menu has the keyboard in the
  main window, and the box then takes it (every other run: `keyboard: .dialog`). `Ask Save`
  does not take the keyboard by itself (older, every `Ask Save` box): said, not changed.
- Card D2's and D4's steps (the file touched in a terminal) were driven by the reader's
  probe, which moves the file's time from inside the session; not with a second program.

### Suites of the pass (`probe/runfam2.sh`, `logs/fam_r1.txt`; started 22:43:59 by `date`)

90 runs, serial, behind the guard: `--nogui` 31 of 32, the display 43 of 44, `--logdir` 14 of
14. The two that were not PASS are one suite on two arms, `test_startup_quiz` (1 FAILED): my
first wording of the quiz explanation was longer than its budget (row A9). Shortened; the
suite is green again on both arms (below). Everything else PASS, among them the thirteen the
reader named and the eight the reader ran:
`test_file_doors_ask_1959` 16 / 64, `test_last_tab_close_empties_undo_2002` PASS / PASS,
`test_netlist_or_save_gives_up_a_move_2028` PASS / PASS, `test_way_up_short_form_2042` 4 / 6,
`test_other_writes_say_it_1975` 16 / 18, `test_in_hand_given_up_when_sheet_replaced_1996` 17 /
35, `test_session_asked_again_2052` 1 / 8, `test_short_form_after_yes_2038` 3 / 14,
`test_walks_stay_on_the_sheet_2039` 47 / 55, `test_input_line_inject_1352` 13 / 58 (`--nogui` /
display); on the display alone: `test_hier_walkup`, `test_descend_goback_selflog`,
`test_backup_recovery`, `test_hier_close_prompt`, `test_save_reload_copy_selflog` (in neither
list: PASS), `test_close_other_window_1720` 137, `test_load_window_routing` 14,
`test_status_label_follows_tab_2079` 12, `test_key_mark_own_window_2078` 31,
`test_quit_second_press_2051` 17, `test_close_button_quits_1997` 15,
`test_yes_on_never_saved_sheet_opens_save_as_2032` 80. The family of the first cut and the
fences: all PASS (the same list as `## Suites run`). The background shell of this run was
ended by the harness while the guard waited for the load (the run itself went on); a second
copy I started by mistake was stopped by its pid within twenty seconds, before it had
started a suite.

### The last run of the pass, and the time

After the last change to the suite and the papers (`logs/fam_r1_last.txt`, 23:06 to 23:15 by
`date`): 12 of 12 PASS. `--nogui`: `test_issue_stamp` 102, `test_home_isolation` 123,
`test_startup_quiz` 577, `test_registered_banner_1626` 10, `test_selflog_grep_guard` 391, this
suite 4, `test_no_untitled_litter` 21. The display: `test_startup_quiz` 662,
`test_ask_save_key_pressed_afresh_2035` 23, this suite 70, `test_no_untitled_litter` 21.
`--logdir`: this suite 74. The suite's `skip:` lines: with no display the three of the first
cut; on the display arm without the log `A2096-L1 A2096-L2 A2096-L3` (the line names the L
rows of that group; L4 and L5 are in the same group and are skipped with it); with the log
`A2096-L5 ... is measured and not asserted` (above). On the unrepaired build the final suite
is red as listed under "The rows of the pass" (X2, X3 and the rows of R1, R3 to R6 among
them).

The pass: 22:18:31 to 23:16 by `date`, 58 minutes on the clock, of which about 13 were the
guard's (the load stood at 14 to 18 between 22:45 and 22:51 and again after 23:06; no run
was started at a load of 14 or more). One process tree at a time, but for twenty seconds at
22:50, when I started the family run a second time believing the first was dead (its shell
had been ended by the harness, the run itself was alive); the copy was stopped by its pid
before it had started a suite. Two rehearsal runs stood for their whole 150 s on the Save as
form (the probe looked for the stock form; the user's is `.saveform`), cured in the probe.
The binary is built from the sources as they stand (`make` after the last switch-off check
compiled the three restored files; nothing changed in `src/` since but
`src/startup_quiz_bank.tcl`).

## Closing pass (the rulings `/home/analog/gbs15/R11/rulings11_A1c.md` on the closing reading `/home/analog/gbs15/driver/verify11_A1c.md`)

### What changed, by ruling

- **C1, R6 out.** `save_tell_other_tabs()` has one argument again and is the first cut's
  function line for line: compared with `/home/analog/gbs15/R11/snap_A1/src/save.c` no line
  differs; compared with repair pass 1's (`snap_A2`) the lines that differ are R6's and no
  other. What it sets is R1's record, `sch_saved_elsewhere`, and nothing else. The call in
  `save_schematic()` is `save_tell_other_tabs(schname);` again. R6 as it was built is kept
  outside the tree: `/home/analog/gbs15/R11/A/R6-as-built.save.c.diff` (its head says which
  hunks are R6's).
- **C1, the note in its place.** After the write that followed a `Yes` at the new question,
  `save_schematic()` says ONE note (`save_over_other_tab_say`, words in
  `save_over_other_tab_words`): in the Command window, and in the session log as a comment
  line. No box, no mark, no tab brought in front; the Tcl result and the "a line was logged"
  flag are left as they were. The words: `Saved over what another tab or window of this
  xschem had saved in '<cell>'. A tab or window that still shows that sheet holds it in its
  window alone: closing it, or a Quit, may not ask about it. File > Save as there keeps it
  under another name.` They hold whether that tab was closed, went on to another sheet or
  still stands ("that still shows", "may not"). Measured for them: File > `Save as` in that
  clean tab writes its sheet with nothing asked (row Y6); Ctrl-s is not named, it was not
  measured for a tab that reads as saved.
- **C1, the rows.** Y5 turned: after the `Yes` the note is said once, the other tab's label
  and title carry no `*`, `xschem get modified` is 0 there. Y6 turned: File > `Save as` in
  that tab. Y8 new: the note is not said at a `No`, and the clean tab closes by Ctrl-w's
  road with nothing asked. S1: not said for a script's save. **Q1 new** (display arm, and
  `--logdir`): one bench in two tabs, an edit in each, nobody saves, File > `Quit Xschem` in
  the first tab, `Yes` at every box: three boxes (`unsaved`, `unsaved`, this issue's
  question) and xschem ends.
- **C2.** `door_stop_begin()` and `door_stop_log()` in `src/actions.c`, called by
  `clear_schematic()` and `ask_new_file()` around their `save(1, 0)`. When the save stopped
  the door, the session log gets a comment and the menu's wrapper then writes no live line:
  `# not saved, answered No: xschem clear schematic` (or `xschem load`) after a `No`, Escape
  or the corner at `Save anyway?` and after a `No` at the new question; `# declined: ...`
  after a Cancel at `save file?` (the sibling the ruling names: the same lines cover it, so
  it is built; the form is issue 2029's for a typed line). `go_back()` is not touched.
- **C3**: nothing. **C4**: (a) the figure is the reader's 54 with the reader's log named, and
  this pass's own figures are below; (b) card D3 says Tab then Return still answers `No` in
  the new box; (c) the issue's Limits say what both causes together do.
- **Cards**: D5 WITHDRAWN; in its place the OPEN card
  `the-other-tab-after-a-yes-reads-as-saved-and-closing-it-asks-nothing` (`leave`
  recommended, `mark` with the reader's measured costs; issue 2040, `rule 2040`). D3: one
  line added. The others stand.

### The rows and how each was seen red

- **Q1 on repair pass 1's build**, before any edit of this pass (the seven source files and
  the suite compared equal to `snap_A2`, then the row alone was added):
  `logs/c_q1_on_snapA2.log`, display arm, `1 FAILED (70 passed)`: thirteen boxes were
  answered (the stand-in's twelve `Yes` ran out) and xschem had not ended. After the
  take-out: green on the display arm and with `--logdir`.
- **L6 to L10** (`--logdir` arm only: the rows read the session log). L6, L7: File > `Clear
  Schematic` and File > `Open`, `No` at `Save anyway?`. L8: File > `Clear Schematic`, Escape
  or the corner there. Each asserts the comment, no live `xschem clear ...` or `xschem load`
  line, and that the log replayed in a FRESH xschem on a fresh copy of the bench (a second
  xschem started by the suite, bounded at 60 s outside and 20 s inside) ends on the bench
  with the edit, the sheet not cleared, no Load form up. L9: File > `Clear Schematic` stopped
  by `No` at the new question (the comment, no live line; no fresh replay). L10: Cancel at
  `save file?` of both doors (the comment `# declined: ...`, no live line; no fresh replay).
  Seen red twice: on this copy before the repair worked (`logs/c_logdir_1.log`, `5 FAILED
  (76 passed)`: a live line each, the fresh replay left waiting), and on the unrepaired
  build (below).
- **The whole suite on the unrepaired build** `/home/analog/g11o` (`probe/suite_on_o.sh`):
  `--logdir` `60 FAILED (14 passed)` (`logs/c_on_o_logdir.log`; Q1, Y5, Y8, L6 to L10 among
  the red), the display arm `51 FAILED (14 passed)` (`logs/c_on_o.log`). Fewer checks are
  counted there than on the changed build: group B aborts at its first row there (one
  counted `FAIL: group B ABORTED`; the proc `save_saved_elsewhere_words` is not in that
  build), so its rows are not counted.

### What C2 does not cover

- `go_back()` (item E's). The doors that go through `xschem load -gui` (File > `Open
  recent`, the Library Manager): not changed, and what their stopped load leaves in the
  session log was not measured.
- No row asserts: the `# failed: ...` arm (a `Yes` whose write failed); File > `Clear
  Symbol` (the same lines, the line `xschem clear symbol`); Cancel at the Save as form or at
  the box of a read-only sheet (they fall in the `# declined:` arm by the code's reading).
- A line TYPED in the Command window and stopped now gets the door's comment (`# declined:
  xschem clear schematic`) from these lines, and the Command window, seeing a line written,
  adds none of its own; `test_typed_reload_and_clear_ask_2029` is green on the three arms.

### COMMON point 76, for this pass

Read before building the delegated sibling (Cancel at `save file?`) and the note:
`tests/headless/owed.sh show` (read only; the rules 1959, 1994, 2029 and 2040 are in the
user's queue) and the Open lists of those four issues. None keeps the question of what a
stopped menu door leaves in the session log, nor of a note at the `Yes`. Issue 2040's open
item 3 (b) is the state of the other tab: that was R6, and it is out.

### Suites of the pass

One detached run after the last change to `src/` and to the suite (`logs/fam_c.txt`, ended
00:05 by `date`; it ran on while the session was interrupted and reached its end line): 33
of 33 PASS. This suite: `--nogui` 4, the display 72, `--logdir` 81 (its `skip:` line with the
log: `A2096-L5`, as before). `--nogui`: `test_selflog_grep_guard` 391, `test_home_isolation`
123, `test_startup_quiz` 577, `test_issue_stamp` 102, `test_registered_banner_1626` 10,
`test_typed_reload_and_clear_ask_2029` 11, `test_doors_ask_before_sheet_goes_1994` 3,
`test_file_doors_ask_1959` 16, `test_xschem_save_answers_1993` 17, `test_no_untitled_litter`
21. The display: `test_typed_reload_and_clear_ask_2029` 57,
`test_doors_ask_before_sheet_goes_1994` 94, `test_file_doors_ask_1959` 64,
`test_selflog_output` 90, `test_quit_asks_first_1978` 38, `test_quit_asks_again_1998` 34,
`test_tab_way_up_shows_own_bench_2040` 32, `test_two_spellings_one_file_2041` 7,
`test_block_tab_closes_without_a_word_2077` 21,
`test_yes_on_never_saved_sheet_opens_save_as_2032` 80,
`test_save_written_beside_and_renamed_1974` 46, `test_discard_removes_autosave_1980` 41,
`test_xschem_save_answers_1993` 17, `test_startup_quiz` 662, `test_no_untitled_litter` 21.
`--logdir`: `test_typed_reload_and_clear_ask_2029` 71,
`test_doors_ask_before_sheet_goes_1994` 94, `test_file_doors_ask_1959` 64,
`test_block_tab_closes_without_a_word_2077` 23,
`test_yes_on_never_saved_sheet_opens_save_as_2032` 91.

The open card's steps were rehearsed in the user's form at 1366x768 after that run
(`logs/reh_cq1366.txt`, `logs/reh_cv1366.txt`; on the unrepaired build
`logs/reh_co1366.txt`).

### Not run in this pass

The whole regression (the driver's, after the join); the switch-off checks of repair pass 1
were not repeated for the rows of this pass (each new row was seen red as said above
instead); the rehearsals at 1920x1080; the family suites not named above.

### The last checks of the pass, and the time

After the last paper edit (`logs/fam_c_last.txt`): `--nogui` `test_issue_stamp` 102,
`test_home_isolation` 123. `make -C src` behind the guard: nothing to be done
(`logs/make_c_last.log`). `git status --short`: 16 lines before the pass and 16 after, the
same files; nothing committed, nothing stashed. No process of this pass is left; the
rehearsals' scratch copies of the bench are removed.

The pass: 23:52:02 to about 00:04 by `date`, when the session was interrupted, and 00:10:34
to 00:20: about 22 minutes on the clock. No run was held at the guard. One process tree at a
time.
