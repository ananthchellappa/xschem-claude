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
  `<library>__<cell>.osdi`, with a note `<that name>.from` of the files it was made from
  (the view and every file it includes, each with its size and a sum of its text). It is
  made again only when it is missing or the note is not what the files are now
  (`veriloga_compile`; see the repair pass below).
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
  the model line. `m` is no parameter of the module: it is the simulator's multiplier, which
  the device line takes (`m={m}`; see the repair pass below).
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
| the view does not compile | correct the view; the compiler's first six lines follow, indented, and all of them are in `<compiled file>.log` |
| the compiler does not end within `veriloga_compile_timeout` | correct the view or set a longer time |
| a port of the module is no pin of the symbol (also one bit of a bus) | give the symbol the pin, or take the port out |
| a pin of the symbol is no port of the module (also one bit) | give the module the port, or take the pin off |
| the view holds no module named as the cell | name the module as the cell (the line lists what the view holds) |
| a port's range cannot be worked out from the text (`[N-1:0]` with a parameter `N`; numbers, sums of numbers and macros of them are read) | write it in numbers |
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
   cell of one name get two files; two netlist folders compile twice.

## Fenced

`tests/headless/test_veriloga_view_netlist_2405.tcl`, in both lists of
`tests/run_regression.tcl`. Rows `P` read the view's text, `L` find the view, `N` the
netlist and the compiled file, `S` simulate on every ngspice of the machine (PATH's and
`/usr/bin/ngspice`), `D` the doors, `R` the refusals, `K` what does not move (golden
netlists written by the code before). The rows that need the compiler, `timeout` or a
simulator print a `skip:` line that names what is missing. Fixtures:
`tests/headless/fixtures/veriloga_view/`.

Rows `U` (repair pass): a block that no placement netlists from is what the code before
wrote. Seen red at `9a40a155c` (the first build), with this suite: `P6` to `P9`, `U1`, `U3`,
`U5`, `U7` to `U10`, `R9`, `R18` to `R20`, `R22`, `R24` to `R29`, `N1`, `N5` to `N9`, `N12`
to `N16`, `N18` to `N21`, `R12` to `R14`, `S8` to `S10`; `R19` also by a mutant of
`veriloga_compile` that leaves the part file.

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

## The repair pass (2026-12-29, after a second reading)

What the first build got wrong, each seen with the reader's own cells before it was
repaired, and what holds now. Measured on `/usr/bin/ngspice` and on PATH's `ngspice`.

1. **A multiplier on a placement reached nothing** (`x2 n vg gg=1e-3 m=2` simulated as
   `m=1`, without a word): ngspice hands a subcircuit's `m` to the devices it knows, not to
   a compiled one. The device line now takes it, `N1 <nodes> <cell>_va m={m}`, and the
   `.subckt` line of a Verilog-A block declares it, `m={1}`: ngspice knows `m` only in a
   subcircuit that some line calls with one, and `spice.awk` takes a plain `m=1` off a
   `.subckt` line, so the default is written in braces (both builds read it). A multiplier
   of the symbol's own template is taken off that line. Simulated on both builds (row
   `S8`): 1 mS behind 1 k from 1 V gives 0.5 V with no `m`, 0.333333 V with `m=2`, 0.25 V
   with `m=3`, 0.333333 V with `M=2`, 0.333333 V inside a subcircuit placed with `m=2`,
   0.2 V for a vector of two with `m=2`, 0.5 V for a cell no placement gives an `m`: once,
   never twice.
2. **The compiled file was not made again after an included file changed**, or after the
   view was put back as an older file. The note beside the compiled file (`<file>.from`)
   now holds, for the view and every file it includes to any depth, the path, the size and
   a sum of the text (`zlib crc32`); the file is made again when the note is not what the
   files are now, whatever their times. A standard header that is not beside the view
   (`disciplines.vams`, `constants.vams`) is noted as passed over. A netlist with nothing
   changed compiles nothing (rows `N6`, `N17`). Rows `N5`, `N7`, `N8`, `N16`, `S9`.
