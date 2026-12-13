# R14-N1 — issue 2282: the mismatch of two equal FETs, sigma(dVGS), in the OP Analyzer (builder's receipt)

Copy `/home/analog/g14n1` (linked worktree at `764c0bf5d`), nothing committed. Folder of the
working papers: `/home/analog/gbs15/R14/N1` (named below as `N1/`). Started 01:45:26 MST on
13 December 2026 by `date`; waited 240 s at the guard in all (120, 60 and 60 s, during
the last runs). Closed at 03:09:07 by `date`, inside the 140 minutes.

**Procs changed** — `src/opa.tcl`: `opa::new`, `opa::destroy`, `opa::connect`,
`opa::is_given`, `opa::_solved`, `opa::design_knobs`, `opa::knob_range`, `opa::design_on`,
`opa::design_off`, `opa::_seek_sig`, `opa::_seek_turn`, `opa::_seek_end`, and the list
`opa::derived`. `src/opa_window.tcl`: `opaw::build`, `opaw::build_design`,
`opaw::refresh_rows`, `opaw::refresh_design`, `opaw::use_as_knob`, `opaw::field_tip`.

**Procs added** — `src/opa.tcl`: `opa::design_knob`, `opa::_tied`, `opa::_mm_files`,
`opa::mm_scan`, `opa::_mm_scan`, `opa::mm_deck`, `opa::mm_note`, `opa::row_note`,
`opa::_mm_drop`, `opa::_mm_off`, `opa::_mm_connect`, `opa::_mm_cb`, `opa::_mm_loaded`,
`opa::_mm_ask`, `opa::_mm_answer`, `opa::_mm_figure`, `opa::_mm_into`, `opa::_mm_back`;
the variables `opa::mm_on`, `opa::mm_max`, `opa::mm_eps`, `opa::mm_dv`, `opa::mm_words`,
`opa::mm_scans`. `src/opa_window.tcl`: `opaw::note_width`, `opaw::rows_tip`.

**Files** — changed: `src/opa.tcl`, `src/opa_window.tcl`, `src/startup_quiz_bank.tcl`,
`tests/headless/test_opa_engine.tcl`, `tests/headless/test_opa_window.tcl`,
`tests/run_regression.tcl`, `doc/claude/specs/op_analyzer.md`. New:
`tests/headless/test_opa_mismatch_sigma_2282.tcl`, the issue file
`doc/claude/issues/2282-op-analyzer-mismatch-of-two-equal-fets-sigma-dvgs-shown-and-usable-as-a-target.md`,
this receipt. Outside the tree: the look card `/home/analog/gbs15/R14/cards/N1_look.md`.

## What is built

1. **The row.** The OP Analyzer's table has a new row `sigma(dVGS)`, the first under
   `-- computed --`, straight after the summary rows. It is the standard deviation of the
   DIFFERENCE of the gate voltages of two transistors of this size, each carrying this drain
   current at this drain and bulk voltage. It is written as the window writes a small
   quantity (`5.96m` is 5.96 mV); `ref` and `change` work as for every row. To the right of
   the figures, in a column of its own, stand the user's words `2 FETs eq size`.
2. **Where the figure comes from: the model, by a quick deterministic simulation, never a
   Monte Carlo run.** `opa::mm_scan` reads the device's sub-circuit through the library's own
   include lines and finds every random draw written `agauss(a, b, c)`. `opa::mm_deck` writes
   a copy of that sub-circuit in which each draw is a parameter (0 unless a twin sets it) and
   a small deck of twins of the device, all held at the solved gate, drain and bulk voltage:
   two with the gate 1 mV up and down (the transconductance), and two per draw with that draw
   a tenth of a standard deviation up and down (the current it moves). A second ngspice runs
   that deck beside the device's own; after every solve `opa::_mm_ask` puts the twins at the
   solved point and `opa::_mm_figure` works out, per draw, the gate voltage that draw is
   worth at the same current, and the row is the root of the sum of their squares times the
   root of two. Every draw the model applies is in it, each at its own strength at this
   operating point.
3. **No mismatch term: words, no number.** `no mismatch model` (the sub-circuit makes no
   draw), `mismatch model not read` (a draw in a form the analyzer does not step: another
   function, a nested sub-circuit, more than twelve draws, a model the libraries do not hold),
   `no mismatch here` (draws that move nothing in this corner), `not worked out` (the second
   ngspice did not answer; the tip of the table gives the reason), `switched off`
   (`opa::mm_on 0`). The other rows are what they were in each of these.
4. **As a target.** The row is a target of design mode like any other computed row (the
   right-click entry `Set sigma(dVGS) as target`, the list of the Design row). With the knob
   `W` the tool finds the width that gives the asked figure.
5. **The area as the knob.** The knob list of the Design row has a new entry `W*L`, after
   the sizes and counts: the width is turned and the length follows it at the W/L the two
   had when the knob was chosen. The sentence names both
   (`W = 187.77 gives sigma(dVGS) 999.7u (asked 1m; the next W is past it)  (15 solves, 3165 ms); L = 0.32 (W/L kept)`).
   While it is the knob the field of L is a found one and its tip says so. It works for every
   target, not this row alone. Design mode took it without a change of its structure: the
   knob stays one input (W); `opa::_seek_turn` sets L from `opa::_tied`.
6. **One tip-of-the-day question** `opa-pair-mismatch` (topic `OP Analyzer, matching`), the
   spec's new section 3.8, the stamped issue file, the suite on three arms, registered in
   both lists.

Not touched: the ledger questions `op_analyzer_apply_cmds` and `op_analyzer_stop` (Stop
works with the row and with `W*L`: tried, below).

## How the figure was checked (COMMON point 66)

