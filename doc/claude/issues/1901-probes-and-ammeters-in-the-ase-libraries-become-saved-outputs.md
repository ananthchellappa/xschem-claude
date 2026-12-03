# 1901 — Probes and ammeters in the ASE libraries become saved outputs

**STAMP:** `v1 claim=fixed tree=d6570f3b4 stamped=2026-12-02 fix=taken open=2`
Asked by the user on 2026-12-02: the `devices/spice_probe` and `devices/ammeter` instances
that a schematic needed before ASE-L could save a chosen voltage or terminal current are
"nothing but clutter" now. Take them out of every cell the PDK launcher serves, keep the
sheets clean with a wire where an ammeter was, and make the saved states of the benches
save what those instances saved; where a bench has no ngspice state, make one. A new
Python script does it, tried first on a throwaway copy with `bandgap` under `tb_bandgap`.

The work order, with the user's four rulings and the rules of the conversion, is
`doc/claude/suggestions/work_order_1901_probes_and_ammeters_become_saves.md`.

## What is built

1. **`tools/migrate/probes_to_saves.py`** with its xschem helper `probes_to_saves.tcl`
   and `README_probes_to_saves.md`. It asks this tree's own xschem, started with no
   window, which pins share a net and what ASE-L calls the current into a pin
   (`ase::ui::sod_terminal_resolve`), so its rows are the strings Select On Design
   writes. It previews by default, never writes on a first run, writes only what a
   preview showed, stops on a file that is not committed as it is, writes all files or
   none, keeps a copy of each and can put them back (`--undo`). Before it writes it
   netlists every bench as it is and as it would be and refuses unless the two are one
   circuit but for the ammeters that go (`compare_netlists`).
2. **Select On Design shows what is already saved** (`ase::ui::sod_mark_saved`,
   `sod_saved_pins`, `sod_saved_terminals` in `src/ase_window.tcl`). Until now an ellipse
   was drawn only on a pin clicked during the mode. Entering either Outputs flavour now
   marks every pin of the sheet shown whose terminal current the session asks its
   simulator for (`ase::probe_asked`); the mode's timer marks the sheet reached by a
   descend or a return; the marks go when the mode ends. A tip-of-the-day question,
   `sod-shows-saved-pins`, says so.
3. **The two ASE libraries converted** by that script: `sky130A/xschem_libs/sky130_tests_ase`
   and `ihp-sg13g2/xschem_libs/sg13g2_tests_ase`. The script's own run names what went
   and what stayed; two ammeters stay because a current-controlled source reads them
   (`Ve1` in `test_bipolar`, `Vk1` in `test_diode`). The classic libraries are as they
   were, by the user's ruling, and so are `ngspice_probe` and `scope_ammeter`.

## What was found on the way and changed the plan

- **The premise about the ellipses did not hold.** The request took it as given that a
  saved terminal current shows as an ellipse when Select On Design is entered. Measured:
  neither this tree nor the private one drew them. Item 2 above is that.
- **A negated current is a Measures row, not a Saves row** (`ase::output_is_save`). The
  first rule gave every row the ammeter's sign, which would have put about half of the
  saves on the Measures tab. Where one pin stands in, the row is now that pin's current as
  it is, the row a click on the pin writes, and the preview says whether it reads what
  the ammeter read or its negative.
- **An expression row is read only if it names its analysis.** The suite's first run
  showed a sum `i(a)+i(b)` answered with "names no analysis". A sum now carries the
  wrapper of the analysis the state runs (`it`, `is`, `if`, `idc`), and a row that named
  the ammeter with such a wrapper (`idc(Vd)`, found in the IHP states) keeps it.
- **A pin that only senses a voltage cannot stand in.** The full simulation run chose the
  control pin of a controlled source for one ammeter of `test_jfet`; the simulator's
  answer for such a pin is zero. Those pins are passed over.
- **The netlist check passed a changed device value.** Row PS10e found it; a word of a
  netlist line may now differ only where it is a net an ammeter joined, or a net the
  netlister numbers.

## What the review found (three reviewers, then one on the repairs)

Built directly, then reviewed before the gate. The findings that mattered, all repaired
and each held by a row of the two suites:

