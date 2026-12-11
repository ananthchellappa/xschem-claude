# R12-J: ASE-L's forms and boxes (issues 2183, 2184, 2185, 2186)

Item J of the twelfth round. Copy `/home/analog/g12j` (a linked worktree at `5482231da`), nothing
committed. Probes, logs and the rehearsal: `/home/analog/gbs15/R12/J/`. Started 06:57:56 on
11 December 2026 (`date`); this receipt written from 07:40.

## Procs changed or added (full names)

`src/ase_window.tcl`
- CHANGED: `ase::ui::tip_show`, `ase::ui::rsel_tip_show` (issue 2183);
  `ase::ui::bus_save_cell`, `ase::ui::bus_saves_say`, `ase::ui::populate` (ONE token: the cell
  of the Measures table is asked of `ase::ui::bus_save_cell`) (issue 2184);
  `ase::ui::chana_ok` (its argument list is now `{key {judge 0}}`; a block at its top and one
  before its write) (issue 2185); `ase::ui::load_state_ok`, `ase::ui::confirm_safe_default`
  (issue 2186).
- ADDED: `ase::ui::tip_wrapped` (2183); `ase::ui::chana_changed`, `ase::ui::chana_ok_others`
  (2185).
- COMMENTS ONLY (they named the rule issue 2185 replaces): inside `ase::ui::choose_analyses`,
  the header over `ase::ui::chana_cache_clear`, the header of `ase::ui::chana_commit_vals`,
  the header of `ase::ui::confirm_safe_default`.

`src/ase.tcl`
- ADDED, after `ase::bus_save_why`: `ase::output_bracket_device`, `ase::bracket_save_rows`,
  `ase::bracket_save_why` (2184). No proc of `src/ase.tcl` is changed.

THE REPAIR PASS of 11 December (rulings `rulings12_J1.md`), on top of the above:
`src/ase_window.tcl`
- CHANGED: `ase::ui::chana_ok` (one line at its top: a form out of date writes nothing);
  `ase::ui::choose_analyses` (two lines after `ase::ui::chana_cache_clear $key`: the
  comparand is taken, the sentence is lifted); `ase::ui::chana_cancel` (one line: the
  comparand goes with the form); `ase::ui::chana_changed` (one condition: a type the bench
  does not hold, left unticked, is no change); `ase::ui::tip_wrapped` (one line: a tab of a
  wrapped line is a blank).
- CHANGED, procs that are NOT of my first receipt, a line or two each: `ase::ui::chana_x_ok`
  (the form's `Options…`) and `ase::ui::setup_ok` (the table of an analysis's ports): two
  lines round their `ase::session_update` (the form's own write takes the comparand again
  when the form was good until then); `ase::ui::do_load_state_from` (ONE line after
  `ase::ui::camp_said_done`: `catch {ase::ui::chana_bench_gone $key}`);
  `ase::ui::delete_selection` (ONE line after its `ase::ui::populate`: the same for the pane
  `ana`).
- ADDED, before `ase::ui::chana_cancel`: `ase::ui::chana_bench`, `ase::ui::chana_bench_mark`,
  `ase::ui::chana_bench_moved`, `ase::ui::chana_stale_why`, `ase::ui::chana_stale_close`,
  `ase::ui::chana_stale_lift`, `ase::ui::chana_bench_gone`.
