# 2405 — A cell that has a symbol and a Verilog-A view and no schematic netlists from that view

**STAMP:** `v1 claim=fixed tree=7c1a45b49 stamped=2026-12-29 fix=taken open=7`

## What a designer did and saw

A cell `vamp` of a library has two views: a symbol (type `subcircuit`, pins `in` and `out`,
parameters `gain=2 offset=0`) and a Verilog-A view `vamp.va` whose module `vamp(in, out)`
has the parameters `gain` and `offset`. It has no schematic: the Verilog-A text IS the
cell. A bench places it twice and is netlisted for ngspice.

The netlist held this for the cell, and nothing was said (the netlister answered as for
any clean sheet):

```text
.subckt vamp in out  gain=2 offset=0
.ends
```

ngspice takes a subcircuit with nothing in it without a word. The outputs of the two
amplifiers floated; the run "worked". To get a real simulation the designer had to compile
the view by hand, write a subcircuit by hand that holds a device of the compiled module,
and put a `pre_osdi` line into the bench's own commands (in ASE-L: into the state's
pre-commands), for every cell and every bench.

## What it does now

Where `spice_block_netlist()` would load a schematic that is not there, it asks for the
cell's Verilog-A view (`veriloga_block_ask()`, `src/spice_netlist.c`;
`veriloga_block_netlist`, `src/library_defs.tcl`). A cell that HAS a schematic is not
asked about: its netlist is byte for byte what it was.

* **The view** is what `cellview_sibling_path <symbol> veriloga` answers: the cell's view
  `veriloga` in a nested library (`<lib>/<cell>/veriloga/<cell>.va` or `.vams`), the file
  `<cell>.va` or `<cell>.vams` beside the symbol in a flat folder of the search path.
* **The module** is the one named as the cell. Its ports (with ranges and directions) and
  its parameters are read from the view's text (`veriloga_modules`): both header forms,
  comments, strings and attributes are no code.
* **The compile** runs the compiler the Tcl variable `veriloga_compiler` names (default
  `openvaf-r`, looked up on PATH), bounded by `timeout` (`veriloga_compile_timeout`,
  default 120 s). The compiled file goes into the NETLIST FOLDER, never into a library:
  `<library>__<cell>.osdi`, with a one-line note `<that name>.from` of the view it was made
  from. It is made again only when it is missing, is not newer than the view, or was made
  from another file (`veriloga_compile`).
* **The body** is one comment, ONE device line and ONE model line:

  ```text
  .subckt vamp in out  gain=2 offset=0
  * the Verilog-A view of cell vamp: <library>/vamp/veriloga/vamp.va
  N1 in out vamp_va
  .model vamp_va vamp gain={gain} offset={offset}
  .ends
  ```

  The `.subckt` line is the one the symbol always gave, so every instance line stays what
  it was. Pins go on ports BY NAME. The bits of a bus port stand LOWEST INDEX FIRST on the
  device line whichever way the range is written (`[3:0]` and `[0:2]` alike): that is the
  order openvaf-r's compiled module takes its nodes in, read from a simulation whose answer
  depends on it. Parameters go BY NAME on the model line: a value set on an instance
  (`x1 in o1 vamp gain=3`) reaches the module through the subcircuit's own parameter, also
  read from a simulation. (ngspice refuses a module's parameter on the device line:
  `unknown parameter`.)
* **The load** is written by the netlist itself, behind the cell's `.ends`, once for a
  compiled cell however often and however deep it is used:

  ```text
  **** begin user architecture code
  .control
  pre_osdi <netlist folder>/<library>__vamp.osdi
  .endc
  **** end user architecture code
  ```

  ngspice runs `pre_osdi` before it reads the circuit, wherever the block stands. A path
  that holds a blank is written in single quotes (bare and in double quotes ngspice does
  not take it). No pre-command is needed anywhere.

Measured on stock ngspice (`/usr/bin/ngspice`) and on the fork build of this PC, for a flat
bench, a cell used twice, and a cell inside another subcircuit that is itself used twice;
and through the three doors, each from a fresh start with nothing set up: `xschem netlist`
and a simulator run of the file, the editor's Simulate, and an ASE-L run of a state made
fresh for the bench (the compiled file is then in the run directory).

### What is said

* A parameter of the symbol that the module does not have: `Warning: Symbol <sym>: <name>
  is a parameter of the symbol and no parameter of module '<cell>' (<view>): a value set
  for it on an instance reaches nothing.` It stays on the `.subckt` line and is left off
  the model line. `m` is never handed down: on a subcircuit line it is the simulator's own.
