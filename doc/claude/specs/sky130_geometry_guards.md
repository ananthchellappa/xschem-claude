# sky130 geometry guards: a size property holds only what the process can build

Issue 1788 (the user, 2026-12-01). An instance of the sky130 device library
(`sky130A/xschem_libs/sky130_fd_pr`) can only be given sizes that have a layout and a model,
and the sheets that already hold other sizes can be found and corrected.

## One table

`sky130_geometry_limits.txt`, beside the cells. A line is
`<models> <token> <rule> <values>`; its header describes the rules (`range`, `pick`,
`fixed`, `sizes`, `fingers`, `count`, `whole`) and names where each number comes from: the
model bins, the layout generators of the PDK's Magic tech file, a SkyWater rule. Nothing
else in the tree states a sky130 size limit.

Three things the table settles that are easy to get wrong:

- **A MOSFET's width has two measures.** ngspice picks the model bin on the whole width
  (the library sets no `WNFLAG`) and evaluates the equations on one finger. So the minimum
  is per finger and the maximum is the whole width (`fingers`). On an `_nf` cell the token
  is one finger's width and its netlist multiplies; the rule is the same rule. A finger
  count beyond maximum / minimum leaves no legal width at all: then the count is what is
  put right, and the width follows. That is said also where the width is a parameter. A
  finger count is read in decimal (08 is eight) and stays as typed; one that is no whole
  number is rounded; one that is a parameter is left, and the width is then held to what
  holds for any count.
- **Some devices come in sizes, not ranges.** The 1.8 V ESD transistor has three model
  bins a few nanometres wide; its W and L are judged together (`sizes`). Where one of the
  two is a parameter the other is held to the values it has in some size; where the
  second is not written on the instance it is written, from the size the first names.
- **Whether a model exists is not written down.** It is read off the model library in use,
  from `$::SKYWATER_MODELS/sky130.lib.spice` through its `.include` and `.lib` lines (a
  library includes files from outside its own folder). Where that list would not be whole
  (no such file, an include that cannot be read, a library too large), nothing is said
  about any model: a line that a model is missing has to be true. A list is read again
  once it is ten seconds old, so a model added to the library is found by the next load.

## Its readers

