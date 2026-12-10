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


## Part 2

Issues 2097 (the way down of a tab that only carried the bench) and 2098 (the autosave file
after a `No`; the way up that was not made), built on `2255adb13` (part 1 `869f72d03`, item E
`860abc56f`, item B `2255adb13`). Nothing is committed. Probes, logs and the rehearsal:
`/home/analog/gbs15/R11/A/p2/`. VERDICT: done, with one narrowing that is an open card (the
way-down step is built for the roads where the other tab SAVED; the road with no save in the
other tab is left, because its cure decides a question issue 2040 keeps open for the user).

## Part 2: procs and C functions changed or added (full names, for the join)

C, `src/save.c`:
- `backup_after_declined_save()` (new, static, before `save_tell_other_tabs()`): issue 2098.
- `save_schematic()`: in its same-name arm, one line in the `No` arm of the new question
  (`if(xctx == asked_in) backup_after_declined_save(); /* issue 2098 */`), and in the arm of
  `Save anyway?` a local `Xschem_ctx *asked_in = xctx;` and the same line before `return 0;`.
- `only_carried_and_no_file()` (new, static) and `way_up_carried_say()` (new, extern), both
  right before the comment block `ISSUES 1951 AND 1952` of `carry_check()`: issue 2097.
- REPAIR PASS 1: `sheet_only_carried(const char *bak)` (new, static, right before
  `only_carried_and_no_file()`, which now asks it), and ONE line in
  `backup_after_declined_save()` before its `stat`: `if(sheet_only_carried(bak)) return;`.
- `carry_check()`: ONE line, between `if(walk == 3) { /* nothing is written */ }` and `else
  if(write_backup_leaving()) return 1;`: `else if(walk == 0 && only_carried_and_no_file())
  return 1;`. Nothing else in it, and nothing in `sheet_edits_held_elsewhere()`.
- `level_from_tab()`: one line before `xctx->backup_from_tab = 0;`
  (`level_unwritten_pending = only_carried_and_no_file();`).
- `level_backup_note()`: two lines after its `level_backup_forget(xctx, level);`.
- `level_backup_forget()`: one line (`c->sch_backup_unwritten[level] = 0;`).
- the static `level_unwritten_pending`, beside `backup_same_file()`'s declaration.

C, `src/actions.c`:
- `go_back_stop_log()` (new, static, right before `go_back()`).
- `go_back()`: `door_stop_begin();` before `tcleval(as);`; `go_back_stop_log(what);` in three
  branches (the guard of issue 2116 after `go_back_other_tab_say()`, the Cancel arm after
  `door_before_box_say()`, the arm `if(save_ok==0)` after `door_before_box_say()` and before
  the `Not going up` line); a local `unwritten` beside `carried`; two lines after
  `if(took && carried && xctx->backup_shared) xctx->backup_from_tab = 2;`.
  `door_stop_begin()` and `door_stop_log()` are as part 1 left them (they stand above
  `go_back()` in the same file: nothing had to be made visible).

C, `src/xschem.h`: `Xschem_ctx.sch_backup_unwritten[CADMAXHIER]` (new field, after
`sch_saved_elsewhere`); `extern void way_up_carried_say(const char *cellfile, int took);`.

Tcl: none. `src/startup_quiz_bank.tcl`: three questions after part 1's
(`no-at-a-save-writes-the-autosave-file`, `way-up-not-made-leaves-a-live-log-line`: topic
`The box Ask Save`, now at its cap of six; `way-down-of-a-tab-that-only-carried`: topic `Two
tabs, one autosave file`, now five). `tests/run_regression.tcl`: two lines in `hcases` and
two in `dcases`, after B's `test_way_down_while_a_point_runs_2103`, before
`test_no_untitled_litter`. New: `tests/headless/test_way_down_of_a_tab_that_only_carried_2097.tcl`,
`tests/headless/test_no_at_a_save_writes_autosave_2098.tcl`, `doc/claude/issues/2097-*.md`,
`doc/claude/issues/2098-*.md`. Turned: four rows of part 1's suite (below, `Part 2: Join`).

## Part 2: what is built

**Issue 2098, the card `write`.** Measured first on the code before this part (the suite on
`2255adb13` without my lines): after a `No` at the save's question the tab stands with its
`*` and no autosave file, at a Quit and at every other door (17 rows red, below). Now
`save_schematic()` calls `backup_after_declined_save()` at the `No` of each of its two
questions, when the context the question was asked in is still current: the sheet holds an
edit, the autosave is on, the sheet has a name and NOTHING stands under the autosave file's
name (a file, or a link): `write_backup_leaving()`, the writer of a moment that is no edit
(what is in hand stays out; the marks of a sheet taken from another tab stay as they are, so
the tab is after the `No` exactly what it was, plus the file). A file that is there is not
looked into and not written: this tab's own, another tab's, another xschem's. A write that
fails sets `backup_ahead` and says `autosave_failed_say`'s sentence once (as `set_modify()`
does: the same four variables), not again at a second `No`.

