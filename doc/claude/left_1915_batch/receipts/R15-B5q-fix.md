# R15-B5q — issue 2388: a quick double press of Escape deselects everything

Procs and functions changed or added (full names):

- `src/callback.c`: ADDED `callback_key_time()`, `double_esc_release()`, `double_esc_press()`,
  `double_esc_deselects()` (and the file's statics `key_time_given`, `esc_last`, the macros
  `ESC_REPEAT_MS`, `X_TIME_MASK`); CHANGED `handle_key_press()` (one more parameter, `key_time`;
  its `case XK_Escape:` arm), `callback()` (takes the key event's time at its top; its
  `case KeyRelease:` arm; the call of `handle_key_press()`).
- `src/scheduler.c`: the `callback` branch of `xschem_cmds_c()` (an optional last word).
- `src/xschem.h`: the prototype of `callback_key_time()`.
- `src/xschem.tcl`: `set_bindings` (the canvas's `<KeyPress>` and `<KeyRelease>` scripts end
  with `%t`); the line `set_ne double_escape_deselects_ms 0` with its note.
- `src/cadence_style_rc`, `src/keys.help`, `src/startup_quiz_bank.tcl`, `doc/claude/FAQ.md`.
- `tests/headless/real_keys.py`: the items `kd:<keysym>` and `ku:<keysym>`.
- `escape_terminal()`, `escape_do()`, `escape_gesture()`, `abort_operation()` and the
  `unselect_all` branch are NOT changed.

## What the user asked and what was there

"bind double (quick) press of Esc to deselect all" (23 December). Measured first on the code
before (`probe_before.tcl`, real keys from `real_keys.py` on a private Xvfb, the session log
on; stock keys and the Cadence settings; two devices and a pin selected): Escape once, twice
150 ms apart and held for 1.5 s leave the selection as it was and write no line; with a move,
a wire or a symbol in hand Escape gives that up and no more. Nothing reads a second press.
`callback()` gets every key's press and release, without the event's time. The server repeats
a held key as a release and a press with ONE time (first after 662 to 664 ms, then every
40 ms; 126 pairs of 126).

## What changed

- The canvas's own bindings hand the X server's time of a key's press and release to the
  engine as a last word of `xschem callback` (optional: every other caller is as before).
- `double_esc_press()` is asked in the Escape arm BEFORE `escape_terminal()` and notes the
  press; where it answers 1, `double_esc_deselects()` runs after `escape_terminal()`:
  `unselect_all(1)` and the line `xschem unselect_all` when something was selected before and
  nothing is after. The first press and every press that is no second press run
  `escape_terminal()` alone, as before.
