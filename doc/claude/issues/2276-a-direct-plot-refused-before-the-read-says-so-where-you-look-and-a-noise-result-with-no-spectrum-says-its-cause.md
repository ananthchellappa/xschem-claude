# 2276 — A Direct Plot that is refused before the read says so where you look, and a noise result with no spectrum says its cause

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-14 fix=taken open=5`

Item K of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`: one card
of the batch's decision page (`a-direct-plot-that-is-refused-says-so-in-the-command-window-alone`,
option `build`: "A short form at the refusal, where you look; and the noise result with no spectrum
says its cause"), answered by its recommendation under the user's words of 2026-12-10 ("just go with
your recommendation for all"). First written down as Open 2 and Open 4 of issue 2210 and a Limit of
issue 2236. Receipt: `doc/claude/left_1915_batch/receipts/R14-K-fix.md`; probes and logs in
`/home/analog/gbs15/R14/K/`.

## What a user did and saw

1. The Waveforms window showed a noise result (the run's own, or a saved sweep with the last run
   read as noise). With Direct Plot the designer clicked a net on the sheet and pressed ESC. A noise
   result holds spectra and no nets, so the Direct Plot is refused before anything is read (issue
   2210) and the Waveform Viewer stays as it was. The refusal was said in the Command window alone,
   which the schematic window covers at that moment: nothing in view changed, and the press read as a
   click that did nothing. The plot button and a run have had a short form at their refusal since
   issue 2147; a Direct Plot had none. A session that shows the operating point alone was the same
   (`ase: op results have no sweep — nothing to plot`, in the Command window alone).
2. A saved result that Results > `Select…` lists as noise, whose file holds the noise totals and no
   spectrum, was selected. A Direct Plot of a net said only

       ase: cannot plot 'v(out)': unknown token 'v(out)' (not an operator/function, number or raw variable)

   with no cause, under a title that named the saved result.

Measured on the code before this change with suite `test_dp_refused_short_2276` (on 2026-12-13, 12
of its 24 rows red on the display arm, 3 of 4 without a display). The repair pass (2026-12-14), on
the copy as it stood before that pass: the one new row `K2276-7` red (of 26 on the display arm).
The last pass, on the copy as it stood before it: the one new row (the third place is polite) red
of 27.

## What it does now

1. **A short form stands where you look**: `Direct Plot: nothing plotted; see the Command window`,
   in three places: over the ASE-L session window's status bar, on the Waveforms window's status
   row, and in the status line of the schematic window that holds the
   session's design, where the pick was made. The whole line is still said in the Command window,
   word for word as before. The viewer is as it was: what it shows, its legends and its undo steps.
   The first two are the short form of issues 2147 and 2236 (one way up, one rule for when it goes;
   no new widget): it goes at a Direct Plot that draws, at the next plot (the plot button, a run's
   plot) and at the next run's start; a Direct Plot refused again puts it up again. The third is a
   held line of the editor's status bar (issues 0248 and 2011): the pointer's readout is kept off
   it for its reading time, and it goes at the next line written there or at a button press in
   that window. It is polite, as the one other line ASE-L writes into that window (issue 2011's,
   at the end of a run): a line of other words that the window still
   holds in its reading time is left standing, and nothing is written while something is in hand
   in that window; the two other places then carry the words alone (row `K2276-7`).
2. **The two refusals before the read say it**: nets or currents over a noise result
   (`ase::ui::dp_noise_unread`), and a session that shows the operating point alone. With the
   operating point alone no Waveforms window is opened for it: the short form is over the
   session's status bar, in the schematic window's status line, and on the Waveforms window's row
   where that window is up.
3. **A saved result noted `noise` whose file holds no spectrum says its cause**, once for the Direct
   Plot, after the line of each signal:

       ase: Direct Plot — nothing was read from the selected result 'tot': it is noted noise and its file holds no noise spectrum, so the signals were looked for in what the Waveform Viewer showed. Pick a result that holds them in Results > Select, then make the Direct Plot again

   The cure was followed: the last run's sweep picked in Results > `Select…`, the Direct Plot again:
   the net is drawn and the sentence is not said (row `K2276-4`).

**Where each of the three places is in view right after the refused Direct Plot**, measured in
the user's form (their start line, a copy of their settings and so their window places, a private
display under openbox; the look card's step 12, the operating point alone; logs
`/home/analog/gbs15/R14/K/reh/logs/u9a.txt`, `u9b.txt`, `u9c.txt`, the lines `STEP 12`). All three
hold the words at every size. The Direct Plot brought the schematic window forward for the pick; in
those window places it is 1307 wide and 1040 high, its status line at the screen's rows 1069 to
1090:

| screen | over the ASE-L status bar | the Waveforms window's row | the schematic window's status line |
|---|---|---|---|
| 1366x768 | under the schematic window (99% covered) | under the schematic window (100%) | past the screen's lower edge (the window is taller than the screen) |
| 1920x1080 | its left 58% in view, the words with it | its left 57% in view, the words with it | cut by the screen's lower edge (rows 1069 to 1090 of 1080) |
| 2560x1440 | in view (its left 81%, the words whole) | its left third in view, the words cut after `see the Co` | in view, whole, at the foot of the schematic window |

So on the small screen none of the three is in view at that moment: a click on the ASE-L window's
title bar shows the first. The schematic window's line is the one in view wherever the screen
holds that window whole. A click on the sheet gives that line back to the pointer's readout; the
two others stay until the rule of point 1 takes them.

The code: `ase::ui::dp_refused_short`, `ase::ui::dp_refused_short_words`,
`ase::ui::dp_refused_field` (the schematic window's line, by `xschem statusmsg -hold -polite -win`),
`ase::ui::dp_nospectrum_words` and three places of `ase::ui::dp_finish` (`src/ase_window.tcl`).

## Limits

- **A refusal AFTER the read is as it was**: a net the result does not hold, a refusal over a result
  of another analysis, and an expression of two words read first, move the viewer where they did,
  and put up no short form (row `K2276-5`; the card leaves them). Open 1.
- **Where issue 2236's short form stands (`Selected result not read; see the Command window`) it
  stays**: nothing was read, and it is still so; the Direct Plot's line is in the Command window,
  which that short form names (row `K2276-6`: a saved noise result selected, its folder moved
  away, Ctrl-R, the folder put back, then the Direct Plot of a net).
- **`u` pressed in the Waveforms window after the refusal** takes nothing back (the refusal made
  no undo step) and says its own note on that window's row (`u: nothing to undo`, then `U: nothing
  to redo`), in the short form's place there; the line over the session's status bar stays
  (measured, `/home/analog/gbs15/R14/K/out/after_t4.txt`).
- **On a Waveforms window 683 pixels wide** the short form fits its row (row `K2276-1`); while the
  pointer is on a plot the pointer's readout wins the row, as for every short form (issue 2236's
  Limit, kept).
- **Over another sentence that is up over the session's status bar** (a refused door's line, a run
  left above) the short form is not put up there, by the rule of issue 2147; the Waveforms row
  carries it.
- **With the Command window closed, or with no display**, the whole line reaches nobody; the short
  form is on record only where there is a window (the decision
  `viewer-sentence-with-the-command-window-closed` is not this item's).
- **The other ends of a Direct Plot that draw nothing are as they were**: a campaign's point that is
  waited for has its own notice; `ase: no simulation results yet …` queues the traces; a file picked
  by path that gave nothing to read says its own line.
- **The cause of point 3 is said for a SAVED result noted `noise`** whose file is the one the Direct
  Plot tried. The last run noted `noise` with no spectrum, and a saved result whose file holds a
  spectrum, are told what they were told (rows `K2276-A`, `K2276-4`).
- **The plot button and Ctrl-R in that state say their own sentence** (`… could not plot from
  tbrw_ase.raw: nothing was read as its dc analysis; the viewer shows what it showed. …`), as
  before: the three doors agree on what they read, and each says a cause now.
- A click on a net label's pin point during a Direct Plot is the pick's pin rule (issue 2162): not
  touched.

## Open

1. **OPEN, not built: a refusal after the read** (a result of another analysis, an expression of two
   words) still reads first and moves the viewer, and has no short form. The card leaves it. The
   other way: the short form there too, and no read before the refusal.
2. **CONFIRM: the words `Direct Plot: nothing plotted`.** The card asks for "a short form"; these
   words name the door, so the line reads as the answer to the press. The other way: `Nothing
   plotted` alone (the second reader's suggestion, as the plot button's forms begin), or words that
   name the cause.
3. **CONFIRM: the operating point alone says it too.** The card's measured case is the noise
   result; a session that shows the operating point alone is the other refusal before the read at
   this door (measured: the line in the Command window alone, nothing in view). The other way: the
   noise result alone.
4. **CONFIRM: the cause is one sentence after the lines, once for the Direct Plot**, not a tail on
   each signal's line (two signals would say it twice). The other way: a tail on each line, as the
   noise result's own words are (issue 2148).
5. **CONFIRM: the third place, the schematic window's status line, and that it is polite**. On a small screen the schematic window covers the two other
   places, and its own line can be past the screen's edge (the table above). The other ways: the
   two places alone; or the third written over whatever line that window still holds.