| Reader | Where | What it does |
|---|---|---|
| the clamp | `devlim` in `src/property_form.tcl`, provider `sky130_limits::spec` | a value edited out of range (the form's Apply and field exit, `xschem setprop`) is set back, with a CIW warning, in the edit's undo step |
| the form | `slickprop::field_limits`, `limit_widgets` | hover line "Allowed: ..." on every limited field; a button that drops a list rule's values or a device's sizes; a fixed value the instance holds is greyed |
| the standing check | `sky130_drc` (`sky130_fet_drc` for the MOSFET symbols), named in the `drc=` of every device symbol that has limits | an instance out of range as it stands, or whose model the library lacks, is named in the CIW on load, after an edit and at netlist time. It changes nothing |
| the netlisters | `drc_check_cell()` in `src/editprop.c`, called by the SPICE and Spectre netlisters | the standing check for the top cell and every subcircuit descended into, each line with its cell; the run's lines are in `devlim::netlist_drc`. Netlisting goes on |
| the OP Analyzer | `opa::size_bounds`, `opa::clamp` | its size bounds, with the two measures of a width, and the finger count that still leaves a width |
| the cleanup utility | `sky130_geometry_cleanup.py`, beside the table | below |

`devlim::judge` is the one place a size is judged; the clamp (`devlim::corrections`) and the
standing check (`devlim::violations`) both call it. A count (`ns`, `nf`) is judged by those
two callers themselves. The utility has its own copy of the rule in Python, and row GC8 of
`test_sky130_geometry_cleanup` holds its corrections and its sentences to
`devlim::corrections`, instance for instance.

A count the netlist writes out can state a ceiling after its minimum (`count <min> <max>`:
issue 2153, the resistors' `ns`). The form and `xschem setprop` hold an edited count to it;
the standing check names a count above it. A count the utility itself writes (the file's
value is not a plain whole number in range) is held to the ceiling as the form's is, row
GC8; a plain whole count above the ceiling in a file is left by the utility, which says
nothing of it. The standing check prints through `devlim::drc_group`: up to three devices
that break the same rule have a line each, the rest one closing line with their count.

What the guards leave alone, on purpose: an instance out of range as it stands is named and
never changed by xschem; at an edit only the token edited is judged (and the token a rule
ties to it: the finger count, a size's other half), so an old finger count that no width
can satisfy is not rewritten by an edit of the width alone; a size that is not a plain
number (a parameter, an expression) is not judged, nor is a model that is not a plain
name. A rule of another PDK (one without a kind) reads its finger count as it always has.

Older than this work and left as it was: a size token that the instance does not write
(it takes the symbol's default) is not judged at an edit, only by the standing check; and
a value the form's check corrected on the instance shown is, like any changed field,
applied to every instance in the "Apply to" scope.

Known and left: the form's hover line and greyed field are made when the form opens, from
the model the instance has then. A model typed into the form is used by the check on
leaving a field, but the hints follow only when the form is opened again.

## The cleanup utility

`sky130_geometry_cleanup.py PATH ...` reads `.sch` files directly, as xschem's loader
reads them (record after record, each by its own rule; an instance's attributes by
xschem's own rules for blanks, quotes and escapes; row GC17 holds five odd shapes to a
load of the same file), and proposes a correction for each instance outside the table. It rewrites
a user's design files, so its contract is mostly about what it will not do:

- **Preview is the default, and the first run on an account changes nothing** whatever was
  asked or allowed. Its record of earlier runs is `~/.sky130_geometry_cleanup/state.json`
  (`SKY130_GEOMETRY_CLEANUP_DIR` moves the folder).
- **An apply writes only what a preview has shown.** A preview stores a digest of the files
  as they are and of every correction; `--apply` refuses when its own digest is not one of
  those (the files changed, or other files were previewed).
- **Two kinds of correction.** One keeps the device's value to first order: a precision
  resistor's width goes to the nearest of the five and its length follows, so L/W is kept
  (where the length that gives is not a legal one, only the width moves, and that is the
  other kind); a MiM plate above the limit becomes an array (`MF`) of plates with the same
  area; a length the model does not read. `--apply` writes these. The other kind changes
  the circuit (a width raised to the minimum): only `--apply-all` writes it. A plate is
  never cut down to the limit.
- **Revision control.** A file is changed only if it, and git's index, are exactly what
  git's last commit holds; `--allow-uncommitted` and `--allow-unversioned` lift that, one
  each. Without a git program a file counts as unversioned. A write-protected file is not
  changed. The way back that a run prints is one that gives the file back as it was: git
  checkout only for a file that was committed with no local change, the copy otherwise.
- **A copy first**, in a folder of its own for every run under
  `~/.sky130_geometry_cleanup/backups/`, verified before the file is touched.
- **Only the tokens of a correction are rewritten** (W, L, nf, MF; MF is added where an
  instance has none): before it replaces a file it checks that the new text differs from
  the old in those values and nowhere else, that reading it again finds nothing left to
  correct, and that the file on disk is still the one it read. A value in quotes is
  corrected inside its quotes.
- A value that is written twice, written with an escape, a parameter or an expression is
  reported and left. So is a model the library does not define. A series count that is
  not the plain whole number the netlister reads is corrected as the form corrects it.
- **One rule for a count above its range**: it is named for the designer and left, and
  nothing of that device is written, for a series count above the table's ceiling (issue
  2204) and for a finger count that is more fingers than fit (issue 2312) alike. The finger
  count's sentence names the count that fits the device's width as written. Every other
  finding of such a device is still listed, as not corrected, to be corrected by hand. The
  form and `xschem setprop` bring such a count down; the utility, which rewrites files
  nobody is looking at, does not.

Exit status: 0 nothing to correct or everything proposed was written, 1 something remains,
2 the run could not be done.

## Tests

`test_sky130_geometry_guards` (bands T, E, R, L, M, F), `test_sky130_model_bins`,
`test_sky130_geometry_cleanup`; rows of `test_device_limits`, `test_sky130_res_series`,
`test_opa_engine` and `test_opa_window` that the rules moved or that hold the OP Analyzer
to them.
