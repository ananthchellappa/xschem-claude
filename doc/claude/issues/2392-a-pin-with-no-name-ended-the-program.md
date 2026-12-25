# 2392 — A pin with no name ended the program: a connected move on the seven imported example sheets, and their netlist on three of them

**STAMP:** `v1 claim=fixed tree=396cca1f1 stamped=2026-12-25 fix=taken open=3`

On the seven sheets of `xschem_library/viewdraw_import/xschem_lib` a device moved one grid
with its wires following ended xschem (`FATAL: signal 11`, `while editing: <cell>`); on three
of them the netlist, a highlight of a net, or anything else that reads the nets did the same
with nothing moved. The program no longer ends there. Suite:
`tests/headless/test_pin_with_no_name_2392.tcl` (registered, both lists).

## What a designer did and saw

- Opened `dti_28hc_6p5t_40_invx1.sch` (or `ffqx1`, `dti_gen_tx`, `rotation`), selected a
  transistor and moved it one grid with `m`: xschem was gone, the terminal said
  `FATAL: signal 11` and `while editing: dti_28hc_6p5t_40_invx1`.
- Opened `dti_gen_inv.sch`, `dti_28hc_6p5t_40_nand2x1.sch` or `dti_28hc_6p5t_40_nor2x1.sch`
  and pressed Netlist, or highlighted a net: the same end, with nothing moved.
- Drew, on any sheet of their own, a wire to the pin of a symbol whose pins carry no `name=`
  (two such pins on the symbol are enough) and netlisted: the same end.

## Why

Three things met, and only the first is a fault of the program that ends it:

1. `instcheck()` (`src/netlist.c`), which passes a net through the pins of one name on a
   pass-through symbol and through every pin of a shorted instance, copies the pin's name with
   `my_strdup()`. That copy is a NULL pointer for a pin with no `name=`, and the comparison was
   handed it. This is in the stock program since its netlister was rewritten for
   pass-through symbols (commit `68bf5e464`, October 2022): the move is only one of the doors,
   and it ends the program with `fluid_editing` off as well, at the next netlist or highlight
   after a wire has come to touch such a pin.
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

## What it does now

- A pin with no name passes its net to nothing: two bare boxes on one symbol are two nets,
  whatever is wired to them. Two pins that carry the same name are one net, as before. A
  shorted instance (`spice_ignore=short` and its siblings) joins every pin, the ones with no
  name too.
- Two more places read a pin's name the same way and are cured with it:
  `hilight_net_pin_mismatches()` (Highlight > the nets whose name differs from the pin's)
  passes a pin with no name over, and `net_name()` reports the bare pin of an ignored
  instance as unconnected.
- On every sheet under `xschem_library/` and `sky130A/xschem_libs/`, every device that has a
  pin, moved one grid right, left, up and down with its wires following, with the user's
  settings and with stock settings: no move ends the program (figures in the receipt
  `doc/claude/left_1915_batch/receipts/R15-B8a-fix.md`).
- Nothing else changes: where every pin has a name the three functions take the road they
  took. The saved bytes, the netlists, the undone and the redone sheets after each move of the
  kept single-move probe are compared with the tree before in the receipt.

## Limits

- The netlist line of a device shows ONE net for all its pins with no name (the pin list
  writes a name once, and the empty name is one name): `x1 net1 bare2` for a device with a
  wire on each of two bare pins. The second wire keeps its own net and is not on the line.
  A symbol whose pins are to be netlisted needs names on them; the netlister says so only
  below the top level (`missing all or name or dir attributes on pin`).
- The moves no longer end the program; what they LEAVE on the seven sheets is counted in the
  receipt and not cured here. With the user's settings no move left a slanted wire there.
  With the scripted form `xschem move_objects <dx> <dy> stretch` a pin that sits directly on
  another device's pin comes off its net (the word takes along only the wires that end on
  the moved pins); with `kissing stretch`, the words of the user's own `m`, none did.
- Swept with the word `stretch`; the sweep with `kissing stretch` over every sheet was not
  run (that form was driven on the seven sheets and by two rows of the suite).
- `touch()` still answers yes for a wire of no length and every point of its row (Open 1).
- With no display the workarea's key file stops at its first `bind`, so the sweep's
  "user's settings" on the sky130 sheets find only the symbols that the tree's own library
  folders hold; those sheets were swept once more on a private display with the whole key
  file. The counts of devices moved are in the receipt.

## Open

1. **A wire of no length is one net with every pin and every wire end of its row inside the
   same 400-unit square** (`touch()` in `src/clip.c`, stock; known in `doc/claude/WIRING.md`
   §1.2 as "mishandles zero-length wires"). A sheet at rest holds none (the load drops the
   ones a file holds: 14 of the 75 wire lines of `dti_28hc_6p5t_40_ffqx1.sch`), but a
   connected move that stretches a wire along its own line leaves one at the moved pin until
   its end, and its passes read the nets with it on the sheet: the names they compare there
   can be wider than the copper. Not looked into further here; it belongs to the wiring
   passes (issues 2393, 2394).
2. **Two pins with no name: two nets (built) or one net.** The stock code never answered (it
   ended the program). Two nets is the choice that joins nothing nobody wrote; one net would
   short the drain, the gate and the source of every imported transistor whose boxes a wire
   crosses.
3. **The pin-mismatch highlight passes a pin with no name over (built)**; the other reading,
   "no name differs from every net's name", would highlight every net on a bare box.
