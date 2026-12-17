# 2325 — A line of the simulator's run log is never quoted as the reason of a failure

**STAMP:** `v1 claim=fixed tree=fa0ac9044 stamped=2026-12-16 fix=taken open=4`

Item T, part 2, of the fourth batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`. Built on the driver's decision of 14 December 2026 (the
decisions page's entry seq 258), under the user's standing delegation of 11 December; the
user can still overrule it. Receipt: `doc/claude/left_1915_batch/receipts/R15-T-fix.md`.

## What a designer did and saw

The newest build of the ngspice fork (ver_55) keeps a run log: lines on the standard
output that begin `Run: `. It prints them in batch mode by itself, and on its pipe server
where the start-up file holds `set runlog`. Some stand before the deck is read
(`Run: version`, `Run: exe`, `Run: host`, `Run: start` with the working folder, `Run: cmd`
with the whole command line), one or two where an analysis begins (`Run: begin tran, temp
27, ...`), one when it has returned (`Run: end tran, accepted 59, ...`), and one or two at
exit (`Run: end run, ...`, `Run: rawfile ...`). Where that build is the `ngspice` a
session finds, the log is in every run ASE-L makes. Stock ngspice 45.2 and the fork's
earlier build print none.

Two places of xschem quote ONE line of what the simulator printed, as the reason of a
failure, and each could quote a line of that log.

1. **The OP Analyzer's reason.** Its sentences `the models could not be loaded: ...`,
   `ngspice reports no values for the device ...: ...`, `no operating point: ...` and the
   mismatch row's end in one line of the simulator's answer: the first that looks like an
   error (it holds `error`, `fail`, `no such`, `unknown` or `could not`), else the first
   line. A resident ngspice run in batch mode (the way the OP Analyzer keeps a stock ngspice
   running; on the newest build it is taken only when the pipe server is switched off)
   prints the lines that stand before the deck at the head of its first answer. Measured on the
   newest build in that way: the reason read from the first answer was
   `Run: version ngspice-55, built Sun Dec 13 13:02:24 UTC 2026, features KLU OSDI XSPICE CIDER OpenMP`.
   And a line of the log that holds one of those words was taken for the error: the
   `Run: start` and `Run: cmd` lines name the working folder and the deck, and a cell named
   `error_amp` puts the word in both. On the pipe server (the way the OP Analyzer starts the
   newest build by itself) with `set runlog` in the start-up file the answer of the load
   holds those lines: measured in a folder named `error_amp`, the reason read from it was
   the `Run: start` line with that folder's path.
2. **The first error line of a failed run** (the Command window's
   `ase: the simulator's first error line: ...`). An error line that ends in a colon is
   joined to the next line that is not empty (`Error on line 4 or its substitute:` and the
   line it means). The newest build prints `Run: end <analysis>, ...` right after an
   analysis' error text, so an error line that ends in a colon and brings no line of its
   own was joined to it. Measured with a stand-in simulator that prints such a text, run by
   ASE-L: the Command window was told `ase: the simulator's first error line: Error: the
   code model of a1 stopped the analysis: Run: end tran, accepted 3, rejected 0, iterations
   9, elapsed 0.000 s, cpu 0.000 s`. No error line of ngspice itself was found that does
   this (see Limits): the case is a line of a code model's or of a deck's own. Seen with a
   real simulator on 16 December: a `filesource` code model whose file is not there and
   whose name ends in a colon. With the newest build and its log on, the first error line
   by the rule of before was `Instance: a1 Message: cannot open file nofile_here: Run: end
   run, elapsed ...`; with that build's log off, with the fork's earlier build and with
   stock 45.2 it was `Instance: a1 Message: cannot open file nofile_here:`, which is what
   the newest build with its log on is told now. (The line of the log behind the message
   is there the run's end line: the code model ends the run.)

## What it does now

Both places pass over a line that begins `Run: `, so for everything the simulator itself
prints each says what it says with the log off. The log itself is not touched: its lines stay in the run's log file (read there after
a run of ASE-L on the newest build), and xschem adds no switch to the simulator's command
line.

- The OP Analyzer's reason (`opa::_gist`) is the first line that looks like an error among
  the lines that are not of the log, else the first of those lines. An answer that holds
  nothing but lines of the log gives no reason, as an empty answer does.
- The first error line (`run_error_line` of the ngspice backend, said by
  `ase::run_first_error`) joins a line that ends in a colon to the next line that is neither
  empty nor a line of the log; with only lines of the log after it, it is said alone.

Measured before the change, on the newest build (sha256 `4e54c3d39460d235...`, as it stood
at 16:00 on 16 December 2026), the fork's earlier build and stock 45.2:

- Each `Run: ` line is written whole and at once, and with it whatever the standard output
  still held. In the folded log of the newest build every line stands where it was printed.
  On stock ngspice the standard output of a batch run reaches the log late: a
  `No. of Data Rows : 59` stood after the closing `ERROR: fatal error in ngspice, exit(1)`.
- Decks that fail (a model that is not there, a parameter that is not defined, an
  operating point that is not found, an analysis on a node nothing defines in a control
  section and as a card, a measure that fails, a transient that stops, a control section
  that echoes an error line of its own) gave the same first error line with the log on and
  with it off (`-D norunlog`), before the change and after it.
