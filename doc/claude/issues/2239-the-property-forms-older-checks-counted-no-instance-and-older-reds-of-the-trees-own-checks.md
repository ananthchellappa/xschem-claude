# 2239 — The property form's older checks counted no instance of their bench; older reds and flakes of the tree's own checks

**STAMP:** `v1 claim=partial tree=da2c31c76 stamped=2026-12-12 fix=partial open=1`

Item X of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
two open cards the first batch found, each answered by its recommendation
(`looked-into-the-red-row-of-the-property-forms-own-older-checks-is-the-checks-fault-test-only`:
`path`; `older-reds-and-flakes-of-the-trees-own-checks-met-beside-the-round-test-only`:
`build`). The first is built (part 1 of the item) and is what this file describes; the
second is part 2 of the item and is not in this file yet. The look that found the first is
`/home/analog/gbs15/driver/look12_P.md` (thing 2). The receipt is
`doc/claude/left_1915_batch/receipts/R12-X-fix.md`; the probes and logs are in
`/home/analog/gbs15/R13/X/`.

**Nothing a designer sees changes.** One line of a check changes; no line of xschem is
touched.

## What a user did and saw

The property form has checks of its own, older than the regression's lists:
`tests/property_form/wrap.tcl`, which reads the rows of `tests/property_form/body.tcl`. Its
block PF9 is the one the file calls the release gate: over every device of a real bench, a
form opened and closed with no edit leaves the property string byte for byte (row PF9b), and
every token of the symbol's template survives being written back (row PF9c). Row PF9a wants
that more than fifty devices were looked at.

Started the way every check is started now, through `tests/headless/gated_xschem.sh` from
the tree's root, row PF9a was red and the two rows after it were green. The bench was named
by a path that begins `../`, read against the working folder; it holds only when xschem is
started in `src/`, as the file's header still says. From the root the path names no file,
`xschem load` of a file that is not there gives an empty sheet, and the block looked at no
device at all: PF9a said so, and PF9b and PF9c passed over nothing.

## What it does now

The bench is found from the script's own folder (`$::pf_dir`, which `wrap.tcl` sets), so
the block reads `xschem_library/examples/mos_power_ampli.sch` of the tree wherever xschem
is started. Rows PF9a, PF9b and PF9c pass over the bench's devices on a display and without
one; the verdict file of a display run differs from the one before in the line of PF9a
alone. Where the bench is not found after all (the sheet holds no instance), row PF9a is red
with a sentence that says so, and that the two rows after it looked at nothing.

## How it is built

`tests/property_form/body.tcl`: the `xschem load` line of block PF9, one line and its
comment; row PF9a's sentence for an empty sheet.

## Limits

- The checks are in no list of `tests/run_regression.tcl` (the card's other option,
  `register`, was not the one chosen): they are run by hand, on a display.
- Without a display the run stops after the rows that need no window, at the first row
  that asks for a font (`invalid command name "font"`), and still writes `DONE`. Older.
- The verdict goes to one fixed file, `/tmp/sh_pf_test.log`, whoever runs the checks
  (issue 2217, Limits). The runs of this item were made through a copy of the wrapper that
  writes into the item's own folder.

## Open (the user's to decide)

1. **The older reds and flakes named in the second card** (`build`): part 2 of this item.
   Not in this file yet.

## Suite

Rows PF9a, PF9b and PF9c of `tests/property_form/body.tcl`. How PF9a was seen red on the
code before, and the counts of both runs: the receipt.
