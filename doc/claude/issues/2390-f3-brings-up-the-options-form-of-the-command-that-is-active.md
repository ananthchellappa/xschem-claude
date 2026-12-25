# 2390 — F3 brings up the options form of the command that is active

**STAMP:** `v1 claim=fixed tree=5f8a5ae89 stamped=2026-12-24 fix=taken open=9`

A designer asked for what Cadence does: while a command is active (a wire, say), F3 brings up
a form with the options of that command, such as thick for a wire or dashed for a line. A
command that takes options shows no form when it is started; it runs on its defaults, and the
form comes when F3 is pressed. Before, a wire, a line, a rectangle, an arc, a circle and a
polygon were always stored plain, and thick, dashed or filled had to be typed into the property
form of each object afterwards (`q`). Suite: `tests/headless/test_f3_command_options_2390.tcl`
(registered, both lists).

## What a designer did and saw

Measured before the change with real keys on a private display, with the Cadence key file
sourced (`persistent_command`, `cadence_compat`, tabs):

- F3 was bound to nothing: no row of the key table, no binding of the drawing area. Pressed
  with nothing under way, with a wire waiting for its first click and between two pieces of a
  wire, it changed nothing and said nothing.
- `w`, a click, a click: each click stored a plain piece (`N ... {lab=#net1}` in the saved
  sheet) and left the next piece on the pointer. One Escape ended the wire.
- `Shift-L`, two clicks: a plain line (`L 4 ... {}`); one Escape left the line command on for
  the next line, a second ended it. A rectangle, a polygon, an arc and a circle ended by
  themselves after one shape, each stored with `{}`.
- `l`, `p` and `i` brought their own forms up at once, with the keyboard in the form's first
  field. F3 typed with one of them up did nothing.

## What it does now

One action, **Command options** (`tools.command_options`), on **F3** as shipped. It is a row
of the key table (`xschem bind key 65472 0 canvas tools.command_options idle`, so another key
is one line of a key file) and of the action table (the Command palette lists it). The
Cadence key file names it in a comment of its own with the line that moves it. Where "F3"
stands below it is the key as shipped: the sentences the action says name the key the key
table holds for it at that moment.

**The forms.** F3 with one of these commands active, in the window the key was typed in:

| command | title of the form | what it shows |
|---|---|---|
| wire, snap wire | `Wire options` | `Thick`; `Corner`: `as the pointer goes`, `straight piece`, `horizontal first`, `vertical first` |
| line | `Line options` | `Thick`; `Dashed, length` and the length |
| rectangle | `Rectangle options` | `Thick`; `Dashed, length`; `Fill`: `as the layer`, `none`, `solid` |
| arc, circle | `Arc options`, `Circle options` (one set of options) | `Thick`; `Dashed, length`; `Fill`: `none`, `as the layer`, `solid` |
| polygon | `Polygon options` | the same as the arc |

A command is active from its start to its end: while it waits for its first click, with a
piece or a shape begun, and, with `persistent_command`, while the wire or the line command
rests between two runs (`xschem get command_active` answers its name: `wire`, `line`, `rect`,
`arc`, `circle`, `polygon`; `move`, `copy`, `place` and `other` for what has no options form;
empty with nothing under way).

**No form at the start.** The keys, the menu and the toolbar start each command as before,
on its options as they stand.

**What is set applies from the next piece or shape on.** The engine asks for the options at
the moment it stores an object (`drawn_options()` in `src/actions.c`, which asks
`command_options_prop`) and stores the attribute as a designer types it into the property
form: `bus=true` for thick, `dash=<length>` for dashed, `fill=false`, `fill=true` or
`fill=full` for the fill (a rectangle with no `fill` is filled as its layer, an arc and a
polygon are not, so `none` is `fill=false` for the rectangle and no attribute for the other
two). A tick ends nothing: the piece on the pointer stays on the pointer. The piece or shape
that is on the pointer at the moment of the tick takes the option at its click: it is stored
then, as the options stand then. Nothing that is on the sheet already changes. A length typed
into the form counts at once, also before Return.

