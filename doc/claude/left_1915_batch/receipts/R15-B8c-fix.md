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
  run through the moved pin, each half held at its far end and drawn to the pin. ONE slanted
  wire is not read (the short slanted wire at a T comes through the same relay and is
  another item's).
- `fluid_wire_made_slanted()` (move.c, new): that question for one wire. The START wire set
  (`fluid_startwire_t`, written by `fluid_snapshot_partition()`) now holds each wire's id;
  the same wire, straight then, was slanted by the move; a wire that was slanted then (the
  user drew it so, the move carries or stretches it) is not counted; a wire the set does not
  hold was made by the move. The verdict refuses on the flag as it refuses a short or a
  net change (same block: the sheet, the selection, the undo list, the modified flag and the
  backup file as the START found them). `said` is 5 where nothing else refuses.
- `fluid_move_said()` (move.c): the fifth sentence, `move refused: a wire would be left
  slanted in two pieces, no straight one keeps the nets as they are -- schematic left
  unchanged (...). Try another distance, or move it without its wires (...)`, and the status
  line `Move refused: a wire would be left slanted`.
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

## Quiz

No question. Neither part gives a designer a command, a key, a form or a setting: a move
that left a slanted wire is refused with a sentence, and a label stays where the designer
left it. `test_startup_quiz` is in the fences below (no question of the bank is made wrong).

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
- `fluid_move_said()`: the array `kind[]` has one more word.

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

## Met beside the item

- The armed way, an oblique move of a device whose pin is on a THICK run, `autotrim_wires` 0: the short
  piece is laid into a thick detour and the run loses the stretch between the old place and the new. The same
  on BEFORE. The thick-and-plain limit of issue 2390. Left out of group A with a comment. Not filed.
- The probe's own `moved` flag (the file in the tree against the saved sheet) reads every step of ten sheets
  of each list as made; the figures here do not use it.
- With `orthogonal_wiring` off the END still lays a right-angled piece from a feed's end to a pin moved
  across it (row `L13`'s wires). Noted, not judged.

## What is left

- The open points of the issue (seven).
- No row of this suite for the STRAIGHT-wire test of the label (held by the suite of issue 2355).
- `87:3:U4:12:R4`: one slanted wire at a T on a sheet the label's place made different.
- Two moves with the refusal off: the 31 steps whose netlist differs from BEFORE's were classed by name, one
  read in its sheets.
- The menu entry Edit > `Move objects stretching attached wires` was not driven (the real key Control-M
  was); the sentence was read in the Command window's text, not in a picture of the window.
