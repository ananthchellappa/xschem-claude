# 2271 — Waveform Viewer: a zoom made after a delete emptied a strip is dropped when another result is shown and in a saved state

**STAMP:** `v1 claim=fixed tree=c81bc62c2 stamped=2026-12-13 fix=taken open=1`

Item H of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
thing (3) of the card `four-side-findings-for-the-third-batch`, a decision the driver took
on the round's live page of decisions (12 December 2026, under the user's words of 11
December: "keep following your recommendation on any decision point"); the user can
overrule it. A fault of issue 2221's own work, found by its second closing read (M1).
Receipt: `doc/claude/left_1915_batch/receipts/R14-H-fix.md`. Suite:
`tests/headless/test_wave_emptied_zoom_door_2271.tcl`.

## What a designer did and saw

A run is plotted, one strip per output. A waveform is deleted so that its strip is empty.
A right-button box is drawn in a plot: every strip is on the box. Then another result, or
the same one, is shown from the results bar; or Session > `Save State` and `Load State`.

These doors rebuild the window from what is stored, and a zoom made with the mouse is not
stored: every strip that holds a waveform comes back on the run's range. The emptied
strip came back on the box, and was held there from then on. Under Shared X every strip
of its sub-window stayed on the box with it, a later, longer run included; the box went
into the state file. `f` freed the strips that hold a waveform and not the emptied one.

Measured in the user's form on a private display with openbox (the bandgap bench of the
test library started with its `run.sh`, Tools > `Launch ASE-L`, Session > `Load State`, a
copy of the user's settings; 1920x1080), Shared X ticked: seven strips on X 0 to 200u,
the second strip's waveform deleted, a right-button box in the first strip (every strip
on about 67u to 133u), then the same result shown from the results bar. On the code
before this issue every strip stayed on the box, and the box was stored in the first
strip and in the emptied one. On this code every strip shows 0 to 200u, and that is what
is stored in the two.

The cause: the X of an emptied strip is carried on screen and stored nowhere (issue
2221). At these doors the viewer writes an X for the strip, so that it does not come up
on the window of a strip that never held a waveform (`wviewer::emptied_x_held`); the only
X at hand was the one on screen at the door, the zoom.

## What it does now

At these doors the emptied strip is written with the X it had when the delete emptied it:
the note the delete leaves in the strip (issue 2270, `wviewer::emptied_note_x`; read by
`wviewer::emptied_x_held`). A zoom made after the delete is dropped at the door in the
emptied strip as in every other, and under Shared X the strips of the sub-window come
back on the X of the delete, as they did before issue 2221.

The doors, as issue 2221 names them: another result, or the same one, shown from the
results bar (`wviewer::rawbar_load`), `wviewer::display_raw`, Session > `Save State` and
`Load State`, and the window closed and its state restored (`wviewer::snapshot`,
`wviewer::restore`); a tab that is not in view when the state is saved
(`wviewer::tabs_serialize`).

One key further on after the door, measured: `u` takes the box back and `U` gives its
step again, and with the zoom dropped at the door the strips stay on the run's range
both times (before, `U` put them back on the box); two more `u` give the deleted
waveform back with nothing stored. With Shared X off, `f` and then a longer run read
with Ctrl-R show the run whole in the strips that hold a waveform, and the emptied strip
stays on the X of the delete, held there.

Saving a state still changes nothing in the window: the zoom stays on screen, and the
note stays in the strip of the window.

**No state file holds the note.** The key `xemptied` is taken off every strip where a
state leaves the viewer (`wviewer::state_note_off`, asked by `wviewer::snapshot` for the
strips of the tab in view, of every other tab, and of a state that is handed on with its
window closed), and where a state comes in (`wviewer::restore`): a state file that holds
the key is read without it. Measured on the file on disk after Session > `Save State`,
for an emptied strip that names an X of its own at the save and is therefore passed by
at the door (`wviewer::emptied_x_held` writes an X only into a strip that names none):
an X typed for it in Graph > `Axes...`, Log X ticked for it, an X stored by a pan with
the key Right, an X stored by the strip moved to the top. In each of the four the first
cut of this issue wrote the word `xemptied` into the file once (found by its second
reader: in the user's form the file read `... x1 50e-6 x2 100e-6 ... xemptied {0 0.0002}`,
and loaded in a fresh xschem the note decided what the strip showed after `u` of a later
plot); now the file holds it in none of them, and the window's own strip keeps its note.

