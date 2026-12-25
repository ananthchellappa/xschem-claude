# R15-B8c: a wire through a moved pin is not left slanted; a label at a feed's far end stays (issue 2394)

Built on 25 December 2026 in a linked worktree at `396cca1f1`. The tree before the change
("BEFORE") is another worktree at the same commit, started only. Issue file:
`doc/claude/issues/2394-a-wire-through-a-moved-pin-stays-straight-and-a-far-label-stays.md`.
Suite: `tests/headless/test_through_wire_stays_and_far_label_stays_2394.tcl`, registered in
both lists of `tests/run_regression.tcl`.

## What a designer saw before

Measured on BEFORE with the Cadence key file sourced.

1. **The chevron.** A row of bus taps on a bus. The middle tap moved one grid across the bus
   by the move that takes the wires along and adds none (Control-M, Edit > `Move objects
   stretching attached wires`, a typed `xschem move_objects dx dy stretch`), so that its tap
   pin stands on the bus's own line: saved with the two halves of the bus between the
   neighbours slanted, nothing said. The armed move (`m` of the Cadence keys, a plain drag)
   refuses the same step. In the trace of the step: the two orthogonal attempts are rolled
   back (every corner of either half joins the tap's two pins), the third, the rigid relay,
   keeps the nets and is accepted, and `fluid_manhattanize_relay_diagonals()` keeps the two
   diagonals because no corner verifies. It is not the pass that puts a short straight piece
   at a moved pin.
2. **The label.** A wire from a net label to a resistor's pin; the resistor moved 60 along
   the wire by `m` (and by a plain drag, and by both typed forms): the label, not picked, on
   the end of the wire that did not move, was saved 60 along the wire. A label inside the
   wire too. RIDE (`label_ride_apply_ride()`) gave the label the move's whole transform
   whenever its owner carried any `sel`; an owner held by one end grows, and the given place
   is on the grown wire.

## What changed

- `move_objects()` (move.c), the END: a flag `relay_slant`, read right after
  `fluid_manhattanize_relay_diagonals()`: after a relay (`diag_relay`), with orthogonal
  wiring and fluid editing, in a move that took the wires along and added none
  (`enf_nokiss`), two wires that the move slanted meet end to end. That is the chevron: a
  run through the moved pin, each half held at its far end and drawn to the pin. In a move
  with no turn and no flip ONE slanted wire is not read (the short slanted wire at a T comes
  through the same relay and is another item's). In a move that turned or flipped what was
  picked (`enf_turned`), by either way that takes the wires along (`enf_armed`), ONE wire
  that the move slanted sets the flag to 2: devices whose pins stand on one wire change
  places along it, and the slanted pieces need not meet. What the flag found is published
  in the verdict: one line on stderr (`fluid_editing INVARIANT (P4): ...`) and
  `fluid_last_move_net_change` 3 where no net changed, with the refusal on and off.
- `fluid_wire_made_slanted()` (move.c, new): that question for one wire. The START wire set
  (`fluid_startwire_t`, written by `fluid_snapshot_partition()`) now holds each wire's id;
  the same wire, straight then, was slanted by the move; a wire that was slanted then (the
  user drew it so, the move carries or stretches it) is not counted; a wire the set does not
  hold was made by the move, unless it lies whole on a wire that was slanted then (a piece
  of a wire the user drew slanted). The verdict refuses on the flag as it refuses a short or a
  net change (same block: the sheet, the selection, the undo list, the modified flag and the
  backup file as the START found them). `said` is 5 (the chevron) or 6 (a turn or a flip)
  where nothing else refuses.
- `fluid_move_said()` (move.c): the fifth sentence, `move refused: a wire would be left
  slanted in two pieces, no straight one keeps the nets as they are -- schematic left
  unchanged (...). Try another distance (two grids, or one grid the other way), or a move
  along the wire`; the sixth, `move refused: the turn or flip would leave a wire slanted, no
  straight one keeps the nets as they are -- schematic left unchanged (...)`, which ends
  `. Try the devices one at a time` where more than one device was picked; and for both
  the status line `Move refused: a wire would be left slanted`.
- `label_ride_capture()` (move.c): writes `part` into the rider: RIDE, the owner held by ONE
  end (`SELECTED1` or `SELECTED2`), the label not on that end.
- `label_ride_apply_ride()` (move.c): a rider with `part` whose place is still held by a
  STRAIGHT wire of its net (`ride_net_holds()`, `ride_net_is()`) is left untouched; else as
  before. Straight, because the refusals of a move that lays a slanted wire rest on the label
  that cannot ride it to a grid point (below).
- struct `Label_ride` (xschem.h): the field `part`.
- `insert_exit_stubs()` is not touched; `select_attached_nets()` is not touched.

## Three forms built, measured and withdrawn

1. **The move that adds none does what the armed move does.** `select_attached_nets()` left
   the two halves, and the START put one short wire at the pin. On the kept list (the user's
   settings, the same probe): it refused 47 single moves that BEFORE makes, 36 of them moves
   with straight wires on BEFORE (a device's other pin stands in the short wire's way, where
   BEFORE's two corners go round it; a device with a label on its other pin), 15 second moves
   of the two-move probe, and it changed the saved sheet of 3027 of 8733 single moves.
   Outside what the item allows. Records in the batch's record folder (`B8/c`):
   `link_way.patch`, `link_way_suite.tcl`, `linkway_*.out`, `linkway_d1cmp.txt`,
   `linkway_d3cmp.txt`. It is Open 1 of the issue.
2. **The relay refused wherever it leaves ANY wire slanted that was straight.** 37 single
   moves refused that BEFORE makes: the 11 chevron steps and 26 with ONE slanted wire at a T,
   which are the other item's to cure, not this one's to refuse; row `M7` of
   `test_command_options_on_f3_2390` (a T with a thick half, made with a slanted wire) went
   red. Records: `gate1_d2u_after.out`, `gate1_d3u_after.out`, `refused_final.txt`.
3. **The label stays wherever its place is on its net, slanted wire or not.** Rows of
   `test_a_drag_never_changes_the_nets_unsaid_2352`,
   `test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355`,
   `test_a_move_refused_costs_one_keystroke_2357` and `test_rubber_drc_2326` that hold "the
   block moved two pitches is refused" went red, and 329 moves of the stock list that BEFORE
   refuses were made. Read in the trace: BEFORE refuses those because the label, carried
   along a wire that the relay laid slanted, is clamped to a grid point off that wire, and a
   pin leaves its net. A label that stays takes that reason away and the slanted route is
   kept. So the label stays only where a STRAIGHT wire of its net holds its place. Records:
   `d2u_after2.out`, `d3u_after2.out`, `d2s_after2.out`, `final_d1cmp_stock.txt`.

## Rows

Row ids `C2394-...`. Groups: **B** the bus tap (three taps side by side, the shape of the
sheet where it was met): refused, the sheet as it was, the sentence, the other distances, the
armed door, the move without its wires, the modified flag and `u`, the refusal switched off.
**T** a device with its pin on a run, by the move that adds none: nine moves (across, along,
oblique; one grid and several), a plain run, a thick run, a run with a thick and a plain
half, `autotrim_wires` 1 and 0, the same move once more, the device beside it moved after
it. **A** the same by the armed door. **R** turned and flipped in place, a pair. **L** the
label. **U** `u` and `U`, Escape. **P** a real pointer and real keys on a private display
(`real_keys.py`). **G** the session log's line (with `--logdir`). **E** nothing left.

Seen red on BEFORE (the suite's text with its two paths pointed at BEFORE's `scratch.tcl`
and helper, started on BEFORE's binary; records `sb_n.out`, `sb_d.out`):

| row | what BEFORE gave |
|---|---|
| `B1-S-a1` | the tap moved, two slanted wires (the chevron) |
| `B2-S-a1` (display) | no refusal said |
| `B7` | the sheet marked modified (the move was made) |
| `P2` (display, real Control-M) | the tap moved, two slanted wires, nothing said |
| `L1`, `L2`, `L3-K`, `L3-S` | the label at 60,0 |
| `L7-K`, `L7-S` | the label inside the feed at 210,0, the far one at 60,0 |
| `L13-K`, `L13-S` | `orthogonal_wiring` off, the resistor moved across the feed: the label at 300,-40, on the resistor's pin |
| `L8`, `L9-h1` | the far label at 60,0 (the label on the pin went with the pin, the launcher stood) |
| `U2` | after `U` the label at 60,0 |
| `P1` (display, real pointer and `m`) | the label at 60,0 |

Green on both trees (they hold what stays): every row of T, A and R; `B1-K`, `B1-S-a0`,
`B2-K`, `B3` to `B6`, `B8`; `L4` (the feed shortened), `L5` (a corner), `L12` (an oblique move), `L6` (turned), `L9`
for the pin symbol and the no-connect mark, `L10` (the wire moved whole carries its label),
`L11` (the thick piece), `L14` (a label of another net in the way of both corners: refused); `U1`,
`U3`; `P3`; `G1`.

## Runs of the suite

On the committed build (my copy), each arm alone through `tests/headless/run_suites.sh` on a private display:
`--nogui` `ALL PASS (225 checks)`, a display `ALL PASS (232 checks)`, `--logdir` `ALL PASS (233 checks)`.
Rows that do not run without a display: `B2` (the sentence, four rows), `P1` to `P3`, `G1`; on a display
without `--logdir`: `G1`. Each prints its `skip:` line.

On BEFORE (the same text, its two paths pointed at BEFORE's `scratch.tcl` and helper): `--nogui`
`13 FAILED (212 passed)`, a display `16 FAILED (216 passed)`; the rows are the table above.

In a used test home (`XSCHEM_TEST_HOME` set to a folder another suite had left files in): a display
`PASS`, no display `PASS` (`used2B.out`, `used2C.out`; the folder held two files of the suite of issue 2390).

## Faults put in, each seen red in the row that is there for it

Three builds, two changes in each (their rows are in different groups), the suite on each without a display
and on one; then the kept source back (`git diff -- src/` compared with the kept patch: equal) and the suite
green again.

| build | what was changed | rows red |
|---|---|---|
| A | `relay_slant` never set; the label's early return never taken | `B1-S-a1`, `B7`, `L1`, `L2`, `L3-K`, `L3-S`, `L7-K`, `L7-S`, `L8`, `L9-h1`, `L13-K`, `L13-S`, `U2`; on a display also `B2-S-a1`, `P1`, `P2` (the reds of BEFORE) |
| B | `said` 5 turned to 1; `part` set for every owner held by one end, the label on that end too | `B2-S-a1` (a display: the sentence) for the first; `L8` for the second |
| C | the label's test of a STRAIGHT wire dropped; any wire that meets a slanted one counts as the second | `T-TEE-plain`, `T-TEE-thick` for the second; the first turns no row of this suite red (below) |

Build C also on `test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355` without a display:
`9 FAILED (20 passed)`, rows `D2355-R1` `R2` `R3` `C1` `C2` `C3` `C4` `W1` `U1` (the block moved two
pitches is made with slanted wires where it must be refused). Those nine rows of a registered suite are what
holds the STRAIGHT-wire test; a row of this suite for it was tried (`L14`, both corners in the way) and is
refused for another reason on every build, so it stands as a plain control.

## What the probes say (the kept list; the seven imported sheets left out)

The probes are the closing reader's of issue 2390 (`d2.tcl`, `d3.tcl`; my copies `d2r.tcl`, `d3r.tcl` differ
by nothing), started on BEFORE and on the committed build with the same lists. A step is counted MADE where
the sheet saved after it differs from the sheet saved after its undo (the probe's own flag compares with the
file as it is in the tree, and reads every step of ten sheets as made, because their first save differs from
the file).

**Single move, the user's settings** (8733 steps on 222 sheets; `d2u_before.out`, `d2u_after3.out`):

- made on BEFORE, refused now: 11, the chevron steps and no other: `24:36:U1` `24:39:U1` `24:42:U1`
  `24:45:U1` (`sky130_tests/test_inv`), `49:34:R1` `49:41:L1` (`examples/greycnt`), `204:33:U1` `204:36:U1`
  `204:39:U1` `204:42:U1` (the other copy of `test_inv`), `216:0:D1` (`examples/test_bus_tap`). On BEFORE each
  left two new slanted wires.
- refused on BEFORE, made now: 4: `84:0:U4` (`ngspice/comp_65nm`), `132:0:U4` (`ngspice/comp3`), `140:0:U4`
  and `140:PAIR:U4` (`ngspice/opamp_65nm`). One picture: the transistor M1 with a net label `0` standing ON
  its bulk pin, moved up 40. BEFORE refused it because the label `0` on the far end of the source's wire,
  carried up that lengthened wire, came to stand where the gate's wire crosses it and joined the two nets
  (read with the refusal off: the gate on net `0`). With the label left where it stood nothing is joined and
  the move is made as this way of moving makes it on any sheet: the bulk pin leaves the label that stood on
  it, and the Command window says `move made, and 1 pin left its net: pin b of M1 (it was on 0). ...` (issue
  2360; read on a display, `p84_after.out`). Each of the four also has one short slanted wire at a T on the
  gate's route (the other item's class).
- made in both: 8166; refused in both: 552.
- the netlist differs on those 4 steps and on no other.
- the saved sheet differs on 2826 steps that both trees make. A sample of 89 of them, spread over the
  sheets (`keep4.txt`), compared line by line (`k4diff.py`): 87 differ in instance lines only, every one a
  label symbol (`lab_pin`, `lab_wire`, `vdd`, `gnd`); no wire line differs; 2 are the same.
- the sheet after undo: the same on every step.
- steps with a new slanted wire: 232 on BEFORE, 225 now (the 11 less, the 4 more). What is left is one slanted
  wire at a T: the other item's.
- 27 steps of three taps, all nine moves each (`c11_before.out`, `c11_after3.out`): 24 the same bytes and the
  same netlist, the 3 chevron steps refused, the trace line of the refusal three times.

**Single move, the stock settings** (5590 steps on 125 sheets; `d2s_before.out`, `d2s_after3.out`): none made
on BEFORE is refused now; 2 refused on BEFORE are made now, `13:PAIR:R6` (`xTAG`, the same netlist) and
`111:PAIR:R6` (`rulz-r8c33`: the connector CONN1 leaves the ground symbol that stood on its pin, the same
class as above); made in both 3660, refused in both 1928; the saved sheet differs on 698 steps that both
make; the sheet after undo the same on every step.

**Two moves, the user's settings** (6816 steps; `d3u_before.out`, `d3u_after3.out`):

- no FIRST move that BEFORE makes is refused.
- second moves made on BEFORE and refused now: 5: `145:7:R6:10:R4`, `145:7:R6:16:R4`
  (`pcb/pcb_voltage_protection_embed`), `177:7:R6:10:R4`, `177:7:R6:16:R4` (`pcb/pcb_voltage_protection`),
  `35:3:R6:1:R4` (`gschem_import/gTAG`). On BEFORE the first move had carried a label along a lengthened
  feed; the second move was then made. With the label where it stood the second move is refused, and BEFORE
  refuses the same second move after the first moves that leave that label alone (`145:0:R6:10:R4`,
  `145:0:U4:10:R4`, `177:0:R6:10:R4`, `177:0:U4:10:R4`, `35:3:U4:1:R4`). The refusals were not read in a
  trace. The item asks that no second move BEFORE makes be refused: these five are.
- second moves refused on BEFORE and made now: 12, all the move `0:U4` of the three sheets above, after
  another first move.
- steps with a new slanted wire: 199 on BEFORE, 220 now. The 21 more: 20 hold the move `0:U4` of the three
  sheets above as their first or second move; one is `87:3:U4:12:R4` (`examples/cmos_example`, the same
  netlist in both trees): after the first move two labels stand where they stood (BEFORE carried them), and
  the second move then lays the joint of three wires one grid off its row, one of the three slanted
  (`570,-250` to `690,-260`): one slanted wire at a T, read in `p87_before.out`, `p87_after.out`. Not cured.

**Two moves, the refusal off** (`fluid_enforce_invariants` 0, 6816 steps; `d3e0_before.out`,
`d3e0_after.out`): every move is made in both trees; the netlist differs on 31 steps, each one of the
classes above (the move `0:U4` of the three sheets, where BEFORE joined the gate to net `0` and the build
now parts the bulk pin from its label; the five second moves, `35:3:U4:1:R4` and `26:8:U4:9:U4`, where a
label stands elsewhere). Not read step by step beyond `84:0:U4`; see What is left.

**Not mine and not counted**: the seven imported sheets (left out of both lists by the probe's skip list,
`27,115,142,166,184,201,228` of the user's list and `14,63,77,94,105,115,131` of the stock one); the one
slanted wire at a T.

## Families and fences

Each suite alone through `tests/headless/run_suites.sh`, on the build with the committed source.

- Without a display, the suites that name a changed function or a door of the move, and the fences
  (`famN1.out` to `famN4.out`, 40 suites, among them `test_startup_quiz`, `test_selflog_grep_guard`,
  `test_home_isolation`, `test_issue_stamp`, `test_registered_banner_1626`, `test_no_untitled_litter`,
  `test_fluid_capture_1817`): 38 pass, `test_fluid_editing` skips itself (no display), and
  `test_log_pickup_and_clicks_2225` was red in `RB2225-P-word` (changed, above; green since).
- A wide list (`fam_all.txt`, 87 suites: that family, and every suite that moves something on a sheet with
  labels), on a display (`wideD.out`): 86 pass, `test_walks_leave_window_1916` red in its row `C` (a picture
  row, 165 pixels differ). The same suite alone on
  BEFORE's display: `ALL PASS (212 checks)` (`walks_b.out`). Alone on this build: asked, not run when this
  was written.
- The same list with `--logdir` (`wideL.out`): cut short by the hand-back; the 60 suites that had
  ended when this was written all pass.
- The four suites whose rows were changed, on three arms (`chg_nogui.out`, `chg_display.out`,
  `chg_logdir.out`): all pass.
- The wireedit tests without a display (`famW.out`): 58 pass.

Red on the way, each read: rows of the suites of issues 2352, 2355, 2357, 2326 and 2390 under the two forms
that were withdrawn (above); `D2352-X1` on a display and rows of 2225 and 2241 with `--logdir` under the
committed form, all of them rows that read a carried label (changed, above).

Not run when this was written: the wide list without a display on the suites as committed (the 40 suites
above ran without one before the rows of four suites were changed; those four ran again on three arms), 26
more suites that a first search named by a word of their text, and the suite of this issue after the words
of row `L14` were changed (the words only; that text ran on BEFORE). The record folder's `family_rest.txt`
has the names.

## Rows and sentences that held the opposite

- `doc/claude/issues/0107-fluid-relay-saves-non-manhattan-wires.md` and
  `doc/claude/issues/0108-fluid-relay-reanchors-to-stale-feet.md` hold "keep the diagonal
  (electrically correct beats pretty)" as the last resort of the relay. They protect a move
  that would otherwise be lost: the armed doors' moves. For the move that adds none, with the
  refusal on, the kept diagonal is the chevron of this issue; both files got a dated note at
  their end saying what changed and for which door. Their rows drive the armed doors and are
  not touched.
- `doc/claude/specs/wire_label_ride.md`, section 16.6 (a partly selected owner): its
  measurement (the span relaid as a slanted wire, the label clamped onto it) holds; one
  paragraph added behind it for the owner that only grows.
- `tests/headless/test_a_drag_never_changes_the_nets_unsaid_2352.tcl`, row `D2352-T1`: it held the label
  of the block's second pin at 850,300 after the first drag ("the END has taken the net label ... along the
  wire onto that pin"). That is this issue's fault; the row reads 790,280 now, where the label stood, and
  says why. Row `D2352-X1` (two windows, a display) was written for the sheet that drag left, with the label
  on the block's pin, where the press of `m` puts one short wire; its setup now puts the label there by hand
  and the row is unchanged.
- `tests/headless/test_label_ride_net_1831.tcl`, row `C10`: a device pushed 10 along its wire; it held the
  label 10 along. It reads the place the label stood on. New row `C10b`: pushed 40, past the label's place:
  the label is on the wire that is left.
- `tests/headless/test_log_pickup_and_clicks_2225.tcl`, rows `RB2225-P-word`, `P1`, `P17`, and
  `tests/headless/test_log_ends_as_session_2241.tcl`, rows `RD2245-M2`, `M5`, `M6`, `M7`, `M10`, `M11`,
  `M15`: a source with a feed up and one down, a label on the far end of each, moved 100 to the left. They
  read "the wires were taken" from the labels standing 100 to the left. On BEFORE that was the label at the
  corner of the new route and the piece to its old place left with nothing on its end. The rows read the
  wires now (the feed above the source ends on its pin where it stands: `took` in 2241) and the labels where
  they stood. `RD2245-M8`, the control for the move without its wires, read the label too; it now also reads
  that the wires stayed.
- `doc/claude/issues/1831-a-label-rides-onto-another-nets-wire-and-names-it.md` said under "As before":
  "Where a label goes along a wire held by one end". A dated note at its end says what changed.

## Devices on one wire turned or flipped; what the sentence names; where no window is

(The refusal of a turn or a flip that this section describes was TAKEN OUT before the change
was committed: see the last section. The parts on the chevron's sentence and on the lines where
no window is stand.)

**What a designer saw.** Two resistors with a pin each ON one straight wire, both picked and
flipped in place (`xschem move_objects 0 0 0 1 -anchor <x> <y> kissing stretch`, what a flip
during a move by `m` or a drag logs; the same with `stretch` alone): made, with one slanted
wire by the armed way and two that do not meet by the way that adds no wire, nothing said.
The same with a thick wire, with two bus taps, and with ONE resistor turned half round by
the way that adds no wire. In the trace of the pair's flip (the tree before the change):
`attempt=0 ... partition_changed=1 -> ROLLBACK`, `attempt=1 ... -> ROLLBACK to rigid diagonal
relay`, `attempt=2 done (nlegs=1 diag_relay=1), partition_changed=0 -> ACCEPT`, and
`fluid_manhattanize_relay_diagonals()` lays what it can and keeps the rest slanted: the
chevron's road, with pieces that need not meet.

**What changed** (all in `src/move.c`):
- `move_objects()`, the END: the reading of the kept relay has a second arm. In a move that
  turned or flipped what was picked (`enf_turned`), by either way that takes the wires along
  (`enf_armed`), after a relay, with orthogonal wiring and fluid editing: ONE wire that the
  move slanted sets `relay_slant` to 2. The chevron's arm (two that meet, the way that adds
  no wire) is asked only of a move with no turn. The verdict's `said` is 6 for the turn.
  Right after `fluid_check_move_invariants()` the verdict writes what the reading found:
  `dbg(0, "fluid_editing INVARIANT (P4): ...")` and, where no net changed,
  `fluid_last_move_net_change` 3, with the refusal on and off.
- `fluid_wire_made_slanted()`: a wire that the START set does not hold and that lies whole
  on a START wire that was slanted is not counted (a piece of a wire the user drew slanted).
- `fluid_move_said()`: the sixth sentence; the fifth sentence's ending; `kind[]` has one more
  word.

**The sentence names what was followed.** On the eight taps of the example sheets, each on
the state the refusal leaves, by the same way of moving (`pCure.tcl`, `pcure_c0.out` in the
records): two grids across, three, one grid the other way, two, one grid along the bus
either way: made, straight, the netlist the sheet's own, eight of eight each. The place
reached by two moves (one along and one across; two across and one back): the last move
refused, eight of eight. The move without its wires: made, four or five pins on another
net, nothing said, eight of eight: not named any more. The plain drag of the same step:
refused, eight of eight: not named. For the refused flip of a pair (`pO2.tcl`,
`pO2_c1.out`): each device by itself, by the same way, right after the refusal: made,
straight, every pin on its net, in every refused group turn of the probe's arrangements
(resistors on a plain and a thick wire, bus taps; both ways; both settings of
`autotrim_wires`). For ONE device turned half round nothing is named.

**Rows** (the same suite). `B1v` what a script reads after the tap's refusal; `B2` the
sentence's new ending and that it does not name the move without its wires; `B9a`, `B9b`
the place reached by two moves; `B6` is a control now (the move without its wires takes
pins off their nets and says nothing). Group **O**: the pair flipped (both ways, both
settings of `autotrim_wires`, a plain and a thick wire): refused, the sheet as it was, not
modified, both still picked, `u` finds nothing, the variable 3 (`O1`); the sentence (`O2`);
the cure it names followed right after (`O3`); the next move with both still picked (`O4`);
a quarter turn of the pair made (`O5`, a control); one device turned half round (`O6`,
`O6v`, `O7`); two bus taps flipped (`O8`); the refusal switched off (`O9`). Group **N**: the
tap's refusal and the pair's, each in an xschem of its own with no display: nothing moved,
not modified, the variable 3, one line on the standard error (`N1`, `N3`), and a made move
with no such line (`N2`). Group **Z**: the X server's pointer is over no window of this
xschem when the suite ends (`Z1`).

**Red on the tree before the change** (the suite's text against that tree's binary; a
display): `B1v-S-a1`, `B9b`, `N1`, `N3-K`, `N3-S`, every `O1`, `O2` and `O4` of the refused
cases, `O6-S`, `O6v-S`, `O7-S`, `O8-K`, `O8-S`, `O9-K`, `O9-S`, each in its own words (`N1`
there: the tap moved, the sheet modified, the variable 0, no line), beside the rows that
were red there before. **Faults put in** (a build each, the source put back and built
again): the turn's arm never sets the flag: `N3-K`, `N3-S`, every `O1`, `O2`, `O4` of the
refused cases, `O6-S`, `O6v-S`, `O7-S`, `O8`, `O9` red; nothing published (no line, no 3):
`B1v-S-a1`, `B9b`, `N1`, `N3`, every `O1` of the refused cases, `O6v-S`, `O8`, `O9` red.
The suite's text without the step that takes the pointer away: `Z1` red. Row `C10b` of
`test_label_ride_net_1831` reads the device's place and the wire beside the label; with
the preference `label_ride` held off through the suite (the move is refused there) it is
red.

**The probes.** The four lists of the user's settings (one move and two, both ways of
moving) give line for line the records of the build before this section's change: no
step of them turns or flips. The probe of the turned and flipped family (`pO.tcl`: one
device, a pair, taps; a plain and a thick wire; five turns; both ways; both settings of
`autotrim_wires`; the refusal on and off; the next move; `u` twice): with the refusal on
the tree before the change leaves a slanted wire in fifteen of its steps and this one in
none, those fifteen are refused, and no other step changes sides; with the refusal off the
wires are that tree's in every step; no pin is on another net in either.

**The three second moves of the Limits** as one move on the sheet as loaded, with the
refusal off (`p18.tcl`, `r22*_before.out`, `r22*_rep.out`): the tree before the change and
this one give the same lines by both ways of moving: the move is made and the net label is
left off its net in both (two pins on `gTAG`, six on each of the two `pcb` sheets).

## Quiz

One question, `move-refused-slanted-two-pieces` (topic `Moving with the wires`): what the
sentence of the refused move at a pin on a through wire tells a designer to try. Its proof
holds the sentence's two parts in `src/move.c` and the menu entry in `src/xschem.tcl`. The
label that stays gives a designer no command, key, form or setting: no question for it.
`test_startup_quiz` is in the fences below.

## Join

- `doc/claude/WIRING.md`: two paragraphs ADDED (section 2.2, before the heading of 2.3; one
  bullet in section 9 before "label strand"). `doc/claude/TEST_LESSONS.md`: one subsection
  ADDED at the end of section 1. `doc/claude/issues/NUMBERING.md`: one line ADDED above the
  pointer, which stays. `tests/run_regression.tcl`: one line ADDED in each list before
  `"headless/test_no_untitled_litter"]`.
- `src/move.c`: the END's verdict line and the line that sets `said` are CHANGED (a third
  term); a builder who changed the same two lines must take both terms. The block that reads
  `relay_slant` stands between the relay's straightening and the comment "issue 0132
  §11.9c/§11.9d"; it reads the wires only.
- `fluid_move_said()`: the array `kind[]` has two more words (the fifth and the sixth
  sentence); the function counts the devices picked for the sixth sentence's ending.
- `src/move.c`, the END: a second block right behind the one that reads `relay_slant` (a
  turn or a flip: `enf_turned`, `enf_armed`), and in the verdict, right behind the trace line
  of `netchg`, the block that writes the line on stderr and `fluid_last_move_net_change` 3.
  A builder who publishes another value in that variable must keep 1 and 2 first.
- `doc/claude/WIRING.md`: the paragraph of issue 2394 in section 2.2 is longer (the turn, what
  is published); one sentence in section 3, step 14, says what the verdict's variable holds.
- The pass that makes the short piece at a pin (`insert_exit_stubs()`) is still not touched.
  The turn's arm reads ONE slanted wire because that pass does not run with a turn; if a
  joined tree lets it run there, the arm must be read again.

## Decisions that are the user's

- The moves that are made now and take a pin off a net label that stood on it with no wire between (four
  single moves of the user's list, one of the stock list, twelve second moves): leave them made and said
  (issue 2360's rule), or refuse them. Left as they are. Open 7 of the issue.
- The five second moves that are refused now: the price of the label staying, or not.
- The chevron with `fluid_enforce_invariants` 0 (kept), and ONE slanted wire of the last resort where no T
  is involved (made, as before). Open 2 and 3 of the issue.
- Whether the way that adds no wire should leave a run through a moved pin as the armed way does (Open 1:
  measured, withdrawn).
- Whether a tap moved one grid onto its bus should lift the bus around it (Open 4).

- `fluid_last_move_net_change` reads 3 after a move whose kept last resort left a wire slanted and
  changed no net (refused, or kept with the refusal off). The other choice: a variable of its own, with
  `fluid_last_move_net_change` 0 after such a refusal. Chosen so that the variable `doc/claude/WIRING.md`
  calls the verdict is not 0 after a refused move.
- The refused half turn of ONE device names nothing to try (no way of moving lays it straight). The other
  choice: name the turn without its wires, which takes the pins off their nets with no word.
- The turn's reading is asked of every move that turned or flipped what was picked, in place or with a
  distance, by both ways that take the wires along. Measured in place only (the probe and the rows).
- The issue file and the suite keep their names (`...stays-straight...`, `through_wire_stays`); what is
  built at such a place is a refusal. Renaming them is the join's to decide.

## Met beside the item

- The armed way, an oblique move of a device whose pin is on a THICK run, `autotrim_wires` 0: the short
  piece is laid into a thick detour and the run loses the stretch between the old place and the new. The same
  on BEFORE. The thick-and-plain limit of issue 2390. Left out of group A with a comment. Not filed.
- The probe's own `moved` flag (the file in the tree against the saved sheet) reads every step of ten sheets
  of each list as made; the figures here do not use it.
- With `orthogonal_wiring` off the END still lays a right-angled piece from a feed's end to a pin moved
  across it (row `L13`'s wires). Noted, not judged.

## What is left

- The open points of the issue (eight).
- A turn or a flip made DURING a move with a distance was not driven: the rows give the line such a turn
  logs. A real key was driven once, by a probe and not by a row: a pair on one wire picked, `m`, Shift-F
  while the pair is in hand, a click where it was taken up. The tree before this change makes it with one
  slanted wire; this change refuses it with the turn's sentence and the sheet is as it was. Alt-R in a move
  was not driven.
- No row of this suite for the STRAIGHT-wire test of the label (held by the suite of issue 2355).
- `87:3:U4:12:R4`: one slanted wire at a T on a sheet the label's place made different.
- Two moves with the refusal off: the 31 steps whose netlist differs from BEFORE's were classed by name, one
  read in its sheets.
- The menu entry Edit > `Move objects stretching attached wires` was not driven (the real key Control-M
  was); the sentence was read in the Command window's text, not in a picture of the window.

## One device turned or flipped is made; only a group's turn is refused

(TAKEN OUT before the change was committed: see the last section.)

The refusal of a turn or a flip that would leave a wire slanted reached ONE device turned or
mirrored in hand during a move, an everyday action, with a sentence that had no cure to name
for it. It is narrowed: the block of `move_objects()` that reads the kept rigid relay of a
turned move counts the selected instances and reads the wires only where more than one is
selected. One device turned or flipped, in place or in hand, by either move that takes the
wires along, is made with what the relay left (the wires of the tree before this issue, every
pin on its net), nothing said in the Command window or on the standard error, and
`fluid_last_move_net_change` 0. `fluid_move_said()`'s sixth sentence always ends
`Try the devices one at a time`. The chevron of a move with no turn, the older refusals and
the refusal off are as they were.

Measured on a private display with the user's key file, each step on a sheet made anew, the
turn about the device's own place (`-anchor`), both moves that take the wires along, the
user's first, `autotrim_wires` 1 and 0, the refusal on and off:

- the turns in place of the earlier section's probe: the one-device steps that were refused
  for a slanted wire are made, with the wires of the tree before this issue and the nets kept;
  no step of a pair changes; with the refusal off only the published value changes (3 to 0)
  on the one-device steps;
- a second probe with a distance (a quarter turn, a half turn, three quarters, a mirror, put
  down one, two, four or six grids away) and in place, on a resistor on a plain and a thick
  run, a bus tap, a transistor with its drain on a run, with drain and source on two runs,
  with its gate on an upright run, a pair on a plain and a thick run, three devices, two
  taps: every one-device step that was refused for a slanted wire is made with the wires of
  the tree before this issue; no group step changes; the groups' refusals stand;
- a real pointer and real keys: one device picked, `m`, Shift-R in hand, a click two grids
  on: made with straight wires; `m`, Shift-F in hand, a click one grid on: made with the
  wires of the tree before this issue (two slanted); a pair picked, `m`, Shift-F in hand, a
  click: refused, the sentence with `one at a time`.

Rows: `C2394-O6-K-*` and `C2394-O6-S-*` (one device: made, the place and turn, the wires and
the nets against the same step with the refusal switched off, the value 0, nothing refused),
`C2394-O10-*` and `C2394-O11-*` (a pair and three devices turned or mirrored in hand: refused,
the saved sheet's bytes as before the move, the sentence), `C2394-N4` (one device where no
window is: made, no line). Rows `O6v` and `O7` of the one-device half turn are gone with the
refusal they read. The rows of `test_mid_drag_other_button_turn_or_key_2304` that hold a flip
key under a held button (`B3-2304-T6-shift-V`, `B3-2304-T6-alt-v`) were red with no display
while one device's flip was refused and are green.

What is left: one device turned or flipped still leaves a slanted wire where no straight route
keeps the nets (the issue's Limits and its open point 8). A typed turn with no `-anchor` was
not measured: its pivot is where the pointer last was.

## A turned or flipped move is never refused for a slanted wire

The two sections above this one describe a refusal of a turn or a flip (first of any, then
of more than one device) that is NOT in the tree: it was taken out before the change was
committed whole. Measured on groups of two and three devices in thirteen arrangements, the
cure its sentence named (each device by itself) worked for a flip and for a quarter turn and
failed for most half turns and for every mirror top to bottom; and where it worked it gave
another result than the group mirrored. A turn in hand is an everyday move, and no sentence
names a way that lays every such turn straight.

What the tree does: a move that turned or flipped what was picked, one device or several, in
place or in hand, by either move that takes the wires along, is made as before this issue
(the wires the move's last resort leaves, every pin on its net), nothing is said for it, and
`fluid_last_move_net_change` reads 0. In `move_objects()` the block that reads the kept
rigid relay is asked only of a move with no turn (`!enf_turned`); `fluid_move_said()` has no
sentence for a turn. `fluid_wire_made_slanted()` keeps its rule for a piece that lies on a
wire the move found slanted: the block that stays asks for two slanted wires that meet, and
a user-drawn slanted wire cut at two pins gives two such pieces (reasoned from the cut's new
ids; not measured on a build without the rule).

What stays of this change: the refusal of a move with NO turn at a pin on a through wire
(the chevron), its sentence with the cures that were followed on the taps, its line on the
standard error and the value 3, the status line's short form; the label at a feed's far end.

Rows (`C2394-O-*`): one device, two and three, on one run, at wire ends, at a corner, at a
T's stem, bus taps; flipped, turned a quarter, turned half round, mirrored top to bottom; in
place and put down two grids away; both moves that take the wires along, the user's first.
A row is made for each step whose last resort keeps every pin on its net: the move with the
refusal on stands, is turned, and is wired as the same step with the refusal off; the value
0; nothing refused. The steps whose last resort changes a net are the older refusals' and
get no row; a last row a door holds both counts. `C2394-N3`, `N4`: a pair and one device
where no window is: made, no line. `C2394-O6-K`: the older refusal of a half turn stands.
`C2394-B2s`: the status line's short form of the chevron's refusal (with the session log on).

Measured against the tree before this issue, the user's key file, a private display: the
turns in place of the first probe and the turns in hand of the second: no step's wires or
nets differ; no step answers 3. `test_mid_drag_other_button_turn_or_key_2304` is green with
no display, on a display and with the session log.

Quiz: one question, `move-refused-slanted-two-pieces` (what the chevron's sentence tells a
designer to try), with a proof that holds the sentence's two parts and the menu entry.

What is left: a turn or a flip still leaves slanted wires where no straight route keeps the
nets (the issue's Limits, open point 8).
