# 2410 — in the Cadence key file, Ctrl-Alt-Shift-N takes the no-connect symbol in hand

**STAMP:** `v1 claim=fixed tree=8517d37d6 stamped=2026-12-29 fix=taken open=2`

## What a designer asked for

A key that places the no-connect symbol of the devices library, so that an output left open
on purpose can be marked without a walk through the Create Instance form: Ctrl-Alt-Shift-N,
beside the three keys the Cadence key file (`src/cadence_style_rc`) already has on that
letter.

## What the chord did before

The key file had lines for Ctrl-N (a new blank window), Ctrl-Alt-N (place the cell selected
in the Library Manager) and Ctrl-Shift-N (open the selected instance's schematic read-only in
a new window), and none for Ctrl-Alt-Shift-N. A Tk sequence also matches a key that carries
more modifiers than it names, so the chord ran the Ctrl-Shift-N line: with nothing selected
the CIW said `select one instance, or a lib/cell text note, to open its schematic
(read-only)`. Measured with real keys on a private display, on the code before.

## What it does now

Ctrl-Alt-Shift-N takes the no-connect symbol (`devices/noconn`) in hand: the preview follows
the pointer, a press puts it down where the pointer is, Esc gives it up. One press of the key
is one symbol, as for Ctrl-Alt-N; press the key again for the next one. `u` takes a
no-connect that was put down off the sheet again.

What it is for: an output left open on purpose gets a no-connect, and a bussed no-connect as
wide as the bus covers a bus.

- Ctrl-N, Ctrl-Alt-N and Ctrl-Shift-N run what they ran.
- On a read-only sheet the chord is refused with the box the other placing keys raise there:
  `View is Read Only.` and, under it, `Use Edit > Make Editable to enable editing.` Nothing is
  in hand and the sheet is as it was.
- In a symbol view it is refused with the box the key `i` raises there (`This is a symbol
  view — it holds only pins and artwork.`).
- It works in every window and tab the key file's keys reach: a second window, a second tab,
  a tab made a window of its own. The symbol goes in hand in the window the pointer is in.
- With something already in hand (a symbol of the Create Instance form, a paste) that is
  given up first, as for every placing command; with the Create Instance form up and armed,
  the form's symbol is in hand again after the no-connect is put down.
- The session log gets no line for the key and one line for the put-down (`xschem instance
  devices/noconn ...`); a log given again ends as the session ended.
- A session whose libraries hold no `devices/noconn` gets one line in the CIW, `no no-connect
  symbol: the libraries of this session hold no devices/noconn`, and nothing in hand.
- **Pressed in the middle of a move or a copy, the key ends it first, as Escape does**: the
  block is back in its place, no undo step is left, the sheet is not marked, the CIW says
  `Insert symbol: move given up, as Escape does`, and the no-connect is in hand. This is the
  engine's: `xschem place_symbol` gives a move or a copy under way up before it takes the
  symbol in hand, so Ctrl-Alt-N with a cell chosen in the Library Manager, the Create
  Instance form's arming and a script do the same (rows M1 to M6). Before, each of these
  doors left the block where the pointer was, with no undo step and the sheet not marked (a
  second reader found it by this key; the fault was older than the key).
