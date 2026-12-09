# R10-F — AC rows: `vf(out)-vf(minus)` is the difference of the signals, with its dB and its phase (issue 2043; 2044 not used)

Item F of the tenth round, built on 2026-12-09 from 00:21 in `/home/analog/g10f` (a linked
worktree at `70c93099c`, nothing committed). Two cards of the user's answers of 2026-12-08
(`/home/analog/gbs15/R10/chosen10.md`): `difference-of-two-ac-signals-the-curve-of-the-real-difference`
-> `build` (issue 2043, BUILT) and `signal-plus-a-number-has-the-same-fault-and-carries-no-mark`
-> `name` (issue 2044, NOT BUILT, the number is not used: see "What is built", last point).
Probes, logs, the kept binary and the independent figures: `/home/analog/gbs15/R10/F/`
(`logs/`, `p1/`, `before/`, `reh/`).

**How to read this receipt.** The sections from `## What is built` to `## Findings` are the
record of the FIRST CUT (its counts, its reds, its limit of 198 tokens). `## What the driver
must decide`, `## Join with P, S and V` and `## Quiz` are as after the repair pass;
`## Cards` is as after the last pass. `## Repair pass` says what that pass built (R1 to R8 of
`/home/analog/gbs15/R10/rulings10_F.md`), and the last section, `## Last pass` (S1 to S4 of
`/home/analog/gbs15/R10/rulings10_F2.md`), holds the last verdicts.

## The procs and C functions changed or added

Changed:

- `plot_raw_custom_data` (`src/save.c`): one token more, `atan2d()` (`#define ATAN2D 55`, one
  line of the `strcmp` ladder, one arm in the two-argument `switch`). Nothing else of the function.
- `calc::rpn_opstack` (`src/calculator.tcl`): the entry `atan2d() {2 1}`.
- `calc::ix_msg`: the sentences `phasearg`, `pharg`, `phnet` reworded; `cxlong` added.
- `calc::ix_lex`: `ph(` with an expression between its parentheses becomes a call token
  (`{fn ph <as typed> <the whole text>}`) and its argument is lexed like any other.
- `calc::ix_expr`: ONE line: `lhs op rhs` is built by `calc::ix_cx_join`.
- `calc::ix_unary`: the negation notes the angle of what it negates (three lines).
- `calc::ix_primary`: the `sig` arm notes the phase column of an AC signal.
- `calc::ix_call`: one line: `ph` goes to `calc::ix_ph_call`.
- `calc::ix_phase_call`: an argument that is a complex value takes the unwrap recipe over its
  wrapped phase (two lines); `vf(x)` and `-vf(x)` are handed as before, byte for byte.
- `calc::ix_parse`: empties the record `ix_cx`; refuses a complex text of more tokens than
  `calc::rpn_maxtokens`.
- `wviewer::validate_rpn` (`src/wave_viewer.tcl`): `atan2d()` in its list `funcs`.
- `wviewer::trace_yunit`: one line more (`atan2d()` last reads `deg`) and its header comment.
- `ase::ui::ac_mags_word` (`src/ase_window.tcl`): answers `{}`.
- header comments only (bodies untouched): `ase::ui::value_cell`, `ase::ui::plot_legend_name`,
  `ase::ui::mags_lines`.

Added (`src/calculator.tcl`): `calc::ix_ac_phase`, `calc::ix_cx_of`, `calc::ix_cx_note`,
`calc::ix_cx_angle`, `calc::ix_cx_parts`, `calc::ix_cx_wrapped`, `calc::ix_cx_join`,
`calc::ix_ph_call`, and the namespace variable `calc::ix_cx`.

Removed (`src/ase_window.tcl`): `ase::ui::ac_sum_scan`, `ase::ui::ac_factor_scan` (the scanners of
the mark; only `ase::ui::ac_mags_word` called them).

**Changed or added by the repair pass** (the section `## Repair pass` says what each does):
changed `plot_raw_custom_data`'s bound `#define STACKMAX` (200 -> 2000) and its `ATAN2D` arm
(`src/save.c`); `calc::rpn_maxtokens` (198 -> 1998) and the sentence `cxlong` of `calc::ix_msg`
(`src/calculator.tcl`); `ase::ui::plot_map_expr` (two places) and `ase::ui::viewer_restore`
(one line) (`src/ase_window.tcl`); added `ase::ui::viewer_rehand`,
`ase::ui::viewer_rehand_graphs`. Rows turned for the limit in
`tests/headless/test_calc_engine.tcl`, `test_calc_plot.tcl`, `test_calc_cross.tcl`; one line of
`doc/claude/specs/calculator.md` (landmine L1). No argument list of an existing proc changed.

**Changed by the last pass** (`## Last pass`): `ravg_store` (`src/save.c`: one array of points
per token that stores) and the comment at `#define STACKMAX`; `wviewer::validate_rpn`
(`src/wave_viewer.tcl`: a text over `calc::rpn_maxtokens` is refused by count); the sentence
`cxlong` of `calc::ix_msg` (the example with its brackets). One row of `test_calc_plot` turned.

Files (`git status --short`): `src/save.c`, `src/calculator.tcl`, `src/wave_viewer.tcl`,
`src/ase_window.tcl`, `src/ase.tcl` (ONE comment, in the header of `ase::diff_text`: no code),
`src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`,
`tests/headless/test_ac_real_difference_2043.tcl` (new),
`tests/headless/test_ac_sum_of_magnitudes_2019.tcl`, `tests/headless/test_phase_rows_plot_1986.tcl`,
`tests/headless/test_calc_phase_unwrapped.tcl`, `doc/waveform_viewer_guide.html`,
`doc/xschem_man/graphs.html`, `doc/claude/issues/2043-*.md` (new), `doc/claude/issues/2019-*.md`
and `1986-*.md` (a paragraph each: what they describe is the past), `doc/claude/specs/calculator.md`
(R610: a paragraph) and `doc/claude/specs/ase_l.md` (R-PD7: one sentence),
`doc/claude/TEST_LESSONS.md` (one bullet: `expr` reads a formatted figure back as a number), this
receipt. No argument
list of an existing proc changed.

## What is built

**"Today", measured first on the unrepaired code** (the kept binary `p1/xschem.before`, byte for
byte the Before tree's `/home/analog/gopw/src/xschem`, with the Tcl of `before/`): the card is
right. On `tests/headless/data/calc_fixture.raw` at 1 kHz `value(vf(lp)-vf(sq),1000)` read
`-292.9m |a|-|b|`, `db()` of it `-10.67`, `ph()` of it was refused, and `value(1+vf(lp),1000)`
read `1.707` with no mark, where the file's real and imaginary parts give 0.7071, -3.01 dB,
-135 degrees and 1.581 (`p4.tcl`, `logs/p4.log`; band CD1 of
`logs/test_ac_real_difference_2043.pre2.nogui.log`; by hand `logs/hand.txt`).

1. **`+` and `-` at an AC signal add and subtract the signals themselves.** The engine has no
   complex value; the translator writes the arithmetic out. While a text is parsed, every
   postfix that stands for a complex value is noted in `calc::ix_cx` beside the postfix the
   parser's procs hand each other (which stays the value's real figure, so nothing of their
   contract moved): `{p <phase>}` for one AC signal (`vf(net)`, `if(dev)`; `calc::ix_ac_phase`),
   a product, a ratio, a power, a negation; `{r <re> <im>}` for a sum. `calc::ix_cx_join` adds
   by the parts (`calc::ix_cx_parts`: `x <phase> re()` and `x <phase> im()`) and hands on the
   magnitude; it keeps the figure of `*`, `/`, `**` and carries the angle
   (`calc::ix_cx_angle`). A number has no imaginary part. `vf(out)-vf(minus)` is handed to the
   engine as the text `ase::diff_text` has handed for an AC pair since issue 1727.
2. **`db()`, a measurement, every function read the figure**, so `db(vf(a)-vf(b))` is the dB of
   the magnitude of the difference.
3. **The phase**: `ph(<expression>)` (`calc::ix_ph_call`) and `phaseDegUnwrapped(<expression>)`
   (`calc::ix_phase_call`) are the angle of the parts, `im re atan2d()`
   (`calc::ix_cx_wrapped`), the second with its recipe after it. The engine function is the one
   more the card names: `atan2d()` in `plot_raw_custom_data`, degrees, 0 for the value 0 as the
   reader writes a phase column. The viewer's unit rule reads `deg` for a text that ends in it.
4. **The doors**: an output row's Value, a measurement's argument, the Calculator window's
   buffer and the text handed to the viewer all go through `calc::ix_route`; the suite holds
   that the Calculator window's postfix for `vf(lp)-vf(sq)` is the row's (band CD5).
5. **The mark of issue 2019 is gone** where the row now holds the real sum, which is every row
   it named: `ase::ui::ac_mags_word` answers `{}`, so the Value cell, the legend and the lines
   of a plot say nothing.
6. **A row too long once written out is refused at the translator** (`cxlong`), at every door:
   the engine reads 198 tokens and writes nothing for more, and the viewer's own check lets a
   longer text through.
