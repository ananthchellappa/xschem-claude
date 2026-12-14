# 2247 — A flat netlist says where it reads a block's parameter at the top level

**STAMP:** `v1 claim=fixed tree=65bafd674 stamped=2026-12-13 fix=taken open=2`

Item A of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: what
is said, and a plain name that ends a field, which is put in.
The card is `flat-netlist-reads-a-blocks-value-at-the-top-level`, option `say`: a decision the
driver took on the live page of decisions (12 December 2026) under the user's words of 11
December 2026 ("keep following your recommendation on any decision point"); the user can
overrule it, and the other options are in Open 1. It was first written down as Open 3 of issue
2175 and measured by the look `/home/analog/gbs15/driver/look13_LA.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R14-A-fix.md`. Suite: the rows R, `A2247-*` (for the
name that ends a field: H8, L1 to L9, E6; for a value that is more than one number or one
name: W1 to W25 and WF, the figures by a simulator), P1 and E4 of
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
- a plain name that ENDED one of `subst_param()`'s fields (`R=RV`, `L=LLP`: its search wants a
  character behind the name). This one is cured: the value is put in (What it does now);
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

The netlist itself is as it was but for one kind of line (the chosen cure is `say`, not `carry`:
Open 1). What is new is said, by `flat_held()` and its callers in `src/flatten.awk`.

