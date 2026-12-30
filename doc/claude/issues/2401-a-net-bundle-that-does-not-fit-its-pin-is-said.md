# 2401 — A net bundle that does not fit the pin it is on is said, by the netlister and by Check and Save

**STAMP:** `v1 claim=fixed tree=f99509eb3 stamped=2026-12-29 fix=taken open=8`

An instance named `RA[3..0]` is four resistors, and a pin `D[3..0]` is four pins. Put a
label of three nets, `a[4..2]`, on a pin of `RA[3..0]` and the netlist is written all the
same: `RA3 a4`, `RA2 a3`, `RA1 a2`, `RA0 a4`. The fourth resistor is on the first net
again, which nobody drew. Nothing said so: not the netlister, not `xschem check_schematic`,
not File > Check and Save. Now one line says it for every such pin.

## Issue 2409 replaced the rule

By the user's ruling of 2026-12-29 (issue 2409) the line is an `Error:` line and an ERROR
row, and only two widths are right: the net as wide as the pin takes, and, on a vector
instance, the net as wide as the pin itself (every element shares it). A bundle whose
width only DIVIDES the pin's, and a bundle whose nets are all one net, were passed over
here and are said now. A no-connect is asked by a rule of its own. The sections below are
in today's words; where a sentence of this issue no longer holds it says so.

## What the user sees

