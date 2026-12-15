# R15-D: the Waveforms window: Ctrl-w and Ctrl-q ask once; a second form steps down and right (issues 2306, 2307)

One file for the item's two parts. Part 1 (this section): the question at Ctrl-w, issue 2306.
Part 2 (another builder, after part 1's reader): the same at Ctrl-q, and issue 2307.

# Part 1: the question at Ctrl-w (issue 2306)

Procs changed: `wviewer::close_tab_at`.
Procs added: `wviewer::tab_work`, `wviewer::tab_graphs`, `wviewer::lbl_close_tab_title`,
`wviewer::lbl_close_tab_yes`, `wviewer::close_tab_words`, `wviewer::close_tab_box`,
`wviewer::close_tab_ask`, `wviewer::close_tab_answer` (all in `src/wave_viewer.tcl`).
C functions changed: none. `wviewer::close_tab`, `wviewer::close_window_at`,
`wviewer::key_door`, `wviewer::foreign_key`, `wviewer::form_tie`, `wviewer::form_place`,
`wviewer::forms_up`, `wviewer::forms_raise` are read and called, not changed.

Built at `ee873322f` in `/home/analog/g15d`, nothing committed. Started 03:23 (15 December
2026, by `date`). A hold of the guard (`/home/analog/gbs15/R14/HOLD`, from 04:00:14) fell
into the work; see "About my own runs".

## What is built

**What a designer saw (measured on the unrepaired file, in the user's form).** The bandgap
bench started with `./sky130A/run.sh ... tb_bandgap.sch --norecent`, a copy of the user's
settings, the Tip of the day on, Tools > `Launch ASE-L`, Session > `Load State`,
`ngspice_state1`, Simulation > `Netlist and Run`; 1920x1080, openbox, real keys (XTEST).
After the run the keyboard is on the sheet (`.drw`), the window manager's active window is
the schematic window. The pointer taken onto the plot with a real move, nothing clicked:
the keyboard stays on the sheet, the editor's current window is the viewer's. Ctrl-n: a
second tab. A waveform added to it (`wviewer::add_trace`, the Add Trace form's command).
Ctrl-w: no box, one tab left. `u`: `wviewer: nothing to undo`
(`/home/analog/gbs15/R15/D/reh/logs/before_1920.txt`, lines `2s` and `8`).

**The cause.** `wviewer::close_tab_at`, the binding of Ctrl-w on the viewer's tag, called
`wviewer::close_tab`, which asks nothing at any door. Both roads of the key end there: Tk's
delivery to the viewer, and the door for a key typed in another window
(`wviewer::key_door` and `viewer_takes_foreign_key()`, through `wviewer::foreign_key`,
which runs the viewer's own binding).

**What changed.** `wviewer::close_tab_at` asks `wviewer::close_tab_ask` first. That proc
answers 0 (close as before) for one tab, for a tab that is not there and for a tab that
holds none of the three things; else it puts up the box and answers 1. A question that
raises closes nothing and says `wviewer: close tab refused: ...`.

- THE RULE is one PURE proc, `wviewer::tab_work <strips>` -> `{waveforms expressions
  markers}`: the traces that are not in `wviewer::owned_indices` of their strip (one of more
  than one word counted as an expression) and every marker (`wviewer::markers_decode`).
  `wviewer::tab_graphs <session> <tab id>` gives a tab's strips (the window's model for the
  tab in front, the tab's record for another): part 2 can ask every tab with the two.
- THE BOX `<Waveforms window>.wvclosetab`, titled `Close Tab?`, one per window, tied with
  `wviewer::form_tie` (so `wviewer::forms_raise` keeps it on the screen at a plot), placed
  before it is first shown (withdrawn, measured, `wm geometry`, shown) centred over its
  window, a third of the way down, whole on the screen, then raised. `Close tab` left,
  `Cancel` right; the buttons are packed before the sentence. `Cancel` has the keyboard and
  `-default active`. Not modal: no grab, no `tkwait`, the binding returns at once.
- THE ANSWER `wviewer::close_tab_answer <session> <tab id> <keyboard widget> <what the box
  said> <cancel|close>` is the buttons' command (an answer of its own call: no array). It
  gives the keyboard back when the box holds it, destroys the box, and for `close`: closes
  that tab by id with `wviewer::close_tab` (its Command-window line and its session-log
  line are the old ones), says one sentence when the tab is gone, asks again when the
  tab's name or counts are no longer what the box said.
- Papers: the issue file, the tip-of-the-day question
  `wv-ctrl-w-asks-before-a-tab-with-hand-work-goes` (a NEW topic, `Waveform viewer tabs`,
  one question in it; the viewer's other topics are at or near the cap), one sentence in
  the Ctrl-W row of `doc/waveform_viewer_guide.html` (no suite quotes that row's text:
  `/usr/bin/grep -rn 'With only one tab\|Close the current tab' tests/` finds nothing).

**No text of the product was respelled or moved.** `wviewer: closed tab ...`, `wviewer:
only one tab - nothing to close`, `wviewer: close tab refused: ...` and the log line stand
as they were; the new sentences are new.

### The rows, and how each was seen red

`tests/headless/test_wave_close_tab_asks_2306.tcl` (uses `run_doors_fixture_2122.tcl`: a
bench, an ASE-L session, a stand-in simulator; the run's plot is ASE-L's own). Registered
in `hcases` and `dcases`, before `test_no_untitled_litter`.

RED RUNS ON THE UNREPAIRED FILE (the suite as it stands; `src/wave_viewer.tcl` of
`ee873322f` put into `src/` after the guard had answered, for the one run, and taken out
right after it; `cmp` with the kept repaired copy after every run):
- the display: `RESULT: 35 FAILED (5 passed)` (`/home/analog/gbs15/R15/D/red3_display.txt`);
- `--logdir`: `RESULT: 37 FAILED (5 passed)` (`red3_logdir.txt`);
- `--nogui`: `RESULT: 6 FAILED (0 passed)` (`red2_nogui.txt`).

NOT RED there, on any arm, and so controls of what did not change, never seen red:
D2306-K2 (an empty second tab closes with no question), D2306-N5 (File > `Close Tab` asks
nothing), D2306-N11 (the Waveforms window closed: nothing of the box is left), D2306-N12
(no background error over the whole suite), D2306-R2 (the real key after the answer is the
sheet's). Every other row was red, for its own reason (read in `red3_display.txt`): no box
and the tab gone where a box is expected (K3 to K14, K9b, R1, R3, N1 to N4, N9b, N10, N13
to N16); `invalid command name "wviewer::tab_work"` in K1, N6 to N9 (see Gaps); the missing
procs in A1 to A5; A6 by its sentence; L1 and L2 with the session log.

Two earlier red runs, kept: the suite's first 28 rows (`red_display.txt`: `24 FAILED (4
passed)`); and one that STOPPED at row R1 (`red2_display.txt`, `red2_logdir.txt`: `19
FAILED (1 passed)`, `20 FAILED (1 passed)`, `FATAL-ERR: invalid command name
"wviewer::lbl_close_tab_title"`): the suite called the new proc for the box's title. Rows
R1 now carry the title as text, and the red run was made again (`red3_*`, above).

Controls on the repaired code with one line taken out (run through `gated_xschem.sh`, the
whole output kept in `/home/analog/gbs15/R15/D/ctl_noraise.txt`, `ctl_notie.txt`):
- without the box's `raise`: D2306-N13 red (`Close tab` and `Cancel` are not what is on the
  screen under the ASE-L session window), all others green;
- without `wviewer::form_tie`: D2306-N1 red (not tied) and D2306-N16 red (after a run's
  plot the buttons are not in view), all others green.

### What ran, with the verdict lines

Every start behind the guard, one at a time, `nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, TMPDIR my
own folder; a private Xvfb, 1920x1080x24, openbox. The files are in
`/home/analog/gbs15/R15/D/`.

THE SUITE, after the last change of any file (`tail.log`, 05:58):
- the display: `PASS | test_wave_close_tab_asks_2306 run 1/1 RESULT: ALL PASS (40 checks)`;
  `skip: D2306-L1`, `skip: D2306-L2` (they read the session log);
- `--nogui`: `RESULT: ALL PASS (6 checks)`; one skip line (groups K, R, N and L need a
  display);
- `--logdir`: `RESULT: ALL PASS (42 checks)`, no skip;
- the display at 1366x768 (`AUDIT_SCREEN=1366x768x24`): `RESULT: ALL PASS (40 checks)`
  (`fin_1366.txt`, 05:31). It started within seconds of the edit that put the title into
  rows R1 as text: which of the two texts of the suite it read I cannot say (on the
  repaired code the two do the same).

THE FAMILY AND THE FENCES, 05:31 to 05:55 and, with the session log, 06:05 to 06:24
(`fam_nogui.txt`, `fam_display.txt`, `fam_logdir.txt`: one `DONE` line a suite with its verdict line, then its FAIL and skip
lines). The lists (`list_nogui.txt`, `list_display.txt`) hold every `test_wave_*` suite
registered in `hcases` (and four that are in `dcases` only) and every one registered in
`dcases` (`tclsh /home/analog/gbs15/R15/D/cnt.tcl` compares them with
`tests/run_regression.tcl`: none registered is missing), and with them
`test_ase_viewer_keys_2220`,
`test_run_keyboard_stays_2121`, `test_form_stays_above_2272`,
`test_ase_plot_difference_1727`, `test_calc_plot`, `test_close_other_window_1720`,
`test_status_label_follows_tab_2079`, `test_tab_back_rows_rule_2138`, and the fences
`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
`test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_ase_simchoice_1395`,
`test_fluid_capture_1817`, `test_no_untitled_litter`.
- `--nogui`, 89 suites: 85 `PASS`; 3 that `run_suites.sh --nogui` does not start (`RESULT:
  0/0 runs passed (1 skipped)`: `test_wave_viewer_geometry`, `test_calc_plot`,
  `test_close_other_window_1720`); 1 `FAIL`, MINE: `test_startup_quiz` row A9, `1 FAILED
  (793 passed)`: the new question's explanation was 465 characters (the bank allows 420)
  and its first option 118 (110). Both shortened; the suite again, last: `ALL PASS (794
  checks)` (`end_quiz_nogui.txt`).
- the display, 88 suites: 88 `PASS`, no FAIL line; `test_startup_quiz` `ALL PASS (879
  checks)` (after the shortening).
- `--logdir`, the display's 88 suites: 88 `PASS`, no FAIL line (`test_wave_tabs` 176,
  `test_wave_viewer` 538, the new suite 42, `test_startup_quiz` 879, `test_issue_stamp`
  102, `test_home_isolation` 123, `test_form_stays_above_2272` 51,
  `test_run_keyboard_stays_2121` 32, `test_ase_viewer_keys_2220` 16). This run was the
  last of all, after every change of a file the suites read.
- the fences, `--nogui` / the display: `test_issue_stamp` 102 / 102, `test_home_isolation`
  123 / 123, `test_registered_banner_1626` 10 / 10, `test_no_untitled_litter` 30 / 31,
  `test_ase_saved_results_1705` 85 / 98, `test_ase_simchoice_1395` 31 / 31,
  `test_fluid_capture_1817` `ALL PASS` on both (it prints no count). After the last change
  (the quiz bank) once more, `--nogui`: `test_issue_stamp` `ALL PASS (102 checks)`,
  `test_home_isolation` `ALL PASS (123 checks)`.
- No `TIMEOUT`, no `NORESULT`, no `CRASH` line on any arm.

NOT RUN: `test_wave_markers` (in neither list of `tests/run_regression.tcl`; the tree's
CLAUDE.md says it times out under `run_suites.sh`, issue 1488); `test_wave_sigbrowser` on
the display and with `--logdir` (it is in `hcases` only); the full regression (the brief
forbids it).

ORDER, said plainly. The viewer file's last change (a comment line folded) was at 04:12,
before every run above. The suite's last change (the title as text in rows R1) was at
05:31, after the first three green runs of that minute (`fin_display.txt` 40,
`fin_nogui.txt` 6, `fin_logdir.txt` 42) and before the family: the three arms were run
again at 05:58 (the lines above). The quiz bank's last change was at 05:35, after the
family's `--nogui` run of the quiz suite and before its display run. The issue file's
last change (two sentences of prose, 06:04) was before the `--logdir` family, whose
`test_issue_stamp` read it; `tclsh tests/headless/issue_stamp.tcl` after it: `ISSUE-STAMP:
ok (0 problems)`. Only this receipt changed after the last run.

`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15d`: terminators 2, `hcases`
and `dcases` each end at `test_no_untitled_litter`, no entry twice, the quiz bank complete,
no id twice.

### In the user's form (rehearsal, real keys and real clicks)

`/home/analog/gbs15/R15/D/reh/` (`run.sh`, `sc/d1.tcl`, `logs/d1_1920.txt`,
`logs/d1_1366.txt`, pictures in `shots/`). The two logs are of 06:00 and 06:02, ON THE
FINAL CODE (the runs made before the hold were on the code before the last edit of
`wviewer::close_tab_answer`, so both sizes were driven again and wrote over the older
logs; they read the same). The user's start line from my copy, a copy of
the user's settings (the kept copy `/home/analog/gbs15/R9/C/reh/home0/.xschem`), the Tip
of the day on and closed with a real click, a private Xvfb with openbox, 1920x1080 and
1366x768. Both sizes: no `PROBE-ERR`, no `BGERROR`; every box whole on the screen, both
buttons in view (seven boxes a run); the box 461x199 with its frame (470 wide for
`2 waveforms`), at 311,359 over a Waveforms window of 960x918 at 61,113 on 1920x1080, at
173,271 over 683x652 on 1366x768. The steps and what was read:
- `2s` the card's own state (the keyboard where the run left it, the pointer moved onto
  the plot, nothing clicked): Ctrl-n, a waveform added, Ctrl-w: the box, the active window
  `Close Tab?`, Tk's keyboard on `Cancel`; Return: no box, two tabs, the keyboard and the
  active window as before the key; Ctrl-g twice switches the grid and back; Ctrl-w and a
  real click on `Close tab`: one tab, `wviewer::close_tab 2 <session>` in the Command
  window, the keyboard as before the key.
- `3` one tab, Ctrl-w: no box, `wviewer: only one tab - nothing to close`.
- `4` Ctrl-n, Ctrl-w on the empty tab: no box, closed.
- `5`, `6` the keyboard in the Waveforms window (a real click on the plot): the box;
  Return, then Escape: the tab stays, the keyboard back on the plot.
- `7` a real click on the sheet, then the pointer moved onto the plot: THE KEYBOARD FOLLOWS
  THE POINTER onto the plot (the product's rule between its canvases, older); Ctrl-w then
  asks from the viewer. The state "keyboard on the sheet, pointer over the plot" is the one
  a run's plot leaves (`2s`), not one a pointer move makes.
- `8` `Close tab` clicked, then `u`: one tab, `wviewer: nothing to undo`.
- `9` the first tab, as `Load State` and the run's end left it: `{2 0 0}`; with a second
  tab open, Ctrl-w there ASKS (`It holds 2 waveforms ...`). See "Decisions", O2.
- After the run the keyboard was on the sheet in five of seven runs (all four at
  1920x1080, one of three at 1366x768) and on the Waveforms window itself in two (the
  first and the third at 1366x768, the third being the kept log); the door took the key
  in both, and Return gave the keyboard back to where it had been.

NOT DRIVEN in the user's form, door by door (COMMON point 121):
- the waveform "added by hand" was added by the command the Add Trace form runs
  (`wviewer::add_trace`), not through the form, the Signal Browser or a Direct Plot;
- no marker was placed in the user's form (the suite's marker is made with `xschem
  graph_marker add_at`, not with the key `m`);
- Session > `Load State`: the entry invoked, the list row by a generated click, `OK`
  invoked; Tools > `Launch ASE-L` and Simulation > `Netlist and Run` invoked by label;
- the box dragged short, the session window minimized or lying over the box's place, a
  run ending under the box, a second press, the tab changed or gone under the box: the
  suite's fixture only (generated keys and clicks there, real keys in rows D2306-R);
- the user's own screen (a Windows X server), any window manager but openbox;
- two Waveforms windows (a second ASE-L session), a campaign under way, the editor with
  separate windows, a state loaded while the box is up, a line typed in the Command window
  while the box is up (the box waits in no loop; read, not driven).

### States beside the item that were tried (the suite, a display)

A second and a third tab; the keyboard on the sheet, on the plot, on the Waveforms window
itself, on the ASE-L session window; the engine's key entry; the session window minimized;
the session window over the middle of the Waveforms window; a run started and ended under
the box; a second Ctrl-w under the box; the tab changed, closed, or put behind another
under the box; the Waveforms window closed under the box; one tab; no display; the session
log on. Undo: `u`, Shift-U, `u` after Cancel walk the one strip step; `u` twice after
`Close tab` brings no tab back; ask and Cancel push no undo step (row K6).

### An older file

No stored or typed value is read differently. A state saved before the change loads as it
did; what its tabs hold is counted by the marks they carry (Limits of the issue; O2).
A session log written before the change replays as it did: `wviewer::close_tab <id>
<session>` asks nothing (row N4), and the line the box's `Close tab` writes is that line
(row L2).

### COMMON points 119 and 120

- 119 ("the only one"): `wviewer::close_tab_ask` reads `wviewer::tab_count <session>`, the
  number of tab records of THAT Waveforms window, the count `wviewer::close_tab` refuses
  on; it holds nothing else (row N9: one tab with an expression, no box).
- 120: the new code reads no pointer place. The door that decides whose key it is
  (`wviewer::foreign_key`, not changed) asks Tk where the pointer is (`winfo pointerxy`);
  the box's place is worked out from its window's place and size.

## Decisions that are the user's

Authority: the user answered OK on the page's card
`look-ctrl-w-over-the-waveforms-plot-closes-its-tab-unasked` on 14 December, and on no
other thing below. O1 is the brief's own narrowing ("at the key's door only"); O2, O3 and
every CONFIRM line are choices I made where the card's words do not reach. None is the
user's ruling: the issue file words them as the prompt asks ("built on the driver's
recommendation, under the user's standing delegation, open for the user on the decisions
page"), and the driver decides whether that sentence is true of O2 and O3 (see the last
section).

OPEN (a designer notices; the narrower reading is built):
- **O1 File > `Close Tab` asks nothing.** Built: only the key asks (the brief: "ONE box at
  the key's door only"). The other: the menu entry asks the same question. Row N5 pins
  today's behaviour.
- **O2 a tab restored by `Load State` asks when its saved waveforms are not ASE-L's own.**
  Measured in the user's form: the first tab of `ngspice_state1` holds two such waveforms,
  before and after a run; with a second tab open Ctrl-w there asks. Built: the marks
  decide. The other: a tab unchanged since the state was loaded does not ask.
- **O3 an expression ASE-L's own plot made does not ask.** Built: by the card's reason
  ("work a new plot does not give back"). The other: every expression asks.

CONFIRM (a choice made to build at all, one line each; COMMON point 115):
- the title `Close Tab?`; the sentence `Close tab '<name>'? / It holds <counts> that a plot
  at a run's end does not make again. A closed tab cannot be brought back (u does not undo
  a close).`; the name in the viewer's own quotes. Other: the look's draft words.
- the counts name waveforms, expressions and markers apart. Other: one count.
- `Close tab` left, `Cancel` right; `Cancel` holds the keyboard and is the default button;
  Return answers the button with the keyboard, Escape and the corner answer Cancel.
  Other: `Close tab` as the default (one Return closes).
- not modal, no grab, no wait. Other: a modal box (a grab stops the viewer and every key).
- its place: centred over the Waveforms window, a third down, whole on the screen, raised
  once. Other: beside the window, as the three forms (`wviewer::form_place`).
- under the box: a changed tab is asked about again; a tab that is gone closes nothing and
  says one sentence; the box of a tab closed by another road stays up until answered.
  Other: take the box down when its tab goes or changes.
- `Close tab` closes the tab the box names also when another tab is in front.
- the keyboard goes back to the widget that held it when the box came up, only when the
  box holds it at the answer. Other: always to the plot.
- the cursors, a zoom, a typed axis range, the undo list do not ask (the card's three).
- where no window can ask the door closes nothing and says one sentence.
- the tip's topic `Waveform viewer tabs` (new); one sentence in the user guide's key table.

## Gaps I know of

- `doc/claude/TEST_LESSONS.md`: I read section 3 (Tk and event traps) whole and the last
  twelve bullets of section 5 (from "A fixture that plants a file" to the section's end);
  sections 1, 2, 4, 6, 7 and the rest of 5 I did NOT read (the file is 3662 lines). Said
  plainly: the prompt asked for the whole file.
- The rows of group K and N use generated keys and clicks on the suite's fixture; real
  keys are rows D2306-R (three rows) and the rehearsal.
- D2306-A6 (no display) stands on a state written into the viewer's tables by the row: no
  Waveforms window exists without a display, so that arm of `wviewer::close_tab_ask` is
  reached by no key. On the unrepaired file the row is red by its sentence only (the tab is
  not closed there either: the context switch fails).
- Rows K1, N8 and N9 are controls of today's behaviour; on the unrepaired file they are
  red only because they read `wviewer::tab_work`, which is not there. Rows N6 and N7 read
  it too, beside their own reason (no box).
- Rows K2, N5, N11, N12 and R2 were never seen red (controls; listed under the red runs).
  No control was run that makes N11 red (a box that outlives its window).
- The no-display arm runs group A only (six rows): everything about the box needs a
  window.
- The rehearsal in the user's form does not reach the last edit of
  `wviewer::close_tab_answer` (the tab changed and one tab left under the box): that is
  row D2306-N9b, on the suite's fixture, with generated clicks.
- The marker row places its marker with `xschem graph_marker add_at`, not with the key.
- What was not driven in the user's form is listed above.

## Findings

### F1 LOW, older, beside the item: where the keyboard is after a run's plot differs between runs at 1366x768
In the user's form at 1366x768 the keyboard after Simulation > `Netlist and Run` was on the
Waveforms window itself (`.x1`) in the first and the third run and on the sheet (`.drw`)
in the second; at 1920x1080 on the sheet in all four (`reh/logs/d1_1366.txt` is the third
run's; the first two were written over: their figures are in this receipt only). Issue 2272's file and
`TEST_LESSONS.md` section 3 describe the same thing. Not cured; the door took Ctrl-w in
both states.

## Join (for part 2, and for the driver)

- `wviewer::forms_up <window>` now also lists `<window>.wvclosetab` while the box is up
  (it is tied with `wviewer::form_tie`, which is what keeps it on the screen at a plot:
  control `ctl_notie.txt`). A rule of part 2 that counts "a form of the same window that
  is up" (`wviewer::form_place`) must say whether the box counts; the box does not call
  `wviewer::form_place`.
- For Ctrl-q: `wviewer::tab_work [wviewer::tab_graphs <session> <id>]` per tab record
  (`wviewer::tab_records`) is the rule; `wviewer::close_tab_words` words one tab.
  `wviewer::close_window_at` is untouched; row D2306-A5 counts `close_tab_ask` in its body
  as 0 and must be turned if part 2 calls that proc by name there.
- The quiz topic `Waveform viewer tabs` holds one question.
- `tests/run_regression.tcl`: one new line in each list, before
  `"headless/test_no_untitled_litter"]`.
- Neighbours: nothing of item E's (`close_without_a_word`, `tab_runs_under_way`,
  `ase::ui::runquit_ask`) is called or changed.

## What I searched before building (COMMON point 76)

`/usr/bin/grep -rln 'viewer_keys_focus_elsewhere' doc/claude/issues` (issue 2220 names it;
the entry is open in `tests/headless/owed.sh show`, read only, and is not touched);
`/usr/bin/grep -rlni 'close_tab\|closes its tab' doc/claude/issues` (issues 2292, 1922,
1979: none keeps a question about a close of a viewer tab);
`doc/claude/specs/waveform_viewer_tabs.md` D9 and D9a (the user's ruling of 3 August: one
tab, Ctrl-W does nothing: kept, row N9). No question the user kept by name covers the box.

## Files changed

`git -C /home/analog/g15d status --short` at the end (nothing committed, no stash, HEAD
`ee873322f`):
- ` M src/wave_viewer.tcl`: `wviewer::close_tab_at` and the eight new procs after
  `wviewer::close_tab`. The repaired file is also kept as
  `/home/analog/gbs15/R15/D/wave_viewer.after.tcl`, the file of `ee873322f` as
  `wave_viewer.before.tcl` beside it.
- ` M src/startup_quiz_bank.tcl`: the one new question.
- ` M doc/waveform_viewer_guide.html`: one sentence in the Ctrl-W row.
- ` M tests/run_regression.tcl`: one line in `hcases`, one in `dcases`.
- `?? tests/headless/test_wave_close_tab_asks_2306.tcl`: the suite.
- `?? doc/claude/issues/2306-waveform-viewer-ctrl-w-asks-before-it-closes-a-tab-that-holds-hand-work.md`
- `?? doc/claude/left_1915_batch/receipts/R15-D-fix.md`: this file.

`doc/claude/issues/NUMBERING.md` is NOT changed: the numbers 2306 and 2307 were given to
the item by the driver, and I recorded neither. The driver records them at the landing.

## About my own runs

- THE CLOCK. Started 03:23:25, handed back at about 06:28. In between the guard's hold
  (`/home/analog/gbs15/R14/HOLD`, a whole regression of another tree alone) from 04:00:14
  to about 05:28:37, 88 minutes. In the hold I started nothing; I wrote the issue file and
  this receipt's draft and made four small edits (the tail of `wviewer::close_tab_answer`
  and row N9b; a folded comment line; row K3's name; the quiz explanation). Outside the
  hold: about 37 minutes before it and about 58 after it, of which the runs of the family
  on three arms, asked for at the end, took about 45.
- THE GUARD WAITED: `ok_to_run: waited 4680 s` once (the hold: my queue stood in it from
  04:11:07 and made its first start at about 05:29), `waited 60 s` once (load, in the
  display family). Nothing printed before the hold.
- ONE BACKGROUND TASK AT A TIME. The harness moves a command that runs over 180 s to the
  background, so the runs after the hold were two queues, each one background task with
  one start at a time inside it and the guard before every start:
  `/home/analog/gbs15/R15/D/all.sh` (record `all.log`) and `tail.sh` (`tail.log`), and
  after them the family with `--logdir` as a third (`fam.sh`, its end in `tail.log`). I
  waited on their record files with bounded waits of under three minutes.
- TWO TASKS OF MY OWN I ENDED with the harness's TaskStop, both while they stood in the
  guard during the hold, no xschem started by either: `b40an22lb` (a family run started
  just as the hold began) and `bjc4wbjft` (the first `all.sh`, ended to change it so that
  the unrepaired file is in `src/` only while one red run runs). No `kill`, `pkill` or
  `killall` was run.
- THE UNREPAIRED FILE was in `src/` only inside a red run or the one rehearsal on it, and
  `cmp` says the repaired file is there now (same as the kept copy; last compared 05:59,
  and no run since has changed it).
- `/tmp/Xschem.log*`: the newest at my start was `/tmp/Xschem.log.5` of 14 December
  15:29:00; at the end the same. None is mine.
- Autosave files (`*~.sch`, `*~.sym`) in the copy outside `tests/headless/.scratch`: 0 at
  the start, 0 at the end.
- `/tmp/xschem_emergencysave_*` dated since my start (read only, none touched): 97
  folders of 04:50 to 04:54, all inside the hold, when no run of mine was under way; and
  10 folders of 06:20:25 to 06:20:30, of cells `blk` and `tb`. At that time my
  `--logdir` family was inside `test_ase_plot_difference_1727` (75 suites done at
  06:20:19, 84 at 06:23:15), which has no cell of those names; the one suite of my lists
  that has them (`test_status_label_follows_tab_2079`, three places later in the list)
  left none on the display arm either, and none is dated after 06:20:30. Other copies
  (`/home/analog/g15c`, `/home/analog/g15e`) were running suites then. By that reading
  the ten are not mine; I cannot prove it beyond the times and the names.
- `/home/analog/t15/d` (my TMPDIR): my rehearsals wrote eight session logs there
  (`Xschem.log`, `Xschem.log.1` to `Xschem.log.7`); removed by their full paths; the
  folder is empty.
- `/home/analog/gbs15/R15/D/` keeps 71M: the run records, the two queue scripts, the two
  copies of the viewer file, and `reh/` (the rehearsal's launcher, probe, logs, pictures
  and its throwaway home, a copy of the kept copy of the user's settings with the run's
  results in it). Nothing of it is in the copy. The driver may remove the folder.
- No permission check refused anything.

## What the driver must decide

- O1, O2, O3 above are open cards for the user's page; the CONFIRM lines are cards the
  user can overrule.
- O2 is the one a designer meets first: on the user's own `ngspice_state1` the first tab
  asks at Ctrl-w (with a second tab open) right after `Load State`.
- Whether the issue file may word O2 and O3 as "built on the driver's recommendation": they
  are my readings of the card, not yet the driver's.
- Issue 2307 is not used by part 1 (it is part 2's). `NUMBERING.md` is not changed.
- `doc/claude/TEST_LESSONS.md` was read in part only (Gaps): whether the second reader
  reads the rest against the suite.
- F1 (LOW, older): whether it gets an issue of its own.
