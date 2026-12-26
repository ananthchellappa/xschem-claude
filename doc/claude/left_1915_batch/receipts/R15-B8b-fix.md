# R15-B8b: the exit stub of a device moved with its wires leaves no slanted wire (issue 2393)

Function changed: `insert_exit_stubs()` (`src/move.c`). Functions added: `fluid_wire_rode_whole()`
(`src/move.c`, static, beside `fluid_wire_is_users()`), `exit_stub_point_on_foreign()`,
`exit_stub_pin_on_piece()`, `exit_stub_drag_corner()` (static, above the pass), with the constants
`EXIT_STUB_RUN_MAX` and `EXIT_STUB_CUT_MAX`. No Tcl proc is changed; `insert_exit_stubs()` newly reads
`fluid_enforce_invariants`, a variable `src/move.c` already read (it is in `fluid_case::vars`).
The last section, "What the second commit changed", says what its title says.

Base: `396cca1f1`.

## What a designer saw before

Measured on the tree at the base, the Cadence key file sourced, each move by
`xschem select instance <i> ; xschem move_objects dx dy stretch` on copies of the tree's own
sheets (222 of them: seven imported sheets on which a move ends the program are another item's
and were never started):

- of 8733 moves of one device (nine ways each), of the whole sheet and of two devices together,
  176 left the sheet with MORE slanted wires than it was loaded with: 143 of one device, 28 of
  the whole sheet, 5 of two devices;
- the whole sheet selected and moved with its wires was the sheet a move without the wires
  gives in 360 of 444 moves (222 sheets, two shifts);
- on arrangements made for the three cases (a T with the stem up, down, both ways, as long as
  the slide, shorter, slanted, a thick half; the pair of row S6 with five far ends): the half
  of the bar beyond the stem was left slanted by every sideways move of the device at the bar's
  end; the pair's move left the piece of the feed beyond the other device's pin slanted.

The suite of this commit run on the binary of the base (`run_suites.sh` with `XSCHEM=`): 21
of its 28 rows red with no display, 24 of 31 on the display arm. Green there are the rows
that say "as it was" (`T8`, `T13`, `P2b`, `P5`), `T2` (the base's drag makes a corner, a
proper joint too), the fixtures (`F1`) and the last row (`E1`).

## What changed

`insert_exit_stubs()` slides the wire at a moved pin (the leg) one grid out along the pin's
normal, puts a stub between the pin and the leg's new end, and used to move the end of every
wire that ends at the leg's far end with it. Three things are new.

**What ends at the far end is sorted before anything is moved.** `across`: a wire of some
length that lies across the normal, in the leg's own line. `nother`: every other wire.
`reach`: how far the longest wire that leaves the far end along the normal, the way the slide
goes, reaches. Then:

- only wires across the normal (the bare joint of issue 2390): decline, as before;
- a wire across the normal and `reach` at least one grid (a T with a stem): the search for a
  clean row stops at `reach`; the leg is slid ALONE; the stem is shortened to the piece
  beyond the leg's new end (it keeps the stem's record), and the short piece between the far
  end and the leg's new end is stored as a new wire with the stem's attributes. Where the stem's far end is the leg's new end nothing is cut;
- a wire across the normal and no such stem: decline, with a trace line of its own;
- no wire across the normal: the old drag of every end at the corner.

**The leg's run is followed over pins of devices that move.** While the far end lies on a pin
of a moving device and exactly one other wire ends there, in the leg's line and going on away
from the leg, that wire is a piece of the run (`run[]`). The far end of the run is sorted as
above and the pieces are slid together. Where the far end cannot be taken along (a pin of a
device that stays, no other wire there, a wire across the normal with no stem) the run's last
piece is cut one grid beyond the last moving pin: the part beyond the cut keeps the wire's
record and its place, the part up to the cut is a new wire on the run's new line, and a piece
one slide long ties the two (the place of the cut and the length of the slide are searched:
"What the second commit changed"). Where the last piece is no longer than a grid, the piece ties the
far end itself. `fluid_leg_was_landed()` (issues 1823, 1824) is asked for the leg and for each
piece of its run.

**A rigid move.** `fluid_wire_rode_whole(k)`: wire `k` lies within the moved image of one
wire of the START snapshot that the user selected whole. Where that holds for the leg, every
piece of its run and every wire that ends at the far end, the pass writes a trace line and
goes to the next pin.

Two builds. The first tied a run whose far end cannot be taken along AT that far end and slid
the whole run: on my arrangement with the far end on a capacitor that stays, the slid run
entered the capacitor and the pair's move, which the base makes, was refused. The second build
is the cut one grid beyond the moving pin; that move is made.

## Measured (the base against this commit)

Every probe is a start of xschem with no display, behind the batch's guard and lock; the
probes and their records are in the batch's own folder, not in the tree. A step counts as
"slanted" when its moved sheet holds MORE wires that are neither horizontal nor vertical than
the sheet as loaded (a wire slanted as drawn that the move shifts is not one more).

**One move, the Cadence key file sourced** (222 sheets, 8733 steps):

| | base | this commit |
|---|---|---|
| moves made | 8238 | 8242 |
| steps that ended with an error | 0 | 0 |
| steps with more slanted wires than loaded | 176 | 11 |
| made by the base, refused now | | 0 |
| refused by the base, made now | | 4 |
| undo not the loaded sheet / redo not the moved one | 974 / 1 | 974 / 1 |

- The 11: `test_inv.sch` (in two folders of the library, four moves each), `greycnt.sch`
  (two), `test_bus_tap.sch` (one). Each ends in the trace line `ROLLBACK to rigid diagonal
  relay`: a pin that sits ON a through wire, moved by the engine's last resort. The bytes are
  the base's. Another item's.
