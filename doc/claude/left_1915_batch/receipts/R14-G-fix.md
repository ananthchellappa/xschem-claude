# R14-G: boxes and the two places a command is typed (issues 2267 and 2269; number 2268 not used)

Item G of the third batch of the twelfth round, built in `/home/analog/g14g` on `c81bc62c2`.
Tcl and tests only; nothing committed; no `make` (no C file changed).

**This receipt has two parts.** The first cut (everything down to `## The repair pass`) is
left as its builder wrote it; where the two differ, **`## The repair pass` and `## Join` say
the last state** (the second reader's findings F1 to F9 and the driver's rulings R1 to R8 on
them came between).

**Procs changed or added (`src/xschem.tcl`), by full name, the last state**

- added: `::redef_puts_back` (issue 2267, the one rule for `puts`); `::tclcmd_under_way`,
  `::tclcmd_box_up`, `::tclcmd_held`, `::tclcmd_say`, `::tclcmd_close`, `::tclcmd_escape`
  (issue 2267); `::box_text_lines`, `::box_text_scrolls` (issue 2269)
- changed: `::redef_puts` (it notes each door and what the door outside it had gathered),
  `::xschem_getdata` (the command port: its two `rename` lines became the call of
  `redef_puts_back`, and its answer is what that call gives), `::tclcmd_ok_button` (the guard
  at its head; the flag up and down round its `catch {uplevel #0 $tclcmd_txt} tclcmd_cmd`,
  which stands as it was; its two `rename` lines became the call of `redef_puts_back`;
  `tclcmd_puts` is a variable of its own there; it writes into the pane only where the pane
  is there), `::tclcmd` (under way: the same dialog raised, the box above it; the `Close`
  button's command; a `wm protocol` line; the Escape binding), `::alert_` (one line: the
  call of `box_text_scrolls`), `::ask_save` (one line: the same call)
- NOT changed: `::ask_save_key`, `::ask_save_key_up`, `::ask_save_kbd_in_text`,
  `::ask_save_kbd_back`, `::dialog_minsize_floor`, `::place_inside_screen`,
  `::replay_unsaved_ask` and every `replay_*` proc, and everything of `src/ciw.tcl`
  (`ciw_exec` is read, not changed)

No C function changed.

## Cards

