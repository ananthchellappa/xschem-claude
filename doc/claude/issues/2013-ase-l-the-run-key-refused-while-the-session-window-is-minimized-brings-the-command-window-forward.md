# 2013 — ASE-L: the run key refused while the session window is minimized brings the Command window in front of the sheet

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=6`

Item R of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`run-key-refused-with-the-session-window-minimized-shows-nothing`, option `ciw`; first written
down in issue 1984, section 5 and Open 2). Receipt:
`doc/claude/left_1915_batch/receipts/R9-R-fix.md`. Suite:
`tests/headless/test_ase_run_key_minimized_ciw_2013.tcl`.

## What a designer did and saw

The ASE-L session window minimized, the pointer on the schematic, the run key
(Ctrl+Alt+Shift+R, or Tools > `Netlist and Run (ASE-L)` of the schematic window), and the run
is refused (the run directory cannot be written, the simulator cannot be started, an output
asks for a name the netlist does not have, a block on the way holds unsaved edits, ...). The
refusal's sentence went up over the status bar of the session window, which is not on the
screen, and into the Command window, which lay under the sheet. Nothing on the screen answered
the key. Measured on the code before this issue (row W1 of the suite).

## What it does now

The Command window comes in front of the sheet, with the sentence at its end, the way it
already comes forward for this key while a run is under way. The keyboard stays on the sheet,
so the key pressed again (after the cure, say) is answered again. The session window stays
minimized, as it was left; when it is brought back the sentence stands over its status bar
(issue 1984, section 5: at the place and the size the window had).

Measured at the user's start line (`tb_bandgap`, Tools > `Launch ASE-L`, the session window
minimized, the run directory made read-only, the key typed on the sheet and typed again with
nothing clicked, five times over), at 1366x768 and at 1920x1080, off screen under openbox: at
each size all ten presses were answered, after each the keyboard was on the sheet and the
Command window above it, whole on the screen, and its last line read

> ase: the run directory …/.xschem/simulations cannot be written: make it writable, or set
> another in Setup > Run Directory…

The cure as written (the folder made writable) and the window brought back: `Status: Error` on
red with that sentence over the bar in two text lines, the window at the place and the size it
had.

- With the session window in view nothing changed: that window comes over the sheet with the
  sentence (issue 1948) and the Command window stays where it is.
- While a box holds the pointer and the keys (it asks something) nothing is brought forward.
  The two boxes that ask without holding them (`A campaign is running`, `A simulation is
  running`, at a close) stay above the Command window.
- With no display, and in a session started with no Command window, nothing is done.

**How the keyboard is kept.** The raise this key had during a run (`ase::run_ciw_raise`) asks
in the same moment whether the Command window is above and, when it is not yet, maps the
window a second time, which gives it the keyboard. Under a window manager that restacks a
moment later that happened in most presses, and the key pressed again was answered by
nothing. For this refusal the plain raise is now given a short wait first
(`ase::ui::ciw_raise_plain`), so the second map is not taken where a raise works; where the
second map is still needed (a Command window the user closed or minimized; a display that
ignores a raise) the keyboard is given back to the sheet afterwards (`ase::ui::kbd_back`).
Both are built, because the wait alone leaves a display that ignores a raise with the
keyboard on the Command window, and the way back alone leaves every press with a window
that goes and comes. `ase::run_ciw_raise` itself is unchanged, so the refusal during a run
is as it was.

## Limits

- Only the run key and the schematic window's menu entry for it. A refusal of another entry
  while the session window is minimized (an entry pressed from a script, a form of the session
  that is still on the screen) is said as before: over the status bar of the minimized window
  and in the Command window, which is not brought forward.
- A Command window that the user minimized, or closed with its corner, opens again by itself
  at such a refusal, in front; the keyboard is given back to the sheet.
- The user's own X server was not measured (nothing may be started there). The comment over
  `ase::run_ciw_raise` records that it ignores a plain raise: there the Command window is
  mapped a second time at every such refusal and the keyboard is given back afterwards. That
  way back is measured under openbox only (the Command window closed, and the plain raise
  stood in for as ignored); the same comment records that on WSLg's own server a keyboard
  given back was taken again. It needs a look on the user's screen.
- Where the raise does not show, the editor stands still for a quarter of a second at most
  before the second map.
- The way back of the keyboard looks for about a second and a half, gives the keyboard back
  at most three times, and only from the Command window: it ends when the keyboard is on
  another window of xschem and never takes it from another program. A click into the
  Command window in that moment can be undone.
- A Tip of the day that is still up holds neither the pointer nor the keys, and the Command
  window comes above it where the two overlap (at 1366x768 the Tip's lower 135 pixels stay
  in view; where its buttons are was not read).
- `ase: the editor is busy; Netlist and Run was not started. Press the key again.` (the key
  pressed while the editor is in the middle of something) is said in the Command window alone
  and brings nothing forward, whether the session window is minimized or not; as before.
- The refusal of the key during a run keeps the older raise, whose second map can still give
  the keyboard to the Command window.

## Open

1. Whether the other entries that can be refused while the session window is minimized
   should bring the Command window forward too (see Limits, first point).
2. Whether a Command window the user minimized or closed should stay as it was left (the
   refusal would then be said nowhere on the screen).
3. The look on the user's own screen: after a refused run key with the session window
   minimized, is the keyboard on the sheet (the key again is answered)?
4. The `editor is busy` sentence of the key shows nothing on the screen when the Command
   window is under the sheet.
5. Whether a Tip of the day that is still up should stay above the Command window (it would
   then cover the sentence).
6. The older raise of the key's refusal during a run (Limits, last point).
