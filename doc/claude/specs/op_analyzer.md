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
| a size the models have no bin for | the size is put back, ngspice is started again (row E10) |
| a current far above what the width carries | the value is cut (`imax_per_w`), with a sentence |
| a current the device cannot carry at this bias | no values, "the device cannot carry ..." |
| no convergence | no values, "no operating point: ..." |
| no answer within the deadline | ngspice is started again on the inputs before; after three tries in a row the window says ngspice stopped answering, and Reset to sim starts it again (rows E12, E12a, E12b) |

## 4. The resident ngspice (`src/opserver.tcl`)

`ngspice -b` on a boot deck whose control section loops on `source <fifo>`. A
request is a script written to the fifo, ending in `echo <marker>`; the answer is
stdout up to the marker line. stderr goes to a file and each answer carries what
arrived there during its request.

* Batch mode because `ngspice -p` needs a terminal or a display to start.
* `stdbuf -oL` because batch mode on a pipe holds its output until exit.
* A guard shell watches the owner's pid and stops ngspice when the owner is gone:
  between requests ngspice blocks opening the fifo and would outlive a dead xschem.
  It then removes the scratch folder too (row V7).
* Every start has its own fifo, so an ngspice of an earlier start that is still
  ending cannot take a request meant for the new one.
* One request at a time, more are queued; every request has a deadline, and one that
  passes it takes the server down (rows V1 to V6).

The working directory is a scratch folder under TMPDIR, removed when the analyzer
is destroyed (row E14).

## 5. Not in prototype 1

* Apply to sheet; pulling a row onto the environment row; right-click on a row.
* Target and knob (design mode).
* Click-to-pick when nothing is selected: key 7 asks for a selection first.
* Saving the top rows; the window's size and place between sessions.
* Bipolar devices, IHP devices, MOS that are not netlisted as a subcircuit,
  sizes written as expressions or with a unit suffix.
* A slimmed-down model deck: the first load reads the whole model library.

## 6. Requests to ngspice

`/home/analog/ngreq_opserver` holds the requests to the ngspice session with a
script that reproduces each point. The window works without any of them and would
use each through a capability variable.
