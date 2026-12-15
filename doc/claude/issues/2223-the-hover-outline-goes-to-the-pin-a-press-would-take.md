# 2223 — The hover outline goes to the pin a press would take

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=5`

Item NB of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`
(card N7; issue 2162, Open 10, the last place where the dashed outline did not say what a
press does). Receipt: `doc/claude/left_1915_batch/receipts/R12-NB-fix.md`.

## What a designer did and saw

With pin selection on (Options > `Enable pin selection (click a pin to select it)`; the
Cadence-style settings switch it on) a plain press looks for a PIN before it takes the object
under the cursor: a click selects the pin, a press and a drag begins a wire from it. The
dashed yellow hover outline, which shows what a press will take, knew nothing of pins. With
the pointer at a pin it was

- on the pin's own device, so a drag meant to move the device began a wire;
- on a wire or a label that ends at the pin;
- or on nothing: a pin reaches a little further than its device's box, and at a block's pins
  no outline was on while a press and a drag began a wire.

Measured in the user's form (the bench `tb_bandgap` as the start line shows it on a 1366x768
screen, the Cadence-style settings, the pointer put on every fifth pixel of the sheet, nothing
selected; the probe and its logs are named in the receipt): on the bench the press's pin
search found a pin at 882 places, and the outline was on the pin's device at 342 of them, on
another object at 516 and on nothing at 24; on its block `bandgap` at 3427 places: 1543, 1636
and 248. At every one of those places a click done for real selected the pin, and a press and
a drag (tried at every fourth) began a wire.

## What it does now

Where a plain press would take a pin, the outline is on the pin: a small dashed box about the
pin's point, the box of a selected pin's mark without its cross. `draw_hover()`
(`src/callback.c`) asks `hover_press_pin()`, which repeats the press's own test in the press's
order, at the position the press reads (`action_pos()`, issue 2162):

- pin selection is on, and the interface is the intuitive one (the Cadence-style keys force
  it);
- no click of the net highlight or unhighlight mode is waited for, and the persistent wire or
  line tool does not rest armed (Limits): those presses never look for a pin;
- no pick written in Tcl holds the press of the canvas (Limits): that click is the pick's;
- the object under that position is not already selected (a press on a selected object picks
  it up: the outline stays on the object);
- `find_closest_pin()` finds a pin there: within the pick distance of the pin's point or
  inside its drawn square, not on a locked device, not while the pin layer is hidden.

Otherwise the outline is on the object under the position, as before. `xschem hover` names
the pin as `xschem selection` names a selected one (`type pin`, the instance's index, the
pin's index, the instance's id and name).

The same two sheets after the change: the outline is on the pin at 882 of 882 and at 3427 of
3427 places, the real clicks select that pin at every one of them, and at the places where the
press finds no pin the outline is what it was before (the two scans' tables differ in the pin
places only).

## Limits

- **Only the PLAIN press is announced; the outline is not told which keys are held.** With
  Shift a press on a pin adds the pin to the selection whether or not the object under it is
  selected. With Ctrl held a press at a device's pin begins a wire from it (the pin test is
  skipped under Ctrl) and the box stays on the pin (row K1). With Alt held the click takes
  nothing (it takes an object off the selection, never a pin) and the box is on the pin (row
  K2). The outline says what the press with no key held would take (Open 5).
- **A press that begins a wire where no pin is taken had no mark of its own in this issue;
  at a wire's end it has one since issue 2330.** At a junction of wires, at a wire's end
  that is connected and (with pin selection OFF) at a wire's end on a pin, a press begins a
  wire and the outline is a dashed box on that end (issue 2330). Still as before: with pin
  selection OFF, in the intuitive interface, at a device's pin with no wire on it exactly
  under the snapped pointer a press begins a wire and the outline is on the device (Open 1;
  issue 2330, Open 3).
- **While the net highlight or unhighlight mode waits for its click** the outline stays on the
  object: that click takes the net of the object, never a pin.
- **While the persistent wire or line tool rests armed** (`persistent_command` on, as the
  Cadence-style settings have it, a last command standing and nothing in hand; the status bar
  reads `DRAW WIRE!`) EVERY plain press begins a wire or a line at the snapped pointer and
  takes neither a pin nor an object. In the Cadence profile that is the state after a wire
  ended by a double click, until Escape; without that profile, read in `escape_do()`, also
  after the first Escape of a wire, until a second. The outline there is what it was before
  this issue, on the object under the position, never on a pin (row H10). That an outline is
  on an object at all while the tool rests is older (Open 1).