- The 4 made now: a device whose pins stand in a column, moved along the column, its feed
  ending on a pin that stays (`adc.sch`: one device alone and in a pair;
  `counter_6bit_ngspice.sch`; `loading.sch`). The base refused each because the slanted piece
  still touched a pin of that column. The netlist of each is the netlist the base gives the
  same device's other moves with the wires: the labels standing on its pins stay behind.
- The 227 steps whose saved bytes differ from the base's, by class: 163 slanted before and
  straight now, the netlist the same (132 of one device, 26 of the whole sheet, 5 of a pair);
  52 of the whole sheet, straight in both, the netlist the same (no stub now); 6 of the whole
  sheet on sheets that hold a wire drawn slanted (shifted with the sheet now); 2 of one device,
  straight in both, the netlist the same (a T with nothing to land on: declined at the first
  attempt, where the base came to a straight sheet by two rollbacks); the 4 made now.
- Two builds were measured; the record of the second is, step for step and hash for hash, the
  record of the first.

**Two moves, one after the other** (6816 steps): second move made 6390 by the base, 6396 now.
One second move the base makes is refused now: on `xnor.sch`, a device moved up and then a
second device moved right. The base makes that second move only from the sheet that holds its
own slanted wire: from the loaded sheet it refuses the same second move in the probe's three
other steps, and what it made took a transistor's source off the supply. The netlist after
both moves differs in 13 steps: that one, and 12 that hold one of the moves made now.

**Stock settings** (5590 steps): no step differs in any of the four hashes.

**The whole sheet selected and moved** (222 sheets, two shifts each), against the same move
without the wires:

| | base | this commit |
|---|---|---|
| `stretch`: the plain move's bytes | 360 of 444 | 444 of 444 |
| `stretch kissing`: the plain move's bytes | 334 | 410 |
| `stretch kissing`: not made | 27 | 28 |
| `stretch kissing`: made and different | 83 | 6 |

The 27 and the 6 are the same moves in both trees (see "Met beside the item"). The one more
that is not made: `switch_level_sim.sch` moved down, which the base made with eight more
slanted wires.

**Sheets with thick and plain pieces mixed** (the batch's generator over the tree's sheets):
8254 moves made in both; no netlist differs; no move made by one tree only; steps with more
slanted wires 158 before, 62 now, the 62 the base's bytes; no step holds more slanted wires
than the base's; the undo and redo figures are equal.

**My own arrangements** (1280 steps: the T dressed twelve ways, the pair with five far ends,
both settings of `autotrim_wires`, the refusal on and off, devices and pairs moved eight
ways): steps with a slanted wire 640 before, 184 now, all 184 on arrangements that hold a wire
drawn slanted; no move the base makes is refused; none the base refuses is made.

**The probes kept from the issue before** (a T in ten arrangements, the next moves): slanted
results 7 to 19 an arrangement before, none now; second moves not made 8 in both, the same
ones.

**`tests/headless/wireedit/`** (not registered; `run_wireedit.sh`): `WIREEDIT: ALL PASS` on
the base's binary and on this commit's. The runner leaves `untitled_unsaved_*.sch` files in
the tree's root; they were removed and are not in the commit.

## Rows

`tests/headless/test_exit_stub_no_slant_2393.tcl`, registered in both lists before
`headless/test_no_untitled_litter`. The fixtures are small sheets written by the suite: a
resistor at the end of a bar, the bar's joint dressed in twelve ways; the pair of row S6 of
`test_move_landing_1822_1824` with five far ends; a device with three pins in a column (a
symbol the suite writes into its scratch folder and deletes).

"base" = red on the base's binary; `m<k>` = red with that fault (next section).

