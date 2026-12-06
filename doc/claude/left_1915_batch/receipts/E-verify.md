# Receipt E-verify — stage E (issue 1920), the verification

2026-12-05, 22:20 to 22:38 by the machine's clock. Clone `/home/analog/gopw` at `f834f1da3`
(the fix is its last commit), clean before and after; this receipt is my only write there.
Base build `/home/analog/gb15`, run and never edited. Probes, logs and helper scripts are in
`/home/analog/gbs15/E/`, every file of mine prefixed `v_`. Nothing is committed. I changed no
product code and no suite in the clone.

The machine: load average 11 to 14, 16 to 17 GiB of memory available, 184 GB free on C:
(read before the throwaway copy was made). Every suite, probe and simulator run went through
`nice -n 15 ionice -c 3` (`v_run.sh`, `v_gx.sh`, the calls of `v_t1.sh`), one heavy process at
a time; three long runs went in the background of the tool while I read code and started
nothing beside them. Nothing started xschem with the inherited DISPLAY: suites through
`run_suites.sh`, probes through `gated_xschem.sh`, both with `env -u DISPLAY
AUDIT_DISPLAY=private`; the driver-shaped display chunk under `xvfb-run -a -n 350`. The full
regression was not run. The throwaway copy `/home/analog/gopwx` was made, used for the breaks
below and removed; the path no longer exists.

"user" below is `ngspice` on PATH (`/home/analog/.local/bin/ngspice`, reports `ngspice-54`);
"45.2" is a run with `env "PATH=/usr/bin:/bin:$PATH"`.

## What holds

**Driver-shaped with 45.2, the fix agent's LEFT list.** `v_t1.sh` is a copy of the fix
agent's `e_t1.sh` (same stand-in `e_xs.py`), writing `v_` files. I read both before using
them: the binary is started with cwd `tests/`, the script named relative to it, `$PWD` =
`tests/` on the arm without a display and one lane folder plus `--logdir` on the display arm,
and `XSCHEM`, `V_PWD`, `V_ROOT` are taken out of the case's environment. Two things differ
from `tests/run_regression.tcl` and neither touches these suites: `T1_LOG_TAG` is not set, and
the home is a kept custom directory instead of the run's throwaway. One trap of the stand-in:
it `cd`s to the clone before it opens the list, so a list given by a relative path prints
`chunk done ran=0 left=0` and exits 0 with nothing run (my first call did; `v_t1_h1d.run`).
Results, all `T1-PASS` with the whole-line banner:

- without a display, 45.2 (`v_t1_h1d.txt`, `v_t1_h2d.txt`): `test_ase_optier_0963` 111 checks
  in 267 s (X5 printed `simulator=ngspice-45.2 show-printer=unsound`, R7 green),
  `test_ase_campaign_1462` 161, `test_ase_trnoise_1466` 80, `test_ase_trnoise_gui_1467` 19,
  `test_ase_real_sim_1920` 8 and one `skip:` (bands D, BG), `test_ase_run_seed` 15 (RS5b ran),
  `test_op_dump_altshow` 71, `test_ase_campaign_gui_1464` 78.
- display, 45.2 (`v_t1_d1d.txt`): `test_ase_real_sim_1920` 8 and one `skip:`,
  `test_ase_trnoise_gui_1467` 63, `test_ase_campaign_gui_1464` 163, `test_op_dump_altshow` 71.

With the fix agent's runs that is every registered arm of every changed suite on both
simulators. No file was left in the tree.

**The rows not shown red by the fix agent**, each in the throwaway copy on the user's build:

- R7: the release `o_force {}` after R6 deleted: R7 red (`{c}`), nothing else, 110 pass
  (`v_rs_brk_r7_optier.out`).
- K2: `ase::cap_altshow_verdict` made to answer 0: K2, K3, D1, D3, D4, BG1 red
  (`v_rs_brk_23_real.out`).
