# Receipt E-fix — stage E (issue 1920), the fix

2026-12-05, 21:44 to 22:20 by the machine's clock. Clone `/home/analog/gopw` at `338307431`;
`git diff` shows this pass only. Base build `/home/analog/gb15` (`63d9e547f`), run and never
written. Probes, logs and helper scripts are in `/home/analog/gbs15/E/`. Nothing is
committed. No C file changed, so nothing was rebuilt: the product change is Tcl
(`src/ase.tcl`, `src/ase_window.tcl`, `src/startup_quiz_bank.tcl`).

The machine: load average 2 to 22 during the pass, 18 to 20 GiB of memory available, 184 GB
free on C:. Every build-like or simulator-running command went through `nice -n 15 ionice
-c 3` (`run.sh`, `gx.sh` and `e_t1.sh` in my folder do it), one heavy process at a time.
Three long calls ran in the background of the tool I run commands with; I started nothing
heavy beside them and wrote documents meanwhile. Nothing started xschem with the inherited
DISPLAY: suites went through `run_suites.sh`, probes through `gated_xschem.sh`, both with
`env -u DISPLAY AUDIT_DISPLAY=private`; the driver-shaped display runs went under
`xvfb-run -a -n 340`. The full regression was not run.

The simulators: `ngspice` on PATH is `/home/analog/.local/bin/ngspice` and reports
`ngspice-54`; `/usr/bin/ngspice` reports `ngspice-45.2`. "user" below means the first,
"45.2" means a run with `env "PATH=/usr/bin:/bin:$PATH"` (quoted: the PATH here has
blanks, and unquoted `env` takes the tail as a command).

## What changed

Product:

- `src/ase.tcl`: new `ase::campaign_noseed_note`, the sentence `ase::campaign_notes` now
  says for a campaign with no seed; the unseeded arm of `noise_seed_sentences` (ngspice
  adapter) reworded; the comment above `ase::run_seed_default` corrected (it said an
  unseeded shard is "its own sample").
- `src/ase_window.tcl`: `ase::ui::lbl_camp_seed_why`, the label beside the Seed field of
  the Campaign form.
- `src/startup_quiz_bank.tcl`: one question, `campaign-no-seed` (kind `shipped`, topic
  `ASE-L campaigns`). No existing question was made wrong: none speaks of a seed or a
  campaign.

Suites and the driver's lists:

- `tests/headless/sim_kind.tcl` (new, a helper): `sim_kind_bin`, `sim_kind_banner`,
  `sim_kind_show`, `sim_kind_unseeded`, `sim_kind_draw`, `sim_kind_run`.
- `tests/headless/test_ase_real_sim_1920.tcl` (new suite): bands K, D, BG, NS.
- `tests/headless/test_ase_optier_0963.tcl`: section R pinned with `o_force c` and
  released, new row R7, row X5 by `sim_kind_show`, a header section on the two simulators
  and the time.
- `tests/headless/test_ase_run_seed.tcl`: row RS5's control, new row RS5b, the header.
- `tests/headless/test_op_dump_altshow.tcl`: the `OVERALL: ok` line.
- `tests/headless/test_ase_campaign_1462.tcl` (NT4, SR6b, SR7b),
  `test_ase_trnoise_1466.tcl` (NS2, NS3), `test_ase_trnoise_gui_1467.tcl` (GS1, GS4): the
  literals of the reworded sentences. `test_ase_campaign_gui_1464.tcl`: new row GR1d.
- `tests/run_regression.tcl`: `test_op_dump_altshow` and `test_ase_real_sim_1920` in
  `hcases` and in `dcases`, each before `test_no_untitled_litter`, which stays last.

