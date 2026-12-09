# 2073 — Waveform Viewer: a logarithmic strip that a plot makes for a second results file takes the range of its own result's X

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=4`

Item S of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`second-results-file-read-beside-the-one-in-view-moves-the-x-window-of-every-automatic-strip`,
option `own`: "A logarithmic strip that a plot makes takes the range of its own result's X. The
strip then stores a window and no longer follows at the next load."; first written down in issue
2024, Limits, sixth point). Receipt: `doc/claude/left_1915_batch/receipts/R10-S-fix.md`.

## What a user did and saw

A transient is in view in the Waveform Viewer. A second results file is read beside it, a noise
result of 1 kHz to 100 kHz, and its vector `onoise_spectrum` is plotted by name on a new strip.

The new strip was logarithmic (issue 2024) and read `-9.602 .. 5`: the spectrum in the last two
of fourteen decades. The X window of an automatic strip is the range of every file that a strip
of its group draws from (the engine's rule since the mixed-signal work), so once the noise file
was drawn beside the transient the window ran from the transient's first time step to the noise
sweep's end.

## What it does now

- **The strip a plot makes for a result that is not the one in view, when the plot's own axis
  for it is the logarithmic X, takes the range of that result's X and stores it**: `3 .. 5` in
  powers of ten for the noise file above (`wviewer::add_trace` through
  `wviewer::made_strip_own_x`; the range is read from the result itself by
  `wviewer::db_xrange`: the smallest value above 0 and the largest of its X).
- The same for an **AC result** read beside a transient: its strip shows its own sweep.
- **The strip then stores a window**, as a range typed in Graph > `Axes…` is stored: it no
  longer follows a load (Ctrl-R leaves it on `3 .. 5`).
- **Not changed**: every automatic strip still reads the range of both files once a second file
  is read (the transient's strip beside the noise strip reads `0 .. 1e+05`, as before); a linear
  strip made for a second file stores nothing; a noise or AC result that IS the data in view
  makes an automatic strip, as before; a strip that already stores a window, and a strip whose
  Log X the user chose, are left as they are.

## Rows

`tests/headless/test_wave_log_strip_own_x_2073.tcl` (in both lists of
`tests/run_regression.tcl`). S2073-1 and S2073-2 run on both arms (the range read from a loaded
result; which strip takes it); S2073-3 to S2073-8 need a display. One row of another suite
stated the window of before and was brought along: NX4 of `test_wave_noise_log_x_2024`.

## Limits

- **The strip no longer follows** (the card's own words): after a load that brings another
  sweep of that second file the strip keeps the window it stored. Graph > `Axes…` types
  another range.
- **`f` (fit) on that strip takes the stored window off again**, and the strip is automatic:
  it then reads the range of both files, as before this change (read from the code and from
  issue 2024's measurement of `f` after a typed range; not driven here).
- **Only the logarithmic strip.** A linear strip a plot makes for a second file (a transient
  read beside an AC result) reads the range of both files, as before.
- **Only a strip that takes its first trace.** A trace of the second file added to a strip that
  already holds traces changes no window.
- **The transient's strips still read `0 .. 1e+05`** beside the noise strip (the older rule;
  the card's other option, not chosen).
- **Driven through the engine's command.** In the suite the second file is read with
  `xschem raw read` and its vector added by name; a road by hand to that state was not driven
  in the user's form (the receipt's look card L3 is owed).
- A sweep that starts at 0 Hz: the window starts at its smallest frequency above 0.
- **Every result that is not the one in view**, also an earlier run that the viewer keeps for
  the waveforms plotted by hand: a waveform of a kept AC run plotted on a new strip gives that
  strip the kept run's sweep, stored (read from the code; not driven).

## Open (the user's to decide)

1. **The window is stored** (the card says so): the strip does not follow the next load. The
   alternative: the strip stays automatic and the engine fits such a strip to its own result
   alone, a change in the C code of the fit.
2. **An AC result beside a transient gets the same rule** as the noise result the card names.
   The alternative: noise only.
3. **`f` on the strip goes back to the range of both files** (Limits). The alternative: `f`
   fits a strip of a second file to its own result.
4. **The linear strips keep the range of both files** (the card's option `all`, not chosen).
