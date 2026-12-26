# R15-B9a-fix: a click on a small device's body picks the device; a move with only pins picked says so (issue 2396)

The batch of 25 December 2026, item a, one builder, copy `/home/analog/g15na` (a linked worktree at
`892621fea`), BEFORE `/home/analog/g15lk` (the same commit, built, started only), records
`/home/analog/gbs15/R15/B9/a/`: built on the AWS host; the mutants, the rows written after them
and the last runs on the user's PC (`pc/` there). Verdict: **done**; three things are measured,
stand in the issue's Limits and are left for a decision (its Open 1 to 3).

Functions ADDED: `pin_yields_to_body()`, `pin_gives_way_to()` (`src/findnet.c`);
`press_takes_body()` (`src/callback.c`); `sel_pins_alone()`, `pins_alone_block()`,
`sel_pin_on_through_wire()` (`src/move.c`). Functions CHANGED: `hover_press_pin()`,
`unselect_at_mouse_pos()`, `deselect_mode_click()`, `handle_button_press()`, the doors of the
move and the copy in `handle_key_press()` and `context_menu_action()` (`src/callback.c`); `move_objects()`,
`copy_objects()`, `fluid_move_said()` (`src/move.c`); `perform_action()` and the `move_objects`
and `copy_objects` arms of the command (`src/scheduler.c`). Two lines of declarations in
`src/xschem.h`. No Tcl file but the question bank.

## What was seen, and why

On the tree's `test_bus_tap.sch`, the Cadence key file sourced, the real pointer and keys on a
private display of 1366x768 (`reh/m1_lk.out`, `reh/m2_lk_1366.out` in the records):

1. A click on the middle of a tap's line took a PIN at 4.6, 16.4, 34 and 58.7 pixels a snap
   step. At the first two every place of the tap's square took a pin. Why: a press asks
   `find_closest_pin()` before `find_closest_obj()`; `pins_in_pick_radius()` lets a pin answer up
   to one snap step from itself; `action_pos()` puts the press at the snap point while the
   crosshair stands for the pointer. A tap is one line from pin to pin, one snap step each way.
2. With that pin picked, every door of a move, a copy, a turn and a flip ran its course: the
   sheet marked changed, a line in the session log (`xschem move_objects 0 -10 kissing stretch`,
   `xschem copy_objects 0 -10`, `xschem rotate 390 -400`, `xschem flip_in_place` …), the sheet as
   loaded, nothing said. Why: `rebuild_selected_array()` counts a pin's mark, so no door saw an
   empty selection, and `move_objects()` moved nothing of it.
3. The refusal of the tap moved onto its bus by the key `m` ended with `… or move it without its
   wires (Edit > Move objects: the wires stay where they are)`. That move is made on a tap, with
   the tap's two pins on other nets than before and nothing said (row `A2396-S2` holds what it
   does).

## What changed

- **The click.** `pin_yields_to_body()`: a found pin gives way to its own device when the pointer
  itself is on the instance's box and outside the pin's square, nearer the middle of the body's
  rectangle (lines, boxes that are not pins, polygons, arcs) than the pin's point, and every
  point of a lattice over that rectangle is within `max(snap, PIN_REACH_MAX)` of a pin of the
  instance. `pin_gives_way_to()` asks it for the found pin's own device, and then, where the
  pointer is not on that device's drawn box, for every device with a pin on the same point (a
  probe on another device's pin: the place names the pin of the device that is first on the
  sheet). Asked in `hover_press_pin()` (so the dashed outline says it before the press), in the
  plain and the Shift press of `handle_button_press()` through `press_takes_body()`, in
  `unselect_at_mouse_pos()` (the click of the deselect mode and Alt with a click: the device
  is named to `select_object()`, where the place alone named the wire on its pin) and in
  `deselect_mode_click()`. A press that takes the body begins no wire from the pin, lets the
  selection go as a press on a pin does, and writes `xschem select instance <n>`.
- **Pins alone.** `sel_pins_alone()` is true where something is selected and all of it is pins.
  `pins_alone_block()` says the sentence (status line always; Command window, or the standard
  error without one), takes down a move or copy that waits for its click, and answers 1. It is
  asked before `leave_draw_for_move()` at every key and context-menu door, at the top of
  `move_objects()` and `copy_objects()` for START, END, ROTATE and FLIP outside a move in hand,
  in the two command arms where no distance is given, and in `perform_action()` for the six
  turn and flip verbs.
- **The sentence.** `fluid_move_said()` leaves `move it without its wires` out of the endings of
  the two net refusals where `sel_pin_on_through_wire()` finds a pin of a picked device inside a
  wire, or on the meeting of two wire ends that leave it in opposite directions. Not where all
  that was picked is net labels. The slanted pair's sentence is untouched.

## The choice, and the one not built