**A rectangle on the pin layer of a symbol takes no option.** Drawn there (a sheet named
`.sym`, the rectangle's layer the pin layer) it is a pin, and it is stored with no attribute
whatever the rectangle's options are. On another layer of the symbol, and on the pin layer
of a schematic, a rectangle takes them as every rectangle does.

**A thick piece in one line with a plain one stays a wire of its own.** With `autotrim_wires`
the tidy of the wires welded two pieces in one line whatever their thickness, and the piece
that went took its attribute with it: `Thick` ticked in the middle of a straight run gave one
long plain wire. The weld is now made only between pieces of the same thickness
(`trim_wires()` in `src/check.c`), at every piece drawn, at a load and at a stretch; the
same holds for a piece made thick in its property form. A piece put down INSIDE a wire of
the other thickness has its stretch: a thick piece inside a plain wire leaves plain, thick,
plain, and a plain piece inside a thick wire leaves thick, plain, thick (before, the piece
went into the wire that covered it).

**A device moved with its wires where its feed changes thickness** leaves no slanted wire at
the joint. The pass that gives a moved pin its exit stub (`insert_exit_stubs()` in
`src/move.c`) slides the piece at the pin one grid along the pin's normal and takes the end
of every wire at that piece's far end along; a wire that goes on there in the piece's own
line gets one end moved sideways and is left neither horizontal nor vertical. With the weld
above, a joint between a thick and a plain piece stands at the user's settings, and `w`, a
click, a click, F3, `Thick`, a click on a device's pin, then the device moved to the right
left the plain piece slanted. Now, where the two pieces in one line are all that ends at that
far end (a bare joint), the pass declines and the feed stays as the move put it, each piece
as thick as it was. Where the feed's other end is on a pin or a label, that is one straight
run to the pin, the copper of the same sheet all plain, and the next move of the device, or
of what stands at the feed's other end, is made with every pin on its net. Where the feed's
other end is a corner, the sheet all plain gets its bar one grid out and an exit stub at the
pin; the sheet with the joint keeps the straight run and gets no stub. The decline was that
narrow on purpose: at every other far end the pass did what it did before this issue. What
the decline leaves undone is in the Limits; what the pass does at a T, and where a feed is
laid across a pin of a device that moves too, is issue 2393.

**A wire pulled with the button held.** With pin selection on (`en_pin_select`, which the
Cadence key file sets) a press on a device's pin and a drag begin a wire from the pin; when
the button is let go the piece is on the pointer and the wire command is active, so F3
brings `Wire options` there too, and the click that puts the piece down stores it with the
options as they stand (`Thick` set: `N 300 -100 300 0 {bus=true}`). The free end of a wire
pulled the same way is no new piece: that wire grows and keeps its own thickness, whatever
`Thick` is.

**With the stock settings** a wire ends at its first click, so F3 is pressed while the piece
is on the pointer (`w`, F3, tick `Thick`, click), and the form goes with that click. With
`persistent_command` (the Cadence key file) F3 is pressed at any moment of the run.

**The corner style** of the wire is the window's own setting, the one the menu's `Enable
orthogonal wiring` and the key that cycles the corner already change: `as the pointer goes` is
orthogonal wiring on; the other three turn it off and set the corner (`xschem set
manhattan_lines 0|1|2`, new, beside `xschem get manhattan_lines`). The form follows when the
key changes it.

**Remembered for the session.** One set of options per command for the whole session, every
window and tab: `command_option <command> <option> ?<value>?` reads and sets one
(`command_option wire thick 1`, `command_option rect fill full`, `command_option line dash
7`). A command started again finds them, form or no form. A new xschem starts plain: nothing
thick, nothing dashed, the length 5, no fill attribute. No file of the user is written.

**The form stays up while its command is active and comes down when it ends**: at the Escape
that ends it, at another command, at the shape put down (a rectangle, an arc, a circle and a
polygon end by themselves). With `persistent_command` it stays between two wires and while the
line command rests. `Close` takes the form down and leaves the command active; the line under
the choices says so (`applies from the next piece on; Close leaves the command active`). The
form belongs to the window whose command it serves and stays above it; F3 in another window
or tab serves that window's command with the same form; the window closed, the form goes.

**Where the form stands.** Over the upper right corner of the drawing area of the window it
serves, whole inside the screen; it does not look at where the pointer or the piece in hand
is. Where it stood when it came down is where it comes up the next time it serves that
window (one place per window, for the session), so a form that was dragged stays where it
was dragged to; in a window where it never stood it comes up over that window's own corner.
A form wider than the one that stood at the kept place (the arc's after the wire's) is moved
left until it ends inside the window's right edge, where the one before ended inside it and
the window is wide enough.
F3 with the form up for the same command makes no form anew. The line under the choices
wraps in a form made narrow.

**The keyboard stays with the sheet.** The form takes no keys when it comes up, and after a
click on a tick or a choice the keyboard is back in the drawing area: tick `Thick`, then draw
and type, with no click on the sheet between. Only the length of the dashes is typed in the
form: Return takes it and gives the keyboard back, Escape puts the old length back and takes
nothing. A length that is none (`0`, `100`, `1.5`, letters, nothing) is refused in one
sentence, in the Command window and short in the status line, and the entry shows the length
in use again: ``Command options: `0` is no whole number from 1 to 99, so the dashes keep the
length 5.``

**F3 with no such command** changes nothing on the sheet, in the selection or in the undo
list, and says one sentence, whole in the Command window and short in the window's status
line:

- nothing under way: `Command options (F3): no command is active. Start a wire, a line, a
  rectangle, an arc, a circle or a polygon, then press F3 for its options form.` Status line:
  `Start a wire, a line or a shape, then press F3 for its options`.
- a move, a copy, something being placed, another command: `Command options (F3): a move is
  under way, and it has no options form. End it first; the options form is there for a wire, a
  line, a rectangle, an arc, a circle and a polygon.` Status line: `No options form here: F3
  is for a wire, a line or a shape (a move is under way)`. The move goes on.

The sentences name the key the key table holds for the action (asked where the menus ask for
an action's key, `menukeys::engine_key`): with the action moved to F4 by a key file they say
F4, and F3 does nothing. With no key bound they name the Command palette's entry: `... then
pick `Command options` in the Command palette for its options form.`

**In Create Instance, Add Wire Label and Add Pin** (`i`, `l`, `p`: they show their form at
once, as before) F3 typed on the sheet brings that form back to the front with the keyboard
in it, and changes nothing else.

**The session log.** An option set in the form writes one line that sets it again
(`command_option wire thick 1`); the corner style writes the engine's lines (`xschem set
orthogonal_wiring 0`, `xschem set manhattan_lines 2`). The line of each object drawn with an
option carries its attribute as a word of the coordinate form (`xschem wire 0 0 100 0 -1
{bus=true}`, `xschem rect 0 200 100 260 -1 {fill=full}`, `xschem arc ... 4 {bus=true}`,
`xschem polygon ... {dash=5}`); an object drawn with nothing set writes the line it wrote
before. A form that only comes up and goes, and F3 with nothing active, write no line.

**Undo.** One step per object, as before. Setting an option is no step.

## Limits

- **A script's coordinate forms ask for no option**: `xschem wire 0 0 100 0` with `thick` set
  stores a plain wire, as before. Only what is drawn by hand reads the options.
- **Move, copy and stretch have no options form.** F3 there says its sentence.
- **A zoom box started while the wire or the line command rests** ends that command, as it
  did before, and the form goes with it.
- **F3 typed inside one of the placing forms** (the keyboard in a field of Create Instance,
  Add Wire Label or Add Pin) is not bound: the form is in front already.
- **A closed window's form** comes down at the next event of a drawing area, not at the
  moment the window goes.
- **With no display** (`--nogui`) there is no form: the key's command brings up nothing and
  answers 0; `command_option` sets the options there.
- **The dashes' length** is a whole number from 1 to 99; anything else typed into the form is
  refused in one sentence, and the form shows the length in use again.
- **A piece put down PARTLY along a wire of the other thickness**: who keeps the shared
  stretch goes by where the pieces lie, not by which was drawn last. No row holds this.
- **A device moved with its wires beside a thick piece does not always lay the copper the
  same sheet all plain gets.** The clean-up passes of the move leave a thick wire out (they
  did before), and a joint between a thick and a plain piece is a place where a wire ends: a
  detour one grid beyond the pin, a jog or a dead-end stub can stand where the all-plain
  sheet has none. No row holds the copper there.
- **At a bare joint the moved pin gets no exit stub, and a feed that lies along its own device
  is not taken off it.** The pass that makes the exit stub is also the one that walks such a
  feed off the device; where it declines, the connected move can be REFUSED where the same
  sheet all plain makes it.
- **On a sheet with a thick and a plain piece in one line more connected moves are refused
  than on the same sheet all plain**, and some the other way round (made with the thick
  piece, refused all plain). In most of them the pass that makes the exit stub did not
  decline; the cause was not looked for.
- **A refused move leaves the sheet as it was and says its sentence.** With
  `fluid_enforce_invariants` 0 (it is 1 as shipped, and in the Cadence key file) such a move
  is made instead and can end in ANOTHER CIRCUIT: two pins of one device on one net, two nets
  made one, or a pin alone on a net.
- **A T at the far end of the piece at a moved pin** (the piece is one half of a bar, a stem
  stands at the joint) left the other half of the bar slanted when this issue landed: older
  than this issue, the same with a thick half and with none, and not cured by it. Issue 2393
  cures it: the piece at the pin is slid alone and the stem is cut where it lands. A wire
  that is slanted as its author drew it, alone at that far end, is taken along as before.
- **Where the far end of the piece at the pin lies on a pin of a device that moves too**, the
  slide is what takes a feed, laid across that device's pin by the move, off the pin (row S6
  of `tests/headless/test_move_landing_1822_1824.tcl` holds the move as accepted). When this
  issue landed the wire that goes on in the feed's line at that pin was left with one end
  moved sideways; issue 2393 slides the feed's whole run instead.
- **`as the layer` for an arc, a circle or a polygon is written `fill=true`**, and the
  property form (`q`) has no choice that writes it: it shows such a shape as `Default`, keeps
  the attribute at OK with no edit, and after the fill is set to `None` and back to `Default`
  it writes no attribute, which for these three shapes is no fill. The gap in the property
  form is older.
- **With `auto_set_wire_bus` on** (off as shipped and in the Cadence key file) a wire drawn
  thick on a net that is no bus is plain again at the next redraw: that setting gives every
  wire the thickness of its net's name.
- **A corner style picked while another window is the current one** is not set (the setting
  is the window's own): `Command options: the corner style was not changed. It belongs to the
  window of the wire, and another window is the current one. Move the pointer into the window
  of the wire, then pick again.` The form goes on showing the style that window has.

## Open

1. **One set of options for the whole session**, not one per window or tab: thick set in one
   window is thick in the next. One per window is a change of where the values are kept.
2. **The arc and the circle share their options.** Two sets are one more group of defaults.
3. **The fill is a choice of three** (`as the layer`, `none`, `solid`), named by what the shape
   looks like, where the request said "filled". A single tick could not say `solid`.
4. **The dashes' length starts at 5**, the property form's usual example. Another figure is
   one line.
5. **The corner style is the window's existing setting, not a remembered option**: a new
   session starts with the corner the settings give, as before. It stands in the wire's form
   only; the line command obeys the same setting and its form does not show it.
6. **No menu entry.** The action is in the Command palette and on its key. The menus but
   `File` are written by hand; a line in `Tools` is a small change.
7. **F3 is skipped while a dialog of another command waits** (the key table's `idle` word), as
   the keys of the other forms are.
8. **Options for the commands that place** (Create Instance, Add Wire Label, Add Pin) stay in
   their own forms; F3 there only raises the form.
9. **A look on the designer's own X server**: `w`, a click, F3, tick `Thick`, a click, Escape.
   The form must come up over the upper right corner of the drawing area, the next piece must
   be thick with no click on the sheet between, and the form must go at Escape. The rows with real keys ran on a private
   Xvfb under openbox; where the Windows X server puts the form and whether it leaves the
   keyboard in the sheet was not measured.

## Rows

`tests/headless/test_f3_command_options_2390.tcl` (rows `F2390-*`):

- `A1`–`A5` the engine's name of the command that is active, through every state of a wire, a
  line, each shape, a move, a copy, a zoom box.
- `O1`–`O5` an option read and set, what is refused, the attribute string the engine is given.
  `O6` the sentence of a refusal lists every command the verb takes.
- `S1`–`S6`, with the stock settings and with the Cadence key file's: each command draws one
  object plain, a second with its options set, a third plain again, read from the saved
  sheet; one undo takes the second and only it, the next the first. `S7` the stock keys that
  begin at the pointer. `S8` a script's coordinate forms. `S9` two pieces in one line of
  which one is thick stay two wires through the tidy and a load. `S10` a piece put down
  along a wire of the other thickness.
- `C1`, `C2` the corner style set while a wire is in hand.
- `M1`–`M3` a device moved with its wires, its feed two pieces in one line (a plain and a
  thick one, both ways): nothing slanted in the moved, the undone or the redone sheet with
  `autotrim_wires` on and off, one undo step, the pin still on its net; the trace of the move
  says what the pass that makes the exit stub did (declined at the bare joint, and that line
  only); a true corner keeps its exit stub. `M4` the next move after it (the device again;
  the label at the feed's other end), with the refusal of a move that changes nets on and
  off: made, both pins on their nets. `M5` a wire slanted as drawn at the far end: the move
  is made as it always was. `M6` the same joint at a pin whose normal lies (the device
  turned a quarter). `M7` a T one of whose halves is thick is no bare joint: no decline, the
  exit stub at the pin.
- `B1` a rectangle on the pin layer of a symbol takes no option; on another layer of the
  symbol and on the pin layer of a schematic it does.
- `D0` no display. `D1`–`D8` the form: not up at the start, up at F3, what it shows, stays
  while the command goes on, down at Escape, at another command and at the shape put down, up
  while the line command rests, `Close`, its buttons at a small height. `D9` it comes up
  where it was dragged to. `D10` F3 with the form up makes no form anew. `D11` the line
  under the choices wraps in a form made narrow. `D12` a length typed and not confirmed is
  settled when the form goes down (`Close`, the command ended). `D13` the form comes up whole
  inside the screen where the place it kept is at the screen's edge. `D14` a wider form that
  comes up where a narrower one stood stays inside its window. `D15` a form that is no wider
  stays where it stood, also close to the window's edge. `D16` a wider form is not moved
  where the one before reached past the edge. `D17` nor where its window is too narrow for it.
- `R1`, `R2` remembered for the session; a fresh xschem starts plain.
- `N1`, `N2` F3 with nothing active and in a move, both settings.
- `P1`–`P3` F3 with Add Wire Label, Add Pin, Create Instance up.
- `W1`–`W3` two tabs, two windows, the window closed. `W4` in a window where the form never
  stood it comes up over that window's corner.
- `L1`–`L3` the session log (`--logdir`): no line of a form that only came and went; the
  lines of a session; the log given again in a fresh xschem.
- `K1`–`K3` real keys and a real pointer on a private Xvfb: the tick by a real click and the
  next piece with no click on the sheet between; the corner style both ways; the length typed.
  `K4` the road: a run with `Thick` ticked in its middle, ended on a device's pin, the device
  moved by the key `m`: a straight feed, one `u` takes the move back. `K5` a length that is
  none typed into the form (`0`, `100`, `1.5`, letters, nothing). `K6` Escape in the length's
  entry. `K7` a wire pulled with the button held, from a device's pin and from a wire's free
  end, with `Thick` set. `K8` the next move of the device after the road's move.
- `Y1` the Cadence key file sourced in a child xschem.
- `T1` the key table's row and the action table's row. `T2` the key moved to F4 by a key
  file, then taken off by one: what the sentences name.

What each row was seen to do on the code before, and the changes that turn each red:
`doc/claude/left_1915_batch/receipts/R15-B7a-fix.md`.

## Related

- 2121, 2340: the keyboard stays where it was when a window comes up (`ase::ui::kbd_back`).
- 2272: a form stays above the window it belongs to.