7. **2044 is NOT built, on purpose** (the brief's stop): with point 1 `1+vf(loop)` is the
   magnitude of the sum (1.581 at 1 kHz on the fixture, by hand and by the product; it read
   1.707). A mark saying that the row holds "the magnitude plus the number" would be untrue. No
   mark, no issue file; the number 2044 is free.

## The figures, against an independent computation

- **In the suite**: every figure is worked out in Tcl from the real and imaginary parts of the
  results file's own binary block (`cd_block`, `cd_parts`; no help from xschem's reader), on two
  files, at every point of the sweep: bands CD1, CD3, CD4.
- **In Python** (`p1/indep.py`, complex numbers, no xschem; `p1/compare.py`): sixteen texts on
  the two files against the samples the product holds for them (`p2.tcl`, `p1/product_*.txt`).
  The largest difference at any point: 2.8e-13 degrees for a phase, 7.1e-15 dB, 2.2e-16 for a
  magnitude (`p1/compare.txt`). At 1 kHz: 0.707107, -3.010300 dB, -135.000000 degrees.

## The rows, and how each was seen red

`tests/headless/test_ac_real_difference_2043.tcl`, registered in `hcases` and `dcases` before
`test_no_untitled_litter` (`check_lists.tcl`: no duplicate, the last entry is the last).

Seen red on the code before the change, twice, both on the arm without a display:

- the first cut of the suite on THIS copy before the build (so the binary was the one the copy
  came with), the Tcl of `before/` (`git show HEAD:src/<file>`) sourced over the loaded files and
  the procs the item added renamed away (`pre.tcl`, `prerun.sh`): 70 red, 36 green
  (`logs/test_ac_real_difference_2043.pre.nogui.log`);
- the FINAL suite (115 checks) on the KEPT binary `/home/analog/gbs15/R10/F/p1/xschem.before`
  (md5 `9ae26156c752...`, byte for byte `/home/analog/gopw/src/xschem`, the Before tree's), with
  `XSCHEM_SHAREDIR` this copy's `src` and the same `pre.tcl` (`prerun2.sh`): **72 red, 43 green**
  (`logs/test_ac_real_difference_2043.pre2.nogui.log`). The `atan2d()` rows are a matter of C and
  are red on that binary (it has no such token); every other red is a matter of Tcl and is red
  against the Tcl of `before/` on the same binary.

| band | checks | red before | what is green before, and why |
|---|---|---|---|
| CD1 the card's figures at 1 kHz | 5 | 3: the row read `-0.2929`, `db()` `-10.67`, `ph()` was refused | 2: the fixture and the figures by hand (they are not the product's) |
| CD2 the translation | 28 | 6: the six texts that now go by the parts | 22: the 20 texts that must be handed byte for byte as before, and the two rows about the tree's saved states |
| CD3 every sample, by hand | 34 | 29 | 5: two fixtures, the two controls ("the comparison is not blind"), and `vf(lp)+vf(sq)-vf(lp)`, whose old figure and new figure are the same number on any file (it is kept as the three-signal form and cannot be red) |
| CD4 the phase, `atan2d()` | 18 | 16 | 2: a fixture and a control |
| CD5 the doors | 7 | 6 | 1: the Calculator window read its buffer by the same translator before as well |
| CD6 what did not move | 8 | 0 | 8, by design |
| CD7 the refusals | 9 | 8 | 1: a long product with no sum is translated as before, by design |
| CD8 the row in the session | 6 | 4: the marks in the cells and the legend, the handed texts, the lines | 2: a state written before loads word for word and is not rewritten, by design |

After the change: 115 checks, all pass, on both arms and once with the action log on.

## The rows of older suites that were turned (each is the user's rule, not a weakening)

The user chose that the old rows change their numbers and, by the brief, that the mark goes
where the row holds the real difference. Every turned row claimed the mark or the arithmetic of
the magnitudes; each now claims the opposite AT THE SAME PLACE, and none was deleted without a
row of the new suite holding its subject with a number.

`test_ac_sum_of_magnitudes_2019` (60 checks without a display; it stays registered):

| row | old expectation | new expectation |
|---|---|---|
| SM1, 26 texts | `ase::ui::ac_mags_word` answers the mark with its sign | answers `{}`: no mark |
| SM3 the waveform row | cell `wave |a|-|b|` | cell `wave` |
| SM3 the sum, the mixed row | `wave |a|+|b|`, the two signs in one | `wave`, `wave` |
| SM3 the measurement | its figure, then the mark | its figure alone |
| SM4 "the words are true" | the figure is the one magnitude less the other | the figure is the magnitude of the difference; a fixture row says why the two are the same number on this file (`div` is 0 in its AC analysis) |
| SM4 the sign of the word | `value(-vf(lp)+vf(div),1000)` is negative and marked `|a|-|b|`; `vf(lp)--vf(div)` marked `|a|+|b|` | the first is a POSITIVE figure (the magnitude of `div - lp`), both cells the figure alone |
| SM6 the plot | the viewer is handed `v(lp) v(div) -` and `v(lp) v(div) +`; cell `wave |a|-|b|` | it is handed the magnitude of the difference and of the sum of the parts; cell `wave` |
| SM8 the legend | `vf(lp)-vf(div) |a|-|b|`, `vsum |a|+|b|` | `vf(lp)-vf(div)`, `vsum` |
| SM8 the Command window | two lines about magnitudes | none |
| SM8 once per plot | two lines again at the next plot | row removed: the row above holds that none is said |
| SM8 no flood | five lines for six rows, the last counting two; the mixed row's sentence | `ase::ui::mags_lines` answers nothing for either list |
| SM7 (display) | the words fit the Value column | row and its `skip:` line removed: there are no words |

Unchanged there: SM2 (what was never named), SM4 (the Values `wave wave 2 0`), SM5, SM6 (the
transient in view: `no curve`).

`test_phase_rows_plot_1986`, band PH2: the two sentences of `ph()` (six checks): old "the phase of
an expression cannot be formed", new the sentences of the issue file; the first check's pattern
`*one AC signal*` is `*AC signal*`.

`test_calc_phase_unwrapped`, PU9: old "refused: an expression, a scaled signal, a constant, a
non-AC or plain signal, two arguments" with the old sentence; new: refused are a constant, `1+2`,
a non-AC or plain signal, two arguments (the new sentence), and a second check holds that
`phaseDegUnwrapped(vf(a)/vf(b))` and `phaseDegUnwrapped(2*vf(out))` are TAKEN, with their postfix
(Decision 3).

## What I ran (one process tree at a time, `nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private`, the load read before every start)

Verdict lines of `tests/headless/run_suites.sh` (`fam.sh`; logs `logs/fam.<suite>.<arm>.log`,
the lines in `logs/batch1_nogui.txt`, `batch2_disp.txt`, `batch3.txt`). Every one PASS, no rerun
was needed, no suite timed out.

- **Mine**: `test_ac_real_difference_2043`: without a display 115, display 115, with
  `--logdir` 115.
- **The suites with turned rows**: `test_ac_sum_of_magnitudes_2019` 60 / 60 / `--logdir` 60;
  `test_phase_rows_plot_1986` 189 / 189; `test_calc_phase_unwrapped` 14 (registered without a
  display only).
- **The family, without a display**: `test_row_legend_and_value_cell_2020` 27,
  `test_phase_own_strip_2022` 24, `test_wave_expr_reattach_1734` 35,
  `test_reload_row_with_no_curve_2021` 19, `test_ase_plot_row_cure_2023` 12,
  `test_ase_plot_outputs` 131, `test_ase_outputs_eval` 73, `test_ase_plot_difference_1727` 53,
  `test_wave_ac_axes` 54; the Calculator suites that name `plot_raw_custom_data` or the
  translator: `test_calc_engine` 335, `test_calc_cross` 187, `test_calc_scratch_reuse` 56,
  `test_calc_measure` 507, `test_calc_eval_text` 109, `test_calc_analysis_tokens` 107,
  `test_calc_event_verbs_1760` 55, `test_calc_strobe_1787` 102, `test_del_negative_arg` 21,
  `test_divis_zero_1628` 142, `test_raw_case_mode` 277.
- **The family, display**: `test_row_legend_and_value_cell_2020` 46, `test_phase_own_strip_2022`
  45, `test_wave_expr_reattach_1734` 76, `test_reload_row_with_no_curve_2021` 63,
  `test_ase_plot_row_cure_2023` 32, `test_ase_plot_outputs` 295, `test_ase_plot_difference_1727`
  209, `test_wave_ac_axes` 67, `test_wave_viewer` 535, `test_calc_skeleton` 630,
  `test_calc_buffer` 131, `test_calc_pick` 177, `test_calc_analysis_tokens` 112,
  `test_del_negative_arg` 24, `test_raw_case_mode` 277.
