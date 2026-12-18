# 2337 — OP Analyzer: in a corner that draws the process terms the row sigma(dVGS) shows no figure and says why

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=6`

Item M of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
Found on 17 December 2026 by the second reader of issue 2316, beside that item, and built
on the driver's brief of that day under the standing delegation of 11 December; every
choice below can still be overruled. The fault is older than that round: it came with the
row of issue 2282. Receipt: `doc/claude/left_1915_batch/receipts/R15-M-fix.md`. Suite:
`tests/headless/test_opa_process_corner_2337.tcl`. Spec: `doc/claude/specs/op_analyzer.md`,
section 3.8 (the bullet "A corner that draws the process terms").

## What a designer did and saw before

sky130's model library has a corner `mc`, made for Monte Carlo runs: in it the PDK draws
its PROCESS terms at random (`MC_PR_SWITCH=1`) and leaves the model's mismatch terms off
(`MC_MM_SWITCH=0`). Chosen in the OP Analyzer's `corner` box, that corner gave two things
with no word:

* **A wrong figure in the row `sigma(dVGS)`.** The row is worked out by a second ngspice
  from a few copies of the transistor. Those copies read the corner as the device does,
  so each took the corner's process draws, and what they answered was no mismatch of a
  pair. Measured on an nfet_01v8 of 4/0.5 at VGS 0.65 V, in a corner made as the
  library's `mc` is:

  | simulator, deck | `tt` | `mc` at the opening | `mc`, the corner loaded again |
  |---|---|---|---|
  | the latest build of the user's ngspice, with the analyzer's seed | 3.936 mV | 4.3889 mV | 4.3889 mV |
  | the same, no seed in the deck | 3.936 mV | 4.3889 mV | 4.3889 mV |
  | stock ngspice 45.2, with the analyzer's seed | 3.936 mV | 4.9474 mV | 4.9474 mV |
  | stock, no seed, one start | 3.936 mV | 0.0261 mV | 2.4421 mV |
  | stock, no seed, another start | 3.936 mV | 5.8734 mV | 2.9220 mV |

  These are the figures of ONE device in ONE corner file with the analyzer's seed: 12 %
  high on the latest build and 26 % high on stock there, with the words `2 FETs eq size`
  beside the figure as in every corner. Another device, another seed or another corner
  file gives another wrong figure, high or low. Measured again on the same device:

  | where | latest build | stock | `tt` |
  |---|---|---|---|
  | the tree's own `mc` section (the whole `sky130.lib.spice`), seed 1 | 3.835 mV | 7.328 mV | 3.936 mV |
  | the made corner, seed 2 | 2.394 mV | 5.593 mV | 3.936 mV |

  and in the window on the bench `tb_ft_test` (nfet_01v8_lvt 10/0.15, the made corner,
  the latest build): `3.30m` on `M_DUT` where `tt` has `5.96m`, `11.5m` on `M_BIAS`
  where `tt` has `5.52m`. A search for the row as the Design row's target ran on such
  figures: `W = 37.31 gives sigma(dVGS) 2m  (12 solves, 587 ms)` on the latest build.
  `op_analyze` answered `sigma(dVGS) = 4.39m`, `op_design` the same search.
* **The device's own rows were one draw of the process terms**: a drain current of
  4.0425 uA on the latest build and 4.0807 uA on stock where `tt` has 4.0446 uA, and
  nothing in the window said so. (The sentence of issue 2316 speaks of the mismatch and
  is rightly not said in `mc`.)

A corner that switches both kinds of draw on had the same wrong figure in the row; the
sentence of issue 2316 was said there.

## What it does now

In a corner that is read as switching the process terms on (`mc`, and a corner that
switches both on):

* **The row `sigma(dVGS)` shows no figure.** In its place stand the words `not in this
  corner`. The tip of the operating point (rest the pointer on the table) says the draw,
  the missing row with its reason and the corner that gives the figure, in one
  paragraph, its last:

      In the corner mc the model draws its process terms at random: every row is for one
      such draw of this transistor, not for the typical one, and sigma(dVGS) is not
      worked out, as its two transistors would take such draws too; the corner tt makes
      no draw and gives the figure.

  (In a corner that draws both: `... draws its mismatch at random: every row is for one
  such draw of this transistor, not for the typical one, and sigma(dVGS) is not worked
  out, as the process terms are drawn too; the corner tt makes no draw and gives the
  figure.`) The tip says nothing there of how the figure is worked out, so that it is no
  taller than in a mismatch corner. No second ngspice is started in such a corner. In `tt`, and in a corner that draws the
  mismatch alone (`tt_mm`), the row is as it was: 3.936 mV for that nfet on both
  simulators.
* **A search for the row is refused before it starts.** `Set sigma(dVGS) as target` from
  the right-click menu, the box `Target` with that row in the list, and the target list
  while another row is the target all answer in the window's status line, under the
  Design row:

      sigma(dVGS) cannot be the target in the corner mc, which draws the process terms
      at random: choose the corner tt

  The box `Target` is not ticked (a row that was the target stays the target), nothing
  is solved, the width stays. With the row as
  the target in `tt` and the corner `mc` then chosen in the corner box, design mode goes
  off, the width stays where the search left it, and the status line says the same
  sentence once the corner is loaded. Every other row is a target in `mc` as ever.
* **The two commands.** `op_analyze` asked for the row (`output=sigma(dVGS)`) prints
  `sigma(dVGS) = ?` and a line `note: sigma(dVGS) has no figure: in the corner mc the
  model draws its process terms at random, and the transistors this row is worked out
  from would take such draws too: the row is not worked out in such a corner; the corner
  tt gives the figure`; `op_design measure=sigma(dVGS) ...` is refused with the sentence
  of the search. Both the same with `corner=mc` given.
* **The device's own rows.** Where the corner draws the process terms and not the
  mismatch, the info line shows the mark beside the corner's name, `mc (one random
  draw)`, and one sentence is the info line's tip (the table's tip has it inside its
  one paragraph):

      In the corner mc the model draws its process terms at random: every row is for one
      such draw of this transistor, not for the typical one; the corner tt makes no draw.

  Where both kinds are drawn the sentence of issue 2316 stands word for word ("draws its
  mismatch at random: every row is for one such draw"), and where the mismatch alone is
  drawn likewise ("every row but sigma(dVGS)").

* **A design variable that sets the switch.** The simulator takes the LAST setting of
  a switch in the order of the text, a library's or the head's own (measured on both
  simulators with a `.param` line before and after the corner's `.lib` line: the drain
  current is the corner's in the first case and the line's in the second). The window
  reads the head the same way. Every `.param` line of the head the analyzer reads is a
  design variable of the ASE-L state (`opa::run_setup` writes them after the libraries'
  lines; a `.param` written on the sheet never reaches the analyzer), so the window
  names it as that. A design variable that sets `MC_PR_SWITCH` to a plain number that
  is not 0 gives what `mc` gives, with the variable named and not a corner: the row has
  no figure and the words `not with this variable`; the info line's tip is

      By the design variable `MC_PR_SWITCH=1` the model draws its process terms at
      random: every row is for one such draw of this transistor, not for the typical
      one; delete it or set it to 0, run again, then open this window again

  (the table's tip has the same in its one paragraph, and the note of `op_analyze` ends
  `... the row is not worked out with such a variable; delete it or set it to 0, run
  again, then open this window again`), and a search for the row is refused in the
  status line, which has one line, with

      sigma(dVGS) cannot be the target with the design variable `MC_PR_SWITCH=1`:
      delete it or set it to 0

  Before this, such a variable gave the wrong figure of `mc` with no word (4.3889 mV
  where `tt` has 3.936 mV), and a line of a head that set the switch to 0 BEFORE the
  line of the corner `mc` took the words of `mc` away while the simulator still drew.
  A variable that sets it to 0 switches the draw of the corner `mc` off, and nothing
  is said. The same for the mismatch switch: a design variable `MC_MM_SWITCH=1` in the
  corner `tt` now gets the mark `(one random draw)` and the sentence of issue 2316 with
  the variable named (`By the design variable `MC_MM_SWITCH=1` the model draws its
  mismatch at random: every row but sigma(dVGS) is for one such draw of this
  transistor, not for the typical one; delete it or set it to 0, run again, then open
  this window again`); before, nothing was said there.

The corner named as the way out is one answer for all of these sentences: a corner of
the same libraries that is read as drawing nothing (both switches off), the one of the
same name without `_mm` first, then the libraries' corners in file order (`tt` in the
tree's library). Where there is none the sentences end without a corner; a corner's name
is said once, and with no name they speak of "this corner" or begin "The model".

## Limits

* **Told from the switch's setting alone**: the process switch `MC_PR_SWITCH` set to a
  plain number that is not 0, by the corner or by a design variable, whichever is the
  last in the order of the text (the section each `.lib` line of the head names, the
  files those read, the head's own `.param` lines each at its place). Whether the model
  at hand uses a process term is not read (the
  process terms are drawn outside the device's sub-circuit, which is all the scan
  reads): a library that sets the switch on and draws nothing gets the words, the mark
  and the sentence all the same, and its row no figure.
* **Not said, and the row keeps a figure that is wrong**, where the process switch is
  given by an expression or a name (in braces or not), or with a scale letter, in a
  library or in a design variable (`MC_PR_SWITCH=sw` where `sw` is 1: the simulator
  draws, the row shows the figure of `mc`). A value that begins with a brace or a quote
  is taken whole, so `{1 - 1}` and `'1 - 1'` are expressions like any other and nothing
  is said for them (the simulator does not draw there; `{0 + 1}` draws, and nothing is
  said either); a plain number alone between braces or quotes (`{1}`, `'1'`) is read
  as that number, and one with a blank beside it there (`{ 1 }`) as an expression, as
  before this change (not measured on a simulator). Also not said where the switch is set
  inside a sub-circuit or by a command of the bench's control block (only the head's
  `.param` lines and the libraries are read); and in a PDK whose process draws stand
  under a switch of another name.
* A design variable is named by its setting as it is written (`MC_PR_SWITCH=1`); where
  two set the switch, the last is the one named. **The way out as it was driven** (17
  December, the newest ngspice build, a scratch copy of the bench `tb_ft_test` with
  its saved state on a private display, ASE-L's own doors with the real pointer and
  keys: the strip button `=` and its form, `N&>` (Netlist and Run), Tools > `OP
  Analyzer` on `M_DUT`, the variable's row and the strip button `X`, or a double click
  on the row and 0 typed in its form): with the variable deleted, or set to 0, the
  analyzer goes on saying the same, in the window that is up and in one opened again,
  until the bench has been run again (it takes the state of the last run); after that
  run a window that is up still has the old words, and Tools > `OP Analyzer` on the
  device again (the window may stay up) shows the figure. The two tips say the three
  steps. The status line's refusal has one line and says the first step only, with the
  reason left to the tips; the note of the command `op_analyze` ends `delete it or set
  it to 0, then run again` (a command has no window to open again; not driven, by the
  same reading of the last run). With the variable named no corner is offered as the
  way out, also where the corner draws too: with the variable gone the corner's own
  sentence follows. The words are the same for a head that a script gives the engine
  with a `.param` line of its own, where there is no ASE-L variable to delete.
* A model whose row has words for another reason (`no mismatch model`, `mismatch model
  not read`: the 20 V and 16 V transistors of the tree's PDK) keeps those words in such
  a corner, and a search for the row is told there what it is told in every corner.
  The mark and the sentence about the device's own rows are said for it.
* Not said while a script has switched the row off (`opa::mm_on 0`), as in issue 2316.
* The mark is the same two words for a draw of the mismatch and for a draw of the
  process terms; which one it is stands in the tip.
* The refusal stands in the status line (one line, cut at the right in a window dragged
  narrow) and nowhere else; the next solve or the next refusal takes it away. After a
  corner change that ended a search it is the status line's sentence of that solve.
  The refusal a design variable gets is the short one for that line: measured on a
  screen of 1366x768 at text sizes 10 to 13 it needs 717, 786, 866 and 922 pixels of
  the 920, 999, 1088 and 1157 the line has, and it does not say why (the tips do).
* In a window dragged narrower than its table the column of the rows' words is out of
  view, as for every row's words: the row is then empty with no words beside it, and
  the tip of the operating point is where the reason is read.
* The words give way to the names, never the other way: the names' column keeps what
  its heading and the longest name of a row need at the text size in use, so words
  that come into a window that does not grow with them (`not with this variable` in a
  window as it opens) end at the table's right edge, with no mark, and the name
  `sigma(dVGS)` and the heading are whole; a section line (`-- everything else --`) is
  no row's name and is cut where the column has less than it needs, as it was before
  this issue, and in a window dragged so narrow that its table has no room for the
  three columns of figures and the names, the names have what is left, as they had.
* Where the process terms are drawn the tip of the operating point does not say how the
  figure is worked out (the paragraph `Both drains are held at this drain voltage ...`):
  the row has no figure there, and with it the tip would be taller than in a mismatch
  corner. Measured on a screen of 1366x768 under openbox, the window where it first
  stands, the pointer resting on the table: at the first text size the tip is 422 by
  195 pixels in `mc` and in a corner that draws both and stands left of the window,
  where the tip of `tt_mm` (422 by 212) stands; one size up it is 470 by 217 and stands
  above the table, where the tip of `tt_mm` (472 by 236) stands. It lies over nothing
  of the Design row and the status line. A corner with a longer name makes the
  paragraph longer: not measured beyond `mc` and `both`. With a
  design variable the paragraph holds the three steps of the way out and the tip is as
  tall as in `tt_mm` and no taller, in the corner `tt` and in `tt_mm`: 212, 236, 248
  and 294 pixels at text sizes 10 to 13 where the tip of `tt_mm` is 212, 236, 248 and
  316 (the same screen and measure). So at text size 11 it lies over the table's
  heading by the 19 pixels by which the tip of `tt_mm` does, where the tip of `mc`
  stands clear above it; with the first step alone it would be 195, 217, 228 and 272.
* The figure "in the corner's twin that draws nothing" (the row worked out with the
  process draws held off) is not built: the row has no figure in such a corner.
* The sentence about the device's own rows does not say which draw, nor whether a new
  one comes (issue 2316, "Which draw": with the analyzer's seed the same one at every
  solve; measured here for `mc` too: 4.0425 uA at the opening and after the corner was
  loaded again on the latest build, 4.0807 uA on stock).
* The first reading of a very large library costs time once for every model (before
  this issue only for a model with a draw under the mismatch switch).
* Driven on the tree's nfet_01v8 and on the bench's nfet_01v8_lvt; no other model, no
  PMOS.

## Open (to decide; the receipt has each as a card)

1. The words in the row: `not in this corner` (others: `no figure in this corner`,
   `not worked out here`).
2. A corner change that meets a search for the row: design mode goes off and the status
   line says the sentence (built), or the search stays on and ends by itself with
   `no value of sigma(dVGS)`.
3. `op_analyze` gets a note line only where the row was asked for and only for this
   reason (built); a row without a figure for another reason gets `?` and no note, as
   before.
4. The other cure: the row worked out with the process draws held off, so that it
   reads in `mc` what it reads in `tt`. Not built.
5. A design variable that holds: it is named by its setting as written
   (`MC_PR_SWITCH=1`), the row's words are `not with this variable`, the two tips say
   the way out in three steps and the status line its first step, with no corner
   beside it (built).
6. The tip's one paragraph: its wording, and that the paragraph on how the figure is
   worked out is not said where the row has no figure for this reason (built).