Built: the rule above, which gives way only at a pin that was found, so it never takes a click
from a wire or from another device. Not built: "a pointer over a small device's middle picks it
whatever the snap point holds". Its extra over the built rule is one case: zoomed in, a click in
the tap's square on the side of the corner that lies on the bus takes the tap instead of the bus.
Its cost: that is a device going before a wire at one place, issue 2305's Open 5, which is the
user's question; and it changes a click that takes a wire today. Row `A2396-C-limit` holds what
the built rule does there.

## The family

The symbols of the tree's libraries were scanned for a drawn body wholly within ten units of a
pin (`scan_small.py`, `scan_small.out` in the records): `bus_tap`, `noconn`, `ngspice_probe`.
Net labels have no drawn body. The doors of pins alone were measured one by one on BEFORE
(`reh/m2_lk_1366.out`: each marks the sheet changed and writes its line) and are all cured; a
held drag from a picked pin begins a wire, by design, and is left.

## Rows, and how each was seen red

Suite `tests/headless/test_small_device_pick_and_pins_alone_2396.tcl`, rows `A2396-…`. Seen red:
the suite as it is committed, started with the binary of the landed tree on the three arms
(`pc/landed2.nogui.out`, `pc/landed2.display.out`, `pc/landed2.logdir.out`); a row that is green
there is a control, and the mutants below say which of them a change of the cure turns red.

