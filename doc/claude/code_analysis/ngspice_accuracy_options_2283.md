# ngspice's accuracy and convergence options, and how their defaults are known (issue 2283)

Written on 13 December 2026 for the `Global` tab of ASE-L's Simulation > `Options…`
(`ase::ui::sim_options_dialog`, `ase::ui::gopt_build`). Everything marked **measured** was run
on this machine on that day; the decks and the outputs are in `/home/analog/gbs15/R14/N2/probe/`.
Everything marked **source** was read (never built, never run, never written) in
`/home/analog/dev/ngspice-ver_54/src`.

The two executables:

| name here | file | says |
|---|---|---|
| stock | `/usr/bin/ngspice` (sha256 `25b6a73f…`) | `ngspice-45.2`, compiled with KLU |
| the user's build | `/home/analog/gbs15/R9/simbin/ngspice` (sha256 `8d47d915…`), byte for byte the file the link `~/.local/bin/ngspice` leads to | `ngspice-54`, compiled with KLU |

## 1. How a default is known: the executable is asked

The tree already reads the listing the command `option` prints (`ase::effective_region`,
`ase::effective_parse_task`, the adapter's `effective_labels`). Asked with NO option set, that
listing is the simulator's own statement of what it runs with.

**It must be asked after an analysis, not before** (measured, both executables, deck
`optdef_op.cir` against `optdef.cir`). Before any analysis the listing shows what the circuit
was created with; the task's own values are copied in when an analysis starts:

| line of the listing | before any analysis | after `op` |
|---|---|---|
| `gminsteps` | 0 | 1 |
| `srcsteps` | 0 | 1 |
| `cshunt` | 0 | -1 |
| every other line | the same | the same |

(after a `tran`, `delmin` is also filled in; no option of the tab is touched by that). So the
question the tree asks (`ase::backend::ngspice::option_defaults`) is a deck of one source and one
resistor whose control block runs `op`, then `option` between the two markers the tree already
uses. It took 11 to 34 ms on each executable (`ase::cap_run`, the capability probes' runner).

**The executable is asked as a run of the session's state starts it, and once more with no
start-up file** (`ase::opt_defaults_asked`, `ase::backend::ngspice::option_startup`). Which
start-up file a run reads was measured on both executables (decks in
`/home/analog/gbs15/R14/N2v/runs/`, the second reader's, and rows `R-stock 2` to `6`, `R-own 2`
to `6` of the suite, which start real runs):

| the run folder holds | the home folder holds | the entry skips start-up files | a run reads |
|---|---|---|---|
| no `.spiceinit` | none | no | none |
| no `.spiceinit` | `.spiceinit` | no | the home's |
| a `.spiceinit` (the user's, or the one ASE-L writes for a START-UP FILE option) | `.spiceinit` | no | the run folder's, INSTEAD of the home's |
| anything | anything | yes (the run adds `-n`) | none |

So the first ask starts the executable with the words a run starts it with (`ase::sim_status`'s
`args`; `-n` added for an entry that skips start-up files) in a folder of its own that holds a
copy of the run folder's `.spiceinit` where there is one; the simulation folder is not entered.
Its answer is what a run uses with nothing in the deck. Where a run reads a start-up file at
all, a second ask with `-n` in an empty folder gives the program's own defaults; where the two
differ the tab says that the start-up file sets the option, names the file and gives the own
default. The user's own `~/.spiceinit` holds `option klu`; none of the tab's options is in it.

**The schematic's own text comes after the start-up file and before the form's lines.** Measured
on both executables with decks ASE-L rendered (`/home/analog/gbs15/R14/N2p1/m1/`, `runs/`): an
`.options` line of the netlist wins over a start-up file; of two such lines the later wins; a
value set in the form wins over both, because ASE-L writes its `.options` line after the
netlist's text; `.option` and `.options` are read in any case, with `name = value`, on a
continuation line and with a scale suffix; a line inside a `.subckt` sets nothing. The tab reads
those lines in the netlist of the bench that is on disk (`ase::backend::ngspice::netlist_options`).

**What the listing gives, and what it does not** (measured, both executables, the whole listing
after `op`; the two listings differ in ONE line, a heading: stock prints `Truncation error
correction:`, the user's build `Truncation error correction, charge based, is selected:`):

`temp`, `tnom` (in kelvin), `Integration Method`, `MaxOrder`, `xmu`, `indverbosity`, `epsmin`,
the solver as a bare word (`Sparse 1.3`, or `KLU`), `abstol`, `chgtol`, `vntol`, `pivtol`,
`reltol`, `pivrel`, `itl1`, `itl2`, `itl4`, `gminsteps`, `srcsteps`, `trtol`, `gmin`, `diaggmin`,
`gshunt`, `cshunt`, `delmin`.

Not in the listing: `interp` (a variable of the front end, not an option of the task), `rshunt`
under its own name (the listing gives the conductance `gshunt`), `klu` as a flag (only the
solver's word), `itl3`, `itl5`, `itl6`, and anything about the type of an option, the words it
takes, or its description.

## 2. The candidates, one line each, with the default on both executables

Every figure below is **measured from the listing after `op`** on both executables unless the
line says otherwise; the two agree on every one. The source column is `cktntask.c` of the user's
build (the task's defaults), read as a cross-check: it agrees too.

| option | what it does, in a designer's words | stock 45.2 | the user's build (54) | source (ver_54) |
|---|---|---|---|---|
| `reltol` | relative accuracy of every voltage and current; the main accuracy knob | 0.001 | 0.001 | `TSKreltol = 1e-3` |
| `abstol` | smallest current error that counts (A) | 1e-12 | 1e-12 | `TSKabstol = 1e-12` |
| `vntol` | smallest voltage error that counts (V) | 1e-06 | 1e-06 | `TSKvoltTol = 1e-6` |
| `chgtol` | smallest charge error that counts in a transient (C) | 1e-14 | 1e-14 | `TSKchgtol = 1e-14` |
| `trtol` | how far the transient's error estimate is trusted; smaller gives more time points | 7 | 7 | `TSKtrtol = 7.` |
| `gmin` | conductance across every junction (S); raised to help convergence | 1e-12 | 1e-12 | `TSKgmin = 1e-12` |
| `method` | integration method of a transient | TRAPEZOIDAL | TRAPEZOIDAL | `TRAPEZOIDAL` |
| `maxord` | highest order of the integration method | 2 | 2 | `TSKmaxOrder = 2` |
| `xmu` | damping of the trapezoidal method (0.5 is pure trapezoidal) | 0.5 | 0.5 | not read |
| `itl1` | iterations allowed for the operating point | 100 | 100 | `TSKdcMaxIter = 100` |
| `itl2` | iterations allowed at one point of a DC sweep | 50 | 50 | `TSKdcTrcvMaxIter = 50` |
| `itl4` | iterations allowed at one time point of a transient | 10 | 10 | `TSKtranMaxIter = 10` |
| `pivrel` | smallest pivot the matrix solver takes, relative to the largest of its column | 0.001 | 0.001 | `TSKpivotRelTol = 1e-3` |
| `pivtol` | smallest pivot the matrix solver takes, absolute | 1e-13 | 1e-13 | `TSKpivotAbsTol = 1e-13` |
| `interp` | writes the transient's results at the print step instead of at every time point | not in the listing | not in the listing | `outitf.c` reads the variable `interp`; unset by default |
| `cshunt` | a capacitor from every node to ground (F); -1 is "none" | -1 | -1 | `TSKcshunt = -1` |
| `rshunt` | a resistor from every node to ground; not set is "none" | listed as `gshunt = 0` | listed as `gshunt = 0` | not read |
| `gminsteps` | gmin stepping after a failed operating point: 0 off, 1 the simulator's adaptive stepping, more that many steps of the SPICE3 method | 1 | 1 | `TSKnumGminSteps = 1`; the three cases: `cktop.c`, source only |
| `srcsteps` | source stepping after a failed operating point: 0 off, 1 adaptive, more that many SPICE3 steps | 1 | 1 | `TSKnumSrcSteps = 1`; the three cases: `cktop.c`, source only |

What the tree's own option table already lists (`ase::backend::ngspice::sim_options`, the
`default` column, transcribed from source at issue 1437): all of the above, with the same
defaults. Row C3 of `tests/headless/test_ase_global_options_2283.tcl` holds the tab's table to
that column, and rows `D-stock 4` and `D-own 4` hold it to what each executable answers.

### Two defaults that are not what runs (both measured on both executables)

* **`trtol` with a code model.** With an XSPICE code model (an `A` device) in the circuit the
  run prints `Reducing trtol to 1 for xspice 'A' devices` and the listing then reads
  `trtol = 1.000000` (deck `optdef_cm.cir`). A typed `.options trtol=5` is reduced the same way
  (deck `optdef_cm5.cir`). Source: `cktdojob.c`; the variable `xtrtol` overrides it (not
  measured). `trtol`'s default did NOT differ between the two builds, although one of them
  selects the charge-based truncation error (the heading above): both answer 7.
* **An iteration limit below 100 runs as 100.** With `.options itl1=2` an operating point of a
  diode and a resistor took 5 iterations and no stepping began, while the listing still read
  `itl1 = 2` (deck `itl.cir`). Source: `NIiter` in `niiter.c` raises a limit below 100 to 100. So
  the listed default `itl4 = 10` runs as 100. (The tree's table says the same in its `clamp`
  column.)

The static caveat text on KLU, CIDER and XSPICE in `src/ase.tcl` is about which solver and
which device families a build has; it names no accuracy option and none of it is changed.

## 3. The short list of the `Global` tab, and why

Twelve options: the ones a designer changes to trade accuracy for speed, or to get a hard
circuit to converge, and whose default the executable states itself.

| on the tab | why |
|---|---|
| `reltol`, `abstol`, `vntol`, `chgtol` | the four tolerances that decide what "converged" and "accurate" mean; the first thing changed for a pA bias, a microvolt offset, a switched-capacitor charge |
| `trtol` | the knob for the number of time points of a transient |
| `gmin` | the first convergence aid |
| `method`, `maxord` | trap against gear: ringing on a stiff circuit |
| `itl1`, `itl4` | the iteration limits that "no convergence" and "timestep too small" lead to |
| `gminsteps`, `srcsteps` | the two stepping aids of the operating point |

Left out, with the reason:

| left out | why |
|---|---|
| `xmu` | rarely changed; `method=gear` is the usual cure for trap ringing. One table row adds it |
| `itl2` | only a DC sweep; rarely the cure |
| `pivrel`, `pivtol` | matrix pivoting; a specialist's knob |
| `interp` | not an accuracy option of the solution, and its default is not in the listing |
| `rshunt`, `cshunt` | their default is "none" (the listing says it as `gshunt = 0` and `cshunt = -1`), which is no figure a field can suggest; both stay on the tab `All options` |
| `temp`, `tnom` | the session has its own temperature control |
| the solver (`klu`) | speed, not accuracy; the listing gives only a word |
| a largest time step | ngspice has no such option: it is the fourth figure of the `tran` line, which the analysis form holds |

Every option left out is still set on the second tab (`All options`), as before.

## 4. What ngspice could give

What the GUI needs to do this with no table of its own. Today it keeps one table (the adapter's
`global_options`: name, type, unit, one line of meaning, a documented default for when the
executable cannot be asked) and one proc that knows where a default comes from
(`ase::opt_default_for`), and it starts the executable once per form opening that has no kept
answer (twice where a run reads a start-up file), on a deck, to read a listing made for people.

**What today's ask reads.** With no switch of the kind asked for below, the tab starts the
executable on a two-line deck: once as a run starts it (so a `.spiceinit` of the run folder,
else of the home folder, IS read, and its figures are what the tab shows as what the executable answers, with the file named), and,
where such a file is read, once more with `-n` in an empty folder for the program's own
defaults. Neither ask reads the user's deck.

**Wanted: one switch that prints every option, one per line, without reading a deck or an init
file**, exit status 0, standard output only. Per option:

* its name as it is typed in `.options`;
* its type: real, integer, flag, or word (and for a word the words it takes: for `method`
  both executables take `trap`, `gear` and `trapezoidal`, in any case; the listing prints
  `TRAPEZOIDAL` and `GEAR`);
* for a number, the range that is a setting (measured on both: `reltol` and `trtol` above 0,
  `abstol` and `vntol` not below 0, `maxord` 1 to 6; outside it the run fails, or runs another
  figure with a warning, or, for `reltol=0`, ends well with a wrong waveform);
* its unit, where it has one;
* its built-in default, in the form it is typed (`1e-3`, `trap`), and for a default that is
  "none" (`rshunt`, `cshunt`) a way to say so that is not a number;
* where the value that RUNS is not the default itself, the rule as a separate key (the two
  rules of section 2: `trtol` with a code model; an iteration limit below 100);
* one line of description.

And, for the listing the command `option` prints today: that it gives the task's values before
the first analysis too (today `gminsteps`, `srcsteps` and `cshunt` read 0 there), so that a
question about the defaults needs no analysis.

**The exact list the tab shows today**, with the default measured on each executable (both
after `op`, no option set; the two agree on every line):

| name | type | unit | stock 45.2 | the user's build (54) | rule where what runs is not the default |
|---|---|---|---|---|---|
| `reltol` | real | | 0.001 | 0.001 | |
| `abstol` | real | A | 1e-12 | 1e-12 | |
| `vntol` | real | V | 1e-06 | 1e-06 | |
| `chgtol` | real | C | 1e-14 | 1e-14 | |
| `trtol` | real | | 7 | 7 | 1 when the circuit holds a code model (an `A` device), also for a typed value above 1; the variable `xtrtol` overrides (source) |
| `gmin` | real | S | 1e-12 | 1e-12 | |
| `method` | word: `trap`, `gear`, `trapezoidal` (any case) | | TRAPEZOIDAL | TRAPEZOIDAL | |
| `maxord` | integer | | 2 | 2 | |
| `itl1` | integer | | 100 | 100 | a limit below 100 runs as 100 |
| `itl4` | integer | | 10 | 10 | a limit below 100 runs as 100: the default runs as 100 |
| `gminsteps` | integer | | 1 | 1 | the listing reads 0 before the first analysis |
| `srcsteps` | integer | | 1 | 1 | the listing reads 0 before the first analysis |

When such a switch exists, the change in this tree is `ase::backend::ngspice::option_defaults`
(what is asked and how the answer is read) and nothing else; an option added to the tab is one
row of `global_options`.

## 5. Which start-up file a run reads when the run folder holds a `spice.rc` (measured 13 December, the last pass)

Both executables (`/usr/bin/ngspice` 45.2 and the user's build), a deck that sets no option, the
`option` listing after an operating point; the script and its ten lines of answers are
`/home/analog/gbs15/R14/N2l1/rc.sh` and `rc_out.txt`. The two answered the same in every case:

| the run folder holds | the home holds | started | reltol | method | gmin |
|---|---|---|---|---|---|
| `spice.rc`: `option reltol=1e-5` | `.spiceinit`: `option gmin=1e-10` | plain | 1e-05 | TRAPEZOIDAL | 1e-12 |
| `.spiceinit`: `option method=gear`, and `spice.rc`: `option reltol=1e-5` | `.spiceinit`: `option gmin=1e-10` | plain | 0.001 | GEAR | 1e-12 |
| nothing | `spice.rc`: `option reltol=2e-5` | plain | 2e-05 | TRAPEZOIDAL | 1e-12 |
| `spice.rc`: `option reltol=1e-5` | nothing | with `-n` | 0.001 | TRAPEZOIDAL | 1e-12 |
| nothing | nothing | plain | 0.001 | TRAPEZOIDAL | 1e-12 |

So one start-up file is read: the run folder's `.spiceinit`, else the run folder's `spice.rc`,
else a file of the home (its `.spiceinit`; its `spice.rc` where that is the only one there: the
two of the home side by side were not measured); none with `-n`. The form's ask follows that
order (`ase::backend::ngspice::option_startup`, `predeck_user_file`).
