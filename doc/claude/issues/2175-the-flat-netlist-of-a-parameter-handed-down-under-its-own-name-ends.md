# 2175 — The flat netlist of a parameter handed down under its own name ends

**STAMP:** `v1 claim=fixed tree=65bafd674 stamped=2026-12-13 fix=taken open=2`

Item F of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page (`the-flat-netlist-of-a-library-example-never-ends`, option `scan`), answered by
the user's words of 2026-12-10 ("just go with your recommendation for all"). It was first
written down by the look `/home/analog/gbs15/driver/look11_L2.md` (its part 3) of the eleventh
round, which two items of that round had met. The receipt is
`doc/claude/left_1915_batch/receipts/R12-F-fix.md`; the probes and logs are in
`/home/analog/gbs15/R12/F/` (`flat/`, `logs/`).

## What a user did and saw

xschem started from the source tree (`./src/xschem` from the tree's root, where the library's
examples find their symbols). Open `xschem_library/examples/sr_flop.sch`; Options > `Netlist format / Symbol
mode` > `Flat netlist`; Netlist. The window stopped answering and stayed so: one `awk` at a
whole processor, the netlist file there and empty. xschem had to be ended from outside.

Started by a workarea's own start line (`./sky130A/run.sh ...`) the same sheet does not find
its symbols (they are not on that workarea's library path): its flat netlist is 24 lines of
`IS MISSING` comments and ends at once, before this issue and after it. The freeze needs the
block `flop` to be found.

Measured on the code before this issue: the three steps of the flat netlist run by hand on the
text xschem hands them for `sr_flop`, under a limit of 20 seconds: cut at the limit, 0 bytes
written.

## The cause

The flat netlist is the hierarchical one piped through `src/flatten.awk` (proc `netlist` in
`src/xschem.tcl`; the file is upstream's, the function came in 2022). Its `subst_param()` puts
the values of an instance's parameters into the expression fields of the devices inside the
block (a field that starts with `V=`, `I=`, `R=`, `C=`, `L=`, `VALUE=`, `VOL=` or `CUR=`). For
each parameter it searched the text for the name, replaced it by the value, and searched again
FROM THE BEGINNING of the text. When the value holds the name as a whole word, the search
finds what it has just put in, for ever.

`sr_flop` places `flop` twice with `VTH=VTH VHI=VHI`. As the top sheet nothing gives `VTH` a
value, so inside `flop` the value of `VTH` is the text `VTH`; `flop` holds the source
`B5 ... V=pwl(v(CK,VSS), 'VTH-0.1' VHI 'VTH+0.1' 0)`. `VTH` is replaced by `VTH`, the text is
as it was, the search starts again. A parameter set to twice itself (`W='W*2'` on the instance,
`V='W*3'` inside) grew by a few characters a turn instead, with the same end.

## What it does now

`subst_param()` scans forward: each place of a parameter's name is replaced once, and the
search goes on BEHIND the value that was put in, never through it.

- The flat netlist of `sr_flop` is written, and xschem comes back at once: 65 lines. The
  parameters keep their names in it (`B5_X1 X1_NET1 VSS V=PWL(V(R,VSS), 'VTH-0.1' VHI
  'VTH+0.1' 0 )`), as in the hierarchical netlist, for a level above to give. The second flat
  netlist is the first, byte for byte.
- `W='W*2'` ends too: the source inside reads `V='(W*2)*3'`, the value put in once, in round
  brackets with its own quotes taken off (issue 2247; before that it was `V=''W*2'*3'`, a
  line no simulator takes).
- Every other flat netlist of the library is the file it was. The list: the 182 sheets that
  `git ls-files xschem_library` names with `.sch` (the text of 44 of them holds an instance
  line with a parameter).
  Each was netlisted flat by the code before the round and by this code, by xschem itself: 181
  are the same byte for byte (the tree's root in the path made the same), the 182nd is
  `sr_flop`, which stood before and ends now.
- A plain value (`W=2`) goes into every place of the name as before, two places with one
  character between them too (`'W*W'`); a longer word that holds the name (`WW`, `W1`, `_W`) is
  left alone, as before.
- For the plain own name (`VTH=VTH`, `W=W`: the card's case) nothing is said, and no sentence
  is needed: the netlist is right (the second reader simulated six such decks, one and three
  levels deep, with the stock ngspice and with the user's build: every value as worked by hand).

Why no netlist that was written before can move: a new place for the name can only arise
inside the value that was just put in (the characters on both sides of it are kept, and
neither is a letter, a digit or `_`), and a value that holds its own name is exactly the case
that never ended.

## What the flat netlist says

**An EXPRESSION of the parameter's own name** (`W={W*2}`, `W='W*2'`) froze the window before;
now the step ends, and what it writes is not always right: below the first level the flat
netlist reads the names of such an expression at the TOP level, not at the level that wrote
it. Measured by the second reader (a 1 mA source into one resistor at the leaf, both
simulators, hierarchical against flat): `W={W*2}` at two levels with `.param W=1k` at the top:
4 by hand and hierarchical, **2 flat**; `W={W*2}` at the middle level only, whose `W` is 1k,
with another `.param W=5k` at the top: 2 hierarchical, **10 flat**; directly under the top: 2
and 2, right; the same shapes in quotes: a line no simulator takes (`R=''W*2''`, a fatal error
in both; since issue 2247 the text is put in round brackets with its own quotes taken off,
`R='(W*2)'`, and is read as the braces are). A freeze was loud and a wrong value is not, so
the step says it.

**What it says is issue 2247's now.** This issue at first said a sentence of its own
(`own_name_say()`: "parameter W is handed down as an expression of its own name ... make the
hierarchical netlist, or hand the parameter down as a plain name or a number") only where the
old search never left. The look of the second batch (`/home/analog/gbs15/driver/look13_LA.md`)
measured that sentence said directly under the top level, where the netlist is right, and its
second cure failing for a plain name that ends a field; and that the fault is far wider than an
own name (one block and one expression are enough). That sentence and its function are gone.
In their place (`flat_held()` and its callers in `src/flatten.awk`; issue 2247 has the whole):

- a comment line in the flat netlist ahead of every line that still holds a parameter of its
  block as a name; for the shapes above it stands at the head of the instance that hands the
  expression down: `** flat netlist: instance X1_X2: the value of W holds W, a parameter of its
  block MID. A flat netlist reads such a name at the top level. Cure: untick Options > Netlist
  format / Symbol mode > Flat netlist and make the netlist again.`
  (the netlist's line breaker folds it with `*+`);
- ONE sentence for a netlist where the step's messages go: proc `netlist` hands it to
  `flat_netlist_say`: into the Command window's pane (the window that is open at the start), and
  on the terminal xschem was started from when that pane cannot be seen or there is no display.
  It is kept in the Tcl variable `flat_netlist_said`. Before this issue, any word on the step's
  error output made proc `netlist` raise ("evaluation of script ... failed" on the terminal)
  though the file was written; a line of the step is no failure now, and everything else on the
  error output raises as before.

Every flat netlist that ended before the round is the same bytes once the comment lines of
issue 2247 are taken out (measured again with that issue, under `gawk` and under `mawk`: the
182 library sheets, the twenty sheets of `sky130A/xschem_libs` with the most block instances,
the look's 16 sheets and three decks, the 51 decks of that issue's second reader). Three kinds
of line changed after that, each by its own issue: the last word of a device's line that is a
plain name of a parameter of its block now gets its value (issue 2247); a value that is more
than one number or one name is put in so that it is read as one value (issue 2247: among the
library's sheets the lines of `sar_adc`, `tb_sar_adc` and `0_examples_top` where a name in
quotes has a value in quotes, `C=''1P/2''` before and `C='(1P/2)'` now); and a line that names a
file keeps its path where it begins with a blank or a tab or its first word only begins `.inc`
(issue 2248).

**A subcircuit that places ITSELF** never ended either, and worse: measured by the second
reader on the step alone, 2.7 GB written in 7 to 12 seconds, with no limit inside xschem, into
the netlist folder. `expand()` now counts how deep it is and stops at `flat_maxdepth`, several
times the depth xschem itself goes down (`CADMAXHIER` of `src/xschem.h`; a row holds the two
against each other), which no design reaches: that instance is left as an `X` line (the
simulator then says that its subcircuit is missing), a comment line names it (`** flat
netlist: instance X1_X1_..._X1 of LOOP is not expanded: it stands N levels down (N is the limit), deeper than
any design (a subcircuit that places itself never ends), and no instance after it is expanded
either. This flat netlist is NOT complete: make the hierarchical netlist, or take the
subcircuit out of itself.`), and the sentence is said once as above. Once the limit was
reached NO instance is expanded any more (each left one has its comment line): without that, a
subcircuit that places itself TWICE would still double at every level. Measured: the reader's
deck ends in 0.02 s with 195 kB (607 lines), one that places itself twice in 0.02 s with 470
kB, with `gawk` and `mawk` alike.

## Limits

- **The flat netlist of `sr_flop` is still not one to simulate**, for another, older reason:
  the flatten step takes every `E` and `G` source for a four-node device, so on the `pwl(1)`,
  `and(2)`, `nor(2)` and `or(2)` controlled sources of this example the words `vcr` and
  `pwl(1)` are taken for nodes and the control nodes after them are left as written (`G5_X1_X5
  X1_X5_NET2 X1_X5_NET1 X1_X5_VCR X1_X5_PWL(1) G VSS ...`). A second fault, not built here
  (Open 2). ngspice (the stock one and the user's build) takes this sheet neither hierarchical
  nor flat: both stop at the top level's `e2 ... and(2) ...` line (the second reader's run), so
  these lines are not what it stops at.
- The value of a parameter that names itself is put in ONCE, as a text. In quotes that was a
  line no simulator takes (`V=''W*2'*3'`, `R=''W*2''`: a fatal error in both simulators, the
  second reader's decks) until issue 2247 put such a text in round brackets with its own
  quotes taken off (`V='(W*2)*3'`, `R='(W*2)'`). In braces or in quotes it is right directly
  under the top and can be another value below (2 for 4, 10 for 2: the section above; the
  netlist says so, issue 2247).
- **OLDER, the same on the code before the round: an expression of ANOTHER name handed down
  at a middle level, and a subcircuit's default that is not handed down, are read at the top
  level too** (the second reader: `W={WM*2}` at the middle level with `.param WM=5k` at the
  top: 2 hierarchical, 10 flat; a default with `.param W=1k` at the top: 3 against 1). Those
  netlists stay the same bytes and are wrong as before; since issue 2247 each such line has
  its comment line and the netlist its sentence. Two parameters of one block, one given the
  other's name by the place (`X=2k Y=X`, and crossed `W=WL WL=W`): the flat text differs by the
  awk and the names; since issue 2247 a line such a text is put into has a comment line where
  the line this awk wrote keeps the other field's name (issue 2247, Limits).
- ~~OLDER, not built: a `.lib` line that begins with a blank gets its PATH in capitals~~ in the
  flat netlist (the step's test for `.lib` started at the first column; seen on two sheets of
  `sky130A` by the second reader). Built as issue 2248.
- A name that is given a value from above is replaced as before; a name nothing gives a value
  stays a name in the flat netlist, and the simulator will ask for it.
- A subcircuit that places itself stops at the depth limit with a sentence (above). It was
  not driven through xschem's window with the code before (it fills the disk); proc `netlist`
  is asked for it in the check only after the step alone ended small.
- A parameter's name is used as a search pattern as it stands, as before: a name with a
  character that means something in a pattern (`.`, `*`, `[`) finds what the pattern finds.
- The other ways of a netlist (Spectre, Verilog, VHDL, tEDAx) do not use this file.
  `flatten_tedax.awk` and `flatten_savenodes.awk` have no such step.
- Measured with GNU awk and with mawk (the check runs both where mawk is installed); not on
  Windows.
- The flatten step itself still runs with no time limit inside xschem (the card's option
  `bound` was not chosen): another loop of that file, if there is one, would freeze the window
  as this one did. The check runs every one of its own calls of the step under `timeout`, and
  the two decks that could grow also under a 2 MB cut of their output.
- A sentence of the step holds no quote and no brace (the line breaker turns a switch at each
  for the rest of the file), so it names the instance and the parameter and not the value.
- A sentence of the step is said once for a netlist and names the first place (issue 2247's
  begins with how many there are and ends with the cure by its menu entry); every place has its
  own comment line in the file.

## Open

1. **Is upstream told?** The file is upstream's and the loop is in upstream's tree too. The
   cure goes to the user's other tree with the port; nobody was told. The user's to say.
2. **The wrong nodes on the controlled sources of the same example** (Limits, first line):
   file it, or cure it in the flatten step (the `E`/`G` sources with a `pwl(n)`, `and(n)`,
   `nor(n)`, `or(n)` or `vcr` word have no fixed number of nodes).
   (The `POLY(n)` form of an `E`, `G`, `F` or `H` source is read since issue 2287: the
   library's `hpf_xschem` needed it. The forms named here are as before.)
3. ~~An expression handed down below the first level is read at the top level~~ Looked into
   (`/home/analog/gbs15/driver/look13_LA.md`) and built as issue 2247: the netlist says it. The
   cure that puts the caller's values into the expressions (`carry`) is Open 1 of that issue.
4. ~~A `.lib` line that begins with a blank has its path in capitals in the flat netlist.~~
   Built as issue 2248.

## Checks

`tests/headless/test_flat_netlist_param_scan_2175.tcl`, registered on both arms. Every run of
the step in it stands under `timeout`, and a run that is cut is the row's outcome (`DOES NOT
END`), not a hang of the suite: an awk that spins is a blocking `exec`, which the suite's own
watchdog cannot end. Rows A: four decks (`VTH=VTH`, `W='W*2'`, a plain value, two parameters),
with `awk` and with `mawk`. Rows R: what the step says: three decks hand a
parameter down as an expression of its own name (braces at two levels, braces at the middle
level, quotes): one comment line of issue 2247 at the head of the instance that hands it
down, naming instance, field, parameter and block, and its sentence once on the error output
(rows `A2247-*`, in the same group, are that issue's own); the plain own name: no line; a
subcircuit that places itself, once and twice: the step ends within 2 s under 2 MB with its
comment lines and one sentence; the limit against `CADMAXHIER`. Rows P: proc `netlist` itself
on two decks comes back without an error with the sentence kept and handed on once, the cure
it names is followed, and a step that fails raises as before; row `A2247-N1` is the same road on
a sheet made in the scratch folder, by `xschem netlist`. Rows D: the designer's road on `sr_flop`: the text xschem hands to
the step is kept, the three steps are run on it by hand under the limit, and only then is
xschem's own Netlist asked; its file is what the steps gave, the second is the first, and with
`Flat netlist` off the netlist is the hierarchical one. Rows E (no display only): every sheet
of the library against a control copy of the step that holds the old search and writes no
line of issue 2247; where the control ends the text is the same once those comment lines are
taken out, but for the end of a line where the control left a plain name (issue 2247's row
`A2247-E6`), the control stands on `sr_flop`, and the sheets that have the sentence of issue 2247
are read line by line (row E4).
