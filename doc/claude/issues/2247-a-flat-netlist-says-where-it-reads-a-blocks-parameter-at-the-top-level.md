# 2247 — A flat netlist says where it reads a block's parameter at the top level

**STAMP:** `v1 claim=fixed tree=c81bc62c2 stamped=2026-12-12 fix=taken open=2`

Item A, part 1, of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
The card is `flat-netlist-reads-a-blocks-value-at-the-top-level`, option `say`: a decision the
driver took on the live page of decisions (12 December 2026) under the user's words of 11
December 2026 ("keep following your recommendation on any decision point"); the user can
overrule it, and the other options are in Open 1. It was first written down as Open 3 of issue
2175 and measured by the look `/home/analog/gbs15/driver/look13_LA.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R14-A-fix.md`. Suite: the rows R, `A2247-*`, P1 and E4 of
`tests/headless/test_flat_netlist_param_scan_2175.tcl`. Probes and logs:
`/home/analog/gbs15/R14/A/`, for the repair pass `/home/analog/gbs15/R14/Ap1/`, for the closing
read `/home/analog/gbs15/R14/Av/c1/` and for the last pass `/home/analog/gbs15/R14/Al1/`.

## What a user did and saw

A sheet with one block `blk`, placed with `W=3k`. Inside the block one resistor of the library
whose value is `{W*2}`; a 1 mA source into the block, so the voltage over it in volts is the
resistance in kOhm: 6 is right. The top sheet has a `.param W=1k` of its own.

1. Options > `Netlist format / Symbol mode` > tick `Flat netlist`. Click `Netlist`.
2. The flat netlist holds `R1_X1 N 0 {W*2}`: the block's 3k is gone, and the simulator reads `W`
   at the top level. It simulates to **2** for 6, on the stock ngspice and on the user's build.
   Nothing was said: no box, no line in the Command window, no comment in the file.
3. With no `W` at the top level both simulators refuse the file (`Undefined parameter [w]`).
4. With `Flat netlist` unticked the netlist is right (`x1 N 0 blk W=3k`, `R1 A B {W*2}`): 6.

The look measured 16 small sheets: 9 simulate to another value (8 of them with no word), 4 are
refused by the simulator, 3 are right. It is older than this work: the flatten step is upstream's.

## The cause

The flat netlist is the hierarchical one piped through `src/flatten.awk` (proc `netlist`,
`src/xschem.tcl`). Its `expand()` writes a block's lines once for each place, with the values the
place gave. A value is put in only where a field IS a parameter's name (`W=W`, a bare `W`, `{W}`
or `'W'`), and inside the fields `subst_param()` works on (`R=`, `C=`, `L=`, `V=`, `I=`,
`VALUE=`, `VOL=`, `CUR=`). Everything else is written as the text it is:

- an expression on an instance line (`x2 A B leaf W={W*2}`, and every field of an instance of a
  subcircuit the netlist does not define, as the devices of a PDK are: `AD='...*W_P/...'`);
- an expression in a device's `name=value` field (`AREA={W*2}`) or as its bare value (`{W*2}`);
- a default of the block that the place did not hand down, anywhere but in a `name=value` field
  that is exactly the name;
- a plain name that ENDS one of `subst_param()`'s fields (`R=RV`, `L=LLP`: its search wants a
  character behind the name);
- every other line of the block: `.param`, `.model`, a device letter the step does not know.

A flat netlist has no block any more, so each such name reaches the simulator at the top level.

More things a flat netlist loses were measured after the first cut (both simulators, the
hierarchical figure against the flat one; decks in the probe folders):

