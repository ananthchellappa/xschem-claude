# R15 item B, part 5: a move that takes its wires along by Control-M, by the Edit menu or by a typed line changes the nets and says nothing; a click sweeps wires of no length (issue 2355)

Builder's receipt, 18 December 2026. Copy `/home/analog/g15k2`, at the driver's commit of
issue 2352 (`48dbe08cf`), which is "the code before" of every measure below: its binary is
kept as `/home/analog/gbs15/R15/B/p5/keep/xschem.before` (md5 `09eebdcd42a9`, run with the
copy's Tcl). Nothing is committed. My folder: `/home/analog/gbs15/R15/B/p5/` (probes, logs,
runners); every start went behind the guard, niced, one process tree at a time, on a private
display; real keys and a real pointer only there. The user's words for the round: "We just
want to fail safe." The choices below are the driver's (the brief's) and mine; none is the
user's ruling.

## What is built

Files changed: `src/move.c`, `tests/run_regression.tcl`, `src/startup_quiz_bank.tcl`,
`doc/claude/WIRING.md`, `doc/claude/TEST_LESSONS.md`,
`doc/claude/issues/2352-a-drag-that-would-change-the-nets-is-made-right-or-refused.md`.
New: `tests/headless/test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355.tcl`
(registered in both lists after issue 2352's suite),
`doc/claude/issues/2355-a-move-with-its-wires-never-changes-the-nets-unsaid.md`, this
receipt. Binary of the cure: md5 `c08271c5eac2` (`make -q -C src` 0; one compile line, 0
warnings).

1. **The three doors are asked** (`move_objects()` END): `enf_armed` is now
   `connect_by_kissing != 0 || stretch_select`, read at the END's entry. The gate, the
   snapshot, the restore and the status line's short form are issue 2352's, untouched.
2. **The gesture's own change is left out of the question**: `fluid_own_partition()` (new),
   called by `fluid_snapshot_partition()` for a move with `stretch_select` and no
   `connect_by_kissing`, writes `fluid_g.own_id` (new field, freed with the snapshot): the
   START's ids, and every moving pin that stands on a pin of what stays, with NO wire on that
   place, in a net of its own. `fluid_nets_changed()` reads `own_id` where there is one for
   its first answer (a pin off its net); the joins are asked as for the armed move.
3. **The sentence's ending for this door** (`fluid_move_said(said, nokiss)`):
   `Try a plain drag, or another distance, or move it without its wires (Edit > Move
   objects: the wires stay where they are)`. The armed move's ending is as it was.
4. **A move given up takes out its own press's wires** (`kiss_take_back()`):
   `wire_delete_compact(wire_doomed_kiss_stub, NULL)` in place of
   `check_collapsing_objects()`, and the selection counted again where a wire went
   (`rebuild_selected_array()`; see "My own fault" below). It serves a move's ABORT, the END
   that ends where it began, and a copy's ABORT.
5. Nothing is built for the two measures of the brief's fifth point.

## Measured first

### (a) What this gesture asks for by itself

It takes the wires on the pins along and adds none. A moving pin that stands on a staying
pin with no wire on that place leaves it: that one net change is the gesture's own (rows V5
and V6 of `tests/headless/test_drag_abort_backup_1716.tcl` hold as made a move that makes
it: the bench's block, whose right pin stands on a net label's pin, taken along by a
script's `stretch`; green before and after). Not the gesture's own: a pin on another net, two nets joined, a pin off
the wire it had.

### (b) The sweep by the three doors

Three benches (`tb_bandgap`, `bandgap_opamp`, `test_comparator`; scratch copies), the user's
settings and start line, a private display; each device and net label moved by each door by
up to four distances (toward its wires, away, across, both); the net of every pin read
before and after, and the same with the gesture's own change made. Probe
`/home/analog/gbs15/R15/B/p5/probes/swd.tcl`; logs `logs/swd_<bench>_before.txt` (924, 2604
and 6168 trial lines, each ending `END ok`) and `logs/swd_<bench>_after1.txt`; tally
`tally.py`, shapes `shapes.py`. The three doors gave the same figures in every line:

| of 3232 moves by a door (Control-M / the menu's entry / the typed line) | the code before | the cure |
|---|---|---|
| made, every pin on the net it had | 2411 | 2411 |
| made, a net changed, nothing said | 790 | 480 |
| of those: only the gesture's own change | 480 | 480 |
| of those: more than the gesture's own change | 310 | 0 |
| refused | 31 | 341 |

The 310 (the typed door; the others the same): a net label 294 (toward its wire 96, across
71, both 126, away 1), a resistor 8, a voltage source 8. Every one a pin off its net or its
wire; no join. The shapes: (A) a net label that stands on a device's pin where the drawn
wire starts too, moved along that wire: the wire's end goes with the label and the device's
pin is left with nothing; (B) a net label on its wire with a wire drawn on from it, moved
across: the label leaves its wire and the device's pin loses the net's name; (C) the 16
moves of devices of `test_comparator` whose pins stand on other devices' pins (the 8 of the
source with an own cut beside the other split).

A first tally of mine, read while the third bench still ran, had 3210, 3208 and 3208 trials
and 305 for the last line; the figures above are the whole sweep's (a lesson in
`doc/claude/TEST_LESSONS.md`).

