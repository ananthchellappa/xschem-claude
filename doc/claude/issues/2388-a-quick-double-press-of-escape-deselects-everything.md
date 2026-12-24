# 2388 — A quick double press of Escape deselects everything

**STAMP:** `v1 claim=fixed tree=5b01cb08e stamped=2026-12-23 fix=taken open=3`

A designer asked for a key that lets the whole selection go: Escape pressed twice quickly.
There was no key for it: `xschem unselect_all` is a command with no key of its own, and with
`escape_deselects` off (as shipped) Escape gives up what is under way and keeps the selection,
however often it is pressed. Now one setting, `double_escape_deselects_ms`, makes a quick
second press of Escape do it. It is 0 as shipped (nothing changes) and 400 in the Cadence key
file. Suite: `tests/headless/test_double_esc_deselects_2388.tcl` (registered, both lists).

## What a designer did and saw

Measured before the change with real keys on a private display, with the stock keys and with
the Cadence settings, two devices and a pin selected: Escape once, Escape twice 150 ms apart
and Escape held down for 1.5 s all left the selection as it was and wrote no line to the
session log. With a move (`m`), a wire (`w`) or a symbol in hand, Escape gave that up and
the selection was what it was (the symbol in hand goes, as always). To deselect, the designer
clicked on an empty place of the sheet or typed `xschem unselect_all` in the Command window.

The X server repeats a key that is held: the first repeat came 662 to 664 ms after the press
and then one every 40 ms, each as a release and a press that carry ONE time. Two presses by
a hand's rhythm (50 ms down, 100 ms up) came as press 0, release 50, press 151.

## What it does now

The setting `double_escape_deselects_ms` (a Tcl variable, beside `escape_deselects` in
`src/xschem.tcl`) is the time in milliseconds within which a second press of Escape counts as
a double press. 0 is off. `src/cadence_style_rc` sets `set double_escape_deselects_ms 400`,
with a comment that says what it does, how to change the figure and how to turn it off.

With the setting above 0:

- The FIRST press of Escape is Escape as it always was.
- A SECOND press that comes within the setting's time after the press before it, in the same
  window (the same tab), with nothing under way at that moment, does what Escape does and
  then what `xschem unselect_all` does: the selected objects and the selected pins are let
  go. The session log gains the line `xschem unselect_all`, once, when something was selected
  before and nothing is after; given again (Tools > `Replay action log...`, with a display
  or with none) the line lets the same things go.
- SOMETHING UNDER WAY at the second press makes it a plain Escape and no more: a move or a
  copy, a symbol, a text, a pin or a paste in hand, a wire, a line or a shape begun, a
  selection rectangle, a tool or a click mode that waits for its click, a descend that waits
  for its instance, the wire or line command that rests for the next click (the stock keys
  with `persistent_command`), a mouse button held, a window marked busy (a command of it
  being carried out, a box or a form that waits with the mark on the window, as the property
  forms wait). The press after it is asked the same way:
  Escape, `m`, Escape, Escape (all quick) gives the move up at the second Escape and lets the
  selection go at the third.
- A DOUBLE PRESS IS TWO TAPS, and a key the server repeated is no tap.
  - A KEY HELD DOWN is no double press, however long it is held. A press is read as a
    REPEAT of a held key where it comes within 5 ms of the last release of Escape handed to
    any window (the server's repeat is a release and a press at one time; a hand that lifts
    the key and presses it again leaves tens of milliseconds between the two), or where, in
    the window of the press before it, no release was seen since that press (a server that
    repeats the press alone). A release is noted with its time in whatever window it is
    handed, a press noted there or not: the repeats of a held key follow the pointer into
    another window or tab, and reach a sheet whose form took the hand's press.
  - A repeat is never "the press before", and once a repeat is read the press before it is
    no tap either. So A KEY HELD, LET GO AND PRESSED AGAIN is no double press: the press
    after a hold that the server repeated is a first press, however long the setting, on
    the sheet where the hold began and on the one the pointer was carried to.
  - A hold that the server did not repeat (shorter than its repeat delay) and a press
    within the setting are two taps, the first a slow one: press, 300 ms down, release,
    press 50 ms later is a double press with the setting 400.
  - A double press that did not count is pressed again.
- The times are the X server's own times of the key events (the canvas's bindings hand them
  to the engine), not xschem's clock at the moment it gets to the key: two presses read the
  same on a busy machine as on an idle one.
