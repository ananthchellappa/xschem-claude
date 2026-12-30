# 2415 — an instance name with a colon and a long text behind it wrote past a block of the size of a pointer: a long one ended the program at the load of the sheet

**STAMP:** `v1 claim=fixed tree=6cbc318fe stamped=2026-12-29 fix=taken open=3`

## What a designer saw

A resistor named `R1[3:0],R2[3:0],R3[3:0],R4[3:0]` (an ordinary vector name): nothing, and
memory written that was not the program's. A name with a colon and some hundreds of
characters behind it (`R:` and 509 letters): the program ended as the sheet was loaded
(`malloc(): invalid size`, SIGABRT), with no word about the name. Older than the label
parser's issues (2404, 2412, 2413); met on their road.

## The cause

A slotted device takes its pin's number by the slot behind the colon of its name: `U3:3`
on a pin with `pinnumber=a:b:c:d` is `c`. Wherever a pin's number is asked, the text behind
the first colon of the instance name was read with `sscanf("%s")` into a block of
`sizeof(xctx->inst[...].instname)` bytes: the size of a POINTER, not of the name. Seven
places: `get_pin_attr()`, `print_vhdl_primitive()`, `print_spice_element()`,
`print_spectre_element()`, `print_tedax_element()`, `print_verilog_primitive()`
(`src/token.c`), and the command `xschem instance_pin_coord` (`src/scheduler.c`). `get_pin_attr()` is reached at the
load of a sheet (the text of a symbol that shows a pin's number), so the write happened
before anything was asked of the sheet.

## The cure

Each of the seven blocks is as long as the instance name, which the text behind its colon
never exceeds, and starts as an empty text: where nothing stands behind the colon the
block was read without having been written. `xschem instance_pin_coord` frees its block
on the way out where no pin is found, too.

A slotted device is as it was (measured on the program before and after): `U1:2` on pins
numbered `a:b:c:d` and `e:f:g:h` writes `b` and `f` in its netlist line, and
`xschem instance_pin_coord U1:2 pinnumber b` finds the pin; `U1:` and `U1:x` pick no slot.

## The rows

`tests/headless/test_label_parser_ends_2404.tcl`, rows `L2404-S1` to `L2404-S5`, each name
loaded and netlisted in a child that must end by itself with status 0: the vector name
above, `R:` and 509 letters, `R:` and 8188 letters, the slotted pick, the names that pick
no slot. The load and two netlists of the vector name and of `R:` and 509 letters were
also run under valgrind: no error.

## Still open

1. A name with blanks behind its number (`U1:2 `) writes the numbers of slot 2 in its
   netlist line, and `xschem instance_pin_coord` does not find its pin by that name: as it
   was, not looked into.
2. The seven places are seven copies of the same lines; one function would hold them.
3. An eighth place of the slotted lines only READS: `xschem getprop instance_pin`
   (`xschem_cmds_g`, `src/scheduler.c`) takes the slot with `sscanf("%d")` and uses it
   unset where the text behind the colon is no number. Nothing is written; the answer may
   be any piece of the pin's number. As it was (the closing read's S2), not cured here.