- **The fences**: `test_startup_quiz` 502, `test_issue_stamp` 102, `test_home_isolation` 123,
  `test_ase_saved_results_1705` 79 / 92, `test_registered_banner_1626` 10,
  `test_ase_simchoice_1395` 31 / 31, `test_fluid_capture_1817` pass / pass, `test_wave_grid`
  514 / 768, `test_no_untitled_litter` 21 / 21.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10f`: no duplicate, both lists end
  in `test_no_untitled_litter`, the bank complete; `tclsh tests/headless/issue_stamp.tcl`:
  `ok (0 problems)`.
- After each later change to `src/` (the too-long refusal made to hold only for a text with a
  sum; three comments brought to the last state, one of them in `src/ase.tcl`; the sentence of
  `ph()` reworded so that it is true for every text it meets) the suites it touches ran again:
  mine and `test_phase_rows_plot_1986` on both arms, `test_calc_eval_text`,
  `test_calc_phase_unwrapped`, `test_calc_analysis_tokens`, `test_ase_plot_difference_1727`,
  `test_ase_saved_results_1705`, `test_startup_quiz` (`batch3.txt` and the last lines of the
  session). The counts above are those of the last run of each.
- NOT done: eight copies of the new suite at once on the display arm (COMMON.md point 55):
  point 57 forbids copies side by side. The suite has no timer of its own; its one wait is the
  shared fixture's bounded poll for the viewer (`rw_ready`).
- **Waits on load**: three of 60 seconds (180 seconds in all), each before a suite's start
  (`logs/waits.txt`); every start was made below 14.

## The user's form

The look card F-L1 (below) was run AS TYPED, twice, off screen at 1366x768 with a copy of the
user's settings in a throwaway HOME (the Tip of the day on, their key set), by item J's launcher
copied to `reh/typed.sh`: the card's three terminal lines verbatim (`reh/typed/lines_f1.txt`),
nothing added to the start line, the steps pressed by `reh/sc/f1.tcl` (menus by their labels, the
forms' own fields and buttons). Log `reh/logs/typed_F1.txt`, picture `reh/shots/typed_F1_s5.png`.
The simulator was the copy `/home/analog/gbs15/R9/simbin/ngspice` (two threads by the HOME's
`.spiceinit`); the run took 2 seconds and ended with `Status: Ready` on green,
`ase: simulation finished (exit 0)`.

What the log holds, and the figures worked out IN THE PROBE from the run's own results file by
its real and imaginary parts at 1 MHz (|out| 97.46, |minus| 1):

| the row | its Value cell | by hand from the run's file |
|---|---|---|
| `vf(out)-vf(minus)`, `db(...)` of it, `ph(...)` of it | `wave` each, no mark | drawn |
| `value(vf(out)-vf(minus),1e6)` | `98.33` | the magnitude of `out - minus`: 98.33 |
| `value(mag(vf(out))-mag(vf(minus)),1e6)` | `96.46` | the one magnitude less the other: 96.46 (what the first row read in the ninth round's look, with the mark `|a|-|b|`) |
| `value(1+vf(out),1e6)` | `96.58` | the magnitude of `1 + out`: 96.58 (the magnitude plus one is 98.46) |

The Waveforms window: one strip with `out`, `minus`, the difference and its dB (at this width
the legend cuts the two long names in their middle: `vf(ou...inus)`, `db(vf...nus))`), and a
strip of its own reading `deg` with `phout` and `ph(vf(out)-vf(minus))`, from -180 to 180. No
line about magnitudes in the Command window. The run's files are in `~/r10try_wa/run`;
`~/.xschem/simulations` stayed empty. To leave: File > `Quit Xschem`, `Save State?` in view at
477x156+466+487, `No`: xschem ended. Afterwards: no recent list (before and after), in
`~/.xschem` only `geometry` is newer than the start, the copy of `sky130A` is byte for byte the
tree's, `git status` of the tree's `sky130A` is empty, no autosave file, no `untitled` file.

The cure every sentence names was followed: `ph(vf(out)-vf(minus))`, the form the two `ph()`
sentences write, is taken by the translator (row CD7) and drawn (the card); "split it into two
rows" for a too-long row: its first half, `(vf(lp)-vf(sq))/(vf(lp)+vf(sq))`, is a row of band CD3.

## What changed that nobody asked for (against the code before; each is in the issue file)

1. `ph()` and `phaseDegUnwrapped()` answer for EVERY expression of AC signals, not only a sum:
   a ratio, a scaled signal, a negated one were refused before (Decision 3).
2. Three sentences of the Calculator changed their end (issue 2043, point 9).
3. A NEW refusal: a row whose parts written out pass 198 tokens (`cxlong`). Before, such a text
   was the arithmetic of the magnitudes and short enough; now it would be handed over too long
   and the engine would write nothing. Tried: `(vf(a)-vf(b))/(vf(c)-vf(d))-1` is 154 tokens and
   passes; a ratio of sums less a ratio of sums is 316 and is refused.
4. The save list of a row that adds AC signals also reads `ph(<net>)`; with a Save-ticked signal
   row beside it the deck gets those cards. Measured on a small deck with stock ngspice 45.2 and
   with the user's build 54 (`p1/sim/`): rc 0, no error or warning, the file holds `v(<net>)`.
5. `atan2d(y,x)` can be typed in an expression (every engine token of that shape is an infix
   function by `calc::ix_fns`).
6. `-vf(a)+vf(b)`, `vf(a)--vf(b)`, `-(vf(a)-vf(b))`: the forms with a sign read other figures
   (the first two the magnitude of a sum of the parts; the third minus that magnitude).
7. The tip-of-the-day question `ase-out-ac-difference-is-of-magnitudes` is removed (its answer
   was that the row is the difference of the magnitudes); `ase-out-ac-difference-is-of-signals`
   stands in its place under the same topic.

## The states beside the item that were tried

- No display: every row of the new suite on both arms; nothing in the translator calls Tk.
- The transient in view (the bench's state as saved: op, AC and transient): the AC row has no
  curve and its cell says `no curve` (row SM6 of the 2019 suite, unchanged; the card's step 3
  unticks the transient).
- A state written before the change: loads word for word, is not rewritten by the load or the
  plot, draws the new curve (band CD8). The committed states of the tree: none holds such a row
  (band CD2 reads every `.state` file; the one that names AC signals,
  `tb_ft_test_2.state`, holds a ratio and a transient sum, both byte for byte as before).
- A measurement over the difference (`value`, `ymax`), the Calculator window's buffer.
- A second file with a wrapping phase and a current (`phase_wrap_1986.raw`).
- NOT tried: a second ASE-L session window on the bench, a campaign or `Re-run Point` under way,
  a block one level down, a saved results file picked by Results > Select (the row is read by
  the same translator there).

## Decisions that are the user's

1. **No mark for `1+vf(loop)`** (the second card): built nothing, because the row is right now.
   The alternative: a mark or a line that says the row changed its numbers (Decision 2).
2. **Nothing says that an old row reads other numbers.** The card chose that the rows change;
   a one-time line at the plot was not asked and is not built.
3. **`ph()` and `phaseDegUnwrapped()` take every expression of AC signals.** The alternative:
   only what holds a `+` or a `-`, a ratio and a scaled signal refused as before.
4. **A sign in front of a sum**: `-(vf(a)-vf(b))` is minus the magnitude, by the rule of
   `-vf(a)`. The alternative: never negative.
5. **`atan2d()`**: its name, degrees (the unit of `re()`, `im()` and of the phase columns), its
   argument order (`im re`, C's `atan2(y, x)`), and that it is NOT in the Calculator window's
   function list (the catalogue's primitives are held to a list of the spec by row S24 of
   `test_calc_skeleton`; one row more there moves that list and the panel).
6. **A row typed in postfix** keeps the arithmetic of the magnitudes, unmarked, as before.

## Gaps I know of

- The dead ends the removed mark leaves are left in place to keep the join small: the two
  `if {$m ne {}}` branches of `ase::ui::value_cell`, the mark of `ase::ui::plot_legend_name`,
  `ase::ui::mags_lines` and its call in `ase::ui::auto_plot`, and the mark in bars of
  `wviewer::name_cut` (item P's). None can fire.
- `atan2d()` is not in the Calculator's catalogue (Decision 5), nor in
  `doc/claude/specs/calculator.md` section 3.2, which lists the catalogue's tokens.
- The states listed as not tried above.

## Findings

(The findings of the first cut. The repair pass CURED F1; F2 to F4 stand as written.)

### F1 (medium, older, CURED in the repair pass): a row that starts with a minus sign and is an expression was not drawn

`-vf(lp)+vf(sq)`, `-(vf(lp)-vf(sq))`, and a transient row `-vt(lp)+vt(sq)` the same: the row's
Value is right (the translator reads it), but at the plot the row is refused, its cell reads
`no curve`, and the line names a cure that does not help:

```
ase: cannot auto-plot '-vt(lp)+vt(sq)': unknown token 'v(lp)+v(sq)' (not an operator/function, number or raw variable); 'v(lp)+v(sq)' is not in the results of this run: tick the row's Save and run again
```

Cause: `ase::ui::plot_map_expr` takes EVERY one-token text that starts with a minus for the
negated single signal (`-i(v1)`) and hands `<rest> -1 *` to the viewer; `ase::output_calc_text`
asks `ase::output_is_signal` of the rest first, and this proc does not. Older than this round
and the same on the Before tree's Tcl; it is beside this item (a transient row has it too), so
it is not cured here. The cure is two lines (ask `ase::output_is_signal` there too). Seen with
`/home/analog/gbs15/R10/F/p3.tcl` on the display arm (`logs/p3.log`). Written the other way
round, `vf(sq)-vf(lp)`, the row is drawn. Card F-D1.

### F2 (low, left on purpose): the dead ends of the removed mark

Listed under "Gaps I know of". Nothing can reach them; they are left for the join because
`ase::ui::auto_plot`, `ase::ui::plot_legend_name` and `wviewer::name_cut` are neighbours' ground.

### F3 (low, note): words of an older row

Row PT5 of `test_ase_plot_difference_1727` holds (it adds the POSTFIX `v(b) v(a) -`), and says
"which is why the AC text is not `vf(b) - vf(a)`": since this change the typed text `vf(b)-vf(a)`
is the same curve as `ase::diff_text`'s. Neither the row nor `ase::diff_text` was touched.

### F4 (low): `atan2d()` is in the engine, the Calculator's stack table and the viewer's list, not in the catalogue

Decision 5. Band CE13 of `test_calc_engine` holds the three that must agree and passes.

## What the driver must decide

(After the repair pass.)

1. **2044 is not built and not used** (R5 stands): card F-C1.
2. **The dead ends of the mark**: the table in the join section lists each with its file and
   proc; take them out at the join with P, or leave them.
3. The choices a designer would notice, each on a confirm card: F-C2 (the phase functions),
   F-C3 (the sign), F-C4 (`atan2d()`), F-C5 (an old state's curves are drawn anew, with no
   word), F-C6 (the limit of 1998 tokens), F-C7 (a leading minus is drawn).
4. Older and not built: F-D2 (a postfix row), F-D3 (a measurement typed into the Calculator
   window).

## Join with P, S and V

(As it stands after the repair pass. The second reader checked the list of procs against
`git diff -U0` of the first cut and found it whole; the pass's procs are added below.)

What I changed in the shared files, what each change must keep, and the rows that catch a wrong
join. None of P, S, V was read.

`src/wave_viewer.tcl` (P, S and V edit it too):

- `wviewer::validate_rpn`: the list `funcs` holds `atan2d()`. Without it the viewer refuses the
  phase of a difference as an unknown token. Caught by rows CD4 ("the Calculator's table and the
  viewer's know the token") and CD5 ("the viewer's own check takes every token") of
  `test_ac_real_difference_2043`, and by band CE13 of `test_calc_engine`.
- `wviewer::validate_rpn`, the last pass: three lines after its `empty expression` line refuse
  a text of more tokens than `calc::rpn_maxtokens` (and a comment). A join that loses them:
  row CD9 ("the viewer's own check takes a postfix text of exactly the limit and refuses one of
  a token more") and `test_calc_plot` PL7's control go red.
- `wviewer::trace_yunit`: ONE line added after the `cph()` line, `if {$last eq {atan2d()}} { return deg }`;
  the `cph()` line itself is as it was (a question of the quiz bank quotes it). Caught by row
  CD5 ("the unit of the strip") and by the proof of `ase-out-phase-of-a-difference`.
- **JOIN ROW for item S** (built, uncommitted, `/home/analog/g10s`: every unit a strip of its own
  in single-plot mode; `wviewer::trace_yunit` is its ground): band **CD12** of
  `test_ac_real_difference_2043`. It plots `db(vf(lp)-vf(sq))`, `ph(vf(lp)-vf(sq))` and
  `phaseDegUnwrapped(vf(lp)-vf(sq))` beside a signal and holds what must be true on either side
  of the merge: the two phases are on a strip that reads `deg` and holds nothing of another
  unit; the dB row is on no strip of another unit (in this copy it still shares the strip of
  the volts, which carries no unit). It is green here and was green on the first cut (it is a
  fence for the merge, not a repair). AFTER the merge with S tighten its last line to the units
  strip by strip: the list of `yunit` of the strips must hold `dB` and `deg` once each and the
  dB row's strip must read `dB` (replace `$gu ni {dB {}}` by `$gu ne {dB}`). Not mine and not
  touched: the Calculator window's Plot of `ph(vf(a)-vf(b))` lands on the magnitude's strip,
  unit `-` (the reader's F9; S's ground).
- Nothing of `wviewer::name_cut`, `wviewer::legend_fit`, `wviewer::restore` is touched. A name
  STORED in an old state may still end in ` |a|-|b|`; since the pass such a name is taken off
  before the restore for every waveform ASE-L made (`ase::ui::viewer_rehand`), so
  `wviewer::name_cut`'s branch for a mark meets one only on a waveform whose row is gone or
  refused.

`src/calculator.tcl` (no neighbour named): the procs at the top of this receipt, and in the
pass `calc::rpn_maxtokens` (1998) and the sentence `cxlong` of `calc::ix_msg`. What must hold:
a text with no `+` or `-` at an AC signal translates byte for byte as before (band CD2;
`test_calc_phase_unwrapped` PU8; `test_phase_rows_plot_1986` PH3); `calc::rpn_maxtokens` is
`STACKMAX` less 2 (band CE13 of `test_calc_engine` reads the C).

`src/ase_window.tcl` (others edit `ase::ui::auto_plot` and the legend's procs):

- first cut: `ase::ui::ac_mags_word` (body `return {}`), the removal of `ase::ui::ac_sum_scan`
  and `ase::ui::ac_factor_scan`, three header comments. Nothing in `src/` or `tests/` calls the
  two removed scanners (the reader's grep: one header comment of the 2019 suite names them). A
  join that brings the old `ac_mags_word` back puts `|a|-|b|` on a row that is the real
  difference: caught by band CD8 and by SM1, SM3, SM8 of `test_ac_sum_of_magnitudes_2019`.
- the pass: `ase::ui::plot_map_expr` (two places: the rule of the negated single signal asks
  `ase::output_is_signal` or a number of the rest; a typed AC text the translator refuses goes
  on as one word); `ase::ui::viewer_restore` (ONE line: the copy of the state's `viewer` field
  goes through `ase::ui::viewer_rehand` before `wviewer::restore`); added
  `ase::ui::viewer_rehand`, `ase::ui::viewer_rehand_graphs`. What must hold: `-i(v1)` and
  `-vf(lp)` handed byte for byte (band CD10; `test_ase_plot` PH3; `test_ase_outputs_eval` OE16;
  `test_ase_current_repair`); a state with no such row restored byte for byte
  (`test_wave_expr_reattach_1734`; band CD11). A join that loses the line in
  `ase::ui::viewer_restore`: the three display rows of CD11 go red.

**The dead ends of the removed mark, for the join to take out** (none can fire: each asks
`ase::ui::ac_mags_word`, which answers `{}`):

| file | proc | what is dead |
|---|---|---|
| `src/ase_window.tcl` | `ase::ui::value_cell` | the two `if {$m ne {}}` branches (`wave $m`, the figure and `$m`) and the two `catch {set m [ase::ui::ac_mags_word $ex]}` before them |
| `src/ase_window.tcl` | `ase::ui::plot_legend_name` | `set mark {}`, the `catch {set mark ...}` line, `&& $mark eq {}` and the `if {$mark ne {}}` line |
| `src/ase_window.tcl` | `ase::ui::mags_lines` | the whole proc |
| `src/ase_window.tcl` | `ase::ui::auto_plot` | the line `foreach line [ase::ui::mags_lines $drawn_] { ... }` and its comment |
| `src/ase_window.tcl` | `ase::ui::ac_mags_word` | the proc itself, once its three callers are gone |
| `src/wave_viewer.tcl` | `wviewer::name_cut` | the branch for a last word that is a mark in bars (P's; an old state's name can still reach it: see above) |
| `src/startup_quiz_bank.tcl` | `ase-out-ac-difference-is-of-signals` | its proof lines `[ase::ui::ac_mags_word ...] eq {}` and `[ase::ui::plot_legend_name ...] eq {}`, if the procs go |
| `tests/headless/test_ac_sum_of_magnitudes_2019.tcl` | SM1, SM2, SM8 | the rows that call `ase::ui::ac_mags_word` and `ase::ui::mags_lines` |

`src/save.c`: ONE function, `plot_raw_custom_data`, and the defines above it. First cut: the
`#define ATAN2D 55` after `Q 54`, one `else if` of the token ladder after `atan()`, one
`case ATAN2D:` after `case IMAG:` in the two-argument switch. The pass: `#define STACKMAX 2000`
(it was 200) with its comment, and three lines in the `ATAN2D` arm (the minus zero). No
committed item of this round touches `plot_raw_custom_data` or takes token 55 (the reader read
B `af019b234`, E `604c8ea39` and T `d64d625ad`: the backup and descend functions only; in all
four copies the last token define is `#define Q 54`; A's commit `8fe0da022` does not edit the
file; the driver's rulings name H as read too). A join that loses a place: rows CD4 `atan2d(y,x)` and CD1's -135
degrees go red; a join that brings `STACKMAX 200` back: CE13 of `test_calc_engine` and band CD9.
`src/hilight.c` has a `STACKMAX` of its own, another thing, untouched. The last pass also
changed `ravg_store` (the function right above the defines; one array of points per token that
stores) and the comment at `#define STACKMAX`: a join that brings the old `ravg_store` back
turns band CD13 red (it reads the function's own debug line).

`src/ase.tcl` (others edit it): a comment only, in the header of `ase::diff_text`. Take any
neighbour's version of the code; keep or drop the comment.

`src/startup_quiz_bank.tcl`: one question removed, three added (below); `info complete` says 1.
`tests/run_regression.tcl`: one line in each list after `test_ac_sum_of_magnitudes_2019`.
`tests/headless/test_calc_engine.tcl`, `test_calc_plot.tcl`, `test_calc_cross.tcl`: the rows
that quoted the limit of 198 tokens read it from `calc::rpn_maxtokens` (the repair pass lists
them).

## Quiz

- removed: `ase-out-ac-difference-is-of-magnitudes` (issue 2019; the change makes it wrong).
- added: `ase-out-ac-difference-is-of-signals` (true/false, a false statement, topic
  `ASE-L outputs`, which holds five), `ase-out-phase-of-a-difference` (how-to) and, in the
  repair pass, `ase-out-minus-in-front-and-between` (true/false, a false statement), both under
  the new topic `ASE-L AC rows` (two questions). `test_startup_quiz`: 503 checks, all pass.

## Cards

(As rewritten in the last pass.) Three kinds: a look for what the user sees, a confirm card
for each choice made, a defect card for each older thing met and NOT built. Every card with
steps works on the bench of F-L1, in the scratch workarea F-L1 makes in a second terminal;
nothing of the tree, of `~/.xschem/simulations` or of the user's settings is written (xschem
remembers the window's place in `~/.xschem/geometry`, as after any start). The cards F-D2,
F-C1, F-C2, F-C3, F-C4 and F-D3 say "after step 6 of F-L1, without leaving": do F-L1's steps 1
to 6 first (its three workarea lines and its start line with `--norecent` are in its step 1),
and leave by F-L1's step 7 when done.

EVERY CARD WITH STEPS RAN AS TYPED, in one start, off screen at 1366x768 with a copy of the
user's settings in a throwaway HOME (the Tip of the day on, their key set): the three terminal
lines verbatim (`/home/analog/gbs15/R10/F/reh/typed/lines_f1.txt`, by `reh/typed.sh`), nothing
added to the start line, the steps pressed by `reh/sc/f3.tcl`: menus by their labels, the
forms' own fields and buttons, the wheel over the Outputs pane, and in the Calculator window
the text typed key by key and the buttons `Eval` and `ClrBuf` clicked. Log
`reh/logs/typed_F3.txt`, pictures `reh/shots/typed_F3_sA.png` and `typed_F3_sB.png`, the run's
results file `reh/typed_F3.raw`. What a card says is seen is what that log holds; every figure
was worked out again from the run's own results file, in the probe and in Python
(`p3/card_python.txt`). After the run, the step to leave included: no recent list before or
after, only `geometry` newer in `~/.xschem`, the copy of `sky130A` byte for byte the tree's,
`git status` of the tree's `sky130A` empty, no autosave file, no `untitled` file;
`~/.xschem/simulations` empty. F-C5, the refusal of F-C6 and F-C7's other shapes have no steps
for a hand and name the rows that hold them.

### F-L1 (look): rows that add and subtract AC signals on the bench `test_ac`

1. In a second terminal: `cd` to the root of the tree, then
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`, then in the ASE-L window Session > `Load State`, `ngspice_state1`, `OK`.
3. Setup > `Run Directory…`: type the full path of a folder `run` in the scratch workarea into
   `Directory:` (for you `/home/analog/r10try_wa/run`), `OK`. The run's files then land there and
   not in `~/.xschem/simulations`.
4. In the Analyses pane click the `Enable` box of the row `tran`, so that it is empty (the
   Waveforms window then shows the AC result).
5. Press the `-->` button of the button strip (its tip reads `Add Output`). In the form
   `Add Output` type `vf(out)-vf(minus)` into `Expression:`, tick `Plot`, press `OK`. The same,
   one after the other, for
   `value(vf(out)-vf(minus),1e6)`,
   `-vf(out)+vf(minus)`,
   `db((vf(out)-vf(plus))/(vf(plus)-vf(minus))/(1+(vf(out)-vf(plus))/(vf(plus)-vf(minus))))` and
   `value(ph((vf(out)-vf(plus))/(vf(plus)-vf(minus))/(1+(vf(out)-vf(plus))/(vf(plus)-vf(minus)))),1e6)`
   (the last two are the dB and the phase of the closed-loop gain `T/(1+T)` with the loop gain
   `T = (vf(out)-vf(plus))/(vf(plus)-vf(minus))`). The Outputs pane then holds eight rows, all
   in view.
6. Simulation > `Netlist and Run` (about 2 seconds, `Status: Ready` on green). What is seen:
   - `vf(out)-vf(minus)` reads `wave`, with nothing after it, and is drawn;
   - `value(vf(out)-vf(minus),1e6)` reads `98.33`, the magnitude of the difference of the two
     signals at 1 MHz (it read `96.46 |a|-|b|`, the one magnitude less the other);
   - `-vf(out)+vf(minus)` reads `wave` and IS DRAWN (it read `no curve`); its curve is 98.33
     at 1 MHz, the magnitude of `minus - out`;
   - the dB of the closed-loop gain reads `wave` and is drawn: -0.0776 dB at 1 MHz;
   - the phase of the closed-loop gain at 1 MHz reads `-284.2m` (degrees). That row was refused
     before this pass: written out it is 757 tokens, and the engine read 198.
   The Waveforms window shows `out`, `minus` and the three new curves on one strip (their long
   names cut in the middle at this width) and `phout` on a strip of its own. The Command
   window has no line about magnitudes, none that says `not plotted` or `cannot auto-plot`.
7. To leave: File > `Quit Xschem`, `No` at the question `Save State?`; then in the second
   terminal `cd ~ && rm -r ~/r10try_wa`.

### F-D3 (defect, older, NOT built): a measurement with an expression as its argument, typed into the Calculator window, is refused

After step 6 of F-L1, without leaving:
1. In the ASE-L window Tools > `Calculator`: the window `xschem Calculator` comes up.
2. Click into its buffer (the white field at the top), type `vf(out)-vf(minus)` and press
   `Eval`: the status line reads `= 0.68894553  (at the last point)`, the magnitude of the
   difference at the last point of the sweep.
3. Empty the buffer: press the button `ClrBuf` (or, with the keyboard in the buffer, Control-/
   and then Delete; Control-a and BackSpace do NOT empty it: Control-a is the start of the line
   there). Type `value(vf(out)-vf(minus),1e6)` and press `Eval`: the status line reads
   `Cannot measure: unknown token 'v(out)-v(minus)' (not an operator/function, number or raw variable).`
   (cut in its middle in the line; whole in the history beside it). The same text as an output
   row reads `98.33` (card F-L1).
4. To leave: step 7 of F-L1.

Older than this round and the same on the code before it; beside this item. Options: `fix` (a
measurement typed into the Calculator window reads its argument as an output row does; not
sized) | `leave`.

### F-D2 (defect, older, NOT built): a row typed in postfix keeps the arithmetic of the magnitudes

After step 6 of F-L1, without leaving:
1. Press `-->`, type `value(vf(out) vf(minus) -,1e6)` into `Expression:`, tick `Plot`, `OK`.
2. Press the `~` button of the button strip (the plot button). The Outputs pane now holds more
   rows than it shows: turn the wheel down over it to its end.
3. The new row reads `96.46`: the magnitude of `out` less the magnitude of `minus`, where
   `value(vf(out)-vf(minus),1e6)` above it reads `98.33`. No mark stands after it.
4. To leave: step 7 of F-L1.

Only a row written with `+` and `-` between its signals is translated; a postfix text is
handed to the engine as typed, as before this round (also held by band CD6 of
`test_ac_real_difference_2043`). Options: `leave` | `mark` (the mark of issue 2019 for such a
row) | `translate` (not sized).

### F-C1 (confirm, R5): `1+vf(loop)` gets no mark, because the row is now right

After step 6 of F-L1, without leaving:
1. Press `-->`, type `value(1+vf(out),1e6)` into `Expression:`, tick `Plot`, `OK`.
2. Press the `~` button of the button strip, and turn the wheel down over the Outputs pane to
   its end.
3. The row reads `96.58`, the magnitude of `1 + out` at 1 MHz (the magnitude of `out` plus one
   would be 98.46), with nothing after the figure.
4. To leave: step 7 of F-L1.

You chose a mark of its own for a number added to an AC signal. With the other card built, such
a row is the magnitude of the sum, so a mark saying that it holds "the magnitude plus the
number" would be untrue: none is built and issue 2044 is not used. Options: `none` (as built) |
`changed` (a line, once, for every row that adds or subtracts at an AC signal, saying that it
reads other numbers than before; not sized).

### F-C2 (confirm): the phase functions take every expression of AC signals

After step 6 of F-L1, without leaving:
1. Press `-->`, type `value(phaseDegUnwrapped(vf(out)/vf(minus)),1e6)` into `Expression:`,
   tick `Plot`, `OK`.
2. Press the `~` button of the button strip, and turn the wheel down over the Outputs pane to
   its end.
3. The row reads `150.8` (degrees), the phase of the ratio `out/minus` at 1 MHz. Before this
   change the row read a sentence: `phaseDegUnwrapped takes one AC signal`.
4. To leave: step 7 of F-L1.

`ph(...)` and `phaseDegUnwrapped(...)` answer for a ratio, a product, a power, a scaled and a
negated signal too, not only for a sum. Options: `all` (as built) | `sums` (only an expression
that adds or subtracts; the others refused as before).

### F-C3 (confirm, R4): a minus sign in front flips the curve; a minus sign between two operands is the difference of the signals

After step 6 of F-L1, without leaving:
1. Press `-->`, type `value(-(vf(out)-vf(minus)),1e6)` into `Expression:`, tick `Plot`, `OK`;
   the same for `value(0-(vf(out)-vf(minus)),1e6)`.
2. Press the `~` button of the button strip, and turn the wheel down over the Outputs pane to
   its end.
3. The first row reads `-98.33`, the second `98.33`.
4. To leave: step 7 of F-L1.

`-vf(a)` is minus the magnitude, as it always was; `-(vf(a)-vf(b))` is minus the magnitude of
the difference, and since the repair pass it is DRAWN, below zero; `db()` of it is the dB of
the magnitude, its `ph()` half a turn off. A `+` or a `-` between two operands adds or
subtracts the signals and the row shows a magnitude, never negative: `0-vf(a)` and `-vf(a)+0`
read PLUS the magnitude of `a` (they read minus it before the change). So `-x` and `0-x` are
not the same row. Options: `signed` (as built) | `positive` (a row of AC signals is never
negative, whatever stands before it; that changes `-vf(a)` too, an older figure).

### F-C4 (confirm): the engine function `atan2d()`

After step 6 of F-L1, without leaving:
1. In the ASE-L window Tools > `Calculator`.
2. Click into its buffer, type `atan2d(1,1)` and press `Eval`: the status line reads `= 45`.
3. Look through the function list of the window: `atan2d` is not in it.
4. To leave: step 7 of F-L1.

One engine function more, as the card said: `im re atan2d()`, the phase in degrees of a value
given by its imaginary and real part; `atan2d(y,x)` can be typed in a row or in the Calculator
window. The guide of the Waveform Viewer and the manual's page on graphs name it; the function
list of the Calculator window does not. Options: `as-built` | `list` (add it to the Calculator
window's function list under `Complex`) | `rename` (say the name).

### F-C5 (confirm, R1): the curves of an old state are drawn anew at the load

A state saved before this change with its Waveforms window open stored the curves of such rows
as they were then (the arithmetic of the magnitudes, the mark `|a|-|b|` in the legend). At the
load each curve ASE-L made is drawn from its row as the row reads now, without the mark, so the
Waveforms window agrees with the Value cells at once; a curve you made by hand is left alone.
Nothing is said, nothing is written, and the session is not marked as changed: the state file
keeps the old texts until the next Save State. No steps for a hand (it needs a state saved by
the code of before): band CD11 holds it, with the real restore on the display arm (0.7071 and
1.5811 at 1 kHz where the restored strip showed -0.2929 and 1.7071). Options: `redraw` (as
built) | `say` (leave the old curves and say one line at the load) | `both`.

### F-C6 (confirm, R2): long rows draw; the engine reads 1998 tokens of one expression, where it read 198

A sum of AC signals is written out for the engine by its real and imaginary parts, and every
sum inside a product or a ratio is written out again wherever it is used: the phase of a
closed-loop gain `T/(1+T)` is 757 tokens. The engine's one bound was raised from 198 to 1998
tokens, and the engine's store for `ravg()` and `del()` was made to keep one array of points
for those tokens alone. The longer text is paid once, when the curve is made. A row that still
passes the limit is refused with a sentence that names what to do (write it so that each sum
stands once, as `1/(1+1/(x))` for `x/(1+x)`); that cure goes a part of the way only. No steps
for a hand for the refusal (a text of 2000 tokens): band CD9 holds it; the long rows that draw
are steps 5 and 6 of F-L1.
The other two ways were not built: they shorten every such row and change the text
`vf(a)-vf(b)` is handed as. Options: `raised` (as built) | `shorter` (carry products of sums
by their parts or read the reader's `re()` and `im()` columns as well; not sized).

### F-C7 (confirm, R3): a row that starts with a minus sign and goes on as an expression is drawn

`-vf(out)+vf(minus)`, `-(vf(out)-vf(minus))`, `-2*vf(a)`, `-db(vf(a))`, a transient row
`-vt(a)+vt(b)`: such a row had its Value and no curve, and the Command window named a cure that
did not help. It is drawn now (step 6 of F-L1). A negated single signal, `-i(v1)`, is handed to
the viewer as before. Older than this round; cured under the driver's delegation. Options:
`drawn` (as built) | `as-before`.

### What changed that nobody asked for (the reader's seven points), each with its card

1. `ph()` and `phaseDegUnwrapped()` answer for every expression of AC signals: F-C2.
2. A long row that drew (marked) was refused: cured in the pass, F-C6.
3. `0-vf(a)`, `-vf(a)+0`, `-vf(a)+vf(b)`: the sign of the figure turned: F-C3.
4. `atan2d(y,x)` can be typed; `1 atan2d()` in postfix leaves its operand: F-C4.
5. An old state's restored strip no longer agreed with its cells: cured in the pass, F-C5.
6. The too-long sentence and three reworded sentences: the too-long one is reworded again in
   the pass (F-C6); the three of `ph()` and `phaseDegUnwrapped()` go with F-C2.
7. A row with no analysis letter (`v(out)-v(minus)`, `out-minus`) is refused as before and the
   cure it names gives the difference of the signals now: F-L1 (the look), no choice in it.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_F.md`: 0 high, 3 medium, 6 low)
and the rulings `/home/analog/gbs15/R10/rulings10_F.md` (R1 to R8), 9 December 2026, from
01:18. The first cut's binary was kept FIRST: `/home/analog/gbs15/R10/F/p2/xschem` (md5
`2597a4153f54...`). Probes and logs of the pass: `/home/analog/gbs15/R10/F/` (`p5.tcl`,
`p6.tcl`, `p2/`, `reh/sc/f2.tcl`, `logs/batch4_nogui.txt`, `logs/batch5_disp.txt`). Nothing
committed; `snap.sh F 2` taken.