The ruling R8 (part 1's reading): ONE family, in the save itself, so every door whose save
asks has it: Quit, Ctrl-w, the close button, Ctrl-s, File > `Save`, the toolbar, File >
`Clear Schematic`, a typed load, the way up from a block (one row per door).

**The way up that was not made (delegated A2-1; part 1's P1).** Exactly the calls the stop
rule names: `door_stop_begin()` before the question, `door_stop_log()` (through
`go_back_stop_log()`, which picks `xschem go_back` or `xschem go_back 3`) in the three
branches of `go_back()` that return with the level kept. The guard of issue 2116 is still
the first thing after `tcleval(as)`; my call there comes after `go_back_other_tab_say()`,
which is after the last read of `tclresult()`; `door_stop_begin()` evaluates no Tcl. Lines:
`# declined: xschem go_back` (Cancel; an answer in another tab), `# not saved, answered No:
xschem go_back`, `# failed: xschem go_back`. Each log replayed in a fresh xschem ends in the
block with its edit (rows G1 to G4); the way up that is made writes its line once (G5).

**Issue 2097, the way-down step: the NARROWER reading.** Measured first (probe of the tenth
round, `/home/analog/gbs15/R10/JT/probe/p4.tcl`, and my rows on the code before this part):
on road two the second tab's way down makes `tb~.sch` anew with the older bench and its
Ctrl-w asks (`unsaved`, then part 1's question). The tenth round's tried cure skipped the
write for EVERY tab that only carried and was stopped by two things; both measured again:
1. "the second tab's next way up came to the first tab's bench with nothing said": the one
   sentence is built (`way_up_carried_say()`), in two forms (the cell read as saved; the file
   another tab wrote since), said by `go_back()` at a hand's way up.
2. "after the first tab closed with `No` the edit that was answered `No` came back in the
   second tab, unsaid". This cannot be made right for the skip WHERE A FILE IS THERE without
   deciding what a `No` in one tab leaves for the other tab of the line, which issue 2040
   keeps open for the user (its Open 2 and 3; COMMON point 76). So the skip is built ONLY
   WHERE NO FILE STANDS UNDER THE NAME (the other tab saved: the card's road two, and the road
   "the first tab saves with no further edit"): one condition at the one write of
   `carry_check()`. With it both orders of "the first tab deleted R1 and was closed with
   `No`" end as before: R1 there (rows K4, K5).
What the narrowing leaves: the card's road three (no save in the first tab; its autosave file
is there): the way down of the tab that only carried still writes the older bench into that
file. Measured and printed by the suite (`skip: A2097-M ... R1 in it: 1`), an OPEN card
(P2-O1), the first Limit of the issue.

How the level is noted: `level_from_tab()` (called where the level's marks are set, right
before `level_backup_note()`) asks `only_carried_and_no_file()` before it clears
`backup_from_tab`; `level_backup_note()` stores the answer in `sch_backup_unwritten[level]`;
`level_backup_forget()` clears it (so a copy into a new tab, a record given up and the way
up all take it off). The level counts as holding no edit by the existing test
(`level_holds_edits()`: no file, no bytes kept), so the close and Quit ask nothing with no
line of mine. `go_back()` reads the mark with `carried`, and after the level's load says the
sentence when the form asks (`confirm`), the level was this window's (`mine`), not `theirs`,
not from an embedded symbol.

**R7 (after a `No` under Ctrl-w pressed in a block the tab stands on the bench): NOT built,
one Limits line in each issue.** On the road of issue 2097 the close no longer asks. For a
tab that edited the bench itself the close walks up to save it, and going back down after a
`No` is the close's walk (`hierarchy_close`), not a few lines of the way-down step.

## Part 2: Join

**For E (`go_back()`, `src/actions.c`).** My lines, in order: (1) `door_stop_begin();`
between the `my_snprintf(as, ...)` and `tcleval(as);` (it evaluates no Tcl: two C statics);
(2) in the guard `if(xctx->window_number != own_n) {`, `go_back_stop_log(what);` AFTER the
line `if(strcmp(tclresult(), "")) go_back_other_tab_say();`; (3) in the Cancel arm,
`go_back_stop_log(what);` after `door_before_box_say(gave_up, with_move);`; (4) in
`if(save_ok==0) {`, `go_back_stop_log(what);` after `door_before_box_say(gave_up,
with_move);` and before the `my_snprintf(msg, ...)` of `Not going up`; (5) `int unwritten =
xctx->sch_backup_unwritten[xctx->currsch];` beside `int carried`; (6) after `if(took &&
carried && xctx->backup_shared) xctx->backup_from_tab = 2;` the two lines
`xctx->sch_backup_unwritten[xctx->currsch] = 0;` and `if(unwritten && confirm && mine &&
!theirs && !from_embedded_sym) way_up_carried_say(filename, took);`. E's six points are
untouched. My sentence of (6) is said BEFORE E's two calls at the end of the way up: when a
move was given up at the same way up, E's line is what stands in the status line and mine is
in the Command window (no row has both said: a gap). `log_action()` echoes the comment to
the Command window BEFORE the `Not going up` line, which then stands last.
K18 of `test_drag_abort_backup_1716` and the suites of issues 2113 to 2116 are green on all
three arms with these lines.

**For B (the way down's words; `carry_check()`).** ONE line in `carry_check()` (above) and
nothing in `sheet_edits_held_elsewhere()`. No row of `test_edit_beside_other_tabs_file_2099`,
`test_clear_leaves_other_tabs_autosave_2100`, `test_tab_way_up_shows_own_bench_2040`,
`test_one_set_of_words_second_tab_2076`, `test_block_tab_closes_without_a_word_2077`
(`way_up_short_form_says_tab_2102`, `way_down_while_a_point_runs_2103`) turned: all green on
the display arm and with the action log on. My skip returns before any of `carry_check()`'s
words: it is reached only with no file under the name (`exists` 0, so `held`, `door`, `also`
are 0). **`backup_line_note()` need NOT be told**: the step makes no window TAKE a sheet on a
new road. A level that was not written comes back by `load_schematic()` of the cell (where
`backup_line_read()` already takes the name off) or by `load_backup_mine()` of a file another
tab wrote since (which already calls `backup_line_note()`). After issue 2098's write the tab
owns the file it wrote (`backup_owned`); `backup_line_of` is as it was (the sheet is the same
line of edits as before the `No`).

**Rows of part 1's suite that turned** (`test_save_asks_after_another_tabs_save_2096.tcl`; mine):

| row | read | reads |
|---|---|---|
| A2096-R2 | road two: the block's tab went down again; its Ctrl-w asks (`unsaved new`), `No`: the tab stays on the bench | the way down writes no file; Ctrl-w asks NOTHING and closes the tab; the cell as tab 1 saved it |
| A2096-R2e (new) | | road two with an edit of the tab's OWN on the bench (V1 deleted): the old claim of R2 (asked `unsaved new`, `No`: nothing written, the tab stays) |
| A2096-R2y | the close of R2 answered Yes at both | the close of R2e answered Yes at both (R1 back, V1 gone in the cell) |
| A2096-L4, L5 | road two by hand's commands, its log replayed | the same with the tab's own edit (V1 deleted after tab 1's save), so that the close still asks; the replay's cell is the session's |

**For C (Quit).** A Quit that stops at a `No` now leaves `<cell>~.sch` beside the cell (the
tab's own, written by `write_backup_leaving()`); a second Quit asks again as before. On the
road of issue 2097 a Quit pressed in the block's tab asks nothing about the bench (row SQ).

**For F (repair pass 1; read only in `/home/analog/g11f`, which stands on the bare base
`ce551a8a6`).** F's uncommitted lines are in other functions than mine: in `src/actions.c`
`get_sch_from_sym()`, `descend_no_sch_file()` and `descend_schematic()` (the way DOWN; nothing
in `go_back()`); in `src/save.c` after `pop_undo()`, in `undo_gesture_note()`, the
`undo_park_*` functions and the new `hand_start_*` and `undo_trip_*` at the file's end
(nothing in `save_schematic()`, `carry_check()`, `level_from_tab()`, `level_backup_note()`
or `level_backup_forget()`); in `src/xschem.h` a field among the undo fields and
declarations after `undo_gesture_note`'s (mine: a field after `sch_saved_elsewhere`, a
declaration after `drop_owned_backup`'s). No line of F's stands in a hunk of mine. What
meets by meaning and is NOT run together anywhere: F's `undo_trip_*` (read from its comment
only, not run by me: the undo list parked at a trip of the product and given back at home),
and my way up of issue 2097, which loads the cell as saved; a trip made from a tab that only carried is issue 2097's Limit about the product's
walks (they write the autosave file as before). The merged copy must run my two suites
beside F's on the three arms. F's copy stands on the older base and is F's to carry.

**For D (repair pass 1; read only in `/home/analog/g11d`, which stands on A1, E, B and C).**
D's uncommitted lines in `src/actions.c` are in `load_refused_there()` and `ask_new_file()`,
not in `go_back()`; the second reading measured that this part's C diff applies to D's copy
and to the trunk `g11z` with `git apply --check` (nothing written). By meaning: D's doors
that load another sheet reach `save_schematic()` through their own question, so a `No`
there writes the autosave file as at any other door (rows D6, D7 for Clear and a typed
load; no row of D's doors).

**`tests/run_regression.tcl` IS JOINED BY HAND**: its two lists do not apply as a patch (the
second reading's `git apply --check`): my two names go into EACH list, `hcases` and `dcases`,
after B's last line and before `"headless/test_no_untitled_litter"`, then
`tclsh /home/analog/gbs15/R11/check_lists.tcl <copy>`.

**For the join of the lists.** `tests/run_regression.tcl`: my two lines stand after B's last
line in each list. The quiz bank: my three entries stand after part 1's
`save-anyway-no-stops-the-door`; `info complete` says 1. The proofs quote lines that are
mine alone (`static void backup_after_declined_save(void)`, `if(xctx == asked_in)
backup_after_declined_save(); /* issue 2098 */`, `static void go_back_stop_log(int what)`,
`go_back_stop_log(what); /* issue 2098: a Cancel leaves no live line */`,
`if(sheet_only_carried(bak)) return;` (repair pass 1), `static int
only_carried_and_no_file(void)`, `else if(walk == 0 && only_carried_and_no_file()) return
1;`, `is shown as it is saved: this tab only carried`): a join that re-indents them reddens
`test_startup_quiz`.

## Part 2: rows and how each was seen red

"Before" is the code before this part: `src/save.c`, `src/actions.c` and `src/xschem.h` of
`2255adb13` put in place of mine (`git show HEAD:...`), built, the suite run, mine put back
and built again (`p2/make_before.log`, `p2/s2098_logdir_before.txt`; `p2/make_before2.log`,
`p2/before2.txt`).

- `test_no_at_a_save_writes_autosave_2098` (29 checks with the action log on): RED before, 17
  rows of the 27 it then held: W1, W2, D1 to D7, D1x, D8, D9 (no autosave file after the
  `No`), N5 (no sentence at a write that fails: nothing was tried), G1 to G4 (the live line
  `xschem go_back` and no comment; the replay in a fresh xschem stood at the way up's
  question until the row's bound: `waiting level 1 sheet blk.sch modified 1`). GREEN before
  and after (guards):
  O1, O2 (the next way down and up, the close with `No`), N1 to N4 (what is not written), G5,
  Z1, E1, E2. Two rows were added AFTER that run: N6 (a symbol in hand at the `No`: the file
  holds the sheet without it) and G1k (Cancel by Ctrl-e: the same branch of `go_back()` as
  G1). Both were seen red in a SECOND run on the code before this part, at the end of the
  pass (`p2/before3.sh`: `src/save.c` and `src/actions.c` of `2255adb13`, my `src/xschem.h`
  kept; `p2/s2098_logdir_before3.txt`): 19 FAILED, 10 passed of the 29, the 17 above and N6
  (no file is written at all) and G1k (the live line, no comment). My two files were then put
  back, compared byte for byte with the copies kept in `p2/mine3/`, and the copy built again.
- `test_way_down_of_a_tab_that_only_carried_2097` (13 checks): RED before, 5 rows: S2 (the
  file made anew, the close asked `unsaved new`, and its Yes, Yes wrote R1 back into the
  cell), S2u (the way up showed the older bench with its `*`; the next save asked), S2e (the
  other sentence), S3, SQ. GREEN before and after (guards): K1 to K5, Z1, E1, E2.
- Part 1's suite: R2, R2y, L4 were red on my build until turned (the table above).

## Part 2: cards

The common steps are part 1's (the user's start line with `--norecent`; click V5, Delete;
click x1, File > `Open selected schematic in new window`, `OK` at `Already open`; in the new
tab Edit > `Pop`; the first tab: click V4, Delete, File > `Save`; click the second tab).
Driven off screen at 1366x768 with the Tip of the day on: `p2/logs/reh_a1366.txt` (steps 1 to
12), `p2/logs/reh_b1366.txt` (13, 14); the way down there by the toolbar's `Push schematic`
command, the deletions and tab switches by command.

**P2-L1 (look, built; issue 2097): the tab that only carried goes down and asks nothing.**
- To try: the common steps. In the second tab (it shows the bench with `*`, V5 gone, V4
  there): click x1 and go down (the toolbar's `Push schematic`). No `tb_bandgap~.sch` is
  beside the cell. Edit > `Pop`: the bench comes as saved (V5 and V4 gone), no `*`; the
  status line reads `See the Command window: 'tb_bandgap.sch' is shown as saved; this tab
  only carried the sheet it showed before.` Go down again and press Ctrl-w with the pointer
  on the sheet: no box, the tab closes, the cell is as the first tab saved it.
- Before: the way down made the autosave file anew, Ctrl-w asked `Save changes before
  closing?`, and `Yes` (then `Yes`) wrote V4 back into the cell.

**P2-L2 (look, built; issue 2098): a Quit stopped at `No` leaves the edit in the autosave file.**
- To try: one tab on the bench; click V3, Delete; click x1, File > `Open selected schematic
  in new window`, `OK`; Edit > `Pop` there; click V2, Delete; File > `Save` (no autosave file
  is left). Click the first tab; File > `Quit Xschem`; `Yes`; `No` at `Another tab or window
  of this xschem has saved 'tb_bandgap.sch' since this tab read it.` The Quit stops; beside
  the cell stands `tb_bandgap~.sch` again, with this tab's sheet (V3 gone, V2 there).
- Before: no file there after the `No`.

**P2-D1 (delegated A2-1, built): a way up that was not made is a comment in the session log.**
- Before: Cancel at Edit > `Pop` left `xschem go_back` in the log; a replay ran the way up
  once more and stood at its question.
- Now: `# declined: xschem go_back` (also shown in the Command window); after `Yes` and a
  `No` at either of the save's questions `# not saved, answered No: xschem go_back`; after a
  write that failed `# failed: xschem go_back`.
- NO HAND STEPS (repair pass 1, ruling R5). The way up that is not made needs an EDIT IN THE
  BLOCK, and in the user's start line every block of the bench is a file of the tree (the
  library `sky130_tests_ase` of the tree's `library.defs`; only the bench folder can be a
  scratch copy): an edit there, even one never saved, writes `bandgap~.sch` beside the
  tracked file. No steps of a few lines in the user's form reach a block in a scratch folder.
  What reads it: rows A2098-G1, G1k, G2, G2n, G3, G4 (the log's lines; G1 to G4 replayed in a
  fresh xschem) and G5 (the way up that is made), with `--logdir` on the display. Seen once
  in the user's form before the ruling (`p2/logs/reh_b1366.txt` step 14: the log's last lines
  `xschem descend -inst x1 | xschem set readonly 0 | xschem delete | # declined: xschem
  go_back`), in the run that caused the incident; that probe no longer edits a block of the
  tree (`p2/reh/reh_p2b.tcl`, `p2/logs/reh_c1366.txt`).
- The other option: the live line stays, and a replay asks again. Undo: the four calls in
  `go_back()`.

**P2-D2 (delegated, ruling R8, built): the `No` writes at EVERY door whose save asks.**
- The card names a Quit. The other option: only at a Quit. Undo: the write is in
  `save_schematic()`; a Quit alone would need the door's name there.

**P2-O1 (OPEN; HIGH by the brief's rule; OLDER, as before the round; the card's road three): the
tab that only carried still writes its older bench over the first tab's newer autosave file
when the first tab did NOT save, with nothing asked or said.**
- Rank and words are the second reading's (its F1; I had ranked it MEDIUM): HIGH by the rule
  "an older sheet written over a newer one with nothing asked". Before the round and now the
  same, line for line (`Av/p2/ulogs/r3o.txt` against `r3a.txt`): this part made it neither
  worse nor more silent.
- Steps, as the reader typed them at 1366x768 (`Av/p2/ulogs/r3a.txt`): the user's start line
  on a scratch copy of the bench folder. Click V5, Delete. Click x1, File > `Open selected
  schematic in new window`, `OK` at `Already open`. In the new tab Edit > `Pop`: the bench
  with `*`, V5 gone, V4 there. Click the first tab; click V4, Delete; do NOT save
  (`tb_bandgap~.sch` holds the sheet without V5 and V4). Click the second tab; click x1,
  Ctrl-x (down). Now `tb_bandgap~.sch` holds V4 AGAIN, the older bench, while the first tab
  reads `*` with V4 gone. The second tab's Ctrl-e shows the older bench with `*`; its Ctrl-w
  asks nothing and leaves that file.
- What is lost and when: NOTHING while the session lives (the first tab's Quit still asks,
  and `Yes` saves its newer sheet). The first tab's NEXT edit, or its own way down, puts its
  sheet back in the file. A crash inside that window loses ONE edit, the first tab's last,
  and the next start offers the older bench.
- ITS SECOND FACE (the reader's F3, MEDIUM; the same ground, one autosave file for a cell
  among the tabs): after a `No` at a save's question (issue 2098) the file holds the tab's
  sheet ONLY UNTIL THE OTHER TAB'S NEXT EDIT OR WAY DOWN, which writes that tab's sheet under
  the same name, unsaid. Steps: card P2-L2 as typed, then click the second tab (the one that
  saved), click V4, Delete: `tb_bandgap~.sch` is now that tab's sheet, nothing is said in the
  Command window, and the first tab's sheet is in its window alone again. Before this part
  the end state was the same (no file from the `No` on). Row A2098-O3; issue 2098's Limits.
- Options: (a) leave it (built). (b) Write nothing there too, and the next way up takes the
  first tab's sheet with the sentence: then, when the first tab is closed with `No` while the
  second is below, the edit that was answered `No` shows in the second tab (the tenth
  round's stop). (c) As (b), and a tab that only carried gives up its hold on the file, so
  that a `No` in the first tab removes it and the second tab comes up to the saved cell.
  (b) and (c) decide issue 2040's Open 2 and 3 for this pair of tabs: the user's.
- Recommendation: (c), after issue 2040's Open 3 is answered.

**P2-O2 (OPEN): after a `No`, when another tab's file stands under the name, nothing is said.**
- The tab's edit is then in its window alone, as before this issue. Options: leave (built);
  one sentence there (new words).

**P2-C1 (confirm): the way-down step is built only where no autosave file is there.** Why:
above. The alternative is P2-O1's (b) or (c).

**P2-C2 (confirm): where the sentence of the way up is said, and its words.** It is said at
every ASKING form of the way up; driven: Edit > `Pop`, Ctrl-e, a typed `xschem go_back`, and
a script's `xschem go_back` too (the reader's row `e_script`); BackSpace, the toolbar and the
context menu call the same form and were not driven. It is NOT said at `xschem go_back 0` (the form that asks nothing), not at a
netlist made from that tab, and not at the walk of a close, which goes up unasked; measured:
without this the sentence was said into the Command window while the tab was being closed
(`p2/r3.txt`). The other option: at every way up.

**P2-C3 (confirm): the `No`'s write is the way down's writer and keeps the tab's marks; a tab
that holds nothing of its own keeps its marks and no file.** A tab that only carried the
bench (part 1's road one) and says `No` at its save's question writes NOTHING (repair pass
1, ruling R1; row D8 at Ctrl-s, Ctrl-w and Quit): its sheet is older than the cell the other
tab saved, and a file of it would be offered at the next start as unsaved edits newer than
the cell (the reader's chain `c98` / `c98w`: `Yes` there and File > `Save` put the saved
deletion back into the cell with nothing more asked). It still counts as a tab that only
carried, so its next way down writes nothing either (issue 2097). One test,
`sheet_only_carried()`, answers both. For a tab with an edit of its own the write is as
built (rows W1, W2, D1 to D7, D9). The other options: write there too (the first build of
this part); `write_backup()`, which would make the sheet count as edited here.

**P2-C5 (confirm of the answer `write`): MET UNTIL THE OTHER TAB'S NEXT EDIT.** "The edit is
then in a file again as soon as you said `No`" holds from the `No` until the other tab (the
one whose save made the question; it is always open in that state) edits again or goes
down: that tab's sheet is then written under the same name and nothing says so (P2-O1's
second face; row A2098-O3). Not a loss made here: before this part there was no file from
the `No` on. Keeping the two tabs' unsaved sheets apart is issue 2040's open ground.

**P2-X1 (DEFECT, MEDIUM, OLDER, beside the item; nothing built): two xschem PROCESSES on one
cell take each other's autosave file.**
- What the designer sees: nothing, in either xschem. The unsaved edit of one of them is then
  in no file; a crash of that xschem loses it, and the next start offers the other one's
  sheet.
- Steps (two xschem started from two terminals on a scratch copy of the bench folder, both
  up before the first edit): in the first, click V5, Delete (its sheet is in
  `tb_bandgap~.sch`). In the second, click V4, Delete, File > `Save`, then click V3, Delete:
  `tb_bandgap~.sch` now holds the SECOND xschem's sheet, and the first one's deletion of V5
  is on its screen alone. In the first, click V2, Delete: its sheet goes over the second
  one's file. Nothing is asked or said. Measured by the second reading with a real second
  process started from its probe on the suites' fixture (`Av/p2/fx_x3_g11a.txt` and
  `fx_x3_g11o.txt`, rows `n_proc`, `n_proc2`: the same before the round and now); NOT typed
  by a hand in the user's form, by the reader or by me.
- This part's write at a `No` is not part of it: it looks first and left the other
  process's file byte for byte and time for time (`n_proc2`, twice).
- Recommendation: `leave` for now. The size of a cure is UNKNOWN: not sized (the rule that
  keeps tabs of one xschem off each other's file lives in one process's memory; two
  processes share only the file's name).

**P2-C4 (confirm): part 1's rows R2, R2y, L4, L5 are turned** (the table in `Part 2: Join`).

## Part 2: decisions that are the user's

P2-O1 and P2-O2 (open), P2-D1 and P2-D2 (delegated), P2-C1 to P2-C5 (confirm), P2-X1 (a
defect card, nothing built), all above.
COMMON point 76, what was searched before building: `/usr/bin/grep -rl` under
`doc/claude/issues` for `only carr`, `carried the bench`, `answered .No.`, `Save anyway`,
and for `go_back` together with `session log` or `action log`; the Open lists of issues
2040 and 2077 read whole; `bash tests/headless/owed.sh show` read (`p2/owed_show.txt`:
nothing about a way up that was not made, a `No` at a save, or a tab that only carried; the
entries about the replay door (issue 1619) and about the autosave at the way down (issues
1951, 1952) are other questions). Issue 2040's Open 2 and 3 cover P2-O1's (b) and (c):
nothing of them is built. The way-down step itself is the user's own answer (`ask`, "then,
as a second step").

## Part 2: what changed that nobody asked for

- After a `No` the tab owns an autosave file where it owned none: the other tab's next edit
  goes over it, as over any other tab's file (issue 2040's rule; nothing new is said).
- `backup_ahead` is set when the `No`'s write fails (the next way down then says its own
  refusal, as after an edit whose write failed).
- The Command window shows the comment line of a way up that was not made (the echo of
  `log_action()`), where it showed the live line.
- A tab that only carried no longer reads `*` after the way up of issue 2097 (it shows the
  saved cell), and its close, on that road, asks nothing: the card's own second step.

## Part 2: neighbouring states tried

Two tabs (every row); a block one level down (D9, G1 to G4); the autosave off (N3); a folder
that takes no new file (N5); a symbol in hand at the `No` (N6: the save gives it up, the file
holds the sheet without it); a file that cannot be written at the save (G3); a file this
xschem did not write under the name (N2, written by the row: not a second xschem process);
the box closed by its corner (D1x); an answer after another tab came in front (G4); Cancel
by the key Ctrl-e (G1k); `u` after the way up (S2u); the first tab closed with `No` in both
orders (K4, K5); windows in place of tabs (two probes that print, `p2/win.tcl` for issue
2097's road and `p2/win2.tcl` for a Quit and a save stopped at `No`: as with tabs; see `Part
2: suites run`); the user's form at 1366x768 with the Tip of the day on (the cards). No display: nothing is
asked, so nothing of issue 2098 runs; the rows of issue 2097 need the door (a display).

## Part 2: gaps I know of

- NOT RUN: two xschem PROCESSES on one bench; twenty tabs; a full disk; an edit made while
  the box is up; a wire being drawn or a move under way at the `No` (the doors give them up
  before their box, issues 2028 and 2113: not driven here; a symbol in hand is row N6); a
  second ASE-L session window; 1920x1080 (no box or form is new in this part: the boxes are
  part 1's); the family's suites in windows (two probes that print, no row: in windows only
  the Quit and a hand's `xschem save` were driven for issue 2098, not Ctrl-w, the close
  button or the way up).
- Rows N6 and G1k were added after the first run on the code before this part and were seen
  red in a second one at the end (`Part 2: rows and how each was seen red`).
- The way up's Cancel by BackSpace, the toolbar and the context menu: the rows use Edit >
  `Pop` and Ctrl-e; the same C branch, not driven.
- No row has my sentence of the way up and one of item E's said at the same way up.
- A replay of road two (two tabs) is not asserted: the session log holds no switch of tabs
  (older; part 1's `skip: A2096-L5`).
- Rehearsal step 15 (`Yes` and a write that fails, in the user's form) did not end: the
  probe's poll does not answer the save's alert, and the run ended at its `timeout` (200 s).
  Row G3 covers the case on the fixture.
- Time and memory: no figure taken. The way down gains one `stat`; the `No` one write of
  the sheet (the way down's own writer, once).

## Part 2: findings

### F1 HIGH BY THE BRIEF'S RULE (the second reading's rank; I had written MEDIUM), OLDER, as before the round (the card's road three): open card P2-O1
The tab that only carried still writes its older bench over the first tab's newer autosave
file when the first tab did not save, with nothing asked or said. Measured on my build and
before (`skip: A2097-M`), and by the second reading in the user's form, line for line the
same before the round and now. Nothing is lost while the session lives; a crash inside the
window loses one edit. Not built: its cure is issue 2040's open question (the user's).

### F2 LOW, OLDER, SEEN IN MY PROBE ONLY: the box of Edit > `Pop` came up without the keyboard
`reh_b1366.txt`, step 14: the entry invoked by command while the keyboard was in the Library
Manager's list: `keyboard: .libmgr.pw.lib.lb; grab: .dialog`, and an Escape sent to the box
did nothing. A hand's click on the menu moves the keyboard to the main window first (part
1's steps, pressed after a key on the sheet, read `keyboard: .dialog`). Not driven by a real
click on the menu; not built. To see it: the probe `p2/reh/reh_p2b.tcl`.

## Part 2: what the driver must decide

1. P2-O1 (road three): leave, or build (c) after issue 2040's Open 3.
2. P2-C1: take the narrower way-down step as built, or take it out (one line in
   `carry_check()`, one in `level_from_tab()`; the rows S* and the four turned rows of part 1
   go with it).
3. Whether the look cards P2-L1 and P2-L2 go on the page.

## Part 2: suites run (the changed build; `p2/runfam.sh`, verdict lines in `p2/fam_2.txt`)

Every run is `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private SUITE_TIMEOUT=400 tests/headless/run_suites.sh [--nogui|--logdir]
<suite>`, one at a time (`p2/run.sh`); the display is the private Xvfb, 1920x1080x24, openbox.

| what | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_way_down_of_a_tab_that_only_carried_2097` (new) | PASS, 2 checks | PASS, 13 | PASS, 13 |
| `test_no_at_a_save_writes_autosave_2098` (new) | PASS, 2 | PASS, 23 | PASS, 29 |
| `test_save_asks_after_another_tabs_save_2096` (part 1's; rows R2, R2y, L4, L5 turned, R2e new) | PASS, 4 | PASS, 73 | PASS, 82 |
| the family, these three in it (the lists are in `p2/runfam.sh`: the brief's family, the suites of issues 2040 and 2041, the suites of items B and E picked into this copy, the fences, and what a grep of `tests/` finds for the functions touched) | 39 of 39 PASS | 65 of 65 PASS | 28 of 28 PASS |

- The table's last line is the second family run (`p2/fam_2.txt`, 05:44 to 05:56 by `date`): 132
  runs, no `FAIL`, `TIMEOUT` or `NORESULT`. The FIRST family run (`p2/fam_1.txt`, 05:34 to 05:43)
  had 131 PASS and 2 FAIL, `test_drag_abort_backup_1716` (8 rows) and
  `test_close_other_window_1720` (14 rows) on the display: both read `schematic is read-only`
  on the tree's own `bandgap.sch` of this copy, which MY rehearsal probe had left read-only.
  Not the code: see `Part 2: about my own runs`. Both are green in the second run.
- The skip lines of my two suites: with no display the rows S, K, M of issue 2097 and W, D, O,
  N of issue 2098 do not run (nothing is asked with no display; the door that opens a block
  in a new tab needs one), which leaves the two fixture checks; the rows G of issue 2098 run
  only with the session log open on the display (`--logdir`); `A2097-M` (road three) is
  measured and printed, not asserted, on the display and with the log.
- THE LAST CHECKS, after the last build (06:02, a comment's wording in `src/actions.c`;
  `p2/final.txt`, 06:04 to 06:07): the three suites of the table on the three arms with the
  same counts; `test_startup_quiz` PASS on `--nogui` (588 checks) and on the display (673);
  `test_selflog_grep_guard` (391), `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_registered_banner_1626` (10), `test_no_untitled_litter` (21, and 21 on the display)
  PASS on `--nogui`; `test_descend_goback_selflog` PASS with the log. 18 runs, 18 PASS. (A
  19th name in that list was mistyped by me and named no suite: the suite of issue 2116,
  `test_way_up_answered_after_another_tab_2116`, is in the family run above, on the display
  and with the log.)
- `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11a` (`p2/check_lists.txt`, rc
  0): both lists end at `headless/test_no_untitled_litter` with no name twice, the two
  terminators are there, the quiz bank is complete with no id twice.
- ON THE CODE BEFORE THIS PART (as under `Part 2: rows and how each was seen red`: the files
  of the copy's `HEAD` built, the suite run, mine put back, compared, built again):
  `test_no_at_a_save_writes_autosave_2098` with the log: 19 FAILED, 10 passed
  (`p2/s2098_logdir_before3.txt`, the suite as it is handed over; the first such run,
  `p2/s2098_logdir_before.txt`, held 27 rows and had 17 red): W1, W2, D1 to D7, D1x, D8, D9,
  N5, N6, G1 to G4, G1k; green on both sides (guards): O1, O2, N1 to N4, G5, Z1 and the
  fixture's two.
  `test_way_down_of_a_tab_that_only_carried_2097` on the display: 5 FAILED, 8 passed
  (`p2/before2.txt`): S2, S2u, S2e, S3, SQ; green on both sides: the K rows, Z1, the fixture's.
- ON THE BUILD OF BEFORE THE ROUND (`XSCHEM=/home/analog/g11o/src/xschem`, with the log;
  `p2/on_o_*.log`, the whole output of the second in `p2/on_o_2098_full.txt`):
  `test_way_down_of_a_tab_that_only_carried_2097`: 6 FAILED, 7 passed: S2, S2u, S2e, S3, SQ, K2.
  `test_no_at_a_save_writes_autosave_2098`: no verdict, the program ENDS (exit 134, `free():
  invalid pointer`) in row G4's road, a `Yes` at the way up's question given after another
  tab came in front: that is issue 2116, cured in this round by item E and in this copy.
  Before it ended: W1, W2, D1 to D7, D1x, D8, D9, O1, O2, G1, G2, G3, G1k red, and the group N
  stopped at its first read of an autosave file that was not there.
- Windows in place of tabs (`p2/win.tcl`, `p2/win.out`, rc 0): issue 2097's road is as with
  tabs (no file after the way down, the saved cell and the sentence at the way up, nothing
  asked at the close). Issue 2098's half of that probe did not get two windows on the bench
  (the `Already open` box answered, no question followed) and measured nothing; it was made
  again as `p2/win2.tcl` (`p2/win2.out`, rc 0), the second window being the door's, gone up
  to the bench: it deletes R1, the first window deletes RD and saves (the autosave file is
  gone), Quit in the second window, Yes, `No` at `Another tab or window of this xschem has
  saved ...`: no exit, the autosave file is there with the second window's sheet (R1 gone,
  RD there), the cell as the first window saved it; the file removed by hand and `xschem
  save` from a hand there, `No`: written again. As with tabs. A probe that prints; no row.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The compiler says
  the same six `discards 'const' qualifier` lines before and after (none in a line of mine).
- NOT RUN: the full regression (the rules), `full_audit.sh`, any run on `:0` or the user's
  screen, the suites with windows, two xschem processes, the ported tree.

## Part 2: about my own runs

- The clock at the start: Thu Dec 10 04:58:07 MST 2026 (`date`). Every build, suite, probe and
  rehearsal went one at a time, niced, behind `ok_to_run.sh`, under its own `timeout`; the
  guard's waits are counted under `Part 2: the last run, and the time`.
- No `kill`, `pkill` or `killall`; no bare `./src/xschem`; nothing started on the user's
  screen; no `git` command that writes; no sub-agent; the environment never printed.
- Two rehearsal runs in the user's form (`p2/reh/reh.sh`, 1366x768, the Tip of the day on)
  ended at their own `timeout 200` (rc 124) and not at their last step: the first raised at
  step 13 (the block opens read-only in that form; the second probe takes Edit > `Make
  Editable` first), the second stood at step 15's alert. What each printed up to there is in
  `p2/logs/reh_a1366.txt` and `reh_b1366.txt`; the cards quote only steps that printed.
- **AN INCIDENT OF MY OWN, REPAIRED.** Step 15 of the second probe made the block's file
  read-only on the disk to see a write fail. The block of the user's start line is NOT in the
  scratch copy of the bench folder: it is this copy's own tracked file
  `sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`. The run ended at its
  `timeout` before the probe's line that puts the mode back, so from about 05:33 to 05:42
  that file stood at mode 0444 in `/home/analog/g11a`, and the autosave file `bandgap~.sch`
  of step 13's edit (made in memory, never saved) stood beside it. Two suites of the first
  family run read the block as read-only and went red (above). Seen from their FAIL lines;
  put right by hand at 05:42:10: the mode back to 0644 and `bandgap~.sch` removed. Checked
  then and again at 06:07: `git hash-object` of the file is the index's `cfb378ba183b`, so
  no byte of it changed (the `Yes` never wrote); `git status --short --ignored sky130A` is
  empty; the same file in `/home/analog/dev/xschem-claude` and in `/home/analog/g11o` has
  its older time and mode 644 (neither was touched: the probe ran in this copy alone). Step
  15 is taken out of `p2/reh/reh_p2b.tcl`; row G3 has the case on the fixture. The lesson for
  the next rehearsal: a probe changes no mode of a file outside its scratch folder, and a
  probe that changes one inside it restores it in a `catch`/`finally` and not in a later line.
- The 2098 suite on the build of before the round ended by abort (above) and so left its
  scratch folder `tests/headless/.scratch/_no_writes_autosave_2098_<pid>` in this copy
  (ignored by git); the one my second such run left is removed.
- One grep of mine over the session's `tasks/*.output` matched files of other agents of the
  session; only the tool's short preview came back, nothing of it is used or kept, and the
  search was made again over my own task ids.
- `bash tests/headless/owed.sh show` was READ for the point-76 search (`p2/owed_show.txt`);
  the ledger is not written.
- Left in my folder `p2/`: the probes, the logs, `mine1/` to `mine3/` (my two C files, kept
  while the code before this part was built), `reh/bench.*` (scratch copies of the bench
  folder of the rehearsals), `logd_o/` (the session log of the run on the older build).

## Part 2: files changed (`git status --short`: 11 lines, nothing committed)

On top of `2255adb13` (the three commits of the copy are as they were):

    M  doc/claude/left_1915_batch/receipts/R11-A-fix.md      this part, from `## Part 2` down
    M  src/actions.c                  go_back_stop_log(); go_back(): the three stops' log, the sentence's call
    M  src/save.c                     backup_after_declined_save(), only_carried_and_no_file(), way_up_carried_say();
                                      save_schematic(), carry_check(), level_from_tab(), level_backup_note(),
                                      level_backup_forget()
    M  src/startup_quiz_bank.tcl      three questions after part 1's
    M  src/xschem.h                   the field sch_backup_unwritten[], the declaration of way_up_carried_say()
    M  tests/headless/test_save_asks_after_another_tabs_save_2096.tcl   R2, R2y, L4, L5 turned; R2e new
    M  tests/run_regression.tcl       two names in each list, after E's and B's lines
    ?? doc/claude/issues/2097-...md
    ?? doc/claude/issues/2098-...md
    ?? tests/headless/test_no_at_a_save_writes_autosave_2098.tcl
    ?? tests/headless/test_way_down_of_a_tab_that_only_carried_2097.tcl

`doc/claude/issues/NUMBERING.md` is not touched (the driver's). Nothing under `sky130A` is
changed or left (`git status --short --ignored sky130A` is empty).

## Part 2: the last run, and the time

- Started Thu Dec 10 04:58:07 MST 2026; this section written Thu Dec 10 06:11:04 MST 2026 (both by `date`).
  The guard held my runs for 300 s in all (180 s before the first build, 60 s twice in the
  second family run); the limit of 110 minutes is not reached.
- The order at the end: the second family run (05:44 to 05:56), the two suites on the build
  of before the round and the windows probe (to 05:59), the last build (06:02, rc 0), the
  last checks (06:04 to 06:07, 18 PASS) and `check_lists.tcl`, the second run on the code
  before this part with my files put back and the copy built again (06:07 to 06:09; the
  2098 suite then ALL PASS, 29 checks, with the log: `p2/s2098_logdir_after3.txt`), the
  second windows probe (06:10).
- The copy is left BUILT from the files as they stand (`src/xschem` of 06:09, after the last
  change to a C file); `git status --short` has 11 lines; nothing is committed.
- What is done: issue 2098 (the write at a `No`, every door whose save asks), the delegated
  log line of a way up that was not made (A2-1), issue 2097 in its narrower reading, three
  quiz questions, two issue files, two suites registered in both lists, four rows of part
  1's suite turned. What is not: road three of issue 2097 (open card P2-O1: the user's
  question of issue 2040), the tab back in its block after a `No` under Ctrl-w (R7: one
  Limits line in issue 2098), rows for windows, a rehearsal at 1920x1080.


## Part 2: repair pass 1 (the rulings `/home/analog/gbs15/R11/rulings11_A2.md` on the reading `/home/analog/gbs15/driver/verify11_A2.md`)

Started Thu Dec 10 07:13:11 MST 2026 (`date`); limit 50 minutes. Where this section and the
text of part 2 above differ, this section holds; the cards, the Join, the issue files and
finding F1 above are already changed in place. Probes and logs: `p2/rp1/`.

### What is built

- **R1 (the reader's F2): a `No` in a tab that ONLY CARRIED writes nothing.** One small
  function, `sheet_only_carried(const char *bak)` (`src/save.c`, right before
  `only_carried_and_no_file()`): the sheet came up from the file of a line of edits this
  window shares with another tab, no edit was made here since, and the autosave file's name
  is the one the sheet was taken from. `only_carried_and_no_file()` asks it and then looks
  for the file; `backup_after_declined_save()` asks it before its own look and returns. A
  tab that holds nothing of its own keeps its marks and no file.
  Row A2098-D8 is TURNED: it read "Ctrl-w, Yes, No: ... that sheet is in the autosave file
  again"; it reads "Ctrl-s; Ctrl-w, Yes; Quit, Yes; No at the save's question each time: the
  tab stays on the bench with the sheet it carried and its mark, NO autosave file is made,
  the cell is as the first tab saved it". Seen RED on the binary of before the repair
  (`p2/rp1/red_old_binary.txt`: the file was there at each of the three doors), green after
  the build. Rows W1, W2, D1 to D7, D1x and D9 (a tab with an edit of its own) are not
  touched and stayed green on both binaries.
  In the user's form at 1366x768 (`p2/reh/reh_p2c.tcl`, `p2/logs/reh_d1366.txt`): the common steps
  (the second tab only carries the bench: `*`, V5 gone, V4 there; the first tab deleted V4
  and saved; nothing beside the bench), then in the second tab Ctrl-s, `No`; Ctrl-w, `Yes`,
  `No`; File > `Quit Xschem`, `Yes`, `No`: after each, `beside the bench: {}` (no
  `tb_bandgap~.sch`), the tab stays with its `*` and V4, the cell without V5 and V4; the
  Command window's last line after the first is `# not saved, answered No: xschem save`.
  So the reader's chain `c98` has no file left for the next start to offer. The run ended by
  itself (exit 0); the tree read before and after it is the same (`p2/rp1/tree2_*.txt`).
- **R2 (F1 and F3): no code.** Card P2-O1 carries the reader's rank (HIGH by the rule) and
  words, the steps as typed at 1366x768, and F3 as its second face; issue 2098's Limits
  gained the line; a new confirm card P2-C5 says the answer `write` is "met until the other
  tab's next edit"; finding F1 above carries the reader's rank.
- **R3 (F4): one defect card, P2-X1, nothing built.** Issue 2098 says in one line that the
  write at a `No` leaves another process's file, and names the reader's rows as measured by
  hand: a row that starts a second process which edits and saves at the right moments is
  not a few lines in the suites' fixture (the G rows start a second xschem only after the
  first is done with the files).
- **R4 (F5, F6): papers.** Issue 2097's Limits: the autosave file removed by another program
  while the first tab has not saved; where the sentence is said (also card P2-C2), with the
  forms that were driven and the ones that were not.
- **R5 (F7): card P2-D1 has NO hand steps and names its rows** (no steps of a few lines in
  the user's form reach a block in a scratch folder: every block of the bench is a file of
  the tree's library). `p2/reh/reh_p2b.tcl` edits the block ONLY when its file stands under
  the run's scratch folder; else it says so, edits nothing, changes no mode, and goes up.
  Run once so (`p2/logs/reh_c1366.txt`, exit 0 by itself in 5 s): `the block: bandgap.sch ;
  under the run's scratch folder: 0`, `NOT EDITED`. The tree read before and after
  (`p2/rp1/tree_before.txt`, `tree_after.txt`, equal but for the clock): `git status --short`
  11 lines, nothing ignored or new under `sky130A`, no file with a `~` there, no read-only
  file there, `bandgap.sch` mode 644 with the index's blob `cfb378ba183b`.
- **R6 (F8, F9, F10).** F8: the last checks below are on the last build (`p2/rp1/make_r1.log`,
  07:17, rc 0; nothing was built after it). F9, three rows, each a few lines in the suites'
  own fixture: A2098-O3 (the other tab's next edit after a `No` writes that tab's sheet
  under the name and says nothing: pins R2's Limit), A2097-S2c and S2q (Ctrl-w and Quit in
  the state of S2e), A2098-G2n (the log's line after `Yes`, `No` at part 1's question at the
  way up: `# not saved, answered No: xschem go_back`, no live line). These four pin what is
  already so: green on the binary of before the repair and after it (O3 was red once, for my
  own counting: with the log open the Command window gets the log's echo of the edit, which
  the row now leaves out). F10: `Part 2: Join` names F and D, and says that
  `tests/run_regression.tcl` is joined by hand.
- **The quiz.** `no-at-a-save-writes-the-autosave-file` now says "a tab that made an edit of
  its own", its explanation names the tab that only carried, and its proof quotes the new
  line `if(sheet_only_carried(bak)) return;`. The first wording of the explanation was over
  its budget (row A9 of `test_startup_quiz`: 492 of 420 characters), seen in the family
  run's arm with no display; shortened; the suite run again on both arms after it.

### Suites run, after the last build (`p2/rp1/make_r1.log`)

Every run through `p2/run.sh` (the guard, niced, `env -u DISPLAY AUDIT_DISPLAY=private`,
`SUITE_TIMEOUT=400`), one at a time; `p2/rp1/chain.sh` (`fam_r1.txt`, 07:18 to 07:31) and
`p2/rp1/chain2.sh` (`quiz_again.txt`).

| what | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| `test_way_down_of_a_tab_that_only_carried_2097` | PASS, 2 checks | PASS, 15 | PASS, 15 |
| `test_no_at_a_save_writes_autosave_2098` | PASS, 2 | PASS, 24 | PASS, 31 |
| `test_save_asks_after_another_tabs_save_2096` | PASS, 4 | PASS, 73 | PASS, 82 |
| the second reading's list (`Av/p2/fam_list.txt`: 29 names, 2096 and the fences `test_startup_quiz`, `test_issue_stamp`, `test_home_isolation`, `test_no_untitled_litter` in it) with my two suites | 28 PASS, 2 self-skipped (the suites of issues 2040 and 2041 need a display), `test_startup_quiz` FAIL, then PASS (below) | 31 of 31 PASS | 31 of 31 PASS |
| beside the list | `test_selflog_grep_guard` (391), `test_registered_banner_1626` (10) PASS | `test_close_other_window_1720` (137) PASS | `test_descend_goback_selflog`, `test_other_writes_say_it_1975` (18), `test_key_mark_own_window_2078` (31) PASS |

- The one red of the pass: `test_startup_quiz` with no display, row A9 (my reworded
  explanation was 492 characters, the budget is 420). Shortened to 402; the suite again:
  PASS with no display (588 checks) and on the display (673); it had run on the display and
  with the log after the shortening already (673 each, PASS). `test_issue_stamp` again after
  the last edit of the issue files' text: PASS (102).
- `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11a` (`p2/rp1/check_lists.txt`,
  rc 0): both lists end at `headless/test_no_untitled_litter`, no name twice, the two
  terminators, the quiz bank complete with no id twice.
- RE-RUN of what the second reading ran: its 31 named suites on the three arms and its five
  beside them. NOT re-run: the wider family of my first pass (`p2/runfam.sh`).
- The build: `make -C src` compiled `src/save.c` alone (rc 0): one warning line, the older
  `discards 'const' qualifier` of that file (not in a line of mine), none new.

### What changed in the tree in this pass

`src/save.c` (the function and the one line; two comments), `src/startup_quiz_bank.tcl` (one
question), the two suites (D8 turned, O3, G2n, S2c, S2q new), the two issue files, this
receipt. `git status --short`: 11 lines before the pass and 11 after (the same files);
nothing committed. `src/actions.c`, `src/xschem.h`, `tests/run_regression.tcl` and part
1's suite are as the second reading read them.

### Gaps I know of (this pass)

- The reader's second start (`c98w`: the offer at the next start, `Yes`, File > `Save`) was
  not driven again: with no file after the `No` there is nothing to offer (row D8, and the
  rehearsal's `beside the bench` lines).
- P2-X1's steps were not typed by a hand in the user's form by anybody (the reader measured
  with a second process on the fixture).
- The four new rows were never red by the code (they pin states that are already so).
- NOT RUN: the full regression, `full_audit.sh`, `:0` or the user's screen, 1920x1080, the
  suites with windows, the whole family of the first pass (`p2/runfam.sh`): this pass ran
  the three suites of the item, the second reading's list and the fences, on three arms.
- The whole tree was not built anew: `src/save.c` alone was compiled (its one older
  `discards 'const'` line, none new).

### About my own runs (this pass)

- One process tree at a time, each start behind the guard, niced, under its own `timeout`;
  no `kill`; nothing on the user's screen; no `git` command that writes. The guard held my
  runs 120 s in this pass (60 s twice, in the family run).
- Two rehearsal runs in the user's form at 1366x768 (`reh_c1366`, `reh_d1366`): each ended
  by itself, exit 0. Around each, and at the end of the family run, the tree was read
  (`p2/rp1/tree_*.txt`, `tree2_*.txt`): the same every time (11 status lines, nothing new or
  ignored under `sky130A`, no `~` file, no read-only file, `bandgap.sch` mode 644 with the
  index's blob).
- I read (wrote nothing) in `/home/analog/gbs15/R11/Av/p2/`, `/home/analog/g11f` and
  `/home/analog/g11d` (`git diff` and `git log` there, for the Join).
- Left in `p2/rp1/`: the logs, the two chains, `section.md` (this section's draft); in
  `p2/reh/`: `bench.c1366`, `bench.d1366` (scratch copies of the bench folder).
- This section written Thu Dec 10 07:33:32 MST 2026 (`date`).

### What the driver must decide (this pass)

1. P2-O1 goes to the user as HIGH with its second face (F3), or as two cards.
2. P2-X1 (two xschem processes): `leave`, as recommended, or a card for a later round; a
   cure is not sized.
3. P2-D1 on the page without hand steps (it names its rows), or off the page.
