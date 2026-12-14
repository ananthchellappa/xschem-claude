# 2281 — `Yes` at `Apply your changes to <name> before switching?` writes into the device the question names

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-14 fix=taken open=0`

Item F, part 2, of the third batch of the twelfth round of `doc/claude/left_1915_batch/`.
The question was kept by the user by name (the card
`yes-at-apply-before-switching-writes-the-device-clicked`, issue 2226's Open 1) and answered
by them on the live page on 12 December 2026. The option they took, word for word: "Yes
writes into the device the question names (RA)." It answers this box only: issue 2166's
Open 2 in general (whether a form writes only into what was selected when it opened) stays
open. Receipt: `doc/claude/left_1915_batch/receipts/R14-F-fix.md`, `## Part 2` and `## Repair
pass (part 2)`; probes and logs in `/home/analog/gbs15/R14/F/p2/`. This file describes the
last state, the repair pass of 14 December 2026 included (the driver's rulings X1 to X7 on
the second reading, `/home/analog/gbs15/R14/rulings14_F4.md`): one sentence where that `Yes`
leaves devices as they were, and a box that says what its `Yes` will write where that is
more than one device.

## What a user did and saw

Edit Properties up on RA, `Apply to` on `All Selected`. A press on the empty sheet, a value
typed, a press on another device RD. The box asked `Apply your changes to RA before
switching?`. `Yes` wrote the value into RD, the device just pressed, and not into RA; the
form went to RD; nothing was said.

Why: under `All Selected` the write goes to the selected devices of the shown cell AS THEY
ARE SELECTED AT THE WRITE (`scope_targets()`, `src/editprop.c`), and the press that raised
the question had already changed the selection: RD alone was selected, so RD was written.
With RA, RB and RC selected and a press on RD it was the same (RD alone was written); with a
Shift-press that added RD all four were written, RD included; with a press on a device of
another cell, or on the empty sheet, nothing could be written (issue 2226 said so in one
sentence).

## What it does now

Asked because the selection changed (a press on a device, a Shift-press, a press on the
empty sheet), with `Apply to` on `All Selected`, `Yes` writes the device the question names
and no other, as it always did under `Only Current`. Then the form goes over as before: to
the device pressed; after a press on the empty sheet nothing is selected and the form keeps
its device, whose fields now show the written value as the device's own.

In the user's case RA has the value, RD has what it had, and the form shows RD. One `u`
gives RA back.

**The sentence for what that `Yes` left as it was.** Where other devices of the shown
device's cell were selected with it when the edit was typed (the form's own list, as it took
the selection), an `OK` would have written them too and this `Yes` does not. One sentence
then names the written device and says how many were left as they were, in the Command
window (`Edit properties: the changes were written to RA alone, the device the question
named: 2 other devices that were selected were left as they were.`) and in the form's line
(`Written to RA alone, the device the question named: 2 other devices that were selected
were left as they were`; for one, `1 other device that was selected was left as it was`).
Where no other device of that cell was selected (the user's case: the sheet was pressed
first; a device alone; a device and one of another cell) nothing is said. Counted by
`slickprop::held_besides` before the write, said by `slickprop::alone_say`.

**The box says what its `Yes` will write** (`slickprop::switch_question`). Where the `Yes`
writes one device the box names it: `Apply your changes to <name> before switching?`, where
`<name>` is the device the form shows (`slickprop::disp_name`); for a device with no name
`Apply your changes to this instance before switching?`. Where that one device is NOT the
shown one (Prev or Next under `All Selected`, after the selection was changed behind the
form with no press) the box names the device that will be written. Where it writes MORE than one (asked
at Prev or Next under `All Selected`; at every door under `All (same symbol)`) the box said
one name and the `Yes` wrote the others too; there it now says how many devices and by which
setting, with the same three buttons:

- `Apply your changes to 3 selected devices (Apply to: All Selected) before switching?`
- `Apply your changes to all 5 devices of this symbol (Apply to: All (same symbol)) before switching?`

The write itself is where `Apply to` says, as at `OK`; the count is the engine's own at the
moment of the box (`xschem highlight_scope`: the devices an `OK` writes, which the white
outline shows), so a device selected behind the form by a typed command is counted, and a
selected device of another cell is not. The number is the count when the box comes up: a
selection changed by a script while the box waits is not in it, and the `Yes` then writes
the selection as it is at the `Yes` (no hand reaches this: the box holds the pointer and
the keyboard).

Every state the box is asked in has a row
(`tests/headless/test_yes_writes_named_device_2281.tcl`), RA being the device the form shows:

| asked after | `Apply to` | selected before | the box | `Yes` wrote before | `Yes` writes now | said after |
|---|---|---|---|---|---|---|
| a press on RD (the empty sheet pressed first) | All Selected | nothing | names RA | RD | RA | nothing |
| a press on RD | All Selected | RA, RB, RC | names RA | RD | RA | 2 others left |
| a press on RB | All Selected | RA, RB, RC | names RA | RB | RA | 2 others left |
| a Shift-press on RD | All Selected | RA, RB, RC | names RA | RA, RB, RC, RD | RA | 2 others left |
| a rectangle over RB and RC | All Selected | RA, RB, RC | names RA | RB, RC | RA | 2 others left |
| a press on a capacitor | All Selected | RA | names RA | nothing (a sentence said so) | RA | nothing |
| a press on the empty sheet | All Selected | RA, RB | names RA | nothing (a sentence said so) | RA | 1 other left |
| a press on RD, the form on a device with no name | All Selected | that device | `this instance` | RD | that device | nothing |
| Next, or Prev from the middle one | All Selected | RA, RB, RC | 3 selected devices | RA, RB, RC | the same | nothing |
| Next | All Selected | RA and a capacitor | names RA | RA | the same | as before |
| Next | All Selected | RA, RB, RC, then RD alone by typed commands behind the form | names RD (it named RA) | RD | the same | nothing |
| a press on RD, Next, Prev | All (same symbol) | RA, RB | all 5 devices of this symbol | the five | the same | nothing |
| a press on RD | Only Current | RA, RB | names RA | RA | the same | nothing |

How: `slickprop::on_selection_changed` marks its one call of `slickprop::maybe_apply_then`;
the `Yes` of that call makes `slickprop::do_apply` write with the reach of `Only Current`,
in the command and in the line of the session log (`xschem apply_properties current <the
device's number> ...`). The line names its device, so the log given to a fresh xschem writes
the same device (before, the line said `selected` and a replay wrote whatever was selected
there). `No` and `Cancel` are as they were.

