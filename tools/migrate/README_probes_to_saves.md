# probes_to_saves.py — probes and ammeters become saved outputs

Before ASE-L could save a chosen node voltage or terminal current, a schematic had to carry
a `devices/spice_probe` on every node and a `devices/ammeter` in every branch that was to
be plotted. This utility takes them out of the sheets of an ASE-L library and makes the
saved states save what they saved:

    <cell>/schematic/<cell>.sch     spice_probe, spice_probe_vdiff and ammeter instances
                                    go; one wire is drawn where each ammeter was
    <cell>/<view>/<cell>.state      every ngspice state of a bench that uses the cell
                                    gets the rows that keep the same signals saved

`devices/ngspice_probe` (a number shown on the sheet) and `devices/scope_ammeter` are not
touched. Work order and rulings: `doc/claude/suggestions/work_order_1901_probes_and_ammeters_become_saves.md`.

Python 3, standard library only. It asks **this tree's own xschem** (`src/xschem`, started
with no window) which pins share a net and what ASE-L calls the current into a pin, so
build the tree first.

## Use

Run it from the repository root, naming a PDK workarea (a folder the PDK launcher lists):

    python3 tools/migrate/probes_to_saves.py sky130A              # preview
    python3 tools/migrate/probes_to_saves.py sky130A --apply      # write what the preview showed
    python3 tools/migrate/probes_to_saves.py --undo <folder>      # put a run's files back

Close the schematics and ASE-L sessions of the cells first, or reload them after: xschem
does not notice a file that changed on disk.

| option | meaning |
|---|---|
| `--preview` | say what would change and change nothing (the default) |
| `--apply` | write what the last preview of the same files showed |
| `--undo FOLDER` | put back the files a run copied to FOLDER (the run prints the command) |
| `--library NAME` | a library to clean (repeatable). Default: every library of the workarea where more than half of the schematics carry an ngspice state |
| `--cell NAME` | clean only this cell (repeatable) |
| `--allow-uncommitted` | also change files that have uncommitted changes |
| `--allow-unversioned` | also change files that git does not hold (your own untracked states) |
| `--xschem PATH` | the xschem to ask (default `src/xschem` of this tree) |
| `--plan-json FILE` | also write the plan for a program to read: per bench, what each ammeter was called and what stands in for it |
| `--states-table FILE` | with `--apply`: add every state the run rewrites to the table FILE, as it stood before and after. A tree whose tests hold the committed states to earlier changes needs it (`tests/headless/data/probes_to_saves_1901.txt`) |
| `--keep-work` | keep the scratch folder and print its name |

Exit status: 0 done or nothing to do; 1 nothing was written and the reason is printed (also
a preview whose checks found a problem); 2 it could not start (no workarea, no xschem).

**Run it in every checkout that has states of its own.** The plan is made from the sheets:
once a sheet has arrived converted through git, a state that still names its ammeter cannot
be repaired by a later run. Where a checkout holds states git does not (your own
`v54_state1`), run the utility there with `--allow-unversioned` instead of taking the
converted sheets, and commit what it wrote.

## What it does to keep your files safe

- **It previews.** Without `--apply` nothing is written. `--apply` writes only what a
  preview has shown for the same files; if they changed since, that run counts as the
  preview and the next one writes.
- **The first run on an account never writes**, whatever the options. The record of what
  was previewed is `~/.probes_to_saves/state.json` (`PROBES_TO_SAVES_DIR` names another
  folder).
- **It checks its own work before it writes.** Every bench is netlisted as it is and as it
  would be. The two must be the same circuit but for the ammeters that go, with their two
  nets joined, and the netlister must have nothing new to say. A difference stops the run.
- **Revision control.** A file is changed only if git holds it committed exactly as it is.
  The preview says how each file stands; the two `--allow-…` options lift that, one each.
  A write-protected file is never changed.
- **All or nothing.** A sheet without its ammeter and a state that still asks for that
  ammeter's current do not go together: one file or folder that cannot be written stops
  the run before anything changes. Everything is checked first; then the files themselves
  are written, in place, so a file keeps its links, its owner and its mode. If a write
  fails all the same, or the run is interrupted, the files already written get their old
  text back and a new state is taken away again.
- **Copies.** Every file is copied before it is changed, to
  `~/.probes_to_saves/backups/<time>/`, and `--undo` on that folder puts them back and
  takes away a state the run created. `--undo` puts a file back only while it is still
  what the run left: if one was changed since, it says which and puts nothing back.
- **One run at a time.** A second `--apply` on the same account while one is writing is
  refused.
- **A state behind a symbolic link** is changed where it really is; the link stays.

## The rules

