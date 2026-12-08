# R8-P: an output row `ph(<signal>)` and the Calculator's phase reach the plot, and a ticked row that is left out is named (issue 1986)

Card `phase-output-row-never-reaches-the-plot`, answered `all`. Copy `/home/analog/g8p` (at
`7d7b1da00`, nothing committed). Probes, logs, pictures: `/home/analog/gbs15/R8/P/`.
Issue file: `doc/claude/issues/1986-a-phase-output-row-reaches-the-plot-and-a-row-left-out-is-named.md`.
Number 1986 is used; no other number was taken.

**Procs changed** (full names):
`calc::ix_msg` (two sentences added: `pharg`, `simfn`), `calc::ix_lex` (the `ph(` token),
`calc::ix_primary` (two refusal flags of a `bad` token), `calc::ix_call` (an unknown function
that is a simulator spelling says what to write), `calc::et_plan` (the analysis of a text that
reads a phase column), `ase::ui::plot_map_expr`, `ase::ui::plot_row_refusal`,
`ase::ui::plot_targets` (its answer gains the key `left`; arguments unchanged),
`ase::ui::auto_plot` (says the lines; arguments unchanged), `ase::ui::plot_outputs` (one more
condition on the note `ase: no waveform output has Plot ticked`).

**Procs added:** `calc::ix_simfn_cure`, `calc::ix_ph_tok`, `calc::ix_ph_reads`,
`calc::et_ph_analysis`, `ase::ui::plot_left_lines`.

**The second pass changed and added more** (`wviewer::trace_yunit`, `wviewer::one_call`,
`ase::ui::plot_refusal_cure`, `ase::ui::plot_refused_line`, and others): the full list, the
files and the last `git status` are at the head of `## Pass 2`, at the end of this receipt.

**An older row changed:** `tests/headless/test_ase_plot_outputs.tcl`, band PO9, last row. It
pinned the rule the user's answer replaces ("~ says nothing about the refused rows: the Value
cell is the one place"); it now expects the one line that names the signal row, and still no
line for the measurement row. `doc/claude/specs/ase_l.md` (the R-OUT12 paragraph on such rows)
says the new rule.

**Files:** `src/calculator.tcl`, `src/ase_window.tcl`, `src/startup_quiz_bank.tcl` (three
questions, new topic `ASE-L outputs`: `ase-out-ph-column`, `ase-out-phase-bode`,
`ase-out-left-out-named`), `tests/run_regression.tcl` (one line in `hcases`, one in `dcases`,
each before `test_no_untitled_litter`), new `tests/headless/test_phase_rows_plot_1986.tcl`, the
issue file, this receipt. No C changed; no build needed.

## What is built

"Today" was measured first on the unrepaired code by the suite's first run (below): it is what
the card says, on every point.

1. **A ticked row left out of a plot for its Value is named, once per plot.**
   `ase::ui::plot_targets` lists such rows (`left`: name, expression, the Value's sentence; since
   pass 2 a measurement call whose Value is a sentence is among them);
   `ase::ui::auto_plot` says them through `ase::ui::plot_left_lines`, at the plot of a finished
   run and at the `~` button, in the Command window, in the class of the older `cannot auto-plot`
   line. No flood: rows of one same sentence share one line (four named, the rest counted), at
   most six lines and then one that counts the rest; a count never stands for one row, a last
   line never for one sentence. The status bar's rule is not touched (no line goes over the bar;
   the status word stayed `Status: Ready` in every probe). Where a row is named, the `~` button
   no longer adds `ase: no waveform output has Plot ticked` (it would be untrue; the older rule
   for a row refused for its analysis, band PO7, extended: band PH13).
2. **`ph(<signal>)` is the phase read from the results file (degrees, wrapped).** The
   translator's lexer (`calc::ix_lex`) reads `ph(out)`, `ph(v(out))`, `ph(vf(out))`, `ph(i(v1))`,
   `ph(if(v1))` as a NAME (`calc::ix_ph_tok`), in any case, quoted or not: the Calculator
   computes nothing for it (the file holds a real and an imaginary part; the viewer's C reader
   works the phase out at load and keeps it as a column, which every door then reads). `calc::et_plan` reads such a text in the AC analysis
   (`calc::et_ph_analysis`). The Value reads `wave`; the viewer is handed `ph(out)`, which it
   already drew. With a transient or a DC sweep in view `ase::ui::plot_row_refusal` refuses the
   row with the sentence a `vf()` row gets there (`Cannot plot ph(): the waveform viewer shows
   transient`).
3. **The Calculator's phase verb reaches the viewer.** `ase::ui::plot_map_expr` translates the
   row as typed, before the analysis letter is taken off, and takes the letter off the postfix:
   `phaseDegUnwrapped(vf(out))` is handed over as `ph(out) dup() -180 == 360 * + cph()`, which
   the viewer's engine reads (measured: drawn, on a `deg` strip).
4. **The simulator's other spellings** (`vp`, `phase`, `vdb`, `vm` as a call) are still
   refused, and the sentence now says what to write (`calc::ix_simfn_cure`). The table with
   before and now for each is in the issue file. None was made a function: the language has no
   complex value. `db(out)`, `mag(out)` are as they were; `re(out)`, `im(out)`, `vr`, `vi`,
   `real`, `imag` got their cure in pass 2 (below).

Nothing of the Calculator's arithmetic moved (band PH3: the translations of the verbs read
before are the same texts; the 21 registered `test_calc_*` suites below).

### In the user's form, real simulator (ngspice ver_54, one run at a time), 1920x1080

