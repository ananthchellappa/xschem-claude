# 2395 — A window of ASE-L that goes takes its delayed calls with it

**STAMP:** `v1 claim=fixed tree=396cca1f1 stamped=2026-12-25 fix=taken open=2`

Three windows of ASE-L left a delayed call pending after they were gone: Campaign Results
(the call that brings a grown window back inside the screen), Select Results (its preview and
its tip, when the window went with its session) and the box that asks at a close while a
simulation runs (its poll). Each now cancels its calls when it is destroyed, however it goes.
A designer sees no difference. Suite: `tests/headless/test_ase_window_timers_gone_2395.tcl`
(registered, both lists).

## What was seen

Nothing on the screen. On a fast machine the last row of the suite of issue 1464 (`HY2`: "the
only pending timer is the shared suite watchdog") was red on the display arm in ten starts of
ten, with `ase::ui::campres_onscreen_later <session> <window>.campres` pending; on a slower
machine the same row was green. The suite closes a Campaign Results window and reads the
pending calls a few lines later: inside the moment the call was still waiting, or after it.

## Why

`ase::ui::campres_resized` answers a new size of Campaign Results a moment later, not from
inside the window manager's own event, and keeps the call's id in `dlg(<session>,campres,mv)`.
The window's `Close` button and its Escape are a plain `destroy`. Nothing cancelled the call
when the window went, so for that moment a call for a window that was no longer there was
pending. When it ran it found no window and did nothing.

Two more windows had the same shape:

- **Select Results.** Its own `Close`, Escape and the window manager's close go through
  `ase::ui::rsel_close`, which cancels the preview (armed by a key in the path entry) and the
  tip (armed by the pointer over a row). A window that went with its session (Session >
  `Close`, the session window's close button) did not pass there. The
  preview then RAN after the session was closed and wrote a status entry
  (`dlg(<session>,rselstatus)`) for a session that no longer existed; nothing cleared it.
- **The box that asks at a close while a simulation runs** (`Let it finish` /
  `Stop it and close`). Its poll (`ase::ui::runquit_follow`) arms itself again while the box
  is up; after an answer one more round was pending, which found no box and returned.

## What it does now

Each of the three windows carries one `<Destroy>` script, added where the window is made
(`ase::ui::gone_hook`: once a window, beside what is bound there already):

| window | script | what goes with the window |
|---|---|---|
| Campaign Results | `ase::ui::campres_gone` | the pending `ase::ui::campres_onscreen_later`; the note `dlg(<session>,campres,mv)` |
| Select Results | `ase::ui::rsel_gone` | the pending `ase::ui::rsel_preview` and every pending `ase::ui::rsel_tip_show` of a row list of this window; the notes `dlg(<session>,rselprevid)` and `dlg(<session>,rseltipid)` |
| the box at a close while a run is under way | `ase::ui::runquit_gone` | the pending `ase::ui::runquit_follow` |

It runs however the window goes: its `Close` button, Escape, the window manager's close, the
end of its session, a destroy of its parent. The event of a child of the window (a button
that is destroyed while the window stays) cancels nothing.

The calls are cancelled by the script that was handed to `after`, not by the id noted in
`dlg`: Session > `Close` (`ase::ui::close`) clears every entry of the session in `dlg` before
it destroys the session window, so at that door the id is no longer there when the window's
`<Destroy>` arrives. The tip's script holds the tip's text, which is not known at that
moment; for it the pending calls are asked and those that name a widget inside the window
are cancelled (`ase::ui::after_drop`).

A window that stays is as before: the call is carried out a moment after the new size.

## The other delayed calls of ASE-L, read one by one

`src/ase_window.tcl` and `src/ase.tcl` are the two files that define ASE-L's procs. Every
`after <time>` call in them, with what stands behind it:

| call | armed for | when its window goes |
|---|---|---|
| `ase::ui::tip_show` (`ase::ui::tip_motion`, `ase::ui::chana_choice_tip_motion`, `ase::ui::chana_sched_tip_motion`, `ase::ui::chana_itimes_tip_motion`, `ase::ui::gopt_tip_motion`) | one widget | cancelled: each widget binds `<Destroy>` to `ase::ui::tip_cancel` (the option fields through `ase::ui::gopt_gone`), and the id is kept by the widget's path, which Session > `Close` does not clear |
| `ase::ui::fit_sure` (`ase::ui::fit_layout`) | a dialog fitted to the screen's room | cancelled: `ase::ui::fit_gone` at the dialog's `<Destroy>`, with its idle call |
| `ase::ui::campres_aside`, `ase::ui::campres_aside_end` | Campaign Results made anew | cancelled: `ase::ui::campres_aside_end` at the window's `<Destroy>` (issue 2133) |
| `ase::ui::campres_onscreen_later` | Campaign Results | was left pending; cured here |
| `ase::ui::rsel_preview`, `ase::ui::rsel_tip_show` | Select Results | were left pending at the session's end; cured here |
| `ase::ui::runquit_follow` | the box at a close while a run is under way | was left pending after an answer; cured here |
| `ase::ui::sod_prompt_pump` | a pick mode on the schematic window's drawing area | cancelled with the mode (`ase::ui::sod_release`), which the session's end and the drawing area's `<Destroy>` both reach |
| `ase::ui::kbd_back` (it arms itself again: a poll with a bound) | the widget that held the keyboard before the Command window or a run's window came to the front | NOT cancelled: see Open 1 |
| `force_window_repaint` (armed by `ase::ui::design_window`) | the schematic window a design was opened in | NOT cancelled: see Open 1 |
| `ase::ui::campquit_close_when_ended`, `ase::ui::runquit_close_when_ended` | no window: the end of the runs that `Stop it and close` stopped; they then carry out the close | left as they are: they end by themselves at the runs' end or at their bound |
| the repaint at `Re-run Point` (`ase::ui::campres_rerun`) | no window: the wait for the point | cancelled when the wait ends; a window gone meanwhile is asked by `ase::ui::campres_win` |
| `ase::campaign_wait`'s bound, `ase::sim_features_moment_over` | no window | the first is cancelled when its wait ends; the second runs at once |

## Limits

1. A call that has already begun when its window is destroyed is not undone; each of the
   three starts by asking whether its window is there.
2. The cure is for a window destroyed by Tk (`destroy`, the window manager's close, a parent
   that goes). A process that ends takes everything with it and needs none.
3. `ase::ui::after_drop` knows a pending call by its first two words (the proc, and a widget
   path). A call armed with another shape is not seen by it; none is today.

## Open

1. **Two calls armed for a window that is not ASE-L's own are left as they are**:
   `ase::ui::kbd_back` (the watch that gives the keyboard back, a poll) and the repaint a
   moment after a design is opened (`force_window_repaint`, armed by
   `ase::ui::design_window`). Each can be pending for a moment after its window was closed,
   then finds no window and returns. The cure of this issue (a `<Destroy>` script on the
   window) is not the same small step there: the window is the editor's, most often its
   drawing area, whose `<Destroy>` slot is taken and given back by the pick modes
   (`ase::ui::sod_canvas_gone`), and the suites of those modes read that slot word for word.
2. **The idle calls** (`after idle`) of the two files were not read one by one. An idle call
   runs at the event loop's next quiet turn, before any timed wait, so a row that lets the
   event loop turn once does not meet one; a row that reads the pending calls in the same
   turn as a gesture can.

## Rows

`tests/headless/test_ase_window_timers_gone_2395.tcl`. Rows `D2395-P1` to `P3` run on both
arms (the three scripts by themselves, with a call armed as the product arms it); the rows
`W`, `S` and `Q` need a display.

- `D2395-W0`: a Campaign Results that stays, given another size: the call is pending, a
  button of the window destroyed in the same turn leaves it, and it is then carried out.
- `D2395-W1` to `W5`: Campaign Results given another size and closed in the same turn by its
  `Close` button, by Escape, as the window manager's close destroys it, with its session,
  with its parent: no call pending after, the note gone. `W6`: none left at the end.
- `D2395-S1`: Select Results with a preview and a tip pending, gone with its session: neither
  is pending, and nothing is noted for the closed session afterwards. `S2`: by its own
  `Close`, as before.
- `D2395-Q1`: the box at a close while a run is under way (one run stood in for), answered:
  its poll is not pending.

No row waits a fixed time for the case. The new size is asked of the window manager; the row
goes on at the event of that size's arrival (a bound that names itself stands behind it) and
destroys the window in the same turn, before the event loop runs again.

Red on the program before the change, on the display arm: `P1` to `P3` (no such proc), `W1`
to `W6`, `S1`, `Q1`; green there: `W0` and `S2`, which hold what must stay.

## Related

Issue 1464 (the suite whose last row met it), issue 1932 (the window brought back inside the
screen), issue 2133 (the same rule for the two timers of a window made anew), issue 2200 (the
box follows the run).