| card | verdict | where |
|---|---|---|
| `execute-tcl-dialog-loses-puts-under-a-box` (D118) | **built** | issue 2267 |
| `replay-question-with-the-cursor-in-the-command-line` (D108) | **NOT built, by the ruling's own stop** | below; number 2268 is not used |
| `a-question-box-whose-text-is-taller-than-the-screen-keeps-its-buttons-in-view` (O33) | **built** | issue 2269 |
| `one-red-check-in-the-regression-with-the-repair-run-again` (D196) | **built** (test only) | below; no issue file of mine (number 2275 is item J's) |

## What is built

### D118, issue 2267: Tools > `Execute TCL command`

**Today, measured first** (the code before, `XSCHEM=/home/analog/g13trunk/src/xschem`, the new
suite on the display arm, `G/red_2267_display.log`): an unsaved edit, `xschem clear schematic`
in the dialog, Shift+Return: the box `Ask Save` comes, the keyboard stays in `.tclcmd.t.t`.

- A second Shift+Return, then Cancel: the background error `can't rename "::tcl::puts":
  command doesn't exist`; `info commands ::puts` and `::tcl::puts` both empty (row D1). The
  next `Evaluate` raises `can't rename "puts": command doesn't exist` and its file is not
  made (row D2); a script `open ... w ; puts $f hello ; close $f` raises and leaves the file
  at 0 bytes (row D3). The same with keys made by the X server (row K1).
- Escape at the box: the dialog is gone, the box stays (it had to be clicked away), then
  `invalid command name ".tclcmd.r.r"` (row D5); the same at a two-button box (row D5b).
- At a question of `alert_` (no grab): `Evaluate` again evaluated again, `Close` destroyed
  the dialog, the end was the same background error and `puts` gone (row D6).

The card's `Today` holds. The card's example is `xschem load`, which asks where a person
typed it in a session not started with `--pipe` (`typed_load_asks()`); a suite's session is
started with `--pipe`, so the rows drive `xschem clear schematic`, which asks in both, and
row D1b stands as a hand (`::cli_opt_pipe 0` for its own length) and types the card's line.

**Cause**: `tclcmd_ok_button` is entered a second time while its first call waits in the
box; `redef_puts` does nothing the second time, the second call's two `rename` lines give the
real `puts` back, and the first call's `rename puts {}` then deletes it.

**Built**: a flag of the dialog's own, `::tclcmd_eval_under_way`, up for exactly the time of
the `catch {uplevel #0 $tclcmd_txt}` (an error included). While it is up:

| door | what it does now |
|---|---|
| `Evaluate`, Shift+Return | nothing evaluated, `puts` and the text untouched; the pane says `A command of this dialog is still under way (a box may be waiting for its answer): answer it first. Nothing was evaluated.` |
| `Close`, the window's corner, Tools > `Execute TCL command` again | the same dialog stays; the pane says `... answer it first. The dialog stays open.` |
| Escape, a box `.dialog` up | handed to that box's own Escape binding (Cancel at `save file?`); the dialog stays and says nothing |
| Escape, no such box up (a question of `alert_`, a two-button `Ask Save`) | as `Close`: stays, the sentence |

With nothing under way every door is as it was (rows D7a, D7b), the corner included: it
closes WITHOUT keeping the text, as before (it never ran the `Close` button's command).

### O33, issue 2269: a question box taller than the screen

`alert_` and `ask_save` each call `box_text_scrolls <box> <its label>` once the box is packed
and has its place, before `place_inside_screen`. A box that fits (`box_text_lines` answers
0) is not touched. A box whose height, with what is drawn round it, passes the room's height
gets a field `<box>.tall` (a `text` with the label's text, font and colours, word wrap,
read-only, and a `scrollbar`) in the label's place in the packing order; the label stays as
an unseen child, so `.alert.l1 cget -text` and `.dialog.l1 cget -text` answer as before (the
suites read the box's words there). The field's height is the lines that fit into
`room - top - frame - task bar` (`screen_frame`, the margins of issue 1955) less what the
box holds beside its text. Page Up, Page Down, Up and Down are bound on the box.

**Which boxes go through it**: every call of `alert_` (an alert with `OK`, a Yes/No question:
File > Reload, `Overwrite <file>?`, `... does not seem to be an xschem file`, the engine's
messages given with `nowait`) and every call of `ask_save` (`Ask Save` with or without
`Cancel`; the boxes made from it under another title: `Replay action log`, the question
about a cell's own schematic, the question about another tab's save).

**The floor** (the driver's point 10): `alert_` calls `dialog_minsize_floor .alert` after my
line, as before, so the smallest size of a tall box is what it THEN asks for (the box with
its field). `ask_save` keeps `wm minsize .dialog 360 110` (issue 2096) in both cases.

### D196 (test only): rows K7 and K9 of `test_replayed_quit_box_takes_keyboard_2227`

Both rows read `focus -displayof .` at once after the box had gone. They now call
`kbd_back <row> <widget>`: a loop on `update` with a deadline of 3000 ms that answers as soon
as the keyboard is in the expected widget, and at the deadline prints `say: <row> gave up
after 3000 ms: the keyboard was in {<widget>}, not in {<widget>}` and answers the widget it
found, so the row is red and names it. What the rows expect is unchanged (D108 is not
built). The suite carries its own control (two environment switches, off by default):
`T_2227_KBD_LATE=<ms>` (the box does not give the keyboard back as it goes; it goes to the
sheet and comes back `<ms>` later) and `T_2227_READ_AT_ONCE=1` (the old reading).
`doc/claude/TEST_LESSONS.md`, section 5, the flake's entry, says so.

### D108: NOT built (the ruling's own stop), number 2268 not used

The driver's point 1 (`/home/analog/gbs15/R14/rulings14_plan.md`) builds one exception to
issue 2227's rule, the box `Replay action log` raised by a line entered in the Command
window, and stops it where "a letter is an accelerator of `Yes` there". **It is**: `ask_save`
binds `y` to `Yes` and `n` to `No` for every box it makes (`bind .dialog <y> {ask_save_key
.dialog.f1.b1 %K %t %s}`), the replay's box included. Measured on this copy: row `A6` of
`test_replay_door_asks_once_over_unsaved_work_2240` ("YES (the key `y`): the replay runs")
at the menu's door, where the box has the keyboard; green on the display and `--logdir`
arms (a `skip:` on `--nogui`: the row needs the box; table below).
With the keyboard in that box a hand typing on in the Command window (any line with a `y`)
would start the replay over the unsaved work. So nothing is built: the box is as it was, the
rows R1 to R6 of the suite of issue 2227 and W3, W4 of the suite of issue 2240 hold today's
behaviour, and rows K7 and K9 expect what they expected. The open card is under "Decisions
that are the user's".

What a second Return does today, measured by the registered rows on this copy (not new
rows): at the replay's box raised by a typed line, and at an `Ask Save` box raised by a
typed line, the keyboard stays in the Command window's line; a second Return there carries
out nothing and the Command window says `A command is still under way (a box may be waiting
for its answer): answer it first. This line was not carried out.` (rows W1 to W4 of the 2240
suite; rows R1 to R5 of the 2227 suite hold the `Ask Save` box unanswered with real keys).

## Rows, and how each was seen red

Every start: from the root of `/home/analog/g14g`, behind `ok_to_run.sh`, at `nice -n 15
ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir]
<suite>` (a private Xvfb with openbox, 1920x1080 unless `AUDIT_SCREEN` says otherwise), one
at a time (`/home/analog/gbs15/R14/G/runs.sh`). "The code before" is the same suite file of
this copy started with `XSCHEM=/home/analog/g13trunk/src/xschem`. Verdict lines:
`/home/analog/gbs15/R14/G/*.log`; whole outputs: `/home/analog/gbs15/R14/G/out/`.

**`test_execute_tcl_dialog_one_press_at_a_time_2267` (new; display only)**

| row | on the code before (`red1.log`, `--logdir`) | this copy |
|---|---|---|
| D1 the road, a second Shift+Return while `save file?` waits, Cancel, `u`, `U` | RED: `can't rename "::tcl::puts": command doesn't exist`; `puts` and `::tcl::puts` both gone | green |
| D2 the next press writes a file with `puts` | RED: no file, `can't rename "puts": command doesn't exist` | green |
| D3 a script of the session writes a file with `puts` | RED: catch code 1, the file at 0 bytes | green |
| D5 Escape while the box waits | RED: the dialog gone under the box, `invalid command name ".tclcmd.r.r"` | green |
| D1b the card's line `xschem load <file>` typed as a person (`::cli_opt_pipe 0`), second press, Escape | RED: the dialog gone under the box, `puts` gone | green |
| D5b Escape at a two-button `Ask Save` box | RED: the dialog gone, the same background error | green |
| D6 a question of `alert_`: `Evaluate`, `Close`, the corner, the menu's entry, Escape, a Command window line | RED: `Close` destroyed the dialog, `puts` gone | green |
| D6b Escape at such a question (it has the keyboard): No, the dialog stays | green (control) | green |
| D7a, D7b nothing under way: two presses evaluate twice; `Close`, Escape, the corner, the menu as before | green (controls) | green |
| D8 a Command window line under way, the dialog's `Evaluate` meanwhile | green (control) | green |
| L1 the session's log: refused presses write no line (`--logdir`; a `skip:` elsewhere) | RED: `# declined: xschem clear schematic` three times for one road | green |
| K1 the road with keys made by the X server (`real_keys.py`) | RED: as D1 and D5 | green |

Code before: `9 FAILED (4 passed)` on `--logdir` (20:41), and `6 FAILED (3 passed)` in the
suite's first shape on the display arm (18:31, `red_2267_display.log`).

**`test_tall_question_box_scrolls_2269` (new; both lists)**

| row | on the code before (`red1.log`, `red2.log`, display) | this copy |
|---|---|---|
| P1 `box_text_lines`, the arithmetic (both arms) | RED: `invalid command name "box_text_lines"` (the proc is new) | green |
| A-1024x600, A-1366x768, A-1920x1080 a Yes/No question of 150 lines | RED: `tall 0 inside 0 buttons {0 0}` | green |
| E-<room> the same, the keyboard in the text field, Escape is No | RED: the same reading | green |
| S-<room> the box `Ask Save` with 150 lines | RED: `tall 0 inside 0 buttons {0 0 0}` | green |
| S2 that box dragged to a height of 260: buttons whole, the field shorter | RED: `bad window path name ".dialog.tall.t"` | green |
| F1, F2 boxes that fit are as they were | green (controls) | green |
| F3 an alert with `OK` alone and 150 lines | RED: `tall 0 inside 0 buttons 0` | green |

Code before: `12 FAILED (2 passed)` (20:56). The rooms of 1024x600 and 1366x768 are made on
the 1920x1080 screen by standing in for `screen_room`, and each was also run FOR REAL
(`AUDIT_SCREEN=1366x768x24`: 11 rows green, the three of the 1920x1080 room a `skip:`;
`AUDIT_SCREEN=1024x600x24`: 8 rows green, the six of the two larger rooms a `skip:`).
Pictures of each box at each real size: `/home/analog/gbs15/R14/G/shots/` (`A-`, `E-`, `S-`,
`S2-`, `F1-`, `F2-`, `F3-` with the screen's size in the name). I looked at
`A-1024x600-1024x600.png`, `S-1366x768-1366x768.png`, `S2-1024x600.png` and `F1-1024x600.png`:
the field with its scrollbar, the buttons whole under it, the short box as it always was.

**D196, rows K7 and K9 of `test_replayed_quit_box_takes_keyboard_2227`: the wait can fail**

| run (display arm, `d196.log`) | verdict |
|---|---|
| as registered | 16 rows green |
| `T_2227_KBD_LATE=600` (the keyboard comes back 600 ms late) | 16 rows green: the wait waits |
| `T_2227_KBD_LATE=600 T_2227_READ_AT_ONCE=1` (the old reading) | K7 and K9 RED (`.drw` read, the Library Manager's list expected): the old shape was the flake's |
| `T_2227_KBD_LATE=9000` (never back within the bound) | K7 and K9 RED, and the suite prints `say: K7 gave up after 3000 ms: the keyboard was in {.drw}, not in {.libmgr.pw.lib.lb}` (and the same for K9; read through the raw launcher, `d196_late9000_raw.log`: `run_suites.sh` shows `FAIL:` and `skip:` lines only) |

**The three suites of this item on the three arms (this copy)**

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_execute_tcl_dialog_one_press_at_a_time_2267` | PASS 0 (one `skip:` naming every row: no display) | PASS 12 (`skip: L1`, no session log) | PASS 13 |
| `test_tall_question_box_scrolls_2269` | PASS 1 (`skip:` naming the rows of the boxes) | PASS 14 | PASS 14 |
| `test_replayed_quit_box_takes_keyboard_2227` | PASS 0 (`skip:` naming every row) | PASS 16 | PASS 16 |

Also: the suite of 2267 at `AUDIT_SCREEN=1024x600x24` (display, 12 green) and at
`AUDIT_SCREEN=1366x768x24` (`--logdir`, 13 green); both new suites started as the gate
starts a case, from `tests/` with `--logdir <folder>` through `gated_xschem.sh`: 13 and 14
green, and no file in the copy newer than the start (`find -newer`, outside `.git`).

**The family (this copy, 20:49 to 20:56, `family.log`)**

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_replay_door_asks_once_over_unsaved_work_2240` | PASS 7 | PASS 42 | PASS 52 |
| `test_typed_replay_asks_at_quit_line_2229` | PASS 4 | PASS 20 | PASS 21 |
| `test_ciw` (not registered) | NORESULT (exit 0, no verdict line) | NORESULT (exit 0, no verdict line) | PASS |
| `test_ciw_puts_capture` (not registered) | NORESULT (exit 0, no verdict line) | NORESULT (exit 1, no verdict line) | NORESULT (exit 0, no verdict line) |
| `test_ciw_interactive_load` | PASS 12 | PASS 12 | PASS 12 |
| `test_quit_asks_first_1978` | PASS 23 | PASS 38 | PASS 38 |
| `test_file_doors_ask_1959` | PASS 16 | PASS 64 | PASS 64 |
| `test_block_beside_bench_question_1961` | PASS 3 | PASS 17 | PASS 17 |
| `test_field_area_follows_screen_2203` | PASS 1 | PASS 7 | PASS 7 |
| `test_key_mark_own_window_2078` | PASS 0 | PASS 36 | PASS 36 |
| `test_descend_doors_1228` | PASS 31 | PASS 33 | PASS 33 |
| `test_arm_need_2239` | PASS 16 | PASS 21 | PASS 21 |
| `test_ask_save_key_pressed_afresh_2035` | PASS 2 | PASS 23 | PASS 23 |
| `test_save_asks_after_another_tabs_save_2096` | PASS 4 | PASS 75 | PASS 84 |
| `test_ask_save_file_gone_2053` | PASS 11 | PASS 12 | PASS 12 |
| `test_count_correction_said_2154` | PASS 17 | PASS 30 | PASS 32 |
| `test_form_frame_in_view_2155` | PASS 9 | PASS 17 | PASS 17 |
| `test_quit_names_the_tab_2104` | PASS 2 | PASS 13 | PASS 13 |
| `test_quit_second_press_2051` | PASS 0 | PASS 17 | PASS 17 |
| `test_action_log_dispatch` | SKIP (it skips itself: no display) | PASS 17 | PASS 17 |
| `test_input_line_inject_1352` | PASS 13 | PASS 58 | PASS 58 |
| `test_export_view_and_selection_2004` | PASS 30 | PASS 73 | PASS 73 |
| `test_form_after_prev_next_2202` | PASS 1 | PASS 12 | PASS 12 |
| `test_limits_line_in_form_2167` | PASS 7 | PASS 36 | PASS 38 |
| `test_replay_chooser_lists_session_logs_2196` | PASS 3 | PASS 7 | PASS 7 |
| `test_drag_abort_backup_1716` | PASS 75 | PASS 113 | PASS 114 |
| `test_key_graph_context` | SKIP (it skips itself: no display) | PASS 75 | PASS 75 |
| `test_waves_gate` | PASS 33 | PASS 42 | PASS 42 |

`test_ciw` and `test_ciw_puts_capture` are not registered and are older scripts that need a
session log folder; see finding F2. Through the raw launcher with `--logdir <folder>`,
`test_ciw_puts_capture` prints `PASS: ciw puts-capture (0 failure(s))` with 10 `ok` lines on
this copy AND on the code before.

Row `A6` of the 2240 suite (the key `y` answers Yes in the box `Replay action log`: the
reason D108 is not built) is among the 42 green rows of its display arm. Rows X1 to X5 of
that suite (the frame walk that reads `tclcmd_ok_button`) are green on the display and
`--logdir` arms.

**The fences (this copy)**

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 |
| `test_startup_quiz` | PASS 737 | PASS 822 | PASS 822 |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | PASS 10 |
| `test_ase_saved_results_1705` | PASS 85 | PASS 98 | PASS 98 |
| `test_selflog_grep_guard` | PASS 392 | PASS 392 | PASS 396 |
| `test_no_untitled_litter` | PASS 28 | PASS 29 | PASS 29 |
| `test_home_isolation` | PASS 123 | PASS 123 | PASS 123 |
| `test_suite_watchdog_1403` | NOT RUN | NOT RUN | NOT RUN |

`test_suite_watchdog_1403` (row `W20h` reads every registered suite for a stall bound) was
queued at 21:11 and never started: the guard held it for the load and then for the hold
`/home/analog/gbs15/R13/HOLD` made at 21:12:16; I ended that queued start with TaskStop at
21:16 and handed back. In its place, a reading by the fence's own code, not a run of it:
`tclsh /home/analog/gbs15/R14/G/w20h_by_tclsh.tcl` takes the procs `wd_loop_verbs` and
`wd_arms_bound` out of the fence's file as they stand and asks them about my two new suites
and the changed one: each reaches the event loop (`vwait`, `update`) and each arms a bound
(`1`: all three source `scratch.tcl`). The gate runs the fence itself.

**`test_registered_banner_1626` was RED ONCE on this copy, for my own suite** (21:01 to
21:03, `fences.log`: `1 FAILED (9 passed)` on the three arms, row `RB2`, naming
`headless/test_execute_tcl_dialog_one_press_at_a_time_2267`): the suite wrote every line,
its banner included, through the command `scratch.tcl` keeps as the real `puts`, and `RB2`
reads a registered suite's text for a `puts` of the banner. Repaired in the suite (its
green banner goes out through `puts` itself, after `heal`); the suite again on the three
arms (0, 12 and 13 rows, `fix1.log`) and the fence again on the three arms (the table's
row, `fix1.log`, `fix2.log`). The lesson is in `doc/claude/TEST_LESSONS.md`, section 3.

Skips of the fences: `test_no_untitled_litter` row `G1` on each arm ("not started by
tests/run_regression.tcl": the gate's own row), and one row of `test_selflog_grep_guard` on
`--nogui` (`X2217-Q3`, no display).

Also, by `tclsh` alone: `tests/headless/issue_stamp.tcl` says `ISSUE-STAMP: ok (0
problems)`; `/home/analog/gbs15/R14/check_lists.tcl /home/analog/g14g` says the two lists
are well formed (no double entry, the last entry of both is `test_no_untitled_litter`) and
the quiz bank complete.

**Skips read**: every `skip:` line of the runs above names rows that need a display (on
`--nogui`) or the session log (on the arms without `--logdir`), or, for the box suite on a
smaller real screen, the rooms larger than that screen. The whole list: `/usr/bin/grep
'skip:' /home/analog/gbs15/R14/G/*.log`.

## Decisions that are the user's

**Open cards (not built, or a sibling left):**

- **G-O1, OPEN (card D108, the replay's question with the cursor in the Command window's
  line).** Not built: in that box the letter `y` answers `Yes`, and the driver's point 1
  stops the card there. Options: `leave` (as today: at the door typed by hand the box
  answers to clicks; recommended while `y` is `Yes`); `no-letters` (this one box loses `y`
  and `n` and takes the keyboard where a typed line raised it; Return and Escape answer
  `No`; a designer who answers `y` at the menu's door today loses that key there);
  `take-it` (the keyboard goes to the box with `y` still `Yes`: a line typed on that holds a
  `y` starts the replay over unsaved work).
- **G-O2, OPEN (issue 2267, Open 5; a sibling by reading, not driven).** The command port
  (`xschem_getdata`) puts `puts` aside through the same `redef_puts`: a line arriving on the
  port while the dialog's text waits at a box, or a second line on the port while the first
  waits, ends with `puts` deleted in the way of the card. Options: `leave` (recommended),
  `cure` (the dialog's flag asked there too, or an owner's mark in `redef_puts`; small).
  To see it: a session started with the port, a line that raises a box, a second line.

**Choices I built that the cards do not spell out (each can be overruled):**

| # | asked | built | the other option |
|---|---|---|---|
| G-C1 | Escape in the dialog while its box waits (the brief: "answers the box and leaves the dialog up") | handed to the box `.dialog`'s own Escape binding: Cancel at `save file?`; the dialog stays, says nothing | Escape only refused with the sentence; the box answers to clicks alone (issue 2227 to the letter) |
| G-C2 | where and how the refusal is said | two sentences in the dialog's lower pane, each on a line of its own | the Command window; a box |
| G-C3 | "stay up under a box" | `Close`, the corner and the menu's entry are refused for as long as a text is under way, also one that never ends | let them close and make the evaluation's end safe |
| G-C4 | the menu's entry picked again while a text is under way | the sentence in the dialog; the dialog is not raised (it would cover the box that waits) | raise it |
| G-C5 | Escape with no box `.dialog` up (a question of `alert_` after a click back into the text; a two-button `Ask Save` box with no Escape of its own) | as `Close`: the dialog stays and says the sentence; the box stays | hand it to `.alert` too |
| G-C6 | the window's corner with nothing under way | closes WITHOUT keeping the text, as before | make it `Close` (keeps the text) |
| G-C7 | which boxes scroll (the card measured a question of `alert_`) | `alert_` and `ask_save` (the second measured red on the code before: rows S) | `alert_` alone |
| G-C8 | "taller than the screen", "as tall as the screen allows" | taller: its height with what is drawn round it passes the room; then as tall as the room less the frame and a task bar's height (issue 1955's margins), in whole lines | the whole screen's height |
| G-C9 | the floor (the driver's point 10) | `alert_`: what the box with its field asks for; `ask_save`: 360 by 110 as it always was | `dialog_minsize_floor` for `ask_save` too |
| G-C10 | keys that move the text | Page Up, Page Down, Up, Down where the box has the keyboard, beside the wheel and the scrollbar | wheel and scrollbar alone |
| G-C11 | the field | the label's font and colours, word wrap, read-only, never under three lines; the label stays as an unseen child so that `<box>.l1 cget -text` still answers | destroy the label |
| G-C12 | D196's bound | 3000 ms, a loop on `update` with 50 ms between looks; two control switches in the suite, off by default | another bound; no switch |
| G-C13 | registration | the suite of 2267 in `dcases` alone (every row needs the dialog), the suite of 2269 in both lists (row P1 runs without a display) | both in both |
| G-C14 | quiz topics | `Typed commands` (4 entries with mine) and `Questions` (2), counted with `/usr/bin/grep -c` in the bank at hand-back; the cap is six | another topic |
| G-C15 | a tall `Ask Save` box dragged short | its buttons stay, the field gets shorter (the packing of issue 2096; row S2) | a floor that follows, as for `alert_` |

## Join

(whole against `git diff` at the end of the last pass, 13 December)

- `src/xschem.tcl`:
  - `xschem_getdata`: the two lines `rename puts {}` / `rename ::tcl::puts puts` are ONE line
    `set tcp_answer [redef_puts_back]`, and the two later reads of `$tclcmd_puts` (the debug
    line and `set xschem_server_getdata(res,$sock)`) read `$tcp_answer`.
  - `redef_puts`: a comment block in front; two lines at its head (`set ::redef_puts_doors
    {}` where `puts` is not aside; the `lappend ::redef_puts_doors`); the new proc
    `redef_puts_back` right behind it. The stand-in `proc puts args` inside is as it was.
  - two new procs after `dialog_minsize_floor` (`box_text_lines`, `box_text_scrolls`).
  - six new procs in front of `tclcmd_ok_button` (`tclcmd_under_way`, `tclcmd_box_up`,
    `tclcmd_say`, `tclcmd_held`, `tclcmd_close`, `tclcmd_escape`); in `tclcmd_ok_button`:
    `global tclcmd_txt` alone (not `tclcmd_puts`); the guard, and in front of it the line
    that keeps a refused text (`if {[tclcmd_under_way]} { set tclcmd_txt ... }`: the guard's
    own line is not changed, the tip's proof quotes it); the flag round `set code_ [catch
    {uplevel #0 $tclcmd_txt} tclcmd_cmd]` (the last pass put `set code_ [` in front; the old
    text is still in the line); `set tclcmd_puts [redef_puts_back]` in the place of the two
    `rename` lines; and, in front of the two last lines, the block `if {![winfo exists
    .tclcmd.r.r]} { ... return }` whose one inner line says an error in the Command window
    (`ciw_echo`).
  - `tclcmd_escape`: its test is `[tclcmd_under_way] && [winfo exists .dialog.l1] && [grab
    current .dialog] eq {.dialog}`; the rest of the proc is the repair pass's.
  - `tclcmd`: the block `if {[tclcmd_under_way]} { ... return }` in front of its `destroy
    .tclcmd` (its last line before `return` raises the box or, with no box up, is `catch
    {focus .tclcmd}`); the `Close` button's command; the `wm protocol` line; the Escape
    binding.
  - ONE line in `ask_save` and ONE in `alert_`, each right in front of that proc's `catch
    {place_inside_screen ...}` line. In `alert_` the order `box_text_scrolls`,
    `place_inside_screen`, `dialog_minsize_floor` must stay (the floor follows only so).
  - `ask_save`, the last pass: BOTH lines `tkwait visibility .dialog` are under a `catch`
    (the first inside `if { $wm_fix } { ... }`), and each is followed by the line `if
    {![winfo exists .dialog]} { xschem wait_unmark $busy_mark_ ; return [set tctx::rcode {}] }`;
    a comment of three lines in front of the first. An item that adds a wait or another way
    out to `ask_save` lowers the mark there too.
  - After a merge: `/usr/bin/grep -c 'catch {box_text_scrolls' src/xschem.tcl` says 2;
    `/usr/bin/grep -c 'redef_puts_back\]' src/xschem.tcl` says 2 (the two doors) and
    `/usr/bin/grep -c 'rename ::tcl::puts puts' src/xschem.tcl` says 1 (inside
    `redef_puts_back` alone: a door that renames by itself again is the fault back);
    `/usr/bin/grep -n 'tclcmd_held\]' src/xschem.tcl` shows `tclcmd_close` and the `wm
    protocol` line. The text `catch {uplevel #0 $tclcmd_txt} tclcmd_cmd` is still ONE
    command of `tclcmd_ok_button` (inside `set code_ [...]`; row X1 of issue 2240's suite is
    green over it). `/usr/bin/grep -c 'winfo exists .dialog\]} { xschem wait_unmark'
    src/xschem.tcl` says 2 (both in `ask_save`); `/usr/bin/grep -c 'grab current .dialog\] eq'
    src/xschem.tcl` says 1; `/usr/bin/grep -c 'catch {focus .tclcmd}' src/xschem.tcl` says 1.
  - **Any other door that puts `puts` aside through `redef_puts` must end with
    `redef_puts_back`** and take its printed text from what that call answers. Today there
    are two such doors and no third (`/usr/bin/grep -n 'redef_puts$' src/*.tcl`).
- `src/ciw.tcl`: not changed.
- `tests/run_regression.tcl`: TWO entries in `hcases` (2267, 2269) and two in `dcases`
  (2267, 2269), each a line of its own in front of `test_no_untitled_litter`; a note after
  `dcases`.
- `src/startup_quiz_bank.tcl`: `execute-tcl-dialog-second-press-under-a-box` (after the
  entry of issue 2112; its proof quotes `tclcmd_ok_button`'s guard and `tclcmd_close`'s line
  with `tclcmd_held`) and `question-box-taller-than-screen-scrolls` (after the entry
  `reload-question-closed-is-no`). Their proofs quote lines that are this item's alone. Not
  changed by the last pass.
- `doc/claude/issues/2240-*.md`: three places (the paragraph `**Not built here.**`, the
  Limits bullet about the Execute TCL dialog, Open 4: one word and three lines added: the
  condition of `ask-there-too` is met for (a); (a) stays OPEN and is item C part 2's).
  Item C owns the replay door and may edit that file: keep both.
- `doc/claude/TEST_LESSONS.md`: section 2's first bullet; section 3 (three bullets: the
  suite that writes with the kept `puts`; a step that makes the product wait; a row about
  how a window comes onto the screen); the flake's entry of section 5; the last pass: one
  bullet in front of `A row that reads where the keyboard is after a window came up` (a box
  is up for a key only when it has passed its own wait).
- `tests/headless/test_execute_tcl_dialog_one_press_at_a_time_2267.tcl`, the last pass: the
  helpers `box_past`, `sem_back`, `sheet_delete`, `k_hold`; the steps `esc` and `rescape`
  call `box_past` first; rows K2, K3, Q3, W1, W2, N4, E1 at the end, in front of the suite's
  closing lines. `tests/headless/test_tall_question_box_scrolls_2269.tcl`: `rule_out` and
  `rule_back` in front of rows G, called in the place of the two `rename` lines.
- `doc/claude/issues/2267-*.md` (the Escape bullet, the entry's bullet, three Limits lines,
  Open 4 turned and Open 5 to 7 new, `Undo:` on every card, the stamp's `open=7`, the rows)
  and `doc/claude/issues/2269-*.md` (`Undo:` on its four cards).
- `tests/headless/test_replayed_quit_box_takes_keyboard_2227.tcl`: the helpers `kbd_now` and
  `kbd_back`, three control switches, and the last element of rows K7 and K9. If an item
  changes what those rows expect, only the last argument of `kbd_back` moves.
- Look cards: none of the older cards is made untrue (searched the cards of the second
  batch for `Execute TCL`: one card names the dialog, for the replay door that is not asked
  there, which holds). The item's own look card is `G_look.md` (see `## The repair pass`).

## Searched before building (a question the user kept by name)

`/usr/bin/grep -rln` of `Execute TCL` and `tclcmd` under `doc/claude/issues`, and
of the marks `THE RULING IS STILL THE USER'S` and `for me` joined with `Execute TCL`,
`tclcmd`, `alert_`, `ask_save`, `question box`, `Ask Save` (four files: issues 0891, 0628,
0632, 0829; none about a box's keyboard, the dialog or a tall box); `tests/headless/owed.sh
show` read for the same words (the entries found are about the Results window's keyboard,
issues 1308, 1340, 1369, and the open rule 1619, which stays: whether a replay belongs in
this session). No open issue and no owed rule keeps "what a second press in the Execute TCL
dialog does", "what Escape does there" or "a question box taller than the screen".
Issue 2240's Open 4 (the door is not asked in the dialog) is left as it stands.

## Gaps I know of

- **D108 is not built** (the stop of the driver's point 1: `y` answers `Yes` in the box
  `Replay action log`). Card G-O1 is open; number 2268 has no file.
- **Not measured on the user's own X server.** Every box and every key was measured on a
  private Xvfb with openbox (1920x1080, 1366x768, 1024x600). The frame a Windows X server
  reports is another one (`screen_frame`: the title bar above the place), so the tall box
  there is by the code's arithmetic (row P1), not by a picture.
- **A look is owed and I did not record it** (the ledger is the driver's): the tall box with
  its field and scrollbar, and the two sentences in the Execute TCL dialog's pane, are
  pixels and words a designer sees. Pictures of the box: `/home/analog/gbs15/R14/G/shots/`.
  No picture of the dialog's pane was taken.
- **The command port's `puts`** (G-O2, finding F1): by reading, not driven, not cured.
  (First cut. CURED AND DRIVEN in the repair pass, ruling R1: rows P0 to P3, C1 to C3.)
- **A key binding of the sheet, or a menu entry, while the dialog's text waits at a box**
  was not driven beyond the doors of the dialog itself, the Command window's line (rows D6,
  D8) and Tools > `Execute TCL command` picked again.
- **An alert shown with `nowait`** (the engine's messages) goes through the same line of
  `alert_`; the rows drive the waiting forms (`alert_ <text> {}` and the Yes/No question).
- **A text with lines longer than the label's wrap length** was not driven. The field is as
  wide as the label asked for, in whole characters of the label's font, and wraps at words:
  nothing is cut, a line can break at another word.
- **The box is asked once, when it is built.** A screen that changes size while a box is up
  is not followed.
- **Return and the letters with the keyboard in the box's text field** were not typed (row E
  types Escape there).
- The suite of 2267 has no row without a display (the dialog and its boxes are windows):
  on `--nogui` it prints one `skip:` line and counts 0 rows; it is registered in `dcases`
  alone. (First cut. Since the repair pass row P0 runs without a display and the suite is
  in `hcases` too.)
- The rows that click `Evaluate` and `Close` while a box waits do so at a question of
  `alert_` (no grab). At the box `Ask Save` (a grab) a click cannot reach the dialog; that
  was not driven with a real pointer.
- A text that never ends keeps the dialog up until xschem ends (issue 2267, Limits): by the
  code, not driven. (First cut. No longer so, ruling R2: with no box up the dialog closes;
  rows N1, N2.)
- **The fence `test_suite_watchdog_1403` was not run** (a hold came; "The fences" above):
  its row about registered suites was asked by its own procs in `tclsh` instead.
- The whole regression was not run (the brief forbids it to a builder).

## Findings

### F1 (low): the command port puts `puts` aside through the same `redef_puts`

(First cut. The second reader measured it and weighed it HIGH; cured in the repair pass,
ruling R1.)

`xschem_getdata` (the TCP port's reader in `src/xschem.tcl`) calls `redef_puts` and gives
`puts` back with the same two `rename` lines as `tclcmd_ok_button` did. By reading: a line
arriving on the port while the dialog's text waits at a box, or a second line on the port
while the first waits at one, ends with the real `puts` deleted, as in card D118. Not
driven (it needs a session started with the port), not cured (not my card). Open card G-O2;
issue 2267, Open 5.

### F2 (low): two Command window scripts are run by nothing and the launcher cannot read them

`tests/headless/test_ciw.tcl` and `tests/headless/test_ciw_puts_capture.tcl` are in neither
list of `tests/run_regression.tcl`. Under `run_suites.sh`, `test_ciw` is `NORESULT` on the
arms without a session log and `PASS` on `--logdir`; `test_ciw_puts_capture` is `NORESULT`
on all three (its last line is `PASS: ciw puts-capture (0 failure(s))`, which the launcher
does not take for a verdict; without a session log folder it stops at `FATAL: CIW entry
.ciw.c.e does not exist`). The same on the code before. With `--logdir <folder>` through
the raw launcher it has 10 `ok` lines and no `FAIL` on both. Not changed by me.

### F3 (low): `run_suites.sh` does not show a suite's `say:` lines

The sentence D196's wait prints at its deadline is a `say:` line: it is in the case's log
under the gate and in the raw launcher's output, and `run_suites.sh` shows `FAIL:` and
`skip:` lines only. The row's own `FAIL:` line still names the widget that was read (`.drw`).
Not changed (the launcher is shared).

## What the driver must decide

1. **G-O1 (card D108)**: not built by point 1's own stop. A user's card with three options
   (`leave` recommended, `no-letters`, `take-it`); number 2268 stays without a file unless
   the card is built later.
2. **G-O2 / F1**: the command port's `puts`: `leave` (recommended) or `cure` (small).
   (Decided by the driver's ruling R1: cured in the repair pass.)
3. **G-C1**: Escape typed in the Execute TCL dialog while its box waits is handed to the
   box (Cancel at `save file?`). The brief asked for it; it is one step past issue 2227's
   letter (the box "answers to clicks" where the keyboard is in a text). Confirm, or have it
   refused with the sentence.
4. **G-C7 / G-C15**: `ask_save` scrolls too (the card measured `alert_`; rows S red before),
   and its floor stays 360 by 110 where `alert_`'s follows. Confirm, or `alert_` alone.
5. **The look**: record a look debt for the tall box (and, if wanted, the dialog's two
   sentences); and F2, whether the two Command window scripts are registered or left.

## About my own runs

- **Clock** (every time from `date`): start 18:16:59 MST on 12 December 2026; hand-back
  about 21:20. The hold `/home/analog/gbs15/R13/HOLD` stood from 18:32:36 to about 20:38
  (my one queued start sat in the guard for all of it, about 2 h 5 min; before that the
  guard made one start wait 60 s). I worked 18:17 to 18:33 and 20:38 to 21:20: about 58
  minutes of the 130. A second hold came at 21:12:16; I started nothing after it.
- **Starts**: every start of xschem or a suite went through `sh
  /home/analog/gbs15/R14/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY
  AUDIT_DISPLAY=private ...` with `TMPDIR=/home/analog/t14/g`, one process tree at a time,
  through `run_suites.sh` or `gated_xschem.sh` on a private Xvfb. No `make` (no C file), no
  full regression, no sub-agent, nothing on the user's screen, no `kill`.
- **Commands that outlived the 3 minutes of a foreground call** were lists of suite runs
  (`runs.sh`: the family, the fences, D196's six runs); each ended by itself and I waited
  for it with bounded loops before starting the next. ONE queued start (the watchdog
  fence, above) I ended with TaskStop before it had started anything. After it: no process
  of mine left (`ps`, by the paths of my copy and my folder).
- **`/tmp/Xschem.log*`**: newest before my first start `Xschem.log.7` and `.9` at 12-12
  14:56:35; the same after my last start. I wrote none (the suites run with `--nolog` or a
  `--logdir` of their own).
- **Autosave files** (`*~.sch`, `*~.sym`, outside `tests/headless/.scratch`) in my copy: 0
  at the start, 0 at the end. My suites' folders under `tests/headless/.scratch`: none left.
- **`/tmp/xschem_emergencysave_*`**: 15 folders (`blk_*`, `tb_*`) stamped 20:49:31 to
  20:49:42 were made while my family run had the existing suite `test_quit_asks_first_1978`
  on its three arms; not removed (the rule). None is stamped at a time one of my own
  suites ran. The others made today (18:39 to 18:42, 19:32 to 19:36) fall in the hold and
  are not mine.
- **`/home/analog/t14/g`**: empty at the end (I removed, by their paths, four session log
  folders and two time stamps I had made there).
- **Kept in `/home/analog/gbs15/R14/G/`**: `runs.sh`, the `*.log` verdict files, `out/`
  (whole outputs), `shots/` (pictures), `before/` (the two Tcl files as committed),
  `w20h_by_tclsh.tcl`.

`git status --short` at hand-back (nothing committed, nothing staged):

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2240-the-replay-door-asks-once-when-the-session-holds-unsaved-work.md
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/headless/test_replayed_quit_box_takes_keyboard_2227.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2267-the-execute-tcl-dialog-evaluates-one-text-at-a-time-and-stays-up-under-a-box.md
?? doc/claude/issues/2269-a-question-box-taller-than-the-screen-scrolls-its-text-and-keeps-its-buttons-in-view.md
?? doc/claude/left_1915_batch/receipts/R14-G-fix.md
?? tests/headless/test_execute_tcl_dialog_one_press_at_a_time_2267.tcl
?? tests/headless/test_tall_question_box_scrolls_2269.tcl
```

## The repair pass

By the builder of the repair pass (13 December 2026), on the second reader's report
`/home/analog/gbs15/driver/verify14_G1.md` (findings F1 to F9) and the driver's rulings
`/home/analog/gbs15/R14/rulings14_G1.md` (R1 to R8; they are the driver's, not the user's).
Tcl only, no C, nothing committed. Where a sentence above this section differs, this section
and `## Join` say the last state. My probes, logs and pictures:
`/home/analog/gbs15/R14/Gp1/` (`suites.log` has one line per run with its clock time; `out/`
has every run's whole output).

### What is built (the repair pass)

**R1 (F1), one rule for `puts`, kept in one place: `redef_puts` and the new
`redef_puts_back`.** `redef_puts` is the one proc that puts the real `puts` aside. It now
notes each door that calls it on the list `::redef_puts_doors`, with the text gathered so far
for the door outside it. `redef_puts_back` ends ONE door: it answers the text gathered for
that door; with a door outside still under way it hands that door its gathered text back and
leaves `puts` aside; the last door to leave gives the real command back, and only where a
command kept aside is still there (it never deletes `puts` with nothing to put in its
place, which is what the two `rename` lines at each door's end did). The two doors
(`tclcmd_ok_button`, `xschem_getdata`) call it and neither renames by itself. The doors end
in the reverse of the order they began in (a door entered while another waits runs in the
waiting one's event loop), which is why a list is enough. The Command window's pair
(`::ciw_saved_puts` in `ciw_exec`) is not changed.

- Measured on the code as found (rows P0 to P3, C1 to C3, red there): a background error
  `can't rename "::tcl::puts": command doesn't exist`; `info commands ::puts` empty
  afterwards; the port's line that had waited was never answered and its socket not closed
  (`{{} 0}` where `{first_line_done 1}` is expected); **the outer door's printed text WAS
  emptied** (the dialog's pane `{}` where `{outer_before outer_after}` is expected: the
  reader had read this, it is measured now); the user's next actions: a script's `puts` to a
  file fails (`nofile`), a line in the Command window prints nothing.
- After: the port's answer is what `redef_puts_back` answers (the line's result, as before:
  `xschem_getdata` catches the line's result into `tclcmd_puts`), written to the socket and
  the socket closed, also for the line that waited; the dialog's pane has both of its own
  lines; `puts` is the command it was and nothing is kept aside.
- `tclcmd_puts` inside `tclcmd_ok_button` is now a variable of its own (the proc no longer
  declares the global of that name); the global still is what the stand-in `puts` gathers
  into.

**R4 (F4), Escape is handed only to a box of `ask_save`.** New `tclcmd_box_up` tells that
box by its label `.dialog.l1` (only `ask_save` makes a `.dialog` with that widget; the
button `.dialog.f1.b1` is NOT the mark: the older property and text forms have one too).
`tclcmd_escape` hands Escape to `.dialog`'s own binding only when a text of the dialog is
under way AND the box up is that one AND it is on the screen; else it does what `Close`
does. Row F1 (the Search form open with a pattern typed into its field, the dialog's text
waiting at a question of `alert_`: Escape typed in the dialog leaves the form with what was
typed in it; the dialog stays and says the sentence; the question stays).

**R2 (F2), a text that does not come back does not lock the dialog.** New `tclcmd_held`
(a text under way AND a box up). `tclcmd_close` (the `Close` button), the corner (`wm
protocol`) and Escape (`tclcmd_escape`) close the dialog unless `tclcmd_held`; held, they do
what was built (the dialog stays, the sentence). "A box up" (`tclcmd_box_up`) is: a box of
`ask_save`, a box `.alert`, or any other window that holds the pointer and keyboard (a
`grab`: Tk's own boxes, a modal form). `tclcmd_ok_button` writes into the pane only where
the pane is there, and gives `puts` back by R1's rule whatever became of the window. One
text at a time stays: the flag is the session's, not the window's, so a dialog opened anew
refuses a second text too. `tclcmd_say` has two sentences: with a box up `A command of this
dialog is still under way (a box may be waiting for its answer): answer it first. <what>`
(as built); with none `A command of this dialog is still running: it has to end before the
next one is evaluated. <what>`. Rows N1 (a text that waits by itself: `Close` closes; the menu's
entry brings a dialog with the kept text; a second text there is refused with the second
sentence; the corner closes; Escape closes; the first text then ends with the dialog gone;
the next actions), N2 (closed, opened anew, the first text then ends: what it printed
before and after its wait is in the pane of the dialog that is up), N3 (a text that
destroys the dialog itself), T1 (a box of Tk's own).

**R3 (F3), the menu's entry brings the dialog back into view.** `tclcmd`, while a text is
under way: the sentence when a box is up, then `wm deiconify .tclcmd`, `raise .tclcmd`, and
`raise <the box>` when one is up; it returns without making a new dialog. Rows Q1 (a
question of `alert_`; the main window clicked in front first) and Q2 (`Ask Save`). Measured
under openbox: rows Q1, Q2 at 1920x1080 and at 1366x768 (`AUDIT_SCREEN=1366x768x24`, the
whole suite, 27 rows); and with a real pointer on the menu bar at both sizes in the look
rehearsal (step 6: the dialog under the main window after a click on its title bar; after
the entry the dialog above the main window and the box above the dialog). With `Ask Save`
up the entry cannot be picked by hand (the box holds the pointer: the reader's scene
`X-grab`; I did not measure that again): row Q2 runs the entry's command, and what it
measures is the order of the three windows afterwards.

**R5 (F5), a box is placed before it is shown and ends where it ended.**
`box_text_scrolls` has no `wm deiconify` of its own: a box that is not on the screen stays
off it (`wm withdraw` before its `update idletasks`, as `place_inside_screen` does) and
`place_inside_screen` shows it once. For an ordinary box the proc changes nothing. For a
tall one, after the field is in, the proc brings the layout up to date and tells the window
its place again (measured under openbox: without that the box came up at the upper left
corner of the screen, whatever the pointer's place; see "Choices" Gp-C9). Rows `G-<room>`
(the four ordinary boxes: put on the screen once, same place and size, same moves
afterwards and the same last pixel as the same box made with `box_text_scrolls` stood in
for by a proc that does nothing), `H-<room>` (tall boxes by the corners: once, at the size
they end with, at the pointer's side), at 1024x600, 1366x768 and 1920x1080.

**R6 (F6), both halves.** In the tall box Up and Down move the text by one line with the
keyboard in the text field (bindings on the field; they `break`, so the cursor's own move
does not add to it) and one press on the scrollbar moves one step (the box's own bindings
leave a key typed in the field or on the scrollbar to that widget). Row U1.

**R7 (F7), the rows.** K7 and K9 of the 2227 suite: `kbd_back` waits only through the
EMPTY reading; the first widget it reads is the answer, so the row is red when the keyboard
is in another widget of xschem (it prints `say:` with the milliseconds). A new switch
`T_2227_KBD_NOWHERE=<ms>` stands in for the READING (empty for that long). K1 of the 2267
suite has no fixed 4200 ms: the first real key goes in the background, the next steps wait
for what the keys do (`t_until`), then the row reads. `doc/claude/TEST_LESSONS.md` has R7's
sentence in the flake's entry.

**R8, the papers.** Issue 2267 from `## Why` on (Limits: the corner CAN be clicked while
`Ask Save` waits and the dialog stays and says so; Escape as R4; F9 as a Limits line with
the way out; "measured", and the sentence about `puts` has no exception left). Issue 2269
(the new bullets and Limits). Issue 2240 (two sentences corrected; Open 4 (a) stays OPEN
with the lines that the condition is met since issue 2267 and that the driver gives it to
item C, part 2). The tip `execute-tcl-dialog-second-press-under-a-box` (its `why` no longer
says the dialog stays up whatever happens; its proof quotes `tclcmd_close`'s line with
`tclcmd_held`). The look card: see "What the driver must decide", 1.

**D108: not built**, as before.

### Rows, each seen red (the repair pass)

"As found" is the copy as I got it (the first builder's item; `XSCHEM_SHAREDIR` pointing at
a folder with that `xschem.tcl`); "before" is the copy's committed `src/xschem.tcl`
(`git show HEAD:src/xschem.tcl`, the same way; the binary is the copy's own). The values
are from the raw launcher (`run_suites.sh` cuts `FAIL:` lines short); whole lines in
`/home/analog/gbs15/R14/Gp1/out/`: `raw_red_asfound2_2267.out` (the 2267 suite as it stands
now on the code as found: **13 FAILED (14 passed)**: P0 P1 P2 P3 C1 C2 C3 F1 N1 N2 N3 Q1
Q2), `raw_red_before2_2267.out` (the same on the code before: **22 FAILED (5 passed)**: the
13 less N2, and D1 D2 D3 D5 D1b D5b D6 T1 L1 K1), `raw_red_asfound_2269.out` (the 2269
suite on the code as found: **7 FAILED (14 passed)**: G and H at the three rooms, U1),
`raw_red_noplace_2269.out` (this copy with the place not told again: **3 FAILED**, H at the
three rooms). On this copy: 27 of 27 and 21 of 21.

| row | red on | what was read there | after |
|---|---|---|---|
| P0 (both arms: no display needed) | as found | `{{} 0}` the first line not answered, socket open; `can't rename "::tcl::puts": command doesn't exist`; `puts` `{0 0 0}`; the script `{1 0}` (error, 0 bytes) | `{first_line_done 1}`, no error, `{1 0 1}`, `{0 6}` |
| P1 port under dialog | as found | the pane `{}`; the same error; `puts` `{0 0 0}`; next actions `{nofile {}} {> puts ciw_says_hello} {1 0} 0 {}` | the pane `{outer_before outer_after}`; `{1 0 1}`; the next actions all work |
| P2 dialog under port | as found | the port's line `{{} 0}`; the same error; `{0 0 0}` | `{0 1}` (answered, closed); `{1 0 1}` |
| P3 port under port, at `save file?` | as found | the first line `{{} 0}`; the same error; `{0 0 0}` | `{first_line_done 1}`; `{1 0 1}` |
| C1, C2, C3 a line entered in the Command window while BOTH doors wait (C1 dialog under port, C2 port under dialog, C3 port under port) | as found | the same error; `{0 0 0}`; C2's pane `{}`; C1's and C3's outer line of the port `{{} 0}` | no error; `{1 0 1}`; C2's pane `{outer_before outer_after}`; the port's outer line answered and closed; the Command window's line printed there (`ciw_inside_the_two`) and its own kept command gone afterwards, before and after alike |
| F1 the Search form | as found | `{form 0 -}` (the form destroyed, the typed text lost) | `{form 1 {typed in the form}}` |
| N1 `Close`, corner, Escape, no box | as found | `{close 1}` `{corner 1}` `{escape 1}` (the dialog still up after each) | `{close 0}`, `{second 0 {... is still running ... Nothing was evaluated.}}`, `{corner 0}`, `{escape 0}`; the next actions work |
| N2 closed and opened anew, the text then ends | as found (green before: `Close` closed there) | the dialog not closed; the sentence `... The dialog stays open.` in the pane | `{close 0}`; anew with the kept text; the pane `{printed_before_the_wait printed_at_the_end}` |
| N3 a text that destroys the dialog | as found | a background error `invalid command name ".tclcmd.r.r"` | no background error; `puts` whole; the dialog opens and evaluates again |
| T1 a box of Tk's own | before (green as found: the first cut already held there; the row keeps it through `tclcmd_box_up`'s reading of a grab) | after the corner the dialog is gone (`{0 1 - 0 0}`), `Close` has no button left (`STEP RAISED: close: invalid command name ".tclcmd.b.close"`), and a background error `invalid command name ".tclcmd.r.r"` when the text ends | the dialog up after the corner and after `Close`, one sentence `... The dialog stays open.` each, no error |
| Q1, Q2 the menu's entry | as found | `{above 0 1}` (the dialog NOT above the main window) | `{above 1 1}` |
| K1 (rewritten, not new) | before (green as found) | red on the code before with the other rows of the first cut (D1 to D6, L1) | green |
| G-1024x600, G-1366x768, G-1920x1080 | as found | e.g. at 1366x768 the alert put on the screen at `+1272+703` and moved to `+984+626`; `Ask Save` ends at `+998+580` | put on the screen at `+984+626`, no move; `Ask Save` ends at `+998+594` |
| H-1024x600, H-1366x768, H-1920x1080 | as found; its last element also on the copy without the place told again | as found: put on the screen at `459x2617` (`434x2629` for `Ask Save`), another size afterwards; on this copy with the place not told again (`XSCHEM_SHAREDIR` at such a copy): `left` where `right` is expected, 3 FAILED | `{1 1 {1 1} 1 {as it ends} 0 right}` and `left` for the upper left corner |
| U1 | as found | `{1 0 0 0 .alert.tall.sb}` (Down in the field: no move; Down on the scrollbar: not one line) | `{1 1 1 1 .alert.tall.sb}` |
| K7, K9 of the 2227 suite (the wait's rule) | by the switches | `T_2227_KBD_LATE=600` (the keyboard in the sheet for 600 ms): red at once, 2 FAILED; `T_2227_KBD_NOWHERE=9000`: red at the deadline, 2 FAILED; `T_2227_KBD_LATE=600 T_2227_READ_AT_ONCE=1`: 2 FAILED | no switch: 16 of 16; `T_2227_KBD_NOWHERE=600` (empty for 600 ms): 16 of 16 |

### Ordinary boxes, to the pixel (after R5)

The reader's probe `p2269.tcl` (my copy of it, its paths pointed at my folder) on this
copy, against the reader's own logs of the code before the batch
(`/home/analog/gbs15/R14/Gv/p2269_before_<size>.log`), at 1024x600, 1366x768 and 1920x1080,
under openbox: for the eight ordinary boxes `F1` to `F4` (the pointer in the middle of the
screen: an alert with OK, a Yes/No question, `Ask Save`, `Ask Save` with two buttons) and
`F5` to `F8` (the same four by the lower right corner) every line but the `events` line is
the same character for character (geometry, place on the root window, size, asked size,
least size, each button's place, size and default ring, the widget with the keyboard, what
a Down did, the answer): 18 lines of 18 at each size, 0 differing. The `events` lines (each
Configure and Map with its place and size) are the same too once the milliseconds are taken
out: 8 of 8 at each size. E.g. at 1366x768 `F7-ask-save-edge` ends at `360x110+998+594`
(as found: `+998+580`, the 14 pixels). The compared files: `cmp_before_<size>.txt`,
`cmp_after_<size>.txt`, `cmpev_*` in my folder; my logs `p2269_after_<size>.log`.

The tall boxes of the reader's `p2269b.tcl` at 1366x768 (`p2269b_after_1366x768.log`):
`TE1` `645x683+713+7` (as found `+713+0`; with R5 and without Gp-C9 `+0+0`), `TE2`
`458x682+900+8`, `TE3` (the pointer in the upper left corner) `645x683+0+0`; each with its
buttons whole and in view. At the three sizes: rows `H-<room>`.

### Choices I built that the rulings do not spell out

- **Gp-C1** The rule's mark is a LIST of doors (`::redef_puts_doors`), not a count: each
  entry keeps what the door outside had gathered, which is how the outer door's text is not
  emptied. `redef_puts` empties the list when it finds `puts` not aside (an older door that
  never came back cannot mislead a later one), and `redef_puts_back` gives back only where
  `::tcl::puts` is there.
- **Gp-C2** "A box up" is told by the window being THERE, not by its being on the screen: a
  box that is made but not yet shown counts (else Escape typed right behind Shift+Return
  would close the dialog under the box that is coming). Escape is handed on only to an `Ask
  Save` box that is on the screen (the box waits for its own first showing; it must not be
  destroyed under that wait).
- **Gp-C3** A window that holds the pointer and keyboard (any `grab` but the dialog's own)
  counts as a box: Tk's own boxes are told so (row T1), and so is a modal form. With such a
  window up a hand cannot click the dialog anyway.
- **Gp-C4** The wording of the sentence with no box up (`... is still running: it has to
  end before the next one is evaluated.`). The driver's to change.
- **Gp-C5** The menu's entry while a text is under way and NO box is up: the same dialog is
  raised and nothing is said (there is nothing to answer); the keyboard is not moved by the
  entry.
- **Gp-C6** A text that ends after its dialog was closed and opened anew writes what it
  printed and its result into the dialog that is up then (the pane is the one there is);
  with no dialog up they are dropped (the ruling: safe for a dialog that is gone).
- **Gp-C7** A text that destroys the dialog itself (`destroy .tclcmd`) no longer ends in an
  error (it follows from R2's `winfo exists`); row N3.
- **Gp-C8** Row P0 needs no display (two lines on the port, the first waits in a `vwait`),
  so the 2267 suite is now in `hcases` too and counts one row on `--nogui`.
- **Gp-C9** The tall box's place. With the `wm deiconify` gone (R5) the tall box lost its
  place under openbox and came up at `+0+0` (measured: the reader's scene TE1 at 1366x768,
  `645x683+0+0`; as found `+713+0`). Probes `dbg1.tcl`, `dbg2.tcl` in my folder: the place
  is lost when the new size is first worked out behind `place_inside_screen`'s own `wm
  withdraw`. The cure is in `box_text_scrolls` (an `update idletasks` after the field is in,
  then `wm geometry <box> <its place>`), not in `place_inside_screen` (issue 1955's, used by
  every window). The tall box now stands at `+713+7` there: 7 pixels lower than as found,
  which is issue 1955's own margin. Nobody ruled on those 7 pixels.
- **Gp-C10** Rows G compare each ordinary box with the SAME box made with
  `box_text_scrolls` stood in for by a proc that does nothing, in the same run, instead of
  with numbers written into the row (the numbers move with the font and the window manager).
- **Gp-C11** `T_2227_KBD_NOWHERE` stands in for the READING, not for the product: on this
  display the window manager hands the keyboard back by itself, so no switch on the product
  shows the empty reading for long.
- **Gp-C12** The stamps of issues 2267 and 2269 are re-dated 2026-12-13; 2267 has `open=4`.

### Gaps I know of (the repair pass)

- **D108 is not built** (as before; card G-O1).
- **Not measured on the user's own X server.** Everything was measured on a private Xvfb
  under openbox (1024x600, 1366x768, 1920x1080). The cure of the tall box's place (Gp-C9)
  answers what openbox does; another window manager was not asked.
- **The menu's entry with `Ask Save` up was not picked by a real pointer by me** (the
  reader's scene `X-grab` measured that it cannot be); row Q2 runs the entry's command.
- **The rows of the command port write to the port from the same xschem** (a client socket
  of the suite's own to the port `setup_tcp_xschem 0` answers), not from another process.
  The reader's scenes did it from outside; the rule does not depend on who writes.
- **Three doors of `redef_puts` deep** (the port under the port under the dialog) was not
  driven: the rows have two such doors and a Command window line inside them (C1 to C3).
  By the code the list holds any depth.
- **What a line on the port prints with `puts` is not in its answer** (the answer is the
  line's result: `xschem_getdata` catches the result into the variable the stand-in gathers
  into). Older, the same before the batch, by reading; not changed.
- **Page Up, Page Down, Home and End with the keyboard in the tall box's text field** are
  the text field's own (Tk's): not changed and not measured. R6 names Up and Down.
- **A text that never ends** still refuses every later text of the dialog until xschem
  ends (one text at a time stays, R2); the dialog itself closes and opens.
- **The whole regression was not run** (not a builder's).
- **The look is owed and not recorded by me** (the ledger is the driver's); the card is not
  where the ruling names it (below, 1).

### Findings (the repair pass)

#### Fp1 (low; made by R5 alone, cured in this pass): the tall box lost its place

With `box_text_scrolls`'s own `wm deiconify` taken out as R5 says and nothing else, a tall
box came up at the upper left corner of the screen whatever the pointer's place (the
reader's scene TE1 at 1366x768: `645x683+0+0`). Every row of the suite was green on it (the
box was inside the screen, its buttons in view); the rehearsal of the look card showed it.
Cure and row: Gp-C9, rows H (their last element). For the closing reader: this is the one
place where the repair changes what a tall box does beyond the ruling's letter.

#### Fp2 (low; a row of the first cut): on the code before the item the 2267 suite stopped at its first new row

The suite read `tclcmd_under_way` itself, a proc the code before the item does not have,
and ended there with `suite ABORTED` (16 FAILED, 4 passed, the other rows not asked). It
now asks through a helper of its own (`t_under`, -1 where the proc is not there) and runs
to its end on that code (22 FAILED, 5 passed). Nothing of the product.

### What the driver must decide (the repair pass)

1. **The look card is NOT in `/home/analog/gbs15/R14/cards/`.** My session's permission
   rule refused the write there (the launching message names my copy and my folder only); I
   did not work round it. The card, rehearsed, is `/home/analog/gbs15/R14/Gp1/G_look.md`:
   copy it to `/home/analog/gbs15/R14/cards/G_look.md`, and record the look debt.
2. **Gp-C9**: the tall box stands 7 pixels lower than as found (issue 1955's margin), and
   the cure sits in `box_text_scrolls`, not in `place_inside_screen`. Confirm, or rule
   where it belongs.
3. **Gp-C2, Gp-C3**: "a box up" is `Ask Save`, a box of `alert_`, or ANY window that holds
   the pointer (a modal form too), told by its being there. Confirm.
4. **Gp-C4, Gp-C5, Gp-C6** (issue 2267, Open 2 to 4): the wording of the sentence with no
   box up; the menu's entry says nothing with no box up; a text that ends after its dialog
   was closed and opened anew writes into the dialog that is up. Confirm.
5. **Gp-C8**: the 2267 suite is in `hcases` too (row P0 needs no display): one more line
   for the list join. And still open from the first cut: G-O1 (D108), G-C7/G-C15, its F2.

### About my own runs (the repair pass)

- **Clock** (every time from `date`, MST, 13 December 2026): start 00:07:18; the last run
  ended 01:24:46; this section written by 01:30. The guard made my starts wait 7 times,
  780 s together (13 minutes: 180 s three times, 60 s four times; load, no hold). About 70
  of the 140 minutes used.
- **Starts**: every start of xschem or a suite went through `sh
  /home/analog/gbs15/R14/ok_to_run.sh` and then `nice -n 15 ionice -c 3 env -u DISPLAY
  AUDIT_DISPLAY=private TMPDIR=/home/analog/t14/gp1 ...`, through `run_suites.sh` or
  `timeout ... gated_xschem.sh`, on a private Xvfb, ONE process tree at a time (lists of
  runs were chains that start the next run when the one before has ended; I waited for each
  chain with bounded loops). No `make` (no C file), no whole regression, no sub-agent,
  nothing on the user's screen, no `kill`, no commit.
- **The item's three suites** (the copy as it is handed back):
  `test_execute_tcl_dialog_one_press_at_a_time_2267`: `--nogui` 1 of 1 (P0; one `skip:`
  line naming the rows that need a display), the display arm 26 of 26 (one `skip:`: L1 needs
  a session log), `--logdir` 27 of 27; also at `AUDIT_SCREEN=1366x768x24` 27 of 27.
  `test_tall_question_box_scrolls_2269`: `--nogui` 1, the display arm 21, `--logdir` 21; at
  `AUDIT_SCREEN=1366x768x24` 16 (the rows of a room of 1920x1080 are `skip:` lines), at
  `1024x600x24` 11. `test_replayed_quit_box_takes_keyboard_2227`: `--nogui` 0 (one
  `skip:`), the display arm 16, `--logdir` 16. **As the regression starts each** (the raw
  launcher, a whole line `OVERALL: ok (...)`): 2267 `(1 checks)` without a display, `(26
  checks)` on a display, `(27 checks)` with a session log; 2269 `(1 checks)`, `(21 checks)`
  on a display and with a session log; 2227 `(16 checks)` with a session log.
- **The family**, 40 suites, each on `--nogui` and on the display arm (and four on
  `--logdir`): the receipt's table, `test_window_opens_inside_screen_1955` (18 and 36),
  `test_all_selected_says_2226` (1 and 10), `test_prop_form_field_width_0170` (a
  self-skip without a display, 12), `test_suite_watchdog_1403` (40 and 40),
  `test_startup_quiz` (737 and 822), `test_issue_stamp` (102 and 102),
  `test_no_untitled_litter` (28 and 29), `test_registered_banner_1626` (10 and 10).
  `--nogui`: 35 PASS, 3 self-skips (`test_action_log_dispatch`, `test_key_graph_context`,
  `test_prop_form_field_width_0170`: each needs a display), 2 NORESULT; the display arm: 38
  PASS, 2 NORESULT; `--logdir`: 4 PASS. The NORESULT are the two Command window scripts
  nothing registers (`test_ciw`, `test_ciw_puts_capture`: the first cut's finding F2, the
  same on the code before): `test_ciw` is PASS with `--logdir`, and
  `test_ciw_puts_capture` started raw with a session log folder has 10 `ok` lines, no
  `FAIL` and `PASS: ciw puts-capture (0 failure(s))` on this copy. No suite red.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh
  /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14g`: `hcases` 524 entries, `dcases`
  504, both end with `test_no_untitled_litter`, dups 0, stray 0, the quiz bank complete with
  540 questions.
- **The look card's steps**, once each as typed in the user's form (the workarea's start
  line with `sky130A/cadence_style_rc`, a HOME that is a copy of the settings, the Library
  Manager raised first, the Tip of the day up and closed, off screen under openbox, real
  keys and a real pointer, the menus clicked on the bar): at 1366x768 and at 1920x1080,
  each with exit 0 and no probe error; logs `reh/logs/look1366.txt`, `look1920.txt`,
  pictures `reh/shots/` in my folder. Everything the card says must be seen was seen at
  both sizes; the tree's `git status` was the same before and after.
- **`/tmp/Xschem.log*`**: none of my starts wrote one (my starts log into my TMPDIR or not
  at all). The newest before my first start: 12-12 14:56:35. There is now a
  `/tmp/Xschem.log` stamped 00:41:44: its `# launch:` line names
  `/home/analog/dev/xschem-claude/src/xschem ... --logdir /tmp` with that tree as its
  folder, a start in the user's own tree, not mine (at that time my queue stood in the
  guard, between a run that ended 00:40:03 and one that began about 00:43:00). Read, not
  touched.
- **`/tmp/xschem_emergencysave_*`**: 19393 folders at my start, 19486 at the end (93 new;
  none removed). Mine: `xschem_emergencysave_bench_QGGHuUa40D` (01:09:46, left by the 2267
  suite run on the code before the item) and the 10 folders `blk_*` / `tb_*` stamped
  01:11:54 to 01:11:59 (the existing suite `test_quit_asks_first_1978` on its two arms in
  my family run). Not mine by their time: 50 folders stamped 00:08 (before my first start
  at 00:23). 32 folders `tb_*` / `blk_*` stamped 00:26:16 to 00:26:31 fall into my run of
  the 2269 suite on the code as found (which opens no sheet of such a name) and the first
  seconds of the 2267 suite's: I take them for another agent's run of the batch and cannot
  prove it.
- **Autosave files** (`*~.sch`, `*~.sym`, outside `tests/headless/.scratch`) in my copy: 0
  at the start, 0 at the end; nothing left under `tests/headless/.scratch`.
- **`/home/analog/t14/gp1`**: empty at the end (the three session logs of the look
  rehearsals moved to `reh/sessionlogs/` in my folder). No process of mine left.
- **Kept in `/home/analog/gbs15/R14/Gp1/`**: `G_look.md` (the look card), `suites.log`,
  `out/`, the chains and launchers (`suites.sh`, `raw.sh`, `run1.sh`, `chain*.sh`), the
  three stand-in folders (`asfound/`, `before/`, `noplace/`: links to the copy's `src` with
  one other `xschem.tcl` each), the copies of the reader's probes and their logs
  (`p2269*.tcl`, `p2269*_after_*.log`, `cmp*_*.txt`), `dbg1.tcl`, `dbg2.tcl`, `reh/` (the
  rehearsal: its launcher, probe, logs, pictures), `xschem_asfound.tcl` and
  `xschem_tcl_asfound.diff` (the product as I found it).

`git status --short` at hand-back (nothing committed, nothing staged): the same eleven
lines as at the end of the first cut (six ` M`, five `??`).

## The last pass

(13 December 2026; the driver's rulings `/home/analog/gbs15/R14/rulings14_G1c.md`, L1 to L6, on the
closing reader's report `/home/analog/gbs15/driver/verify14_G1c.md`. Tcl only. My probes, logs and
the three share folders of older code: `/home/analog/gbs15/R14/Gl1/`. Clock: every time from `date`, MST: start 04:29:18, my first start of xschem 04:40:19, my last run ended 05:19:21, this section closed 05:21; the guard waited twice, 120 s in all, not counted.)

Procs changed in this pass (full names): `ask_save`, `tclcmd_escape`, `tclcmd_ok_button`, `tclcmd`
(all in `src/xschem.tcl`); the comment block in front of `tclcmd_under_way`. No proc added, none
removed, no argument list changed. Suites: `test_execute_tcl_dialog_one_press_at_a_time_2267.tcl`
(seven rows, three helpers, two steps), `test_tall_question_box_scrolls_2269.tcl` (two helpers).
Papers: issues 2267 and 2269, `doc/claude/TEST_LESSONS.md` (one bullet), this receipt.
`git status --short` of the copy: 11 lines before and after (no new file in the tree).

### What is built (the last pass)

| ruling | what it became |
|---|---|
| **L1a** (F1, F3) | `tclcmd_escape` hands Escape to the box only where `[winfo exists .dialog.l1]` (the label itself, not `tclcmd_box_up`'s answer) AND `[grab current .dialog] eq {.dialog}` (the box holds the pointer: `ask_save` takes it in the line after its wait). Else it calls `tclcmd_close`, as before: with the box made that is the sentence `... answer it first. The dialog stays open.`, and nothing is destroyed. Its comment and the head comment say that. |
| **L1b** (F1, the consequence of F8) | `ask_save`: both of its `tkwait visibility .dialog` lines (the first runs only with `wm_fix` on) are under a `catch`, and each is followed by ONE line: `if {![winfo exists .dialog]} { xschem wait_unmark $busy_mark_ ; return [set tctx::rcode {}] }`. A box that is gone is answered as Cancel is, the pointer's hold and the keyboard's rule of issue 2227 are not reached, the busy count comes down. Nothing else of `ask_save` is touched (4 lines changed or added, 3 comment lines). |
| **L2** (F2; Gp-C5 turned) | `tclcmd`, the branch of a text under way: `if {$box_ ne {}} { catch {raise $box_} } else { catch {focus .tclcmd} }`. With a box up the line does what it did. |
| **L3** (F4) | `tclcmd_ok_button`: ONE line in front of the unchanged refusal: `if {[tclcmd_under_way] && [winfo exists .tclcmd.t.t]} { set tclcmd_txt [.tclcmd.t.t get 1.0 {end - 1 chars}] }` (the form `tclcmd_close` keeps). |
| **L4** (F5, the small half) | `tclcmd_ok_button`: the evaluation's code is kept (`set code_ [catch {uplevel #0 $tclcmd_txt} tclcmd_cmd]`), and where no dialog is up at the text's end and the code is Tcl's error, one line goes to the Command window through `ciw_echo` (tag `note`): `A text of Tools > Execute TCL command ended with an error after its dialog was closed: <the error's first line>`. What the text printed and its result stay dropped: issue 2267, Limits. |
| **L5** (F6) | the 2269 suite: `rule_out` / `rule_back` take the scrolling rule out and put it back only where the code has one. On the code before the item the suite runs to its end: `RESULT: 16 FAILED (5 passed)` and no `suite ABORTED` line; rows H (three rooms) and U1 are asked there and red. |
| **L6** (F7, F9) | Home and End: nothing built, issue 2269 as typed. Each Open card of issues 2267 (1 to 4) and 2269 (1 to 4) ends with `Undo:` and one clause; issue 2267 has three more cards, 5 to 7 (L1, L3, L4 as the driver's decisions, each with its undo), its stamp says `open=7`; Open 4 says where the keyboard is (L2). |

Not built, as ruled: F8's cause (what takes a box's first visibility event away); D108; the other
procs that mark the window busy around a wait of their own. **The list the ruling asked for**
(`xschem wait_mark`, a wait, `xschem wait_unmark`; none changed; `Gl1/waitmark_procs.txt`):
with a `tkwait` between: `inutile`, `load_file_dialog`, `color_dim`, `property_search`,
`attach_labels_to_inst`, `edit_prop_legacy`, `editdata`, `input_line`; with a `vwait` between:
`execute_wait`, `waves`, `ase::wait`, `ase::campaign_wait`; with a box of Tk's own between:
`simconf` (unmarked by its own close), `change_color`, `inutile`. Two of them have `ask_save`'s old
shape exactly (a bare `tkwait visibility` of their own form, the unmark as the last line):
`edit_prop_legacy` and `input_line` (see F2 below).

### Rows, each seen red (the last pass)

All in `test_execute_tcl_dialog_one_press_at_a_time_2267.tcl`. Red = the suite on the code as I
found it (`XSCHEM_SHAREDIR=Gl1/found`, a copy of `src/xschem.tcl` taken before my first edit;
`Gl1/out/raw_red2267_logdir.out`: `RESULT: 7 FAILED (27 passed)`, the seven below and no other).
Green = the same start on the copy (`OVERALL: ok (34 checks)`).

| row | what it drives | red on the code as found (got) | green (expected) |
|---|---|---|---|
| **K2** | the reader's S5 with REAL keys: an unsaved edit, the text `k_hold ; xschem clear schematic` (1.5 s of work, then until the key sender's mark), Shift+Return, 0.6 s, Escape; then, at the box, a hand that waits for it and types Escape; then R1 selected and the real key Delete on the sheet | no box was seen (`{}`), busy count `+1`, Delete took R1: `0` | one box `Ask Save`, the sentence of `Close` once, Escape answers Cancel, busy count `+0`, Delete took R1: `1` |
| **K3** | the same with Shift+Return and Escape in ONE burst, sent while the suite holds xschem's loop | as K2: `{}`, `+1`, `0` | as K2 |
| **W1** | `ask_save` asked by a script and its box destroyed at the first idle moment after (before it passed its wait), `wm_fix` off; then Delete on the sheet | `1 {bad window path name ".dialog"} 1 0 {} {} 0` (raised; busy count `+1`; Delete `0`) | `0 {} 0 0 {} {} 1` |
| **W2** | the same with `wm_fix` on (the first wait) | `1 {window ".dialog" was deleted before its visibility changed} 1 0 {} {} 0` | `0 {} 0 0 {} {} 1` |
| **Q3** | the reader's Q3h: a text waits by itself, the keyboard on the sheet and the dialog under the main window, the menu's entry; then R1 selected and the REAL keys Delete, Escape | `{kbd 0 .drw}`, `{keys 0 0}`: the keyboard stayed on the sheet, R1 was deleted, the dialog stayed | `{kbd 1 .tclcmd}`, `{keys 1 1}`: R1 stays, Escape closes the dialog |
| **N4** | a text waits by itself, `Close`, the entry, `puts a_refused_text`, `Evaluate` (refused), the corner, the entry | the dialog shows the FIRST text | the dialog shows `puts a_refused_text` |
| **E1** | a text that ends with `error "boom_with_no_dialog_up\nits second line"` after `Close`; the same with the dialog opened again before its end | no line in the Command window (`{}`) | one line, `... closed: boom_with_no_dialog_up`; with a dialog up the error is in its pane and the Command window gains no line |

**Each half of L1 alone** (point 99: a row is red without what it guards), the final code with one
half put back as found (`Gl1/no_l1a`, `Gl1/no_l1b`): without L1a
(`raw_red2267_no_l1a.out`) `RESULT: 2 FAILED (32 passed)`: K2 and K3 (no box was seen: it was
destroyed under its wait and answered Cancel; the busy count `+0` and Delete `1`, which is L1b at
work); without L1b (`raw_red2267_no_l1b.out`) `RESULT: 2 FAILED (32 passed)`: W1 and W2 (raised,
busy count `+1`, Delete `0`). So K2 and K3 guard L1a, W1 and W2 guard L1b, and neither pair is
green by the other half.

How the order is forced (point 69): in K2 the text itself does not ask before the sender has typed
every key (`k_hold` polls, without the event loop, for a file the sender's shell writes after
`real_keys.py` has ended; 20 s bound; the row's second value says the keys were all typed before
the text asked); in K3 the keys are sent by a synchronous `exec`, so xschem's loop reads none of
them before all are in the queue. In Q3 the keyboard is waited for with a bound (5 s) and Escape,
which closes the dialog, is the witness that the two keys were read. No row reads the keyboard at
once after a box has gone.

Rows changed: the steps `esc` and `rescape` of the suite (rows D5, D1b, D5b, D6, D6b, F1, L1 and
K1) call `box_past` first: where the box up is `Ask Save`, the key is sent once the box holds the
pointer (15 s bound); at a question of `alert_` nothing is waited for. That is K1's "a hand that
waits for the box"; no expected value of an older row changed (all 27 green on the copy and on the
code as found).

The 2269 suite on the code before the item (`XSCHEM=/home/analog/g13trunk/src/xschem`,
`Gl1/out/raw_before2269_display.out`): `RESULT: 16 FAILED (5 passed)`, no
`suite ABORTED` line (the closing reader's run of the suite as it was: aborted at the first row G,
13 FAILED, 2 passed). Green there: F1, F2 and the three rows G (that code against itself: rows G
cannot be red there by their make, as the reader wrote). Red and ASKED: H-1024x600, H-1366x768,
H-1920x1080 and U1, beside the twelve that were red there before (P1, A, E and S at three rooms,
S2, F3). On the copy the suite is as it was: 21 checks on the display arm and on `--logdir`.

### Choices I built that the rulings do not spell out (the last pass)

1. **Both waits of `ask_save` (L1b).** Asked: "its `tkwait visibility` under a `catch`". The proc
   has two; the first runs only with `wm_fix` on. Built: both, with the same line after each
   (EVERY way out; row W2 is red without the first). Other: the last alone. Undo: the `catch` and
   the line after the `wm_fix` wait are taken out.
2. **An Escape before the box is past its wait says the sentence of `Close` (L1a).** Asked: "what
   it does with no box up while a text is under way (the sentence of `Close`): nothing is
   destroyed". With truly no box up Escape CLOSES the dialog (R2, row N1). Built: `tclcmd_close`
   is called as before; with the box made (its label there) that is the sentence and both stay.
   Other: close the dialog and leave the box. Undo: none needed for the other side but a
   `destroy .tclcmd` in that branch.
3. **The keyboard goes to the window `.tclcmd`, by `focus` without `-force` (L2).** Asked: "gives
   it the keyboard, as every other pick of the entry does". After every other pick the keyboard is
   in `.tclcmd` (the window), not in its text field. Built: `focus .tclcmd`. Measured by a hand's
   pick (a real pointer on the menu bar, 1366x768, `Gl1/pc3_a1366.log`): "the keyboard was in
   {.drw}, is in {.tclcmd}", the key Delete typed next leaves R1 on the sheet. Other: the text
   field (a letter typed next would go into the text); `-force` (takes the keyboard from another
   program when a script calls `tclcmd`). Undo: one word.
4. **Where the refused text is stored (L3).** Built: in the refusal of `tclcmd_ok_button`, into
   `tclcmd_txt`, in `tclcmd_close`'s form. Other: the corner's script stores the field (the corner
   would then keep every text, evaluated or not: wider than ruled). Undo: the line is taken out.
5. **The line of L4.** Built: the wording above; "an error" is Tcl's code 1 (a text that ends
   with `return` or `break` says nothing); the first line of the message; the pane's tag `note`
   (the colour `flat_netlist_say` uses). No line on standard error. Other: also on standard error
   where the Command window is closed (COMMON point 79; see F3). Undo: the `ciw_echo` line.
6. **`esc` and `rescape` wait for the pointer's hold** (above). Other: leave the steps; a key sent
   while the box is on the screen for Tk and not yet past its wait would then say the sentence
   instead of answering (a red by the machine's pace). Undo: `box_past ;` in the two steps.
7. **K2's text** is `k_hold ; xschem clear schematic`, not the reader's `after 1500 ; ...`: the
   1.5 s are in `k_hold`, which then also waits for the sender's mark. **Q3's keys** are Delete
   and Escape, not the reader's `q`: on the code as found `q` opens a form of the sheet that
   waits, and the red run would stand at it. Undo: the reader's text and key in those rows.
8. **Issue 2267's Open cards 5, 6, 7** (L1, L3, L4) and its stamp `open=7`: each ruling of this
   pass that a designer can notice is a card with its undo. Other: only the undo clauses on the
   four old cards. Undo: cards 5 to 7 are taken out and the stamp says `open=4` again.
9. **No new tip.** The existing question's `why` is true as typed; its proof quotes the refusal
   line of `tclcmd_ok_button`, which is why L3's line stands in front of that line and does not
   change it. Other: a second question about the Escape typed early. Nothing to undo.

### What changed that nobody asked for (the last pass)

- The line `catch {uplevel #0 $tclcmd_txt} tclcmd_cmd` of `tclcmd_ok_button` now begins `set
  code_ [` (L4 needs the code). The old text is still in it.
- Nothing else: `git diff` of `src/xschem.tcl` against the code as found is 12 lines of code changed or added in four procs (`Gl1/last_pass_xschem_tcl.diff`: 36 lines added, 13 taken out, comments counted).

### Gaps I know of (the last pass)

- The user's own X server; a window manager other than openbox.
- `wm_fix` on with real keys (row W2 drives the wait itself, not the Escape; see F4).
- L4's line with the Command window closed or never made (read, not driven; see F3).
- F8's road (a box that never passes its wait): not driven; what L1b does there is read (F1).
- The session's log on the roads of K2, K3, Q3, N4 and E1: no row replays it (row L1 is the
  item's row about the log and is green on `--logdir`).
- The suites of the tree that name `ask_save` and are NOT registered: run, each once per arm
  (17 suites: the 13 that name it and 4 of the family's; `SUITE_TIMEOUT=90`): 13 PASS and 1
  self-skipped on `--nogui`, 13 PASS on the display arm; NOT green: `test_ciw`,
  `test_ciw_puts_capture`, `test_context_menu_descend_refusal_0249` (`NORESULT` on both arms) and
  `test_descend_symbol` (`TIMEOUT` after 90 s on the display arm). The same seven runs on the code
  as found (`XSCHEM_SHAREDIR=Gl1/found`) end the same way, each: older, not this pass's, and
  nothing gates them.
- The label half of L1a (F3 of the closing read) has no row of its own (decision 4 below).
- The session's log was not replayed over any road of this pass.

### Findings (the last pass)

#### F1 LOW, by reading (L1b as ruled, on F8's road): a click on `Yes` or `No` at a box that never passed its wait is answered as Cancel, with no word

On the road the closing reader's F8 describes, the box is on the screen and `ask_save` is still
in its `tkwait visibility`. A click on a button destroys the box under that wait; `ask_save` now
answers Cancel whatever the button was (the ruling's words; before, it raised into its caller and
the busy count stayed up). Nothing is saved, nothing cleared, the sheet takes keys again; the
designer who clicked `Yes` sees the box go and nothing happen. The other choice is one word:
`return $tctx::rcode` (the answer of the button that was pressed). Not built: the ruling says
Cancel, and F8's cause is the fourth batch's card.

#### F2 LOW, older, by reading: `edit_prop_legacy` and `input_line` have the shape `ask_save` had

Each marks the window busy, waits in a bare `tkwait visibility .dialog` and unmarks in its last
line. A form destroyed under that wait leaves the count up, as F1 of the closing read did. No
hand's road was looked for. Not changed (ruled).

#### F3 LOW, by reading: L4's line is in the Command window's pane alone

`ciw_echo` writes into the pane also when the Command window is closed (it is only withdrawn), so
the line is there when the window is opened again; where the Command window was never made
nothing is said. COMMON point 79 asks for standard error then. Not built: the ruling names the
Command window, and `puts stderr` at that place goes into another door's text when one is under
way (`redef_puts`).

#### F4 LOW, by reading: with `wm_fix` on, an Escape read under the box's FIRST wait closes the dialog

At that moment the box has no label yet, so `tclcmd_box_up` answers no box and `tclcmd_close`
closes the dialog (as with no box up); the box comes and waits, and the text's end is safe for the
dialog that is gone (row N1's road). `wm_fix` is off unless a settings file turns it on.

### What the driver must decide (the last pass)

1. F1: Cancel (as ruled and built) or the pressed button's answer for a box destroyed under its
   wait by a click (one word in two lines of `ask_save`).
2. F3: leave L4's line in the Command window alone, or add standard error where it is closed.
3. Choice 3: the keyboard on the window `.tclcmd` (built) or in its text field.
4. The label half of L1a (F3 of the closing read) has no row of its own: no hand's road reaches it (the reader's scene needed `focus -force`); a row of that make can be added, or it stays read.

### About my own runs (the last pass)

- **309 starts**, ONE process tree at a time, each behind `sh /home/analog/gbs15/R14/ok_to_run.sh`
  and as `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private TMPDIR=/home/analog/t14/gl1 ...`,
  through `tests/headless/run_suites.sh` or `timeout 400 tests/headless/gated_xschem.sh` on a private
  Xvfb: `Gl1/suites.log` has one line per start (308) and the look is one more. Three chains, each
  of which waited with a bound for the one before and started nothing meanwhile; one probe
  (`Gl1/q3h.tcl`, the reader's scene Q3h with a harmless key). No build (Tcl only), no agent, no
  `kill`. One run ended at a `timeout` (the unregistered `test_descend_symbol`, 90 s, twice: on
  the copy and on the code as found). Three times a `tclsh` text check of under a second
  (`issue_stamp.tcl`) ran beside a suite of mine: against point 57's letter, said here.
- **The item's three suites, on the final code** (`run_suites.sh`; and each once as the regression
  starts it, `gated_xschem.sh --pipe -q` with `--nogui --nolog` and with `--logdir`: a whole line
  `OVERALL: ok (...)` each time):

  | suite | `--nogui` | display | `--logdir` | display, 1366x768 |
  |---|---|---|---|---|
  | `test_execute_tcl_dialog_one_press_at_a_time_2267` | 1 check, `skip:` the 33 rows of the dialog | 33, `skip:` L1 | 34 | 33, `skip:` L1 |
  | `test_tall_question_box_scrolls_2269` | 1, `skip:` the boxes | 21 | 21 | 16, two `skip:` lines (the rows of the room 1920x1080) |
  | `test_replayed_quit_box_takes_keyboard_2227` | 0, `skip:` (a display only) | 16 | 16 | 16 |

  The raw starts: 2267 `OVERALL: ok (1 checks)` and `ok (34 checks)`; 2269 `ok (1 checks)` and
  `ok (21 checks)`; 2227 `ok (16 checks)` (`--logdir`; it is in `dcases` alone).
- **Every suite of `tests/headless` that names `ask_save` or `Ask Save`**: 110 files name it; 4 are
  helpers (`door_in_hand_lib_2113`, `quit_road_lib`, `scratch`, `undo_look_helpers_2047`), 3 are
  the item's (above), 90 are registered suites and 13 are not registered. **The family of the
  repair pass** (its 40 suites) adds 22 registered suites that do not name it and 4 unregistered
  ones. The 112 registered suites, each once on `--nogui` and once on the display arm (224 runs):
  `--nogui` 104 PASS and 8 self-skipped (a display only), display 112 PASS. No red, no timeout.
  The 17 unregistered: under Gaps.
- **The fences**, last, on the final papers: `test_startup_quiz` (`--nogui` 737, display 822),
  `test_issue_stamp` (102; once more after the last edit of an issue file: 102),
  `test_no_untitled_litter` (28 and 29), `test_registered_banner_1626` (10), `test_home_isolation`
  (123), `test_ase_saved_results_1705` (85), `test_wait_marks_same_window_1963` (3 and 15),
  `test_audit_classifier` (75): all PASS. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok
  (0 problems)`. `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14g`: `dcases: 504
  entries, last=headless/test_no_untitled_litter, dups=0`, `quiz: complete=1 questions=540`,
  `stray entries outside the lists: 0`.
- **The look card** `/home/analog/gbs15/R14/Gp1/G_look.md`: not changed (no step shows what this
  pass changes: in step 6 a box is up, in step 9 the dialog is made anew). Rehearsed once as typed
  at 1366x768 under openbox, the card's start line run verbatim in a throwaway HOME with a copy of
  the user's settings, real pointer and keys (the reader's runner and the pass's stepper, copied
  into `Gl1/reh/`): `Gl1/reh/logs/look1366.txt`, 12 steps, each as the card says (step 2: the box
  `Alert` 775x683, its lower edge at 721 of 768, `Yes` and `No` whole; step 6: the dialog above
  the main window, the box above the dialog; step 11: a new last line `3`; step 12: xschem ended
  with no question, exit 0).
- **The shared logs**: `/tmp/Xschem.log*` newest `13 00:41:44` before my first start and after my
  last: no start of mine wrote there (the look's log was `/home/analog/t14/gl1/Xschem.log`,
  removed by its path).
- **Emergency-save folders**: 19591 at my start, 19694 at my end. The 103 that appeared, with
  their birth times, are in `Gl1/emerg_new_end.txt`; none removed (point 107). By their times:
  82 were born while the registered suite `test_level_file_of_another_session_1999` ran in my
  chain (05:06:58 to 05:07:40), 10 during `test_quit_asks_first_1978` (05:09:43 to 05:09:48), 5
  during `test_discard_removes_autosave_1980` (05:02:27 to 05:02:31): suites of the tree that
  this pass did not change; I did not look into why they leave them. Three (`tb_UdQHKXxm2D`,
  `tb_VPdQS6XiAR`, `tb_qhYJ3BwIPC`, 04:53:46 and :47) were born while a raw start of the 2267
  suite ran; its sixteen other starts left none. Two (`tb_Fm47Jo1bh6`,
  `tb_ceTlsc7F3k`, 04:49:21 and :22) and one (`r7_sY3uH45Za6`, 04:37:22) were born while no xschem
  of mine ran (my chain stood in the guard; before my first start).
- **Autosave files**: the copy 0 at my start and 0 at my end; `/home/analog/g13trunk` 2 and 2 (the
  two the reader named). No `untitled*` at the copy's root. `git status --short`: 11 lines.
- **`/home/analog/t14/gl1`**: empty at my end. No process of mine is left.
- **Trees**: written only in the copy, in `Gl1` and in my temp folder. `/home/analog/g13trunk`:
  its binary run once, read only. The reader's folders: read, and three files copied out of them
  (`real_ptr.py`, `pc3.tcl` as `q3h.tcl`, the runner and stepper of the look).
