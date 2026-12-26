# R15-B10j — issue 2385: where a crosshair stands for the pointer, a wire answers no further than a pin does

Records outside the tree: `/home/analog/gbs15/R15/B10/j/` (probes `reh/`, runs `runs/`, the look
`look.md` with two pictures). The longer account: `/home/analog/gbs15/driver/build15_B10j.md`.

## Functions and files changed or added

- `src/findnet.c`: ADDED `view_wire_pick_dist()`, `set_wire_pick_dist()`, `wire_pick_dist2()` (static);
  CHANGED `find_closest_wire()` (the one line that takes its distance); the `#define PIN_REACH_MAX`
  moved up beside them (its text and the statement in `pins_in_pick_radius()` are as they were).
- `src/util.c`, `src/util.h`: `log_action_stash_select_at()` takes one more argument, `wpick`, and
  writes the word ` -wire <d>` after ` -pick <d>` where the two differ.
- `src/select.c`: `select_object()` hands `view_wire_pick_dist()` to it.
- `src/scheduler.c`: the `select_at` branch reads `-wire <d>`, sets it round its one look, hands it on.
- `src/xschem.h`: the two declarations.
- `src/startup_quiz_bank.tcl`: the question `crosshair-wire-one-snap-step` (topic `Crosshair`); in
  `click-line-carries-pick-distance` the line "ends with" became "carries".
- `tests/headless/test_a_wire_answers_within_one_grid_step_2385.tcl` (new), registered in both lists
  of `tests/run_regression.tcl` under the suite of issue 2396.
- `tests/headless/press_lines_2249.tcl` (`pickword`, `nopick`) and
  `tests/headless/test_ctrl_press_line_2249.tcl` (`hasadd`): the readers of a click's line take the
  word ` -wire <d>` with ` -pick <d>`. With their old text rows `B2250-C9`, `B2250-C10`
  (`test_click_line_pick_distance_2250`) and `B2249-R3`, `B2249-R5` (`test_ctrl_press_line_2249`) are
  red on the session-log arm: the line they read gained the word, which is what the change is for.
- Papers: `doc/claude/issues/2385-…md`, `NUMBERING.md` (one line), issue 2305's Open 5 (a pointer),
  `doc/claude/specs/select_at.md`, `doc/new_tcl_commands.md`, `doc/claude/TEST_LESSONS.md` (a section
  after the one of issue 2396).

## What a designer saw, and why

With the crosshair standing for the pointer and the sheet seen from far away, a click on the bar
of a transistor selected the wire on its base, 20 units away, and a click two snap steps beside a
wire on the empty sheet selected that wire. `find_closest_wire()` looked within the pick distance
of the screen (35.8 units in the view the start leaves on the bandgap bench), and a device is
found by the distance to the nearest edge of its box, so the wire's end was the nearer one.
Measured first on the code before, with a real pointer in the user's form: `reh/m1_pk.out`.
Issue 2396 had not changed it: that rule is asked only where a press finds a pin.

## What changed

Where `action_follows_crosshair()` holds, a wire is looked for within the smaller of the
screen's distance and one snap step (`MAJOR(tclgetcadsnap(), PIN_REACH_MAX)`, the pin's bound),
edge included. Elsewhere as before. The click's line carries the wire's distance where it is the
smaller one; `xschem select_at … -wire <d>` reads it; a line with `-pick` alone looks for a wire
within that distance, as before.

## Rows, and how each was seen red

Suite `test_a_wire_answers_within_one_grid_step_2385`: 32 checks without a display (7 `skip:`),
34 on the display (5 `skip:`), 39 with the session log (no `skip:`).

