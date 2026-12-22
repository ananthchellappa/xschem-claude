# 2319 — The Results window's pick ends when that window goes, and when the tab or schematic window of its sheet goes

**STAMP:** `v1 claim=fixed tree=41075414a stamped=2026-12-21 fix=taken open=2`

With the Cadence key profile the keys `1`, `2` and `3` show a device's parameters in the
Results window. Pressed with nothing selected, on the sheet or in the Results window, they
put a pick on the sheet (`rdw::key`, `rdw::pick_start`): every click on a device shows
that device in the window, until Escape. When the window was closed while the pick ran,
the pick stayed on the sheet: the next click on the sheet went to the pick, which built
the window again. Now the pick ends when its window goes, by every way it goes, and when
the tab or the separate schematic window it was started in goes, the only tab's close,
which empties it, included; the sheet is as after Escape. Suite: `tests/headless/test_results_pick_ends_with_its_window_2319.tcl`
(registered, both lists).

## What a designer did and saw

Measured on the code before, on a private display under the window manager Openbox, the
bench a small sheet with a resistor `RD`. The pick started by `rdw::pick_start`, which is
what the key runs with nothing selected.

| how the Results window went | what stood after | the next click on the sheet | Escape |
|---|---|---|---|
| the column's `Close` | window gone, `rdw::pick_running` 1, the canvas's press and Escape still the pick's | went to the pick; the window was built again | ended the pick |
| the window manager's close (the command of `WM_DELETE_WINDOW`) | the same | the same | the same |
| the window destroyed by any other code (`destroy .rdw`) | the same | the same | the same |
| Ctrl-w | the window has no such key (none on `.rdw`, on its class or on `all`) | | |

| the pick's own sheet went, the Results window standing | what stood after |
|---|---|
| the pick started in a second tab, that tab closed | the pick stayed on the canvas the tabs share and served the tab that came to the front: a click on its sheet went to the pick |
| the pick started in a separate schematic window, that window closed | the main sheet was free (a click selected), but `rdw::pick_running` stayed 1 with a canvas that no longer existed, and Escape on the main sheet did not clear it |

Issue 1382 (its point E) had written the first state down as chosen: "Close closes the
window and never ends the mode". A designer meets it as a fault: clicks on the sheet go to
a window that is no longer there.

## What it does now

- The pick ends when the Results window goes: `rdw::pick_running` 0, the canvas's five
  bindings back as they stood before the pick, the pick's line in the status line down,
  the reminder beside it gone. The next click on the sheet is the sheet's own (it selects
  what is under it) and builds no window.
- It is the window's END that ends the pick, not one button: the column's `Close`, the
  window manager's close and a `destroy` by any other code go the same way. A widget
  inside the window that is destroyed (a row, a pane built again) ends no pick.
- The pick ends when the tab or the separate schematic window of its sheet is closed: the
  one it was started in, or, among tabs, the one in which the key that starts it was
  pressed last while it ran. The Results window stays; the next click on the sheet in
  front is the sheet's own, and the key starts a new pick there.
- That holds for the first tab too. The first tab is never deleted: at its close its
  sheet and another tab's change places and the other place goes. A pick of the first
  tab ends with its sheet; a pick of the second tab goes on, on its own sheet, which now
  stands in the first tab's place.
- The main window closed while another schematic window stands ends a running pick,
  whichever of the two it was started in (the Limits say why).
- The close of the ONLY tab ends the pick too: the key Control-w, File > `Close
  schematic`, the tab menu's `Close`, a typed `xschem exit`; with separate windows the
  same on the only schematic window. That close deletes no tab: the sheet is given up
  where it stands for an empty new one. Before, nobody told the pick: it went on over
  the empty sheet (the status line kept its sentence, a click said `no device there`)
  until Escape. Now it ends as at any tab's close, a paused pick too.
- A sheet that is replaced in its tab WITHOUT a close leaves the pick as it was: File >
  `Clear Schematic`, another sheet loaded into the tab, a reload, a way down into a block
  and the way up (the Limits).
- The key given again in another schematic window while a pick runs leaves the pick on
  the canvas it took, and its record with it; among tabs, which share one canvas, the
  pick becomes that tab's.
- A pick that was paused (`rdw::pick_suspend`, another pick laid over it) ends too: its
  record goes with the window, so nothing can resume it later. At the first tab's close a
  paused pick follows the rule of a running one: of the first tab it ends; of another tab
  it stays paused, its record follows its sheet, and with the pause lifted it takes the
  canvas again (measured; no row).
- Nothing is said: no sentence in the Command window, none in the status line. The pick
  acts at the press and its release is swallowed, so no click of the pick can be under way
  when the window goes.
