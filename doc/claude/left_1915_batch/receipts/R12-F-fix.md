# R12-F: netlists: the flat netlist of a parameter handed down under its own name ends; a block placed only as its sheet takes its pin order from the cell's symbol as it is saved now, at the first netlist (issues 2175 and 2176)

Item F of the twelfth round, builder's receipt. Copy `/home/analog/g12f` (a linked worktree at
the round's base `5482231da`); the code before the round `/home/analog/g11z` (read only: its
binary and its `src/` were run through its own launcher from its root, every output under my
folder); probes and logs `/home/analog/gbs15/R12/F/` (`flat/`, `pin/`, `logs/`). Started
08:55:06 (MST, 2026-12-11, by `date`). The guard never made me wait (0 s: `guard_waits.txt` is
empty). Both issue numbers are used. Nothing is committed.

**C functions, awk functions and procs changed or added** (full names):

- `src/flatten.awk`: `subst_param()` CHANGED (the body of its loop over the parameters; its
  local `i` is gone). Nothing else of the file.
- `src/save.c`:
  - ADDED, in one block right above `sym_hangs()`: the file statics `dep_collect`,
    `dep_collect_n`, `dep_collect_on`, `dep_collect_asked`; `sym_dep_note()` (static);
    `sym_deps_free()` and `sym_deps_copy()` (extern, declared in `src/xschem.h`).
  - ADDED right above `reread_file_state()`: `sym_hangs()` and `reread_dep_changed()` (static).
  - CHANGED `get_sym_type()`: two places (one line that marks "asked"; the `else` of its
    `my_fopen()` became a block of two statements). Its argument list is as it was.
  - CHANGED `load_sym_def()`: two declarations, four lines after its `if(!name)` return, three
    lines where the record's file note is set, seven lines after its call of
    `align_sch_pins_with_sym()`. Its argument list is as it was.
  - CHANGED `netlist_reread_changed_symbols()`: its declarations (`first` is gone; `saved`,
    `dep`), its first loop, the test of the one state, the test of step 1 and the test of
    step 2; the comment above `sch_placed_as_symbol()` brought to the last state.
  - NOT changed: `reread_file_state()`, `reread_symbol_in_place()`,
    `netlist_reread_kept_say()`, `sch_placed_as_symbol()`, `align_sch_pins_with_sym()`,
    `link_symbols_to_instances()`, `load_schematic()`.
- `src/actions.c`: `remove_symbol()` (one line: `sym_deps_free()`), `copy_symbol()` (one line:
  `sym_deps_copy()`). `remove_symbols()`, `get_sch_from_sym()`: read, not changed.
- `src/in_memory_undo.c`: `free_undo_symbols()` (one line: `sym_deps_free()`).
- `src/xschem.h`: the type `Sym_dep` ADDED above `xSymbol`; `xSymbol` gained `dep`, `deps`,
  `hangs` at its end; two `extern` lines after `load_sym_def`.
