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
- Nothing in `src/move.c`. No Tcl file, so no tip-of-the-day question: a designer sees nothing
  new, the program stays up where it ended.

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

The rows green on the code before are controls and say so: P1 (two pins of one name are one
net), B1 (the import-style sheet's nets as loaded), B8 and B9 (the first device moved along
its own row: no extraction met a box there), B12 to B14 (`xschem rotate`, `xschem flip`,
`xschem copy_objects` of a wired device: alive before and after).

## What I ran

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
sheets of `xschem_library/` (their symbols are found without it). NOT swept: the same with
the words `kissing stretch`, which the session log writes for the user's own `m` (see F1);
that form was driven on the seven sheets (608 moves, below) and by rows B10 and B15.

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

## What is left

The builder was told to commit and hand back at 12:51 on 25 December; the work goes on on
another machine. Not done here:

- The whole regression (not run in this batch, on the user's word).
- The sweep with the words `kissing stretch` over every sheet (queued, not started).
- The kept single-move probe with `kissing stretch` on the 229 sheets (queued, not started).
- Stock's own move (`fluid_editing` 0) with `orthogonal_wiring` 1 on the tree before
  (waiting at the lock at the hand-back; with `orthogonal_wiring` 0: 200 of 200 alive). By
  reading, the passes that read the nets between `place_moved_wire()` and
  `check_collapsing_objects()` are all behind `fluid_editing`.
- After the last build (three lines of a comment in `instcheck()`; `netlist.o` has the same
  checksum before and after) and the last edit of the suite (five lines of its head comment)
  the family was started once more on three arms; its verdicts are in the builder's report
  as far as they had come in.
- A real pointer on a private display: the key `m`, a drag, rotate and flip of a device in
  hand. Rows B10 and B15 give the pointer's events to `xschem callback` in a child with no
  display; B12 to B14 use the commands.