- Escape in the pick is as before: it ends the pick and leaves the window open.
- A window closed with no pick running is as before, and so is a tab or a schematic
  window closed that no pick was started in.

## What is built (`src/rdw.tcl`, one line in `src/xschem.tcl`, `src/xinit.c`, `src/scheduler.c`)

**The Results window.** `rdw::build`, beside the line that gives the window manager's
close to `rdw::close`: a `<Destroy>` binding on the toplevel that runs the proc
`rdw::_window_gone`, which calls `rdw::pick_end` when the event is the toplevel's own (a
child's `<Destroy>` reaches the same binding and is passed over). The binding names a proc
of its own because the window's Help lists a key for every binding of the window whose
script names an action of its table: with `rdw::pick_end` in the script the Help listed
this event as a key that ends a pick and lost its line for Escape (row HL6 of
`tests/headless/test_rdw_help.tcl` went red on the first form and is green on this one).
`rdw::close` is unchanged and still names the pick nowhere: its two doors stay one line.
`rdw::pick_end` is the proc Escape takes, so the sheet's cursor, the reminder and the
status line come out as after Escape.

**The pick's own tab or window.** `rdw::pick_start` records the tab or window that is the
current one (`pick(ctx)`) where it starts a pick; where it arms a running one again it
records the current one only if that one shows on the canvas the pick took.
`delete_ctx` (`src/xschem.tcl`), which `destroy_tab()` and `destroy_window()` call for the
place they destroy, asks `rdw::pick_ctx_gone` with that name; it calls `rdw::pick_end`
when the name is the pick's. A tab or a window other than the pick's is passed over.

**The first tab and the main window.** Neither is ever destroyed: `swap_tabs()` and
`swap_windows()` (`src/xinit.c`) make their sheet and another's change places, the names
staying with the places, and the place destroyed afterwards is the other one's. Both now
tell `rdw::pick_ctx_moved` the two names before they exchange anything. Where the two
places show on one canvas (tabs) the record goes over to the other name, so that it still
names the pick's sheet and `rdw::pick_ctx_gone` ends or passes over the right pick. Where
each has a canvas of its own (schematic windows) the pick is ended there.

**The only tab.** Its close destroys no place and exchanges none, so neither of the two
roads above is taken: the `exit` branch of the `xschem` command (`src/scheduler.c`) clears
the sheet where it stands, in one arm for tabs and one for separate windows. Both arms
now call `only_place_closed()` right after the clear, which asks `rdw::pick_ctx_gone`
with the name of the place. Every close that leaves an empty sheet comes through that
branch: the key (`close_schematic_window`, `close_one_tab`), File > `Close schematic`
(`close_schematic_entry`), the tab menu's `Close` and a typed `xschem exit` all end in
`xschem exit`. The main
window's close button with one tab takes Quit's road and ends xschem; it leaves no empty
sheet. `clear_schematic()` itself is not the place: File > `Clear Schematic` runs it too,
and that is no close.

## Limits

- **A pick moved to another tab by the designer.** The record is the tab of the key, not
  the tab in front: a pick started in the second tab and used in the first after a change
  of tab ends when the second tab is closed. Pressing the key in the tab in front makes
  that tab the pick's (row A2).
- **The main window closed while another schematic window stands** ends a running pick in
  both cases. A pick of the main window ends with its sheet. A pick of the other window
  ends although its sheet stays (it moves into the main window): the canvas the pick took
  is that other window's and goes with it. The key starts the pick again.
- **A sheet replaced in its tab with no close.** File > `Clear Schematic`, a typed
  `xschem load` of another sheet, a reload, a way down into a block and the way up: the
  pick goes on over the sheet that comes (a click on a device there goes to the pick; on
  an empty sheet it says `no device there`), and a paused pick stays paused. Measured,
  left as it is; only a close ends the pick. File > `Open` was not driven: it is the same
  command, which asks for the file.
- **No Ctrl-w.** The window has no close key of its own; none is added.
- **A session window's end.** Closing an ASE-L session window does not close the Results
  window (row I11 of `tests/headless/test_ase_interact.tcl`), so that door does not reach
  the new lines.
- The program's own end: every window goes, and with it the pick; nothing is left to read.

## Rows

