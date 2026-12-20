# 2362 — A Waveforms window's own re-layout waits for a busy schematic window

**STAMP:** `v1 claim=fixed tree=d5f04737f stamped=2026-12-20 fix=taken open=3`

A Waveforms window re-fits its plot by itself after its size changed. When that came while
the schematic window was busy with a question, Tk's `Application Error` box said `Error:
wviewer: cannot switch to the viewer window (context busy)` and the plot stayed at the size
it had. Now the window is noted as owing its re-fit: no box, nothing said, and nothing
runs by itself afterwards. The re-fit is made at the window's next resize or when the
pointer comes onto the window. Receipt: `doc/claude/left_1915_batch/receipts/R15-K1-fix.md`.
Suite: `tests/headless/test_wave_relayout_waits_2362.tcl` (registered, both lists).

## What a designer did and saw

Two roads, the same box.

1. **A replay.** A session in which ASE-L was launched and a state loaded leaves its
   Waveforms window open and is quit. Its log is given again with Tools > `Replay action
   log...` on a sheet that has an unsaved change when the quit's line comes. Before the
   quit's question `Ask Save`, Tk's box `Application Error` came in front with the sentence
   above. After `OK` and `Cancel` the Waveforms window's plot ended some rows above the
   window's lower edge, a grey band under it.
2. **By hand, no replay.** `Ask Save` is up (Ctrl-w or a quit on a sheet with an unsaved
   change) and the Waveforms window is resized meanwhile (the window manager resizes a
   window whatever box of xschem waits). The same box, again after each `OK` for as many
   sizes as the drag passed through, and the plot left at the old size: too short for a
   window made larger, cut for one made smaller.

## Why

The window's `<Configure>` asks `wviewer::on_configure` for one call of
`wviewer::configure_apply` when the program is next idle. That call needs the editor's
context of the Waveforms window. The editor gives no other window its context while the
one that is current is busy (`switch_window()` and `switch_tab()` in `src/xinit.c` return
at once while its busy count is up), and a question box marks its window busy for as long
as it waits (`xschem wait_mark` in `ask_save`, issue 2078). The first idle moment of a
replay is the wait of the quit's question, so the call came exactly then. In it
`wviewer::switch_ctx` was refused three times: under `wviewer::capture_live_view_state` and
under `wviewer::live_axes` unsaid (the fold of the live state and the kept view were
dropped), and under `wviewer::regenerate`, where `wviewer::with_edit` turns the refusal
into an error. An error of a timer's script goes to Tk's `bgerror`, and the tree has none
of its own.

## What is built (`src/wave_viewer.tcl`): owed, and paid by a hand

- `wviewer::ctx_free <token>` (new): would the editor give this Waveforms window its
  context now? 1 when its window is the current one already, or when the window that is
  current is not busy; 0 otherwise. It reads the current window's path and its busy count
  (`xschem get current_win_path`, `xschem get semaphore`) and switches nothing.
- `wviewer::configure_apply`: after its own early ways out (the window gone, no size yet,
  the size already filled), it asks `wviewer::ctx_free`. While the answer is no it does
  nothing to the window, raises and says nothing, leaves the size last filled as it is,
  and notes the window as owing its re-fit (`refit_owed`). No timer and no call of any
  kind is left behind. The note goes with the window (`wviewer::forget`).
- The debt is paid in two ways, and in no other:
  1. by the window's next `<Configure>`, through the same call as any resize;
  2. by `wviewer::refit_pay` (new), bound after the engine's own handling to `<Enter>`,
     `<Motion>` and `<KeyPress>` of the plot's canvas. It pays only when the Waveforms
     window IS the editor's current window at that event, and not while a button is
     held. The engine makes the window current when the pointer comes onto its canvas
     with nothing busy (`handle_window_switching()`, `src/callback.c`; a click on the
     window arrives as such an `<Enter>` where the window manager takes the click), so
     the paid re-fit switches nothing the engine had not switched itself.

**Why nothing runs by itself.** A re-fit leaves the Waveforms window the editor's current
one (`wviewer::with_edit` does not go back, by its own note). A first cut of this issue
let the refused re-fit ask again on a timer. The timer came due at the event loop's next
turn after the question was answered, inside whatever the answer had started: in a replay
with a question in its middle, the lines after the question (a new window, a wire, a
save) then landed in another window than without the resize. So no form of "wait and
then act" is built, and the re-fit is not made to hand the context back either.

With nothing busy the call goes straight on: one resize is one regeneration at the next
idle moment, as before (row `C1`). No line is written to the session log.

## The family: where a Waveforms window acts by itself

| place | takes the editor's context | meets a busy window | before | now |
|---|---|---|---|---|
| `<Configure>` > `wviewer::configure_apply` > `wviewer::capture_live_view_state` | yes | yes | the fold of the live state dropped unsaid | owed, made with the re-fit (this issue) |
| the same > `wviewer::live_axes` (`wviewer::view_take`) | yes | yes | the kept view dropped unsaid | owed, made with the re-fit (this issue) |
| the same > `wviewer::regenerate` (`wviewer::with_edit`) | yes | yes | Tk's error box, the plot not re-fitted | owed (this issue) |
| a run's end > `ase::ui::auto_plot_idle` (a timer) > `ase::ui::auto_plot` | yes | yes (a run that ends while a question waits) | measured: no box and no sentence; the editor refuses the context each time it is asked and the plot of that run is not made | as before (Open 1) |
| the engine's `<Expose>` of the plot's canvas | yes | yes | owed and paid when the window is free (issue 1924, `windows_redraw_owed()`) | as before |
| `<ButtonRelease>` > `wviewer::readout_refresh` (`wviewer::enter_ctx`) | yes | not under a question's grab (no button reaches the window) | a refusal leaves one readout as it was | as before |
| `<FocusIn>` > `wviewer::retitle`, `<Motion>` > `wviewer::status_refresh` | no | — | — | — |
| the timers `wviewer::uncover`, `wviewer::zero_flush`, `wviewer::fsz_expire`, `wviewer::fsz_recheck`, `wviewer::browser_sea_tip_watch`, `wviewer::browser_sea_tip_show`, `wviewer::browser_sash` | no | — | — | — |

## Limits

- **The plot stays at the old size until the designer's hand comes to the window**: the
  pointer onto the plot, or a resize. Nothing says that it is owed.
- **When the question's box goes, the plot can get an `<Enter>`** (the pointer was resting
  on the plot under the box). By hand the re-fit is paid there, after the answer's own
  work is done (the file written, the window closed), and the Waveforms window is then
  the editor's current one, as it is at that event before this issue. In a replay that
  `<Enter>` is asked while the window is still busy or while a window is being opened:
  the engine makes no window current then, the payment finds another window current
  and pays nothing, and the plot stays at the old size to the log's end.
- The engine does not make a window current by a motion inside it. A debt left standing
  with the pointer on the plot stands until the pointer leaves the plot and comes back,
  a key is typed in the window, the window is clicked, or it is resized.
- A hand that comes while the schematic window is still busy pays nothing (the editor
  gives the window no context then either); the debt stands.

## Rows

`tests/headless/test_wave_relayout_waits_2362.tcl`. `F1`, `F2`: the question's answers, and
that asking switches and marks nothing (both arms). With a display, each in a second
xschem with its own session log, bench and stand-in simulator: `R1` a log with a question
in its middle, the window resized under the box, `No` by a real click, then a new window,
a wire and a save, each line landing where it lands with no resize; `A1`, `A2` a replay
that ends at the quit's question; `B1` the question up and the window resized meanwhile;
`N1` nothing is paid by itself; `P1` the pointer pays; `C1` nothing busy; `M1`, `M1a` two
resizes under a busy window are one debt, a pointer that comes meanwhile pays nothing, the
next resize pays; `D1` a window closed while it owes; `W1` the payment asked through the
plot's binding while another window is current and nothing is busy pays nothing and
leaves that window current, and pays once when the Waveforms window is current; `K1` a
key in the plot pays; `H1` nothing is paid while a button is held, the next motion
without it pays.

## Open

1. A run that ends while a question of the schematic window waits: its plot into an open
   Waveforms window is not made, and nothing says so (the table's fourth line; measured
   with a held stand-in simulator let go while `Ask Save` was up, the receipt has the
   counts). Plot again by hand. It is older than issue 2078: before that issue's busy
   mark `ask_save` raised the same count itself, so the window was busy under the
   question then too. Not built here.
2. A re-fit leaves the Waveforms window the editor's current one (`wviewer::with_edit`
   does not go back, by its own note). Not changed here; since no re-fit runs by itself
   after a refusal any more, it happens only where a resize or the pointer on the window
   brings it, as before this issue.
3. The busy mark itself (issue 2078), issue 1947's sentences, issue 1765's rule and issue
   2232's Open 3 are as they were.
