# R15-B9b: a label on a pin where a feed ends leaves no loose wire end (issue 2397)

Function changed: `label_ride_capture()` (`src/move.c`: it marks the rider). Functions added, all
static in `src/move.c`: `label_ride_drop_tails()`, `label_ride_any_pin_at()`,
`label_ride_users_end_at()`, `wire_doomed_one()`, with the constant `LABEL_RIDE_TAIL_MAX`.
`move_objects()` calls `label_ride_drop_tails()` after `label_ride_apply()` at both of that
function's sites. The record `Label_ride` (`src/xschem.h`) has a new field `tail`. No Tcl proc is
changed and no new variable is read.

Base: `892621fea`.

## What a designer saw before

Row `F2397-K1` run on the binary of the base (a private display, a real pointer, the key `m`):
a device with a net label on the pin where its feed ends, clicked, `m`, the pointer taken 40
along the feed toward the feed's other end and clicked. In hand and after the click the wires
were `100,20-160,20` and `160,20-200,20`, the second from the pin back to where the label had
been, its end at `200,20` on nothing; the label stood on the pin. The move back left the label
at `160,20`, 40 from its pin.

Row `F2397-D1` on the binary of the base: a wire 80 long drawn from the labelled pin on along
the pin's way out to a free end (a tail), the device 20 down, across the tail. Right of the
device the wires were `400,-20-410,-20 400,-40-410,-40 410,-20-480,-20 410,-40-410,-20
480,-40-480,-20`: the short wire in two pieces, 10 along the line the tail had and 20 down
onto the tail, its end at `400,-40` on nothing. After the move back five wires stood where one
was drawn.

The suite of this issue on the binary of the base: 12 of its rows red on the display arm (`A1`
to `A3`, `B1` to `B6`, `C1`, `C4`, `K1`); green there are the plain form (`A4`), `fluid_editing`
off (`A5`, added after that run and read on both binaries: the same value), the wire that passes
the pin (`C2`, `C3`) and `E1`. Group D was added later; `D1` to `D4` are red on that binary
without a display.

## Two forms that were tried and taken back

1. The mark of the short wire changed at the capture (the try of issue 2393's last pass, its
   records in that item's folder): cleared the free ends, dropped a piece of a wire the user
   drew, refused one move of the tree's sheets that is made.
2. No short wire for a label that goes with the pin (`connect_by_kissing()` asking the ride's own
   questions; kept as a diff in the item's records): every free-end line of the 35
   arrangements (below) gone and 46 lines made that the base refuses, but the move of `x3` in
   `xschem_library/binto7seg/top.sch` 30 to the right and 20 up refused again. Its trace has the
   reason: during the attempts the pins of the three fed nets read `#net1`, `#net2` where the
   START had `bcd2[1:0]`, `bcd1[3:0]`, `bcd0[3:0]`. The ride is applied after the passes; until
   then the label stands on nothing, its net has no name, and the passes that never touch a named
   net laid the feeds onto each other.

So the short wire is made as before and what is left of it is taken out after the ride.

## What changed

`doc/claude/issues/2397-a-label-on-a-fed-pin-leaves-no-loose-wire-end.md` (What it does now)
and `doc/claude/WIRING.md` section 7 item 24 say it; in short:

- `label_ride_capture()` sets `Label_ride.tail` for every label of the ride in a move whose
  press made short wires (`xctx->kissing`). As first built it was set only for one that goes
  with the wire (`part` 0) and stands exactly on a pin of a moving device: the part "The far
  label" below says why that was widened;
- `label_ride_drop_tails()`, after the ride: from the place such a label left, where no pin
  stands and exactly one wire ends with nothing else on that end, the wire is cut back to the
  first place on it where another wire ends, a pin stands, or a free end stands that the user
  drew and the move did not hold; or taken out, and the walk goes on from its other end. The
  walk does not go on over a place where a wire of the START ended; it does over a place with
  no wire of the START, and over one that a wire of the START only passed. Never a wire the
  user selected and the move carried whole; a wire from before the press only back to where
  the pin went, or to the user's own free end on it. Where the walk ends on other wires after
  it took a piece out, `trim_wires()` runs once;
- with the refusal switched off (`fluid_enforce_invariants` 0) `label_ride_drop_tails()`
  returns at once, and the move ends as on the base (the part "After the second reading");
- where it took wires out it brings the selection's list in step (`rebuild_selected_array()`,
  `movelastsel`), as every other delete of the commit block does.

The size: 132 lines of code and 65 lines of comment in `src/move.c`, a field of three lines in
`src/xschem.h`.

## Measured (the base against this change)

Records in the item's folder of the batch. The base's side is the record of the same code made
at the last landing (the commit before the ledger commit of the base), named there. The lists
were run on two machines: at one and the same source they gave the same record line for line.

**The 35 arrangements** (a five-pin device or a transistor of the PDK, an anchor on a
pin, ties, feeds, a picked wire; each moved four ways, then back or on, by the user's form with
the refusal on and off, and by the plain form): 1997 lines on each side. The figures are
those of the final source.

The 735 lines with the refusal off are the base's lines, every one (the change does not act
there; the part "After the second reading"), and so are the 671 lines of the plain form. Of
the 591 lines of the user's form with the refusal on, 56 differ, by kind (a line can be of
two kinds):

