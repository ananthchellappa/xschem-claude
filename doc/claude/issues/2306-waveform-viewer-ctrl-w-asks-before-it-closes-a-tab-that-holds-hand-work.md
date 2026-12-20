# 2306 — Waveform Viewer: Ctrl-w and Ctrl-q ask once before they close a tab, or the window, that holds work a plot does not make again

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=4`

Item D of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. The card
`look-ctrl-w-over-the-waveforms-plot-closes-its-tab-unasked` (the look into a close during
work, handed back 14 December 2026, thing 1): the user answered OK on the page's card on
14 December; the words built are the card's chosen option, for the tab's key and for the
window's key. What is built beside the card's words (File > `Close Tab`, File > `Close
Window` and the window's own corner asking as the keys do; the Open list) is built on the
driver's recommendation, under the user's standing delegation, open for the user on the
decisions page. Receipt: `doc/claude/left_1915_batch/receipts/R15-D-fix.md`. Suite:
`tests/headless/test_wave_close_tab_asks_2306.tcl`.

## What a designer did and saw

The Waveforms window has two tabs; the second holds waveforms added by hand. Ctrl-w,
typed in the Waveforms window or typed on the sheet while the pointer rests over the plot,
closed the tab in front with no question. The tab's strips, waveforms, markers and undo
list went with it; `u` brought nothing back. Ctrl-q at the same place, File > `Close
Window` and the Waveforms window's own close button closed the whole window with every
tab, with no question; the window a later run opens holds one tab with that run's plot.

Measured on the code before this issue, in the user's form (the bandgap bench of the test
library started with its `run.sh`, a copy of the user's settings, the Tip of the day on,
Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`, Simulation > `Netlist
and Run`), on a private display with openbox at 1920x1080, with real keys: after the run
the keyboard is on the sheet; the pointer taken onto the plot, nothing clicked; Ctrl-n
makes a second tab; a waveform is added to it; Ctrl-w: the tab is gone, no box, and `u`
says `wviewer: nothing to undo`. With the tab's question built and the window's not: the
same two tabs, a real Ctrl-q: the window is gone (`wviewer: closed the waveform viewer (2
tab(s))`); File > `Close Window` (the entry invoked): gone; a real click on the close
button of the window's frame: gone.

## What it does now

### The tab: Ctrl-w and File > `Close Tab`

Ctrl-w in the Waveforms window, and File > `Close Tab` (the entry prints `Ctrl+W`: one
command, one behaviour), ask ONE question before the tab in front is closed, and only
when that tab holds one of three things that a plot at a run's end does not make again:

- a waveform that is not ASE-L's own (added with Graph > `Add Trace...`, from the Signal
  Browser, by a Direct Plot, from the Calculator, pasted, or kept in a saved state as a
  waveform plotted by hand);
- an expression that is not ASE-L's own;
- a marker, on whose-ever waveform it stands.

The box is titled `Close Tab?` and says, for a tab `Tab 2` with one such waveform:

    Close tab 'Tab 2'?

    It holds 1 waveform that a plot at a run's end does not make again. A closed tab cannot be brought back (u does not undo a close); only what a saved state holds comes back with Session > Load State.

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
window (`wviewer::key_door`, the engine's `viewer_takes_foreign_key()`). The menu entry
runs the same door. Which window owns such a key is not changed.

As before, with no question:

- a tab that holds nothing, or only what ASE-L's plot made (an expression among its
  outputs too);
- a zoom, a pan, an empty strip, the cursors, a typed axis range, the undo list alone;
- one tab: the key closes nothing and says `wviewer: only one tab - nothing to close`;
- the command `wviewer::close_tab` typed, from a script, or from a session log given again.

### The window: Ctrl-q, File > `Close Window` and the window's own close button

