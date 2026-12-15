# R14-C: the session log, the replay stops where it must (issues 2252 to 2255; 2256 is part 2's)

Builder's receipt, item C of the third batch of the twelfth round. Copy `/home/analog/g14c`
(a linked worktree at `f50f009e9`: the landed `fb0fa086e` plus items E and B joined). The code
before: `/home/analog/g14trunk` at the same commit, built, read only (every "Before" below is
its binary, started as `XSCHEM=/home/analog/g14trunk/src/xschem tests/headless/run_suites.sh ...`
on this copy's suite files). Nothing is committed. Probes and run records:
`/home/analog/gbs15/R14/C/`.

This file is one receipt for the whole item. **Part 1 (this section, to the end of the file as
it stands now): O20 thing (1) (issue 2252), O17 (issue 2253), O23 (issue 2254), D57.1 (issue
2255).** Part 2 (O20 things (2) to (7), D123, the tab bar's `+` under issue 2256, issue 2240
Open 4 (a), the replay's END sentence) adds its own section below this one.

Changed or added, by full name:

- `src/scheduler.c`: new `replay_tab_stop()`, `replay_tab_why()`; in the dispatcher
  `xschem()` the branches `new_schematic`, `load_new_window`, `load`, `descend` (its `-inst`
  arm) and `apply_properties` (its third stop's sentence).
- `src/util.c`: new `log_external()`, `log_put()`; changed `log_action()`,
  `log_action_noecho()`, `log_output()`.
- `src/xschem.tcl`: new `descend_inst_no_go`, `tab_made_none`, `replay_tab_line_stop`; one
  line added in `open_sub_schematic`.
- `src/startup_quiz_bank.tcl`: three questions under a new topic `Where a replay stops`.
- `tests/run_regression.tcl`: four suites in both lists.
- Suites not made by me, changed: `tests/headless/test_snprintf_fmt_1608.tcl` (four link
  stubs), `tests/headless/test_replayed_form_line_keeps_cell_2168.tcl` (rows `I7b`, `I8b`).
- Issue file not made by me, changed: `doc/claude/issues/2168-...md` (its quoted sentence).

## Cards

| card | issue | suite | state |
|---|---|---|---|
| O20, thing (1) only | 2252 | `test_tab_line_that_makes_none_stops_replay_2252` | built |
| O17 | 2253 | `test_way_down_that_stays_stops_replay_2253` | built; its second thing measured again: it no longer stands |
| O23 | 2254 | `test_log_writes_name_once_2254` | built, where the fault is (see F2) |
| D57.1 | 2255 | `test_stopped_form_line_sentence_2255` | built (words only) |

Issue 2256 was given to the item and is NOT used by this part: it is part 2's.

## What the user saw, and why (measured FIRST, on the unrepaired build)

- **O20 (1).** A replayed `xschem new_schematic create {} <file>`, `xschem load_new_window
  <file>` or (on a display) `xschem load -gui <file>` whose file is already open in a tab
  made no tab, answered as if it had, and the door went on: the wire of the next line was
  drawn on the sheet that happened to be in front. The door's own `open_sub_schematic <name>`
  did the same where the name is no instance of the sheet. Before: rows K1, K2, K3, K4 red.
  The session's own case (the user typed the line and answered `Already open` with Cancel)
  wrote the live line, so its replay asked the box again: rows T1 to T4 red.
- **O17.** `xschem descend -inst <name>` that stays (the device is no block, or the block's
  schematic is not there) answered 0 to the door, the door went on and drew the next lines
  on the sheet above. Before: rows W1, W2, W3, P1 red; typed by hand the session's log held
  the live line: T1, T4 red.
- **O17, the second thing (a script's case after a second load).** Row M1: a script's
  `xschem apply_properties selected` with two devices selected, after the first load and
  after a second load, writes both devices both times. **Green on Before**: it no longer
  stands, so no card comes back for it. The row stays as a guard.
- **O23.** `src/xschem.tcl` sets `env(LC_ALL)` to `C`, so every xschem started BY an xschem,
  and one started under `LC_ALL=C`, has Tcl's system encoding `iso8859-1`. The log's writers
  wrote Tcl's own UTF-8 text raw; `source` reads the file in the system encoding, so the
  letter came back as two. Before: N1, N2, N3, N1b, N4 red. In an xschem whose encoding is
  UTF-8 the name was written once already (probe `p1/probe_enc.tcl`: bytes `c3 a9`); the
  reader's probe reproduced `c3 83 c2 a9` only in a child. See F2.
- **D57.1.** The third stop of a replayed property-form line said one sentence of more than
  300 characters with names of two letters. Before: S1, S2, S3 red.

## What is built

1. **Issue 2252.** `replay_tab_stop()` is called where a line that should make a tab or
   window made none: `new_schematic create|create_window` whose window count did not move;
   `load_new_window` at `Already open` answered Cancel, at the place-count refusal and at
   `no_tab`; a tab-making `load` at the unreadable-file probe, at `Already open` answered
   Cancel, at the place-count refusal and where the context did not change. At a replay
   (`replay_quit(live)` set and the line at the top level of the file) it raises: `<line>
   <file>: no tab or window came of this line here (<why>), so the lines after it would be
   carried out with other tabs than in the session that wrote the log. The replay stopped at
   this line. Open the sheets as that session had them, then give the log again.` Outside a
   replay it calls `tab_made_none`, which tells the session's log apart: a typed
   `load_new_window` / `load -gui` answered Cancel is written as `# declined: <line>`; a
   typed `new_schematic create` answered Cancel writes the tab's line `xschem new_schematic
   switch <win> <file>` (the session's tab did come in front), so the replay asks no box
   and ends as the session ended. `replay_tab_line_stop` gives `open_sub_schematic` the
   same stop for its "no such instance" refusal.
2. **Issue 2253.** In the `-inst` arm of `descend`: where the way down answered 0, a
   replay's line raises `xschem descend -inst <name>: this way down did not open the
   block's sheet here (<the way down's own reason>), so the lines after it would be carried
   out on another sheet than in the session that wrote the log. The replay stopped at this
   line. Start from the sheets that session had, then give the log again.` Typed by hand or
   called by a script it answers 0 as before; `descend_inst_no_go` turns the session's own
   typed whole line into `# declined:` so its replay is not stopped.
3. **Issue 2254.** Where Tcl's system encoding is not UTF-8, the three writers convert the
   line to the system encoding (`log_put()`), after a round trip proves nothing is lost; a
   line that cannot be converted whole is written byte for byte as before. Where the
   encoding is UTF-8 the old path is taken unchanged. A log written before is read as
   before (row N6).
4. **Issue 2255.** The third sentence is now `xschem apply_properties: instance <n> is
   named <cur> here and <was> in this line, and the replay cannot tell if it is the same
   device; the line changed nothing and the replay stopped here. The numbers are those of
   the session that wrote the log: replay it in an xschem started the same way` (for a
   device with no name: `instance <n> has no name here and is named <was> in this line,
   ...`). The first and second sentences are untouched.
5. Three tip-of-the-day questions (`replay-stops-way-down-that-stays`,
   `replay-stops-tab-line-that-makes-none`, `log-writes-file-name-once`); none for 2255
   (words only). Four issue files with valid stamps (`tree=fb0fa086e`).

## The rows, and how each was seen red

| suite | red on Before | green on Before (guards) | not seen on Before |
|---|---|---|---|
| 2252 | K1, K2, K4 (`--nogui`); K3, K7, T1, T2, T3, T4 (display) | K5, K5b, K6 | none |
| 2253 | W1, W2, W3, P1 (`--nogui`); T1, T4 (display) | W4, W5, W6, W7, P0, P2, T2, T3, M1 | none |
| 2254 | N1, N2, N3, N1b, N4 (`--nogui`); D1 (display) | N5, N6, N7, N8 | none |
| 2255 | S1, S2, S3 | S4, S5 | none |

K7 (the cure named by the stop, followed: the tab closed, the same log given again, it runs
to its end) and D1 were added after the first Before runs; the last Before run on the display
arm (`H_before_gui_2252_2254.txt`: 2252 `9 FAILED (3 passed)`, 2254 `6 FAILED (4 passed)`)
shows both red. N0 is printed only when the child with `LC_ALL=C` does not start or reports
UTF-8.

## What was run, on which arm, and what it said (the last state)

Build: three serial `make -C src` (rc 0 each; the last at 17:44:59; one older warning in
`my_strndup`, not mine). No source changed after it.

| what | `--nogui` | display | `--logdir` |
|---|---|---|---|
| 2252 | PASS 6 | PASS 12 | PASS 12 |
| 2253 | PASS 11 | PASS 15 | PASS 15 |
| 2254 | PASS 9 | PASS 10 | PASS 10 |
| 2255 | PASS 5 | PASS 5 | PASS 5 |
| the family, nine suites (2232, 2231, 2192, 2233, 2234, 2228, 2168, 2229, 2240) | 9/9 PASS | 9/9 PASS | 9/9 PASS |
| fences | 30/30 PASS | 28/28 PASS | 28/28 PASS |
| after the papers | 7/7 PASS | not run again | 3/3 PASS |

Skip lines (uncounted): with my four and the family, 28 on `--nogui`, 18 on the display, 2
on `--logdir`. Mine: `K2252-3` and `K2252-T1 T2 T3 T4`, `W2253-T1 T2 T3 T4`, `D1` without a
display.

The fences: `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
`test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_snprintf_fmt_1608`,
`test_selflog_grep_guard` (the text fences ran on `--nogui`; the quiz and 1705 on all
three), and the neighbours of the changed branches: `test_descend_doors_1228`,
`test_already_open_question_1954`, `test_block_beside_bench_question_1961`,
`test_door_refuses_while_another_command_waits_2110`, `test_doors_count_places_first_2000`,
`test_new_tab_door_writes_its_line_2171`, `test_own_schematic_taken_is_logged_2119`,
`test_refusal_before_already_open_2075`, `test_walks_stay_on_the_sheet_2039`,
`test_way_down_busy_other_reason_2172`, `test_way_down_refused_stays_1982`,
`test_way_down_while_a_point_runs_2103`, `test_refusal_line_comes_down_2174`,
`test_u_says_why_after_a_way_up_2048`, `test_replay_chooser_lists_session_logs_2196`,
`test_escape_gives_up_a_started_line_2193`, `test_replay_door_1619`,
`test_descend_log_absorb`, `test_select_log_1620`, `test_own_deselect_line_2278`,
`test_log_ends_as_session_2241`, `test_log_pickup_and_clicks_2225`,
`test_no_untitled_litter`; on the display and `--logdir` arms also
`test_yes_on_never_saved_sheet_opens_save_as_2032`, `test_ase_log_seam_0207`,
`test_open_asks_already_open_once_2109`, `test_typed_load_new_window_unreadable_2112`.
Every verdict line is in `/home/analog/gbs15/R14/C/` (`A_*`, `B_*`, `C_*`, `F_*`, `G_*`; the
Before runs in `before_*`, `before2_nogui.txt`, `H_before_gui_2252_2254.txt`).

After the papers (issue files, the 2168 issue file's sentence): `--nogui`
`test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 758,
`test_registered_banner_1626` 10, `test_selflog_grep_guard` 392,
`test_ase_saved_results_1705` 85, `test_no_untitled_litter` 28; `--logdir`
`test_startup_quiz` 843, `test_no_untitled_litter` 29,
`test_replayed_form_line_keeps_cell_2168` 33. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`: both lists end with
`test_no_untitled_litter`, no duplicate, the bank complete.

The full regression was not run (the brief forbids it to a builder).

## The states beside the item, and what each did

- A way down by name that is refused because another command waits (the semaphore is not
  0) is not stopped by this part: its own refusal line stands (`test_way_down_busy_other_reason_2172`,
  `test_way_down_while_a_point_runs_2103` green).
- `xschem descend_symbol -inst` is not touched.
- The same lines in a file given to `source`, or to `replay_action_log` by a script, or
  called by a proc from a line of the door's file, are not stopped (rows K6, W5, W6).
- A typed line of TWO commands whose way down stays is left whole and live in the log, and
  its replay stops (row W2253-T4 pins it): `door_line_is` answers for a whole line only.
- A full house (every place for a tab taken) and a file that cannot be opened reach the
  same stop by the code read; neither was driven by a row of mine.

## What changed that nobody asked for

- `test_snprintf_fmt_1608` links `util.c` alone: it needed four stubs for the Tcl encoding
  calls `log_put()` uses.
- Rows `I7b` and `I8b` of `test_replayed_form_line_keeps_cell_2168` quoted the old third
  sentence; they quote the new one. Issue 2168's own quote was brought along.
- Two lines are new in the Command window (the driver's ruling 7 asks for the list): the
  tab's line `xschem new_schematic switch <win> <file>` after a typed `create` answered
  Cancel, and `# declined: <command>` where a typed line made no tab or did not go down.

## Files changed (`git status --short`)

```
 M doc/claude/issues/2168-a-replayed-line-of-a-property-forms-ok-keeps-the-devices-own-cell.md
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/util.c
 M src/xschem.tcl
 M tests/headless/test_replayed_form_line_keeps_cell_2168.tcl
 M tests/headless/test_snprintf_fmt_1608.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2252-session-log-a-line-that-should-make-a-tab-and-makes-none-stops-the-replay.md
?? doc/claude/issues/2253-session-log-a-way-down-that-does-not-go-down-stops-the-replay.md
?? doc/claude/issues/2254-session-log-a-file-name-with-a-letter-outside-ascii-is-written-once.md
?? doc/claude/issues/2255-one-sentence-of-a-stopped-property-form-line-is-shorter.md
?? doc/claude/left_1915_batch/receipts/R14-C-fix.md
?? tests/headless/test_log_writes_name_once_2254.tcl
?? tests/headless/test_stopped_form_line_sentence_2255.tcl
?? tests/headless/test_tab_line_that_makes_none_stops_replay_2252.tcl
?? tests/headless/test_way_down_that_stays_stops_replay_2253.tcl
```

## Join

- **A line a tip quotes.** In the `load_new_window` branch the line
  `if(!already_open_answered(f) && !already_open_box(f)) continue;` is quoted by a landed
  tip's proof, so it stands word for word; the stop is reached through a flag `box_none`
  set before it and read at the loop's next turn and behind the loop. A join that reshapes
  that loop must keep both.
- **Neighbours' procs used, not changed.** `tab_made_none` calls `door_press_declined` and
  `tab_line_log`; `descend_inst_no_go` calls `door_line_is` and `typed_line_declined` and
  reads the wrapper's name `ciw_exec`. None of `ask_save`, `alert_`, `tclcmd`,
  `tclcmd_ok_button`, `ciw_exec`, `replay_unsaved_ask`, `form_up_say`, `edit_prop`,
  `close_without_a_word`, `quit_xschem` or `src/ase_window.tcl` is changed. The one call
  each in `replay_unsaved_windows` and `replay_unsaved_names` (EXTRA.txt) is untouched.
- **Where the new procs sit.** `descend_inst_no_go` and `tab_made_none` stand before the
  comment that begins `## Issue 2192: MAY A DOOR WRITE A LINE OF ITS OWN`;
  `replay_tab_line_stop` before the comment `# opens indicated instance (or selected one)
  into a separate tab/window`.
- **The stop's test.** Every stop reads `replay_quit(live)` by name and `info level`; item
  G or part 2 renaming either must rename it at these sites (`/usr/bin/grep -n
  'replay_quit(live)' src/scheduler.c src/xschem.tcl`).
- **The bank.** The three questions sit before the comment `# issue 2249: a press with Ctrl
  held`, under the new topic `Where a replay stops` (three of the topic's six places).
- **The lists.** The four suites sit in both lists, in the order 2252, 2253, 2254, 2255,
  before `test_no_untitled_litter`. After a join run `check_lists.tcl`.
- **The stubs.** Any later Tcl call added to `src/util.c` needs its stub in
  `test_snprintf_fmt_1608` (`stubs.c` inside the suite).
- **Item F's words.** If item F rewords the stopped property-form line again, rows S1 to S3
  of the 2255 suite and `I7b`, `I8b` of the 2168 suite quote the third sentence.

## Decisions that are the user's

Each is built one way and is a confirm card; the other way is named.

1. **A typed way down that stays is a comment in the log** (`# declined:`), so the
   session's log replays to the session's end. The other way: leave it live and let the
   replay stop there. (Issue 2253, Open 3.)
2. **A typed line of two commands whose way down stays is left live**, and its replay
   stops. The other way: split the line in the log. (Issue 2253, Open 1.)
3. **The session's Cancel at `Already open`**: a comment for `load_new_window` and
   `load -gui`; the tab's own line for `new_schematic create` (that tab came in front). The
   other way: a comment for all three, which leaves the replay on another tab than the
   session. (Issue 2252, Open 1.)
4. **The writer is cured only where the encoding is not UTF-8**, and a line that cannot be
   converted whole is written as before. The other way: always write UTF-8 and make the
   reader read UTF-8, which changes how every older log of such an xschem is read. (Issue
   2254, Open 2.)
5. **The third sentence's new words** (above). (Issue 2255, Open 1.)
6. **Of `open_sub_schematic`'s refusals only "no such instance" stops a replay.** Its other
   refusals answer as before. (Issue 2252, Open 2.)
7. **The way down's stop covers every cause that answers 0 with nothing waiting**, not the
   busy refusal and not `descend_symbol -inst`. (Issue 2253, Open 2.)

## COMMON.md point 76: what was searched before a choice was built

`/usr/bin/grep` over `doc/claude/issues/` for the marks of a question the user kept by
name, on the replay, the way down, the tabs and the log's writer: none on these subjects
(0861 and 0299 are about raw files). `owed.sh show` (read only): `rule 1619` (the replay
door's menu wording; the current session or a fresh one) and `rule 1620` (the logged
`unselect_all` in the Command window) are open; nothing here decides either.

## Gaps I know of

- No rehearsal in the user's form (the user's start line, 1366x768): part 1 has no dialog
  and no picture of its own; the two new Command-window lines were read only through the
  suites' stand-in for `ciw_echo`.
- The roads `File > Open recent`, the menu's `Open in new tab` and the full house were
  read, not driven.
- Many suites read `src/scheduler.c` as text; only the related ones above were run, never
  the full regression.
- `test_cadence_window_hop_log` and `test_ciw` are in no list and were not run.
- In an xschem whose encoding is not UTF-8 a replayed `xschem load` of a file with such a
  name still loads nothing (F1): the log is right, the load is not.

## Findings

### F1 MEDIUM, older, beside: `xschem load` cannot open a file whose name has a letter outside ASCII where the encoding is not UTF-8

The engine hands Tcl's UTF-8 text to the C library as the file's name; the disk has the
name in the system encoding. Measured with no log in play (row N8 pins it: `devices 0`);
row N3 proves the log's own file line through the door, which opens on the Tcl side. Not
cured here: it is every C-side open of a name, not the log.

### F2 LOW, the card's premise: O23's "Today" holds only where the encoding is not UTF-8

In an xschem started from a UTF-8 terminal the name was written once before this part. The
fault shows in every xschem that another xschem starts (`env(LC_ALL)` is set to `C` in
`src/xschem.tcl`) and under `LC_ALL=C` or `LANG=C`. The card's words should say which.

### F3 LOW, older, part 2's thing (2) met on the way: `xschem new_schematic destroy <tab>` from another tab closes nothing

Row K7 first closed the tab from the bench's tab and nothing closed; it now brings the tab
in front first. Part 2 owns the cure.

## What the driver must decide

- Decisions 1, 3 and 4 above are the ones a user would notice; 2, 5, 6, 7 are confirm cards.
- F1: a card of its own, or left.
- F2: whether card O23's "Today" is reworded.

## About my own runs

- Every start went through `ok_to_run.sh`, niced, one process tree at a time, under
  `timeout`, with `TMPDIR=/home/analog/t14/c`, `env -u DISPLAY AUDIT_DISPLAY=private`,
  through `run_suites.sh`. The guard made me wait once: 360 s (the load), before the last
  Before run. No bare `./src/xschem`.
- Two runs outlived the tool's 180 s window and were finished in the background by the
  harness (the last fences; the Before run for K7 and D1). I started nothing beside either
  and waited for each.
- Deletes, before point 117 arrived: one `rm -rf logdir enc_report.txt` by relative path
  after a checked `cd` into my own `/home/analog/gbs15/R14/C/p1`, and one run of the
  reader's probe `/home/analog/gbs15/R13/RAv/c/enc.tcl`, which deletes its work folder,
  set by me to `/home/analog/gbs15/R14/C/p1/work_enc`. Neither touched anything outside my
  folder; neither was repeated. After the rule: every `file delete` was taken out of my
  three child-based suites and of `p1/probe_enc4.tcl` (0 left; the scratch folder is new
  per run).
- No start of mine wrote a `/tmp/Xschem.log*`: the newest there, `/tmp/Xschem.log.3` of
  18:00:07, names the user's own xschem in its `# launch:` line. Autosave files in my copy:
  0 at the start, 0 at the end. `/home/analog/t14/c` is empty. No
  `/tmp/xschem_emergencysave_*` is newer than my start.
- Nothing was refused. No `kill`, no commit, no stash, no clone, no sub-agent.

## Time

Start `Sun Dec 13 17:18:45 MST 2026`; end `Sun Dec 13 18:14:15 MST 2026` by `date`: about 50
minutes of my own work of the 120 given, after 360 s of guard wait are taken off. The time
left was not spent on part 2's things: they are another builder's.

## Repair pass (part 1)

The repair pass after the second reading (`/home/analog/gbs15/driver/verify14_C1.md`), by the
driver's rulings `/home/analog/gbs15/R14/rulings14_C1.md` (W1 to W6 built in the order W4, W3,
W1, W2 with F4, W5, W6; W7 not built). Where this section and the ones above differ, THIS is
the later state: the sentences, DECIDE 1, 3 and 6, the tips and the issue files changed.
Records: `/home/analog/gbs15/R14/C/rp/` (suites), `/home/analog/gbs15/R14/C/uf/` (the user's
form), `/home/analog/gbs15/R14/C/p2/` (two probes).

**The one principle.** The log says what the session DID, and the replay asks what HAPPENED:
a tab or window more, the level one down, asked of the windows and the level, never of what
a command answered.

Changed or added in this pass, by full name:

- `src/xschem.tcl`: new `tab_made_one`, `tab_door_in_typed_line`, `tab_door_state`,
  `tab_door_made`, `tab_door_log`, `replay_stop_sentence`, `replay_stop_why`,
  `replay_stop_down`, `replay_stop_room`, `replay_stop_short`, `replay_stop_line`,
  `replay_stop_front`, `tab_door_wraps`, `tab_door_why`, `tab_door_run`; changed
  `tab_made_none` (new arguments), `open_sub_schematic` and `hi_descend_newwin` (one line at
  the top of each; in the second one line where its way down is refused),
  `newwin_descend_failed` (one line), `replay_action_log_run` (the stop's two lines),
  `file_chooser_place` (two places); REMOVED `replay_tab_line_stop` and its one call.
- `src/library_manager.tcl`: `libmgr::open_view` (both roads; it answers 0 where nothing
  was opened).
- `src/scheduler.c`: `replay_tab_stop()` (one more argument; the sentence comes from Tcl),
  `replay_tab_why()` (shorter words), new `tab_door_made()` and the static
  `replay_tab_moved`; the branches `load` (new locals `ldl`, `lfiles`), `load_new_window`
  (new local `lnw_files`, the local macro `LNW_LINE`, its dialog road), `new_schematic`,
  `descend` (new local `lvl0`).
- `src/actions.c`: `ask_new_file()` (the road into a new tab).
- `src/util.c`: `log_external()` (the null device under `__unix__` and elsewhere).
- `src/startup_quiz_bank.tcl`: the three tips' words and proofs.
- The suites of 2252 and 2253; the issue files 2252, 2253, 2254.

### The table of doors (every place that writes a line for a door that makes a tab or a window)

| door | given up or refused: the log holds | taken: the log holds | at a replay that cannot make it |
|---|---|---|---|
| typed `xschem load_new_window <f>`, `xschem load -gui <f>` (`tab_made_none`) | `# declined: <the line>` | the typed line | stops |
| the same with SEVERAL files | one line per file: `# declined: xschem load_new_window <f>` for the file given up | `xschem load_new_window <f>` for each file that made its tab | stops at the file that makes none |
| typed line of several commands, one a tab door | taken apart where the door's place is certain: the commands before live, `# declined: <the door>`, the commands after each its own line; else the line live as typed | the typed line | stops at the door |
| typed `xschem new_schematic create {} <f>`; the menu's `Create new window/tab` | `Already open` given up: the line of the tab that came in front (`xschem new_schematic switch <tab> <f>`); a full house by the menu: `# declined: xschem new_schematic create` and no second line (read; the reader's row `m_full` drove the two lines of part 1) | the line | stops |
| the Library Manager's `Open`, `Open (read-only)`, double click (`libmgr::open_view`) | `# declined: xschem load_new_window -window {<f>}` (box unticked: `... load -gui {<f>}`); `Open (read-only)` no longer makes the sheet in front read-only (read, not driven) | `xschem load_new_window -window {<f>}` | stops |
| the file chooser's load and load in new window (`file_chooser_place`) | `# declined: xschem load_new_window {<f>}` | `xschem load_new_window {<f>}` | stops |
| File > `Open` into a new tab through the Load form (`ask_new_file()`) | `Already open` given up or a full house: `# declined: xschem load_new_window {<f>}` (the Load form left: part 2's thing) | `xschem load_new_window {<f>}` | stops |
| `xschem load_new_window` with no file (File > `Open in new window`, Alt+O; the dispatcher's dialog road) | a full house: `# declined: xschem load_new_window {<f>}` | `xschem load_new_window {<f>}` | stops |
| File > `Open recent` (the entry is `by_hand {xschem load -gui -readonly {<f>}}`) | `# declined: by_hand {xschem load -gui -readonly {<f>}}` (rows `K2252-L5`, `L6`) | the entry's command, as before | stops (read, not driven) |
| File > `Open selected schematic in new window`, Alt-e, the typed `open_sub_schematic` (`tab_door_run`) | every refusal: `# declined: open_sub_schematic ...` for a menu's entry and a typed line that is the door alone; a key writes nothing, as before | `open_sub_schematic <name> ...` | stops, at EVERY refusal |
| the Descend form's `New tab` / `New window`, Ctrl-Shift-x (`hi_descend_newwin`) | refused before a tab was made: no line (no wrapper writes this press); refused after: `# declined: hi_descend_newwin ...`, then the selection's lines | `hi_descend_newwin <name> <view> tab|window <n> <mode>` | stops, at EVERY refusal |
| the design window of an ASE-L session (`src/ase_window.tcl` writes `xschem load -gui {<f>}`) | NOT CHANGED: item D's file; the live line stands | | stops |
| the tab bar's `+` | part 2 (issue 2256) | | |

No drop of a file exists in the tree (no drag-and-drop binding was found by reading). The
context menu's `Open in new window` is `open_sub_schematic` through the menu's wrapper. A
door a script calls, and `by_hand {xschem load_new_window ...}` at the six places that write
no line of their own, write nothing, as before.

### What is built (W1 to W6)

- **W4.** The rows of the table above that say `tab_door_log` / `tab_door_made`: the door
  notes the count of windows and tabs, the window in front, its sheet and its level before
  it opens (`tab_door_state`), and writes its line where any changed, else the comment.
- **W3.** `open_sub_schematic` and `hi_descend_newwin`, called by a line at the top level,
  run once more through `tab_door_run`, which counts the windows and tabs before and after:
  at a replay a line that made none raises the one sentence, whatever the refusal was; in
  the session the wrapper is told where its command is the door alone. The procs' bodies
  are as they were (the tips' proofs quote them).
- **W1.** `replay_tab_stop()` is told the command's count of files. One command of several
  files typed as the one command of its line is written one line per file, each by its own
  fate (`tab_made_none`, `tab_made_one`). A typed line of several commands is taken apart
  at the door by issue 2232's own machinery (`door_typed_first` with the rest kept), where
  the door's place is certain; else it stays live as typed.
- **W2 with F4.** The `descend` branch notes the level before the way down. The typed
  line is the comment only where the level did not change. The stop is as built (the way
  down answered 0) and says in words which of the two it found: `the window did not go one
  level down (<reason in words>)`, or `the window is one level down on an empty sheet (the
  block's sheet could not be loaded)`.
- **W5.** The sentence: `<line> {<file>}: made no tab or window (<why in words>). No later
  line was carried out: this xschem is not as the session was.` No cure is named and no
  xschem, fresh or current, is advised (rule 1619). The door's line stays within 240
  characters (`replay_stop_room`): the log, then the file, are named by their last two path
  parts, then by their name, only as far as needed. **The helper that brings the Command
  window forward is `ase::ui::ciw_front` (`src/ase_window.tcl`, issue 2068: the keyboard
  stays where it is)**; `replay_stop_front` calls it at every `# replay STOPPED`.
- **W6.** Tip 3 no longer says that a replay finds the file; the null device has its
  `__unix__` guard and `NUL` elsewhere (not run here); the landmarks and the two lines at a
  full house are below.

### The rows, and how each was seen red

On the binary of `/home/analog/g14trunk` (the code before the item), display arm,
`rp/before2_2252_gui.txt` (the suite as it stands at the end) and `rp/before_mine_gui.txt`:
2252 `26 FAILED (7 passed)`; red there of the new rows: K8, K8b, K9, K11, T5, T5r, T7, T7r,
T9, T9r, T11, T11r, T13, L1, L2, L5, L6; green there (guards): K10, T14, L3, L4. 2253 `7 FAILED (10 passed)`: of the new rows T6 red,
T5 green (the code before wrote the live line: T5's defect was made by part 1).
**Not seen red by me on part 1's own build**: the copy holds one build, and I replaced it.
The reader's records are that measurement (`Cv/h1_after_*/OUT.txt` rows `s1` to `s4`, `r1`
to `r4`; `Cv/h1c_after_*` rows `t_lf`, `t_lf_r`; `Cv/uf/logs/rec_libopen_after.txt`).
During the pass the rows caught two faults of the pass itself: the door's reason lost with
the tab that was taken down (K8b), and a typed line of an edit and the door turned into a
comment (rows `D2171-R3`, `W2`, `W3` of `test_new_tab_door_writes_its_line_2171` on
`--logdir`; cured, `told` only where the command is the door alone).

### What was run, on which arm, and what it said (the last state)

All through the guard, `TMPDIR=/home/analog/t14/c`, `env -u DISPLAY AUDIT_DISPLAY=private`,
`tests/headless/run_suites.sh`, one chain at a time (`rp/chain2.sh`, 19:39:52 to 19:50:30 by
`date`, after the last change of a source file; `rp/esave.sh` 19:50 to 19:51 and
`rp/chain3.sh` 19:58 to 20:00, after the last change of a suite and of an issue file).

| what | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_tab_line_that_makes_none_stops_replay_2252` | PASS 11 | PASS 33 | PASS 33 |
| `test_way_down_that_stays_stops_replay_2253` | PASS 11 | PASS 17 | PASS 17 |
| `test_log_writes_name_once_2254` | PASS 9 | PASS 10 | PASS 10 |
| `test_stopped_form_line_sentence_2255` | PASS 5 | PASS 5 | PASS 5 |
| the family's nine (2232, 2231, 2192, 2233, 2234, 2228, 2168, 2229, 2240) | 9 of 9 PASS (9, 4, 5, 2, 26, 43, 20, 4, 7) | 9 of 9 (8, 3, 5, 11, 28, 54, 31, 20, 42) | 9 of 9 (62, 12, 32, 12, 29, 58, 33, 21, 52) |
| the fences and neighbours (`rp/L_fences_*.txt`; the names are in `rp/chain2.sh`) | 35 PASS, 0 not; two say `SKIP` there (`test_ase_log_seam_0207`, `test_multi_window`: they need a display) | 31 of 31 PASS | 35 of 35 PASS, the four of items B and E among them (`test_rectangle_line_2251` 49, `test_click_line_pick_distance_2250` 22, `test_ctrl_press_line_2249` 28, `test_stretch_wait_given_up_2285` 162) |

Of the fences: `test_issue_stamp` 102, `test_home_isolation` 123, `test_registered_banner_1626`
10, `test_snprintf_fmt_1608` 48, `test_selflog_grep_guard` 392, `test_suite_watchdog_1403` 40
(`--nogui`); `test_startup_quiz` 758 / 843 / 843; `test_new_tab_door_writes_its_line_2171`
8 / 8 / 44; `test_replay_door_1619` 63 / 65 / 65; `test_no_untitled_litter` 28 / 29 / 29.
After the last edit of the issue file, once more on `--nogui` (`rp/L3_paper_nogui.txt`):
`test_issue_stamp` 102, `test_startup_quiz` 758, `test_registered_banner_1626` 10,
`test_home_isolation` 123, `test_no_untitled_litter` 28, all PASS.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14c`: `hcases: 545 entries`,
`dcases: 525 entries`, `dups=0` both, `stray entries outside the lists: 0`.
Builds `make4.log` to `make7.log` in `/home/analog/gbs15/R14/C/`, each rc 0, serial; the
warnings are the two older ones (`actions.c`, `util.c`).
An earlier chain of this pass (`rp/chain.sh`, 19:24 to 19:33) showed three reds that the
pass made and then cured: row `S1` of `test_selflog_grep_guard` (the literal
`log_action("xschem load_new_window {%s}"` it looks for; put back, the comment decided
beside it) and rows `D2171-R3`, `W2`, `W3` (above). NOT RUN: the full regression.

### The user's form (1366x768, openbox, the user's start line from a scratch workarea, a copy of the user's settings)

`/home/analog/gbs15/R14/C/uf/` (`start.sh`, `uf.tcl`, `chain.sh`, after the reader's; logs in
`uf/logs/`, pictures in `uf/shots/`). Each case recorded with `--logdir` and its log given
again in a fresh xschem by the menu (Tools > `Replay action log...`) and by the typed
`replay_action_log_run {<file>}`:

| case | the session's log | given again, the menu and the typed door |
|---|---|---|
| the Library Manager's `Open` GIVEN UP (the sheet open in a tab, the REAL box `Already open`, `Cancel` pressed), a wire | `# declined: xschem load_new_window -window {<file>}`, the wire | `# replayed`, the wire on the bench, as the session; the Command window stays where it was |
| the Library Manager's `Open` TAKEN, a wire in the new window | `xschem load_new_window -window {<file>}`, the wire | as the session (the window, 20 wires) |
| that log where the sheet is already open, the real box, `Cancel` | | STOPPED, the bench without the wire; the line is 4 lines of the pane, whole in view; **the Command window is above the main window, the keyboard still on the sheet** |
| the Descend form's `New tab` TAKEN (click, `e`, `Edit`, `New tab`, OK), a wire | `hi_descend_newwin x1 {schematic schematic <file>} tab 1 edit`, the wire | as the session (level 1, 59 wires) |
| that log where the block's schematic view is not there | | STOPPED, the bench as it was (the reader's F3: this case went on and drew on the bench): `hi_descend_newwin x1: made no tab or window (the block's schematic is not there). ...`, 4 lines, whole in view, the Command window above |
| the Descend form's `New tab` REFUSED in the session (the view taken away while the form was up), a wire on the bench | `# declined: hi_descend_newwin x1 ...`, `xschem unselect_all`, `xschem select instance {x1}`, the wire | `# replayed`, the wire on the bench, as the session |

The two stops, as the pane held them at the end (`uf/logs/f_*.txt`, the last chain, 19:53:19
to 19:53:47; pictures `uf/shots/f_lib_taken_open_menu.png`, `f_tab_taken_gone_menu.png`):

    # replay STOPPED in {lines/lib_taken.log}: xschem load_new_window -window {schematic/tb_bandgap_opamp.sch}: made no tab or window (the sheet is already open). No later line was carried out: this xschem is not as the session was.
    # replay STOPPED in {/home/analog/gbs15/R14/C/uf/lines/tab_taken.log}: hi_descend_newwin x1: made no tab or window (the block's schematic is not there). No later line was carried out: this xschem is not as the session was.

228 and 222 characters, each four lines of the pane (659x292 at 1366x768), first and last
character in view; the log and the file of the first are named by their last two path
parts, the second fits with its whole path. After the stop the stacking is `. .libmgr .ciw`
by the menu (the keyboard still on the sheet, `.drw`) and `.libmgr . .ciw` by the typed
door (the keyboard in the Command window's entry, where the line was typed). The bench
after each stop: 11 wires, not modified, no tab more. The Descend form in that form:
1007x206 at 202,452, its OK's lower edge at y=652 of 768. No file with `~` in the scratch
workarea after any of the 24 starts. NOT DONE in the user's form: the Descend form's `New
window`, File > `Open recent`, the file chooser, the Load form; the user's own Windows X
server (a look of the user's own).

### Join (landmarks; `/usr/bin/grep -n` each after a join)

- `replay_tab_stop(interp` in `src/scheduler.c`: four calls in the `load` branch (the
  unreadable-file probe; `already_open_box`; `already_open_ask`; after `new_schematic("create",
  "noconfirm", f, dr)`), four in the `load_new_window` branch (the head of the loop and
  behind it, for the flag `box_none`; `already_open_ask`; `no_tab`), one in the
  `new_schematic` branch (behind `my_snprintf(ln, S(ln), "xschem new_schematic %s", argv[2])`).
- `tab_door_made(` in `src/scheduler.c`: one call in each of `load` and `load_new_window`,
  right after the file's tab was made.
- `tcl_call("tab_door_made"`: one in `ask_new_file()` (`src/actions.c`), one in the dialog
  road of `load_new_window`. Both keep the literal `log_action("xschem load_new_window
  {%s}", f)`, which row `S1` of `test_selflog_grep_guard` looks for.
- `tcl_call("replay_stop_down"` in the `descend` branch, behind `lvl0 = xctx->currsch`.
- `LNW_LINE` is a macro local to the `load_new_window` branch (`#undef` at its last use).
- In `src/xschem.tcl` the first line of `open_sub_schematic` and of `hi_descend_newwin` is
  `if {[tab_door_wraps]} { return [tab_door_run [info level 0]] }`: a door added beside
  them takes the same line. Part 2 changes the same doors: rows `K2252-T1` to `T14`, `L1`
  to `L4`, `K8` to `K10` are the ones to keep.
- The line a landed tip quotes in `load_new_window` still stands word for word.
- If item F or D rewords a stop, the mark the door knows this item's stops by is the
  sentence's end, `: this xschem is not as the session was.` (`replay_stop_line`).

### What changed that nobody asked for (this pass)

- `libmgr::open_view` answers 0 where nothing was opened: `Open (read-only)` given up no
  longer makes the sheet in front read-only nor writes `xschem set readonly 1` (older).
- A typed two-file line whose two files BOTH made their tab is two lines in the log.
- At every `# replay STOPPED` (this item's and every other) the Command window comes forward.
- The menu's `Create new window/tab` at a full house writes `# declined: xschem
  new_schematic create` and no longer the tab's line after it (the reader's L5).
- New lines shown in the Command window (ruling 7): `# declined: xschem load_new_window
  -window {<file>}` for the Library Manager's `Open` given up (a button's press is echoed);
  for typed lines nothing new is shown.

### Decisions that are the user's (this pass; each built one way, a confirm card)

1. **A typed line of several commands with a tab door given up** is taken apart at the
   door (issue 2232's rule) where the door's place is certain, else left live. The rulings
   said: a comment only if nothing of the line made a tab, a window or a level. That needs
   the line's end and would lose a wire typed in it. (Issue 2252, Open 2.)
2. **A session whose own way down ended on an empty sheet** (a block whose file cannot be
   read) writes the live line, and the replay of its own log stops there (F4's rule: the
   replay cannot tell that session from one that went into the real sheet). (2253, Open 3.)
3. **`create` given up writes the tab's line** (part 1's DECIDE 3, kept for `create`).
4. **The Command window comes forward at EVERY `# replay STOPPED`**, not only this item's.
5. **The file's name in the stop's line**: the log is shortened first, then the file.
6. **`Open (read-only)` given up leaves the sheet in front as it was** (a cure beside).
7. **A plain `xschem load A B` stays live as typed** (it cannot be given again file by file).

### Gaps I know of (this pass)

- Not seen red by me on part 1's own build (above).
- Read, not driven: the file chooser's two loads; File > `Open` into a new tab through
  the Load form; `xschem load_new_window` with no file at a full house; `Open (read-only)`
  given up; the menu's `create` at a full house; the menu's wrapper for `open_sub_schematic`
  (the rows type the door); the replay of a File > `Open recent` line that cannot make its
  tab.
- The `NUL` arm of `log_external()` was not compiled here.
- A key or a typed line that calls a door WHILE a replay waits at a box is taken for a
  line of the file (the stop asks `replay_quit(live)` and the level, as part 1's stops do).
- Without a display the Descend form's `New window` line leaves a place standing when its
  way down is refused (older); row K8 leaves that door out on that arm.
- The full regression was not run.

### Findings (this pass)

#### RF1 LOW, older, beside: `test_lib_manager_gui` rows GUI8, GUI9 are red on the code before too

`rp/before_libgui.txt` (the binary of `g14trunk`): the same two rows, the same figures. The
suite is in no list. `test_action_log_libmgr` is driven by `tests/headless/test_action_log.sh`
(green: `rp/actionlog_sh.txt`), not by `run_suites.sh`.

#### RF2 LOW, older, met in the rehearsal: the Descend form's row names `bandgap/symbol/bandgap.sch` once the view folder is away

The session's comment reads `# declined: hi_descend_newwin x1 {schematic schematic
.../bandgap/symbol/bandgap.sch} tab 1 edit`. The reader's L6 (the lookup takes any file) is
the same family. Not the item's.

#### RF3 LOW, older: a gone view whose cell has its own schematic asks `Open the cell's own schematic?` in the middle of a replay

`p2/probe_door.tcl`, `p2/door_out.txt`: `hi_descend_newwin x1 {schematic schematic
<gone>} tab 1 edit` on a fixture whose cell has `blk.sch`: the box waits. A replay that
waits at a box is issue 2119's ground; rows K8 use a cell with no schematic of its own.

### What the driver must decide (this pass)

1. The seven decisions above (each built one way), and an eighth: **the session's side of
   `open_sub_schematic` and `hi_descend_newwin` tells the wrapper only where its command is
   the door alone** (issue 2171 ruling R1: a typed line of an edit and the door is never
   turned into a comment); such a line stays live as typed and its replay stops at the door.
2. **The design window of an ASE-L session** writes `xschem load -gui {<f>}` for a door
   that can be given up (`src/ase_window.tcl`, item D's file): not changed here. Its line
   given again stops where it makes no tab; the session's comment is item D's or a later
   pass's to write.
3. **Part 2** changes the same doors: the rows to keep are named under Join.
4. **RF3** (a box in the middle of a replay for a gone view whose cell has its own
   schematic) is older and nobody's yet: an issue of its own, or issue 2119's ground.
5. **The look**: the two stops in the user's form were measured off screen at 1366x768
   (pictures in `/home/analog/gbs15/R14/C/uf/shots/`); the user's own Windows X server is a
   look of the user's (no `look` debt was filed by me: the ledger is not mine to write).

### About my own runs (this pass)

- Time by `date`: the pass began 18:58:21 and its last run ended 20:00:57. Guard waits in
  the pass: 60 s twice (the user's-form chain, 19:36:45 and 19:38:06); every other start 0 s.
- One process tree at a time, each start under `timeout`, nothing on the user's screen
  (`env -u DISPLAY AUDIT_DISPLAY=private`; the user's form on a private Xvfb at 1366x768 with
  openbox through `tests/headless/gated_xschem.sh`). Two chains were started with the
  harness's background switch and a third was put there by the harness at 180 s: each one
  serial chain behind the guard, none beside another.
- No `kill`, no commit, no `git add`, no stash. Nothing was refused.
- Deletes: the ten session logs my user's-form starts wrote into my own temp folder
  (`/home/analog/t14/c/Xschem.log`, `.1` to `.9`), each by its whole path written out. No
  file `/tmp/Xschem.log*` was written by a start of mine (they went to my `TMPDIR`); the
  newest there, `/tmp/Xschem.log.3` of 19:49:04, names in its own head a start of another
  tree's xschem in the design workarea (read, not touched).
- The scratch workarea `uf/wa` is a copy under my folder; the tree's and the user's sheets
  were not saved by any start; the view folder the rehearsal renamed away is back.
- **The emergency-save folders (the coordinator's question; read only, none deleted).**
  `ls -d /tmp/xschem_emergencysave_* | wc -l` before and after one run of each of the four
  suites on each arm (`rp/esave.log`), and once more for five of them (`rp/chain3.log`).
  The count moved during some of my runs (20670 to 20720 over the twelve; 20759 to 20775
  during 2252 on `--logdir` the second time) and stood still during others of the SAME
  suite and arm (2253 display: 5 more the first time, 0 the second; 2254 display: 7 and 0;
  2253 `--logdir`: 7 and 0). **None is made by a run of mine.** Every one of the folders
  made since 18:40 that I decoded (`undo0`) holds a sheet `tb` of nine instances `V1 l1 l2
  R1 l3 l4 x1 la1 lb1` or its block `blk`: the bench of `tests/headless/quit_road_lib.tcl` /
  `way_down_fixture_1956.tcl`. My suites' `tb.sch` is one resistor, and `name=la1` is in
  none of the four. 2254 has no sheet `tb` at all and saw eight come in. 38 came in at
  19:56 and 19:57, when no start of mine was live, and the seventeen of 19:58 began at
  19:58:00, before my run of that minute started (three of them decoded: that bench). At 20:01 `ps` showed other copies' suites live
  (`g14j`, `g14f`, `g14h`). No xschem of my runs ended by a signal: every suite PASS, and
  no crash in the C this item changed.

## Last pass (part 1)

The last small pass after the closing read (`/home/analog/gbs15/driver/verify14_C2.md`), by the
driver's rulings `/home/analog/gbs15/R14/rulings14_C3.md`: N1 to N4 built, N5 not built (older,
part 2's: the reader's F1, F9, F3, F7). Where this section and the ones above differ, THIS is the
later state. Records: `/home/analog/gbs15/R14/C/lp/` (suites), `/home/analog/gbs15/R14/C/uf/`
(the look card's rehearsal: `chain_look.sh`, `logs/k_*.txt`, `shots/k_*.png`). No C was changed
in this pass: no build.

### What is built

- **N1 (the reader's F2), BUILT: a door of several files inside a typed line of several
  commands.** New proc `tab_door_files` (`src/xschem.tcl`), called by `tab_made_none` (a file
  given up) and by `tab_made_one` (a file that made its tab) where the typed line holds more
  than the door. The line is taken apart at the door's FIRST file by issue 2232's one rule
  (`door_typed_first` with the rest kept): the commands before the door live, one line per
  file by its own fate, the commands typed after the door each as its own line
  (`ciw_log_outcome`). The mark that says "this line's door is written file by file"
  (`::tab_door_files_on`) goes with `::door_typed_rest` by an unset trace, at the line's end.
  Where the door's place is not certain nothing is written and the line stays live as
  typed, as before. Such a line whose files ALL made their tab is taken apart too (the same
  lines given again do the same).
- **N2 (F4), BUILT: the stop's words where the window is one level down on an empty sheet.**
  `replay_stop_sentence` takes the sentence's end as a fifth argument; `replay_stop_down`
  gives `nothing is drawn on a sheet that could not be loaded.` there, in the place of `this
  xschem is not as the session was.` (untrue where the session itself stood on that empty
  sheet). `replay_stop_line` knows this item's stops by `. No later line was carried out: `.
- **N3 (F5), BUILT in the suite: `test_tab_line_that_makes_none_stops_replay_2252` leaves
  nothing in `/tmp`.** Found: the child of row `K2252-6`, the one second xschem that draws on
  the BENCH and ends with another tab in front; where there is no display its exit left the
  bench's undo folder (`undo0`, `undo1`: the reader's folder holds exactly that child's two
  states). Cure: every second xschem of the suite makes its undo folders under its own
  folder (`XSCHEM_TMP_DIR`), and its `leave` closes every tab but the first where there is
  no display and puts the first in front on every arm. Row `K2252-Z` at the suite's end
  names, by child, every folder left under those folders (none). Nothing is swept.
- **N4, papers.** Issue 2252's Limits: the grab (F8); the reader's F1 and F9 as OLDER and
  part 2's, in the place of the two untrue sentences (DECIDE 7, DECIDE 8); F3 and F7 as
  OLDER and part 2's; the bullet of the doors that write their own line says what File >
  `Open` through the Load form writes when given up (`# declined: xschem load`, the older
  line: F6). Issue 2253's quoted sentence. THE LOOK CARD: `/home/analog/gbs15/R14/C/C1_look.md`.

### The table of doors, corrected (F6, F7)

- Row "File > `Open` into a new tab through the Load form": given up at `Already open` the
  log holds `# declined: xschem load` (the older comment of `ask_new_file()`, written before
  the new block is reached), not `# declined: xschem load_new_window {<f>}`.
- Row "typed line of several commands, one a tab door": a door of several files is now
  taken apart too (N1).
- NOT in the table and never stopped: `xschem symbol_in_new_window` (File > `Open selected
  symbol in new window`): a Limit of issue 2252, part 2's.
- DECIDE 7's sentence, true: with a sheet in the window a typed `xschem load -gui A B` is
  written one line per file; in a window that holds no sheet yet `xschem load [-gui] A B`
  logs `xschem load {A}` alone (older, the reader's F1, part 2's). DECIDE 8's, true: the
  pass's `tab_door_run` tells the wrapper only where its command is the door alone; the
  door's OLDER refusal hooks write the comment alone for a typed line of several commands,
  and the line's other commands are in no line (older, the reader's F9, part 2's).

### The rows, red first

On the copy as it stood before this pass's product change (`lp/red_*.txt`), then green
(`lp/g2_*.txt`, `lp/g1_2253_gui.txt`):

- `lp/red_2252_gui.txt`: `4 FAILED (34 passed)`: `K2252-T15`, `T15r`, `T17`, `T17r`. T15
  held the typed line whole (`xschem load_new_window t2.sch t3.sch ; xschem wire 0 0 50 0`);
  T15r, its own log given again: `door 0 places 2 ... wires 0 boxes 1` (the box, the
  session's own `Cancel`, STOPPED: the reader's F2). Green: `lp/g2_2252_gui.txt` 38 checks,
  `lp/g2_2252_logdir.txt` 38.
- `lp/red_2252_nogui.txt`: `1 FAILED (11 passed)`: `K2252-Z` named `k6/xschem_undo_v90H0n7be8`
  (the child of row `K2252-6`; with the undo folders under the child's own folder the row
  found what F5 found in `/tmp`). Green: `lp/g2_2252_nogui.txt` 12 checks. The count of
  `/tmp/xschem_undo_*` stood still across each of these runs (`lp/runs.log`).
- `lp/red_2253_gui.txt`: `2 FAILED (15 passed)`: `W2253-3`, `W2253-T6` (they compare the
  whole sentence). Green: `lp/g1_2253_gui.txt` 17 checks.
- One red of the pass itself, cured: the first form of N3's cure closed the tabs on a
  display too, and suite 2252 ran into its 400 s (`lp/g1_2252_gui.txt`: the children with
  two tabs each waited out their 60 s; their output says `new_schematic("destroy_tab",
  .x1.drw): must be in this tab to destroy`; not followed further). The tabs are now closed
  only where there is no display.

### What was run (the last state)

All behind the guard (every wait 0 s), `TMPDIR=/home/analog/t14/c`, `env -u DISPLAY
AUDIT_DISPLAY=private`, one chain at a time (`lp/chain4.sh`, 21:17:47 to 21:28:19 by `date`,
after the last change of a source file and of a suite; `lp/chain4.log`, `lp/Z_*.txt`).

| what | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_tab_line_that_makes_none_stops_replay_2252` | PASS 12 | PASS 38 | PASS 38 |
| `test_way_down_that_stays_stops_replay_2253` | PASS 11 | PASS 17 | PASS 17 |
| `test_log_writes_name_once_2254` | PASS 9 | PASS 10 | PASS 10 |
| `test_stopped_form_line_sentence_2255` | PASS 5 | PASS 5 | PASS 5 |
| the family's nine (2232, 2231, 2192, 2233, 2234, 2228, 2168, 2229, 2240) | 9 of 9 PASS (9, 4, 5, 2, 26, 43, 20, 4, 7) | 9 of 9 (8, 3, 5, 11, 28, 54, 31, 20, 42) | 9 of 9 (62, 12, 32, 12, 29, 58, 33, 21, 52) |
| the fences and neighbours (the names are in `lp/chain4.sh`) | 35 PASS, 0 not; 2 say `SKIP` (they need a display) | 31 of 31 PASS | 35 of 35 PASS, the four of items B and E among them |

Of the fences: `test_issue_stamp` 102, `test_home_isolation` 123, `test_registered_banner_1626`
10, `test_snprintf_fmt_1608` 48, `test_selflog_grep_guard` 392, `test_no_untitled_litter` 28
(`--nogui`); `test_startup_quiz` 758 / 843 / 843 (no tip changed in this pass);
`test_new_tab_door_writes_its_line_2171` 8 / 8 / 44.
**The four newly registered suites with the regression's own two start lines**, cwd `tests/`
(`--nogui --pipe -q --script headless/<t>.tcl` and `--pipe -q --logdir <dir> --script
headless/<t>.tcl`, through `tests/headless/gated_xschem.sh`; `lp/reg_h_*.txt`, `lp/reg_d_*.txt`):
each exit 0 with the whole-line banner `OVERALL: ok (...)`: 2252 12 and 38, 2253 11 and 17,
2254 9 and 10, 2255 5 and 5.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
/home/analog/gbs15/R14/check_lists.tcl /home/analog/g14c`: `hcases: 545 entries`, `dcases:
525 entries`, `dups=0` both, `stray entries outside the lists: 0` (the lists were not
changed). `/tmp/xschem_undo_*` (count, read only) stood at 1312 before and after each run
of my four suites and the family (`lp/runs.log`); it moved by one during the fences' display
run and back during their `--logdir` run (other suites' live folders). NOT RUN: the full
regression. NOT DONE: the new rows on the reader's Before tree (`g14wb`); they were seen
red on the copy as it stood before this pass's change.
After the chain the label of row `K2252-Z` was reworded (text only) and suite 2252 run once
more on the three arms: PASS 12 / 38 / 38 (`lp/L_2252_*.txt`, 21:34).

### The look card, typed once

`/home/analog/gbs15/R14/C/C1_look.md`: three parts, fifteen steps, no command but the start
line. Typed once as written in the user's form (the start line with `--norecent` from a
scratch workarea, a copy of the user's settings, a private Xvfb at 1366x768 with openbox,
through `tests/headless/gated_xschem.sh`): `uf/chain_look.sh`, `chain_look2.sh`,
`chain_look3.sh`, nine starts, each guard wait 0 s; logs `uf/logs/k_*.txt`, `k2_*.txt`,
`k3_*.txt`; the nine session logs kept in `uf/lines/card_logs/`; pictures `uf/shots/k*.png`.
**The card's steps were run FROM THE EVENT LOOP**, not inside `--command`: while `--command`
is evaluated every door is script text to the product and asks no box (read:
`script_text_in`, `already_open_by_hand`), which fits what part 1's rehearsal and both
readers saw: no `Already open` at the Descend form's `New tab`. From the event loop that
box came at both `New tab` presses of the card (issue 1961's box).
Stood in for: the file chooser of Tools > `Replay action log...` (it answers the log's
path); the picks in the Library Manager's lists (the lists' own procs); keys and clicks are
`event generate`. The Library Manager's `Open` is its button, invoked; File > `Quit Xschem`
and Tools > `Replay action log...` are the menus' entries, invoked.

| part | the session's log (after `xschem library_manager`) | given again by the menu |
|---|---|---|
| A, the Library Manager's `Open` taken, then given up (`Already open`, `Cancel`) | `xschem load_new_window -window {<f>}`, `xschem new_schematic switch .drw <bench>`, `# declined: xschem load_new_window -window {<f>}`, `xschem exit closewindow force` | no box; the replay ran to the log's quit line and xschem ended (exit 0) |
| B, the Descend form's `New tab`, `Already open` answered `Cancel` | `xschem unselect_all`, `xschem select_at ...`, NO line for the door, the quit line | no box, no tab; ended at the quit line |
| C, the Descend form's `New tab`, `Already open` answered `OK` (a tab one level down) | ..., `hi_descend_newwin x1 {schematic schematic <f>} tab 1 edit`, the quit line | in a window that shows `test_ac` (no `x1`): STOPPED, 213 characters, four lines of the pane, whole in view; the Command window above the main window and above the window in front; `test_ac` not modified; xschem still up |

The stop's line of part C: `# replay STOPPED in {/home/analog/t14/c/Xschem.log.7}:
hi_descend_newwin x1: made no tab or window (no instance of that name is on this sheet). No
later line was carried out: this xschem is not as the session was.`

**Seen on the way (for part 2's reading of the reader's F3; LOW, an observation, not
followed):** by a hand's road the menu's replay of `xschem load_new_window -window {<f>}`
where `<f>` is open in a window asked NO box and did not stop: the replay ran to the log's
quit line and xschem ended (`uf/logs/k2_b_stop.txt`: no line after the door was invoked,
exit 0 in 3 s; its own log `uf/lines/card_logs/Xschem.log.5`). Inside `--command` (part 1's
rehearsal, both readers) the box came at that line. So the stop at the Library Manager's
door that the repair pass's rehearsal showed is not on the card; the card's stop is at the
Descend door's line. Which of the two a real hand gets at the box was not followed.

### The observation above, measured (the driver's question, 21:36:45 to 21:38:17 by `date`; no code changed)

**The cause named above is WRONG: it is not the event loop, it is the window in front.**
Four starts from the event loop (`uf/chain_q.sh`, `uf/logs/q_*.txt`, the logs in
`uf/lines/q_logs/`; the product's procs told about by copies inside the probe's xschem):
a log of the door's line `xschem load_new_window -window {<f>}` and two wires, given by
Tools > `Replay action log...` where `<f>` is open already.

| `<f>` is open in | in front at the replay | the box | after the door's line | the two wires |
|---|---|---|---|---|
| a window | that window (its own Tools menu) | none | a NEW window `xschem [5]` that shows `<f>`, in front; places 2 to 3 | on `<f>` in the new window (19 to 21); the first view 19, the bench 11 |
| a window | the main window, the bench | `Already open`, `Cancel` | STOPPED (229 characters), no window more | nowhere: bench 11, `<f>` 19 |
| a tab | the bench's tab | `Already open`, `Cancel` | STOPPED (230 characters) | nowhere |
| a tab | `<f>`'s tab | none | a NEW window that shows `<f>`, in front | on `<f>` in the new window (21); the tab 19, the bench 11 |

No wire landed on a sheet that is not `<f>`. The session's own run: the bench 11, `<f>` 21
in its window. The test is in the `load_new_window` branch of the dispatcher:
`check_loaded(f, win_path) && strcmp(win_path, xctx->current_win_path)`. Where `<f>` is
shown by ANOTHER window or tab than the one in front, `already_open_box()` asks everyone,
script text too; where the one in front shows it, the question is `already_open_ask()`,
asked of a hand only (`already_open_by_hand` answered 0 twice for the log's line), and the
line makes a second view. On that road neither `tab_made_none` nor the stop's sentence is
asked (the line made its window); on the box's road `replay_stop_sentence` is. So the stop
at the Library Manager's door IS reached by hand (the bench in front), as the repair pass
rehearsed it; my run `k2_b_stop` had `<f>`'s window in front. What stays is older (issue
1954's ground): two views of one sheet, the first without the wires. NOT measured: `OK` at
the box.

### Decisions (asked, chosen, the other option)

1. N1, "about 15 lines": BUILT (the proc is 12 lines, two hooks of 2 lines). Chosen: the
   line is taken apart at the door's FIRST file, made or given up. The other option: only
   when a file is given up, which needs the files made before it kept until then and a
   press's identity to forget them (a state that can go stale between two equal lines).
   Consequence: `xschem load_new_window A C ; xschem wire ...` whose files both made their
   tab is three lines in the log where it was the typed line.
2. N2, "say what is true there": chosen `nothing is drawn on a sheet that could not be
   loaded.` for EVERY stop that finds the window one level down on an empty sheet (the
   replay cannot tell whether the session stood there too). The other option: keep the old
   end where the block's file is not there at all and change it only for a file that
   cannot be read.
3. N3, "a clean end, not a sweep": chosen the undo folders under the child's own folder
   plus the tabs closed where there is no display. On a display the tabs are NOT closed by
   `leave`: the first form of the cure closed them there too and the children with two
   tabs waited out their 60 s (above); row `K2252-Z` is green on the display arms without
   it. The other option: one rule for both arms, which needs that wait understood.
4. The look card, "what to SEE at the stop": the ruling names the stop beside the two
   doors given up and refused, whose logs go THROUGH (parts A and B: no box, the replay
   runs to the log's quit line and xschem closes). Chosen for the stop (part C): the
   Descend form's `New tab` TAKEN, its log given again from a window that shows a sheet
   with no `x1`: reachable by hand with no typed command, and typed as written. The other
   option, the stop at the Library Manager's door (the sheet already open, `Cancel` at the
   box), is what the repair pass rehearsed inside `--command`; from the event loop no box
   came there and the replay went through (the observation under the look card), so it is
   not on the card.
5. The card says File > `Quit Xschem` and that a log that goes through closes xschem at
   its last line (the session's own quit, older: issue 2233's ground). The other option:
   a card whose recording session is never quit, which needs two xschems at once.

### Gaps I know of (this pass)

- The card was typed by `event generate` from the event loop; no real key or pointer
  (no XTEST tool here), not the user's Windows X server, not 1920x1080.
- At step 5 and step 9 the replay ends xschem at the log's quit line: what stood on the
  screen in between was not read (the hook on Tcl's exit saw the bench alone).
- N1's rows drive the door first and the door last in the line (`T15`, `T17`); a line whose
  files all made their tab, and `xschem load -gui A C ; ...`, were read, not driven.
- The stale-mark road of `tab_door_files` (the unset trace) has no row of its own.
- The observation about the box at a replay by a hand's road (above) is not followed.
- The full regression was not run.

### About my own runs (this pass)

- Time by `date`: the pass began 21:03:26; this section was written at 21:33:52. Guard waits:
  0 s at every start.
- One process tree at a time, each under `timeout`, nothing on the user's screen. One chain
  ran with the harness's background switch (`lp/chain4.sh`); one foreground command was
  put in the background by the harness at 180 s (the display run that waited out its 400 s).
- No `kill`, no commit, no `git add`. Nothing was refused. No C changed, no build.
- Deletes: the nine session logs my card's starts wrote into my temp folder
  (`/home/analog/t14/c/Xschem.log`, `.1` to `.8`), each by its whole path, after a copy into
  `uf/lines/card_logs/`. Nothing else. `/tmp/xschem_emergencysave_*`: 20868 before and after
  the card's nine starts (none made, none deleted).
- The copy at the end: `git status --short` 19 lines; `info complete` of `src/xschem.tcl` and
  of the two suites 1; no autosave file; `tests/headless/.scratch` empty.

## Part 2

Item C, part 2 (the session log's door lines), built on the copy `/home/analog/g14c` at
`b3b65d4f5`, for the third landing. Nothing committed. Issues 2292 to 2299, in order
(`doc/claude/issues/NUMBERING.md` not edited: the driver records them). Files and logs:
`/home/analog/gbs15/R14/C/p2/` (`runs/` holds every suite run, `runs/runs.log` one line a
run; `make1.log` to `make5.log`; `chain_p2.log`, `chain_p2b.log`, `chain_p2c.log`, `chain_p2d.log`; `uf2/` the look card's
rehearsal; `C2_look.md` the look card). Time by `date`: start 07:09:01, end 10:10:18 on 14
December. Waits at the guard: 60 s and 120 s in the first whole run (`C_nb_gui`, `C_nb_logdir`), 180 s before
`B2_fam_nogui`, 3600 s before `B2_fam_gui` (the file `HOLD` of the second landing's gate
stood from 08:34:29 to about 09:36), 3600 s before `F4_fences_nogui` (a second `HOLD`, after this receipt was first closed),
0 s at every other start (`runs/runs.log`, `uf2/guard_waits.txt`): 66 minutes in all
before the first closing, about 13 of them spent on this receipt, the look
card and a last read of my own diff; about 125 minutes of my own work.

### What is built, by thing

| thing | issue | built | where |
|---|---|---|---|
| D123, the tab bar's `+` writes its line | 2292 | yes | `tab_add_by_hand` (the `+`'s command), `tab_door_log` |
| O20 (2) `Close tab` on a tab not in front | 2292 | yes | the close itself writes the tab's line before its own: `tab_line_log`, called by `destroy_tab()` (`src/xinit.c`) and by the tabbed arm of the `exit` branch (`src/scheduler.c`), and before a way up by `tab_line_way_up`; `tab_ctx_cmd`, arm `close`, writes only the line of the tab that is in front again after the close |
| O20 (3) `Close tab` on the one tab, `OK` | 2292 | yes | `tab_ctx_cmd`, `tab_close_line` |
| O20 (4) `xschem load -inplace` typed alone, one level down | 2293 | yes | the dispatcher's `load` branch |
| O20 (5) File > `Open in new window` left at the Load form | 2293 | yes | the dispatcher's `load_new_window` branch |
| O20 (6) a save answered `No` at `Save an empty sheet?` | 2293 | yes; MEASURED first: the replay wrote the empty sheet over the design | the dispatcher's `save` branch; the save key in `callback.c` (read, not driven) |
| O20 (7) Tools > `Replay action log...` writes its file; the palette writes its line | 2294 | yes, and the chooser left is a comment; a typed line that IS the door too | `replay_action_log_dialog`, `replay_dialog_press`, `replay_dialog_line`, `replay_quit_line_under_way` |
| the door typed alone, the session ending inside its replay | 2294 | yes (row `T5`) | `replay_quit_line_under_way` |
| a log replayed inside itself (made reachable by (7)) | 2294 | yes: the line is not carried out, one sentence | `replay_of_itself`, `replay_action_log`, `replay_action_log_run` |
| issue 2240 Open 4 (a), the Execute TCL dialog asks | 2294 | yes | `replay_door_tclcmd`, `replay_door_by_hand` |
| EXTRA (8) typed `xschem load A B` in an untouched window | 2295 | yes | the dispatcher's `load` branch (`own_first`) |
| EXTRA (11) `xschem symbol_in_new_window` | 2295 | yes: stops a replay / the session's comment where it opened nothing | the dispatcher's `symbol_in_new_window` branch |
| EXTRA (9) a door given up inside a typed line | 2296 | yes, at the three places that write the comment | `door_typed_given_up`, `door_press_declined`, `newwin_door_taken_down`, `door_stop_log()` |
| EXTRA (13) the close refused with a form up | 2296 | yes (the same place) | `door_press_declined` |
| EXTRA (12) a replayed second view of the sheet in front | 2297 | yes: asked as a hand is | `already_open_ask()` in `xinit.c` |
| EXTRA (10) a door taken at `Already open` asks again at a replay | 2297 | NOT built: Limit with its measurement, Open 1 of issue 2297 | - |
| the door holds the editor's Simulate, Netlist, OP Analyzer lines | 2298 | yes | `replay_editor_held`, `replay_under_way`, `simulate_from_button`, `simulate`, `replay_line_held()` and the `netlist` branch, `opaw::key` |
| the end sentence by kind, with whose the results are | 2299 | yes | `replay_run_refused`, `replay_runs_begin`, `replay_runs_say` |
| both calls of `ase::ui::replay_unsaved_sessions` | - | kept (`/usr/bin/grep -c` says 2) | `replay_unsaved_windows`, `replay_unsaved_names` |

Not built and not decided, as told: issue 2240 Open 4 (b) (a key bound to the action); the
user's ruling 1441 and rule 1619; issue 2050's doors; issue 2166 Open 2; issue 2210's point;
the title after `Re-run Point`; what the card O20 leaves by its own recommendation. Also not
built: in suite 2252 a child's tabs are closed only without a display (not understood; not
touched); the stale-mark road of `tab_door_files` has no row.

### Rows red first

Every new suite was run on the display arm on the copy as it stood before its code
(`runs/red_*.txt`), then after (`runs/g*_*.txt`):

| suite | red first | after |
|---|---|---|
| `test_tab_bar_doors_write_their_lines_2292` | 11 FAILED (4 passed) | ALL PASS 15 |
| `test_three_door_lines_replay_as_the_session_2293` | 8 FAILED (5 passed), of them 5 faults of the rows (repaired) and N1, N2, S1/S2 the product's: row S2 is the replay that wrote the empty sheet over the design | ALL PASS 13 |
| `test_replay_door_writes_its_file_2294` | 12 FAILED (4 passed); row P5 later, 1 FAILED; row S1 later, 1 FAILED (17 passed): the second replay of the session's own log ran the file inside itself to Tcl's limit of nested calls; row T5 last, 1 FAILED (18 passed): the log held the typed `replay_action_log_dialog` | ALL PASS 19 |
| `test_typed_load_of_two_files_logs_both_2295` | 8 FAILED (2 passed) | ALL PASS 10 |
| `test_typed_line_keeps_commands_after_a_door_2296` | 8 FAILED (1 passed) | ALL PASS 9 |
| `test_replayed_second_view_asks_2297` | 6 FAILED (3 passed) | ALL PASS 9 |
| `test_replay_holds_editor_simulate_and_netlist_2298` | 4 FAILED (5 passed): 2 starts and a netlist at a replay by both doors, a run stopped, the analyzer opened | ALL PASS 9 |
| `test_replay_end_sentence_names_each_kind_2299` | written after its code: seen red with `src/xschem.tcl` as at HEAD put in its place for one run (`runs/red_2299_nogui.txt`: ABORTED, no kinds), then my file put back and compared, same bytes | ALL PASS 6 |
| `test_replay_door_asks_once_over_unsaved_work_2240` rows X1 (turned), X2 (new) | 2 FAILED (41 passed): the file ran with no question | ALL PASS 43 |

Rows turned in older suites: `test_replayed_quit_line_asks_2169` row X6 (the menu's Cancel
case holds the door's command with its file); `test_replay_says_refused_run_lines_2195` rows
S1 to S4, S7, S8, C1 (the end sentence's words: its formats `ONE`, `MANY`, and `MIXED` for
S7); the tip `replay-says-refused-run-lines` (its `why` and its proof quote the new words);
the line `endsaid` of `test_ase_replay_starts_no_simulation_2257`,
`test_ase_load_and_rundir_write_answer_2257` and `test_ase_kept_state_named_in_log_2258`
(they read the count out of the old end sentence; now they add up the counts of the new
sentence's parts). I had NOT searched `tests/` for the old sentence before I respelled it:
the first chain found it (`test_ase_replay_starts_no_simulation_2257`, 12 rows red on
`--logdir`), then `/usr/bin/grep -rn` over `tests/` and `src/` for the old words: none left.

### Runs

Every run is `sh /home/analog/gbs15/R14/C/p2/run.sh <name> <arm> <suites>` (the guard, then
`run_suites.sh` under `timeout`, `AUDIT_DISPLAY=private`, my `TMPDIR`); one line a run in
`runs/runs.log`, the whole output in `runs/<name>.txt`. Counts are suites, `--nogui` /
display / `--logdir`.

**On the copy as it is handed back** (`chain_p2c.log`, 09:50:06 to 09:55:47, after the last
change to a source file, the cure of row `R2294-T5`):

| run | suites | `--nogui` | display | `--logdir` |
|---|---|---|---|---|
| my 8 new suites and the 6 turned ones (2169, 2240, 2195 and the three of ASE-L's replay): `A3_mine_*` | 14 | 14 PASS | 14 PASS | 14 PASS |
| the session log's family: `B3_fam_*` | 12 | (below) | 12 PASS | 12 PASS |
| 21 of the neighbours: `nar1_2265_gui` | 21 | - | 19 PASS; `test_palette` NORESULT; `test_close_quit_say_form_up_2265` 1 FAILED | - |

**Before that cure and after every other change** (`chain_p2b.log`, 08:26:21 to 09:50:04):
mine 14 / 14 / 14 PASS; the family with, on `--nogui`, 6 fences of the tree's text
(`test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626`,
`test_snprintf_fmt_1608`, `test_selflog_grep_guard`, `test_suite_watchdog_1403`) 18 / 12 / 12
PASS; the 49 neighbours (the doors, the tabs, the Command window, ASE-L's replay,
`test_startup_quiz`): 43 PASS and 5 self-skips without a display, 47 PASS on the display,
47 PASS on `--logdir`. Not PASS, by name, on every arm it runs on: `test_palette`
(NORESULT: an unregistered probe that prints no banner) and
`test_close_quit_say_form_up_2265` (1 FAILED, row `C7-2265`).

**The first whole run** (`chain_p2.log`, 07:55:00 to 08:19:45, before the guard against a
log replayed inside itself and the turn of ASE-L's three suites): mine 11 / 11 / 11, the
family and fences 18 / 12 / 12, the neighbours 43 / 47 / 46 PASS; the same two names, and
`test_ase_replay_starts_no_simulation_2257` on `--logdir`, FAILED (12): its `endsaid` line
read the old end sentence (turned, above; PASS since).

**Row `C7-2265`** of `test_close_quit_say_form_up_2265` (item F's suite: after the refused
Ctrl-w the form is left by Cancel and the status line still reads the line, `{left 1 {0
1}}` for `{left 1 {0 0}}`). RED in every run of the list of 49 (display twice, `--logdir`
twice) and behind the 20 suites that stand before it in that list (`nar1_2265_gui`). GREEN
alone (`again_2265_gui`), in a list of 9 (`g2_fam_gui`) and behind its two predecessors
(`seq_2265_gui`). With `src/xschem.tcl` AS AT HEAD in the place of mine for one run of the
same 21 suites (`nar2_2265_head_tcl_gui`; the binary stayed; my file put back and compared,
same bytes): red the same. So it is not part 2's Tcl; of part 2's C changes none is on that
road (read, not measured: a copy built at `b3b65d4f5` would settle it). The cause is not
found: something a suite earlier in the list leaves on the shared display or in the shared
test home. It is the driver's to place.

Other runs: 23 suites that replay tab-making lines after the change in `already_open_ask()`
(`risk_2297_gui`, 23 PASS); the red and green runs of the table above; builds `make1.log`
to `make5.log`, rc 0, the binary newer than every C file.

Checkers, on the copy as handed back: `tclsh tests/headless/issue_stamp.tcl` says
`ISSUE-STAMP: ok (0 problems)`; `/home/analog/gbs15/R14/check_lists.tcl` says `terminators: 2 (want 2)`, `hcases: 560 entries` and `dcases: 550
entries`, both `last=headless/test_no_untitled_litter, dups=0`, `quiz: complete=1 questions=586`,
`stray entries outside the lists: 0` (`lists_last.txt`); `/usr/bin/grep -c
'ase::ui::replay_unsaved_sessions' src/xschem.tcl` says 2; `git diff --check` says nothing;
`git status --short | wc -l` says 37 with this receipt.

The look card (`/home/analog/gbs15/R14/C/p2/C2_look.md`) was rehearsed off screen in the
user's form at 1366x768 and at 1920x1080 (its section `## Rehearsed`; `uf2/`). The
rehearsal's session logs are `/home/analog/t14/c/Xschem.log` and `.1` to `.8`, in my own
`TMPDIR`; they are left there (the rehearsal's records name them).

**The run that was queued when this receipt was first closed** (10:10:18): `F4_fences_nogui`
(the six fences of the tree's text and `test_startup_quiz`, `--nogui`), sent at 10:02:55,
was held 3600 s at the guard by a second `HOLD` (written at 09:59:14, the second landing's
gate again) and ended at 11:05:08: 7 PASS of 7 (`test_issue_stamp` 102 checks,
`test_home_isolation` 123, `test_registered_banner_1626` 10, `test_snprintf_fmt_1608` 48,
`test_selflog_grep_guard` 392, `test_suite_watchdog_1403` 40, `test_startup_quiz` 783). It
is the fences' run on the copy as handed back; this paragraph was written at 11:05:34. The run
`nar2_2265_head_tcl_gui` passed the guard at 09:58:26, before that `HOLD` was written, and
so ran its last two minutes beside that gate.

## Cards (part 2)

Every choice the brief does not spell out: what was asked, what I chose, the other options,
how to undo.

1. **The one tab closed with `OK` over unsaved work** (O20 (3)). Asked: a line. Chosen:
   `xschem exit force`, so the log given again lets the same edits go; `xschem exit` where
   nothing was unsaved; the comment where the box was answered Cancel. Other: always the
   plain `xschem exit` (asks again at a replay). Undo: `tab_close_line` returns `{xschem
   exit}` in its second arm. Issue 2292, Open 1.
2. **The save answered `No`** (O20 (6)). Chosen: the comment of every save answered No
   (`# not saved, answered No: xschem save`). Other: `# declined:`. Undo: the two `if`s
   (`save` branch, `callback.c`). Issue 2293, Open 1.
3. **The replay door's own line** (O20 (7)). Chosen: beyond the card's two doors, the same
   line where `replay_action_log_dialog` is the ONE command of a typed line, and the
   comment where the chooser was left (the menu, the typed line), because the live command
   waits at the chooser when the log is given again: the same fault at the same door.
   Other: the menu and the palette alone. Undo: `replay_dialog_press` answers `{}` for
   `ciw_exec`; `replay_dialog_line` without its `elseif`. The same for a session that ENDS
   inside the replay of the door typed alone (row `R2294-T5`): `replay_quit_line_under_way`
   hands the door's line with the file in the place of the typed command.
4. **A log replayed inside itself.** Not asked. With the door's line naming its file, a
   session that replays its OWN log (the chooser's first answer) holds a line that replays
   the file it stands in; given again it ran to Tcl's limit of nested calls, every earlier
   line carried out at each turn (row `R2294-S1`). Chosen: that line is not carried out,
   one sentence, the replay goes on. Other: stop the replay there. Undo:
   `replay_of_itself` answers 0.
5. **Issue 2240 Open 4 (a).** Chosen as given (`ask-there-too`): the dialog's own
   evaluation; a timer's call while its text waits is not asked (row S11 of the 2240 suite
   stays). After `No` nothing is written (that dialog writes no line of its text).
6. **EXTRA (8).** Chosen: every further file that made its tab is written `xschem load -gui
   {<file>}`, the form `tab_made_one` already writes. Other: `xschem load_new_window
   {<file>}`. Undo: the one `log_action` line under `own_first`.
7. **EXTRA (11).** Chosen: where the door opened nothing (answers 0 or 3) a replay stops and
   the session's press is a comment. The reader's own case (nothing selected) is the same
   in a session and at a replay and is left (issue 2295, Limits).
8. **EXTRA (9) and (13): the rule of issue 2232 replaced at the three places.** That rule
   said "nothing of the line is live from the door onward"; the commands had run. Chosen:
   they are written, each as its own line, by the machinery the last pass of part 1 built
   (`::door_typed_rest`). Where the door's place is not certain the comment stands alone,
   as before. Other: leave the rule and file the fault. Undo: `door_typed_given_up`
   answers 0. Issue 2296, Open 1. THE DRIVER'S OR THE USER'S: this changes a rule an
   earlier round built on purpose.
9. **EXTRA (12): a box, not a stop.** Chosen: a replayed line that would make a second view
   of the sheet in front asks `Already open`, the rule the roads already have where
   ANOTHER window shows the file; Cancel stops the replay. Other: stop with a sentence and
   no box (a session that made a second view on purpose would then never replay); leave
   it. Undo: the block added to `already_open_ask()`. 23 suites that replay tab-making
   lines were run after it: none met the box.
10. **EXTRA (10): left.** The cure to weigh was "the log holds the answer, so the replay
    does not ask". Chosen: `leave`, because without the box a log given to an xschem that
    shows the file for another reason makes a second view with no word (what (12) cures),
    and the card O20 itself calls a box the safe side. Issue 2297, Open 1: THE USER'S.
11. **What "a replay" is for the editor's lines** (2298). Chosen: ASE-L's test (a call of
    `replay_action_log` is under way: the menu's door, the command typed, a script's own
    call), and only a line of the file itself (a proc that a line calls runs its own
    netlist and simulation: row E8). Other: the two doors of a hand only. Undo:
    `replay_editor_held` answers 0. A log given to `source` is no replay. One spelling falls on
    the other side and is left there as the safe one: `xschem simulate` inside a proc that
    a line calls is held (the dispatcher calls `simulate` from the top level); read from
    the code, not driven; issue 2298, Limits.
12. **The menu bar's `Simulate` at a replay with a simulation under way** would STOP it
    (measured, row E4): held as a stop, with its own sentence.
13. **The OP Analyzer's line** is held (EXTRA (5)): `opaw::key` asks the same proc.
14. **The end sentence** (2299). Chosen: one sentence, each counted kind with its own words
    and count, joined by `; `; the entry to press for the two kinds of simulation; the
    rule's sentence where a held kind was counted; whose the results are where a
    simulation was not started. ASE-L's kinds are read from the sentence its code hands
    over (`ase::ui::replay_held_said`), because `src/ase_window.tcl` is item D's and its
    calls carry no kind: row K1 reads every such sentence from the tree's text and goes
    red if one is reworded out of its kind. Other: a `kind` argument in D's calls (a
    change in D's file). Undo: `replay_runs_say` as at `b3b65d4f5`.
15. **Registration.** Suites 2292 to 2298 need a display for every row: `dcases` alone, as
    CLAUDE.md says for a display-only suite; 2299 in both lists. Without a display they
    print their `skip:` lines and a banner of 0 checks.
16. **Tips.** Eight new (one per thing a designer will notice), one reworded. A new topic,
    `The replay door's own line`, because `The replay door` is full.

## Join (part 2)

What this part touches where items S, A part 3 and F part 2 meet it:

- **`src/xschem.tcl`** (Tcl only). New procs: `tab_add_by_hand`, `tab_close_line` (before
  `setup_tabbed_interface`); `door_typed_given_up`, `door_typed_rest_open` (before
  `door_press_declined`); `replay_of_itself` (before `replay_action_log`);
  `replay_under_way`, `replay_editor_held` (behind `replay_run_refused`);
  `replay_door_tclcmd` (before `replay_door_by_hand`); `replay_dialog_press`,
  `replay_dialog_line` (before `replay_action_log_filetypes`). Changed: the `+` button's
  `-command` (`tab_add_by_hand`); `tab_ctx_cmd` (arm `close`); `door_press_declined` (its
  several-commands arm); `newwin_door_taken_down`; `open_sub_schematic` (one line behind
  `xschem log_action -selection`); `simulate_from_button` and `simulate` (one line each at
  the top); `replay_action_log` (the guard, the stack around `source`);
  `replay_action_log_run` (two lines: `replay_of_itself`, `incr ::replay_door_began`);
  `replay_run_refused` (an optional argument), `replay_runs_begin`, `replay_runs_say`;
  `replay_quit_line_under_way`; `replay_door_by_hand`; `replay_action_log_dialog`. New
  globals: `replay_door_began`, `replay_dialog_press`, `replay_files_under_way`,
  `replay_runs(kinds)`. NOT touched: `ask_save` and its helpers, `alert_`, `tclcmd`,
  `tclcmd_ok_button`, `ciw_exec`, `replay_unsaved_ask`, `form_up_say`, `edit_prop`,
  `close_without_a_word`, `quit_xschem`, `close_schematic_entry`. `replay_door_tclcmd`
  READS item G's `tclcmd_ok_button` by name and by its `uplevel` (rows X1, X2 and S11 of
  the 2240 suite fence it).
- **`src/scheduler.c`**: the `load` branch (`own_first`; the record taken back after the
  walk above a block); the `load_new_window` branch (the Load form left); the `save`
  branch; the `symbol_in_new_window` branch; the `netlist` branch (one line at its top);
  new `replay_line_held()` behind `replay_tab_stop()`.
- **`src/callback.c`**: the save key's log site. **`src/actions.c`**: `door_stop_log()`.
  **`src/xinit.c`**: `already_open_ask()`. **`src/opa_window.tcl`**: `opaw::key`.
- **`src/save.c`, `src/property_form.tcl`, `src/ase_window.tcl`, `src/ase.tcl`,
  `src/ciw.tcl`, `src/action_registry.tcl`: not touched.**
- **`src/startup_quiz_bank.tcl`**: eight questions behind
  `replay-stops-tab-line-that-makes-none`; `replay-says-refused-run-lines` reworded (item
  D reworded it before: its `why` and proof now quote `replay_runs_say`'s new words).
  Topics: `What the session log holds` and `Session log: doors given up` and `Typed
  commands` and `Simulate button` are now at the cap of 6.
- **`tests/run_regression.tcl`**: eight lines in `dcases` and one in `hcases`, behind
  `headless/test_stopped_form_line_sentence_2255`.
- **Older suites edited**: `test_replayed_quit_line_asks_2169` (row X6),
  `test_replay_door_asks_once_over_unsaved_work_2240` (X1, X2),
  `test_replay_says_refused_run_lines_2195` (its three formats; item D edited row S8 of it);
  three suites of item D that are in the tree (`test_ase_replay_starts_no_simulation_2257`,
  `test_ase_load_and_rundir_write_answer_2257`, `test_ase_kept_state_named_in_log_2258`):
  one line each, `endsaid`. A later change of item D to these suites meets that line.
- **Issue files**: 2292 to 2299 new; 2232, 2192, 2231, 2233, 2240 (the points built, their
  stamps). **`doc/claude/TEST_LESSONS.md`**: four bullets before `## 7. Scope` (item D put
  four at the same place).
- **A suite another item's change can meet**: a suite that gives a log with `xschem
  netlist ...`, `xschem simulate`, `simulate_from_button` or `opaw::key` as its own lines
  to `replay_action_log` now gets the sentence and no netlist; a suite that types a line
  of several commands with a door given up reads more lines in the log; a replay through
  the door of a line that opens the sheet in front in a new tab meets the box.

## Gaps (part 2)

- The save key's site (2293) and the netlist keys' lines (2298) are read, not driven.
- (13) is driven with the property form stood in for.
- The simulator's start, the stop and the analyzer's window are stood in for in suite 2298:
  no simulator was started by any run of mine. The look card does not press `Simulate`.
- The full regression was not run (not mine to run).
- One warning in a build log (`make3.log`: `actions.c`, an older line, `strrchr`): not mine.
- The 49 neighbours were run on the three arms before the cure of row `R2294-T5` (one arm of
  `replay_quit_line_under_way`); after it, 21 of them on the display, my 14 suites and the
  family.
- Row `C7-2265` of item F's suite is red in a long list and green alone, with my Tcl file or
  with HEAD's (`### Runs`): its cause is not found.
- `xschem simulate` inside a proc that a replayed line calls is held (issue 2298, Limits):
  read, not driven.
- I searched `tests/` for the old end sentence only after a run went red on it.

### What a last read of my own diff found (during the guard's hour)

- The door typed alone, with the session ending inside its replay, wrote the typed command
  with no file: built (row `R2294-T5`, red first).
- The row name I had changed in `test_replay_says_refused_run_lines_2195` carried a pass
  label of the line as it stood: dropped from that one line (seven older lines of that
  suite carry the same words; not mine, not touched).
- Issue 2298's file said the page's card for the editor's lines was accepted by the user; I
  have no record of that. It now says what the driver's note records: the user accepted the
  rule (a replayed log starts no simulation), and the note carries it to the editor's lines.
- `xschem simulate` inside a proc: the comment, the issue's Limits and card 11 now say it.

## Part 2, repair pass

The second reading of part 2 (`/home/analog/gbs15/driver/verify14_C4.md`) and the driver's
rulings on it (`/home/analog/gbs15/R14/rulings14_C4.md`): twelve things to build, four left.
Work folder: `/home/analog/gbs15/R14/C/r2/` (the reader's seven probes copied there with
their paths turned, `probes.sh`, `runp.sh`, `run.sh`, `runs/`, `logs/`). Nothing committed.

### How each row was taken red

Before any product file was changed: (1) the reader's seven probes on the copy as it stood
(`sh probes.sh before`, 12:08:04 to 12:09:08; `logs/before_<probe>.out`,
`run/pG/RESULT_g14c.txt`): red as the report says; (2) my new and turned rows on the same
product (`runs/red_gui.txt`, 12:21). After the cures: the probes again (`logs/after_*.out`,
12:37 to 12:38) and the suites.

### What is built, by ruling

| ruling | what | where | red before (the reader's row; mine) | after |
|---|---|---|---|---|
| 1 (F1) | the tab's own line (`tab_line_log`) before the close's line, written by the close itself; `tab_ctx_cmd` drops its own line before the close | `destroy_tab()` (`src/xinit.c`); the tabbed arm of the `exit` branch of `xschem_cmds_e()` that closes the main window's sheet (`src/scheduler.c`; the arm of separate windows wrote it already; the other tabbed arm goes through `destroy_tab()`) | `pB.a1r`, `a3r`: the replay ended on `tb.sch` with the wire and wrote it (140 bytes for 119); `a5r`: 2 tabs; `R2292-A1` to `A6`, `C5`, `G1` | `a1r`, `a3r`: `t2.sch` in front with the wire, `tb.sch` 119 bytes; `a5r`: 1 tab; rows green |
| 1 (F1) | `xschem new_schematic destroy <tab>` that closes nothing stops the replay with one sentence | `replay_close_stop()`, the dispatcher's `new_schematic` branch | `R2292-A7` (the replay went on: `door 1`) | the sentence, `door 0` |
| 2 (F2) | the door's line holds the count of bytes and the checksum; as a line of a replayed log it is carried out only on those bytes, else the replay stops with the sentence; the guard compares the files | `replay_log_sum`, `replay_log_read`, `replay_log_record`, `replay_log_check`, `replay_log_prefix`, `replay_log_named`, `replay_door_line`, `replay_file_id`, `replay_of_itself`, `replay_action_log`, `replay_action_log_run`, `replay_door_typed_line`, `replay_dialog_line`, `replay_quit_line_under_way` | `pD.n1r`: 3 wires, `tb.sch` written (155 bytes); `pE.e1r`: said and passed over; `pE.e2r`: 2 tabs for 3; `pC.z1r`, `pE.e2c`: 3 wires for 2; `pF.f1`: 5 wires; `R2294-S1` to `S3`, `N2`, `E1`, `E2`, `L1`, `T6`, `M1`, `M3`, `P1`, `P5`, `T1`, `T5` | `n1r`, `e1r`, `f1`: stopped with the sentence, nothing of the other file carried out, `tb.sch` 119 bytes; `e2r`, `e2c`, `z1r`: the session's end; rows green |
| 3 (F3) | the hold asks the door's own flag, not the caller's level | `replay_under_way`, `replay_editor_held`, `replay_line_held()`; callers `simulate`, `simulate_from_button`, `opaw::key`, the `netlist` branch | `pA` cases `e` to `i`, `l`, `m`: 1 start each (and the netlist written); `R2298-E8`, `E9` | 0 starts, the netlist the same; `j_after`, `k_afteridle` start (the Limit) |
| 4 (F4) | with no Command window the held line's sentence and the end sentence go to stderr | `replay_say`, used by `replay_editor_held` and `replay_runs_say` | `R2298-B1` (stderr empty) | green on every arm |
| 5 (F5) | `xschem load_new_window` given up inside a typed line keeps the command typed after it | the `load_new_window` branch (`door_typed_given_up`) | `pC.t8r`; `R2296-D9`, `D10` | green |
| 6 (F6) | the older command in the Execute TCL dialog is armed as the door: the quit line asks, `xschem exit force` over work unsaved before the replay is refused | `replay_action_log_asks` (`replay_door_tclcmd`) | `pB.c1`: the process ended, `tb~.sch` left; `pG`: `XSCHEM ENDS`; `pB.k5`: the sheet dropped; suite 2229 `T7`, suite 2240 `X3` | `c1`: the box `Ask Save` came, xschem stays; `pG`: alive, `Save State?` up; `k5`: the sheet kept, the refusal's sentence |
| 7 (F7), first half | `Already open` answered Cancel inside a typed line: the command before the door and the commands after it are lines | `door_cancel_log()` (`src/actions.c`), two sites of `ask_new_file()` | `pC.t9`: the comment alone; `R2296-D11`, `D12` | wire, comment, wire |
| 8 (F9) | the end sentence's `run` kind names no entry: `(its line above says what to press)` | `replay_runs_say`; the tip `replay-says-refused-run-lines` | suite 2195 rows `S1` to `S4`, `S7`, `S8`, `C1`; suite 2299 `K2` (turned first, red) | green |
| 9 (F10, F11, F13) | the look card's `Before:` of step 6; issue 2298's line 5; the counts of red rows gone from issues 2292, 2294, 2296, 2298 | `C2_look.md`; the issue files | - | - |
| 10 (F12) | rows `X1`, `X2` of suite 2240 read the count of `ask_save` calls and the keyboard's place again | the suite | (rows that read more; green on the product as it stood, with the place measured: the box holds the keyboard, `.dialog`) | green |
| 11 (thing (d)) | one `xschem redraw` when the outermost replay ends | `replay_action_log` | `pD.d1`, `pE.e4`: 39967 pixels differ from a redraw; `R2294-W1`, `W2` | 0 |
| 12 | the look card's step for issue 2298, with its warning | `C2_look.md` step 10 | - | driven by the rig (`logs/after2_pX_card.out`): the sentences as the card writes them, the button's mark not orange |

The two product procs that netlist one level down, through the door: `op_annot::_oracle_run`
(row `R2298-E11`) wrote its deck before the change (`runs/red_gui.txt`) and after;
`cellview` (row `E10`) after: its window comes and its traversal's netlist is written. Its
row's first form asked a widget that does not exist and reported nothing before the
change, so for `cellview` "before" is read from the code (the level rule did not hold a
call inside a proc), not measured. ASE-L's suites of issues 2194 and 2258 and
`test_ase_replay_starts_no_simulation_2257` are untouched and green; suite 2195 is turned
in two places (the `run` kind's words; row `U1`'s file carries the record).

The record's own procs (`replay_log_sum`, `replay_log_read`, `replay_log_record`,
`replay_log_check`) use commands Tcl 8.4 has. Seen on the way: `src/xschem.tcl` as it
stands on HEAD already needs Tcl 8.5 elsewhere (`lassign`, `dict`, `{*}`); not this pass's.
The checksum was held once to `zlib adler32` over one megabyte (the same number) and to
the published value for the word `Wikipedia`; a megabyte took about a tenth of a second
in plain tclsh on this machine. Row `R2294-K1` keeps the first two.

### Not built, and why

- **F7, second half** (one of the commands typed after a door given up writes its own line,
  the others are in no line): the mechanism is the Command window's own writer
  (`ciw_log_outcome`, `src/ciw.tcl`, not this item's), which writes the commands left only
  where nothing was written while they ran. The door's mechanism cannot write the others in
  their order with no line twice. The Limit stays in issue 2296 with the reader's two
  measurements (`pC.t2`: 0 wires for the session's 1; `pC.t10`: 137 bytes against 119), and
  it is Open 2 of that issue: a card for the user.
- **F8** (the hand's press while a replayed line waits): left, by the rulings; a written
  Limit of issue 2298 with `pA.q_handpress` and `s_handstop`.
- **Cards 9, 10 of part 2** (issue 2297 Open 1), **issue 2240 Open 4 (b)**, issue 2050's
  doors: kept by name, not touched.
- **Separate windows, a window not in front at the replay's end**: not drawn (driven:
  `pW_windows.tcl`, `logs/after2_pW_windows.out`: 41556 pixels differ from a redraw; the
  window in front at the end: 0). A Limit of issue 2294, as the ruling allows.
- `test_descend_symbol` (older) and the reader's refused `Write`: not mine.

### Cards (repair pass): what the rulings do not spell out

1. **The record is two more words of the door's line** (`replay_action_log_run <file>
   <bytes> <checksum>`), not a comment line before it. Why: one line stays one command; a
   comment line can be parted from its line by hand. Undo: `replay_door_line`.
   Other: a comment line before the door's line that holds the record. Way back:
   `replay_door_line`.
2. **The checksum is Adler-32 in plain Tcl** (`binary scan`, `expr`). Why: Tcl 8.4 and 8.5
   carry no checksum command, and a log must be read by another build than the one that
   wrote it. Other: `zlib adler32` where it is (8.6 only; the same number, faster); md5
   (a package). Not measured: its time on a log of megabytes.
   Way back: `replay_log_sum` (one proc; a log written with one checksum stops at its door
   lines under another).
3. **A line with a record is held to it wherever it is given** (typed by hand, a script),
   not only inside a replay; by hand a mismatch is said and nothing is replayed (no stop:
   there is no replay to stop).
   Other: held to the record only inside a replay (by hand the record is passed over and
   the whole file read). Way back: the test `$bytes ne {} || $sum ne {}` of
   `replay_action_log_run`.
4. **The session's own log replayed in itself**: the door's line names a beginning of the
   file shorter than what is being read, and that is carried out (the session did it); the
   guard's sentence is left for a line with no shorter record (the older command, a link).
   Why: rows `pE.e2r` and `pC.z1r` ask the session's end. The look card's step 9 changes
   with it (the `Netlist` sentence twice; no `is being replayed already`).
   Other: the guard's sentence for every line that replays the file it stands in (the log
   then ends short of the session). Way back: the `$bytes < [lindex $e 1]` line of
   `replay_of_itself`.
5. **Where the file has grown, a copy of its first bytes is read** (`XSCHEM_TMP_DIR`,
   removed by the door that made it); the sentences name the log, not the copy
   (`replay_log_named`).
   Other: the recorded beginning carried out from memory, with no file (weighed in the
   second repair pass, ruling 3: the engine needs a file). Way back: `replay_log_prefix`
   returns `$path`.
6. **The door typed in the Command window writes its own line with the record**: alone, in
   the place of the typed line; inside a line of several commands, taken apart at the door
   (`door_typed_given_up`; rows `T6` to `T9`). A typed door that did not begin for a file
   that cannot be read is now the comment `# declined: replay_action_log_run` (it was the
   live typed line); the question answered No writes what it wrote (issue 2240's own rule
   and sentence; I had put the comment there too, suite 2240 rows `H1`, `H2` went red on
   `--logdir`, and it was taken out). Why: a typed line holds no record, and by ruling 2 a
   door's line with none stops the replay: without this every log of a session that typed
   the door would stop at it.
   Other: the typed line stays as typed (every log of a session that typed the door then
   stops at it). Way back: the calls of `replay_door_typed_line`.
7. **The word of a line with no record**: `the line holds no record of that log's bytes`
   (true for an older build's line, a line by hand, a typed line that could not be taken
   apart alike).
   Other: one reason for each of the three kinds of line. Way back: the first line of
   `replay_log_check`. The sentence around the word is turned by the second repair pass
   (ruling 4).
8. **Hand-written files whose line gives a file to the door** (older fixtures: suites
   2169 `Q15`, 2240 `A9`, 2195 `U1`, 2254 `N3` to `N5`) were stopped by ruling 2 and now
   carry the record, worked out by the product's own procs. The older command
   (`replay_action_log <file>`) in such a file asks no record, as before.
   Other: turn those fixtures to the older command, which asks no record. Way back: the
   fixtures' lines (`git diff` of the four suites).
9. **The older command typed is left as it was** (a line with no record; given again it
   reads what stands under the name): ruling 2 speaks of the door's line. A Limit of
   issue 2294. For the driver: the same hazard, one command further.
   Overtaken: the second repair pass builds it (ruling 2); what is left is its Limit.
10. **The netlist's hold exempts the program's own reads** (`xschem netlist -noalert`) unless
    the command is a line of the file itself. Why: the brief asks that `cellview` and the OP
    annotation's save block are not left half done; both issue that option, and so do
    ASE-L's two. What it leaves: `xschem netlist -noalert` inside a proc the file made is
    carried out (a Limit of issue 2298). Other: hold all and let `cellview` come up empty.
    Way back: the scan for `-noalert` in the `netlist` branch (`src/scheduler.c`).
11. **A `destroy` that closes nothing says one of three reasons** (no tab or window of that
    name; the tab of that name is not in front; the close was not carried out), read before
    the close.
    Other: one sentence with no reason. Way back: `close_why` in the `new_schematic`
    branch.
12. **A `Close tab` of another tab given up at its box** now leaves one line (the bench's
    tab, after) where it left two (row `C5`).
    Other: two lines as before (the tab's own and the bench's). Way back: the arm `close`
    of `tab_ctx_cmd`.
13. **Suite 2298 is in both lists** of `tests/run_regression.tcl` (row `B1` runs without a
    display); the rows of F6 live in suites 2229 and 2240, the `Save State?` half has the
    reader's `pG` as its row and no suite row.
    Other: `dcases` alone (row `B1` then waits for a display it does not use). Way back:
    the one line in `hcases`.
14. **The redraw is asked once, at the outermost replay's end**, of the window in front.
    Other: a redraw after every replayed line, or of every window at the end. Way back: the
    one `xschem redraw` line of `replay_action_log`.
15. **Below its top level a tab's line names the place alone** (`tab_line_log 1`). A tab that
    is closed one level down has written the lines of its way up before the close
    (`carried_levels_release()`), so at a replay the tab shows the bench there, and a line
    with the block's sheet stopped the replay (suite 2232 rows `C1`, `C2`, red on `--logdir`
    with the first form of the cure). A line with no sheet is read as an older log's: it
    brings the tab in front and proves nothing about its sheet.
    Other: the line with the sheet the tab shows (it holds only where the way up comes
    after it). Way back: the `1` of `tab_line_log 1` at its call sites.
16. **Older rows that read a close's lines word for word are turned** with that reason:
    suite 2232 `S1` to `S4`, `C1`, `C2`; suite 2231 `S9` (the tab's line stands before the
    close's line with tabs too).
    Other: none; the rows read the lines word for word. Way back: the rows' older
    expectations (`git diff` of the suites).
17. **A file the door's chooser gives inside a replay asks no record** (a line
    `replay_action_log_dialog` of an older log, or of a typed line of several commands: the
    chooser opens, a person answers it). Why: the file is that person's choice at that
    moment; a stop with "no record" there would refuse what was just chosen. Row `G2` (not
    taken red: with the cure's first form it would have stopped).
    Other: the stop of a line with no record. Way back: `chosen_` in
    `replay_action_log_run`.

### Limits as they now stand

Issue 2292: the card's own (a second tab closed with `OK` asks again; and the others, as
written). Issue 2294: the older command typed holds no record (until the second repair
pass, below: it writes the door's line now); a typed line that cannot be
taken apart holds none and stops; the record is of the bytes, not of the files those lines
name; the checksum is no proof against deceit; separate windows (above); the Execute TCL
dialog writes no line. Issue 2296: the mixed line (Open 2); the door named twice or inside
`if`. Issue 2298: what fires after the door has come back (`j_after`, `k_afteridle`); the
hand's press meanwhile (F8); `-noalert` inside a proc; a log given to `source` is no replay.

### What changed that nobody asked for

- Without a Command window the held line's sentence and the end sentence are on stderr.
- A typed `replay_action_log_run <file>` whose file cannot be read is a comment in the log.
- `test_startup_quiz`: the proof of the older tip `typed-replay-asks-at-quit-line` quoted
  a line of `replay_action_log` that this pass rewrote (`replay_quit_arm $file`); turned
  to the line as it stands. The tip `tab-bar-plus-is-a-log-line` says the close's own
  line now.
- Three logs that the code before carried out and this one STOPS at (each as ruled; a
  designer sees the difference): a typed `if {...} {replay_action_log_run <file>}` (the
  line stays as typed, holds no record, and the log given again stops at it: 2 wires
  before, the stop now; case `s6cr`); a log of an older build whose door line was typed
  (no record: the stop; case `o2`); a log of an older build that closed a tab that was not
  in front (its `destroy` line closes nothing at the replay: the stop, where the replay
  went on with one tab more; case `o4`).

### Join (repair pass)

- The trunk holds four commits after `b3b65d4f5` (`git show <commit> --stat`, read):
  `800f6fc11` (`src/scheduler.c`: one hunk in `xschem_cmds_b()`; `src/xschem.tcl`:
  `xschem_recover_backup`, `backup_offer_box_front`, `backup_offer_launch_note`,
  `autosave_failed_words`, `autosave_failed_say`; one suite in both lists), `2ee8ae122`
  (two suites in both lists; the bank), `93a61d990` (one suite in both lists; the bank),
  `09b2e4e16` (`src/xschem.tcl`: `form_up_say`, `property_form_up`, `ask_save_kbd_in_text`,
  `schpin::apply`, `tab_run_close_again`, `quit_xschem`; a line of `run_regression.tcl`).
  None of their hunks is in a proc or a branch this part touches.
- **A merged `src/scheduler.c` must keep**: `replay_line_held(kind, own)` and its one call in
  the `netlist` branch with the scan for `-noalert`; `replay_close_stop()` and its call
  behind `new_schematic()` in the `new_schematic` branch (with `close_why` read before the
  call); `tcleval(xctx->currsch > 0 ? "catch {tab_line_log 1}" : "catch {tab_line_log}");`
  before `swap_tabs()` in the tabbed arm of the `exit` branch (the arm of separate windows
  keeps its older `tcleval("catch {tab_line_log}");`); the
  `door_typed_given_up` call in the `load_new_window` branch (its `log_action("# declined:
  xschem load_new_window");` line stays word for word: a tip's proof reads it);
  `tab_door_made()` between `replay_close_stop()` and `replay_tab_why()`.
- **A merged `src/xinit.c`**: `tcleval(xctx->currsch > 0 ? "catch {tab_line_log 1}" :
  "catch {tab_line_log}");` before the `destroy` line of `destroy_tab()`. **`src/actions.c`**: `door_cancel_log()` and its two calls.
- **A merged `src/xschem.tcl` must keep**: the engine's three arguments (`replay_action_log
  {file {src {}} {bytes {}}}`) and its stack entries `{file-id bytes}`; the door's three
  arguments; `replay_editor_held {kind}` with ONE argument at its three callers
  (`simulate`, `simulate_from_button`, `opaw::key` in `src/opa_window.tcl`);
  `replay_action_log_asks` with its `replay_door_tclcmd 1` line; `tab_ctx_cmd` without its
  `tab_line_log` before the close; the two calls of `ase::ui::replay_unsaved_sessions`
  (`/usr/bin/grep -c` says 2).
- **A merged `tests/run_regression.tcl`** keeps every line of both sides; this pass adds
  one: `headless/test_replay_holds_editor_simulate_and_netlist_2298` in `hcases`.
- **Item I** (`git -C /home/analog/g14i diff -- src/callback.c`): its three hunks are in
  `waves_put_x()` and `waves_callback()`; this part's one hunk is in `handle_key_press()`
  (the save key's log site). They do not meet.

### Build

`make -C src` behind the guard, serial, twice (`r2/make1.log`: `actions.c`, `scheduler.c`
failed on a function my edit had cut, `tab_door_made()`, restored from HEAD's text;
`r2/make2.log`: rc 0). Warnings: one, `actions.c:659 assignment discards 'const'
qualifier`, a line this part does not touch (it is there on HEAD); none in `scheduler.c`
or `xinit.c`.

### The second fixes (found by the first whole run of this pass, on `--logdir`)

The first whole run on the three arms (`chain2.log`, 12:48:41 to 13:10:48) was red on the
session-log arm in rows that read a close's lines or a typed door's line word for word:

- suite 2232 `C1`, `C2` (a block's tab closed one level down): the tab's line carried the
  block's sheet, and the replay STOPPED at it, because the close had written its way up
  before the line. A fault of the cure's first form. Cured: below its top level the tab's
  line names the place alone (`tab_line_log 1`; card 15). The row's replay half
  (`{1 0 0 0 1}`: the replay's answer, no stop, the session's end) is as it was.
- suite 2232 `S1` to `S4`, suite 2231 `S9`, suite 2171 `Q6`: the tab's line now stands
  before the close's with tabs too. Rows turned (card 16).
- suite 2171 `R1`: the door typed alone writes its line with the record. Row turned.
- suite 2240 `H1`, `H2` (a typed line of several commands with the door, answered No): my
  comment of a door that did not begin stood beside issue 2240's own comment of the whole
  line. Taken out of the No road (card 6). The rows are as they were.

### Runs

Every run is `sh /home/analog/gbs15/R14/C/r2/run.sh <name> <arm> <suites>` (the guard, then
`run_suites.sh` under `timeout`, `AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t14/c`); one
line a run in `runs/runs.log`, the output in `runs/<name>.txt`. Counts are suites.

**Before the second fixes** (`chain1.log` 12:39:41 to 12:45:07, `chain2.log`):

| run | suites | `--nogui` | display | `--logdir` |
|---|---|---|---|---|
| the part's 8, the turned and added ones (2169, 2240, 2195, 2258, ASE-L's two of 2257, 2194): `f_mine_*` | 15 | 15 PASS | 15 PASS | 14 PASS; suite 2240 FAILED (`H1`, `H2`) |
| the family: `f_fam_*` | 12 | 12 PASS | 12 PASS | 10 PASS; suites 2232, 2231 FAILED (above) |
| the fences (`test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626`, `test_snprintf_fmt_1608`, `test_selflog_grep_guard`, `test_suite_watchdog_1403`, `test_startup_quiz`): `f_fen_*` | 7 | 7 PASS | 7 PASS | 7 PASS |
| the 49 neighbours: `f_nb_*`, `c1_nb_gui` | 49 | 43 PASS, 5 self-skips, `test_palette` NORESULT | 46 PASS; `test_startup_quiz` FAILED (two tips' proofs, turned since); `test_palette`; `test_close_quit_say_form_up_2265` row `C7-2265` | 46 PASS; suite 2171 FAILED (`Q6`, `R1`); `test_palette`; `test_close_quit_say_form_up_2265` row `C7-2265` |

`test_palette` (a probe with no banner) and row `C7-2265` (red in the long list, green
alone, red the same with HEAD's `src/xschem.tcl`) are part 2's two standing names.

**On the copy as it is handed back** (`chain3.log`, from 14:39:10, after the rebuild
`make3.log`: `scheduler.o`, `xinit.o`, rc 0, no warning; the last change to a source file
was made before it, at 13:35:02, in the bank of tips):

| run | suites | `--nogui` | display | `--logdir` |
|---|---|---|---|---|
| the part's 8, the turned and added ones (2169, 2240, 2195, 2258, 2171, ASE-L's two of 2257, 2194): `h_mine_*` | 16 | 16 PASS | 16 PASS | 16 PASS |
| the family (2232, 2231, 2192, 2233, 2234, 2228, 2168, 2229, 2252 to 2255): `h_fam_*` | 12 | 12 PASS | 12 PASS | 12 PASS |
| the fences: `h_fen_*` | 7 | 7 PASS | 7 PASS | 7 PASS |
| the 49 neighbours: `h_nb_*` | 49 | (not run again; before the second fixes: 43 PASS, 5 self-skips, `test_palette`) | 47 PASS; `test_palette` NORESULT; `test_close_quit_say_form_up_2265` row `C7-2265` | 47 PASS; the same two |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14c`: terminators 2 (want 2);
`hcases` 561 entries, `dcases` 550, no duplicate; quiz complete, 586 questions; stray
entries 0. `git diff --check`: clean. `git status --short`: 43 lines (37 at the pass's
start; the six more are older suites turned: 2171, 2229, 2231, 2232, 2233, 2254).
`/usr/bin/grep -c 'ase::ui::replay_unsaved_sessions' src/xschem.tcl`: 2.

The look card's part B was typed again in the user's form at both sizes after the rebuild
(`r2/uf3/`; the card's `## Rehearsed` says what was and was not driven: the chooser's own
list was stood in for).

### About my own runs (this pass)

- Clock, by `date`: begun 12:06:29. The guard let every start through at once until 13:11;
  then `/home/analog/gbs15/R14/HOLD` stood and the rebuild waited 5280 s (13:11:05 to
  14:38:59, `guard_waits.txt`); later waits of the guard for the load: 60 s and 180 s.
  The runs ended at 15:16:56. Work outside the HOLD's wait: 12:06:29 to 13:11:05 and
  14:38:59 to the hand-back, with the papers written during the wait.
- One process tree at a time; nothing on the user's screen (`AUDIT_DISPLAY=private`); no
  `kill`; nothing written outside `/home/analog/g14c`, `/home/analog/gbs15/R14/C/` and
  `/home/analog/t14/c`. No tool call was refused.
- One slip: `scheduler.c` did not compile at the first build (my edit had cut
  `tab_door_made()` with the lines around `replay_line_held()`); restored from HEAD's text
  before any run.
- Not done: the neighbours' list on `--nogui` after the second fixes (run before them: 43
  PASS, 5 self-skips, `test_palette`); a rehearsal of the look card's part A in this pass;
  the time of the checksum on a real log of megabytes inside xschem.

## Second repair pass

The closing read of the repair pass (`/home/analog/gbs15/driver/verify14_C5.md`) and the
rulings on it (`/home/analog/gbs15/R14/rulings14_C6.md`: nine things to do, five left as they
are). Built in the same copy on `b3b65d4f5`, nothing committed. Probes, logs and runs of
this pass: `/home/analog/gbs15/R14/C/r3/` (the reader's probes copied there with their paths
turned; `logs/red_*.out` before any change, `logs/g*_*.out` after).

### By ruling: what is built, where, and the case red without it

| ruling | built | where | red on the copy as it stood | green |
|---|---|---|---|---|
| 2 (F2) the older command typed writes the door's line with the record | yes | `replay_action_log` (typed by hand at its level 1, outside a replay: the record before `source`, `replay_door_typed_line 1 $file $rec_ replay_action_log` after; `replay_dialog_file`, `replay_dialog_press`, `replay_dialog_rec` set for the run, so `replay_quit_line_under_way` hands the door's line); `replay_door_typed_line` takes the typed command's name | `s9`: the log held `replay_action_log l0.log`; `s9o`: 3 wires, `tb.sch` 161 bytes for 119 (`logs/red_rB_s9e.out`) | `s9`: `replay_action_log_run l0.log 24 628e0670`; `s9r`: the session's 2 wires; `s9o`: the stop, 0 wires, `tb.sch` 119 bytes (`logs/g2_rB_s9e.out`); rows `R2294-O1`, `O2`, `O4`, `O5` |
| 1 (F1) the tab's line before the way up | yes | `tab_line_way_up` (new) called by `hierarchy_close` before its walk and by `carried_levels_release()` and `carried_levels_release_wide()` (`src/save.c`) before their first line; `tab_line_log` writes no second line for that tab where the engine calls it; the flag is let go at the end of the `exit` branch (`src/scheduler.c`) and where `hierarchy_close` answers 0 | `k7r`, `k8r`: 3 places for 2, the stop at the tab's line, in `k8r` the wire of the other tab's block dropped (`logs/red_rA2_k78.out`) | `k7r`, `k8r`: the session's places, levels, sheets, wires and the bytes of every file (`logs/g1_rA2_k78.out`); rows `R2292-W1`, `W2` |
| 3 (F5) the copy of a log's first bytes | form (b) | `replay_log_prefix` (`{WRONLY CREAT EXCL}`, 0600, the next name on a refusal); `replay_log_copies_remove`, called by the `exit` that `replay_quit_arm` puts in place | `e4`, `e5`, `e6`: one `replay_<pid>_1.log` left (`logs/g3_rB_s9e.out`, run before this ruling was built) | 0 left (`logs/g6_rB_s9e.out`); rows `R2294-C1` to `C3` |
| 4 (F7) the words of a line with no record | yes | `replay_action_log_run` (the stop's sentence, and the sentence by hand) | `s6cr`: `that file is not the log the session replayed (the line holds no record ...)` (`logs/g3_rB_s9e.out`) | `it cannot be told whether that file is the log the session replayed (the line holds no record of that log's bytes)` (`logs/g6_rB_s9e.out`); row `R2294-E2` |
| 5 (F8) the end sentence with no display | yes, one place | `replay_runs_door_ended` | `qS_nogui`: the two lines' sentences on stderr, no end sentence before the script's own mark (`logs/g5_qS_nogui.err`, run before this ruling was built) | the end sentence stands before the mark (`logs/g6_qS_nogui.err`); row `R2298-B1` ends without `update` |
| 6 (F11) the tab's line not written twice in a row | NOT built | - | `m1`, `n1` as they were (the line twice) | - |
| 7 (F9) the look card | yes | `/home/analog/gbs15/R14/C/p2/C2_look.md`, steps 9 and 10, `## Rehearsed` | - | rehearsed at 1366x768 (below) |
| 8 (F10) the papers | yes | issues 2292, 2294, 2296, 2298; this receipt (the Join of the repair pass, the table of part 2, "What changed that nobody asked for", every card of the repair pass) | - | - |
| 9 (F6) | the Limit line | issue 2294 | - | - |

Ruling 6 is not the one comparison at the writer. `tab_line_log` cannot know the last line
the log holds: the engine keeps none (`log_action()`, `log_action_noecho()`, the output
lines, `src/util.c`, write and forget), so it would be a new record at every writer of
the engine and a new sub-command to read it. Left; the line twice in a row is harmless at
a replay. A Limit line of issue 2292 says it.

Neither bound was reached, and the guard never made a run wait. Ruling 2: first change
17:26, its three suites green on the three arms at 17:31:53, the family and mine with the
session log at 17:38:53 (12 minutes). Ruling 1: begun at 17:31, built 17:39:14, mine and
the family green on the display at 17:49:19 and, the two turned rows of suite 2232 with
them, with the session log at 17:51:14 (20 minutes); the wider list of suites that hold a
close's line at 18:13:07 (42 minutes).

### Rows turned: the old claim against the new one

| suite, row | old claim | new claim | by |
|---|---|---|---|
| 2233 `W3` | the older command typed, the session ends inside the file: the log holds the typed line `replay_action_log wire.log` | it holds the door's line `replay_action_log_run wire.log <bytes> <checksum>` | ruling 2 |
| 2229 `L1` | typed, Cancel at the quit line: the log holds the typed line as a live line | the live line is the door's, with the file and its record; the replay of that part of the log asks again, as before | ruling 2 |
| 2232 `C1`, `C2` | the close's lines: `xschem backup carried_release above`, `xschem go_back 0`, the tab's line, the `destroy` line | the tab's line, `xschem backup carried_release above`, `xschem go_back 0`, the `destroy` line; the replay half is the same | ruling 1 |
| 2294 `E2` | a door's line with no record stops with `that file is not the log the session replayed (...)` | it stops with `it cannot be told whether that file is the log the session replayed (...)` | ruling 4 |
| 2298 `B1` | the batch script calls `update` before it ends; stderr holds the two sentences and the end sentence | the script ends with no `update`; the same three on stderr | ruling 5 |
| 2195 `U1` | after the outer door the count is still open and the call made by the row says it (1) | with a display the same; with no display it was said when the door came back and the row's call finds it closed (0) | ruling 5 |

The reader's case `k3` (a tab one level down closed by the tab menu, `qA_tabs.tcl`) turned
the same way as `C1`: the tab's line now stands before `xschem go_back 0`; its replay ends
as before. Every other case of `qA_tabs.tcl` and `qA2_tabs.tcl` (`m1` to `m6`, `k1`, `k2`,
`k4` to `k6`, `k9`, `k10`, `w1` to `w3`) and the first reader's `a1r`, `a3r`, `a5r` read
the same as before the pass (`logs/n_was_*.txt` against `logs/n_now_*.txt`, the paths and
numbers of a run taken out).

New rows: `R2294-O1`, `O2`, `O4`, `O5` (ruling 2), `R2294-C1` to `C3` (ruling 3),
`R2292-W1`, `W2` (ruling 1). A new tip: `typed-replay-command-writes-door-line`.

### Cards (second repair pass): what the rulings do not spell out

1. **Ruling 3: form (b), a copy that is never written through a name that is there.**
   Asked: (a) no copy if the engine needs no file, else (b). Chosen: (b). Why: the engine
   needs a file. The quit line's question (`replay_quit_of_file`), the test of a line of a
   file the door runs (`replay_action_log_asks`) and the stop's sentence read Tcl's own
   frame of the command under way and ask for a frame of `source` with its file and line;
   the test of a line typed by hand compares `info script`. Carried out from memory none
   of the three holds. Other: (a) with those three places taught a second kind of frame.
   Way back: `replay_log_prefix`.
2. **Ruling 3: the copies are removed by the `exit` that the door's arm puts in place**
   (`replay_quit_arm`), right before the real `exit` is called, not in the engine's C
   branch. Why: every end inside a replay passes there (`xschem exit closewindow force`
   ends with Tcl's `exit`; `exit` as a line of the file), and a copy exists only while a
   door is armed. Other: the `exit` branch of the dispatcher, which a plain `exit` line
   does not pass. Way back: the one line of that proc. Not covered: a process that is
   stopped from outside.
3. **Ruling 2: a file that cannot be read stays as it was.** The older command typed for a
   file that is not there or cannot be read raises as before, and the Command window
   writes the comment of a line that failed. Other: the comment of a door given up
   (`# declined: replay_action_log`). Way back: the test `$rec_ eq {}` of
   `replay_action_log`.
4. **Ruling 2: the door's line is written whatever way the file's lines ended** (to the
   end, a line that failed, a quit line answered Cancel), once they began. Where a line
   of the file failed the log held `# failed: replay_action_log <file>` and now holds the
   door's line, so the log given again carries out the lines before the failing one as
   the session did, and stops inside that file the same way. It is what the door's own
   command typed does. Other: keep the comment where a line failed. Way back: the place
   of the call of `replay_door_typed_line` in `replay_action_log`.
5. **Ruling 2: the older command inside `if`, `catch` or a proc stays as typed** (the
   place of the command in the typed line is not certain: `door_is_whole_line`), and is
   then a `replay_action_log <file>` line of a kept log: carried out with no record. The
   door's own command in the same place stops the replay (it asks a record). Other: the
   older command asks a record inside a replay too, which stops every kept log that holds
   one. A Limit line of issue 2294. Way back: none needed.
6. **Ruling 1: with tabs only.** With separate windows the way up is written as it was
   and no window's line before it (the finding on separate windows is left as it is by the
   rulings, with its card and its note for the next batch). Other: the same line for a
   window. Way back: the test of `tabbed_interface` in `tab_line_way_up`.
7. **Ruling 1: how the second line is kept out.** `tab_line_way_up` notes the tab whose
   line it wrote; `tab_line_log` writes none for that tab where the engine calls it with
   no proc around it (the close's two writers call it so; a click on a tab, a Quit and the
   doors call it from a proc and always write). The note is let go by the next call of
   `tab_line_log`, where `hierarchy_close` answers 0, and at the end of the `exit` branch.
   Other: a second line (harmless at a replay; the ruling asks for none). Way back:
   `tab_line_way_up_of`.
8. **Ruling 5: with no display the end sentence stands BEFORE the door's own outcome
   line** (`# replayed action log {...}`), where a display has it after. Why: the one
   place every way out of the door passes is before the outcome is said. Other: say it
   after the outcome at each of the door's returns and in the engine's typed road (more
   than one place: then the ruling asks for a Limit line instead). Way back: the one line
   of `replay_runs_door_ended`.
9. **Ruling 6 is not built** (above). Other: a record of the last line in the engine's
   writers. Way back: none needed.
10. **A tip for ruling 2** (`typed-replay-command-writes-door-line`), none for the others:
    they change no sentence or gesture a designer learns, the words of ruling 4 apart,
    which no tip quoted.
11. **The family run of ruling 1 is wider than the receipt's twelve**: every suite that
    holds a close's or a way up's line and reads a session log (a grep over
    `tests/headless/`: 38 suites beyond my lists, named in
    `/home/analog/gbs15/R14/C/r3/list_close.txt`), on the display and with the session
    log. Other: the receipt's twelve alone. Two more names the grep caught were taken out:
    `test_action_log_libmgr` (not registered; it asks for an environment variable of its
    own and ends at once without it) and `test_wave_viewer` (below).

### Limits written in this pass

- Issue 2294: a `replay_action_log <file>` line that a kept log already holds is carried
  out with no record (a log written before 2026-12-14, a line by hand, the older command
  typed inside `if`, `catch` or a proc); the session's own log given to the door again
  doubles what it carries out at each turn and always ends; what brings the sheet into a
  window that was not in front (the key `f`, a wheel notch).
- Issue 2292: the tab's line stands twice in a row where another door wrote it right
  before the close (ruling 6, not built).
- Issue 2232: with separate windows the lines after a close land in the window the replay
  has in front, and a save there writes that window's file (the reader's measurement).

### For the driver: a card for the user and a note for the next batch

- Separate windows (the reader's F3 and card 14): no line says which window is in front
  after a click or after a close, so a replay carries out the lines after it in the window
  it has in front, a save there writes that window's file, and a window that was not in
  front keeps a stale picture until `f` or a wheel notch. The item for the next batch:
  with separate windows, a window's line at every change of the window in front, as tabs
  have it. Nothing of it is built here.
- The folders `/tmp/xschem_emergencysave_*`: nobody removes any; not looked at here.

### What changed that nobody asked for (this pass)

- The older command typed where a line of its file FAILS: the log held the comment
  `# failed: replay_action_log <file>` and now holds the door's line (card 4).
- With no display the end sentence of a replay is said before `# replayed action log`
  (card 8), and a script that asks `replay_runs_say` after the door finds the count closed
  (suite 2195 row `U1`).
- A close of a tab below its top level writes its tab's line once more than before where
  a click on that tab was the line before the close's way up (the click's line carries the
  sheet, the close's the place alone): two lines for one tab, harmless at a replay.

### Join (second repair pass)

- **`src/save.c`** (new to this item): `tcleval("catch {tab_line_way_up}");` before
  `log_action("xschem backup carried_release above");` in `carried_levels_release()` and
  in `carried_levels_release_wide()`.
- **`src/scheduler.c`**: `tcleval("catch {set ::tab_line_way_up_of {}}");` after
  `close_names_own_sheets(0);` at the end of the `exit` branch. **`src/xinit.c`**: a
  comment only.
- **`src/xschem.tcl` must keep**: `tab_line_way_up` and the first lines of `tab_line_log`;
  the call in `hierarchy_close` and its `ok_`; `replay_door_typed_line {began path rec
  {cmd replay_action_log_run}}`; the block of `hand_` in `replay_action_log` on both
  sides of its `source`; `replay_log_copies_remove` and its call in the `exit` of
  `replay_quit_arm`; `left_` in `replay_runs_door_ended`.
- `tests/run_regression.tcl`: no line added in this pass.

### Runs (second repair pass)

Every run is `sh /home/analog/gbs15/R14/C/r3/run.sh <name> <arm> <suites>` (the guard, then
`run_suites.sh` under `timeout`, `AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t14/c`); one
line a run in `runs/runs.log`, the output in `runs/<name>.txt`. Counts are suites.

**On the copy as it is handed back** (`logs/chainD.log`, 18:13:14 to 18:43:58; built
17:39:14, `make1.log`: `save.o`, `scheduler.o`, `xinit.o`, rc 0, no warning; the last
change to a source file 17:53:16, `src/xschem.tcl`; to a suite 17:52:26):

| run | suites | `--nogui` | display | `--logdir` |
|---|---|---|---|---|
| the part's 8 and the added or turned ones (2169, 2240, 2195, 2258, 2171, ASE-L's two of 2257, 2194): `z_mine_*` | 16 | 16 PASS | 16 PASS | 16 PASS |
| the family (2232, 2231, 2192, 2233, 2234, 2228, 2168, 2229, 2252 to 2255): `z_fam_*` | 12 | 12 PASS | 12 PASS | 12 PASS |
| the fences (`test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626`, `test_snprintf_fmt_1608`, `test_selflog_grep_guard`, `test_suite_watchdog_1403`, `test_startup_quiz`, `test_no_untitled_litter`): `z_fen_*` | 8 | 8 PASS | 8 PASS | 8 PASS |
| 38 more suites that hold a close's or a way up's line (card 11): `r1c_gui` (18:07 to 18:13), `z_close_logdir` | 38 | - | 37 PASS; `test_rdw_window_1245` row `K13b` | 37 PASS; the same row |
| the 49 neighbours of the first repair pass: `z_nb_gui` | 49 | - | 47 PASS; `test_palette` NORESULT; `test_close_quit_say_form_up_2265` row `C7-2265` | not run in this pass |

Not PASS, by name:

- `test_rdw_window_1245` row `K13b`, on both arms it ran on: the base's red; the trunk's
  commit `09b2e4e16` turns that row ("a control of row K13b no longer follows the zoom").
- `test_palette` and row `C7-2265`: part 2's two standing names, as before.
- `test_wave_viewer` (my grep caught it; it reads no close's line): in the list of 40 on
  `--logdir` it met my 600 s bound once (`r1c_logdir`, 17:59 to 18:07). Alone it passes:
  on the display in 33 s (`z_wv_gui`) and with the session log, started by hand through
  `gated_xschem.sh` with its output kept, in 33 s (`z_wv_logdir_raw.txt`), and behind the
  suite that stands before it in the list (`z_wv_pair_logdir`, both PASS). The list of 40
  given again with the session log (`z_close40_logdir`, 18:45 on, a bound of 300 s a
  suite): it stood again. While it stood, the windows of that run's own display were
  listed (`xwininfo`, 18:53): a dialog `Merge file` was up beside the suite's two
  `Waveforms` windows and nobody answers it. So one of the suites before it in that list
  leaves something (the pointer's or the keyboard's place) by which a key of that suite
  reaches the schematic window; which suite, and whether the base does the same, was not
  found in this pass's time. A finding for the driver (F1, at the end); nothing of it was
  changed.

Before the copy stood still: ruling 2 alone (`r2a_gui`, `r2c_*`, `r2d_logdir`: 31 PASS with
the session log once rows `W3` and `L1` were turned); rulings 1 and 2 (`r1a_logdir` 27 of
28, rows `C1` and `C2` of suite 2232 not yet turned; `r1a_gui` 28 PASS; `r1c_logdir`, the
list of 40: 37 PASS, `test_action_log_libmgr` NORESULT, row `K13b`, `test_wave_viewer`);
with rulings 3 to 5 (`r3a_logdir`: suite 2294 row `Z`, my new row `C3` left its own link in
its folder: the row's child removes it now; `r3a_nogui`: suite 2195 rows `U1`, `U2`, where
the door asked about the run lines' work twice: asked once now, and `U1` turned).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14c`: terminators 2 (want 2);
`hcases` 561 entries, `dcases` 550, no duplicate; quiz complete, 587 questions; stray
entries 0. `git diff --check`: clean. `make -q -C src`: 0. `git status --short`: 44 lines
(43 at the pass's start; the one more is `src/save.c`). `/usr/bin/grep -c
'ase::ui::replay_unsaved_sessions' src/xschem.tcl`: 2.

The look card's steps 7 to 10 in the user's form at 1366x768
(`/home/analog/gbs15/R14/C/r3/uf4/`): the lines as the card writes them; what the pane
shows after steps 9 and 10 is in the card's `## Rehearsed`.

### About my own runs (second repair pass)

- Every build, probe, suite and rehearsal went through the guard with
  `TMPDIR=/home/analog/t14/c`; the guard made none wait (1 s in all). The two checkers
  (`issue_stamp.tcl`, `check_lists.tcl`) were started plainly: they start no xschem.
- One chain was started a moment before its own edit script had applied (an assert of the
  script failed on a comment's first character): its first two probes ran on the copy with
  rulings 1 and 2 alone, and are kept as the red of rulings 3 to 5 (`logs/g3_rB_s9e.out`,
  `logs/g5_qS_nogui.err`).
- While `r1c_logdir` ran, two lines of `src/xschem.tcl` were changed (the run lines' work
  asked once; a `catch` around the read of `tab_line_way_up_of`): that list was run again
  with the session log on the copy as it stands (`z_close_logdir`).
- The first rehearsal of the look card counted each step's first line one line too low
  (`uf4/logs/b_1366x768.txt`); run again (`c_1366x768`).
- Issue files and this receipt were still written while the last chain ran; the stamp
  checker was run after the last of those edits (18:20), and the fence `test_issue_stamp`
  ran with the session log after it.
- The list of the close readers was shortened by two names before the chain's next step
  read it (`list_close.first.txt` is the list as the grep gave it), and the chain's last
  step was rewritten before it was reached, so that no run had to be stopped.
- The windows of one run's own private display were listed once (`xwininfo` with that
  run's own authority file under my `TMPDIR`): a look, nothing sent to it.
- Nothing was stopped by hand, nothing under `/tmp` was removed, no file was deleted by
  me in this pass, nothing is left running.
- Not done: the 49 neighbours with the session log and without a display; the base's
  build beside mine for row `K13b` (read from the trunk's commit instead).

### Findings (second repair pass)

#### F1 LOW, cause half found, not shown to be this item's: `test_wave_viewer` stands in a long list with the session log

`run_suites.sh --logdir` over the 40 suites of `list_close.first.txt`: `test_wave_viewer`
(the 34th) ran into the bound twice of two (600 s, 300 s), with a `Merge file` dialog up on
the run's display. Alone it passes in 33 s on the display, with the session log, and
behind the 33rd suite. It is registered for the display arm alone
(`tests/run_regression.tcl`), so the whole regression does not run it with a session log.
Not run: the same list on the base's build; the list cut in halves to find the suite that
sets it off.

### Time (second repair pass)

17:21:41 to 18:57 by `date`: 96 minutes of the 110; the guard's waits were 1 s in all.

## Third repair pass

Asked by `/home/analog/gbs15/R14/prompts/Cr4.md` on the short closing read
(`/home/analog/gbs15/driver/verify14_C6.md`) and the rulings
`/home/analog/gbs15/R14/rulings14_C8.md` (four points). Same copy, nothing committed.
The probes are copies of the closing read's (`/home/analog/gbs15/R14/C/r4/rE_yes.tcl`,
`rA_wayup.tcl`, `rD_last.tcl`, with `lib.tcl`; only the folder they write to is turned to
`/home/analog/gbs15/R14/C/r4/run`) and one of my own, `rS_save.tcl`. Their outputs are in
`/home/analog/gbs15/R14/C/r4/logs/`: `red_*.out` on the copy as it stood at the start of
this pass, `g12_*.out` after points 1 and 2, `g3_*.out` after point 3.

### By ruling: what is built, where, and the case red without it

1. **The tab's line stands before the save of the close's own question.** `hierarchy_ask`
   calls `tab_line_way_up save` before `xschem save asked` where the action is a close;
   `hierarchy_close` calls `tab_line_way_up keep` before the walk, which writes nothing
   where the save has written this tab's line. No C moved.
   Red (`red_rE_yes.out`, case `k17`): the log's tail was the other tab's click, `xschem
   save`, `xschem new_schematic switch .x1.drw`, `xschem go_back 0`, the close's line; given
   again the replay wrote `blk2.sch` (140 bytes for 119) and left `blk.sch` at 158 where the
   session had written 179.
   Green (`g12_rE_yes.out`): `k17` the tail is the tab's line, `xschem save`, `xschem go_back
   0`, the close's line, and no second tab's line; session and replay end alike and hold
   the same files (`blk.sch` 179, `blk2.sch` 119). `k18` (No) reads as it did; `k19` (the
   tab in front by a click) writes the tab's line before the save too; in both, session
   and replay end alike and hold the same files.
   The other cases of `rA_wayup.tcl` (`k11` to `k16`, `w4`, `b1`, the older logs) read
   line for line as before this pass (`logs/n_red_rA.txt` against `logs/n_g12_rA.txt`: the
   only differences are `g1`, below, and a byte count in `b1` that follows the name of the
   run's folder).
   Rows: `R2292-Y1`, `Y2` (the `k17` session; the fixture's files after the replay against
   the session's, byte for byte), `Y3`, `Y4` (Yes for the block, Cancel for the bench above:
   the tab's line and the save's stay in the log, the replay as the session), `K8`, `K9`
   (the one tab answered Yes).
   **File > `Close schematic` and the tab menu's `Close tab` "answered Yes": not built,
   because there is nothing to build.** These two doors ask the engine's box (`OK`,
   `Cancel`; issue 2050's, not touched), which saves nothing: no save's line is written, so
   none can stand before the tab's. Their rows of the tab's line before the close's line
   hold as they are (`R2292-A1` to `A6`, `C3`, `C4`).
2. **The note is let go on every way out of `hierarchy_close`.** `::tab_line_way_up_of` is
   emptied at the start, where `hierarchy_ask` raises or is cancelled, and where
   `hierarchy_carry` raises or answers 0; an error is passed on with its options
   (`return -options`). It stays only where the walk went through and the close follows.
   Red (`red_rA_wayup.out`, case `g1`): after a walk that raised, the next close of that tab
   by File > `Close schematic` wrote no tab's line; the replay STOPPED at the close's line.
   Green (`g12_rA_wayup.out`): the tab's line stands before the close's; the replay runs
   through and ends as the session. `g0` (no error) as before.
   Rows: `R2292-E1`, `E2`.
3. **Ctrl-w on the one tab writes the line File > `Close schematic` writes there.** Inside
   its bound (first change 19:48:28, green on the probes 19:50:21, on the suite 19:57:01).
   `close_one_tab`, called by `close_schematic_window` after its early answers: on the one
   tab (`.drw`, no other tab or window) it takes the steps the key takes with several tabs,
   and after the clear writes `tab_close_line`'s line for the state right before it.
   Red (`red_rD_last.out`, `red_rA_wayup.out`): `z1`, `z3`, `k16` held no line of the clear;
   the replays ended on `tb.sch` or `tbb.sch` with the later wire, the sessions on the
   cleared sheet.
   Green (`g3_rD_last.out`, `g3_rA_wayup.out`): `z1` the log holds `xschem exit`; `z3` and
   `k16` the tab's line, `xschem go_back 0`, `xschem exit`; each replay ends on the cleared
   sheet with the later wire, as its session; `z2` (File > `Close schematic`) unchanged.
   With a save after it (`g3_rS_save.out`, a typed `xschem saveas` under a new name after
   the later wire): `z1s`, `z3s`, `z4n` (edited, answered No: `xschem exit force`), `z5y`
   (answered Yes), `z7y` (one level down, the block edited, answered Yes): session and
   replay hold the same files, byte for byte, and the replay writes none the session did
   not write. (`z6c` of that file answers with a word the question does not know; the
   Cancel is row `K7`.)
   Rows: `R2292-K1` to `K9`.
4. **Papers.** The Limit lines of issues 2232 and 2292 say that with separate windows the
   way up itself is carried out in the other window (case `w4`, measured again in
   `g3_rA_wayup.out`: unchanged by this pass). Issue 2292 gains the three paragraphs and
   its rows; this section.

### Rows: red before, green now; rows turned

Suite `test_tab_bar_doors_write_their_lines_2292`, with `src/xschem.tcl` as it stood at the
start of this pass (`/home/analog/gbs15/R14/C/r4/runs/s2292_red.txt`): `Y1`, `Y2`, `Y3`,
`Y4`, `E1`, `E2`, `K1` to `K6`, `K8`, `K9` FAIL; every older row and `K7` (a guard: a
Cancel writes no line of the key) pass. With this pass (`runs/s2292_b.txt`): ALL PASS.

No older row was turned. Every older row of my suites, of the family and of the suites
that hold a close's or a way up's line reads as it did (the runs below); the rows of this
pass are new.

### Cards (third repair pass): what the rulings do not spell out

1. **The save's tab line carries its sheet at the top level, the place alone below it**
   (`tab_line_way_up save`), as the close's own writer has it. Other: the place alone at
   every level. Way back: the `elseif {$how eq {save}}` arm of `tab_line_way_up`.
2. **On the one tab too a Yes writes the tab's line before the save** (`xschem
   new_schematic switch .drw tb.sch`, then `xschem save`). Harmless at a replay (rows `K8`,
   `K9`). Other: no tab's line where there is no other tab. Way back: a test of `xschem get
   ntabs` in that arm.
3. **With tabs only** (`tab_line_way_up` writes nothing with separate windows), as the way
   up's line of the pass before. Other: a window's line (left to the next batch with the
   separate windows). Way back: none needed.
4. **The note is also emptied at the start of `hierarchy_close`, and the error is passed on
   by `return -options`** (the same message, code and trace). Other: empty it only on the
   ways out. Way back: the first `set ::tab_line_way_up_of {}` of `hierarchy_close`.
5. **Point 3 is a proc of its own, and the key's three steps stand twice**: in
   `close_one_tab` for the one tab and in `close_schematic_window` for several. Why: the
   line `if {[close_without_a_word]} { xschem exit force ; return }` is read word for word
   by the proof of a tip of issue 2077, and nothing can run after its `xschem exit force`.
   Other: one sequence with that tip's proof changed; or the line written by the engine in
   the clear arm of the `exit` branch (C, and every caller of `xschem exit force` on one
   tab would write it). Way back: the call line in `close_schematic_window` and the proc.
6. **The key's line is `tab_close_line`'s**, so an edited sheet answered No is written
   `xschem exit force` (no box at a replay, the autosave file removed), as File > `Close
   schematic` answered OK is. Issue 2292's Open 1 asks that very choice for the menu's
   entries: answered `plain` there, `tab_close_line` changes and the key follows. Other:
   the bare `xschem exit` for the key whatever was answered.
7. **Where nothing was cleared the key writes no line**: a Cancel (as the key with several
   tabs), a window held by a walk, a sheet that was empty and unnamed already. File >
   `Close schematic` writes `# declined: xschem exit` for its Cancel and `xschem exit` on
   the empty sheet. Other: the same two lines for the key. Way back: the test `$was ne
   [close_schematic_entry_state]` in `close_one_tab`. A Limit line of issue 2292 says it.
8. **The place is told by the state, not by what the engine wrote** (`.drw` and no other tab
   or window before the close): the key's own lines of the same press (the tab's line, the
   way up, a save) stand before the clear, so "nothing was written" cannot be asked as
   `tab_ctx_cmd` asks it. It holds for one window with the tabs off too. Other: `xschem
   log_action -reset` right before the exit and `-emitted` after it.
9. **A tip**: `ctrl-w-on-the-one-tab-is-a-log-line`, topic `Closing a tab` (`What the session
   log holds` is full: row `A8` of `test_startup_quiz` went red on it and was run again).
10. **The rows that save put the fixture's files back** after each second xschem (the
    suite's second xschems share one fixture folder), and rows `Y3`, `Y4` turn the autosave
    on in their two second xschems: a block is entered from a bench with an unsaved edit
    only then (`unsaved-not-carried` else).
11. **The look card is not changed and was not rehearsed again**: no line it quotes is one
    this pass moves (its part A closes a tab with `Close tab` and no question; no step
    presses Ctrl-w on the one tab or answers Yes at a close).

### Limits written in this pass

Issue 2292: with separate windows the way up and the save of a close's question are
written with no line of the window, and the way up itself is carried out in the window the
replay has in front; Ctrl-w on the one tab over an empty unnamed sheet writes no line.
Issue 2232: a way up is such a line too (the same measurement).

### What changed that nobody asked for (this pass)

- The `skip:` line of suite 2292 named its rows as `P1` to `A7`; it names `P1` to `K9` now
  (rows `W1`, `W2` of the pass before were missing from it too).
- Nothing else.

### Join (third repair pass)

Files this pass changed, all of them changed by the part before: `src/xschem.tcl`
(`tab_line_way_up`, `hierarchy_ask`, `hierarchy_close`, the new `close_one_tab`, one call
line in `close_schematic_window`), `src/startup_quiz_bank.tcl` (one tip),
`tests/headless/test_tab_bar_doors_write_their_lines_2292.tcl` (generated from
`/home/analog/gbs15/R14/C/p2/rows/`), the issue files 2292 and 2232, this receipt. No C, no
new file, no list of `tests/run_regression.tcl`. Neighbours' procs are called, not changed
(`close_without_a_word`, `form_holds_question`, `door_press_declined`, `quit_save_window`).

### Runs (third repair pass)

All through `/home/analog/gbs15/R14/C/r4/run.sh` (the guard, `nice -n 15 ionice -c 3`,
`TMPDIR=/home/analog/t14/c`, `env -u DISPLAY AUDIT_DISPLAY=private`,
`tests/headless/run_suites.sh`), one after another (`r4/chain.sh`, 20:00:03 to 20:27:38).
Each run's verdict lines are in `/home/analog/gbs15/R14/C/r4/runs/<name>.txt`, one line a
run in `runs/runs.log`.

| list | the display | `--logdir` | `--nogui` |
|---|---|---|---|
| my 16 suites (`list_mine2.txt`) | 16 PASS (`c_mine_gui`, 20:01:37) | 16 PASS (`c_mine_logdir`, 20:12:06) | 16 PASS (`c_mine_nogui`, 20:18:28) |
| the family of 12 (`list_fam.txt`) | 12 PASS (20:02:07) | 12 PASS (20:13:11) | 12 PASS (20:18:35) |
| the 38 that hold a close's or a way up's line (`list_close.txt`) | 37 PASS, 1 FAIL (20:07:14) | 37 PASS, 1 FAIL (20:18:19) | 35 PASS, 3 self-skipped (20:19:16) |
| the eight fences (`list_fen.txt`) | 8 PASS (20:22:06) | 8 PASS (20:25:02) | 8 PASS (20:27:38) |

Not PASS, on the display and with the session log: `test_rdw_window_1245`, row `K13b`, the
one row, as in the pass before (the base's row; this item touches nothing it reads). The
three self-skips without a display: `test_cadence_window_hop_log` (no Tk),
`test_tab_way_up_shows_own_bench_2040`, `test_two_spellings_one_file_2041` (no X).

Suite 2292 alone on the display: `runs/s2292_b.txt`, ALL PASS (39 checks); with
`src/xschem.tcl` as at the start of this pass: `runs/s2292_red.txt`, 14 FAILED (25 passed).
`test_startup_quiz` alone after the tip: `runs/quiz_b.txt`, ALL PASS.

Point 3's bound: first change 19:48:28, so the half hour ended 20:18:28. My suites and the
family were green on the display at 20:02:07 and with the session log at 20:13:11; without
a display my suites at 20:18:28 and the family at 20:18:35, seven seconds past it (the two
runs stood behind the close readers in the chain; the rows of point 3 are the display's
and print their `skip:` line there). Kept in.

After the runs: `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14c`:
terminators 2, no duplicate in `hcases` or `dcases`, the quiz complete, stray entries 0;
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `make -q -C src`
answers 0 (no C moved in this pass; the binary is the pass before's); `git diff --check`
clean; `git status --short` has as many lines as at the start of this pass (no new file);
`/usr/bin/grep -c 'ase::ui::replay_unsaved_sessions' src/xschem.tcl` says 2.

### About my own runs (third repair pass)

The guard waited 1 s in all (`/home/analog/gbs15/R14/C/r4/guard_waits.txt`; no run's file
holds a sentence of the guard); no HOLD stood. One process tree at a time: the probes one
by one, then the chain. For the red of the new rows `src/xschem.tcl` was put back to its
state at the start of this pass for one run of suite 2292 (11 s, nothing else running) and
restored (`cmp` against the kept copy: equal). Row `A8` of `test_startup_quiz` went red
once on my tip's first topic (`runs/quiz_a.txt`). Nothing was killed, nothing is left
running, nothing under /tmp was removed. No tool call was refused.

### Time (third repair pass)

Start 19:38:35 by `date`; this section written at 20:28:21. Guard waits 1 s.

## Fourth, small pass

Asked by `/home/analog/gbs15/R14/prompts/Cr5.md` on the addendum to the closing read
(`/home/analog/gbs15/driver/verify14_C8.md`, its V1) and the ruling
`/home/analog/gbs15/R14/rulings14_C9.md` (one point to build, papers). On top of
`251645469`, nothing committed. Work folder `/home/analog/gbs15/R14/C/r5/`.

### What is built, where, and the case red without it

**Ctrl-w on the one tab writes its line also where a Waveform Viewer's window stands beside
it.** `one_tab_stands` (new, `src/xschem.tcl`): 1 where the main window's sheet is in
front, the engine has no other schematic to bring into it (`xschem get close_ends`), and
every other place of `xschem windows` is a viewer's window (`window_is_viewer`).
`close_one_tab` asks it in place of the count of tabs; the close's steps and the line are
as they were. No C moved.

Red on the text as it stood (`logs/red_rV.out`, my probe `rV.tcl`: the suite's kind of
second xschem, a saved state of the bench's cell made in the fixture's library, its
session, `wviewer::open`): the state reads `1 .drw tb.sch 0 0 0`; Ctrl-w (`v1`) clears the
sheet, the viewer's window stays, the log holds the later wire alone. Green
(`logs/g_rV.out`): the log holds `xschem exit`, then the wire.

### Siblings of the one cause, each measured

- **The tab menu's `Close tab` on the one tab: the same hole, cured the same way.** Red
  (`red_rV.out`, `v2`): the sheet cleared, no line. `tab_ctx_cmd`, arm `close`, tested
  `.drw` and the count of tabs; it asks `one_tab_stands` before its `xschem exit` now and
  keeps its test of what the engine wrote. Green (`g_rV.out`, `v2`): `xschem exit`.
- **File > `Close schematic`: no hole** (`v3`, red and green alike: `xschem exit`). Its
  rule asks only whether the engine wrote a line.
- **No other test of "the one tab" by the count in this part.** The other readers of
  `xschem get ntabs` in `src/xschem.tcl` are not such tests: `hi_descend_house_full` (issue
  1988: the places taken, where a viewer's window is a place), the answer of
  `close_schematic_entry`, and the comparison of the count before and after a close in
  `tab_ctx_cmd` (whether to bring the old tab in front again). `tab_line_way_up`,
  `tab_line_log` and `tab_close_line` read no count.

### Rows: red before, green now

Suite `test_tab_bar_doors_write_their_lines_2292`, new rows `R2292-V1` to `V10`: `V1`, `V2`
(nothing unsaved; given again), `V3`, `V4` (answered No: `xschem exit force`; given again),
`V5` (Cancel: no line), `V6`, `V7` (one level down: the tab's line, the way up, the clear's
line; given again), `V8` (a guard: a viewer's window and a second tab), `V9`, `V10` (the tab
menu's `Close tab`, nothing unsaved and answered OK). The session rows read the viewer's
window after the close against before it (it exists, it is a viewer's, its title).
With `src/xschem.tcl` as at the start of this pass (`runs/s2292_red.txt`): `V1`, `V2`, `V3`,
`V4`, `V6`, `V7`, `V9`, `V10` FAIL; `V5`, `V8` and every older row pass. With this pass
(`runs/s2292_c.txt`): ALL PASS.
(`runs/s2292_a.txt` and `s2292_b.txt` are the rows' first two runs: the product read as
wanted in both, and my expected text was wrong about the list of sheets, which holds the
viewer's place in this suite's second xschem.)

### Row turned: the old claim against the new one

`WA2194-R4` of `test_ase_run_entries_write_run_line_2194` (with the session log only; it
went red in this pass's first run of the part's suites, `runs/c_mine_logdir.txt`).
The row gives again, in a fresh xschem, the part of the suite's own log that row `L9`
made: the bench in the main window, its run under way, Ctrl-w, the box's `Stop it and
close`.
- Old claim: the part is the run's line and the stop's line, and both replays (the part,
  and the part without the stop's line) end on `bench.sch`. True only because the key
  wrote no line of its clear there: another place stood beside the one tab, and every
  such place was a viewer's window (the proc stood aside before this pass and takes the
  close now, so by its two tests it is so).
- New claim: the part's third line is `xschem exit`, and both replays end on the cleared
  sheet (`untitled.sch`), as the session did. The whole output with the part's lines:
  `logs/red_test_ase_run_entries_write_run_line_2194.out` (`say: WA2194-L9 ...`); after
  the turn `runs/c_2194_logdir.txt`: ALL PASS. Without the session log the row prints its
  `skip:` line, as before.

### Cards (fourth pass): what the ruling does not spell out

1. **The test asks the engine too.** The ruling names the walk of the other places with
   `window_is_viewer`; `one_tab_stands` asks that AND `xschem get close_ends`, the very
   condition of the arm of the `exit` branch that clears and writes no line (the engine's
   own mark of a viewer's place). Why: the Tcl side's record of viewers can hold a window
   that is gone; a place taken for a viewer's that is none would make the key write a
   second `xschem exit` after the engine's own. Where the two differ the proc stands
   aside, as before this pass. Other: the walk alone. Way back: the first line of
   `one_tab_stands`.
2. **One proc for both doors**, and `tab_ctx_cmd` keeps its test of what the engine wrote
   (`xschem log_action -emitted`). Other: the test written out in each.
3. **The rows' viewer is the product's own** (`library_new_view`, `ase::session_open`,
   `wviewer::open` in the suite's second xschem), not a stand-in; it leaves a folder `tb`
   in the suite's fixture, which is scratch. "With what it showed" is read as: the window
   exists, is a viewer's, and has the title it had; no pixel is read.
4. **A replay holds no viewer's window** (these rows open it by script, which writes no
   line), so the rows that give the log again compare the end with the viewer's place
   taken out of the session's.
5. **The tip and the Limit of the third pass are not changed**: no sentence of the tip
   `ctrl-w-on-the-one-tab-is-a-log-line` is untrue in this state (the quiz's proofs hold,
   run below), and the Limit about the key over an empty unnamed sheet stands as it is.

### Join (fourth pass)

`src/xschem.tcl` (`one_tab_stands`, the first test of `close_one_tab`, two lines of
`tab_ctx_cmd`'s arm `close`), `tests/headless/test_tab_bar_doors_write_their_lines_2292.tcl`
(generated from `/home/analog/gbs15/R14/C/p2/rows/`; its `skip:` line names `P1` to `V10`),
`tests/headless/test_ase_run_entries_write_run_line_2194.tcl` (row `R4` turned), issue 2292
(one paragraph, the rows), this receipt. No C, no new file, no list.

### Runs (fourth pass)

All through `/home/analog/gbs15/R14/C/r5/run.sh` (the guard, `nice -n 15 ionice -c 3`,
`TMPDIR=/home/analog/t14/c5`, `env -u DISPLAY AUDIT_DISPLAY=private`,
`tests/headless/run_suites.sh`), one after another; verdict lines in
`/home/analog/gbs15/R14/C/r5/runs/<name>.txt`, one line a run in `runs/runs.log`.

| list | the display | `--logdir` | `--nogui` |
|---|---|---|---|
| suite 2292 | ALL PASS, 49 checks (`s2292_c`, 21:40:09; in the 16 again at 21:42:12) | PASS (`c_2292_logdir`, 21:48:20) | PASS (`c_2292_quiz_nogui`, 21:48:32) |
| the part's 16 | 16 PASS (`c_mine_gui`, 21:42:12) | 15 PASS, 1 FAIL (`c_mine_logdir`, 21:47:05): row `WA2194-R4`, turned above; that suite again after the turn: ALL PASS, 39 checks (`c_2194_logdir`, 21:53:03) | not asked |
| the family of 12 | 12 PASS (21:42:32) | 12 PASS (21:48:08) | not asked |
| `test_startup_quiz` | not asked | not asked | PASS (21:48:32) |
| the 38 that hold a close's or a way up's line (not asked; run because a row outside suite 2292 had moved) | not run | 37 PASS, 1 FAIL (`c_close_logdir`, 21:58:18): `test_rdw_window_1245` row `K13b`, the base's, as before | not run |

The part's 16 were not run a second time as a whole with the session log after the turn
of `WA2194-R4`: the other fifteen passed in `c_mine_logdir` and nothing they read moved
after it (the turn is one row's text in suite 2194).

The bound: first change 21:37:35; suite 2292, the part's 16 and the family green on the
display at 21:42:32; with the session log the family at 21:48:08 and the last of the 16 at
21:53:03, inside the half hour from this pass's start (21:34:58). Kept in.

After the runs: `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14c`:
terminators 2, no duplicate in `hcases` or `dcases`, the quiz complete, stray entries 0;
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `git diff --check`
clean; `make -q -C src` answers 0 (no C moved).

### About my own runs (fourth pass)

The guard waited 0 s at every start (`/home/analog/gbs15/R14/C/r5/guard_waits.txt`; no
run's file holds a sentence of the guard); no HOLD stood. One process tree at a time. For
the red of the new rows `src/xschem.tcl` was put back to its state at the start of this
pass for one run of suite 2292 (11 s, nothing else running) and restored (`cmp` against
the kept copy: equal). Suite 2194 was run once by itself through `gated_xschem.sh` with a
session log under `/home/analog/t14/c5/l2194a` to keep its whole output (`runl.sh`).
Nothing was killed, nothing is left running, nothing under /tmp was removed. No tool call
was refused.

### Time (fourth pass)

Start 21:34:58 by `date`; this section written at 21:58:52. Guard waits 0 s.