Documents: `doc/claude/issues/1920-…md` (stamp `ok (0 problems)`),
`doc/claude/specs/ase_l.md` (a section "What ASE-L says about a run with no seed"),
`doc/claude/specs/op_annotation.md` (a paragraph after shape `d`'s own kind),
`doc/claude/FAQ.md` (one bullet at Q93), `doc/claude/TEST_LESSONS.md` §5 (two entries).

## Part 1: the rows tied to 45.2, and the shape the user's build takes

`test_ase_optier_0963`, rows R3, R4, R5: section R ran with nothing forced, so on the
user's build it read a deck of shape `d`. The section is about issue 0964 in the
per-device shape, so it is now pinned there (`o_force c` before R1, `o_force {}` after R6)
as sections B and M pin theirs. Row R7 is new and holds that the pin comes off: without
the release nothing went red, because the section after it forces its own shape.

Row X5 expected `{c dumpunsound}` outright. It now measures the printer with a deck of
`sim_kind.tcl` (one PWL source, `set altshow`, `show all`; sound when the list is printed
under `pwl` only) and expects `d dump` on a sound printer and `c dumpunsound` on an
unsound one, printing `MEASURE X5 simulator=… show-printer=…`. The helper calls no proc of
the product, so the row compares the product's choice with a second measurement and not
with the product's own probe.

The suite: user, `--nogui`, `ALL PASS (111 checks)`, 10 to 12 s. 45.2 with
`SUITE_TIMEOUT=1200`: `ALL PASS (111 checks)` in 244 s at load 22 (the version before R7,
110 checks, in 185 s at load 8). The suite is registered on the arm
without a display only (its display arm hangs, issue 1375), so no display run was made.

The new rows for shape `d` on a real simulator are bands D and BG of
`test_ase_real_sim_1920`. What they measured on the user's build:

```
MEASURE K simulator=ngspice-54 (/home/analog/.local/bin/ngspice) show-printer=sound a-deck-with-no-seed=repeats
MEASURE D by itself (d dump): 0.000605 0.0011 0 1.8 1.8 ; per-device (c forced): 0.000605 0.0011 0 1.8 1.8
MEASURE D4 with a transient (d dump): 0.000605 0.0011 0 1.8 1.8 ; vgs in a dump taken after the transient: 1
MEASURE BG by itself: d dump rc=0 wall=386ms asked=468 devices=78 blank=0 ; per-device: c forced rc=0 wall=375ms ; read in both: 468 ; worst relative difference 4.498e-06
```

D1 reads the deck and the file system (no `.save @` card, one `set altshow`, one `show all
>`, the file the deck names exists beside the results file). D2 reads the five numbers
through `xschem annotate_op` and `op_annot::_wrap_alts`, and compares them with a run
forced to shape `c`. D3 is the "path was taken" row: with the dump renamed away the same
results file annotates none of the five, and with it back a second annotation gives the
same five. D4 uses a gate source that is at 1.8 V at the operating point and at 1.0 V at
the end of the transient; a deck of the suite's own that dumps after the transient reads
1 V there, the product's deck reads 1.8 V. BG1 and BG2 are the same on the shipped bandgap
bench with nothing forced. On 45.2 these six rows print one `skip:` line naming the
simulator; K3 (and X5) hold what the product takes there.

`test_op_dump_altshow` was green on both arms before I touched it (71 checks, twice), but
the driver would have failed it: it printed `RESULT: ALL PASS` with no `OVERALL: ok` line.
Shown with the driver's own rule over its output: the base file gives `T1-FAIL banner=0`,
the clone's gives `T1-PASS banner=1` (`red_base_opdump.out`, `gx_opdump.out`, judged by
`verdict.tcl`). It is registered on both arms.

## Part 2: RS5

The control "without the seed line two runs differ" is a fact about a simulator that
seeds itself from the process id. The row is about the line being read, so the control is
now another seed in the line's place: the default line twice gives one value, `seed=2`
gives another value, twice the same. Measured by `sim_kind.tcl`'s draw on both:

```
ngspice-54    seed 1  8.860342e+02   seed 2  9.251333e+02   no seed  8.860342e+02 (every run)
ngspice-45.2  seed 1  8.860342e+02   seed 2  9.251333e+02   no seed  9.651686e+02 (another each run)
```

The old control is row RS5b: it runs on 45.2 (15 checks) and prints a `skip:` naming the
simulator on the user's build (14 checks, one skip). RS5 prints `MEASURE RS5 simulator=…`.

## Part 3: what the product says

Measured first, through the product's own campaign runner (`ase::campaign_run`, two points
that ask for the same temperature, a resistor drawn by `agauss`, the measurement of each
point read from the index):

```
ngspice-54    no seed: run 1 5.30213e-01 5.30213e-01  run 2 5.30213e-01 5.30213e-01
              seed 500: run 1 5.04887e-01 5.23462e-01  run 2 5.04887e-01 5.23462e-01
ngspice-45.2  no seed: run 1 4.908000e-01 4.749542e-01  run 2 5.062377e-01 4.649399e-01
              seed 500: run 1 5.048870e-01 5.234624e-01  run 2 5.048870e-01 5.234624e-01
```

