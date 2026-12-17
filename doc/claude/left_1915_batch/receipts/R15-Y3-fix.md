# R15-Y3 — issue 2334: a temperature that changes during a transient (`Dynamic Parameter` in ASE-L's transient form)

Builder's receipt, fourth batch of the twelfth round, item Y3. Copy: `/home/analog/g15y` (a
linked worktree; items Y1 and Y2 are its last two commits, `9c7e6f271` and `541cd95f1`; nothing
committed by this item). Probes, logs and pictures: `/home/analog/gbs15/R15/Y3/`. Suite:
`tests/headless/test_ase_tran_temp_schedule_2334.tcl`. Issue file:
`doc/claude/issues/2334-ase-l-transient-temperature-schedule-dynamic-parameter.md`.

## Procs changed and added (full names)

**Added, `src/ase.tcl`:** `ase::tsched_fields`, `ase::tsched_on`, `ase::tsched_token`,
`ase::tsched_g`, `ase::tsched_read`, `ase::tsched_says`, `ase::tsched_read_offences`,
`ase::tsched_feature_offences`, `ase::tsched_rows`, `ase::tsched_refusals`,
`ase::tsched_words`, `ase::backend::ngspice::tran_schedule` (and its line in the adapter's
table of hooks, `tran_schedule`).

**Added, `src/ase_window.tcl`:** `ase::ui::chana_sched_field`, `ase::ui::chana_sched_under`,
`ase::ui::chana_sched_row`, `ase::ui::chana_sched_say`, `ase::ui::chana_sched_apply`,
`ase::ui::chana_sched_tip_text`, `ase::ui::chana_sched_tip_motion`,
`ase::ui::chana_sched_tip_attach`, `ase::ui::tsched_summary`.

**Changed, `src/ase.tcl`** (each by a few lines, nothing reordered):

- `ase::backend::ngspice::analysis_types`: three fields behind `accuracy` in the `tran` entry
  (`dynparam`, `param_vec`, `param_step`) and their comment.
- `ase::analysis_emit_check`: two blocks, each a `catch` round one call
  (`ase::tsched_read_offences` in the part that needs no bench, in front of the sweep kind's
  check; `ase::tsched_feature_offences` in the part that has the bench, behind issue 2333's
  block).
- `ase::analysis_door_offences`: the token `schedule` joins the kept tokens.
- `ase::preset_answer_run`: its first test also asks for a bench that has a ticked box of an
  enabled analysis (`ase::tsched_rows`). THIS IS A PROC OF ISSUE 2333, not one of the six the
  brief names as not to be changed; it is the one place every door asks through.
- `ase::backend::ngspice::render_deck`: one line behind `ase::preset_refusals`
  (`ase::tsched_refusals`), and the block that appends `ase::tsched_words` to the analysis
  line.

**Changed, `src/ase_window.tcl`:**

- `ase::ui::chana_field_row`: one call at its end (`ase::ui::chana_sched_field`).
- `ase::ui::chana_show`: `incr r [ase::ui::chana_sched_under …]` behind each of the two calls
  of `ase::ui::chana_field_under`, and `catch {ase::ui::chana_sched_apply …}` behind
  `ase::ui::chana_depends_apply`.
- `ase::ui::chana_mode_changed`: `catch {ase::ui::chana_sched_apply …}` behind
  `ase::ui::chana_depends_apply`.
- `ase::ui::arg_summary`: `[ase::ui::tsched_summary $sim $row]` behind
  `[ase::ui::preset_summary $sim $row]` on the line that answers the Analyses list.

**Not changed:** `ase::sim_features`, `ase::feature_get`, `ase::feature_is`,
`ase::feature_level`, `ase::feature_why_not`, `ase::preset_answer_for`,
`ase::preset_row_offences`, `ase::preset_door_clauses`, `ase::preset_at_door`,
`ase::preset_lines`, `ase::preset_clip`, `ase::ui::chana_features`,
`ase::ui::chana_field_under`, `ase::ui::chana_choice_row`; no C file; nothing of the session
log, the menu wrapper or the Waveforms window.

**Other files:** `tests/headless/test_ase_tran_temp_schedule_2334.tcl` (new),
`tests/run_regression.tcl` (one line in `hcases`, one in `dcases`, in front of
`test_no_untitled_litter`), `tests/headless/test_ase_dialogs.tcl` (row DEP1's list gains the
two fields that depend on the box, with the comment that names the rows that tick it),
`tests/headless/test_ase_core.tcl` (row GR8's pinned list of kinds gains `pairs`, with its
paragraph), `tests/headless/test_ase_trnoise_gui_1467.tcl` (the stand-in adapter of row NS1
gains the hook `tran_schedule`, as it gained `preset_lines` with issue 2333),
`tests/headless/test_ase_accuracy_preset_2333.tcl` (row S1 turned: finding F1),
`src/startup_quiz_bank.tcl` (one question, `ase-tran-temp-schedule`, topic `ASE-L Choose
Analyses`, which held three), `doc/claude/specs/ase_l.md` (one section),
`doc/claude/TEST_LESSONS.md` (three bullets in section 3), the issue file, this receipt.

## What is built

By the letters of card 618.

**(a) The box and its three things.** Under `Accuracy` in the transient form: `Dynamic
Parameter`, a tick box. Ticked: `Parameter name:` `temp` (a label, not an entry),
`Parameter vector:` (one entry), `Update step (s):` (one entry). Built as fields of the
analysis (`kind bool`, `kind pairs`, `kind time`), the two entries with `depends {dynparam
1}`, so the form's own machinery takes them out and brings them back.

**(b) The read-back line** under the entries (`ase::tsched_says`), at every key: the
simulator's own summary, or the first reason of the simulator's table in its words. `OK` does
not close on a schedule that cannot be read: the door is `ase::analysis_emit_check`, which
`ase::ui::chana_ok` asks for every enabled row (and, for the kept tokens, for a row that is
switched off); the sentence is `This tran analysis cannot read the schedule of 'Parameter
vector': <the reason>.` and the keyboard goes into the entry.

**(c) Unticked, nothing is written.** No key (`ase::ui::form_is_absent` as it stands: a bool
at 0 and an empty entry are absent), no word on the line. Ticked and readable:
`tran <as today> param=temp param_vec=[...]` and ` param_step=<h>` only for h above 0, behind
the positional values and `uic`. Typed pairs with the box unticked are KEPT in the state
(card C1).

**(d) Offered only where `ase::feature_is <answer> capability.tran-temp`** (a level of 1 or
more; a stand-in that states `2` is served the same line, row D12). Elsewhere the box is
greyed with the sentence of `ase::feature_why_not` on a line under it.

**(e) A state with a schedule on an executable without the feature** is refused before
anything is written, at every door, with the token of the accuracy's word (`preset`), so the
doors' own wording, the campaign's, the second ask and the moment's cure are issue 2333's code
and not a second copy. **Which I did:** the feature offence rides issue 2333's token; the
unreadable schedule has a token of its own (`schedule`), kept by the door as a bound of the
form is.

**(f) The Analyses list** shows `  + param=temp (3 pairs)` behind the transient's line.

### What stock ngspice 45.2 does with the words (measured first, 16 December 2026)

By hand (`/home/analog/gbs15/R15/Y3/probe/`, decks `ctl.cir`, `ctluic.cir`, `ok_line.cir`;
outputs `*.stock.out`, `*.v54.out`, `*.s55.out`), a 1 mA source into a 1 kOhm resistor with
`tc1=1m`:

| the line | stock 45.2 (`/usr/bin/ngspice`) | the earlier build of the fork (`/home/analog/gbs15/R9/simbin/ngspice`) | the staged build of ver_55 |
|---|---|---|---|
| `tran 10u 2m uic param=temp param_vec=[0 27 1m 27 1.2m 125] param_step=20u` in `.control` | status 0, not one word about the words, the node ends at 1.000 V | the same | the simulator's `Note: schedule of the temperature: …`, the node ends at 1.098 V |
| the same line without `uic` | `Error: unknown parameter on .tran - ignored`, no transient | the same | runs, 1.098 V |
| the `.tran` card with the words | `Undefined parameter [temp]`, status 1 | the same | runs |

So behind `uic` an ngspice without the feature gives a run at one temperature that looks like
a result. The suite measures it again on the stock ngspice on every run and says what it found
in two `note:` lines (N18, N18b), which count as no check.

### The proof that the schedule acts (section P of the suite, the staged build, through ASE-L)

The bench: `i1 0 n 1m`, `r1 n 0 1k tc1=1m`. Four runs and three more; the rows compare each
run with the run without a schedule and with the resistor's own coefficient:

- no schedule: no line about a schedule in the log; the node is 1.0 V throughout;
- `1m 127`: the log has `Note: schedule of the temperature: …` once; the node is the run
  without a schedule at 0.5 ms and a tenth higher at 1.55 ms and at the end (row P3);
- `0 27 1m 27 2m 127` with the update step `100u`: at 1.55 ms the node is a twentieth higher,
  the line's value at the update of 1.5 ms; the same pairs with no step are still 1.0 V there
  (row P4);
- a bench at 77 degrees with `1m 127`: a twentieth higher before the pair, a tenth behind it
  (row P7);
- two transients, the first with `1m 127`: the second, with no schedule, is the run without
  one from its first point (row P8);
- a DC sweep of the temperature to 100 degrees in front of the transient: the transient
  starts at the bench's temperature and ends a tenth higher (row P9);
- a schedule with an odd number of values is refused at the run's door on that build too, in
  the simulator's reason (row P6);
- THE SIMULATOR'S OWN REFUSAL (row P10): a bench with a numerical diode of CIDER runs without
  a schedule; with one (`5n 85`) the run ends as failed (`ase::wait` answers 1), no result
  file is written, and the run's log holds the simulator's `Error: the schedule of the
  temperature is refused: the numerical device d1 (CIDER) cannot follow a change of the
  temperature during a transient analysis`. ASE-L does nothing of its own there. The row says
  `skip:` on a build that does not run the diode without a schedule.

### The table of reasons (sections F and R)

Rows F3 to F14: a typed line, the form's line under the entries and the offence of
`ase::analysis_emit_check`. Row R1 runs the staged build on a `.tran` card with the same
pairs and step and compares the line of its output that begins `param_vec ` or `param_step `
with the form's, word for word, for all twelve. Measured by hand first
(`probe/*.s55.out`): the eight reasons of the brief's list and four orders (an odd count in
front of a negative step; a temperature of the first pair in front of the times of the
second; not finite in front of a time below 0; a step of `-1e999` is `not finite, -inf s`,
not `a negative step`).

### Other temperatures of ASE-L

The places where ASE-L sets a temperature today, and what a schedule does beside each (the
latest build; nothing is refused at any of them):

| what sets it | how it reaches the deck | beside a schedule (measured) |
|---|---|---|
| the session window's temperature field (the state's key `temperature`) | `.temp <T>`, always written (`render_deck`) | row P7: at 77 degrees the node is a twentieth above the 27-degree run before the pair and at the pair's value behind it |
| a campaign's temperature axis | it writes that same key for each point (`ase::campaign_apply`): the same line | as the row above (read in the code; no campaign was run) |
| an option `temp` in Simulation > `Options…` | `.options temp=77` in front of the `.temp 27` | `probe/opt.tcl` through ASE-L (output `probe/opt.txt`): the run with the option alone is the 27-degree run (the node 1.0 throughout: the `.temp` line holds, as before this item); with a step to 127 at 1 ms the node is 1.0 before and 1.1 behind |
| the same option alone in a deck, by hand | `.options temp=77`, no `.temp` (`probe/opt77.cir`) | 1.05 V before the pair, 1.1 V behind it, and a second transient behind it is at 77 again (1.05 V) |
| a `dc` analysis that sweeps the temperature, in front of the transient | an analysis of its own in the same run | row P9: the transient starts at the bench's own temperature |
| a second transient behind one with a schedule | | row P8: it runs at the bench's own temperature from its first point |
| a corner | it chooses a section of the models' file; it carries no temperature (the header above the campaign's shard code says so: "a corner into the `models` row it re-sections") | nothing to measure |

That an option `temp` of the options sheet does not move a run of ASE-L (its `.temp` line
stands behind it) is how the tree was before this item; I changed nothing there.

### The temperature over time as a vector

Measured by hand at 18:47 (`probe/vectors.cir`, output `probe/vectors.s55.out`): on the staged
build a transient with the schedule `[0 27 1m 127]`, `param_step=100u`, prints the
simulator's `Note: schedule of the temperature: 2 pairs, …` and its plot `tran1` holds two
vectors, `n` and `time`. There is NO vector of the temperature: `print temper[0]` answers
`vector temper is not available or has zero length`, `echo $temp` answers `temp: no such
variable`. A source of the circuit whose value is `temper` is another matter: it plots the
schedule today, as the tree's bandgap bench does (`E5 VOL=temper`, the output `TEMPERAT`;
the second reader's look, card L1). Nothing is built; card O2.

## The rows and how each was seen red

The suite was run on share folders (`XSCHEM_SHAREDIR`) that are this copy's `src` but for one
or both Tcl files; the rows of each run are in `/home/analog/gbs15/R15/Y3/<folder>_<arm>.rows`,
and `tclsh redtable.tcl fin2_disp.rows <those files>` prints what the table below holds.

