# 2409 — A width mismatch is an error, and a no-connect waives by width

**STAMP:** `v1 claim=fixed tree=f99509eb3 stamped=2026-12-29 fix=taken open=6`

A load with a pin of five bits, `T[4:0]`, is wired to the net `LO`. The netlist puts all
five bits on `LO`, and nothing said that the sheet shows one net where five are taken.
Three unused bits of a bus, `T[7:5]`, are tapped to ONE plain no-connect: it silenced all
three, in File > Check and Save and at a netlist run.

Issue 2401 said a bundle that does not fit its pin as a warning, and passed over every
bundle whose width divides the pin's (one net on five bits, two nets on eight elements).
This issue replaces that rule, by the user's ruling.

## The rule

A pin takes T nets: the elements of its instance times its own bits. The net on it has W.
RIGHT are only:

- W equal to T: a net for every bit of every element;
- on a vector instance, W equal to the pin's own bits: every element shares the bundle
  (one net `VCC` on the four elements of `RA[3..0]`; four nets on two elements of a pin
  `D[3..0]`).

Everything else is an error, on a named net as on an unnamed one: a line of the netlister
that begins `Error: instance: <name>: width mismatch:`, and an ERROR row of File > Check
and Save whose click selects the instance.

| on the sheet | the line ends |
|---|---|
| a pin of five bits on the net `LO` | `; the netlist connects all of them to LO. Make the net 5 wide: give this pin a label of its own, 5*LO` |
| eight resistors `RD[7..0]` on two nets `e[1..0]` | `; the nets repeat from the first, so RD5 gets e1. Make the net 8 wide, or 1 wide (every element then shares it)` |
| a pin `D[3..0]` of ONE element on two nets `d[1..0]` | `; the nets repeat from the first, so bit D1 of x4 gets d1. Make the net 4 wide` |
| `3*VCC` on four resistors | `; the netlist connects all of them to VCC. Make the net 4 wide, or 1 wide (every element then shares it)` |
| a pin of five bits on an unnamed net that a narrower pin is on too | `the unnamed net on it is as wide as the narrowest pin on it, 1; ... Make the pins on this net the same width` |

The lines issue 2401 already said (a bundle that runs out in the middle of the pin, a bundle
with nets left over) are `Error:` lines now, and their cure names the widths that are right
under this rule in place of `a width that divides`.

### A rail on a pin of several bits

A wire has one name. A source of one bit and a pin of five bits on ONE wire labelled `LO`
cannot both fit: the pin wants five nets, the source one. Renaming that one label `5*LO`
moves the error to the source (`pin p takes 1 net ... and its net 5*LO has 5; the netlist
connects it to LO. Make the net 1 wide: give this pin a label of its own, LO`). The cure
is what the sentence says: the pin of five bits gets a label of its own, `5*LO`, and is
not wired to the source; the source stays on `LO`. The netlist of the two drawings is the
same, byte for byte.

## The no-connect

A no-connect (`type=noconn`) waives the nets it sits on only when it is as wide as they
are: `lnc[2:0]` on `T[7:5]`, a plain one on a net of one. One of another width waives
nothing, and is said:

    Error: instance: lnc: width mismatch: the no-connect is 1 wide and its net T[7:5] has 3; it waives nothing. Make the no-connect 3 wide: name it lnc[2:0]

The nets it sat on are then judged without it: `Warning: open net: T[5]`, `T[6]`, `T[7]`
at a netlist run, `Output D[7:5] of xadc drives nothing (net T[7:5])` in Check and Save.

On a net with no name the net is as wide as the narrowest pin on it, the no-connect among
them. A plain no-connect put straight on a pin of eight bits makes a net of ONE: the
no-connect fits that net, and the PIN is the error. Its line names the cure:

    Error: instance: xadc: width mismatch: pin D[7:0] takes 8 nets (1 element of 8 bits) and the unnamed net on it is as wide as the narrowest pin on it, 1; the netlist connects all of them to net1. Make the pins on this net the same width: the no-connect lnc1 on it is named lnc1[7:0]

That one is no matter of taste: the netlist puts the eight outputs on one net, `net1`.
Named `lnc1[7:0]`, the no-connect makes the net eight wide and nothing is said.

The no-connect is asked in every format, the tEDAx netlist too (which is passed over for
the pins: it expands no instance name). A no-connect whose width is not known (a range
with a parameter, a name that does not parse) waives as it always did.

## What `Error` means here (ruling R408: measured, not built)

The line begins `Error:` and its row in Check and Save is an ERROR. It is NOT counted
among the netlister's errors: `xschem netlist` answers what it answered, the Netlist
button stays green and the ERC window stays down for it alone (rows `E2409-X1`,
`E2409-D3`). What would change if it were counted was measured on a private display with a
build that counts it, against this one:

| door | as built | if the width lines counted |
|---|---|---|
| the answer of `xschem netlist` | 0 | 1 |
| the Netlist button | green | red |
| the ERC window after the button Netlist (`xschem netlist -erc`) | stays down | comes up |
| the editor's Simulate | starts the simulator | starts the simulator: it reads neither the answer nor the button |
| an ASE-L run (`ase::run`) | writes the netlist and goes on to the deck | the same: it reads no answer of the netlister; the editor's Netlist button turns red behind it |

