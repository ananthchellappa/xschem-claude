# 2402 — A name used twice once the vector names are expanded is said, by the netlister and in one row of Check and Save

**STAMP:** `v1 claim=fixed tree=f99509eb3 stamped=2026-12-29 fix=taken open=8`

`RB[3..0]` is written into the netlist as `RB3`, `RB2`, `RB1`, `RB0`. A second instance
named `RB2` puts a second device of that name there, and so do `RC[1..0]` beside
`RC[3..0]`, and `rd1` beside `RD1` in a language that has no case. The netlister said
nothing for any of these, nor for two instances both written `R1`: the netlist held the two
devices and the simulator met them. Check and Save counted written names only (`Instance
name R1 is used 3 times`), so it saw none of the vector pairs and counted names that reach
no netlist (five things named `l1`: labels, two `noconn`, a title).

## What the user sees

One line of the netlister for the later of the two instances, at the first name they
share. Both instances are marked for the highlight by `xschem check_schematic` and by File >
Check and Save, and shown in its colour from the next redraw on; a netlist run draws them
in it as it ends and leaves no mark (issue 2401, `On the sheet`, holds the measurement; rows
C5 and C6 hold the marks):

    Error: instance: R1: name used twice: the netlist holds two devices named R1: this instance and another instance of the same name. Rename one of the two instances
    Error: instance: RB2: name used twice: the netlist holds two devices named RB2: this instance and element RB2 of instance RB[3..0]. Rename one of the two instances
    Error: instance: RC[1..0]: name used twice: the netlist holds two devices named RC1: element RC1 of this instance and element RC1 of instance RC[3..0]. Rename one of the two instances
    Error: instance: RD1: name used twice: the netlist holds RD1 and rd1, which SPICE takes for one name: this instance and instance rd1. Rename one of the two instances

It is in the ERC window, in `xschem netlist -messages`, in `xschem check_schematic`, and
File > Check and Save shows ONE error row for the pair; a click on it selects both
instances. Its old row `Instance name ... is used N times` is not shown beside it.

## The rule

* Every element of an expanded name is a name (`check_unique_names()` and `hash_names()`
  compare them so).
* Names are compared as the netlist writes them: a line made from `@spiceprefix@name`
  writes `M1` as `XM1`, which is no second `M1` beside a plain transistor of that name and
  IS a second `XM1` beside a device written `XM1` (`netlist_line_of_instance()` gives what
  the line puts in front of the name). Found on `bandgap.sch` of the sky130 examples, where
  a capacitor `c2` and a MiM capacitor `C2` are `c2` and `XC2` in the netlist.
* A pair that differs only in case is said for SPICE and VHDL, which take the two for one
  name. Verilog and Spectre tell `x1` from `X1`, and nothing is said there.
* Only an instance whose name is on a netlist line of the format in use is asked: labels,
  `noconn`, a title, a code block, an instance the format ignores may carry one name.
* The tEDAx netlist writes a vector name as it stands; nothing is said there.
* ONE instance whose name holds an element twice (`RA,RA`, `RC[1..0],RC1`, `RB,rb` in
  SPICE) puts two devices of that name into the netlist as well, and is said:
  `Error: instance: RA,RA: name used twice: the netlist holds two devices named RA: both are elements of this instance. Rename one of the two elements`.
* A device with `only_toplevel=true` in a block below the top is on no line there in SPICE
  and Spectre and is not asked there (issue 2401 holds the measurement).
* The netlister's answer is what it was: the line is an `Error:` line of the messages, the
  netlist is written, and the value `xschem netlist` answers and the colour of the Netlist
  button do not change. A sheet that netlisted and ran before does so now.

In Check and Save, a written name that several instances carry and that the netlister did
not name keeps its old row (`chksave::name_findings`).

## The netlist is what it was

`erc_duplicate_names()` writes nothing but its line. The 4985 netlists of the tree's 997
sheets are byte for byte what they were (issue 2401 holds the measurement).

The scan of those sheets found names that ARE used twice, left as drawn:
`xschem_library/examples/nand2.sch` and its three copies (`m1` and `m2`, each twice),
sheets of `xschem_library/gschem_import/` whose reference designators repeat,
`IHP_testcases.sch` of the ihp-sg13g2 examples (`x31` twice), and the test fixture
`tests/headless/fixtures/wvhier/wvhier_top.sch` (`X1` and `x1`, SPICE and VHDL).

## Fenced

`tests/headless/test_name_used_twice_2402.tcl`, on both arms of the regression: the six
kinds of pair and their sentences word for word, in SPICE, VHDL, Verilog, Spectre and
tEDAx (A); where it is said, that the netlister answers what it answered, that five
netlists are the bytes written before the line existed (fixtures
`tests/headless/fixtures/name_twice_2402/`), what a check, a netlist run and Check and Save
leave marked for the highlight (C); names that reach no netlist and names behind a prefix
(B); the rows of Check and Save and their click, also for two instances named `7` and for
two whose name holds the words of the width line (S); one instance that holds an element
twice (E); `only_toplevel` below the top in SPICE and Spectre and as the top (T); the cure
followed (K); the report on a display (D).

## Still open

1. The line says `Error:` and the netlister still answers as before. Whether a name used
   twice should turn the Netlist button red, as a missing symbol does, is not decided here.
2. A click on the row selects every instance that carries one of the two names, also one
   that reaches no netlist (a code block named `R1` beside two resistors `R1`).
3. The names found on the tree's own sheets (above) are as they were.
4. THREE instances of one name get two lines that both read `the netlist holds two
   devices named R1` (one for each later instance), and one row of Check and Save whose
   click selects all three.
5. The sentence writes an element as the sheet expands it (`x3[0]`); the Verilog netlist
   writes that element `x3_0` and the VHDL netlist `x3_X_0`.
6. An instance gets ONE line. One that holds an element three times (`RA,RA,RA`), or holds
   one twice and also meets an earlier instance (`RA` and then `RA,RA`), reads `two
   devices` where the netlist holds more than two; `RA,RA,RB,RB` gets one line, about `RA`.
7. An instance named `of the same name` is selected by the row of every pair of one name:
   the second instance of a row is looked up at the end of the sentence, which ends with
   those words for such a pair.
8. The mark on the sheet is weak: a netlist run does not keep it, and Check and Save does
   not draw it until the next redraw (issue 2401, Still open 8).
