# 2270 — Waveform Viewer: the strip a delete emptied goes on showing its X after `u` takes back a later plot

**STAMP:** `v1 claim=fixed tree=c81bc62c2 stamped=2026-12-13 fix=taken open=1`

Item H of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
one open card of the second batch, built with its recommendation under the user's words of
10 December 2026 ("just go with your recommendation for all"):
`waveforms-window-an-emptied-strip-reads-0-to-10u-after-u-takes-back-a-later-plot`, option
`build` ("Repair it: the emptied strip goes on showing the X it showed"). A fault of issue
2221's own work, found at the rehearsal of its look card (rehearser a, F1). Receipt:
`doc/claude/left_1915_batch/receipts/R14-H-fix.md`. Suite:
`tests/headless/test_wave_emptied_undo_plot_2270.tcl`.

## What a designer did and saw

A run is plotted in the Waveforms window, one strip per output. A waveform is clicked and
the Delete key pressed: its strip stays, empty, and goes on showing the X and Y it showed
(issue 2221). The bench is run again, and the run plots into that strip again. A click on
an empty place of a plot, then `u`.

`u` took the run's plot back, so the strip was empty again, and it read X 0 to 10u beside
strips on the run's range. Nothing was lost, and a second `u` gave the deleted waveform
back whole; but a strip on another X than its neighbours reads as a fault of the plot.
Before issue 2221 the strip read the run's range there.

Measured in the user's form on a private display with openbox (the bandgap bench of the
test library started with its `run.sh`, Tools > `Launch ASE-L`, Session > `Load State`, a
copy of the user's settings; 1920x1080): Netlist and Run plots seven strips, each on X 0
to 200u. The second strip's waveform is clicked and deleted: the strip stays, on X 0 to
200u. A second Netlist and Run plots into it again. A click on an empty place of the
first strip's plot, `u`: on the code before this issue the second strip read X 0 to 10u,
Y 0 to 2, beside six strips on 0 to 200u, and `f` and Ctrl-R left it there. On this code
it reads X 0 to 200u, Y 0 to 2 (the same at 1366x768).

The cause: since issue 2221 the X of an emptied strip is carried on screen from one
rebuild to the next and stored nowhere (`wviewer::emptied_carry_x`). The step that `u`
takes holds the strip as it was before the plot: no waveform, no X. The screen holds a
strip with a waveform, and a strip with a waveform hands an empty one nothing
(`wviewer::view_map`). So the rebuild had no X for the strip and drew it on the window of
a strip that never held a waveform. Before issue 2221 the delete had written the X into
the strip, and the step held it.

## What it does now

After `u` of a later plot the emptied strip is empty again and shows the X it showed when
the delete emptied it. The cure sits where every step of the history passes
(`wviewer::state_apply`), so it holds for any step that brings the strip back emptied
while the screen holds a waveform in its place. Measured beside the card's steps: `U`
that empties the strip again after two `u` (it read 0 to 10u too), and the same steps
with the first strip emptied, under Shared X, with the strip on Log X, with a second tab
opened in between, and after Shared X was ticked and unticked.

How: the delete notes the X the strip showed in the strip itself, under the key
`xemptied`, beside the Y it holds there (`wviewer::emptied_note_x`, in
`wviewer::delete_items`). The note is not a range of the strip: nothing is drawn from it,
Shared X hands it to no strip, and the strips that hold a waveform are as automatic as
before. A step of the history that brings a strip back emptied, for which neither the
screen nor the step's own view names an X, shows the note's X
(`wviewer::emptied_back_x`, in `wviewer::state_apply`). The note leaves a strip as soon
as a waveform is in it (`wviewer::emptied_note_tidy`, at every write of the model in
`wviewer::set_graphs`), so it never speaks for an earlier delete.

What the strip shows while it is empty is as it was (the X carried on screen, a zoom made
after the delete included), and so is its Y: after `u` of a run's plot the strip reads
Y 0 to 2, as before issue 2221 and after it.

One key further on after that `u`, measured: `U` gives the plot back as it was seen; `u`
again empties the strip on the same X; `f` leaves every strip where it is and stores
nothing; a longer run read with Ctrl-R shows whole in the strips that hold a waveform
while the emptied strip stays on the X it showed (as after a delete alone, issue 2221); a
new run plots into the strip again; `Save State` and `Load State`, or another result from
the results bar, bring the strip back on that X (issue 2271).

