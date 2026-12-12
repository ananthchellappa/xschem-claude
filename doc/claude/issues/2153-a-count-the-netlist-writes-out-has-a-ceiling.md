# 2153 — A count the netlist writes out has a ceiling: a sky130 resistor's `ns` is at most 1000

**STAMP:** `v1 claim=fixed tree=4c8391c43 stamped=2026-12-10 fix=taken open=5`

Item W of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`count-of-a-resistor-has-a-minimum-and-no-ceiling` (issue 2062, beside it; met at the last
reading of the tenth round), answered `ceiling`: "A ceiling on a count in the limits table:
1000, unless you name another number in the note. A count above it is refused or corrected
with the same sentence as below the minimum." The user named no other number. Receipt:
`doc/claude/left_1915_batch/receipts/R11-W-fix.md`.

## What a designer did and saw

A sky130 resistor's `ns` is its number of series segments: the netlist writes that many
devices in a chain. The limits kept `ns` a whole number of at least 1 and nothing bounded it
from above. Measured first on the code before the change (the suite's rows, and the property
form pressed):

- typed, `xschem setprop instance RD2 ns 1e30`: the answer `RD2`, the Command window's line
  `warning: RD2 (res_high_po_0p35): ns=1e30 must be a whole number >= 1; ns set to
  1000000000000000019884624838656`, and the count read that number of 31 digits;
- in the property form (`q`), `1e30` typed into `ns` and `OK`: the same number stored, the
  same line;
- `5000` typed there, or given in the whole-string form (`xschem setprop instance RD2
  allprops {...}`): taken as typed, nothing said.

The next netlist of such a sheet writes that many devices. With `1e30` it does not end and
takes the machine's memory (measured at the tenth round's reading: 15.9 GB after 170
seconds, stopped by hand). No netlist of such a sheet was made for this issue.

## What it does now