**A probe.** `spice_probe` and `spice_probe_vdiff` are deleted. Each of their nets becomes
a row `v(<net>)`, named as the bench's own deck names it (`v(x1.mid)` for a net inside a
block), Save ticked, Plot not ticked. A row is not added twice: a state that holds the bare
row `VBG` already saves `v(vbg)`. A probe on ground (the node `0` or `GND`, also when an
ammeter that goes is what joins it there) leaves no row. A wire that led to the probe and
to nothing else goes with it.

**An ammeter** is deleted, and one wire joins the two points its pins were on. What stands
in for its current is looked for on each of its two sides:

1. a side that holds only one pin of a voltage source: that source's own current, which
   every ngspice saves;
2. else a side that holds one device pin: that pin's terminal current;
3. else the terminal currents of the side with fewer pins, added up.

A side that is a port of the cell counts as one pin: the terminal of the instance of that
cell in the sheet above. A side on a global net (`GND`, a `vdd` symbol) is not used. A pin
that only senses a voltage (the control pair of a controlled source or a switch) is not a
pin for this.

- **One pin** gives the row a click on that pin in Select On Design writes:
  `i(<path>:<pin>)` or `i(<source>)`, on the Saves tab, no name. It reads the current
  *into* the pin, which is what the ammeter read or its negative; the preview says which.
- **A sum** gives one row named after the ammeter that reads what the ammeter read. An
  expression row must name its analysis to be read, so the sum does: `it(a)+it(b)` when
  the state runs a transient, else `is(…)` for a dc sweep, `if(…)` for an ac sweep,
  `idc(…)` for an operating point.
- **A row that named the ammeter** is rewritten to read what it read, in the spelling it
  used: `i(VCC)`, `-it(vcc)`, `idc("VCC")`, `vcc#branch`, `all.vcc#branch`, alone or
  inside an expression, in infix or in the Calculator's postfix. Where that leaves a save
  row of the current itself (`i(vm)` that became `i(v1)`), that row is Save-ticked and
  nothing is added beside it. Where it leaves a measure (`-i(v2)`, a longer expression),
  the current still gets its own save row.
- **A measurement** (the state's `measurements` rows) that read the ammeter follows the
  same way.
- **A viewer trace** of the ammeter's current follows when one unsigned signal stands in,
  and is taken out otherwise (ASE-L plots the row again after the next run).
- `savecurrent=false` on the ammeter: it goes and no row is added.

**Two labels on the joined net.** One name wins: a global's, then a port's, then the label
more ammeters hang on, then the first on the sheet. The other label is renamed in that
sheet, and rows, measurements and traces that name the old net follow (`v(a2)`, `vt(a2)`,
`v(a2,b)`, the bare word `a2`).

**What stays, each with its reason in the preview:**

- an ammeter that a current-controlled source reads (`vnam=`), or that other text names:
  a behavioural source, a text block or the sheet's own spice text (its `S` block), on its
  sheet or on a sheet above its block (`i(v.x1.vin)`), a graph;
- an ammeter that a state names where this utility does not rewrite: the source of a
  sweep, a pre-command, a variable;
- an ammeter whose name does not begin with `V` (the netlist would not hold it as a 0 V
  source), a bus of ammeters, one with `spice_ignore` set;
- one whose wire would join two ports or two globals, or would rename a net that other
  text names; two ammeters in parallel;
- one that no pin can stand in for in some state;
- a probe whose net some bench cannot name (the bench holds its block as a bus of
  instances).

**Which states.** A state gets the rows of a changed cell when its design is that cell or
reaches it through instances whose symbols have pins. A gallery sheet that shows benches
through symbols with no pins gets nothing. A bench of the library that has no ngspice state
gets `ngspice_state1`, with what Tools > Launch ASE-L starts from in that workarea. States
of other simulators are not touched.

**What is not a bench of ASE-L.** A sheet that simulates through commands drawn on it (a
`.control` block, an analysis card) is not touched: `ase_migrate.py` converts such a sheet
first.

## Which simulator

A terminal current of a pin inside a subcircuit, or of a subcircuit's own pin, is saved
only by an ngspice that can probe below the top level (the `ver_53` and `ver_54` builds; a
stock ngspice 45 or 47 cannot). On a build that cannot, ASE-L says so after the run and
names the builds registered under Setup > Simulators that can. A source's own current and
the terminal current of a plain top-level device are saved by every ngspice.

## After it

Outputs > To Be Saved > Select On Design marks the pins whose terminal currents the session
saves with an ellipse, also below a block once you descend (issue 1901), so the sheet
shows where a pin's current is saved without an ammeter. Where a source's own current
stands in for an ammeter there is no pin to mark: that current is the row `i(<source>)`.

## Tests

`tests/headless/test_probes_to_saves_1901.tcl` (its fixture library is
`tests/headless/probes_to_saves_fixture.tcl`) and
`tests/headless/test_ase_sod_saved_marks_1901.tcl`.
