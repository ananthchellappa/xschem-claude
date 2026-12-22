# 2319 — The Results window's pick ends when that window goes (its Close, the window manager's close, any other end of the window)

**STAMP:** `v1 claim=fixed tree=41075414a stamped=2026-12-21 fix=taken open=3`

The Results window's `Pick…` puts a pick on the sheet: every click on a device shows that
device in the window, until Escape. When the window was closed while the pick ran, the
pick stayed on the sheet: the next click on the sheet went to the pick, which built the
window again. Now the pick ends when its window goes, by every way it goes, and the sheet
is as after Escape. Suite: `tests/headless/test_results_pick_ends_with_its_window_2319.tcl`
(registered, both lists).

## What a designer did and saw

Measured on the code before, on a private display under the window manager Openbox, the
bench a small sheet with a resistor `RD`. The pick started by `rdw::pick_start`, the
window's `Pick…`.

| how the window went | what stood after | the next click on the sheet | Escape |
|---|---|---|---|
| the column's `Close` | window gone, `rdw::pick_running` 1, the canvas's press and Escape still the pick's | went to the pick; the window was built again | ended the pick |
| the window manager's close (the command of `WM_DELETE_WINDOW`) | the same | the same | the same |
| the window destroyed by any other code (`destroy .rdw`) | the same | the same | the same |
| Ctrl-w | the window has no such key (none on `.rdw`, on its class or on `all`) | | |

Issue 1382 (its point E) had written that state down as chosen: "Close closes the window
and never ends the mode". A designer meets it as a fault: clicks on the sheet go to a
window that is no longer there.

## What it does now

- The pick ends when the Results window goes: `rdw::pick_running` 0, the canvas's five
  bindings back as they stood before the pick, the pick's line in the status line down,
  the reminder beside it gone. The next click on the sheet is the sheet's own (it selects
  what is under it) and builds no window.
- It is the window's END that ends the pick, not one button: the column's `Close`, the
  window manager's close and a `destroy` by any other code go the same way.
- A pick that was paused (`rdw::pick_suspend`, another pick laid over it) ends too: its
  record goes with the window, so nothing can resume it later.
- Nothing is said: no sentence in the Command window, none in the status line. The pick
  acts at the press and its release is swallowed, so no click of the pick can be under way
  when the window goes.
- Escape in the pick is as before: it ends the pick and leaves the window open.
- A window closed with no pick running is as before.

## What is built (`src/rdw.tcl`)

`rdw::build`, beside the line that gives the window manager's close to `rdw::close`: a
`<Destroy>` binding on the toplevel that runs the new proc `rdw::_window_gone`, which calls
`rdw::pick_end` when the event is the toplevel's own (a child's `<Destroy>` reaches the
same binding and is passed over). The binding names a proc of its own because the window's
Help lists a key for every binding of the window whose script names an action of its
table: with `rdw::pick_end` in the script the Help listed this event as a key that ends a
pick and lost its line for Escape (row HL6 of `tests/headless/test_rdw_help.tcl` went red
on the first form and is green on this one).
`rdw::close` is unchanged and still names the pick nowhere: its two doors stay one line.
`rdw::pick_end` is the proc Escape takes, so the sheet's cursor, the reminder and the
status line come out as after Escape.

## Limits

- **The pick's own sheet goes while the Results window stays.** Not ended here. With the
  pick started in a second tab and that tab closed, the pick stays on the canvas the tabs
  share and serves the tab that comes to the front: a click goes to the pick, Escape ends
  it. With the pick started in a separate schematic window and that window closed,
  `rdw::pick_running` stays 1 with a canvas that no longer exists; the main window's
  canvas is not seized (its clicks are the sheet's own), Escape there does not clear the
  record, and the next `Pick…` starts a fresh pick over it. Measured before and after,
  unchanged (row D2319-L3 holds the tab's half).
- **No Ctrl-w.** The window has no close key of its own; none is added.
- **A session window's end.** Closing an ASE-L session window does not close the Results
  window (row I11 of `tests/headless/test_ase_interact.tcl`), so that door does not reach
  the new line.
- The program's own end: every window goes, and with it the pick; nothing is left to read.

## Rows

`tests/headless/test_results_pick_ends_with_its_window_2319.tcl`; every row but the last
needs a display, and with none the suite says one `skip:` line that names them. Red
first: on the Tcl as it stood the rows P1 to P6 and E1 are red on the display arm and with
the session log.

| row | what it holds |
|---|---|
| D2319-P1 | the column's `Close` with a pick live: the pick has ended, the canvas is the sheet's again, nothing said |
| D2319-P2 | the same by the command the window manager's close runs |
| D2319-P3 | the same when other code destroys the window |
| D2319-P4 | the next click on the sheet after the close selects the device under it and builds no window |
| D2319-P5 | a paused pick ends with the window too |
| D2319-P6 | the button of a click of the pick still down when the window goes: the release that follows is the sheet's and is nothing, nothing said |
| D2319-E1 | the sheet after the close is the sheet after Escape: cursor, the pick's records, the pick's line in the status line |
| D2319-L1 | a window closed with no pick running: as before |
| D2319-L2 | Escape in the pick: ends the pick, the window stays |
| D2319-L3 | the pick's own tab closed while the window stays: the pick stays (the first limit above, held as measured) |
| D2319-H1 | the suite leaves the test home and the X server's pointer as it found them |

Rows turned in `tests/headless/test_rdw_window_1245.tcl`: **CB10** read "a pick outlives
the close" and now holds that the pick has ended at the close, before any call of
`rdw::pick_end`; **CB8** keeps its values (`rdw::close` names the pick nowhere) and its
title and comment say why that is still so.

## Open

1. **The pick's own sheet goes while the window stays** (the first limit). Recommended: end
   the pick when its canvas is destroyed (a separate schematic window closed), by the same
   proc; for a tab leave it as it is, because the canvas is shared and the pick already
   serves the tab in front. Small; it needs a ruling because it ends a pick the designer
   did not close.
2. **A sentence.** None is said when the pick ends with its window. Recommended: stay
   silent; the window the designer closed is the answer.
3. **Issue 1382's point E and `doc/claude/specs/op_param_lists.md`** carry the earlier
   choice; each has a one-line pointer to this issue. Recommended: leave the old text as
   the record it is.
