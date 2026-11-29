# OP Analyzer

A window on one transistor. After a simulation with an operating point the user
picks a MOS transistor, and the window opens on that device at the simulation's
bias. The user then changes the device or its bias and reads what that does to the
operating point, without running the whole design again.

This file describes the first prototype (explore mode) and what was decided for
the ones after it. Code: `src/opserver.tcl` (a resident ngspice), `src/opa.tcl`
(the engine, no Tk), `src/opa_window.tcl` (the window). Suites:
`tests/headless/test_opa_engine.tcl`, `tests/headless/test_opa_window.tcl`.

## 1. What the user sees

    toolbar   aA  Up  Down  Add  Delete                         Mark  Reset to sim
    info      corner, temperature, simulator, where the setup came from
    Device    | picture of the transistor | Operating point: name, now, ref, change
    Environment   (o) VGS [ ]  ( ) ID [ ]   VDS [ ]  VBS [ ]  [ ] gate tied to drain  T [ ]  corner
    status line

* **Device** (left): the properties the symbol has and that are plain numbers: W, L,
  nf, mult. Under them W/L, the width of one finger and the total width.
* **Operating point** (right): the rows on top are a copy of the Result Display
  window's summary list for the device (`op_param_lists::effective <class> summary`).
  A name another PDK uses for the same value finds this device's own (`vdss` and
  `vdsat`, `ids` and `id`). Below a heading come the figures the window computes
  (vgs-vth, vds-vdsat, gm/id, gm/gds, id/W, fT as gm over 2 pi cgg) and below a second
  heading everything else ngspice reports for the device. Up and Down move the
  selected top row, Add brings a row up, Delete sends it back. The list lives for
  the session; it is not saved yet.
* **now / ref / change**: `ref` starts as the first solve, which is the simulation's
  operating point when one is loaded. Mark copies the live values into it. Reset to
  sim puts every input, the corner and the reference back.
* **Environment**: VGS and ID are both shown and one of them is selected as the one
  the user sets; the other shows the value found. Switching the selection does not
  move the operating point. "gate tied to drain" makes VDS follow VGS; a device
  whose gate and drain share a net in the schematic opens with the box set and its
  current given. A PMOS reads VSG, VSD, VSB, all positive when the device is on.
* **Wheel**: acts on a field only after a click put the keyboard focus there, and
  only on a quantity the user sets. Plain is a normal step, Shift a fast one, Ctrl
  a fine one; the arrow keys Up and Down do the same. The steps are in
  `opa::step` and rows S1 to S12 of the engine suite.
* **Numbers**: three significant figures; voltages as plain numbers, the rest with a
  suffix (`opa::fmt`). Sizes are shown exactly, as on the schematic.
* **Status line**: after the first solve it says whether the window reproduces the
  simulation (`opa::_compare`: id, gm, gds, vth against what the run saved) or why it
  could not compare.
* **Opening**: Tools > OP Analyzer, or key 7 on the schematic, with one transistor
  selected. There is one window; opening on another device moves it there.

## 2. The user's rulings (2026-11-29)

Answered on the questions page for this feature. Built in prototype 1 unless marked.

| Question | Ruling |
|---|---|
| PMOS names and signs | VSG and VSD, positive |
| What the live values are compared with | one reference and a Mark button |
| Writing sizes back to the schematic | an Apply to sheet button (prototype 2) |
| Rows on top | the window's own list, started from the summary list of key 2 |
| Devices after sky130 MOS | all three MOS prototypes first |
| Requests to the ngspice session | written now: `/home/analog/ngreq_opserver` |
| Opening | menu entry and key 7 |
| Environment row | VGS, VDS, VBS and ID with one of VGS and ID selected; temperature; a corner selector |
| Diode-connected device | opens with its current given |
| Making an output a given | pull it, or right-click it (prototype 2) |
| Design mode | target first, then the knob; one target at a time (prototype 3) |
| Wheel steps | normal, Shift fast, Ctrl fine |
| Wheel focus | only after a click on the field |
| nf and W | follow the symbol |
| Numbers | voltages plain, the rest with a suffix |
| Picture | drawn by the window |
| Windows | one; the code keeps its state per window so that several is a later switch |
| Status line | always says whether the simulation is reproduced |

The user's own words for the mode after this one: a **target** (an output the user
sets, say ID or vdsat) and a **knob** (the input the tool may change, say W, L or
VGS); the tool solves for the knob. `opa::request_text` and `opa::_solved` are the
single-point primitive that solver will call.

