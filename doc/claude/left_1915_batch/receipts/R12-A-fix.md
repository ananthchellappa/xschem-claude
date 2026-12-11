# R12-A: the Calculator's engine: a token that begins with a number, and `ravg()` with a negative window (issues 2163 and 2164)

Item A of the twelfth round, builder's receipt. Copy `/home/analog/g12a` (a linked worktree at
the round's base `5482231da`); the code before the round `/home/analog/g11z` (read only, its
binary run through this copy's launchers with `XSCHEM=`); probes and logs
`/home/analog/gbs15/R12/A/`. Started 22:05:22 (MST, 2026-12-10, by `date`). The receipt was
closed at 00:37:06 on 2026-12-11 (`date`). The guard waited 4800 s for the round's HOLD file
(22:19 to 23:39; the driver's message says that wait does not count) and 600 s more for the
load (the `*.wait` files beside the logs): 152 minutes on the clock, 72 less the HOLD, of the
130 allowed. The code and the papers were written during the HOLD; the runs came after it.

**C functions and procs changed or added** (full names; no argument list changed):

- `src/save.c`: `rpn_number()` ADDED (static, right above `plot_raw_custom_data()`);
  `plot_raw_custom_data()` changed in three places: the number arm of the loop over the tokens
  (one condition), the head of `case RAVG:` (the refusal) and the walk of `case RAVG:` (the
  bound). `ravg_store()`, `raw_add_vector()`, `atof_spice()` (`src/editprop.c`) are not touched.
- `src/wave_viewer.tcl`: `wviewer::rpn_number` ADDED, `wviewer::rpn_number_msg` ADDED (both
  right after `wviewer::validate_rpn`); `wviewer::validate_rpn` (two lines of its loop and its
  header comment), `wviewer::expr_lost_why` (one class, `number`), `wviewer::expr_lost_msg` (one
  kind, `number`).
- `src/calculator.tcl`: `calc::aq_name_back` (the token of the new sentence is named as
  typed); two comments at `calc::rpn_bad_token` brought in step. `calc::ix_meas_prep`,
  `calc::meas_eval`, `calc::et_check_text`, `calc::rpn_tokens`, `calc::rpn_bad_token`,
  `calc::et_operand`: read, not changed.
- `src/startup_quiz_bank.tcl`: two questions added, `postfix-number-is-whole` and
  `ravg-negative-window`, under a new topic `Postfix texts` (`Calculator` is at its cap of six).
- Tests: `tests/headless/test_calc_number_token_2163.tcl` (new, both lists),
  `tests/headless/test_ravg_negative_window_2164.tcl` (new, both lists),
  `tests/headless/test_calc_meas_expr_arg_2145.tcl` (band ME7: two texts turned, one row
  added), `tests/headless/del_negative_arg_child.tcl` (mode `mem`: a negative `ravg()` added, so
  row DN11 of `test_del_negative_arg` holds it under valgrind), `tests/run_regression.tcl` (two
  lines in each list, before `"headless/test_no_untitled_litter"`).
- **Repair pass 2 changed or added besides** (see `## Repair pass 2`): `rpn_number()` and the
  delimiter string in `plot_raw_custom_data()` (`src/save.c`); `wviewer::rpn_split`,
  `wviewer::rpn_number_tail`, `wviewer::rpn_number_cut`, `wviewer::atd_err_wrap` ADDED,
  `wviewer::rpn_number`, `wviewer::rpn_number_msg`, `wviewer::validate_rpn`,
  `wviewer::expr_lost_why`, `wviewer::expr_lost_msg`, `wviewer::atok_report`,
  `wviewer::add_trace_dialog` changed (`src/wave_viewer.tcl`); `calc::rpn_tokens`,
  `calc::status`, `calc::aq_name_back`, the variable `calc::engine_wsp` and five comments
  (`src/calculator.tcl`); `ase::ui::value_cell` (`src/ase_window.tcl`); the quiz entry
  `postfix-number-is-whole`; `tests/headless/test_calc_engine.tcl` (band CE13) and
  `tests/headless/test_calc_buffer.tcl` (band CB1), rows turned; `doc/claude/TEST_LESSONS.md`
  (first cut) and `doc/claude/specs/calculator.md`.
- **The last pass changed or added besides** (see `## Last pass`): `wviewer::rpn_number` (the
  signs as escapes), `wviewer::add_trace_dialog` (two `grid rowconfigure` lines, the label's
  anchor), a comment in `wviewer::atok_report`; comments in `src/calculator.tcl`,
  `tests/headless/test_calc_buffer.tcl`, `tests/headless/test_calc_engine.tcl`;
  `tests/headless/calc_number_token_child.tcl` NEW (a helper, no suite); bands NT13 and NT14
  of `tests/headless/test_calc_number_token_2163.tcl`.
- Papers: issues 2163 and 2164 (both numbers used); issue 2145 (Open 2 closed with a pointer,
  the stamp's count, one Limits line); issue 1629 (the older record of the `ravg()` fault: items
  1 and 2 answered, restamped `partial`); `doc/claude/specs/calculator.md` (section 3.1: the
  number rule and `ravg()`'s window; one stale sentence marked); this receipt.

## Last pass

After the closing read of repair pass 2 (`/home/analog/gbs15/driver/verify12_Ac.md`: 0 HIGH, 2
MEDIUM, 4 LOW, all six made by the pass; its probes `/home/analog/gbs15/R12/Av/c2/`, read, not
changed). Started 03:21:07 on 2026-12-11 (`date`). Closed at 03:33:21 (`date`): 12 minutes on the clock, of which the guard waited 120 s for the load (`lpf_logdir.wait`), of the 25. **Where this section differs from
the sections below, this section is the present state**; `## Join` and `## Cards` are brought
up to it.

### What changed

1. **F1 MEDIUM, the Add Trace form dragged short** (the user's rule: forms keep their
   buttons in view). Which way was chosen: the grid's row weights, in
   `wviewer::add_trace_dialog`. The list's row has weight 1000 (it had 1), the refusal
   line's row has weight 1 and a least height of one line (it had none), the row of buttons
   has no weight; the refusal label's text stands at the top of its row (`-anchor nw`, it was
   `w`). So in a form that is too short the list gives way first, then the sentence's lines
   below its first, never the buttons; in a form made taller the list takes the room as
   before. `wviewer::atok_report` still holds the form's size from the first refusal on (so
   the form neither grows nor moves) and is otherwise unchanged. Card C-A7 says what gives
   way.
