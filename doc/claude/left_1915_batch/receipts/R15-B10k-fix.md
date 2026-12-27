# R15-B10k — issue 2386: no hook of wire with a free end is left after a block is dragged together with a wire drawn from a pin that carries a net label

Records outside the tree: `/home/analog/gbs15/R15/B10/k/` (probes `probe*.tcl`, what the tree
before answered `m_before*.txt`, traces `trace_before_*.txt`, the mutants `mut/`, the runs `fam/`,
`s_*.out`, `before_*.out`). The longer account: `/home/analog/gbs15/driver/build15_B10k.md`.

## Functions and files changed or added

- **First commit: no function of the program is changed or added.**
- **Second commit** (after a second reading found one door of the hook still open; its section is
  below): `src/move.c`: ADDED `label_ride_start_end_stays_at()` (static); CHANGED
  `label_ride_drop_tails()` (the one line that stops the walk's later steps, and its comment block).
  In the suite: ADDED `door`, `doordrag`, `doorexp`, `realdoor`, the symbol `blk2386d.sym`; rows
  `D1` to `D3`, `K1` to `K4`, `C4b`; `P3` and `R3` read one value more. Papers: the issue file, the
  one line of `NUMBERING.md`, one line in issue 2397's file, `WIRING.md`, `TEST_LESSONS.md`.
- `tests/headless/test_no_hook_left_after_a_drag_2386.tcl` (new), registered in both lists of
  `tests/run_regression.tcl` directly after the suite of issue 2397.
- Papers: `doc/claude/issues/2386-…md`, `NUMBERING.md` (one line), `doc/claude/WIRING.md` (a
  paragraph in section 7 item 24 after the one of issue 2397; entry 22 of section 11),
  `doc/claude/TEST_LESSONS.md` (a section after the one of issue 2397).

## What a designer saw, and why

A block with fed pins on one side and a net label directly on a pin of the other side; a wire
drawn from that pin to a free end; the block clicked, the wire Shift-clicked, the block dragged
two pitches of its pins across the wire. Beside the pin's old place stood a hook of three short
wires, its end on the place the label had left free; the nets were right and one `u` took it back.

The press ties the moving pin to the label under it by a wire of no length. The drag is kept as
the rigid route; `fluid_reroute_body_crossing_feeds()` takes that short wire for the pin's feed
(the drawn wire, carried whole, reads as a run the user left free) and `fluid_manh_route()` lays
it in three pieces round the first snap step of the drawn wire. Until then nothing is wrong: the
label still stands where it stood and the pieces are its feed. The label ride runs afterwards and
takes the label to the pin; the pieces were left. With the ride off (`label_ride` 0) the same drag
ends with the label on its old place, the three pieces, and no free end.

## What was measured before anything was written

The tree before (`5c4b0a0c4`, which holds issue 2397), a real pointer and real keys on a display of
its own (1920x1080, openbox), the settings of the Cadence key file, a block of my own with five fed
pins and the label on a sixth; and once more on a copy of the bench the hook was first seen on.

| case | the tree before |
|---|---|
| the road (40 down); the same in hand; by the key `m`; by the session log's line | no hook: one wire at the pin, the only free end the drawn wire's own, nets and netlist as before, `u` gives the sheet back |
| 10, 20, 200 down; 40 and 200 along the wire; 40 against it; three slanted drags | no new free end |
| a wire label for the pin label | no new free end |
| nothing on the block's other pins | no new free end |
| a second block that is not picked, with its own label and wire; and its wire picked too | untouched; no new free end |
| the label on a pin of a block that is not picked, the wire to a pin of the block that is | the label stays, a corner joins it, no free end |
| a turn in the drag; a flip in the drag | made, no new free end; refused (a short), sheet as it was (made with nothing on the other pins) |
| the wire not picked; no label; no drawn wire | as before: no new free end (with no drawn wire the label stays on three pieces) |
| the bench itself, a copy: the click, the Shift-click, the drag of the first sighting | one wire at the pin, no new free end |
| **the refusal off (`fluid_enforce_invariants` 0)**: the road, 20 down, nothing on the other pins, in hand, the bench | **the hook, to the coordinate of the first sighting** |

So with the refusal on every case was cured already, by issue 2397's first change
(`label_ride_drop_tails()`, commit `33c3e563a`); the trace of the road ends in its lines
(`labeltail: wire=… taken out, its end at (…) was free`, twice, then the tidy). With the refusal
off the hook is left by that issue's own rule (commit `402bf1883`: nothing is taken out there).
That rule was to stay, so nothing is built for it; row `H2386-C6` holds it as it is.

One thing of the fixture: with the five feeds written into the sheet from the top pin down the
road is REFUSED on the tree before (a pin would leave its net) and nothing can be seen; in the
order of the bench (third, fourth, fifth, first, second) the rigid route is kept.

## Rows, and how each was seen red

The suite is green on the tree before and on this one, as it must be where nothing is changed.
Each row was seen red by a change of issue 2397's cure in `src/move.c`, built in the copy with a
serial `make`, the suite run, the source put back and compared with the copy kept aside
(`cmp`, `git diff --quiet -- src`, the object removed, a serial `make`, `make -q -C src` 0):

| change of `label_ride_drop_tails()` / `label_ride_capture()` | red rows |
|---|---|
| the function returns at once | `P1` `P2` `R1` `R2` `S1` `S2` `S3` `S4` `S6` `C2` `C4`; `P1` then reads the hook as first seen |
| the walk stops at any place where the START had copper (`fluid_start_endpoint_at()` taken out of the stop) | `P1` `R1` `R2` `S1` `S2` `S4` `C2` |
| the rule "nothing with the refusal off" taken out | `C6` alone |
| the guard for a wire the user picked and the move carried whole taken out | none: in `C3` the wire's id from before the press stops the walk first; issue 2397's rows `F2397-C2`, `B2393-O7` hold the guard |
| that guard and the test of the id from before the press, both taken out | `C3` alone |
| the mark as narrow as issue 2397's first change made it | none: the road and its neighbours need only what `33c3e563a` built |

Green under every one of them: `P3`, `R3` (the netlist, `u`, the saved sheet: the hook never
changed a net), `S5`, `C1`, `C5`, `L1`, `E1`. They say what must stay; they are not counted as
the fence.

## The runs

Each start alone, through the guard and the copy's lock, on a display of its own; no start
waited at the guard, none timed out.

- The new suite, this copy: `--nogui` ALL PASS (16 checks), display ALL PASS (19), `--logdir`
  ALL PASS (20). Without a display rows `P1` to `P3` and `L1` print `skip:`; with a display and no
  session log `L1` does.
- The same file started in the tree before: 16, 19, 20, ALL PASS.
- In a test home that already held the files of another suite (the suite of issue 2352 run there
  first on the display): 16, 19, 20, ALL PASS; and again on the display and with `--logdir` after
  that home's window geometry was made narrow (700x520): 19, 20, ALL PASS.
- The family in this copy, three arms each, all green: the suites of issues 2397, 2352, 2393,
  2394, 2396, 2326, 2355, 2304, 2385, `test_label_ride`, `test_label_ride_net_1831`,
  `test_cadence_drag` (display only: it skips itself with `--nogui`). Figures in the report.
- `test_startup_quiz`, `test_selflog_grep_guard`, `test_home_isolation`, `test_issue_stamp`,
  `test_registered_banner_1626`, `test_no_untitled_litter`, three arms each, after the papers and
  the registration: all green.
- No whole regression was run.

## Decisions that are the designer's (also the issue's Open list)

1. **With the refusal off the hook is still left.** Curing it means narrowing issue 2397's rule
   "nothing is taken out with the refusal off"; that issue measured what a walk did there (a wire
   cut back onto another pin, dragged by the next move). Not built.
2. **A drag of the block 40 down and 40 back leaves a wire of one snap step from a fed pin into
   the block's body, one end free**, with or without the label and the drawn wire. Nets kept.
   Not about a label; the cause was not looked for.
3. **With the label on the pin and no drawn wire, the same there and back also leaves a wire of
   one snap step at the label.**

## Met beside the item, not changed

- A turn or a flip of the block and its wire IN PLACE (the key with both picked, no drag) takes
  no wire along: the feeds' ends are left free and the nets change. `doc/claude/WIRING.md`
  section 11 entry 8 has the in-place turn as an open risk of the hold; this is the key with
  nothing in hand.
- While the block is in hand the labels at the far ends of its feeds stand off their places, on
  the slanted wires of the rigid route.
- 20 down and 20 back gives no free end, and not the loaded sheet either (one feed keeps a jog).

## The tip of the day

None: nothing a designer sees is new with this number. What they see changed with issue 2397.

## The second commit: one door of the hook was left, and is closed

**Found by a second reading** on a block of its own (two pins on the labelled side): a net label on
the upper of two pins 40 apart in one column, the lower one fed, a wire drawn UP from the upper pin;
block clicked, wire Shift-clicked, the block dragged 40 down and 20 or 40 sideways. ONE wire nobody
drew was left, from the place the lower pin stood on to the upper pin's new place, one end free.
Two of the 1134 drags of that reading's matrix.

**Reproduced before any change**, in this copy and in the tree before, with a real pointer (40/40,
20/40, -40/40 leave it; 80/40, 40/20, 40/60, feeds on other pins, a resistor: not) and by the
matrix (the same md5 of its 1134 lines as that reading's).

**Traced first** (a real pointer, the trace in the temp folder): at the last step and at the END
`labeltail: wire=4 [720 380 720 420] taken out` and nothing more; the short wire's second piece
`[720 420 760 420]` stays. The bend is on the place where the lower pin's feed BEGAN at the START;
that end was held by the move (`sel1=1`) and went with its pin. The walk's stop
`fluid_start_deg_at() && fluid_start_endpoint_at()` did not ask that. In the steps before the last
the bend was on an empty place and both pieces went.

**Changed**: the stop asks `label_ride_start_end_stays_at()` where it asked
`fluid_start_endpoint_at()`: a wire of the START ended there AND that end was not held
(`sel & (SELECTED | SELECTED1 or SELECTED2)`, as the walk's search for a free end the designer drew
asks it). Nothing else of the function.

**Rows seen red.** On the program before the change (the suite with the new rows): `D2` on the
three arms, `D1` (the real pointer) on the display and with `--logdir`; every one of their six
drags reads a free end on the lower pin's old place. Mutants of the new question, each built and
taken back:

| mutant | red |
|---|---|
| it answers "held" for every end (the stop never holds) | `K1`, `K2` (three arms); issue 2397's `F2397-D5` (three arms). The door's rows green |
| it answers "not held" for every end (the stop as it was) | `D2` (three arms), `D1` (display, `--logdir`); issue 2397's suite green |
| the walk no longer stops where a pin stands (the second reading's mutant) | `P3` and `R3` among 17: they now read where the block stands after the drag |
| the selection's list not brought in step (the second reading's mutant) | none; and the list read by a script while the block is in hand is the same in 24 readings |

**Controls, green before and after**: `K1` a corner the designer drew (a resistor's tail, up and
then sideways to a free end; the resistor moved under that end), `K2` a free end the designer drew
(the five-feed block, a tail 20 long, not picked, 10 right and 20 down), `K3` the door's wire not
picked, `K4` and `C6` the refusal off, `D3` six drags beside the door. `K1` and `K2` were chosen
from 3296 drags run under the two mutants: the 57 that differ are the drags in which the stop is
what keeps the designer's wire.

**The whole matrix again** (the second reading's probe as it stands, in this copy): 1134 lines
before and after, 948 drags made in each. Exactly two lines differ, the two of the door
(`M1 {} lab_pin up 1 40,40`, `M1 {} lab_wire up 1 40,40`): `loose=720,420` became `loose={}`. With
the stop as it was the matrix has the md5 of before; with the stop never holding it has the md5 of
after: the matrix does not reach the stop, the rows above do.

**Also in this commit**: `C4b` reads the whole sheet after the drag there and back and expects the
one wire of today (the issue's Open 2, held as it is). The issue's Open 2 and `WIRING.md` section 11
entry 22 say that the feeds' order is no condition, name the passes, and date the wire as older than
issue 2352: it is not cured here. One Limits line says what the last statements of
`label_ride_drop_tails()` are for and that no row holds them. The stamp is
`claim=fixed fix=taken open=3 super=2397 scope=refusal-off`.

**The tip of the day**: none again. A designer sees one leftover wire less in one drag; nothing
is new to learn.

**Runs of the second commit** (each start alone, through the guard and the copy's lock, a display
of its own; none waited, none timed out):
- The suite on the cured program: `--nogui` ALL PASS (23 checks), display ALL PASS (27),
  `--logdir` ALL PASS (28); the same in a test home that already held another suite's files, and
  on the display and with `--logdir` after that home's window geometry was made narrow.
- The same file in the tree before (its program unchanged): `--nogui` 1 FAILED (22 passed): `D2`;
  display 2 FAILED (25 passed) and `--logdir` 2 FAILED (26 passed): `D1`, `D2`. Every control row
  is green there.
- Three arms each, all green: the suites of issues 2397, 2352, 2393, 2394, 2396, 2326, 2355, 2304,
  2385, `test_label_ride`, `test_label_ride_net_1831`, `test_cadence_drag` (display only), and the
  other suites that name the label's ride and move a device with its wires
  (`test_fluid_capture_1817`, `test_label_strand_oracle`, `test_move_floating_pin_1819`,
  `test_move_landing_1822_1824`, `test_move_landing_guard`, `test_move_rail_tail_1825`,
  `test_wire_split`); `test_startup_quiz`, `test_selflog_grep_guard`, `test_home_isolation`,
  `test_issue_stamp`. Only the suites of issues 2397 and 2386 name `label_ride_drop_tails`.
- No whole regression was run.

## The third commit: three rows and their sentences, after a closing reading (no change in `src/`)

The closing reading found the cure and the walk's stop to hold, and three things without a row.

- `H2386-D4`: a SECOND door that the same question closes. The drawn wire picked with the block,
  the block taken that wire's own length along it (80 up) and 40, -40 or 20 sideways, the lower pin
  bare and fed: the bend falls on the place the picked wire's far end stood on. The tree before
  leaves a wire from the pin sideways to that place, its end free; now nothing. Seen red with the
  flag "picked whole" not read in `label_ride_start_end_stays_at()` (that reading's mutant, built
  and taken back): `D4` on the three arms.
- `H2386-D5`: the door MIRRORED (the block flipped, the lower pin fed from the left: the end the
  move held is the feed's second end), a pin label and a wire label, six drags. Seen red with a
  wire's second end never read as taken along (that reading's mutant, built and taken back).
- `H2386-K5`: a limit HELD AS IT IS. One leg of a drawn corner picked (up 40, then 40 to the right
  to a free end; the first leg picked; the block 60 right and 40 up): a rest of the short wire, 20
  long, stays with its end free on the place the unpicked leg's free end stood on (the tree before
  left 60). Not cured: the issue's Limits and Open 4, `WIRING.md` section 11 entry 23.
- Papers: the issue file (one paragraph for the second door; one Limits line; Open 4; the rows; the
  stamp's `open=4`), `WIRING.md` (entry 23), `TEST_LESSONS.md` (one bullet).
- Runs (each start alone, through the guard and the copy's lock): the suite `--nogui` ALL PASS
  (26 checks), display 30, `--logdir` 31; issue 2397's suite green on the three arms;
  `test_issue_stamp` 102 on each arm. Under the first mutant 2 FAILED on each arm (`D4`, and `K5`
  reads the longer rest of before), under the second 1 FAILED on each arm (`D5`). After them the
  source is the committed one and `make -q -C src` answers 0. No whole regression.

## The fourth commit: the short line of a symbol found nowhere names the command first; the second door is named

Not this item's own fault: a small change to the sentence of issue 2384, and two sentences for the
door of the third commit. No behaviour changes but the order of one status line.

- `own_symbol_missing_say` (`src/xschem.tcl`, issue 2384): the short form on the status line reads
  `Not done (<command>): add the folder of '<file>' to XSCHEM_LIBRARY_PATH, or the cell to the
  library devices` (`... or DEFINE devices in library.defs` where no file defines the library). It
  read `Not done: <way out> (<command>)`. The sentence of the Command window is as it was.
- MEASURED before and after, one probe, both forms, four command names of 7 to 49 characters
  (`Reroute`, `Add pin stubs + labels`, `Attach net labels to component instance`, `Create labels
  from highlight nets with 'i' prefix`), on a private screen 1920 wide and on one 5120 wide. The
  status line cuts its text on the right. At the main window's stock size (1110 pixels wide on
  either screen: it does not grow with the screen; the status field is 677 pixels and holds 91 to
  100 characters of a line of 109 to 152) the old order lost the command's name WHOLE, for every
  command, and showed the way out up to `... the library d`. The new order shows the name whole
  and loses the END OF THE WAY OUT instead: the second way for every command, and for the two
  longer names the end of the first (`... to XSCHEM`, `... to XS`). At a main window 1366 wide the
  lines of the two shorter names are whole in both orders and the longer ones lose their end (the
  name before, the second way now); at 1920 and wider nothing is lost in either order. So the
  name is no longer what a narrow window loses; what it costs there is the end of the way out,
  which the Command window carries whole.
- Rows moved in `test_own_symbols_through_the_registry_2384`: `C2-2384` (the whole line),
  `C5-2384` and `E2-2384` (its head, which now carries the command's name). Seen red with the old
  order put back in the proc: these three rows on each of the three arms (3 FAILED each); with
  the change ALL PASS (51, 57, 76 checks).
- Issue 2384's file: the sentence that quotes the status line, and its Limits line on the cut
  (it said that the command's name is what is cut), by the measure above.
- The comment over `label_ride_start_end_stays_at()` (`src/move.c`) and the paragraph of issue
  2397's file name the second door (the drawn wire picked whole, the device taken that wire's own
  length along it and a step aside). A comment and a sentence: no code.
- Runs (each start alone, through the guard and the copy's lock, on the three arms): the suites of
  issues 2384, 2386 (26, 30, 31 checks) and 2397 (29, 30, 30), `test_startup_quiz` (866, 951,
  951), `test_issue_stamp` (102 each), `test_selflog_grep_guard` (394, 394, 398): ALL PASS. No
  whole regression.

## Join

- `tests/run_regression.tcl`: one line in each list, directly after
  `"headless/test_label_on_fed_pin_leaves_no_loose_end_2397"`.
- `doc/claude/issues/NUMBERING.md`: one line directly after the line of 2385; the pointer line
  is as it was.
- `doc/claude/TEST_LESSONS.md`: a section directly before `## 5.`, after the one of issue 2397.
- `doc/claude/WIRING.md`: a paragraph in section 7 item 24 directly after the sentence that names
  the suite of issue 2397; entry 22 of section 11 directly after entry 21.
- The suite reads a click's line of the session log by its first words and takes any words after
  ` -pick` (row `L1`): with issue 2385 the wire's click ends in ` -wire <d>`.
- The suite is held by `label_ride_drop_tails()` as it stands. A change of that function's stops
  (the place where a wire of the START ended; the rule for the refusal off) is read against rows
  `R1`, `D2`, `K1`, `K2` and `C6`.
- Second commit: `src/move.c` only in `label_ride_drop_tails()` and the new static function before
  its comment block; `doc/claude/issues/2397-…md` one paragraph before its `## Limits`;
  `doc/claude/WIRING.md` section 7 item 24 (two places) and section 11 entry 22;
  `doc/claude/TEST_LESSONS.md` five bullets at the end of the section of issue 2386; the line of
  2386 in `NUMBERING.md` reworded in place.
- Third commit: the suite (rows `D4`, `D5` at the end of its group D, `K5` at the end of group K),
  the issue file, `doc/claude/WIRING.md` section 11 entry 23 directly after entry 22,
  `doc/claude/TEST_LESSONS.md` one bullet at the end of the section of issue 2386.
- Fourth commit: `src/xschem.tcl` only in `own_symbol_missing_say` and its comment; the suite of
  issue 2384 in three rows' quoted line; issue 2384's file in two places; `src/move.c` only in the
  comment over `label_ride_start_end_stays_at()`; issue 2397's file in the paragraph before its
  `## Limits`.
