# 2407 — File > Check and Save says the bits of a bus that are left alone

**STAMP:** `v1 claim=fixed tree=f99509eb3 stamped=2026-12-29 fix=taken open=3`

A converter drives a bus of eight, `T[7:0]`, and a load takes five of them, `T[4:0]`. The
three bits `T[7:5]` drive nothing. File > Check and Save said nothing about them: it
counted the connections of a net under the net's own spelling and did not count a
bus-like name at all. On the same sheet with the load's pin on the bundle `5*LO` it said
`Net LO has one connection (VLO p)` of a net with two; and beside a vector `RA[3..0]`
on `a[3..0]` it said `Net a2 has one connection (R5 P)` although the element RA2 is on
`a2` too.

## What the user sees now

Check and Save counts the connections of every bit. A bit with ONE connection is a
finding: one line for its pin, the bits written as ranges, worded by what the pin is.

    WARNING: Output D[7:5] of xadc drives nothing (net T[7:5])
    ERROR: Input T[4:2] of xload2 is not driven (net V[4:2])
    WARNING: Net N[3:2] has one connection (x1 A[3:2])

- An OUTPUT of a bus that drives nothing is a warning. On no net at all the line ends
  after `drives nothing`.
- An INPUT of a bus that nothing drives is an ERROR: the netlist hands the simulator
  an input that nothing sets. The sheet is saved all the same (Check and Save never
  holds a save back), and the status line counts it: `Check and Save: 2 errors, 2
  warnings, saved`.
- Every other pin is said in the two sentences this check always had, with its bits:
  `Net N[3:2] has one connection (x1 A[3:2])`, `Pin A[3:0] of x1 is unconnected`.
- A click on the line selects the instance and highlights the nets the line names
  (`T[7]`, `T[6]`, `T[5]`: the bus wire that carries them lights up).

Bits with gaps are written as ranges and single bits (`D[7],D[5:4],D[1:0]`), a list of
nets as it stands (`A[3:0],B,C,E[1:0]`), names of a `..` range in that spelling
(`a3,a[1..0]`). For a vector of instances with a pin of one bit the elements are named
(`Output Q of x2[3:2] drives nothing (net q2[3:2])`); where a vector meets a pin of
several bits, or the net is not as wide as the pin, the pin and the instance are named
whole and the net's bits say which.

## What a pin's direction means

The direction is the one the symbol's pin carries: `dir=in`, `dir=out`, `dir=inout`. A
block made with Make symbol from schematic gets it from the sheet's own pins (an input
pin, an output pin, an in/out pin).

An analog device's pins are all `dir=inout`: a resistor's two ends, a transistor's
terminals, a source's plus and minus. Nothing on the symbol says which way a current
flows, so such a pin is never said to drive or to be driven. A bit that only such a pin
is on is said as before, as a net with one connection, a warning. The same holds for a
pin with no direction or one that is none of the three.

## One-bit nets are said as they were

A pin of ONE bit of ONE instance on a net of ONE bit is said in the words Check and
Save always used, whatever its direction: `Net q has one connection (x1 Q)`, `Pin E of
x1 is unconnected`, both warnings. A net the sheet's own pin is on, the net `0`, a net
whose name ends in `!` and the net of a global label are not said, bit for bit as they
were not said before. `tests/headless/fixtures/bus_bits_2407/gold/scalar.findings`
holds what the code before this issue wrote for a sheet of such nets; the suite
compares every line.

What changed for sheets drawn before, and why:

- `Net a2 has one connection (R5 P)` is no longer said where an element of a vector is
  on `a2` too, and `Net LO has one connection (VLO p)` is no longer said where a pin
  stands on `5*LO`: both were false.
- A bus pin on nothing was `Pin D[7:0] of xadc is unconnected` and `Pin T[4:0] of xload
  is unconnected`, two warnings. An output is now `Output D[7:0] of xadc drives
  nothing` (a warning), an input `Input T[4:0] of xload is not driven` (an ERROR). A
  bidirectional bus pin on nothing reads as it did.
- A bus pin alone on a one-bit net (`xload`'s five inputs on `LO` and nothing else) was
  `Net LO has one connection (xload T[4:0])`; it is now `Input T[4:0] of xload is not
  driven (net LO)`, an ERROR.
- A label with a bus-like name that touches nothing, and whose bits no pin is on, is
  now said (`Label B[3:0] connects to nothing`); before only a plain name was.
- A net written as one bit of a bus (`S[5]`) was not counted. It is one net: with one
  connection it is said in the old words, `Net S[5] has one connection (x1 Q)`.

What decides between the old words and the new is the WIDTH, not the spelling: `S[5]` is
one net, and an instance named as a slot of a part (`U5:3`) is one instance.

## The rule

`chksave::connectivity_findings` (`src/xschem.tcl`) asks every instance for its pins and
nets as before. Each pin is one connection on every net its net name stands for
(`chksave::bits`: `T[7:0]` is T[7] to T[0], `5*LO` is LO, `a[3..0]` is a3 to a0); a
name the pin holds twice counts once. A bit with one connection goes to its pin, and
`chksave::lonely_finding` writes the pin's line; `chksave::ranges` writes the bits.
The bits of the pin are named where ONE instance stands on a net as wide as its pin.

Names are expanded by `xschem expandlabel -nobox` (`src/scheduler.c`): a name that does
not parse raises no box there, and the parser's flag is left as a netlist run will
find it. A name that cannot be expanded (it does not parse, or an index is a
parameter) is not counted, as no bus-like name was before.

No netlist changes: nothing here is on the netlister's road.

## Limits

- A bit with TWO connections or more is not looked at: two inputs on a bit that nothing
  drives are not said here. A netlist run says `undriven node` for them.
- The count goes by the name of an instance, as it did: of two instances that carry
  one name, one is asked twice and the other not at all.
- A pin on a net of another width is counted on every net the name stands for, as the
  netlister's own count does (`xload`'s five bits on `T[7:0]`: all eight bits count as
  connected to it). The width line of issue 2409 says the mismatch.
- A net name that begins with `#` and is not plain (the tapped end of a bus tap on an
  unnamed net, `#net1[4:0]`) is not counted, as before.
- An unnamed net is one net here whatever its width: a bus pin alone on it is said
  whole.

## Open

1. A one-bit input that nothing drives is still a WARNING in the old words (`Pin E of
   x1 is unconnected`), while an input of a bus is an ERROR. One rule for both would
   change the lines of every sheet with an unconnected one-bit input. Yours to decide.
2. `Input ... is not driven` carries `(net U[4:0])` where the net has a name; the
   ruling's sentence showed the line for a pin on nothing only. Yours to overrule.
3. Whether a bit with several inputs and no driver should be an ERROR here as well
   (see Limits).

## Fenced by

`tests/headless/test_floating_bus_bits_2407.tcl` (registered on both arms), over the
sheets of `tests/headless/fixtures/bus_bits_2407/`.
