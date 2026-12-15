# 2296 — Session log: a typed line keeps the commands typed after a door that was given up

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=2`

Item C, part 2, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: two older faults found by part 1's closing read (`/home/analog/gbs15/driver/verify14_C2.md`, F9) and by item F's reader (a close refused while a property form is up), given to this part by the driver. Receipt: `doc/claude/left_1915_batch/receipts/R14-C-fix.md` (`## Part 2`).

## What a user did and saw

Measured on the tree as it stood (suite `test_typed_line_keeps_commands_after_a_door_2296`,
red first). A line of several commands typed in the Command window, one of them a door
that was given up or refused:

- `xschem wire ... ; open_sub_schematic R1 ; xschem wire ...` (no block): the log held the
  door's comment and the selection's two lines; BOTH wires were in no line.
- `xschem load ; xschem wire ... ; xschem wire ...` with the Load form left: the comment alone.
- `xschem wire ... ; xschem load ; xschem wire ...` answered Cancel at `save file?`: the first
  wire and the comment; the second wire in no line.
- With a property form up, `close_schematic_window ; xschem wire ...`: the comment alone.

The commands had run. The log given again ended short of the session, with no stop.

## What it does now

`door_typed_given_up` (called by `door_press_declined`, by `newwin_door_taken_down` and by
`door_stop_log()` in `src/actions.c`) takes the typed line apart at the door as a door that
went on takes it apart: the commands before the door live, the door's comment where the door
stood, and the commands typed after it written each as its own line once the line has run
(`::door_typed_rest`, `ciw_log_outcome`). The log given again ends as the session ended.

Two more places come through it since 2026-12-14 (the cases `t8r` and `t9`, taken
red first):

- `xschem load_new_window` with the Load form left, inside a typed line: the dispatcher's
  `load_new_window` branch wrote the commands before the door and the comment, and the
  command typed after the door was in no line (rows `D9`, `D10`).
- `Already open` answered Cancel at the Load form of a typed `xschem load`: `ask_new_file()`
  (`src/actions.c`) wrote the comment ALONE, so the command typed BEFORE the door was in no
  line either (2 wires in the session, 0 at the replay). It goes through
  `door_cancel_log()` now (rows `D11`, `D12`).

## Limits

- Where the door's place in the line is not certain (the door named twice, inside `if`, a
  proc or a variable) the comment stands alone, as before.
- Where one of the commands typed after the door writes its own line, the others that
  write none are not written (the older rule of the Command window for such a line: the
  Command window writes the commands left only where nothing was written while they ran,
  `ciw_log_outcome`, `src/ciw.tcl`). Measured on 2026-12-14 on both builds: `xschem
  load ; xschem wire ... ; xschem undo` with the form left (a wire drawn and saved before)
  leaves `# declined: xschem load` and `xschem undo` in the log, and at the replay the undo
  takes back the EARLIER wire: 0 wires for the session's 1; `... ; xschem wire ... ; xschem
  save` leaves the save and not the wire: the session's file is 137 bytes, the replay's
  119. Not built here: the cure is in the Command window's own writer, which would have to
  know of each command left whether it wrote for itself, and that is another mechanism
  than the door's. Open 2.
- The close refused with a form up is driven with the form stood in for (the close's own
  test of the form is the product's).

## Open (the user's to decide)

1. CONFIRM. Issue 2232's rule "nothing of the line is live from the door onward" is replaced
   by this one at every door that writes its comment through these three places.
2. OPEN. A typed line whose commands after a door given up are mixed (one writes its own
   line, another writes none): the ones that write none are in no line (the Limit above,
   with its two measurements). Options: `leave` (as it is; such a line is rare); `each`
   (the Command window writes every command left that wrote nothing for itself, in the
   line's order; it changes the Command window's writer for every typed line of several
   commands, and needs its own suite).

## Tests

`tests/headless/test_typed_line_keeps_commands_after_a_door_2296.tcl` (display arm only):
rows `R2296-D1` to `D12`, `Z`.
