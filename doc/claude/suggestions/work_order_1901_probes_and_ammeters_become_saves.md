# Work order (issue 1901): probes and ammeters become saved outputs

Written 2026-12-02 on the user's request. Figures in this file were taken that day at
commit `176a27eb4` and are a survey, not a fence; the script's preview prints the live list.

## What was asked

Before ASE-L could save a chosen node voltage or terminal current, a schematic had to carry
a `devices/spice_probe` on every node and a `devices/ammeter` in every branch that was to
be plotted. They are clutter now. For every cell the PDK launcher serves: take them out,
put a wire where an ammeter was so the sheet stays clean, and make the saved states of the
benches that use the cell save what those instances saved. Where a bench has no ngspice
state, make one. Afterwards the terminal currents that are saved must show on the sheet as
ellipses when the user enters Outputs > To Be Saved > Select On Design.

The work is to be done by a new Python script, tried first on a throwaway copy with
`sky130_tests_ase/bandgap` under `sky130_tests_ase/tb_bandgap`, and then handed to the
private tree as a patch.

## Rulings (the user, 2026-12-02)

| question | ruling |
|---|---|
| The classic libraries (`sky130_tests`, `sg13g2_tests`, `gf180mcu_tests`, `examples`, `ngspice`, `ngspice_verilog_cosim`), which simulate through commands and graphs drawn on the sheet and have no states | **left as they are.** Only the ASE libraries are cleaned: `sky130_tests_ase` and `sg13g2_tests_ase` |
| An ammeter whose replacement needs a terminal current that only the user's ngspice builds (`ver_53`, `ver_54`) can save | **removed anyway.** Where a voltage source is in series, its own current is used, which every ngspice saves |
| An ammeter at a branch, where no single pin carries its current | **one row named after the ammeter that sums** the terminal currents of the side with fewer pins |
| The sibling symbols | **`spice_probe_vdiff` goes too** (its two nodes are saved). `ngspice_probe` stays (it is a number shown on the sheet, not a save). `scope_ammeter` stays |

## Scope

- **Libraries:** those in a workarea's `xschem_libs/library.defs` whose cells carry states.
  As surveyed: `sky130_tests_ase` (24 cells with such instances) and `sg13g2_tests_ase`
  (21 cells). gf180mcuD has no ASE library with such instances.
- **Instances:** `devices/spice_probe`, `devices/spice_probe_vdiff`, `devices/ammeter`.
- **States:** every ngspice state of a design that reaches a changed cell, the user's own
  untracked ones included.

## The rules of the conversion

1. **A `spice_probe`** is deleted. Each state that reaches its cell gets a row
   `v(<net as that design's deck names it>)`, Save ticked, Plot not ticked. A probe on the
   ground node leaves no row. A wire that led to the probe and to nothing else goes with
   it (found by the review: one such stub was left in `test_bipolar`).
2. **A `spice_probe_vdiff`** is deleted. Its two nets get one such row each.
3. **An ammeter** is deleted and one wire is drawn between the two points its pins were on.
   What stands in for its current is found on one of its two sides:
   1. a side that holds nothing but one pin of a voltage source: that source's current;
   2. else a side that holds one device pin: that pin's terminal current;
   3. else the terminal currents of the side with fewer pins, added up.
   A side that is a port of its cell counts as one pin: the terminal of the instance of
   that cell in the sheet above. A side on a global net (`GND`, a `vdd` symbol) cannot be
   summed and the other side is used.

   **The row.** For one pin (cases 1 and 2) the row is that current as it is,
   `i(<path>:<pin>)` or `i(<source>)`: the row a click on the pin in Select On Design
   writes, on the Saves tab, Save ticked, Plot not ticked, no name. It reads the current
   *into* the pin, which is the ammeter's reading or its negative, and the preview says
   which. For a sum (case 3) the row is named after the ammeter and signed to read what
   the ammeter read (a Measures row, since it is an expression).

   *Corrected 2026-12-02 while building:* the first text of this rule gave every row the
   ammeter's sign. ASE-L files a negated current under Measures, not Saves
   (`ase::output_is_save`), so half the saves would have landed on the wrong tab.