The throwaway HOME's `.spiceinit` carries `set num_threads=2` (the look's setup); each run took
about 2 seconds and its thread count was not read with `ps`. The display band PR of
`test_ase_plot_outputs` runs the registry's ngspice (ver_50) from the suite's own throwaway
HOME, with that binary's default threads (8 seen): the suite's own way, not changed.

`go.sh` (the start line on a scratch workarea, a copy of the user's settings with the recent
lists cut), `P.tcl`; logs `logs/ua.log` (`test_ac`, first run), `logs/uc.log` (`test_ac`, the
last state of the code), `logs/ub.log` (`cmos_ac_sweep`, rows on `VCC` added in memory),
pictures `logs/p4_*.png`, `p5_*.png`, `p6_*.png`, `p10_*.png`. The status word and the lines
about the plot were read after every run.

| step | `test_ac` |
|---|---|
| the state as saved (op, AC, transient) | `phout` Value `wave`; the viewer shows the transient (`out`, `minus`); Command window: `ase: cannot auto-plot 'ph(out)': Cannot plot ph(): the waveform viewer shows transient`; status `Status: Ready` |
| transient unticked, run | strip `out minus ph(out)`, log X, Y -13 .. 180, no unit (three kinds on one strip, single-plot mode) |
| twelve rows added, run | drawn: `db(vf(out))`, `phaseDegUnwrapped(vf(out))`, `ph(vf(out))`; named as left out, seven lines: `db(out)` with `mag(out)` (one line), `vp(out)`, `phase(out)`, `vdb(out)`, `vm(out)`, `re(out)`, `im(out)`; one older line for `ph(vt(out))` (`Cannot plot vt(): the waveform viewer shows AC`). (The first run, `ua.log`, ended with "1 more ticked rows" for `im(out)`; the bound was changed so that one row is said, not counted, and the last run `uc.log` shows the seven lines.) |
| the Bode plot: only `db(vf(out))` and `phaseDegUnwrapped(vf(out))` ticked, multi-plot, `~` | strip `deg` (180 falling to about -13) and strip `dB` (40 falling to -10), both log X: `logs/p6_test_ac.png` |
| `u` in the Waveforms window, then `U` | `u`: the plot before (one strip, six waveforms); `U`: the two strips again |
| `~` once more | the same two strips; no line |
| only `phout` ticked, `~` | one strip `ph(out)`, log X, unit `deg` |
| only `db(out)` and `im(out)` ticked, `~` | two `not plotted` lines; the note `no waveform output has Plot ticked` is not said; ASE-L's waveforms leave the strip (the older rule for a plot with no row) |

`cmos_ac_sweep`: the same answers on `VCC` (a supply: -700 dB, phase 0); `deg` and `dB` strips;
`u`/`U` the same.

### The suite

`tests/headless/test_phase_rows_plot_1986.tcl`, bands PH1 to PH12, both arms, registered in
`hcases` and `dcases`. **Seen red on the unrepaired code:** the suite's first cut was run before
any source change (`logs/red_unrepaired_nogui.out`): 36 rows red, 21 green (the controls). Red
there: every PH1 row but the control, PH2, the Value, offer and list rows of PH4, PH5, PH6, the
two claims of PH7, the postfix row and the phase map of PH8, PH9, PH10's list. Bands PH11 to
PH13 were added after the build, so **the suite as handed back was run once more against the
unrepaired Tcl**: a share directory `/home/analog/gbs15/R8/P/share0` (rebuilt by `setup.sh`; every file of `src/` by
link, `calculator.tcl` and `ase_window.tcl` from `git show HEAD:`), `XSCHEM_SHAREDIR` pointing
at it: 43 rows red, 24 green (`logs/red_final_unrepaired_nogui.out`); PH11 (no such proc),
PH12 (`unknown function 'ph'`) and PH13 (no line, and the note said) are red there. The 24
green rows are the controls: what must read as it did (PH3, the maps of PH8, the fixtures).

### What ran, on both arms (each through `tests/headless/run_suites.sh`, `nice -n 15 ionice -c 3`, one at a time; logs in `/home/analog/gbs15/R8/P/logs/`)

The machine's load average was 13 to 42 throughout (other sessions' jobs).

**Without a display (`--nogui`)**, `fam_nogui.out`, `fam_nogui3.out`, and the last pass
`final_nogui.out` (after the last source edit, fences last):

- `test_phase_rows_plot_1986`: PASS, 67 checks (the last pass).
- the fences: `test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 419,
  `test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10: PASS.
- the brief's list: `test_ase_core` 696, `test_ase_plot_outputs` 131 (first run: 130 passed and
  PO9's last row red, the row that pinned the old silence; corrected, then PASS),
  `test_ase_replace_keeps_1765` 78, `test_wave_axis_undo_and_follow_1971` 30: PASS.
- the registered `test_calc_*` of this arm, 15 suites: `analysis_tokens` 107, `arg_keys` 6,
  `cross` 187, `engine` 335, `engnum` 20, `eval_text` 109, `event_verbs_1760` 55, `measure` 507,
  `phase_unwrapped` 13, `quotes` 22, `scratch_reuse` 56, `selector_names` 139,
  `stack_gestures` 6, `strobe_1787` 102, `wave_dest` 125: PASS.
- the suites that drive the plot doors: `test_ase_current_repair` 51, `test_ase_outputs_eval`
  73, `test_ase_persist` 64, `test_ase_probe_deck_1724` 230, `test_wave_ac_axes` 54,
  `test_ase_cosim` 342, `test_ase_plot_difference_1727` 53, `test_ase_trnoise_gui_1467` 19,
  `test_ase_window` 72, `test_wave_expr_reattach_1734` 35, `test_wave_grid` 512,
  `test_wave_overlay_latest_1780` 167, `test_wave_reload_1766` 8, `test_wave_subwindows` 302,
  `test_wave_undo_view_1781` 8: PASS.

