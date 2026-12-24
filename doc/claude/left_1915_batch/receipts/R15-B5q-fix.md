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

This table is of the first cut. The sections "Later the same day" and "The rule as two taps"
below correct it: with the repeat test dropped K3 and L2 are no longer red, and each later
change has mutants of its own.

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

The family's verdict lines are in the records of this item (`family_*.txt`), with what did
not run (`family_rest.txt`).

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
- `src/keys.help` said of Escape that it unselects; with `escape_deselects` off (as shipped)
  one Escape does not. Corrected later the same day, with the manual's copy (below).

## Later the same day: the hold, the rows of two windows, the key list

Records: the folder `rep/` beside the first records of this item.

**A key held, let go and pressed again.** On a server that repeats the key, the press after
a hold came within the setting of the server's LAST repeat and let the selection go; on a
server that does not repeat, the same hand kept it. Now the setting's time runs from the
hand's press: `double_esc_press()` keeps the time of the hand's press apart from the time of
the last press, and a press that the repeat test reads as a repeat does not become "the
press before". Measured with the same probes before and after (times given: `p1_asis.out`,
`p1_after.out`; real keys on a private Xvfb: `p2_asis.out`, `p2_after.out`), the setting 400,
three selected, the figure is what is selected at the end:

| the presses | before | after |
|---|---|---|
| held 1.7 s as repeated, let go, pressed 50 ms later | 0 | 3 |
| held 3 s as repeated, let go, pressed 300 ms later | 0 | 3 |
| held 1.7 s on a server that repeats with presses alone, let go, pressed 50 ms later | 0 | 3 |
| the same hand on a server that does not repeat (press, release 1.7 s later, press) | 3 | 3 |
| held 1.7 s as repeated, let go, pressed 500 ms later | 3 | 3 |
| real keys: held 1 s, let go, pressed 30 ms later (the server repeated it 9 times) | 0 | 3 |
| real keys: held 1 s, let go, pressed 300 ms later | 0 | 3 |
| real keys: held 1 s, let go, pressed 600 ms later | 3 | 3 |
| real keys, the server's repeat switched off: held 1 s, let go, pressed 30 ms later | 3 | 3 |
| real keys: held 3 s | 3 | 3 |

Every other line of the three probes reads after the change as before it (`cmp.sh`).
Rows T10 to T14 (times given) and K7, K8 (real keys).

**Rows W1 and W2** were red where the real pointer rested in the main canvas: in the display
list's order with the session log on (`lane_asis.out`: 2 FAILED, W1 and W2), green after
(`lane_after.out`, `lane_after2.out`). They put the pointer first now and check which window
each press acted on. The other rows that give a key: T, U, L and C1 go through the canvas of
the one window there is, which is the current one; W3 goes through the one canvas the tabs
share; the K rows move the pointer into the main canvas themselves.

**Rows K.** A row whose key did not reach the canvas prints one `skip:` line that says so
(seen in a scratch copy of the suite with the keyboard put into an entry of another window:
eight `skip:` lines, one a row, and no red; `shape_E.out`). K5 and K6 check that the second
Escape came within the setting in the run with the setting on, try again where it did not,
and print that run's times (seen in a scratch copy with the helper's waits made long: the
second Escape 852 ms after the first in each of four tries, both rows `skip:`;
`shape_D.out`). K2 no longer counts the
presses. U5 says what it shows.

**The key list.** Escape's first line of `src/keys.help` names the setting that decides the
unselect; `doc/xschem_man/commands.html` has the same two lines. Row D2 compares them.

**Mutants again** (each a changed `src/callback.c`, built, the suite with `--logdir`;
`mutants.txt`, `mut_*.out`, `mutant_*.diff` in `rep/`):

| mutant | red rows |
|---|---|
| a repeat becomes "the press before" again (the rule as it was) | T10, T13, K7 |
| the repeat test dropped from the second press | T4, T13, T14, K8 |
| the time test dropped (`<= ms`) | T2, T10, T11, T13, K2, K7, L2 |
| the "nothing under way" test dropped | U1, U2, U4, U6, U7, K5, K6, L5 |
| the log line dropped | L1, L3 |
| the same-window test dropped | W1, W3 |