| row | what it holds | seen red |
|---|---|---|
| `F1` | the fixtures as loaded: every pin on its net, no slanted wire but the drawn one | (a check of the fixtures) |
| `T1` | a T with a stem: the leg slid alone, the stem cut at the leg's new end, `autotrim_wires` on and off alike | base, m1, m6, m9 |
| `T2` | three wire ends meet at the leg's new end; a tidy by hand changes nothing | m1, m9 |
| `T3` | nine T fixtures moved nine ways, both `autotrim_wires`: no slanted wire that was not drawn | base, m6 |
| `T4` | the stem the other way: no stub, nothing dragged | base, m6 |
| `T5` | a stem shorter than the slide: no stub | base, m6 |
| `T6` | a stem as long as the slide: the leg meets the stem's far end, nothing cut | base, m5, m6, m9 |
| `T7` | a slanted third wire is no stem: no stub, the slanted wire untouched | base, m6 |
| `T8` | a slanted wire alone at the far end: taken along as it always was | m4, m9 |
| `T9` | a slanted wire beside a stem: the leg lands on the stem | base, m1, m6, m9 |
| `T10` | a pin whose normal lies (the device turned a quarter) | base, m1, m6, m9 |
| `T11` | a thick half, a thick stem: every piece as thick as it was | base, m1, m6, m9, m10 |
| `T12` | stems both ways: the one the stub goes to | base, m1, m6, m9 |
| `T13` | a plain corner: carried as it always was | m9 |
| `N1` | the next move (the device again, the device at the stem's end, the label at the feed's other end), both `autotrim_wires`, the refusal on and off | base, m1, m6 |
| `P1` | the pair of row S6: made, nothing slanted, the feed off the other device's pin | base, m3, m9 |
| `P2` | the pair with five far ends, armed and not, the refusal on and off | base, m1, m3, m6, m7, m9 |
| `P2b` | `autotrim_wires` off and a far end that cannot be taken along: as it was | (holds "as it was") |
| `P3` | the next move after the pair's | base, m3, m6, m7, m9 |
| `P5` | a pin of the other moved device that is on the feed's own net stays on it | (holds "as it was") |
| `P4` | the feed up a column of the moved device's own pins: made, the run slid off the column | base, m3, m9 |
| `P4b` | ... and the move says which pins left their nets (display arm) | base |
| `W1` | the whole sheet moved, plain and armed, four ways: every wire the loaded one, shifted | base, m2 |
| `W1b` | ... and the saved bytes are those of the same move without the wires | base, m2 |
| `W2` | one device short of the whole sheet | base, m2 |
| `W3` | a selection that leaves copper behind at the far end keeps its stub (three corners: the base's wires exactly; a T) | base (the T), m1, m6, m9 |
| `W4` | the device with its leg and every wire at the far end | base, m2 |
| `X1` | the trace line for each case | base, m2, m3, m4, m6, m7, m9 |
| `K1` | the T with a real pointer and the key `m` (display arm) | base |
| `K2` | the pair with a real pointer and the key `m` (display arm) | base |
| `E1` | nothing left in the scratch folder (a refused move leaves a copy of its trace there) | m3, m7, m9 |

## Runs of the suite

Each start behind the batch's guard and lock, through `tests/headless/run_suites.sh` with
`env -u DISPLAY AUDIT_DISPLAY=private` (a private Xvfb from :200 up, 1920x1080x24, openbox):

| arm | rows | verdict |
|---|---|---|
| no display (`--nogui`) | 28; two `skip:` lines name the three rows that need a display | `RESULT: ALL PASS (28 checks)` |
| display | 31 | `RESULT: ALL PASS (31 checks)` |
| display with the log on (`--logdir`) | 31 | `RESULT: ALL PASS (31 checks)` |
| display, in one kept test home after `test_move_landing_1822_1824` and `test_f3_command_options_2390` | 31 | `RESULT: ALL PASS (31 checks)` |

The window manager live on the display arm was openbox. The first run with the log on had one
red row, `P4b`: with the log on the Command window also carries each command as it is
logged, and the row read one line more than the move's. The row was at fault; it reads the
lines that begin with `move`. The four runs above are after that edit.

## Faults put in, each seen red in the row that is there for it

Each fault is one edit of a copy of `src/move.c`, compiled to one object and linked with the
tree's other objects into a binary BESIDE the tree (the tree's own binary is the build of this
commit throughout); the suite was run on it with no display. `m0` is the source as it is,
built the same way.

| | the fault | rows red |
|---|---|---|
| m0 | none | none (28 pass) |
| m1 | the stem is not cut: the leg lands on its middle | T1 T2 T9 T10 T11 T12 N1 P2 W3 |
| m2 | the rigid rule is off | W1 W1b W2 W4 X1 |
| m3 | the run is not followed over a moving pin | P1 P2 P3 P4 X1 E1 |
| m4 | a slanted wire counts as a wire across the normal | T8 X1 |
| m5 | a stem as long as the slide is not enough | T6 |
| m6 | no wire is sorted as across the normal: every end at the far end is dragged | T1 T3 T4 T5 T6 T7 T9 T10 T11 T12 N1 P2 P3 W3 X1 |
| m7 | the run is never cut beyond the moving pin: slid whole, tied at its far end | P2 P3 X1 E1 |
| m9 | every wire counts as the user's own, moved whole | T1 T2 T6 T8 T9 T10 T11 T12 T13 P1 P2 P3 P4 W3 X1 E1 |
| m10 | the far piece of a cut stem takes no attribute of the stem | T11 |

## Rows and sentences that held the opposite

Searched: every suite under `tests/headless/` and `tests/headless/wireedit/` and every paper
under `doc/claude/` that names the pass or its trace line.

- No ROW held the opposite: the rows `F2390-M1` to `M7` and `K4`, `K8` of
  `test_f3_command_options_2390.tcl`, row S6 of `test_move_landing_1822_1824.tcl` and the
  suites that name the pass are green on this commit as they stand (runs below), and the
  wireedit suites say what they said.
- `doc/claude/issues/2390-*.md`: one sentence of "What it does now" and two Limits said that
  a T is dragged slanted and that a far end on a moving pin is not covered. They now say where
  that ended (this issue). Reason: both are cured here.
- `doc/claude/WIRING.md`: section 1.3 (what the pass may leave), the pass's row in section 4,
  item 24 of section 7 and item 20 of section 11 described the drag of every end at the far
  end and listed the T as open. Rewritten to what the pass does; what stays open is named.
- `tests/headless/wireedit/test_wireedit_31_tapped_leg_connectivity.tcl`: its header said the
  other half of a tapped wire is dragged with the leg. Its rows ask only that the nets hold,
  and pass unchanged; the sentence now says the tap is cut where the slid piece lands.

## Families and fences

Each list through `tests/headless/run_suites.sh`, once with this commit's binary and once
with the base's (`XSCHEM=`), the suites being this commit's.

- **The move family** (67 suites of `tests/headless/` that name the pass, the connected
  move, its landing, its refusal, its undo or the fluid passes; 23 of them, older
  `test_fluid_*` suites, are not registered): no display 46 pass, none red,
  21 skip themselves (they need a display); display arm 66 pass, none red, 1 skips itself
  (`test_placement_wire_gate`, by its own text). The verdict lines of the two binaries are
  the same, line for line, on both arms.
- **`test_f3_command_options_2390`**: `ALL PASS` with 47 checks (no display), 80 (display)
  and 83 (`--logdir`), the same with both binaries.
