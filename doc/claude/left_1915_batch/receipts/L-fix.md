# L-fix: a campaign with no Seed is seeded by ASE-L, and a seed card on the sheet does not take the spread out of a seeded campaign (item L of the second round, issue 1920)

Fix agent, 2026-12-06. Clone `/home/analog/gopw` on top of `453aec0a1`, left uncommitted.
The reference build is `/home/analog/gopa` (`ba26812d6`). Probes and logs:
`/home/analog/gbs15/L/`. `ngspice` on PATH is the user's build (it reports `ngspice-54`);
the distribution's 45.2 is `/usr/bin/ngspice`, put first with `PATH="/usr/bin:/bin:$PATH"`.
Tcl only; no C was needed.

## S4, measured first

**Raw decks** (`ng/*.cir`, each run twice with `ngspice -b`; `ng/user.log`, `ng/dist.log`,
`ng/rts.log`). One resistor drawn by `agauss` in a `.param` (drawn while the netlist is
read; the figure is the maximum of `v(out)`), one `trrandom` source (drawn during the run;
the maximum of `v(rnd)`), and in a second set one RTS source (the average of `v(rts)`).
Both simulators give the same answer in every line but the first (the figures below are
the user's build's; 45.2 prints one digit more of the same values):

| deck | agauss | trrandom | says |
|---|---|---|---|
| no seed anywhere | 5.30213e-01 twice (45.2: two values) | 1.74784e+00 twice (45.2: two values) | the two kinds of simulator |
| `seed=42` | 5.01761e-01 | 1.37734e+00 | |
| `seed=500` / `seed=501` | 5.04887e-01 / 5.23462e-01 | 1.88722e+00 / 1.09554e+00 | |
| `seed=42` above `seed=500` | 42's | 42's | **the first seed card of the deck is taken**, with one warning that it found more than one |
| `seed=500` above `seed=42` | 500's | 500's | the same rule |
| `setseed 42` in `.control`, no card | the unseeded value | 42's (1.37734e+00) | a setseed runs after the netlist is read |
| `setseed 42`, card `seed=500` / `seed=501` | 500's / 501's | 1.37734e+00 at both | **read-time draws follow the card, run-time draws the setseed** |
| `setseed 7`, card `seed=500` | 500's | 8.26631e-01 | the setseed's number decides the run-time draw |
| `setseed 42`, `reset`, no card | 42's (5.01761e-01) | 42's | the re-read draws under the setseed |
| `setseed 42`, `reset`, card `seed=500` / `seed=501` | 500's / 501's | 500's / 501's | **the re-read takes the deck's seed card again** |
| `seed=42` above `seed=500`, `setseed 42` (with or without `reset`) | 42's | 42's | the first card and the setseed agree |
| RTS source: card 500 / 501 | | 3.10087e-03 / 3.46618e-03 | |
| RTS source: `setseed 42`, card 500 / 501 | | 3.05175e-03 at both | RTS noise is a run-time draw too |
| RTS source: `setseed 42`, `reset`, card 500 / 501 | | 500's / 501's | |

