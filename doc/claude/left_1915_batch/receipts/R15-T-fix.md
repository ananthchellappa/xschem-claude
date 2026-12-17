# R15-T, part 2: a line of the simulator's run log is never quoted as the reason of a failure (issue 2325)

Builder of item T, part 2 only, twelfth round, fourth batch, second half. Copy `/home/analog/g15t` (a linked
worktree at `fa0ac9044`), nothing committed. Started 15:59:22 by `date` on 16 December 2026, ended 17:05; of
that about 21 minutes were waits at the guard. The times below are by `date`. Part 1 of the item (the Global tab) is not in this copy and not in this receipt.

**Procs changed**: `opa::_gist` (`src/opa.tcl`); `ase::backend::ngspice::run_error_line` (`src/ase.tcl`: the
proc `run_error_line` inside `namespace eval ase::backend::ngspice`). No proc's arguments changed, none was
added, no C function, no sentence of the product. `ase::run_first_error` is as it was (it needed nothing).
Beside them: the comment above each of the two procs, one question in `src/startup_quiz_bank.tcl`
(`run-log-line-is-never-the-reason`, topic `Simulation Log`: the topic's second question), the suite
`tests/headless/test_run_log_lines_passed_over_2325.tcl` and its line in each list of
`tests/run_regression.tcl`, the issue file
`doc/claude/issues/2325-a-line-of-the-simulators-run-log-is-never-quoted-as-the-reason-of-a-failure.md`.
One bullet in `doc/claude/TEST_LESSONS.md` (section 1, after the bullet about a stand-in simulator that
outlives xschem), since 18:42 in a measured form. What changed after the second reading is in the last section but one of this receipt; the text
above it is as it was handed back at 17:05, and where the two differ that section holds.

**Every line that changed in the two procs**
1. `opa::_gist`, its first line `set t [string trim "[dict get $answer stderr]\n[dict get $answer reply]"]`
   became two: `set t "[dict get $answer stderr]\n[dict get $answer reply]"` and
   `set t [string trim [join [lsearch -all -inline -not -regexp [split $t \n] {^Run: }] \n]]`.
   The rest of the proc is as it was. For a text with no such line `t` is byte for byte what it was.
2. `run_error_line`, in the loop that joins a line ended in a colon to the next one:
   `if {$u ne {}} { append t " $u" ; break }` became
   `if {$u ne {} && ![regexp {^Run: } [lindex $lines $j]]} { append t " $u" ; break }`.

## What is built

The card `ngspice-run-log-in-batch-mode-read-now-measured-later` (the decisions page's seq 258, the driver's
decision under the user's delegation of 11 December): the two places that quote one line of the simulator's
output pass over a line that begins `Run: `, so each says what it says with the log off. The log is not
switched off and not filtered anywhere else.

### Measured first, in the brief's order (probes, decks and logs in `/home/analog/gbs15/R15/T/`)

The simulators, named by path: the newest build
`/home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice` (sha256 `4e54c3d39460d235...` at 16:00 and
again at 16:24; run where it stands, nothing written there), the fork's earlier build
`/home/analog/gbs15/R9/simbin/ngspice` (`8d47d9156445da93...`), stock `/usr/bin/ngspice`
(`25b6a73fafd9b489...`). Every start by hand: `env -u DISPLAY`, input from the null device, `timeout 60`,
`HOME` a folder of mine with `set num_threads=2` in its `.spiceinit`, the working folder mine.

1. **The first error line** (`m1/`: the decks `d1` to `d10`, `run.sh` folds the two streams into one pipe as a
   run of ASE-L does, `ask.tcl` cuts `run_error_line` and `ase::run_first_error` out of a tree's `src/ase.tcl`
   and asks them about each log).
   - Where the streams fall: on the newest build each `Run: ` line is flushed and takes with it what the
     standard output held, so every line stands where it was printed (`out/d4_ctl.v55.log`). On stock the
     standard output of a batch run comes late: `No. of Data Rows : 59` stands after
     `ERROR: fatal error in ngspice, exit(1)` (`out/d4_ctl.stock.log`). The end line of an analysis that
     failed stands right after its error text, one empty line between (`doAnalyses: tf: no node named
     'nonode': ...`, empty, `Run: end tf, iterations 0, ...`).
   - Eight decks that fail, the newest build with the log on and with `-D norunlog`: the same first error
     line each time (`ans.v55.txt` against `ans.v55off.txt`). All 41 logs of the folder, the unrepaired
     `src/ase.tcl` of `/home/analog/g15base` against the repaired one: the same answers (`ans.base.txt`,
     `ans.after.txt`).
   - No error line of ngspice itself was found that ends in a colon and has the log's line next: the lines of
     that shape in the fork's source (`/usr/bin/grep` over `src/`, read only) each print the line they mean in
     the same call or the next statement, on the same stream. A control section that echoes
     `Error: ...:` and ends with `quit 1` is followed by `ngspice-55 done`, not by a line of the log
     (`out/d9_echo.v55.log`). So on these builds the join is reached only by a line that brings no line of
     its own (a code model's message, text a deck prints). The suite's rows A1 and A2 are such a text, with
     the log's lines shaped as the newest build prints them.
2. **`opa::_gist`** (`m2/gist.tcl`: a resident ngspice started by `src/opserver.tcl` under plain `tclsh`,
   the proc cut out of `src/opa.tcl`; one output file per server).
   - The newest build in the fifo way (batch mode): the first answer holds the five lines before the deck,
     and the gist was `Run: version ngspice-55, built Sun Dec 13 13:02:24 UTC 2026, features KLU OSDI XSPICE
     CIDER OpenMP` (`gist.v55fifo.out`). An operating point's answer holds `Run: begin op` (the first time)
     and `Run: end op`; the gist there was `Doing analysis at TEMP = 27.000000 and TNOM = 27.000000`, as on
     stock.
   - The newest build as the OP Analyzer starts it by itself (the pipe server): no line of the log, also
     with `set runlog` in the start-up file of my folder `home2` (no circuit was loaded in that probe, so
     no analysis ran: the log around an analysis on the pipe server is not measured, see the gaps).
   - The wrapper in front of stock, the fifo way: the gist of the first answer was `Run: version ngspice
     behind a run log wrapper, features none`.
3. **`result_casemode`** (`m1/casemode.tcl`: the proc cut out, asked about measured logs). A run with
   `-D casemode=distinguish` says so in its first line on both fork builds, log or no log; the `Run: cmd`
   line adds nothing. The one log where the line changes the answer: two case words with `distinguish`
   first and `preserve` last. The simulator prints no warning line (the last word holds), the `Run: cmd`
   line holds the first, the rule answers `distinguish` with its sentence. xschem writes that command line
   only for a registered simulator whose own arguments hold the first word while its case mode is
   `preserve` (`ase::run_filter_args` keeps a `-D` of the entry). **Measured as safe for every command line
   xschem composes from a consistent entry, and left**: nothing built (the driver's choice 2 below).
4. **The wrapper** (`wrap/ngspice`, bash): in batch mode it prints five lines before the deck (one holds
   the command line, one the working folder), a line after `Doing analysis at TEMP ...`, a line after
   `No. of Data Rows ...` and a line at exit, in front of `/usr/bin/ngspice`. The real program takes the
   wrapper's place as a process (`exec`), so a signal and the exit status are its own and the operating
   point server's guard needs nothing of it. The probing suites behind it (its folder first on the search
   path), on the repaired code: `test_sim_probe` 44, `test_opa_engine` 390 (and 303 with
   `OPA_TEST_TRANSPORT=fifo`), `test_ase_log_last_line_names_the_door_2014` 13 on the display arm: all
   pass. The same suites on the newest build by itself are in the table below.
5. **A run that ends with status 1 and results present** (`m3/exit1.tcl`, inside xschem with no display
   through `gated_xschem.sh`; a divider, a transient that works and a noise row on `v(nonode)`): see the
   issue file's Open 3 for the lines. The newest build, the earlier build and stock all end with status 1
   and the transient alone in the results file; only the newest build gets a first error line. The run's
   log file holds the log's lines (12 in `m3/v55/div_ase.log`). Nothing built.

### The rows, and how each was seen red

`tests/headless/test_run_log_lines_passed_over_2325.tcl` (19 checks). Seen red twice in this copy on the
`--nogui` arm: at 16:13 with the two procs still unrepaired (`T/red_nogui.out`, the suite then without its
rows D: `RESULT: 7 FAILED (10 passed)`), and at 16:31 with the finished suite and the two cures taken out by
hand for that one run and put back byte for byte after it (`T/red2_nogui.out`: `RESULT: 8 FAILED (11
passed)`; the cured files were kept in `T/cured/` and compared with `cmp` afterwards). Red: A1, A2 (the join
took `Run: end tran, ...`), B1, B2, B3, B4 (the reason was `Run: start 2026-12-16 10:00:00, pid 4242, cwd
/home/u/work/error_amp/simulation`), C4 (a real resident ngspice behind the wrapper: the reason of its first
answer was a line of the log), D1 (a run of ASE-L on a stand-in simulator: the Command window was told
`ase: the simulator's first error line: Error: the code model of a1 stopped the analysis: Run: end tran,
accepted 3, rejected 0, iterations 9, elapsed 0.000 s, cpu 0.000 s`). Green before and after, as guards: A3
(four error texts of the simulator itself with the log round them), A4, A5, B5, B6 (only a line that BEGINS
with the word is passed over), C1, C2, C3, C5, C6 (real runs behind the wrapper), D2 (the run's log file
keeps every line of the log). The rows A and B compare each answer with the answer for the same text without
the log's lines. No row holds a figure of a simulator; the rows C write the wrapper into the suite's scratch
folder and put it in front of whatever ngspice is on the search path (the suite calls
`test_sim_registry_isolate`, so nothing it registers reaches a file); the rows D read what `ase::echo` is
given by `ase::run_done` after `ase::run_deck`, not the window.

### What changed that nobody asked for

- A line of a deck's own that begins `Run: ` at its first column is passed over at both places too, on every
  simulator, also on one that prints no log; what is then said after an error line that ends in a colon is
  the next line that is not passed over (the issue's first three Limits).
- An answer that holds nothing but lines of the log gives the OP Analyzer no reason: the sentence of a load
  that failed then leaves its last colon out, the others end in `: ` with nothing after, as each does for an
  empty answer.
Nothing else: a text with no such line is read byte for byte as before at both places.

### The states beside the item

- Stock ngspice and the fork's earlier build (no log): the answers are as before (`ans.base.txt` against
  `ans.after.txt`; rows A3 to A5, B5, B6).
- No display: every row runs there. With the session log on (`--logdir`): the same 19 checks.
- A second ASE-L session, a campaign, Re-run Point: `ase::run_first_error` is asked once per run that
  failed, by `ase::run_done`; the registered suites that hold its sentence passed on both arms (below).
- An older file: a log written before the newest build holds no such line and reads as it did.

## Runs on the copy as it stands at the end

Every start behind `ok_to_run.sh` at `nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t15/t`, `env -u DISPLAY
AUDIT_DISPLAY=private`, through `tests/headless/run_suites.sh` (the probes through `gated_xschem.sh` or as
said above), one at a time. The `ngspice` on the search path was the newest build in every run not marked
otherwise. The guard held five starts of suites for the load, 660 s in all (its own lines in `T/runs/*.verdict`); no HOLD
file was up. A sixth start, a probe, was held from 16:52 to 17:02 by a load of 21 to 27 and never began: see
the gaps.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_run_log_lines_passed_over_2325` | PASS 19 | PASS 19 | PASS 19 |
| `test_ase_campaign_relative_include_1929` | PASS 34 | PASS 38 | |
| `test_ase_campaign_says_why_1947` | PASS 7 | PASS 17 | |
| `test_ase_campaign_while_running_1939` | PASS 13 | PASS 22 | |
| `test_ase_stopped_run_and_exit_1964` | PASS 15 | PASS 20 | |
| `test_opa_mismatch_sigma_2282` | PASS 62 | PASS 73 | |
| `test_ase_log_last_line_names_the_door_2014` | PASS 4 | PASS 13 (*) | |
| `test_sim_probe` (in no list) | PASS 44 | | |
| `test_opa_engine` (`hcases` alone) | PASS 321 | | |
| `test_opa_window` | | PASS 128 (*) | |
| `test_ase_core` | PASS 698 | PASS 698 (*) | |
| `test_issue_stamp` | PASS 102 | PASS 102 | |
| `test_home_isolation` | PASS 123 | PASS 123 | |
| `test_startup_quiz` | PASS 809 | PASS 894 | |
| `test_ase_saved_results_1705` | PASS 85 | PASS 98 | |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | |
| `test_registered_banner_1626` (`hcases` alone) | PASS 10 | | |
| `test_suite_watchdog_1403` (`hcases` alone) | PASS 40 | | |
| `test_no_untitled_litter` | PASS 30 | PASS 31 | |

Every figure in the table is of a run made after the last change to `src/` (16:31, when the cures were put
back); the new suite's is of 16:51, after its last line changed. The three figures marked (*) are of the
second run of that suite on that arm (16:47 to 16:50); the first, at 16:17 to 16:29, gave the same count.

The `skip:` lines of these runs: none in the new suite on any arm. `test_opa_engine` on the newest build
names the rows DP0 to DP6 (`the rows DZ ran on an ngspice whose reset is safe already`); the 1929 suite's G1
to G4 and the 2014 suite's D1 to D8 need a display on the `--nogui` arm; `test_no_untitled_litter` names its
row G1 (not started by `tests/run_regression.tcl`) and, with no display, X2217-Q3.

Other simulators, `--nogui` unless said, on the repaired code: behind the wrapper in front of stock
`test_sim_probe` PASS 44, `test_opa_engine` PASS 390 (no `skip:` line), with `OPA_TEST_TRANSPORT=fifo` PASS
303, `test_ase_log_last_line_names_the_door_2014` PASS 13 (display). `test_opa_engine` with
`OPA_TEST_TRANSPORT=fifo` on the newest build: **3 FAILED (300 passed)**, rows E10d, E10e, G9: finding F1
below, not the log's and not this change's.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `git -C /home/analog/dev/xschem-claude
merge-base --is-ancestor fa0ac9044 fluid-editing`: yes. `/home/analog/gbs15/R15/check_lists.tcl`: two
terminators, no entry twice, the bank complete.

## Gaps I know of

- **Not driven in the user's form, door by door** (everything here was a script, nothing keys and clicks, and
  no start with the user's start line):
  - the OP Analyzer's window with a load that fails on the newest build in batch mode: only `opa::_gist` on
    real answers;
  - the Command window after a run from the ASE-L session window: row D1 reads what `ase::echo` is given
    after `ase::run_deck` on a stand-in simulator; the registered suites that hold the sentence passed on
    the display arm with the newest build's log in every one of their real runs;
  - the Simulation Log window with the log's lines in it;
  - what the session window shows and plots after a run that ends with status 1 and results present.
- The probing suites ran behind the wrapper on the repaired code only, not on the unrepaired code.
- The log around an analysis on the pipe server with `set runlog` is not measured: the first probe loaded
  no circuit, and the second (`m2/gist_pipe.tcl`, written, never run) was held by the load for ten minutes.
- Finding F1 was seen on the repaired code only (three simulators); the same arm was not run on the
  unrepaired code (held by the same load). `opa::_gist` supplies only the words after `no operating point:`
  in those rows' values; the state they expect is not its doing.
- The suites of every other part of `src/ase.tcl` and `src/opa.tcl` were not run: only the family and the
  fences named in the table. The suites in the table were found by `/usr/bin/grep -rl` over `tests/` for
  `opa.tcl`, `_gist`, `run_error_line`, `run_first_error` and `first error line`; no suite quotes a text
  this change respelled (no sentence of the product changed).
- One key further on (`u`, the redo, the Delete key, the key `q`, the session log given again): the item
  has no gesture and writes no line of the session log; not applicable, nothing driven.
- What I searched before building (questions the user kept): `/usr/bin/grep -rli 'run log\|runlog\|norunlog'`
  and `'_gist\|first error line'` under `doc/claude/issues`, and `tests/headless/owed.sh show` (read only):
  no issue and no owed entry is about a line of a run log shown as a reason.

## Findings

### F1 LOW, older, beside the item: three rows of `test_opa_engine` are red in the fifo way on a fork build
`OPA_TEST_TRANSPORT=fifo tests/headless/run_suites.sh --nogui test_opa_engine` with a fork build as the
`ngspice` on the search path: E10d, E10e and G9 fail (`{ready 0.3 0 0 {no operating point: Error: parameter
'p_l' not found,} ...}` where the row expects the size put back). Seen the same on the newest build, on the
newest build with its log off (`-D norunlog`, `T/nolog55/ngspice`) and on the fork's earlier build
(`T/runs/v55fifo.verdict`, `nolog55fifo.verdict`, `v54fifo.verdict`): so not the log's. The rows make an
ngspice whose reset is safe lose its circuit (`remcirc`); in the fifo way the answer after it holds none of
the texts `opa::_solved` knows a lost circuit by. Behind the wrapper in front of stock the arm passes. Not
cured: not on this item's road.

### F2 LOW, older: with no line that looks like an error the OP Analyzer's reason is the first line printed
`Doing analysis at TEMP = 27.000000 and TNOM = 27.000000` after an operating point, `Note: No compatibility
mode selected!` for a first answer, with the log on or off (`m2/gist.stockfifo.out`). Written in the issue's
Limits; not cured.

### F3 LOW, older: the sentence before a noise run on a node nothing defines, and no first error line on two simulators
Measurement 5: ASE-L says before the run that ngspice `answers a missing node with a full spectrum of numbers
rather than failing`; the run then failed on all three simulators for this bench (status 1). On stock and the
earlier build the log's only error text is `Internal Error: incomplete CKTunsetup(), this will cause serious
problems, please report this issue !`, which `run_error_line` quotes for no run. See the issue's Open 3.

## What the driver must decide

1. **The pass-over in `run_error_line` is built though no error line of ngspice itself reaches it** (the
   card and the brief name the cure; the measurement found only text that is not the simulator's own). The
   other option: take the one condition out and keep the case as a Limit.
2. **`result_casemode` is left as it is** (measured as safe but for a registered entry that contradicts
   itself: a `-D casemode=distinguish` of its own with the case mode `preserve`). The other option: the case
   rule passes over the log's lines too (one more proc of `src/ase.tcl`).
3. **Only a line that begins `Run: ` at its first column counts as a line of the log**, at both places. The
   other option: after blanks too.
4. **The wrapper is text inside the suite**, written into its scratch folder at each run, not a file of the
   tree. The other option: a launcher file under `tests/headless/` (it would need an entry for row G2 of
   `test_home_isolation`).
5. **The tip question** is a false statement (`kind myth`) under the topic `Simulation Log`. The other
   option: a true statement under another topic.
6. **Measurement 5 (status 1 with results present): nothing built**, three choices in the issue's Open 3.

## Join

No proc of a neighbour is touched. In `src/ase.tcl` the hunk is the one line of `run_error_line` named above
and five comment lines above the proc (in the rule's point 3); in `src/opa.tcl` the hunk is the head of
`opa::_gist`. After a join, `/usr/bin/grep -c '{^Run: }' src/ase.tcl src/opa.tcl` must answer 1 for each
file. The quiz question sits after `ase-notice-in-simulation-log`; its proof quotes
`[regexp {^Run: } [lindex $lines $j]]` of `run_error_line` and `-not -regexp [split $t \n] {^Run: }` of
`opa::_gist`.

## After the second reading (the pass of 18:19 on 16 December)

The second reader's report is `/home/analog/gbs15/driver/verify15_T2.md`, the driver's decisions on it
`/home/analog/gbs15/R15/rulings15_T2.md`. The two cures are byte for byte as they were: no line of a proc changed.

**What changed**
1. The suite, two rows (now 21 checks): A6 (`run_error_line`: a next line that begins `run: ` or `RUN: ` is
   joined as before) and B7 (`opa::_gist`: such a line is read as before, as the line that looks like an error
   and as the first line), and one sentence of its header. Seen red first: the suite's text run inside the
   copy's xschem with both matches made blind to capitals IN MEMORY (`T/red3.tcl`: `regexp -nocase` in
   `run_error_line`, `-nocase -regexp` in `opa::_gist`; no file of the tree touched), 18:35:20:
   `RESULT: 2 FAILED (19 passed)`, the two rows A6 and B7 and no other (`T/runs/r1red.N.out`; A6 said the
   error line alone, B7 said `ok` and `second`). With the match as built they pass (below).
2. The issue file. Limits: the first Limit is now three, one sentence each (the pass-over holds on every
   simulator, also on one that prints no log, whoever printed the line; a deck's own line that begins so is
   passed over too; what is said after an error line that ends in a colon is the next line that is not passed
   over, which after `quit 1` is the simulator's closing words and no reason: written once, and the older
   sentence about `quit 1` in the next Limit is gone); a new Limit for a line of the log that does not stand
   at the first column of the folded log (built by hand only). "What a designer did and saw" and "What it does
   now" name the pipe server with `set runlog` beside batch mode, and say "for everything the simulator itself
   prints" where they said that each place says what it says with the log off. A fourth Open entry (which
   lines count as lines of the log: every line that begins so, or only those whose second word the log prints
   today); the stamp says `open=4`.
3. The comment above `opa::_gist`: where the lines come from (a build that keeps such a log, in batch mode by
   itself and on the pipe server where the start-up file turns the log on), no count, and that a line that
   begins so is passed over whoever printed it.
4. The tip question `run-log-line-is-never-the-reason`: the statement says "An ngspice build that keeps a run
   log" (no "of the fork", no "in batch mode"); the explanation says such a line is never the first error line
   in the Command window and never the OP Analyzer's reason, and names batch mode and the pipe server. After
   folding blanks the statement is 200 characters and the explanation 406 (the budgets are 240 and 420); the
   topic `Simulation Log` holds two questions; the proof's three terms are as they were.
5. `doc/claude/TEST_LESSONS.md`: the bullet stays, now saying what was measured. It was taken out at 18:21 (it said of
   its own premise "not tried") and put back at 18:42 after the measurement: `T/m4/measure.tcl` under plain
   `tclsh` starts the tree's `src/opserver.tcl` in the fifo way on two wrappers of mine whose "simulator" is a
   `sleep 25` (it serves nothing and ends by itself), stops the server and reads `/proc` three seconds later
   (`T/m4/measure.out`, 18:41:42). A wrapper that stays as the parent: `wrapper=gone simulator=alive(sleep)`.
   A wrapper that `exec`s: `wrapper=gone simulator=gone (same process: 1)`. The bullet's sentence about the
   exit status and the filter's last line names the rows that read them (C1, C2). The first text is kept in
   `T/lesson_taken_out.txt`.

**Runs of this pass** (each start behind the guard, `TMPDIR=/home/analog/t15/t`, one at a time)

| run | verdict line | time |
|---|---|---|
| the suite, both matches blind to capitals in memory, `gated_xschem.sh --nogui` | `RESULT: 2 FAILED (19 passed)` (A6, B7) | 18:35:20 |
| `test_run_log_lines_passed_over_2325` `--nogui` | `RESULT: ALL PASS (21 checks)` | 18:35:21 |
| the same, display | `RESULT: ALL PASS (21 checks)` | 18:35:23 |
| the same, `--logdir` | `RESULT: ALL PASS (21 checks)` | 18:35:24 |
| `test_startup_quiz` `--nogui` | `RESULT: ALL PASS (809 checks)` | 18:35:39 |
| the same, display | `RESULT: ALL PASS (894 checks)` | 18:37:30 |
| the same, `--logdir` | `RESULT: ALL PASS (894 checks)` | 18:39:18 |

The guard held the first start for 780 s, two later ones for 60 s each and the measurement of the lesson for
120 s (the load; no HOLD file). No
`skip:` line in the new suite on any arm. Not run in this pass: the family and the other fences (no line of a
proc changed; the comment above `opa::_gist` and the bank's one entry did), and none of the second reader's
held jobs.

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `tclsh /home/analog/gbs15/R15/check_lists.tcl
/home/analog/g15t`: two terminators, no entry twice in either list, the bank complete.

**What I chose in this pass**
1. The sentence of the decisions' points 1 (c) and 5 stands once, as a Limit of its own (the third), between
   the Limit about a deck's own line and the one about ngspice's own error lines.
2. The other option of the match (only the log's own second words) is an Open entry of the issue file, so the
   stamp counts four. The other way: say it in the Limits only and keep three.
3. The tip question's statement names where the lines stand ("before a deck and round each analysis") in place
   of "in batch mode"; the explanation carries batch mode and the pipe server.
4. The lesson was measured and kept, not taken out (the decisions allow either). The stand-in for the
   simulator is a `sleep`: no simulator was left without a parent; the `sleep` of the first wrapper ended by
   itself.

**About this pass's runs.** No `kill`, `pkill` or `killall`; nothing timed out; every task of mine ended by
itself. One queue (`T/queueR.sh`: the red run, the suite's three arms, the tip suite's three arms) and after it
the one measurement of the lesson, each start behind the guard with my `TMPDIR`, one process tree at a time;
`issue_stamp.tcl` and `check_lists.tcl` under plain `tclsh`. No simulator was started in this pass but by the
suite's own rows C. Nothing written outside the copy and `/home/analog/gbs15/R15/T/`; `/home/analog/t15/t` is
empty; no autosave file in the copy. `/tmp/Xschem.log*`, read only: the newest is now `16 17:47:34
/tmp/Xschem.log.1`, written between my hand-back of 17:05 and this pass, whose first start was at 18:35 and
had my `TMPDIR` as every one of mine: not a start of mine. `src/ase.tcl` is byte for byte the file of 16:31 (`cmp` with `T/cured/ase.tcl`); in `src/opa.tcl` the
proc `opa::_gist` is as it was and the comment above it changed. Pass: 18:19 to 18:45 by `date`, of that
about 17 minutes at the guard.

## About my own runs

- No `kill`, `pkill` or `killall`; no run of mine timed out or stood at a box. One background task of mine
  (the probe that the guard held from 16:52) was ended with the harness's TaskStop at 17:02 while it slept in
  the guard: it had started nothing. Nothing of mine was running at 17:02 (`ps`). No agent of my own.
- Every start behind the guard, one process tree at a time (five queues of suites, each one script that
  starts the next suite when the one before has ended; the probes by hand between them).
- No start on the user's screen: every xschem through `run_suites.sh` or `gated_xschem.sh` with `env -u
  DISPLAY AUDIT_DISPLAY=private`; the simulators by hand with `env -u DISPLAY`.
- Nothing written in an ngspice tree (each simulator run with a working folder of mine; the newest build's
  source was read with `/usr/bin/grep`), in `~/.xschem`, in `~/.spiceinit` (my runs by hand had `HOME` set to
  `T/home` or `T/home2`; the probe inside xschem wrote `set num_threads=2` into the throwaway test home under
  my `TMPDIR`, after checking the path), in another tree, or in `/tmp/Xschem.log*`. No schematic was loaded
  for editing or saved.
- `/tmp/Xschem.log*`, read only: newest before my first start `16 15:13:30 /tmp/Xschem.log.8` (1099 bytes);
  at the end `16 16:05:54 /tmp/Xschem.log.8` (1129 bytes). That write is not of a start of mine: my first
  xschem started after 16:12 (the red run), every xschem of mine had `TMPDIR=/home/analog/t15/t`, and between
  16:02 and 16:06 I ran only plain `ngspice -b` and `tclsh`. Somebody else's session wrote it.
- The issue file's Limits were reworded at 16:58, after the last run of `test_issue_stamp` (16:35): the stamp
  line did not change and `tclsh tests/headless/issue_stamp.tcl` answered `ok (0 problems)` after the edit.
- Autosave files in the copy (`*~.sch`, `*~.sym`, `tests/headless/.scratch` left out): 0 at the start, 0 at
  the end. `git status --short` at the end: the five changed files and the three new ones named at the top.
- For one run at 16:31 the two cures were taken out of `src/ase.tcl` and `src/opa.tcl` by hand (to see the
  finished suite red) and put back from copies in `T/cured/`; `cmp` answered equal for both.
- Left in `/home/analog/gbs15/R15/T/`: the probes and their outputs (`m1/`, `m2/`, `m3/`), the wrapper
  (`wrap/ngspice`), two helper programs for a comparison (`nolog55/ngspice`, `v54bin/ngspice`, a link), the
  queues and their verdicts (`runs/`), the two throwaway homes (`home/`, `home2/`, each a `.spiceinit`),
  `cured/`. `/home/analog/t15/t`: empty at the end (every throwaway test home was removed by its own run).
- A `/tmp/xschem_emergencysave_*` folder: none looked for, none removed; no start of mine ended on a timeout.

## The closing read and the last pass (16 December)

The closing read found the cures untouched and every ruling of the second reading met: no high and no medium
finding, three low ones about the papers. It ran the user's form before and after the change at 1920x1080 with the
newest build behind the link (a transistor size no model bin takes, set through the session's own write path): the
form and the Command window said the same both times, and no line of the run log was in either. It also saw the
first cure's case with a real simulator: a `filesource` code model whose file is not there and whose name ends in a
colon. With the newest build and its log on, the first error line by the rule of before ended in the run's end line
of the log; now it ends at the colon, as with the log off, the fork's earlier build and stock 45.2.

The last pass is text only: the fourth Open entry of the issue file says in plain sentences what a designer sees
under the other option; the issue file names the real case; the lesson in `doc/claude/TEST_LESSONS.md` says that the
measurement was made with the server started the fifo way and what rows C1 and C2 read. `issue_stamp.tcl`: ok.

Older, beside the item, not changed here: for a size no model bin takes, the Command window's first error line is
the device's own line, cut at its length bound; the simulator's reason is the next line of the log and is not
shown. Noted for a later batch.
