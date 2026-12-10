# R11-JOIN-JR: the run key, ASE-L's sentences, the campaign's window (the join J_RUN)

Join of items G (issues 2121 to 2125), F (2117 to 2120), J (2126 to 2129), E (2113 to 2116:
the keys `w` and Shift-L in `handle_key_press()`), K (2130 to 2133) and M (2134 to 2136) of
the eleventh round, in the copy `/home/analog/g11zr` (a linked worktree at `4c758e3d6`, the
merge copy's commit). Started 15:33:04 on 10 December 2026 (from `date`); 110 minutes given.
Scratch: `/home/analog/gbs15/R11/JR/` (probes `p_road.tcl`, `p_wait.tcl`; the runs' verdict
files `base.txt`, `base_logdir.txt`, `red1.txt` to `red4.txt`, `variant.txt`, `green1.txt`,
`final.txt`, `last.txt`; every run's own log in `logs/`).

## What met, and what was found

**Before any change** every suite of the six items was run once on the arms it is registered
for, and on the arm with the session log on: 31 suites on the display arm, 28 with no display
(`--nogui`), 31 with `--logdir`: every run PASS (`base.txt`, `base_logdir.txt`). Nothing of
the merge was at fault.

1. **The run key's late line and `u` on a thing in hand (G with F): ONE FAULT, REPAIRED.** The
   line of a press that started the run is written by the work the press left for the
   editor's idle moment (`ase::ui::run_key_logged`, called by `ase::ui::run_for_window`), with
   no `xschem log_action -reset` before it. A copy taken by Ctrl-v between the press and that
   work still waited for the line of its start (`hand_start_note()`, src/save.c) and took the
   run's line: `u` then wrote `xschem undo` where the session had only given the copy up, and
   the log given again took back the edit the session had kept. Item F's receipt named the
   row and the cure; both are built (row F2117-Z10, below).
   By a hand's own road the state was NOT reached: in the probe (`p_road.tcl`, step S9:
   Ctrl-c, the run key, Ctrl-v typed before the editor is idle) the copy was on the pointer
   after Ctrl-v and gone once the run's netlist was written, before any `u`. The cure is the
   fence of F's rule ("a line written by code is not the line of the start") for this writer.
2. **THE ROAD (G, J, E, F): nothing to change; five rows fence what stands** (R1 to R5 of
   `test_run_key_log_line_2125`, below).
3. **The Campaign Results window (K, M, J): nothing to change; one row fences what stands**
   (K2133-J1, below).
4. **The session window's own Netlist and Run in the session log: an older fault, NOT built,
   open card O1.** **A replay does not wait for a run it started: open card O2.**
5. **The run key inside the wait of a menu's pick** (the place the join J_TABS left to this
   one): measured (`p_wait.tcl`) and fenced (row R5). The key is refused there as on any busy
   editor; the pick's own line is lost, which is item D's finding F5 (older, one flag for the
   session), not new with the key and not changed.

## What was changed, by proc and function name

- **`ase::ui::run_key_logged`** (`src/ase_window.tcl`): ONE statement, `catch {xschem
  log_action -reset}`, before the statement that writes the live line (the arm of a press
  that started the run), under a comment. `-reset` (`xschem_cmds_l()`, src/scheduler.c)
  lowers the log's "already written" flag and calls `hand_start_event()`; the line written
  right after raises the flag again, so no wrapper that waits around this call reads another
  answer than before. The arm of a refused press is not touched: its text is a comment as a
  whole, which is never a start's line (`log_text_is_comment()`).
  Placed here and not at the head of `ase::ui::run_for_window`: there it would lower the flag
  of a wrapper inside whose command the work was called with no press (an empty queue writes
  no line), and that wrapper would write its own line a second time.