Why: `eval_opt()` of ngspice applies every seed card of the list `inp_getopts()` built,
and that list is in reverse deck order, so the first card of the deck is applied last
(read in the user's ver_54 source, not run from there). `setseed` re-seeds the stream when
the control block runs, after the parse; `reset` parses again and so runs `eval_opt()`
again.

**Campaigns through the product, before the change** (probe `s4.tcl` on the reference
build, `s4_before_user.log`, `s4_before_dist.log`: `ase::campaign_run`, two points at one
temperature, each campaign twice; "alike" is one value at both points in both runs):

| the sheet | campaign Seed 500: agauss / trrandom | campaign with no Seed: agauss / trrandom |
|---|---|---|
| nothing | 5.04887e-01 5.23462e-01 / 1.88722e+00 1.09554e+00, repeated | user's build: alike (5.30213e-01 / 1.74784e+00); 45.2: four values each |
| (a) `.option seed=42` | **alike, 42's** (5.01761e-01 / 1.37734e+00); decks: line 2 `.option seed=42`, line 9 `.options seed=500`; two warnings | alike, 42's |
| (b) `setseed 42` in `.control` | agauss 500's and 501's; trrandom alike (1.37734e+00) | agauss: the unseeded value (user's build alike, 45.2 four values); trrandom alike |
| (b) `setseed 42`, `reset` (the sky130 benches) | 500's and 501's for both | alike, 42's, for both |
| (c) card and `setseed 42` | alike, 42's | alike, 42's |
| (c) card, `setseed 42`, `reset` | alike, 42's | alike, 42's |

So: in (a) and (c) the sheet's card wins on both simulators, because it is the first seed
card of the deck. In (b) the campaign's card wins for what is drawn while the netlist is
read, and the sheet's setseed for what is drawn during the run, unless a `reset` follows,
which gives everything back to the campaign's card. The four sky130 example benches
(`sky130_mismatch`, `tb_bandgap`, `tb_bandgap_opamp`, `test_comparator`) write `setseed N`
and `reset` as the first two lines of their own `.control` block.

**After the change** (`s4_after_user.log`, `s4_after_dist.log`; both simulators the same,
which they were not before):

| the sheet | campaign Seed 500 | campaign with no Seed |
|---|---|---|
| nothing | as before (decks byte for byte the reference build's) | decks `seed=1`, `seed=2`; 5.30213e-01 5.19445e-01 / 1.74784e+00 1.19204e+00, repeated, on both |
| (a) card | **500's and 501's for both draws**; decks: line 2 `.options seed=500`, line 3 `.option seed=42` | alike, 42's: the card stands, no seed of ASE-L's |
| (b) `setseed 42` | agauss 500's and 501's, trrandom alike: unchanged, and now said | agauss 1's and 2's (ASE-L's default counted on), trrandom alike, said |
| (b) `setseed 42`, `reset` | 500's and 501's: unchanged | alike, 42's: unchanged (ASE-L adds no seed beside a `reset`, as for an ordinary run), and now said |
| (c) card and `setseed 42` | agauss 500's and 501's, trrandom alike | alike, 42's |
| (c) card, `setseed 42`, `reset` | 500's and 501's for both | alike, 42's |

What I did for each. **(a): cured in the deck writer.** At a point of a campaign with a
Seed of its own, `ase::backend::ngspice::render_deck` writes the campaign's seed card on
the line under the title when the netlist has a seed card of its own
(`ase::run_seed_card`), and in its usual place otherwise. The user's card is not touched;
ngspice warns that it found more than one. I chose the place of the card over taking the
user's card out: the house rule for user text is "warn, never rewrite"
(`ase::preflight_lint_sources`), and the place also needs no knowledge of the card's
spelling. **(b): not overridden, said.** The user's block is not rewritten. A line of
ASE-L's own (a `setseed` with the point's seed in its control block, after the user's)
would override it without touching their text; that is more than the ruling for this
item, so it is a decision for the user (below). **(c)** follows from (a) and (b).

## The state table

Probe `st.tcl` (`st.log`; no simulator): the seed lines of the ordinary deck and of the
first two points' decks as `render_deck` writes them, the Tran form's sentences
(`ase::stimuli_seed_report`, one RTS source) and the campaign's note. The sheet: none,
`.option seed=42`, `setseed 42`, or `setseed 42` and `reset`. Band ST of
`test_ase_real_sim_1920` holds every line of it: each sentence is reduced to what it
claims and the claim is held to what ngspice takes from the deck's text by the rules
measured above (48 states, one row each).

Sentence tags. Tran form, first sentence: DEFAULT "repeats exactly under the seed ASE-L
adds to the deck (seed=1) ..."; REPEATS "repeats exactly under the seed."; FRESH "is drawn
afresh on every run, because the bench's options set seed to random ..."; REFUSED "is not
seeded by this deck ..."; SHEET (new) "repeats exactly under the seed the netlist itself
sets (seed=42 on a card of the sheet) ..."; SETSEED (new) "repeats exactly under the
setseed of the sheet's own .control lines (setseed 42) ...". Second sentence: +SEED "The
points of its campaign carry the campaign's own seed instead (Seed 500 ...)"; +DEFAULT
(new) "... so its points carry the seed ASE-L adds, counted on from point to point (seed=1
at the first) ..."; +SETSEED (new) "The points of its campaign follow that setseed too
..."; +NOTE "... the note there says what its points draw.". Campaign note: SEEDED "seeded
from 500; shard N is seeded 500+N ..."; DEFAULT-COUNTED (new) "this campaign has no seed
of its own, so ASE-L seeds its points from 1; shard N is seeded 1+N ..."; ROW-SAME /
ROW-FRESH "... the bench's options set seed to V ... drawn the same / afresh ..."; CARD-SAME
(new) "... the netlist itself sets seed to 42 on a card of the sheet ... drawn the same
..."; NOSEED the sentence of a campaign nothing seeds; OWN-LINES (new) "... the bench's own
control lines seed the simulator themselves (setseed 42)"; +ABOVE, +SS-RUN, +SS-CARD,
+SS-ALIKE (new) the adapter's four sentences about the sheet, quoted below.

What each simulator draws at two points in two runs, by the points' decks: `seed=500 ;
seed=501` and `seed=1 ; seed=2` two values, the same in the second run; one card at both
points (`seed=42`, `seed=7`) one value four times; `seed=random` four values; no card
that ngspice takes (`seed=0`, none): the user's build one value four times, 45.2 four
values; with `setseed 42` and no `reset` the run-time draw is one value four times
whatever the card; with `setseed 42` and `reset` both draws follow the card, and the
setseed where ngspice takes no card. Measured for the corners by band SC and rows NS2, NS3,
NS6 to NS8 on both simulators; the other states follow the same rules and are held
against the deck text only.

| campaign | options | sheet | ordinary deck | Tran form | points' decks | campaign note |
|---|---|---|---|---|---|---|
| off | no row | none | `.options seed=1` | DEFAULT | - | - |
| off | no row | card | `.option seed=42` | SHEET | - | - |
| off | no row | setseed | `setseed 42`, `.options seed=1` | SETSEED | - | - |
| off | no row | setseed, reset | `setseed 42`, `reset` | SETSEED | - | - |
| off | seed 7 | none | `.options seed=7` | REPEATS | - | - |
| off | seed 7 | card | `.option seed=42`, `.options seed=7` | SHEET | - | - |
| off | seed 7 | setseed | `setseed 42`, `.options seed=7` | SETSEED | - | - |
| off | seed 7 | setseed, reset | `setseed 42`, `reset`, `.options seed=7` | REPEATS | - | - |
| off | seed random | none | `.options seed=random` | FRESH | - | - |
| off | seed random | card | `.option seed=42`, `.options seed=random` | SHEET | - | - |
| off | seed random | setseed | `setseed 42`, `.options seed=random` | SETSEED | - | - |
| off | seed random | setseed, reset | `setseed 42`, `reset`, `.options seed=random` | FRESH | - | - |
| off | seed 0 | none | `.options seed=0` | REFUSED | - | - |
| off | seed 0 | card | `.option seed=42`, `.options seed=0` | SHEET | - | - |
| off | seed 0 | setseed | `setseed 42`, `.options seed=0` | SETSEED | - | - |
| off | seed 0 | setseed, reset | `setseed 42`, `reset`, `.options seed=0` | SETSEED | - | - |
| Seed 500 | no row | none | `.options seed=1` | DEFAULT +SEED | `.options seed=500` ; `.options seed=501` | SEEDED |
| Seed 500 | no row | card | `.option seed=42` | SHEET +SEED | `.options seed=500`, `.option seed=42` ; `.options seed=501`, `.option seed=42` | SEEDED +ABOVE |
| Seed 500 | no row | setseed | `setseed 42`, `.options seed=1` | SETSEED +SETSEED | `setseed 42`, `.options seed=500` ; `setseed 42`, `.options seed=501` | SEEDED +SS-RUN |
| Seed 500 | no row | setseed, reset | `setseed 42`, `reset` | SETSEED +SEED | `setseed 42`, `reset`, `.options seed=500` ; `setseed 42`, `reset`, `.options seed=501` | SEEDED +SS-CARD |
| Seed 500 | seed 7 | none | `.options seed=7` | REPEATS +SEED | `.options seed=500` ; `.options seed=501` | SEEDED |
| Seed 500 | seed 7 | card | `.option seed=42`, `.options seed=7` | SHEET +SEED | `.options seed=500`, `.option seed=42` ; `.options seed=501`, `.option seed=42` | SEEDED +ABOVE |
| Seed 500 | seed 7 | setseed | `setseed 42`, `.options seed=7` | SETSEED +SETSEED | `setseed 42`, `.options seed=500` ; `setseed 42`, `.options seed=501` | SEEDED +SS-RUN |
| Seed 500 | seed 7 | setseed, reset | `setseed 42`, `reset`, `.options seed=7` | REPEATS +SEED | `setseed 42`, `reset`, `.options seed=500` ; `setseed 42`, `reset`, `.options seed=501` | SEEDED +SS-CARD |
| Seed 500 | seed random | none | `.options seed=random` | FRESH +SEED | `.options seed=500` ; `.options seed=501` | SEEDED |
| Seed 500 | seed random | card | `.option seed=42`, `.options seed=random` | SHEET +SEED | `.options seed=500`, `.option seed=42` ; `.options seed=501`, `.option seed=42` | SEEDED +ABOVE |
| Seed 500 | seed random | setseed | `setseed 42`, `.options seed=random` | SETSEED +SETSEED | `setseed 42`, `.options seed=500` ; `setseed 42`, `.options seed=501` | SEEDED +SS-RUN |
| Seed 500 | seed random | setseed, reset | `setseed 42`, `reset`, `.options seed=random` | FRESH +SEED | `setseed 42`, `reset`, `.options seed=500` ; `setseed 42`, `reset`, `.options seed=501` | SEEDED +SS-CARD |
| Seed 500 | seed 0 | none | `.options seed=0` | REFUSED +SEED | `.options seed=500` ; `.options seed=501` | SEEDED |
| Seed 500 | seed 0 | card | `.option seed=42`, `.options seed=0` | SHEET +SEED | `.options seed=500`, `.option seed=42` ; `.options seed=501`, `.option seed=42` | SEEDED +ABOVE |
| Seed 500 | seed 0 | setseed | `setseed 42`, `.options seed=0` | SETSEED +SETSEED | `setseed 42`, `.options seed=500` ; `setseed 42`, `.options seed=501` | SEEDED +SS-RUN |
| Seed 500 | seed 0 | setseed, reset | `setseed 42`, `reset`, `.options seed=0` | SETSEED +SEED | `setseed 42`, `reset`, `.options seed=500` ; `setseed 42`, `reset`, `.options seed=501` | SEEDED +SS-CARD |
| no Seed | no row | none | `.options seed=1` | DEFAULT +DEFAULT | `.options seed=1` ; `.options seed=2` | DEFAULT-COUNTED |
| no Seed | no row | card | `.option seed=42` | SHEET +NOTE | `.option seed=42` ; `.option seed=42` | CARD-SAME |
| no Seed | no row | setseed | `setseed 42`, `.options seed=1` | SETSEED +SETSEED | `setseed 42`, `.options seed=1` ; `setseed 42`, `.options seed=2` | DEFAULT-COUNTED +SS-RUN |
| no Seed | no row | setseed, reset | `setseed 42`, `reset` | SETSEED +SETSEED | `setseed 42`, `reset` ; `setseed 42`, `reset` | OWN-LINES +SS-ALIKE |
| no Seed | seed 7 | none | `.options seed=7` | REPEATS +NOTE | `.options seed=7` ; `.options seed=7` | ROW-SAME |
| no Seed | seed 7 | card | `.option seed=42`, `.options seed=7` | SHEET +NOTE | `.option seed=42`, `.options seed=7` ; `.option seed=42`, `.options seed=7` | CARD-SAME |
| no Seed | seed 7 | setseed | `setseed 42`, `.options seed=7` | SETSEED +SETSEED | `setseed 42`, `.options seed=7` ; `setseed 42`, `.options seed=7` | ROW-SAME +SS-RUN |
| no Seed | seed 7 | setseed, reset | `setseed 42`, `reset`, `.options seed=7` | REPEATS +NOTE | `setseed 42`, `reset`, `.options seed=7` ; `setseed 42`, `reset`, `.options seed=7` | ROW-SAME +SS-CARD |
| no Seed | seed random | none | `.options seed=random` | FRESH +NOTE | `.options seed=random` ; `.options seed=random` | ROW-FRESH |
| no Seed | seed random | card | `.option seed=42`, `.options seed=random` | SHEET +NOTE | `.option seed=42`, `.options seed=random` ; `.option seed=42`, `.options seed=random` | CARD-SAME |
| no Seed | seed random | setseed | `setseed 42`, `.options seed=random` | SETSEED +SETSEED | `setseed 42`, `.options seed=random` ; `setseed 42`, `.options seed=random` | ROW-FRESH +SS-RUN |
| no Seed | seed random | setseed, reset | `setseed 42`, `reset`, `.options seed=random` | FRESH +NOTE | `setseed 42`, `reset`, `.options seed=random` ; `setseed 42`, `reset`, `.options seed=random` | ROW-FRESH +SS-CARD |
| no Seed | seed 0 | none | `.options seed=0` | REFUSED +NOTE | `.options seed=0` ; `.options seed=0` | NOSEED |
| no Seed | seed 0 | card | `.option seed=42`, `.options seed=0` | SHEET +NOTE | `.option seed=42`, `.options seed=0` ; `.option seed=42`, `.options seed=0` | CARD-SAME |
| no Seed | seed 0 | setseed | `setseed 42`, `.options seed=0` | SETSEED +SETSEED | `setseed 42`, `.options seed=0` ; `setseed 42`, `.options seed=0` | OWN-LINES +SS-RUN |
| no Seed | seed 0 | setseed, reset | `setseed 42`, `reset`, `.options seed=0` | SETSEED +SETSEED | `setseed 42`, `reset`, `.options seed=0` ; `setseed 42`, `reset`, `.options seed=0` | OWN-LINES +SS-ALIKE |

## The cure, by proc (`src/ase.tcl` unless said)

- `ase::campaign_seed_default` (new): the seed ASE-L gives a campaign with none of its own.
  It asks `ase::run_seed_line` for the bench (the point taken out of the state), so the
  rule is an ordinary run's: none for a simulator with no seed option, for a bench whose
  options hold a row of that name (whatever its value, an empty one included), and for a
  bench whose own text sets the seed or re-draws under it.
- `ase::campaign_shard_seed`, `ase::campaign_shard_state`, `ase::campaign_step`: take the
  netlist the point renders from and hand it down; the default goes through the same
  counting and folding and the same row of the options as a typed Seed.
- `ase::run_seed_card`, `ase::run_seed_card_value` (new; the second half of
  `ase::run_seed_user`, which calls it): the netlist's own seed card and its value.
  `ase::run_seed_stream` (new): the first control line of the bench that seeds the
  simulator's stream at run time, and whether one of them re-reads the circuit.
- `ase::seed_source`: the answer `sheet` (the netlist's card, read before any row, for
  both kinds of run; a card whose value the simulator skips decides nothing) and `default`
  for the points of a campaign with no Seed.
- `ase::campaign_notes` (takes the netlist), `ase::campaign_noseed_note` (three new
  sentences), `ase::campaign_sheet_notes` (new; asks the adapter).
  `ase::campaign_refusals`: the `seedspan` refusal asks `ase::campaign_shard_seed`, so it
  holds for the default seed too.
- `ase::stimuli_seed_report`, `ase::stimuli_seeded`: `sheet` counts as seeded unless it
  asks for a new seed; the adapter is handed `stream`.
- The ngspice adapter: `render_deck` (the place of the campaign's card),
  `user_stream_seed_line` (new hook: `setseed`), `seed_stream_rules` (new),
  `campaign_sheet_notes` (new hook), `noise_seed_sentences` (the arms `sheet`, the
  sheet's setseed, and the points' `default`).
- `src/ase_window.tcl`: `ase::ui::camp_notes` hands the netlist the next run renders from
  (`ase::ui::optsheet_netlist_text`); `ase::ui::lbl_camp_seed_why`.
- `src/startup_quiz_bank.tcl`: tips `campaign-no-seed` (question, explanation, proof) and
  `run-default-seed` (last sentence of the explanation).
- Documents: `doc/claude/specs/ase_l.md` (the note, a new section "A seed the sheet itself
  sets", the table of `ase::seed_source`, the sentences), `doc/claude/specs/ase_l_adapter_authors.md`
  (the `points` answer `default`, `sheet`, `stream`, the two hooks), `doc/claude/FAQ.md` (Q93's
  note), `doc/claude/TEST_LESSONS.md` (§5), issue 1920 (a section for item L, Open 2 closed,
  Open 9 new, limits; the stamp's `open=7` stays true: one closed, one new).

An adapter with no hook works as before: with no `campaign_seed_option` no seed is written
and the answer is `none`; with no `user_seed_line` the answer `sheet` never comes; with no
`user_stream_seed_line` `stream` is `{}`; with no `campaign_sheet_notes` no sentence is
added. Row NS4e (a sentence proc of three arguments) is green.

## The decks of a bench with no card on the sheet

Probe `std2.tcl`, the same script on both builds (`decks_ref/`, `decks_new/`, the scratch
path masked): the decks of the first two points of a campaign **with Seed 500 are byte for
byte the reference build's** (`cmp`). For a campaign with no Seed the new deck has the line
`.options seed=1` (`seed=2`) and, in the control block, the four lines of the read-back
every deck with a row of the options carries (`echo ASE-EFFECTIVE-BEGIN`, `option`, `echo
ASE-EFFECTIVE-END`, `set >> ..._ase.effective`): the default reaches the point as a row of
the options, as a typed Seed does, and that block comes with any row. So against the
reference deck of a campaign with no Seed the difference is five lines, not one; against
the deck of the same point under a typed Seed it is the value on the one seed line (row
STD1). Not changed: writing the default by another door than the typed Seed's would be a
second way to seed a point.

## Rows, and their red-before logs

New and changed rows, each seen red on the reference build with the clone's suite file
(`red_<suite>_nogui.log`, `red_<suite>_disp.log`):

- `test_ase_real_sim_1920` (reference: 53 FAILED, 26 passed): `ST <campaign> <options>
  <sheet>` (48 rows, 42 of them red there: the six green ones are states of a bench with
  no campaign in which nothing changed, so the rows are not red for a raise alone) and
  `ST0`; `STD1`, `STD2`; `NS1`, `NS2`, `NS4`, `NS12` (rewritten); `SC1` to `SC4` (new,
  runs).
- `test_ase_campaign_1462`: `SR4c`, `SR6b`, `SR7b`, `SR7d`, `SH5b`, `NT4`, `NT4d`
  (rewritten to the new truth). Seen red on the changed tree while they still held the old
  truth (`first_test_ase_campaign_1462_nogui.log`: these seven, and only these); on the
  reference build with the new text these seven fail (`red_test_ase_campaign_1462_nogui.log`:
  7 FAILED, 170 passed).
- `test_ase_trnoise_1466`: `NS4c`, `NS4d` (rewritten), `NS4k`, `NS4l` (new); `NS4j` (its
  comparand changed: a bench whose netlist has a seed card is no longer told the sentence
  of a deck with no seed) is green on both builds. Reference: 4 FAILED.
- `test_ase_campaign_gui_1464` rows `GR1d` (rewritten) and `GR1e` (new: the form's note
  line over a netlist with a seed card, Seed field empty and Seed 11, read from the widget)
  and `test_ase_trnoise_gui_1467` row `GS2c` (rewritten), display arm: the two reds and the
  one red of their suites on the reference build.

**Guards taken out one at a time.** Not in a copy of the tree: `brk.tcl` redefines one
proc in memory with one line of the change put back to what it was, then sources the
clone's suite (`brk.sh <break> <suite> [disp]`, logs `brk_<break>_<suite>_<arm>.log`,
`brk_sum.txt`; the tree is not touched). Each break turned rows red and nothing else:

| the line taken out | red in `test_ase_real_sim_1920` (no display) | red elsewhere |
|---|---|---|
| B1 `ase::campaign_seed_default` answers no seed | NS1, NS2, NS12, SC3, STD1 | `test_ase_campaign_1462`: NT4, NT4d, SH5b, SR4c, SR6b, SR7b, SR7d |
| B2 `render_deck` never writes the campaign's card above the sheet's | SC1, STD2, the four `ST seed500 … card` rows | |
| B3 `ase::seed_source` has no answer `sheet` | SC2, the twelve `ST … card` rows | `test_ase_trnoise_1466`: NS4d, NS4k; `test_ase_campaign_1462`: SR7d; `test_ase_trnoise_gui_1467` (display): GS2c |
| B4 `seed_stream_rules`: a setseed with no re-read decides nothing | the twelve `ST … ss` rows | `test_ase_trnoise_1466`: NS4l |
| B5 `ase::campaign_sheet_notes` says nothing | SC1, SC3, SC4, the `ST` rows of a campaign over a card under a Seed, a setseed, a setseed and reset (20) | |
| B6 `ase::campaign_shard_state` does not hand the netlist to `ase::campaign_shard_seed` | SC2, SC4, STD2, `ST noseed norow ssr` | |
| B7 `ase::campaign_notes` does not hand the netlist to `ase::campaign_noseed_note` | SC2, SC4, the four `ST noseed … card` rows, `ST noseed norow ssr` | |
| B8 `ase::run_seed_stream` never sees a re-read | SC4, eight `ST … ssr` rows | |
| B9 `noise_seed_sentences` has no sentence for points that carry the default | NS12, `ST noseed norow plain` | `test_ase_trnoise_1466`: NS4c |
| B10 `ase::campaign_step` does not hand the netlist down | SC2, SC4 | |
| B11 `ase::ui::camp_notes` does not read the netlist | | `test_ase_campaign_gui_1464` (display): GR1e |

Two things the breaks show about band ST: it holds that each sentence agrees with the deck
it speaks of, not which deck is written, so with B1 the row of a campaign with no Seed
stays green (the old sentence is true of a deck with no seed); what is written is held by
NS1, NS2, STD1, STD2 and band SC.

## Sentences the user reads, new or changed, word for word

Campaign note (Simulation > Campaign…, and the run's log):

1. `campaign: this campaign has no seed of its own, so ASE-L seeds its points from 1; shard
   N is seeded 1+N, so each point has its own draw, the same on every run, and a single
   point can be re-run on its own and give the same answer; type a Seed to choose another`
   (followed by the two sentences a typed Seed gets: "transient white and 1/f noise
   sources are not covered by it ..." and "it is set as a deck option ...").
2. `campaign: this campaign has no seed of its own and the netlist itself sets seed to 42
   on a card of the sheet, which every point's deck carries: what follows the seed is drawn
   the same at every point and on every run; give the campaign a seed and each point gets
   its own draw, the same on every run` (with `random` on the card: "... is drawn afresh at
   every point and on every run; ...").
3. `campaign: this campaign has no seed of its own, and the bench's own control lines seed
   the simulator themselves (setseed 42)`
4. `campaign: the sheet has a seed card of its own (seed=42): each point's deck carries the
   campaign's seed above it, and ngspice takes the first seed card it reads, so the
   campaign's seed decides; ngspice warns that it found more than one`
5. `campaign: the sheet's own .control lines run "setseed 42", which no seed card reaches:
   what ngspice draws during the run (random sources, RTS noise) follows it and is the same
   at every point; what it draws while it reads the netlist (agauss and its like) follows
   the seed card of the point's deck, where ngspice takes one`
6. `campaign: the sheet's own .control lines run "setseed 42" and re-read the circuit:
   ngspice takes the seed card of the deck again at every re-read, so what it draws after
   one follows the seed card of the point's deck, not the setseed`
7. `campaign: the sheet's own .control lines run "setseed 42" and re-read the circuit, and
   ngspice takes no seed card from the points' decks: every point draws alike under that
   setseed, on every run; type a Seed and each point gets its own draw`

The label beside the Seed field of the Campaign form:

8. `leave it empty and ASE-L seeds the points itself, from 1, unless the bench sets a seed`

Under the noise table of the Tran form (shown for RTS noise):

9. `RTS noise repeats exactly under the seed the netlist itself sets (seed=42 on a card of
   the sheet), which ngspice takes before a row of Simulation > Options…; change it on the
   sheet.`
10. `RTS noise is drawn afresh on every run, because the netlist itself sets seed to random
    on a card of the sheet, which ngspice takes before a row of Simulation > Options…; give
    it a number on the sheet and it repeats exactly.`
11. `RTS noise repeats exactly under the setseed of the sheet's own .control lines (setseed
    42): what ngspice draws during the run follows that, whatever seed the deck carries;
    change it on the sheet.`
12. `This is about an ordinary run of the bench. Its campaign has no Seed of its own
    (Simulation > Campaign…), so its points carry the seed ASE-L adds, counted on from
    point to point (seed=1 at the first), and repeat exactly under it.`
13. `This is about an ordinary run of the bench. The points of its campaign follow that
    setseed too, whatever seed their decks carry: the same at every point.`

Tips of the day:

14. `campaign-no-seed`, the question (answer True): "An ASE-L campaign with the Seed field
    left empty still gives every point its own mismatch sample, and the same samples again
    the next time it is run." The explanation: "ASE-L seeds such a campaign itself: the
    first point carries seed 1, the next 2 and so on, as an ordinary run carries seed 1,
    and the note in the Campaign form says so. Type a Seed (Simulation > Campaign...) to
    choose another. A seed row in Simulation > Options... or a seed card on the sheet is
    left as it is and reaches every point; the note then says what the points draw."
15. `run-default-seed`, the last sentence of the explanation: "The points of a campaign
    carry the campaign's Seed, or this one counted on from point to point."

Unchanged in their words and said in fewer states than before: the sentence of a campaign
nothing seeds ("this campaign has no seed, so nothing here seeds what the simulator draws
for itself: ...") is now said only where the bench's options hold a seed row the simulator
skips, or the bench's control lines re-read the circuit without a setseed; "Its campaign
has no Seed of its own (Simulation > Campaign…); the note there says what its points
draw." only where a row of the options or a card of the sheet reaches the points.

## Existing benches

A campaign saved with no Seed draws other values than before: on 45.2 it drew afresh at
every point and run and repeats now; on the user's build every point drew one sample and
each draws its own now. Re-run Point of such a campaign that was run before this change
gives that point its new seed, so another value than its first run on the user's build.
Written in issue 1920 (the section of item L) and in the note's spec.

## Decisions that are the user's

1. **Should a campaign's seed also win over a `setseed` on the sheet** (what is drawn
   during the run: random sources, RTS noise)? Not built; the note says what follows what.
   One `setseed` of ASE-L's in its own control block, after the user's lines, would do it
   without touching their text. Open 9 of issue 1920.
2. **The words** of the fifteen sentences above (Open 3 of issue 1920).
3. **The place of the card against taking the user's card out.** I chose the place: the
   user's text stays as written and ngspice prints one warning per point ("Multiple
   'option seed'"). Taking the card out would be silent and would rewrite their netlist in
   the points' decks.
4. **A campaign with no Seed over the sky130 way (`setseed N`, `reset`) draws alike at
   every point**, because ASE-L adds no seed beside a `reset` (the rule of an ordinary
   run, there for the bench's own Monte Carlo loop). It is said (sentences 3 and 7), and a
   typed Seed cures it. Whether the default should be added there too is the user's: it
   would make a hand-written `reset` loop draw the same value on every pass (measured
   2026-11-12, the comment above `ase::run_seed_default`).

## New defects

1. **A typed Seed over a bench with its own `reset` loop** (the sky130 Monte Carlo benches
   run as a campaign point): every `reset` takes the campaign's card again, so every pass
   of the user's loop draws the same sample. Older than this item (it is the measurement of
   2026-11-12 in the comment above `ase::run_seed_default`, which is why an ordinary run
   adds no seed there), not measured by me under a campaign, and nothing says it in the
   campaign's note beyond sentence 6.
2. **The note's "shard N is seeded 1+N" for an adapter whose range does not hold 1**: the
   default is folded into the range (`ase::campaign_shard_seed`), and the sentence would
   name seeds the decks do not carry. No adapter in the tree has such a range (ngspice's
   starts at 1); by reading only.

## Left, and not measured

- `option seed=` inside `.control` under a campaign; a seed card inside an included file
  (it still wins over the campaign's card when it stands above ASE-L's options: the
  declared limit of `ase::run_seed_user`); a seed card of the sheet that ngspice skips
  together with a row of the options (by reading: the row decides, and `seed_source` says
  so; row SR7d holds the answer, no run).
- `seed random` on the sheet's card and `seed random` in the options with `reset`: the
  sentences follow the measured rules; neither was run.
- The 43 suites that name `render_deck` were not all run: `test_ase_core` (its deck rows),
  and the suites listed below. The change in `render_deck` is inside the loop that writes
  the options' lines and moves a line only at a point of a seeded campaign over a netlist
  with a seed card.
- No pixel was looked at: the Campaign form's note line is longer with the Seed field
  empty (three more lines: the two seed sentences follow the new one), and the Tran form's
  footer has longer sentences for a sheet with seed text.

## Suites (one at a time, `nice -n 15 ionice -c 3`, a private Xvfb with openbox; `sum.txt`, `fin_*.log`)

"user" is the `ngspice` of PATH (ngspice-54), "45.2" is `/usr/bin/ngspice` first on PATH.
All after the last change of a product string; the six runs marked * once more after the
last edit of all (two comments in `src/ase.tcl`).

| suite | without a display | on a display |
|---|---|---|
| `test_ase_real_sim_1920` | user: ALL PASS (79 checks) *; 45.2: ALL PASS (73 checks, the one `skip:` line of bands D and BG) | user: ALL PASS (79) *; 45.2: ALL PASS (73, the same skip) |
| `test_ase_campaign_1462` | user: ALL PASS (177) *; 45.2: ALL PASS (167, the `skip:` of the entry on PATH that an entry above already ran) | user: ALL PASS (177); 45.2: ALL PASS (167) |
| `test_ase_campaign_gui_1464` | ALL PASS (78) | ALL PASS (164) * |
| `test_ase_trnoise_1466` | user: ALL PASS (91); 45.2: ALL PASS (91) | ALL PASS (91) |
| `test_ase_trnoise_gui_1467` | ALL PASS (19) | ALL PASS (65) |
| `test_ase_run_seed` | user: ALL PASS (14, the `skip:` of RS5b); 45.2: ALL PASS (15) | user: ALL PASS (14, the same skip) |
| `test_ase_optier_0963` | user: ALL PASS (111); 45.2, `SUITE_TIMEOUT=1200`: ALL PASS (111) | not a result: see below |
| `test_ase_core` | ALL PASS (695) * | ALL PASS (695) |
| `test_startup_quiz` | ALL PASS (328) * | ALL PASS (413) |
| `test_ase_rundir_1704`, `test_ase_predeck_1439`, `test_ase_optsheet_1441`, `test_ase_dialogs` (they name a changed proc) | ALL PASS (40), (78), (72), (38, one skip) | ALL PASS (62), (78), (105), (408) |
| `test_issue_stamp` | ALL PASS (102) | ALL PASS (102) |

As the regression driver starts a case (`/home/analog/gbs15/E/e_t1.sh`, the list by its
absolute path, tags `Lh2` and `Ld2`, the display one under a private `xvfb-run -n 391`):
`headless/test_ase_real_sim_1920 h rc=0 T1-PASS banner=1 died=0 selfskip=0 skips=0`, ALL
PASS (79 checks), and the same on arm `d`. The stand-in writes its own files beside itself
(`/home/analog/gbs15/E/e_t1_Lh.txt`, `e_t1_Ld.txt`, `e_t1_Lh2.txt`, `e_t1_Ld2.txt`, their
`e_home_*`, `e_lane_*`, `e_logdir_*`), which is outside my folder.

The other suites that name `render_deck`, without a display, once each (`CHAIN5` in
`sum.txt`), all ALL PASS: `test_ase_conv_gui_1460` 45, `test_ase_converge_1459` 77,
`test_ase_cosim` 342, `test_ase_dc_param_sweep` 59, `test_ase_effective_1442` 102,
`test_ase_events_1465` 88, `test_ase_final` 82, `test_ase_final_gf180` 35,
`test_ase_meas_1443` 117, `test_ase_netlist_display` 5, `test_ase_optexport` 70,
`test_ase_options_1437` 75, `test_ase_outputs_eval` 73, `test_ase_outputs_tabs` 45,
`test_ase_preflight` 381, `test_ase_print_bracket_0167` 9, `test_ase_probe_deck_1724` 230,
`test_ase_saved_results_1705` 79, `test_ase_simcaps_0948` 211, `test_ase_simreg_0931` 118,
`test_ase_simwin_variant_1471` 12, `test_ase_sod_case` 53, `test_ase_sp_1452` 73,
`test_ase_variant_1470` 80, `test_cosim_golden_e2e` 46, `test_gf180_ase_defaults` 18,
`test_op_annot` 486, `test_op_dump_altshow` 71, `test_rdw_window_1245` 214,
`test_sim_run_profile` 37, `test_wave_viewer` 59. Not run on a display.

Two reds that are not this change's, each seen on the reference build as well:

- `test_rdw_seam_1245`, row `G3b`, without a display: 1 FAILED (48 passed) in the clone
  and on the reference build with its own suite file (`ref_rdw_seam_nogui.log`). The row
  counts literals in `src/save.c`, which this item does not touch.
- `test_ase_optier_0963` on a display does not end: in the clone I stopped my own run
  after 161 s (pid 811515, the one process I killed; `NORESULT`), and the reference build
  under `timeout 120` was killed at the bound after 92 `ok` rows (`ref_optier_disp.log`,
  `FATAL: signal 15`). The suite is registered without a display only.

## Checks at the end

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; issue 1920's stamp
stays `open=7` (Open 2 closed by this item, Open 9 new; open are 1, 3, 4, 5, 7, 8, 9).
`git -C /home/analog/gopw status --short`: the thirteen changed files of this item, this
receipt, and `doc/claude/left_1915_batch/CREW_BRIEF.md`, which was untracked when I
started; no file with `~` (`git status --short --ignored`). `wc -m CLAUDE.md`: 39991.
`info complete` 1 for the eight Tcl files changed. `git -C /home/analog/gopa status
--short`: `.BUILD_BEFORE_ROUND_TWO_DO_NOT_EDIT` only, as before. Nothing was committed.

## Faults of my own

- My deck probe (`std2.tcl`) gave the product a run directory under `tests/headless/.scratch`
  that the scratch helper does not sweep, and `ase::rundir` made it: an empty
  `_lstd2_fixed/` appeared in `/home/analog/gopa/tests/headless/.scratch/` (the reference
  build, which is read-only) and in the clone's. I removed both by their own path;
  `git -C /home/analog/gopa status --short` shows what it showed before
  (`.BUILD_BEFORE_ROUND_TWO_DO_NOT_EDIT`).
- Row `SR6b` of `test_ase_campaign_1462` called a helper I had defined further down the
  file, and three runs of the suite ended with no result (`NORESULT`) before I saw it; the
  helper is defined before its first use now and the suite was run again.
- The first text of row `STD2` held the deck of a point with a card on the sheet against
  the deck of the same point with no Seed; they differ by the read-back block too. The row
  now compares against the deck of the sheet with no card.
- My first wording of the default note began "no Seed is set", which is untrue of a
  campaign whose stored Seed is one the simulator refuses (a state file with Seed 0); it
  reads "this campaign has no seed of its own" now. Sentence 5 first ended "where it
  carries one", untrue of a deck that carries a card ngspice skips; it ends "where
  ngspice takes one".
- I started `test_ase_optier_0963` on a display, an arm it is not registered for, and it
  did not end; I stopped my own process after 161 s. Stopping it and the bounded run on
  the reference build each left an emergency-save folder of xschem in `/tmp`
  (`xschem_emergencysave_bandgap_*`); I removed the one my log names
  (`..._zaswFoNOeR`) and left the other, which I cannot tell from those of other sessions.
- One listing of `/tmp` printed far more lines than it should have (the folders above
  exist by the hundred).

## Time

Started 07:21, the last suite 08:01, the guards taken out by 08:05, this receipt by 08:08:
about 47 minutes of the 80.
The machine was fast today (a suite of this family ends in under ten seconds), which is
why the whole family could be run.

## Close pass (2026-12-06, 08:25 on; the verifier's report `/home/analog/gbs15/driver/verify_L.md`)

On top of `b006c5bb1`, left uncommitted. Each finding was probed first; all reproduced.
Raw decks for M1 to M4 and the `seed=random` card: `ng2/*.cir`, `ng2/raw.log`, each deck
twice on both simulators.

| deck (`ng2/`) | ngspice 54: agauss / trrandom | ngspice 45.2 | says |
|---|---|---|---|
| `.option seed=42` inside `.subckt`, no other seed | 5.30213e-01 / 1.74784e+00 (the unseeded values) | two values each | the card is not taken (M2) |
| the same, `seed=500` in the deck | 500's, no warning | 500's | |
| `reset`, `setseed 42`, card 500 / 501 | 500's and 501's / 1.37734e+00 at both | the same | the setseed is the last word for the run's draws (M3) |
| `reset`, `setseed 42`, no card | 4.78376e-01 twice / 1.37734e+00 | two values / 1.377345e+00 | |
| `option seed=42` in `.control`, card 500 / 501 | 500's and 501's / 1.37734e+00 at both | 500's and 501's for both | builds differ (M4) |
| `option seed=42` in `.control`, no card | 5.30213e-01 / 1.37734e+00 | two values each | |
| `.include corner.cir` (holds `seed=42`) above `seed=500` | 42's, one warning | 42's | the file's card stands where the include is (M1) |
| `seed=500` above the include | 500's, one warning | 500's | so the card's place cures it |
| `.option seed=random` | two values | two values | |

**H1: CURED.** `ase::campaign_run` hands its netlist to `ase::campaign_notes`; it is the
only place a campaign note is said by a run (the form's note line is the other reader, and
`ase::campaign_rerun` says none). `ase::ui::camp_notes` tells core when the bench has no
netlist on disk (`sheet` `unknown`, by the full text of `ase::ui::optsheet_netlist_read`,
not the reduced copy); `ase::campaign_notes` and `ase::campaign_noseed_note` then say the
campaign's and the options' part and that what the sheet sets is known once the netlist is
made. Rows: `SC0` (for every campaign of band SC the `notes` of the runner's answer are
the note asked for with that netlist) and every SC row now reads the run's own notes;
`HR1` (display arm: a schematic with a code block `.option seed=42`, Simulation >
Campaign, Seed box empty, `ase::ui::camp_run`: the note before, the echo, the decks, the
draws, the note after); `GR1d` of `test_ase_campaign_gui_1464` (the form with no netlist).

**M2: CURED.** `ase::run_seed_events` passes over `.subckt` ... `.ends` (and the body of a
library section). Row `SC8` (run: the points draw the default's values, decks `seed=1`,
`seed=2`), `NS4l`.

**M3: CURED.** `ase::run_seed_stream` reads the lines in the order the simulator runs them
(the netlist's own block, the pre-commands, the verbatim lines) and answers the last
setseed and whether a re-read comes after it. `reset` then `setseed` is a setseed with no
re-read after it (sentence 5). Sentences 6 and 7 say "and then re-read". Row `SC9` (run,
both simulators), `NS4l`.

**M4: CURED by a sentence that claims no more than both simulators do** (20 and 21
below): new adapter hook `user_reread_line` (`reset`, `mc_source`) tells a re-read from a
line that sets the seed option. Row `SC10` (run: read-time draws follow the points' seeds
on both; run-time draws are one of the two measured behaviours), `NS4l`.

**M1: CURED, bounded.** The scan follows `.include` (and `.inc`) lines in place, not `.lib
<file> <section>`. **Size: 1 MiB** (`ase::run_seed_include_max`): a stimulus, corner or
option file a designer writes is kilobytes and a foundry model file is megabytes; a
megabyte is cheap because what a file held is kept until its size or time changes
(`ase::run_seed_file_events`), which matters since the form's note is recomputed at every
keystroke. **Depth: 3** (`ase::run_seed_include_depth`): the netlist, a file it includes,
one that file includes; deeper is a library. A relative name is looked for in the bench's
run directory, the campaign's bench for a point, `::netlist_dir` and the working directory
(`ase::run_seed_dirs`). A card found in a file moves the campaign's card to line 2 as a
card of the sheet does; a file that was not read (too large, too deep, not found) is named
in a clause (18, 19). Rows `SC11` (a read include: Seed 500 wins, decks line 2; no Seed:
alike, the file named), `SC12` (an include of more than a megabyte with `seed=42` at its
end: the clause, and the points do draw alike), `NS4l` (an include that is not found).
Consequence: a bench that `.include`s a large model or cell library gets that clause in
its campaign note and one more sentence in the Tran form.

**M5: CURED.** Tip `campaign-no-seed` reworded (below); its proof also holds the sentence of
a bench whose control lines seed the simulator; `test_startup_quiz` passes.

**M6: CURED.** Runs beside SC1 to SC4, both simulators: `SC5` (a seed row of the options
with a card on the sheet: ordinary run and points), `SC6` (the ordinary run's line for a
setseed), `SC5`/`SC6` hold the SHEET and SETSEED lines of the Tran form against runs,
`SC7` (a `seed=random` card: ordinary runs and points), `SC8` to `SC12` as above.
`test_ase_real_sim_1920` now takes 8 s on each arm with the user's build and 6 s with
45.2 (load 5; `sum.txt`), where it took 7 to 9 s before the close pass: the runs added are
tens of milliseconds each.

**Lows.** L2 cured (a setseed among the pre-commands or an analysis's verbatim lines is
named as theirs: "the bench's pre-commands", "the verbatim lines of an analysis", with
"change it there"; row `NS4l`). L4 LEFT: the forms hand the scan a reduced netlist with
the title line gone, so the first line cannot be passed over as a title (declared limit;
hand-written netlists only). L3 LEFT: the form shows the refusal in place of the notes and
the run is refused, so the sentence is never read. L1, L5, L6, L7: as the verifier wrote,
nothing to cure (L5: the warning is in each point's log only; L6 is in "Existing benches"
above). Suspicion 3 of the report (the Tran form's line before the bench has a netlist
speaks as for a sheet with no seed text) is older than item L and LEFT; it is in the
issue's limits.

### Sentences of the close pass, word for word

New:

16. The Campaign form's note for a bench with no netlist yet, no Seed and no seed row:
    `campaign: this campaign has no seed of its own and the bench's options set none:
    unless the sheet itself sets a seed, ASE-L seeds its points from 1 (shard N is seeded
    1+N) and each point has its own draw, the same on every run; what the sheet sets is
    known once the netlist is made (Netlist, or Run)`
17. The same form, no netlist yet, a Seed typed or a seed row in the options (one line
    more under the note): `campaign: what the sheet itself sets (a seed card, a setseed in
    its control lines) is known once the netlist is made (Netlist, or Run), and this note
    then says it`
18. A clause at the end of the sentence that says what the points carry (1, 2, the
    options' two, "seeded from 500; ..."), when an include was not read: `; an included
    file that was not read (sc_models.cir) may set a seed of its own, which the simulator
    would take first: every point would then draw alike under it`
19. The Tran form, the same case: `An included file that was not read (sc_models.cir) may
    set a seed of its own, which ngspice would take first.`
20. `campaign: the bench's own control lines set the seed option themselves ("option
    seed=42"): ngspice builds differ in what that seeds, and on some of them what is drawn
    during the run is then the same at every point; take the line out, or check the spread
    of the points`
21. With no Seed over such a line: `campaign: this campaign has no seed of its own, and
    ASE-L adds none beside the bench's own control lines, which set the seed option
    themselves (option seed=42)`

Changed:

- 6: `campaign: the sheet's own .control lines run "setseed 42" and then re-read the
  circuit: ngspice takes the seed card of the deck again at every re-read, so what it draws
  after one follows the seed card of the point's deck, not the setseed`
- 7: `campaign: the sheet's own .control lines run "setseed 42" and then re-read the
  circuit, and ngspice takes no seed card from the points' decks: every point draws alike
  under that setseed, on every run; type a Seed and each point gets its own draw`
- 2, 4, 9, 10 for a card in an included file: `... the netlist itself sets seed to 42 in
  sc_corner.cir, a file it includes, which every point's deck carries: ...`; `campaign:
  the netlist includes a file with a seed card (seed=42 in sc_corner.cir): each point's
  deck carries the campaign's seed above it, and ngspice takes the first seed card it
  reads, so the campaign's seed decides; ngspice warns that it found more than one`; `RTS
  noise repeats exactly under the seed the netlist itself sets (seed=42 in sc_corner.cir,
  a file it includes), which ngspice takes before a row of Simulation > Options…; change
  it in that file.`
- 5, 6, 7, 11 for a setseed that is not on the sheet: they begin `the bench's pre-commands
  run "setseed 9" ...` or `the verbatim lines of an analysis run ...`, and 11 reads `RTS
  noise repeats exactly under the setseed of the bench's pre-commands (setseed 9): what
  ngspice draws during the run follows that, whatever seed the deck carries; change it
  there.`
- Tip `campaign-no-seed`, the question (True): "On a bench that sets no seed of its own,
  an ASE-L campaign with the Seed field left empty still gives every point its own
  mismatch sample, and the same samples again the next time it is run." The explanation:
  "ASE-L seeds such a campaign itself: the first point carries seed 1, the next 2 and so
  on, and the note in the Campaign form says so. Type a Seed (Simulation > Campaign...) to
  choose another. A seed the bench sets is left as it is: a row in Simulation >
  Options..., a seed card on the sheet, or a setseed and reset in its control lines, as
  the sky130 Monte Carlo examples have. The note then says what the points draw."

### Red first, close pass

Each cure taken out in memory (`brk.tcl`, breaks `C1` to `C7`; `brk_sum.txt`), the suite
of the clone sourced after it:

| the cure taken out | red |
|---|---|
| C1 `ase::campaign_run` asks for its note with no netlist | `SC0`, `SC1` to `SC5`, `SC7`, `SC9` to `SC12`; on a display also `HR1` |
| C2 `ase::ui::camp_notes` always says the sheet is known | `HR1` (display); `GR1d` of `test_ase_campaign_gui_1464` |
| C3 the scan does not pass over subcircuits and library sections | `SC8`; `NS4l` |
| C4 `ase::run_seed_stream` forgets the order (any re-read counts) | `SC9`; `NS4l` |
| C5 no `user_reread_line` (a line that sets the seed option counts as a re-read) | `SC10`; `NS4l` |
| C6 the scan does not enter an included file | `SC11` |
| C7 no clause for an include that was not read | `SC12` |

### Suites of the close pass (`sum.txt` from `CLOSE2 BEGIN`; one at a time, as before)

All ALL PASS; "user" is ngspice-54 on PATH, "45.2" is `/usr/bin/ngspice` first. After the
last change of a product string (one phrase of the adapter, "the verbatim lines of an
analysis", held by row NS4l) these were run again: `test_ase_real_sim_1920` (the four runs
and both driver-shaped starts), `test_ase_trnoise_1466` (three runs),
`test_ase_campaign_1462` without a display, `test_ase_campaign_gui_1464` and
`test_ase_trnoise_gui_1467` on one, `test_ase_core` without, `test_startup_quiz` on both,
`test_issue_stamp`; the other figures of the table are from the chain just before it
(`CLOSE2` in `sum.txt`).

| suite | without a display | on a display |
|---|---|---|
| `test_ase_real_sim_1920` | user 88 checks (the `skip:` of HR1, which needs a display), 8 s; 45.2 82 (that skip and the one of bands D and BG), 6 s | user 89, 8 s; 45.2 83 (the skip of bands D and BG), 6 s |
| the same, as the regression driver starts a case (`e_t1.sh`, tags `Lh4`, `Ld4`) | `T1-PASS banner=1 died=0`, 88 checks, 7.4 s | `T1-PASS banner=1 died=0`, 89 checks, 8.6 s |
| `test_ase_campaign_1462` | user 177; 45.2 167 (one skip) | user 177; 45.2 167 |
| `test_ase_campaign_gui_1464` | 78 | 164 |
| `test_ase_trnoise_1466` | user 91; 45.2 91 | 91 |
| `test_ase_trnoise_gui_1467` | 19 | 65 |
| `test_ase_run_seed` | user 14 (the skip of RS5b); 45.2 15 | user 14 |
| `test_ase_core` | 695 | 695 |
| `test_startup_quiz` | 328 | 413 |
| `test_issue_stamp` | 102 | |
| `test_ase_rundir_1704`, `test_ase_predeck_1439`, `test_ase_optsheet_1441`, `test_ase_preflight`, `test_ase_optier_0963` | 40, 78, 72, 381, 111 | `test_ase_optsheet_1441` 105 |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (issue 1920 keeps
`open=7`). `git status --short`: ten files, all of item L (`src/ase.tcl`,
`src/ase_window.tcl`, `src/startup_quiz_bank.tcl`, the three suites, the two specs, the
issue file, this receipt) and the brief that was untracked before; no `~` file. `wc -m
CLAUDE.md`: 39991. `info complete` 1 for the six Tcl files. The decks of a point of a
campaign with a Seed, on a sheet with no seed text, are still byte for byte the reference
build's (`decks_close/` against `decks_ref/`, `cmp`), and those of a campaign with no Seed
are what the fix pass wrote. The driver stand-in's first start of the close pass (tag
`Lh3`) lists the issue file as new in the tree: I was editing it while the case ran; the
suite writes nothing there (tag `Lh4`, run with nothing else going on, lists nothing).

Not measured in the close pass: what the scan costs on a very large netlist (the form's
note asks for it several times at every keystroke; a file's findings are kept, the
netlist's own are not); an include whose path holds a variable or a `~` (it is named as
not read); `mc_source` (taken as a re-read by reading ngspice's behaviour for `reset`).

Time: 08:25 to 08:45, about 20 minutes of the 50.

### Faults of my own, close pass

- The first text of the five new rows that read a note took the wrong element of the
  list (the second sentence, not the first); seen before any run and corrected.
- A list literal in row `NS4l` was broken over lines, which put two blanks where the
  answer has one; the row was red for that alone, once.
- The verifier is right that band ST judged the code by a model with the code's own blind
  spots, and that I had written in a comment that the runner hands its netlist over when
  it did not.

## Second look (2026-12-06, 08:54 on; section "Second look: the close pass" of `verify_L.md`)

Worked in the built copy `/home/analog/gopl` (the tree of `4cc58f78b`, no `.git`), because
a full regression was running in the clone; the driver carries the files over. Logs:
`/home/analog/gbs15/L/s2_*.log`, `s2_sum.txt`, `brkl_sum.txt`.

**S1: CURED.** `ase::ui::netlist_stale` (new, `src/ase_window.tcl`), asked by
`ase::ui::camp_notes`; `ase::ui::optsheet_netlist_path` (new) names the file the reader
opens. What "stale" is: the design's schematic file is newer than the netlist file; or a
file of the stack of an editor window that holds the design is (`xschem windows` lists
the sheets a window descended through, so those cost nothing); or the CURRENT editor
window holds the design and has unsaved changes (`xschem get modified`). A stale netlist
is not read at all and the note is the one of a bench with no netlist yet. Not asked,
each for want of a cheap answer from Tcl (the form's note is recomputed at every
keystroke): the sheets of the hierarchy no window shows; the unsaved changes of a window
that is not current; whether an unsaved change is older than the last netlist. The last
one has a cost the user sees: a sheet with unsaved changes keeps the cautious note until
it is saved, also right after a run (the C side counts edits in `xctx->modify_seq`, which
no Tcl command reads; one `xschem get` word for it would let the form tell).

Rows, through the form on the display arm (`test_ase_real_sim_1920`), the note read from
the widget:

- `HR2`, an unmodified sheet with the card and a netlist just made: `campaign: this
  campaign has no seed of its own and the netlist itself sets seed to 42 on a card of the
  sheet, which every point's deck carries: what follows the seed is drawn the same at
  every point and on every run; give the campaign a seed and each point gets its own
  draw, the same on every run`
- `HR3`, the card taken off the sheet after that netlist: `campaign: this campaign has no
  seed of its own and the bench's options set none: unless the sheet itself sets a seed,
  ASE-L seeds its points from 1 (shard N is seeded 1+N) and each point has its own draw,
  the same on every run; what the sheet sets is known once the netlist is made (Netlist,
  or Run)` (before the cure: the sentence of HR2, over a sheet with no card)
- `HR4`, that sheet saved and run again (the note then reads the new netlist: `campaign:
  this campaign has no seed of its own, so ASE-L seeds its points from 1; shard N is
  seeded 1+N, ...`), then a card put on the sheet: the sentence of `HR3` (before the
  cure: "so ASE-L seeds its points from 1; shard N ...", over a sheet with a card)

**S3: CURED** in `ase::run_seed_events` (a line inside `.control` that begins with a dot is
scanned as a card or an include) and `ase::run_seed_stream` (it passes over such a line,
so it is no "seed option set by control lines"). Row `SC13` (run, both simulators): under
Seed 500 the campaign's card is on line 2 and both kinds of draw are those of a sheet with
no card; with no Seed the card stands and the points draw alike; the sentences are the
sheet card's (4 and 2).

**S2: LEFT** as told, written into the issue's limits with the verifier's measurement.

**Lows.** A comment after an include's name is cut (`ase::run_seed_events`: what a pair of
quotes holds, else up to `;`, or `$` or `//` after a blank; `//` inside a path is kept);
row `SC13`. The cache and a rewrite within one second, an unread include under a typed
Seed, a file that includes itself: in the issue's limits. S7 (a relative include makes
every campaign point exit 1): not mine, left to the driver. S9: nothing to cure.

Red first (`brkl.sh`, the cure taken out in memory in the copy): `netlist_stale` always
0: `HR3`, `HR4`; a dot card inside `.control` not scanned: `SC13`; the comment not cut:
`SC13`.

No sentence is new in this pass: the stale case says sentences 16 and 17 of the close
pass.

Suites in the copy, one at a time: all ALL PASS (`s2_sum.txt`). `test_ase_real_sim_1920`:
without a display 89 checks on the user's build (the one `skip:` line of HR1 to HR4) and
83 on 45.2 (that line and the one of bands D and BG); on a display 93 and 87; 8 s and 6
to 7 s. `test_ase_campaign_gui_1464` 78 / 164; `test_ase_campaign_1462` 177 / 177;
`test_ase_trnoise_1466` 91 / 91; `test_ase_trnoise_gui_1467` 19 / 65; `test_ase_core` 695
and `test_startup_quiz` 328 without a display. `info complete` 1 for the Tcl files
changed. Not run in the copy: `issue_stamp.tcl` (the copy has no history; the stamp line
of issue 1920 is untouched), the driver-shaped start, `test_ase_run_seed`.

Files changed in `/home/analog/gopl` in this pass: `src/ase.tcl`, `src/ase_window.tcl`,
`tests/headless/test_ase_real_sim_1920.tcl`, `doc/claude/specs/ase_l.md`, the issue 1920
file, this receipt.

Time: 08:54 to 09:02, about 8 minutes of the 30.