`tests/headless/test_results_pick_ends_with_its_window_2319.tcl`; every row but the last
needs a display, and with none the suite says one `skip:` line that names them. Red
first: on the Tcl before the first change the rows P1 to P6 and E1 are red on the display
arm and with the session log; on the Tcl before the second, S1 and S2; before the third,
T1 to T4, W1, W3 and A1; on the binary before the call in the `exit` branch, O1 to O4.
The rows K hold what a close did rightly before the third and are green on both.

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
| D2319-L4 | a widget inside the Results window destroyed while a pick runs: the window stays and the pick still runs |
| D2319-S1 | the pick started in a second tab and that tab closed: the pick has ended, the Results window stays, the next click on the first tab's sheet selects the device under it |
| D2319-S2 | the pick started in a separate schematic window and that window closed: the pick has ended, the Results window stays; a pick started afterwards takes the main window's canvas and ends as a pick ends |
| D2319-T1, T2 | two tabs, the pick started in the FIRST tab, and that tab closed (T1: the key Control-w on its sheet, by the X server's own keys; T2: its tab menu's Close): the pick ends with its sheet, the other sheet stands in the first tab's place, and a click on its device selects it |
| D2319-T3, T4 | the pick started in the SECOND tab, and the FIRST tab closed (T3: a click on its button and Control-w, by the X server's own pointer and keys; T4: its tab menu's Close): the pick goes on, on its own sheet in the first tab's place; a click on its device goes to the pick |
| D2319-K1, K2 | the pick started in the first tab, the second tab closed (K1: its tab menu's Close; K2: a click on its button and Control-w): the pick is untouched |
| D2319-K3 | the pick started in the main window, a separate schematic window closed by the window manager's close: untouched |
| D2319-K4, K5 | the pick started in the second tab, that tab closed (K4: Control-w on its sheet; K5: its tab menu's Close from the first tab): the pick ends |
| D2319-K6 | the pick started in a separate schematic window, that window closed by the window manager's close: the pick ends, and a pick started afterwards takes the main window's canvas |
| D2319-A1 | the pick started in a separate schematic window, the key given again in the main window, the separate window closed: the pick ends with its window, and the key then starts a pick |
| D2319-A2 | the pick started in the second tab, the key given again in the first: the pick is the first tab's and goes on when the second tab is closed |
| D2319-W1, W2 | separate windows, the main window closed while the other stands, the pick started in the main window (W1) or in the other (W2): no pick is left, and the key starts one on the main window's canvas |
| D2319-W3, W4 | the same with tabs and a schematic window of its own beside them |
| D2319-O1, O2 | one tab only, the pick started, and the tab closed (O1: the key Control-w on its sheet, by the X server's own keys; O2: its tab menu's Close): the sheet is given up for an empty new one and the pick ends with it; the Results window stays, the canvas holds what it held before the pick, the pick's line and its reminder are down, nothing is said; the next click on the empty sheet is the sheet's own and the key starts a pick again |
| D2319-O3 | one tab only, the pick paused, and the tab closed by the proc of the key Control-w: its record is gone, and a pause lifted afterwards finds nothing and takes no canvas |
| D2319-O4 | separate windows, the only schematic window, its sheet closed by the proc of the key Control-w: as O2 |
| D2319-H1 | the suite leaves the test home and the X server's pointer as it found them |

Each line taken out or changed turns rows red (display arm):

| the change | rows red |
|---|---|
| the test of the window's name out of `rdw::_window_gone` | L4 |
| the line in `delete_ctx` out | S1 S2 T1 T2 K4 K5 K6 A1 |
| `rdw::pick_ctx_gone` ends the pick whatever name it is asked about | T3 T4 K1 K2 K3 A2 |
| `swap_tabs()` no longer tells the two names | T1 T2 T3 T4 W3 |
| `swap_windows()` no longer tells the two names | W1 |
| `rdw::pick_ctx_moved` moves the record whatever the canvases | W2 W4 |
| `rdw::pick_ctx_moved` ends the pick whatever the canvases | T3 T4 |
| the arm of `rdw::pick_start` for a pick armed again sets no record | A2 |
| that arm sets the record whatever the canvas | A1 |
| the call of `only_place_closed()` out of the arm for tabs of the `exit` branch | O1 O2 O3 |
| that call out of the arm for separate windows | O4 |

Rows turned in `tests/headless/test_rdw_window_1245.tcl`: **CB10** read "a pick outlives
the close" and now holds that the pick has ended at the close, before any call of
`rdw::pick_end`; **CB8** keeps its values (`rdw::close` names the pick nowhere) and its
title and comment say why that is still so.

A tip of the day (`rdw-pick-ends-with-window`, topic Results Display Window, asked with
the Cadence key profile) says how the pick starts and what ends it.

## Open

1. **A sentence.** None is said when the pick ends with its window, its tab or its
   schematic window. Recommended: stay silent; the window the designer closed is the
   answer.
2. **Issue 1382's point E and `doc/claude/specs/op_param_lists.md`** carry the earlier
   choice; each has a one-line pointer to this issue. Recommended: leave the old text as
   the record it is.