In the netlister's messages (the ERC window, `xschem netlist -messages`, `xschem
check_schematic`, `xschem get infowindow_text`) and as an ERROR row of File > Check and
Save (what the sheet itself shows is under `On the sheet`, below):

    Error: instance: RA[3..0]: width mismatch: pin P takes 4 nets (4 elements of 1 bit) and its net a[4..2] has 3; the nets repeat from the first, so RA0 gets a4. Make the net 4 wide, or 1 wide (every element then shares it)
    Error: instance: RE[1..0]: width mismatch: pin P takes 2 nets (2 elements of 1 bit) and its net f[4..0] has 5; the last 3 (f2 to f0) are not connected to this pin. Make the net 2 wide, or 1 wide (every element then shares it)
    Error: instance: RG: width mismatch: pin P takes 1 net (1 element of 1 bit) and its net h[1..0] has 2; the last one, h0, is not connected to this pin. Make the net 1 wide
    Error: instance: x6[1..0]: width mismatch: pin D[3..0] takes 8 nets (2 elements of 4 bits) and its net f[5..0] has 6; the nets repeat from the first, so bit D1 of x60 gets f5. Make the net 8 wide, or 4 wide (every element then shares it)

Every line begins `Error: instance: <name>: width mismatch:`, so a script can look for
`width mismatch`. A click on the row in the report of Check and Save selects the instance,
also when its name holds a bracket, a colon or two dots (`x1[3:0]`).

### On the sheet

The check marks the instance for the highlight, as the neighbouring warnings mark theirs.
What a designer sees of that mark depends on the road (rows C4 and C5 hold the marks; the
colours were read once from a picture of a private display, Still open 8):

* File > Check and Save, and `xschem check_schematic`: the instance IS marked (`xschem
  select_hilight_net` selects it). Neither draws the sheet again, so it keeps its own colour
  until the next redraw (a zoom, a pan) and is in the highlight colour from then on.
* A netlist run (the button `Netlist`, `xschem netlist`): the instance is drawn in the
  highlight colour as the run ends and is NOT marked after it. The next redraw draws it in
  its own colour again; only the labels of older lines stay marked.
* The pointer that holds is the row of Check and Save: a click on it selects the instance.

## The rule

A pin takes T nets: the elements of its instance times its own bits. The bundle on it has
W nets.

* W equal to T, or, on a vector instance, W equal to the pin's own bits (one net for every
  element of `RA[3..0]`): right. Nothing is said.
* W smaller than T otherwise: the bundle is at its end in the middle of the pin and starts
  again from its first net. Said, with the first element (and bit) that gets the first net
  again. That holds for a W that divides T too (`RD[7..0]` on a bundle of two), which this
  issue passed over until issue 2409.
* W larger than T: the last W-T nets never reach the pin. Said, with their names.
* A bundle whose nets are all ONE net (`LO`, `3*VCC`) on a pin of another width: said as
  `the netlist connects all of them to LO`.

The cure the line names is what is right: `Make the net T wide`, on a vector instance `, or
<the pin's bits> wide (every element then shares it)`, for a rail on one element `: put
this pin on a net of its own, with the label 5*LO`. For a net with no label between two pins of different
widths the net is as wide as the narrowest pin on it, and the cure is `Make the pins on
this net the same width`.

## What was measured before a line was written

What each netlist does with such a bundle, on sheets made for it (vector resistors and a
block with a pin `D[3..0]`), by the program as it was:

| format | W smaller than T and no width that is right | W larger than T |
|---|---|---|
| SPICE, Spectre | bit l of the i-th written element gets net `(l + bits*(i-1)) mod W` | the first T nets are used, the others are on no line |
| Verilog, a module with its ports (also with colons: `.D( {f[1],f[0],f[5],f[4]} )`) | the same (`.D( {a[2],a[1],a[0],a[2]} )`) | the same |
| Verilog, a line made from `verilog_format`, a pin of ONE bit | a vector instance: the same (`tran RA0 ( a4 , VSS )`) | a vector instance: the same; ONE element: the bundle is written whole (`tran RG ( {h1,h0} , VSS )`) |
| Verilog, a line made from `verilog_format`, a pin of SEVERAL bits | ONE element: the bundle whole (`vfblk x1 ( { d2,d1,d0} , q1 )`), nothing repeats; a vector: ONE net for each element (`x31 ( e5 ,`, `x30 ( e4 ,`), the other nets reach nothing | the same: the bundle whole for one element, one net for each element of a vector (`x51 ( e8 ,`, `x50 ( e7 ,`) |
| VHDL, a pin of one bit | as SPICE | as SPICE |
| VHDL, a pin of several bits | one net (`D => d2`) or a range that is no part of the net (`D => a(2 to 2)`) | one net (`D => d4`), or with colons a range (`D => e(4 downto 1)`) |
| tEDAx | nothing is expanded (`conn a4,a3,a2 RA[3..0] 1`) | the same |

So the line says which element gets which net only where that hand-out writes the netlist
line: SPICE, Spectre, the Verilog port list, and a pin of one bit in Verilog and VHDL. For
a pin of several bits on a line made from `verilog_format`, for every pin of several bits
in VHDL, for one element of one bit written from `verilog_format` with too many nets, and
for a subcircuit whose text comes from `spice_sym_def`, it gives the two widths and the
cure and says `the netlist does not connect the two bit for bit`. (The first cut named an
element there too: `so bit D0 of x1 gets d2` where the Verilog line holds `{ d2,d1,d0}`.)

## What is passed over, and why

Each of these was netlisted and read before it was left out (`netlist_line_of_instance()`
answers which instance and which of its pins are on a netlist line with the instance's
name):

* a label and a pin of the sheet: its one pin IS the net, whatever the width;
* a symbol with no format string for the format in use (a title, a launcher, a probe that
  only annotates) and a line that is a comment (a no-connect's `* noconn ...` is one; since
  issue 2409 a no-connect is asked by its own rule, its width against its net's);
* a line without `@name`: a code block, a probe whose line is `.save v( @@p )` (the SPICE
  netlist writes one `.save` for EVERY net of the bundle, nothing is cut), a gate written
  as an `assign`;
* a pin that the format in use ignores (`spice_ignore=true` and its sisters), a pin the
  format string does not name, an instance the format ignores;
* the tEDAx netlist;
* (until issue 2409: a bundle whose nets are all ONE net, `3*VCC` on four elements, `2*VSS`
  on one, where the netlist hands the bundle out net by net. It is said now, in the words
  of a rail where the netlist hands it out net by net (SPICE, Spectre, the Verilog port
  list, a vector of one-bit pins in Verilog, a pin of one bit in VHDL) and with the
  sentence of the two widths where a line writes the bundle WHOLE: a Verilog line made
  from `verilog_format`, `tran RG ( { VSS,VSS} , VSS )` on a pin of one bit, `vfblk x1 (
  { VCC,VCC,VCC} , q1 )` on a pin of four, and a pin of several bits in VHDL);
* a device with `only_toplevel=true` in a block below the top, in SPICE and Spectre: their
  writers put no line for it there (`spice_netlist()`, `spectre_netlist()`). The same sheet
  as the top is checked; Verilog and VHDL write the element below the top too, and say it;
* a width that is not known when the sheet is netlisted: a range with a parameter
  (`D[N:0]`), a name that does not parse, and an instance whose name holds a line end
  (what a name script that failed leaves; issue 2403 has its row).

## The netlist is what it was

`erc_width_mismatch()` reads what the netlister has named and writes nothing but its line.
The netlist of each of the 997 sheets of this tree, in SPICE, Verilog, VHDL, Spectre and
tEDAx (4985 files), is byte for byte the one the program wrote before. Every other line of
`xschem check_schematic` on those sheets is unchanged too. `xschem check_schematic` on the
sheet with the most instances (`xschem_library/gschem_import/show_all_syms.sch`) took 2.7
ms before and takes 2.7 to 2.8 ms; on `gates_sky130.sch` 1.4 ms before and 1.7 ms.

The scan of those sheets found one true mismatch, left as drawn:
`xschem_library/logic/testbench.sch` (and its three copies) puts the one-bit pins of three
`adc_bridge` instances on the buses `DIN[7:0]`, `M[7:0]` and `ADD[4:0]`; it is a Verilog
test bench, said in the SPICE netlist only. (What the scan finds under the rule of issue
2409 is in that issue's file.)

## Check and Save reads a name whole

`chksave::erc_findings` cut the instance out of a netlister line with a pattern that ends
a name at a blank, a comma, a colon or a parenthesis, so a line about `x1[3:0]` pointed at
`x1[3`, which is no instance, and a click on the row selected nothing. This held for every
line of the netlister, not only the new one. `chksave::erc_instances` now looks the name
up among the names of the sheet, the longest one that stands whole behind `instance: `,
`instance ` or `overlapped instance found: `; a line about a name that is not on the sheet
is cut as before.

The two lines of this issue and of issue 2402 end the name themselves (`<name>: width
mismatch: `, `<name>: name used twice: `), and their rows take the name up to that marker:
on a sheet with `R1` and an instance named `R1: width` the row of `R1` selects `R1`. Their
words are names, so an instance named `1` is found by its name and not taken for the
instance whose number is 1.

## Fenced

`tests/headless/test_width_mismatch_2401.tcl`, on both arms of the regression: the
sentences word for word and no other (A, B), what the netlist holds for each and that ten
netlists are the bytes written before the line existed (N, fixtures
`tests/headless/fixtures/width_2401/`), where it is said and what a check, a netlist run
and Check and Save leave marked for the highlight (C), what is passed over (P), a net with
no label (U), Verilog, Spectre and VHDL (F), the cure of a sentence followed (K), the rows
of Check and Save and their click, also on names made to mislead and on a name that holds
the other line's words (S), a pin of several bits in Verilog and VHDL against SPICE (V), a
bundle of one net, said as a rail where it is handed out net by net and with the two widths
where a line writes it whole (O),
`only_toplevel` below the top in SPICE and Spectre and as the top (T), a name the parser
cannot read on a pin, a net and an instance (X), the report, the ERC window and the
parser's box on a display (D).

## Still open

1. A width that comes from a parameter (`D[N:0]`, `D[width-1:0]`) is not checked: the
   number is not known when the sheet is netlisted.
2. The ERC window does not wrap its lines: the cure at the end of the sentence is reached
   with its horizontal scroll bar. The report of Check and Save wraps.
3. Nothing is said of a pin for the tEDAx netlist, which writes a vector name and a bundle
   as they stand (a no-connect is asked there too: issue 2409).
4. The sentence writes an element as the sheet expands it (`x3[0]`); the Verilog netlist
   writes that element `x3_0` and the VHDL netlist `x3_X_0`.
5. The Verilog writer gives a vector instance with a pin of several bits on a line made
   from `verilog_format` ONE net for each element also when the bundle FITS (eight nets
   on two elements of four bits: `x21 ( e7 ,`, `x20 ( e6 ,`). Nothing is said there, as
   before: the widths agree. (ONE element on such a line whose bundle divides the pin,
   `2*VCC` on four bits, is said since issue 2409.)
6. In VHDL every pin of several bits gets the sentence of the two widths, also where the
   exact one was true: a pin written with colons on too many nets (`D[3:0]` on `e[4:0]`
   is written `D => e(4 downto 1)`, and the sentence no longer names `e[0]`).
7. The nets of a bundle of one net are compared as they are written: `VCC,vcc,VCC` on four
   elements is said in SPICE, which takes `VCC` and `vcc` for one net.
8. The mark on the sheet is weak (`On the sheet`, above): a netlist run does not keep it,
   and Check and Save does not draw it until the next redraw. Whether a netlist run should
   keep the mark and Check and Save draw the sheet again is not decided here. The colours
   on the screen are fenced by no row; the marks are (C4, C5).
