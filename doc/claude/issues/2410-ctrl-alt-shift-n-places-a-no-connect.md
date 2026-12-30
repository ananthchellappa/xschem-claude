# 2410 — in the Cadence key file, Ctrl-Alt-Shift-N takes the no-connect symbol in hand

**STAMP:** `v1 claim=fixed tree=ec6c1f333 stamped=2026-12-29 fix=taken open=4`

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

## Open

1. **Caps Lock.** The line names Shift and the capital letter, as the Ctrl-Shift-N line does.
   The other way is the rule of the Shift-X and Alt-Shift-D lines (the letter as typed
   decides: a second line `<Control-Alt-Key-N>`), under which Caps Lock with Ctrl-Alt-N would
   place a no-connect. Built: the first, because it leaves every key on the letter as it was.
2. **A read-only sheet.** Built: the box of the key `i` and of Insert symbol. The other way:
   the engine's own refusal of `xschem place_symbol`, which is what Ctrl-Alt-N comes to
   there with a cell selected in the Library Manager (measured): the line `read-only:
   place_symbol ignored` in the CIW and Tk's own error dialog, `Error: xschem place_symbol:
   schematic is read-only...`. That dialog is older than this issue and is not changed by it.
3. **A row in the action table.** A row of `src/actions.csv` would list the command in the
   Command Palette for every key set. Not built: the wish was a key of the Cadence key file.
4. **The hand.** On a US keyboard N is the right hand's key; the three modifiers are the left
   hand's. The chord is the one the designer named.

## How the rows were seen red

`tests/headless/test_noconn_key_2410.tcl`, run against the code before through that tree's
own launcher: rows T1, H1 to H4, B1, K4 to K10 and W1 to W3 red (the chord ran the
Ctrl-Shift-N line; there was no proc and no line); rows T2, H5, K0 and K1 to K3 are controls
and were green there. Each control was seen red by a change of the key file made for the
purpose and taken out again: the new line bound on each of the three older sequences (T2, K1,
K2, K3), a row for the letter with Ctrl and Alt in the stock table (H5), the key file read
before the row that types the chord without it (K0).
