# 2201 — A word typed as a count leaves each device its own count

**STAMP:** `v1 claim=fixed tree=e167d3484 stamped=2026-12-12 fix=taken open=0`

Item T of the second batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`a-word-typed-as-a-count-over-several-devices-gives-each-the-shown-devices-count`, option
`build` ("Each device keeps its own count"). First written down as card D2 of the item
that built issue 2153. Receipt: `doc/claude/left_1915_batch/receipts/R12-T-fix.md`; probes
and logs in `/home/analog/gbs15/R13/T/`.

## What a user did and saw

Five sky130 resistors selected, whose series counts (`ns`) were 2, 3, 5000, 7 and 1000; key
`q`; `Apply to` set to `All Selected`; `abc` typed into `ns`; `OK` (or Return) with the
keyboard still in the field. Every one of the five then had `ns=2`, the count of the
resistor the form showed. Each was told in the Command window (`... ns set to 2`), and one
`u` gave them back.

Why: a count that is no number is put back to what the count held before the edit
(`devlim::corrections`). The engine handed that rule the text of the device the FORM showed
for every device it wrote (`apply_symbol_prop()` to `devlim_clamp()`), so "what it held"
was the shown device's count for all of them.

## What it does now

Each device is put back to the count it held itself. The engine notes each device's own
text before it writes the typed one (`devlim_clamp_own()`, `src/editprop.c`) and the rule
reads the count from that text. The same press now leaves 2, 3, 1000, 7 and 1000, and the
Command window has one line per device with that device's count:

`warning: RB (res_high_po_0p35): ns=abc must be a whole number from 1 to 1000; ns set to 3`

The rest is as issue 2167 built it: the form stays up with the sentence of the device it
shows in its line (`ns set to 2 on RA: ns=abc must be a whole number from 1 to 1000`, the
second device's under it and `and 3 more: see the Command window`), the status line says
the first and ` (+4 more)`, a second `OK` closes the form, and one `u` gives all five back.
`Apply` does the same. A NUMBER typed there goes to every selected device as before (2.5
makes each 3, 5000 makes each 1000).

## Limits

- A device whose own count was out of range before (the 5000 above, written before the
  count had a ceiling) comes back as the ceiling, 1000, and its line says so. One whose
  count is a word, or is not written as a plain decimal number (`007`, `+7`: no limit
  leaves such a count, a file written by hand can hold one), comes back as the minimum, 1;
  and a device with no `ns` written at all gets `ns=1` written. That is the rule the
  device the form shows always had (measured on the code before: a device above the ceiling
  edited ALONE with a word comes to the ceiling too); it now holds for each device by its
  own count.
- The press still makes an undo step and marks the sheet changed where every device ends
  with the count it had (so it was for one device before: measured on the code before this
  change, `abc` typed for one resistor, `OK`: the count is 3 again, the sheet is marked
  changed and the `u` shows nothing).
- CURED on 14 December 2026 (issue 2280): after the field is left and `OK` pressed each
  device keeps its own count too. What follows is how it was until then. The field LEFT
  with Tab (or by a click into another field) before `OK` was as before this issue, and
  it was NOT "each device its own count". The form's check at the loss of focus puts a
  number into the field: the count of the device the form shows, held to the range. With
  that device in range the field then holds what the device has, and `OK` writes nothing.
  With that device ABOVE the ceiling (the 5000 above) the field then holds 1000, which is
  not what the device has, and `OK` under `All Selected` writes 1000 into EVERY selected
  device, as a typed number goes: 2, 3 and 7 become 1000, the form closes, and one sentence
  (about the shown device) is said. The same on the code before this issue. That check, and
  what it reads with several devices in `Apply to`, is the owed ruling
  `device_limit_focus_scope`, which this issue does not answer and does not change (Open 1).
  The cure of this issue holds where `OK`, `Apply` or Return is pressed with the keyboard
  still in the field.
- A line of a session log written before this change (`xschem apply_properties selected
  ...` with a word as the count) given again now leaves each device its own count, where
  the session that wrote it had given all of them the shown device's.
- The editor that waits for its form (the legacy form, the vi road) writes through the same
  function and has the same cure; no row drives it.

## Ruled at the second reading (the driver's ruling, `/home/analog/gbs15/R13/rulings13_T.md`)

- **A device whose own count was above the ceiling ends at the ceiling** when a word is
  typed for several devices (the first Limit): confirmed as built. It is the tree's rule
  for a device edited alone; the alternative (such a device keeps its out-of-range count)
  is not built.

## Open (the user's to decide)

1. ANSWERED by the user on the live page on 12 December 2026, in their words: "Each device
   keeps its own count there too, as this batch builds it for OK without Tab." BUILT on 14
   December 2026 as issue 2280. The question as it stood:
   **The field left before `OK`, the shown device above the ceiling, `All Selected`** (the
   third Limit; on the ground of the owed ruling `device_limit_focus_scope`, nothing of
   which is changed). Five resistors with 2, 3, 5000, 7 and 1000 strips selected, the form
   on the one with 5000, `abc` typed into `ns`, Tab, `OK`: all five have 1000 and nobody
   typed it. Options: `own` (each device keeps its own count there too, as at `OK` with the
   keyboard in the field; recommended) or `leave`.
