# 2204 — The cleanup utility names a count above the ceiling and changes nothing of it

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=3`

Item XA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `the-cleanup-utility-brings-5e3-down-to-1000-and-leaves-a-plain-5000` of the
batch's decision page, answered `name` ("Both are named for the designer and neither is
changed") under the user's words of 2026-12-10, "just go with your recommendation for all".
First written down as Open 4 of issue 2153. Receipt:
`doc/claude/left_1915_batch/receipts/R12-XA-fix.md`.

## What a designer did and saw

A sheet with two sky130 resistors, one with `ns=5e3`, one with `ns=5000`; the limits table
allows a series count from 1 to 1000. `sky130_geometry_cleanup.py sheet.sch` previewed
`ns=5e3 -> ns=1000` (a correction that changes the circuit, written by `--apply-all`) and
said nothing of `ns=5000`. Two answers for one count: the first was rewritten because it is
not the plain whole number the netlister reads, and brought down to the ceiling on the way;
the second, a plain whole number, was passed over.

## What it does now

A count above the table's ceiling is the designer's, however it is written: the utility
names it and changes nothing of it. As it prints it:

      RA         res_generic_po
                   not corrected by this tool: ns=5e3 must be a whole number from 1 to 1000: a count above the range is left as it is, set it by hand
      RB         res_generic_po
                   not corrected by this tool: ns=5000 must be a whole number from 1 to 1000: a count above the range is left as it is, set it by hand

Neither `--apply` nor `--apply-all` writes anything for them: the file is byte for byte
what it was (rows N1 to N3). `1e30`, `1001.5`, `+5000` and a plain `1001` get the same
answer (row W1). The run ends with 1, "something remains", as for everything else the
utility names and does not correct.

What stays: a count WITHIN the range that is not a plain whole number is rewritten as
before (`5e2` to 500, `01` to 1, `0` to 1, `999.6` to 1000); a plain count within the range
is not named; another correction on the same device (a width below the process's) is
still proposed and written (rows K1 and K2). Where the table states no ceiling for a count,
a plain 5000 is not named and `5e3` is proposed as 5000 (row K3).

## Limits

- The utility no longer writes the ceiling anywhere: before, it wrote 1000 for `1e30` and
  `1001.5` too. A count like `5e3` or `1e30`, which the netlister cannot read as a count,
  stays in the file until the designer sets it; the load names it as before
  (issue 2153).
- A sheet whose only finding is such a count now ends the utility with 1 (before: 0 for a
  plain `5000`): a batch over a library that holds one such count sees 1 at every run until
  the count is set by hand; there is no way to say that a count is meant.
- The property form and the typed `xschem setprop` still bring a count typed above the
  ceiling down to it, with their sentence (issue 2153): there the designer is at the field.
- Run on fixtures of the suite's own (python3), with the utility's record of earlier runs
  under the suite's scratch folder; never on a design's sheets.

## Open (the user's to decide)

1. **The exit status 1 for a sheet that only holds such a count** (built; to confirm): a
   makefile that runs the utility as a check then stays red until the count is set. The
   other way: name it and end with 0.
2. **`1e30`, `1001.5`, `+5000`** take the answer of `5e3` (built; to confirm): the card
   names `5e3` and `5000`; the rule built is "above the ceiling".
3. **A transistor's finger count above the range** (not built; older, both trees; found by
   the second reader): under `--apply-all` the utility rewrites `nf=5e3` (`W=1 nf=5e3` to
   `W=1009.68 nf=2404`; said in the preview), where this issue leaves `ns` alone. Options:
   name it and leave it, as for `ns` | leave (it is said in the preview). Recommended: name
   it and leave it (the reason of this issue's card holds for the finger count too).

## Suite

`tests/headless/test_cleanup_names_count_above_ceiling_2204.tcl` (both arms; needs
python3). Rows GC8 and GC8c of `tests/headless/test_sky130_geometry_cleanup.tcl` held the
older answer (the ceiling written) and are turned.
