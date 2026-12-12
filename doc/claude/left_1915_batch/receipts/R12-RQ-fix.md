# R12-RQ — the replay door asks once when the session holds unsaved work (issue 2240)

Builder of item RQ, second batch of the twelfth round (`doc/claude/left_1915_batch/`). Order:
`/home/analog/gbs15/R13/rulings13_RQ.md`; the user's ruling: `/home/analog/gbs15/R13/rulings13_USER_0729.md`
(card `replay-into-a-session-with-unsaved-work`, answered 12 December 2026: "Yes: the door asks once
when a window holds unsaved work"). Copy: `/home/analog/g13rq` (a linked worktree at `4b2a52311`); the
code before: `/home/analog/g13eb` (read only). Probes, runs, logs: `/home/analog/gbs15/R13/RQ/`.
Nothing is committed. No C changed, so nothing was built.

**Times (by `date`).** Start 07:39:07 on 12 December 2026; limit 100 minutes; end 08:17 (about 38 minutes). The guard
made me wait 120 s in all (two waits of 60 s, on the load). One process tree at a time; every suite run and xschem start carried
`TMPDIR=/home/analog/t13/rq`. Newest time of `/tmp/Xschem.log*` before my first start: 04:53:52 on 12
December; after my last: 04:53:52 on 12 December, unchanged: no start of mine wrote there; my temp folder is empty again (the two session logs of the look card's rehearsals, `/home/analog/t13/rq/Xschem.log` and `Xschem.log.1`, removed by their literal paths). Autosave files (`*~.sch`, `*~.sym`, outside
`tests/headless/.scratch`) in `/home/analog/g13rq` and `/home/analog/g13eb`: 0 at my start, 0 at
my end. `ps -eo pid,etimes,args | /usr/bin/grep '[g]13rq'` at the end: nothing of mine.

## Last pass

Order: `/home/analog/gbs15/R13/rulings13_RQ_last.md`, over the closing reader's report
`/home/analog/gbs15/driver/verify13_RQc.md` (the rule held at the menu, the palette and the typed
line; 1 HIGH that is an older fault of the Execute TCL dialog reached at this door only since pass
A, 2 MEDIUM, 3 LOW). THIS SECTION AND THE SECTIONS MARKED "the state after the last pass" SAY WHAT
THE CODE DOES NOW; `Pass A`, `Repair pass` and the first build's census are records of their own
passes, corrected where a sentence of theirs had become untrue.

**Times (by `date`).** Start 11:22:16 on 12 December 2026; limit 30 minutes; the last run ended
11:25:44. No guard wait. One process tree at a time; `TMPDIR=/home/analog/t13/rq` on every suite run
and xschem start; the `timeout` is the runner's own or stands on the xschem start. No C changed,
nothing built, nothing committed.

1. **The Execute TCL half of pass A: TAKEN OUT.** `replay_door_tclcmd` is gone and `replay_door_typed`
   takes the level alone again; `replay_door_by_hand` asks it without a second argument. In the
   Execute TCL dialog the door runs the file with no question, as before the item. The palette's
   half is as built. Rows X1 to X5 are ONE row, X1: the door's command, the older command and the
   door's dialog given in that dialog over an unsaved edit: no box, no call of `ask_save`, the file
   runs as written (all three in one comparison). S10 and S11 stay: a timer's call while a line of
   a person waits in `vwait` is not asked, in the Command window (the search for `ciw_exec` stops
   at the wait) and in the dialog (nothing asks there).
2. **The key (papers): DONE.** Issue 2240's WHERE names the menu's entry, a typed line and the
   palette's entry, no key; its NEVER list and a Limit say what was measured (the engine's table
   refuses the id; a Tk binding runs the file with no box; asked only where the user's own binding
   writes the mark); Open 4 is OPEN again and names the Execute TCL dialog and the key. No mark
   built.
3. **Two Limit lines: DONE, nothing built.** A script's timer that lands inside a person's own
   `update` is asked and that person's typed line is then a comment in the log; the door typed
   inside `namespace eval`, `apply`, `after 0` or `after idle` is not asked.
