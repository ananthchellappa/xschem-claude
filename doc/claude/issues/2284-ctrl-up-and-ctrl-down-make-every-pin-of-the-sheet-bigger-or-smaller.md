# 2284 — Ctrl+Up and Ctrl+Down make every pin of the sheet 10 per cent bigger or smaller

**STAMP:** `v1 claim=fixed tree=764c0bf5d stamped=2026-12-13 fix=taken open=6`

One of the three items the user added on 13 December 2026 to the third batch of the twelfth
round of `doc/claude/left_1915_batch/`. The receipt is
`doc/claude/left_1915_batch/receipts/R14-N3-fix.md`; the probes, logs and the rehearsal are in
`/home/analog/gbs15/R14/N3/`. The suite is `tests/headless/test_pins_size_keys_2284.tcl`.

## What the user asked

In their words (13 December 2026): "Get me support (and update cadence_style_rc) for
Ctrl+Up/Dwn_Arrow to increase/decrease size (and text-size) of ALL pins
(input/output/input-output) in the schematic by 10%. Helpful for large schematics. It was a
big time-saver in cadence."

Before this change a pin had one size, that of its symbol. In the stock settings and in the
Cadence-style settings alike, Ctrl+Up and Ctrl+Down panned the sheet, as the plain arrow keys do
(an arrow key with any modifier pans; only Alt+Up and Alt+Down had a job of their own in the
Cadence-style settings: the snap).

## What it does now

**The keys (the Cadence-style settings, `src/cadence_style_rc`).** With the pointer on the
sheet, Ctrl+Up makes every pin of the sheet in view 10 per cent bigger and Ctrl+Down 10 per cent
smaller. A pin is an instance whose symbol's type is `ipin`, `opin` or `iopin` (the input,
output and input-output pins of `devices/`). The pin's body and its name grow together about
the pin's connection point, which does not move: every wire that ends on a pin still ends on
it, and the netlist is byte for byte what it was. Labels, devices and the pins of a block's
symbol are not touched. The plain arrow keys still pan. With the pointer over a graph the two
chords stay the graph's, as in the stock settings. The three other rc files
(`sky130A/`, `gf180mcuD/`, `ihp-sg13g2/cadence_style_rc`) load the one in `src/`, so they have
the two keys too.

**One press.** The new size is the size of the LARGEST pin of the sheet, times 1.1 (bigger) or
divided by 1.1 (smaller), and it is written to every pin: a press also makes all pins equal.
One press is one undo step (`u` takes it back, Shift+U makes it again), and the sheet reads as
modified. The status line of the window says what the press did, for instance

    Pin size: 6 pins set to 1.331 times the stock size

and the Command window shows the command of the press (`xschem pins_size bigger`).

**The bounds.** The size goes from 0.5 to 8 times the stock size. From the stock size 21
presses of Ctrl+Up are taken (7.40025) and 7 of Ctrl+Down (0.513158). The press beyond changes
nothing and says so in the status line and in the Command window:

    Pin size: the pins are at 7.40025 times the stock size and 8 is the largest; nothing changed
    Pin size: the pins are at 0.513158 times the stock size and 0.5 is the smallest; nothing changed

As many presses back as forth end at exactly the stock size. The smallest size is half the
stock size because much below it a pin can no longer be picked by a click on its arrow: a click
within 5 units of a pin's connection point takes nothing (an older rule of the click, at the
stock size too), and at 0.3 the whole arrow lies within those 5 units (see Limits).

**Where the size is kept.** On each pin, as one attribute at the end of the pin's own
attributes: `pin_scale=1.331`. At the stock size there is no attribute: a sheet brought back to
the stock size and saved is byte for byte the file it was. An xschem without this change keeps
the attribute and ignores it: it draws the pins at the stock size, writes the same netlist, and
a sheet it saves again still carries the attribute (measured with the build of before the
change: the saved file had the same bytes).

**The command.** `xschem pins_size bigger`, `xschem pins_size smaller` and
`xschem pins_size <factor>` (a factor from 0.5 to 8; `xschem pins_size 1` gives the stock size
back). It answers the size now written. A typed factor that lies within a thousandth of a step
of a whole number of 1.1 steps is written as that step (`7.4` is written `7.40025`), so that
the keys can bring it back to exactly the stock size; any other factor is written as typed, to
six figures. It works in the stock settings too, where the two
chords still pan; the actions `edit.pins_bigger` and `edit.pins_smaller` can be bound there to
any key (`xschem bind key <keysym> <mods> canvas edit.pins_bigger`).

