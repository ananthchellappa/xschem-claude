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

---

## Part 2

Issue 2147: the plot of a finished run. Built in this copy on top of part 1 (`9df6424da`) and the
two commits the driver picked into it (item P `79889182f`, part 1 of item G `8fb040f4f`). Clock:
started 04:19 on 10 December 2026 (`date`), the last suite run ended 05:31 and this receipt was closed at 05:33 (`date`); the limit was 130 minutes, the guard's waits (7 minutes) not counted. Probes and logs of this part:
`/home/analog/gbs15/R11/T/p2b/`.

### Procs changed or added in this part (full names)

`src/ase_window.tcl`
- ADDED `ase::ui::noplace_line` (PURE: the sentence of a run whose analyses have no waveform for
  the viewer) and `ase::ui::nospectrum_line` (PURE: the sentence where the viewer would show the
  session's own noise analysis and no ticked row is a vector of the spectra).
- CHANGED `ase::ui::auto_plot`: two branches of their own right after the block `if {!$run} { …
  set pf [ase::ui::plot_picked $key] }` (each asks one of the two procs, says the sentence and
  returns), and one more word at the end of its call of `ase::ui::plot_unknown_words`.
- CHANGED `ase::ui::plot_unknown_words`: one more optional last parameter `own`, one `if` before
  its noise branch and one branch inside it.
- CHANGED `ase::ui::plot_outputs`: one test before its sentence `could not plot from …: nothing
  was read` (not said where `ase::ui::nospectrum_line` has just spoken).
- CHANGED `ase::ui::reload_source` (what Ctrl-R in the viewer is told to read): one block before
  its `if {$rf eq {}} { return {} }`: where nothing is noted by Results > `Select…`, the
  analysis is the session's own noise and `ase::ui::nospectrum_line` speaks, it answers nothing,
  as it does for an operating point.

`src/ase.tcl`
- CHANGED the registry (`ase::backend::ngspice::analysis_types`): the `noise` entry declares
  `viewrank 22`; the paragraph over it is rewritten, one sentence about the entries without a
  rank is brought up to date. `ase::plot_sim_type`, `ase::plot_sim_type_reason` and
  `ase::saved_viewtype` are NOT changed; their answers for a bench with noise ticked are.

`src/calculator.tcl`
- ADDED `calc::nz_name` (is this name one the simulator gives a noise vector).
- CHANGED `calc::uq_say` (a noise vector is not offered the four spellings) and `calc::aq_msg`
  (one arm, `nzvec`).

`src/startup_quiz_bank.tcl`: one question, `ase-noise-run-plots-spectra`, topic `ASE-L analyses`
(four questions before it, the cap is six), after item G's `run-key-keyboard-stays`.

No C in this part: the binary is part 1's.

### What is built

**The fail-safe half (first).** Measured first: what a read that names no analysis gives for the
results file of each analysis without a place, both simulators (`p2b/sim/`, `p2b/rdx_after.txt`):

| ticked alone | first plot of the file | points | what the run's plot did before |
|---|---|---|---|
| `tf` | `Transfer Function`, real | 1 | `holds one point`, strip emptied, `unknown token` per row |
| `pz` | `Pole-Zero Analysis`, complex | 1 | the same |
| `sens`, DC | `Sensitivity Analysis`, real | 1 | the same |
| `sens`, AC | `Sensitivity Analysis`, complex | 5 (a sweep) | the rows that name its vectors are drawn |
| `disto` | `DISTORTION - 3rd harmonic`, complex | 5 (a sweep) | the same: drawn |

So the cure is narrower than "every analysis without a place" (COMMON.md points 18 and 24): the
sentence is said, and the viewer left, only where the ticked analyses have no place AND the first
plot of the results file holds one point; a distortion analysis and an AC sensitivity go on as
before (row `T2147-F3`). `ase::ui::auto_plot` asks `ase::ui::noplace_line` before
`ase::ui::plot_targets`: nothing is read, no strip is emptied, no row is refused. The sentence
names the ticked analyses as the Analyses pane does, the results file by its name, and the
Outputs pane where the registry gives the analysis values a row reads.

**Then the plot.** `noise` declares `viewrank 22`. Everything else was already in the product for
a noise result brought in by hand (issues 2024, 2067, 1986): the logarithmic X, the lines of a
phase row and of a row written for another analysis. What this part adds on that road:
- a net's row and a bare name over THE RUN'S OWN noise result are told what brings them a curve
  (the last parameter `own` of `ase::ui::plot_unknown_words`); a bare name with its Save unticked
  was told there that it is a script's value, to be replaced by the row's formula;
- a formula over a noise vector is told what is so (`calc::uq_say`);
- **a second fail-safe that the first measurement of the built plot asked for**: with noise in
  the order, a bench whose rows are nets and that has noise beside the operating point (for the
  totals) had every row refused and ASE-L's strip emptied, where the run had said `op results
  have no sweep` and left the viewer alone. `ase::ui::nospectrum_line`: where the viewer would
  show the session's own noise analysis and no ticked row is a vector of the spectra, the viewer
  is left as it is and one sentence says so. At the run and at the plot button; and
  `ase::ui::plot_outputs` does not go on to say `could not plot from …: nothing was read`.
  Ctrl-R on such a bench is answered as it was before the part (`ase::ui::reload_source` answers
  nothing, the viewer reloads what it holds): without that, the rank alone had Ctrl-R bring the
  noise result in over ASE-L's nets, which a press that said `could not reload …; the viewer
  shows what it showed` had never done.

The sentences, as the product prints them, are in the issue file.

### Join (part 2; for the driver, for part 3 and for the join with P and G)

**Every place I changed in a proc that item P or item G built or changed:**
- `ase::ui::auto_plot` (P's five hunks and G's `plotfront` lines are untouched; none is inside
  mine): (1) two `if` blocks right after `set pf [ase::ui::plot_picked $key]` and the `}` that
  closes `if {!$run} {`, ABOVE the comment `# R208c/R208d:` and the call of
  `ase::ui::plot_targets`, so above every hunk of P's (the nearest is P's hunk 1, in the branch
  for no row to draw) and above G's `set plotfront 1`: `set sv2147 {}`, `if {!$run} { catch {set
  sv2147 [ase::result_view $key]} }`, `if {$sim_t eq {} && $pf eq {} && $sv2147 eq {}} { …
  [ase::ui::noplace_line $st [ase::last_rawfile $key]] … return }` and `if {$sim_t eq {noise} &&
  $pf eq {}} { … [ase::ui::nospectrum_line $st $sim_t] … return }`. Both return before `wviewer::open`, before
  P's `was2140` and before anything is noted: a plot that returns there has changed nothing.
  (2) the call of `ase::ui::plot_unknown_words` near the end: its last line reads
  `[dict get $look2023 iq] $sim_t \` and one line follows,
  `[expr {$sim_t eq [ase::plot_sim_type $st] ? $sim_t : {}}]]`.
- `ase::ui::plot_outputs` (P's receipt: "not changed"; G changes nothing in it): four lines
  before `if {$otype ni {op {}}} {` in its last `elseif`, and that test gains `&& $ns2147 eq {}`.
- `ase::ui::reload_source` (older, issue 1780; neither P's nor G's, but Ctrl-R is part 3's door
  and its sentences are P's): one block, named in the list at the top of this part.
- Nothing in `wviewer::undrawn_say`, `ase::ui::reload_undrawn`, `wviewer::attach_raw`,
  `wviewer::reload`, `wviewer::open`, `ase::ui::auto_plot_idle`, `ase::ui::kbd_back`, nor in any
  proc of G's second part (`ase::ui::raise_window_entry`, `ase::ui::route_design`,
  `ase::ui::run_for_current`, `ase::ui::run_for_window`, `ase::ui::run_key_logged`,
  `ase::ui::do_run`, `notify_window_active`).

**Other shared files:**
- `tests/run_regression.tcl`: one line in each list, `"headless/test_noise_run_plots_2147"`,
  after `"headless/test_run_keyboard_stays_2121"` and before `"headless/test_no_untitled_litter"`.
- `src/startup_quiz_bank.tcl`: one entry after G's `run-key-keyboard-stays`. Its proof quotes
  `set np2147 [ase::ui::noplace_line $st [ase::last_rawfile $key]]` (a line of mine alone in
  `ase::ui::auto_plot`) and `tick AC or a transient beside noise and run to plot the row` (mine
  alone in `ase::ui::plot_unknown_words`).
- `tests/headless/test_ase_row_other_kind_cause_2067.tcl` (the tenth round's suite): row `P2067-1
  the plot hands the line the analysis it reads` pinned `[dict get $look2023 iq] $sim_t]`; the
  pin now reads `[dict get $look2023 iq] $sim_t ` (a blank where the bracket was), with the
  reason over it. The quiz question that proves on the same call (`… iq] $sim_t`, no bracket)
  holds as it is.
- `tests/headless/test_ase_core.tcl`: row `AG14` is turned from `noise` to `pss` (a type the
  adapter still cannot emit, which is the row's claim), with the reason; row `AG14n` is new (the
  order). Row D7k, which the look named, drives `pss` and needed nothing.
- `src/calculator.tcl`: `calc::aq_msg` has one more arm; row AT9 of `test_calc_analysis_tokens`
  walks every arm with the arguments `vf` and `tran` and wants at most 80 characters: the new arm
  gives 73.

**For part 3 (issue 2148), measured or read here:**
- The plot button and Ctrl-R ask `ase::plot_sim_type` as the run does (`ase::ui::auto_plot`,
  `ase::ui::reload_source`), so on a noise bench they read the last run as noise SINCE THIS PART:
  the plot button draws the two spectra (rows `T2147-N2 the plot button draws the same …`, and
  step P of the rehearsal). Part 3 adds the rows and the question of those doors; it does not
  build them twice.
- A result saved before, noted `op` (row group `T2147-S`): see the card below.
- A spectrum row beside AC keeps issue 2067's line, whose cure is Results > `Select…` of a noise
  result: whether the last run offers one there is part 3's door.
- `ase::saved_viewtype` now answers `noise` for a result saved from noise beside the operating
  point or a DC sweep (it asks `ase::plot_sim_type` first).
- Ctrl-R on a bench with a transfer function alone: `ase::ui::reload_source` answers nothing
  for a session whose analyses have no place, so the viewer's reload falls back on what it
  holds; the fail-safe sentence is at the run and at the plot button only (step E3 of the
  rehearsal says what Ctrl-R did).

### Cards (part 2)

#### CONFIRM 1: where noise stands against a DC sweep and S-parameters
Built: above a DC sweep, below S-parameters (`viewrank 22`, between `dc` 20 and `sp` 25). The
card's words are "with noise ticked and neither AC nor a transient": a DC sweep beside noise now
shows noise (it showed the sweep). S-parameters are read by the viewer as an AC analysis, so I
left them above. The alternative for the DC sweep: a rank between `op` and `dc` (the look's
trial put noise "above the operating point" only): the sweep is then shown as before. One number
in the registry and one row (`AG14n`, `T2147-N1`).

#### CONFIRM 2: the fail-safe sentence is said only where the results file has one point to give
Measured: a distortion analysis and an AC sensitivity ticked alone are plotted today (the table
above). The look's wording ("tf, pz, sens, disto always") would have stopped them. Built: the
sentence where the first plot of the results file holds one point. The alternative: the sentence
for every analysis without a place, which takes the plot of those two away.

#### CONFIRM 3: the plot button says the same sentence
The card names the plot of a finished run. The plot button runs the same proc and emptied the
strip the same way; the branch serves both. The alternative: the run only, with the plot button
left to empty the strip.

#### OPEN 4: a bench whose rows are nets, with noise beside the operating point: the viewer is left as it is
Not in the card. Before this part such a run said `op results have no sweep` and left the viewer
alone. With noise in the order, and nothing more built, every row is refused with its line and
ASE-L's strip is emptied of the earlier run's curves (the product's rule of a plot whose every
row is refused). I built the fail-safe reading, because the other one makes a run that worked
quietly empty a strip: where no ticked row is a vector of the spectra, the viewer is left and
one sentence says so (`ase::ui::nospectrum_line`; rows `T2147-N4`). The alternative: the rule of
every other analysis (a line for each row, the strip emptied). Taking it out is the second `if`
block of `ase::ui::auto_plot`, the proc, four lines of `ase::ui::plot_outputs` and group N4.

#### OPEN 5: a result saved before this issue from noise beside the operating point (noted `op`)
Rows `T2147-S` (display). The note in `result.meta` is not written again and the total reads as
before. Selected in Results > `Select…`, the plot button NOW DRAWS that result's two spectra;
before this part it said `op results have no sweep` (seen on the code before: the row is red
there for that reason). Why: a noted `op` has never named the analysis to read
(`ase::ui::auto_plot`: `$nt_ ni {{} op <NULL>}`), the session's own choice does, and that is
noise now. Nothing is lost and no figure is wrong (the spectra are that result's own). The
alternative: a new rule that a noted `op` of a saved result is the analysis to read, so that such
a result goes on saying the op sentence. Not built: it changes what a noted `op` means for every
saved result.

#### OPEN (the card's three, none built): noise beside AC; a logarithmic Y; a strip for each spectrum in single plot mode
The card asked for a note and there was none. With AC ticked the run shows AC; the strips are
linear in Y; in single plot mode the two spectra share one strip.

#### `defect` (older rule, met on this road; LOW; not built): in multi plot mode a refused net's row leaves an empty strip
The strips of a plot are made before the viewer is asked, one for each row in multi plot mode,
and a row the viewer then refuses leaves its strip empty (every analysis; older than the
round). On a noise bench every net's row is refused by the viewer: on `test_ac`, two spectra and
two nets ticked gave four strips, two empty (rehearsal, step M; the look took its two empty
strips for an effect of how it switched the mode). The cure would refuse a net's row over a
noise result before the strips are made, from the result's own list of vectors (a noise result
holds the saved device currents too): not built, it is in `ase::ui::auto_plot`'s rows, P's
ground. Limits of issue 2147, Open 7.

#### `defect` (older; for part 3 or a card): a spectrum row beside AC is told a cure that part 3 must check
`onoise_spectrum` ticked with AC and noise both ticked: `… the row needs a noise result in view
(select a noise result in Results > Select… and press ~)` (issue 2067). Whether Results >
`Select…` offers a noise entry for the last run is part 3's door. What works today: untick AC
and press the plot button.

### What changed that nobody asked for (the code before this part against now)

Every difference a designer can notice that the card's chosen text does not name:
1. A DC sweep beside noise: the run shows noise, it showed the sweep (CONFIRM 1).
2. Noise beside the operating point with no spectrum row ticked: the sentence of
   `ase::ui::nospectrum_line`, where the run said `ase: op results have no sweep — nothing to
   auto-plot`; the viewer is left in both (OPEN 4).
3. The plot button on a bench with a transfer function alone says the fail-safe sentence, where
   it emptied the strip (CONFIRM 3).
4. Ctrl-R, the plot button, a Direct Plot, the restore of a viewer and the sentence of Results >
   `Select…` about which gestures reach a result all ask `ase::plot_sim_type`: on a bench with
   noise ticked (and nothing above it) they now read `noise`. The plot button is measured here
   (rows, rehearsal), and Ctrl-R on the bench with the spectra ticked (rehearsal, step R); on a
   bench with no spectrum row ticked Ctrl-R is answered as before (row `T2147-N4 Ctrl-R …`).
   The others are part 3's doors and are named for it in `### Join`.
5. A result saved from noise beside the operating point or a DC sweep is noted `noise` from now
   on (`ase::saved_viewtype`); one saved before keeps its note `op`, and the plot button draws
   its spectra (OPEN 5).
6. The Calculator's own doors (Eval, Plot, a measurement over a buffer) say the new sentence for
   a noise vector too: `calc::uq_say` is theirs as well.
7. A bare name with its Save unticked over the run's own noise result is told to tick AC or a
   transient, where it was told to write the row's formula.
Not changed: the Values (the totals are read with no analysis named, `ase::raw_scalars` and
`calc::eval_texts … {}`); `ase::optexport_datasets`; what a read that names no analysis returns.

### Rows, and how each was seen red