So on the user's build the old sentence ("will differ the next time it is run") is untrue
twice over: the draws do not differ the next time, and they do not differ between the
points of one campaign either. A Monte Carlo campaign with no seed gives the user one
sample at every point. With a seed both simulators give each point its own draw and repeat
it.

**The choice, which is the user's.** Either the product knows which kind of simulator it
has, or the sentence is true for both. I built the second, because it needs no ruling:
`ase::campaign_noseed_note` says "campaign: this campaign has no seed, so nothing here
seeds what the simulator draws for itself: a simulator that seeds itself anew at every
start draws differently at every point and on every run, and one that starts from a fixed
seed draws the same values at every point; set a seed and each point gets its own draw,
the same on every run". It names no simulator (it is in core) and it names the cure. The
first variant would cost one more start of the simulator in the capability probe (two
draws with no seed) and would let the product say only the half that applies; it would
also be the place to decide whether ASE-L should seed an unseeded campaign itself on a
simulator that starts from a fixed seed. Neither is built.

**The sweep.** Two more sentences made the same claim and were corrected in the same pass:

- `ase::ui::lbl_camp_seed_why`, beside the Seed field: "leave it empty and anything the
  simulator draws for itself differs every run" is now "leave it empty and nothing here
  seeds what the simulator draws for itself". Its width in the form's font, measured on a
  private display (`p_width.tcl`): 637 px before, 626 px after. The Seed row is wider
  than the note line's wrap of 600 px, so the form may be about 11 px narrower: I did not
  open the form to measure it, and it is for the user's eyes.
- `noise_seed_sentences` (the Tran form's noise section, kinds a seed repeats, bench with
  no seed): "RTS noise repeats only when a seed is set." Measured with one `trrandom` and
  one RTS source, the average of each over 2 ms, two runs each (`noise/`, and row NS5):
  on `ngspice-54` with no seed `1.62140e-02 2.70737e-03` both times; on 45.2
  `2.759054e-02 3.418131e-03` then `6.444775e-03 3.240003e-03`; under a seed both repeat.
  The sentence is now "RTS noise repeats exactly under a seed; with none in the deck
  ngspice 45.2 draws it afresh on every run and a build that seeds its start-up stream
  from rndseed draws the same on every run." (the adapter's other sentence names the two
  builds the same way). The footer label of the noise section wraps at 600 px (read where
  the label is made in `src/ase_window.tcl`, not measured on a display), so the longer
  sentence should cost a line of height and no width.

Looked at and left: the comment and the option table's `results_why` in `src/ase.tcl` that
record dated measurements on both binaries; the blog page
`doc/claude/blog/tt-mm-is-a-monte-carlo-trial-xschem-ase-l.html`, which tells in the past
tense what was measured on 45.2 that day (FAQ Q93, its source, got a bullet instead). The
ASE-L spec had no sentence about unseeded draws; it has a section now.

Rows: NS1 to NS5 of the new suite (the sentences word for word, and each half against
runs on the installed simulator; NS2 looks for the clause about this kind of simulator in
what the product said, not in the suite's own literal), GR1d of
`test_ase_campaign_gui_1464` (the Campaign form with the Seed field emptied: its own note
line and label), and the literal rows named above.

## Part 4: the time

Said in three places: the header of `test_ase_optier_0963.tcl`, the paragraph in
`doc/claude/specs/op_annotation.md`, and `doc/claude/TEST_LESSONS.md` §5. Nothing the
suite checks was shortened. The figures there are the driver's triage (0.6 s and 33 s for
one run of the bandgap bench, 12 s and 262 s for the suite) and mine (185 s on 45.2 at
load 8, 244 s at load 22), written as "185 to 262 s, by the load".

## Red first, and the breaks made on purpose