**What follows the drawn size.** The pin's box (what a click and a selection rectangle take,
what the hover outline and the selection show), the key `f` (the whole sheet with the bigger
pins), rotate and flip, a copy and a paste (the new pin carries the size; pasted on a sheet
whose pins have another size it keeps its own until the next press makes all equal), and the
SVG, PostScript and PDF exports (the pin's arrow and its text are as many times bigger in the
file as on the screen).

**What does not follow it: the wires.** For the wiring a pin's body is what it is at the stock
size, whatever size it is drawn at. Where fluid editing lays a wire beside a pin (a wired
device dragged near one), which way a wire leaves a pin, and what Tools > `Remove wires running
through selected inst. pins` cuts at a selected pin are the same at every size: the wires of a
drag are, to the coordinate, those the same drag lays with the pins at the stock size. A pin
drawn large can therefore lie over a wire that was laid beside its stock body; nothing is
connected or cut by that. (`inst_wire_box()`, below.)

**Make Symbol** (the `A` key, Symbol > `Make symbol from schematic`, and the LCC form) leaves
the size out: the symbol made from a sheet is byte for byte the same file whatever size the
sheet's pins have.

**A pin placed later** on a sheet whose pins all have one and the same size takes that size.

**The form of a pin** (the key `q` on a pin: `Edit Pin`) shows the size as a line to read,
`Size:` `2 times the stock size`, when the pin has one, and keeps it when the pin's name or
direction is changed there. A pin whose direction is changed there (or by
`xschem set_pin_type`) has the box of its new direction at once, at every size: a click on the
new body takes it.

**When a press is refused** (each says one sentence in the status line and the Command window,
and changes nothing):

- a sheet with no pin: `Pin size: this sheet has no input, output or inout pin; nothing changed`
- something in hand (a wire being drawn, a move, a copy, a placement, a shape):
  `Pin size: finish or give up (Escape) what is in hand first; nothing changed`
- a factor typed beyond the bounds:
  `Pin size: a factor from 0.5 to 8 is taken (1 is the stock size); nothing changed`
- a read-only sheet, by the command:
  `xschem pins_size: schematic is read-only (use Edit > Make Editable to enable editing)`
  (by the key: the box `Read-only view` that every editing key gets on a read-only sheet,
  once, and nothing written).

A press that is refused leaves a comment in the session log (`# failed: xschem pins_size
bigger`), never a line that would act when the log is given again. The log of a session with
the keys, given again in a second xschem on the same sheet, ends at the same sizes (measured in
two processes).

## How it is built

- `inst_pin_scale()` (`src/draw.c`) answers the factor of one instance: exactly 1 unless the
  instance is a pin and carries a usable `pin_scale`. It reads the attribute itself.
  `set_inst_flags()` (`src/actions.c`) notes with one flag bit (`PIN_SCALED`) that the
  instance's text holds the word, so every other instance costs one bit test; the bit alone
  decides nothing (a pin named `my_pin_scale` has the bit and no size).
- The macro `ROTATION_PS` (`src/xschem.h`) multiplies a symbol's coordinates by that factor
  after the rotation about the symbol's origin, in the six functions that turn a symbol's shapes
  into sheet coordinates: `draw_symbol()`, `draw_temp_symbol_parts()`, `inst_text_bbox()`
  (`src/draw.c`), `symbol_bbox()` (`src/select.c`), `svg_draw_symbol()` (`src/svgdraw.c`),
  `ps_draw_symbol()` (`src/psprint.c`). Texts take the factor on their size, arcs on their
  radius.
