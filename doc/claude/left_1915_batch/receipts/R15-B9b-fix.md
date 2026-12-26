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
   questions; kept as a diff in the item's records): every free-end line of the reader's
   arrangements gone and 46 lines made that the base refuses, but the move of `x3` in
   `xschem_library/binto7seg/top.sch` 30 to the right and 20 up refused again. Its trace has the
   reason: during the attempts the pins of the three fed nets read `#net1`, `#net2` where the
   START had `bcd2[1:0]`, `bcd1[3:0]`, `bcd0[3:0]`. The ride is applied after the passes; until
   then the label stands on nothing, its net has no name, and the passes that never touch a named
   net laid the feeds onto each other.

So the short wire is made as before and what is left of it is taken out after the ride.

## What changed

`doc/claude/issues/2397-a-label-on-a-fed-pin-leaves-no-loose-wire-end.md` (What it does now)
and `doc/claude/WIRING.md` section 7 item 24 say it; in short:

- `label_ride_capture()` sets `Label_ride.tail` for a rider that goes with the wire (`part` 0),
  stands exactly on a pin of a moving device, in a move whose press made short wires
  (`xctx->kissing`);
- `label_ride_drop_tails()`, after the ride: from the place such a label left, where no pin
  stands and exactly one wire ends with nothing else on that end, the wire is cut back to the
  first place on it where another wire ends, a pin stands, or a free end stands that the user
  drew and the move did not hold; or taken out, and the walk goes on from its other end. The
  walk does not go on over a place where a wire of the START ended; it does over a place with
  no wire of the START, and over one that a wire of the START only passed. Never a wire the
  user selected and the move carried whole; a wire from before the press only back to where
  the pin went, or to the user's own free end on it. Where the walk ends on other wires after
  it took a piece out, `trim_wires()` runs once.

The size: 131 lines of code and 53 lines of comment in `src/move.c`, a field of three lines in
`src/xschem.h`.

## Measured (the base against this change)

Records in the item's folder of the batch. The base's side is the record of the same code made
at the last landing (the commit before the ledger commit of the base), named there. The lists
were run on two machines: at one and the same source they gave the same record line for line.

**The reader's 35 arrangements** (a five-pin device or a transistor of the PDK, an anchor on a
pin, ties, feeds, a picked wire; each moved four ways, then back or on, by the user's form with
the refusal on and off, and by the plain form): 1997 lines on each side.

- 135 lines where the base has a free end and the change has none; 26 where the move back is
  the loaded sheet now and was not;
- 2 lines where the base makes a move and the change refuses it: the feed that ends on the
  labelled pin (far end named, and not named), 40 toward the feed's other end and then 40 up
  the pin column. The base refuses that 40 up from the loaded sheet, and after 40 the other
  way, and makes it only here: the leftover of its first move holds the label back, the short
  wire goes round, the label is left 40 off its pin beside the free end. With the refusal off
  these two are made with other nets, as the base makes the same move from the loaded sheet;
- 2 lines where the move back was the loaded sheet and is not: the wire through the pin in two
  pieces, the left one picked with the device, 40 to the right and back (the fourth Limit of
  the issue file);
- 14 lines that differ in wires or a label's place only: second moves that both sides refuse,
  whose sheet has no leftover now; and, with the refusal off, moves after a first move that
  shorts nets.

**The one-tie arrangements** of the same reader (eight cases, the refusal on and off) and
**its chains of ties** (a tie over three pins and a label on one of them, two moves; the
refusal on and off): no line differs.

**The tree's own sheets**, the user's form, the refusal on (222 sheets; the seven imported
sheets on which a move ended the program before issue 2392 are left out as in the earlier
runs): 8733 single moves and 6816 pairs of moves.

- made, refused, slanted wires, pins by net, joined pins, undo and redo: the same number on
  both sides in every line; no move made before is refused (step `19:21:DG`, the move of
  `x3` in `xschem_library/binto7seg/top.sch` that the second form above refused, is made),
  none refused is made;
- 84 single moves and 172 pairs end in another sheet than on the base, on fifteen sheets, all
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
stop at.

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

## Faults put in, each seen red in the row that is there for it

Built one after the other in the work copy at the final source, the three suites run on each
(no display; the second also on a private display).

| fault | red |
|---|---|
| no call after the ride at the END | `F2397-A1` `A2` `A3` `B1` to `B6` `C1` `C4` `D1` to `D7`; `B2326-D12` `D14` `D27` `K2b` |
| no call in the live step | `F2397-K1` (display arm) |
| a pin on the place is not asked | `F2397-B1` `C4`; `B2326-D4` `F1` `F4` `K1` `K2` `K2b` `K4` |
| the user's own carried wire is not asked | `F2397-C2`, `B2393-O7` |
| a wire from before the press is never cut | `F2397-A3` `D4` |
| a wire from before the press is not cut back to the user's free end | `F2397-D4` |
| one piece only (no walk over a corner) | `F2397-B6` `D1` `D2` `D5` `D6` |
| a second wire on the place is not asked | `F2397-D1` `D2` `D5`; `B2326-D17` |
| the walk stops wherever the START had a wire | `F2397-D1` `D2` |
| the walk goes on over a place where a wire of the START ended | `F2397-D5` |
| no tidy after the walk | `F2397-D1` `D2` `D5` |
| no stop at a free end the user drew | `F2397-D4` |
| an end that the move took along is a stop too | `F2397-D7` |
| any place where a wire of the START ended is such a stop | `F2397-D6` |
| the kept anchor counts as a place to land (issue 2393's code) | `B2393-O6` `O6c` `O6d` `O8` |
| every carried wire counts as a tie (issue 2393's code) | `B2393-O7`, `F2397-B4` `C2` `D7` |
| the mark for every rider, not only one on a moving pin | none |
| a wire from before the press cut wherever it ends free | none |

The last two turn no row red. Both were also run over the tree's own sheets (the list of
single moves) and over the arrangements made for this issue (2,649 lines).

- **A wire from before the press cut wherever it ends free:** no line and no step differs. No
  arrangement was found where that test alone decides; it is kept as the safe side.
- **The mark for every rider:** one step of the list and 17 lines of one arrangement differ,
  and in each the sheet without the test is the better one. The step is the diagonal move of
  the adder `x1[5:0]` in `xschem_library/ngspice/counter_6bit_ngspice.sch`: a label at the far
  end of a wire 40 long from a pin of the adder (not on the pin) goes with the pin, and the
  wire `460,-320-460,-300` is left from the next net's corner to the place the label stood,
  one end free; on the base too. The arrangement is a tail with a label at each end, the
  device moved across it: the far label goes to the pin's corner and a wire 20 long with two
  free ends is left where it stood; on the base too. With the mark set for every rider both
  wires go. The mark is left as it was built (a label standing exactly on a pin of the moving
  device): what a far label leaves is not this issue's wire. It is written in the issue file
  (Open).

## The suites near the change, on three arms

At the final source, each suite without a display, on a private display, and on a private
display with the session log, one start after another: all pass on every arm. The checks each
arm ran:

| suite | no display | display | display and log |
|---|---|---|---|
| `test_label_on_fed_pin_leaves_no_loose_end_2397` | 23 | 24 | 24 |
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