**A plain name that ends a field gets its value** (`subst_param()`): the one kind of line of a
flat netlist that changes. The step puts a block's values into the text it works through name by
name (from the first `R=`, `C=`, `L=`, `V=`, `I=`, `VALUE=`, `VOL=` or `CUR=` field of a
device's line to the end of that line), and its search wants a character behind the name: the
LAST word of the line was left. `R1 A B R=RV` in a block placed with `RV=3k` gave
`R1_X1 N 0 R=RV` (1 for 3 where the top level has a `.param RV=1k`, a refused file where it has
none); a MOSFET whose line ends with `L=LLP` kept the name for its length. Now the search is
asked of the text with a blank behind it, so the last word gets its value like any other:
`R1_X1 N 0 R=3K`. Such a line has no comment line. It is right where the value is one number
or one name; where the value is more than that, the next point makes it right.

**A value that is more than one number or one name is put in so that it is read as ONE value**
(`flat_put_in()`). What was wrong: both simulators read braces and quotes INSIDE an expression
as no brackets at all. `B1 A B I=V(A,B)/RV` in a block placed with `RV={G*2}` became
`I=V(N,0)/{G*2}`, which they read as `V(N,0)/G*2`: 0.75 V where the hierarchical netlist gives
3 V, and nothing was said. In the MIDDLE of an expression (`I=V(A,B)/RV+0`) that is as old as
the step. At the END of an expression it came with the point above and never reached a user:
before that point the last word was left and said. On a device's line a quoted value put
inside quotes (`R='9meg/RV'`, `RV='G*2'`) made a line both simulators refuse, and a sum with
nothing around it (`RV=1k+2k`) was read in pieces (`R=RV` gave 2 V for 3 V). Now such a value
is put in round brackets, its own braces or quotes taken off: `I=V(N,0)/(G*2)`,
`R='9MEG/(G*2)'`, `C='(1P/2)'`. Three places are written another way, each as both simulators
were measured to read it:

- the whole value of a field (the name right behind the `=` of a field's name, the end of the
  line or another field behind it: `R=RV`, `R=RV TC1=0`): the value as it is written
  (`R={G*2}`); a sum with nothing around it gets round brackets (`R=(1K+2K)`);
- one point of a `pwl( ... )` list, or of a comma list of a field outside every round bracket
  (`IC=AV,AV,0` on a MOSFET's line): both simulators refuse round brackets there, so the value
  keeps its braces or quotes, and a sum with nothing around it gets braces;
- a word of its own (`R1 A B RV`, `R1 A B {RV}`, written by `expand()`): a sum with nothing
  around it gets braces (`R1_X1 N 0 {1K+2K}`; as it was written the simulators read 2 V for
  3 V or refused the line), and round brackets where it is the value of a field (`W=WN`).

A number, one name, and a number with a sign as a whole value are put in as before, everywhere.
A number with a sign inside an expression gets brackets (`I=2m-RV*1u` with `RV=-3k` is
`I=2M-(-3K)*1U`). A parameter set to an expression of its own name still ends (issue 2175):
`W='W*2'` gives `I=V(N,0)/(W*2)`.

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
said directly under the top level, where the netlist is right, and its second cure failed for a
plain name that ended a field (left then). The case it was written for (`W={W*2}` at a second level) is named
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

Measured for the name that ends a field (13 December 2026; `bytes2.sh`, `cmp2.py`, `sim2.sh`,
`sim3.sh`, `nb.sh` in `/home/analog/gbs15/R14/A/p2/`). The list above was measured while such a
name was still left and said; where this list gives another count, it holds:

- the same 403 inputs through the step that left such a name and through the step as it is,
  under `gawk` and under `mawk`: 379 are the same bytes; 20 differ only at the end of device
  lines where the line ended with a plain name (102 lines); 4 differ only in the `.lib` line of
  issue 2248; nothing else differs, behind the line breaker too. The step's comment lines go
  from 957 to 856 under `gawk` (956 to 855 under `mawk`): each of the 101 that went stood ahead
  of one of those lines. The 102nd line was never said and is right both ways (the top level's
  own name handed down in braces: `R=RV` is now `R={RV}`; 2 and 2 on both simulators);
- the look's deck `fe`, the reader's decks `d06`, `d11`, `d14` and sheets `s05`, `s06`, each
  simulated hierarchical, flat by the step that left the name and flat by this one, on the stock
  ngspice and on the user's build: the flat netlist now gives the hierarchical figure on both
  (3, 3, 1.5, 3, 1.207, 3, where it gave 1, 1, 1.914, 1, 1.5, 1), and none has a comment line;
- of the library's 182 sheets six have such lines (`0_examples_top`, `LCC_instances`,
  `bus_keeper`, `test`, `test2`: the lengths `L=LLP`, `L=LLN`, `L=LP` of their inverters and
  gates; `solar_panel`: the `ISC` that ends its source's expression). `LCC_instances`,
  `bus_keeper`, `test` and `test2` are named no more: six sheets of the library are named, with
  33 comment lines (ten with 75 before). The 20 sheets of `sky130A/xschem_libs` and the bench
  `tb_bandgap` are as they were (9 named; 50 comment lines, the same first place); of the look's
  three decks `fe` is named no more;
- by decks, each field the step works through (`R=`, `C=`, `L=`, `V=`, `I=`, `VALUE=`, `VOL=`,
  `CUR=`), two names in one text, a name behind a function's bracket, the last field of a
  MOSFET: the value is put in, the same bytes under both awks. A default nobody handed down
  stays and is said (9 hierarchical, 7 flat, as before). The crossed deck of Limits (`RA=3k
  RB=RA`, the resistor `R=RB`): `gawk` writes `R=RA` and says so (1 for 3, as wrong as before
  and said as before), `mawk` writes `R=3K` and says nothing.

Measured for a value that is more than one number or one name (13 December 2026; `run.sh`,
`tab.py`, `sim403.sh`, `chg.py` in `/home/analog/gbs15/R14/A/w1/`; the table is in the receipt
`doc/claude/left_1915_batch/receipts/R14-A-fix.md`, `## Repair pass (part 2)`):

- each place of a name (the end, the middle and the quoted form of a B source's expression,
  behind a minus sign, in a function's bracket, under a power, twice in one text, one level
  further down, a G source with `CUR=` and with `VALUE=`, an E source with `VOL=` and with
  `VALUE=`, a B source with `V=`, a device's line in quotes and in braces, a MOSFET's width, a
  capacitor's `IC=`, the whole value of a field alone and with a field behind it, a point of a
  `pwl` list, a word of its own bare, in braces and in quotes, a field that is the name) with
  each form of value (a number, one name, `{G*2}`, `'G*2'`, `1k+2k`, `(1k+2k)`, `G*2`, `-3k`,
  `{-G*2}`), hierarchical and flat on the stock ngspice and on the user's build, under `gawk`
  and `mawk`: the flat netlist gives the hierarchical figure in every one, but for the two
  kinds under Limits (a `.param` line inside a block: left and said; a `pwl` list inside a
  larger expression: refused): of 293 decks 279 give the hierarchical figure, 8 are left and
  said, 6 are refused. The step before this point gave another figure or a refused line, with
  nothing said, in 103 of them;
- the 403 kept inputs through the step before this point and through the step as it is, under
  `gawk` and `mawk`: 391 are the same bytes; 12 differ in 37 lines, each a name inside braces
  or quotes whose value is itself in braces or quotes (`R={{W*2}}` is now `R={(W*2)}`: 2 V
  before and after; the library's `sar_adc`, `tb_sar_adc` and `0_examples_top`:
  `C=''1P/2''`, which both simulators refuse, is now `C='(1P/2)'`). No comment line and no
  error output moved. No line whose value is a number, one name, or the whole value of its
  field changed.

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
- **A `.param` line inside a block is not worked on**: a name it reads is left and said, as
  before (row `A2247-W22`: 9 V for 3 V, one comment line).
- **A point of a `pwl` list with something AHEAD of `pwl(` in its expression**
  (`I=V(A,B)/pwl(V(C,B), 0,0, 2,RV)*2`, `1*pwl(...)`, `-pwl(...)`, `RV={G*2}`): both simulators
  refuse the flat netlist's line whatever stands for the name but a number or one name (`only
  literal points are supported`); the hierarchical netlist reads it. The file is refused, not
  read as another figure, and has no comment line. With the list FIRST in its expression
  (`pwl(...)*1`, `pwl(...)+0`) both read the flat line and give the hierarchical figure, as
  they do for a list that is the whole expression (row `A2247-W16`). Measured by the closing
  reader (`/home/analog/gbs15/R14/Av/c2/w1/pwl/`).
- **A comma list written with the names bare** (`IC=AV,AV,0`, `AV={MG*3}`) is refused by both
  simulators in the HIERARCHICAL netlist; the flat netlist writes `IC={MG*3},{MG*3},0`, which
  both read (rows `A2247-W23`, `W24`). An argument of a function is no such point and gets
  round brackets (row `A2247-W25`).
- **A model's name with a sign in it, handed down as a parameter** (`MOD=nm-2`, the MOSFET
  `M1 A A B B MOD ...`), counts as a sum with nothing around it and gets braces (`{NM-2}`),
  which both simulators refuse (`Undefined parameter [nm]`); the hierarchical netlist of such
  a block is refused too. A name without a sign is put in as it is.
- **What counts as an expression with nothing around it**: names, numbers, signs and round
  brackets only. A value with other characters and nothing around it is put in as it is where
  it is a whole value or a word of its own, and in round brackets inside an expression.
- **A name that ends a field, where it stays a name.** One the place handed down under itself
  (`RV=RV`) stays for the top level to give, as everywhere. A default of the block that the place
  does not give has no value in the step's table, at the end of a field as in its middle: it
  stays, and is said as before (row `A2247-L9`). Where the text put in at the end is
  the name of another field of the instance's line (`RA=3k RB=RA`, the resistor `R=RB`), the
  awk's order decides whether that name then gets the line's value, as for two crossed
  parameters (next point), and the line is said exactly where it keeps the name.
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
