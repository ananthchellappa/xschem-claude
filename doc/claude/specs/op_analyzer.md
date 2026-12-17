# OP Analyzer

A window on one transistor. After a simulation with an operating point the user
picks a MOS transistor, and the window opens on that device at the simulation's
bias. The user then changes the device or its bias and reads what that does to the
operating point, without running the whole design again.

This file describes what is built: explore mode (the user changes an input and
reads the operating point), design mode (the user sets a target, and the tool
finds the knob), Apply to sheet, and the two commands that do the same without
the window (`op_analyze`, `op_design`); and what was decided for what comes after. Code: `src/opserver.tcl` (a resident ngspice), `src/opa.tcl`
(the engine, no Tk), `src/opa_window.tcl` (the window). Suites:
`tests/headless/test_opa_engine.tcl`, `tests/headless/test_opa_window.tcl`,
`tests/headless/test_opa_mismatch_sigma_2282.tcl` (the row of section 3.8).

## 1. What the user sees

    toolbar   aA  Up  Down  Add  Delete         Apply to sheet  Mark  Reset to sim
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
* **sigma(dVGS)**, the first of the computed rows: the standard deviation of the
  difference of the gate voltages of two transistors of this size, each at this
  drain current, from the model's own mismatch terms. To the right of the row's
  figures, in a column of its own, stand the words `2 FETs eq size`; where the
  model has no mismatch term, or the figure cannot be worked out, words stand
  there and the row has no number. Section 3.8.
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
  the knob (a list: the sizes and counts, `W*L` (the width and the length together,
  at the W/L they have; section 3.5), the one of VGS and ID that is given, and
  VDS unless the gate is tied to the drain). While the box is ticked the knob's
  field is a found one, like ID when VGS is given, and every change of the target
  or of another input finds the knob again. Ticking the box starts the target at
  the value its row holds, so nothing moves until the user changes it. The
  target's row stands out in the table and reads in the warning colour while the
  target is not met; a few words beside the knob say how the search went (`met`,
  `reached 0.151`, `not met: the nearest is 0.188`). Right-click on a row offers
  "Set ... as target" (which ticks the box), right-click on a field "Use ... as
  knob". Unticking the box leaves the knob at the value found and gives it back
  to the user. Between the knob and those words stands a button: **Stop** while a
  search is under way (it cannot be pressed otherwise), which ends the search at
  once and leaves the knob at the nearest value found so far (`stopped: the
  nearest is 0.188`); after such a stop it reads **Search**, and nothing is
  searched for until that is pressed or the target, its value or the knob is
  changed (`opaw::stop_button`; rows ZS1 to ZS8 and T6b of the window suite).
  Section 3.5.
* **Wheel**: acts on a field only after a click put the keyboard focus there, and
  only on a quantity the user sets. Plain is a normal step, Shift a fast one, Ctrl
  a fine one; the arrow keys Up and Down do the same. The steps are in
  `opa::step` and rows S1 to S12 of the engine suite. On the target's value a
  voltage steps as a voltage input does and every other quantity by a factor
  (`opa::step_target`; rows KT1 to KT3, Z4, Z4b).
* **Numbers**: three significant figures; voltages as plain numbers, the rest with a
  suffix (`opa::fmt`). Sizes are shown with every figure they have, as on the
  schematic (`opaw::field_text`; written with the same figures by
  `opa::size_text`), and are typed in the sheet's unit. A size typed with a unit
  of length is read as the metres it says, and the status line says so
  (`opa::parse_input`): `4u`, `500n`. The unit says it, not the value: `u`, `n`,
  `p`, `f` and `a` are never the sheet's unit. Everything else is: a plain
  number, a power of ten, and `m`, a thousandth of the sheet's unit as it is of
  a volt (`350m` is 0.35). What `m` after a size should mean is the user's to
  rule.
* **Apply to sheet**: writes the sizes the window shows (W, L and the counts, a
  size that design mode found included) to the transistor on the schematic.
  Section 3.6.