- `src/startup_quiz_bank.tcl`: two questions added after `netlist-reads-symbol-saved-elsewhere`:
  `netlist-sheet-takes-cell-symbol-pin-order` (topic `Netlist and saved symbols`, which held
  one) and `flat-netlist-own-name-parameter-ends` (a new topic `Flat netlist`; `Netlist` is at
  its cap of six). Both are false statements (row A11's share of false ones is not lowered).
- Tests: `tests/headless/test_flat_netlist_param_scan_2175.tcl` (new, both lists),
  `tests/headless/test_netlist_sheet_takes_cell_symbol_2176.tcl` (new, both lists);
  `tests/run_regression.tcl`: the two entries in `hcases` and in `dcases`, each before
  `test_no_untitled_litter`.
- Papers: `doc/claude/issues/2175-*.md`, `doc/claude/issues/2176-*.md` (new);
  `doc/claude/issues/2151-*.md` (its two Limits that issue 2176 cures now say so);
  `doc/claude/TEST_LESSONS.md` (two entries at the end of section 4).
- NOT touched: `src/scheduler.c`, `src/callback.c`, `src/netlist.c`, the five netlist drivers,
  the netlist's own undo step.
- **The repair pass after the second reading changed more** (`src/xschem.tcl` proc `netlist`
  and a new proc `flat_netlist_say`; `expand()` and three new functions of `src/flatten.awk`;
  `reread_dep_changed()` and `netlist_reread_kept_say()` of `src/save.c`; rows; two more
  questions): its list, its runs, its cards and both look cards as they stand now are under
  `## Repair pass (rulings12_F1)` near the end. Where that section and an older one differ,
  that section holds (the older check counts, cards C-F1 to C-F4 and looks L-F1, L-F2 are the
  first pass's).

## What is built

### Issue 2175, card `the-flat-netlist-of-a-library-example-never-ends` -> `scan`

Measured first on the code before the round: the three steps of the flat netlist
(`spice.awk | flatten.awk | break.awk`, g11z's files) on the text g11z's xschem hands them for
`xschem_library/examples/sr_flop.sch`, under `timeout 20`: exit 124, 0 bytes
(`flat/n_before/41.byhand`). The card's `Today` holds.

Built: the look's cure A, as it was sized. `subst_param()` scans forward and never searches
what it put in. Proved again on this copy:

- `sr_flop` ends: 65 lines, by xschem itself, without a display and by the card's own menu
  steps with a window off screen (`flat/reh.tcl`: Options > `Netlist format / Symbol mode` >
  `Flat netlist` invoked, the `Netlist` entry of the menu bar invoked: back after 16 ms, the
  file 2102 bytes, 65 lines; the window answers).
- `W='W*2'` ends (row A2: `B1_X1 A B V=''W*2'*3'`).
- **Every other flat netlist of the library is byte for byte the same: 181 of 182.** How the
  list was made: `git ls-files xschem_library | grep '\.sch$' | sort` (182 sheets; the same
  list as the look's, by `cmp`). Each was netlisted flat by g11z's xschem (`flat/run_before.sh`;
  `sr_flop` left out of the netlist call there, because it stands) and by this copy's
  (`flat/run_after.sh`, each twice); the tree's root in the paths made the same, then `cmp`:
  same 181, differ 0; first not equal to second: 0 of 182. The text of 44 of the 182 holds an
  instance line with a parameter.
- mawk: the four decks give the same lines under `mawk` (rows A1m to A4m).

### Issue 2176, card `a-block-placed-only-as-its-sheet-takes-its-pin-order-one-netlist-late-when-its-symbol-is-saved-elsewhere` -> `build`

Measured first (`pin/p1.tcl`, on g11z and on this copy; the table is in the issue file): the
card's `Today` holds on all four roads, and two more faces of it were found: a symbol that was
NOT there and is saved later (the same four lines), and a symbol that is GONE afterwards
(undo on disk, whole: `x1 NB NA blk` against `.subckt blk A B` at the first netlist). The far
sibling as the reader of the eleventh round drove it (the bench places the pin symbol), and
with the pin symbol NOT on the bench (the same lines).

Built: every copy of a symbol notes the OTHER files it was made from. `get_sym_type()` notes
the file it looks at while `load_sym_def()` loads a symbol (`sym_dep_note()`: the file opened;
a file that is there and cannot be opened; or that none was there), `load_sym_def()` hands the
notes to the record. At the door of a netlist `netlist_reread_changed_symbols()` asks them
(`reread_dep_changed()`); a changed one sets the same flag as a changed sheet did, and step 2
reads every copy that hangs on other symbols (`sym_hangs()`: a name that ends in `.sch`, as
before, or a copy that asked `get_sym_type()` at all, which is the far sibling). The built
choices stand: with `keep_symbols` set nothing is read; an embedded symbol, a generator, a
symbol from the web and a copy whose own file is gone or unreadable keep the copy; nothing is
said for a copy read again; the one state of issue 2151 reads nothing.

After (`logs/p1_after.log`): on all four roads, for the card's case, the symbol saved later,
the symbol gone, the same content saved again and both faces of the far sibling: the first
netlist is the second and is the netlist a fresh read gives.

What the Spectre and tEDAx netlists do: as SPICE (their drivers write the sheet's lines from
the copies first); before, undo on disk: the first netlist was not the fresh one, the second
was. Verilog and VHDL, undo on disk: right at the first netlist before already. Undo in
memory: all four stayed old before. Now all four are the fresh read's at the first netlist
with either undo (rows W1 to W4; red on g11z as `{101 100}`, `{111 100}`, `{111 100}`,
`{101 100}`).

An edit of the bench that is not saved: the netlist is made from the sheet as it stands in the
window (the edit is in it), the cell's saved symbol is taken, the bench stays marked changed,
its file is as it was, `u` takes back the edit (rows E1 to E4). The bench is never read from
its file by this read: only copies of symbols are.

## Rows, and how each was seen red

`test_flat_netlist_param_scan_2175` (17 checks without a display, 13 with one). Red by putting
the unrepaired `src/flatten.awk` back in this copy for one run
(`logs/s2175_red_before.log`; the cured file put back and compared after): A1, A2, A1m, A2m
`DOES NOT END`; D1 `DOES NOT END`; D2 not asked of xschem, red by name; E2 (the tree's step
stands on `sr_flop`), E3. A3, A4, D0, D3/D4 (not reached), E0, E1 hold on both.

`test_netlist_sheet_takes_cell_symbol_2176` (21 checks without a display, 23 with one). Red on
g11z's binary run on this suite (`logs/s2176_before_red.log`, `--nogui`: 18 FAILED, 3 passed;
`logs/s2176_before_red_display.log`: 19 FAILED, 4 passed): A1 to A3, N1, G1, U1, U2, W1 to W4,
E1, E4, K1, Z1, C1, C2, L1, T1. The rows that pass on both are the "held" ones: S1, E2, E3,
T2.

## What I ran

All through `run_suites.sh` from this copy's root, `env -u DISPLAY AUDIT_DISPLAY=private`,
behind the guard, niced, one process tree at a time (`fam.sh`; verdict lines in
`logs/fam_three.txt`, the last run, after the last change of a source file):

- `test_flat_netlist_param_scan_2175`: nogui PASS (17), display PASS (13), logdir PASS (13)
- `test_netlist_sheet_takes_cell_symbol_2176`: nogui PASS (21), display PASS (23), logdir PASS
  (23)
- `test_netlist_reads_changed_symbols_2151`: nogui PASS (49), display PASS (52), logdir PASS (52)
- `test_hier_instances_lib_test_keeps_path_2152`: nogui PASS (4), display PASS (4)
- `test_netlist_block_definition_said_2091`: nogui PASS (18), display PASS (20)
- `test_netlist_last_token_wrapper_2149`: nogui PASS (23), display PASS (23)
- `test_op_annot`: nogui PASS (486), display PASS (493)
- `test_one_level_netlist_says_it_2094`: nogui PASS (15), display PASS (25)
- `test_ase_terminal_pick_1724`: nogui PASS (272), display PASS (272)
- `test_pin_marker_1724`: nogui PASS (81), display PASS (151)
- `test_typeless_symbol_1603`: nogui PASS (9)
- `test_generator_shell_1610`: nogui PASS (18)
- `test_upstream_memsafety_port`: nogui PASS (13)
- `test_calc_selector_names`: nogui PASS (139)
- `test_ase_probe_deck_1724`: nogui PASS (230)
- `test_vhdl_component_index_1611`: nogui PASS (18)
- `test_snprintf_fmt_1608`: nogui PASS (48)
- `test_fluid_capture_1817`: nogui PASS, display PASS
- `test_issue_stamp`: nogui PASS (102)
- `test_home_isolation`: nogui PASS (123)
- `test_startup_quiz`: nogui PASS (641), display PASS (726)
- `test_ase_saved_results_1705`: nogui PASS (79), display PASS (92)
- `test_registered_banner_1626`: nogui PASS (10)
- `test_ase_simchoice_1395`: nogui PASS (31), display PASS (31)
- `test_no_untitled_litter`: nogui PASS (21), display PASS (21)

43 runs of 25 suites; not PASS: 0. FAM-DONE 09:49:25 (`date`).

After that run only papers changed (two Limits of issue 2176, this receipt). Run again on the
last state of the papers, 09:55 (`logs/close_*.log`): `test_issue_stamp` nogui PASS (102),
`test_registered_banner_1626` nogui PASS (10). Closed 09:56 by `date`: 61 of the 150 minutes.

The `skip:` lines of my two suites (COMMON 75):
- `test_flat_netlist_param_scan_2175`, display: `skip: F2175-E1 E2 E3 every sheet of the library
  against the control copy (this arm has a display: the library's sheets are loaded one after
  another only without one)`
- `test_flat_netlist_param_scan_2175`, logdir: `skip: F2175-E1 E2 E3 every sheet of the library
  against the control copy (this arm has a display: the library's sheets are loaded one after
  another only without one)`
- `test_netlist_sheet_takes_cell_symbol_2176`, nogui: `skip: F2176-T1 T2 the symbol saved, and
  edited without a save, in another tab of this xschem (no display on this arm: no second tab)`

Valgrind (errors only), `--nogui`, on the build before the block of helpers was moved inside
`src/save.c` (the move changed no line of code): `test_netlist_sheet_takes_cell_symbol_2176` ALL PASS (21) and
`test_netlist_reads_changed_symbols_2151` ALL PASS (49), no error in any process (1165 log
files, all empty). With the list of leaks on my suite: two records, both in fontconfig and
cairo; none names `sym_dep_note` or `sym_deps_copy`.

`src/save.c` against `-std=c89 -pedantic -Wdeclaration-after-statement` with the build's own
flags: the same three warnings as the base file.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The bank:
`info complete` 1; `/home/analog/gbs15/R11/check_lists.tcl`: both lists end at
`test_no_untitled_litter`, no entry twice.

## Join

- **`src/save.c`** is also changed by A (`rpn_number()`, `plot_raw_custom_data()`,
  `raw_dataset_start()`), E (`set_modify()`, `write_backup()`), G (the `undo_trip_*` and
  `undo_park_*` functions) and Z (`part_open_new()`, `beside_open()`, `beside_close()`,
  `name_is_link()`, `part_is_ours()`, `write_backup()`, `save_schematic()`, `make_symbol()`).
  None of mine is one of theirs. My hunks stand in two places of the base file: lines 10184 to
  10398 (the comment over the re-read, the new helpers, `netlist_reread_changed_symbols()`) and
  11946 to 13048 (`get_sym_type()`, `load_sym_def()`). The nearest hunks of others: Z's last at
  base line 10030, G's last at 11922 (`undo_trip_back()`); mine nearest to G's is in
  `get_sym_type()` at 11946. I moved my block of statics and helpers away from the comment
  above `get_sym_type()` for that reason.
- **`src/xschem.h`**: mine at the head of `xSymbol` (the new type), at its end, and after the
  `load_sym_def` extern. E, N2, C and D change other lines (externs further down).
- **`src/actions.c`**: `remove_symbol()` and `copy_symbol()`, one line each. E, N2 and D
  (uncommitted when I read it: `change_sch_path()`, the `descend_*` functions) change other
  functions. B, J and K (uncommitted) change none of my C files.
- **`src/in_memory_undo.c`**: `free_undo_symbols()`, one line. No other item's.
- **`src/scheduler.c`, `src/netlist.c`: not touched by me.** The two doors that call
  `netlist_reread_changed_symbols()` are as issue 2151 left them.
- **A NEW way to make or copy a symbol record must carry the notes**: a record made by
  `load_sym_def()` or `copy_symbol()` is right; a join that adds another maker sets `dep`
  NULL, `deps` 0, `hangs` 0 (the record's memory is not cleared by `check_symbol_storage()`).
- **`tests/run_regression.tcl`**: my two lines in each list, after
  `"headless/test_hier_instances_lib_test_keeps_path_2152"`.
- **`src/startup_quiz_bank.tcl`**: my two entries directly after
  `netlist-reads-symbol-saved-elsewhere`; no other item adds to my two topics. The proofs quote
  lines that are mine alone: `dep = (state[j] && sym_hangs(j)) ? reread_dep_changed(j, &gone) : NULL;`,
  `if(dep_collect_on) sym_dep_note(symname, name, fd);`, `s = substr(s, RSTART + RLENGTH - 1)`.
  The proof of issue 2151's question quotes `state[j] = (char)reread_file_state(j, &path, &buf);`:
  that line is as it was.
- **Item Y of batch 2 (the one state)**: the place for its step is in
  `netlist_reread_changed_symbols()`, at `netlist_reread_kept_say(saved)`: `saved` is the name
  of the first file that is another one, a symbol of the list or a file noted on a copy.
- **The port**: `src/flatten.awk` goes to the user's other tree as it is (one function). The
  re-read needs issue 2151's code there (`reread_file_state()`, `reread_symbol_in_place()`).
- A row another item's suite needs: none. A sentence another item quotes: none (no new
  sentence; issue 2151's sentence is unchanged).

## Cards

**CONFIRM C-F1: a cell's symbol that is GONE, or that cannot be read any more, makes the sheet
be read again** (issue 2176). The brief's rule "a file that is gone or cannot be read keeps the
sheet's copy" is kept for the copy's OWN file. For a file noted on the copy I chose the other
way: the sheet's own file can still be read, a fresh xschem would hold the sheet in its own
pin order then, and keeping the copy gave `x1 NB NA blk` against `.subckt blk A B` at the first
whole netlist (measured on the code before). As built: first netlist `x1 NA NB blk`,
`.subckt blk A B` (rows G1, U1, U2). The other option: keep the copy (the crossed first
netlist stays, undo on disk). To undo: in `reread_dep_changed()` the line that answers for a
file that is gone.

**CONFIRM C-F2: in the one state of issue 2151 the built sentence is said when only the cell's
symbol was saved**, with that symbol as the file (issue 2176, Limits and Open 1; row Z1). The
state reads nothing, as built; its netlists are the bytes of before (`pin/p4.tcl`, rows
`ONESTATE`). Before this item nothing was said there. The other option: say nothing there. To
undo: give `saved` only a symbol of the list.

**CONFIRM C-F3: a symbol file that places symbols is read again with the sheets placed as
symbols** (step 2), whenever a symbol was read again or a file noted on a hanging copy changed.
This is the far sibling's cure. It also means: such a file whose OWN file changed is read after
the other symbols, not among them; and the one state is met when the base of a held copy is
such a file and a symbol it places was saved (driven by `pin/p6.tcl`: the instance lines and
the definitions are those of before the round at every netlist, the sentence is said with the
pin symbol's file; before, with the pin symbol on the bench, that one symbol was read again
there and the block was not). The other option: read such a file only when a file noted on it
changed.

**CONFIRM C-F4: a cell's symbol that was NOT there when the bench was read counts when it is
saved later** (rows N1). It costs one question to the libraries at each netlist for each such
note, as issue 2151 has it for a missing symbol of the list.

**OPEN O-F1 (issue 2175, Open 1): is upstream told about the loop in `flatten.awk`?** The
file is upstream's (2022). Nobody was told.

**OPEN O-F2 (issue 2175, Open 2): the wrong nodes on the `pwl(1)` controlled sources of
`sr_flop`** in the flat netlist: file it, or cure it. Not built, as the card says.

**LOOK L-F1 (issue 2175)**: the start is NOT the workarea's start line (see "The user's
form" below: there the example's symbols are not found and the freeze cannot be met). From
the tree's root: `./src/xschem --norecent xschem_library/examples/sr_flop.sch`;
Options > `Netlist format / Symbol mode` > `Flat netlist` (tick it); the `Netlist` entry of
the menu bar. Expected: the window answers at once; the netlist file `sr_flop.spice` in the
netlist folder (`~/.xschem/simulations` unless set otherwise) has 65 lines and ends with
`.end`. Untick `Flat netlist` to leave; File > `Quit Xschem`. Rehearsed off screen by script
(`flat/reh.tcl`: the tree's xschem started from the tree's root, the sheet loaded by the
script, the two menu entries invoked): once with an empty HOME and once with a copy of the
user's settings as HOME (`logs/reh_g12f.log`, `logs/reh_src_user_home.log`: 65 lines, 2102
bytes, no `IS MISSING` in both). Not typed by hand; the sheet was not given on the start line.

**LOOK L-F2 (issue 2176)**: rehearsed off screen by script in the user's form
(`reh/reh_user.tcl`, below), not typed by hand: a bench that places a cell as its sheet
(`blk.sch`); Netlist; in a second tab open the cell's `blk.sym`, make its two pins change
names (the property `name` of each pin), File > `Save`; back in the bench's tab, Netlist. The
instance line and the `.subckt` line are in the saved order (`x1 NB NA blk`, `.subckt blk B
A`), and the next netlist is the same file. The scratch cells are the probe's; the tree has no
example with a cell placed only as its sheet whose symbol one would want to change.

## The user's form (COMMON 1, 24)

`reh/reh_user.sh` and `reh/reh_user.tcl`: xschem started by the exec line of `sky130A/run.sh`
(`--script sky130A/cadence_style_rc`) on the bench `tb_bandgap` of the tree it runs, HOME a
fresh copy of the user's settings as the seventh round's join kept them
(`/home/analog/gbs15/R7/J/home0`: recent lists cut), a window off screen under openbox at
1920x1080, `--norecent`; every box answered and written down (none came). On this copy and on
g11z (`logs/reh_user_after.txt`, `logs/reh_user_before.txt`):

- **Issue 2175: in the user's form the card's `Today` is not met.** `sr_flop` opened there
  finds none of its symbols (the workarea's library path does not hold the library's
  examples): the flat netlist is 24 lines of `IS MISSING` comments, back after 30 ms, on g11z
  as on this copy. The freeze needs xschem started from the tree (`./src/xschem`, the tree's
  own rc), which is how the look met it and how `flat/reh.tcl` and the suite drive it; with a
  copy of the user's settings as HOME and that start the symbols are found (65 lines). The
  issue file says so; look L-F1 starts that way.
- **Issue 2176** (scratch cells placed by their full paths; a second tab; the menu bar's
  `Netlist`): before the save `x1 NA NB blk | .subckt blk A B` on both. The first netlist of
  the bench's tab after the save in the other tab: g11z `x1 NA NB blk | .subckt blk B A`, the
  second not the same file; this copy `x1 NB NA blk | .subckt blk B A`, the second the same
  file. The bench is not marked changed; the status line says nothing new.

## Decisions that are the user's

- O-F1 and O-F2 above (issue 2175's Open list).
- Issue 2176 Open 1 (C-F2 above, as an open question on the built choice).
- Whether a symbol that is read again is named: issue 2151 Open 1, an open `rule` of the
  user's queue; not decided here, nothing is said.

## What changed that nobody asked for (COMMON 2)

- Issue 2175: nothing beside the cure. The 181 other flat netlists of the library are the same
  bytes.
- Issue 2176: the sentence of the one state is said in one more case (C-F2). A symbol file
  that places symbols is read again in step 2 (C-F3). Where no file changed: 3640 netlists of
  the library (182 sheets, five formats, both undos, twice each) have the same length and the
  same two checksums before and after (`pin/p2_before.txt` against `pin/p2_after.txt`, `cmp`),
  and each first is its second.

## Neighbouring states tried (COMMON 10, 32, 39, 81)

- The undo on disk and in memory; a whole netlist and a netlist of one level: every group of
  the 2176 suite.
- SPICE, Spectre, Verilog, VHDL, tEDAx (rows W).
- One level down in a block's sheet (row L1).
- A second tab of this xschem: the symbol saved there; edited there and not saved (rows T1,
  T2, display arm). The record is the tab's own list of symbols; nothing is kept per program.
- An unsaved edit of the bench with two things selected; `u` after; `u` with the undo in
  memory (rows E).
- `keep_symbols` set (row K1); the one state (row Z1; `pin/p4.tcl` for the bytes); the one
  state with a base that is a symbol file placing symbols, the pin symbol on the bench and not
  (`pin/p6.tcl`, rows `ONESTATE-HANG`: the lines of before, the sentence said).
- The sheet's OWN file unreadable while its cell's symbol was saved, then readable again
  (`pin/p6.tcl`, rows `OWNUNREAD`: the lines of before at every netlist, both undos; no stop).
- The symbol not there, gone, unreadable, saved with the same content (rows N, G, U, S).
- The tree's examples that place sheets as symbols (`LCC_instances`, `poweramp_lcc`,
  `bus_keeper`, `loading`) on a scratch copy of `xschem_library/examples`, every symbol and
  sheet file given another time: 80 of 80 netlists are the file they were, and the rows are
  the same on g11z (`pin/p4.tcl`).
- No display: the whole suite but rows T.
- NOT tried: ASE-L's own doors and a second ASE-L session window (they call the `netlist`
  command); a campaign under way; a sheet of a read-only library; `xschem netlist
  -keep_symbols` by hand (the door returns at once there, as built; `test_op_annot`, which
  makes such netlists, is green); a sheet placed as a symbol inside a sheet placed as a
  symbol; a generator; a symbol from the web; Windows.

## Time and memory (COMMON 72)

`pin/p5.tcl`, mean of 100 netlists (5 for `0_examples_top`), no file changed, two runs of each
build on the shared machine (load 4.6 to 5.9), in milliseconds, whole / one level:

| sheet, undo | before (two runs) | after (two runs) |
|---|---|---|
| `0_examples_top`, disk | 535 / 11.0, 558 / 11.1 | 597 / 10.9, 584 / 11.9 |
| `0_examples_top`, memory | 534 / 4.8, 488 / 4.1 | 514 / 4.1, 674 / 5.1 |
| `LCC_instances`, disk | 24.7 / 7.0, 20.9 / 6.0 | 20.9 / 5.6, 25.9 / 6.5 |
| `LCC_instances`, memory | 9.9 / 4.7, 10.4 / 6.1 | 8.4 / 5.2, 12.2 / 5.7 |
| `poweramp_lcc`, disk | 59.1 / 8.7, 62.9 / 9.1 | 62.7 / 11.2, 70.3 / 10.6 |
| `poweramp_lcc`, memory | 15.3 / 4.3, 20.5 / 5.0 | 25.0 / 5.6, 21.7 / 7.4 |
| `mos_power_ampli`, disk | 25.9 / 12.1, 28.3 / 11.9 | 29.6 / 14.3, 34.2 / 15.9 |

The runs of one build differ from each other as much as the builds do: no difference that
this machine lets one measure. The flat netlist of `0_examples_top`: 1063 and 834 ms before,
889 and 1027 ms after. Memory: one small record for each file noted on a copy (a name, a path,
a file's description); no array by size.

## COMMON point 76

Searched before building: `/usr/bin/grep -rlniE` under `doc/claude/issues` for `flatten.awk`,
`flat netlist`, `flat_netlist`, `pin order`, `placed as a symbol`, `placed as its sheet`,
`align_sch_pins`, `get_sym_type`, against the files that carry `THE RULING IS STILL THE
USER'S` or `leave .. for me`: no file is in both lists. `tests/headless/owed.sh show` (read
only; kept in `owed_show.txt`): `rule 2151` is open (issue 2151 Open 1: whether a symbol read
again is named) and a `look` of issue 2151: I name nothing and changed neither. Nothing of the
two cards is a question the user kept. Choices no card and no ruling names: C-F1 to C-F4.

## About my own runs

- Every xschem ran through `gated_xschem.sh` or `run_suites.sh` with `env -u DISPLAY
  AUDIT_DISPLAY=private`, behind the guard, niced; awk by hand under `timeout` and a memory
  ceiling. One process tree at a time; the three family runs were one background task each
  while I only wrote. No `kill`.
- Runs that ended at their own `timeout`, all on purpose and all awk, none xschem: g11z's
  three steps on `sr_flop`'s text (20 s); the red run of the 2175 suite with the unrepaired
  awk (five runs cut at 10 s, one at 60 s). No awk outlived its run. No xschem was cut: no
  log of mine holds `FATAL: signal` or `EMERGENCY SAVE DIR`, so the folders
  `/tmp/xschem_emergencysave_*` made this morning are other sessions' (suites that end xschem
  by a signal on purpose).
- g11z: its binary ran through its own `tests/headless/gated_xschem.sh` from its root with
  the probe or the suite of this copy as the script; `git -C /home/analog/g11z status --short`
  is empty after.
- For one run I put the base `src/flatten.awk` back into this copy and restored the cured file
  after it (compared with `cmp`). For the C89 check a copy of the base `save.c` stood in
  `src/` for the length of one compile and was removed.
- Scratch copies: `xschem_library/examples` (1.8 MB) under `pin/w_p4_*`, removed after the
  run. The flat netlists of the 182 sheets (`flat/n_before`, `flat/n_after`) were compared and
  removed; what is kept is the verdict and the two lists (`flat/cmp_verdict.txt`,
  `flat/before_list.txt`, `flat/after_list.txt`). My folder holds 18 MB.
- `pin/p6.tcl` ran after the last family run, on g11z and on this copy; it changed no source
  file. Two Limits of issue 2176 and this receipt were written after it; the stamp check was
  run again after that edit (below).
- A first cut of my probe `p1.tcl` had the bench's labels on no pin (`x1 net1 net2 blk` in
  every line); the labels were put on the pins and the run made again. The figures are the
  second run's.
- The rehearsal in the user's form printed nothing at its first run (xschem started without
  `--pipe` does not write to the launcher's output): its lines go to a file now. Its second
  run read the newest file of the netlist folder and named the wrong one; it reads the file
  by its name now. The figures are the third run's.
- Each `--nogui` run of the 2175 suite cuts two runs of its control copy of the old search at
  5 s, on purpose (rows E1 and E3).
- `test_startup_quiz` was red once in my own run (row A9: my first wording of the 2176
  question was 277 characters against a budget of 240, its explanation 424 against 420);
  shortened, green in the last run.
- The block of statics and helpers stood above `get_sym_type()` at first, three lines under
  item G's last hunk; it was moved up beside `sym_hangs()` (no line of code changed), the copy
  built again and every suite run again after it.
- Not run: the whole regression; any simulator.

## Gaps I know of

- The 2175 suite's group E (every sheet of the library against a control copy of the old
  search) runs without a display only; with one it prints a `skip:` line.
