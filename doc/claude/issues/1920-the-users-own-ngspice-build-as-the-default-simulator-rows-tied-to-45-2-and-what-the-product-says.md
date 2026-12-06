# 1920 — The user's own ngspice build as the default simulator: rows tied to 45.2, and what the product says

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=6`

Stage E of the batch `doc/claude/left_1915_batch/`. It cures no item of issue 1915: it comes
from the driver's baseline run of that batch (2026-12-05) and its triage. Since that day the
command `ngspice` on the development machine is the user's own build (it reports
`ngspice-54`); the distribution's 45.2 is still installed as `/usr/bin/ngspice`. The gate
before had run on 45.2. Measurements, probes and runs: receipt
`doc/claude/left_1915_batch/receipts/E-fix.md`.

## What was wrong

The two simulators differ in two ways ASE-L meets, and the product handled both correctly.
What was wrong were rows, one gap in the gate, and three sentences of the product.

1. **The `show` printer.** It is sound on the user's build and unsound on 45.2 (a PWL list
   printed again under every other waveform keyword). `ase::op_save_tier` therefore asks
   for device operating-point numbers with one dump beside the results file (shape `d`)
   on the user's build and with one request per number (shape `c`, reason `dumpunsound`)
   on 45.2. Rows R3, R4, R5 and X5 of `test_ase_optier_0963` expected shape `c` outright.
2. **A deck with no seed.** The user's build seeds its start-up stream from a fixed value
   and draws the same values on every run; 45.2 seeds itself from the process id and
   draws afresh. The control of row RS5 of `test_ase_run_seed` expected two unseeded runs
   to differ.
3. **No registered row ran shape `d` on a real simulator**, and `test_op_dump_altshow`
   (the dump on a stand-in simulator) was in no list of `tests/run_regression.tcl`. With
   the user's build as `ngspice`, shape `d` is the shape every run of the user takes.
4. **Three sentences described 45.2 only** and are untrue on the user's build:
   - `ase::campaign_notes`, for a campaign with no seed: "anything the simulator draws for
     itself will differ the next time it is run". On the user's build it does not differ,
     and more than that: every point of the campaign draws the same values. Measured through
     `ase::campaign_run`, two points, two runs: one value four times.
   - `ase::ui::lbl_camp_seed_why`, beside the Seed field of the Campaign form: "leave it
     empty and anything the simulator draws for itself differs every run".
   - `noise_seed_sentences` of the ngspice adapter, under the Tran form's noise table on
     a bench with no seed: "RTS noise repeats only when a seed is set" (and the same for
     random sources). Measured with one `trrandom` and one RTS source, two runs each: the
     same averages on the user's build, other averages on 45.2.

## What was built

- **`tests/headless/sim_kind.tcl`** (new helper, not a suite): `sim_kind_show` and
  `sim_kind_unseeded` measure which kind the simulator on PATH is, with decks of their own
  and no proc of the product; `sim_kind_banner` names it; `sim_kind_draw` and
  `sim_kind_run` run one deck. Each run is bounded with `timeout`.
- **`test_ase_optier_0963`**: section R is pinned on shape `c` (`o_force c` before R1,
  released after R6), as sections B and M pin theirs: it is about issue 0964 in that
  shape. New row R7 holds that the pin comes off again. Row X5 expects `d dump` on a sound printer and `c dumpunsound` on an unsound one,
  by `sim_kind_show`, and prints which simulator it ran on. The header says how long the
  suite takes on each and that 45.2 needs `SUITE_TIMEOUT=1200`.
- **`test_ase_run_seed`**: the control of RS5 is another seed in the line's place (it draws
  another value, twice the same), which holds on both kinds. The old control is row RS5b:
  it runs where a deck with no seed draws afresh and prints a `skip:` naming the simulator
  where it does not.
- **`test_ase_real_sim_1920`** (new suite, both arms): bands K (the kind, and that the
  product's probe and choice follow it), D (shape `d` on a real run of one transistor), BG
  (shape `d` on the shipped bandgap bench), NS (the three sentences against campaigns and
  decks that are run).
- **`test_op_dump_altshow`** prints the completion banner the driver wants and is
  registered on both arms, before `test_no_untitled_litter`.
- **The product** (`src/ase.tcl`, `src/ase_window.tcl`): `ase::campaign_noseed_note` (new)
  holds the sentence `ase::campaign_notes` says for a campaign with no seed: nothing here
  seeds what the simulator draws for itself; a simulator that seeds itself anew at every
  start draws differently at every point and on every run, one that starts from a fixed
  seed draws the same values at every point; a seed gives each point its own draw, the
  same on every run. `ase::ui::lbl_camp_seed_why` says only what holds on both.
  `noise_seed_sentences` says, for the kinds a seed repeats on a bench with none, what
  each build does. The comment above `ase::run_seed_default` no longer says an unseeded
  shard is "its own sample".
- A tip-of-the-day question (`campaign-no-seed`), the spec (`doc/claude/specs/ase_l.md`,
  "What ASE-L says about a run with no seed"; `doc/claude/specs/op_annotation.md`, the
  paragraph after shape `d`'s own kind), a note at FAQ Q93, a lesson in
  `doc/claude/TEST_LESSONS.md` §5.

## Rows

| row | what it holds |
|---|---|
| `X5`, `R7` of `test_ase_optier_0963` | the shape taken on the real bench follows the printer the suite measured, the short form for nobody; section R leaves nothing forced behind it |
| `RS5`, `RS5b` of `test_ase_run_seed` | the default seed line is read (another seed, another draw); two unseeded runs differ where the simulator draws afresh |
| `K1`–`K3` of `test_ase_real_sim_1920` | the kind is measured; the product's probe agrees; the product's choice follows |
| `D1`–`D4` | the dump on a real run: the deck, the file, the five numbers through the annotation's reader, equal to shape `c`'s, read from the dump, the operating point's when a transient follows |
| `BG1`, `BG2` | the bandgap bench with nothing forced: every number read, each equal to shape `c`'s |
| `NS1`–`NS5` | the three sentences word for word, and each half against campaigns and decks run on the installed simulator |
| `GR1d` of `test_ase_campaign_gui_1464` | the Campaign form with the Seed field emptied: its own note line and the label beside the field |
| `NT4`, `SR6b`, `SR7b` of `test_ase_campaign_1462`; `NS2`, `NS3` of `test_ase_trnoise_1466`; `GS1`, `GS4` of `test_ase_trnoise_gui_1467` | the sentences as literals |

Red first: NS1, NS2, NS4 and NS5 of the new suite, GR1d and the literal rows fail on the
build before the change; with the reading of the dump broken (`op_annot::opdump_autofill`
answering at once) D2, D3, D4, BG1 and BG2 fail; with the `d` arm of `ase::op_save_tier`
taken out K3, D1, D3, D4 and BG1 fail, and X5 and Z6 of `test_ase_optier_0963`.

## Limits

- Bands D and BG run only where the `show` printer is sound. With 45.2 first on PATH they
  print one `skip:` line; what the product takes there is held by K3 and X5.
- The kind of a simulator is measured by the suites, not by the product: the product says
  what each kind does and does not know which it has.
- `sim_kind.tcl` asks about the simulator `ngspice` resolves to and no other.
- `test_ase_optier_0963` takes minutes with 45.2 first on PATH (one run of the bandgap
  bench is half a minute there). Nothing it checks was shortened.

## Open

1. **The user's decision: should the product know which kind of simulator it has?** One
   more start of the simulator in the capability probe (two draws with no seed) would let
   the campaign note and the noise sentence say only the half that applies. Built here is
   the variant that needs no ruling: sentences true on both.
2. **The user's decision: what a campaign with no seed should DO on a simulator that
   starts from a fixed seed.** There every point draws the same values, so a Monte Carlo
   campaign with no seed shows no spread from the simulator's own draws. ASE-L could seed
   such a campaign itself and say which seed it took. Today it says what happens and
   names the cure.
3. **The words of the three sentences are the user's to ratify** (the forms' strings are,
   by the note above them in `src/ase_window.tcl`).
4. **Defect, not cured here: the Tran form's noise section does not know the run's default
   seed.** `ase::stimuli_seeded` counts a campaign's seed and a seed row of the options,
   not the line `ase::run_seed_line` writes into every ordinary run. So for an ordinary
   run the section speaks of a bench with no seed, while the deck carries `.options
   seed=1` and RTS noise and random sources repeat on both simulators. Row NS2 of
   `test_ase_trnoise_1466` asserts `seeded 0` for such a bench, and NS3 the sentence for
   a bench with no seed.
5. **Defect of a suite, not cured here: section EE of `test_ase_campaign_1462` names its
   simulators by fixed paths** (`/usr/bin/ngspice` and one older build in the user's
   home), scores a missing one as a passed check (`ok:   EE0/… SKIPPED`), not as a
   `skip:` line, and never runs the simulator `ngspice` resolves to.
6. **Not examined:** what 45.2 spends half a minute on in one run of the bandgap bench
   where the user's build needs under a second.