* A parameter of the module that the symbol does not have keeps the module's own default;
  nothing is said (a module's inner parameters need not be on the symbol).
* A pin whose direction is not its port's: `Warning: ... pin 'x' is 'in' and port 'x' is
  'output' ... The netlist is written; make the two agree.`

### What is refused

Each refusal is ONE line that begins `Error: Symbol <sym>: cell '<cell>' has no schematic
and a Verilog-A view (<view>)`, names what is wrong and the cure, and ends `No subcircuit
is written for '<cell>'.`:

| what is wrong | the cure the line names |
|---|---|
| the compiler is not on PATH | install it, or name it in `veriloga_compiler` |
| the view does not compile | correct the view; the compiler's first six lines follow, indented |
| the compiler does not end within `veriloga_compile_timeout` | correct the view or set a longer time |
| a port of the module is no pin of the symbol (also one bit of a bus) | give the symbol the pin, or take the port out |
| a pin of the symbol is no port of the module (also one bit) | give the module the port, or take the pin off |
| the view holds no module named as the cell | name the module as the cell (the line lists what the view holds) |
| a port's range is not two plain numbers (`[N-1:0]`) | write it in numbers |
| the compiled file cannot be written into the netlist folder | set a netlist folder that can be written |
| the netlist is flat (`flat_netlist`) | untick the flat netlist |

After a refusal the netlist holds two comment lines in the cell's place and NO `.subckt`
line for it, so no simulator can run an empty box:

* `xschem netlist` answers 1; the line is in `xschem netlist -messages`, in the text of
  the ERC window and in `xschem get infowindow_text`, as the netlister's other errors
  are. What the editor does at that answer (its ERC window after a netlist with errors)
  it does here by the same road; that was not looked at on a screen.
* The editor's Simulate, run on that file, ends with the simulator's own `unknown subckt`
  at the first instance of the cell and no results file.
* ASE-L (`ase::netlist_in_place`, the netlist step of every run) ends there with the
  netlister's sentence: no simulator is started and no log of a run is written.

## Limits

Each was measured on 2026-12-29 at the tree of the stamp plus this change, unless it says
otherwise.

1. **Only a SPICE netlist uses the view.** The Verilog, VHDL, Spectre and tEDAx netlists
   of the bench are byte for byte what they were (rows `V2405-K1` to `K4`): their block of
   the cell is as empty as before. Issue 2406 says a line there.
2. **A netlist for LVS (`lvs_netlist`) does not use the view**: byte for byte what it was
   (row `V2405-K5`). A compiled device is nothing a layout can be compared with.
3. **A flat netlist is refused** (row `V2405-R16`). Measured before the refusal was
   written: `src/flatten.awk` takes the device line and the model line as they stand, so
   every copy of the cell had one device name on the block's own net names: a wrong
   circuit.
4. **A file for each block (`split_files`)**: the cell's own file holds its subcircuit and
   its load block (row `V2405-N15`); a deck that `.include`s it simulates right (a hand
   deck on both simulators).
5. **A view with several modules**: the one named as the cell is used; the others are
   compiled into the same file and loaded with it. Simulated right on both simulators.
6. **A descend into the cell** (the `e` key on an instance) does what it did: the next
   level is an empty sheet named `<cell>.sch`, and the status line says `Descend: could not
   load ...`. The same on the code before.
7. **An ngspice without OSDI** was not measured: both simulators of this PC have it. Such
   a build does not know `pre_osdi`.
8. **Names are compared as written**: a pin `IN` is not the port `in`, a parameter `Gain`
   not `gain` (ngspice itself folds case). The refusal or the warning says which name.
9. **One compiled file for a netlist folder, library and cell.** Two libraries that hold a
   cell of one name get two files; two netlist folders compile twice (about 30 ms for the
   fixtures here).

## Fenced

`tests/headless/test_veriloga_view_netlist_2405.tcl`, in both lists of
`tests/run_regression.tcl`. Rows `P` read the view's text, `L` find the view, `N` the
netlist and the compiled file, `S` simulate on every ngspice of the machine (PATH's and
`/usr/bin/ngspice`), `D` the doors, `R` the refusals, `K` what does not move (golden
netlists written by the code before). The rows that need the compiler, `timeout` or a
simulator print a `skip:` line that names what is missing. Fixtures:
`tests/headless/fixtures/veriloga_view/`.

Seen red: on the code before, every row but `L1` to `L3`, the `K` rows, `R7`, `R11`,
`R13`, `N3` and `N4`; by a mutant of `src/library_defs.tcl` or `src/spice_netlist.c` each
of `K5` to `K8`, `R7`, `R11`, `R13` and `N3`. Not seen red: `L1` to `L3` (the lookup this
issue stands on was there before it), `K1` to `K4` and `N4` (they hold code this issue does
not change).

## Still open

1. The Spectre netlist could take the view itself (`ahdl_include`); it does not.
2. A flat netlist is refused, not flattened.
3. A descend into such a cell does not open the view's text.
4. An ngspice without OSDI is not measured, and nothing asks the simulator whether it has
   it before the netlist is written.
5. Names of pins, ports and parameters are compared as written, not as ngspice folds them.
6. A parameter of the symbol that the module lacks is a warning; whether it should refuse
   is the user's to say.
7. The view is compiled by the netlister, in the foreground: a view that takes long to
   compile holds the editor for that time, bounded by `veriloga_compile_timeout`.