- The 2175 suite's rows E print about 4300 lines of `l_s_d(): Symbol not found` on stderr (the
  library's imported sheets); they are in the case's log, not in the verdict.
- One Limit of issue 2176 is by the code, not driven (marked so there): an embedded symbol, a
  generator and a symbol from the web keep the copy and their notes are not looked at. Two
  others were driven after the suite was closed, by a probe and not by rows (`pin/p6.tcl`,
  `logs/p6_g11z.log` against `logs/p6_g12f.log`): the sheet's own file unreadable while its
  cell's symbol was saved (every line as before the round); the one state with a base that is
  a symbol file placing symbols (every instance line and definition as before the round; the
  sentence said with the pin symbol's file, where nothing was said).
- The look steps were rehearsed by script off screen, not typed by hand: L-F2 through the
  workarea's start line with a copy of the user's settings, L-F1 from the tree's root (the
  workarea's start line does not meet the freeze, finding F5).
- ASE-L's doors were not driven for 2176.
- What a simulator does with the flat netlist of `sr_flop`, or with `V=''W*2'*3'`: not run.

## Findings

### F1 MEDIUM (a choice of mine against a sentence of the brief): a noted file that is gone or unreadable makes the sheet be read again

Card C-F1. The brief says a file that is gone or cannot be read keeps the sheet's copy, and
that the re-read of a sheet follows the same tests. I kept that for the copy's own file and
not for the cell's symbol, because keeping the copy there leaves the crossed first netlist the
card is about. The driver may rule the other way; it is one line.

### F2 LOW (a choice): the built sentence of the one state is said in one more case

Card C-F2; issue 2176 Open 1.

### F3 LOW, older, not cured: the flat netlist of `sr_flop` has wrong nodes on its controlled sources

Issue 2175, Limits and Open 2. One line in Limits, nothing built, as the brief says.

### F4 LOW, older, on my road, not cured: the flatten step runs with no limit inside xschem

The option `bound` was not chosen. Another loop of `src/flatten.awk` would freeze the window
as this one did (a subcircuit that places itself was not driven).

### F5 LOW (the card's `Today`, COMMON 24): through the user's own start line the freeze is not met

"The user's form" above. `sr_flop` opened in a workarea started by `sky130A/run.sh` finds no
symbol; its flat netlist ends at once, before and after. The card's steps hold only for an
xschem started from the tree. The issue file and look L-F1 say so. Nothing to build.

## What the driver must decide

1. C-F1 (F1): a cell's symbol that is gone or unreadable: read the sheet again (built) or keep
   the copy.
2. C-F2 (F2): the one state's sentence for a save of the cell's symbol alone: said (built) or
   not.
3. C-F3: step 2 reads symbol files that place symbols whenever a symbol was read (built), or
   only when a file noted on them changed.
4. F5: look L-F1 starts xschem from the tree, not by the workarea's start line: through the
   user's own start line the freeze of card 2175 is not met (the example's symbols are not
   found there). Whether the card's text on the page is told so is the driver's.