- Nothing of the symbol is changed. What the netlister and the wiring passes read of a pin
  (`get_inst_pin_coord()`, the symbol's own pin rectangle) is what it was.
- `symbol_bbox()` (`src/select.c`) measures a sized pin twice in the one call: the drawn boxes
  (`x1..y2`, `xx1..yy2`) as before, and the boxes of the stock size beside them in the
  instance. It writes those stock boxes at every call, for every instance (for an instance
  with no size they are the two boxes just measured), so an instance that is given a size with
  no measurement is read by the wiring with its own last measured stock box. The pull and the
  sync of the annotation caches stand in `symbol_bbox()` itself, once a call, before the
  measuring (`symbol_bbox_at()`, the measuring at one factor, does neither). `inst_wire_box()` (`src/select.c`) answers the box the wiring reads: the stock one
  for a sized pin, the drawn one (the same doubles as before) for every other instance. Its
  readers: `get_pin_escape_normal()`, `fluid_seg_crosses_body()`, `fluid_perp_extent()`,
  `fluid_reroute_around_obstacles()`, `fluid_offset_foreign_pin_landing()` (`src/move.c`) and
  `break_wires_at_pins()` (`src/check.c`). See `doc/claude/WIRING.md`.
- `rest_of_props()` in `src/make_sym.awk` and `src/make_sym_lcc.awk` takes the attribute out
  of what a symbol's pin inherits from the sheet's pin.
- `xschem pins_size` is one branch of `src/scheduler.c` (with `pin_scale_write()`, which puts
  the attribute at the end and cuts exactly that end off again). The two actions are two rows of
  the action table in `src/callback.c`; the keys are four lines of `src/cadence_style_rc`: two
  bind the chords on the sheet to the two actions, two leave them to a graph when the pointer
  is over one (a chord bound on the sheet alone is taken over a graph too: measured, pins were
  sized with the pointer over a graph until the two lines were there).
- `new_pin_takes_sheet_size()` (`src/actions.c`), called by `place_symbol()`, gives a new pin
  the sheet's size, unless the pin carries the attribute already (asked of the attribute, not
  of the word in the pin's text).
- The `set_pin_type` branch of `src/scheduler.c` measures the pin's box again after the symbol
  was replaced.

## Limits

- **The sheet in view only.** A press on a bench does not change the pins of the blocks below:
  each sheet has its own size, set while that sheet is in view.
- **Pins only.** Labels (`lab_pin`, `lab_wire`) and the pins of a symbol being edited keep their
  size. The attribute typed by hand on a label or a device is kept and ignored.
- **The form `Edit Pin` shows the size and does not edit it.** One pin alone can be given a size
  by hand (`xschem setprop instance <pin> pin_scale <factor>`); the next press makes all equal.
  A value typed by hand is read by the number it begins with, as C reads a number (`08` is 8,
  `2abc` is 2, `0x2` is 2); one that begins with no number, or whose number is beyond 0.5 to
  8, is drawn at the stock size. The form names the size the pin is drawn at; for a value the
  form's own reading does not take as a number (`0x2`) the pin is drawn at 2 and the form has
  no `Size:` line.
- **At the smallest size a pin is picked by the outer half of its arrow, by its name or by a
  rectangle.** A click within 5 units of a pin's connection point takes nothing, at every size
  (the older rule of the click near a connection point, not changed). The stock arrow reaches
  17.5 units from the point; at 0.5 it reaches 8.75, so its outer half, the letters of the name
  and a selection rectangle take the pin. In the Cadence-style settings a click near a pin's
  connection point takes the connection instead of the pin, within a radius in pixels: there
  too the letters of the name take the pin at every size and zoom.
- **A recorded fluid case** (the capture of a drag for a report, `fluid_case_begin()`): the
  record holds a sized pin's drawn box. A replay measures the pin anew and is then given the
  recorded boxes (`fluid_case_box()`), which for a sized pin are not the ones the wiring reads:
  its stock body without the texts is the one the drag read (it does not depend on the zoom);
  its stock box with the texts is the replay's own measurement, at the replay's zoom, where
  every other instance is given the recorded one.
- **A hierarchical print** (`hier_psprint()`; the walk of `xschem list_hierarchy` too) measures
  the boxes at the walk's zoom and puts the drawn ones back after. The box with the texts
  that the wiring reads keeps the walk's measurement for a sized pin, and for a sized pin only
  (any other instance is read by its drawn box, which is put back), until the next
  measurement of the sheet. The closing reader measured how much that box moves with the zoom
  (one input pin with a name of 20 letters, on a display; `q14_textbox.tcl` of
  `/home/analog/gbs15/driver/verify14_N3c.md`): its left edge at -240.75 at the load and at
  -235.2, -238.663 and -236.153 at the zooms 8.658, 0.8658 and 0.08658, so 2 to 5 units, and a
  grid line can lie between; measured far out (zoom 57.72) the edge stood at -344.79. The
  body without the texts does not depend on the zoom. A walk followed by a move was not
  driven: no wire was shown to change.
- **A size given with no measurement.** `xschem setprop -fast instance <pin> pin_scale
  <factor>` and `xschem replace_symbol <inst> <a pin's symbol> fast` on an instance whose text
  holds `pin_scale` write the size and measure nothing (the leading `-fast`, and the word
  `fast` of `replace_symbol`, mean that the caller owns the box and the redraw). The command
  does not redraw (the next redraw draws the pin at its size), and the pin's box is not
  measured until the next measurement of the instance (a move of the pin, `xschem
  update_all_sym_bboxes`, `xschem reload_symbols`); until then the click and the hover read
  the box of the last measurement, and the wiring reads the stock box of that same last
  measurement (rows M7 to M10 of `test_pins_size_keys_2284`). No key, menu or form gives a
  size this way. `xschem setprop instance <pin> pin_scale <factor>` with no leading
  `-fast` measures.
- **The status line says what the last press SET.** After `u` the line of the press that was
  undone can still stand there for its five seconds.
- **The status line of a window taller than the screen is not in view** (measured with the
  user's saved window places, on a screen of 1366x768 and on one of 1920x1080: the main window
  comes up 1040 high and its status line lies below the screen's edge until the window is
  maximized). The Command window shows the command of each press and the sentence of each
  refusal.
- **A pin symbol of one's own** whose connection point is not the symbol's origin (read from
  the code, not measured): the body grows about the origin, so the drawn pin square leaves the
  wire's end, though the connection itself holds. The three pin symbols of `devices/` have the
  point at the origin.
- **Pin selection** (read from the code, not measured): the place that takes a pin's own
  connection square is the stock square; the pin is taken by its bigger body as any device is.
- **Tools > `Remove wires running through selected inst. pins`** (Ctrl-!) removes the piece of
  a wire that crosses a selected device's pin and lies under the device's body
  (`break_wires_at_pins()`): for a sized pin that is the body of the stock size, so the tool
  does at every size what it does at the stock size (measured: row M6 of the suite).
- **Help > `Keybindings (from table)`** lists the two chords with the actions' names
  (`Ctrl+Up  edit.pins_bigger (when idle)`), as it lists Ctrl+Plus; the Command palette has no
  entry for them.
- **With something in hand** the chord says the sentence above and the view stays where it is
  (measured with a wire in hand). The word `idle` of the two lines in the rc file is the
  table's own flag for a chord that is skipped while another command is still running (read
  from the code, not measured).
