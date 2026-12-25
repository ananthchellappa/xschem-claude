# 2392 — A pin with no name ended the program: a connected move on the seven imported example sheets, and their netlist on three of them

**STAMP:** `v1 claim=fixed tree=396cca1f1 stamped=2026-12-25 fix=taken open=3`

On the seven sheets of `xschem_library/viewdraw_import/xschem_lib` a device moved one grid
with its wires following ended xschem (`FATAL: signal 11`, `while editing: <cell>`); on three
of them the netlist, a highlight of a net, or anything else that reads the nets did the same
with nothing moved. The program no longer ends there. Beside it, and older too: the Verilog
netlist of the whole hierarchy ended the program on a symbol with a pin that has no `dir=`
(every pin with no name is one), and the VHDL netlist wrote the word `<NULL>` where the
direction stands. Both write `inout` now and the netlist's info text says so. Suite:
`tests/headless/test_pin_with_no_name_2392.tcl` (registered, both lists).

## What a designer did and saw

- Opened `dti_28hc_6p5t_40_invx1.sch` (or `ffqx1`, `dti_gen_tx`, `rotation`), selected a
  transistor and moved it one grid with `m`: xschem was gone, the terminal said
  `FATAL: signal 11` and `while editing: dti_28hc_6p5t_40_invx1`.
- Opened `dti_gen_inv.sch`, `dti_28hc_6p5t_40_nand2x1.sch` or `dti_28hc_6p5t_40_nor2x1.sch`
  and pressed Netlist, or highlighted a net: the same end, with nothing moved.
- Drew, on any sheet of their own, a wire to the pin of a symbol whose pins carry no `name=`
  (two such pins on the symbol are enough) and netlisted: the same end.
- Placed a symbol of type `subcircuit` one of whose pins has no `dir=` (named or not), chose
  the Verilog netlist and netlisted the whole hierarchy: the same end, in
  `verilog_block_netlist()`. With the VHDL netlist the file was written, with
  `A : <NULL> std_logic` for that port.

## Why

Three things met, and only the first is a fault of the program that ends it:

1. `instcheck()` (`src/netlist.c`), which passes a net through the pins of one name on a
   pass-through symbol and through every pin of a shorted instance, copies the pin's name with
   `my_strdup()`. That copy is a NULL pointer for a pin with no `name=`, and the comparison was
   handed it. This is in the stock program since its netlister was rewritten for
   pass-through symbols (commit `68bf5e464`, October 2022): the move is only one of the doors.
   With `fluid_editing` off the program ended as well: at the next netlist or highlight after
   a wire had come to touch such a pin, and, with the words the key `m` is logged with
   (`kissing stretch`), at the move itself on part of the moves of the seven sheets (measured
   on the tree before; the records are named in the receipt).
2. The imported symbols draw every pin twice on the pin layer: a point with the pin's name at
   the end of the stub, and the box that ViewDraw drew for it two units inside, with no
   attribute at all. A transistor so has three pins with no name. Two pins of one name make a
   symbol a pass-through for the net extraction, and it takes two empty names for one name
   twice.
3. A connected move with `orthogonal_wiring` on (the Cadence key file sets it) lays a wire
   that it stretches along its own line anew and leaves the old one with no length at the
   moved pin until the move's end drops it (`place_moved_wire()`, `src/move.c`); the move's
   passes read the nets in between (`fluid_shove_connected_wire()` first), and `touch()`
   (`src/clip.c`) answers yes for a wire of no length and ANY point of its row. So that wire
   "touches" a bare box of its row (at the first death: the box of another device, 112 units
   away), the box is given the wire's net, and `instcheck()` is asked to pass it on. On the
   three sheets that end at a plain netlist a wire of the sheet itself runs over a bare box.

A fourth thing, the same shape in another place: `verilog_block_netlist()`
(`src/verilog_netlist.c`) copies a pin's `dir` with `my_strdup()` too and handed the NULL of
an empty value to `strcmp()`. The VHDL back end tested the pointer and printed `<NULL>`.

## What it does now

- A pin with no name passes its net to nothing: two bare boxes on one symbol are two nets,
  whatever is wired to them. Two pins that carry the same name are one net, as before. A
  shorted instance (`spice_ignore=short` and its siblings) joins every pin, the ones with no
  name too.