- **Fences**, after the last edit of a paper they read: `test_issue_stamp`,
  `test_home_isolation`, `test_startup_quiz`, `test_selflog_grep_guard`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`: all pass with no display and
  on the display arm. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  The batch's check of the registration lists: no entry twice, both lists end in
  `headless/test_no_untitled_litter`. `test_fluid_capture_1817` (in the family above) has
  nothing new to see: C reads no Tcl variable it did not read.
- Not run: the whole regression (the batch runs it once, after the join).

Searched before building, for a question the user kept: the 22 issue files that name the
pass (none carries a kept ruling) and the ledger (`owed.sh show`, read only). The ledger holds
one open ruling on the subject, filed by the port in the other tree: that tree declines at
every T (its own issue), where this tree dragged and left a slanted wire. It is about what
the other tree keeps; this commit changes this tree's side of that sentence (it slides alone
and cuts the stem, or declines where there is nothing to land on), so the next port meets it.

## Quiz

No question: nothing new for a designer to do or to find. The same moves leave the same
copper without the slanted wire, and the one new sentence a designer can meet is the existing
one of a move that left pins on another net. `test_startup_quiz` passes on both arms: no question of the bank is made wrong.

## Join

- `src/move.c`: `insert_exit_stubs()` from its first local of the pin loop to its last line;
  one sentence of the comment at its call in `move_objects()`; a forward declaration and a
  constant before the function; `fluid_wire_rode_whole()` after `fluid_wire_is_users()`. An
  item beside this one that changes `insert_exit_stubs()` meets these lines: the order of the
  tests in the pin loop is (1) one wire end on the pin, (2) that leg across the normal, (3)
  the run over moving pins, (4) the far end on a fixed pin, (5) the sort of what ends at the
  far end, (6) the rigid test, (7) the decline or the bridge, (8) the search for a row, (9)
  the write. A test added for a pin that sits ON a through wire belongs before (1), where no
  wire END is on the pin.
- `tests/run_regression.tcl`: one line in each list before `headless/test_no_untitled_litter`.
- `doc/claude/issues/NUMBERING.md`: 2393 TAKEN AHEAD of the pointer, after the entry of 2391;
  the pointer line is not moved. The items beside took 2392 and 2394.
- `doc/claude/WIRING.md`: one sentence in section 1.3; the row of `insert_exit_stubs` in
  section 4; item 24 of section 7 from "What the pass does about it" to the paragraph on the
  other places; item 20 of section 11.
- `doc/claude/issues/2390-*.md`: one sentence of "What it does now" and two Limits.
- `tests/headless/wireedit/test_wireedit_31_tapped_leg_connectivity.tcl`: its header comment.
- `doc/claude/TEST_LESSONS.md`: one subsection at the end of section 4.

## Decisions that are the user's

The issue file's section `Open`: which selections count as rigid; the feed across a moving
pin with `autotrim_wires` off; the whole sheet moved while armed for touching pins; a look on
the designer's own screen.

## Met beside the item

- **The whole sheet moved while armed for touching pins leaves selected labels behind.** On
  some sheets of the tree a label that stands on a device's pin stays where it was though it
  was selected. In both trees 27 of the 444 moves of the probe are refused for it and 6 are
  made and are not the shifted sheet. Older than this issue and not of this pass. One move
  more is refused now (`switch_level_sim.sch`, down): four supply labels stay behind, and
  the base made the move only because its stubs had pulled the wires off them. The issue's
  section `Open`, item 3.
- **The sentence of a move that left pins on another net** is said in the Command window, so
  a run with no display has nothing to read; row `P4b` runs on the display arm and prints a
  `skip:` line elsewhere, as the rows of issue 2352 do.
- **The figure `newslant` of the probe kept from the issue before** counts a slanted wire at
  a PLACE where the loaded sheet had none, so a wire drawn slanted that a move shifts counts
  as new. The figures above count by number; `doc/claude/TEST_LESSONS.md` has the lesson.

## What is left

- The five items of the issue's section `Open`, and its Limits (a pin of a moving device that
  is on the feed's own net in the middle of a run; a T with nothing to land on gets no stub;
  the pieces of a slid run stay pieces; the short piece of a cut stem is not selected; a feed
  across more than eight moving pins; no clean place for the cut and the tie).
- The 11 steps of a pin on a through wire, and the label at a feed's far end: another item's.
- The seven imported sheets on which a move ends the program: another item's; never started
  here, so nothing above is measured on them.
- The faults were run with no display only; rows `P4b`, `K1`, `K2` have no fault of their
  own (they repeat `P4`, `T1` and `P1` by another road).
- No whole regression was run for this commit (the batch runs it once, after the join).
- A look on the designer's own screen is not recorded in the ledger by this commit.

## The repair, part one

The repair of the first commit is ONE commit on top of it; it was built in three parts, kept
here in the order they were made. Where a part below says "the second commit" or "the third
commit" it means that part: the commits of the parts were joined into the one.

What was wrong in the first commit, and what the second commit does about it. The
sections above describe the first commit except where they point here; the issue file and
`doc/claude/WIRING.md` hold the last state. Measured on another machine than the figures
above (another compiler; BEFORE is the base `396cca1f1` built there), and with the move as
the Cadence key `m` makes it, `xschem move_objects dx dy kissing stretch` (it also arms the
short wires at touching pins), FIRST, the plain `stretch` second.

**What was wrong.** (1) The cut of a run and its tie piece were laid without asking what
stands there: the guards were asked the stub and the slid line's two ends only. A wire of
another net through the cut point, a wire end or a label where the slid cut lands, a wire
through the slid place of the crossed pin: the move was refused where the base made it (with
one slanted wire), and with `fluid_enforce_invariants` 0 the two nets were joined (a tie six
grids long lay along the other net's wire). (2) A feed across nine moving pins was slid off
eight and left on the ninth. (3) With a stem picked together with the device, the stem's
record stayed on the short piece at the old joint: the next move of the same selection left
the long piece behind.

**What changed** (`insert_exit_stubs()`; three helpers above it):
- per distance of the outward search, for a run: each piece end at the slid place of a
  moving pin is asked for a wire of another net label through it
  (`exit_stub_point_on_foreign()`); the slid line for a pin of any instance
  (`exit_stub_pin_on_piece()`); the tie for a wire of another label that ends on it or goes
  through one of its ends (the cut point is one) and for a pin beyond its start. A place that
  is not clean is not taken: the cut is tried further along the last piece
  (`EXIT_STUB_CUT_MAX` places, short of the piece's far end, never through a device that
  stays), then the next distance;
- a run of more pieces than `run[]` holds: nothing is slid at that pin;
- with `fluid_enforce_invariants` 0, at both of these declines the leg alone is slid the way
  the base slides it (`exit_stub_drag_corner()`), so that no pin stays on the feed's net that
  the base took off it;
- the piece of a cut stem BEYOND the leg's new end keeps the stem's record;
- the comment that called a short onto other copper "the only failure mode ... exactly what
  the foreign-lab guard rejects" says what is asked and what is not.

**Rows added**: `Q1` (seven arrangements with other copper, a label or a wire end where the
cut and the tie would land: made, straight, nets kept, all four ways alike), `Q2` (no clean
place: refused with the refusal on, the base's wires with it off), `L1` (eight pins, nine
pins), `S1` (the move again on what is still selected). **Rows changed**: `P4` no longer reads
where the wire label stands (a label that was not picked may or may not be carried: issue
2394's rule; the wire has its net name only from that label, so the nets prove it is on the
wire); `K1`, `K2` wait for the thing they expect with a bound before each read of the sheet
and list what did not come in time.

**Faults put in** (one edit each of a copy of `src/move.c`, built beside the tree):

| | the fault | rows red |
|---|---|---|
| m0 | none | none (32 with no display, 35 on the display arm) |
| mq1 | the tie piece is not asked what it lands on | Q1 |
| mq2 | the piece ends at the slid places of the moving pins are not asked | Q1 |
| mq3 | no pin is asked on the new line of a slid run | Q1 |
| mq4 | the cut is tried one grid beyond the pin only | Q1 |
| mq5 | with the refusal off a run with no clean place stays on the pin | Q2 |
| ml1 | a run beyond the limit is slid in part | L1 |
| ml2 | beyond the limit nothing is slid with the refusal off either | L1 |
| ms1 | the short piece of a cut stem keeps the stem's record | S1 |
| mk1 | the stem is not cut (display arm too) | T1 T2 T9 T10 T11 T12 N1 P2 S1 W3, and K1 |
| mk2 | the run is not followed over a moving pin (display arm too) | P1 P2 P3 P4 Q1 Q2 L1 S1 X1 E1, and P4b K2 |

The suite on the base's binary: 25 rows red of 32 with no display, 28 of 35 on the display arm
(the four new rows among them); on the first commit's binary the four new rows are red and
the other 28 pass.

**Measured, the base against the second commit, the move as `m` makes it:**
- arrangements by hand (foreign copper where the cut and the tie land; the
  run at eight pins and beyond; a T with something at the leg's new end), `autotrim_wires`
  on and off, the refusal on and off: no two nets joined, no pin off its net, no slanted wire
  that the base does not leave; ONE move the base makes is refused (the arrangement of row
  `Q2`, the issue's Limits);
- one move on the tree's own sheets (8733 steps, the seven imported sheets left out): a move
  that leaves MORE slanted wires than the loaded sheet has: 165 steps on the base, 0 now; a
  move the base makes and this one refuses: 1 (`switch_level_sim.sch`, the whole sheet moved
  down and right while armed for touching pins: selected labels on pins stay behind, the
  issue's Open 3); netlists that differ: 0; undo figures equal;
- two moves in a row on 30 sheets (591 second moves): second moves the base makes and this
  one refuses: 5, the same 5 on the first commit's binary. In each the base's first move
  left a slanted wire. Two (`test_ac.sch`, `test_ac_xyce.sch`: instance 7 left 50, then up
  40) are refused by the base too when it is given the straight sheet. Three
  (`comp_65nm.sch` and `comp3.sch`: instance 33 down 10, then up 40; `opamp_65nm.sch`:
  instance 0 up 10, then up 40) the base MAKES from the same straight sheet: there the run is
  slid off a pin of the moved device itself that is on the feed's own net, the pin leaves its
  net and the move is refused (the issue's Limit on such a pin: it is not always "made").
  Not cured here; the cure is to end the run at a moving pin that was on the fed pin's net at
  the start (the START partition knows it);
- the move again with the selection kept (180 sequences, each form): no second move refused
  that the base makes, no slanted wire after the second move (the base: 56), no net changed.


**Runs on the last state** (each through `tests/headless/run_suites.sh`, a private display):
the suite ALL PASS with no display (32 checks; two `skip:` lines name `P4b`, `K1`, `K2`), on
the display arm (35) and with the log on (35), and on the display arm in a used test home
after `test_move_landing_1822_1824` and `test_f3_command_options_2390`; those two and
`test_fluid_capture_1817` pass on the three arms; the suites of
`tests/headless/wireedit/` by their runner: `WIREEDIT: ALL PASS`; the move family (65 more
suites): 43 pass and 21 skip themselves with no display, 63 pass and 1 skips itself on the
display arm and with the log on; ONE is red on all three arms, `test_start_line_print_exit_code_2190`
(rows about a PDF print that wrote its file: the conversion to PDF does not end well on the
machine these runs were made on), and it is red in the same rows in the base's own tree
there; the six fences pass on both arms. No whole regression was run.

## The repair, part two

**What was wrong.** A feed that ends on a moving pin of its OWN net and goes on beyond it (the
bulk of a transistor tied to its source by a wire that goes on; two moved devices on one net)
was followed over that pin like a feed laid across a foreign pin, and slid off it. The move's
own check then saw that pin leave its net. With the plain form of the move the END laid the
move again another way; with the user's form (`m`, `kissing stretch`, which may add a wire
at a touching pin) it refused the move. Three second moves over the tree's sheets that the
base makes were refused so: comp_65nm.sch and comp3.sch (instance 33 down 10, then 40 up) and
opamp_65nm.sch (instance 0 up 10, then 40 up).

**What changed** (`insert_exit_stubs()`, `exit_stub_start_net()` in `src/move.c`). The pass
reads the net each pin had when the move began (the START snapshot's names). A moving pin
that was on the fed pin's net ends the run, and nothing is pulled off it, as nothing is
pulled off the pin of a device that stays: with no run before it the pass lays nothing at
that pin, with a run before it the run is tied there. The trace says `DECLINE ... the leg's
far end is on a moving pin of the leg's own net; nothing is pulled off it`.