5. O-F1: whether upstream is told about the loop in `flatten.awk` (the user's to say).

After the repair pass (items 1 to 4 above are ruled; what is left for the driver):

6. C-F8 (R3): the `earlier` road is built on the ruled measurement (no question more on the
   four ruled sheets). It costs about 0.3 ms a cell placed only as its sheet at every netlist
   in the user's workarea: keep it, or take it out (three lines) and file the card.
7. C-F6 (R1): the sentence's cure is "a plain name or a number", not the ruling's "another
   name at each level", which the reader's deck `e17` shows untrue.
8. C-F5 (R2): after the depth limit was reached once nothing more is expanded (a subcircuit
   that places itself twice would not end otherwise).
9. C-F7 (R1): `src/xschem.tcl` is changed (proc `netlist`, flat arm): a line of the flatten
   step is handed to the designer and is no failure; it shows in the Command window's pane.

## Repair pass (rulings12_F1)

Started 11:29:14 by `date`, limit 75 minutes. The rulings `/home/analog/gbs15/R12/rulings12_F1.md`
and the second reader's report `/home/analog/gbs15/driver/verify12_F1.md` were read whole first.
Probes and logs of this pass: `/home/analog/gbs15/R12/F/` (`r1/`, `r3/`, `rp/`, `look/`, `logs/`).
Nothing is committed.

**Functions changed or added in this pass** (full names):

- `src/flatten.awk`: `subst_param()` CHANGED (it also fills `own_names`; its scan is the first
  pass's); `expand()` CHANGED in two places (the call of `own_name_say()` ahead of a device's
  line; the instance arm asks `flat_too_deep()` and counts `flat_depth`); `flat_say()`,
  `own_name_say()`, `flat_too_deep()` ADDED; `flat_maxdepth` set in `BEGIN`.
- `src/xschem.tcl` (new for this item): proc `flat_netlist_say` ADDED right above proc
  `netlist`; proc `netlist` CHANGED in its flat arm only (the `exec` of the three steps stands
  in a `catch`).
- `src/save.c`: `reread_dep_changed()` CHANGED (a second argument `gone`; the libraries are
  asked for every noted name; a changed file that cannot be opened); `netlist_reread_kept_say()`
  CHANGED (a second argument `gone`, a second wording);
  `netlist_reread_changed_symbols()` CHANGED (two locals, the call, `saved_gone`).
- `src/startup_quiz_bank.tcl`: two questions ADDED in the topic `Flat netlist`
  (`flat-netlist-own-name-expression-said`, `flat-netlist-self-placing-subcircuit-stops`); the
  proof of `netlist-sheet-takes-cell-symbol-pin-order` quotes the changed line.
- Tests: rows R1 to R7, P1 to P3, E4 in `test_flat_netlist_param_scan_2175` (row A2 renamed);
  rows Z2, Z3, V1, X1 in `test_netlist_sheet_takes_cell_symbol_2176`.
- Papers: issues 2175 (a section, Limits, Open 3 and 4, its stamp's `open=4`) and 2176 (Limits,
  Checks); `doc/claude/TEST_LESSONS.md` (three entries after my two);
  `doc/claude/left_1915_batch/receipts/R12-F-sheets/` (four sheets of look L-F2, new).

### What is built, ruling by ruling

**R1 (built).** Where the forward scan steps over the parameter's own name inside the value it
put in, and that value is not the bare name, the flat netlist has ONE comment line right ahead
of that device's line, naming the instance and the parameter, and the same sentence goes once
for a netlist to the designer. The condition is the old search's own: `match(" " value " ",
pattern)` is true exactly where the old loop never ended (the characters around a place are
never a letter, a digit or `_`), so no netlist that ended before can meet it.
- The sentence: `flat netlist: instance R1_X1_X2: parameter W is handed down as an expression
  of its own name. Below the first level a flat netlist reads the names of such an expression
  at the top level, so the value can differ from the hierarchical netlist: make the
  hierarchical netlist, or hand the parameter down as a plain name or a number.`
- **The cure it names is not the ruling's "another name at each level"** (card C-F6): the
  reader's own deck `e17` (`W={WM*2}` at the middle level) is 2 hierarchical and 10 flat, so
  that advice is not true. A plain name or a number is handed down right at every level (the
  reader's `d04`, `d05b`).
- **Where a user sees it**: in the Command window's pane (the window `xschem CIW`, open at the
  start by the tree's own start line and by the workarea's: seen there off screen at 1366x768,
  `look/look_out.txt`, "the Command window's pane: exists=1 viewable=1 its last line: {flat
  netlist: instance R1_X1_X2: ...}"); on the terminal xschem was started from when that pane
  cannot be seen (the window closed) or there is no display. Not in the Info window. It is kept
  in the Tcl variable `flat_netlist_said`.
- How it gets there: the step writes it on its error output. Before this pass ANY word on the
  error output of the three steps made Tcl's `exec` raise, which the C side printed as
  "tcleval(): evaluation of script: netlist ... failed" on the terminal, though the file was
  written. Now proc `netlist` takes the lines that begin with `flat netlist: ` for the designer
  (`flat_netlist_say`) and raises for everything else as before (row P3). Card C-F7.
- A plain own name says nothing (row R4; the reader's `d01`: no comment, nothing on the error
  output, with `gawk` and `mawk`).
- The sentence holds no quote and no brace (the line breaker `src/break.awk` turns a switch at
  each for the rest of the file), so the value itself is not shown.
- The older half (an expression of ANOTHER name at a middle level, a default not handed down):
  nothing built, as ruled. Issue 2175 Limits and Open 3; card O-F3.

**R2 (built).** `expand()` stops at `flat_maxdepth` levels. The figure is 200: five times
`CADMAXHIER` of `src/xschem.h`, the depth xschem itself goes down (row R7 holds "at least four
times" against the two files, so the comment in `src/flatten.awk` names no number). At the
limit that instance is left as an `X` line, a comment line names it, and the sentence is said
once: `flat netlist: instance X1_..._X1 of LOOP is not expanded: it stands 200 levels down,
deeper than any design (a subcircuit that places itself never ends), and no instance after it
is expanded either. This flat netlist is NOT complete: make the hierarchical netlist, or take
the subcircuit out of itself.`
- **One thing more than the ruling's words** (card C-F5): once the limit was reached NO
  instance is expanded any more (each has its own comment line). A depth limit alone does not
  end a subcircuit that places itself TWICE: it doubles at every level.
- Measured on the step alone under `timeout 10` and `ulimit -v 4194304`, output in my folder
  (`r1/`): the reader's `Fv/f4/self.hier`: 0.02 s, 195103 bytes, 607 lines, one `X` line left,
  one comment line, one line on the error output, `gawk` and `mawk` the same bytes (before:
  2.7 GB in 7 to 12 s). My `r1/self2.hier` (places itself twice): 0.02 s, 469904 bytes, 201
  `X` lines left with 201 comment lines, one line on the error output.
- The rows cut such a run at 2 s AND its output at 2 MB (`head -c`), so a broken limit cannot
  fill the scratch folder; proc `netlist` is asked for the deck only after that ended small.

**R3 (built, by the ruled measurement; one figure for the driver, card C-F8).**
`reread_dep_changed()` asks the libraries again for every noted name and answers when a file of
that name is at ANOTHER place now. Row V1: on the reader's road `earlier` the first netlist and
the second are the fresh read's, both undos, whole and one level.
- The measurement: 200 netlists of one level and 20 or 200 whole of
  `sky130A/xschem_libs/sky130_tests/top/schematic/top.sch` (the largest file),
  `.../all_sky130_gates.sch` (the most block instances), `xschem_library/examples/0_examples_top.sch`
  and `xschem_library/rom8k/rom3_array.sch`, before and after (`r3/p7_before.txt`,
  `r3/p7_after.txt`). **The wall clock cannot show 2 ms here**: `rom3_array`, which holds no
  note at all, moved from 94 to 136 ms (the least of 200) between the two runs; another
  session's load.
- So the questions were COUNTED (`r3/p8.tcl` wraps the Tcl proc `abs_sym_path`; a build with
  the check, `r3/save_r3.c`, and a build without, `r3/save_nor3.c`; `r3/p8_r3.txt`,
  `r3/p8_nor3.txt`): on all four sheets, whole and one level, both undos, **the same count on
  both builds** (2 and 2, 1538 and 1538, 1849 and 1849, 1317 and 1317, ...): those sheets hold
  no cell placed only as its sheet, the check adds nothing there. By the ruling's test: build.
- **What the ruled sheets do not show** (`r3/p8_lcc.txt`): `LCC_instances` 16 questions more a
  netlist (4 to 20 at one level), `poweramp_lcc` 11 more; a question costs about 0.01 ms with
  the tree's own library path, and 0.2 to 0.4 ms with the workarea's (its own netlists: 0.3 to
  0.4 ms a question in `top.sch`). So in the user's workarea a bench with more than about six
  cells placed only as their sheets pays more than 2 ms a netlist. To undo: three lines of
  `reread_dep_changed()` (`r3/save_nor3.c` is that file); then issue 2176's Limit goes back to
  what the reader measured and an OPEN card `build`, second batch, is written.
- A noted name is asked without the `.sym` of file version 1.0; a path that is no file does
  not count, so such a sheet is not read again at every netlist.

**R4 (built).** `reread_dep_changed()` says when the file it answers is not there any more, or
is there and cannot be opened; `netlist_reread_kept_say()` then says `Symbol blk.sym is gone or
cannot be read, and the sheet placed with it is NOT read again for this netlist: ...` (issue
2176 has the whole text). The wording for a save is the built one, byte for byte (row Z1 as it
was). Rows Z2 (removed) and Z3 (`chmod 000`).

**R5.**
- Cards: below.
- Look L-F1 and L-F2: run as typed at 1366x768 under openbox with a fresh throwaway HOME
  (`look/run_look.sh`, `look/look_out.txt`). **One difference from the typed lines**: the two
  folders `/tmp/look_2175` and `/tmp/look_2176` were folders of mine (`look/look_2175`,
  `look/look_2176`; the bench's one path rewritten to match), because a probe of mine writes
  only in my folder. `-o` is taken by both start lines (the netlist folder was the one given).
- The four sheets: `doc/claude/left_1915_batch/receipts/R12-F-sheets/` (`top.sch`, `blk.sch`,
  `blk.sym`, `blk_src_BA.sym`). `top.sch` places `/tmp/look_2176/blk.sch` by its full path: the
  card copies the folder there first, so the look changes no file of the tree.
- A row that saves from a SECOND xschem process: X1 (`xschem saveas` in a process started
  under `timeout 60`).

### Rows added, and how each was seen red

| row | red on |
|---|---|
| `F2175-R1`, `R2`, `R3` (and `m`): the comment line and the sentence | the first pass's `src/flatten.awk` put back for one run (`logs/red_rp_test_flat_netlist_param_scan_2175_nogui.log`: 13 FAILED, 21 passed) |
| `F2175-R5`, `R6` (and `m`): a subcircuit that places itself, once and twice | the same run (`GREW PAST 2 MB`) |
| `F2175-R7`: the limit against `CADMAXHIER` | the same run |
| `F2175-P1`, `P2`: proc `netlist` | the same run (P2: not asked of xschem) |
| `F2175-R4`, `P3`, `E4` | held rows: green on both (a plain own name says nothing; a failing step raises; no library sheet has a line of the step) |
| `F2176-V1`: the road `earlier` | the build without the check (`r3/save_nor3.c`; `logs/red_rp_test_netlist_sheet_takes_cell_symbol_2176_nogui.log`: 1 FAILED, 24 passed) |
| `F2176-Z2`, `Z3`: the wording for a file that is gone, unreadable | NOT run red by me: the second reader measured the first pass's sentence there (`Fv/pin/onestate_after.txt`: "was saved elsewhere" in all four) |
| `F2176-X1`: saved by a second xschem process | a held row on the first pass (the reader's road `xschem`: 0 of 20); red on the code before by the reader's road (16 of 20) |

After the red runs the built files were put back and compared (`cmp` against
`flat/flatten_rp.awk` and `r3/save_r3.c`), and the copy was built again (0 warnings).

### What I ran after the pass

All through `run_suites.sh` from this copy's root, `env -u DISPLAY AUDIT_DISPLAY=private`,
behind the guard, niced, one process tree at a time, after the last change of a source file
(verdict lines: `rp/rp_all.txt`, `logs/fam_rp.txt`, `logs/rp_*.log`, `logs/close2_*.log`):

- `test_flat_netlist_param_scan_2175`: nogui PASS (34), display PASS (29), logdir PASS (29)
- `test_netlist_sheet_takes_cell_symbol_2176`: nogui PASS (25), display PASS (27), logdir PASS (27)
- `test_netlist_reads_changed_symbols_2151`: nogui PASS (49), display PASS (52), logdir PASS (52)
- `test_hier_instances_lib_test_keeps_path_2152`: nogui PASS (4), display PASS (4)
- `test_netlist_block_definition_said_2091`: nogui PASS (18), display PASS (20)
- `test_netlist_last_token_wrapper_2149`: nogui PASS (23), display PASS (23)
- `test_op_annot`: nogui PASS (486), display PASS (493)
- `test_one_level_netlist_says_it_2094`: nogui PASS (15), display PASS (25)
- `test_ase_terminal_pick_1724`: nogui PASS (272), display PASS (272)
- `test_pin_marker_1724`: nogui PASS (81), display PASS (151)
- `test_typeless_symbol_1603`: nogui PASS (9)
- `test_generator_shell_1610`: nogui PASS (18)
- `test_upstream_memsafety_port`: nogui PASS (13)
- `test_calc_selector_names`: nogui PASS (139)
- `test_ase_probe_deck_1724`: nogui PASS (230)
- `test_vhdl_component_index_1611`: nogui PASS (18)
- `test_snprintf_fmt_1608`: nogui PASS (48)
- `test_fluid_capture_1817`: nogui PASS, display PASS
- `test_issue_stamp`: nogui PASS (102)
- `test_home_isolation`: nogui PASS (123)
- `test_startup_quiz`: nogui PASS (643), display PASS (728)
- `test_ase_saved_results_1705`: nogui PASS (79), display PASS (92)
- `test_registered_banner_1626`: nogui PASS (10)
- `test_ase_simchoice_1395`: nogui PASS (31), display PASS (31)
- `test_no_untitled_litter`: nogui PASS (21), display PASS (21)
- `test_verilog_generator_name_2150`: nogui PASS (6), display PASS (6)
- `test_count_ceiling_2153`: nogui PASS (49), display PASS (53)
- `test_count_correction_said_2154`: nogui PASS (17), display PASS (30)
- `test_form_frame_in_view_2155`: nogui PASS (9), display PASS (17)
- `test_info_window_in_view_2156`: nogui PASS (1), display PASS (10)
- `test_descend_inert_class`: nogui PASS
- `test_netlist_case_collision`: nogui PASS (40)
- `test_netlist_device_line_said_2012`: nogui PASS (14)
- `test_netlist_holds_window_1924`: nogui PASS (17)
- `test_netlist_keeps_selection_1923`: nogui PASS (146)
- `test_netlist_lacks_said_at_run_end_2011`: nogui PASS (4)
- `test_netlist_log`: nogui PASS
- `test_netlist_or_save_gives_up_a_move_2028`: nogui PASS (847)
- `test_netlist_unworked_line_said_1989`: nogui PASS (19)
- `test_netlist_value_question_mark_said_2092`: nogui PASS (15)
- `test_ase_core`: nogui PASS (697), display PASS (697)

65 runs of 41 suites; not PASS: 0. FAM-DONE 11:55:30 (`date`). The family is the first pass's
plus the suites of the second reader's list (`rp/fam4b.txt`). `test_startup_quiz` counts two
more than in the first pass (the two new questions).

The `skip:` lines of my two suites are the first pass's: 2175 on the display and `--logdir`
arms (rows E, now E1 to E4), 2176 on `--nogui` (T1, T2).

**The two byte comparisons**, by xschem itself (the second reader's probe
`Fv/flat/fv_flat_all.tcl` with my folders; `rp/cmp_rp.sh` makes the tree's root, the netlist
folder and the throwaway HOME the same):
- the 182 library sheets: 182 ended; against the first pass's files (`Fv/flat/n_after`): **182
  of 182 the same**; against the code before the round (`Fv/flat/n_before`): **181 of 181 the
  same** (the 182nd, `sr_flop`, has no file there: it never ended); lines of the step in the
  182 files: 0.
- the reader's twenty sheets of `sky130A/xschem_libs` (`Fv/flat/sky20.txt`), by the workarea's
  own rc on a private display: 20 ended; **20 of 20 the same** against the first pass and
  against the code before the round; lines of the step: 0.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The bank: `info
