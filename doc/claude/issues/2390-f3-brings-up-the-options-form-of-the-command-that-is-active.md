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
Cadence key file names it in a comment of its own with the line that moves it.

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
two). A tick ends nothing: the piece on the pointer stays on the pointer. Nothing that is on
the sheet already changes. A length typed into the form counts at once, also before Return.

**A thick piece in one line with a plain one stays a wire of its own.** With `autotrim_wires`
the tidy of the wires welded two pieces in one line whatever their thickness, and the piece
that went took its attribute with it: `Thick` ticked in the middle of a straight run gave one
long plain wire. The weld is now made only between pieces of the same thickness
(`trim_wires()` in `src/check.c`), at every piece drawn, at a load and at a stretch; the
same holds for a piece made thick in its property form. A piece put down along a wire of
the other thickness has its stretch: a thick piece along a plain wire leaves plain, thick,
plain, and a plain piece along a thick wire leaves thick, plain, thick (before, the piece
went into the wire that covered it).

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

**The keyboard stays with the sheet.** The form takes no keys when it comes up, and after a
click on a tick or a choice the keyboard is back in the drawing area: tick `Thick`, then draw
and type, with no click on the sheet between. Only the length of the dashes is typed in the
form: Return takes it and gives the keyboard back, Escape puts the old length back.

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
  not taken, and the form shows the length in use again when the entry is left.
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
   The form must come up beside the sheet, the next piece must be thick with no click on the
   sheet between, and the form must go at Escape. The rows with real keys ran on a private
   Xvfb under openbox; where the Windows X server puts the form and whether it leaves the
   keyboard in the sheet was not measured.

## Rows

`tests/headless/test_f3_command_options_2390.tcl` (rows `F2390-*`):

- `A1`–`A5` the engine's name of the command that is active, through every state of a wire, a
  line, each shape, a move, a copy, a zoom box.
- `O1`–`O5` an option read and set, what is refused, the attribute string the engine is given.
- `S1`–`S6`, with the stock settings and with the Cadence key file's: each command draws one
  object plain, a second with its options set, a third plain again, read from the saved
  sheet; one undo takes the second and only it, the next the first. `S7` the stock keys that
  begin at the pointer. `S8` a script's coordinate forms. `S9` two pieces in one line of
  which one is thick stay two wires through the tidy and a load. `S10` a piece put down
  along a wire of the other thickness.
- `C1`, `C2` the corner style set while a wire is in hand.
- `D0` no display. `D1`–`D8` the form: not up at the start, up at F3, what it shows, stays
  while the command goes on, down at Escape, at another command and at the shape put down, up
  while the line command rests, `Close`, its buttons at a small height.
- `R1`, `R2` remembered for the session; a fresh xschem starts plain.
- `N1`, `N2` F3 with nothing active and in a move, both settings.
- `P1`–`P3` F3 with Add Wire Label, Add Pin, Create Instance up.
- `W1`–`W3` two tabs, two windows, the window closed.
- `L1`–`L3` the session log (`--logdir`): no line of a form that only came and went; the
  lines of a session; the log given again in a fresh xschem.
- `K1`–`K3` real keys and a real pointer on a private Xvfb: the tick by a real click and the
  next piece with no click on the sheet between; the corner style both ways; the length typed.
- `Y1` the Cadence key file sourced in a child xschem.
- `T1` the key table's row and the action table's row.

What each row was seen to do on the code before, and the changes that turn each red:
`doc/claude/left_1915_batch/receipts/R15-B7a-fix.md`.

## Related

- 2121, 2340: the keyboard stays where it was when a window comes up (`ase::ui::kbd_back`).
- 2272: a form stays above the window it belongs to.
