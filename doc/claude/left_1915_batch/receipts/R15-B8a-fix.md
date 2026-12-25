# R15-B8a — issue 2392: a pin with no name ended the program (the connected move on the seven imported sheets)

Builder's receipt, 25 December 2026. Tree cut from `396cca1f1`. Issue file:
`doc/claude/issues/2392-a-pin-with-no-name-ended-the-program.md`. Suite:
`tests/headless/test_pin_with_no_name_2392.tcl` (registered in `hcases` and `dcases`).
Records (probes, logs, verdict lines): `/home/analog/gbs15/R15/B8/a/`.

## The functions and files changed or added

- `instcheck()` (`src/netlist.c`): one line of the pass-through loop, and its `dbg()` line.
- `hilight_net_pin_mismatches()` (`src/hilight.c`): one line, and its `dbg()` line.
- `net_name()` (`src/token.c`): one line.
- NEW `tests/headless/test_pin_with_no_name_2392.tcl`; `tests/run_regression.tcl` (one line in
  each list, before `test_no_untitled_litter`).
- Papers: the issue file, `doc/claude/issues/NUMBERING.md` (2392 taken ahead of the pointer),
  `doc/claude/WIRING.md` (§7, item 25), `doc/claude/TEST_LESSONS.md` (§4, two bullets), this receipt.
- On top, in a second commit (the section "The second commit" below): `verilog_block_netlist()`
  (`src/verilog_netlist.c`); `vhdl_block_netlist()`, `global_vhdl_netlist()` and the new static
  `pin_dir_or_inout()` (`src/vhdl_netlist.c`); the new `no_dir_msg()` (`src/netlist.c`, declared
  in `src/xschem.h`); the suite, the issue file, `doc/claude/WIRING.md` and this receipt.
- Nothing in `src/move.c`. No Tcl file. No tip-of-the-day question: nothing new for a designer
  to do or to find. Where the program ended it stays up, and the one new sentence (a pin with
  no direction is written as `inout`) is met only on a symbol whose pin was drawn with no
  `dir=`, in the Verilog and VHDL netlists of a whole hierarchy; it names its own cure.

## What the user saw, and why

`xschem select instance <i> ; xschem move_objects 10 0 stretch` (and `m` with the pointer) on
any of the seven sheets of `xschem_library/viewdraw_import/xschem_lib` ended xschem with
`FATAL: signal 11`, `while editing: <cell>`.

The backtrace on the tree before, under gdb (line numbers as of `396cca1f1`, from a debug
build of the same source made outside the tree):

    #0 __strcmp_avx2
    #1 instcheck (n=5, p=0) at netlist.c:1512        pin_name = 0x0, other_pin = ""
    #2 name_attached_inst_to_net (k=5) at netlist.c:1146
    #3 wirecheck (k=5)   #4 set_unnamed_net (i=5)   #5 name_unlabeled_nets ()
    #6 prepare_netlist_structs (for_netl=0)
    #7 fluid_shove_connected_wire (orthogonal_wiring=1) at move.c:10883
    #8 move_objects (what=1, merge=0, ...)   #9 xschem_cmds_m