- **a field of an instance line that names another field of that same line**
  (`x1 N 0 blk RA=3k RB='RA*2'`, the block's resistor `{RB}`, a `.param RA=1k` at the top): both
  simulators read `RA` in `RB` as the line's own 3k; the flat netlist has no such line, writes
  `R1_X1 N 0 'RA*2'` and reads `RA` at the top level: **2 for 6**; with no `RA` at the top the
  file is refused. One level down the step puts the value of the block AROUND the line in
  (`VT=W W=2k` inside a block placed with `W=3k`: **3 for 2**);
- **a field of an instance line that names a parameter the placed block has by default and the
  line does not give** (`x1 N 0 blk RB='RA*2'`, the block `.subckt blk A B RA=1k RB=1k` with the
  resistor `{RB}`, a `.param RA=5k` at the top): both simulators look such a name up among the
  placed block's parameters first and take its default, 1k; the flat netlist writes
  `R1_X1 N 0 'RA*2'` and reads `RA` at the top level: **10 for 2**; with no `RA` at the top the
  flat file is refused. The same one level down, in a block without parameters;
- **a multiplier on the line of an instance that is expanded** (`x1 N 0 blk RV=3k M=2`): the flat
  netlist does not carry it: **3 for 1.5**;
- **a default of a block that is an expression of another of its parameters**
  (`.subckt blk A B WB=1u WN={WB*2}`, placed with `WB=10u`, a device's `W=WN`): the step puts the
  default's text in, `W={WB*2}`, read at the top level: **3.662 for 1.5**;
- **a `.param` line of a block that sets a name the top level (or another block) sets too**
  (`.param KK=5k` in the block, `.param KK=1k` at the top): both lines stand at the top level
  of the flat netlist and the simulator takes one value for both: **1 for 5**.

## What it does now

The netlist itself is as it was (the chosen cure is `say`, not `carry`: Open 1): no line of a
flat netlist changes. What is new is said, by `flat_held()` and its callers in `src/flatten.awk`.

**A comment line at each place**, in the netlist file, right ahead of the line it is about. It
names the place and what differs there. The FIRST comment line of a netlist also ends with the
cure by its menu entry, as the sentence does; the others end with what differs (on the bench
`tb_bandgap` one of the 50 comment lines has the cure). Each kind, as the step writes it where
it is the first (the netlist's line breaker folds a long comment line with `*+`):

- a value that holds a parameter of its block (the sheet above; the bare value of an R, C, L, V
  or I line, its fourth word, is said as "the value", any other field by its name):
  `** flat netlist: instance R1_X1: the value holds W, a parameter of its block BLK. A flat
  netlist reads such a name at the top level. Cure: untick Options > Netlist format / Symbol mode
  > Flat netlist and make the netlist again.`
  One comment line for a line of the netlist, whatever the number of its fields:
  `** flat netlist: instance XM2_X21: the value of AD AS PD PS NRD NRS holds W_P, a parameter of
  its block LVTNOT. ...`. For a line that is no device: `** flat netlist: the line .PARAM inside
  instance X1: the value of RR holds W, a parameter of its block BLK. ...`. An instance that is
  expanded has no line of its own left: its comment line is the first line after the instance's
  `*--------BEGIN_` line. A default of the block that the step puts in as the text it is
  (`W=WN` with the default `WN={WB*2}`) is said by the same words, at the line it lands on:
  `** flat netlist: instance M1_X1: the value of W holds WB, a parameter of its block BLK. ...`.
- a text that names another field of its own instance line, at EACH line the text is put into
  (not at the instance: where the block does not use the field, the flat netlist is right):
  `** flat netlist: instance R1_X1: the value takes RB, whose text was given on the instance line
  of X1 and names RA, another field of that line. The simulator reads such a name on that line in
  the hierarchical netlist; a flat netlist has no such line. Cure: ...`. It follows the text one
  level further down (`Q=RB` on an instance inside the block) and into a line that stays. In a
  field the step works through name by name (`R=`, `C=`, `L=`, `V=`, `I=`, `VALUE=`, `VOL=`,
  `CUR=`) it is said only where the line this awk wrote still holds a name the text gave: the
  step asks `subst_param()` itself what it writes for that field (Limits).
- a text that names a parameter its block has by default and the line does not give, the same
  way, at each line the text is put into:
  `** flat netlist: instance R1_X1: the value takes RB, whose text was given on the instance line
  of X1 and names RA, a parameter of its block that the line does not give. In the hierarchical
  netlist the simulator takes the default of the block for a parameter the line does not give; a
  flat netlist takes that name from the block around the line or from the top level. Cure: ...`.
  A text that names both kinds has both: `... and names RC, another field of that line, and RA,
  a parameter of its block that the line does not give. ...`.
- a multiplier on the line of an instance that is expanded, at the head of that instance:
  `** flat netlist: instance X1: its line gives the multiplier M=2, and its block BLK has no
  parameter M. The simulator multiplies the instance by it in the hierarchical netlist; a flat
  netlist does not carry it. Cure: ...`. Not said for a multiplier that is the number one,
  however it is written (`M=1`, `M=1.0`, `M=1e0`).
- a `.param` line of a block that sets a name which another cell's `.param` line (the top level's
  or another block's) sets to another text AND which some line of the netlist reads, once for a
  name, ahead of the first such line:
  `** flat netlist: the line .PARAM inside instance X1: it sets KK, and another .param line of the
  netlist, at the top level or in another block, sets KK to another text. In a flat netlist both
  lines stand at the top level, and the simulator takes one of the two values for both. Cure: ...`.

**One sentence for a netlist**, where the step's messages go (proc `netlist` hands it to
`flat_netlist_say`: the Command window's pane, and the terminal xschem was started from when
that pane cannot be seen or there is no display; it is kept in the Tcl variable
`flat_netlist_said`). It gives the count of the comment lines of all kinds, the first place, how
the comment lines are found, and the cure as the entry to untick; what differs at a place is on
its comment line. As the step writes it for the sheet above:
`flat netlist: at one place this flat netlist can give the simulator another value than the
hierarchical netlist does, or a name it does not find (instance R1_X1). It is marked by a comment
line in the netlist file that begins with ** flat netlist: and says what differs there. Cure:
untick Options > Netlist format / Symbol mode > Flat netlist and make the netlist again.`
and for a sheet with more: `flat netlist: at 50 places this flat netlist can give the simulator
another value than the hierarchical netlist does, or a name it does not find (the first: instance
XM1_X1_X1_X1). Each is marked by a comment line in the netlist file that begins with ** flat
netlist: and says what differs there. Cure: ...`.

**What is not said** (the flat netlist is right at a place of these kinds, by the measurements
named with them and in the receipt; the two kinds of place that are said although the netlist
is right there are under Limits):

- a field that is exactly the name; an expression in an `R=`, `C=`, `L=`, `V=`, `I=`, `VALUE=`
  field, where the value is put in; a name that is no parameter of the block; a field's own name
  (`W=7` in a block that has a `W`); a comment; an `.include` or `.lib` path;
- a name the level above handed down under itself, written plain, in braces, in quotes or with
  blanks (`VTH=VTH`, `RV={RV}`, `RV='RV'`): the name the block's lines keep is the level above's;
- an expression of top-level names handed down directly under the top level, where the text
  names no other field of its line and no parameter the placed block has by default
  (`x1 N 0 blk W={G*2}`, `G` being no parameter of `blk`; where it is one, see the kind above);
- two parameters of one block, one given the other's name by the place (`VT=W W=2k`, the
  resistor `R={VT}`), where the line this awk wrote has the line's own value (`R={2K}`);
- a multiplier that is the number one (`M=1.0`, `M=1e0`: 2 and 2);
- a `.param` name that two cells set to different texts and no line reads (the library's
  `tb_test_evaluated_param`: its two blocks set `DEL` to 5 and to 2, the sheet works the values
  out itself; hierarchical and flat give 3.0 and 2.867 on both simulators);
- a line that STAYS in the flat netlist (an instance of a subcircuit the netlist does not define,
  as the devices of a PDK are) whose field names another field given on that line
  (`X2 A B rpdk W=W RR='W*2'`): both simulators read the line's own field, in the hierarchical
  and in the flat netlist alike (measured with `W=5k` on the line inside a block placed with
  `W=3k`: 10 and 10, on both simulators);
- an instance line whose other field hands the top level's name down under itself
  (`W=W RR='W*2'`, `RA=RA RB='RA*2'` at the top), and a text that is put in nowhere (the block
  does not use the field);
- any line of a control block inside a block, written `.control` or `.CONTROL`.

**The sentence issue 2175 added is gone** (`own_name_say()`: "parameter W is handed down as an
expression of its own name ... or hand the parameter down as a plain name or a number"). It was
said directly under the top level, where the netlist is right, and its second cure fails for a
plain name that ends a field. The case it was written for (`W={W*2}` at a second level) is named
by the new comment line, at the instance that hands the text down.

**The cure it names, followed**: Options > `Netlist format / Symbol mode` > `Flat netlist`
unticked and `Netlist` again: the hierarchical netlist, with no line of the step and nothing said.

Measured on this code (12 and 13 December 2026; the awk inputs the look, the reader of issue
2175 and the two readers of this item kept, by `awk` alone; `pass.sh`, `run_my.sh` in the probe
folder of the repair pass, `bytes.sh`, `cmp.py`, `sims.sh` in the last pass's):

- the look's 16 sheets: the 13 that are wrong or refused are named, the 3 that are right are
  not; its decks `fe` (a plain name that ends `R=`) and `fg` (a `.param` line in a block placed
  twice) are named, `f1` (directly under the top level) is not;
- the 182 sheets of the library: 10 are named (`0_examples_top`, `LCC_instances`, `bus_keeper`,
  `test`, `test2`, `test_backannotated_subckt`, `solar_panel`, `tb_diff_amp`, and by the
  multiplier `rom2_ctrl`, `rom8k`; `0_examples_top` also for the `.param` names `FREQU` and
  `VCC`, which lines read, and not for `DEL`, which none reads), and the 20 sheets of
  `sky130A/xschem_libs` with the most blocks: 9. The flat netlist of the bench `tb_bandgap` has
  50 comment lines, all of the first kind, the first of them with the cure;
- the second reader's 51 decks and the 26 of the repair pass, each simulated hierarchical and
  flat on the stock ngspice and on the user's build (on the repair pass's step): every deck
  whose flat netlist gives another figure than the hierarchical one has a comment line, but for
  the one named under Limits (a net named like a parameter inside `V()`, which the simulator
  refuses); both simulators take every file that has comment lines (the two files they refuse
  name a parameter the top level does not have, as before). The last pass took a comment line
  off only where the line this awk wrote has the line's own value, a multiplier is the number
  one, or no line reads a `.param` name, and simulated such a deck of each kind again: the same
  figure hierarchical and flat;
- with every comment line of the step taken out, each kept output (the repair pass's 273 inputs
  and its 26 decks, the closing reader's 179 inputs and its 3 further decks: 403 in all) is the
  text the code before the round wrote, byte for byte, under `gawk` and under `mawk`, also
  behind the line breaker `src/break.awk`. `gawk` and `mawk` write the same bytes but for the
  decks with two crossed parameters (Limits).

## Limits

- **The flat netlist of such a sheet is as wrong as before**: it now says so. The cure is the
  hierarchical netlist.
- **Where the sentence stands.** It goes into the Command window's pane. In the user's form (the
  workarea's start line, 1366x768 and 1920x1080) that window lies UNDER the main window when
  `Netlist` is pressed: the sentence is there, but not in front, until the Command window is
  brought up. The proc that shows it (`flat_netlist_say`) writes nowhere else: not on the main
  window's status line and not over ASE-L's status bar (read, not driven).
- **The names are the flat netlist's**, in capitals and with the path behind the device
  (`instance R1_X1` is `R1` inside `x1`; `its block BLK` is the cell `blk`): the comment line
  stands beside that very line of the file.
- A plain name that ends an `R=`, `C=`, `L=`, `V=`, `I=` or `VALUE=` field is still left by the
  step, and named (issue 2248 is the second part of this item: it puts the value in, and the
  line is then said no more).
- **Two parameters of one block, one given the other's name by the place** (`x1 N 0 blk X=2k
  Y=X`, the resistor `R={Y}`): the step puts the values in one after another in the order of the
  awk's own table, so the figure depends on the awk AND on the names. Measured, top `.param` 5k,
  2 is right: `X`/`Y` `gawk` 5, `mawk` 2; `ZZ`/`AA` `gawk` 2, `mawk` 5; `W`/`VT` and `P1`/`P2`
  both 2. The comment line is written exactly where the line this awk wrote keeps the other
  field's name (`R={X}`), and not where it has the line's own value (`R={2K}`): what is said
  follows the awk as the netlist does. xschem calls `awk`. The order is not changed (that would
  change netlist lines).
- **Refused by the simulator, with no word of xschem**: a net named like a parameter of its
  block inside `V()` of a behavioural source (`B1 A B I=V(RV,B)/1k+0` with a parameter `RV`):
  the step writes the parameter's value into the net's place.
- **Said although the netlist is right, two kinds of place the step cannot judge.** A multiplier
  that is a NAME whose value is one (`M=MULT` with `.param MULT=1` at the top: 2 and 2): the
  step does not know the value of a name. And a line that STAYS (an instance of a subcircuit
  the netlist does not define, as a PDK's device) whose field names a parameter that subcircuit
  has by default (`X2 A B rps WD=W RR='W*2'` inside a block placed with `W=3k`, `rps` with a
  `W=1k` of its own: 2 and 2, said as "the value of RR holds W, a parameter of its block MID"):
  the step cannot see a subcircuit that is not in the netlist.
- **The marker is not this issue's alone.** The comment lines of issue 2175 (an instance that is
  not expanded at the depth limit) begin with `** flat netlist:` too: a search for the marker
  finds both. The count the sentence gives is of this issue's comment lines only.
- **The cure stands on the first comment line of a netlist and in the sentence**, not on the
  other comment lines.
- A parameter the placed block has by default is known from the `.subckt` line in the netlist;
  the text is said where it is put in, as for another field of the line.
- A `.param` name counts as read where it stands as a whole word anywhere but with one `=`
  behind it, on any line of the netlist text but a comment and a line that names a file: also
  on a line of a cell that is never placed and inside a control block.
- For an expanded instance the comment line of the first kind stands at the instance's head; the
  lines further down that got the handed-down text are not marked again.
- A word is taken for the parameter, or for the other field, by its spelling. A net, a model or a
  device with the name of a parameter of its block is named too where it stands on a line the
  step writes as it is. None was found in the netlists above.
- A `.param` line is compared by its text (`5k` against `5000` counts as another text), an
  expression written with blanks and no quotes by its first word, and a block the netlist
  defines but never places counts as a cell. The multiplier is looked at as `M=` on the line of
  an instance that is expanded and compared as a number (`1.0` and `1e0` are one; a number with
  a letter behind it, `1k`, is not); where the block has a parameter `M` nothing is said
  (measured: the simulator then does not multiply, 3 and 3).
- At the top level only an instance line's own fields and its multiplier are looked at: any other
  name there is the top level's. (A top cell written with parameters of its own on its `.subckt`
  line was not measured.)
- Not looked at: the lines of a control block, `.save`, `.print` and `.probe` lines (they hold
  nets), `.include`, `.inc` and `.lib` lines (their words are a path), comments.
- A word with one `=` behind it is a field's name, not a value; a word with a bracket behind it
  is not taken for another field of the line.
- The comment lines and the sentence hold no quote and no brace (the line breaker turns a switch
  at each for the rest of the file).
- Only the SPICE netlist can be flat by this step (the look: Spectre, Verilog, VHDL and tEDAx
  write the same bytes with `Flat netlist` on and off). Xyce uses the same step: read, not run.
  Not on Windows.

## Open

1. **`say` is the driver's decision, not the user's ruling.** The other options of the card:
   `carry` (the values are put into the expressions level by level, so the flat netlist simulates
   to the hierarchical values; the look's prototype was right on 16 of 16 sheets; a `.param` line
   inside a block still needs this sentence), `refuse` (no flat netlist for such a sheet),
   `leave`. The user's to say.
2. **Is upstream told?** The step is upstream's and the fault is in upstream's tree too (the same
   question as Open 1 of issue 2175). The user's to say.
