# 2422: closing the main window's first tab leaves a tab that was detached where it is (its window went, and its sheet came back into the main window)

**STAMP:** `v1 claim=fixed tree=06136bd80 stamped=2026-12-30 fix=taken open=3`

Older than the work it was found beside (issue 2381). Suite:
`tests/headless/test_close_first_tab_beside_detached_window_2422.tcl` (registered in `dcases`).

## What a user did and saw

Tabs `a.sch` (the first), `b.sch` and `c.sch`; a right click on the tab of `b.sch`, `Detach to
window`; back in the main window the first tab is closed. The window of `b.sch` went, and the
main window showed `b.sch`, with its unsaved edits, as its first tab; `c.sch` stayed a tab behind
it. The same by File > `Close schematic`, Ctrl-w, the main window's close button, the tab menu's
`Close tab` and a typed `xschem exit`, with one window detached or two, and when `a.sch` was the
only tab the main window had left. No edit was lost: the sheet changed its window.

## The cause

The main window's first place cannot be removed, so its close takes another sheet into it and
removes that sheet's place. `first_swappable_ctx()` (`src/xinit.c`) gave the first other sheet of
the session, a window's as well as a tab's (only a Waveform Viewer's was left out, issue 0847).

## What it does now

- With tabs, the main window takes in the next tab it still holds. A detached window, and a
  sheet opened in a window of its own (`load_new_window -window`), is never taken: the window
  keeps its place, its size, its sheet and its unsaved edits.
- **The first tab is the only one left in the main window**: its sheet is given up for an empty
  one, as at the close of the only tab of a session. No window goes. xschem does not end, also not
  by the main window's close button and not by `xschem exit closewindow`: that would have closed
  the other windows with no question. After the close button the status line says
  `The main window stays, empty: other windows are open. To end xschem: File > Quit Xschem.`
- An edited sheet is asked about as before, and Cancel leaves everything as it was.
- With no window detached, and with a Waveform Viewer's window alone beside the tab, nothing changed.
- A form that puts things in hand (Create Instance, Add Wire Label, Add Pin) and was opened from
  the sheet that is closed so says that this sheet is closed (`only_place_closed()` tells
  `formplace::place_closed`). This holds at the close of a session's only tab too, where the form
  went on naming the closed sheet as the one to click in.
- The session log holds the close's line in the new state too (`xschem exit`, or `xschem exit
  force` where edits were dropped), and given again it ends where the session ended.

`xschem get close_clears` is new: 1 where `xschem exit` would clear the sheet in place.
`xschem get close_ends` stays the question whether the close ends xschem.

## Limits

- **No command brings a detached sheet back into the main window.** The close of the first tab was
  the only way it came back. Now: save the sheet, close its window, open it again as a tab.
- **With separate windows (View > `Tabbed interface` off) the main window still takes the sheet and
  the place of another window** when it is closed: there every sheet is a window, and what is seen
  is that the closed one goes. Row C8 of `test_close_window_force`.
- **A session log written before this change** that closed the first tab beside a detached window
  names, in the lines after it, places that now hold other sheets.
- A script that called `xschem exit closewindow force` over and over until xschem ended has no end
  while a window of its own is open; `quit_xschem force` ends it.

## Open

1. An empty main window beside the detached ones cannot be put away; it could be closed for good
   only if another window could become the main one.
2. The close button of an empty main window could end xschem through Quit's questions instead of
   saying where Quit is.
3. The mode with separate windows could keep the other window and clear the main one too.
