# 1787 — Calculator: strobe, strobe_pp, strobe_mean, winavg and around, for a circuit that repeats every clock period

**STAMP:** `v1 claim=fixed tree=57aec0d23 stamped=2026-12-02 fix=taken open=2 by=driver-1787`

Asked for by the user on 2026-11-30, as a hand-off written by the session that works in
their design workarea (dated 2026-11-28, with a section added 2026-11-29), and built the
same day on a private Xvfb with openbox. Four things are open, listed under "Open".

## What was asked

The user: *"can you implement these suggestions for Calculator enhancement from the
hdo-design session"*, naming the hand-off document.

The hand-off's case: a chopped reference on a 250 kHz clock. Reading it needed three things
the Calculator did not offer, so they were done with a script that read the results file
outside ASE-L:

1. the average over each clock period in turn, a table of consecutive windows, which shows
   a slow settling tail (suggested `winavg(w, t0, dt, n)`);
2. the value of a node at the same phase of every period (suggested `strobe(w, t0, period,
   n)`, with `strobe_pp` and `strobe_mean` over the samples); a `FIND ... AT` row whose time
   is a whole number of periods lands on a clock edge and reads the spike there, which cost
   that bench two rows;
3. the wave in a window of a few hundred nanoseconds around a clock edge (suggested
   `around(w, tedge, span, step)`).

Its added section sets one requirement: the script's averages were value times step and came
out 2 to 4 % off the simulator's `AVG` rows on a node that spikes at every edge, so `winavg`
must integrate as `AVG` does, *"trapezoidal over the window, end points interpolated"*.

## What is built

Five verbs in Special Functions, all through the shared series door (`calc::span_read`), so
they read a transient, an AC sweep or a DC sweep in either direction. Spec R428 to R432.

| call | answers |
|---|---|
| `strobe(wave, first, period ?, n?)` | a wave: `n` samples, the k-th at `first + k*period`, each what `value()` gives there |
| `strobe_pp(wave, first, period ?, n?)` | one number: the largest of those samples minus the smallest |
| `strobe_mean(wave, first, period ?, n?)` | one number: their mean |
| `winavg(wave, from, width ?, n ?, xaxis?)` | a wave: the average over each of `n` windows in a row, each what `integBetween()/(b - a)` gives |
| `around(wave, centre, span ?, step ?, xaxis?)` | a wave: the wave from `span` before `centre` to `span` after, against the distance from the centre |

- A count left out is every sample, or every whole window, to the end of the sweep.
- `winavg`'s X axis is `start` (default), `mid` or `number`, which is R420's rule for a
  per-cycle wave. `around`'s is `offset` (default) or `time`.
- `around` with no step keeps every sample the wave has in the window and adds the
  interpolated value at an end that is not a sample. That is the default because a grid
  steps over a spike (row STE7). Where the file holds one time twice, both samples are kept.
- A number argument may be a measurement (R423), so the first sample or the centre can be
  found from the clock: `cross(vt(clk), 0.9, 1, rising) + 1u`.
- A sample or a window outside the sweep is refused and named; `around`'s window is cut at
  the sweep's ends, its centre must be inside.
- More points than `calc::grid_max` are refused with the count.

The samples are found by bisection on the series in ascending order (`calc::grid_order`,
`calc::grid_lower`, `calc::grid_value`), so a strobe of a hundred samples does not walk the
wave a hundred times. A sweep that ran downward is remembered as turned round, so each
sample is still the one `value` reads and each window is summed as `integBetween` sums it.

Three things about where a measured wave goes were repaired with the verbs, because the
three that always answer a wave meet them on every press (R432):

- **A wave with an X of its own is kept apart.** The viewer draws the measured waves of one
  subwindow over one X window, so `around`'s wave (X is the distance from its centre) among
  strobe and window-average strips was a sliver at the left edge. The first wave of such a
  kind now gets a subwindow, the next of that kind joins it there as one more strip (three
  `around` presses give three edge views stacked on one axis), and the strip the user's
  plots were going to stays the target. The same holds for `winavg` against the window
  number and for `dutyCycle` and `frequency` against the cycle number, which had the same
  fault before this change.
