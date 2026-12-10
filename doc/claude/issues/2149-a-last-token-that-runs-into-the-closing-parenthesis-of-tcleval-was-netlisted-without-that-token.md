# 2149 — A last token that runs into the closing parenthesis of `tcleval(...)` was netlisted without that token

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item U of the eleventh round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the evening of 2026-12-09
(`a-format-that-closes-right-after-its-last-token-is-netlisted-without-that-token`, option
`part`; first written down by look L of the tenth round, findings F3 and F2). The receipt is
`doc/claude/left_1915_batch/receipts/R11-U-fix.md`; the probes and logs are in
`/home/analog/gbs15/R11/U/`. This file describes the last state.

## What a user did and saw

A symbol's netlist format is wrapped as `tcleval(...)` so that Tcl works the line out, and its
last token stands right before the closing parenthesis, with no blank between them.

- A voltage source of the designer's own, `value=1`, format `tcleval(@name @pinlist @value)`:
  the SPICE netlist held `V1 A 0`. Nothing was said at the netlist. The simulator ran the
  source as 0 V and ended well, with one line in its output:
  `Note: v1: has no value, DC 0 assumed`. A current source of the same shape came out
  `I1 A 0` and ran as 0 A the same way. So with the user's ngspice build and with a stock
  ngspice.
- A block whose format is `tcleval(@name @pinlist @symname)`: the instance line came out
  without the block's name (`x1 A B`), and the simulator refused it
  (`Error: unknown subckt: x1 a b`, measured by the look).
- The same in Spectre (`V1 ( A 0 ) vsource 'dc='`), and in the Verilog and VHDL formats of a
  primitive (`assign #3  A  =` where `assign #3  A  =  0` is meant).

With a blank before the closing parenthesis (`... @value )`), or without the wrapper, the line
was right.

## The cause

The element printers (`print_spice_element`, `print_spectre_element`, `print_vhdl_primitive`,
`print_verilog_primitive`) replace the tokens of the format first, on the text as typed,
wrapper included, and hand the line to Tcl afterwards. A token ends at a blank, a tab, a
newline, a `;`, the next token, or an escaped character; a parenthesis is a letter of its
name. So the last token was read as `@value)`: no such attribute, nothing written for it, and
the parenthesis was gone with it. `tclpropeval2` takes the wrapper's parenthesis off when it
is there and does not miss it when it is not.

## What it does now

Each of the four printers, on its own copy of the format, parts a last token from the
wrapper's closing parenthesis before it reads the format (`format_part_wrapper`, the one place
they share). The line then holds what the same format gives with a blank before the
parenthesis, and nothing is said, because nothing is wrong:

- `tcleval(@name @pinlist @value)` with `value=1` gives `V1 A 0 1`; with
  `value="sin(0 1 1k)"` it gives `V1 A 0 sin(0 1 1k)`; the current source gives `I1 A 0 1m`.
- `tcleval(@name @pinlist @symname)` gives `x1 A 0 ltblk` for a block `ltblk`, and the name
  worked out for a generator symbol (`R1 A 0 ltgen_tcl_VDD`).
- The last token may be an attribute (`@value`, `%value`), a pin (`@@m`), the pin list
  (`@pinlist`) or a pin by number (`@#1`); blanks, tabs or newlines may follow the
  parenthesis; the format may stand on several lines.
- Spectre gives `V1 ( A 0 ) vsource dc=1`; a primitive's `verilog_format` and `vhdl_format`
  give the lines their forms with the blank give.
- The format may be typed on the instance; the token's name may be one letter (`@v`).
- Two names are kept from the parting, so that the device's line stays in the netlist. A
  value that ends in a backslash at the last place is parted by a blank, as a blank typed
  before the parenthesis does: the line is `V1 A 0 1` and the device after it keeps a line of
  its own. `@spiceprefix` as the last token is not parted: the line is the one it was.

A format that worked before is written as before: the netlists of the tree's sheets in SPICE,
Spectre, Verilog and VHDL were compared before and after, and no line changed for this (the
receipt names the sheets).

## Limits

- **The last value is now handed to Tcl like every other place of a `tcleval(` format.** A
  bracket or a dollar in it that Tcl cannot work out (`value="v[1]"`) takes the device out of
  the netlist, and it is said (`* NOT IN THIS NETLIST: V1 on ...` in the file, and the
  netlist's sentence), as the form with the blank always did. Before, the value was left out
  and the line read `V1 A 0`.
- **A value that ends in a backslash is seen on the instance and in the symbol's template
  only**; one that reaches the token another way (through an attribute of the level above)
  is parted like any other, and its backslash then takes the line's end (by reading).
- **Only a plain last token is parted.** When anything between the token's `@` or `%` and the
  wrapper's parenthesis is a parenthesis, a bracket, a brace, a double quote or a backslash,
  the format is read as before:
  `tcleval(@name @pinlist @value))` and a token whose name holds a parenthesis
  (`@par(x))`) still give no value; `tcleval(@name @pinlist [expr (@value)])` is still not
  worked out, and the netlist says so as before (`* NOT IN THIS NETLIST: V1 on ...`); a bus
  pin written `@@A[3:0])` is left as it was (by reading, not measured).
- **A token before `)` inside a Tcl command** (`[string trim (@value) ()] )`) and **a
  parenthesis without the wrapper** (`@name @pinlist (@value)`, which gives `V1 A 0 (`) are
  read as before: a blank after the token is still the way there.
- **A text after the wrapper's parenthesis** (`tcleval(@name @pinlist @value) m=1`): the
  value is still left out; Tcl does not take that parenthesis for the wrapper's end either.
- **An escaped parenthesis** and **a `;` before the parenthesis** (`@value;)`, which gives
  `V1 A 0 1;`) end the token as they did.
- **`%value)` changes**: it used to write the word `value` itself (`V1 A 0 value`); it now
  writes the attribute's value when the instance or the symbol has that attribute
  (`V1 A 0 1`), and the word itself when it has not, as `%` does elsewhere.
- **A `device_model` attribute is not written by these printers and is read as before**:
  `device_model="tcleval(.model MYDA D is=@is)"` still gives `.model MYDA D is=` in the SPICE
  netlist, which the simulator refuses (`Error in netlist line ...`, exit 1); when the last
  token is a whole parameter (`tcleval(.model MYDD D @par)`) the line comes out `.model MYDD D`
  and nothing is said. With a blank before the parenthesis both are right.
- **Texts of a symbol are read as before**: a text `tcleval(R=@value)` on a symbol still
  shows `R=` on the sheet. The same reading is behind the Verilog `timescale` and
  preprocessor lines (by reading).
- tEDAx hands nothing to Tcl, as before. The tEDAx, LVS and flat netlists of the tree were
  compared before and after by the second reader (498 sheets): no difference.
- A netlist written before this change keeps its line on disk until the sheet is netlisted
  again.

## Open (the user's to decide)

1. **What is read through `translate` and not by an element printer**: a `device_model`
   line (see Limits: a model line cut, or written without its last parameter), the texts of a
   symbol (`tcleval(R=@value)` shows `R=`), the Verilog `timescale` and preprocessor lines.
   The same parting there, for the model lines alone or for all three, or leave. For all
   three it changes how the text of every symbol is read. Counted by the second reader: no
   symbol or sheet of this tree, of the sky130 library or of the design workarea has an
   attribute or a text of that shape today, so a cure would change nothing that exists.
2. **`%value)`** now writes the attribute's value (see Limits). The other way: part only
   tokens written with `@`.
