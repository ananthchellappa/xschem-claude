# 2443 — Compile and Check of a Verilog-A view

**STAMP:** `v1 claim=fixed tree=9d72b3e01 stamped=2026-12-30 fix=taken open=3`

Chosen by the user on 30 December 2026: "Compile and check" for Verilog-A views.

## What a designer had

A Verilog-A view was compiled only by a netlist of a sheet that uses the cell (issue 2405). After
an edit of the view, a misspelt name or a port that is no pin was seen at the next Netlist of a
bench, a few lines of it, or by running the compiler by hand.

## What it does now

Library Manager, right click on a Verilog-A view: **Compile and Check** (grey on every other
view). One window answers; the next check fills it again.

```text
No errors: module amp
```

or the errors and warnings, each with its file, line and column, and the source line below it:

```text
2 errors
amp.va, line 9, column 7: error: 'gian' was not found in the current scope
9 |   x = gian * V(in);
  |       ^^^^ not found
```

Errors stand before warnings. The text wraps. **Open at Line 9** opens the view in the program's editor at the first error the
compiler names (also when that is in an included file). An editor that is not known to take a line
is opened without one, and the button is then `Open in Editor`. **Check Again** repeats it.

* **The compile is Netlist's**: the same compiler (`veriloga_compiler`), command line and time limit
  (`veriloga_compile_timeout`), through the same procs (`veriloga_compile_begin`,
  `veriloga_compile_end`; `veriloga_compile`, which Netlist calls, is those two with a wait between).
  A check compiles each time, so that the warnings of an unchanged view are shown too.
* **The view against the symbol** is Netlist's too (`veriloga_block_netlist`), in its words: a
  module of another name than the cell, a port that is no pin, a pin that is no port, another width;
  as warnings, a direction that differs and a parameter of the symbol the module does not have. Netlist
  stops at the first; a check says every port and pin. The order is no fault: pins go to ports by
  name. The symbol file is read anew (`xschem veriloga_symbol`), and the sheet in the window is
  not touched. No symbol: one line, no error. Where the text does not compile, the comparison
  waits until it does.
* **The compiled file** goes into the netlist folder, beside Netlist's own (`<lib>__<cell>.osdi.check/`),
  and the next Netlist takes it from there and compiles nothing, where the view, every file it includes and
  the compiler are still what the check read (`veriloga_take_checked`). A check never touches the file a
  netlist loads: it can end after an edit and a Netlist, of this program or of another one, and the
  netlist would then be simulated with the older text. Nor does a check of an edited view change what a
  netlist written before the edit gives. Nothing is written into the library. Where that folder cannot be written, or the
  view is not the one Netlist takes, a temporary folder is used and removed, and the window says so.
* **A file that moves during the check** (the view, or one it includes): `vamp.va was changed while it was
  checked: check again.` It counts as an error, and that compile is dropped.
* **"No errors"** is said only where a module was compiled. A view without a module, one the netlister cannot
  read, one that is gone, a symbol that cannot be read, a compiler that ends without making a file: each is
  an error with a sentence of its own. With the option Flat netlist ticked the window says that Netlist
  refuses the view.
* **No compiler**: `The view was not compiled, and the compiler 'openvaf-r' was not found on PATH.
  Install it, or name the compiler in the Tcl variable veriloga_compiler (in your xschemrc), then
  check again.` The ports are compared all the same.
* **The program stays usable** while the compiler runs. A second press brings the window up and
  starts nothing. A compiler that hangs is ended by the time limit, and the window says it.
* The window names the file and **when it was saved**: an edit still in the editor is not seen.

In the Command window and in scripts: `veriloga_check lib/cell ?view?` or `veriloga_check
<file.va>`. It answers the number of errors, says the same lines (kept in `veriloga_check_said`)
and waits for the compiler. The session log holds that line for a press of the menu entry.

`edit_file` takes a line as an optional second word (`editor_line_args`), and hands a path with a
blank to the editor as one word.

## Limits

- One check at a time, for all cells.
- One misspelt port is two errors: the port is no pin, and the pin is no port. Both lines name what they miss.
- The window shows 200 errors and warnings, and 100 lines below one of them, and drops what a compiler writes
  after a million characters; each cut is said.
- Two Netlists of two programs into one netlist folder at once are as before: the later one to end stays.
- An ASE-L state with a run directory of its own netlists there: its first run compiles again.
- The messages are read in the form `openvaf-r` writes them. What another compiler says is shown
  whole, as one error, without a line to open.
- A cell whose symbol is no `subcircuit`: the view is compiled, the ports are not compared.
- Two faults of another kind (a bad range and a missing pin) are said one after the other, as at
  Netlist.
- Quitting the program during a check leaves the compiler's unfinished file in the netlist folder, in a folder
  `<name>.osdi.<process>.<number>.check.tmp`; a Netlist that is killed while it takes a check's file over can
  leave `<name>.osdi.<process>.take.tmp`. Nothing removes them.

## Open (the user's to decide)

1. A check at each closing of the editor, as Virtuoso does it: built since, issue 2447.
2. The words `Compile and Check` and the place of the entry (below `Open (read-only)`).
3. Whether one check at a time is enough.

## Rows

`tests/headless/test_veriloga_compile_check_2443.tcl` (both arms): `A` the answers, `S` the view
against the symbol, `F` the compiled file, `N` what does not move, `E` the editor, `R` the real
compiler, `G` the menu entry and the window (display arm).
