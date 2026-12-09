# R10-JOIN-JX: the netlist file and the sentences said about it, where items X and Y meet (issues 2091, 2092, 2093, 2094, 2095)

Tenth round, join J_XY, 9 December 2026, 13:04 to 13:23 by `date`. Copy `/home/analog/g10z5`,
a linked worktree at the merge copy's head `cf5f918c0`. Probes and logs:
`/home/analog/gbs15/R10/JX/` (`probe.sh`, `run_set.sh`, `after.sh` the load-guarded runners;
`mutant.py`, `mutrun.sh`, `cmut.sh` the lines taken out and put back; `p*.full.log` what the
suite printed; `mut.*.log` the red runs; `sim/` one small deck on both simulators). No new
issue number: the join belongs to the issues it joins.

## What met

Item X (issues 2091 to 2093) writes a comment in the netlist's file where something could not
be worked out (a block's definition, a device's value written as `?`) and says ONE sentence at
the netlist; every door that uses the file asks it (`netlist_unworked_file_why`). Item Y (issue
2094) writes one comment under the title line of a netlist of ONE level and says a sentence
beside a `Run` of that file that failed (`ase::ui::one_level_why`). A file can be both.

Read whole in the merged copy: `netlist_one_level_*` and `netlist_unworked_*`
(`src/xschem.tcl`), `netlist_unworked_begin()`, `netlist_unworked_end()`,
`netlist_unworked_more()`, `netlist_unworked_uses()`, `netlist_unworked_block()`,
`netlist_unworked_value()` (`src/token.c`), `netlist_one_level_note()` and its call in
`global_spice_netlist()` (`src/spice_netlist.c`), `ase::ui::nocards_show`,
`ase::ui::netlist_lacks_why`, `ase::ui::one_level_why`, `ase::ui::lacks_field_again`,
`ase::ui::log_notice`, the failure arm of `ase::ui::run_finished`,
`ase::ui::do_run_existing` (`src/ase_window.tcl`), `ase::run_existing`,
`ase::run_netlist_file`, `ase::rundir`, `ase::run_failed` (`src/ase.tcl`), the `netlist` arm
of `xschem()` (`src/scheduler.c`). No function or proc is touched by both items; the order of
the two items' lines is right everywhere I read: in `ase::ui::netlist_lacks_why` Y's question
first, then X's; in `ase::ui::do_run_existing` the question is asked after
`ase::run_existing` has taken the run's lock, so `ase::ui::one_level_why` answers nothing
there and X's sentence is the start's, also when the run before failed.

## What was wrong together, and the change

**Nothing was wrong together. No line of the product is changed.** Every sentence of the
section J_XY held in the merged code as it stood; the join's work is the rows that pin it
(none existed for the two items together), each seen red with a line taken out, and the
papers. The one road I looked for and did not find: a `Run` of a netlist that lacks something
which ends with no sentence, or with one that names the wrong file. Both items name the file
`Run` simulates by its tail (`<cell>.spice`), and the file asked is the one
`ase::run_netlist_file` answers (row Y2094-F8 holds that).

## One sentence per door

| the door | what is said, for a file that lacks something | row |
|---|---|---|
| the key for a netlist of the current level, `xschem netlist -nohier` | X's sentence about the sheet, once (Command window, status line in its short form); nothing of Y's, ever | JXY-J3a, J3b |
| the menu bar's `Netlist`, `xschem netlist` | X's, once; nothing of Y's (a whole netlist holds no line of Y's) | JXY-J2, J5 |
| `Netlist and Run` | X's at the netlist, once; X's over the bar during and after the run; nothing of Y's | JXY-J3b, J6 |
| `Run` of an earlier file, at its START | X's sentence about the file, once (Command window, first lines of the Simulation Log, over the bar while the run goes on); nothing of Y's, also when the run before failed | JXY-J3b |
| `Run`, at its END | a file of one level whose run FAILED: Y's alone (over the bar, Command window once, last block of the log, the schematic window's status line in its short form). Every other end (a whole netlist; a run that ended well or was stopped): X's | JXY-J1, J3b, J6; Y2094-W7 |
| a change of a session window's status | the same rule as the end of a `Run`: Y's alone for a file of one level whose run in view failed, else X's | JXY-J1, J3b |
| a session window's opening | the same | JXY-J3b; Y2094-W3 |
| the Campaign form's note | X's (`campaign` words), whatever the run did | JXY-J1 |
| the Campaign Results line | X's, of the campaign's own deck (read in `ase::ui::campres_run_line`; not driven) | JXY-J1 (the words) |
| the export | X's, of the exported deck (read in `ase::ui::optexport`; not driven) | JXY-J1 (the words) |

