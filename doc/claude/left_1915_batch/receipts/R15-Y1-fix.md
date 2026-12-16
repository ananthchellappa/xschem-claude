# R15-Y1: ASE-L asks an ngspice executable what it has (`ngspice --features` first), issue 2332

Builder's receipt, written 16 December 2026. Copy: `/home/analog/g15y` (a linked worktree at
`dd263f070`), nothing committed. Probes, logs and the look scripts: `/home/analog/gbs15/R15/Y/`.
Issue file: `doc/claude/issues/2332-ase-l-asks-an-ngspice-executable-what-it-has.md`.
Suite: `tests/headless/test_ase_features_switch_2332.tcl` (in both lists of
`tests/run_regression.tcl`).

**This first part is the record of the first build. The state is the last part of this file
(`# The last small pass`, and before it `# The repair pass`): three procs this part names
below are gone (`ase::caps_features`, `ase::backend::ngspice::option_defaults_stated`,
`ase::backend::ngspice::option_startup_reads_none`), and the next items build on three procs,
not two: `ase::feature_get`, `ase::feature_is` and `ase::feature_why_not`.**

**For Y2 and Y3, the two procs to build on (as the first build left them):**
- the reader `ase::feature_get <answer> <key>` returns `{measured 1 value <v>}` or
  `{measured 0 why <reason>}` (the shape of `ase::caps_get`);
- the gate `ase::feature_is <answer> <key>` is true ONLY for a line that was measured and is
  exactly `1`;
- `<answer>` is `[ase::sim_features ngspice]` (the simulator in force) or
  `[ase::sim_features_at ngspice <file> <words>]`. Y2 asks `capability.accuracy`, Y3 asks
  `capability.tran-temp`. Neither feature is built here; `ase::ui::choose_analyses` is not
  touched.

**Every proc added** (all in `src/ase.tcl`): `ase::features_secs`, `ase::features_max_bytes`,
`ase::features_run`, `ase::sim_features_at`, `ase::sim_features`, `ase::feature_get`,
`ase::feature_is`, `ase::caps_features`, `ase::features_sentence`,
`ase::backend::ngspice::features_argv`, `ase::backend::ngspice::features_formats`,
`ase::backend::ngspice::features`, `ase::backend::ngspice::features_parse`,
`ase::backend::ngspice::option_defaults_stated`,
`ase::backend::ngspice::option_startup_reads_none`. Two namespace variables:
`ase::sim_features` (the store) and `ase::sim_features_starts` (a counter of starts).

**Every proc changed** (all in `src/ase.tcl`): `ase::caps_keys`, `ase::caps_list_valued`,
`ase::sim_capabilities_at`, `ase::sim_caps_clear`, `ase::sim_caps_forget`, `ase::sim_why`,
`ase::variant_sentence`, `ase::backend::ngspice::option_defaults`; and the adapter's
registration gained the hook `features`. `ase::backend::ngspice::capabilities` (the three
decks) is the same text as before (compared by md5 of its body; `/home/analog/gbs15/R15/Y/procdiff.tcl`
lists added and changed procs against `HEAD`).

## What is built

### (a) The executable is asked first, kept by path, date and size

`ase::sim_features_at` starts the program once as `<executable> -b <the entry's own words,
without the output-directing ones> -n --features`, the null device as its standard input, the
standard error dropped, in an empty scratch folder under the temporary folder
(`ase::opt_defaults_workdir`), under `timeout -k 2` with a deadline of 2 seconds
(`ase::features_secs`) and a bound of 4 MiB on what is read (`ase::features_max_bytes`). It is
asked lazily (the first time a caller needs it), never at startup. The answer is kept under
`ase::cap_key`, against `ase::cap_stamp`, stale by `ase::cap_stale`: the decks' own rule.
`ase::sim_caps_clear` and `ase::sim_caps_forget` forget it with the decks' answer.

Why this form (measured 23:41 on 15 December; `/home/analog/gbs15/R15/Y/ask_stock.txt`,
`ask_latest.txt`, `ask_link.txt` and the folder `ask/`): the bare switch, the switch behind
`-b` and behind `-n -b`, each with `DISPLAY` unset and on a private Xvfb, the standard input
`/dev/null`, in an empty folder:

| executable | has the switch | standard output | status | time | files left, windows |
| --- | --- | --- | --- | --- | --- |
| stock `/usr/bin/ngspice` (45.2) | no | 0 bytes; `unrecognized option '--features'` on the standard error | 1 | 13 to 35 ms | 0, 0 |
| your link `~/.local/bin/ngspice` (a build of ver_54) | no | 0 bytes; the same line | 1 | 14 to 15 ms | 0, 0 |
| the staged build of ver_55 | yes | 298 lines, 11289 bytes, a final newline, the same bytes in all three forms | 0 | 11 to 13 ms | 0, 0 |

All three forms answer alike, so the form was chosen for what the tree already knows: `-b`
because the comment over `sim_probe_deck` records what an interactive ngspice does with no
display and at the end of its input; `-n` so that no start-up file is read; the entry's own
words through `sim_probe_argv`, as every other probe passes them.

### (b) Without the switch nothing changes; the decks still run where the switch is

A first line that is not `format=<n>` is "no switch": nothing is believed and the three decks
decide as before. The decks also run on an executable that has the switch.
`/home/analog/gbs15/R15/Y/answers.tcl` writes every key of the decks' answer and what the tab
shows, for stock, the staged ver_55 build and your link: `before_answers.txt` (the code as it
stood) against `final_answers.txt` (the last state of my code), the milliseconds masked,
differ in ONE line: on the ver_55 build the answer holds the new key `features`. On stock and
on your link the two files are the same.

### (c) No manifest, no version comparison

No file is read from an installation folder and no version number is compared anywhere. The
version the executable states is shown in one sentence and used for nothing. Row C4 of the
suite fails if a core proc of this block spells a simulator's word or hands text to an
evaluator.

### (d) One reader, one gate

`ase::feature_get` and `ase::feature_is`, as said at the top. A later format: the format
number is measured, every other key is unmeasured with `why format`. A line the executable
does not state: `why absent`. A program that was not believed: the reason token (`noswitch`,
`status`, `deadline`, `big`, `cut`, `line`, `twice`, `empty`, `nohook`, `noexe`, `iseditor`,
`noplace`, `nocap`, `nocd`, `norun`, `raised`). On the staged ver_55 build, read in your form:
`capability.accuracy` gate 1, `capability.tran-temp` gate 1, `version` 55, `format` 1.

### (e) The tab `Global` shows the default the executable states

`ase::backend::ngspice::option_defaults` takes `option.<name>.default` where a run reads no
start-up file, and runs no deck where every option of the tab has one. No option was added or
taken away, no field's check changed.

"Today" was not what the task file says (its point 24): the tab did not show a fixed table. It
already asked the executable, with one deck (an operating point and the `option` listing) and a
second one where a run reads a start-up file. So the table has no difference to show:

| option | shown before, stock | shown before, ver_55 | stated by ver_55 (`option.<name>.default`) | shown after, stock | shown after, ver_55 |
| --- | --- | --- | --- | --- | --- |
| reltol | 0.001 | 0.001 | 0.001 | 0.001 | 0.001 |
| abstol | 1e-12 | 1e-12 | 1e-12 | 1e-12 | 1e-12 |
| vntol | 1e-6 | 1e-6 | 1e-06 | 1e-6 | 1e-6 |
| chgtol | 1e-14 | 1e-14 | 1e-14 | 1e-14 | 1e-14 |
| trtol | 7 (1 with a code model) | 7 (1 with a code model) | 7 | 7 (1 with a code model) | 7 (1 with a code model) |
| gmin | 1e-12 | 1e-12 | 1e-12 | 1e-12 | 1e-12 |
| method | trap | trap | trap | trap | trap |
| maxord | 2 | 2 | 2 | 2 | 2 |
| itl1 | 100 | 100 | 100 | 100 | 100 |
| itl4 | 10 (runs as 100) | 10 (runs as 100) | 10 | 10 (runs as 100) | 10 (runs as 100) |
| gminsteps | 1 | 1 | 1 | 1 | 1 |
| srcsteps | 1 | 1 | 1 | 1 | 1 |

Stock states nothing (no switch), so its column "stated" would be empty. The tool-tip keeps
its words: `This is the default of reltol: 0.001 (asked from <executable>).` What changed on
ver_55 is where the figure comes from and how many times the program is started for the form
(see the look below).

Netlist bytes: `/home/analog/gbs15/R15/Y/deck_bytes.tcl` loads two bench states of the tree
(`tb_bandgap` from a scratch copy of its one folder, `tb_charge_pump` read where it stands;
nothing saved), and writes the tab's fields, the stored options, the plan and the rendered
deck: before, and on the last state of my code, the same bytes once the per-run name of the
test home is replaced (bandgap 1908 bytes, md5 `0b21cfc4cb49`; charge pump 1656 bytes, md5
`fdb09e611412`; folder `/home/analog/gbs15/R15/Y/decks/`).

### The one plain line