- No C was changed: nothing was built. No proc of items J, E, K or M was changed.
- No row of an item was turned or deleted.
- Papers: `doc/claude/TEST_LESSONS.md` (item K's two lessons in section 3, each with the rows
  that hold it; of the join: keys typed before the editor is idle, section 3; the deck count
  of a replay, section 1; a probe through `run_suites.sh` and a key sent while the Waveforms
  window is the current one, section 6). The issue files of 2117 (What it does now), 2125
  (What it does now; two Limits) and 2133 (What it does now): a paragraph each, no stamp and
  no Open list touched.

## The rows, and how each was seen red

| row | suite, arm | what it holds | red |
|---|---|---|---|
| **F2117-Z10** | `test_thing_in_hand_given_up_by_u_2117`, `--logdir` | Ctrl-v, the pointer not moved, the run key's late line written by its work's own writer, `u`: the comment, no `xschem undo`, the run's line in the log, the replay on the session's sheet | RED before the cure on the merged code: `{{1 1 0 1 0 0} 1}` for `{{1 1 1 0 1 0} 1}` (`red1.txt`); green after (36 checks) |
| **R1** | `test_run_key_log_line_2125`, `--logdir` | the key for a netlist of this level alone and Simulation > `Run`: the run fails, the sentence of a netlist of one level over the status bar; the run key on a busy editor: refused, the comment, the sentence still stands beside the red `Error`; the menu bar's `Netlist`: the sentence is down at once, the word still `Error` | fences what stands. RED on a copy of the Tcl with `ase::ui::netlist_written` answering 0 and the refused arm writing the live line (`variant.txt`): the press read `{1 0}` and the sentence stayed |
| **R2** | the same | Shift-L and a click (a line begun); the run key refused on a busy editor: the line is still begun; `w`: the line is given up; a wire by two clicks; a device copied, Ctrl-v, `u`: the copy given up, the wire kept, the comment of `u` and no `xschem undo` | fences what stands. RED on that copy (`{1 0}` for the refused press). Its first run was red by the row's own fault (with the fixture's settings the line is begun at the key, not at the click): the row now sets the user's form (`infix_interface` 0) for its length |
| **R3** | the same | the key taken (one live line, `Running`, no line over the bar); the key again: the comment, the Command window names the run; Simulation > `Netlist and Run` in the session window: refused, its sentence over the bar beside `Running`, no deck more; the run ends: the line down, `Ready`; the entry again: one deck, `Ready` | fences what stands. RED on that copy (`{1 0}`, the Command window's last line) |
| **R4** | the same | the log of the road from the first refused press to the line of the taken press, given to `replay_action_log_run` on the bench as it is on disk: the session's sheet again (the wire, nothing in hand), one deck, no refusal of a run under way said, no background error | fences what stands. RED on that copy (`{3 0}` live lines in the part, and 2 refusals of a run under way said during the replay, `variant2.txt`). The deck count alone did not go red there (one deck either way), which is why the row reads the refusals too |
| **R5** | the same | the run key typed while Tools > `Insert text` waits at its form: refused, the comment, no deck; the text on the pointer; `u`: the comment, no `xschem undo` | fences what stands. RED on a copy of the Tcl with the refused arm writing the live line (`variant2.txt`): `{1 0}` for the press in the wait |
| **K2133-J1** | `test_ase_campres_second_beside_first_2133`, display | two session windows on one run directory whose table holds the count 1; Netlist > `Recreate` from inside the block with the bench's autosave file read-only (the whole way-home sentence over the first window's status bar); Campaign Results in the first, then in the second given the first one's place: a step clear, whole in the room, the first not moved, EACH line reads the table's own line with the count behind it, the sentence stands, both `Close` in view; the way down by hand: the sentence down, both windows and both lines as they were; nothing raised | fences what stands. RED on that copy with K's one line, M's count and J's mark each taken out: `{0 1 1 0 0 1 1 1}` (not a step clear; neither line holds the count) and the way-home words still over the bar after the way down |