- 42 where the base has a free end and the change has none; 13 where the move back is the
  loaded sheet now and was not;
- 2 where the base makes a move and the change refuses it: the feed that ends on the
  labelled pin (far end named, and not named), 40 toward the feed's other end and then 40 up
  the pin column. The base refuses that 40 up from the loaded sheet, and after 40 the other
  way, and makes it only here: the leftover of its first move holds the label back, the short
  wire goes round, the label is left 40 off its pin beside the free end;
- 1 where the move back was the loaded sheet and is not: the wire through the pin in two
  pieces, the left one picked with the device, 40 to the right and back (the fourth Limit of
  the issue file);
- 12 that differ in wires or a label's place only: second moves that both sides refuse,
  whose sheet has no leftover now.

**The one-tie arrangements** (eight cases, the refusal on and off) and
**the chains of ties** (a tie over three pins and a label on one of them, two moves; the
refusal on and off): no line differs.

**The tree's own sheets**, the user's form, the refusal on (222 sheets; the seven imported
sheets on which a move ended the program before issue 2392 are left out as in the earlier
runs): 8733 single moves and 6816 pairs of moves.

- made, refused, slanted wires, pins by net, joined pins, undo and redo: the same number on
  both sides in every line; no move made before is refused (step `19:21:DG`, the move of
  `x3` in `xschem_library/binto7seg/top.sch` that the second form above refused, is made),
  none refused is made;