### (c) The registered suites that move by these doors

Three searches with `/usr/bin/grep` over `tests/`: a `move_objects ... stretch` line with no
`kissing` on it, the Control-M key, the menu's command.

**My first search was short.** Its pattern (`move_objects[^];]*stretch`) stops at a bracket
and missed the suites whose helper builds the line as
`xschem move_objects {*}[lrange $args 1 end] stretch`. It gave 19 registered suites
(`logs/c_reg.txt`), all green on the cure on both arms (38 of 38, `logs/A1.txt`), and I took
that for "no row of another suite holds such a move". The suites of the family and the
other fluid suites then showed one that the list did not hold. Searched again
(`move_objects.*stretch`, the lines with `kissing` dropped; `logs/c2_stretch_nokiss.txt`):
17 suites type such a line, 3 of them not on the first list
(`test_label_ride_net_1831`, `test_move_rail_tail_1825`, `test_rectangle_line_2251`). And
every suite that holds the word `stretch` or the Control-M key at all, 123 files
(`logs/c_wide_all.txt`), was run on the cure: the lists below.

**STOP at `tests/headless/test_label_ride_net_1831.tcl`: rows C2, C3, C7.1, C7.2.** They
are not changed. Each picks a WIRE whole (with the net labels on it) and moves it by the
suite's `mv nokiss dx dy`, which is `xschem move_objects dx dy stretch`:

| row | the scene | what the row holds as wanted | on the cure |
|---|---|---|---|
| C2 | a resistor, a wire from its pin P up with two labels `gnd`; the wire moved 60 20 | the labels at 60,-40 and 60,-80 (gone with the wire), the pin P on no net (`~`) | refused: the labels at 0,-60 and 0,-100, P on `gnd` |
| C3 | the same wire with one label, moved 60 0 onto the pin M of a second resistor | the label at 60,-60, P on no net, the second resistor's M on `gnd` | refused: the label at 0,-60, P on `gnd`, M on no net |
| C7.1, C7.2 | a rail of two wire pieces with a label on each, a wire that taps it to a resistor's pin P; the rail moved -40 0 (the pieces drawn in either order) | the labels at -40,-80 and -40,80, P on no net | refused: the labels at 0,-80 and 0,80, P on `N` |