**On the display arm** (private Xvfb, openbox, 1920x1080), `fam_disp.out`, `own_disp.out`:

- `test_phase_rows_plot_1986`: PASS, 67 checks; once more with `--logdir` (its rows read what
  `ase::echo` was told): PASS, 67 checks (`own_logdir.out`).
- `test_startup_quiz` 504, `test_ase_saved_results_1705` 92, `test_ase_replace_keeps_1765` 274,
  `test_wave_axis_undo_and_follow_1971` 68, `test_ase_current_repair` 54, `test_ase_persist`
  172, `test_wave_ac_axes` 67, `test_ase_plot` 161, `test_wave_viewer` 535: PASS.
- the registered `test_calc_*` of this arm, 11 suites: `analysis_tokens` 112, `arg_keys` 17,
  `buffer` 131, `engnum` 25, `pick` 177, `plot` 133, `quotes` 27, `refusal_ciw` 28, `skeleton`
  630, `stack_gestures` 22, `widgets` 271: PASS.
- `test_ase_cosim` 342, `test_ase_plot_difference_1727` 209, `test_ase_trnoise_gui_1467` 65,
  `test_ase_window` 392, `test_wave_expr_reattach_1734` 76, `test_wave_grid` 766,
  `test_wave_overlay_latest_1780` 801, `test_wave_reload_1766` 43, `test_wave_subwindows` 610,
  `test_wave_undo_view_1781` 50: PASS.
- `test_ase_plot_outputs`: first run TIMEOUT after 400 s (its band PR runs the real bench
  `tb_bandgap` on the registry's ngspice, which took over five minutes at a load average near
  37); rerun once alone with `SUITE_TIMEOUT=900`: PASS, 295 checks, in 8 minutes
  (`po_disp.out`).

Run after the first display batch began and so covered by the last passes only: the edit of
`ase::ui::plot_outputs` (the note), bands PH11 to PH13, and the removal of a dead case in
`calc::ix_simfn_cure`. The last passes: `final_nogui.out` (ten suites, the five fences last,
all PASS), `own_disp.out`, `own_logdir.out`, `po_disp.out`. The display runs of
`test_startup_quiz` and `test_ase_saved_results_1705` were before those three edits and were
not repeated on that arm.

### `git status --short` at hand-back (after the second pass)