complete` 1. `/home/analog/gbs15/R11/check_lists.tcl`: `hcases` 448 and
`dcases` 411 entries, both end at `test_no_untitled_litter`, no entry twice; 446 questions,
no id twice. `git diff --check`: clean. `git -C /home/analog/g11z status --short`: empty.

Run again after the last edit of a suite and of the papers, 11:56 to 11:59
(`logs/close2_*.log`): `test_flat_netlist_param_scan_2175` nogui PASS (34), display PASS (29),
logdir PASS (29); `test_netlist_sheet_takes_cell_symbol_2176` nogui PASS (25);
`test_issue_stamp` nogui PASS (102); `test_startup_quiz` nogui PASS (643), display PASS (728);
`test_registered_banner_1626` nogui PASS (10); `test_home_isolation` nogui PASS (123).
Not run: the whole regression; any simulator. Closed 12:00 by `date`: 31 of the 75 minutes.

### Cards

- **CONFIRM C-F1** stands as built (ruled).
- **CONFIRM C-F2** with R4's wording: in the one state the sentence is said when only the
  cell's symbol changed; it says "was saved elsewhere" for a save and for a symbol newly made,
  and "is gone or cannot be read" for one that was removed or cannot be opened.
- **CONFIRM C-F3** stands (ruled; about 2 ms a hanging copy when a symbol changed).
- **CONFIRM C-F5** (new, R2): after the depth limit was reached once, no instance is expanded
  any more. The other option: only the instances at the limit are left (a subcircuit that
  places itself twice then never ends).
- **CONFIRM C-F6** (new, R1): the sentence names "make the hierarchical netlist, or hand the
  parameter down as a plain name or a number", not "another name at each level" (not true:
  the reader's deck `e17`).
- **CONFIRM C-F7** (new, R1): a line of the flatten step on its error output is no failure of
  proc `netlist` any more; it goes to the Command window's pane, or to the terminal.
- **CONFIRM C-F8** (new, R3): the `earlier` road is built; it costs one library question a
  noted file at every netlist: nothing on the four ruled sheets, about 0.3 ms a cell placed
  only as its sheet in the user's workarea. The other option: not built, a Limit and an OPEN
  card `build` for a second batch (a cheaper test, the date of the folders earlier on the
  path, would be that card's).
- **OPEN O-F1** (issue 2175 Open 1): is upstream told about the loop in `flatten.awk`? The
  user's; no recommendation.
- **OPEN O-F3** (issue 2175 Open 3, the older half of the reader's F1): an expression handed
  down below the first level is read at the top level in a flat netlist (wrong before the
  round too, nothing said). Recommendation: look into first.
- **OPEN O-F4** (issue 2175 Open 4, the reader's F7): a `.lib` line that begins with a blank
  gets its path in capitals in the flat netlist. Recommendation: build, second batch.
- O-F2 (the wrong nodes on `sr_flop`'s controlled sources) stays a Limits line of issue 2175.

**LOOK L-F1 (issue 2175).** From the tree's root, in a terminal:
`./src/xschem --norecent -o /tmp/look_2175 xschem_library/examples/sr_flop.sch`
1. Click Options > `Netlist format / Symbol mode` > `Flat netlist` (it gets its tick).
2. Click `Netlist` in the menu bar. The window answers at once.
3. In a second terminal: `wc -l /tmp/look_2175/sr_flop.spice` says 65, and
   `tail -1 /tmp/look_2175/sr_flop.spice` says `.end`.
4. Untick `Flat netlist`; File > `Quit Xschem`; `rm -r /tmp/look_2175`.
On the code before the round the window stops answering at the click on `Netlist` and that
file is there and empty; it is left by Ctrl-C in the terminal xschem was started from.
By the user's own start line (`./sky130A/run.sh xschem_library/examples/sr_flop.sch --norecent
-o /tmp/look_2175`) the freeze cannot be met, before or after: the 22 symbols of the example
are not found there, the netlist is 24 lines of `IS MISSING` and comes back at once, and an
Info window comes up.
Run as typed (my folder in place of `/tmp/look_2175`): no symbol missing, `Netlist` back after
17 ms, 2102 bytes, 65 lines, last line `.end`, no box, no new window; by the user's line: 22
of 22 missing, 24 lines, back after 26 ms, the Info window.

**LOOK L-F2 (issue 2176).** From the tree's root, in a terminal (`/tmp/look_2176` must not be
there yet):
`cp -r doc/claude/left_1915_batch/receipts/R12-F-sheets /tmp/look_2176`
`./sky130A/run.sh /tmp/look_2176/top.sch --norecent -o /tmp/look_2176/nl`
1. CLICK `Netlist` in the menu bar of the schematic window (the Library Manager holds the
   keyboard at the start: a key typed then does not reach the sheet).
2. In a second terminal: `grep -i -E '^x1|^\.subckt blk' /tmp/look_2176/nl/top.spice` says
   `x1 NA NB blk` and `.subckt blk A B`.
3. There too, the save from elsewhere (the cell's symbol with its two pins in the other
   order): `cp /tmp/look_2176/blk_src_BA.sym /tmp/look_2176/blk.sym`
4. Click `Netlist` again; the same `grep` line says `x1 NB NA blk` and `.subckt blk B A`: one
   order in both lines, the saved one. (The code before the round: `x1 NA NB blk` against
   `.subckt blk B A`, two nets crossed.) A third click: the same two lines.
5. File > `Quit Xschem`; `rm -r /tmp/look_2176`.
Run as typed (my folder in place of `/tmp/look_2176`): before the save `x1 NA NB blk |
.subckt blk A B`; the first netlist after it `x1 NB NA blk | .subckt blk B A`, the second the
same; the bench is not marked changed; no box, no new window; the keyboard at the start is in
the Library Manager's list.

### Join (this pass)

- **`src/xschem.tcl`** is new among this item's files: proc `flat_netlist_say` (new, right
  above proc `netlist`) and the flat arm of proc `netlist`. E, C and B change this file in
  other procs (`descend_*`, `replay_action_log_run`, `form_other_tab_say`, `schpin::*`); none
  touches proc `netlist`.
- **`src/save.c`**: `reread_dep_changed()` and `netlist_reread_kept_say()` have a second
  argument now; both are static and called from `netlist_reread_changed_symbols()` only. Item
  Y of batch 2: the call is `netlist_reread_kept_say(saved, saved_gone)`.
- **`src/flatten.awk`**: no other item changes it. For the port: the file goes as it is, and
  with it the flat arm of proc `netlist` and proc `flat_netlist_say` (without them a sentence
  of the step shows as "evaluation of script ... failed" on the terminal).
- **`src/startup_quiz_bank.tcl`**: the topic `Flat netlist` holds three now. The proof of
  `netlist-sheet-takes-cell-symbol-pin-order` quotes
  `dep = (state[j] && sym_hangs(j)) ? reread_dep_changed(j, &gone) : NULL;`.
- **`doc/claude/TEST_LESSONS.md`**: three more entries after my two, at the end of section 4
  (N2 adds there too: by hand, all entries).

### What was left out, and why

- The older half of R1 and the `.lib` line: ruled out of this pass (cards O-F3, O-F4).
- Rows Z2 and Z3 were not run red by me (the reader's measurement is the red).
- No simulator was run by me: the values in issue 2175 are the second reader's.
- The look cards were run by script as typed, not by a hand, and with my folders for the two
  `/tmp` folders.
- The `earlier` road for a symbol of the bench's own LIST (issue 2151's Limit) is as it was.
- Valgrind was not run again on this pass's C lines (one `fopen`/`fclose` pair and two
  locals); the `-std=c89 -pedantic` compile was not repeated (the build has 0 warnings).

### About my own runs in this pass

- Every start went through the guard, niced, one process tree at a time; four background
  tasks, each one tree. No `kill`. The guard never made me wait in this pass (0 s: `guard_waits.txt` is empty).
- Runs cut on purpose: the red run of the 2175 suite cut the two self-placing decks at 2 MB
  of output (the first pass's step: `GREW PAST 2 MB`), four times, each under 2 s.
- For the red runs and the count the first pass's `src/flatten.awk` and a `src/save.c` without
  the check stood in this copy for the length of those runs; both built files were put back
  and compared with `cmp`, and the copy built again.
- My starts in the user's form (no `--nolog`, as a hand starts it) left session logs in the
  product's own place, `/tmp/Xschem.log.2`, `.3`, `.5`, `.7`, `.8`, `.9`: each named this copy
  and my folder (or the reader's probe my run sourced) and bore the time of one of my runs; I
  removed those six and no other (four others there name another item's folder).
- The reader's probe `Fv/flat/fv_flat_all.tcl` was sourced by my runs with my own folders for
  its output; nothing was written under `Fv/`.

## `git status --short`

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2151-a-symbol-saved-elsewhere-is-read-again-before-the-sheets-netlist-starts.md
 M src/actions.c
 M src/flatten.awk
 M src/in_memory_undo.c
 M src/save.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2175-the-flat-netlist-of-a-parameter-handed-down-under-its-own-name-ends.md
?? doc/claude/issues/2176-a-block-placed-only-as-its-sheet-takes-its-pin-order-from-the-cells-symbol-at-the-first-netlist.md
?? doc/claude/left_1915_batch/receipts/R12-F-fix.md
?? doc/claude/left_1915_batch/receipts/R12-F-sheets/
?? tests/headless/test_flat_netlist_param_scan_2175.tcl
?? tests/headless/test_netlist_sheet_takes_cell_symbol_2176.tcl
```