- NS3: `ase::campaign_shard_seed` made to give every shard the campaign's seed: NS3 red
  (`{seed=500 seed=500}`, the two points equal), same file.
- K1: no tree change, a stand-in `ngspice` that prints one unexpected line and exits 0, first
  on PATH (`v_fake/ngspice`): `test_ase_real_sim_1920` 6 FAILED, K1 among them
  (`v_rs_fake_real.out`); `test_ase_run_seed` 4 FAILED: RS5, RS5b (`NORUN:novalue`), RS7, RS8
  (`v_rs_fake_runseed.out`).
- One break of my own for the rows of shape `d`: the dump request emitted after the transient
  as well and the operating point no longer kept last (`optier_post`, `op_last` in the deck
  renderer): D4 and BG2 red, 443 of the bandgap's numbers apart (`v_rs_brk_5_real.out`). So D4
  and BG2 do hold "the operating point's numbers", beside the fix agent's two sabotages
  (`sab1_real_user.out`, `sab2_real_user.out`, which I read and did not repeat).

**The claim that on the user's build a campaign with no seed gives every point the same
sample: reproduced, twice, through the product's own run path.**

- `v_mc.tcl` (a private display; `v_mc_user.out`, `v_mc_distro.out`, and `v_mc_base_user.out`
  on the base build for the sentences as they were): a bench with one value the simulator
  draws (`agauss`), one RTS source and an axis ASE-L draws itself (`normal` x3), run by the
  Campaign form's own Run command (`ase::ui::camp_run`), twice with the Seed field empty and
  twice with Seed 500; the note line, the Seed label and the Tran form's noise footer read
  from their widgets.

```
ngspice-54    no seed   every point, both runs:  simulator's draw 5.30213e-01, RTS average 3.31711e-03
              seed 500  5.04887e-01 5.23462e-01 4.62181e-01, the same in run 2; decks seed=500, 501, 502
ngspice-45.2  no seed   run 1 4.979115e-01 5.334427e-01 5.491104e-01, run 2 4.847169e-01 4.629175e-01 5.498258e-01
              seed 500  5.048870e-01 5.234624e-01 4.621806e-01, the same in run 2
```

- `v_bg.tcl` (`v_bg_user.out`): the shipped bandgap bench, which is a `tt_mm` bench with a
  Gaussian supply, two points at the same temperature through `ase::campaign_run` on the
  user's build. No seed: both points and both runs read supply 5.81563e-01 and VBG 1.16543e-02
  (a 2 us transient). Seed 500: 6.02042e-01 and 5.98197e-01, repeated in run 2. So the quiz
  question's "the same mismatch sample" is true of a real mismatch bench. Not run on 45.2 (a
  run of that bench is half a minute there).

The campaign note, the Seed label and the quiz question `campaign-no-seed` are true as read
on both simulators for a bench with no seed row in its options. The spec section is true
except for the bullet on the Tran form (finding 3). The note names the cure. The older
sentence of the seeded campaign about white noise also holds on both
(`v_rnd/white_out.txt`: the same average under no seed, 500 and 501 on the user's build,
another on every run on 45.2).