- On the code before (the suite's file on that tree's binary; without a display also on this
  copy's binary before the first `make`): red A1 A2 B2 B3 C3 E1 E3 F1 F2 F3 F5 F6 F7 F8 S1 S3 S4 S5
  U1 R1 L1 L2 L3 L4 (C4 was added later and is red in mutant M1); green the controls P1 P2 A3 A4
  B1 C1 C2 D1 E2 F4 F9 S2 L5 Z1.
- Mutants (each built, run on two arms, taken out again):
  M1 the wire's distance as before: A1 A2 B2 B3 C3 C4 E1 E3 F1 F2 F3 F5 F6 F7 F8 S1 U1 R1 L1 L4;
  M2 the log's word dropped: L1 L2 L3 L4;
  M3 the command does not read `-wire`: S3 S4 L2 L3;
  M4 the bound without asking for the crosshair: C1 C2 E2 F9 L5;
  M5 `-pick` no longer read for a wire: S2;
  M6 a fixed ten units in place of the snap step: E1 E3.
- Row R1 moves a real pointer (XTEST on the private display); F1 reads the dashed outline.

## The count on the bandgap sheet

`reh/w1.tcl` on the code before and after, compared by `reh/an_walk.py` (`reh/an_w1.txt`): of 7128
snap points over the devices 530 change, each from a wire: 184 to the device, 346 to nothing.
The outline is on what the click takes at every place, before and after. A sample of 40 of the
530 with a real pointer (`reh/m3_pd.out`): 40 of 40 as the walk read them.

## The suites that click beside a wire

Worked out by a grep, not by names: every `tests/headless/test_*.tcl` that sets the crosshair
(or sources a helper that does) and asks the pick by a place or sends events: 139 suites
(`runs/fam_list.txt`), each alone on the three arms; and 16 fences outside that list
(`runs/fence_list.txt`). Verdict lines: `runs/fam.<arm>.sum`, `runs/fence.<arm>.sum`.

- No row clicked further than one snap step from a wire it meant to take, and none protects
  a far pick of a wire with the crosshair: no row's place was moved.
- Red with the new binary and their old text, turned: the four rows above that read the END
  of a click's line (`runs/oldhelp.*`). `test_log_ends_as_session_2241` is green with its old
  text and was left as it is.
- Not this change: `test_altf5_ciw` (not registered) fails on the binary of the tree before
  as well; `test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363` takes about four
  minutes, more than `run_suites.sh` gives a suite by default, and is green with
  `SUITE_TIMEOUT=600` on both binaries; `test_wave_markers` is the known stall (issue 1488).
- The per-arm figures and the suites that ask for another arm are in the longer account.

## Decisions that are the designer's (also the issue's Open list)

1. Only a wire has the bound; lines, polygons, arcs and rectangle borders keep the screen's
   distance.
2. A command that is given a place and no distance follows the window's crosshair setting.
3. Exactly one snap step away still answers.
4. The word in the log is `-wire <d>`, written only where it differs from `-pick`.
5. A line of an older log (`-pick` alone) takes what its own session took, the wire included.

## What changed that nobody asked for

- A press and a drag two or three snap steps beside a wire no longer moves the wire.
- `xschem object_at`, `net_name_at`, `flylines at`, `select_same_net`, `select_grow_connected` and
  `select_at` without a distance find a wire from one snap step only while a crosshair stands for
  the pointer; so do the picks written in Tcl that ask them.
- The line of a click gains a word in that setting, in a view where the screen's distance is more
  than one snap step.

## The second commit: a floor for the far views, the readers left, three rows

Records: `/home/analog/gbs15/R15/B10/j/repair/`; account `/home/analog/gbs15/driver/repair15_B10j.md`.

**Seen first, before any change** (a real pointer, six zooms, `repair/out/b1_pk.out` the tree
before, `b1_pd0.out` the first commit): with one snap step alone a wire answered from 3 pixels
either side at 2.5 pixels a snap step, from one pixel at 1.25, and at half a pixel a step from
its own pixel row only; before the first commit from 16.7 pixels in every view.

**Changed.**
- `src/findnet.c`: `view_wire_pick_dist()` is the one place of the rule. With a crosshair that
  stands for the pointer: the smaller of the screen's distance and (the larger of one snap
  step and the screen's distance divided by `WIRE_REACH_MIN_PART`). `wire_pick_dist2()` reads
  it (and hands back `pick_dist2()` itself where the screen's distance is the bound, and
  wherever there is no crosshair: those roads are as they were). The log's word comes from
  the same function through `select_object()`, unchanged.
- The suite: rows N1 to N6 (the far views: the reach read every half unit, the click, the
  outline, the control with no crosshair, a device's bar in two far views, the snap steps
  20 and 40), L6 (the line a given-again line writes), L7 (a click's line under a snap of
  20), L8 (the line of a far view, given again zoomed in and in a fresh xschem). E1 moved to
  views where a third of the screen's distance is under one step; L1 to L5 to a view of 28
  units, where the line ends ` -wire 10` as before.
- The two readers that still anchored at ` -pick <d>` as the last word: `pickword` and
  `nopick` of `tests/headless/test_log_ends_as_session_2241.tcl`, the `regexp` that sets `d`
  in `tests/headless/test_click_line_pick_distance_2250.tcl`.
- The quiz question `crosshair-wire-one-snap-step` (its statement, options, explanation and
  proof), the issue file (the rule, the band table, the Limits), `doc/claude/specs/select_at.md`,
  `doc/new_tcl_commands.md`, `doc/claude/TEST_LESSONS.md`.

**Rows seen red.** On the binary of the first commit: N1 N2 N3 N5 N6 L8. Mutants, each built
and taken out: the log told no wire distance by the command, with a fixed ten units in place
of the snap step: E1 E3 N6 L6 L7; the floor at one half: E1 E3 N1 N2 N3 N5 N6 L1 L4 L7 L8;
the click's line told the distance without the floor: L8.

**The band now** (pixels either side of a wire, the same display; first commit in brackets):
7 (7) at 5 pixels a step, 4 (4) at 3.3, 6 (3) at 2.5, 4 (2) at 1.95, 5 (1) at 1.25, 5 (0)
at 0.5. With no crosshair nothing is changed: that road still hands back `pick_dist2()`.

**The counts again** (the bandgap bench in the view it opens in, a third of the screen's
distance 11.9 units there): over the devices' boxes 518 of 7128 places change (first commit:
530): 184 to the device as before, 334 to nothing (346); the 12 that moved take a slanted wire
from between one step and that third. Over every snap point of the view 1826 of 35224 (1843):
182 to the device, 1644 to nothing (1661). `mos_power_ampli`: 944 of 33221, the same as with
the first commit (68 to a device, 778 to nothing, 98 to a polygon).

