# 2210 — A Direct Plot agrees with the plot button and Ctrl-R on a result noted `noise`, and a Direct Plot of nets that a noise result refuses leaves the Waveform Viewer as it was

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=5`

Item W of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card
of the batch's decision page, answered by the user on 2026-12-10 with its recommendation
(`the-doors-disagree-on-a-saved-result-noted-noise-and-a-refused-direct-plot-moves-the-viewer`,
option `build`: "Build the first two, and look into the third by hand first"; first written down
as two defect cards of issue 2148, its Limits). Receipt:
`doc/claude/left_1915_batch/receipts/R12-W-fix.md`; probes and logs in `/home/analog/gbs15/R13/W/`.

## What a user did and saw

1. **The doors disagreed.** A bench with a DC sweep ticked beside noise; a run that showed the
   noise spectra was saved (Results > `Save…`, `nzs`); the Plot of the spectrum's row was then
   unticked, so the session's own plot shows the sweep. With `nzs` picked in Results > `Select…`
   (the list names it `noise`; its file holds the sweep too) the plot button and Ctrl-R read
   noise (`wviewer: reloaded nzs (noise)`), and a Direct Plot of the net `out` read the same file
   as the sweep and drew the net from it, with no word. The same with the last run picked as its
   `(noise)` row.
2. **A refused Direct Plot moved the viewer first.** With a saved sweep in view and the pick put
   back on the last run, whose plot is noise, a Direct Plot of two nets read the last run's noise
   result: the sweep's traces lost their curves (`Direct Plot: the result read is of another
   analysis, so 1 trace kept on an earlier run shows it again.`, `ase: no curve for 'o' (v(out)):
   …`), and only then came the refusal, which asks for another result in view. Right after
   Results > `Select…` of a noise result the same happened though the data in view was already
   that result: the strips still showed the sweep's traces, and the read took their curves.

## What it does now

1. **A result noted `noise` whose file holds a spectrum is read as noise by a Direct Plot**, as
   the plot button and Ctrl-R read it: one question, `ase::ui::noted_noise_held`, asked by all
   three (`ase::ui::auto_plot`, `ase::ui::reload_source`, and now `ase::ui::dp_finish`). A net is
   then refused, with the sentence the user kept in issue 2067, word for word, and the Direct
   Plot's ending: `ase: cannot plot 'v(out)': unknown token 'v(out)' (not an operator/function,
   number or raw variable); 'v(out)' is not in a noise result, which holds noise spectra and no
   nets or currents: the row needs a result of another analysis in view (select a result of
   another analysis in Results > Select… and press ~); then make the Direct Plot again`. A
   spectrum (`onoise_spectrum`) picked the same way is drawn from the noise result.
2. **A Direct Plot of nets that a noise result refuses is refused before anything is read**
   (`ase::ui::dp_noise_unread`, asked by `ase::ui::dp_finish` before its read). The lines are the
   ones it said after the read, byte for byte (the viewer's own validator, `wviewer::validate_rpn`,
   asked with the vectors of the file's noise spectra; `ase::ui::dp_noise_words` for the cause
   and the cure); nothing else is said, the strips, the data in view and the undo steps are as
   they were. Over the run's own noise result the line is the one of issue 2148: `… the DC sweep
   ticked beside noise is shown when no row that names a noise spectrum is ticked Plot (untick
   the Plot of those rows and run); then make the Direct Plot again`.
3. **Everything else reads first, as before**: a plot of which one signal draws (a spectrum beside
   a net: the spectrum lands, the net is refused after the read with the same line); a signal
   refused for another reason (a noise name the result does not hold, a function, an
   expression); a result of another analysis; a result with a digital database beside it; a
   viewer that shows no data yet (it is opened, and closed again, by the plot); a net that
   another database the viewer holds answers.

## Rows

`tests/headless/test_dp_noted_noise_agrees_2210.tcl`, in both lists of
`tests/run_regression.tcl`. Groups: `W2210-A` (both arms: the question answers nothing outside
its one case; without a display nothing is raised), `W2210-1` and `W2210-2` (a saved result
noted `noise`, and the last run noted `noise`: the refusal with the kept sentence, the viewer
as it was; Ctrl-R and the plot button read noise; with another result in view the refusal
before the read is the same lines byte for byte; a spectrum is drawn), `W2210-3` (a saved sweep
in view and the last run read as noise: the lines, nothing else said, the viewer and the undo
steps as they were; one signal that draws: the read is made; a net picked twice is one line),
`W2210-4` (a result noted as another analysis is read as noted, a net that a result of another
analysis does not hold is refused after the read: both as before), `W2210-5` (the lines before
the read are the lines after it, byte for byte: the same press with the question taken out,
over the run's own noise result, a saved one selected and a file picked by path), and from the
repair pass: the last row of `W2210-3` (a short form an earlier door left goes from both status
places at a Direct Plot refused before the read) and `W2210-6` (the selected result out of
reach, the last run a noise run, a net: the read is made, issue 2188's sentence, the mark, the
title, and issue 2236's short form in both places).

Red on the code before (this copy's binary with the Tcl of the commit before, display arm): the
first row of `W2210-1` and of `W2210-2` (the Direct Plot answered 1 and said nothing), their
rows `…WITH ANOTHER RESULT IN VIEW` and their spectrum rows (refused: the result was read as the
sweep), the first row of `W2210-3` (the data in view changed and two more lines were said), and
the rows of `W2210-A`. The other rows pin what was so. The suite as it stands, on the built
code before the item (`/home/analog/g12t`'s binary and Tcl, display arm): the nine, the group
`W2210-5` aborted (`can't rename "::ase::ui::dp_noise_unread"`: there is no such question
there), the last row of `W2210-3` (the row lost the word, the line over the status bar kept it)
and the second row of `W2210-6` (no short form existed); the first row of `W2210-6` is green
there and was red on the code handed back first, with the last row of `W2210-3` and the second
of `W2210-6`.

