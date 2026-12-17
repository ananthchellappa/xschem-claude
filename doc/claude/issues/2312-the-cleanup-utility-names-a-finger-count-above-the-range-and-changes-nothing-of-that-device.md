# 2312 — The cleanup utility names a finger count above the range and changes nothing of that device

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-16 fix=taken open=3`

Item N of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `the-cleanup-utility-under-apply-all-rewrites-a-finger-count-above-the-range`,
whose option `name` ("Name it and leave it, as for `ns`: the utility says what it found and
changes nothing of that device") is the card's own recommendation, taken under the user's
words of 2026-12-10, "just go with your recommendation for all". First written down as
Open 3 of issue 2204. Receipt: `doc/claude/left_1915_batch/receipts/R15-N-fix.md`. Suite:
`tests/headless/test_cleanup_names_finger_count_above_range_2312.tcl` (both arms; needs
python3). The sentence was respelled, and the rule for another finding on the same device
made one with issue 2204's, in the repair pass of 17 December, on the rulings of the batch's
driver after the second reading (`Repair pass (17 December)` in the receipt).

## What a designer did and saw

A sheet with a sky130 transistor of width 1 and `nf=5e3`. The limits table allows a finger
of at least 0.42 and a whole width of at most 1010, so 2404 fingers are the most that fit.
`sky130_geometry_cleanup.py sheet.sch` previewed

      MA         nfet_01v8              W=1 nf=5e3  ->  W=1009.68 nf=2404
                   CHANGES THE CIRCUIT (written only by --apply-all)

and `--apply-all` wrote it: the count brought down to the most that fits, and the width
raised to match. The same for a plain `nf=5000`, for 250 fingers on the 16 V transistor
(whose finger is at least 5 wide, so 202 fit: `W=1000 nf=250` became `W=1010 nf=202`), and
where the width is a parameter or is not written (the count alone was rewritten). Whether
the count or the width was the slip the utility cannot know; issue 2204 had already made
it leave a resistor's series count above its ceiling alone.

## What it does now

A finger count above the range is the designer's, however it is written: the utility names
it and changes nothing of that device. As it prints it:

      MA         nfet_01v8
                   not corrected by this tool: nf=5e3 is more fingers than fit: 2 fit W=1 (at least 0.42 each), more fingers need a wider device: a count above the range is left as it is, set it by hand

**The count the sentence names is the count that fits the device's width AS WRITTEN**, and
it says what more fingers would need. A designer who sets that count gets no proposal at the
next run: the preview proposes nothing for the device and `--apply-all` writes nothing (row
C1, six devices). The forms of the sentence, each read from the utility's own output:

- a width in its range: `2 fit W=1 (at least 0.42 each), more fingers need a wider device`
  (the 16 V transistor, `W=1000 nf=250`: `200 fit W=1000 (at least 5 each), ...`);
- the widest device: `2404 fit W=1010 (at least 0.42 each), the widest this device can be`;
- a cell whose width is one finger's: `505 fit at W=2 each (at most 1010 in all), more
  fingers need narrower ones`, and at the least width `2404 fit at W=0.42 each (at most 1010
  in all), the narrowest a finger can be`;
- a width that is a parameter or is not written: `2404 fit the widest device (at least 0.42
  each, at most 1010 in all)`;
- a width that is itself out of its range (`W=0.3`, `W=2000`): no count is named, the
  sentence says `W=0.3 is itself out of its range (0.42 to 1010)` in its place (row C2): a
  count named there would be answered by a rewrite of the width at the next run.

Before the repair pass the sentence named the most the family holds at its widest (`allows
2404` for `W=1`): a designer who set it met, one run later, the proposal `W=1 -> W=1009.68`
that this issue had taken away (the second reader's finding).

Neither `--apply` nor `--apply-all` writes anything for such a device: the file is byte for
byte what it was (rows F1 to F3). `1e30`, `5000.4`, `+5000`, a plain 2405 (the first count
that does not fit), 3000 fingers on the cell whose width is one finger's, 250 on the 16 V
transistor, and a count above the range beside a width that is a parameter or is not
written get the same answer, each with its own range (rows W1, W2). The run ends with 1,
"something remains", as for everything else the utility names and does not correct.

"Above the range" is the utility's own test of before: the count, read as the rule of a
whole number reads it (`5e3` and `5000.4` are 5000), times the least width of a finger is
more than the most the whole width may be.

**Nothing of that device is written.** Another finding on the same device (a length below
the least) is said with the count, as not corrected, and is not written either (row S1):

                   not corrected by this tool: L=0.1 is below the minimum 0.15: not corrected on a device whose count (nf) is left as it is, correct it by hand

**One rule for a count that is left.** A resistor's series count above its ceiling (issue
2204) is treated the same way since the repair pass: nothing of that device is written, and
its other findings are said as not corrected, with `(ns)` in the sentence's place for `(nf)`
(row K2 of `tests/headless/test_cleanup_names_count_above_ceiling_2204.tcl`). The report
still lists every finding.

Once the count is set by hand, the next run judges the device as any other.

What stays (rows K1 to K3): a count WITHIN the range that is no whole number is rewritten as
before (`2.5` to 3, `0` to 1, `5e2` to 500) and `08` is left (eight); a finger below the
least width is still widened (`W=1 nf=5` to `W=2.1`); a width above the most the whole
width may be is still brought down where the count fits (`W=2000 nf=4` to `W=1010`); a
device whose table states no range for its finger count (an ESD transistor) has `5e3`
proposed as 5000, as before.

## Limits

- **The width of such a device is not corrected**: with the count left, the rule that ties
  the width to the count is not asked. A width that is itself out of its range on that
  device (`W=2000 nf=5000`) is said inside the count's sentence, with its range and with no
  count, and is judged by itself once the count is set.
- **The count named is the most that fits the width as written, not a recommendation**: for
  `W=1` it is 2. Whether the designer meant a wider device the utility cannot know; the
  sentence says that more fingers need one.
- **The utility no longer brings a finger count down anywhere.** Before, `--apply-all` made
  a device with too many fingers one that the process can build (the most fingers that
  fit, the width to match), after showing it in the preview. A sheet with such a device
  now ends the utility with 1 at every run until the count is set by hand; there is no way
  to say that a count is meant.
- The property form and the typed `xschem setprop` still bring a finger count typed above
  the range down, with their sentence (`devlim::judge`): there the designer is at the
  field. The check at load and at netlist time names it as before.
- Run on fixtures of the suite's own (python3), with the utility's record of earlier runs
  under the suite's scratch folder; never on a design's sheets.

## Open (the user's to decide)

1. **Every finger count that does not fit is left, a plain one too** (built; to confirm):
   the card's example is `nf=5e3`; the rule built is "more fingers than fit", however the
   count is written, as issue 2204 built "above the ceiling" for a series count. So the
   correction of before for a PLAIN count (`W=1000 nf=250` to `W=1010 nf=202`, shown in the
   preview and written by `--apply-all`) is no longer made. The other option: leave only a
   count that is not written as a plain whole number (`5e3`, `1e30`, `5000.4`), and go on
   bringing a plain count down; then `5e3` and `5000` get two answers, which is what issue
   2204 took away for a series count.
2. **Nothing of that device is written, another finding of it included** (built; to
   confirm): the card says "changes nothing of that device". Since the repair pass issue
   2204's series count follows the same rule (the batch's driver ruled one rule for both).
   The other option, for both counts: a size of the same device that does not depend on the
   count (its length) is still corrected.
3. **The exit status 1 for a sheet that only holds such a count** (built, as issue 2204's
   Open 1): the other way is to name it and end with 0.
