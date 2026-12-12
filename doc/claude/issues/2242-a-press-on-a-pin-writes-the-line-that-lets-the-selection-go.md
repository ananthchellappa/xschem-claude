# 2242 — A press on a pin, and a press on the empty sheet, write the line that lets the selection go

**STAMP:** `v1 claim=fixed tree=285294a47 stamped=2026-12-12 fix=taken open=0`

Item RD of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(finding F6 of the second reading of item RB and the card Open RB-6 of its receipt; an older
fault). Receipt: `doc/claude/left_1915_batch/receipts/R12-RD-fix.md`. Suite:
`tests/headless/test_log_ends_as_session_2241.tcl` (rows S and C; with `--logdir`), and row G3 of
`tests/headless/test_log_pickup_and_clicks_2225.tcl`, which pinned the limit and now proves
the cure.

## What a user did and saw

Pin selection on (`en_pin_select`), V1 and R1 selected, a plain click on the lower
pin of R1: the pin alone is selected. The Delete key then deletes nothing. The session log
held the pin's line (`xschem select pin 7 1`) and nothing for the two devices the click let
go, so Tools > `Replay action log...` on that log ended with V1, R1 and the pin selected, and
its `xschem delete` deleted V1 and R1.

## What it does now

The press on the pin drops the selection (`handle_button_press()`, `src/callback.c`), and
when there was one it writes the line of that, `xschem unselect_all`
(`log_selection_let_go()`), before the pin's own line:

    xschem select_at 0 0
    xschem select_at 200 0 add
    xschem unselect_all
    xschem select pin 7 1

The same when the press becomes a wire drawn out of the pin (the press let the selection go
there too; row S4), and when only another pin was selected (row S3). A click on a pin with
nothing selected writes the pin's line alone, as before (row S2).

**The four presses on a pin** (the repair pass; the first cut cured the first alone). The
same one statement stands before the selection is dropped at each:

- pin selection on, a sheet that can be edited, no modifier (the user's setting): above;
- **pin selection off, the product's default**: the press begins a wire at the pin
  (`add_wire_from_inst()`). V1 clicked, a press on the pin, a click that ends the piece,
  Escape, the Delete key: the session deletes nothing and the replay deleted V1 (rows S5, S6);
- **Ctrl held, pin selection on**: the same function (rows S8, S9);
- **a sheet opened read-only, pin selection on**: the pin is taken at the press. It writes
  `xschem unselect_all` when it let something go and then the pin's line `xschem select pin
  <n> <c>`, the line the release writes on a sheet that can be edited (row S10: the replay
  ended with V1 selected where the session has the pin).

Each writes `xschem unselect_all` ONLY when the press let something go: with nothing selected
no line is added (rows S2, S7).

**A press on the end of a wire that begins a wire** (the fifth press of the family; finding F1
of the closing read of this item, `add_wire_from_wire()`). A press on an end of a wire where
another wire meets it begins a wire there and lets the selection go; it wrote no line. With
`escape_deselects` 0 (so that Escape hides nothing): V1 clicked, a press on the wire's end, a
click that ends the piece, Escape, Escape, the Delete key: the session ends with nothing
selected and deletes nothing; the log given again kept V1 selected and its Delete deleted V1
(measured with two xschem by the closing read, case `eawend2`). The press now calls the same
writer before it drops the selection:

    xschem select_at 0 0
    xschem unselect_all
    xschem wire 200 100 300 100

The session and the replay end alike and V1 stands in both (row S11; two xschem: the
receipt's `## The last pass`); with nothing selected before the press no line is added (row
S12).

**A press on the empty sheet** (pass A; the user's ruling of 12 December 2026). A plain press
on the empty sheet lets the selection go, and no later line of the gesture said so: V1
clicked, a click on the empty sheet, the Delete key deleted nothing in the session and V1 in
the log given again. The press now writes `xschem unselect_all` through the same writer as
the press on a pin (`log_selection_let_go()`, at the two places of `handle_button_press()`
where a plain press drops the selection: the intuitive interface, and the stock one):

    xschem select_at 0 0
    xschem unselect_all

One line, and ONLY when something was selected and the press let it go: nothing with nothing
selected (row C2), nothing with Shift or Ctrl held, where nothing is let go (row C3), nothing
more at the release or at a double click's second press (row C6), nothing where only a
highlight stood (row C7), nothing at a press on an object (its own line `xschem select_at`
takes the object in place of the selection; row C9). The press that begins a selection
rectangle is such a press and writes the one line (row C5); the rectangle itself still has
no line. The same in the stock settings (row C8), with the crosshair standing for the
pointer and `escape_deselects` 0 (row C10), in a second tab (row C11) and one level down in
a block (measured with two xschem). The measure that counts, two xschem: a session selects a
device, clicks the empty sheet, and the Delete key is pressed; its log given again in a fresh
xschem, through the door of Tools > `Replay action log...` and through `replay_action_log
<file>` typed in the Command window, leaves the same sheet: the device is still there (it
was deleted on the code before; the receipt's `## Pass A`).

**The user's ruling.** The card `click-on-empty-sheet-line` of the decisions page asked: "A
click on the empty sheet lets the selection go and writes no line: should the session log
write `xschem unselect_all` there?" The answer accepted by the user on 12 December 2026:
"Yes: one line, only when the click let something go"
(`/home/analog/gbs15/R13/rulings13_USER_0729.md`, ruling 2).

The line is written by the gesture and by nothing else. The commands `xschem unselect_all`
and `xschem select` write what they wrote for their callers. **Issue 1620's own question
(the Command window's noise if `unselect_all()` logged for its internal callers) is NOT
answered by this ruling: the owed `rule 1620` stays the user's.**

## Limits

- **`xschem unselect_all` is written for a press on a pin, for the press on a wire's end that
  begins a wire and for a plain press on the empty sheet, each only when it let something go,
  and for nothing else of this issue.** A drag of an object writes no such line (issue 2243:
  the word `deselect`).
- **A selection rectangle itself writes no line** (older; measured: R1 selected, a rectangle
  dragged over V1: the session has V1 and what is on it selected and its Delete deletes those
  five; the replay had R1 and deleted R1). Since pass A the press that begins it writes
  `xschem unselect_all`, so the replay ends with NOTHING selected where the session has what
  the rectangle took: the replay's Delete deletes nothing instead of another device. The
  rectangle's own line is a card of the receipt, not built.
- **One line more in the Command window** for each click on the empty sheet that lets a
  selection go.
- **A wire that is begun and not ended has no line** (older, by its nature: the piece's line
  `xschem wire ...` is written when the piece ends): after a press that begins a wire the
  session has a wire under way and the log given again has none, until the piece is ended or
  given up.
- **The read-only press** is replayed on the sheet as the log's reader opens it: the two lines
  select the pin there whether or not that sheet can be edited.
- A log written before this issue is run as it was.

## Open (the user's to decide)

Nothing. What stood here (a click on the empty sheet that lets a selection go wrote no line)
is built: the user ruled it on 12 December 2026 (above).