On the base build (`cd /home/analog/gb15`, the clone's suite file, `gx.sh`):

- `test_ase_real_sim_1920`, final file, user's build: NS1, NS2, NS4 and NS5 red, 10 pass
  (`red_base_real_user_final.out`). An earlier version, before NS5 was written, on 45.2:
  NS1, NS2 and NS4 red, 4 pass (`red_base_real_distro.out`).
- `test_ase_campaign_1462`: SR6b and NT4 red (`red_base_camp_user.out`, before SR7b's
  literal was changed).
- `test_ase_campaign_gui_1464` on a private display: GR1d red, 162 others pass
  (`red_base_campgui.out`).
- R3, R4, R5, X5 and RS5 are the baseline's own reds.

In the throwaway copy `/home/analog/gopwx` (made after reading `df -h /mnt/c` and
`free -g`, removed afterwards; the path no longer exists):

- `op_annot::opdump_autofill` made to answer at once (the reading of the dump broken):
  D2, D3, D4, BG1, BG2 red, 8 pass (`sab1_real_user.out`).
- the `d` arm of `ase::op_save_tier` disabled: K3, D1, D3, D4, BG1 red in the new suite
  (`sab2_real_user.out`), X5 and Z6 red in `test_ase_optier_0963`
  (`sab2_optier_user.out`).

Not shown red: R7 (written after the copy was removed; by reading, deleting the release
line makes it `c`), K1 and K2 (they fail only when a kind cannot be measured or the two
measurements disagree), NS3 (the cure holds on both simulators and on the base build: it
is a row about the simulator and the runner, green before and after), NS5's two measured
legs (the same).

## Suites

Through `tests/headless/run_suites.sh` unless said otherwise; "nogui" is `--nogui`, "gui"
a private Xvfb with openbox. Final versions of the files.

| suite | arm | simulator | verdict |
|---|---|---|---|
| test_ase_real_sim_1920 | nogui | user | ALL PASS (14 checks) |
| test_ase_real_sim_1920 | gui | user | ALL PASS (14 checks) |
| test_ase_real_sim_1920 | nogui | 45.2 | ALL PASS (8 checks), 1 skip line (D and BG) |
| test_ase_real_sim_1920 | gui | 45.2 | ALL PASS (8 checks), 1 skip line |
| test_ase_optier_0963 | nogui | user | ALL PASS (111 checks), 12 s |
| test_ase_optier_0963 | nogui | 45.2, SUITE_TIMEOUT=1200 | ALL PASS (111 checks), 244 s at load 22 |
| test_ase_run_seed | nogui | user | ALL PASS (14 checks), 1 skip (RS5b) |
| test_ase_run_seed | nogui | 45.2 | ALL PASS (15 checks) |
| test_op_dump_altshow | nogui, gui | user | ALL PASS (71 checks) each |
| test_ase_campaign_1462 | nogui | user, 45.2 | ALL PASS (161 checks) each |
| test_ase_campaign_gui_1464 | nogui | user | ALL PASS (78 checks) |
| test_ase_campaign_gui_1464 | gui | user | ALL PASS (163 checks) |
| test_ase_trnoise_1466 | nogui | user, 45.2 | ALL PASS (80 checks) each |
| test_ase_trnoise_gui_1467 | nogui | user | ALL PASS (19 checks) |
| test_ase_trnoise_gui_1467 | gui | user | ALL PASS (63 checks) |
| test_ase_optsheet_1441 | nogui, gui | user | ALL PASS (72 checks), ALL PASS (105 checks) |
| test_ase_predeck_1439 | nogui | user | ALL PASS (78 checks) |
| test_startup_quiz | nogui, gui | user | ALL PASS (323 checks), ALL PASS (408 checks) |
| test_issue_stamp | nogui | user | ALL PASS (102 checks) |
| test_registered_banner_1626 | nogui | user | ALL PASS (10 checks) |
| test_suite_watchdog_1403 | nogui | user | ALL PASS (40 checks) |
| test_home_isolation | nogui | user | ALL PASS (123 checks) |
| test_scratch_home_note | nogui | user | ALL PASS (22 checks) |
| test_audit_classifier | nogui | user | ALL PASS (75 checks) |

Those are every suite that names a proc I changed (`campaign_notes`, `lbl_camp_seed_why`,
`noise_seed_sentences` through `stimuli_seed_report`, `run_seed_default`,
`run_seed_line`), the two the brief asks for always, and the ones that read the driver's
lists or the launchers. No run timed out. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

**Driver-shaped** (`e_t1.sh`, my copy of the stage D runner, with `e_xs.py` as the stand-in:
cwd `tests/`, `$PWD` = `tests/` for the arm without a display, one lane folder and
`--logdir` for the display arm). User's build, without a display (`e_t1_h2.txt`,
`e_t1_h3.txt`): `test_op_dump_altshow` (71), `test_ase_real_sim_1920` (14),
`test_ase_run_seed` (14, one skip), `test_ase_optier_0963` (111, 47 s at load 22),
`test_ase_campaign_1462` (161), `test_ase_trnoise_1466` (80),
`test_ase_trnoise_gui_1467` (19), then `test_no_untitled_litter` (19, its three usual
skips): all `T1-PASS`, no new file in the tree. Display (`e_t1_d2.txt`, `e_t1_d3.txt`,
`e_t1_d4.txt`): `test_op_dump_altshow` (71), `test_ase_real_sim_1920` (14),
`test_ase_trnoise_gui_1467` (63), `test_ase_campaign_gui_1464` (163), then
`test_no_untitled_litter` (22): all `T1-PASS`. With 45.2 first on PATH, without a display
(`e_t1_h4.txt`): `test_ase_real_sim_1920` (8, one skip), `test_ase_run_seed` (15),
`test_op_dump_altshow` (71), `test_no_untitled_litter` (19): all `T1-PASS`.
The runner reports one new file after `test_no_untitled_litter` on the display arm,
`tests/headless/results/test_statusmsg_hold_0248.log`, which that suite's own rows make
and git ignores. `git status --short --ignored | /usr/bin/grep '~'` is empty.