### R1 (an old state's strip): the RE-HAND is built, not the one line

`ase::ui::viewer_restore` hands a copy of the state's `viewer` field through
`ase::ui::viewer_rehand` before `wviewer::restore`. For every waveform ASE-L made (`byase 1`)
the row is found by the name the legend shows for it (the row's name, else its expression; a
stored mark in bars is taken off the stored name first), and where the stored text is not what
`ase::ui::plot_map_expr` hands for that row NOW, the waveform gets the row's text of now and
the name without the mark. The rule fits in the two procs (`ase::ui::viewer_rehand`,
`ase::ui::viewer_rehand_graphs`); the stop rule was not needed. Kept, each by a row: a state
with no such row is handed on byte for byte (CD11; `test_wave_expr_reattach_1734` 35 / 76); a
waveform the user made is untouched; every tab is looked into; the state file is not rewritten
by the load. Measured beside it (`p6.tcl`, display): after the load the session's title has no
` *`, `ase::session_dirty` is 0 and nothing is said; the state file keeps the old texts until
the next Save State. A waveform whose row is refused now, or gone, is restored as stored (the
issue's Limits).

### R2 (the 198 tokens): (a), the engine's limit raised, 198 -> 1998

`#define STACKMAX` in `src/save.c` went from 200 to 2000; `calc::rpn_maxtokens` mirrors it
(1998). It IS one bound: it sizes the two arrays of `plot_raw_custom_data` (`Stack1 stack1[]`,
the parse stack, one entry a token; `double stack2[]`, the value stack, never deeper than the
tokens) and is tested once (`stackptr1 >= STACKMAX - 2`); `ravg_store()` grows by itself; the
`STACKMAX` of `src/hilight.c` is another thing. On the C stack the two arrays are about 128
kilobytes a call. What a long row costs (`p5.tcl`, 50 times each): 757 tokens 9.7 microseconds
a point, 1998 tokens 19.8, 198 tokens 2.5, one signal 0.08; a waveform of the viewer is made
once, so that is paid once a plot.

Why not (b) or (c): neither alone brings the target under 198. With the parts read from
`re(<net>)`/`im(<net>)` the phase of `T/(1+T)` is still about 437 tokens; with products and
ratios carried by their parts about 351, and the dB of it grows (356 where it is 198 today).
A mix of the two with a choice of the shorter form at every step would fit, at the price of
another text for `vf(a)-vf(b)` (rows CD2, CD5, CD8, SM6 and `ase::diff_text`) and a chooser in
the translator; a text grows with its nesting whatever the form, so a bound is met sooner or
later anyway. Left as card F-C6's other option.

The target rows, on `phase_wrap_1986.raw` with `T = (vf(out)-vf(in))/(vf(in)-if(v1))`, all DRAW
with the figures of the signals at every point (band CD9, and Python: below): `T/(1+T)` (196
tokens), `db()` of it (198), `ph()` of it (757), `phaseDegUnwrapped()` of it (764),
`((1+vf(in))*(1+vf(out))-1)/(1+if(v1))-1` (474) and its dB; at the Value (`value(...)` at three
points of the sweep), at the plot button and at the plot after a run (a session with the two
longest rows: the viewer holds their texts, the cells read `wave`, no `not plotted` line), and
in the Calculator window (its postfix is the row's). A row of exactly 1998 tokens draws, one of
2000 is refused. The 316-token text the first cut refused draws (band CD7, turned).

The sentence for what still passes the limit names a cure that can be followed, and the suite
follows it (`1/(1+1/(T))` is shorter than `T/(1+T)` and is the same curve), as printed:
`Cannot evaluate: this expression of AC signals is too long for the engine once its real and imaginary parts are written out (2000 tokens, the limit is 1998): every sum inside a product or a ratio is written out again wherever it is used; write it so that each sum stands once, as 1/(1+1/(x)) for x/(1+x).`
(as printed since the last pass: the example carries the brackets a ratio put in for `x` needs)

FAIL SAFE: `ase::ui::plot_map_expr` asked alone for a typed text that names an AC signal and
that the translator refuses answers the text as one word, which the viewer refuses (row CD9);
it answered the arithmetic of the magnitudes.

Rows of OTHER suites turned for the limit (each quoted 198 or 199 as a literal; each now reads
`calc::rpn_maxtokens` or the C, and holds the same thing at the new bound):

| suite, row | old | new |
|---|---|---|
| `test_calc_engine` CE5 L1 | 210 tokens overflow; the refusal names `210` | the limit plus 12 tokens overflow; the refusal names that count |
| `test_calc_engine` CE13 L1 | `STACKMAX` and the limit are `{200 198}` | `{2000 1998}` |
| `test_calc_engine` CE13 L1 boundary | 198 tokens evaluate to 1, 199 write nothing | the limit evaluates to 1, one token more writes nothing |
| `test_calc_engine` CE13 R607 (three checks) | expressions of 198 and 199 tokens; the clause names `199`, `198`, `197`; `that expression has 199 tokens and the engine takes at most 198` | the same expressions at the limit and one over it; the clause names those counts |
| `test_calc_plot` PL7 (two checks) | a 199-token expression is refused by count | an expression of one token over the limit is |
| `test_calc_cross` CX12 D11 | 300 tokens are refused | the limit plus 102 tokens are |

`test_calc_measure` reads `calc::rpn_maxtokens` itself and needed no change (507 checks).

### R3 (the leading minus): cured

`ase::ui::plot_map_expr` takes a one-word text that starts with a minus sign for the negated
single signal only where the rest IS one signal (`ase::output_is_signal`) or a number; any
other is an expression and goes to the translator, as the row's Value always did. Drawn now,
each by hand and in Python at every point (band CD10): `-vf(lp)+vf(sq)`, `-(vf(lp)-vf(sq))`,
`-vf(lp)/vf(sq)`, `-vf(lp)*vf(sq)`, `-2*vf(lp)`, `-ph(vf(lp)-vf(sq))`, `-db(vf(lp))`, and the
transient `-vt(lp)+vt(sq)` (both transients of the file). Handed byte for byte as before:
`-i(v1)`, `-idc(v1)`, `-vf(lp)`, `-i(c1:n2)`, `-ph(out)`, `-out`, `-5`, a bare `-`, a postfix
text; a row with a measurement call is left as typed (`cross(...)`, and `-value(vf(lp),1000)`,
which was handed `value(v(lp),1000) -1 *`). In a session the two rows of the card get their
curves and no `cannot auto-plot` line.

### R4, R5

R4: `signed` stands and is SAID: point 8 of the issue file, Open 3, card F-C3 (`-x` and `0-x`
differ; with R3 the negative curve is drawn). R5: no mark; card F-C1.

### R6

- `atan2d()` answers 180 for a negative real value whose imaginary part is minus zero (three
  lines in its arm: the minus zero is taken off first); row CD4 `atan2d(-0,-1)`. The comment at
  the define stands.
- `test_ac_sum_of_magnitudes_2019` SM4 has a row that CAN go red for the arithmetic:
  `value(vf(lp)-vf(sq),1000)` is 0.7071 and its cell the figure alone (61 checks now).
- The line about item A in the join section is corrected (A's commit does not edit `src/save.c`).
- F8: defect card F-D3, with steps for a hand, run as typed.

### How each red was taken

- **On the first cut's own build** (this copy before any change of the pass, binary =
  `p2/xschem`), the suite with the new rows: without a display 31 red of 158
  (`p2/red.2043.firstcut.nogui.log`), display 36 red of 164 (`p2/red.2043.firstcut.disp.log`).
  Red there: CD4 `atan2d(-0,-1)` (-180: a matter of C, red on that binary); CD7's two turned
  rows (316 tokens refused); every row of CD9 but the fixture's (the long texts refused, the
  limit 198, the plot's text map answering `v(lp) v(sq) - 1 + ...`, the session's rows `not
  plotted`); CD10's seven AC shapes, the transient, the measurement row and the session row
  (`no curve`, `cannot auto-plot`); CD11's pure rows (`ase::ui::viewer_rehand` did not exist)
  and its three display rows (the old texts, the marks in the legend, -0.2929 and 1.7071).
  These are matters of Tcl taken before the Tcl change, but for CD4 and the limit (C).
- Two rows of that first run were red for the suite's own sake and were repaired before the
  change: the transient's sampler read one dataset (the file holds two), and the cure's own
  text lacked a pair of parentheses; both are green after it with the right figures.
- **The 2019 suite's new SM4 row** is green on the first cut (it has the new arithmetic); its
  red was taken against the code BEFORE the item: the kept binary `p1/xschem.before` with the
  Tcl of `before/` (`prerun2.sh`): `{-0.2929 {-292.9m |a|-|b|}}` (`p2/red.2019.before.nogui.log`).
- **Green before, by design**: the CD10 rows "unchanged at the plot" and the CD11 row "a state
  with no such row byte for byte" say what must not move; band CD12 is the join row.

### The figures against Python

`p2/indep2.py` (complex numbers on the files' bytes) against the samples the product holds for
the text the viewer is handed (`p5.tcl`, `p2/product2.txt`, `p2/compare2.txt`): the sixteen
texts of the pass at every point: the largest difference 2.2e-10 on a figure of 1000 (the
closed-loop gain), 3.5e-11 degrees, 5.8e-12 dB, and 0 on the 202 points of the transient. The
card's figures on the bench: Python on the run's own results file (`p2/card_python.txt`):
98.3299, -0.07757 dB, -0.28421 degrees, 0.68894553 at the last point.

### What I ran on the pass's build (one process tree at a time, the load read before every start)

All PASS, no rerun, no timeout (`logs/batch4_nogui.txt`, `logs/batch5_disp.txt`, and the last
lines of the session for mine and the quiz).

- **Mine** `test_ac_real_difference_2043`: without a display 161 (one `skip:` line: the real
  restore of CD11 needs a display), display 165, `--logdir` 165.
- **The 2019 suite**: 61 / 61 / `--logdir` 61.
- **Named in the rulings, both arms**: `test_wave_expr_reattach_1734` 35 / 76,
  `test_calc_engine` 335 (registered without a display only), `test_calc_skeleton` 630
  (display only), `test_wave_grid` 514 / 768.
- **Without a display**: `test_phase_rows_plot_1986` 189, `test_calc_phase_unwrapped` 14,
  `test_calc_cross` 187, `test_calc_measure` 507, `test_calc_eval_text` 109,
  `test_calc_scratch_reuse` 56, `test_del_negative_arg` 21, `test_divis_zero_1628` 142,
  `test_raw_case_mode` 277, `test_ase_outputs_eval` 73, `test_ase_plot_difference_1727` 53,
  `test_calc_analysis_tokens` 107, `test_calc_event_verbs_1760` 55, `test_calc_strobe_1787`
  102, `test_wave_ac_axes` 54, `test_row_legend_and_value_cell_2020` 27,
  `test_phase_own_strip_2022` 24, `test_reload_row_with_no_curve_2021` 19,
  `test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10,
  `test_ase_simchoice_1395` 31, `test_fluid_capture_1817` pass, `test_ase_plot_row_cure_2023`
  12, `test_ase_plot_outputs` 131, `test_ase_current_repair` 51, `test_home_isolation` 123,
  `test_startup_quiz` 503, `test_issue_stamp` 102, `test_no_untitled_litter` 21;
  `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`; `check_lists.tcl`: no duplicate,
  both lists end in `test_no_untitled_litter`, the bank complete.
- **Display**: `test_phase_rows_plot_1986` 189, `test_row_legend_and_value_cell_2020` 46,
  `test_phase_own_strip_2022` 45, `test_reload_row_with_no_curve_2021` 63, `test_calc_buffer`
  131, `test_calc_pick` 177, `test_calc_plot` 133, `test_calc_widgets` 271,
  `test_del_negative_arg` 24, `test_raw_case_mode` 277, `test_ase_plot_difference_1727` 209,
  `test_calc_analysis_tokens` 112, `test_wave_ac_axes` 67, `test_ase_saved_results_1705` 92,
  `test_ase_simchoice_1395` 31, `test_fluid_capture_1817` pass, `test_ase_plot_row_cure_2023`
  32, `test_wave_viewer` 535, `test_ase_plot_outputs` 295, `test_ase_plot` 161,
  `test_ase_current_repair` 54, `test_no_untitled_litter` 21.
- **Waits on load in the pass**: one of 60 seconds (before `test_wave_grid` without a
  display); every start below 14.

### The cards as typed

F-L1 (its new rows) and F-D3 ran as typed at 1366x768 with a copy of the user's settings
(`reh/logs/typed_F2.txt`; four starts in all: the first three served to make the Calculator
step read the status line itself and not the oldest line of its history; the last is the
record). F-D2, F-C1 to F-C7 have no steps for a hand and say which rows hold them.

### Gaps of the pass

- Not tried: a second ASE-L session window on the bench of an old state; an old state with two
  tabs through the real viewer (the texts of both tabs are held without a display); the cards
  at 1920x1080.
- The legend at 683 pixels with five names cuts the three long names to `vf(o...us)`,
  `-vf...us)`, `db((...))))` (P's ground; the picture `reh/shots/typed_F2_s5.png`).
- The papers of issue 2019 and 1986 were not touched again in the pass.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_F2.md`: the pass holds; 0 high, 1
medium, 4 low) and the rulings `/home/analog/gbs15/R10/rulings10_F2.md` (S1 to S4), 9 December
2026, from 02:12. The second pass's binary was kept FIRST:
`/home/analog/gbs15/R10/F/p3/xschem` (md5 `845436c3dd3d...`). Nothing committed; `snap.sh F 3`
taken.

