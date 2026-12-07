# R5-N-fix: the numbers of a distribution and the co-simulation supply are decimal; the Tran form refuses a negative stop time (issue 1941)

Fifth round, builder N, one agent. Copy `/home/analog/g5n` (clone at `69c1848f5`), nothing
committed. Started 23:27 on 6 December 2026, written 00:35 on 7 December. Probes, logs,
pictures and the unrepaired Tcl: `/home/analog/gbs15/R5/N/` (`oldsrc/` is `src/` with the
three Tcl files of `69c1848f5`; `pf.sh` and `suite.sh` run a probe or a suite with either).
Issue file: `doc/claude/issues/1941-*.md`. Verdict: **done**, with one thing beyond the
cards that the driver must know about (the run's door, below), and one older defect on its
path left for the user's ruling.

# CLOSING PASS (after the reader's third look): the last state

Started 02:13 on 7 December 2026, written 02:14. Same copy, nothing committed. **Where
this section and the passes below differ, this section is the last state.**

- **LOW 1, repaired.** `ase::ui::kept_lift`: when an offence remains at OK of Analyses >
  Choose…, the line stays and is written again from what remains
  (`ase::door_refusal_clauses`, worded by the new `ase::preflight_kept_text` for the door
  and the "run before" that `ase::ui::kept_refusal` recorded); it named the cured `-5u`.
- **LOW 3, the row.** TF11 (display): two Tran rows with `-5u` and `-3u`, a refused press
  (the line names both), the first cured in the form: red, the line names `-3u` alone.
  Red under the reader's mutation (a lift while an offence remains; `logs/
  mut4_lift_while_offence.log`: TF11).
- **LOW 2, papers only**: Open 17 of the issue file, "joined with issue 1940's rule at
  the merge", with the steps. The stamp says `open=17`.

**For the join, exactly what the two procs write.**
`ase::ui::kept_refusal key err ?door?`: when `ase::preflight_kept_why $err $door $had`
answers a sentence, it (1) records in `ase::ui::keptwhy($key)` the list `{sentence
status-text status-background door had}`, where the text and the background are read
from the widget `<session window>.status.stat` (`cget -text`, `cget -background`) BEFORE
anything is changed, and only when the line over the bar is not already a kept refusal's
(a second refusal keeps the first record's word and colour and replaces the sentence,
door and had); (2) `ase::ui::set_status $key fail` (the word `Status: Error`, red; that
proc also takes any line down first); (3) `ase::ui::repair_banner $key {}`; (4)
`ase::ui::status_why $key <sentence>` (the line). It records NO line that stood before.
`ase::ui::kept_lift key`: nothing unless a record exists and `ase::ui::status_why_text
$key` is still the recorded sentence (else it drops the record). With an offence left:
`lset` the record's sentence and `ase::ui::status_why $key <new sentence>`; word and
colour untouched. With none left: `unset` the record, `ase::ui::status_why $key {}` (the
line down, no older line put back), and `<session window>.status.stat configure -text
<recorded text> -background <recorded background>` directly, not through
`ase::ui::set_status`.

Procs of this pass: `src/ase.tcl`: `ase::preflight_kept_why` (now calls the new
`ase::preflight_kept_text`); `src/ase_window.tcl`: `ase::ui::kept_refusal` (the record
holds door and had), `ase::ui::kept_lift`. `ase::ui::optexport`, `ase::ui::chana_ok`,
`ase::run_deck` unchanged since the third pass.

Runs, after the last edit of `src/` (02:13), each suite alone, all `PASS ... RESULT: ALL
PASS` (`logs/fam_p4n.sum`, `logs/fam_p4d.sum`); checks without / with a display:
ase_number_readers_1941 37 / 52 (and 52 at 1366x768, `logs/suite4_1366.sum`),
ase_optexport 70 / 70, ase_window 72 / 392, ase_dialogs 38 / 408, ase_predeck_1439 78 / 78
(RN2), ase_variant_1470 80 / 80 (LN10), startup_quiz 344 without a display. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. Nothing was driven in
the user's form in this pass.

---

# THIRD PASS (after the reader's second look): the last state

Started 01:50 on 7 December 2026, written 02:01. Same copy, nothing committed. Probes:
`/home/analog/gbs15/R5/N/v2/` (the reader's `g4.tcl` copied), `mut3.py`, `mut3.sh`. **Where
this section and the passes below differ, this section is the last state.** Reproduced
first on the code of my second pass: `v2/logs/g4_red_1366.out` (S1: after the good export
`Status: Error` and "Not run: ..." over a folder of 6 files; S2: the seventh key of
`1000000` took seconds, the sixth a few tenths).

## Repaired

**S1: the sentence a door put up comes down when its cause is gone and a door says so.**
New `ase::ui::kept_lift`: only while the line over the status bar is still the one
`ase::ui::kept_refusal` put up, and only when the bench has no kept offence left, it takes
the line down and puts the status back to what it said before the refusal. I did BOTH: a
good export (one line in `ase::ui::optexport`) and OK of Analyses > Choose… with the row
now good (one line in `ase::ui::chana_ok`, after the row is stored). A good run needed
nothing. **My lines in `ase::ui::optexport`, exactly, two in all:**

    if {[ase::ui::kept_refusal $key $r export]} { return }

first in the failure branch of `if {[catch {ase::optexport $st $d [dict create meta $meta]}
r]} {`, and

    catch {ase::ui::kept_lift $key}

first after that branch closes, before `set c [dict get $r counts]`. Rows TF9, TF10.

**S2: the note never draws to answer, and neither do the campaign's checks.** The checks a
draw makes before it draws are a proc of their own (`ase::mc_check`; `ase::mc_draw` asks
it first, so the two cannot differ); `ase::campaign_axis_count` answers how many points
an axis has from them; `ase::campaign_refusals` asks that count where it drew each axis,
and takes the campaign's size as the product where it drew every point; the note of
`ase::ui::camp_axis_sync` asks the same count where it drew for its "Points". So a count
above the campaign's ceiling is refused by arithmetic, and a count within it costs no
sample either. Measured in the user's form (`g4.tcl` R1, `v2/logs/g4_fix_1366.out`,
`g4_fix_1920.out`, against `g4_red_1366.out` and the reader's `g4_before_1366.out`): every
key of `1000000` is now of the size of a key on Before, the seventh included. Rows: MD8
(the checks, the draw counted: none), TF8 (the form: `1000000` and a count at the ceiling
typed a key at a time, the draw counted: none). A side effect to know: the runner and the
form now refuse a count above the ceiling before any sample is drawn (the memory of the
reader's L2 is no longer reached from the form; no ceiling was added).

**The sentence's words** (LOW): at the export's door `Not exported: ... Nothing was
written. Correct it in Analyses > Choose…`; at a run door on a bench that has no deck of
a run yet, `Not run: ... Nothing was written or started. Correct it ...` with no word of
a last run (rows TR7, TF6, TF10). **Rows** (LOW): TF5 holds what a parked row may still
keep (a variable's name, a braced text, an empty stop time, `10s`).

**Open list only**, as told: Open 14 (a start within the 14th or 15th figure of the
stop), 15 (the supply's sentence is in the Command window only), 16 (unticking Enable on a
row that holds a bad Tran value is refused in the form). The stamp says `open=16`.

**S3, not touched.** For item F's door, what `ase::campaign_refusals` returns for my
check, one element per kept offence of an enabled analysis, as a Tcl value:

    {noanalysis refuse {the tran analysis needs 'Stop time (s)' to be above 0, and '-5u' is not, so no point would run} {correct it in Analyses > Choose…}}

(the token is `noanalysis`, the bench-wide check's own; the text is element 2, the cure
element 3; `ase::ui::camp_refusal_line` joins them with `: `). Row TR7 holds that value.

## Procs of this pass

`src/ase.tcl`: changed `ase::mc_draw` (asks `ase::mc_check`), `ase::campaign_refusals`
(the count where it drew, twice), `ase::preflight_kept_why` (two optional arguments,
`door` and `had`). New: `ase::mc_check`, `ase::campaign_axis_count`.
`src/ase_window.tcl`: changed `ase::ui::kept_refusal` (an optional `door`; whether a deck
of a run is there; the record for the lift), `ase::ui::optexport` (the two lines above),
`ase::ui::chana_ok` (one line: `catch {ase::ui::kept_lift $key}` after
`ase::session_update $key $st`), `ase::ui::camp_axis_sync` (the count for its "Points", in
place of `ase::ui::camp_axis_points`). New: `ase::ui::kept_lift` (and the namespace array
`ase::ui::keptwhy`). `ase::run_deck` is as in the second pass.

## Rows and runs of this pass

The suite: 37 checks without a display (one `skip:` line, the TF rows), 51 with one, 51 at
1366x768 (`suite.sh new disp ... 1366x768x24`, `logs/suite_1366.sum`). New in this pass:
MD8 (two rows: the checks draw nothing; an axis's count), TR7 (the words at each door),
TF5 (what a parked row keeps), TF9 (the lift at OK of the form), TF10 (the export refused,
then good: two rows); changed: TF6 (a bench with no run yet), TF7 (a deck of a run
before), TF8 (a second row: the draw counted while `1000000` and a count at the ceiling
are typed).

One mutation of each check of this pass (`mut3.py`, `mut3.sh`, `logs/mut3.sum`), each
red: the campaign's checks draw again: MD8; one sentence for every door: TR7; always "the
last run": TR7; a parked row asked the full check (the reader's mutation f): TF5, both
rows; a good export does not lift: TF10; a good OK does not lift: TF9; the note draws:
TF8.

Each suite alone through `run_suites.sh`, after the last edit of `src/` (01:53), all
`PASS ... RESULT: ALL PASS` (`logs/fam_p3n.sum`, `logs/fam_p3d.sum`); checks without / with
a display: ase_number_readers_1941 37 / 51, ase_predeck_1439 78 / 78 (RN2),
ase_variant_1470 80 / 80 (LN10), ase_optexport 70 / 70, ase_campaign_1462 177 / 177,
ase_campaign_gui_1464 78 / 164, ase_campaign_relative_include_1929 34 / 38,
ase_campaign_tick_needs_axis_1928 3 / 10, ase_run_campaign_checks_1932 5 / 25,
startup_quiz 344 / 429, issue_stamp 102 / 102, ase_core 695 / 695, ase_dialogs 38 / 408,
ase_window 72 / 392, ase_form_buttons_in_view_1925 0 / 28. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

In the user's form, last code, 1366x768 and 1920x1080 (`gstart.sh new g4.tcl`): S1: the
export with `-5u` refused (`Not exported: ...`, no folder); the stop corrected, the export
again: `Status: Ready`, nothing over the status bar, the folder with its files and `tran
10n 2u`. S2: every key of `1000000` answers at once, the seventh as the first, and the
note says the campaign's ceiling. A key at the ceiling was not timed apart: row TF8 holds
that no sample is drawn for it.

Not run in this pass: the wider lists of the first pass, the full regression. A second
ASE-L window and a press during a run were not driven again.

---

# SECOND PASS (after the second reader, `/home/analog/gbs15/driver/verify5_N.md`): the last state

Started 01:10 on 7 December 2026, written 01:31. Same copy, nothing committed. Probes
of this pass: `/home/analog/gbs15/R5/N/v2/` (the reader's `pg.tcl`, `pg2.tcl`, `glib.tcl`
copied, run with `pv.sh` and `gstart.sh` of my own; `pb2.tcl`, `gm.tcl` mine), `mut.py`,
`mut.sh`. **Where this section and the first pass below differ, this section is the last
state.** Each finding was reproduced on the code as I had handed it back before any change:
`v2/logs/pg_new_red.out`, `v2/logs/pg2_new_red.out` (H1: the `sens` and the noise row
raised at the door; M2: the campaign `status done` with `-1` rows and
`/campaign/deck.spice`); for M1 the reader's own `gd_after_*` and `ge_after_1366` logs of
my code and my first pass's `logs/c5.out` (the Command window lowest, nothing in the ASE-L
window); L1, L3 and L5 by the mutation that takes each repair out (rows TR4, TF8, TF6 red)
and my first pass's `logs/c2.out` (the stale note) and `logs/c3_1920_final.out` (each
line twice).

## Repaired

**H1 (made by my first pass): the run's door stops for the Tran bounds only.** The
maximum step's bound has a key and a token of its own (`notbelow`, the same sentence as
`min`); `ase::analysis_door_offences` keeps `notabove`, `notbelow`, `notbefore` and nothing
else, and `ase::preflight_kept` asks it. The older `min` key is exactly what it was: asked
by the forms, not kept at the door. Every declared bound of every analysis type at
`ase::run_deck`, Before (the Tcl of `69c1848f5`) against After, with the copy
`ngspice_v54` on PATH (`v2/pb2.tcl`, `v2/logs/pb2_old_t.out`, `v2/logs/pb2_new_t.out`):

```
good
   Before: raised=0; bytes CHANGED card {tran 10n 5u}; raw bench_ase.raw(27171b,new); exit 0
   After:  raised=0; bytes CHANGED card {tran 10n 5u}; raw bench_ase.raw(27171b,new); exit 0
tran.stop.above0:-5u
   Before: raised=0; bytes CHANGED card {tran 10n -5u}; raw ; exit 1 | Error: TSTOP is invalid, must be greater than zero.
   After:  raised=1; bytes SAME card {tran 10n 5u}; raw bench_ase.raw(27171b,old); no finish line
tran.stop.above0:0
   Before: raised=0; bytes CHANGED card {tran 10n 0}; raw ; exit 1 | Error: TSTOP is invalid, must be greater than zero.
   After:  raised=1; bytes SAME card {tran 10n 5u}; raw bench_ase.raw(27171b,old); no finish line
tran.step.above0:0
   Before: raised=0; bytes CHANGED card {tran 0 5u}; raw ; exit 1 | Error: TSTEP is invalid, must be greater than zero.
   After:  raised=1; bytes SAME card {tran 10n 5u}; raw bench_ase.raw(27171b,old); no finish line
tran.step.above0:-10n
   Before: raised=0; bytes CHANGED card {tran -10n 5u}; raw ; exit 1 | Error: TSTEP is invalid, must be greater than zero.
   After:  raised=1; bytes SAME card {tran 10n 5u}; raw bench_ase.raw(27171b,old); no finish line
tran.tmax.notbelow0:-1n
   Before: raised=0; bytes CHANGED card {tran 10n 5u 0 -1n}; raw ; exit 1 | doAnalyses: TRAN: Timestep too small; time = -1e-10, ti
   After:  raised=1; bytes SAME card {tran 10n 5u}; raw bench_ase.raw(27171b,old); no finish line
tran.tstart.before.stop:equal
   Before: raised=0; bytes CHANGED card {tran 10n 5u 5u}; raw ; exit 1 | Error: TSTART is invalid, must be less than TSTOP.
   After:  raised=1; bytes SAME card {tran 10n 5u}; raw bench_ase.raw(27171b,old); no finish line
tran.tstart.before.stop:after
   Before: raised=0; bytes CHANGED card {tran 10n 5u 20u}; raw ; exit 1 | Error: TSTART is invalid, must be less than TSTOP.
   After:  raised=1; bytes SAME card {tran 10n 5u}; raw bench_ase.raw(27171b,old); no finish line
noise.points.min1:0
   Before: raised=0; bytes CHANGED card {noise v(b) v1 dec 0 1k 10k}; raw ; exit 1 | doAnalyses: parameter value out of range or the wrong t
   After:  raised=0; bytes CHANGED card {noise v(b) v1 dec 0 1k 10k}; raw ; exit 1 | doAnalyses: parameter value out of range or the wrong t
noise.ptssum.min1:0
   Before: raised=0; bytes CHANGED card {noise v(b) v1 dec 10 1k 10k 0}; raw bench_ase.raw(830b,new); exit 0
   After:  raised=0; bytes CHANGED card {noise v(b) v1 dec 10 1k 10k 0}; raw bench_ase.raw(830b,new); exit 0
sens.points.min1:0
   Before: raised=0; bytes CHANGED card {sens v(b) ac dec 0 1k 10k}; raw bench_ase.raw(4904b,rewritten); exit 0
   After:  raised=0; bytes CHANGED card {sens v(b) ac dec 0 1k 10k}; raw bench_ase.raw(4904b,rewritten); exit 0
disto.points.min1:0
   Before: raised=0; bytes CHANGED card {disto dec 0 1k 10k}; raw ; exit 1 | Error: malloc: can't allocate 18446744056529682456 byte
   After:  raised=0; bytes CHANGED card {disto dec 0 1k 10k}; raw ; exit 1 | Error: malloc: can't allocate 18446744056529682456 byte
sp.points.min1:0
   Before: raised=0; bytes CHANGED card {sp dec 0 1k 10k}; raw bench_ase.raw(1219b,new); exit 0
   After:  raised=0; bytes CHANGED card {sp dec 0 1k 10k}; raw bench_ase.raw(1219b,new); exit 0
sp.ports.min2:1
   Before: raised=1; bytes SAME card {sp dec 0 1k 10k}; raw bench_ase.raw(1219b,old); no finish line
   After:  raised=1; bytes SAME card {sp dec 0 1k 10k}; raw bench_ase.raw(1219b,old); no finish line
```

So: the seven Tran rows stopped in the simulator with exit 1 on Before and stop at the
door now (deck and results file untouched); the five `min` rows do on After what they did
on Before, byte for byte in the card: a noise and a disto sweep of 0 points end with exit
1 in the simulator, and a noise report every 0 points, a `sens` sweep and an **`sp` sweep
of 0 points run to a result** (the third is one the reader did not have); `sp` with one
port raised before the deck on both (an older check). In the user's form, the `sens` row
on the bandgap bench: the deck is written with `sens v(vbg) ac dec 0 1k 10k` and the run
ends `Status: Error` in the simulator, the same on Before and After
(`v2/logs/gm_old_1920.out`, `gm_new_1920.out`, line H1).

**The exact line `ase::run_deck` ends up with** (one line, in place of its bare call of
the gate; the three comment lines above it are mine too):

    ase::preflight_kept $state [ase::preflight_gate $state $netlist_text $netlistfile]

and `ase::optexport_compose`: `ase::preflight_kept $sstate [ase::preflight_gate $sstate
$netlist_text]`. Rows RN2 (`test_ase_predeck_1439`) and LN10 (`test_ase_variant_1470`)
read the first; both green on both arms after the last edit.

**M1: the reason is in view in the session window, at every run door.** What I chose: the
sentence stands over the status bar by the means the window has
(`ase::ui::status_why`, the one `ase::ui::door_refused` uses), put there by a new
`ase::ui::kept_refusal`, which `ase::ui::run_raised` asks first. The Simulation Log, the
plots and the Measures table are LEFT as the last run left them, and the sentence says
whose they are: "Not run: the tran analysis needs 'Stop time (s)' to be above 0, and '-5u'
is not. Nothing was written or started, so the log, the plots and the values shown are
still those of the last run. Correct it in Analyses > Choose…". Why not what Before did
(deck rewritten, the results file removed, the Simulation Log raised with the simulator's
error): nothing ran, the deck and the results on disk are still the last run's and still
agree with what is on screen, and removing a good run's results because a later press was
refused is a loss the user did not ask for; what was wrong was only that nothing said
whose values they were. The alternative is Open 9 of the issue file.
Driven in the user's form at 1920x1080 and 1366x768 (`v2/gm.tcl`, `v2/logs/gm_new_1920.out`,
`gm_new_1366.out`; picture `v2/logs/gm_new_1366_M1_netlist_and_run.png`), a state that
holds `stop -5u`:

| door | After, both sizes | Before (`gm_old_1920.out`) |
|---|---|---|
| Simulation > Netlist and Run | red `Status: Error`; the sentence over the status bar, whole inside the window (label 1047x46, two lines, at y 527..573 of a window 55..601 at 1920; 507..553 of 35..581 at 1366), found at its own centre; deck and raw untouched; the gate's line once in the Command window | `Status: Error`, nothing over the status bar, deck rewritten with `tran 10n -5u`, raw removed |
| the `N&>` button | the same | the same as above |
| Simulation > Run | the same | the same |
| the `>` button | the same | the same |
| the run key (`ase::ui::run_for_current`, Ctrl+Alt+Shift+R in the design window) | the same | the same |
| Simulation > Netlist > Recreate | no check: a netlist, `Status: Ready`, no deck | the same |

The cure followed (Analyses > Choose…, stop `2u`, OK, Netlist and Run): `Status: Ready`,
the sentence gone. **The road by forms alone is closed in the form**: a row that is
switched off is asked the Tran bounds too (`ase::ui::chana_ok`), so Enable off with `-5u`
and OK leaves the form up with `This tran analysis needs 'Stop time (s)' to be above 0, and
'-5u' is not.` (OK's lower edge at 1023 of 1080) and stores nothing. I chose the form over
the Enable box because a check in the box would have to ask either every offence (and then
a row that runs today, `10s`, could not be switched on: not this item's to change) or the
Tran bounds alone, and the form is where the value is typed and can be corrected. **A
state file that holds the row still loads** (row TR7; in the user's form a file with `{type
tran enabled 0 stop -5u step 10n}`: loaded, the pane's Enable box switches it on as
before, Netlist and Run: the sentence in view). L5 is cured by the same line: the gate's
lines are in the Command window once (the window no longer repeats what was raised).

**M2: a campaign is refused once, before anything is written**, in `ase::campaign_refusals`
beside "no analysis is enabled" (token `noanalysis`, so the axis editor, which leaves that
token out of its note, is not touched): `the tran analysis needs 'Stop time (s)' to be above
0, and '-5u' is not, so no point would run`, cure `correct it in Analyses > Choose…`.
`ase::campaign_run` answers `status refused`, `ran 0`, the run directory stays empty, no
"did not start" line (row TR7; `v2/logs/pg_new_fix.out` H). **Neither `ase::campaign_run`
nor `ase::ui::camp_run` was edited.** In the user's form the Campaign form's note shows
the line and Run Campaign is greyed; on that bench (it names no run directory) the older
refusal "this bench names no run directory" stands first, so `ase::ui::camp_run` shows
that one over the status bar; mine is second in the note. **Export for Optimizer in a
window** (Tools > Export for Optimizer…, the folder chooser answered by the script):
After: no folder made, red status, the sentence over the status bar (one line in
`ase::ui::optexport`); Before: the folder with `tb_bandgap_ase.spice` and five more files.

**L1**: the start and the stop are compared as decimals of fifteen figures
(`ase::si_cmp`): `0.3u`/`300n`, `1e-6`/`1u`, `1000n`/`1u` are equal in either order (row
TR4). **L3**: the bind on the Samples field (row TF8). **L5**: above. **L4**: the papers
(the issue file's sections rewritten; the quiz's sentence; the supply's sentences name
the `.state` file's line, "which no form edits", and Variables > Edit…; the untrue
sentences of this receipt's first pass corrected in place). **L2**: the comment of
`ase::mc_count` says there is no ceiling; none added; Open 12. **L6**, **M3**: Open 13 and
Open 11 of the issue file, as seen by the reader.

## Driven, that the reader had not

- **Two ASE-L windows** (`gm.tcl` W2: a second session, `tb_charge_pump`): window 1 after
  its refused press `Status: Error` with the sentence; window 2 `Status: Ready`, nothing
  over its status bar, before and after.
- **A press while a run is under way** (B1): the status stays `Status: Running`, nothing
  over the status bar, the Command window says the older `ase: a simulation is already
  running for tb_bandgap_ase.raw; stop it first (Simulation > Stop)`; the first run ends
  `Status: Ready` with its own deck (`tran 10n 200u`). The state held `-5u` at that
  press: the busy check answers first, as before.
- **The new suite on Before with a display**: `suite.sh old disp` (the Tcl of
  `69c1848f5` as share directory): 12 ok, 31 FAIL. Red: MD1 to MD5, CS1 to CS5, TR1, TR2,
  TR3, TR4 (both rows), TR5, seven rows of TR7 (the gate's answer for `-5u`, the door, what
  the door keeps, what it hands back, the sentence for the window, the campaign, the
  export), TF1 to TF6, TF7 (the Run door), TF8. Green there on purpose: MD6, MD7, CS6,
  TR6, TR8, both TR9, four rows of TR7 that say what did not change (the `10u` state, the
  forms' answer for the older bounds, a state file that loads, the campaign's checks for
  `10u`) and TF7's last row. Without a display: 11 ok, 23 FAIL, 1 skip.
- **One mutation of each new check** (`mut.py`, `mut.sh`, the suite with `mutsrc/` as the
  share directory; `logs/mut2.sum`): the door keeps `belowmin` again: TR7 (two rows); the
  doubles compared as they are: TR4; the campaign's check out: TR7 (the campaign row);
  the maximum step declared `min 0`: TR7 (what the door keeps); the door out: TR7 (three
  rows); `kept_refusal` not asked in `run_raised`: TF6, TF7; Enable off not asked: TF5;
  the Samples bind out: TF8. No mutation left the suite green.

## Procs, last state

`src/ase.tcl`, changed: `ase::mc_draw`, `ase::cosim_supply`, `ase::analysis_emit_check`,
`ase::analysis_emit_msg`, `ase::campaign_refusals` (one `foreach` after the `noanalysis`
check), `ase::run_deck` (the one line above), `ase::optexport_compose` (one line),
`ase::backend::ngspice::render_deck` (one line), `ase::backend::ngspice::analysis_types`
(the tran fields). New: `ase::mc_count`, `ase::cosim_supply_note`,
`ase::cosim_supply_say`, `ase::si_cmp`, `ase::analysis_door_offences`,
`ase::door_refusal_clauses`, `ase::preflight_kept`, `ase::preflight_kept_why` (and the
namespace variable `ase::kept_raised`).

`src/ase_window.tcl` (second pass only; 35 lines added with the comments, 2 changed):
- new `ase::ui::kept_refusal` (placed above `ase::ui::run_raised`);
- `ase::ui::run_raised`: one line, after the busy test: `if {[ase::ui::kept_refusal $key
  $err]} { return 1 }`;
- `ase::ui::optexport`: one line, first in the failure branch: `if {[ase::ui::kept_refusal
  $key $r]} { return }` (item F changes that branch: keep this line first in it);
- `ase::ui::chana_ok`: `if {$en} {` became three `set` lines (`_dpr`, `_doff`) and `if {$en
  || [llength $_doff]} {`; one line `if {!$en} { set bad $_doff }` after the gate's call;
  the log's verb `[expr {$en ? {enabled} : {this}}]`;
- `ase::ui::camp_axis_editor`: one line, `bind $w.src.d.n <KeyRelease> [list
  ase::ui::camp_axis_sync $key]`.

## Rows and runs of the second pass

The suite: 34 checks without a display (one `skip:` line, the TF rows), 43 with one.
New in this pass: TR4 (decimal comparison); TR7: what the door keeps, what it hands back
(the H1 rows: `10s`, noise points 0, sens points 0, noise report every 0), the forms'
answer for the older bounds, the sentence for the window, a state file that loads, the
campaign refused once and silent for `10u`; TF5 (Enable off), TF6 (Netlist and Run), TF7
(Run; the sentence gone at the next status), TF8 (the Samples field); CS4 and CS5 hold the
supply's new sentences.

Everything through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private`, one
process at a time, after the last edit of `src/` (01:21):

- `fam.sh nogui p2n` and `fam.sh disp p2d` (`logs/fam_p2n.sum`, `logs/fam_p2d.sum`), each
  suite alone, all `PASS ... RESULT: ALL PASS`; checks without / with a display:
  ase_number_readers_1941 34 / 43, ase_number_reader_decimal_1931 24 / 24,
  ase_predeck_1439 78 / 78 (RN2), ase_variant_1470 80 / 80 (LN10), startup_quiz 344 / 429,
  issue_stamp 102 / 102, ase_core 695 / 695, ase_preflight 381 / 381, ase_optexport 70 /
  70, ase_cosim 342 / 342, ase_campaign_1462 177 / 177, ase_campaign_gui_1464 78 / 164,
  ase_campaign_relative_include_1929 34 / 38, ase_campaign_tick_needs_axis_1928 3 / 10,
  ase_run_campaign_checks_1932 5 / 25, ase_saved_results_1705 79 / 92, home_isolation 123
  / 123, ase_dialogs 38 / 408, ase_window 72 / 392 (W7 green), ase_form_buttons_in_view_1925
  0 / 28, ase_real_sim_1920 89 / 93. That is the reader's nineteen and two more.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- The user's form, last code: `gstart.sh new gm.tcl` at 1920x1080 and at 1366x768, and the
  same scenario with the Tcl of `69c1848f5` at 1920x1080 for the Before column.
- The reader's `pg.tcl` and `pg2.tcl` on the last code (`v2/logs/pg_new_fix.out`,
  `pg2_new_fix.out`): the `sens` and the noise-report rows run as on Before; the campaign
  with `-5u` answers `status refused ... ran 0 of 0` with no file written; with `abc` it
  walks its points as on Before.
- Not run in this pass: the wider lists of the first pass (the 44 and the 45 suites), the
  full regression. The machine's load was 10 to 12.

## Files, last state (`git status --short`)

```
 M doc/claude/specs/ase_l.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1941-the-numbers-of-a-distribution-and-the-cosimulation-supply-are-decimal-and-the-tran-form-refuses-a-negative-stop-time.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md   (untracked in the copy when I got it)
?? doc/claude/left_1915_batch/receipts/R5-N-fix.md
?? tests/headless/test_ase_number_readers_1941.tcl
```

No file with `~` in its name; the bench's `.state` file is byte for byte what it was
(`cmp` after the last scenario). The issue file's stamp says `open=13`.

## Left, and decisions (the issue file's Open list has all thirteen)

- Not repaired, by instruction: M3 (Open 11), L6 (Open 13), a ceiling for the samples
  (Open 12).
- Mine to flag: the kept refusal's sentence over the status bar is two lines at these
  widths; the campaign's refusal on a bench with NO run directory shows the older
  refusal first (both are in the form's note); the Enable box of the Analyses pane still
  asks nothing (Open 10); a refusal by the campaign's check carries the token
  `noanalysis` with another sentence (chosen so that the axis editor needs no edit).
- Not driven: the supply's sentence in a window (no co-simulation bench in the user's
  form); a campaign refused by my check alone in a window (needs a bench with a run
  directory; row TR7 holds it at the runner).

---

# FIRST PASS, as handed back at 00:35 (superseded where the section above differs)

The brief names `R4-D-fix.md` and `verify_D.md` as the reading; those are the relative
include (issue 1929). The number reader is in `W3-fix.md` and
`/home/analog/gbs15/driver/verify_W.md` (finding 6 is the negative stop time); I read those.

## What the user saw, and why

1. **A distribution** (`ase::mc_draw`): each parameter was asked `string is double -strict`
   and handed to `expr` as typed, the count `string is integer -strict`. Tcl reads a whole
   number with a zero in front as octal. Measured on the code before (`p1.tcl`,
   `logs/p1_old.out`): mean `010` draws `6.6258 8.59425 5.62177` (a mean of 10 gives
   `8.6258 10.5942 7.62177`), `08` raises `distribution 'normal' needs a number for
   'mean'`, a count of `010` gives eight samples, and `0x10`, `0o17`, `0b11`, `inf` and
   `1e400` are taken (`inf inf inf`); `nan` raised a Tcl error of `expr`.
2. **The supply** (`ase::cosim_supply`): the same test on the state's `cosim vsupply` and
   on a design variable named VDD. `08`: passed over, 1.8 answers. `0x10`, `inf`, `nan`,
   `1e400`: taken, and `ase::cosim_default_bridges` writes them into the model cards
   (`in_low = '0.9 * 0x10 / 2'`).
3. **The Tran form**: `ase::analysis_emit_check` has a lower bound only for a field that
   declares `min`, and no time field of the tran entry (`ase::backend::ngspice::analysis_types`)
   declared one. `-007.50u` passed, was stored and written.

What the simulator does with each card of the Tran form (`ng/mk.sh`, `logs/ng_tran.sum`;
the copy `/home/analog/opx_spike/bin/ngspice_v54`, which reports ngspice-46+, and
`/usr/bin/ngspice` 45.2; both agree on every line):

| card | the simulator | built |
|---|---|---|
| `tran 10n -7.5u`, `tran 10n 0` | `Error: TSTOP is invalid, must be greater than zero.`, rc 1, no time axis | refused |
| `tran 0 10u`, `tran -10n 10u` | `Error: TSTEP is invalid, must be greater than zero.`, rc 1 | refused |
| `tran 10n 10u 0 -1n` | `doAnalyses: TRAN: Timestep too small; time = -1e-10, timestep = -2e-09`, rc 1 | refused |
| `tran 10n 10u 20u`, `tran 10n 10u 10u` | `Error: TSTART is invalid, must be less than TSTOP.`, rc 1 | refused |
| `tran 10n 10u 0 0` (maximum step 0) | runs, the same points as with none | taken (user's decision 3) |
| `tran 10n 10u -1u` (negative start) | runs, the first point is 0 | taken (decision 4) |
| `tran 20u 10u`, `tran 10n 10u 0 20u` | run | taken (decision 5) |

The card's "the status did not come back to `Status: Ready` within 150 seconds": the run of
such a deck ends in `Status: Error` (seen in the user's form, `logs/c1.out` line C7: the
fourth round's `runwait` waits for `Ready` and so waits out its bound). Nothing hangs.

## What changed

`src/ase.tcl`, by proc:

- `ase::mc_draw`: each parameter is trimmed, asked `ase::si_plain_ok` and handed on as
  `ase::si_decimal` gives it; the count goes through the new `ase::mc_count`. The two
  sentences are the ones it had.
- `ase::mc_count` (new): a whole number of one or more, decimal whatever zeros lead it; a
  `+` in front and blanks around it are taken, as before.
- `ase::cosim_supply`: both sources trimmed and asked `ase::si_plain_ok`; the text is
  handed on as typed.
- `ase::cosim_supply_note` (new, pure) and `ase::cosim_supply_say` (new): the sentence for a
  source that is given and passed over, said once per sentence in a session (the memo
  `cosim_said`, which `ase::sim_caps_clear` empties).
- `ase::backend::ngspice::render_deck`: one line, `catch {ase::cosim_supply_say $state}`,
  where the default bridges are written.
- `ase::analysis_emit_check`: after the reader took the value, the bounds a field may
  declare: `above <n>` (token `notabove`), `notbelow <n>` (`notbelow`; second pass), the
  older `min <n>` (`belowmin`, as it was), `before <other field>` (`notbefore`; asked
  only when the other field holds a number the reader takes; compared as decimals).
- `ase::analysis_emit_msg`: the two new clauses.
- `ase::backend::ngspice::analysis_types`: the tran entry's fields declare `step ... above
  0`, `stop ... above 0`, `tstart ... before stop`, `tmax ... notbelow 0` (it was `min 0`
  in the first pass).
- `ase::preflight_kept` (new; arguments `state` and the gate's answer): when the gate
  answered `emit_incomplete`, raises with the sentences of the offences that are Tran
  bounds (`notabove`, `notbelow`, `notbefore`: `ase::analysis_door_offences`); with none
  of those it hands the answer back.
- `ase::run_deck` and `ase::optexport_compose`: one line each, `ase::preflight_kept $state
  [ase::preflight_gate ...]`. The call of the gate stays in their bodies (two suites read
  where it stands in `ase::run_deck`: see "Two fences I tripped").

`src/startup_quiz_bank.tcl`: `ase-tran-stop-above-zero` (topic `ASE-L analyses`) and
`ase-mc-number-leading-zero` (topic `ASE-L forms`), both myths. `doc/claude/specs/ase_l.md`:
three paragraphs after the campaign Seed's. `tests/run_regression.tcl`: the suite in both
lists, right after the 1931 suite, with a note. The issue file. No C file, nothing in
`src/ase_window.tcl`.

## The run's door: beyond the cards, why I built it, and how far

The user's answer says "before a deck is written". In the form that holds: OK refuses and
nothing is stored. But a state can hold such a value without the form (a file written by
hand, or saved before this issue), and for that road the run's gate
(`ase::preflight_gate`) says `ase: ... Nothing was generated: no deck, no raw, no log.` and
ANSWERS `emit_incomplete`, and `ase::run_deck` ignored the answer. Measured on the code
before with an offence the gate has had since issue 1415 (`p3.tcl`, `logs/p3_old.out`, a
tran row `stop abc`): the sentence is said, then the run directory holds `bench_ase.spice`
with `tran 10n abc`, a log and a run state, and the simulator's `TSTOP is invalid` follows.
With my bounds alone the same happened for `-5u` (`logs/p3_mid.out`, and in the user's
form `logs/c2.out` B1: `Status: Error`, the deck rewritten with `tran 10n -5u`). So the new
refusal would have said a sentence that is not true. `ase::preflight_kept` makes both doors
stop for it: in the user's form `logs/c3_1920_final.out` B1 (the last code, 1920x1080):
`Status: Error` in one second, the deck on disk with its old time and `tran 10n 200u`, the
two sentences in xschem's log window (the CIW); `logs/c4.out` C7 (1366x768): `Status:
Error` in one second (that scenario's reader of the deck looked in the wrong folder and
says nothing about it). The picture
`logs/c2_1920_run_refused.png` is the state before the door: the Simulation Log shows
`Error: TSTOP is invalid, must be greater than zero.` for `.tran 10n -5u`.

**How far.** My first shape stopped the run for EVERY offence of the gate's answer
(`logs/p3_all_offences_shape.out` is that shape: `abc` and `-5u` both stop, the run
directory holds the netlist alone; `logs/p3_final.out` is the last code: `-5u` stops,
`abc` goes on as it did). It went red on the display arm in row W7 of `test_ase_window`, which sets
`{type tran enabled 1 step 1n stop 10s}` and starts the run: `10s` is `bad unknownsuffix`
to the forms' reader (`p4.tcl`, `logs/p4_old.out`) and a time to the simulator, so that
bench runs today under the gate's sentence. Stopping it is a change a designer would
notice and no card asks for, so the first pass stopped only for the declared bounds
(`notabove`, `belowmin`, `notbefore`), on my premise that the adapter declares a bound only
where the simulator itself stops. **That premise was untrue for `belowmin`** (the second
reader's H1: the simulator runs a `sens` sweep of 0 points and a noise report every 0
points to a result; my own table adds an `sp` sweep of 0 points). The last state keeps
only the Tran bounds; see the second pass at the top.

## Rows, and how each was seen red

`tests/headless/test_ase_number_readers_1941.tcl`: 28 checks without a display, 32 with
one. Red: the suite with the Tcl of `69c1848f5` as share directory (`suite.sh old nogui`,
`suite.sh old disp`; `logs/test_ase_number_readers_1941_old_*.log`).

- Red there: MD1, MD2, MD3, MD4, MD5 (the draw and the count); CS1, CS2, CS3, CS4, CS5 (the
  supply; CS4 and CS5 for lack of the procs and of the sentence); TR1 to TR5 (the gate);
  TR7's legs for the gate's answer for `-5u`, the door for `-5u` (`{0 0 {bench.spice
  num1941_ase.log num1941_ase.runstate num1941_ase.spice}}`: the deck written and the
  simulator started), the two legs of `ase::preflight_kept` (no such proc there) and the
  export; TF1 to TF4 (the form took `-007.50u` and closed).
- Green there, on purpose: MD6 and MD7 (the samples of the build before for every spec
  with no zero in front: the "a saved campaign draws what it drew" statement, as a row);
  CS6 (the simulator); TR6 (what is taken stays taken); TR7's leg for `10u`; TR8 (the
  committed states); TR9 (the simulator's verdict on every card).

No line was taken out one at a time in a throwaway copy; the reds are the old code's.

## In the user's form

`start.sh` is the fourth round's (`./sky130A/run.sh ...tb_bandgap.sch` from the copy's
root, a copy of `~/.xschem` and `~/.spiceinit` in a throwaway HOME, a private Xvfb with
openbox, Tools > Launch ASE-L, Session > Load State `ngspice_state1`, keys generated).

- `c1.tcl` (1920x1080, `logs/c1.out`, pictures `logs/c1_1920_*.png`) and `c4.tcl`
  (1366x768, `logs/c4.out`): stop `-007.50u`, `0`; step `0`, `-10n`; with Advanced open,
  maximum step `-1n`, start `300u`. Each: the form stays up, the sentence is in the status
  line (label mapped, right edge at 1911 of 1920, and at 781 of 1366 at most), OK's lower
  edge at 1069 of 1080 and 757 of 768, the keyboard in the offending field, the state's
  row unchanged, no Tcl error. The form is 699 to 788 px wide with these sentences (it is
  537 px as opened, and 707 px with its older sentence for `2V`, as issue 1931 measured).
- **The cure each sentence names, followed**: `-5u` refused, then `5u`, OK: the form
  closes, the state holds `stop 5u`, Netlist and Run ends `Status: Ready` with the last
  time point `5e-06`. Start `300u` refused, then the field emptied: taken. A negative
  start (`-1u`) is taken, as before.
- `c2.tcl` (`logs/c2.out`): Simulation > Campaign…, Add…, Temperature, "draw", `normal`.
  Mean `010`, sigma `1`, samples `010`: the samples it would run are the ten of a mean of
  10; OK: the Campaign form's table shows `normal(mean=010, sigma=1) x010` and 10 points.
  Mean `0x10` or `inf`: the note says `axis 'temp' cannot be sampled: distribution 'normal'
  needs a number for 'mean'` (447 px in a form of 552, wrapping at 460), OK leaves the form
  up, and the CIW says it too. Campaign cancelled; the state's sweep stayed
  empty.
- `c5.tcl` (`logs/c5.out`, last code): what the ASE-L window itself shows for a state
  that holds `stop -5u`, before and after Netlist and Run (under "New defects").
- The supply's sentence was not driven in a window (no co-simulation bench in the user's
  form): row CS5 renders the deck of a netlist with one `d_cosim` model twice and reads
  the session's notices.
- The bench's `.state` file was compared with a copy taken before (`cmp`: the same after
  every scenario); no autosave file in the copy.

## What changed that nobody asked for (against `oldsrc/`: `logs/p1.diff`)

Each is under "Decisions that are the user's" where a designer would notice.

- A distribution no longer takes `0x10`, `0o17`, `0b11` (they drew around 16, 15 and 3),
  `inf` and `1e400` (`inf inf inf`); `nan` is now the sentence, where it was a Tcl error.
  A count of `0x10` or `0o17` (sixteen and fifteen samples) is no count.
- The supply no longer hands `0x10`, `inf`, `nan`, `1e400` to the model cards; blanks
  around it are trimmed (the card held them). Two new sentences in the log, one of them
  for a design variable VDD that holds a text which is no plain number, where there was
  silence.
- The gate's new offences reach every reader of it: the form's OK (first offence only,
  as ever), the run's gate, and `ase::ui::arg_summary` (it answers the first offence's
  clause for an enabled row; read in the code). In the session window's Analyses pane a
  state that holds `stop -5u` shows `tran 10n -5u` in the Arguments column, before and
  after Netlist and Run (seen: `logs/c5.out`).
- The run's door stops for a Tran bound of an enabled row, and for nothing else (the
  first pass also stopped the older `min` bounds, saying they "went to the simulator and
  failed there": untrue for three of them, and taken back; the table is in the second
  pass). A campaign on such a bench is refused once by the campaign's own checks (second
  pass; the first pass let it walk every point).
- Nothing about a number with no zero in front: rows MD6, MD7; `logs/p1.diff` has no other
  line in the draw's section. No tracked `.state` changes its gate answer (`p1.tcl` section
  D: the two outputs are the same there; row TR8).

## Neighbouring states tried

Advanced closed and open; a row with four offences at once (each said, the form shows the
first); the stop time no number while the start time is given (the form's older sentence,
the start not judged); zeros in front in a time (`tstart 010u` against `stop 10u`:
refused, equal); suffixes; a dc sweep going down (`stop -1.8 step -0.01`: no offence);
Enabled off (not checked, as every field); two draw axes in one saved state; the deck
rendered twice (the supply's sentence once); 1920x1080 and 1366x768; a state loaded from
the tree's files (all of them: TR8). Not tried: two ASE-L windows, a run under way, a
campaign run on a bench with a refused row.

## An older file

- Every tracked `.state` (the committed corpus): the gate's answer per analysis row is the
  same before and after (`p1.tcl` D), and no enabled row has any offence, so the run's door
  stops none (row TR8).
- A state with two draw axes saved to a file and read back gives the points of the build
  before (row MD7; the points were taken from the old code, `logs/p2_old.out`).
- `doc/claude/specs/ase_l.md`: its one tran shape is `step 1n stop 1u`.

## Two fences I tripped, and how each was cured

1. My first shape replaced the gate's call in `ase::run_deck` by a helper that called the
   gate. Two suites read that body: row RN2 of `test_ase_predeck_1439` (the string
   `ase::preflight_gate` before the pre-deck delivery) and row LN10 of
   `test_ase_variant_1470` (`ase::preflight_gate $state $netlist_text`). Both went red in
   my family run. The helper now takes the gate's answer, so the call stays where it was;
   both suites green after, on both arms. **Whoever joins `ase::run_deck` must keep the
   line `ase::preflight_kept $state [ase::preflight_gate $state $netlist_text
   $netlistfile]`.**
2. Row W7 of `test_ase_window` (display arm only): above. No suite was edited for it; the
   door was narrowed.

## Decisions that are the user's

1. **A run the gate refuses for a text the forms cannot read still goes on** (`stop 10s`,
   `2V`, `abc`): the log says "Nothing was generated: no deck, no raw, no log", then the
   deck is written and the simulator started. Built: left as it was; the door stops only
   for declared bounds. The alternative: stop those too (one line less in
   `ase::preflight_kept`), which makes the sentence true and refuses a bench that runs
   today with `10s` until it is retyped; row W7 of `test_ase_window` would then need
   `stop 10`.
2. **A suffix in a distribution's number** (`sigma 50m`): refused, as before. The
   alternative: the simulator's suffix table, as a form's field (the draw has no simulator
   in its arguments today).
3. **A maximum time step of 0**: taken; ngspice reads it as none.
4. **A negative start time**: taken; ngspice starts at 0.
5. **A time step or a maximum step above the stop time**: taken; ngspice runs.
6. **The words**: "needs 'Stop time (s)' to be above 0, and '-5u' is not"; "to be at least
   0" (the sentence `min` had); "needs 'Start time (s)' to be before 'Stop time (s)'".
7. **A supply that cannot be read** falls to the next source with a sentence in the log;
   the alternative is to refuse the run. The sentence for a VDD variable is new.
8. **Spellings a distribution took and no longer takes** (the list above).
9. **Where the reason shows at the run's door**: the CIW, with `Status: Error` in the ASE-L
   window (under "New defects"). The alternative: the sentence in the ASE-L window too.

## New defects met beside the item (not cured)

- **The run's gate says a run was refused and the run goes on** (older, since issue 1415):
  `ase::preflight_gate` answers `emit_incomplete` and `ase::run_deck` and
  `ase::optexport_compose` ignored the answer. To see it: `p3.tcl` with the Tcl of
  `69c1848f5` (`./pf.sh old p3.tcl`, `logs/p3_old.out`), a tran row `stop abc`: the two
  sentences, then `bench_ase.spice` with `tran 10n abc`, a log, and the simulator's error.
  Cured for the declared bounds only (above); decision 1.

- **The Samples field of the Campaign Axis form does not refresh the note.**
  `ase::ui::camp_axis_editor` binds `<KeyRelease>` on the parameter entries and not on
  `$w.src.d.n`. Seen in `logs/c2.out`: mean `08`, sigma `01`, then samples `08` typed: the
  note still says `Points: 10`; samples `0x10`: the note says `Points: 3` until OK is
  pressed (then the refusal shows and the form stays up). Older. The Campaign form is
  another builder's this round, so I left it; the cure is one `bind`.
- **At the run's door the sentence is not in the ASE-L window.** A state that holds
  `stop -5u`, Netlist and Run: the ASE-L window shows a red `Status: Error` and the row
  `tran 10n -5u`; the two sentences are in the CIW, which was the lowest window of my
  session (`logs/c5.out`: stacking `.ciw .libmgr .ase4.logwin .x1 . .ase4`; picture
  `logs/c5_1920_ase_in_front.png`). It is how every refusal of the run's gate is said
  (older), but for THIS state it is a step back in one respect: before the door, the
  Simulation Log window came up with the simulator's own `Error: TSTOP is invalid, must be
  greater than zero.` (picture `logs/c2_1920_run_refused.png`). The form's refusal at OK
  is in view (above); this is only the road of a state that already holds the value.
  Not cured: a place in the ASE-L window for the gate's sentence is a change of
  `src/ase_window.tcl`, where other builders work this round.
- **A refused run says its sentences twice** in the CIW: the gate says them,
  and `ase::ui::run_raised` says what was raised. Read in the code: the gate's other
  refusals take the same two steps.
- COMMON.md names `test_ase_ckpt_settle_1776`; the copy has no suite of that name and no
  test file that holds `1776`.

## What is left

- The frequency fields of the ac, noise and sp forms and the dc step were not asked the
  same question (a start frequency of 0 on a decade sweep, a stop below the start).
- The supply's sentence in a window, on a co-simulation bench.
- A campaign run on a bench whose analysis the gate refuses (read, not driven).
- No mutation run (one guard out at a time).

## What I ran

Everything through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private`, one
process at a time. The machine's load went from 7 to 29 and back to 10 during the hour
(other sessions); no suite timed out (`SUITE_TIMEOUT=900` on the family runs).

- The new suite through `run_suites.sh`, last code: `--nogui` `PASS ... RESULT: ALL PASS
  (28 checks)`, one `skip:` line (TF); with a display `PASS ... RESULT: ALL PASS (32
  checks)`, no skip. On 1366x768 (`suite.sh new disp ... 1366x768x24`, an earlier state of
  the suite): 28 ok, 0 FAIL.
- Red, the same suite with the Tcl of `69c1848f5`: `--nogui` 8 ok, 20 FAIL, 1 skip; with a
  display 8 ok, 24 FAIL (`logs/red_final.sum`).
- **The family without a display, each suite alone, after the last edit of `src/ase.tcl`**
  (`fam.sh nogui n3`, `logs/fam_n3.sum`), all `PASS ... RESULT: ALL PASS`; checks:
  ase_number_readers_1941 28, ase_number_reader_decimal_1931 24, startup_quiz 344,
  issue_stamp 102, home_isolation 123, ase_saved_results_1705 79, ase_campaign_1462 177,
  ase_cosim 342, ase_core 695, ase_preflight 381, ase_dialogs 38, ase_dc_param_sweep 59,
  ase_real_sim_1920 89, ase_campaign_gui_1464 78, ase_campaign_relative_include_1929 34,
  ase_campaign_tick_needs_axis_1928 3, ase_run_campaign_checks_1932 5,
  ase_form_buttons_in_view_1925 0 (display only), cosim_golden_e2e 46, ase_optexport 70,
  ase_window 72, ase_trnoise_1466 91, ase_effective_1442 102, ase_sp_1452 73,
  ase_meas_1443 117, ase_meas_in_measures_1768 122, ase_outputs_eval 73,
  ase_predeck_1439 78, ase_probe_deck_1724 230, ase_events_1465 88, ase_variant_1470 80,
  ase_simcaps_0948 211, ase_simchoice_1395 31, ase_simdlg_0937 5, ase_simreg_0931 118,
  ase_bar_session_sim_1762 6, ase_optier_0963 111, ase_trnoise_gui_1467 19,
  sim_run_profile 37, sky130_model_bins (no count printed), wave_overlay_latest_1780 167,
  wave_viewer 59, suite_watchdog_1403 40, wave_axes_dialog_1927 77. That is every suite
  that names a proc I changed, the five COMMON names that exist, and the 1927 suite. The
  `skip:` lines are the display rows of suites that have them, as before.
- With a display, last code (`logs/fam_d2.sum`, `logs/fam_d3.sum`): all `PASS ...
  RESULT: ALL PASS`: ase_number_readers_1941 32, ase_window 392 (W7 green),
  ase_optexport 70, ase_predeck_1439 78, ase_variant_1470 80,
  ase_form_buttons_in_view_1925 28, ase_number_reader_decimal_1931 24, ase_dialogs 408,
  ase_campaign_gui_1464 164, startup_quiz 429, ase_cosim 342 (one `skip:` line, its
  own), ase_real_sim_1920 93, ase_dc_param_sweep 73, ase_run_campaign_checks_1932 25,
  issue_stamp 102.
- With a display, the code one step before the last (the door for every offence;
  `logs/fam_d1.sum`), for the record: ase_form_buttons_in_view_1925 28, ase_dialogs 408,
  ase_campaign_gui_1464 164, startup_quiz 429, ase_cosim 342, ase_optexport 70,
  ase_run_campaign_checks_1932 25, ase_campaign_tick_needs_axis_1928 10,
  ase_real_sim_1920 93, ase_dc_param_sweep 73, ase_preflight 381, ase_core 695,
  ase_campaign_1462 177, issue_stamp 102 all pass; **ase_window `2 FAILED (390 passed)`,
  row W7**, which is what narrowed the door.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- The other suites of `tests/headless` that name `ase.tcl`, without a display, last code
  (`fam.sh nogui t1`, `logs/fam_t1.sum`): 41 `PASS`; 2 skipped themselves (they need a
  display: `test_annot_show_menu`, `test_ase_log_seam_0207`); **2 FAIL, both also with the
  Tcl of `69c1848f5` and neither in `tests/run_regression.tcl`**: `test_rdw_seam_1245` row
  G3b (it counts `strcmp(xctx->raw->sim_type, ...` in `src/save.c`: 2 and 3 where it
  expects 1 and 2) and `test_op_param_store_1245` row PK1 ("nothing set answers empty"
  answered `gf180mcuD`: something of my shell's environment, which I did not print).
  Not mine; for the driver's list.
- Not run: the full regression (the driver's); `test_regression_concurrency_1476` (it
  drives the regression's own script).

## Files (`git status --short`)

```
 M doc/claude/specs/ase_l.md
 M src/ase.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1941-the-numbers-of-a-distribution-and-the-cosimulation-supply-are-decimal-and-the-tran-form-refuses-a-negative-stop-time.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md   (it was untracked in the copy when I got it)
?? doc/claude/left_1915_batch/receipts/R5-N-fix.md
?? tests/headless/test_ase_number_readers_1941.tcl
```

No file with `~` in its name in the copy; the bench's `.state` file is byte for byte what
it was (`cmp` against `tb_bandgap.state.before` after the last scenario).

Procs changed, by full name: `ase::mc_draw`, `ase::cosim_supply`,
`ase::analysis_emit_check`, `ase::analysis_emit_msg`, `ase::run_deck` (one line),
`ase::optexport_compose` (one line), `ase::backend::ngspice::render_deck` (one line),
`ase::backend::ngspice::analysis_types` (the tran entry's four time fields). New:
`ase::mc_count`, `ase::cosim_supply_note`, `ase::cosim_supply_say`, `ase::preflight_kept`.
