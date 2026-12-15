# 2162 — The hover outline and a press use ONE position, the one the crosshair shows

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=8`

Item N2 of the twelfth round of the batch `doc/claude/left_1915_batch/`, the user's own wish
of 10 December 2026: "the hover highlight ... is not matching (it SHOULD!!) the snap cursor
position ... I click and drag to draw a selection rectangle and end up moving-connected some
object. The snap-cursor (when it is enabled) IS THE position that should be used for
actions." Built in two parts (part 1: the hover outline, the fly-lines, the button-1 press
and release, the start of a drag, the crosshair after a key that changes the view; part 2:
every other place of the schematic editor that asks "what is under the cursor"; a repair
pass after the reader of the whole item: the picks written in Tcl, and three narrowings).
Receipt of all three: `doc/claude/left_1915_batch/receipts/R12-N2-fix.md`.

## What a designer did and saw

With the Cadence-style settings (`src/cadence_style_rc`: `draw_crosshair 1`,
`crosshair_size 2`, `use_cursor_for_selection 1`) the sheet shows two marks: the arrow
pointer, and the small crosshair on the grid point nearest to it. They were read by
different parts of the editor:

- the button-1 press took the object under the **crosshair**;
- the dashed yellow hover outline, and the hover fly-lines, showed the object under the
  **arrow**;
- with pin selection on (`en_pin_select 1`), the press looked for a pin under the **arrow**;
- the double click, the Alt click, the right button with Ctrl or with Shift, the click of
  the net highlight and deselect modes, the click that follows the keys `m`, `c` and the
  rotate and flip keys with nothing selected, the Descend pick, and the test of WHICH handle
  of the taken object is pressed all read the **arrow**.

So the outline said one thing and the press did another. Measured on the bench `tb_bandgap`
as the start line shows it on a 1366x768 screen, the pointer put on every third pixel of
the sheet (135248 places): at 5168 places the outline and the press disagreed.

- At 3223 places the outline showed NOTHING and the press took an object. A press and drag
  there, meant as a selection rectangle, moved the object with its wires (6 of 6 tried: the
  block `x1` from just outside its box, two texts).
- At 1371 places the outline showed an object and the press took nothing.
- At 574 places the outline showed one object and the press took another; where the arrow
  was on a pin and the crosshair was not, the drag began a wire from that pin.

A second thing, met while measuring: after a key that changed the view or the snap with the
pointer at rest (the arrow keys, `f` from another view, Alt+Up, Alt+Down) the crosshair
stayed drawn on its old place of the sheet, which the new view shows somewhere else, until
the pointer moved. A click with no motion in between acted at the pointer while the
crosshair stood elsewhere.

## What it does now

One function answers "where does this action happen": `action_pos()` in `src/callback.c`
(with `action_follows_crosshair()` and `action_pos_of()` beside it).

- **When a crosshair is drawn and stands for the pointer** (`draw_crosshair` on, and
  `use_cursor_for_selection` set or the full-size crosshair, `crosshair_size 0`; never in the
  Waveform Viewer) the place is the crosshair's: the pointer snapped to the grid.
- **Otherwise it is the raw pointer, exactly as before.** Nothing changes for a session
  without the crosshair, or with a small crosshair and `use_cursor_for_selection 0`.

What asks it:

- the hover outline (`draw_hover()`) and the hover fly-lines (`draw_flylines()`);
- the button-1 press (`handle_button_press()`): its object, as before, and its pin (the
  plain press that begins a wire from a pin or selects the pin, the Shift press that adds a
  pin);
- which HANDLE of the taken object is pressed (`edit_wire_point()`, `edit_line_point()`,
  `edit_rect_point()`, `edit_arc_point()`, `edit_polygon_point()`, and a curve's control
  point in `find_closest_bezier()`): with the crosshair on a free wire end the end is
  grabbed wherever the arrow is inside the grid cell;
- the two places where a release selects "what is under the cursor" again, and the start of
  a Shift drag (`handle_button_release()`, `handle_motion_notify()`): all three ask the place
  of the PRESS (`action_pos_of()` of the press's pixel), so a pointer that moved a pixel or
  two with the button down, under the drag threshold, does not move the answer to another
  snap point;
- the double click (`handle_double_click()`: the Cadence-style grow, and the pick that opens
  the properties of a locked device);
- the Alt click and the deselect mode (`unselect_at_mouse_pos()`, `deselect_mode_click()`);
- the right button with Ctrl and with Shift (`handle_button_press()`);
- the click of the net highlight and unhighlight modes (`net_hilight_mode_click()`);
- the click that follows a key armed with nothing selected (`m`, `c`, the rotate and flip
  keys) and the Descend pick (`check_menu_start_commands()`);
- the select-same-net chords (`act_select_same_net()`, `act_select_same_net_add()`);
- the click that runs a launcher (`launcher()`: what it takes off the selection after);
- the typed command `xschem closest_object`;
- a snapped wire (`snapped_wire()`), where Shift moves the crosshair itself to the nearest
  pin (`snap_cursor 0`): the wire starts and ends at the pin the crosshair is drawn on;
- the picks written in Tcl, for their OBJECT and their NET, through ONE getter,
  `xschem get action_pos` (a list `x y`): the Calculator's pick (`calc::pick_click`), the
  results window's pick (`rdw::pick_click`) and plot difference (`ase::ui::pd_click`). They
  read the raw pointer since issue 1303, and still do in every session where no crosshair
  stands for the pointer (the getter answers the raw pointer there, never the snapped one
  by itself). Measured in the user's form on the bench at every fifth pixel: at the 1943
  places where the arrow and the crosshair are on different things, the picks' own hit
  tests answered for another object than the outline is on at 1943 (Calculator, plot
  difference) and 1074 (results window) of them before the repair pass, and at 0 after it;
  with the crosshair off the table is the one of the code before the round.
  **Not the PIN RULE of those picks** (`ase::ui::sod_terminal_at`: the save and plot
  prompt's click and its words, the Calculator's current pick and its words): it reads the
  arrow, with or without a crosshair, as before the round (Limits).

**After a key, a button or a wheel step that changed the view or the snap** (`callback()`,
its last block): while a crosshair that stands for the pointer is drawn and nothing is in hand, the crosshair, the hover
outline and the fly-lines are brought to the pointer's place in the new view at once, so the
position a following click reads is the one the crosshair shows.

The same sheet after the change: the outline is on the object under the crosshair at all
135248 places. At the 5168 places where the arrow and the crosshair are on different
things, a click, a double click, an Alt click, the right button with Ctrl and with Shift, a
click in the net highlight mode and a click after the key `m` and after the key `c` were
done for real: each leaves what it leaves with the arrow on the crosshair itself (0
differences; before the round the double click differed at 255 of 699 places tried, the
right-button chords at 316, the two keys and the Alt click at 336). At the places where the
old code moved a block under no outline, the block is now outlined before the press.

## What stays at the raw pointer, and why

- **The corners of a selection rectangle** (`select_rect()`, the first corner kept at the
  press, the area deselect): a rectangle takes what lies between two snap points.
- **A pan, and a zoom about the pointer.**
- **Where something is PUT** (a wire's points, a placed device, a pasted or moved object,
  the pivot of a rotation, the place the right button's menu hands to an insert command):
  snapped by its own rule already, with or without a crosshair.
- **The diamond of Options > `Draw snap cursor`** (`find_snap_position()`): a wire-drawing
  aid that looks from the arrow, not this position.
- **A graph of the sheet** (`waves_selected()` and the Waveform Viewer's own cursor).
- **Typed commands that are given coordinates** (`xschem select_at`, `object_at`, `pin_at`
  and the like): the place typed.

## Limits

- **The crosshair need not touch an object to take it.** The pick distance is 12 pixels
  times the display's scaling (about 17 pixels on the screen measured) around the crosshair,
  as it was around the arrow. The outline shows what will be taken before the press.
- **What a click at a crosshair cannot take: an object, or a pin, that lies between snap
  points and farther than the pick distance from each of them.** Measured on the bench
  `tb_bandgap` and its block at the default snap of 10 (which the Cadence-style settings
  keep) and at 5, from the view the sheet opens in to 8 times closer: nothing. At a snap of
  20 (one Alt+Up) the wires and pins on the odd tens are out of reach once half a snap step
  is wider than the pick distance (the figures are in the receipt).
  A selection rectangle still takes such an object. A finer snap (Alt+Down in the
  Cadence-style keys) or a wider view reaches it with a click.
  (Note of 2026-12-15: since issue 2305 a PIN's pick distance is the smaller of the screen's
  and one snap step, a step counting as ten units at least; a wider view therefore widens a
  pin's reach only up to one snap step, which still covers a pin between snap points.)
- **Where the arrow is inside an object's box and the crosshair just outside it** (a label
  that lies along a wire, its box a few units tall), every action takes what is under the
  crosshair: the wire, when it is within the pick distance, or nothing. Before, the click
  took the wire and the double click grew from the label under the arrow. So a double click
  there grows from the wire, and Edit Properties after it opens the first label of the net,
  as after a double click on a wire (rows GQ4b, with the crosshair, and GQ4c, without it, of
  `tests/headless/test_dblclick_connected_grow.tcl` stand on the place row GQ4 stood on;
  GQ4 itself was moved to where the crosshair is in the label's box too).
- **A handle is grabbed within 7.4 pixels of the crosshair** (a polygon's point: within 3.7
  sheet units). A wire end, a box corner or a polygon point that lies off the grid by more
  than that from every snap point is grabbed only after a finer snap.
  Measured on the bench `tb_bandgap` and its block: at the snaps of 10 and 5 every wire end
  lies on a snap point; at 20, 8 of the bench's 22 wire ends, and 78 of the block's 116 from
  2 times closer than the block opens.
  **With the arrow exactly ON such an end and its wire selected, a press takes the wire the
  crosshair is on and a drag moves that wire whole** (the end is not taken by itself; rows
  O1 and O2 of the suite; before the round the end followed the arrow). The end is reached
  with a finer snap (Alt+Down), or with Ctrl held and a rectangle dragged around the end (a
  plain rectangle takes nothing, or the whole wire, before the round too). Counted by the item's reader over the
  sheets of a designer's own work: wire ends off the 10 grid, 998 of 25944, in 75 of 241
  sheets; 969 of them lie on the 5 grid.
- **Where a PIN is under the crosshair the press takes the pin; since issue 2223 the outline
  is on that pin.** Until then (older than this issue and not built in it) pin selection
  reached further than a device's box and the hover outline did not show the pin a press
  would take. Measured then by the
  item's reader on the bench: at 117 of 885 places tried a click selects a pin (and a drag
  begins a wire) while the outline is on the pin's own instance (33) or on another object, a
  wire or a label (84). Over all 48830 places of a sheet at every fifth pixel, no outline is
  on and the press's pin test finds a pin: bench 24 (44 before the round), its block 248
  (287 before). The same class at a junction of wires: with nothing selected a click with
  the crosshair on the junction begins a wire and selects nothing while the outline was on
  one of the wires, before the round and after it. Since issue 2330 the outline there is a
  dashed box on the wires' end, the point the wire begins from; the click is as it was.
- **The release in the Cadence profile that keeps only the clicked object of a larger
  selection** asks this position too since issue 2224 (`handle_button_release()`); until
  then it read the snapped pointer whether or not a crosshair is drawn.
- **While Shift moves the crosshair to the nearest pin** (`snap_cursor 0`) only the snapped
  wire reads the pin's place. A Shift PRESS there still reads the snapped pointer: Shift and
  a drag is the adding rectangle, which must be able to start anywhere.
- **The picks of the Calculator, of the results window and plot difference are under the
  rule for their object and net** (above): with a crosshair that stands for the pointer a
  device or a wire that lies between snap points and farther than the pick distance from
  each of them is reached by such a pick only after a finer snap, which is what issue 1303
  chose against for a session with no crosshair, and that session is as it was.
- **A device PIN is taken by those picks where the ARROW is on it**, with or without a
  crosshair: the pin rule of the save and plot prompt and of the Calculator's current pick
  stays at the raw pointer. A pin lies on a snap point; asked at the crosshair, every click
  on a wire's end at a device would be that pin's current, and a net held only by wires one
  snap step long between pins could not be picked for its voltage. So at a pin the dashed
  outline (at the crosshair) and this pick (at the arrow) can name different things; the
  pin's marker and the prompt's words say which the click takes. Measured by the item's
  closing reader on the bench at every fifth pixel (48830 places) while the pin rule stood
  at the crosshair for one pass: the kind of what the prompt's click queues changed at 95
  places, at 67 of them a net's voltage became a pin's current. The outline shows a pin
  since issue 2223, but not while such a pick waits (then it is the object under the
  crosshair, as before); whether the pin rule follows the outline is open there (issue 2223,
  Open 2).
- **No hover outline is drawn in the deselect mode, nor while a key-armed pick-up waits for
  its click** (`draw_hover()` draws only with nothing in hand). The click there takes the
  object under the crosshair; nothing announces it. As before.
- **The crosshair is still left on its old place until the next pointer motion** after a
  view change made with something in hand (a wire, a move, a rectangle), after one made
  outside `callback()` (a menu entry, a toolbar button, a typed command), and after the last
  step of a drag that pans the sheet. As before.
- **Without a crosshair, and with a small crosshair that does not stand for the pointer
  (`use_cursor_for_selection 0`), nothing is brought up to date after such a key**, as
  before the round: the hover outline stays on the old object, and that small crosshair on
  its old place, until the pointer moves (row K6 of the suite).
- **The join of the twelfth round** (suite `tests/headless/test_ase_join_run_bars_forms_2188.tcl`, row `JA-P1`): an Outputs pick started
  from the ASE-L window, a real click with the arrow four units off a wire, the crosshair on
  (the user's settings) and off: the net at the snap point becomes one Outputs row, which the
  Outputs pane shows. The sheet is zoomed in there, so that the arrow is out of a click's own
  reach of the wire: over a scratch copy of `ase::ui::sod_click` that reads the arrow for its
  net the click takes nothing.

## Open (the user's to decide)

1. **CONFIRM: a press looks for a pin under the crosshair too.** Built, because the user's
   sentence names the crosshair as THE position and a press with the crosshair on nothing
   otherwise still begins a wire from a pin beside it. The alternative: the pin stays under
   the arrow, as the pin selection spec said, so that a pin off the grid is selectable at any
   zoom.
2. **The Cadence-profile release without a crosshair** (Limits): BUILT in the second batch,
   issue 2224: it asks the one position (a session without the crosshair changes there).
   Not counted as open any more.
3. **CONFIRM: the handles of the taken object are tested at the crosshair.** Built. The
   alternative: the arrow, as it was (then a press with the crosshair on a free wire end
   grabs the end or begins a new wire depending on where the arrow is inside the grid cell).
4. **CONFIRM: the crosshair after a key that changes the view or the snap** comes under the
   pointer at once (built, with nothing in hand). The alternative: leave it until the next
   motion, as it was.
5. **CONFIRM: the rule as a whole and its limit**: every press, pick mode and key of the
   schematic editor that asks "what is under the cursor" asks the crosshair's place when a
   crosshair stands for the pointer; what lies between snap points is reached with a
   rectangle or a finer snap.
6. **CONFIRM: a snapped wire, with the snap cursor off, starts at the pin the crosshair is
   drawn on** (built). The alternative: the pin nearest to the arrow, as it was.
7. **The Shift press while the crosshair sits on the nearest pin** (Limits). Not built.
8. **CONFIRM: the picks written in Tcl ask the one position for their object and net; a
   device pin is taken where the arrow is on it, as before** (built in the repair pass and
   narrowed in the last pass). The alternatives: the arrow for everything, as issue 1303
   left them (then, with a crosshair, such a pick takes another object than the outline is
   on); or the pin at the crosshair too (offered, not built: Limits).
9. **CONFIRM: a double click with the arrow inside a label's box and the crosshair on the
   wire beside it grows from the wire**, and Edit Properties then opens the first label of
   the net (Limits). Built by the rule; kept. The alternative: the label under the arrow,
   as it was (then the double click reads another place than the click it follows).
10. **Where a pin is under the crosshair the press takes the pin while the outline is on the
   instance, on another object or on nothing** (Limits). The outline: BUILT in the second
   batch, issue 2223. The other half (the pin rule of the Tcl picks follows the outline) is
   not built and is carried as Open 2 of issue 2223. Not counted as open here any more.

Beside this issue, for the session log's own item: a pick-up after the key `m` is written
into the session log as `select_at` and `move_objects ... kissing` (a connected move), and
four kinds of click write no line. Older; named in the receipt's `## Join`. Built since:
issue 2225.

