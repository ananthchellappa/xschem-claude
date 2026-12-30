# 2407 — File > Check and Save says the bits of a bus that are left alone

**STAMP:** `v1 claim=fixed tree=1cf98824e stamped=2026-12-29 fix=taken open=1`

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
    WARNING: Input T[4:2] of xload2 is not driven on this sheet (net V[4:2])
    WARNING: Net N[3:2] has one connection (x1 A[3:2])

- An OUTPUT of a bus that drives nothing is a warning. On no net at all the line ends
  after `drives nothing`.
- An INPUT of a bus that no pin drives is a warning too, in a sentence that is true of
  the sheet: `not driven on this sheet`. (What the count cannot see may drive it: a
  line of the sheet's code, a pin of the sheet above.) An input of ONE bit alone on a
  net of one keeps the sentence this check always had, `Net CK has one connection (x1
  CK)`, on a vector instance too.
- Every other pin is said in the two sentences this check always had, with its bits:
  `Net N[3:2] has one connection (x1 A[3:2])`, `Pin A[3:0] of x1 is unconnected`.
- A click on the line selects the instance and highlights the nets the line names
  (`T[7]`, `T[6]`, `T[5]`: the bus wire that carries them lights up). As for every line of
  this window (`chksave::show`), the view then zooms onto what is selected, so a lit bus
  that runs further may be out of view until the whole sheet is shown again.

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
  nothing`, an input `Input T[4:0] of xload is not driven on this sheet` (both
  warnings). A bidirectional bus pin on nothing reads as it did.
- A bus pin alone on a one-bit net (`xload`'s five inputs on `LO` and nothing else) was
  `Net LO has one connection (xload T[4:0])`; it is now `Input T[4:0] of xload is not
  driven on this sheet (net LO)`.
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

## What is not counted as alone

- A net written `~name` is the net `name` for the count (the inverted connection of a
  digital port: an output on `d[7:0]` and an input on `~d[4:0]` are on the same bits).
  No row comes from the `~` alone. The netlister's own lines (`undriven node: ~d[0]`)
  are what they were.
- A bus net whose name stands as a word in the sheet's own code is not said as not
  driven or as driving nothing: what the code does with a net is not known to the
  count. The code is the text the netlisters write out with the sheet: its attribute
  blocks of every netlist language, and the attributes of the code symbols on it (the
  types `netlist_commands`, `architecture` and their sisters). The test is the word,
  whatever its case: `U` in `assign U = ...;` covers `U[4:0]`. A word is a NAME there
  (ruling R506): what stands right behind a digit or a dot is a unit, an exponent or a
  dot command (`1n`, `10u`, `1e-4`, `.tran`) and what stands right before `(` is a
  function (the `v` of `v(out)`); neither is taken, so a bus named `N`, `U`, `E`, `V` or
  `I` is still said on a bench that holds `.tran 1n 10u` or `.save v(out)`. The rows that
  the code before had for a net of one bit (`Net CK has one connection`) are said as they
  were, named in the code or not.
- The bits of a global label with a bus-like name (`VP[3:0]` on a supply symbol) are
  global nets, each of them.
- A label's `verilog_type=reg` silences nothing by itself (ruling R539). Rulings R489
  and R527 had made it silence an input that is not driven and a net with one
  connection; they are TAKEN BACK, because the rows they took were true: on
  `logic/testbench.sch` the bridge inputs on `DIN_A`, `M_A`, `ADD_A` are on nets that
  no line of the sheet's code names and that nothing drives. What silences a bus net is
  the sheet's own code naming it (above), with or without the attribute (rows
  `F2407-B8` to `F2407-B11`).

## A name the parser refuses, in a net label or in a pin (ruling R445)

The label parser hands a name it cannot read back as it stands: a net label `B[3..` is
the net `B[3..`. (A refused name that holds a comma is written to the netlist as its
pieces, so the line does not say what the netlist makes of it: ruling R540.) It says so once in a run, in
its box and on the terminal, and names no instance; the netlister's messages and Check
and Save said nothing of it (a wrong label typed as the first thing of a start brought no
box at Return, only at the next netlist). Now every such name has ONE line of the
netlister and one ERROR row of Check and Save whose click selects it:

    Error: instance: l1: name the parser cannot read: the net label B[3.. on it. Correct the label
    Error: instance: x1: name the parser cannot read: pin D[3.. of symbol bb_oddpin. Correct the pin's name in the symbol

- Once for a name, not once for a bit or a label: a net name on several labels is said
  for the first label, with `(and 2 more labels with this name)`; a pin for the first
  instance of its symbol.
- Where the parser has a reason of its own it stands in the line: a step of zero or
  below, more names than its bound, a piece longer than the lexer takes (issues 2404,
  2413). A very long name is cut in the line, with its length.
- The line is in every netlist format. It is NOT counted among the netlister's errors
  (`xschem netlist` answers what it answered), as the width lines are not.
- It raises no box: the parser's own box comes as issue 2412 says, not once more.
- `erc_refused_names()` in `src/netlist.c` asks the parser itself, with its box held
  down; `chksave::erc_findings` makes the row.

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
- The word test for the sheet's code is coarse on purpose: a net named `in` or `a` is
  passed over on a sheet whose code holds that word anywhere, a comment included. Code
  that sits in another file the sheet includes is not read. A net that the code names
  only right before `(` (an index written with round brackets, as VHDL does: `q(3)`) or
  only right behind a dot (`x1.out`) is not taken as named, and its row is said.
- R445 looks at the net name of a label or a sheet pin (`lab=`) and at the pin names of
  the symbols that the netlist takes. A net name given to a wire as an attribute, the
  `lab` of a bus tap and an instance name (issue 2403 and the parser's own line) are not
  looked at. The line is not counted among the netlister's errors, as the width lines
  are not (ruling R528): no answer of `xschem netlist` changes for it. A name that
  expands to nothing (`0*a`) is not a refused name, and neither is
  a name whose range holds a parameter, a word between its brackets (`DIN[width-1:0]`,
  `A[max:0]`: the generics of the tree's own `ram` and `nd2`): the parser refuses it as
  well, but it is meant, and no line is said of it (row `F2407-Q10`). A range that does
  not end (`B[x..`) holds no parameter and is said. A multiplier that is a word (`n*VCC`,
  `@n*VCC`) is a parameter in the same way and is passed over (ruling R541, row
  `F2407-Q11`); a number before a refused name (`2*B[3..`) is said.
- A net name with an empty piece (`a,,b,c`) is written to the netlist with an EMPTY name
  between its commas, a node short on the device line. That is older than this issue and
  open; the line of R445 names the label, and says nothing of the empty name.
- With a `bus_replacement_char` in effect (a `netlist_options` instance; it stays in
  effect for the next sheet loaded in the window, which is older) the bits are named
  `DIN_Ax7x` and not `DIN_A[7]`: such names are not written as ranges, and a bus of 64
  bits gives a row of 64 names. The rows are true.
- A name of 65536 bits (the parser's bound) is counted without a search of a list (row
  `F2407-W1` holds one pin alone on such a name under six seconds).

## Open

1. Whether a bit with several inputs and no driver should be said here as well (see
   Limits).

## Fenced by

`tests/headless/test_floating_bus_bits_2407.tcl` (registered on both arms), over the
sheets of `tests/headless/fixtures/bus_bits_2407/`.