- **Plot** on `strobe(...)`, `winavg(...)` or `around(...)` said *"answers a number, not a
  waveform"*. It now says the call answers a wave of its own and names Eval; a verb that
  answers a number or a wave by its arguments (`dutyCycle` and its kin) is told it is a
  measurement and to press Eval.
- **A refused press left a database behind.** `strobe(...)*2` is refused, but the wave had
  been built first and stayed in the viewer's registry. It is dropped with the refusal.

## Against ngspice's own rows

A chopped RC with a capacitive feedthrough at every clock edge (a 4 us clock, 400 us,
21643 points), simulated with a copy of the ngspice ver_54 build of 2026-11-29; the deck's
own `meas` rows beside the Calculator's answers on the results file it wrote. ngspice prints
a measurement to seven figures.

| ngspice row | ngspice | Calculator | |
|---|---|---|---|
| `FIND v(out) AT=100.5u` | 6.960965e-01 | `strobe`, sample 1: 0.69609649 | same |
| `FIND v(out) AT=104.5u` | 6.960965e-01 | sample 2: 0.69609646 | same |
| `FIND v(out) AT=108.5u` | 6.960964e-01 | sample 3: 0.69609644 | same |
| `FIND v(out) AT=100u` (on the edge) | 3.442428e-01 | `strobe` at 100u: 0.34424280 | same, and half the settled value: the reading to avoid |
| `AVG v(out) FROM=360u TO=380u` | 8.999995e-01 | `winavg`: 0.89999945 | same to seven figures |
| `AVG v(out) FROM=101.3u TO=105.3u` and the two windows after | 9.000000e-01 each | 0.90000003, 0.90000002, 0.90000002 | same to seven figures |
| `AVG v(out) FROM=380.37u TO=398.11u` | 9.172611e-01 | `winavg`: 0.91726028 | **differs in the seventh figure**, by 8e-7 |
| `PP v(out) FROM=392u TO=400u` | 1.111514e+00 | `ymax() - ymin()`: 1.1115145 | same |

**Why one window differs.** This ngspice's `AVG` does not use the trapezoid everywhere:
where three or four samples in a row are evenly spaced it applies Simpson's rule
(`measure_samples_integral` in its `com_measure2.c`; the ver_53 source has the same
function), and the trapezoid elsewhere and for the partial step at each end of the window.
An independent pass over the results file in Python gives 0.9172602812 with the trapezoid
and interpolated ends, which is `winavg`'s number, and 0.9172610849 with that rule, which is
ngspice's. So the hand-off's premise ("ngspice AVG is trapezoidal") holds only where the
simulator's steps are uneven, and its requirement that the two agree *"to the last digit"*
is met there and missed by about a part in a million where the steps are even.

**On a real chopped bench the gap is larger** (measured 2026-12-01 for the port to the
private tree: a transistor-level chopped reference of the design workarea, 12370 points,
the same ver_54 build, its deck run again in a scratch folder). A node that is smooth
between the clock edges agrees to eight figures. The average of a supply current that
spikes at every edge differs in the fourth figure, by 1.3 parts in ten thousand, and the
small difference of two node averages by 0.08 % of itself. The simulator's rule recomputed
in Python gives the simulator's row for that current to its six printed figures, and the
trapezoid gives `winavg`'s number to eight. So a part in a million is the figure of a
smooth RC, not of a node with spikes.

`winavg` keeps the trapezoid: it is the area under the wave as the viewer draws it, and it
is what `integBetween` and the engine's `integ()` already give. Following one build's rule
would make the Calculator's area depend on which simulator wrote the file. The user ruled
so on 2026-12-02 ("Ruled and closed", below).

## How it was checked

- `tests/headless/test_calc_strobe_1787.tcl`, registered in `hcases`; band PL10S of
  `test_calc_plot` (the real Eval and Plot buttons and the viewer, on a display).