```
 M doc/claude/specs/ase_l.md
 M src/ase_window.tcl
 M src/calculator.tcl
 M src/startup_quiz_bank.tcl
 M src/wave_viewer.tcl
 M tests/headless/test_ase_outputs_eval.tcl
 M tests/headless/test_ase_plot_outputs.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1986-a-phase-output-row-reaches-the-plot-and-a-row-left-out-is-named.md
?? doc/claude/left_1915_batch/receipts/R8-P-fix.md
?? tests/headless/data/phase_wrap_1986.cir
?? tests/headless/data/phase_wrap_1986.raw
?? tests/headless/test_phase_rows_plot_1986.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as given.)

A note for whoever writes the next suite on these procs: a row qualified for an analysis the
viewer does not show (`vs(n)*2` on an AC view) is refused by `ase::ui::plot_row_refusal` BEFORE
its Value is read, so it never reaches the rows "left out for their Value"; a fixture for those
needs a sentence with no qualifier of another analysis (`1/0`, `db(lp)`).

The probe folder (pass 2 added `pass2_setup.sh`, which rebuilds the code as the first pass
handed it back and the three mutants of band PH15 as share directories; `P3.tcl`, `P4.tcl` the
user-form probes of the refusal line and its cure; `p5.tcl` the count over every state file;
`P6.tcl` with `batch7.sh` a saved state run as saved): `setup.sh` rebuilds the scratch workarea and the copy of the settings
(removed at hand-back: the copy names the user's other trees); `go.sh <name> <seconds>
P.tcl TAG=<t> [NODE=<n>] [SHEET=<sheet>]` runs the user's form; `p1.tcl` to `p3.tcl` are the
pure probes; `ng/` the small simulator decks; `h.list`, `d.list`, `h2.list`, `d2.list` the
suites of each arm.

## Gaps I know of

- **Not driven on a display:** a second ASE-L session window on the same bench (the lines go
  to the Command window, which the sessions share; nothing is put over a status bar, so nothing
  stands in the other window: read in the code); a campaign under way and `Re-run Point` (the
  lines are said before `ase::ui::viewer_refused` is asked, so a `~` press during a campaign
  says them and then the refusal: read in the code); a block one level down; the Calculator
  window's buffer and its Plot button with `ph(out)` (the same translator: `calc::buf_route
  {ph(lp)}` answers ok, probe `p2.tcl`; the 21 `test_calc_*` suites are the check); the viewer's
  own way of adding a trace.
- **The plots were driven at 1920x1080 only.** No form gained a line; the new lines go to the
  Command window. Where they stand was measured at 1920x1080 and at 1366x768 (`P2.tcl`,
  `logs/va.log`, `logs/vb.log`, pictures `ciw_1920.png`, `ciw_1366.png`): the Command window is
  mapped, its text wraps (`-wrap char`), and each new line is in view after the run from its
  first character to its last (the 158-character `vp` line takes two display lines).
- **The family, not every suite of the two files.** `src/ase_window.tcl` and
  `src/calculator.tcl` hold most of ASE-L and of the Calculator; I ran the suites named below
  (every registered `test_calc_*`, the brief's list, the fences, and every registered suite
  whose text drives `auto_plot`, `plot_outputs` or the unknown-function sentence). The driver's
  full regression is the check for the rest.
- **Other simulator spellings**: corrected in pass 2. What I wrote here in the first pass ("the
  file holds magnitude and phase, and a real or imaginary part would have to be computed") was
  wrong: the viewer's reader holds both parts, and `re(vf(out),ph(out))`, `im(vf(out),ph(out))`
  read them. `re(out)`, `im(out)`, `vr(out)`, `vi(out)`, `real(out)`, `imag(out)` now say that
  spelling. `ip`, `idb` keep the plain unknown-function sentence.
- **A net whose name starts with a digit** is refused inside `ph(...)`.
- **A phase column of another complex analysis** (not AC): `calc::et_ph_analysis` reads the one
  other analysis of a file that has no AC and whose other analysis is not a transient, a DC
  sweep or the operating point. Written from the code, not measured on such a file.
- States of COMMON.md point 32 my item can meet and what each did: no display: both arms of
  the suite, no `winfo`/`wm` in what I added; a state loaded from an older file: the tree's
  `test_ac` and `cmos_ac_sweep` states (in the user's form) and a postfix row (band PH8); a file
  picked by path in Results > Select: every row offered, none named (band PH4); an
  operating-point-only view: nothing filtered, nothing named (the early return of
  `ase::ui::plot_targets`); a failed run: the plot is not reached (unchanged). The others
  (campaign, `Re-run Point`, read-only sheet, autosave off, a run directory that cannot be
  written) do not meet this item's code beyond what is said above, and were not driven.

### What changed that nobody asked for (each is in the issue file's Open list where a designer would notice)

- The translator is shared, so `ph(out)` is read at every door of the Calculator (the buffer, a
  measurement's argument) and the cure sentences for `vp`/`phase`/`vdb`/`vm` appear there too.
- A postfix row with a `ph(...)` token and no analysis letter now reads the AC analysis (before:
  the operating point where the run had one, with an unknown-token sentence).
- On a bench saved with a transient ticked (`test_ac` as saved) every run now puts one
  error-coloured line in the Command window for `phout`, where there was silence (pass 2: the
  line names the row and what to press).
- **In single-plot mode, the default, the bench's own curves are drawn at another scale since
  the phase joined their strip** (not said in the first pass; found by the second reader):
  `test_ac`, transient unticked: the strip of `out` and `minus` had Y 0.31 .. 110 and now holds
  `out`, `minus`, `ph(out)` on Y -13 .. 180 with no unit (his `logs/diff_test_ac.txt`, step 4).
  Kept as built by the driver's ruling (the card's "its curve is on the AC plot"); it is in the
  issue file's Limits and Open 6 (a strip of its own for a phase).
- (First pass: a measurement call with a sentence was not named. Pass 2, by the card's letter:
  it is named; only a row whose Value is a figure gets no line.)
- `~` with only left-out rows ticked no longer says `ase: no waveform output has Plot ticked`.

## Findings

### F1 (low, older, beside the item): `cmos_ac_sweep`'s own row `gain` fails in the viewer

The bench's state holds `{name gain15 expr gain plot 1}`. It is offered and the Command window
gets `ase: cannot auto-plot 'gain': unknown token 'gain' (not an operator/function, number or
raw variable)` at every run (`logs/ub.log`, step 3; the look saw the same). Not cured.

### F2 (low, older): the lines for rows refused for their analysis are not bounded

`ase::ui::auto_plot` says one `cannot auto-plot` line per row qualified for an analysis the
viewer does not show: thirty such rows are thirty lines (seen while writing band PH6: thirty
`vs(n)*2` rows on an AC view). Not changed: it is the older rule and suites pin its wording
(`test_ase_plot_outputs` PO7). Open 3 of the issue file.

### F3 (note): `.save ph(out)` is honoured by the simulator

A plain row `ph(out)` with Save ticked makes the save card `ph(out)` (`ase::output_save_cards`,
probe `p2.tcl`), before and now. ngspice ver_54 saves `v(out)` for it (`ng/t.cir`; its results file listed `v(out)`, the same as `ng/t2.cir` with `.save v(out)`),
so the signal the phase is read from is in the file with save-everything off too. Nothing to cure; written down
because it looked like a sibling.

## What the driver must decide

1. **The join of `tests/headless/test_ase_plot_outputs.tcl` PO9**: its last row changed with the
   rule (above). If another item touched that band, keep the expectation of one `not plotted`
   line.
2. **Eight Open points for the user** are in the issue file (which rows are named; how loud;
   grouping the older lines; the bench as saved shows the transient; degrees where ngspice
   prints radians; `re`/`im`; the wording of the `db(out)` sentence; mixed units on one strip).
   No `owed.sh` entry was filed (the ledger is outside my copy).
3. **Procs shared with other items**: `ase::ui::auto_plot`, `ase::ui::plot_targets`,
   `ase::ui::plot_outputs`, `ase::ui::plot_map_expr`, `ase::ui::plot_row_refusal`. My change to
   each is a few added lines; item V (strips) may meet `ase::ui::auto_plot`.
4. **The time**: the card sized this at 7 to 9 hours; it was built in one pass of about an hour.
   What that bought is in "Gaps I know of": a second reader should drive the Calculator window's
   door and a second session window.

## Pass 2

The second reader's report is `/home/analog/gbs15/driver/verify8_P.md` (no wrong phase curve; 2
MEDIUM, 5 LOW, two points to decide), the driver's rulings `/home/analog/gbs15/R8/rulings8_P.md`.
Every REPAIR was carried out; nothing marked NOT built or KEEP was built. Read 01:01 to
01:57 on 8 December 2026 (the machine's clock). Nothing committed.

**Procs changed in this pass** (full names): `calc::ix_simfn_cure`, `calc::ix_ph_tok`,
`calc::ix_msg` (`pharg` reworded; `phnet`, `phnone`, `aritycure` added), `calc::ix_primary` (two
more refusal flags), `calc::ix_lex` (a `fn` token keeps the name as typed as its third element),
`calc::ix_call` (the name as typed; the call's one argument; the cure of a one-argument `re`,
`im`), `wviewer::trace_yunit`, `ase::ui::plot_targets` (a measurement is listed; a `refused`
entry gains the row's name and what to press after its pair), `ase::ui::auto_plot` (only its
loop over the refused rows: `wviewer::hold_release $key` and the proc's last line are where they
were). **Added:** `wviewer::one_call`, `ase::ui::plot_refusal_cure`, `ase::ui::plot_refused_line`.

**Files of this pass:** `src/calculator.tcl`, `src/ase_window.tcl`, `src/wave_viewer.tcl` (the
unit rule and its helper, nothing else), `src/startup_quiz_bank.tcl` (the first and the third of
the three questions), `tests/headless/test_phase_rows_plot_1986.tcl`, the new fixture
`tests/headless/data/phase_wrap_1986.cir` and `.raw` (1700 bytes, generated once with
`/usr/bin/ngspice -b`), `tests/headless/test_ase_plot_outputs.tcl` (PO7, PO9, PR9),
`tests/headless/test_ase_outputs_eval.tcl` (OE18), `doc/claude/specs/ase_l.md` (the same
paragraph), the issue file (rewritten to the last state; stamped today, Open list of 7).

### Per ruling

Every row named below was seen red on the code as the first pass handed it back: that code was
rebuilt from the reader's own diffs (`Pv/calc.diff`, `Pv/asew.diff` over `git show HEAD:`) as a
share directory, and the suite as it is now was run against it
(`logs/p2_red_on_pass1.out`): 36 rows red (PH2 6, PH9 12, PH10 2, PH14 6, PH16 10), 129 green.
Band PH15 is green there, as it must be: the numbers were right; its own reds are shown below.
The three older rows that follow the new wording (PO7, PO9, OE18) are red on that code by
construction (they pin lines it does not print); they were not run against it.

- **F1 REPAIR, done.** `wviewer::trace_yunit`'s call rule now holds only for a text that IS one
  call, its first parenthesis closing at the text's end (`wviewer::one_call`): `ph(out)` reads
  `deg`, a postfix ending `cph()` reads `deg`, one ending `db20()` reads `dB` (all three as
  before), and whatever is computed from a phase has no unit. Nothing else of the viewer was
  touched. Rows: band PH14, the reader's eighteen texts with the unit each must read, seven more
  beside them, and one on a strip of two traces. Red as handed back: `ph(out) deriv()`,
  `ph(out) abs()`, `ph(out) 3.14159265 * 180 / sin()`, `ph(out) 2 * exp()` (the four of the
  eighteen that read `deg`), `db(v(out)) v(in) sin()` and the strip row. In the user's form
  (`logs/xa.log`, steps 5 and 6): `deriv(ph(out))` alone: a strip with no unit; `ph(out)` alone:
  `deg`.
- **F2 REPAIR, done (the line's text; D2 kept: one line, at each plot).** The line names the row
  as the `not plotted` lines do and ends with what to press:
  `ase: cannot auto-plot 'phout' (ph(out)): Cannot plot ph(): the waveform viewer shows transient; untick the transient analysis and press ~ to plot the AC rows`.
  The cure was measured BEFORE it was worded (`logs/wa.log`: after the run as saved, the
  transient's box unticked through the handler of the click, `~` with no new run: the strip
  holds `out minus ph(out)` on a logarithmic X) and followed again after (`logs/xa.log`, steps 2
  and 3: the line, then the cure, then no line). It is the same line for every row refused for
  the analysis in view, so a `vf()` row has it too (`ase::ui::plot_refusal_cure`: untick every
  ticked analysis that ranks above the row's in `ase::plot_sim_type`; where the row's analysis
  is not ticked, tick it and run; an operating point has no waveform; a row of two analyses gets
  no cure). Rows: band PH16 (the entry, the three lines whole, the cure followed with the
  click's handler and `~`, six shapes of the cure each followed in the state). Two older rows
  pinned the old wording and follow: PO7 of `test_ase_plot_outputs`, OE18 of
  `test_ase_outputs_eval` (each now pins the whole new line). PH7 is as it was (the sentence
  itself did not change). NOT built, as ruled: the line's colour, a word in the Value cell.
  Not touched either: the older line the VIEWER's refusal makes (`ase: cannot auto-plot 'gain':
  unknown token 'gain' ...`, the reader's `gain` card): it still names the expression only.
- **Decide 3 KEEP, nothing built.** Said plainly: under "What changed that nobody asked for"
  above, and in the issue file (Limits, first point, with the reader's numbers: Y 0.31 .. 110
  before, -13 .. 180 now; Open 6, a strip of its own for a phase).
- **Decide 4 REPAIR, done by the card's letter.** `ase::ui::plot_targets` lists every ticked row
  whose Value is a sentence, a measurement included; a ticked measurement whose Value is a
  number is not left out and gets no line. Rows: band PH10 (the list, and the line
  `ase: not plotted: 'm1' (bandwidth(vf(nosuch), 3, "low")): <its sentence>`; a measurement and
  an expression valued a figure get none); PO9's last row follows (both the measurement and the
  signal are named), and so does PR9, its twin on the real bench, which only the display arm
  runs (it went red there first: see the suites). In the user's form (`logs/xa.log`, step 4):
  `ase: not plotted: 'bandwidth(vf(out),3,low)': bandwidth takes 5 arguments.`, and no line for
  `ymax(vf(out))`, whose Value is `1.097951e+02`.
  **How many lines one run prints on the tree's saved states.** Counted two ways.
  (a) Every state file of the tree, 103 (`p5.tcl`, `logs/p5_states.txt`), with no results read:
  the lines that are certain (a row refused for the view, a row whose text is refused before any
  read): at most 1, on two states (`test_ac`: `phout`; `tb_ft_test_2`: its `db(...)` row); 0 on
  the other 101. (b) Twelve states run as saved in the user's form with the real simulator
  (`P6.tcl`, `logs/batch6.txt`, `logs/batch7.txt`). For nine of them the run's own state was
  read after it (results there, not failed, a viewer up; or failed, for the two below); of the
  other three `tb_ft_test_2` printed its line, which only a finished run's plot prints, and
  `test_comparator` and `test_nmos` went busy and came back `Status: Ready`: `test_ac` 1, `tb_ft_test_2` 1, `tb_ft_test` 1 and
  `cmos_ac_sweep` 1 (both the viewer's older line: `ft`, `gain`), `sky130_oscillator` 2 (the
  viewer's older line, two `@m...[id]` rows), `test_comparator`, `test_nmos`, `test_res`,
  `test_diode`, `test_pmos` 0; `tb_diff_amp` and `test_vpp_cap` 0 because the run itself failed
  there (below). **No state measured prints more than three; the most is two**, and no `not
  plotted` line was printed by any saved state as saved. NOT measured: the other states as real runs
  (time), `tb_bandgap` among them.
- **F3 REPAIR, done.** `re(out)`, `im(out)`: `Cannot evaluate: re takes 2 arguments, a magnitude
  and a phase; write re(vf(out),ph(out)).` The same cure for the simulator's `vr`, `vi`, `real`,
  `imag` (same family). Where the argument is not one signal the cure is written with
  `<signal>`, and three arguments keep the plain sentence. Rows: band PH9 (each sentence whole,
  and each cure reads a waveform), band PH15 (`re(vf(out),ph(out))` and `im(...)` equal the
  file's real and imaginary part to 1e-12). The receipt's wrong sentence is corrected in place
  ("Gaps I know of"), and the issue file's old Open 6 is gone (repaired).
- **F4 REPAIR, the half that needs no source, done.** An unknown function comes back as typed:
  `Cannot evaluate: unknown function 'phaseDeg'.` (it read `'phasedeg'`). Rows: band PH9
  (`phaseDeg`, `phaseRadUnwrapped`, `FOO`, `foo`, `VP` with its cure; a known function in upper
  case is read as before). NOT built, as ruled: the cures for `phaseDeg`, `phaseRad`,
  `phaseRadUnwrapped` (Open 5 of the issue file).
- **F5 REPAIR, done.** Three sentences in place of the one that wrote `out`: one word that is
  not a plain name (`in+`, `net-1`, `1out`, `out-minus`): `... If 'in+' is one net, write
  ph(vf(in+)); the phase of an expression cannot be formed.`; an expression: `... the phase of
  an expression cannot be formed ('ph(out*2)').`; nothing between the parentheses: `... and none
  is named.` Rows: band PH2 (each sentence whole; each cure is read as one name).
- **F6 REPAIR, done.** Band PH15 reads the NUMBERS: the samples the viewer's engine holds for the
  text ASE-L hands over, against `atan2(imaginary, real)` in degrees of the fixture's own parts,
  parsed from the binary file in the suite with no help from xschem's reader. The first fixture
  would not do (its only moving phase runs -6 to -63 with no wrap, and every current of it has
  phase 0), so a second one was generated once: `phase_wrap_1986.raw`, whose `out` runs 0 to
  -360 and wraps once and whose `i(v1)` runs -90 to -180. Held: `ph(out)` in four spellings,
  the unwrapped recipe against my own unwrap (past -300 degrees), a current in three spellings
  and its unwrap, `re(m,p)` and `im(m,p)`, `value(ph(out), f)`, and `ph(lp)` of the first
  fixture. **Each goes red for radians, for the magnitude and for the wrong sign**, shown twice:
  in the suite at every run (control rows: the same comparison of `ph(out)*pi/180`,
  `mag(vf(out))`, `-ph(out)` must say DIFFER, for the voltage and for the current), and once by
  hand on the PRODUCT: three copies of `src/calculator.tcl` in share directories whose
  `calc::ix_primary` makes
  `ph(...)` yield radians, the magnitude, the negated phase (`logs/p2_mut_rad.out`,
  `p2_mut_mag.out`, `p2_mut_sign.out`): PH15 red in 11, 11 and 10 rows, the first of them
  `PH15 ph(out): every sample equals atan2 ... -> DIFFER by 170.9` (radians), `174.2`
  (magnitude), `347.9` (sign).
- **F7 REPAIR, done.** "the phase read from the results file (degrees, wrapped)" now stands in
  the product's sentence (`calc::ix_simfn_cure`), in the issue file, in this receipt ("What is
  built", point 2) and in the first quiz question (answer and explanation); the comments of
  `calc::ix_ph_tok` say where the phase is computed. The third quiz question's stem is now the
  row whose Value is a sentence, and its explanation names the other kind of line for a row of
  another analysis; its proof says a measurement is listed.

### What was left, and why

- NOT built by ruling: the colour of the lines and a word in the Value cell (F2); the cures for
  `phaseDeg`, `phaseRad`, `phaseRadUnwrapped` (F4); a strip of its own for a phase (Decide 3);
  the five things met beside the item (`vf(out)-vf(minus)`, `out*2`, `expr1`, `gain`, `cross()`
  on a logarithmic sweep). Each is in the issue file's Open list.
- The count of lines on the saved states is a real run for twelve of them only.
- Not run in this pass on either arm: the registered suites of `src/ase_window.tcl`,
  `src/calculator.tcl` and `src/wave_viewer.tcl` beyond the family named under "Suites of this
  pass" (the driver's full regression is the check). A display-only band of an older suite
  pinned what a ruling changed (PR9) and showed only there: another such band in a suite I did
  not run is possible.

### Findings of this pass

#### P2-F1 (low, beside the item, not looked into): two saved states fail in the simulator on the scratch workarea

`tb_diff_amp` and `test_vpp_cap`, run as saved in the user's form with the ngspice ver_54 copy:
`Status: Error`, `ase: simulation failed (exit 1)`, every Value `Run failed (exit 1); see the
log` (`logs/batch6.txt`; to see it: `./setup.sh`, then `./batch7.sh tb_diff_amp`). Whether the
bench or my workarea is at fault was not looked into. No plot line is printed (a failed run
plots nothing), so it does not move the count above.

#### P2-F2 (low, older): the viewer's own refusal line is unbounded and names no cure

`sky130_oscillator` as saved prints two lines `ase: cannot auto-plot '@m.x4.xm1...[id]': unknown
token ...` at every run, `tb_ft_test` one (`ft`), `cmos_ac_sweep` one (`gain`): the line made
where `wviewer::add_trace` refuses a row. It is the reader's `gain` card (NOT built).

### Suites of this pass (both arms; `logs/p2_*.out`)

Each through `tests/headless/run_suites.sh`, `nice -n 15 ionice -c 3`, one at a time, after
the last source edit of this pass (the load average went from 11 to 41 meanwhile).

**Without a display (`--nogui`)**, `logs/p2_fam_nogui.out`, 28 suites, all PASS:
`test_phase_rows_plot_1986` 165 checks (67 after the first pass), `test_ase_plot_outputs` 131,
`test_ase_outputs_eval` 73, `test_wave_ac_axes` 54, `test_wave_axis_undo_and_follow_1971` 30;
the fifteen `test_calc_*` of this arm (`analysis_tokens` 107, `arg_keys` 6, `cross` 187,
`engine` 335, `engnum` 20, `eval_text` 109, `event_verbs_1760` 55, `measure` 507,
`phase_unwrapped` 13, `quotes` 22, `scratch_reuse` 56, `selector_names` 139, `stack_gestures` 6,
`strobe_1787` 102, `wave_dest` 125: the same counts as before the pass);
`test_ase_current_repair` 51, `test_ase_replace_keeps_1765` 78, `test_ase_core` 696; the fences
`test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 419,
`test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10.

**On the display arm** (private Xvfb, openbox, 1920x1080), `logs/p2_fam_disp.out`, 9 suites, all
PASS: `test_phase_rows_plot_1986` 165 (and 165 with `--logdir`, `logs/p2_own_logdir.out`),
`test_wave_ac_axes` 67, `test_wave_axis_undo_and_follow_1971` 68, `test_calc_plot` 133,
`test_wave_viewer` 535, `test_startup_quiz` 504, `test_calc_buffer` 131, `test_calc_refusal_ciw`
28, `test_calc_analysis_tokens` 112. `test_ase_plot_outputs` with `SUITE_TIMEOUT=900`:
three runs. The first TIMED OUT at 900 s with the load average near 45 (it was inside the real
bench's simulation; `logs/p2_po_disp.out`). The rerun, alone, was **RED in one row, and the
red was made by this pass**: band PR9, a display-only band (PO9's twin on the real bench), still
pinned "nothing repeats the Value cell as an error" for a ticked MEASUREMENT whose Value is a
sentence, which Decide 4 now names (`logs/p2_po_disp2.out`: `ase: not plotted: 'R_refused'
(settlingTime(vt(nosuch), 100u, 1, 0, 0, 0, time, time)): Settling time: the expression has no
value at the time '100e-6' -- no two samples bracket it.`). PR9's row follows the ruling as PO9
does (the one line, whole; still no viewer, no `cannot auto-plot`). Third run: PASS, 295 checks
(`logs/p2_po_disp3.out`). It showed on the display arm only, so the other display suites that
drive the plot doors were run after it: `logs/p2_fam_disp2.out`, 14 suites, all PASS: `test_ase_replace_keeps_1765` 274,
`test_ase_plot` 161, `test_ase_current_repair` 54, `test_ase_persist` 172,
`test_wave_overlay_latest_1780` 801, `test_wave_subwindows` 610, `test_ase_window` 392,
`test_ase_cosim` 342, `test_ase_plot_difference_1727` 209, `test_ase_trnoise_gui_1467` 65,
`test_wave_expr_reattach_1734` 76, `test_wave_grid` 766, `test_wave_reload_1766` 43,
`test_wave_undo_view_1781` 50; and the seven `test_calc_*` of the display arm not yet run in
this pass (`logs/p2_calc_disp.out`): `arg_keys` 17, `engnum` 25, `pick` 177, `quotes` 27,
`skeleton` 630, `stack_gestures` 22, `widgets` 271: all PASS.

**The fences as the last step**, `--nogui`, twice: after the last source edit
(`logs/p2_fences_last.out`: `test_phase_rows_plot_1986` 165, `test_ase_plot_outputs` 131,
`test_ase_outputs_eval` 73, `test_wave_ac_axes` 54, `test_issue_stamp` 102,
`test_home_isolation` 123, `test_startup_quiz` 419, `test_ase_saved_results_1705` 79,
`test_registered_banner_1626` 10) and again after PR9's row was changed, the last edit of any
test (`logs/p2_fences_last2.out`: `test_ase_plot_outputs` 131, `test_phase_rows_plot_1986` 165
and the five fences): all PASS. `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.