- 84 single moves and 172 pairs end in another sheet than on the base (one more single move
  with the far label, below), on fifteen sheets, all
  with net labels on fed pins of the moved device. Every one was run again on both binaries
  with the sheets kept, and the two sheets compared as copper (the union of the wires, so that
  a wire in two pieces is the same copper as that wire in one) beside the loaded sheet. In
  none does the change hold copper that the base has not, and in none does an instance stand
  elsewhere. The copper that is gone: in 32 single moves and in 38 first and 65 second sheets
  of the pairs none of it lay on the loaded sheet; in 52, 56 and 107 part of it lay where the
  loaded sheet had the feed, between the label's old place and the pin, which is behind the
  pin now (in three, the move 70 down of three transistors of `xschem_library/rom8k/lvnand3.sch`,
  10 of the wire on the transistor's next pin, which that pin passed); 78 first sheets of the
  pairs are the same copper;
- seven of those single moves (the diagonal move of the list on `binto7seg/top.sch`,
  `examples/classD_amp.sch`, three devices of `rom8k/lvnand3.sch` and the two
  `test_multisim.sch`) are where the short wire was laid in two legs with the corner on a line
  that a wire of the sheet had before the move: the second leg goes out too (six), and two
  pieces left in one line are one wire (one).

## Rows

`tests/headless/test_label_on_fed_pin_leaves_no_loose_end_2397.tcl` (new, registered in both
lists): groups K, A, B, C, D as its head says. Group D is the tail drawn from the labelled pin:
`D1` and `D2` the device moved across it (seen red before the walk went on over a place that a
wire only passed), `D3` the tails that keep every piece, `D4` a free end the user drew on the
short wire and the move back (seen red before the stop at such an end, and again before the
older wire was cut back to it), `D5` to `D7` one row for each place the walk must or must not
stop at. `D8` and `D9` are the far label (below): seen red on the program with the mark as
first built. `D10` holds the stop that keeps a far label's feed. `A6`, `B7`, `C5` and the
refusal-off parts of `A3`, `D2` and `D8` came with the second reading (below).

**Rows that are green on the base's binary** (the suite files of this change run on it): of
the 2397 suite `A4` and `A5` (the plain form of the move; `fluid_editing` off), `B7` and
`D10` (they hold what must stay as it was), `C2` and `C3` (the wire that passes the labelled
pin, picked with the device and not), `E1`; every row of the 2393 suite, `B2393-O6`,
`O6c`, `O6d`, `O7` and `O8` among them: those hold code of issue 2393 that is on the base,
their evidence is the sheet and the child's standard error, and only the faults below show
them red; of the 2326 suite every row but `D12`, `D14`, `D27` and `K2b`.

`tests/headless/test_exit_stub_no_slant_2393.tcl`: `B2393-O6` now runs every kind of anchor;
`B2393-O6c` reads the refusal in a process with no display (the script's variable and the line
on the standard error), on every arm; `B2393-O6d` says what the move ends in with the refusal
off; `B2393-O8` is the move of one pin pitch with one tie; `B2393-O7` picks the wire that
passes the pin as one wire (the tidy off) and, with the tidy on, moves the picked piece the way
that takes no piece up. Its old last value held the piece beyond the pin that the leftover gave
back (the fourth Limit of the issue file).

`tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl`: `B2326-K2b` (new)
reads, after the move by the key and the Delete key, where the label stands, whether a wire
ends on the place it left, and the wires on the tail's line: red on the binary of the base
(`{{820 270} 1 800,270,880,270}`), with `B2326-D12`, `D14` and `D27` as rewritten. `B2326-K2`
alone no longer tells the two binaries apart. The suite's `proc loose` reads the label's place
from the sheet (it listed the old place by hand).

`tests/headless/test_through_wire_stays_and_far_label_stays_2394.tcl`: ten rows of its group O
(turned and mirrored steps) now hold which pieces the made step lacks beside the same step
with the refusal off, and that nothing else differs (`OGONE`; the part "The far label"). Red
on the base's binary, which takes nothing out.

## Faults put in, each seen red in the row that is there for it

Built one after the other in the work copy at the final source (the mark widened, below), the
three suites run on each (no display; the second also on a private display).

| fault | red |
|---|---|
| no call after the ride at the END | `F2397-A1` `A2` `A3` `A6` `B1` to `B6` `C1` `C4` `C5` `D1` to `D9`; `B2326-D12` `D14` `D27` `K2b` |
| no call in the live step | `F2397-K1` (display arm) |
| a pin on the place is not asked | `F2397-A1` `A2` `A3` `A6` `B1` `B2` `B3` `B5` `B6` `C1` `C4` `C5` `D1` to `D4` `D6` `D10`; `B2393-O1` `O2` `S1`; `B2326-D1` to `D5` `D8` `D11` `D12` `D14` to `D19` `D21` to `D27` `F1` `F4` `K1` `K2` `K2b` `K4` |
| the user's own carried wire is not asked | `F2397-C2`, `B2393-O7` |
| a wire from before the press is never cut | `F2397-A3` `D4` |
| a wire from before the press is not cut back to the user's free end | `F2397-D4` |
| one piece only (no walk over a corner) | `F2397-B6` `D1` `D2` `D5` `D6` |
| a second wire on the place is not asked | `F2397-D1` `D2` `D5` `D9`; `B2326-D17` |
| the walk stops wherever the START had a wire | `F2397-D1` `D2` |
| the walk goes on over a place where a wire of the START ended | `F2397-D5` |
| no tidy after the walk | `F2397-D1` `D2` `D5` |
| no stop at a free end the user drew | `F2397-D4` |
| an end that the move took along is a stop too | `F2397-D7` |
| any place where a wire of the START ended is such a stop | `F2397-D6` |
| the kept anchor counts as a place to land (issue 2393's code) | `B2393-O6` `O6c` `O6d` `O8` |
| every carried wire counts as a tie (issue 2393's code) | `B2393-O7`, `F2397-B4` `C2` `D7` |
| the mark only for a label that stands on a moving pin, as first built | `F2397-D8` `D9` |
| a wire from before the press cut wherever it ends free | `F2397-A6` |
| the walk runs with the refusal off too | `F2397-A3` `B7` `D2` `D8` |
| the selection's list is not rebuilt after the walk | none |

With the mark for every label of the ride, the test of a pin on the place is what leaves
alone every label that stays where it stood (its own pin is the pin there): taken out, it
turns far more rows red than before the widening (then `F2397-B1` `C4` and seven rows of the
2326 suite).

The last one turns no row red, on the display arm either; the 15 live moves with a picked
wire under valgrind show nothing with or without it (the part "After the second reading").
The fault before it, run on the list of the second reading, gives the first form's record
line for line: the 33 lines with a slanted wire and the 3 with the join are there again.

## The far label

**What was there.** A label at the far end of a short feed, and a move that brings it to the
pin: the adder `x1[5:0]` of `xschem_library/ngspice/counter_6bit_ngspice.sch` moved 30 to the
right and 20 up. The wire `460,-320-460,-300` stood from the next net's corner to the place
the label had left, one end free; on the base and after the first form of this change alike
(there the mark was only for a label standing exactly on a pin of the moving device). The
move's trace says how it comes about: both feeds are laid as corners through one place; the
pass that sets the neighbour's wire off its pin (`insert_exit_stubs`) takes the end of the
short feed's piece at the pin along, so that piece has no length and goes; the label is then
on copper that its pin is not on, and the ride takes it to the pin. What is left of the feed
hangs on the neighbour's corner.

**The rows first.** `F2397-D8` is that scene on two devices of the suite (a long labelled
wire between a pin of each, a feed 40 long under it with its label at the far end, a label on
a bare pin of the moved device as the sheet has one), with the tidy on and off, and the same
sheet seen in a mirror (with the refusal off it holds what the move ends in on the base). `F2397-D9` is a tail with a label at each end, the
device moved across it. Both were red on the program before the mark was widened (`D8`: the
wire `160,-20-160,0` among the wires and `160,0` a free end; `D9`: the free ends
`480,-20 480,-40`). Then the one statement in `label_ride_capture()`: every label of the ride
is marked in a move whose press made short wires. Both green.

**Measured again**, each record beside the one made at the source before the widening, line
for line:

- the 8733 single moves on the tree's sheets: one step differs, that adder's. Its sheet was
  kept on both programs and read as copper: the wire named above is gone, no other wire
  differs, no instance stands elsewhere, the nets are the same. Against the base 85 single
  moves now end in another sheet (the 84 of the part "Measured" and this one); made, refused,
  slanted wires, pins by net, joined pins, undo and redo are the same number in every line;
- the 6816 pairs of moves: no line differs;
- the 35 arrangements (1997 lines), the one-tie arrangements and the chains of ties: no
  line differs;
- the arrangements made for this issue (2,649 lines): 17 lines differ, all of the tail with a
  label at each end. In each the wire `480,-40-480,-20`, which stood with both ends free
  where the second label had been, is gone; the labels stand where they stood, the nets are
  the same;
- the far label's own arrangements (the scene four ways round, the tidy and the refusal on
  and off, there and back; 96 lines): 48 lines differ, all of the scenes with a label on a
  bare pin of the moved device. In each the one loose wire is gone (`160,-20-160,0`, or
  `140,-20-140,0` in the mirror) and its free end with it; nothing has come, the nets are the
  same.

No measured line ends worse: no pin off its net, no net joined, no wire of the loaded sheet
gone, no move refused that was made, no new slanted wire. These figures were taken before the
rule of the part "After the second reading" was in. With it the lines with the refusal on
are as said (11 of the 17, 24 of the 48, the one step, no pair), and every line with the
refusal off is the base's.

**Where the widened mark can reach, measured.** With every label of the ride marked, the walk
starts where a label nobody picked stood on a wire carried whole, on the held end of a wire,
or anywhere on a feed held by one end, in every move whose press made a short wire anywhere.
Two grids, one fresh sheet and one move a line, 54 moves each, the tidy on and off, a label
on a bare pin of the moved device, run on the base, on the mark as first built and on the
widened mark: (a) a far label on a feed with a T and with another device's pin at 20 to 60
from the far end, straight and round a corner; (b) a label on a wire picked with the device,
on a free wire picked with it, on a wire picked alone, on the held end of a wire at a
corner; (c) the short wire at a second device moved along; (d) each beside a neighbour
pin's long wire, where the far label goes to the pin. 15,552 moves; 22 lines differ from the
mark as first built. In each the piece between the far label's old place and the
neighbour's corner, or the piece left floating there with both ends free, is gone (two
pieces in three lines); where the walk ended on other wires two pieces in one line are one
wire; no label stands elsewhere, the nets are the same, no wire of the loaded sheet is cut.
By reading: `place_moved_wire()` keeps the old record on the piece at the moved end and
stores the far end's piece anew, so the wire that ends on a far label's place after a feed
was laid as a corner is never one from before the press; where a feed is only stretched the
label stays, and its own pin stops the walk. Row `F2397-D10` holds that stop where it
matters: a T, or another device's pin, on the feed at exactly the move's distance from the
far end, which is where the rule for a wire from before the press looks for the pin.

**Turned and mirrored steps.** The widened mark also acts where a device is turned or
mirrored by the armed door and a label at the far end of a short feed goes to its pin: the
feed as laid anew from the pin to the place the label left, three or four pieces with a
slanted one among them, one end free, is taken out. Group O of
`tests/headless/test_through_wire_stays_and_far_label_stays_2394.tcl` has ten such steps (a
transistor flipped, turned half round and mirrored; two resistors at a corner and at a T
turned half round and mirrored). That group takes the step with the refusal off as what a
made step is; with the rule of the next part the two differ in those ten by exactly that
chain, nothing come, the labels in the same places, the nets as loaded. The ten rows now
hold it: the suite's `OGONE` names each step and its pieces; the other rows of the group
hold the same wires on both sides as before.

**What it does not reach.** The mark is made only where the press made a short wire
(`xctx->kissing`). The scene without the label on the bare pin, so that the press ties
nothing: the wire is left as before, on the suite's device in all four ways round (the first
fixture of `D8` was that one, and stayed red after the change).