| folder | what is changed in it |
|---|---|
| `before` | both Tcl files of the commit before (`git show HEAD:src/ase.tcl`, `HEAD:src/ase_window.tcl`): the whole change off |
| `mutu` | the window file of the commit before, the core as it stands |
| `mut1` | `ase::tsched_on` answers 1 for every row of a type that has the part (the box counts as ticked) |
| `mut2` | `ase::tsched_rows` counts a row that is switched off; `render_deck` does not call `ase::tsched_refusals`; `ase::tsched_words` compares the level with 1; `render_deck` goes on past the writer's raise; `ase::analysis_emit_check` asks the executable itself |
| `mut3` | `ase::ui::chana_sched_apply` asks the executable again in place of reading the opening's answer |
| `mut4` | the three fields stand in FRONT of the accuracy in the registry; `ase::tsched_read_offences` answers nothing; the adapter's `tran_schedule` spells no words |
| `mut5` | `ase::tsched_read_offences` answers nothing (a schedule that cannot be read is no offence) |
| `mut6` | the adapter's `tran_schedule` spells no words |

| rows | seen red in |
|---|---|
| F1 to F17, F19, F20, S1, D1 to D4, D7 to D9, N1, N1b, N1c, N1d, N2 to N5, N7, N8 | `before`, both arms (the display run there stopped behind N8: finding F7) |
| N9, N11 to N17, Q3, Q4, R1, P2, P3, P4, P6 to P10 | `before`, `--nogui` (P10 there: the older code runs the bench with the numerical diode and a ticked box without the words: status 0, a result file, no sentence) |
| F18, S2, D6 | `before` both arms, and `mut1` |
| O2 | `before` `--nogui`, and `mut1` |
| D5, N6, N10, Q1, Q2, P1, U4, U13 | `mut1` (each is green on `before`: a bench with no ticked box behaves there as here) |
| U5, U6, U6b, U8, U10, U11, U12, U14, U15, U16 | `mutu` |
| U17 | `mutu` and `mut1` |
| U6, U12 | also in my first display run of the suite (a key sent by `event generate` did not reach the entry: the suite's fault) |
| U6b, U19 | in my second display run (`auto_reset` in section N had taken Tk's procs away: the suite's fault, finding F4) |
| D10, D11, D12, Q5 | `mut2` (in all, that run was red in: D10, D11, D12, N5, N7, N8, N9, N12, N15, Q2, Q5) |
| U2 | `mut4` (in all, that run was red in: F3, F4, F5, F6, F7, F8, F9, F10, F11, F12, F13, F14, F19, F20, D1, D2, D3, D4, D6, D7, D10, D11, D12, N1c, N17, P2, P3, P4, P6, P7, P8, P9, U2) |
| U18 | `mut3` (in all, that run was red in: U18) |
| U7 | `mut5` (in all, that run was red in: F3, F4, F5, F6, F7, F8, F9, F10, F11, F12, F13, F14, F19, F20, D10, D11, N1c, P6, U7) |
| U9 | `mut6` (in all, that run was red in: D1, D2, D3, D4, D6, D7, D12, N17, P2, P3, P4, P7, P8, P9, P10, U9) |

**Rows that no code of this item can make red, and why they stand:**

- R2 measures a simulator, not ASE-L: that the latest build runs five schedules and says its
  line. It is green on `before` as here. N18 and N18b were rows of that kind (what the stock
  ngspice does with the words) and are `note:` lines since the repair pass: what another
  package's program does is not this tree's to keep green. Each note says what it measured
  and whether that is what was measured when the suite was written.
- O1 and U1 are guards of the rows behind them (the corpus is not empty; the fixture bench
  opens).
- P5 is a control of P3 and P4: before the first change a run with a schedule is the run
  without one. It is green on `before`, where no schedule is written at all.
- U3 counts the starts of the executable at the form's opening: one, as on `before`. The row
  that a second ask reddens is U18.

A row that `before` never reached (the section stopped at a `rename` of a proc that is not
there, or at the stall of finding F7) is listed only under the folder that showed it red.

## What I ran

Every start went through `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3
env -u DISPLAY AUDIT_DISPLAY=private …` with `TMPDIR=/home/analog/t15/y`, one process tree at
a time (`/home/analog/gbs15/R15/Y3/queue.sh` runs a list line by line; the verdicts are in
`queue.out` and `batch_a.out`, each run's log beside them). Suites through
`tests/headless/run_suites.sh [--nogui|--logdir] <suite>`; the display arms on a private Xvfb
from `:200`, 1920x1080x24, openbox.

**The new suite, the text as it stands** (`test_ase_tran_temp_schedule_2334`):

| arm | executables | verdict | `skip:` |
|---|---|---|---|
| `--nogui` | stock `/usr/bin/ngspice`, the staged build of ver_55 | PASS, 75 checks, 15 s (20:28) | `U1..U19 -- no display on this arm` |
| display | the same | PASS, 95 checks, 19 s (20:28) | none |
| `--logdir` | the same | PASS, 95 checks, 19 s (20:29) | none |
| `--nogui`, `T2334_NGSPICE=none` (a machine with the stock ngspice only) | stock | PASS, 63 checks, 15 s (20:29) | `R1..R2` and `P1..P10 -- no ngspice that states capability.tran-temp at a level of 1 or more`, `U1..U19` |
| display, `T2334_NGSPICE=none` | stock | PASS, 83 checks, 18 s (20:30) | `R1..R2`, `P1..P10` |

Earlier runs, while the suite was written: `--nogui` PASS 72 checks (16:42, before rows P8
and P9); display run 1 red in U6 and U12, run 2 red in U6b and U19, run 3 PASS 94 checks
(16:50); the three arms PASS 74, 94 and 94 checks and the two arms with the stock ngspice
only PASS 63 and 83 (17:20 to 18:46), before row P10 was added at 20:27.

**The two suites this item stands on:**

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_accuracy_preset_2333` | first 1 FAILED of 82 (row S1, finding F1, 17:22); with the row turned PASS, 82 checks, `skip: U1..U31 -- no display` (18:41) | PASS, 114 checks | PASS, 114 checks |
| `test_ase_features_switch_2332` | PASS, 85 checks, `skip: U1..U8 -- no display` | PASS, 93 checks | PASS, 93 checks |

**The fences** (`--nogui`): `test_issue_stamp` PASS 102; `test_home_isolation` PASS 123;
`test_startup_quiz` PASS 810; `test_registered_banner_1626` PASS 10;
`test_selflog_grep_guard` PASS 392. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`, and `test_issue_stamp` once more PASS 102, both at 20:35, behind the issue file's last change.
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15y`: `hcases: 585 entries`, `dcases: 572 entries`, both ending at `test_no_untitled_litter`, no entry twice; the quiz bank complete with 613 questions, no id twice; 0 stray entries outside the lists.

**The suites that name a proc I changed** (found by a grep of each name over `tests/`:
`analysis_emit_check`, `analysis_door_offences`, `preset_answer_run`, `chana_field_row`,
`chana_show`, `chana_mode_changed`, `arg_summary`, `analysis_types`, `render_deck`; the list
with each suite's registered arms is `/home/analog/gbs15/R15/Y3/arms.txt`: 53 suites, 49 of
them registered for `--nogui`, 33 for the display, two registered nowhere):

78 runs, each one suite on one arm:

| suite | arm | verdict |
|---|---|---|
| `test_ase_campaign_1462` | `--nogui` | PASS ALL PASS (177 checks), 9 s |
| `test_ase_campaign_gui_1464` | display | PASS ALL PASS (164 checks), 4 s |
| `test_ase_campaign_gui_1464` | `--nogui` | PASS ALL PASS (78 checks), 1 s |
| `test_ase_campaign_relative_include_1929` | display | PASS ALL PASS (38 checks), 5 s |
| `test_ase_campaign_relative_include_1929` | `--nogui` | PASS ALL PASS (34 checks), 4 s, 1 `skip:` |
| `test_ase_conv_gui_1460` | display | PASS ALL PASS (105 checks), 2 s |
| `test_ase_conv_gui_1460` | `--nogui` | PASS ALL PASS (45 checks), 1 s |
| `test_ase_converge_1459` | `--nogui` | PASS ALL PASS (77 checks), 1 s |
| `test_ase_core` | display | PASS ALL PASS (698 checks), 4 s |
| `test_ase_core` | `--nogui` | PASS ALL PASS (698 checks), 5 s |
| `test_ase_cosim` | display | PASS ALL PASS (342 checks), 3 s, 1 `skip:` |
| `test_ase_cosim` | `--nogui` | PASS ALL PASS (342 checks), 2 s, 1 `skip:` |
| `test_ase_cosim_sentence_and_tran_wrap_1949` | display | PASS ALL PASS (28 checks), 20 s |
| `test_ase_cosim_sentence_and_tran_wrap_1949` | `--nogui` | PASS ALL PASS (8 checks), 1 s, 1 `skip:` |
| `test_ase_dc_param_sweep` | display | PASS ALL PASS (73 checks, 0 skipped), 3 s |
| `test_ase_dc_param_sweep` | `--nogui` | PASS ALL PASS (59 checks, 1 skipped), 1 s, 1 `skip:` |
| `test_ase_dialogs` | display | PASS ALL PASS (408 checks), 69 s |
| `test_ase_dialogs` | `--nogui` | PASS ALL PASS (38 checks), 0 s, 1 `skip:` |
| `test_ase_effective_1442` | `--nogui` | PASS ALL PASS (102 checks), 0 s |
| `test_ase_events_1465` | `--nogui` | PASS ALL PASS (88 checks), 2 s |
| `test_ase_final` | display | PASS ALL PASS (82 checks), 3 s |
| `test_ase_final` | `--nogui` | PASS ALL PASS (82 checks), 3 s |
| `test_ase_final_gf180` | display | PASS ALL PASS (35 checks), 1 s |
| `test_ase_final_gf180` | `--nogui` | PASS ALL PASS (35 checks), 1 s |
| `test_ase_global_options_2283` | display | PASS ALL PASS (206 checks), 12 s, 3 `skip:` |
| `test_ase_global_options_2283` | `--nogui` | PASS ALL PASS (123 checks), 6 s, 1 `skip:` |
| `test_ase_meas_1443` | `--nogui` | PASS ALL PASS (117 checks), 0 s |
| `test_ase_netlist_display` | display | PASS ALL PASS (6 checks), 1 s |
| `test_ase_netlist_display` | `--nogui` | PASS ALL PASS (5 checks), 1 s, 1 `skip:` |
| `test_ase_number_reader_decimal_1931` | display | PASS ALL PASS (24 checks), 2 s |
| `test_ase_number_reader_decimal_1931` | `--nogui` | PASS ALL PASS (24 checks), 0 s |
| `test_ase_number_readers_1941` | display | PASS ALL PASS (59 checks), 7 s |
| `test_ase_number_readers_1941` | `--nogui` | PASS ALL PASS (37 checks), 2 s, 1 `skip:` |
| `test_ase_optexport` | `--nogui` | PASS ALL PASS (70 checks), 32 s |
| `test_ase_optier_0963` | `--nogui` | PASS ALL PASS (111 checks), 13 s |
| `test_ase_options_1437` | `--nogui` | PASS ALL PASS (75 checks), 1 s |
| `test_ase_optsheet_1441` | display | PASS ALL PASS (105 checks), 1 s |
| `test_ase_optsheet_1441` | `--nogui` | PASS ALL PASS (72 checks), 1 s |
| `test_ase_outputs_eval` | `--nogui` | PASS ALL PASS (73 checks), 1 s |
| `test_ase_outputs_tabs` | display | PASS ALL PASS (79 checks), 2 s |
| `test_ase_outputs_tabs` | `--nogui` | PASS ALL PASS (45 checks), 1 s |
| `test_ase_predeck_1439` | `--nogui` | PASS ALL PASS (78 checks), 1 s |
| `test_ase_preflight` | `--nogui` | PASS ALL PASS (381 checks), 2 s |
| `test_ase_print_bracket_0167` | display | PASS ALL PASS (9 checks), 1 s |
| `test_ase_print_bracket_0167` | `--nogui` | PASS ALL PASS (9 checks), 1 s |
| `test_ase_probe_deck_1724` | `--nogui` | PASS ALL PASS (230 checks), 27 s |
| `test_ase_real_sim_1920` | display | PASS ALL PASS (93 checks), 18 s |
| `test_ase_real_sim_1920` | `--nogui` | PASS ALL PASS (89 checks), 12 s, 1 `skip:` |
| `test_ase_run_seed` | `--nogui` | PASS ALL PASS (14 checks), 1 s, 1 `skip:` |
| `test_ase_save_device_current_2095` | display | PASS ALL PASS (7 checks), 1 s |
| `test_ase_save_device_current_2095` | `--nogui` | PASS ALL PASS (7 checks), 1 s |
| `test_ase_saved_results_1705` | display | PASS ALL PASS (98 checks), 3 s |
| `test_ase_saved_results_1705` | `--nogui` | PASS ALL PASS (85 checks), 2 s |
| `test_ase_simcaps_0948` | `--nogui` | PASS ALL PASS (211 checks), 39 s |
| `test_ase_simreg_0931` | `--nogui` | PASS ALL PASS (118 checks), 8 s |
| `test_ase_simwin_variant_1471` | display | PASS ALL PASS (23 checks), 2 s |
| `test_ase_simwin_variant_1471` | `--nogui` | PASS ALL PASS (12 checks), 1 s |
| `test_ase_sod_case` | display | PASS ALL PASS (53 checks), 1 s |
| `test_ase_sod_case` | `--nogui` | PASS ALL PASS (53 checks), 1 s |
| `test_ase_sp_1452` | `--nogui` | PASS ALL PASS (73 checks), 1 s |
| `test_ase_trnoise_1466` | `--nogui` | PASS ALL PASS (91 checks), 4 s |
| `test_ase_trnoise_gui_1467` | display | PASS ALL PASS (65 checks), 6 s |
| `test_ase_trnoise_gui_1467` | `--nogui` | PASS ALL PASS (19 checks), 1 s |
| `test_ase_variant_1470` | `--nogui` | PASS ALL PASS (80 checks), 4 s |
| `test_ase_wheel_over_dropdown_1934` | display | PASS ALL PASS (9 checks), 4 s |
| `test_ase_window` | display | PASS ALL PASS (392 checks), 15 s |
| `test_ase_window` | `--nogui` | PASS ALL PASS (72 checks), 1 s |
| `test_gf180_ase_defaults` | display | PASS ALL PASS (18 checks), 1 s |
| `test_gf180_ase_defaults` | `--nogui` | PASS ALL PASS (18 checks), 0 s |
| `test_op_annot` | display | PASS ALL PASS (493 checks), 20 s, 1 `skip:` |
| `test_op_annot` | `--nogui` | PASS ALL PASS (486 checks), 8 s, 5 `skip:` |
| `test_op_dump_altshow` | display | PASS ALL PASS (71 checks), 1 s |
| `test_op_dump_altshow` | `--nogui` | PASS ALL PASS (71 checks), 1 s |
| `test_rdw_seam_1245` | display | PASS ALL PASS (49 checks), 1 s |
| `test_rdw_seam_1245` | `--nogui` | PASS ALL PASS (49 checks), 1 s |
| `test_rdw_window_1245` | display | PASS ALL PASS (274 checks), 19 s |
| `test_rdw_window_1245` | `--nogui` | PASS ALL PASS (216 checks), 1 s |
| `test_wave_viewer` | display | PASS ALL PASS (538 checks), 35 s |

Every one of them green.

**Not run:** none of the suites that are registered. Every suite of the list ran on every arm it is registered for.

- registered on no arm, so not run: `test_cosim_golden_e2e`, `test_sim_run_profile`.

## Saved states of before

`/home/analog/gbs15/R15/Y3/cmp/cmp.tcl`, run twice by `cmp/run.sh` (18:41): once with the two
Tcl files of the commit before (a share folder: `git show HEAD:src/ase.tcl`, `HEAD:src/ase_window.tcl`,
links for every other file; the log's line `Using run time directory XSCHEM_SHAREDIR = …/before`
says it was used), once on the copy as it stands. For each of the 104 committed `.state` files
of the tree (the fixtures under `sky130A/xschem_libs/sky130_tests_ase` and the suites' own):
load it, write what `ase::state_serialize` gives, save it with `ase::state_save` and write the
saved file's bytes, and write the deck `render_deck` gives over one fixed netlist.

    before rc=0 FILES 104 starts=0 lines=8930
    after rc=0 FILES 104 starts=0 lines=8930
    SAME BYTES          (cmp of the two outputs: the serialized text, the saved bytes and the deck of every file)
    LAST SAVE SAME

0 differing bytes; no executable was asked what it has for any of them (`starts=0`). Row O2 of
the suite holds on every run that none of the 104 files has a key of the part, that a save of
none gains one and that none asks a run's door for the executable.

## The form at 1366x768 and dragged short, with both parts

`/home/analog/gbs15/R15/Y3/look/look.tcl`, run at 18:46 by `look/run.sh` on a private Xvfb
with openbox at 1366x768 and at 1920x1080 (reports `look/look_1366x768.txt`,
`look/look_1920x1080.txt`; sixteen pictures `look/<screen>_<v55|stock>_*.png`, taken with
`import -window root`). DRIVEN BY SCRIPT: widgets invoked, entries filled, the window's
height set with `wm geometry`; NO real pointer and NO real keys. The latest build is the
staged executable of ver_55, stock is `/usr/bin/ngspice`.

What the form's geometry was (width x height in pixels; "asks for" is what the form
requests, the other figure what it was given):

| the form | 1366x768, latest build | 1366x768, stock | 1920x1080, stock |
|---|---|---|---|
| as opened | 667x474 (box unticked) | 667x699, asks for 737: a stored word and a stored schedule of forty pairs, both greyed with their reason | 667x737 |
| the box ticked, entries empty | 667x572 | | |
| both parts, forty pairs, a step | 667x589 | | |
| `Advanced` open | 667x664 | 667x699, asks for 812 | 667x812 |
| dragged to 260 high | 667x260 | 667x260 | 667x260 |

In every one of these states the report says for `OK` and for `Cancel`: on the screen, inside
the form's window, mapped and viewable; dragged to 260 high the `Enable` box too. Where the
form asks for more than the screen gives (stock at 1366x768) the form's body scrolls and the
buttons stay under it (picture `1366x768_stock_refused_ok.png`).

- **The entry scrolls and the form does not widen**: with 314 characters in the pairs' entry
  the form asks for the width it asked for before (667). Its height went from 572 to 589
  because the line under the entries needed a second line for `40 pairs, lowest 27 and
  highest 66 degrees C, on the line between them, updated every 2e-08 s`.
- **Latest build, `OK`**: the Analyses list shows `tran 1n 10u  + accuracy=conservative  +
  param=temp (40 pairs)`; the deck's line is `tran 1n 10u param=temp param_vec=[0n 27 25n 28 …
  975n 66] param_step=20n`.
- **Stock, a state saved with both parts**: `conservative` and `liberal` are greyed and
  `moderate` live; the box is shown ticked and live; each part has its reason under it, the
  same sentence twice (`Accuracy: /usr/bin/ngspice gives no readable answer when asked what it
  has …` and `Dynamic Parameter: /usr/bin/ngspice gives no readable answer …`). `OK` is refused
  first for the accuracy; with `moderate` chosen `OK` is refused for the schedule (`This tran
  analysis (tran1) changes temp during the run (Dynamic Parameter): … or untick Dynamic
  Parameter.`); with the box unticked the box is greyed and `OK` closes the form.
- One start of the executable per opening of the form, on both builds.

I looked at two of the pictures myself (`1366x768_v55_tran_form_both.png`,
`1366x768_stock_refused_ok.png`): the rows stand as described, nothing is cut off.

## Look cards (what you would do to see it)

**L1. The schedule on the tree's bandgap bench.** With the ngspice that has the feature
chosen in Setup > `Simulators…` (today the staged build of ver_55). From the tree's top
folder:

    ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent

1. Tools > `Launch ASE-L`. In the session window: Session > `Load State`, `ngspice_state1`.
2. Analyses > `Choose…`, then the radio button `tran`. (The button `OP,TR` of the session
   window's strip opens the same form.)
3. Under `Accuracy` there is the box `Dynamic Parameter`. Tick it: `Parameter name: temp`,
   `Parameter vector:`, `Update step (s):` and one line under them come into the form. The
   line says `param_vec has no values: it takes pairs of a time and a temperature`.
4. Type into `Parameter vector:` the pairs `0 27 100u 27 120u 125` (the bench's stop time is
   200u). The line says `3 pairs, lowest 27 and highest 125 degrees C, a step at the time of
   each`. Type the update step `1u`: `…, on the line between them, updated every 1e-06 s`.
5. Take the last number away: the line says `param_vec has an odd number of values, 5: …`,
   and `OK` leaves the form up, its status line beginning `This tran analysis (` with the
   transient's handle, then `) cannot read the schedule of 'Parameter vector': …`. Put the
   number back.
6. `OK`: the Analyses list shows the transient's line with `  + param=temp (3 pairs)` behind
   it (widen the window if the line is cut).
7. Simulation > `Netlist and Run`.

What to look at:

- the bench's own output `TEMPERAT` (the sheet's source `E5 VOL=temper`) is the schedule as
  a wave: 27 until 100u, about 71 at 110u, 125 from 120u on;
- `VBG` moves with it: about 1.187 V at 90u, about 1.248 V at 110u, about 1.244 V at 130u,
  about 1.201 V at 190u (the next build of the simulator may move a last figure);
- the Simulation Log has the simulator's line `Note: schedule of the temperature: 3 pairs,
  lowest 27 and highest 125 degrees C, on the line between them, updated every 1e-06 s`;
- untick the box, `OK`, run again: `TEMPERAT` is 27 and `VBG` about 1.187 V to the end.

**L2. Forty pairs.** In the same form, paste a long line of pairs into `Parameter vector:`.
The entry scrolls; the form keeps its width and its height, and `OK` and `Cancel` stay in
view. Drag the form short: the buttons stay. (The installed build takes a line of any length:
600 pairs were typed, stored and run. An executable that states the schedule and no length
keeps a bound, and one pair more than fits is refused with the number that fits; rows F22,
F25 and U12b hold it.)

**L3. The greyed box, with the stock executable and a stored tick.** The same start line and
state.

1. Setup > `Simulators…`: `Add…`, the program `/usr/bin/ngspice`, a name; then pick that name
   in `Use this one:`. Analyses > `Choose…`, `tran`: the box
   `Dynamic Parameter` is greyed, and one line under it says why (`Dynamic Parameter:
   /usr/bin/ngspice gives no readable answer when asked what it has …`). `Cancel`.
2. For the stored tick: choose the build that has the feature again (the same box, `Use this
   one:`), tick the box and type the pairs of L1, `OK` (nothing need be saved: the tick is in
   the session). Then choose `/usr/bin/ngspice` again, in the same box.
3. Analyses > `Choose…`, `tran`: the box is shown ticked and is live, so that it can be
   unticked. `OK` with the tick, Simulation > `Netlist and Run`, and Simulation > `Netlist` >
   `Display` each refuse with the one sentence `the tran analysis (` the handle `) changes temp
   during the run (Dynamic Parameter): /usr/bin/ngspice gives no readable answer …, or untick
   Dynamic Parameter`; nothing is written or started.
4. Untick the box: it is greyed again, and `OK` closes the form.

What is on these cards was driven off screen and not on your screen. L1 is the second
reader's drive, in your form: that start line as xschem gets it, the menus by the pointer and
keys as events, on a private display with a window manager at 1366x768 and at 1920x1080; the
figures above are that drive's (`/home/analog/gbs15/R15/Yv/r4/probes/look_1366e/`,
`look_1920/`; picture `l3_after_run.png`, strip `TEMPERAT`). L3 is the same reader's drive
with the stock executable chosen and a stored tick. The status line of step 5 with the handle
in it is from this pass (row U7 of the suite, a script). Your own screen, your own bench and a
real pointer were not tried.

## Decisions that are the user's (open cards; the narrower thing is built)

**O1. May a value of the schedule be a design variable or an expression?**
You asked for the temperature schedule in the form. The form takes numbers only: a pair such
as `0 27 1m tmax` is refused with `cannot read 'tmax' as a number for 'Parameter vector'`.
That is what the transient's other fields do today with a variable's name (measured: a time
step `tstep` gives `cannot read 'tstep' as a number for 'Time step (s)'`). The other way:
take the name of one of the bench's design variables, write it on the line, and leave the
judgement to the simulator at run time; the form's line would then say that it cannot know
the number. Not built: it is a second behaviour a designer would notice, and the analysis
line stands in the command block, where a variable of the netlist is not a number without
more work.

**O2. Should the temperature over time be plotted beside the waves?**
A source whose value is `temper` plots the schedule today: the tree's bandgap bench has one
(`E5 VOL=temper`, the output `TEMPERAT`), and with a schedule that wave is the schedule (card
L1). What is not there: the latest build saves no vector of the temperature of its own in a
transient with a schedule (measured, "The temperature over time as a vector" above), so a
bench without such a source has no such wave. Is more wanted? Two ways are open: ASE-L draws
the schedule from the pairs it wrote (it knows them exactly), or the simulator is asked to
save a vector. Nothing is built.

**O4. Should a state that holds a schedule carry something an older xschem can refuse?**
An xschem of before this item runs such a state at one temperature. Its transient form has no
box and its `OK` closes without a word; at Run its Command window names the three keys it
cannot write and says that nothing was generated, and the run goes on all the same and ends
`Ready` (finding F6, as the second reader measured it through the session window). Nothing in
a state file tells an older xschem that the file holds
something new: the key `version` is written and read by nothing. One way: from now on a
state with a ticked box carries a mark that every later xschem checks, so that the NEXT new
part cannot be dropped in silence by the xschem of today. It would not help with the xschems
that exist. Not built.

**O3. Should the handle grid of the Choose form and Analyses > List show the schedule?**
They show the transient's own line (`tran 1n 10u`), as they do for the accuracy word (issue
2333, Open 2). The Analyses list of the session window shows `  + param=temp (3 pairs)`.

## Choices I had to make to build at all (confirm cards)

**C1. What becomes of typed pairs when the box is unticked.**
Asked: follow what the tree does today for a part of a form that is switched off. Chosen:
KEPT. The pairs and the step stay in the saved state and come back when the box is ticked;
nothing of them is read or written while it is unticked. That is what the noise form's
`Report every N points` does when its box `Per-device contributor table` is unticked (the
field `depends` on the box; `ase::ui::chana_depends_apply`). The other option: drop both keys
at `OK` when the box is unticked. To undo: in `ase::ui::chana_ok`, remove the two keys when
the gate reads 0 (about five lines), and turn rows U13, U14 and U17.

**C2. A schedule that cannot be read is held at the run's door, and at `OK` of a transient
that is switched off.**
Asked: the form does not close on `OK` with a schedule that cannot be read, as for another
wrong field today. Chosen: the offence has a token the run's door keeps
(`ase::analysis_door_offences`), as the transient's times have since issue 1941: the
simulator ends a run on such a line (measured: status 1 for each reason), so the run is
refused before a deck is written, and a row that is switched off cannot store one. The other
option: refuse at `OK` of an enabled transient only (a text that is no number in `Stop time`
is treated so today), and let the deck's own writer raise at Run. To undo: take `schedule`
out of the list in `ase::analysis_door_offences`; rows F20 and N1c turn.

**C3. The sentence of the refusal.**
Asked: one sentence naming the transient, the executable's file and both cures. Chosen:
`the tran analysis (tran1) changes temp during the run (Dynamic Parameter): <the reason's own
sentence with its cure>, or untick Dynamic Parameter`, in the shape of issue 2333's `asks for
accuracy=conservative: …, or choose moderate for Accuracy`. The other option: other words
for the first clause ("has a schedule of the temperature"). To undo: one string in
`ase::tsched_feature_offences`; rows N1 to N16 and U16 hold the words.

**C4. What the Analyses list shows.**
Asked: that a schedule is on, in issue 2333's style for the word. Chosen: `  + param=temp (3
pairs)`, and `  + param=temp` alone where the schedule cannot be read. The other option: the
whole `param_vec=[…]`, which forty pairs would push out of the column. To undo:
`ase::ui::tsched_summary`.

**C5. Numbers are written as they were typed.**
Asked: the pairs typed as they are written, brackets accepted. Chosen: the line carries each
number in the letters it was typed in (`1m`, `1.2m`, `1ms`), once in square brackets with one
blank between two; letters behind a scale factor pass, as the simulator and the form's other
fields read them (measured: the staged build reads `1ms` as 1 ms). The other option: write
every number in a normal form (`0.001`). To undo: format the tokens in `ase::tsched_words`.

**C6. Two times are compared as the simulator compares them.**
Chosen: `0.3u` and then `300n` are taken as rising (the staged build takes them: the two
differ in their last figure). The form's other time check (issue 1941, `ase::si_cmp`)
compares fifteen figures and would call them one time; here that would refuse a line the
simulator runs. The other option: refuse two times that agree to fifteen figures. To undo:
`ase::si_cmp` in `ase::tsched_read`.

**C7. A stored tick on an executable without the feature can be taken off, and nothing
else.**
Chosen: as issue 2333's row lets `moderate` be pressed over a stored word: the box is shown
ticked and live; unticked it is greyed again; `Cancel` goes back. The entries stay as they
are. The other option: the box greyed even when ticked, so that the cure is only another
build. To undo: the one `configure -state` in `ase::ui::chana_sched_apply`.

**C8. The names of the three keys in a saved state.**
Chosen: `dynparam`, `param_vec`, `param_step` (the last two are the simulator's words). The
other option: other names; they are in every state saved with the part from now on. To undo:
the three `name` words in the `tran` entry, and the suite's rows.

**C9. The warning for a small update step.**
Asked: the read-back line warns, and does not refuse, when the step is below the transient's
own time step. Chosen: `… The update step is below the time step (1e-05 s): every update is a
timepoint, so the updates make the timepoints of this run`. To undo: the sentence in
`ase::tsched_says`.

**C10. Simulation > Options asks the executable for a bench with a ticked box.**
Not asked for, and it follows from asking through `ase::preset_answer_run`: opening
Simulation > Options on a bench whose enabled transient has the box ticked puts the one
question to the executable (as it does for a bench with an accuracy word); the answer is kept
afterwards. The other option: a second proc for the schedule's ask, called at the doors only.
Not measured by a row: read in `ase::ui::gopt_ask`.

## Join

- `ase::preset_answer_run` (issue 2333's) has one more condition in its first test. A join
  that changes that proc keeps both conditions: `grep -n 'ase::tsched_rows \$sim \$state' src/ase.tcl`
  must show one line inside it.
- `ase::analysis_door_offences`: the kept tokens are `notabove notbelow notbefore preset
  schedule`.
- `ase::ui::arg_summary`'s answer line holds three summaries in this order:
  `nz_summary`, `preset_summary`, `tsched_summary`. Issue 2333's quiz proof reads
  `ase::ui::preset_summary $sim $row` in that body and still finds it.
- `tests/headless/test_ase_dialogs.tcl` row DEP1 lists the two new fields FIRST (the order of
  the analysis types: `tran` stands in front of `noise`).
- THREE PINNED ROWS OF OTHER SUITES move with a new field of `tran`, and a join that brings
  another field or kind meets them again: row GR8 of `test_ase_core` (the sorted list of
  every kind the registry declares: `pairs` is new), row NS1 of `test_ase_trnoise_gui_1467`
  (its stand-in adapter must register every hook a field of `tran` names with `spentby`:
  `tran_schedule` is new), row S1 of `test_ase_accuracy_preset_2333` (what stands behind the
  accuracy in the registry). I found the first two by reading what issue 2333's commit had to
  turn (`git show --stat HEAD`), before any run of them; each passed on its arm afterwards.
- `tests/run_regression.tcl`: one line in each list, behind
  `headless/test_ase_accuracy_preset_2333`.
- Nothing of this item is in a C file; no neighbour's proc of the session log, the menu
  wrapper or the Waveforms window is touched.

## What I searched (point 76)

`/usr/bin/grep -rlni 'dynamic parameter\|param_vec\|tran-temp\|temperature schedule\|schedule
of the temperature' doc/claude/issues`: issues 2332 and 2333 only (both name this item as the
next one). No issue with a mark `THE RULING IS STILL THE USER'S` or `for me` names a
temperature. `bash tests/headless/owed.sh show` (read only): no entry about a transient's
temperature. Issue 1941's Open 1 (whether a run stops for a field the forms' reader refuses
and the simulator may take) is not touched: the new token is kept at the door for the reason
issue 1941 keeps its three (the simulator ends the run on the line), and no other offence
changed.

