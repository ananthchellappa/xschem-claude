# R13-J1: the Command window carries out one typed line at a time

Repair of a fault found at the rehearsal of the look cards (12 December 2026), on a road of
this batch (issue 2240's typed door with issue 2227's rule that a box does not take the
keyboard out of a line of text). Tcl only; nothing committed.

## What a designer saw, and why

With unsaved work, `replay_action_log_run <file>` typed in the Command window brings the box
`Replay action log`; the cursor stays in the Command window's line. `y` typed there and
Return: Tk's `Application Error` box (`can't rename to "::ciw_saved_puts": command already
exists`), which held every click until its `OK`; after `OK` and `No` the Command window also
said `# the typed line held more than the replay ...`, which was not true. Nothing was lost.

Cause, by proc: `ciw_exec` (`src/ciw.tcl`) was entered a second time while its first call
waited in the box. The second call took the `y` out of the line and put it into
`::ciw_history`, then its `rename ::puts ::ciw_saved_puts` failed (the first call's stand-in
was still in place); the error left a binding, so it was a background error and Tk made its
box of it. The untrue sentence came from `replay_unsaved_ask`: `door_press_wrapper` reads
"the typed line" of the first call as the history's last line, which was now `y`, so
`door_is_whole_line` answered no.

## What was built (exactly the brief's cure)

`ciw_exec`, two places:

- After the test for an empty line and before anything else: when `::ciw_exec_under_way` is
  set, it says the one sentence with the tag `error` and returns. Nothing is evaluated; the
  line, the history, `puts`, the session log (`xschem log_action -reset`, `-suppressecho`)
  and `::ciw_out_pending` are not touched.
  `A command is still under way (a box may be waiting for its answer): answer it first. This line was not carried out.`
- `set ::ciw_exec_under_way 1` on the line before the existing `catch {uplevel #0 $cmd}` and
  `set ::ciw_exec_under_way 0` on the line after it: down on every way out of the
  evaluation, an error included (`catch` takes `return`, `break` and `continue` too).

Nothing else changes: not the box, not issue 2227's rule, not what the first line does.

The two things seen after the error box, by reading and by a run (rows W3, W4): the second
call no longer reaches the history, so `door_press_wrapper` reads the first line and the
untrue sentence is not said; the session log holds `# declined: replay_action_log_run <file>`
once, followed by `#= 0`.

One choice the brief does not name: a Return on an EMPTY line while a line is under way says
nothing, as before (the guard stands after the test for an empty line; there is no text to
leave and no line that "was not carried out"). The other side: the sentence there too.

## Rows (in `tests/headless/test_replay_door_asks_once_over_unsaved_work_2240.tcl`; no new suite)

All four need a display (the Command window is Tk) and are named in the suite's `skip:` line
on `--nogui`; W4 needs the session log and is named in the `skip:` line of the arms without
it. The watcher got one answer more, `line:<letters>`: the letters and Return as generated
keys while the keyboard is in the Command window's line, after which the box gets its next
answer. Background errors are written down through `interp bgerror {} <recorder>` for the
road's time (Tk's box for one would hold the grab and block the suite), so "no `Application
Error` box" is read as "no background error", its cause.

| row | what it does | red with the cure off (measured) |
|---|---|---|
| W1 | a line of the test's, typed through `ciw_exec`, puts a second text into the line and calls `ciw_exec` again; then the first comes back; then the next Return on the text left in the line | the second Return raises `can't rename to "::ciw_saved_puts": command already exists`, the line is empty, the second text is the history's last line, `> set ::T_W_RAN 1` is echoed where the sentence should be, the sentence is `not said`, and the next Return finds an empty line (the value is never set) |
| W2 | the same, the first line ends in an error; the next Return is carried out (the flag is down) | as W1, with the first line's own error echoed |
| W3 | the road: unsaved edit, keyboard in the Command window's line, the door typed; while the box stands `y` and Return as keys, then a click on `No` | one background error `can't rename to "::ciw_saved_puts": command already exists`; the line is empty right after the second Return; the door's sentence AND `# the typed line held more than the replay ...`; the sentence of a second Return said 0 times; the history's last line is `y` |
| W4 | the road again with the session log on: all of W3, and the lines the log gained | all of W3's reds. The log's lines themselves are the same with the cure off (`# declined: ...` once, `#= 0`): that part alone does not make the row red, it guards that the cure adds no line |

Green, each row reads: no error at the second Return, its text still in the line and not in
the history, the sentence once and tagged `error`, between the first line's echo and what it
answered; `::ciw_saved_puts` gone and `puts` not the Command window's stand-in afterwards;
the next Return carried out as ever. W3/W4: the box written down at both answers with the
keyboard in `.ciw.c.e`, no background error, nothing of the file carried out, the door's one
sentence alone.

How the red was seen: the guard's `if` was changed by hand to `if {0 && ...}`, the suite run
on the display arm and on `--logdir`, the guard put back; `src/ciw.tcl` was then compared
byte for byte with a copy kept before the switch, and `git diff` shows only the change.

