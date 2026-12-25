# R15-B8b: the exit stub of a device moved with its wires leaves no slanted wire (issue 2393)

Function changed: `insert_exit_stubs()` (`src/move.c`). Function added: `fluid_wire_rode_whole()`
(`src/move.c`, static, beside `fluid_wire_is_users()`), with the constant `EXIT_STUB_RUN_MAX`.
No Tcl proc is changed; no Tcl variable is newly read by C.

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
  between the far end and the leg's new end, and the piece beyond is stored as a new wire
  with the stem's attributes. Where the stem's far end is the leg's new end nothing is cut;
- a wire across the normal and no such stem: decline, with a trace line of its own;
- no wire across the normal: the old drag of every end at the corner.

**The leg's run is followed over pins of devices that move.** While the far end lies on a pin
of a moving device and exactly one other wire ends there, in the leg's line and going on away
from the leg, that wire is a piece of the run (`run[]`). The far end of the run is sorted as
above and the pieces are slid together. Where the far end cannot be taken along (a pin of a
device that stays, no other wire there, a wire across the normal with no stem) the run's last
piece is cut one grid beyond the last moving pin: the part beyond the cut keeps the wire's
record and its place, the part up to the cut is a new wire on the run's new line, and a piece
one slide long ties the two. Where the last piece is no longer than a grid, the piece ties the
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

- The four items of the issue's section `Open`, and its Limits (a pin of a moving device that
  is on the feed's own net in the middle of a run; a T with nothing to land on gets no stub;
  the pieces of a slid run stay pieces; the far piece of a cut stem is not selected).
- The 11 steps of a pin on a through wire, and the label at a feed's far end: another item's.
- The seven imported sheets on which a move ends the program: another item's; never started
  here, so nothing above is measured on them.
- The faults were run with no display only; rows `P4b`, `K1`, `K2` have no fault of their
  own (they repeat `P4`, `T1` and `P1` by another road).
- No whole regression was run for this commit (the batch runs it once, after the join).
- A look on the designer's own screen is not recorded in the ledger by this commit.