### S1 (the store of `ravg()` and `del()`): built

`ravg_store` (`src/save.c`) made an array of `last + 1` doubles for EVERY slot of its table up
to the storing token's place (`new_size = i + 4`). It now grows the table with NULL slots and
makes the array of a slot at its first store; a slot never stored to reads 0.0; the clear frees
what was made; an allocation that fails stores nothing (the table by `my_calloc`, whose NULL is
tested, in place of `my_realloc`, which keeps the old table without a word). The figures of
`ravg()` and `del()` are untouched: every row of `test_calc_engine` (335), `test_calc_skeleton`
(630), `test_del_negative_arg` (21 / 24) and `test_divis_zero_1628` (142), the registered
suites whose text holds `ravg`, is green. The comment at `#define STACKMAX` says what the bound
sizes and what the store keeps.

**A row, with no clock and no reading of the process's memory**: band CD13 of
`test_ac_real_difference_2043`. At its clear the store says at debug level 1 how many arrays
it made (`ravg_store(): 1 array(s) of points made for a table of 306`); the row puts `ravg()`
as token 303 of an expression, reads that line through `xschem log`, and holds ONE array for a
table of 306 slots, once for each of the file's two transients; a second check holds that the
samples are those of the same signal with nothing before it. Red first on the kept binary of
the second pass (this copy before the build: `p3/red.2043.pass2.nogui.log`: `{303 {}}`; that
binary says nothing and makes 306 arrays). Measured once beside it, not held by a row
(`p7.tcl`, the reader's file of 50,000 points read only, `/proc/<pid>/status`): `ravg()` as
token 1989: peak 42 MB and 201 ms on this build (40 MB before the call); on the second pass's
binary 802 MB and 501 ms; the same figure both times.

### S2 (the viewer's own check counts the tokens): built, three lines

`wviewer::validate_rpn` refuses a text of more tokens than `calc::rpn_maxtokens`, in the
Calculator's own words (`that expression has 1999 tokens and the engine takes at most 1998`),
right after its `empty expression` line. So a postfix text or a long product over the limit,
which has no sum of AC signals and is not the translator's to refuse, can no longer be handed
to the engine by a caller that skips the Calculator's guard (the engine wrote a column of zeros
for it). Row CD9 ("the viewer's own check takes a postfix text of exactly the limit and refuses
one of a token more"), red first on the Tcl of before the change (`p3/red2.2043.pass2.nogui.log`:
`{1998 {} {}}`). ONE row of another suite turned with it: `test_calc_plot` PL7's control, old
"`wviewer::add_trace` ACCEPTS the expression of one token over the limit" (it answered `{}`),
new "REFUSES it by the same count" (it answers the clause). `calc::rpn_bad_token` counts first,
with its reserve, and asks the viewer's check after: its rows of `test_calc_engine` CE13 are
green as they were. The suites that name `wviewer::validate_rpn` ran on both arms (below).

