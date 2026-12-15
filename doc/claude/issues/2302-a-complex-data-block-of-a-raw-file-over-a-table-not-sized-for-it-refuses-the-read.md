# 2302 — A complex data block of a raw file over a table that was not sized for it refuses the read

**STAMP:** `v1 claim=fixed tree=c4bfd38c0 stamped=2026-12-15 fix=taken open=1`

Found on 15 December 2026 by the review of the commit `fix(raw): a raw file's variable index is
checked before anything is stored at it`, which came to this tree from the private one. The fault
is older than that commit and stands on the code before it as well; the commit closes the stores
at a variable's index, this one closes the store of the block beside them. Built on the driver's
recommendation, under the user's standing delegation, as a commit of its own on top of that
commit; one card of the round's decisions page
(`raw-reader-a-complex-block-over-a-table-not-sized-for-it`), open for the user there. The
review's report and its hand-made files are in `/home/analog/gbs15/driver/verify14_X1.md` and
`/home/analog/gbs15/R14/X/`.

## What a user did and saw

Nothing a simulator writes takes this road: on 15 December 2026 the review read 231 real result
files of the stock ngspice and of the fork build, binary and ascii, and none reaches it. A file
made by hand or by another tool does. Two shapes:

- a header that says `Flags: complex` AFTER its `No. Variables:` line;
- a second dataset that says `Flags: complex` after its count, or with no count at all, behind a
  first dataset that was real.

Reading such a file with `xschem raw_read` ended the program with signal 11. Under valgrind: reads
past the read buffer and past the table of columns, then a write through a pointer taken from heap
text. A graph and the Waveforms window read through the same function; they were not driven.

## The cause

`read_dataset()` sizes the table where it reads the count: one column a variable for a real plot,
four for a complex one (magnitude, phase, real, imaginary). `read_raw_data_block()` stores the
block later, by the flag as it stands THEN: for a complex block it steps by four over the columns
and reads two values a step. Where the flag turned complex after the count was read, the table
holds one column a variable and the walk leaves it as soon as the count is no multiple of four.

## What it does now

`read_raw_data_block()` answers 0 for a complex block over a table whose count of columns is no
multiple of four, and says one line on stderr. Both callers already treat 0 as a malformed block:
a first dataset is not loaded (`xschem raw_read` answers 0, nothing is loaded), a later dataset is
dropped and the datasets before it are kept (`xschem raw_read` answers 1).

A file that says complex before its count, as every simulator does, always has a count of columns
that is a multiple of four (four times the file's count), so the guard cannot refuse it. Measured
on 15 December 2026: the 1697 reads of the review's 231 real files answer the same with and
without the guard, and the guard's line is printed in none of them.

Rows: `tests/headless/test_raw_complex_block_2302.tcl`, band CB (binary and ascii blocks, a first
and a second dataset, a control that reads a real AC file of three variables) and a valgrind row
over every file of the suite. Without the guard five rows of band CB and the valgrind row are
red (the child dies). The suite's band EX adds rows the review found missing for the index bound
of the commit this one sits on: index -1, the bound of a plot read as `ac` at a count where it is
not zero, and an index refused on the pass that takes noise totals. They pass with and without the
guard.

## Limits

- The guard is about memory, not meaning. A header that says complex after a count that IS a
  multiple of four is still read (control row CB7): the block is stored inside both arrays, and
  what the columns then hold is whatever the file's values give under the complex rule.
- `src/rawtovcd.c` is not touched: it converts a plot named `Transient Analysis` only and steps
  over every other plot.

## Open (the user's to decide)

1. **Refuse every header that says complex after its count**, instead of only the ones whose
   store would leave the table. It would turn the case of the first limit into a refusal with a
   sentence. Not built: no simulator writes such a header, and the narrow guard already leaves
   memory right.