After a `Yes` that wrote and left the form on its device (the press on the empty sheet) the
form shows its fields anew, so that the written value is its baseline: `OK` from there
closes the form and writes nothing a second time. The same now holds under `Only Current`,
where that `Yes` always wrote the shown device and the form went on holding the value as
"typed": the next `OK` found the same edit again. The fields are made anew by that; where
the keyboard was in one of them it is put back into the same field (`slickprop::kbd_tok`),
and where it was elsewhere (a button, the sheet) it is left there.

Driven with the real box in the user's form (their start line on a copy of the bandgap
bench, a copy of their settings, at 1366x768 and at 1920x1080): the form on V1, `Apply to`
on `All Selected`, a press on the empty sheet, 0.77 typed, a press on V3; the box asks
`Apply your changes to V1 before switching?` with its three buttons on the screen; `Yes`:
V1 has 0.77, V3 has what it had, the form shows V3, and the Command window's last line is
`xschem apply_properties current 5 {name=V1 value="0.77"} {name=V1 value=0} 1 devices/vsource -of devices/vsource -at 240 -290`.

## Limits

- **Asked at Prev or Next the `Yes` writes as it did**: the selection is the one the form
  took, and `Yes` writes as `Apply` does: under `All Selected` every selected device of the
  shown cell. The box says so (above).
- **`All (same symbol)` writes as it did** at every door: every device of the symbol on the
  sheet, whatever is selected. The box says so (above).
- **Where one device is written the box names that device; where none is, the shown one.**
  With the selection changed behind the form with no press (a typed command, a script) so
  that the ONE selected device of the cell is not the shown one, Next's `Yes` writes that
  device, and the box names it (row Y18; before, the box named the shown device while the
  other was written: measured at the closing read, V5 written and the box naming V1). A
  written device with no name is the one case left: the box then names the shown one. With
  none selected the box names the shown device, nothing is written and issue 2226's
  sentence says so.
- **The white outline at the box** (`slickprop::update_highlight` draws what an `OK` would
  write): at the box raised by a press under `All Selected` the outline is the selection as
  the form took it BEFORE the press: the named device and the others that were selected
  with it, which this `Yes` does not write and the sentence then counts. At Prev and Next
  and under `All (same symbol)` the outline is exactly what the `Yes` writes. Measured at
  the closing read with the real box up (`xschem highlight_scope ids`: V1, V3, V4 after a
  press on V5, after a Shift-press and after a press on the empty sheet; three at Next;
  five under `All (same symbol)`). Nothing was built for it.
- **The sentence counts the form's own list**: the devices selected when the form last took
  the selection. A device DESELECTED behind the form by a typed command is still counted
  (it was selected when the value was typed, and is left as it was); a device SELECTED
  behind the form after the value was typed is not counted. Both measured at the closing
  read.
- Issue 2226's sentence for a `Yes` that had nothing to write to (`... so what you typed for
  R1 was not kept`) is no longer met at a press: that `Yes` now writes. It is still said at
  Next or Prev where the selection was emptied behind the form (a typed `xschem
  unselect_all`). Its second ending (`was not written; it is still in the form`) had no door
  left and was taken out of `slickprop::unkept_say` in the repair pass.
- A device made anew under the form (the way down into a block and up again) still ends at
  the box `The object being edited no longer exists`, as issue 2165 left it (read in
  `slickprop::refind`, which is not tried while `Apply to` is on `All Selected`; not driven).
- The line of the press that raised the question is written into the session log at the
  session's next logged command, as before (issue 2226's Limit).
- A session log written before this change holds `xschem apply_properties selected ...` for
  such a `Yes`: given again it writes what is selected there, as before.
- No box is new. A designer who had three devices selected under `All Selected` and answers
  `Yes` after a press on a fourth finds the value in the named device alone: the box names
  that one, and the sentence says the other two were left as they were.
- The keyboard after the `Yes` at a press on the empty sheet was measured with the box's
  stand-in, which does not take the keyboard; with a hand's press on the sheet the keyboard
  may be in the sheet, and is then left there.

## Open

Nothing. **Open 1** (the box names one device where `Yes` writes every device of the
setting: `leave`, `named` or `words`) was closed on 14 December 2026 by the driver's ruling
X2 on the second reading (`/home/analog/gbs15/R14/rulings14_F4.md`) as `words`, built as
above: the write stays where `Apply to` says and the box says what it will write. The
general question of issue 2166's Open 2 is not this issue's and stays open there.