## 3. The engine

An analyzer is one id (`opa::new`) with a **context**, **inputs**, **outputs** and a
**reference**. Nothing in the engine below `opa::context_from_instance` talks to
xschem, so it runs on a hand-written context; the engine suite does that.

### 3.1 Context (`opa::context_from_instance`)

Read from the schematic and ASE-L, changing neither:

* the symbol's netlist format, split into its `key=value` items (`opa::tokenize_format`),
  and the unevaluated value of every property those refer to;
* the properties the user changes (the knobs) and the PDK's limits for them
  (`devlim::spec`). A size written as a name starts from the number the name stands
  for: a parameter of the cell, set on the instance that was descended into or by
  the symbol's default, followed level by level to the top, and there a design
  variable (`opa::_resolve_size`; rows X7, X8);
* how ngspice names the transistor inside the fixture (the PDK's `devproc`);
* the run setup: the state the bench's last run used (`ase::runstate_read`), else the
  session's, else the defaults; from it the simulator command, asked without
  changing which simulator ASE-L has in force and without the arguments that
  name a file a run writes (the raw file, the SOA log)
  (`ase::backend::ngspice::run_cmd`), the include, model, parameter and option lines,
  the pre-commands and the temperature, as ASE-L's deck renderer writes them;
  and the start-up file of the bench's own run directory when it has one, copied
  beside the fixture because ngspice reads it from its working directory;
* the bias: the node voltages of the loaded operating point (`opa::net_voltage`,
  which asks xschem for the simulator's name of each net, so a net on a port
  resolves to the level that owns it; row X8), else the device's saved vgs and
  vds, else VGS = VDS = 0.9, each with a note saying so;
* what the simulation saved for the device, for the comparison;
* whether gate and drain share a net.

It refuses, in words the CIW can show, a device that is not a MOS, a format it does
not understand, a size that leads to no number, a device that runs with drain and
source swapped, and a symbol whose formulas it cannot reproduce: the netlist values
it works out must equal the ones xschem writes (row X6 checks three sizes). A value
of the device line that is not a number is written as xschem wrote it, and is
refused if it depends on a size.

### 3.2 Fixture (`opa::deck`)

One device, source on node 0. Every `key=value` of the device line is a deck
parameter `p_<key>`, so a size change is `alterparam` for the values that changed
and one `reset` inside the running ngspice. `alter` on the transistor is never used:
it keeps the old model bin and does not follow the model card's expressions.

The values themselves are worked out in Tcl from the symbol's own formulas
(`opa::eval_raw`), with every number a double and `int()` answering with one, so
that `/` divides as the netlister's evaluator does (rows F3, F8). Only arithmetic
is evaluated; text that would run a command or read a variable is not (row F7).

One set of sources covers the three ways to drive the device, selected by source
values alone (`opa::request_text`):

| | drain | gate |
|---|---|---|
| VGS given | pinned to VREF | VGS |
| ID given | free, current forced by BID | VGS plus a servo (BG) that moves the gate until the drain sits at VREF |
| ID given, gate tied to drain | free, current forced | the drain voltage (EG with gain 1) |

BID backs off when the drain is tens of volts away and BG cannot move the gate more
than a few tens of volts. Without those two limits a current the device cannot carry
makes ngspice search without end. With them the answer is a drain far from VREF,
which `opa::_solved` reports as "the device cannot carry ..." (rows E7, E8).

### 3.3 One solve

`opa::request_text` builds one request: the size changes and `reset` if any, the
sources, `set temp` when the temperature differs from what the circuit has,
`destroy all`, `op`, and one `print` of every value the device has plus the three
node voltages. Two details are load-bearing:

* `set temp`, not `option temp`: in the batch-mode process `option temp` leaves the
  analysis temperature where it was (row T3 compares with a fresh run at 85 degrees).
  `reset` puts the temperature back to the deck's, so it is sent again after one.
* `destroy all`: without it the results of every solve pile up, and after a solve
  that failed `print` would answer with the values of the one before.

Solves are coalesced (`opa::schedule`): while one is in flight a newer change only
marks the state dirty, and the newest inputs are solved when the answer arrives
(row E9). Four rules keep that honest when the user acts during a solve:

* **The reference is one particular solve.** `first` is armed by `opa::new` and
  `opa::reset` only, and the solve it marks is the solve of the opening inputs
  (`in0`), whatever was changed since; the inputs as they are then are solved
  right after it (rows G2, G3). It is taken at the corner the window opened with:
  a corner chosen before the reference exists waits for it (row G8). If the
  ngspice that was asked for the reference is replaced before it answers, the
  reference is asked for again. Reset empties the reference until the new one
  is there.
* **Found values go back only into the inputs that were solved.** The found
  quantity (id, or vgs and vds) is written into the live inputs when they are
  still the ones the answer belongs to; that is what lets a switch of the
  selection leave the point alone (row E4).
* **A switch waits for the solve.** `opa::set_drive` and `opa::set_diode` are held
  while the models load or a solve is under way and run when it has ended, so the
  quantity that becomes given holds the value of the point on screen (rows G3b, G4).
  What is held is dropped by Reset and when the analyzer fails (row E12a).
* **An answer for an ngspice that is no longer the analyzer's is dropped.** Every
  answer carries the count of the ngspice it was asked of (`opa::_cb`); a corner
  change, a restart or closing the window during a solve cannot be mistaken for
  a failed solve (rows G1, G5).

### 3.4 When it goes wrong

| What | What the user gets |
|---|---|
| a size outside the device's limits | the value stops at the limit, with a sentence that stays through the solve (row G7) |
| a size the models have no bin for | the size is put back and the size before it is solved again. An ngspice whose `reset` is safe still has its circuit and goes on (rows E11, SD6, SD6b); any other has lost it and is started again (row E10) |
| a command of a solve that failed, as the pipe server counts them | no values, "no operating point: ..."; the next solve sends every size and the temperature again (row SD8) |
| a current far above what the width carries | the value is cut (`imax_per_w`), with a sentence |
| a current the device cannot carry at this bias | no values, "the device cannot carry ..." |
| no convergence | no values, "no operating point: ..." |
| no answer within the deadline | ngspice is started again on the inputs before; after three tries in a row the window says ngspice stopped answering, and Reset to sim starts it again (rows E12, E12a, E12b) |

## 4. The resident ngspice (`src/opserver.tcl`)

One ngspice process per analyzer answers requests: control-language text in, what
ngspice printed up to a marker line out. `opserver::start` asks the program once
what it can do (`opserver::caps`: a short batch run that prints the capability
variables the fork sets from ver_54 on) and talks to it in one of two ways.

**The pipe way**, for an ngspice that sets `server_version`: `ngspice
--pipe-server`, commands on its standard input, answers on its standard output.
A request ends in `endreply <marker>`; the marker line carries how many commands
of the request did not do their work, and that count is `errors` in the answer
(rows VP1 to VP8). A solve with a count above zero shows no values.

**The fifo way**, for every other ngspice: `ngspice -b` on a boot deck whose
control section loops on `source <fifo>`. A request is a script written to the
fifo, ending in `echo <marker>`. The answer cannot say whether a command failed;
the engine reads that out of the text.

* Batch mode because `ngspice -p` needs a terminal or a display to start.
* `stdbuf -oL` because batch mode on a pipe holds its output until exit.
* Every start has its own fifo, so an ngspice of an earlier start that is still
  ending cannot take a request meant for the new one.

Common to both:

* stderr goes to a file and each answer carries what arrived there during its
  request.
* A guard shell is the parent of ngspice. It watches the owner's pid and stops
  ngspice when the owner is gone, and then removes the scratch folder (rows V7,
  VP7). In the fifo way that is the only thing that ends an ngspice whose xschem
  died: it blocks opening the fifo. The pipe server ends by itself when its input
  closes or the reader of its output is gone; it does so before the dying owner
  has been collected by its parent. So an owner that has ended and was not
  collected counts as gone, in the watch and after it (rows V7b, VP7b).
* An ngspice that ends by itself takes the server down, and the guard then ends
  soon (rows V9, VP9). What ngspice said before it ended goes to the first
  request somebody waits for (rows V10, VP10).
* The guard signals its command only while the command is its own child: not
  after it has ended by itself, and with the second, unconditional signal only
  when the first was not obeyed (rows GS1 to GS3).
* One request at a time, more are queued; every request has a deadline, and one that
  passes it takes the server down (rows V1 to V6, VP1 to VP6). The engine then
  starts another.
* A request written to an ngspice that has ended fails, and the server is down.
  That rests on xschem ignoring SIGPIPE, which Tcl sets up at its start and
  `filter_data` (src/save.c) leaves as it found it (row F1 of the window suite).

The working directory is a scratch folder under TMPDIR, removed when the analyzer
is destroyed (row E14).

`opserver::transport` (the namespace variable, `auto` or `fifo`) keeps every
server on the fifo way when set to `fifo`.

### 4.1 The deck ngspice saves of a fixture

Reading the model library is what makes the window slow to open. An ngspice that
sets `savedeck_version` writes the deck it built the circuit from, with the
libraries read and pruned (`savedeck`), and builds the circuit again from that
file without reading them (`loaddeck`). The engine uses this in the pipe way
(`opa::_load`, `opa::_saved_base`):

* The context names a folder (`cache`). From the schematic it is `opa_cache` in
  the user's xschem folder; `opa::cache_root` names another one, or `none`.
  Per fixture it holds `<name>.spice`, the fixture, and `<name>.deck`, what
  ngspice saved of it.
* The fixture is sourced from that folder, not from the scratch folder: ngspice
  takes a saved deck only while every file it was read from is where it was, with
  the same text, and the fixture is one of those files.
* What is kept is the fixture without the instance's name and with everything else
  that decides which models are read written into it as comments: the program,
  its arguments, the pre-commands, and the start-up file of the bench's run
  directory (`opa::_saved_text`). A start-up file in HOME is not in the text:
  every session reads it, and what it sets acts at each load.
* A saved deck is offered to ngspice only when that text equals this analyzer's
  but for the device's own sizes, which are the `.param` lines below a marker
  line (`opa::_shape`, `opa::_saved_usable`). The head above the marker stays
  whole, so a design variable is part of the comparison whatever its name (rows
  SD10, SD10b). The name of the file is a sum of the text and decides nothing.
* The saved deck holds every model bin of the device and the sizes of the device
  it was saved for. After a load every size is sent with the first solve (row
  SD2), and a later size change reaches another bin as usual (row SD3).
* The same after a load from the files: another xschem may have written the kept
  fixture since, with its own sizes, so every size is sent with the first solve
  (row SD1). The kept fixture is written anew with every such load (row SD4):
  what is there may hold sizes the models refuse, left by an analyzer that failed
  on them (row SD11).
* A load from the cache folder that counts an error is done once more from a
  fixture of the analyzer's own in the scratch folder, as an ngspice without
  saved decks is loaded, and nothing is saved. The count may come from a kept
  fixture that another xschem wrote in that moment, or from a command of a
  control section in an included file, which says nothing about the circuit
  (row SD12).
* Whether a saved deck is out of date is ngspice's question: it refuses one when a
  model file, the fixture or the program itself has changed. A refusal is no
  failure: the fixture is read from its files and saved again (row SD4).
* Another corner, temperature of the run, design variable or model setup is
  another fixture with a saved deck of its own (rows SD5, SD5b, SD10). The folder
  keeps the newest fixtures and removes what a writer that was stopped left
  behind (`opa::_saved_prune`, row SD9).
* A folder whose path is not made of plain characters keeps none: ngspice takes
  the path as one word of a command, and its command language has a use for most
  other characters (`opa::_cache_path_ok`; rows SD7, SD7b, SD7c).

The pre-commands are sent as a request of their own before the load, so that the
count of the load is about the load alone.

## 5. Not in prototype 1

* Apply to sheet; pulling a row onto the environment row; right-click on a row.
* Target and knob (design mode).
* Click-to-pick when nothing is selected: key 7 asks for a selection first.
* Saving the top rows; the window's size and place between sessions.
* Bipolar devices, IHP devices, MOS that are not netlisted as a subcircuit,
  sizes written as expressions or with a unit suffix.
* With an ngspice that has no `savedeck`, every load reads the whole model
  library.
* An interrupt at the deadline of a solve (the pipe server takes one): a solve
  that passes its deadline still takes the server down.

## 6. Requests to ngspice

`/home/analog/ngreq_opserver` holds the requests to the ngspice session with a
script that reproduces each point, and that session's `RESPONSE.md`. The fork
answers them from ver_54 on. The pipe way and the saved decks are found by a
capability variable, the safe reset by the sentence it prints, and the window
works without any of them.

| Variable | What the window does with it |
|---|---|
| `server_version` | the pipe way of section 4 |
| `savedeck_version` | the saved decks of section 4.1 |
| `safereset_version` | nothing reads the variable: a circuit that was kept is known by the sentence `reset failed, the circuit is as it was` in the answer, and then there is no restart (section 3.4) |
| `rebin_version` | nothing: the window never uses `alter` on the transistor |
| `opvmax_version` | nothing: the fixture bounds its own sources, for every ngspice |