- **Over a graph** the two chords stay the graph's (measured with a graph on the sheet: no pin
  is written and the sheet does not pan; what the graph then does with the key is the graph's
  own code, which was not changed and not measured).
- **The other chords the Cadence-style settings bind on the sheet alone** (Ctrl+5, Ctrl+G,
  Alt+Up, Alt+Down, Ctrl+Plus and Ctrl+Minus on the main row and on the keypad) act on the
  sheet with the pointer over a graph too. They are older than this issue and are left as they
  are: in the stock settings the graph has no use of its own for any of them (measured with
  real keys; the list is in the receipt).

## Open

1. A press on a bench: should it also size the pins of the blocks below? Built: the sheet in
   view only (the other writes other sheets' files).
2. Labels (`lab_pin`, `lab_wire`): should they grow with the pins? Built: pins only, as asked.
3. The form `Edit Pin`: a field to set one pin's size, or the line to read that is built?
4. Rows in the action table's file for the two actions (a label in Help > `Keybindings (from
   table)`, an entry in the Command palette)? Not built: the file is read by many suites.
5. In the Cadence-style settings the two chords no longer pan (the plain arrows do). In the
   stock settings they pan as before and the command is there. Is that the wanted split?
6. With the pointer over a graph: should the two chords size the pins there too? Built: they
   stay the graph's, as in the stock settings.