2. **F2 MEDIUM, the three unit signs as escapes.** The two expressions of
   `wviewer::rpn_number` and every string of `tests/headless/test_calc_number_token_2163.tcl`
   hold the signs (and the suite's other characters above 7F: the micro sign, the blanks of
   band NT9) as `\u` escapes. They held the characters themselves: the tool this session
   writes files with turns a typed escape of that shape into the character, so the receipt's
   "as `\u` escapes" and the suite's comment were untrue. The suite's file now holds no byte
   above 7F (row NT14 reads its own file); `src/wave_viewer.tcl` holds none in the code of
   `wviewer::rpn_number` (the same row; the file's older comments and labels hold others,
   not this item's). `src/save.c`'s rule was bytes from the start.
3. **F3 LOW**: card C-A5 says that the sentence shows the token as typed and that a
   no-break space is drawn like a space there. No code.
4. **F4 LOW**: the comments that still described three delimiters are true: the header of
   `calc::rpn_bad_token` and two more in `src/calculator.tcl` (the header of
   `calc::rpn_of_text` and the block above `calc::engine_space`), two in
   `tests/headless/test_calc_buffer.tcl` (the file's head and above `engine_tokens`), two in
   `tests/headless/test_calc_engine.tcl`.
5. **F5, F6 LOW**: `## Join` names `calc::engine_wsp`, `test_calc_buffer`, the spec, the new
   child and the form's weights; cards C-A5, C-A6, C-A7 each say what was asked, what was
   chosen, the other option and how to undo; card C-A8 is added for the saved trace's
   sentence.

### The rows, and how each was red

Written before the code was changed and run on the copy as it stood
(`/home/analog/gbs15/R12/A/lpred_display.sum`: 3 FAILED, 52 passed; `lpred_nogui.sum`: 2
FAILED, 42 passed; logs `logs/lpred_*`). In the first of the two runs band NT14 aborted by a
slip of the row itself (a variable name the file had taken); corrected before the second.

| row | what it holds | red before the change |
|---|---|---|
| NT13 (1, display) | the form set to 420x240, 300x220 and 807x200; at each a refusal of few lines (`v(lp) 1k5 *`) and of many (an unknown name of 90 characters): the form keeps that size, `OK` and `Cancel` are whole inside the form (their `winfo` geometry against the form's) and on the screen, the sentence's first line stands above the buttons | `{420x240 long: OK, Cancel, the first line in view = 0 0 1}`, the same at 300x220 and 807x200 |
| NT13 (2, display) | the form as it comes up has both buttons whole inside it; a fresh form set to 420x240 and then refused for the FIRST time keeps them | `{1 1 1} {0 0 1}` |
| NT14 (1, both arms) | a child xschem started with `LC_ALL=C` (`tests/headless/calc_number_token_child.tcl`, ASCII only; its `encoding system` is `iso8859-1`): `5` and the ohm sign, the Greek capital omega or the degree sign reads 5 in the engine (560 at 2 ms after `v(out)`), passes the check, `wviewer::rpn_number` 1, 570 on the Calculator's road; `5` and a copyright sign, an A or an a with a circumflex, a broken bar, an I with a circumflex, the micro sign or an e with an acute: refused by both halves, and the Calculator says a sentence | ohm and omega: `check refuses mirror 0 ok 0`; the five from copyright to the I: `engine REFUSED check passes mirror 1 ok 1 value 0 said 0` (0 with no word) |
| NT14 (2, both arms) | the code of `wviewer::rpn_number` holds no character above 7F; the suite's own file holds none | `{1 1 1}` |

The suite: 44 checks without a display (42), 56 with one (52).

### What was run

One process tree at a time, each start behind the guard, niced, `env -u DISPLAY
AUDIT_DISPLAY=private`, through `run_list.sh` (verdicts `/home/analog/gbs15/R12/A/lp*.sum`,
whole outputs `logs/lp*`). No build: no C was changed.

| run | when | suites | verdict |
|---|---|---|---|
| the new rows on the copy as it stood (`lpred_display.sum`, `lpred_nogui.sum`) | 03:23 | `test_calc_number_token_2163` | 3 FAILED (52 passed) with a display, 2 FAILED (42 passed) without |
| after the change (`lpa_*.sum`) | 03:24 | the same on both arms and at 1366x768; `test_wave_trace_menu` on the display | 44, 56, 56 checks ALL PASS; 407 |
| **no display, after the last edit of a code or suite file** (`lpf_nogui.sum`) | 03:25 to 03:27 | the six named suites, `test_startup_quiz`, `test_del_negative_arg`, `test_issue_stamp`, `test_home_isolation`, `test_no_untitled_litter` | 10 PASS; `test_calc_buffer` `SKIP` (a display-only suite: `self-skipped`, no X) |
| **the display, a private Xvfb** (`lpf_display.sum`) | 03:27 to 03:29 | the six, `test_startup_quiz`, `test_calc_widgets`, `test_wave_viewer`, `test_del_negative_arg` | 10 PASS |
| **`--logdir`** (`lpf_logdir.sum`) | 03:29 to 03:31 | the six, `test_startup_quiz` | 7 PASS |
| **the display at 1366x768** (`lpf_1366_display.sum`) | 03:32 | the six | 6 PASS |
| after the last edit of an issue file (`lpf2_nogui.sum`) | 03:32 | `test_issue_stamp`, `test_no_untitled_litter` | PASS (102), PASS (21) |

Counts, without a display / display / `--logdir` / 1366x768: `test_calc_number_token_2163` 44
/ 56 / 56 / 56; `test_calc_meas_expr_arg_2145` 22 / 30 / 30 / 30;
`test_ravg_negative_window_2164` 10 / 10 / 10 / 10; `test_wave_trace_menu` 71 / 407 / 407 /
407; `test_calc_engine` 335 on all four; `test_calc_buffer` SKIP / 132 / 132 / 132;
`test_startup_quiz` 641 / 726 / 726; `test_home_isolation` 123 (row G2 takes the suite's
child start as it takes `test_del_negative_arg`'s); `test_del_negative_arg` 21 / 24.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `info complete` is 1
for the six Tcl files the pass changed or added. `skip:` lines of the own suite: NT8, NT12,
NT13 without a display, none with one. No `TIMEOUT`, no `NORESULT`, no `kill`; the one list
ran as a background task of the session and ended by itself.

### What is NOT done

- The other half of the closing read's F2: a lone byte of a broken UTF-8 sequence after a
  number (only a script's own conversion hands one) is a number to the check and a name to
  the engine. Not changed; issue 2163, Limits.
- The form's rows set the size with `wm geometry` and press through `wviewer::add_trace_ok`;
  no pointer drag, no pressed `OK`, no real menu (the closing read's `b2.tcl` does those and
  was not run again). A form dragged shorter than its six fixed rows and the buttons need
  (under about 200 px) was not measured: nothing can give way there.
- The look card L-A1 was not rehearsed again (no step of it changed); 1920x1080 for the
  short form is the suite's own display arm, the user's Windows X server is not rehearsed.
- Time and memory were not measured again; the whole regression was not run.

## Repair pass 2

After the second reading (`/home/analog/gbs15/driver/verify12_A1.md`: 1 HIGH, 2 MEDIUM, 7 LOW)
and the driver's rulings on it (`/home/analog/gbs15/R12/rulings12_A1.md`, R1 to R8). Started
02:22:04 on 2026-12-11 (`date`). This section was closed at 02:57:01 (`date`): 35 minutes of the 60, the guard never waited (no HOLD, the load under its bound; the `rp2*.wait` files are empty). The pass is a first cut (COMMON 64). **Where this
section and the first cut's sections below differ, this section is the present state**;
`## Join`, `## Cards` and `## What the driver must decide` are rewritten, the other sections
are the first cut's record (its sentence, its counts and its look card are no longer true).

### What changed, by ruling

- **R1 (F1 HIGH): the engine splits a text where the check splits it.** In
  `plot_raw_custom_data()` the delimiter string of `my_strtok_r()` is `" \t\n\r\f\v"`.
  Every other place that cuts a postfix text, by grep (`my_strtok_r(` in `src/*.c`; `\S+`,
  `split`, `engine_wsp` in `src/*.tcl`):
  - `calc::rpn_tokens` (the Calculator's count of the engine's tokens): the same six now.
  - `calc::engine_wsp` (what `calc::engine_space` and `calc::token_sep` ask before a keypad
    key writes a separator into the buffer): the same six now. Found by the display run, not
    by my grep (row CB1 of `test_calc_buffer` went red): finding F10.
  - `wviewer::validate_rpn` and `wviewer::expr_lost_why`: they scanned with `\S+`, which in
    Tcl also splits at a no-break space, an em space and other Unicode blanks. They now scan
    with the new `wviewer::rpn_split`, the same six. So the three splitters are one set: a
    blank of another kind separates nothing for any of them, and the token that holds it is
    refused by name (card C-A5; before, the check passed such a text and the engine
    answered 0 with no word, as the reader's F1 for a carriage return).
  - NOT on this road, left as they are: the other `my_strtok_r()` calls of `src/save.c` (a
    command line; a line of a results file, cut at `", \t\n"`); the splitters of
    `src/draw.c`, which cut a graph's `node=` into its TRACES (at a line feed, and at
    `"\n\t "` outside quotes) and hand each trace's text whole to the engine; the `\S+` scans of
    `src/wave_viewer.tcl` and `src/ase_window.tcl` that only COUNT the words of a text to tell
    an expression from one name (a text with a no-break space in it is then one name, refused
    by the check); `wviewer::repair_current_expr` and `wviewer::trace_yunit` (they rewrite or
    classify a text that the check has passed); the readers of decks and state files in
    `src/ase.tcl`.
- **R2 (F2 MEDIUM): a number with a unit of the closed list reads again.** `rpn_number()`:
  after what `strtod()` takes, a unit of ASCII letters, `%`, the degree sign (bytes C2 B0),
  the Greek capital omega (CE A9), the ohm sign (E2 84 A6), and `/` where it is not the unit's
  first character. `wviewer::rpn_number` is the same rule in two regular expressions (the
  signs as `\u` escapes: untrue when this was written, the file held the characters
  themselves; true since the last pass, `## Last pass`). `1V/s`, `1e6V/s`, `50Ω`, `90°`, `25°C`, `100%`, `10%`, `5nV/rtHz`,
  `2V/V` read the number they read before the round; `1k5`, `9_9`, `2*vt(out)`, `3/4`, `1/x`,
  `10um2`, `1e+`, `1.2.3`, `1,5` and `10µ` (both codes of the micro sign) are refused. The
  table of issue 2163 and card C-A1 are made anew from a new measurement (`t3.tcl`,
  `t3_before.txt`, `t3_after.txt`: 114 tokens).
- **R3 (F3): a window of 0 is left.** Nothing built. Card O-A2's "Today" is what the reader
  measured, its recommendation is `leave`; issue 2164 names the window that is not a number
  (its "What it does now", item 4) and its Open 1 no longer says "no word".
- **R4 (F4, F9): the forms.**
  (a) The sentence is `'<token>' is not a number and not a vector; write 1.5k or 2ms`
  (`wviewer::rpn_number_msg`; its words after the token stand once, in
  `wviewer::rpn_number_tail`). `vector` is kept: the word of the check's older sentence is
  `raw variable`, six characters more than the line holds (not measured in pixels by me: the
  reader measured the sentence with `vector` at 576 px of 609). Row NT12 measures the
  sentence with the line's own font and room and reads the line after the real `Eval` press.
  The saved trace's sentence (`wviewer::expr_lost_msg`) is shortened with it.
  (b) `wviewer::rpn_number_cut`: the token of that sentence cut in its middle. The
  Calculator's line (`calc::status`) cuts the token to 24, 20, 16, 12, then 8 characters
  until the sentence fits the line; the history and the Command window get the message
  whole. The Add Trace form (`wviewer::atok_report`) and a row's cell
  (`ase::ui::value_cell`) show a token longer than 24 characters as 24.
  (c) Graph > `Add Trace...`: the refusal line wraps at the width the form gives it
  (`wviewer::atd_err_wrap`, bound to the line's `<Configure>`), and `wviewer::atok_report`
  holds the form's size as it stands before it sets the text. Row NT12: the form's width,
  height and place before and after three refusals, and with the form dragged to 420 px.
  (d) The places that hold the words moved together (`## Join`).
- **R5 (F5 MEDIUM): look card L-A1** written anew (`## Cards`) and rehearsed AS TYPED at
  1366x768 in a throwaway HOME: `reh/logs/c2_as_typed_1366.txt` (the first try,
  `PROBE ERROR: unknown keysym "~"`, was the probe's typing library, not the product: the
  field's keys are now sent one by one). With `~/r12try_a/run` typed, the session's run
  directory is `<HOME>/r12try_a/run`, the run's seven files are there and
  `~/.xschem/simulations` holds none.
- **R6 (F6, F8): papers.** Issue 2164 says what a sheet's graph shows for a negative window;
  the comments above `calc::rpn_opstack` and `calc::meas_sep` are true (and the ones at
  `calc::rpn_tokens`, `calc::rpn_bad_token`, `calc::engine_space`); `TEST_LESSONS.md` and
  `del_negative_arg_child.tcl` stand in `## Join`; card O-A1 and issue 2163 show the
  supply-net shape (`5v`).
- **R7**: C-A2, C-A3, C-A4 and issue 1629's restamp stand; C-A2 names what is still refused.
- **R8**: nothing built.

### The rows, and how each was seen red

All in `tests/headless/test_calc_number_token_2163.tcl` (42 checks without a display, 52 with
one; it was 28 and 34). Written before the code was changed and run on the copy as it stood
(`rp2red_nogui.sum`: 14 FAILED, 28 passed; `rp2red_display.sum`: 18 FAILED, 34 passed; logs
`logs/rp2red_*`); green after (`rp2a_*.sum`, and the last runs below).

| row | what it holds | red before the change |
|---|---|---|
| NT9 (1) | the reader's texts at its doors: `v(out) 2<CR><LF>*` on the Calculator's road (228 at the last point, no message), as a row, as a measurement in the window's arm and as a row (224), `v(out) 1.5k<CR><LF>*` (171000) | read 0 with no word |
| NT9 (2) | `xschem raw add` of the same text: 224 | the vector stayed 0 |
| NT9 (3) | the older half, `v(out)<CR><LF>2 *`: 224 and 228 | 0 with no word (before the round too) |
| NT9 (4) | with each of the six blanks, with CR LF and with a mix of all between `v(out)`, `2`, `*`: the engine reads 224, the check passes, `calc::rpn_tokens` counts three | red for CR, FF, VT, CR LF, the mix |
| NT9 (5) | a no-break space, an em space, an ideographic space, a next-line mark, a zero-width space: the engine refuses, the check refuses with a sentence, `calc::rpn_tokens` counts one | the check passed each |
| NT9 (6) | the two halves on the suite's lists (49 whole numbers, 15 numbers with a unit, 33 tokens that are none, 18 more that stay names) with each of seven blanks between the tokens | red |
| NT10 (1, 2, 3) | fifteen numbers with a unit: the engine alone and after a signal, `wviewer::rpn_number`, the check, a measurement in the window's arm and as a row | each refused |
| NT10 (4) | `value(100%, 2m)` in the window reads 100 | the sentence |
| NT10 (5) | eighteen tokens that stay names (`1/x`, `5/`, `10um2`, `1.2.3`, `1V/2`, the micro sign in both codes): refused by the engine, the mirror, the check, the window's arm and a row | a protection row; it was red in the first run by a slip of the row itself (`1,5` inside a measurement is two arguments), corrected before the code was changed |
| NT11 (1) | the product's sentence is the short one | the long sentence |
| NT11 (2) | `wviewer::rpn_number_cut`: a token of 61 characters shown as 24 and as 8; a token of 24, another sentence and an empty text handed back | no such proc |
| NT11 (3) | a row's cell shows the token cut, the row's Value keeps it whole | the cell held the token whole |
| NT12 (1, display) | the sentence for a token of eight characters is no wider than the line's room, and the line shows it whole after the real `Eval` press | cut in its middle |
| NT12 (2, display) | a token of 61 characters: the line shows the sentence with the token cut, `is not a number` and what to type in view, inside the room; the history holds the token whole | `is not a number` out of view |
| NT12 (3, display) | Graph > `Add Trace...` (`wviewer::add_trace_dialog`, the text put into its entry, `wviewer::add_trace_ok`): same width, height and place for `v(lp) 1k5 *`, a token of 61 characters and the older `unknown token` sentence with a long name | the form grew and moved |
| NT12 (4, display) | the form dragged to 420 px: it keeps that size for both sentences, the line's request is no wider than the form, `OK` and `Cancel` whole inside the form and on the screen | red |

Also run once on a display of 1366x768 (`AUDIT_SCREEN=1366x768x24`, `rp2_1366_display.sum`):
52 checks, all pass. The older row NT8 "the status line ... shows the token at its front" now
holds the whole line. Rows of the first cut that held the old words (`nt_msg`, NT6, NT7, NT8,
row ME7 of the 2145 suite, the quiz proof) hold the new ones; `10%` left the suite's list of
refused tokens.

**Rows of other suites that pinned the old state, turned** (each said it was pinned so that
closing the disagreement would redden it):
- `test_calc_engine`, band CE13, seven rows: the delimiter string read out of the C is the
  six; `calc::rpn_tokens` splits at each; two names joined by a `\r` are two tokens for both
  halves, and the product answers that text as it answers the two names with a space
  between them (`that expression leaves 2 values on the stack instead of one`; it answered a
  defined 0 with no message). Seen red after the change (`rp2_nogui.sum`: 2 FAILED, 333
  passed, my first turn of two of them was wrong), green after (`rp2b_nogui.sum`, 335).
- `test_calc_buffer`, band CB1 (display): the delimiter string; `calc::engine_space` answers
  1 for a carriage return; one row added for CR, VT and FF (no further separator, the
  engine's split has the operator alone); the two rows over "characters Tcl takes for a
  blank and the engine does not" run over the two that are left (a no-break space, an en
  space). Seen red after the C change (`rp2_display.sum`: 1 FAILED, 130 passed).

### The reader's probe of the two halves, with every kind of blank

`/home/analog/gbs15/R12/A/t4.tcl` (the reader's generator of 516 tokens, copied from its
`p1.tcl`; its result file `Av/sim/stock.raw` read, not changed): each token alone, and between
`v(out)` and `+` with a space, a tab, a line feed, a carriage return, a form feed, a vertical
tab, and a carriage return with a line feed: 4121 texts. After (`t4_after.txt`): the engine
takes 1641 and refuses 2480; **the check passes nothing that the engine refuses**; 49 texts
the engine takes and the check refuses, all of the older, declared kind (`nan(1)`, `NAN`,
`Inf`, `INFINITY`, `-nan`, `+inf` in each of the eight forms, and the empty text). Before
the round (`t4_before.txt`): 2053 differences, 2024 of them texts the check passed and the
engine refused.

### The reader's real doors again

The reader's `p8.tcl` (copied to `/home/analog/gbs15/R12/A/p8_readers.tcl`, not changed; the
real session window and Calculator on a private display of 1366x768; `p8_rp2.txt`), on the
copy after the pass, at 02:56:

| door | before the round (the reader) | after the first cut (the reader) | after the pass |
|---|---|---|---|
| the buffer holding `vt(lp) 2<CR><LF>*`, `Eval` pressed | `= 1.9966049  (at the last point)` | `= 0  (at the last point)` | `= 1.9966049  (at the last point)` |
| the buffer holding `value(vt(lp) 2<CR><LF>*,1m)`, `Eval` pressed | `... = 0.2704768850302397` | `... = 0` | `... = 0.2704768850302397`, the buffer takes the figure |
| the rows of a state file with such line ends | `wave`, `270.5m` | the same | the same |

### What was run

One process tree at a time, each start behind the guard, niced, `env -u DISPLAY
AUDIT_DISPLAY=private`; the runner is `run_list.sh` as before (verdicts
`/home/analog/gbs15/R12/A/rp2*.sum`, whole outputs `logs/rp2*`). One build: `make -C src`
after the C change, rc 0, no warning (`make2.log`); the C is not changed since.

| run | when | suites | verdict |
|---|---|---|---|
| the new rows on the copy as it stood, before any code change (`rp2red_*.sum`) | 02:27 | `test_calc_number_token_2163`, both arms | 14 FAILED (28 passed) without a display, 18 FAILED (34 passed) with one |
| after the change (`rp2a_*.sum`) | 02:30 | the same | 42 and 52 checks, ALL PASS |
| the first lists (`rp2_nogui.sum`, `rp2_display.sum`) | 02:31 to 02:43 | 53 without a display, 39 with one | 52 PASS and `test_calc_engine` 2 FAILED (my turn of two CE13 rows, corrected: `rp2b_nogui.sum`, 335); 38 PASS and `test_calc_buffer` 1 FAILED (row CB1, finding F10) |
| `--logdir` (`rp2_logdir.sum`), after the last code edit | 02:43 to 02:44 | the four own suites, `test_startup_quiz`, `test_wave_trace_menu` | 6 PASS |
| **the display, a private Xvfb, after the last code edit** (`rp2f_display.sum`) | 02:44 to 02:51 | 39: the D list of `arms.txt`, `test_wave_trace_menu`, `test_calc_engine` | **39 PASS** |
| **no display, after the last code edit** (`rp2f_nogui.sum`) | 02:51 to 02:55 | 53: the H list of `arms.txt`, `test_wave_trace_menu`, `test_ase_number_reader_decimal_1931` | **53 PASS** |
| a display of 1366x768 (`rp2f_1366_display.sum`) | 02:55 | `test_calc_number_token_2163`, `test_wave_trace_menu` | PASS (52), PASS (407) |

Counts, without a display / display / `--logdir`: `test_calc_number_token_2163` 42 / 52 / 52;
`test_ravg_negative_window_2164` 10 / 10 / 10; `test_calc_meas_expr_arg_2145` 22 / 30 / 30;
`test_del_negative_arg` 21 / 24 / 24 (valgrind ran: 0); `test_startup_quiz` 641 / 726 / 726;
`test_wave_trace_menu` 71 / 407 / 407. `test_calc_engine` 335 on both arms;
`test_calc_buffer` 132 (display; one row added). Fences without a display: `test_issue_stamp`
102, `test_home_isolation` 123 (row H7 green), `test_registered_banner_1626` 10,
`test_ase_saved_results_1705` 79, `test_wave_grid` 520, `test_no_untitled_litter` 21; on the
display `test_wave_grid` 774, `test_wave_viewer` 535, `test_calc_widgets` 271,
`test_calc_skeleton` 630, `test_calc_refusal_ciw` 28, `test_ase_dialogs` 408.

`skip:` lines of the own suites: NT8 and NT12 (and ME6) on the arm without a display, none on
the display or `--logdir`. No `TIMEOUT`, no `NORESULT`. The last edit of code was
`calc::engine_wsp` at 02:39; both whole lists and the `--logdir` arm ran after it. The papers
(issues 2163 and 2164, `TEST_LESSONS.md`, the spec) were last edited at 02:45, before the
no-display list's `test_issue_stamp`; `tclsh tests/headless/issue_stamp.tcl` after the last
edit: `ISSUE-STAMP: ok (0 problems)`; `info complete` is 1 for the eight Tcl files the pass
changed.

Probes (each behind the guard, `ulimit -v 4194304`, `timeout 300`, through
`gated_xschem.sh --nogui`): `t3.tcl` and `t4.tcl`, each on this copy and with
`XSCHEM=/home/analog/g11z/src/xschem`. The rehearsal: `reh/typed.sh c2 320 1366x768 ...`
twice (the first ended at the probe's own typing error), a private Xvfb, a throwaway HOME
under `reh/` that the script removes; one simulation each. No `kill`; every run ended by
itself; three lists ran as background tasks of the session and ended by themselves. Nothing
was written outside the copy and `/home/analog/gbs15/R12/A/`; the reader's folder was read
(`p1.tcl`, `reh/c1.tcl`, `sim/stock.raw`) and copied from, not changed. Not run: the whole
regression; time and memory again (the first cut's and the reader's figures stand for the
engine; the pass adds one byte loop per token that begins with a number and has a unit).

### What is NOT done

- The reader's F7 and F10 (R8: the driver files them).
- A paste through the user's Windows X server, and a sheet's `node=` read from a file with
  carriage returns (the reader's gaps): not driven. The engine's split is the same for every
  door, and rows NT9 hold it at the Calculator's road, a row, a measurement and
  `xschem raw add`. The real `Eval` press with a carriage return in the buffer is held by no
  row of mine; it was driven once with the reader's own probe (below).
- The Add Trace form was driven through `wviewer::add_trace_dialog` and
  `wviewer::add_trace_ok` with the text put into its entry, not through the menu, typed keys
  and a pressed `OK`; a drag by the pointer was stood in for by `wm geometry`. The form's
  HEIGHT is held by fixing the size at the first refusal (card C-A7).
- A row's cell: the cut is in `ase::ui::value_cell` (a pure row); the cell was not read off a
  real pane with a long token, and the hover text was not put up.
- The pixel width of the sentence with `raw variable` was not measured.
- The first cut's gaps 1, 2 (the menu), 3, 4, 5, 6 stand. Before the round's figures of the
  look card were not rehearsed again (the first cut's `b1`).
- The whole regression; `make` with other flags; valgrind over the new unit loop beyond
  row DN11's child (which does not hold a unit).

## What is built

### Issue 2163, card `a-token-that-begins-with-a-number-is-read-as-that-number-and-the-rest-is-dropped` -> `refuse`

**Today, measured first** (COMMON 24) on the code before the round, in the window's arm
(`calc::meas_eval`, as `calc::eval_click` reaches it) and as a row (`calc::eval_text`), on a
file where `out` is 112 and `a` 142 at 2 ms (`t1.tcl`, `t1_before.txt`): the card's four texts
read 3, 114, 3 and 112000 in both places. The card is right.

**The table the driver asked for first** (ruling 7): every kind of token that begins with a
digit, and what the engine reads for it, before and after: issue 2163, section "Where a number
ends" (from `t1_before.txt` and `t1_after.txt`, 95 tokens; 56 read the same, 39 moved). It is
confirm card C-A1.

**The cause**: `plot_raw_custom_data()` took a token into its number arm when `strtod()` could
START it, and `atof_spice()` reads the leading number and one scale letter. The viewer's check
`wviewer::validate_rpn` (asked first by `calc::rpn_bad_token`, by Graph > Add Trace and by the
load of a viewer's traces) passed every token that begins with a digit.

**The rule built** (one rule, in `rpn_number()`; its Tcl mirror `wviewer::rpn_number` held to it
by band NT4): a token is a number when the WHOLE of it is one: what `strtod()` takes, then
nothing or letters only (the scale and a unit). Anything else is a NAME: it goes to the name
arm that was always there, reads the vector of that name if the data holds one, and otherwise
the engine returns -1 as for any unknown name. The viewer's check does the same and says, for a
token that begins with a number and names nothing:

    '1k5' is not a number: it only begins with one, and the results hold no vector of that name (a number is digits, then letters only, as 1.5k or 2ms, and ends at a blank)

The Calculator and the rows put `Cannot evaluate: ` or `Cannot measure: ` in front and a full
stop after, as for every refusal of that check. In the window and in a row the token is named as
typed (`'2*vt(out)'`: `calc::aq_name_back`).

**Doors** (COMMON 82: every caller of `plot_raw_custom_data()` and of `wviewer::validate_rpn`,
by grep):

| door | how it reaches the rule | row |
|---|---|---|
| an output row, a measurement or a plain text (`calc::eval_text`) | `calc::rpn_bad_token` -> `wviewer::validate_rpn` | NT1, NT7 |
| the Calculator's `Eval`, a measurement or a plain text | the same | NT1, NT7, NT8 (the press) |
| Graph > Add Trace (`wviewer::add_trace`) | `wviewer::validate_rpn`, its first step for an expression and for one name | NT7 (the check's answer; the menu itself not pressed) |
| a viewer's traces after a load or a restore (`wviewer::expr_remake`) | `wviewer::validate_rpn`, then `wviewer::expr_lost_why` | NT7 (the cause and the sentence, as pure procs; no viewer restored) |
| `wviewer::drawable`, `wviewer::expr_lost_why`'s other tokens | the same check | none of their own |
| `xschem raw add`, `xschem raw value` (`raw_add_vector()`) | the engine | NT4, NT7 |
| a graph of a sheet, markers, the cursor's read-out (eight callers in `src/draw.c`) | the engine; -1 is the unknown name's own answer (`draw_graph_points()` returns at once) | read, not driven |

**What is right reads the same** (COMMON 84): 49 whole numbers in the engine alone and after a
signal (NT2, NT4), ten of them inside a measurement in the window's arm and as a row (NT2); a
net whose name begins with a digit inside `vt( )` (NT3); `inf` and `nan` (NT5); the lone words
`1M` and `0x10` in the window (NT6, and band ME7 of the 2145 suite). The graphs and the saved
states of the tree were scanned for tokens that begin with a number (`git ls-files` of `*.sch`,
`*.sym`, `*.state`: 4849 files, 69 such tokens in `node=` and `expr` texts): all are whole
numbers but `+3σ` and `-3σ` of one example, which stand before a `;` and are the traces' names,
not handed to the engine.

### Issue 2164, card `a-running-average-with-a-negative-window-gives-a-figure-that-is-no-average-with-no-word` -> `refuse`

The look's two cures, as it wrote them (`/home/analog/gbs15/driver/look11_N.md`, (a) and (b)):
the walk of `case RAVG:` has `del()`'s bound (`prevp < last`), and at the head of the arm a
window that is not `>= 0` (negative, or not a number) is refused as `case DEL:` refuses a
delay: `ravg_store(0, ...)`, `return -1`. No sentence (not chosen); a window of 0 is left as it
was.

**Today, measured first**: the suite's rows on the code before the round (`logs/before_nogui_test_ravg_negative_window_2164.log`),
on a file of nine points 1 ns apart with `a` the square of the point's number: `v(a) -2.5e-9
ravg()` into a new vector gave `-0 -0.2 -1.2 -3.8 -8.8 -17 -29.2 -46.2 -68.8` (the running
integral divided by the window); with a window of -1 the first value was `8.7795465e-321`, the
element past the array, read as a figure; `Eval` answered -68.8 with no word; into a vector
that was there, the vector was overwritten. Under valgrind (row DN11 of `test_del_negative_arg`
with the child's new line) the status was 42: the look's invalid read. The card is right.

After: 0 at every point, `Eval` answers 0 with no message as for `del()`, a vector that was
there is left, valgrind's status is 0, and four windows above 0 give at every point the figure
of a second computation, as before.

## Rows

Every row was run on the code before the round (the binary of `/home/analog/g11z` with its own
Tcl, `XSCHEM=/home/analog/g11z/src/xschem` in front of `run_list.sh`; logs
`logs/before_*`), then on this copy.

**`test_calc_number_token_2163`** (new; both lists; 28 checks without a display, 34 with one).
Before, with the suite's final text: 16 FAILED (12 passed) without a display, 20 FAILED (14
passed) with one (`before2_nogui.sum`, `before2_display.sum`).

| row | what it holds | before |
|---|---|---|
| NT1 (2) | the card's four texts are refused in the window's arm and as a row, one sentence, the token as typed; the sentence is the one the suite holds | RED: read 3, 114, 3, 112000; the proc of the sentence is not there |
| NT2 (2) | 49 whole numbers read the same figure in the engine, alone and after a signal; ten of them inside a measurement, window and row | green (protection) |
| NT3 (5) | a net with a digit first inside `vt( )`; a name of digits and letters only is a number; such a name alone passes the check | green (three rows) |
| NT3 | `v(out) 2_x +` 184, `1_0` 164, `4k7` 134; `value(vt(out) 2_x *, 2m)` 8064 in both | RED (two rows): 114, 113, 4112; 224 |
| NT4 (3) | the engine and `wviewer::rpn_number` agree on 49 whole numbers and 34 tokens that are none; the check says the sentence | RED: the engine read the leading number of each of the 34; the first row is red before only because the proc is not there (its engine half is NT2) |
| NT5 (3) | `inf`, `nan` whole are numbers; the check's answers | green (two rows) |
| NT5 | `info`, `nano`, `infx` refused, `nand` reads the net | RED: inf, nan, inf, nan |
| NT6 (3) | `1M`, `0x10`, `2ms` alone in the window, `value(2*vt(out), 2m)` 224; a row refuses `1k5` and `9_9` in its own words | green (two rows) |
| NT6 | `value(1k5, 2m)`, `value(9_9, 2m)` in the window: the sentence | RED: 1000 and 9 |
| NT7 (9) | `xschem raw add` leaves 0; `Eval` and a plain row say the sentence; the check alone and in a text; the cause `number` and its sentence; the load's pass over a strip (`wviewer::expr_remake`): one sentence, the other trace computed, both texts left; `ase::ui::plot_unknown_token` | RED (seven rows); green: `v(out) 2 *` is 228; the unknown token's own sentence |
| NT8 (6, display) | the press in the Calculator window (status history, buffer kept); what the cut status line shows (the token and `is not a number` at its front); `1k` reads 707.1 as the row; a plotted row `vf(lp) 1k5 *`: one line `ase: not plotted: 'wcut' (vf(lp) 1k5 *): Cannot evaluate: ...`, its cell holds the sentence, the strip holds the other row; the measurement row's cell | RED (four rows); green: the fixture, 707.1 |

**`test_ravg_negative_window_2164`** (new; both lists; 10 checks on both arms). Before: 4
FAILED (6 passed): RN3 (two rows: the new vector held `-0 -0.2 -1.2 ... -68.8`, and for a
window of -1 a first value `8.7795465e-321`, the element past the array; the vector that was
there was overwritten), RN4 (`Eval` answered -68.8), RN6 (the points after the turn held
figures). Green before and after: RN1, RN2 (four windows above 0 against a second
computation in Tcl, every point), RN4's positive window, RN5 (a window of 0; the check), RN7.

**`test_calc_meas_expr_arg_2145`**, band ME7 (22 checks without a display, 30 with one): the
list of nine lone words is seven (`1_0` and `1k5` out), and one row added for the two: handed
to the engine as typed, refused in the sentence, a row still refuses each. Before: 1 FAILED,
the added row (`{1 0} {1 0}`: each read a figure).

**`test_del_negative_arg`**, row DN11 (`valgrind -q --error-exitcode=42` over its child's mode
`mem`, which now holds `xschem raw add rvneg {v(a) -2e-09 ravg()}` and reads the vector back):
before `{42}` (the invalid read the look saw; 1 FAILED, 20 passed), after `0` (21 checks
without a display, 24 with one). This is the run under a memory
checker the brief asks for; no build with other flags was made.

## What I ran

One process tree at a time, each start behind the guard, `nice -n 15 ionice -c 3`,
`env -u DISPLAY AUDIT_DISPLAY=private`; the runner is `/home/analog/gbs15/R12/A/run_list.sh`
(the guard before each suite; `SUITE_TIMEOUT=600`), its verdict lines in
`/home/analog/gbs15/R12/A/*.sum`, whole outputs in `logs/`.

**The last runs, after the last edit of code, suites and quiz** (the sentence's third wording):

| arm | when | suites | verdict |
|---|---|---|---|
| `--nogui` (`final_nogui.sum`) | 00:19 to 00:24 | 51: the two new suites, the two changed ones, the Calculator's family, the viewer's and the rows' suites that reach the changed procs, the fences | 50 PASS; `test_home_isolation` 1 FAILED (122 passed), row H7: finding F7 |
| `--nogui` again (`final2_nogui.sum`) | 00:33 | `test_home_isolation`, `test_no_untitled_litter` | PASS (123 checks), PASS (21 checks) |
| `--nogui`, after the last edit of the papers (`final3_nogui.sum`) | 00:36 | `test_issue_stamp`, `test_no_untitled_litter` | PASS (102 checks), PASS (21 checks) |
| the display, a private Xvfb (`final_display.sum`) | 00:24 to 00:31 | 37 | 37 PASS |
| `--logdir` (`final_logdir.sum`) | 00:31 to 00:32 | the two new suites, the two changed ones, `test_startup_quiz` | 5 PASS |

Counts of the item's own suites, `--nogui` / display / `--logdir`: `test_calc_number_token_2163`
28 / 34 / 34; `test_ravg_negative_window_2164` 10 / 10 / 10; `test_calc_meas_expr_arg_2145` 22
/ 30 / 30; `test_del_negative_arg` 21 / 24 / 24 (its valgrind leg ran: status 0);
`test_startup_quiz` 641 / 726 / 726. Others, `--nogui`: `test_calc_engine` 335,
`test_calc_measure` 507, `test_calc_eval_text` 109, `test_calc_cross` 187, `test_ase_core` 697,
`test_ase_plot_outputs` 131, `test_ase_outputs_eval` 73, `test_wave_expr_reattach_1734` 35,
`test_issue_stamp` 102, `test_registered_banner_1626` 10, `test_ase_saved_results_1705` 79,
`test_wave_grid` 520, `test_no_untitled_litter` 21. On the display: `test_wave_viewer` 535,
`test_calc_widgets` 271, `test_calc_skeleton` 630, `test_calc_buffer` 131, `test_calc_pick`
177, `test_calc_plot` 133, `test_ase_dialogs` 408, `test_wave_grid` 774. The lists are in
`/home/analog/gbs15/R12/A/arms.txt` (made by `arms.tcl` from the two registration lists).

`skip:` lines of the item's own suites: `ME6` and `NT8` on the arm without a display (their
rows need the Calculator window; the display arm runs them), nothing on the display or
`--logdir`. No `TIMEOUT`, no `NORESULT`.

**The same lists once before** (23:42 to 00:09, with the sentence's second wording): 51 of 51
`--nogui`, 37 of 37 on the display, 4 of 4 `--logdir` (`after_*.sum`).

**Before the round** (`XSCHEM=/home/analog/g11z/src/xschem`, the suites of this copy):
`before2_nogui.sum`, `before2_display.sum`: the reds of `## Rows`.

**Not run**: the full regression (the driver's); the suites outside the two lists of
`arms.txt`; `make` again after the C change's one build (rc 0, no warning, `make1.log`; the C
is not changed since). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`info complete` is 1 for the eight Tcl files changed or added.

## Join

Brought up to date by repair pass 2 (what the first cut and the pass changed, as it stands).
For the driver's join (N1 and K change other procs of `src/wave_viewer.tcl`; E and F other
functions of `src/save.c`; batch 2's item V owns `calc::ix_meas_prep`):

- **`src/save.c`**: `rpn_number()` is new, static, between `raw_dataset_start()` and
  `plot_raw_custom_data()` (the pass: its unit loop takes `%`, `/` after the first character
  and three signs as their UTF-8 bytes). Inside `plot_raw_custom_data()` four hunks: the
  delimiter string of its `my_strtok_r()` call (`" \t\n\r\f\v"`, the pass), the `/* NUMBER */`
  condition, the head of `case RAVG:`, its `while`. For the port to the user's other tree
  (COMMON 91): the ONE call of the rule is `rpn_number(n, endptr)` in the number arm.
- **What a merged `plot_raw_custom_data()` must keep**: the number arm is the last `else if`
  before the name arm and still calls `atof_spice(n)`; in `case RAVG:` the refusal stands
  before the `p == first` store and clears with `ravg_store(0, ...)` before `return -1`; the
  walk keeps `< last`; the delimiter string is the one `calc::rpn_tokens` splits at (row CE13
  of `test_calc_engine` reads it out of the C).
- **`src/wave_viewer.tcl`**. ADDED right after `wviewer::validate_rpn`: `wviewer::rpn_split`
  (the pass), `wviewer::rpn_number`, `wviewer::rpn_number_tail` (the pass: the ONE place that
  holds the sentence's words), `wviewer::rpn_number_msg`, `wviewer::rpn_number_cut` (the pass).
  ADDED before `wviewer::atok_report`: `wviewer::atd_err_wrap` (the pass).
  `wviewer::validate_rpn`: its token list comes from `wviewer::rpn_split` (was `\S+`); inside
  its `foreach t $toks` the ORDER is operators and functions, then
  `$led && [wviewer::rpn_number $t]`, then `wviewer::name_lookup`, then
  `if {$led} { return [wviewer::rpn_number_msg $t] }`, then the `unknown token` return (the
  sentence stays after the name lookup, or a net `1v8` typed bare is refused).
  `wviewer::expr_lost_why`: its loop runs over `wviewer::rpn_split`, the class `number` is
  compared with `[wviewer::rpn_number_msg $tok]` and returned before `analysis`.
  `wviewer::expr_lost_msg`: one `number { return ... }` line before `failed` (reworded by the
  pass). `wviewer::atok_report`: holds the form's size, sets the wrap, cuts a long token (the
  pass). `wviewer::add_trace_dialog`: the `label $w.err` line gains `-justify left` and one
  `bind $w.err <Configure>` line after its `grid` (the pass). No `wviewer::regenerate` call
  site added (row of `test_wave_grid`). The other `\S+` scans of the file count the words of a
  text to tell an expression from one name, or belong to another reader
  (`wviewer::repair_current_expr`, `wviewer::trace_yunit`): not on this road, left.
- **A neighbour's code that reads `wviewer::validate_rpn`'s answer**: three sentences are not
  `{}`: `ambiguous token ...`, `unknown token ...`, and
  `'<tok>' is not a number and not a vector; write 1.5k or 2ms`. Find the third by
  `[wviewer::rpn_number_tail]`, never by its words. `ase::ui::plot_unknown_token` answers `{}`
  for it (row NT7).
- **`src/calculator.tcl`**: `calc::aq_name_back` (a second list `glued`, one `if` that finds
  the sentence by `wviewer::rpn_number_tail`); `calc::rpn_tokens` (splits at the six blanks,
  the pass); the variable `calc::engine_wsp` (the third copy of the engine's delimiters, read
  by `calc::engine_space` and `calc::token_sep` before a keypad key writes a separator; the
  six now, the pass); `calc::status` (a block of nine lines before `calc::status_fit` is asked: a long
  token of that sentence is cut until the sentence fits the line; the history and the Command
  window get the message whole; the pass). Comments made true at `calc::rpn_tokens`,
  `calc::rpn_bad_token`, `calc::rpn_opstack`, `calc::meas_sep`.
- **`src/ase_window.tcl`** (the pass): `ase::ui::value_cell`, one line before its last
  `return` (the cell shows a long token of that sentence cut; `ase::ui::output_value` is not
  touched).
- **`tests/run_regression.tcl`**: `"headless/test_calc_number_token_2163"` and
  `"headless/test_ravg_negative_window_2164"`, in that order, as the last two lines before
  `"headless/test_no_untitled_litter"]` of `hcases` and of `dcases`.
- **`tests/headless/test_calc_engine.tcl`** (the pass): seven rows of band CE13 that pinned
  the old disagreement of the two splitters ("so a later stage that closes it reds a row")
  are turned to the closed state; the check count is unchanged (335).
- **`tests/headless/test_calc_buffer.tcl`** (the pass; display only): band CB1: the helper
  `engine_tokens` and `wsp_show`, the delimiter string read out of the C, `calc::engine_space`
  for a carriage return (1), one row ADDED for CR, VT and FF, the two rows over "characters
  Tcl takes for a blank and the engine does not" cut to the two that are left; 132 checks
  (131). A join that merges another item's `calc::engine_wsp` or band CB1 meets these.
- **`tests/headless/calc_number_token_child.tcl`** (the last pass): NEW, a helper of band
  NT14, no suite (no `test_` name, no banner, not registered): the suite starts it in a
  child xschem with `LC_ALL=C` (`[info nameofexecutable] --nogui --pipe -q --nolog --script`,
  as `test_del_negative_arg` starts its child). ASCII only.
- **`doc/claude/specs/calculator.md`**: section 3.1, two bullets (the six delimiters; a
  number's unit) and the `ravg()` paragraph of the first cut.
- **`wviewer::add_trace_dialog`** (the last pass): `grid rowconfigure $w 6 -weight 1000` (was
  1), one line `grid rowconfigure $w 7 -weight 1 -minsize ...` added, the refusal label's
  `-anchor nw` (was `w`). A neighbour that adds a row to that form's grid keeps the buttons'
  row without weight.
- **`tests/headless/del_negative_arg_child.tcl`**: mode `mem` holds one more line (a negative
  `ravg()` into a new vector, read back), so row DN11 of `test_del_negative_arg` runs it
  under valgrind. **`tests/headless/test_calc_meas_expr_arg_2145.tcl`**: band ME7 (two texts
  out of its list, one row added; its match holds the sentence's words).
- **`doc/claude/TEST_LESSONS.md`**: eleven lines at the head of section 4 (an engine refusal
  is seen by a mark in the column; `wviewer::validate_rpn` is called per token); another item
  that adds a lesson there meets them.
- **`src/startup_quiz_bank.tcl`**: two entries right after `calc-measure-of-an-expression`,
  topic `Postfix texts` (two of six). The proofs quote lines that are this item's alone
  (`endptr) > n && rpn_number(n, endptr)`, `ravg() window must be >= 0`) and the sentence
  whole.
- **The sentence's words stand in**: `wviewer::rpn_number_tail` (the product, once), the quiz
  entry `postfix-number-is-whole` (its `why` and its proof), `nt_msg` and `nt_short` of
  `test_calc_number_token_2163`, the turned row of band ME7, the look card L-A1, issue 2163.
- **A suite of another item that types a token which only begins with a number** into a postfix
  text (`1k5`, `2*v(x)`) and expects a figure will be red after the join: the text is refused
  now. So will a suite that pins `\r`, `\f` or `\v` as joining two tokens for the engine, or
  the `\S+` split of the check. `/usr/bin/grep -rn "1k5\|1_0" tests/headless` at the base
  finds row ME7 (turned here) and no other row that evaluates one; the second reading ran a
  wider grep (its "For the join").
- **Look cards**: no try card of `/home/analog/opx_spike/rulings_1915/try_cards*.json` holds
  `1k5`, `1_0`, `ravg` or `2*vt(out) 1 +` (grep, read only); nothing there becomes untrue.
  L-A1 quotes a legend's name (`vt(out) -1u ravg()`) and the rows of the bench `test_ac`
  (`out`, `minus`, `phout`): a neighbour that changes that bench's state or the legend's
  naming changes the card (COMMON 70).
- Issue 2145's file and stamp, and issue 1629's, are changed here (their items closed).

## Cards

As they stand after repair pass 2 (C-A1, C-A2, O-A1, O-A2 and L-A1 written anew; C-A3 and C-A4
as the first cut wrote them; C-A5 to C-A8 are the pass's own choices, each with what was asked,
what was chosen, the other option and how to undo).

**CONFIRM C-A1: where a number ends** (issue 2163, the table "Where a number ends"; ruling 7
and the second reading's F2). The rule, in one line: a token is a number when the whole of it
is a number and then nothing or a unit, and a unit holds only letters, `%`, `°`, `Ω`, and `/`
after its first character. Read, as they always read: `1V/s` (1), `50Ω` (50), `100%` (100),
`2ms`, `10pF`, `0x10`. Refused with the sentence unless the results hold a vector of that
name: `1k5` (it read 1000), `10µ` (the micro sign is no unit character: it read 10, which was
wrong; write `10u`), `3/4`, `1/x`, `10um2`, `2*vt(out)`, `1,5`, `1e`. The sentence, as the
product prints it for `value(vt(out) 1k5 *, 2m)`:
`Cannot measure: '1k5' is not a number and not a vector; write 1.5k or 2ms.`
The other options: read `1k5` as 1500 (not built: no reader of the tree does); a wider or a
narrower list of unit characters.

**CONFIRM C-A2: `1k5` and `1_0` alone as a measurement's argument in the Calculator window**
(issue 2163, Open 2; they were on card C-S2 of issue 2145 as reading 1000 and 1). As built: the
window still hands the word to the engine as typed, and the engine refuses it in the sentence
of C-A1; so `value(1e, 2m)`, which read 0. `1M` (0.001), `0x10` (16) and `100%` (100) read as
they did. The other option: a text that is ONE word keeps the old reading in the engine and in
the viewer's check (about four lines; `value(1k5, 2m)` then answers 1000 and a lone `2*in+`
answers 2, with no word).

**CONFIRM C-A3: a token that begins with a number, is not one, and IS the name of a vector of
the results reads that vector** (`2_x`, `4k7` stored bare; a net `1_0` or `1v8`): `v(out) 2_x
+` is 184 where it was 114. As built because the viewer's check must go on passing such a name
alone (a plain trace of it is drawn from the vector today), and the check and the engine must
agree. The other option: refuse it inside an expression and pass it alone.

**CONFIRM C-A4: `inf` and `nan` with more after them are names** (`info`, `nand`, `nano`): a
net `nand` typed bare in a postfix text reads the net where it read `nan`; `info` with no such
vector is refused where it read `inf`. The same line of the engine, one step further than the
card; `inf` and `nan` alone are numbers as before. The other option: leave them.

**CONFIRM C-A5 (the pass, ruling R1): a blank that is no ASCII blank separates nothing.**
Asked: the engine splits a text where the check splits it. Chosen: both cut at a space, a
tab, a line feed, a carriage return, a form feed and a vertical tab, and at nothing else. A
no-break space (or another Unicode blank) between two words makes them one token for both:
`v(out) 2<NBSP>*` is refused. The sentence shows the token as typed, and a no-break space is
drawn like a space there: `Cannot evaluate: '2 *' is not a number and not a vector; write 1.5k
or 2ms.` (with a zero-width space the token shows as `'2*'`); nothing says that the blank
inside the quotes is not a space, and "write 1.5k or 2ms" does not lead to typing it again.
Before the round the check split there and passed the text and the engine read its own
token: of the closing read's 200 such texts 189 gave another figure with no message, now
none does. The other option: both halves split at every Unicode blank (a table of them in C).
To undo: `wviewer::rpn_split` back to the `\S+` scan (one line); the engine and
`calc::rpn_tokens` then differ from the check again for those blanks.

**CONFIRM C-A6 (the pass, ruling R4 (b)): how a long token is shown on the Calculator's line.**
Asked: a token longer than 24 characters is shown cut in its middle, and "is not a number"
is in view for a token of 61. Chosen: the token is cut whenever the sentence would not fit
the line, to 24, then 20, 16, 12, 8 characters, until it fits. Measured by the closing read
at the window's own width: a token of up to 9 characters stands whole; 24, 25 and 61
characters are shown as 12 (`'1k5k5...5k5k'`). The history beside the line and the Command
window hold the token whole. In the Add Trace form and in a row's cell only a token longer
than 24 characters is cut, to 24. The word for the name the results lack is `vector` (`raw
variable`, the older sentence's word, does not fit the line). The other option: cut only a
token longer than 24, as the ruling's words say, and let the line's own cut of a long
sentence (its middle) take the rest; then for a token of 10 to 24 characters "is not a
number" can leave the view. To undo: the list `{24 20 16 12 8}` in `calc::status` becomes
`{24}`.

**CONFIRM C-A7 (the pass, ruling R4 (c); the last pass): what gives way in the Add Trace
form.** Asked: a wrap length, so that the form keeps its width for any sentence, and `OK` and
`Cancel` in view. Chosen, wider than the words: the form's size (width AND height) is held
as it stands from its first refusal on, so that it neither grows nor moves when a sentence
needs a second line. What gives way then: first the list of signals (its row has a thousand
times the weight of the sentence's row), then the sentence's lines below its first (its row
keeps one line, and the text stands at the top of it); the row of buttons has no weight and
never gives way. At 420x240, 300x220 and 807x200 `OK` and `Cancel` are whole inside the form
with a sentence of one line and of many (row NT13); a long sentence then shows its first
lines only. The other option: no held height, one more line reserved in the form from the
start (the form is then one line taller always, and a sentence of three lines makes it grow).
To undo the held size: the `wm geometry` line of `wviewer::atok_report`; to undo the order
of giving way: the two `grid rowconfigure` lines of `wviewer::add_trace_dialog`.

**CONFIRM C-A8 (the pass, ruling R4 (a)): the saved trace's sentence is reworded too.** Asked:
ONE shorter sentence for the token. Chosen: the sentence a load says for a saved trace that
holds such a token (`wviewer::expr_lost_msg`, the kind `number`) is shortened with it:
`wviewer: trace 'gain' is empty: '1k5' is not a number and not a vector; plot the trace again
with each number written as 1.5k or 2ms, and a blank after it`. It goes to the Command
window, where length is no matter. The other option: leave that one as the first cut wrote
it. To undo: the one `number { ... }` line of `wviewer::expr_lost_msg` and its two rows in
band NT7.

**OPEN O-A1: a bare name of digits and letters only that is also a net** (issue 2163, Open 1).
The shape a design has is a supply net called by its voltage: `v(out) 5v +` adds 5, whatever
the net `5v` holds, and `2x` reads 2e6. Today and as built: a number, no word. To read the
net write `v(5v)`. Options: `leave` (recommended: `2m` must stay a number); `net` (read the
net when the results hold one).

**OPEN O-A2: a running average over a window of 0** (issue 2164, Open 1; the card said "not
decided here"). Today and as built: `Eval` and a row say `Evaluate: the result is not a finite
number (-nan).`, a measurement says `Value: the expression has no finite value at X 2e-3.`; a
script's new vector and a plotted curve are not a number at every point, with no word.
Options: `leave` (recommended: it says a sentence where the user reads it); `refuse` (0 at
every point, as a negative window: that trades the sentence for a silent 0); `signal` (the
signal itself).

**LOOK L-A1** (written anew by COMMON 70 and rehearsed AS TYPED on a screen of 1366x768 in a
throwaway HOME: `/home/analog/gbs15/R12/A/reh/logs/c2_as_typed_1366.txt`, probe `reh/c2.tcl`,
typed lines `reh/typed/lines_c2.txt`; what each step shows is copied from that log). In a
terminal, from the tree's root:

    rm -rf ~/r12try_a && mkdir -p ~/r12try_a && cp -r sky130A ~/r12try_a/
    ln -s "$PWD/src" ~/r12try_a/src && ln -s "$PWD/xschem_libs_newsym" ~/r12try_a/xschem_libs_newsym
    cd ~/r12try_a && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent

1. In the `Tip of the day` window click `Close`. In the schematic window: Tools > `Launch
   ASE-L`. In the ASE-L window: Setup > `Run Directory…`; click in the form's field, type
   `~/r12try_a/run`, click `OK` (the run then writes there, not into `~/.xschem/simulations`).
2. In the ASE-L window click the button `-->`. In the form `Add Output`, in `Expression:`, type
   `value(vf(out) 1k5 -,1e6)` and click `OK`. Click `-->` again, type
   `value(vf(out) 1.5k -,1e6)`, `OK`. Click `-->` again, type `vt(out) -1u ravg()`, click the
   `Plot` box, `OK`.
3. Simulation > `Netlist and Run` (about 3 s). In the Outputs pane, below the bench's own rows
   `out`, `minus` and `phout`: the row `value(vf(out) 1k5 -,1e6)` shows the first words of
   the sentence under Value, about `Cannot meas` (the cell is narrow; rest the pointer on it
   for the whole sentence, `Cannot measure: '1k5' is not a number and not a vector; write 1.5k
   or 2ms.`); the row `value(vf(out) 1.5k
   -,...` shows `-1.403k`; the row `vt(out) -1u ravg()` shows `wave`, and in the Waveforms
   window the curve named `vt(out) -1u ravg()` in the legend lies on 0, at the bottom of the
   strip (`minus` is drawn in red too, near 0.91; pictures `reh/shots/c2_s3_after_run.png`,
   `reh/shots/c2_s4_refused.png`).
4. In the ASE-L window: Tools > `Calculator`. Click in the Calculator's `Buffer`, type
   `value(vf(out) 1k5 -,1e6)`, click `Eval`. The line at the bottom of the Calculator shows,
   whole: `Cannot measure: '1k5' is not a number and not a vector; write 1.5k or 2ms.` The
   buffer keeps the text; the Command window's last line is the same sentence after
   `Calculator: `.
5. Click `ClrBuf`, type `value(vf(out) 1.5k -,1e6)`, click `Eval`: the line shows
   `value(vf(out) 1.5k -, x=1e6) = -1402.54433646345`.
6. Click `ClrBuf`, type `vt(out) -1u ravg()`, click `Eval`: `= 0  (at the last point)`.
7. To leave: in the schematic window File > `Quit Xschem`; at `Save State?` click `No`. When
   done: `rm -rf ~/r12try_a`.

Before the round (the first cut's rehearsal `reh/logs/b1_before_1366.txt`): step 3's first
row showed -902.5, step 4 `value(vf(out) 1k5 -, x=1e6) = -902.5443364634502`, step 6 `=
-0.090888112  (at the last point)`. Not rehearsed: 1920x1080, the user's Windows X server.

## Decisions that are the user's

1. The four confirm cards and two open cards under `## Cards` are the choices of this item;
   C-A2 is the one that touches a built choice the user was shown (issue 2145, card C-S2).
2. **The sentence's words** are mine (C-A1), worded three times. It says "and the results hold
   no vector of that name" because the same sentence answers a name that begins with a digit
   and that the results lack (Graph > Add Trace of `2_x` on a file without it: that passed the
   check before and made a trace with no curve and no word). The third wording came from the
   rehearsal at 1366x768: the Calculator's status line cuts a long sentence in its middle, and
   the second wording lost its key words there (finding F6); this one keeps the token, "is not
   a number" and the cure in what the line shows.
3. **Where the engine says nothing** (`xschem raw add`, a graph of a sheet): as for an unknown
   name, a vector of 0 or no curve. A word there would be the first the engine says; not built.
4. **Issue 1629** (the older, open record of the `ravg()` fault) is restamped `partial`, open
   1: its items 1 and 2 are the card. If the driver wants older issue files left alone, that
   edit is two hunks at its head.

## What changed that nobody asked for (COMMON 2)

Measured against the code before the round (`t1_before.txt` against `t1_after.txt`, and the
suites' rows), everything a designer could notice:

1. The card: a text with a token that only begins with a number is refused where it read a
   figure (the four texts; a plain row; `Eval`).
2. `1e`, `2e`, `1.5eV`, `0x`: they read 0 (the reader's own failure) and are refused now.
3. A name that begins with a digit, holds more than letters after it and is a vector reads
   the vector inside an expression (C-A3).
4. `info`, `nand`, `nano`, `infx` are names (C-A4).
5. `1k5` and `1_0` alone in the window are refused (C-A2); row ME7 turned for these two.
6. A saved or restored viewer trace whose text holds such a token is empty after the load,
   with the sentence of issue 2163 item 5; it was drawn from the leading number.
7. A PLAIN trace (one name) that begins with a digit, is no whole number and is not in the
   results (`2_x` on a file without it): Graph > Add Trace refuses it with the sentence, where
   it added a trace with no curve; `wviewer::undrawn` (issue 2021's "no curve" cell) now lists
   such a trace of a restored window, where the check called it a number. Read, not driven.
8. A carriage return inside a token (`2` and `3` joined by one): the engine refuses it where
   it read 2; the check still passes it (the older, declared disagreement).
9. `ravg()`: a negative window gives 0 where it gave the integral divided by the window. A
   plotted row of it draws a curve that lies on 0, with no word (the card's choice), where it
   drew the integral divided by the negative window, a curve below 0 for a signal above 0.
Nothing else: no key, menu, form or file format is touched.

## Neighbouring states tried (COMMON 10, 32, 39)

- **No display** (COMMON 25, 79): every row of NT1 to NT7 and RN1 to RN7 runs there. The
  refusal is an answer of a pure check (`wviewer::validate_rpn`) carried by the roads that were
  there; nothing of this item calls `winfo`, `wm`, `raise`, `focus` or `tk`. The row's road
  answers `ok 0` with the sentence; `calc::eval_rpn` answers `ok 0` with it.
- **The Command window closed**: not tried. The sentence goes where every refusal of that check
  goes (`calc::status` and its `calc::ciw_say`; `ase::echo` for a row's plot); no new way to
  say it was written.
- **A state from an older file** (COMMON 11, 67): the rows of band NT8 come from a state file
  written before the session opens, with `vf(lp) 1k5 *` and `value(vf(lp) 1k5 *,1000)` in it:
  the cells hold the sentence, and nothing of this item writes a state, a results file or a
  viewer's file. A saved trace: the load's pass over a strip (row NT7): the text stays.
- **A text of one token, and one token of a text** (the check is called both ways): rows NT7.
- **A vector with such a name present and absent**: rows NT3, NT4.
- **In the user's form** (COMMON 42; the method of item S of the eleventh round:
  `/home/analog/gbs15/R12/A/reh/typed.sh`, the three start lines above typed into a shell with
  a scratch HOME on a private display of 1366x768, a copy of the user's settings, the copy of
  the simulator at 2 threads; the probe `reh/a1.tcl` presses the menus and buttons and types
  the keys). Run twice on this copy (the second and the third wording of the sentence) and once
  on the code before the round (`/home/analog/g11z/src` linked into the scratch workarea,
  nothing written there: its `git status --short` printed nothing after). Both sides came up
  with no missing symbol, `Tip of the day` closed with its `Close`, the run ended with exit 0.
  What each side showed is in LOOK L-A1; also `value(2*vf(out) 1 +,1e6)`: 3.0 before, after
  `Cannot measure: '2*vf(out)' is not a number: it onl...` (the token as typed);
  `value(vf(out) 1k5 *,1e6)`: 97455.66 before, the sentence after (the probe put this text into
  the buffer: its keys have none for the star); `value(vf(out) 2ms -,1e6)`: 97.45366353654973
  on both; `value(1k5, 1e6)`: before `Value: X 1e6 is outside the sweep (0 to 1e-07).` (the
  window was on the transient), after the sentence. After each run the tree's `sky130A` was
  unchanged and held no autosave file.
- Not tried: a second ASE-L session window, a campaign, `Re-run Point`, a block one level down,
  a read-only sheet, a run directory that cannot be written. The item reads no window, sheet
  or directory.

## Time and memory (COMMON 72)

The rule is asked once for each token at the head of an evaluation, never at a point. Measured
on a file of 200 000 points (`t2.tcl`; three runs a side, `t2_before*.txt`, `t2_after*.txt`;
`xschem raw add`, one evaluation each):

| text | before, ms | after, ms |
|---|---|---|
| `v(a) 2 *` | 2.2, 2.3, 2.4 | 2.0, 2.1, 2.1 |
| `v(a) 1k 2ms * *` | 2.5, 2.6, 2.8 | 3.9, 2.4, 2.4 |
| `v(a) 2.5e-6 ravg()` | 4.0, 4.9, 4.3 | 5.3, 4.9, 4.0 |
| `v(a) -2.5e-6 ravg()` | 5.1, 6.7, 5.7 (a figure) | 3.2, 1.3, 1.2 (refused at the first point) |

`wviewer::validate_rpn` on a text of thirteen tokens, six of which begin with a digit (the
probe's own label says eleven): 18.4, 20.5,
20.3 microseconds a call before, 20.9, 21.3, 23.5 after. The largest resident size of the
process: 39.0 to 39.2 MB before, 37.5 to 37.9 MB after. Nothing is allocated by the rule;
`ravg_store()`'s arrays are as they were. The first run after a start, a text of hundreds of
tokens and a file of millions of points were not timed.

## COMMON point 76

Searched before building: `/usr/bin/grep -rln 'ravg\|strtod\|begins with a number\|1k5\|leading
number\|atof_spice' doc/claude/issues` (sixteen files; read: 0325, 0407, 1415, 1629, 2043,
2145), the marks `THE RULING IS STILL THE USER'S` and `for me` among them (none), and `bash
tests/headless/owed.sh show` with the entries of `~/.claude/xschem_owed/rule/` by name (read
only). On this ground:

- **Issue 1629** (open since 2026-10-01) is the older record of the `ravg()` fault. Its item 1
  asks for the bound and says "decide separately what a negative window should mean ... `DEL`
  chose to reject"; the card answers that. Nothing there is kept by the user by name.
- **`rule calc_eng_capital_M`** (a bare capital `M` in the argument dialogs): not answered.
  `1M` reads 0.001 in the engine, as before (rows NT2, NT6, ME7).
- **`rule 2145`, `rule 2043`** (the eleventh and tenth rounds' issues): 2145's Open 2 is this
  card; its Open 1 (`@m1[id]` bare in the window) is batch 2's item V and is not touched.
- **`rule calc_eval_wording_phase3`, `calc_eval_nonfinite_sentence`** (the wording of `Eval`'s
  sentences): the new sentence is one more of the assistant's words, on confirm card C-A1 with
  the table; `calc::eval_msg` is not changed.
- Issue 0407 (`nan`, `inf`, hex in a move's number) and 1415 (the numbers a deck takes) are
  other doors with other readers: not touched.

Choices I took that no card and no ruling names: see "Decisions that are the user's".

## About my own runs

- Every start went through `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3`;
  one process tree at a time; no `make -j`; no full regression.
- No `kill`, `pkill` or `killall` was run, and no run was stuck: every suite ended by itself
  inside its `SUITE_TIMEOUT`, every probe inside its `timeout`. The long lists ran as
  background tasks of the session (the harness moves a command there after three minutes) and
  ended by themselves; none was stopped.
- xschem was started only through `run_suites.sh`, `gated_xschem.sh` (both with
  `env -u DISPLAY AUDIT_DISPLAY=private`) and, for the rehearsal, through
  `/home/analog/gbs15/R12/A/reh/typed.sh` on a private Xvfb with a scratch HOME under
  `/home/analog/gbs15/R12/A/reh/` (removed by the script). Nothing was written in
  `/home/analog/g11z`, the main tree, `~/.xschem` or another session's folder.
- Left in my folder: probes (`t1.tcl`, `t2.tcl`), their outputs, `run_list.sh`, `arms.tcl`, the
  verdicts (`*.sum`), the logs (`logs/`), the rehearsal (`reh/`: script, typed lines, logs, six
  pictures). No scratch tree, worktree or build copy was made.

## Gaps I know of

(The first cut's list; the pass's own is under `## Repair pass 2`, "What is NOT done". Gap 2's
Add Trace form and gap 9's cell were driven further by the second reading and by rows NT11
and NT12.)

1. **A viewer saved to a file and opened again** with such a text in a strip was not driven;
   the pass its load runs was (row NT7), and the cause and its sentence as pure procs.
2. **Graph > Add Trace** (the menu and its form) and **a graph of a sheet** whose `node=`
   holds such a text were not pressed or drawn: the check's answer (NT7) and the engine's
   refusal (NT4) are what stand for them.
3. `calc::et_operand` still classes every token that begins with a digit as no signal (issue
   2163, Limits): a bare vector name that begins with a digit is not asked for its analysis.
4. The Command window closed, a second ASE-L session window, a run under way: not tried (the
   item adds no window state and no new way to say a sentence).
5. Windows' C library; a token longer than 99 characters.
6. Issue 1629's item 3 (the other backward-looking arms of the engine) is not looked at.
7. The session log (COMMON 61): the item adds no logged action and no declined road; the
   suites are green on `--logdir`, and no row of mine reads the log.
8. The rehearsal was at 1366x768 only; not at 1920x1080 and not on the user's Windows X server.
   It did not save the state, close and open the session again, or press Graph > Add Trace.
9. A row's Value cell is 121 px wide in the session window as it comes up at 1366x768: the
   picture `reh/shots/a1_s6_asel_on_top.png` shows `Cannot measu` in it (as of every refusal a
   cell holds). The pane's own hover text gives a cell that does not fit whole
   (`ase::ui::cell_tip_text`: read, not hovered in the rehearsal); with the row's Plot box
   ticked the sentence is also in the Command window (row NT8).

## Findings

(F1 to F7 are the first cut's, as written then; F8 to F11 are repair pass 2's. F3 is
answered by F8 and ruling R1, F4 by ruling R3 (`leave`), F6 by ruling R4: the sentence is
short and stands whole on the line.)

### F1 MEDIUM (a choice of mine against a built choice the user was shown): `1k5` and `1_0` alone in the window are refused

Card C-S2 of issue 2145 showed the user "the lone numbers `1M` (0.001), `0x10` (16), `1_0` (1)
and `1k5` (1000)" as reading in the window. The brief says the refusal "must not turn that"; the
ruling says the refusal is "for a token that today is silently cut to its leading number", which
`1k5` and `1_0` are. One rule in the engine cannot hold both for these two. Built: the rule
without an exception (the window hands the word on as typed, the engine refuses it); row ME7
turned for the two, seven of its nine texts read as before. Card C-A2 has the other option and
its size.

### F2 LOW: in the sentence of a saved trace the token is in the engine's spelling

`'2*v(a)'` where the row said `2*vf(a)`: the viewer holds the postfix. In the window and in a
row the token is as typed.

### F3 LOW, older: a carriage return inside a token

The check passes `2` and `3` joined by one (it splits there), the engine takes them as one
token: it read 2, it is refused now with no message (0), as two names so joined always were.
The Calculator's own note at `calc::rpn_bad_token` declares the class.

### F4 LOW, older, not cured: a running average over a window of 0 is not a number at every point

Card O-A2. `v(a) 0 ravg()`: `-nan` at each point, nothing said (row RN5 holds it as it is).

### F5 LOW, older, not cured: issue 1629's item 3

The other arms of the engine that look backwards (`PREV`, `DERIV*`) were not checked against
their arrays; not on this card's road.

### F6 LOW (found by the rehearsal, cured in part): the status line shows a long refusal with its middle cut

`calc::status_fit` keeps the front and the back of a sentence that is wider than the line. In
the Calculator window as it comes up at 1366x768 (656 px wide, the line 613 px) the second
wording showed `...begins with a number but is...ith a blank before the next word).`
(`reh/logs/a1_first_wording_1366.txt`, the first rehearsal): the reason was gone. The sentence was reworded so that the token, "is not a number" and the cure
are what stays: `Cannot measure: '1k5' is not a number: it only be...1.5k or 2ms, and ends at a
blank).` The whole sentence is in the history beside the line and in the Command window. Not
cured: the line itself (older; every long refusal of the window is cut the same way).

### F7 LOW, not this item's: row H7 of `test_home_isolation` was red once in three runs

In the last `--nogui` list: `H7-the-private-arm-takes-a-display-only-if-its-lock-names-the-server-it-started
-- the number the stand-in lost=:101 (its winner, pid ..., still alive after the run=0 ...)`.
The row starts a server of its own on the number its stand-in loses and asks that it is still
alive; my reading, not measured, is that the number was taken at that moment (other crews'
private displays start at `:100` too). Green in the run before (123 checks, 23:46) and in the
run right after at the same code
(123 checks, 00:33). The item touches no launcher and no display code. Nothing changed for it
(D8); the driver's whole run is the next measurement.

### F8 MEDIUM (repair pass 2; made by the first cut, cured): the first cut made a right figure wrong with no word, and ranked it LOW

The second reading's F1: a line that ends in a number and a carriage return read right
before the round and read 0 with no word after the first cut. My F3 named the mechanism with
an example that was wrong before (`2` and `3` joined) and called it older. Cured by ruling R1
(rows NT9).

### F9 LOW (repair pass 2, a choice): a blank that is no ASCII blank now separates nothing for the check

Card C-A5. `v(out) 2<NBSP>*`: the check split there and passed the text, the engine did not
and answered 0 with no word (before the round: 2). Now both take `2<NBSP>*` as one token and
the text is refused by name. A row's own reading of the same text says `that expression
leaves 2 values on the stack instead of one`: another true sentence.

### F10 LOW (repair pass 2): a third copy of the engine's delimiters was found by a red row, not by my grep

`calc::engine_wsp` (the buffer's rule for writing a separator beside a keypad key). Row CB1
of `test_calc_buffer` reads the C and went red on the display list; the variable and the rows
were brought to the six. The pass's first no-display list had run before that edit, so the
lists were run again after it (`## Repair pass 2`, What was run).

### F11 LOW (repair pass 2, older): the check takes a digit of another script as the start of a number

`validate_rpn`'s test for "begins with a number" is `\d`, which in Tcl takes any Unicode
digit; the engine takes none. Such a token is told `'<token>' is not a number and not a
vector; ...`, which is true with the new words (the first cut's sentence said it "only begins
with" a number). Not changed.

## What the driver must decide

After the last pass (the rulings R1 to R8 and the closing read's six findings are answered):

1. **C-A7** (F1): in a short Add Trace form the list gives way first, then the sentence's
   lines below its first, never the buttons; the form's size is still held from its first
   refusal on. Confirm, or reserve a line and let the form follow its content.
2. **C-A5** (F3): a no-break space joins two words for the engine and the check; the sentence
   shows the token as typed, where that blank looks like a space. Confirm the refusal; the
   sentence for it is not changed.
3. **C-A6, C-A8** (F6): the token is cut on the Calculator's line whenever the sentence would
   not fit (the closing read measured: up to 9 characters whole; 24, 25 and 61 shown as 12), and the saved trace's
   sentence is shortened too. Each card has the other option and how to undo.
4. **Not cured**: a lone byte of a broken UTF-8 sequence after a number is a number to the
   check and a name to the engine (only a script can hand one); issue 2163, Limits.
5. The rows of two neighbour suites stay turned (`test_calc_engine` band CE13,
   `test_calc_buffer` band CB1), and a new helper file stands in `tests/headless/`
   (`calc_number_token_child.tcl`, not a suite, not registered).

## `git status --short`

After the last pass:

     M doc/claude/TEST_LESSONS.md
     M doc/claude/issues/1629-a-negative-ravg-window-walks-prevp-one-past-the-end-of-ravg-stores-array.md
     M doc/claude/issues/2145-a-measurement-typed-into-the-calculator-window-reads-its-arguments-as-an-output-row-does.md
     M doc/claude/specs/calculator.md
     M src/ase_window.tcl
     M src/calculator.tcl
     M src/save.c
     M src/startup_quiz_bank.tcl
     M src/wave_viewer.tcl
     M tests/headless/del_negative_arg_child.tcl
     M tests/headless/test_calc_buffer.tcl
     M tests/headless/test_calc_engine.tcl
     M tests/headless/test_calc_meas_expr_arg_2145.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2163-a-token-that-begins-with-a-number-and-is-not-a-number-is-refused-with-one-sentence.md
    ?? doc/claude/issues/2164-a-running-average-with-a-negative-window-is-refused-as-del-is-and-its-walk-is-bounded.md
    ?? doc/claude/left_1915_batch/receipts/R12-A-fix.md
    ?? tests/headless/calc_number_token_child.tcl
    ?? tests/headless/test_calc_number_token_2163.tcl
    ?? tests/headless/test_ravg_negative_window_2164.tcl
