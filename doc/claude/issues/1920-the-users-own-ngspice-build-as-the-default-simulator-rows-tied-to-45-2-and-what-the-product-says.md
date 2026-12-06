# 1920 — The user's own ngspice build as the default simulator: rows tied to 45.2, and what the product says

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=7`

Stage E of the batch `doc/claude/left_1915_batch/`. It cures no item of issue 1915: it comes
from the driver's baseline run of that batch (2026-12-05) and its triage. Since that day the
command `ngspice` on the development machine is the user's own build (it reports
`ngspice-54`); the distribution's 45.2 is still installed as `/usr/bin/ngspice`. The gate
before had run on 45.2. Measurements, probes and runs: receipts
`doc/claude/left_1915_batch/receipts/E-fix.md`, `E-verify.md` (the verification, which
found the four holes of "The close pass" below) and `E2-fix.md` (their cure).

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

## The close pass (receipt `E2-fix.md`)

The verifier found the three sentences true for a bench with no seed anywhere and untrue
in three other states of the seed, and one section of a suite that never ran the
simulator on PATH. All four are cured.

1. **A seed row in the bench's own options, under a campaign with no seed.** Every
   point's deck carries the options, so the note of a campaign with no seed described
   decks that did not exist. With `seed random` there the points drew afresh on the
   user's build under "draws the same values at every point"; with `seed 5` they drew the
   same on 45.2 under "draws differently at every point". `ase::campaign_noseed_note` now
   takes the simulator and the state and says what the row does: "this campaign has no
   seed of its own and the bench's options set seed to 5, which every point's deck
   carries: what follows the seed is drawn the same at every point and on every run; give
   the campaign a seed and each point gets its own draw, the same on every run", and for
   `random` "... is drawn afresh at every point and on every run; ...".
2. **`seed random` in the options, in the Tran form.** The footer said what a deck with no
   seed does ("a build that seeds its start-up stream from rndseed draws the same on every
   run"), and three runs on the user's build differ. It now says: "RTS noise is drawn
   afresh on every run, because the bench's options set seed to random; give seed a number
   there (Simulation > Options…) and it repeats exactly."
3. **The seed ASE-L adds to an ordinary run** (Open 4 of the first pass).
   `ase::stimuli_seeded` did not count the line `ase::run_seed_line` writes, so the footer
   spoke of a deck with no seed over a deck that carried `.options seed=1`. It now says:
   "RTS noise repeats exactly under the seed ASE-L adds to the deck (seed=1) because the
   bench sets none; set seed in Simulation > Options… to choose another." The form asks
   with the netlist the next run renders from, so a netlist that sets the seed itself is
   not told of a seed ASE-L adds.
4. **Section EE of `test_ase_campaign_1462`** (Open 5 of the first pass) has a third entry,
   the simulator `ngspice` resolves to, which takes its expectations for rows EE5 and EE6
   from `tests/headless/sim_kind.tcl`; an entry that does not run (no binary, or the
   binary an entry above ran) prints a `skip:` line and scores nothing. Row EE10 holds
   both. The two entries named by path are as they were.

Built for 1 to 3: `ase::seed_source` (one reader of where the seed of a bench's decks
comes from: `campaign`, `options`, `fresh`, `default`, `none`), asked by
`ase::campaign_noseed_note`, `ase::stimuli_seeded` and `ase::stimuli_seed_report`;
`ase::campaign_seed_fresh` and the adapter hook of that name (ngspice: the word `random`);
a fourth argument for the adapter's `noise_seed_sentences`, which also names the two
places a seed is set in the sentence of a deck with none ("the Seed field of Simulation >
Campaign…, or seed in Simulation > Options…"); `ase::ui::nz_texts` hands the netlist over.
A tip-of-the-day question, `run-default-seed`. The table of the states is in
`doc/claude/specs/ase_l.md`, "Where the seed of a deck comes from".

Also: `sim_kind_banner` is bounded like every other start of the simulator (row K5); the
`skip:` line of bands D and BG gives its own reason when the kind could not be measured
(row K4); the time `test_ase_optier_0963` takes with 45.2 is written as its order of size
where it was a range of seconds that the next run had already passed.

| row | what it holds |
|---|---|
| `NS6`, `NS7`, `NS8` of `test_ase_real_sim_1920` | a campaign with no seed on a bench whose options set seed 5, or `random`, run twice: the note, and the draws it promises; the campaign's own seed over such a row |
| `NS9`, `NS10` | the Tran form's sentence for an ordinary run and for `seed random`, each against runs through `ase::run_deck` |
| `K4`, `K5` | the reason bands D and BG give for not running; a simulator that never answers `--version` is given up |
| `NT4b`–`NT4d`, `SR7b`, `EE10` and the `path` entry of `EE1`–`EE9` of `test_ase_campaign_1462` | the two notes as literals, what does not change them; section EE on the simulator on PATH |
| `NS2`–`NS4e` of `test_ase_trnoise_1466` | each arm of `ase::seed_source` and its sentence; the netlist that sets the seed itself; an adapter whose proc takes three arguments |
| `GS1`, `GS2b`, `GS2c`, `GS4` of `test_ase_trnoise_gui_1467` | the footer in the Tran form itself, `GS2c` over a netlist that sets the seed itself |

Red first: with the product as the first pass left it, NS5, NS6, NS7, NS9, NS10, NS2 to
NS4e, SR7b, NT4b, NT4c, GS1, GS2b, GS2c and GS4 fail. With one line of the cure taken
out: the campaign condition of the default seed (NS4c, NS4d, SR7, SR7b), the second call
for a three-argument adapter (NS4e), the netlist handed to the form (GS2c), the adapter's
`random` (NS4b, NS4e, NT4c, NS7, NS10), the bound of the banner (K5), the reason of the
skip line (K4), the entry on PATH and the `skip:` arm of section EE (EE10).

## Repairs after the review pass (2026-12-06, receipt `R-fix.md`)

Every sentence about a seed is held against the deck the run that follows gets. Each
finding was reproduced first, on the user's build and on 45.2 (`s_probe.tcl` in
`/home/analog/gbs15/R/`: the product's own run path, two runs per state).

- **The Tran form speaks of an ordinary run (S3, S1).** Its Run starts one, and that
  run's deck never carries the campaign's seed. Reproduced: a campaign switched on with
  Seed 500 over `seed random` in the options: "RTS noise repeats exactly under the
  seed." over a deck with `.options seed=random`, two runs, two averages on both
  builds; the same campaign over `seed 0`: the same sentence over a deck 45.2 runs
  unseeded; a campaign with no Seed and no row: the sentence of a deck with no seed over
  a deck that carried `.options seed=1`. `ase::seed_source` now takes which run is meant
  (`run`, the default, or `points`): the form asks for the ordinary run, the campaign
  note for the points. With a campaign switched on the form adds one sentence saying
  what the points carry instead. Rows NS11, NS12 (runs), NS4c, NS4d, NS4f, NS4g, SR7,
  SR7b, SR7d.
- **A seed row the simulator skips is told as that (S2).** New answer `refused` and its
  sentence, which says what ngspice takes there and what each build then does. It was
  the sentence of a deck with no seed, which names the Options as the place to set a
  seed. Rows NS13, NS4c.
- **A seed row is read as the simulator reads its text (S5).** The adapter's
  `campaign_seed_read` (ngspice: as C's `atoi`), asked through
  `ase::campaign_seed_read`. Reproduced: `0x10` and `0b101` were told "repeats exactly
  under the seed" and are skipped by ngspice with a warning (two runs, two averages on
  45.2); `08`, `12.5`, `1e3` and `5abc` were told the sentence of a deck with no seed
  and are seeds 8, 12, 1 and 5 (each repeats, with the draw of that number). A row with
  no value is the `seed=1` the deck carries for it. Rows NS13, NS4h, NS4i.
- **The tip-of-the-day `run-default-seed` (S6)** said "the line under the Tran form's
  noise table says so", untrue with a campaign switched on; with the first cure the
  line says so there too (row NS12). The question is unchanged.
- **Find's release is given to the window it was taken from** (S7,
  `ase::ui::var_find_hold`, `ase::ui::var_find_release`): recorded under issue 1916,
  whose suite holds the row.

The sentences, new or changed (the others keep the words of receipt `E2-fix.md`):

1. `RTS noise is not seeded by this deck: the bench's options set seed to 0, which
   ngspice does not take as a seed (it takes a whole number from 1 to 2147483647), so
   ngspice 45.2 draws it afresh on every run and a build that seeds its start-up stream
   from rndseed draws the same on every run; give seed such a number there (Simulation >
   Options…) and it repeats exactly.`
2. `This is about an ordinary run of the bench. The points of its campaign carry the
   campaign's own seed instead (Seed 500 in Simulation > Campaign…, counted on from
   point to point), and repeat exactly under it.`
3. `This is about an ordinary run of the bench. Its campaign has no Seed of its own
   (Simulation > Campaign…); the note there says what its points draw.`

And one state says another of the existing sentences than before: a bench with a
campaign switched on and no seed row is told sentence 3 of `E2-fix.md` ("... under the
seed ASE-L adds to the deck (seed=1) ...") where it was told "RTS noise repeats exactly
under the seed." (a campaign with a Seed) or the sentence of a deck with no seed (a
campaign with none).

Not cured in that pass (S4; cured by item L of the second round, below): a seed card in
the netlist itself, under a campaign. Measured on both
builds: with `.option seed=42` in the netlist every point of a campaign draws the same
value on every run, with no Seed (the note says what a deck with no seed does) and with
Seed 500 as well (the decks carry both cards and the netlist's wins; the note says
"shard N is seeded 500+N"). What a campaign should do there is the user's to decide;
the receipt has the numbers.

## The second round, item L (2026-12-06, receipt `L-fix.md`)

Two decisions of the user's (cards "campaign-seed" and "seed-card-in-netlist" of the
decisions page): a campaign with no Seed is seeded by ASE-L, and a seed card on the sheet
does not take the spread out of a seeded campaign. Open 2 below and "Not cured (S4)"
above are closed by it.

- **A campaign with no Seed of its own is seeded by ASE-L** where the bench sets no seed:
  point N carries the default seed counted on as a typed Seed is (1, 2, ...), through
  the same row of the options (`ase::campaign_seed_default`, `ase::campaign_shard_seed`,
  `ase::campaign_shard_state`, which now takes the netlist the point renders from). A seed
  row of the bench's options is left as it is and reaches every point, whatever its
  value; a sheet that sets the seed itself keeps its own. The rule is the one an ordinary
  run has (`ase::run_seed_line`, asked for the bench).
  **A campaign saved with no Seed therefore draws other values than before:** on the
  distribution's 45.2 it drew afresh at every point and run and now repeats; on the
  user's build every point drew one sample and now each draws its own.
- **S4, measured on both simulators** (raw decks and campaigns through the product, the
  same on both): of two seed cards ngspice takes the first of the deck, and the netlist
  comes before what ASE-L writes, so `.option seed=42` on the sheet won over the
  campaign's card; a `setseed` in the sheet's own `.control` lines runs after the netlist
  is read, so what is drawn while it is read (agauss) follows the deck's card and what is
  drawn during the run (random sources, RTS noise) follows the setseed; a `reset` after
  it takes the deck's seed card again, and with none in the deck everything follows the
  setseed.
- **The cure for the card:** at a point of a campaign with a Seed, `render_deck` of the
  ngspice adapter writes the campaign's seed card on the line under the title, above the
  netlist's own. The user's card is not touched, ngspice warns that it found more than
  one, and a netlist with no seed card of its own gets the deck it always got (compared
  byte for byte with the build before the round). With no Seed in the campaign the
  sheet's card stands and ASE-L adds none.
- **A `setseed` on the sheet is not overridden** (ASE-L does not rewrite the user's
  lines); the note says what follows it and what follows the points' own seed.
- **The sentences.** `ase::seed_source` has the answer `sheet` (the netlist's own card,
  read before any row, for both kinds of run) and answers `default` for the points of a
  campaign with no Seed; `ase::run_seed_stream` reads a line that seeds the simulator's
  stream at run time (hook `user_stream_seed_line`; ngspice: `setseed`); the adapter's
  `campaign_sheet_notes` says what the sheet's text does at the points. The campaign
  note, the Seed label of the Campaign form, the Tran form's line and its second
  sentence, and the tips `campaign-no-seed` and `run-default-seed` say what is then
  true; the receipt lists each word for word.

| row | what it holds |
|---|---|
| `ST …` of `test_ase_real_sim_1920` (one per state: campaign off, Seed 500, none; seed row none, 7, random, 0; sheet plain, card, setseed, setseed and reset), `ST0` | no simulator: what the Tran form's line and the campaign's note claim, against what ngspice takes from the text of the ordinary deck and of the first two points' decks |
| `STD1`, `STD2` | the deck of a point: one seed line in the place a row of the options has; with a card on the sheet the campaign's line under the title and nothing else moved |
| `NS1`, `NS2`, `NS4`, `NS12` (rewritten) | a campaign with no Seed: the sentence, two points that differ, two runs that agree, `seed=1` and `seed=2` in the decks, on either simulator; a seed row the simulator skips keeps the old sentence and the old draws |
| `SC1`–`SC4` | campaigns that are run: the card under Seed 500 (the campaign wins) and under no Seed (the card stands); a setseed alone; a setseed and a reset |
| `SR4c`, `SR6b`, `SR7b`, `SR7d`, `SH5b`, `NT4`, `NT4d` of `test_ase_campaign_1462`; `NS4c`, `NS4d`, `NS4j`, `NS4k`, `NS4l` of `test_ase_trnoise_1466` | the readers and the sentences as literals |

**The close pass of item L** (the verification found one high and six medium defects;
receipt `L-fix.md`, section "Close pass"). The run's echo is computed from the netlist
that run renders from (`ase::campaign_run`), and the form's note says, for a bench with no
netlist yet, that what the sheet sets is known once the netlist is made; a seed card
inside a subcircuit is no seed; the order of `reset` and `setseed` on the sheet is kept; a
line `option seed=` inside `.control` has a sentence of its own; the scan follows
`.include` lines into files of up to a megabyte, three deep, and a file it did not read is
named in the sentence; a setseed among the pre-commands is named as theirs; the tip
`campaign-no-seed` holds for a bench that sets a seed in its control lines. Rows `SC0`,
`SC5` to `SC12` (runs) and `HR1` (the Campaign form's own Run, display arm) of
`test_ase_real_sim_1920`; `NS4l` of `test_ase_trnoise_1466`; `GR1d` of
`test_ase_campaign_gui_1464`.

**The second look at the close pass** (receipt `L-fix.md`, "Second look"). The Campaign
form does not read a netlist that may be older than the sheet (`ase::ui::netlist_stale`:
the design's schematic file, or a file of the stack of an editor window that holds the
design, is newer than the netlist file; or the current editor window holds the design
with unsaved changes): its note is then the one of a bench with no netlist yet. A dot
card `.option seed=` written inside the sheet's `.control` lines, and an `.include`
there, is scanned as a card of the deck, which it is to ngspice. A comment after the name
of an included file is cut. Rows `HR2` to `HR4` (the form, display arm) and `SC13` (run)
of `test_ase_real_sim_1920`.

## Limits

- Bands D and BG run only where the `show` printer is sound. With 45.2 first on PATH they
  print one `skip:` line; what the product takes there is held by K3 and X5.
- The kind of a simulator is measured by the suites, not by the product: the product says
  what each kind does and does not know which it has.
- `sim_kind.tcl` asks about the simulator `ngspice` resolves to and no other.
- `test_ase_optier_0963` takes minutes with 45.2 first on PATH (one run of the bandgap
  bench is half a minute there). Nothing it checks was shortened.
- The two notes for a seed row of the options speak of "what follows the seed": white and
  1/f noise do not, and what they do under such a row was not measured here.
- A seed card inside an included file is seen when the file is read (the close pass of
  item L: up to a megabyte, three includes deep, `.include` lines only); one in a file
  that was not read still wins over the campaign's card, and the note says that an
  included file was not read and may set a seed.
- **A seed card inside a library section that the netlist asks for** (`.lib '/abs/lb.cir'
  tt`, section `tt` holding `.option seed=42`) is taken by ngspice and is neither followed
  nor named: measured by the verifier on both simulators, with no Seed the decks carry
  `seed=1` / `seed=2` below the `.lib` line and all four draws are 42's under "ASE-L seeds
  its points from 1 ... each point has its own draw"; with Seed 500 all four are 42's under
  "seeded from 500 ..."; the Tran form says "under the seed ASE-L adds to the deck
  (seed=1)". Left on purpose: a clause for every `.lib` line would stand in the note of
  every bench of a design kit.
- The scan keeps what an included file held until its size or its time (to the second)
  changes: a file rewritten within the same second at the same size (`seed=42` to
  `seed=43`) is answered with the old card; a rewrite a second later is seen.
- The form's test for a netlist older than the sheet does not ask: the sheets of the
  hierarchy that no editor window shows; the unsaved changes of a window that is not the
  current one; and whether an unsaved change was made before or after the last netlist,
  so a sheet with unsaved changes gets the cautious note until it is saved, also right
  after a run (the run's own echo says what its netlist held). The Tran form's seed line
  reads the netlist on disk without that test (older than item L).
- An include that was not read keeps the campaign's card below it (the clause says the
  file may set a seed); a file that includes itself is named as not read.
- Item L: a seed card of the sheet that ngspice skips (`seed=0`) is not named; what
  `option seed=` inside `.control` seeds differs between builds and is not said, only that
  the line is there; a hand-written netlist whose title line reads as a seed card is taken
  for one; the Tran form's line, before the bench has a netlist, still speaks as for a
  sheet with no seed text (older than item L); the deck of a point of a campaign with no Seed
  gains, beside its seed line, the read-back block every deck with a row of the options
  has (as under a typed Seed).

## Open

1. **The user's decision: should the product know which kind of simulator it has?** One
   more start of the simulator in the capability probe (two draws with no seed) would let
   the campaign note and the noise sentence say only the half that applies. Built here is
   the variant that needs no ruling: sentences true on both.
2. **Closed by item L of the second round** (above): a campaign with no Seed is seeded
   by ASE-L, on either kind of simulator, and its note says which seed each point
   carries.
3. **The words of the sentences are the user's to ratify** (the forms' strings are, by
   the note above them in `src/ase_window.tcl`): those of the first pass and those of the
   close pass, quoted above and listed in receipt `E2-fix.md`, and those of item L,
   listed in receipt `L-fix.md`.
4. **For the user's eyes: the two forms with the longer text.** The note line of the
   Campaign form is taller with the Seed field empty (measured by the verifier), and the
   footer of the Tran form holds longer sentences. No pixel was looked at.
5. **The user's decision: should the note say that the values ASE-L draws itself repeat
   without a Seed?** An axis ASE-L draws gives the same values in every run with the Seed
   field empty (its sampler falls back to a fixed seed); the note is silent on it.
6. **Closed by the repairs after the review pass** (above): the footer of a bench with a
   campaign switched on and no Seed now says what a single run carries, and a seed row
   the simulator refuses has its own sentence.
7. **Left: what the pin of section R gave up** (the verifier's note). Rows R1, R2 and R6
   of `test_ase_optier_0963` ran unforced on the user's build before and now run on the
   per-device shape alone: for the dump shape on a real run no row holds "both results in
   the one file" or "the viewer opens on the transient", and with 45.2 no row runs a real
   deck with the shape left to itself (K3 and X5 hold the choice only). With no
   simulator on PATH `test_ase_real_sim_1920` skips NS1, whose sentence needs none.
8. **Not examined:** what 45.2 spends half a minute on in one run of the bandgap bench
   where the user's build needs under a second.
9. **The user's decision (item L): should a campaign's seed also win over a `setseed` on
   the sheet?** Today what is drawn during the run (random sources, RTS noise) follows
   the sheet's setseed at every point, and the note says so. One line of ASE-L's own in
   its control block (a `setseed` with the point's seed, after the user's lines) would
   override it without touching the user's text; it would also change what a bench with
   such a line draws in an ordinary run if written there too. Not built: the ruling for
   this item was the card.
