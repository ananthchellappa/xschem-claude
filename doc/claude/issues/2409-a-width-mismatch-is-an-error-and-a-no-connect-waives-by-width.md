# 2409 — A width mismatch is an error, and a no-connect waives by width

**STAMP:** `v1 claim=fixed tree=f99509eb3 stamped=2026-12-29 fix=taken open=1`

A load with a pin of five bits, `T[4:0]`, is wired to the net `LO`. The netlist puts all
five bits on `LO`, and nothing said that the sheet shows one net where five are taken.
Three unused bits of a bus, `T[7:5]`, are tapped to ONE plain no-connect: it silenced all
three, in File > Check and Save and at a netlist run.

Issue 2401 said a bundle that does not fit its pin as a warning, and passed over every
bundle whose width divides the pin's (one net on five bits, two nets on eight elements).
This issue replaces that rule, by the user's ruling.

(The title is the first cut's. By ruling R437 a no-connect of the wrong width is SAID, in
one line with its cure, and still waives the bits it sits on: see "The no-connect".)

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
| a pin of five bits on the net `LO` | `; the netlist connects all of them to LO. Make the net 5 wide: put this pin on a net of its own, with the label 5*LO` |
| eight resistors `RD[7..0]` on two nets `e[1..0]` | `; the nets repeat from the first, so RD5 gets e1. Make the net 8 wide, or 1 wide (every element then shares it)` |
| a pin `D[3..0]` of ONE element on two nets `d[1..0]` | `; the nets repeat from the first, so bit D1 of x4 gets d1. Make the net 4 wide` |
| `3*VCC` on four resistors | `; the netlist connects all of them to VCC. Make the net 4 wide, or 1 wide (every element then shares it)` |
| a pin of five bits on an unnamed net that a narrower pin is on too | `the unnamed net on it is as wide as the narrowest pin on it, 1; ... Make the pins on this net the same width` |
| a bus with no name from eight outputs to eight inputs, and a bus tap on it | ONE line, for the tap: `the bus this tap is on has no name, so the netlist writes it as ONE net (net1) and puts every bit of pin D[7:0] of xadc on it. Give the bus a label 8 wide` |

The lines issue 2401 already said (a bundle that runs out in the middle of the pin, a bundle
with nets left over) are `Error:` lines now, and their cure names the widths that are right
under this rule in place of `a width that divides`.

### A rail on a pin of several bits

A wire has one name. A source of one bit and a pin of five bits on ONE wire labelled `LO`
cannot both fit: the pin wants five nets, the source one. Renaming that one label `5*LO`
moves the error to the source (`pin p takes 1 net ... and its net 5*LO has 5; the netlist
connects it to LO. Make the net 1 wide: put this pin on a net of its own, with the label
LO`), and a label `5*LO` put on the pin while the wire still ends on it shorts the two
names. The cure is what the sentence says: the pin of five bits gets a net of its OWN (the
piece of wire that ties it to the source is taken away) and that net the label `5*LO`;
the source stays on `LO`. The netlist of the two drawings is the same, byte for byte.
Followed on a private display on 2026-12-29, on a copy of the fixture sheet: the wire piece
that ends on the pin selected with a click and removed with the Delete key, a label
`5*LO` placed on the pin. The width row goes. In that drawing the wire's one label sat on
the removed piece, so the source is then on a net with no name (`Pin p of VLO is
unconnected`) until it has its label again; the fixture `rail_ok` is the finished sheet.

### A bus tap on a bus with no name

A bus tap takes its bits BY NAME, and a wire with no label has none: the netlist writes
the whole bus as one net (`net1`), puts every bit of every bus pin on it, and the tapped
end on nets of its own (`net1[4]` ... `net1[0]`) that nothing else is on. That is ONE
error, said for the tap, with the cure that works: the bus gets a label as wide as its
pins. The pins on that net are not said beside it, and Check and Save does not repeat the
tap's warning `its bus end is on an unnamed net` (issue 2408) under its error. Where the
pins on the unnamed net are one bit wide the netlist is right and there is no error (the
warning stays).

## The no-connect

A no-connect (`type=noconn`) is as wide as the nets it sits on: `lnc[2:0]` on `T[7:5]`, a
plain one on a net of one. One of another width is said, in ONE line with its cure:

    Error: instance: lnc: width mismatch: the no-connect is 1 wide and its net T[7:5] has 3. Make the no-connect 3 wide: name it lnc[2:0]

It still waives every bit it sits on (ruling R437): no bit is said again, in Check and
Save or at a netlist run, and no answer of `xschem netlist` changes. A wrong no-connect
that is ALONE on a net gets that line beside what was always said of it (`Net sig has one
connection (lnc[2:0] p)`, `Warning: open net: sig`), nothing more.

