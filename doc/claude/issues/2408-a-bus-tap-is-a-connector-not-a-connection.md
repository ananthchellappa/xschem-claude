# 2408 — A bus tap is a connector, not a connection

**STAMP:** `v1 claim=fixed tree=1cf98824e stamped=2026-12-29 fix=taken open=3`

A converter drives a bus of eight, `T[7:0]`. A bus tap `[4:0]` takes five of them to a
load. The three bits `T[7:5]` drive nothing, and neither File > Check and Save nor a
netlist run said so. The same sheet with the load connected by the name `T[4:0]`, no
tap, gets `Warning: open net: T[5]`, `T[6]`, `T[7]` at a netlist run.

## Cause

A bus tap (a symbol of `type=bus_tap`, `devices/bus_tap.sym`) has two pins: `bus`, on
the bus, and `tap`, on the bits it takes. Both were counted as pins of the nets they
stand on. Every bit of a tapped bus had one connection more than it has pins, and the
tapped bits two: no bit of the bus could be seen to have one connection.

## What the user sees now

Neither end of a tap counts, in File > Check and Save and in the `open net` and
`undriven node` lines of a netlist run. The two say one thing of a sheet:

| sheet | File > Check and Save | netlist run |
|---|---|---|
| eight outputs on `T[7:0]`, a tap `[4:0]` to a load | `WARNING: Output D[7:5] of xadc drives nothing (net T[7:5])` | `Warning: open net: T[5]`, `T[6]`, `T[7]` |
| the same, the load connected by the name `T[4:0]` | the same line | the same three lines |
| a bus `U[4:0]` that no pin drives, a tap to a load | `WARNING: Input T[4:0] of xload is not driven on this sheet (net U[4:0])` | `Error: undriven node: U[0]` to `U[4]` |
| the unused bits tapped to a no-connect of their width | nothing | nothing |

A tap that taps nothing has two lines of its own in Check and Save, both warnings; a
click on either selects the tap:

    Bus tap ltap: its tapped end connects to nothing
    Bus tap ltap: its bus end is on an unnamed net

The first is said where no wire and no pin is at the tap's `tap` end. The second is
said where the tap's `bus` end stands on a net with no name: the bits it would take
have no name to be taken from, and the netlist then writes a net of one for whatever
is wired there (a load's five inputs on one unnamed net). Where a pin of several bits is
on that net the netlist is wrong, and that PIN has an ERROR row beside this warning, with
the cure in it (`Give the bus a label 5 wide`: issue 2409, ruling R508; a click on it
selects the pin's instance, a click on the warning the tap); where only pins of one bit
are, the netlist is right and the warning is all that is said.

## The rule

- Check and Save: `chksave::connectivity_findings` (`src/xschem.tcl`) does not count the
  pins of an instance whose symbol is of type `bus_tap`, and gives each tap its two
  questions. The tapped end is the tap's first pin and the bus end its second, as the
  netlister reads them (`instcheck()`, `src/netlist.c`).
- The netlist run: `traverse_node_hash()` (`src/node_hash.c`) takes the pins of bus taps
  off a net's counts before it judges the net (`tap_pins_count()` counts them for every
  net, by direction). The node table itself is as it was.
- A net that ONLY taps are on is judged as it always was, by all its pins: there is no
  pin to say anything of. The tapped end of a tap that leads nowhere is still `open
  net`; a bus that two taps and nothing else are on is still not said.

No netlist changes by a byte: the counts are read by the messages only.

## What the tree's own sheets get

Every sheet git tracks was netlisted in five formats (SPICE, Verilog, VHDL, Spectre,
tEDAx) by the code before and by this one, and Check and Save was asked on each.

On the code of this issue against the program before it:

- No netlist differs by a byte, in any format, on any sheet.
- No sheet gets a new `Error: undriven node`.
- These example sheets get new `Warning: open net` lines, the same in each format and in
  each of the copies of the example library the tree carries
  (`xschem_library/examples/` and its three sisters):

  | sheet | new `open net` lines | what is on the net beside taps |
  |---|---|---|
  | `greycnt.sch` | `C[0]` | the output `Z` of `x13`, and nothing reads it |
  | `test_bus_tap.sch` | `DIN0`, `DIN1` to `DIN4`, `DIN5`, `CK`, `ENAB`, `ADD[0]`, `ADD[2]`, `ADD[3]` | one end of one resistor each (`R12`, `R11[3:0]`, `R13`, `R16`, `R14`, `R15[3:0]`) |
  | `0_examples_top.sch` | the lines of `test_bus_tap.sch`, which it holds, and `BUS[2]` | the one pin of the label shower `r1` |

Each line is true: the net has ONE pin of a device, and everything else on it is a
tap. `ADD[1]` of `test_bus_tap.sch`, where two resistors meet behind two taps, gets no
line. These are sheets that show what a tap is, with a resistor hung on each tapped
bit and no driver anywhere; the lines say exactly that. Check and Save says the same
nets on the same sheets (`Net DIN[4..1] has one connection (R11[3:0] P)` and its
sisters), one line a pin.

No shipped sheet was edited. Nothing in these sheets tells a tap "meant as an
illustration" from a tap whose bits are left alone by mistake: both are one pin on a
net, and the line is a warning in both.

## Limits

- A net with two pins or more is judged as before: two loads on a tapped bus that
  nothing drives are `undriven node` at a netlist run and nothing in Check and Save
  (it looks at bits with ONE connection: issue 2407).
- A tap on a bus with no name: the netlist run judges the unnamed net of the bus end
  without the tap, as every other net, but the name it had first given the tapped
  end's own wire can keep a count of the tap. Check and Save says `its bus end is on an
  unnamed net` for every such tap, beside the width error of each pin of several bits
  on that net (issue 2409). The tapped
  end of such a tap is a net of its own in the netlist (`net1[4]` ... `net1[0]`): a
  load on it is `undriven node` at a netlist run, which is true of the netlist as
  written, and the answer of `xschem netlist` is then 1 (ruling R493: as it is; no
  sheet of the tree has this shape).
- A tap that the format in use ignores (`spice_ignore=true` and its sisters) was never
  counted and is not looked at.
- `its tapped end connects to nothing` goes by the place of the tap's pin: a wire that
  ends there and leads nowhere counts as something.
- The symbols `bus_connect.sym` and `bus_connect_nolab.sym` are not bus taps (their
  types are `label` and `show_label`); nothing changes for them.

## Open

1. The two tap lines are said by Check and Save only. A netlist run says `open net`
   for the tapped end of a tap on an unnamed bus, as before, and nothing of a tapped
   end that leads nowhere on a named bus beyond the bits that are then left alone.
   Whether the netlister should say the two lines too is yours.
2. `Error: undriven node` is an error of the netlister (the ERC window comes up and
   the Netlist button turns red): a tapped bus that only inputs are on now gets it,
   where the tap hid it. True, but new on a sheet that netlisted without a word.
3. Whether a net that only taps are on should be said at all (today: as before).

## Fenced by

`tests/headless/test_bus_tap_is_a_connector_2408.tcl` (registered on both arms), over
the sheets of `tests/headless/fixtures/bus_bits_2407/` and the netlists and messages
the code before wrote for them (`gold/`).
