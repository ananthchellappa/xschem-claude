# R11-T: a noise run of ASE-L plots its spectra (issues 2146, 2147, 2148)

Eleventh round of the batch of issue 1915, item T. Copy `/home/analog/g11t` (a linked worktree,
detached at `ce551a8a6`); probes, logs and pictures in `/home/analog/gbs15/R11/T/`. Nothing
committed. This receipt is ONE file for the item's three parts; each part adds its own heading.

# Part 1 (issue 2146): the reader of results files hands a noise read its spectra

Builder of part 1, 9 December 2026. Started 19:55 (`date`); the driver's HOLD stood from 19:57 to
21:03 (the guard printed `waited 3840 s`); written while it stood: the C change, both suites, the
issue file, the probes; everything that runs ran after it. Issue number used: **2146**. 2147 and
2148 are parts 2 and 3's and are not used here.

## C functions and procs changed or added (full names)

(The first cut's list. THE LAST STATE is `## Repair pass 2`: after it the item's whole change
of `src/save.c` is inside `read_dataset()`, and no Tcl proc is changed. Repair pass 1 had also
changed `read_raw_data_block()` and `raw_read()` and added `raw_bytes_left()` with two statics:
repair pass 2 took all of that out again; both functions are the base's text, byte for byte.)

`src/save.c`
- changed `read_dataset()` and nothing else: two locals (`noise_asked`, `integ_is_noise`), four
  lines on entry, the `noise` branch of its `integrated noise` arm (two lines), the condition and
  one assignment of the second pass after the loop; the comment over the arm (a section headed
  `ISSUE 2146`), one bullet of issue 1657's comment that was no longer so, the header of the
  second pass.
- NOT changed: `raw_read()`, `read_rawfile_by_type()`, `extra_rawfile()`,
  `read_raw_data_block()`, `skip_raw_ascii_points()`, `raw_read_from_attr()`. No argument list
  changed. **No Tcl proc is changed or added** (`git diff --stat src/` names `src/save.c` alone).

## What is built

### The cause, measured first on the code before the round (`/home/analog/g11o`)

`read_dataset()` gave a read asking for `noise` both noise plots alike, first in file order: the
arm for `noise spectral density curves` and the arm for `integrated noise` each set the plot as
taken, and the second of the two was then dropped at the variable-count mismatch. ASE-L's deck
writes the plot the analysis leaves current and then `setplot previous`: the totals first.
Measured (`rd_before.txt`, `reh/logs/t1_before.txt`): on the look's file and on a run of my own
of the bench `test_ac` in the user's form, `xschem raw read <file> noise` answered 1 point, 10
variables, first `v(onoise_total)`; `wviewer::one_point` answered 1. The card's "Today" holds.

### The rule (the comment over the `integrated noise` arm of `read_dataset()` is its full text)

For a caller that ASKED for `noise` (the type argument as given on entry):
- totals (`Integrated Noise`) that stand before the first plot the read takes are held back and
  their block is stepped over, as a plot of another type is; the spectra behind them are then
  the first plot taken;
- in such a file every later totals plot is held back too (two noise rows of one ASE-L run give
  the spectra of both, a data set each, as two AC or transient runs of one file do);
- a read that reaches the end of the file with nothing taken and totals held back is made again
  from where it began, with the arm answering as it always did (issue 1657's second pass, now
  shared): a file with totals and no spectra still answers `noise` with the totals;
- in a file whose curves stand FIRST the arm answers as it always did, to the last consequence
  (the totals behind the curves end the read at their other count of variables).

A read that names no type is not touched: `noise_asked` is set from the caller's own word.

### What a noise read now hands back (for the builder of part 2)

Measured through `xschem raw read <file> noise` and `xschem raw_read <file> noise` (the same
answer through both doors, every file) and through `ase::attach_dbs <file> noise`, which is the
read a run's plot, the plot button and Ctrl-R make (`wviewer::attach_raw`). Probe `rd.tcl`,
outputs `rd_before.txt` and `rd_after.txt`, compared by `cmp.py` into `cmp1.txt`; `sums.py`
prints one checksum line per read.

| file | plots in the file, in order | a noise read BEFORE | a noise read NOW |
|---|---|---|---|
| ASE-L's run of `test_ac`, noise alone (the look's `out/n1_C`, and my own run `reh/out/t1_after_C`; the user's ngspice build) | `Integrated Noise` (10 variables, 1 point), `Noise Spectral Density Curves` (11, 61) | `noise`, 1 data set, **1 point**, 10 variables, first `v(onoise_total)`; `wviewer::one_point` 1; `wviewer::axis_simtype {}` `op` | `noise`, 1 data set, **61 points**, 11 variables; `wviewer::one_point` 0; `wviewer::axis_simtype {}` `noise` (the logarithmic X of issue 2024) |
| the same with an operating point (`n1_B`), with AC before (`n1_W4`), with AC and a transient before (`n1_A`) | `[AC,] [Transient,] Integrated Noise, Noise Spectral Density Curves, Operating Point` | the same 1 point | the same 61 points |
| my small deck in ASE-L's order (`sim/ase_order.cir`), the user's build AND stock 45.2, binary and ASCII | `Integrated Noise` (2, 1), `Noise Spectral Density Curves` (3, 61), `Operating Point` | 1 point | 61 points, 3 variables |
| the same deck, two noise runs (`sim/ase_two_runs.cir`), both simulators | totals, spectra, totals, spectra | 1 point (the first totals) | **2 data sets**, 122 points |
| `.options sqrnoise` in ASE-L's order (`sim/ase_sqr.cir`), both simulators | `Integrated Noise - V^2 or A^2`, `Noise Spectral Density Curves - (V^2 or A^2)/Hz` | 1 point | 61 points |
| a hand-made run: `.noise` and `ngspice -b -r` (`sim/hand_batch.cir`), and `write f noise1.all noise2.all` (`sim/hand_ctl.cir`, binary and ASCII), both simulators | `Noise Spectral Density Curves` (3, 61), `Integrated Noise` (2, 1) | 61 points | **the same answer, by checksum** |

**The vectors of the read, on the ASE-L file of `test_ac`, in this order** (index 0 is the
sweep): `frequency`, `i(@c2[i])`, `i(@l1[i])`, `i(@m.xm1.msky130_fd_pr__nfet_01v8_lvt[id])`,
`i(@m.xm2…[id])`, `i(@m.xm3…[id])`, `i(@m.xm4…[id])`, `i(@m.xm5…[id])`, `i(@m.xm6…[id])`,
`inoise_spectrum`, `onoise_spectrum`. **The sweep**: `frequency`, 61 points, `1 ..
1000000.000000004` (10 per decade). Things part 2 must not lean on:
- **The spectra carry no `v(...)` wrapper** (`onoise_spectrum`, type `voltage-density`), the
  totals do (`v(onoise_total)`); under `.options sqrnoise` the totals lose it too
  (`onoise_total`). The older hand-written fixtures of band M spell `v(onoise_spectrum)`; no
  simulator of the two wrote that.
- **The order of the two spectra differs with how the file was written**: `inoise_spectrum`
  before `onoise_spectrum` in a file written by `write` of the whole plot (ASE-L's), the other
  way round in a file of `ngspice -r`. Ask by name.
- The saved device currents ride in the noise plots too (same numbers at every frequency).
- Both simulators (the user's build `ngspice-54`, through the copy
  `/home/analog/gbs15/R9/simbin/ngspice`, and stock `/usr/bin/ngspice` 45.2) write the same plot
  names, the same order and the same vector names for the same deck: one form.

**The totals** are where they were: `ase::raw_scalars <file>` (the Outputs pane's reader, Tcl,
not this function) answers `v(onoise_total)` 0.004539852 and `v(inoise_total)` 4.276985e-5
before and after; on the bench the rows read `4.54m` and `42.77u` before and after
(`reh/logs/t1_before.txt`, `t1_after.txt`, lines `B Outputs pane`, `C Outputs pane`).

### Every other read: Before against After, by checksum of the whole answer

41 real files (the look's 8 ASE-L files; 20 files of my decks with both simulators, among them
op, dc, AC, a transient made twice (a stepped run, 2 data sets), ASCII and binary; 5 copies of
them cut 100 bytes short; the 8 results files of the tree's fixtures; the list is `rd_list.txt`)
and the 54 files of band M, each
read with no type named and as `op`, `dc`, `ac`, `tran` (the real files also as `sp` and
`spectrum`), on `/home/analog/g11o/src/xschem` and on the copy. The answer compared is the
stored type, the data sets, the points, the header's case mode, every name and every value of
every data set.

| read | real files: same / differ | band M files: same / differ |
|---|---|---|
| no type named | 41 / 0 | 54 / 0 |
| `op` | 41 / 0 | 54 / 0 |
| `dc` | 41 / 0 | 54 / 0 |
| `ac` | 41 / 0 | 54 / 0 |
| `tran` | 41 / 0 | 54 / 0 |
| `sp`, `spectrum` | 41 / 0 each | not asked |
| `noise` | 20 / 21 | 17 / 37 |

The 21 real files whose noise read differs are the totals-first ones and no other (the 8 of the
look, 10 of my ASE-L-order decks, 3 cut copies of them). Each of band M's 37 moved cells is the
answer the code before gave for the same file with its `Integrated Noise` plots taken out
(`cmp1.txt`, last section: 0 exceptions), which is what the cells of kind `spectra` now hold.

### The bench in the user's form (the look's start line and libs, copied to `reh/`)

`./sky130A/run.sh …/test_ac/schematic/test_ac.sch` from a scratch workarea in a throwaway HOME
with a copy of the user's settings, 1366x768, Openbox, Tip of the day closed, Tools > `Launch
ASE-L`, Session > `Load State`, `ngspice_state1`; noise through Analyses > `Choose…` as the look
made it; rows `onoise_total`, `inoise_total`, `onoise_spectrum`, `inoise_spectrum` added through
the state by the probe (`reh/sc/t1.tcl`). Run once on the code before and once on the copy
(`reh/logs/t1_before.txt`, `t1_after.txt`; every run ended `Status: Ready`):

- **On the roads this probe drives (the run, its plot, the Outputs pane) nothing a designer sees
  changes by part 1.** ONE door of ASE-L does change, and the probe did not drive it: a SAVED
  result of a noise-alone run, opened through Results > `Select…`, draws its two spectra at the
  plot button and at Ctrl-R (the second reader's F1; `## Repair pass 1`, R1). The two logs
  differ only in times, file sizes, the session log's number, the place of the Tip of the day,
  the reads at the end and the trials named next. With noise and the operating point
  ticked the run says `op results have no sweep`; with noise alone the viewer is still handed
  the totals (`analysis=op`, the strip empty): that is issue 2147's.
- **With noise given its place in memory** (`ase::plot_sim_type` answering `noise` when nothing
  ranked above the operating point is ticked: part 2's change, not built) and the file as the
  run wrote it: before, `wviewer: test_ac_ase.raw (noise) holds one point: no curve is drawn
  from it (a curve needs two points)` and `strip 0 {} X 0 .. 10e-6 logx=0`; now, by the plot of
  a finished run and by `Netlist and Run` alike, `strip 0 {onoise_spectrum inoise_spectrum}
  X 0 .. 6 logx=1 Y 3.5e-08 .. 0.0012`, with noise alone and with the operating point beside it.
  These are the look's "would plot" figures, now with the real reader in place of its
  rewritten file. The bench's other rows are refused with the lines the look quoted.
- The Value cells of the rows `onoise_spectrum` and `inoise_spectrum` are empty before and after.
- Pictures of the whole screen, before and after: `reh/shots/t1_before_C.png`, `t1_after_C.png`
  (the product as it is after this part: the same), `t1_before_W2.png` (noise in its place in
  memory, the code before: an empty strip) and `t1_after_W2.png` (the same trial on the copy:
  `onoise` falling from about 1.2m at 1 Hz, `inoise` along the lower edge, X `1` to `1MEG`,
  `Plot: single`, the Outputs pane beside it reading `4.54m` and `42.77u`).

## Rows, and how each was seen red

`tests/headless/test_raw_noise_read_2146.tcl`, 110 checks, registered in `hcases` and `dcases`
before `test_no_untitled_litter`. Expected answers are built from the fixture table by
`nz_want`, never read off a binary. Run on the code before the round with the launcher's
`XSCHEM=/home/analog/g11o/src/xschem` (this copy's suite, that binary and its Tcl):
**50 FAILED (60 passed)** (`suitelogs/before3_nogui_test_raw_noise_read_2146.log`). Red there:
every row of A, `B …the-two-orders-answer-alike`, D's totals-first rows, E's totals-first rows,
G's two rows of the read asking `noise` after an untyped read, H1 (totals-first leg), H1b
(totals-first leg), H2, H3 (the plot named `noise` behind the totals), H4 (first leg), H5, V's
`not-a-result-of-one-point` and `attach-as-noise`. Green there and after, on purpose (they hold
"what it gave"): B's curves-first rows, C, D's curves-first and totals-only rows, E's
totals-only rows, F, G's totals-only and refused-read rows, the alone legs of H1 and H1b, H3's
second leg, H4's second leg, H6 (ASCII with CRLF line ends: the totals still answer), V's
totals rows.

`tests/headless/test_raw_ascii_point_bounds.tcl`, band M: its `noise` cells pinned the old
answer (the rule this card replaces). 20 file keys turned from kind `same` to kind `spectra`
with the reason in the band's header; on the code before the round **37 FAILED (474 passed)**,
all 37 the turned cells (`suitelogs/before2_nogui_test_raw_ascii_point_bounds.log`).

A first run of my suite on the copy was red in 28 ASCII rows: the fixture's numbers. The ASCII
reader parses with `my_atof()` (single precision), and `0.046875` came back as
`0.0468749962747097`. The numbers are now ones that parser takes exactly; the suite's header
says so.

## What I ran, with the verdict lines

Every suite through `tests/headless/run_suites.sh` from the copy's root, one at a time, each
behind the guard, `env -u DISPLAY AUDIT_DISPLAY=private` (`suites.sh`; one log per run in
`suitelogs/`, the verdict lines in `suites_*.txt`). Load 7 to 12 all along; no rerun was needed.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_raw_noise_read_2146` (mine; last run after the last row was added) | PASS 110 | PASS 110 | PASS 110 |
| `test_raw_ascii_point_bounds` (band M's cells turned) | PASS 511 | PASS 511 | PASS 511 |

Family of the brief, `--nogui` / display (checks): `test_wave_noise_log_x_2024` 11 / 26,
`test_wave_one_point_said_2065` 3 / 8, `test_ase_row_other_kind_cause_2067` 8 / 15,
`test_ase_plot_row_cure_2023` 12 / 32, `test_wave_other_doors_no_curve_2064` 6 / 50,
`test_unit_own_strip_2071` 31 / 43, `test_phase_own_strip_2022` 24 / 45,
`test_ase_saved_results_1705` 79 / 92, `test_wave_follow_at_reload_1987` 5 / 36,
`test_reload_row_with_no_curve_2021` 19 / 63, `test_ase_trnoise_1466` 91 / 91,
`test_ase_trnoise_gui_1467` 19 / 65, `test_wave_expr_reattach_1734` 35 / 76: **all PASS on both
arms**.

Fences: `test_issue_stamp` PASS 102 / 102, `test_home_isolation` PASS 123 / 123,
`test_startup_quiz` PASS 574 / 659, `test_no_untitled_litter` PASS 21 / 21,
`test_registered_banner_1626` PASS 10 (`--nogui`). `check_lists.tcl`: both lists well formed, end
at `test_no_untitled_litter`, no entry twice.

Suites a grep of `tests/` names (a typed noise read; a fixture holding `Integrated Noise`; a
suite that names `read_dataset`; a suite that reads `src/save.c` as text), each on the arms it is
registered on: `test_wave_log_strip_own_x_2073` 5 / 14, `test_calc_analysis_tokens` 107 / 112,
`test_annot_op_behind_tran_1242` 30, `test_ase_probe_deck_1724` 230, `test_backannotate_digital`
84, `test_divis_zero_1628` 142, `test_zero_point_pos_at_0852` 41, `test_raw_schname_0514` 20,
`test_annot_declutter_1244` 134 (display; it is in `dcases` alone and gives no result without
one), `test_spice_get_node_0861` 23, `test_raw_case_mode` 277 / 277, `test_raw_read_dispatch` 139,
`test_results_select` 378 / 378, `test_ase_core` 696, `test_ase_cosim` 342 / 342,
`test_ase_meas_1443` 117, `test_calc_engine` 335, `test_calc_measure` 507,
`test_calc_selector_names` 139, `test_del_negative_arg` 21 / 24, `test_hilight_case_senders`
21 / 30, `test_op_annot` 486 / 493, `test_pin_at_1724` 97, `test_raw_read_failure_0306` 63 / 63,
`test_wave_sigbrowser` 154, `test_zero_point_raw_0836` 74: **all PASS**. One more is red and is
NOT in either list: `test_rdw_seam_1245`, 1 FAILED (48 passed), row G3b; red on the text of the
base too (Findings, F2).

The `skip:` lines, read in every log: my two suites print none on any arm. The others': the
display rows of the family's suites on the arm without a display (each ran on the display arm);
row W23 of `test_op_annot` (needs `--logdir`; not run: that suite and its row are not about this
change); row REF12 of `test_ase_cosim` (needs a file of the real HOME); row G1 of
`test_no_untitled_litter` (runs only inside the full regression).

On the code before the round: `test_raw_noise_read_2146` 50 FAILED (60 passed);
`test_raw_ascii_point_bounds` 37 FAILED (474 passed).

The last step of the pass, after the last edit of a row (`suites_last.txt`): `--nogui`
`test_issue_stamp`, `test_registered_banner_1626`, `test_home_isolation`, `test_startup_quiz`,
`test_ase_saved_results_1705`, `test_no_untitled_litter`, my two suites, and `test_issue_stamp`
on the display: all PASS, the counts as above. The issue file's wording was touched once more
after that: `tclsh tests/headless/issue_stamp.tcl` says `ISSUE-STAMP: ok (0 problems)`.

Build: `nice -n 15 make -C src` behind the guard, warnings shown: one warning, `save.c: …
assignment discards 'const' qualifier`, in `align_sch_pins_with_sym()`, far from this change;
the same warning is in the driver's build log of the code before
(`/home/analog/gbs15/R11/g11o_make.log`). None from `read_dataset()`. Log: `build1.log`.

Simulations: 20, each under a second, one at a time behind the guard (`sim/runall.sh`), HOME a
throwaway with `set num_threads=2`. The bench runs: 8 (4 per start), about 2 s each.

## States beside the item that I tried

- Both read doors (`xschem raw read`, `xschem raw_read`), both block forms: rows A to E.
- A file already loaded by a read that named no type (a table of the totals under `op`, marked):
  the read asking `noise` makes a second table with the spectra; asked again it adds none; a
  request naming `op` is still given the operating point (rows G).
- A read that falls back on the totals and is refused there leaves the table that was loaded
  (row G, last).
- Two noise runs in one file, in both orders; two totals and no spectra (rows D).
- A file cut short in the spectra, a damaged header in the spectra and behind them, damaged
  totals, a casemode line in the totals' header, a plot named `noise` (rows H).
- An older file: the look's 8 results files were written before the change and read by both
  binaries (the table above).
- Not applicable to a function that keeps no state of its own: a second ASE-L session window, a
  second tab, a block one level down, a run under way, undo. Not tried: Windows.

## Time and memory

No allocation and no loop is added. A file with totals and no spectra is read twice by a read
asking `noise` (its header and one point). Measured (`tm.tcl`, the median of 200 reads, on the code before and on the copy,
`tm_before.txt`, `tm_after.txt`): the look's file with AC, a transient, noise and the operating
point, asked `noise`: 38 us before (1 point), 53 us now (61 points); asked `op` 86 and 82 us,
asked `tran` 171 and 181 us; ASE-L's noise-alone file asked `noise` 21 and 23 us; a hand-made
curves-first file 19 and 18 us; a file of totals alone asked `noise` (the second pass) 17 and
22 us. Memory: the table of a noise read of an ASE-L file now holds the spectra (61 points of 11
variables on the bench) where it held one point of 10.

## Files changed (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2024-waveform-viewer-a-noise-result-takes-a-logarithmic-x.md
 M doc/claude/specs/ase_l.md
 M src/save.c
 M tests/headless/test_raw_ascii_point_bounds.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2146-a-read-of-a-results-file-that-asks-for-noise-is-given-the-spectra-where-the-totals-stand-first.md
?? doc/claude/left_1915_batch/receipts/R11-T-fix.md
?? tests/headless/test_raw_noise_read_2146.tcl
```

`doc/claude/TEST_LESSONS.md`: one bullet (section 4), the lesson of the red first run.

## Join (for the driver and for parts 2 and 3)

- `src/save.c`: item A's part 1 changes `save_schematic()` and `write_backup()`; my hunks are all
  inside `read_dataset()` (the declarations at its top, its `integrated noise` arm, the block
  after its loop). No shared function.
- `tests/run_regression.tcl`: one line in each list, `"headless/test_raw_noise_read_2146"`,
  before `"headless/test_no_untitled_litter"`.
- **`src/ase.tcl`, NOT changed here, has a comment that this part makes untrue**: the paragraph
  `NO viewrank, FOR THE FOURTH TIME AND WITH A NEW REASON` over the `noise` entry of the
  analysis registry says a read asking `noise` is handed the one-point totals. Part 2 gives
  `noise` its place there and rewrites that paragraph; if part 2 is not built, the paragraph
  needs the sentence "since issue 2146 such a read is given the spectra".
- `doc/claude/specs/ase_l.md` (one clause) and `doc/claude/issues/2024-*.md` (three lines under
  its fourth Limit) say what the reader does now. Issue 1657's file says "which plot a read
  asking `noise` is given is untouched and is still file order": true of its date, left as it is.
- Row D7k of `test_ase_core` (noise has no place in the viewer) is part 2's to move, not touched.
- No tip-of-the-day question in this part, by the driver's ruling R1: the one door a designer
  notices in part 1 (a saved result of a noise-alone run) gets its question from part 3, which
  the brief gives the question to. The bank's question `wv-noise-result-log-x` stays true (its
  proof reads `wviewer::axis_simtype` of a table that holds the totals alone).
- **For part 3: the saved result of a noise-alone run is LIVE since part 1.** `ase::saved_viewtype`
  (older) notes it `noise`; `ase::ui::rsel_pick_saved`, `ase::ui::rsel_arm`,
  `ase::ui::rsel_commit` and `results::select <path> noise` then ask the reader for noise, and
  the plot button and Ctrl-R draw the two spectra (rows T2146-R of my suite, display). Part 3
  adds its question and looks at that door; it does not build it twice.
- **For part 2: a result SAVED BEFORE must still open.** `ase::saved_viewtype` asks
  `ase::plot_sim_type` first, and parts 2 and 3 change its answer: a result saved from noise
  beside the operating point is noted `op` today and would be noted `noise` after (COMMON.md,
  point 67). Keep such a saved result, made by the code before, and open it after the change.
- **For part 2: ASE-L's rows of totals are read with no type named** (`{}`) and must keep being
  read so: with `noise` named the evaluator is given the spectra and `v(onoise_total)` is an
  unknown token there (the reader's F5).
- **For part 2 (the reader's F9, older):** two refusals on its road name a cure that cannot be
  followed: a row `onoise_total*2` on a noise-alone bench says `write vt(onoise_total),
  vf(onoise_total), vdc(onoise_total) or vs(onoise_total)` (none of those analyses holds a
  total), and `ymax(onoise_spectrum)` says `that result has no sweep for ymax to read an X on
  (sim_type noise)`. Part 2's "one fitting line each" meets both.

## Decisions that are the user's

OPEN (two sensible behaviours; I built the first):
1. **Several noise runs in a file whose curves stand first** (hand-made; no run of ASE-L writes
   one): the first run's spectra, as before. The alternative: every run a data set, as a
   totals-first file now gives. One condition in the same arm; it changes what such a file gave.
2. **A damaged or cut file, totals first** (issue 2146, Limits): read as the same file with its
   totals taken out always was. The alternative: fall back on the totals, the old answer, with
   a second rule. (Repair pass 1 built `say` on the driver's delegation; repair pass 2 took it
   out again: the cut file is issue 0299, which the user kept. `## Cards`.)

CONFIRM (a choice I had to make to build at all):
3. **Two noise runs, totals first, give the spectra of both as data sets** (two noise rows in
   one ASE-L run). The narrower cut I had first gave the first run's spectra alone and ended the
   read at the second run's totals with the reader's mismatch warning; I took the one that reads
   like two AC rows do.

Of the item, not of this part (the brief's list; nothing built): noise beside AC (the run shows
AC), a logarithmic Y, a strip for each spectrum in single plot mode.

## Repair pass 1 (rulings `/home/analog/gbs15/R11/rulings11_T1.md` on the second reading `/home/analog/gbs15/driver/verify11_T1.md`)

9 December 2026, 21:57 to 22:20 (`date`); no wait of the guard. Probes and logs of the pass:
`/home/analog/gbs15/R11/T/p2/`. Where a section above says otherwise, this one is the last
state. The rule of the first cut is untouched: `noise_asked`, `integ_is_noise`, the arm's
condition `integ_is_noise || (taken && !integ_held)`, the second pass.

### C functions changed or added in this pass (`src/save.c`; no Tcl proc changed)

- changed `read_dataset()`: a count that lies is a count that cannot be read (`No. Variables:`,
  `No. Points:`, `No. of Data Rows :`); the step over a binary block refuses a product it
  cannot hold; one line on entry clears the two statics below; comments.
- changed `read_raw_data_block()`: a binary block that ends before its count keeps its whole
  points (the count is cut to what the file holds, and a short `fread()` ends the block); the
  buffers of an ASCII block are bounded by the bytes left; `want`, `cut`, `whole`, `left`.
- changed `raw_read()`: the one sentence, after a read that answered.
- added `raw_bytes_left()` (the bytes of the file behind the read position, by `fstat()`, no
  seek; -1 where it cannot be asked, as on Windows) and the two file statics `raw_short_want`,
  `raw_short_have`.
- NOT changed: `extra_rawfile()`, `read_rawfile_by_type()`, `skip_raw_ascii_points()`,
  `read_raw_ascii_point()`, `raw_read_from_attr()`, `free_rawfile()`.

### By ruling

- **R1 (built: papers and a display row; no C).** A saved result of a noise-alone run, opened
  through Results > `Select…`, draws its two spectra on a logarithmic X at the plot button and
  at Ctrl-R since part 1 (`ase::saved_viewtype`, older, notes it `noise`). Corrected: the two
  sentences of this receipt, issue 2146's first Limit and a paragraph of its own, the three
  lines of issue 2024. Rows T2146-R (display): the saved result is listed `noise`; select, the
  plot button: the legend is the two rows, `logx` 1, no `holds one point` line; a real Ctrl-R
  the same; the Value cells read the totals as before the save. `## Join` names it for part 3,
  and the result saved before for part 2.
- **R2 (built).** One check where the three counts are read: a count of variables below 1 (or
  beyond `INT_MAX / 4`, the four columns of a complex variable), a negative count of points:
  refused as a line with no number is, for a plot that is taken and for one that is stepped
  over (the totals held back for `noise` and, by issue 1657, for `op`). The step over a binary
  block refuses a product beyond `INT_MAX` values (what its own arithmetic held) and never
  seeks backwards. `No. Points: 0` measured on the code before: the totals with a count of 0
  answered a table of no points, the spectra's 0 stood behind the totals; neither harmed:
  both are read now (a spectrum of no points; the totals stepped over), none refused. A count
  that is only too LARGE: bounded where it is used (below); what is left is in the Limits and
  on R3's card. Measured on the reader's 40 lying files and 18 cut files, each in an xschem of
  its own (`p2/lie.sh`, `p2/lie_after.txt`): **58 of 58 alive**, none died, none hung (the
  reader's table of my first cut: 10 deaths, 2 hangs; of the code before: 8 deaths).
- **R3 (delegated, built: `say`).** In `read_raw_data_block()`: where a binary block ends
  before its count the whole points are kept, none is made up, the data set's count is the
  count kept, and `raw_read()` says once per read, in the Command window and on stderr:
  `cut_bin_nsd_midpt.raw ends before the count in its header: 30 of 61 points of its noise
  data were read (the points that are not in the file are left out)`. Every analysis: the
  transient of `sim/cut/user_mix_cut.raw` reads 114 whole points where it read 118 with four
  made up. A block with no whole point is a data set of no points. The words `its last point
  short` are gone from the comment over the arm, issue 2146 and the suite.
  **F4 is NOT built** (an unreadable count clears every loaded result, another file's too): the
  C is four sites, but the rule is pinned as built by issue 1657 in rows (band M: four `M-wipe`
  rows, the `cleared` rows of `M-loaded`; my rows H1 and H1b) and in three comment blocks
  (`read_dataset()` twice, band M's header): not small in them. A defect card with the
  reader's measurement is under `## Cards`. The counts that lie are refused the same way.
- **What did not move.** My 95 files again (`p2/rd_after.txt` against `rd_before.txt` and
  against the first cut's `rd_after.txt`, by `cmp.py`): against the first cut ONE read differs,
  the transient of the cut copy named above; every other read, `noise` included, is the same
  by checksum; against the code before, the same 21 and 37 noise reads as in the first cut and
  that one. The reader's reads again (`Tv/p1.tcl` with `Tv/jobs_main.txt`, written to
  `p2/main_after.txt`, compared by `Tv/cmp1.py`): the 660 reads of 60 whole files that name
  another type or none: 660 the same as before; `noise`: the same 34; against my first cut the
  only reads that differ are of the binary files cut inside a block (five asked `noise`, one
  asked `op` and with no type, one `KEEP`). Time and memory of a whole read: `fstat()` once per
  block that is taken; no allocation added.
- **R4, R5:** cards, nothing built. **R6:** issue 2146 names the Calculator's evaluator and
  `ase::optexport_datasets` (F5), the lying count and the count that is only too large (F6.3),
  Waves > `Noise` and a graph of `Sim type:` `noise` (F6.6); the figure `0.0468749962747097`
  is out of the suite's header (F6.4; the lesson file keeps it); fixture `TOTQ` spells the
  totals as the simulator writes them under `.options sqrnoise` (F6.7). The paragraph of
  `src/ase.tcl` waits for part 2 (F6.5). **R7:** `tests/headless/data/noise_stock_ngspice_2146.raw`
  (stock ngspice 45.2, the generic RC deck `sim/ase_order.cir`, 2377 bytes) and rows T2146-S:
  `frequency inoise_spectrum onoise_spectrum`, 61 points, the totals with their `v(...)`.
  The fork's file has the same names and order (first cut's table): one fixture. **R8:** cards.

### Rows of the pass, and how each was seen red

New rows in `tests/headless/test_raw_noise_read_2146.tcl` (now 159 checks without a display, 164
with one): groups K (5 rows), L (41), S (2), R (5, display); a child helper
`tests/headless/raw_lie_child.tcl` (one lying file per xschem, started by the suite under
`timeout` and a 4 GB ceiling, so a death or a hang is the row's named outcome `DIED(rc)` or
`TIMEOUT`); a fixture `tests/headless/data/noise_stock_ngspice_2146.raw`. The suite now sources
`ase_rows_lib.tcl` and `wave_sentences_lib.tcl` (the session and the viewer of group R).

| run of the suite | verdict | red rows of this pass, by group |
|---|---|---|
| the code before the round (`XSCHEM=/home/analog/g11o/src/xschem`), `--nogui` | 96 FAILED (63 passed) | K 5, L 40, S 1 (and the first cut's 50) |
| the same, display | 98 FAILED (66 passed) | the same and R 2: `1 noise {} 0 1` (an empty strip, a linear X, one `holds one point` line) where the rows want `1 noise {on inz} 1 0`, at the plot button and at Ctrl-R |
| MY OWN FIRST CUT (`save_pass0.c` built into the copy for this one run, then the pass's source put back and built again: `same-source=yes`), `--nogui` | 25 FAILED (134 passed) | K 5 (the full count with the fill, and no sentence); L 20: 11 `DIED(1)`, 2 `TIMEOUT` (the totals' `No. Points: -5` and `No. Variables: -5`, binary: the seek backwards), 7 answered where they must refuse (a table of `-5` points among them) |
| the repaired build | PASS 159 / 164 / 164 | none |

On the code before, L's 40 rows are red for two reasons that the row's text tells apart: the
lie itself (8 `DIED`) and the good file read after it, which answers the totals there. The
logs: `suitelogs/r3before_nogui_…`, `r3before_display_…`, `r3firstcut_nogui_…`. Band M needed
no new cell: `test_raw_ascii_point_bounds` is PASS 511 on the three arms, unchanged.

### What I ran in this pass

One at a time behind the guard (`p2/chain.sh`, `p2/final.sh`, `suites.sh`; verdicts in
`suites_p3_*.txt`, `p2/suites_p4.txt`, `p2/suites_last.txt`, `p2/suites_reader7.txt`; the first
pass's verdict files are kept in `first_pass_verdicts/`). Load 4 to 9; no rerun was needed.

- Build with warnings shown, three times (`build2.log`, `p2/build3.log`, `p2/build4.log`): the
  one older warning of `align_sch_pins_with_sym()`, none from this pass.
- `test_raw_noise_read_2146`: PASS 159 `--nogui`, PASS 164 display, PASS 164 `--logdir`.
  One `skip:` line, on `--nogui`: `T2146-R needs a display`; it runs on the other two arms.
- `test_raw_ascii_point_bounds`: PASS 511 on the three arms.
- The family of the brief, 13 suites on both arms: all PASS, every count as in the first pass.
- Fences: `test_issue_stamp` 102 / 102, `test_home_isolation` 123 / 123 (its row G2 takes the
  suite's own start of a child xschem), `test_startup_quiz` 574 / 659,
  `test_no_untitled_litter` 21 / 21, `test_registered_banner_1626` 10,
  `test_ase_saved_results_1705` 79 / 92: all PASS; again as the last step after the last edit
  of a row (`p2/suites_last.txt`).
- The suites of my grep (the first pass's list of 26, each on its arms): all PASS, every count
  as in the first pass; `test_rdw_seam_1245` red in row G3b as at the base (the driver gave it
  to look L). The seven suites the reader's own grep added, `--nogui`:
  `test_ase_simcaps_0948` 211, `test_ase_sp_1452` 73, `test_ase_dialogs` 38,
  `test_ase_effective_1442` 102, `test_ase_options_1437` 75, `test_ase_optsheet_1441` 72,
  `test_ase_predeck_1439` 78: all PASS.
- The checksums again and the 58 damaged files: under `### By ruling`, above. They were made on
  the build of 22:03; the source built last differs from it in comments only.
- No simulation was run in this pass.

Two slips of mine: (1) one direct start of the suite on the code before (to read why it gave
no result) ran for about 20 s beside the chain's fence suites: two process trees of mine at
once. (2) The first run of the new rows on the code before stopped at a row of group S that
could not take a wrong read (`round` of an empty string): the suite ended with no banner; the
row is repaired and the run made again.

### Files of the pass (`git status --short` now)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2024-waveform-viewer-a-noise-result-takes-a-logarithmic-x.md
 M doc/claude/specs/ase_l.md
 M src/save.c
 M tests/headless/test_raw_ascii_point_bounds.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2146-a-read-of-a-results-file-that-asks-for-noise-is-given-the-spectra-where-the-totals-stand-first.md
?? doc/claude/left_1915_batch/receipts/R11-T-fix.md
?? tests/headless/data/noise_stock_ngspice_2146.raw
?? tests/headless/raw_lie_child.tcl
?? tests/headless/test_raw_noise_read_2146.tcl
```

### Not done in this pass, and why

- F4's cure (above: not small in the rows and comments that pin the older rule).
- A count that is only too large in a file that goes on behind the block (no bound tells it
  from a true count without refusing a cut file): issue 2146's Limits and R3's card.
- The rows of group L are not in band M's own suite but in this item's suite, beside the files
  they are made from (the same fixture table); band M's suite is unchanged in this pass.
- Not driven on a display: the sentence of a cut file at a run's plot and at Ctrl-R in the
  user's form (the viewer has its own word for a file cut short at a reload, issue 2064:
  whether both are said there was not looked at); Windows.

## Repair pass 2 (rulings `/home/analog/gbs15/R11/rulings11_T1b.md` on the closing read `/home/analog/gbs15/driver/verify11_T1c.md`)

9 December 2026, 23:00 to 23:28 (`date`); the guard waited 540 s in all (the load of other
sessions stood at 12 to 14.5; `suitelogs/guard_s*.txt`, `p3/lie_after.txt`), inside those times. Probes and logs of the pass:
`/home/analog/gbs15/R11/T/p3/`. This section is the last state; `## Repair pass 1` stays as the
record of what was built then.

### What was taken back, and why (P1)

Ruling R3 of repair pass 1 (`say`: a binary block that ends before its count keeps its whole
points and says one sentence) answered issue 0299, a question the user kept for themselves in
words (issue 0807: "decide the 23, leave 0861 and 0299 for me"). The driver took the ruling
back as its own error. So:

- **Kept first**: `/home/analog/gbs15/R11/T/kept_say_0299.patch` (`git diff -- src/save.c` of the
  copy as pass 1 left it), `kept_say_0299_save.c` (that source whole), `kept_say_0299_suite.tcl`
  (the suite of pass 1), `kept_say_0299_on_pass2.patch` (`say` alone on top of this pass's
  source; `patch --dry-run -p0` on the copy: every hunk applies) and the note
  `kept_say_0299.md`.
- **Taken out of `src/save.c`**: `read_raw_data_block()` and `raw_read()` are the base's text
  again, byte for byte (compared function by function against `git show HEAD:src/save.c`):
  the fill, the warning `binary block is not of correct size`, no sentence. `raw_bytes_left()`,
  `raw_short_want`, `raw_short_have` and the room taken from the file's size are gone: no
  damaged file of R2 needs them (the 58 damaged files below, without them: all alive).
- So a binary file cut inside a block reads exactly as on the code before the round, for
  every analysis, and an ASE-L noise file cut inside its spectra reads as in my first cut (the
  header's count, the missing points made up): issue 0299's behaviour, until the user rules.

### What stays, and what P2 changed (`read_dataset()` only)

- The noise rule of the first cut, untouched.
- R2: a count that lies is refused, no seek backwards. As P2 rules it:
  - a NEGATIVE count of variables or of points, and a count of variables beyond `INT_MAX / 4`:
    refused where the count is read, as a line with no number is (those four older
    `extra_rawfile(3, …)` sites; the count of sites is the base's four again);
  - `No. Variables: 0` or `No. Points: 0` in a plot that is only stepped over: stepped over, as
    on the code before; `No. Variables: 0` in the plot that is TAKEN: refused, and the tables
    that were loaded stay (before: refused at its block when the plot was as empty as its
    count, a dead process when variable lines stood behind it);
  - a product of the two counts beyond `INT_MAX` values: refused at the step over a binary
    block AND before a block that is taken (the taken half is new in this pass: it is what
    keeps `No. Points: 2000000000` in the spectra's own header from sizing the buffers, now
    that the room from the file's size is gone); both refusals give back what the read took
    and leave the tables that were loaded (a new label `read_dataset_refused`; the fifth
    `extra_rawfile(3, …)` site of pass 1 is gone).
- NOT changed in this pass or any: `extra_rawfile()`, `read_rawfile_by_type()`,
  `skip_raw_ascii_points()`, `read_raw_ascii_point()`, `raw_read_from_attr()`, `free_rawfile()`;
  and, after this pass, `read_raw_data_block()` and `raw_read()`.

### The proof by checksum, After against BEFORE (`/home/analog/g11o`)

Every list again on this pass's build; the comparisons and their outputs are in `p3/`.

| list | how | the same as BEFORE | differ, and why |
|---|---|---|---|
| the closing reader's files (`Tv/c1/q.tcl` over `Tv/c1/fx/MANIFEST`; `p3/q_after.txt` against `Tv/c1/logs/main_before.txt` by `p3/cmpq.py`: the answer, the points of every data set, the checksum of every value) | 100 rows: 65 cut files, 30 whole, 5 others | **92**: 59 of the 65 cut files (every cut transient, AC, op, dc, noise, stepped and ASCII file), 28 whole, the 5 others; the 9 sequences of reads 9 of 9 | **7 by the item's own rule**, a read asking `noise` of a totals-first file: `w_totfirst.raw` (whole) and the six cut copies `c_totfirst_p0`, `_mid`, `_last`, `_m1`, `_none` (61 points, the missing ones made up, as a cut spectrum that stands first reads) and `c_totfirst_hdr` (refused: the cut is in the spectra's header). **1 not compared**: `big_step.raw` is no longer in the reader's folder |
| the first reader's reads (`Tv/p1.tcl`, `Tv/jobs_main.txt`; `p3/main_after.txt` against `Tv/logs/main_before.txt` by `Tv/cmp1.py`) | 60 whole files x 11 askings, 21 cut or foreign files x 3 | **660 of 660** that name another type or none; the cut and foreign files asked with no type and as `op`: 42 of 42 | `noise` of the 34 totals-first whole files (the rule); `noise` of 12 cut files, every one a totals-first file cut inside or behind its spectra: 6 read 61 points, 6 refused (ASCII, or the spectra's header cut), where the totals answered; 4 `KEEP` rows, whose good file is a totals-first one. **Against my first cut: 0 differences** |
| my 95 files (`rd.tcl`; `p3/rd_after.txt` against `rd_before.txt` by `cmp.py`) | 41 real files x 8 askings and through `raw_read`, 54 band M files x 6 | every read but `noise`; the cut transient `sim/cut/user_mix_cut.raw` is the same again (118 points) | `noise` of the 21 totals-first real files and band M's 37 cells (the rule; each cell is what the code before gave with the totals taken out: 0 exceptions). **Against my first cut: 0 differences** |

R2's refusals are in no file of those three lists (none holds a count that lies). They are
measured apart, each file in an xschem of its own:
- the first reader's 40 lying and 18 cut files (`p3/lie_after.txt`): **58 of 58 alive**, none
  hung, the good file read after each whole. Against the code before (the reader's table): the
  files that died or hung there are refused; `No. Points: 0` and `No. Variables: 0` in the
  totals' header (stepped over) answer the spectra; a count that is too large and fits
  (400000) reads as on the code before for the plot it reads (a table of 400000 points).
- the closing reader's seven lying files, through its own `q.tcl` (`p3/so.sh`, `p3/so/`): all 7
  alive. `so_nvars0.raw`, `so_nvars0_data.raw` (0 variables, stepped over): **the same as
  BEFORE**, the transient whole and both tables loaded. `so_big.raw` (a count the step cannot
  hold): **the same as BEFORE**, refused and the loaded table kept. `so_nvarsneg.raw`,
  `so_nptsneg.raw` (a negative count stepped over; before: never returned): refused.
  `tk_nptsneg.raw` (before: a table of -5 points): refused. `tk_nvars0.raw` (0 variables in
  the plot asked for; before: no answer): refused, the loaded table kept.

### Papers (P4)

Issue 2146: the cut file is named as issue 0299's and as not built (its paragraph, two Limits,
Open 2); the Limits on the counts say what is so (a negative count hung or died before; only 0
was harmless; 0 is stepped over where the plot is stepped over). The comment over the arm in
`src/save.c` says the cut block is read as it always was. The suite's header and group K say
the same. `git status --short` shows that `doc/claude/issues/0299-*.md`,
`doc/claude/issues/0807-*.md`, `doc/claude/specs/op_annotation.md`,
`tests/headless/test_zero_point_raw_0836.tcl` and `tests/headless/test_zero_point_pos_at_0852.tcl`
are not touched; what they say of a cut binary file (the warning, the made-up point) is true
again, the reader of a block being the base's.

### Rows (P5), and how each was seen red

`tests/headless/test_raw_noise_read_2146.tcl`: 163 checks without a display, 168 with one.
- **Group K** no longer holds the cure `say`: its 5 rows hold the behaviour as it stands, named
  `issue-0299-unruled`: a spectrum cut in its last point (alone, and behind the totals) reads
  at the header's count of 5 with its 4 whole points' values and nothing said; a block with no
  whole point reads at the header's count too; a transient cut in its second point reads two
  points; a whole file says nothing. The values of the made-up points are not pinned. On the
  code before 4 of the 5 are green (they ARE its behaviour); the one behind the totals is red
  there by the item's own rule.
- **Row H5** as in the first cut (its comment names issue 0299).
- **Group L**: the 40 children; the classes changed by P2: `No. Variables: 0` in the totals
  (stepped over) answers the spectra; `No. Points: 2000000000` in the spectra's binary block is
  refused (the product), where pass 1 had it read as a block cut short. New, in the suite's own
  process: an operating point with `No. Variables: 0` or `No. Points: 0` standing before the
  transient asked for, with a table loaded first, both forms (4 rows: the transient whole, two
  tables); a refusal at the step over a binary block (`No. Points: 2000000000` in that
  operating point): refused, the loaded table stays and stays current (1 row).
- Seen red: on the code before, `--nogui` **93 FAILED (70 passed)**, display **95 FAILED (73
  passed)** (`suitelogs/s1before_…`): by group A 17, B 2, D 8, E 2, G 4, H 13, K 1, L 41, S 1,
  V 4, and R 2 on the display. The 4 stepped-over rows of P2 are GREEN there, as they must be
  (they hold the answer the code before gave); the row of the refusal at the step is red there
  because the code before did not refuse that file (its seek failed and the transient behind
  was read). On the build of repair pass 1 the stepped-over rows are red by the closing
  reader's own measurement (its F3: refused, and the registry emptied); that build was not
  made again in this pass.
- Band M: no cell changed; PASS 511.

### What I ran in this pass

One at a time behind the guard (`p3/chain.sh`, `p3/so.sh`, `suites.sh`; the verdict files of
pass 1 are kept in `pass1_verdicts/`). Load 12 to 14.5.

- Build with warnings shown (`p3_build1.log`): the one older warning of
  `align_sch_pins_with_sym()`. The binary is of 23:03, newer than `src/save.c`; no source was
  edited after it.
- `test_raw_noise_read_2146`: PASS 163 `--nogui`, PASS 168 display, PASS 168 `--logdir`. One
  `skip:` line, on `--nogui`: `T2146-R needs a display`; it runs on the other two arms.
- `test_raw_ascii_point_bounds`: PASS 511 on the three arms.
- The family of the brief, 13 suites on both arms: all PASS, every count as in pass 1.
- Fences: `test_issue_stamp` 102 / 102, `test_home_isolation` 123 / 123, `test_startup_quiz`
  574 / 659, `test_no_untitled_litter` 21 / 21, `test_registered_banner_1626` 10: all PASS;
  `check_lists.tcl` as before; `tclsh tests/headless/issue_stamp.tcl` after the last edit of a
  paper: `ISSUE-STAMP: ok (0 problems)`.
- The suites of my grep, each on its arms, the first reader's seven and two of the closing
  reader's (`test_wave_sigbrowser_i1315` 192, `test_wave_sigbrowser_i14` 109, display): all
  PASS, every count as in pass 1; `test_zero_point_raw_0836` 74 and
  `test_zero_point_pos_at_0852` 41 among them. `test_rdw_seam_1245`: red in row G3b as at the
  base.
- No simulation was run in this pass. Not run: the build of repair pass 1 for the new rows (the
  closing reader measured it); the display arm of the family's other suites beyond the lists
  above; the full regression (the driver's).

## Cards

(As repair pass 2 leaves them, by the driver's rulings `rulings11_T1b.md`, P3.)

### ISSUE 0299 `open`, NOT built: what a binary results file that ends before its count reads as

(The driver, before the commit: the cure `say` alone, on the source as repair pass 2 leaves it, is kept IN THE TREE as
`doc/claude/left_1915_batch/receipts/R11-T-kept-say-0299.patch` (`patch -p0` from the tree's root; tried with `--dry-run`),
so that it outlives the round's scratch folder. Nothing of it is built.)
**This is the question the user kept for themselves**: issue 0807 quotes them, 29 August 2026:
"decide the 23, leave 0861 and 0299 for me". Issue 0299 is open, two cures were built and taken
back before this round, and a third was built in this round under a delegation that does not
reach it, and taken out again in repair pass 2. Nothing is built.
Today (the base and this copy alike, by checksum: 59 of the closing reader's 65 cut files read
the same on both, the other 6 are totals-first files read by this item's rule): a binary block that ends before the count of its header is read at that count; a point that is
not whole in the file is stored with what the buffer held (all zeros when no point was read,
else the values of the last point read), with a warning on stderr for each (`binary block is
not of correct size`) and nothing a designer sees from the reader; the Waveform Viewer has its
own line at a reload (issue 2064: `ends early: its file holds fewer points than its header
counts`). An ASCII block that is short refuses the read. Since this item an ASE-L noise file
cut inside its spectra reads that way too, where its totals answered: 61 points whose tail is
flat for a cut at point 30.
The answers:
- `refuse`: a short binary block refuses the read, as the ASCII arm does.
- `split` (the question on file in issue 0299): refuse where nothing can be kept, keep the
  points read otherwise.
- `say`: keep the whole points, make none up, one sentence. BUILT and measured in this round,
  then taken out; kept as `/home/analog/gbs15/R11/T/kept_say_0299.patch` (note
  `kept_say_0299.md`; `kept_say_0299_on_pass2.patch` applies on this copy). The closing reader
  on it: every whole file as before, 58 of 60 cut files keep exactly their whole points; but
  the sentence came once per READ (twice at Select and plot), at Ctrl-R beside the viewer's own
  line of issue 2064, and named a file tail that every result of a cell shares.
- `totals` (noise only): where the spectra are cut or cannot be read, fall back on the totals,
  the answer before this item; a second rule in the arm.
The driver's recommendation: `say`, with the sentence left to the viewer's own line. The user's
to answer.

### R4 `delegated`: several noise runs in a file whose curves stand first (decided by the driver for the night; nothing built)
Chosen, `as-built`: the first run's spectra, as before; hand-made files only, nothing changes
for them. The other option: every run a data set, as a totals-first file gives; one condition in
the arm (`taken && !integ_held` to `0`).

### R5 `confirm`: two noise runs, totals first, are two data sets
As built. The reader measured 2 data sets of 61 and 21 points on a deck of two sweeps (82 points
in all; a caller that names no data set reads the first), against the first run's 61 with the
narrower cut. ASE-L's own form cannot tick two noise rows (Analyses > `Choose…` holds one row
for each type), so such a file is a state written by hand or a deck.

### `defect` (made by the item on damaged files; recommendation `leave`): an unreadable count in the spectra's header clears every loaded result
A good file loaded as noise, then `xschem raw read <file whose spectra's No. Points holds no
number> noise`: before, answered 1 (the totals) and both tables stayed; now answered 0 and the
registry is empty. It is the reader's older rule for any header it cannot read
(`extra_rawfile(3, …)` inside `read_dataset()`: FOUR sites, as at the base; the fifth that
repair pass 1 added is gone), now met where the totals answered; a negative count is refused
the same way. The cure (the failed read gives back what it took) replaces a rule issue 1657
pinned in rows and comments.

### `defect` (older; recommendation `leave`; it belongs with issue 0299's question): an ASCII file cut inside its last number reads a wrong value and says nothing
The closing reader's `Tv/c1/fx/ca_tran_m3.raw` (a whole ASCII transient less its last three
bytes): 1000 points on both binaries, the last `v(c)` 1.100005 where the file's value is
1100.005; `ca_ac_m3.raw` the same way (-2.8714 for -28.7147). The ASCII point reader takes a
number whose text ends at the end of the file. One check in `read_raw_ascii_point()`.

### `defect` (older; recommendation `leave`): a refused read beside a loaded table leaves about 253,000 bytes allocated
The closing reader's `alloc3.tcl`: a good table, a read refused at a header line with no
number, then clear: 44 pointers and 254,099 bytes left at exit on both binaries, against 42 and
883 for reads alone: one `Raw` and its table for each refused read. A count that lies ends on
that road where it is refused as an unreadable line is.

### `defect` (older; recommendation `leave`): a stepped file cut inside the header of its last step is refused whole
The closing reader's `Tv/c1/fx/c_step300_hdr.raw` (299 whole data sets, the 300th header cut
inside `No. Variables:`): refused on both binaries, and a table that was loaded is cleared with
it (the family of the unreadable count above). Cut one word earlier it keeps its whole data sets.

### `defect` (older; recommendation `leave`): a file by hand whose plots have two unknown names
Read with no type named, the second plot is taken too and the table is typed by the last name:
`type` points into the arm's own array `name`, which the next `Plotname:` line overwrites.
The first reader's `Tv/fx/hand_foo_bar.raw`: `type=bar ds=2 pts=2` on both binaries.

### `defect` (older; recommendation `leave`): the ASCII reader of results files is right to 7 figures
`my_atof()` in `read_raw_ascii_point()`; the first reader measured 2e-07 against the
simulator's own print on ASCII files and 5e-16 on binary ones. ASE-L writes binary.

(The first reader's F9 is in `## Join` for part 2. `test_rdw_seam_1245` goes to look L of this
round by the driver's ruling.)

## Gaps I know of

- Two noise rows in one ASE-L run were measured on my small deck in ASE-L's order with both
  simulators, not through ASE-L's own form (whether the window lets two noise rows be ticked was
  not tried).
- The per-device contributor table (`ptssum`), a campaign, `Re-run Point` and a saved result of
  a noise run were not measured: their files are read by the same function, but what they hold
  was not looked at.
- **The viewer's own bar does not ask for `noise`**: `wviewer::rawbar_load` reads the typed file
  through `results::select <path> {}`, with no type named, so a totals-first file typed there
  still gives the totals and `holds one point` (read in the code; not driven on a display). The
  card names the plot button, Ctrl-R and Results > `Select…`; the bar is for part 3 to look at.
- A trace that names a noise result of its own (`wviewer::trace_dbs`, which reads with
  `xschem raw read <file> noise`) was not driven on a display.

## Findings

### F1 LOW (older, beside the item): the ASCII reader of results files stores single precision
`my_atof()` in `read_raw_ascii_point()`: `0.046875` in an ASCII block reads back as
`0.0468749962747097`, where the binary form of the same file reads back exactly. Seen with
`tests/headless/test_raw_noise_read_2146.tcl` when its fixture held that number
(`suitelogs/after_nogui_test_raw_noise_read_2146.log`). Not cured: not on this item's road.

### F2 LOW (older, beside the item): row G3b of `test_rdw_seam_1245` is red, and the suite is in no list
`tests/headless/test_rdw_seam_1245.tcl` is registered in neither `hcases` nor `dcases`. Its row
G3b counts `strcmp(xctx->raw->sim_type, "op")` in the code of `src/save.c` and wants 1, 1 and 2;
it reads 2, 1 and 3 (`suitelogs/p3_nogui_test_rdw_seam_1245.log`). The suite's own counter
(`rs_code`) gives the same 2, 1, 3 on the text of the base `ce551a8a6` (`rsc.tcl`,
`save_head.c`): the red is older than this round and not made here (my hunks hold no such
comparison). Not cured: a fence nothing gates, about `update_op()`.

### F3 LOW (older, on the reader's road): `read_dataset()` keeps a pointer to an array of an inner block
The arm for a plot of any other name declares `char name[PATH_MAX]` inside its own block and
sets `type = name` and `sim_type = name`; both are read after that block has ended (the later
`strcmp(type, …)` of every following `Plotname:` line, the `my_strdup` at the plot's block).
It holds in practice (band M's rows over a plot named `op` and my rows H3 over a plot named
`noise` pass on both binaries), and it is not this item's: not changed. The cure is the array
declared at the top of the function.

## What the driver must decide

After repair pass 2:
- The card of issue 0299 goes to the user (not built; the cure `say` is kept as a patch).
- The unreadable count that clears every loaded result: a defect card (`leave`), or its cure as
  a pass of its own: four sites in `read_dataset()`, and the rows and comments of issue 1657
  that pin the clearing turned.
- Part 2 starts from this copy: the binary is built from the source as it stands
  (`p2/build4.log`).
