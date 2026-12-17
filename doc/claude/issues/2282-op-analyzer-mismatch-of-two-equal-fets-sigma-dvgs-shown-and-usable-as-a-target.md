# 2282 — OP Analyzer: the mismatch of two equal FETs, sigma(dVGS), shown and usable as a target

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=6`

Item N1 of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
Asked by the user on 13 December 2026: "For the OP analyzer/designer mini-app - also report
in the calculated parameters section, after the "summary parameters" top, the mismatch
calculated based on the pelgrom coefficient (when mismatch model available) - for two
devices - std-dev_del_VGS. (To right of the number, you can say "2 FETs eq size"). User
should be permitted to make this a target, so as to quickly get a sense of how big the area
needs to be for a certain del_VGS (std-dev). This is calculation using mismatch model, not
simulation. If a quick ngspice sim *is* needed, then, so be it."
Receipt: `doc/claude/left_1915_batch/receipts/R14-N1-fix.md`. Suite:
`tests/headless/test_opa_mismatch_sigma_2282.tcl`. Spec: `doc/claude/specs/op_analyzer.md`,
section 3.8.

## What a designer did and saw before

The OP Analyzer (Tools > `OP Analyzer`, or key 7 on a selected transistor) showed the
operating point of one transistor and the figures it computes from it (vgs-vth, gm/id ...).
How well two such transistors match was not there: the designer had to set up a Monte Carlo
bench, or work it out by hand from the PDK's coefficient.

## What it does now

* **The row.** Under the heading `-- computed --`, as its first row, stands `sigma(dVGS)`:
  the standard deviation of the difference of the gate voltages of two transistors of this
  size, each carrying this drain current at this drain and bulk voltage. To the right of the
  figures stand the words `2 FETs eq size`. The figure is written as the window writes a
  small quantity: `5.96m` is 5.96 mV. `ref` and `change` work as in every row.
* **It follows the window.** Every solve brings it: another W, L, count, bias, temperature
  or corner moves it with the other rows.
* **With `gate tied to drain` ticked** the row is for two diode-connected transistors, each
  with its own gate on its own drain and this current forced. Such a device moves its drain
  with its gate, so the figure is lower than with both drains held, by gds/gm: `5.52m` where
  the bench's transistor has `5.96m` without the tick. The tip of the operating point says
  which of the two the row is: `Gate tied to drain: it is for two diode-connected
  transistors, each with its own gate on its own drain.` or `Both drains are held at this
  drain voltage; with `gate tied to drain` ticked it is for two diode-connected transistors.`
* **Where the gate does not move the drain current** (the drain at 0 V) the row has no
  number and says `not worked out`; the tip: `No figure there now: the mismatch of a pair
  could not be worked out at this point: the gate does not move the drain current there.`
* **Where it comes from.** From the model, with no Monte Carlo run. The analyzer reads the
  device's sub-circuit out of the model library (through the library's own include lines),
  finds every random draw the sub-circuit makes for one device, and asks a second ngspice
  how far each draw, taken alone, moves the drain current at the solved voltages. That
  change over the transconductance is the gate voltage the draw is worth at the same drain
  current; the row is the root of the sum of the squares over the draws, times the root of
  two for the pair. So it holds every term the model applies, and it is the figure at this
  operating point: on the tree's sky130 models a transistor in strong inversion has 6 to 10
  per cent more than its threshold term alone, and a short PMOS (L = 0.15) up to 18 per cent
  less.
* **A model without a mismatch term** gets words in place of the number: `no mismatch
  model`. A model whose terms are written in a form the analyzer does not step gets
  `mismatch model not read`; a point where the second ngspice has no answer gets `not worked
  out`. The tip of the operating point then says why in a whole sentence, for example
  `No figure there now: the model sky130_fd_pr__nfet_01v8 applies no mismatch term: there is
  no figure to give.` The other rows are as ever.
* **As a target.** The row is in the Design row's target list, and right-click on it offers
  `Set sigma(dVGS) as target`. With the knob W the tool finds the width for the value typed:
  `W = 88.71 gives sigma(dVGS) 2m  (3 solves, 637 ms)`. A value no width inside the device's
  limits gives ends as every such target does: `sigma(dVGS) = 20u is not reached with W
  between 0.42 and 1010: the nearest is 592.7u, at W = 1010  (12 solves, 2524 ms)`.
* **The knob `W*L`** (new in the Design row's knob list, after the sizes and counts): the
  width and the length together, at the W/L they have when the knob is chosen. The tool
  finds both: `W = 187.77 gives sigma(dVGS) 999.7u (asked 1m; the next W is past it)  (15
  solves, 3142 ms); L = 0.32 (W/L kept)`. While it is the knob, the field of L is a found one
  like the knob's own, and its tip says so. It works for every target, not this row alone.

**Where the tip of the operating point stands.** With the sentences about the row the tip
is taller than the room between the table and the Design row, and under the table it lay
over the `Knob` list, `Stop` and the words that answer a target: right where the answer of
`Set sigma(dVGS) as target` is read, with the pointer still on the table after the menu
(found when the look card was typed, 13 December; nothing was lost, and a move of the
pointer took the tip away). A tip taller than the room before the Design row's first
control now stands beside the window, level with the table's top: right of the window,
or left of it where the screen has no room on the right; with room on neither side it goes
under the table as before. A tip that fits in that room goes under its control as every
tip does (`opaw::tip_place`, `opaw::tip_under`; rows W9 to W11).

## How the figure was checked

Against Monte Carlo runs of 300 pairs of the PDK's own model in its mismatch corner, at
three sizes and three operating points each, nfet and pfet, on the user's ngspice build and
on the stock one, and against a model with a second draw (mobility) made for the purpose.
A second reader's own Monte Carlo (2000 devices a set, the drain current forced and the gate
voltage read; nine models, the smallest sizes, fingers and a multiplier, a source above the
bulk, triode, 13 pA, 125 degrees) agrees with the row to about 2 %. With the gate tied to
the drain the row is held against that reader's runs of diode-connected devices: 5.52 mV
against 5.43 mV (known to 0.09) on the bench's nfet_01v8_lvt 10/0.15, 27.75 mV against
27.19 mV (known to 0.43) on an nfet_01v8 1/0.15, both at 0.9 V: the row is 1.7 and 2.0 %
above them, as the row with the drains held is above the same draws with the drains held
(1.7 and 2.1 %).
Over nineteen such sets the row and the Monte Carlo figure differ by about 1 % on average,
where a set of 300 pairs is itself good to about 4 % (the set furthest off is 9.5 % away,
2.3 of its own standard deviations): no difference is shown; the table is in the receipt.
The commands `op_analyze` and `op_design` take the row like any other.
A value worked out by hand from the PDK's coefficient alone is NOT the row except for a long
and wide device at a low current (the table shows by how much), which is why the row is
measured at the operating point and not computed from the coefficient.

## Limits

* A random draw counts when it is written `agauss(a, b, c)` with three plain values inside
  the device's own sub-circuit. Another function (`gauss`, `aunif`, `unif`, `limit`), a
  value with parentheses of its own, a draw written on the first physical line of
  `.subckt`, a sub-circuit that calls another sub-circuit, and a model with more than
  twelve draws give words and no number. Draws made outside the sub-circuit (a process
  corner's, sky130's `mc`) are not counted. They are NOT the same for the transistors
  the row is worked out from, as this line said before: in a corner that draws the
  process terms those transistors take such draws and the figure was wrong (measured
  on an nfet 4/0.5: 4.39 mV on the latest build and 4.95 mV on stock with the analyzer's
  seed where `tt` has 3.94 mV, and another figure at every opening on stock with no
  seed). Since issue 2337 the row shows no figure in such a corner, the words `not in
  this corner`, and its tip names the corner that gives the figure. A draw function named
  in a comment (after `;`, after `//`, or after a `$` that follows a blank or a comma) is
  no draw.