`src/ase.tcl`
- CHANGED: `ase::output_bracket_device` (its two patterns: a device's name is its levels).
`src/startup_quiz_bank.tcl`: one entry added, `choose-analyses-out-of-date-writes-nothing`,
after `choose-analyses-ok-applies-all-changed`.

THE LAST PASS of 11 December (rulings `rulings12_Jc.md`), on top of both:
`src/ase_window.tcl`, CHANGED: `ase::ui::chana_stale_close` (a run's status word is kept);
`ase::ui::chana_changed` (changed is "ticked, or a value typed"); `ase::ui::tip_wrapped`
(the tab's line moved before the first measure); `ase::ui::chana_x_ok` and
`ase::ui::setup_ok` (their two lines are now: the check of a form out of date after the
proc's first guard, and the comparand taken again after the write);
`ase::ui::do_load_state_from` (one line more, before the line of the repair pass: `catch
{ase::ui::chana_stale_lift $key}`); `ase::ui::delete_selection` (the same call inside the
repair pass's own line); and one proc NEW to the diff, `ase::ui::toggle_flag` (ONE line at
its end: `if {$skey eq {analyses}} { catch {ase::ui::chana_stale_lift $key} }`). No proc
added, none of `src/ase.tcl` or of the bank changed.

No C function is changed. `balloon_show` (`src/xschem.tcl`) is NOT changed.

`src/startup_quiz_bank.tcl`: five entries added in one block after
`bus-instance-device-current-says-it`; one sentence corrected in the `why` of
`results-delete-box-over-dialog` and of `results-boxes-start-on-cancel`.

## Cards

| card | chosen | issue | built |
|---|---|---|---|
| `the-tip-over-the-save-options-cell-is-one-line-wider-than-the-screen` | `repair` | 2183 | yes |
| `other-things-under-an-instance-of-a-bus-hold-nothing-and-are-not-told` | `say` | 2184 | yes; the row is named with its tab (CONFIRM card 1) |
| `choose-analyses-applies-at-ok-only-the-analysis-shown` | `build` | 2185 | yes; what a refused change does is OPEN card 1 |
| `the-box-discard-unsaved-edits-and-load-starts-on-ok-and-one-return-drops-the-sessions-edits` | `cancel` | 2186 | yes |
| `return-with-the-keyboard-on-ok-after-a-tab-cancels-in-the-boxes-that-start-on-cancel` | `ok-on-ok` | 2186 | yes, in all four boxes |

All four reserved numbers are used. `NUMBERING.md` is not edited.

## What is built

### 2183: the tip

Saw: the tip over a Saves row's `Save Options` cell was one line, `2531x24+0+381` on
1920x1080 (measured on the code before: row J2183-U1). Cause: `ase::ui::tip_show` handed the
whole text to `balloon_show`, whose label has no wrap width.
Now: `ase::ui::tip_wrapped` answers the text with line ends put in at blanks so that no line
is wider than the screen less a margin, measured in the balloon's font; a text that fits is
answered as it is; a word wider than the room (a path) is cut where the room ends.
`ase::ui::tip_show` and the sibling door `ase::ui::rsel_tip_show` (the Results dialogs' path
tip) hand the balloon that text. Measured: `1795x44+0+361` at 1920x1080 and `1327x44+0+361`
at 1366x768, 2 lines, inside the screen, clear of the pointer. A short tip: the same text,
the same size, the same place (row J2183-U2, green before and after).
`balloon_show` was left alone on purpose: row FZ17 of `test_rdw_window_1245` hands it a tip
wider than the screen and pins the clamp to 0.

### 2184: the sentence

Saw: rows `@m.xb[1].m1[gm]`, `@m.xb[1].m1[vth]`, `@m9[1][id]`, `i(@m9[1][id])`,
`@m9[0][gm]` with their Save ticked hold nothing and nothing said so. Measured first what
the product does with them (`/home/analog/gbs15/R12/J/logs/p1.log`): four of the five are
rows of the MEASURES tab (the Saves tab refuses them: `... is not a save -- add it under
Measures`), are no plain signal (`ase::output_is_signal` takes no bracket in a device's
name), and get NO save line at all; `i(@m9[1][id])` is a row of the Saves tab and is written
as typed. Asked both simulators on a deck with a save line for each value (row J2184-P7:
`/usr/bin/ngspice` 45.2 and `/home/analog/gbs15/R9/simbin/ngspice` 54): the results hold the
four values under names of their own and none of the four with a bracket.
Now: `ase::output_bracket_device` names such a row (not the row issue 2129 tells);
`ase::bracket_save_why` is the sentence (the card's words; the row named with its tab);
`ase::ui::bus_saves_say` says it by issue 2129's rule and in its record (once per row; at a
click on Save, at Netlist > Recreate, at a run's start); `ase::ui::bus_save_cell` puts it in
the row's `Save Options` cell, now for the Measures table too (`ase::ui::populate`).

### 2185: Choose Analyses

Saw (measured on the code before, row J2185-C1 and the rehearsal's F1): `op` and `ac`
unticked in one opening, `OK`: `op=1 ac=0 tran=1`. Cause: `ase::ui::chana_ok` wrote the row
of the analysis shown only (a rule kept on purpose since issue 1445: "no hidden multi-type
writes"), while the form's memory (`dlg(<key>,anedit,<row>)`) showed the other change as
made.
Now: `ase::ui::chana_ok` first asks `ase::ui::chana_ok_others`: for every other analysis
changed in the opening (`ase::ui::chana_changed`: its memory holds something typed or
ticked, or its noise table differs from the stored one) the form is put on it
(`ase::ui::chana_show`, which keeps what stands in the form now) and the SAME body judges it
(`judge` 1) and answers the row it would store, writing nothing. One refused: the `OK` ends,
the form stays on that analysis with its sentence, nothing is written. All accepted: the
form is back on the analysis that was shown, that one is judged as before, and all rows are
written in ONE `ase::session_update`. With nothing changed elsewhere the path is the old one,
statement for statement.
Why this shape: the body of `ase::ui::chana_ok` reads the live widgets (the values a form
supplies, the folded `Advanced` fields, the sweep's name, the noise table); judging another
analysis through the same body with its form standing gives exactly what `OK` would have
written had it been the one shown. A second body working from the memory alone would differ
on the values a form supplies itself.

### 2186: the boxes

Saw (rows J2186-L1, D1, R1, S1 on the code before): the Load State box came up with the
keyboard on `OK` and one Return loaded (`{1 1 1 proceed 1 1 0 0}`); in the three boxes that
start on `Cancel`, Tab then Return cancelled. Cause: `ase::ui::load_state_ok` did not ask for
`ase::ui::confirm_safe_default`; that proc bound Return on the box to "cancel" and nothing
on `OK`.
Now: `ase::ui::load_state_ok` asks for it, as `ase::ui::save_state_ok`, `ase::ui::rsave_ok`
and `ase::ui::rdel_delete` do; `ase::ui::confirm_safe_default` binds Return on the box's `OK`
to that button's own press. The first Return cancels in all four; Tab, Return answers `OK`
in all four (read on the disk and in the session). Where the box comes up is untouched.

### The repair pass (rulings12_J1.md; from 08:21:40 on 11 December, 60 minutes allowed)

WHERE THE LAST PASS (the next section) CHANGED A POINT OF THIS ONE, THE LAST PASS STANDS: the
form's two other doors now refuse on a form out of date (L4, not "the comparand stays");
when the sentence comes down and what the bar reads during a run (L1); R3's condition is
"ticked, or a value typed" (L2); R4's tab is a blank before the first measure (L3).

- **R1 built: a form that is out of date writes nothing.** The opening keeps the bench's
  analyses WHOLE, every row's keys and values in their order (`ase::ui::chana_bench`,
  `dlg(<key>,anbench)`; not the count, the types or the names). `OK` (`ase::ui::chana_ok`,
  before anything is judged, so for the analysis shown and every remembered one) asks
  `ase::ui::chana_bench_moved`: when the bench's analyses are not what was kept, nothing is
  written, the form closes as by `Cancel`, and the sentence `ase: the analyses of this bench
  changed while the form Choose Analyses was up: nothing of the form was applied; open
  Analyses > Choose… again` is said.
  - **Where the sentence goes.** The form's other refusals go into the form's own line and
    the Command window; this form is closed, so its line is gone with it. The sentence goes
    where a door of the session window that did nothing says it (`ase::ui::door_refused`,
    issue 1933's rule): the Command window, `Status: Error`, the line over the session
    window's status bar, the session window to the front. The opening the sentence asks for
    takes it down (`ase::ui::chana_stale_lift`: only when it is this sentence that stands).
  - **Doors of the form that write before `OK`**: two, `Options…` (`ase::ui::chana_x_ok`)
    and the table of an analysis's ports (`ase::ui::setup_ok`). Each takes the comparand
    again after its write when the form was good until then; when it was not, the comparand
    stays and the form's `OK` is refused. `Detect` opens the form anew (the comparand is
    taken again; what was typed is dropped as before). The matrix table's own `OK`
    (`ase::ui::matrix_ok`) writes rows of Outputs, not analyses, so it does not touch the
    comparand; the noise table writes nothing before the form's `OK`.
  - **The two closings, built (one line each, no new state)**: Session > `Load State`
    (`ase::ui::do_load_state_from`, after the load has gone well) and the Analyses pane's
    `Delete` (`ase::ui::delete_selection`, pane `ana`) ask `ase::ui::chana_bench_gone`: a
    form that is up and now out of date closes as by `Cancel`, with the sentence when the
    form held something typed or ticked, without a word when it was only looked at.
  - It cures the older fault on the row shown (the reader's `G-a`, `L-one`: rows S3, S4).
- **R2 repaired**: `ase::output_bracket_device` reads a device's name as its levels (a word
  with its indexes, joined by dots; no `@`, no operator, no bracket of another signal), in
  both patterns. `@m1[gm]/@m1[id]`, `@m1[gm]+@m2[gm]`, `@m.x1.m1[gm]/@m.x1.m1[id]`,
  `@m.xb[1].m1[gm]/@m.xb[1].m1[id]`, with and without blanks and parentheses: the cell
  blank, nothing told (row J2184-P8). Every row of P1 is green as it was.
- **R3 repaired**: a type the bench does not hold, whose remembered form is unticked at
  `OK`, is not a change: no row is added (row J2185-C10: `dc`, `noise`, `tf`). A value typed
  and typed back stays as built.
- **R4 built (one line)**: a tab of a line that is wrapped is a blank (row J2183-W5: 400
  tabbed words are drawn inside the screen). A tabbed line that the font measures as
  fitting is left as it is (issue 2183, Limits).
- **R5**: look cards with steps below (`## Look cards`); `## Join` names every proc; row
  J2184-P7 with no ngspice found prints `skip: J2184-P7 no ngspice on PATH and none named by
  XSCHEM_T2184_NGSPICE, so the row that asks a simulator what it saves of a device whose name
  holds a bracket did not run` and counts nothing (read in the suite; not run that way: both
  simulators are on this machine). The `--nogui` arms are as they were.
- **R6**: cards only (`## Decisions that are the user's`). The reader's point 9 (the form
  of the analysis shown is built again at `OK` when another analysis was changed, so a
  refusal on it leaves the cursor at the field named and not where it was): named here,
  nothing built.

### The last pass (rulings12_Jc.md; from 09:23:12 on 11 December, 35 minutes allowed)

- **L1 built: the line over the status bar is true at every moment.** (1) Said while a run
  or a campaign of the session goes (`ase::ui::status_resting` answers `running`),
  `ase::ui::chana_stale_close` calls `ase::ui::door_refused` with `keep` 1 and says the
  sentence in the Command window itself: the bar keeps the run's word, never `Error` over a
  run that goes (row J2185-S13; the run there is a RECORD of one, the session's `run_id`
  and the bar's `Running` as `ase::ui::run_started` leaves them, not a simulator; the
  run's end takes the line down as it takes every line). (2) The sentence is taken down by
  the opening it asks for (as built), by a Session > `Load State` that went well
  (`ase::ui::do_load_state_from`; a form that this very load closes with a change says it
  anew) and by the pane's next write of analyses: its `Enable` box (`ase::ui::toggle_flag`)
  and its `Delete` (`ase::ui::delete_selection`) (rows J2185-S11, S12: the bar reads again
  what it read before the refusal). Card J-O6 is now CONFIRM with this rule.
- **L2 built: changed is "ticked, or a value typed".** A type the bench does not hold
  whose remembered form holds a typed value (a key other than `enabled`, NOT EMPTY) is
  written as a switched-off row, as when that form is the one shown (row J2185-C11, the
  reader's R3-b to R3-e); ticked and unticked again with nothing typed adds no row (C10
  green). My reading in one point: a value typed and emptied again is not "a value typed".
- **L3 built**: the tab is a blank BEFORE the first measure (the one line moved up); row
  J2183-W6 (20 tabbed words: no tab left, a label draws them inside the screen at 1366x768
  and at 1920x1080). A tip that held a tab now reads with blanks also when it fits.
- **L4 built: the form's two other doors.** `Options…` `OK` and the ports table's `OK` of
  a form that is out of date write nothing, say the same sentence and close the form (two
  lines each: the check after the proc's first guard, the comparand taken again after the
  write). Rows J2185-S8 (the reader's F-b2: the pane's `Enable` box, then `Options…`) and
  S10 (F-b: a script's write, then the ports table of `sp`), red on the copy as it stood
  and on the base; S9 is the guard for `ase::ui::setup_ok` that S7 is for
  `ase::ui::chana_x_ok` (seen red with that proc's retake line taken out: `{1 1 1 0 1 1u}`).
  The ports table's `OK` with nothing changed appends a switched-off row: card J-O7,
  `leave`, nothing built.
- **L5**: the look cards name the Tip of the day and end with the way to leave; issue
  2185's Open list is numbered 1 to 5 in order.
- Rows of the last pass as seen RED on the copy as it stood before it (its Tcl kept as
  `/home/analog/gbs15/R12/J/stood`; `logs/full_stood_gui_*.log`): S8 `{1 1 1 0 0 {type tran
  enabled 0 step 1n stop 1u tmax 0.2n}}`, S10 `{1 1 0 0 0}`, S11 `{{{Status: Error} 1} 1 0}`,
  S12 `{{{Status: Error} 1} 1 1 0}`, S13 `{... {{Status: Error} 1 1 running} ...}`, C11 `{0 {}
  ...}` (the typed values dropped), J2183-W6 `{0 0 0}` at 1366x768; S9 green there (a guard).
  On the base (`logs/full_before4_*`): S8 and S10 red in the same way (older).

## Rows and how each was seen red

"Before" is the Tcl of the base `5482231da`, kept as a share folder
(`/home/analog/gbs15/R12/J/before`, copied from this copy's `src/` before the first edit) and
run with this copy's binary through `XSCHEM_SHAREDIR` (the roads are Tcl). Whole outputs:
`/home/analog/gbs15/R12/J/logs/full_before2_{gui,nogui}_<suite>.log`.

| suite | red before, as printed | green before (guards) |
|---|---|---|
| `test_ase_tip_wraps_2183` | G1 `{0 0}`; W1 `invalid command name "ase::ui::tip_wrapped"`; W2, W3 `{1 0 1 0}`; W4 `{{{0 0} {0 1} {1 0} {0 0}} 0 0 {a short tip} 0}`; U1 `{1 0 0 1 1}` (the tip `2531x24+0+381`, one line) | U2 |
| `test_ase_bracket_device_says_it_2184` | P1, P2, P3 `invalid command name`; P4 `{{} {} alli {} alli 1 {} {}}`; P6 `{{0 1} 1 {} 1}`; U1 `{{} 1 1 0 0 0 {} {}}`; U2 `{1 1 0 0 0 {} {}}`; U3 `{{0 {} 0} 0 0}`; U4 `{0 0 1 0 1 1}` | P5, P7, U5 |
| `test_ase_choose_applies_all_2185` | P1 `invalid command name "ase::ui::chana_changed"`; C1 `op=1 ac=0 tran=1` three times; C2 `op=1 ac=1 tran=0`; C4 `tran ... stop 1u`; C5 `ac enabled 1`; C6 `{0 {} 0 0 {op=1 ac=0 tran=1} no-form ...}` (OK wrote `ac` and closed); C7 no `op` row; C8 first row `stop 1u`; C9 `{0 {} ...}` (the table dropped) | G1, C3 |
| `test_ase_boxes_return_on_focus_2186` | L1 `{1 1 1 proceed 1 1 0 0}`; L2 `{1 not-proceed:cancel 1 1}`; L3; D1 `{... proceed 1 1 1 {}}` (the result still there); R1 `{... 0 1 1}` (the old file still there); S1 `{... proceed 0 1}` (the file unchanged) | G1 |

Rows of older suites TURNED (each pinned the rule a card replaces; the reason stands beside
each row), and seen RED on Before in their new form, and only they
(`logs/beforeturn_gui_*.log`):
- `test_ase_dialogs`: GR5g (`{2meg 1u 0}` before; now `{2meg 500u 1}`), GR6e
  (`{{tmax 7n} 2meg 0 2n 1}` before; now `... 7n 1`; a fifth term asks every row but `ac` and
  `tran` back byte for byte). Both are display rows.
- `test_ase_state_boxes_over_window_2130`: K2130-L1 (the keyboard `proceed` twice before;
  now `cancel`).
- `test_ase_delete_overwrite_boxes_start_on_cancel_2132`: K2132-C4 (`{1 {tab proceed} 1 1 {}}`
  before; now the result is deleted), K2132-C5 (`proceed` before; now `cancel`).

Rows of the repair pass, each seen red on the copy AS FIRST HANDED BACK (its Tcl kept as
the share folder `/home/analog/gbs15/R12/J/handed` before the pass's first edit) and, where
the fault is older, on the base too (`logs/full_handed_gui_*.log`,
`logs/full_before3_gui_test_ase_choose_applies_all_2185.log`):
- J2185-S1 (the reader's steps a): handed `{0 0 0 0 0}` (the form stayed, `OK` wrote `tran 2n
  7u` into the row never in view; the analysis line was `tran 2n 7u`). Base: red (no
  closing, no sentence; the row itself untouched there).
- J2185-S2 (steps b): handed and base red (the loaded state's `tran` given 9u on handed; its
  `ac` overwritten by the stale form on both).
- J2185-S3 (the older case, the reader's `G-a`): handed AND base `{0 0 0 {{type op enabled 1}
  {type tran enabled 1 step 1n stop 7u}}}` (the deleted row's form written over the other).
- J2185-S4 (the check at `OK` itself, a script's write under the form; the netlist's
  analysis lines are the bench's own after the refused `OK`): handed and base red.
- J2185-S5, S6 (the lift; a form only looked at closes without a word): red on both (new).
- J2185-S7 (the form's own `Options…` write, then the form's `OK` works) is a guard, green
  on the copy as handed back; seen RED once on a copy of the repaired Tcl with the two
  lines `if {!$_cm} { ase::ui::chana_bench_mark $key }` taken out (`{1 0.2n 0 1 1u 0.2n}`:
  the form's `OK` refused; `logs/full_mut_gui_*.log`; that copy is removed). J2185-S8 (a
  form already out of date stays so after its `Options…` wrote): handed `{1 0 0 0 5u}`.
- J2185-C10 (R3): handed `{{1 1 1} {{dc -1} {noise -1} {tf -1}} ...}` (three rows added);
  on the base red only because `ase::ui::chana_changed` is not there.
- J2184-P8 (R2): handed red on both arms (the sentence for gm over id); it is pure.
- J2183-W5 (R4): handed `{0 0 1 0}` at 1920x1080 and at 1366x768 (tabs left, drawn wider
  than the screen).

## What I ran

Every start behind `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3`, one
process tree at a time, each suite through `tests/headless/run_suites.sh` (or
`gated_xschem.sh` for a kept whole output) with `env -u DISPLAY AUDIT_DISPLAY=private`.
Verdict lines: `/home/analog/gbs15/R12/J/logs/verdicts.txt`.

- My four suites, after the last change: `--nogui`, the display, `--logdir`, and the display
  at `AUDIT_SCREEN=1366x768x24`: all green (2183: 7 checks on a display, 1 without; 2184: 12
  and 7; 2185: 11 and 2; 2186: 7 and 1). The `skip:` lines: on `--nogui` each suite names
  its display rows in one line; none on the display arms.
- The family of the brief and every suite a grep of `tests/` found for the procs and words I
  changed (36 suites: `tip_show`, `rsel_tip`, `confirm_safe_default`, `load_state_ok`,
  `bus_save_cell`, `bus_saves_say`, `chana_ok`, `chana_show`, `choose_analyses`, `saveopts`,
  `Discard unsaved edits`, `.confirm`, `save_options_cell`), `--nogui` and the display: 72
  runs, 72 green (tag `fam1`). Among them `test_ase_dialogs` (38 and 408 checks),
  `test_ase_core` (697), `test_ase_window` (72 and 392), `test_ase_plot_outputs`,
  `test_ase_saved_results_1705`, `test_ase_trnoise_gui_1467`, the three quit suites.
  Not run: `test_rdw_window_1245`, `test_calc_widgets`, `test_backannotate_digital` (they name
  `balloon_show`, which is unchanged).
- `--logdir`: my four, `test_ase_bus_save_says_it_2129`, `test_ase_state_boxes_over_window_2130`,
  `test_ase_delete_overwrite_boxes_start_on_cancel_2132`, `test_ase_dialogs`: 8 green (tag
  `logd`).
- Fences, `--nogui` and the display (tag `fence`): `test_issue_stamp` (102 checks on each arm),
  `test_home_isolation` (123), `test_registered_banner_1626` (10), `test_ase_simchoice_1395`
  (31), `test_fluid_capture_1817`, `test_no_untitled_litter` (21; its row G1 is a `skip:` when
  the suite is run by hand) and my four: green on both arms. `test_startup_quiz` was RED once
  on both arms, row A9, by my own text: the `why` of `results-delete-box-over-dialog`, which I
  had rewritten for 2186, was 426 characters against the bank's 420. Shortened to 400; run
  again (tag `fence2`): 644 checks green with `--nogui`, 729 green on the display.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- AFTER THE REPAIR PASS's last change of `src/` and of the suites (08:31), one process tree
  at a time behind the guard (`chain4.sh`; verdicts tagged `p2`, `p2s1366`, `p2fam`,
  `p2fence` in `logs/verdicts.txt`), 99 runs, 99 green (and 4 more of the one suite, below):
  - my four suites, `--nogui` / a private display / `--logdir` / the display at 1366x768:
    `test_ase_tip_wraps_2183` 1 / 8 / 8 / 8 checks; `test_ase_bracket_device_says_it_2184`
    8 / 13 / 13 / 13; `test_ase_choose_applies_all_2185` 2 / 18 / 18 / 18 in the chain and,
    after rows S7 and S8 were added to it at 08:53 (the suite's text only), 2 / 20 / 20 / 20
    (tag `p3`, `p3s1366`);
    `test_ase_boxes_return_on_focus_2186` 1 / 7 / 7 / 7 (unchanged by the pass);
  - the family, the same 36 suites as before, `--nogui` and the display: 72 runs, 72 green
    (`test_ase_dialogs` 38 and 408, `test_ase_core` 697 and 697, `test_ase_window` 72 and
    392, `test_ase_bus_save_says_it_2129` 7 and 13, `test_ase_state_boxes_over_window_2130`
    2 and 13, `test_ase_delete_overwrite_boxes_start_on_cancel_2132` 1 and 7);
  - `test_startup_quiz` 645 and 730 (one entry more), `test_issue_stamp` 102 and 102 (run
    after the issue files' last change), `test_registered_banner_1626` 10 and 10,
    `test_home_isolation` 123 and 123, `test_no_untitled_litter` 21 and 21;
    `test_ase_dialogs` with `--logdir` 408;
  - `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  Before that chain, whole outputs of the three touched suites on the repaired code, on
  the copy as first handed back and on the base (`chain3.sh`, 11 runs; `logs/full_r1a_*`,
  `full_handed*`, `full_before3_*`).
- The look cards as typed, 1366x768: one run (`reh/logs/jr2_1366.txt`).
- AFTER THE LAST PASS's last change of `src/` (09:26) and of the suites (09:27), one process
  tree at a time behind the guard (`chain5.sh`; verdicts tagged `c2`, `c2s1366`, `c2fam`),
  26 runs, 26 green, then the look cards as typed (`reh/logs/jr3_1366.txt`):
  - my four suites, `--nogui` / a private display / `--logdir` / the display at 1366x768:
    `test_ase_tip_wraps_2183` 1 / 9 / 9 / 9; `test_ase_bracket_device_says_it_2184`
    8 / 13 / 13 / 13; `test_ase_choose_applies_all_2185` 2 / 26 / 26 / 26;
    `test_ase_boxes_return_on_focus_2186` 1 / 7 / 7 / 7;
  - `test_ase_dialogs` 38 and 408, `test_ase_core` 697 and 697, `test_ase_window` 72 and
    392, `test_startup_quiz` 645 and 730, `test_issue_stamp` 102 and 102 (`--nogui` and the
    display); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  Before that chain, whole outputs: the Choose suite and the tip suite (1366x768) on the
  repaired code, on the copy as it stood (`stood`), the Choose suite on the base
  (`before4`) and once with the ports table's retake line taken out (`mut2`).
  NOT run again in the last pass: the other 33 suites of the family, `test_home_isolation`,
  `test_registered_banner_1626`, `test_no_untitled_litter` (the rulings name the list
  above; the driver runs the suites before the commit).
- `info complete` of `src/startup_quiz_bank.tcl`, `src/ase.tcl`, `src/ase_window.tcl`: 1.

## In the user's form (COMMON.md, point 1)

`/home/analog/gbs15/R12/J/reh/` (`typed.sh`, after the eleventh round's rehearser c; the probe
`sc/jr.tcl`; records `logs/jr_1366.txt`, `logs/jr_1920.txt`): the user's start line on a
scratch workarea in a throwaway HOME with a copy of their settings (the Tip of the day on),
bench `test_ac` (the bench of the rehearsal's F1), Tools > `Launch ASE-L`, Session > `Load
State`, `ngspice_state1`; off screen under openbox at 1366x768 and 1920x1080. Both ended by
File > `Quit Xschem`, `No`, exit 0; the tree's status the same before and after.
- 2185: the card's steps: the Analyses pane after the one `OK`: `op ☐`, `ac ☐`, `tran ☑`
  (before the repair, the rehearsal's record: `op ☑`). A change that is refused on an
  analysis not shown (`tran`'s stop time emptied, `op` shown, `OK`): the form stays, shows
  `tran`, its line reads `This tran analysis needs a value for 'Stop time (s)'.` in view, the
  keyboard is in the field, `OK` in view (form `789x520+575+0` on 1366x768); the pane is
  unchanged; the field typed again, `OK`: the form closes and both changes are in the pane.
- 2186: the box `Load State` / `Discard unsaved edits of this session // and load
  sky130_tests_ase/test_ac/ngspice_state1?` at `464x108+609+401` on 1366x768 (`+292+713` on
  1920x1080), whole inside the screen, above the ASE-L window, in front, the keyboard on
  `Cancel`. Return: the box gone, the title still `... (unsaved) *`, the pane as edited.
  Asked again, Tab: the keyboard on `OK`; Return: the state loaded (the title without ` *`).
- 2183: the pointer over the `Save Options` cell of `i(@m.x1[1].m1[id])`: the tip
  `1327x44+0+510` on 1366x768 and `1795x44+0+822` on 1920x1080, 2 lines, whole inside.
- 2184: a click on Save of `i(@m9[1][id])` (Saves) and of `@m.xb[1].m1[gm]` (Measures): the
  Command window's last line is the sentence, each named with its tab; the cell's tip is one
  line of 1249 and 1243 pixels, inside the screen at both sizes.
- NOT as a designer does it: the three rows were put in the session by script and the tab
  shown by script (the `Add…` form was not typed); the clicks, keys and the pointer are
  events.

## Look cards (COMMON.md point 89; the rulings' R5)

Each card starts from the user's first lines, typed in a terminal at the root of the tree
(a scratch workarea in the home folder; nothing of the tree is written):

    rm -rf ~/r12try_wa
    mkdir -p ~/r12try_wa && cp -r sky130A ~/r12try_wa/
    ln -s "$PWD/src" ~/r12try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r12try_wa/xschem_libs_newsym
    cd ~/r12try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/test_ac/schematic/test_ac.sch --norecent --netlist_path ~/r12try_wa/sim

then, in xschem: the Tip of the day comes up about 3 s after the start: press its `Close`.
Tools > `Launch ASE-L`; in the ASE-L window Session > `Load State`, click
`ngspice_state1`, `OK`. TO LEAVE, after the last card: File > `Quit Xschem` in the schematic
window; the box `Save State?` ("The simulation setup of “test_ac” … has unsaved changes.
Save changes before closing?") comes up: press `No`. The scratch workarea
`~/r12try_wa` can then be removed (`rm -rf ~/r12try_wa`). The cards can be done one after the other in one sitting, in this
order. RUN AS TYPED at 1366x768, off screen under openbox, in a throwaway home with a copy
of the user's settings (`/home/analog/gbs15/R12/J/reh/typed.sh` with the probe
`reh/sc/jr2.tcl`; record `reh/logs/jr2_1366.txt`, lines `STEP n`): one run of 60 s, ended by
its own `Quit`, exit 0, no probe error, the tree's status the same 19 files before and
after, no autosave file. Every click is a pointer event; the Expression texts were typed
key by key (`@`, `[`, `]` too); the tab is clicked; two things are not a designer's hand:
a menu's entry is invoked (Session > `Load State`, Analyses > `Choose…`, the table's
right-click > `Add…`), and the state's name is clicked in the list by a generated event.

**Look J-L1 (issue 2185): `OK` applies every analysis changed; a form out of date writes nothing**
1. Analyses > `Choose…`. Click `op`, untick `Enable`. Click `ac`, untick `Enable`. Click
   `op` again. SEE: its `Enable` shows unticked.
2. `OK`. SEE: in the Analyses pane `op` and `ac` are unticked, `tran` is ticked.
3. Analyses > `Choose…`, click `tran`, type `9u` over its stop time, click `dc`. Now Session
   > `Load State`, `ngspice_state1`, `OK`, and `OK` in the box `Discard unsaved edits …`.
   SEE: the form Choose Analyses is gone; the Analyses pane shows the state as stored; over
   the status bar stands `ase: the analyses of this bench changed while the form Choose
   Analyses was up: nothing of the form was applied; open Analyses > Choose… again`, the
   bar reads `Status: Error`, and the Command window's last line is that sentence.
4. Analyses > `Choose…` again. SEE: the sentence is gone. Click `tran`, type `9u` over its
   stop time, click `dc`. In the Analyses pane click the `Enable` box of the `dc` row, the
   second (the form stays up; the row reads `needs a value for 'Component name'`). `OK` of
   the form. SEE: the form closes; `tran` keeps the stop time it had; the sentence stands
   again, with `Status: Error`.
AS RUN (STEP 2 to 4): after step 2 the pane read `op ☐`, `dc ☐`, `ac ☐`, `tran ☑ tran 0.1n
100n`, the form at `789x393+576+20` with `OK` in view. Step 3: the box at `464x108+609+401`,
its `OK` clicked; the form gone; the pane `op ☑`, `dc ☐`, `ac ☑`, `tran ☑ tran 0.1n 100n`, the
title without ` *`; the sentence over the status bar, in view, `Status: Error`; the Command
window's last line the sentence. Step 4: at the opening the line was gone and the bar read
`Status: Ready`; after the pane's click the form was still up; after its `OK` the form was
gone, `tran 0.1n 100n` as stored, `dc ☑` as the pane's click left it, the sentence and
`Status: Error` again.

**Look J-L2 (issue 2186): the box of Load State starts on `Cancel`**
1. (the session has an unsaved edit from J-L1, step 4: the title ends in ` *`) Session >
   `Load State`, `ngspice_state1`, `OK`. SEE: the box `Discard unsaved edits of this session
   and load …?` comes up over the ASE-L window, whole on the screen, the keyboard on
   `Cancel`.
2. Press Return. SEE: the box goes, the title keeps its ` *`, the pane is as it was.
3. Ask again (step 1). Press Tab: the keyboard is on `OK`. Press Return. SEE: the state is
   loaded, the title has no ` *`, and the sentence of J-L1's step 4 is gone from over the
   status bar, which reads `Status: Ready` again (the last pass, L1).
AS RUN (STEP 5, 6): the box at `464x108+609+401` on 1366x768, whole inside the screen, above
the ASE-L window, in front, the keyboard on `Cancel`; Return: the box gone, the pane and the
` *` as they were; asked again, Tab: the keyboard on `OK`; Return: loaded (`dc ☐` again, no
` *`). AFTER THE LAST PASS the cards were run as typed once more (`reh/logs/jr3_1366.txt`,
1366x768, exit 0, no probe error, the tree's 19 files before and after, no autosave file):
every line above came out the same, and after this load the line over the status bar was
gone and the bar read `Status: Ready` (STEP 6). In that run the Tip of the day came up 3.3 s
after the start at `617x383+397+299` and was closed with its `Close`; at the end File >
`Quit Xschem` brought the box `Save State?` (`Yes` `No` `Cancel`, at `477x156+466+487`), `No`
was pressed and xschem ended.

**Look J-L3 (issue 2184): other rows of a device whose name holds a bracket**
1. In the Outputs pane click the tab `Measures`. Right-click in the table > `Add…`. In
   Expression type `@m.xb[1].m1[gm]`, tick `Save`, press Return. SEE: the row's `Save
   Options` cell reads `not saved: the simulator saves no value of a device whose name holds
   a bracket (xb[1]); place the instances one by one under names of their own`; hold the
   pointer over the cell: the tip reads the whole sentence, inside the screen.
2. Click the row's `Save` box off and on again. SEE: the Command window says `ase: the
   Measures row @m.xb[1].m1[gm] will hold nothing: …`.
3. Click the tab `Saves`. Right-click > `Add…`, type `i(@m9[1][id])`, tick `Save`, Return.
   SEE: the same in that row's cell, with `(m9[1])`; `Save` off and on: `ase: the Saves row
   i(@m9[1][id]) will hold nothing: …`.
4. Tab `Measures`, `Add…`, type `@m1[gm]/@m1[id]`, tick `Save`, Return. SEE: the cell
   reads `alli` (this state saves all currents; blank where it does not) and not a
   sentence; `Save` off and on: the Command window says nothing about this row (the repair
   pass, R2).
AS RUN (STEP 7 to 9): the Add form at `820x204+545+20` (Measures) and `464x156+901+20`
(Saves), each Expression typed key by key, `Save` ticked, Return: the form gone, the row
there. `@m.xb[1].m1[gm]`: the cell read the sentence with `(xb[1])`, its tip one line of
1243 pixels at the screen's left edge, whole inside; `Save` off and on: `ase: the Measures
row @m.xb[1].m1[gm] will hold nothing: …`. `i(@m9[1][id])`: the same with `(m9[1])`, the tip
1249 pixels, `ase: the Saves row i(@m9[1][id]) will hold nothing: …`. `@m1[gm]/@m1[id]`: the
cell `alli`, no tip, and the Command window's last line after `Save` off and on was the Add
form's own log line (nothing said of the row).

**Look J-L4 (issue 2183): a tip wider than the screen wraps**
1. Tab `Saves`, right-click > `Add…`, type `i(@m.x1[1].m1[id])`, tick `Save`, Return. Hold
   the pointer over the row's `Save Options` cell. SEE: the tip is in two lines, whole
   inside the screen, and ends with `… or place the block's instances one by one under names
   of their own`.
AS RUN (STEP 10): the cell read issue 2129's sentence; the tip `1327x44+0+512` on 1366x768,
2 lines, whole inside the screen, the second line ending `… under names of their own`.

**Look J-O3: the four on the user's own screen.** The same four cards, started from a
terminal of the user's own (their Windows X server, not off screen). What can differ there
and was not seen: where the box and the tips stand under that window manager, whether the
box has the keyboard when it comes up (J-L2, step 1), and whether the session window comes
to the front with its sentence (J-L1, step 3).

## States beside the item (points 10, 32, 39, 43)

- No display: every suite's first rows run on `--nogui`; nothing in a path without a display
  asks a window (`ase::ui::tip_wrapped` catches the question and answers the text; the boxes
  are not made without a session window; `ase::ui::bus_saves_say` tells the Command window's
  channel: row J2184-P6).
- A second ASE-L session window on the same bench: the records are per session
  (`bussaid(<key>)`, `dlg(<key>,...)`); `test_ase_bus_save_says_it_2129` row U6 (the other
  window untouched) is green. Not driven for Choose Analyses with two forms up at once.
- A refusal leaves everything as it was (point 17): row J2185-C6 reads the bench byte for
  byte and the pane after the refused `OK`.
- An older state file (point 11): no stored format changed; a state that holds such a row
  ticked says the sentence at the next netlist or run and in the cell at once.
- A campaign or a run under way, a read-only state, a run directory that cannot be written:
  not driven; none of the changed procs asks them, and the doors behind the boxes
  (`ase::ui::do_load_state_from`, `ase::ui::rdel_go`, `ase::ui::rsave_ok`,
  `ase::ui::do_save_state_as`) are unchanged.
- The Command window closed (point 79): not driven; the sentence goes through `::ase::echo`
  as issue 2129's does.

## What changed that nobody asked for (point 2)

1. Every tip of the ASE-L window that is wider than the screen is wrapped, not only the one
   over the `Save Options` cell: the other cells, the status bar's segments, the notes, the
   Results dialogs' path tip (one rule in the one door; a sibling of the same cause).
2. The `Save Options` cell of a MEASURES row can now hold the sentence (it read blank, `allv`
   or `alli`).
3. Under `Save all currents` a ticked row of the new kind reads the sentence in the place of
   `alli`, as issue 2129's row does.
4. A refused `OK` of Choose Analyses can leave the form on another analysis than the one
   that was shown (the one that is wrong).
5. Return on `OK` now presses it in the overwrite box of Session > `Save State` too (the
   card names "the boxes that start on `Cancel`").
6. (the repair pass) A Choose Analyses form that is up when a state is loaded or a row is
   deleted in the Analyses pane CLOSES at that moment (it stayed up, out of date); with
   `Status: Error` and the sentence over the status bar when it held a change.
7. (the repair pass) `OK` of a form under which the bench's analyses changed by ANY road
   (also a row switched or added in the pane, a script) writes nothing and closes the form,
   where it wrote the analysis shown; what was typed is lost with a sentence. The reader's
   point 8 ends with this.
8. (the repair pass, TAKEN BACK by the last pass, L2) a type the bench does not hold, with
   values typed and its `Enable` left unticked, and left behind, is written as a
   switched-off row again, as when it is the one shown.
10. (the last pass) `Options…` `OK` and the ports table's `OK` of a form out of date write
   nothing and close the form with the sentence (they wrote their one row, older).
11. (the last pass) Every tabbed tip of the ASE-L window reads with blanks for its tabs,
   also one that fits (none is known).
9. (the reader's point 9, named, nothing built) At `OK` with another analysis changed the
   form of the one shown is built again: a refusal on it leaves the cursor at the field
   named, not where it was.

## Decisions that are the user's

OPEN (not settled by a card; built the narrower or the safer way):
- **J-O1 (2185)** a change that is refused on an analysis NOT shown: built: the whole `OK`
  stops, the form goes to that analysis with its sentence, nothing is written. The other
  way: write the ones that pass and say one sentence naming the one left as it was.
- **J-O2 (2184)** said for a Measures row only when its `Save` is ticked (issue 2129's
  rule). The other way: for every Measures row of this kind (it holds nothing either way).
- **J-O3** a look at the four things on the user's own screen (issue files, Open; the
  steps are under `## Look cards`).
- **J-O4 (2186, older; the reader's F7)** the number pad's Enter answers nothing in the four
  boxes, on `Cancel` and on `OK`. Recommendation: `build` (it does what Return does), second
  batch. Issue 2186, Open 3.
- **J-O5 (2185, older)** `Detect` in Choose Analyses builds the form again and drops what
  was typed or ticked in the opening without a word. Recommendation: `say` (one sentence),
  second batch. Issue 2185, Open 4.
- **J-O7 (2185, older; the closing reader's F-a2)** the ports table's `OK` with nothing
  changed in it appends a switched-off row of its type to a bench that holds none.
  Recommendation: `leave`. Nothing built. Issue 2185, Open 5.

CONFIRM (a choice I had to make to build at all):
- **J-C1 (2184)** the row is named with the tab it stands in: `the Measures row
  @m.xb[1].m1[gm] ...`, `the Saves row i(@m9[1][id]) ...`. The card's words say `the Saves
  row <row>`; four of its five spellings cannot be rows of the Saves tab. The other way:
  `the Saves row` for all, as the words read.
- **J-C2 (2183)** wrapped to the screen's width less a margin, as the card says; a tip that
  fits is untouched; the other tips of the ASE-L window follow.
- **J-C3 (2185)** an analysis the bench does not hold yet is added when it was TICKED and
  left behind (as when it is the one shown); since the repair pass (R3) one left unticked is
  no change and adds no row.
- **J-O6, now CONFIRM (2185; rulings12_Jc L1)** the sentence of a form out of date is said
  once in the Command window and stands over the session window's status bar, with `Status:
  Error` or, while a run or a campaign goes, with the run's own word; it is taken down by
  the opening it asks for, by a Session > `Load State` that went well and by the pane's
  next write of analyses. The other option: the Command window alone.
- **J-C4 (2186)** Return on `OK` presses it in all FOUR boxes that start on `Cancel` (the
  three of the card and the Load State box that joins them).

What I searched before building (point 76): `doc/claude/issues` for `multi-type`, `only the
visible type`, the form's name: issues 1445 and 1446 record "OK writes the visible type
alone" as a behaviour the September ruling "did not ask" to change, with no `leave ... for
me` and no `THE RULING IS STILL THE USER'S`; `tests/headless/owed.sh show` (read only, 5106
lines) holds no entry on the Choose Analyses commit, on the Load State box or on the
Return key of the boxes (the entries that name `1396` are the September wording of the
overwrite question, which is unchanged). Nothing kept by name covers the five cards.

## Join (src/ase_window.tcl, src/ase.tcl, the bank, the lists: H, J, K, G)

- **EVERY PROC THE DIFF TOUCHES** (the first hand-back and the repair pass together).
  `src/ase_window.tcl`, changed: `ase::ui::tip_show`, `ase::ui::rsel_tip_show`,
  `ase::ui::bus_save_cell`, `ase::ui::bus_saves_say`, `ase::ui::populate` (one token),
  `ase::ui::load_state_ok`, `ase::ui::confirm_safe_default`, `ase::ui::chana_ok`,
  `ase::ui::choose_analyses` (two lines and comments), `ase::ui::chana_cancel` (one line),
  `ase::ui::chana_x_ok` (two lines), `ase::ui::setup_ok` (two lines),
  `ase::ui::do_load_state_from` (two lines), `ase::ui::delete_selection` (one line),
  `ase::ui::toggle_flag` (one line; the last pass); comments
  only over `ase::ui::chana_cache_clear` and `ase::ui::chana_commit_vals`. Added:
  `ase::ui::tip_wrapped`, `ase::ui::chana_changed`, `ase::ui::chana_ok_others`,
  `ase::ui::chana_bench`, `ase::ui::chana_bench_mark`, `ase::ui::chana_bench_moved`,
  `ase::ui::chana_stale_why`, `ase::ui::chana_stale_close`, `ase::ui::chana_stale_lift`,
  `ase::ui::chana_bench_gone`. `src/ase.tcl`, added: `ase::output_bracket_device`,
  `ase::bracket_save_rows`, `ase::bracket_save_why`; none changed.
- **Lines of the two repair passes that must survive a merge**, each in a proc another item
  may hold (AS THEY STAND AFTER THE LAST PASS): in `ase::ui::do_load_state_from` the two
  lines `catch {ase::ui::chana_stale_lift $key}` and `catch {ase::ui::chana_bench_gone $key}`,
  in this order, after `ase::ui::camp_said_done` and before `ase::session_loaded`; in
  `ase::ui::delete_selection` the line `if {$pane eq {ana}} { catch
  {ase::ui::chana_stale_lift $key} ; catch {ase::ui::chana_bench_gone $key} }` after its
  `ase::ui::populate $key`; in `ase::ui::toggle_flag` (the pane's `Enable` box; the pane's
  other write of analyses) the last line `if {$skey eq {analyses}} { catch
  {ase::ui::chana_stale_lift $key} }` after its `ase::ui::populate $key`; in
  `ase::ui::chana_x_ok` and `ase::ui::setup_ok` the line `if {[ase::ui::chana_bench_moved
  $key]} { ase::ui::chana_stale_close $key ; return }` after the proc's first guard and the
  line `ase::ui::chana_bench_mark $key` after their `ase::session_update $key $st`; in `ase::ui::choose_analyses` the two lines
  after `ase::ui::chana_cache_clear $key`; in `ase::ui::chana_ok` the line `if
  {[ase::ui::chana_bench_moved $key]} { ase::ui::chana_stale_close $key ; return }`. An
  item that adds another writer of the bench's analyses INSIDE the form (a new sub-door)
  takes the comparand again after its write as those two do, or the form's `OK` is refused.
  A suite of another item that changes the bench's analyses under an open Choose form and
  then presses its `OK` now gets nothing written and the form closed.
- **Shared procs I touched**: `ase::ui::populate` (one token in the Measures table's
  `-values`: `[ase::ui::bus_save_cell $st $row]` in place of `[ase::ui::save_options_cell $st
  $row]`); nothing in H's procs (`ase::ui::measurements_dialog`, `ase::ui::meas_show_rows`,
  `ase::ui::meas_row_clicked`), nothing in N2's (`ase::ui::sod_click`,
  `ase::ui::sod_prompt_now`, `ase::ui::pd_click`), nothing in the Waveforms window's procs.
- **A proc whose argument list changed**: `ase::ui::chana_ok {key {judge 0}}`. No suite
  stands in for it or renames it (grep of `tests/`: one call,
  `test_ase_dialogs.tcl`). Two body readers still match: `test_ase_core` (`analysis $_clause`,
  one `ase::analysis_refusal_frames`) and the bank's proof `ase::analysis_door_offences $sim
  $_dpr`.
- **`ase::ui::confirm_safe_default` is now asked by FOUR doors.** An item that adds a box
  whose `OK` loses work asks for it after `ase::ui::confirm`; a row that types Tab, Return in
  such a box now gets `OK`.
- **`ase::ui::bus_saves_say` keeps ONE record for both kinds of row** (`bussaid(<key>)`,
  unset where the window closes, as before).
- **Suites of other items that this item's rule would turn**: none found by the grep in this
  copy. If H, K or G add a row that reads the keyboard of the Load State box as `proceed`,
  or expects "OK writes the analysis shown alone", it turns as K2130-L1 and GR5g did.
- **The bank**: my block of five entries sits right after `bus-instance-device-current-says-it`
  (comment lines `# Issue 2183.` to `# Issue 2186.`); topics `ASE-L saves` (now 4), `ASE-L
  boxes` (now 5), and a new topic `ASE-L Choose Analyses` (2 since the repair pass, the
  second a false statement, `choose-analyses-out-of-date-writes-nothing`, whose proof quotes
  `[ase::ui::chana_bench_moved $key]` in `::ase::ui::chana_ok` and `ase::ui::chana_bench_gone
  $key` in `::ase::ui::do_load_state_from`: `ASE-L analyses` and `ASE-L
  forms` are full). Three of the five are false statements (`kind myth`). Proofs quote
  pieces that are mine alone: `[ase::ui::tip_wrapped $W $txt]`, `[ase::bracket_save_why
  $newo]`, `[ase::ui::chana_ok_others $key]`, `ase::ui::confirm_safe_default $cw` in
  `::ase::ui::load_state_ok`, `bind $w.btns.proceed <Return>`.
- **The lists**: four lines in each of `hcases` and `dcases`, before
  `"headless/test_no_untitled_litter"]`, after `test_hier_instances_lib_test_keeps_path_2152`.
- **Look cards (point 90)**: the older cards that press Return in the Results boxes press it
  where the box starts (`press Return once more: the box goes and nothing is written`;
  `press Return: the box goes, the row is still listed`): still true. The cards of issue 2130
  say where the Load State box stands, not which button has the keyboard: still true
  (grep of `/home/analog/gbs15/R11/reh/try12_b.json` and
  `/home/analog/opx_spike/rulings_1915/try_cards12.json`, read only). A card that says
  "`OK` of Choose applies only the analysis shown" (the eleventh round's card 8, corrected to
  go by the pane's `Enable` boxes) stays true either way.
- **The other tree (the port)**: the rule of 2185 sits in `ase::ui::chana_ok` (the one door
  of the form's `OK`) with its two helpers beside it; 2186's in
  `ase::ui::confirm_safe_default`; 2183's in `ase::ui::tip_wrapped`; 2184's three procs are
  pure and sit after `ase::bus_save_why`.

## Gaps I know of

- (the last pass) Said during a run, the sentence is wiped from over the bar by the run's
  end (the run writes its own word and takes every line down): it is then in the Command
  window alone. Row J2185-S13 stands a RECORD of a run in for a run; the closing reader
  drove a real stand-in simulator and a campaign on the copy as it stood, not on this one.
  With the session window minimized the opening does not take the line down (the lift
  answers only for a line on screen; the reader's O-6): the next opening does. Other
  writers of the bench's analyses (a script, a typed command) do not take the line down.
- (the two passes) NOT driven by a row: two session windows; a `Delete` in another pane with the form up (read: the line is for
  the pane `ana` only). A form closed by `Load State` or `Delete` whose only change was a
  noise table says nothing.
- 2185: each changed analysis is judged against the bench as stored, not against the other
  changes of the same `OK` (issue file, Limits). A row of a type the simulator does not
  offer is not applied when it is not the one shown. Two forms of two session windows at
  once: not driven.
- 2184: the three rows of the FIRST rehearsal were put in by script; in the repair pass's
  rehearsal they are put in by hand steps (the tab clicked, `Add…`, the Expression typed key
  by key, `Save` ticked, Return: `## Look cards`). The Command window closed was not
  driven; `v(@m.xb[1].m1[vgs])` was not measured and says nothing.
- 2183: the tips outside the ASE-L window (the main window, the file browser, the Results
  Display Window, the Waveforms window) are as they were.
- 2186: under a window manager that gives a new box no keyboard nothing changes (issue 2132,
  Limits); only openbox was measured.
- Time (point 72): measured with `--nogui` (`/home/analog/gbs15/R12/J/probe/p2.tcl`,
  `logs/p2_before.log`, `logs/p2_after.log`), one call of `ase::ui::bus_save_cell` (once per
  row at every fill of the two tables), Before to After: a `v(out)` row 2.4 to 3.0
  microseconds; `@m1[gm]` 2.3 to 4.8; an expression 2.2 to 3.1; `i(@m.x1[1].m1[id])` 9.3 to
  9.0; `@m.xb[1].m1[gm]` 2.1 to 9.8. A state of 800 ticked rows: `ase::bus_save_rows` 789 to
  732 microseconds, the new `ase::bracket_save_rows` 1629 microseconds, once per click on a
  tick, per netlist and per run. The wrap of a tip and the walk of `ase::ui::chana_ok_others`
  (one `ase::ui::chana_show` per changed analysis, at `OK` only) were not timed.

## Findings

### F1 (LOW, older, read in the code, not driven) `Detect` in Choose Analyses drops what was changed in the opening

`ase::ui::chana_detect` destroys the form and opens it again (`ase::ui::choose_analyses`,
which clears the form's memory): something typed or unticked before `Detect` is pressed is
gone without a word. Beside the item, not cured. To see: Analyses > `Choose…`, untick `op`,
press `Detect` where it is offered: `op` shows ticked again.

### F2 (LOW, older) Return on the number pad answers nothing in the boxes

(Since the rulings of the repair pass: the OPEN card J-O4, `build`, second batch; F1 above
is the OPEN card J-O5, `say`, second batch.)

The boxes bind `<Return>` only; `KP_Enter` is not bound on the box or its buttons (the same
before). Not cured: no card names it.

## What the driver must decide

- J-O1 and J-C1 are the two a designer would notice first; both go to the page.
- After the repair pass: J-O4 and J-O5 are the two new OPEN cards of the rulings (second
  batch).
- After the last pass: J-O6 is CONFIRM with the rule of L1; J-O7 (the ports table's `OK`
  appends a switched-off row, older) is a new OPEN card, `leave`. One reading of mine to
  look at: in L2 a value typed and emptied again does not count as "a value typed".

## About my own runs

- Waits of the guard: none in the first pass (`logs/guard.txt` was empty). In the repair
  pass the guard made the chain wait twice, 180 s and 60 s (the load was 23 at 08:35), as
  `logs/guard.txt` says.
- The last pass: started 09:23:12 by `date`; the guard made no run wait; no run ended at its
  `timeout`, no `kill`. Left in my folder since: `stood/` (the Tcl as it stood before the
  last pass, 11 MB) beside `before/` and `handed/`.
- The repair pass: started 08:21:40 by `date`; no run ended at its `timeout`, no `kill`; the
  chain of 99 runs was started in the background and watched; nothing else was started
  while it ran.
- Row J2185-C9 (the noise table of an analysis not shown) was added after the first whole
  round of runs; the suite was run again on the four arms with it (11 checks on the three
  display arms, 2 with `--nogui`) and on Before (red there).
- The bank's budget slip (row A9 of `test_startup_quiz`, above) was mine and was found by the
  fence, not by me.
- No run ended at its `timeout`; no `kill` was run. One probe line of the rehearsal raised in
  its first run (a key release sent to a box the key press had closed: my probe's fault,
  corrected, run again).
- One shell line that held a file edit and three runs was refused by the harness's own
  check before it started; the edit and the runs were then made in separate calls.
- `ngspice --version` was asked of `/usr/bin/ngspice` and of the R9 copy by full path (no
  simulation; not behind the guard).
- Left in my folder: `before/` (the unrepaired Tcl, 11 MB), `reh/home/` (the throwaway HOME's
  settings; its scratch workarea is removed after each run), `logs/`, `probe/`.
