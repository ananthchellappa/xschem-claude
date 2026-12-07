# R6-R: the ASE-L status bar (issue 1948), builder's receipt

Copy `/home/analog/g6r` (clone at `0104ce013`), not committed. First cut 09:01 to 09:41;
second pass (after the second reader, `/home/analog/gbs15/driver/verify6_R.md`) from 10:19;
third pass (after the reader's second look, appended to that file) from 11:16,
2026-12-07. This file describes the last state. Probes and logs:
`/home/analog/gbs15/R6/R/` (`before/`, `cut1/`, `pass2/`, `pass2share/`, `pass3/`, `v2/`,
`reh/`, `reh2/`).

## Procs changed or added (full names, both passes; the second pass marked)

Added:
- `ase::rundir_write_why`, `ase::rundir_write_said`, variable `ase::rundir_said` (`src/ase.tcl`;
  second pass: they replace the first cut's `ase::rundir_unwritable_why`, which is gone)
- `ase::ui::door_note`, `ase::ui::door_back`, `ase::ui::status_front`, variable
  `ase::ui::doorwas` (`src/ase_window.tcl`; second pass: `door_note` and `door_back` note and
  restore the line too; `status_front` leaves the Simulation Log window where it is)
- second pass: `ase::ui::door_own_done`, `ase::ui::busy_said`, variable `ase::ui::runfrom`

Changed:
- `ase::netlist_in_place`, `ase::run_existing`, `ase::run_deck` (second pass: the sentence
  where the write fails). `ase::netlist` is as at `0104ce013` again.
- `ase::ui::door_refused` (optional `noted`, `keep`; notes, raises)
- `ase::ui::door_done` (second pass: lifts its own, else touches nothing)
- `ase::ui::entry_refused` (optional `keep`)
- `ase::ui::kept_refusal` (the raise)
- `ase::ui::optexport`, `ase::ui::do_run`, `ase::ui::do_run_existing` (the run-busy arm:
  `ase::ui::busy_said`; second pass: the first cut's check of the directory is taken out)
- `ase::ui::run_for_window` (second pass: sets `runfrom` around its call of `do_run`)
- `ase::ui::run_raised` (second pass: a run-directory sentence goes through `door_refused`)
- `ase::ui::design_window` (second pass: takes its own sentence down when it works)
- `ase::ui::netlist_display_text` (second pass: a run directory that cannot be made)
- `ase::ui::camp_run` (netlist arm: `door_refused` and the form's note)
- `ase::ui::campres_rerun` (second pass, netlist arm: `ase::ui::campres_refused`)

Tests and text: `tests/headless/test_ase_status_bar_says_it_1948.tcl` (new; `hcases` and
`dcases` of `tests/run_regression.tcl`); rows B3, X4 of
`tests/headless/test_ase_campaign_form_follows_1940.tcl`; proc `x_state` of
`tests/headless/test_ase_find_var_1909.tcl`; four questions in `src/startup_quiz_bank.tcl`
(second pass: `ase-run-directory-unwritable-sentence` and
`ase-export-during-run-says-it-over-status` reworded, proofs moved to the new procs);
`doc/claude/issues/1948-…md` (rewritten in the second pass, `ISSUE-STAMP: ok (0 problems)`).

## The third pass (the reader's second look: S, T, U)

Procs of this pass. Added: `ase::ui::line_stands`. Changed: `ase::ui::door_back`,
`ase::ui::status_back`, `ase::ui::kept_lift`, `ase::ui::var_find` (one call),
`ase::ui::revert_state`, `ase::ui::do_load_state_from`, `ase::ui::load_state` (one call
each). Suite: rows T9 to T13. Nothing else of the code changed; the quiz is as it was.

**S. How a lift decides now.** A lift puts back the line that stood under its sentence
only if `ase::ui::line_stands` finds an owner's record that says that line at this moment:
the kept refusal's (`keptwhy`), a fifth-round entry's (`statwas`), a door's (`doorwas`), or
the no-cards notice with its cause asked again (`ase::op_cards_unsaved_why`). It is asked
at all three restores: `ase::ui::door_back`, `ase::ui::status_back`, `ase::ui::kept_lift`.
For the records to be true, an owner whose lift is asked while its sentence stands UNDER
another's hands what it had noted (word, colour, line) to the record of the sentence over
it and is spent:
- `ase::ui::kept_lift` with a door's sentence over the kept one (the reader's S3): the
  door's record takes the word, colour and line from before the kept refusal; while an
  offence remains, the door's noted line is rewritten from what remains (as that proc
  already did for a fifth-round sentence over it);
- `ase::ui::status_back`, asked when its sentence is not the one standing (S4, S11: a
  Find that answers, an Export that writes under a door's or a kept sentence): hands on
  and unsets `statwas`. `ase::ui::var_find` puts back the other entry's sentence it had
  taken down for the length of its work and then asks `status_back` for exactly this;
- `ase::ui::door_back`, asked when the door's sentence is not standing but is the line
  noted under a kept refusal (S9): hands on to `keptwhy` and unsets `doorwas`.
No text of `doorwas`, `statwas` or `keptwhy` is put back without that question.
Walked with the reader's own probes on the copy (`v2/p3b.now3.txt` against the second
pass, `v2/p3b.pass2.txt`): eight lines differ, S3 (two), S4, S8's last step, S9, S11 and
S14 (two); S1, S2, S5, S6, S7, S7b, the rest of S8, S10, S12, S13 are as they were. The
13 sequences of the first look (`v2/p3.now3.txt` against the reader's `L2/p3.now.txt`):
no line differs once a long line's cut is put equal.

**T. Built: one call in each of three procs.** `ase::ui::revert_state`,
`ase::ui::do_load_state_from` (Session > Load State's OK) and `ase::ui::load_state` call
`ase::ui::kept_lift` after their `ase::ui::populate`: the kept refusal is asked of its
cause in the state now shown and goes when the row is good; it stays (rewritten) when
not. Row T13 drives Revert; the reader's S14 drives Revert and `ase::ui::load_state`
(both: the sentence gone, `Status: Error` of the failed run left). **Not driven:** the
Load State form in the user's form (the reader's R7 steps); it reaches the same call.

**U. Papers only**, as asked: issue Limits (what a run refused for a read-only deck has
already deleted) and Open 9 (refuse before anything is deleted, or say what was
deleted). Nothing built.

Rows, red first. The suite against the second pass's Tcl (`pass2share/`: the copy's
`ase.tcl` and `ase_window.tcl` as they stood at 11:16), display arm, `pass3/gui.pass2.log`:
`RESULT: 5 FAILED (41 passed)`, red T9 (S3), T10 (S4), T11 (S11), T12 (S9), T13 (T). On
the copy now, `pass3/gui.now.log`: `RESULT: ALL PASS (46 checks)`. (A first writing of T10
put the design's file back after the Find and was green on the second pass's code: it
was not the reader's sequence; in the reader's order it is red there.)

## The second pass, point by point

**1. H1, L5: nothing is asked in advance.** `ase::rundir_unwritable_why` and its four
callers are gone, and with them the folder `.ase_probe_try_*`. The sentence is made by
`ase::rundir_write_why` AFTER a write has failed, at the places that write:
`ase::netlist_in_place` (the directory cannot be made, the old netlist cannot be deleted,
the new one was not produced), `ase::run_existing` and `ase::run_deck` (the directory
cannot be made, the deck cannot be opened for writing), and at
`ase::ui::netlist_display_text` (the directory cannot be made). What the disk shows then
picks the words; a failure it cannot name is passed on as raised. Row D5 counts the calls
of `ase::cap_dir_takes_entry` during a netlist that works and one that is refused: none.

Measured on `/home/analog/gopw` and on the copy with the reader's probe plus one case
(`v2/p4.tcl`, `v2/before.txt`, `v2/now.txt`; stand-in simulator, display arm). Every
entry not listed is the same on both (status, colour, line, Command window, runs):

| run directory | entry | before | now |
|---|---|---|---|
| `0555`, old files writable | Run | runs, green `Ready` | the same |
| | Netlist and Run, Run Campaign | `Error`, no line; CIW `error deleting "<S>/grun/bench.spice": permission denied` | `Error`, line and CIW: `…/grun cannot be written: make it writable, or set another…` |
| | Recreate | the same raw error on the line too | that sentence |
| | Display, Export (other folder), Create device OP .save file | work | the same |
| `0555` and empty | Run | `ase: no netlist artifact: … (run … Recreate first)` | the same |
| | Recreate, Netlist and Run | `ase: netlist not produced: <S>/gemp/bench.spice` | `…/gemp cannot be written: make it writable…` |
| | Display | `ase: no netlist yet: …` | the same |
| missing under a `0555` folder | Run, Recreate, Netlist and Run | `can't create directory "<S>/gpar/sub": permission denied` | `…/gpar/sub is not there and cannot be made, because <S>/gpar cannot be written: make that folder writable…` |
| | Display | that error raised out of the entry (rc 1), status untouched | rc 0, `Error`, that sentence on the line |
| a file (L2), or under a file | Recreate, Run, Netlist and Run | `can't create directory "<S>/afile": file already exists` | `…/afile is a file and not a folder: remove or rename that file…` |
| | Display | raised out of the entry | that sentence |
| writable, files `0444` (L1) | Run, Netlist and Run | `Error`, no line; CIW `couldn't open "<S>/grun/bench_ase.spice": permission denied` | `Error`, line and CIW: `…/bench_ase.spice cannot be written, the file is read-only: make it writable or delete it…` |
| | Recreate, Display | work | the same |
| missing under a writable folder | all four | made; work | the same |
| a blank in the path, `0555` | Recreate / Run | `error deleting "<S>/my run dir/bench.spice"…` / runs | the first sentence with the whole path / runs |

Not in that probe: `Re-run Point` (row E10 drives it) and the real simulator (below).
**For the driver, older and not mine:** a Run in a `0555` directory with the old files
writable appends to the old results file and ends green (the reader's H1 measurement);
it is Open 8 of the issue file.

**2. M2, L1, L2, M3.** The table above; `Re-run Point`'s netlist failure goes through
`ase::ui::campres_refused`, so it stands on the line above the results table too. Cures
followed: in the suite rows E3 (directory made writable), E4 (another directory typed in
Setup > Run Directory…), E7 (deck made writable; deck deleted), E8 (the file removed),
E9 (the folder over it made writable), E10 (directory made writable, `Re-run Point` again);
in the user's form with the real simulator (`reh2/ulogs/a1366.txt`): U5 directory made
writable, U6 deck made writable. Setting another directory works for all (it is E4).

**3. H2, L3.** `ase::ui::door_note` notes the word, the colour AND the line the bar shows,
whatever put them there, and touches no other record; `ase::ui::door_back` gives all three
back; `ase::ui::door_done` lifts a door's own sentence (or a sentence of issue 1940's
entries, as before, through `ase::ui::status_back`) and otherwise touches nothing. The
first cut's fall-through to `ase::ui::set_status … [ase::ui::status_resting]` is gone: it
was what wrote `Ready` over a failed run and took the Tran row's sentence down.
`ase::ui::design_window` calls `ase::ui::door_own_done` when it works, which lifts only
when the door's record holds the Design Window's own sentence (it is called by other
entries on their way and must not lift theirs).
**Why the doors keep a record of their own (`doorwas`) beside issue 1940's (`statwas`):**
rows X3, X4 and Y of `test_ase_campaign_form_follows_1940` need a door's sentence NOT to
count as one of the fifth round's entries' (a Find that answers must leave a netlist's
sentence standing, and give it back when it had stood under the Find's). The rule, the
shape of the record `{sentence word colour line}` and the restore are issue 1940's; the
lift of the fifth round's sentences still goes through `ase::ui::status_back`. If the
driver wants one record, that is a change to `ase::ui::entry_refused` and those rows.
The reader's 13 sequences walked again (`v2/p3.now.txt` against `v2/p3.cut1.txt`): they
differ only where asked: Design Window pressed again (line gone), Run in `0555` (runs),
the kept refusal (`Error` and the Tran sentence stay through Display and Recreate); the
campaign rows are as in the first cut (form over session, `Stop` normal).

**4. During a run.** `ase::ui::busy_said`: `ase::run_refuse` (Command window, as before)
and `ase::ui::entry_refused … keep`. Used by Export, Netlist and Run, Run. The run key
(`ase::ui::run_for_window`) sets `ase::ui::runfrom` to `sheet` for its call, and `do_run`
then says it in the Command window alone, as before. `do_run` keeps its one argument:
`test_ase_run_key_1764` replaces it with a one-argument stand-in (a two-argument call
reddened nine of its rows on the way).

**5. M1, L4.** The first cut gave `Running` back when a fifth-round sentence stood over
the run; now the word is left as found in every case (row X4 changed with it), said in
the issue's Limits and in the quiz question. Issue Open 4 of the first cut is gone (the
run is not refused any more); the table above has the measured "before" for Run.

**6. M5, M4.** The Simulation Log came forward because of my raise: `ase::ui::log_open`
makes a plain `toplevel` (no `wm transient`, no group), and `status_front` raised every
window of the session that stood over it. It now skips `<session>.logwin`. Measured: row
F7 (red on the first cut), and the user's form at 1366x768 (`reh2/ulogs/a1366.txt` U4:
before the key `… Simulation Log, Waveforms, SESSION, SHEET`; after the refused key `…
Simulation Log, Waveforms, SHEET, SESSION`, the sheet covered by the session window 54 %,
keyboard on `.drw`). Forms and Campaign Results are still put over the session window
(the Campaign form's `Stop`). Open 1, 2 and 3 of the issue say the three things for the user.

**7. L6.** `t_over` reads the order once it has been the same for 200 ms, bound 4 s.

## Rows and how each was seen red

The suite against the unrepaired Tcl (`before/share`: HEAD's `ase.tcl`, `ase_window.tcl`)
and against the first cut (`cut1/share`: HEAD plus the reader's two diffs), display arm,
logs `pass2/gui.before.log`, `pass2/gui.cut1.log`, `pass2/gui.now.log`:
- before: `RESULT: 30 FAILED (11 passed)`. Red: D1 D2 D5 D6 E1 E2n E2 E3 E4 E5 E6 E7 E8 E9
  E10 T1 T2 T3 T4 T7 T8 X1 X3 X4 X6 F1 F3 F4 F6 F7. Green: D0 D1b D3 D4 E2b T5 T6 X2 X5 F2 F5.
- first cut: `RESULT: 13 FAILED (28 passed)`. Red: the second pass's rows D5 (the advance
  probe), D6 (a file), E6 (H1), E7 (L1), E8 (L2), E9 (M2), E10 (M3), T7 (H2), T8 (L3), X6
  (Netlist and Run, Run during a run), F7 (the Log window), and D2, X4 (their expectation
  changed: the sentence for a missing directory names the folder; the word left as found).
- the second pass: `RESULT: ALL PASS (41 checks)`; with the third pass's five rows the
  suite has 46 checks on the display arm (`--nogui` `ALL PASS (8 checks)`, one `skip:` line).

## What I ran last, third pass (run_suites.sh, `env -u DISPLAY OMP_NUM_THREADS=2 AUDIT_DISPLAY=private`, nice, one at a time)

Verdict lines in `pass3/last.txt`: the new suite on the display arm, at
`AUDIT_SCREEN=1366x768x24` and on `--nogui`; `test_ase_campaign_form_follows_1940`,
`test_ase_number_readers_1941`, `test_ase_op_cards_on_edited_bench_1938`,
`test_ase_campaign_while_running_1939`, `test_ase_recreate_own_window_1933`,
`test_ase_find_var_1909`, `test_ase_optexport`, `test_ase_window` on the display arm; the
five fences on `--nogui`. All PASS: the new suite `ALL PASS (46 checks)` on the display
arm and at 1366x768, `(8 checks)` on `--nogui`. Beside the asked list, display arm, PASS
(`pass3/wider.txt`): `test_ase_dialogs`, `test_ase_core`, `test_ase_persist`,
`test_ase_run_key_1764`, `test_ase_netlist_refused_in_edited_block_1937`,
`test_ase_campaign_gui_1464`, `test_ase_preflight`, `test_ase_replace_keeps_1765`.
The full regression was not run (the driver's).

## What I ran last in the second pass (the same way)

Verdict lines: `pass2/last.txt` and `pass2/last2.txt`. The new suite: display arm,
`--nogui`, and `AUDIT_SCREEN=1366x768x24`. Family: `test_ase_window`, `test_ase_dialogs`,
`test_ase_optexport`, `test_ase_recreate_own_window_1933`,
`test_ase_campaign_form_follows_1940`, `test_ase_number_readers_1941`,
`test_ase_campaign_while_running_1939`, `test_ase_netlist_refused_in_edited_block_1937`,
`test_ase_op_cards_on_edited_bench_1938`, `test_ase_run_key_1764`, `test_ase_core`,
`test_ase_find_var_1909`. Fences, `--nogui`: `test_issue_stamp`, `test_home_isolation`,
`test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`.
All of them PASS: the family on both arms (`last.txt` display, `last2.txt` `--nogui`), the
new suite `ALL PASS (41 checks)` on the display arm and at 1366x768 and `(8 checks)` on
`--nogui`. Beside the family, PASS (`pass2/wider.txt`): `test_ase_rundir_1704` (both arms),
`test_ase_netlist_display`, `test_ase_design_window_ro_1761`, `test_ase_campaign_gui_1464`,
`test_ase_preflight`, `test_ase_run_campaign_checks_1932`, `test_ase_conv_gui_1460`,
`test_calc_pick`, `test_ase_interact`, `test_netlist_keeps_selection_1923`,
`test_ase_netlist_in_block_unsaved_1935` (display), `test_ase_campaign_1462` (`--nogui`).
The full regression was not run (the driver's).

## In the user's form (start line, a copy of their settings, real ngspice at 2 threads, 1366x768)

`reh2/ustart.sh`, `reh2/u.tcl`, log `reh2/ulogs/a1366.txt`: U2 Run in the `0555` directory
with the last run's files writable runs (10.5 s, green, every file but the netlist
rewritten, nothing left by a test of the directory); U3 Recreate there: the sentence, in
view (three text lines with that long path); U4 the run key on the sheet: above; U5, U6
the cures; U7 Netlist and Run asked in the session window during a run: `Running`, the
sentence on one line; U8 the run key during that run: Command window alone, which comes
over 24 % of the sheet (older); U9 the run's end: green `Ready`, no line.
`reh2/u2.tcl`, `ulogs/b1366.txt`: V2 the run directory a file: the sentence (three text
lines, in view), the file removed, Recreate writes; V3 a campaign of two points, Campaign
Results, a point selected, the directory `0555`, `Re-run Point`: the sentence on the line
above the table (in view) and over the session's bar (which is under the Results window,
as the reader measured); the directory made writable and `Re-run Point` again: green
`Ready`, the table's own line again. `reh2/u3.tcl`, `ulogs/c1366.txt`: V1 Netlist > Display
with the run directory not there under a read-only folder: no error box, `Status: Error`,
the sentence (five text lines with that long path, in view); the folder made writable:
Display answers `no netlist yet`, Recreate writes. The first cut's looks (`reh/logs`) hold
for cards 2 and 4 at both sizes. Not driven in the user's form in this pass: 1920x1080.

## Decisions that are the user's

The issue file's Open 1 to 8. Changed beside the cards and listed there or here: Run
Campaign says every netlist failure in the window (Open 6); after a good run the green
`Ready` comes back after an entry that works; `ase: netlist not produced` in a read-only
empty directory is now the sentence with the cure; `Re-run Point`'s netlist failure is on
the Results window's line; Design Window pressed again takes its sentence down.

## New defects met, not cured

- `ase::ui::camp_run` with no points says "ase: this campaign has no points to run" in
  the Command window alone, status untouched.
- A row refused at the run's door, then cured by a script that writes the state (not by
  Analyses > Choose…, Load State or Revert): its sentence stays until a run. Seen in the
  reader's sequence 8.
- A stop time given as a design variable with a negative value is not refused at the
  run's door at all (the reader's S13; older, a question).
- Older, the reader's: `Error` written over a run under way by Run Campaign, `Re-run
  Point`, Design Window; Run appending to the old results file (Open 8).

## What is left / for the driver

- A look on the user's Windows X server for the raise.
- The join in `src/ase_window.tcl`: `door_refused`, `entry_refused` (trailing optional
  arguments), `door_done`, `run_raised`, `design_window`, `camp_run`, `campres_rerun`.
- Not tried: a block one level down, a second schematic window in the user's form, a
  kept refusal under a campaign-busy sentence, an iconified session window.

`git status --short`:
```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_campaign_form_follows_1940.tcl
 M tests/headless/test_ase_find_var_1909.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1948-…md
?? doc/claude/left_1915_batch/receipts/R6-R-fix.md
?? tests/headless/test_ase_status_bar_says_it_1948.tcl
```
(`?? doc/claude/left_1915_batch/CREW_BRIEF.md` was there before I started.)
