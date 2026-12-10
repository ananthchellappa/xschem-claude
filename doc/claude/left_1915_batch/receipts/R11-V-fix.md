# R11-V: what a netlist reads: a symbol saved elsewhere is read again before the sheet's netlist starts (issue 2151); the library test behind the search for a design variable keeps a copy of the path (issue 2152)

Builder of item V, eleventh round, 2026-12-10. Copy `/home/analog/g11v` at the round's trunk
`c06c62266`, not committed. Cards
`symbol-saved-from-another-tab-or-program-reaches-the-sheets-netlist-one-netlist-late` ->
`read-first` (2151),
`library-test-of-the-variable-search-reads-a-path-after-tcl-may-have-let-go-of-it` -> `copy`
(2152). Both issue numbers are used. Probes and logs: `/home/analog/gbs15/R11/V/`. Three
passes: the build; repair pass 1 after the second reading
(`/home/analog/gbs15/driver/verify11_V.md`, rulings `/home/analog/gbs15/R11/rulings11_V1.md`);
repair pass 2 after the closing reading of pass 1 (`/home/analog/gbs15/driver/verify11_Vc.md`,
rulings `/home/analog/gbs15/R11/rulings11_V1c.md`); repair pass 3 after the closing reading
of pass 2 (`/home/analog/gbs15/driver/verify11_V2c.md`, rulings
`/home/analog/gbs15/R11/rulings11_V2c.md`). `### Repair pass 2` describes the read at the
netlist's door and how it was checked; `## Repair pass 3` is the LAST state of the one state
in which nothing is read (the made copy's mark through the undo in memory, the sentence's
two wordings and where it goes) and supersedes pass 2's words on those; `### Repair pass 1`
is what that pass did. The card list under `## Cards` is the one to take.

**Procs and C functions changed or added (full names):**

- `src/save.c`, added: `netlist_reread_changed_symbols()` (after
  `link_symbols_to_instances()`) and, right before it, its four static helpers
  `sch_placed_as_symbol()`, `reread_file_state()`, `reread_symbol_in_place()`,
  `netlist_reread_kept_say()`. Changed: `align_sch_pins_with_sym()` (its test for a sheet
  placed as a symbol is now the call of `sch_placed_as_symbol()`; one local gone) and
  `load_sym_def()` (three locals; an `fstat()` of the
  open file right after it was opened, `stat()` by name where the build is not Unix; a note
  where it was not there; four lines where the symbol's record is started).
- `src/actions.c`, changed: `remove_symbol()` (one line: the kept path is freed),
  `copy_symbol()` (four lines: the path and what the file was go with a copy).
- `src/in_memory_undo.c`, changed: `free_undo_symbols()` (one line: the kept path is freed);
  repair pass 3: `keep_made_symbol_marks()` (new), called in `mem_serialize_slot()` and
  `mem_restore_slot()`.
- `src/scheduler.c`, changed: the `netlist` arm (in `xschem_cmds_n()`): ONE line,
  `netlist_reread_changed_symbols();`, right before `netlist_unworked_begin(...)`.
- `src/callback.c`, changed: the key `N` of `handle_key_press()` (a netlist of this level):
  ONE line, the same call, right before `netlist_unworked_begin(0)`.
- `src/spice_netlist.c`, changed: `hier_instances_expands()` (two locals; the copy, the test on
  the copy, the free).
- `src/xschem.h`: `xSymbol` gains `file_path`, `file_st`, `file_nsec`; the prototype of
  `netlist_reread_changed_symbols()`.
- No Tcl proc is changed. `src/token.c` is NOT changed.
- `src/startup_quiz_bank.tcl`: one question, `netlist-reads-symbol-saved-elsewhere` (true/false,
  the statement is false), under a topic of its own, `Netlist and saved symbols` (no other
  question has it). Issue 2152 got none (see "What the driver must decide", 2).
- New suites, each in `hcases` AND `dcases` of `tests/run_regression.tcl`, before
  `test_no_untitled_litter`: `tests/headless/test_netlist_reads_changed_symbols_2151.tcl`,
  `tests/headless/test_hier_instances_lib_test_keeps_path_2152.tcl`.
- Issue files: `doc/claude/issues/2151-a-symbol-saved-elsewhere-is-read-again-before-the-sheets-netlist-starts.md`,
  `doc/claude/issues/2152-the-library-test-behind-the-search-for-a-design-variable-keeps-a-copy-of-the-path.md`.

## What is built

### "Today", measured first (COMMON.md, point 24)

Unrepaired code: the binary and share folder of `/home/analog/g11o` (the round's base
`ce551a8a6`), started through this copy's `gated_xschem.sh` with `XSCHEM=/home/analog/g11o/src/xschem`,
so nothing is written in `g11o`.

- **Card 2151: as the card says, and wider.** With the card's cells (a block whose symbol has a
  stray brace in its format, the file then written with the plain format): the first netlist
  after it has `.subckt blk_close A B` and `x1 A B blk_close m=`; the next one is right
  (`before_nogui_7.log`, row A1: `{1 1 {x1 A B blk_close m=}}`). Four things the card did not
  say, each measured: a netlist of ONE level never takes the saved symbol (rows B1, B2: the
  old line at every netlist); with the undo kept in memory no netlist takes it (row D1); a
  saved symbol with one more pin gives a definition with three pins and an instance line with
  two nets (row P1); a symbol whose file was not there when the sheet was read and is saved
  elsewhere afterwards gives a definition and NO instance line at the first netlist (row M1,
  `m1_g11o.log`).