**Rows.** `O1` (another pin of the moved device itself: 40 down, 40 up, then the device again
four ways), `O2` (the chain of row `P5` with the user's form and the next move), each with
the user's form first and the plain one second, the refusal on and off; `Q3` (the cut is laid
at the sixth place along the feed where the first five are taken, and nothing is laid where
six are).

**Faults put in** (binaries built beside the tree; the suite with no display, 35 checks green
on the source as it is, 38 with a display):

| fault | red rows |
|---|---|
| the run is followed beyond a moving pin of the feed's own net | `O1` `O2` |
| the run ends there, but the corner at that pin is pulled off it | `O1` |
| the cut is tried at five places | `Q3` |
| the cut is tried at seven places | `Q3` |
| `src/move.c` of the commit before this one | `O1` `O2` (both arms) |

**Measured** (the base against this commit; the user's settings; this machine).
Two moves in a row over the tree's sheets, the user's form (6816 steps, 198 sheets): first
move made 6176 and 6180, second move made 6312 and 6316; a second move the base makes and
this commit refuses: none; refused by the base and made now: 4 (cmos_inv.sch); steps with a
new slanted wire after both moves: 183 and 37, each of the 37 a step where the base has one
too (logic_test.sch, rom2_ctrl.sch, test.sch); the netlist's text differs in 8 steps
(xTAG-ucont.sch), the circuit in none (the pins grouped by net, automatic names left out).
The shorter probe that moves the same device again (591 second moves): the user's form 525
and 525 made, the three second moves named above made now with nothing slanted and the nets
kept, two refused that the base makes (test_ac_xyce.sch, test_ac.sch: Limits); the plain form
521 and 524, one refused (LD2QHDX4stef.sch: Limits).
One move (8733 steps), "made" read as "the moved sheet is not the sheet one undo gives". The
user's form: made 8071 and 8073; steps with more slanted wires than the loaded sheet 165 and
0; made by the base and refused now: 1 (switch_level_sim.sch, the whole sheet armed for
touching pins, as before this commit); refused by the base and made now: 3 (cmos_inv.sch
twice, the circuit as loaded; xTAG-ucont.sch, below). The plain form: made 8177 and 8192;
more slanted 176 and 11 (the eleven of a pin ON a through wire); refused now: none; made now:
15 (the four of before; bandgap.sch twice, cmos_inv.sch twice, test_nmos_sizes.sch, the
circuit as loaded in these five; xTAG-ucont.sch six times, below).
The counts of moves "made" earlier in this receipt were read from the probe's own field,
which compares with the file's bytes and says "made" for a refused move on a sheet whose
load-and-save differs from its file; by the reading above the commit before this one stood
at 8071 and 8070 (the user's form) and 8177 and 8181 (the plain form), the same steps named.
The first-move counts of the two-move probe are of that field too; its second-move counts
compare with the sheet after the first move and are not affected.
Two things seen in these runs are in the issue's Limits: xTAG-ucont.sch, U1 50 to the left
(made now; two pins that were on no net are on GND and V3_3 by a landing the move's own
check accepts, in the base's trace too), and, plain form only, U2 of that sheet moved five
ways (made now; the label on its pin WP stays behind).

**Runs on the last state** (each through `tests/headless/run_suites.sh`, a private display,
the temporary folder under `/var/tmp`): the suite ALL PASS with no display (35 checks), on
the display arm (38) and with the log on (38), and on the display arm in a used test home;
the three nearest suites pass on the three arms; `WIREEDIT: ALL PASS`; the move family (65
more suites): 44 pass and 21 skip themselves with no display, 64 pass and 1 skips itself on
the display arm and with the log on; none is red. `test_start_line_print_exit_code_2190`,
red in the runs of the section above, passes with the temporary folder under `/var/tmp` (the
machine lets the PDF converter write only there); it was not a fault of a tree. The six
fences pass on both arms. No whole regression was run.

## The repair, part three

**What was wrong after part two.**
1. *A device with ties along its pin column lost its second move.* A device with five pins in a
   column, the third, fourth and fifth tied by two wires along the column and fed on down the
   column, moved 40 to the left and then 40 down with the user's key `m`: the second move was
   refused, and with the refusal off two labelled nets became one. The tree before made both
   moves. Part two had stopped sliding a feed off a moving pin of its own net, so the ties now
   stayed in the pin column; the cause of the refusal is older and sat in the grab of the move:
   at the middle pin the two ties are a straight run through the pin, and the grab left them
   alone as it leaves a bus that a pin taps (`wire_through_tap_arm()`, `select.c`). They were
   held at the middle pin's old place and stretched from there.
2. *The pass's own cut and tie could join two nets or free a pin.* On nand2.sch (the lower
   transistor moved 70 down, the refusal off) the short wire that the bulk pin gets back to the
   label standing on it was laid along the drain's feed; the pass took the two for the bulk's
   run, cut and tied it, and the label's net ended on the upper transistor's source with the
   drain off its feed. On an arrangement of three resistors the own wire of a crossed pin was
   taken for the stem of a T, cut, and the next device was then slid off its net.
3. *With `fluid_editing` off and the Options toggle `wire_exit_stub` on* the new run, cut and
   declines were live with no net names to read and nothing behind them to refuse: a made move
   took a pin off its net or left one on the feed.

**What part three does.** (1) A run whose two arms both end on pins of what moves is grabbed at
the middle pin like any wire end (`point_on_selected_inst_pin()`), with `fluid_editing` on. (2)
A run is tied only where no pin of another net stands on its last piece beyond the last crossed
pin (`exit_stub_other_net_pin_on()`), and a T whose far end lies on a moving pin of another net
is not slid onto; in both nothing is slid, the move is refused, and with the refusal off the
corner is dragged as it always was. (3) With `fluid_editing` off the pass, and the grab, are
the ones they were.

**Why the cause and not the tree before's wires.** The tree before laid such ties outside the
column, a stub at each pin. It got there by accident: its stub pulled the next pin off its net,
both of its attempts were given up, and its last resort laid the ties. Copying that would have
meant a pass that fails on purpose or a re-lay of its own at every tied pin, which changes the
straight feed of rows `O1` and `O2`. The cure of the cause leaves those as they are.

**Rows.** `O3`, `Q4`, `Q5`, `G1` new; `Q3`'s comb carries a capacitor, so that a join of the
feed with the comb shows in the pins' nets. The suite: 39 checks with no display, 42 on a
private display. On the binary of part two the four new rows are red and no other. A fault put
in for each (one object and one link beside the tree): the middle pin's run left ungrabbed:
`O3` red alone; the run that is another net's wire tied again: `Q4` alone; the T on a pin of
another net slid onto again: `Q5` alone; the branch for `fluid_editing` off never taken: `G1`
alone; the questions for another net's copper on the slid line and the tie both off: `Q1`,
`Q2`, `Q3`, and `Q3`'s net column is 0 with the refusal off (it stayed 1 before the capacitor).
`G2` came last, with the grab's rule put behind `fluid_editing`: the wider probe of the toggle
path (below) showed the grab's rule alone taking the middle pin off its net there.

**Measured** (the user's key file and settings unless said; the tree before and part two from
records taken earlier on this machine with the same probes; seven sheets that die in every tree
by an older cause are left out of the whole lists, as before).

| what | the tree before | part two | now |
|---|---|---|---|
| single moves, `m`, 8733 steps: made | 8071 | 8073 | 8073 |
| ... made before, refused now | | | 1: switch_level_sim.sch, the whole sheet |
| ... end with more slanted wires than loaded | 165 | 0 | 0 |
| two moves, `m`, 6816 steps: second move made | 6312 | 6316 | 6316 |
| ... second move made before, refused now | | | 0 |
| the same device again, `m`, 445 tries: second move made | 386 | 385 | 385 |
| ... made before, refused now | | 10 | 10 (the ten of the issue's Limits) |
| single moves, plain form: made | 8177 | 8192 | 8192 |
| two moves, plain form: second move made | 6390 | 6404 | 6404 |
| ... made before, refused now | | 1 | 1: xnor.sch (Limits) |

- The device with two ties (the sheet of row `O3`), with a real pointer and the key `m` on a
  private display: 40 left made, 40 down made, nothing slanted, every pin on its net, two `u`
  give the sheet back; the same with `fluid_enforce_invariants` 0.
- With `fluid_enforce_invariants` 0, single moves by `m`: steps where the tree before keeps
  every pin on its net and this one does not: 1, the whole sheet of switch_level_sim.sch; the
  step on nand2.sch is not among them any more. Two moves: 0.
- **What the two new guards cost with `fluid_enforce_invariants` 0.** Where a guard finds the
  run to be another net's wire, the corner is dragged as the tree before drags it, and a
  slanted wire is back. Single moves that end with more slanted wires than the loaded sheet
  has: the tree before 314, part two 0, now 117. In 116 of them no tree keeps the pins on their
  nets (they are moves that every tree refuses with the refusal on); in 30 of them the tree
  before itself ends with no slanted wire. With the refusal on the count is 0.
- The toggle alone (`fluid_editing` off, `wire_exit_stub` on): 4160 lines of moves on small
  sheets with ties and feeds along a pin column, and the 8 lines of row `G1`'s sheets: equal to
  the tree before's record line for line, wires included.
- A sheet the probes could not use as its own witness: nand2.sch holds two instances named
  `m1`; a probe that asks nets by instance name answers for the first.

## The repair, part four

Made on the tree that holds all four items of this round (issues 2392, 2395, 2393, 2394), so
that the label's rule of issue 2394 was in the tree when this one was written.

**What was wrong after part three.** *A label nobody picked on a tied pin rode with the device
and left its short wire with a free end.* The device with five pins in a column, the third,
fourth and fifth tied and fed on down the column, a net label on the fourth (the middle tied
pin), the device alone picked and moved 40 to the right with the user's key `m`: the label was
carried to the pin's new place, the short wire that the move makes for a pin that touches
something that stays was left from the label's OLD place to the pin with nothing on its far
end, and the next move 40 down was refused (the label now stood in the pin column). The tree
before left the label where it stood, on the far end of that short wire, and made the next
move. The cause: part three lets the ties ride with the device (`select.c`), and the label's
own rule (`label_ride_capture()`, `move.c`) takes a label along with any wire the move carries
when nothing that stays holds its place. Before part three the ties were what held it.

**What changed (`src/move.c` only).** `label_ride_on_carried_pin()`: a label that is not
picked, on a pin of a device that moves, with a wire on that place that the move carries whole,
is not a rider. It is asked in the connected drag only (the only form that makes the short
wire), before a rider is recorded. The ties still ride (rows `O3`, `G2` unchanged). The rule of
issue 2394 for a wire that the move holds by one end is untouched: a label on the held end goes
with the pin, a label elsewhere on such a wire stays if its place is still on its net. Where a
wire carried whole and a wire held by one end meet at the pin, the label stays.

**Rows.** `B2393-O4` (the device with ties and a label on its middle tied pin: three first
moves and the next move after each; where the label stands, the wires after the first move)
and `B2393-O5` (the library's `nmos4`, drain, bulk and source tied, a label on the bulk, the
source fed on down from a label, the gate on a wire: 40 left and 40 right back, the loaded
sheet again). Both red on the binary of the tree before this commit (the suite's other rows
green there), both green after.

**Measured, the user's form with the user's key file, the refusal on, against the tree
before the item** (two probes of small arrangements, and that tree's records of them):
- The arrangements with ties and feeds: no line that was made, straight and with its nets kept
  there is refused, slanted or on other nets now. The six second moves of the label on the
  middle tied pin that part three lost are made.
- The label on the middle tied pin with and without a feed, on either end pin of the ties, on
  a device with one tie, at the far end of a wire that ends on the middle pin: no second move
  lost; after a move the label stands where it stood (read from the instances' places). A
  label picked with the device rides with it.
- The PDK's four-pin transistor with drain, bulk and source tied, a label on the bulk and the
  source fed on down: 40 left and 40 right back gives the loaded sheet; the second move 40
  right after each of the six first moves that are made is made (none in part three's tree,
  five in the tree before).
- One undo gives the sheet back after every move of both probes.
- The whole lists over the tree's own sheets, the user's form, the refusal on (single moves,
  8733 steps over 222 sheets; two moves in a row, 6816 steps over 198 sheets; the seven sheets
  that end the program by an older cause left out): against the binary of the tree before
  this commit no line differs, the hash of the moved sheet and the move's sentence included.
- The item's suite 42 checks with no display, 45 on a display and with a log folder. The
  suites of issues 2392 and 2394, `test_move_landing_1822_1824`, `test_label_ride`,
  `test_label_ride_net_1831`, `test_label_strand_oracle` and `test_add_wire_label` green on the
  three arms; the wire-edit runner ALL PASS.

**Not measured.** The plain form and the refusal off over the whole lists (the new question
is not asked in the plain form; the two probes of small arrangements hold both and lose no
line). A label on a pin of a moving device under a wire that the move holds by one end only
is issue 2394's and was not changed or measured again beyond that issue's suite.

## The repair, part five

**What was wrong after part four.**
1. *A move the tree before refuses was made, with a free pin on the label's net.* The device
   with ties over its first three pins, a label nobody picked on the middle one, moved 40 up
   its column with the user's key `m`: the label stays on its short wire (part four), the free
   fourth pin comes down on the label's place, and the move's check took that as the user's own
   landing: made, the pin on the label's net, nothing said; moved back, a wire nobody drew
   stayed. Traced in both trees: the tree before's check prints the same `landing:` line for
   that pin and counts no device short either (`p2_merges=0`); it refuses for another reason,
   `net change 1 (a pin off its net)`: its own layout of the ties, which it held at the pin's
   old place, takes two tied pins off their net. With the ties riding nothing is taken off,
   and only the landing was left to answer.
2. *A wire the user picked with the device left the label behind.* Part four's question asked
   for any wire carried whole on the label's place; a wire picked with the device that passes
   the pin and goes on is carried whole too, the label stayed inside it, and the move back took
   the label 40 off its pin.

**What changed (`src/move.c` only).**
- `label_ride_on_carried_pin()` asks for a TIE: a wire carried whole whose two ends both stand
  on pins of what moves (`label_ride_moving_pin_at()`). A picked wire that goes on elsewhere
  carries its label as before.
- `label_ride_capture()` lists, at every start of a move, the net labels and sheet pins that
  stand so (`fluid_kept_label[]`), and `fluid_user_picture()` leaves them out of what stood: a
  pin of the moving device that comes down on such a label is shorted to the labelled pin over
  the short wire of this very move, and that is no landing. Nothing else of the landing rule
  is touched.

**Rows.** `B2393-O4`, `B2393-O5`: the pin's label first in the sheet with a name of its own
(the first label of a net names it), the loaded nets held. New: `B2393-O6` (the move up the
column, a label and then a sheet pin: refused, the sheet as loaded; with the refusal off only
that the program is there), `B2393-O6b` (what it says, display arm), `B2393-O7` (a picked wire
that passes the labelled pin: the label goes with the pin, 40 right and 40 back is the loaded
sheet). The three new rows red on the binary of the commit before (3 FAILED, 45 passed, on a
display), all green after.

**Measured, the user's form, the refusal on.**
- A probe of small arrangements of a label nobody picked on a pin of a moved device,
  against the tree before the item: of the first moves it refuses that were made with other
  nets, two are left: a wire that stays and passes the labelled pin, and a pin of a device
  that stays on the labelled pin. In both the free pin comes down on copper that stood there,
  which is a landing by the rule as it is in the tree before too (its trace prints the
  `landing:` lines for them and refuses for a pin off its net). Not changed: that is the
  landing rule's own ground.
- The arrangements with a picked wire and no tie: every line equal to the tree before's.
- The two probes of part four: no line changed.
- The whole lists over the tree's own sheets (single moves and two moves in a row, the seven
  sheets left out): no line differs from part four's records.