Setup > `Simulators...`, the row editor (`Add...` or `Edit...`), the line under the case-mode
line, after `Detect`, for an executable that has the switch ends with:
`It was asked what it has (it states version 55): its options and capabilities were read from
the executable itself.` For a later format: `It can be asked what it has, but answers in a
format this version of ASE-L does not know (format 3), so nothing was read from that answer.`
An executable without the switch gets no such sentence. The run log gains nothing (row F5).

### Papers

Issue file (stamp `tree=ee873322f`, `tclsh tests/headless/issue_stamp.tcl` says
`ISSUE-STAMP: ok (0 problems)`); `doc/claude/specs/ase_l.md` gained the section "What the
executable says about itself (issue 2332)"; `doc/claude/TEST_LESSONS.md` gained the bullet
"Asking another program for its facts"; one quiz question `ase-simulator-asked-not-version`
(topic `ASE-L simulator options`). `NUMBERING.md` is not edited (the driver's).

## In your form (rehearsed, not driven by a real pointer or keys)

Your start line's exec through the tree's gated launcher (`--norecent --script
sky130A/cadence_style_rc`, the sheet `tb_bandgap.sch`), a copy of your settings, a private
Xvfb with openbox, at 1920x1080 (`/home/analog/gbs15/R15/Y/look/a.txt`) and at 1366x768
(`b.txt`), and once on the code as it stood at 1366x768 (`today.txt`). Menu entries were
invoked by their label, buttons by `invoke`, fields filled by `insert`, the row
`ngspice_state1` by one generated press on the list; no XTEST pointer, no key, no hover. No
Tip of the day came up. Both runs ended with exit 0, the tree unchanged, 0 autosave files.

What `today.txt` and `b.txt` differ in, and nothing else:

| step | code as it stood | now |
| --- | --- | --- |
| Simulation > `Options...`, your link (ver_54) | started: decks 2, the question 0 | decks 2, the question 1 |
| Setup > `Simulators...`, `Add...`, the ver_55 file, `Detect` | line ends `...can do everything ASE-L offers.`; decks 4 | the same line and then the new sentence; decks 4, the question 1 |
| the row editor's `OK` at 1366x768 | at 14,268; the line 497x44 | at 14,328, in view; the line 497x104 in a form 513 wide |
| Simulation > `Options...`, ver_55 in force | decks 2 | decks 1, the question 1 (your start-up file is read by a run, so the listing is asked once) |
| the same form opened again | decks 0 | decks 0, the question 0 |

The twelve fields and both tool-tips read the same in the two runs (method shows `gear`, the
state's own input). `OK` and `Cancel` of the options form were in view at both sizes
(`OK` at 441,725 and `Cancel` at 1267,725 on 1366x768).

### Look cards (typed as you type them)

1. `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`,
   Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`, `OK`.
2. Setup > `Simulators...`, `Add...`, Name `look55`, Program
   `/home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice`, `Detect`. Expect the
   line under the case-mode line to end with `It was asked what it has (it states version 55):
   its options and capabilities were read from the executable itself.` and `OK` to be in view.
   Then `OK`, pick `look55` under `Use this one:`, `Close`.
3. Simulation > `Options...`, rest the pointer on the field `reltol`. Expect `0.001` in grey
   italics and the tip `This is the default of reltol: 0.001 (asked from
   /home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice).`
4. With no entry chosen (the program your `PATH` finds, your link to a ver_54 build), step 3
   shows the same twelve figures and the tip names `/home/analog/.local/bin/ngspice`; that
   program has no switch (measured). The row editor of one of your older entries (`v_54`) was
   not rehearsed: its line after `Detect` should carry no such sentence.
The session's title ends with ` *` after step 2 (the choice of simulator is state, as before);
do not save the state unless you want `look55` in it. The entry `look55` stays in your
registry until you remove it in the same window.

## The suite, and how each row was seen red

`tests/headless/test_ase_features_switch_2332.tcl`: sections G (the grammar), A (one start,
with stand-in programs: a whole answer; `[exit 3]` and `$::env(HOME)` as values; ten thousand
lines; a line of a hundred thousand characters; status 1; nothing printed; no final newline; a
line with no `=`; a wrong first line; the standard error; a program that reads its standard
input; one that sleeps 30 s; one that prints without end; a file that is no program), B (the
stamp: same file once, a new date, a new size, other words, the forgetting lever, a refusal
kept, three openings of the form), C (reader and gate), D (the decks beside the switch, on a
stand-in, on stock and on the ver_55 build), E (the tab's defaults), F (the sentence), U (the
form and the row editor on a display). 58 checks with no display, 65 with one.

Red first, three ways, all on the last text of the suite:

1. **My change turned off** (`T2332_OFF=1` takes the adapter's hook `features` out of the
   registration; display arm): `RESULT: 38 FAILED (27 passed)`, every section to its end
   (`runs/redfin4-hookoff.test_ase_features_switch_2332.display.log`). Red, each by itself:
   A1, A2, A4 to A16 (A15b too), B1 to B7, D1, D3, D7, D8, D9, E1, E2, E3, E5, E7, F5, U2,
   U3, U4, U5.
2. **The code as it stood** (`git show HEAD:src/ase.tcl` over `src/ase.tcl`, one run, my file
   put back, md5 compared; display arm): `RESULT: 42 FAILED (9 passed)`
   (`runs/redfin3-asitstands.test_ase_features_switch_2332.display.log`). This is where the
   pure readers are red, which the hook cannot turn off: G1 to G5, C1 to C5, F1 to F4. There
   sections A (after A14), B and D (after D4) stop at a raise and say so in one counted row
   (`A0`, `B0`, `D0`).
3. **One guard weakened at a time** in `src/ase.tcl` (`/home/analog/gbs15/R15/Y/mut/mutate.tcl`
   makes one exact replacement that must match once, `mut/loop.sh` runs the suite with no
   display and puts my file back; md5 compared at the end). The rows that went red, and no
   other row:

   | guard weakened | rows red |
   | --- | --- |
   | a status other than 0 is believed | A8 |
   | an answer with no final newline is believed | G2, A10 |
   | a key twice is believed | G3 |
   | any text before and after `=` is a line | G3 |
   | the gate is true for any value | C3 |
   | the entry's words go along unfiltered | A4 |
   | the answer is not kept | A15b, B1 to B7 |
   | a kept answer is never stale | B2, B3, B4, B5 |
   | the capability answer always carries the key `features` | D3, D4, D6, D8 |
   | the stated default is used although a start-up file is read | E7 |
   | a stated default is not checked against its field | E1, E3, E6 |
   | a stated default is another value | E1, E2, E3, E6, E7 |
   | the standard error is read with the answer | A13 |
   | the scratch folder is not removed | A2, A18 |
   | an empty program name is started | A17 |
   | formats 2 and 3 are known | G4, C2, F2 |
   | no listing deck for a program without the switch | E4, E6, E8 |
   | the size bound is 64 bytes | A1, A4 to A8, A13, B7, D1, D7, D8, D9, E1, E2, E3, E5, E7, F5 |
   | the deadline is 60 seconds | A15, A15b |

**Controls that no lever reddened** (said so that nobody takes them for fences of this
change): A3 (asking moved no netlist folder), D2 (the decks' kept answer is given again; the
decks' own store), D5 (the stock ngspice does not know the switch: what that program does),
U1 (the bench opens), U6 (the button is in view with the longer line), U7 (no background
error).

The suite looks for "an ngspice that has the switch" by starting each candidate ITSELF
(`exe_states_format`). Its first cut asked `ase::sim_features_at`; on the code as it stood
that turned D7 to D9, E5 to E7, F5, U5 and U6 into a `skip:` line. Found in my own last pass
and repaired; so were seven readings that raised and took the rest of their section with
them. The runs above are after both repairs. The suite's one delete (a stand-in's note file)
goes through its own helper `note_rm`, which refuses a path outside the suite's scratch folder.

## What I ran (all after the last edit of `src/ase.tcl`; logs in `/home/analog/gbs15/R15/Y/runs/`)

Each start through `run1.sh`: the guard, `TMPDIR=/home/analog/t15/y`, `nice -n 15 ionice -c 3
env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>`,
one at a time. Stock is `/usr/bin/ngspice`; the executable with the switch is the staged
ver_55 build; both are used inside one run.

| suite | `--nogui` | display | `--logdir` |
| --- | --- | --- | --- |
| `test_ase_features_switch_2332` | PASS 58 | PASS 65 | PASS 65 |
| `test_ase_simcaps_0948` | PASS 211 | PASS 211 | PASS 211 |
| `test_ase_global_options_2283` | PASS 123 | PASS 206 | PASS 215 |
| `test_ase_simwin_variant_1471` | PASS 12 | PASS 23 | PASS 23 |

The same with a stand-in HOME whose `~/.local/bin/ngspice` is a link to the ver_55 build and
is first on `PATH` (what your machine becomes when your link moves): mine 58 / 65 / 65,
`test_ase_global_options_2283` 123 / 206 / 215, `test_ase_simcaps_0948` 211 (`--nogui`),
`test_ase_simwin_variant_1471` 12 (`--nogui`).

`skip:` lines of those runs:
- mine, `--nogui`: `skip: U1..U7 -- no display on this arm: the form of Simulation >
  `Options...` is not made (what a field shows is rows E1 to E8)`; none on the other arms.
- `test_ase_global_options_2283`, `--nogui`: `skip: U1..U41 L1..L3 VA0..VA15 VB1..VB5 VC1 VC2
  VD1..VD7 VE1 VF1..VF4 VG1..VG5 -- the form needs a display`; display: `skip: S20`, `skip: U23
  U27 U33 L1 L2 L3 -- the session log is off on this arm`, `skip: VD2 VD4`; `--logdir`:
  `skip: S20`. These are the suite's own, as before.
- none in `test_ase_simcaps_0948` and `test_ase_simwin_variant_1471`.

Every suite that names a changed proc or one of their callers (found by grep of the names over
`tests/headless/`; the lists are `/home/analog/gbs15/R15/Y/named.txt` and `named2.txt`), each
on its arm, all PASS:
- `--nogui`: `test_ase_variant_1470` 80, `test_ase_probe_deck_1724` 230, `test_ase_optier_0963`
  111, `test_ase_simdlg_0937` 5, `test_sim_probe` 44, `test_rdw_seam_1245` 49,
  `test_rdw_window_1245` 216, `test_ase_core` 698, `test_ase_simchoice_1395` 31,
  `test_ase_simreg_0931` 118, `test_sim_casemode_registry` 43,
  `test_ase_bar_session_sim_1762` 6, `test_ase_campaign_1462` 177,
  `test_ase_campaign_gui_1464` 78, `test_ase_campaign_relative_include_1929` 34,
  `test_ase_predeck_1439` 78, `test_ase_real_sim_1920` 89, `test_ase_trnoise_gui_1467` 19,
  `test_op_dump_altshow` 71, `test_ase_saved_results_1705` 85, `test_ase_window` 72.
- display: `test_ase_window` 392, `test_ase_bar_session_sim_1762` 13,
  `test_ase_campaign_relative_include_1929` 38, `test_ase_core` 698, `test_ase_real_sim_1920`
  93, `test_ase_simchoice_1395` 31, `test_ase_simdlg_0937` 55, `test_ase_trnoise_gui_1467` 65,
  `test_op_dump_altshow` 71, `test_rdw_seam_1245` 49, `test_rdw_window_1245` 274,
  `test_ase_campaign_gui_1464` 164.
- suites that read the text of `src/ase.tcl` or of every registered suite: `test_cosim_golden_e2e`
  46, `test_wave_sigbrowser_0318` 5 (17 on a display), `test_wave_sigbrowser_0319` 24 (35),
  `test_suite_watchdog_1403` 40, `test_arm_need_2239` 18, `test_count_correction_said_2154` 17,
  `test_no_untitled_litter` 30, `test_own_deselect_line_2278` 9.
- the fences, `--nogui`: `test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz`
  808, `test_registered_banner_1626` 10, `test_selflog_grep_guard` 392.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15y`: terminators 2 (want 2),
  hcases and dcases each end with `test_no_untitled_litter`, dups 0, quiz complete=1, stray 0.
- Not run: the full regression (forbidden), `test_regression_concurrency_1476` and
  `test_t1_display_arm` (they drive regression runs of their own).

### Rows of other suites I turned, and why

- `test_ase_simcaps_0948` **P14**: the list of list-valued capability keys is now
  `{casemode_detected features}`.
- `test_ase_simcaps_0948` **J11** (a hung program is started `2` times, was `1`) and **J12**
  (`3`, was `2`): the question of the switch is one more start, inside the same one budget.
  J6 (the whole wait is bounded once) and J14 (the sentence names the seconds waited) went red
  on my first cut and are green unturned: the question now waits at most the budget less one
  second, its time is taken off what the decks get, and its seconds are added to the seconds
  the adapter reports.
- `test_ase_global_options_2283` **D-`<tag>` 1**: expects no deck where the executable states
  its defaults itself, one deck otherwise. **VC1, VC2**: count starts of both kinds (the
  suite's own `vstarted`), because the one start of a sleeping stand-in is now the question.
- `test_ase_simwin_variant_1471`: the fixture that replaces the `capabilities` hook also
  stands in for the new door, or `Detect` reached the stand-in program round the fixture (rows
  WG5 and WG8 were red for that).

## Files changed (`git status --porcelain`)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/specs/ase_l.md
 M src/ase.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_global_options_2283.tcl
 M tests/headless/test_ase_simcaps_0948.tcl
 M tests/headless/test_ase_simwin_variant_1471.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2332-ase-l-asks-an-ngspice-executable-what-it-has.md
?? tests/headless/test_ase_features_switch_2332.tcl
```
and this receipt. `git diff --stat` (tracked files): 8 files changed, 615 insertions, 14
deletions.

## Join

Shared places another item of this batch may also touch:
- `ase::sim_capabilities_at` (the question before the decks; the budget lowered and put back
  round the `capabilities` hook; the key `features` set before the store is written);
- `ase::caps_keys` (band `capability` gained `features`) and `ase::caps_list_valued`;
- `ase::sim_caps_clear`, `ase::sim_caps_forget` (they empty the new store too);
- `ase::sim_why` (two new kinds, `features_read` and `features_later`);
- `ase::variant_sentence` (appends `ase::features_sentence`);
- `ase::backend::ngspice::option_defaults` and the adapter's registration line;
- `src/startup_quiz_bank.tcl` (one entry before `quiz-switch`) and both lists of
  `tests/run_regression.tcl` (my line sits before `test_no_untitled_litter`).
Y2 and Y3 read only: `ase::sim_features`, `ase::feature_get`, `ase::feature_is`.

## What changed that nobody asked for (measured against the code before)

1. On stock and on a build without the switch: one more start of the program per session
   (13 to 35 ms measured), before the first deck. Nothing shown differs.
2. A program that never ends: the whole wait of the capability probe is what it was (one
   budget), and the program is started once more inside it.
3. With an executable that has the switch: the options form starts it fewer times (table
   above), and the row editor's line is taller by the one sentence (60 pixels at your font),
   which moves its `OK` down by as much; it stays in view at 1366x768.
4. A scratch folder `xschem_optdef_<pid>_<n>` is made under the temporary folder for the
   question and removed after it (row A18: none left).

## Gaps I know of

- **Not driven by a real pointer or keys**: the rehearsal invoked menu entries and buttons
  and generated one press on a list row. Hover (the tool-tip) was read from the proc that
  makes the tip's text, not by resting a pointer.
- **Windows** untried: with no `timeout` program the executable is not asked the switch at
  all. The row for that (A15n) runs only on a machine with no `timeout` program, so it did
  not run here and was not seen red.
- **Neighbouring states**: tried by rows: the same file with other words (B4), a file rebuilt
  in place (B2, B3), three openings of the form (B7), the registry's forgetting lever (B5), a
  program that is an editor or no program (A17), a run that reads a start-up file (E7), your
  link moved to ver_55 (the stand-in HOME runs). Reasoned and NOT driven: a second ASE-L
  window and a campaign (the store is per program, not per window); a run under way while the
  form opens.
- The point-76 search (your open questions on this subject) was made after my first build,
  not before it: `/usr/bin/grep -rlE -- '--features|manifest' doc/claude/issues` (five
  unrelated issues), the marks of a ruling kept by you crossed with capability and option
  words (none), `owed.sh show` read only (none on this subject). Nothing of yours covers the
  item.
- `ase::features_sentence` cuts a stated version at 40 characters; a build that states a
  longer one shows it cut (row F3).

## Findings

### F1 LOW, the brief's premise, measured otherwise: the tab `Global` did not show a fixed table

It already asked the executable (issue 2283). I built the narrower reading: the stated
default replaces the PROGRAM'S OWN default; a figure your start-up file sets is still shown as
before. On every executable here the figures before and after are the same.

### F2 LOW, older, beside the item (not cured): ASE-L holds two rules where ver_55 states nine

The tab shows `7 (1 with a code model)` and `10 (runs as 100)` from ASE-L's own two rules. The
ver_55 build states `option.<name>.rule` for reltol, trtol, itl1, itl2, itl4, method, maxord,
minbreak and newtrunc, six of them options of the tab (for example `option.itl1.rule=a value below 100 runs as 100`, which the tab does
not say). See the open card 1.

### F3 LOW, mine, found by my own last pass and cured: the suite's search turned red rows into skips

Said under "how each row was seen red". The lesson is in `doc/claude/TEST_LESSONS.md`.

## Decisions that are the user's

Open cards (the narrower reading is built; the issue file's Open list holds them):

1. **Should the tab show the executable's own rule sentences?** Built: no. The tab shows the
   two rules ASE-L holds; the ver_55 build states nine, six of them for options of the tab
   (F2).
2. **Should the tab `All options` take its options, types, words and defaults from the
   executable?** Built: no; it shows ASE-L's catalogue. The ver_55 build states 59 options.
3. **Should the analyses a form offers come from the executable's `analysis.*` lines (12 on
   ver_55)?** Built: no; they come from the probe deck, as before.
4. **Should a run's log, or the status line after `Detect`, say that the executable was
   asked?** Built: the one sentence in the row editor only.

Confirm cards (choices I had to make to build at all; each with how to undo it):

- C1 **Asked as `-b <words> -n --features`**, the standard input the null device, the
  standard error dropped. The bare switch answers the same bytes. Undo: `features_argv`.
- C2 **Deadline 2 seconds, at most 4 MiB read.** Measured answers took 11 to 35 ms. Undo:
  `ase::features_secs`, `ase::features_max_bytes`.
- C3 **Every answer is kept for the session, "has no switch" and "did not answer in time"
  too**, until the file's date or size changes or you use Setup > `Simulators...`. Undo: in
  `ase::sim_features_at`, keep only `known 1`.
- C4 **A later format: only its number is read**, and nothing is offered from that answer.
  Undo: `features_formats`.
- C5 **The gate is true only for exactly `1`**: a capability the executable numbers `2` is
  not offered until ASE-L is taught what `2` means. Undo: `ase::feature_is`.
- C6 **One bad line and the whole answer is not believed** (a key twice, a character that is
  not printable ASCII, no `=`, no final newline, a status other than 0). Undo: `features_parse`.
- C7 **The question shares the probe's one budget**, so a hung program costs you no more
  seconds than before; three rows of `test_ase_simcaps_0948` were turned for it (above).
- C8 **A program that did not answer the question in time is not given the options form's
  listing deck**: the tab shows the documented defaults and says it could not be asked, as it
  did for such a program before. Undo: the `deadline` line of `option_defaults`.
- C9 **With no `timeout` program the executable is not asked at all**; the decks decide.
- C10 **Its own store beside the decks' answer**, same key, same stamp, same forgetting
  levers, because the options form asks it where the decks must not start.
- C11 **The capability answer carries one new key, `features`, only for a program that has
  the switch.** Undo: the three lines before the store is written in `ase::sim_capabilities_at`.
- C12 **The sentence's words and its one place** (the row editor's line, after `Detect`). Undo:
  the kinds `features_read` and `features_later` of `ase::sim_why`.
- C13 **Where a run reads your start-up file, the tab still shows what the run uses**; only
  "the program's own default" beside it is the stated one, which saves the second deck. Undo:
  `option_startup_reads_none`.
- C14 **A stated default that is empty or not a value its field takes is not shown**; the tab
  keeps what it showed before for that option. Undo: `option_defaults_stated`.
- C15 **The tool-tip keeps its words** (`asked from <executable>`) for both ways of asking.
- C16 **Two entries of one file with different words are asked once each**, as the decks are.
- C17 **The spec went into `doc/claude/specs/ase_l.md`** (no other spec names `ase::caps_keys`);
  the quiz question into the topic `ASE-L simulator options`.

## What the driver must decide

1. Confirm cards C1 to C17 (C3, C5 and C8 are the ones a designer could feel).
2. Open cards 1 to 4 for the decisions page.
3. F1: the task file's "today" for the tab was otherwise; the narrower reading is built.
4. F2: whether the six rule lines ver_55 states for options of the tab become a card of
   their own (open card 1) or wait for the round that feeds the tab `All options`.

## About my own runs

- No start of mine waited at the guard (it prints a line when it waits; none was printed).
- No start wrote a file `/tmp/Xschem.log*`: every start had `TMPDIR=/home/analog/t15/y`, and
  the newest file of that name, listed read only at 00:53 on 16 December, is dated 14 December
  15:29, before my first start. The three rehearsal starts wrote their session logs under my
  `TMPDIR`. At the end I removed from it those three logs and the empty scratch folders that
  the run "the scratch folder is not removed" of the table above had left there, as it must;
  the folder is empty.
- The folders `/tmp/xschem_emergencysave_*` were not touched. 97 of them were made on the
  machine between my first command and 00:53 (at 23:35, 23:36, 00:05 and 00:07; cells `tb`
  and `blk`). The one I read holds the fixture sheet (`V1`, `R1`, three labels) that the
  quit-road and autosave suites write and that neither my suite nor the suites I ran write;
  the later runs of mine left none. I take them for another copy's runs and cannot prove it.
- Autosave files in the copy: 0 before my first start, 0 after the last.
- `src/ase.tcl` was replaced for single runs and put back each time from
  `/home/analog/gbs15/R15/Y/ase_final.tcl` (or its earlier copy), md5 compared after each: by
  `HEAD`'s text for the red-first runs and one "today" rehearsal, and by my text with one
  guard weakened for the runs of the table above. No two runs overlapped. The file in the
  copy now is the final text (md5 begins `b616578e50a1`).
- `test_home_isolation` row H2b was red once at 00:13 (the fixture's own dev display did not
  get its window manager's pid in time) and green on the rerun and on the last run; nothing
  of mine is in that row.
- A simulator was started by hand only for the first measurement (`ask_measure.sh`: `env -u
  DISPLAY` or a private Xvfb, `/dev/null` as the standard input, a `timeout`), in the staged
  folder where it stands; no ngspice tree was written.
- Time by `date`: started 23:35:52 on 15 December, the last run ended 00:55:55 on 16
  December (80 minutes); no wait at the guard.

# The repair pass

16 December 2026, started 01:43:26 by `date`. The driver's nine rulings
(`/home/analog/gbs15/R15/rulings15_Y1.md`) on the second reading
(`/home/analog/gbs15/driver/verify15_Y1.md`, F1 to F9). Where this part and the part above
differ, this part is the last state: letter (e) is withdrawn, the confirm cards C3, C8, C11,
C12, C13, C14 and C15 above are superseded (said under the cards below), and the issue file,
the spec section and the tip of the day describe the copy as it is now. Probes, the reader's
stand-ins copied, the looks and the red runs of this pass: `/home/analog/gbs15/R15/Y/rp/` and
`/home/analog/gbs15/R15/Y/runs/rp*`.

**For the next two items, three procs, each taking the ANSWER:** the reader
`ase::feature_get <answer> <key>`, the gate `ase::feature_is <answer> <key>`, and the reason
`ase::feature_why_not <answer> <key>` (one sentence, `{}` where the gate is true). The answer
is `[ase::sim_features ngspice]`, asked ONCE per opening of a form and then passed to the
three. Every answer also holds `exe`, the file it is about.

## What is built

### Ruling 1 (F1): what the program said is kept, what the moment did is not: built

`ase::sim_features_at` keeps a believed answer and a refusal that is the program's own
(`status`, `noswitch`, `empty`, `cut`, `line`, `twice`) by path, date and size, as before. An
answer whose reason is the moment's (`ase::features_moment`: `deadline`, `big`, `norun`,
`nocd`, `raised`) is not kept: the executable is asked again the next time the answer is
needed. A program that is slow once is believed at the next ask and the gate then reads 1
(row A19). `Detect` asks again (row D10; the look below). The listing deck of the options form
has its try whatever the question did earlier, because that form no longer asks the question
at all (ruling 2).

**What bounds the wait at ONE opening of a form:**
- the options form (Simulation > `Options…`) does not ask the question: its wait is its
  deck's, as before the item (issue 2283's own store keeps "no answer", row VC2);
- a form of the next items calls `ase::sim_features` once and reads every key from that one
  answer: reader, gate and reason take the answer, never the simulator, so they cannot wait;
- and if something asks twice inside one callback all the same, the moment's reason is HELD
  until the event loop turns again (`ase::sim_features_moment_over`, armed by `after 0`), so
  the second ask starts nothing (rows A15b and D10: one start in the moment, the next start
  after the event loop has turned). One `Detect` therefore waits once: the measurement asks
  inside the decks' one budget, and the line that follows reads the held answer;
- the bound of one ask is `ase::features_secs` (2 seconds), or less where the decks' budget
  is nearly spent.

### Ruling 2 (F2): letter (e) withdrawn: built

`ase::backend::ngspice::option_defaults` is, byte for byte, its text at `dd263f070` (md5 of
the proc's text compared), and `option_defaults_stated` and `option_startup_reads_none` are
gone. No line was kept for ruling 1 or 5: neither needs one there. The tab `Global` shows what
a run uses, found by the deck, on every executable; the stated default is shown nowhere.

In your form, at 1366x768, on your link, on the ver_55 build and on stock: the twelve fields
with their look and the twelve tips, 78 lines in all, are the SAME, every one, as the reader's
record of the code before the item (`rp/look_r.txt` against
`/home/analog/gbs15/R15/Yv/r1/look_b1.txt`, the reader's own script `p4.tcl` run in my copy),
and so are the starts made for the form (decks 2, the question 0). What still differs between
the two records is the question's own count at `Detect` and at the script's own asks, the
sentence in the row editor on ver_55, its `OK` (at 14,308, in view; the line is 497x84), and
the gates.

### Ruling 3 (F5): one proc words the reason: built, `ase::feature_why_not`

The words are `ase::sim_why`'s. `<file>` is the answer's `exe`:

1. no switch (`status`, `noswitch`; also `empty`, `cut`, `line`, `twice`):
   `<file> gives no readable answer when asked what it has (an older build has no switch for
   that), so this is not offered with it. Choose a newer build of the simulator in Setup >
   Simulators….`
2. it has the switch and does not list the capability (`absent`, or a value other than 1):
   `<file> says what it has and does not state capability.accuracy=1 (it states no such
   line), so this is not offered with it. Choose a build that states it in Setup >
   Simulators….` (for another value the parenthesis reads `it states capability.accuracy=2`)
3. a format this xschem does not know (`format`):
   `<file> says what it has in a format this xschem does not know (format 3), so this is not
   offered with it. Use a newer xschem with this build, or choose another build in Setup >
   Simulators….`
4. no answer in time, and its kin (`deadline`, `big`, `norun`, `nocd`, `raised`):
   `<file> did not say what it has this time (no answer in time), so this is not offered for
   now. Open this form again to ask it once more.`
5. (not in the ruling; needed so that every reason has a sentence) not asked at all (`nohook`,
   `noexe`, `iseditor`, `nocap`, `noplace`, `notasked`):
   `<file> was not asked what it has, so this is not offered with it.`

### Ruling 4 (F4): three things refused: built

In `features_parse`: `format=` with a leading zero, a sign or anything but digits is not the
format's line (`noswitch`); a value that ends in a blank is no line (`line`); the channel is
read with a line feed as the only line end, a carriage return and a line feed together are
turned into one line end, and a carriage return alone then stands in a line that is refused.

### Ruling 5 (F9): one store: built by taking the copy out

The decks' answer has no key for the executable's answer any more (`ase::caps_keys` and
`ase::caps_list_valued` are their text at `dd263f070`; `ase::caps_features` is gone). The line
of the Simulators window reads the store: `ase::variant_status` without a start
(`ase::sim_features_kept`), `ase::variant_detected` by asking. So the line and a form's gate
cannot differ, and the decks' answer is key for key what it was on every executable, the
ver_55 build included. One call changed in `src/ase_window.tcl`: `ase::ui::simdlg_detect`
hands the entry's words to `ase::variant_detected` (the store's key is the file AND the words).

### Ruling 6 (F6): rows: built

A15 and A16 are bound by what was started and what is no more (the stand-in notes its process
number; the row reads whether that process still exists), with no millisecond in them. J11 and
J12 of `test_ase_simcaps_0948` count the decks and the question under two marks
(`a_note_question`). VC1 and VC2 of `test_ase_global_options_2283` count the decks as before
the item and the question apart (0). D-`<tag>` 1 is its text of before the item: one deck, by
its own fixture.

### Ruling 7 (F7): papers: built

The issue file is rewritten to the copy as it is (what is kept, the tab, `Detect` and the row
editor in the Limits, the labels `Simulators…`, `Options…`, `Edit…` with the product's own
character). The spec section likewise. The row editor's sentence now says what happened and
no more: `It was asked what it has and answered itself (it states version 55).` The tip of the
day: the clause about options and their defaults is out, "is kept" is now "what the program
said is kept", its proof reads the proc that holds the stamp check now; no new question
(`test_startup_quiz` green). The old sentence was looked for in every suite and paper
(`/usr/bin/grep -rl 'were read from the executable itself' src tests doc/claude`): it stands
only in the first part of this receipt, as the record of that pass.

### Ruling 8 (F3, F8): two Limits sentences: built (issue file, Limits)

### Ruling 9: not mine; nothing built. The four open cards stand as written above.

### Procs of this pass (all `src/ase.tcl` unless said)

Added: `ase::sim_features_kept`, `ase::features_moment`, `ase::sim_features_moment_over`,
`ase::feature_why_not`. Changed: `ase::sim_features_at`, `ase::features_run` (the channel's
line end), `ase::features_sentence` (takes the answer), `ase::variant_sentence` (an optional
fourth argument, the answer), `ase::variant_status`, `ase::variant_detected` (an optional
fourth argument, the entry's words), `ase::sim_capabilities_at`, `ase::sim_caps_clear`,
`ase::sim_caps_forget`, `ase::sim_why`, `ase::backend::ngspice::features_parse`;
`ase::ui::simdlg_detect` in `src/ase_window.tcl` (one call). Removed: `ase::caps_features`,
`ase::backend::ngspice::option_defaults_stated`,
`ase::backend::ngspice::option_startup_reads_none`. Back to their text at `dd263f070`:
`ase::caps_keys`, `ase::caps_list_valued`, `ase::backend::ngspice::option_defaults`.

## Rows added or turned, each seen red first

Red on **the copy as it stood at the start of this pass** (my suite with the new rows, display
arm: `RESULT: 35 FAILED (44 passed)`,
`runs/rp-red.test_ase_features_switch_2332.display.log`):

| row | what it holds | what the copy as it stood gave |
| --- | --- | --- |
| E2 (new) | a stand-in installation whose `spinit` sets `reltol=1e-5` and `method=gear` over the ver_55 build: the tab shows what a run uses | `{reltol 0.001 asked} {method trap asked}`, no deck |
| E3 (new) | the same with a start-up file of the user's that sets none of the twelve: nothing laid at that file's door | `source startup`, `own 0.001`, `from <that file>` |
| E1 (turned), E5 (turned) | what the executable states is not what the tab shows; the form does not ask the switch | the stated `0.002`; decks 0 |
| B7 (turned) | three openings of the options form start the deck each time and the switch never | `{1 1 1} 1 0` |
| A15b (turned) | not waited for twice in one moment; asked again at the next need | 1 start, kept |
| A19 (new) | slow once, well afterwards: believed at the next ask, gate 1, then kept | gate 0, 1 start |
| D10 (new) | `Detect` after a slow first answer asks again; the line and the gate agree; one `Detect` does not wait twice | no second start, no sentence |
| D11 (new) | after the cure probe's shorter budget (`ase::probe_cure_entries`) the line and the gate say the same | gate 0, no sentence |
| D1, D8, D9, C5 (turned), C4 (turned) | one store: the decks' answer has no key for the answer; the schema names none | the key `features` |
| G6, G7, G8, A20 (new) | a leading zero or a sign in the format line; a value that ends in a blank; a carriage return alone; a carriage return and a line feed together | `format=01` and `1 ` believed; a lone carriage return taken for a line end |
| R1 to R8 (new) | the reason proc: every reason has its sentence, the sentence names the file, on stock and on the ver_55 build | no such proc |
| F1 to F5, U5 (turned) | the reworded sentence; the line comes from the store | the old words |
| U2, U3, U4 (turned) | the form shows the deck's figure and the tip of before; opened by the deck, the switch not asked | `0.002`, `(asked from <file>)`, one question and no deck |

Controls in that run, green before and after by nature: A15, A16 (turned to the new bound,
same verdict), E4, E6 (the stand-in installation over the STOCK ngspice: `1e-5`, `gear`), E8.

Turned rows of the other suites:

| row | red on | what it gave there |
| --- | --- | --- |
| `test_ase_simcaps_0948` P14 (back to its text of before the item) | my first pass's code (`runs/rp-red-pass1.test_ase_simcaps_0948.nogui.log`) | `{casemode_detected features}` |
| `test_ase_simcaps_0948` J11, J12 (decks and question apart) | the code of before the item (`runs/rp-red-head...`) | question 0 (expected 1) |
| `test_ase_global_options_2283` VC1, VC2 (the question apart, 0) | my first pass's code, display arm | question 1 |
| `test_ase_global_options_2283` D-own 1 (back to its text of before the item) | my first pass's code with the stand-in HOME whose link is ver_55 | decks 0 (expected 1) |
| `test_ase_simwin_variant_1471` WS5 (unturned; its fixture now stands in for the question in the whole suite) | the repaired code with the first pass's fixture | the stand-in program was started by the line after Detect |

J11 and J12 are green on my first pass's code too (one deck and one question there as well):
counting apart is a finer reading of the same starts, so their red is the code of before the
item only.

## The reader's steps of F1, on the repaired code (`rp/slow_r.txt`; the reader's script `p9.tcl`, its stand-in `slowfirst` copied)

| step | the copy as it stood (the reader's `slow_a.txt`) | now |
| --- | --- | --- |
| `Detect` on the slow program | about 2.1 s; no sentence; decks 4, the question 1 | about 2.1 s; no sentence; decks 4, the question 1 |
| `Detect` pressed again | no start; no sentence | the question 2: `... can do everything ASE-L offers. It was asked what it has and answered itself (it states version 55).` |
| the field `reltol` and its tip | `1e-3`; `... ngspice's documented default (<file> could not be asked).` | `0.001`; `This is the default of reltol: 0.001 (asked from <file>).` |
| started for the form | decks 0, the question 0 | decks 2, the question 0 (as before the item) |
| the form opened again | "could not be asked" for the session | decks 0, the question 0; the same twelve figures |

The thirty lines of the tab in that record (fields, tips, starts, buttons) are the same as in
the reader's record of the code before the item (`slow_b.txt`).

## Confirm cards of this pass (asked; chosen; the other option; how to undo)

- R1 **Asked:** nothing may make a form wait twice for one slow program at one opening.
  **Chosen:** a reason of the moment is held until the event loop turns again, so a second
  ask in the same press starts nothing. **Other option:** leave it to each form to ask once
  and pass the answer on (the three readers take the answer, so that already holds for a form
  written that way). **Undo:** the `after 0` line and the second store in
  `ase::sim_features_at`.
- R2 **Asked:** `Detect` asks again. **Chosen:** the line written after `Detect`
  (`ase::variant_detected`) asks the store's door with the entry's words; one call in
  `src/ase_window.tcl` hands them over. **Other option:** ask again inside
  `ase::sim_capabilities_at` whenever the decks' kept answer is given, which would make every
  form that reads the decks' answer wait up to 2 seconds for a program that stays slow.
  **Undo:** the last line of `ase::variant_detected`.
- R3 **Asked:** one store; no second copy, or read the store at the moment: the smaller
  change. **Chosen:** no copy at all: the decks' answer has no key for it, on any executable.
  **Other option:** keep a key that points at the store; it leaves the hole the reader named
  (an answer of the decks stored without the key). **Undo:** the three lines in
  `ase::sim_capabilities_at` of the first pass and the key in `ase::caps_keys`.
- R4 **Asked:** the sentence names the executable's file, given the answer and the key.
  **Chosen:** every answer of `ase::sim_features_at` holds `exe`. **Other option:** a third
  argument, which a caller could fill with another file than the answer's. **Undo:** the line
  `dict set ans exe` and the two guards that return it.
- R5 **Asked:** one sentence for each of four reasons; the words are mine. **Chosen:** the
  five sentences above: a fifth for a program that was not asked at all, and `empty`, `cut`,
  `line`, `twice` read with the first. The capability is named by its key as the executable
  spells it; a form puts its own name of the feature in front. **Other option:** a sentence
  that takes the feature's name as an argument. **Undo:** the kinds `feature_*` of
  `ase::sim_why`.
- R6 **Asked:** the sentence in the row editor says what is true today. **Chosen:** `It was
  asked what it has and answered itself (it states version 55).` **Other option:** a sentence
  that says no form uses the answer yet, which the next two items would make untrue.
  **Undo:** the kind `features_read` of `ase::sim_why`.
- R7 **Asked:** a carriage return and a line feed together is a line end. **Chosen:** the two
  are turned into one line feed before the grammar is read, anywhere in the answer. **Other
  option:** accept them only if every line ends that way. **Undo:** the `string map` line of
  `features_parse`.
- R8 **Asked:** `format=` with a leading zero or anything but digits is refused. **Chosen:**
  such a first line is "no switch" (the reason `noswitch`, kept as the program's own);
  `format=0` is digits with no leading zero and reads as a format this adapter does not know.
  **Other option:** refuse `0` too. **Undo:** the regexp of the format line.
- R9 **Asked:** rows E of my suite and D-`<tag>` of 2283 follow. **Chosen:** D-`<tag>` 1 and
  P14 went back to their text of before the item rather than to a new wording; VC1 and VC2
  kept their text of before the item and gained the question's own count. **Other option:**
  keep the first pass's wording with new figures. **Undo:** `git diff dd263f070` on the two
  suites shows what is left: the helper `a_note_question`, J11, J12, VC1, VC2.
- R10 **Asked:** nothing was asked; `test_ase_simwin_variant_1471` went red at row WS5 once
  the line after `Detect` asked the program itself. **Chosen:** that suite's fixture stands
  in for the question in the WHOLE suite, with "no such switch", and row WS5's sentence now
  says so and names the rows that hold what `Detect` does with the question. **Other
  option:** turn row WS5, which reads "the line after Detect starts no program", so that it
  counts the question's start. **Undo:** take the stand-in out of `hook_install` (and
  `hook_remove`), and turn WS5.

Superseded cards of the first part: C3 (now only what the program said is kept), C8 (gone: the
listing deck always has its try), C11 (gone: no key in the decks' answer), C12 (the words are
R6's), C13, C14, C15 (gone with letter (e)).

The cards of the first part that stand, said again in the same four parts:

- C1 **Asked:** ask the executable itself. **Chosen:** `<executable> -b <the entry's words>
  -n --features`, the standard input the null device, the standard error dropped. **Other
  option:** the bare switch (it answers the same bytes on the ver_55 build; without `-b` an
  executable that has no switch goes on as an interactive program). **Undo:** `features_argv`.
- C2 **Asked:** a hard deadline. **Chosen:** 2 seconds and at most 4 MiB read (measured
  answers: 11 to 35 ms, 11289 bytes). **Other option:** the decks' whole budget. **Undo:**
  `ase::features_secs`, `ase::features_max_bytes`.
- C4 **Asked:** a later format means keys changed meaning. **Chosen:** only its number is
  read; nothing is offered from that answer. **Other option:** read the keys this version
  knows. **Undo:** `features_formats`.
- C5 **Asked:** a feature is offered by one line. **Chosen:** the gate is true only for
  exactly `1`. **Other option:** any number from 1 up. **Undo:** `ase::feature_is`.
- C6 **Asked:** data is never evaluated; hard cases. **Chosen:** one line that is not of the
  grammar, or a status other than 0, and the whole answer is not believed. **Other option:**
  keep the good lines. **Undo:** `features_parse` and the status line of the hook `features`.
- C7 **Asked:** nothing (my choice): the question shares the decks' one budget, so a hung
  program costs no more seconds than before. **Other option:** a wait of its own on top.
  **Undo:** the three lines round the hook in `ase::sim_capabilities_at`.
- C9 **Asked:** a hard deadline. **Chosen:** with no `timeout` program the executable is not
  asked at all. **Other option:** ask without a deadline. **Undo:** the first guard of
  `ase::features_run`.
- C10 **Asked:** kept by path, date and size as the decks' answer is. **Chosen:** a store of
  its own with the same key, stamp and forgetting levers. **Other option:** the decks' store,
  which a form could not fill without starting the decks. **Undo:** the namespace variable
  `ase::sim_features`.
- C16 **Asked:** nothing (my choice): two entries of one file with different words are asked
  once each, as the decks are. **Other option:** one ask per file. **Undo:** `ase::cap_key`.
- C17 **Asked:** the spec and one tip question. **Chosen:** the section went into
  `doc/claude/specs/ase_l.md` and the question into the topic `ASE-L simulator options`.
  **Other option:** a spec file of its own. **Undo:** move the section.

## Look cards, last state (typed as you type them; the labels as the product spells them)

1. `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`,
   Tools > `Launch ASE-L`, Session > `Load State`, `ngspice_state1`, `OK`.
2. Simulation > `Options…`. Expect the twelve fields and their tips to read as they did
   before this item (for example `0.001` in grey italics and `This is the default of reltol:
   0.001 (asked from /home/analog/.local/bin/ngspice).`). `Cancel`.
3. Setup > `Simulators…`, `Add…`, Name `look55`, Program
   `/home/analog/dev/ngspice-ver_55/build-ver_55/stage/bin/ngspice`, `Detect`. Expect the line
   under the case-mode line to end with `It was asked what it has and answered itself (it
   states version 55).` and `OK` to be in view. `OK`, then `Close`.
4. The same `Add…` and `Detect` with Program `/usr/bin/ngspice`: the line has no such
   sentence.
Rehearsed at 1366x768 by the reader's own script in my copy (`rp/look_r.txt`): entries and
buttons invoked, no real pointer, no keys. The entry `look55` stays in your registry until you
remove it in the same window; do not save the state unless you want it there.

## Gaps I know of (the repair pass)

- The hold lasts until the event loop turns. A form that calls a full `update` between two
  asks would wait twice; no form asks yet, so this was driven by rows (A15b, D10) and by
  `Detect` in the look, not by a form of the next items.
- A program that STAYS slow costs up to 2 seconds at every `Detect` and at every opening of a
  form that reads the answer. That is the ruling; the issue file's Limits say it.
- `ase::variant_detected` called without the entry's words asks with none (its only caller
  in the tree passes them).
- With no display (`--nogui`) the event loop turns only where a script calls `update`: two
  asks of one script wait once.
- The look of this pass was made at 1366x768 only (the reader's size); the row editor's `OK`
  at 1920x1080 is row U6. No real pointer and no keys, as in the first part.
- Windows and a machine with no `timeout` program: untried, as before.

## Findings (the repair pass)

### F4 LOW, mine (a choice, card R8): `format=0` is read as a format the adapter does not know

Not a refusal: the row editor would say "answers in a format this version of ASE-L does not
know (format 0)". The simulator's paper starts its formats at 1.

### F5 LOW, mine: J11 and J12 are red only on the code of before the item

Said under the rows. Their new figures hold on my first pass's code too.

## What the driver must decide (the repair pass)

1. Confirm cards R1 to R10 (R1 and R2 are the ones that shape how the next items ask).
2. Whether the fifth sentence ("was not asked what it has") is wanted as worded, or folded
   into the first.
3. F4: whether `format=0` should be refused outright.

## What I ran after the last edit of the tree's code (logs `runs/rpf.*`, `runs/rpfam.*`, `runs/rplink55.*`)

Each start through `run1.sh` as in the first part (the guard, my `TMPDIR`, one at a time). The
stock ngspice and the staged ver_55 build are both used inside each run of my suite.

| suite | `--nogui` | display | `--logdir` |
| --- | --- | --- | --- |
| `test_ase_features_switch_2332` | PASS 72 | PASS 79 | PASS 79 |
| `test_ase_simcaps_0948` | PASS 211 | PASS 211 | PASS 211 |
| `test_ase_global_options_2283` | PASS 123 | PASS 206 | PASS 215 |
| `test_ase_simwin_variant_1471` | PASS 12 | PASS 23 | PASS 23 |

The same with the stand-in HOME whose `~/.local/bin/ngspice` is a link to the ver_55 build:
mine 72 / 79 / 79, `test_ase_global_options_2283` 123 / 206 / 215, `test_ase_simcaps_0948` 211
and `test_ase_simwin_variant_1471` 12 (`--nogui`).

`skip:` lines: mine, `--nogui`: `skip: U1..U7 -- no display on this arm: the form of
Simulation > `Options…` is not made`; `test_ase_global_options_2283`: its own, as in the first
part (`U1..U41 ... VG1..VG5` with no display; `S20`, `U23 U27 U33 L1 L2 L3`, `VD2 VD4` on the
display; `S20` with `--logdir`). None in the other two.

Every suite that names a proc changed in this pass or one of their callers (grep of the names
over `tests/headless/`: `rp/named.txt`), all PASS:
- `--nogui`: `test_ase_bar_session_sim_1762` 6, `test_ase_campaign_1462` 177,
  `test_ase_campaign_relative_include_1929` 34, `test_ase_core` 698, `test_ase_optier_0963` 111,
  `test_ase_probe_deck_1724` 230, `test_ase_real_sim_1920` 89, `test_ase_simchoice_1395` 31,
  `test_ase_simdlg_0937` 5, `test_ase_simreg_0931` 118, `test_ase_terminal_pick_1724` 274,
  `test_ase_trnoise_gui_1467` 19, `test_ase_variant_1470` 80, `test_op_dump_altshow` 71,
  `test_rdw_seam_1245` 49, `test_rdw_window_1245` 216, `test_sim_casemode_registry` 43,
  `test_ase_window` 72, `test_ase_campaign_gui_1464` 78, `test_ase_predeck_1439` 78,
  `test_sim_probe` 44, `test_ase_saved_results_1705` 85.
- display: `test_ase_window` 392, `test_ase_bar_session_sim_1762` 13,
  `test_ase_campaign_relative_include_1929` 38, `test_ase_core` 698, `test_ase_real_sim_1920`
  93, `test_ase_simchoice_1395` 31, `test_ase_simdlg_0937` 55, `test_ase_trnoise_gui_1467` 65,
  `test_op_dump_altshow` 71, `test_rdw_seam_1245` 49, `test_rdw_window_1245` 274,
  `test_ase_campaign_gui_1464` 164, `test_ase_terminal_pick_1724` 274.
- suites that read every registered suite's text: `test_suite_watchdog_1403` 40,
  `test_arm_need_2239` 18, `test_count_correction_said_2154` 17, `test_no_untitled_litter` 30,
  `test_own_deselect_line_2278` 9.
- the fences, `--nogui`: `test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz`
  808, `test_registered_banner_1626` 10, `test_selflog_grep_guard` 392.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15y`: terminators 2 (want 2),
  both lists end with `test_no_untitled_litter`, dups 0, quiz complete=1, stray 0.
- The decks' answers and the tab's values on stock, on the ver_55 build and on your link
  (`answers.tcl`): 0 differing lines against the record of the code before the item
  (`before_answers.txt` against `rp/answers_rp.txt`, the milliseconds masked); the first pass
  had one new line there, the key that is gone. The rendered decks of the two bench states:
  the same bytes as before the item.

One guard of this pass weakened at a time, and the rows that went red (`rp/mut.py`, my file
put back after each, md5 compared at the end):

| guard weakened | rows red |
| --- | --- |
| a reason of the moment is kept after all | A15b, A19, D10, D11 |
| nothing is held for the moment | A15b, D10 |
| the line after `Detect` only reads what is kept | D10 |
| a value may end in a blank | G7 |
| a leading zero is read as the number | G6 |
| a carriage return and a line feed are not turned into a line end | G8, A20 |

`git status --porcelain` at the end:

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/specs/ase_l.md
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_global_options_2283.tcl
 M tests/headless/test_ase_simcaps_0948.tcl
 M tests/headless/test_ase_simwin_variant_1471.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2332-ase-l-asks-an-ngspice-executable-what-it-has.md
?? doc/claude/left_1915_batch/receipts/R15-Y1-fix.md
?? tests/headless/test_ase_features_switch_2332.tcl
```

`src/ase_window.tcl` is new in this list (one call, ruling 5).

## Join (the repair pass)

Beside the places named in the first part: `ase::variant_status` and `ase::variant_detected`
(the answer handed to `ase::variant_sentence`), `ase::ui::simdlg_detect` in
`src/ase_window.tcl` (one argument more), and `ase::sim_why` (the kinds `feature_noanswer`,
`feature_absent`, `feature_format`, `feature_moment`, `feature_notasked`; `features_read`
reworded). `ase::caps_keys`, `ase::caps_list_valued` and
`ase::backend::ngspice::option_defaults` are no longer touched by this item. The next two
items read `ase::sim_features` (once per opening), `ase::feature_get`, `ase::feature_is`,
`ase::feature_why_not`; `ase::caps_features` does not exist any more.

## About my own runs (the repair pass)

- No start waited at the guard. Time by `date`: started 01:43:26, the last run ended
  02:22:07 (39 minutes).
- One batch of mine (the four suites on three arms, then the five fences) was moved to the
  background by the tool after three minutes; I started nothing until it had ended.
- `src/ase.tcl` was replaced for single runs and put back each time, md5 compared: by my first
  pass's text and by the text of before the item for the red runs of the other suites' rows,
  and by the repaired text with one guard weakened for the table above. The file in the copy
  now is the repaired text (md5 begins `1466684f52b2`).
- The reader's folder `/home/analog/gbs15/R15/Yv/r1/` was read and not written: its two look
  scripts and its stand-in `slowfirst` were copied into `rp/` with my paths.
- No start wrote `/tmp/Xschem.log*` (the newest is still dated 14 December 15:29). The two
  look starts wrote their session logs under my `TMPDIR`; I removed them by their full paths
  and the folder is empty. Autosave files in the copy: 0. No folder
  `/tmp/xschem_emergencysave_*` was made on the machine since this pass began.
- No ngspice tree was written; the staged executable was run where it stands, by the product
  and by my suite's own search and stand-in wrappers.

# The last small pass

16 December 2026, 02:55 to 03:17 by `date`; the machine restarted at 03:15:50, during the
pass's last run, and every run of the list was made again after the restart (09:57 to 10:03 by
`date`), with the same counts. The driver's rulings 10 to 16 on the closing
reader's findings C1 to C7. Product now: `src/ase.tcl` md5 begins `613f5108e7fa` (a copy:
`/home/analog/gbs15/R15/Y/ls/ase_ls.tcl`); against the repair pass's product 128 changed
lines of `src/ase.tcl` and one call in `ase::ui::simdlg_detect`.

## Each ruling

- **10 built.** The fifth sentence is gone; one sentence per road, each a row on its road
  (R9 to R15). `nocap` is neither kept nor held, and the question looks for a `timeout`
  program again where the session found none (`ase::cap_timeout_again`).
- **11** nothing to build.
- **12 built.** In `ase::sim_capabilities_at` the question is put after the decks' folder is
  known; with no folder a measurement asks nothing (row S1).
- **13 built, after the check.** The cure was NOT true as the code stood: at `Detect` a kept
  "gave no answer" was read back from the store and no program was started. `Detect` now lets
  that go first (`ase::sim_features_ask_again`, one line in `ase::ui::simdlg_detect`); then the
  first sentence names the press (rows S2, U8, R2). Card L1.
- **14 built.** (a) `format=0` reads as "no switch" (row G9). (b) the fourth sentence's
  parenthesis names what the moment did (row R5). (c) after a `Detect` whose question got no
  answer for a reason of the moment the row editor's line says so, from the same words
  (`ase::features_moment_words`, through `ase::sim_why features_notnow`; row D12).
- **15 built.** Row WS5's sentence says that it holds the decks' answer, that the question is
  stood in for in that suite, and which rows hold what `Detect` does with the question.
- **16 built.** The first part of this file says at its top that the last part is the state
  and names the three procs that are gone; the issue file lists the sentences as the product
  prints them; the tip says what is true today (after `Detect` the entry says that the program
  answered); card R10 is in four parts.

## The final words of every sentence of `ase::feature_why_not`, by reason

`<file>` is the answer's `exe`. `<key>` is the capability's key as the executable spells it.

| reason of the answer | sentence |
|---|---|
| `status`, `noswitch`, `empty`, `cut`, `line`, `twice` (and a reason nobody named, with a file) | `<file> gives no readable answer when asked what it has (an older build has no switch for that), so this is not offered with it. Choose a newer build of the simulator in Setup > Simulators…, or press Detect in its entry there to ask this file again.` |
| the line is not stated | `<file> says what it has and does not state <key>=1 (it states no such line), so this is not offered with it. Choose a build that states it in Setup > Simulators….` |
| the line has another value `<v>` | `<file> says what it has and does not state <key>=1 (it states <key>=<v>), so this is not offered with it. Choose a build that states it in Setup > Simulators….` |
| a later format `<n>` | `<file> says what it has in a format this xschem does not know (format <n>), so this is not offered with it. Use a newer xschem with this build, or choose another build in Setup > Simulators….` |
| `deadline` | `<file> did not say what it has this time (no answer in time), so this is not offered for now. Open this form again to ask it once more.` |
| `big` | the same with `(an answer too long)` |
| `norun`, `nocd` | the same with `(it could not be started)` |
| `raised` | the same with `(its answer could not be read)` |
| `noplace` | the same with `(no temporary folder could be made to ask it in)` |
| `notasked` | the same with `(it has not been asked yet)` |
| `nocap` | `<file> cannot be asked what it has on this machine yet: there is no timeout program to end a question that gets no answer, so this is not offered for now. Install timeout (GNU coreutils), then open this form again to ask it.` |
| `iseditor` | `<file> is xschem itself, not a simulator, so it was not asked what it has and this is not offered with it. Point the entry at a simulator program in Setup > Simulators….` |
| `nohook` | `<file> cannot be asked what it has: ASE-L has no way to ask this kind of simulator, so this is not offered with it.` |
| `noexe`, and an answer with no file | `No simulator program was found, so this is not offered. Choose one in Setup > Simulators….` |

The row editor's line after a `Detect` at which the moment gave no answer ends:
`It did not say what it has this time (<the same words of the moment>); press Detect to ask it once more.`
Which reasons are kept: the first row's six (until `Detect`, `OK` in the
Simulators window, or a file that changed); the moment's five are held until the event loop
turns; `noplace`, `nocap`, `notasked`, `iseditor`, `nohook`, `noexe` are neither kept nor held.

For the next two items: once per opening `set f [ase::sim_features ngspice]`, then
`ase::feature_is $f <key>` and `ase::feature_why_not $f <key>`; the sentence is whole and
needs no words added.

## Rows added or turned, each seen red first

Run on the product of before this pass (md5 `1466684f52b2`), display arm:
`RESULT: 15 FAILED (76 passed)`; the red lines are kept in
`/home/analog/gbs15/R15/Y/ls/red_rows.txt`. After the product edits: all green.

| row | what it holds | red on the code before |
|---|---|---|
| G9 (new) | `format=0` reads as no switch | `{known 0 1 0}` twice |
| D12 (new) | the line of a `Detect` at which the program was slow says so and names the press | no such words |
| R2 (turned) | the first sentence with its second cure | the sentence without it |
| R5 (turned) | the parenthesis per reason, `noplace` and `notasked` in that family | `(no answer in time)` for all |
| R6 (turned) | `nocap`, `iseditor`, `nohook`, no executable: each its own sentence | the fifth sentence |
| R9 (new) | no program: the ask's own answer gives the sentence | the fifth sentence |
| R10 (new) | no `timeout` program: sentence, and not kept (the next ask starts the file, gate 1) | the fifth sentence; gate 0, no start |
| R11 (new) | a session that found no `timeout` looks again at the next question | `{0 0}` |
| R12 (new) | no temporary folder: its cause, and the next ask is believed | the fifth sentence |
| R13 (new) | what is kept, read before anybody asked: its cause, nothing started | the fifth sentence |
| R14 (new) | the entry that points at xschem itself | the fifth sentence |
| R15 (new) | a simulator there is no way to ask | the fifth sentence |
| S1 (new) | no folder for the decks: three measurements put no question; a form's ask still does | 1 question start |
| S2 (new) | a kept "gave no answer" is let go by `Detect`'s step, the file is started again and believed; a believed answer is not let go | no such proc |
| U8 (new, display) | the real `Detect` button asks a file again that is kept as one that gave no answer | gate stayed 0 |
| R7 (adjusted, was green) | the no-program sentence names no file | |

`test_startup_quiz` row A4 went red once in this pass by my own edit (the character `…` in
the tip); the tip now spells `Simulators...` as the bank does, and the row is green.

## Confirm cards (my choices; the rulings are the driver's)

- L1 **Asked:** to check that pressing `Detect` asks the file again before writing that cure.
  **Chosen:** it was not true, so `Detect` now lets a kept "gave no answer" about that file go
  before it measures; one press starts the file once, and an answer that was believed stays.
  **Other option:** leave `Detect` as it was and not write the cure (then `Edit…`, `OK` is the
  one way to have a file asked again in a session). **Undo:** take the line out of
  `ase::ui::simdlg_detect` and the clause out of the first sentence; rows S2, U8 and R2 turn.
- L2 **Asked:** the `timeout` reason is not kept, and installing it and opening the form again
  asks. **Chosen:** the session remembers "no `timeout`" in two places (`cap_timeout_prefix`
  and Tcl's `auto_execs`), so the question looks again where none was found
  (`ase::cap_timeout_again`); once it is found the probe decks use it too. **Other option:**
  keep the session's memory and say "start xschem again". **Undo:** `ase::features_run` calls
  `ase::cap_timeout_cmd` and the sentence's last words change; row R11 turns.
- L3 **Asked:** nothing on whether `nocap` is held for the moment. **Chosen:** neither kept
  nor held: no program was started, so there is nothing to wait for twice. **Other option:**
  hold it until the event loop turns, as the moment's five. **Undo:** the one line in
  `ase::sim_features_at`.
- L4 **Asked:** three wordings for what the moment did. **Chosen:** a fourth for `raised`,
  `its answer could not be read`: there the program was started. **Other option:** `it could
  not be started` for `raised` too. **Undo:** one line of `ase::features_moment_words`; row R5.
- L5 **Asked:** "the editor's entry, not a simulator". **Chosen:** the sentence says `xschem
  itself`, the words of the registry's own sentence for that file (`ase::sim_is_editor` is
  true for xschem's executable, not for a text editor). **Other option:** "the editor's
  entry". **Undo:** the words of `feature_iseditor`; rows R6 and R14.
- L6 **Asked:** nothing on the line when the decks did not answer either. **Chosen:** the
  sentence of ruling 14 (c) is added where the decks' answer gave a line; where the decks gave
  none the line stays empty and the status line says why, as before. **Other option:** say it
  on an otherwise empty line. **Undo:** the arm in `ase::features_sentence`.

## Counts by arm (no display / display / log folder)

The runs were made again after a restart of the machine (logs `ls-r.*` in
`/home/analog/gbs15/R15/Y/runs/`); the figures below are those runs', and they equal the
figures of the runs before the restart (logs `ls-f.*`).


- `test_ase_features_switch_2332` 83 / 91 / 91 (no display: `skip: U1..U8`)
- `test_ase_simcaps_0948` 211 / 211 / 211
- `test_ase_global_options_2283` 123 / 206 / 215
- `test_ase_simwin_variant_1471` 12 / 23 / 23
- `test_startup_quiz` 808 / 893 / 893
- `test_issue_stamp` 102; `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
  problems)`; `check_lists.tcl`: terminators 2, both lists end with `test_no_untitled_litter`,
  dups 0, quiz complete, stray 0.
- Beside them, all PASS, run before the restart only (`test_count_correction_said_2154`
  after it too): display `test_ase_simdlg_0937` 55, `test_sim_casemode_registry` 43,
  `test_ase_window` 392; no display `test_ase_core` 698, `test_ase_variant_1470` 80,
  `test_suite_watchdog_1403` 40, `test_home_isolation` 123, `test_selflog_grep_guard` 392,
  `test_registered_banner_1626` 10, `test_count_correction_said_2154` 17.

## Not done in this pass

- No guard was weakened one at a time; each row's evidence is the red run on the code before.
- No row presses `Detect` on a slow program on a display: D12 holds that line through
  `ase::variant_detected`, U5 and U8 hold the button's own call.
- The rest of the family and the whole regression were not run.

## About my own runs

Every start went through the guard and `nice -n 15 ionice -c 3`, one at a time, off screen
(`env -u DISPLAY AUDIT_DISPLAY=private`), `TMPDIR=/home/analog/t15/y`, which is empty. No
`/tmp/Xschem.log*` was written (the newest is of 14 December 15:29), no
`/tmp/xschem_emergencysave_*` folder was made since 02:55. `git status --porcelain`: the same
twelve lines as after the repair pass (nine ` M`, three `??`). Nothing committed.

What the restart cost: one run was cut (`test_issue_stamp`, the second of a batch of two; its
log had no verdict line) and was made again with the whole list. No edit was cut: `info
complete` is 1 for every Tcl file I changed, the product's md5 equals its copy's, this
section is whole. The cut run left one folder in my temporary folder
(`/home/analog/t15/y/xvfb-run.Z2Atcp`, holding one `Xauthority` file); I removed it by that
path, and the folder is empty again. No `/tmp/Xschem.log*` is newer than 14 December 15:29
and no `/tmp/xschem_emergencysave_*` folder is newer than 02:55 after the second set of runs.