- A press that was the second of a double press ends its pair. A third quick press is a
  first press again and does nothing more; four quick presses are two pairs.
- A press in another window between the two: no double press, and each window's selection
  stays, where the key acts on that window; issue 1720 decides which (a key acts on the
  window it is typed in unless the real pointer rests in the drawing area of the window that
  is current: then it acts on that one, and two such presses are a double press there).
- With `escape_deselects` on, the first press already lets the selection go (and writes its
  line, as before); the second finds nothing selected and writes nothing.

Tried as the designer starts it (`sky130A/cadence_style_rc`, the bandgap bench, real keys on
a private display, three devices selected, the keyboard in the sheet): Escape once: three
selected, the Delete key then deletes three. Twice 150 ms apart: none selected, the line
`xschem unselect_all`, the Delete key deletes nothing and the sheet is not modified. Twice
700 ms apart: three selected. Held for 1.5 s (21 repeats): three selected. Escape, `m`,
Escape within 222 ms: three selected and no move under way. `w`, then Escape twice: the first
ends the wire command, the second lets the selection go. Three quick presses: none selected,
ONE line.

Where a designer finds it: the comment in `src/cadence_style_rc`; the note beside
`escape_deselects` in `src/xschem.tcl`; the Escape lines of `src/keys.help` and of the
manual's key list (`doc/xschem_man/commands.html`); `doc/claude/FAQ.md` Q115; a tip-of-the-day question (topic `Escape and the selection`).

## Limits

- **Where the double press does not apply.** Only a schematic window's drawing area has it,
  and only for an Escape that reaches the engine's own Escape with the server's time:
  - the Waveforms window: its own Escape (it gives up its own drag and hands the key on
    without a time), and it has no selection of this kind;
  - the ASE-L windows, the Library Manager, the Command window, every form and box: a key
    typed there is theirs and never reaches the drawing area;
  - while a placement form is open (Add Pin, Add Wire Label, Create Instance) the form takes
    the drawing area's Escape and hands it on by `xschem escape`, which carries no time: such
    a press is never part of a double press, also not as the first of two;
  - a pick mode that takes the drawing area's Escape for itself (the Calculator's and the
    Results Display Window's pick, ASE-L's Direct Plot);
  - a binding of Escape on the drawing area in a user's own rc file: Tk runs that one and the
    engine never sees the key;
  - `xschem escape`, `xschem abort_operation`, the `u` key and a script's `xschem callback`
    without the time as its last word: unchanged, never a double press.
- **What lies between the two presses is not asked**, only what is under way at the second:
  an object selected between them is let go with the rest.
- **A thing in hand has no selection beside it.** Taking a symbol or a pasted copy in hand
  lets the selection go by itself (older), so the second press finds nothing to keep or to
  let go there; row `Q2388-U5` shows that it does what Escape did and no more. What a hand
  can have under way WITH a selection beside it is a move or a copy of the selection, a wire
  begun, a held button, a busy window and the wire command that rests: rows `U1`, `U2`, `U4`,
  `U6`, `U7`.
- **Escape with a modifier is Escape.** With Shift, Ctrl, Alt or NumLock held Escape does
  what Escape does (as before), and such a press counts in a pair.