## Gaps I know of

**Not driven in the user's form.**

- No real pointer. The form's widgets were invoked and its entries filled by script; row U6b
  alone sends real key events, to the entry that holds the keyboard, on a private Xvfb with
  openbox. No tool tip was seen on a screen: row U11 reads the tips' texts and that each is
  bound.
- The user's own start line, their `xschemrc`, a bench of theirs, their Windows X server:
  not driven. The suite's bench is a fixture in a scratch folder with an empty schematic.
- Run from the session window's own `Run` button and the Simulation Log WINDOW: not driven on
  a display. Section P runs through `ase::run_deck` and reads the run's log file
  (`*_ase.log` in the run folder) and the rawfile.
- Export for Optimizer and a campaign's start are driven by their core procs
  (`ase::optexport`, `ase::campaign_refusals`), not through their menus.
- Simulation > Netlist > Display: its deck is `render_deck`, which rows N5, N9, N12 and N15
  drive; the menu entry itself is not driven.
- Simulation > `Options…` opened on a bench with a ticked box asks the executable once (card
  C10): read in `ase::ui::gopt_ask`, not driven.
- A second session window on the same bench, a run or a campaign under way while the form is
  open, and the box ticked while a run is under way: not driven.
- Windows (no `timeout` program): row N12 takes the program away by a stand-in on Linux.