- The second press counts with: the setting above 0; a time on this press and on the press
  before; the same window (`xctx`); the press before at most the setting ago; a release of
  Escape seen in this window after it, more than 5 ms before this press; nothing under way
  (no bit of `ui_state` beside `SELECTION`, no `MENUSTARTDESCEND`, no `last_command` with
  `persistent_command`, no mouse button in the event's state, `semaphore` below 2); not a
  Waveforms window. A press that counted ends its pair.

## The test for a repeat, and why

A release between the two presses AND the second press later than that release by more than
5 ms. The release alone is not enough (the server sends one before every repeated press); the
time between the two presses alone is not enough either (a repeat comes every 40 ms). The
server's own times are used because xschem's clock at the moment it reaches a key depends on
the machine's load: a hand's release and press that waited in the queue behind a redraw would
arrive microseconds apart. 5 ms: the server stamps the two halves of a repeat one after the
other (one time in every pair measured); a hand cannot lift and press again within 5 ms.

## Rows, and how each was seen red

Suite `tests/headless/test_double_esc_deselects_2388.tcl`, registered in `hcases` and `dcases`.
Checks: 19 with `--nogui`, 29 on the display, 35 with `--logdir` (every row runs there).
Row W3 (two tabs) was added after the first runs on the code before and after the first
mutants: the figures of those runs below are of the suite without it. With W3 the suite on
the code before, `--logdir`: 15 FAILED (20 passed), W3 among them (`before3_armlogdir.out`).

Seen red (the suite as it is, started on the binary of the code before, `XSCHEM=<that tree's
binary>` through this copy's `run_suites.sh`; `before_arm*.out`, `before2_armlogdir.out`):
`--nogui` 9 FAILED (10 passed), the display 12 FAILED (16 passed), `--logdir` 14 FAILED
(20 passed): T1, T2, T5, T6, T8, T9, U3, U7, B1, W2, K1, L1, L3, D1. Before `make`, on this
copy's old binary with the new Tcl: 8 FAILED of 18 (`oldbin_nogui.out`).

Green on the code before and after, the controls: T3 (the setting 0, unset, below 0), T4 (a
key held down), T7 (`escape_deselects` on), U1, U2, U4, U5, U6 (a move, a copy, a wire, a
symbol in hand, a button held, a busy window), W1 (two windows), K2 to K6 (real keys: apart,
held, the setting 0, a move and a copy between), L2, L4, L5, C1, E1, E2.

C1, byte for byte: the lines of a stock session (R1 clicked, a rectangle with Shift, Escape
twice 150 ms apart and twice with no time) printed by the suite on the code before and after
are the same 171 bytes (`c1_before.txt`, `c1_after.txt`, `cmp`).

Rows E of `tests/headless/test_rectangle_line_2251.tcl` and the suite of issue 2193: unchanged
files, green on three arms (below).

## Mutants (each a changed `src/callback.c`, built, the suite with `--logdir`; `mutants.sh`, `mut_*.out`)

| mutant | red rows |
|---|---|
| the time test dropped (`<= ms`) | T2, K2, L2 |
| the repeat test dropped (the release and its 5 ms) | T4, K3, L2 |
| the "nothing under way" test dropped | U1, U2, U4, U6, U7, K5, K6, L5 |
| the log line dropped | L1, L3 |
| the same-window test dropped | W1 (and W3, in a second run with that row: `mut_M5b_window.out`) |

The good file was put back and built after them (`cmp` with the kept copy: the same).

## What the real presses depend on

The rows with real keys wait by the wall clock in the helper; what decides is the server's
time of each event. K1 reads the times the canvas was handed and tries again (four times at
most) where the machine stretched the 150 ms past the setting; if no try came within it the
row prints `skip:` with every try's times. K2 (700 ms) can only grow. K3 prints `skip:` where
the server did not repeat the held key past three times the setting. Every K row's name says
the times it was handed. A row before can make a pair with the next row's first press (two
real rows are less than 400 ms apart): every case starts with an Escape that has no time,
which ends the pair.

## The designer's start line

`probe_user.tcl` / `probe_user.out`: `sky130A/cadence_style_rc`, the bandgap bench, a private
display 1920x1080 under openbox, the keyboard in the sheet, three devices selected, the
session log on. The setting reads 400. Once: 3 selected, Delete deletes 3. Twice (press 0,
151): 0 selected, line `xschem unselect_all`, `u` and Delete change nothing. Apart (701): 3.
Held 1.5 s (21 repeats): 3. Escape, `m`, Escape (222 ms): 3, no move. `w`, Escape, Escape:
0 and the line. Three presses: 0, ONE line. The sheet was not saved; no autosave file left.

## Runs

See the report `/home/analog/gbs15/driver/build15_B5q.md` for the family's verdict lines
(`family_*.txt` in the records) and what did not run (`family_rest.txt`).

## Quiz

`escape-twice-deselects`, topic `Escape and the selection` (third question of that topic).

## Join

- `tests/run_regression.tcl`: one line in each list, after `test_port_message_runs_once_2387`.
- `src/callback.c`: the new block stands right after `escape_gesture_keeping_selection()`;
  the Escape arm of `handle_key_press()` calls `double_esc_press()`, `escape_terminal()`,
  `double_esc_deselects()` in that order. Another item that changes the Escape arm keeps
  that order: the question is asked before Escape's work.
- `src/xschem.tcl` `set_bindings`: the two scripts end with `%s %t`. A suite or a proc that
  compares the canvas's `<KeyPress>` script as text reads one more word (none found by grep).
- `doc/claude/issues/NUMBERING.md`: 2388 recorded ahead of the pointer, the pointer unchanged.

## Decisions that are the user's

1. The name `double_escape_deselects_ms` (proposed; the other: any name, four files).
2. A press that was the second of a pair ends the pair (the third quick press is a first
   press; four presses are two pairs). The other: every press pairs with the one before.
3. What lies between the two presses is not asked, only what is under way at the second
   (an object clicked between them goes with the rest). The other: any key or button between
   ends the pair; not built, because keys the Cadence profile binds on the canvas itself do
   not reach the engine's key entry and the sentence would not hold for them.
4. The wire or line command that rests (stock keys with `persistent_command`) counts as
   under way. The other: it does not, and the second press deselects while the command ends.
5. An Escape taken by a placement form is never part of a double press (issue file, Open 3).
6. The 5 ms of the repeat test (issue file, Limits).

## Met beside the item (not worked on)

- The start of a move (`m`) lets a selected pin go and writes no line; given up by Escape the
  session ends without the pin and the log given again ends with it. The same with the
  setting 0 and on the code before. To see it: the suite's `PICK` steps, then `m`, a motion,
  Escape, with `en_pin_select` on and the session log; `after2_armlogdir_b.out` has the two
  ends (`FAIL-why`). Row L5 uses devices alone for that reason.
- `src/keys.help` says of Escape "Abort, redraw, unselect"; with `escape_deselects` off (as
  shipped) one Escape does not unselect. The line was left; the new line stands under it.

## What is left

The designer's own X server was not measured (issue file, Open 2). Not tried with real keys:
a second window and a second tab (rows W1 to W3 give the times themselves), a property form
that waits while Escape is pressed twice on the sheet, a placement form open, the Waveforms
window (read: its filter hands Escape on without a time, and the engine asks `wave_viewer`),
the Windows build.