* **Tips**: every control says what it does when the pointer rests on it: the
  buttons, the fields, the boxes, the lists, the operating point, the picture and
  the status line (row T1 walks the window for them). The tip is a small window
  in the window's own font, so it grows with aA; it stands under the control, or
  above it where the screen has no room below, never over the control
  (`opaw::tip_place`). A tip taller than the room before the control that stands
  under its own (`opaw::tip_under`: the Design row's first control, for the
  operating point) goes beside the window instead, level with the control's
  top, right of the window or else left of it, so that it lies over nothing of
  the window (issue 2282); with room on neither side (a screen 1366 wide has
  it only with the window at an edge) it goes above the control, and with no
  room there under it (issue 2315). Each of these places is taken only where
  it holds the tip whole on the screen; where none does, the tip is moved
  onto the screen and lies over one end of the control, never over the row
  the pointer is on (`opaw::tip_place`).
  The `<Enter>` that a right-click menu of the window brings when it closes
  arms no tip (`opaw::tip_after_menu`): the tip comes when the pointer has
  left the control and come back. (Only an `<Enter>` of the control the
  pointer was on when the menu went counts as the menu's, and only within
  `opaw::tip_menu_wait` of the menu's going, which `opaw::tip_menu_gone`
  notes; the lists of the boxes are no such menu.) It goes by itself after `opaw::tip_linger`, so the tip of
  the operating point does not lie over the row under it while the numbers are
  read. It also goes when the pointer leaves, on a click, on a key and
  on a turn of the wheel: its bind tag is the control's first, so the wheel and
  the arrow keys of a field, which end the event there, still take it down. A
  field's tip says how to set it or why it cannot be typed into: found from the
  other of VGS and ID, the knob of the Design row, following the gate, the models
  loading, the analyzer stopped. The Apply to sheet button's tip says the same
  about itself (`opaw::apply_tip`). Rows T1 to T6 of the window suite.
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

Answered on the second page, 2026-11-30, after design mode had been built:

| Question | Ruling |
|---|---|
| Target and knob on the user's screen | "It does what I meant" |
| The wheel with Shift and Ctrl | "All of it works" |
| How the target and the knob are named | the Design row with two lists, and right-click as a shortcut (as built) |
| A found size | rounded to the grid, the target's row showing what it then is (as built) |
| A target that cannot be met | go as far as possible and say so (as built) |
| What to build next | Apply to sheet (built, section 3.6) |
| The rows on top | a copy of the key 2 summary list that then goes its own way (as built) |
| When the analyzer reaches the design workarea | "Later. I will say when. I need more features to be incorporated" |

Asked for in the terminal on 2026-11-30, after the user had tried all of it
("OP Analyzer/Designer is working perfectly"): a Stop button for a design run the
user wishes to interrupt (section 3.5, "Stopping a search").

Asked for in the terminal the same day, with those answers: tips on the buttons
and the fields that do not cover the control's text, and a command for each of
the two modes, for the CIW or a key (section 3.7; the user's sketch was
`op_analyze M1 W=4u output=gm` and `op_design M1 measure=vdsat target=250m
knob=id`).

The user's own words for design mode: a **target** (an output the user sets, say
ID or vdsat) and a **knob** (the input the tool may change, say W, L or VGS); the
tool solves for the knob.

Design mode was built on 2026-11-29 when the user asked for it ("find property
values or environment settings - VGS or ID - for a given target Operating Point
parameter"), before the second questions page was answered, on three choices
made here. The user confirmed all three on that page (the table above):

| Choice | As built |
|---|---|
| How the target and the knob are named | a Design row with two lists, and right-click as a shortcut |
| A found size | lands on the size grid; the target's row shows the value reached there, and the Design row keeps the value asked for |
| A target that cannot be met | the knob goes as far as it can; the row, the Design row and the status line say how near that comes |

## 3. The engine

An analyzer is one id (`opa::new`) with a **context**, **inputs**, **outputs** and a
**reference**. Three procs talk to xschem: `opa::context_from_instance` reads
the schematic, `opa::apply_to_sheet` writes to it, and `opa::command` asks it for
the device. Nothing else in the engine does, so it runs on a hand-written
context; the engine suite does that.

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
  beside the fixture because ngspice reads it from its working directory.
  Two things differ from the bench's deck, both found on the user's own
  benches on 2026-12-01. An include file that holds nothing but start values
  for nodes (`.nodeset`, `.ic`) is left out, with a note: it names the bench's
  nodes, which the fixture does not have, and ngspice then drops the whole
  circuit (`opa::_only_start_values`; rows X4d, X4e). And the head sets a seed
  (`.options seed=1`) unless the state sets one: a corner that draws mismatch
  draws again at every `reset`, so without a seed the same size gave another
  answer each time (row X4g). With the seed the lone device is one fixed sample,
  which is not the sample the bench's instance drew;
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
| a size the models have no bin for | the size is put back and the size before it is solved again. An ngspice whose `reset` is safe still has its circuit and goes on (rows E11, SD6, SD6b); any other has lost it and is started again (row E10). With either, the status line says "the models have no device for L = 500: put back" until the user's next change (rows E10b to E10e; with ", loading again ..." after it while the models load) |
| a command of a solve that failed, as the pipe server counts them | no values, "no operating point: ..."; the next solve sends every size and the temperature again (row SD8) |
| a current far above what the width carries | the value is cut (`imax_per_w`), with a sentence |
| a current the device cannot carry at this bias | no values, "the device cannot carry ..." |
| no convergence | no values, "no operating point: ..." |
| no answer within the deadline | ngspice is started again on the inputs before, and when the solve was the one of a change of the user's, that change is undone with them (ID chosen: the window is back at VGS given). The status line says "that point could not be solved (no answer within 5000 ms): inputs put back, loading again ..." while the models load and "... inputs put back to the last point that solved" from then on, until the user's next change (rows E12, E12c to E12f; L13p and L13q of the window suite). After three tries in a row the window says ngspice stopped answering, and Reset to sim starts it again (rows E12a, E12b). The deadline is a fixed 5 s of wall time (`solve_timeout_ms`); that it does not follow the simulator is decided (issue 1919, Open 2) |

**The sentence that says what was put back is held** (`opa::note`, the engine's one
held sentence, which the sentence of a value stopped at its limit already used). The
solve that follows a change shows the held sentence in place of "solved in ...", a load
of the models in between included, so the line still says why the window is back on the
earlier inputs when it is usable again. It goes with the user's next change: a value
typed or wheeled, a pick of what is given, the gate tied or untied, another corner,
Reset to sim, design mode switched on or off (row DZ17e), another target, Search.

Four of these doors wait while the models load or a solve is under way, and are made
right after it (`opa::_run_deferred`): the pick of what is given, the tie of the gate,
design mode switched on with no value typed, and another corner (which waits for a load
and for the reference). One of them made while the unanswered solve was still under way,
or during the load after it, is such a change: it takes the sentence off as soon as the
window is solved again. One that is refused when its turn comes writes its refusal over
the line.

With design mode on the held sentence stands in front of what the search says (row
DZ17c). The line is one line and is cut at the right: at the window's own width the
search's sentence and this one together do not fit (measured in the close pass of K2,
`doc/claude/left_1915_batch/receipts/K2-fix.md`), and the search's sentence comes back
with every search.

