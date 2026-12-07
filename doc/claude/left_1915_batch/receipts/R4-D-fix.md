# R4-D-fix: a point of a campaign is told where the bench's run directory is (issue 1929)

Fix agent of item D of the fourth round, 6 December 2026, 14:55 to 16:50 by the machine's
clock. Copy `/home/analog/g4d` at `2100f4ecc`; the work is left uncommitted. Probes, logs and
the unrepaired Tcl: `/home/analog/gbs15/R4/D/`. Every run went through `nice -n 15 ionice -c
3`, off screen (`env -u DISPLAY AUDIT_DISPLAY=private`), one at a time. The tool I run
commands with moved every command longer than three minutes to the background by itself;
I started nothing heavy beside one (one slip, under "New defects").

**The name.** The brief names this receipt `D-fix.md`. That file exists and is tracked: it
is the receipt of crew D of the first round (issue 1919). I did not overwrite it; this one
is `R4-D-fix.md`, and the issue file and the comment in `src/ase.tcl` point here.

## What the user saw, and why

A netlist line that names a file by a relative path (`.include par.cir`, `.lib lb.cir tt`,
a relative Includes or Models row of the state) works in an ordinary run and failed at every
point of a campaign: `2 of 2 done — 0 ran, 2 failed`, Results rows with no value, and in the
Command window `ase: simulation finished (exit 1), log: <point>/<cell>_ase.log` under two
lines about a seed that "did not reach ngspice". Nothing named the file.

The cause, by proc: `ase::campaign_shard_state` makes the point's folder its run directory,
`ase::campaign_step` writes the netlist there unchanged, `ase::run_deck` does `cd` there and
starts the simulator. The file is in the bench's run directory, two levels up. The seed
lines come from `ase::effective_report`, which `ase::run_done` called for every run: a
simulator that stopped while reading the deck reported nothing, so every stored option
(the point's seed is one) was "missing".

## What `NGSPICE_INPUT_DIR` does (measured first)

Raw simulator runs at a point's layout (deck and working directory in
`Bench/campaign/shard-0001`, the file only in `Bench`), on the user's build
(`/home/analog/opx_spike/bin/ngspice_v54`, a copy) and on `/usr/bin/ngspice` 45.2. Scripts
`raw/m1.sh`, `m3.sh`, `m4.sh`; answers `raw/m1_user.txt`, `m1_dist.txt`, `m3_*.txt`,
`m4_*.txt`. The two simulators gave the same verdict in every row.

| line or question | without the variable | with `NGSPICE_INPUT_DIR=<Bench>` |
|---|---|---|
| `.include par.cir`, `./par.cir`, `.inc par.cir` | exit 1, `Could not find include file` | found |
| `.lib lb.cir tt` | exit 1, `Could not find library file` | found |
| an include inside an included file (inner beside the outer; inner only in `Bench`) | exit 1 | found, both |
| a `.model` in an included file | exit 1 | found |
| `source cmds.txt` on a control line | `No such file or directory` | found |
| a code model's data file (`filesource file="wave.txt"`) | exit 1 | found |
| `load saved.raw` | not found | **not found** |
| `codemodel mytable.cm` | not found | **not found** |
| `pre_osdi fake.osdi` (not a real OSDI file: only where it is looked for) | not found | **not found** |
| a `.spiceinit` in `Bench` | read by an ordinary run only | **not read** at a point |

- **Order**: the working directory (the point's folder) first, then ngspice's scripts
  folder, then the variable's directories. `echo $sourcepath` at a point: `. <scripts>
  <Bench> <home of the .spiceinit> <the deck's folder>`. The same name in the point's folder
  (3k) and in `Bench` (1k): the point's is taken, for `.include` and for `.lib`.
- **One directory or a list**: a list separated by BLANKS, searched left to right (`B U`
  finds a file that is only in `U`; the same name in both: the first listed wins). A colon
  does not separate.
- **A blank in the directory's name**: bare, not found; inside single or double quotes,
  found. Inside single quotes every other character tried is carried too (`+ , = @ : ~ ( )
  # % ; & * ? [ " \ ! | <` and upper case, `m4_*.txt`); bare, `&`, `"`, `\`, `<` and the
  blank fail. Not tried: `'`, `$`, a backquote, braces.
- **A code model's data file** takes the value as ONE directory name (it does not split
  it): with a list, or a quoted name, the file is not found through it
  (`filesrc_list`, `blank_fs_sq`: exit 1; `blank_fs_plain`: found).
