# R15-N1: with no display, a move, a copy or a turn in place of more than 800 things ends the program (issue 2361)

Built in `/home/analog/g15n1` (a linked copy at `15cf96128`), no commit. The files as they
stood are in `/home/analog/gbs15/R15/N1/p1/before/`, the change in `N1/p1/pass.diff`, the
probes, scripts and outputs in `N1/p1/n1/`. The diagnosis this item was built from is the
driver's `diag15_O1.md`.

## The red, once, with no emergency copy

The suite's child (801 resistors, all picked, `xschem move_objects 20 0`) on the binary as it
stood (md5 `8a69fd09fe80`), under gdb with the fault held back from the program (`handle
SIGSEGV SIGBUS SIGABRT SIGFPE stop nopass`), no display, an own scratch HOME, stdin from
`/dev/null`, a `timeout`, behind the guard (`n1/red.sh`, `n1/red/out.txt`):

    SHEET 801 devices
    START move picked 801
    Thread 1 "xschem" received signal SIGSEGV, Segmentation fault.
    #0  XCopyArea () from libX11.so.6
    #1  draw_selection_impl ()
    #2  move_objects ()
    #3  xschem_cmds_m ()
    #4  xschem ()
    p (long)display  =  0

The output holds no `FATAL` and no `EMERGENCY` line: xschem's handler never ran. No other
run of an unrepaired binary was made.

## The cure

| file | lines | what |
|---|---|---|
| `src/move.c`, `draw_selection_impl()` | +4 -1 | the shortcut's condition begins with `has_x &&` (three lines of comment) |
| `src/draw.c`, `MyXCopyArea()` | +1 | `if(!has_x) return;` right before the X call |
| `src/draw.c`, `MyXCopyAreaDouble()` | +1 | the same |
| `tests/run_regression.tcl` | +2 | the suite in both lists |

**Kept in the two helpers without a display**: everything above the X call. In
`MyXCopyArea()` that is the note of which tab's drawing the canvas holds
(`sel_note_paste()`); in `MyXCopyAreaDouble()` the footprint measure of a styled selection
(`sel_fp_add()`, which returns before any copy while a measure runs) and the same note. Both
are the tree's own bookkeeping in memory and call nothing of X (read: `sel_note_paste()`
returns at once for the main window, the only one there is without a display). Keeping them
means the test stands at ONE place in each helper and nothing above it moves.

**With a display nothing a designer sees differs**: the three changes are three tests of
`has_x` and the diff has nothing else in `src/`; the suites below on the display arm say the
same. `has_x` is 1 on a display with ONE exception, which this receipt first missed (see
"After the second reading" below): the highlight relay's windowless scratch load.

The repaired binary: md5 `b2fc491b096b` (`make -C src`, rc 0).

## The family, with no display and on a private display

`n1/fam.tcl` makes its own sheet and, for each door: the pick, the door's line, the sheet
saved; Undo, saved; Redo, saved; Undo again. `n1/fam.sh` runs it once with no display (under
gdb with the fault held back, so that a door that still faulted would write no emergency
copy) and once on a private display (`tests/headless/gated_xschem.sh`), and compares the
saved sheets of the two runs byte by byte. The sheets are in `n1/fam/<config>/nd` and `dp`.

| config | no display | private display | the saved sheets of the two runs |
|---|---|---|---|
| 801 resistors, all picked | 8 doors made, exited normally, no signal | 8 doors made | 26 equal, 0 differ |
| 2000 resistors, all picked | the same | the same | 26 equal, 0 differ |
| 400 resistors with a wire each, the resistors picked (with their wires: 800 things) | the same | the same | 26 equal, 0 differ |
| 401 resistors with a wire each, the resistors picked (802 things) | the same | the same | 26 equal, 0 differ |

