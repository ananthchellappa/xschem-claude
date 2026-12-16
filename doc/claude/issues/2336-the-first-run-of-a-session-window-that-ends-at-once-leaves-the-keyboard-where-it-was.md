# 2336 — The first run of a session window that ends at once leaves the keyboard where it was, not on the Simulation Log window

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-16 fix=taken open=1`

Found on 16 December 2026 by the batch's own gate work, not by a designer: the suite
`test_ase_viewer_keys_2220` (rows NA2220-K2 to K6) was red on the display arm whenever the
machine was at rest and green while another session's work ran. The diagnosis, with its probes
and traces, is `/home/analog/gbs15/driver/diag15_K2220.md` and `/home/analog/gbs15/R15/K/`. The
fault is older than the batch: the code at `ee873322f` does the same.

## What a designer did and saw

The keyboard on the ASE-L session window; the strip's `N&>` (or the run key on the sheet) for
the first run of that window, the Simulation Log window not yet up; a bench whose run is over
almost as it starts. The plot came up in the Waveforms window, and the Simulation Log window held
the keyboard. It stayed there: read again five seconds later it was still there. The pointer
taken onto the plot and Ctrl-G typed did nothing (the key went to the log window), and a key
meant for the session window went to the log window too. Issue 2121 says the keyboard stays where
it was when a run brings its two windows forward.

It needs a run that short. With the suite's stand-in simulator, which ends about 21 to 26 ms
after the run's start (five traced runs), it happened every time on a machine at rest. With the
same stand-in made 0.1 s slower it did not happen (4 runs of 4). How long a real simulator
takes on the smallest deck is under "A real simulator" below.

## Why: three parties race

1. **The run-start watch.** `ase::ui::run_started` brings the Simulation Log window up and
   starts a watch (`ase::ui::kbd_back`, the session window's widget, the log window as the window
   to take the keyboard back from). The watch looks at short intervals; a keyboard it finds on
   the log window it puts back; a keyboard it finds on a third window of xschem ends it (the
   user put it there).
2. **The window manager** gives each new window the keyboard when it shows it: the log window
   a moment after the run's start, the Waveforms window a moment after the plot begins.
3. **The run's end** starts the plot (`ase::ui::auto_plot_idle`), which noted the widget that
   holds the keyboard "when the plot starts", made the Waveforms window (the event loop runs in
   that making) and only then called `ase::ui::kbd_back`, which joins a watch that is still
   going on.

Two orders leave the keyboard on the Simulation Log window.

- **The plot begins with the keyboard on the log window** (the window manager has put it there,
  the watch has not looked yet), so the widget noted is the log window. A look of the watch is
  served inside the making of the Waveforms window, after that window has the keyboard; it takes
  the Waveforms window for a third window and ends the watch. `ase::ui::kbd_back`, called after
  the plot, finds no watch to join and gives the keyboard "back" to the widget noted: the log
  window.
- **The plot begins before the log window is on the screen** (the run's end is served before
  the window is shown; the keyboard is still on the session window). The watch ends during the
  making in the same way; the watch begun after the plot knows the Waveforms window alone; the
  log window is shown and given the keyboard a moment later, and that watch takes it for a third
  window and ends. Found by the second reading on a machine at rest: with a cure that asked for
  the first order alone, `test_ase_viewer_keys_2220` was red in 2 runs of 7 under a load of 1.6
  (`/home/analog/gbs15/driver/verify15_K.md`, F1).

In the traced runs of the first order the watch's look and the Waveforms window's keyboard were
1 to 12 ms apart, which is why a machine at rest was red and a busy one green.

## What it does now

`ase::ui::auto_plot_idle` asks when the plot BEGINS what the join of `ase::ui::kbd_back` asks
when it is called, for each place the keyboard can be while a watch is going on:

- on one of that watch's windows: joined, unless the user went to that window since the watch
  began (`ase::ui::kbd_went_there`, asked as the watch's own look asks it: a button pressed in
  it, the pointer taken into it); then the widget noted stays that window's;
- on the watch's own widget: joined;
- on no window of xschem (the user is in another program): joined. The Waveforms window takes
  the keyboard as it comes forward, as before this issue; what it took is then put on the
  watch's widget (the session window) whether or not a look of the watch fell inside the
  making. Before this issue it went there only when no look fell inside; with one it stayed on
  the Waveforms window.

Joined means: the widget to give the keyboard back to is that watch's own, and when a look has
ended that watch while the Waveforms window was being made, it is put back as the watch that is
going on, so that `ase::ui::kbd_back` joins it. Its windows are then watched on beside the
Waveforms window, and its beginning stays the time from which a button pressed in one of them
counts: a press on the Simulation Log window while the Waveforms window is being made keeps the
keyboard there, as before this issue, and so does a press on the Waveforms window itself in
that time, which before this issue did not (the Limits say when). With the keyboard on any
other window of xschem, and with no watch going on, nothing is different. `ase::ui::kbd_back`
is not changed: one watch at a time, and a third window of xschem ends it.

The fence is `tests/headless/test_plot_join_keeps_keyboard_2336.tcl`. Its rows do not stand on
the clock: the suite keeps the watch's looks (a command `after` of its own in the product's
namespace takes the watch's request and serves it when the row says) and serves one inside
`wviewer::open`, once the Waveforms window has the keyboard. Rows F set the first order; row L1
sets the second (the log window is taken off the screen as it is made and shown when the plot
is made); rows P1 and P2 press a button in the log window inside the making, after and before
the look, and P3 is their control (the plot began with the keyboard back on the session
window); row N1 has another program (a `wish` of the row's own) take the keyboard while the run
is under way, so that no window of xschem holds it when the plot begins. What the row found
at each moment (the keyboard's window when the plot began, a watch going on, the Waveforms
window holding the keyboard when the look was served, the log window given the keyboard late)
is part of the row's value, so an order that did not come about is a red row.

## A real simulator

A real run of a very small bench is as short as the stand-in's, so a designer can meet the
fault on such a bench. Measured on 16 December 2026, the machine's load between 5.6 and 5.9:

- The simulator alone, in batch mode on a deck of one source with an operating point and a
  transient of 108 points, from its start to its end: stock `/usr/bin/ngspice` 24, 20 and 21 ms;
  the build behind `~/.local/bin/ngspice` 27, 22 and 22 ms.
- In the product, on the suite's bench of one source with the real simulator, on a private
  display of 1366x768 under openbox, from `ase::ui::run_started` to `ase::ui::run_finished`,
  six runs: stock 23, 20, 28 and 28 ms, the build behind `~/.local/bin/ngspice` 33 and 24 ms.
  The plot began 24 to 40 ms after the run's start, and in four of the six runs the keyboard
  was on the Simulation Log window when it began (the first half of the fault's order). In all
  six the keyboard ended on the session window: four on the code with the cure, two on the
  code as it was, where the second half of the order did not come about.

A bench with device models was not timed.

## Limits

- **A click on the Simulation Log window between two looks of the watch, with a plot that is
  made before the next look.** `ase::ui::kbd_back`'s own join does not ask whether the user went
  to the window, and the keyboard goes to the watch's widget (the session window), as before
  this issue. Driven: the fence's forced run with no look served inside the plot's making and a
  click on the log window while the run was held ended on the session window on the code as it
  was, on the first cure and on this one (the second reading's probe, presses made by the X
  server, run again on this code).
- **A click in a window of another program during the run does not keep the keyboard when the
  plot comes up** (older). The Waveforms window takes the keyboard as it comes forward, as
  before this issue; with a watch still going on the keyboard is then put on the watch's widget
  (the session window), with none it stays on the Waveforms window. Measured with presses made
  by the X server in a `wish` on the same display: a run let go at once ended on the session
  window, a run of 2.2 s on the Waveforms window, on this code and on the code before this
  issue. One order is changed by this issue: with no keyboard in xschem when the plot begins
  and a look of the watch falling inside the making, the keyboard ended on the Waveforms window
  before this issue and ends on the session window now, as it did and does when no look falls
  there (row J2336-N1, red on the code before this issue). Neither end is where the person put
  the keyboard. A press in the other program while the Waveforms window was being made kept
  the keyboard there.
- **A press on the Waveforms window while it is being made** (the window up from an earlier
  run; presses made by the X server on the plot's canvas). After a run shorter than the watch
  (`ase::ui::kbd_back_ms`), a watch still going on when the plot begins, the keyboard STAYS on
  the Waveforms window on this code: a run that ends at once with the first order forced, the
  press after and before the watch's look, 2 of 2; a run held 0.3 s with the clock as it is,
  2 of 2. Before this issue it was taken away in both (to the log window, to the session
  window). After a longer run (2.4 s, no watch going on when the plot begins) it is taken back
  to the session window, 2 of 2, on this code as before this issue. So the same press is kept
  after a short run and taken away after a long one. The first half is this issue's doing: the
  joined watch keeps its beginning, and a button pressed in any window of its list since the
  run's start counts (issue 2121's rule for a window the user goes to).
- The rows need a window manager (it is the window manager that gives a new window the
  keyboard); on a display without one they print a `skip:` line. Row N1 needs a `wish` to
  stand for the other program; without one it prints a `skip:` line.
- Measured under openbox on a private Xvfb. Not on the user's Windows X server, not on Xwayland.

## Open

1. `ase::ui::kbd_back`'s join takes the keyboard from the Simulation Log window when the user
   clicked there less than one look before the plot (the first limit). The cure of this issue
   was kept to `ase::ui::auto_plot_idle`; whether the join should ask `ase::ui::kbd_went_there`
   too is not decided here.
