# 2280 — A word typed as a count, the field left, then `OK`: each device keeps its own count

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-14 fix=taken open=1`

Item F, part 2, of the third batch of the twelfth round of `doc/claude/left_1915_batch/`.
The question was kept by the user by name (the card
`count-corrected-at-loss-of-focus-goes-into-every-device`, issue 2201's Open 1) and answered
by them on the live page on 12 December 2026. The option they took, word for word: "Each
device keeps its own count there too, as this batch builds it for OK without Tab."
Receipt: `doc/claude/left_1915_batch/receipts/R14-F-fix.md`, `## Part 2`; probes and logs in
`/home/analog/gbs15/R14/F/p2/`. This file describes the last state.

## What a user did and saw

Five sky130 resistors selected, whose series counts (`ns`) were 2, 3, 5000 (written before
the count had a ceiling), 7 and 1000; key `q`; the form on the one with 5000; `Apply to` set
to `All Selected`; `abc` typed into `ns`; the field left with Tab; `OK`. All five then had
`ns=1000`: counts of 2, 3 and 7 became 1000 though nobody typed that number, the form
closed, and the one sentence that had been said was about the shown device.

Why: when a field is left, the form checks its values against the limits of the device it
shows (`slickprop::limits_check`). A count that is no number is put back to what that
device's count was, held to the range: 5000 is above the ceiling, so 1000 went into the
field. From then on the field held a number that differs from the device's, and `OK` wrote
it to every selected device, as a typed number goes. Pressed with the keyboard still in the
field, the same `OK` hands the word to the engine, which puts each device back to its own
count (issue 2201); the Tab in between made the difference.

## What it does now

After the Tab and `OK` each device keeps its own count, as at `OK` with the keyboard still
in the field: the same press now leaves 2, 3, 1000, 7 and 1000 (the one that held 5000 comes
to the ceiling, issue 2201's rule for a device edited alone), and the Command window has one
line per device with that device's count, issue 2201's sentence:

    warning: RB (res_high_po_0p35): ns=abc must be a whole number from 1 to 1000; ns set to 3

The form stays up with the sentence of the device it shows in its own line (`ns set to 1000
on RC: ns=abc must be a whole number from 1 to 1000`, the next device's under it and `and 3
more: see the Command window`), the status line says the first and ` (+4 more)`, a second
`OK` closes the form, and one `u` gives all five back: all as issue 2201 and issue 2167
built it for the `OK` without Tab.

How: the check at the loss of focus is as it was in what it reads, what it puts into the
field and what it says. It now notes, for a field it has just set, that the number stands
in place of a typed word (`slickprop::word_note`; "a word" is `devlim::not_taken`'s test, the
one a typed `xschem setprop instance` is refused by). At the write, where `Apply to` reaches
more than the shown device, the form hands the engine the word in that field's place
(`slickprop::result_typed`, asked by `slickprop::do_apply`), and the engine's own rule does
the rest. The line written into the session log holds the word, so a replay ends where the
session ended.

The same at every door of that write: `OK`, Return, `Apply`, the field left by a click into
another field instead of Tab, and `Yes` at the question asked at Prev or Next (since the
repair pass of issue 2281 that box says what it will write: `Apply your changes to 5 selected
devices (Apply to: All Selected) before switching?`). The same under `All (same symbol)`,
which makes the same write over every device of the symbol on the sheet.

Driven in the user's form (their start line on a copy of the bandgap bench whose block
holds five resistors with 2, 3, 5000, 7 and 1000, a copy of their settings, at 1366x768 and
at 1920x1080), with the Tab key: the field holds 1000 and the form's line reads `In the form:
ns set to 1000 on R3: ns=abc must be a whole number from 1 to 1000`; `OK`: 2, 3, 1000, 7 and
1000, the form stays with its three lines and `OK`, `Apply` and `Cancel` on the screen (the
status line of that window is under the screen's edge at both sizes: the form's line and
the Command window carry the sentences); `OK` again closes it; `u` gives all five back. With
`abc` typed and the keyboard still in the field, Next: the box takes the keyboard, so the
check runs while the box is up (the field holds 1000 when it is answered); `Yes`: 2, 3,
1000, 7 and 1000 again.

## Limits

- What the check at the loss of focus READS (the device the form shows, and no other) and
  when it speaks are not changed: that is the ground of the open ruling
  `device_limit_focus_scope`. After the Tab the field still shows the shown device's count
  held to the range (1000 above), and the sentence said at the Tab is still about that
  device alone; the other devices' sentences come at `OK`.
- The form on a device INSIDE the limit: the Tab puts that device's own count back into the
  field, which is then what the device has, and `OK` writes nothing, as before. Every device
  keeps what it had; a device above the ceiling among the others stays above it (the
  standing check names it), where the `OK` without Tab would bring it to the ceiling.
- A NUMBER typed there goes to every selected device, as before, also where the check
  corrected it (5000 typed: the field shows 1000 after the Tab and `OK` writes 1000 to all).
- The note lives while the field holds the number the check put there. A field typed in
  again is a typed number from the first key that leaves another value in it. A designer
  who replaces the whole field in one step with the very number the check had put there
  (select all, paste `1000`) is not told apart from one who left it alone: each device then
  keeps its own count and is told so, in sentences that speak of the word (`ns=abc`), which
  is no longer in the form; typed again at the form that stays up, the number goes to all.
  Measured by the second reader and left as a Limit (the driver's ruling X4 of 14 December
  2026). Typed key by key over the marked field, the same number is a typed number and goes
  to all.
- Under `All (same symbol)` the write reaches devices of the symbol that have NO count of
  their own: handed the word, each of them gets `ns=1` written and is told so (issue 2201's
  own Limit, now also met on the road with the Tab); before, each got the check's number.
- Under `Only Current` nothing is changed: the field's number is written to the one device
  (it is that device's own count by the same rule), nothing more is said at the `OK` and
  the form closes.
- The press makes an undo step and marks the sheet changed where every device ends with the
  count it had, as issue 2201's does.
- A session log written before this change holds the NUMBER in such a line (`ns=1000`): given
  again it writes that number into every selected device, as the session that wrote it did.

## Open (the user's to decide)

1. **What the check at the loss of focus reads with several devices in `Apply to`** (the
   owed ruling `device_limit_focus_scope`, filed by the private tree): not answered and not
   changed here. This issue cures the write; the field and the sentence at the Tab still
   speak of the shown device alone.