**Not built.**

- A design variable or an expression as a value (card O1).
- A plot of the temperature (card O2).
- The handle grid and Analyses > List (card O3).

**Measured by hand and not through ASE-L.**

- The temperature as a vector, the option `temp` alone in a deck (above).
- A Verilog-A module of the kind the simulator's paper names in its part 2: not tried. The
  simulator's refusal for a numerical device of CIDER IS driven, through ASE-L, by row P10
  (first by hand, `probe/cider.cir`, and by `probe/cider_ase.tcl`); what the session WINDOW
  shows for that failed run was not looked at on a display: the row reads the run's status
  and the run's log file.

**Rows whose red was not seen** are listed under "The rows and how each was seen red".

## Findings

### F1. A row of issue 2333's suite held that the accuracy is the transient's LAST field

Row S1 of `tests/headless/test_ase_accuracy_preset_2333.tcl` compared the last name of
`ase::analysis_field_names ngspice tran` with `accuracy`. Card 618 (a) puts the box under the
accuracy row, and the form shows the fields in the registry's order, so the three fields stand
behind it. Seen red at 17:22 on the `--nogui` arm: `FAIL: S1 … -> {{} param_step} (exp {{}
accuracy})`, 1 failed of 82. I TURNED THE ROW (another item's suite): it now holds that the
accuracy stands behind the transient's older fields and that the three fields of this part,
and no other, stand behind it. Nothing else of that suite changed. The driver decides whether
that turn stands (below).

### F2. Row DEP1 of `test_ase_dialogs` lists every field that depends on another

It gained the two entries of this part, in front (the registry's order: `tran` stands in
front of `noise`). The row's comment names rows U5 and U13 of the new suite, which tick and
untick the box on a display.

### F3. Without the feature, behind `uic`, the words are taken in silence

The table under "What stock ngspice 45.2 does with the words". It holds for the stock 45.2
AND for the earlier build of the fork: status 0, no word, a run at one temperature. This is
the case card 618 (e) names, and the reason the refusal is made before anything is written.

### F4. `auto_reset` in a suite takes Tk's own procs away

My own suite's fault, found by row U6b on the display arm and repaired
(`array unset ::auto_execs`); written into `doc/claude/TEST_LESSONS.md` section 3 with two
more lessons (a key sent by `event generate` goes to the window that holds the keyboard; a
new field of an analysis meets pinned rows of other suites).

### F5. Three comments of issue 2333 said the executable is asked ONLY for a bench with a word

The header above `ase::preset_answer_run`, the header above `ase::preset_fields` and a comment
in `ase::ui::gopt_ask`. With this item a bench with a ticked box is asked for at the same
door, so each of the three got one clause. No code of `ase::ui::gopt_ask` changed.

### F6. An xschem of before this item runs a state with a ticked box at one temperature; its only word is in the Command window

Measured twice at 18:41 and 18:57 with the two Tcl files of the commit before. The probe
`probe/old.tcl` (output `probe/old.before.txt`): `ase::analysis_emit_check` answers
`{unknownkey dynparam {has a setting named 'dynparam' that ASE-L cannot emit}}` and the same
for `param_vec`; `ase::analysis_door_offences` answers nothing, and `render_deck` writes
`tran 10u 2m`. What a person sees there I had inferred from those answers, and wrongly (I
wrote that `OK` of the form refuses and that Run says no word). The second reader measured it
through the session window on that code, the staged build chosen, a state with `dynparam 1
param_vec {0 27 1m 27 1.2m 125} param_step 20u`
(`/home/analog/gbs15/R15/Yv/r4/probes/win6_before/out.txt`, `ui5_before/out.txt`): the form
has no box and its `OK` closes without a word (the row keeps its three keys); at Run the
Command window says four lines, three times `ase: the tran analysis has a setting named
'<key>' that ASE-L cannot emit` (`dynparam`, `param_vec`, `param_step`) and then `ase: it is
enabled on this bench, so the run would have started and produced nothing for it. Nothing was
generated: no deck, no raw, no log. …`; and the run goes on all the same: the deck's line is
`tran 10u 2m`, 208 points at one temperature, `Status: Ready`, nothing in the session
window. The suite on that folder
(`before_nogui.rows`, the note of row P1): all four benches RAN, each with 208 time points,
the node at 1.0 V throughout. So a state saved with a schedule here and run by an older
xschem (the installed one, the private tree until the port) gives a run at one temperature
that looks like a result. The state's key `version` is read by nothing. I changed nothing for
it (no change here can alter the older code); issue file, Limits and Open 7; card O4. Whether
an offence such as `unknownkey` should stop a run is issue 1941's Open 1, which I did not
touch.

### F7. On the Tcl of the commit before, the suite stalls on the display arm

`before disp`: TIMEOUT after 400 s, behind row N8 (the block of row N9 empties `PATH` and
calls `ase::run_deck`: the older code does not refuse the bench there and waits for
something on the display; I did not look for what). On the copy as it stands that block
takes no time (the run is refused before anything starts). It is why section U was seen red
by other folders (`mutu`, `mut1`, `mut3` to `mut6`) and not on `before`.

### F8. Under an executable without the switch the form says one sentence twice

Card 618 (d) asks for the reason under the greyed box in issue 2333's way, and issue 2333's
row has its own under the accuracy. With the stock ngspice both reasons are the same
sentence but for their first words (picture `look/1366x768_stock_refused_ok.png`); the form
then asks for 737 pixels of height and scrolls at 1366x768, its buttons in view. Built as
the card says; whether one line for both parts would read better is for the user's look
(Open 5 of the issue file).

## What the driver must decide

1. **Row S1 of issue 2333's suite is turned** (F1). It is another item's suite; the other way
   is to put the three fields in FRONT of the accuracy in the registry, which would show the
   box above the accuracy row and not under it as card 618 (a) says.
2. **`ase::preset_answer_run` has one more condition** (Join). It is issue 2333's proc and not
   one of those the brief names as not to be changed; without it a bench with a ticked box
   and no accuracy word would never have its executable asked, and the doors would hold
   nothing against it.
3. **The feature's refusal rides issue 2333's token `preset`**, so a suite or a reader that
   takes `preset` to mean "an accuracy word" now also gets a schedule under it. The offence's
   field (element 1) tells the two apart: the box's name for this part.
4. **Cards C1 to C10** are mine (confirm cards); O1 to O4 are the user's (open cards, nothing built for them).
5. **Nothing of the list "When done" is left unrun**: the suite on three arms with both
   executables and on two arms with the stock one alone, the two suites it stands on on three
   arms, the five fences, and every registered suite that names a proc I changed on every
   arm it is registered for (78 runs, all green). The whole regression was not run, as the
   rules say.
6. **An older xschem runs a state with a schedule at one temperature** (finding F6, card O4).
   It bears on the port to the tree the design work runs on: until that tree has this item,
   a state saved here with a ticked box runs there at one temperature, its only word in the
   Command window.
7. **Two rows of other suites are turned besides S1** (GR8 of `test_ase_core`, the stand-in
   adapter of NS1 in `test_ase_trnoise_gui_1467`), each in the way issue 2333's commit turned
   it for its own field.

## About my own runs

- **Time.** First command `date`: 16:23:59 on 16 December 2026. The last run ended at 20:35:49; this receipt
  was closed at about 20:40. The guard held my starts for 12242 s in all, 204 minutes (the
  figures the guard printed: 240 s and 60 s before 16:50; then 1740 s, 120 s, 4381 s, 180 s,
  60 s, 180 s and 60 s for the load of other sessions; and 5221 s from 18:58:28 on, most of
  it behind the file `/home/analog/gbs15/R15/HOLD`, "gate 2 of the fourth batch … since
  18:59:28", which went at about 20:24). By the clock that is 256 minutes less 204 held.
  While a start was held I read and wrote: the papers, this receipt, the probes, the folders
  with one thing changed, and the three pinned rows of other suites (found by reading, before
  any run of them).
- **One process tree at a time**: one list (`queue.list`), run line by line by one script;
  the first batch of five runs was through before the list began.
- **No start on a screen of the user's**: every xschem through `run_suites.sh` or
  `gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`; the simulator by hand with
  `env -u DISPLAY`, its input from `/dev/null`, a `timeout 60` and `HOME` pointed at a folder
  of mine with its own `.spiceinit` (`/home/analog/t15/y/h`, removed at the end).
- **`/tmp/Xschem.log*`** (listed, read only): before my first start the newest was
  `/tmp/Xschem.log.8` of 16:05:54; at the end the newest are `/tmp/Xschem.log.4` (20:32:45), `.1` (20:27:44) and `.8` (20:25:35): each is the action log of an xschem of another tree started from another folder (its own `# launch:` line says so); none names my copy. I wrote, moved or deleted none.
- **Backup files** `*~.sch`, `*~.sym` in my copy: 0 at the start, 0 at the end.
- **`/tmp/xschem_emergencysave_*`**: not listed and not touched, as the task says.
- **TMPDIR** `/home/analog/t15/y`: empty at the end. I removed the one file I made there and its folder by their whole paths (`/home/analog/t15/y/h/.spiceinit`, `/home/analog/t15/y/h`); the suites' throwaway homes were removed by their own runs.
- **Nothing was killed.** No run of mine stood: the one that reached a `timeout` was the suite on the folder `before` on the display arm (400 s, finding F7). The queue ended by its own `END` line; no `kill`, `pkill`, `killall` and no stop of a task.
- **No build**: no C file changed; `src/xschem` is the binary the copy came with.
- **`git status --porcelain`** at the end:

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/specs/ase_l.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_accuracy_preset_2333.tcl
 M tests/headless/test_ase_core.tcl
 M tests/headless/test_ase_dialogs.tcl
 M tests/headless/test_ase_trnoise_gui_1467.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2334-ase-l-transient-temperature-schedule-dynamic-parameter.md
?? doc/claude/left_1915_batch/receipts/R15-Y3-fix.md
?? tests/headless/test_ase_tran_temp_schedule_2334.tcl
```

`git diff --stat`: 10 files changed, 873 insertions, 12 deletions (the three new files are not in that figure).

## Repair pass (16 December)

After the second reading (`/home/analog/gbs15/driver/verify15_Y3.md`: HIGH 0, MEDIUM 2, LOW 5)
and the driver's fifteen rulings on it (`/home/analog/gbs15/R15/rulings15_Y3.md`). The rulings
are the driver's. First command `date`: 21:19:44. The copy stayed on `541cd95f1`, uncommitted;
no C file changed and nothing was built.

### What is built, ruling by ruling

**Ruling 1, the simulator's bound.**

- `ase::backend::ngspice::command_words_max` (new; hook `command_words_max` of the adapter's
  table): the one named value, 1000, with the comment that says where it comes from (the
  simulator's front end holds a line's words behind the command against the limit its table
  of commands gives `tran`) and what was measured on the staged build of 16 December (498
  pairs fit behind `tran 10u 2m`, 499 do not; behind a start time, a largest step and `uic`
  495 were tried and fit).
- `ase::tsched_line_words` (new): the words the whole line will have, counted on the line as
  it will be written: `ase::analysis_line` (the transient's own values and `uic`) and, behind
  it, the schedule as the adapter's `tran_schedule` spells it. Nothing where the adapter
  names no bound.
- `ase::tsched_read`: one reason more, the last (behind the simulator's own table, so a line
  that is too long AND has an odd count is refused for the odd count, as the simulator would
  refuse it): `param_vec has too many pairs, 499: at most 498 fit on the line of this analysis
  (the simulator takes at most 1000 words behind tran)`. Because it is a reason of the one
  reader it is, with no further code, the read-back line (`ase::tsched_says`), the offence at
  `OK` and at the run's door (`ase::tsched_read_offences`, token `schedule`), the deck's own
  refusal (`ase::tsched_refusals`) and the writer's raise (`ase::tsched_words`).
- By the simulator's source (read only: `src/frontend/control.c` refuses `nargs >
  co_maxargs`; `LOTS` is 1000) exactly 1000 words behind `tran` are taken. The reader
  measured 999 (taken) and 1001 (not); row P11 runs lines of exactly the adapter's count
  through ASE-L on the staged build (with an update step, and behind a start time, a largest
  step and `uic`), and one of one word less (no step).

**Ruling 2, a campaign over the temperature.** The campaign's own means for a note is an
element `campaign: <sentence>` of the list `ase::campaign_notes` answers; the Campaign form
shows that list and the runner prints it (`ase::campaign_run_points`).

- `ase::campaign_tsched_notes` (new): one sentence for each enabled analysis whose box is
  ticked and whose schedule reads, where an axis of the campaign writes the bench's
  temperature (its kind's `statekey` is `temperature`).
- `ase::campaign_notes` gained one loop at its end that appends those sentences, last, so
  that no note of before changes its place. `ase::campaign_refusals` is untouched: nothing is
  refused.

**Ruling 6, the handle.** `ase::tsched_read_offences` takes the bench and the row's index
where the caller has them (`ase::analysis_emit_check`, so the form's `OK` of a stored row and
the run's door; `ase::tsched_refusals`, the deck's own check) and begins the clause with the
handle in brackets, as `ase::tsched_feature_offences` does: `the tran analysis (tran2) cannot
read the schedule of 'Parameter vector': …`. Without a bench (the read-back line, a row not
stored yet, the writer's own raise) the sentence is the one of before.

**Ruling 5, the tool tip.** `ase::ui::chana_sched_tip_text`: `Before the first pair the
circuit has the run's temperature (Simulation temperature, the entry beside °C in the session
window, or the point's value of a campaign's Temperature axis), and after the analysis it has
that temperature again.` The two names are read from the product (`ase::ui::lbl_sim_temperature`;
the label of the campaign's kind whose `statekey` is `temperature`). The words about the
options and a corner are gone; the pairs' tip says `the run's temperature` too.

**Ruling 10.** The two raises in `ase::tsched_words` that no input reaches stand, and their
comment says so and why.

**Ruling 11.** N18 and N18b are `note:` lines; each says what it measured and whether that is
what was measured when the suite was written. They count as no check.

**Rulings 3, 4, 7, 8, 13, the papers.** The issue file: the older xschem (Limits and Open 7),
the bound, the campaign, the Analyses list's cut line and the three spellings (Limits; Open 8
is new, so the stamp says `open=8`), Open 2's first sentences, and the sentence "no program
is started for it". This receipt: below. The spec's section gained the bound, the handle and
the campaign's note.

