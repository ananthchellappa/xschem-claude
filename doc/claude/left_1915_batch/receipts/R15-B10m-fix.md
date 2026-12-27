# R15-B10m: a load that shows its notice goes on in the window it began in (issue 2400)

Functions and procs changed or added, by full name. `src/save.c`: `load_schematic()` (the mark of
a busy window and the mark of a walk round its `update` and its notice). `src/xschem.tcl`:
`alert_wait` (new), `alert_` (its two waits go through `alert_wait`). `src/xinit.c`: a comment
above `window_walk_begin()` (who raises the mark). Suite
`tests/headless/test_load_notice_keeps_its_window_2400.tcl` (new, registered in both lists of
`tests/run_regression.tcl`). Papers: `doc/claude/issues/2400-…md`, one line of
`doc/claude/issues/NUMBERING.md`, one lesson in `doc/claude/TEST_LESSONS.md`.

The first commit carried no tip-of-the-day question (nothing new in the ordinary course); the
second adds one (below).

## What was asked

The older fault met beside issue 2380: a load that shows its notice goes on in whatever window
is current when the notice closes, and wipes that window's drawing. Measure it first, find the
family (every place where the engine shows a box or reads events in the middle of an operation
and then goes on in the current window), pick the smallest cure that leaves the data right for
the whole family and says nothing new where nothing went wrong.

## "Today", measured first on the code before (`5c4b0a0c4`)

A real pointer and real keys on a private display, the settings as shipped and the user's key
file: the same lines in both. A main window; a second window B (its file: one wire and three
devices; three more wires drawn and not saved). From B a new window is asked for a file that
is not there. The box `Unable to open file` comes up with no grab. The pointer goes onto B's
sheet, then a click on OK.

| step | the code before |
|---|---|
| the pointer on B's sheet, the box still up | B is the current window |
| after OK | B: no wire, no device, no unsaved mark, title with no star; the new window empty and named after the missing file; B's file untouched |
| a click in B and `u` | the drawing is back less the last edit; a second `u` takes one more |
| Ctrl-S in B at once | nothing is written (no unsaved mark) |
| B's close button at once | B closes, nothing is asked, the unsaved wires are gone |
| one more wire in B and a save (row `W1b`) | the file holds that one wire: what it held is gone from the disk |

The worst that can happen to a file: the wipe, any edit in the emptied window, a save.

A typed `xschem load <no such file>` shows no box and touches no other window. Tabs alone are
not touched.

## What changed

* `load_schematic()`: before its `update`, `window_walk_begin()` and, where the window is not
  busy already, `window_wait_mark()`; after the box, `window_wait_unmark()` and
  `window_walk_end()`. The mark makes the window busy: a busy window is not left (a crossing
  into another drawing area is a visit that only redraws, a switch is refused). The mark of a
  walk makes it a window a command will come back to: its close and Quit are refused
  meanwhile, with issue 1924's sentence. Both come off on the window they were put on,
  whatever is current then.
* `alert_wait`: the one place `alert_` waits. Where the current window is not busy already it
  marks it (`xschem wait_mark`), waits, and takes the mark off (`xschem wait_unmark`), also
  where the wait raises. So every notice and every Yes/No question of `alert_` holds the
  window it was asked in.
* A window that is busy already gets no second mark: its count under a notice is what it was.
  The first form of the cure marked always, and 28 rows of
  `tests/headless/test_netlist_holds_window_1924.tcl` went red: they read a count of one
  under a netlist's notice. That suite is not touched.
* A load with no notice takes no mark. Nothing is said that was not said before.

## The family, and what is cured

| # | place | the box | grab | what goes on after | now |
|---|---|---|---|---|---|
| 1 | `load_schematic()`: every road of a load | `update`, then `alert_` | none | the drawing cleared, the unsaved mark off | cured; measured |
| 2 | the four notices of a save that failed (`src/save.c`) | `alert_` | none | the save's failure road | cured by `alert_wait`; read |
| 3 | `has_included_subcircuit()` (`src/token.c`) | `alert_` | none | the netlist goes on | cured by `alert_wait`; read |
| 4 | `launcher()`: its error notice | `alert_` | none | returns | cured by `alert_wait`; read |
| 5 | notices of the dispatcher and the key table, the `bbox()` and `select_rect()` error notices | `alert_` | none | returns or sets a variable | cured by `alert_wait`; read |
| 6 | boxes nobody waits for (`load_sym_def()`, `place_symbol()`) | `alert_ … {} 1` | none | goes on at once | marked until the box is in view; read |
| 7 | every caller of `alert_` in `src/*.tcl` | `alert_` | none | the caller's next lines | cured by `alert_wait`; rows `A1`, `A2` |
| 8 | `ask_save` (the save's questions, the way up, a cell's own schematic) | `ask_save` | a grab | the save, the way up | left: a grab; read, not measured |
| 9 | `ask_drop_unsaved()` and the other boxes of Tk | `tk_messageBox` | Tk's own | the close, the symbol | left: a grab; read, not measured |
| 10 | the engine's forms (Place text and the like) | a form | none | the text is made | left: marked by their callers since issue 2078 |
| 11 | `launcher()`'s `update`; the three `update` of the start | no box | - | the selection is read; one window | left (issue file, Open 1) |