4. **A row that already names the ammeter** (`i(VCC)` in a state today) is rewritten in
   place to read what it read (`-i(v2)`), name and ticks kept, in whatever spelling it
   used (`idc(Vd)`, `all.vd1#branch`, inside an expression, in postfix). Where that leaves
   a save row of the current itself, nothing is added beside it; where it leaves a
   measure, the current still gets its own save row. Measurement rows follow too.
5. **A row is added only if the state does not hold it already**, compared as ASE-L reads
   rows (a bare `VBG` is `v(VBG)`). A voltage row is added even when the state saves all
   voltages, so that what the probe asked for stays in the table.
6. **`savecurrent=false`** on an ammeter: it is removed and no row is added.
7. **The two nets an ammeter joined become one.** When both carry a label, the label of
   the side with a pin or port of the cell wins and the other side's labels in that sheet
   are renamed; rows and viewer traces that name the old net are renamed with it.
8. **Kept and reported, never changed silently:** an ammeter that a current-controlled
   source or a behavioural source names, or that text names on its sheet, on a sheet above
   its block, or in a state where this utility does not rewrite (a sweep's source); a bus
   instance; one whose name does not begin with V; an ammeter whose two sides are both
   ports or both global; two in parallel; one whose wire would rename a net other text
   names; anything whose replacement ASE-L itself refuses to name. The README has the list.
9. **Which states get rows.** A state gets the rows of a changed cell when its design is
   that cell, or reaches it through instances whose symbols have pins. A sheet that shows
   benches as pinless boxes (`top`) is a gallery, not a bench, and gets nothing.
10. **A bench with no ngspice state** gets `ngspice_state1`, with what Tools > Launch
    ASE-L would start from in that workarea plus the rows above.

## Select On Design shows what is already saved (new in ASE-L)

Measured while writing this order: an ellipse is drawn only on a pin that is clicked during
the mode, and is cleared when the mode ends. Entering the mode does not draw the terminal
currents already in the table (`ase::ui::select_on_design`, both trees). That is built here:
entering either Outputs flavour of Select On Design marks, on the sheet shown, every pin
whose terminal current is a row of the table; the marks follow a descend and a return, and
go when the mode ends.

## The script

`tools/migrate/probes_to_saves.py`, with its xschem helper `probes_to_saves.tcl` beside it.
It asks the tree's own xschem (started with no window) for connectivity and for the name
ASE-L gives a pin's current, so its rows are the strings Select On Design writes.

It follows the user's rules for a utility that rewrites design files:

- the default run is a preview: what would be removed, what each state would gain, what is
  kept and why;
- the first run on an account never writes, whatever the options; a record in
  `~/.probes_to_saves` (or the folder `PROBES_TO_SAVES_DIR` names) remembers what was
  previewed;
- it says how revision control holds every file it would change, and stops on a file with
  uncommitted changes unless told to go on;
- it writes only what the preview showed, keeps a copy of every file it changes, never
  touches a write-protected file, and prints the command that puts everything back;
- before writing, it netlists every bench as it is and as it would be, and refuses to
  write unless the two are one circuit but for the ammeters that go.

## Proof

1. **Throwaway workspace**: a clone at a short path with the user's own `tb_bandgap`
   states copied in. Run the script on `bandgap`, `bandgap_opamp`, `tb_bandgap`.
2. **Same circuit**: the netlist after, compared with the netlist before with the ammeter
   lines taken out and their two nets joined.
3. **Same numbers**: the bench simulated before and after on a copy of the user's ngspice
   build; every new current row against the ammeter current it replaces.
4. **The marks**: Select On Design entered on the converted bench, the marked pins read back.
5. Then both libraries, the suites that use their cells, a review, and one full regression.

## Order of work and time

| step | estimate |
|---|---|
| script and helper, on the throwaway copy | 2.5 h |
| Select On Design marks, with its suite and a tip-of-the-day question | 1 h |
| both libraries converted, suites and goldens brought along | 1 h |
| review of script and feature, repairs | 1 h |
| full regression in the clone, commit, bring to the main tree | 1.5 h |
| patch for the private tree, tried on a copy of it | 1.5 h |

## Not in this order

The classic libraries; `ngspice_probe` and `scope_ammeter`; states of other simulators;
marks for saved voltages (a wire has no ellipse today and none is added).
