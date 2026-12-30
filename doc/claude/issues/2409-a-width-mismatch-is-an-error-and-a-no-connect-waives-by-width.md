# 2409 — A width mismatch is an error, and a no-connect waives by width

**STAMP:** `v1 claim=fixed tree=1cf98824e stamped=2026-12-29 fix=taken open=1`

A load with a pin of five bits, `T[4:0]`, is wired to the net `LO`. The netlist puts all
five bits on `LO`, and nothing said that the sheet shows one net where five are taken.
Three unused bits of a bus, `T[7:5]`, are tapped to ONE plain no-connect: it silenced all
three, in File > Check and Save and at a netlist run.

Issue 2401 said a bundle that does not fit its pin as a warning, and passed over every
bundle whose width divides the pin's (one net on five bits, two nets on eight elements).
This issue replaces that rule, by the user's ruling.

(By rulings R509 and R526 a no-connect of the wrong width is SAID, in one line with its
cure. In Check and Save it waives nothing: what floats under it is said beside the error.
At a netlist run it waives as it always did. See "The no-connect".)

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
| eight resistors `RD[7..0]` on two nets `e[1..0]` | `; the nets repeat from the first, so RD5 gets e1. Make the net 8 wide: put this pin on a net of its own, with the label 4*e[1..0]` |
| a pin `D[3..0]` of ONE element on two nets `d[1..0]` | `; the nets repeat from the first, so bit D1 of x4 gets d1. Make the net 4 wide: put this pin on a net of its own, with the label 2*d[1..0]` |
| `3*VCC` on four resistors | `; the netlist connects all of them to VCC. Make the net 4 wide: put this pin on a net of its own, with the label 4*VCC, or VCC (every element then shares it)` |
| a pin of five bits on a wire `a[7:0]` that eight outputs are on | `; the last 3 (a[2] to a[0]) are not connected to this pin. Make the net 5 wide: put this pin on a net of its own, with a label 5 wide` |
| a pin of five bits alone on the net `c[2:0]` | `; the nets repeat from the first, so bit T[1] of xload gets c[2]. Make the net 5 wide` |
| a pin of five bits on an unnamed net that a narrower pin is on too | `the unnamed net on it is as wide as the narrowest pin on it, 1; ... Make the pins on this net the same width` |
| a bus with no name from eight outputs to eight inputs, and a bus tap on it | a line for each of the two pins: `the bus on it has no name: with the bus tap ltap on it the netlist writes the bus as ONE net (net1) and connects all of them to it. Give the bus a label 8 wide` |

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
unconnected`) and nothing drives the pin's own net (`Input T[4:0] of xload is not driven
on this sheet (net LO)`): two warnings, until the source has its label again (typed by
hand on 2026-12-29 at both screen sizes: then no window, no error, no warning); the
fixture `rail_ok` is the finished sheet.

### A cure that works on a wire another pin is on (ruling R505)

The same holds for every width row: a new width of a wire that another pin is on only
moves the error to that pin. `sky130_tests/test_carry_lookahead` has 256 capacitors
`C3[255:0]` on the wire `S2[31:0]` that the pin `S[31:0]` of the adder is on: labelled
`8*S2[31:0]` the wire no longer fits the adder, labelled `S2` neither. So the cure the
line names is one of three, on a net with a name:

- the pin takes k times the nets of its net (the nets repeat whole; a rail is the case of
  one net): `put this pin on a net of its own, with the label 8*S2[31:0]`. The netlist is
  the same, and the sheet says what is meant. On a vector on a rail the line names the
  second right width too (`4*VCC, or VCC (every element then shares it)`).
- else, where the net is on no other pin: `Make the net 5 wide` (on a vector: `or 1 wide
  (every element then shares it)`), which is a new name for that net's label.
- else: `put this pin on a net of its own, with a label 5 wide`; for a pin of ONE net
  the line names the label, the first net of the bundle, which is the one the netlist
  hands the pin (`with the label a[7]`).

"On no other pin" is asked of the net's name: a label, a pin of the sheet and a bus tap
are not pins here. Rows `E2409-S1` to `E2409-S6` hold the three wordings, each cure
followed to the letter on a second fixture (`share_wire_own`, `share_left_own`,
`own_label_ok`), and what a new width of the shared wire does (`E2409-S3`).

### A bus tap on a bus with no name

A bus tap takes its bits BY NAME, and a wire with no label has none: the netlist writes
the whole bus as one net (`net1`), puts every bit of every bus pin on it, and the tapped
end on nets of its own (`net1[4]` ... `net1[0]`) that nothing else is on. Each PIN of
several bits on that bus has its error row (ruling R508, which changes R464: one row per
pin, as every other width row; a click selects the pin's instance), with the cure that
works: the bus gets a label as wide as the pin. The tap keeps its warning `its bus end is
on an unnamed net` (issue 2408) beside it. Where the pins on the unnamed net are one bit
wide the netlist is right and there is no error (the warning stays).

## The no-connect

A no-connect (`type=noconn`) is as wide as the nets it sits on: `lnc[2:0]` on `T[7:5]`, a
plain one on a net of one. One of another width is said, in ONE line with its cure:

    Error: instance: lnc: width mismatch: the no-connect is 1 wide and its net T[7:5] has 3. Make the no-connect 3 wide: name it lnc[2:0]

IN CHECK AND SAVE it waives NOTHING (ruling R509; the user's words: "One bussed
no-connect covers a bus if the width is correct"): the nets it sits on are counted
without it, so what floats under it is said beside the error: `Output D[7:5] of xadc
drives nothing (net T[7:5])` for the plain no-connect on three output bits.

AT A NETLIST RUN it waives as it always did (rulings R437 and R466, which R526 puts back
there): the line above is all that is said, no `open net` and no `undriven node` is added
for the bits under it, and no answer of `xschem netlist` changes. A sheet that netlisted
clean before netlists clean now (rows `E2409-K3`, `K7`, `K8`, `X1`). So under a no-connect
of the wrong width the two do not say one thing: Check and Save names the bits, the
netlist run does not (row `E2409-G1` holds both counts).

A wrong no-connect that is ALONE on a net gets its line beside what was always said of it
(`Net sig has one connection (lnc[2:0] p)`, `Warning: open net: sig`), nothing more.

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
named and write nothing but their lines; `erc_tap_on()` finds the tap of an unnamed bus,
`erc_plain_noconn_on()` the plain no-connect of an unnamed net and `erc_net_shared()`
whether a net is on another pin. A no-connect is a pin for the counts that
`traverse_node_hash()` (`src/node_hash.c`) judges a net by, whatever its width. Only
`chksave::run` (`src/xschem.tcl`) reads the no-connect's width line and hands such
no-connects to `chksave::connectivity_findings`, which leaves them out of its count.

## What the tree's own sheets get

Every sheet git tracks was netlisted in five formats (SPICE, Verilog, VHDL, Spectre,
tEDAx) by the program before the three issues and by this one, and Check and Save was
asked on each (the builder's records hold the counts; none is repeated here).

- No netlist differs by a byte, in any format, on any sheet, and no answer of `xschem
  netlist` differs.
- THE PIN RULE. The six pins of `logic/testbench.sch` (and its copies) that issue 2401
  said as warnings are errors. The capacitors `C3[255:0]` of
  `sky130_tests/test_carry_lookahead` (and its copy under `sky130_tests_ase`) are on the
  nets `S2[31:0]`, a bundle that divides the pin. `sky130_tests/adder_16bit`,
  `adder_32bit`, `adder_64bit` and `adder_256bit` put ONE plain no-connect straight on
  the carry output `COUT` of a vector of adders, and the netlist puts the carry outputs
  of all its elements on one net: these rows are TRUE and stay (ruling R490); the sheets
  are a library's own and are not edited here. The cures are the ones ruling R505 asks:
  for the capacitors a net of their own with the label `8*S2[31:0]`; for the pins `d` of
  the testbench's bridges, whose nets other pins are on, a net of their own with the first
  net of the bundle; the pins `s`, whose nets are on no other pin, keep `Make the net 1
  wide`.
- THE NO-CONNECT RULE meets an idiom the tree's own sheets use: ONE plain no-connect on a
  whole bus, to waive every bit of it: the sheets of `sky130A/xschem_libs/mips_cpu`
  (`alu`, `aludec`, `controller`, `datapath`, `dmem`, `imem`, `maindec`, `mips`,
  `regfile`, `sign_extend`, `top`), `examples/greycnt.sch` and its copies (`l1` on
  `A[7:0]`) and `ngspice_verilog_cosim/sar_adc.sch` and its copies (`l1` on `D[5..0]`).
  Each has the no-connect's row, true by the rule, with its cure in the line (`name it
  l4[31:0]`). At a netlist run the bits stay waived (ruling R526): none of these sheets
  gets an `open net` or an `undriven node` line for them, and the Netlist button is what
  it was. In Check and Save the no-connect waives nothing there (ruling R509), which
  adds a warning only for a bit that ONE pin is on (`mips_cpu/top`: outputs of
  `xmips_inst` drive nothing; `greycnt`: `Net A[0] has one connection (x6 B)`); a bit
  that two pins or more are on is not looked at there (issue 2407, Limits).
- Nothing in the drawing tells this idiom from the case the ruling was made for (a plain
  no-connect on the tapped bits `T[7:5]`): both are a no-connect of one on a net of
  several. No shipped sheet was edited.

## Limits

- A wrong no-connect ALONE on a net is `open net` at a netlist run and `Net sig has one
  connection` in Check and Save, as before, beside its width line.
- Under a no-connect of the wrong width Check and Save names the bits that float and a
  netlist run does not (rulings R509 and R526): inputs under it that nothing drives are
  no `undriven node`, as before the issue.
- The cure `name it lnc[2:0]` is written for a no-connect with a plain name; for one that
  has a vector name already the line says the width only.
- On an unnamed net the pin's line names the first plain no-connect on that net; other
  narrow pins on it are not named.
- On a bus with no name that a tap is on, every pin of several bits has its own line;
  a vector of one-bit pins on that net shares it and is right.
- The cure `put this pin on a net of its own, with a label 5 wide` names no label where
  the pin takes more than one net; `Make the net 5 wide` (a net on no other pin) is
  followed on every label that names that net.
- Whether a net is on another pin is asked of the net's NAME: two wires that carry one
  label are one net here, and a pin with a label of its own whose name another pin's
  label has too is told to get a net of its own (its label is the thing to change).
- The tapped end of a tap on an unnamed bus is a net of its own in the netlist
  (`net1[4:0]`): a load on it is `undriven node` at a netlist run (issue 2408's count).
- A width that holds a parameter is not known when the sheet is checked: nothing is said.
  That holds for a single range (`a[N:0]`, which the parser refuses) and, by ruling R537,
  for a LIST with such a piece (`a,b[N:0],c,d`, `a[1:0],b[N:0]`), for which the parser
  answers the count of the pieces it could read: that count was taken as the net's width
  and gave a false row with a wrong cure. A multiplier that is a word (`n*VCC`) counts
  as a parameter too. Row `E2409-S7`.

## Open

1. The tree's own sheets that put ONE plain no-connect on a whole bus (above) show the
   no-connect's error row until their no-connects are named as wide as their buses. No
   shipped sheet was edited.

## Fenced by

`tests/headless/test_width_is_an_error_2409.tcl` (registered on both arms): the rail, the
unnamed net, the cure on a shared wire, the tap on a bus with no name and its cure, the no-connect by width in SPICE
and tEDAx, alone on a net and plain on a vector's pin, the agreement of Check and Save
with the netlist run, the answer of `xschem netlist`, the netlists and messages of the
code before (`tests/headless/fixtures/bus_bits_2407/gold`), the click, the report, the
Netlist button and the ERC window. `tests/headless/test_width_mismatch_2401.tcl` holds
the sentences on vector instances and bus pins, word for word, in four formats.