4. **The receipt and the second press: DONE and BUILT.** `## Cards` is new; `What is built`, `The
   rows`, `Gaps I know of` say the state after this pass; the first build's `Findings` and `What
   the driver must decide` are gone (their matter is in the issue's Limits and in `## Cards`); the
   census section is headed as a record and lost its table of what was then done to other suites;
   pass A's sentences about the dialog and the key are corrected. A second press of the door while
   its OWN question stands: ONE condition (`::replay_unsaved_asking`, set for the length of the
   question's `ask_save`) in front of the form's branch: `# replay of {<path>} not started: answer
   the question that is already up.` Row E2: the menu's entry picked again while the box stands: no
   second box, the door answers 0 to the second press with that sentence, then No at the box.
5. **The tip, the look card, the comments: checked.** The tip: no word changed (it names the menu's
   entry and the typed command; `source` and scripts do not ask). The look card: its sentence about
   the palette stands; nothing says the Execute TCL dialog asks. The product comment and the
   suite's head say: the palette's entry asks; the Execute TCL dialog and a key a Tk binding gives
   do not.

Runs after the pass (`runs/summary.txt`, tag `l1`), all PASS, no TIMEOUT, no NORESULT:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replay_door_asks_once_over_unsaved_work_2240` | 7 | 39 | 48 |
| `test_replay_door_1619` | 63 | 65 | 65 |
| `test_replayed_quit_line_asks_2169` | 13 | 32 | 32 |
| `test_typed_replay_asks_at_quit_line_2229` | 4 | 20 | 21 |
| `test_block_beside_bench_question_1961` (drives the Execute TCL dialog) | - | 17 | - |
| `test_startup_quiz` | 708 | 793 | - |

`test_selflog_grep_guard` `--nogui` 392. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. `check_lists.tcl`: 2 terminators, hcases 498, dcases 464, no duplicate, 511 questions.
Not seen red first: row E2 was written with the sentence built (on pass A's code the second press
said the form's sentence with the box's own title, the reader's F6); row X1 would be red on pass
A's code (three boxes), which was not run again.

## Pass A

Order: the driver's message after the repair pass (its answers to what I did not foresee: (a)
`ask-there-too` where it is one condition each; (b), (c) kept). WHERE THIS SECTION AND AN OLDER ONE
DIFFER, THIS SECTION HOLDS. Start 09:49:05 on 12 December 2026 by `date`; limit 25 minutes; the last
run ended 09:59:38. No guard wait. Same rules; `TMPDIR=/home/analog/t13/rq` on every start. No C
changed, nothing built, nothing committed.

- **The command palette: BUILT.** `replay_door_by_hand` also answers 1 where no wrapper writes the
  press, the mark of a door a hand uses holds (`replay_door_hand_mark`: `::hand_door_in eq [info
  script]` and no script text is being handed in, the two things `already_open_by_hand` reads for
  that mark) and the hand's command is the door's own dialog (the door stands at level 2 under
  `replay_action_log_dialog`). The mark is set at the moment the door runs (`palette_run` runs the
  entry's command inside `by_hand`) and a script's own call does not set it. After No
  `replay_unsaved_ask` writes `# declined: replay_action_log_dialog`, the comment the menu's entry
  leaves. Rows P1 (No), P2 (Yes), P3 (`--logdir`: the log's lines; that part of the log replayed in
  a second xschem under `timeout 60`: `0 1 0`, no wire line in the sheet it saved).
- **The Execute TCL dialog: was built in this pass and is TAKEN OUT AGAIN by the last pass.** (The
  typed mark was read together with the frame of the dialog's own button; rows X1 to X5 pinned the
  box there.) Now the door given in that dialog runs the file with no question, as before the item:
  `## Last pass`, ruling 1. Rows S10, S11 (a timer's call while a typed line of the Command window,
  of the Execute TCL dialog, waits in `vwait`: not asked) were added in this pass and stand.
- **A key bound to the action: nothing built, no new mark, no row; it is NOT asked.** Measured by
  the closing reader (`/home/analog/gbs15/driver/verify13_RQc.md`, F2): the engine's key table
  refuses the id (`bind: unknown action 'tools.replay_action_log'`), and a Tk binding (`bind .drw
  <Key-F9> {replay_action_log_dialog ; break}`) runs the file with no box. Issue 2240 says that in
  its Limits and in Open 4. (This pass's own sentence, that the key asks where a binding runs the
  command under the engine's mark of a key press, named a road no binding takes.)
- A script that sets neither mark asks nothing: rows S1 to S9 stand, S10 and S11 are new.
- Not asked, by the narrow shape of the palette's condition: a hand's door whose command is
  `replay_action_log_run <file>` itself (a designer's own menu entry or key), or a proc that calls
  it. Only the entry `Replay action log...` is the door there, as at the menu (issue 2240, Limits).

Papers of this pass: issue 2240 (WHERE, what No leaves, Limits, Open 4; the look card says in one
sentence that the palette's entry asks the same box: that sentence stands). The tip: no word
changed. `## Join`: no list entry moved; the list of new procs gained `replay_door_hand_mark` (and
`replay_door_tclcmd`, which went out again in the last pass).

Runs after THIS pass, on its own code (`runs/summary.txt`, tags `a2`, `a3`, `ab`; the counts of the
code as it is now are in `## Last pass`), all PASS, no TIMEOUT, no NORESULT:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replay_door_asks_once_over_unsaved_work_2240` | 7 | 41 | 51 |
| `test_replay_door_1619` | 63 | 65 | 65 |
| `test_replayed_quit_line_asks_2169` | 13 | 32 | 32 |
| `test_typed_replay_asks_at_quit_line_2229` | 4 | 20 | 21 |
| `test_block_beside_bench_question_1961` (drives the Execute TCL dialog) | - | 17 | 17 |
| `test_replayed_quit_box_takes_keyboard_2227` | - | 16 | - |
| `test_startup_quiz` (the one suite under `tests/headless` that names `palette_run`) | 708 | 793 | - |

`test_selflog_grep_guard` `--nogui` 392. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. `check_lists.tcl`: 2 terminators, hcases 498, dcases 464, no duplicate, 511 questions.
On the code before (`/home/analog/g13eb`, `--logdir`, before S10 and S11 were added): 35 red, 14
green (S1 to S9, A11, A12, H3, H5, X4); P1, P2, P3, X1, X2, X3, X5 are among the red.

Gaps of the pass: a REAL Return in the palette's line was not made (the row calls the palette's own
runner, what that Return calls); a timer that calls the door's DIALOG while the palette's own door
waits would be asked (no script opens a chooser from a timer; by reading).

## Repair pass

Order: `/home/analog/gbs15/R13/rulings13_RQ_r.md`, over the second reader's report
`/home/analog/gbs15/driver/verify13_RQ1.md` (1 HIGH, 3 MEDIUM, 2 LOW, all made by this item).
WHERE THIS SECTION AND AN OLDER ONE DIFFER, THIS SECTION HOLDS. The sections `Ruling 7`, `Findings`
and `What the driver must decide` below are the record of the first build; what of them was undone
is said here.

**Times (by `date`).** Start 09:20:58 on 12 December 2026; limit 70 minutes; the last run ended
09:46:47. The guard made me wait once (60 s, the load). One process tree at a time; every suite run
and xschem start carried `TMPDIR=/home/analog/t13/rq`; the `timeout` of every start is the runner's
own (`run_suites.sh`) or stands on the xschem start itself (`gated_xschem.sh`; the suite's second
xschem is `exec timeout 60 <xschem> ...`). Newest time of `/tmp/Xschem.log*` at my start and at my
end: 04:53:52 on 12 December, unchanged. Autosave files in `/home/analog/g13rq` and
`/home/analog/g13eb`: 0 and 0. `/tmp/xschem_emergencysave_*`: 17970 folders at my start, 17970 at my
end; I removed none. My temp folder is empty (the two session logs of the look card's rehearsals,
`/home/analog/t13/rq/Xschem.log` and `Xschem.log.1`, removed by their literal paths). No C changed,
nothing was built, nothing is committed.

### Ruling by ruling

1. **Where it asks (F2): BUILT.** One test for both commands, `replay_door_by_hand <the level of the
   command that asks>` (`src/xschem.tcl`): 1 where (a) `replay_door_typed` holds: the typed line
   itself calls the command (level 1), no file is being read (`::typed_by_hand_in eq [info script]`)
   and the wrapper of the press is `ciw_exec`; `replay_action_log_asks` now makes its typed test
   through this same proc; or (b) the wrapper of the press is a menu's and its own command is
   `replay_action_log_dialog`. The call sites:
   `if {[replay_door_by_hand [info level]] && ![replay_unsaved_ask $path]} { return 0 }` in
   `replay_action_log_run`, and `replay_door_by_hand [info level]` in place of `$typed_` in front of
   the line in `replay_action_log`. In a `--script`, a proc's own call, a file given to `source`
   (typed or not) and without a display the test is 0 and nothing of this issue runs (rows S1 to S9,
   N1, H3, H5). The tip: checked, true as written; only the literal of its proof follows the new
   line. BUILT OTHERWISE in one point, a reading of mine: `replay_action_log_dialog` typed in the
   Command window counts as "a typed line whose command is the door" (the door then stands one level
   under its own dialog; row T2).
2. **The suites back at their base text (F5): BUILT.** `git diff` against HEAD is empty for
   `tests/headless/scratch.tcl`, `new_tab_doors_fixture_2109.tcl` and ten of the eleven suites of
   the first build (2154, 2062, 2029, 2103, 2032, 2228, 2168, 1619, 2227, 2169).
   `replay_box_yes` is in NO file: the item's own suite does not use it either. Its rows give the
   door by the menu's entry or by a typed line under the suite's own watcher, which writes down every
   box that comes up; each row compares the WHOLE list of boxes with what is due, so 0 or 2 where 1
   is due is red, and the rows that expect no box (S1 to S9, A11, A12, E1, H3, H5) run under the
   same watcher and compare the list with the empty one (a box that came wrongly is answered `No`
   and shows). BUILT OTHERWISE: ONE suite differs from HEAD,
   `test_typed_replay_asks_at_quit_line_2229` (11 lines in, 6 out). Its `typed` rows type the older
   command by hand over an unsaved edit, where the question IS due by ruling 1. Its own stand-in for
   `ask_save` records the door's question as `{replay here}` and answers Yes without taking one of
   the row's answers; rows X2, T1, T3, T4, T6, T10 expect it ONCE, in front of what they ask. Its
   `press` rows (a script's call) are as at HEAD: a box there is red. New rows, the cheap ones: A17
   (the corner answers No), A18 (a second WINDOW holds the unsaved work, the window in front is
   saved), A19 (a sheet never saved).
3. **The typed line that holds more than the door (F1, HIGH): BUILT.** After No (and after the
   sentence of ruling 4) `replay_unsaved_ask` reads the wrapper of the press: where it is `ciw_exec`,
   `typed_line_declined` whatever the line holds, and where the line is more than the door as one
   command (`door_is_whole_line` over the three names of the door), one more sentence in the Command
   window: `# the typed line held more than the replay: the whole line is in the session's log as a
   comment, so a replay of that log repeats nothing of it.` The menu's entry leaves its comment
   through `door_press_declined replay_action_log_dialog`, as before. The reader's five lines are
   rows H1 to H5 (`--logdir`). By the one test: `xschem wire 0 80 100 80 ; replay_action_log_run
   <f>` (H1), `replay_action_log_run <f> ; xschem wire 0 90 100 90` (H2) and `set r
   [replay_action_log_run <f>]` (H4) ASK; each answered No: one box, the two sentences, the log
   holds `# declined: <the whole line>` and no live line, and that part of the log replayed in a
   FRESH xschem (a second process, `exec timeout 60 <xschem> --nogui --pipe -q --nolog --script`,
   over a clean copy of the bench) answers `0 1 0` (no error, the door's 1, 0 wires) and the sheet it
   saved holds no wire line. `source <macro>` typed (H3) and a designer's proc typed (H5) are NOT
   asked: the file runs as written and the line is a live line of the log, as before the issue.
   The Limit is in issue 2240 (a wire typed in the same line as the refused replay is not replayed).
4. **A form or a box up (F4): BUILT.** `.dialog` up when the question is due: not started, the
   sentence `# replay of {<path>} not started: this session holds unsaved work, and the question
   could not be asked while <wm title .dialog> is up. Close it and replay again.` (a form with no
   title reads `another form`), and the press is a comment as after No. Row E1: the key `q` on a
   device (the Edit Properties form, which floats), then the menu's entry.
5. **The box and a line of text (F3): NOT BUILT, as ruled.** The box follows the rule of every box
   of `ask_save`. The issue (What it does now, Limits), the look card (its head and step 3) and the
   product comment say: with the cursor in the Command window's line, answer by a click. No comment
   promises Return or Escape in that state. Row C1 pins the state (the keyboard is in `.ciw.c.e`
   while the box is up and after it; the box is answered by a click).
6. **A `Yes` remembered for a log file: NOT BUILT (withdrawn by the driver).** The door asks every
   time it is due. Issue 2240, Limits: a replay makes unsaved work of its own, so a second replay in
   the same session asks about that.
7. **Papers (F6): done.** The tip is true as written (above). The look card's parenthesis about
   `xschem select_at` is taken out: the card now says only what holds at both sizes (the sentence is
   among the Command window's last three lines, its last line is `# declined:
   replay_action_log_dialog`); typed as written off screen after the pass at 1920x1080
   (`/home/analog/gbs15/R13/RQ/reh/logs/c2.txt`) and at 1366x768 (`c3.txt`): the box has the
   keyboard, a real Return answers No, a real `y` answers Yes (13 wires), Quit and `n` end it. "Not
   red" is corrected below (the tag `note` is dark red on the screen). `## Join` is corrected below.
   No comment and no paper names a ruling as the user's, except the head of issue 2240 and the head
   of this receipt, which quote `/home/analog/gbs15/R13/rulings13_USER_0729.md`.

### The rows after this pass, and on the code before

`tests/headless/test_replay_door_asks_once_over_unsaved_work_2240.tcl`: `--nogui` PASS 7 (S1 to
S6, N1; one `skip:` line naming the rest), the private display PASS 33 (one `skip:` line: L1 to L3,
H1 to H5 need the session log), `--logdir` PASS 41, no `skip:`. On the code before
(`/home/analog/g13eb`, `BIN=before`, `--logdir`): 27 red (A1 to A10, T1, A13, A14, A17, A18, A19,
C1, E1, A15, A16, K1, L1, L2, L3, H1, H2, H4; T2 was added after that run) and 13 green (S1 to S9,
A11, A12, H3, H5: the rows that say "as before"). Row A6 across the two codes, as in the first
build: 140 bytes, crc32 3331117245, after the door's Yes and after `source`.
Against the FIRST BUILD (the code the reader read) the rows S4 to S8 and H3, H5 (asked where no
person gave the door), H1, H2, H4 (a live line after No) and E1 (the sentence) are the ones that
turn; that code was not run again (by the reader's own measurements F1, F2, F4).

### Runs after the pass (each once; `/home/analog/gbs15/R13/RQ/runs/summary.txt`, tags `rep`, `r2`, `r3`, `r4`)

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replay_door_asks_once_over_unsaved_work_2240` | PASS 7 | PASS 33 | PASS 41 |
| `test_replay_door_1619` | PASS 63 | PASS 65 | PASS 65 |
| `test_replayed_quit_line_asks_2169` | PASS 13 | PASS 32 | PASS 32 |
| `test_typed_replay_asks_at_quit_line_2229` (turned, ruling 2) | PASS 4 | PASS 20 | PASS 21 |
| `test_replayed_quit_box_takes_keyboard_2227` | - | PASS 16 | PASS 16 |
| `test_startup_quiz` | PASS 708 | PASS 793 | - |

Put back to base and run once on `--logdir` (the arm with a display and the session log, where each
calls the door), all PASS: 2154 (32), 2062 (27), 2029 (71), 2103 (16), 2032 (91), 2228 (58), 2168
(33); and the suites that reach the door through the fixture's `replay_slice`: 2231 (12), 2111 (11),
2110 (22), 2171 (44), 2112 (13), 2170 (20), 2109 (14), 2172 (32). Fences, `--nogui`:
`test_home_isolation` 123, `test_registered_banner_1626` 10, `test_selflog_grep_guard` 392,
`test_issue_stamp` 102 (the first three run again, tag `r4`, over the suite's last text: the same). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13rq`: 2 terminators, hcases 498,
dcases 464, both end with `test_no_untitled_litter`, no duplicate, the quiz complete, 511 questions.
No TIMEOUT, no NORESULT. Not run: the whole regression; `test_t1_display_arm` (forbidden).

### What I did not foresee

- **`test_typed_replay_asks_at_quit_line_2229` cannot go back to its base text whole**: six of its
  rows type the older command by hand over an unsaved edit, which is exactly where ruling 1 asks
  (ruling 2, built otherwise, above).
- (AS IT IS NOW: the palette's entry is asked since pass A; the Execute TCL dialog and a key a user binds are not asked, `## Last pass`.) At this pass **the command palette, a key bound to the action and the Execute TCL dialog** reached the door by a
  person's hand, but no wrapper names the press there (`door_press_wrapper` knows the Command window
  and the menus): by the test of ruling 1 they are NOT asked and replay as before the issue. I built
  the narrow reading ("the menu's entry and a line typed by hand"); issue 2240, Limits and Open 4.
- **`replay_action_log_dialog` typed** asks (my reading, row T2).
- **A typed line with two doors** asks at each; after a No at either the whole line is a comment,
  also where the other was answered Yes and ran (by reading; a Limit of the issue, no row).
- **`xschem wire` typed writes no line of its own**, so the wire of rows H1 and H2 is on the sheet
  and in no line of the log after No: the Limit the ruling names.
- **After the box the window manager hands the keyboard over**: for a moment it is in no window of
  xschem. The rewritten suite's first run read that moment in row A15 (red once); the row now reads
  the keyboard once it has settled (`kbd_now`, bounded at 2 s; a keyboard that stays lost is still
  red). Row A18's first form read the sheet "in front" after the box, which the window manager had
  changed; it now reads the sheet in front BEFORE the entry is picked and every window after.

### Gaps of the pass

- Not rows: the door given while the Load form is up; a file that goes away while the box is up; a
  box of `ask_save` already up when the door is given (the same branch as E1, by reading); two doors
  in one typed line; the
  second sentence in the look card (rows H1, H2, H4 hold it; the card does not type such a line).
- A REAL click on a menu and the user's own X server: as before.

## What is built (the state after the last pass)

All in `src/xschem.tcl` (Tcl only), between `replay_quit_line_force` and the comment `# The door's
two ends.`, and one line in each of the two commands:

- `replay_door_typed <level>`: 1 where the typed line itself calls the command (level 1; the door
  under its own dialog counts), no file is being read (`::typed_by_hand_in eq [info script]`) and
  the wrapper of the press is `ciw_exec`. `replay_action_log_asks` (issue 2229) makes its typed test
  through it.
- `replay_door_hand_mark`: 1 where the mark of a door a hand uses holds (`::hand_door_in eq [info
  script]`) and no script text is being handed in.
- `replay_door_by_hand <level>`: the ONE test of where a person gave the door: a typed line
  (above); the menu's entry (the wrapper is a menu's, its command `replay_action_log_dialog`); the
  command palette's entry (no wrapper, the door at level 2 under its own dialog, the hand's mark).
  Not there: a script, a proc's own call, a file given to `source`, the Execute TCL dialog, a key
  that a Tk binding gives to the door.
- `replay_unsaved_due`: 1 when the question is due: no replay of the door is live
  (`replay_quit(live)`: the outermost replay only), there is a display, and `replay_unsaved_windows`
  is not empty.
- `replay_unsaved_names`, `replay_unsaved_words`: the unsaved sheets' file names without folders,
  the window in front first; at most three in the box's words, then `and N more`.
- `replay_unsaved_ask <file>`: 1 where the question is not due or was answered Yes. A box of this
  question already up (`::replay_unsaved_asking`): `# replay of {<file>} not started: answer the
  question that is already up.` Another form or box up (`.dialog`): the sentence that names its
  title. Else the box: `ask_save <words> 0` titled `Replay action log`, Return, Escape and the
  corner are No. After No: the sentence (tag `note`); then, by the wrapper of the press: a typed
  line becomes its comment whole (`typed_line_declined`, and one more sentence where the line held
  more than the door); the menu's entry leaves `# declined: replay_action_log_dialog`
  (`door_press_declined`); the palette's press writes the same comment itself; and 0.
- `replay_action_log_run`: `if {[replay_door_by_hand [info level]] && ![replay_unsaved_ask $path]} { return 0 }`
  right after its test of an unreadable file and before `replay_quit_arm`.
- `replay_action_log`: right after `set typed_ [replay_action_log_asks]`:
  `if {[replay_door_by_hand [info level]] && [file readable $file] && ![file isdirectory $file] && ![replay_unsaved_ask $file]} { return {} }`.
- A tip of the day, `replay-door-asks-over-unsaved-work` (shipped, true), with its proof.
- Test side: the item's own suite, and six expectations and the stand-in of
  `test_typed_replay_asks_at_quit_line_2229`. Nothing in `scratch.tcl`, the fixture or another suite.

## The rows (`tests/headless/test_replay_door_asks_once_over_unsaved_work_2240.tcl`, the state after the last pass)

Registered in both lists of `tests/run_regression.tcl` (before `test_no_untitled_litter`); its banner
is `OVERALL: ok (<n> checks)` then `RESULT:`. `--nogui` PASS 7, the private display PASS 39,
`--logdir` PASS 48. Every row gives the door as its name says and runs under the suite's watcher,
which writes down every box that comes up; a row compares the whole list of boxes.

| rows | what they pin |
|---|---|
| S1 to S6, N1 | never asked in a script: `source`, the older command and the door's command called by a script and by a proc, a file given to `source` that calls the door; without a display |
| S7 S8 S9 | never asked, typed: `source <a file that calls the door>`, a designer's proc, `source <the log>` |
| S10 S11 | never asked: a timer's call while a line of a person (the Command window's, the Execute TCL dialog's) waits in `vwait` |
| A1 to A4 | the menu's entry over one unsaved edit: ONE box, title, words, `Yes` `No`, the ring on No, the keyboard in the box; `n`, Return, Escape, a click on No: 0, nothing carried out, the one sentence |
| A5 | the case of the issue: a replayed `xschem load {file}`; Escape keeps the sheet, its edit, its mark, its autosave copy |
| A6 | `y`: the replay as before; the saved sheet byte for byte as after `source` (140 bytes, crc32 3331117245 on this code and on the code before) |
| T1 T2 | the door's command typed, and the door's dialog typed: asked; No |
| A7 A8 | the older command typed: No; Yes |
| P1 P2 P3 | the command palette's entry: No; Yes; the log holds `# declined: replay_action_log_dialog`, and that part of the log replayed in a second xschem carries out nothing |
| X1 | the Execute TCL dialog: the three commands given there are NOT asked, the file runs as written |
| A9 A10 | a file given to the door by a line of a file: asked once |
| A11 A12 | nothing unsaved: no box; a file that cannot be read: no box, the door's own sentence |
| A13 A14 | two tabs: both named; four tabs: three named `and 1 more` |
| A17 A18 A19 | the corner answers No; a second WINDOW holds the unsaved work; a sheet never saved |
| C1 | the keyboard in the Command window's line: the box leaves it there and is answered by a click |
| E1 E2 | the Edit Properties form up: not started, the sentence names the form; a second press while the question stands: `answer the question that is already up` |
| A15 A16 K1 | the keyboard after the box is where it was; after Yes a replayed `xschem exit force` is still refused; a REAL Return lands in the box |
| L1 L2 L3 | `--logdir`: after No the log holds the comment of a door given up (the door's command typed, the older command typed, the menu's entry) |
| H1 to H5 | `--logdir`: a typed line that holds more than the door: where it asks, No makes the whole line a comment, one more sentence, and a second xschem replays nothing of it; `source <macro>` and a designer's proc typed are not asked and stay live |

## The first build's census of the suites, and its runs (a record)

(What the code does now: a script's call asks nothing, so no suite but the item's own and six rows
of `test_typed_replay_asks_at_quit_line_2229` meets the box; the suites and the fixture named below
are at their base text. This section is the record of what was MEASURED on the first build, which
asked at the door's own command whoever called it.)

How they were found. The grep of the ruling gives 72 suites and one fixture
(`new_tab_doors_fixture_2109.tcl`, whose `replay_slice` gives a file to the door: six more suites use
it and do not name `replay_action_log` themselves: 2109, 2110, 2111, 2112, 2170, 2172). By the code,
the box can come only at `replay_action_log_run`, at `replay_action_log_dialog` and at a line typed
through `ciw_exec`; 43 of the 72 call only the older command from their script (never asked). The
other 35 (with the six) were run once on `--logdir` with a CENSUS in place of the box: a temporary
block in `tests/headless/scratch.tcl` (taken out again; not in the diff) that stood in for
`replay_unsaved_ask`, wrote down every call at which the box was due (the call's stack of source
lines, the names, whether `ask_save` was the real one) and went on as before. 68 calls in 16 suites
(`/home/analog/gbs15/R13/RQ/census.txt`); the children of one suite, which do not source
`scratch.tcl`, showed as real boxes in that run (2169, rows X2 to X5).

(The first build then taught those suites to answer the box; the repair pass put every one of them
back. The other 19 of the 35 met no box in the census.)

Every suite of the list on the three arms, one start each, the final code (tag `all`; `runs/all_<arm>_<suite>.txt`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_actionlog_suppress_gate` | PASS | PASS | PASS |
| `test_append_plot_undo_2072` | PASS 4 | PASS 29 | PASS 31 |
| `test_ase_trip_home_takes_its_sheet_2177` | PASS 54 | PASS 61 | PASS 64 |
| `test_block_tab_closes_without_a_word_2077` | PASS 18 | PASS 21 | PASS 23 |
| `test_close_schematic_ok_writes_discard_line_2231` | PASS 4 | PASS 3 | PASS 12 |
| `test_count_correction_said_2154` | PASS 17 | PASS 30 | PASS 32 |
| `test_descend_command_says_why_when_busy_2111` | PASS 6 | PASS 9 | PASS 11 |
| `test_descend_line_names_view_and_copy_2234` | PASS 26 | PASS 28 | PASS 29 |
| `test_door_refuses_while_another_command_waits_2110` | PASS 3 | PASS 14 | PASS 22 |
| `test_door_refuses_while_form_holds_typed_2170` | PASS 3 | PASS 16 | PASS 20 |
| `test_escape_gives_up_a_started_line_2193` | PASS 5 | PASS 5 | PASS 65 |
| `test_escape_move_then_polygon_2205` | PASS 31 | PASS 31 | PASS 33 |
| `test_given_up_doors_leave_comment_2192` | PASS 5 | PASS 5 | PASS 32 |
| `test_log_pickup_and_clicks_2225` | PASS 5 | PASS 5 | PASS 48 |
| `test_new_tab_door_writes_its_line_2171` | PASS 8 | PASS 8 | PASS 44 |
| `test_no_at_a_save_writes_autosave_2098` | PASS 2 | PASS 29 | PASS 38 |
| `test_noise_other_doors_2148` | PASS 1 | PASS 33 | PASS 33 |
| `test_open_asks_already_open_once_2109` | PASS 2 | PASS 11 | PASS 14 |
| `test_own_schematic_taken_is_logged_2119` | PASS 7 | PASS 7 | PASS 13 |
| `test_perform_action_add_pin_stubs` | PASS | PASS | PASS |
| `test_perform_action_align` | PASS | PASS | PASS |
| `test_perform_action_apply_pin_prop` | PASS | PASS | PASS |
| `test_perform_action_attach_labels` | PASS | PASS | PASS |
| `test_perform_action_break_wires` | SKIP (no Tk) | PASS | PASS |
| `test_perform_action_change_elem_order` | PASS | PASS | PASS |
| `test_perform_action_check_unique_names` | PASS | PASS | PASS |
| `test_perform_action_clear_drawing` | PASS | PASS | PASS |
| `test_perform_action_delete` | PASS | PASS | PASS |
| `test_perform_action_embed_rawfile` | PASS | PASS | PASS |
| `test_perform_action_flip` | PASS | PASS | PASS |
| `test_perform_action_flip_in_place` | PASS | PASS | PASS |
| `test_perform_action_flipv` | PASS | PASS | PASS |
| `test_perform_action_flipv_in_place` | PASS | PASS | PASS |
| `test_perform_action_floaters_from_selected_inst` | PASS | PASS | PASS |
| `test_perform_action_instance_number` | PASS | PASS | PASS |
| `test_perform_action_move_instance` | PASS | PASS | PASS |
| `test_perform_action_redo` | SKIP (no Tk) | PASS | PASS |
| `test_perform_action_replace_symbol` | PASS | PASS | PASS |
| `test_perform_action_reset_inst_prop` | PASS | PASS | PASS |
| `test_perform_action_rotate` | PASS | PASS | PASS |
| `test_perform_action_rotate_in_place` | PASS | PASS | PASS |
| `test_perform_action_show_unconnected_pins` | PASS | PASS | PASS |
| `test_perform_action_toggle_ignore` | SKIP (no Tk) | PASS | PASS |
| `test_perform_action_trim_wires` | PASS | PASS | PASS |
| `test_perform_action_undo` | SKIP (no Tk) | PASS | PASS |
| `test_perform_action_wire_cut` | SKIP (no Tk) | PASS | PASS |
| `test_replay_chooser_lists_session_logs_2196` | PASS 3 | PASS 7 | PASS 7 |
| `test_replay_door_1619` | PASS 63 | PASS 65 | PASS 65 |
| `test_replay_door_asks_once_over_unsaved_work_2240` | PASS 4 | PASS 20 | PASS 23 |
| `test_replay_door_says_chooser_error_2230` | PASS 1 | PASS 6 | PASS 6 |
| `test_replay_says_refused_run_lines_2195` | PASS 2 | PASS 11 | PASS 11 |
| `test_replayed_form_line_finds_by_name_2228` | PASS 43 | PASS 54 | PASS 58 |
| `test_replayed_form_line_keeps_cell_2168` | PASS 20 | PASS 31 | PASS 33 |
| `test_replayed_quit_box_takes_keyboard_2227` | PASS 0 | PASS 16 | PASS 16 |
| `test_replayed_quit_line_asks_2169` | PASS 13 | PASS 32 | PASS 32 |
| `test_results_select_is_logged_2120` | PASS 8 | PASS 8 | PASS 12 |
| `test_run_key_log_line_2125` | PASS 1 | PASS 1 | PASS 16 |
| `test_save_asks_after_another_tabs_save_2096` | PASS 4 | PASS 75 | PASS 84 |
| `test_select_log_1620` | PASS 31 | PASS 34 | PASS 34 |
| `test_selflog_grep_guard` | PASS 392 | PASS 392 | PASS 396 |
| `test_session_ending_in_replay_writes_line_2233` | PASS 2 | PASS 11 | PASS 12 |
| `test_setprop_not_taken_said_2062` | PASS 25 | PASS 26 | PASS 27 |
| `test_thing_in_hand_given_up_by_u_2117` | PASS 2 | PASS 2 | PASS 36 |
| `test_typed_load_new_window_unreadable_2112` | PASS 2 | PASS 11 | PASS 13 |
| `test_typed_reload_and_clear_ask_2029` | PASS 11 | PASS 57 | PASS 71 |
| `test_typed_replay_asks_at_quit_line_2229` | PASS 4 | PASS 20 | PASS 21 |
| `test_walks_stay_on_the_sheet_2039` | PASS 47 | PASS 55 | PASS 59 |
| `test_wave_axes_form_strip_2142` | PASS 3 | PASS 64 | PASS 67 |
| `test_wave_clear_all_undo_2222` | PASS 5 | PASS 29 | PASS 31 |
| `test_wave_delete_keeps_windows_2221` | PASS 4 | PASS 76 | PASS 78 |
| `test_wave_keep_selected_2161` | PASS 7 | PASS 84 | PASS 90 |
| `test_wave_split_keeps_axis_kind_1942` | PASS 26 | PASS 79 | PASS 79 |
| `test_wave_subwindows` | PASS 302 | PASS 610 | PASS 610 |
| `test_wave_tabs` | PASS 56 | PASS 174 | PASS 176 |
| `test_wave_wheel_two_scales_2187` | PASS 12 | PASS 165 | PASS 167 |
| `test_wave_zoom_other_scale_2141` | PASS 10 | PASS 72 | PASS 75 |
| `test_way_down_busy_other_reason_2172` | PASS 18 | PASS 27 | PASS 32 |
| `test_way_down_while_a_point_runs_2103` | PASS 9 | PASS 14 | PASS 16 |
| `test_yes_on_never_saved_sheet_opens_save_as_2032` | PASS 2 | PASS 80 | PASS 91 |

79 suites, 237 starts. nogui: 74 PASS, 5 SKIP; display: 79 PASS; logdir: 79 PASS. No TIMEOUT, no NORESULT, none waited at a box: the longest start took 87 s (the guard's waits included).

The five `SKIP` on `--nogui` are suites that skip themselves there (`RESULT: SKIP (no Tk)`), a named
outcome of `run_suites.sh`, not a wait.

Fences on the final code: `test_startup_quiz` `--nogui` PASS 708, display PASS 793 (it was red twice
first: row A8, a seventh question in the topic `The replay door`; then row A9, a topic of 29
characters where the budget is 28; the question now stands in a topic of its own, `Replay over
unsaved work`); `test_issue_stamp` PASS 102; `test_home_isolation` PASS 123;
`test_registered_banner_1626` PASS 10; `test_selflog_grep_guard` PASS 392; `test_no_untitled_litter`
PASS 21 on both arms; the box's family on the display: `test_ask_save_key_pressed_afresh_2035` PASS
23, `test_save_asks_after_another_tabs_save_2096` PASS 75. By hand at the end:
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: 2
terminators, both lists end with `test_no_untitled_litter`, no duplicate, the quiz complete.

## The look card, typed as written

Typed once as written, off screen (`reh/uq.sh`, `reh/uq.tcl`, log `reh/logs/c1.txt`): 1920x1080, openbox,
the three start lines from the root of my copy, a HOME of my own that copies the user's settings, the
session log in my temp folder, REAL keys and REAL clicks on the sheet by the X server; the menu
entries are invoked by the probe. Step 1: the Library Manager's list holds the keyboard after the
start; after the click it is in the sheet, after Alt+F5 in the Command window's line; the wire is
typed. Step 2: the click; the chooser comes with the keyboard in its entry; the path typed, Return.
Step 3: the box `Replay action log` with the words of the card, `Yes` and `No`, the keyboard in it by
Tk and by the server; the real Return: the box goes, the door answers 0, 12 wires as before, the
keyboard back in the sheet. The card first said the sentence is the Command window's "last line but
one": it is one of its last three (the line of step 2's click, `xschem select_at ...`, is written
between it and `# declined: replay_action_log_dialog`); the card is corrected to that. Step 4: the
box again; the real `y`: 13 wires, `# replayed action log {...}` the last line but one. Step 5:
`Ask Save` with the keyboard; the real `n` ends xschem (status 0); no autosave file beside the cell.
`reh/logs/c1noclick.txt`, the same WITHOUT the click of step 2: the keyboard stays in the Command
window's line, the box comes without it, Return and `y` do nothing to it and it is answered by a
click: the click of step 2 is needed, and the card says why. (Since the repair pass the card no
longer names the click's line, and it was typed again at 1920x1080 and at 1366x768: `Repair pass`,
ruling 7.)

## What changed that nobody asked for

- (`replay_box_yes` of the first build is taken out again.)
- A `say:` line in the new suite (row A6) with the length and crc32 of the saved sheets, for the
  comparison across the two codes.
- The older typed command asks only for a file that can be read (an unreadable one is left to
  `source`, which raises as before); the door says its own `cannot read` sentence before the box.
- The sentence after No carries the tag `note`, which the Command window shows in DARK RED
  (`.ciw.l.t tag configure note -foreground {dark red}`); it is not the tag `error` (red). The first
  build's "not red" was wrong.

## Gaps I know of (the state after the last pass)

- A REAL click on a menu was not made in the rehearsal (the probe invokes the entries); a REAL
  Return in the palette's line was not made (the row calls the palette's own runner).
- Not rows: the door given while the Load form is up; a file that goes away while the box is up;
  two doors in one typed line; a script's timer inside a person's own `update` (asked: issue 2240,
  Limits); the door typed inside `namespace eval`, `apply`, `after 0`, `after idle` (not asked:
  Limits); a key that a user binds (not asked: measured by the closing reader, not by a row of mine).
- Not run: the whole regression; suites that do not name `replay_action_log` and do not use the
  fixture's `replay_slice`; `test_action_replay.sh`; `test_t1_display_arm` (forbidden).
- The user's own X server.

## Cards

The cards of this item are the Open list of issue 2240, 1 to 4, and nothing else:

1. CONFIRM. Asked only where a person gave the door: the menu's entry, the command palette's entry,
   a line typed by hand in the Command window whose command is the door; the outermost replay only.
2. CONFIRM. The box: its title and words, at most three names, `and N more`; Return and Escape
   answer No.
3. CONFIRM. After No: the one sentence, the door answers 0, the log holds the comment; a typed line
   becomes its comment whole.
4. OPEN. Two doors of a person's hand are NOT asked: the Execute TCL dialog (the dialog's own older
   fault with any box) and a key that a user binds to the action (the engine's table refuses the
   id; a Tk binding carries no mark). Options `leave` (as built), `ask-there-too`.

Not cards of this item, and said where they belong: the question of issue 1619 (this session or a
fresh one: the owed rule stays); whether a box should take the keyboard from a line of text (one
question for every door alike); the Execute TCL dialog's fault with a box (a second Shift+Return
while a box stands loses `puts` for the session; Escape closes the dialog under the box): the
driver files that one. A `Yes` remembered for a log file was withdrawn: the door asks every time it
is due (issue 2240, Limits).

## Join

- **`replay_action_log_run`, `replay_action_log` (`src/xschem.tcl`)**: one line each (the repair
  pass, ruling 1). The line in `replay_action_log_run` must stay after the unreadable-file test and
  BEFORE `replay_quit_arm` and `replay_runs_begin` (a No must leave no door armed and no count
  open); the line in `replay_action_log` right after `set typed_ [replay_action_log_asks]`.
  `replay_action_log_asks` lost its two-line typed test for one call of `replay_door_typed 1`.
- **The new procs** (`replay_door_typed`, `replay_door_hand_mark`, `replay_door_by_hand`,
  `replay_unsaved_names`,
  `replay_unsaved_words`, `replay_unsaved_due`, `replay_unsaved_ask`) stand between
  `replay_quit_line_force` and the comment `# The door's two ends.`; they call
  `door_press_wrapper`, `door_is_whole_line`, `door_press_declined`, `typed_line_declined`,
  `hierarchy_unsaved_sheets`, `xschem get unsaved_elsewhere`, `replay_unsaved_windows`, `ask_save`
  (with `::ask_save_title`, `::ask_save_escape_is_no`, `::ask_save_return_is_no`), `ciw_echo`,
  `xschem log_action`; they read `::hand_door_in`, `::script_text_depth`, `::typed_by_hand_in` and
  write `::replay_unsaved_asking`; none of those is changed. WENT OUT in the last pass:
  `replay_door_tclcmd` and the second argument (`dialogs`) of `replay_door_typed`; nothing reads
  `tclcmd_ok_button` any more.
- **`tests/run_regression.tcl`: THIS ITEM'S TWO ENTRIES** are the one line
  `"headless/test_replay_door_asks_once_over_unsaved_work_2240" \` in each list (`hcases` and
  `dcases`), directly before `"headless/test_no_untitled_litter"]`. The merge copy's commit
  `503fe897f` (`/home/analog/g13trunk`) adds lines at that same place: `"headless/test_rdw_seam_1245"`
  in the first list (with a comment block after the list), and `"headless/test_rdw_seam_1245"`,
  `"headless/test_descend_doors_1228"`, `"headless/test_shape_draw_gate"` in the second (with a
  comment block after it). Keep all of them and this item's line, `test_no_untitled_litter` last in
  both; then `check_lists.tcl`: each list is one entry longer than without this item.
- **Item RP (`/home/analog/g13rp`)**: its list line (`"headless/test_log_lines_replay_as_the_session_went_2232"`)
  stands after `"headless/test_close_schematic_ok_writes_discard_line_2231"` in both lists and does
  not meet this item's line. Its diff of `src/xschem.tcl` touches none of my procs and neither door;
  its C reads `replay_quit(live)` in the `new_schematic switch` branch, which this item does not
  write. Where RP changes what `hierarchy_unsaved_sheets` or `xschem get unsaved_elsewhere` answer
  for a tab's sheet at a replay, the box's WHEN and its names follow: run rows A13, A14, A18 after
  the merge. `src/startup_quiz_bank.tcl`: my question stands before `typed-replay-asks-at-quit-line`.
- **No suite of another copy needs anything for this item** (read, not run): with ruling 1 a
  script's call asks nothing. `test_ase_run_entries_write_run_line_2194` (`/home/analog/g13wa`)
  calls the door twice from its own script (through its helper `t_ans`, and inside a `catch`);
  `test_all_selected_says_2226` (`/home/analog/g13t`) calls it in a fresh child's script;
  `test_log_lines_replay_as_the_session_went_2232` (RP) calls it in a child's script and through the
  fixture's `replay_slice`, which is at its base text again. None types the door and none picks the
  menu's entry. `tests/headless/scratch.tcl` and `new_tab_doors_fixture_2109.tcl` are NOT in this
  item's diff any more.
- **`test_typed_replay_asks_at_quit_line_2229`** is in the diff (its stand-in and six expectations,
  the repair pass, ruling 2): where another item changes the same rows, keep `{replay here}` in
  front of what rows X2, T1, T3, T4, T6, T10 ask.

## `git status --short` of my copy

```
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_typed_replay_asks_at_quit_line_2229.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2240-the-replay-door-asks-once-when-the-session-holds-unsaved-work.md
?? doc/claude/left_1915_batch/receipts/R12-RQ-fix.md
?? tests/headless/test_replay_door_asks_once_over_unsaved_work_2240.tcl
```

## The driver's own check (after the last pass)

Run by the driver on 12 December 2026 from 11:43 to 11:51, in this copy as the builder left it, one start at a
time, every start with a temp folder of the driver's own (`TMPDIR`):

- Seventeen suites on `--nogui`, the display and `--logdir`, 51 runs, 51 PASS:
  test_replay_door_asks_once_over_unsaved_work_2240 (7, 39, 48 checks), test_replay_door_1619 (63, 65, 65),
  test_replayed_quit_line_asks_2169 (13, 32, 32), test_typed_replay_asks_at_quit_line_2229 (4, 20, 21),
  test_replayed_quit_box_takes_keyboard_2227 (0, 16, 16), test_block_beside_bench_question_1961,
  test_replay_chooser_lists_session_logs_2196, test_replay_door_says_chooser_error_2230,
  test_replayed_form_line_finds_by_name_2228, test_replayed_form_line_keeps_cell_2168,
  test_session_ending_in_replay_writes_line_2233, test_selflog_grep_guard, test_startup_quiz (708, 793, 793),
  test_issue_stamp, test_no_untitled_litter, test_home_isolation, test_registered_banner_1626.
- `tclsh tests/headless/issue_stamp.tcl`: ok (0 problems). The two lists: no stray entry, no duplicate, the
  quiz bank complete.
- No file `Xschem.log*` in the driver's temp folder after the runs; the newest `/tmp/Xschem.log*` the same
  before and after. Autosave files in the copy after the runs: none.
- Read by the driver: the four passes' diffs of `src/xschem.tcl` whole (replay_door_typed,
  replay_door_hand_mark, replay_door_by_hand, replay_unsaved_names, replay_unsaved_words, replay_unsaved_due,
  replay_unsaved_ask; the Execute TCL half taken out in the last pass). Not run by the driver: the whole
  regression (it runs once, on the merged copy).