The limits table (`sky130A/xschem_libs/sky130_fd_pr/sky130_geometry_limits.txt`) states a
ceiling on the line of the count: `res_*  ns count 1 1000`. The resistors' own rule
(`sky130_res_limits`, the one in force where no workarea's table is loaded) states the same
number; a row holds the two to one number. The ceiling is for the kind of count the netlist
writes out as that many devices, and this tree has one such count: `ns` of every
`sky130_fd_pr/res_*` cell. A whole number the simulator reads (a MOSFET's finger count `nf`,
a multiplier `mult` or `m`) has no ceiling, as before.

A count above the ceiling is corrected to 1000 on every road that corrects a count below the
minimum, with one sentence that names both ends:

`warning: RD2 (res_high_po_0p35): ns=1e30 must be a whole number from 1 to 1000; ns set to 1000`

- **The typed command** (`xschem setprop instance RD2 ns 1e30`, also `-fast` and
  `-fastundo`): the count reads 1000, the warning stands in the Command window, the answer is
  the instance's name as for a count below the minimum (`ns 0` gives 1 with `... ns=0 must be
  a whole number from 1 to 1000; ns set to 1`). What is no number is still not taken there
  (issue 2062), and its sentence names both ends too: `xschem setprop: the value was not
  taken. RD2 (res_high_po_0p35): ns=abc must be a whole number from 1 to 1000. ns is still 3
  and nothing was changed`.
- **The property form** (`q`): on leaving the `ns` field the field shows 1000; `OK` or
  `Apply` with the keyboard still in the field stores 1000. The hover line of the row reads
  `Number of series segments (a whole number from 1 to 1000)` and `Allowed: a whole number
  from 1 to 1000`.
- **The whole-string form** (`xschem setprop instance RD2 allprops {...}`): 1000, the same
  warning, the instance's name as the answer.

The correction is in the edit's own undo step: one `u` gives the count before back. 999 and
1000 are taken as typed and nothing is said. The correction is also said in the schematic
window's status line (issue 2154).

## Limits

- **A count above the ceiling that is already in a file is not touched.** The sheet loads
  with the count as the file has it, an edit of another attribute of that resistor leaves
  it, and the netlist writes that many devices, as before: a file with a very large count
  still makes a netlist that does not end. What is new: the standing check of the sky130
  workarea (the symbols' `drc=`) names it in the Command window, `warning: R5
  (res_high_po): ns=5000 must be a whole number from 1 to 1000`, and changes nothing. The
  form opens with the file's count in the field, and `OK` with nothing typed leaves it. An
  edit of that count itself, in the form or typed, is held to the ceiling (what is no
  number typed over it puts 1000 there, not the count the file had).
- **When the standing check names a file's count**: at a load, a reload, a way down into a
  block, a new tab on the sheet and a netlist. After an edit it is named only at the form's
  `OK` or `Apply` of that instance; a typed `setprop` of another attribute of that resistor
  says nothing of the count.
- **The doors that set a count another way are not held to the ceiling**, and the count
  they leave is said nowhere until the sheet is next loaded: `xschem instance <symbol> ...
  {... ns=5000}` (placing an instance with its attributes), a copy and a paste of a
  resistor that holds such a count. The netlist writes that many devices (Open 3).
- **A sheet with many such devices is not a line each.** Up to three devices that break
  the same rule (the same attribute, the same words of the rule) have a line each; from the
  fourth on there is ONE closing line with the count of the rest and the first three of
  their names: `warning: and 297 more devices the same way (ns must be a whole number from
  1 to 1000): RA3, RA4, RA5, ...`. This holds for every rule of the standing check (a width
  off the list, a count below the minimum), which before said a line for every device (300
  lines for 300 devices, at every load); Open 5. Without a display the same lines are on
  the standard error, with no `warning:` in front, as before.
- The netlister has no guard of its own (the netlist is another item's ground). A count that
  reaches it without passing the limits (a file, a sheet edited before a rule stands: issue
  2062's first Limit) is written out as before.
- The cleanup utility for sheets (`sky130_geometry_cleanup.py`) reads the same table. A
  count it WRITES, because the file's value is within the range and not a plain whole
  number (`0`, `2.5`, `01`, `5e2`), is the count the form gives for the same text. A count
  ABOVE the ceiling in a file, however it is written (`ns=5000`, `5e3`, `1e30`, `1001.5`),
  is named for the designer and not changed, since issue 2204 (before: `5e3` was written
  1000 while `5000` stayed without a word; Open 4).
- A session log of an earlier day that holds `xschem setprop instance <name> ns 5000` as a
  command gives 1000 when it is given again with Tools > `Replay action log...`, with the
  warning.
- Without a display a corrected number is said once on the standard error, in the Command
  window's words (`warning: RD2 (res_high_po_0p35): ns=5000 must be a whole number from 1
  to 1000; ns set to 1000`); nothing is added to the standard output, and a script that
  sets `ns 5000` gets the instance's name and the count 1000 as before. This holds for
  every number the limits correct on the typed command (`2.5`, `0`, `1001.5`, a size), not
  only for a count above the ceiling. With a display nothing is added: the Command window
  and the status line say it. Issue 2062's open question is another one (whether the typed
  command raises or answers for a value that is NOT taken) and is not answered here.
- The sentence names both ends only where the rule states a ceiling: a count rule without
  one (none in this tree) says `>= 1` as before, and so does a finger count.
- The netlister's own sentence for a count it cannot read (`ns=... is not a whole number >=
  1`, in the netlist and at the netlist) is as it was.

## Open (the user's to decide)

1. **Corrected, not refused, on the typed command** (built; to confirm). The card says
   "refused or corrected with the same sentence as below the minimum". Below the minimum the
   typed command corrects (`ns 0` becomes 1), so above the ceiling it corrects too (1000).
   The other way: the typed command does not take a count above the ceiling and raises, as
   it does for what is no number.
2. **The words** (built; to confirm): `must be a whole number from 1 to 1000` in every
   sentence about a sky130 resistor's count, below the minimum too, where it read `must be a
   whole number >= 1`; `Allowed: a whole number from 1 to 1000` in the form's hover line.
3. **A count above the ceiling in a file, or set by a door the limits do not see** (not
   built; recommended: leave it). A file's count is named at a load and still netlisted as
   written; a count set by `xschem instance ...`, a copy or a paste is not named until the
   next load. The other ways: the netlister writes the device once with the reason, as it
   does for a count it cannot read (the netlist's ground); or those doors are held to the
   limits too.
4. **The cleanup utility and a plain whole count above the ceiling** (not built). The
   utility writes 1000 for `ns=5e3` (a value it corrects anyway) and leaves `ns=5000` (a
   plain whole number) without a word. Recommended: the same answer for both, either the
   utility brings `5000` down to 1000 as the form would, or it names it "for the designer"
   and changes neither. Built: issue 2204 (both named, neither changed).
5. **One closing line from the fourth device on** (built; to confirm). The standing check
   said a line for every device that breaks a rule, at every load (measured on the code
   before: 300 lines for 300 resistors with `ns=0`). Now three lines and one closing line
   with a count, for every rule. To have every device's line back: take the one call of
   `devlim::drc_group` out of `drc_check_as` (or, in a session, `rename ::devlim::drc_group
   {}`).

## Suite

`tests/headless/test_count_ceiling_2153.tcl` (both lists; the form's rows and the second
tab's row with a display; rows D read what a load, a reload, a way down and a second tab
say and how many lines). No row makes a netlist. Rows GC8 and GC8c of
`test_sky130_geometry_cleanup` hold the utility's counts to the form's on a scratch sheet. Rows of `test_setprop_not_taken_said_2062`, `test_sky130_res_series`
and `test_sky130_geometry_guards` that held the old words or the rule without a ceiling were
brought to the new ones.
