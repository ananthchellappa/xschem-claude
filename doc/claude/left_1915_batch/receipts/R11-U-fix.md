# R11-U: netlist lines: a last token is parted from the closing parenthesis of `tcleval(...)` where the line is written (issue 2149); a Verilog netlist works a generator symbol's token out (issue 2150)

Builder of item U, eleventh round, 2026-12-10. Copy `/home/analog/g11u` at `ce551a8a6`, not
committed. Cards
`a-format-that-closes-right-after-its-last-token-is-netlisted-without-that-token` -> `part` (2149),
`verilog-netlist-names-a-generator-symbol-with-its-token-unworked` -> `work-out` (2150).
Both issue numbers are used. Probes and logs: `/home/analog/gbs15/R11/U/`. One pass, with one
repair of my own suite named below; no second reader yet.

**Procs and C functions changed or added (full names):**

- `src/token.c`, added: `format_part_wrapper` (static, before `print_vhdl_primitive`).
  Changed: `print_spice_element`, `print_spectre_element`, `print_vhdl_primitive`,
  `print_verilog_primitive` (ONE line each: `format_part_wrapper(inst, &format); /* issue 2149 */`,
  right before `s=format`; the function takes the instance since the repair pass), `print_verilog_element` (the two lines that take the symbol's name
  now take `translate(inst, get_sym_name(inst, 0, 0, 0))`, and a comment).
- No Tcl proc is changed. No header is changed. `src/verilog_netlist.c` is NOT changed
  (`verilog_block_netlist`, `global_verilog_netlist`: the block's `module` line was right
  before, see "Today").
- `src/startup_quiz_bank.tcl`: two questions under the topic `Netlist names and notes` (it
  held three of six, now five): `netlist-last-token-before-wrapper-paren`,
  `verilog-generator-name-worked-out` (both multiple choice).
- New suites, each registered in `hcases` AND `dcases` before `test_no_untitled_litter`:
  `tests/headless/test_netlist_last_token_wrapper_2149.tcl` (19 checks; 13 before the repair pass),
  `tests/headless/test_verilog_generator_name_2150.tcl` (4 checks).
- New issue files: `doc/claude/issues/2149-a-last-token-that-runs-into-the-closing-parenthesis-of-tcleval-was-netlisted-without-that-token.md`,
  `doc/claude/issues/2150-a-verilog-netlist-named-a-generator-symbol-with-its-token-not-worked-out.md`
  (`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`).

## What is built

### "Today", measured first (COMMON.md, point 24)

On the code before the round (`/home/analog/g11o/src/xschem`, run through my copy's launcher
with `XSCHEM=`, no display, throwaway HOME; `sc/p1.tcl`, `logs/p1_before.txt`; the same probe on
my build: `logs/p1_after.txt`). A two-pin source of the designer's own, `value=1`, between the
nets A and 0; only the format differs.

| the symbol's format | before | now |
|---|---|---|
| `@name @pinlist @value` | `V1 A 0 1` | the same |
| `tcleval(@name @pinlist @value)` (the card) | **`V1 A 0`** | `V1 A 0 1` |
| `tcleval(@name @pinlist @value )` | `V1 A 0 1` | the same |
| `tcleval(@name @pinlist @value) ` and with a newline after it | `V1 A 0` | `V1 A 0 1` |
| the format on two lines (`... @pinlist` / `+ @value)`) | `V1 A 0` | `V1 A 0 1` |
| `tcleval(@name @pinlist %value)` | `V1 A 0 value` | `V1 A 0 1` |
| `tcleval(@name @@p @@m)` | `V1 A` | `V1 A 0` |
| `tcleval(@name @value @pinlist)` | `V1 1` | `V1 1 A 0` |
| `tcleval(@name @value @#0 @#1)` | `V1 1 A` | `V1 1 A 0` |
| the card's format with `value="sin(0 1 1k)"` | `V1 A 0` | `V1 A 0 sin(0 1 1k)` (the blank form gave and gives the same) |
| a current source, `value=1m`, the card's format | `I1 A 0` | `I1 A 0 1m` |
| Spectre, `tcleval(@name ( @pinlist ) vsource dc=@value)` | `V1 ( A 0 ) vsource 'dc='` | `V1 ( A 0 ) vsource dc=1` |
| a primitive's `verilog_format` `tcleval(assign #@delay @@p = @@m)` | `assign #3  A  =` | `assign #3  A  =  0` |
| a primitive's `vhdl_format` `tcleval(@@p <= @@m)` | `A <=` | `A <= 0` |
| `verilog_format` `tcleval(assign @@p = @@m ^ @delay)` / `vhdl_format` `tcleval(@@p <= @@m after 1 ns * @delay)` | `assign  A  =  0  ^` / `A <= 0 after 1 ns *` | `... ^ 3` / `... * 3` |

So the card's "Today" holds, and the two things the look had only read are measured: the
Verilog and VHDL formats of a primitive are cut the same way, and a current source is.

Read as before, by both builds (the same line before and now; what each does):

| the symbol's format | the line, before and now |
|---|---|
| `tcleval(@name @pinlist @value))` (a second parenthesis) | `V1 A 0` |
| `tcleval(@name @pinlist @par(x))` with `par(x)=7` on the instance (a name that holds a parenthesis) | `V1 A 0` |
| an escaped parenthesis (`@value\\\\)` in the symbol's file, `@value\)` as the printer reads it) | `V1 A 0 1` |
| `@value\)` and `@value\\)` in the symbol's file (both reach the printer as `@value)`: the card's case) | before `V1 A 0`, now `V1 A 0 1` |
| `tcleval(@name @pinlist [expr (@value)])` (nested) | not worked out: `* NOT IN THIS NETLIST: V1 on ... Tcl says unbalanced open paren in expression "("` and `?`; the status line says `The netlist lacks V1: its line cannot be worked out (see the Command window)` |
| `tcleval(@name @pinlist [expr (@value )])` | `V1 A 0 1` |
| `tcleval(@name @pinlist [string length @value])` | not worked out, said as above |
| `tcleval(@name @pinlist [string trim (@value) ()] )` (a token before `)` inside a Tcl command) | `V1 A 0` |
| `tcleval(@name @pinlist @value;)` | `V1 A 0 1;` |
| `@name @pinlist (@value)` (no wrapper) | `V1 A 0 (` |
| `tcleval(@name @pinlist %nosuch)` / `@nosuch)` | `V1 A 0 nosuch` / `V1 A 0` |
| `tcleval(@name @pinlist @value) m=1` (a text after the parenthesis) | `V1 A 0` |
| `tcleval(@name @pinlist @value @tcleval([expr\ 1+1]))` | `V1 A 0 1 ?` |

