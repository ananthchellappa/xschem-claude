# R10-X: the netlist says what it lacks: a block's definition (issue 2091), a device's attribute written as `?` (issue 2092); a generator symbol's name carries no tail of the sheet's path (issue 2093)

Builder of item X, tenth round, 2026-12-08. Copy `/home/analog/g10x` at `70c93099c`, not
committed. Cards
`block-symbol-with-a-stray-brace-in-its-format-loses-the-blocks-definition` -> `say` (2091),
`device-whose-value-is-a-failing-script-is-written-with-a-question-mark-unsaid` -> `say` (2092),
`generator-symbols-name-in-a-netlist-carries-the-tail-of-an-earlier-string` -> `find` (2093).
All three issue numbers are used. Probes and logs: `/home/analog/gbs15/R10/X/`.
Reading and writing from 19:36 MST; runs from the time of the file `GO` (20:13:56) to 20:49.
One pass, with the repairs of its own work named below; no second reader yet.

**Procs and C functions changed or added (full names):**

- `src/token.c`, added: `netlist_unworked_more` (static), `netlist_unworked_block`,
  `netlist_unworked_value` (static). Changed: `translate` (reads its text from a copy:
  issue 2093), `netlist_unworked_note` (one line: `::netlist_unworked(kind)` is set empty),
  `print_spice_element` and `print_spectre_element` (one call each, after the attribute's
  value is worked out).
- `src/spice_netlist.c`, changed: `spice_block_netlist` (one call where the format reads
  empty). `src/spectre_netlist.c`, changed: `spectre_block_netlist` (the same).
- `src/xschem.h`: one declaration (`netlist_unworked_block`).
- `src/xschem.tcl`, added: `netlist_unworked_more_words`. Changed: `netlist_unworked_comment`,
  `netlist_unworked_read`, `netlist_unworked_words_for` (five lines at its head hand a list
  with one of the new kinds to the new proc; the rest is untouched), `netlist_unworked_note`.
- `src/startup_quiz_bank.tcl`: three questions under a new topic `Netlist names and notes`
  (the topic `Netlist` holds five of six): `netlist-block-definition-left-out`,
  `netlist-attribute-script-fails`, `generator-name-no-tail` (a false statement).
- New suites, each registered in `hcases` AND `dcases` before `test_no_untitled_litter`:
  `tests/headless/test_netlist_block_definition_said_2091.tcl`,
  `tests/headless/test_netlist_value_question_mark_said_2092.tcl`,
  `tests/headless/test_generator_name_no_tail_2093.tcl`.
- Issue files 2091, 2092, 2093 (new); issue 2012's Limits and issue 1989's Open 2 point at
  them (three lines).
- No Tcl variable is newly READ by name in C: `tclpropeval2_err` was read before (row V1 of
  `test_fluid_capture_1817` exempts it); `::netlist_unworked(kind)` is SET by C.

**A repair pass followed** (the second reader's report
`/home/analog/gbs15/driver/verify10_X.md`, the driver's rulings
`/home/analog/gbs15/R10/rulings10_X.md`): the section `## Repair pass` near the end is the last
state, with its own list of procs and functions, the cards X1 to X5 and the join with item Y.
It changed when a block is said (only when a line of the netlist names it), the words for a
flat netlist, the two short forms of the status line (shorter), and two small things. The
sections before it describe the first cut as it was handed back; where they quote a short
form, it is the first cut's.

## What is built

### "Today", measured first (COMMON.md, point 24)