1. **The fault** is in `instcheck()`: the name of pin `p` is copied with `my_strdup()`, which
   leaves NULL for an empty value, and the loop compares every other pin's name with it. It is
   entered for a symbol that `find_pass_through_symbols()` marks (two pins of one name; two
   empty names count) and for a shorted instance. Stock code since commit `68bf5e464`
   (10 October 2022, the netlister's rewrite for pass-through symbols).
2. **What these sheets have**: their symbols (`nmos.sym`, `pmos.sym`, `nm.sym`, `pm.sym`,
   `dti_gen_inv.sym`, `dti_gen_tx.sym`) draw every pin twice on the pin layer, a point with
   `name=` at the stub's end and a box with `{}` two units inside on the same row or column.
3. **How a move gets there** (a watchpoint on the wire under gdb, `who1_ffqx1.out`):
   `place_moved_wire()` lays a wire stretched along its own line anew and leaves the old
   record with no length at the moved pin; `check_collapsing_objects()` drops it only after
   the fluid passes, and the first of them to read the nets is
   `fluid_shove_connected_wire()` (a pure-axis move with `orthogonal_wiring`, which the
   Cadence key file sets); `touch()` (clip.c) answers yes for a wire of no length and any
   point of its row. At the hit the wire was `2170 -1020 2170 -1020` and the pin a bare box
   of ANOTHER device at `2058 -1020`. (`connect_by_kissing()` was not called by this form of
   the command; an earlier draft of these papers named it, wrongly.)
4. **Stock**: three of the seven sheets (`dti_gen_inv`, `nand2x1`, `nor2x1`) hold a wire that
   runs over a bare box as they are loaded: there the tree before ends at `xschem netlist`, at
   a highlight, at `xschem instance_pins`, with any settings. Stock xschem's own move, with
   `fluid_editing` 0: on the other four sheets every device moved four ways with its wires
   following, the nets read after each move: 200 of 200 alive on the tree before (no pass of
   stock's move reads the nets while the stubs have no length). With stock settings and
   `fluid_editing` 1 (this tree's default) and `orthogonal_wiring` 0: no move met the pin
   either. With the user's settings: 208 of the 304 moves of the folder's sheets met it.

## What changed

`instcheck()`: `if(shorted_inst || (pin_name && !strcmp(other_pin, pin_name)))`. A pin with no
name is the twin of no pin; a shorted instance joins every pin (the old line compared the name
of pin `p` with itself there). `hilight_net_pin_mismatches()`: a pin with no name is passed
over (`lab` is NULL for it). `net_name()`: a pin with no name has no twin to take a net from
(`pinname` is NULL for it); it is reported unconnected.

## The family

- **The same reading of a pin's name** (`my_strdup()` of `get_tok_value(..., "name", 0)` and a
  use that takes it for a string): five places in `src/`. Cured: the three above. Already
  guarded: `check_sym_pins()`-side duplicate check in `src/actions.c` (`if(!nm || !nm[0])`),
  `attach_labels_to_inst()` (the copy goes to `my_strcat()`, which takes a NULL, and to `dbg()`).
- **The move and its passes**: every call of `strcmp`, `strncmp`, `strstr`, `strlen`,
  `strchr`, `strpbrk` and `atoi` in `src/move.c` was listed and each one whose argument is a
  net name, a label, a type or a pin's net was read: all test the pointer first (the
  `!pn || !pn[0]` form). No guard was missing there; the move only reaches the netlister's.
- **The doors**: `instcheck()` is under `prepare_netlist_structs()`, which every reader of the
  nets calls; the cure is at that one place. Rows drive: the netlist, a highlight, the
  pin-mismatch highlight, the list of nets, the move by the command, by the key `m` and the
  pointer's events, a drag by the pointer, undo and redo, `xschem rotate`, `xschem flip`,
  `xschem copy_objects`.

## The rows, and how each was seen red

(This section is the first commit's: 33 checks. The suite as it stands has 42; what was added
and turned, and how each new row was seen red, is in "The second commit" below.)

Suite `test_pin_with_no_name_2392`: every row that can end the program starts a second
xschem and reads how it ended. Red three ways:

- on the copy's binary BEFORE `make` (the source cured, the binary still the old one):
  `RESULT: 25 FAILED (7 passed)` (`red2_oldbinary_nogui.log`);
- a copy of the suite given to the BEFORE tree's own `run_suites.sh --nogui`:
  `RESULT: 26 FAILED (7 passed)` (`red_BEFORE_nogui.log`): rows A1 to A5, N1, S1, H1, K1,
  B2 to B7, B10, B15, B11, M1 to M7 each `signal 11 after ...` in the row's own words (M1:
  ``signal 11 after `device 1 one grid right` ``; M2, M5, M7: before the first step, at the
  sheet's own nets), and Z (the children's emergency folders, under the suite's folder);
  green there: the controls P1, B1, B8, B9, B12, B13, B14;
- the mutants below.

Mutants, each ONE line of ONE function changed, built outside the tree and given to the suite
on the arm with no display (`mut_*.log`):

| mutant | red rows |
|---|---|
| the code before (the old binary; the BEFORE tree) | A1 to A5, N1, S1, H1, K1, B2 to B7, B10, B15, B11, M1 to M7, Z |
| `instcheck()`: a pin with no name reads as the empty name (two bare pins become twins) | A4, N1 |
| `instcheck()`: `shorted_inst ||` taken out | S1 |
| `hilight_net_pin_mismatches()`: `lab &&` taken out | A3, H1 (signal 11) |
| `net_name()`: `pinname &&` taken out | K1 (signal 11) |

The rows green on the code before are controls: P1 (two pins of one name are one net), B1
(the import-style sheet's nets as loaded), B8 and B9 (the first device moved along its own
row: no extraction met a box there), B12 to B14 (`xschem rotate`, `xschem flip`,
`xschem copy_objects` of a wired device: alive before and after). In the first commit only
P1 and B1 said `(control)` in their sentence; since the second commit every one does, and
the copy row that proves something is a new one (below).

## What I ran

(The first commit's runs. The runs on the tree as it stands are in "The second commit".)

Every start through the guard and the lock, `nice -n 15 ionice -c 3`, no display of the
user's (`env -u DISPLAY`, `AUDIT_DISPLAY=private`), `TMPDIR` under my own temp folder.

- The new suite alone, three arms: `--nogui`, the display, `--logdir`:
  `RESULT: ALL PASS (33 checks)` on each. It ran fourth in a list of 21 suites given to one
  start of `run_suites.sh` (a used test home) on each arm.
- The family, one start of `run_suites.sh` per arm, 21 suites:
  `test_typeless_symbol_1603` (it reads `instcheck()`'s text), `test_hash_label_crash_0156`,
  `test_own_hilight_stays_1918`, `test_pin_with_no_name_2392`, `test_snprintf_fmt_1608`,
  `test_upstream_memsafety_port`, `test_vhdl_component_index_1611`,
  `test_ev_precision_bound_1606`, `test_ase_unnamed_net`, `test_wire_split`,
  `test_modify_symbol_pins`, `test_fluid_capture_1817`, `test_suite_watchdog_1403`,
  `test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`, `test_selflog_grep_guard`,
  `test_registered_banner_1626`, `test_ase_saved_results_1705`, `test_audit_classifier`,
  `test_no_untitled_litter`: `RESULT: 21/21 runs passed` on `--nogui`, on the display and on
  `--logdir`. The `skip:` lines are other suites' (row N2 of `test_typeless_symbol_1603` and
  rows D1 to D4 want the persistent dev display; G1 of `test_no_untitled_litter` runs only
  under `tests/run_regression.tcl`).
- NOT run: the whole regression (the user's word for this batch).
- `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`;
  `tclsh /home/analog/gbs15/R15/check_lists.tcl`: both lists end at
  `test_no_untitled_litter`, no entry twice, no stray line.

## The sweep (acceptance) and the single-move probe

**The sweep.** Every `.sch` under `xschem_library/` (182) and `sky130A/xschem_libs/` (139), a
copy of each; every instance that has a pin and whose symbol is found, selected and moved one
grid right, left, up and down with `xschem move_objects <dx> <dy> stretch`, a fresh load
before each move (before each device on the sheets of more than 300 instances), under gdb, so
that a death would stop at its line and write nothing:

| arm | sheets | instances with a pin | moves | raised an error | starts that died |
|---|---|---|---|---|---|
| the user's settings, no display | 321 | 9,310 of 13,398 | 37,240 | 0 | 0 of 4 |
| stock settings, no display | 321 | 9,309 | 37,236 | 0 | 0 of 3 |
| the user's settings on a private display with the whole key file, the 139 sheets of `sky130A/xschem_libs` | 139 | 6,307 of 6,845 | 25,228 | 0 | 0 of 7 |

The third arm is there because with no display the workarea's key file stops at its first
`bind`: 1,948 instances of 122 sky130 sheets had no symbol in the first two arms (and 1,256
of `show_all_syms` under `xschem_library/`, in every arm). Not swept on the display: the 182
sheets of `xschem_library/` (their symbols are found without it). Not swept in the first
commit: the same with the words `kissing stretch`, which the session log writes for the
user's own `m` (see F1). That sweep has been run since on all three arms: no death, no error
(the figures and the records are in "The second commit").

**The seven sheets.** The kept single-move probe (`d2.tcl`, the folders' names changed; 49
steps a sheet, through `gated_xschem.sh` on a private display), which the tree before could
not hold: 343 steps, each made its move, 0 errors. With the user's settings no step leaves a
new slanted wire; with stock settings 165 of 343 do (stock's stretch, `orthogonal_wiring`
0). Undo gives back the bytes of the sheet as loaded in 0 of 343 steps with either settings
(the batch's known class; not looked into). The netlist of these sheets is the same text
after every step, so it cannot say whether a pin came off its net; a second probe
(`seven_nets.tcl`: every device with a pin, four ways, the NAMED pins grouped by net before
and after) can:

| words of the move | settings | moves | the named pins' groups differ after | a new slanted wire |
|---|---|---|---|---|
| `stretch` (the brief's, the kept probe's) | the user's | 304 | 144 | 0 |
| `stretch` | stock | 304 | 142 | 168 |
| `kissing stretch` (the user's own `m`) | the user's | 304 | 0 | 0 |
| `kissing stretch` | stock | 304 | 0 | 148 |

With `stretch` alone the pin that comes off is one that sits directly ON another device's
pin with no wire between (on `invx1`: the source of `nm` on the pin of `vss`): the word takes
along the wires that END on the moved pins and nothing else. The same on a fixture of two
devices pin on pin, with symbols whose pins all have names and with `fluid_editing` 0: it is
the command's form, not these sheets and not this cure. With `kissing` the move lays the wire
(`80 -30 90 -30` on the fixture) and the groups hold. Finding F1.

**Every other sheet against the tree before** (the kept single-move probe, the user's
settings, a record of each tree; `d2u_before1.out`, `d2u_mine.out`, `d2u_cmp1.txt`): 222
sheets (the kept list's 229 less the seven), 8,733 steps in both records. Steps whose moved
sheet differs: 0. Netlist differs: 0. Undone sheet differs: 0. Redone sheet differs: 0. A
move one tree makes and the other does not: 0. (Both trees: a new slanted wire in 232
steps, undo not the sheet as loaded in 974, redo not the moved sheet in 1: the cards of
issues 2393 and 2394 and the batch's known class.)

## Choices I made that the card does not spell out

1. Two pins with no name are TWO nets (the other reading: one net, as two pins of one name
   are). Reason: nothing nobody wrote is joined; on the imported transistors one net would
   short drain, gate and source wherever wires cross their boxes. Issue file, Open 2.
2. The pin-mismatch highlight passes a pin with no name over (the other reading: it differs
   from every net). Issue file, Open 3.
3. The bare pin of an ignored instance is reported unconnected (`__UNCONNECTED_PIN__<n>`), as a
   named pin with no twin is.
4. `touch()` is NOT changed (issue file, Open 1; finding F2).
5. Rows start their second xschem with `::XSCHEM_TMP_DIR` under the suite's folder, so a red
   run keeps its emergency folders there and none in `/tmp`.

## Findings beside the item (not built; how to see each)

- **F1. The kept probe's move is not the user's own.** `xschem move_objects <dx> <dy> stretch`
  takes along the wires that end on the moved pins; the user's `m` (Cadence key file) also
  arms `connect_by_kissing()` and is logged as `kissing stretch`. With `stretch` alone a pin
  that sits on another device's pin comes off its net (144 of 304 moves on the seven
  sheets); with `kissing stretch` none does (0 of 304). The figures of the cards of issues
  2393 and 2394 were taken with `stretch` alone. See: `sn_user.out`, `snk_user.out`,
  `oc_kiss_*.out`, `ock_kiss_*.out` in the records.
- **F2. During a move's end the nets are read with a wire of no length on the sheet**, and
  `touch()` joins such a wire with every pin of its row inside the hash square (seen: 112
  units apart; `who1_ffqx1.out`, `c2_ffqx1_hits.out`). The names the fluid passes compare
  there can be wider than the copper. Issue file, Open 1; `doc/claude/WIRING.md` §7 item 25.
- **F3. The netlist line of a device shows one net for all its pins with no name** (issue
  file, Limits). See: row A1 of the suite.
- **F4. Undo after a connected move on the seven sheets never gives back the bytes as
  loaded** (343 of 343 steps; the batch's known class).
- **F5. `src/util.c` does not compile at `-O0`**: `program_file()` calls `realpath()` with no
  declaration unless the fortify headers supply it (`-O2` does). Seen while making a debug
  build outside the tree.
- **F6. The engine's own line** `fluid_editing INVARIANT (P1): N instance pin(s) changed net
  partition after move -- possible disconnect` was written 160 times in the 304 moves of the
  seven sheets with `stretch` alone (the user's settings): it says what F1 says, and the
  move is carried out all the same.

## The join

- `tests/run_regression.tcl`: one line in each list, `"headless/test_pin_with_no_name_2392" \`,
  before `"headless/test_no_untitled_litter"]`.
- `doc/claude/WIRING.md`: §7, a new item numbered 25 after item 24 (issue 2390's). If items b
  and c add an item 25 of their own, this one takes the next number; its text names no other.
- `doc/claude/issues/NUMBERING.md`: one bullet for 2392 before the pointer line; the pointer
  stays at 2377.
- `doc/claude/TEST_LESSONS.md`: two bullets at the end of §4.
- `src/netlist.c`, `src/hilight.c`, `src/token.c`: no other item of the batch names them.

## The second commit: a pin with no direction, the user's words in the rows, what is measured now

The first commit was read by a second reader on another machine (an AWS host; the trees made
anew there at the same commits). Its records are in `/home/analog/gbs15/R15/B8/a/read/`; this
commit's own are in `/home/analog/gbs15/R15/B8/a/repair/`. Every figure of this section was
measured on that host.

### What the reader measured on the first commit (its records, by name)

- **The sweep with the words of the key `m`** (`xschem move_objects <dx> <dy> kissing stretch`),
  every sheet, every device with a pin, four ways, under gdb: the user's settings, no display:
  321 sheets, 37,240 moves, 0 errors, 0 deaths (`swk_user.*`); stock, no display: 37,236 moves,
  0 and 0 (`swk_stock.*`); the user's settings on a private display with the whole key file,
  the 139 sky130 sheets: 25,228 moves, 0 and 0 (`swkd_user.*`).
- **The kept single-move probe with `kissing stretch`** against the tree before, the 222
  sheets that tree survives: the user's settings 8,733 steps, stock 8,722: moved sheet,
  netlist, undone and redone sheet differ in 0 steps, and no move is made by one tree alone
  (`d2k_{after,before}.out`, `d2ks_{after,before}.out`).
- **A pin off its net on the seven sheets** (every pin by position grouped by its net, 304
  moves; `rn{k,s}_{user,stock}_{after,before}.out`): with `kissing stretch` 0 of 304, the
  user's settings and stock. With `stretch` alone 144 and 142 of 304, and that is OLDER than
  this issue: on every move the tree before survives the groups are the same in the two
  trees (96 of 96 and 200 of 200).
- **The tree before, `fluid_editing` 0, the words of the key `m`**: 32 of 200 moves ended the
  program at the move itself, with `orthogonal_wiring` 0 and with 1 (`rnk_stock_before.skip`,
  `rnfo_k_before.skip`); with `stretch` alone none did. The cured tree: 304 of 304 alive.
- **The doors with a pointer on a private display** (the key `m` and a click, a drag, `c`, a
  turn and a mirror in hand and in place, select all and `m`; `u` and `Shift-U` after each),
  one device on each of three imported sheets: alive at every one (`ptr_invx1.out`,
  `ptr_ffqx1.out`, `ptr_nand2.out`).
- **Rotate, flip, copy and a move with the device turned or mirrored in hand, by the command,
  every device of the seven sheets** (76 devices; `ops_user_{before,after}.out`): the cured
  tree alive at all 456 steps; turned in hand: named pins as loaded 76 of 76, a new slanted
  wire at 16; mirrored in hand: 76 of 76, a new slanted wire at 4. The tree before, on the 50
  devices of the four sheets it loads alive: `xschem rotate` and `xschem flip` in place never
  ended it; a copy did at 14, the turn in hand at 18, the mirror in hand at 22.
- **`touch()` and a wire of no length**: no move found where it takes a pin off its net or
  ends the program (the moves above read by net group, 4,040 more on the 182 sheets of
  `xschem_library/`, 380 two-move sequences, fixtures with every pin on one row;
  `hunt_k_after.out`, `two_user_after.out`, `r14_after.out`). It stays stock.
- **Found by that reader, and cured in this commit**: the Verilog netlist of the whole
  hierarchy ended the program on a pin with no `dir=` (`g1_after.xout`).

### What the designer saw, and why

`verilog_block_netlist()` copies each pin's `dir` with `my_strdup()`, which leaves NULL for an
empty value, and handed it to `strcmp()`: signal 11 at `xschem netlist` with the Verilog
format on any sheet that holds a symbol of type subcircuit with such a pin. Older than the
first commit (seen under gdb on the tree before, on a symbol whose pins are named A and B:
`see_before_nodir.xout`; and on the first commit: `see_7253301e5.xout`). The VHDL back end
tested the pointer and wrote `A : <NULL> std_logic` (three places).

### What changed

- `verilog_block_netlist()`: a pin with no `dir=` gets `inout` before the comparisons.
- `vhdl_block_netlist()` (the entity's ports and the component's) and `global_vhdl_netlist()`
  (the component's): the direction printed is `pin_dir_or_inout()`'s: the pin's own, or `inout`.
- `no_dir_msg()` says one sentence a symbol into the netlist's info text (`statusmsg(str, 2)`,
  nothing on the status line, the netlist's error not set), from `verilog_block_netlist()`
  and from `vhdl_block_netlist()` where the block's own ports are declared:
  `Symbol nodir.sym: 2 pins with no direction, written as inout (the first: A). Give each pin dir=in, dir=out or dir=inout.`
  (copied from a run; `see_new2.xout`).
- Every other reader of a pin's `dir` in `src/*.c` was read (`dir_grep.txt`): none hands a
  NULL on. `hash_inst_pin()` says `missing all or name or dir attributes on pin` below the top
  level; `sym_vs_sch_pins()` says `No direction given for pin`; `create_sch_from_sym()` leaves
  the pin out; `dir_literal()` and the pin viewer of `edit_property()` already read none as
  `inout`; `name_generics()`, `set_inst_node()`, `set_lab_or_pin_inst_attr()`, `pin_reorient()`
  and `attach_labels_to_inst()` compare the empty string. `src/check.c` and the SPICE, Spectre
  and tEDAx back ends read no pin's `dir`.

### The same bytes where every pin has a direction

Twelve sheets of the tree (`0_examples_top`, `TwoStageAmp`, `doublepin`, `mos_power_ampli`,
`poweramp_xyce`, `test_lm324`, `bf`, `ram_tb`, `and3_ngspice`, `flip_flop_ngspice`,
`tb_diff_amp`, `pcb_test1`), five formats, three ways (this level alone, the whole
hierarchy, the whole hierarchy with `flat_netlist` 1), read from each tree with nothing
saved, under gdb (`g2r.tcl`; `g2r_before.out`, `g2r_after.out`, the texts in
`keep_g2r_before/`, `keep_g2r_after/`): 180 of 180 netlists the same bytes in the two trees
(the tree's path, the netlist folder and the working folder taken out), and the info text
of none holds the new sentence.

### Rows (the suite has 42 checks)

- D1 to D4 (new): a symbol whose two pins have no `dir=` (with no name either; named A and
  B), the Verilog and the VHDL netlist of the whole hierarchy, each in a second xschem: how
  it ended, the directions the ports are declared with, no `<NULL>`, one sentence in the info
  text naming the symbol, the pin and `inout`. D5v, D5h (new, controls): pins with `dir=in`
  and `dir=out` are declared as given and nothing is said.
- The four scripted moves of A5, B2 to B9, B11 and M1 to M7 use the words of the key `m`
  (`kissing stretch`); M1 to M7 make every move with those words and again with `stretch`
  alone.
- B8, B9, B12, B13 say `(control)`. The copy on the import-style sheet is now B14c
  `(control)`; B14 (new) is a copy of the third device of `dti_28hc_6p5t_40_ffqx1.sch`, where
  the tree before ends at the first reading of the nets after the copy.
- T1, T2 (new): that device turned, and mirrored, in hand during a connected move: the
  program lives, the turn or mirror is made, every named pin is on the net it was loaded on.
  They do not read the wires' shape.

How each was seen red (the arm with no display):

| the binary | verdict | red rows |
|---|---|---|
| the tree before, a copy of the suite through its own `run_suites.sh` (`red_BEFORE_nogui.log`) | `33 FAILED (9 passed)` | every row but the nine controls P1, D5v, D5h, B1, B8, B9, B12, B13, B14c. D3: ``signal 11 after `the verilog netlist of the whole hierarchy` ``; D4: `{A <NULL>} {B <NULL>}`; D1, D2: signal 11 in the item's own cause; B14: ``signal 11 after `the nets after the copy` ``; T1, T2: ``signal 11 after `the move` `` |
| the first commit's binary, before `make` (`red_7253301e5_nogui.log`) | 6 red | D1, D3 (signal 11 at the Verilog netlist), D2, D4 (`<NULL>`), Z (the two children's emergency folders, under the suite's folder), and D5v by a fault of the ROW as first written (it did not read the form the written Verilog declares a port in; corrected before the build) |
| mutant: the `inout` of `verilog_block_netlist()` taken out (`mut_m5_verilog_no_guard.log`) | 3 red | D1, D3 (signal 11), Z |
| mutant: `pin_dir_or_inout()` gives `<NULL>` again (`mut_m6_vhdl_no_guard.log`) | 2 red | D2, D4 |
| mutant: `no_dir_msg()` says nothing (`mut_m7_no_sentence.log`) | 4 red | D1 to D4 |

The mutants are one changed line of one file each, built outside the tree and linked with
the copy's own objects.

### The join, for this commit

`src/verilog_netlist.c`, `src/vhdl_netlist.c`: no other item of the batch names them.
`src/netlist.c`: one new function before `sym_vs_sch_pins()`; `src/xschem.h`: one `extern`
line after `sym_vs_sch_pins`'s. `doc/claude/TEST_LESSONS.md`: one more bullet at the end of
§4, after the first commit's two. `doc/claude/WIRING.md`: ten lines more inside item 25 of
§7. `tests/run_regression.tcl` and `NUMBERING.md` are not changed by this commit.

## What is left

- The whole regression (not run in this batch, on the user's word).
- A turn or a mirror in hand during a move leaves a new slanted wire on some devices of the
  seven sheets (the figures above); the wiring passes' matter (issues 2393, 2394), to be
  measured again on the join.
- A real pointer was driven by the second reader on three of the seven sheets at 1920x1080;
  not on the other four, not at 1366x768.
- The kept two-move probe (`d3.tcl`) was not run on this item; two moves in a row were read
  by net group on the seven sheets only.
