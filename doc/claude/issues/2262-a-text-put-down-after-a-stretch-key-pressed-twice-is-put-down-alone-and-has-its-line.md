# 2262 — A text put down after a stretch key was pressed twice is put down alone and has its line in the session log

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=0`

Item E of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card
`session-log-a-text-put-down-after-a-stretch-key-pressed-twice-is-a-comment-and-the-replay-has-no-text`
(the closing read of item RD, its O2; issue 2245's ground), and the part of the card of
issue 2260 that says "the mark of a stretch move that outlives a stretch move that was given
up is looked at in the same pass". The receipt is
`doc/claude/left_1915_batch/receipts/R14-E-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R14/E/`. Suite:
`tests/headless/test_text_after_stretch_key_twice_2262.tcl` (registered, both lists).

## What a user did and saw

V1 clicked, Ctrl-m twice (the stretch move that waits for its click: V1 is selected and the
two wires on its pins are taken by an end), Escape, a click on the empty sheet, then `t`, a
text typed, and a click that puts the text down. Measured on the code before this issue, with
the settings of the Cadence keys and with the other profile's:

- **The text was put down with the two wires on V1 selected beside it** (three things
  selected: the text and two whole wires). The Delete key pressed next deleted the text AND
  the two wires: the bench's three wires were one.
- The session log held the comment `# place text (text not cleanly recordable)` where the
  text's line belongs, and the log given again had no text.
- The same after Ctrl-Shift-M twice, after Edit > `Move objects stretching attached wires`
  twice, without the Escape (`t` pressed while the move still waited), for a symbol placed
  (`# place symbol (instance not cleanly recordable)`; the new symbol and two wires
  selected) and for a copy pasted (the copy and two wires selected).
- After the key pressed ONCE and Escape all of it was right.

**The mark, measured.** The field is `xctx->stretch_select`, the engine's mark of a move
that took the wires on its pins. `select_attached_nets()` (`src/select.c`) raises it, and
counts the wires the user had selected at that moment (`xctx->fluid_startsel_wires`). Only
the END and the ABORT of `move_objects()` take it down (and the clear of the sheet). A
stretch door that waits calls `select_attached_nets()` at the key, before any move begins:
a wait that is given up (Escape, `u`, another command) leaves the mark up. Pressed a second
time, the door counts the two wire ends the first press took as wires the user selected. The
move of the next thing placed then ran as a stretch move, and its END gave "the user's
wires" back, whole.