The copy of the Tcl for the red runs was `src/ase_window.tcl` with five statements changed for
two suite runs (`variant.txt`), and once more with one statement changed for one run
(`variant2.txt`, after the last green runs), each time put back from a kept copy: `cmp` with
the kept file answers nothing and `git diff --stat` shows the cure's eight lines alone.

The rows R1 to R5 give the fixture's bench a block and its session a stand-in simulator of
their own (it fails as a simulator does on a deck that calls a block it does not define, can
be held, notes its decks): the sentence of a netlist of one level is said only beside a run
that failed, and the fixture's own simulator never fails. Nothing of the fixture file is
changed, and the rows stand after the suite's own (L0 is the last before them).

## What the probes measured on the road (`JR/p_road.say`, `JR/p_wait.say`; the merged code)

- The key on a busy editor: the sentence `ase: the editor is busy; Netlist and Run was not
  started. Press the key again.`, the comment `# refused: ase::ui::run_for_current`, no deck;
  the one-level sentence stays over the bar (true of the file), the word stays `Error`.
- The menu bar's `Netlist`: the log gains `xschem netlist -erc`; the sentence is down, the
  word stays `Error` (issue 2126's rule, asked at the editor's next idle moment).
- The key taken: the log gains `xschem netlist <run directory>/bench.spice` (the netlister's
  own line), the run's sentences as comments, then the live `ase::ui::run_for_current`.