**What it costs, written as a Limit and held by row N5**: where a third of the screen's
distance reaches 20 units (a snap step of 2 pixels or less at Tk's scaling 1) a click on a
transistor's bar takes the wire on its base again.

**The pin** was measured and not changed: 3 pixels either side at 2.5 pixels a step, one at
1.25, the same in the tree before and now.

## The third commit: one row, one sentence

Records: `/home/analog/gbs15/R15/B10/j/last/`; account `/home/analog/gbs15/driver/last15_B10j.md`. No change in
`src/`.

- Row `J2385-S6`: the line of a click on the device's bar in a nearer view (`xschem select_at 290
  -300 -pick 28 -wire 10`, the line row L1 reads in the log) given again WITH the crosshair on in
  a view further out (the screen's distance 67, a third of it over the 20 units to the wire's
  end) takes the device; with no word the same place takes the wire there. It runs on the
  three arms. Seen red: a mutant that lays the view's third over a given `-wire <d>` (built,
  the suite on three arms, taken out) turns S6 red on all three and no other row.
- The issue file: the sentence under the band table says what was swept at sixteen zooms and
  three scalings (2 pixels at one zoom where Tk's scaling is 1.0, 4 or more at 96 dots per
  inch); one Limit says the same.
- The look card outside the tree was put right and every hand step of it tried in the
  user's form at two scalings.

## Join

- `tests/run_regression.tcl`: one line in each list, directly after
  `"headless/test_small_device_pick_and_pins_alone_2396"`.
- `src/startup_quiz_bank.tcl`: the new entry stands directly after `small-device-body-click`.
- `doc/claude/issues/NUMBERING.md`: one line directly after the line of 2397.
- `doc/claude/TEST_LESSONS.md`: a section directly before `## 4.`.
- A session log recorded with this change carries ` -wire <d>`; a build without it passes
  over the word and looks for a wire within `-pick`: such a log replays as recorded only in
  a build that has the change (the issue's Limits).
- `log_action_stash_select_at()` has seven arguments now; its two callers are `select_object()`
  and the `select_at` branch. `tests/headless/test_selflog_grep_guard.tcl` counts the name once in
  `src/scheduler.c`: keep it at one.
- `tests/headless/test_pin_at_1724.tcl` row PA7a reads the body of `pins_in_pick_radius()` for
  `PIN_REACH_MAX` and `tclgetcadsnap(`: that statement was left where it is.