- The derived rows that name every verb were moved on purpose: bands MT10, MT11, MT13, MT21
  and MT28 of `test_calc_measure`, WD9 of `test_calc_wave_dest`, EVE2 of
  `test_calc_event_verbs_1760`, S23, S24 and S28 of `test_calc_skeleton`, CW14 of
  `test_calc_widgets`.
- Two rows were wrong about more than a count, and are repaired: row S23's pointer gesture
  clicked the list's first entry and expected a token (the first entry is now `around`, a
  measurement); band MT28 compares two databases relatively and could not hold a rounding
  hair against 0 (the new drives have no zero in them). Both are in
  `doc/claude/TEST_LESSONS.md`.

### The review, and what it found

Three reviewers read the first build, each with its own lens (the arithmetic driven
directly; every way a user reaches the verbs; the tests and the written claims). They
reported 36 findings, all reproduced. The ones that changed the product:

| finding | repair |
|---|---|
| `around` with no step lost the sample after a step when its window started on a time written twice (it climbed from the value before the step) | every sample of the closed window is kept, both of a pair (rows STE8b, STE8c) |
| on a downward sweep a strobe sample at an X written twice was the other sample of the pair than `value` reads, and the last digit differed between samples | the series remembers it was turned round; band STH |
| *"that is 20000 samples and the most is 20000"*: the count in a refusal left out the sample on the rounding hair | a blank count is told it comes to more than the most, with no count that could be off, and what to give instead; a typed count is refused with the count typed |
| a period or a width below the rounding hair answered the end of the sweep over and over, or blamed the wave's values | the hair is for one sample; a width too small for the X is named as that |
| a refused Eval press on a wave verb inside arithmetic left a database in the viewer | dropped with the refusal (rows STF1d, PL10S) |
| Plot said a wave call *"answers a number"* | its own sentence, naming Eval |
| a number spelled with a leading zero raised, or was read as octal, in a direct call | `calc::grid_num` |
| the tip-of-the-day explanation was over its budget, and a registered suite was red | shortened |
| *"half a period after an edge"* in four texts is the other edge of the clock | reworded; the example is `+ 1u` |
| 19 of the new sentences were compared only with the builder's own answer | written out in the rows |

A second review, of the repairs alone, reported 20 more, most of them rows that a break
left green and sentences. What changed the product: `around` snapped a window's end onto
the first sample within the rounding hair, not the nearest, and so lost the last sample of
a pair closer together than the hair (row STE8e); every `around` press opened one more
subwindow, so two edges could never be seen on one axis (now one subwindow per kind of X,
band PL10S); Plot still said "answers a number" of a per-cycle verb asked for every cycle;
the count in a blank refusal could still be off where the period is below the hair, so it
is gone; a strobe that starts a hair before the sweep was cut short.

