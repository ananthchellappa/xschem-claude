# 2023 — ASE-L: the line for a ticked row that the Waveform Viewer refuses named no cure; it says what the row needs

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=6`

Item V of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`bench-rows-refused-by-the-viewer-at-every-run`, option `look`: "Look into what the rows of
the three benches need, and give the line what to write"; first written down in issue 1986,
Open 7). Receipt: `doc/claude/left_1915_batch/receipts/R9-V-fix.md`.

## What a user did and saw

On the bench `cmos_ac_sweep` of the tree's sky130 test library: Tools > `Launch ASE-L`,
Session > `Load State`, `ngspice_state1`, Simulation > `Netlist and Run`. At every run the
Command window said

    ase: cannot auto-plot 'gain': unknown token 'gain' (not an operator/function, number or raw variable)

and nothing was drawn for that row. The same kind of line came for the row `ft` of
`tb_ft_test` and twice for `sky130_oscillator`, for two rows of a transistor's current. The
line named the row by its expression, which the Outputs pane does not show (it shows the row's
name, `gain15`), and it named no cure.

## What was looked into: is the row at fault, or the viewer

Each bench was run as the user starts it, with the real simulator, on the code before, and the
results file was read. No saved state of the tree was changed.

| bench | row (as its tab shows it) | its expression | what the results hold | at fault |
|---|---|---|---|---|
| `cmos_ac_sweep` | `gain15` | `gain` | no vector of that name | the row |
| `tb_ft_test` | `ft` | `ft` | no vector of that name | the row |
| `sky130_oscillator` | `mx4xm1msky130fdprnfet01v8id` | `@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]` | `i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])` | the hand-over to the viewer |
| `sky130_oscillator` | `mx5xm1msky130fdprnfet01v8id` | `@m.x5.xm1.msky130_fd_pr__nfet_01v8[id]` | `i(@m.x5.xm1.msky130_fd_pr__nfet_01v8[id])` | the hand-over to the viewer |

- **`gain` and `ft`** are vectors that a script computed in the benches these two were made
  from (`sky130_tests/cmos_ac_sweep` and `sky130_tests/tb_ft_test`: a `let gain = ...`, a
  `let ft = gm/(2*pi*(cgg + cgso + cgdo))` inside a `.control` block that sweeps a bias and
  writes its own results file). The ASE-L benches have no such script, so their run writes no
  such vector. The viewer is right to refuse; the row needs the formula itself.
- **The oscillator's two rows** name a device's current as a save line spells it. The run saves
  it (the netlist holds `.save @m.x4.xm1.msky130_fd_pr__nfet_01v8[id]`) and the simulator writes
  it into the results file under its own name for a current, `i(@m.x4...[id])`. The Calculator
  reads the row (its Value cell says `wave`); the viewer's name lookup has no step from
  `@device[id]` to `i(@device[id])` (`wviewer::validate_rpn`), so the row is refused. The
  results' own spelling cannot be written in that row either: it is a plain current, which the
  Measures tab does not take (`ase: i(@m.x4...[id]) is a save -- add it under Saves`).

## What it does now

The line names the row as its tab shows it (its name, with the expression in parentheses, as
the lines of issue 1986 do), keeps the viewer's refusal, and ends with what the row needs.
As the product prints them:

    ase: cannot auto-plot 'gain15' (gain): unknown token 'gain' (not an operator/function, number or raw variable); 'gain' names no vector of the results (a value that a script of a bench computed, a let of a .control block, is not in them): write the row's formula instead (double-click it in the Measures tab), or untick its Plot

    ase: cannot auto-plot 'mx4xm1msky130fdprnfet01v8id' (@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]): unknown token '@m.x4.xm1.msky130_fd_pr__nfet_01v8[id]' (not an operator/function, number or raw variable); the results hold it as 'i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])', a plain current: add that in the Saves tab with Plot ticked (right-click there, Add…); keep this row and its Save, and untick its Plot

    ase: cannot auto-plot 'v(nosuchnet)': unknown token 'v(nosuchnet)' (not an operator/function, number or raw variable); 'v(nosuchnet)' is not in the results of this run though Save All saves the nets: check the name against the design

Over a file picked in Results > `Select…` (and over a saved result, named as `the saved
result '<name>'`):

    ase: cannot auto-plot 'C' (v(c)): unknown token 'v(c)' (not an operator/function, number or raw variable); 'v(c)' is not in picked.raw, the picked file this plot reads (Results > Select… picks another result)

The clause is for the name the viewer's refusal names, the first name of the row that the
results do not answer:

- **The results hold `i(<name>)`**: that name is given. Where the ROW is that name alone and
  the name is a plain current by ASE-L's rule for its two tabs, the line says to add it in the
  Saves tab with Plot ticked, to keep this row with its Save (its save line is what brings the
  current into the results) and to untick its Plot. A row that is more than the name, a formula
  over the current (`-@m...[id]`, `2*@m...[id]`), is told the spelling such a row is drawn with,
  the Calculator's name for a current of the analysis in view: over a transient `the results
  hold it as 'i(@m...[id])': write 'it(@m...[id])' for it in the row (double-click it in the
  Measures tab)`. One edit then draws the row. (The results' own `i(@m...[id])` is taken by the
  Measures tab inside a formula and then left out of the plot with the Calculator's sentence
  `names no analysis; write it(@m...[id])`: the clause names `it(...)` at once.)
- **A name followed by `(`** that is none of the forms a result names a vector by (`v(`, `i(`,
  an AC result's `ph(`, `re(`, `im(`), a mistyped `dbb(v(a))`: `'dbb(v(a))' is no vector of the
  results and 'dbb' is no function the plot knows: check the function's name in the row
  (double-click it in the Measures tab)`.
- **Over a picked file or a saved result**, for a name a result can hold (a net, a current, a
  device's parameter, a branch): that result does not hold the name, as quoted above. Neither
  Save nor the design is named: the run's own results may well hold it. A bare name such as
  `gain` or `ft`, which no result holds, keeps its own sentence there too.
- **A name of the form a run saves** (`v(...)`, `i(...)`, `@device[parameter]`, `...#branch`)
  that the run's own results lack: tick the row's Save and run again. With the row's Save
  ticked, or for a net while Save All saves the nets, the run wrote no such vector and the line
  says to check the name against the design.
- **Anything else** (a bare name): what such a name can be, and the two cures: the formula in
  the row, or its Plot unticked.
- Nothing is added when the viewer refused for another reason (two vectors that answer one
  name: the viewer's own sentence names that cure).
- **The result's vectors are read once per plot**, at the first row the viewer refuses, however
  many rows it refuses.

**The cures were followed as written, in the user's form** (the real simulator, a scratch copy
of the workarea, nothing saved):

- `sky130_oscillator`, 1920x1080: the Saves tab, right-click, `Add…`,
  `i(@m.x4.xm1.msky130_fd_pr__nfet_01v8[id])` typed, Plot ticked, Return: the editor closed and
  the row is in the Saves tab. The first row kept, with its Save, and its Plot unticked by a
  double-click and its editor. The plot button `~`: the current is drawn and one line is left,
  for the other row. A run after that: `Status: Ready`, the current drawn again, the same one
  line; the netlist still holds the first row's `.save @m.x4.xm1.msky130_fd_pr__nfet_01v8[id]`.
- `cmos_ac_sweep`, 1366x768: a double-click on `gain15` in the Measures tab, `db(vf(diffout))`
  typed, Return, `~`: the row is drawn in dB on a logarithmic X and no line is said; a run
  after that the same. (`db(v(diffout))` typed there is answered by the Calculator's own
  sentence, `v(diffout) names no analysis; write vf(diffout) or vdc(diffout)`.)
- `cmos_ac_sweep` again: a net the design does not have added in the Saves tab with Plot
  ticked, `~`: the third line above; a run after that: `Status: Ready` and the same line.
- The Command window wraps its lines (its text wraps) and was on screen at both sizes.

The code: `ase::ui::plot_unknown_words` (new, the clause), `ase::ui::plot_unknown_token` (new:
the name the viewer's refusal names), `ase::ui::plot_unknown_vars` (new: the vectors of the
result the viewer shows, Save All for the nets and what names a result that is not the run's
own, read once per plot), said by `ase::ui::auto_plot` through `ase::ui::plot_refused_line`.

## Rows

`tests/headless/test_ase_plot_row_cure_2023.tcl` (in both lists of `tests/run_regression.tcl`).
RC1 to RC3 run on both arms, on the clause and on the name read from the viewer's refusal. RC4
to RC9 need a display: a run that ends with four rows ticked, the lines as the Command window
gets them, and the cures followed with the plot button after them; how often one plot reads
the result's vectors (once, with three refused rows, with one, and not at all with none); a
file picked by Path and a saved result that lack a net the run holds; two rows that are a
formula over a device's current, with the cure followed as the line says it and the traces
read after it (both are drawn); a bare name over a picked file. Two rows of other suites read the head of the line and were brought
along: RK14 of `test_ase_replace_keeps_1765` and OV36 of `test_wave_overlay_latest_1780` (a row
named `C` with the expression `v(c)` is now named `'C' (v(c))`).

## Limits

- **One line per row, as before.** The oscillator gets two lines at every run until its rows
  are changed; the saved states of the tree are as they were.
- **The oscillator's rows still do not plot by themselves.** The line says what to add; nothing
  in the hand-over to the viewer was changed (Open 1).
- **The Saves-tab cure rests on the refused row staying, with its Save ticked**, and the line
  says so. Older, beside it, measured by the second reader with a copy of the simulator: a
  Saves row `i(@device[id])` whose own Save is ticked writes `.save i(@device[id])`, which the
  simulator refuses when it is the only save (`no data saved for Transient analysis`) and
  ignores without a word beside other saves (Open 6).
- **Over a picked file or a saved result the line names no cure but another pick**, for a name
  a result can hold. Whether the run's own results hold the name is not looked at.
- **The spelling for a formula is the Calculator's for the analysis the plot reads** (`it(...)`
  over a transient, `if(...)` over AC). Where the Calculator has no name for a current of that
  analysis the line says to write the results' own spelling.
- **A function is told by its form alone**: a name, `(`, anything, `)`. A known function that
  the plot could not work out for another reason would be called "no function the plot knows".
- **`ft` and `gain` have no one-row formula on these benches**: the scripts they come from
  swept a bias and built the vector point by point. The line can only say that the formula is
  what the row needs.
- **A current that the results lack is told to tick Save** also when Save All is on for the
  currents: whether a run then holds it depends on the kind of device, which the line does not
  know. For a net under Save All the line says to check the name.
- "Tick the row's Save and run again" was not followed with the simulator: the three benches
  save every net, so the user's form reaches the other clause. Row RC4 states the sentence for a
  net the run did not save.
- The line is said by a run's plot and by the plot button. A row refused by the viewer at a
  Direct Plot has that door's own sentence, not changed here.
- A second ASE-L session window on the same bench says its own lines at its own plot; the
  Command window is one for both.
- A row that names a noise spectrum (`onoise_spectrum`) plotted over a result of another
  analysis is a bare name the results lack, and gets the sentence of such a name (a value a
  script computed; the row's formula, or its Plot unticked). Nothing tells it that the name
  is a noise result's. The other way round, a net row with Save ticked (`v(lp)`) plotted over
  the noise result of the same run is told `'v(lp)' is not in the results of this run though
  the row's Save is ticked: check the name against the design`: the run holds the net in its
  other analyses, and a noise result holds no net at all. A phase row over a noise result has
  its own sentence (issue 2021).

## Open

**For the user to decide:**

1. **The oscillator's rows could plot with no edit.** The Calculator already reads
   `@device[id]`; one more step in the hand-over to the viewer (where a current that misses is
   already looked up in what the run wrote, `ase::ui::repair_currents`) would draw the row and
   say which spelling it plotted. Not built: the card asked for the line. The alternative to
   leaving it: build that step, and the two lines go away.
2. **The row is named by its name, with the expression in parentheses** (as issue 1986's lines
   do; the pane shows the name). The alternative: the head as it was, the expression alone.
3. **The three benches' saved states are left as they are** (the brief's rule). The alternative:
   the states of the tree are corrected (the oscillator's rows moved to the Saves tab; `gain`
   and `ft` unticked or given a formula), and the lines stop for a new user of the library.
4. **A bare name is not told to be saved as a net.** A bare name typed for a net belongs in the
   Saves tab, where it becomes `v(<net>)`. The alternative: a third clause for a bare name that
   is a net of the design.
5. **No fold for many rows.** Each refused row has its own name to write, so each has its own
   line. The alternative: rows that share one clause share one line, with a count.
6. **A Saves row `i(@device[id])` with Save ticked writes a save line the simulator does not
   take** (Limits; older). The alternative to leaving it: ASE-L writes `.save @device[id]` for
   such a row.