The mark made at every press of the connected move (in that statement
`xctx->connect_by_kissing == 2` in place of `leash_on && xctx->kissing`; the press notes the
newest wire's id in both cases) was built once and measured, for the record. The three suites
pass without a display. Of the 8733 single moves and the 6816 pairs no step differs from the
widened mark's record; no line of the 35 arrangements or of the one-tie arrangements
does. Of the far label's arrangements 70 lines differ: the scene without the label on the bare
pin loses its loose wire all four ways round, and in two lines a far label's leftover that lay
over a free end the user drew is cut back to that end, which is free again as on the loaded
sheet. Not built: the suites near the change and the faults were not run on it. It is the
issue file's Open 4.

## After the second reading

A second reading of the first form of this change, with a list of its own (24 scenes, each
with the tidy and the refusal on and off; every first move, the move back, and five second
moves; 6536 lines, on the base and on the change), found what the rows above did not hold.

**With the refusal off the change left a slanted wire, and on a transistor a join that
stayed.** Only with `fluid_enforce_invariants` 0, in a move that the refusal refuses or
after one: 33 lines ended with a slanted wire where the base has none, and in 3 a transistor
moved 60 along its gate's feed (the bulk comes to lie on the feed) and back kept gate and
bulk joined where the base gives the loaded nets back. The cause: where the short wire lay
over another pin, the walk cut it back to that pin, so a wire ended on a pin of the device
that the short wire had only lain over, and the next move took that end along. The rule that
was taken is the smallest: with the refusal off nothing is taken out. Measured with that
list on the final source: the 1807 lines with the tidy off and the refusal off, and the 1807
with the tidy on and the refusal off, are the base's lines, every one; the 1467 and 1455
lines with the refusal on are the lines of the first form, every one. Rows `F2397-A3`, `D2`
and `D8` held the cure with the refusal off; their refusal-off parts now hold what the move
ends in there, which is the base's answer in each (checked by running them on the base's
binary). `F2397-B7` is the transistor.