**The twin of the mark, measured.** The stretch move that inserts wires (Ctrl-Shift-M and
Alt-m with either set of keys, Shift-M with the other profile's keys, Edit > `Move objects
adding wires to connected pins`; Alt-c, the copy that inserts wires, the same)
raises a second field at its key, `xctx->connect_by_kissing`: a move or a copy that begins
with it up draws a wire from each pin's old place to its new one. It is read at the START of
a move and taken down at its END and its ABORT, so a door that waits and is given up leaves
it up as it leaves the stretch mark. Steps, with `infix_interface` off: RD copied (Ctrl-c),
V1 clicked, Ctrl-Shift-M (it waits), Escape, a click on the empty sheet, Ctrl-v, and a click
that puts the copy down away from RD. The copy was put down WIRED TO ITS SOURCE: wires
drawn from RD's pins to the copy's pins (with the Cadence keys routed ones, with the other
profile's two diagonal wires), with no word. The pasted copy was shorted to the nets of the
device it was copied from.

## What it does now

A thing being placed is no stretch move: when it is taken in hand (`placement_creates()`,
`src/select.c`: a text, a symbol, a pin, a graph, an image, a copy pasted) the two marks of
a stretch move that waited and never began are taken down, the stretch mark and its twin.
The text is put down alone and is alone selected, the Delete key after it takes the text and
no wire, and the session log holds the text's line as elsewhere:

    xschem text 300 300 0 0 hello {} 0.4 1

Given again, the log ends on the session's sheet: the text is there and the wires are as
they were. The same for the symbol and the copy, at each of the stretch doors, with and
without the Escape. And the copy pasted after Ctrl-Shift-M and Escape is put down with no
wire to its source: the bench's wires are as loaded and the copy is alone selected.

**Only for a thing taken in hand.** A script that places a thing with its coordinates
(`xschem instance devices/res.sym 900 300 0 0 {...}`, a pin made by `xschem add_symbol_pin`
with a place) takes nothing in hand, and leaves both marks as they are
(`placement_creates_placed()`: the creator's note of issue 1956 alone). Given while a
stretch door waits, such a line does not change what the door's click or the next move does.

A stretch move that BEGINS (the click after Ctrl-m) is not touched: it takes its wires as
before, also right after a text was placed (row N2).

## Limits

- **What is selected after a put-down's line is given again**: the session has the text
  selected, the replay has nothing selected (issue 2244, Limits and Open 1; older, for every
  text and symbol put down). So a text put down and then the Delete key: the session has no
  text, the replay keeps it.
- **A plain MOVE after a stretch wait that was given up** was as before in this issue
  (issue 2245, Limits): the mark still up and the wire ends the door took still selected,
  so that move took the wires; and after the door pressed twice, the stretch move that
  followed left the two wires selected whole when it ended (pressed once: the device
  alone). **Cured by issue 2285** (Open 1 below, built): the give-up of the wait takes the
  wire ends out and both marks down, and a door pressed twice gives the first wait up.
- **A block that was CUT from this sheet and is pasted** does not come through
  `placement_creates()` (`merge_file()` takes no creator's note for a cut, issue 2005), so
  the two marks are not taken down for it: after a door of the move that inserts wires
  was given up, the block is put down WIRED where it was cut. Measured, and the same
  before this issue: RD clicked, Ctrl-Shift-M (it waits), Escape, Edit > `Cut`, Ctrl-v, a
  click that puts the block down away from its place, Escape: 8 wires where the same cut
  and paste with no door leaves 3 (7 after Alt-m and after Edit > `Move objects adding
  wires to connected pins`; 3 after Ctrl-m, the menu's stretch entry and Shift-M). The
  wires more run from the labels that sat on RD's pins to the pasted RD. With the other
  profile's keys and `infix_interface` off: 5 where 3 after Ctrl-Shift-M, Alt-m, Shift-M
  and the menu's entry. A COPY pasted after the same doors has its 3 wires (rows K). Not
  cured by this issue. **Cured by issue 2285** (rows C of its suite): both marks go down
  where the wait is given up, and the paste's own door takes a wait off with them.
- **Symbol > `Make schematic and symbol from selected components`** places its new symbol
  through the arm of `place_symbol()` that takes a thing in hand, without the pointer: the
  marks go down there too. Not measured.
- **While a move or a copy is under way** the mark is left alone: that move's own END reads
  it. One road is not held by that: a copy pasted (Ctrl-v) while a move is under way. The
  paste takes the window's state down before its note (`merge_file()`, by its
  `unselect_all(1)`), so both marks go down there and the copy is put down plain, as with
  nothing under way; with the Cadence keys the twin mark of the move begun by `m` used to
  wire that copy. What the paste left of the move itself was older and not this issue's:
  the device stayed where the pointer had it, neither put down nor given up. **Cured by
  issue 2286**: the paste gives the move up first.
- `xschem get ui_state2` still reads 65792 after the wait is given up (issue 2245, Limits):
  the bit of the waiting door, not this mark.

## Open (none: the one point is built by issue 2285)

1. **The root: a stretch wait that is given up leaves three things behind.** BUILT, by
   **issue 2285** (the second part of item E, on the driver's ruling): where the wait is
   given up, the wire ends the door took go out of the selection, both marks go down, and
   Escape leaves the selection live. Nothing is open here any more; what follows is the
   record of what was measured before it. Built in THIS issue: only that a thing taken in
   hand does not inherit the two marks. What the wait left, with the steps of each:
   - **The wire ends the door took, still selected.** V1 clicked, Ctrl-m (it waits),
     Escape: V1 and the two wire ends on its pins are selected (three things; the status
     line counts them, `xschem objects -selected` lists V1 alone). A plain move that follows
     (`m`) takes them.
   - **The stretch mark** (`xctx->stretch_select`) **up.** The same steps: the next move
     runs as a stretch move; after the door pressed twice it leaves the two wires selected
     whole when it ends (Limits, second bullet).
   - **The twin mark** (`xctx->connect_by_kissing`) **up.** V1 clicked, Ctrl-Shift-M,
     Escape: the mark is still up. The next move or copy that begins reads it at its
     START and puts a wire wherever a pin of what moves sits on a pin of what stays. That
     is how the copy pasted next was wired to its source (it begins ON its source); for a
     thing taken in hand that is cured here. **A copy or a move begun by its KEY after
     the wait is not cured, and is wired.** RD clicked, Ctrl-Shift-M (it waits), Escape
     (RD is still shown selected), `c`, the pointer moved, a click that puts the copy
     down away from RD, Escape: the copy is put down wired to RD's two pins, 5 wires
     where the same copy without the Ctrl-Shift-M and the Escape leaves 3; each pin of
     the copy is shorted to the net of its source's pin. The same after Alt-m and after
     Edit > `Move objects adding wires to connected pins`, each given up by Escape, and
     with R1 (5 where 3). With Shift-M in the place of `c` (with the Cadence keys the
     move that leaves the wires where they are): 8 wires where 3 after Ctrl-Shift-M, 7
     after Alt-m and the menu's entry. With the other profile's keys and
     `infix_interface` off: `m`, the plain move, 5 where 3, and `c` 5 where 3. After the
     two STRETCH doors (Ctrl-m, Edit > `Move objects stretching attached wires`) and
     Escape, `c` on R1 leaves 4 where 3 with both sets of keys. One `u` takes the copy
     and its wires together. The mark stays up when nothing is done between the Escape
     and the key, when the pointer is moved, after a click on the empty sheet, after a
     second Escape, after `u`, and after a wire drawn and ended; a click ON a device
     takes it down, so a designer who presses the wrong key, Escape and then the right
     key, with the device still selected and no click between, gets the wires. Measured
     on the suite's bench (its RD and R1 sit pin on pin on their labels, and a copy
     begins on its source); the same before this issue.
   - **The things are shown selected and the Delete key does nothing.** V1 clicked, Ctrl-m,
     Escape, Delete: nothing is deleted, with three things drawn selected. The Escape of
     the wait takes the window's selection bit (`SELECTION` of `ui_state`), which the Delete
     key asks for, and leaves the selection. The same after `m`, Escape, Escape, Delete.
     Nothing is lost: a click selects again.

   The other option, one change for the four: where a stretch wait is given up (Escape,
   `u`, another command), the wire ends the door took go out of the selection and both
   marks go down, as the give-up of a move that BEGAN does since issue 1741 (the ABORT of
   `move_objects()`), and the selection bit is kept while things are selected. A designer
   then sees V1 alone selected after Ctrl-m and Escape, the Delete key deletes it, and the
   limit of issue 2245 goes. It changes what is selected after an Escape, so it was not
   built in this issue; issue 2285 builds it.

## Suite

`tests/headless/test_text_after_stretch_key_twice_2262.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows T (the text after Ctrl-m twice and Escape, with the
Cadence keys and the other profile: what is selected is read, and the Delete key acts on
it), S (Ctrl-Shift-M, the menu's entry, no Escape, a symbol, a copy pasted), K (the twin
mark: a copy pasted after Ctrl-Shift-M and Escape has no wire to its source, with the
Cadence keys and with the other profile's and `infix_interface` off), R (a script's
`xschem instance` with a place while a stretch door waits: the move after it, and the
door's own click, end as without that line), N (as before: the key once; a stretch move
that begins after a placement takes its wires), L (the text's line and the session's lines
given again through the replay door; with `--logdir`).
