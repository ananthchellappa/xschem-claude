# Receipt E2-fix — stage E (issue 1920), the close pass

2026-12-05, 22:39 to 23:11 by the machine's clock. Clone `/home/analog/gopw` at `f834f1da3`;
`git diff` shows this pass only (beside it, untracked, the verifier's receipt and
`CREW_BRIEF.md`). Base build `/home/analog/gb15`: not needed and not touched (the red-first
runs want the product as the first pass left it, which is the clone's own commit; see "Red
first"). Probes, logs and helper scripts are in `/home/analog/gbs15/E/`, every file of mine
prefixed `c_`. Nothing is committed. No C file changed, so nothing was rebuilt: the product
change is Tcl.

The machine: load average 6 to 13, 16 to 17 GiB of memory available, 184 GB free on C: (read
before the throwaway copy was made). Every suite, probe and simulator run went through
`nice -n 15 ionice -c 3` (`c_run.sh`, `c_gx.sh`, the calls of `c_t1.sh` in `c_batch.sh`), one
heavy process at a time: the long batch ran in the background of the tool, one suite after
the other, and I wrote documents beside it and started nothing. Nothing started xschem with
the inherited DISPLAY: suites through `run_suites.sh`, probes through `gated_xschem.sh`, both
with `env -u DISPLAY AUDIT_DISPLAY=private`; the driver-shaped display chunks under
`xvfb-run -a -n 360` and `-n 370`. The full regression was not run. The throwaway copy
`/home/analog/gopwx` was made, used for the breaks below and removed; the path no longer
exists. No binary inside the user's ngspice trees was called by its path, and nothing was
written there.

"user" below is `ngspice` on PATH (`/home/analog/.local/bin/ngspice`, `ngspice-54`); "45.2" is
a run with `env "PATH=/usr/bin:/bin:$PATH"`.

## What changed

Product:

- `src/ase.tcl`: `ase::seed_source` (new: where the seed of a bench's decks comes from, as
  `{how value}` with `how` one of `campaign`, `options`, `fresh`, `default`, `none`);
  `ase::campaign_seed_fresh` (new, the adapter hook's reader); `ase::stimuli_seeded` and
  `ase::stimuli_seed_report` ask `ase::seed_source` (both take the netlist text as a new last
  argument, the report carries the keys `how` and `seed` and hands the adapter's sentence
  proc a fourth argument); `ase::campaign_noseed_note` takes the simulator and the state and
  `ase::campaign_notes` hands them over. In the ngspice adapter: `campaign_seed_fresh` (new
  hook, registered: the word `random`), `noise_seed_sentences` (a fourth argument, two new
  sentences, the places a seed is set named in the third).
- `src/ase_window.tcl`: `ase::ui::nz_texts` asks the report with the netlist the next run
  renders from (`ase::ui::optsheet_netlist_text`).
- `src/startup_quiz_bank.tcl`: one question, `run-default-seed` (kind `myth`, topic `ASE-L
  run checks`).

Suites:

- `tests/headless/sim_kind.tcl`: `::sim_kind_bound`, `sim_kind_bounded` (new),
  `sim_kind_banner` and `sim_kind_run` bounded through it.
- `tests/headless/test_ase_real_sim_1920.tcl`: `r_dump_why` (the reason of the D/BG skip
  line), rows K4, K5, NS6 to NS10 (new), the literal of NS5, `ns_camp` takes options.
- `tests/headless/test_ase_campaign_1462.tcl`: section EE (the entry `path`, the `skip:`
  arm, the per-binary expectations of EE5 and EE6, row EE10), rows NT4b to NT4d (new), the
  literal of SR7b.
- `tests/headless/test_ase_trnoise_1466.tcl`: NS2, NS3 (moved), NS4b to NS4e (new).
- `tests/headless/test_ase_trnoise_gui_1467.tcl`: GS1, GS4 (moved), GS2b, GS2c (new).
- `tests/headless/test_ase_optier_0963.tcl`: the header's paragraph on time.

Documents: `doc/claude/issues/1920-…md` (the close pass, the limits, the open list, `open=8`
in the stamp), `doc/claude/specs/ase_l.md` ("Where the seed of a deck comes from", with the
table of the states and the sentences), `doc/claude/specs/ase_l_adapter_authors.md` (the
hook and the fourth argument), `doc/claude/specs/op_annotation.md` and
`doc/claude/TEST_LESSONS.md` §5 (the time, and two lessons).

## The cures

**1. The campaign note with a seed row in the bench's options (should 1).** Every point's
deck carries the bench's options, and `ase::campaign_shard_state` replaces the seed row only
by the campaign's own seed. So the note now reads the row through `ase::seed_source`. Which
value asks the simulator for a new seed at every start is the adapter's to say (hook
`campaign_seed_fresh`; no simulator's word is in core). Measured through `ase::campaign_run`
by rows NS6 to NS8 on both simulators, two points at one temperature, each campaign twice:

```
ngspice-54    options seed 5       5.17809e-01 at both points, in both runs; decks seed=5
              options seed random  4.84060e-01 4.98972e-01, then 4.78275e-01 5.06911e-01; decks seed=random
              Seed 500 over random 5.04887e-01 5.23462e-01, the same in run 2; decks seed=500, seed=501
ngspice-45.2  options seed 5       5.178092e-01 at both points, in both runs
              options seed random  4.546876e-01 4.795599e-01, then 5.087597e-01 5.011494e-01
              Seed 500 over random 5.048870e-01 5.234624e-01, the same in run 2
```

The two new notes say "what follows the seed", not "what the simulator draws": white and 1/f
noise do not follow the seed, and what they do under such a row I did not measure.

**2. The Tran footer with `seed random` in the options (should 2).** A new arm of
`noise_seed_sentences`. Row NS10 runs the bench three times through `ase::run_deck`: RTS
averages 3.25789e-03, 2.81445e-03, 3.85851e-03 on the user's build and 3.194332e-03,
2.773998e-03, 3.317672e-03 on 45.2, the deck carrying `.options seed=random` and no line of
ASE-L's. `seed=RANDOM` in capitals does the same on both (`c_rnd/up_out.txt`).

**3. The seed ASE-L adds to an ordinary run (should 3).** `ase::seed_source` answers
`default` when no campaign is switched on and `ase::run_seed_line` writes its line; with the
campaign condition, as the verifier's trial had it. Two things beyond the trial: the form
hands over the netlist the next run renders from, so a bench whose netlist sets the seed
itself (where the deck gets no line of ASE-L's) is not told of one (row GS2c reads that in
the form, NS4d in core); and the sentence says whose seed it is and where to set another.
Row NS9 on both simulators: the deck carries `.options seed=1`, two runs give one RTS average
(3.24354e-03 on the user's build, 3.235846e-03 on 45.2), and `seed 2` in the options gives
another. Rows NS2 and NS3 of `test_ase_trnoise_1466` and GS1 and GS4 of
`test_ase_trnoise_gui_1467` moved as the verifier said; SR7 of `test_ase_campaign_1462` is
unchanged and green.

**4. Section EE of `test_ase_campaign_1462` (should 4).** A third entry, `path`, is the
command `ngspice` resolves to (`sim_kind_bin`). The two entries named by path are as they
were: no path into the user's trees was added or changed. Rows EE5 (`var()`) and EE6 (the
start-up file's `setseed`) owe each binary its own answer: for `path` EE5 takes it from the
version word (`var()` arrived in ngspice-46) and EE6 from `sim_kind_unseeded`; a version that
cannot be read or a kind that cannot be measured makes the row red, not green. An entry
that does not run prints `skip: EE1/<tag> to EE9/<tag> …` and scores nothing; `path` is
skipped by name when it is the binary an entry above ran, which is the case with 45.2 first
on PATH. Row EE10 holds that the simulator on PATH was run and that a skipped entry scored
no check. On the user's build the ten rows of the entry are green.

**5. The notes.** `sim_kind_banner` runs under the same bound as every other start
(`sim_kind_bounded`; row K5 puts a stand-in that sleeps first on PATH for one call and
shortens the bound). The `skip:` line of bands D and BG has three reasons in their own words
(`r_dump_why`; row K4); with the verifier's stand-in simulator first on PATH it now reads
"the `show` printer of the simulator on PATH could not be measured (NORUN:nodump), which row
K1 reports; what the product takes with it is not known" (`c_fake_real.out`). The time of
`test_ase_optier_0963` with 45.2 is written in the suite's header, the spec and the lessons
as its order of size (under a second and about half a minute for one run of the bench,
seconds and minutes for the suite, near or past the bound of `run_suites.sh`, longer under
load) with the day and the conditions, and no figure in seconds. This pass measured 12 s on
the user's build and 167 s on 45.2 at load 6 to 9, which is below the range the first pass
wrote down; that is the reason no range is written. The Tran footer's sentence for a deck
with no seed names the two places a seed is set.

## The sentences, for the user to ratify

As they read on screen. The first two are in the note line of the Campaign form and in the
run's log; the other three under the noise table of the Tran form (shown for RTS noise;
with a random source the subject is "Random sources" or "Random sources and RTS noise" and
the verb is plural).

1. `campaign: this campaign has no seed of its own and the bench's options set seed to 5,
   which every point's deck carries: what follows the seed is drawn the same at every point
   and on every run; give the campaign a seed and each point gets its own draw, the same on
   every run`
2. `campaign: this campaign has no seed of its own and the bench's options set seed to
   random, which every point's deck carries: what follows the seed is drawn afresh at every
   point and on every run; give the campaign a seed and each point gets its own draw, the
   same on every run`
3. `RTS noise repeats exactly under the seed ASE-L adds to the deck (seed=1) because the
   bench sets none; set seed in Simulation > Options… to choose another.`
4. `RTS noise is drawn afresh on every run, because the bench's options set seed to random;
   give seed a number there (Simulation > Options…) and it repeats exactly.`
5. `RTS noise repeats exactly under a seed (the Seed field of Simulation > Campaign…, or
   seed in Simulation > Options…); with none in the deck ngspice 45.2 draws it afresh on
   every run and a build that seeds its start-up stream from rndseed draws the same on every
   run.` (the first pass's sentence with the parenthesis added)
6. The tip-of-the-day question `run-default-seed`, a myth (answer False): "With no seed set
   anywhere, an ordinary ASE-L run draws RTS noise and random sources afresh every time, so
   two runs of the same bench differ." Its explanation: "ASE-L adds ".options seed=1" to the
   deck of a run whose bench sets no seed, so they repeat exactly, and the line under the
   Tran form's noise table says so. Set seed in Simulation > Options... to choose another;
   with seed set to random there they are drawn afresh on every run, and the line says that
   instead. The points of a campaign carry the campaign's Seed, not this one."

What sentence 3 calls the default seed is "the seed ASE-L adds to the deck (seed=1)", the
words the options preview already uses for the same line ("added by ASE-L so this run
repeats exactly; set seed yourself to choose another", `ase::opt_preview`). Sentences 3 to 5
name no simulator but the fifth, which keeps the two names its sibling sentences have; each
is true on both simulators as read below.

## Every changed sentence, read in its form and held against runs

`c_read.tcl` on a private display (`c_read_user.out`, `c_read_distro.out`; run again on
the final files, with the same answers): one bench with a
value the simulator draws (`agauss`) and one RTS source; the bench's options with no seed
row, with `seed 5` and with `seed random`; for each an ordinary run (three times, through
`ase::netlist` and `ase::run_deck`), a campaign with the Seed field empty and one with Seed
500 (each twice, by the Campaign form's own Run command, `ase::ui::camp_run`). The Tran
form's footer, the Campaign form's note line and the label beside the Seed field are read
from their widgets, and the probe prints one verdict per sentence with what it compared.
Twenty-one verdicts on each simulator, every one `true`:

```
options        run                    form     says                           the runs (ngspice-54 / ngspice-45.2)
no seed row    ordinary               footer   repeats, seed ASE-L adds       1 RTS average in 3 runs, deck seed=1 / the same
no seed row    campaign, Seed empty   note     what each kind draws           1 value in 2 points x 2 runs / 4 values
                                      footer   under a seed; none: each kind  1 RTS average / 4
no seed row    campaign, Seed 500     note     seeded from 500, 500+N         points differ, run 2 repeats, decks 500, 501 / the same
                                      footer   repeats under the seed         run 2 repeats / the same
seed 5         ordinary               footer   repeats under the seed         1 RTS average in 3 runs, deck seed=5 / the same
seed 5         campaign, Seed empty   note     the same at every point        1 value in 2 points x 2 runs / the same
                                      footer   repeats under the seed         run 2 repeats / the same
seed 5         campaign, Seed 500     note, footer as for no seed row         decks 500, 501 / the same
seed random    ordinary               footer   afresh on every run            3 RTS averages in 3 runs / the same
seed random    campaign, Seed empty   note     afresh at every point          4 values / the same
                                      footer   afresh on every run            4 RTS averages / the same
seed random    campaign, Seed 500     note, footer as for no seed row         decks 500, 501 / the same
```

The label beside the Seed field reads "leave it empty and nothing here seeds what the
simulator draws for itself" in all six campaign cells and claims nothing about the draws.

## Red first, and the breaks made on purpose

All in the throwaway copy `/home/analog/gopwx`, on the user's build (`c_red1_*.out`,
`c_red2_*.out`; `c_red2.py` starts every break from the clone's files, so one is in at a
time).

With the product as the first pass left it (`src/ase.tcl`, `src/ase_window.tcl` of the
commit) and the suites of this pass: `test_ase_real_sim_1920` NS5, NS6, NS7, NS9, NS10 red
(and K5, with the bound taken out of `sim_kind_banner`); `test_ase_trnoise_1466` NS2, NS3,
NS4b, NS4c, NS4d, NS4e; `test_ase_campaign_1462` SR7b, NT4b, NT4c; `test_ase_trnoise_gui_1467`
on a display GS1, GS2b, GS2c, GS4. NS8 and NT4d are green there: they hold what must not
change (the campaign's own seed over an options row; an options row the simulator refuses).

One line of the cure taken out:

- the campaign condition of the default seed in `ase::seed_source`: NS4c, NS4d, SR7, SR7b;
- the second call for an adapter whose sentence proc takes three arguments: NS4e;
- the netlist handed to the report in `ase::ui::nz_texts`: GS2c;
- the adapter's `campaign_seed_fresh` answering 0: NS4b, NS4e, NT4c, NS7, NS10;
- `r_dump_why` with one reason for every printer that is not sound, as it was: K4;
- section EE without the entry `path` and with a missing binary scored as it was
  (`ok: … SKIPPED`, a counted pass): EE10, `{0 1}` against `{1 0}`.

Not shown red: the per-binary expectations of EE5 and EE6 for the entry `path` on a
simulator of the other kind (with 45.2 first on PATH the entry is skipped as the binary
`apt` ran; a 45.2 at another path was not tried).

## Suites

Through `tests/headless/run_suites.sh` (`c_batch.sh`, verdicts in `c_batch.out`); "nogui" is
`--nogui`, "gui" a private Xvfb with openbox. Final versions of the files, except where
said.

| suite | arm | simulator | verdict |
|---|---|---|---|
| test_ase_real_sim_1920 | nogui, gui | user | ALL PASS (21 checks) each |
| test_ase_real_sim_1920 | nogui, gui | 45.2 | ALL PASS (15 checks) each, 1 skip line (bands D and BG) |
| test_ase_campaign_1462 | nogui, gui | user | ALL PASS (175 checks) each |
| test_ase_campaign_1462 | nogui, gui | 45.2 | ALL PASS (165 checks) each, 1 skip line (the entry `path` is the binary `apt` ran) |
| test_ase_trnoise_1466 | nogui, gui | user, 45.2 | ALL PASS (84 checks) each |
| test_ase_trnoise_gui_1467 | nogui | user, 45.2 | ALL PASS (19 checks) each |
| test_ase_trnoise_gui_1467 | gui | user, 45.2 | ALL PASS (65 checks) each |
| test_ase_campaign_gui_1464 | nogui | user, 45.2 | ALL PASS (78 checks) each |
| test_ase_campaign_gui_1464 | gui | user, 45.2 | ALL PASS (163 checks) each |
| test_ase_run_seed | nogui | user | ALL PASS (14 checks), 1 skip (RS5b) |
| test_ase_run_seed | nogui | 45.2 | ALL PASS (15 checks) |
| test_ase_optier_0963 | nogui | user | ALL PASS (111 checks), 12 s |
| test_ase_optier_0963 | nogui | 45.2, SUITE_TIMEOUT=1200 | ALL PASS (111 checks), 167 s at load 6 to 9 |
| test_startup_quiz | nogui, gui | user | ALL PASS (324 checks), ALL PASS (409 checks) |
| test_issue_stamp | nogui | user | ALL PASS (102 checks) |
| test_registered_banner_1626 | nogui | user | ALL PASS (10 checks) |
| test_suite_watchdog_1403 | nogui | user | ALL PASS (40 checks) |
| test_home_isolation | nogui | user | ALL PASS (123 checks) |
| test_audit_classifier | nogui | user | ALL PASS (75 checks) |

Those are every suite that names a proc or a helper this pass changed
(`/usr/bin/grep -l` over `tests/headless/*.tcl` for `stimuli_seed_report`, `stimuli_seeded`,
`campaign_notes`, `campaign_noseed_note`, `noise_seed_sentences`, `seed_source`,
`campaign_seed_fresh` and `sim_kind`), the two the brief asks for always, and the ones that
read the driver's lists or the launchers. No run timed out. One red on the way:
`test_startup_quiz` row A11 with the new question written as a true statement (both arms,
the first run of the batch); it is a myth now and the suite was run again.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

**Driver-shaped** (`c_t1.sh`, the fix agent's runner under another name, with its stand-in
`e_xs.py`; each list given by its absolute path, and every chunk reports `left=0`). All
`T1-PASS` with the whole-line banner:

- user, without a display (`c_t1_hu.txt`): `test_ase_real_sim_1920` (21),
  `test_ase_campaign_1462` (175), `test_ase_trnoise_1466` (84), `test_ase_trnoise_gui_1467`
  (19), `test_ase_campaign_gui_1464` (78), `test_ase_run_seed` (14, one skip),
  `test_ase_optier_0963` (111), `test_startup_quiz` (324), `test_issue_stamp` (102), then
  `test_no_untitled_litter` (19, its three usual skips).
- user, display (`c_t1_du.txt`): `test_ase_real_sim_1920` (21), `test_ase_trnoise_gui_1467`
  (65), `test_ase_campaign_gui_1464` (163), `test_startup_quiz` (409), then
  `test_no_untitled_litter` (22).
- 45.2, without a display (`c_t1_hd.txt`): `test_ase_real_sim_1920` (15, one skip),
  `test_ase_campaign_1462` (165, one skip), `test_ase_trnoise_1466` (84),
  `test_ase_trnoise_gui_1467` (19), `test_ase_campaign_gui_1464` (78), `test_ase_run_seed`
  (15), then `test_no_untitled_litter` (19).
- 45.2, display (`c_t1_dd.txt`): `test_ase_real_sim_1920` (15, one skip),
  `test_ase_trnoise_gui_1467` (65), `test_ase_campaign_gui_1464` (163), `test_startup_quiz`
  (409), then `test_no_untitled_litter` (22).

`test_ase_optier_0963` was not started driver-shaped with 45.2 in this pass (the verifier
did; here it ran under `run_suites.sh`). The runner reports two new files in the tree: this
receipt, written while a chunk ran, and `tests/headless/results/test_statusmsg_hold_0248.log`
after `test_no_untitled_litter` on the display arm, which that suite's own rows make and git
ignores. `git status --short --ignored | /usr/bin/grep '~'` is empty, and
`tests/headless/.scratch` holds nothing.

## Not measured, or not done

- What white and 1/f noise do under `seed random` or a number in the bench's options: the
  two new campaign notes claim only "what follows the seed".
- `test_ase_optier_0963` and `test_ase_run_seed` on a display (registered without one; the
  first hangs there, issue 1375).
- The breaks on 45.2 (the user's build only).
- Section EE's entry `path` on a simulator of the first kind that is not `/usr/bin/ngspice`.
- A clone on a path with a capital letter. Two lanes of the driver at once.
- No pixel was looked at: the Campaign form with the taller note and the Tran form with the
  longer footer are for the user's eyes (the verifier measured the Campaign form).
- The verifier's notes 6 (what the pin of section R gave up), 8 (the look) and 10 (ASE-L's
  own draws repeat without a Seed), and the third blemish of note 5 (with no simulator on
  PATH the suite skips NS1, whose sentence needs none) are left as they are and listed in
  the issue's open list.

## Decisions that are the user's

1. The six texts above.
2. Should the product measure which kind of simulator it has, and say only the half that
   applies? Not built.
3. Should ASE-L seed a campaign with no seed itself on a simulator that starts from a fixed
   value? Not built.
4. Should the note say that the values ASE-L draws itself repeat without a Seed?
5. The look of the two forms.

## New defects

1. **The Tran footer of a bench with a campaign switched on and no Seed says nothing of the
   seed a single run carries.** `ase::seed_source` answers `none` there, which is what the
   campaign's points carry, and the footer is the sentence of a deck with no seed; a single
   run of that bench (Netlist and Run) carries `.options seed=1`. The sentence is
   conditional ("with none in the deck") and so not untrue, but it leaves the single run
   unsaid. Reproduction: `c_say.out`, the line `[campaign-no-seed] source=<none {}>
   seeded=0 line=<.options seed=1>` (`c_say.tcl` through `gated_xschem.sh --nogui`).
2. **A seed row the simulator refuses (0, a value past its range) is told the sentence of a
   deck with no seed**, which names "seed in Simulation > Options…" as a place to set one,
   to a user who did set it there. Reproduction: the lines `[ordinary-seed-0]` of
   `c_say.out`. Whether the options sheet says elsewhere that the value is refused I did
   not look.
3. **Row A11 of `test_startup_quiz` stood exactly at its limit**: a third of the true/false
   questions must be false, and before this pass it was 22 of 66. A seventh `shipped`
   question (answer True) made it red, which is why the new question is a myth. The next
   crews' questions meet the same row.

## Files in `/home/analog/gbs15/E/` (mine: `c_*`)

`c_run.sh`, `c_gx.sh` (one suite through `run_suites.sh`, one script through
`gated_xschem.sh`); `c_t1.sh` (driver-shaped, a copy of `e_t1.sh` that writes `c_` files;
the list is given by its absolute path), `c_list_*.txt`, `c_t1_*.txt`, `c_m/`; `c_batch.sh`
and `c_batch.out`; `c_rs_*.out`; `c_say.tcl`, `c_say.out` (what `ase::seed_source` answers
and what the forms then say, no simulator started); `c_read.tcl`, `c_read_user.out`,
`c_read_distro.out`; `c_red1.sh`, `c_red1_*.out`, `c_red2.py`, `c_red2.sh`, `c_red2_*.out`;
`c_fake_real.out`; `c_rnd/` (the deck with `seed=RANDOM` and its runs);
`c_gx_real_nogui_user.out`, `c_gx_real_nogui_distro.out`, `c_gx_camp_nogui_distro.out` (the
suites' own output with their `MEASURE` lines).