## Limits

- **After one of these doors the emptied strip's X is held**, as issue 2221's Limits say
  ("The doors that carry nothing"): on the X of the delete now, never on a later zoom.
  With Shared X on, the strips of its sub-window are held on it and a later, longer run
  is cut there until `f` or Graph > `Axes...`; that is as before issue 2221 and is not
  changed here.
- **A zoom made BEFORE the delete** is the X the strip had when it was emptied: the
  emptied strip comes back on it at these doors, as before this issue (and the strips
  that hold a waveform drop it, as they always did).
- A strip whose X was turned to Log or back while it is empty takes nothing from its note
  (issue 2270, Limits): the door writes the X on screen, as before this issue.
- A strip emptied by a build before this issue, in a state saved then, holds its X in the
  state and reads as it did. Where a strip holds no note (none is known), the door writes
  the X on screen, as before.
- **Under Shared X, a door, then `f`, then another door or a longer run read with
  Ctrl-R: the emptied strip reads X 0 to 10u** when it is not the first strip of its
  sub-window. `f` frees the first strip; the X stored for the emptied strip is then read
  by nobody (under Shared X a strip is drawn on the first strip's X), and the next
  rebuild from what is stored draws the empty strip on the window of a strip that never
  held a waveform. Measured the same on the code before issue 2221, on the code before
  this issue and on this one (the delete's X stored now where the box's was). With
  Shared X off, or without the `f`, or without the door, it does not happen. Not cured
  here: Open 1.
- **A state file written with the note** (by the first cut of this issue; none is known
  outside a reader's scratch folder) is read with the note dropped: the strip comes up on
  the X the file gives it, and a `u` of a later plot in that session then leaves the
  emptied strip as it did before issue 2270 (it has no note of an earlier session).
  Saved again, with its window opened or not, the file holds no note.
- The other Limits of issue 2221 about these doors stand as they are: a door taken after
  a longer run, `Save State` while a command of the schematic window is under way, log
  and linear strips mixed under Shared X.

## Open

1. **Under Shared X an emptied strip that is not the first of its sub-window comes up on
   X 0 to 10u** at the next rebuild from what is stored (another door, a longer run read
   with Ctrl-R) once a door stored its X and `f` freed the first strip. Older than issue
   2221 and not changed by this issue. The rebuilds are the doors and
   `wviewer::reload`. A cure has to say what a strip with no waveform shows under Shared
   X while the first strip of its sub-window is automatic (today the window of a strip
   that never held a waveform; the other answer is the first strip's X): that is the
   open question of what an emptied strip shows (issue 1945), and it is the user's.
   (Measured again for issue 2279, 2026-12-13. The condition is that the emptied strip
   is the ONLY strip that stores an X: a pan stores its X in every strip, and it was `f`
   after it that freed the others and left the emptied strip alone with one; the results
   bar, a saved state loaded or the tick of Shared X then drew it on 0 to 10u.
   BUILT in issue 2279's repair pass, 2026-12-13, as the driver's choice under the
   user's delegation: under Shared X a strip a delete emptied reads the X the other
   strips of its sub-window read, at every door, and `f` frees an X it stored. It no
   longer comes up on 0 to 10u; the table of doors is issue 2279, Open 1.)

## How it is checked

`tests/headless/test_wave_emptied_zoom_door_2271.tcl`, registered for both arms. Without a
display: `wviewer::emptied_x_held` with a note (the note's X is written, the note taken
off; under Shared X the first strip takes it too) and without one (the X on screen, as
before), and who is passed by. On a display: each of the five doors with Shared X off, on
with the third strip emptied, and on with the first strip emptied: a box after the
delete, the door, every strip on the run's range and the X stored for the emptied strip;
what `Save State` writes and that it leaves the window to the letter; a tab not in view
at `Save State`; the controls (no strip emptied; a zoom before the delete); one key
further on (`f` and a longer run read with Ctrl-R; `u` and `U`); the state FILE on disk
read for the word `xemptied` in the four cases above (row `H2271-S1`), and a file
written with the key read back, with its window opened and not (row `H2271-S2`). A
replay of the session log over one of these doors is row `H2270-L4` of
`tests/headless/test_wave_emptied_undo_plot_2270.tcl`.