**`tests/headless/sim_kind.tcl`.** I found no way a wrong answer becomes a silent pass. No
simulator: the new suite prints one `skip:` and runs NS4 (the fix agent's `p_nong.out`);
`test_ase_run_seed` prints `skip: RS5 RS5b` (by reading). Unexpected output: `NORUN:*`, and every row that
asked goes red (K1, RS5b's `default` arm, X5 by `THE-KIND-WAS-NOT-MEASURED`; shown with the
stand-in above). Slow: each deck runs under `timeout 120`, a run that is cut gives `NORUN`
and red rows (by reading; not run). See finding 5 for three blemishes.

## Findings

1. **should — the campaign note is untrue on a bench whose options carry a seed row.**
   `v_optseed.tcl` (`v_optseed_user.out`, `v_optseed_distro.out`). `ase::campaign_notes`
   reads the campaign's Seed and not the options, and every point's deck carries the
   options row.
   - Options `seed random`, no campaign Seed, the user's build: the two points draw
     4.74512e-01 and 5.02181e-01, the next run 4.92624e-01 and 5.02149e-01, under a note that
     says a simulator that starts from a fixed seed "draws the same values at every point".
     This one is new with the change: the sentence before ("will differ the next time") was
     true there. `seed random` is the row the product's own comment above
     `ase::run_seed_default` calls the user's choice.
   - Options `seed 5`, no campaign Seed, 45.2: both points and both runs draw 5.178092e-01,
     under "nothing here seeds what the simulator draws for itself: a simulator that seeds
     itself anew at every start draws differently at every point". The sentence before was
     untrue there too.
   Not a blocker because the plain case (no seed anywhere) holds on both simulators. Cure:
   the no-seed arm of `ase::campaign_notes` looks for the seed option's row as
   `ase::run_seed_line` does and says what that row does (an honoured value: every point the
   same values on every run; `random`: afresh at every point); about fifteen lines and
   three rows, no window code.
2. **should — the Tran form's noise footer is untrue on the user's build for a bench with
   `seed random` in its options.** `ase::stimuli_seeded` answers 0 there (rightly: not a
   seed), so the footer is the no-seed sentence, which ends "a build that seeds its start-up
   stream from rndseed draws the same on every run". Measured with the simulator alone
   (`v_rnd/rnd_srandom.sp`, `v_rnd/out.txt`): on `ngspice-54` three runs give RTS averages
   3.08424e-03, 3.57920e-03, 3.21452e-03 and `rndseed` 249972, 393359, 453746. New with the
   change. (`seed=0`, refused with a warning, repeats there like no seed: the sentence holds.)
   Cure: one more arm in `noise_seed_sentences` and a way for `ase::stimuli_seed_report` to
   say "random"; about ten lines, two rows.
3. **should — the fix agent's defect 1, reproduced: the footer of an ordinary run speaks of
   "none in the deck" while the deck carries `.options seed=1`.** In the family: on 45.2 the
   user reads "ngspice 45.2 draws it afresh on every run" and the run repeats
   (`v_mc_distro.out`: RTS average 3.309226e-03 twice, the simulator's draw 5.302131e-01
   twice; on the user's build 3.31711e-03 twice). The spec section this stage added says an
   ordinary run carries the default seed; the form says the opposite of the same run. No row
   holds the footer against a run: NS5 of the new suite calls `noise_seed_sentences` with
   `seeded` 0 by hand. Cure measured in the throwaway copy: one line in
   `ase::stimuli_seeded`, `![ase::campaign_enabled $state] && [ase::run_seed_line $sim
   $state] ne {}`. The footer then reads "RTS noise repeats exactly under the seed."
   (`v_mc_cure2_distro.out`), four rows move (NS2, NS3 of `test_ase_trnoise_1466`; GS1, GS4
   of `test_ase_trnoise_gui_1467`) and `test_ase_campaign_1462` stays at 161. Without the
   campaign condition it is wrong: SR7 and SR7b go red, because a bench with a campaign and
   no seed would be called seeded (`v_rs_cure_*.out` against `v_rs_cure2_*.out`).
4. **should — the fix agent's defect 2, confirmed and sized: section EE of
   `test_ase_campaign_1462`.** In the family: its rows are tied to two binaries named by
   path (`/usr/bin/ngspice` and an older build in the user's home, which exists and is
   started by its path), neither is what `ngspice` resolves to, and a missing one is counted
   as a passed check with no `skip:` line. In the throwaway copy a third entry, `path [lindex
   [auto_execok ngspice] 0]`, gives `ALL PASS (171 checks)`: the ten rows are green on
   `ngspice-54` (`v_rs_ee_path_user.out`). So the cure is three lines and a `skip:`.
5. **note — `sim_kind.tcl`, three blemishes.** With the kind not measured the skip line of
   bands D and BG says "has an unsound `show` printer (measured: NORUN:nodump)" with an empty
   simulator name: the wrong reason, beside a red K1 (`v_rs_fake_real.out`). `sim_kind_banner`
   starts the simulator with no `timeout`, the only unbounded start in the helper. With no
   simulator the suite skips NS1, whose sentence half needs none.
6. **note — what the pin of section R gave up.** R3, R4, R5 assert what they asserted; that
   is not a weakening. But R1, R2 and R6 passed unforced on the user's build before (the
   baseline's reds were R3 to R5 only) and now run on forced `c` alone: for shape `d` on a
   real run nothing holds "both results in the one file" or "the viewer opens on the
   transient". And with 45.2 no row runs a real deck with the shape left to itself any more;
   K3 and X5 hold the choice only.
7. **note — the written time is already passed.** 267 s driver-shaped at load 12, against
   "185 to 262 s" in the suite's header, the spec and the lessons.
8. **note — the forms, measured, for the user's eyes.** Campaign form with the Seed field
   empty: 706 x 430 px, on the base build 715 x 379 (the note 106 px tall against 55); with a
   seed 706 x 481 against 715 x 481.
9. **note — read as an ADE-L user.** The note says "a simulator that seeds itself anew" and
   "one that starts from a fixed seed" and does not say which the user's is; the helper finds
   out with two starts of a five-line deck. The Tran footer names the builds by an internal
   property ("seeds its start-up stream from rndseed", vocabulary the sibling sentences had
   already) and names the cure as "under a seed" without saying where one is set.
10. **note — ASE-L's own draws.** With an axis ASE-L draws (`normal` x3) and no Seed the
    three values are 931.29, 1029.71, 881.089 in every run on both simulators: the sampler
    falls back to seed 1 (`ase::campaign_axis_values`). The note is silent on it and not
    untrue; a user who reads "this campaign has no seed" may expect those to differ too.

## Not measured

The breaks for R7, K2, NS3 and the dump on 45.2 (the user's build only). The bandgap campaign
on 45.2. A simulator that is slow or hangs. A clone on a path with a capital letter (the
`skip:` of bands D and BG is by reading; the scratch root is inside the tree, so the driver's
clone at a lower-case path runs them). `test_ase_optier_0963` on a display (registered
without one). Two lanes of the driver running the new suite at the same moment (by reading
they share no file). The suites driver-shaped on the user's build (the fix agent did). No
pixel was looked at.

## Decisions that are the user's

1. Should the product measure which kind of simulator it has and say only the half that
   applies (the fix agent's first)? Two starts of the simulator answer it.
2. Should ASE-L seed a campaign with no seed on a simulator that starts from a fixed seed?
   Measured on the shipped bandgap bench: both points are one sample there today.
3. The words of the three sentences; and, if finding 3 is cured, what the footer calls the
   seed the user did not set ("under the seed", or the default by its number).
4. The look of the Campaign form with the taller note and of the Tran footer with the longer
   sentence.
5. Whether the note should say that the values ASE-L draws itself repeat without a Seed
   (finding 10).

## Files in `/home/analog/gbs15/E/`

`v_t1.sh`, `v_list_*.txt`, `v_t1_*.txt`, `v_t1_*.run`, `v_m/` (driver-shaped runs and their
logs; `v_home_*`, `v_lane_*`, `v_logdir_*`, `v_stamp_*` are their folders); `v_run.sh` and
`v_rs_*.out` (suites through `run_suites.sh`, any tree); `v_gx.sh` (one probe through
`gated_xschem.sh`); `v_mc.tcl`, `v_bg.tcl`, `v_optseed.tcl` with their `.out`; `v_rnd/` (the
decks of no seed, 0, random and 7 and of white noise, `run.sh`, `out.txt`, `white_out.txt`);
`v_fake/ngspice` (the stand-in simulator); `v_product.diff`, `v_suites1.diff` (the change as
I read it).