**With the tidy off a corner move leaves the short wire's second piece.** The device 40
toward the feed's other end and 40 down, `autotrim_wires` off: the END welds the second
piece to the feed as laid anew, and the welded wire, the feed's own from before the press,
is cut only back to where the pin went. The feed runs on 40 past the pin, one end free. On
the base both pieces stand there. Not repaired: it is a Limit of the issue file, and row
`F2397-A6` holds it as it is. This is the arrangement where the test "a wire from before the
press is cut only so" alone decides; no row held it before, and that fault now turns `A6` red.

**A second move that the base made is refused.** 40 up the device's own pin column after a
first move: the base made it after any first move, because the stray piece of the first
move held the label; from the loaded sheet both refuse it (the issue file's first Limit). In
74 of the 79 lines the base's result had the label 40 off its pin; in 5 (the pin taken past
the feed's far end first) it was right but for the stray piece. Kept as the rule; the issue
file says it under the first Limit, and row `F2397-C5` holds one of the five.

**A feed with a label at its far end, the device moved by the feed's length.** The pin
stands on the far label and no wire is left; the move back gives the wire with both labels
at its far end; a next move one pin pitch along the column joins the neighbour pin to the
labels' net by the older rule for a label on a bare pin, where the base refused. The same
sheet drawn and loaded gives the same on the base. In the issue file's fourth Limit.

**The selection's list.** The walk set the flag for the list and did not rebuild it; a live
step's repaint walks the list by index. No measurement showed a fault (15 live moves with a
real pointer, four of the five scenes with a wire picked, under valgrind: no error, the
sheets right); the two lines of the block are there now, and the same 15 moves give the same
45 lines, valgrind clean.