## What the first commit did not hold, measured on it before the change (the second commit)

Functions and procs changed or added by the second commit. `src/save.c`: `load_schematic()`.
`src/xinit.c`: `new_schematic()`. `src/callback.c`: `callback()`. `src/xschem.tcl`:
`notice_stand`, `notice_answer_first`, `notice_refuses_new`, `notice_load_gone` (new),
`alert_wait`, `alert_` (its two calls of `alert_wait` pass the notice's text), `tab_by_hand`.
`src/startup_quiz_bank.tcl`: the question `load-notice-keeps-its-window`.

Each of these was red on the first commit's code before anything was changed (the suite's new
rows run on it; `P1b` and `G1` after a repair of the rows, on that code built again):

| what a hand or a script does while the notice stands | the first commit | now | row |
|---|---|---|---|
| the tab row's ` + `, then the pointer onto the other window's sheet, OK | a new tab comes in front free; after OK the other window is cleared, its unsaved mark off; the next wire and save write one wire over its file | no tab is made, one sentence names the notice; every window whole | `P1`, `P1b` |
| tabs alone: the ` + `, a click on the first tab, OK | the first tab's sheet is cleared | no tab is made; the first tab does not come in front | `P2` |
| a script's `create_window` | the window just made is cleared | no window is made | `P3` |
| a window that is current by any door when the notice closes (the refusal taken out for the row) | that window is cleared | the load goes back to its own window | `L1` |
| a script closes the load's window (`xschem new_schematic destroy_all 1`) | the main window is cleared | the load does nothing more and says so | `G1` |
| a press or a key on a sheet; the other window over the box | nothing is said; the box stays under the window | the box comes up; that window's status line reads `Answer the notice first: ...` | `K1` |
| a notice from a timer while a move rides the pointer; a press | nothing is said | the move stays in hand; the line says why | `K2` |
| tabs alone: one click on the first tab | refused, nothing said (on the code before the first commit: the tab came in front and was cleared) | refused, and the line says why | `P4` |

The line is written at the END of the event's handling: written at its start, the press's own
readout (a move in hand writes one) stood in its place. The whole sentence of a refused new tab
goes to the Command window, the short line to the status line of the tab or window in view.

A tip-of-the-day question now, because a designer meets something new: the line `Answer the
notice first: ...` and a ` + ` that makes no tab while a notice stands.

## What the second commit did not hold (the third commit)

Procs changed by the third commit, both in `src/xschem.tcl`: `notice_answer_first` and
`tab_ctx_cmd` (its arm `open`). `src/startup_quiz_bank.tcl`: the answer of
`load-notice-keeps-its-window` (not "any sheet": the new window's own sheet takes no key or
click until its notice is answered).

| state | the second commit | now | row |
|---|---|---|---|
| tabs alone, the notice of a load for a NEW tab (the new tab is current, the first tab in view); a press on the sheet, then motions; a key | the line was written for the tab in view, and the current tab's next readout took its place: a press's line went at the first motion, a key's was never seen | the current tab says the line; it stands through motions and keys and comes down with the notice | `T1` (red on the second commit's code) |
| the tab menu's entry that opens the other view in a new tab, under a notice, the tab in front of type `spice` | no tab came, and the entry's `xschem set netlist_type symbol` was carried out in the tab in front: its type became `symbol` and stayed | the entry asks whether a tab came; the type stays | `M1` (red on the second commit's code) |
| a wait of a box that raises (the box destroyed before it is in view) | the count of standing notices came down, and no row said so | the same code; a row | `E1` (red with the count taken down only where the wait did not raise) |

A timer's notice in the tab in front reads as before (the line after a press, after motions,
after a key; measured with one probe on a private display, beside rows `K2`, `P2`, `P4`).

