# 2241 — Ctrl + right button and Shift + right button write the line of what they did into the session log

**STAMP:** `v1 claim=fixed tree=285294a47 stamped=2026-12-12 fix=taken open=0`

Item RD of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(finding F4 of the second reading of item RB, an older fault; built under the user's
delegation of 10 and 11 December 2026, the decision is on the user's page). Receipt:
`doc/claude/left_1915_batch/receipts/R12-RD-fix.md`; probes and their logs:
`/home/analog/gbs15/R13/RD/`. Suite: `tests/headless/test_log_ends_as_session_2241.tcl`
(registered, both lists; rows R and X3; they read the session log and run with `--logdir`).

## What a user did and saw

V1 clicked, then Shift + right button on the wire above R1 (Tools > `Select all connected
wires/labels/pins` names this button as its shortcut; Ctrl + right button is `Select conn.
wires, stop at junctions`). The press ADDS the object under the pointer to the selection and
then takes the nets connected to everything selected: seven objects were selected (V1, three
labels, three wires). The session log gained

    xschem select_at 0 0
    xschem select_at 200 -60

and Tools > `Replay action log...` on those lines ended with the one wire selected: the
second line is the plain click's, which REPLACES the selection, and nothing was written for
the nets. With the Delete key after it the session deleted V1, three labels and three wires;
the replay deleted one wire.

## What it does now

The press writes what it did (`handle_button_press()`, `src/callback.c`): the click's line
with the word `add`, and the command of the menu entry for the nets.

    xschem select_at 0 0
    xschem select_at 200 -60 add
    xschem connected_nets            (Ctrl + right button: xschem connected_nets 1)

The log's lines given again end with the session's selection, and a Delete after them deletes
what the session deleted (rows R1 to R4).

## Limits

- The chord on the empty sheet takes nothing and writes no line, as before (row R5).
- A log written before this issue holds the plain click's line and is run as it was: one
  object selected.
- `xschem connected_nets 1` trims the wires first, in a replay as at the press (the command
  and the button are one function, `select_connected_nets()`).
- The Command window's pane shows one line more for each such press.

## Open (the user's to decide)

Nothing.