Never both at one place for one press: `Run` says X's at its start and Y's at its failed end,
and where Y's stands X's is not there (the line over the bar, the last block of the log, the
status line: each holds one). Never neither where the file lacks something: with the last
line of `ase::ui::netlist_lacks_why` taken out the rows go red (below).

## Rows, and how each was seen red

All in `tests/headless/test_one_level_netlist_says_it_2094.tcl` (item Y's suite: it has the
session, the stand-in simulator and the window). Fixtures: `joinb` (the bench with a block and
a resistor whose value is `tcleval([ol2094_no_such_command])`), `joinc` (a block `cblk` whose
symbol's format has a stray closing brace). The stand-in now stops at a device written with
`?` as both real simulators do (measured: `sim/`, `unknown parameter (?)`, exit 1), and waits
while a file is there so that a row can read the window DURING a run.

| row | arm | what it holds |
|---|---|---|
| JXY-J1 | both | one level of `joinb`: Y's comment is line 2, X's comment below it right above `R2 IN 0 ?`; `netlist_unworked_read` answers X's entry alone; the session: Y's alone (long, short) beside a failed run, X's beside one that did not fail; `campaign`, `results`, `export` X's in both |
| JXY-J2 | both | the whole netlist of `joinb`: no line of Y's, X's sentence in every form |
| JXY-J3a | both | the key and the command: ONE sentence, X's, nothing of Y's; X's short form on the status line |
| JXY-J4 | both | one level of `joinc`: Y's comment, no comment of X's; its whole netlist: X's block comment, no line of Y's |
| JXY-J3b | display | `Netlist and Run`, the key, `Run`, `Run` again, a change of status, a second session window, the cure: which sentence at each place, and how often |
| JXY-J6 | display | as built, the open card below: a complete file of one level with a `?` |
| JXY-J5 | display | the schematic window's status line: Y's short form after the failed `Run`; the menu bar's `Netlist` takes it down (nothing lacking) or puts X's in its place (a value still lacking) |

Seen red, each by lines taken out of a scratch state of the source (backed up, the suite run
on the display arm, the source put back; `git status` showed the suite alone after each):

| taken out | red rows of the join | log |
|---|---|---|
| the early return of Y's sentence in `ase::ui::netlist_lacks_why` | J1, J2, J3b, J6, J5 | `mut.M1.log` |
| the last line of that proc (X's question) | J1, J2, J3b, J6 | `mut.M2.log` |
| the line of `ase::ui::do_run_existing` that says the sentence at the start | J3b, J6 | `mut.M3.log` |
| the line of `ase::ui::log_notice` that keeps the start's sentence out of the end block | J3b | `mut.M4.log` |
| the line of `ase::ui::run_finished` that says Y's sentence | J3b, J6 | `mut.M5.log` |
| the guard `if(!global)` off the call of `netlist_one_level_note()`; the two lines of `netlist_unworked_end()` that take a short form down (one build) | J2, J4, J3b, J5 | `mut.CA.log` |
| the call of `netlist_unworked_block()` in `spice_block_netlist()`; the line of `netlist_unworked_end()` that puts the short form up (one build) | J3a, J4, J5 | `mut.CB.log` |

The two C states were built, run and put back, and the binary was built again from the
committed sources before anything else ran (`make.restore.log`; the suite green on it,
`p5.full.log`). The last three rows of the first table were added or changed after the two C
runs (the stand-in's `?`, the wait, J6); the five Tcl runs were repeated on the last state.

## The roads driven (facts only)

- One level of `joinb`: line 1 the title, line 2 Y's comment, line 6 X's comment, line 7
  `R2 IN 0 ?`. `netlist_unworked_read` of it: `{R2 joinb.sch value {} {invalid command name
  "ol2094_no_such_command"} value}`.
- `Run` pressed on that file, twice: each time X's sentence about the file once in the Command
  window and as the first lines of the Simulation Log, over the bar while the run went on
  (`Status: Running`); at the failed end Y's alone over the bar, once in the Command window,
  alone in the last block of the log, and its short form on the schematic window's status
  line.
- One level of `joinc`: `x1 IN 0 cblk m=` (the token before the stray brace comes out empty:
  the older fault of look L's card, below); no comment of X's. Its whole netlist: X's comment
  where the definition would stand, then `.end`.
- Both simulators (`/usr/bin/ngspice`, the copy of the user's build) on a complete deck of one
  level with `R2 IN 0 ?`: `unknown parameter (?)`, exit 1 (`sim/out.*.log`).

## What ran

- Builds: one serial niced `make` at the start (`make.log`); the two builds of the C states
  with lines taken out and the build back from the committed sources (`make.mutA.log`,
  `make.mutB.log`, `make.restore.log`).
- **Before any change** (`before_nogui.verdict`, `befored.verdict`): without a display
  `test_netlist_block_definition_said_2091`, `test_netlist_value_question_mark_said_2092`,
  `test_generator_name_no_tail_2093`, `test_one_level_netlist_says_it_2094`,
  `test_ase_save_device_current_2095`, `test_ase_outputs_eval`: PASS. On a private display
  the first five (the sixth is registered without a display only): PASS. No red, so nothing
  is a fault of the merge.
- **After** (`after_nogui.verdict`, `after_d.verdict`): the same six without a display and
  five on a display, `test_startup_quiz` on both arms, `test_issue_stamp` without a display,
  `test_home_isolation` on both arms: every one PASS. After the last edit of the suite (the
  bound of the stand-in's wait): `test_one_level_netlist_says_it_2094` without a display, on
  a display and with `--logdir` (`last_nogui.verdict`, `last_disp.verdict`,
  `last_logdir.log`): PASS; `test_suite_watchdog_1403` without a display (it reads every
  registered suite): PASS.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10z5`: `quiz: complete=1`.
  `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- The quiz: the join changes no line of the product, so no proof line moved;
  `test_startup_quiz` reads every proof of the netlist questions of items X and Y against the
  merged source on both arms.
- One small deck on each simulator, one at a time, niced, under the memory ceiling (`sim/`).
- After the last words of issue 2094 were set: `tclsh tests/headless/issue_stamp.tcl` again
  (ok) and `test_issue_stamp` without a display (`fin.verdict`): PASS.
- Waited on the load: 120 s, before that last run (the load read 14 or more); 0 s before
  every other start (it read between 3.5 and 9.3).

## What I did not reach

- The Campaign Results line and the export were read (`ase::ui::campres_run_line`,
  `ase::ui::optexport` ask `netlist_unworked_file_why` of their OWN decks, which are whole
  netlists) and their words are pinned by JXY-J1; no campaign was run and nothing exported.
- The Campaign form's note is pinned by its words (`ase::ui::netlist_lacks_why <key>
  campaign`); the form was not opened.
- Spectre: item Y is SPICE only; the join has no Spectre row.
- A real simulator through the session window on `joinb` (the stand-in follows what both did
  on the small deck).
- Item W is not merged and was not read.

## Confirm cards

None.

## Open cards

### A file of one level that is complete and holds a value written as `?`: the failed end says the one-level sentence alone

**Measured** (row JXY-J6; `sim/`): a bench that brings its block's netlist in itself, the key
for a netlist of the current level, a device whose value's script fails. The file is complete
but for the `?`; both simulators stop at the device. `Run` says item X's sentence, which names
the device, once at its start (Command window, first lines of the Simulation Log, over the bar
while the run goes on). At the failed end the bar, the last block of the log and the schematic
window's status line hold issue 2094's sentence alone: "... If the simulator stopped at a
block that is not defined, Simulation > Netlist and Run writes the whole netlist and runs it."
The condition is not this run's. `Netlist and Run` followed all the same says item X's
sentence at the netlist and over the bar of the run, which stops at the same device.

This is the rule the driver ruled twice for item Y (one sentence beside a failed run of a file
of one level, also when the file lacks a device: rulings R9 and S1), met where the one-level
sentence does not name the cause.

**Options.**
1. As built: one sentence at the failed end. The cause is in that run's first lines and one
   press away.
2. Beside a failed run of a file of one level that ALSO holds a comment of issues 1989, 2012
   or 2092, the bar and the last block of the log hold both sentences on lines of their own
   (as the bar already does for the notices of issues 1949 and 1950), X's first. About ten
   lines in `ase::ui::netlist_lacks_why` and `ase::ui::log_notice`; rows F9, W7, JXY-J1,
   J3b and J6 turn.

**My recommendation: 1.** Nothing is silent, the sentence names the right file, and the cure
it names leads to the cause in one press; 2 undoes a ruling for a road that needs a failing
script AND the one-level key AND a bench that defines its own blocks.

### Older, not the join's: look L's card (`instance-line-without-the-blocks-name-...`)

Met again in `joinc` (`x1 IN 0 cblk m=`). Issue 2091's Limits now point at the look that found
the cause (`/home/analog/gbs15/driver/look10_L.md`, findings F2 and F3). Not built.