A trap met while writing the rows: `tests/headless/scratch.tcl` makes `puts` a proc of its
own (the watchdog's last line), so `info procs ::puts` is not empty in any suite; the rows
read whether the body of `puts` is the Command window's stand-in instead.

## Runs (each `sh ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>`, one at a time)

The changed suite:

| state | `--nogui` | display | `--logdir` |
|---|---|---|---|
| cure off | (rows skip there) | `RESULT: 3 FAILED (39 passed)`: W1 W2 W3 | `RESULT: 4 FAILED (48 passed)`: W1 W2 W3 W4 |
| cure on | `RESULT: ALL PASS (7 checks)` | `RESULT: ALL PASS (42 checks)` | `RESULT: ALL PASS (52 checks)` |

Its `skip:` lines with the cure on: `--nogui` names every row of the door given by the menu
or a typed line, W1 W2 W3 W4 among them (no display); the display arm names `L1 L2 L3 W4 H1
H2 H3 H4 H5 P3` (needs the session log); `--logdir` prints none (K1's real key ran).

The neighbours, cure on, after the papers were written (verdict lines; `test_no_untitled_litter` last on each arm):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ciw_interactive_load` | ALL PASS (12 checks) | ALL PASS (12 checks) | ALL PASS (12 checks) |
| `test_ciw_actionlog_output` | ALL PASS (25 checks) | ALL PASS (25 checks) | ALL PASS (25 checks) |
| `test_ase_run_key_minimized_ciw_2013` | ALL PASS (2 checks); skip: W1 W1b W2 W3 W4 W4b W5 W6 W7 W8 W9 (no DISPLAY) | ALL PASS (13 checks) | ALL PASS (13 checks) |
| `test_ciw_names_waveforms_window_2123` | ALL PASS (1 checks); skip: V0 V1 V2 V3 (no DISPLAY) | ALL PASS (5 checks) | ALL PASS (5 checks) |
| `test_calc_refusal_ciw` | SKIP (no X: the Calculator status line is Tk-only) | ALL PASS (28 checks) | ALL PASS (30 checks) |
| `test_selflog_grep_guard` | ALL PASS (392 checks) | ALL PASS (392 checks) | ALL PASS (396 checks) |
| `test_startup_quiz` | ALL PASS (735 checks) | ALL PASS (820 checks) | ALL PASS (820 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) | ALL PASS (102 checks) |
| `test_no_untitled_litter` | ALL PASS (28 checks); skip: X2217-Q3 (no display), G1 (not started by the regression) | ALL PASS (29 checks); skip: G1 | ALL PASS (29 checks); skip: G1 |

Not-pass: one, and it is the suite's own: `test_calc_refusal_ciw` skips itself whole on
`--nogui` (it is registered for the display arm alone). Run on the landed head (the built
copy of the code before this repair) with the same line: the same `SKIP`, word for word.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## What is NOT built

- A box that takes the keyboard from the Command window's line.
- The same guard for Tools > `Execute TCL command`.
- No tip-of-the-day question (the brief names none; `test_startup_quiz` is green on the three
  arms, so no existing question was made wrong).
- No new suite, no registration change, no `make`.
- `doc/claude/TEST_LESSONS.md` is not touched (the trap above is told here for whoever keeps it).

The two answers asked for:

- **Would the cure serve a box that takes the keyboard from the line?** It does not replace
  it and does not stand in its way: with such a box the `y` and Return land in the box and
  this guard is never met on that road; it stays as the net under every other second Return
  (a click back into the line while a box stands, a typed line that waits in `vwait`).
- **Would it serve Tools > `Execute TCL command`?** Not as built: that dialog evaluates in
  `tclcmd_ok_button` with a stand-in for `puts` of its own (`redef_puts`). The same shape
  would cure it (a flag around its `catch`, tested before `redef_puts`, the text left, one
  sentence), but it needs its own flag and a place of its own to say the sentence.

## Papers in this change

- `doc/claude/issues/2240-*.md`: the section "Found at the rehearsal (12 December): a second
  Return while the box waits"; the stamp line is as it was.
- `doc/claude/issues/2232-*.md`, the look card's step 7 and its "To see" line: the files hold
  the same wires at the same places; a wire's saved name can differ (`{lab=#net1}` drawn by
  hand, `{}` replayed; the same before the issue). No code changed for it.
- This receipt.

## Searched before building (a question kept by name)

`/usr/bin/grep -rn` of `ciw_saved_puts` and `ciw_exec` under `doc/claude/issues`, and the
names of the open `rule` entries for the Command window, the two issues and the Execute TCL
dialog: no open issue or rule keeps "what a second Return does while a line is under way".
Issue 2240's Open 4 (the Execute TCL dialog, a bound key) is left as it stands.

## About my own runs

- The guard waited 60 s once (load).
- The loop over the display and `--logdir` arms of the neighbours was moved to the background
  by the tool after 180 s; it stayed one serial chain, nothing was started beside it, and its
  end was waited for.
- One run on the landed head's built copy (the `SKIP` above); nothing of that tree's files
  was changed by it.
- Nothing was stopped by a signal; no run stood.

## Files changed (`git status --short`)

```
 M doc/claude/issues/2232-lines-of-the-session-log-that-did-not-replay-as-the-session-went.md
 M doc/claude/issues/2240-the-replay-door-asks-once-when-the-session-holds-unsaved-work.md
 M src/ciw.tcl
 M tests/headless/test_replay_door_asks_once_over_unsaved_work_2240.tcl
?? doc/claude/left_1915_batch/receipts/R13-J1-fix.md
```

## The driver's own part (12 December)

- Read: the change to `ciw_exec` (the test stands behind the empty-line return, so a Return on an empty
  line while a line is under way stays silent as before; the flag goes up on the line before the
  existing `catch` and down on the line after it).
- One paper more: issue 2228's Open 5 reads **Built**. The rehearsal ran that issue's own case again
  on the landed batch and all six of its roads write both devices; the cure is issue 2226's.
- The driver's own check and the whole regression are recorded in the batch's ledger.