The family of the tab menu's entry: every caller in `src/*.tcl` of `xschem new_schematic
create` (there is none of `create_window`): `open_sub_schematic` counts the windows and writes
its line of the log only where a tab came (the model); `tab_add_by_hand` does nothing after its
line of the log, which is a comment where no tab came; `tab_ctx_cmd` went on with a line for
the tab it believed it made, and asks now.

## Every choice built that the request does not spell out

* The busy mark, of the three cures named (the issue file says why not a grab and why not a
  switch back).
* The mark sits in `alert_` itself, so it holds for every caller, not for the load alone.
* The load takes its own mark as well, because its `update` comes before the box.
* The close of the window a load's notice is for is refused while the notice stands, by the
  mark of a walk and its existing sentence, in place of a new guard and a new sentence. Met
  while the cure was read: on the code before, the close button pressed with the notice up
  took the window away and the load went on in the window that came in front (row `W5`).
* A window that is busy already is not marked again.
* A box nobody waits for is marked only until it is in view.
* No row for a box with a grab.

## Rows, and how each was seen red

The suite was run on the code before from this copy's file (`/home/analog/g15pk`), on three
arms; the mutants were built in this copy, each alone, on the display arm, and taken back.

| row | on the code before | mutant that reddens it |
|---|---|---|
| `U0` | red | - (the proc is not there before) |
| `U1` | green (a control) | the unmark of `alert_wait` out; the unmark of the load out |
| `W1`, `W1b`, `W2` | red | both marks out (the code before); each single mark out leaves them green |
| `W4` | red | the load's mark out |
| `W5` | red | the mark of a walk out |
| `A1`, `A2` | red | the mark of `alert_wait` out |
| `A3` | green (a control) | the unmark of `alert_wait` out |
| `A4` | green | a mark put on a window that is busy already |
| `C1`, `C3` | green (controls) | - |
| `C4` | green (a control) | the unmark of `alert_wait` out |

## In the user's form

The first measurement, and a measurement of the cure while it still marked always, were made
with real pointer moves and real key presses in a session started with the user's key file,
beside the settings as shipped. The cure as committed is held by the suite's rows, where the
X server moves the pointer; the suite was started once in a used home with that key file
(it ended with the exit code of no failure; its rows' lines went to that session's Command
window).

## Gaps I know of

- No row moves the pointer while a box WITH a grab stands (groups 8 and 9 are read).
- Quit under a load's notice is refused by reading (`quit_xschem` asks the mark of a walk): no
  row asks Quit there.
- The load's "no second mark" has no mutant of its own: issue 1924's suite reads it.
- `launcher()`'s `update` is left (issue file, Open 1).
- The callers of `alert_` were not read one by one; the mechanism is held by `A1` and `A2`.
- A window closed while a notice of `alert_` other than a load's stands (and outside the walks
  of issue 1924) was not looked at.
- While a notice stands, a key or a click in the other schematic window acts on the window the
  notice is for, as with every busy window.
- The load's early return where its own window is alive but cannot be made current again: read
  only; no road of a hand to it was found.
- A load's notice in an EXISTING window (a reload, the way back up) and a timer's notice that
  stands first: not driven.
- The NEW window's own sheet while the notice of its load stands: no bindings yet, so no line
  and no raise there (the issue file's Limit); not repaired, no row.
- In a narrow window the line is cut inside its first words (the issue file's Limit); no row
  reads how much of it is seen.
- The Waveforms window under a notice: its own guard after a refused new window is read, not
  driven. The doors that ask `xschem load_new_window` or `xschem load -gui` were not read again
  one by one for this commit; the engine's arm asks whether the current window changed.
- `P1b` was seen red on the first commit's code built again; among the mutants of the final
  code none was seen to redden it (the refusal's mutant showed `P1`, `P2`, `P3`).

## Join

- `src/save.c`, `load_schematic()`: in the branch `if(has_x)` of `if(alert)` under
  `if( fd == NULL)`: a comment, `int mark;`, `window_walk_begin();`, `mark = xctx->semaphore ?
  0 : window_wait_mark();` before the `my_snprintf` of the notice's text; `window_wait_unmark(mark);`
  and `window_walk_end();` after the call of `alert_`.
- `src/xschem.tcl`: the proc `alert_wait` with its comment directly above `proc alert_`; in
  `alert_`, `tkwait visibility .alert` becomes `alert_wait visibility .alert` and `tkwait window
  .alert` becomes `alert_wait window .alert`.
- `src/xinit.c`: three comment lines above `window_walk_begin()`.
- `tests/run_regression.tcl`: the suite's line after issue 2380's line, in both lists.
- The second commit. `src/save.c`, `load_schematic()`, the same block: `Xschem_ctx *own = xctx;`
  first; `tcl_call("notice_stand", "1", msg, NULL);` before the `update`; `tcleval("notice_stand
  -1");` after the call of `alert_`; after `window_walk_end();` the switch back and the block
  that returns 0 where the load's window is not the current one. `src/xinit.c`,
  `new_schematic()`: one test before the chain of `what`. `src/callback.c`, `callback()`: one
  call before `window_mark_lower(marked);` at the end. `src/xschem.tcl`: four procs directly
  above `proc alert_wait`, two lines in `alert_wait`, the text passed at its two calls in
  `alert_`, one line at the end of `tab_by_hand`. `src/startup_quiz_bank.tcl`: one entry after
  issue 2380's.
- The third commit. `src/xschem.tcl`: in `notice_answer_first` the one line that mapped a tab's
  path to the tab in view becomes a block of a comment and five lines, and the `statusmsg`
  line takes `{*}$to` in place of `-win $win`; in `tab_ctx_cmd`, the arm `open`: one line
  before `xschem new_schematic create {1} $counterpart`, and the line `xschem set netlist_type
  symbol` after it asks the count of windows. Where the join's other side changed `tab_ctx_cmd`
  (issue 2381's suite is not in this copy), keep both and run that suite.
  `src/startup_quiz_bank.tcl`: the `why` of the same entry.