- **A stale row in a converted state.** `test_nmos` kept five rows spelled
  `all.vd1#branch` (a plot's name ahead of the vector), which the substitution did not
  read, while their ammeters were gone. Read now; the libraries were converted again from
  the committed sheets.
- **A wire stub left behind** by a removed probe in `test_bipolar`. A wire that led only
  to a probe that goes now goes with it.
- **A state's `measurements` line was not rewritten**, and text elsewhere in a state (a
  sweep's source) or on a sheet above a block could name an ammeter that went. Measurement
  rows follow now; any other mention keeps the ammeter, with the reason.
- **The apply could stop half way** (a cell folder that cannot be written to), leaving
  states rewritten and sheets not. Every new text is staged first and the files are moved
  in together, with the moves taken back if one fails.
- **A crash** whenever an ammeter was dropped late in planning (two in parallel; one
  between a port and ground), which no cell of the two libraries happened to hold.
- **Two instances of one block**: the second one's current got no row once a row named
  the first one's.
- **A postfix row** took the replacement as parenthesised infix, which the Calculator
  reads as one name.
- **The netlist check** did not run the ports of a subcircuit through the net map, so a
  wire never drawn at a port passed; and did not ask that what left the netlist was a 0 V
  source (an ammeter called `Imeas` is a 0 A current source there).
- **The marks**: entering the mode took over a Direct Plot marker on a saved pin, and its
  end then removed it; a second window made the marking pass run on every switch of
  window; marks swept away under the mode did not come back. A sheet is marked once now,
  a marker already on a pin is kept, and vanished marks return within a tick.

## Measured

- **The test case** (`tb_bandgap`, `bandgap`, `bandgap_opamp`, with the user's own states
  copied into a throwaway clone): the 13 ammeter currents of the bench, simulated before
  and after on a copy of the user's `ver_54` build, agree to 1.2e-7 at five times of the
  transient.
- **Every bench of both libraries**, before and after, every point of every analysis:
  `doc/claude/code_analysis/probes_to_saves_1901_every_bench_before_and_after.md`.
- **The marks**: `tests/headless/test_ase_sod_saved_marks_1901.tcl`; with the call at the
  mode's entry taken out seven of its rows fail, with the timer's test taken out three.
- **The script**: `tests/headless/test_probes_to_saves_1901.tcl`, on a library of its own
  with one of each case; it also simulates its bench before and after.

## Open

1. **A checkout with states of its own.** The script plans from the sheets, so a state
   that still names an ammeter after its sheet arrived converted through git cannot be
   repaired by a later run. The way round is to run the script in that checkout instead
   of taking the converted sheets; the README says so.
2. **Two benches do not simulate, before or after**: `test_vpp_cap` ("incomplete or empty
   netlist") and, in a throwaway test home, `tb_charge_pump` (it wants the standard-cell
   library under `$PDK_ROOT`). Not this change's, and not looked into.

## Looked at by the user (2026-12-02)

Two looks were owed and both are paid: "answered. all looks good".

- **The ellipses.** Outputs > To Be Saved > Select On Design on `sky130_tests_ase/tb_bandgap`:
  none on the bench, six in the bandgap, six in its op-amp, gone on Esc. To descend while
  the mode is up: `e` on the schematic, a click on the block, OK in the Descend dialog
  (measured with real events before the steps were written).
- **The sheets.** `tb_bandgap`, `bandgap` and `bandgap_opamp` beside their pictures from
  before the conversion: one wire where an ammeter stood and nothing else moved.

## Limits that are declared, not open

- A wire has no mark for a saved voltage, and none was added.
- A row added to or deleted from the Outputs pane while the mode is up changes no mark on
  a sheet already marked, until the mode is entered again.
- A source's own current is no pin's and has no mark.
- The fT bench `tb_ft_test_2` now reads the transistor's own gate and drain pins, which a
  stock ngspice cannot save (the user's ruling: removed anyway). `test_wave_ac_axes`,
  which ran that bench on a `ver_51` build for its axes, uses rows of its own since.
- The rows are written in lower case, which is what Select On Design writes under the
  default case mode.
