# 1908 — Direct Plot: a pick taken back, then Esc, adds an empty strip to the Waveform Viewer

**STAMP:** `v1 claim=fixed tree=2812f3cfe stamped=2026-12-05 fix=taken open=0`
The user, 2026-12-04: "The other issue I found here - do Ctrl-4 in a linked schematic,
select a signal, click again to take-back, press ESC - you get an empty strip added in
Waveform Viewer".

## Where the strip came from

Reproduced on the tree before the change with a session whose viewer is not open: Ctrl-4,
a click on a net, a click on it again, ESC, and the Waveform Viewer comes up showing one
empty strip. The mode's end (`ase::ui::sod_end`) handed the plot step
(`ase::ui::dp_finish`) the queue whatever it held, and the plot step opens and raises the
viewer and reads the results before it looks at the queue. A viewer that is opened starts
with one blank strip (`wviewer::open`), so with nothing to plot that strip is all the
window shows. ESC with nothing ever clicked did the same. With a viewer already open no
strip was added, but the window was raised and the results were read again.

The same family, measured on that tree: a plot whose every net the viewer refuses (the
result does not hold it) left the viewer it had opened with its blank strip, and under
multi-plot left one empty strip for each refused net in a viewer that was open, as an
undo step.

## What is built

- **Nothing picked**: `ase::ui::sod_end` does not ask the plot step. The viewer is not
  opened, not raised and not read; one sentence says so and names the cure
  (`ase::ui::dp_nothing_words`); the highlights set aside at entry come back (issue 1906).
  This holds for a pick taken back by a click, for a rectangle that took back everything
  (issue 1907) and for ESC with nothing clicked.
- **Nets picked and none drawn** (`ase::ui::dp_finish` answers 0 after the viewer was
  opened): the strips the plot made for its nets are taken out again and the plot is no
  undo step (`wviewer::plot_undo_back`, which puts the snapshot of
  `wviewer::plot_undo_open` back and restores both stacks), and a viewer the plot step
  itself opened is closed again with one sentence (`ase::ui::dp_opened_close`). The two
  endings: the viewer refused every net, and a file picked in Results > Select gave
  nothing to read. A viewer that was open stays open.
- **Operating-point results**: the plot step answers before it opens the viewer, as it
  did.

## The sibling: a PARTLY refused plot under multi-plot (cured by the close of the stage)

Measured on the tree before the change and on the first cut of it: under multi-plot a
plot of which SOME nets are refused left one empty strip for each refused net, beside the
strips that drew. A rectangle over several nets of which the run saved only some makes
that an everyday case, and the picture is the user's complaint, an empty strip. The cause
was not Direct Plot's: `wviewer::plot_signals`, the landing code Direct Plot, the Signal
Browser and the Calculator share, has `wviewer::plot_sites` make one strip per signal
before it knows whether the signal is taken.

- **A call leaves no strip it made without a trace** (`wviewer::plot_signals`):
  `wviewer::plot_sites` now answers which strips it made (`made`), and after the signals
  were tried the ones that still hold no trace are taken out of the model again, some of
  them or all of them. The target and the bold traces follow the strips that stay; a
  target that had moved onto a strip taken out (single-plot's landing strip) goes back to
  where the call found it. One rebuild, with the view read before the model changes. A
  strip that was there before the call stays, empty or not.
- **A refused plot keeps the viewer's bold traces** (`wviewer::plot_undo_open` notes the
  set, `wviewer::plot_undo_back` puts it back with the strips): the first cut dropped
  them whenever it took a refused plot's strips out.
- **The ASE-L window closed while the mode is up** (`ase::ui::sod_end`, when
  `ase::session_exists` answers 0): the plot step is not asked. It used to say
  "N trace(s) queued" and then "cannot open the waveform viewer"; with nothing picked
  the sentence advised clicking a net in a session that is gone. One sentence now says
  that the queued traces were not plotted because the window was closed, and what to do
  (`ase::ui::dp_gone_words`); the highlights set aside at entry come back.

## Rows

`tests/headless/test_sod_rect_toggle_1907.tcl`: E1 and E2 (the mode's end with nothing
picked does not ask the plot step, and with a net picked asks it once; both arms), V1
(the user's steps with a real ESC, the same after a rectangle, and with nothing clicked:
no viewer window), V2 (a viewer that shows a strip, with a newer result on disk: strips,
every trace whole, tabs, undo history and the graphs on the canvas as they were), V3
(every net refused, no viewer open: the window is closed again, the highlights come
back), V4 (every net refused under multi-plot: no strip, no undo step), V5 (a picked
file that gives nothing to read). Row P2 of `test_sod_colours_1906` was rewritten: the
plot step is no longer asked with an empty queue.

Added by the close of the stage, same suite: V6 (a partly refused plot under multi-plot
by the real gesture: no empty strip, ONE undo step, `u` takes away exactly what the plot
added), V7 (the shared landing code called as the Signal Browser and the Calculator call
it: a partly refused batch, a wholly refused one, an empty strip of the user's that
stays; the target and the bold trace follow), V8 (a partly refused plot under single-plot
keeps what it drew and is one undo step), V9a (single-plot: the landing strip made for a
refused batch goes and the target is back), V9 (a refused plot that had moved the target
puts it back and keeps the bold trace), V4 (now also reads the bold trace), V5b (a
script's call with nothing to plot and an unreadable picked file leaves the viewer it
opened), E3 (the session gone: one sentence, the plot step not asked; both arms).

## Limits

- The read the plot step makes before a refusal stands: after a new run the waveforms
  shown are kept on the earlier run, as the read's own sentence says (issue 1780).
- `ase::ui::dp_finish` called by a script with an empty queue still raises the viewer and
  reads the results, as its header says. No gesture reaches that any more; rows of
  `test_wave_overlay_latest_1780`, `test_ase_replace_keeps_1765` and
  `test_ase_plot_outputs` use that call as the plot's read.
- An empty strip that was there before the plot stays when the net sent to it is
  refused. Under multi-plot the first net of a batch takes an empty strip if there is
  one (the blank strip a tab starts with, a strip the user added); when that net is
  refused and another draws, the old empty strip stands beside the new one. Measured: a
  tab with its one blank strip, a plot of NV, NW (refused) and A, shows v(a) and the
  blank strip, where it showed two empty strips more before.
- The strip a new tab, a new subwindow or a Replace starts with is made before the
  landing (`wviewer::dest_prepare`) and stays when the signal sent to it is refused: the
  Signal Browser's and the Calculator's "plot to a new subwindow" of a signal the data
  does not hold still leaves that subwindow with its one empty strip. Direct Plot always
  appends and does not come there.

## Open

Nothing. The three decisions that stood here were ruled on 2026-12-05.

## The user's rulings of 2026-12-05

Entered on the rulings page (https://claude.ai/artifact/AG2pnXSP6Mm7duD1yeTiap):

1. Ctrl-4, then Esc with nothing picked: "Leave the viewer alone", as built. The other
   choice was to bring the viewer to the front and add nothing.
2. A viewer that Direct Plot opened for nets that could not be plotted is closed again: as
   built.
3. An empty strip that was there before a plot: "Leave it". A plot never touches a strip it
   did not make, so the first limit above stands by this ruling. The other choice was to
   fill it with the first net that draws.

The look for this issue is the second card named in issue 1907's rulings, and is paid.