The three are one close of one window and come through one door
(`wviewer::close_window_door`). It asks ONE question when ANY tab of the window holds one
of the three things, and names how many tabs hold what. The box is titled `Close
Window?` and says, for a window of three tabs of which two hold such work:

    Close the Waveforms window?

    2 of its 3 tabs hold 2 waveforms and 1 marker that a plot at a run's end does not make again. The tabs go with the window and cannot be brought back; only what a saved state holds comes back with Session > Load State.

(`Its one tab holds ...` for a window of one tab, where Ctrl-w has nothing to close.) Its
buttons are `Close window` and `Cancel`; `Cancel` holds the keyboard and is the default
button; Return, Escape and the box's corner answer as in the tab's box.

- `Cancel`: nothing changes and nothing is written.
- `Close window`: the window is closed as the door that asked closed it before. After
  Ctrl-q the Command window says `wviewer: closed the waveform viewer (2 tab(s))` and the
  session log gets the lines that door writes with no question. Since issue 2358 that is
  the one line `wviewer::close <session>` for every door (rows `D2306-L6`, `D2306-L7`);
  when this issue was built Ctrl-q wrote two lines (`xschem new_schematic destroy <the
  window>`, `wviewer::close <session>`) and the menu entry and the corner the first alone.

As before, with no question: a window whose tabs hold only what ASE-L's plot made, or
nothing (each door closes it with the lines it always wrote); the command `wviewer::close`
and the line `xschem new_schematic destroy <the window>` typed, from a script, or from a
session log given again; the close of the ASE-L session window (the Waveforms window goes
with its session); xschem's Quit.

### The two boxes

Each box is tied to its Waveforms window, comes up over it (centred, a third of the way
down, whole on the screen), is raised above the other windows when it comes up, and is not
modal: the plot and every other window take clicks and keys while it is up. A window has
ONE question box at a time: Ctrl-q while the tab's box is up (the keyboard on the plot)
takes the tab's box down, unanswered, and brings the window's; Ctrl-w while the window's
box is up does the reverse. Both buttons stay whole at every size a box can be dragged
to: it stops at the width and the height of its row of buttons (the sentence is what is
cut). What then happens under a box:

- a second press of the same key (the keyboard on the plot): still one box, in the words
  of that moment;
- the tab, or the window's tabs, changed (driven: an expression added), then the closing
  button: nothing is closed on words that are no longer true; the box asks again and names
  what is held now. The box that asks again comes up lower than the first, so that the
  pointer that pressed the button stands over the new sentence and over no button; with
  no room lower on the screen it comes up above the pointer (whole on the screen and both
  buttons in view either way);
- the tab closed by another road meanwhile, then `Close tab`: no other tab is closed, and
  the Command window says `wviewer: tab 'Tab 5' is not there any more: nothing was closed`;
- another tab brought to the front, then `Close tab`: the tab the box names is closed;
- the tab changed and every other tab closed meanwhile, then `Close tab`: one tab is left,
  nothing is closed, and the Command window says `wviewer: only one tab - nothing to
  close`, as the key says it;
- a run that ends and plots under a box: the box stays up and in view, `Cancel` keeps the
  keyboard; the plot changes none of the three counts, so `Close window` then closes;
- the window closed by a command or with its session: the box goes with it.