- **A value the session already has**: kept after ours, as it stands (`<Bench> <theirs>`).
  An ordinary run searches its working directory (the bench) before the session's value;
  a point now does the same. Includes are found in both. The cost is the code model's data
  file above. Row A4 (the composition) and row R7 (a real run: one file from each
  directory, the session's value unchanged afterwards).

## What changed

`src/ase.tcl`

- `ase::campaign_bench_dir` (new, beside `ase::campaign_shard_dir`): the bench's run
  directory from a point's own state, `{}` for any other state. No new key in the state.
- `ase::run_input_dirs`, `ase::run_env` (new): which directories a run's simulator
  searches after its own (none for an ordinary run), and the adapter's spelling of it, a
  dict of environment variables; `{}` for an adapter with no `run_env` hook.
- `ase::run_env_set`, `ase::run_env_restore`, `ase::run_env_text` (new).
- `ase::run_deck`: asks `ase::run_env`, carries the answer in the run record (`env`, only
  when there is one), sets the variables after `cd` and takes them out right after
  `execute` returned (also when it raises). The lines of an ordinary run are the same
  statements in the same order.
- `ase::run_log_header`: one line `env       : <VAR>=<value>` when the record has `env`.
- `ase::run_first_error`, `ase::run_error_max`, `ase::run_error_hint`,
  `ase::lbl_run_first_error` (new); `ase::run_done` says the line, for a non-zero exit,
  just above the finish line. For a file not found by a relative name the line goes on
  with the cure: ` -- a file named by a relative path is looked for in <directory>: put it
  there, or write its full path` (the run directory; for a point the bench's).
- `ase::effective_spoke` (new); `ase::run_done` skips the read-back report for a failed
  run when neither channel spoke.
- `ase::run_seed_dirs`: the bench of a point through `ase::campaign_bench_dir` (same two
  directories, same order as the simulator's).
- the ngspice adapter: `run_env_var`, `run_env_word`, `run_env`, `run_error_line`,
  `run_error_hint` (new), the last three registered as optional hooks.

`src/opa.tcl`: `opa::_bench_file` (new); `opa::run_setup` passes the state's Includes and
Models paths through it.

`src/startup_quiz_bank.tcl`: question `campaign-relative-include` (a myth, answer false).
`tests/run_regression.tcl`: the new suite in `hcases` and `dcases`, after
`test_ase_real_sim_1920`. `doc/claude/specs/ase_l.md`: a section after the one of 1928.
`doc/claude/specs/ase_l_adapter_authors.md`: the two hooks.
`doc/claude/issues/1929-…md`. `tests/headless/test_ase_campaign_relative_include_1929.tcl`.
`doc/claude/TEST_LESSONS.md`: two lessons in section 5 (the suite that stalls on a display;
`puts` under the user's start line).

## The family (item 6): who starts a simulator where

| runner | where its simulator runs | a relative name |
|---|---|---|
| ordinary run (`ase::run`, `ase::run_existing`, a paste) | the bench's run directory | always worked; untouched |
| a point of a campaign, any axis (temperature, design variable, corner, Monte Carlo) and `Re-run Point` (`ase::campaign_rerun`) | the point's folder | **cured by the hook** (rows R1, R12) |
| the OP Analyzer's server (`opa::connect` → `opserver::start`) | a scratch folder under `/tmp` | the netlist's own lines never reach it (its deck is one device plus the state's rows). A relative Models or Includes ROW failed: **cured**, see below |
| Export for Optimizer (`ase::optexport_compose`) | nowhere here: the deck is written to an export folder | the relative names are exported as written; **not changed** (whoever runs the folder needs the files there) |
| the event-node probe (`event_inventory`) | the bench's run directory; a campaign asks it once, before the points (`ase::campaign_prepare`) | read, not measured |
| capability probes (`ase::sim_probe_run`, `opserver::caps`) | their own decks, no line of the user's | not concerned |
| xschem's own Simulate button | the netlist directory | not ASE-L; untouched |

**The OP Analyzer, and why not through the hook.** Measured (`opa_probe.tcl`,
`opa_old/log.txt`, `opa_new/log.txt`): a state whose Models row is
`nfet_two_corners.lib.spice tt` and whose Includes row is `extra.cir`, both files in the
bench's run directory. Before: `state=failed`, `ngspice reports no values for the device …:
Error: there aren't any circuits loaded.`, no section read from the file. After:
`state=ready`, a drain current, sections `tt ss`. The variable alone would have been wrong
here: the window reads the file itself in two places (`opa::_only_start_values`,
`opa::_lib_sections`, both against xschem's own working directory), and it finds the deck
ngspice saved of a fixture again by the fixture's TEXT (`opa::_saved_base`), so two benches
that both say `models.lib` would have shared one saved deck. The head of the fixture is
the window's own composition, not the user's netlist, so it now names the file in full
(`opa::_bench_file`: against the state's run directory, or the session's netlist directory
when the state has none, read with `set_netlist_dir 2`, which makes no directory).

## Rows, and how each was seen red

Suite `test_ase_campaign_relative_include_1929` (`hcases` and `dcases`). Red was seen by
running the same file against the unrepaired Tcl: `/home/analog/gbs15/R4/D/base_share` is a
share directory whose `ase.tcl` and `opa.tcl` are `git show HEAD:src/…` and whose other
files are links to `src/` (`XSCHEM_SHAREDIR=…/base_share` in front of `gated_xschem.sh`).
Logs: `logs/own_nogui_RED.txt`, `logs/own_nogui_RED2.txt`, `logs/own_disp_RED.txt` (earlier
cuts of the suite), `logs/own_disp_RED4.txt` (the last state, all rows, on a display: 28
red, the five below pass).

| rows | what they hold | red on the unrepaired code |
|---|---|---|
| A1 to A7, O1, E1 to E4, S4 | the hook, the adapter's spelling, the bracket, the rule, the cure sentence | `NOPROC` (A7: the variables were never set) |
| S1, S2 | `ase::run_done` driven with a failed run's output | S1: two seed lines and no error line; S2: no error line |
| R1 | 14 benches, ordinary run and two points each | every relative one `{0 {1 1} {- -}}` |
| R3, R5 | a point's files, its process's environment, its log header | points exit 1, no `env` line |
| R6 | the same name in a point's folder | `{1 0} {- 0.25}` |
| R7 | the session's own value | points `{1 1}` |
| R9, R10 | the Command window for a file that is not there | no error line; at the points the seed lines |
| R11 | a seed card in an included file, note against points | points exit 1 |
| R12 | corner axis over a relative Models row; one point again | `{0 {1 1} {- -}}`, rerun 1 |
| O2 | the OP Analyzer from relative rows | `failed`, relative head, nothing left out |
| G1, G2, G3 | the Campaign form, the Results window, the form's own Run | `0 ran, 2 failed`; seed lines; no error line |

**Five rows hold what must NOT change and pass on the unrepaired code too**: A8 (the seed
note's two directories), S3 (a run that ended well is told as before), R2 (the bench
folder's listing before and after each campaign), R4 (the ordinary run's process had no
variable; the bench's files unchanged), R8 (the session's environment as found). R2 and R4
would go red under the option the user did not choose (points run in the bench's folder);
that was not built to see it.

## An ordinary run is not touched (item 1)

`ord_cmp.sh` runs one ordinary run of a bench with `.include par.cir` and a control line
`echo Q1929ENV=$NGSPICE_INPUT_DIR` (ngspice answers `$NAME` from its environment: measured,
both simulators), with the unrepaired and with the repaired Tcl, into the same directory
name, and compares: `div.spice`, `div_ase.spice`, `div_ase.meas`, `div_ase.plotmap`,
`div_ase.runstate`, `mine.txt`: same bytes; `div_ase.raw`: same bytes but its `Date:` line;
the log: no differing line once its date and its elapsed time are masked; in both the
simulator says `Error: NGSPICE_INPUT_DIR: no such variable.` and `Q1929ENV=`; the Command
window lines: no difference; the names of the session's environment variables before and
after the run: the same.

**A slip, repaired.** The first cut of this probe, and of row R3, printed the process's
WHOLE environment into the simulator's log (`shell env`). The probe's kept logs then held
this session's variables, a session token among them. I deleted those four files
(`ord_keep_old|new/bench/div_ase.log`, `ordrun/bench/div_ase.log`, `ord_log.diff`), checked
that no other file of the probe folder or of the tree holds them, and the probe and the row
now echo the one variable. The suite's own logs of that cut were in its scratch, which it
removes when it ends.

## A file of the same name in the point's folder and in the bench's (item 2)

The point's own is taken: measured on the raw simulators (`order_inc`, `order_lib` of
`m1_*.txt`) and through the product (row R6: point 2 holds its own `par.cir` with another
value and measures 0.25, point 1 reads the bench's and measures 0.5). That is what a
designer expects of a per-point file. No file ASE-L itself writes into a point's folder can
be shadowed by a bench file: the working directory is searched first, and ASE-L's own
files are not read through the search at all. A point's deck names them in full
(`echo … >> <point>/<cell>_ase.plotmap`, `write <point>/<cell>_ase.raw`, the operating
point's include by `ase::opstate_path`); the start-up file ASE-L writes is read from the
working directory by ngspice's own rule, which the variable does not touch (measured: a
start-up file in the bench's folder is not read at a point).

## The seed note and the points (item 5)

Row R11: a bench whose netlist says `.include seedcard.cir`, the file (`.option seed=42`)
in the bench's run directory, a campaign with no seed of its own. `ase::campaign_notes`
says `… the netlist itself sets seed to 42 in seedcard.cir, a file it includes, which every
point's deck carries: what follows the seed is drawn the same at every point and on every
run …`; both points exit 0, their decks carry no seed line of ASE-L's, both draw
5.01761e-01 (an `agauss` resistor), and a bench with the same card on the sheet itself
draws the same value. Before the change the note said so and both points exited 1.
`ase::run_seed_dirs` and the simulator now look in the same two folders in the same order
(row A8).

## The tree's own bench (item 7)

`tree_bench.tcl`: `sky130_tests/test_sweep_mos_w` (`.include test_sweep_mos_w.save`), loaded
and never saved, netlist and `.save` file (the sheet's own launcher's text) in a scratch
run directory, temperature 27 and 85. Repaired (`tree_new/log.txt`): both points exit 0,
each folder holds the sheet's own `test_sweep_mos_w.raw`. Unrepaired (`tree_old/log.txt`):
both exit 1. Sheet's file time unchanged, `modified=0`.

## What a failed run's output holds (item 3)

`raw/m2.sh` on both simulators (`m2_user.txt`, `m2_dist.txt`, logs in `raw/err_*`):

| case | exit | the line the rule quotes |
|---|---|---|
| missing include | 1 | `Error: Could not find include file nosuch.cir` |
| missing library file | 1 | `Error: Could not find library file nosuch.lib` |
| missing section | 1 | `ERROR, library file lb.cir, section definition zz not found` |
| undefined parameter | 1 | 46+: `Error in netlist line no. 4, new internal line no. 3: Undefined parameter [undefinedp]`; 45.2 (no `Error` word): `Netlist line no. 3: Undefined parameter [undefinedp]` |
| a model that is not there | 1 | `Error on line 3 or its substitute: m1 out in 0 0 nosuchmodel w=1u l=1u` |
| a code model's data file missing | 1 | `Instance: a1 Message: cannot open file wave.txt` (the closing `ERROR: fatal error in ngspice, exit(1)` is the only `Error` line and comes first in the folded output) |
| a control line ngspice does not know | 0 | none (exit 0) |
| success with warnings | 0 | none |
| killed (`timeout -s KILL`, `-s TERM`) | non-zero | none: the output holds no such line |
| a transient that stops | 1 | `doAnalyses: TRAN: Timestep too small; …`: **from an output recorded in `test_ase_plot_outputs`, not measured by me**: four small decks I wrote to make ngspice fail to converge all ended with exit 0 |

## Driven in the user's form

`userform/start.sh` and `userform/oneshot.tcl`: the user's start line from the copy
(`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch
--command "source …"`), on a private Xvfb with openbox, HOME a throwaway holding a copy of
`~/.xschem` (without `simulations/`) and `~/.spiceinit`; removed after each run. Steps: the
tip window closed, Tools > `Launch ASE-L`, Session > `Load State` (`ngspice_state1` picked
in the list, `OK`), then IN MEMORY (no dialog driven, nothing saved): a run directory of
its own, an Includes row `extra_1929.cir` (the file written into that run directory) and a
campaign of two temperatures; Simulation > `Netlist and Run`; Simulation > `Campaign…`,
its `Run` button; the Campaign Results window read; the file removed; `Run` again. Answers:
`userform/uf_new_1920.txt` (1920x1080), `uf_new768.txt` (1366x768), `uf_old.txt` (the
unrepaired Tcl, same steps).

- Simulator in force, from the copy of the user's registry: `More than one simulator is
  registered and none of them has been picked: v_50, v_52, ng_w_stb, ver_53, v_54. Until you
  pick one, the program named ngspice on your PATH is what will start.`
- Repaired, both screens: ordinary run `exit 0`; campaign `2 of 2 done — 2 ran, 0 failed`,
  rows `shard-0001 27 0 shard-0001/tb_bandgap_ase.raw`, `shard-0002 50 0 …`; each point's
  log header `env       : NGSPICE_INPUT_DIR=<HOME>/.xschem/simulations/bg_run_1929`. File
  removed: `2 of 2 done — 0 ran, 2 failed`, and per point
  `ase: the simulator's first error line: Error: Could not find include file extra_1929.cir
  -- a file named by a relative path is looked for in <HOME>/.xschem/simulations/bg_run_1929:
  put it there, or write its full path` above its finish line; no seed line.
- Unrepaired: the first campaign already `0 ran, 2 failed`, each point saying `method did
  not reach ngspice -- it reports no such setting`, `seed did not reach ngspice -- …`, then
  the finish line.
- The Campaign form's `Run` button is at y 995 of 1080 and at y 683 of 768: in view.
- The bench's run directory after the form's `Run`: 8 files before, 8 after; rewritten:
  `tb_bandgap.spice`, by the form's own netlisting before the campaign (as before the
  change); nothing else, nothing gone. Written in the tree during each run: no file.
- **Not as a hand does it**: the Includes row, the run directory and the campaign's axis
  were set through `ase::session_update`, not through Setup > `Include Files…`, Setup >
  `Run Directory…` and the form's `Add…`; menus were invoked, not clicked.
- Learned there: a bench that names no run directory is refused a campaign by the form
  (`this bench names no run directory, so a campaign would build its shards in the directory
  every other cell shares`), so a point's bench always has a run directory of its own.

## What changed that nobody asked for

1. **A point's log header has a new line** (`env       : NGSPICE_INPUT_DIR=<dir>`). It is
   what a re-run by hand needs. (Open 7 of the issue.)
2. **The read-back lines are skipped for EVERY stored option, and for a Stop too**, when
   the run failed and neither channel spoke: a run the user stops before its read-back also
   said `seed did not reach ngspice` before, and no longer does.
3. **The new error line is said for every non-zero exit**, a stopped run included when its
   output held an error line before the stop.
4. **The OP Analyzer** now works on a bench whose Models or Includes row is relative (it
   failed before). The fixture's text, and so the key of its saved deck, now holds the full
   path for such a bench. For a bench with no run directory of its own and a relative row,
   `opa::run_setup` now asks `set_netlist_dir 2` (it reads the session's netlist directory
   and makes none; with `local_netlist_dir` on it sets that variable as any netlist does).
5. `ase::run_seed_dirs` gets the bench's directory normalised (it was two `file dirname`
   of the stored word): the same directory unless the path goes through a link.
6. For a session with `NGSPICE_INPUT_DIR` set, a point's process no longer has that value
   alone: see "Decisions".

## Decisions that are the user's

1. The words `ase: the simulator's first error line: <line>`, the cure after ` -- ` for a
   file not found by a relative name, and the error colour; one line above the finish line
   (chosen) or appended to it.
2. A failed point's row in Campaign Results still shows only `exit 1` and dashes. I did not
   add a cell or a tooltip: the window's layout was the subject of two repair passes this
   week and no row of mine reads it on two screen sizes.
3. The campaign's note `re-running a single point by hand from its own directory
   reproduces that point exactly` is now incomplete for a netlist with a relative include.
   Left as it is (two suites hold it word for word).
4. A session's own `NGSPICE_INPUT_DIR`: kept AFTER the bench's run directory. The others:
   theirs first; or theirs alone and no cure for such a session.
5. The seed lines of a run that failed early: not said (chosen); or one line saying that the
   options could not be read back.
6. A `.spiceinit` in the bench's run directory still does not reach a point (the option
   not chosen).
7. The OP Analyzer cure is by full path in its own fixture, not by the variable (reason
   above). A bench with a relative Models row now gets a new saved fixture deck in
   `~/.xschem/opa_cache` (the old key never loaded).

## New defects met beside the item (not cured)

- `tests/headless/test_ase_optier_0963.tcl` (registered in `hcases` only) **stalls when it
  is run on a display**: after its row N3 it does `xschem load` over a sheet with unsaved
  changes and waits for a click. Same with the unrepaired Tcl (`logs/optier_disp_new.txt`,
  `logs/optier_disp_old.txt`: 92 rows, then nothing until the kill). To see it:
  `env -u DISPLAY AUDIT_DISPLAY=private timeout 150 tests/headless/gated_xschem.sh --pipe -q
  --nolog --script tests/headless/test_ase_optier_0963.tcl`. T1 does not run it on a
  display.
- `test_ase_plot_outputs` takes 165 to 182 s on the display arm here, against
  `run_suites.sh`'s limit of 200 s: with the machine's load at 21 to 31 it was a `TIMEOUT`
  (15:41), and a pass at 182 s with `SUITE_TIMEOUT=1200` (16:12). `test_opa_window`
  (`TIMEOUT` at 15:48, pass in 61 s at 16:08) and `test_opa_engine` without a display
  (`TIMEOUT` at 15:27, pass in 67 s and 59 s after) the same way. None is a red of this
  change; T1's own limit per case is longer.

- An ordinary run that FAILS still says, before the new line, `ase: results -- a row naming
  one signal reads its single-point value from the results file; … This run: 1 signal, 0
  expression.` True of the deck, said of a run that produced no results. To see it: row R9's
  bench (`.include nosuch.cir`), `logs/own_nogui_RED2.txt` line 84.
- A killed display run leaves `/tmp/xschem_emergencysave_bandgap_*` behind. I removed the
  two my two direct runs of the stalling suite made (named in their logs); the ones the
  three `TIMEOUT` kills of `run_suites.sh` and my one stop of a run made I could not tell
  from other sessions' and left.
- A slip of mine: one command line of 15:39 started `raw/m1.sh` with no arguments beside
  the running suites. It started no simulator (an empty program name) and wrote three
  junk items into my probe folder, removed at once.

## What is left

- `load`, `codemodel`, `pre_osdi` by a relative name at a point (not reached by the
  variable; no real OSDI library here to try).
- Export for Optimizer with relative names.
- The Campaign Results row of a failed point.
- A run directory with `'`, `$`, a backquote or a brace in its path: no variable.
- Not measured: Windows, a co-simulation source by a relative name, the user's own designs.

## What I ran

Through `tests/headless/run_suites.sh` (`fam.sh`; logs `logs/fam_<arm>_<suite>.txt`, verdict
lines `fam_nogui.txt`, `fam_disp.txt`), the simulator the user's `ngspice` on PATH
(`ngspice-54` by the suites' banner). Two full passes of the family on each arm; the lines
below are the SECOND pass, after the last edit of the code (16:17 to 16:39).

Without a display (`--nogui`), 39 suites, 39 `PASS`, nothing else: the new suite 30 checks,
`test_ase_real_sim_1920` 89, `test_ase_campaign_1462` 177, `test_ase_campaign_gui_1464` 78,
`test_ase_core` 695, `test_ase_bar_session_sim_1762` 6, `test_ase_cosim` 342,
`test_ase_effective_1442` 102, `test_ase_events_1465` 88, `test_ase_meas_1443` 117,
`test_ase_meas_in_measures_1768` 122, `test_ase_optexport` 70, `test_ase_optier_0963` 111,
`test_ase_outputs_eval` 73, `test_ase_predeck_1439` 78, `test_ase_preflight` 381,
`test_ase_probe_deck_1724` 230, `test_ase_run_seed` 14, `test_ase_rundir_1704` 40,
`test_ase_saved_results_1705` 79, `test_ase_simcaps_0948` 211, `test_ase_simchoice_1395` 31,
`test_ase_simdlg_0937` 5, `test_ase_simreg_0931` 118, `test_ase_trnoise_1466` 91,
`test_ase_trnoise_gui_1467` 19, `test_ase_variant_1470` 80, `test_ase_window` 72,
`test_cosim_golden_e2e` 46, `test_sim_run_profile` 37, `test_sky130_model_bins`,
`test_wave_overlay_latest_1780` 167, `test_wave_viewer` 59, `test_ase_plot_outputs` 131,
`test_opa_engine` 321, `test_ase_unnamed_net` 29, `test_auto_specialize_1201` 85,
`test_startup_quiz` 333, `test_issue_stamp` 102. (`test_opa_window`,
`test_annot_declutter_1244` and `test_ase_form_buttons_in_view_1925` are display suites:
skipped, `NORESULT` and 0 checks there in the first pass; left out of the second.)

On a private display, 41 suites, 40 `PASS` and one `FAIL`: the new suite 33 checks,
`test_ase_real_sim_1920` 93, `test_ase_campaign_1462` 177, `test_ase_campaign_gui_1464` 164,
`test_ase_core` 695, `test_ase_bar_session_sim_1762` 13, `test_ase_cosim` 342,
`test_ase_effective_1442` 102, `test_ase_events_1465` 88, `test_ase_meas_1443` 117,
`test_ase_meas_in_measures_1768` 189, `test_ase_optexport` 70, `test_ase_outputs_eval` 73,
`test_ase_predeck_1439` 78, `test_ase_preflight` 381, `test_ase_probe_deck_1724` 230,
`test_ase_run_seed` 14, `test_ase_rundir_1704` 62, `test_ase_saved_results_1705` 92,
`test_ase_simcaps_0948` 211, `test_ase_simchoice_1395` 31, `test_ase_simdlg_0937` 55,
`test_ase_simreg_0931` 118, `test_ase_trnoise_1466` 91, `test_ase_trnoise_gui_1467` 65,
`test_ase_variant_1470` 80, `test_ase_window` 392, `test_cosim_golden_e2e` 46,
`test_sim_run_profile` 37, `test_sky130_model_bins`, `test_wave_overlay_latest_1780` 801,
`test_wave_viewer` 535, `test_ase_plot_outputs` 295 (168 s), `test_opa_window` 128,
`test_annot_declutter_1244` 134, `test_ase_form_buttons_in_view_1925` 26,
`test_ase_unnamed_net` 29, `test_auto_specialize_1201` 85, `test_startup_quiz` 418,
`test_issue_stamp` 102.

- **The one `FAIL`**: `test_opa_engine` on the display arm at 16:36 (217 s, load 17 to
  22), `1 FAILED (319 passed)`: row CR14 (a PMOS asked with `vsg=`) answered `no answer
  from ngspice within 1`. The same suite on the same arm: `ALL PASS (320 checks)` at 15:44
  (163 s) and again alone at 16:41 (62 s); without a display 321 checks three times. A
  wait that ran out on a busy machine, in a row my change does not reach (the engine's
  solve; my change is in `opa::run_setup`'s two path lines). One observation, not
  reproduced; the driver's gate runs this suite without a display only.
- **Not run on the display arm in the second pass**: `test_ase_optier_0963` (it stalls
  there by itself, see "New defects"; registered without a display only).
- **First pass** (15:20 to 15:49, before the last two edits of `src/ase.tcl`): without a
  display all `PASS` but `test_opa_engine` `TIMEOUT` at 200 s (repeated: pass); on a
  display 39 `PASS`, three `TIMEOUT` at 200 s under a load of 21 to 31
  (`test_ase_optier_0963`: the stall; `test_ase_plot_outputs`, `test_opa_window`: pass
  when repeated with `SUITE_TIMEOUT=1200`).
- **The new suite after its last edit** (16:45; its environment row, see "A slip"):
  `PASS … ALL PASS (30 checks)` without a display, `PASS … ALL PASS (33 checks)` on one
  (`logs/own_nogui_final.txt`, `logs/own_disp_final.txt`).
- **The distribution's simulator first on PATH** (`env "PATH=/usr/bin:/bin:$PATH"`,
  banner `ngspice-45.2`), same state of the suite: `ALL PASS (30 checks)` without a display
  and `ALL PASS (33 checks)` on one (`logs/own_nogui_dist_final.txt`,
  `logs/own_disp_dist_final.txt`).
- **The registration**: one line in `hcases` and one in `dcases`, so `planned_cases` of the
  driver's header moves by two.
- **Started as the regression driver starts a case** (`as_driver.sh`: cwd and `$PWD` =
  `tests/`, `--nogui --pipe -q --script headless/<suite>.tcl`, an armed throwaway HOME, no
  display): exit 0, `banner_complete=1`, `banner_died=0`, `regression_case_failed=0`, the
  `skip:` line for G1 to G3 printed, nothing new in the tree. The display arm was not
  started that way (only through the launchers); its captured output holds the whole line
  `OVERALL: ok (33 checks)` and no death marker.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `wc -m CLAUDE.md`: 39991 (not touched by me; nine characters under its limit).
- Not run: the full regression (the driver's).

## Close pass (17:20 to 17:30, on top of the driver's checkpoint `2213b184b`, uncommitted)

After the second reader (`/home/analog/gbs15/driver/verify_D.md`: land, five low findings).
Where this section and the text above differ, this section is the last state.

**1. No line is an error line: nothing is quoted (the reader's LOW 1).**
`ase::backend::ngspice::run_error_line`, second rule: with only the simulator's closing
line among the markers it took the first line of the output that was not empty, so a note,
a warning or a printed row could be shown as "the simulator's first error line". Now, when
the closing line is the only marker, a line is quoted only if it is a code model's
`Instance: … Message: …` or a `Netlist line no. N:` above the closing line (45.2's way of
naming an undefined parameter); otherwise nothing, and the finish line stands alone as
before the change.

- Row E5: a note, a warning that holds the word error, a print of a net named error, a
  table of printed rows and an empty output, each with and without the closing line, given
  to `ase::run_first_error` with a non-zero exit: nothing quoted. Red on the checkpoint:
  `{} {Index time error} {Note: Compatibility modes selected: hs a} {Warning: an error was
  avoided here} {error = 5.000000e-01}`.
- Row E6: a note first, then `Netlist line no. 3:` and its line: the complaint is quoted,
  not the note. Red on the checkpoint (it quoted the note).
- Row R13, a real run its own control lines end with `quit 3`: exit 3 as an ordinary run
  and at both points; the Command window's last line is `ase: simulation finished (exit 3),
  log: <log>` with no error line above it and nothing about the seed. Green on the
  checkpoint (ngspice writes no closing line at a `quit`), red on the code before the change
  (the seed lines at the points).
- Row G4, a run stopped with Stop from the form's menu while in flight (display arm): the
  Command window is told `ase: simulation stopped — every point up to this run's last
  checkpoint was written, and what is kept is marked partial.`, the results sentence,
  `ase: salvage -- this run was stopped before its first checkpoint, so the analysis that
  was running kept nothing. …` and `ase: simulation finished (exit 1), log: <log>`; no line
  is quoted as an error line, nothing about the seed, and the run is not called failed.
  Green on the checkpoint and on the code before the change: it holds what Stop says.

**2. Row R8 can go red now (LOW 5).** It reads the session's variable right after the
campaigns of rows R1 to R6 and before row R7 sets and restores a value of its own. Seen
red: `base_share3` is today's `ase.tcl` with the two `ase::run_env_restore $envsave` lines
of `ase::run_deck` taken out; the suite there fails R1 R3 R4 R5 R6 R7 **R8** R11 R12 O2
(`logs/close_nogui_MUT.txt`; R8 reads the variable holding the last point's value).

**3. The header's line is one a shell takes (LOW 2).** `ase::run_env_text` now writes each
value through `ase::run_env_shell_word`: a plain directory as it is (so the line of an
ordinary bench reads as before, `env       : NGSPICE_INPUT_DIR=/path`), a value with a
blank or any other character a shell would split or expand inside single quotes, a single
quote of its own escaped. Row A9 puts the line in front of a `printf` in `sh` and reads the
value back, for a plain directory, for a quoted run directory followed by a session's own
value, and for a value with a quote in it. Red on the checkpoint (`{1 0 0 …}`).

**4. Text (LOW 3, LOW 4, and what the reader did not do).** The issue file now says that
the seed lines are silent for every run that ends with a non-zero exit before the
read-back is reached: a failure while the deck is read, a failure in an analysis, the
user's own `quit` with a code, a Stop (the reader's measurement), and that no true hint is
lost. Its Open list has an eighth item: the same error line once per failed point of a
campaign, against once per campaign with the count. Its Limits name what the second
reader did not measure again (1366x768, Export for Optimizer, `codemodel` and `pre_osdi`).
The stamp says `open=8`.

**Which rows and probes start which program.** `ngspice` on `PATH` is a link into the
user's own build tree.

- Rows R1 to R13, O2 and G1 to G4 of the suite, and every other registered suite I ran,
  start the simulator the product resolves (`ngspice` on `PATH`, so that link) and write
  only in their scratch; with `env "PATH=/usr/bin:/bin:$PATH"` they start `/usr/bin/ngspice`
  45.2. Bands A, E, S and row O1 start no simulator (A9 starts `sh`).
- The user-form drive (`userform/start.sh`) starts the same `ngspice` on `PATH`, through
  the user's start line, and writes in its throwaway HOME.
- My raw probes (`raw/m1.sh` to `m4.sh`, the lines of `m5`) start the copy
  `/home/analog/opx_spike/bin/ngspice_v54` and `/usr/bin/ngspice`, by path.
- **My three probes through the product** (`ord_cmp.sh`, `tree_bench.tcl`,
  `opa_probe.tcl`) started `ngspice` on `PATH`, that is the link into the build tree, not
  a copy: against the rule for probes that I was given after them. They wrote only in my
  probe folder (their run directories are there); nothing beside the binary.

**Runs after the last edit** (code 17:21, suite 17:22, issue file 17:23), one at a time,
through `run_suites.sh` (`fam_disp.txt`, `fam_nogui.txt`, the lines after `close pass`):

| suite | on a private display | without a display |
|---|---|---|
| `test_ase_campaign_relative_include_1929` | `ALL PASS (38 checks)`, three times in a row | `ALL PASS (34 checks)` |
| `test_ase_real_sim_1920` | `ALL PASS (93 checks)` | `ALL PASS (89 checks)` |
| `test_ase_campaign_1462` | `ALL PASS (177 checks)` | `ALL PASS (177 checks)` |
| `test_ase_core` | `ALL PASS (695 checks)` | `ALL PASS (695 checks)` |
| `test_startup_quiz` | `ALL PASS (418 checks)` | `ALL PASS (333 checks)` |
| `test_issue_stamp` | `ALL PASS (102 checks)` | `ALL PASS (102 checks)` |

Also: `test_ase_simreg_0931` without a display `ALL PASS (118 checks)` (it reads the log's
header); the new suite with 45.2 first on `PATH`: `ALL PASS (34 checks)` and `ALL PASS (38
checks)` (`logs/close_nogui_dist.txt`, `logs/close_disp_dist.txt`). The suite on the Tcl
of the checkpoint (`base_share2`, display arm): 3 red (A9, E5, E6), 35 pass
(`logs/close_disp_RED.txt`); on the Tcl before the change (`base_share`): 32 red, the six
that hold what must not change pass (A8, S3, R2, R4, R8, G4;
`logs/close_disp_RED_before.txt`). Not run again: the rest of the family (the close pass
changed one fallback of the adapter's rule and the text of one header line).

The very last edit was a comment at the head of the suite (17:26). After it: the suite
three times in a row on a private display, `ALL PASS (38 checks)` each; without a display
`ALL PASS (34 checks)`; `test_issue_stamp` on both arms `ALL PASS (102 checks)`; started as
the regression driver starts a case (`as_driver.sh`): exit 0, `banner_complete=1`,
`banner_died=0`, `regression_case_failed=0`, nothing new in the tree. No `*~` file, no
scratch left.

Files of the close pass (`git status --short` on top of `2213b184b`): `src/ase.tcl`,
`tests/headless/test_ase_campaign_relative_include_1929.tcl`, the issue file, this receipt.

## Files (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/specs/ase_l.md
 M doc/claude/specs/ase_l_adapter_authors.md
 M src/ase.tcl
 M src/opa.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1929-a-netlist-that-includes-a-file-by-a-relative-name-fails-at-every-point-of-a-campaign.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md        (was there, untracked, when I started; not mine)
?? doc/claude/left_1915_batch/receipts/R4-D-fix.md
?? tests/headless/test_ase_campaign_relative_include_1929.tcl
```

No `*~` file in the tree (`git status --short --ignored | /usr/bin/grep '~'`: nothing), no
scratch left under `tests/headless/.scratch`, the throwaway HOMEs of the user-form runs
removed. `src/Makefile.in` not touched (no new file under `src/`); no C changed, nothing
rebuilt.