K3 and L2 are no longer red with the repeat test dropped: a hold whose first repeat comes
later than the setting is kept by the time of the hand's press as well. The good file was
put back and built after them (`cmp` with the kept copy: the same; `make -q`: 0).

**On the code before** (the suite as it is now on that tree's binary; `before_*.out` in
`rep/`): `--nogui` 13 FAILED (12 passed), the display 17 FAILED (20 passed), `--logdir`
19 FAILED (24 passed): T1, T2, T5, T6, T8, T9, T10, T12, T13, T14, U3, U7, B1, W2, W3, K1,
L1, L3, D1. After: 25, 37 and 43 checks, three times running on each arm in one start, and
43 in a used test home.

## The rule as two taps

Records: the folder `last/` beside the first records of this item.

**What was found.** The first repeat of a held Escape that reached a window which had not
noted the hand's press was taken for a press of the hand there: `double_esc_release()`
dropped a release where no press was noted in that window, so the repeat's own release was
not seen, the repeat became "the press before", and a press after the hold within the
setting let that window's selection go. Four shapes, the setting 400, measured before the
change and after it with the same probes (`pc1`, `pc4`, `pc5` of the records; the figure is
what is selected in the window the tap went to):

| shape | before | after |
|---|---|---|
| two windows, times given: held in the main one, the pointer put into the second, five repeats there, let go, tapped 30 ms later | 1 -> 0 | 1 -> 1 |
| two windows, real keys and the real pointer: held 0.9 s in the main one, the pointer moved into the second one's sheet, 150 ms later let go, 30 ms later tapped | 1 -> 0 | 1 -> 1 |
| two tabs, times given: held in the first, the second taken in front while it is held, let go, tapped (repeats as a release and a press; as presses alone) | 1 -> 0, 1 -> 0 | 1 -> 1, 1 -> 1 |
| one window, no Escape with a time noted on the sheet before: four repeats reach it, let go, tapped (as a release and a press; as presses alone) | 3 -> 0, 3 -> 0 | 3 -> 3, 3 -> 3 |

**What changed.** A double press is two taps. (1) `double_esc_release()` notes a release
with its time in whatever window it is handed, a press noted there or not, and
`double_esc_press()` reads a press within 5 ms of the last release seen anywhere as a
repeat. (2) Once a repeat is read, the press before it is no tap: "the press before" is
emptied, as a used-up pair empties it, so the press after a hold that the server repeated is
a first press whatever the setting. With it: a short hold WITH one repeat and a quick press
keep the selection now (row T14's second shape turned); a real key held 1.2 s with the
setting 2000, let go and tapped keeps it (it let go before); press, 300 ms down with no
repeat, release, press 50 ms later is still a double press (row T12).

**Rows.** The new text of the suite on the binary before this change, `--logdir`: 7 FAILED
(42 passed): T14, T15, T16, W4, W5, K9, K10 (`asis_logdir.out`). After: ALL PASS (49 checks).

| mutant (a changed `src/callback.c`, built, the suite with `--logdir`) | red rows |
|---|---|
| a release is noted only in the window of the last press, with a press noted there | T16, W4 |
| a repeat no longer empties "the press before" | T14, T15, W5, K9 |

K10 and the first halves of W4, W5 and T15 are held by both parts: red with neither, green
with either alone. The good file was put back and built after the two (`cmp`, `make -q` 0).

**The probes again.** Of their lines, these read otherwise after the change, and no other:
the four shapes above; a hold with one repeat on a server whose delay is 250 ms and a press
(let go before, kept now); the real hold with the setting 2000 (the press after it kept, the
tap after that one lets go); a release with no press before it and a press 2 ms later (that
press is a repeat now, and the press 150 ms after it a first press: kept); a stray release
2 ms before the second press of a pair (the second press reads as a repeat, as before, and
now the press before it is no tap either: the third press is a first press, kept).

## What is left

The designer's own X server was not measured (issue file, Open 2). Not tried with real keys:
a second window and a second tab (rows W1 to W3 give the times themselves), a property form
that waits while Escape is pressed twice on the sheet, a placement form open, the Waveforms
window (read: its filter hands Escape on without a time, and the engine asks `wave_viewer`),
the Windows build.
