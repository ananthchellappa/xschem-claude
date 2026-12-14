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