## Limits

- **Only a noise result is refused before the read.** A Direct Plot of a net that a result of
  another analysis does not hold (a saved transient in view, the last run's AC read, a net the AC
  result lacks) still reads first and is refused after (Open 2).
- **Where the selected result is out of reach the question before the read is not asked** (the
  repair pass): the Direct Plot reads the last run in its place, as it did before this issue,
  and says so in the sentence of issue 2188, with the mark, the title and the short form of
  issue 2236; then the net is refused. The viewer moves in that cell, as it did.
- **Nothing in view changes at a refusal before the read** but this: a short form that an
  earlier door left over the ASE-L status bar and on the Waveforms window's row (`Nothing
  plotted: …`) goes from both (the repair pass; issue 2236's stays while its result is still
  not read). The refusal itself was said in the Command window alone, which other windows may
  cover (Open 6). Since issue 2276 the Direct Plot's own short form, `Direct Plot: nothing
  plotted; see the Command window`, stands in both places, in the earlier one's place.
- **Where another database in the viewer answers the net** (a file loaded by hand in the
  viewer, a digital database of the run) the plot goes on as before: the read is made and the
  net is drawn from that database.
- **The refusal names the signal as it was picked.** After a read a current that the result
  holds under another spelling is first given that spelling; a noise result holds no current,
  so the two cannot differ there.
- **A Direct Plot refused before the read does not bring the Waveforms window forward**; the
  code before brought it forward at that press (it read first). Seen in one rehearsal in the
  user's form, Before and After; no row holds it.
- **A click on a net's label in Results > `Direct Plot`** (the card's third thing) is not built
  and was not driven by hand (Open 4).

## Open

1. **CONFIRM: the last run noted `noise` is read as noted too.** The card names a saved result;
   the question the plot button and Ctrl-R ask (`ase::ui::noted_noise_held`) makes no difference
   between the two, and the last run picked as its `(noise)` row disagreed in the same way
   (measured: the Direct Plot drew the net from the sweep). The alternative: a saved result only.
2. **OPEN, not built: a refused Direct Plot over a result of ANOTHER analysis still reads
   first.** The card measured noise. The same order (read, then refuse) holds for any net the
   result read does not hold; the cure there needs each analysis' vectors before the read, the
   repair of a current's spelling and the digital databases beside the result. Recommended:
   build it when it is met; a noise result is where every net is refused. Driven by the second
   reader: a saved noise result in view, the last run picked as `dc`, a Direct Plot of a net it
   lacks: the viewer is moved, then the refusal, the same before and after this issue. And a
   signal of two words (a script or a replay makes one, a click does not) over a result noted
   `noise` whose file holds the sweep: it was drawn from the sweep; it is now read as noise (the
   kept trace loses its curve) and refused after the read.
3. **CONFIRM: also refused before the read where the data in view is already the noise result.**
   After Results > `Select…` the strips still show the traces of the result before, and the read
   took their curves (measured); so the refusal reads nothing there either. The alternative: a
   read wherever the data in view is that result (the strips then follow it before the refusal).
4. **OPEN, not built, to look at by hand: a click on a net's LABEL in Results > `Direct Plot`.**
   Read in the code, not driven: a click is first asked for a device pin within reach of the
   arrow (`ase::ui::sod_terminal_at`), where a device's pin and a label's pin point at one place
   tie in the device's favour; then for the net under it (`ase::ui::sod_net_at`), which answers
   for a wire and for what `xschem flylines at` resolves, and answers nothing for the body of a
   label's symbol: the click then gets `ase: nothing to queue there — click a wire or a net label
   for a voltage, …`, whose own cure it had just followed. Both were seen by generated clicks
   only. The pick's pin rule is issue 2162's ground (Open 8 there). Driven since by the second
   reader on the bench `test_ac`, ten label instances, generated clicks with a pointer place
   and a time, the same before and after this issue: a click on a label's TEXT queued the
   net's voltage ten times of ten (`nothing to queue there` was not seen); a click on a label's
   PIN POINT queued the net five times and was taken for a device's pin on the same point five
   times (a gate's terminal current, a source's current). So the second half is the pin rule;
   the first half was not reproduced at the text.
5. **CONFIRM: a plot with one signal that draws reads as before**, so a net beside a spectrum
   still moves the viewer to the noise result (the spectrum is drawn there) and is refused after.
6. **OPEN, older, not built: a refused Direct Plot says its refusal in the Command window
   alone.** After a refusal before the read nothing in view says that the press did nothing
   (the Command window is often covered by the sheet just clicked in); before this issue the
   press at least moved the viewer or brought its window forward. A short form over the two
   status places for it (through `ase::ui::plot_why`) is a choice nobody has made.
   BUILT in issue 2276: `Direct Plot: nothing plotted; see the Command window` in both places
   (the last row of `W2210-3` is turned with it: the earlier door's short form goes, and the
   Direct Plot's own stands).
