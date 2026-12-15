# 2306 — Waveform Viewer: Ctrl-w asks once before it closes a tab that holds work a plot does not make again

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=3`

Item D, part 1, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. The card
`look-ctrl-w-over-the-waveforms-plot-closes-its-tab-unasked` (the look into a close during
work, handed back 14 December 2026, thing 1): the user answered OK on the page's card on
14 December; the words built are the card's chosen option. This file is the question at
Ctrl-w. The same question at Ctrl-q (the whole Waveforms window) is the second part of
the item and is not built here. Receipt: `doc/claude/left_1915_batch/receipts/R15-D-fix.md`.
Suite: `tests/headless/test_wave_close_tab_asks_2306.tcl`.

## What a designer did and saw

The Waveforms window has two tabs; the second holds waveforms added by hand. Ctrl-w,
typed in the Waveforms window or typed on the sheet while the pointer rests over the plot,
closed the tab in front with no question. The tab's strips, waveforms, markers and undo
list went with it; `u` brought nothing back. Only Session > `Load State` of a state saved
before the close brings such a tab back.

Measured on the code before this issue, in the user's form (the bandgap bench of the test
library started with its `run.sh`, a copy of the user's settings, the Tip of the day on,
Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`, Simulation > `Netlist
and Run`), on a private display with openbox at 1920x1080, with real keys: after the run
the keyboard is on the sheet; the pointer taken onto the plot, nothing clicked; Ctrl-n
makes a second tab; a waveform is added to it; Ctrl-w: the tab is gone, no box, and `u`
says `wviewer: nothing to undo`.

## What it does now

Ctrl-w in the Waveforms window asks ONE question before it closes the tab in front, and
only when that tab holds one of three things that a plot at a run's end does not make
again:

- a waveform that is not ASE-L's own (added with Graph > `Add Trace...`, from the Signal
  Browser, by a Direct Plot, from the Calculator, pasted, or kept in a saved state as a
  waveform plotted by hand);
- an expression that is not ASE-L's own;
- a marker, on whose-ever waveform it stands.

The box is titled `Close Tab?` and says, for a tab `Tab 2` with one such waveform:

    Close tab 'Tab 2'?

    It holds 1 waveform that a plot at a run's end does not make again. A closed tab cannot be brought back (u does not undo a close).

It counts what it names (`2 waveforms, 1 expression and 3 markers`). Its buttons are
`Close tab` and `Cancel`. `Cancel` holds the keyboard when the box comes up and is drawn
as the default button: the box answers a key, and the key typed next by habit (Return,
the space bar) must not be the one that loses the tab. Return answers what the button
with the keyboard says; Escape and the box's corner answer `Cancel`.

- `Cancel`: nothing changes. The tab, its strips, its undo list are as they were; nothing
  is written to the Command window or to the session log.
- `Close tab`: that tab is closed, as the key closed it before: the Command window says
  `wviewer: closed tab 'Tab 2' (1 left)` and the session log gets the one line a close
  always wrote (`wviewer::close_tab <id> <session>`).

After the answer the keyboard is back in the widget that held it when the box came up
(the sheet, the plot, the Waveforms window, the ASE-L session window), when the box holds
the keyboard at that moment.

The question is asked at the door both roads of the key come through
(`wviewer::close_tab_at`): the key typed in the Waveforms window, and the key typed in a
schematic window or on the ASE-L session window while the pointer rests in the Waveforms
window (`wviewer::key_door`, the engine's `viewer_takes_foreign_key()`). Which window
owns such a key is not changed.

As before, with no question:

- a tab that holds nothing, or only what ASE-L's plot made (an expression among its
  outputs too);
- a zoom, a pan, an empty strip, the cursors, a typed axis range, the undo list alone;
- one tab: the key closes nothing and says `wviewer: only one tab - nothing to close`.

The box is one per Waveforms window. It is tied to that window, comes up over it (centred,
a third of the way down, whole on the screen) and above every other window, and is not
modal: the plot and every other window take clicks and keys while it is up. What then
happens under it:

- a second Ctrl-w: still one box, in the words of that moment;
- the tab changed (driven: an expression added to it), then `Close tab`: nothing is
  closed on words that are no longer true; the box asks again and names what the tab
  holds now;
- the tab closed by another road meanwhile, then `Close tab`: no other tab is closed, and
  the Command window says `wviewer: tab 'Tab 5' is not there any more: nothing was closed`;
