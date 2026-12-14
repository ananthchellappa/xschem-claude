# 2266 — An emptied count under `All Selected` says one sentence

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-13 fix=taken open=2`

Item F, part 1, of the third batch of the twelfth round of `doc/claude/left_1915_batch/`:
the card `edit-properties-an-empty-word-as-the-count-under-all-selected-takes-the-count-off-every-device-with-no-word`,
option `say` (the card's recommendation, taken under the user's words of 10 December 2026),
within the driver's ruling 4 on the batch's plan: THE SENTENCE ONLY; what is written into
the devices is exactly as it was. First written down as card T-9 of issue 2201's item.
After the second reading (`verify14_F1.md`) the driver's rulings R4 and R1 of 13 December
2026: the sentence for EVERY field left empty (no list of count attributes decides it),
and at `Apply` also in the form's own line. After the closing read (`verify14_F2.md`) the
driver's ruling L2 of 14 December 2026: also at a press that corrects a number.
Receipt: `doc/claude/left_1915_batch/receipts/R14-F-fix.md`; probes and logs in
`/home/analog/gbs15/R14/F/`. This file describes the last state.

## What a user did and saw

Six sky130 resistors selected, whose series counts (`ns`) were 2, 3, 5000, 7, 1000 and none
of its own; key `q`; `Apply to` set to `All Selected`; the `ns` field emptied; `OK`. The
count was taken off every one of them (none then has a count of its own, and the symbol's
own, `ns=1`, holds), the form closed, and nothing was said.

Why: an emptied field takes its attribute off the device, and `All Selected` makes that
write on every selected device of the shown cell. That is the rule for every field; for a
count it changes how many devices the netlist holds, on devices nobody looked at.

## What it does now

The write is as it was. After it one sentence says what it did, whole in the Command
window and its short form in the status line of the schematic window. For the six
resistors:

    Edit properties: ns was left empty with `Apply to` on `All Selected`, so ns was taken off 5 devices (RA, RB, RC and 2 more). Undo (u) puts it back.
    ns taken off 5 devices: the field was empty and `Apply to` is on `All Selected` (u undoes it)

The number is the count of devices that HAD the attribute and lost it (the sixth had no
`ns` of its own); the first three are named. Followed as it reads: one `u` gives all five
their counts back (row F1; the redo takes them off again).

**Every field left empty says it, not the counts alone**: `mult` (the tree's own block has
it on every resistor), `nf`, `m`, any attribute: the sentence names the field. Several
fields left empty in one press are named in ONE sentence (the first three, then how many
more), with the devices that lost any of them:

    Edit properties: mult and ns were left empty with `Apply to` on `All Selected`, so they were taken off 3 devices (RA, RB, RC). Undo (u) puts them back.
    mult and ns taken off 3 devices: the fields were empty and `Apply to` is on `All Selected` (u undoes it)

It is said at `OK` and at `Apply`, which make the same write, and under `All (same
symbol)`, which makes it on every device of the symbol on the sheet (the sentence then
names that setting). It is said only where a device OTHER than the one the form shows
lost an attribute: not under `Only Current`, not with the shown device alone selected, not
when the others had no such attribute of their own; a field only the shown device had is
not named.

**Where it is said.** At `Apply` the form stays up: the short sentence also stands in the
form's own line (the line under its fields). At `OK` the form is gone: the status line and
the Command window are all there is. (An `OK` that issue 2226 keeps up, because a device
of another cell was left unwritten, shows both short sentences in the form's line, issue
2226's first.)

**A press that also corrects a number** (issue 2167: an `Apply`, or the `OK` that issue
2167 keeps up): the form's line holds the corrections' lines as before (the first two, and
`and <n> more: see the Command window` where there are more), and this issue's short
sentence as a line of its own under them (rows M4 and M5: three resistors, `mult` and
`ns` emptied and `L` typed below its minimum; four lines, the form's buttons in view). The
status line then reads issue 2167's short form, and the Command window has both.

Where it is: `slickprop::count_emptied` (asked by `slickprop::do_apply` before the write:
the attributes the shown device had and the edit leaves empty, and the devices of the
engine's own target list that have one of them), `slickprop::count_emptied_say` (after
it), `slickprop::press_line` (the form's line) and, for a press that corrects a number,
`slickprop::after_apply` in `src/property_form.tcl`.

## Limits

- **Only the form says it.** The typed `xschem apply_properties selected ...` with the
  attribute taken out writes the same and says nothing, as before (row Z1); so does a
  replay of the session log's line.
- **Where the sentence is seen, measured.** The second reader measured the user's layout
  (the saved main window is 1307x1040) without raising the Command window: at 1366x768 and
  at 1920x1080 the status line is under the screen's edge and the Command window lies
  wholly under the main window; at 2560x1440 the status line is in view. So at `OK` on
  the two smaller screens NO place in view has the sentence: the form is gone, and
  nothing raises the Command window. At `Apply` the form's own line has it. Rehearsed on
  13 December 2026 in a copy of the user's settings, the Command window never raised
  (`/home/analog/gbs15/R14/F/look/out/c1.txt`, `c2.txt`; three resistors of a copy of the
  block, `mult` emptied, a real click on `Apply`): the form's own line read the short
  sentence and was in view at root y 642 of 768 and at y 954 of 1080; `Cancel` and one `u`
  gave the three their `mult` back.
- When a number the limits corrected is said in the same press (issue 2167), the status
  line reads that issue's short form, not this one; this sentence is then in the form's
  own line (under the corrections' lines) and in the Command window. What issue 2226 says
  of devices left unwritten is not added to the form's line at such a press, as before.
- When the same press also left devices of another cell unwritten (issue 2226), both
  sentences are in the Command window, each once; the status line holds this one, and
  the form, which stays up as issue 2226 has it, shows both in its line (row F9).
- The target list is asked of the engine once per press that leaves a field empty
  (`xschem highlight_scope`), which draws the outline of those devices again.
- The two questions the user kept by name are untouched: a count corrected when the field
  loses focus, and what the form's check there reads.

## Open

1. Whether an emptied field under `All Selected` should be written at all (the card: "I
   would have nothing written") was ruled by the driver on 12 December 2026 as: the
   sentence only. The user can overrule: `write` (as built) or `nothing` (the form stays
   and says why).
2. At `OK` on a screen where the status line is under the edge the sentence is in no
   place in view (Limits). Options: `stay` (the form stays up with the sentence, as issue
   2226's `OK` does, and the next `OK` closes); `raise` the Command window; `leave`
   (built). It stands beside issue 2154, Open 1.