## Suite

`tests/headless/test_action_pos_2162.tcl`, registered in both lists of
`tests/run_regression.tcl`. Part 1's rows: P (the fixture), H (the outline, display), F (the
fly-lines, display), G (the user's steps), L (the limit and the rectangle), K (the crosshair
after a key), R (the session log line of a click, `--logdir`). Part 2's: Q (its fixture), M
(the net highlight and deselect modes), A (the Alt click), B (the right button with Ctrl and
with Shift), D (the double click), V (the keys that arm a pick-up, the Descend pick), S (the
select-same-net chords), E (the handles), W (the snapped wire), T (the launcher), C (the
typed command), Z (a curve's control point), U (the release that selects again). The repair
pass's: K6 (a small crosshair that does not stand for the pointer, after a key), U3 to U6
(the release after a pointer that moved under the drag threshold), O (a wire end off the
snap grid), Y (the same position under the profile of `src/cadence_style_rc`), X (two tabs,
display), I (the picks written in Tcl: the getter, the text of the six procs, and what each
hands to its hit test on its default path at a few hundred places). The Tcl picks: rows P3, K13 and K13b of `tests/headless/test_rdw_window_1245.tcl`
(in no list: issue 1655) and row C3 of `tests/headless/test_rdw_keys_1245.tcl` (registered,
display), both on issue 1303's own sheet. The probes in the user's form are in the receipt.
