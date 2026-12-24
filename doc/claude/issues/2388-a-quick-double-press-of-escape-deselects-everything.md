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
- A KEY HELD DOWN is no double press, however long it is held. The test: the second press
  counts only where a release of Escape was seen in the same window after the first press
  AND the second press is more than 5 ms later than that release. A hand that lifts the key
  and presses it again leaves tens of milliseconds between the two; the server's repeat is a
  release and a press at one time. A server that repeats the press with no release between
  fails the first half of the test.
- The times are the X server's own times of the key events (the canvas's bindings hand them
  to the engine), not xschem's clock at the moment it gets to the key: two presses read the
  same on a busy machine as on an idle one.
- A press that was the second of a double press ends its pair. A third quick press is a
  first press again and does nothing more; four quick presses are two pairs.
- A press in another window between the two: no double press. Each window's selection stays.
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
`escape_deselects` in `src/xschem.tcl`; the Escape lines of `src/keys.help`; `doc/claude/FAQ.md`
Q115; a tip-of-the-day question (topic `Escape and the selection`).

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
- **One figure for every window.** The setting is not kept per window or per tab.
- **The 5 ms of the repeat test.** A server that stamped a repeat's release and its press
  more than 5 ms apart would be read as a double press while the key is held. Not seen: on
  the private Xvfb every one of 126 repeats measured carried one time for both. The designer's
  own X server was not measured (Open 2).
- **A selected pin and a move.** The start of a move (`m`) lets a selected pin go and writes
  no line for it; Escape gives the move up and the pin stays let go, while the log given
  again still has the pin selected. Older, the same with the setting 0; not touched here.
- **A time of 0** is "no time": a press the server stamps with exactly 0 (once in 49.7 days
  of the server's clock) is a first press.

## Open

1. **The figure and the name.** 400 ms in the Cadence key file and the name
   `double_escape_deselects_ms` are proposals; another figure is one line of the
   key file, another name is a rename in four files.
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
  `u`), a third and a fourth press.
- `Q2388-U*` something under way at the second press, each compared with the same presses at
  the setting 0: a move, a copy, a wire begun, a symbol in hand, a button held, a busy window,
  the wire command that rests.
- `Q2388-B1`, `Q2388-W*` (a display): what the bindings hand on; two windows; two tabs.
- `Q2388-K*` (a display with XTEST): real keys 150 ms apart, further apart, held for 1.5 s,
  the setting 0, a move and a copy begun between two real presses. Each row prints the times
  the drawing area was handed.
- `Q2388-L*`, `Q2388-C1` (the session log): the one line and its replay in this xschem and in
  a fresh one with no display; no line where nothing is let go; the stock session's lines.
- `Q2388-D1` the setting as shipped and in the Cadence key file.

## Related

Issues 0245 (the Escape terminal), 2251 and 2278 (the line of an Escape that lets the
selection go), 2285 (what is shown selected after Escape is live), 2193 (Escape of a thing
whose start is a line), 1720 (a key acts on the window it is typed in).