- Two more places read a pin's name the same way and are cured with it:
  `hilight_net_pin_mismatches()` (Highlight > the nets whose name differs from the pin's)
  passes a pin with no name over, and `net_name()` reports the bare pin of an ignored
  instance as unconnected.
- A pin with no `dir=` is declared `inout`, the one direction that connects either way, in
  the module that the Verilog netlist of the whole hierarchy writes for its symbol and in the
  entity and the component that the VHDL netlist writes. The netlist's info text (Netlist >
  the ERC window; `xschem get infowindow_text`) gets one sentence a symbol, and nothing goes
  to the status line; for a symbol `nodir.sym` with the pins A and B it reads:
  `Symbol nodir.sym: 2 pins with no direction, written as inout (the first: A). Give each pin dir=in, dir=out or dir=inout.`
  and for pins that have no name either `(the first: a pin with no name)`. The sentence is
  no error of the netlist: no window is brought up for it. A sheet whose pins all carry a
  direction netlists to the bytes it gave before, in all five formats.
- On every sheet under `xschem_library/` and `sky130A/xschem_libs/`, every device that has a
  pin, moved one grid right, left, up and down with its wires following, in the words of the
  key `m` (`kissing stretch`) and with `stretch` alone, with the user's settings and with
  stock settings: no move ends the program and none raises an error (figures and records in
  the receipt `doc/claude/left_1915_batch/receipts/R15-B8a-fix.md`).
- A copy of a wired device on the imported sheets leaves the program up, and so does a move
  with the device turned or mirrored in hand, after which every named pin is on the net it
  was loaded on.
- Nothing else changes: where every pin has a name the three functions take the road they
  took. The saved bytes, the netlists, the undone and the redone sheets after each move of the
  kept single-move probe are compared with the tree before in the receipt.

## Limits

- The netlist line of a device shows ONE net for all its pins with no name (the pin list
  writes a name once, and the empty name is one name): `x1 net1 bare2` for a device with a
  wire on each of two bare pins. The second wire keeps its own net and is not on the line.
  A symbol whose pins are to be netlisted needs names on them; the netlister says so only
  below the top level (`missing all or name or dir attributes on pin`). The Verilog module
  written for such a symbol declares no port for a pin with no name, and where a bare pin
  stands between named pins the port map of the device's line is not the symbol's.
- The sentence about a direction is said where a back end declares a symbol's ports with
  their directions: the Verilog and the VHDL netlist of the whole hierarchy. The SPICE,
  Spectre and tEDAx netlists read no direction and say nothing. `inout` is a guess that
  connects; a pin that is an input or an output is to be given its `dir=`. The sentence
  comes with the block that is written for the symbol. Where the VHDL netlist declares a
  component and writes no block (a symbol of type `primitive`; any symbol in a netlist of
  this level alone), the pin gets `inout` there and no sentence.
- The moves no longer end the program; what they LEAVE on the seven sheets is counted in the
  receipt and not cured here. With the user's settings and the words of the key `m` no move
  left a slanted wire there and no pin left its net. With the scripted form
  `xschem move_objects <dx> <dy> stretch` a pin that sits directly on another device's pin
  comes off its net (the word takes along only the wires that end on the moved pins). That
  is older than this issue: the tree before leaves the same pins off on every such move it
  survives.
- A device turned or mirrored in hand during a move keeps its named pins on their nets and
  can leave a slanted wire (counted in the receipt; the wiring passes' matter, issues 2393
  and 2394).
- `touch()` still answers yes for a wire of no length and every point of its row (Open 1).
- With no display the workarea's key file stops at its first `bind`, so the sweep's
  "user's settings" on the sky130 sheets find only the symbols that the tree's own library
  folders hold; those sheets were swept once more on a private display with the whole key
  file. The counts of devices moved are in the receipt.

## Open

1. **A wire of no length is one net with every pin and every wire end of its row inside the
   same 400-unit square** (`touch()` in `src/clip.c`, stock; known in `doc/claude/WIRING.md`
   §1.2 as "mishandles zero-length wires"). A sheet at rest holds none (the load drops the
   ones a file holds, and the imported sheets hold some), but a
   connected move that stretches a wire along its own line leaves one at the moved pin until
   its end, and its passes read the nets with it on the sheet: the names they compare there
   can be wider than the copper. Looked for since, on the swept moves and on fixtures made
   for it, and not found: a move where this takes a pin off its net or ends the program (the
   records are named in the receipt). `touch()` stays as it is until one is shown; it
   belongs to the wiring passes (issues 2393, 2394).
2. **Two pins with no name: two nets (built) or one net.** The stock code never answered (it
   ended the program). Two nets is the choice that joins nothing nobody wrote; one net would
   short the drain, the gate and the source of every imported transistor whose boxes a wire
   crosses.
3. **The pin-mismatch highlight passes a pin with no name over (built)**; the other reading,
   "no name differs from every net's name", would highlight every net on a bare box.