What they hold is "a pin off the wire it had" by this door, which the brief's rule says is
not the gesture's own. The designer's other reading: the wire was picked and taken away, so
the parting is the designer's own. The plain drag makes such a move with a new wire from the
pin (issue 2352's suite, row M1). The suite is 4 FAILED on the cure on both arms; every
other suite of the lists is green (below).

The one net change that rows of another suite hold in a move they want made, and that the
cure leaves: the gesture's own (rows V5 and V6 of `test_drag_abort_backup_1716`). The armed ending of the
sentence is held by `test_fluid_capture_1817` (rows F4b, G2, G9) and by issue 2352's suite:
both green, their moves are armed.

## The suite, red first

`tests/headless/test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355.tcl`, the
arms `[no display | display | session log]`:

| binary | result |
|---|---|
| the code before (`09eebdcd42a9`) | **12 FAILED (5 passed) \| 15 FAILED (5 passed) \| 16 FAILED (6 passed)**: red R1 R2 R3 S1 S2 S3 S4 W2 K1 K2 U1 U2, with a display P1 P2 P3, with the log L1 |
| my first cure (`4214205cd548`) | 1 FAILED on each arm: K2 (my own fault, below) |
| the cure (`c08271c5eac2`) | **ALL PASS 17 \| 20 \| 22** (skips 2 \| 1 \| 0); at 1366x768: 20 \| 22 |

The rows were first run on the binary of before while the copy's own binary was still that
one, then on each build.

Rows: R1 to R3 the scene of the report (the block with its wires drawn top to bottom, 40
down) by each door: refused, every pin on its net, one refusal, the sheet as before,
`fluid_last_move_net_change` 1, the sentence with this door's ending. O1, O2 the gesture's
own change is made (a net label ON the block's right pin, the block moved 20 right by the
typed line and by Control-M; green before and after, as they must be). S1, S2 shape A; S3,
S4 shape B, with the suite's own devices. W1, W2 what the sentence names, driven. K1 one
click on a block whose press puts a short wire, with a wire of no length on a pin, one far
away and a line of no length on the sheet: all three stay, one thing is selected. K2 the
same by a drag out and back. U1, U2 the keys pressed next: after a refused
Control-M the Delete key takes the block alone, `u` brings it back, `u` again takes the
step of before the move, `U` gives it again; after the click the Delete key takes the block
alone and `u` gives the sheet of before the click with both wires of no length. P1, P2 the
scene of R by the real keys Control and m and by the menu's entry, real clicks; P3 the click
of K1 by a real pointer. L1, L2 in two processes: the session log's lines of a refused move
and of a made one by Control-M, given again in a fresh xschem (the log holds the move as one
line, `xschem move_objects 0 40 stretch`). Each row reads the net of every pin before and
after. No row for shape C (devices on devices' pins on a bench): the sweep holds it.

### Mutants (a scratch build of the copy's `src` in my folder; one change of `src/move.c` each; the suite with the session log, 22 checks)

| the change | rows that turn red |
|---|---|
| q1 the unarmed move is not asked | R1 R2 R3 S1 S2 S3 S4 W2 U1 L1 P1 P2 |
| q2 `fluid_own_partition()` never called | O1 O2 L2 |
| q3 the question reads the START's partition only | O1 O2 L2 |
| q4 a move given up runs `check_collapsing_objects()` again | K1 K2 P3 U2 |
| q5 the armed ending said for this door | R1 R2 R3 |
| q6 a pin on a pin with a wire on that place is the gesture's own too | S1 S2 |
| q7 the selection not counted again after the press's wires go (my first cure) | K2 |

### My own fault, found by the suites of the road and repaired

`check_collapsing_objects()` did one more thing where it stood in `kiss_take_back()`: after
the wires went it counted the selection again. The press's short wires are selected with
what moves. My first cure deleted them by their ids and left the count: after a drag out
and back `xschem get lastsel` was 3 with one device picked. My rows did not see it (after a
plain click the release counts again by itself; the rows read the names). Red on the first
cure: rows D4, U1, U3, U5 of `test_drag_out_and_back_gives_wire_ends_back_2304` (4 FAILED of
38) and B2 of `test_click_leaves_nothing_1976` (1 FAILED of 63). Repaired
(`rebuild_selected_array()` where a wire went), row K2 added, red on the first cure and on
mutant q7; both suites green again on three and two arms.

## The sweep once more, on the cure

The table of (b), right column: by each door 0 moves made with more than the gesture's own
change; 341 refused (the 31 of before and the 310); 2411 and 480 as before; no refusal left
the nets other than they were. That sweep ran on my first cure (`4214205cd548`), which
differs from the cure in `kiss_take_back()` alone; on the cure as built last the sweep was
run again on two of the three benches (`logs/swd_*_after3.txt`): each of the 924 and 2604
trials answers as on the first cure, 0 made with more than the gesture's own change. The
third bench (`test_comparator`, 6168 trials, ten minutes) was not run again.

The typed door beside the plain drag's line
(`xschem move_objects dx dy kissing stretch`) on the same 3232 trials (`logs/swd_*_after2.txt`, `pair.py`; run on my first cure, which
differs from the cure in `kiss_take_back()` alone): the plain drag's line makes ALL 310 of
the moves this door made before and refuses now, each with every pin on its net. Of its
3232 it makes 3207 with every pin on its net and refuses 25.

## What else swept the wires of no length, and what relied on it

`check_collapsing_objects()` takes every wire, line and box of no length or width. Its
callers after this item: the END of `move_objects()` (two places) and of `copy_objects()`,
the END's wire-laying passes (`fluid_ripup_foreign_pin_short()`,
`fluid_manhattanize_relay_diagonals()`, `fluid_shove_body_crossing_backbone()`,
`fluid_shove_jog_separated_trunk()` and the route passes beside `trim_wires()`), and the
load of a sheet unless it is loaded as it is. At a move GIVEN UP it was the only caller, and
it was there for the press's short wires alone (issue 1976). What relied on it there: not
the wider sweep of wires, lines and boxes, but its last lines, which count the selection
again ("My own fault" above). With that kept, the suites of the road
(`test_click_leaves_nothing_1976`, `test_drag_out_and_back_gives_wire_ends_back_2304`,
`test_drag_abort_backup_1716`, the family and the other fluid suites below) are green with
the wide sweep gone.

## Measure only (the brief's fifth point; nothing built)

### The END of a move left in hand after a press in another window

The closing reader's probe (a copy, `rp/probes/fb3.tcl`), the user's start line, two
windows, a real pointer and real keys: the suite's block in a second window, picked, the key
`m` (the move in hand), something in the first window, then the click that puts the move
down. Seven runs on each binary (`logs/fb3_*_{before,cure}.txt`, `logs/fb4_*`), all `END ok`:

| the move | in the other window | the code before | the cure |
|---|---|---|---|
| 40 down | nothing | refused, "would take a pin off its net" | the same |
| 40 down | a drag (undone) | refused, "would short/merge nets" | the same |
| 40 down | the key `m`, left in hand | refused, "would short/merge nets" | the same |
| 40 down | a click on a block | refused, "would short/merge nets" | the same |
| 20 down | nothing | MADE, every pin on its net | the same |
| 20 down | the key `m`, left in hand | refused, "would short/merge nets" | the same |
| 20 down | a drag (undone) | refused, "would short/merge nets" | the same |

In all fourteen: the sheet of before where refused, joins 0, splits 0, no sentence of a
taken wire. After a press in another window the END runs without its START state and is
refused by the older count, also where the move alone is made right. Older than both issues.

### The letters of the Edit menu under the Cadence keys

Probe `probes/menu.tcl` (`logs/menu1.txt`), the user's settings (`cadence_compat` 1), read
from the menu itself and from `menukeys::engine`:

| | entries |
|---|---|
| entries of the Edit menu | 26 |
| show a key | 22 |
| show another key than the default set's, put there by the tree for this key set | 3: Cut (`Ctrl+X` to none), Toggle Case (none to `Ctrl+5`), Push symbol (`I` to `Ctrl+Y`) |
| show a key whose job with the Cadence keys is another | 2: `M` beside "Move objects" (the key `m` moves WITH the wires; this entry's job is Shift-M's), `Shift+M` beside "Move objects adding wires to connected pins" (Shift-M moves without the wires; this entry's job is Alt-M's) |
| `Control+M` beside "Move objects stretching attached wires" | right in both sets |

So the labels do follow the key set, where a key was moved in the engine's key table or
bound by the form's own file (`menukeys::walk`, `src/action_registry.tcl`). The keys `m`
and Shift-M change their job inside `handle_key_press()` by `cadence_compat` (cases `'m'`
and `'M'`, read), which neither the table nor a binding shows. What the two keys do was
driven with real keys by the second reading of issue 2352 (that issue's Limit 4); I did not
press the other 20 keys one by one.

## The suites after the cure (each `[no display | display | session log]` where three)

On the cure (`c08271c5eac2`), through `tests/headless/run_suites.sh`, a private display,
1920x1080 (logs `/home/analog/gbs15/R15/B/p5/logs/D*.txt`, `logs/suites/d*.out`; tally
`fin.sh`):

| suites | arms | result |
|---|---|---|
| the new suite | three | ALL PASS 17 \| 20 \| 22 |
| issue 2352's suite | three | ALL PASS 27 \| 37 \| 40 (skips 8 \| 3 \| 0) |
| `test_drag_out_and_back_gives_wire_ends_back_2304` | three | ALL PASS 34 \| 38 \| 41 |
| `test_drag_abort_backup_1716` | three | ALL PASS 75 \| 113 \| 114 |
| `test_startup_quiz` | three | ALL PASS 834 \| 919 \| 919 |
| the 11 suites that use `real_keys.py` | display | 11 PASS |
| the family (38) | no display, display | 18 PASS and 20 that skip themselves with no display; 38 PASS |
| the other fluid suites (44) | no display, display | 32 PASS, 11 skip themselves, 1 FAIL; 42 PASS, 2 FAIL |
| the first list of (c) (19) | no display, display | 19 PASS; 19 PASS |
| the rest that hold the word `stretch` or the Control-M key (39), with `test_rectangle_line_2251` and `test_label_ride_net_1831` | no display, display | 30 PASS, 6 skip themselves, 1 FAIL, 4 with no verdict; 39 PASS, 1 FAIL, 1 with no verdict |
| the memory checker over the new suite (the machine's valgrind through a wrapper of my folder; the tree has no helper of its own) | display | ALL PASS (20 checks), 244 log files, 0 lines; the same on my first cure (19 checks, 243 files, 0 lines) |

The FAILs, all of them: `test_label_ride_net_1831` 4 FAILED on both arms (the STOP: rows C2,
C3, C7.1, C7.2; ALL PASS on the binary of before on both arms) and
`test_rotate_stretch_short_0104` 1 FAIL of 76 with a display (the known older one; the same
on the binary of before). With no verdict (`exit 0 -- binary never reported`) and no
display: `test_annot_declutter_1244` (registered for the display arm, PASS there),
`test_bindings_file`, `test_phase3_mints`, `test_wire_complete_with_selection` (the three
not registered); the same four on the binary of before. `test_phase3_mints` has no verdict
with a display either (not registered; not run with a display on the binary of before).

`test_drag_abort_backup_1716` on mutant q2 (the gesture's own change not left out): rows V5
and V6 red. So those two rows are green because of `fluid_own_partition()`.

`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15k2`: hcases 610, dcases 601,
no duplicate, no stray entry, quiz complete (637 questions).

`tclsh tests/headless/issue_stamp.tcl`: **1 problem in my copy**, issue 2355's own stamp:
`tree=6afceed04`, as the brief orders, resolves here but is not an ancestor of my copy's
head (`48dbe08cf`); it is the landed head's. No other problem.

## Choices I made that the brief does not spell out

1. **The gesture's own change is narrow**: a moving pin on a staying pin with NO wire on that
   place. A wire's end or inside on that place keeps them together in the reference, so the
   sweep's shape A is refused (294 of the 310 are a net label's moves). The wider reading
   would make shape A's moves and leave a device's pin with no wire.
2. **Every move with `stretch_select` is asked**, not the three doors alone: with the
   default keys the key `m` when `enable_stretch` is on and a script's
   `xschem move_objects start ... stretch` run through the same END.
3. **The ending names the plain drag first.** The armed ending's first half ("If you moved
   it just before: Undo that move ...") is not said for this door.
4. **Only the last question reads `own_id`.** The END's passes still compare with the START
   partition (`fluid_partition_changed()`): a move with the own change is routed as before
   the item (480 before, 480 now).
5. **A landing made by the user's own rigid move stays allowed**, as for the armed move.
6. `kiss_take_back()` serves a copy given up too: the same change there.
7. Issue 2352's stamp: `open=9` to `open=8` (its Limit 7 is cured; Limit 4 keeps its other
   doors).
8. The tip: no new question. The why-text of `drag-that-would-change-the-nets-is-refused`
   now names Control-M and the menu's entry and says the gesture's own change (411
   characters of 420); two proof lines added for the new arm.

## Gaps I know of

* Refused, not made right: for this door the END found no way for any of the 310.
* The gesture's own change (480 of 3232 by a door) is made and not said.
* No suite row for shape C; the sweep holds it.
* The whole regression was not run (the brief: none). The suites run are the lists above:
  a suite that reaches these doors by a helper whose text holds neither the word `stretch`
  nor the Control-M key would not be on them.
* `issue_stamp.tcl` is not ok in my copy (the ordered `tree=`; above).

## What was not driven

* The menu's entry was called by its label (`.menubar.edit invoke`), not by a real click on
  the menu bar (row P2); Control-M and the clicks of P1 to P3 are real keys and a real
  pointer on a private Xvfb.
* The default key set: no start with it. With the default keys the key `m` with
  `enable_stretch` on goes through the same END (read).
* `xschem move_objects start ... stretch` (a script's interactive start): read, not driven.
* A copy given up after `kiss_take_back()`'s change: by the suites of that road, no row of
  mine.
* The user's own window and the Windows X server: nothing was started or read there.
* The 20 other letters of the Edit menu: read from the table, not pressed.
* After a refused move and after the click: the Delete key, `u`, `U` and the session log
  given again in a fresh xschem are driven (rows U1, U2, L1, L2). The key `q` with its form
  answered OK is not.
* A WIRE picked whole and moved by Control-M or by the menu's entry: by the typed line only
  (the four rows of `test_label_ride_net_1831`), not by keys.
* The sweep on the cure as built last: two benches of three.

## Findings

* My own, repaired in this item: the selection's count after a drag out and back (above).
* The first search of (c) was short by three suites (above; a lesson in
  `doc/claude/TEST_LESSONS.md`).
* Seen beside, older: `test_rotate_stretch_short_0104` 1 FAIL of 76 on both arms, the known
  one, the same before this item.

## What the driver must decide

0. **The STOP**: rows C2, C3, C7.1, C7.2 of `test_label_ride_net_1831` (a wire picked whole
   and moved by a typed `stretch` off a pin, or off the wire that taps it; held as made
   with the pin on no net; refused on the cure). Either the four rows hold the refusal, or
   a wire the designer picked and took away counts as the gesture's own. Until then that
   suite is 4 FAILED.
1. **The narrow own change** (choice 1): keep, or the wider reading. It decides 294 of 310.
2. **Refused where the plain drag is made** (all 310 of the sweep): keep the refusal with
   "Try a plain drag", or let this door do what the plain drag does where it would be
   refused (then it adds a wire after all).
3. **The own change unsaid** (480 of 3232 a door): keep, or a line in the status bar.
4. Cards for the two measures of the fifth point (another window; the menu's letters).

## Clock

First command `date` 15:03:24, last 16:36 on 18 December 2026: 93 minutes, of which one
guard wait of 120 s (one of 541 guarded starts): 91 minutes of my own work of 150. The
scratch build copy of my folder is removed; my temp folder is empty; no process of mine is
left; `/tmp/Xschem.log*` was not written by a start of mine (the one file with today's time
is the user's own session in another tree).

## Short pass (18 December)

After the driver's choices on the first hand-back (`/home/analog/gbs15/R15/rulings15_B5.md`):
the STOP is closed as REFUSED, the narrow own change, the refusal with "Try a plain drag"
and the unsaid own change are kept as built. Nothing is changed in `src/` in this pass
(binary `c08271c5eac2`, `make -q -C src` 0). Changed: `tests/headless/test_label_ride_net_1831.tcl`,
the issue file, one sentence of `doc/claude/WIRING.md`, this receipt. Probe and logs:
`/home/analog/gbs15/R15/B/p5r/`.

### Measured first: the four scenes by three doors

`probe1.tcl` (the suite's own helpers), on the cure and on the binary of before
(`logs/probe1.out`, `logs/probe1_before.out`). `nokiss` is `xschem move_objects dx dy stretch`,
the plain drag's line `... stretch kissing`, the move that leaves the wires `xschem move_objects dx dy`:

| scene | this door (cure) | this door (before) | the plain drag's line (both binaries) | the move that leaves the wires (both) |
|---|---|---|---|---|
| C2 a wire with two labels off R1's pin, 60 20 | refused, sheet as before, `fluid_last_move_net_change` 1 | made: labels 60,-40 and 60,-80, P on no net | made: labels 60,-40 and 60,-80, a new wire from the pin, P on gnd | made: labels 60,-40 and 60,-80, P on no net |
| C3 the wire onto R2's pin M, 60 0 | refused, 1 | made: label 60,-60, P no net, M gnd | made: label 60,-60, P gnd, M gnd | made: label 60,-60, P no net, M gnd |
| C7.1, C7.2 a rail of two pieces off its tap, -40 0 | refused, 1 | made: labels -40,-80 and -40,80, R2's P no net | REFUSED, `fluid_last_move_net_change` 1 | made: labels -40,-80 and -40,80, R2's P no net |

So the move that leaves the wires makes every scene with the figures the rows had; the
plain drag's line makes C2 and C3 with the pin kept on its net, and refuses the rail's move
on both binaries (issue 2352's refusal, older than this item).

### The four rows, before and now (no row of issue 1831's rule is lost)

| row | held before | holds now |
|---|---|---|
| C2 | the wire moved by `mv nokiss 60 20`: its labels at 60,-40 and 60,-80, R1's pin P on no net | **C2r** (new): that move is refused: the wire `0 -100 0 -30`, the labels at 0,-60 and 0,-100 and P on gnd as before; `fluid_last_move_net_change` 1. **C2**: on the sheet the refusal left, the move that leaves the wires: labels at 60,-40 and 60,-80, P on no net (the old figures); and by the plain drag's line: the labels at the same places, P on gnd (it lays a wire from the pin, which is why that figure differs) |
| C3 | `mv nokiss 60 0`: the label at 60,-60, R1's P on no net, R2's M on gnd | **C3r** (new): refused: the label at 0,-60, P on gnd, M on no net, the wire as before; 1. **C3**: the move that leaves the wires: label 60,-60, P no net, M gnd (the old figures); the plain drag's line: label 60,-60, P gnd, M gnd |
| C7.1, C7.2 | `mv nokiss -40 0`: R2's P on N before, the labels at -40,-80 and -40,80, P on no net after | **C7.1r, C7.2r** (new): refused: the rail, the tap, the labels at 0,-80 and 0,80 and P on N as before; 1. **C7.1, C7.2**: the move that leaves the wires: N before, labels at -40,-80 and -40,80, P on no net (the old figures). No row for the plain drag's line here: it is refused |

Where the first move of a row is not refused the row draws its sheet again, so that one red
row does not end the band (on the binary of before the first form of the turned rows ended
band C at its second row: 3 FAILED of 38).

### The suites

| suite | result |
|---|---|
| `test_label_ride_net_1831` (registered for the arm without a display; run on both) | the cure: **ALL PASS, 50 checks** on both arms (46 before this pass, 4 of them FAILED on the cure); the binary of before: 4 FAILED of 50 on both arms, the four new rows C2r, C3r, C7.1r, C7.2r |
| the new suite, `[no display \| display \| session log]` | ALL PASS 17 \| 20 \| 22 |
| issue 2352's suite | ALL PASS 27 \| 37 \| 40 |
| `test_drag_abort_backup_1716` | ALL PASS 75 \| 113 \| 114 |
| the other fluid suites (44), display arm | 43 PASS, 1 FAIL: `test_rotate_stretch_short_0104` (1 FAIL of 76), the known one, alone |

`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15k2`: hcases 610, dcases 601,
no duplicate, no stray entry, quiz complete (637).
`tclsh tests/headless/issue_stamp.tcl`, the one problem expected in this copy, its line:
`ISSUE-STAMP: 2355: tree=6afceed04 resolves in this checkout but is NOT in HEAD's history (git merge-base --is-ancestor says no)`;
`ISSUE-STAMP: 1 problem(s)`.

### The issue file

Open 9 is Limit 9 with the reason (this door adds no wire, and a pin left with no net by it
is the fault the issue is about, whoever picked what; the sentence names the plain drag and
the move without its wires). Opens 1, 2 and 3 say what was chosen, by the driver, and why.
The stamp's `open=9` is `open=8` (eight Opens). `doc/claude/WIRING.md`: the sentence on a
wire picked whole now says where the plain drag is made (a wire that ends on a pin) and names
the eight rows.

### What I saw beside

In the rail's scene (C7) the sentence's first advice, the plain drag, is refused too; its
third, the move without its wires, is what works there, and row C7 holds it. The refusal of
the plain drag's line for a rail moved off its tap is on the binary of before as well.

### Not done, not driven

The whole regression (none ordered). The family (38), the suites that use `real_keys.py`,
`test_startup_quiz` and the wider lists were not run again in this pass: nothing in `src/`
changed, and the one suite changed is run above. The turned rows move by typed lines, as the
suite always did, not by keys.

### Clock of the pass

First `date` 16:38:58; `date` in the call before this section was written 16:45:04. No guard
wait.

## After the second reading (18 December)

The second reading (`/home/analog/gbs15/driver/verify15_B5.md`) holds the part with five
small things. Nothing of what is refused or made was changed. What was done, by its
letters:

- **M1 (the words follow the code).** A net label that stands on a device's pin with no
  wire: the device moved off it is made; the label moved off the pin is made where its
  name stands nowhere else and REFUSED where it stands elsewhere too. The issue file says
  it in a table of its own section ("What this gesture asks for by itself"), in Limit 3,
  in Open 1 and in the account of the sweep (this shape was not in my sweep: the probe
  drew a wire from the pin before each move; the reader's share is quoted there);
  `doc/claude/WIRING.md` and the tip's why-text say it too. Rows N1 to N6 of the suite
  hold the three answers by the typed line and by Control-M.
- **L1.** The comment in `src/callback.c` at the release with no motion names
  `kiss_take_back()` and the ids the press stamped.
- **L2.** Row C7f of `tests/headless/test_label_ride_net_1831.tcl`: a wire with free ends
  picked whole and moved by this door, where the move is made, takes its labels along.
- **L3.** Limit 10 of the issue file (where the moved pin is put down is the designer's
  own, made and not said, as before); the list of what is not the gesture's own no longer
  says "a pin on another net".
- **L4.** Open 1 says what the plain drag does for a net label on its wire (older, not
  built). And the sentence's order: where all that was picked is net labels the ending
  names the move without its wires first (`fluid_move_said()`: the picked things are read
  there, after the refusal has put the selection back; the caller is as it was). Rows N1
  and N2 hold that order for a label, rows R1 to R3 the other order for a block.
- **Shift-M.** With the Cadence keys the move that leaves the wires is the key Shift-M at
  these doors' refusals too: row N7 (the label of row N1 after its refusal by Control-M,
  then Shift-M: made, the wires where they were). The issue file names the key beside the
  Edit menu's entry.

Code: `src/move.c`, `fluid_move_said()` alone (12 lines added, comment included; the build
gave no warning); `src/callback.c`, one comment line. Runs in this copy, each
`[no display | display | session log]` where three:

- the suite of this issue: ALL PASS 24 | 27 | 29 (seven rows more on each arm: N1 to N7).
  On the binary before the issue (`/home/analog/g15t`): N1, N2 and N7 are red among its 15
  (no display) and 18 (display) red rows; N3 to N6 pass there, as the move was made before
  too. On the binary of this copy before the sentence's order: N1 and N2 red, by the
  sentence alone, and no other row;
- `test_label_ride_net_1831`: ALL PASS 51 | 51 (row C7f added; green on the binary before
  too, where the four refusal rows are the only red ones);
- `test_a_drag_never_changes_the_nets_unsaid_2352`: ALL PASS 27 | 37 | 40;
- `test_fluid_capture_1817` (it compares the refusal's sentence): ALL PASS 104 | 116;
- `test_drag_abort_backup_1716` with a display: ALL PASS 113;
- `test_startup_quiz`: ALL PASS 834 | 919 | 919 (the tip's why-text is 417 letters).

Not driven by real keys: rows N2, N4, N6 and N7 give Control-M and Shift-M as key events of
the suite, not by the X server's keyboard. Not measured: a sheet pin (`ipin`, `opin`,
`iopin`) picked alone and refused keeps the block's order of the sentence (the test is the
symbol's type `label`).

## After the closing read (18 December)

The closing read (`/home/analog/gbs15/driver/close15_B5.md`) holds the repair pass with two
small things, both mended; no code changed.

- The issue file's Open 1 said a label moved off "the pin or the wire it stands on" is made
  where its name stands nowhere else. That holds for a device's PIN alone. A label on the
  middle of a wire, moved off it, is refused whatever its name (rows S3 and S4; the closing
  read's rows): Open 1 now says both.
- The word "all" had no row: with the test reading the first picked thing alone the suite
  was green. Row N8: the label of row N1 and a resistor picked together, moved by the typed
  line: refused, and the sentence has the block's ending (a plain drag first). Seen red
  once on a scratch build that reads the first picked thing alone (1 FAILED, N8 and no
  other, with a display and with the session log).

### Found when the item was carried onto the merge copy's head; not built, for a ruling

The registered suites that move something (118 by the grep of `doc/claude/TEST_LESSONS.md`,
section 5), each on the display arm WITH the session log: 116 PASS, one skips itself with a
display (`test_placement_wire_gate`), and ONE is red: `test_log_ends_as_session_2241`, row
RD2245-M7, 1 FAILED (72 passed). The red is this item's and not the carry's: the row is red
in the item's own copy too and green on the binary before the item (ALL PASS 73). The
suite's M rows run with the session log alone, and the item's runs had it without.

The gesture: Control-M with NOTHING picked, a click on a device (the click picks it up), a
click that puts it down. `select_attached_nets()` ran before anything was picked, so no
wire was taken, but its mark (`xctx->stretch_select`) is up, and since this issue the END
asks every move that has the mark. Before the item, with both key sets: the device went
WITHOUT its wires, its pins off their nets, nothing said. With the item, with both key
sets: REFUSED at 20 and at 40 down, "would take a pin off its net", the sheet as before.
The session log still writes the move's line with no word `stretch`
(`xschem move_objects -100 0`), and that line given again is the move without its wires,
which is made: the replay ends on another sheet than the session, which is what the row
holds. Three ways seen, none built: the END asks a move with the mark only where its
start took the wires of a selection (the gesture is made as before, unsaid); or the
refusal stays and such a refused move writes no line; or Control-M's click takes the
wires of what it picks, as the key `m` of the Cadence keys does.

### Built after it: the END asks a move with wires only where its grab ran on a selection

The first of the three ways. `select_attached_nets()` writes a second mark beside
`xctx->stretch_select`: `xctx->stretch_grab_sel`, 1 where something was picked when the
grab ran, 0 where nothing was. The END of `move_objects()` asks a move that was not armed
by kissing only where both are up, and `fluid_own_partition()` is called on the same
condition. The mark goes down wherever `stretch_select` goes down in `src/move.c` and
`src/select.c` (the END, a move given up, a door that waited and is given up), and every
grab writes it anew; what `stretch_select` means to its other readers is as it was. The
click of a Control-M that waits still takes no wire: that it should is a later item (the
issue file's Limit 11). Rows C1 to C4 of the issue's suite; row RD2245-M7 is green again
with the suite's text as it was.

## Cards

- Card 893 (Control-M and the Edit menu's stretching entry change the nets unsaid): built.
  The three doors are asked the plain drag's question with the gesture's own change left
  out; 310 of 3232 moves a door that changed more are refused with the sheet as before and
  a sentence whose ending is this door's. The choices (the narrow own change; refused, not
  made right; the own change unsaid; the ending) are the driver's and mine, open for the
  user: the issue file's Opens 1 to 5. The first three were chosen by the driver on 18
  December as built, with the reasons in the issue file.
- Card 921 (a click sweeps wires of no length): built. A move given up takes out its own
  press's wires by their ids; rows K1 and P3. A wire or a line of no length that the sheet
  holds now stays through a click and goes at the next made move (the issue file's Open 6).
- Measured only, nothing built: card 922, the END of a move left in hand after a press in
  another window is refused by the older count, also where the move alone is made right
  (the issue file's Limit 7); card 923, the Edit menu shows `M` and `Shift+M` beside two
  move entries whose keys do another job with the Cadence keys (Limit 8).
- A WIRE picked whole and moved by these doors off a pin (or off the wire that taps it) is
  refused: the driver's choice of 18 December, the issue file's Limit 9. Rows C2, C3, C7.1,
  C7.2 of `test_label_ride_net_1831` hold the labels going with their wire by the move that
  is made, and four new rows hold the refusal; that suite is green (50 checks).
- The tip `drag-that-would-change-the-nets-is-refused`: its why-text now promises Control-M
  and the menu's entry; no new question.
- Issue 2352's Limit 4 (its first door) and Limit 7 are marked cured by this issue.