**Rulings 9, 12, 14, 15:** nothing built, as ruled.

### Earlier sentences of this receipt changed in place

- "What stock ngspice 45.2 does with the words": its last sentence (N18 is a note now).
- "The temperature over time as a vector": one sentence added (a source of `temper` plots
  the schedule today).
- "Rows that no code of this item can make red": the entry of N18, N18b and R2.
- The look cards L1 to L3: rewritten in the user's form on the tree's bandgap bench.
- Card O2 (its first sentences) and card O4 (its first sentences).
- Finding F6: its title and its account of what a person sees in an older xschem (my
  inference there was wrong; the second reader's measurement stands in its place).
- "What the driver must decide", point 6: its last clause.

Everything else above this section is the record of the building pass and stands as written:
its run counts (75 / 95 / 95 and 63 / 83) are the counts of that pass; the counts of the
suite as it stands now are under "Runs of the repair pass".

### Confirm cards of the repair pass (choices of mine a person would see)

**R1. The sentence of the bound.**
Asked (ruling 1): one more reason, in the shape of the other reasons, with the cure first:
fewer pairs, and how many fit for this transient.
Chosen: `param_vec has too many pairs, 499: at most 498 fit on the line of this analysis (the
simulator takes at most 1000 words behind tran)`. The number that fits is counted for the row
at hand (497 behind a start time, a largest step and `uic`).
The other option: the simulator's own words, `tran: too many args.`, with the count behind
them; it names no cure and no number.
To undo: the one `dict set out bad` of that reason in `ase::tsched_read`; rows F22, D14, D15
and U12b hold the words.

**R2. The bound's sentence stands under the frame "cannot read the schedule of".**
Chosen: at `OK` and at the run's door it reads `This tran analysis (tran1) cannot read the
schedule of 'Parameter vector': param_vec has too many pairs, …`, the frame of every reason
of the reader. The other option: a frame of its own (`… holds more pairs than its line can
carry: …`), which would be a second kind of offence for one field.
To undo: the third element (`own`) of that reason and a branch in `ase::tsched_read_offences`.

**R3. The words of the campaign's note.**
Asked (ruling 2): one sentence in the shape of the campaign's other notes.
Chosen: `campaign: (tran1) has a schedule of the temperature (Dynamic Parameter), which sets
the temperature of that analysis from its first pair's time on (1m), the same at every point:
the points differ in it only before that time; every other analysis of a point runs at the
point's temperature`; with a first pair at time 0 the middle part is `the points do not differ
in it at all`. It is the last note. One sentence for each such transient (their first times
differ). No note where the schedule cannot be read: the run's door refuses that bench first.
The other option: one sentence for the campaign that names no transient and no time.
To undo: the body of `ase::campaign_tsched_notes`; rows C1 and C2 hold the words.

**R4. The handle stands in all three sentences of the reader.**
Asked (ruling 6): the sentence for a schedule that cannot be read names the transient.
Chosen: the handle begins the clause for a reason of the table (`(tran1) cannot read the
schedule of …`), for a text that is no number (`(tran1) cannot read 'abc' as a number for
'Parameter vector'`) and for a box that holds neither on nor off (`(tran1) 'Dynamic
Parameter' must be on or off`). The other option: only the first, which leaves two transients
with a word in their pairs untold apart.
To undo: `$who` in the two other returns of `ase::tsched_read_offences`; row D17 holds them.

**R5. The words of the tool tip.**
Asked (ruling 5): the run's temperature, by the labels the product shows.
Chosen: `Simulation temperature, the entry beside °C in the session window, or the point's
value of a campaign's Temperature axis`. The entry has no word of its own in the window but
its tool tip (`Simulation temperature`) and the `°C` beside it, so both are named.
To undo: the variable `from` in `ase::ui::chana_sched_tip_text`; row U11 holds the sentence.

### Rows written first and seen red

The new rows and the changed ones were written before any cure was run, and seen red on two
share folders (`XSCHEM_SHAREDIR`, the way of the building pass):

| folder | what it is |
|---|---|
| `asis` | the two Tcl files as they stood at 21:21:01, before any edit of this pass (`cmp` equal to the copy then) |
| `mutb` | the copy as it stands at the end, but `ase::tsched_read` never finds a line too long (its one comparison of the words with the bound is off) |

| rows | seen red in | the red line (what the row got) |
|---|---|---|
| F21, D13, P11 (ruling 1: the bound is named, and the most that fit are taken) | `asis`, both arms | F21: `ase::backend::ngspice::command_words_max` is not there (`NOPROC`), so the row's first answer is 0; D13 `{0 0 0 1}`; P11: the bench the row builds from the bound has no pairs and is refused |
| F22, D14, D15 (ruling 1: one pair more is refused) | `asis` both arms, and `mutb` `--nogui` | on `mutb`, F22: `499 pairs, lowest 27 and highest 76 degrees C, a step at the time of each` (the form calls it readable); D14: a deck comes back; D15: `{0 0 {tsch.spice tsch_ase.log tsch_ase.runstate tsch_ase.spice} 7}`: Run is not refused, four files are written and the stand-in executable is started to run |
| U12b (ruling 1, the form's `OK`) | `asis`, display | the line under the entry and the status line do not hold the sentence |
| C1, C2 (ruling 2) | `asis`, both arms | C1: the last note is `campaign: it is set as a deck option, …` and none speaks of a schedule; C2 `{{} {} {} {} 0}` |
| D16, D17, D11, U7 (ruling 6) | `asis` (U7: display) | each sentence without the handle: `the tran analysis cannot read the schedule of 'Parameter vector': …`, `This tran analysis cannot read the schedule of …` |
| U11 (ruling 5) | `asis`, display | `{0 1 1 1 1}`: the old sentence, with its words about the options and a corner |

Controls, green on `asis` too: C3 (the note refuses nothing: a campaign with a ticked box is
refused for nothing one without is not) and, in what it asserts, F23 (a line that is too long
and has an odd count is refused for the odd count; it is red on `asis` only because the bound
it builds its line from is not there). The rows files: `/home/analog/gbs15/R15/Y3/asis_nogui.rows`,
`asis_disp.rows`, `mutb_nogui.rows`. The display run on `mutb` did not run: the guard held it
for the load of other sessions from 23:50:30 to 00:02:30, and I stopped my own waiting task
(by its task, not by a signal of mine). It would show U12b red a second way; U12b was seen
red on `asis`. The one command: `sh /home/analog/gbs15/R15/Y3/runmut.sh disp mutb`.

### What the staged build did with the longest lines (row P11, through ASE-L)

`note: P11 on …/stage/bin/ngspice: 498 pairs with an update step (1000 words behind tran):
status 0, time points 2495; 498 pairs with none (999 words): status 0, time points 2495; 497
pairs behind a start time, a largest step and uic (1000 words): status 0, time points 2489`,
each with the simulator's `Note: schedule of the temperature: <n> pairs, …` and no word of too
many arguments. So exactly 1000 words behind `tran` are taken, as the simulator's source
says, and the adapter's value is that bound and not one below it. The row does not ask the
simulator to refuse a longer line.

### Runs of the repair pass

All behind the guard, one process tree at a time (one list, `/home/analog/gbs15/R15/Y3/r1/list`,
run line by line by `r1/run.sh`; verdict lines in `r1/out`), every xschem through
`tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`,
`TMPDIR=/home/analog/t15/y`. On the copy as it stands at the end; no source or suite was
edited after the first of these runs.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_tran_temp_schedule_2334` (stock and staged) | PASS 85 (skip: `U1..U19`) | PASS 106 | PASS 106 |
| the same with `T2334_NGSPICE=none` (the stock one alone) | PASS 72 (skips: R, P, U) | PASS 93 (skips: R, P) | |
| `test_ase_accuracy_preset_2333` | PASS 82 | PASS 114 | PASS 114 |
| `test_ase_features_switch_2332` | PASS 85 | PASS 93 | PASS 93 |
| `test_startup_quiz` | PASS 810 | PASS 895 | PASS 895 |
| `test_ase_core` | PASS 698 | PASS 698 | |
| `test_ase_dialogs` | PASS 38 | PASS 408 | |
| `test_ase_trnoise_gui_1467` | PASS 19 | PASS 65 | |
| `test_ase_campaign_1462` (names `ase::campaign_notes`; registered without a display only) | PASS 177 | | |
| `test_ase_campaign_relative_include_1929` (names it) | PASS 34 | PASS 38 | |
| `test_ase_campaign_tick_needs_axis_1928` (names it) | PASS 3 | PASS 10 | |
| `test_ase_real_sim_1920` (names it) | PASS 89 | PASS 93 | |
| `test_ase_run_campaign_checks_1932` (names it) | PASS 5 | PASS 25 | |
| `test_ase_campaign_gui_1464` (names no proc I changed; its form shows the notes) | PASS 78 | PASS 164 | |

31 runs, all PASS. The suite's counts moved from 75 / 95 / 95 (63 / 83 with the stock one
alone) to 85 / 106 / 106 (72 / 93): N18 and N18b are no checks any more, and F21, F22, F23,
D13 to D17, C1, C2, C3, P11 and (display) U12b are new. `ase::campaign_notes` is the one
campaign proc that changed; the five other registered suites that name it are in the table,
each on the arms the lists hold it for.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15y`: hcases 585, dcases 572, both
end at `test_no_untitled_litter`, no duplicate, quiz complete (613 questions), 0 stray.
`info complete` of `src/ase.tcl`, `src/ase_window.tcl` and the suite: 1 each.

Not run: the whole regression (as the rules say); `test_issue_stamp`, `test_home_isolation`,
`test_registered_banner_1626` and `test_selflog_grep_guard` (the pass's list does not hold
them; no registration, launcher or log line changed; the stamp was checked by its script);
the look cards on a screen. Nothing turned in another suite in this pass.

### About the runs of the repair pass

- **Time.** First command `date`: 21:19:44. The edits, the suite's rows and the papers were
  written by 21:42, while the file `/home/analog/gbs15/R15/HOLD` stood (a whole regression of
  another tree); the runner was started at 21:35:50 and waited at the guard. The `HOLD` went
  at about 23:34; the first run started at 23:36:50 and the list ended at 23:49:40. The guard
  held those starts for 7560 s in all (7260 s behind the `HOLD`, then 120 s and 180 s for
  the load of other sessions), and the second look on the newer build for 12121 s more
  (below). Before the first run I checked the new procs and the new rows that
  need neither xschem nor a simulator in `tclsh` (`r1/pure.tcl`, `r1/pure2.tcl`,
  `r1/pure3.tcl`: the core file sourced with two stand-in procs): 8 of 8 as expected on the
  edited core, 7 of 8 red on the `asis` copy.
- **The staged build changed twice while this pass stood at the guard.** sha256
  `862d1f479a57f0dd…` at 21:35:35, before the first run (the file dated 16 December,
  20:30:26). The 31 runs of the table ran from 23:36:50 to 23:49:40. I took no sum right
  behind them; at 00:02:40 it was `1b8db8050d021ebf…`, the file dated 17 December 00:00:56,
  eleven minutes after the last of those runs. So I ran the suite again on the three arms,
  and its two neighbours with a display; the guard held that start for 12121 s (the load of
  other sessions), and the five runs ran from 03:25:06 to 03:26:28 on a build installed once
  more meanwhile: sha256 `6813ff39614c36e4…` behind the last of them, the file dated
  03:24:49. All five PASS with the counts of the table (85 / 106 / 106; 114; 93), and the
  note of row P11 is word for word the one above: 1000 words behind `tran` are taken, 2495
  and 2489 time points (`r1/out2`, `r1/n_*.log`). The answer of `--features` of the two newer
  builds I did not read by hand; the suite found `capability.tran-temp` at a level of 1 or
  more in the last one (its first note), or section P would have said `skip:`.
- **No start on a screen of the user's; no simulator by hand in this pass** (row P11 measured
  the bound through ASE-L, inside the suite).
- **`/tmp/Xschem.log*`** (listed, read only): two are newer than my start, `/tmp/Xschem.log.6`
  (22:12:51) and `.7` (22:30:27), both written while my runner stood at the guard; each is the
  action log of an xschem of another tree (its own `# launch:` line says so) and neither
  names my copy. I wrote, moved or deleted none.
- **Backup files** `*~.sch`, `*~.sym` in my copy: 0.
- **`/tmp/xschem_emergencysave_*`**: not listed and not touched.
- **Nothing was killed**; no run reached a `timeout`; the runner ended by its own `END` line.
  One background task of mine that stood at the guard (the display run on `mutb`) was stopped
  as a task while it slept there; no suite of it had started.
- **No build**: no C file changed.
- **`git status --porcelain`** at the end: the same 13 lines as at the end of the building
  pass (above); no new file in the tree. Changed in this pass: `src/ase.tcl`,
  `src/ase_window.tcl`, `tests/headless/test_ase_tran_temp_schedule_2334.tcl`,
  `doc/claude/specs/ase_l.md`, the issue file and this receipt.

## Second pass (17 December)

After the driver's rulings 16 and 17 (`/home/analog/gbs15/R15/rulings15_Y3.md`, added on 17
December; they are the driver's). First command `date`: 03:28:36. The copy stayed on
`541cd95f1`, uncommitted; no C file changed and nothing was built. The simulator of this pass
is the staged build installed at 03:24:49, sha256 `6813ff39614c36e4…`, before the first run
and behind the last. Its answer to `--features` states `limit.tran-words=none` (the suite's
note of row P12 reads it through issue 2332's code).

### What is built

**The bound follows the executable's own line.**

- `ase::backend::ngspice::command_words_max` takes the executable's answer (the shape of
  `ase::sim_features`) and answers from its line `limit.tran-words`: the word `none`, no
  bound (an empty answer); a whole number above 0, that number; anything else, the careful
  1000 as built before. It stays the one hook and the one constant.
- `ase::tsched_line_words` hands the answer to the hook; with none it reads what is kept
  about the program a run would start (`ase::preset_answer_kept`), and starts nothing.
- `ase::tsched_read`, `ase::tsched_says` and `ase::tsched_read_offences` gained that answer
  as their last argument, optional. `ase::tsched_read_offences` reads what is kept about the
  bench's executable where it has a bench and no answer (`ase::preset_answer_for <state>
  0`). `ase::tsched_refusals` and `ase::tsched_words` hand over the answer the door asked
  for; `ase::campaign_tsched_notes` reads the kept one.
- `ase::ui::chana_sched_say` hands the form's line the answer of the form's opening
  (`ase::ui::chana_features`).

So with an executable that says `none` nothing is refused for its length in the read-back
line, at `OK`, at the run's door, in the deck's own check or in the writer; with one that
states a number the sentence names that number; with one that states the schedule and no
such line everything is as the repair pass left it.

**The form against the simulator's table of numbers: measured, and the form is not
changed.** Below.

**The suite.** New rows F24 to F27, D18, D19, R3, P12, U20 to U22. F21 to F23 are turned onto
an explicit answer of an executable that states the schedule and no such line, and onto a
stand-in executable that gives that answer (in force and asked, for the two checks that read
what is kept): before, they read whatever executable the machine had in force. U12b reopens
the form where `OK` closed it, so that a form that takes too many pairs is that row's red and
no longer the section's (as the display run on `mutb` showed, below). P11's words say "the
careful bound".

**Rows that hold the bound of 1000 words, and what each stands on** (none of them asked the
installed build to drop or refuse a line, and none does):

| rows | stand on |
|---|---|
| F21, F22, F23 | turned in this pass: the answer `{capability.tran-temp 1}` handed to the reader, and the stand-in `f_cap` in force |
| D13, D14, D15 | the stand-in `d_cap` (it states the schedule and no line about the length): as they were |
| U12b | the stand-in `u_cap`: as it was |
| P11 | the installed build: it runs the most pairs the careful bound allows (498 and 497), which every build that states the schedule takes; it asks for no refusal |

What the installed build says of its own line is rows P12 (it says `none`: one pair more
passes the form, gives a deck and runs) and, by stand-ins that answer `--features` as issue
2332's suite makes one, D18 and U20 (`none`) and D19 and U21 (a number, 40). P12 says `skip:`
on a build that does not say `none`, so the suite reads the same on the next build.

### The form against the simulator's table of numbers

Measured by the closing read (`/home/analog/gbs15/R15/Yv/r5/probes/num5.tcl`, its table
`probes/num5/out.txt`): 145 spellings, the 52 of the suite's table among them, each as a
temperature, as a time and as a POSITIVE update step on a `tran` line of a command block, the
road ASE-L writes; the text as written, and the step read back from the simulator's own
`Note: schedule of the temperature: … updated every <h> s`; 435 runs of the simulator. And
by row R3 of the suite on every run, for the 52: as a temperature (one pair: a list that
reads is RUN, and the simulator says its `Note: schedule of the temperature: 1 pair, lowest
<v> and highest <v> …`), as a time (twice in one list: a number is refused for `times that
are not rising: <t> s stands behind <t> s`, which prints the value) and as the update step
behind three values, which shows "a number or none" and not which number (a number is
refused for the odd count, a text that is none for itself). Typed into the form: row U22
types every one into the entry of the real form and reads the line under it; row F27 asks
the reader the form calls.

My own by-hand deck of the second pass (`/home/analog/gbs15/R15/Y3/r2/num.cir`, `num2.cir`)
is NOT a measurement of the step: its generator (`r2/mknum.tcl`) made the step's text with
`expr`, which gave back a number where the text looked like one, so the deck held
`param_step=-1000.0` where the table said `-1e3`. Its temperature and time lines hold the
text as written. `num2.cir` writes the step as written, behind three values: "a number or
none". The step's column of the table below is the closing read's. As the update step the
simulator reads 12 of the 14 spellings of the fourth row: `0,27` and `5u-40` it refuses
there (`unknown parameter on .tran`); in the pairs each is read as two values.

| | spellings | the form | the simulator |
|---|---|---|---|
| read by both, as the same number | `-40` `+85` `1e3` `1e-3` `1e+3` `1E3` `2.5k` `1ms` `.5` `+.5` `1meg` `1MEG` `1mil` `1t` `1g` `1a` `1f` `1e3k` | reads | reads; the 18 temperatures were run |
| the form of a number and not the size | `1e999` | `param_vec has a value that is not finite: …` | the same sentence |
| refused by both | `1e` `1e+` `1e-` `1d` `1d-3` `0x55` `1..2` `abc` `4k7` `1k5` `1m3` `1u5` `1e5.2` `.` `--1` `+-1` `1_000` `1E` `1D` | `cannot read '…' as a number for 'Parameter vector'` | `param_vec has a value that is no number: <value>, value <n>, …` |
| refused by the form, read by the simulator | `85.` `5.` `1.e3` (a point with no figure behind it); `1d3` `1D3` (an exponent written with `d`); `85C` `27c` `27degC` `1x` `1ex` `1dx` `1e3e` (a letter behind the number that is no scale factor); `0,27` (a comma between two values); `5u-40` (a sign that begins the next value) | refuses | reads (85, 5, 1000; 1000; 85, 27, 27, 1, 1, 1, 1000; two values; two values) |
| passed by the form, refused by the simulator | none | | |

So the form is the stricter reader, as ruled, and it was not changed: the one case that asks
for a change (the form passes, the simulator refuses) does not occur among the 52. The
suite's note of row R3 says the three counts on every run (19 the same, 19 refused by both,
14 where the form is the stricter).

One thing seen beside it, not this item's: the simulator's front end puts every word of a
line into small letters before the analysis reads it (`27degC` is blamed as `27degc`).

### Confirm cards of the second pass

**S1. A line of noughts, a sign, a fraction or another word in `limit.tran-words` counts as
no such line.**
Asked (ruling 16): a value that is neither `none` nor a whole number counts as "no such key".
Chosen: `0` and `000` too (a bound of no word at all would refuse every schedule), and the
word `none` only in small letters, as the executable writes it. The number is read as text
(digits, leading noughts off), never by `expr`.
The other option: `0` as a number, which refuses every schedule with "at most 0 fit".
To undo: the `if {$v ne {}}` in `ase::backend::ngspice::command_words_max`; row F24 holds
each case.

**S2. Which answer the reader takes when it is handed none.**
Asked: "from the answer issue 2332's code already keeps".
Chosen: the form's line takes the answer of the form's opening; `OK`, the run's door and a
campaign's note take what is kept about the bench's executable; the deck's check and the
writer take the answer the door asked for; a caller with no bench (the form of a transient
that is switched off, the Analyses list's summary) takes what is kept about the program a
run would start. Where nothing is kept (the executable did not answer in time) the careful
bound holds. (Both halves changed in the last pass, below: the form's line takes what is
kept about the bench's executable, as `OK` does, and where nothing is kept the length is not
judged.)
The other option: ask the executable from the reader. It would start a program at a key
press; rows U18 and Q4 hold that nothing does.
To undo: the two `catch {set f …}` lines, in `ase::tsched_line_words` and
`ase::tsched_read_offences`.

**S3. With no bound the Analyses list and the campaign's note read a long schedule as any
other.**
Chosen: nothing more is said for a schedule past 1000 words on an executable that says
`none`: the read-back line says `499 pairs, …` and the Analyses list `+ param=temp (499
pairs)`. The other option: a warning that an earlier build would drop the line. Not built:
the bench runs on the executable it names.
To undo: nothing was added.

### Rows seen red first

On share folders (`XSCHEM_SHAREDIR`), the new suite text on each:

| folder | what it is |
|---|---|
| `asis2` | the two Tcl files as they stood at the start of this pass (`cmp` equal to the copy then) |
| `mutc` | the copy as it stands at the end, but the adapter answers the careful bound for every executable (the two tests of the line `limit.tran-words` in `ase::backend::ngspice::command_words_max` are off): the behaviour of before under the calls of now |

| rows | seen red in | the red line |
|---|---|---|
| P12 (on the installed build 499 pairs pass the form, a deck comes back, the transient runs) | `mutc` `--nogui` and display; `asis2` both | on `mutc`: the form says `param_vec has too many pairs, 499: at most 498 fit … (the simulator takes at most 1000 words behind tran)` and the bench is refused |
| F24, F25, F26 (the adapter's answer; a number; none) | `mutc` both, `asis2` both | F26 on `mutc`: 499 and 1200 pairs are `too many pairs … at most 498 fit` under an answer that says `none` |
| D18, U20 (a stand-in that says `none`) | `mutc` (U20: display), `asis2` | D18: the form's check and the run's door refuse 499 pairs; U20: `OK` leaves the form open with that sentence and stores nothing |
| D19, U21 (a stand-in that states 40) | `mutc` (U21: display), `asis2` | D19 on `asis2`: a deck comes back for 19 pairs; U21: the form reads `19 pairs, …` and `OK` closes it |

Green on `mutc`, as they must be (the careful bound holds there as here): F21, F22, F23, D13,
D14, D15, P11, U12b. On `asis2` those eight are red for another reason than their own: the
adapter's proc and the reader took no answer then, so the suite's calls with one raise
(`wrong # args`). F27, R3 and U22 (the table of spellings) are green on both folders, and
must be: the form's reader of a number was not changed. Rows files:
`/home/analog/gbs15/R15/Y3/asis2_nogui.rows`, `asis2_disp.rows`, `mutc_nogui.rows`,
`mutc_disp.rows`.

### The run that could not be made in the repair pass

`sh /home/analog/gbs15/R15/Y3/runmut.sh disp mutb`, made at 03:31 before any edit of this
pass (the suite and the folder as the repair pass left them): 95 ok, 4 red: F22, D14, D15,
and U0, "section U ran to the end": with the length test off the form's `OK` took 499 pairs
and closed the form, and the next step of row U12b met no entry
(`invalid command name ".ase4.chana.form.param_vec"`), so the section stopped behind U12.
That is U12b's red, shown as the section's. U12b opens the form again now where `OK` closed
it, so the same fault is that one row's red (`/home/analog/gbs15/R15/Y3/mutb_disp.rows`).

### Runs of the second pass

All behind the guard, one process tree at a time, every xschem through
`tests/headless/run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`,
`TMPDIR=/home/analog/t15/y`; on the copy as it stands at the end (the suite's seven runs were
made again after its last edit; no source or suite was edited after 03:42:25). The simulator:
`/home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice`, sha256 `6813ff39614c36e4…`
at 03:40:04 before the first run and at 03:47:14 behind the last of the table.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_tran_temp_schedule_2334` (stock and staged) | PASS 93 (skip: `U1..U19`) | PASS 117 | PASS 117 |
| the same with `T2334_NGSPICE=none` (the stock one alone) | PASS 78 (skips: R, P, U) | PASS 102 (skips: R, P) | |
| `test_ase_features_switch_2332` | PASS 85 | PASS 93 | PASS 93 |
| `test_ase_accuracy_preset_2333` | PASS 82 | PASS 114 | PASS 114 |
| `test_ase_core` | PASS 698 | PASS 698 | |

13 runs, all PASS (verdict lines: `/home/analog/gbs15/R15/Y3/r2/out`, `r2/out2`). The
suite's counts moved from 85 / 106 / 106 (72 / 93) to 93 / 117 / 117 (78 / 102): F24 to F27,
D18, D19, R3, P12 and (display) U20, U21, U22 are new.
`test_startup_quiz` was not run: the bank did not move (`cmp` equal to the snapshot of the
repair pass); its question names no bound.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15y`: hcases 585, dcases 572, no
duplicate, quiz complete (613 questions), 0 stray. `info complete` of the two Tcl files and
the suite: 1 each.

What the suite's notes said on that build (`r2/f_test_ase_tran_temp_schedule_2334_nogui.log.rows`):
P12: `says of the words of its tran line: none`; `499 pairs with an update step (1002 words
behind tran): status 0, time points 2500`. P11: 2495, 2495 and 2489 time points, as before.
R3: 19 the same, 19 refused by both, 14 where the form is the stricter.

No row of another suite quotes a sentence this pass changed; none was turned.

### About the runs of the second pass

- **Time.** First command `date`: 03:28:36; the last run ended at 03:48:28. The guard held my
  starts for 61 s in all (the load of other sessions, before the first run).
- **By hand**: two runs of the staged build for the table of spellings, each behind the
  guard with `env -u DISPLAY`, its input from `/dev/null`, a `timeout 60` and `HOME` pointed
  at a folder of mine with an empty `.spiceinit` (`/home/analog/t15/y/h`, removed at the end
  by its whole path). A first try of that deck reached its `timeout` (status 124): I had
  written the spelling `1a` as the update step of a transient that then ran, 1e-18 s a step;
  the deck that stands asks for the step behind a list of three values, which runs nothing.
  Nothing was killed by me.
- **`/tmp/Xschem.log*`**: none written, moved or deleted by me. **Backup files** `*~.sch`,
  `*~.sym` in my copy: 0. **`/tmp/xschem_emergencysave_*`**: not listed and not touched.
- **TMPDIR** `/home/analog/t15/y`: empty at the end.
- **`git status --porcelain`**: the same 13 lines; changed in this pass: `src/ase.tcl`,
  `src/ase_window.tcl`, the suite, `doc/claude/specs/ase_l.md`, the issue file and this
  receipt.

### Gaps I know of (second pass)

- **Where nothing is kept about the executable** (it did not answer in time, or nobody has
  asked yet) the careful bound held in the second pass, so a schedule past 1000 words was
  called too long with the sentence about 1000 words, though the executable may have no
  bound. Changed in the last pass (below): the length is not judged there; rows F28, F29,
  N19, N20 and U25 hold it.
- **`OK` of a transient that is switched off** reads what is kept about the program a run
  would start, not about the session's own choice of a simulator (that check has no bench).
  The two differ only while a session has chosen another executable than the one in force.
- **The update step's value** is held against the simulator as "a number or none" (behind
  three values, so that nothing runs); its value is held through the same spelling as a time
  and as a temperature. The simulator's paper says one reader reads all three.