The netlist file is written in both. A sheet that already has an error the netlister
counts (`undriven node`) shows no difference.

## The netlist is what it was

`erc_width_mismatch()` and `erc_noconn()` (`src/netlist.c`) read what the netlister has
named and write nothing but their lines; `tap_pins_count()` (`src/node_hash.c`) takes the
pin of a no-connect that does not fit off the counts that `traverse_node_hash()` judges a
net by, as it takes a bus tap's (issue 2408); `chksave::run` (`src/xschem.tcl`) hands the
instances the width lines name to `chksave::connectivity_findings`, which does not count a
no-connect among them. `noconn_waives_nothing()` is the one judge of a no-connect, for the
line and for the counts.

## What the tree's own sheets get

Every sheet git tracks was netlisted in five formats (SPICE, Verilog, VHDL, Spectre,
tEDAx) by the code before the three issues (`f99509eb3`) and by this one, and Check and
Save was asked on each. Measured on 2026-12-29:

- No netlist differs by a byte, in any format, on any sheet.
- THE PIN RULE adds little. The six pins of `logic/testbench.sch` (and its three copies)
  that issue 2401 said as warnings are errors now, and one line is new: the 256 capacitors
  `C3[255:0]` of `sky130_tests/test_carry_lookahead` (and its copy under
  `sky130_tests_ase`) on the 32 nets `S2[31:0]`, a bundle that divides the pin.
- THE NO-CONNECT RULE meets an idiom the tree's own sheets use: ONE plain no-connect on a
  whole bus, to waive every bit of it. Check and Save has a no-connect row on 18 sheet
  files: eleven sheets of `sky130A/xschem_libs/mips_cpu` (`alu`, `aludec`, `controller`,
  `datapath`, `dmem`, `imem`, `maindec`, `mips`, `regfile`, `sign_extend`, `top`),
  `examples/greycnt.sch` in its four copies (`l1` on `A[7:0]`) and
  `ngspice_verilog_cosim/sar_adc.sch` in its three (`l1` on `D[5..0]`). Each line is true
  by the rule (the no-connect is one wide, its net 3 to 32), and its cure is in the line
  (`name it l4[31:0]`).
- What follows from it at a netlist run is large, because the netlister speaks bit by
  bit: every bit such a no-connect waived is said again, `Warning: open net` where one
  pin is on it and `Error: undriven node` where only inputs are (the outputs of a block
  written in Verilog, the inputs of `greycnt`). One SPICE netlist of the `mips_cpu` top
  holds 42 width lines, 456 `open net` and 392 `undriven node` lines that it did not hold.
  `undriven node` is an error the netlister counts: the answer of `xschem netlist` goes
  from 0 to 1 (red Netlist button, ERC window) on 22 sheet files, those above and the
  test benches that hold them (`mips_cpu/tb`, `tb_sar_adc`).
- Nothing in the drawing tells this idiom from the case the ruling was made for (a plain
  no-connect on the tapped bits `T[7:5]`): both are a no-connect of one on a net of
  several. No shipped sheet was edited.


## Limits

- A wrong no-connect ALONE on a net (nothing else but taps) is still `open net` at a
  netlist run, as before, and its width line is the only row in Check and Save.
- Check and Save knows a no-connect that does not fit by its NAME in the netlister's line:
  two no-connects that carry one name are both left out of the count when one does not
  fit.
- The cure `name it lnc[2:0]` is written for a no-connect with a plain name; for one that
  has a vector name already the line says the width only.
- On an unnamed net the pin's line names the first plain no-connect on that net; other
  narrow pins on it are not named.
- A width that holds a parameter is not known when the sheet is checked: nothing is said.

## Open

1. The tree's own sheets (above): as ruled, 18 sheet files show the no-connect's error
   and 22 turn the Netlist button red, until their no-connects are named as wide as
   their buses. The other ways are a no-connect that is said and still waives (the line
   stays, the bits are not said again, no answer changes), or the shipped sheets
   corrected. Not decided here.
2. R408: whether these lines, and the `name used twice` lines of issue 2402, count as
   errors of the netlister (the table above; the sheets of the tree it would show on are
   in the builder's report).
3. A plain no-connect on a bus pin with no label between is the customary way to leave a
   bus unused. It is now an error on the pin (true: the netlist shorts the bits), with the
   cure in the line. Whether that reads as a no-connect's error or the pin's is yours.
4. `Error: undriven node` is said for inputs that a no-connect of another width used to
   waive; that one IS counted by the netlister (red button, ERC window).
5. The rail's cure asks for a second label. A rail on a bus pin could be let through as
   right (W of one on any pin); the ruling says it is written `5*LO`.
6. The sentence for an unnamed net says `Make the pins on this net the same width` and
   names a no-connect; a tap's tapped end on an unnamed bus is the other usual cause and
   has its own line in Check and Save (issue 2408).

## Fenced by

`tests/headless/test_width_is_an_error_2409.tcl` (registered on both arms): the rail, the
unnamed net, the no-connect by width in SPICE and tEDAx, the agreement of Check and Save
with the netlist run, the answer of `xschem netlist`, the netlists and messages of the
code before (`tests/headless/fixtures/bus_bits_2407/gold`), the click, the report, the
Netlist button and the ERC window. `tests/headless/test_width_mismatch_2401.tcl` holds
the sentences on vector instances and bus pins, word for word, in four formats.