Measured on this code in the user's form (as above, real keys and real clicks, 1920x1080
and 1366x768). The tab: after the run, with the pointer taken onto the plot and nothing
clicked, Ctrl-n, a waveform added, Ctrl-w: the box, whole on the screen, both buttons in
view, the window manager's active window `Close Tab?`, the keyboard on `Cancel`; Return:
the box is gone, two tabs, the keyboard where the run had left it; File > `Close Tab`
(the entry invoked): the same box, no line in the session log; a click on `Cancel`; the
entry again and a click on `Close tab`: one tab, `wviewer::close_tab 2 ...` in the Command
window and the session log; `u`: `wviewer: nothing to undo`. The window: two tabs with
hand work, a real Ctrl-q: the box (470x239 with its frame, at 307,346 over a window of
960x918 at 1920x1080; at 168,257 at 1366x768), the active window `Close Window?`, the
keyboard on `Cancel`, no line in the session log; Return: the window and both tabs stay,
the keyboard back on the sheet; File > `Close Window`: the same box, no line; a click on
`Cancel`; a real click on the close button of the window's frame: the same box; Escape;
Ctrl-q and a click on `Close window`: the window is gone, with Ctrl-q's two lines. A
window with only the run's plot: Ctrl-q closes it at once, as before. The session log of
that session (one that closes the Waveforms window once, at its end), given to a fresh
xschem (Tools > `Replay action log...`'s command): no box at any time, and the windows and
tabs the session ended with.

## Limits

- The three things and no more. A tab whose only work is a zoom, a pan, the place or the
  number of its strips, a typed axis range, the cursors A and B, a selection or the undo
  list closes with no question, and so does a window of such tabs.
- "Not ASE-L's own" is read from the marks the viewer keeps (issue 1765): a waveform
  ASE-L's plot made carries the mark, also in a state saved since; every waveform of an
  automatic strip of an older state counts as ASE-L's. A tab restored by `Load State`
  therefore asks when the state holds waveforms plotted by hand: the test library's
  `ngspice_state1` has two on its first tab, and Ctrl-w on that tab (with a second tab
  open) and the three doors of its window ask (`Its one tab holds 2 waveforms ...`),
  right after `Load State` and after a run, with nothing done by hand in the session
  (Open 1). The window a later run opens after such a close holds the run's plot alone
  and closes with no question, so the question comes once after a `Load State`, not once
  a run.
- `Load State` puts back the whole session as it was saved (its variables, analyses and
  outputs too), not the tab alone; the boxes' clause about Session > `Load State` does
  not say so.
- A waveform added by hand to an automatic strip of a state saved before ASE-L marked its
  waveforms counts as ASE-L's and does not ask (read in the code; none of the test
  library's states holds such a strip).
- An expression that ASE-L's own plot made (an output that is an expression) does not
  ask: a plot makes it again (Open 2).
- NOT ASKED, each another window's door: the close of the ASE-L session window and xschem's
  Quit take the Waveforms window with every tab, and Session > `Load State` puts a state's
  waveforms into the tab in front over what stood there, with no question about hand work
  (Open 3). Measured: with the window's box up, the ASE-L window's close takes the session
  window, the Waveforms window and the box.
- A box is not modal and is raised once, when it comes up. A window a hand brings over it
  afterwards covers it (it stays above its own Waveforms window): at 1366x768 one click on
  the sheet puts the schematic window over the whole box.
- While a box holds the keyboard, a key typed for the viewer goes to the box and does
  nothing (a second Ctrl-w, Ctrl-q, Ctrl-n) until the box is answered or the plot is
  clicked.
- After the Waveforms window was minimized under a box and brought back, the box is up
  with both buttons, and the keyboard is on the plot, not on `Cancel`: the window manager
  gives the keyboard to the Waveforms window after the box is back on the screen. Return
  and Escape are then not the box's; a click on a button answers. Nothing is lost.
- While a box is up, a plot raises the Waveforms window where it stands and does not give
  it the keyboard (as while a form of the window is up, issue 2272). On an X server where
  a plain raise of a window on the screen does nothing (issue 0054) a Waveforms window
  with a box left up under another window is then not brought forward by the next plots.
  Not measured there.
- `Close tab` goes by the tab's id and by what the box said (the name and the three
  counts); `Close window` by the box's words. A state loaded while a box is up (measured
  with `ngspice_state1`, under each box) puts its waveforms into the tab in front and
  leaves the other tabs: the closing button then asks again in the words of that moment.
- Where no window can ask (no display) each door closes nothing and says one sentence that
  names the command that closes unasked (`wviewer::close_tab`, `wviewer::close`). No
  Waveforms window exists there, so no key reaches it.
