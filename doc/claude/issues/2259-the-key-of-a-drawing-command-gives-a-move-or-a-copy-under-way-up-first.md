# 2259 — The key of a drawing command gives a move or a copy under way up first

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=3`

Item E of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `shape-completed-during-a-move` (issue 2205, its last Limit and its Open 1). Built
as issue 2205 words it, by the driver's ruling of 2026-12-12 on the batch's plan (ruling 6,
under the user's standing words of 2026-12-11, "keep following your recommendation on any
decision point"); it is a choice the user can overrule (Open 1 below). The receipt is
`doc/claude/left_1915_batch/receipts/R14-E-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R14/E/`. Suite: `tests/headless/test_draw_key_gives_up_a_move_2259.tcl`
(registered, both lists).

## What a user did and saw

A device clicked, `m`: it hangs on the pointer. Then `r` and two clicks, to draw a
rectangle. Measured on the code before this issue, with the settings of the Cadence keys
(fluid editing on, undo on disk):

- The rectangle was gone at the pointer's next step: no rectangle on the sheet, and the
  device still on the pointer. Escape then PUT THE DEVICE DOWN where the pointer was, with
  the wires the move had drawn to it (the bench's 3 wires were 10), and nothing was selected.
  (The second reading of issue 2205 measured a click in place of the Escape too: the device
  put down at the click, and `u` after it showing a sheet nobody had made. Not measured again
  for this issue.)
- The same with `w` and two clicks (the wire was lost, the device put down), with Shift-L
  and two clicks, and with a polygon closed by a click on its first point.
- The session log held `xschem rect ...` for a rectangle that was not on the sheet.
- With a COPY on the pointer (`c`) the same steps were right: the rectangle was stored, the
  copy stayed on the pointer while the rectangle was drawn and Escape gave it up.

The shape was stored with an undo step of the sheet as the move had it at that moment (with
fluid editing a move changes the sheet while the pointer goes), and the move's next step took
the sheet back to before that step.

## What it does now

The key of a drawing command pressed with a move or a copy under way gives it up first: the
device is back at its place and still selected, nothing is on the pointer, no undo step is
left and the title is as it was. The status line says, for the move and the rectangle,

    Rectangle: move given up, as Escape does

and with the other commands and a copy the same sentence with their words (`Polygon: copy
given up, as Escape does`, `Wire: move given up, as Escape does`, `Line:`, `Arc:`,
`Circle:`). The command then goes on as it does with nothing in hand: the rectangle is
stored when its second click comes, as ONE undo step (`u` takes the rectangle, the next `u`
the edit made before the move; `U` and `U` bring them back in that order), the title has its
`*`, and the autosave file holds the device at its place and the rectangle. The session log
holds the rectangle's line and no line of a move, and given again it ends on the session's
sheet.

The six commands: the rectangle (`r`), the polygon (Shift-P), the arc (Shift-C), the circle
(Ctrl-Shift-C), the wire (`w`) and the line (Shift-L). The doors: their keys, the entries of
the Tools menu and the toolbar's buttons (`xschem rect`, `xschem polygon`, `xschem arc`,
`xschem circle`, `xschem wire`, `xschem line gui`, and the `gui` forms the keys Shift-P and
Shift-L run), and the six entries of the right-button menu, which comes up with a device on
the pointer too. One function says the rule (`leave_move_copy_for()`, `src/callback.c`), by
the give-up a netlist and a save have used since issue 2028 (`door_gives_up_in_hand()`).

The same one level down, with the undo in memory, with fluid editing off, and with two
devices selected and moved together (both back, both still selected).

**The snap wire is a seventh door.** It draws a wire as `w` does. With a device on the
pointer, Tools > `Insert snap wire` and two clicks left the move under way with no word, and
the wire's click put the device down where the pointer was (the bench's 3 wires were 10); with
the stock keys Shift-W did the same, and a copy on the pointer was put down by the wire's
click. Now its key in each profile (`s` with the Cadence keys, Shift-W with the stock keys)
and `xschem snap_wire` give the move or the copy up first and say `Snap wire: move given up,
as Escape does`.

**The other order of the two commands: the shape begun first, then the move.** `r` and one
click (a rectangle is begun), a device selected before it, then `m`: the device hung on the
pointer beside the rectangle; the rectangle's second click stored it into the sheet in
mid-move, the pointer's next step took it away, and Escape put the device down. The same loss
by the other order. Now the door of a move or a copy gives the thing begun up first, and
says, for the rectangle and `m`,

    Move: rectangle given up, as Escape does

Nothing of the rectangle is stored, no undo step is left, the title and the selection are as
they were, and the move then begins as it does with nothing begun: the device is on the
pointer, a click puts it down, `u` takes the move back. The things: a rectangle, a polygon, an
arc, a circle, a wire and a line begun. The doors: `m` and `c` with their modifiers (Ctrl-m,
Alt-m, Alt-c), Shift-M and Ctrl-Shift-M, the entries of the Edit menu and the toolbar
(`xschem move_objects`, `xschem move_objects stretch`, `xschem move_objects kissing`,
`xschem copy_objects`), and `Move` and `Duplicate` of the right-button menu. One function
(`leave_draw_for_move()`, beside the other). A polygon begun is dropped, as every competing
command drops it (Escape closes and stores it), so its sentence is `Move: polygon given up`.
A drawing command that only waits for its first click (`r` pressed, no click yet) or rests
between two wires goes off at the move's door too, with no word, as the other gates take it
(issue 2206): left on, its next click would begin the shape under the move.

**A move or a copy that only waits.** Edit > `Move objects`, its two stretch entries and
`Duplicate objects` wait for a click, and so do `m` and `c` with nothing selected. With
`infix_interface` off (the Cadence keys) the key of a drawing command pressed then takes the
wait's place, as before. With it on (the value the program starts with) the key begins the
shape at the pointer at once and the wait stayed up beside it: the next click began the move
with the shape begun, and after the stretch entry, `r` and two clicks the rectangle was
stored and gone at the pointer's next step (with the stock keys a wire and a line the
same): the same loss by a third road, measured with the stock keys and with the Cadence
keys and `infix_interface` on. Now the wait goes off at the drawing command's door, with no
word (nothing was in progress), in `leave_move_copy_for()`: the click that follows is the
shape's.

So no key, no menu entry and no toolbar button makes "a move under way and a shape begun" any
more, in either order and with `infix_interface` on or off.

**Where the sentence is said.** In the status line, held, and in the Command window, as the
sentences of the other give-ups are (`door_gave_up_say()`): the status line of a tall window
can lie below a short screen.

**What the rule changes for a copy.** A copy under way was right before (the shape was
stored and the copy stayed on the pointer until Escape or a click put it down). Now the copy
leaves the pointer at the command's key, as the move does: after the rectangle a click on the
empty sheet puts no copy down. Nothing is lost by it (a copy in hand is not on the sheet),
and `c` takes it again. It is built because the rule of issue 2205 names a move AND a copy;
Open 1.

**What the other order changes where nothing was lost.** With a copy (`r`, one click, then
`c`), and with the stock keys' `m` and `infix_interface` off, the rectangle's second click
stored it and it stayed; the copy or the move was still on the pointer until a click or
Escape. Nothing was lost there. Now the rectangle is given up at `c` or `m` there too: one
rule at every door of a move and a copy, in both sets of keys. Open 1.

## Limits

- **After the give-up the device is still selected**, as after Escape of a move. The Delete
  key pressed after the rectangle therefore deletes the device (row A4 reads what is
  selected and what goes).
- **A coordinate form** (`xschem rect 300 300 400 400`, `xschem line ...` typed in the
  Command window or run by a script with a device on the pointer) is no door of the rule:
  those forms are the lines of a replay. The move stays under way and the old fault is
  there: the shape is stored with a step of the sheet in mid-move (row N1 holds only that
  the move is still under way). No session log has such a line with a move under way: a
  move's line is written when the move is put down. The same for the move's own forms with
  a place or a distance (`xschem move_objects 40 0`, `xschem move_objects start 300 300`,
  `xschem copy_objects 40 0`): given with a shape begun they begin or do the move and leave
  the shape begun. That is the one road left to "a move under way and a shape begun", and
  the road the rows of issues 2205, 2113 and 2114 now take to it (Suite, below). Open 3.
- **The zoom box and the placements** (a symbol, a text, a pin) are no doors of either
  rule: `t` gives a move up since issue 2006, with no sentence; the zoom box and the others
  are as they were. A zoom box begun is left alone by the move's door too: it stores nothing.
- **Nothing selected and the move's key.** `r`, one click, then `m` with nothing selected:
  the rectangle is given up and the key then asks for its object (with the Cadence keys
  `Stretch: click an object to move it (wires stay connected)`, held). That prompt is said
  after the give-up and stands in the status line; the sentence of the give-up is then in
  the Command window only.
- **A press and a drag on a device** begin no move while a shape is begun: the click belongs
  to the shape (`handle_button_press()` asks the shape first and selects nothing while one
  is begun), so the drag is no door of the rule.
- **A drawing command typed in the Command window** (`xschem rect` or `xschem line gui`, a
  click begins the shape) and then given up by `m` leaves its start in the log (`xschem
  rect`) and no line for the give-up: the start of a typed drawing command is a line and
  nothing ends it, however it ends (issue 2261, Limits). The same for a snap wire typed
  (`xschem snap_wire`): its replay ends on the session's sheet with the command waiting.
- **A move asked in the Command window** (`xschem move_objects` typed, a click picks the
  device up) and then given up by a drawing key leaves its start in the log and no line for
  the give-up, as its Escape does (issue 2245, Limits): that replay ends with the move
  waiting for a click.
- **A drag with the button still held** and the key of a drawing command: by the same road
  as `t` (issue 2006): the drag is given up at the key with the sentence, the device is at
  its place, and the release finds no move (the device selected, the sheet unmodified).
  Row G3. (Before: the release put the device down where the drag had it.) Since issue
  2304 a held drag is given up for EVERY key that is not the drag's own, before the key's
  door is reached (`held_drag_key()`, `src/callback.c`), and the sentence there is the
  general one, `Move given up, as Escape does`; the door's own sentence
  (`Rectangle: move given up, as Escape does`) is what a move that is no held drag says.
- With `infix_interface` on the key starts the shape at the pointer at once; the give-up
  comes before it all the same: the device at its place and selected, the rectangle stored
  at the one click that follows. Row G2. The sentence stands in the status line for the
  hold's time (`STATUSMSG_HOLD_MS`, five seconds) while the pointer goes, or until the next
  click, as with `infix_interface` off: seen on a display with the pointer moved 60 and 120
  pixels after `m` and `r`.
- **Where the status line is out of view** (a window taller than the screen, as a window
  size saved on a larger screen makes it) the sentence is read in the Command window, when
  that window is up. It says what was given up, not how to take it
  again (`m` or `c`: the device is still selected).
- **A move begun by a script with a polygon begun** (the coordinate form above), then `r`:
  the key gives both up (the move, and the polygon with nothing stored) and says the
  sentence of the move, which is said last. Row G1; issue 2205's rows hold the Escape of
  that state.

## Open (the user's to decide)

1. **The copy.** Built: the key of a drawing command gives a copy under way up too, as the
   rule of issue 2205 says it. The other option: leave a copy under way alone (it was right
   before: the shape was stored and the copy stayed on the pointer). One line of
   `leave_move_copy_for()` would do it. The same question in the other order (a shape begun,
   then `c`): the shape is given up at the copy's door, where before it was stored beside the
   copy; `leave_draw_for_move()` would then return at once for `Copy`.
2. **The rule itself** is the driver's choice under the user's words of 2026-12-11 (issue
   2205 filed it as the user's to decide because it changes what those keys do with a block
   on the pointer). The other option: leave it (nobody draws a rectangle with a block in hand
   on purpose), and the fault of the first section stays.
3. **The coordinate forms.** Built: a form a script gives with a place or a distance
   (`xschem rect x1 y1 x2 y2`, `xschem move_objects dx dy`, `xschem move_objects start x y`)
   is no door of either rule (Limits, first bullet): a replay's line is run as it was
   written. The other option: gate those forms too; then a script that draws while it holds
   a move loses the move at its drawing line, and the suites lose the road to the state.

## Suite

`tests/headless/test_draw_key_gives_up_a_move_2259.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows K (each of the six keys with a move and with a copy), A
(the bench: the rectangle, Escape, `u` and `U` against a hand list, the Delete key, a click
and `m` after it, the autosave file), W (a wire, a line, a polygon closed on its first
point; a copy and a click after the rectangle), B (one level down), C (the undo in memory,
fluid editing off), S (two devices), V (the verbs of the menu and the toolbar; the
right-button menu), G (a polygon begun before the move; `infix_interface` on; a drag with
the button held), N (as before: a coordinate form; the key with nothing under way), L (the
session's lines given again through the replay door; with `--logdir`). For the other order:
M (each of a rectangle, a polygon, a wire, a line, an arc and a circle begun, then `m` and
then `c`: the thing gone, the sentence, the move put down as with nothing begun, `u` and
`U`), D (the other doors of a move and a copy with a rectangle begun; the right-button
menu's two entries with a polygon begun), Q (a drawing command that waits or rests), MS (the
stock keys), SW (the snap wire's keys and verb with a move and with a copy), QW (a move or
a copy that only waits, then `r`, with `infix_interface` on).

The rows of `tests/headless/test_escape_move_then_polygon_2205.tcl`, of groups P and R of
`tests/headless/test_move_given_up_at_quit_and_way_up_2113.tcl` and of group B of
`tests/headless/test_wire_or_line_begun_given_up_at_way_up_2114.tcl` hold what Escape, a
quit and the way up do with a move under way AND a shape begun. They made that state by
keys (Shift-P, then `m`). No key makes it now, so each of those rows begins the shape by its
key and the move by a script's form with a place (`xschem move_objects start <x> <y> kissing
stretch`, the proc `move_by_script` of `tests/headless/door_in_hand_lib_2113.tcl`: what the
key `m` begins with the Cadence keys); the one row with a copy presses `c` past the gates
(`xschem test_gate_bypass`). What each row expects is unchanged.