- **The 52 spellings are my choice**: every row of the simulator's table (section 4.1 of its
  paper), the ones it names beside it, the three of the second reading, and neighbours of
  each. Texts that the simulator's front end would take apart before the analysis reads them
  (a `;`, a `$`, a backquote) are not among them; the form refuses every one of those (row
  D8).
- **Not run**: the whole regression; `test_startup_quiz` (the bank did not move); the fence
  suites; the look cards on a screen.

### Findings (second pass)

#### F10 LOW, the suite's own: a form that wrongly took too many pairs stopped section U

The display run on `mutb` (above). Row U12b reopens the form now.

### What the driver must decide (second pass)

1. **Card S1**: a `limit.tran-words` of `0`, and the word `none` in other letters, count as
   no such line (the careful 1000).
2. **Card S2**: which answer each place reads; where nothing is kept, the careful bound
   (replaced in the last pass, below).
3. **Open 8 of the issue** now carries the measured table: 14 spellings the simulator reads
   and the form refuses; none the other way round. It is the user's, on the page.

## Last pass (17 December)

Begun at 04:22:31 by `date`. It builds rulings 18 to 24 of
`/home/analog/gbs15/R15/rulings15_Y3.md` (the driver's) on the closing read
`/home/analog/gbs15/driver/verify15_Y3c.md`. Probes, logs and row files of this pass are in
`/home/analog/gbs15/R15/Y3/r3/` and beside it (`asis3`, `me`, `mf`).

### What is built

**The careful bound is said only of an executable known to state the schedule (ruling 20).**
`ase::backend::ngspice::command_words_max`: the careful 1000 words only under an answer that
states `capability.tran-temp` and no length (`ase::feature_is`, in its positive spelling);
under every other answer (nothing asked, no answer in time, no program, an answer without the
schedule, an empty answer) it names no bound. A number or the word `none` that an answer
states is taken as before. Nothing else was needed: with no bound `ase::tsched_line_words`
gives nothing to compare, so the form's line and the form's check (`ase::tsched_read`,
`ase::tsched_read_offences`) say nothing of the length; the run's door and the deck's door
ask (`ase::preset_answer_run`), with no answer in time `ase::tsched_feature_offences` gives
their one reason, and `ase::tsched_words` writes no line under an answer that does not state
the schedule (it did so before; row N19 now holds it for a long schedule). Measured (rows
N19, N20), a bench of 600 pairs:

- an executable that never answers in time: the line a form shows reads `600 pairs, lowest
  27 and highest 76 degrees C, a step at the time of each`; the form's check has no offence
  and starts nothing; Run raises `ase: the tran analysis (tran1) changes temp during the run
  (Dynamic Parameter), and <exe> did not say what it has this time (no answer in time): press
  Run again`, that one clause, and writes nothing; the deck's door gives the same clause with
  `do it again; nothing was rendered`; the writer raises under `{known 0 why deadline}`,
  `{known 0 why notasked}` and an empty answer;
- an executable that is late once and answers at the door's second ask: before the door
  nothing is said of a length; the deck's door then refuses with `param_vec has too many
  pairs, 600: at most 498 fit on the line of this analysis (the simulator takes at most 1000
  words behind tran)` and renders nothing; the line a form shows says the same from then on.

**The line under the entry asks what `OK` asks (ruling 19, built).**
`ase::ui::chana_sched_say` hands `ase::tsched_says` the answer that is kept about the
executable a run of the session's bench would start now (`ase::preset_answer_for <state>
0`), in place of the answer of the form's opening. It starts no program: row U23 counts the
starts of the stand-in at the key (none), and row U18 holds as before that typing starts
nothing where no answer is kept. Measured (rows U23, U24): the form opened under a stand-in
that states `limit.tran-words=40`, 19 pairs typed (`too many pairs, 19: at most 18 fit …`),
then a stand-in that says `none` put in force and asked: at the next key the line reads `19
pairs, …`, and `OK` closes the form and stores them. The other way round the line refuses at
the next key in the sentence `OK` refuses with, and the form stays. The box's greyed state
and the reason under the box stay those of the form's opening, and the Analyses list is not
drawn again at a change of simulator: both are a sentence in the issue's Limits.

**Papers (rulings 18, 21, 22, 24).**

- The finding numbered F9 of the second pass was FALSE and is gone from this receipt in its
  three places (the second half of the paragraph beside the table, the finding, the point for
  the driver). My generator `r2/mknum.tcl` made the step's text with `expr`, which gives
  back a number where the text looks like one; the simulator never saw `-1e3`. The paragraph
  "Measured …" above now names the closing read's table (145 spellings, the step as written
  and read back from the simulator's own note) and says what my own deck was and was not.
- Issue file: the table under "More pairs than the line can hold" has a row for nothing
  kept; the Limit about the length says that the length is then not judged; "The form is
  the stricter reader of a number" names the closing read's measurement and says that as the
  update step the simulator reads 12 of the 14; Open 8 says so too; five new Limits (a stated
  limit too small for one pair; an answer whose limit line is not believed as a whole; typing
  from some ten thousand pairs on; the Campaign form's two notes below the fold at 768
  lines; the Analyses list and the box at a change of simulator). The stamp is as it was
  (`open=8`).
- Spec (`doc/claude/specs/ase_l.md`, the section of this issue): which answer the form's
  line reads, and what the adapter names where nothing is known.
- `doc/claude/TEST_LESSONS.md`: one entry, a probe that makes its text with `expr` tests a
  number and not the text.
- Look cards L1 step 2, L2 and L3 step 1 above, as the closing read corrects them; each was
  driven once off screen (below).
- Source comments: the header of `ase::backend::ngspice::command_words_max`, of
  `ase::tsched_line_words`, of `ase::ui::chana_sched_say`, and the last paragraph of the
  header above `ase::ui::chana_sched_field` in `src/ase_window.tcl`.

### Card S2 as it now stands

**S2. Which answer the reader takes when it is handed none.**
Chosen: the line under the entry, `OK`, the run's door and a campaign's note take what is
kept about the executable a run of the bench would start (the session's own choice of a
simulator applied, `ase::preset_answer_for <state> 0`); the deck's check and the writer take
the answer the door asked for; a caller with no bench (the form of a transient that is
switched off, the Analyses list's summary) takes what is kept about the program a run would
start (`ase::preset_answer_kept`). None of them starts a program. Where nothing is kept the
length is NOT judged: the sentence about 1000 words is said only of an executable that is
known to state the schedule and no length. The doors ask; with no answer in time they say
that one reason and no deck is written, with an answer they judge the length by it.
The other options: the careful bound where nothing is kept (it says "at most 1000 words" of
an executable that may have no bound); the form's line asking the executable (a program
started at a key).
To undo: the last two lines of `ase::backend::ngspice::command_words_max`, and the one read
in `ase::ui::chana_sched_say`.

### Rows turned, and rows that are new

Turned:

- **F24**: its three cases of an answer that is not believed (`{known 0 why noexe}`, an
  empty answer, no answer) held the careful bound; they are gone from F24 and stand in the
  new F28, where each names no bound. F24's name lost "an answer that is not believed, no
  answer".
- **R3**: its name and its note say what its deck shows: the same number as a temperature
  and as a time, and "a number or none" as the update step. Its expectations are as they
  were.
- **The skip line of section U** names `U1..U25`.

New: F28 (the adapter under six answers that do not state the schedule, and a number such an
answer states), F29 (600 pairs under such answers, against the same pairs under an answer
that states the schedule and no length), D20 (ruling 23: a bench whose own simulator is
another than the one in force, both asked, and the same with the two changed over; it costs
no fixture file, the bench is a state in memory with `ase::sim_choice_set`), N19, N20, U23,
U24, U25 (600 pairs in the real form under an executable whose answer is not kept: the line
reads them, `OK` stores every pair, nothing is started).

### Rows seen red first

On the copy as it stood at the start of this pass (share folder `asis3`: the two Tcl files
as the second pass left them), the new suite text:

| run | ok | red |
|---|---|---|
| `runmut.sh nogui asis3` | 94 | F28, F29, N19, N20 |
| `runmut.sh disp asis3` | 118 | F28, F29, N19, N20, U23, U24, U25 |

D20 is a fence and was green there (both reads existed). It was seen red by one line each
(share folders `me`, `mf`, the arm without a display):

| the one line | red |
|---|---|
| `ase::tsched_line_words` no longer reads `ase::preset_answer_kept` itself (`me`) | D20, F22, N20 |
| `ase::tsched_read_offences` no longer reads `ase::preset_answer_for <state> 0` (`mf`) | D20 |

Row files: `/home/analog/gbs15/R15/Y3/asis3_nogui.rows`, `asis3_disp.rows`,
`me_nogui.rows`, `mf_nogui.rows`. The first three rows of this pass were also run in `tclsh`
alone before any xschem (`r3/pure6.tcl`: F28 and F29 red on `asis3`, green on the copy).
My own row U25 was red once on the cured copy for a reason of its own (the row before it
leaves an update step stored, so the line read "updated every 1e-06 s"); it sets the rows
afresh now.

### The corrected look-card steps, each driven once off screen

`/home/analog/gbs15/R15/Y3/r3/look8.tcl`, through `tests/headless/gated_xschem.sh` on a
private display of 1366x768 with openbox; its lines are `r3/look8.out`. The session window
is the real one, on a scratch bench (an empty sheet; the run uses a hand-written netlist of
a current source and a resistor, as section P of the suite does); buttons and menus by
pointer events and menu picks, the name and the program typed with keys, the pairs pasted
and one key.

- **L1 step 2**: the strip's button reads `OP,TR`; a click on it opens the form `Choose
  Analyses` with the radio button `tran`, and under `tran` the box `Dynamic Parameter`;
  Analyses > `Choose…` opens the same form.
- **L3 step 1**: Setup > `Simulators…`, `Add…` opens `Add Simulator`; the name `stock` and
  the program `/usr/bin/ngspice` typed, `OK`; `Use this one:` then offers `stock`; picked,
  the window says `The simulator named stock is the one that will be used, and
  /usr/bin/ngspice is the program that will start.` Analyses > `Choose…`, `tran`: the box is
  greyed and the line under it is `Dynamic Parameter: /usr/bin/ngspice gives no readable
  answer when asked what it has (an older build has no switch for that), so this is not
  offered with it. …`. The build that has the feature was then added and picked in the same
  box (L3 step 2's "the same box").
- **L2**: with the installed build (sha256 `6813ff39614c36e4`) picked: 600 pairs pasted, the
  line reads `600 pairs, lowest 27 and highest 76 degrees C, a step at the time of each`;
  `OK` closes the form and stores 600 pairs; the Analyses list shows `tran 10u 3m  +
  param=temp (600 pairs)`; the run ends with status 0, one result file, and the simulator's
  `Note: schedule of the temperature: 600 pairs, lowest 27 and highest 76 degrees C, a step
  at the time of each`. With a stand-in that states the schedule and no length added and
  picked: 499 pairs give `param_vec has too many pairs, 499: at most 498 fit on the line of
  this analysis (the simulator takes at most 1000 words behind tran)` under the entry and in
  the form's status line at `OK`, the form stays; 498 pairs read.

No background error in the drive.

### Runs of the last pass

All behind the guard (it let every run through at once: no wait), one process tree at a
time, `env -u DISPLAY AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t15/y`, through
`tests/headless/run_suites.sh`. The staged build
`/home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice`: sha256 `6813ff39614c36e4`
before the first run and after the last (installed 17 December 03:24:49). Every run below was
made twice, at 04:36 to 04:39 and again at 04:41 to 04:45 after the last edit of a comment
in `src/ase_window.tcl` (04:38:24); the figures are the same both times, and those of the second round
are the copy as it stands.

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_ase_tran_temp_schedule_2334` | PASS 98 (skip `U1..U25`) | PASS 125 | PASS 125 |
| the same with `T2334_NGSPICE=none` (stock alone) | PASS 83 (skips U, R, P) | PASS 110 (skips R, P) | |
| `test_ase_features_switch_2332` | PASS 85 | PASS 93 | PASS 93 |
| `test_ase_accuracy_preset_2333` | PASS 82 | PASS 114 | PASS 114 |
| `test_ase_core` | PASS 698 | PASS 698 | |

- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15y`: hcases 585, dcases 572,
  last `test_no_untitled_litter`, no duplicate, the quiz bank complete, no stray entry.
- `test_startup_quiz` was not run: `src/startup_quiz_bank.tcl` is byte for byte the one of
  the snapshot `/home/analog/gbs15/R15/snap_Y3_3` (`cmp`).
- `info complete`: 1 for `src/ase.tcl`, `src/ase_window.tcl` and the suite.
- The verdict lines are `/home/analog/gbs15/R15/Y3/r3/out`; the logs and row files beside it
  (`h_*`, `hstock_*` the second round, `g_*`, `stock_*` the first).
- At the end (04:46 by `date`; 24 minutes of my own work, no guard wait): `TMPDIR`
  `/home/analog/t15/y` empty; the suites' scratch folder `tests/headless/.scratch` empty; no
  `*~.sch` or `*~.sym` in the copy; `git status --porcelain` the same 13 lines (changed in
  this pass: `src/ase.tcl`, `src/ase_window.tcl`, the suite, the spec, the issue file,
  `doc/claude/TEST_LESSONS.md` and this receipt); the newest `/tmp/Xschem.log*` are another
  tree's of 16 December; nothing of mine running. Nothing was committed.

### Gaps I know of (last pass)

- **The look drive stands on a scratch bench**, not on the tree's bandgap bench with the
  user's start line; the run of L2 is `ase::run_deck` on the session's state, not Simulation
  > `Netlist and Run`. L1 step 1 (the lists of the `Load State` dialog) was not driven. The
  600 pairs were pasted, not typed key by key.
- **D20 was not seen red on the copy as it stood**: both reads existed there. It is red
  under each of the two one-line changes.
- **N20's last element** rests on the door's second answer being kept (issue 2332's rule).
- **A number that an answer without the schedule states** is still taken as the bound (row
  F28's last case): the box is not offered with such an executable, so only a stored tick
  meets it, and the door refuses that bench for the feature first.
- **Not run**: the whole regression; `test_startup_quiz`; `test_ase_dialogs`,
  `test_ase_trnoise_gui_1467` and the campaign suites of the repair pass (no line of theirs
  was touched: this pass changed the bodies of two procs).

### Findings (last pass)

#### F11 LOW, mine: the second pass's finding F9 was false

Withdrawn above. Cause: `expr` in a probe's generator. The lesson is in
`doc/claude/TEST_LESSONS.md`.

### What the driver must decide (last pass)

1. **Card S2 as it now stands** (rulings 19 and 20 as built): the careful bound also is not
   said of an executable KNOWN not to state the schedule (the stock one with a stored tick
   and a long schedule): the door's one sentence there is the feature's.
2. **A number stated by an answer without the schedule** is taken as stated (Gaps).
3. **L2's sentence says "typed"**; my drive pasted the 600 pairs, as the card's own first
   sentence asks. The closing read typed them.