The doors, each made in every config (its return code 0, Undo 0, Redo 0): Control-M's line
`xschem move_objects 20 0 stretch`; the plain drag's line `xschem move_objects 20 0 kissing
stretch` (the key `m` writes the same line, by the diagnosis; given once); the move without
its wires `xschem move_objects 20 0`; a copy `xschem copy_objects 20 0` (twice as many
devices); a turn in place `xschem rotate_in_place` (the turn word 1); a flip in place
`xschem flip_in_place` (the flip word 1); a cut and a paste `xschem cut ; xschem paste 40 40`
(the things 40 right and 40 down). No door faulted after the cure, so no other X call had to
be fenced. The eighth door, a delete `xschem delete`, ran with NOTHING picked in all four
configs (`START delete picked 0`: the one Undo after the cut and the paste had left the sheet
empty), so it showed nothing; it is driven with a selection below. Of the 26 files compared in
a config, 25 are saved sheets and one is xschem's own `~` copy of the last.

## The suite

`tests/headless/test_large_move_no_display_2361.tcl`, registered in both lists of
`tests/run_regression.tcl`. Its child is started with `--nogui` and with DISPLAY taken out
of its environment, so it has no display on every arm. 8 checks: for 801 and for 800 (the
control), the child's exit status 0 with no FATAL line and every line carried out; the
sheet after the move (each resistor 20 to the right), after the copy (twice as many, the
copies 20 further), after the turn in place (the picked turned once, where they stood).

## The runs (the repaired binary, every start behind the guard, a private display where one is meant)

| suite | arm | verdict |
|---|---|---|
| `test_large_move_no_display_2361` | no display | PASS, 8 checks |
| `test_large_move_no_display_2361` | display | PASS, 8 checks |
| `test_large_move_no_display_2361` | `--logdir` | PASS, 8 checks |
| `test_startup_quiz` | no display | PASS, 841 checks |
| `test_home_isolation` (row G2 reads the new launcher) | no display | PASS, 123 checks |
| `test_audit_classifier` | no display | PASS, 75 checks |
| `test_snprintf_fmt_1608` | no display | PASS, 48 checks |
| `test_a_drag_never_changes_the_nets_unsaid_2352` | no display / display | PASS, 27 / 37 checks |
| `test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355` | no display / display | PASS, 29 / 32 checks |
| `test_a_waiting_move_takes_the_wires_of_its_pick_2357` | no display / display | PASS, 44 / 54 checks |
| `test_grid_toggle_sel_gc` | display | PASS, 10 checks |
| `test_op_annot` | display | PASS, 493 checks |
| `test_selection_look_pixels` | display | PASS, 201 checks |
| `test_selection_look_plumbing` | display | PASS, 29 checks |
| the movers list (`B/p5l/movers_reg_k3.txt`, 118 suites) | `--logdir` | 117 PASS; `test_placement_wire_gate` skips itself on that arm by its own word (it asks for `--nogui`) and is PASS there, 189 checks |

`tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`. `check_lists.tcl` on this copy:
no double entry, `test_no_untitled_litter` last in both lists, no stray entry.

The verdict lines are in `n1/runs1.verdict`, `n1/runs_movers.verdict` and `n1/fences.verdict`,
each run's output in `n1/fam_<suite>_<arm>.out`.

## After the second reading

The reading (`/home/analog/gbs15/driver/read15_N1.md`) holds the build with four small things.
No file of `src/` is changed for them; the records are in `/home/analog/gbs15/R15/N1/p2/`.

**1. The suite names every row where a child died.** As it stood, a child that died made
row A red and then ended the SUITE: row B read `move.sch`, which the dead child never saved,
with no `catch`. Now `sheet` reads the saved file behind a `catch` and gives a sentence in
the place of the figures (`NO SHEET: the child with 801 did not save move.sch`), so the row
fails under its own name and the rows after it are run. Shown with two copies of the suite
(`p2/n2/dead_before.tcl`, `dead_after.tcl`: the suite as it stood and as it stands, each with
`if {$N > 800} { exit 3 }` after the child's first START line and the tree's `scratch.tcl`
named by its path), on the repaired binary, no display, their scratch folder in `p2/n2`:

| copy | rows | the end |
|---|---|---|
| as it stood | 1 FAIL (A801), then `couldn't open ".../n801/move.sch"` | no `RESULT:` line, no control |
| as it stands | 4 FAIL by name (A801: status 3; B801, C801, D801: `NO SHEET: ...`), 4 ok (the control, A800 to D800) | `RESULT: 4 FAILED (4 passed)`, no `OVERALL: ok` |