* Two spellings the scan does not treat alike (neither is in the sky130 models of this
  tree). A draw on the first physical line of `.subckt` gets the words (`mismatch model not
  read`; the tip: `writes a random term on its .subckt line`); the same draw on a `+` line
  that continues that line is counted and stepped like any other, and its figure is right
  (the closing reader's, on the tree's nfet with its own draw moved onto the continued
  line: the plain model's figure, 29.362 mV, and 16.138 mV at W = 2). And a `$` with no
  blank before it (`}$ agauss(0,2,1)`) is not taken as the start of a comment: the draw
  function behind it is counted, which costs one pair of twins and leaves the figure as it
  was (the closing reader's, the same nfet).
* **The open PDK's BINNED sky130 library gets no figure.** In that library (the PDK's
  `libs.tech/ngspice/sky130.lib.spice`) every FET's sub-circuit holds one `.model` card per
  size bin, and each card writes its own random draws: hundreds for one model (540 for
  `sky130_fd_pr__nfet_01v8`, read by the second reader), of which a device uses one bin's.
  The analyzer does not follow which bin a device uses, so the row says `mismatch model not
  read` and the tip, in the form `the model <name> is binned: it writes its random draws
  once for each of its <N> size bins (<n> draws in all, where the OP Analyzer steps 12 at
  most), and which bin a device uses is not followed: no figure with a binned library`.
  The continuous library (`libs.tech/combined`, the one this tree holds and its benches
  name) writes one draw per device and gets the figure. Following the bin is not built.
  The sentence about bins is said only of that: every draw inside a `.model` card and
  every card with one. A model whose more than twelve draws stand elsewhere (in `.param`
  lines) gets `the model <name> makes <n> random draws, more than the OP Analyzer steps
  (12): no figure`, however many `.model` cards it holds.
* No figure where the gate's step of 1 mV each way moves a twin's drain current by less
  than 1 fA (`opa::mm_floor`; on a wide device by less than 5e-13 of the most current its
  width carries, `opa::mm_floor_w`, which is 1 fA at 1 um of width): the drain at 0 V, and
  a transistor so far below threshold that its channel current (under about 20 fA on a
  device of 1 um of width) is lost under the junctions' leak. There the simulator's
  own rounding is as large as the change, and the row says `not worked out`. A microvolt
  of drain voltage, and 93 fA of drain current at VGS = 0 on an nfet of 1/0.15, keep their
  figures. The floor is a round figure, not the simulator's own tolerance, and it errs both
  ways (the closing reader's sweeps): on a device of 1 um of width it blanks figures that
  were right between about 2 and 25 fA of drain current, and on a device of 200 um in all
  the first figure it lets through (at 3.7 pA) is 4.2 % low (1.5 % low at 30 pA on one of
  1000 um).
* The figure is first-order (each draw stepped a tenth of its standard deviation). At
  0.2 pA on the smallest nfet a Monte Carlo run is 6 to 7 % below it (the second reader's).
* In the PDK's own mismatch corners (`tt_mm`, `ss_mm`, `ff_mm`) the device's OWN rows are
  one random draw of the model, a new one at every change of a size: so before this item,
  and not cured by it. The row `sigma(dVGS)` is not touched: it reads the same in `tt_mm`
  as in `tt`.
* sky130's switch `MC_MM_SWITCH` is taken as on for the figure, so the row has its figure
  in every corner but one that draws the process terms (`mc`; issue 2337). A PDK with a switch of another name gives `no mismatch here` in a corner where its
  switch is off.
* Checked on the sky130 models of this tree (one draw per device, into the threshold) and on
  a two-draw model made for the check. Only sky130 gets a figure today. On `gf180mcuD` the
  analyzer itself does not open (its sizes are written with a unit; so before this item
  too); its model writes two draws (threshold and mobility) in the form the row reads,
  under a switch of its own that is off in the PDK's default settings. On `ihp-sg13g2`
  the analyzer does not open either; its model writes four draws in a form the row does
  not read. sky130's 20 V devices and its `g5v0d16v0` wrappers get words
  (`mismatch model not read`); its other FET models get a figure.
* Without the tick `gate tied to drain` both transistors are held at this drain and bulk
  voltage (a pair whose drains sit at one voltage). With the tick each has its own gate on
  its own drain; a pair of which only one is diode-connected is neither of the two.
* A second ngspice runs beside the device's own while the window is open (about 32 MB with
  the tree's whole sky130 library). When it stops answering, the row says `not worked out`
  until another corner is chosen or the window is opened again (`Reset to sim` does not
  start it again); the rest goes on. The first solve waits for the second ngspice to load
  the models 15 s at most after it has its own answer (`opa::mm_load_ms`): a second
  ngspice that does not answer holds the window that long once for each load of the
  models (the window opened, another corner chosen), then the row says `not worked out`
  and the tip `the second ngspice had not loaded the models for the mismatch row 15000 ms
  after the device's own had answered: given up. Choosing another corner, or opening the
  OP Analyzer again, starts the second ngspice once more`. (An honest load is over
  with the device's own: both ngspice load side by side, in 0.3 s on the user's ngspice
  build and in 35 s on the stock one with the tree's whole sky130 library, measured.)
* An honest second simulator that is later than that bound loses the figure too (the
  closing reader's, with a stand-in that sleeps and then is the real ngspice): 8 s late,
  the window was held 8.4 s and the figure was there; 20 s late, the row said `not worked
  out` at 15.3 s and went on saying it, though that simulator would have answered five
  seconds later. Not reached on this machine. It would be by a simulator that keeps a
  saved deck of the device (so that its own load is short) on a library whose plain load
  takes it more than 15 s: the twins always read the library.
* A solve is over when the row is there too: a change of the bias takes about 6 ms where it
  took 3.5, and a change of a size about twice as long as before (40 ms where it took 15 on
  an nfet_01v8, about 215 ms where it took 105 on the nfet_01v8_lvt of the tree's bench
  `tb_ft_test`; the tree's whole sky130 library, measured on this machine). A search for
  another target asks the second ngspice only at its end.
* With the knob `W*L` the length is put on the size grid, so W/L is kept to the grid's
  step; the width stays where that length is inside the length's own limits. gm/id stays
  where it was; the drain current at a given VGS does not (the threshold moves with the
  length: up to a third at twice the sizes in weak inversion, measured). The commands
  `op_design ... knob=` take one input as the knob and refuse `W*L`.

## Open (the user's to decide; the receipt has each as a card)

1. The row's name: `sigma(dVGS)` (others: `std dVGS`, `mismatch dVGS`).
2. Where the words stand: a fourth column of the table, to the right of `change` (the window
   is as wide as it was: the names' column gave the room, and in a window dragged narrow
   the new column gives way first); the other place is inside the `now` cell after the
   number.
3. The row in every corner (built; since issue 2337 with no figure in a corner that draws
   the process terms, sky130's `mc`), or only in the corners where the PDK itself switches
   its mismatch terms on.
4. Other PDKs: whether their own mismatch switches are taken as on, like sky130's, the day
   the analyzer serves them (gf180mcuD, ihp-sg13g2); nothing of it is built.
5. The knob `W*L`: its name in the list, the ratio taken when the knob is chosen, and whether
   the commands should take it too.
6. The number's form: `5.96m` as the window writes small quantities (built), or with the
   unit spelled (`5.96 mV`).