- **Ctrl-Alt-N asks first too** (the neighbour key, `place_libmgr_selection`): in a symbol
  view and on a read-only sheet it shows the notices of the key `i` (rows K11, K12). Before,
  a read-only sheet with a cell chosen ended in Tk's own error dialog (`Error: xschem
  place_symbol: schematic is read-only...`), and a symbol view raised no notice.

Where it is: the line `bind .drw <Control-Alt-Shift-Key-N> {cadence::place_noconn; break}` in
`src/cadence_style_rc`, with its comment; the procs `cadence::place_noconn` and
`cadence::noconn_symbol` in `utils/cadence_nav.tcl`. To move the key, edit the chord on that
line, as for its neighbours. The key is listed in `doc/claude/specs/cadence_bindkey_plan.md`
(section 12) and has a tip-of-the-day question.

## Limits

- **Caps Lock.** With Caps Lock on, Shift types the small letter. The chord then runs the
  Ctrl-Alt-N line, as it did before this change, and Ctrl-Alt-N itself reaches no line of the
  key file. This is how the keys on this letter were before; the new line does not change it.
- **The keyboard must be in the sheet.** While a form holds the keyboard (the Create Instance
  form right after the key `i`), a key typed goes to the form's field, this chord like every
  other key of the sheet.
- **Not in the Command Palette, not in a menu, not in `keybindings.csv`.** Like its three
  neighbours the key is a line of the key file and is moved by editing that line.
- **The stock keys have no such key.** Without the Cadence key file the chord does nothing.
- **A pin taken in hand in a symbol view has no row.** The Add Pin form's arming there
  (`xschem add_symbol_pin -place`) gives a move or a copy up first by the same line as in a
  schematic; with that line taken out the suite stays green. It holds by hand (the closing
  read's measure: a line in a move, then the form's arming: `Add Pin: move given up, as Escape
  does`, and after Escape the drawing as it was).
- **The sentence names what is taken in hand**: `Pin` at the keys of a pin, `Net label` at
  the key of a net label and at `xschem net_label 0` and `1`, `Add Pin` and `Add Wire Label`
  at the two forms, `Add graph`, `Insert symbol`. The older sentences of the same doors (a
  wire, a shape, a placement or a paste given up) say `Net label` at a pin's key as before.

## Ruled (R455 and R458 of the batch's rulings)

- **A read-only sheet and a symbol view** get the notices of the key `i`, asked before the
  placing starts; Ctrl-Alt-N now asks the same way (above).
- **No row in the action table**: the key is a plain line of the Cadence key file, as its
  neighbours are.
- **The hand.** On a US keyboard N is the right hand's key; the three modifiers are the left
  hand's. The chord is the one the designer named.

## Open

1. **Caps Lock.** The line names Shift and the capital letter, as the Ctrl-Shift-N line does:
   with Caps Lock on the four chords on the letter move as they did before. Curing one of
   four would be worse than none (ruling R454); the four keys are one question.
2. **Add image and the `place_text` verb in the middle of a move: not measured.** Both open a
   dialog of their own before anything is in hand (a file chooser, the text's form), and the
   probe below did not drive them. The key of a text is gated by `placed_alone()` since
   issue 2006 (rows E, F and D of `tests/headless/test_text_placed_alone_2006.tcl`); the
   probe did not press it. A pin taken in hand in a symbol view has the schematic pin's line
   and no row of its own.

## The other doors of a thing taken in hand (ruling R516)

Measured with real keys and a real pointer on a private display, the Cadence key file read,
on the code before this issue and on this tree before the pass: a resistor with a wire on
each pin, both selected, `m` (then `c` in a second leg), the pointer moved, the door, Escape,
then `u`. "Lost" means: after the door and Escape the block is not back where it was, `u`
does not bring it back, the sheet is not marked changed, and the terminal holds one line
`re-armed while a prior gesture`.

| door | a move under way, before | now |
|---|---|---|
| `xschem place_symbol <file>`, the menu's Insert symbol, the Insert key | lost | the move is given up first (rows M1 to M6, M9) |
| the key of an input pin, the key of a net label, `xschem net_label` | lost | given up first (row M10) |
| the Add Wire Label form (key, a name typed) | lost | given up first (row M10) |
| the Add Pin form (key, a name typed) | lost | given up first (row M10) |
| `xschem add_graph` | lost | given up first (row M11) |
| paste, a clipboard file merged (`xschem merge`) | nothing lost: the gate of issue 2286 | nothing built |
| `xschem wire`, `xschem line`, `xschem rect` | nothing lost: the gate of issue 2259 | nothing built |

The chord of an output pin took nothing in hand in the probe's session (the move stayed and
Escape put it back); it runs the net label's arm, which is gated. For a copy under way no
door lost anything, before or now (a copy changes nothing on the sheet until it is put
down); the copy is given up with the same sentence. The call is `leave_move_copy_for()`,
after each door's older gates: in `place_net_label()` (actions.c), and in scheduler.c at the
Add Pin form's arming (its twin in a symbol view too), the Add Wire Label form's arming and
Add graph.

## How the rows were seen red

`tests/headless/test_noconn_key_2410.tcl`, run against the code before through that tree's
own launcher: rows T1, H1 to H4, B1, K4 to K10 and W1 to W3 red (the chord ran the
Ctrl-Shift-N line; there was no proc and no line); rows T2, H5, K0 and K1 to K3 are controls
and were green there. Each control was seen red by a change of the key file made for the
purpose and taken out again: the new line bound on each of the three older sequences (T2, K1,
K2, K3), a row for the letter with Ctrl and Alt in the stock table (H5), the key file read
before the row that types the chord without it (K0).

The repair pass (after the second reader). Seen red on the build before its cures, on a
private display: M1 to M3 (after the door and Escape the block stayed where the pointer was
and `u` did not bring it back), M5 (a copy: no sentence), M6 (the terminal held `re-armed
while a prior gesture`), K11 (Tk's error dialog) and K12 (no notice). M4 was seen red, with
M1 to M3, M5 and M6, by taking the engine's line out of `xschem place_symbol` for the
purpose (the block not back after the form's arming and Escape). M7 and M8 are kept
behaviour (a wire under way, a symbol in hand) and were green before and after. Row H4 asks
the real lookup in a session whose libraries hold no devices. The suite's poll answers Tk's
own error dialog as well as a message box, so a refusal that is taken out is a row's red and
not a stall: with the read-only and the symbol-view refusal of `cadence::place_noconn`
taken out for the purpose, rows H3, K8 and K9 were red and the suite ended by itself.

The last pass (the other doors). Seen red on the build before its cures, on a private
display: M10 (at each of its four doors no sentence, and the block not back after Escape nor
after `u`) and M6 (one `re-armed` line for each of the four doors and for the graph). M11
was written after that run: its door was seen to lose the block by the probe on the code
before, and by M6's count. M9 (the Insert key) was green on that build, which held the line
in `start_place_symbol()` already; it was red, with M1 to M6, on a build with that line and
the verb's line both taken out for the purpose, and green on a build with only the verb's
line out (M1 to M6 red there). Row D2357-W3 of
`tests/headless/test_a_waiting_move_takes_the_wires_of_its_pick_2357.tcl` states what a move
that only waits does when a symbol is taken in hand: the wait is given up; it was red on the
build with the verb's line out.

The closing read measured the same three doors by its own rows (the Add Pin form's arming,
`xschem net_label 1`, the Add Wire Label form's arming) and found the same loss; after it the
rows compare every wire too (a move reroutes the wires of its block), `xschem net_label 1` by
a script is a door of M10 (after Escape and `u` no label nobody placed), and M12 holds the two
forms that issue `-place` at every key: two letters typed in mid-move, the sentence once; two
letters typed with no move under way, no sentence.
