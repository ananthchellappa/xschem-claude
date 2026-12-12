# 2209 — A device's parameter typed bare reads in the Calculator window as in an output row

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-12 fix=taken open=2`

Item VA of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card
`a-devices-parameter-typed-bare-reads-in-an-output-row-and-not-in-the-calculator-window`
(-> `read`: "The window reads it as a row does, in a plain expression and in a measurement
alike"), answered by the user on 2026-12-10 ("just go with your recommendation for all");
first written down as Open 1 of issue 2145. Receipt:
`doc/claude/left_1915_batch/receipts/R12-VA-fix.md`; probes and logs in
`/home/analog/gbs15/R13/VA/`.

## What a user did and saw

A run whose results hold a transistor's drain current. The simulator writes a current under
the name `i(@m1[id])`; the save line, and the simulator's own `print`, spell it `@m1[id]`.

An ASE-L output row `@m1[id]` read the figure (issue 2074: the row is read through the
results' own name for it). The same text typed into the buffer of the Calculator window (in
the ASE-L window Tools > `Calculator`) and `Eval` said

    Cannot evaluate: unknown token '@m1[id]' (not an operator/function, number or raw variable).

and inside a measurement, `value(@m1[id], 2m)` and `Eval`:

    Cannot measure: unknown token '@m1[id]' (not an operator/function, number or raw variable).

while the row `value(@m1[id], 2m)` read its figure. The same on the code before the batch
(`/home/analog/gbs15/R13/VA/logs/today_2209.gui.g12t.txt`: the press in the real window).

Why: an output row asks the results for the name before it evaluates (`calc::et_resolve`,
`calc::et_resolve_vals`, in `calc::et_one`): a name that begins with `@`, which the results
do not hold and whose `i(...)` spelling they do, is read through that spelling. The window's
two roads did not ask: `calc::eval_win` (a plain expression) and `calc::meas_in_ctx` (a
measurement) handed the text on as typed.

## What it does now

1. **`@m1[id]` typed alone and `Eval`: the figure.** The status line says, for a transient
   in view,

       = 5e-06  (transient, at the last point)

   and the buffer keeps the text, as for any signal (the word `transient`: point 8).
2. **Inside arithmetic**, as a formula or as postfix: `2*@m1[id]`, `@m1[id] 2 *`,
   `@m1[id]/@m2[gm]`, `db(@m1[id])`, and beside a measurement in one formula
   (`@m1[id] + value(vt(a), 2m)`).
3. **Inside a measurement**: `value(@m1[id], 2m)`, `value(2*@m1[id], 2m)`, `ymax(@m1[id])`,
   `cross(@m1[id], 2.5u, 1, rising)`. The buffer holds the figure and the status line says

       transient: value(@m1[id], x=2m) = 3e-06

4. **The VECTOR is the row's; the ANALYSIS is each place's own.** The reader is the row's
   own, called and not copied, so the window reads the vector a row reads. Which analysis
   it is read from is not always the same, as before for any text that names none:
   - the window reads the analysis its Waveforms window shows;
   - a plain row reads the operating point where the results file holds one (and both
     simulators write the device's vectors into the operating point too): with a transient
     in view the window says the transient's last point and the row beside it the operating
     point's figure;
   - a measurement row over the bare name, on a result that holds two sweeps and with no
     analysis named, is refused and asks for the analysis (`... write vt(...), vf(...) or
     vs(...)`), where the window reads the sweep in view.
   Where the text names its analysis (`it(@m1[id])`, `vt(a)*@m1[id]`), or the row's rule
   and the view agree, both read one number (to the figures each shows: the status line
   carries eight, a row's Value seven). Whether the window should read the operating point
   first, as a row does, is Open 2; point 8 is what is built of it.
5. **The name is asked of the analysis that is read.** With the operating point in view, a
   text that names the transient (`vt(a)*@m1[id]`) reads the transient's current.
6. **What you typed is kept**: the status line and the stack name `@m1[id]`, not the results'
   spelling.
7. **What read before reads as before**: a parameter the results hold under its own name
   (`@m2[gm]`: its figure as before; its note now names the analysis, point 8), the current
   with its analysis named (`it(@m1[id])`), every text without `@`. A parameter the results
   hold under neither name is refused as typed, with the sentence above, in the window and
   as a row alike.
8. **The answer names the analysis it was read from** (the repair pass; the driver's ruling
   4 on the second reading, `verify13_VA1.md` F2). For a text that holds a device's
   parameter typed bare (a word that begins with `@`, not the argument of `it( )`, `if( )`,
   `idc( )`, `is( )`), the note of the answer carries the analysis in the window's own
   words (`calc::analysis_word`); on the suite's results file:

       = 5e-06  (transient, at the last point)
       = 8e-06  (operating point)
       = 1125  (operating point)                    for @m2[gm]/@m1[id]
       transient: value(@m1[id], x=2m) = 3e-06

   A measurement's sentence says it in FRONT: that sentence ends on its number, and its
   fitting to the status line keeps the number (`calc::prov_fit`). A text with no such
   word keeps its answer byte for byte (`vt(a)`, `it(@m1[id])`, `1 2 +`,
   `value(vt(a), 2m)`). Which analysis is read did not change.

Where it is typed: the buffer of the Calculator window, `Eval`.

## Limits

- **`Plot` in the Calculator window is not changed**: `@m1[id]` typed bare and `Plot` says
  `Cannot plot: unknown token '@m1[id]' (not an operator/function, number or raw variable).`,
  as before; `it(@m1[id])` plots. An output row `@m1[id]` ticked for the plot is drawn under
  the results' name with one line that says so (issue 2074). The card names the reading.
  Open 1.
- **`i(@m1[id])` with no analysis named is refused in both places**, as before, by the rule
  that a signal names its analysis: `Cannot evaluate: i(@m1[id]) names no analysis; write
  it(@m1[id])`. (The card's text said it reads in both; `it(@m1[id])` does.)
- **A parameter typed in quotes** (`"@m1[id]"`) is refused in the window and as a row alike,
  as before: the row's reader does not turn a quoted name.
- **Which analysis is read when the text names none** is each place's own rule, as before
  (issue 2145's Limits): the window reads the result its Waveforms window shows, a row reads
  the run's results file by the row's rules. A plain row reads the operating point where the
  file holds one, and THE OPERATING POINT HOLDS `i(@m1[id])` on both simulators (stock
  ngspice 45.2 and the user's build write it into the operating point's plot, and into the
  AC, DC and noise plots): the plain row's figure is that vector. (This line said the
  operating point does not hold it: untrue, measured by the second reader.) "What it does
  now" 4 and 8; Open 2.
- **The analysis word** is the analysis the text names, else the stored type of the result
  in view, in the four words the window has (`transient`, `AC`, `operating point`, `DC
  sweep`); another type (a noise result) is named by the simulator's word. Under a status
  line too narrow for a measurement's sentence the head of the sentence goes first (the
  arguments, then the verb with the word in front of it) and the number stays, as before. A
  measurement that hands a wave to the viewer shows no figure and carries no word.
- A division by a wave that is zero at some point (`@m1[id] 0 /`) answers 0 in both places,
  as before (older, the engine's rule for a wave; not this issue's).
- Only a name that BEGINS with `@` is asked for its `i(...)` spelling, as in a row.
- In the user's form (their start line, the bench `tb_bandgap`, the state `ngspice_state1`
  with a Saves row `@m.x1.x4.xm1.msky130_fd_pr__nfet_01v8[id]` added, `Netlist and Run`,
  Tools > `Calculator`, the text typed key by key, `Eval`; 1920x1080 and 1366x768, off
  screen): the status line read `= 3.6759399e-13  (at the last point)`, and for
  `value(@m.x1.x4.xm1.msky130_fd_pr__nfet_01v8[id], 100u)` the buffer held
  `3.6758791493448015e-13` beside the row's Value `367.6f`. The plain row beside it read
  `380.1f`: the operating point (the fourth of these Limits). A long sentence is cut in its
  middle on the status line, as before. (Rehearsed in the first pass; the status lines of
  that rehearsal are from before point 8 and carry no analysis word. Point 8 was driven off
  screen at the real `Eval` press of the suite, not in the user's form again.)

## Open (the user's to decide)

1. **`Plot` of a device's parameter typed bare in the Calculator window.** Today it is
   refused naming the token; a row is drawn under the results' name with one line. Options:
   (a) leave (write `it(@m1[id])` to plot it from the window); (b) the window's Plot draws it
   under the results' name as a row's plot does, with the same line.
2. **Which analysis the window reads for a bare parameter when the text names none.**
   Today: the analysis its Waveforms window shows, and the answer says which ("What it does
   now" 8); a plain row of the same text reads the operating point. The second reader's
   table, one session window on a stock result that holds an operating point, a transient,
   an AC analysis and a DC sweep, the analysis switched in Results > `Select`:

   | typed | transient in view | AC | DC sweep | operating point | the row beside it |
   |---|---|---|---|---|---|
   | `@m1[id]` | 2.1115541e-05 | 0.00012926829 | 0.00025628044 | 0.00012926829 | `129.3u` |
   | `@m1[gm]/@m1[id]` | 9.9999987 | 3.9999999 | 1.7194674 | 3.9999999 | `4` |

   Every figure is the simulator's, of the analysis named. Options: (a) leave: the window
   reads what is in view and says which; (b) for a text that names no analysis the window
   reads the OPERATING POINT first, as a row does, and the analysis in view only where the
   file holds no operating point.