- **A key that `replace_key` turns into Escape** (the manual's `set replace_key(Control-d)
  Escape`) reaches the engine with no time: it is never part of a double press.
- **No row in the binding table.** Escape has no row there and no action does what Escape
  does, so no other key can be given the double press. A chord of Escape that a user gives a
  row is carried out in place of Escape, and then there is neither Escape nor a double press.
- **"The same window" is the window's address.** A window closed and another opened between
  two presses within the time can get the same address, and the two presses then count as
  one window's. No hand does that within the setting.
- **The setting is a whole number of milliseconds.** It is read as a decimal whole number and
  nothing is said of another spelling: `1e3` is 1 ms, `0x190`, a word or an empty value are
  off, `400.7` and `400ms` are 400.
- **One figure for every window.** The setting is not kept per window or per tab.
- **The 5 ms of the repeat test.** A server that stamped a repeat's release and its press
  more than 5 ms apart would be read as a double press while the key is held. Not seen: on
  the private Xvfb every one of 126 repeats measured carried one time for both. The designer's
  own X server was not measured (Open 2).
- **A selected pin and a move.** The start of a move (`m`) lets a selected pin go and writes
  no line for it; Escape gives the move up and the pin stays let go, while the log given
  again still has the pin selected. Older, the same with the setting 0; not touched here.
- **A time of 0** is "no time": a press the server stamps with exactly 0 (once in 49.7 days
  of the server's clock) is no press of a pair, and it ends the pair before it, as a key
  with no time does.
- **One repeat from a server that repeats with presses alone.** Where the first press a
  window sees is ONE such repeat (the hand's press went elsewhere: to a form that closed on
  it, to another window or tab), and the key is let go and tapped within the setting, the
  two read as two taps there and the selection is let go. With a second repeat, or with a
  server that repeats as a release and a press, it is kept.
- **A press whose release never came** (it went to a form or a box): the next press on that
  sheet reads as a repeat, so the next double press there does not count and a third press
  lets the selection go.
- **The setting is asked at the second press.** The first press is noted whatever the
  setting says at that moment.
- **A setting longer than the server's repeat delay.** A key held longer than that delay,
  let go and tapped within the setting keeps the selection on a server that repeats the
  held key (a key the server repeated is no tap) and lets it go on a server that does not
  repeat keys (there the hold is a slow tap and the tap after it the second). Where the
  setting is shorter than the server's repeat delay no hand meets it.

## Open

1. **The figure and the name.** 400 ms in the Cadence key file and the name
   `double_escape_deselects_ms` are proposals; another figure is one line of the
   key file, another name is a rename in every file that carries it.
2. **A look on the designer's own X server.** Hold Escape for two seconds with something
   selected (it must stay selected), then press it twice quickly (it must be let go). The rows
   with real keys ran on a private Xvfb; the repeat of the Windows X server was not measured.
3. **An Escape that a placement form takes** (Add Pin, Add Wire Label, Create Instance open)
   is never part of a double press. Should the second of two quick presses deselect there too,
   once the form has given up what it had in hand?

## Rows

`tests/headless/test_double_esc_deselects_2388.tcl`:

- `Q2388-T*` the rule with the times given, on every arm: within the time, further apart and
  at the setting's edge, the setting 0 and unset, a key held down (three shapes of a repeat),
  a key with no time, the time's wrap, `escape_deselects` on, one key further on (Delete,
  `u`), a third and a fourth press; a key held, let go and pressed again (on a server that
  repeats, on one that does not, on one that repeats with presses alone), a short hold and a
  quick press, a repeat delay shorter than the setting (a short hold with one repeat and a
  quick press: kept), the repeats of a held key as the first presses the sheet sees (as a
  release and a press, as presses alone), one repeat first seen as a release and a press at
  one instant.
- `Q2388-U*` something under way at the second press, each compared with the same presses at
  the setting 0: a move, a copy, a wire begun, a button held, a busy window, the wire command
  that rests. `U5` is of another kind (a symbol in hand; Limits).
- `Q2388-B1`, `Q2388-W*` (a display): what the bindings hand on; two windows; two tabs. The
  rows of two windows put the real pointer first (or make the window current where no real
  pointer can be moved) and check which window each press acted on. `W4`, `W5`: a held
  key's repeats carried into the second window (several, and one alone) and into the second
  tab (as a release and a press, as presses alone), the let-go and a press there: kept.
- `Q2388-K*` (a display with XTEST): real keys 150 ms apart, further apart, held for 1.5 s,
  the setting 0, a move and a copy begun between two real presses, a key held for a second,
  let go and pressed again, a hold with a setting longer than the server's repeat delay, a
  hold and a press after it with a setting longer than the hold, a key held in the main
  window while the real pointer is carried into a second window, let go and pressed there. Each
  row prints the times the drawing area was handed in the run it speaks of; the rows of a
  move and a copy try again where the second Escape came later than the setting, and skip
  with the times where it never came in time. A row whose key did not reach the drawing area
  prints one `skip:` line that says so.
- `Q2388-L*`, `Q2388-C1` (the session log): the one line and its replay in this xschem and in
  a fresh one with no display; no line where nothing is let go; the stock session's lines.
- `Q2388-D1` the setting as shipped and in the Cadence key file. `Q2388-D2` Escape's lines of
  `src/keys.help` and of the manual's copy (`doc/xschem_man/commands.html`): the same in both,
  each that speaks of unselecting names the setting that decides it.

## Related

Issues 0245 (the Escape terminal), 2251 and 2278 (the line of an Escape that lets the
selection go), 2285 (what is shown selected after Escape is live), 2193 (Escape of a thing
whose start is a line), 1720 (a key acts on the window it is typed in).