On a net with no name the net is as wide as the narrowest pin on it, the no-connect among
them. A plain no-connect put straight on a pin of eight bits makes a net of ONE: the
no-connect fits that net, and the PIN is the error. Its line names the cure:

    Error: instance: xadc: width mismatch: pin D[7:0] takes 8 nets (1 element of 8 bits) and the unnamed net on it is as wide as the narrowest pin on it, 1; the netlist connects all of them to net1. Make the pins on this net the same width: the no-connect lnc1 on it is named lnc1[7:0]

That one is no matter of taste: the netlist puts the eight outputs on one net, `net1`.
Named `lnc1[7:0]`, the no-connect makes the net eight wide and nothing is said. The same
holds on a pin of a vector instance: a plain no-connect straight on the output `Q` of
`x2[3:0]` puts the four outputs on one net and is said for the pin, with the same cure
(`the no-connect lnq on it is named lnq[3:0]`). A vector whose elements share a net with
other pins (a rail, a resistor) is right, as the rule says.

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
named and write nothing but their lines; `erc_tap_on()` finds the tap of an unnamed bus
and `erc_plain_noconn_on()` the plain no-connect of an unnamed net. A no-connect is a pin
for the counts that `traverse_node_hash()` judges a net by, whatever its width.
`chksave::run` (`src/xschem.tcl`) leaves a tap's warning out where the tap has its error.

## What the tree's own sheets get

Every sheet git tracked at `f99509eb3` (997 sheet files) was netlisted in five formats
(SPICE, Verilog, VHDL, Spectre, tEDAx) by the code before the three issues and by this
one, and Check and Save was asked on each. Measured on 2026-12-29, after the repair pass:

- No netlist differs by a byte, in any format, on any sheet, and no answer of `xschem
  netlist` differs.
- THE PIN RULE: 30 error rows on 10 sheet files. 24 are the six pins of
  `logic/testbench.sch` (and its three copies) that issue 2401 said as warnings. Two are
  the 256 capacitors `C3[255:0]` of `sky130_tests/test_carry_lookahead` (and its copy
  under `sky130_tests_ase`) on the 32 nets `S2[31:0]`, a bundle that divides the pin.
  Four are new with the repair: `sky130_tests/adder_16bit`, `adder_32bit`, `adder_64bit`
  and `adder_256bit` put ONE plain no-connect straight on the carry output `COUT` of a
  vector of adders, and the netlist puts the carry outputs of all its elements on one
  net.
- THE NO-CONNECT RULE meets an idiom the tree's own sheets use: ONE plain no-connect on a
  whole bus, to waive every bit of it. Check and Save has a no-connect row on 18 sheet
  files, 49 rows: eleven sheets of `sky130A/xschem_libs/mips_cpu` (`alu`, `aludec`,
  `controller`, `datapath`, `dmem`, `imem`, `maindec`, `mips`, `regfile`, `sign_extend`,
  `top`), `examples/greycnt.sch` in its four copies (`l1` on `A[7:0]`) and
  `ngspice_verilog_cosim/sar_adc.sch` in its three (`l1` on `D[5..0]`). Each line is true
  by the rule (the no-connect is one wide, its net 3 to 32), and its cure is in the line
  (`name it l4[31:0]`). The bits stay waived: none of these sheets gets an `open net` or
  an `undriven node` line for them, and the Netlist button is what it was.
- Nothing in the drawing tells this idiom from the case the ruling was made for (a plain
  no-connect on the tapped bits `T[7:5]`): both are a no-connect of one on a net of
  several. No shipped sheet was edited.

## Limits

- A wrong no-connect ALONE on a net is `open net` at a netlist run and `Net sig has one
  connection` in Check and Save, as before, beside its width line.
- The cure `name it lnc[2:0]` is written for a no-connect with a plain name; for one that
  has a vector name already the line says the width only.
- On an unnamed net the pin's line names the first plain no-connect on that net; other
  narrow pins on it are not named.
- The tap's line is said once for a tap, with the first bus pin met on its unnamed net;
  the other pins on that net are not named. A vector of one-bit pins on that net shares
  it and is right.
- The tapped end of a tap on an unnamed bus is a net of its own in the netlist
  (`net1[4:0]`): a load on it is `undriven node` at a netlist run (issue 2408's count).
- A width that holds a parameter is not known when the sheet is checked: nothing is said.

## Open

1. The tree's own sheets that put ONE plain no-connect on a whole bus (above) show the
   no-connect's error row until their no-connects are named as wide as their buses. No
   shipped sheet was edited.

## Fenced by

`tests/headless/test_width_is_an_error_2409.tcl` (registered on both arms): the rail, the
unnamed net, the tap on a bus with no name and its cure, the no-connect by width in SPICE
and tEDAx, alone on a net and plain on a vector's pin, the agreement of Check and Save
with the netlist run, the answer of `xschem netlist`, the netlists and messages of the
code before (`tests/headless/fixtures/bus_bits_2407/gold`), the click, the report, the
Netlist button and the ERC window. `tests/headless/test_width_mismatch_2401.tcl` holds
the sentences on vector instances and bus pins, word for word, in four formats.