The gaps in the suite that the first review showed with breaks that stayed green (a folded sweep,
a sample that is not a number, the point limit of `winavg` and of `around` with no step, the
upper end of the sweep, the wrappers' arguments, the dataset, a running sum) each have rows
now. Found and left, because they are older than this change and in every measurement verb:
a call typed in the window with an infix wave argument (`strobe_pp(vt(a)-vt(b), ...)`) is
refused by Eval though an Outputs row takes it; a blank wave argument names the verb twice;
`calc::value_at` picks the wrong interval when X steps are below about 1e-162.

Speed, measured by the review on a transient of 200000 points: a strobe of 10000 samples
about 0.6 s, `around` about 0.7 s, `winavg` 2.1 to 3.0 s whatever the number of windows.
The last is `calc::area_between`'s per-sample checks, which `integBetween` over a whole
sweep pays too (about 2 s).

### Breaks measured

Each built in a copy of `src/calculator.tcl` sourced over the tree's own, and a suite run on
it (2026-11-30). The rows named went red; every one is green on the tree.

| the break | rows that went red |
|---|---|
| a strobe sample is the nearest sample above, not the line between two | STA3 STA9 STB1 STB2 STC1 STC10b STC10c STC2 STC3 STC5 STC9 STE2 STE6b STE7 STE8 STE8b STE8c STE8d STH2 STH3b STI2 |
| no rounding hair for a strobe sample | STA4 STA4d STA5b STC3 STC8 STC9b |
| a strobe sample outside the sweep is clamped to its end | STA4 STA4c STC8 STC9b STF3 |
| a window average is value times the step before each sample | STB3 STB4 STB5 STB6 STC10c STD1 STD2 STD3 STD8 STH3 STI2 |
| a window counts whole samples only, no interpolated ends | STB3 STB4 STB5 STB6 STC10c STD1 STD2 STD3 STD4 STD5 STD8 STF1b STH3 STI2 |
| a part of a window at the end of the sweep counts as a window | STA6 STD2 STD3 STF1d STF6 |
| the mid axis of winavg is the start | STD4 STF1b |
| around with no step keeps only its two ends | STC10c STE1 STE4 STE6b STE7 STE8 STE8b STE8c STE8d STE8e STF1 STF1d STF2 STF6 STG7b STI2 STJ2 |
| around does not subtract its centre | STE1 STE2 STE2b STE4 STE6b STE8 STE8d STE8e |
| around does not cut its window at the start of the sweep | STE4 STE8c STE8e |
| the destination gets Y for X | STF2 |
| the wrapper does not declare shape wave | STF1 STF1d STF1d0 STF6 STG7b |
| a choice at its default is still composed | STG3 |
| a number at its default is dropped from the composed call too | STG4 |
| a strobe call may not be short | STC2 STC3 STC4 STC5 STC7 STC8 STC9b STG3 STG5 STG6 STG7 STG8 STH4 |
| no limit on a typed strobe count | STA5 STC8 |
| strobe_pp is the largest sample | STA8 STC1 STC10b STC10c STC2 STC4 STC5 STC6 STC7 STC9b |
| strobe_mean divides by one too few | STA8 STC1 STC10b STC10c STC2 STC3 STC4 STC5 STC7 STH4 |
| a downward sweep is not turned round | STA1 STA9 STC7 STD8 STH1 STH2 STH3 STH3b STH4 |
| a count of zero is taken | STA7 STC8 |
| a period of zero or below is taken | STC8 |
| on an ascending series the pair at one X answers its second sample | STA2 STA3 STA9 STB1 STB2 STC3 STC9b STE6b STE8b STE8c STE8f STH1 STH3b STH4 STI2 STJ3 |
| the step grid of around is counted from the window start, not the centre | STE2b STF1b |
| the centre of around may be outside the sweep | STE5 |
| a window that starts on an X written twice keeps only its first sample | STE8b STE8c |
| a window that ends on an X written twice keeps only its first sample | STE8c |
| strobe is not told the series was turned round | STH1 STH2 STH4 |
| a window of a turned series is summed in ascending order, not the file order | STH3 |
| on a turned series the line is drawn from the lower sample, not as value draws it | STH2 STH3b |
| on a turned series the pair at one X answers the ascending first, not the file first | STA9 STH1 STH3b STH4 |
| every strobe sample within the hair of the end is the end | STA4c STC9b |
| a period too small for X is not named | STA4c STC8 |
| a refused wave operand keeps its destination | STF1d STF1d0; `test_calc_plot` band PL10S |
| Plot says a wave call answers a number | `test_calc_plot` band PL10S (a display row) |
| a wave with an X of its own is drawn as a strip of the target subwindow | `test_calc_plot` band PL10S (a display row) |
| around does not declare an X of its own | STF1 STF1c |
| winavg against the number does not declare an X of its own | STF1c |
| the side view becomes the target | `test_calc_plot` band PL10S (a display row) |
| a blank choice in a typed call is refused | STG7b |
| a number with a leading zero goes to expr as it stands | STA7 STA8 STA8b STC10b |
| a count with a plus sign is refused | STA7 STC10b |
| around with a step counts its points before the cut | STE8f STJ3 |
| around with no step counts a start that is a sample twice | STJ2 |
| no limit on the windows of winavg to the end of the sweep | STA5b STD7 STJ1 |
| no limit on a typed count of windows | STD7 STJ1 |
| no limit on the points of around with no step | STJ2 |
| an end a hair from a sample is not that sample | STC10c STE6b STE8d STJ2 |
| two sentences answer each other | STE5 |
| the strobe and window sentences for a number answer each other | STC10 |
| each strobe X is a running sum | STA4b STH2 |
| the strobe verbs read dataset 0 whatever they are given | STC10c |
| winavg reads dataset 0 whatever it is given | STC10c |
| around reads dataset 0 whatever it is given | STC10c |
| a sweep that turns back is read as it stands | STA1 STI1 |
| a sample that is not a number is read as zero by strobe | STI2 |
| the winavg wrapper drops the count and the axis | STF1b STF1c |
| the around wrapper drops the axis | STF1b |
| around does not cut its window at the end of the sweep | STE6b STE8c STE8d STE8e |
| a centre a hair past the end of the sweep is refused | STE6b STE8d STE8f STJ3 |
| dutyCycle against the cycle number does not declare an X of its own | STF1e |
| frequency against the cycle number does not declare an X of its own | STF1e |
| a refused wave operand is cleared by a bare raw clear, the current result not put back | STF1d0 |
| around with a step is not told the series was turned round | STH3b |
| the interpolated start of around is not told the series was turned round | STH3b |
| the interpolated end of around is not told the series was turned round | STH3b |
| an end snaps onto the first sample within the hair, not the nearest | STA8c STE8e |
| a second sample a hair before the START of the sweep is outside | STA4d |
| the step grid of around has no point on the rounding hair of the end | STE6b |
| the step grid of around has no point on the rounding hair of the start | STJ3 |
| Plot tells a verb that answers a number or a wave that it answers a number | `test_calc_plot` band PL10S (a display row) |
| Plot looks at the first operand only for a wave | `test_calc_plot` band PL10S (a display row) |
| every wave with an X of its own opens another subwindow | `test_calc_plot` band PL10S (a display row) |
| the kinds of X share one subwindow | `test_calc_plot` band PL10S (a display row) |
| the kept target is an index, not a strip | `test_calc_plot` band PL10S (a display row) |
| around with a step answers a point that does not advance | STE8f |
| grid_num drops the sign rule | STA8b |
| a count past 1e15 is printed as it stands | STA5b |
| two edges a hair before the start are a window that reaches outside | STA6b STA6c STD7 |
| a measured strip does not become the target | `test_calc_plot` band PL10S (a display row) |

## Open

1. **A wave in an Outputs row.** `strobe`, `winavg` and `around` answer a wave, and the
   Outputs pane shows a wave as a wave and does not plot it (R609's declared limit, older
   than this). The numbers a row can show are `strobe_pp`, `strobe_mean` and one window as
   `integBetween(w, a, b)/(b - a)`. The table of windows the hand-off describes is a plot in
   the Calculator, not rows.
2. **The names.** They are the hand-off's. `strobe` does what Cadence's `sample` does with a
   linear step; the catalogue's `sample` entry is still unbuilt and was left alone.

## Ruled and closed

- **Which area is the average's.** The question was the trapezoid, as built and as
  `integBetween` has been since issue 1760, or the rule of the ngspice builds the user runs,
  so that a `winavg` window and an `AVG` row agree in every figure where steps are even too.
  **The user ruled on 2026-12-02: keep the trapezoid.** So a `winavg` window and an `AVG` row
  agree to about a part in a million on a wave that is smooth between the clock edges, and
  to three or four figures on a node that spikes at every edge (the figures above); a number
  that must equal a simulator row is that row.
- **The design workarea runs the private xschem**, so the requester gets these verbs only
  through a port. One was cut on 2026-12-01 (`/home/analog/port_1787`, tried on a copy of
  that tree and on the requester's own bench), and that tree has taken it (seen there on
  2026-12-02).