Verilog (`sc/p2.tcl`, `logs/p2_before.txt`, `logs/p2_after.txt`): on the code before, the
instance lines read `res_tcl_@value\` (`test_generators`), `mosgen_tcl_@model\` four times
(`test_mosgen`), `symbolgen_tcl_inv_@ROUT\` and `symbolgen_tcl_buf_@ROUT\` (`test_symbolgen`),
and the six lines of the card on `test_generators` of `sky130_tests`. **The block's line was
right before**: `module symbolgen_tcl_inv_1200`, `module symbolgen_tcl_buf_1200`. So nothing
is built in `verilog_block_netlist`; before the change the instance named a module that the
same file defines under another name.

### Issue 2149: the cause and the change

The four printers replace the tokens of the format first, wrapper included, and hand the line
to Tcl afterwards; a token ends at a blank, a tab, a newline, a `;`, the next token or an
escaped character, so the last token was `@value)`. `format_part_wrapper` works on the
printer's own copy of the format, before the loop reads it: when the text starts `tcleval(`,
its last character before blanks, tabs and newlines is `)` (the one `tclpropeval2`'s `regsub`
takes off), and a plain name runs from an `@` or a `%` right into that parenthesis, a
backslash is put before the parenthesis. An escaped character is how the printers' loops
already end a token, and they print the character itself after the token's value. So the
line handed to Tcl is `tcleval(V1 ?1 A ?1 0 1)`: the same bytes the format without its
wrapper gives, with no blank added.

A name is plain when nothing between its `@` or `%` and the parenthesis is a parenthesis, a
bracket, a brace, a double quote or a backslash. That is the narrow reading: every shape of
the second table above keeps its line. Where no token is being read at the parenthesis (an
escaped `@`, a `%` with nothing after it) the backslash changes nothing: an escaped `)`
outside a token is printed as `)`.

`format_uses_token` (the unused-attribute warning of issue 0970, `netlist_unworked_reads` of
issue 1989, the automatic separate copy of issue 1201) already took `@value)` for a use of
`value`: those three agreed with the parted reading before and are untouched.

### Issue 2150: the cause and the change

`print_verilog_element` took the name from `get_sym_name` and cleaned it with `sanitize`,
without `translate` between the two. It now calls what `print_vhdl_element`,
`print_spice_element` and `print_spectre_element` call. `translate` reads from a copy of its
own since issue 2093, so the stray tail of that issue cannot come here. A `verilogprefix`
stays in front of the worked-out name.

### Rows, and how each was seen red

Seen red by running the suites as they stand now on the code before
(`XSCHEM=/home/analog/g11o/src/xschem tests/headless/run_suites.sh --nogui <suite>`, and once
on the display arm): `logs/s2149_before_nogui.log` (`10 FAILED, 3 passed`),
`logs/s2150_before_nogui.log` (`3 FAILED, 1 passed`), `logs/s_before_display.log` (the same
counts with a display).

| row | what it reads | before |
|---|---|---|
| LT1 | the card's source: `V1 A 0 1` | red: `V1 A 0` |
| LT2 | the blank form and the form without wrapper: the lines they gave before | held |
| LT3 | no sentence of the netlist or of a text at that netlist, no comment in the file | held |
| LT4 | a blank or a newline after the parenthesis, a format on two lines | red: `V4 A 0`, `V5 A 0`, `V6 A 0` |
| LT5 | the last token is `%value`, `@@m`, `@pinlist`, `@#1` | red: `V7 A 0 value`, `V8 A`, `V9 1`, `V10 1 A` |
| LT6 | `value="sin(0 1 1k)"`: whole, as with the blank | red: `V11 A 0` |
| LT7 | a current source: `I1 A 0 1m` | red: `I1 A 0` |
| LT8 | a block whose format closes after `@symname`: `x1 A 0 ltblk`, and its definition | red: `x1 A 0` |
| LT9 | a generator symbol (`ltgen.tcl(@lab\)`, issue 1604's kind of name) whose format closes after `@symname`: `R1 A 0 ltgen_tcl_VDD`, `R2 A 0 ltgen_tcl_VSS` | red: `R1 A 0`, `R2 A 0` |
| LT10 | ten shapes the cure leaves alone, each with the line it gave before | held |
| LT11 | Spectre: `V1 ( A 0 ) vsource dc=1`, as the blank form | red: `'dc='` |
| LT12 | a primitive's `verilog_format`: `assign #3 A = 0` | red: `assign #3 A =` |
| LT13 | a primitive's `vhdl_format`: `... after 1 ns * 3` | red: `... after 1 ns *` |
| VG1 | Verilog names: `vgen_tcl_VDD vgen_tcl_VSS pre_vpre_tcl_VDD vplain` | red: `vgen_tcl_@lab\`, `pre_vpre_tcl_@lab\` |
| VG2 | no `@` and no backslash in that Verilog netlist | red: two of each |
| VG3 | SPICE and VHDL carry the same names | held |
| VG4 | the tree's `test_symbolgen`: each instance names the module the netlist defines | red: `symbolgen_tcl_inv_@ROUT\` |

A repair of my own suite: row LT3 first read the status line (`xschem get statusmsg`), which
holds the pointer's place when there is a display, and was red on the display arm alone. It
now reads the two sentence counters (`::netlist_unworked(count)`, `::text_unworked(count)`), as
the suites of issues 2091 and 2092 do; green on the three arms, held on the code before.

### The simulator (the copy of the user's build `/home/analog/gbs15/R9/simbin/ngspice` and a stock one, one run at a time, `set num_threads=2`)

The netlists of the probe with `op` and `print v(a) v(b)` added (`sim/*.cir`, `sim/*.out`);
two 1k resistors from A over B to 0.

| netlist | the simulator |
|---|---|
| the voltage source, before (`V1 A 0`) | `Note: v1: has no value, DC 0 assumed`; `v(a) = 0.000000e+00`, `v(b) = 0.000000e+00`; exit 0 |
| the voltage source, now (`V1 A 0 1`) | `v(a) = 1.000000e+00`, `v(b) = 5.000000e-01`; exit 0 |
| the current source, before (`I1 A 0`) | `Note: i1: has no value, DC 0 assumed`; `v(a) = 0.000000e+00`, `v(b) = 0.000000e+00`; exit 0 |
| the current source, now (`I1 A 0 1m`) | `v(a) = -2.00000e+00`, `v(b) = -1.00000e+00`; exit 0 (1 mA through 2k, by hand: 2 V) |

So a current source of that shape ran as 0 A with a green end too. The same four netlists on
the stock simulator of this machine (`/usr/bin/ngspice`, ngspice-45.2; `sim/stock_*.out`): the
same four answers, the same two notes, exit 0 each.

### The user's form (their start line, a copy of their settings, the Tip of the day on, 1366x768)

The scripts of item X's rehearsal, copied into `/home/analog/gbs15/R11/U/reh/` and pointed at
my copy (`cards.sh`, `kx.sh`, `start.sh`, `mkroot.sh`, `sc/cards.tcl`; records
`reh/logs/cU1.txt` to `cU3.txt`). Each is one start of `./sky130A/run.sh <sheet>
--netlist_path <scratch>/nl` on a private display with openbox, the Tip of the day closed with
its Close, then the key `n` with the keyboard on the drawing.

- U1, the sheet `tops_close` (the look's source symbol): no box came up;
  `grep -n '^V1\|^R\|NOT IN' nl/tops_close.spice` -> `3:V1 A 0 1 | 4:R1 A B 1k | 5:R2 B 0 1k`.
- U2, the sheet `top_tclok` (the look's block): no box;
  `2:**.subckt top_tclok | 4:x1 A B blk_tclok | 19:.subckt blk_tclok A B`.
- U3, `test_generators` of `sky130_tests`, Options > `Netlist format / Symbol mode` >
  `Verilog netlist`, key `n` (the `Info window` with the netlister's remarks came up, as
  before, and was closed with `Dismiss`); `grep -n '_tcl' nl/test_generators.v` ->
  `11:tier_tcl_VDD | 16:tier_tcl_VSS | 22:tier_tcl_VSS | 27:tier_tcl_VSS | 32:res_tcl_100 | 37:res_tcl_0_1`.

No autosave file in the tree or the scratch root after any of the three; nothing in the
home's `.xschem/simulations`.

### Byte for byte (the brief's comparison)

`sc/p3.tcl`, `cmp.sh`; every sheet netlisted in SPICE, Spectre, Verilog and VHDL by both
builds, no display, into my folder; then every file compared after the three names that
differ by the run itself are made one (the tree's name, the run's folder, the throwaway
HOME's name in `pre_osdi /tmp/xschem-test-home...`).

- List A, 150 sheets (`listA.txt`): every `.sch` under `xschem_library/examples`,
  `generators`, `logic`, `binto7seg`, `rom8k`, `xTAG`, `ngspice`, `inst_sch_select`, `pcb`.
  Each build read the sheets of its own tree. 600 netlists each, the same set of files.
- List B, 127 sheets (`listB.txt`): every sheet under `sky130A/xschem_libs/sky130_tests` and
  `sky130_tests_ase` (the bandgap bench among them), with the workarea's libraries registered
  as `sky130A/cadence_style_rc` does (`library.defs`, `SKYWATER_MODELS`, `sky130_procs.tcl`).
  508 netlists each, the same set of files.
- **SPICE, Spectre, VHDL: no file differs** (831 files).
- **Verilog: 7 of 277 files differ, and every changed line is a generator symbol's name**
  (`cmpA/diff.txt`, `cmpB/diff.txt`; 28 lines changed in all): `test_generators` of
  `sky130_tests` (the card's six lines), `top` of `sky130_tests` and of `sky130_tests_ase`
  (six each), `xschem_library/generators/test_generators` (one), `test_mosgen` (four),
  `test_symbolgen` (two), `examples/0_examples_top` (three).
- So issue 2149's change moved no line of any netlist of the tree, which fits the driver's
  scan (no symbol of the tree has such a format).
- A trap of the method, for the next comparison: the code before reading a sheet of ANOTHER
  tree writes `[xschem get current_name]` of `ngspice/solar_panel` as a whole path, and
  relative when the sheet is in its own tree; my first run had that false difference in four
  files (`p3A_before`), the second (`p3A_before2`) lets each build read its own tree.
- Time of the whole of list B (508 netlists, one start): at most 115 s before and 95 s now
  (from the start times in `logs/waits.txt`; coarse, the machine was shared). The change adds
  one `strstr` per element line and one byte to a format that is parted. Memory: not measured.

### What changed that nobody asked for (against the unrepaired code)

- `%value)` at the wrapper's end: before the word `value` was written; now the attribute's
  value (confirm card C1).
- `xschem print_spice_element <instance>` (the line to the terminal) goes through the same
  printer and shows the parted line.
- The last value is handed to Tcl like every other place of a `tcleval(` format (the second
  reader's F2): a bracket or a dollar in it that Tcl cannot work out (`value="v[1]"`) takes the
  device out of the netlist, and it is said (`* NOT IN THIS NETLIST: V1 on ...`), as the blank
  form always did; before, the value was left out and the line read `V1 A 0`. Row LT17.
- Nothing else that a designer would notice: the comparison above, the family's suites, and
  the second table of "Today".

### States beside the item that were tried

`sc/p5.tcl`, `logs/p5.txt` (my build): see "Runs on the last state" for its lines.

- The format typed on the INSTANCE (`format="tcleval(@name @pinlist @value)"` on a plain
  source): parted the same way.
- The designer's source inside a block one level down, the block's own format closing after
  `@symname`; a flat netlist; the block's sheet as the top with `top_is_subckt`; Spectre.
- Two windows, a second tab, undo, the session log, a run under way, a read-only sheet: the
  change keeps no state and writes nothing but the netlist line; not driven.
- A netlist written before the change keeps its line on disk until the sheet is netlisted
  again (`Run` of an earlier netlist in ASE-L runs what the file holds).

## Decisions that are the user's

- **Confirm C1: `%value)` is parted like `@value)`.** The card says "the last token"; a token
  written with `%` is one. Before: `V1 A 0 value` (the word); now `V1 A 0 1`. The other way:
  part only tokens written with `@`.
- **Confirm C2: the parting adds no blank to the line.** The look's wording was "the form
  with the blank"; I escape the wrapper's parenthesis in the printer's copy instead, which
  ends the token the same way and gives the bytes the format gives without its wrapper
  (`V1 A 0 1`, with no blank added at its end). The other way: insert a blank; not built,
  so not compared.
- **Open O1: what is read through `translate`**: a `device_model` line (finding F2), the
  texts of a symbol and the Verilog `timescale` lines (finding F1): parted there too (the
  model lines alone, or all), or left. Not built: the card names the place the four element
  printers share, the brief gives me the element and the block line only, and the wider cure
  changes how the text of every symbol on every sheet is read. **`leave` is recommended**
  (ruling R7): the second reader counted the attributes and texts that start `tcleval(` in
  every `.sym` and `.sch` of the tree (4745 files), of the sky130 library (780 files) and of
  the design workarea (458 files, counts alone): the number whose last plain token runs into
  the closing parenthesis is 0, in `device_model`, in a text and in every other attribute.
- **Open O2: the shapes left alone** (`@value))`, `@par(x))`, `[expr (@value)])`, a bus pin
  `@@A[3:0])`, `(@value)` without the wrapper): the brief's narrow reading is built; reading
  tokens differently everywhere is the card's cure 3, which was not chosen.

## Gaps I know of

- The bus pin `@@A[3:0])` and the Verilog `timescale` / preprocessor lines are by reading;
  `spectre_device_model` too (the SPICE `device_model` is measured, finding F2).
- LVS, flat and tEDAx netlists were not netlisted by me; they are in the second reader's
  compare (`/home/analog/gbs15/driver/verify11_U.md`, point 1: 498 sheets, 8 ways, 3982
  netlists per build: SPICE, Spectre, VHDL, tEDAx, flat, LVS and top-as-subcircuit identical).
- The comparison covered 277 sheets of the tree; `mips_cpu`, the standard-cell libraries'
  own sheets and `xschem_libs_newsym` were not netlisted.
- The hcases-only fences (`test_issue_stamp`, `test_home_isolation`,
  `test_registered_banner_1626`, `test_auto_specialize_1201`,
  `test_hash_extra_node_warn_0165`) ran without a display only.
- The build shows three warnings, all in `is_expr` (`assignment discards 'const'
  qualifier`), older than this item; none in the lines I wrote.
- Not looked at on the user's own screen; the three look steps were run off screen only.

## Findings

### F2 MEDIUM (older, a sibling of issue 2149 on a NETLIST line, not built): a `device_model` wrapped as `tcleval(` that closes right after a token is written without it

`sc/p6.tcl`, `logs/p6_before.txt`, `logs/p6_after.txt` (the same line on both builds), the
simulators' outputs `sim/user_dm_*.out` and `sim/stock_dm_*.out`. A diode symbol of the
designer's own, `is=2e-14` and `par=n=2` on the instance:

| the symbol's `device_model` | the line in the SPICE netlist | the simulator (the user's build and stock ngspice-45.2) |
|---|---|---|
| `.model MYDC D is=@is` | `.model MYDC D is=2e-14` | (not run for this row) |
| `tcleval(.model MYDB D is=@is )` | `.model MYDB D is=2e-14` | `i(v1) = -2.37439e-04`, exit 0 |
| `tcleval(.model MYDA D is=@is)` | **`.model MYDA D is=`** | `Error in netlist line no. 5 ...`, `ERROR: fatal error in ngspice, exit(1)`, exit 1 |
| `tcleval(.model MYDD D @par)` | **`.model MYDD D`** | a bare model line runs with the defaults and ends well: `i(v1) = -1.18720e-04`, exit 0 |
| `tcleval(.model MYDE D @par )` | `.model MYDE D n=2` | (not run) |

Cause: the model lines are not written by the element printers. `spice_netlist()` and
`spectre_netlist()` take the instance's, then the symbol's `device_model`
(`spectre_device_model`) and hand it to `translate` when it holds an `@`; `translate` has the
same loop and the same order (tokens first, Tcl afterwards). My cure does not reach it, and the
brief gives me the element and the block line only. The first shape is refused by the
simulator with nothing that names the cause; the second is the card's own class (a green run
on a circuit that was not drawn), in a shape a designer is less likely to write than
`... @value)`. Size of a cure: `format_part_wrapper` made reachable from the two netlisters
(one declaration in `src/xschem.h`) and called on the text at the four reads, with two rows;
or the call inside `translate`, which also settles F1 and changes how every symbol's text is
read. Open card O1 holds both.

### F1 LOW (older, a sibling of issue 2149, not built): a text of a symbol `tcleval(R=@value)` shows `R=` on the sheet

`sc/p4.tcl`, `logs/p4_before.txt`, `logs/p4_after.txt` (the same on both builds):
`xschem translate R1 {tcleval(R=@value)}` answers `R=`; `{tcleval(@value)}` answers nothing;
`{tcleval(@value )}` answers `1k `; `{(@value)}` answers `(`. Cause: `translate` has the same
loop and the same order (tokens first, Tcl afterwards). It is seen on the sheet at once and
no file is written wrong. By reading, the Verilog `timescale` and `verilog_preprocessor` lines
are written through `translate` too (`global_verilog_netlist`, `verilog_block_netlist`), so a
directive wrapped in `tcleval(` that closes right after a token would lose it: not measured.
By reading, the cure would be the same call in `translate` on the copy it already makes, and
a comparison of every symbol's texts; it is open card O1.

## What the driver must decide

1. **F2 first**: an older fault of the same cause on a netlist line that this card's cure does
   not reach (`device_model`): a card for the page, with its two cures (the model lines alone,
   or `translate` as a whole, which is F1's too).
2. C1 and C2 are confirm cards; O1 (findings F2 and F1) and O2 are open cards for the page.
3. A paper change at the join, not made here (the file is item X's): in
   `doc/claude/issues/2093-a-generator-symbols-name-in-a-netlist-carried-the-tail-of-the-sheets-path.md`,
   Limits, the bullet that starts `**Verilog** names the symbol of such an instance without
   working the token out at all` can end with `Cured since: issue 2150.`

## Cards

The three look cards are in COMMON.md point 70's form since the repair pass (ruling R3): the
start line is typed from the root of the tree and carries `--norecent`; a card's scratch sheet
is made by lines a hand can type; nothing leans on a folder of the round, and no sheet is
opened through a link. Each was run again as typed, off screen at 1366x768 with the Tip of
the day on (see "Repair pass 1").

**Look U-1 (issue 2149): a source whose format closes right after `@value`.**
1. In a terminal, from the root of the tree:
   `mkdir -p ~/u11try1`, then (one line)
   `printf '%s\n' 'v {xschem version=3.4.8RC file_version=1.3}' 'G {}' 'K {}' 'V {}' 'S {}' 'E {}' 'C {devices/vsource} 0 0 0 0 {name=V1 value=1 format="tcleval(@name @pinlist @value)"}' 'C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}' 'C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}' > ~/u11try1/u1.sch`
   Start: `./sky130A/run.sh ~/u11try1/u1.sch --norecent --netlist_path ~/u11try1/nl`.
2. With the pointer in the drawing, key `n`. No box comes up.
3. In a second terminal: `grep -n '^V1' ~/u11try1/nl/u1.spice`.
   To see: `3:V1 A 0 1` (before the round: `3:V1 A 0`). Nothing is said.
   (The format is typed on the instance of the stock `vsource`; a symbol of your own with
   that format gives the same line.)

**Look U-2 (issue 2149): a block whose format closes right after `@symname`.**
1. In a terminal, from the root of the tree:
   `mkdir -p ~/u11try2`, then (one line)
   `printf '%s\n' 'v {xschem version=3.4.8RC file_version=1.3}' 'G {}' 'K {}' 'V {}' 'S {}' 'E {}' 'C {examples/cmos_inv} 0 0 0 0 {name=x1 format="tcleval(@name @pinlist @symname)"}' > ~/u11try2/u2.sch`
   Start: `./sky130A/run.sh ~/u11try2/u2.sch --norecent --netlist_path ~/u11try2/nl`.
2. With the pointer in the drawing, key `n`. The `Info window` with the netlister's remarks
   comes up (the block's two pins are not wired): close it with `Dismiss`.
3. In a second terminal: `grep -n '^x1\|^\.subckt' ~/u11try2/nl/u2.spice`.
   To see: `3:x1 net1 net2 cmos_inv` (before the round: `3:x1 net1 net2`) and
   `9:.subckt cmos_inv Z A  WN=15u WP=45u LLN=3u LLP=3u`.

**Look U-3 (issue 2150): the Verilog netlist of `test_generators`.**
1. In a terminal, from the root of the tree: `mkdir -p ~/u11try3`. Start:
   `./sky130A/run.sh sky130A/xschem_libs/sky130_tests/test_generators/schematic/test_generators.sch --norecent --netlist_path ~/u11try3/nl`
   (the tree's own sheet, only read; nothing is saved).
2. Options > `Netlist format / Symbol mode` > `Verilog netlist`; with the pointer in the
   drawing, key `n`. Close the `Info window` with the netlister's remarks: `Dismiss`.
3. In a second terminal: `grep -n '_tcl' ~/u11try3/nl/test_generators.v`. To see:
   `11:tier_tcl_VDD`, `16:tier_tcl_VSS`, `22:tier_tcl_VSS`, `27:tier_tcl_VSS`,
   `32:res_tcl_100`, `37:res_tcl_0_1` (before the round: `tier_tcl_@lab\` and
   `res_tcl_@value\` at the same six lines).

**Open card O1 (older, NOT built; `leave` recommended): the same cut in what is read through
`translate`.** A `device_model` wrapped as `tcleval(` that closes right after a token is
written without it (`.model X D is=`, which the simulator refuses; a last whole parameter is
left out and the run ends well on the default model), and a text of a symbol
`tcleval(R=@value)` shows `R=` (findings F2 and F1). No symbol or sheet of the tree (4745
files), of the sky130 library (780 files) or of the design workarea (458 files) has an
attribute or a text of that shape today: the second reader's count is 0. Options: `leave`
(recommended); `models`: part the model lines alone (the two netlisters call the function at
their four reads of `device_model`); `all`: the call inside `translate`, which changes how the
text of every symbol is read.

**Defect card U-D1 (older, beside the item, NOT built; `look` recommended): the flat SPICE
netlist of `sr_flop` never ends.** The second reader's finding F4 (MEDIUM), not measured by
me. The reader's steps (`/home/analog/gbs15/R11/Uv/sc/flat1.tcl`, logs
`Uv/logs/flat_before.txt`, `flat_after.txt`): `xschem_library/examples/sr_flop.sch`, or its
copy `tests/test_sweep_diff/examples/sr_flop/schematic/sr_flop.sch`, loaded alone in a fresh
xschem without a display; `set flat_netlist 1`; `xschem netlist`. Today, on the code before
the round and now alike: the hierarchical netlist is written (1386 bytes); the flat one stands
with `awk -f src/flatten.awk` at 99 % of a processor and an empty file until a `timeout` ends
it (40 s, 170 s and 400 s were tried; exit 124 each time). With a window this is a frozen
xschem. `src/flatten.awk` is not changed by this item. Options: `look` (recommended: a look
finds the cause first); `leave`. The steps in the user's form (the menu's entry for a flat
netlist, the key) are not written here: nobody has rehearsed them.

## Join

- Neighbours: V (`g11v`) may touch the head of each writer's driver; W (`g11w`) a count the
  netlist writes. I changed neither a driver's head nor a count: only the five functions
  named at the top, all in `src/token.c`. If V or W touch `print_spice_element`,
  `print_spectre_element`, `print_vhdl_primitive`, `print_verilog_primitive` or
  `print_verilog_element`, my lines are: one call (`format_part_wrapper(inst, &format);`)
  before `s=format` and after the format is settled in the first four, and the
  two `translate(inst, get_sym_name(inst, 0, 0, 0))` in the last.
- `tests/run_regression.tcl`: two lines in each list, before
  `"headless/test_no_untitled_litter"]`.
- `src/startup_quiz_bank.tcl`: my two entries stand after `generator-name-no-tail`; the topic
  `Netlist names and notes` then holds five of six. Their proofs quote lines that are mine
  alone (`static void format_part_wrapper(int inst, char **format)`, the count of
  `format_part_wrapper(inst, &format); /* issue 2149 */`, which is four, and the two `translate`
  lines of `print_verilog_element`).
- Papers of other items that name this ground: issue 2093's Limits (the Verilog line) and
  issue 1989's family say nothing that is now wrong; 2093's second Limits bullet describes
  what issue 2150 cured.

## Runs on the last state

(The first pass's runs, on its last state: my suite had 13 rows then. The runs on the state
that is handed back, 19 rows, are under "Repair pass 1" at the end.)

All through `tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private` (the
display arm on a private Xvfb with openbox), one suite at a time, each start behind the guard
(`fam.sh`; one verdict line per suite in `logs/fam/<run>_<arm>.txt`, the logs beside them). The
figures are the suites' check counts; every run below ended `PASS`.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_netlist_last_token_wrapper_2149` (new) | 13 | 13 | 13 |
| `test_verilog_generator_name_2150` (new) | 4 | 4 | 4 |
| `test_generator_paren_1604` | 41 | 46 | 46 |
| `test_generator_name_no_tail_2093` | 4 | 4 | 4 |
| `test_netlist_block_definition_said_2091` | 18 | 20 | 20 |
| `test_netlist_value_question_mark_said_2092` | 15 | 17 | 17 |
| `test_netlist_unworked_line_said_1989` | 19 | 26 | 26 |
| `test_netlist_device_line_said_2012` | 14 | 15 | 15 |
| `test_generator_shell_1610` (in `hcases` only) | 18 | 18 | 18 |
| `test_netlist_case_collision` (in no list: by hand) | 40 | 41 | 41 |
| `test_vhdl_component_index_1611` (in `hcases` only) | 18 | 18 | 18 |
| `test_fluid_capture_1817` | ALL PASS | ALL PASS | ALL PASS |
| `test_startup_quiz` | 576 | 661 | 661 |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_no_untitled_litter` | 21 | 21 | 21 |
| `test_issue_stamp` (in `hcases` only) | 102 | not run | not run |
| `test_home_isolation` (in `hcases` only) | 123 | not run | not run |
| `test_registered_banner_1626` (in `hcases` only) | 10 | not run | not run |
| `test_auto_specialize_1201`, `test_hash_extra_node_warn_0165` (they name the printers) | 85, 15 | not run | not run |

The `skip:` lines of these runs (rows nobody ran on that arm):

- `--nogui`: `test_generator_paren_1604` D1 to D5 (a Tk listbox); `test_netlist_block_definition_said_2091`
  BD2c, BD14; `test_netlist_value_question_mark_said_2092` NV2c, NV10;
  `test_netlist_unworked_line_said_1989` NU2c, NU11; `test_netlist_device_line_said_2012` ND2c;
  `test_fluid_capture_1817` G1 to G10 (each: no display on this arm). All of them ran on the
  display arm and on `--logdir`.
- Every arm: `test_no_untitled_litter` G1 (it reads what the whole regression left; "not
  started by tests/run_regression.tcl"). The driver's full regression runs it.
- My two suites print no `skip:` line on any arm.

The suites that read `src/token.c` as text (COMMON.md, point 68; found by
`/usr/bin/grep -rl 'src/token.c\|src token.c' tests/headless`), `--nogui` only, each `PASS`
(`logs/fam/r3_nogui.txt`): `test_add_wire_label` 234, `test_backannotate_digital` 84,
`test_empty_value_swallows_token_0183` 69, `test_one_level_netlist_says_it_2094` 15,
`test_op_annot` 486, `test_resolved_net_attr_scope_0163` 34, `test_resolved_net_bus_global_0157`
19, `test_resolved_net_templ_fallback_0164` 23, `test_results_select` 378,
`test_sky130_multiplier_shown_1943` 21, `test_spice_get_node_0861` 23,
`test_tedax_extra_pinnumber_0179` 10, `test_unused_attr_0970` 67.

Reds on the way, both mine and both repaired: `test_startup_quiz` row A9 (the explanation of
my first question was 453 characters, the budget is 420; it is 413 now), and row LT3 of my own
suite on the display arm (see "Rows").

On the code before the round (`XSCHEM=/home/analog/g11o/src/xschem`): my two suites are red in
10 of 13 and 3 of 4 rows, without and with a display; nothing else was run there but the
probes (`p1`, `p2`, `p3`, `p4`, `p6`).

The states-beside probe on my build (`logs/p5.txt`):

- `hier spice: {x1 A 0 p5blk | V1 B 0 1 | .subckt p5blk p m | Vin p m 2}` (the block's format
  closes after `@symname`; `V1` carries the card's format on the INSTANCE; `Vin` is the
  designer's source inside the block)
- `hier spectre: {x1 ( A 0 ) p5blk | subckt p5blk ( p m ) | Vin ( p m ) vsource dc=2}`
- `flat spice: {VIN_X1 A 0 2 | V1 B 0 1}`
- `the block's sheet as the top, top_is_subckt: {.subckt p5blk p m | Vin p m 2}`

**The last pass** ran on the binary rebuilt at 01:03 after one rename inside
`format_part_wrapper` (a local called `close`, the name of a library function, became `cl`;
nothing else changed: `sc/p1.tcl` and `sc/p2.tcl` give the same records as before the rename,
`logs/p1_last.txt`, `logs/p2_last.txt`, compared with `cmp`). On it, in this order: the display
arm, 16 of 16 suites `PASS` (`logs/fam/L_display.txt`); `--logdir`, 16 of 16
(`L_logdir.txt`); `--nogui` last, 23 of 23 (`L_nogui.txt`: the sixteen of the other two
arms and `test_auto_specialize_1201`, `test_hash_extra_node_warn_0165`, `test_unused_attr_0970`,
`test_empty_value_swallows_token_0183`, `test_issue_stamp`, `test_home_isolation`,
`test_registered_banner_1626`). The check counts are those of the table.

Not run: the full regression (the driver's); the hcases-only fences with a display; the
whole of `tests/headless` (no sweep); the two suites `test_selflog_grep_guard` and
`test_wave_sigbrowser_0319`, which name `print_spice_element` in a comment only.

## Files changed (`git status --short`)

(Nine lines since repair pass 1: these eight and ` M doc/claude/issues/2093-a-generator-symbols-name-in-a-netlist-carried-the-tail-of-the-sheets-path.md`,
one line changed. `git diff --stat` then: `src/token.c` 61 insertions and 2 deletions, the quiz
bank and the registration as below, issue 2093's file 1 and 1.)

```
 M src/startup_quiz_bank.tcl
 M src/token.c
 M tests/run_regression.tcl
?? doc/claude/issues/2149-a-last-token-that-runs-into-the-closing-parenthesis-of-tcleval-was-netlisted-without-that-token.md
?? doc/claude/issues/2150-a-verilog-netlist-named-a-generator-symbol-with-its-token-not-worked-out.md
?? doc/claude/left_1915_batch/receipts/R11-U-fix.md
?? tests/headless/test_netlist_last_token_wrapper_2149.tcl
?? tests/headless/test_verilog_generator_name_2150.tcl
```

`git diff --stat`: `src/startup_quiz_bank.tcl` 37 insertions, `src/token.c` 44 insertions and
2 deletions, `tests/run_regression.tcl` 4 insertions. Nothing committed.

## The waits, the time, what is left behind

(The first pass; the repair pass's own waits and files are under "Repair pass 1". My folder
holds 57 MB now: `sc/p7.tcl`, the second compare `fx/p3A_r1`, `fx/p3B_r1`, `cmpA_r1`,
`cmpB_r1`, the rehearsal's `reh/*2*.sh`, `reh/pre_U*.sh`, `reh/sc/cards2.tcl`, the build of
before the repair pass `xschem_pass0`, and `receipt_r1.py`, which wrote that section's tables
from the verdict files.)

- Started 00:21:11 by `date`, closed 01:11: the guard's waits were 360 s in all
  (`logs/waits.txt`: each for a load of 14 or more; no HOLD came), the rest reading, building
  and writing. Every build, suite, simulation and xschem start went through
  `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, one process tree at a
  time; the probes under `ulimit -v 4194304` and a `timeout`. Two things beside that rule,
  both without weight: one `--version` query of the stock simulator ran without the guard,
  and a `tail --pid` of my own background shell waited beside the last pass (it starts
  nothing and signals nothing).
- No `kill`, `pkill` or `killall` was run, no run was stopped early (COMMON.md, point 77), and
  no run stood at a dialog.
- Nothing was started on the user's screen. Nothing was written outside
  `/home/analog/g11u` and `/home/analog/gbs15/R11/U/`. `/home/analog/g11o` was only run and
  read (`git status --short` there: nothing). No older tree was built. Nothing is committed.
- In `/home/analog/gbs15/R11/U/` (about 40 MB, most of it the netlists of the comparison in
  `fx/`): the probes `sc/p1.tcl` to `p6.tcl`, `run.sh`, `fam.sh`, `cmp.sh`, the sheet lists, the
  logs, `sim/` (the small netlists and the outputs of both simulators), `reh/` (the rehearsal's
  scripts, a copy of the settings copy `home0` of item X's rehearsal, the scratch library
  `fx/t`, its records). The throwaway homes are removed.

## Repair pass 1 (10 December, from 01:57; the rulings `/home/analog/gbs15/R11/rulings11_U1.md` on the second reader's report `/home/analog/gbs15/driver/verify11_U.md`)

**Procs and C functions changed in this pass:** `format_part_wrapper` (`src/token.c`: it takes
the instance as its first argument now, and nine lines for ruling R1); the four call lines in
`print_spice_element`, `print_spectre_element`, `print_vhdl_primitive`,
`print_verilog_primitive` (`format_part_wrapper(inst, &format); /* issue 2149 */`). The quiz
proof of `netlist-last-token-before-wrapper-paren` quotes the new head and the new call line
(still four). Six rows more in `tests/headless/test_netlist_last_token_wrapper_2149.tcl`
(LT14 to LT19). Papers: issues 2149, 2150 and 2093 (one line), this receipt. Nothing else.

### R1, built (both shapes; about ten lines in `format_part_wrapper`)

- **A value that ends in a backslash at the last place.** Before the function parts the
  token it reads the attribute of that name on the instance, or else in the symbol's
  template (`get_tok_value(..., 2)`: nothing is handed to Tcl); when that value ends in a
  backslash the token is parted by a BLANK, so the format is the designer's own blank form.
  `xctx->tok_size` is put back as it was. The card's own case is still parted by the escape:
  no blank added (Confirm C2 holds; rows LT1 to LT13 as they were).
- **`@spiceprefix` as the last token** is not parted: one comparison of the name.
- The two lines as the netlist FILE holds them (`sc/p7.tcl`, `logs/p7.txt`, my build; a source
  and two resistors after it, every line of the file between `<` and `>`):
  - the sheet's file holds `value="1\\\\"` on the source, format `tcleval(@name @pinlist @value)`:
    `<**.subckt sc_bslend> <V1 A 0 1> <R1 A B 1k> <R2 B 0 1k> <**.ends> <.end>`
  - the same value with the blank form, for comparison:
    `<**.subckt sb_bslend> <V1 A 0 1> <R1 A B 1k> <R2 B 0 1k> <**.ends> <.end>`
  - `tcleval(@name @pinlist @value @spiceprefix)` with `spiceprefix=X`:
    `<**.subckt sx_spfx> <V1 A 0 1> <R1 A B 1k> <R2 B 0 1k> <**.ends> <.end>`
  - the card's own case:
    `<**.subckt sc_card> <V1 A 0 1> <R1 A B 1k> <R2 B 0 1k> <**.ends> <.end>`
  - the same value without the wrapper (`@name @pinlist @value`, unchanged, for comparison):
    `<**.subckt sp_bslend> <V1 A 0 1\> <R1 A B 1k> <R2 B 0 1k> <**.ends> <.end>`
  - a last value `v[1]` (ruling R2, row LT17): `<**.subckt sc_brk> <* NOT IN THIS NETLIST: V1 on sc_brk.sch. Its line cannot be worked out: Tcl says invalid command name "1"> <?> <R1 A B 1k> <R2 B 0 1k> <**.ends> <.end>`
- Limit, in the issue file: a value that ends in a backslash is seen on the instance and in
  the symbol's template only (by reading: one that comes from the level above is parted by
  the escape, and its backslash takes the line's end as before this pass).

### Rows of this pass, and how each was seen red

`logs/r1_s2149_pass0_nogui.log` (the build of before this pass, kept as a file and run as
`src/xschem_pass0`, removed after): `3 FAILED, 16 passed`. `logs/r1_s2149_before_nogui.log`
(the code before the round): `15 FAILED, 4 passed`.

| row | what it reads (the netlist's file) | the build before this pass | the code before the round |
|---|---|---|---|
| LT14 | a value that ends in a backslash, SPICE: `V1 A 0 1`, the device after it `V2 A 0 2`, the blank form the same, nothing said | red: no line of `V1` at all | red: `V1 A 0` |
| LT15 | the same in Spectre: `V1 ( A 0 ) vsource dc=1`, and the device after it | red: no line of `V1` | red: `V1 ( A 0 ) vsource 'dc='` |
| LT16 | `@spiceprefix` as the last token: `V5 A 0 1`, and the device after it `V6 A 0 6` | red: no line of `V5` | held (`V5 A 0 1`) |
| LT17 | a last value `v[1]`: no line of `V1`, `* NOT IN THIS NETLIST: V1 ` in the file, as the blank form; the device after it has its line | held | red: `V1 A 0`, nothing in the file |
| LT18 | the card's format typed on the INSTANCE of a plain source: `V4 A 0 1` | held | red: `V4 A 0` |
| LT19 | a one-letter name (`@v`, `v=9`): `V5 A 0 9` | held | red: `V5 A 0` |

### The byte compare again, after the C change (ruling R8)

`sc/p3.tcl` on the new build over the same 277 sheets (`fx/p3A_r1`, `fx/p3B_r1`), compared
with the code before the round (`cmp.sh`, `cmpA_r1/`, `cmpB_r1/`): SPICE, Spectre and VHDL
identical (831 files); Verilog differs in the same 7 files and the same 28 lines, every one a
generator's name; `cmpA_r1/diff.txt` and `cmpB_r1/diff.txt` are byte for byte the files of the
first pass (`cmp`). The eighth Verilog netlist the reader names (the copy of the examples' top
under `tests/`) is not in my lists; it is in issue 2150's list now.

### The look cards, run again as typed (ruling R3)

`reh/cards2.sh`, `reh/kx2.sh`, `reh/start2.sh`, `reh/sc/cards2.tcl`, the cards' own terminal
lines in `reh/pre_U1.sh` to `pre_U3.sh`; records `reh/logs/dU1.txt` to `dU3.txt`. One start
each from the root of my copy, `./sky130A/run.sh <sheet> --norecent --netlist_path
~/u11tryN/nl`, HOME a fresh copy of the settings copy, 1366x768 with openbox, the Tip of the
day closed with its Close, the keyboard on the drawing:

- U-1: no box; `grep -n '^V1' ~/u11try1/nl/u1.spice` -> `3:V1 A 0 1`.
- U-2: the `Info window` (one button, `Dismiss`); `3:x1 net1 net2 cmos_inv`,
  `9:.subckt cmos_inv Z A  WN=15u WP=45u LLN=3u LLP=3u`.
- U-3: the `Info window`, `Dismiss`; the six lines `11:tier_tcl_VDD` to `37:res_tcl_0_1`.
- After each: `::no_recent_files` is 1 and no `recent_files` is in the home; the tree's
  `git status --short` count is as before the start; no autosave file in the tree.
- The cards' "before the round" lines for U-1 and U-2 are from the same two cards typed from
  the root of `/home/analog/g11o` (only run and read; `reh/cards2_before.sh`,
  `reh/logs/bU1.txt`, `bU2.txt`): `3:V1 A 0` and `3:x1 net1 net2`.

### Papers of this pass

- Issue 2149: "What it does now" names the two kept names, the format on the instance and the
  one-letter name; Limits: the last value is handed to Tcl (R2), the backslash rule's reach,
  tEDAx, LVS and flat compared by the second reader (R5); Open 1 carries the reader's count.
- Issue 2150: the eighth Verilog netlist (R5). Issue 2093: `Cured since: issue 2150.` (R5).
- This receipt: the top list, "What changed that nobody asked for" (R2), Decisions (O1:
  `leave` recommended, with the count: R7), Gaps, Join and the whole of `## Cards` (the three
  look cards in point 70's form: R3; open card O1: R7; defect card U-D1, `look`: R6).

### Runs of this pass, on the last state

All through `fam.sh` as before (one suite at a time behind the guard), in the order display,
`--logdir`, `--nogui` last: 16 of 16 suites `PASS` on the display arm, 16 of 16 on
`--logdir`, 23 of 23 on `--nogui` (`logs/fam/R1_display.txt`, `R1_logdir.txt`, `R1_nogui.txt`).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_netlist_last_token_wrapper_2149` | 19 | 19 | 19 |
| `test_verilog_generator_name_2150` | 4 | 4 | 4 |
| `test_generator_paren_1604` | 41 | 46 | 46 |
| `test_generator_name_no_tail_2093` | 4 | 4 | 4 |
| `test_netlist_block_definition_said_2091` | 18 | 20 | 20 |
| `test_netlist_value_question_mark_said_2092` | 15 | 17 | 17 |
| `test_netlist_unworked_line_said_1989` | 19 | 26 | 26 |
| `test_netlist_device_line_said_2012` | 14 | 15 | 15 |
| `test_generator_shell_1610` | 18 | 18 | 18 |
| `test_netlist_case_collision` | 40 | 41 | 41 |
| `test_vhdl_component_index_1611` | 18 | 18 | 18 |
| `test_fluid_capture_1817` | ALL PASS | ALL PASS | ALL PASS |
| `test_startup_quiz` | 576 | 661 | 661 |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_no_untitled_litter` | 21 | 21 | 21 |
| `test_auto_specialize_1201` | 85 | not run | not run |
| `test_hash_extra_node_warn_0165` | 15 | not run | not run |
| `test_unused_attr_0970` | 67 | not run | not run |
| `test_empty_value_swallows_token_0183` | 69 | not run | not run |
| `test_issue_stamp` | 102 | not run | not run |
| `test_home_isolation` | 123 | not run | not run |
| `test_registered_banner_1626` | 10 | not run | not run |

`skip:` lines (the launcher's `skips=` figure where it is not 0): `test_no_untitled_litter` 1
on each arm (its row G1: not started by the whole regression); on `--nogui` also `test_generator_paren_1604` 1,
`test_netlist_block_definition_said_2091` 2, `test_netlist_value_question_mark_said_2092` 2,
`test_netlist_unworked_line_said_1989` 2, `test_netlist_device_line_said_2012` 1 and
`test_fluid_capture_1817` 1 (rows that need a display). My two suites print none on any arm.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Not run in this pass: the full regression; the hcases-only fences with a display; the
simulators (no line a simulator reads changed against the first pass but the two shapes of
R1, whose lines are those of the blank form); the user's screen; the reader's own probes.

### Files, waits

`git status --short`: 8 lines before this pass, 9 after (one more: issue 2093's file, one
line). Nothing committed. Closed 02:39 (started 01:57:35); the guard's waits in this pass: 1560 s (a load
of 14 or more; no HOLD). No `kill`, `pkill` or `killall`; no run stopped early; no TaskStop.
Passive waiters stood beside the background runs (`timeout N tail --pid=<the pid of my own shell> -f /dev/null`: they
signal nothing).
`/home/analog/g11o` was only run and read (`git status --short` there: nothing).