The suite itself afterwards: PASS, 8 checks, on the three arms (no display, display,
`--logdir`); `issue_stamp.tcl` ok (0 problems); `check_lists.tcl` as before.

**2. A real red of the suite** leaves what a fault leaves anyone: the child is an xschem
like any other, so xschem's own handler writes its emergency copy of the child's sheet. Left
as it is and said in the issue's Limits. Read, not measured.

**3. The delete, with a selection** (`p2/n2/famd.tcl`, `famd.sh`): the family's four sheets,
no display (under gdb with the fault held back) against a private display, the saved sheets
compared byte by byte (`p2/n2/famd/<config>/nd`, `dp`).

| sheet | picked | after the delete, Undo, Redo (devices/wires) | no display | display | the files of the two runs |
|---|---|---|---|---|---|
| 801 resistors | all, 801 | 0/0, 801/0, 0/0 | made, exited normally | made | 5 equal, 0 differ |
| 2000 resistors | all, 2000 | 0/0, 2000/0, 0/0 | the same | the same | 5 equal, 0 differ |
| 400 resistors with a wire each | all, 800 | 0/0, 400/400, 0/0 | the same | the same | 8 equal, 0 differ (both picks) |
| | the resistors, 400 | 0/400, 400/400, 0/400 | the same | the same | |
| 401 resistors with a wire each | all, 802 | 0/0, 401/401, 0/0 | the same | the same | 8 equal, 0 differ (both picks) |
| | the resistors, 401 | 0/401, 401/401, 0/401 | the same | the same | |

(The files: the sheet as made and three a pick, and xschem's own `~` copy of the last.) The
second reading drove a delete of 820 mixed things and of 953 things one level down: made on
both arms, the sheets equal.

**4. `has_x` with a display.** It is 0 for the length of the windowless scratch load of
`net_hilight_relay_reconcile()` (`src/hilight.c`), by which a highlight is relayed between
two windows two or more levels apart. None of the three places is reached there: by reading,
that context has no window and no saved picture; and the second reading drove it once,
upward through one scratch load, with a breakpoint on each of the three places: none reached.
(A helper reached in that stretch would now make its note and not the copy; none is.)
Not driven: the relay downward, and through more than one scratch load. The comments in
`src/` say nothing that this makes untrue (`only where there is a display`; `no display, no
X call`) and stand.

What the second reading drove beyond the build, for the record: 820 texts, lines, boxes, net
labels, wires alone, a mix, and the mix one level down (953), the doors made and the saved
sheets equal on both arms; with no display the keys' own road with 820 resistors, where the
two helpers were not reached.

## Cards

1. **The family's no-display leg ran under gdb too**, with the fault held back, though the
   binary was repaired: a door that still faulted would otherwise have written an emergency
   copy.
2. **401 resistors with a wire each beside the brief's 400**: 400 and their wires are 800
   things, the count that went through before; 401 are 802, over it.
3. **The suite's turn in place picks the first N by name**, not everything: after the copy
   the sheet holds twice as many, and the control must stay at 800 picked.
4. **The plain drag's line and the key `m`'s line are one line** (`... kissing stretch`, by
   the diagnosis): given once.

## Not driven

By the build: other kinds of things than resistors and wires, and a sheet below the top
level (both driven by the second reading, above); the other callers of the two helpers one
by one with no display; Windows; counts other than 800 and 801 (the suite) and 802 and 2000
(the family). By nobody: the highlight relay downward or through more than one scratch load
on a display; the graph's snap with no display; a real red of the suite outside gdb.