- another tab brought to the front, then `Close tab`: the tab the box names is closed;
- the tab changed and every other tab closed meanwhile, then `Close tab`: one tab is left,
  nothing is closed, and the Command window says `wviewer: only one tab - nothing to
  close`, as the key says it;
- a run that ends and plots: the box stays up and in view;
- the Waveforms window closed: the box goes with it.

Measured on this code in the user's form (as above, real keys and real clicks, 1920x1080
and 1366x768): after the run, with the pointer taken onto the plot and nothing clicked,
Ctrl-n, a waveform added, Ctrl-w: the box, whole on the screen, both buttons in view, the
window manager's active window `Close Tab?`, the keyboard on `Cancel`; Return: the box is
gone, two tabs, the keyboard where the run had left it (the sheet; in two of the three
runs at 1366x768 the Waveforms window itself); the next Ctrl-g switches the viewer's
grid; Ctrl-w and a click on `Close tab`: one tab, `wviewer::close_tab 2 ...` in the
Command window; `u`: `wviewer: nothing to undo`, one tab.

## Limits

- ONLY THE KEY ASKS. File > `Close Tab` of the Waveforms window, `wviewer::close_tab`
  typed, from a script or from a session log given again, Ctrl-q, the window's close
  button and the close of the ASE-L session close as before, with no question (Open 1;
  Ctrl-q is the second part of this item).
- The three things and no more. A tab whose only work is a zoom, a pan, the place or the
  number of its strips, a typed axis range, the cursors A and B, a selection or the undo
  list closes with no question.
- "Not ASE-L's own" is read from the marks the viewer keeps (issue 1765): a waveform
  ASE-L's plot made carries the mark, also in a state saved since; every waveform of an
  automatic strip of an older state counts as ASE-L's. A tab restored by `Load State`
  therefore asks when the state holds waveforms plotted by hand: the test library's
  `ngspice_state1` has two on its first tab, and Ctrl-w on that tab (with a second tab
  open) asks, right after `Load State` and after a run (Open 2).
- An expression that ASE-L's own plot made (an output that is an expression) does not
  ask: a plot makes it again (Open 3).
- The box is not modal and is raised once, when it comes up. A window a hand brings over
  it afterwards covers it (it stays above its own Waveforms window).
- `Close tab` goes by the tab's id and by what the box said (the name and the three
  counts). A state loaded while the box is up replaces the tabs: the answer then closes a
  tab only when one of that id has that name and those counts; else it asks again or says
  the tab is gone.
- Where no window can ask (no display) the door closes nothing and says one sentence that
  names `wviewer::close_tab`. No Waveforms window exists there, so no key reaches it.
- Whether a key typed on the sheet belongs to the sheet while the pointer rests over the
  Waveforms window is the user's open question (the ledger's entry
  `viewer_keys_focus_elsewhere`); it is not answered and not touched here.
- Not driven: the user's own screen (a Windows X server), another window manager, two
  Waveforms windows with a box each, the editor with separate windows in place of tabs.

## Open

None of the three is answered by the user. Each is built on the driver's recommendation,
under the user's standing delegation, open for the user on the decisions page.

1. File > `Close Tab` closes the same tab, with the same loss, and asks nothing. Built
   narrow, as the card words it ("Ctrl-w asks one question"). The other option: the menu
   entry asks the same question (the typed and the replayed `wviewer::close_tab` staying
   unasked).
2. A tab restored by `Load State` asks when its saved waveforms are not ASE-L's own
   (Limits). The other option: a tab that is unchanged since the state was loaded does not
   ask, since `Load State` brings it back.
3. An expression ASE-L's own plot made does not ask. The other option: every expression
   asks, whoever made it.

## How it is checked

`tests/headless/test_wave_close_tab_asks_2306.tcl`, registered in both lists, on three
arms (`--nogui`, the display, `--logdir`). Rows D2306-A: the rule, the words, the door with
no window. D2306-K: the card's road with the keyboard on the sheet, in the Waveforms
window, on that window itself and on the ASE-L session window; the engine's road; Return,
Escape, the space bar, the corner; one key further on (`u`, Shift-U, Ctrl-g); `Close tab`
and `u` after it. D2306-R: the same with real keys, and which window is the active one
after the box. D2306-N: an expression, a marker; what does not ask; one tab; the box
while it waits; its place, its buttons in view, dragged short; File > `Close Tab`.
D2306-L: the session log's lines. The tip-of-the-day question
`wv-ctrl-w-asks-before-a-tab-with-hand-work-goes`.