- **While a pick written in Tcl waits there is no pin's box.** Such a pick (the Calculator's
  pick, Select On Design with its save and plot prompt, the results window's pick and plot
  difference: the command modes of `src/cmdmode.tcl`) holds the press of the canvas, so a
  click there is the pick's and not the editor's. `hover_press_pin()` asks the modes' own
  records (`cmdmode::holds`) and answers 0: the outline is the object under the position, as
  before this issue, which is what those picks take for a net. The picks keep their pin
  rule at the ARROW (issue 2162, Limits and Open 8, not changed): where that rule takes a
  pin, the outline is still the object, and the pick's own words on the design window say
  the pin (row K9; Open 2). A pick armed by its own door and ended by the Escape key: row
  M2. Where `cmdmode::holds` is not there (a share directory without it) no mode holds, the
  box stays and nothing is printed (row M4).
- **The outline is read again at a pointer motion, at a redraw, after a key press and after
  a button release** (the end of `callback()`), and when the net highlight mode is entered
  (rows K5 to K8). Only for a key or a release that came through the window's OWN canvas: a
  key typed in another xschem window while the pointer rests in this one acts here (issue
  1720) but leaves the outline under the pointer as it is (row M1). Not with the pointer
  off the canvas (row M3). A state changed by a command that no key or click of the canvas
  carried (a form, a script, a raw Tk binding to another command, the Options menu) shows
  at the next motion.
- **The hover fly-lines are not changed**: the star is of the net of the OBJECT under the
  position, also where the outline is on a pin (Open 3).
- **No outline is drawn with something in hand, in the deselect mode, or while a key-armed
  pick-up waits for its click**, as before (issue 2162, Limits).
- **Zoomed far out, the outline is on a pin at most places near a device.** A pin's reach is
  a distance on the screen, so with the whole of a dense sheet in view most places near a
  device are within some pin's reach: a press there takes a pin, as before, and the outline
  now shows it instead of the device (measured on 2000 devices in memory with the whole
  sheet in view: on a pin at 195 of 400 pointer places read).
- **The pin's box is as large as the selected pin's mark**, 0.6 of the pick distance to each
  side of the pin's point on the screen at any zoom; over a selected pin the dashes lie on
  that mark's box.

## Open (the user's to decide)

1. **A mark where a press begins a wire and takes no pin.** Built since issue 2330 at a
   wire's end (a junction of wires, a connected wire end and, with pin selection off, a
   wire's end on a pin): the outline there is the same dashed box on the end's point. Not
   built: with pin selection off, a device's pin with no wire on it (issue 2330, Open 3);
   and anywhere on the sheet while the persistent wire tool rests armed, after a wire ended
   by a double click in the Cadence profile, where the outline is on an object the press
   does not take. The cures offered: the same dashed box at the point the wire would start
   from; for the resting tool, no outline while it rests.
2. **The other half of the card: the pin rule of the save and plot prompt and of the
   Calculator's current pick follows the outline.** Not built (the driver's ruling 2 on the
   plan of the batch): it reverses the built choice of issue 2162, Open 8, "a pin at the
   arrow", which was measured (at 67 places of the bench a net's voltage became a pin's
   current while that rule stood at the crosshair for one pass). What IS built: no pin's box
   while such a pick waits (Limits). Still open beside it: the box where the pick's own rule
   takes a pin (the arrow on the pin's own square), which needs each pick to say what its
   click takes.
3. **The fly-line star at a pin**: of the pin's net where the outline is on a pin, or of the
   object's net as it is. Not built.
4. **CONFIRM: what the outline at a pin looks like** (built; it had to be chosen to build at
   all): the dashed box of the hover outline, as large as a selected pin's mark and without
   its cross. The alternative: the pin's own drawn square.

5. **The box while Ctrl or Alt is held** (Limits; low). The outline is not told the keys.
   The cure offered: no pin's box while Ctrl or Alt is down. The other reading: leave, the
   box marks the pin a Ctrl press begins its wire at.

## Suite

`tests/headless/test_hover_pin_release_2223.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows `NB2223-`: P (the fixture), H (display: the outline at a pin
where a wire ends, at a device by itself, above a pin where the arrow is on nothing; the
object where the press takes the object: the device selected, pin selection off, the stock
interface, the net highlight mode; the object too while the persistent wire tool rests; the
whole fixture with and without a crosshair; `xschem hover`), X (display: the pixels of the box in the hover colour and that nothing is left when
the pointer goes, in the classic and in the styled selection look, over a selected pin too),
K (display: Ctrl and Alt held at a pin; a selected wire at a pin; the resting tool in a
read-only window; the outline read again with no pointer motion after Ctrl-A, the net
highlight mode's command, Escape with a wire in hand, pin selection switched; no pin's box
while a pick written in Tcl holds the canvas's press), M (display: a key through another
window's canvas; the Results window's pick through its Escape key; a key with the pointer
off the canvas; no `cmdmode::holds`).