**Against what.** Monte Carlo runs of the PDK's own model in its mismatch corner
(`MC_MM_SWITCH=1`, the model's own `AGAUSS` draws): 600 devices per run, each held at
VDS 0.9 V and swept in VGS; per device the VGS at which it carries the reference current
(the engine's solved current at that point) by log-linear interpolation; the standard
deviation of the difference over 300 pairs (device i with device i+300). The error of such
an estimate is 4.1 % of it (one standard deviation). Scripts: `N1/mc/mc.tcl` (drives the
product's engine, corner tt, then writes and runs the Monte Carlo deck) and `N1/mc/mc.py`.
**Devices:** `sky130_fd_pr__nfet_01v8` and `sky130_fd_pr__pfet_01v8` of this tree.
**Sizes:** W/L 1/0.15, 4/0.5, 20/2. **Operating points:** nfet VGS 0.40 / 0.65 / 1.20 V,
pfet VSG 0.80 / 1.05 / 1.60 V (gm/id from 25.8 down to 1.8). **Simulators:** the user's
ngspice build (through `~/.local/bin/ngspice`) and the stock `/usr/bin/ngspice`. The
row is the same on both simulators to the three decimals of the tables
(`more_one_fork_21_table.txt` against `more_one_stock_5_table.txt`, all eighteen points).
The first three tables were made while the twins' answers were read at six figures (C17):
their row figures differ from the later ones in the fourth figure (4.220 then, 4.224 now)
and, there only, between the simulators at one point (0.755 and 0.752 mV).

The first set (the user's build, its own seed), whole. `hand` is the PDK's coefficient over
the root of the area times the root of two (and the nfet's three size factors):

| type W/L | bias V | gm/id | row mV | hand mV | Monte Carlo mV (±1 sd) | row / MC | z |
|---|---|---|---|---|---|---|---|
| nfet 1/0.15 | 0.40 | 25.6 | 28.997 | 28.868 | 27.914 ± 1.141 | 1.039 | +0.95 |
| nfet 1/0.15 | 0.65 | 19.7 | 29.027 | 28.868 | 27.950 ± 1.143 | 1.039 | +0.94 |
| nfet 1/0.15 | 1.20 | 3.3 | 30.579 | 28.868 | 29.441 ± 1.204 | 1.039 | +0.95 |
| nfet 4/0.5 | 0.40 | 25.8 | 3.939 | 3.962 | 3.792 ± 0.155 | 1.039 | +0.95 |
| nfet 4/0.5 | 0.65 | 19.0 | 3.936 | 3.962 | 3.791 ± 0.155 | 1.038 | +0.94 |
| nfet 4/0.5 | 1.20 | 3.0 | 4.220 | 3.962 | 4.067 ± 0.166 | 1.038 | +0.92 |
| nfet 20/2 | 0.40 | 25.2 | 0.751 | 0.751 | 0.724 ± 0.030 | 1.038 | +0.94 |
| nfet 20/2 | 0.65 | 16.0 | 0.755 | 0.751 | 0.726 ± 0.030 | 1.041 | +1.00 |
| nfet 20/2 | 1.20 | 2.8 | 0.824 | 0.751 | 0.794 ± 0.032 | 1.038 | +0.92 |
| pfet 1/0.15 | 0.80 | 9.2 | 18.730 | 21.383 | 18.044 ± 0.738 | 1.038 | +0.93 |
| pfet 1/0.15 | 1.05 | 4.6 | 17.494 | 21.383 | 16.859 ± 0.689 | 1.038 | +0.92 |
| pfet 1/0.15 | 1.60 | 1.8 | 20.042 | 21.383 | 19.342 ± 0.791 | 1.036 | +0.89 |
| pfet 4/0.5 | 0.80 | 17.7 | 5.839 | 5.856 | 5.624 ± 0.230 | 1.038 | +0.94 |
| pfet 4/0.5 | 1.05 | 13.5 | 5.851 | 5.856 | 5.635 ± 0.230 | 1.038 | +0.94 |
| pfet 4/0.5 | 1.60 | 2.9 | 6.258 | 5.856 | 6.028 ± 0.246 | 1.038 | +0.94 |
| pfet 20/2 | 0.80 | 20.4 | 1.318 | 1.309 | 1.269 ± 0.052 | 1.038 | +0.94 |
| pfet 20/2 | 1.05 | 16.6 | 1.321 | 1.309 | 1.272 ± 0.052 | 1.038 | +0.94 |
| pfet 20/2 | 1.60 | 3.4 | 1.413 | 1.309 | 1.362 ± 0.056 | 1.037 | +0.91 |

Read with care: the user's build with its own seed, and either simulator with a seed
given, draws the same sequence in every run whatever the device, so the eighteen rows of
such a set are ONE sample, not eighteen (the ratio is the same in every row). The
independent samples are the sets:

| draws | simulator | seed | points | row / MC: least | most | mean | largest z | file |
|---|---|---|---|---|---|---|---|---|
| one | the user's build | its own | 18 | 1.036 | 1.041 | 1.038 | +1.00 | `fork_table.txt` |
| one | the user's build | 7 | 18 | 0.975 | 0.980 | 0.977 | -0.62 | `fork7_table.txt` |
| one | stock | its own | 18 | 0.983 | 1.054 | 1.014 | +1.31 | `stock_table.txt` |
| two | the user's build | its own | 9 | 1.061 | 1.114 | 1.095 | +2.78 | `two_table.txt` |
| two | the user's build | 7 | 9 | 0.989 | 1.073 | 1.028 | +1.78 | `two_seed7_table.txt` |
| two | the user's build | 11 | 9 | 0.912 | 1.021 | 0.938 | -2.16 | `two_seed11_table.txt` |
| two | stock | its own | 9 | 0.965 | 1.017 | 1.001 | -0.86 | `twostock_table.txt` |
| one | the user's build | 21 | 18 | 1.068 | 1.070 | 1.068 | +1.71 | `more_one_fork_21_table.txt` |
| one | the user's build | 22 | 18 | 0.970 | 0.972 | 0.971 | -0.72 | `more_one_fork_22_table.txt` |
| one | the user's build | 23 | 18 | 1.044 | 1.045 | 1.045 | +1.11 | `more_one_fork_23_table.txt` |
| one | stock | 5 | 18 | 0.949 | 0.950 | 0.950 | -1.26 | `more_one_stock_5_table.txt` |
| two | the user's build | 21 | 9 | 1.023 | 1.055 | 1.040 | +1.34 | `more_two_fork_21_table.txt` |
| two | the user's build | 22 | 9 | 0.974 | 1.000 | 0.988 | -0.62 | `more_two_fork_22_table.txt` |
| two | the user's build | 23 | 9 | 0.932 | 1.069 | 1.023 | +1.68 | `more_two_fork_23_table.txt` |
| two | the user's build | 24 | 9 | 0.956 | 0.988 | 0.971 | -1.06 | `more_two_fork_24_table.txt` |
| two | the user's build | 25 | 9 | 1.008 | 1.017 | 1.012 | +0.40 | `more_two_fork_25_table.txt` |
| two | the user's build | 26 | 9 | 1.007 | 1.026 | 1.018 | +0.64 | `more_two_fork_26_table.txt` |
| two | stock | 5 | 9 | 0.979 | 1.044 | 1.017 | +1.07 | `more_two_stock_5_table.txt` |
| two | stock | 6 | 9 | 1.026 | 1.056 | 1.034 | +1.36 | `more_two_stock_6_table.txt` |

("one" is the PDK's own model, eighteen points a set: both types, three sizes, three
operating points. "two" is the two-draw model described below, nfet, nine points a set.
The stock simulator with its own seed draws anew in each run, so its rows differ; with a
seed given it repeats too. The sets named `more_*` were run at the end, each over the raw
files of the one before, by `N1/mc/more.sh`; `N1/mc/sets.py` prints this table.)

**By how much it differs.** Over the seven sets of the PDK's own model the row is on
average 0.9 % above the Monte Carlo figure; the sets scatter by 4.4 % around that (300
pairs give 4.1 %), so that mean is known to 1.7 %. Over the twelve sets of the two-draw
model it is 1.4 % above, known to 1.1 %. The set furthest off is the first two-draw one
(9.5 % in its mean, 2.3 of its own standard deviations; one point of it at +2.78); of
nineteen sets two have a point beyond two standard deviations (+2.78 and -2.16), where
about one is expected. So no
difference is shown, and one above about 4 % is excluded for these devices, sizes and
points. These runs cannot tell a row that is right to 1 % from one that is 3 % off: that
would take about ten times as many sets.

**The hand value is NOT the row** (road (a) against road (b), the driver's 2 % rule): the
two agree within 1 % only for the long and wide device at a low current. At 1.2 V the row is
6 to 10 % above the hand value on every nfet size; on the short pfet it is 6 to 18 % BELOW
(17.494 against 21.383 mV at VSG 1.05). The Monte Carlo runs agree with the row, not with
the hand value (the short pfet: 16.859, 17.916 and 17.775 mV in three sets). So road (a) was
not taken, and row S10 of the suite fences the difference.

**A model with two draws, made for the check** (`N1/mc/nfet_two_draws.spice`: the tree's
nfet with a second draw, into the mobility, `mulu0 = 1 + 0.03 * AGAUSS(0,1,1)/sqrt(l*w*mult)`
under the same switches), nfet only, the same sizes and points. The row there is 29.291,
29.515, 37.082 / 4.111, 4.244, 9.104 / 0.798, 0.862, 2.381 mV: the second draw is worth
little in weak inversion and most of the figure in strong inversion (9.104 against 4.220 mV
at 4/0.5), which is what a draw into the mobility does. The sets are in the table above.

Tables, one file per set: `N1/mc/fork_table.txt` (copied from the run's output: its raw
files were gone before the table was a file), `fork7_table.txt`, `stock_table.txt`,
`two_table.txt`, `two_seed7_table.txt`, `two_seed11_table.txt`, `twostock_table.txt`, and
the later sets named in the table.

**Other PDKs.** `gf180mcuD`: the analyzer does not open on a gf180 device of this tree
at all, and did not before this item: on the tree's own bench `test_nfet_03v3` the command
`op_analyze M1 output=sigma(dVGS)` answers `M1 has W=0.22u, and that does not lead to a
number through the cell's parameters or the design variables. Not handled in this version.`
(`N1/gf_probe.tcl`, `N1/gf_probe.log`). So no gf180 device gets a row today, checked or
not. For the day it opens there, from the text only: its FET sub-circuit makes two draws
(threshold and mobility), each `agauss(0, var, 1)`, which `opa::_mm_scan` reads (two
draws found); both are multiplied by the PDK's own switch `sw_stat_mismatch`, 0 in its
default settings, so the row would say `no mismatch here` unless the deck switches it on
(only sky130's `MC_MM_SWITCH` is taken as on, C7).
`ihp-sg13g2`: the analyzer does not open on an IHP transistor either (the spec's "Not built
yet"). From the text only: its mismatch library writes four draws with an expression as
the third value, which the row does not step (`mismatch model not read`); its plain
library makes none (`no mismatch model`).

**The tree's sky130, model by model, by the text** (`N1/scan_sky.tcl`, `opa::_mm_scan` on
each sub-circuit of `models_fet/`; this holds for the CONTINUOUS library this tree holds,
`libs.tech/combined`: with the open PDK's binned library no FET gets a figure, see the
repair pass, R4): fifteen FET models get a figure, each from one draw
(the 1.8 V devices and their lvt/hvt/esd kinds, `nfet_03v3_nvt`, `nfet_05v0_nvt`, the
`g5v0d10v5` devices, the two `g5v0d16v0_base`); seven get `mismatch model not read` (the
20 V devices and the two `g5v0d16v0` wrappers, which call a second sub-circuit). Run
against Monte Carlo: `nfet_01v8` and `pfet_01v8`; run in the look: `nfet_01v8_lvt`. The
other twelve have the same one draw in the same form and were not run.

## The rows, and how each was seen red on Before

Suite `tests/headless/test_opa_mismatch_sigma_2282.tcl`:

* **M1–M4c** (no simulator): the row's place and name, the number's form and the words, a
  row without a figure, the arithmetic of `opa::_mm_figure` (one draw; 3 mV and 4 mV are
  5 mV times the root of two; a gate that moves no current gives words).
* **K1–K4** (no simulator): the knob list with `W*L`; with it the length follows and is not
  the user's; the width's range where the length stays in its limits; with `W` alone or
  design mode off the length is the user's again.
* **M5–M10** (the tree's model text): one draw found in the nfet through the include lines;
  the copy has it as a parameter and no draw left; the twins' deck; a model with no draw; a
  draw in another function or form; two draws; a nested or absent model.
* **S1–S14, once per simulator** (the user's build and the stock one; a second simulator
  that is the same program or missing prints `skip: S1.2`): S1 nfet 20/2 at 0.4 V within 1 %
  of the hand value, words beside it; S2 four times the width is half, ref and change; S3
  target 0.5 mV by W met within 1 %; S4 a target out of reach: the sentence; S5 pfet, and
  the same figure in corner tt_mm; S6 a model without a term: words, no second ngspice, the
  row refused as a target with no value; S7 the second ngspice gone: `not worked out`, the
  rest solved; S8 closing ends both ngspice; S9 the device's own values identical with the
  row switched off; S10 the short nfet at 1.2 V is 4 to 8 % above the hand value; S11 target
  by `W*L`: met, W/L kept, the area as the root-of-area rule asks, gm/id kept; S12 out of
  reach by `W*L`; S13 design mode off; S14 the commands `op_analyze` and `op_design` take the
  row, and `knob=W*L` is refused in one sentence (added after the suite's run on Before; seen red on
  Before's engine under `tclsh`, `N1/before/s14_red.log`: `the operating point has no row
  named sigma(dVGS)`).
* **W1–W6** (display only; `skip:` on `--nogui`): the row in the window's table, its
  figure and words, the column's width inside the window, the tip, right-click > Set as
  target and half the figure found, `W*L` from the knob list with the field of L found.

**Red on Before** (`N1/before/red_display.log`: Before's `src/opa.tcl` and
`src/opa_window.tcl`, from `git show HEAD:`, sourced over the built xschem on the display
arm, the new procs answering ABSENT): 0 rows green, 44 lines FAIL: every M, K and S row on
both simulators, and W1, which raised `Item dvgs_sigma not found`. W2 to W6 were not
reached one by one: they read the same table item W1 found absent (a gap, below).

Rows of existing suites turned, each with a comment naming issue 2282:
`test_opa_engine.tcl` W1, W2, W4 (the list of computed rows now starts with `dvgs_sigma`),
G1, G5, G10 (they count ngspice processes: an analyzer now has two; 2, −2, −2), and the
stand-in for `opserver::request` of band SD, which now records only the requests to an
analyzer's own ngspice. `test_opa_window.tcl` L4, L15b (the row under the heading), Z10
(the knob list with `W*L`).

## Runs (the last code, three arms)

Each through `env -u DISPLAY AUDIT_DISPLAY=private TMPDIR=/home/analog/t14/n1
tests/headless/run_suites.sh [--nogui|--logdir] <suite>` behind the guard, niced; the lines
are `N1/final.txt`, the logs `N1/logs/final_*.log`.

The family, on the code as it stands at the end (the suite of issue 2282 was run
once more on its three arms at 03:00, after its row S14 was added: those are its figures
here; before the row it gave 43, 49 and 49):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_opa_mismatch_sigma_2282` | ALL PASS (45 checks), 6 skips | ALL PASS (51 checks) | ALL PASS (51 checks) |
| `test_opa_engine` | ALL PASS (321 checks), 69 skips | ALL PASS (320 checks), 70 skips | ALL PASS (320 checks), 70 skips |
| `test_opa_window` | SKIP (the suite's own: needs Tk/X, nothing ran) | ALL PASS (128 checks) | ALL PASS (128 checks) |

The skips of the suite of issue 2282 on `--nogui` are its six window rows W1 to W6 (they
run on the two display arms). The skips of `test_opa_engine` are its band DP ("the rows DZ
ran on an ngspice whose reset is safe already": the simulator found here, not this change).

The fences:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_startup_quiz` | ALL PASS (736 checks) | ALL PASS (821 checks) | ALL PASS (821 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) | ALL PASS (102 checks) |
| `test_home_isolation` | ALL PASS (123 checks) | ALL PASS (123 checks) | ALL PASS (123 checks) |
| `test_registered_banner_1626` | ALL PASS (10 checks) | ALL PASS (10 checks) | ALL PASS (10 checks) |
| `test_no_untitled_litter` | ALL PASS (28 checks), 2 skips | ALL PASS (29 checks), 1 skip | ALL PASS (29 checks), 1 skip |
| `test_ase_saved_results_1705` | ALL PASS (85 checks) | ALL PASS (98 checks) | ALL PASS (98 checks) |
| `test_ase_campaign_says_why_1947` | ALL PASS (7 checks), 1 skip | ALL PASS (17 checks) | ALL PASS (17 checks) |
| `test_op_values_marked_after_edit_1962` | ALL PASS (25 checks), 2 skips | ALL PASS (37 checks) | ALL PASS (37 checks) |
| `test_ase_campaign_relative_include_1929` | ALL PASS (34 checks), 1 skip | ALL PASS (38 checks) | ALL PASS (38 checks) |
| `test_notice_in_log_and_status_field_1970` | ALL PASS (3 checks), 3 skips | ALL PASS (11 checks) | ALL PASS (11 checks) |

Those skips are rows that need a display, or (`test_no_untitled_litter` G1) a start by
`tests/run_regression.tcl`. The full regression was not run (the driver's).

**One red on the way, mine, repaired:** the first run of `test_startup_quiz` (`--nogui`,
02:45:23) failed row A9: the explanation of the new question was 457 characters against a
budget of 420. It is 394 now; the three runs of the table are after that.

**The commands** `op_analyze` and `op_design` take the row like any other
(`N1/cmd_probe.log`: `output=sigma(dVGS)` gives it; `measure=sigma(dVGS) target=2m knob=W`
answers `W = 13.965 gives sigma(dVGS) 2m  (6 solves, 189 ms)`), and `knob=W*L` is refused:
`W*L cannot be the knob: the knob is a size (W, L, nf, mult), vgs or id, or vds`. Row S14
fences the three.

## Time and memory, Before and After

The tree's whole sky130 library, the user's ngspice build, this machine, `tclsh` driving the
engine (`N1/timing.tcl`, two runs each; "off" is `opa::mm_on 0`, the Before path):

| | row off (Before) | row on |
|---|---|---|
| open to ready, nfet_01v8 1/0.15 | 219 / 232 ms | 267 / 230 ms |
| a change of the bias | 3.3 / 3.7 ms | 5.9 / 6.3 ms |
| a change of a size | 14.3 / 15.1 ms | 39.1 / 44.2 ms |
| a search for vdsat by W (12 trials) | 172 / 175 ms | 204 / 213 ms |
| ngspice memory (RSS) | 28.5 MB | 28.3 MB + a second of 32.5 MB |

In the window on the bench's `nfet_01v8_lvt`: a change of a size about 215 ms where it took
about 105. A search for another target asks the second ngspice only at its end; a search
for this row asks it at every trial (the look's `W*L` search: 15 solves, 3165 ms).

## States tried (the engine, `N1/states.log`; the window, `N1/look_out_*.txt`)

ID given; ID 100 nA; ID 1 mA (the device cannot carry it: every row blank, as before); gate
tied to drain; 125 °C; VBS −0.5; corner ss (the row −1.0 %); Mark; mult 4 (−50 %); nf 2; a
length past the limit (clamped, the row follows); Reset (the tie cleared); the row as
target by L, by mult, by nf, by VGS and by VDS (not reached: the sentence), by `W*L`; Stop
in the middle of a `W*L` search and Search again; another target (gm/id) by `W*L`; design
mode off; a pfet with ID given and target by `W*L`. No ngspice of mine was left after any
of them. What `W*L` does to the operating point at a given VGS, sizes doubled: the current
+32 % / +21 % / +4 % (nfet, weak / moderate / strong), −12 % / −3 % (pfet); gm/id the same.

The look card, rehearsed in the user's form (the start line of the workarea, a copy of the
settings, openbox) at 1366x768 and at 1920x1080 (`N1/run_look.sh`, `N1/lk_n1.tcl`): rc 0,
the same 50 lines at both sizes apart from the milliseconds; the window `.opa` is 940x561
and whole on the screen at 1366x768; the sheet is unmodified at the end; no ngspice left.
Rehearsed once more at 1366x768 on the last code (03:08): the same lines as the first time
apart from the waits (`N1/look_out_1366x768.first.txt` against `N1/look_out_1366x768.txt`).

## Cards: the choices I made to build it (COMMON point 115), one card each

**C1 — the row's name.** Asked: "std-dev_del_VGS". Built: `sigma(dVGS)` (inside:
`dvgs_sigma`). Other: `std dVGS`, `mismatch dVGS`, the user's own spelling. Undo: the label
in `opa::derived`; rows M1, W1 and the quiz proof name it.

**C2 — the number's form.** Asked: a figure. Built: as the window writes every small
quantity, `5.96m`, no unit. Other: `5.96 mV`. Undo: a `kind` of its own in `opa::cell`.

**C3 — where the words stand.** Asked: `To right of the number, you can say "2 FETs eq
size"`. Built: a fourth column of the table, right of `change`, empty for every other row;
the window is as wide as before (940 px on the bench: the names' column gave the room; corrected
in the repair pass, where the new column also gives way first in a narrow window). Other: inside the `now` cell after the
number (no wider window, but `ref` then needs a rule). Undo: `opaw::note_width`,
`opa::row_note`, the `note` column in `opaw::build`.

**C4 — the road.** Asked: from the mismatch model, not simulation; "If a quick ngspice sim
*is* needed, then, so be it"; the driver: road (a) only if within 2 % of (b). Built: road
(b), because (a) is off by up to 18 % (the table above). Other: (a), the coefficient over
the root of the area: no second ngspice, right only for long wide devices at low current,
and sky130-only. Undo: `opa::mm_on 0` switches the row off; (a) would be a new proc.

**C5 — the step sizes, and that the figure is first-order.** Built: each draw stepped by
±0.1 of its standard deviation, the gate by ±1 mV, two-sided (`opa::mm_eps`, `opa::mm_dv`).
A draw so strong that the current is not linear in it over one standard deviation is not
caught by this. Other: steps of one standard deviation (closer to a large draw, worse for
a small one). Undo: the two variables.

**C6 — a second ngspice.** Built: the twins run in a second ngspice per analyzer window
(about 32 MB; row S9 shows the device's own values are bit-identical with it off). Other:
the twins in the device's own deck: one process, but every solve of the device then solves
them too and every existing figure of the analyzer would have to be re-proved. Undo:
`opa::_mm_connect`.

**C7 — every corner.** Asked: "(when mismatch model available)". Built: sky130's switch
`MC_MM_SWITCH` is taken as on in the copy, so the row is there in tt, ss and the rest, not
only in the `*_mm` corners (the analyzer opens in tt, where the PDK has the terms off: the
narrower reading would show words there and a figure only after a change of corner). Other: a figure
only where the PDK switches its terms on (then the plain corners say `no mismatch here`).
Undo: the substitution in `opa::_mm_scan`.

**C8 — the two transistors' bias.** Built, as it stands after ruling R2 of the repair pass
(corrected in place by the last pass, ruling L5): without the tick `gate tied to drain`,
both at the solved drain and bulk voltage. With the tick the row is the figure of two
diode-connected transistors, each with its own gate on its own drain: the twins are still
held at the solved voltages, two more twins with the drain a step up and down give the
drain conductance, and each draw's current is divided by the transconductance and the
drain conductance together (`opa::_mm_figure`). As first built, the solved drain voltage
was held for both with the tick too, and the figure was the one of held drains. Other: a
pair of which only one is diode-connected: another circuit, not built. Undo:
`opa::mm_deck` and the tie's arm of `opa::_mm_figure`.

**C9 — what counts as a draw.** Built: `agauss(a, b, c)` with three plain values inside the
device's own sub-circuit; at most twelve (`opa::mm_max`). `gauss`, `aunif`, `unif`,
`limit`, a value with parentheses of its own, a sub-circuit that calls another: words. A
draw outside the sub-circuit (a process corner's) is common to both and not counted.
Other: follow nested sub-circuits and evaluate expressions (sky130's 5 V wrappers and ihp
would then get figures). Undo: `opa::_mm_scan`.

**C10 — a solve is over when the row is there.** Built: the solve's answer waits for the
twins (and is parked while they load), so the row never shows a stale figure beside new
ones. Other: show the rows at once and the figure when it comes (faster by the times
above, a moment of an old figure). Undo: the hook in `opa::_solved`.

**C11 — when the second ngspice fails.** Built: the row says `not worked out` with the
reason in the tip; the rest goes on; it is not started again until the models are loaded
again (another corner, or the window opened again; NOT Reset to sim, which starts neither
ngspice: corrected in the repair pass). Other: start it again at the next solve. Undo:
`opa::_mm_off`.

**C12 — a search asks the twins only when it must.** Built: the trials of a search ask the
second ngspice only when the row is the target; otherwise only the last solve does. Other:
every trial (the row alive during a search, slower). Undo: the condition in `opa::_solved`.

**C13 — the area knob.** Asked: "a sense of how big the area needs to be"; the driver: the
knob is the area at kept W/L if design mode takes it without restructuring. Built: `W*L`
in the knob list after the sizes and counts; the ratio is the one the two have when the
knob is chosen; L is put on the size grid; W stays where L is inside its own limits; the
field of L is shown as found; the sentence ends `; L = <L> (W/L kept)`; it serves every
target. The commands `op_design ... knob=` take one input and refuse `W*L`. Other: no new
knob (the user picks W and reads the area), or a field for the area itself. Undo:
`opa::design_knobs`, `opa::design_knob`, `opa::_tied` and the three `_seek_*` hooks; a copy
of the engine, the window and the suite from before the knob is in `N1/pre_knob/`.

**C14 — rows of two existing suites turned** (listed above). Other: none that keeps them
true. Undo: with the row.

**C15 — the quiz topic.** Built: a new topic `OP Analyzer, matching`, because the topic
`OP Analyzer` already holds its six. Other: replace one of the six. Undo: the block before
`startup_quiz::add cad-find`.

**C16 — the tip of the table** is now made when it is shown (`opaw::rows_tip`), so that it
can say why a row has no figure. Other: a fixed text. Undo: that proc.

**C17 — twelve figures in the twins' answers** (`set numdgt=12` in each request): with the
six that ngspice prints by default the two simulators differed in the third figure. Undo:
the line in `opa::_mm_ask`.

**C18 — the look's bench** is the tree's `tb_ft_test` (one nfet_01v8_lvt), started with the
workarea's start line. Other: a bench made for it.

## Decisions that are the user's

1. The name `sigma(dVGS)` (C1) and the number's form (C2).
2. The words in a column of their own, the window wider (C3).
3. The row in every corner, or only in the mismatch corners (C7).
4. `W*L`: its name, the ratio taken when it is chosen, that it serves every target, and
   whether the commands should take it (C13).
5. Other PDKs are not served today (the analyzer opens on neither gf180 nor ihp devices).
   Whether their own switches should be taken as on, like sky130's, is for the day they are.
6. The wait: a change of a size takes two to three times as long with the row (C10, C6).

## Join

* `src/startup_quiz_bank.tcl`: one block, `opa-pair-mismatch`, inserted before
  `startup_quiz::add cad-find`; a new topic. `info complete` is 1 after it.
* `tests/run_regression.tcl`: `"headless/test_opa_mismatch_sigma_2282" \` before the last
  entry of BOTH `hcases` and `dcases` (`check_lists.tcl`: no duplicate).
* `tests/headless/test_opa_engine.tcl` and `test_opa_window.tcl`: the turned rows above.
  Another item of this round that adds a computed row or a knob meets W1/W2/W4, L4/L15b
  and Z10 at the same lines.
* `src/opa.tcl`: the new section stands between `opa::wait` and the section "the context,
  from the schematic"; the hook in `opa::_solved` is after the "cannot carry" check.
* `doc/claude/specs/op_analyzer.md`: the suites line, a bullet in section 1, a paragraph in
  3.5, the new section 3.8, lines under "Not built yet".
* `NUMBERING.md` is not edited (the driver's).

## Gaps I know of

* W2 to W6 were not each seen red on Before (W1 raised first; they read the same item).
* Only sky130 gets a figure: the analyzer itself opens on neither gf180 nor ihp devices
  (before this item too). Their models were read as text only. Seven of sky130's FET
  models (the 20 V ones and the `g5v0d16v0` wrappers) get words, not a figure (C9).
* Of the fifteen FET models of sky130's CONTINUOUS library (`libs.tech/combined`, the one
  this tree holds) that get a figure, two were checked against Monte Carlo
  and a third was run; the other twelve were only read.
* The tips were read from the widgets' text by the look probe, not seen on a screen; the
  Tip of the day did not come up in the look's copy of the settings, so the new question was
  not seen in its window (the bank's own proof ran in `test_startup_quiz`).
* The look's last step (quit) was not pressed by the probe; it closes the window instead.
* The commands refuse `W*L` (one sentence); no command sets the area.
* The first solve after a load of the models waits for the second ngspice to load them too.
* The figure is first-order (C5).
* With the open PDK's BINNED sky130 library every FET gets words and no figure (the draws
  are written once per size bin: hundreds per model). Said in the issue file's Limits and
  in the tip since the repair pass; following the bin is not built.
* The fields of `opa::mm_scan`'s answer and the twins' deck are fenced on sky130 text and
  on small texts made in the suite, not on another PDK's files.

## Findings

### F1 (medium) the hand formula is not the figure
The PDK's coefficient over the root of the area misses the row by up to 18 % (short pfet)
and 10 % (nfet in strong inversion); Monte Carlo sides with the row. Anyone checking the
row by hand will see this; the issue file and the spec say it.

### F2 (low) the user's ngspice build repeats its draws
Without `.option seed` every run of the user's build draws the same sequence (the stock
one draws anew in each run), and the draws come in the same order whatever the device's
size: the eighteen rows of a set are one sample. A Monte Carlo of N runs on the user's
build needs a seed per run. Seen in these checks only; nothing of the tree depends on it.

### F3 (low) Monte Carlo raw files I could not remove
A removal with a shell variable in it was refused by a safety check, and I did not go
round it. Left in `N1/mc/`: `two/`, `two_seed7/`, `two_seed11/`, `twostock/` (three `.raw`
of about 15 MB each) and `more/`, the folder of the later sets (about 93 MB: each later
set wrote over the one before). `N1/mc` is 267 MB in all. They are mine and can go.

## What the driver must decide

1. Take road (b) with its second ngspice and the longer size change (C4, C6, C10), or ask
   for the row to come after the others.
2. `W*L` as built (the area at the W/L kept, every target, not in the commands), C13.
3. Fifteen of the twenty-two FET models of sky130's CONTINUOUS library (`libs.tech/combined`;
   with the open PDK's binned library none does: the repair pass, R4) get a figure; the 20 V
   devices and the
   `g5v0d16v0` wrappers get words (C9); on gf180 and ihp the analyzer itself does not
   open (not this item's). Accept for this round, or a later item.
4. The look card `/home/analog/gbs15/R14/cards/N1_look.md` is the user's look (12 steps).
5. The raw files of F3.

## Point 76, and the housekeeping

Searched `doc/claude/issues` for `pelgrom` and `mismatch` and read `owed.sh show` (read
only): no question the user kept by name is on this subject; `op_analyzer_apply_cmds` and
`op_analyzer_stop` are open and untouched.

* `/tmp/Xschem.log*`: the newest is `/tmp/Xschem.log` of 13 December 00:41:44, an hour
  before my first start: no start of mine wrote there.
* `*~.sch` and `*~.sym` in the copy: 0 at the start, 0 at the end. No
  `/tmp/xschem_emergencysave_*` is newer than my start.
* `/home/analog/t14/n1`: the look runs (the workarea's start line has no `--nolog`) wrote
  `Xschem.log*` files there (seven, and one more at the last rehearsal); removed by their
  full paths; the folder is empty.
* `git status --short`: the seven changed and three new files named at the top, nothing
  else. `info complete` of the quiz bank: 1. `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`: no duplicate, no stray entry.
* Nothing was committed. No `kill`, no sub-agent, no start on the user's screen; every
  build, suite, simulation and xschem start carried `TMPDIR=/home/analog/t14/n1` and went
  through the guard, niced (two scans of model text by `tclsh`, `N1/scan_sky.tcl` and
  `N1/scan_why.tcl`, start no simulator and were run plain).
* My folder `N1/` keeps the working papers: the Monte Carlo scripts and tables (`mc/`), the
  run on Before (`before/`), the look rehearsal (`run_look.sh`, `lk_n1.tcl`,
  `look_out_*.txt`, `home.look/`: a copy of settings files, which holds names of the
  user's designs and must not be copied into the tree), the timing and states logs, the
  logs of every run (`logs/`, `final.txt`, `final2.txt`).

## The repair pass

Builder of the pass: started 04:19:35 MST on 13 December 2026 by `date`; the task is the
driver's rulings `/home/analog/gbs15/R14/rulings14_N1.md` (R1 to R6) on the second reader's
report `/home/analog/gbs15/driver/verify14_N1.md`. Folder of the pass's probes and logs:
`/home/analog/gbs15/R14/N1p1` (named `N1p1/` below). Nothing is committed. Everything above
this section is the first builder's, with three sentences corrected in place (the library
the "fifteen FET models" hold for, card C3, card C11) and one gap added.

**Procs changed by the pass** — `src/opa.tcl`: `opa::destroy`, `opa::_mm_scan`,
`opa::mm_deck`, `opa::_mm_drop`, `opa::_mm_loaded`, `opa::_mm_ask`, `opa::_mm_figure`.
`src/opa_window.tcl`: `opaw::build`, `opaw::refresh_rows`, `opaw::rows_tip`.
**Procs added** — `src/opa.tcl`: `opa::_mm_code`, `opa::_mm_late`; the variables
`opa::mm_floor`, `opa::mm_floor_w`, `opa::mm_load_ms`. `src/opa_window.tcl`: `opaw::fit_note`.
**Files** — changed by the pass: `src/opa.tcl`, `src/opa_window.tcl`,
`tests/headless/test_opa_mismatch_sigma_2282.tcl`, `doc/claude/specs/op_analyzer.md`, the
issue file, this receipt; outside the tree the look card
`/home/analog/gbs15/R14/cards/N1_look.md`. Not touched by the pass: `src/startup_quiz_bank.tcl`
(the question stays true), `tests/run_regression.tcl`, the two older suites.

## What is built

### R1 (the reader's F2): no figure where the gate does not move the current

`opa::_mm_figure` gives the row's own words (`not worked out`; the tip: `the mismatch of a
pair could not be worked out at this point: the gate does not move the drain current there`)
where the two gate twins' currents differ by `opa::mm_floor` (1e-15 A) or less, and for a
wide device by `opa::mm_floor_w` (5e-13) of the most current its width carries (the fixture's
`imax_per_w` times `opa::total_width`) or less; the larger of the two holds. At 1 um of width
the two are the same 1 fA.

**What was measured** (`N1p1/p1_floor.tcl` on the code as found, `N1p1/p2_meas.tcl` on the
last code; logs `N1p1/logs/floor_fork_found.log`, `meas_fork.log`, `meas_stock.log`; the
tree's whole sky130 library, corner tt). "The change" is the difference of the two gate
twins' drain currents (gate 1 mV up and 1 mV down), read at twelve figures:

| device (width in all) | the floor there | the change where the gate moves nothing | the change in the ruling's cases, and the row |
|---|---|---|---|
| nfet_01v8 1/0.15 (1 um) | 1 fA | 2.9e-33 A at VDS 0 (the currents themselves 4e-33 A); 0 at VGS -0.5 V; 2.6e-18 A at VGS -0.3 V | VDS 1 uV: 2.78 pA, 29.62 mV; VDS 1 mV: 2.78 nA, 29.62 mV; VGS 0: 4.85 fA, 28.99 mV (0.9/0.9 V: 518 nA, 29.36 mV) |
| nfet_01v8_lvt 10/0.15 (10 um) | 10 fA | 7.6e-20 A at VDS 0; 1.39e-17 A at VGS -0.5 V | VDS 1 uV: 29.3 pA, 5.744 mV; VDS 1 mV: 29.3 nA, 5.745 mV; VGS 0: 1.76 pA, 6.118 mV (0.9/0.9 V: 8.44 uA, 5.958 mV) |
| pfet_01v8 1/0.15 (1 um; the user's build only) | 1 fA | 1.6e-21 A at VDS 0 | VDS 1 uV: 514 fA, 17.91 mV; VDS 1 mV: 514 pA, 17.92 mV; VSG 0: 1.51 pA, 20.15 mV (0.9/0.9 V: 144 nA, 18.13 mV) |
| nfet_01v8 100/0.15, mult 10 (1000 um) | 1 pA | 1.8e-30 A at VDS 0; 0 at VGS -0.5 V; 8.6e-16 A at VGS -0.3 V | VDS 1 uV: 3.15 nA, 0.5277 mV; VDS 1 mV: 3.14 uA, 0.5277 mV; VGS 0: 1.83 pA, 0.5206 mV (0.9/0.9 V: 651 uA, 0.5295 mV) |

On the stock ngspice 45.2 the three nfet devices were measured again (`N1p1/logs/meas_stock.log`):
all 48 lines (every case's current, change and row, and the tied figure) are the same as on
the user's build to the figures printed (`N1p1/meas_stock_table.txt` against
`meas_fork_table.txt`).

* The solve's NOMINAL tolerance on a current (ngspice's `reltol` times the current plus
  `abstol`, 1 pA) is no floor: by it the reader's VGS = 0 case (93 fA of channel current,
  a change of 4.9 fA, a figure the reader's Monte Carlo supports) would have words. Every
  node of a twin is held by a source, so the twins' currents are far better than that
  tolerance: what limits them is the rounding of the arithmetic, and that is what the
  floor is taken from.
* Where the gate moves nothing the change is: exactly 0; or a few steps of the rounding
  (2.6e-18 A on the nfet of 1 um, 1.39e-17 A = 2^-56 on the lvt of 10 um, 8.9e-16 A = 2^-50
  on a device of 1000 um in all); or, with the drain at 0 V, the noise of currents that are
  themselves 1e-19 A and less. The rounding step grows with the width, about 1e-18 A per um
  (4 to 7e-16 of the most current the width carries). The floor is about a thousand such
  steps at every width.
* A constant floor of 1 fA alone, my first cut, left a wrong figure with a green end on the
  wide device: 2.83 mV at VGS = -0.2 V (64 fA) on 100/0.15 with mult 10, where the figure
  is 0.53 mV (the draws' currents were one rounding step). Hence the part that grows with
  the width; row R1c holds it. (That run's log, `meas_fork.log` of 04:39, was written over
  by the run on the last code; the figure is quoted as it was read then.)

**The two nearest cases on each side** (the user's build; the stock one gives the same
sides, table above):

| device | words, nearest to the floor (the change; what the row showed without the floor) | a figure, nearest to the floor (the change; the row) |
|---|---|---|
| nfet_01v8 1/0.15, floor 1 fA | VGS -0.1 V: 0.36 fA (29.03 mV, right); VGS -0.2 V: 0.027 fA (28.74 mV) | VGS -0.05 V: 1.32 fA, 29.01 mV; VDS 1 nV at VGS 0.9 V: 2.78 fA, 29.62 mV |
| nfet_01v8_lvt 10/0.15, floor 10 fA | VGS -0.3 V: 1.08 fA (5.98 mV, 2 % under); VGS -0.5 V: 0.014 fA (14.1 mV, wrong) | VGS -0.2 V: 12.6 fA, 6.107 mV; VDS 1 nV: 29.3 fA, 5.744 mV |
| pfet_01v8 1/0.15, floor 1 fA | VSG -0.3 V: 0.76 fA (21.5 mV, 6 % over); VDS 1 nV: 0.51 fA (17.91 mV, right) | VSG -0.2 V: 11.2 fA, 20.34 mV; VSG -0.1 V: 147 fA, 20.27 mV |
| nfet_01v8 100/0.15 mult 10, floor 1 pA | VGS -0.05 V: 0.39 pA (0.559 mV, 6 % over); VGS -0.1 V: 84 fA (0.577 mV, 9 % over) | VGS 0: 1.83 pA, 0.5206 mV; VDS 1 nV: 3.15 pA, 0.5277 mV |

(Bias as the analyzer takes it: VDS 0.9 V where VGS is named, VGS 0.9 V where VDS is named;
the pfet's in magnitudes. "Without the floor": the code as found for the first three
devices, `N1p1/logs/floor_fork_found.log`; my first cut with its constant 1 fA for the
device of 1000 um, whose arithmetic above 1 fA is the found code's.)

The ruling's rows: VDS = 0 gives words; VDS = 1 uV and 1 mV (at VGS 0.9 V) and VGS = 0 (at
VDS 0.9 V) keep their figures: rows S15.1 and S15.2 (each simulator), R1a to R1c (currents
written by hand).

**A sibling the pass found and cured with it:** the code as found also showed a number made
of rounding far below threshold, with no drain at 0 V: 14.1 mV at VGS = -0.5 V on the lvt
10/0.15 (0.15 fA of channel current; 6.1 mV is the figure), and 0.36 mV on the pfet 1/0.15
at VSG = -0.5 V (20 mV). Both are words now.

### R2 (the reader's F5): with the gate tied to the drain the row is for two diode-connected transistors

The twins' deck has two more twins, the last ones, with the drain `opa::mm_dv` above and
below (`opa::mm_deck`); `opa::_mm_ask` reads their currents with the others. With the tick
`gate tied to drain` (`diode` in the solved point) `opa::_mm_figure` divides each draw's
current by the transconductance and the drain conductance together; without it the
arithmetic is the one it was (the two new currents are read and not used). The tip of the
table says which of the two the row is (`opaw::rows_tip`), and so do the spec's section 3.8
and the issue file.

**Against which Monte Carlo figures, and by how much it differs** (COMMON point 66). The
reader's file `/home/analog/gbs15/R14/N1v/mc/own_fork_4102_diode.tsv`: 2000 devices of the
PDK's own model in `tt_mm`, each with its own gate on its own drain and the current forced,
seed 4102, the user's ngspice build. Row with the tie on the last code (`N1p1/p2_meas.tcl`):

| device at VGS = VDS = 0.9 V | the row, drains held | the row with the tie | the reader's Monte Carlo of diode-connected devices, +- its error | the row with the tie over it | in its errors | the code as found over it |
|---|---|---|---|---|---|---|
| nfet_01v8_lvt 10/0.15 (line `lvt_look`) | 5.9578 mV | 5.5204 mV | 5.4256 +- 0.0858 mV | 1.0175: 1.7 % above | +1.10 | 1.098 |
| nfet_01v8 1/0.15 (line `n_dio`) | 29.3621 mV | 27.7485 mV | 27.1931 +- 0.4301 mV | 1.0204: 2.0 % above | +1.29 | 1.080 |

The tied figure is the drains-held figure times gm/(gm+gds) of the device's own rows to five
figures (0.92659 and 0.94505), and the same on the stock simulator (27.7485 and 5.5204 mV).
Not held against a Monte Carlo: the pfet 1/0.15 (18.130 mV held, 16.140 mV tied) and the
device of 1000 um (0.5295 and 0.4993 mV).

So with the tie the row is 1.7 and 2.0 % above the reader's diode-connected Monte Carlo
(1.1 and 1.3 of that run's own errors), which is where the row with the drains held stands
against the same 2000 draws with the drains held (1.7 and 2.1 %, the reader's table): the
6 to 8 % of F5 are gone and what is left is the sample's own spread. Rows S16.1 and S16.2
hold the nfet_01v8 figure inside 3 % of 27.193 mV on each simulator, row W7 the lvt figure
inside 3 % of 5.4256 mV in the window; both also hold the figure without the tie (29.362 and
5.9578 mV, the reader's and the builder's).

### R3 (the reader's F3): a second simulator that does not answer does not hold the window for minutes

**What was measured first** (`N1p1/p4_load.tcl`, `N1p1/logs/load_fork.log`,
`load_stock.log`; the tree's whole sky130 library, the machine's load 8 to 9): an honest
load of the twins takes 0.25 to 0.31 s on the user's build and **34.4 and 34.8 s on the
stock ngspice 45.2**, where the device's own load takes 34.1 and 35.2 s (both ngspice read
the library side by side). A bound of 15 s on the load itself, my first cut, took the
figure from every analyzer on the stock simulator (the twelve points of the builder's
table that had run when I stopped that chain all had words: `N1p1/logs/pts_stock_15s.log`).

**So the bound is on the WAIT, not on the load** (choice P3 below): a solve that finds the
twins still loading waits for them `opa::mm_load_ms` (15000) at most, counted from the
moment it has its own answer (`opa::_mm_ask` arms a timer; `opa::_mm_late` gives the second
ngspice up, the row says `not worked out`, the tip `the second ngspice had not loaded the
models for the mismatch row 15000 ms after the device's own had answered: given up`, and
the solve goes on with every other row). The load itself keeps the bound it had. Measured,
an honest solve waits for the twins 22 ms and not at all on the user's build (the twins were loaded before the device's first
answer), not at all and 272 ms on the stock one.

With the reader's stand-in (the second simulator only sleeps), the user's build, the whole
library (`N1p1/p5_states.tcl`, `logs/states_fork.log`): the analyzer is ready after 15.2 s (180.1 s on the code as found, the reader's figure) with
every other row, the row says `not worked out`, a change of W is solved in 16 ms; another
corner with the stand-in still there costs 15.4 s once more; closed: no simulator and no
timer left.

Row S17.1 and S17.2 (the stand-in, the wait set to 2 s, a minute for the analyzer to be
ready, no timer of the wait left).

### R4 (the reader's F1): the binned sky130 library, said in plain words; not built

`opa::_mm_scan` counts the `.model` cards of the sub-circuit. More draws than
`opa::mm_max` in more than one card is a binned model, and the sentence says so:
`the model <name> is binned: it writes its random draws once for each of its <N> size bins
(<n> draws in all, where the OP Analyzer steps 12 at most), and which bin a device uses is
not followed: no figure with a binned library`. The row's words are `mismatch model not
read`, as before. The issue file's Limits name the library and why; the receipt's "fifteen
FET models" names the continuous library. Row M13 (a binned model of seven bins made in the
suite). I did not read the PDK's own binned file (COMMON point 57 names `/home/analog/pdk`
as a folder not to read into): the figures 540 and so on in the issue file are the second
reader's, said as such. Following the bin is not built.

### R5 (the reader's F4): one Limits line

The issue file's Limits say that in the PDK's own mismatch corners the device's own rows
are one random draw, new at every change of a size, older than the item and not cured by
it, and that the row is not touched. Nothing built.

### R6: the lows

* **F6.** The column of the words gives way first in a window dragged narrow
  (`opaw::fit_note`, bound to the table's `<Configure>` and called by `opaw::refresh_rows`):
  it takes what the table has beyond the names' own 130 pixels and the three columns of
  figures, up to the width of its words; the names' column takes the rest, as it did before
  the item. Measured on the last code under openbox (`N1p1/p6_win.tcl`,
  `N1p1/out_win_p1.txt`), the window's width and the columns names / now / ref / change /
  words in pixels: as opened 940: 163 / 78 / 78 / 78 / 128; 910: 133 / 78 / 78 / 78 / 128;
  840: 132 / 78 / 78 / 78 / 59; 770: 121 / 78 / 78 / 78 / 0; 700x420: 51 / 78 / 78 / 78 / 0
  (the reader's figures there: 51 on Before, 20 on the code as found with the words' 128
  kept); 600: 20, the figures cut by the window's edge as on Before; its own size again: as
  opened; 150 wider: the names take it (313), the words stay 128. It is the column's width,
  set from the table's width, not more; row W8 holds it.
* **F7.** The look card's step 2 says that the Library Manager covers the transistor at
  1366x768 and to click the main window's title bar first.
* **F8.** (a) What stands after a `$` at a line's start or behind a blank or a comma is a
  comment (`opa::_mm_code`), as what stands after `;` was: a draw function named there is
  no draw (row M11). (b) A draw written on the `.subckt` line itself gives `mismatch model
  not read` and `the model <name> writes a random term on its .subckt line, where the OP
  Analyzer does not step it: no figure` (row M12), where it said `no mismatch model`.
* **F9.** The papers: the issue file (Open 2: the window is as wide as it was; Limits: what
  starts the second ngspice again), the spec's section 3.8, the receipt's cards C3 and C11
  and its Gaps (the binned library).

## The rows of the pass, and how each was seen red on the code as found

The suite of the pass was run once on the code as found: `src/opa.tcl` and
`src/opa_window.tcl` as the pass met them (kept in `N1p1/found/`), under a copy of the suite
whose only difference is that the two variables the found code does not have read `ABSENT`
(`N1p1/red3.sh`; display arm, both simulators; `N1p1/logs/red3_display.log`): 50 rows ok,
15 FAIL, and the FAIL lines are exactly the new and turned rows:

| row | on the code as found | on the last code |
|---|---|---|
| R1a | `{1 {} 0}`: a figure from the noise at VDS = 0 | `{0 {not worked out} 1}` |
| R1b | `{ABSENT 1 1 1}`: no floor; a tenth of the VGS = 0 currents still a figure | `{1e-15 1 1 0}` |
| R2a | `{0 1}`: the tie changes nothing | `{1 1}` |
| M6 (turned) | `{2 0 0 0 0 0 1 1 1 1 4 1 1}`: no drain twins | `{4 1 1 1 1 0 1 1 1 1 4 1 1}` |
| M11 | `{{0 {mismatch model not read}} 0}` | `{{1 {}} 1}` |
| M12 | `{{1 {}} 0}`: one draw found, the one on the `.subckt` line unseen | `{{0 {mismatch model not read}} 1}` |
| M13 | `... makes 14 random draws, more than the OP Analyzer steps (12): no figure` | the binned sentence |
| S15.1, S15.2 | `{166m {2 FETs eq size} {} 1}` at VDS = 0 | `{{} {not worked out} {...the gate does not move the drain current there} 1}` |
| S16.1, S16.2 | `{ready 0 0 1 1}`: with the tie the figure of the drains held | `{ready 1 1 1 1}` |
| S17.1, S17.2 | `{ABSENT {timeout 0 {} {} {} timeout 0}}`: not ready within the minute | `{15000 {ready 1 {} {not worked out} {...} ready 1} {}}` |
| W7 | `{ready 0 1 1 0 0 1}`: no diode figure, no sentence in the tip | `{ready 1 1 1 1 1 1}` |
| W8 | `{{0 0} {128 0 0 {78 78 78}} 1 1}`: names 20 pixels, the words' column whole | `{{1 1} {0 1 1 {78 78 78}} 1 1}` |

Three things about that red run, said plainly: (1) row R1c (the floor of a wide device) was
added after it; on the found code it is red by the same line as R1a (the found
`opa::_mm_figure` gives a figure for any difference that is not 0; not run again there).
(2) Row S17's sentence and its `after info` part were written after it, when the bound moved
from the load to the wait; its red is the `timeout`, which the found code still gives.
(3) Row W8's waits for the window's size (`sized`) were added after it. Rows M4, M4b and M4c
were turned (their answers carry the two drain twins' currents) and are green on both codes:
the found code does not read the two currents.

**Where rows R1c and S18 were seen red on the code as found** (added by the last pass,
ruling L5): not by this pass. The closing reader ran the suite as it stands on that code
(the two Tcl files of `/home/analog/gbs15/R14/snap_N11` sourced over the tree's before the
suite: `/home/analog/gbs15/R14/N1v/c1/red_prelude.tcl`; the logs
`/home/analog/gbs15/R14/N1v/c1/logs/red_nogui.log` and `red_display.log`). There R1c is a
FAIL line with `{1 1 1 {}}` (the found code gives the wide device a figure), and S18.1 and
S18.2 are FAIL lines with `{0 {} {0 0}}` (no timer of the wait was armed).

The first red run (`N1p1/red.sh`, the suite unchanged) ended with no banner at once (the
found code has no `opa::mm_floor`): NORESULT, which is red too, but shows no row.

**Row S18** (closed while a solve waits for the twins: the wait's timer goes with the
analyzer) was added last and seen red on the last code with the one line it guards taken
out (`N1p1/red4.sh`: `src/opa.tcl` without the `after cancel` of `opa::destroy`, kept as
`N1p1/nocancel/opa.tcl`; `--nogui`, both simulators): `S18.1 -> {1 {{opa::_mm_cb opa12 2
_mm_late}} {0 0}}` against `{1 {} {0 0}}`, the same for S18.2 (and S17.2, which then finds
S18.1's timer); with the line back, 60 rows ok. Row S17 also holds the guard at the head of
`opa::_mm_loaded`: without it the answer of the stopped server would put its own sentence
over `given up`.

## What did not move (the brief's two checks)

* **The eighteen points of the builder's table** ("How the figure was checked"), on the
  last code, `N1p1/p3_points.tcl`: on the user's build the eighteen figures are the ones of
  `N1/mc/more_one_fork_21_table.txt` to the three decimals shown (`diff`: no line); on the
  stock simulator the eighteen are the ones of `N1/mc/more_one_stock_5_table.txt` to the three decimals shown
  (`diff`: no line; `N1p1/logs/pts_fork.log`, `pts_stock.log`). Both after the last change to
  `opa::_mm_figure`; the last change of all (the timer's cancel in `opa::destroy`) is not on
  the figure's road.
* **Every other row of the table, against Before** (`/home/analog/g14wb`), my sample: the
  second reader's own (`N1v/p3_rows.tcl` copied to `N1p1/p3_rows.tcl` with its folder
  changed; six models, corners tt and ss, 19 points each: bias, bulk, 85 degrees, sizes,
  fingers, multiplier, triode, ID given at three currents, gate tied to drain, a search,
  Reset; every cell `now|ref|change`, every raw value and the status line without its
  milliseconds). On the user's build the 228 lines of the last code are byte for byte the reader's
  file of Before (`cmp N1p1/rows_p1_fork.txt N1v/rows_before_fork.txt`); on the stock
  simulator the reader's shorter pass (two models, corner tt), 38 lines, likewise
  (`cmp N1p1/rowsfew_p1_stock.txt N1v/rowsfew_before_stock.txt`). I took the reader's Before
  files and did not run Before again.

## The states beside the pass's own lines (COMMON points 10, 32, 64)

`N1p1/p5_states.tcl`, `N1p1/logs/states_fork.log` (the user's build, the whole library):

* The tied gate as a target: with the tick on, half the figure by W is found
  (`W = 2.265 gives sigma(dVGS) 13.88m (asked 13.87m; the next W is past it)`), and a fresh
  analyzer at that width gives 13.885 mV with the tick and 14.691 mV without.
* ID given with the tick: the same 27.748 mV as with VGS given.
* The drain at 0 V with the row made the target: `sigma(dVGS) has no value at any W the
  search tried  (13 solves, 755 ms)`; back at 0.9 V the figure is back.
* The second ngspice told to quit: `not worked out`; after `opa::reset` (the button `Reset
  to sim`) still so, one simulator; after another corner the figure, two simulators. So
  the papers' sentence about what starts it again was followed as written.
* A second simulator that does not answer, as shipped: ready after 15.2 s with every other
  row, the sentence in the tip, a change of W in 16 ms; another corner with the stand-in
  still there: 15.4 s once more, the same words. Closed: no simulator left, no timer left.
* Closed while a solve waited for the twins (three seconds in, the wait's timer pending):
  no simulator left, no timer left.
* Not tried: a second analyzer window beside the first with the tick in one of them (each
  analyzer has its own twins and its own inputs: by the code, not by a run); the session
  log's replay with the analyzer open; the window at 1920x1080 after the pass.

## Runs on the last code

Each through `N1p1/rs.sh` (`env -u DISPLAY AUDIT_DISPLAY=private TMPDIR=/home/analog/t14/n1p1
tests/headless/run_suites.sh [--nogui|--logdir] <suite>` behind the guard, niced); the lines
are in `N1p1/final.txt`, `N1p1/fence.txt`, `N1p1/family.txt`, the logs in `N1p1/logs/`.

The item's suite and the two older suites it turned rows of, on the three arms (the item's suite and the engine suite's `--nogui` arm are the runs after the last change of all):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_opa_mismatch_sigma_2282` | ALL PASS (60 checks), 8 skips | ALL PASS (68 checks) | ALL PASS (68 checks) |
| `test_opa_engine` | ALL PASS (321 checks), 69 skips | ALL PASS (320 checks), 70 skips | ALL PASS (320 checks), 70 skips |
| `test_opa_window` | SKIP (needs Tk/X: a window and real events) (the suite's own; nothing ran) | ALL PASS (128 checks) | ALL PASS (128 checks) |

The fences:

| suite | `--nogui` | display |
|---|---|---|
| `test_startup_quiz` | ALL PASS (736 checks) | ALL PASS (821 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) | ALL PASS (102 checks) |
| `test_home_isolation` | ALL PASS (123 checks) | ALL PASS (123 checks) |
| `test_no_untitled_litter` | ALL PASS (28 checks), 2 skips | ALL PASS (29 checks), 1 skip |
| `test_registered_banner_1626` | ALL PASS (10 checks) | ALL PASS (10 checks) |
| `test_ase_saved_results_1705` | ALL PASS (85 checks) | ALL PASS (98 checks) |

The family: nine other suites whose name holds the word `op` or `opa`, and three that name the engine (card P12):

| suite | `--nogui` | display |
|---|---|---|
| `test_op_values_marked_after_edit_1962` | ALL PASS (25 checks), 2 skips | ALL PASS (37 checks) |
| `test_ase_campaign_relative_include_1929` | ALL PASS (34 checks), 1 skip | ALL PASS (38 checks) |
| `test_ase_campaign_says_why_1947` | ALL PASS (7 checks), 1 skip | ALL PASS (17 checks) |
| `test_notice_in_log_and_status_field_1970` | ALL PASS (3 checks), 3 skips | ALL PASS (11 checks) |
| `test_annot_op_behind_tran_1242` | ALL PASS (30 checks) | ALL PASS (30 checks) |
| `test_ase_op_cards_on_edited_bench_1938` | ALL PASS (26 checks), 1 skip | ALL PASS (28 checks) |
| `test_ase_op_measures` | ALL PASS (20 checks) | ALL PASS (20 checks) |
| `test_op_annot` | ALL PASS (486 checks), 5 skips | ALL PASS (493 checks), 1 skip |
| `test_op_dump_altshow` | ALL PASS (71 checks) | ALL PASS (71 checks) |
| `test_op_param_store_1245` | ALL PASS (165 checks) | ALL PASS (165 checks) |
| `test_op_save_walk_keeps_mode_1926` | ALL PASS (48 checks), 24 skips | ALL PASS (78 checks) |
| `test_op_values_stay_on_way_up_1953` | ALL PASS (25 checks), 1 skip | ALL PASS (27 checks) |

The seventeen suites whose name holds the letters `op_` in a word of another subject:

| suite | `--nogui` | display |
|---|---|---|
| `test_ase_campaign_stop_and_front_1946` | ALL PASS (18 checks), 1 skip | ALL PASS (38 checks) |
| `test_ase_campaign_stop_entries_1965` | ALL PASS (9 checks), 1 skip | ALL PASS (30 checks) |
| `test_cadence_window_hop_log` | SKIP (no Tk) (the suite's own; nothing ran) | ALL PASS |
| `test_edit_vi_prop_readonly` | ALL PASS, 3 skips | ALL PASS |
| `test_editprop_preserve` | SKIP (needs Tk/X; edit_property early-returns on !has_x) (the suite's own; nothing ran) | ALL PASS (editprop_preserve) |
| `test_fluid_diagonal_ref_drop_0132` | SKIP (no X) (the suite's own; nothing ran) | ALL PASS |
| `test_fluid_loop_0088` | SKIP (no X) (the suite's own; nothing ran) | ALL PASS (4 checks) |
| `test_getprop_index_bounds` | ALL PASS (103 checks) | ALL PASS (103 checks) |
| `test_pin_rename_propagate` | ALL PASS | ALL PASS |
| `test_prop_form_field_width_0170` | SKIP (needs Tk/X; the form is a Tk dialog) (the suite's own; nothing ran) | ALL PASS (12 checks) |
| `test_prop_form_name_scope_1789` | ALL PASS, 1 skip | ALL PASS |
| `test_prop_form_readonly` | SKIP (needs Tk/X; the forms are Tk dialogs) (the suite's own; nothing ran) | ALL PASS (7 checks) |
| `test_rotmove_drop_log` | SKIP (no Tk) (the suite's own; nothing ran) | ALL PASS |
| `test_setprop_not_taken_said_2062` | ALL PASS (25 checks), 1 skip | ALL PASS (26 checks), 1 skip |
| `test_shape_setprop_log` | SKIP (no Tk) (the suite's own; nothing ran) | ALL PASS |
| `test_simulate_stop_line_2054` | ALL PASS (3 checks), 1 skip | ALL PASS (7 checks), 1 skip |
| `test_sympin_drop_log` | SKIP (no Tk) (the suite's own; nothing ran) | ALL PASS |

Verdicts that are not PASS or the suite's own SKIP: 0.

More verdict lines are in `N1p1/final2.txt`, `final3.txt`, `final4.txt`, `fence2.txt` and
`other.txt`. Which run is after which change: the last change to `src/opa.tcl` was at
04:45:41 (the timer's cancel in `opa::destroy`), the last change to a file of `src/` at
05:09:28 (`opaw::fit_note`, the window file), the last change of all at 05:18 (row S18 and
three lines of the header of the item's suite). After 05:09:28 ran: the item's suite on its
three arms, `test_opa_window` on its three, `test_startup_quiz` on its two, the look, the
regression-style start, the seventeen suites of other subjects; after 05:18 the item's
suite on its three arms once more (the figures of the table) and the regression-style
start once more. `test_opa_engine` ran after 04:45:41 on its three arms (it does
not read the window file). The other fences and the family ran from 05:03 to 05:10, before
the last change to the window file, which none of them reads.

**The skips, read:** the item's suite on `--nogui`: its eight window rows W1 to W8 (`needs a
display`: they ran on the two display arms). `test_opa_engine`: its band DP on every arm
(`the rows DZ ran on an ngspice whose reset is safe already`: the simulator found here).
`test_no_untitled_litter`: G1 on both arms (`not started by tests/run_regression.tcl`) and
X2217-Q3 on `--nogui` (no display). Nine of the seventeen suites of other subjects skip
themselves whole on `--nogui` (`no Tk`, `no X`, `needs Tk/X`) and pass on the display arm.
On a machine with one ngspice the S rows of the item's suite run once and print
`skip: S1.2`; here both simulators ran (the rows `S<n>.1` and `S<n>.2`).

**As the regression's no-display arm starts it** (`N1p1/regstart.sh`: cwd `tests/`, no
DISPLAY, `gated_xschem.sh --nogui --pipe -q --nolog --script
headless/test_opa_mismatch_sigma_2282.tcl`), the last time at 05:20:12: exit 0, the whole
line `OVERALL: ok (60 checks)`, then `RESULT: ALL PASS (60 checks)`, no `FAIL` line, no death
marker (`N1p1/logs/regstart.log`).

**The look card, rehearsed as typed** at 1366x768 under openbox with a copy of the settings
as HOME (`N1p1/run_look.sh`, `lk3.tcl`), five times: three while the card and the probe
were corrected (04:50 to 04:52), once at 05:03 and once more after the last change of all
(05:12:33, `N1p1/out_look_1366_final.txt`): rc 0, the
lines of the earlier record apart from the milliseconds, every figure and sentence the
card quotes as the card has it (step 5: `5.52m`, `5.96m`, `-7.3%`; step 6: no number, `not
worked out`, the tip's sentence; step 9: `W = 88.71 gives sigma(dVGS) 2m`; step 11:
`W = 187.77 gives sigma(dVGS) 999.7u (asked 1m; the next W is past it)` ... `; L = 0.32 (W/L
kept)`; step 12: `... the nearest is 196u, at W = 1010` ... `; L = 1.71 (W/L kept)`). What the
rehearsal changed in the card: step 2 (the reader's F7); the place of the tick and of the
field `VDS` (the frame `Environment`, not "at the left"); the field's own form of a value
(`0.900`, `0.000`); the tip's lines of step 4. My first rehearsal lost the typing of step 9
(the way the probe ended the right-click menu, as in the reader's run) and my second did
not take the menu's entry (a click made up from Tcl on the entry): from the third on the
menu is ended by Tk's own way, the entry taken by its own command, and the typed `2m` goes
into the field by the click alone.

## Cards: the choices of the pass (COMMON point 115), one card each

**P1 — the floor's form and size (R1).** Asked: decide the floor from what you measure, the
change of current for the gate step against the solve's own tolerance on that current.
Built: a change of 1 fA (`opa::mm_floor`), and for a wide device 5e-13 of the most current
its width carries (`opa::mm_floor_w`), the larger of the two: about a thousand of the
rounding steps measured. Other: (a) the nominal tolerance (`reltol` times the current plus
`abstol`): takes the figure at 93 fA that the reader's Monte Carlo supports; (b) a part of
the twins' own current: takes the figure of a transistor in deep triode at a high gate
voltage, where gm/id is under 1 per volt; (c) a constant 1 fA alone: leaves the wrong
figure on a wide device. Undo: the two variables.

**P2 — what the floor costs.** Built: with the floor some points that had a right figure
have words: a transistor of 1 um under about 20 fA of channel current (VGS -0.1 V on the
nfet 1/0.15: 29.03 mV before, words now), the pfet 1/0.15 at VDS = 1 nV, the lvt 10/0.15
at VGS -0.3 V (5.98 mV before, 2 % off its 6.12). Other: a lower floor (figures further
down, with the rounding in their second figure). Undo: `opa::mm_floor`.

**P3 — the bound is on the wait, not on the load (R3).** Asked: the wait for the twins to
load is bounded by a variable of its own, 15 s unless an honest load needs more. Measured:
an honest load needs 35 s on the stock simulator with the tree's whole library. Built: the
15 s count from the moment a solve has its own answer and finds the twins still loading;
the load itself keeps its bound. So a stuck second simulator holds the window 15 s after
the device's own load (0.3 s on the user's build, 35 s on the stock one), and an honest
slow load loses nothing. Other: a plain bound on the load: 15 s takes the figure from every
analyzer on the stock simulator (measured: twelve points of twelve had words); 90 s or so keeps
it and holds the window that long behind a stuck one. Undo: `opa::_mm_late`, the timer in
`opa::_mm_ask`.

**P4 — the tie's arithmetic (R2).** Asked: a drain step beside the gate step, each draw's
current divided by the sum of the two. Built: exactly that, with two more twins at the end
of the deck (the numbers of the others are what they were), stepped by the gate's own step
(`opa::mm_dv`); the floor of R1 is asked of the gate's change with the tie too. Other: twins
with gate and drain stepped together. Undo: the `diode` arm of `opa::_mm_figure`.

**P5 — the two more twins are always in the deck** (the tick can come at any time and the
deck is loaded once): every solve of the twins solves six devices where it solved four on
a one-draw model. Measured on the user's build: a change of a size 43 ms and 60 ms
(`N1p1/logs/load_fork.log`), where the first builder's table has 39 to 44 ms. Other: a deck
per state of the tick (a reload at every tick). Undo: the loop in `opa::mm_deck`.

**P6 — which of the two the row is, in the tip only.** Asked: the tip and the spec say
which. Built: one sentence in the tip for each state of the tick; the words to the right of
the figure stay the user's `2 FETs eq size` in both. Other: other words beside the figure
with the tick. Undo: `opaw::rows_tip`.

**P7 — a binned model is told by its `.model` cards (R4).** Built: more draws than twelve
in more than one `.model` card is called binned, in the sentence above; one card with more
than twelve draws keeps the old sentence. Other: the Limits line alone. Undo: the `bins`
arm of `opa::_mm_scan`.

**P8 — a draw on the `.subckt` line gives true words, not a figure (F8).** Built: `mismatch
model not read` with its sentence. Other: step it (the draws' parameters would have to be
declared before that line). Undo: `onhead` in `opa::_mm_scan`.

**P9 — what a `$` comment is (F8).** Built: a `$` at the line's start or behind a blank or a
comma starts a comment (ngspice's own rule as I know it; not checked against the
simulator's source). A `$` inside a word is text. Other: every `$`. Undo: `opa::_mm_code`.

**P10 — the column of the words is sized from the table's width (F6).** Asked: if it is the
column's weights or its minimum width. Built: neither alone does it (the table gives the
shortage to the stretching column first, which is the names', and then eats the columns
from the right, figures included), so the column's WIDTH is set from the table's width at
every change of it: the names keep their own 130 pixels while the words' column has
anything to give. A window that still has its own size grows and shrinks with the words as
it did. A table counts as short only when it is eight pixels short or more, so that a
window at its own size can never be taken for a narrow one (it would shrink at every turn);
my first form of the test, the window's asked width against its width, could have. Other: a
Limits line. Undo: `opaw::fit_note` and its binding.

**P11 — the look card has two steps more** (the tick, the drain at 0 V), fourteen in all,
and step 2 names the title bar. Other: R6's step 2 alone.

**P12 — the family.** Asked: every other suite whose name holds `opa` or `op_`. Read as the
word (`opa`, `_op_`, `test_op_`) plus the suites that name the engine by a grep of `opa::`,
`opaw::`, `op_analyze`, `op_design`: twelve others. The letters `op_` are also in seventeen
names of other subjects (`prop_`, `stop_`, `drop_`, `hop_`, `loop_`): those were run too,
on both arms, as the brief's words ask. Twenty-nine names in all hold `opa` or `op_`: the
item's suite, the two older suites and twenty-six others (nine by the word, seventeen by
the letters); three more name the engine without the letters (1929, 1947, 1970).

## What the pass changed that no ruling names (against the code as found)

* Some points far below threshold, and the pfet at a nanovolt of drain voltage, had a right
  figure and have words now (P2); two had a wrong figure and have words now (finding F2).
* Every solve of the twins is of two devices more (P5): a change of a size takes 43 ms
  where the first builder measured 39 to 44 ms (the nfet 1/0.15, the user's build).
* The tip of the table is one line longer (which of the two the row is).
* A model whose text names a draw function in a `$` comment gets its figure (it had words);
  a model with a draw on its `.subckt` line gets `mismatch model not read` (it had `no
  mismatch model`); a binned model gets another sentence in the tip, the same words.
* A window closed while a solve waits for the twins leaves no timer; the window's array
  has one key more while its table is short (`note_short`) and the twins' record one more
  (`parktimer`).
* Nothing else: the commands' answers, the other rows (228 and 38 lines against Before),
  the eighteen figures of the builder's table, the suites `test_opa_engine` and
  `test_opa_window` (not edited by the pass) are what they were.

## Gaps I know of

* Row R1c, row S17's last form and row W8's waits were not run on the code as found (above).
* The floor is taken from four devices on two simulators, one corner, 27 degrees; the
  rounding step was read off three widths. Near the floor on a wide device the draws'
  currents are a few tens of rounding steps: the figure of the 1000 um device at VGS = 0 is
  0.5206 mV where it is 0.5285 mV at 0.1 V (1.5 % apart; I cannot say how much of that is
  rounding).
* The tie was held against the reader's two Monte Carlo figures (two nfets at 0.9 V, the
  user's build). No pfet, no other bias, no Monte Carlo of my own.
* The stock simulator: its load of the whole library takes 35 s (older, the device's own
  too); behind a stuck second simulator the window is held 15 s after that.
* A pair of which only ONE transistor is diode-connected (a mirror) is neither of the two
  figures; the issue file's Limits say so.
* `opaw::fit_note`: words that grow longer (a model that turns out not to be read after a
  change of corner) get their whole width when the table was not short: a window at its own
  size grows with them, as it did; a window the user has sized, wide enough for the old
  words and not for the new, then squeezes the names by the difference until its next
  change of size (the found code's behaviour there; not tried). A table that was short keeps
  the names' width and trims the words. "Short" is eight pixels short or more.
* The binned sentence was fenced on a model made in the suite, not on the PDK's file.
* No row forces a table exactly as wide as it asks to be (the case the eight pixels of
  `opaw::fit_note` are for); rows W3 and W8 hold the window at its own size.
* The look was rehearsed at 1366x768 only; the title-bar click and the menu entry of step 8
  were not real events (the card's last section says how).
* The full regression was not run (the driver's).

## Findings

### F1 (HIGH while it stood; made and cured in this pass) a bound of 15 s on the twins' load takes the figure from every analyzer on the stock ngspice
The ruling's default. Measured before hand-back: 35 s of honest load there. Cured by P3.
The driver should know that the ruling's number does not hold as a bound on the load.

### F2 (MEDIUM, older than the pass, cured in it) far below threshold the found code showed a number made of rounding
14.1 mV where the figure is 6.1 mV (lvt 10/0.15 at VGS -0.5 V), 0.36 mV where it is about
20 mV (pfet 1/0.15 at VSG -0.5 V). A sibling of the reader's F2 with the same cause; the
floor cures it. Nobody biases there; ranked by the rule of point 66.

### F3 (LOW, older) on the stock ngspice the analyzer takes 35 s to open with the whole sky130 library
Before the item too (the device's own load). Not this item's.

### F4 (LOW, the papers) two figures in the issue file are the second reader's, not mine
The 540 draws of the binned nfet and the name of the PDK's binned file: I did not read
`/home/analog/pdk` (COMMON point 57). Said in the issue file as the reader's.

## What the driver must decide

1. P3: the 15 s as a bound on the WAIT after the device's own answer (built), or a plain
   bound on the load long enough for the stock simulator.
2. P1 and P2: the floor at 1 fA (5e-13 of the width's most current), which also blanks some
   right figures under about 20 fA.
3. P6: the words beside the figure stay `2 FETs eq size` with the tick; the tip says which.
4. The first builder's open cards (C1 to C18) stand as they were, with C8 now built the
   other way by ruling R2, and C3 and C11 corrected.

## Join

Whole, for the item and the pass together. No other item of the batch is known to me to
change these files; the first builder's `## Join` above holds for the quiz bank, the
registration lists and the two older suites, which the pass did not touch.

**Every proc changed** — `src/opa.tcl`: `opa::new`, `opa::destroy`, `opa::connect`,
`opa::is_given`, `opa::_solved`, `opa::design_knobs`, `opa::knob_range`, `opa::design_on`,
`opa::design_off`, `opa::_seek_sig`, `opa::_seek_turn`, `opa::_seek_end`, and the list
`opa::derived`. `src/opa_window.tcl`: `opaw::build`, `opaw::build_design`,
`opaw::refresh_rows`, `opaw::refresh_design`, `opaw::use_as_knob`, `opaw::field_tip`.
(The pass changed `opa::destroy`, `opaw::build` and `opaw::refresh_rows` again.)

**Every proc added** — `src/opa.tcl`: `opa::design_knob`, `opa::_tied`, `opa::_mm_files`,
`opa::mm_scan`, `opa::_mm_code`, `opa::_mm_scan`, `opa::mm_deck`, `opa::mm_note`,
`opa::row_note`, `opa::_mm_drop`, `opa::_mm_off`, `opa::_mm_connect`, `opa::_mm_cb`,
`opa::_mm_loaded`, `opa::_mm_late`, `opa::_mm_ask`, `opa::_mm_answer`, `opa::_mm_figure`,
`opa::_mm_into`, `opa::_mm_back`; the variables `opa::mm_on`, `opa::mm_max`, `opa::mm_eps`,
`opa::mm_dv`, `opa::mm_floor`, `opa::mm_floor_w`, `opa::mm_load_ms`, `opa::mm_words`,
`opa::mm_scans`. `src/opa_window.tcl`: `opaw::note_width`, `opaw::fit_note`,
`opaw::rows_tip`.

**What a merge must keep.** In `opa::_solved` the block of the matched pair stands after
the "cannot carry" check and BEFORE `if {$trial}`, and it returns early with `busy` set.
In `opa::destroy` the wait's timer is cancelled and the second server stopped beside the
first, after the analyzer's array is forgotten. In `opa::_mm_ask` the `loading` arm parks
the solve AND arms the timer; `opa::_mm_loaded` returns at once unless the state is
`loading` (the answer of a load that was given up must change nothing) and cancels the
timer; `opa::_mm_drop` cancels it too. In `opa::_mm_figure` the order is: the answer's
errors, the currents read (2n+4 of them), the floor on the gate's change, the tie's arm,
the sum. In `opa::mm_deck` the two drain twins are the LAST two (`XM<2n+3>`, `XM<2n+4>`),
so that the draws' twins keep their numbers; `opa::_mm_ask` prints `2n+4` currents. In
`opaw::build` the column `note` has `-minwidth 0 -stretch 0` and the table a `<Configure>`
binding to `opaw::fit_note`; `opaw::refresh_rows` calls `opaw::fit_note $w` where it set
the column's width.

**For a neighbour's suite or paper.** Another item that adds a computed row or a knob meets
rows W1, W2, W4 of `test_opa_engine`, L4, L15b, Z10 of `test_opa_window` (the first
builder's). A suite that feeds `opa::_mm_figure` an answer by hand gives it `2n+4` currents.
The tip of the table (`opaw::rows_tip`) has four lines with a figure and five without; a
look card that quotes "the tip's last line" as the `sigma(dVGS):` line is now wrong (the
card N1 is corrected; no other card or look file of the tree quotes it: grep of
`/home/analog/gbs15/R14/cards` and `doc/claude` for `standard deviation of the difference`).

## Housekeeping of the pass

* **Time.** Started 04:19:35; the chains ended 05:15:44, the last runs (row S18) 05:20:12, and this section was written at 05:20:54 by `date`. The guard made me wait 0 s in all (it never held a start: `N1p1/logs/guard.log` is empty).
* **About my own runs.** Every build-free start (there was no build: Tcl only) of a suite,
  a probe under `tclsh` that starts a simulator, and xschem went through
  `sh /home/analog/gbs15/R14/ok_to_run.sh && nice -n 15 ionice -c 3 ...` with
  `TMPDIR=/home/analog/t14/n1p1`, one process tree at a time, each under a `timeout`; xschem
  only through `run_suites.sh` and `gated_xschem.sh` with `env -u DISPLAY
  AUDIT_DISPLAY=private`. No `kill`, `pkill` or `killall`; no sub-agent; nothing on the
  user's screen; no commit, no `git stash`, `reset` or `checkout`.
  **One background chain of mine I ended with the harness's TaskStop** (04:42, the first
  measurement chain, while its stock run was giving words at every point for the reason of
  finding F1): counted after it, no process with a folder of mine was left (0 `tclsh`,
  `ngspice`, `stdbuf`, `sleep`).
  **Five times another state of the code stood in the copy's `src/`** for the red runs:
  four times the code as found (`N1p1/red.sh`, `red2.sh`, `red3.sh` twice: `src/opa.tcl` and
  `src/opa_window.tcl` from `N1p1/found/`, and a copy of the suite
  `tests/headless/test_red_tmp_2282.tcl`), once the last code without one line
  (`N1p1/red4.sh`), each time put back and compared (`cmp`) by the same script; the copy of
  the suite is removed. The last state of the two
  files is also in `N1p1/new/`.
  Two text-only helpers ran plain (no simulator, no xschem): `tclsh` for `info complete`,
  `issue_stamp.tcl` and `check_lists.tcl`.
* **The last rehearsal's simulators** (`N1p1/out_look_1366_final.txt`, 05:12): two ngspice
  processes were started under that xschem (the device's and the twins'), the same two
  after `Reset to sim`, none after the analyzer's window was closed; after xschem's end no
  ngspice with a folder of mine exists (counted by `/proc/<pid>/cwd`).
* **The shared logs `/tmp/Xschem.log*`:** newest before my first start `/tmp/Xschem.log` of
  13 December 00:41:44; the same file and time after my last: no start of mine wrote there. My look starts (the user's
  start line has no `--nolog`) wrote `Xschem.log`, `.1` to `.4` under
  `/home/analog/t14/n1p1`; removed by their full paths, the folder is empty (the test
  homes and the Xvfb key folders of the runs went with their runs).
* **`*~.sch` and `*~.sym` in the copy** outside `tests/headless/.scratch`: 0 at my start,
  0 at my end (one was there for seconds at 04:49 while a suite of the three-arm
  chain ran, and gone at the next look).
* **`/tmp/xschem_emergencysave_*`:** I removed none. 104 are newer than my start (by their
  minute: 04:22 one; 04:37 one; 04:49 two; 04:53 three; 05:02 five; 05:06 three; 05:07
  seventy-nine; 05:09 ten). By their times most fall into runs of mine (the window suite at
  04:49, the probes and suites at 04:53 and 05:02, `test_registered_banner_1626` on its two
  arms from 05:06:48 to 05:08:19, the family at 05:09); other agents ran suites at the same
  time and the names do not tell them apart. The driver decides.
* **`git status --short`** in the copy: the seven changed and three new files of the first
  builder's list, nothing else (ten lines, as at my start). `info complete` of the quiz bank and of the three
  Tcl files I changed: 1. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`. `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14n1`: `terminators: 2 (want 2)`, `hcases: 524 entries`, `dcases: 504 entries`, both ending
  in `headless/test_no_untitled_litter`, `dups=0`, `stray entries outside the lists: 0`.
* **Point 76.** Searched `doc/claude/issues` for `diode-connected`, `gate tied to drain`,
  `tied to the drain` and for the marks of a question the user kept (`leave ... for me`,
  `THE RULING IS STILL THE USER'S`) beside `OP Analyzer`, `opa::`, `mismatch`, and read
  `owed.sh show` (read only): nothing on the pass's subjects; `op_analyzer_apply_cmds` and
  `op_analyzer_stop` are open and untouched.
* **My folder** `N1p1/` (3.6 MB): the probes (`p1_floor.tcl` to `p6_win.tcl`, `lk3.tcl`),
  their logs and tables, `found/` (the two Tcl files, the suite, the issue file, the spec
  and the look card as the pass met them), `new/`, `home.look/` (a copy of the reader's copy
  of settings files: it holds names of the user's designs and must not go into a tree),
  `standin.sh`. No raw file, no Monte Carlo run of mine.


## The last pass

The last small pass of item N1, on the driver's rulings L1 to L5
(`/home/analog/gbs15/R14/rulings14_N1c.md`) over the closing read
(`/home/analog/gbs15/driver/verify14_N1c.md`: HOLDS, 6 LOW). Tcl only, no build. The code as
this pass found it is kept in `/home/analog/gbs15/R14/N1l1/snap_found/` (taken before the
first edit: `src/opa.tcl`, `src/opa_window.tcl`, the suite, this receipt, the issue file,
the spec, the quiz bank, the look card). Against it the pass changed three procs of
`src/opa.tcl` (`opa::_mm_code`, `opa::_mm_scan`, `opa::_mm_late`), the suite (two rows more,
one turned), and papers. Probes and logs: `/home/analog/gbs15/R14/N1l1/` (`logs/chain.txt`
is the record of every run, in order).

## What is built (the last pass)

| ruling | what it became | where |
|---|---|---|
| **L2** the binned sentence only of a binned library | `opa::_mm_scan` follows which lines are a `.model` card's (the `.model` line and its `+` lines; a line that is all comment ends no card), counts the draws that stand inside the cards and the cards that hold one, and says `is binned: ...` only when there are more draws than are stepped, more than one card, EVERY draw inside a card and EVERY card with one (card L-2). Otherwise more draws than twelve get the plain sentence `makes <n> random draws, more than the OP Analyzer steps (12): no figure`. | `opa::_mm_scan`; row M15 (new), row M13 as it was |
| **L3** `//` is an end-of-line comment | `opa::_mm_code` cuts the line at the first of `;`, `//` and a `$` at the line's start or behind a blank or a comma. The comment stays in the copy the second ngspice loads. A `$` with no blank before it: a Limits line, nothing built. | `opa::_mm_code`; row M14 (new) |
| **L1** the bound stays, the tip names the cure | The 15 s are as built. The sentence of `opa::_mm_late` now ends `... : given up. Choosing another corner, or opening the OP Analyzer again, starts the second ngspice once more` (the tip adds its full stop). The issue file's Limits say `once for each load of the models (the window opened, another corner chosen)` and have a line of their own for an honest second simulator later than the bound, with the closing reader's figures. | `opa::_mm_late`; rows S17.1 and S17.2 (turned: the whole sentence) |
| **L4** a draw on the `.subckt` line | Nothing built. The Limits say it as measured (first physical line: words; a `+` continuation of it: stepped, figure right; the closing reader's figures). The source comment in `opa::_mm_scan` no longer gives a reason: it says that a draw on the first physical line is not stepped and that one on a continuation is. | the issue file; the comment |
| **L5** rows and papers | In place in this receipt: where R1c and S18 were seen red (a paragraph under "The rows of the pass", naming the closing reader's logs); card C8 says what is built after R2; the two "fifteen" lines name the CONTINUOUS library. The Limits' line on the floor carries the closing reader's figures (right figures blanked between about 2 and 25 fA on a 1 um device; 4.2 % low at 3.7 pA on a 200 um one). | this receipt; the issue file |

**"Neither is in the sky130 models of this tree"** (the Limits' words for a draw on the
`.subckt` line and for a draw function behind a `$` with no blank before it), as counted at
06:15 and 06:42 over the `.spice` files under `sky130A/models` (an `awk` and two greps, read
only): no draw function on a first `.subckt` line, none on a `+` continuation of one, none
behind a `$` that follows another character, none behind `//`.

**The cure, followed in the state the give-up leaves** (COMMON points 9 and 37;
`N1l1/q_cure.tcl`, `logs/q_cure.log`; the engine under `tclsh` on the tree's whole sky130
library, the user's ngspice build behind a stand-in that only sleeps for the twins while a
file is there, the bound as shipped):

| step | the row | the second ngspice |
|---|---|---|
| opened, the second simulator not answering (15.4 s) | `not worked out`, the tip's sentence as above | off |
| a change of W (not a cure) | `not worked out` | off |
| `Reset to sim` (not a cure) | `not worked out` | off |
| **another corner** (`ss`) | 29.399 mV | ready |
| back to `tt` | 29.362 mV (the plain model's figure, the closing reader's) | ready |
| a second analyzer, the second simulator not answering again | `not worked out` | off |
| **the OP Analyzer opened again** (that one destroyed, a new one on the same device) | 29.362 mV | ready |

So the sentence is true as written: both things start the second ngspice once more, and
where it then answers the figure is back. Where it still does not answer the wait is paid
once more (the closing reader's `q4_fork.log`: 15.3 s again). The click on the corner list
and the key that opens the window were not typed in a window: the engine's calls behind
them were (`opa::set_corner`; `opa::destroy`, `opa::new`, `opa::connect`).

**The `//` forms on a real simulator** (not a row: `N1l1/q_slashes.tcl`,
`logs/q_slashes.log`, the user's ngspice build): the tree's nfet with
` // was gauss(0,0.1,1) once` and with ` // was agauss(0,2,1) once` behind one line: one
draw, a copy to step, and the row is 29.362 mV (16.138 mV at W = 2) in both, the plain
model's figure in the same run. The form of row M15 there: `mismatch model not read` and
the plain sentence, at both widths. No ngspice left.

**The real binned library** (text only, read only; `N1l1/q_binned.tcl`, `logs/q_binned.log`,
after the closing reader's `q8_binned.tcl`): the five models of the open PDK's binned library
still get the binned sentence with the same counts (180 bins and 540 draws, 108 and 432, 88
and 352, 88 and 352, 198 and 792), and the five of the continuous library a copy to step of
the same length as before the pass (283563, 302801, 220982, 237618, 297820 characters).

## The rows of the last pass, and how each was seen red

One run of the suite as it stands on the code as found: this copy's xschem with
`snap_found/src/opa.tcl` sourced before the suite (`N1l1/red_prelude.tcl`; `--nogui`, both
simulators; `logs/red_nogui.log`): 58 rows ok, 4 FAIL, and the FAIL lines are exactly the two
new rows and the turned one on each simulator:

| row | what it holds | on the code as found | on the last code |
|---|---|---|---|
| M14 (new, text) | the tree's nfet with ` // was gauss(0,0.1,1) once` and with ` // was agauss(0,2,1) once` behind one line of its sub-circuit: one draw each, a copy to step, the comment kept in the copy, and in the twins' deck two lines with a draw's parameter (one pair) | `{{0 {mismatch model not read}} {2 {}} 0 4}` | `{{1 {}} {1 {}} 1 2}` |
| M15 (new, text) | the closing reader's form `thirteen_two_cards`: the tree's nfet (which holds several `.model` cards: the row counts them and asks for more than one) with twelve more draws in `.param` lines | `... is binned: it writes its random draws once for each of its 48 size bins (13 draws in all ...` | `the model sky130_fd_pr__nfet_01v8 makes 13 random draws, more than the OP Analyzer steps (12): no figure` |
| S17.1, S17.2 (turned) | the tip's whole sentence after a give-up (2 s in the row) | `... : given up` | `... : given up. Choosing another corner, or opening the OP Analyzer again, starts the second ngspice once more` |

Row M13 is as it was and green on both codes (its model's draws stand in its `.model`
cards). No row was weakened; row S17's title says what its sentence now ends with. M14 and
M15 are text rows (no simulator): the figure itself, for the two `//` forms, is in the
probe above. No row compares a time; S17's bound and waits are as they were.

The binned rule beside the rows (`N1l1/q_card.tcl`, text only; `logs/q_card_found.log`,
`logs/q_card_last.log`; seven made-up models): seven cards of two draws: the binned sentence
on both codes, and also with a line that is all comment (`$ ...`, `// ...`) between a
`.model` line and its `+` line; thirteen draws in `.param` lines beside seven cards without
a draw, and one draw in `.param` beside seven cards of two: the binned sentence on the code
as found, the plain one on the last code; thirteen draws in ONE card: the plain sentence on
both; twelve draws in `.param` lines: a copy to step on both.

## Runs on the last code (the last pass)

`tests/headless/run_suites.sh`, private Xvfb (`env -u DISPLAY AUDIT_DISPLAY=private`), each
behind the guard; `logs/chain.txt` has every line. The item's suite ran twice in each form:
at 06:16 to 06:18, and again at 06:36 to 06:37 after the one condition of card L-5 went in
(`src/opa.tcl` did not change after that); the figures are the same both times.

| run | verdict |
|---|---|
| `test_opa_mismatch_sigma_2282` `--nogui` | ALL PASS (62 checks), 8 `skip:` (W1 to W8: need a display) |
| the same, the display | ALL PASS (70 checks), no skip |
| the same, `--logdir` | ALL PASS (70 checks), no skip |
| the same as the regression's no-display arm starts it (cwd `tests/`, `headless/gated_xschem.sh --nogui --pipe -q --nolog --script headless/test_opa_mismatch_sigma_2282.tcl`) | exit 0, the whole line `OVERALL: ok (62 checks)`, `RESULT: ALL PASS (62 checks)` last, no `FAIL` line, the 8 `skip:` |
| `test_opa_engine` | `--nogui`: ALL PASS (321 checks), 69 skips; the display: ALL PASS (320 checks), 70 skips (its band DP, as before the pass) |
| `test_opa_window` | `--nogui`: SKIP (the suite skips itself: needs Tk/X; nothing ran); the display: ALL PASS (128 checks) |
| `test_startup_quiz` | `--nogui`: ALL PASS (736 checks); the display: ALL PASS (821 checks) |
| `test_issue_stamp` | ALL PASS (102 checks) on both |
| `test_no_untitled_litter` | `--nogui`: ALL PASS (28 checks), 2 skips; the display: ALL PASS (29 checks), 1 skip (G1: not started by the regression) |
| `test_home_isolation` | ALL PASS (123 checks) on both |
| `test_registered_banner_1626` | ALL PASS (10 checks) on both |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)` |
| `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14n1` | rc 0; `dups=0`, `stray entries outside the lists: 0` |

The suite has 62 checks where it had 60 (`--nogui`) and 70 where it had 68: rows M14 and
M15. The registration lists and the quiz bank were not touched.

**The look card's bench, the figure before and after** (the closing reader's `lk_hz.tcl`
copied, a copy of his copy of the settings as HOME, 1366x768, openbox; `N1l1/run_look.sh`).
Before: his records `N1v/c1/out_hz_fork.txt` (the user's ngspice build) and
`out_hz_stock_3.txt` (the stock one). After: `N1l1/out_hz_fork_last.txt` and
`out_hz_stock_last.txt` (on the last code; `out_hz_fork.txt` and `out_hz_stock.txt` are the
same runs from before card L-5's line). On both simulators, before and after, to the digits
shown: `5.96m`, `5.96m`, `2 FETs eq size` once the models are loaded and after the watch;
`2.98m`, `5.96m`, `-50%` after W = 40; `3.02m`, `5.96m`, `-49%` after VGS 0.7; `5.96m`,
`5.96m` after `Reset to sim`; two simulators while the window is open, none after it is
closed. (The stock run was started with `/usr/bin` first on PATH, as the closing reader's.)

**The look card** `/home/analog/gbs15/R14/cards/N1_look.md`: not changed. It quotes none of
the sentences the pass changed (its line on a second ngspice that does not answer says
`not worked out` after 15 s, row S17: still so; its line on the binned library names row
M13: still so).

## Cards: the choices of the last pass (COMMON point 115), one card each

**L-1 — the cure's words (L1).** Asked: the sentence ends with what brings the figure back,
as measured: choosing another corner, or opening the OP Analyzer again, starts the second
ngspice once more. Built: those words as a second sentence after `given up`. It says what
starts the second ngspice, not that the figure will then be there (it is when that
simulator answers; followed above). Other: `to get the figure, choose another corner or
open the OP Analyzer again`, which promises more than is known. Undo: the one string in
`opa::_mm_late` and the same string in row S17.

**L-2 — what "its draws stand inside its `.model` cards" means (L2).** Asked: binned only
when the draws stand inside the `.model` cards. Built: only when EVERY draw stands inside a
card AND every card holds one, so that `once for each of its <N> size bins` is true whenever
it is said. A model with some draws in `.param` lines and some in its cards, and one of
whose cards only some hold a draw, get the plain sentence. Other: (a) binned as soon as any
draw stands in a card; (b) every draw in a card, whatever the other cards hold. Words either
way, never a figure. Undo: `&& $drawn == $bins` (and `$ncard == $n`) in the test of
`opa::_mm_scan`.

**L-3 — where `//` begins a comment (L3).** Asked: what follows `//` is dropped as what
follows `;` and `$`. Built: at the first `//` anywhere on the line, as ngspice takes it
(no blank needed before it), on the `.subckt` line too. Other: only behind a blank, as for
`$`. Undo: the two lines of `opa::_mm_code`.

**L-4 — the row on the tip's text is S17, turned (L1).** Asked: one row on the tip's text.
Built: row S17 (each simulator) holds the whole sentence as the give-up really writes it;
no text-only row beside it, so where no ngspice is found the sentence has no row (S17 then
prints its `skip:`). Other: a text row that calls `opa::_mm_late` on an analyzer made by
hand. Undo: nothing to undo; the other row would be one `check` in band M.

**L-5 — a line that is all comment ends no `.model` card (L2).** Not asked. Built: in the
scan a line whose code is empty (a whole-line `$`, `;` or `//` comment) between a `.model`
line and its `+` lines leaves the card open, as a `*` line does. Other: such a line ends
the card, and a binned model written so would get the plain sentence. No row holds it (the
probe `q_card.tcl` does). Undo: `[string trim $line] ne {} &&` in `opa::_mm_scan`.

**L-6 — the spec's three sentences (no ruling names the spec).** The spec's section 3.8 said
the same three things as the code (`;` and `$` as comments; a draw on the `.subckt` line
itself; that wait once): corrected to what is built, so that it does not say what is no
longer true. Other: leave the spec. Undo: the three places in
`doc/claude/specs/op_analyzer.md` (in `snap_found/` as they were).

## Gaps I know of (the last pass)

* The cure was followed on the user's ngspice build only, in the engine under `tclsh`, not
  by clicks in a window, and not on the stock ngspice (a load takes it 35 s with the whole
  library).
* The figure of the two `//` forms was measured on the user's build only.
* Card L-5 has no row. Rows M14 and M15 need the sky130 models of this tree (they print
  `skip:` without them), as rows M5 to M13 do.
* The tip was read as text (`opa::mm_note`; row S17), not seen in a window. The tip's label
  wraps its text (`-wraplength` in `opaw::tip_show`), so the longer sentence makes the tip
  taller, not wider; how tall it stands at 1366x768 after a give-up was not looked at (the
  look card has no step with a give-up).
* Not run: the full regression (the driver's); the family beyond the suites named below.

## Findings (the last pass)

None in the item's code beside what the rulings name. One thing of the surroundings:

### F1 (LOW, not the item's) three `/tmp/xschem_emergencysave_tb_*` folders are newer than this pass's start

Made at 06:21:43 to 06:21:44, while the pass's stock look run stood at its watch (one
xschem, one sheet, `TMPDIR` in the pass's own folder, where its `Xschem.log` went). The
count in `/tmp` was 19694 at the closing reader's last reading and 19697 at 06:26. Whose
they are I cannot say; I made no start without `TMPDIR` set and removed none of them.

## What the driver must decide (the last pass)

1. **Card L-2**: the binned sentence asks for every draw inside a card AND every card with
   a draw (stricter than the ruling's words, so that the sentence is true whenever said).
   Keep, or the looser test.
2. **Card L-5**: one condition no ruling asked for (a line that is all comment ends no
   card), held by a probe and by no row. Keep, or take it out.
3. **Card L-6**: three sentences of the spec's section 3.8 corrected though no ruling names
   the spec. Keep, or put them back.
4. **Card L-4**: the row on the tip's text is S17 turned (needs an ngspice); no text-only
   row beside it.

## Join

Whole: the item, the repair pass and the last pass together (this replaces the `## Join`
of the repair pass above, which holds but for the three procs the last pass changed again).
No other item of the batch is known to me to change these files; the first builder's
`## Join` holds for the quiz bank, the registration lists and the two older suites, which
neither pass touched.

**Every proc changed** — `src/opa.tcl`: `opa::new`, `opa::destroy`, `opa::connect`,
`opa::is_given`, `opa::_solved`, `opa::design_knobs`, `opa::knob_range`, `opa::design_on`,
`opa::design_off`, `opa::_seek_sig`, `opa::_seek_turn`, `opa::_seek_end`, and the list
`opa::derived`. `src/opa_window.tcl`: `opaw::build`, `opaw::build_design`,
`opaw::refresh_rows`, `opaw::refresh_design`, `opaw::use_as_knob`, `opaw::field_tip`.
(The repair pass changed `opa::destroy`, `opaw::build` and `opaw::refresh_rows` again. The
last pass changed no proc that stood before the item, and nothing in `src/opa_window.tcl`.)

**Every proc added** — `src/opa.tcl`: `opa::design_knob`, `opa::_tied`, `opa::_mm_files`,
`opa::mm_scan`, `opa::_mm_code`, `opa::_mm_scan`, `opa::mm_deck`, `opa::mm_note`,
`opa::row_note`, `opa::_mm_drop`, `opa::_mm_off`, `opa::_mm_connect`, `opa::_mm_cb`,
`opa::_mm_loaded`, `opa::_mm_late`, `opa::_mm_ask`, `opa::_mm_answer`, `opa::_mm_figure`,
`opa::_mm_into`, `opa::_mm_back`; the variables `opa::mm_on`, `opa::mm_max`, `opa::mm_eps`,
`opa::mm_dv`, `opa::mm_floor`, `opa::mm_floor_w`, `opa::mm_load_ms`, `opa::mm_words`,
`opa::mm_scans`. `src/opa_window.tcl`: `opaw::note_width`, `opaw::fit_note`,
`opaw::rows_tip`. (The last pass added none, and no variable; it changed `opa::_mm_code`,
`opa::_mm_scan` and `opa::_mm_late`.)

**What a merge must keep.** In `opa::_solved` the block of the matched pair stands after
the "cannot carry" check and BEFORE `if {$trial}`, and it returns early with `busy` set.
In `opa::destroy` the wait's timer is cancelled and the second server stopped beside the
first, after the analyzer's array is forgotten. In `opa::_mm_ask` the `loading` arm parks
the solve AND arms the timer; `opa::_mm_loaded` returns at once unless the state is
`loading` (the answer of a load that was given up must change nothing) and cancels the
timer; `opa::_mm_drop` cancels it too. In `opa::_mm_figure` the order is: the answer's
errors, the currents read (2n+4 of them), the floor on the gate's change, the tie's arm,
the sum. In `opa::mm_deck` the two drain twins are the LAST two (`XM<2n+3>`, `XM<2n+4>`),
so that the draws' twins keep their numbers; `opa::_mm_ask` prints `2n+4` currents. In
`opaw::build` the column `note` has `-minwidth 0 -stretch 0` and the table a `<Configure>`
binding to `opaw::fit_note`; `opaw::refresh_rows` calls `opaw::fit_note $w` where it set
the column's width. From the last pass: in `opa::_mm_code` the cut is at the FIRST of the
three marks (`;`, the `$` behind a blank, a comma or the line's start, `//`); in
`opa::_mm_scan` the card's state is set AFTER the comment is cut and BEFORE the draws of
the line are counted (the `.model` line's own draws are the card's), and the binned test
stands before the plain one; the sentence of `opa::_mm_late` and the one in row S17 are one
string (the row sets the bound to 2000 and reads it back).

**For a neighbour's suite or paper.** Another item that adds a computed row or a knob meets
rows W1, W2, W4 of `test_opa_engine`, L4, L15b, Z10 of `test_opa_window` (the first
builder's). A suite that feeds `opa::_mm_figure` an answer by hand gives it `2n+4` currents.
The tip of the table (`opaw::rows_tip`) has four lines with a figure and five without; its
last line after a give-up is longer than it was (two sentences). A paper that quotes the
tip of a give-up as ending with `given up` is now wrong: none does but the issue file,
which is corrected (grep of `src`, `tests`, `doc/claude/specs`, the issue file and the look
card for `had not loaded the models`). The look card N1 quotes none of the sentences the
last pass changed and is not changed.

## Housekeeping of the last pass

* **Time.** Started 06:10:51; the last chain ended 06:40:55; this section was written at
  06:42 by `date`. The guard made my starts wait 420 s in all (six waits, the load).
* **About my own runs.** Every start of a suite, of xschem and of a probe that starts a
  simulator went through `sh /home/analog/gbs15/R14/ok_to_run.sh && ... nice -n 15 ionice
  -c 3 ...` with `TMPDIR=/home/analog/t14/n1l1`, one process tree at a time (five chains,
  `N1l1/chain1.sh` to `chain5.sh`; the second was started by hand when the first had
  written its last line, each later one waited for the last line of the one before), each
  start under a `timeout`; xschem only through `run_suites.sh` and `gated_xschem.sh` with
  `env -u DISPLAY AUDIT_DISPLAY=private`. No `kill`, `pkill` or `killall`; no sub-agent; no
  build; nothing on the user's screen; no commit, no `git stash`, `reset` or `checkout`
  (`git status` and `git diff --stat` only).
  **Three starts of mine did not go through the guard**, all plain `tclsh`, text only, no
  simulator and no xschem, each under a second: the `info complete` check after the rows
  were written (06:14), and `q_card.tcl` twice (06:20: the found code, the last code). The
  text scans after that (`q_binned.tcl`, the second `info complete`) went through it.
  **One edit while a run of mine was in flight:** card L-5's condition went into
  `src/opa.tcl` at 06:20 while the stock look run stood at its watch; that run and the fork
  one before it were repeated on the last code (chain 5), and the item's suite too (chain
  4). The fences all started after the edit.
  **The cure probe's stand-in:** 1.5 s after its last analyzer was destroyed two `sleep`
  processes of the stand-in still had a folder under my scratch; at 06:30 none (they would
  have run out by themselves by 06:26; the closing reader's log has none 2 s after a close).
  Nothing was refused. After the papers were written the stamp check and the list check
  were run once more (06:42, behind the guard; not in `logs/chain.txt`): `ISSUE-STAMP: ok
  (0 problems)`, `stray entries outside the lists: 0`.
* **Left behind:** no process with a folder under `N1l1`, `/home/analog/t14/n1l1` or the
  copy (counted by `/proc/<pid>/cwd` after each of the last three chains and at 06:41). The
  newest `/tmp/Xschem.log` is of 13 December 00:41:44, as at the closing reader's reading: no
  start of mine wrote there. My look starts wrote `Xschem.log`, `.1`, `.2`, `.3` under
  `/home/analog/t14/n1l1`: removed by their full paths; that folder is empty.
* **The folders `/tmp/xschem_emergencysave_*`** (finding F1): 19699 at 06:41, five newer
  than my start: three of 06:21:43 to 06:21:44 and two of 06:32:13. My four look starts on
  the sheet of the look card (06:19, 06:20, 06:38, 06:39) left none in the minutes of three
  of them, so these are not what a look start of mine leaves; the two of 06:32 fall in the
  minute my chain ran `test_home_isolation --nogui`. I removed none.
* **My folder** `/home/analog/gbs15/R14/N1l1/` (3.4 MB): `snap_found/`, the probes
  (`red_prelude.tcl`, `q_cure.tcl`, `q_slashes.tcl`, `q_binned.tcl`, `q_card.tcl`,
  `lk_hz.tcl` copied, `run_look.sh`), the five chains, `logs/`, the look records
  `out_hz_*.txt`, `e/` (the made-up models and the analyzers' folders), `nl/`, and
  `home.fork/`, `home.stock/` (copies of the closing reader's copy of the settings files:
  they hold names of the user's designs and must not go into a tree). No raw file.

## Found at the rehearsal of the look card and repaired (by the driver, 13 December 2026)

**The finding** (the rehearser of the first half's look cards, MEDIUM, this item's own
work): the tip of the operating point grew by the sentences about `sigma(dVGS)` from 422x59
to 422x144 and, standing under the table, lay over the Design row (the right part of the
`Knob` list, `Stop`, the words that answer a target) and the middle of the foot line while
the pointer rests on the table: the place the pointer is at right after right-click >
`Set sigma(dVGS) as target`. The code before the batch does not do it (its tip ends above
the Design row's controls). Nothing is lost; a move of the pointer takes the tip away.

**The repair**: `opaw::tip_place` takes three more arguments (the room under the control
before the next control begins, and the window's left edge and width): a tip taller than
that room goes beside the window, level with the control's top, right of it or else left
of it; with room on neither side, and for every call in the old form, it goes where it
always went. `opaw::tip_under` names what stands under a control; `opaw::build_design`
names the Design row's first control for the table. A tip that fits (the tip as it was
before the item) still goes under the table. Rows W9 (the tip lies over no part of the
Design row and of the window), W10 (its control: with nothing named the tip lies over the
Design row) and W11 (the rule of `opaw::tip_place`, six calls) in
`tests/headless/test_opa_mismatch_sigma_2282.tcl`; row T2 of `tests/headless/test_opa_window.tcl`
(every tip under or above its control) is turned for the operating point, whose tip now
stands beside the window; the spec's paragraph on tips and the issue file say it. W10 is
the red: with nothing named under the table the tip lies over the Design row.

**Not done here**: the look card's steps were typed before the repair; its step that says
to move the pointer off the table is taken out and the card typed again by the rehearser.