## The suites near the change, on three arms

At the final source, each suite without a display, on a private display, and on a private
display with the session log, one start after another: all pass on every arm. The checks each
arm ran:

| suite | no display | display | display and log |
|---|---|---|---|
| `test_label_on_fed_pin_leaves_no_loose_end_2397` | 29 | 30 | 30 |
| `test_exit_stub_no_slant_2393` | 47 | 51 | 51 |
| `test_pin_with_no_name_2392` | 42 | 42 | 42 |
| `test_through_wire_stays_and_far_label_stays_2394` | 390 | 398 | 400 |
| `test_label_ride` | 165 | 165 | 165 |
| `test_label_strand_oracle` | 32 | 32 | 32 |
| `test_add_wire_label` | 235 | 224 | 224 |
| `test_a_drag_never_changes_the_nets_unsaid_2352` | 27 | 37 | 40 |
| `test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355` | 29 | 32 | 34 |
| `test_click_leaves_nothing_1976` | 63 | 63 | 63 |
| `test_drag_out_and_back_gives_wire_ends_back_2304` | 34 | 38 | 41 |
| `test_free_end_stays_when_its_device_is_dragged_2326` | 57 | 66 | 69 |
| `test_startup_quiz` | 864 | 949 | 949 |
| `test_selflog_grep_guard` | 394 | 394 | 398 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_issue_stamp` | 102 | 102 | 102 |

`test_move_landing_1822_1824`, `test_label_ride_net_1831`, `test_move_floating_pin_1819` and
`test_move_rail_tail_1825` pass on the three arms too (they print no count of checks). Rows
that an arm cannot run are skipped there and run on another: 31 without a display, 8 on the
display without the log, none with the log. The wire-editing suites
(`tests/headless/wireedit/run_wireedit.sh`): all pass.

## Rows and sentences that held the opposite

- `B2393-O7` asserted the wire list `100,0-200,0 200,0-240,0` after 40 right and 40 back with
  the tidy on: the second piece there was the leftover. Changed as said above.
- Four rows of the 2326 suite held the leftover as wanted copper: `B2326-K2` asked for copper
  from the label's old place `800,270` to the tail's free end (now from the pin's new place);
  `B2326-D12` asked for copper between `1150,280` and `1150,260`, the label's old place (now
  that no wire ends there); `B2326-D14` and `D27` listed the leftover (`1150,240,1150,260`;
  `1150,260,1150,280`) among the wires.
- Issue 2394's Limit "the short wire ... is left behind with a free end" is rewritten to say
  that issue 2397 takes it out.
- No open question of the user's on this rule was found (`owed.sh show`, the issue files of
  1819, 1824, 1831).

## Quiz

No question: a leftover wire is gone and a label comes back with its pin; there is nothing new
for a designer to do or to know.

## What is left

The issue file's Limits and Open. The first of them, the move along the pin column that stays
refused, is where a designer still meets this label: the cure would be to take the label along
from the press on (Open 1).
