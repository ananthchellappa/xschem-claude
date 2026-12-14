# 2226 — `Apply to` on `All Selected` says what it did not write, and keeps a typed value

**STAMP:** `v1 claim=fixed tree=e167d3484 stamped=2026-12-12 fix=taken open=0`

Item T of the second batch of the twelfth round of `doc/claude/left_1915_batch/`: the card
`older-apply-to-on-all-selected-over-devices-of-two-cells-only-the-shown-cells-are-written-after-a-click-on-the-empty`,
option `build` ("Say what was not written; in the second case the form stays and says
so"). First written down as cards B2-9 and B2-10 of the item that built issue 2167.
Receipt: `doc/claude/left_1915_batch/receipts/R12-T-fix.md`.

## What a user did and saw

In Edit Properties, `Apply to` on `All Selected` writes into the selected devices of the
cell the form shows, the ones the white outline is drawn round, and into no other. Two
doors of that one rule said nothing:

1. Two resistors and two capacitors selected, the form on a resistor, a value typed, `OK`:
   the two resistors had it, the two capacitors were as they were, and nothing said so.
2. The form on a resistor, a click on the empty sheet (nothing is selected then; the form
   keeps its device), a value typed, `OK`: nothing was written, the form closed and the
   typed value was gone. `Apply` wrote nothing either and put the old value back into the
   field.

## What it does now

1. **What was not written is said, once, after the write, and the form stays with it**
   (`slickprop::do_apply`, `slickprop::left_out_say`, `slickprop::ok`). In the Command
   window:
   `Edit properties: 2 of the 4 selected devices were not written: `All Selected` writes the selected devices of the cell the form shows, and these are of another cell. Show one of them in the form with Prev or Next and press OK or Apply there.`
   and in the schematic window's status line and the form's own line:
   `2 of the 4 selected devices were not written (another cell): show one of them with Prev or Next and apply there`.
   The write is done at that `OK` (one undo step) and the form STAYS UP with the short
   sentence in its line, as after `Apply` and as an `OK` the limits corrected does; the next
   `OK` (or Return in a field), with nothing more to write, closes the form, writes nothing
   and writes no line into the session log; `Cancel` closes too. Where no selected device
   was left out, `OK` closes at once, as ever. Followed as it is written: a capacitor shown
   with `Next`, a value typed, `Apply`: both capacitors have it.
2. **With no device of the shown cell selected, nothing is written and the form stays with
   what was typed** (`slickprop::unwritten_say`), at `OK` and at `Apply`. In the Command
   window:
   `Edit properties: nothing was written, because `Apply to` is on `All Selected` and no device of the form's cell is selected. What you typed is still in the form: set `Apply to` to `Only Current` and press OK to write it to R1.`
   and in the status line and the form's own line:
   `Nothing was written: `Apply to` is on `All Selected` and no device of this cell is selected. Set `Apply to` to `Only Current` and press OK`.
   Followed as it is written: `Apply to` set to `Only Current`, `OK`: the device the form
   shows has the value and the form closes. The press that writes takes the held status
   line down where it still reads that sentence (`slickprop::unwritten_down`).
3. (SINCE 14 December 2026, issue 2281, a `Yes` asked at a press on a device or on the
   empty sheet writes the device the question names, so it always has something to write
   to: this point is met only where the question is asked at Prev or Next after the
   selection was emptied behind the form, and its second ending not at all: that ending,
   which no door reached any more, was taken out of `slickprop::unkept_say` in issue 2281's
   repair pass, so the second sentence quoted below is no longer in the code.)
   **The question `Apply your changes to ... before switching?` answered `Yes` with nothing
   to write to says so** (`slickprop::maybe_apply_then`, `slickprop::unkept_say`,
   `slickprop::unkept_line`). That `Yes` does what it always did: after a press on a device
   the form goes over to it and that device is what is selected; after a press on the empty
   sheet nothing is selected and the form keeps its device. Nothing is put back, and no
   line is written into the session log. What is new is one sentence, in the Command window
   and in the form's own line, with the end that is true (ruled at the closing read):
   `Edit properties: nothing was written: `Apply to` is on `All Selected` and no device of that cell was selected, so what you typed for R1 was not kept.`
   where the form went over to another device, and
   `... so what you typed for R1 was not written; it is still in the form.`
   where it kept its device (the press on the empty sheet: the typed value stands in its
   field). R1 is the device the question named. No such sentence when that `Yes` did write.
4. **`Cancel` at that question puts the selection back with lines the session log holds**
   (`slickprop::restore_selection`; older, found at the second reading). The devices put
   back were selected by a command that writes no line, so a session's log given again went
   on with nothing selected: a later `OK` under `All Selected` wrote two devices in the
   session and none in the replay. Each device put back is now written as
   `xschem select instance <name>`, after the `xschem unselect_all` that was written
   already; nothing is done or written where the selection already is what it must be.
   ALL OR NOTHING (the closing read): the lines are written only where EVERY device put back
   is found again by its name (`slickprop::found_by_name`: the name is not empty, is not
   digits only, and the engine asked for that name answers this very device); else no line
   is written for that restore and ONE comment stands in their place,
   `# not replayed: the selection the form put back (2 devices): R9 is not found again by its name`
   (or `a device with no name`), which a replay skips. For
   the replay to see them, the engine reads the selection as it is at the write
   (`scope_targets()`, `src/editprop.c`: the list is built again first), which also makes
   a script's `xschem select instance ...` followed by `xschem apply_properties selected
   ...` write.

What the form would write is asked of the engine's own rule (`slickprop::scope_written`,
through `xschem highlight_scope`), the one the outline is drawn by.

## Limits

- Where the limits corrected a value at the same press, the form's line and the status line
  hold the limits' sentence (issue 2167) and the Command window has both.
- The status line of a schematic window taller than the screen is under the screen's edge
  (so it is in the copy of the user's settings, measured at 1366x768 and at 1920x1080), and
  the Command window lies under the schematic window there: the form's own line is the one
  place the sentences of 1 and 2 are in view, which is why the form stays.
- The sentences are said at each press that meets the case.
- With nothing typed, `OK` after a click on the empty sheet closes the form and says
  nothing, as before; with `Apply to` on `Only Current` the typed value goes to the device
  the form shows, as before. `All (same symbol)` is not touched.
- A device made anew under `All Selected` (the way down and up) still ends at the box `The
  object being edited no longer exists`, as issue 2165 left it.
- After the form stayed (point 2), a press on a device asks `Apply your changes to ...
  before switching?`, as the form always did with something typed, at EACH press (a press,
  then a Shift-press, ask twice). `Yes` there wrote into the ONE device just pressed, not
  into the device the question names; since 14 December 2026 it writes the device the
  question names (issue 2281). `Cancel` keeps the form and the typed value.
- After a press on the EMPTY sheet answered `Yes` the form keeps its device, as it always
  did there. Until 14 December 2026 nothing was written and the typed value still stood in
  its field (the sentence of point 3 said so); since then that `Yes` writes the device the
  question names and the field shows the value as the device's own (issue 2281).
- The line of the press that asked the question is written into the session log at the
  session's NEXT logged command, not at the press (older, the same before the item): it is
  missing only from a log that ends there, and a replay of such a log ends with the
  selection as it was before that press; the sheet is the session's.
- A `Cancel`'s restore over devices that a name does not find again (a second device of one
  name, a name of digits only, a device with no name) writes no line, only the comment: a
  replay then has nothing selected after that `Cancel`, and an `OK` under `All Selected`
  that wrote in the session writes nothing in the replay (as before the lines existed).
  The tree's own check for twin names keeps such sheets rare.
- One `Cancel` over many selected devices writes one line a device into the session log
  and the Command window (two hundred lines for two hundred devices: measured at the
  closing read, 50 ms).
- The press that wrote nothing writes no line into the session log.

## Ruled at the second reading (the driver's rulings, `/home/analog/gbs15/R13/rulings13_T.md`)

- The first cut kept the form at the question's `Yes` and put the selection back "as
  `Cancel` does". That door was not the card's and made a session's log replay to another
  sheet: taken out (point 3 is what stands).
- The first cut closed the form at the `OK` of point 1 (card T-6, `leave`): ruled `stay`.

## Open (the user's to decide)

1. ANSWERED by the user on the live page on 12 December 2026, in their words: "Yes writes
   into the device the question names (RA)." BUILT on 14 December 2026 as issue 2281. The
   question as it stood:
   **`Yes` at `Apply your changes to <name> before switching?` writes into the device just
   pressed, not into the device the question names** (older, the same before the item; the
   ground of issue 2166's Open 2: "a form writes only into what was selected when it
   opened. Left to the user"). Measured at the second reading: the form on RA of two,
   `All Selected`, a press on the empty sheet, 4 typed, a press on RD, `Yes`: RD has 4, RA
   has not. Since point 2 keeps the form up with the typed value, a designer who answers the
   sentence by pressing a device meets this question. Options: `named` (`Yes` writes into
   the device the question names; recommended) or `leave`.
