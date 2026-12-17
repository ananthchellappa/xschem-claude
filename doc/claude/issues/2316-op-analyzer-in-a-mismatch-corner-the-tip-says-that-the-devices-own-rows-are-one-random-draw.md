# 2316 — OP Analyzer: in a mismatch corner the tip says that the device's own rows are one random draw

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=3`

Item Q of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
Built on the driver's decision of 13 December 2026 (the decisions page's entry seq 287)
and the driver's ruling 12 on the batch's plan (the sentence in the window; the draws are
not held off), under the user's standing delegation of 11 December; the user can still
overrule both. Repaired on 17 December after a second reading, on the driver's rulings of
that day (the receipt's section "Repair pass"), and once more after the closing read (the
order of the text; the receipt's section "Last pass"). Receipt: `doc/claude/left_1915_batch/receipts/R15-Q-fix.md`. Suite:
`tests/headless/test_opa_mm_corner_draw_2316.tcl`. Spec: `doc/claude/specs/op_analyzer.md`,
section 3.8.

## What a designer did and saw before

sky130's model library has, beside each plain corner (`tt`, `ss`, `ff` ...), a corner
named with `_mm` (`tt_mm`, `ss_mm` ...): in it the PDK switches the model's own mismatch
terms on, for Monte Carlo runs. Chosen in the OP Analyzer's `corner` box, such a corner
makes the device's own ngspice read the transistor with ONE random draw of those terms.
The rows of the table (the drain current, the threshold and all that is worked out from
them) were then the figures of one sample of the mismatch, not the corner's typical ones,
and nothing in the window said so.

Measured before the change in the user's form (their start line on the tree's bench
`tb_ft_test`, the corner chosen in the window's `corner` box): in `tt_mm` the table read
a drain current of 992 uA and a threshold of 0.514 V where `tt` reads 959 uA and 0.522 V;
no word of a draw anywhere in the window or in the tip.

**Which draw, and when a new one.** Measured first, because the decision's words were
"new at every change of a size", and in the window that is not so:

* A deck that a bench makes carries a seed (`opa::run_setup` adds `.options seed=1`
  unless the state sets one), so the draw is the SAME at every solve. In the window: W
  from 10 to 8 read 795 uA, back to 10 read 992 uA again, twice over. In the engine (an
  nfet 4/0.5 at VGS 0.65, three simulators, a seed in the deck): 4.4532 uA at every step
  of a walk through W, L, the bias, the temperature and the finger count and back, where
  `tt` reads 4.0446 uA.
* Only a deck with NO seed draws again: one written by hand for the engine, as the
  suites' fixtures are. There the simulator draws again whenever the deck is read again,
  which a change of W, of L or of the finger count asks for and a change of the bias or
  of the temperature does not. The same walk on the two builds of the user's ngspice
  fork: 4.4532 uA at first, 4.0788 uA after W was changed and put back, 4.2519 uA after
  L, the same after the bias and after the temperature, 4.3947 uA after the finger count;
  the same corner loaded again read 4.4532 uA again. On stock ngspice: 3.8966, 4.3301,
  3.9404, the same twice, 3.9149 uA, and 4.3401 uA after the corner was loaded again.

So the sentence built says what holds in both: the rows are for one draw, not for the
typical device. It does not say "new at every change of a size".

The row `sigma(dVGS)` is not such a draw (the transistors it is worked out from make
none): it reads the same in `tt_mm` as in `tt` (3.936 mV in both for that nfet).

## What it does now

In such a corner two things say it:

* **In view: a mark in the info line**, beside the corner's name: `tt_mm (one random
  draw)`. It is there as soon as the corner is loaded and goes when the corner changes
  to one that makes no draw. The info line's own tip is the sentence.
* **The whole sentence** ends the tip of the operating point (rest the pointer on the
  table), for example:

      In the corner tt_mm the model draws its mismatch at random: every row but
      sigma(dVGS) is for one such draw of this transistor, not for the typical one; the
      corner tt makes no draw.

  (one paragraph in the tip, which wraps it).

It names the corner the window is in (each name once; with no corner's name it begins
"The model draws ...") and, as the way out, a corner of the same libraries that is read
as making no draw at all: the mismatch switch off and the process switch off or absent.
The one of the same name without `_mm` comes first; a corner that draws the process
terms (`mc`) is never named; where there is none the sentence ends without a corner.
Where the corner switches the process terms on as well, the sentence says "every row"
instead of "every row but sigma(dVGS)" (the row `sigma(dVGS)` itself shows no figure in
such a corner since issue 2337, and says why). In a plain
corner the tip and the info line are as they were. The rows themselves are as they were:
the draws are not held off, and the row `sigma(dVGS)`, its words and its figure are not
changed.

**Which draw.** With the seed that the analyzer writes into a bench's deck the draw is
the same at every solve, on stock ngspice and on the latest build of the user's; a deck
with no seed (one written by hand for the engine) draws another one at every change of a
size, and on stock another one at every opening. The sentence is true of both and says
neither.

**How such a corner is told.** From the model text, in two steps. The scan that reads the
device's sub-circuit for the row `sigma(dVGS)` notes whether a random draw stands on a
line that names sky130's switch `MC_MM_SWITCH`; the note is kept where the scan gives the
row words instead of a figure because the model is built from other sub-circuits (the
20 V transistors of the tree's PDK), so the sentence is said there too. And the corner
is read for what it sets that switch and the process switch `MC_PR_SWITCH` to, as the
loader reads the libraries (`opa::_cmd_includes`): the section each `.lib` line of the
head names, the files of the head's `.include` lines and the files those read in turn.
So a corner file of a designer's own whose section takes the PDK's mismatch corner is
read as the simulator reads it. A setting on a `+` line counts; a number is read as text
(`08` is a number); where a switch is set more than once the last setting in the order
of the text holds. A line that reads another file (`.include`, `.lib`) counts at its own
place among the lines around it: a `.param` line after it holds over what that file
sets, one before it does not. So a corner of one's own that takes the PDK's mismatch
corner and sets the switch to 0 on a later line says nothing (and draws nothing), and
one that takes the plain corner and sets the switch to 1 on a later line gets the
sentence and the mark (rows T11 by text, S8 and S9 on both simulators). The sentence is
said where both hold: a draw under the switch, and the switch read as on.

## Limits

* The mark stands in the info line, the sentence in two tips: nothing else in the window
  says it, and the status line after a solve is as it was. The mark comes when the corner
  is loaded, not while `loading the models ...` stands. The info line's tip comes
  wherever the pointer rests on that line, not only on the mark. It lies under the line,
  over the heading `Device`, the fields W and L, the top of the picture and the names of
  the table's first three rows, while the pointer rests on the line; it goes when the
  pointer leaves the line. Not measured: a bench
  whose own saved state is in such a corner (the look chose the corner in the window's
  box), and what the status line of the opening point says there of the bench's own run.
* **Not said, and the rows are a random draw all the same**, where the switch is given
  by an expression or by a name in braces (`.param MC_MM_SWITCH={sw_on}`, `='1*1'`), with
  a scale letter (`1k`), or where the library's path holds a blank. (A design variable
  that sets the switch to a plain number was not said either: since issue 2337 the head
  is read in the order of the text, as the simulator takes it, and the corner `tt` with
  a line `.param MC_MM_SWITCH=1` after the corner's line, which is where ASE-L writes
  its design variables, gets the mark and the sentence with the variable named: `By the
  design variable `MC_MM_SWITCH=1` the model draws its mismatch at random: ...; delete
  it or set it to 0, run again, then open this window again`. A line before the
  corner's counts for nothing, in the simulator and in the window.)
* **Said although nothing draws** where a library sets the switch on and the PDK's own
  `mismatch_factor` to 0.
* **Not said for the two 16 V transistors of the tree's PDK**, `nfet_g5v0d16v0` and
  `pfet_g5v0d16v0`, whose rows are a draw in a mismatch corner like the others: their
  draw stands in a sub-circuit of its own (`..._base`), which the scan does not read.
  Measured by the closing read on the latest build: the 16 V nfet (W 5, L 0.7) has
  7.3071 uA in `tt` and 7.2948 uA and 7.6359 uA in `tt_mm` with the seeds 1 and 7, and
  nothing is said.
  Nor for a model the scan gives up on for another reason (a random term in a form it
  does not step, one on the `.subckt` line, more draws than it steps, a binned library:
  the PDK's binned sky130 library is one, with the words `mismatch model not read`), nor
  for a model whose draws do not stand under `MC_MM_SWITCH` (another PDK's switch).
* For the five 20 V transistors (`nfet_20v0`, `nfet_20v0_iso`, `nfet_20v0_nvt`,
  `nfet_20v0_zvt`, `pfet_20v0`) the sentence is said by the model text. One of them was
  driven on a simulator by the closing read (the latest build): `nfet_20v0` (W 40, L 0.5)
  has 14.529 uA in `tt` with either seed and 14.479 uA and 14.254 uA in `tt_mm` with the
  seeds 1 and 7, so the sentence is true there. Not driven: the other four, and any of
  them on stock ngspice.
* A `+` line that sets a switch is read as a `.param` line's continuation, whatever it
  continues: in a library of another make, a `+` line that gives a sub-circuit's own
  default or an instance's own value for the switch is taken for the corner's setting.
* The order of a library's text is kept line by line, with two things that are not the
  text's order. Read by a section's name, the lines of the file that stand outside any
  section count as earlier than the section's lines, wherever they stand. And of a file
  read whole by an `.include` line, the lines that read other files are followed in
  every section of it, as the loader follows them, while only its settings outside any
  section count: such a file whose own section reads a file that sets the switch on is
  taken as setting it on (the sentence and the mark are then said; not driven on a
  simulator). Row T12 holds both.
* Not said while a script has switched the row `sigma(dVGS)` off (`opa::mm_on 0`: the
  model is then not scanned; no control of the window does that).
* sky130's corner `mc` switches the PROCESS terms on alone (`MC_PR_SWITCH`): this
  issue's sentence, which speaks of the mismatch, is not said there. What was left of
  that corner here (the rows one draw of the process terms with no word of it, and a
  wrong figure in the row `sigma(dVGS)`: measured 12 % high on the latest build and 26 %
  on stock with the analyzer's seed) is cured by issue 2337: the info line has the mark
  there too, with a sentence of its own about the process terms, and the row shows no
  figure and says why. Where a corner switches both on, the sentence of this issue stands
  as it was and the row shows no figure either.
* The sentence does not say which draw, nor whether a new one comes: see "Which draw"
  above. The commands `op_analyze` and `op_design` use a seeded deck too; their own
  answers say nothing of the draw.
* The draw is the seed's first one: another seed in the bench's state gives another
  sample, and the window does not show which seed the deck carries.
* The first reading of a very large library costs time once (since issue 2337 for every
  model: the corner's process switch is read whatever the scan found; before it only where
  the scan found a draw under the switch) (measured on 17 December beside other work: about 2 s for a file
  of 153 MB before the order of the text was kept, not measured again after; 43 to 53 ms
  for the tree's after).

## Open (the user's to decide; the receipt has each as a card)

1. The mark's words in the info line: `(one random draw)` (built, on the driver's ruling
   of 17 December that the sentence must be in view too). The sentence itself stays in
   the tip of the operating point and is the info line's tip.
2. The second cure the card names, holding the draws off for the device's own solve in
   such a corner, so that the rows are steady there: not built (the driver's ruling 12).
3. Settled by issue 2337 (not open any more): the corner `mc` (the process terms). The
   row `sigma(dVGS)` shows no figure there and says why, and the window says that the
   rows are one draw; this issue changed nothing for it.
4. The sentence does not say "new at every change of a size", which the decision's words
   had: measured, that holds only in a deck with no seed, and no deck a bench makes is
   one. Ruled to stand on 17 December.