## Not measured, or not done

- `test_ase_optier_0963` was not started driver-shaped with 45.2 (only under
  `run_suites.sh`); `test_ase_campaign_1462` and the two trnoise suites were not started
  driver-shaped with 45.2 either.
- The Campaign form was not opened to measure its width with the new label; only the
  label's own width was.
- The new suite was not run on a path with a capital letter (its `skip:` for that case is
  by reading).
- The 66 `DP` skips of `test_opa_engine` and the 5 s limit of `opa::_solved` from the
  triage are not among the stage's four parts and were not touched.
- What 45.2 spends half a minute on in one run of the bandgap bench was not examined.
- No look at pixels.

## Decisions that are the user's

1. Should the product measure which kind of simulator it has, and say only the half of
   the campaign note (and of the noise sentence) that applies? Built: sentences true on
   both.
2. Should a campaign with no seed, on a simulator that starts from a fixed seed, be given
   seeds by ASE-L (and be told which), so that "no seed" still means a fresh sample at
   every point? Today it is told that every point draws the same values and that a seed
   is the cure.
3. The words of the three sentences (campaign note, Seed label, noise sentence) are mine;
   the forms' strings are the user's to ratify.
4. The Seed label is 11 px shorter in the form's font, the campaign note and the noise
   sentence are longer and wrap onto more lines: whether the two forms look right is for
   the user's eyes.

## New defects

1. **The Tran form's noise section does not know the default seed of an ordinary run.**
   `ase::stimuli_seeded` counts a campaign's seed and a seed row of the options, not the
   line `ase::run_seed_line` writes. Reproduction, in the clone or the base build:
   `env -u DISPLAY AUDIT_DISPLAY=private tests/headless/gated_xschem.sh --nogui --pipe -q
   --nolog --script /home/analog/gbs15/E/p_seeded.tcl` prints `seed line of the run:
   <.options seed=1>` and `noise report: seeded=0` with the sentence for a bench with no
   seed. So for an ordinary run with an RTS or random source the form speaks of "none in
   the deck" (before: "only when a seed is set") while the deck carries seed 1 and the
   source repeats on both simulators. Row NS2 of `test_ase_trnoise_1466` asserts
   `seeded 0` for such a bench. Not caused by the simulator; on both since the default
   seed was added.
2. **Section EE of `test_ase_campaign_1462` names its simulators by fixed paths**
   (`EEBINS`: `/usr/bin/ngspice` and an older build under the user's home), counts a
   missing one as a passed check (`ok:   EE0/<tag> SKIPPED`, no `skip:` line), and never
   runs the simulator `ngspice` resolves to. Reproduction: read `EEBINS` and the `EE0`
   line in that file. The user's present build is driven through a campaign only by rows
   NS of the new suite.

## Files in `/home/analog/gbs15/E/`

`run.sh` (one suite through `run_suites.sh`), `gx.sh` (one script through
`gated_xschem.sh`, any tree), `e_t1.sh`, `e_xs.py`, `verdict.tcl` (driver-shaped runs and
the driver's banner rule), `batch1.sh`, `batch2.sh` and their `.out`; `rs_*.out` (suite
runs), `gx_*.out`, `red_base_*.out`, `sab1_*.out`, `sab2_*.out`, `e_t1_*.txt`; the probes
`p_kind.tcl`, `p_seeded.tcl`, `p_width.tcl`, `p_nong.tcl` (the new suite with no simulator
on PATH: one `skip:`, `OVERALL: ok (1 checks)`) with their outputs; `noise/` (the two
decks of the noise measurement), `kind_user/`, `kind_distro/`.
