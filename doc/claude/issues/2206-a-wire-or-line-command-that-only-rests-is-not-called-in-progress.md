# 2206 — A wire or line command that only rests, or only waits for its first click, is not called `in-progress` by the command pressed next

**STAMP:** `v1 claim=fixed tree=285294a47 stamped=2026-12-12 fix=taken open=0`

Item U of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `a-wire-or-line-command-that-only-rests-is-called-in-progress-by-every-other-command`,
answered by the user on 2026-12-10 with `quiet` ("No sentence when nothing is begun"). First
written down in issue 0389 (the Descend pick's prompt), then in the card E-X2 of the item of
issue 2115. The receipt is `doc/claude/left_1915_batch/receipts/R12-U-fix.md`; the probes and
their logs are in `/home/analog/gbs15/R13/U/`. Suite:
`tests/headless/test_resting_command_not_in_progress_2206.tcl` (registered, both lists).

## What a user did and saw

Shift-L and two clicks: a piece of line is put down. Escape once: nothing hangs on the
pointer, and the line command stays on for the next line. Then `r`. The status line read

    Rectangle: in-progress line abandoned

and nothing was in progress. Measured on the code before this issue, the same at Shift-P
(`Polygon: in-progress line abandoned`), at Insert symbol (`Insert symbol: in-progress line
abandoned`), at the Arc command, at the key `t`, at a net label, and at the Descend pick
(`Descend: in-progress line abandoned -- click the instance to descend into (ESC to
cancel)`). The same for the wire command left on by the double click that ends a wire
(`Rectangle: in-progress wire abandoned`).

The same sentence came when the command only WAITED for its first click: `w` (or Shift-L, or
the menu's Insert wire, Insert line, Insert snap wire) and no click made, then `r`:
`Rectangle: in-progress wire abandoned`, though nothing was begun. In the user's keys that is
the ordinary state after every `w` and Shift-L. And `u` in that state said `Undo: in-progress
line abandoned` for a line command (for a wire command it said nothing: issue 2007).

## What it does now

A command that only rests goes off for the new command, as before (its next click would
otherwise start a wire or a line under the new command), and nothing is said of it: the
status line keeps what it showed, and the Descend pick's prompt is the plain one,

    Descend: click the instance to descend into (ESC to cancel)

A command that only waits for its first click is the same case and is treated the same (the
user's ruling on the second reading of the item, 2026-12-12; it was Open 1 and Open 2 of this
file): it goes off with no sentence at every one of these commands, the Descend pick's prompt
is the plain one, and `u` there puts the command off, takes no edit back and says nothing of
an in-progress line.

One rule, in the gate every one of these commands comes through (`leave_wire_draw_for()`,
src/scheduler.c, and the `descend_pick` branch beside it): whether anything is begun is asked
before the teardown (`wire_line_only_rests()`: 0 for a wire or a line begun, 1 for a command
that waits or rests). `u` has its own road (`undo_gives_up_wire_or_waiting()`), which names
a line only when one is begun.

A line or a wire that IS begun (its key, one click, the rubber on the pointer) is named as
before: `Rectangle: in-progress line abandoned`, `Insert symbol: in-progress wire
abandoned`, `Descend: in-progress line abandoned -- click the instance to descend into (ESC
to cancel)`, and `Undo: in-progress line abandoned` at `u`. That holds for a wire begun by
its key and a click, a wire with a piece down and still drawing, a snap wire begun, a line
begun, and the stock key set's wire begun under the pointer at the key (rows K and KD).

## Limits

- **`u` with a command that rests** says nothing of the command, and the command stays on,
  as before. **`u` with a command that waits** puts it off and takes no edit back, as
  before; what is new is that a line command is not named there (a wire command never was).
  Nothing then tells the designer that this press took no edit back; the sheet shows it.
- **The wire and the line command against each other** (issue 2115) never spoke of a resting
  or a waiting command and do not now (row K5).
- **A netlist** gives no wire and no line up, begun, waiting or resting (as before; the
  second reader's measure).

## Suite

`tests/headless/test_resting_command_not_in_progress_2206.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows R (the line command resting, against `r`, Shift-P, Insert
symbol, the Arc command, `t`, a net label and the Descend pick), W (the wire command
resting, the same doors), N (the next two clicks draw the rectangle and no line or wire), K
(kept: a line or a wire begun is named), KD (kept at every door: a line, a wire and a snap
wire begun, `u` with a line begun, the stock keys' wire), P (a command that only waits, armed
by its key or from the menu: silent at `r`, Shift-P, Insert symbol, the Descend pick and
`u`; the next two clicks draw the rectangle). Rows T2, J-disk-2 and J-memory-2 of
`tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl` were turned for the waiting
command at `u`. Two older
rows turned with it: N7 of `tests/headless/test_wire_and_line_give_each_other_up_2115.tcl`
and MS9b of `tests/headless/test_cmdmode_descend_0201.tcl` (the row issue 0389 named).