3. **Ports and parameters that come from an included file or a macro were not read**, so a
   value the symbol set was dropped with an untrue warning, or a true symbol was refused.
   The view is now read as the compiler reads it (`veriloga_read`): `include` beside the
   including file, then beside the view; macros with and without arguments; `ifdef`,
   `ifndef`, `elsif`, `else`, `endif`, `undef` with the macros of the text so far;
   `aliasparam` as a second name of a parameter (the model line then writes the module's
   own name: `gain={g}`); the declarations inside an `analog function` are no ports of the
   module. Where a port or a parameter can be declared and the text cannot be read exactly
   the view is REFUSED with the file, the line and a cure: a macro no file defines, a macro
   called without its arguments, a directive behind other text of its line or other text
   behind a directive (`ifdef X parameter real g = 1; `endif` on one line; row `P10`), a
   file that is not found. A test of a name the compiler itself defines is read by a list
   (Limit 12). The warning for a parameter the module lacks is said only where the
   parameters were read whole. Rows `P6` to `P9`, `N18`, `R20` to `R23`, `S10`.
4. **The view was asked for a block that no placement netlists from** (a cell whose every
   placement names a schematic of its own or is left out of the netlist): a compile, a
   refusal or a flat-netlist error on a netlist that the code before wrote without one.
   The netlister now marks a cell at the line of a placement that netlists from the cell's
   own block; a block nobody marked is written as before (rows `U1` to `U8`, golden files
   by the code before, hierarchical and flat). Where the cell's block comes up BEFORE such
   a placement is met (the top sheet places it only with a schematic of its own, or
   switched off, and a subcircuit placed after it holds a plain one), the netlister runs
   its pass once more by itself: the fourth pass below, rows `U9` to `U12`.
5. **Sentences.** A pin, a port or a parameter that differs from its partner only in the
   case of its letters is named in both spellings (rows `R26`, `N19`); two parameters of
   the module that differ only in case are refused when the symbol sets both (ngspice
   reads them as one name; row `R25`); a string parameter that the symbol sets is refused
   (a SPICE subcircuit cannot hand a string down; row `R24`); the sentence for a pin that
   the symbol's `format` leaves off the subcircuit line names `spice_ignore=true` first,
   and that cure is followed by a row and a simulation (rows `R27`, `R28`, `S11`); a
   netlist folder whose path holds an apostrophe, a dollar or a semicolon (or a bracket
   together with a blank) is refused: ngspice cannot read the load line (row `R29`).
6. **All of what the compiler said** is kept in `<compiled file>.log` in the netlist folder
   until a compile succeeds; the sentence names the file, and Tcl's own last line is no
   longer among the compiler's (rows `R9`, `R18`, `R14`). A compiler that fails after it
   wrote a part of its file leaves no part (row `R19`).
7. **A symbol whose own `schematic=` names a file that is not there** and whose cell has a
   view: the view is its body, and one `Warning:` line now says that the named schematic
   is missing (row `N22`, seen red by a mutant with the line taken out).

## Limits added by the repair pass

10. **A module parameter named `m`** (or `M`: ngspice folds the case). ngspice takes that
    name for the multiplier, and on the compiled device's line it is the module's own
    parameter, a model's: a device line with `m={m}` ends the deck on both builds
    (`unknown parameter (m)`). So for such a cell, and only for it, the device line
    carries no multiplier and the `.subckt` line declares none. The deck loads and
    simulates; a multiplier set on a placement of that cell (`m=2`) reaches nothing in it;
    the module's own `m` is not handed down and keeps the module's value. One `Warning:`
    line per such cell and netlist says all of it and the cure, to rename the parameter in
    the view. Rows `N25`, `N28`, and `S14` on both builds (a cell beside it keeps its
    multiplier). Where the symbol of such a cell sets an `m` that is not a whole number
    (`m=0.5`: a diode's grading coefficient), an older rule of `spice.awk` for every
    `.subckt` line (it takes ` m=` and the digits behind it off; the same before this
    issue) leaves `.5` on that line; the closing reader measured that both ngspice builds
    read the deck without a word about it and simulate (no row). The cure is the warning's:
    rename the parameter. `spice.awk` is not changed here.
    (Issue 2424, 2026-12-30: the rule takes the whole value now, nothing is left of `m=0.5`.)
11. **Nothing is remembered from one netlist to the next.** Where a cell's own block comes
    up before the first placement that uses it, every netlist of that sheet walks the
    sheets twice (R521 below); the first pass's file is not kept and its messages are not
    said. A second pass that still met a block written with nothing inside would say one
    `Error:` line and the netlist would count as failed: the second pass walks the sheets
    the first one walked, no sheet is known that reaches that line, and no row does. With
    the memory went a first netlist refused with "Netlist again" that left a file with an
    empty subcircuit, and a refusal for a block that a sheet had stopped using.
12. **The names the compiler itself defines** are a list, the Tcl variable
    `veriloga_compiler_macros` (default `__VAMS_COMPACT_MODELING__ __OPENVAF__`; row `N27`
    asks the compiler in use: a parameter on each side of a test of every name of the list
    and of two names that are not on it, and the compiled file holds the side the reader
    took). A designer with another compiler sets the list in `xschemrc`. Every other name,
    of two underscores or not, is defined only where the text defines it, and no test of a
    name is refused (rows `P8`, `P11`, `P12`, `R22`, `N23`, `N24`, `S12`, `S13`). A list
    that does not fit the compiler in use reads the other branch: a parameter of that
    branch is then missed, or one the symbol sets is said to be no parameter of the module
    (row `R23`).
13. **A macro whose name looks like a constant of the standard headers** (`M_PI`, `P_Q`),
    used while a standard header was passed over, is taken as that header's number,
    wherever it stands (a `parameter`, a `localparam`; rows `P11`, `N23`, `S12`). The
    netlister does not read the compiler's own headers. Without such a header the same
    name is a macro no file defines, and is refused where a declaration can stand.
14. **The read of a view is kept in the running program** while nothing it was read from
    has moved: every file read has its size and its time, no file stands where an included
    one was looked for and not found, the list of Limit 12 is the same (rows `N30`, `N31`).
    A file changed less than two seconds before the read is not trusted, and that read is
    not kept; a refused read is not kept. A file changed with BOTH its size and its time
    put back to what they were is not seen until another file of the view moves or the
    program is started again (no row).
15. **A value in quotes that holds a blank** (`m="2 * k"`) on the symbol's template is not
    taken whole off the `.subckt` line.
16. **The note beside the compiled file names the compiler** on its last line: the program
    as the links resolve it, its size and its time (rows `N5`, `N29`). Another program in
    `veriloga_compiler`, or the same one after an update, compiles a view again at its
    next netlist; a compiled file whose note has no such line (made before this) is made
    again once. With no compiler to be found, a compiled file made from the same texts is
    taken as it stands.
17. **ngspice prints a warning of its own at every run** for the `.subckt ... m={1}` line
    of a cell with a view (`Warning: m=xx on .subckt line will override multiplier m
    hierarchy!`, both builds). The multiplier of the sheets above is not overridden: a
    subcircuit placed with `m=2` around the cell multiplies once (row `S8`). Nothing takes
    that line of the simulator away.
18. **In a flat netlist** the line said for a block with nothing inside (issue 2406) does
    not name "give the cell a Verilog-A view" among its cures: a flat netlist that uses
    such a cell is refused (Limit 3). Row `W9` of
    `tests/headless/test_empty_block_said_2406.tcl`.
19. **A number of a range is decimal**, with or without zeros in front, alone or in a sum
    (`[010-1:0]` is ten bits, `[08-1:0]` eight): the zeros are taken off before the sum is
    worked out (rows `P19`, `P20`, and `N32` against the compiler). A based number
    (`8'd10`, `'h10`) is not worked out: the range is marked, and a symbol's bus on it is
    refused with "is not written as two plain numbers". A division in a bound rounds as
    Tcl rounds (down), which differs from the compiler only below zero (no row).

## The fourth pass (2026-12-29, after the closing read)

What the closing read found in the repair, and what holds now.

1. **A string in the arguments of a macro call** (R519). The reader cut an argument at a
   comma inside a string and counted a bracket inside one, so every parameter declared
   through a macro with a description (`"first, with a comma"`) was lost, with an untrue
   warning or none. `veriloga_pp_expand` now takes a string as one piece of an argument
   (an escaped quote stays inside) and puts the arguments in in one pass, not inside a
   string of the macro's text. Rows `P13`, and `N26` with the compiler: the compiled file
   holds every name the reader took. An argument is put in as it is written (row `P19`: a
   range written `010` is ten, not the 8 that Tcl's `expr` makes of it).
2. **A test of a name of two underscores** (R520) was refused, or passed over, as "the
   compiler's own": the compiler here defines two such names, and real texts test others
   that it does not define. Limit 12 says what holds now. And a string is read before a
   directive is looked for: `"... uncomment \"`define X\" ..."` in a `$strobe` or in an
   attribute is text (row `P14`).
3. **A module with a parameter named `m`** (R518): Limit 10.
4. **The order of rows `U9`/`U10`** (R521): a first netlist that answered 1 with "Netlist
   again" left a file with an empty subcircuit, which both simulators read without a
   word; a program started for one netlist never got a right file. Now, when a pass ends
   with a cell used that was not asked for, `global_spice_netlist()` runs the pass ONCE
   more by itself, knowing what the first pass used, and the answer, the messages and the
   file are the second pass's. Rows: `U9` (the first netlist answers 0 with the device in
   the file), `U10` (a program of its own, `xschem -x -q -n -s`, exits 0 with the right
   file), `U11` (the top placement switched off with `spice_ignore=true`), `U12` (two
   windows by turns, on a display). A block nobody uses is still not asked (rows `U1` to
   `U8`).
5. **The compiler in the note** (R523): Limit 16. **The read kept** (R522): Limit 14.
6. **Rows for refusals that had none** (R524): a directive behind other text of its line
   (`P15`), other text behind an `undef` (`P16`), a file that includes a file that is being
   read already (`P17`), an included file that cannot be read (`P18`).
7. **A width with a zero in front inside a sum** (R556, the second closing read):
   `veriloga_range` handed `010-1` to Tcl's `expr`, which reads `010` as eight and ends on
   `08`: the reader made eight terminals where the compiler makes ten, a true symbol was
   refused, and `08` was refused for a reason that was not the reason. Limit 19.