| rows | what they hold | red on the landed binary |
|---|---|---|
| `P1` | the fixture is the tap of the example | no (a fixture row) |
| `C-x<0,1>-<px>-…` | on the body: the tap; at the pins and outside: the pin, as before; both forms, four views | the body rows red (a pin), the pin rows green |
| `C-limit` | zoomed in, the corner on the bus takes the bus | no (unchanged, by design) |
| `C-limit-out` | zoomed out, the same click takes the tap | red (a pin) |
| `K-…-nc`, `K-…-probe` | the no-connect mark and the probe | red |
| `K-…-on-pin` | a probe on a resistor's pin: clear of the resistor, the probe; over it, the resistor's pin as before | red (the first half: the resistor's pin) |
| `K-…-ctl`, `K-…-res` | controls: a box with a far corner, a resistor's lead | green once the control's place was right (see the slips) |
| `H1` | the dashed outline before the press | red |
| `G1`, `G2`, `G4` | press and drag moves the tap; Shift adds it; a read-only window | red |
| `G3` | the deselect mode, the tap's pin selected: a click on the body leaves the pin | red (the pin was taken off) |
| `G5` | the tap selected: the deselect mode's click and Alt with a click on its body take it off | red (nothing happened) |
| `D1` … (one a door), `D-said`, `D-log`, `D-sheet` | every door of pins alone: the keys, the Edit menu's lines, the typed lines with a distance, the right button and the context menu's Move and Duplicate (the menu is answered by a stand-in, and the row holds that it was asked once) | every door red (a move or a copy taken up, the sheet marked changed); `D-said` on the display arms, `D-log` with the session log |
| `D-err` | no window: the standard error is told once at each door, whole (read through `xschem log <file>`) | red (nothing is said) |
| `D-c1`, `D-c2`, `D-c3` | controls: pin and device together, nothing selected, Delete | green |
| `D-c4`, `D-c5` | controls: a move, a copy under way is put down by its click also where a script's lines left only a pin selected | green; mutants M4, M7 |
| `X-…-tap` | a locked tap: a click on its body selects neither the tap nor a pin of it; it is the click on the wire's end under it | green; mutant M6 |
| `X-…-on-pin` | a locked probe on a resistor's pin, clear of the resistor: a click on its body takes the resistor's pin | green; mutant M5 |
| `X-pin` | a locked tap with only its pin selected (by a command's line), the key `m`: nothing taken up, the sentence; the wire on the pin is then selected by a click and moved | red (a move taken up) |
| `S1-cut0`, `S1-cut1` | the sentence on a tap, the bus one wire or two | red on the display arm; without a display no sentence is made and the row reads the sheet only |
| `S2` | what the left-out cure does on a tap | green (it records the reason) |
| `S3` | control: at a wire's end the sentence names the cure as before | green |
| `L1`, `L2` | the session log's lines of the click | red with the session log (the landed tree writes the line of a pin for that click) |
| `E1` | no autosave file beside the suite's sheets | green |

**Mutants.** Each is one line of the cure taken out in the copy, built, the suite run on the three
arms, and taken back (`pc/mut.py`, `pc/fM<n>.*.out`); the rows are the same on the three arms but
for `H1`, which needs a display.

| mutant | what is taken out | rows that go red |
|---|---|---|
| M1 | `pin_yields_to_body()`: "nearer the middle of the body than the pin" | every `C-…-beside_the_pin_…`, `G1`, `G3`, `G4`, `H1` |
| M2 | `pin_yields_to_body()`: the lattice test (every place of the body within a pin's reach) | every `K-…-ctl` |
| M3 | `pin_gives_way_to()`: "the pointer is not on the found pin's own device" | every `K-…-on-pin` (its second half: the probe that lies over the resistor) |
| M4 | `move_objects()`: "no move is under way" in the guard | `D-c4`. Nothing else, and nothing in the suites of issues 2259 and 2285: no road of a hand reaches it |
| M5 | `pin_gives_way_to()`: a locked device is passed over | every `X-…-on-pin` |
| M6 | `pins_in_pick_radius()` (the walk as landed, not this issue's code): a locked device is passed over | every `X-…-tap` |
| M7 | `copy_objects()`: "no copy is under way" in the guard | `D-c5` |

The line `if(pins_alone_block()) break;` of the context menu's two entries has no mutant of its
own: `move_objects()` and `copy_objects()` ask again behind it, so the rows `D26` and `D27` stay
green with it taken out; they are red on the landed binary.

**A row of another suite turned, with its reason.**
`tests/headless/test_through_wire_stays_and_far_label_stays_2394.tcl`, row `C2394-B2`: it held
that the refusal of a tap's move that is NOT the slanted pair names the move without its wires
(third element `[expr {!$slant}]`). That is the sentence this issue changes on a tap, so the
element is `0` now and the row's words say so. Nothing else of that suite is changed; its row
`C2394-B2s` (the slanted pair's own sentence) is as it was.

## What ran, with the verdict lines

All in the copy, each start through the guard and the copy's lock, on a private display.

- My suite as it is committed, on the last build (`pc/six.*.out`): `--nogui` `RESULT: ALL PASS (116
  checks)`, display `RESULT: ALL PASS (118 checks)`, `--logdir` `RESULT: ALL PASS (121 checks)`. Its
  `skip:` lines are rows that need a display, the session log or no window, and each says on
  which arm it runs.
- After it on each of the three arms, one suite after another (`pc/six.SUMMARY`): the suites of
  issues 2394, 2162, 2360, 2305 and 2352, `test_startup_quiz`, `test_issue_stamp`,
  `test_registered_banner_1626`: all PASS. My suite once more behind two other suites in one
  test home, with a display and the session log (`pc/used_home.out`): PASS.
- **The differential click probe** (`diff/` in the records): every sheet of the batch's kept list
  (the tree's example sheets and the PDK's test sheets), the Cadence key file, three forms (pin selection on with the crosshair;
  pin selection off; pin selection on without the crosshair), two views, up to sixty devices a
  sheet and every device of the small kinds, the same clicks in both trees. Every difference is
  pin to device, on a `bus_tap` or an `ngspice_probe`; on any other device: none; with pin
  selection off: none; no sheet marked changed by a click (`diff/dcmp_all3.txt`). Probes that
  stand on another device's pin were the ones the first build left with that device's pin
  (`diff/dcmp_all.txt`); the rule for pins on one point is from that reading.
- **By hand**, the real pointer and keys from the user's start line, 1366x768 and 1920x1080
  (`reh/m2_na_1366.out`, `reh/m2_na_1920.out`): the click on the tap's middle picks the tap at
  the four zooms; `m` and one step onto the bus is refused with the sentence above, one step
  the other way is made and one Undo brings the sheet back; every door of pins alone says the
  sentence, leaves the title without its mark and the log without a line.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`: no
  duplicate, no stray entry.
- The wider family (the registered suites that name pin selection, the press, the move's doors
  and the fences of the lists, the log and the test home) on three arms, at the commit of the
  code before the rows of the context menu, the standard error, the locked devices and the
  controls `D-c4`, `D-c5` were written: in the builder's report, with its `SUMMARY`.

## Tip of the day

`small-device-body-click` in `src/startup_quiz_bank.tcl`, topic `Pin selection`.

## What changed that nobody asked for

- A press on a small device's body and a drag moves the device, where it began a wire from the
  pin: it follows from the press taking the device.
- The click of the deselect mode and Alt with a click on the body of a selected small device
  take the device off the selection, where nothing happened: the same press, read the same way.
- `sel_pin_on_through_wire()` asks about ANY picked device, not only a tap: a resistor with a pin
  on a rail hears the shorter ending too.
- A typed `xschem move_objects` or `xschem copy_objects` with only pins selected returns without
  an error after the sentence.

## Not driven

- The sentence with the Command window closed (it then goes where that window's lines go).
- `noconn` in the differential probe: its box's middle lies on its pin's square, so the probe's
  places showed no difference there; the suite's rows `K-…-nc` click beside its stub.

## Join

- `tests/run_regression.tcl`: one line in each list, after the line of the suite of issue 2394.
- `doc/claude/issues/NUMBERING.md`: one line after the line of 2395; the pointer is untouched.
- `doc/claude/TEST_LESSONS.md`: one new part at the end of section 3.
- `tests/headless/test_through_wire_stays_and_far_label_stays_2394.tcl`: one row (above); a
  join with another change of that suite keeps both.
- `src/move.c`, `src/callback.c`: the comment above `fluid_move_said()` grew at its end; the
  doors got one line each above `leave_draw_for_move()`.