- The session window's Simulation > `Netlist and Run`, refused (a run under way): the log
  gains the sentence as a comment and the LIVE line `ase::ui::do_run glib/bench/ngspice_state1`
  (the menu's wrapper wrote it). Taken: the log gains `xschem netlist <file>` and NO line of
  the run (the wrapper adds none once a line was written under it). Open card O1.
- The whole road's log given again (four runs in the session, one of them failed): two decks.
  The line of Simulation > `Run` started its run; the live line of the REFUSED session-window
  pick started a run; the key's own taken press was then refused in the replay (`a simulation
  is already running`), and the taken session-window pick had no line. Open cards O1 and O2.
- Ctrl-c, the run key, Ctrl-v before the editor is idle: the copy on the pointer is gone once
  the run's netlist is written; `u` after the run is a plain `xschem undo`.
- The run key typed while Tools > `Insert text` waits at its form (with no run and with a run
  under way alike): `xschem get semaphore` reads 2 in that wait, the key is refused as on a
  busy editor, the comment is written, no deck. The pick's own line `xschem place_text` is
  then NOT in the log (with no key in the wait it is). `u` on the text in hand writes the
  comment in the first case and `xschem undo` in the second: each log, given again, is right.

## `ase::ui::confirm_over` and every caller of `ase::ui::confirm` (read in the merged copy)

`ase::ui::confirm_over` places the box, ties it to its window, raises it once at its making
and keeps the row of its buttons from under the pointer; it binds no key. What Return and
Escape do is `ase::ui::confirm`'s and, for three callers, `ase::ui::confirm_safe_default`'s.

| caller | the box | over | the keyboard starts on | Return | Escape |
|---|---|---|---|---|---|
| `ase::ui::rsave_ok` | Results > `Save…`, `<name> exists. Overwrite?` | the Save dialog | `Cancel` (`confirm_safe_default`) | the box goes, nothing is written, the dialog stays; with the keyboard taken to `OK` by Tab Return still cancels (K's card K-O1) | the box goes, nothing is written |
| `ase::ui::rdel_delete` | Results > `Delete…`, `Delete <names>?` | the Delete dialog | `Cancel` | the box goes, nothing is deleted; the same after Tab | the box goes, nothing is deleted |
| `ase::ui::save_state_ok` | Session > `Save State`, `Overwrite State` (a read-only state, or another's) | the Save State dialog | `Cancel` | the box goes, the file is as it was, the dialog stays | the box goes; Escape in the DIALOG takes the box with it |
| `ase::ui::load_state_ok` | Session > `Load State` on a changed session, `Discard unsaved edits of this session and load …?` | the session window (the browser is gone) | `OK` (as before; Open of issue 2132) | on `OK`: the state is loaded and the edits are dropped; on `Cancel` (one Tab): cancels | the box goes, the edit is kept |

K's rows that hold it, all green in the merged copy before and after: K2132-C1, C2, C4, C5;
K2130-L4, S2, S3. Not driven anew by a probe of the join.

**Look K-L1's box.** Its step makes the unsaved change with Setup > `Run Directory…`
(`ase::ui::rundir_ok`, `ase::ui::set_rundir`, `ase::session_update`). By reading, under item
J's rule (a session with no state name reads as unchanged right after a load,
`ase::session_loaded`) that change still reads as one: `ase::session_dirty` compares the whole
state, the run directory with it, against the state kept at the load. K's rows that make
their edit after a load (K2130-L1 to L5, F1, P2, P3, K2132-C5) and J's rows J2128-W2 and W3
are green in the merged copy. The card's steps were NOT rehearsed in the user's form here.

## The merged procs and functions, read whole

`ase::ui::run_for_current`, `ase::ui::run_key_logged`, `ase::ui::run_for_window`,
`ase::ui::do_run` (G's `route_design $key stay`, the started flag by `upvar 1`, J's
`bus_saves_say` between `left_above_said` and G's `return 1`: as the receipts ask),
`ase::run_refuse`, `ase::ui::busy_said`, `ase::ui::left_above_said`,
`ase::ui::camp_left_above_said`, `ase::ui::nocards_show`, `ase::ui::netlist_written`,
`ase::ui::netlist_written_ask`, `ase::ui::home_words_down`, `ase::ui::campres_home_front`,
`ase::ui::campres_run_line`, `ase::ui::campaign_results` (K's one line right after
`ase::ui::dialog_frame`, M's lines below it), `ase::ui::confirm`, `ase::ui::confirm_over`,
`ase::ui::confirm_off_pointer`, `ase::ui::confirm_clear_y`, `ase::ui::confirm_safe_default`;
in C the head of `callback()` (`hand_start_event()` at a key, a button and a pointer move),
the gate at the head of `handle_key_press()` (G's condition, the two calls in the order the
receipt names; E's lines are in the arms of the switch below it and share no line with it),
`log_action()`, `log_action_noecho()`, the `log_action` arm of `xschem_cmds_l()`, the four
`hand_start_*()` functions of src/save.c. `menu_invoke_logged` and `menu_action_logged`
(`src/action_registry.tcl`) for the wait of a pick.
What item G part 2's `### R7` and item J's `## Join` say a merged `ase::ui::run_for_window`,
`ase::ui::do_run`, `ase::ui::route_design` and `ase::ui::do_run_existing` must keep was read
against the merged procs line by line: every statement named is there, in the place named
(the queue taken first; `ase::ui::run_key_logged 0 $mine` at the four ways out before the
door; the started flag set in this frame and read after the call; `route_design $key stay`;
a bare `return` on every way out before the simulator; `return 1` last, J's
`ase::ui::bus_saves_say` right before it; the floor's line before `ase::ui::design_window`).
Two `after idle` scripts can be queued by one press that is taken (the key's work, and issue
2126's question once that work has written its netlist): the question is queued by the
work, so it runs after it; rows R1 and R3 read the bar after both.

## What was run

One process tree at a time, each start behind `ok_to_run.sh`, niced; suites only through
`tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`.

- Before any change: the 31 suites of the six items (the lists of the picks `1b56285fb`,
  `de2b4544a`, `de78822f8`, `3dc409451`, `860abc56f`, `879797147`, `ef87d7e97`, `e1e4e8a6d`)
  on the display arm (31), `--nogui` (the 28 that are in `hcases`) and `--logdir` (31): 90
  runs, every one PASS.
- After the change (`final.txt`, 16:00 to 16:13): 116 runs, EVERY ONE PASS, no `FAIL`,
  `TIMEOUT` or `NORESULT`:
  - the 31 suites of the six items again on the display arm (31), `--nogui` (28) and
    `--logdir` (31). The three suites that gained rows, `--logdir`, checks before and after:
    issue 2125's 11 and 16, issue 2117's 35 and 36, issue 2133's 11 and 12 (its row J1 runs
    on the display arm and at 1366x768 too);
  - what the items' `## Join` sections name beyond their own suites:
    `test_ase_way_home_words_come_down_2090`, `test_ase_way_home_three_doors_1983`,
    `test_ase_campaign_form_follows_1940` (display); `test_ase_way_home_is_asked_1957`,
    `test_ase_status_bar_says_it_1948`, `test_ase_campaign_rerun_running_dash_1985`,
    `test_ase_run_key_refused_keyboard_2068` (display and `--nogui`); `test_ase_run_key_1764`
    (display, `--nogui`, `--logdir`); `test_ase_run_key_minimized_ciw_2013`,
    `test_ase_campaign_while_running_1939` (display); `test_selflog_grep_guard`,
    `test_descend_log_absorb`, `test_registered_banner_1626` (`--nogui`);
  - at `AUDIT_SCREEN=1366x768x24`, display arm: the suites of issues 2130, 2131, 2132, 2133,
    2135, 2069 and `test_ase_saved_results_1705`.
- Then `test_startup_quiz` (display and `--nogui`), `test_issue_stamp` and
  `test_home_isolation` (`--nogui`): see "The last runs" at the end of this file.
- `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11zr`: `terminators: 2 (want 2)`,
  no entry twice in either list, `quiz: complete=1`. `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`.

## COMMON point 76: what was searched

`/usr/bin/grep -rl` under `doc/claude/issues` for `ase::ui::do_run` with a session's name, for
`Netlist and Run` beside `replay`, and for `replay` beside `already running`, `does not wait`,
`wait for a run`: issue 2125 (the key and the Tools entry only; its Open 1 is the word of the
comment), issues 0643, 1945, 1971, 1987, 2103 (other subjects); no issue holds the question of
the session window's own entries in the log, or of a replay that meets a run under way.
`bash tests/headless/owed.sh show` (read only): `rule 1619` (the replay door: the menu's words,
and whether a replay runs into the current session or a fresh one), `rule 1764` (the run key:
seven builder's choices), `rule 1939`, `rule 2068` are open; none of them is one of the two
open cards below, and nothing of them was built.

## Confirm cards

none

(The one statement built is the round's own fault at the meeting place, item F's cure for
item G's line; a hand's road to it was not found, see point 1 above.)

## Open cards

### Open JR-O1: a run asked in the ASE-L window is not written to the session log as the run key's is

Measured (rows R3 and R4 print it; `p_road.say`): Simulation > `Netlist and Run` in the ASE-L
window, pressed while a run is under way, is refused on the screen and written to the log as
the LIVE line `ase::ui::do_run <session>`; pressed with nothing running, it starts the run and
the log holds `xschem netlist <file>` and no line of the run. Tools > `Replay action log...`
on such a log starts a run for the pick the session refused and none for the pick the session
made. Older than the round by reading (the menu's wrapper `menu_invoke_logged` and the
netlister's own line are as they were; not run on the code of before); issue 2125 cured the
same for the run key and the schematic window's Tools entry only.
The other run entries of that window, measured the same way (`p_doors.say`):

| entry | taken: the log gains | refused (a run under way): the log gains |
|---|---|---|
| Simulation > `Netlist and Run` | `xschem netlist <file>`, no line of the run | the live line `ase::ui::do_run <session>` |
| Simulation > `Run` | the live line `ase::ui::do_run_existing <session>` | the same live line |
| the strip's `N&>` | `xschem netlist <file>`, no line of the run | not measured (a button has no wrapper: by reading, nothing) |
| the strip's `>` | nothing | nothing |

Not read: `Run Campaign` and `Re-run Point`.
- `same` (recommended): the session window's run entries, menu and strip alike, write their
  line by the key's rule: live when the run started, `# refused: …` when it did not, and the
  line of the run is written also when the netlister wrote its own.
- `leave`: as it is; the limit is in issue 2125's file since this join.

### Open JR-O2: a replay does not wait for a run it started

Measured (`p_road.say`, step S10): the log of a session with four runs, one after the other,
given again: the lines run back to back, the second run line met the first run still under
way and was refused (`a simulation is already running …`), and the replay ended with two
decks. A log with ONE run at its end replays whole (rows L6 and R4).
- `say` (recommended; the smallest): the replay says at its end how many run lines were
  refused because a run was under way, and that they can be given again.
- `wait`: a replay waits for the run a line started before it goes on (it then lasts as long
  as the session's runs did).
- `leave`: as it is.
The replay door has an open ruling of its own (`rule 1619`); this question is not in it.

Not a new card: **the pick that waits loses its own line when the run key is typed in its
wait** is item D's defect card F5 (`R11-D-fix.md`), measured here for the run key too.

## Look cards

none new. K's cards K-L1 and K-L3 and M's look at the Campaign Results line stand as their
receipts hold them; the join changed nothing on the screen. K-L1's box: by reading and by
rows, see above; not rehearsed in the user's form by the join.

## What I did not reach

- The road's states "a campaign under way" and "Re-run Point under way" inside the ONE road
  (G's rows D2 and D3 of `test_run_key_answers_busy_2124` hold them alone, green).
- The road from inside a block (the key pressed two levels down), with the log on.
- What takes the copy off the pointer when a run starts (point 1), and whether a sentence
  says so: seen, not read.
- Look K-L1 and K-L3 in the user's form at 1366x768 (K's reader's `tv.sh` writes into its own
  folder, which is not this join's to write).
- `Run Campaign` and `Re-run Point` for card JR-O1; the strip's `N&>` refused (the probe's
  own press started the run it meant to hold: a key sent to the sheet while the Waveforms
  window was the current one is the viewer's).
- The suites of items G, F, J, K and M that their `## Join` sections name beyond their own
  and the ones listed under "The last runs" (`test_ase_netlist_in_block_unsaved_1935`,
  `test_undo_kept_when_block_is_as_it_was_2047`, `test_undo_kept_across_a_look_2008`: the way
  up and the trip, the ground of the joins J_TABS and J_HAND).

## About my own runs

Nothing was signalled, nothing was stopped; no run stood until its timeout. Two probe runs
were wasted on the probe's own text (braces around a `say`, an `expr` broken by an edit): no
product fault. One suite run was red by a row of mine (R2, above). Nothing was written outside
`/home/analog/g11zr` and `/home/analog/gbs15/R11/JR/`; `bash tests/headless/owed.sh show` was
read into `JR/owed_show.txt`, nothing added or cleared. No schematic of the tree was saved:
the rows edit scratch benches in memory.

## The last runs

`last.txt`, 16:13 to 16:15, after every paper but this section and the table of card JR-O1:
`test_startup_quiz` on the display arm (723 checks) and `--nogui` (638), `test_issue_stamp`
(`--nogui`, 102) and `test_home_isolation` (`--nogui`, 123): all PASS. `test_issue_stamp`
once more after the last sentence went into issue 2125's file (`last2.txt`): PASS.
`tclsh tests/headless/issue_stamp.tcl` after it: `ISSUE-STAMP: ok (0 problems)`.

## Time and load

Started 15:33:04, the commit made within the 110 minutes (the hand-back names the minute). The
guard `ok_to_run.sh` waited on the load for the seconds the hand-back names (`JR/waits.txt`).
