# OP Analyzer

A window on one transistor. After a simulation with an operating point the user
picks a MOS transistor, and the window opens on that device at the simulation's
bias. The user then changes the device or its bias and reads what that does to the
operating point, without running the whole design again.

This file describes what is built: explore mode (the user changes an input and
reads the operating point) and design mode (the user sets a target, and the tool
finds the knob), and what was decided for what comes after. Code: `src/opserver.tcl` (a resident ngspice), `src/opa.tcl`
(the engine, no Tk), `src/opa_window.tcl` (the window). Suites:
`tests/headless/test_opa_engine.tcl`, `tests/headless/test_opa_window.tcl`.

## 1. What the user sees

    toolbar   aA  Up  Down  Add  Delete                         Mark  Reset to sim
    info      corner, temperature, simulator, where the setup came from
    Device    | picture of the transistor | Operating point: name, now, ref, change
    Environment   (o) VGS [ ]  ( ) ID [ ]   VDS [ ]  VBS [ ]  [ ] gate tied to drain  T [ ]  corner
    Design        [ ] Target  <row>  =  [ ]   Knob  <input>     how the search went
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
* **Design**: a box that switches design mode on, the target (a list of the rows
  of the operating point, the computed ones too) with the value wanted there, and
  the knob (a list: the sizes and counts, the one of VGS and ID that is given, and
  VDS unless the gate is tied to the drain). While the box is ticked the knob's
  field is a found one, like ID when VGS is given, and every change of the target
  or of another input finds the knob again. Ticking the box starts the target at
  the value its row holds, so nothing moves until the user changes it. The
  target's row stands out in the table and reads in the warning colour while the
  target is not met; a few words beside the knob say how the search went (`met`,
  `reached 0.151`, `not met: the nearest is 0.188`). Right-click on a row offers
  "Set ... as target" (which ticks the box), right-click on a field "Use ... as
  knob". Unticking the box leaves the knob at the value found and gives it back
  to the user. Section 3.5.
* **Wheel**: acts on a field only after a click put the keyboard focus there, and
  only on a quantity the user sets. Plain is a normal step, Shift a fast one, Ctrl
  a fine one; the arrow keys Up and Down do the same. The steps are in
  `opa::step` and rows S1 to S12 of the engine suite. On the target's value a
  voltage steps as a voltage input does and every other quantity by a factor
  (`opa::step_target`; rows KT1 to KT3, Z4, Z4b).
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
| Design mode | target first, then the knob; one target at a time (built, section 3.5) |
| Wheel steps | normal, Shift fast, Ctrl fine |
| Wheel focus | only after a click on the field |
| nf and W | follow the symbol |
| Numbers | voltages plain, the rest with a suffix |
| Picture | drawn by the window |
| Windows | one; the code keeps its state per window so that several is a later switch |
| Status line | always says whether the simulation is reproduced |

The user's own words for design mode: a **target** (an output the user sets, say
ID or vdsat) and a **knob** (the input the tool may change, say W, L or VGS); the
tool solves for the knob.

