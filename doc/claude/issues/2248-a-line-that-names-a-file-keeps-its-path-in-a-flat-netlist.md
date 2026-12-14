# 2248 — A line that names a file keeps its path in a flat netlist

**STAMP:** `v1 claim=fixed tree=65bafd674 stamped=2026-12-13 fix=taken open=1`

Item A of the third batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. The card is
`older-a-lib-line-that-begins-with-a-blank-gets-its-path-in-capitals-in-the-flat-netlist`, option
`build`: a decision the driver took on the live page of decisions under the user's words of 11
December 2026 ("keep following your recommendation on any decision point"); the user can overrule
it. It was first written down as Open 4 of issue 2175 (the second reader saw it on two sheets of
`sky130A`) and measured by the look `/home/analog/gbs15/driver/look13_LA.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R14-A-fix.md`, section "Part 2". Suite:
`tests/headless/test_flat_netlist_lib_line_keeps_path_2248.tcl`. Probes and logs:
`/home/analog/gbs15/R14/A/p2/`.

## What a user did and saw

A sheet with one resistor whose value is `{RV}`, a 1 mA source into it, and a code block that
names a file of models; the file sets `RV` to 2k, so the node stands at 2 V. The line in the code
block is typed with one blank ahead of it, as the lines of an indented block are:
` .lib /home/me/Models/Corner.lib tt`.

1. `Netlist`: the netlist has the line as it was typed, and the simulator answers 2.
2. Options > `Netlist format / Symbol mode` > tick `Flat netlist`. `Netlist` again. The line is now
   ` .LIB /HOME/ME/MODELS/CORNER.LIB TT`: the path is in capitals. Both simulators refuse the file
   (`Could not find library file /HOME/ME/MODELS/CORNER.LIB`), and xschem said nothing.
3. The same with a tab ahead of the line, with `.include` written with a blank or a tab ahead of
   it, and with EVERY line written in the short form `.inc`, at the first character of the line
   too.

With `.lib` or `.include` at the first character of the line the path was kept. The look measured
six such sheets: four of the six flat netlists were refused by the stock ngspice and by the
user's build, all six hierarchical netlists were right.

**Nobody has to type the blank.** The usual models block of a `sky130A` bench is a code block
with `format="tcleval( @value )"` and a value whose first line is the `.lib` line: the blank
behind the bracket of the format lands ahead of that first line. So the tree's own sheets `LACG`
and `test_ff` (`sky130A/xschem_libs/sky130_tests/`) got ` .LIB /.../SKY130A/MODELS/...` in their
flat netlist (the second reader of issue 2175 saw it there), and so does any bench made the same
way.

## The cause

The flat netlist is the hierarchical one piped through `src/flatten.awk` (proc `netlist`,
`src/xschem.tcl`). Its main rule puts every line outside a control block in capitals, but for a
line that names a file. The test for such a line began at the first character of the line
(`^(\.INCLUDE|\.LIB|\.WRITE| *WRITE)`) and did not know `.inc`. It is upstream's.

## What it does now

The test of the main rule takes the blanks and tabs ahead of the card's word, and goes by the
beginning of that word: a line whose first word begins `.inc` or `.lib`, in any case (`.include`,
`.inc`, `.incl`, `.lib`, and every other such word, because both simulators read each of them as
an include or a lib line), stays as it was written, path and all. So the flat netlist of a sheet names the same files as its hierarchical
netlist. The line stays in its place and keeps the blanks ahead of it; the line breaker
(`src/break.awk`) does not fold it.

Every other line is put in capitals as before, also where it begins with a blank or a tab.

Measured on this code (13 December 2026; `look3.sh`, `run_look2.sh`, `bytes2.sh`, `cmp2.py` and
`nb.sh` in the probe folder):

- the look's six sheets (the `.lib`, `.include` or `.inc` line at the first character of the
  line, with a blank, with a tab), each flat netlist on the stock ngspice and on the user's
  build: six of six answer 2. With the step as it was, four of the six were refused by both
  (`.lib` with a blank, `.lib` with a tab, `.include` with a blank, `.inc`);
- in the user's form (the workarea's start line, off screen at 1366x768 and at 1920x1080) the
  tree's bench `LACG`: the flat netlist has
  ` .lib <the tree>/sky130A/models/libs.tech/combined/sky130.lib.spice tt`, the line the
  hierarchical netlist has; nothing is said, and the sheet is not marked changed;