The sentence is written only when inputs really went back. A solve that is not answered
with nothing to put back (the first solve in another corner, the solve after Stop, a
second try at the point that was put back) says "ngspice did not answer (no answer
within 5000 ms): loading again ..." while the models load and leaves the line to the
solve after it (row E13e). A sentence held from before stays through that, and through a
trial of the search that is not answered (row DZ17d). When the point the inputs went
back to has no operating point itself, the line says that instead.

### 3.5 Design mode

`opa::design_on <id> <target> <knob> ?value?` switches it on (or names another
target or knob while it is on), `opa::set_target` and `opa::step_target` change
the value, `opa::design_off` switches it off, `opa::design` answers what is asked
for and how the last search ended (`how`: `met`, `grid`, `near`, `flat`, `none`,
`budget`, `stopped`, and `halt` when the user stopped it; `reached`: the value of
the target's row at the knob found). `opa::design_stop` stops the search under
way and `opa::design_again` searches again (see "Stopping a search" below).

**The knob** is one input the user would otherwise set (`opa::design_knobs`), or
`W*L`: the width and the length together (issue 2282). `W*L` is the knob W with
the length following it at the ratio the two had when the knob was chosen
(`opa::design_on` notes it, `opa::_tied` gives the length for a width, on the size
grid; `opa::design_knob` is the name the Design row shows). Every trial of the
search and its end set both sizes; the length is no input of the search
(`opa::_seek_sig`); the width's range is the part of its own in which that length
is inside the length's limits (`opa::knob_range`); and the sentence of the search
ends with the length found (`; L = 0.32 (W/L kept)`). It leaves gm/id where it
was; the drain current at a given VGS moves with the length (measured: up to a
third at twice the sizes in weak inversion). The commands take one input as the
knob: `knob=W*L` is refused in one sentence. Rows K1 to K4, S11 to S14 and W6 of
`tests/headless/test_opa_mismatch_sigma_2282.tcl`. While
design mode is on, `opa::is_given` says no for the knob, and with `W*L` for the
length too. The one of VGS and ID that is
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

**Stopping a search** (asked for by the user on 2026-11-30: "a Stop button for a
design run the user wishes to interrupt"). A search is a row of solves, and one
solve can be slow: a point ngspice cannot solve keeps it busy until the solve's
time is up, and a size the models have no device for costs a load with an ngspice
that has no safe `reset`. `opa::design_stop` ends the search at once
(`opa::design_busy` says whether there is one under way or about to begin, row
DZ27; never in an analyzer that has given up, row DZ19c):

* No further trial is sent. The trial that is with ngspice at that moment is not
  waited for (row DZ25); when it answers, its value is kept (row DZ21b) and the
  live inputs are solved, once.
* The knob takes the nearest value known for the inputs as they are, as it does
  when a search runs out of trials, and the sentence says so: "the search for id
  = 104.9u was stopped after 2 solves: the nearest so far is 55.2u, at W = 1.05"
  (rows DZ21, DZ21c; the nearest, not the value tried last, row DZ21d). The
  solves counted are the ones that have answered; the one that was out is not.
  When the target's value was changed in the middle of the search, that is the
  value the nearest is nearest to (row DZ24b). A value that an earlier search
  found for the same inputs counts, and when no solve of this search has
  answered the sentence says that the value is "known from before" (rows DZ22c,
  ZS2b).
* The knob stays where it stands when nothing says that another value is nearer,
  and the sentence says which of these it was: the search had not begun (rows
  DZ27, DZ28); another knob was named in the middle of it (row DZ24d); an input,
  the corner or the target was changed in the middle of it, so that what was
  found belongs to the situation before (the change stays in force, rows DZ24,
  DZ24a); the knob's own value, which is the first trial, has not answered,
  whatever an older search had found for other values (rows DZ23, DZ23a,
  DZ24c); or no trial gave a value.
* It works while the models load, in the middle of a search (row DZ26) and
  before the first one (row DZ28).
* **The stop holds.** Design mode stays on, with `how` at `halt`, and nothing
  starts a search again but the user asking for one: `opa::design_again` (the
  button, which then reads Search; it tries no value again that the stopped
  search had tried, row DZ22), another value for the target (rows DZ23c, DZ27b),
  another target or another knob. A change of an input or of the corner is solved as it
  is with design mode off, the knob stays, and the status line says "the search
  for id = 104.9u is stopped: W stays at 1.05 until Search is pressed or the
  target changes" (`opa::_restale`; rows DZ23b, ZS6, ZS7). The same holds for
  what follows from something done before the press: a change that waited for
  the solve to end (row DZ25b) and a size the engine puts back because the
  models refuse it (row DZ25c). A put-back that takes the knob with it, because
  the point the stop left had not been solved yet, is said too: the sentence
  names the knob as it is then (row DZ25d).

In the window (`opaw::do <w> stop`, `opaw::stop_button`):

* For a moment after the press that stopped a search (`opaw::stop_guard_ms`) the
  button, which reads Search by then, cannot be pressed: the second press of a
  double click starts nothing (row ZS2). A clock set back in that moment does
  not keep it shut, and the button is drawn again when the pointer comes onto
  it (row ZS6c).
* The knob that is the knob already, chosen again in its list, asks for nothing
  (row ZS6b).
* Search takes a target value that is typed and not yet taken, as Apply to sheet
  takes every field (row ZS3c).
* Stop pressed while Apply to sheet waits for the search calls that Apply off:
  the size the stop leaves is one the user has not seen, so nothing is written
  and the sentence says to press Apply again (row A8d).
* While another target waits to be switched on, the Design row names no value of
  the old one and the button offers no search for it (row ZS8); while the models
  load after a stop the button cannot be pressed (row ZS7).
* The Design row says `stopped: the nearest is 55.2u` while the stop's value is
  the one the rows show (the knob may be where it already stood, row ZS2), and
  `stopped` alone when the stop left no value or an input has changed since
  (rows ZS3b, ZS6); in the colour of a target that is not met, unless the
  nearest value is as near as a search that ends on the knob's grid may be.
* A Stop pressed while Apply to sheet waits calls that Apply off for good: a
  Search pressed during the same wait does not bring it back.

Two choices here are the user's to confirm: that a stop leaves the knob at the
nearest value found, and not where it was before the search; and that a stop
holds until the user asks again, so that a change of an input after it searches
for nothing.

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
| the user presses Stop | see "Stopping a search" above |

### 3.6 Apply to sheet

The button writes the sizes of the window to the transistor it was opened on:
the device's properties that are sizes (W, L, nf, mult), each as the sheet
writes it, with every figure it has.

* **What the window shows is what is written.** Text typed into a field and not
  yet taken is taken first; a text that is refused stops the Apply, and the
  status line says which field and why. A change that is still being solved, or
  a search of the Design row, is waited for (up to `opaw::apply_wait_ms`; past
  that the status line says so and nothing is written); a second press during
  that wait does nothing. A size Apply took from its field that the engine then
  put back (the models have no device of that size) is named in the sentence,
  and so is a device that has no operating point with the inputs it took: the
  sizes are written all the same.
* **What is written**: only the sizes whose value in the window is not the
  sheet's, compared with what the sheet holds when the button is pressed, not
  with what the window read when it opened (`opa::sheet_plan`). A size the
  instance leaves to its symbol counts at the symbol's default. With nothing to
  write the status line says the device already has these sizes.
* **One step of the schematic's undo.** The sizes go in as one change of the
  instance's properties (`xschem setprop instance <inst> allprops`), so one `u` on
  the schematic takes all of them back, and the schematic's limits are applied as
  for an edit in the property form. A size such a limit corrects is reported as
  the sheet then holds it. The window takes that value where it can; where it
  cannot (the size is the knob of the Design row, or the value is off the
  window's grid) the sentence gives both, and the next Apply leaves that size
  alone and says why, instead of writing it again. The schematic is marked as
  modified and its file is not saved (xschem's autosave backup is written as
  for any other edit).
* **A size the sheet writes as a name** (a parameter of the cell, a design
  variable) is never replaced by a number. When the window's value is no longer
  the one the name stood for, the status line names the size and says it was
  left: the name's value is what to change.
* **A size edited on the schematic after the window read it** is not written
  over without a word. The analyzer remembers the values it has seen each size
  hold on the sheet: the one it opened with, each one it wrote (so Apply, undo,
  Apply works), and a value the sheet holds that is the window's own. A size it
  would write over a value it has never seen stops the first press: nothing is
  written, and the status line names the size and both values. A second press
  on the same edit, `opa::foreign_wait_ms` later or more, writes over it (two
  presses in a row are one). This rule was chosen here and is the user's to
  confirm.
* **Refused, in the status line, each in its own words**: while the models load;
  when the analyzer has stopped or not started; when the schematic on screen is
  not the one the device was read from (the sentence names both; row X9b); when
  another xschem window is the active one, as a waveform viewer becomes when the
  pointer crosses it (the sentence says to click into the schematic; row A9);
  when that file is in front in another schematic tab or window (row A9b); when
  the instance is no longer
  that device; when xschem refuses the change (a schematic that is read only).
  A window that was closed, or moved to another transistor, while Apply waited
  gets no word of that Apply.
* **After it** the status line says what was written and what it was, and the
  CIW the same at more length. A target of the Design row that is not met is
  said with it: the sizes written are then not the ones that give the value
  asked for. The operating point the simulation saved is from before the change:
  the simulation has to run again to show it. Reset to sim means the sizes the
  window opened with: the simulation's until the window is opened again on the
  transistor, the sheet's (the applied ones) after that.
* Bias inputs (VGS, ID, VDS, VBS, the temperature, the corner) are not
  properties of the device and are not written.
* **A limit.** The transistor is known by its name and its cell. An instance
  that was given that name after the window opened is taken for it.

Code: `opa::sheet_plan` (pure), `opa::apply_to_sheet`, `opaw::apply_text`. Rows
CW5 to CW7, CW9 and CR13 of the engine suite, A1 to A16 of the window suite.

### 3.7 The commands

    op_analyze ?instance? ?name=value ...? ?output=row,row,...? ?quiet=1?
    op_design  ?instance? measure=row target=value knob=input ?name=value ...?
               ?output=row,row,...? ?quiet=1?

For the CIW, a script, or a key. Each runs an analyzer of its own, without the
window and without touching one that is open. It prints what it found in the CIW
and returns nothing, so the CIW shows those lines and no dict under them (with
no window system, as in `xschem --nogui`, the lines go to the standard output).
With `quiet=1` it prints nothing and returns what it found as a dict: the form
for a script.

    op_analyze M1 W=4u output=gm
    op_analyze id=4u output=vgs,vdsat,gm          (the selected transistor)
    op_design M1 measure=vdsat target=250m knob=id

* **The instance** is the first word unless that word is `name=value`; with none,
  the transistor selected on the schematic. The device is read as the window
  reads it (section 3.1), so the command starts at the simulation's bias.
* **Inputs**: `W`, `L`, `nf`, `mult` (in any case), `vgs`, `vds`, `vbs`, `id`,
  `temp`, `corner` (its name in any case), `diode` (gate tied to drain: 1 or 0;
  yes, no, true, false, on and off are taken too).
  `vsg`, `vsd` and `vsb` are the same voltages the other way round, for a PMOS or
  by choice: `vgs` is gate minus source whatever the device. Values take a
  suffix (`4u`, `250m`). A size in metres is read as the sheet writes it
  (section 1, Numbers). `id=`
  makes the current the given one of VGS and ID, `vgs=` the voltage; giving both
  is refused. The inputs of one command are one change (`opa::set_inputs`): the
  answer does not depend on the order of the words, a current being limited by
  the width the same command gives.
* **`output=`** names rows of the operating point, by their name, by the label
  the window shows (`gm/id`, `fT`) or by another PDK's name for them, separated
  by commas, or as the words that follow (`output=vgs vdsat gm`). With none, the
  summary list a window opens with (section 1), whatever an open window's list
  has become.
* **`op_design`** needs `measure=` (the target row), `target=` (the value wanted,
  in the sense its row has in the window: on a PMOS vgs, vds, vth and vdsat are
  positive when the device is on) and `knob=` (the input to find: a size, `vgs`
  or `id`, or `vds`). A knob of `id` or `vgs` makes that one the given one first.
  The search is design mode's (section 3.5), with its outcomes: the answer's
  `design` holds `how` (`met`, `grid`, `near`, ...), the value `reached` and the
  sentence the window would show, which is also the line the command prints.
* **The answer** (`quiet=1`): `inst`, `type`, `inputs`, `outputs`, `notes`,
  `status`, and for `op_design` `design`. `inputs` holds every input as solved,
  each under the name that asks for that value when it is written back by
  itself: a size by the sheet's name, and on a PMOS the voltages as `vsg`,
  `vsd`, `vsb`. (Both of VGS and ID are in it, the given one and the found one,
  and `drive` says which is which; a command takes one of the two.)
  `outputs` holds row and number as the window holds them: ngspice's values in
  SI units, and the rows the window computes per the sheet's unit of width where
  a width enters (id/W is amperes per micron on these symbols). `notes` holds
  every input that is not in force as it was given, with the value that was
  solved (a size beyond the device's limits or off its grid, a count that is no
  whole number, a size the models have no device for, a size read as metres), a
  voltage above what the device is made for, and, when there is no operating
  point, the engine's word about why; the rows are empty then. `status` is the
  engine's status line.
* **Speed.** The analyzer of the last command is kept, with its ngspice, for the
  next command on the same device at the same bias with the same model files,
  which then starts from the opening state again (`opa::_cmd_analyzer`,
  `opa::_cmd_signature`: the contexts are compared, and the time and size of each
  model file, so a device edited on the sheet, a new simulation or a model file
  written again gets a new one). The model files are the ones the deck names
  and the ones those read in turn, section by section as ngspice reads them
  (`opa::_cmd_includes`). A file written within the last two seconds never
  counts as the same: a file's time is in whole seconds, and a second write in
  the same second could not be told from the first. The kept analyzer ends
  when no command has come for `opa::cmd_keep_ms`, counted from the last one,
  refused or not, or by `opa::cmd_forget`.
* **One at a time.** A command waits for its solves in the event loop. A second
  one that starts meanwhile (a key pressed twice) is not run, and the first
  answers for its own inputs. Typed or on a key, the second says so in the
  CIW, once however often the key is pressed, and is no error; with `quiet=1`
  it is an error, because an empty answer would pass for a dict in a script.
* **Refused in a sentence**: a name that is no input, a row the device has not,
  a value that is no number, both of VGS and ID given, an input given twice, a
  knob that is also given, a design with no target, a `diode=` or `quiet=` that
  says neither yes nor no, a corner the models have not. A refusal about the words
  themselves (a bare word that follows no `output=`, a name written twice, no
  transistor named or selected) carries the usage line under it, and `help` as
  the only word prints it. A request that was refused leaves the kept analyzer
  good for the next command; an analyzer that could not start is not kept.

Code: `opa::cmd_words` (pure), `opa::cmd_input`, `opa::cmd_name`, `opa::cmd_row`,
`opa::set_inputs`, `opa::cmd_run` (runs on a context, so on a hand-written one),
`opa::command`. Rows CW1 to CW4b, CW8 and CW10 to CW12 and band CR of the engine
suite, X4c of its schematic band, CM1 to CM8 of the window suite.

### 3.8 The mismatch of a matched pair (issue 2282)

The row `sigma(dVGS)` (`dvgs_sigma`, the first entry of `opa::derived`) is the
standard deviation of the difference of the gate voltages of two transistors of
this size, each carrying this drain current. It comes from the model and never
from a Monte Carlo run. Which two transistors: without the tick `gate tied to
drain` both are held at this drain and bulk voltage; with the tick the row is
for two diode-connected transistors, each with its own gate on its own drain
and this current forced. The tip of the operating point says which
(`opaw::rows_tip`).

* **Reading the model** (`opa::mm_scan`, `opa::_mm_scan`). The model files are the
  ones the fixture's head names and the ones those read in turn
  (`opa::_mm_files`, the walk of `opa::_cmd_signature`). The first sub-circuit of
  the model's name is taken; every `agauss(a, b, c)` with three plain values on a
  line of it that is no comment is one random draw of one device (what stands
  after `;`, after `//`, or after a `$` at the line's start or behind a blank
  or a comma, is a comment: `opa::_mm_code`). The
  sub-circuit is copied under the name `opamm_<model>` with draw number k written
  as `((a)+(b)/(c)*opamm_k)`, `opamm_k` a parameter of the copy that is 0, and
  with sky130's switch `MC_MM_SWITCH` written as 1, so that the row is there in
  every corner. Nothing is written into the PDK. No figure, and words for the
  row, when the libraries hold no such sub-circuit, when a draw is written with
  another function or with a value that has parentheses of its own, when the
  sub-circuit calls another one (its draws would not be seen), when a draw
  stands on the first physical line of `.subckt` (one on a `+` line that
  continues it is stepped like any other), when it makes no draw (`no mismatch
  model`), and when it makes more than `opa::mm_max`. A binned library, whose
  sub-circuit holds one `.model` card per size bin with its own draws (the open
  PDK's binned sky130 library), is of the last kind for every FET: the sentence
  then says that the model is binned and that which bin a device uses is not
  followed. It says so only when every draw stands inside a `.model` card and
  every card holds one; more draws than `opa::mm_max` that stand elsewhere get
  the plain sentence with their count.
* **The twins** (`opa::mm_deck`). A second ngspice (`opa::_mm_connect`, started
  with every start of the device's own, in the folder `mm` of the analyzer's own)
  loads the copy as twins of the device, all at one gate, drain and bulk voltage
  held by voltage sources, each drain on a source of its own that reads its
  current. Two twins have the gate `opa::mm_dv` above and below; two per draw
  have that draw `opa::mm_eps` of a standard deviation above and below; the
  last two have the drain `opa::mm_dv` above and below.
* **The figure** (`opa::_mm_ask`, `opa::_mm_figure`). After every solve of the
  device that found an operating point the twins are given the sizes, the
  temperature and the three voltages of that solve and solved once. The first
  pair's currents give the transconductance; each other pair's currents, over
  it and scaled to one standard deviation, give the gate voltage that draw is
  worth at the same drain current. The row is the root of the sum of the
  squares, times the root of two. With the gate tied to the drain a
  diode-connected device moves its drain with its gate: each draw's current is
  then divided by the transconductance and the drain conductance together (the
  last pair's currents give the second). No figure where the first pair's
  currents differ by `opa::mm_floor` or less (for a wide device, by
  `opa::mm_floor_w` of the most current its width carries or less: the
  rounding grows with the width): there the gate does not move the
  drain current by more than the simulator's rounding does (the drain at 0 V; a
  channel current lost under the junctions' leak), and the row says so in
  words. Steps both ways and small ones, because one
  whole standard deviation moves the current of a small device in weak inversion
  by more than half, which is no straight line; a twin with its current forced
  and a servo on its gate (the fixture's way for a given current) found no
  operating point for a PMOS.
* **One solve.** The solve of the device is not over until the twins have
  answered (`opa::_solved` hands the point to `opa::_mm_ask` and comes back
  through `opa::_mm_back` with `mm` in the answer): the row arrives with the
  other rows, in `ref` as well, and `opa::wait` waits for it. A trial of the
  search asks the twins only when the row is the target. While the twins load,
  a solve waits for them, `opa::mm_load_ms` at most from the moment it has its
  own answer (`opa::_mm_late`): a second ngspice that does not answer costs the
  row its figure (`not worked out`), and the window that wait once for each
  load of the models; the sentence then ends with what starts the second
  ngspice once more (another corner, the OP Analyzer opened again). The load
  itself has the bound of the device's own: a slow simulator loads both side
  by side, and the solve comes when the first is done.
* **When the twins fail.** Nothing of it reaches the device's own ngspice or its
  deck. The row has no number and `opa::mm_note` gives the words (`not worked
  out`, `mismatch model not read`, `no mismatch model`, `no mismatch here`,
  `switched off`) and the sentence, which the tip of the operating point shows
  (`opaw::rows_tip`). A second ngspice that did not answer is not started again
  until the device's own is (`opa::connect`: another corner, or the window
  opened again; `Reset to sim` starts neither). `opa::mm_on 0` starts none.
* **The device's own rows in a corner that draws** (issue 2316). In a corner
  in which the PDK switches its mismatch terms on (sky130's `tt_mm` and the
  like) the device's own ngspice reads the model as that corner gives it:
  every row but this one is for one random draw of this transistor, not for
  the typical one. (With the seed that `opa::run_setup` puts into a bench's
  deck the draw is the same at every solve; only a deck with no seed draws
  again when a size changes.) `opa::_mm_drawn` tells such a corner from the
  text: the scan found a draw under sky130's switch `MC_MM_SWITCH` (the note
  is kept where the scan gives the row words because the model is built
  from other sub-circuits), and the corner is read as setting that switch on
  (`opa::_mm_switch`: the head's libraries walked as the loader walks them,
  `opa::_cmd_includes`; the last setting in the order of the text holds, a
  line that reads another file counting at its own place). `opa::mm_note` carries one
  sentence as a third element, which ends the tip of the operating point
  (`opaw::rows_tip`) and is the tip of the info line, where a mark stands
  beside the corner's name, `tt_mm (one random draw)` (`opaw::refresh_info`,
  `opaw::info_tip`). The sentence names a corner of the same libraries that
  is read as making no draw (the mismatch switch off, the process switch off
  or absent), and speaks of every row where the process switch is on as
  well. The draws are not held off.
* **A corner that draws the process terms** (issue 2337; sky130's `mc`, and a
  corner that sets both switches). The twins read the corner as the device
  does, so they would take the process draws too, and their answer would be
  no mismatch of a pair. Where the corner is read as setting `MC_PR_SWITCH` on
  (`opa::_mm_switch`), `opa::_mm_connect` starts no second ngspice and the row
  has no figure: `opa::_mm_process` gives the words (`not in this corner`),
  the sentence of the tip with the corner that gives the figure, and the
  sentence a search for the row is refused with (`opa::design_on`, before
  anything starts; a search that is on when such a corner is chosen ends
  with it, held for the status line). `op_analyze` asked for the row answers
  no figure and a note with the tip's sentence; `op_design` with the row as
  its measure is refused. Where the process terms alone are drawn,
  `opa::_mm_drawn` says of the device's own rows what it says in a mismatch
  corner, with `process terms` for `mismatch` and "every row"; the mark and
  the info line's tip follow. The corner named in all of these is one answer
  (`opa::_mm_corner`). The table's tip has ONE paragraph there
  (`opa::_mm_tip`, read through `opa::mm_tip`): the sentence about the
  device's own rows, the missing row with its reason, and the way out; it
  says nothing of how the figure is worked out, so that it is no taller than
  in a mismatch corner and stands where that one stands.
* **A design variable that sets a switch** (issue 2337). The simulator
  follows the LAST setting of `MC_PR_SWITCH` and of `MC_MM_SWITCH` in the
  order of the text, a library's or a `.param` line's of the head (measured
  on both simulators). `opa::_mm_switch_src` reads the head line by line that
  way and says which setting holds. Every `.param` line of the head is a
  design variable of the ASE-L state (`opa::run_setup`), so where such a line
  holds, `opa::_mm_place` names it as that and not a corner (`By the design
  variable `MC_PR_SWITCH=1` the model ...`), the row's words are `not with
  this variable`, and the way out is `opa::_mm_var_out`'s: `delete it or set
  it to 0, run again, then open this window again` (the analyzer takes the
  state of the last run and reads it when it is opened on a device); the
  status line's refusal says its first step only. A setting that is no plain
  number says nothing, as in a library; a value that begins with a brace or a
  quote is taken whole (`opa::_mm_switch_values`).
* **Checked** against Monte Carlo runs of the PDK's own model in its mismatch
  corner and of a two-draw model made for it, on both simulators: the table is
  in `doc/claude/left_1915_batch/receipts/R14-N1-fix.md`, the scripts in the
  receipt's folder list. The value worked out by hand from the PDK's
  coefficient over the root of the area is the row only for a long and wide
  device at a low current (rows S1, S5 and S10 of the suite).

* **The column of the words** (`opaw::fit_note`) takes what the table has
  beyond the names' own width and the three columns of figures, up to the
  width of its words: in a window dragged narrow it gives way before the names
  of the rows do.

Rows: `tests/headless/test_opa_mismatch_sigma_2282.tcl` (M: the row and the model
text; R: the floor and the tied gate, on currents written by hand; K: the knob
`W*L`; S: on each simulator; W: the window).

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

* Pulling a row onto the environment row to make it given.
* Apply to sheet for a size the sheet writes as a name; the commands for a
  device at a bias other than the simulation's that is not given in the
  command's own words (they open as the window does).
* The knob `W*L` in the commands (`op_design ... knob=` takes one input); a
  figure of the matched pair for a model whose draws are written in another
  form than `agauss(a, b, c)` (issue 2282, Limits).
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
  sizes written as expressions or with a unit suffix. On an IHP transistor the
  refusal names the size's unit suffix and does not say that the PDK is not
  handled yet.
* An include file that mixes start values with other lines is included whole.
* A vector instance (`M1[9:0]`) is taken as one transistor.
* Which run the window stands for, when ASE-L holds more than one: it reads the
  first session of the design and its last run, also while a saved result or a
  run with values of its own (a point of a corner table) is the one on the
  sheet. The status line then says `differs from the simulation`, and not why.
* With no operating point loaded the status line does not say how to load one
  (key 6, then key 7 again).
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