- A marker set with the key `m` wrote a line to the session log at which a replay stopped
  (older, not this issue's; measured beside part 1). Cured by issue 2358: the line names its
  Waveforms window, and a replay that has no such window passes it with a note.
- A session log that closed a Waveforms window which only a run's end had opened could not
  be given again past that close. Cured by issue 2358 for a log written from then on: the
  close is one line that names the Waveforms window, and a replay that has no such window
  passes it with a note and goes on. A log written before holds the engine's line for that
  close, which names a place: where that place is not open the replay stops there as it
  did; where it is a schematic window here, that window is closed, as it was (issue 2358,
  What a log written before does).
- A box that asks again is moved only when the pointer is over where its row of buttons
  would be (the closing button was clicked); asked again by a key with the pointer
  elsewhere, it comes up where the first one stood, and `Cancel` holds the keyboard.
- Whether a key typed on the sheet belongs to the sheet while the pointer rests over the
  Waveforms window is the user's open question (the ledger's entry
  `viewer_keys_focus_elsewhere`); it is not answered and not touched here.
- Not driven: the user's own screen (a Windows X server), another window manager, two
  Waveforms windows with a box each, the editor with separate windows in place of tabs.

## Open

None of the four is answered by the user. Each is built on the driver's recommendation,
under the user's standing delegation, open for the user on the decisions page.

1. A tab restored by `Load State` asks when its saved waveforms are not ASE-L's own
   (Limits): on the user's own state the first tab asks at Ctrl-w, and the window at
   Ctrl-q, at File > `Close Window` and at its own close button, right after `Load State`.
   The other option: a tab that is unchanged since the state was loaded does not ask,
   since `Load State` brings it back.
2. An expression ASE-L's own plot made does not ask. The other option: every expression
   asks, whoever made it.
3. The ASE-L session window's close, xschem's Quit and `Load State` over a tab that holds
   hand work ask nothing about that work. Not built: each is another window's door, with
   a question of its own or none. The other option: a look into each, then the same
   question there.
4. File > `Close Tab`, File > `Close Window` and the window's own close button ask as the
   keys do (the card names the keys). The other option: only the keys ask.

## How it is checked

`tests/headless/test_wave_close_tab_asks_2306.tcl`, registered in both lists, on three
arms (`--nogui`, the display, `--logdir`). Rows D2306-A: the rule, the words of both
boxes, the doors with no window, where the questions are asked in the source. D2306-K: the
card's road with the keyboard on the sheet, in the Waveforms window, on that window itself
and on the ASE-L session window; the engine's road; Return, Escape, the space bar, the
corner; one key further on (`u`, Shift-U, Ctrl-g); `Close tab` and `u` after it. D2306-R:
the same with real keys, for the tab and for the window, and which window is the active
one after the box. D2306-N: an expression, a marker; what does not ask; one tab; the box
while it waits; its place, its buttons in view, dragged short and narrow; File > `Close
Tab`; the command `wviewer::close` with a box up. D2306-W: the window's three doors, each
answer, one box a window, the tabs changed under the box, a window with nothing by hand,
one tab; W13: a box that asks again, for the window and for the tab (the pointer on the
closing button that was clicked: what it rests on when the box is up again). N17: a tab
as a saved state brings it back, with a waveform kept as plotted by hand and nothing done
since: the window's door and the tab's door ask (the row to turn if Open 1 is answered
the other way). D2306-L: the session log's lines. With no window manager on the display the rows
about the keyboard's place after a box, the active window and a minimized window say
`skip:`. Two older rows that close a window holding hand waveforms through Ctrl-q
(`test_wave_tabs` TG18, `test_wave_viewer` G9) now meet the box; they press `Cancel` first
(the window stays, the session log gets no line) and then `Close window`.
The tip-of-the-day questions `wv-ctrl-w-asks-before-a-tab-with-hand-work-goes` and
`wv-close-window-asks-when-a-tab-holds-hand-work`.