The unrepaired code is `/home/analog/gopw` (built, at the copy's commit). Each new suite's file
was run by that build with its own Tcl (`red.sh before`: `XSCHEM=/home/analog/gopw/src/xschem
tests/headless/gated_xschem.sh [--nogui] --pipe -q --nolog --script <suite>`); what its red rows
print is the measurement. Logs `logs/before_--nogui_<suite>.log`, `logs/before_display_<suite>.log`.

- **Card 1 (the block)**: right as written. Stray closing brace: no `.subckt`, no comment, the
  instance line `x1 A B blk_close m=`, no sentence, the status line empty (rows BD2a, BD2b). Stray
  opening brace: no `.subckt`, issue 1989's comment and sentence for `x1` alone (BD5). A format
  that works out to nothing and a symbol with no format: left out, silent (BD6, green there).
  Spectre the same; Verilog and VHDL hold the `module` / `entity` (BD4).
- **Card 2 (the value)**: right as written: `V1 net1 net2 ?`, no comment, no sentence (NV2a,
  NV2b). Spectre `V1 ( net1 net2 ) vsource dc=?`, Verilog `assign #?`, VHDL
  `net1 <= net2 after ? ns;`, tEDAx nothing, all unsaid (NV8 and its `note:` lines). What the
  simulator does with it (`sim1.sh`, the copy `/home/analog/gbs15/R9/simbin/ngspice`, 2 threads,
  one run, `logs/sim1.out`): `Error on line 2 or its substitute: unknown parameter (?)`,
  `Simulation interrupted due to error!`, exit 1. So no netlist that the simulator takes
  cleanly gains a comment by this card.
- **Card 3 (the generator's name)**: right as written, and the cause is found. In the suite's
  scratch fixture: `*  p1 -  nosuch_tcl(VDD)/tests/headless/.scratch/_gentail2093_<pid>/a/gtop  IS MISSING !!!!`
  (GN2), the SPICE, Spectre and VHDL names with the tail (GN1, GN4), two folders of different
  length giving two netlists (GN3). In the tree's own benches (`pg.tcl`, `pgrun.sh`: the three
  generator benches of `xschem_library/generators` in four formats and `top.sch` of
  `sky130_tests_ase`, the tree reached by `/home/analog/g10x` and by a longer path, a link):
  before, 5 of 13 netlists differ between the two paths (`logs/pgrun.out`), with
  `M1 : mosgen_tcl(pfet_01v8)schem_library/generators/test_mosgen`,
  `R2 : res_tcl(100)x/xschem_library/generators/test_generators`,
  `*  p1 -  tier_tcl(VDD)chem_libs/sky130_tests/test_generators/schematic/test_generators  IS MISSING !!!!`
  (`logs/pg_before_short.log`).

### Issue 2093: the cause and the change

The piece after the name is the tail of the PATH OF THE SHEET being netlisted. The printers
work the name out with `sanitize(translate(inst, get_sym_name(inst, 0, 0, 0)))`. `get_sym_name`
answers a pointer into the one static buffer of `get_trailing_path` (`get_cell`). `translate`
read that text in place; at the token `@lab` its general branch calls
`get_cell(xctx->current_name, 0)` (for `schname_attr`), which fills the same buffer with the
sheet's path. `translate` had already read the character after the token, so the `)` is kept,
and it reads on from that place in the buffer: where the name's end was now stands the middle
of the path, down to its end without the extension. Hence the tree's path length decides how
much shows. `sanitize` then sees no generator's name, so the parentheses stay too.

The change: `translate` copies its text when it starts and reads the copy (three lines and a
free). Nothing a token branch calls can change what is still to be read, whatever the token.
Measured after (`logs/pg_after_short.log`, `logs/pgrun.out`): `M1 : mosgen_tcl_pfet_01v8`,
`R2 : res_tcl_100`, `*  p1 -  tier_tcl_VDD  IS MISSING !!!!`; 1 of 13 netlists still differs
between the two paths, by one line that holds the name of the run's throwaway home
(`pre_osdi /tmp/xschem-test-home.<pid>...`), not by a path's length.

Not sized by the card; it took reading `translate`, `get_sym_name` and `get_trailing_path`
once the reader's two examples were laid beside the sheet's path (the 30 minutes of measuring
were not needed: the offset in the two examples gave the buffer away).

### Issue 2091: the cause and the change

`spice_block_netlist` and `spectre_block_netlist` return before they write anything when
`get_tok_value(sym.prop_ptr, "format", 0)` is empty. That reading hands a `tcleval(` text to
`tcl_hook2`; a brace without its partner stops the hand-over, the answer is empty, and
`tcl_hook2` keeps the text it could not hand on (issue 1972's note). The two now call
`netlist_unworked_block` at that return. It acts only when that note is the very text of the
symbol's `format` (so a format that works out to nothing on purpose, and a symbol with no
format, stay silent): one comment line where the definition would stand
(`netlist_unworked_comment`, kind `block`), and, while a netlist is written, a note for the
netlist's one sentence (`netlist_unworked_note`), as for a device. The reader of a netlist's
file (`netlist_unworked_read`) gives such a comment an entry with a sixth element `block`,
and `netlist_unworked_words_for` hands a list with such an entry to
`netlist_unworked_more_words`, which has the five forms. So every door of issue 1989 says it
without a change of its own.

### Issue 2092: the cause and the change

In `print_spice_element` and `print_spectre_element` an attribute of the line is worked out
by `translate3` -> `get_tok_value` -> `tcl_hook2`; `tclpropeval2` answers `?` and a line end
for a script that fails and leaves Tcl's words in `::tclpropeval2_err`. Right after the
attribute's value is there, the two printers now look whether it is exactly that answer (two
characters compared) and call `netlist_unworked_value`: for a DEVICE
(`netlist_unworked_device`, issue 2012's rule) with Tcl's words on record it writes the
comment before the device's line (the line itself is assembled later and written as before),
notes the device for the one sentence (kind `value`), and takes the words (unsets the
variable) so that they are never read for another value. The reader, the words and the doors:
as for the block.

### The sentences (as the product prints them; the suites hold them word for word)

- 2091: `* NOT IN THIS NETLIST: the definition of block blk_close, symbol t/blk_close. The format of the symbol cannot be worked out: a brace in it has no partner`
  / `The netlist of top_close.sch lacks the definition of block blk_close: the format of its symbol, t/blk_close, cannot be worked out, a brace in it has no partner. Look for a stray { or } in the format attribute of that symbol (go down into the symbol from the block, correct it, save it and come back up), then netlist again. A comment in the netlist marks the place; the simulator does not get the definition of the block.`
  / `The netlist lacks the definition of block blk_close: stray { or } in its symbol's format (see the Command window)`
- 2092: `* NOT IN THIS NETLIST: the attribute value of V1 on bad.sch. A question mark is written for it because its script failed: Tcl says invalid command name "nv_no_such_command"`
  / `The netlist of bad.sch lacks the attribute value of V1 on bad.sch: it cannot be worked out (its script failed) and ? is written in its place. Tcl says: invalid command name "nv_no_such_command". Correct the attribute (select V1 on bad.sch and press q; a read-only sheet needs Edit > Make Editable first and File > Save after) or set the variable its script names, then netlist again. A comment in the netlist marks the place; the simulator gets the device with ? for that attribute.`
  / `The netlist lacks the attribute value of V1: its script failed, ? is written (see the Command window)`
- Several kinds in one netlist: the first kind there is in full (a device whose line is
  missing, then a block, then an attribute), the others in a few words:
  `... Also: the netlist lacks the definition of block blk_open (a stray { or } in the format of its symbol t/blk_open); a comment in the netlist marks each.`
  The first cut said every kind in full; with the stray opening brace that was two whole
  sentences over the ASE-L status bar, so it was cut before the rehearsal at 1366x768.
- The comment says `question mark`, not `?`: `src/spice.awk` treats `?` followed by a digit
  as a multiplicity mark, and Tcl's words may follow.

### Rows, and how each was seen red

Red = the suite's FINAL file run by the unrepaired build and its Tcl, both arms
(`logs/red_final.out`, a summary of `logs/before_*`, where the got-values are).

`test_netlist_block_definition_said_2091` (13 checks without a display, 14 with): red there
BD2a BD2b BD2c BD3 BD4 BD5 BD7 BD8 BD9 BD10 BD10b BD11; green there (held rows) BD1, BD6.

| row | what it reads |
|---|---|
| BD1 | held: a right block: one definition in SPICE, Spectre, Verilog, VHDL; no comment, no sentence |
| BD2a/b/c | stray closing brace: no `.subckt`, the comment, the instance line as it was; ONE sentence, the status line's short form; the Command window once, in the error colour (display) |
| BD3 | the netlist's file says it in the five forms |
| BD4 | Spectre: its own comment form and one sentence; Verilog, VHDL: the definition as before; tEDAx nothing |
| BD5 | stray opening brace: two comments, ONE sentence (the device in full, the block in a few words), the status line names the device |
| BD6 | held: a format that works out to nothing, a symbol with no format, a block left out on purpose (`default_schematic=ignore`): left out, silent |
| BD7 | two such blocks: ONE sentence with the count and each symbol |
| BD8 | a block inside a block: the outer one defined, the inner one named with its symbol's path |
| BD9 | a tool's own netlist (`-keep_symbols`): the comment, no sentence |
| BD10 | the cure (the symbol's file corrected, the sheet loaded again): definition back, nothing said, the short form off the status line |
| BD10b | the cure by the way the sentence words (down into the symbol, the file corrected there, back up), ONE netlist: definition and instance line right |
| BD11 | `split_files`: the sentence is still said |

`test_netlist_value_question_mark_said_2092` (14 and 15): red there NV2a NV2b NV2c NV3a NV3b
NV3c NV5a NV5b NV5c NV6 NV7 NV8; green there NV1, NV4, NV9.

| row | what it reads |
|---|---|
| NV1 | held: scripts that work: the value in the line, no comment, no `?`, no sentence, five formats |
| NV2a/b/c | the comment with Tcl's words, then the device's line with `?` as before; ONE sentence; the short form; the Command window once (display) |
| NV3a | the file says it in the five forms |
| NV3b/c | both cures followed (the attribute made right; the variable set): the value in the line, nothing said, the short form off the status line |
| NV4 | held: a block of netlist commands and a thing with no pins: `?`, unsaid; a value typed as `?`: unsaid |
| NV5a | five: five comments, ONE sentence with the count and `and 2 others`, the counted short form |
| NV5b | an attribute the line reads twice: said once |
| NV5c | a missing device (2012) and three attributes on one sheet: ONE sentence, the device in full, the attributes in a few words; the file's Results form the same |
| NV6 | a device in a block: named with the block's sheet |
| NV7 | a tool's own netlist: the comment, no sentence |
| NV8 | Spectre: its comment form before the line, one sentence; Verilog, VHDL, tEDAx: as before |
| NV9 | held: issue 2012's comment in an older netlist reads as it did; a user's own comment with the new words is no device |

`test_generator_name_no_tail_2093` (4 and 4): all four red there.

| row | what it reads |
|---|---|
| GN1 | SPICE: `R1 ... gen_tcl_VDD` and nothing after; a typed argument and an ordinary device as they were |
| GN2 | a generator that is not there: `*  p1 -  nosuch_tcl_VDD  IS MISSING !!!!` |
| GN3 | the same sheet in two folders of different path length: the same netlist but for the lines that name the folder |
| GN4 | Spectre and VHDL name it worked out |

### The user's form (their start line, a copy of their settings, the Tip of the day on, the simulator copy at 2 threads)

`reh/kx.sh` (no tree is copied: the scratch workarea inside the throwaway HOME holds the three
small start files, links to the libraries and models, and a `library.defs` with one more
library `t` of five small cells, `reh/mkfx.tcl`); probe `reh/sc/tx.tcl`; records `reh/logs/*.txt`.

- **2091, 1920x1080** (`a.txt`): the netlist key: the status line
  `The netlist lacks the definition of block blk_close: stray { or } in its symbol's format (see the Command window)`,
  the sentence in the Command window, the netlist 434 bytes with the comment (continued on a
  `*+` line), `x1 A B blk_close m=`, no `.subckt`. Tools > `Launch ASE-L`: the whole sentence
  over the status bar (371 characters, 3 text lines, in view, the window's lower edge at 1015
  of 1080). Simulation > `Netlist and Run`: `Status: Error` on red, the line up all the while,
  the Simulation Log's last lines hold the sentence under `--- ASE-L about this run ---`.
- **2091, 1366x768** (`a2.txt`, `a3.txt`, `a4.txt`): the same lines; the line over the bar in
  view (lower edge 667 of 768). **The cure, as a save of the symbol from another tab does it**
  (the symbol's file written without the stray brace), then `Netlist and Run`: the definition
  is in the netlist (`.subckt blk_close A B`), the line over the bar is down, the status line
  holds no short form; but the instance line is still `x1 A B blk_close m=` (worked out from
  the copy of the symbol the sheet holds) and the run ends `Status: Error`
  (`Mismatch: 1 formal but 0 actual params`). `Netlist and Run` once more (`a4.txt`, G5):
  `x1 A B blk_close`, `Status: Ready` on green, `v(b) = 5.000000e-01`. So the sentence words
  the way that works at once (down into the symbol and back up: the sheet reads its symbols
  again on the way up; row BD10b), and the one-netlist lag after a save elsewhere is finding F2.
- **2091 with 1989, 1366x768** (`c.txt`, the stray opening brace): ONE sentence, 560
  characters, 5 text lines over the bar, in view (lower edge 707 of 768); the run ends
  `Status: Ready` on green without the block, the line standing.
- **2092, 1366x768** (`b.txt`, a source whose value reads a variable that is not set): the
  netlist key: the status line
  `The netlist lacks the attribute value of V1: its script failed, ? is written (see the Command window)`,
  the sentence in the Command window, the netlist `V1 A 0 ?` with the comment before it. ASE-L:
  505 characters, 5 text lines, in view (lower edge 707 of 768). `Netlist and Run`:
  `Status: Error` on red (the log: `unknown parameter (?)`), the sentence in the Simulation
  Log; after the run the Simulation Log window covers the line (as it covers that place after
  every run at this size). **The cure followed** (the variable set, `Netlist and Run`):
  `Status: Ready` on green, `v(a) = 1.000000e+00`, `V1 A 0 1`, no comment, the line down.
- The first rehearsal start said nothing for 300 s: a helper library was not copied
  (`reh/logs/xschem_a.out` of that start was overwritten by the next); no product fault.

### Byte for byte, and the time of a netlist

`p1run.sh` (`logs/p1run.out`): the SPICE netlists of every bench of
`sky130A/xschem_libs/sky130_tests_ase`, `sky130_tests`, `sky130_fd_pr` and
`xschem_libs_newsym/examples` and `analyses`, by `/home/analog/gopw/src/xschem` and by this
copy's build, in a session that has not read the PDK's settings: both
`sheets=184 errors=0 netlist-sentences=0`. Lines that read `?`: 44 and 44; lines that hold a
`?`: 57 and 57; comments of this kind: 0 and 0. Six files differ; with the name of the
binary's own tree and of the throwaway home masked, 3 of 184 differ, in `IS MISSING` lines
only (the generator's name, issue 2093: `top.spice` of `sky130_tests` and of
`sky130_tests_ase`, `test_generators.spice`). So no SPICE netlist of the tree's benches gains
a comment or a sentence; the sweep was SPICE only (the second reader compared six sheets in
the five formats: no new comment and no sentence either).

The netlist of the bandgap bench (`p2time.tcl`, 30 netlists after 3 to warm up, three times
per build, the builds taking turns): before, medians 100.3, 110.3 and 106.5 ms (fastest 91.1,
96.1, 93.3); after, 115.0, 110.7 and 102.7 ms (fastest 102.6, 89.6, 93.0). The runs of one
build differ by more than the builds do; no slowdown is measured.

### What changed that nobody asked for (against the unrepaired code)

1. `translate` copies every text it is given (all its callers, drawing too). Its answers are
   the same but where the buffer was overwritten.
2. Netlists that name such a generator symbol change once: 3 of the 184 bench netlists of the
   SPICE sweep, in comment lines; and, in real lines (a generator's name), the VHDL netlists
   of three sky130 sheets: `top` of `sky130_tests`, `top` of `sky130_tests_ase` and
   `test_generators` (the second reader's comparison; the VHDL netlists of
   `xschem_library/generators` came out right before too in the reader's run: the fault
   depended on what the buffer held).
3. `::tclpropeval2_err` is unset once an attribute's note is made. Its one other reader
   (`netlist_unworked_hook`) unsets it itself before each line.
4. A short form of the two new kinds starts `The netlist lacks ` too, so issue 2011's rule
   takes it down at a clean netlist of that window (rows BD10, NV3b).
5. The Campaign form's note, the Campaign Results line and the export's last line gain the
   new kinds through `netlist_unworked_file_why` (their words: rows BD3, NV3a); those three
   doors were not driven (below).

### States beside the item that were tried

No display (the `--nogui` arm of the three suites); a block inside a block (BD8); every block
in a file of its own (BD11); a tool's own netlist (BD9, NV7); a device in a block (NV6); an
older netlist file (NV9); a session window opening on a netlist that lacks a thing (the line
is up at once, `a.txt` G2); 1920x1080 and 1366x768. Not tried: `Run` of an earlier netlist,
`Re-run Point`, a campaign under way, Export for Optimizer and the Campaign form at 1366x768
with one of the new kinds (they ask the same file through the same proc; the new campaign
line is shorter than issue 2012's, which was measured in view there); a second session
window; the session window minimized; a read-only sheet; the netlist of the current level
(it writes no definitions; an attribute there goes the same road as in a whole netlist, not
driven).

## Decisions that are the user's

1. **2091: the block is named by its cell and its symbol's path in the library** (`t/blk_close`),
   once, however deep it is placed; the brief's "named with its path" is read so. The other
   way: the path of instances of a place that uses it (not known where the definition is
   written).
2. **2091: the cure is worded as a way, without keys** (`go down into the symbol from the
   block, correct it, save it and come back up`), because that way is right at the next
   netlist and the keys differ between the key profiles. The other way: name the attribute
   alone (the first cut; a save from another tab then needs two netlists, finding F2).
3. **2091, 2092: the three one-line forms say `every point is run with it as it is`**, not
   `runs without it`: with a stray closing brace or a `?` the simulator stops.
4. **2092: the words `The netlist lacks the attribute ... of V1`**: the device is in the
   netlist, its attribute's value is not. So the short form starts as the other kinds' and
   one rule takes it down.
5. **2092: SPICE and Spectre only, and devices only** (issue 2012's meaning). Verilog and VHDL
   keep the bare `?`.
6. **Several kinds in one netlist: the first in full, the others in a few words** (`Also: ...`),
   to keep the line over the ASE-L status bar at five text lines at 1366x768.
7. **2093: `translate` copies every text** (one small allocation per call). The other way: a
   copy at each of the printers' call sites.

## Gaps I know of

- The doors listed as not tried.
- The symbol's own attribute form and its save were not driven for the cure: BD10b writes the
  symbol's file while down in the symbol. (A first draft of that row used
  `xschem set schsymbolprop`, `xschem set modified 1`, `xschem save`: the save answered 1 and
  the file kept its old attributes; seen once, not looked into, maybe the row's own misuse.)
- An attribute whose script fails on a device whose LINE is a script that fails too is said
  twice over (the device as missing, the attribute as `?`); a Limits line in issue 2092.
- The rehearsals ran once each; `Netlist and Run` is the one run door driven.
- `test_netlist_case_collision` is not registered (as before); run by hand in the chain below.

## Findings

### F1 LOW (older, beside the item): Verilog names such a generator symbol without working the token out

`mosgen_tcl_@model\` and `res_tcl_@value\` in the Verilog netlists of
`xschem_library/generators/test_mosgen.sch` and `test_generators.sch`, before and after
(`logs/pg_before_short.log`, `logs/pg_after_short.log`): `print_verilog_element` takes
`get_sym_name` without `translate`. Not this card's cause (no other string's tail); not cured.

### F2 LOW (older, met on the cure's way): a symbol saved from another tab is used by the sheet's netlist one netlist late

`reh/logs/a4.txt`: the symbol's file corrected on disk, `Netlist and Run`: the block's
definition comes from the saved symbol, the instance line from the sheet's own copy; the run
after it is right. So for any change of a symbol made in another tab or another xschem. The
sentence of issue 2091 words the way that has no such lag; not cured.

### F3 LOW (older, the look's fixture; for the card `instance-line-without-the-blocks-name-...`): a token right before `)` or `}` takes that character into its name

`x1 A B blk_close m=` for the format `tcleval(@name @pinlist @symname m=@m\})` with `m=1` on
the instance, on the unrepaired code too (the look's table; `reh/logs/a.txt`). By reading
`print_spice_element` (not measured): a token ends only at a space, at `@` or `%`, or at an
escaped character, so `@m}` (and the look's `@symname)`) is read as an attribute named
`m})` (`symname)`), which is not there, and comes out empty. Not touched; it is the other
card's.

## What the driver must decide

Nothing blocks. The seven decisions above; 1 (how a block inside a block is named), 2 (the
cure worded as a way, with F2 behind it) and 5 (Verilog and VHDL stay silent) are the ones a
designer would notice. Join with Y: `netlist_unworked_words_for` gained five lines at its
head and `netlist_unworked_note` (Tcl) six at its head; `netlist_unworked_comment` and
`netlist_unworked_read` each gained one block of their own; the names are kept.

## A repair of my own first cut (found on reading it as a second reader would)

A block symbol marked `default_schematic=ignore` whose format has the stray brace was SAID,
though it is left out on purpose. `netlist_unworked_block` now returns for it (one line), and
row BD6 holds it: seen red on the build before that line
(`logs/red_BD6_before_ignore_repair.log`), green on the unrepaired code (nothing is said
there) and after. The netlist comparison and the timing above were made on the build before
this line; it runs only for a block whose format Tcl could not take.

## Runs on the last state

Each suite alone through `tests/headless/run_suites.sh` with `env -u DISPLAY
AUDIT_DISPLAY=private`, at `nice -n 15 ionice -c 3`, one at a time, the load read before each
start (`fam.sh`, `gate.sh`, `chain2.sh`); once per arm before the repair above (all `PASS`,
`logs/pass1/`) and once more after it, which is what follows. No suite timed out; none was
rerun. Waited for the load: 3 minutes in all (`waited.txt`).

**Without a display (`--nogui`), 18 of 18 `PASS`** (`logs/fn.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (13 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (14 checks)
- `test_generator_name_no_tail_2093` PASS: ALL PASS (4 checks)
- `test_netlist_device_line_said_2012` PASS: ALL PASS (14 checks)
- `test_netlist_unworked_line_said_1989` PASS: ALL PASS (19 checks)
- `test_netlist_lacks_said_at_run_end_2011` PASS: ALL PASS (4 checks)
- `test_ase_run_says_no_netlist_1984` PASS: ALL PASS (2 checks)
- `test_generator_paren_1604` PASS: ALL PASS (41 checks)
- `test_generator_shell_1610` PASS: ALL PASS (18 checks)
- `test_netlist_case_collision` PASS: ALL PASS (40 checks)
- `test_fluid_capture_1817` PASS: ALL PASS
- `test_issue_stamp` PASS: ALL PASS (102 checks)
- `test_home_isolation` PASS: ALL PASS (123 checks)
- `test_startup_quiz` PASS: ALL PASS (504 checks)
- `test_ase_saved_results_1705` PASS: ALL PASS (79 checks)
- `test_registered_banner_1626` PASS: ALL PASS (10 checks)
- `test_ase_simchoice_1395` PASS: ALL PASS (31 checks)
- `test_no_untitled_litter` PASS: ALL PASS (21 checks)

**With a display, 15 of 15 `PASS`** (`logs/fd.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (14 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (15 checks)
- `test_generator_name_no_tail_2093` PASS: ALL PASS (4 checks)
- `test_netlist_device_line_said_2012` PASS: ALL PASS (15 checks)
- `test_netlist_unworked_line_said_1989` PASS: ALL PASS (26 checks)
- `test_netlist_lacks_said_at_run_end_2011` PASS: ALL PASS (15 checks)
- `test_ase_run_says_no_netlist_1984` PASS: ALL PASS (18 checks)
- `test_generator_paren_1604` PASS: ALL PASS (46 checks)
- `test_generator_shell_1610` PASS: ALL PASS (18 checks)
- `test_netlist_case_collision` PASS: ALL PASS (41 checks)
- `test_fluid_capture_1817` PASS: ALL PASS
- `test_startup_quiz` PASS: ALL PASS (589 checks)
- `test_issue_stamp` PASS: ALL PASS (102 checks)
- `test_home_isolation` PASS: ALL PASS (123 checks)
- `test_no_untitled_litter` PASS: ALL PASS (21 checks)

**With the action log on (`--logdir`), 2 of 2 `PASS`** (`logs/fl.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (14 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (15 checks)

`test_netlist_case_collision` is not registered in `tests/run_regression.tcl` (as before); it
is among the runs above, by hand. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10x`:
both lists end at `test_no_untitled_litter`, no entry twice; the quiz bank complete, no id
twice. Not run: the full regression (the driver's); no suite beyond the brief's family and
the fences (COMMON.md, point 57).

## Files changed (`git status --short`)

```
 M doc/claude/issues/1989-a-device-whose-netlist-line-cannot-be-worked-out-is-said-in-the-netlist-and-at-it.md
 M doc/claude/issues/2012-a-devices-netlist-line-that-comes-out-as-a-question-mark-is-said.md
 M src/spectre_netlist.c
 M src/spice_netlist.c
 M src/startup_quiz_bank.tcl
 M src/token.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2091-a-block-whose-definition-is-left-out-of-the-netlist-for-a-stray-brace-in-its-symbols-format-is-said.md
?? doc/claude/issues/2092-a-device-written-with-a-question-mark-for-an-attribute-whose-script-failed-is-said.md
?? doc/claude/issues/2093-a-generator-symbols-name-in-a-netlist-carried-the-tail-of-the-sheets-path.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R10-X-fix.md
?? tests/headless/test_generator_name_no_tail_2093.tcl
?? tests/headless/test_netlist_block_definition_said_2091.tcl
?? tests/headless/test_netlist_value_question_mark_said_2092.tcl
```

## Repair pass

2026-12-08, from 21:18 MST, on the rulings `/home/analog/gbs15/R10/rulings10_X.md` and the
second reader's report `/home/analog/gbs15/driver/verify10_X.md` (its probes in
`/home/analog/gbs15/R10/Xv/`). Each finding was seen first, by its row on the first cut's
build and Tcl (`logs/p2/red_firstcut_*.log`): BD12, BD13, BD14, NV10, NV11 red there, and
the rows whose words change (BD2b, BD3, BD7, BD10, BD10b, NV2b, NV3a, NV3b, NV5a, NV5c).

**Procs and C functions changed or added in this pass (full names):**

- `src/token.c`, added: `netlist_unworked_uses` (static), `netlist_unworked_named` (static),
  the statics `netlist_used` and `netlist_wait` (since the last pass both are lists of cell
  names; this pass kept `netlist_used` by the symbol's number, which was the fault the
  closing read found: the section `## Last pass`). Changed:
  `netlist_unworked_block` (says the block only when a line names it; otherwise it waits),
  `netlist_unworked_more` (one line: the kind is emptied after use), `netlist_unworked_begin`
  and `netlist_unworked_end` (the two records are let go), `print_spice_element` and
  `print_spectre_element` (one call each, after the no-format return).
- `src/xschem.tcl`, changed: `netlist_unworked_begin` (one line: clears
  `::netlist_unworked(kind)`), `netlist_unworked_more_words` (the two short forms, the clause
  about the comment for a flat netlist, the full stop before `Also:`).
- Suites: `test_netlist_block_definition_said_2091` (new BD12, BD12b, BD13, BD14; the short
  forms in BD2b, BD3, BD7, BD10, BD10b), `test_netlist_value_question_mark_said_2092` (new
  NV10, NV11; NV5c also reads the Campaign form; the short forms in NV2b, NV3a, NV3b, NV5a).
- Issue files 2091, 2092, 2093 (Limits and the quoted short forms).
- No Tcl variable is newly READ by name in C.

**R1 (the reader's F1): a block is said only when a line of the netlist names it.** Was it
known where the note is made? Not as it stood; now it is, in a few lines.
`print_spice_element` and `print_spectre_element` mark the block of every instance that
gets a line (`netlist_unworked_uses`, from `netlist_unworked_begin` to
`netlist_unworked_end`; an instance that is switched off never reaches the printers). (As
this pass built it the mark was one byte per symbol NUMBER, which is wrong after an edit of
the sheet; the last pass keeps the mark by the cell's name: `## Last pass`.)
`netlist_unworked_block` says the block when an instance of its cell has been printed by then
(`netlist_unworked_named`). When none has, the block's name waits (`netlist_wait`), and the
first line that names it later says it, with the comment before that line: without that, a
block switched off on the top and live inside a block placed AFTER it on the top was silent
though a line named it (measured on the build before the waiting list,
`logs/p2/red_BD12b_before_wait.log`: `1 0 0 0`, a line, no definition, no comment, no
sentence), which is the card's own failure in one arrangement. A live instance whose own
line cannot be worked out (the stray opening brace: issue 1989's comment stands in its
place) counts as a line that names the block, so row BD5 is as it was. Rows BD12 (the
reader's road: switched off for SPICE and Spectre: no line, no comment, nothing said, the
file answers nothing, the status line empty; switched on: said as before) and BD12b (both
orders of placing).

**R2 (F3): a flat netlist.** The smaller of the two: the sentence without the clause. With
`flat_netlist` on, `netlist_unworked_more_words` leaves out `A comment in the netlist marks
the place;` (and the like for several blocks and for a block in the `Also:` part); one
Limits line in issue 2091 says that the doors that run a flat netlist do not repeat it. The
flattener (`src/flatten.awk`) is not touched. Row BD13.

**R3 (F4): the two short forms fit.** `The netlist lacks block blk_close: stray { or } in its format (see the Command window)`,
`The netlist lacks 2 blocks: stray { or } in the format of each (see the Command window)`,
`The netlist lacks attribute value of V1: its script failed (see the Command window)`,
`The netlist lacks 5 attributes: their scripts failed (see the Command window)`. Each starts
`The netlist lacks ` and ends with the pointer. Measured on the display arm in a window made
1110 pixels wide (what opens at 1366x768), in the label's own font: the label has 673 pixels
for text; with a name of twelve letters the four need 625, 618, 643 and 535 (the first
cut's: 807, 762, 753, 681). Rows BD14 and NV10 (`note:` lines print the figures). The status
bar itself is not touched.

**R4 (F5).** The Tcl proc `netlist_unworked_begin` clears `::netlist_unworked(kind)`, and
`netlist_unworked_more` (C) empties it once the comment and the note are made, so it is
never left behind, also for a caller between two netlists. Row NV11.

**R5 (F6).** The receipt's two statements are corrected above (the VHDL netlists that change
are the three sky130 sheets', in real lines; the sweep of 184 sheets was SPICE only). Issue
2093's Limits name the one place that holds the pointer. The one-line forms join with a full
stop (`... writes the netlist anew. Also: ...`; row NV5c reads the Campaign form). Issue
2091's Limits gained the four lines (the natural correction that leaves the instance line
cut; one comment per device; a pin's label; a count without names after `Also:`), and the
lines for R1 and R2; issue 2092's Limits repeat the two that are about attributes.

**Rows of this pass, and how each was seen red.**

| row | what it reads | red on |
|---|---|---|
| BD12 | the block's one instance switched off: no line, no comment, nothing said, the file answers nothing, SPICE and Spectre; switched on: said | the first cut (`logs/p2/red_firstcut_*`); the code before the round |
| BD12b | switched off on the top, live inside another block, both orders of placing: ONE comment, ONE sentence | the build before the waiting list (the second order); the first cut says both, with the comment at the definition's place |
| BD13 | a flat netlist: no comment in the file, ONE sentence without the clause, the file answers nothing | the first cut; the code before |
| BD14 (display) | the block's short forms with a twelve-letter name fit a window 1110 pixels wide | the first cut (807 and 762 of 673 pixels); green on the code before, whose proc knows no such entry |
| NV10 (display) | the attribute's short forms the same | the first cut (753 and 681); green on the code before |
| NV11 | no kind is left behind after an attribute's note; the begin clears one a caller left | the first cut; the code before |
| NV5c | also the Campaign form: a full stop before `Also:` | the first cut |

The final files on the code before the round (`logs/p2/red_gopw.out`): 2091: 14 of 16 rows
red without a display, 15 of 18 with one (green there: BD1, BD6, BD14); 2092: 12 of 15 and 13
of 17 (green there: NV1, NV4, NV9, NV10).

**The time of a netlist** (the printers gained one call per instance): the bandgap bench,
30 netlists after 3, the builds taking turns (`logs/p2/ptime.out`): before, medians 93.7 and
103.5 ms; after, 101.0 and 90.0 ms. No slowdown is measured. No sweep was run in this pass.

**Evidence for the card of my F3** (`instance-line-without-the-blocks-name-when-the-format-closes-right-after-symname`), the reader's F2 road:
- the brace deleted from `tcleval(@name @pinlist @symname w=@w\})` leaves `... w=@w)`: the
  definition is back (`.subckt inv_c A B w=1`), the instance line is `x1 A B inv_c w=`,
  nothing is said, stock ngspice stops (`Syntax error: letter [$]`); a second netlist is the
  same (`Xv/logs/p1_after.log`, `Xv/nl/after/cure_one.spice`, `Xv/logs/sim_cure_one.out`);
- with a blank before the parenthesis (`w=@w )`) the line is `x1 A B inv_c w=1`
  (`Xv/p4.tcl` part a); by reading `print_spice_element`, a token ends only at a space, at
  `@` or `%`, or at an escaped character, so `@w)` is looked up as an attribute named `w)`.

**A decision of this pass that is the user's.** For R1 a LIVE instance counts as a line that
names the block also when its own line cannot be worked out (the stray opening brace, where
issue 1989's comment stands in its place): the block's definition is then still said in the
`Also:` part, as the first cut did and as the card's chosen option reads. The other way: say
the block only when the instance line itself is in the netlist (then the opening brace gives
issue 1989's sentence alone).

**Gaps of this pass.** The rule of R1 was driven in SPICE and Spectre netlists of the whole
hierarchy; with every block in a file of its own (`split_files`) a block that waits is said
by the line that names it, with its comment in that sheet's file: not driven (the last pass
drove `split_files` after a delete: row BD15b). A Verilog or
VHDL netlist with every block in a file of its own that holds a SPICE block with the stray
brace is no longer said at all (those formats' instance printers mark nothing): not driven. The flat row
is SPICE (the only format the flattener runs for); with `flat_netlist` on a Spectre netlist's
sentence also leaves the clause out, though its comment is in the file. The cards' steps were
run once each, at 1366x768.

## Cards

(Rewritten in the last pass: a netlist folder of the card's own, a second terminal named, the
lines a `grep` prints listed whole.) Each was run again as its steps are written, one start
per card, at 1366x768, with a copy of the user's settings and their key set, on the last
build (`reh/cards.sh`, `reh/sc/cards.tcl`, which runs each card's terminal lines through `sh`
in the scratch folder; records `reh/logs/cX1.txt` to `cX5.txt`). The scratch folder of step
1 is made by `reh/mkroot.sh` (the three small start files of `sky130A`, links to its
libraries and models, one more library `t` of small cells, an empty folder `nl`; nothing of
the tree is copied or touched). The start line names `nl` as the netlist folder
(`--netlist_path`), so no card writes into `~/.xschem/simulations` (seen: that folder of the
run's home stayed empty in all five runs). Each card takes a scratch folder of its own.

**Confirm X1: issue 2091 names a block inside a block by its cell and its symbol's library path, not by a path of instances.**
1. In a terminal, from the root of the tree, on one line:
   `sh /home/analog/gbs15/R10/X/reh/mkroot.sh ~/x10try1 && cd ~/x10try1`. Start, on one line:
   `./sky130A/run.sh sky130A/xschem_libs/t/top_in/schematic/top_in.sch --netlist_path ~/x10try1/nl`,
   and close the Tip of the day if it comes. The sheet holds the block `outer`; `outer` holds
   the block `blk_close`, whose symbol's format has a stray closing brace.
2. Pointer on the schematic, key `n`. The status line reads
   `The netlist lacks block blk_close: stray { or } in its format (see the Command window)`,
   and the Command window holds
   `The netlist of top_in.sch lacks the definition of block blk_close: the format of its symbol, t/blk_close, cannot be worked out, a brace in it has no partner. Look for a stray { or } in the format attribute of that symbol (go down into the symbol from the block, correct it, save it and come back up), then netlist again. A comment in the netlist marks the place; the simulator does not get the definition of the block.`
3. In a second terminal: `cd ~/x10try1`, then
   `grep -n 'NOT IN THIS\|subckt\|^x' nl/top_in.spice`. It prints five lines:
   `2:**.subckt top_in`, `4:x1 A B outer`, `11:.subckt outer A B`, `14:x2 A B blk_close m=`,
   `17:* NOT IN THIS NETLIST: the definition of block blk_close, symbol t/blk_close. The format of the symbol cannot be worked out: a`
   (the comment goes on in the next line of the file, `*+ brace in it has no partner`).
To confirm: the block is named by its cell (`blk_close`) and by its symbol's library and cell
(`t/blk_close`), once; the sentence does not say that it sits in `outer` (`x1.x2`). The other
way: the path of instances of a place that uses it.

**Confirm X2: issue 2092 is said in SPICE and Spectre, for devices only; Verilog and VHDL keep the bare `?` and say nothing.**
1. In a terminal, from the root of the tree:
   `sh /home/analog/gbs15/R10/X/reh/mkroot.sh ~/x10try2 && cd ~/x10try2`. Start:
   `./sky130A/run.sh sky130A/xschem_libs/t/top_vdev/schematic/top_vdev.sch --netlist_path ~/x10try2/nl`.
   The value of `V1` is a script that reads a variable that is not set.
2. Key `n`: the status line reads
   `The netlist lacks attribute value of V1: its script failed (see the Command window)`; the
   Command window holds
   `The netlist of top_vdev.sch lacks the attribute value of V1 on top_vdev.sch: it cannot be worked out (its script failed) and ? is written in its place. Tcl says: cannot read "::R10X_SUPPLY_NOT_SET": no such variable. ...`.
   In a second terminal: `cd ~/x10try2`, then `grep -n 'NOT IN\|^V' nl/top_vdev.spice`. Three
   lines:
   `3:* NOT IN THIS NETLIST: the attribute value of V1 on top_vdev.sch. A question mark is written for it because its script failed: Tcl`,
   `5:V1 A B ?`, `7:V2 B C 4`.
3. Options > `Netlist format / Symbol mode` > `Verilog netlist`, key `n`: nothing new in the
   Command window, the status line shows the pointer's place. In the second terminal:
   `grep -n '?' nl/top_vdev.v`: one line, `10:assign #?`.
4. Options > `Netlist format / Symbol mode` > `VHDL netlist`, key `n`: nothing said.
   `grep -n '?' nl/top_vdev.vhdl`: one line, `12:A <= B after ? ns;`.
To confirm: only the two simulator formats say it. The other way: Verilog too (a comment
before a primitive's line is safe there); in VHDL a comment before the line would take the
line into the comment.

**Confirm X3: the cure of issue 2093 changes VHDL netlists in real lines (a generator's name is now the right one).**
1. In a terminal, from the root of the tree:
   `sh /home/analog/gbs15/R10/X/reh/mkroot.sh ~/x10try3 && cd ~/x10try3`. Start:
   `./sky130A/run.sh sky130A/xschem_libs/sky130_tests/test_generators/schematic/test_generators.sch --netlist_path ~/x10try3/nl`.
2. Options > `Netlist format / Symbol mode` > `VHDL netlist`, key `n`. A window with the
   netlister's remarks about the sheet came up in my run: close it.
3. In a second terminal: `cd ~/x10try3`, then `grep -n '_tcl' nl/test_generators.vhdl`. Six
   lines: `14:p1 : tier_tcl_VDD`, `20:p2 : tier_tcl_VSS`, `38:p3 : tier_tcl_VSS`,
   `44:p4 : tier_tcl_VSS`, `50:R2 : res_tcl_100`, `56:R3 : res_tcl_0_1`. Before this round the
   first read `p1 : tier_tcl(VDD)chem_libs/sky130_tests/test_generators/schematic/test_generators`.
The three sheets of the tree where it shows: `test_generators` of `sky130_tests`, `top` of
`sky130_tests` and `top` of `sky130_tests_ase` (they place it). To confirm: a VHDL netlist of
these sheets made before the round differs from one made now, in those lines.

**Defect card X4 (older, not built): a symbol saved from another tab or another program reaches the sheet's netlist one netlist late.**
1. In a terminal, from the root of the tree:
   `sh /home/analog/gbs15/R10/X/reh/mkroot.sh ~/x10try4 && cd ~/x10try4`. Start:
   `./sky130A/run.sh sky130A/xschem_libs/t/top_close/schematic/top_close.sch --netlist_path ~/x10try4/nl`.
   Key `n`: the sentence about `blk_close` is said (the symbol's format has a stray brace).
   In a second terminal: `cd ~/x10try4`, then
   `grep -n 'NOT IN THIS\|subckt\|^x1' nl/top_close.spice`: `2:**.subckt top_close`,
   `4:x1 A B blk_close m=`,
   `15:* NOT IN THIS NETLIST: the definition of block blk_close, symbol t/blk_close. The format of the symbol cannot be worked out: a`.
2. In the second terminal (still in `~/x10try4`), on one line (the symbol saved elsewhere,
   with the plain right format; it prints nothing):
   `sed -i 's/tcleval(@name @pinlist @symname m=@m..)/@name @pinlist @symname/' sky130A/xschem_libs/t/blk_close/symbol/blk_close.sym`
3. In xschem, key `n`; in the second terminal the same `grep`: `2:**.subckt top_close`,
   `4:x1 A B blk_close m=`, `19:.subckt blk_close A B`: the definition is from the saved
   symbol, the instance line still from the copy of the symbol the sheet holds. Nothing is
   said.
4. Key `n` again and the same `grep`: `2:**.subckt top_close`, `4:x1 A B blk_close`,
   `19:.subckt blk_close A B`.
Today: so for any change of a symbol made in another tab or another xschem; the netlister
reads the sheet's symbols again at its end, not at its start. With ASE-L the run between the
two netlists fails in the simulator (`Mismatch: 1 formal but 0 actual params` here). The
cause was not looked for further; not sized. Options: read the symbols again before the
netlist starts; or leave (the way down into the symbol and back up has no such lag).

**Defect card X5 (older, not built): Verilog names a generator symbol with its token unworked.**
1. In a terminal, from the root of the tree:
   `sh /home/analog/gbs15/R10/X/reh/mkroot.sh ~/x10try5 && cd ~/x10try5`. Start:
   `./sky130A/run.sh sky130A/xschem_libs/sky130_tests/test_generators/schematic/test_generators.sch --netlist_path ~/x10try5/nl`.
2. Options > `Netlist format / Symbol mode` > `Verilog netlist`, key `n` (close the window
   with the netlister's remarks).
3. In a second terminal: `cd ~/x10try5`, then `grep -n '_tcl' nl/test_generators.v`. Six
   lines: `11:tier_tcl_@lab\`, `16:tier_tcl_@lab\`, `22:tier_tcl_@lab\`, `27:tier_tcl_@lab\`,
   `32:res_tcl_@value\`, `37:res_tcl_@value\`, where `tier_tcl_VDD`, `tier_tcl_VSS`,
   `res_tcl_100` and `res_tcl_0_1` are meant.
Today: by reading, `print_verilog_element` takes the name from `get_sym_name` without
`translate`, which the other printers call. The same before the round. Options: work the
token out there as the other formats do (one call and a row; small); or leave.

## Join with item Y

What a later caller of the `netlist_unworked_*` procs must know (the second reader's list,
corrected for R4):

- An entry of the list is `{inst cell attr value}` (issue 1989), `{inst cell {} {} err}`
  (2012), `{block symbol {} {} {} block}` (2091) or `{inst cell attr {} err value}` (2092): a
  sixth element is the kind.
- `netlist_unworked_words_for {what devs {form long}}` hands a list with ANY non-empty sixth
  element to `netlist_unworked_more_words {what lacks more form}`. That proc takes every kind
  that is not `block` for an attribute. A new kind of Y's needs its own branch before that
  hand-over, or it is worded as an attribute.
- Forms: `long`, `brief`, `campaign`, `results`; anything else is the export's. `what` is
  `of <file>` for the netlist's sentence and the file's tail for a file. The answer is the
  empty string for an empty list. With `::flat_netlist` on, the block's words leave out the
  clause about the comment.
- `netlist_unworked_note` (Tcl) returns early for a kind: it drops an exact repeat and makes
  no entry in issue 1972's record.
- `netlist_unworked_comment` reads `::netlist_unworked(kind)` first. It is empty unless a
  note of one of the two kinds is being made: `netlist_unworked_more` (C) empties it after
  its comment and note, the C function `netlist_unworked_note` sets it empty, and the Tcl
  proc `netlist_unworked_begin` clears it. A caller of Y's that wants a kind of its own sets
  it and empties it again.
- `netlist_unworked_read` tries the block form, then the attribute form, then 1989's; a line
  with the marker and other words is skipped. It drops repeats of the two new kinds only.
- Cached: `::netlist_unworked_seen(<file>)` holds the file's time and size and the list read;
  it is read again when either changes and is never unset. `::netlist_unworked(now)` is
  emptied at the begin and the end of a netlist; `(brief)` at each end; `(kind)` at each
  begin; `(msg)` and `(count)` stay.
- In C, a note of Y's that does not go through `netlist_unworked_more` must count
  `netlist_unworked_n`: with it at 0 the end takes down any status line that starts
  `The netlist lacks ` (issue 2011's rule), and the short form is only put up above 0.
- New in this pass, in C: `netlist_unworked_uses` is called by the SPICE and the Spectre
  element printers for every instance that gets a line; a block is said only when its cell
  was marked there (or when a later line marks it). A comment line of Y's at the head of a
  netlist does not pass there and needs nothing of it.

## Runs of the repair pass, on the last state

Every suite the first cut ran, once per arm, one at a time through
`tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private` at
`nice -n 15 ionice -c 3`, the load read before each start (`chain3.sh`, `fam.sh`, `gate.sh`);
after the last change of the sources and the suites. No suite timed out, none was rerun, and
nothing waited for the load in this pass (it stayed below 14; the first cut waited 3 minutes
in all).

**Without a display (`--nogui`), 18 of 18 `PASS`** (`logs/p2/fn.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (16 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (15 checks)
- `test_generator_name_no_tail_2093` PASS: ALL PASS (4 checks)
- `test_netlist_device_line_said_2012` PASS: ALL PASS (14 checks)
- `test_netlist_unworked_line_said_1989` PASS: ALL PASS (19 checks)
- `test_netlist_lacks_said_at_run_end_2011` PASS: ALL PASS (4 checks)
- `test_ase_run_says_no_netlist_1984` PASS: ALL PASS (2 checks)
- `test_generator_paren_1604` PASS: ALL PASS (41 checks)
- `test_generator_shell_1610` PASS: ALL PASS (18 checks)
- `test_netlist_case_collision` PASS: ALL PASS (40 checks)
- `test_fluid_capture_1817` PASS: ALL PASS
- `test_issue_stamp` PASS: ALL PASS (102 checks)
- `test_home_isolation` PASS: ALL PASS (123 checks)
- `test_startup_quiz` PASS: ALL PASS (504 checks)
- `test_ase_saved_results_1705` PASS: ALL PASS (79 checks)
- `test_registered_banner_1626` PASS: ALL PASS (10 checks)
- `test_ase_simchoice_1395` PASS: ALL PASS (31 checks)
- `test_no_untitled_litter` PASS: ALL PASS (21 checks)

**With a display, 15 of 15 `PASS`** (`logs/p2/fd.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (18 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (17 checks)
- `test_generator_name_no_tail_2093` PASS: ALL PASS (4 checks)
- `test_netlist_device_line_said_2012` PASS: ALL PASS (15 checks)
- `test_netlist_unworked_line_said_1989` PASS: ALL PASS (26 checks)
- `test_netlist_lacks_said_at_run_end_2011` PASS: ALL PASS (15 checks)
- `test_ase_run_says_no_netlist_1984` PASS: ALL PASS (18 checks)
- `test_generator_paren_1604` PASS: ALL PASS (46 checks)
- `test_generator_shell_1610` PASS: ALL PASS (18 checks)
- `test_netlist_case_collision` PASS: ALL PASS (41 checks)
- `test_fluid_capture_1817` PASS: ALL PASS
- `test_startup_quiz` PASS: ALL PASS (589 checks)
- `test_issue_stamp` PASS: ALL PASS (102 checks)
- `test_home_isolation` PASS: ALL PASS (123 checks)
- `test_no_untitled_litter` PASS: ALL PASS (21 checks)

**With the action log on (`--logdir`), 2 of 2 `PASS`** (`logs/p2/fl.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (18 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (17 checks)

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10x`: both lists end at
`test_no_untitled_litter`, no entry twice; the quiz bank complete, no id twice. The copy is a
linked worktree now (`.git` is a file): `test_issue_stamp` and `test_home_isolation` pass in
it. Not run: the full regression (the driver's); no sweep over the benches.

Files changed after this pass (`git status --short`): the same list as above (no new file).

```
 M doc/claude/issues/1989-a-device-whose-netlist-line-cannot-be-worked-out-is-said-in-the-netlist-and-at-it.md
 M doc/claude/issues/2012-a-devices-netlist-line-that-comes-out-as-a-question-mark-is-said.md
 M src/spectre_netlist.c
 M src/spice_netlist.c
 M src/startup_quiz_bank.tcl
 M src/token.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2091-a-block-whose-definition-is-left-out-of-the-netlist-for-a-stray-brace-in-its-symbols-format-is-said.md
?? doc/claude/issues/2092-a-device-written-with-a-question-mark-for-an-attribute-whose-script-failed-is-said.md
?? doc/claude/issues/2093-a-generator-symbols-name-in-a-netlist-carried-the-tail-of-the-sheets-path.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R10-X-fix.md
?? tests/headless/test_generator_name_no_tail_2093.tcl
?? tests/headless/test_netlist_block_definition_said_2091.tcl
?? tests/headless/test_netlist_value_question_mark_said_2092.tcl
```

## Last pass

2026-12-08, from 21:55 MST, on the rulings `/home/analog/gbs15/R10/rulings10_X2.md` and the
closing read `/home/analog/gbs15/driver/verify10_X2.md` (1 HIGH made by R1 of the repair
pass, 3 LOW; its probes `Xv/p13.tcl`, `Xv/p11.tcl`).

**Procs and C functions changed in this pass (full names):** `src/token.c`:
`netlist_unworked_uses` and `netlist_unworked_named` (rewritten: by the cell's name),
`netlist_unworked_begin` and `netlist_unworked_end` (one line less each: no count to reset);
the static `netlist_used` is now a list of names like `netlist_wait`, and `netlist_used_n`
is gone. Nothing else of the sources. Suite `test_netlist_block_definition_said_2091`: new
rows BD15 and BD15b. Issue 2091: three Limits lines and one sentence. `reh/` (the cards'
harness): `mkroot.sh`, `runsh.sh`, `kx.sh`, `cards.sh`, `sc/cards.tcl`.

**S1 (the HIGH): the road taken is the cure by the cell's NAME; R1 is not taken back.** The
fault: `netlist_unworked_uses` marked `netlist_used[<the symbol's number>]` while the top
sheet's lines were printed; `global_spice_netlist` and `global_spectre_netlist` then make
the list of symbols anew (`remove_symbols()`, `pop_undo(2, 0)`) before the loop over the
definitions, and after a delete on the sheet the numbers are other ones. Seen first on the
repair pass's build by row BD15 (`logs/p3/red_pass2_BD15.log`): a live block, the load
resistor deleted, netlist at once: `0 0 0 0` (no comment, no sentence, the file answers
nothing); the block's one instance switched off, the source deleted: `0 1 1 1` (said), and
said again after the undo; SPICE and Spectre alike. Now the mark is the block's cell name
(`get_cell(sanitize(<symbol's name>), 0)`, the same words `netlist_unworked_block` and the
waiting list use), appended to one string between line ends; only a symbol of type
`subcircuit` is marked (any other instance costs one comparison). The C of the two functions
is about thirty lines, a few less than what it replaces. Both lists are let go at
`netlist_unworked_begin` and at `netlist_unworked_end`; the three doors that bracket a
netlist (`xschem netlist`, the netlist key's branch in `callback`, the command line's `-n`
in `xinit.c`) have no way out between the two calls (read), so a netlist that stops early
frees them too. **No netlist line changes**: the functions write a comment or nothing; the
bandgap bench's netlist is 14040 bytes with both builds, and the suites of issues 2012, 1989
and 2011 are green on both arms.
- **Two cells of one name in two libraries** (the stop rule's case): a name is enough. The
  netlister itself knows a block by its cell name and writes ONE definition for it; when the
  first symbol of that name it meets has the stray brace, the name is entered as written and
  the other symbol's definition is not written either. A live line of either marks the name
  and the block is said, with the symbol whose format failed. Not driven; a Limits line.
- Drove after a delete (row BD15b, added after the cure and so not seen red): a flat
  netlist and `split_files`: ONE sentence each. One level down (the block inside `outer`,
  a device of the top deleted) is in BD15. Not driven: the netlist of the current level
  (it writes no definitions).

**S2.** Issue 2091, Limits: a block named only inside a block that no line uses is still
said. Nothing built.

**S3 (the cards).** The section `## Cards` above is rewritten and each card was run again as
written, one start each, at 1366x768 with the copy of the user's settings and key set
(`reh/logs/cX1.txt` to `cX5.txt`). Every card names a second terminal and its `cd`; X4's
`sed` is typed there. The lines each `grep` prints are listed whole, with their line
numbers (the card's own command line is what the run executes). No card writes into
`~/.xschem/simulations`: the start line carries `--netlist_path ~/<the card's folder>/nl`
(`src/xschem.help`: `--netlist_path <path>`, `-o <path>`), the folder `nl` is made by
`mkroot.sh`, and in each of the five runs `netlist_dir` was that folder and the home's
`.xschem/simulations` stayed empty.

**S4.** Issue 2091 says what is true after S1 (kept by the cell's name; the two new Limits
lines), and the `## Repair pass` section above says where its own R1 was wrong. Rows BD14
and NV10 are as they were: width rows, green on the code before the round (its proc answers
another kind's shorter words), red on the first cut.

**Rows of this pass.**

| row | what it reads | red on |
|---|---|---|
| BD15 | a device deleted, the netlist at once, then the delete undone and the netlist again: a live block said both times, also one level down; a switched-off block not; SPICE and Spectre | the repair pass's build (`logs/p3/red_pass2_BD15.log`); the code before the round by its live half |
| BD15b | the same delete for a flat netlist and with `split_files`: ONE sentence | not seen red (added after the cure) |

The final 2091 suite on the code before the round (`logs/p3/red_gopw.out`): 16 of 18 rows
red without a display, 17 of 20 with one (green there: BD1, BD6, BD14).

**The time of a netlist** (`logs/p3/ptime.out`, the bandgap bench, 30 netlists after 3, the
builds taking turns): before, medians 89.8 and 102.9 ms; after, 90.4 and 90.4 ms.

**Runs of the last pass, on the last state** (`chain4.sh`: one at a time through
`run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private`, `nice -n 15 ionice -c 3`, the load
read before each start; nothing waited, nothing timed out, nothing rerun): the item's three
suites once per arm, and the suites on the road of the change (the element printers and the
netlist's doors), `test_fluid_capture_1817` and `test_issue_stamp`.

**Without a display, 8 of 8 `PASS`** (`logs/p3/fn.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (18 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (15 checks)
- `test_generator_name_no_tail_2093` PASS: ALL PASS (4 checks)
- `test_netlist_device_line_said_2012` PASS: ALL PASS (14 checks)
- `test_netlist_unworked_line_said_1989` PASS: ALL PASS (19 checks)
- `test_netlist_lacks_said_at_run_end_2011` PASS: ALL PASS (4 checks)
- `test_fluid_capture_1817` PASS: ALL PASS
- `test_issue_stamp` PASS: ALL PASS (102 checks)

**With a display, 6 of 6 `PASS`** (`logs/p3/fd.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (20 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (17 checks)
- `test_generator_name_no_tail_2093` PASS: ALL PASS (4 checks)
- `test_netlist_device_line_said_2012` PASS: ALL PASS (15 checks)
- `test_netlist_unworked_line_said_1989` PASS: ALL PASS (26 checks)
- `test_netlist_lacks_said_at_run_end_2011` PASS: ALL PASS (15 checks)

**With the action log on (`--logdir`), 2 of 2 `PASS`** (`logs/p3/fl.verdicts`):
- `test_netlist_block_definition_said_2091` PASS: ALL PASS (20 checks)
- `test_netlist_value_question_mark_said_2092` PASS: ALL PASS (17 checks)

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`;
`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10x`: as before. Not run: the
other fences and the family beyond these (no source they read changed in this pass), the
full regression (the driver's), the reader's `p13.tcl` and `p11.tcl` (the driver runs them).

Files changed (`git status --short`), the same list as before:

```
 M doc/claude/issues/1989-a-device-whose-netlist-line-cannot-be-worked-out-is-said-in-the-netlist-and-at-it.md
 M doc/claude/issues/2012-a-devices-netlist-line-that-comes-out-as-a-question-mark-is-said.md
 M src/spectre_netlist.c
 M src/spice_netlist.c
 M src/startup_quiz_bank.tcl
 M src/token.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2091-a-block-whose-definition-is-left-out-of-the-netlist-for-a-stray-brace-in-its-symbols-format-is-said.md
?? doc/claude/issues/2092-a-device-written-with-a-question-mark-for-an-attribute-whose-script-failed-is-said.md
?? doc/claude/issues/2093-a-generator-symbols-name-in-a-netlist-carried-the-tail-of-the-sheets-path.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R10-X-fix.md
?? tests/headless/test_generator_name_no_tail_2093.tcl
?? tests/headless/test_netlist_block_definition_said_2091.tcl
?? tests/headless/test_netlist_value_question_mark_said_2092.tcl
```