- the 403 netlist texts kept for issue 2247, through the step as it was and as it is, under
  `gawk` and under `mawk`: four differ by this issue, each in one line: the `.lib` line of
  `LACG` and of `test_ff` (two kept copies of each), which now has its path as written. No
  `.write` line is among the 403.

## Limits

- **`.write` and `write` lines with blanks or tabs ahead of them keep their case too** (they
  stood in the same test: `.write` only at the first character, `write` after blanks but not after
  a tab). The card names `.lib`, `.include` and `.inc`; these two are siblings of the same test
  and were taken with them. To undo: Open 1.
- **The first word is taken by its beginning**: `.inc`, `.lib`, and `.write` and `write` as
  before. A shorter word (`.in`, `.ic`, `.li`) is no such line and is put in capitals as always.
  Measured (13 December 2026, both simulators; `run3.sh` in `/home/analog/gbs15/R14/A/w1/` and
  the closing reader's `/home/analog/gbs15/R14/Av/c2/w1/w3/`): every first word that begins
  `.inc` is read as an include line (15 spellings, `.incx`, `.includes`, `.inc2` and `.incfile`
  among them; `.i` and `.in` are not), and every first word that begins `.lib` as a lib line
  (`.libx`, `.library`, `.lib2`; `.l` and `.li` are not). A word like `.incfile=3`, with no
  file behind it, is an include line with no file to both simulators (refused, hierarchical
  and flat); the flat netlist now keeps its case.
- The two tests that keep such a line out of the sentence of issue 2247 (its words are a
  path) go by the same beginnings.
- **A path on any other line is put in capitals as before**: `file="..."` of a PWL source or of
  a `.model`, a file a code block names by another card. Only a control block (left as it is,
  whole) and the lines above are spared.
  Measured: `v1 n 0 pwl file="/a/Data/Wave.txt"` comes out as
  `V1 N 0 PWL FILE="/A/DATA/WAVE.TXT"`.
- **A path written in single quotes or braces with a blank inside loses the blank**, as before
  (`trim_quoted_spaces()` works on every line). Measured: ` .lib '/a/My Models/C.lib' tt` comes
  out as ` .lib '/a/MyModels/C.lib' tt`; in double quotes the blank stays.
- **A continuation line is put in capitals before it is joined**, as before: ` .lib
  /a/Models/C.lib` continued by `+ tt` comes out as ` .lib /a/Models/C.lib  TT`, and a path
  written on a `+` line would be in capitals.
- Nothing is said about these lines (the sentence of issue 2247 does not look at a line that
  names a file: its words are a path).
- Only the SPICE netlist is made flat by this step. Xyce uses the same step: read, not run. Not
  on Windows.

## Open

1. **The two siblings** (`.write`, `write` with blanks or tabs ahead): kept as built, or only the
   three cards the card names? The user's to say. To undo: take `\.WRITE|WRITE` out of the group
   behind `^[ \t]*` in the main rule of `src/flatten.awk` and give the old alternatives back
   (`^\.WRITE` and `^ *WRITE`).
2. ~~Any other first word that begins `.inc` (`.incx /a/Models/x.inc`): both simulators read
   it as an include line, the step puts its path in capitals.~~ Built as ONE pattern (the
   driver's ruling on the closing read, with the reader's figures: Limits): `\.INC` and `\.LIB`
   by their beginning, in the main rule's test and in the two tests of the sentence.

## Checks

`tests/headless/test_flat_netlist_lib_line_keeps_path_2248.tcl`, registered on both arms. Every
run of the step stands under `timeout`. Rows K: one deck for each way the line is written (at the
first character, one blank, three blanks, a tab, `.include` the same, `.inc`, `.incl`, `.inclu`,
`.includ`, other words that begin `.inc` or `.lib` (`.incx`, `.inc2`, `.incfile`, `.includes`,
`.library`), the card's word in capitals or mixed case), with `awk` and with `mawk`: the flat netlist has the line as written,
once, and the device lines in capitals; the other lines with a blank or a tab ahead are in
capitals as always, a shorter first word too (`.in`, `.ic`, `.li`: row K12); inside a block
placed twice each place has its line and nothing is said, also for `.incx`, `.inc2` and `.libx`
(K24), and a path through a folder named like a `.param` name that two blocks set is no reader
of that name (K25); all
three steps on a path longer than the line breaker's limit. Rows S1 and S2: ngspice reads the file
the flat netlist names, by a `.lib` line and by an `.incl` line with a blank ahead (skipped where
no ngspice is on the PATH). Row P1: proc `netlist` itself. Rows
N1 and N2: a sheet made in the scratch folder, by `xschem netlist`, flat and hierarchical: the
same three lines.