Design mode was built on 2026-11-29 when the user asked for it ("find property
values or environment settings - VGS or ID - for a given target Operating Point
parameter"), before the second questions page was answered. Three things in it
are therefore choices made here and still the user's to rule on:

| Choice | As built |
|---|---|
| How the target and the knob are named | a Design row with two lists, and right-click as a shortcut |
| A found size | lands on the size grid; the target's row shows the value reached there, and the Design row keeps the value asked for |
| A target that cannot be met | the knob goes as far as it can; the row, the Design row and the status line say how near that comes |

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

### 3.5 Design mode

`opa::design_on <id> <target> <knob> ?value?` switches it on (or names another
target or knob while it is on), `opa::set_target` and `opa::step_target` change
the value, `opa::design_off` switches it off, `opa::design` answers what is asked
for and how the last search ended (`how`: `met`, `grid`, `near`, `flat`, `none`,
`budget`, `stopped`; `reached`: the value of the target's row at the knob found).

**The knob** is one input the user would otherwise set (`opa::design_knobs`). While
design mode is on, `opa::is_given` says no for it. The one of VGS and ID that is
the knob cannot stop being the given one, and VDS as the knob cannot be tied to
the gate: `opa::set_drive` and `opa::set_diode` refuse with a sentence (rows
DZ10, DZ10b).

**The knob's range** (`opa::knob_range`; rows KT5, KT6): the device's limits for a
size, the counts that keep every size legal, what the width can carry for a
current, and for a voltage zero to what the model's name says the device is made
for. An end that nothing fixes is measured from the value the window opened
with (a thousand times away for a size, twice the opening bias and 1.8 V at
least for a voltage), not from where the knob stands. With the current given, a
knob that makes the width starts at the width that current needs, on the grid.

**The search** is `opa::seek_next`, which knows nothing of the engine or of
ngspice: given what is known about the target's row along the knob, it names the
next knob value to try or says how the search ends (the rows K hand it
formulas). It works on sizes, counts and currents by their logarithm and on
voltages as they are, and compares values of one sign by their ratio, because
most rows follow a power of the knob.

* Where the knob stands is tried first, and the search stays with the solution
  nearest to it: a point that meets the target ends the search only when no pair
  of neighbours with the target between them lies nearer (rows K5, K5c).
* Two neighbouring points with the target between them are closed in on: the
  line through the nearer one and its neighbour is taken where it lands between
  that point and the middle. When such a trial helped too little, the next one
  is the middle itself: a row that jumps past the target, as at the edge of a
  model bin, is then closed in on by halves (row K13b).
* Without such a pair it walks outward, first to the side on which the row comes
  nearer to the target, then to the other, to the ends of the knob's range. A
  step is at most a factor of four (0.3 V for a voltage), on every device; the
  trials a search has allow for the widest range a device here has (rows K2,
  K2b, K2c).
* Between the two sides the row is looked at more closely next to its nearest
  point, down to an eighth of a step (`opa::_sk_closer`): a hill narrower than a
  step is found there, and a target above the hill ends on its top (row K5e).
* A stretch between two known points that is wider than a step was never
  looked at: the knob was moved by hand since those points were found. It is
  walked from the knob's side before anything is concluded from what lies
  beyond it (row K5d).
* A size ends on the grid and a count on a whole number: of the two values the
  target lies between, the one that comes nearer (rows K1b, DZ3b, DZ12).
* A knob value where the device has no operating point bounds the search on
  that side. Where the row comes nearest to the target next to it, the search
  closes in on the last value that has an operating point (rows K6, K6d, DZ15);
  on the other side it is met once and left alone (row K6c). A search that
  starts at such a value walks away from it until it finds one that has (rows
  K7, DZ18b).
* A row is called flat only when it held one value over the whole range (rows
  K4, K4b, DZ11b).
* A knob that stands outside its range (a size the schematic has below the
  device's smallest) stays there when the target is met there; every other
  trial is inside the range, and a target that is met only between there and
  the range ends at the range's end, as not met (rows K15, K15b). A voltage or a
  current that the user has put beyond its range takes the range with it (row
  KT10). A current that stands at zero starts at the low end of its range (rows
  KT8, DZ18c).
* A search makes at most `opa::seek_max` trials and then ends on the nearest
  point it has (row DZ11d).

**In the engine** every trial is one solve with the knob at the trial value
(`opa::_seek_turn` before every request, `opa::_seek_note` after every answer).
The values of a trial go to the search and are not shown (row DZ4d). When the
search has ended, the knob takes the value found and the live inputs are solved
as ever, which is what the window shows; that solve is the one whose found
quantities go back into the inputs (row DZ3c compares it with a fresh run).

* A change of the target, of another input, of what is given or of the corner
  marks the knob as to be found again (`stale`). During a search such a change
  starts the search again when the trial under way has answered (row DZ8), which
  is the rule of section 3.3 for solves.
* The points of a search serve the next one as long as only the target's value
  has changed (`opa::_seek_sig`), so a notch of the wheel on the target costs a
  few solves, and a target that was met before costs none but the solve of the
  point itself (rows DZ4, DZ4b). Of more points than a search can use the
  nearest are kept (row KT7).
* A switch of what is given, and a target or knob named without a value, wait
  for the search to end as they wait for a solve (row DZ8b).
  `opa::design_pending` says what waits, so that the Design row can show it
  (rows Z12b, Z14); switching off takes it back (`opa::design_drop_pending`;
  rows DZ9c, Z14).
* Reset to sim switches design mode off: the opening point is not one a search
  found (row DZ13).
* The sentences write the target's value and the value reached with four
  figures (`opa::target_text`, row KT4), so that the two can be told apart.

The band of live rows runs on the suite's ngspice (rows DZ) and, when that one
has no safe `reset`, once more on one that has (rows DP).

What can go wrong during a search:

| What | What happens |
|---|---|
| a trial at a size the models have no device for | the search does not use that value, and the sentence names it as a size the models have no device for. An ngspice whose `reset` is safe goes on; any other is loaded again, once, and the search stays away from that value (rows DZ15, DP15) |
| the user's own change is the size the models refuse | found at the first trial, which is the live inputs: put back as after any solve, and the knob is found for the inputs then in force (row DZ16) |
| a trial is not answered in time | the search stops, ngspice is started again, the knob stays where it stood, and the Design row names the knob the trial moved (rows DZ17, DZ18e). What the user changed meanwhile is searched for once ngspice is back (row DZ18d). When it was the trial at the user's own change, that change is put back and the knob is found from there (row DZ17b) |
| no operating point wherever the knob stands | no values, and the status line names the range that was tried (row DZ18a). A row that holds nothing while the device has an operating point is said to have no value |
| the analyzer gives up | the search goes with it, and the Design row no longer says the target is met (rows DZ19, DZ19b) |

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

## 5. Not built yet

* Apply to sheet; pulling a row onto the environment row to make it given.
* In design mode: more than one target at a time; VBS and the temperature as
  knobs. A target that the row crosses twice between two steps of the walk
  outward is seen only next to the row's nearest point. With points of an
  earlier search on one side of the knob only, a solution in the nearest known
  pair is taken though a nearer one may lie on the knob's other side. A search
  that starts
  where the device has no operating point steps over a stretch that has one
  when that stretch is narrower than half a step and reaches neither end of
  the range.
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
