# 2249 — The session log writes a press with Ctrl held as what it did: the drag takes the object beside the selection, the click lets it go again

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=0`

Item B, part 1, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `session-log-ctrl-with-a-drag-and-ctrl-with-a-click-are-written-as-the-plain-clicks-line`
(O16; first written down as finding F2 of the second reading of the second batch's item RD),
answered by its recommendation under the user's words of 10 December 2026 ("The press with Ctrl
writes the line of what it did"). Receipt: `doc/claude/left_1915_batch/receipts/R14-B-fix.md`.
Suite: `tests/headless/test_ctrl_press_line_2249.tcl` (registered, both lists; rows P, L, X and R
read the session log and run with `--logdir`).

## What a user did and saw

Two gestures with Ctrl held, on every build before this one, with and without the crosshair:

- **R1 clicked, then V1 (not selected) dragged with Ctrl held.** The press takes V1 beside R1
  and the drag moves both. The session log held

      xschem select_at 199.7850376 -0.1871528745
      xschem select_at 0.1825485279 -0.1871528745
      xschem move_objects -100 0

  and Tools > `Replay action log...` on those lines moved V1 alone: the second line is a plain
  click's, which lets R1 go. A Delete after it deleted V1 in the replay, R1 and V1 in the
  session.
- **R1 clicked, then a click on V1 with Ctrl held and no drag.** The session ends with nothing
  selected (Ctrl and a click is the launcher's gesture: it leaves the one object under the
  pointer selected, runs its launcher if it has one, and takes the object off the selection
  again). The log held the click's `xschem select_at` twice and nothing for the object let go:
  the replay ended with V1 selected, and a Delete after it deleted V1 where the session
  deleted nothing.

## What it does now

**A press with Ctrl held, with something selected at the press, writes the word `add`**: it
lets nothing go, and the line says so. The same rule holds for a press with Shift held.

    xschem select_at 199.7850376 -0.1871528745 -pick 9.034039955
    xschem select_at 0.1825485279 -0.1871528745 add -pick 9.034039955
    xschem move_objects -100 0

(the word `-pick` and its distance are issue 2250's: every click's line ends with them.)

Given again, R1 and V1 both move and both stay selected; the Delete key, `u`, the redo and the
key `m` with a click then act on the same two devices as in the session (rows P1, P2; with the
crosshair standing for the pointer the places are the snap points, `xschem select_at 200 0`,
`xschem select_at 0 0 add`, each with the distance behind it, then `xschem move_objects -100 0`:
row X1).

**With NOTHING selected at the press the line is the plain one, for Ctrl and for Shift alike**
(an object or a pin selected counts as something). The press takes the one object, and the
plain line does the same in a replay, whatever the replay still holds: after a gesture that
let the selection go, the word made the replay keep what the session had let go, and the drag
and the Delete key that followed took it too (rows R1 to R7; P4, P6, L1 and L3 read a first
line without the word). A press with Shift held always wrote the word; it follows the same
rule now, and a Shift press with something selected writes what it wrote (row R5).

**A click with Ctrl held that ends with nothing selected writes the line of the object it let
go**, the command a script has for it and the line every click that takes one object off the
selection writes since issue 2225:

    xschem select_at 199.7850376 -0.1871528745 -pick 9.034039955
    xschem select_at 0.1825485279 -0.1871528745 add -pick 9.034039955
    xschem select_at 0.1825485279 -0.1871528745 -pick 9.034039955
    xschem select instance 0 clear

The second line is the press (V1 beside R1), the third the click itself (V1 in place of the
selection), the fourth V1 taken off again. Given again, nothing is selected, and the Delete key
deletes nothing (rows P3 to P5, X2). The fourth line is written by the two places of the
release that run the launcher (`launcher_logged()`, src/callback.c), after the launcher ran, and
only when the one object it had is no longer selected and nothing else is.

These lines are the lines of the user's own press and click and are shown in the Command
window's pane, as before (issue 2278: only a deselect xschem made for another command goes to
the file alone).

Nothing of what the press and the click DO is changed: which objects a Ctrl press takes, what a
Ctrl click leaves selected, when a launcher runs (rows K1 to K3 hold the three as they are on
every arm).

## Limits

- **The fourth line names its object by kind and number** (`instance 0`, `wire 3`), as the
  lines of the Alt click and of the deselect mode do (issue 2225, Limits): given again on a
  sheet whose objects stand in another order it takes another object off the selection, or
  none.
- **A launcher's own command is not in the log.** Ctrl and a click on an object that has a
  `tclcommand`, a `url` or a `program` runs it in the session (row L1: the command ran once);
  the log holds the three lines of the click and nothing of the command, unless the command
  writes its own line. A replay does not run it. Older; not changed.
- **A Ctrl click on one of several selected objects ends with nothing selected** (row K3, row
  P5). The log says what that click did, and the replay ends as the session. Whether the
  click should do that is the card `a-ctrl-click-on-one-of-several-selected-objects-leaves-
  nothing-selected` (looked into separately); nothing of it is decided here.
- **In the profile without the Cadence keys a Ctrl click on a second object leaves both
  selected** (no launcher runs with two objects selected): the press's `add` is the only new
  word, and the replay ends with both selected (row L2).
- **In the profile without the Cadence keys a DRAG begun on an object with Ctrl held is a
  selection rectangle** (a drag is one there, whatever it begins on; the same on a read-only
  sheet in the Cadence profile, where no object is dragged). The press takes the object beside
  the selection and writes its line with `add`; the rectangle then lets everything go and
  takes what it holds, and writes its own line (issue 2251: `xschem select_inside ...
  replace ...`). R1 clicked, then a drag begun on V1 with Ctrl held: the session ends with V1
  alone, and so does the replay (row L4; rows F of the suite of issue 2251, three profiles).
- **The right button's chords with Ctrl or Shift held** (an object and the nets connected to
  it, issue 2241) write `add` at every press, as they did: not changed here. Every gesture
  that lets the selection go has its own line since issue 2251, so the word is right there.
- **A press with Ctrl held on a pin, on the end of a wire or on the empty sheet** is as it was
  (issue 2242: the press that begins a wire writes `xschem unselect_all` when it let something
  go; a press on the empty sheet with Ctrl held lets nothing go and writes nothing).
- **A log written before this issue** has the plain line for a Ctrl press and replays as it
  did: the selection is let go at that line. A log written between (the word on a press that
  met nothing selected) replays as it did too: the word adds to whatever the replay holds
  (row R7).

## Open (the user's to decide)

Nothing is left open here. The line of the object a Ctrl click lets go is a line of the
user's own click: by the user's answer on the question issue 1620 left open (issue 2278) it
is shown as before.

## Suite

`tests/headless/test_ctrl_press_line_2249.tcl`, registered in both lists of
`tests/run_regression.tcl`; the helper `tests/headless/press_lines_2249.tcl` (shared with the
suite of issue 2250) starts the fresh xschem. Rows K (every arm: what the gestures do), P (the
lines, and the log given again in this xschem and in a fresh one, with the Delete key, `u`, the
redo and `m` after it; P8 and P9: a wire), L (a launcher with a command; the other profile;
L4: there a drag begun on an object is a rectangle, with its own line), X (the crosshair
standing for the pointer), R (the word only where something was selected at the press: seven
cases after a gesture that let the selection go, eight controls, Shift, a pin, an older log).