### What the driver must decide (pass 2)

1. Older rows changed with the rulings: PO7 (the refusal line's wording) and PO9, PR9 (Decide 4)
   of `tests/headless/test_ase_plot_outputs.tcl`, OE18 of
   `tests/headless/test_ase_outputs_eval.tcl` (the wording). Keep them at the join.
2. A new committed fixture: `tests/headless/data/phase_wrap_1986.cir` and `.raw` (1700 bytes).
3. `src/wave_viewer.tcl` is now among the item's files (item V's file): `wviewer::trace_yunit`
   and the new `wviewer::one_call`, nothing else.
4. The cure of the refusal line is general (every refused row, every pair of analyses), built
   from `ase::plot_sim_type`'s ranking; measured in the user's form only for the transient over
   AC rows, the other five shapes in the state (band PH16).

## Pass 3

The reader's closing read of pass 2 is the section `## Closing read of pass 2` of
`/home/analog/gbs15/driver/verify8_P.md` (every repair holds, the numbers have not moved; C1
MEDIUM, C2 and C3 LOW). The driver's points: C1 and C3 REPAIR, C2 keep with one line in the
issue's Limits, everything else kept. Read 02:19 to 02:27 on 8 December 2026. Nothing committed.

**Procs changed in this pass:** `calc::ix_simfn_cure` (the cure keeps the argument's family),
`calc::ix_ph_tok` (a quoted name is one name). Nothing else of the product. **Files:**
`src/calculator.tcl`, `tests/headless/test_phase_rows_plot_1986.tcl` (rows in bands PH2 and
PH15), the issue file (two table and Limits lines, the C2 line), this receipt.

- **C1 REPAIR, done.** The cure a sentence writes for a real or imaginary part, a phase, a
  magnitude or a dB of a CURRENT is the current's own spelling: `re(if(v1))`, `im(i(v1))`,
  `vr(if(v1))`, `imag(I(v1))` answer `... write re(if(v1),ph(if(v1))).` (or `im(...)`),
  `vp(i(v1))` and `phase(if(v1))` answer `write ph(if(v1)), the phase read from the results file
  (degrees, wrapped), or phaseDegUnwrapped(if(v1)).`, `vm(if(v1))` `mag(if(v1))`, `vdb(i(v1))`
  `db(if(v1))`. A voltage's cures are the texts they were. A spelling that works exists for a
  current, so no sentence had to say that none does. Rows, in band PH15 on the fixture whose
  `i(v1)` has a phase: for each of the eight texts the sentence whole, then THE CURE AS WRITTEN,
  taken out of the sentence, evaluated through the engine and compared with the file's own
  real part, imaginary part, magnitude, dB, phase or unwrapped phase of `i(v1)` (parsed from the
  binary file in the suite); a control that the old cure `re(vf(v1),ph(v1))` is not the
  current's real part; a control that a voltage keeps its cure.
- **C3 REPAIR, done, by accepting it.** `ph("in+")`, a quoted name, is one name by the user's own
  mark: it is read as the name `ph(vf("in+"))` is read as (the same characters are taken:
  anything but a blank, a parenthesis, a quote or a comma). Rows in band PH2: for each of the
  four odd names the quoted spelling routes to the one name, equal to the `vf("...")` route; a
  quoted plain name still reads its waveform; quotes around a text with a blank are still
  refused.
- **C2 KEEP, nothing built.** One line in the issue file's Limits: "press ~" is not the cure
  where the row's analysis was ticked after the last run; the line after it says to run.
- Kept as the reader weighed them, untouched: the six cure shapes, the changed older rows, the
  viewer's unit rule, the fixture.

**Seen red first:** the suite as it is now against the Calculator as pass 2 handed it back (the
two changed blocks put back in a copy of `src/calculator.tcl`, a share directory, removed
after): 20 rows red, 169 green (`logs/p3_red_on_pass2.out`): PH15 16 (the eight sentences, the
eight written cures, among them `the cure as written, re(vf(v1),ph(v1)), evaluated ... DIFFER
by 0.00099998888902029`: the old cure was read, as another curve, with no word), PH2 4 (the
quoted names).

**Suites of this pass** (`logs/p3_*.out`, each through `run_suites.sh`, one at a time):
without a display (`--nogui`): `test_phase_rows_plot_1986` 189 checks (165 after pass 2),
`test_ase_outputs_eval` 73, `test_ase_plot_outputs` 131, `test_calc_eval_text` 109,
`test_calc_phase_unwrapped` 13, `test_calc_measure` 507, `test_calc_engine` 335: PASS. On the
display arm (private Xvfb, openbox, 1920x1080): `test_phase_rows_plot_1986` 189 (and 189 with
`--logdir`), `test_ase_outputs_eval` 73, `test_ase_plot_outputs` 295 (`SUITE_TIMEOUT=900`; it
took under three minutes, the load average being near 10), `test_calc_plot` 133,
`test_calc_buffer` 131, `test_startup_quiz` 504: PASS. The fences as the last step, after the
last edit of any file (`logs/p3_fences_last.out`, `--nogui`): `test_phase_rows_plot_1986` 189,
`test_startup_quiz` 419, `test_issue_stamp` 102, `test_home_isolation` 123,
`test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10: PASS.
`tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.

**What the driver must decide (pass 3):** nothing new. C3 was cured by accepting the quoted
name rather than by a sentence (the driver's point allowed either).