`tests/headless/test_noise_run_plots_2147.tcl` (new; both lists). RED was seen twice, each on both
arms, with this copy's suite: on **the code before this part** (this copy's binary with the Tcl
files of `HEAD` as its share directory, `p2b/src_head`: the commits of part 1, P and G) and on
**the code before the round** (`/home/analog/g11o`'s binary and Tcl). The two give the same rows
(`p2b/red_head3.txt`, `p2b/red_before3.txt`, logs `p2b/logs/head3_*`, `before3_*`, the suite as
it stands at the end; the rows compared name by name, `p2b/logs/rows_*`):
22 of the 35 rows of the arm without a display and 27 of the 41 rows of the display arm are red
on each; on this copy all pass (35, 41, and 41 with the action log on).

| group | what it holds | red on both before-codes because |
|---|---|---|
| `T2147-F1` | `ase::ui::noplace_line`: the sentence for tf, for tf and pz, for pz; nothing for a sweep, for an analysis with a place, for none ticked, for no file | the proc is not there |
| `T2147-F2` | a transient plotted, then a run with tf alone: the two curves stay, the sentence once, no `holds one point`, no `unknown token`, no `cannot auto-plot`; the plot button the same; back on the transient the run plots as before | with a display the strip is emptied and the advice is said; without one the sentences alone are red (the model that stands in for the viewer takes every row: `TEST_LESSONS.md`, section 1) |
| `T2147-F3` | distortion alone: not stopped | NOT red before (the neighbour that must still go through) |
| `T2147-N1` | the order, and the four analyses that keep no place | noise answered nothing |
| `T2147-N2` | noise alone: both spectra on one strip, logarithmic X; the lines of the phase row and of the transient row; the total's Value; (display) the viewer shows noise, 61 points; (display) the net's row is told to tick AC or a transient; multi plot mode: a strip each; the plot button | the totals were read: `{op 1}`, an empty strip, `holds one point` |
| `T2147-N4` | `ase::ui::nospectrum_line`; a bench whose rows are nets with noise beside op: the viewer left, the sentence once, no row refused, the total's Value; the plot button, which does not go on to say `could not plot`; what Ctrl-R is told to read on that bench (nothing, as before) and with a spectrum ticked (the run's file, as noise) | the proc is not there; the run said the op sentence; Ctrl-R was told nothing in both cases |
| `T2147-N3` | noise beside op with the spectra ticked: drawn; AC beside noise: AC | the op sentence (first row); the AC row is NOT red before |
| `T2147-C1`, `C2` | the two sentences, pure and on the bench (the Value cell, the plot's line) | the old sentences |
| `T2147-S` (display) | a result saved before, noted `op`: listed as `op`, Select takes it, the plot button draws its spectra, its total reads as before, `result.meta` is byte for byte what it was | on the before-codes the plot says `op results have no sweep` (the card OPEN 5 is this row) |

The row for a result saved before makes its fixture with the product's own Save and then writes
`viewtype op` into `result.meta`, which is what the code before wrote for such a run (seen: on
the before-codes the suite's own replacement finds nothing to replace, the note is `op` already).
`test_ase_core`: `AG14n` red before (noise answered nothing); `AG14` green before and after.

### The bench in the user's form (part 2)

The user's start line on a scratch copy of the workarea inside a throwaway HOME (a copy of the
user's settings), 1366x768 under openbox, the simulator the copy of the user's build
(`/home/analog/gbs15/R9/simbin/ngspice`, `set num_threads=2`), one run at a time. Probe
`p2b/reh/t2.tcl` (part 1's libraries, read only), log `p2b/reh/logs/t2_after.txt`, pictures
`p2b/reh/shots/t2_after_*.png`, the run folders `p2b/reh/out/t2_after_*`. Tools > `Launch
ASE-L`, Session > `Load State`, `ngspice_state1` (op, AC, a transient; rows `out`, `minus`,
`ph(out)` ticked Plot); the noise analysis through Analyses > `Choose…` as the look made it; the
rows for the totals and the spectra added through the session's state (Outputs > Add was not
driven). Every run: Simulation > `Netlist and Run`, `Status: Ready` on green after about 2 s.

| step | ticked | what the run's plot did |
|---|---|---|
| A0, D0 | op, AC, transient (D0: and noise) | the transient, as before: `out minus`, X `0 .. 1e-07`; `ph(out)` refused with its line; D0: totals `4.54m`, `42.77u` |
| B0 | op, noise; no spectrum row | the viewer is left (`out minus`, X `0 .. 1e-07`); the one sentence of `ase::ui::nospectrum_line`; totals `4.54m`, `42.77u` |
| B | op, noise; `onoise_spectrum`, `inoise_spectrum` ticked, `onoise_total*2` ticked | ONE strip `{onoise_spectrum inoise_spectrum}`, X `0 .. 6` logarithmic, Y `3.5e-08 .. 0.0012` (the look's figures; picture `t2_after_B.png`); one line each for `phout`, `twice`, `out`, `minus` |
| C | noise alone | the same strip; the same four lines |
| M | noise alone, multi plot mode | `inoise_spectrum` Y `3.5e-08 .. 1.1e-05`, `onoise_spectrum` Y `3.5e-06 .. 0.0012`, both logarithmic X; two empty strips, one for each net's row the viewer refused (card) |
| P | the plot button | the same strip and the same lines as the run |
| R | Ctrl-R in the viewer, then `u`, then `U` | the two spectra again; `u` goes back to the sheet of step M (four strips), `U` comes back; Results > `Select…` lists `test_ac_ase.raw (noise)` |
| D | AC, noise | AC, as before: `out minus` and `ph(out)`, X `0 .. 12`; the two spectrum rows refused with issue 2067's line |
| E | a transfer function alone | the viewer is left (the AC strips of D); the one sentence of `ase::ui::noplace_line` with `test_ac_ase.raw`; row `transfer_function` reads `0`, which is what the file holds (0.0; output impedance 17296) |
| E2 | the plot button | the same sentence, the viewer left |
| E3 | Ctrl-R in the viewer | `viewer: could not reload test_ac_ase.raw: nothing was read as its ac analysis; the viewer shows what it showed`; the strips stay |

The cures named by the sentences, followed: "tick AC … beside noise and run" is step D (the nets
are drawn); "tick the AC analysis and run to plot the AC rows" is step D (`ph(out)` is drawn);
"a row of it alone does" is the rows `ontot` (`4.54m`) and `onoise` (drawn); "a row of the
Outputs pane that names one of them reads it as its Value" is the row `tfg` of step E. Not
followed by hand: "tick the transient analysis and run" (the transient row of the suite).
No autosave file and no change in the tree after the run (`start.sh`'s last line).

### States beside the item that I tried (part 2)

- No display (the `--nogui` arm of every suite below; no `winfo`, `wm`, `focus` or `raise` in a
  line of mine); the action log on (`--logdir`).
- Single and multi plot mode; the plot button; Ctrl-R, `u` and `U` in the viewer (rehearsal).
- Noise beside the operating point, beside AC, beside every analysis of the state; a DC sweep
  beside noise (the order only, rows `AG14n`, `T2147-N1`); a distortion analysis alone.
- A result saved before, noted `op` (rows `T2147-S`).
- NOT tried: a second ASE-L session window on the bench (my sentences go to the Command window
  alone; no line over a status bar is put up or taken down), a campaign, `Re-run Point`, a block
  one level down, a read-only sheet, a run directory that cannot be written, the destinations
  Append, New SubWin and New Win, 1920x1080 (no form or box is added or changed).

### Time and memory (part 2)

No new read of a results file on the plot's road but one: `ase::cap_raw_plots` (it steps over
the numbers, it does not load them) in `ase::ui::noplace_line`, and only where no analysis with
a place is ticked. `ase::ui::nospectrum_line` walks the output rows once. The runs of the bench
took 1.8 to 2.4 s from the entry to `Status: Ready` (the first, with the transient, 2.4 s; the
noise runs 1.8 to 2.1 s); part 1's log of the same bench has 1.8 to 2.0 s for its noise runs.
Not measured on a large design: nothing of the plot's own work changed.

### The search of COMMON.md point 76

`/usr/bin/grep -rln` under `doc/claude/issues` for `viewrank`, `no-viewer-mapping`, `noise
spectr`, `onoise_spectrum`, `nothing to auto-plot`, `has no sweep`: issues 1242, 1410, 1426,
1427, 1428, 1432, 1452, 1724, 2023, 2024, 2067, 2073, 2146. Among the issues that hold `THE
RULING IS STILL THE USER'S` or `for me`: 0836, 0807, 0860, 0636 (the operating-point annotation
and its gate, not this subject) and 2146 (issue 0299's card). `tests/headless/owed.sh show` and the `rule` entries
read (read only): `1657` and `issue_1657_cure_not_taken` (what a read that names NO analysis
stores for a file of noise totals: not touched, no read that names no analysis is changed, and
the fail-safe makes one fewer of them); `2024` (the logarithmic X: the ninth round's sentences);
`1430`, `1432` (labels and sentences of the analyses' forms); `0299` (a results file cut in its
data: nothing built). None covers which analysis a run plots, the question the user answered
with `plot`; the three notes the card asked for (noise beside AC, a logarithmic Y, a strip each)
are not built.

### What I ran in this part, with the verdict lines

Every start behind `ok_to_run.sh`, niced, one process tree at a time, each suite under the
launcher's timeout (`p2b/suites.sh`; logs `p2b/logs/<tag>_<arm>_<suite>.log`). The guard waited
420 s, four waits (`p2b/logs/guard_*.txt`), in all (load at or over 14).

- **The new suite**, on this copy: `--nogui` 35 checks, the display 41, `--logdir` 41, all pass
  (`p2b/fin1.txt`). Its `skip:` lines without a display: `T2147-N2 (display)` and `T2147-S`; both
  run, and pass, on the display arm and with the action log on.
- **Red first**, the suite as it stands at the end: `p2b/red_head3.txt` (the code before this
  part) and `p2b/red_before3.txt` (the code before the round): `RESULT: 22 FAILED (13 passed)`
  without a display and `RESULT: 27 FAILED (14 passed)` with one, on each, the same rows on
  both. Two earlier red runs of the suite while it grew (17 of 28 and 22 of 34; then 21 of 34
  and 26 of 40) are `p2b/red_head*.txt`, `p2b/red_before*.txt`.
- **A probe of the Calculator's sentence** (`p2b/ymax.tcl`, `p2b/ymax_out.txt`, no display):
  `ymax(onoise_spectrum)`, `onoise_total*2`, `onoise_spectrum*2` and `value(onoise_spectrum, 1k)`
  asked with no analysis named each answer `Cannot evaluate: no formula reads a noise vector
  (<name>); a row of it alone does`; the same measurement asked with noise named: finding F7.
- **The small simulations** (`p2b/sim/run.sh`, `tf`, `pz`, `sens` AC and DC, `disto`; the user's
  build and stock ngspice 45.2): the same first plot and point count on both (the table above).
- **The bench in the user's form**: one run of `p2b/reh/t2.tcl` on this copy (the table above).
- **The last pass** on the code as it stands (`p2b/fin2.txt`, `p2b/fin1.txt`):
  **every run passes.** First the suites found by grep, each on the arms it is registered on:
  45 runs of 30 suites (`p2b/fin2.txt`). Its first ten runs (`test_ase_core`,
  `test_ase_optier_0963`, `test_ase_outputs_eval`, `test_ase_persist` on two arms,
  `test_ase_plot`, `test_ase_plot_difference_1727` on two, `test_ase_plot_outputs` on two) ended
  before my last edit of `src/ase_window.tcl` (the block of `ase::ui::reload_source`), so they
  were run again on the code as it stands (`p2b/fin3.txt`): the same check counts, all pass.
  Then the family, the fences and the suites of P and G on the three arms: 73 runs of 27 suites
  (`p2b/fin1.txt`, `FIN-END 05:23:03`), all after that edit. Nothing was changed in `src/` or
  `tests/` after 05:05:50 (`ls -l`); the papers alone were.

  | suite | `--nogui` | display | `--logdir` |
  |---|---|---|---|
  | `test_noise_run_plots_2147` (new) | 35 | 41 | 41 |
  | `test_wave_noise_log_x_2024` | 11 | 26 | 26 |
  | `test_wave_one_point_said_2065` | 3 | 8 | 8 |
  | `test_ase_row_other_kind_cause_2067` | 8 | 15 | 15 |
  | `test_ase_plot_row_cure_2023` | 12 | 32 | 32 |
  | `test_wave_other_doors_no_curve_2064` | 6 | 50 | 50 |
  | `test_unit_own_strip_2071` | 31 | 43 | 43 |
  | `test_phase_own_strip_2022` | 24 | 45 | 45 |
  | `test_ase_saved_results_1705` | 79 | 92 | 92 |
  | `test_wave_follow_at_reload_1987` | 5 | 36 | 36 |
  | `test_reload_row_with_no_curve_2021` | 19 | 63 | 63 |
  | `test_ase_trnoise_1466` | 91 | (not registered) | (not registered) |
  | `test_ase_trnoise_gui_1467` | 19 | 65 | 65 |
  | `test_wave_expr_reattach_1734` | 35 | 76 | 76 |
  | `test_issue_stamp`, `test_home_isolation`, `test_registered_banner_1626` | 102, 123, 10 | | |
  | `test_startup_quiz` | 581 | 666 | 666 |
  | `test_wave_grid` | 520 | 774 | 774 |
  | `test_no_untitled_litter` | 21 | 21 | 21 |
  | `test_ase_simchoice_1395` | 31 | 31 | 31 |
  | `test_plot_no_row_cells_2137` (P) | 8 | 22 | 22 |
  | `test_reload_selected_gone_2139` (P) | 14 | 38 | 38 |
  | `test_replace_plot_step_2140` (P) | 6 | 16 | 16 |
  | `test_tab_back_rows_rule_2138` (P) | 2 | 20 | 20 |
  | `test_run_keyboard_stays_2121` (G) | 3 | 30 | 30 |
  | `test_raw_noise_read_2146` (part 1) | 163 | 168 | 168 |

  The 30 suites found by grep (`p2b/fin2.txt`, `--nogui` then the display where registered):
  `test_ase_core` 697; `test_ase_optier_0963` 111; `test_ase_outputs_eval` 73; `test_ase_persist`
  64, 172; `test_ase_plot` (display) 161; `test_ase_plot_difference_1727` 53, 209;
  `test_ase_plot_outputs` 131, 295; `test_ase_replace_keeps_1765` 78, 274; `test_ase_sp_1452` 73;
  `test_phase_rows_plot_1986` 189, 189; `test_pin_marker_1724` 81, 151; `test_wave_ac_axes` 54,
  67; `test_wave_empty_strip_and_undo_1945` 29, 70; `test_wave_modes` 212, 489;
  `test_wave_overlay_latest_1780` 167, 801; `test_wave_reload_1766` 8, 43;
  `test_calc_analysis_tokens` 107, 112; `test_calc_eval_text` 109; `test_calc_pick` (display)
  177; `test_calc_event_verbs_1760` 55; `test_calc_strobe_1787` 102;
  `test_wave_undo_row_rule_2086` 4, 51; `test_raw_ascii_point_bounds` 511;
  `test_ase_effective_1442` 102; `test_ase_meas_1443` 117; `test_ase_number_readers_1941` 37, 59;
  `test_ase_optsheet_1441` 72, 105; `test_ase_preflight` 381; `test_ase_probe_deck_1724` 230;
  `test_ase_simcaps_0948` 211.

  The `skip:` lines of each run are counted in the result files (`skip-lines=`); the new
  suite's two are named above. No run timed out; no run was stopped by me.
- **Simulators.** No row of the new suite starts a simulator (the run is the row library's
  stand-in; its fixtures are files stock ngspice 45.2 wrote). The small decks ran on both
  simulators, the bench in the user's form on the copy of the user's build.
- After the last change of a paper (05:33): `tclsh tests/headless/issue_stamp.tcl` prints
  `ISSUE-STAMP: ok (0 problems)`; `/home/analog/gbs15/R11/check_lists.tcl` prints `hcases: 398
  entries, last=headless/test_no_untitled_litter, dups=0`, `dcases: 354 entries,
  last=headless/test_no_untitled_litter, dups=0`, `quiz: complete=1 questions=384 dups=`;
  `git status --short` has 15 lines; `HEAD` is `8fb040f4f`, as it was handed to me.

Suites found by grep for the procs I changed and the sentences I reworded (COMMON.md point 68),
beyond the brief's family: `test_ase_core` (rows `AG14`, `AG14n`), `test_ase_optier_0963`,
`test_ase_outputs_eval`, `test_ase_persist`, `test_ase_plot`, `test_ase_plot_difference_1727`,
`test_ase_plot_outputs`, `test_ase_replace_keeps_1765`, `test_ase_sp_1452`,
`test_phase_rows_plot_1986`, `test_pin_marker_1724`, `test_wave_ac_axes`,
`test_wave_empty_strip_and_undo_1945`, `test_wave_modes`, `test_wave_overlay_latest_1780`,
`test_wave_reload_1766`, `test_wave_undo_row_rule_2086` (they ask `ase::plot_sim_type` or hold a
sentence of the plot); `test_calc_analysis_tokens`, `test_calc_eval_text`, `test_calc_pick`,
`test_calc_event_verbs_1760`, `test_calc_strobe_1787` (`calc::uq_say`, `calc::aq_msg`); the
suites that tick a noise analysis (`test_ase_effective_1442`, `test_ase_meas_1443`,
`test_ase_number_readers_1941`, `test_ase_optsheet_1441`, `test_ase_preflight`,
`test_ase_probe_deck_1724`, `test_ase_simcaps_0948`); P's and G's suites
(`test_plot_no_row_cells_2137`, `test_reload_selected_gone_2139`,
`test_replace_plot_step_2140`, `test_tab_back_rows_rule_2138`, `test_run_keyboard_stays_2121`);
part 1's (`test_raw_noise_read_2146`, `test_raw_ascii_point_bounds`).

A first pass of the family and the fences ran while the part was still being built
(`p2b/run1.txt`): it showed two reds made by this part, both repaired before the last pass: the
text pin of `test_ase_row_other_kind_cause_2067` (turned, `### Join`) and row A9 of
`test_startup_quiz` (my question's explanation was 533 characters, the budget is 420; it is 382).

### Not run

The whole regression (the driver's). The bench on the code before the round in the user's form
for THIS part's steps (part 1's and the look's logs hold "today" for noise; the two fail-safes'
"today" was seen through the suite's red rows on both before-codes, not on the bench). Stock
ngspice through ASE-L's window. 1920x1080.

### Files of this part (`git status --short`: 15 lines)

```
 M doc/claude/TEST_LESSONS.md                      two lessons (a pin on the end of a call; "left as it is" needs the real viewer)
 M doc/claude/issues/2024-…-logarithmic-x.md       its fourth Limit and Open 6 brought to the last state
 M doc/claude/left_1915_batch/receipts/R11-T-fix.md  this section
 M doc/claude/specs/ase_l.md                       one paragraph: which analysis a finished run plots
 M src/ase.tcl
 M src/ase_window.tcl
 M src/calculator.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_core.tcl
 M tests/headless/test_ase_row_other_kind_cause_2067.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2147-a-noise-run-of-ase-l-plots-its-spectra-….md
?? tests/headless/data/disto_stock_ngspice_2147.raw   619 bytes, stock ngspice 45.2, a generic RC deck with a diode
?? tests/headless/data/tf_stock_ngspice_2147.raw      340 bytes, the same deck
?? tests/headless/test_noise_run_plots_2147.tcl
```
Nothing outside this copy and `/home/analog/gbs15/R11/T/p2b/` was written. No commit, no stash,
no schematic of the tree saved (the rehearsal works on a scratch copy of the workarea inside its
throwaway HOME, removed at its end). Issue numbers: 2147 used; 2148 is part 3's.

### Gaps I know of (part 2)

- The two fail-safes' "today" was seen through the suite on both before-codes, not on the bench
  in the user's form.
- No row drives the first sentence's exception at the plot button (a saved result in view on a
  bench with a transfer function alone): three lines of `ase::ui::auto_plot`, read, not driven.
- A second session window, a campaign, `Re-run Point`, the destinations other than Replace, a
  block one level down: not tried (the brief leaves the campaign and the limits to part 3).
- The per-device contributor table: its vectors are taken for vectors of the spectra by the name
  rule of `ase::ui::nospectrum_line` (`onoise.<device>`); what the simulator names them was read
  in the code's own comments (`ase::ui::plot_unknown_words`), not measured.
- Stock ngspice was run on the small decks and wrote the suite's fixtures; the bench in ASE-L's
  window was run with the user's build only.
- The session log: the suite passes with the action log on; a replay of a logged noise run in a
  fresh xschem (COMMON.md point 61) was not made. This part logs nothing new: the sentences go
  through `ase::echo`, the plot of a finished run is not a logged action, and the plot button's
  logged line is the one it had.

### Findings (part 2)

#### F4 LOW (older rule on this road): an empty strip for each refused net's row in multi plot mode
The card above. Rehearsal step M.

#### F5 LOW (older, beside the item): the Value cell of a phase row on a bench with no AC result
`ph(out)` on the noise bench reads `Cannot evaluate: unknown token 'ph(out)' (not an
operator/function, number or raw variable).` in its Value cell (rehearsal, steps B0 to M; the
plot's own line for the row is the fitting one). The Calculator's sentence for a phase column
the result lacks; not on the plot's road, not changed.

#### F6 LOW (older, beside the item): two sentences of the run's report on a noise-alone run
`ase: result -- the results file holds no single-point value for out, minus, onoise_spectrum,
inoise_spectrum, so those rows have no value: a multi-point vector is not a scalar, and a run
that computed nothing writes only the constants plot.` is said at every noise run for the
spectrum rows, which are waveforms and are drawn (rehearsal, steps B to M). Older than the
round; the run's report, not the plot. Named for part 3's papers.

#### F7 LOW (older, beside the item): a measurement of a noise spectrum asked with noise named
`calc::eval_text {ymax(onoise_spectrum)} <file> noise` answers `Cannot measure: that result has
no sweep for ymax to read an X on (sim_type noise).` (`p2b/ymax_out.txt`). The spectrum has a
sweep (61 points over the frequency); the sentence is the Calculator's declared limit for noise.
No row of ASE-L takes this road (a row is evaluated with no analysis named and is told this
part's sentence: the first six lines of `p2b/ymax_out.txt`); a script does. On the same road
of a script `onoise_spectrum*2` with noise named IS evaluated (`ok 1 kind wave … points 61`),
so this part's sentence `no formula reads a noise vector` is true of a row and of the
Calculator's own Eval, Plot and measurement (which refuse a name with no analysis token, and
noise has none), and not of a script that names noise; and `onoise_total` with noise named is
`unknown token` (the totals are the file's other plot). Not changed; a limit of issue 2147's
file. A card if formulas or measurements over noise spectra are wanted.

### What the driver must decide (part 2)

- OPEN 4 (the viewer left where no ticked row names a spectrum) and OPEN 5 (a result saved
  before, noted `op`, now draws its spectra): two things the card does not say; each is built
  the way that loses nothing, with the way out named.
- CONFIRM 1 (noise above a DC sweep), CONFIRM 2 (the sentence only where the file has one point
  to give), CONFIRM 3 (the plot button says it too).
- The empty strips of multi plot mode: a card, or a pass in `ase::ui::auto_plot`'s rows.
- F7 (a measurement over a noise spectrum asked by a script with noise named is told `no sweep`):
  a card if formulas or measurements over noise spectra are wanted; nothing built.
- Part 3 starts from this copy; `### Join` says what this part already gives its doors.

### Repair pass 1 (part 2)

WHERE THIS SECTION AND THE TEXT OF PART 2 ABOVE DIFFER, THIS SECTION HOLDS. Superseded above:
`ase::ui::nospectrum_line` (gone), the cards CONFIRM 1 and OPEN 4 and 5, points 1 and 2 of "What
changed that nobody asked for", the sentences quoted for the first fail-safe and for a formula
over a noise vector, the suite's counts.

Rulings `/home/analog/gbs15/R11/rulings11_T2.md` (R1 to R8) on the second reading
`/home/analog/gbs15/driver/verify11_T2.md`. Clock: started 06:40 on 10 December 2026 (`date`),
the last suite run ended 07:28 and this section was closed at 07:28 (`date`), the guard's waits (7 minutes) not counted; the limit was 75 minutes. In this copy on top of `8fb040f4f`, nothing committed. Probes
and logs: `/home/analog/gbs15/R11/T/p2b/` (`r1*.txt`, `red_pass0.txt`, `logs/r1_*`, `logs/pass0_*`,
`reh/t3.tcl`, `reh/logs/t3_after.txt`, `reh/shots/t3_after_*.png`). "The build before this pass"
below is this copy's binary with the Tcl files as they stood when the pass began
(`p2b/src_pass0`, a snapshot taken before the first edit) under this copy's suites.

#### Procs changed or added in this pass (full names)

`src/ase_window.tcl`
- ADDED `ase::ui::plot_shown` (THE ONE RULE, R1), `ase::ui::noise_absent_words` (PURE: the line
  of a noise name the result does not hold, F2), `ase::ui::plot_why` (the short form over the
  session's status bar, R3).
- REMOVED `ase::ui::nospectrum_line`: its sentence is the `stop` answer of `ase::ui::plot_shown`.
- CHANGED `ase::ui::noplace_line` (its sentence, R5), `ase::ui::auto_plot`,
  `ase::ui::plot_outputs`, `ase::ui::reload_source`, `ase::ui::plot_unknown_words` (the places
  are in `#### Join` below).

`src/calculator.tcl`: CHANGED `calc::uq_say` (R2, F8) and `calc::aq_msg` (the arm `nzvec` of
this part is gone: the sentences are made in `calc::uq_say`).
`src/startup_quiz_bank.tcl`: the explanation of this part's question, to the rule (392
characters). No C. `src/ase.tcl` is not touched by this pass (the registry's rank stays 22).

#### R1: THE RULE is built, not the floor

**One rule, asked of the results file, in one proc: `ase::ui::plot_shown {st sim_t raw}`.** It
answers `{type lines stop below}`. Where `sim_t` is the session's own noise analysis
(`ase::plot_sim_type` says noise): `type` is `noise` if a row ticked Plot names a vector that a
plot of MORE THAN ONE POINT in the file `raw` holds (`ase::cap_raw_plots`, which steps over the
numbers); else `type` is the highest analysis ticked BELOW noise, which is `ase::plot_sim_type`
asked of the same state without its noise analyses (so the answer is the one of before this
part: `dc`, `op` or nothing). `stop` is the second fail-safe's sentence, only where nothing is
below and a row is ticked. `lines` is one line for each ticked row that names a noise vector the
file does not hold, where no plot follows that gives the row a line of its own (not beside a DC
sweep). For any other `sim_t` the answer is `sim_t` itself.

Who asks it:
- `ase::ui::auto_plot` (the run's plot and the plot button): where it would read the session's
  own noise analysis and no file is picked by path.
- `ase::ui::plot_outputs` (the plot button's own sentences `could not plot …` and `no row is
  ticked`): the type it reasons with.
- `ase::ui::reload_source` (what Ctrl-R is told to read), with the file it is about to answer,
  also for a result that Results > `Select…` noted (F3).

- `ase::ui::plot_targets` (the rows of a plot and their refusals) is HANDED the answer by those
  two, through a new last parameter `own`; asked by anyone else it answers as before.

`ase::plot_sim_type`'s other callers, one by one, are AS THEY WERE (none follows the rule):
`ase::ui::dp_finish` (Direct Plot), `ase::ui::rsel_kept_how` (the sentence of Results >
`Select…` about which gestures reach a result), `ase::ui::viewer_restore` (a viewer restored at
Load State), `ase::ui::reload_refuse` and
`ase::ui::reload_nocurve_why` (P's; they compare the session's own choice with the analysis a
reload read), `ase::saved_viewtype` (what a save notes: a result saved from a DC sweep beside
noise is noted `noise`; its plot button and Ctrl-R ask the rule) and `ase::ui::noplace_line`.
Those are part 3's doors or P's ground; each is in part 3's list.
[UNTRUE as the closing reader measured: the plot button and Ctrl-R of a selected result read
its note, so such a result drew nothing; and a Direct Plot beside a DC sweep drew nothing.
Repaired and said again in `### Repair pass 2 (part 2)`, M1 and M2.]

The stop rule ("more than about 40 lines of Tcl, or a suite of P's, G's or the noise family red
because of it"): `ase::ui::plot_shown` is 31 lines of code; with its three callers the rule adds
about 50 lines and takes 29 away (`ase::ui::nospectrum_line` and the three places that asked
it). No suite of P's, G's or the noise family is red because of it (below). It is at the edge
of "about 40"; I built it because every suite stayed green, and the floor stays one number in
the registry if the driver prefers it (CONFIRM 1 below names it).

The four states, each with rows that read the strips and the lines at the user's next action
(the undo steps too in the DC state, against the steps of the sweep's own run; in the other
three the row compares the whole strip list with the one of before the press), and each RED on
the build before this pass:

| state (the reader's row) | before the round | the build before this pass | now | rows |
|---|---|---|---|---|
| F1 a DC sweep and noise, the bench's net rows (`DCN0`, `DCN0p`, `ODN0`) | the sweep drawn | nothing drawn, the second fail-safe's sentence | the sweep drawn at the run and at the plot button, the undo steps of a sweep's run, Ctrl-R told to read the file as `dc` | `T2147-D A DC SWEEP BESIDE NOISE …`, `T2147-D the plot button draws the sweep too …`, `T2147-D (display) the viewer shows the DC sweep, its 11 points` |
| F1 the same with a spectrum's row ticked (`DCN`) | the sweep | the spectrum, and the nets told `tick AC or a transient beside noise …` | the spectrum on a logarithmic X; a net's row told `… the DC sweep ticked beside noise draws the row when no row that names a noise spectrum is ticked Plot (untick the Plot of those rows and run), or untick this row's Plot`; followed, the sweep is back | `T2147-D (display) WITH A SPECTRUM'S ROW TICKED TOO …`, `T2147-D the way back followed …`, `T2147-C1 PURE (F1)` |
| F2 a ticked contributor the file does not hold, op and noise (`CT0`) | `op results have no sweep`, the viewer left | the strip emptied, `write the row's formula instead` | `op results have no sweep`, the viewer left, and ONE line for that row that names the contributor table; the plot button the same | `T2147-N4 (F2) A TICKED CONTRIBUTOR …`, `T2147-N4 (F2) the plot button the same`, `T2147-N4 PURE (F2)` |
| F3 a result saved before whose file holds the totals and no spectra (`b_tot`) | `op results have no sweep`, the viewer left | `holds one point`, the strip emptied, `write the row's formula` | `op results have no sweep`, the viewer left; Ctrl-R is told nothing to read | `T2147-S (F3) …` (display), `T2147-N4 Ctrl-R on that bench …`, `T2147-N1 THE ONE RULE …` |

And noise beside the operating point with the bench's net rows (the reader's `B0`, the first
build's OPEN 4): the operating point's old sentence and the viewer left, as before the round
(`T2147-N4 NOISE BESIDE THE OPERATING POINT …`); the second fail-safe's sentence stands only
where nothing is ticked below noise (`T2147-N4 NOISE ALONE AND NO SPECTRUM ROW …`).
`T2147-N1` now pins the registry's order AND the rule's eleven answers; `AG14n` of
`test_ase_core` pins the registry's order and says in its name where the rule is
(`ase::plot_sim_type` itself is unchanged, so its assertion did not move).

F2's line, as the product prints it (`ase::ui::noise_absent_words`; said by
`ase::ui::plot_shown` where the viewer is left or the operating point's sentence follows, and by
`ase::ui::plot_unknown_words` where the run's own noise result is shown):
- a device's share: `ase: not plotted: 'dev0' (onoise.m.xm1.msky130_fd_pr__nfet_01v8_lvt):
  '<name>' is not in this noise result: a device's share of the noise is written when
  'Per-device contributor table' is ticked (under Advanced, in the noise analysis of Analyses >
  Choose…): tick it and run, or untick the row's Plot`. The label is the registry's
  (`src/ase.tcl`, the field `contributors` of the noise entry, `advanced 1`). Proven by
  following it on the bench (rehearsal, steps CT0 and CT1): with the table off the row gets
  this line and the viewer is left; with the table on (set through the state, the form's box
  was not clicked) the next run draws the row, X `0 .. 6` logarithmic, Y `2.3e-06 .. 0.00085`
  (the reader's row `C2` drew the same contributor).
- another noise name: `'inoise' is not in this noise result, which holds no vector of that name
  (its spectra are onoise_spectrum and inoise_spectrum): check the name in the row, or untick
  its Plot`; a spectrum's own name over a file without spectra: `'onoise_spectrum' is not in
  this result, whose file holds no noise spectra: a run of the noise analysis writes them; or
  untick the row's Plot`; a total ticked Plot: `'onoise_total' names a total of the noise
  analysis, one number and no curve: a total reads as the Value of its row; untick its Plot`.
- NOT changed, and said so in the issue's Limits: over a noise result PICKED BY HAND (and a
  saved one) a noise name the result lacks keeps `… names no vector of the results … write the
  row's formula instead`. My first cut of this pass changed it there too and row `P2067-1 THE
  NEIGHBOURS KEEP THEIR SENTENCES` of `test_ase_row_other_kind_cause_2067` went red on all three
  arms; I took the change back to the run's own result instead of turning the neighbour's row.
  A card below.

#### R2 and F8: `calc::uq_say`, the forms word for word

By what the results file holds (`calc::raw_analyses`):
1. a TOTAL, on every bench: `Cannot evaluate: no formula reads a noise vector (onoise_total); a
   row of it alone reads it as its Value`
2. a SPECTRUM where the file holds neither a transient nor an AC analysis (the run shows noise
   once a row of the spectrum alone is ticked: noise alone, beside the operating point, beside a
   DC sweep): `Cannot evaluate: no formula reads a noise vector (onoise_spectrum); a row of it
   alone draws it`
3. a SPECTRUM where the file holds a transient, else an AC analysis (S-parameters are read as
   AC by `calc::analysis_of_plot`): `Cannot evaluate: no formula reads a noise vector
   (onoise_spectrum), and a row of it alone is not drawn while the run shows the AC analysis:
   it is drawn where noise is ticked with neither AC, a transient nor S-parameters beside it`
   (`the transient analysis` for a transient)
4. F8, a formula over a NET on a result that holds noise and no analysis a token names:
   `Cannot evaluate: out names no analysis, and this result holds noise alone: tick AC or a
   transient beside noise, run, and write vf(out) or vt(out)` (`if(v1) or it(v1)` for a
   current). Eight lines of code. Beside an operating point the spelling it holds is offered as
   before (`write vdc(out)`).
`Cannot plot:` and `Cannot measure:` take the place of `Cannot evaluate:` at the Calculator's
Plot and at a measurement. Rows `T2147-C1 PURE (R2)`, `T2147-C1 PURE (F8)`, `T2147-C1 PURE: a
formula over a noise result's own vector …`, `T2147-C2 THE VALUE CELL …`, `T2147-C2 (R2) …`.
Followed on the bench: rehearsal steps R6c (AC and noise: form 3 in the
Command window and in the cell of `onoise_spectrum*2`, and the row `onoise_spectrum` alone IS
refused there, with issue 2067's kept sentence), R6 (noise alone: form 2, and the row
`onoise_spectrum` alone is drawn; form 4 for `out*2`), R6d (a DC sweep beside noise, the
spectrum's row ticked: form 2, the row drawn; `out*2` is offered `write vs(out)`, which that
file holds), and form 1 in the cell of `onoise_total*2` on all three, beside `ontot` `4.54m`.
These are longer than the 80 characters row AT9 of `test_calc_analysis_tokens` holds the arms
of `calc::aq_msg` to; they are made in `calc::uq_say` and are no arms of it (the arm `nzvec`
is gone). Not seen in the Calculator's own status line: a Limits line.

#### R3: BUILT, through `ase::ui::status_why`

`ase::ui::plot_why {key {text {}}}` puts the short form over the session window's status bar
with `ase::ui::status_why` (the proc the reasons of a refused door use) and remembers its own
text. It is NOT put up over another reason that is up (so no line of item J's is replaced, and
`ase::ui::line_back`, `ase::ui::left_above_said`, `ase::ui::home_words_down` are not touched or
called); nothing comes to the front and the keyboard is not moved (no `raise`, `focus` or
`ase::ui::status_front`); it goes at the next status change (`ase::ui::set_status` takes every
such line down: the next run) and at the next plot (`ase::ui::auto_plot` calls
`ase::ui::plot_why $key` first, which takes down only a line that is still its own).
- first fail-safe: `ASE-L: nothing is plotted, the ticked analyses have no waveform for the
  viewer; see the Command window`
- second fail-safe: `ASE-L: nothing is plotted, no row ticked Plot names a noise spectrum of
  the result; see the Command window`
- NOT for the operating point's old sentence: it is said at another place of
  `ase::ui::auto_plot` and every bench with an operating point alone would gain the line; one
  more call if the driver wants it.
Rows (display): `T2147-F2 (R3) THE SHORT FORM IS ON THE SESSION WINDOW …`, `T2147-F2 (R3) …and
the line is gone after the next run that plots`, `T2147-N4 NOISE ALONE AND NO SPECTRUM ROW …`,
`T2147-N4 the plot button the same …`, `T2147-N4 the sentence followed …`. On the bench at 1366x768 in the user's form (rehearsal, steps N0, N0p, N1, TF, TFp; picture
`p2b/reh/shots/t3_after_N0.png`): after the run with noise alone and the bench's own rows the
line is over the ASE-L window's status bar and stays at the plot button; after the next run that
plots (N1) it is gone; the window in front is the Waveforms window before and after (`in front:
.x1` in each step: nothing was raised). SEEN IN THE PICTURE, and a limit of it: with the user's
window places the Waveforms window covers the left part of the ASE-L window, so the line's end
is what is in view (`…es a noise spectrum of the result; see the Command window`), like the
status bar under it; the Command window is not in view at all.

#### R4 (papers), R5, R6

- R4: three Limits lines in issue 2147 (F5 the strip on screen is the earlier run's; F7 two
  noise analyses drawn as two data sets, for part 3's list; F11 the run's report). F11 is NOT
  one condition: `missing_note` (`src/ase.tcl`) is written when the Values are read, before the
  plot is made, and has neither the ticked rows' plot outcome nor the rule to ask. F12: nothing.
- R5: `ase::ui::noplace_line` says `ase: nothing is plotted and the Waveform Viewer is left as
  it is: the tf analysis has no waveform for it; its numbers are in the results file
  test_ac_ase.raw of the run directory (plot 'Transfer Function')`: the file, its plots by the
  names the file gives them, nothing about rows. Measured with the user's build (rehearsal, step TF: the sentence
  as quoted, `transfer_function` reads `0`, `output_impedance_at_v(out)` reads `Cannot evaluate:
  the results file holds no analysis`); a DC sensitivity's sentence has no clause about rows
  either now; on stock ngspice the tf fixture of the suite is stock's own file. A DC sensitivity
  was not run again in this pass (the reader ran it: the first build's sentence had no clause
  there). pz cannot be run under the user's
  `option klu` (the reader's F12): its sentence was seen on the suite's fixture only. The older
  cell (`output_impedance_at_v(out)` reads `Cannot evaluate: the results file holds no
  analysis`) is a defect card below.
- R6: THE TWO KEPT SENTENCES ARE UNTOUCHED. Row `T2147-C1 PURE (R6)` compares each, word for
  word, in the states it was said in (a net's row over a noise result picked by hand; a noise
  vector's row over an AC result and over a DC sweep); the row is GREEN on the build before
  this pass and on the code before the round's Tcl would be too (the strings are the tenth
  round's), and the rows of `test_ase_row_other_kind_cause_2067` that pin them pass unturned.
  [WRONG about the code before the round: there the row is RED for the count of arguments,
  as the closing reader measured; see `### Repair pass 2 (part 2)`, M6.]
  The new wording is in two strings of its own in `ase::ui::plot_unknown_words`, reached only
  with the last parameter `own` (the run's own noise result). Issue 2067's file has one dated
  line that points at issue 2147's Open 8. Card CONFIRM 6 below.

#### Join (repair pass 1; every place changed in a proc of P or G)

- `ase::ui::auto_plot` (P's five hunks and G's `plotfront` lines untouched; all of mine stand
  above the comment `# R208c/R208d:` and the call of `ase::ui::plot_targets`, as before):
  (1) one new line `catch {ase::ui::plot_why $key}` right before `set sv2147 {}`; (2) in the
  first fail-safe's block one new line `catch {ase::ui::plot_why $key {…}}` before its
  `return`; (3) the second block is rewritten: `set below2147 {}`, then `if {$sim_t eq {noise}
  && $pf eq {}} { … [ase::ui::plot_shown $st $sim_t [ase::last_rawfile $key]] … }`, which sets
  `sim_t` to the rule's answer, says the rule's lines, and where the rule answers a `stop`
  says it, calls `ase::ui::plot_why` and returns before `wviewer::open`; (4) the last line of
  the call of `ase::ui::plot_unknown_words` reads `[expr {$sim_t eq [ase::plot_sim_type $st] ?
  [list $sim_t $below2147] : {}}]]` (it read `? $sim_t : {}`). The pin of row `P2067-1 the plot
  hands the line the analysis it reads` is the line above it and holds.
- `ase::ui::plot_outputs` (P: "not changed"): after `set sim_t [ase::plot_sim_type …]` three
  lines (`if {$pf eq {}} { catch {set sim_t [lindex [ase::ui::plot_shown …] 0]} }`); in its last
  `elseif` the four lines of this part's first build are one `catch {set otype [lindex
  [ase::ui::plot_shown … $otype …] 0]}` and the test is `if {$otype ni {op {}}} {` again, as P
  left it.
- `ase::ui::reload_source` (older; Ctrl-R is part 3's door and its sentences are P's): this
  part's block is `if {$sim_t eq {noise}} { catch {set sim_t [lindex [ase::ui::plot_shown … $sim_t
  $rf] 0]} ; if {$sim_t in {op {}}} { return {} } }`, also where Results > `Select…` noted a
  result.
- `ase::ui::plot_unknown_words` (the tenth round's; P's sentences pass through it): `own` is a
  list now (`{noise <the analysis below>}`); two lines read it; one new branch for a net's row
  with a DC sweep below; one new line for a noise name the run's own result lacks.
- `ase::ui::plot_targets` (older; P's rows pass through it): one more optional last parameter
  `own` (default `-`) and one line after `set sim_t [ase::plot_sim_type $st]`: `if {$own ne {-}}
  { set sim_t $own }`. `ase::ui::auto_plot` hands it the rule's answer (`$own2147`, `-` where
  the rule was not asked) and `ase::ui::plot_outputs` its own `sim_t` where no file is picked
  and no result is noted. With `-` it answers as before, for every other caller.
- NOT touched: `ase::ui::reload_refuse`, `ase::ui::reload_nocurve_why`,
  `wviewer::*`, `ase::ui::auto_plot_idle`, `ase::ui::kbd_back`, `ase::ui::status_why`,
  `ase::ui::set_status`, item J's three procs, any proc of G's second part.
- Rows of other items: NONE turned in this pass. `tests/headless/test_ase_core.tcl`: the NAME
  of row `AG14n` (this part's own row) and a comment over it; its assertion is as it was.
  `tests/headless/ase_rows_lib.tcl` (the tenth round's row library) is not changed: its
  stand-in viewer takes a strip's axis from `ase::plot_sim_type`, so group `T2147-D` reads the
  axis on the display arm only (`TEST_LESSONS.md`, one bullet).
- `src/startup_quiz_bank.tcl`: the `why` of `ase-noise-run-plots-spectra`; its proof is as it was.
- A new fixture: `tests/headless/data/dcnoise_stock_ngspice_2147.raw` (2865 bytes; stock ngspice
  45.2, the generic RC deck with a diode of this part: a DC sweep of 11 points and a noise
  analysis; `p2b/sim/dcnz.cir`).
- For part 3: Results > `Select…` (`ase::ui::rsel_kept_how`, `ase::saved_viewtype`), Direct Plot
  and the restore of a viewer still ask `ase::plot_sim_type` alone; the rule is one call for
  each (`ase::ui::plot_shown $st $sim_t $file`).

#### Cards (repair pass 1): changed and added

**S0, the start of every card** (as the user types it): in a terminal at the root of the tree,
`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch
--norecent`; in the xschem window Tools > `Launch ASE-L`; in the ASE-L window Session > `Load
State`, `ngspice_state1`, `OK`. S1, the noise analysis: in the ASE-L window Analyses >
`Choose…`, `noise`, `Output` `v(out)`, `Input source` `V4`, `Points per decade` `10`, `Start
frequency` `1`, `Stop frequency` `1e6`, tick `Enable`, `OK`. A run is Simulation > `Netlist and
Run` in the ASE-L window. In my rehearsal the noise form was typed as here; the other analyses
were ticked and the rows added THROUGH THE SESSION'S STATE (the forms of dc and tf and the
Outputs pane's `Add…` were not driven by hand): the steps below name the product's own labels,
read from the registry, and that is their gap.

**CONFIRM 1 (rewritten): a DC sweep beside noise.** S0, S1; Analyses > `Choose…`, `dc`, `Sweep
variable` `Component`, `Component name` `V3`, `Start` `0.85`, `Stop value` `0.95`, `Step size`
`0.01`, tick `Enable`, `OK`; untick `Enable` of `op`, `ac` and `tran` the same way; run.
- Built: with the bench's own rows the Waveforms window shows the sweep (`out minus` on one
  strip, X `0.85 .. 0.95`), as before this round. Add a row `onoise_spectrum` in the Outputs
  pane (right-click, `Add…`), tick its Plot, run: the spectrum on a logarithmic X (`0 .. 6`),
  and the Command window tells `out` and `minus` `… the DC sweep ticked beside noise draws the
  row when no row that names a noise spectrum is ticked Plot …`. Untick that row's Plot, run:
  the sweep again.
- The alternative (the floor, one number: the rank between `op` and `dc`): the sweep at every
  run, whatever is ticked; the spectrum row is then refused with issue 2067's sentence and is
  drawn only with the sweep unticked.
- S-parameters beside noise show S-parameters in both (the viewer reads them as an AC analysis).

**CONFIRM 2 (steps added): the first fail-safe speaks only where the file has one point to
give.** S0; Analyses > `Choose…`, `tf`, `Output` `v(out)`, `Input source` `V4`, tick `Enable`,
`OK`; untick `Enable` of `op`, `ac`, `tran`; run.
- Built: the Waveforms window keeps what it showed; the Command window says the one sentence
  (R5's words) and the ASE-L window shows its short form over the status bar. A distortion
  analysis or an AC sensitivity ticked alone is plotted as before (its file gives a sweep).
- The alternative: the sentence for every analysis without a place: a distortion analysis and
  an AC sensitivity alone then draw nothing.

**CONFIRM 3 (steps added): the plot button says it too.** After CONFIRM 2's run, press the
plot button of the ASE-L window (the mouse; `~` with the keyboard in the ASE-L window).
- Built: the same sentence, the same short form, the viewer as it was.
- The alternative: the plot button left as before the round: ASE-L's strip is emptied, `holds
  one point` and one `unknown token` line a row.

**OPEN 4 (rewritten; most of it falls away).** Beside the operating point and beside a DC sweep
the question is gone: the run does what it did before the round (R1). What is left: S0, S1,
untick `Enable` of `op`, `ac`, `tran` (noise ALONE), the bench's own rows; run.
- Built: the Waveforms window keeps what it showed; the Command window says `… the viewer would
  show the noise analysis, and no row ticked Plot names a noise spectrum that the result holds
  …`, the ASE-L window its short form.
- The alternative (the rule of every other analysis, and what the round's start did here):
  ASE-L's strip is emptied and each row gets a line.

**OPEN 5 (rewritten): a result saved before this issue, noted `op`.** With a build of before
the round: S0, S1, tick `op` and `noise` only, add the rows `onoise_spectrum` and
`inoise_spectrum` with Plot ticked, run, Results > `Save…` (name `b_opnz`). With this build:
S0, Results > `Select…`, `b_opnz`, `OK`; then the plot button; then Ctrl-R with the keyboard in
the Waveforms window. (Not driven by hand by me: the suite's rows `T2147-S` make the result
with the product's own save and write the note `op`; the reader's `s7o` did the steps.)
- Built, the file holds spectra: the plot button draws the two spectra and Ctrl-R says `viewer:
  reloaded b_opnz (noise)` and draws them (before the round: `op results have no sweep`; Ctrl-R
  `holds one point`). The file holds the totals and NO spectra (an older file, or one cut
  after the totals): the plot button says `op results have no sweep`, the viewer is left, and
  Ctrl-R reloads what the viewer holds: as before the round.
- The alternative: a noted `op` of a saved result names the analysis to read: such a result
  goes on saying `op results have no sweep` at the plot button whatever its file holds.

**CONFIRM 6 (new, R6): the line of a net's row over the run's own noise result.** S0, S1, untick
`op`, `ac`, `tran`, add a row `onoise_spectrum` with Plot ticked; run.
- Built: `out` and `minus` are told `'out' is not in a noise result, which holds noise spectra
  and no nets or currents: tick AC or a transient beside noise and run to plot the row (the run
  then shows that analysis), or untick its Plot` (followed: tick `ac`, run: `out minus` are
  drawn).
- The alternative, the sentence the user kept, there too: `… the row needs a result of another
  analysis in view (select a result of another analysis in Results > Select… and press ~)`;
  on this bench Results > `Select…` offers no result of another analysis.

**CONFIRM 7 (new, R3): the short form over the session's status bar.** CONFIRM 2's steps, or
OPEN 4's.
- Built: one line over the ASE-L window's status bar until the next run or plot.
- The alternative: the Command window alone, as before.

**`defect` (older; LOW; not built): one of the transfer function's three numbers has no Value.**
S0, the tf analysis as in CONFIRM 2, a row `output_impedance_at_v(out)`; run: its cell reads
`Cannot evaluate: the results file holds no analysis` (the same before the round, the reader's
F6); `transfer_function` and `v4#input_impedance` read their numbers.

**`defect` (made by this part; LOW; read, not measured; not built) [WITHDRAWN in repair pass 2,
M9]: at Ctrl-R on a bench with a
DC sweep beside noise, a row refused for the sweep may be given the Select cure.**
`ase::ui::reload_refuse` and `ase::ui::reload_nocurve_why` (P's, issue 2064) give a refused row
the run's own cure where the analysis the reload read is the one `ase::plot_sim_type` names;
on that bench the registry names noise and the reload reads the sweep, so a phase row would be
told `select … in Results > Select…` where it was told `tick the AC analysis and run` before
the round. S0, S1, the DC sweep as in CONFIRM 1, a row `ph(out)` ticked, run, Ctrl-R with the
keyboard in the Waveforms window. Cure: one call of `ase::ui::plot_shown` in each (P's procs:
not changed in this pass). On the bench Ctrl-R said `wviewer: reloaded test_ac_ase.raw (dc)` and
no line for the phase row was in the Command window's next 1500 characters (step DCN0r).

**`defect` (the tenth round's sentence, pinned by its suite; not built): a noise name that a
noise result PICKED BY HAND lacks is still told `write the row's formula instead`.** S0, S1,
tick `ac` and `noise`, run; Results > `Select…`, the last run as `noise`, the plot button, with a
row `onoise.m.xm1.msky130_fd_pr__nfet_01v8_lvt` ticked and the contributor table off. Cure: the
line of `ase::ui::noise_absent_words` there too, and row `P2067-1 THE NEIGHBOURS KEEP THEIR
SENTENCES` turned (one `string match`).

The cards of the first build that stand as they were: the card's three not built (noise beside
AC, a logarithmic Y, a strip each), the empty strips of multi plot mode, a spectrum row beside
AC (part 3).

#### What changed that nobody asked for, after this pass (the code before the round against now)

The seven points of the first build, as this pass leaves them, and what the reader named:
1. A DC sweep beside noise: the sweep is drawn as before, unless a spectrum's row is ticked
   Plot: then the spectrum (CONFIRM 1). Point 1 of the first build is true only in that half.
2. Noise beside the operating point with no spectrum row: as before the round (the operating
   point's sentence). Point 2 of the first build is gone.
3. The plot button on a bench with a transfer function alone: the sentence (CONFIRM 3).
4. Ctrl-R and the plot button read the last run as noise where the rule says noise; Direct
   Plot, the restore of a viewer and the sentence of Results > `Select…` ask the registry's
   order alone (part 3).
5. A result saved from noise beside the operating point or a DC sweep is noted `noise`.
6. The Calculator's sentence for a formula over a noise vector: three forms by what the file
   holds (R2); on a bench with AC and noise the one line that differs from before the round is
   form 3 (it was `onoise_spectrum names no analysis; write vf(onoise_spectrum)`).
7. A bare name with its Save unticked over the run's own noise result is told to tick AC or a
   transient (CONFIRM 6).
8. Two noise analyses in one bench are drawn, as two data sets under one name (before: `holds
   one point in each of its 2 data sets`); part 3's list.
9. A result saved before from noise ALONE (noted `noise` by the code before too) now draws its
   spectra where it said `holds one point` (part 1's reader with this part's plot).
10. A formula over a net on a noise-only result is told what brings an analysis (F8).
11. A line over the session window's status bar after a plot that is not made (R3).
12. The first fail-safe's sentence names the file's plots.

#### The bench in the user's form (repair pass 1)

The user's start line on a scratch copy of the workarea inside a throwaway HOME, 1366x768
under openbox, the copy of the user's simulator build, one run at a time; probe
`p2b/reh/t3.tcl`, log `p2b/reh/logs/t3_after.txt` (it ran to `END`; no autosave file, the tree
unchanged), pictures `p2b/reh/shots/t3_after_{N0,N1,DCN0,DCN,CT1,TF}.png`. The noise analysis
through Analyses > `Choose…`; the other ticks, the DC sweep's fields, the rows and the
contributor table through the session's state. Every run Simulation > `Netlist and Run`, `Status:
Ready` on green after about 2 s.

| step | ticked, rows | what the run's plot did |
|---|---|---|
| A0 | the state as loaded | the transient, as before |
| N0, N0p | noise alone, the bench's own rows; the plot button | the viewer left (`out minus`, X `0 .. 1e-07`); the second fail-safe's sentence; the short form over the ASE-L status bar at both; totals `4.54m`, `42.77u` |
| N1 | the two spectra ticked | one strip `{onoise_spectrum inoise_spectrum}`, X `0 .. 6` logarithmic, Y `3.5e-08 .. 0.0012`; the line gone |
| DC0 | a DC sweep alone (`V3`, 0.85 to 0.95) | `out minus`, X `0.85 .. 0.95`; `ph(out)` told `… shows DC sweep; tick the AC analysis and run …` |
| DCN0, DCN0p, DCN0r | noise ticked beside the sweep, no spectrum row; the plot button; Ctrl-R | the sweep at each (`analysis=dc`, the same strip); the same one line for `ph(out)`; Ctrl-R `wviewer: reloaded test_ac_ase.raw (dc)`; no line over the status bar |
| DCN | `onoise_spectrum` ticked too | the spectrum, X `0 .. 6` logarithmic; `out`, `minus` told `… the DC sweep ticked beside noise draws the row when no row that names a noise spectrum is ticked Plot …` |
| DCNb | its Plot unticked | the sweep again |
| CT0, CT0p | op and noise, a real contributor's row ticked, the table off; the plot button | the viewer left (the sweep of DCNb stays); `ase: not plotted: 'dev0' (…): … 'Per-device contributor table' …` once and `ase: op results have no sweep — nothing to auto-plot` once, at both; no line for any other row |
| CT1 | the table on | the contributor's spectrum drawn, Y `2.3e-06 .. 0.00085` |
| R6c | AC and noise; `onoise_spectrum*2`, `onoise_total*2`, `onoise_spectrum` | AC (`out minus`, `ph(out)`); form 3 for the formula; the spectrum's own row refused with issue 2067's kept sentence |
| R6 | noise alone; and `out*2` | the spectrum drawn; forms 2 and 4; the nets told to tick AC or a transient |
| R6d | a DC sweep and noise, the spectrum's row ticked | the spectrum; form 2; `out*2` offered `write vs(out)`; the nets told the DC sweep's line |
| TF, TFp | a transfer function alone; the plot button | the viewer left; R5's sentence with `(plot 'Transfer Function')`; the short form over the status bar at both |

The first rehearsal of this pass showed two things, both repaired before the last pass. (1) My
helper set the DC sweep without its fields and the product put `key "source" not known in
dictionary` over the status bar (an analysis entry without its fields, which no form makes:
older, not this part's; the helper now fills them). (2) MADE BY THIS PASS'S FIRST CUT: on the
fallback to the operating point a phase row was told `Cannot plot ph(): the waveform viewer
shows noise …`, because `ase::ui::plot_targets` asked the registry's order by itself. It now
takes the rule's answer (its fourth parameter `own`; `#### Join`), and the rows `T2147-N4 NOISE
BESIDE THE OPERATING POINT …` (a phase row ticked: no `cannot auto-plot` line) and `T2147-D …and
a phase row ticked on that bench is told the one line it is told with the sweep alone` hold it.

#### What I ran in this pass, with the verdict lines

Every start behind `ok_to_run.sh`, niced, one process tree at a time (`p2b/suites.sh`). The
guard waited 420 s in five waits that its logs hold (`p2b/logs/guard_*.txt`; load at or over 14).

- **The new suite**, the code as it stands (`p2b/r3.txt`): `--nogui` 57 checks, the display 65,
  `--logdir` 65, all pass. Its `skip:` lines without a display: `T2147-N2 (display)`, `T2147-D
  (display)` and `T2147-S`; each runs and passes on the two arms with a display.
- **The last pass**, every run after the last edit of `src/` (`src/ase_window.tcl`, 07:13:33;
  `ls -l`): the family on three arms, 28 runs, ALL PASS (`p2b/r2_fam.txt`, `FAM-END 07:20:38`):

  | suite | `--nogui` | display | `--logdir` |
  |---|---|---|---|
  | `test_noise_run_plots_2147` | 57 | 65 | 65 |
  | `test_raw_noise_read_2146` (part 1) | 163 | 168 | 168 |
  | `test_plot_no_row_cells_2137` (P) | 8 | 22 | 22 |
  | `test_reload_selected_gone_2139` (P) | 14 | 38 | 38 |
  | `test_replace_plot_step_2140` (P) | 6 | 16 | 16 |
  | `test_tab_back_rows_rule_2138` (P) | 2 | 20 | 20 |
  | `test_run_keyboard_stays_2121` (G) | 3 | 30 | 30 |
  | `test_ase_row_other_kind_cause_2067` | 8 | 15 | 15 |
  | `test_wave_noise_log_x_2024` | 11 | 26 | 26 |
  | `test_ase_core` | 697 | (not registered) | (not registered) |

  and the neighbours, 29 runs, ALL PASS (`p2b/r2_nb.txt`, `NB-END 07:26:34`; `--nogui` then the
  display where both ran): `test_calc_analysis_tokens` 107, 112; `test_calc_eval_text` 109;
  `test_startup_quiz` 581, 666; `test_ase_plot_row_cure_2023` 12, 32;
  `test_ase_saved_results_1705` 79, 92; `test_wave_reload_1766` 8, 43;
  `test_reload_row_with_no_curve_2021` 19, 63; `test_wave_other_doors_no_curve_2064` 6, 50;
  `test_wave_follow_at_reload_1987` 5, 36; `test_ase_plot` (display) 161; `test_ase_window` 72,
  392; `test_issue_stamp` 102; `test_no_untitled_litter` 21, 21; `test_phase_rows_plot_1986`
  189, 189; `test_wave_overlay_latest_1780` 167, 801; `test_ase_plot_outputs` 131, 295.
- **An earlier pass of the same two lists** ran while the pass was still being built
  (`p2b/r1_fam.txt`, `p2b/r1_nb.txt`). It showed the one red this pass made in a neighbour:
  `test_ase_row_other_kind_cause_2067`, `1 FAILED` on each of its three arms, row `P2067-1 THE
  NEIGHBOURS KEEP THEIR SENTENCES` (my line for a noise name the result lacks reached a noise
  result picked by hand). Cured by taking my change back to the run's own result, not by
  turning the row; green in the last pass. Every other run of that earlier pass passed.
- **The rehearsal** (the section above), run twice (the first with the helper's fault).
- **A fixture made with stock ngspice 45.2** (`p2b/sim/dcnz.cir`, rc 0).
- After the last change of a paper: `tclsh tests/headless/issue_stamp.tcl` prints `ISSUE-STAMP:
  ok (0 problems)`; the round's `check_lists.tcl` prints `hcases: 398 entries,
  last=headless/test_no_untitled_litter, dups=0`, `dcases: 354 entries, …, dups=0`, `quiz:
  complete=1 questions=384 dups=`. No run timed out; none was stopped by me; no `kill`.

#### Red on the build before this pass

`p2b/red_pass0b.txt` (this copy's binary, the Tcl of before the pass, the suite as it stands
at the end): `RESULT: 28 FAILED (29 passed)` without a display, `RESULT: 30 FAILED (35 passed)`
with one (by group on the display arm: F1 3, F2 3, N1 1, N4 10, D 5, C1 4, C2 3, S 1). An
earlier red run of the suite as it grew is `p2b/red_pass0.txt` (27 and 29). The rows of the four states of R1, of R2, R3, R5 and F8 are among them; `T2147-C1 PURE
(R6)` is green there, which is its claim.

#### Not run, and gaps (repair pass 1)

- NOT RUN: the whole regression (the driver's). Stock ngspice through ASE-L's window in this
  pass (the reader ran it on the first build). pz, an AC sensitivity and a distortion analysis
  with a real run (the user's `option klu`; the reader's F12). A DC sensitivity again. The
  rehearsal at 1920x1080. The bench on the build before this pass (its "today" is the reader's
  report and the suite's red rows).
- Not driven by hand: the forms of dc and tf, the box `Per-device contributor table` (set
  through the state), Outputs > `Add…`, Results > `Save…` and `Select…` (the suite drives the
  procs their forms call).
- No row for: the line over the status bar NOT replacing another reason that is up (read: one
  `if`); a noted `noise` result under a session whose own choice is another analysis; the plot
  button on a bench whose `plot_targets` is handed `{}` (noise alone, no row ticked).
- The Calculator's own Eval, Plot and measurement doors were not opened: the sentences of R2
  were seen in ASE-L's cells and lines and in pure rows.
- Time and memory: the rule reads the file's headers once more at a plot that would read noise
  (`ase::cap_raw_plots`, which steps over the numbers) and walks the ticked rows once; the runs
  of the bench took 1.8 to 2.1 s from the entry to `Status: Ready`, as before the pass. Not
  measured on a large design.

#### Files (`git status --short`: 15 lines before this pass, 17 after)

One more untracked file: `tests/headless/data/dcnoise_stock_ngspice_2147.raw`. One more
modified file: `doc/claude/issues/2067-…-is-told-the-true-cause.md` (one dated line). Changed
again: `src/ase_window.tcl`, `src/calculator.tcl`, `src/startup_quiz_bank.tcl`,
`tests/headless/test_noise_run_plots_2147.tcl`, `tests/headless/test_ase_core.tcl` (a row's
name), `doc/claude/issues/2147-….md` (stamp `open=9`), `doc/claude/specs/ase_l.md`,
`doc/claude/TEST_LESSONS.md`, this receipt. `src/ase.tcl`, `tests/run_regression.tcl` and
`tests/headless/test_ase_row_other_kind_cause_2067.tcl` are as the first build left them.

### Repair pass 2 (part 2)

Rulings `/home/analog/gbs15/R11/rulings11_T2c.md` (M1 to M9) on the closing reader's report
`/home/analog/gbs15/driver/verify11_T2c.md`. Clock by `date`: started 08:08:23 MST on
2026-12-10, limit 70 minutes, this section written at 08:50:40 MST. Nothing is committed and no snapshot is taken. Probes,
logs and pictures: `/home/analog/gbs15/R11/T/p2b/`; the Tcl as it was at the start of this pass
is `p2b/src_pass1/` (the red runs below use it with this copy's binary).

In one line each: **M1 BUILT, M2 BUILT, M3 BUILT (another way: there is no `own` any more), M4
BUILT (both halves, inside its stop rule), M5 and M7 LEFT with a Limits line each, M6 rows
written, M8 done, M9 withdrawn.**

#### Procs changed or added in this pass (full names)

- `src/ase.tcl`: NEW `ase::noise_plot_rows` (the rows ticked Plot that name a noise spectrum,
  split by whether a plot of more than one point of the file holds the vector: the rule's one
  reading of the file), NEW `ase::plot_state_shown` (the session's state as a plot reads it: the
  state itself, or the state without its noise analyses where noise is the highest ticked, no
  such row is held and an analysis with a place stands below), NEW `ase::plot_shown_type`
  (`ase::plot_sim_type` of that); CHANGED `ase::saved_viewtype` (a third parameter `raw`,
  default empty) and its one caller `ase::saved_save_body` (hands the results file).
- `src/ase_window.tcl`: CHANGED `ase::ui::plot_shown` (the same four answers, now over
  `ase::noise_plot_rows`), `ase::ui::noise_absent_words` (the box's label from the registry),
  `ase::ui::plot_why` (the viewer's row too), `ase::ui::plot_targets` (pass 1's parameter `own`
  is gone; one line asks the rule), `ase::ui::auto_plot` and `ase::ui::plot_outputs` (the call
  of `ase::ui::plot_targets` as it read before pass 1; the two short forms),
  `ase::ui::dp_finish`, `ase::ui::rsel_kept_how`, `ase::ui::viewer_restore`,
  `ase::ui::reload_undrawn`, `ase::ui::reload_refuse` (one line each); NEW
  `ase::ui::noise_table_label`.
- `src/startup_quiz_bank.tcl`: the `why` and the `proof` of `ase-noise-run-plots-spectra`.
- `src/calculator.tcl`, `src/wave_viewer.tcl`: not changed in this pass.

#### M1 BUILT: a save notes what the rule answers

`ase::saved_viewtype` is handed the results file by the save and notes `ase::plot_shown_type` of
the result's own state and that file where the file holds that analysis; in the registry's
order below, noise counts only where a row ticked Plot names a spectrum the file holds; the
fall-back list is as it was (a file that holds noise alone is noted `noise`).

| saved from | rows ticked Plot | noted before the round | pass 1 | now |
|---|---|---|---|---|
| a DC sweep beside noise | nets | `dc` | `noise` | `dc` |
| a DC sweep beside noise | a net and a spectrum | `dc` | `noise` | `noise` |
| noise beside the operating point | nets | `op` | `noise` | `op` |
| noise alone | any | `noise` | `noise` | `noise` |

On the bench (`p2b/reh/logs/t4_1366.txt`, `t4_1920.txt`; steps `DCN0s`, `S3`, `S3p`, `S3r`,
`S4p`, `S4r`): saved from the DC sweep beside noise with the bench's rows, Results > Select
lists `{dcn1 saved dc}`; with `ac` and `noise` ticked and run, then that result selected
(`selected dcn1 (dc)`), the plot button draws `{out minus}` on X `0.85 .. 0.95` (the phase row
is told `… the waveform viewer shows DC sweep; select a result that holds an AC analysis in
Results > Select and press ~ to plot the AC rows`) and Ctrl-R says `wviewer: reloaded dcn1
(dc)`; under `op` alone the same curves and the same `reloaded dcn1 (dc)`. A result saved
before the round is read as it is noted (rows `T2147-S`, green as they were).

Rows: `T2147-N1 (M1) A SAVE NOTES WHAT THE RULE ANSWERS` (pure, six states; on the copy as it
was it is RED FOR THE COUNT OF ARGUMENTS, `wrong # args: should be "ase::saved_viewtype state
types"`, so its red proves only that the door was not there) and, on a display, group
`T2147-SD`: `a result saved from a DC sweep beside noise … is NOTED dc and listed as dc in
Results > Select` (red before: `{noise saved noise}`), `SELECTED UNDER AC AND NOISE, THE PLOT
BUTTON DRAWS ITS SWEEP …` (red before: `{1 {{{}} 0} noise 0 noise}`, an emptied strip),
`...and under the operating point alone the same` (red before: `{{{{}} 0} noise 0 noise}`).

**The two untrue sentences of pass 1** (marked in place above): under `#### R1`, "`ase::saved_viewtype`
(what a save notes: a result saved from a DC sweep beside noise is noted `noise`; its plot
button and Ctrl-R ask the rule)": the plot button and Ctrl-R of a SELECTED result read it as it
is noted (`ase::ui::plot_picked_as`, `ase::ui::reload_source`'s noted type), so pass 1 drew
nothing of such a result. What holds now: the note is the rule's answer at the save, and the
doors of a selected result read the note, as before the round [UNTRUE for a note of `noise`
until repair pass 3, N1: see `### Repair pass 3 (part 2)` for what a note of `noise` is asked
of]. The Limits line of issue 2147
that said the same is rewritten, and one Limits line is added: a result noted `dc` that also
holds spectra shows them only on the bench that ran it.

#### M2 BUILT: every door that reads which analysis the viewer shows

`ase::plot_state_shown` hands a door the session's state as a plot reads it, so the door's own
line (`ase::plot_sim_type $st`, two of them pinned by proofs of the quiz bank) stays as it is
and answers the rule. Where nothing with a place stands below noise the state is handed back
whole: the session's own analysis is noise still (the run says the second fail-safe; a Direct
Plot of a spectrum reads the result as noise). Every reader of the registry's order, by
`/usr/bin/grep -n 'plot_sim_type\|viewrank' src/*.tcl` once more (no reader in
`src/wave_viewer.tcl`, `src/calculator.tcl` or any other file but the quiz bank's proofs):

| reader | now | lines | what the designer sees on a DC sweep beside noise, net rows |
|---|---|---|---|
| `ase::ui::auto_plot` (the run's plot) | ASKS (pass 1, `ase::ui::plot_shown`) | 0 new | the sweep |
| `ase::ui::plot_outputs` (the plot button) | ASKS (pass 1) | 0 new | the sweep |
| `ase::ui::reload_source` (Ctrl-R) | ASKS (pass 1) | 0 new | `reloaded … (dc)` |
| `ase::ui::dp_finish` (Direct Plot) | ASKS | 1 | answer 1, a second strip `{v(out)}` on X `0.85 .. 0.95`, the viewer still on the sweep, no line (steps `DCN0d`); beside the operating point `ase: op results have no sweep — nothing to plot` (step `S6d`). Before the round the same (the reader's `S2`, `S6` Before); pass 1 drew nothing and moved the viewer to the noise result |
| `ase::ui::rsel_kept_how` (the Select form's status) | ASKS | 1 | not driven on the bench; by row `T2147-D (M2) THE SELECT FORM READS THE SESSION AS PLOTTING THE SWEEP THERE` a result of the sweep is of the analysis the session plots (`all`: all three gestures named), as before the round, and a noise result is not (`keys`); pass 1 answered `keys` and `all` |
| `ase::ui::viewer_restore` (Load State, the session window opened again) | ASKS | 1 | READ, NOT MEASURED: on the bench the call answered 0 and the viewer kept the sweep and the Direct Plot's strip (step `DCN0v`), but the state there holds no viewer noted open, so the call returned above the new line |
| `ase::ui::reload_refuse` (a row refused at a reload) | ASKS | 1 | READ, NOT MEASURED on a bench with noise: the session's own analysis it compares with the one the reload read is `dc` again, so a row refused for the sweep keeps the run's own cure as before the round. On the bench Ctrl-R said `reloaded … (dc)` and no row's line (pass 1's step `DCN0r`) |
| `ase::ui::reload_nocurve_why` (a row with no curve at a reload) | ASKS through its one caller `ase::ui::reload_undrawn`, which hands it the state | 1 (in the caller) | the same |
| `ase::ui::plot_targets` (the rows a plot draws and refuses) | ASKS | 1 | `ph(out)` told `… the waveform viewer shows DC sweep; tick the AC analysis and run to plot the AC rows` (step `DCN0`; the same on pass 1's code, `p2b/reh/logs/t3_after.txt`, and on the code before the round, the reader's table) |
| `ase::saved_viewtype` (the note of a save) | ASKS (M1) | see M1 | Select lists the result as `dc` |
| `ase::ui::plot_refusal_cure` (the cure's words: which ticked analysis stands in the way) | REGISTRY'S ORDER | 0 | it is reached only for a row whose analysis is not the one shown; where the rule fell back it is handed the state without noise (by `ase::ui::plot_targets`), and where noise is shown noise does stand above the sweep; the line above is its answer on both trees |
| `ase::plot_sim_type_reason`, `ase::ui::noplace_line` (the first fail-safe) | REGISTRY'S ORDER | 0 | they ask why the order has NO place for the ticked analyses; noise has one, so a bench with noise never reaches them |
| `ase::ui::plot_shown`, `ase::plot_state_shown`, `ase::plot_shown_type` | the rule itself | | |

WHICH FILE EACH DOOR ASKS THE RULE ABOUT. `ase::ui::rsel_kept_how`, `ase::ui::plot_targets`,
`ase::ui::reload_refuse` and `ase::ui::reload_undrawn` read "the analysis the session itself
plots", so they ask about the session's own last run (`ase::live_rawfile`, the live run's file
whatever result is in view). `ase::ui::dp_finish` asks about the result in view
(`ase::last_rawfile`: the file it goes on to read, as it already did), `ase::ui::viewer_restore`
about the file it restores, the save about the file it saves. My first cut asked
`ase::last_rawfile` in all of them and turned row `SVR-D1 every artifact-path caller is
classified …` of `test_ase_saved_results_1705` RED on both arms (four new callers of a
results-file proc that its list does not classify: `p2b/p2a_nb.txt`). The repair is the file
named above, not four new entries in that row's list: the row is not touched and is green.

Whatever opens the Waveforms window: `wviewer::open` is called by `ase::ui::auto_plot`,
`ase::ui::dp_finish` (above), `ase::ui::open_viewer` (opens, reads no analysis) and
`ase::ui::pd_finish` (Plot Difference: the analysis is the one its key chose from the file,
never the registry's order). `ase::ui::viewer_restore` is called by `ase::ui::open` and
`ase::ui::do_load_state_from`. No caller went over the stop rule (the most is one line).

Rows: `T2147-N1 (M2) THE ANALYSIS EVERY OTHER DOOR READS IS THE RULE'S` (pure, five states),
`T2147-D (display, M2) A DIRECT PLOT OF A NET ON THAT BENCH DRAWS BESIDE THE SWEEP …` (red
before: `{0 0 0 noise 1 1}`), `T2147-N4 (M2) A DIRECT PLOT OF A NET BESIDE THE OPERATING POINT
…` (both arms), `T2147-D (M2) THE SELECT FORM READS THE SESSION AS PLOTTING THE SWEEP THERE`
(both arms). NOT in a row: `ase::ui::viewer_restore`, `ase::ui::reload_refuse` and
`ase::ui::reload_undrawn` on a bench with noise; their suites (1780, 2021, 2064, 1766, 1987)
are green and hold no noise state. That is a gap.

NOT built, as ruled: with a spectrum's row ticked on the DC bench a Direct Plot of a net is
refused in the Calculator's words (the viewer shows noise there by the card). One defect-card
line below; issue 2148's door.

#### M3 BUILT, another way: `ase::ui::plot_targets` asks the rule itself

Pass 1's parameter `own` of `ase::ui::plot_targets` is gone, and so are the two places that
handed it (`ase::ui::auto_plot`'s `own2147`, `ase::ui::plot_outputs`' fourth argument: both
calls read as they did before pass 1). `ase::ui::plot_targets` asks `ase::plot_state_shown` of
the session's own ticks in one line, so "the session's own analysis" is never the analysis of
a result picked by hand. On the bench (steps `M3`, `M3p`): a noise result picked in Results >
Select under `ac` and `noise`, the plot button: `ase: cannot auto-plot 'phout' (ph(out)): Cannot
plot ph(): the waveform viewer shows noise; select a result that holds an AC analysis in
Results > Select and press ~ to plot the AC rows`, word for word as the reader measured on the
code before the round (its `S1`). Group `T2147-SN` (display): the phase row and a row written
for AC (`vf(lp)`) keep that cure (red before: `{1 noise 0 0}`), and under the operating point
alone no row is told `tick the AC analysis and run` (red before: 2 such lines).
`ase::ui::plot_unknown_words` still takes the list `{noise <below>}` from
`ase::ui::auto_plot` for the run's own noise result (pass 1, unchanged).

#### M4 BUILT: a shorter form, and the Waveforms window's own status row

- The forms: `Nothing plotted: no waveform to draw; see the Command window` (the first
  fail-safe) and `Nothing plotted: tick a spectrum row; see the Command window` (the second):
  36 characters each before `; see the Command window`. My first second form (`… tick a noise
  spectrum row …`) measured 709 px in the viewer's row of 683 px at 1366x768 and was shortened.
- The second place: `ase::ui::plot_why` hands the same form to `wviewer::status_note` (the
  viewer's own call for a word on its status row, the one `u` and `U` speak by) where the
  Waveforms window is up, also while another reason is up over the session's status bar; it is
  taken off at the next run and the next plot (where it is still this word), and it goes with
  the viewer's next word there and the viewer's next edit. Two lines of Tcl and their
  comments in `ase::ui::plot_why`; nothing in `src/wave_viewer.tcl`. Nothing is raised or
  focused.
- Measured in the user's window places (`p2b/reh/t4.tcl`, the user's start line, a copy of the
  user's settings, the real simulator; logs `p2b/reh/logs/t4_1366.txt`, `t4_1920.txt`):

| screen | Waveforms window | its status row | second form | first form | in the row, on the screen |
|---|---|---|---|---|---|
| 1366x768 | `683x652+60+60` | 683 px at y=741, h=24 | 659 px | 670 px | whole, both |
| 1920x1080 | `960x918+60+60` | 960 px at y=1007, h=24 | 659 px | 670 px | whole, both |

  The row reads `Plot: single    Nothing plotted: tick a spectrum row; see the Command window`.
  Pictures: `p2b/reh/shots/t4_1366_N0_1366x768.png`, `t4_1366_TF_1366x768.png`,
  `t4_1920_N0_1920x1080.png`, `t4_1920_TF_1920x1080.png` (I looked at the first: the whole
  form is readable in the viewer's row; the ASE-L window's line is covered as the reader
  found). After the next run that plots both are gone (step `N1`: row `Plot: single`).
- Window in front and keyboard: in front the Waveforms window before and after in both steps.
  The keyboard: step `TF` `.x1.drw` before and after; step `N0` `.ase4` before, `.x1.drw` after
  the run, which is the same on pass 1's code in the reader's log (its `c3` step `N0`), so it is
  not this pass's; suite 2121 is green on three arms (below).
- Limits (in issue 2147): with another reason up over the session's status bar the line is not
  put there, and nothing comes when that reason goes; the next press of the plot button puts
  it. On the viewer's row the word gives way to the pointer's readout while the pointer is over
  the plot and both do not fit (the viewer's own rule for a word there; margins at 1366x768: 24
  and 13 px with no readout).
- Rows: `T2147-F2 (R3, M4) THE SHORT FORM IS ON THE SESSION WINDOW … AND ON THE WAVEFORMS
  WINDOW'S OWN STATUS ROW`, `...and both are gone after the next run that plots`, and the two
  `T2147-N4` rows of the second fail-safe read `::wviewer::stnote` (both arms; the session
  window's line needs a display).

#### M5, M7 LEFT; M6 rows; M8; M9

- M5 LEFT. Limits line in issue 2147: the contributor's row beside a DC sweep keeps issue
  2067's sentence; followed, its select cannot draw a contributor the file does not hold; the
  table is switched on by its own box.
- M7 LEFT. Limits line: a formula row's Value cell shows the sentence's first characters, as
  before the round; the whole sentence is in the Command window.
- M6: the rows of M1, M2, M3 above; the R3 rows read the viewer's row too; the contributor
  sentence takes the box's label from the registry's entry (`ase::ui::noise_table_label`: field
  `contributors` of the noise analysis) and row `T2147-N4 (M6) the sentence names the
  contributors' box by the label the registry gives the form` reads it from the same entry, so
  `L_DEV` in the suite holds no copy of the label (`rule 1432` is open on that label).
- **M6, the sentence of pass 1 on `T2147-C1 PURE (R6)` was wrong** (marked in place above). On
  the code before the round the row is RED FOR THE COUNT OF ARGUMENTS (the closing reader
  measured it): `ase::ui::plot_unknown_words` took no `own` there. The two kept sentences are
  the same word for word on that code; the row's green on pass 1's code is its claim, and its
  red before the round proves nothing about the words.
- M8: the question `ase-noise-run-plots-spectra`: its `proof` now names `ase::ui::plot_shown`
  and what it reads (`P_body ::ase::ui::plot_shown {lassign [ase::noise_plot_rows $st $raw]
  held absent n}`, `P_body ::ase::noise_plot_rows {foreach p [ase::cap_raw_plots $raw]}`) and
  asks `ase::plot_shown_type` of a DC sweep beside noise with a net's row (`dc`); its `why`
  says for noise alone that the viewer is left as it was and one sentence is said (393
  characters).
- M9: **the defect card "Ctrl-R on a bench with a DC sweep beside noise" is WITHDRAWN.** It was
  read, not measured; the closing reader could not make it happen on either tree, and
  `ase::ui::reload_refuse` and `ase::ui::reload_undrawn` ask the rule since this pass. Its
  Limits line in issue 2147 is gone.

#### Join (repair pass 2; every place changed in a proc of P or G)

- `ase::ui::auto_plot` (P's five hunks and G's `plotfront` lines untouched): the two lines of
  pass 1 that made `own2147` are gone and the call reads `[ase::ui::plot_targets $key [expr
  {$pf ne {}}] $sim_t]` again, as before pass 1; the two literals handed to
  `ase::ui::plot_why` are the shorter forms. Nothing else.
- `ase::ui::plot_outputs` (P: "not changed"): the call reads `[ase::ui::plot_targets $key
  [expr {$pf ne {}}] $view_]` again, as before pass 1; pass 1's three lines after `set sim_t
  …` and its `otype` line stand.
- `ase::ui::plot_targets` (older; P's rows pass through it): the signature is `{key {picked
  0} {view {}}}` again; one new line `catch {set st [ase::plot_state_shown $st
  [ase::live_rawfile $key]]}` before `set sim_t [ase::plot_sim_type $st]`; pass 1's `if {$own
  ne {-}} …` is gone.
- `ase::ui::reload_refuse` (P's, issue 2064): one new line `catch {set st2064
  [ase::plot_state_shown $st2064 [ase::live_rawfile $key]]}` after `set st2064
  [ase::session_state $key]`.
- `ase::ui::reload_undrawn` (P's, issue 2021/2064): one new line `catch {set stc2064
  [ase::plot_state_shown $st [ase::live_rawfile $key]]}` after `set stc2064 $st`.
  `ase::ui::reload_nocurve_why` itself is NOT touched.
- `ase::ui::dp_finish`, `ase::ui::rsel_kept_how` (older; issue 1780's, pinned by two proofs of
  the quiz bank): one new line after `set st [ase::session_state $key]` in each, `catch {set st
  [ase::plot_state_shown $st [ase::last_rawfile $key]]}` in `ase::ui::dp_finish` and the same
  with `ase::live_rawfile` in `ase::ui::rsel_kept_how`; the pinned lines are untouched
  (`test_startup_quiz` green).
- `ase::ui::viewer_restore` (older): one new line `catch {set sim_t [ase::plot_shown_type $st
  $rf]}` after `set sim_t [ase::plot_sim_type $st]`.
- `ase::ui::plot_shown`, `ase::ui::noise_absent_words`, `ase::ui::plot_why` (this part's own).
- NOT touched: `wviewer::*` (the viewer's `wviewer::status_note` is called, not changed),
  `ase::ui::reload_source`, `ase::ui::plot_unknown_words`, `ase::ui::plot_refusal_cure`,
  `ase::ui::reload_nocurve_why`, `ase::ui::status_why`, `ase::ui::auto_plot_idle`,
  `ase::ui::kbd_back`, item J's procs, any proc of G's second part, `src/calculator.tcl`.
- Rows of other items: NONE turned. `tests/headless/ase_rows_lib.tcl` not changed.

#### Cards (repair pass 2): changed, added, withdrawn

**CONFIRM 7 (rewritten, M4): the short form is said in two places.** CONFIRM 2's steps (a
transfer function alone) or noise alone with the bench's own rows; run.
- Built: `Nothing plotted: no waveform to draw; see the Command window` (or `… tick a spectrum
  row …`) over the ASE-L window's status bar AND on the Waveforms window's own status row,
  behind `Plot: single`, until the next run or plot. Pictures:
  `/home/analog/gbs15/R11/T/p2b/reh/shots/t4_1366_N0_1366x768.png` and
  `t4_1920_N0_1920x1080.png` (the transfer function: `t4_1366_TF_1366x768.png`,
  `t4_1920_TF_1920x1080.png`).
- The alternative: the ASE-L window only (in the user's window places the Waveforms window
  covers that line: the reader's pictures of pass 1).

**CONFIRM 1 (steps added, M1 and M2): a DC sweep beside noise.** After its run with the
bench's net rows: (a) Results > `Save…`, a name, `OK`; Results > `Select…` lists it as `dc`;
tick `ac` beside `noise`, run, select the saved result, press the plot button: its sweep is
drawn and Ctrl-R in the viewer says `reloaded <name> (dc)`. (b) A Direct Plot of the net `out`
draws a second strip beside the sweep. In my rehearsal (a) and (b) were driven through
`ase::saved_save`, `ase::ui::rsel_arm`/`ase::ui::rsel_commit` and `ase::ui::dp_finish`, not
through the forms and the schematic's key: that is their gap.

**`defect` WITHDRAWN (M9): "at Ctrl-R on a bench with a DC sweep beside noise, a row refused
for the sweep may be given the Select cure".** Read, not measured; not reproduced by the
closing reader on either tree.

**`defect` (made by this part's order; not built, part 3, issue 2148): with a spectrum's row
ticked on a bench with a DC sweep beside noise, a Direct Plot of a net is refused in the
Calculator's words** (`cannot plot 'v(out)': unknown token 'v(out)' …`): the viewer shows
noise there by the card (Open 4). Before the round it drew the net beside the sweep (the
reader's `c1` step `DCSd`).

The other cards of pass 1 stand as they were (CONFIRM 2, 3, 6; OPEN 4, 5; the two older
`defect` cards).

#### The bench in the user's form (repair pass 2)

`p2b/reh/t4.tcl` through `p2b/step_reh4.sh <tag> <tree> <WxH>` (the user's start line, a copy of
the user's settings in a throwaway HOME, a private display with openbox, the real simulator of
COMMON.md), at 1366x768 (twice: before and after the second form was shortened) and at
1920x1080. Both ran to `END`; `Command window errors: 0`; no autosave file; the tree unchanged.
Steps: `A0`, `N0` (the second fail-safe), `TF` (the first), `N1` (a spectrum's row: drawn, both
lines gone), `N1s` (saved: `{nz1 saved noise}`), `DCN0` (the sweep), `DCN0d` (Direct Plot),
`DCN0v` (the restore), `DCN0s` (saved: `{dcn1 saved dc}`), `S3`/`S3p`/`S3r`, `S4p`/`S4r`,
`M3`/`M3p`/`M3bp`, `S6`/`S6d`. The analyses were ticked and the rows set through the session's
state, the saves and selects through the product's procs, as said in the card above.
Four rehearsals. Three ran on earlier cuts of this pass: 1366x768 ended 08:21:37 (the longer
second form: 709 px in the row of 683), 1920x1080 ended 08:23:40 and 1366x768 ended 08:24:35
(the forms as they stand; before the two last changes of the pass: the state handed back whole
where nothing with a place stands below noise, and the live run's file at four doors). The
fourth, `t4f_1366` at 1366x768 (ended 08:38:32), ran on the code as it stands and reads the
same in every step named here; its pictures are `p2b/reh/shots/t4f_1366_N0_1366x768.png`,
`t4f_1366_TF_1366x768.png`, `t4f_1366_DCN0d_1366x768.png`. At 1920x1080 the code as it stands
was NOT run again: the row's words and widths there are of the cut of 08:23 (the two later
changes do not touch `ase::ui::plot_why`).
`/home/analog/g11o` was NOT run in this pass: what "before the round" shows is the closing
reader's measurement (its report's tables) and pass 1's logs.

#### What I ran in this pass, with the verdict lines

Every run: this copy's binary, `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c
3 env -u DISPLAY AUDIT_DISPLAY=private SUITE_TIMEOUT=900 tests/headless/run_suites.sh
[--nogui|--logdir] <suite>`, one at a time (`p2b/suites.sh`); verdict files `p2b/p2_fam.txt`,
`p2b/p2_nb.txt`, `p2b/p2_core.txt`, logs `p2b/logs/p2_<arm>_<suite>.log`.

The last pass, on the code as it stands (08:38:32 to 08:49:38 by `date`): 62 runs, 61 PASS, one
FAIL that is older.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_noise_run_plots_2147` | 62 (4 skip) | 78 | 78 |
| `test_raw_noise_read_2146` | 163 (1 skip) | 168 | 168 |
| `test_plot_no_row_cells_2137` | 8 (1 skip) | 22 | 22 |
| `test_reload_selected_gone_2139` | 14 (1 skip) | 38 | 38 |
| `test_replace_plot_step_2140` | 6 (1 skip) | 16 | 16 |
| `test_tab_back_rows_rule_2138` | 2 (1 skip) | 20 | 20 |
| `test_run_keyboard_stays_2121` | 3 (1 skip) | 30 | 30 |
| `test_ase_row_other_kind_cause_2067` | 8 (1 skip) | 15 | 15 |
| `test_wave_noise_log_x_2024` | 11 (1 skip) | 26 | 26 |
| `test_ase_core` | 697 | 697 | 2 FAILED (695 passed): `NT17`, `NT18`, older (below) |
| `test_reload_row_with_no_curve_2021` | 19 (1 skip) | 63 | 63 |
| `test_wave_other_doors_no_curve_2064` | 6 (1 skip) | 50 | 50 |
| `test_startup_quiz` | 581 | 666 | 666 |
| `test_calc_analysis_tokens` | 107 | 112 | - |
| `test_calc_eval_text` | 109 | - | - |
| `test_ase_plot_row_cure_2023` | 12 (1 skip) | 32 | - |
| `test_ase_saved_results_1705` | 79 | 92 | - |
| `test_wave_reload_1766` | 8 (1 skip) | 43 | - |
| `test_wave_follow_at_reload_1987` | 5 (1 skip) | 36 | - |
| `test_ase_plot` | - | 161 | - |
| `test_ase_window` | 72 | 392 | - |
| `test_issue_stamp` | 102 | - | - |
| `test_no_untitled_litter` | 21 (1 skip) | 21 (1 skip) | - |
| `test_phase_rows_plot_1986` | 189 | 189 | - |
| `test_wave_overlay_latest_1780` | 167 (1 skip) | 801 | - |
| `test_ase_plot_outputs` | 131 | 295 | - |

- A `-` is an arm not run. The skip lines are the rows that need a display (each printed with
  its reason).
- **`test_ase_core` on `--logdir`: `2 FAILED (695 passed)`, rows `NT17` and `NT18`** (they expect
  an empty list of sinks, as with `--nolog`; on that arm the list holds `log`). With the Tcl of
  before this part (`p2b/src_head`, the same suite and binary) the same two rows are red on
  that arm, with this part's own `AG14n` (`p2b/p2_core_head.txt`: `3 FAILED (694 passed)`). Not
  made by this part and not repaired; a find beside the item (below).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `/home/analog/gbs15/R11/check_lists.tcl`: `terminators: 2`, `hcases: 398 … dups=0`, `dcases:
  354 … dups=0`, `quiz: complete=1 questions=384`.
- An earlier whole pass of the same 60 runs on the cut before the last change
  (`p2b/p2a_fam.txt`, `p2b/p2a_nb.txt`): 58 PASS and `test_ase_saved_results_1705` `1 FAILED`
  on both arms, row `SVR-D1` (the red my first cut made, M2 above); its last run, `display
  test_ase_plot_outputs`, was still going when I changed `src/ase_window.tcl` (my wait ended
  before it did), so that one verdict is of mixed code and is not counted anywhere.
- No guard wait was recorded in this pass.

**Find beside the item (not built): `test_ase_core` is red on the `--logdir` arm**, rows `NT17`
and `NT18` (issue 0658's): they expect `notify_last`'s sink list to be empty, which holds with
`--nolog` only. Older than this part.

#### Red on the copy as it was at the start of this pass

`p2b/red_pass1b.txt` (this copy's binary, `XSCHEM_SHAREDIR=p2b/src_pass1`, the suite as it
stands): `RESULT: 7 FAILED (55 passed)` without a display, `RESULT: 16 FAILED (62 passed)` with
one. By row on the display arm: `T2147-F2 (R3, M4)` 1; `T2147-N1 (M1)` 1 (for the count of
arguments); `T2147-N1 (M2)` 1 (`invalid command name "ase::plot_shown_type"`: the door was not
there); `T2147-N4 (M6)` 1 (the proc is not there); the two `T2147-N4` rows of the second
fail-safe (the short form); `T2147-N4 (M2)` 1 (`{0 {} 1}`: no sentence of the operating point,
one `cannot plot` line); two `T2147-N4 (F2)` rows that follow it (that Direct Plot moved the
viewer); `T2147-D (M2)` 1 (`{keys all}` against `{all keys}`); `T2147-D (display, M2)` 1; the
three `T2147-SD` rows; the two `T2147-SN` rows. The first red run of the pass, of the suite as
it stood then, is `p2b/red_pass1.txt` (4 and 11).

#### Not run, and gaps (repair pass 2)

- The full regression: never (the driver's).
- `/home/analog/g11o` (the code before the round): not run in this pass; the closing reader's
  measurements stand for it.
- At 1920x1080 the code as it stands (above).
- No row of this pass starts a simulator; the rehearsals ran the copy of the user's build that
  COMMON.md names (the `ngspice` of `/home/analog/gbs15/R9/simbin`). Stock ngspice: not run in
  this pass (the fixtures of the suite are its files).
- By hand: Results > `Save…`, Results > `Select…` and the Direct Plot's key were driven through
  the product's procs, not through the forms and the schematic.
- The user's Windows X server: its fonts are not measured. On the private display the two
  forms leave 24 and 13 px of the viewer's row free at 1366x768; a wider font there would cut
  the end of the line (`… Command window`), and the row would then show the word only while it
  fits beside the pointer's readout. The pointer over the plot was not driven.
- No row holds `ase::ui::viewer_restore`, `ase::ui::reload_refuse` or `ase::ui::reload_undrawn`
  on a bench with noise (read, and their own suites green).
- The time of the rule at the new doors was not measured again. Where noise is the highest
  ticked analysis, `ase::ui::plot_targets`, `ase::ui::dp_finish`, `ase::ui::rsel_kept_how`,
  `ase::ui::viewer_restore`, the reload's two procs and the save each read the plots of the
  results file once more (the closing reader: 139 us a call on the bench's file, 2.78 s on a
  115 MB ASCII file).
- A state I did not try: a spectrum's row ticked, a DC sweep beside noise, and a saved result
  of another analysis in view: the four doors that ask about the live run then answer `noise`
  (what a run of the session shows), the Direct Plot answers for the file in view.

#### Files (`git status --short`: 17 lines before this pass, 17 after)

Changed in this pass: `src/ase.tcl`, `src/ase_window.tcl`, `src/startup_quiz_bank.tcl`,
`tests/headless/test_noise_run_plots_2147.tcl`, `doc/claude/issues/2147-…md`,
`doc/claude/specs/ase_l.md`, this receipt. No new file in the tree.

### Repair pass 3 (part 2)

The LAST pass of part 2. Rulings `/home/analog/gbs15/R11/rulings11_T2d.md` (N1 to N6) on the
second closing reader's report `/home/analog/gbs15/driver/verify11_T2d.md`. Clock by `date`:
started 09:41:45 MST on 2026-12-10, limit 45 minutes, this section written at 10:07:07 MST; the guard waited 120 s (two waits of 60 s, during the suites).
Nothing is committed and no snapshot is taken. Probes, logs and pictures:
`/home/analog/gbs15/R11/T/p2b/`; the Tcl as it was at the start of this pass is
`p2b/src_pass2/` (the red runs below use it with this copy's binary). Nothing was written into
`Tv/`: the reader's probes `d4.tcl` and `c5.tcl` were copied to `p2b/reh/` with their output
pointed there.

In one line: **N1 BUILT, N2 BUILT, N3 BUILT (it is the one call), N4 `np_vnote` reads the
label and ONE of the three rows is written (the restore; the reload's two are a gap), N5 papers
done, N6 no change.**

#### Procs changed or added in this pass (full names)

- `src/ase.tcl`: NEW `ase::noise_plot_vars` (the vectors of the file's NOISE plots of more
  than one point); CHANGED `ase::noise_plot_rows` (its first lines are one call of it).
- `src/ase_window.tcl`: NEW `ase::ui::noted_noise_held`; CHANGED `ase::ui::reload_source` (the
  condition of pass 1's block), `ase::ui::auto_plot` (pass 1's second block: four new lines and
  one condition; one new line before it; the last line of the call of
  `ase::ui::plot_unknown_words`), `ase::ui::plot_outputs` (pass 1's `otype` line is four
  lines), `ase::ui::dp_finish` (one new line before its last `return 1`).
- `src/startup_quiz_bank.tcl`: the proof of `ase-noise-run-plots-spectra` pins the new text
  (`P_body ::ase::noise_plot_rows {set have [ase::noise_plot_vars $raw]}`, `P_body
  ::ase::noise_plot_vars {[calc::analysis_of_plot [lindex $p 0]] eq {noise}}`).
- Not changed: `src/calculator.tcl`, `src/wave_viewer.tcl`, `ase::ui::plot_shown`,
  `ase::ui::plot_targets`, `ase::ui::plot_why`, `ase::saved_viewtype`, `ase::plot_state_shown`.

#### N1 BUILT: a selected result NOTED `noise` is read as noted where its FILE holds a spectrum

`ase::ui::noted_noise_held key raw` answers 1 where Results > Select noted a result
(`ase::ui::reload_noted`), the note is `noise`, and the file holds a noise plot of more than
one point (`ase::noise_plot_vars`). WHAT "NOTED" IS ASKED OF: the result's FILE alone, never
the rows the session ticks now.

- `ase::ui::reload_source` (Ctrl-R): pass 1's block is entered only where that answer is 0.
- `ase::ui::auto_plot` (the plot button): where that answer is 1 and the rule has no `stop`
  sentence, pass 1's block is skipped: the result is read as noise and the rule's lines are not
  said. Where the rule has a `stop` (noise alone, rows ticked, no spectrum's row) the block
  runs as before: the second fail-safe's sentence is KEPT, as ruled. For such a result the
  row-line proc is handed no session analysis (the last line of the call of
  `ase::ui::plot_unknown_words`), so a net keeps issue 2067's sentence also where the noted
  result is the last run.
- A THIRD PLACE, not named in the ruling: `ase::ui::plot_outputs` asks the rule of a noted
  type too (pass 1's `otype` line, for the analysis named by `could not plot from …: nothing
  was read as its <analysis> analysis`). The same test is applied there, so that sentence names
  the analysis the plot tried. It is not reached in the reader's five states (the file is
  read). Said here because the ruling's "Where" names two places.
- A noted `noise` whose file holds the totals and no spectrum is asked the rule of the
  session's rows, as pass 1 built (row below; rows `T2147-S` green).

The reader's table on this copy, by a copy of its probe (`p2b/reh/d4.tcl`, log
`p2b/reh/logs/d4_p3.txt`, 1366x768, ran to `END`, `Command window errors: 0`), against Before
(`Tv/p2d/logs/d4_before.txt`):

| ticks | door | Before | now |
|---|---|---|---|
| `dc` + `noise` | Ctrl-R | `reloaded x_nz (noise)` | `reloaded x_nz (noise)` |
| `dc` + `noise` | plot button | read as noise; `phout` the Select cure; `out`, `minus` issue 2067's sentence | the same three lines, word for word in the 640 characters read |
| `op` + `noise` | Ctrl-R | `reloaded x_nz (noise)` | `reloaded x_nz (noise)` |
| `op` + `noise` | plot button | read as noise; `out`, `minus` issue 2067's sentence | the same |
| `noise` alone | Ctrl-R | `reloaded x_nz (noise)` | `reloaded x_nz (noise)` |
| `noise` alone | plot button | read as noise | the second fail-safe's sentence, KEPT as ruled |

Differences from Before that are not this pass's: Before reads the noted file as one point
(`holds one point: no curve is drawn`, issue 2146's fault, part 1 of this item) where this
copy reads its 61 points; and after Ctrl-R under `dc` + `noise` this copy also says `no curve
for 'out', 'minus': the result in view does not hold their signals …` (Before said it too).

MUST STILL HOLD, checked:
- the table of `c5`: a copy of the probe on this copy (`p2b/reh/c5.tcl`, log
  `p2b/reh/logs/c5_p3.txt`) gives the reader's `Tv/p2d/logs/c5_after.txt` line for line (0
  lines differ outside the three `TIME` lines; the two large files are gone), so 68 of 84 as
  before the round and the same 16;
- steps `S3`, `S4d`, `DCN0d`, `S6`, `S4n`: my probe `p2b/reh/t4.tcl` drives the same
  states (its steps `S3`/`S3p`/`S3r`, `S4p`/`S4r`, `DCN0d`, `S6d`, `M3p`, `M3bp`). Run on the
  code as it stands (`p2b/reh/logs/t4_p3.txt`, 1366x768, to `END`) it equals pass 2's log of
  the same probe on pass 2's code (`t4f_1366.txt`) in all 71 lines of those steps and of
  `N0`, `TF`, `N1` (the lines that carry a time, a byte count or a folder name left out);
- the reader's own probes, copied to `p2b/reh/c4.tcl` and `p2b/reh/c1.tcl` and run on the code
  as it stands (1366x768, both to `END`, logs `p2b/reh/logs/c4_p3.txt`, `c1_p3.txt`), against
  the reader's logs of pass 2's code (`Tv/p2d/logs/c4_after.txt`, `c1_after.txt`, which it
  found equal to Before in these steps), with the times, the folders, the log file's name and
  the Tip of the day's place masked (`p2b/join3/*.norm`): `c4` 1 line of 266 differs (a
  folder cut short by the probe's own character limit), `c1` 2 lines of 902 (the clock times
  of a save and of a kept waveform's name). So `S3`, `S4d`, `S4n`, `S6`, `DCN0d` and `SEL`
  read word for word as they did. `c3` (M4's two screen sizes) was NOT run again.

Rows (display; group `T2147-SX`, the reader's five states and one more), red on the code as
it stood at the start of this pass (`p2b/red_pass2.txt`), green now:
- `T2147-SX (N1) A RESULT NOTED noise WHOSE FILE HOLDS A SPECTRUM, SELECTED UNDER A DC SWEEP
  BESIDE NOISE, IS READ AS NOTED` (red: Ctrl-R told `dc`, one `nothing was read as its` line,
  one `tick the AC analysis and run` line, no Select cure);
- `T2147-SX (N1) ...UNDER THE OPERATING POINT BESIDE NOISE …` (red: Ctrl-R told nothing, the
  plot button said `op results have no sweep`). The phase row gets no Select cure there, as
  before the round: the session's own analysis is the operating point, so
  `ase::ui::plot_targets` refuses no row and the viewer answers `unknown token 'ph(out)' …`
  (the reader's Before line 131 says the same);
- `T2147-SX (N1) ...UNDER NOISE ALONE Ctrl-R reads it as noise, and the plot button KEEPS the
  second fail-safe's sentence` (red: Ctrl-R told nothing);
- `T2147-SX (N1) a result noted noise whose file holds the totals and NO spectrum is not read
  as noise at Ctrl-R` (red only because `ase::ui::noted_noise_held` was not there; its claim,
  `dc`, held before).

Papers: the sentence of pass 2 under M1 ("the doors of a selected result read the note, as
before the round") is true now, with this to add: a note of `noise` is asked of the file, and
where the file holds no spectrum the rule is asked of the session's rows. The issue's Limits
line says the same.

#### N2 BUILT: a net named like a noise vector is a net

`ase::noise_plot_rows` takes the names it can hold from `ase::noise_plot_vars`, which counts
only the plots that `calc::analysis_of_plot` answers `noise` for (more than one point). THE
PROC ASKED: `calc::analysis_of_plot` (`src/calculator.tcl`), the one test by which
`calc::raw_analyses` and `ase::diff_names` read a `Plotname:` record; its literal (`noise
spectral density curves`) is the one the C reader of issue 2146 matches (`read_dataset` in
`src/save.c`). No second pattern is written. Without the Calculator's file loaded the answer
is "no spectrum held" (the rule then answers what stands below noise).

Rows (both arms; the suite writes its own file, a DC sweep's plot holding `v(inoise)` and
`v(onoise_ref)`, three points):
- `T2147-N1 (N2) A NET NAMED LIKE A NOISE VECTOR IS A NET`: for the rows `v(inoise)`, `inoise`,
  `v(onoise_ref)`, `onoise_ref` with `dc` + `noise` ticked, `ase::plot_shown_type` answers
  `dc`, held 0, a save notes `dc`. Red at the start of the pass: `{noise 1 noise}` four times.
- `T2147-N1 (N2) only the file's NOISE plots are asked (ase::noise_plot_vars)` (red only
  because the proc was not there).
Not measured on a bench (the reader's gap too).

#### N3 BUILT: the ASE-L line goes when a Direct Plot draws

It is the one call: `if {$attached} { catch {ase::ui::plot_why $key} }` before the last
`return 1` of `ase::ui::dp_finish` (where at least one signal was drawn into an attached
result; not where the traces were only queued because no result is there). Row (display)
`T2147-DP (N3) THE WORD GOES WHEN A DIRECT PLOT DRAWS`: noise alone, the second fail-safe up
in both places (read on screen), a Direct Plot of `onoise_spectrum` answers 1, and both places
are without the word. Red at the start of the pass: the session window kept `Nothing plotted:
tick a spectrum row; see the Command window`.

#### N4 rows

- `np_vnote` reads the label on screen (`<top>.wvstatus.l`, the text behind `Plot: <mode>`);
  without a display it answers `-` and the four rows that read it say so, as `np_why` does.
- `ase::ui::viewer_restore`: WRITTEN. `T2147-D (display, N4) THE RESTORE ON THAT BENCH BRINGS
  THE SWEEP BACK` (the viewer noted open by `ase::ui::viewer_snapshot`, its window closed, the
  restore answers 1 and the viewer shows `dc`). Green on the code of the start of this pass
  (pass 2 built it); red on pass 1's Tcl (`p2b/red_pass1c.txt`: `{1 1 noise}`).
- `ase::ui::reload_refuse` and `ase::ui::reload_undrawn` on a noise bench: NOT WRITTEN, a
  GAP. Each needs a curve of a row on the strip that the reload's analysis refuses (an AC run
  drawn first, then the ticks moved to a sweep beside noise, then the reload): more than a few
  lines with the row library. The closing reader measured both equal to Before (its `K1r`,
  `K3r`).

#### N5 papers and cards (nothing built)

**CONFIRM 7 (corrected): when the word goes.** Over the ASE-L window's status bar and on the
Waveforms window's row the short form stands until the next PLOT: a run that plots, the plot
button, a Direct Plot that draws. It stands through a run that fails or is stopped (read
from the two callers of `ase::ui::plot_why` with no text, `ase::ui::auto_plot` and
`ase::ui::dp_finish`; no failing or stopped run was driven). (Pass 2 wrote "until the next
run or plot".) On the viewer's row it also goes with that row's next
word and the viewer's next edit. Built and alternative as in pass 2's card.

**CONFIRM 1 (corrected).** (a) … press the plot button: its sweep is drawn; then Ctrl-R with
the keyboard in the Waveforms window: the Command window says `wviewer: reloaded <name> (dc)`.
(b) Results > `Direct Plot`, then the net `out` on the schematic: a second strip beside the
sweep. Driven through the product's procs in my rehearsals, not by hand, as pass 2 says.

Limits lines added to issue 2147: a Waveforms window closed at the press and opened by hand
after does not carry the word until the next press; a save after the ticks moved on notes what
the ticks and the file show at the save, not what the run showed; the second form's cure is
loose where a noise row is ticked and the file lacks it (the Command window's line says the
true cause); and N1's line (what a note of `noise` is asked of). The issue's sentence on when
the word goes and the spec's are corrected the same way; the rule's sentence in the issue now
says "a NOISE plot of more than one point".

#### Join (repair pass 3)

The trunk is at `ead893747` (in this copy's shared history). Measured in this pass
(`p2b/join3/`, each proc cut out of the trunk's file, this copy's, `/home/analog/g11s`'s and
`/home/analog/g11j`'s, `git merge-file`):
- The trunk holds this copy's base (`8fb040f4f`) text of `ase::ui::auto_plot`,
  `ase::ui::plot_outputs`, `ase::ui::dp_finish`, `ase::ui::reload_source`,
  `ase::ui::status_why_up` and `ase::ui::value_cell`.
- **S (`/home/analog/g11s`)** changes `ase::ui::auto_plot` (its five lines out) and
  `ase::ui::value_cell`. Mine, the trunk's and S's `ase::ui::auto_plot` merge with 0
  conflicts, this pass's lines included (the block of pass 1 and the last line of the call of
  `ase::ui::plot_unknown_words`). S's `ase::ui::value_cell` change does not touch M7's Limits
  line (the reader's reading; I do not change that proc).
- **J (`/home/analog/g11j`)** calls `ase::ui::status_why_up`, which `ase::ui::plot_why` reads;
  J does not change that proc's text, and I do not either.
- S and J change none of `ase::ui::plot_outputs`, `ase::ui::dp_finish`,
  `ase::ui::reload_source`.
- Places changed in this pass in a proc of P or G: `ase::ui::auto_plot` (inside pass 1's
  second block, one line before it, and the last line of the call named above; P's hunks and
  G's `plotfront` lines untouched), `ase::ui::plot_outputs` (pass 1's `otype` line),
  `ase::ui::reload_source` (the condition of pass 1's block), `ase::ui::dp_finish` (one line
  before the last `return 1`). The line pinned by row `P2067-1 the plot hands the line the
  analysis it reads` is untouched (suite 2067 green).
- Rows of other items: NONE turned.

#### What I ran in this pass, with the verdict lines

Every run: this copy's binary, behind the guard, niced, on a private display or none, one at a
time (`p2b/suites.sh`, `p2b/step_p3.sh`); verdict files `p2b/p3_display.txt`,
`p2b/p3_nogui.txt`, `p2b/p3_logdir.txt`.

On the code as it stands (09:53:29 to 10:06:39 by `date`): 56 runs, ALL PASS: the reader's
family of 14 suites on the display arm first, then `--nogui`, then `--logdir`; the quiz on two
arms; the stamps; the reload and overlay neighbours on the display arm (`p2b/p3_extra.txt`).

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_noise_run_plots_2147` | 64 (4 skip) | 88 | 88 |
| `test_run_keyboard_stays_2121` | 3 (1 skip) | 30 | 30 |
| `test_plot_no_row_cells_2137` | 8 (1 skip) | 22 | 22 |
| `test_tab_back_rows_rule_2138` | 2 (1 skip) | 20 | 20 |
| `test_reload_selected_gone_2139` | 14 (1 skip) | 38 | 38 |
| `test_replace_plot_step_2140` | 6 (1 skip) | 16 | 16 |
| `test_reload_row_with_no_curve_2021` | 19 (1 skip) | 63 | 63 |
| `test_wave_other_doors_no_curve_2064` | 6 (1 skip) | 50 | 50 |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |
| `test_ase_plot_outputs` | 131 | 295 | 295 |
| `test_ase_row_other_kind_cause_2067` | 8 (1 skip) | 15 | 15 |
| `test_wave_noise_log_x_2024` | 11 (1 skip) | 26 | 26 |
| `test_raw_noise_read_2146` | 163 (1 skip) | 168 | 168 |
| `test_ase_window` | 72 | 392 | 392 |
| `test_startup_quiz` | 581 | 666 | - |
| `test_ase_core` | 697 | - | - |
| `test_issue_stamp` | 102 | - | - |
| `test_wave_overlay_latest_1780` | 167 (1 skip) | 801 | - |
| `test_ase_plot_row_cure_2023` | 12 (1 skip) | 32 | - |
| `test_wave_reload_1766` | - | 43 | - |
| `test_wave_follow_at_reload_1987` | - | 36 | - |
| `test_phase_rows_plot_1986` | - | 189 | - |
| `test_ase_plot` | - | 161 | - |
| `test_calc_analysis_tokens` | - | 112 | - |
| `test_no_untitled_litter` | 21 (1 skip) | - | - |

- A `-` is an arm not run in this pass. The skip lines are the rows that need a display.
- `test_noise_run_plots_2147`: 64 / 88 / 88 (pass 2: 62 / 78 / 78).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `/home/analog/gbs15/R11/check_lists.tcl`: `hcases: 398 … dups=0`, `dcases: 354 … dups=0`,
  `quiz: complete=1 questions=384`.
- The rehearsal `t4_p3` (1366x768) and the copies of the reader's `d4.tcl`, `c4.tcl`, `c1.tcl`
  (bench) and `c5.tcl` (no display) ran to their ends on this code; the tree was unchanged
  after each.

Red on the Tcl of the start of this pass (`p2b/red_pass2.txt`, the suite as it stands bar the
restore's row, which was added after): `2 FAILED (62 passed)` without a display (the two N2
rows), `7 FAILED (81 passed)` with one (N2 two, `T2147-SX` four, `T2147-DP` one).

#### Not run, and gaps (repair pass 3)

- The full regression: never (the driver's).
- The reader's probes `c3.tcl`, `d1.tcl`, `d3.tcl`: not run again (`d1`'s state of N2 and
  `d3`'s step `P3s` are rows of the suite; `c3` is M4's two screen sizes, whose words did not
  change).
- `/home/analog/g11o`: not run; Before is the reader's logs.
- 1920x1080: not rehearsed in this pass (the row's words are pass 2's).
- N2 on a real bench (a net named `inoise` beside a noise analysis): a file of the suite's own.
- No row for `ase::ui::reload_refuse` and `ase::ui::reload_undrawn` on a noise bench (N4).
- The third place of N1 (`ase::ui::plot_outputs`' `otype` lines) has no row: its sentence is
  said only when nothing was read, which none of the five states makes.
- A result noted `noise` that is the LAST RUN, not a saved one: the same test reads it as
  noted; neither a row nor the bench holds that state.
- N3 where the Direct Plot only queues its traces (no result attached): the word stays, by the
  condition; not driven.
- Stock ngspice; the user's Windows X server; the forms by hand (as pass 2).
- Arms not run in this pass: `test_ase_core` on the display and `--logdir` (pass 2: 697 with
  a display; on `--logdir` the older red of `NT17`, `NT18`); `test_startup_quiz` on
  `--logdir`; the `--logdir` arm of every neighbour outside the family.
- Suites of pass 2's second list not run in this pass: `test_calc_eval_text`; the `--nogui`
  arm of `test_wave_reload_1766`, `test_wave_follow_at_reload_1987`,
  `test_phase_rows_plot_1986`, `test_calc_analysis_tokens`; the display arm of
  `test_no_untitled_litter`.

#### Files (`git status --short`: 17 lines before this pass, 17 after)

Changed in this pass: `src/ase.tcl`, `src/ase_window.tcl`, `src/startup_quiz_bank.tcl`,
`tests/headless/test_noise_run_plots_2147.tcl`, issue 2147, the spec paragraph, this receipt.
No new file in the tree.

## Part 3 (issue 2148)

The doors beside a noise run's plot, the limits, the look cards and the papers of the whole
item. Builder's clock: started 10:39:02 MST on 2026-12-10 (`date`), limit 110 minutes; the
last suite ended at 11:30:47, the last probe (`m7b`) at 11:38:12, and this section was last
written at 11:38:31. The guard
(`ok_to_run.sh`) made me wait 0 s (no line in any of this part's guard logs). The copy `/home/analog/g11t` stands on the trunk's
head `5b8c1a2ed` (fourteen units); nothing is committed by me.

The one-screen answer: **of the brief's part 3, everything but one door was already so after
part 2's three passes; this part measured each line on the bench with both simulators, gave
each a row, repaired the Direct Plot (the `defect` card of part 2), and found by driving it
that one sentence of part 2's papers was wrong** (the short form does not stand in both places
through a run that fails: corrected in the papers, the choice is OPEN card 3 of this part).

### Procs changed or added in this part (full names)

- NEW `ase::ui::dp_noise_words {key pf err}` (`src/ase_window.tcl`, directly behind
  `ase::ui::dp_finish`): the second half of a Direct Plot's refusal where the viewer shows
  noise and the signal is a net or a current.
- CHANGED `ase::ui::dp_finish` (issue 1780's proc, older than the round), two places: see
  `### Join (part 3)`.
- No other proc, no C, nothing in `src/ase.tcl`, `src/wave_viewer.tcl` or the Calculator.
- `src/startup_quiz_bank.tcl`: one question, `ase-noise-direct-plot-of-a-net` (topic `ASE-L
  analyses`, now six of the six that row A8 allows).
- Tests: NEW `tests/headless/test_noise_other_doors_2148.tcl`; `tests/run_regression.tcl`, one
  line in each list, after `"headless/test_noise_run_plots_2147"`.
- Papers: NEW issue file `doc/claude/issues/2148-…md`; three passages of issue 2147's file
  corrected; `doc/claude/specs/ase_l.md` ("Which analysis a finished run plots").

### The brief's part 3, line by line

| the brief's line | state | where it is seen |
|---|---|---|
| the plot button and Ctrl-R draw the same, rows across the states | ALREADY SO (pass 2, ruling M2) | rows `T2148-B` (five states; on the display the real viewer and a real Ctrl-R); bench steps S1 to S6 of `m1` |
| Results > `Select…` lists the last run of a noise bench as what a plot of it shows (`ase::ui::rsel_rows`) | ALREADY SO | row `T2148-B (display)` reads the list in each state; bench: `(noise)`, `(dc)`, `(ac)` |
| a saved result of a noise run | ALREADY SO (pass 2, ruling M1) | rows `T2148-S`; bench step S7 |
| limits: noise beside the operating point | ALREADY SO, and a Limits line | rows `T2148-B`; bench S4, S5 |
| limits: noise beside AC | LEFT with a Limits line and OPEN card 5 | bench `m3`: the row's sentence, the list offers `(ac)` only, AC unticked and the plot button draws the spectrum with no new run |
| limits: a campaign | MEASURED once, a Limits line: a campaign and Re-run Point do not plot; the Waveforms window is left | bench `m4b`: two temperatures, noise alone, `status done` twice, the viewer the same before and after; the word's ASE-L line goes at the campaign's start |
| two noise analyses in one bench | LEFT with a Limits line and OPEN card 4 (what the user sees, and that it fails safe) | bench step TWO of `m1` |
| the Tip of the day question | BUILT | `ase-noise-direct-plot-of-a-net`; `test_startup_quiz` `ALL PASS (615 checks)` on `--nogui`, `(700 checks)` on the display and `--logdir` arms |
| the papers of the whole item | BUILT | issue 2148's file, the spec, issue 2147 corrected; `issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` |
| part 2's `defect` card (a Direct Plot of a net) | BUILT (repaired) | rows `T2148-DP`; bench steps D1, D2 of `m2` |

The gaps the last pass named:

| gap | state |
|---|---|
| no row holds `ase::ui::reload_refuse` or `ase::ui::reload_undrawn` on a noise bench | BUILT (rows only; both were already so): `ase::ui::reload_refuse`: row `T2148-R`, with a control (the rule renamed away turns the answer); `ase::ui::reload_undrawn`: row `T2148-U` (the sweep drawn, the last run picked as noise, Ctrl-R: `ase: no curve for 'o' (v(out)): the result in view does not hold the row's signal…`; the bench's step LAST of `m1` says the same of `out` and `minus`). Row U has no control of its own: it pins, it proves no repair |
| a result noted `noise` that is the LAST RUN | ALREADY SO: rows `T2148-N`; bench step LAST of `m1` |
| a Direct Plot that only queues its traces | measured, row `T2148-G A DIRECT PLOT THAT ONLY QUEUES …`: it draws nothing, the ASE-L line stays, the Waveforms window's row drops the word (the queued trace is an edit of the viewer). A Limits line |
| CONFIRM 7's "the word stands through a run that fails or is stopped" (read, not driven) | DRIVEN, and it is NOT so for the ASE-L line: see below. A stopped run was not driven |
| ruling N2 on a real bench | DRIVEN (`m2`, step N2): the label of the net MINUS (instance `l1`) set to `INOISE` in memory, a row `inoise` ticked, a DC sweep beside noise: the sweep is drawn with `out inoise` on it, the run, the plot button and Ctrl-R the same |
| stock ngspice 45.2 beside the user's build for every bench step | DONE: `m1` and `m2` each ran whole with both; the compared lines are the same |
| 1920x1080 beside 1366x768 | DONE for `m2` (the look steps, the Direct Plot, N2): the same lines at both sizes; pictures at both |

**The sentence of part 2 that was wrong.** Pass 3 wrote (CONFIRM 7, issue 2147, the spec) that
the short form "stands through a run that fails or is stopped" in both its places, from reading
the two callers of `ase::ui::plot_why`. Driven on the bench (`m1`, step FAIL: the second
fail-safe up in both places, then a run whose noise analysis names a source the bench does not
hold): the line over the ASE-L window's status bar is GONE and the Waveforms window's row
still carries the word. The cause is older than the round: `ase::ui::set_status` takes any
line over the status bar down at every status word (issue 1933's rule), so the line goes at
the next run's START. Nothing is changed in the code (two sensible behaviours: OPEN card 3);
issue 2147's paragraph, the spec's and CONFIRM 7 are corrected, and rows `T2148-G` pin what is
measured.

### The defect card's repair, red before and green after

(The words of the line, the rows' names and the counts of this section are those of the first
cut; `### Repair pass (part 3)` below changed them.)

The card (pass 2): with a spectrum's row ticked on a bench with a DC sweep beside noise, a
Direct Plot of a net is refused in the Calculator's words alone.

Built, the narrower reading: the Direct Plot is still refused and the viewer is left as it
was; the line now ends with issue 2067's kept sentence, word for word:

`ase: cannot plot 'out': unknown token 'out' (not an operator/function, number or raw
variable); 'out' is not in a noise result, which holds noise spectra and no nets or currents:
the row needs a result of another analysis in view (select a result of another analysis in
Results > Select… and press ~)`

`ase::ui::dp_noise_words` asks `ase::ui::plot_unknown_vars` and `ase::ui::plot_unknown_words`
(the procs every other door asks, with `saved` 1 so that the answer is the kept sentence and
not one of part 2's two wordings for the run's own result) and adds the half only where the
answer is that sentence. `ase::ui::dp_finish` asks it only where the analysis it read is
noise.

**A fault on the repair's own road, found by its row and repaired**: the cure the sentence
names could not be followed. With a saved sweep selected (its file holds the spectra too) and
the spectrum's row still ticked, the Direct Plot read the result as noise again and refused
the net again. One condition in `ase::ui::dp_finish`'s block for a noted result now follows
the note where the session's analysis is noise too (CONFIRM 8).

Rows, on this copy's binary with the Tcl of the trunk (`XSCHEM_SHAREDIR`, display arm,
`/home/analog/gbs15/R11/T/p3/red_trunk.txt`): `2 FAILED (17 passed)`:
- `T2148-DP A DIRECT PLOT OF A NET WHERE THE VIEWER SHOWS NOISE IS TOLD THE TRUE CAUSE AND ITS
  CURE …`: RED, it said `unknown token` alone.
- `T2148-DP THE CURE FOLLOWED …`: RED, `{dc 1 0 noise 0 1}` (selected as `dc`, answer 0, the
  viewer on noise, one refusal).
With this part: `ALL PASS (21 checks)` on the display and `--logdir` arms (19 before group
`T2148-U` was added, after the red run), `ALL PASS (1 checks)` and two `skip:` lines on
`--nogui` (`skip: T2148-B (display) needs a display (Ctrl-R in the real viewer and the list of
Results > Select)` and `skip: T2148-S, T2148-N, T2148-DP, T2148-G, T2148-R, T2148-U need a
display (the real viewer: a saved and a noted result, a Direct Plot, the status row, a
reload)`). The 17 rows that were green on the trunk, and the two of group U, pin what was
already so; they prove no repair.

Not built, written as OPEN cards 1 and 2: a wording of its own for a picked signal (the kept
sentence says "the row"), and drawing the net by bringing the viewer to the run's sweep.

### What changed that nobody asked for (the trunk against now)

- A Direct Plot with a result selected in Results > `Select…` that is noted as another
  analysis than noise, where the one rule answers noise for it (its file holds spectra and a
  spectrum's row is ticked): read as noted now, as noise on the trunk. By the code before the round (read, not run there)
  noise had no place in the order, so the session's analysis was never noise at this block. Nothing else follows a note
  differently: the run's plot, the plot button, Ctrl-R and the Select form are not touched.
- The refusal line of a Direct Plot is longer by one clause where the analysis read is noise
  and the signal is a net or a current. A noise name that the result lacks, and every refusal
  where another analysis is read, say what they said (rows `T2148-DP`, and the suites of
  issue 1780 and of the family below).

### The bench in the user's form (part 3)

`/home/analog/gbs15/R11/T/p3/start.sh` (my copy of the closing reader's): the start line on a
scratch copy of the workarea in a throwaway HOME that is a copy of the user's settings, a
private Xvfb under openbox, through `tests/headless/gated_xschem.sh`; `STOCK=1` names
`/usr/bin/ngspice` (45.2) in that HOME's simulator list. The sheet of the tree is never saved
(`autosave files in the TREE: []` after every run).

- `m1.tcl` (the code BEFORE this part; the user's build and stock; 1366x768; logs
  `p3/logs/m1_user.txt`, `m1_stock.txt`, 481 lines each, the compared lines equal): steps S1 to
  S7, LAST, TWO, FAIL. What is in the table above.
- `m2.tcl` (AFTER the repair; the user's build at 1366x768 and 1920x1080, stock at 1366x768;
  logs `m2_user.txt`, `m2_big.txt`, `m2_stock.txt`, 280 lines each to `END`, the eleven compared
  lines equal in all three): the noise analysis TYPED in Analyses > `Choose…` (step S1); L1
  the spectra; L2 and L3 the two short forms in both places; D1 the Direct Plot of `v(out)` and
  of `out` (answer 0, the viewer the same before and after, the line above); D2 the cure
  followed (the saved sweep `p3_dc` selected, the Direct Plot answers 1, `v(out)` on a strip of
  its own against the sweep, the spectrum's strip left with no curve and the two lines of
  issue 2148's Limits); N2 and N2b.
- `m3.tcl` (the user's build, 1366x768, `m3_user.txt`): a spectrum's row beside AC is told `…
  'onoise_spectrum' is a vector of a noise result and the viewer shows an AC analysis: the row
  needs a noise result in view (select a noise result in Results > Select… and press ~)`;
  Results > `Select…` lists `test_ac_ase.raw (ac)` and nothing else for the last run; AC
  unticked and the plot button pressed, with no run: the spectrum is drawn, the list says
  `test_ac_ase.raw (noise)`, Ctrl-R the same.
- `m4.tcl`, `m4b.tcl` (the user's build, 1366x768; one bounded attempt and its repeat): a
  campaign of two temperatures through the session's state (`sweep {enabled 1 axes {{kind temp
  values {27 85}}}}`), the Campaign form opened by `ase::ui::campaign_dialog`, the run by
  `ase::ui::camp_run`, Re-run Point by `ase::ui::campres_rerun` on the first row of Campaign
  Results. `m4`: refused, `ase: this bench names no run directory, so a campaign would build
  its shards in the directory every other cell shares: set one in Setup > Run Directory…` (the
  bench's state as loaded names none; the refusal's line took the short form's place over the
  ASE-L status bar). `m4b` (a run directory named through the state): `status done`, two
  points; the Waveforms window THE SAME before and after the campaign and after Re-run Point
  (`status done idx 0 exit 0`); with the short form up before, the ASE-L line is gone after
  the campaign and the Waveforms window's row still says `Nothing plotted: tick a spectrum
  row; see the Command window` after both.
- `m5.tcl`, then `m6.tcl` (the user's build; `m6` at 1366x768 and at 1920x1080, the same
  lines at both): THE THREE LOOK CARDS AS TYPED, forms included. LOOK A: the noise form, `op`,
  `ac` and `tran` unticked in Analyses > `Choose…`, the two spectrum rows through the strip's
  button `-->` (form `Add Output`: `Expression`, `Plot`, `OK`), the run: the two spectra on one
  strip, X `0 .. 6` logarithmic, 61 points. LOOK B: a click on the Plot box of each spectrum
  row in the Outputs pane, the run: the short form `… tick a spectrum row …` in both places,
  the spectra still on the strip. LOOK C: the tf form, `Enable` of `noise` unticked, the run:
  `… no waveform to draw …` in both places.
- `m7.tcl`, `m7b.tcl` (three bounded attempts, 1366x768 and 1920x1080): THE DIRECT PLOT BY
  HAND WAS NOT ACHIEVED. Results > `Direct Plot` put the mode up (`ase: Direct Plot — click
  wires/net labels for voltage traces … ESC plots`) and Esc ended it (`ase: Direct Plot —
  nothing picked, nothing plotted; the Waveform Viewer is left as it is (click a net and press
  ESC to plot it)`), both by hand; but my click did not land on the net: the reader's helper
  clicks a label several times (a second click on a picked net takes it back), and my single
  click at the middle of the label `l2` said `nothing to queue there — click a wire or a net
  label …`. So "click the net" is the one gesture of CONFIRM 8 and OPEN 9 that no probe of mine
  made; what follows it (`ase::ui::dp_finish` with the picked signal) is what `m2` and rows
  `T2148-DP` drive, and the pick itself is fenced by the display-only pick-mode suites above.
- Driven through the product's procs, NOT by hand (every probe but `m5` and `m6`): the Outputs rows (the session's state), the
  other analyses' ticks (the state), the save (`ase::saved_save`), the select
  (`ase::ui::rsel_arm`, `ase::ui::rsel_commit`), the Direct Plot (`ase::ui::dp_finish` with the
  signal, not Results > `Direct Plot` and a click on the sheet). Typed as the user does: the
  start line, Tools > `Launch ASE-L`, Session > `Load State`, the noise form, Simulation >
  `Netlist and Run`, the plot button's command, Ctrl-R as a key in the Waveforms window.
- Pictures, `/home/analog/gbs15/R11/T/p3/shots/`: `m2_user_*.png` (1366x768), `m2_big_*.png`
  (1920x1080), `m2_stock_*.png`: `L1_spectra`, `L2_tick_a_spectrum_row_asel`,
  `L2_tick_a_spectrum_row_viewer`, `L3_no_waveform_asel`, `L3_no_waveform_viewer`,
  `D1_direct_plot_refused`, `D2_cure_followed`; and `m6_user_*.png`, `m6_big_*.png`:
  `LA_typed_spectra`, `LB_typed_asel`, `LB_typed_viewer`, `LC_typed_asel`, `LC_typed_viewer`. I
  looked at five (L1 and L2 at 1366x768, D2 at 1366x768, L3 and `LB_typed_asel` at 1920x1080):
  they show what the cards say.

### The search of COMMON.md point 76

`/usr/bin/grep -rli` under `doc/claude/issues` for: a Direct Plot beside noise (no file); two
noise analyses (issue 2147's own file only); `Nothing plotted` (issue 2147's; issues 0477,
0479, 0483 about cursors and 1912 about Direct Plot's pick mode, not this question); noise with a campaign or
Re-run Point (issues 1469, 1920, 1933: seeds, the default simulator, a netlist; not this
question); a saved noise result (issue 2147's only). `bash tests/headless/owed.sh show` (read
only, 4613 lines): the entries that name noise are the form labels of stages 6d, 8 and 13 and
`rule 1432`; none asks what a Direct Plot does over a noise result or when the short form
goes. One ruling bears on OPEN card 2: issue 1780, choice 5, ruled 2026-11-26 (a Direct Plot
leaves the waveforms on their run), which is why the net is refused and not drawn by moving
the viewer.

### Join (part 3)

Places changed in a proc that is not this item's:

- `ase::ui::dp_finish` (issue 1780's; P's receipt names it once, among the doors that load
  through `wviewer::attach_raw`; nothing of P's, S's or G's lines in it is touched):
  1. in its block for a noted result, the condition `if {$nt_ in $holds_ && $sim_t ni
     $holds_}` became `if {$nt_ in $holds_ && ($sim_t ni $holds_ || $sim_t eq {noise})}`, with
     a comment above it;
  2. in its loop over the refused signals, three lines before the `::ase::echo` of `ase:
     cannot plot …`: `set nz2148 {}`, the call of `ase::ui::dp_noise_words` under `catch` where
     `$sim_t eq {noise}`, and `$nz2148` put between `$err` and `$from` in the echoed line.
  The line a quiz proof of another unit pins there (`lassign [ase::ui::plot_picked_as $key
  [ase::plot_sim_type $st]] pf sim_t`) is as it was.
- Nothing in `ase::ui::auto_plot`, `ase::ui::value_cell`, `ase::ui::plot_legend_name`,
  `calc::meas_eval` (S), `ase::ui::run_for_window` (G part 2), `wviewer::reload` or the Value
  cells (P).

Meetings with the units not in this copy (read only, `git diff` in their copies):

- J (`/home/analog/g11j`, one commit over the trunk; reads `ase::ui::status_why_up`, takes a
  notice down when a netlist is written): the short form of this item is a line over the same
  status bar. This part changes nothing there. If OPEN card 3 is taken (the word goes at the
  next run's start), its one line is in `ase::ui::set_status` and must be read against J's.
- M (`/home/analog/g11m`) and K (`/home/analog/g11k`) change `src/ase_window.tcl` in the
  campaign-results and the save and load forms' procs; none is `ase::ui::dp_finish` or a proc
  of this item. R (`/home/analog/g11r`) changes `src/wave_viewer.tcl`
  (`wviewer::axes_dialog`, `wviewer::add_trace_dialog`, `wviewer::searchbar_forget` by its
  hunks' headers): no hunk names `wviewer::status_note` or the status row this item writes;
  not run together.
- The quiz bank: all four add questions; none adds to `ASE-L analyses`, which this part
  fills (six of six). A later question in that topic reddens row A8.
- `tests/run_regression.tcl`: my line stands after `"headless/test_noise_run_plots_2147"` in
  both lists; `check_lists.tcl`: `terminators: 2`, `hcases: 424 entries … dups=0`, `dcases: 386
  entries … dups=0`, `quiz: complete=1 questions=418`.

### Decisions that are the user's

They are the OPEN cards of the list at the end of this receipt (`## Decisions that are the
user's`): five new ones from this part, none built, each with a recommendation. One choice I
had to make to build the repair at all is CONFIRM 8.

The numbers: this section and issue 2148's file name the choices by the issue's "Open" list;
in the list at the end they are OPEN 9 (the issue's Open 1), OPEN 10 (Open 2), OPEN 12 (Open
3), OPEN 13 (Open 4), OPEN 11 (Open 5) and CONFIRM 8 (Open 6).

### What I ran in this part, with the verdict lines

Every start behind `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3 …`, one
at a time (a queue, `p3/queue.sh`), `env -u DISPLAY AUDIT_DISPLAY=private`, through
`tests/headless/run_suites.sh [--nogui|--logdir]`. Verdict files under
`/home/analog/gbs15/R11/T/p3/runs/`, logs under `/home/analog/gbs15/R11/T/p2b/logs/t3*_…`.

One queue: the `--nogui` arm of the family and its neighbours (41 suites, 10:58:12 to
10:59:00); the new suite on `--logdir` and the display; the probes `m2` (three), `m3`; the
display arm (37 suites, 11:05:53 to 11:14:39); the `--logdir` arm (24, to 11:21:40); the fences
(10 runs, to 11:25:54); `m4`; the new suite again on three arms after group `T2148-U` was added
(11:26:41); `m4b`, `m5`; after the last edit of the issue files `test_issue_stamp` and
`test_startup_quiz` on `--nogui` again (11:30:23); then the seven display-only suites of the
pick modes that name `ase::ui::dp_finish` (11:30:47); then, one at a time in the foreground,
the probes `m6` (two sizes), `m7`, `m7b` (two sizes), to 11:38:12. 126 runs of 53 suites (the new suite
twice on each arm, `test_issue_stamp` and `test_startup_quiz` twice on `--nogui`), every
verdict `ALL PASS`; a cell is the check count, `-` is an arm not
run:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_noise_other_doors_2148` | 1 (2 skip) | 21 | 21 |
| `test_noise_run_plots_2147` | 64 (4 skip) | 88 | 88 |
| `test_wave_noise_log_x_2024` | 11 (1 skip) | 26 | 26 |
| `test_wave_one_point_said_2065` | 3 (1 skip) | 8 | 8 |
| `test_ase_row_other_kind_cause_2067` | 8 (1 skip) | 15 | 15 |
| `test_ase_plot_row_cure_2023` | 12 (1 skip) | 32 | 32 |
| `test_wave_other_doors_no_curve_2064` | 6 (1 skip) | 50 | 50 |
| `test_unit_own_strip_2071` | 31 (1 skip) | 43 | 43 |
| `test_phase_own_strip_2022` | 24 (1 skip) | 45 | 45 |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |
| `test_wave_follow_at_reload_1987` | 5 (1 skip) | 36 | 36 |
| `test_reload_row_with_no_curve_2021` | 19 (1 skip) | 63 | 63 |
| `test_ase_trnoise_1466` | 91 | - | 91 |
| `test_ase_trnoise_gui_1467` | 19 | 65 | 65 |
| `test_wave_expr_reattach_1734` | 35 (9 skip) | 76 | 76 |
| `test_wave_overlay_latest_1780` | 167 (1 skip) | 801 | 801 |
| `test_ase_plot_outputs` | 131 | 295 | 295 |
| `test_ase_plot` | 31 | - | - |
| `test_plot_no_row_cells_2137` | 8 (1 skip) | 22 | 22 |
| `test_tab_back_rows_rule_2138` | 2 (1 skip) | 20 | 20 |
| `test_reload_selected_gone_2139` | 14 (1 skip) | 38 | 38 |
| `test_replace_plot_step_2140` | 6 (1 skip) | 16 | 16 |
| `test_run_keyboard_stays_2121` | 3 (1 skip) | 30 | 30 |
| `test_raw_noise_read_2146` | 163 (1 skip) | 168 | 168 |
| `test_wave_reload_1766` | 8 (1 skip) | 43 | 43 |
| `test_wave_undo_row_rule_2086` | 4 (1 skip) | 51 | - |
| `test_wave_made_strip_x_2027` | 9 (1 skip) | 22 | - |
| `test_wave_undo_view_1781` | 8 (1 skip) | 50 | - |
| `test_ase_terminal_pick_1724` | 272 | 272 | - |
| `test_ase_replace_keeps_1765` | 78 (1 skip) | 274 | - |
| `test_ase_window` | 72 | 392 | 392 |
| `test_phase_rows_plot_1986` | 189 | 189 | - |
| `test_calc_analysis_tokens` | 107 | 112 | - |
| `test_ase_current_repair` | 51 | 54 | - |
| `test_ase_cosim` | 342 (1 skip) | 342 (1 skip) | - |
| `test_wave_modes` | 212 | 489 | - |
| `test_wave_clear_all` | 3 | 76 | - |
| `test_wave_grid` | 520 | 774 | - |
| `test_wave_crossdb_trace` | 56 | - | - |
| `test_pin_marker_1724` | 81 (1 skip) | 151 | - |
| `test_sod_rect_toggle_1907` | 23 (13 skip) | 36 | - |
| `test_issue_stamp` | 102 | 102 | - |
| `test_home_isolation` | 123 | - | - |
| `test_startup_quiz` | 615 | 700 | 700 |
| `test_registered_banner_1626` | 10 | 10 | - |
| `test_no_untitled_litter` | 21 (1 skip) | 21 (1 skip) | - |
| `test_ase_log_seam_0207` | - | 49 | - |
| `test_cmdmode_descend_0201` | - | 130 | - |
| `test_select_label_text_1904` | - | 12 | - |
| `test_sod_colours_1906` | - | 47 | - |
| `test_sod_pick_no_select_0204` | - | 75 | - |
| `test_sod_rect_1902` | - | 52 | - |
| `test_sod_take_back_1903` | - | 35 | - |

- The brief's family is the first fifteen rows, all three arms (`test_ase_trnoise_1466` is in
  `hcases` only: no display arm). The rest are the suites a `/usr/bin/grep` of `tests/headless`
  finds for `dp_finish` or the Direct Plot's sentence (COMMON point 68), the neighbours part
  2's passes ran, and the fences of COMMON point 15.
- `skip:` lines, read: on `--nogui` 27 of the 41 runs print them, 51 lines, each a group that
  needs a display (the new suite's two are quoted above); on the display arm one line in 37
  runs, `skip: REF12 -- no ~/.xschem/simulations/counter.vcd (run the mixed-signal sim first),
  so the row did not run`; on `--logdir` none in 24; `test_no_untitled_litter` prints `skip: G1
  no registered case left an autosave file in the startup directory -- not started by
  tests/run_regression.tcl` on both its arms. The seven display-only pick-mode suites answer
  `SKIP (needs Tk/X …)` on `--nogui` (`runs/extra.txt`), as they are written to.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (twice: after the
  issue file was written and after its last edit). `tclsh /home/analog/gbs15/R11/check_lists.tcl
  /home/analog/g11t`: `terminators: 2 (want 2)`, `hcases: 424 entries … dups=0`, `dcases: 386
  entries … dups=0`, `quiz: complete=1 questions=418`.
- Before the queue, in this part: the new suite on `--nogui` and the display twice
  (`p3/q1.txt`: `2 FAILED (17 passed)` on the display, the fault on the repair's road and the
  queued Direct Plot's row; `p3/q2.txt`: `ALL PASS (19 checks)`), and once on the trunk's Tcl.

### Red on the trunk's Tcl

`test_noise_other_doors_2148`, display arm, this copy's binary with `XSCHEM_SHAREDIR` naming
a copy of `src` whose `ase_window.tcl` is the trunk's: `2 FAILED (17 passed)`, the two
`T2148-DP` rows named above (`/home/analog/gbs15/R11/T/p3/red_trunk.txt`). Nothing else was
run on the trunk's Tcl: the other suites hold no row of this part.

### Not run, and gaps (part 3)

- The full regression (not a builder's to run). No build: no C is changed; the binary is the
  one the driver built at 10:38.
- The `--logdir` arm for sixteen of the neighbours (they ran on `--nogui` and the display);
  the display arm for the suites that are in `hcases` only.
- On the trunk's Tcl only the new suite (display arm). Nothing on the code before the round
  (`/home/analog/g11o`) in this part.
- Stock ngspice 45.2: `m1` and `m2` ran whole with both simulators; `m3`, `m4`, `m4b`, `m5`
  with the user's build only. 1920x1080: `m2` and `m6`.
- NOT driven by hand: the click on a net in Direct Plot's mode (three attempts missed the net;
  the probes call `ase::ui::dp_finish` with the signal), Results > `Save…` and `Select…` (their procs), the
  Campaign form (the state and `ase::ui::camp_run`), the form's own list of Results > `Select…`
  (read from `ase::ui::rsel_rows`). The three LOOK cards are the cards whose steps were typed
  whole (`m6`).
- A run that is STOPPED with the short form up (a run that fails was driven); corners and
  Monte Carlo in a campaign; two noise analyses made any other way than through the state.
- The user's own Windows X server: every picture is from a private Xvfb under openbox.
- The units not in this copy (J, M, K, R) were read (`git diff`), not run together with it.
- Gaps of the rows: group `T2148-U` and the seventeen rows that were green on the trunk have no
  red run of their own (they pin what was already so); `T2148-R`'s control takes
  `ase::plot_state_shown` away for both `ase::ui::reload_refuse` and `ase::ui::reload_undrawn`,
  so it does not tell which of the two spoke; "read as noted before the round" (What changed
  that nobody asked for) is read from the code, not run on `/home/analog/g11o`.

### Files of this part (`git status --short`: 0 lines at its start, 9 lines now)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2147-a-noise-run-of-ase-l-plots-its-spectra-and-where-a-run-has-no-waveform-it-leaves-the-viewer-and-says-one-sentence.md
 M doc/claude/left_1915_batch/receipts/R11-T-fix.md
 M doc/claude/specs/ase_l.md
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2148-beside-a-noise-runs-plot-the-plot-button-ctrl-r-select-and-a-saved-result-draw-the-same-and-a-direct-plot-of-a-net-is-told-why.md
?? tests/headless/test_noise_other_doors_2148.tcl
```

My folder: `/home/analog/gbs15/R11/T/p3/` (`start.sh`, `queue.sh`, `m1.tcl`, `m2.tcl`,
`m3.tcl`, `m4.tcl`, `m4b.tcl`, `m5.tcl`, `m6.tcl`, `m7.tcl`, `m7b.tcl`, `logs/`, `shots/`, `runs/`, `out/`, `red_trunk.txt`, `q1.txt`, `q2.txt`); the copy
of `src` with the trunk's Tcl that the red run used is removed.

### Repair pass (part 3)

Rulings `/home/analog/gbs15/R11/rulings11_T3.md` (R1 to R5) on the second reading
`/home/analog/gbs15/driver/verify11_T3.md`. Builder's clock: 14:00:04 MST on 2026-12-10 to
14:20:22 (`date`), limit 40 minutes. The guard made me wait 0 s. Nothing is committed. Where
this section and the part-3 section above differ, this section holds (the words of a Direct
Plot's line, the suite's counts, the cards).

#### Procs changed or added in this pass (full names)

- CHANGED `ase::ui::dp_noise_words`: now `{key pf err look}`; it asks
  `ase::ui::plot_unknown_words` with the look's `from` and `own`, and appends `; then make the
  Direct Plot again` where the answer is issue 2067's kept sentence.
- NEW `ase::ui::dp_noise_look {key pf raw}`: the result's vectors
  (`ase::ui::plot_unknown_vars`) and `own`, read once for one Direct Plot.
- CHANGED `ase::ui::dp_finish`: its refusal loop reads the look once (`look2148`) and hands
  it, with the file it read (`$rf`), to the two procs above.
- CHANGED `ase::ui::plot_unknown_words` (issue 2067's proc; `own` is part 2's): a third word
  of `own`, `dp`, and one `if {$dp2148} { return … }` line above each of part 2's two returns
  for the run's own result. Its three older returns are byte for byte as they were.
- `src/startup_quiz_bank.tcl`: the question's `why` and `proof` (R4).
- `tests/headless/test_noise_other_doors_2148.tcl`: group `T2148-DP` rewritten, group
  `T2148-DA` new, one row of `T2148-G` renamed.

#### R1 BUILT as ruled: the line names a cure that can be followed

The new words, whole (after the Calculator's `ase: cannot plot '<net>': unknown token '<net>'
(not an operator/function, number or raw variable); `):

- the run's own noise result, a DC sweep ticked beside noise: `'<net>' is not in a noise
  result, which holds noise spectra and no nets or currents: the DC sweep ticked beside noise
  is shown when no row that names a noise spectrum is ticked Plot (untick the Plot of those
  rows and run); then make the Direct Plot again`
- the run's own noise result, no DC sweep: `'<net>' is not in a noise result, which holds
  noise spectra and no nets or currents: tick AC or a transient beside noise and run (the run
  then shows that analysis); then make the Direct Plot again`
- a result selected in Results > `Select…` or picked by path: `'<net>' is not in a noise
  result, which holds noise spectra and no nets or currents: the row needs a result of another
  analysis in view (select a result of another analysis in Results > Select… and press ~);
  then make the Direct Plot again` (the kept sentence word for word, then four words).

Which way, and why: `ase::ui::plot_unknown_words` is asked with ONE MORE WORD of its last
argument (`own` = `{noise <the analysis below> dp}`), not a second proc with copies: the cause
half and the two cures stay beside the row's own sentences, so a later change of one is seen
beside the other, and the choice between them stays where it was (`$own eq {noise} && $from eq
{}`, `$below eq {dc}`). `own` is taken as `ase::ui::auto_plot` takes it (`ase::ui::plot_shown`
of the session's state and the file read: `{noise <below>}` where the session's plot shows
noise), with two differences that the ruling names: the look's `from` empties it for a saved
result in view or a picked file, and the last run picked again in Results > `Select…` (noted
`noise`) is the run's own result here (the run's plot hands a noted result the kept sentence;
at a Direct Plot the ruling asks the run's own cure for `Last run`). The two sentences the
user kept in issue 2067 are untouched in the source and in every state they were said before
the round: `test_ase_row_other_kind_cause_2067` (row `P2067-1`) green on three arms, `SAY67`
of this suite unchanged.

Rows, each FOLLOWING its cure on the fixture (display and `--logdir` arms):

| row | on the Tcl before this pass | now |
|---|---|---|
| `T2148-DP A DIRECT PLOT OF A NET OVER THE RUN'S OWN NOISE RESULT, A DC SWEEP TICKED BESIDE NOISE, IS TOLD THE TRUE CAUSE AND A CURE THAT CAN BE FOLLOWED …` (three signals, the lines whole) | RED (the kept sentence) | green |
| `T2148-DP THE CURE FOLLOWED (the run's own result, a DC sweep beside noise)`: the spectrum's Plot unticked, a run, the Direct Plot again: answer 1, the viewer on the sweep, `v(out)` on a strip | green (the cure worked; the line did not name it) | green |
| `T2148-DP A SELECTED RESULT NOTED AS ANOTHER ANALYSIS IS READ AS NOTED AT A DIRECT PLOT …` (CONFIRM 8; the first cut's `THE CURE FOLLOWED`, renamed for what it proves) | green (RED on the trunk's Tcl) | green |
| `T2148-DP OVER A RESULT SELECTED IN RESULTS > SELECT THE KEPT SENTENCE OF ISSUE 2067 IS SAID WORD FOR WORD, and after it, at a Direct Plot only, …` (a saved noise result under a session that plots AC) | RED (no `; then make the Direct Plot again`) | green |
| `T2148-DP THE KEPT CURE FOLLOWED AS TYPED`: the saved sweep selected, `~` (the picked net is NOT on a strip after it), the Direct Plot again: answer 1 | green | green |
| `T2148-DA A DIRECT PLOT OF A NET OVER THE RUN'S OWN NOISE RESULT, NOISE ALONE, is told to tick AC or a transient …` | RED (the kept sentence) | green |
| `T2148-DA THE CURE FOLLOWED (noise alone)`: AC ticked beside noise, a run, the Direct Plot again: answer 1, the viewer on AC | green | green |

On the Tcl before this pass (`/home/analog/gbs15/R11/T/p4/src_pre` through `XSCHEM_SHAREDIR`,
display arm, `p4/red_pre.txt`): `3 FAILED (24 passed)`, the three rows marked RED. The rows
that follow a cure are green there, as they must be: the product did the same; the line did
not say it. My first run of the rewritten suite had one red of the suite's own making (`THE
KEPT CURE FOLLOWED AS TYPED` read `v(in)` on a strip after `~`: an earlier Direct Plot of the
same net was kept and drawn again); the earlier step now picks `v(out)`.

A file picked by path carries two cures in one line (the kept sentence with its four words,
then the older `…: select Last run in Results > Select to plot from the session`): a Limits
line in issue 2148.

#### A red I made in this pass, and its repair

`test_ase_saved_results_1705`, row `SVR-D1`, `1 FAILED` on both its arms: my first
`ase::ui::dp_noise_look` named `ase::last_rawfile` and is in no class of that suite's list
(COMMON point 15). Repaired in the proc, not in the list: the caller hands it the file it read
(`$rf` of `ase::ui::dp_finish`), so the proc names no file of a run directory. After it:
`ALL PASS (79 checks)` `--nogui`, `(92 checks)` display.

#### R2 papers (nothing built)

CONFIRM 8 says that the widened condition reaches the last run noted `(dc)` (the net is drawn
from the last run's own sweep) with the reader's figures; OPEN 10's "Now" is made true; issue
2148's "What it does now" 2 and its Open 2 and 6 say the same.

#### R3 the cards as typed

CONFIRM 8's steps add the row they tick; every "click the net (a wire or its label)" reads
"click a wire of the net `out`". Rehearsed once as typed at 1366x768 with the main window sized
to the screen (`/home/analog/gbs15/R11/T/p4/h1.tcl`: the reader's `b3.tcl` by-hand steps copied
into my folder; log `p4/logs/h1_user.txt`, 259 lines to `END`, the user's ngspice): the noise
form typed, `op`, `ac`, `tran` unticked in the form, the row `onoise_spectrum` through `-->`,
its Plot box clicked in the Outputs pane, the runs, and the Direct Plot BY HAND (Results >
`Direct Plot`, one click on the middle of wire 8 of the net OUT: `queued trace 'v(out)'`, Esc):
- H1 (CONFIRM 9 a): `ase: Direct Plot — 1 trace(s) queued`, then the line with the DC sweep's
  cure, whole; the viewer the same before and after.
- H1c (its cure as the line says it): the Plot box unticked, a run (the sweep), the Direct Plot
  by hand again: `v(out)` on a strip of its own, X `0.85 .. 0.95`.
- H2 (CONFIRM 8): the Plot box ticked, a run (the spectrum), `p3_dc` selected, the Direct Plot
  by hand: `v(out)` drawn against the sweep, the spectrum's strip with no curve and its two
  lines.
- H3 (OPEN 9): the session set to AC alone, the saved noise result `p3_nz` selected, the Direct
  Plot by hand: the kept sentence and `; then make the Direct Plot again`; then `p3_dc`
  selected, `~`, the Direct Plot by hand: drawn. On the bench the picked net was already on a
  strip from H1c and H2, so "`~` does not draw the picked net" is seen in the suite's row only.
Through the product's procs, not by hand: the dc analysis (the session's state), Results >
`Save…` and `Select…`. Pictures: `p4/shots/h1_user_H1_own_refused.png`,
`h1_user_H1c_own_cure_followed.png`, `h1_user_H2_noted_sweep.png`,
`h1_user_H3c_kept_cure_followed.png` (not looked at by me in this pass: the lines above are
read from the widgets).

#### R4 rows, the quiz, one read

- Row `T2148-G ...and where the results file is still the one that plotted nothing (the
  failure here is one the suite makes: no simulator ran and nothing was written), the next
  press of the plot button puts it over the session's status bar again; after a REAL failed
  run the press says `simulation failed` and puts nothing back`: the name says what it proves
  (the reader's b2 `FAILBp` is the bench's truth; not driven again by me).
- The quiz question's `proof` pins the widened condition of `ase::ui::dp_finish` (`if {$nt_ in
  $holds_ && ($sim_t ni $holds_ || $sim_t eq {noise})} { set sim_t $nt_ }`), the call with
  `$look2148`, `ase::ui::dp_noise_look` and the `append` of the four words; it no longer pins
  issue 2067's sentence. Its `why` says the cures as built (372 characters).
- One read: `ase::ui::dp_finish` reads the look at the first refused signal and hands it on
  (issue 2023's shape); a few lines in the caller (Join).
- A bare misspelt noise name (`inoise_spectrun`) is told that it is a net: a Limits line.

#### R5 cards (nothing built)

Two older `defect` cards in the list at the end: the doors that disagree in the mirror state
and the viewer that a refused Direct Plot moves (recommended: build); a click on a net's label
in Direct Plot's mode (to look into by hand first). Issue 2148 says "the viewer stays as it
was" only where the result read is the one in view.

#### Join (repair pass; places changed in a proc that is not this item's)

- `ase::ui::dp_finish`: the three lines of part 3 in its refusal loop are now six (the comment
  apart): `set nz2148 {}`, `if {$sim_t eq {noise}} {`, the read of `look2148` under `info
  exists`, the call `set nz2148 [ase::ui::dp_noise_words $key $pf $err $look2148]`, `}`, and
  the echo with `$nz2148` between `$err` and `$from` as before. The condition of its noted
  block is as part 3 left it.
- `ase::ui::plot_unknown_words`: two lines after the comment of `own` (`set dp2148 …` between
  `set below …` and `set own …`), and one `if {$dp2148} { return "…" }` line above each of the
  two returns for the run's own result. A neighbour that rewords those two row sentences should
  read the two lines above them.
- The quiz bank: one question's `why` and `proof`.

#### What I ran in this pass, with the verdict lines

Every start behind the guard and niced, one at a time, `env -u DISPLAY AUDIT_DISPLAY=private`.
After the LAST change of source (`p4/final.txt`, `p4/b1.txt`), every verdict `ALL PASS`:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_noise_other_doors_2148` | 1 (2 skip) | 27 | 27 |
| `test_issue_stamp` | 102 | - | - |
| `test_noise_run_plots_2147` | 64 (4 skip) | 88 | 88 |
| `test_ase_row_other_kind_cause_2067` | 8 (1 skip) | 15 | 15 |
| `test_ase_plot_row_cure_2023` | 12 (1 skip) | 32 | - |
| `test_startup_quiz` | 615 | 700 | 700 |
| `test_wave_overlay_latest_1780` | 167 (1 skip) | 801 | - |
| `test_row_legend_and_value_cell_2020` | - | 46 | - |
| `test_wave_other_doors_no_curve_2064` | - | 50 | - |
| `test_ase_plot_outputs` | - | 295 | - |
| `test_registered_banner_1626` | 10 | - | - |
| `test_home_isolation` | 123 | - | - |
| `test_ase_saved_results_1705` | 79 | 92 | - |

- `test_noise_other_doors_2148` on `--nogui` prints its two `skip:` lines (the second now names
  `T2148-DA` too). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`:
  `terminators: 2 (want 2)`, `hcases: 424 entries … dups=0`, `dcases: 386 entries … dups=0`, `quiz: complete=1 questions=418`.
- Before the last change: the suite on the display arm three times (`p4/a1.txt` `1 FAILED (26
  passed)`, the suite's own red named above; `p4/a2.txt` `ALL PASS (27 checks)`; on the Tcl
  before the pass `3 FAILED (24 passed)`), and a first round of the fences (`p4/fences.txt`:
  all PASS but `test_ase_saved_results_1705`, the red named above).
- The bench: `p4/h1.tcl` once (above).

#### Not run, and gaps (repair pass)

- The full regression; the rest of part 3's family and neighbours (the 53 suites of the
  part-3 section were not run again: after this pass only the 13 suites of the table).
- Stock ngspice and 1920x1080 for `h1`; the by-hand Direct Plot over NOISE ALONE (CONFIRM 9 b:
  the suite's group `T2148-DA` and no bench step); a file picked by path (the Limit is the
  reader's f3 `Y2`, read, not driven again); the reader's `FAILBp` and `F1`/`F2` on the bench.
- The time of the look at the user's size (the reader: 20 calls took 1.5 ms on a 3-vector
  result before the one read; not measured again).
- The dc analysis' form and Results > `Save…`/`Select…` by hand.

#### Files (`git status --short`: 9 lines before this pass, 9 after)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/2147-a-noise-run-of-ase-l-plots-its-spectra-and-where-a-run-has-no-waveform-it-leaves-the-viewer-and-says-one-sentence.md
 M doc/claude/left_1915_batch/receipts/R11-T-fix.md
 M doc/claude/specs/ase_l.md
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2148-beside-a-noise-runs-plot-the-plot-button-ctrl-r-select-and-a-saved-result-draw-the-same-and-a-direct-plot-of-a-net-is-told-why.md
?? tests/headless/test_noise_other_doors_2148.tcl
```

My folder of this pass: `/home/analog/gbs15/R11/T/p4/` (`h1.tcl`, `start.sh`, `logs/`, `shots/`, the
verdict files `a1.txt`, `a2.txt`, `red_pre.txt`, `fences.txt`, `b1.txt`, `final.txt`); the copy of `src` the
red run used is removed.

## The item's cards as they stand now (parts 1, 2 and 3: ONE list for the user's page)

This list replaces every card above it in this receipt (as the repair pass of part 3 leaves it). Kinds: `confirm` (built; a choice the
builder had to make, with its alternative), `open` (the user's choice; NOT built beyond the
narrower reading, with a recommendation), `defect` (not built; recommendation given), `look`
(for the user's eyes; steps and pictures). The `open` cards stand last, under their own heading
`## Decisions that are the user's`.

**The start of every card, as the user types it.**
S0: in a terminal at the root of the tree, `./sky130A/run.sh
sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent`; in the xschem
window Tools > `Launch ASE-L`; in the ASE-L window Session > `Load State`, `ngspice_state1`,
`OK`.
S1 (the noise analysis): in the ASE-L window Analyses > `Choose…`, `noise`, `Output` `v(out)`,
`Input source` `V4`, `Points per decade` `10`, `Start frequency` `1`, `Stop frequency` `1e6`,
tick `Enable`, `OK`.
"X alone" means: untick `Enable` of every other analysis in the same form (as loaded, the
state ticks `op`, `ac` and `tran`). A run is Simulation > `Netlist and Run` in the ASE-L
window. A row is added with the button `-->` of the ASE-L window's strip: form `Add Output`,
`Expression` (the row's text), tick `Plot`, `OK`.
What my rehearsals typed as here, forms included: S0, S1, the unticking of `op`, `ac` and
`tran`, the two spectrum rows through `-->`, a click on a row's Plot box in the Outputs pane,
the tf form, the run (the three LOOK cards whole, at 1366x768 and 1920x1080: probe `m6`),
Ctrl-R as a key in the Waveforms window; and, for CONFIRM 8, CONFIRM 9 (a) and OPEN 9 at
1366x768 with the main window sized to the screen (probe `p4/h1.tcl`): the noise form, the row
through `-->`, the Plot box, the run, and THE DIRECT PLOT BY HAND (Results > `Direct Plot`, one
click on the middle of a wire of the net `out`, Esc). A Direct Plot is those three gestures; a
click on the net's LABEL queued nothing in six runs (a `defect` card). What the rehearsals did
through the product's procs and NOT by hand: the dc analysis' form and the ticks of the other
cards' analyses and rows (the session's state), Results > `Save…` and `Select…`, the campaign.
That is the steps' gap.

### `confirm` cards

**CONFIRM 1 — a DC sweep beside noise** (issue 2147). S0, S1; Analyses > `Choose…`, `dc`,
`Sweep variable` `Component`, `Component name` `V3`, `Start` `0.85`, `Stop value` `0.95`, `Step
size` `0.01`, tick `Enable`, `OK`; untick `Enable` of `op`, `ac`, `tran`; run.
- Built: with the bench's own rows the Waveforms window shows the sweep (`out minus` on one
  strip, X `0.85 .. 0.95`), as before the round. Add a row `onoise_spectrum`, tick its Plot,
  run: the spectrum on a logarithmic X, and the Command window tells `out` and `minus` `… the DC
  sweep ticked beside noise draws the row when no row that names a noise spectrum is ticked
  Plot …`. Untick that row's Plot, run: the sweep again. The plot button and Ctrl-R draw what
  the run drew, and Ctrl-R says `wviewer: reloaded test_ac_ase.raw (dc)` or `(noise)`. A saved
  result of the sweep is listed as `dc` in Results > `Select…`.
- The alternative: the sweep at every run, whatever is ticked (noise ranked between the
  operating point and a DC sweep); the spectrum's row is then drawn only with the sweep
  unticked.
- S-parameters beside noise show S-parameters in both.

**CONFIRM 2 — the first fail-safe sentence speaks only where the results file has one point to
give** (issue 2147). S0; Analyses > `Choose…`, `tf`, `Output` `v(out)`, `Input source` `V4`, tick
`Enable`, `OK`; tf alone; run.
- Built: the Waveforms window keeps what it showed; the Command window says `ase: nothing is
  plotted and the Waveform Viewer is left as it is: the tf analysis has no waveform for it; its
  numbers are in the results file test_ac_ase.raw of the run directory (plot 'Transfer
  Function')`. A distortion analysis or an AC sensitivity alone is plotted as before.
- The alternative: the sentence for every analysis without a place in the order; a distortion
  analysis and an AC sensitivity alone then draw nothing.

**CONFIRM 3 — the plot button says it too** (issue 2147). After CONFIRM 2's run press the plot
button of the ASE-L window (`~` with the keyboard there).
- Built: the same sentence, the same short form, the viewer as it was.
- The alternative: the plot button as before the round (ASE-L's strip emptied, `holds one
  point`, one `unknown token` line a row).

**CONFIRM 6 — the line of a net's row over the run's own noise result** (issue 2147). S0, S1,
noise alone, a row `onoise_spectrum` ticked; run.
- Built: `out` and `minus` are told `'out' is not in a noise result, which holds noise spectra
  and no nets or currents: tick AC or a transient beside noise and run to plot the row (the run
  then shows that analysis), or untick its Plot`.
- The alternative: the sentence the user kept in issue 2067 there too (`… the row needs a
  result of another analysis in view (select a result of another analysis in Results > Select…
  and press ~)`), whose cure cannot be followed on a bench whose last run holds noise alone.

**CONFIRM 7 — the short form of a fail-safe sentence is said in two places** (issue 2147;
when it goes is corrected in part 3). CONFIRM 2's steps, or OPEN 4's.
- Built: `Nothing plotted: no waveform to draw; see the Command window` (CONFIRM 2) or `Nothing
  plotted: tick a spectrum row; see the Command window` (OPEN 4) over the ASE-L window's status
  bar AND on the Waveforms window's bottom row, behind `Plot: single`. Over the ASE-L status
  bar it goes at the next run's start or the next plot; on the Waveforms window's row at the
  next plot (a run that plots, the plot button, a Direct Plot that draws), that row's next word
  or the viewer's next edit. After a run that FAILS the Waveforms window still says it and the
  ASE-L window does not (OPEN 12).
- The alternative: the ASE-L window only (in the user's window places the Waveforms window
  covers that line), or the Command window alone.
- Pictures: LOOK B and LOOK C.

**CONFIRM 8 (part 3) — a Direct Plot reads a selected result as it is noted, also where its
file holds spectra** (issue 2148). S0, S1, the DC sweep of CONFIRM 1, untick `Enable` of `op`,
`ac`, `tran`; run (the sweep); Results > `Save…`, `p3_dc`, `OK`; add the row `onoise_spectrum`
(button `-->`: `Expression` `onoise_spectrum`, tick `Plot`, `OK`); run (the spectrum); Results
> `Select…`, `p3_dc`, `OK`; Results > `Direct Plot`, click a wire of the net `out` on the
sheet, press Esc.
- Built: `v(out)` is drawn on a strip of its own against the sweep; the spectrum's strip stays
  with no curve, and the Command window says `Direct Plot: the result read is of another
  analysis, so 1 trace kept on an earlier run shows it again` and `ase: no curve for
  'onoise_spectrum': the result in view does not hold the row's signal; it draws again when the
  viewer shows a result that holds it`. It takes away a disagreement between the doors: the
  plot button and Ctrl-R read such a result as noted already (`reloaded p3_dc (dc)`).
- It reaches the LAST RUN noted `(dc)` too: with `Last run` picked in Results > `Select…` while
  a saved sweep is in view (`Selected test_ac_ase.raw (dc)`), a Direct Plot now draws the net
  from the last run's own sweep, where it was refused. The second reader's figures: `v(out)`
  0.85065837, 0.90018277, 0.94971337 at the sweep's 0.85, 0.9, 0.95; stock ngspice prints
  8.506584e-01, 9.001828e-01, 9.497134e-01 from the same file.
- The alternative: the one rule there too: the Direct Plot is refused again until the
  spectrum's row is unticked. To undo: the words `|| $sim_t eq {noise}` of one condition in
  `ase::ui::dp_finish`, and row `T2148-DP A SELECTED RESULT NOTED AS ANOTHER ANALYSIS …`.
- Pictures (the Direct Plot by hand, 1366x768): `/home/analog/gbs15/R11/T/p4/shots/h1_user_H2_noted_sweep.png`.

**CONFIRM 9 (new, repair pass of part 3) — the words a Direct Plot of a net is told over the
RUN'S OWN noise result, and four words after the kept sentence** (issue 2148; new words, the
builder's). (a) S0, S1, the DC sweep of CONFIRM 1, untick `op`, `ac`, `tran`, add the row
`onoise_spectrum` with Plot ticked; run; Results > `Direct Plot`, click a wire of the net
`out`, press Esc. (b) the same with noise alone (no DC sweep).
- Built, (a): nothing is drawn, the viewer stays, and the Command window says `ase: cannot
  plot 'v(out)': unknown token 'v(out)' (not an operator/function, number or raw variable);
  'v(out)' is not in a noise result, which holds noise spectra and no nets or currents: the DC
  sweep ticked beside noise is shown when no row that names a noise spectrum is ticked Plot
  (untick the Plot of those rows and run); then make the Direct Plot again`. Followed as typed
  (click the Plot box of the row `onoise_spectrum`, run, the Direct Plot again): `v(out)` on a
  strip of its own against the sweep.
- Built, (b): `… 'v(out)' is not in a noise result, which holds noise spectra and no nets or
  currents: tick AC or a transient beside noise and run (the run then shows that analysis);
  then make the Direct Plot again`.
- Built, over a result selected in Results > `Select…` or a file picked by path: the sentence
  kept in issue 2067, word for word, and after it `; then make the Direct Plot again` (OPEN 9).
- They are the cures a ROW is told over the run's own result since issue 2147 (CONFIRM 1,
  CONFIRM 6), without the words that are true of a row only (`draws the row`, `to plot the
  row`, `or untick its Plot`).
- The alternative: the kept sentence in every state, as the first cut of part 3 (`… the row
  needs a result of another analysis in view (select a result of another analysis in Results >
  Select… and press ~)`): over the run's own result Results > `Select…` offers no such result,
  and where one is saved `~` draws the ticked rows, not the picked net. To undo: in
  `ase::ui::dp_noise_look` hand `own` back empty (one line), and take the `append` of
  `ase::ui::dp_noise_words` out; the two `if {$dp2148}` lines of `ase::ui::plot_unknown_words`
  are then never reached; rows `T2148-DP`, `T2148-DA` and the quiz's `why` say the words.
- Pictures (by hand, 1366x768): `/home/analog/gbs15/R11/T/p4/shots/h1_user_H1_own_refused.png`,
  `h1_user_H1c_own_cure_followed.png`.

**R5 `confirm` — two noise runs in a results file whose totals stand first are two data sets**
(issue 2146, the reader of results files). As built: 2 data sets (61 and 21 points on a deck of
two sweeps); a caller that names no data set reads the first. ASE-L's form cannot make such a
file (one row for each type in Analyses > `Choose…`).

**R4 `confirm` (decided by the driver for the night of the delegation; nothing built) — several
noise runs in a file whose curves stand first** (issue 2146; hand-made files only). As it is:
the first run's spectra, as before the round. The alternative: every run a data set, as a
totals-first file gives (one condition in the reader's arm).

### `defect` cards (none built)

- **REPAIRED in part 3 (issue 2148): a Direct Plot of a net where the viewer shows noise was
  refused in the Calculator's words alone.** Now CONFIRM 8, CONFIRM 9 and OPEN 9. Rows
  `T2148-DP`, `T2148-DA`.
- **NEW, older (the second reader's F5; recommended: build): the doors disagree in the mirror
  state, and a refused Direct Plot moves the viewer.** (a) With the sweep shown and a saved
  result noted `noise` selected whose file holds the sweep too, the plot button and Ctrl-R read
  noise (`reloaded <name> (noise)`) while a Direct Plot draws the net from the sweep, with no
  word. (b) A refused Direct Plot that reads another result than the one in view moves the
  viewer to it first: with a saved sweep in view and the last run read as noise, four traces
  lose their curves, then the line asks for "a result of another analysis in view". The same on
  the commit before part 3. The reader's probe `/home/analog/gbs15/R11/Tv/p3r/f1.tcl`, steps
  `G1` to `G5` and `F2`; on the bench my step H3 of `p4/h1.tcl` (the viewer went from the sweep
  to noise at the refused Direct Plot).
- **NEW, older, to look into by hand first (the second reader's F2): in Results > `Direct Plot`
  a click on a net's LABEL says `nothing to queue there — click a wire or a net label …`**, and
  a click on another label's pin point was taken for a device's pin (`terminal current
  'i(e2:n3)' is not in this session's results …`). Seen by generated clicks only (three runs of
  the reader's, three of mine); a click on the middle of a wire queues the net (`queued trace
  'v(out)'`).
- **In multi plot mode a refused net's row leaves an empty strip** (older rule; LOW; issue
  2147, Open 7). S0, S1, noise alone, two spectra and the two nets ticked, the plot mode multi (the
  Waveforms window's bottom row then starts `Plot: multi`; switched through the product's proc
  in the rehearsal, not through its menu); run: four strips, two empty. Cure: refuse a net's row over a noise result
  before the strips are made. Recommended: leave (untick the nets' Plot).
- **One of the transfer function's three numbers has no Value** (older; LOW). S0, the tf
  analysis as in CONFIRM 2, a row `output_impedance_at_v(out)`; run: its cell reads `Cannot
  evaluate: the results file holds no analysis`; `transfer_function` and `v4#input_impedance`
  read their numbers. Recommended: an issue of its own.
- **A noise name that a noise result PICKED BY HAND lacks is told `write the row's formula
  instead`** (the tenth round's sentence, pinned by its suite). S0, S1, `ac` and `noise`, run;
  Results > `Select…`, the last run as `noise`, the plot button, with a row
  `onoise.m.xm1.msky130_fd_pr__nfet_01v8_lvt` ticked and the contributor table off. Cure: the
  line of `ase::ui::noise_absent_words` there too, and row `P2067-1 THE NEIGHBOURS KEEP THEIR
  SENTENCES` turned. Recommended: build with the next change of that sentence.
- **An unreadable count in the spectra's header clears every loaded result** (issue 2146; made
  by the item on damaged files). A good file loaded as noise, then `xschem raw read <file whose
  spectra's No. Points holds no number> noise`: answered 0 and the registry is empty (before:
  the totals, both tables kept). The reader's older rule for a header it cannot read.
  Recommended: leave.
- **An ASCII results file cut inside its last number reads a wrong value and says nothing**
  (older; belongs with issue 0299's question): `1.100005` where the file's value is `1100.005`.
  One check in `read_raw_ascii_point()`. Recommended: leave until 0299 is answered.
- **A refused read beside a loaded table leaves about 253,000 bytes allocated** (older).
  Recommended: leave.
- **A stepped file cut inside the header of its last step is refused whole** (older), and a
  loaded table is cleared with it. Recommended: leave.
- **A file by hand whose plots have two unknown names** is typed by the last name (older).
  Recommended: leave.
- **The ASCII reader of results files is right to 7 figures** (older; ASE-L writes binary).
  Recommended: leave.
- WITHDRAWN in part 2 (not a card any more): "at Ctrl-R on a bench with a DC sweep beside
  noise, a row refused for the sweep may be given the Select cure".

### `look` cards (for the user's eyes; suites green, please look)

Pictures in `/home/analog/gbs15/R11/T/p3/shots/`: `m2_user_…` at 1366x768, `m2_big_…` at
1920x1080 (the user's build of ngspice), `m2_stock_…` (stock ngspice 45.2, 1366x768).

**LOOK A — the spectra of a noise run in the Waveforms window.** S0, S1, noise alone; add the
rows `onoise_spectrum` and `inoise_spectrum`, tick their Plot; run.
- To see: one strip, two curves against `frequency` on a logarithmic X (`10 … 1MEG`), the
  legend naming the two rows, a linear Y: the input-referred spectrum lies flat on the X axis
  beside the far larger output spectrum (OPEN 7 and 8 are the two cures). Press the plot
  button, then Ctrl-R in the Waveforms window: the same picture, and `wviewer: reloaded
  test_ac_ase.raw (noise)` in the Command window.
- Pictures, typed through the forms: `m6_user_LA_typed_spectra.png`,
  `m6_big_LA_typed_spectra.png` (the legend names `onoise_spectrum`, `inoise_spectrum`);
  through the state: `…_L1_spectra.png` (rows named `onz`, `inz` there).

**LOOK B — the short form `tick a spectrum row`, in two places.** After LOOK A untick the Plot
of the two spectrum rows; run.
- To see: `Nothing plotted: tick a spectrum row; see the Command window` in one line over the
  ASE-L window's status bar, and `Plot: single    Nothing plotted: tick a spectrum row; see the
  Command window` on the Waveforms window's bottom row; the Waveforms window still shows the
  spectra of the run before. Is the line legible, and is it where you look?
- Pictures, typed through the forms: `m6_user_LB_typed_asel.png`, `m6_user_LB_typed_viewer.png`,
  `m6_big_LB_typed_asel.png`, `m6_big_LB_typed_viewer.png`; through the state:
  `…_L2_tick_a_spectrum_row_asel.png`, `…_L2_tick_a_spectrum_row_viewer.png`.

**LOOK C — the short form `no waveform to draw`, in two places.** CONFIRM 2's steps (a transfer
function alone); run.
- To see: `Nothing plotted: no waveform to draw; see the Command window` in the same two
  places.
- Pictures, typed through the forms (after LOOK B: the tf form, then `Enable` of `noise`
  unticked): `m6_user_LC_typed_asel.png`, `m6_user_LC_typed_viewer.png`, `m6_big_LC_typed_…`;
  through the state: `…_L3_no_waveform_asel.png`, `…_L3_no_waveform_viewer.png`.

Findings beside the item that are not cards (LOW, older; in this receipt's `## Findings` and
part 2's `### Findings (part 2)`): the ASCII reader stores single precision; row G3b of
`test_rdw_seam_1245`; a pointer kept in `read_dataset()`; the Value cell of a phase row on a
bench with no AC result; two sentences of the run's report on a noise-alone run; a measurement
of a noise spectrum asked with noise named.

## Decisions that are the user's

The `open` cards. Nothing of them is built beyond what each says under "Now".

**OPEN 0 — issue 0299: what a binary results file that ends before its count reads as.** The
question the user kept by name (issue 0807, 29 August 2026: "decide the 23, leave 0861 and 0299
for me"). Now, as before the round: the block is read at its header's count; a point that is
not whole in the file is stored with what the buffer held (zeros, or the last point's values),
a warning on stderr, nothing a designer sees from the reader; the viewer has its own line at a
reload (issue 2064). Since this item an ASE-L noise file cut inside its spectra reads that way
too, where its totals answered. Answers: `refuse`; `split` (refuse where nothing can be kept,
keep the points read otherwise); `say` (keep the whole points, make none up, one sentence:
built and measured in this round, taken out, kept as
`doc/claude/left_1915_batch/receipts/R11-T-kept-say-0299.patch`); `totals` (noise only: fall
back on the totals). Recommended: `say`, with the sentence left to the viewer's own line.

**OPEN 4 — noise alone with no spectrum's row ticked: the viewer is left as it is** (issue
2147). S0, S1, noise alone, the bench's own rows; run.
- Now: the Waveforms window keeps what it showed; the Command window says `ase: nothing is
  plotted and the Waveform Viewer is left as it is: the viewer would show the noise analysis,
  and no row ticked Plot names a noise spectrum that the result holds (onoise_spectrum,
  inoise_spectrum); the totals read as the Values of the rows that name them (onoise_total,
  inoise_total)`, and the short form is up in two places (CONFIRM 7).
- The alternative (the rule of every other analysis): ASE-L's strip is emptied and each row
  gets a line.
- Recommended: as now (fail safe).

**OPEN 5 — a result saved before issue 2147 from noise beside the operating point, noted `op`**
(issue 2147). With a build of before the round: S0, S1, `op` and `noise` only, rows
`onoise_spectrum` and `inoise_spectrum` ticked, run, Results > `Save…`, `b_opnz`. With this
build: S0, Results > `Select…`, `b_opnz`, `OK`; the plot button; Ctrl-R in the Waveforms window.
- Now: where the file holds spectra, the plot button draws them and Ctrl-R says `viewer:
  reloaded b_opnz (noise)` (before: `op results have no sweep`, `holds one point`); where it
  holds the totals and no spectra, both answer as before the round.
- The alternative: a noted `op` of a saved result names the analysis to read; such a result
  goes on saying `op results have no sweep`.
- Recommended: as now (the spectra are that result's own; no figure is wrong).

**OPEN 6, 7, 8 — the three the user's card did not ask, none built** (issue 2147): noise
beside AC (the run shows AC; the alternative: noise too, in strips of its own); a logarithmic Y
for the spectra (the strips are linear in Y: LOOK A shows what that does to two spectra of
different size); a strip for each spectrum in single plot mode (they share one).

**OPEN 9 (part 3) — over a SELECTED result the kept sentence says "the row" to a Direct
Plot** (issue 2148). CONFIRM 8's steps up to the run that shows the spectrum; Results >
`Save…`, `p3_nz`, `OK`; tick `Enable` of `ac` alone (no run); Results > `Select…`, `p3_nz`,
`OK`; Results > `Direct Plot`, click a wire of the net `out`, press Esc.
- Now: the net is refused, and the Command window says `ase: cannot plot 'v(out)': unknown
  token 'v(out)' (not an operator/function, number or raw variable); 'v(out)' is not in a noise
  result, which holds noise spectra and no nets or currents: the row needs a result of another
  analysis in view (select a result of another analysis in Results > Select… and press ~);
  then make the Direct Plot again`: issue 2067's kept sentence, word for word, and four words
  of the Direct Plot's own. Followed as typed (Results > `Select…`, `p3_dc`, `OK`; `~`; the
  Direct Plot again): the net is drawn against the sweep. In this state the viewer moves to
  the selected noise result before the line comes (the older `defect` card of this list).
- The alternative: `… the signal needs a result of another analysis in view …` for a signal
  picked on the sheet, which has no row (a new sentence to ratify).
- Recommended: keep the kept sentence.
- Picture (by hand, 1366x768): `/home/analog/gbs15/R11/T/p4/shots/h1_user_H3c_kept_cure_followed.png`.

**OPEN 10 (part 3) — a Direct Plot of a net while the viewer shows the run's own noise result
could draw it** (issue 2148), by bringing the viewer to the run's sweep. Now: over the run's
own noise result it is refused with its cause and a cure (CONFIRM 9); where a result noted as
another analysis is selected, the last run noted `(dc)` included, it is drawn from that
analysis (CONFIRM 8). Issue 1780's ruling of 2026-11-26 is that a Direct Plot leaves the
waveforms on their run. Recommended: leave.

**OPEN 11 (new, part 3) — Results > `Select…` lists the last run once** (issue 2148). S0, S1,
`ac` and `noise` ticked, a row `onoise_spectrum` ticked; run.
- Now: the run shows AC; the row is told `… 'onoise_spectrum' is a vector of a noise result
  and the viewer shows an AC analysis: the row needs a noise result in view (select a noise
  result in Results > Select… and press ~)`; Results > `Select…` lists the last run as
  `test_ac_ase.raw (ac)` and offers no noise entry for it. What works: untick `ac` and press the
  plot button (no new run): the spectrum is drawn and the list says `test_ac_ase.raw (noise)`;
  or select a saved noise result.
- The alternative: one entry for each analysis of the last run's file that the viewer can show.
- Recommended: leave.

**OPEN 12 (new, part 3) — when the short form goes** (issue 2148). OPEN 4's steps (the word up
in both places); then make the next run fail (Analyses > `Choose…`, `noise`, `Input source`
`VNOTTHERE`, `OK`; run. In my rehearsal that source was set through the session's state: the
form may refuse a source the sheet does not hold, and any run that fails will do).
- Now: at that run's start the line over the ASE-L status bar goes; the Waveforms window's row
  still says `Nothing plotted: tick a spectrum row; see the Command window` after the failed
  run.
- The same at a campaign and at Re-run Point (neither plots): the ASE-L line goes at their
  start, the Waveforms window's row keeps the word.
- The alternatives: both go at the next run's start (one call in `ase::ui::set_status`); or
  both stand until the next plot.
- Recommended: both at the next run's start: the word speaks of the run before.

**OPEN 13 (new, part 3) — two noise analyses in one bench** (issue 2148; a state written by
hand, the form cannot make it). Now: one strip under one name with the two analyses' spectra as
two data sets (122 points where one gives 61); a row of a total reads no Value. Both spectra
are drawn and no wrong number is read. The alternative: one sentence at the run saying so.
Recommended: leave.