It is the same number of undo steps and the same lines of the session log as before.

## Limits

- **The X given back at `u` is the delete's, whatever the strip showed just before the
  plot.** With a zoom made between the delete and the plot, the emptied strip shows after
  `u` the X it had when the delete emptied it, and the strips that hold a waveform keep
  the zoom (with Shared X off; under Shared X the strip follows the first strip, on the
  zoom). Before this issue the strip read 0 to 10u there; before issue 2221 every strip
  went back to the X of the delete there. The same where the strip showed something
  else before the plot: an X typed for it in Graph > `Axes...` and blanked again leaves
  the empty strip on 0 to 10u, and after a later plot and `u` it reads the X of the
  delete (measured by the second reader in the user's form). Open 1.
- **`u` of anything else leaves an emptied strip on what it shows**, a zoom made after the
  delete included: the note is asked only where the screen has no X for the strip.
- **No state file holds the key `xemptied`.** The note belongs to the session that made
  the delete: it is taken off every strip where a state leaves the viewer and where one
  comes in (`wviewer::state_note_off`; issue 2271 has what was measured on the file). So
  after Session > `Load State`, or in a fresh xschem, an emptied strip has no note, and
  `u` of a later plot leaves it as before this issue until a delete of that session
  empties a strip. A state saved before this issue holds no key and reads as it did.
- **The note speaks in the X kind the strip had at the delete** (linear, or Log X). A strip
  whose X is turned to Log or back while it is empty takes nothing from its note: `u` of
  a later plot then leaves it as before this issue, and a door writes the X on screen
  (issue 2271). Not driven on a display; row `H2270-A8` holds the rule.
- The strip's Y is untouched by this issue (issue 1945, Open 5, is the user's question).
- A move and a split are untouched (issue 2221, Open 1): they store the window every strip
  shows, the emptied strip's too, and their step holds its own view.

## Open

1. **A zoom made between the delete and the later plot, then `u`.** Built: the emptied
   strip shows the X it had at the delete (what it showed in that strip before issue
   2221). The other option: it shows what it showed right before the plot (the zoom, with
   its neighbours); that needs every step to hold what an emptied strip shows when the
   step is taken. Not built: it is a choice of what an emptied strip shows, which is the
   user's question on issue 1945.

## How it is checked

`tests/headless/test_wave_emptied_undo_plot_2270.tcl`, registered for both arms. Without a
display: the four helpers (the note written, read, tidied, handed to a rebuild; a strip
on Log X) and where the viewer's code calls them. On a display: the card's steps with a run's plot (`u`: the strip empty on the run's range; a
second `u`: the deleted waveform back), the same with the first strip emptied and a
right-button box drawn in it then, with the strip on Log X, and under Shared X with the emptied strip second and
first; one key further on (`U`, `u`, `f`, a longer run read with Ctrl-R, a new run, the
redo of the delete itself); `u` of something else; a zoom between the delete and the
plot; the note as it comes and goes; the walk of `u` and `U`. With the session log on:
the delete, `u` and `U` given again from the log end on the session's picture; the
card's own road given again (the delete, a later run's plot, a click, `u`: the run and
the `u` of its plot are comments in the log, so the live lines are the delete and the
click, and they end on the emptied strip on the X of the delete, which is what the
session itself now ends on: row `H2270-L3`); a door of issue 2271 given again (the
delete, a box drawn in the emptied strip, the same result from the results bar: row
`H2270-L4`). Each row that names a "before" was seen red on the code before this issue.

The keys of these rows go through `ms_keyu` of `tests/headless/wave_xy_lib.tcl`, which
gives the plot the keyboard first (`ms_focus`). After a run's plot the product keeps the
keyboard where it was (`ase::ui::kbd_back`, issue 2121), so the helper gives the sign a
click on the window gives before it takes the keyboard; rows `H2270-W1` to `H2270-W3`
hold that (a tick of that watch put between the helper's answer and the key, its
control without the sign, and a `u` right after a run's plot). The why is in
`doc/claude/TEST_LESSONS.md` §3 and in the receipt
`doc/claude/left_1915_batch/receipts/R14-H-fix.md`.