### S3 (papers)

- The too-long sentence writes its example with the brackets a ratio needs: `1/(1+1/(x))`
  (`calc::ix_msg`; row CD9 quotes it; the suite's own cure text is `1/(1+1/(T))`).
- Issue 2043: the Limits say that the cure goes a part of the way only (the reader's 14 to 44
  percent on five rows; one level of nesting more is refused as typed and as cured, which a new
  check of CD9 holds), that a long row on a long sweep takes its time at the plot, and that a
  text over the limit with no sum is refused by count at every door; "How it is done" says
  what the bound sizes and what the store keeps; the figures in microseconds are out of it.
- `doc/claude/specs/calculator.md`: R504 says that the UI's cap of 200 entries is
  `calc::stk_max` and that the engine's bound is another number, read by CE13; its test table
  says "more tokens than `calc::rpn_maxtokens`". No figure there that nothing re-checks.
- **Time, measured once and held by no row.** Mine (`p5.tcl`, 20 and 21 points, 50 times each):
  757 tokens 9.7 microseconds a point, 1998 tokens 19.8, one signal 0.08. The second reader's,
  on long sweeps: 4.1 and 7.7 microseconds a point on 100,000 AC points; 2.1 seconds for 757
  tokens and 4.9 for 1998 on a transient of a million points; paid once at the plot (a zoom or
  a pan afterwards 14 ms).

### S4 (cards)

- F-D3 says how a hand empties the Calculator's buffer: the button `ClrBuf`, or Control-/ and
  Delete (Control-a and BackSpace do not).
- F-D2, F-C1, F-C2, F-C3 and F-C4 have their hand steps "after step 6 of F-L1, without
  leaving", each with its step to leave; F-C5 and the refusal of F-C6 stay with their rows.
- ALL OF THEM RAN AS TYPED in one start at 1366x768 (`reh/logs/typed_F3.txt`), by keys and
  clicks: F-L1's eight rows as before (`98.33`, `-284.2m`, the minus row drawn); the five rows
  added and the `~` button pressed: thirteen rows, eight in view, the wheel turned down over
  the pane brings its end in view; `value(vf(out) vf(minus) -,1e6)` `96.46`,
  `value(1+vf(out),1e6)` `96.58`, `value(phaseDegUnwrapped(vf(out)/vf(minus)),1e6)` `150.8`,
  `value(-(vf(out)-vf(minus)),1e6)` `-98.33`, `value(0-(vf(out)-vf(minus)),1e6)` `98.33`, each
  the figure by hand and in Python on the run's own file (`p3/card_python.txt`); in the
  Calculator window `atan2d(1,1)` typed, `Eval`: `= 45`; `ClrBuf`: the buffer empty;
  `vf(out)-vf(minus)`: `= 0.68894553  (at the last point)`; Control-/ and Delete: empty;
  `value(vf(out)-vf(minus),1e6)`: the refusal of F-D3; File > `Quit Xschem`, `No`: xschem
  ended; the tree and the settings as the cards say.

### What I ran on the last pass's build (one process tree at a time, the load read before every start)

All PASS, no rerun, no timeout (`logs/batch6.txt` and the last lines of the session).

- `test_ac_real_difference_2043`: without a display 165 (one `skip:` line, CD11's real
  restore), display 169, `--logdir` 169. `test_ac_sum_of_magnitudes_2019`: 61 / 61 /
  `--logdir` 61.
- Named in the rulings: `test_calc_engine` 335, `test_calc_cross` 187, `test_calc_plot` 133
  (display), `test_calc_skeleton` 630 (display), `test_wave_grid` 514 / 768,
  `test_startup_quiz` 503 / 588; the suites whose text holds `ravg`: `test_del_negative_arg`
  21 / 24, `test_divis_zero_1628` 142 (and the engine and skeleton suites above).
- For `wviewer::validate_rpn`: `test_raw_case_mode` 277 / 277, `test_wave_ac_axes` 54 / 67,
  `test_phase_rows_plot_1986` 189 / 189, `test_wave_expr_reattach_1734` 35 / 76,
  `test_ase_plot_outputs` 131 / 295, `test_wave_casemode` 74 / 134, `test_wave_sigsearch`
  146 / 250, `test_ase_plot_row_cure_2023` 12, `test_ase_dialogs` 38, `test_wave_viewer` 535
  (display), `test_calc_widgets` 271 and `test_calc_buffer` 131 (display), `test_calc_measure`
  507, `test_calc_eval_text` 109, `test_home_isolation` 123.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10f` and
  `tclsh tests/headless/issue_stamp.tcl`: clean (the last lines of this pass).
- **Waits on load in the pass**: one of 60 seconds; every start below 14.

### Not done, and what is left

- No row measures the memory itself (S1's row reads the engine's own count; the figures above
  are the measurement).
- Older and seen beside S1, NOT touched: `ravg()`'s walk can read one element past its array
  (`while(stack1[i].prevp <= last ...)` in the `RAVG` arm of `plot_raw_custom_data`, where the
  `del()` arm beside it was bounded with `< last` under issue 0325); with a negative window it
  can. Read in the code, not measured. No figure of this item goes through it.
- Not tried in this pass: the cards at 1920x1080; a second ASE-L session window.