- With `-D casemode=distinguish` on the command line the simulator says so itself in its
  first line (`Warning: casemode 'distinguish' is experimental. ...`), log or no log; the
  `Run: cmd` line then holds the word too and changes nothing (see Limits for the one
  command line where it would).

`tests/headless/test_run_log_lines_passed_over_2325.tcl` holds the rows: both places on
texts shaped as the newest build prints them, each compared with the same text without the
log's lines; real runs behind a wrapper that the suite writes into its scratch folder and
that prints such lines in front of whatever ngspice is found; and a run of ASE-L on a
stand-in simulator, read at what the Command window is told (it now says `ase: the
simulator's first error line: Error: the code model of a1 stopped the analysis: tran
simulation(s) aborted`) and at the run's log file, which keeps every line of the log.

## Limits

- **A line that begins `Run: ` at its first column is passed over at both places on every
  simulator, also on one that prints no log, whoever printed it.**
- **A line of a deck's own that begins so is passed over too** (a control section's
  `echo "Run: 3 of the sweep gave v(out) below 0.4"`); a line that holds the word further
  in, after blanks, in small letters or all in capitals is read as before.
- **After an error line that ends in a colon, what is said with it is the next line that is
  not passed over; where a control section ends the run with `quit 1` right after, that
  line is the simulator's closing words (`ngspice-45.2 done` on stock, `ngspice-55 done` on
  the newest build), which are not a reason.**
- **No error line of ngspice itself was found that the first error line joined to a line of
  the log.** The simulator's own error lines that end in a colon (read in the fork's
  source on 16 December) each print the line they mean at once, on the same stream.
  The pass-over holds the rule for a line that does not and is the last thing an analysis
  prints (a code model's message; seen with a real simulator for a `filesource` whose file
  is not there).
- **A line of the log that does not stand at the first column of the folded log is not
  passed over**: it can follow a transient's progress text on one line; built by hand only,
  not seen with a real simulator.
- **A log line is not looked at for what it could tell.** The line `Run: begin ...` names
  the tolerances and the solver a run used; nothing in xschem reads it.
- **With no line that looks like an error the OP Analyzer's reason is the first line the
  simulator printed**, whatever it is: `Note: No compatibility mode selected!` for a first
  answer, `Doing analysis at TEMP = 27.000000 and TNOM = 27.000000` after an operating
  point. That is as it was, with the log on or off.
- **The case rule of a result still reads the whole log, the `Run: cmd` line included**
  (`result_casemode`). It differs from a run with the log off for one command line only: a
  registered simulator whose own arguments hold `-D casemode=distinguish` while its case
  mode is set to `preserve`. The simulator takes the last such word (measured by hand: the
  two words in that order, and the warning line of a case sensitive run is not printed),
  the `Run: cmd` line holds the first, and the case rule, asked about that log, answers
  `distinguish` and says `this log says the simulator ran with casemode=distinguish although
  the run asked for 'preserve'`: output names are then matched case sensitively. Not driven
  through a run of ASE-L. Left as it is (Open 2).
- **The OP Analyzer's window was not driven with a load that fails on the newest build in
  batch mode**: the reason was measured on the real first answer of a resident ngspice and
  on what a request under way gets back when ngspice ends.

## Open (the user's to decide)

1. **The pass-over in the first error line is built although no line of ngspice itself
   needs it.** Built: one condition in the join. The other option: leave the join as it
   was and keep the case as a written limit.
2. **The case rule and the `Run: cmd` line** (the Limit above). Chosen: left, the one
   command line that differs is a registered entry that contradicts itself. The other
   option: the case rule passes over the log's lines too.
3. **A run that ends with a non-zero status and results present**: measured, nothing built.
   A bench with a transient that works and a noise analysis on a node nothing defines, run
   by ASE-L with no display on the newest build, the fork's earlier build and stock 45.2:
   every one ends with status 1 and the transient alone in the results file. ASE-L says
   before the run `ase: the noise analysis: this circuit has no 'nonode' for the noise
   analysis to measure, and ngspice answers a missing node with a full spectrum of numbers
   rather than failing ...`, and after it `ase: results -- the enabled rows predict 3
   plot(s) and this run recorded 1: the run stopped before the rest, or the analyses changed
   between rendering the deck and reading it back.` and `ase: simulation finished (exit 1),
   log: <path>`. On the newest build the line between them is `ase: the simulator's first
   error line: doAnalyses: noise: no node named 'nonode': no card connects anything to it,
   and no instance has a net of that name`; on the other two there is none (their only
   error text is `Internal Error: incomplete CKTunsetup(), ...`, which is none of the shapes
   the rule quotes). What the session window shows and plots after it was not driven. The
   choices: leave it; or reword the sentence said before the run, which on these three
   simulators did not hold for this bench (the run failed on each); or give the internal
   error line a place in the first error line's rule.
4. **Which lines count as lines of the log.** Chosen: every line that begins `Run: ` at its
   first column, whoever printed it (the first three Limits). A later build may then add
   words to its log and xschem needs no change. The other option: only the lines whose second
   word is one the log prints today. Under it a line of a deck's own (`Run: 3 of the sweep
   ...`) is shown as the reason again, and a line of a later build's log whose second word
   xschem does not know yet is quoted as a reason until xschem learns the word.