- **Card 2152: the card's "Today" is wrong in its first sentence.** It says "Not seen to go
  wrong in any run". It goes wrong whenever `xschem_libs` holds a pattern: `xschem hier_instances`
  (the list ASE-L's Find in design walks) then leaves out every block, also those the netlist
  writes ("The cause, seen" below). A
  bench with a block of library `t` and a block of library `u`, `xschem_libs` = three patterns
  (two that match nothing, then library `u`'s folder): the netlist defines `blk_in`; the list is
  `top_lt.sch` alone, where `blk_in.sch top_lt.sch` is right. Red in 3 runs of 3 on `g11o`
  (`before2152_nogui_1.log` to `_3.log`), and red on THIS copy with the one call put back as it
  was and everything else as built (`ab2152_old_call.log`), green with the copy. With an empty
  `xschem_libs` (the default) the list is right before and after. And with ONE pattern that
  matches no library at all the list is the bench alone too, while the netlist defines both
  blocks (`p2152one_before.log`; right on this copy, `p2152one_after.log`). So the chosen
  option cures a wrong answer a designer could meet, not only a risk; finding F1 below.

### Issue 2151: the cause and the change

The cause, by function. A sheet holds a copy of each symbol it places, read when the sheet
was read (`link_symbols_to_instances()` -> `match_symbol()` -> `load_sym_def()`).
`global_spice_netlist()` writes the sheet's own lines from those copies (`spice_netlist(fd, 0)`),
and only then, inside `if(global)`, does `remove_symbols()` and `xctx->pop_undo(2, 0)`; the
source says why: "ensure all unused symbols purged before descending hierarchy". The pop reads
the sheet from the undo file and links it again, which reads every symbol from its file: a
side effect, after the sheet's lines are written. The definitions are written after that.
At its end the driver does `remove_symbols()` and `pop_undo(4, 0)` once more, which is the
read "at the end" the card names, and why the next netlist was right.
`global_spectre_netlist()` and `global_tedax_netlist()` have the same order. A netlist of one
level (`global == 0`) never reaches that block. With the undo kept in memory `mem_pop_undo()`
gives back the symbol copies it kept (`copy_symbol()`), not the files. `global_verilog_netlist()`
and `global_vhdl_netlist()` do the drop and the pop before the sheet's lines and outside
`if(global)` (their own comment says so), so with the undo on disk they had no lag; with the
undo in memory they had it.

The change. `load_sym_def()` notes, for a symbol read from a file of its own, the path it
opened and what that file was: device, inode, size, time and the time's fine part
(`xSymbol.file_path`, `file_st`, `file_nsec`; the same five that issue 1980 notes for an
autosave file, with its `backup_stat_nsec()`).
`netlist_reread_changed_symbols()` goes over the sheet's symbols, does one `stat()` on each
kept path, and where the file is another one (one of the five, or its mode) reads that symbol
again INTO THE PLACE IT HAS in the sheet's list: `load_sym_def()` reads it at the list's end,
and only when it is in hand is it put where the old one stood, the old one going to the end
and being freed there (`remove_symbol()` on the last entry moves nothing). No other entry
moves and no instance's `ptr` is written (`### Repair pass 1` says why the place matters).
The instances of that symbol get what `link_symbols_to_instances()` gives every instance:
their node lists freed while the old symbol still says how many pins there were, the label
mark and the box worked out again. The annotation data is marked changed, and the marks
`prep_hi_structs` and `prep_net_structs` are taken off; `prep_hash_inst` too, since a
symbol's box may be another one. It is called at the two doors a netlist asked in a session
passes, right before the driver: the `netlist` arm (the key `n`, the menu, the command,
ASE-L's `ase::netlist` and Find's own netlist) and the key of a netlist of this level.
Nothing else is touched: no `set_modify`, no undo step, no selection call, no draw.

A file that is gone, is a folder now, or is there and cannot be opened keeps the copy: the
function opens the file once before it reads anything, and a symbol that `load_sym_def()`
did not read from a file after all is taken off the list's end again. The file that could
not be opened is noted on the copy as it was found, so it is not tried at every netlist; it
is tried again when it is another one, and its mode counts (a permission given back).

Why the path is kept and not asked again: `abs_sym_path()` is a Tcl call. Asking it for each
symbol at each netlist was the first cut, and it cost 72 to 120 ms for the 164 symbols of
`gates_sky130` on this machine (`time2_ab_off0.log`, "paths of all symbols"), a fifth of that
sheet's netlist. With the path kept the cost is one `stat()` per symbol.

A symbol whose file was not there when the sheet was read (the placeholder of
`systemlib/missing.sym` stands for it) is noted as such (`file_nsec` -1, no path). For it the
door asks the libraries again where a file of its name is (`abs_sym_path()`, one Tcl call
for each such symbol at each netlist) and reads the symbol when a regular file is there. The
place cannot be kept for it: the debug text (`m1dbg.log`) shows that a symbol that is not
there is looked for at `<start folder>/t/blk_n`, and found later at the library's
`.../lib/t/blk_n/symbol/blk_n.sym`; a first cut that kept the place looked at stayed red.

The read goes in two steps (repair pass 2): first the changed symbols that are not sheets
placed as symbols, then, when one was read or such a sheet's own file is another one, every
sheet placed as a symbol: `load_sym_def()` asks the list for the pin order and the types
such a sheet takes from other symbols (`get_sym_type()`).

A symbol made for a `schematic` attribute (`get_additional_symbols()`; it stays in the list
after a netlist under `keep_symbols`, with the undo on disk) is a changed copy of the symbol
it was made from and names it by a pointer (`base_name`). While such a copy is in the list
and its base would be read again, NOTHING is read and one sentence says so (repair pass 2,
L3): the copy could only be renewed by dropping the whole list, and that loses a symbol the
sheet holds embedded. A whole netlist drops the copy by itself, so the netlist after it
reads the saved symbols (rows K1, K2).

### Issue 2152: the cause and the change

`hier_instances_expands()` called `check_lib(1, abs_sym_path(xctx->sym[i].name, ""))`.
`abs_sym_path()` answers `tclresult()`, Tcl's own result string; `check_lib()` evaluates
`llength $xschem_libs`, then per pattern `lindex ...` and `regexp {pattern} {s}`, and reads `s`
only when it builds that last command. Each evaluation replaces Tcl's result, so the string
is freed and its memory reused: see "The cause, seen" below for what `s` held by then.
Now the function takes a copy first (`my_strdup2(_ALLOC_ID_, &abs_path, ...)`), tests the copy
and frees it, as `global_spice_netlist()` does. The line of the test still names
`xctx->sym[i]` (row P3 of `test_vhdl_component_index_1611` reads which symbol every such line
asks about; it passes unchanged). Every other `check_lib(` call of the C code was already
given a kept copy (`abs_path`); row V2152-R2 reads them all.

**The cause, seen.** `p2152dbg_before.log`: the suite's cells on the binary of `g11o` with
`xschem debug 1` around the list. `check_lib()` prints what it compares:

    check_lib(): s=3, range=3
    check_lib(): lindex $xschem_libs 0 -> /zz_no_such_a/
    check_lib(): str=regexp {/zz_no_such_a/} {/zz_no_such_a/}

After its first evaluation the argument reads `3`, the length of the list; at each pattern it
reads the pattern. Every pattern is compared with itself and matches, so every block counts
as left out and the list walks no block at all: with three patterns and with one, also one
that matches no library. Not luck of the memory: the same in every run.

### Rows, and how each was seen red

Suite `test_netlist_reads_changed_symbols_2151` (issue 2151). "Before" is the suite file of
this copy, as it is handed back, run on the binary of `g11o` (`p1_g11o_nogui.log`, `--nogui`:
20 red, 13 held; `p1_g11o_display.log`, display: 21 red, 14 held); the rows read the
netlist's FILE. The table below has the rows of the first pass; rows T1, T2, T3, U1, U2, W1
and W2 came with repair pass 1 and their tables are in that section (they have a third
state: this copy before the pass). The same on earlier texts of the suite: `m1_g11o.log`
(18 red, 8 held), `before_disp_10.log` (19 red, 9 held).

| row | what it reads | Before | now |
|---|---|---|---|
| V2151-A0 | the card's cells before the save: no definition, the comment | held | ok |
| V2151-A1 | the FIRST netlist after the save elsewhere: `.subckt blk_close A B`, `x1 A B blk_close` | RED `{1 1 {x1 A B blk_close m=}}` | ok |
| V2151-A2 | the netlist after it is the same file | RED | ok |
| V2151-B1 | `xschem netlist -nohier` after a save elsewhere | RED `x1 A B blk_b` (never the saved one) | ok |
| V2151-B2 | the key Shift-N, the same | RED | ok |
| V2151-B3 | with the flags of ASE-L's two calls (`-noalert`; `-noalert -internal`) | RED | ok |
| V2151-C1 | Spectre: first netlist after the save, and the next the same | RED `{0 0 0}` | ok |
| V2151-D1 | undo kept in memory: first netlist after the save | RED (the old line at both) | ok |
| V2151-D2 | undo in memory, an edit, the save, a netlist, `u`, a netlist | RED | ok |
| V2151-E0 | an unsaved edit and two things selected: the saved symbol's line and the edited value | RED | ok |
| V2151-E1 | after it: still marked changed, the same selection, the same view, the edit, the sheet's file and the files beside it | held | ok |
| V2151-E2 | `u` after it takes back the edit made before the netlist | held | ok |
| V2151-E3 | a symbol whose file is gone: the line of the copy, the netlist is written | held | ok |
| V2151-M1 | the symbol's file is not there when the sheet is read, then saved elsewhere: the line and the definition at the first netlist | RED `{{} 0 {} 1 0}` (a definition, no line) | ok |
| V2151-E4 | `keep_symbols` set: the copy; off: the saved symbol at the first netlist | RED (second half) | ok |
| V2151-E5 | an embedded symbol keeps its own line though a file of its name is saved | held | ok |
| V2151-L1 | one level down, a symbol of the block's sheet saved elsewhere | RED | ok |
| V2151-L2 | the way back up after it | held | ok |
| V2151-P1 | the saved symbol has a third pin: three nets on the instance line | RED `{4 1 4}` | ok |
| V2151-V1 | Verilog, a third pin: on the instance at the first netlist (its driver read the files first already) | held | ok |
| V2151-H1 | a move under way at the door: given up, the block where it was, the saved line | RED (the line) | ok |
| V2151-H2 | a wire being drawn at the door: still being drawn, no wire put down, the saved line | RED (the line) | ok |
| V2151-K1 | after a netlist under `keep_symbols` that made a symbol for a `schematic` attribute, the base saved elsewhere: (turned in repair pass 2) the first netlist has the lines as the sheet read them and one sentence, the second the saved symbol on both lines and both definitions | RED | ok |
| V2151-S1 | no file changed: a netlist of one level leaves the list of symbols as it was | held | ok |
| V2151-S2 | one symbol saved elsewhere: it is read again into the place it had (the list's names in order are the same list), the saved line | RED `{1 1 {x1 A B blk_s}}` (the old line) | ok |
| V2151-S3 | a save that keeps the file's size (a later time alone) | RED | ok |
| V2151-F1 (display) | the symbol changed and saved in another TAB of this xschem | RED `x1 A B blk_f` | ok |
| V2151-F2 (display) | an edit NOT saved in the other tab: the netlist takes the file; the tab keeps its edit and its mark | held | ok |

One row of the first cut passed for the wrong reason and was turned: S2 read "the block's
symbol is the last of the list", and it was the last already; a device is now placed after
the block (S1 pins that the block's symbol is NOT last before).

One row found a limit of my own first cut, and the cut was changed, not the row. The first
cut noted the file's time in whole seconds and its size. Row H2 reads the sheet again and
then writes the symbol with the same number of letters (`w=14` to `w=15`) within the same
second: it was RED on that cut (`after_nogui_5.log`). The note now holds what issue 1980
holds for an autosave file (device, inode, size, time and its fine part), and H2 is green
with the row as it was written. A script that changes a number in a symbol and netlists at
once is the use this matters for.

Suite `test_hier_instances_lib_test_keeps_path_2152` (issue 2152). Rows R1 and R2 read the C
source with its comments taken out, so "Before" for them is the suite run against the source
text of before (`git show HEAD:src/...` into `/home/analog/gbs15/R11/V/redtree/src/`, the
suite and `scratch.tcl` beside it, the binary of `g11o`): `before2152_nogui_1.log`.

| row | what it reads | Before | now |
|---|---|---|---|
| V2152-R1 | `hier_instances_expands()`: the copy before the test, the test on the copy, the free after, no return between | RED `{1 0 0 1 1}` | ok |
| V2152-R2 | every `check_lib(` call of `src/*.c` is given a variable, never the answer of a call | RED (names the one line) | ok |
| V2152-B1 | `xschem_libs` empty: the list walks the bench and both blocks; the netlist defines both | held | ok |
| V2152-B2 | three patterns, the last one a library: the list walks the block the netlist defines, not the one left out | RED `{top_lt.sch blk_in}` | ok |

The brief expected that no row could be red by behaviour. B2 is: said plainly here and in the
issue file. Its red needs a pattern in `xschem_libs` (4 runs of 4). Why the argument follows
Tcl's last answer so exactly was not looked into further, and a very long path was not
tried: R1 and R2 are the rows that hold the cure whatever Tcl does with the string.

### The time of a netlist (the brief: three runs each, before and after)

`probes/time_nl2.tcl`, on a private display (the workarea's setup needs Tk), SPICE, twelve
netlists of each sheet in one xschem, the least and the middle time in ms; two such runs of
each build, one after the other, on the build of 11:39:14. The machine was shared (load 6 to
7). The two builds after it changed one comment and added the read of a symbol whose file
was not there; neither sheet has such a symbol, so the road these figures timed is the same.

| sheet | build | least | middle | log |
|---|---|---|---|---|
| `tb_bandgap` (5 symbols at the top) | `g11o` | 80.1, 95.8 | 82.9, 109.2 | `time4_g11o_1.log`, `_2.log` |
| `tb_bandgap` | this copy | 102.3, 103.5 | 104.7, 108.3 | `time4_g11v_1.log`, `_2.log` |
| `gates_sky130` (826 devices, 164 symbols: the sheet of the workarea with the most devices) | `g11o` | 294.2, 350.3 | 316.3, 382.4 | the same |
| `gates_sky130` | this copy | 371.1, 350.8 | 400.6, 384.5 | the same |

What these figures can say: one xschem differs from the next by as much as the two builds do
(`g11o` against itself: 80 and 96 ms, 294 and 350 ms; an earlier pair of runs, `time3_*.log`,
had this copy ahead on both sheets). And `g11o` is the round's BASE while this copy is the
trunk plus this item, so the thirteen committed units are in the comparison too. What this
item adds was therefore measured by itself: one `stat()` for each symbol. 164 of them on the
symbol files of the workarea take 0.29 ms (the least of 20 passes, `file stat` in a `tclsh`),
under a thousandth of that sheet's netlist; for `tb_bandgap` it is five.

The first cut asked Tcl for each symbol's path at every netlist: 72 to 120 ms for the 164
symbols of `gates_sky130` (`time2_ab_off0.log`, "paths of all symbols"), a fifth of that
sheet's netlist. It was dropped for the kept path. Memory: one path string and one `struct
stat` for each symbol read from a file, and the same once more per undo step with the undo
kept in memory.

### The user's form (their start line, a copy of their settings, the Tip of the day on, 1366x768)

Look V-1 below was run as it is typed, off screen (`reh/v1.sh`, the rig of item X's
rehearsal copied into `/home/analog/gbs15/R11/V/reh/` and pointed at this copy: a throwaway
HOME with a copy of the user's settings, a scratch workarea of links in it, step 1's three
`printf` lines run by `sh` with that HOME, then the start line
`./sky130A/run.sh ~/v11try1/top_v.sch --norecent --netlist_path ~/v11try1/nl` through
`gated_xschem.sh` on a private Xvfb under openbox). The record is `reh/logs/a1366.txt` (the
build of 11:39:14), and once more on the LAST build at 12:16 `reh/logs/c1366.txt`, with the
same lines:

- The Tip of the day came up 3.3 s after the start and was closed with its Close; no symbol
  is missing; the keyboard is on the drawing.
- First `n`: no box. Status line: `The netlist lacks block blk_v: stray { or } in its format
  (see the Command window)`. `grep`: `2:**.subckt top_v`, `3:x1 A B blk_v m=`.
- The `sed` line (the symbol corrected in the second terminal), then `n`: no box, nothing
  said. `grep`: `2:**.subckt top_v`, `3:x1 A B blk_v`, `9:.subckt blk_v A B`.
- One more `n`: the same three lines. The sheet is not marked changed; the card's folder
  holds its three files and `nl`; nothing was written to the home's `.xschem/simulations`.

The same steps on the binary of `g11o` (`reh/logs/b1366.txt`, the scratch workarea's `src`
link pointed there, the launcher this copy's): after the `sed`, the first `n` gives
`3:x1 A B blk_v m=` with `9:.subckt blk_v A B`, and only the `n` after it `3:x1 A B blk_v`:
the card's "Today".

### What changed that nobody asked for (against the unrepaired code)

- A netlist of one level, and every netlist with the undo kept in memory, now take a symbol
  saved elsewhere. The card names the whole netlist's lag; these two are the same cause at the
  same door (the brief names the one-level netlist as a door). Before, they kept the old
  symbol until the sheet was read again.
- When the saved symbol has another number of pins, the nets of the instance are worked out
  for the new pins at the first netlist (before: at the second).
- A block shown as missing gets its symbol at the first netlist after its file is there
  (before: at the second), and a sheet with a missing symbol asks the libraries for it once
  at each netlist.
- The annotation overlay (issue 0466's hook in `remove_symbols()`) is told that the data
  changed when a symbol is read again, as at `xschem reload_symbols`.
- `xschem hier_instances` with patterns in `xschem_libs` now lists the blocks the netlist
  writes (issue 2152); ASE-L's Find in design finds uses inside them.
- A block placed as its SHEET (not as its symbol) has its pins in the order of the cell's
  saved `.sym` at the first netlist, when that `.sym` is among the bench's symbols too
  (repair pass 2); every sheet placed as a symbol is read again whenever a symbol was.
- In one state a sentence is said (the Command window's pane; stderr when it cannot be seen)
  and nothing is read again: a copy made for a `schematic=` attribute is still held from a
  netlist that kept its symbols, and a symbol was saved elsewhere (repair passes 2 and 3;
  card V-c5). With the undo in memory that copy now keeps its mark through the undo's own
  copies of the list, so the state is seen at every netlist there (repair pass 3).
- Nothing else: no sentence, no box, no line in the session log. With a display a netlist
  draws the sheet once, before this change and after it (`xschem get drawcount` goes up by
  one at each netlist on both builds, `drawcount_g11o.log`, `drawcount_g11v.log`); the read
  adds no draw.

### States beside the item that were tried

- An unsaved edit on the sheet, two things selected, the view: rows E0, E1. `u` after: E2, D2.
- The undo on disk and in memory: all rows but D run on disk; D1, D2 in memory.
- One level down in a block's sheet, and the way back up: L1, L2.
- A move under way at the door (issue 2028 gives it up first): H1. A symbol, a text, a paste
  in hand: not driven with a changed symbol; the two teardowns of the door
  (`leave_placement_for`, `leave_merge_for`) and `door_gives_up_in_hand` run before the read,
  and `test_netlist_or_save_gives_up_a_move_2028` and `test_placement_preview_doors` pass.
- A second tab: the symbol saved there, and edited there without a save: F1, F2 (display).
- An embedded symbol (E5), a file that is gone (E3), a file that was not there and comes
  (M1), `keep_symbols` (E4), a later time with the same size (S3), the same size within the
  same second (H2), a new pin (P1).
- A symbol made for a `schematic` attribute left in the list by a netlist under
  `keep_symbols`, then `keep_symbols` off and the block's symbol saved elsewhere: rows K1,
  K2 and `probes/keep_virtual.tcl` (three ways to write the attribute). Since repair pass 2
  (`keep_virtual_3.log`): the first netlist has both instance lines as the sheet read them
  and the one sentence, the second has the saved symbol on both lines and in both
  definitions; nothing ends. (Before that pass, `keep_virtual_1.log` and `_2.log`: the saved
  symbol at the first netlist, by a read that dropped the whole list.)
- A wire being drawn at the door: row H2 (it stays being drawn, no wire is put down).
- A highlighted net on the sheet: it is highlighted after a whole netlist and after a
  netlist of one level that read the symbol again, as on the unrepaired code
  (`probes/hilight.tcl`; `hilight_g11v.log`, `hilight_g11o.log`).
- No display: every row but F1 and F2 runs there; the read calls nothing of Tk.
- A read-only sheet, a sheet of a read-only library: the read writes nothing; not driven.
- A second xschem on the same bench: it is the "save elsewhere" of the rows (a file written
  by another program); not driven with two processes.
- The session log (COMMON.md, point 61): the read logs no line of its own; a replayed
  `xschem netlist` reads again the same way. Both suites ran on the `--logdir` arm.
- ASE-L's `Netlist and Run` with a simulator between the two netlists (the card's
  `Status: Error`): NOT run (the brief: the simulator is not needed); row B3 drives the
  command with the flags of ASE-L's two calls.

### Repair pass 1

After the second reading (`/home/analog/gbs15/driver/verify11_V.md`; rulings
`/home/analog/gbs15/R11/rulings11_V1.md`, R1 to R5). Started 13:08:02 by `date`. Three states
are named below: BASE is the code before the round (the binary of `/home/analog/g11o`); CUT is
this copy as it was handed to the second reader; NOW is this copy after the pass. For the
rows, CUT was made once more on purpose: the `src/save.c` of before the pass (kept as
`save.c.before_pass1`) built in, the suite run, the repaired file built back
(`build12_old_savec.log`, `p1_pass0_nogui.log`, `build13.log`; `cmp` says the file in the tree
is the repaired one).

**R1 (the reader's F1, HIGH, made by this item): a symbol read again keeps its place.**

What was wrong. The cut dropped a changed symbol and let `link_symbols_to_instances(-1)` read
it in again, which put it at the END of `xctx->sym[]`. The drivers write ONE definition for a
cell name, from the first symbol of the list that has the name, and none when that one is a
primitive of the format. With a cell placed under two symbols the other symbol came first
after the re-read, and the block's definition was gone from the netlist without a word.

HOW the place is kept, by function (`netlist_reread_changed_symbols()`, `src/save.c`):

1. The symbols to read are found as before, one `stat()` each.
2. For such a symbol at place `j` the function calls `load_sym_def(name, NULL)`. That
   function only APPENDS: it writes its record at place `xctx->symbols` and adds one to the
   count at its end; it calls neither itself nor `match_symbol()`. (This point said "and
   reads nothing of the list". That was untrue, and the closing reading found it: for a
   sheet placed as a symbol `load_sym_def()` asks `get_sym_type()`, which answers from the
   list. `### Repair pass 2` says what follows from it.) So the new symbol stands at the
   list's end and every other entry is where it was.
   (`check_symbol_storage()` inside it may move the whole array: the function keeps places,
   never a pointer into the array, across the call. It also checks that the count grew by
   exactly one and stops reading if it did not.)
3. If that record was not read from a file (its `file_path` is NULL: R2 below), it is taken
   off the end again and the old copy is not touched.
4. Else the node lists of the instances whose `ptr` is `j` are freed
   (`delete_inst_node()`) while the old symbol still says how many pins they were made for;
   the new record's name is made the old one's, letter for letter, if it differs; the two
   records change places (`xctx->sym[j]` and the last one); `remove_symbol()` on the last
   entry frees the old one and moves nothing. The count is what it was.
5. After the loop, for the instances of the symbols read again and no others: the label
   mark (`PIN_OR_LABEL`, `lab`) and then the box (`symbol_bbox()`), in the order
   `link_symbols_to_instances()` uses; `annot_data_changed()`; the three `prep_*` marks off.

Why no index goes stale: no entry other than `j` changes its content, and none at all
changes its place; `xInstance.ptr` is not written by the function, not even for the
instances of `j`, since the place is the same; the list is as long after every step as it
was before it. What does go stale is what hangs on the old symbol's CONTENT (the instances'
node lists, label mark and box, the prepared net and hilight data, the annotation), and
that is what steps 4 and 5 renew, as `xschem reload_symbols` does for every symbol.

(What follows was pass 1's answer and is NOT the last state: repair pass 2 measured that
this fresh read loses an embedded symbol and took it out; there nothing is read now.)
The one state that is not read in place, and why: a symbol the netlister made for a
`schematic` attribute (`base_name`), left in the list by a netlist under `keep_symbols`,
whose base is read again. It is a changed copy of the OLD base, would be used as it is while
it stands in the list, and cannot be taken out without moving the entries behind it. There
the function does what the ruling names as the other acceptable order: the whole list is
dropped and read anew (`remove_symbols()`, `link_symbols_to_instances(-1)`), the order a
fresh xschem has. Row K1 goes this way and is green.

The widening STAYS (a netlist of one level, the undo kept in memory, a symbol that was
missing when the sheet was read): the checks (a) to (d) are green with all three in.

| check | row or probe | BASE | CUT | NOW |
|---|---|---|---|---|
| (a) the example `LCC_instances` (scratch copies of three files), undo in memory, Verilog and SPICE, the block's sheet saved elsewhere with the same bytes | row V2151-T1 | held | RED `{{1 0 0 0 0} {1 1 0 0 0}}`: Verilog has no `module cmos_inv` and is another file; SPICE has the definition (from the other symbol) and is another file; the list is another one | ok: the first netlist and the next are the netlist of before the save, byte for byte |
| (a) the reader's `p11`, both undo kinds, four formats | `rd/p11_after.log` | (the reader's `Vv/p11/before.log`: the same file each time) | the reader's `Vv/p11/after.log`: undo in memory, Verilog: 240 lines become 197, no module; the list `6:cmos_inv.sym 12:cmos_inv.sch` | 8 of 8: `same file as before: 1` at the first netlist and at the next; the list `6:cmos_inv.sch 7:cmos_inv.sym` before and after |
| (b) a cell placed as its sheet and as a SPICE primitive, undo on disk: a netlist of one level after the save, then a whole netlist with `-keep_symbols` | row V2151-T2 | held | RED `{1 {x2 NA NB PRIMLINE} 0 0}` (no definition) | ok |
| (b) the same cell, undo in memory | row V2151-T3 | held | RED `{1 0 0 0}` | ok |
| (b) the reader's `p13` | `rd/p13_after.log` | | the reader's `Vv/p13/after.log`: `definitions of blk: 0` (in memory at the first netlist and the next; on disk after the one-level netlist) | `definitions of blk: 1` and `same file: 1` on all its lines |
| (c) the reader's `p10`: scratch copies of seven examples, every symbol file only touched, then random thirds five times, five formats, both undo kinds (a kept probe, not a row: 840 netlists) | `rd/p10_after.log` | 0 of 35 with either undo | undo on disk 0 of 35, undo in memory 7 of 35 | 0 of 35 with the undo on disk, 0 of 35 with the undo in memory (table below) |
| (d) the list itself | row V2151-S2, turned | RED `{1 1 {x1 A B blk_s}}` (the old line) | RED `{0 0 {x1 A B blk_s w=8}}` (the saved line, the symbol at the list's end) | ok: the names of the list in order are the same list, the symbol at the place it had, the saved line |

Row S2 once read "that one is read again (it is the last of the list now)": it pinned the
fault. It now reads the opposite, and its comment says why. Rows T1 to T3 hold on BASE
because BASE reads nothing again; they were red on CUT alone.

(c), the reader's probe after the pass. Each cell: formats driven; whole netlists that
differ from the one before the touch; netlists of one level that differ from the first.

| sheet (its symbols) | undo on disk | undo in memory |
|---|---|---|
| `mos_power_ampli` (18) | 5 formats; 0 of 30; 0 of 25 | 5 formats; 0 of 30; 0 of 25 |
| `poweramp` (12) | 5 formats; 0 of 30; 0 of 25 | 5 formats; 0 of 30; 0 of 25 |
| `cmos_example` (13) | 5 formats; 0 of 30; 0 of 25 | 5 formats; 0 of 30; 0 of 25 |
| `greycnt` (11) | 5 formats; 0 of 30; 0 of 25 | 5 formats; 0 of 30; 0 of 25 |
| `loading` (12) | 5 formats; 0 of 30; 0 of 25 | 5 formats; 0 of 30; 0 of 25 |
| `LCC_instances` (13) | 5 formats; 0 of 30; 0 of 25 | 5 formats; 0 of 30; 0 of 25 |
| `test_bus_tap` (5) | 5 formats; 0 of 30; 0 of 25 | 5 formats; 0 of 30; 0 of 25 |

**R2 (the reader's F2, LOW, made by this item): a file that cannot be read keeps the copy.**
The function now opens the file once before it reads anything (`my_fopen()`, closed again),
and asks `S_ISREG` of what `stat()` found; a record that `load_sym_def()` did not read from
a file is taken off the list's end again. So nothing is dropped before the new symbol is in
hand. The file that could not be opened is noted on the copy as it was found (path, device,
inode, size, time, mode): the next netlist finds the same file and does not try it; a
permission given back changes the mode and the symbol is read. In `load_sym_def()` the
note is now taken from the open file (`fstat(fileno(...))`, as `beside_last_bits()` in the
same file does), under `#ifdef __unix__`; elsewhere by name as before.

| row | what it reads | BASE | CUT | NOW |
|---|---|---|---|---|
| V2151-U1 | a saved symbol whose file has no read permission: the copy's line at the first whole netlist; the saved line and the definition at the first netlist after it can be read; netlists of one level keep the copy's line and take the saved symbol once it can be read | RED `{{x1 A B blk_u} {} 1 ...}` (no line at the first netlist after it can be read) | RED `{{} {x1 A B blk_u w=21} 1 {} {} ...}` (no line while it cannot be read) | ok |
| V2151-U2 | the symbol's file is a folder now: netlists of one level keep the copy's line, a whole netlist has it at the first | held | RED `{{x1 A B blk_w} {} {} {}}` | ok |

The reader's `p2` (32 cases of a re-read) after the pass, `rd/p2_after.log`, kept netlists in
`rd/keep_p2_after/`, the table made by `rd/p2_table.py` from the reader's two logs and mine
(`rd/p2_table.md`). 26 cases are the same on CUT and NOW; the six that differ:

| case | BASE | CUT | NOW |
|---|---|---|---|
| `f_folder` | the copy's line at the first netlist, none at the second | no line at the first | as BASE |
| `g_unreadable` | the copy's line at the first netlist, none at the second | no line at the first | as BASE |
| `v_inmem_first` | (the old symbol at every netlist) | the saved line; definitions `blk A B` then `blkq A B`; not a fresh read's file | the saved line; definitions `blkq A B` then `blk A B`; the fresh read's file |
| `y_verilog_inmem`, `y_vhdl_inmem`, `y_spectre_inmem` | (the old symbol) | the first netlist is not the file a fresh read gives (the order of the definitions) | the first netlist is the file a fresh read gives |

After the pass the first netlist equals the second and a fresh read's in 27 of the 32. The
other five, each by design: `e_removed`, `f_folder`, `g_unreadable` (the copy's line at the
first netlist; the driver's own read for the walk down then finds no symbol, as on BASE),
`r_embedded` and `s_keepsym` (not read again; a fresh read differs, as on BASE).

Not driven, by reading: that the noted file is not tried at every netlist (no row counts
the tries; the reader saw `Symbol not found` on stderr at every netlist of CUT, and
`rd/p2_after.log` has that line only for the driver's own reads of `e_removed`, `f_folder`
and `g_unreadable`).

**R3 (F3, cards).** Card V-c3 and decision C3 say what "as before" is for a generator whose
script changed, and name the three faces of a file that cannot be read. Nothing built.

**R4 (F4, rows).** Row V2151-W1 (VHDL) and V2151-W2 (tEDAx): the saved symbol has a third
pin; the first netlist after the save is another file than before and is the file a fresh
read of the symbols gives. BASE: W1 held (its driver read the files first), W2 RED `{1 0
0}` (the old netlist). CUT: both held. NOW: ok.

**R5 (F5, older).** Defect card V-d2 in `## Cards`, with the reader's steps. Nothing built,
and no flat netlist was run in this pass.

**`make`.** `build11.log` (13:14:42, everything compiled: the comment of the three fields
in `src/xschem.h` changed) has six warnings, the six lines `build10.log` and `build1.log`
have (`actions.c:655`, `util.c:222`, one in `save.c`, three in `token.c`, all "discards
const"): none is new. `build13.log` (13:19:08, the last build: `save.c` alone) has the one
of `save.c`. `make -C src -q` after it: nothing to build.

**The suites after the last change** (the last build 13:19:08; the last change of a suite's
text and of the quiz bank before 13:20). `run_all.sh` as before, verdicts in `fam_nogui.txt`,
`fam_display.txt`, `fam_logdir.txt`. Every run ended `PASS`; `-` is "not asked for in this
pass" (the three-arm sweep of the whole list on CUT is in `## Runs`).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_netlist_reads_changed_symbols_2151` (33 rows, 35 with a display) | 33 | 35 | 35 |
| `test_hier_instances_lib_test_keeps_path_2152` | 4 | 4 | 4 |
| `test_startup_quiz` | 614 | 699 | - |
| `test_issue_stamp` | 102 | 102 | - |
| `test_ase_find_var_1909` | - | 296 | - |
| `test_netlist_block_definition_said_2091` | - | 20 | - |
| `test_vhdl_component_index_1611` | - | 18 | - |
| `test_one_level_netlist_says_it_2094` | - | 25 | - |
| `test_netlist_keeps_selection_1923` | - | 159 | - |
| `test_netlist_holds_window_1924` | - | 133 | - |
| `test_ase_netlist_display` | - | 6 | - |
| `test_netlist_or_save_gives_up_a_move_2028` | - | 844 | - |
| `test_generator_name_no_tail_2093` | - | 4 | - |
| `test_home_isolation` | - | 123 | - |
| `test_ase_saved_results_1705` | - | 92 | - |
| `test_registered_banner_1626` | - | 10 | - |
| `test_ase_simchoice_1395` | - | 31 | - |
| `test_fluid_capture_1817` | - | ALL PASS | - |
| `test_no_untitled_litter` | - | 21 | - |
| `test_undo_link_symbols` | - | 57 | - |
| `test_mem_undo_header_1914` | - | 20 | - |
| `test_upstream_memsafety_port` | - | 13 | - |
| `test_typeless_symbol_1603` | - | 9 | - |
| `test_generator_shell_1610` | - | 18 | - |
| `test_netlist_unworked_line_said_1989` | - | 26 | - |
| `test_netlist_device_line_said_2012` | - | 15 | - |
| `test_netlist_value_question_mark_said_2092` | - | 17 | - |
| `test_netlist_log` | - | ALL PASS | - |
| `test_traversal_flag_leak` | - | 11 | - |
| `test_perform_action_reset_symbol` | - | ALL PASS | - |
| `test_placement_preview_doors` | - | 212 | - |
| `test_in_hand_given_up_when_sheet_replaced_1996` | - | 35 | - |
| `test_selflog_grep_guard` | - | 391 | - |
| `test_annot_declutter_1244` | - | 134 | - |
| `test_op_annot` | - | 493 | - |
| `test_select_label_text_1904` | - | 12 | - |
| `test_sod_take_back_1903` | - | 35 | - |
| `test_netlist_last_token_wrapper_2149` | - | 19 | - |
| `test_verilog_generator_name_2150` | - | 4 | - |
| `test_save_asks_after_another_tabs_save_2096` | - | 73 | - |

- My probe of the made symbols (`probes/keep_virtual.tcl`, three ways to write the
  `schematic` attribute) on the last build: `keep_virtual_2.log`, line for line the output
  of before the pass (`keep_virtual_1.log`).
- `skip:` lines of my suites: the one of before (`V2151-F1 V2151-F2`, no second tab without
  a display). Row U1 has a `skip:` of its own for a user that can read a file of mode 000;
  it did not fire.
- BASE on the suite's last text: `--nogui` 20 red, 13 held (`p1_g11o_nogui.log`); with a
  display 21 red, 14 held (`p1_g11o_display.log`). CUT on it, `--nogui`: 6 red (S2, T1, T2,
  T3, U1, U2), 27 held.
- `test_startup_quiz` would have been red: its proof quoted a line of the function that the
  pass rewrote. The proof now quotes `backup_stat_nsec(&buf) == xctx->sym[j].file_nsec)
  continue;`. Green on both arms.
- The look card V-1 as typed, off screen at 1366x768, on the last build:
  `reh/logs/d1366.txt`, the same lines as before the pass.

**Memory after the repair** (the reader's `p6`, `rd/p6_after_nogui.log`, no display): 200
netlists with the symbol rewritten before each (two pins, three pins, in turn), then 200
with no change; resident memory in kB.

| loop | before | after 20 | after all changed | after as many unchanged | netlists not of the symbol just written |
|---|---|---|---|---|---|
| undo on disk, 200 | 31500 | 31692 | 32088 | 32088 | 0 |
| undo in memory, 200 | 32308 | 32308 | 32308 | 32308 | 0 |
| undo on disk, bench of 300 instances, 40 | 32308 | 32308 | 32308 | 32308 | 0 |

BASE in the reader's run (`Vv/p6/before.log`): 31480, 31640, 32040, 32040 for the first
loop and flat after it: the same growth of the first loop on the code that reads nothing
again, so it is not the re-read's. (The same probe run WITH a display, `rd/p6_after.log`,
grows at every netlist, changed or not: 5.6 kB a netlist with no change on the small bench.
A netlist with no change reads nothing again, so that growth is not the re-read's either;
what it is was not looked into, and BASE was not run that way.)
`valgrind` (errors only; the reader's wrapper pointed at my folder, `rd/vg_xschem.sh`), on the
last build: fourteen cases of `p2` (in place, touched, removed, a folder, unreadable, a pin
added, a pin removed, 300 instances, `keep_symbols`, the undo in memory twice, missing then
written, the first of two, tEDAx) and the whole of `p13`: no invalid read or write and no
use of an uninitialised value; 309 log files, none with a line (`rd/vg_runs.txt`,
`rd/vg_p2.log`, `rd/vg_p13.log`; the empty log files are removed). And my whole suite of
issue 2151 under it without a display (`rd/vg_suite2151.log`: `ALL PASS (33 checks)`; rows
K1, the fresh read of the whole list, T1 to T3, U1, U2, M1, D2, H1 and H2 are in it): 276
log files, none with a line.

**What a designer gets that the cut did not give** (NOW against CUT): a block's definition
where a cell is placed under two symbols; with the undo in memory the definitions in the
order they had; the copy's line for a symbol whose file cannot be read or is a folder. A
change of a symbol file's permission alone now makes that symbol be read again once (in
place: the netlist is the same file).

**Not run in this pass:** the whole regression (the driver's); the family on `--nogui` and
`--logdir` (the display arm was asked for); ASE-L's doors with a simulator; a flat netlist;
the time of a netlist again (the door's work for an unchanged file is the `stat()` it was,
plus one copy of the path string per symbol); a picture of the screen after a re-read.

### Repair pass 2

After the closing reading of repair pass 1 (`/home/analog/gbs15/driver/verify11_Vc.md`: one
HIGH, C1, in three faces, and four LOW; rulings `/home/analog/gbs15/R11/rulings11_V1c.md`,
L1 to L5). Started 14:10:41 by `date`. Three binaries are named: BASE is the code before the
round (`/home/analog/g11o`); PASS 1 is this copy as the closing reader had it; NOW is this
copy after the pass. For the rows PASS 1 was made once more on purpose: its `src/save.c`
(kept as `save.c.pass1`) built in, the suite run, the repaired file built back
(`build15_pass1_savec.log`, `p2_pass1_nogui.log`, `build16.log`; `cmp` against the kept copy
`save.c.pass2` says the file in the tree is the repaired one). No old object was kept; the
other sources did not change between the two.

**L1 (C1 faces a and b): BUILT as ruled. A sheet placed as a symbol is read again after the
symbols, and whenever one was.**

What `load_sym_def()` reads of the list. For a sheet placed as a symbol it asks
`get_sym_type()` twice: at its end, through `align_sch_pins_with_sym()`, for the pins of the
cell's `.sym`, whose ORDER the sheet's pins take; and in its `C` arm for the type of every
symbol the sheet places. `get_sym_type()` answers from the list when the list has a symbol
of that name ("first look in already loaded symbols"), and reads the file only when it has
none. So the copy of such a sheet hangs on other symbols' files, which are not noted on it,
and on what the list holds at the moment it is read. Pass 1 read a changed sheet into its
place while the OLD copy of its cell's `.sym` still stood in the list (face a), and did not
read the sheet at all when only the `.sym` had changed (face b, the first cut's too).

The test that decides "a sheet placed as a symbol": `sch_placed_as_symbol()`, a static
function in `src/save.c` that holds the test `align_sch_pins_with_sym()` made at its head
(the symbol's name, as the list holds it, ends in `.sch`). `align_sch_pins_with_sym()` now
calls it, and `netlist_reread_changed_symbols()` calls it: one test, in one place. (The
compiler's warning on that line of `align_sch_pins_with_sym()`, "discards const", went with
the local it needed.)

The two steps, in `netlist_reread_changed_symbols()`:

0. Before anything is read, `reread_file_state()` says for every symbol of the list whether
   its file is the noted one (1), another one (2), or not to be looked at (0).
1. Every symbol in state 2 that is NOT a sheet placed as a symbol is read again into its
   place (`reread_symbol_in_place()`: pass 1's swap, unchanged, as a function of its own).
2. When step 1 read at least one symbol, or a sheet placed as a symbol is in state 2: EVERY
   sheet placed as a symbol whose file can be looked at (state 1 or 2) is read again into
   its place, by the same function. It then finds the new copies in the list, or reads the
   files where the list has none.

Why all of them in step 2 and not the changed ones: which other files a sheet's copy was
made from is not noted on it; reading one whose sources did not change gives the same copy.
Why this order: a sheet read before its cell's `.sym` is in its place takes the old order.

Rows of `test_netlist_reads_changed_symbols_2151`, each against a FRESH read of the saved
files. In the suite the fresh read is the bench loaded anew in the same xschem (`xschem
load`), which reads every symbol from its file; the closing reader's oracle in a separate
fresh xschem is its `pc4`, run again below, and gives the same three lines. A cell placed as
its sheet (`x1`) and as its symbol (`x2`), pins A B; the `.sym` saved elsewhere with the pin
lines in the order B A. Each row runs four cases (undo on disk: whole, one level; undo in
memory: whole, one level) and gives for each "first netlist = fresh, second netlist =
fresh"; the fresh read has `x1 NB NA blk_y`, `x2 NB NA blk_y`.

| row | what is saved, the order of placing | BASE | PASS 1 | NOW |
|---|---|---|---|---|
| V2151-Y1 | the sheet and the symbol, the sheet placed BEFORE the symbol | RED `{01 00 00 00}` | RED `{01 00 00 00}` | ok `{11 11 11 11}` |
| V2151-Y2 | the sheet and the symbol, the sheet placed AFTER the symbol | RED | held (the symbol is in its place before the sheet is read) | ok |
| V2151-Y3 | the symbol alone, the sheet placed BEFORE the symbol | RED | RED `{01 00 00 00}` | ok |
| V2151-Y4 | the symbol alone, the sheet placed AFTER the symbol | RED | RED `{01 00 00 00}` | ok |
| V2151-Y5 | the tree's example `LCC_instances` on scratch copies, the two pin lines of `cmos_inv.sym` changed places; the sheet saved too, the symbol alone; undo on disk, in memory | RED | RED `{01 01 00 00}` | ok `{11 11 11 11}`, the fresh read has `.subckt cmos_inv A Z` |

(`01` is "the first netlist is not the fresh read's, the second is": the driver's own read
puts it right with whole netlists and the undo on disk. `00` with the undo in memory and at
netlists of one level: wrong at every netlist. BASE values: Y1 to Y4 `{01 00 00 00}`, Y5 `{01 01 00 00}`, `p2_g11o_nogui.log`.)

The closing reader's probes, copied into `c1/` and run after the last change (`c1/go.sh`;
logs `c1/*_pass2.log`):

| probe | what | PASS 1 (the reader's logs) | NOW |
|---|---|---|---|
| `pc1` rows `L` | the cell under two names, both orders, both / the symbol alone saved, both undo kinds, plain netlists | 2 of 8 first = second = fresh | 8 of 8 |
| `pc1` rows `L` with `-keep_symbols` | the same with the netlist told to keep its symbols | 0 of 8 (nothing is read again: card V-c2) | 0 of 8, the same |
| `pc8` | `LCC_instances`, the pin lines of `cmos_inv.sym` changed places | crossed lines (its report) | 4 of 4 first = second = fresh |
| `pc10` rows `O` | netlists of one level, both undo kinds | `x1 NA NB`, `x2 NB NA` at the first, second and third | 8 of 8 first = third = fresh |
| `pc10` rows `P` | the first reader's F1 in both orders of placing | 12 of 12 | 12 of 12 |
| `pc10` rows `D` | descend into the re-read block and come up | held | held |
| `pc4` | the oracle in a fresh xschem; the box of an instance after the re-read | | `x1 NB NA blk`, `x2 NB NA blk K1=14`, `.subckt blk B A` in both orders; `same=1 netlist_eq_fresh=1` for the box |
| `pc3` | the place: 34 example sheets, 2040 netlists | 0 differ | `PLACE TOTAL sheets=34 netlists=2040 whole_differ=0 one_level_differ=0 list_moved=0 fresh_differs=0` |

The first reader's probes, in `rd/`, run after the last change: `p11` 8 of 8 "same file as
before" at the first netlist and at the next; `p13` the definition and "same file" on every
line; `p10` 0 of 35 pairs differ with the undo on disk and 0 of 35 in memory (70 lines, each
`whole differ=0 ... one level differ=0`). Logs `rd/p11_lcc_pass2.log`,
`rd/p13_spice_prim_pass2.log`, `rd/p10_touch_pass2.log`.

The rest of the closing report's "What held", run after the last change and compared with
the reader's own logs of PASS 1 line for line (paths and the test home's name apart):
`pc2` (20 states of a re-read: more pins, fewer, none, a label, a primitive, an empty file,
a cut one, a binary, version 1.0; then redraw, select, move, hilight, undo, redo) without a
display and with one: 162 lines each, none differs; `pc9` (a label that becomes something
else) on both arms: 50 lines, none differs; `pc11` (is a file read: by its access time): 6
lines, none differs. `pc6` (the time of a netlist of 2000 instances of one block), the
start after the last change (`c1/pc6_pass2.log`): nothing changed 103, 161, 119 ms; the
symbol saved before each 104, 105, 101 ms; 2000 lines with the saved value each time. The
three starts on the build before it: nothing changed 114 to 143 ms, the symbol saved 118 to
193 ms, the two alike within a start but one (156, 193, 130, right after the display sweep).
The machine's load was 9 to 14 throughout, so these say "no cost that shows", not more. The
reader had 108 to 113 and 109 to 111. The first reader's memory probe `p6` without a display
(`rd/p6_mem_pass2.log`): 200 re-read netlists with the undo on disk 31432 to 31820 kB (the
probe's figure: 1.0 kB a netlist; BASE grows 2.2), then 200 with no change flat (31824);
undo in memory flat at 32260.

THE STOP RULE of ruling R1: not needed. The widening (a netlist of one level, the undo in
memory, a symbol whose file was not there) stays: rows Y1 to Y5 are green with all three.

**L2 (C1 face c, older): NOT built; a Limit and defect card V-d3.** Step 2 does not give it
for nothing: with the cell placed ONLY as its sheet the `.sym` is not in the list, no file of
the list is another one, and neither step runs. The reader's `pc12` after the pass
(`c1/pc12_pass2.log`) is line for line what it was: first whole netlist `x1 NA NB blk`
against `.subckt blk B A`, the second right; at netlists of one level the old line each
time. One sentence in the issue's Limits; the card has the steps and what a cure would be.

**L3 (the one state with a fresh read): MEASURED FIRST; it LOSES an embedded symbol; the
fail-safe is built.** The measurement, on PASS 1's binary (`probes/l3_embed.tcl`,
`l3_pass1.log`): a bench with a block placed plain (`x1`) and with `schematic=` (`x2`), a
symbol held EMBEDDED (`x3`, whose embedded format says `emb=1`; a file of the same name says
`file=1`), a netlist under `keep_symbols` (the made symbol `t/blk_e2.sym` stays in the
list), a symbol placed after it (`t/blk_late`, behind the made one in the list), the block's
symbol saved elsewhere, a netlist. Undo on disk: the first netlist has `x3 A B blk_m3
file=1` where the sheet holds `emb=1`; the sheet saved to a scratch file after it has
`file=1` twice and `emb=1` nowhere: the embedded definition is gone from what the designer
would save. (Undo in memory: the made symbol does not stay in the list at all there, so the
state does not arise; the lines were right.) So, as ruled: IN THAT STATE NOTHING IS READ
AGAIN. Before anything is read the function looks whether a made symbol (`base_name`) is in
the list whose base would be read (state 2; or state 1 or 2 for a base that is a sheet
placed as a symbol, since step 2 reads those whenever it runs). If so it reads nothing and
says ONE sentence (`netlist_reread_kept_say()`): in the Command window (`ciw_echo`) when
that window is up, else on stderr (so without a display, and with a display that has no
Command window); the sentence is also left in the Tcl variable `netlist_reread_said`, which
is what the rows read. (The first form of this pass handed it to `ciw_echo` whenever that
proc exists. `ciw_echo` says nothing when its window is not up, so on a display without a
Command window the sentence would have gone nowhere. Seen by reading `ciw_echo`, changed at
14:33, `build17.log`; every run named below was made again after it.) Where the sentence
goes was then measured on the last build with the L3 probe, three ways: without a display
it is on stderr (`c1/vg_suite2151_pass2.log`, `c1/pc1_pass2.log`); on a private display
with no Command window up it is on stderr, one line (`probes/l3_disp.tcl`,
`c1/l3_disp_now.log`: `ciw_window_up=0`); on a private display with the Command window
opened first (`ciw_create`) it is in that window, one line, and not on stderr
(`probes/l3_ciw.tcl`, `c1/l3_ciw_now.log`). In both display runs the sheet saved to a
scratch file after the netlist has its embedded definition (`emb=1` twice, `file=1`
nowhere). The pass-1 fallback (`remove_symbols()` and `link_symbols_to_instances(-1)`
inside the function) is gone.

The sentence: `Symbol t/blk_e was saved elsewhere and is NOT read again for this netlist: a
copy of it made for a schematic= attribute is still held from a netlist that kept its
symbols, so this netlist has every symbol as the sheet read it; a whole netlist drops that
copy, and the netlist made after it has the saved symbols.`

| row | what it reads | BASE | PASS 1 | NOW |
|---|---|---|---|---|
| V2151-K1 (turned) | the made-symbol state: the first netlist has both lines as the sheet read them and the sentence; the second has the saved symbol on both lines and both definitions and says nothing; the third is the same file | RED (no sentence) | RED: `{x1 A B blk_kv w=16}` at the first, no sentence (it read by dropping the list) | ok |
| V2151-K2 (new) | the same state with an embedded symbol on the sheet and a later-placed symbol behind the made one: a netlist of one level says the sentence, has `x1 A B blk_e` and `x3 A B blk_m3 emb=1`; the list's names are the same; the sheet saved to a scratch file has its embedded definition and no `file=1`; the second whole netlist has `w=31` on both and `emb=1` | RED (no sentence) | RED: `x3 A B blk_m3 file=1`, the list another one, `file=1` twice in the saved sheet | ok |

The closing reader's `pc1` rows `B` (ten cases of that state; 10 of 10 "first = second =
fresh" on PASS 1, by the fresh read that this pass took out) are NOW: undo on disk, the
base saved (`one`, `later`, `two`): the first netlist is not the fresh read's, the second
is, as ruled; the base NOT saved and another symbol saved (`other`, `otherlater`): first =
second = fresh, read in place; undo in memory, all five: first = second = fresh (no made
symbol stays there). So the state is narrow: only a made symbol whose OWN base is read.

**L4 (C2, C3, C5): the words.** The comment over `netlist_reread_changed_symbols()` says
what `load_sym_def()` reads of the list and why the two steps follow; the call's comment no
longer says "reads nothing of the list"; point 2 of `### Repair pass 1` and the `## Join`
note carry the correction. Card V-c3, decision C3 and the issue's Limits say the same thing
about a file that cannot be read: at netlists of one level and with the undo in memory the
copy's line stays; with whole netlists and the undo on disk it is in the first netlist and
not in the second, as before the round; "not tried again while it is the same file" is said
for the doors where the copy stays. Neither issue file names a path outside the tree any
more (2151 named the first reading's report and my folder; 2152 named my folder): the
receipt is named instead.

**L5 (C4): rows.** No rows beyond L1's (Y1 to Y5) and L3's (K1 turned, K2). Which binary
each row of the two repair passes was red on, `--nogui`:

| rows | BASE | the first cut | PASS 1 | NOW |
|---|---|---|---|---|
| T1, T2, T3 | green (BASE reads nothing again) | red | green | green |
| U2, W1 | green | red (U2), green (W1) | green | green |
| S2 (turned in pass 1), U1, W2 | red | red (S2, U1), green (W2) | green | green |
| K1 (turned in pass 2), K2, Y1, Y3, Y4, Y5 | red | not run | red | green |
| Y2 | red | not run | green | green |

BASE on the suite's last text: `--nogui` 26 red, 13 held (`p2_g11o_nogui.log`); with a display 27 red, 14 held (`p2_g11o_display.log`). PASS 1 on it, `--nogui`: 6 red (K1, K2, Y1, Y3,
Y4, Y5), 33 held (`p2_pass1_nogui.log`).

**`make`.** `build14.log` (14:15:45), `build16.log` (14:18:05) and `build17.log` (14:33:58,
the last build): `save.c` alone was compiled each time and gives NO warning now (the one it had was on the line of
`align_sch_pins_with_sym()` that the shared test replaced). A full build therefore has five
warnings, the five of before in `actions.c`, `util.c` and `token.c`; no full build was made
in this pass (`src/xschem.h` did not change). `make -C src -q` after it: nothing to build.

**The suites after the last change** (the last build 14:33:58; the last change of a suite's
text 14:17; of the quiz bank 14:19:01; these runs 14:34:06 to 14:45:17, verdict files
`fam_nogui.txt`, `fam_display.txt`, `fam_logdir.txt` in my folder). Every run ended `PASS`;
`-` is "not asked for". The same table came out of the runs on the build before the last
change (`sweep5/`), but for the quiz's first `--nogui` run, below.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_netlist_reads_changed_symbols_2151` (39 rows, 41 with a display) | 39 | 41 | 41 |
| `test_hier_instances_lib_test_keeps_path_2152` | 4 | 4 | 4 |
| `test_startup_quiz` | 614 (RED once earlier in this pass, below) | 699 | - |
| `test_issue_stamp` | 102 | 102 | - |
| `test_ase_find_var_1909` | - | 296 | - |
| `test_netlist_block_definition_said_2091` | - | 20 | - |
| `test_vhdl_component_index_1611` | - | 18 | - |
| `test_one_level_netlist_says_it_2094` | - | 25 | - |
| `test_netlist_keeps_selection_1923` | - | 159 | - |
| `test_netlist_holds_window_1924` | - | 133 | - |
| `test_ase_netlist_display` | - | 6 | - |
| `test_netlist_or_save_gives_up_a_move_2028` | - | 844 | - |
| `test_generator_name_no_tail_2093` | - | 4 | - |
| `test_home_isolation` | - | 123 | - |
| `test_ase_saved_results_1705` | - | 92 | - |
| `test_registered_banner_1626` | - | 10 | - |
| `test_ase_simchoice_1395` | - | 31 | - |
| `test_fluid_capture_1817` | - | ALL PASS | - |
| `test_no_untitled_litter` | - | 21 | - |
| `test_undo_link_symbols` | - | 57 | - |
| `test_mem_undo_header_1914` | - | 20 | - |
| `test_upstream_memsafety_port` | - | 13 | - |
| `test_typeless_symbol_1603` | - | 9 | - |
| `test_generator_shell_1610` | - | 18 | - |
| `test_netlist_unworked_line_said_1989` | - | 26 | - |
| `test_netlist_device_line_said_2012` | - | 15 | - |
| `test_netlist_value_question_mark_said_2092` | - | 17 | - |
| `test_netlist_log` | - | ALL PASS | - |
| `test_traversal_flag_leak` | - | 11 | - |
| `test_perform_action_reset_symbol` | - | ALL PASS | - |
| `test_placement_preview_doors` | - | 212 | - |
| `test_in_hand_given_up_when_sheet_replaced_1996` | - | 35 | - |
| `test_selflog_grep_guard` | - | 391 | - |
| `test_annot_declutter_1244` | - | 134 | - |
| `test_op_annot` | - | 493 | - |
| `test_select_label_text_1904` | - | 12 | - |
| `test_sod_take_back_1903` | - | 35 | - |
| `test_netlist_last_token_wrapper_2149` | - | 19 | - |
| `test_verilog_generator_name_2150` | - | 4 | - |
| `test_save_asks_after_another_tabs_save_2096` | - | 73 | - |

- `test_startup_quiz` on `--nogui` first ran at 14:18:59, on the build before the last one,
  and was RED, 1 of 614: the proof of my question quoted a line of the function that this
  pass rewrote, and I changed the proof two seconds after that run started. The proof now
  quotes `state[j] = (char)reread_file_state(j, &path, &buf);`. Since then `ALL PASS (614
  checks)` three times (14:30:39; 14:34:20 and 14:45:37 after the last change,
  `quiz_nogui_again.log`); with a display 699 (14:27:52, and 14:42:52 after the last change).
- `skip:` lines of my suites: the one of before (`V2151-F1 V2151-F2`, no second tab without
  a display); U1's own did not fire. (Since repair pass 3 a second one without a display:
  `V2151-Z6`, no Command window there.)
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` after the last change of the issue files; `info complete` of the quiz bank and of the suite: 1.

**valgrind** (errors only, `rd/vg_xschem.sh`, no display), after the last change: my whole suite
of issue 2151 (`c1/vg_suite2151_pass2.log`: `ALL PASS (39 checks)`; rows K1, K2 and Y1 to Y5
are in it), the closing reader's `pc1` (16 rows `L`, 10 rows `B`, 7 rows `F`), the first
reader's `p13` and `p11`: 1189 log files, none with a line (the empty files are removed).

**What a designer gets that pass 1 did not give** (NOW against PASS 1): the lines of a block
placed as its sheet in the order of the saved symbol, at the first netlist, with either
undo, whole or one level; in the made-symbol state the embedded symbols of the sheet as
they are, one sentence, and the saved symbol one whole netlist later (pass 1: at once, but
at the price above).

**Not run in this pass:** the whole regression (the driver's); the family on `--nogui` and
`--logdir` (the display arm was run); the look card V-1 as typed (its road, one changed
symbol that is not a sheet, is step 1, as in pass 1); a sheet placed as a symbol
inside another one whose own `type` changes (a Limit, by reading); the sentence in a real
Command window on the user's own screen (off screen it was seen, above); ASE-L's doors with
a simulator; a flat netlist.

## Repair pass 3

After the closing reading of repair pass 2 (`/home/analog/gbs15/driver/verify11_V2c.md`: one
HIGH, A; two MEDIUM, B and C; five LOW) and the rulings M1 to M4
(`/home/analog/gbs15/R11/rulings11_V2c.md`). Started 15:23:09 by `date`. No new behaviour of
the read: the one state in which nothing is read is made true on every road. Two binaries
are named: PASS 2 is this copy as the closing reader had it (the build of 14:33:58); NOW is
this copy after the pass. PASS 2 was not built again: the new rows were written FIRST and
the suite run on the binary that was still pass 2's, before the first build of this pass
(`p3/pass2bin_nogui.log`, `p3/pass2bin_display.log`).

**What changed, by function and proc.**

| file | function / proc | what |
|---|---|---|
| `src/in_memory_undo.c` | `keep_made_symbol_marks()` (new, static) | gives the copy of a whole symbol list the mark (`xSymbol.base_name`) of every made symbol back BY PLACE: the base stands at the same place in the copy as in the source, and the copy's mark points at that copy's `name` |
| `src/in_memory_undo.c` | `mem_serialize_slot()` (the push's copy), `mem_restore_slot()` (the pop's copy) | one call each, right after the loop of `copy_symbol()`. Nothing else about the undo changes |
| `src/save.c` | `netlist_reread_kept_say()` | two wordings by `xctx->undo_type`; the pane when it exists AND stderr when it is not viewable; its comment |
| `src/save.c` | `netlist_reread_changed_symbols()` | notes the first symbol whose file is another one (`first`) and names THAT in the sentence, not the base; the state's test is as it was (not narrowed, as ruled) |
| `src/save.c` | the comment over the function | the state is seen with either undo and how it is entered; a `.sym` FILE that places symbols is asked the same and is not among step 2's (E2) |
| `tests/headless/test_netlist_reads_changed_symbols_2151.tcl` | rows `V2151-Z1` to `V2151-Z7` (new), `V2151-K1` (its sentence), procs `v_said`, `v_z_state`, `v_sub`, `v_z4` | below |
| `doc/claude/issues/2151-...md` | Limits, Checks | M4 |

Every caller of `copy_symbol()` (`src/actions.c`), by `/usr/bin/grep -n 'copy_symbol(' src/*.c`:
`get_additional_symbols()` (`src/actions.c`: it makes the made symbol and sets its mark
itself on the next line), `mem_serialize_slot()` and `mem_restore_slot()`
(`src/in_memory_undo.c`: the two that copy a whole list, and the two that now give the mark
back). `copy_symbol()` itself is not changed: it still clears the mark, because one copy
alone cannot know its base's place.

**M1 (finding A, HIGH): BUILT as ruled; the mark is kept safely.** The pointer is not
allocated and nothing frees it (`free_undo_symbols()`, `remove_symbol()` free the names,
never the mark): in the undo's slot it points at a name of that slot, in the sheet's list at
a name of that list, and each dies with its list. A mark whose base is not in the source
list stays cleared. On the reader's road (the state with the undo on disk, then `xschem
undo_type memory`, then the block's symbol saved elsewhere, then netlists) the made copy
now comes back from the undo with its mark, the door sees the state at every netlist, reads
nothing, says the sentence, and every netlist is the old one, whole.

- Row `V2151-Z1` (the reader's `pd5` `SW_whole`: pins saved in the other order) and row
  `V2151-Z3` (its `pd7` `SW3`: a third pin saved): three whole netlists in a row, each with
  `x1 NA NB blk_s`, `x2 NA NB blk_s2`, `.subckt blk_s A B`, `.subckt blk_s2 A B`, the three
  the same file, the sentence of the undo in memory each time.
  RED on PASS 2 by the run named above: Z1 had at the second and third netlist `x1 NB NA
  blk_s`, `x2 NB NA blk_s2`, `.subckt blk_s B A`, **`.subckt blk_s2 A B`** (finding A's
  crossed definition); Z3 had `x2 NA NB net2 blk_s2` against `.subckt blk_s2 A B` (three
  nets on a definition of two); neither said the sentence after the first.
- Row `V2151-Z7` (mine, beyond the ruling's two): the same road with an edit, `u`, a redo
  and `u` again between four netlists, each a push or a pop of the whole list: the made
  copy is still listed among the made symbols (`xschem symbols derived_symbols`) and not
  among the others, the edit is taken back and given again, and all four netlists are the
  old one, whole. Written after the first build of this pass, so NOT run on PASS 2 (there
  the mark was lost at the first netlist's own pop: rows Z1, Z3).
- The reader's own probes, copies in `c2/`, on NOW (`c2/pd5_now.log`, `c2/pd7_now.log`):
  `SW_whole` n1, n2, n3 each `said=1 x1 NA NB blk K1=14 | x2 NA NB blk_alt K1=14 | .subckt
  blk A B | .subckt blk_alt A B`; `SW3` the same three times, and `blk_alt.sym` is not
  among "symbols with no base" after any of them (it was after the first on PASS 2).
- valgrind on that road (errors only, no display): `pd5` whole and `pd7` whole
  (`c2/vg_pd5_now.log`, `c2/vg_pd7_now.log`), and the whole 2151 suite with rows Z1 to Z5
  and Z7 (`c2/vg_suite2151_pass3.log`: `ALL PASS (45 checks)`, run after the last change of the suite): 122 log files for the two probes and 627 for the suite, none with a line.

**M2 (findings B, C, E1): the sentence says what is true on each road; both cures were run
and both are true.** It names the first symbol of the list whose file IS another one. With
the undo on disk: `Symbol <file> was saved elsewhere and is NOT read again for this netlist:
a copy of a symbol made for a schematic= attribute is still held from a netlist that kept
its symbols. A whole netlist drops that copy, but that netlist itself can mix the sheet's
lines with the saved definitions: make the whole netlist a second time and use the second.`
With the undo in memory: `... is still held from a netlist that kept its symbols, and with
the undo buffer in memory it stays until the sheet is read again (File > Reload).`

- Row `V2151-Z4` (finding B's own: a PIN change in the state, the undo on disk): the first
  whole netlist is the one of before the round, `x1 NA NB blk_s`, `x2 NA NB blk_s2` against
  `.subckt blk_s B A`, `.subckt blk_s2 B A`, and says the disk sentence; the cure it names
  holds: the second whole netlist has all four in the saved order, is the netlist a fresh
  read gives, and says nothing. RED on PASS 2 by the sentence alone (the lines were these).
- Row `V2151-Z2` (the cure the memory sentence names, after Z1's three netlists): `xschem
  reload`, then a netlist: all four lines in the saved order, the netlist a fresh read
  gives, the next the same file, nothing said. Held on PASS 2 too (a reload was right
  there); it is the row that runs the cure.
- Row `V2151-Z5` (finding C): the held copy's base is a sheet placed as a symbol that was
  NOT saved, another symbol (`blk_q.sym`) was: the sentence names `blk_q.sym`; the netlist
  of one level has that symbol's old line; after a whole netlist the next has its saved
  line and says nothing. RED on PASS 2: it named the base (`blk_s.sch`).
- Row `V2151-K1`: its test of the sentence is now the whole disk sentence, letter for
  letter. RED on PASS 2 by the sentence.
- The reader's `pd9` on NOW (`c2/pd9_now.log`; the annotation's own `xschem netlist
  -keep_symbols` with `keep_symbols` 0 before and after): n1 says the disk sentence and has
  `x1 NA NB blk`, `x2 NA NB blk_alt` against `.subckt blk B A`, `.subckt blk_alt B A`; n2
  says nothing and has all four in the saved order. That is the state of open card
  V-open-2.
- The state is not narrowed (finding C's second option is not built). So finding C's row G
  stays as the reader measured it: with a sheet as the held copy's base and a saved file
  that could not have been read at all (mode 000), the sentence is said at every netlist of
  one level; it now names that file. Not a row.

**M3 (finding D): BUILT.** The sentence goes into the Command window's pane whenever the
pane exists, and ALSO to stderr when the pane is not viewable (`winfo viewable .ciw.l.t`);
to stderr alone when there is no pane; by `dbg(0, ...)` without a display.
Row `V2151-Z6` (the two display arms; a `skip:` line without a display): the state, the
Command window opened (`ciw_create`) and withdrawn as its corner does, a netlist of one
level: the pane has the sentence once more, and `puts stderr` got it once (the row wraps
`puts` for that one netlist). RED on PASS 2: the pane 1, stderr 0. A defect of the row's
first text, seen on the `--logdir` arm and cured: there the pane holds the session's earlier
lines too (13 for 1), so the row counts what its own netlist adds. The reader's `pd3` with
the window closed, on NOW (`c2/pd3_ciw_closed_now.log`): the sentence is on stderr at the
netlists of the state.

**M4 (E1 to E4): the papers, the cards, the rows.**
- Issue 2151, Limits: the one state as it is (how it is entered, the annotation's netlist
  included; what a netlist is there on each road; that the card's answer is not met there;
  what the sentence names and where it goes); "the second is right" for a cell placed only
  as its sheet is said for the undo on disk, with what the undo in memory and one level
  give (E1); a `.sym` file that places symbols (E2). `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`; no path outside the tree in it.
- Cards (`## Cards`, one list): V-c5 corrected to these words (the state as it is entered,
  each road, the other way named, how the choice is taken back, "a proof, not a look");
  NEW open card V-open-2; V-d3 with E1's clause; NEW defect card V-d4 for E2.
- E4, the rows the reader named. Done: the undo taken to memory after the `keep_symbols`
  netlist (Z1, Z3); a pin change in the state at a whole netlist (Z4); a sheet placed as a
  symbol as the base (Z5); where the sentence is shown with the window closed (Z6). NOT
  done as rows: the sentence on stderr without a display (it is C's stderr there: a row
  cannot read its own) and in the pane with the window up (probes only: pass 2's
  `c1/l3_ciw_now.log`, the reader's `pd3`); the state in Spectre, Verilog, VHDL, tEDAx (SPICE
  only); finding C's mode-000 case; the state held over 300 netlists (the reader's `pd10`).

**Rows of this pass, by binary** (`--nogui`; Z6 on the display arm):

| row | PASS 2 | NOW |
|---|---|---|
| K1 (its sentence) | red | green |
| Z1, Z3 | red (a definition against its instance line; no sentence after the first) | green |
| Z2 | green | green |
| Z4, Z5 | red (the sentence) | green |
| Z6 | red (stderr 0) | green |
| Z7 | not run (written after the build) | green |

PASS 2 on the new suite text: `--nogui` 5 red, 39 held; the display 6 red, 41 held.

**`make`.** `build18.log` (15:28:11): `in_memory_undo.c` and `save.c` compiled, no warning.
`build19.log` (15:33:11): four comment lines of `save.c` reworded with no line moved;
`cmp` says `save.o` is byte for byte the object of build18 (kept as `p3/save.o.build18`),
so every run on build18 is a run on the last code. `make -C src -q` after it: nothing to
build. `src/xschem.h` did not change: no full build.

**The suites.** My two on the three arms after the last build (15:33:14 to 15:33:26), and
the 2151 suite once more on the three arms after row Z7 was added (15:37:59 to 15:38:07: 45, 48, 48); the
family of 40 on `--nogui` on build18 (15:29:48 to 15:32:45; the display arm was pass 2's).
`-` is "not asked for in this pass".

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_netlist_reads_changed_symbols_2151` (45 rows, 48 with a display) | 45 | 48 | 48 |
| `test_hier_instances_lib_test_keeps_path_2152` | 4 | 4 | 4 |
| `test_ase_find_var_1909` | 184 | - | - |
| `test_netlist_block_definition_said_2091` | 18 | - | - |
| `test_vhdl_component_index_1611` | 18 | - | - |
| `test_one_level_netlist_says_it_2094` | 15 | - | - |
| `test_netlist_keeps_selection_1923` | 146 | - | - |
| `test_netlist_holds_window_1924` | 17 | - | - |
| `test_ase_netlist_display` | 5 | - | - |
| `test_netlist_or_save_gives_up_a_move_2028` | 847 | - | - |
| `test_generator_name_no_tail_2093` | 4 | - | - |
| `test_issue_stamp` | 102 | - | - |
| `test_home_isolation` | 123 | - | - |
| `test_startup_quiz` | 614 | - | - |
| `test_ase_saved_results_1705` | 79 | - | - |
| `test_registered_banner_1626` | 10 | - | - |
| `test_ase_simchoice_1395` | 31 | - | - |
| `test_fluid_capture_1817` | ALL PASS | - | - |
| `test_no_untitled_litter` | 21 | - | - |
| `test_undo_link_symbols` | 57 | - | - |
| `test_mem_undo_header_1914` | 20 | - | - |
| `test_upstream_memsafety_port` | 13 | - | - |
| `test_typeless_symbol_1603` | 9 | - | - |
| `test_generator_shell_1610` | 18 | - | - |
| `test_netlist_unworked_line_said_1989` | 19 | - | - |
| `test_netlist_device_line_said_2012` | 14 | - | - |
| `test_netlist_value_question_mark_said_2092` | 15 | - | - |
| `test_netlist_log` | ALL PASS | - | - |
| `test_traversal_flag_leak` | self-skip (needs a display) | - | - |
| `test_perform_action_reset_symbol` | ALL PASS | - | - |
| `test_placement_preview_doors` | 210 | - | - |
| `test_in_hand_given_up_when_sheet_replaced_1996` | 17 | - | - |
| `test_selflog_grep_guard` | 391 | - | - |
| `test_annot_declutter_1244` | no result (not registered on this arm) | - | - |
| `test_op_annot` | 486 | - | - |
| `test_select_label_text_1904` | self-skip (needs a display) | - | - |
| `test_sod_take_back_1903` | self-skip (needs a display) | - | - |
| `test_netlist_last_token_wrapper_2149` | 19 | - | - |
| `test_verilog_generator_name_2150` | 4 | - | - |
| `test_save_asks_after_another_tabs_save_2096` | 4 | - | - |

Every non-PASS, named: `test_traversal_flag_leak`, `test_select_label_text_1904`,
`test_sod_take_back_1903` self-skip without a display (they say so); `test_annot_declutter_1244`
gives NORESULT on `--nogui` (it is registered on the display arm alone, and gives the same
on the binary of before the round: `p3/declutter_g11o_nogui.log`, and in every earlier
sweep of mine). Earlier in this pass, twice, each a defect of a new row's first text: the
2151 suite on `--logdir` RED, 1 of 47 (row Z6, named under M3; green after), and on
`--nogui` RED, 1 of 45 (row Z7's first text asked a redo AFTER a netlist to give the edit
again; it does not, with either undo, on this build and on the code before the round
alike: finding F9 below; the row now asks the redo right after the `u`).
`tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11v`: `terminators: 2 (want
2)`, `hcases: 424 entries, dups=0`, `dcases: 386 entries, dups=0`, `quiz: complete=1
questions=417`, no duplicate. The quiz question of issue 2151 still holds (its proof quotes
a line this pass did not touch; `test_startup_quiz` 614 on `--nogui`).

**Not done in this pass:** the whole regression (the driver's); the family on the display
and `--logdir` arms after this pass's change (my two suites were); the first reader's and
the first closing reader's probes again (`p10`, `p11`, `p13`, `pc1` to `pc12`: the read
itself did not change; the 2151 suite's rows A to Y are green); look card V-1 as typed; the
sentence on the user's own screen or in a picture; the menu's `Undo buffer on Disk` entry
by a click (the command `xschem undo_type memory`, as the reader); File > Reload by the menu
(the command `xschem reload`); the state in other formats; ASE-L's doors with a simulator;
a flat netlist.

## Decisions that are the user's

**Open 1 (card `V-open-1`): a symbol read again before a netlist is not named.** Today
(kept): nothing is said, as nothing was said after the netlist's own read at its end. The
other way: one line in the Command window naming the symbols that were read again.
Recommendation: leave it; the netlist is right either way, and with ASE-L the line would
come at every such `Netlist and Run`. (A first wording of this card said the sheet keeps the
symbol's old drawing until the next redraw. Measured, that is not so: with a display every
netlist draws the sheet once, see above; no picture was taken of what that draw shows.)

What was searched before this was written down (COMMON.md, point 76): `doc/claude/issues`
for `one netlist late`, `saved elsewhere`, `symbols are read again`, `reload_symbols`, and
the files that carry a kept question (`THE RULING IS STILL THE USER'S`, `for me`) for
`reload_symbols`, `check_lib`, `keep_symbols`, `xschem_libs`; and `tests/headless/owed.sh
show` (read only) for `symbol`, `netlist`, `xschem_libs`. None is about a symbol read again
at a netlist or about the library test of the search.

Confirm cards (choices made to build at all; each is the narrow reading):

- **C1: only a symbol whose file is no longer the one the sheet read is read again**, not every
  symbol at every netlist (the brief's "re-read only when a file changed, if that is small").
- **C2: with `keep_symbols` set nothing is read again.** The option tells the drivers to keep
  the copies; the door keeps them too. The machinery calls with `-keep_symbols`
  (`reroute_inst`, the cellview relabel) are therefore untouched.
- **C3: an embedded symbol, a generator's symbol, a symbol from the web, and a symbol whose
  file is gone meanwhile, is a folder now or cannot be opened keep the sheet's copy**, as
  before (the brief: "the netlist says what it says today, nothing ends"). For the file that
  cannot be read: the copy's line stays at netlists of one level and with the undo in
  memory; with whole netlists and the undo on disk it is in the first netlist and not in
  the second, as before the round. For a generator
  whose SCRIPT changed that means the card's own lag: the old line at the first netlist, the
  new one at the second; with netlists of one level only it is never taken.
- **C4: the command line's netlist (`xschem -n`, `xinit.c`) was not given the read**: it
  netlists right after it read the sheet.

## Gaps I know of

- VHDL and tEDAx are driven with the undo on disk (rows W1, W2: the first netlist after the
  save against a fresh read's); with the undo in memory by the reader's probe alone (`rd/`,
  cases `y_vhdl_inmem`, `y_verilog_inmem`, `y_spectre_inmem`, kept table), not by a row.
- The state in which nothing is read (a made symbol whose base would be read) is held by
  rows K1 and K2 with the undo on disk; with the undo in memory a made symbol does not stay
  in the list (measured in `l3_pass1.log` and by the reader's `pc1` rows `B`), so there is no
  row for it there.
- A sheet placed as a symbol inside another sheet placed as a symbol, whose own `type`
  changes: the outer one may be read while the list still holds the inner one's old copy
  (step 2 reads the sheets once, in the list's order). By reading; not driven; a Limit.
- The sentence of that state: the rows read the Tcl variable it is left in, not the place it
  is shown. Where it is shown was measured once by a probe on each of the three roads
  (`### Repair pass 2`, L3), off screen; no row holds it, and nobody looked at it on the
  user's own screen.
- The sentence names the base of the made copy as "saved elsewhere". Where that base is a
  sheet placed as a symbol and it is ANOTHER symbol that was saved (step 2 would read the
  base all the same, so nothing is read), the name is the right one and "saved elsewhere" is
  said of the wrong symbol. By reading; not driven.
- That a file which cannot be opened is not tried at every netlist is said from the code
  (the note on the copy); no row counts the tries.
- ASE-L's doors are not pressed in a session window; the simulator was not run.
- A generator whose script changed, a sheet placed as a symbol whose inner symbols changed, a
  file of the same name put earlier on the search path, a missing symbol of a sheet of file
  version 1.0: not cured, in the issue's Limits; none is driven (the generator suites of the
  family pass).
- The look card was run off screen at 1366x768 only (no dialog is involved).
- No run with the tree's allocation log (`xschemtest -d 3`), and valgrind (the reader ran it
  on the cut before the pass) was not repeated: the process's memory over 200 netlists that
  read a symbol again is in `### Repair pass 1`.
- On a system with no inode and no fine file time (a Windows build) the note falls back to
  size and whole seconds; not built there, not measured.

## Findings

### F1 MEDIUM (older, since issue 1909; CURED by the chosen option of card 2152): with a pattern in `xschem_libs`, ASE-L's search for a design variable looked at the bench alone

See "Today" and "The cause, seen" above and issue 2152. The card called it "low, not seen to
go wrong"; with a pattern in `xschem_libs` (three, or one that matches nothing) the list
walked no block at all, every time and without a word, so Find in design missed every use
of a variable below the bench. It needs `xschem_libs` to hold a pattern, which the tree's
workarea does not set. Nothing more to build; the papers of the card (its "Today") are what
is wrong.

### F2 LOW (older, not built, not on the card): `check_lib()` itself reads its argument after it has evaluated Tcl

Every caller now hands it a kept copy and row V2152-R2 fails when one does not. A copy
inside `check_lib()` would make the function safe for any caller in about three lines; the
card's chosen option names the caller's side ("as the netlist does"), so it was left.

### F3 HIGH (made by this item's first cut, found by the second reader as its F1; CURED in repair pass 1): a symbol read again went to the end of the sheet's list, and a block's definition was lost from the netlist

A cell placed under two symbols, one of them a primitive of the format (the tree's
`LCC_instances`): after a save of the block's sheet the netlist had no `module cmos_inv`,
without a word; with the undo in memory at every netlist, with the undo on disk at a netlist
with `-keep_symbols` after a netlist of one level. The symbol now keeps its place; rows T1
to T3 and S2, `### Repair pass 1`.

### F4 LOW (made by the first cut, the reader's F2; CURED in repair pass 1): a symbol file that is there and cannot be read, or is a folder now, took the instance out of the first netlist

The copy is kept now, as for a file that is gone; rows U1, U2.

### F5 LOW (older, beside the item, the reader's F5; NOT built): the flat SPICE netlist of the example `sr_flop` does not end

Defect card V-d2. Not run by me.

### F6 HIGH (two faces, one made by repair pass 1 and one by the first cut, found by the closing reading as its C1 a and b; CURED in repair pass 2): a sheet placed as a symbol kept the old pin order against the new definition

A cell placed as its sheet and as its symbol, the `.sym` saved elsewhere with its pins in
the other order: an instance line with two nets crossed, without a word (undo on disk: the
first netlist; undo in memory and netlists of one level: every netlist). `load_sym_def()`
asks the sheet's LIST for the cell's `.sym`. The sheets placed as symbols are now read after
the other symbols, and all of them whenever one was read; rows Y1 to Y5, `### Repair pass 2`.

### F7 MEDIUM (older, the closing reading's C1 c; NOT built): a cell placed ONLY as its sheet takes the saved `.sym`'s pin order one netlist late

Defect card V-d3 (recommended: build); a Limit of issue 2151.

### F8 HIGH (made by repair pass 1, found by the driver's question and my measurement in repair pass 2; CURED): the fresh read of the whole list in the made-symbol state lost a symbol the sheet holds embedded

Measured on pass 1's binary: after that read a file of the embedded symbol's name stood in
its place, in the netlist and in what the sheet would save. In that state nothing is read
again now, and one sentence says so; rows K1 (turned) and K2, card V-c5.

### F9 LOW-MEDIUM (older, beside the item, found while writing row Z7; NOT built): a redo after `u` and a whole netlist gives nothing

Measured on this build and on the code before the round, the same (`p3/redo.tcl`,
`p3/redo_now.log`, `p3/redo_base.log`; the tree's example `LCC_instances`, read only): an
edit, `u`, a redo: the edit is given again. An edit, `u`, a whole netlist, a redo: nothing
comes back, with the undo on disk and in memory alike. The netlist's own undo step takes the
redo away. Not this item's code. Defect card V-d5.

## What the driver must decide

1. Card 2152's text for the user: "Today" was wrong (F1). The cure built is the one chosen.
2. Whether issue 2152 gets a tip-of-the-day question now that it changes what a designer with
   a pattern in `xschem_libs` sees (the brief said none; none was added).
3. Open 1 goes to the user's page (recommendation: leave).
4. Where V-d2 goes (the flat netlist of `sr_flop`, older): the ledger or the user's page.
5. (Settled by ruling L3 in repair pass 2: in the made-symbol state nothing is read again and
   one sentence says so; card V-c5 puts it before the user.)
6. Where V-d3 goes (a cell placed only as its sheet, older, recommended: build), and V-d4
   (a `.sym` that places symbols, older, a far road).
7. `xschem reload_symbols` itself drops an embedded symbol for a file of its name (older; it
   is what pass 1's fallback called, and how F8 was made). Not looked at beyond that
   measurement; a card or the ledger, as you see fit.
8. Open card V-open-2 goes to the user's page (recommendation: build it in a next round):
   the operating-point annotation's own netlist enters the one state on every bench with a
   `schematic=` block, and there the item's answer (the saved symbol in the FIRST netlist)
   is not met.
9. Where V-d5 goes (a redo after `u` and a netlist gives nothing; older): the ledger or the
   user's page.

## Cards

The item's cards, all of them (this list is the one to take; repair pass 1 changed the words
of V-c3 and added V-d2; repair pass 2 changed V-c3 again and added V-c5 and V-d3; repair
pass 3 corrected V-c5 and V-d3 and added V-open-2, V-d4 and V-d5):

| card | kind | about | state |
|---|---|---|---|
| V-1 | look | a symbol corrected in a second terminal is in the first netlist after it (2151) | rehearsed as typed, off screen |
| V-open-1 | open | should a symbol that is read again be named? (2151, Open 1) | recommendation: leave |
| V-c1 | confirm | only a symbol whose file changed is read again | built |
| V-c2 | confirm | with `keep_symbols` set nothing is read again | built |
| V-c3 | confirm | what keeps the sheet's copy: embedded, a file gone / a folder / not readable, a generator's script, the web | built; words of pass 2 |
| V-c4 | confirm | the command line's netlist is as it was | not touched |
| V-open-2 | open | in the one state of V-c5, make the FIRST whole netlist right | recommendation: build it in a next round |
| V-c5 | confirm | in one state nothing is read again, the saved symbol is not in the first netlist, and one sentence says so and what to do (a copy made for `schematic=` still held, a symbol saved elsewhere) | built in pass 2 as ruled; made true on every road in pass 3 |
| V-d1 | defect, older, CURED | with a pattern in `xschem_libs` the search for a design variable looked at the bench alone (2152) | cured by the chosen option |
| V-d2 | defect, older, NOT built | the flat SPICE netlist of the example `sr_flop` does not end | recommended: look into it first |
| V-d3 | defect, older, NOT built | a cell placed ONLY as its sheet, its `.sym` saved elsewhere with another pin order: with the undo on disk the first whole netlist has the line against the new order | recommended: build |
| V-d4 | defect, older, NOT built | a plain `.sym` that places symbols keeps its old pins when a placed symbol's type is saved elsewhere as another one | recommended: with V-d3, or leave |
| V-d5 | defect, older, beside the item, NOT built | after `u` and a whole netlist a redo gives nothing | recommended: look into it |

The look card is in COMMON.md point 70's form: the start line is typed from the root of the
tree and carries `--norecent`; the scratch cells are made by lines a hand can type in a folder
of the user's own; nothing leans on a folder of the round, and no sheet is opened through a
link.

**Look V-1 (issue 2151): a symbol corrected in a second terminal is in the FIRST netlist after it.**
1. In a terminal, from the root of the tree: `mkdir -p ~/v11try1`, then these three, each on
   one line (a block's symbol whose format has a stray brace, the block's sheet, a bench that
   places the block):
   `printf '%s\n' 'v {xschem version=3.4.8RC file_version=1.3}' 'G {}' 'K {type=subcircuit' 'format="tcleval(@name @pinlist @symname m=@m\})"' 'template="name=x1 m=1"}' 'V {}' 'S {}' 'E {}' 'L 4 -30 -20 30 -20 {}' 'L 4 -30 20 30 20 {}' 'L 4 -30 -20 -30 20 {}' 'L 4 30 -20 30 20 {}' 'B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}' 'B 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}' > ~/v11try1/blk_v.sym`
   `printf '%s\n' 'v {xschem version=3.4.8RC file_version=1.3}' 'G {}' 'K {}' 'V {}' 'S {}' 'E {}' 'C {devices/iopin} -200 0 0 0 {name=p1 lab=A}' 'C {devices/iopin} -200 40 0 0 {name=p2 lab=B}' 'C {devices/res} 0 0 0 0 {name=R1 value=1k m=1}' 'C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=A}' 'C {devices/lab_pin} 0 30 0 0 {name=l2 lab=B}' > ~/v11try1/blk_v.sch`
   `printf '%s\n' 'v {xschem version=3.4.8RC file_version=1.3}' 'G {}' 'K {}' 'V {}' 'S {}' 'E {}' "C {$HOME/v11try1/blk_v.sym} 300 200 0 0 {name=x1 m=1}" 'C {devices/lab_pin} 260 200 0 0 {name=la1 lab=A}' 'C {devices/lab_pin} 340 200 0 0 {name=lb1 lab=B}' > ~/v11try1/top_v.sch`
   Start: `./sky130A/run.sh ~/v11try1/top_v.sch --norecent --netlist_path ~/v11try1/nl`.
2. With the pointer in the drawing, key `n`. No box comes up. The status line says
   `The netlist lacks block blk_v: stray { or } in its format (see the Command window)`.
3. In a second terminal, on one line (the symbol corrected and saved elsewhere; it prints
   nothing):
   `sed -i 's/tcleval(@name @pinlist @symname m=@m..)/@name @pinlist @symname/' ~/v11try1/blk_v.sym`
4. In xschem, with the pointer in the drawing, key `n` ONCE. In the second terminal:
   `grep -n '^x1\|subckt' ~/v11try1/nl/top_v.spice`.
   To see: `2:**.subckt top_v`, `3:x1 A B blk_v`, `9:.subckt blk_v A B` (before the round:
   `3:x1 A B blk_v m=` at this netlist, and `3:x1 A B blk_v` only after one more `n`).
   Nothing is said, and no box comes up.

Run as typed off screen at 1366x768 with the Tip of the day on, on this copy and on the code
of before the round: `reh/logs/a1366.txt`, `reh/logs/b1366.txt` (see "The user's form").

**Open card V-open-1 (issue 2151, Open 1): a symbol read again before a netlist is not named.**
Today: when a netlist reads a symbol again because its file was saved elsewhere, nothing is
said. So it was after the netlist's own read at its end, one netlist later.
- `leave` (recommended): as it is. The netlist is right.
- `say`: one line in the Command window naming the symbols read again. It would be said at
  every such netlist, ASE-L's `Netlist and Run` included. About an hour with its check.

**Open card V-open-2 (issue 2151): in the one state of card V-c5, make the FIRST whole
netlist right.**
Today (measured: the closing reading of repair pass 2, its findings A and B and its probes
`pd5`, `pd9`; rows Z1 to Z5): while a copy made for a `schematic=` attribute is held and a
symbol was saved elsewhere, no symbol is read again. With the undo on disk the first whole
netlist has the sheet's old lines against the saved definitions (`x1 NA NB blk`, `x2 NA NB
blk_alt` against `.subckt blk B A`, `.subckt blk_alt B A`), says the sentence, and the
second is right. With the undo in memory every netlist is the old one until File > Reload.
The state needs no ticked option: the operating-point annotation's own netlist leaves the
copy held (`pd9`: `keep_symbols` 0 before and after), on every bench with a `schematic=`
block.
- `leave`: as built. Nothing wrong is written silently; the designer is told to make the
  netlist a second time (disk) or to reload (memory).
- `drop the held copies before the netlist starts`: not built, not sized, not measured. The
  reader's sketch: at the door, take the held copies out of the sheet's list (the netlist
  makes them anew each time), then read the saved symbols in place as for any other sheet;
  the embedded symbols stay, because the list is not dropped. To look at first: what is
  linked to a held copy while it is held, and the annotation's own use of it.
Recommendation: build it in a next round, because the operating-point annotation enters the
state on every bench with a `schematic=` block.

**Confirm card V-c1 (issue 2151): only a symbol whose file changed is read again.** A netlist
looks at each symbol's file (one look, no read) and reads again only those whose file is no
longer the one the sheet read. Reading every symbol at every netlist was not built. The look
takes 0.29 ms for the 164 symbols of the workarea's sheet with the most devices.

**Confirm card V-c2 (issue 2151): with `keep_symbols` set nothing is read again.** The option
tells the netlist to keep the symbols it holds; a symbol saved elsewhere reaches the netlist
when the option is off, or when the sheet is read again. As before.

**Confirm card V-c3 (issue 2151): what keeps the sheet's copy.**
- An embedded symbol: it is the sheet's own.
- A symbol whose file is gone meanwhile, is a folder now, or is there and cannot be opened
  (no permission). At netlists of one level, and with the undo kept in memory, the copy's
  line stays, netlist after netlist. With whole netlists and the undo on disk the copy's
  line is in the FIRST netlist and not in the second, as before the round: the netlist's
  own read of the symbols for the walk down replaces the copy by the missing symbol. The
  saved symbol is read at the first netlist after its file can be read.
- A generator's symbol when its SCRIPT changed: for it the lag stays as it was before the
  round. The first netlist after the change has the old line, the second the new one; with
  netlists of one level only the changed script is never taken.
- A symbol from the web: as before.
A symbol that was missing when the sheet was read IS read once its file is there.

**Confirm card V-c4 (issue 2151): the command line's netlist is as it was.** `xschem -n` reads
the sheet and netlists at once; no read was added there.

**Confirm card V-c5 (issue 2151): in one state nothing is read again, the saved symbol is
NOT in the first netlist, and one sentence says so and what to do.**
The state: a block is placed with a `schematic=` attribute; a netlist that kept its symbols
was made, so the copy the netlist makes for that attribute is still held; and a symbol of
the sheet was saved elsewhere. A netlist keeps its symbols when `keep_symbols` is ticked,
AND when the operating-point annotation makes its own netlist (it asks for it without the
option): so the state is there on a bench with a `schematic=` block after that annotation.
In the state a netlist reads no symbol again and is the netlist of before the round:
- the undo on disk (the default), a whole netlist: the sheet's own lines as the sheet read
  them, against the definitions of the saved files; with a pin change the two do not fit
  (`x1 NA NB blk` against `.subckt blk B A`). The SECOND whole netlist is right. It says:
  `Symbol <file> was saved elsewhere and is NOT read again for this netlist: a copy of a
  symbol made for a schematic= attribute is still held from a netlist that kept its symbols.
  A whole netlist drops that copy, but that netlist itself can mix the sheet's lines with
  the saved definitions: make the whole netlist a second time and use the second.`
- the undo in memory: the old netlist, whole, at every netlist, until the sheet is read
  again. It says: `Symbol <file> was saved elsewhere and is NOT read again for this netlist:
  a copy of a symbol made for a schematic= attribute is still held from a netlist that kept
  its symbols, and with the undo buffer in memory it stays until the sheet is read again
  (File > Reload).`
- a netlist of one level: the sheet's old lines and the sentence, each time.
`<file>` is a symbol that WAS saved. Where the held copy's base is a sheet placed as a
symbol, the state is met when any symbol of the sheet was saved (that sheet would be read
with it). The sentence is in the Command window's pane; when that window is closed, or was
never opened, or there is no display, it is on stderr (closed: both).
Why nothing is read: the held copy could only be renewed by dropping all the sheet's
symbols, and that loses a symbol the sheet holds embedded (measured in repair pass 2: a
file of its name took its place, in the netlist and in what the sheet would save).
The other way, NOT built: read at once by dropping every symbol (repair pass 1 did), at
that price. A third way, the first netlist right without the price, is open card V-open-2.
To take this choice back: the test for the state in `netlist_reread_changed_symbols()`
(`src/save.c`) and rows K1, K2, Z1 to Z6.
A proof, not a look (a terminal, from the root of the tree):
`env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh --nogui test_netlist_reads_changed_symbols_2151`
ends `ALL PASS (45 checks)`; rows `V2151-K1`, `V2151-K2`, `V2151-Z1` to `V2151-Z5` and
`V2151-Z7` are this card (`V2151-Z6`, the closed Command window, needs a display: leave
`--nogui` out).

**Defect card V-d1 (issue 2152; older, since issue 1909; CURED by the option the user chose):
with a pattern in `xschem_libs`, ASE-L's search for a design variable looked at the bench
alone.** The card of issue 2152 said nothing had been seen to go wrong. Measured on the code
before the round: with a pattern in `xschem_libs` (the list of libraries the netlist leaves
out; three patterns, and one that matches no library) the list of sheets behind Find in
design held the bench and no block, so every use of a variable inside a block was missed,
without a word; the netlist was right. With the list
empty, as it is unless a designer sets it, the search was right. The copy the user chose
cures it: the search now walks the sheets the netlist writes. Nothing more to decide; the
card's "Today" should be read with this.
To confirm (a terminal, from the root of the tree):
`env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh --nogui test_hier_instances_lib_test_keeps_path_2152`
ends `ALL PASS (4 checks)`; row `V2152-B2` is the one that was red.

**Defect card V-d2 (older, beside the item, NOT built): the flat SPICE netlist of the example
`sr_flop` does not end.** Found by the second reader (`verify11_V.md`, F5), not by me and not
run by me. With the flat netlist switched on, a SPICE netlist of
`xschem_library/examples/sr_flop.sch` stands in `awk -f flatten.awk` at a full core: the
reader's run stood until its 400 s timeout on this copy, and was cut at a 45 s bound on the
code before the round, where it is the same (`/home/analog/gbs15/R11/Vv/p12/before.log`:
`FLAT start`, no `FLAT ended`, rc 124). The other 20 flat netlists of its run took under a
second each. The item touches neither the awk script nor the flat road.
Steps (the reader's `p12/p12_flat.tcl`; never without a `timeout` of its own): xschem off
screen; `xschem load <tree>/xschem_library/examples/sr_flop.sch`; `xschem set netlist_type
spice`; `set flat_netlist 1`; `xschem netlist -noalert`. To see: it does not come back.
Recommended: look into it first (a loop in `flatten.awk` on this sheet's shape, or only very
slow), then a card for the user if a designer can meet it.

**Defect card V-d3 (older, NOT built; recommended: build): a block placed ONLY as its sheet
takes its pin order one netlist late when the cell's `.sym` is saved elsewhere.** Found by
the closing reading of repair pass 1 (`verify11_Vc.md`, C1 face c), the same before the
round and now. A cell `blk` is placed on a bench as its sheet (`blk.sch`), not as its symbol;
a sheet placed so takes the order of its pins from the cell's `blk.sym`. That `.sym` is
saved elsewhere with its pins in the other order (B A for A B). The first whole netlist has
`x1 NA NB blk` against `.subckt blk B A`: two nets crossed, nothing said; the second netlist
is right. That is with the undo on disk. With the undo in memory every whole netlist stays
`x1 NA NB blk`, `.subckt blk A B` (old, whole, never the saved order), and at netlists of
one level the old line stays with either undo. Why the round's cure does not reach it: the `.sym` is not among the bench's
symbols, so no file the bench holds is another one and nothing is read again.
Steps (the reader's `Vv/c1/pc12.tcl`, copied as `c1/pc12.tcl`; my run after pass 2:
`c1/pc12_pass2.log`): a scratch library with `blk.sch` (pins A, B) and `blk.sym` (A, B); a
bench that places `blk.sch` alone; netlist (SPICE); write `blk.sym` with the pin lines in
the order B, A; netlist; netlist.
What a cure would be (not built, not measured): note on a sheet placed as a symbol also what
its cell's `.sym` file was, and read the sheet again when that file is another one.

**Defect card V-d4 (older, NOT built; a far road): a plain `.sym` that PLACES symbols keeps
its old pins when a placed symbol's TYPE is saved elsewhere as another one.** Found by the
closing reading of repair pass 2 (its E2, probe `pd7` rows `CSYM`; my run: `c2/pd7_now.log`),
the same before the round and now. A symbol `box.sym` whose two pins are placed pin symbols
(`pp.sym`, type `iopin`); a bench that places `box.sym` and `pp.sym`; `pp.sym` is saved
elsewhere with type `label`. A fresh xschem: `x1 box`, `.subckt box`. Here, undo on disk:
the first whole netlist has `x1 NA NB box` against `.subckt box`, the second is right; at
netlists of one level, and with the undo in memory: `x1 NA NB box` at every netlist. Why:
the loader asks the sheet's list for the type of every symbol a symbol FILE places, as for
a sheet placed as a symbol, and the second step of the read takes only names that end in
`.sch`. What a cure would be (not built, not measured): the second step also takes the
symbols whose file places symbols. Recommended: with V-d3, or leave (a placed pin symbol's
type seldom changes).

**Defect card V-d5 (older, beside the item, NOT built): after `u` and a whole netlist, a
redo gives nothing.** Found while writing row Z7; the same on the code before the round
(`p3/redo_base.log`) and now (`p3/redo_now.log`), with the undo on disk and in memory.
Steps (probe `p3/redo.tcl`; by hand: change a property of an instance, key `u`, key `n`,
then the redo key): the change does not come back. Without the netlist between, it does.
Why (by reading only): the netlist takes an undo step of its own and gives it back, and
taking a step drops what a redo would give. Recommended: look into it (the netlist's step
could leave the redo alone); the item does not touch it.

## Join

- **`src/token.c` is not touched.** The read is ONE line in the `netlist` arm of
  `src/scheduler.c`, the line right before `netlist_unworked_begin(keep_symbols || internal);`,
  and ONE line in `handle_key_press()` of `src/callback.c`, right before
  `netlist_unworked_begin(0);`. Item J's eight lines are in `netlist_unworked_end()` of
  `src/token.c` (a call of `ase::ui::netlist_written`): no line is shared, and the order holds
  (the read, issue 1989's begin, the driver, the selection back, issue 1989's end with J's
  call).
- **Item U** (issues 2149, 2150; `format_part_wrapper()` and the element printers in
  `src/token.c`): not touched. Row A1 of my suite expects `x1 A B blk_close` for the corrected
  format `@name @pinlist @symname`, which U does not change; row A0 does not read the instance
  line of the stray-brace format (U's ground).
- **Item A** (issue 2096; `save_tell_other_tabs()`, the level's note `sch_saved_elsewhere` in
  `src/save.c`): A's record is about a SHEET's file saved from another tab that shows the same
  file. Mine is about a SYMBOL's file and reads what the file is on the disk, so it also sees
  another program; it reads nothing of A's record and writes none. `load_sym_def()` and the
  new function (right after `link_symbols_to_instances()`, before the line
  `static int load_as_is = 0;`) are in the same file as A's functions and share no line with
  them. The new function calls `backup_stat_nsec()` (issue 1980, static in `src/save.c`), which
  is why it stands in that file.
- **`src/xschem.h`**: three fields at the END of `xSymbol`, one prototype after
  `extern void remove_symbols(void);`. A unit that adds a field to `xSymbol` meets mine there.
- **`tests/run_regression.tcl`**: my two lines stand after `"headless/test_calc_meas_expr_arg_2145"`
  in both lists; any order among the round's lines is fine, `test_no_untitled_litter` last.
- **`src/startup_quiz_bank.tcl`**: my question stands before the comment `# Issue 2095 (a topic
  of its own).`; its topic `Netlist and saved symbols` is used by no other question. Its proof
  quotes three pieces that are mine alone:
  `backup_stat_nsec(&buf) == xctx->sym[j].file_nsec) continue;` (`src/save.c`; changed in
  repair pass 1, the line it quoted before is gone) and `netlist_reread_changed_symbols();`
  in `src/scheduler.c` and in `src/callback.c`.
- **Row P3 of `test_vhdl_component_index_1611`** reads every `check_lib(1,` line of
  `src/spice_netlist.c`: it still finds three, named `i`, `sym_i`, `i`; the row is unchanged
  and passes.
- A unit that adds a NEW `check_lib(` call must hand it a variable, or row V2152-R2 is red.
- A unit that makes a symbol record by another road than `load_sym_def()` or `copy_symbol()`
  must start `file_path` at NULL (both do).
- From the second reading, what a merged function must keep: in the `netlist` arm the call
  stands AFTER `keep_symbols` is set from `-keep_symbols` and after `netlist_sel_keep()`,
  before `netlist_unworked_begin()`; in `load_sym_def()` the path is copied before `sympath`
  is used again and `file_path` is started on EVERY road (the list is grown without being
  cleared).
- From repair pass 1: `netlist_reread_changed_symbols()` leans on two things other units could
  change. `load_sym_def()` must go on appending ONE record at the list's end (the function
  checks the count and stops if it is not so). What `load_sym_def()` reads of the list is
  `get_sym_type()`, for a sheet placed as a symbol: a unit that changes where
  `get_sym_type()` looks, or the test at the head of `align_sch_pins_with_sym()` (now
  `sch_placed_as_symbol()`), changes the two steps of the read (`### Repair pass 2`);
  `remove_symbol()` on the LAST entry must go on moving nothing. A unit that makes
  `match_symbol()` or the drivers pick a symbol by something else than "the first of the
  list with the name" should read rows T1 to T3.

## Runs

The runs on the LAST state are in `### Repair pass 2` ("The suites after the last change").
The runs of repair pass 1 are in its section (their logs are now in `sweep4/`; my first
suite had 33, 35 and 35 checks then). What follows is the sweep of the whole list on three
arms on the cut BEFORE pass 1 (the build of 12:03:24; its logs are now in `sweep3/`); my
first suite had 26, 28 and 28 checks then.

All through `tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private` (the
display arm on a private Xvfb with openbox), one suite at a time, each start behind the guard
(`/home/analog/gbs15/R11/V/run_all.sh`; one verdict line per suite in `fam_nogui.txt`,
`fam_display.txt`, `fam_logdir.txt`, the logs `suite_<arm>_<suite>.log` beside them). The
whole list ran after the build of 12:03:24 (`build10.log`), on the code and the suite text of
that cut: `--nogui` from 12:03:30 to 12:07:11, the display arm to 12:12:40, `--logdir`
to 12:16:05. The figures are the suites' check counts; every run in the table ended `PASS` but
the four named.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_netlist_reads_changed_symbols_2151` (new) | 26 | 28 | 28 |
| `test_hier_instances_lib_test_keeps_path_2152` (new) | 4 | 4 | 4 |
| `test_ase_find_var_1909` | 184 | 296 | 303 |
| `test_netlist_block_definition_said_2091` | 18 | 20 | 20 |
| `test_vhdl_component_index_1611` | 18 | 18 | 18 |
| `test_one_level_netlist_says_it_2094` | 15 | 25 | 25 |
| `test_netlist_keeps_selection_1923` | 146 | 159 | 159 |
| `test_netlist_holds_window_1924` | 17 | 133 | 133 |
| `test_ase_netlist_display` | 5 | 6 | 6 |
| `test_netlist_or_save_gives_up_a_move_2028` | 847 | 844 | 844 |
| `test_generator_name_no_tail_2093` | 4 | 4 | 4 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 614 | 699 | 699 |
| `test_ase_saved_results_1705` | 79 | 92 | not run |
| `test_registered_banner_1626` | 10 | 10 | not run |
| `test_ase_simchoice_1395` | 31 | 31 | not run |
| `test_fluid_capture_1817` | ALL PASS | ALL PASS | not run |
| `test_no_untitled_litter` | 21 | 21 | 21 |
| `test_undo_link_symbols` | 57 | 57 | not run |
| `test_mem_undo_header_1914` | 20 | 20 | not run |
| `test_upstream_memsafety_port` | 13 | 13 | not run |
| `test_typeless_symbol_1603` | 9 | 9 | not run |
| `test_generator_shell_1610` | 18 | 18 | not run |
| `test_netlist_unworked_line_said_1989` | 19 | 26 | not run |
| `test_netlist_device_line_said_2012` | 14 | 15 | not run |
| `test_netlist_value_question_mark_said_2092` | 15 | 17 | not run |
| `test_netlist_log` | ALL PASS | ALL PASS | not run |
| `test_traversal_flag_leak` | self-skip (needs a display) | 11 | not run |
| `test_perform_action_reset_symbol` | ALL PASS | ALL PASS | not run |
| `test_placement_preview_doors` | 210 | 212 | not run |
| `test_in_hand_given_up_when_sheet_replaced_1996` | 17 | 35 | not run |
| `test_selflog_grep_guard` | 391 | 391 | not run |
| `test_annot_declutter_1244` | no result (not registered on this arm) | 134 | not run |
| `test_op_annot` | 486 | 493 | not run |
| `test_select_label_text_1904` | self-skip (needs a display) | 12 | not run |
| `test_sod_take_back_1903` | self-skip (needs a display) | 35 | not run |
| `test_netlist_last_token_wrapper_2149` | 19 | 19 | not run |
| `test_verilog_generator_name_2150` | 4 | 4 | not run |
| `test_save_asks_after_another_tabs_save_2096` | 4 | 73 | not run |

- The nine rows after mine are the brief's family; then the fences of COMMON.md points 15,
  47 and 55; then the suites a grep of `tests/` found for
  the functions I changed (`load_sym_def`, `copy_symbol`, `remove_symbol`, `remove_symbols`,
  `link_symbols_to_instances`, `check_lib`, `hier_instances_expands`, `netlist_sel_keep`,
  `netlist_unworked_begin`, `reload_symbols`, `keep_symbols`) and the suites of the two
  committed units beside me (2096, 2149, 2150).
- Not `PASS`, none of them on an arm the suite is registered for: `test_annot_declutter_1244`
  without a display reports nothing (it is in `dcases` alone); `test_traversal_flag_leak`,
  `test_select_label_text_1904` and `test_sod_take_back_1903` skip themselves without a
  display.
- `skip:` lines of my suites: one, on `--nogui`: `V2151-F1 V2151-F2 ... (no display on this
  arm: no second tab)`; both rows ran on the display arm and on `--logdir`. The 2152 suite has
  none.
- Two whole passes of the same list on the three arms ran before this one. The first, before
  two changes of the C code (the list of symbols made for a `schematic` attribute; the file's
  note with inode and fine time): all green but `test_startup_quiz` on `--nogui`, row A9,
  once: my question was 280 letters long where 240 are allowed. It was shortened (227);
  green since. Those logs are in `sweep1/`. The second, on the build of 11:39:14, before the
  read of a symbol whose file was not there (row M1): all green, with the counts of this
  table but my first suite's (25, 27, 27); its logs are in `sweep2/`, and `last/` and
  `last2/` hold reruns of my suites and four others after a suite's text and a comment
  changed.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `info complete` of `src/startup_quiz_bank.tcl`: 1. `make -C src -q`: nothing to build.
- The full regression was not run (the driver's).

## Files changed (`git status --short`, 14 lines)

     M src/actions.c
     M src/callback.c
     M src/in_memory_undo.c
     M src/save.c
     M src/scheduler.c
     M src/spice_netlist.c
     M src/startup_quiz_bank.tcl
     M src/xschem.h
     M tests/run_regression.tcl
    ?? doc/claude/issues/2151-a-symbol-saved-elsewhere-is-read-again-before-the-sheets-netlist-starts.md
    ?? doc/claude/issues/2152-the-library-test-behind-the-search-for-a-design-variable-keeps-a-copy-of-the-path.md
    ?? doc/claude/left_1915_batch/receipts/R11-V-fix.md
    ?? tests/headless/test_hier_instances_lib_test_keeps_path_2152.tcl
    ?? tests/headless/test_netlist_reads_changed_symbols_2151.tcl

`NUMBERING.md`, `TEST_LESSONS.md`, `CLAUDE.md` and `src/token.c` are not touched.

## The waits, the time, what is left behind

Repair pass 3:

- Started 15:23:09 by `date`; the last run ended 15:39:23 and the papers closed at 15:40:00 (16
  of the 50 minutes). The guard never made me wait (0 s; `guard_waits.txt` is still empty).
  One process tree at a time, each start behind the guard and niced; serial `make`; no
  `kill`, `pkill` or `killall`; no run was stopped early; none stood. No flat netlist.
- Order of the pass: the rulings and the report read; the new rows written; the suite run
  on the binary that was still pass 2's (`p3/pass2bin_*.log`: the reds); the change;
  `build18.log`; the suite; the reader's probes and valgrind, my suites, the family on
  `--nogui` (`pass3_runs.sh`); four comment lines and `build19.log` with the object
  compared, my suites again, the suite under valgrind, the two list checks
  (`pass3_tail.sh`); row Z7 and the suite on the three arms and under valgrind once more.
- The closing reader's probes `pd3`, `pd5`, `pd7`, `pd9` and its `hx.tcl` and `go.sh` were
  copied into `/home/analog/gbs15/R11/V/c2/` with their one `source` line and the guard's
  log pointed at my folder; nothing was written into `/home/analog/gbs15/R11/Vv/`. Their
  work folders are removed, the logs stay (`c2/*_now.log`). Kept beside them: the sources
  as built (`save.c.pass3`, `in_memory_undo.c.pass3`), build18's object (`p3/save.o.build18`).
- Every symbol or sheet written, replaced or saved was a scratch file under my folder or
  the suite's scratch folder. The probe `p3/redo.tcl` loads the tree's example
  `LCC_instances.sch`, changes a property in memory, and saves nothing (`git status --short`
  of the copy is 14 lines after it, as before).
- The base copy `/home/analog/g11o` was only run from (its binary, through `XSCHEM=`, from
  my copy's folder): `git status --short` there has no line.

Repair pass 2:

- Started 14:10:41 by `date`; the second whole run ended 14:46:01, the two display probes of
  the sentence 14:47:48, and the papers of the pass closed at 14:48:23 (37 of the 65
  minutes). The guard never made me wait (0 s; `guard_waits.txt` is still empty). One process
  tree at a time, each start behind the guard and niced; serial `make`.
- Builds of the pass: `build14.log` (14:15:45, the repair), `build15_pass1_savec.log` (pass
  1's `src/save.c` in on purpose, for the red run of the new rows), `build16.log` (14:18:05,
  the repaired file back), `build17.log` (14:33:58, where the sentence goes when no Command
  window is up: the last build). `save.c` alone was compiled each time.
- Every run of the pass was made twice: once on the build of 14:18:05 (logs in `sweep5/` and
  `first_run_pass2/`) and once more, whole, after the last build; the figures in `### Repair
  pass 2` are of the second.
- The long runs went as one background shell each (`pass2_runs.sh`: my suites, the quiz and
  the stamp suite, both readers' probes, valgrind, then the list of 40 on the display arm;
  `pass2_tail.sh`: the base, the quiz again, the rest of the closing reader's probes, the
  memory probe); while one ran I started nothing else and wrote papers. Two waits on a
  verdict file start nothing. No `kill`, `pkill` or `killall`; no run was stopped early;
  none stood. No flat netlist was run.
- The closing reader's probes were copied into `/home/analog/gbs15/R11/V/c1/` (`h.tcl`,
  `pc1` to `pc4`, `pc6`, `pc8` to `pc12` as far as they were run, with the one `source` line
  pointed at my copy; `go.sh` is mine of pass 1 with that folder in it); nothing was written
  into `/home/analog/gbs15/R11/Vv/`. Their work folders are removed, the logs stay. My own
  measurement of L3 is `probes/l3_embed.tcl` with `l3_pass1.log`; `probes/l3_disp.tcl` and
  `probes/l3_ciw.tcl` are that probe with a last line that says where the sentence went
  (logs `c1/l3_disp_now.log`, `c1/l3_ciw_now.log`). Every symbol or sheet that
  was written, touched, replaced or saved was a scratch copy under my folder or under the
  suite's scratch folder (row K2 saves its scratch bench to a scratch file); no file of the
  tree was.
- Kept sources: `save.c.pass1` (what the closing reader read), `save.c.pass2` (what is in
  the tree now; `cmp` says so).

Repair pass 1:

- Started 13:08:02 by `date`; the papers of the pass closed at 13:33:35 (25 of the about 75
  minutes). The guard never made me wait in the pass either (0 s; `guard_waits.txt` is still
  empty). One process tree at a time, each start behind the guard and niced; serial `make`.
- Builds of the pass: `build11.log` (13:14:42, everything: a comment in `src/xschem.h`
  changed), `build12_old_savec.log` (the `src/save.c` of before the pass, in on purpose for
  the red run of the new rows), `build13.log` (13:19:08, the repaired file back; `cmp`
  against the kept copy `save.c.pass1` says so). The reader's `p11`, `p13` and `p10` ran on
  the build of 13:14:42, which is of the same `src/save.c` as the last one; `p2`, `p6`,
  valgrind, the look and every suite ran on the last build.
- The long runs of the pass went as one background shell each (`pass1_runs.sh`: my suites on
  three arms, the quiz and the stamp suite, the base, `p2`, `p6`, then the list of 40 on the
  display arm; `rd/go.sh` for `p10`; the valgrind pair); while one ran I started nothing
  else. One wait on a verdict file (`until grep ...; do sleep 5; done`) starts nothing.
  No `kill`, `pkill` or `killall`; no run was stopped early; none stood. No flat netlist was
  run.
- The reader's probes were copied into `/home/analog/gbs15/R11/V/rd/` (`h.tcl`,
  `p2_reread.tcl`, `p10_touch.tcl`, `p11_lcc.tcl`, `p13_spice_prim.tcl`, `p6_mem.tcl`, with
  the one `source` line pointed at my copy; `go.sh` is the reader's with my folder in it);
  nothing was written into `/home/analog/gbs15/R11/Vv/`. Their work folders (scratch copies
  of the tree's examples and devices) are removed; the logs, the kept netlists
  (`rd/keep_p2_after/`), `rd/p2_table.md` and the scripts stay. Every symbol or sheet that
  was written, touched or replaced was a scratch copy under my folder or under the suite's
  scratch folder; no file of the tree was.
- In the tree, beside the 14 lines of `git status --short`: the fence
  `test_no_untitled_litter` writes the gitignored log
  `tests/headless/results/test_statusmsg_hold_0248.log` when it runs (the reader says the
  same of its runs); nothing else.

The first pass:

- Started 11:03:57 by `date`; the papers closed at 12:17:13 (73 of the 100 minutes). The guard never made me wait
  (0 s: no HOLD came, the load stayed under 14; `guard_waits.txt` is empty). Every build,
  suite, probe and xschem start went through
  `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, one process tree at
  a time, serial `make`. The probes that could grow ran under `ulimit -v 4194304` and a
  `timeout`; the time probes (twelve netlists of two sheets of the tree) and the first runs
  of my suites ran under a `timeout` alone.
- About my own runs: the two long passes ran as one background shell each, a loop of single
  suites; while they ran I started nothing else and wrote papers. Two waits of mine on a
  verdict file (`until grep ...; do sleep 5; done`) were moved to the background by the
  harness: they start nothing and signal nothing. Once a second copy of the 2152 suite
  slipped into a chain of probes (one more guarded run, its output thrown away). No run stood
  at a dialog.
- No `kill`, `pkill` or `killall` was run and no run was stopped early (COMMON.md, point 77).
- Two temporary lines were in the C code for an A/B on one binary and are out again: a
  switch read from the environment in the first cut of the read (for the time), and the old
  call put back in `hier_instances_expands()` (for row V2152-B2). Neither is in the tree:
  `grep TEMPORARY src/*.c` finds nothing, and the last four builds are after both.
- Nothing was started on the user's screen. Nothing was written outside `/home/analog/g11v`
  and `/home/analog/gbs15/R11/V/`. `/home/analog/g11o` was only run and read (`git status
  --short` there: nothing); `/home/analog/gbs15/R10/X/reh/` was only read (its rig was copied).
  No older tree was built. Nothing is committed.
- In `/home/analog/gbs15/R11/V/` (about 5 MB): `probes/` (the time probes, `keep_virtual.tcl`,
  `drawcount.tcl`, `hilight.tcl`), `redtree/` (the 2152 suite beside the C sources of before the change, for
  rows R1 and R2 and the debug text), `reh/` (the rehearsal's scripts, the copy of the
  settings copy `home0` of item X's rehearsal, `logs/a1366.txt`, `logs/b1366.txt`), the logs
  named above, `sweep1/`, `sweep2/`, `sweep3/`, `last/`, `last2/`, `rd/`, `run_all.sh`,
  `mk_runs.py`, `final_receipt.py`, `pass1_runs.sh`, `pass1_tail.sh`, `pass1_section.md`,
  `save.c.before_pass1`, `save.c.pass1`, `add_rows*.py`,
  `cards_draft.md`. The throwaway homes are removed.
