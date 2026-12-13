# R14 N2 (issue 2283): the tab `Global` of Simulation > `Options…`, with the simulator's own defaults

Builder's receipt. Copy `/home/analog/g14n2` (worktree at `764c0bf5d`), nothing committed.
Started 01:29:28, ended 02:33:14 (MST, 13 December 2026, each from `date`): 64 of 150 minutes.
Waited for the guard: 0 s (it never printed a wait line).

(From here to `## Housekeeping`: the first builder's receipt, as written at 02:33, with its cards 9
and 12 corrected. The repair pass has its own section at the end, `## The repair pass`; where
the two differ, the later one holds.)

Procs added, adapter (`ase::backend::ngspice`, `src/ase.tcl`): `global_options` (and the table of
the same name), `option_defaults`, `option_default_word`, `option_default_note`; three hook lines in
`::ase::register_backend ngspice` after `effective_lookup`.
Procs added, core (`src/ase.tcl`): `ase::global_options`, `ase::opt_defaults_secs`,
`ase::opt_defaults_asked`, `ase::opt_defaults_at`, `ase::opt_defaults_workdir`,
`ase::opt_defaults_forget`, `ase::opt_default_for`, `ase::global_option_check`,
`ase::state_option_global`, `ase::state_option_set`, `ase::global_option_changes`.
Procs added, form (`src/ase_window.tcl`): `ase::ui::gopt_tab_label`, `gopt_entry`, `gopt_names`,
`gopt_default`, `gopt_hint`, `gopt_build`, `gopt_unsay`, `gopt_gone`, `gopt_style`, `gopt_restyle`,
`gopt_suggest`, `gopt_put`, `gopt_value`, `gopt_begin`, `gopt_key`, `gopt_emptied`, `gopt_refresh`,
`gopt_tab`, `gopt_tip_text`, `gopt_tip_motion`, `gopt_ok`, `gopt_cancel`, `ase::ui::set_sim_option`.
Procs changed: `ase::ui::sim_options_dialog` (tabs, pages, `OK`, `Cancel`),
`ase::ui::optsheet_fill` (one last line), `ase::ui::apply_theme` (one line).

## What is built

1. **The form.** Simulation > `Options…` opens on a first tab `Global`; what the form held before
   is the second tab `All options`, its widgets at their old paths. `Global` has twelve fields:
   reltol, abstol, vntol, chgtol, trtol, gmin, method, maxord, itl1, itl4, gminsteps, srcsteps, each
   with its unit and one line of help.
2. **Suggestion text.** A field nobody filled shows the default of the executable that will run,
   grey and italic; the field is editable (a click, a paste or the first printable key empties it
   and takes the input in the ordinary look). Emptying a field brings the default back.
   Nothing input writes nothing into the deck (rows K1 to K4 over every committed `*.state` file
   of the tree: the deck is the same text with the code and without a row).
3. **The tool-tip** over a default says it is the default, its figure, and where the figure comes
   from (`asked from <exe>`, or `<sim>'s documented default (<exe> could not be asked)`); over an
   input it says the input and the default; a rule line follows where the default depends on the
   circuit; a last line names rows of the same option set for one analysis on the other tab.
4. **Where a default comes from.** ONE proc, `ase::opt_default_for {sim name}`, answers "the
   default of option X for this executable" (`value source exe short rule shown`); ONE table,
   the adapter's `global_options`, lists the tab's options. The executable is asked once
   (a two-line deck, `op`, then the `option` listing; 11 to 34 ms measured), with the run's own
   words, bounded at 2 s, in a folder of its own under the temp folder; the answer is kept per
   executable and arguments (`ase::cap_key`, `ase::cap_stamp`) and an answer nobody got is not kept.
   With no answer the table's documented figure is shown and the tool-tip says so.
5. **Circuit-dependent defaults are shown with their rule, never bare**: trtol shows
   `7 (1 with a code model)`; itl1 and itl4 below 100 would show `(runs as 100)`.
6. **One store.** `OK` writes the changed fields as global rows of the state's `options` list
   through `ase::state_option_set` and `ase::session_update`; the sheet on the other tab reads
   the same rows. No new state key (row C21 reads a saved state's keys).
7. **Refusal.** `OK` checks the changed fields (`ase::global_option_check`): a number, a whole
   number, or one of the words; one sentence under the fields and in the Command window, the
   keyboard in the refused field, nothing written (all or nothing). The sentence goes at the
   next key or click in a field.
8. **Buttons and keys.** `OK` and `Cancel` packed first at the bottom, in view at 1366x768
   (form 937x490 on `Global`, 867x574 on `All options`) and with the window dragged to 220 high.
   Return in a field is `OK`; Escape is `Cancel`; Tab walks the fields in the table's order.
9. **Session log.** One line per changed option, `ase::ui::set_sim_option <key> <name> <value>`;
   a replay of the log in a second xschem ends with the same rows (rows L1 to L3, `--logdir`).
10. **Papers.** Research note `doc/claude/code_analysis/ngspice_accuracy_options_2283.md` (its
    section 4, "What ngspice could give", is the list to forward: name, type, default measured on
    each executable, the rule where it depends on the circuit); issue file
    `doc/claude/issues/2283-ase-options-global-tab-with-the-simulators-defaults.md` (stamped;
    `tclsh tests/headless/issue_stamp.tcl` says `ISSUE-STAMP: ok (0 problems)`); one quiz
    question `ase-global-options-grey-default` under a new topic `ASE-L simulator options`;
    look card `/home/analog/gbs15/R14/cards/N2_look.md` (14 steps).

### The suite, and how each part was seen red

`tests/headless/test_ase_global_options_2283.tcl`, registered in `hcases` and `dcases` of
`tests/run_regression.tcl` before `test_no_untitled_litter`. Sections: C (core, C1 to C21),
D (defaults asked from stock `/usr/bin/ngspice` and from the user's link, D-stock 1 to 6, D-own
1 to 6, D7 to D10), K (deck, K1 to K4), U (the form, U1 to U42, display), L (replay, L1 to L3).

| arm | verdict line | skip line |
|---|---|---|
| `--nogui` | `RESULT: ALL PASS (43 checks)` | `skip: U1..U41 L1..L3 -- the form needs a display (this arm has none)` |
| display | `RESULT: ALL PASS (87 checks)` | `skip: U23 U27 U33 L1 L2 L3 -- the session log is off on this arm (run with --logdir)` |
| `--logdir` | `RESULT: ALL PASS (93 checks)` | none |
| display, `AUDIT_SCREEN=1366x768x24` | `RESULT: ALL PASS (87 checks)` (02:31:14) | as the display arm |

Seen red:
- **On the code before** (`XSCHEM=/home/analog/g14wb/src/xschem`, `--logdir`): sections C, D, K
  and U each raise at their first row (no such proc, no `.tabs.g`): 4 FAILED, 2 passed.
- **Sabotage 1** (`--logdir`; removed: the restyle hook, the refresh in `optsheet_fill`, the log
  line, the read of the kept answer): 11 FAILED: D-stock 5, D-own 5, U7, U15, U18b, U23, U25,
  U27, U28, U36, L3. Code put back (`cmp` equal).
- **Sabotage 2** (`--nogui`; `ase::cap_workdir` in place of the probe's own folder): D10 red.
  Code put back (`cmp` equal).
- Rows not seen red one by one: the rest of C and U beyond the Before run, which only shows
  that they raise without the code.

### Neighbours and fences on the final code (`/home/analog/gbs15/R14/N2/final_runs.txt`)

`--nogui`, all PASS: test_ase_optsheet_1441 72, test_ase_dialogs 38, test_ase_effective_1442 102,
test_ase_run_seed 14, test_ase_wheel_over_dropdown_1934 0, test_ase_options_1437 75,
test_issue_stamp 102, test_startup_quiz 736, test_ase_saved_results_1705 85,
test_registered_banner_1626 10, test_no_untitled_litter 28.
Display, all PASS: test_ase_optsheet_1441 105, test_ase_dialogs 408, test_ase_effective_1442 102,
test_ase_run_seed 14, test_ase_wheel_over_dropdown_1934 9, test_ase_window 392.
`--logdir`, all PASS: test_ase_optsheet_1441 105, test_ase_dialogs 408.

Earlier, before the last small edits (`gopt_unsay`, the `break` after Return, three suite rows),
all PASS and not run again: `--nogui` test_ase_optexport 70, test_ase_optier_0963 111,
test_ase_simcaps_0948 211, test_ase_window 72, test_ase_core 698, test_ase_pane_dividers_1737 9,
test_ase_simchoice_1395 31, test_home_isolation 123; display test_ase_options_1437 75,
test_ase_optexport 70, test_ase_simcaps_0948 211, test_ase_core 698,
test_ase_pane_dividers_1737 75, test_ase_simchoice_1395 31, test_startup_quiz 821,
test_issue_stamp 102, test_home_isolation 123, test_registered_banner_1626 10,
test_ase_saved_results_1705 98, test_no_untitled_litter 29.

The full regression was not run (not mine to run).

### Rehearsal in the user's form

Start line as the user types it (`--script sky130A/cadence_style_rc --norecent`, a copy of the
settings, openbox), off screen: at 1366x768 and at 1920x1080 the look card's 14 steps as typed,
every "See" read from the product (`/home/analog/gbs15/R14/N2/reh/logs`, pictures in
`/home/analog/gbs15/R14/N2/reh/shots`). Found there and repaired: the form was 815x710 with
wrapped help (now 937x490); a tool-tip of one line 1322 wide (now two lines); the refusal
sentence stood after the bad value was gone (now goes at the next key; row U21b).

### What "today" measured (the code before, same form, 1366x768)

The form `Simulation Options` was 867x544 with ONE button, `Close`. Return on the form did
nothing; Escape closed it. Its row editor `Add Simulation Option` has `OK` and `Cancel`, takes
`reltol abc` with no check, and its `OK` writes no session-log line.
So the brief's "OK, Cancel and Return as the form has them today" described buttons the form did
not have: see card 1.

### Files changed (`git status --short`)

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_optsheet_1441.tcl
 M tests/headless/test_ase_wheel_over_dropdown_1934.tcl
 M tests/run_regression.tcl
?? doc/claude/code_analysis/ngspice_accuracy_options_2283.md
?? doc/claude/issues/2283-ase-options-global-tab-with-the-simulators-defaults.md
?? doc/claude/left_1915_batch/receipts/R14-N2-fix.md
?? tests/headless/test_ase_global_options_2283.tcl
```

Outside the copy: the look card at the path the brief names,
`/home/analog/gbs15/R14/cards/N2_look.md`. That folder is not one of the three I may write in;
the write was not refused, and a copy is at `/home/analog/gbs15/R14/N2/N2_look.md`.

### What changed that nobody asked for

- The form opens on `Global`; to reach the list a user now clicks `All options` (opened from an
  analysis form's `Simulator Options…` it still comes up on the list, card 11).
- `Close` is now `Cancel` (same widget path) and there is a new `OK`.
- The window is 937x490 on `Global` and 867x574 on `All options` (was 867x544); switching tabs
  resizes it.
- Opening the form starts the simulator once for about 30 ms (once per executable in a session).
- The form refreshes its fields when it gets the keyboard.

## Choices I made (COMMON point 115), one card each

1. **`OK` and `Cancel`.** Asked: "OK, Cancel, Return as the form has them today"; the form had
   only `Close`. Built: `OK` writes the changed fields, `Cancel` (the old `Close`) and Escape
   drop them. Other option: each field written when it loses the keyboard, one button `Close`,
   as the list on the other tab works. Undo: in `ase::ui::sim_options_dialog` drop
   `$w.btns.proceed` and call `ase::ui::gopt_ok` from the field's `<FocusOut>`.
   `Cancel` does not take back rows written by the list's own row editor.
2. **The second tab's name is `All options`.** Asked: "today's content under a second tab".
   Other option: `Sheet`, `Per analysis`. Undo: the text of `$w.tabs.a`.
3. **Tabs are two flat radio buttons**, the idiom of the Outputs pane. Other option:
   `ttk::notebook` (a second look in one window). Undo: `ase::ui::gopt_tab` and the two buttons.
4. **Twelve options** (listed above). Asked: a short list of 8 to 12. Left out: xmu, itl2,
   pivrel, pivtol, interp, rshunt, cshunt, temp/tnom, klu, a largest time step (reasons in the
   research note, section 3). Undo or add: one row of the adapter's `global_options` table.
5. **A circuit-dependent default shows its rule in the field** (`7 (1 with a code model)`).
   Other option: read the netlist for an `A` device and show `1`. Not built: it needs the netlist
   to exist and to be current. Undo: `option_default_note`.
6. **A grey field takes no editing key**; a click, a paste or the first printable key empties
   it. An emptied field shows the default again at once. Other option: an ordinary field with
   the default selected. Undo: `ase::ui::gopt_begin`, `gopt_key`, `gopt_emptied`.
7. **Input is checked at `OK`, changed fields only, all or nothing.** A number may carry a
   SPICE scale suffix. Other option: check at each key. Undo: `ase::global_option_check`.
8. **A new replayable door, `ase::ui::set_sim_option`, and one log line per changed option.**
   The form before logged nothing. Other option: no log line (a replay would lose the input).
9. **The executable is asked as a run of the session's state starts it** (corrected by the
   repair pass, below: as first built the ask read the home folder's start-up file where a run
   reads the run folder's, added no `-n` for an entry that skips start-up files, and was made
   at every opening of the form). Now: the run folder's start-up file is read through a copy,
   `-n` is added where the run adds it, a second ask with `-n` gives the simulator's own
   default, the ask is made when the tab `Global` first comes in front, and an ask that got no
   answer is kept. With no `timeout` program the ask has no bound, as the capability probes.
10. **The probe works in a folder of its own under the temp folder**, never the simulation
    folder (`ase::cap_workdir` would create it, move `::netlist_dir` and could raise a box).
    Other option: the simulation folder, as the capability probes (the open rule of issue 0960).
11. **Opened from an analysis form's `Simulator Options…`, the form comes up on the list**,
    with that analysis's scope, as before. Other option: always `Global`.
12. **An input not yet written survives a change of ONE option made by another road**; `OK`
    writes only fields the user changed. (As first built it also survived a Load State under
    the form and was then written into the loaded state: turned by the repair pass, below.)
13. **The tool-tip names rows of the same option set for one analysis.** Other option: silence.
14. **No field gets the keyboard at opening** (as before); Return is `OK` only from a field.
15. **Two neighbour suites got one line each** that brings the list's tab in front
    (`test_ase_optsheet_1441` before row UI25b, `test_ase_wheel_over_dropdown_1934` before D2):
    both measure the list on screen.

## Decisions that are the user's

Open cards, nothing built past the narrower behaviour:

- **U1. `OK`/`Cancel` on this form, or each field written at once with one `Close`?** (card 1).
  The two tabs now follow two models: `Global` waits for `OK`, the list writes at once.
- **U2. A circuit-dependent default: the rule in the field, or the figure for this circuit?**
  (card 5).
- **U3. Which options are on the tab** (card 4): the twelve, or others.
- **U4. The list's row editor writes no session-log line** (F1 below, older): cure it now?
- **U5. The list's detail line calls the catalogue's figure "the default"** (F2 below, older)
  while `Global` shows the executable's own.

## Gaps I know of

- The "See" of the look card was read from the product off screen (openbox on a private
  display); nobody has looked on the user's Windows X server. Pixel deliverable: a `look` debt
  is the driver's to file.
- Not tried: the form with a run under way; a real mouse drag of the window (the short window
  was set with `wm geometry`); a second session on another state view (records are per key by
  construction, not measured); a read-only session.
- The grey look is built from the palette's table background and disabled foreground; a
  palette that makes the two close would make the default hard to read. The suite reads the
  look on one palette (the default one), and after one theme walk.
- A default the init file changes is shown as "the default" (it is what the run gets); the
  tool-tip does not name the init file.
- `doc/claude/TEST_LESSONS.md` was skimmed, not read whole.
- `/tmp/xschem_emergencysave_*` was counted once (19583), not at my start; no start of mine
  timed out and none was removed.
- The limits of the feature are in the issue file under `## Limits` (8 lines).

## Findings

### F1 MEDIUM (older, on this item's road): the list's row editor writes no session-log line

`ase::ui::listdlg_ok` and `ase::ui::listdlg_delete` for the `simopt` list commit a row and log
nothing; the only line is the menu pick's `ase::ui::sim_options_dialog <key>`. A replay of a
session log therefore loses an option set on the tab `All options`. Present at `764c0bf5d`
(measured in the Before run). Not cured: `ase::ui::set_sim_option` covers global rows only; the
editor also writes scoped rows and renames.

### F2 LOW (older): the list's detail line says "default" for the catalogue's figure

On `All options` the detail line under the list names the table's documented figure as the
default for every option; `Global` shows the executable's own answer. The catalogue's figures
(`ase::opt_default`) were not compared with the executables' answers; the tab's own table is,
on both executables (rows D-stock 4 and D-own 4).

## What the driver must decide

1. Card U1 (`OK`/`Cancel` against written-at-once) goes to the user's page of decisions.
2. F1: cure now (another item) or file as its own issue.
3. The older look card of issue 2214 (below, `## Join`) needs its step 3 changed.
4. The look card was written at the brief's path outside my three folders: keep or move.
5. Section 4 of the research note is ready to forward to the ngspice session; nothing was sent.

## Join

- `tests/run_regression.tcl`: one line in each list, before `"headless/test_no_untitled_litter"`.
- `src/startup_quiz_bank.tcl`: a new section `ASE-L simulator options` before `# --- This quiz`.
- `src/ase_window.tcl`: `ase::ui::apply_theme` has one added line (`gopt_restyle`) after
  `ase::ui::_theme_widget $w`; `ase::ui::optsheet_fill` has one added last line (`gopt_refresh`);
  `ase::ui::sim_options_dialog` is rewritten around the same widget paths.
- `src/ase.tcl`: three hook lines after `effective_lookup` in `::ase::register_backend ngspice`;
  the new core procs sit after `ase::opt_default`. No proc of another item is touched.
- A suite or a look card that reads the list on screen now needs `ase::ui::gopt_tab $key all`
  or a click on the tab `All options` first.
- **An older look card made untrue** (issue 2214, card
  `look-a-noise-run-with-klu-ticked-goes-on-with-one-caution-and-its-spectra-come-on-a-logarithmic-y`
  in `/home/analog/gbs15/R13/cards/try_cards14.final.json`), step 3.
  Old: "Simulation > `Options…`: the window `Simulation Options` comes up (a list of options;
  there is no box to tick). Right-click in the list, `Add…`: … `OK`; the list holds the row
  `klu`. `Close`."
  New: "Simulation > `Options…`: the window `Simulation Options` comes up on its tab `Global`.
  Click the tab `All options` (a list of options; there is no box to tick). Right-click in the
  list, `Add…`: … `OK`; the list holds the row `klu`. `OK`." Not typed as a whole card.
- Searched for a question the user kept about this form: the issue files that name it (1411,
  1441, 1442, 1443, 1456, 1467, 1600, 1657, 1920, 1933, 1934, 2214) carry none;
  `owed.sh show` has open rules on 0960 (the capability probe's simulation folder; my probe does
  not use it) and 1238, neither on this item.

## Housekeeping

- Autosave files (`*~.sch`, `*~.sym`) in the copy: 0 at start, 0 at the end.
- `/tmp/Xschem.log*`: newest `13 00:41:44` before my first start and at the end; no start of
  mine wrote there.
- `/home/analog/t14/n2`: my session logs removed at the end by their literal paths; empty.
- No `kill`, no sub-agent, no commit, no write in an ngspice tree; ngspice was run only as
  `/usr/bin/ngspice`, as the copy the brief names (`/home/analog/gbs15/R9/simbin/ngspice`) and
  through the link `~/.local/bin/ngspice` (the suite, read only).

## The repair pass

Repair builder's section (rulings `/home/analog/gbs15/R14/rulings14_N2.md`, R1 to R8, on the second
reader's report `/home/analog/gbs15/driver/verify14_N2.md`). Copy `/home/analog/g14n2`, nothing
committed. Started 03:09:38, ended 04:09:35 (MST, 13 December 2026, each from `date`). Waited for the
guard: 120 s (two lines of 60 s, the machine's load: one before a neighbour's display run, one before the item's run at 1366x768). Probes, logs, decks, real runs: `/home/analog/gbs15/R14/N2p1/`.
The code as I found it is kept there (`ase.tcl.found`, `ase_window.tcl.found`, `suite.found`) and
as a share folder (`share_found/`: every row's red was seen by running the suite of this pass
with `XSCHEM_SHAREDIR` pointed at it).

**Verdict: R1 to R6 and R8 built; R7 STOPPED and not built (its line's wording waits for the
user's own word: the open ruling `1441` of the owed ledger). Each new row was seen red by itself
on the code as found, except the control rows named below.**

### Older faults met on the item's road (said first; both cured by this pass)

* **A transient ran at the simulator's default where the user had set a global value** (older,
  wrong figure with a green end). A state with a global `reltol 1e-4` and a row `reltol 1e-6`
  for the operating point: after the operating point the deck wrote `option reltol=1e-3` (the
  option table's figure), and the transient that followed ran at 0.001 on both executables
  (`N2p1/m2f/`, `runs/*_m2f_scopedop`: the listing at the end reads 0.001; with the repair
  0.0001). No committed state of the tree holds such a pair (`decks/after/list.txt`, `twin=0` in
  all 104). Cured by R3b; rows S1, `R-stock 10`, `R-own 10`.
* **The list's row editor wrote into another row when the list changed under it** (older). With
  rows `gmin`, `vntol`, `itl1`, the editor opened on `vntol`, the first row deleted, then the
  editor's `OK`: the code as found gave `{vntol 2u} {vntol 5u}`: `itl1 300` was gone and
  `vntol` stood twice. With a state loaded under the editor it wrote `vntol 9e-6` over the loaded
  state's `reltol` row. Cured with R6 (the door proves the row by its name at its place) and
  R2 (a load closes the editor); rows VD1b, VA9.

## What is built

**R2 (F2 HIGH).** `ase::ui::gopt_state_loaded` (new): called at the three doors that bring a whole
state into a session, `ase::ui::load_state_commit` (the worker of every road of Session >
`Load State`), `ase::ui::load_state` and `ase::ui::revert_state` (the two scripting doors). It
drops what was typed in the `Global` fields and not given with `OK`, closes a row editor of the
list that was up, fills the list and every field from the state now in the session, asks the
executable again as a run of the loaded state starts it (row VA10; kept answers: no start where
nothing moved), and puts one sentence under the fields when something was dropped:
`A state was loaded into this session: what was typed here and not given with OK was dropped (reltol, gmin). The fields show the state that was loaded.`
`OK` after it writes only what is typed after the load. Card 12 stands for a change of ONE
option (row VA7, and the first builder's U34, U35).

**R1 (F1 HIGH).** Measured first, on both executables (`N2p1/m1run.sh`, `runs/*deck_*`): the
form's input wins over the sheet's own `.options` line (ASE-L writes its line after the
netlist's text; of two lines the later wins); the sheet's line wins over a start-up file; a
line inside a `.subckt` sets nothing; `.option`/`.options` in any case, `name = value`, a
continuation line and a scale suffix are all read.
a. The ask is made as a run of the session's state is made. `ase::opt_defaults_asked {sim {state {}}}`
   hands `ase::opt_defaults_at` what `ase::opt_startup_for_run` (new; the adapter's hook
   `option_startup`, new) says a run reads: the run folder's `.spiceinit` when it is not
   ASE-L's own, the text ASE-L would write there for a START-UP FILE option
   (`predeck_text`, taken out of `predeck_write` so that both say the same text), else the
   user's own file, which the program finds by itself; `-n` for an entry that skips start-up
   files. The run folder's text is written into the ask's OWN temp folder. The simulation folder
   is not entered or written and `::netlist_dir` is not moved (rows `R-* 9`, `R-* 9b`). The run
   folder is found as the reader of the options sheet finds it, with no call that moves where
   netlists go: the state's own, else `::netlist_dir`, else the default place; a bench that
   names none while `local_netlist_dir` is set is not looked at (a Limit, and card P5).
b. The simulator's own default is asked apart (`-n`, an empty folder), once per executable, and
   only where a run reads a start-up file at all. `ase::opt_default_for` answers three more
   things: `own`, `from`, and the sources `startup` (the run's figure is not the program's own)
   and `run` (the own default could not be asked apart). The tip then reads
   `A run uses reltol 1e-5: the start-up file <file> sets it, and a run of this session reads that file.` /
   `ngspice's own default is 0.001 (asked from <exe>).`
c. The sheet's own text: `ase::ui::gopt_sheet` (new) reads the netlist of the bench that is on
   disk through `ase::ui::optsheet_netlist_read`, `ase::opt_netlist_sets` (new; the adapter's
   hook `netlist_options`, new) finds the lines; `ase::ui::gopt_default` shows that figure as
   suggestion text and the tip quotes the line, names the netlist file and says that a value
   input here is written after that line and that the run then uses it (measured, above). With
   no netlist on disk the tip of a field with nothing input ends with
   `The schematic's own text was not read (no netlist of this bench is on disk): an .options line there is used instead of this figure.`
   The form reads the netlist again when it gets the keyboard, so a netlist written since shows.
d. Nothing input still writes nothing: rows K1 to K4 stand; the decks of the 104 committed
   states are the same bytes on Before (`/home/analog/g14wb`) and on this copy
   (`N2p1/dk.tcl`, `decks/before`, `decks/after`: 0 of 104 differ; rendered again after the
   last edit of the pass, `decks/after2`, 04:08: 0 of 104 differ, and the lists are the same).
e. Papers: the issue file's sections `What it is now`, `How a default is known`, `Limits`
   (what the field still cannot see is its first list), section 1 and section 4 of the research
   note, the first receipt's cards 9 and 12; the quiz question (a grey value is "what a run
   uses", no longer "the simulator's default").

**R3 (F3 MEDIUM, older).** a. `ase::ui::optsheet_fill` gives each stored row the id of its own
place and `ase::ui::optsheet_row` (one optional argument more) shows that row's own value and
its own place in the deck. The form opens for a global row plus a row for one analysis, and for
two global rows; `Show all` still lists one row per NAME, as before. b. `ase::opt_scope_plan`
puts the option back to the global row's value where the state holds one and that value spells
a line; else the option table's figure, as before.

**R4 (F4 MEDIUM).** `ase::ui::set_sim_option` with three words refuses, with one sentence in the
Command window, nothing written, nothing logged, no box, nothing raised: a session that is not
open; an option name ngspice's table does not hold; for an option of the tab a value its field
does not take. An option outside the tab keeps taking any value (as ruled: "for the twelve").

**R5 (F5 MEDIUM).** `ase::ui::gopt_ask` (new) is the one place the form asks, called by
`ase::ui::gopt_tab` when `Global` first comes in front; `ase::ui::gopt_build` asks nothing. An
ask that got no answer is kept under the program, its words and the start-up text, with the
file's stamp (`ase::opt_defaults_at`), so it is not made again in the session until one of
them moves; the tip says `(<exe> could not be asked)`.

**R6 (F9, older).** The list's row editor and its Delete write through the door, which got the
words it needs for every row the list can make:
`... <name> <value> add ?analysis <type>?`, `... <name> <value> row <n> <was>`,
`... <name> {} delete <n>`. A three-word line keeps its meaning. The list's lines take what the
list's editor always took (any name but an empty one, any value, an empty value stored as a
flag row). `<was>` and the name of a deleted row are the proof that the row at that place is
the one that was opened or shown: else one sentence, nothing written. Replay: rows L1, L1b, L2,
L3 (two processes).

**R7 (F10, older): STOPPED, nothing built.** The search of COMMON points 76 and 86
(`bash tests/headless/owed.sh show`, read only) finds the open ruling `1441`: "every new
user-facing sentence on the options sheet ... the detail line's five verdict phrases (... CHANGED
from the default N / SET to this simulator's own default ...)". The two phrases R7 rewords are
in the user's own queue, so they stay as they are (`ase::ui::optsheet_detail` and row UI18 of
`test_ase_optsheet_1441` are as I found them; row VE1 of the item's suite pins the line as it
was). I had built it before the search and took it out again; the built variant, five lines,
is kept for the driver in `/home/analog/gbs15/R14/N2p1/R7_optsheet_detail_built.tcl.txt`
(`CHANGED from the documented default 1e-3`, or `CHANGED from this simulator's own default
0.001 (asked from <exe>)` for an option of the tab, with no new ask; `SET to the documented
default`). It is Open 5 of the issue file.

**R8.** F6: `… (no ngspice executable was found to ask).`; and where the executable answered
but its listing lacks the option, `… (the listing of <exe> does not give this option).` (row
S15; it said `could not be asked` there). F7, measured on both executables
(`N2p1/f7run.sh`, `runs/f7/out.txt`, 32 figures on each): `method` takes `trapezoidal` in any
case; refused now: `reltol` not above 0 (0 runs to a green end with `v(out)` at 4.6e-08 where
0.62 is right; negative fails), `trtol` not above 0 (fails), `abstol` and `vntol` below 0
(the operating point fails), `maxord` outside 1 to 6 (runs as 1 or 6 with a warning), a figure
that reads as infinite (`1e400`). NOT refused, because a run takes and uses them and ends as the
default does: `abstol`, `vntol`, `chgtol`, `gmin` of 0, a negative `gmin` or `chgtol`, `itl1`
and `itl4` of 0, `gminsteps` and `srcsteps` of 0. F8: section 4 and section 1 of the note.
F11: two Limits. F12: this section's table and the list of procs below.

### The rows, and how each was seen red

Suite `tests/headless/test_ase_global_options_2283.tcl` (registered as before). New: the helper
`rcheck` (a raise is that row's red, not its section's), section R (real runs), section S, section V.
"Found" = the suite of this pass run on the code as found (`share_found`), logs
`N2p1/logs/*found*.rows`.

| rows | what | on the code as found |
|---|---|---|
| `R-stock 1`, `R-own 1` | the sheet's text sets three options: field = real run | red: `{reltol field 0.001 run 1e-5} {method field trap run gear} {itl4 field 10 run 40}` |
| `R-* 2` | a start-up file in the run folder | red: four options, field the default, run the file's |
| `R-* 3` | the home's file AND a file in the run folder | red: field `1e-5`, `gear`, `1e-10`, `300`; run the defaults |
| `R-* 4` | the entry skips start-up files | red: the same four |
| `R-* 5` | the home's file alone: the figures and the tip's words | red: tip `This is the default of reltol: 1e-5 (asked from …)` |
| `R-* 6` | ASE-L's own start-up file for the bench (it copies the home's) | green (control: the figures were right there) |
| `R-* 7` | the sheet's text over the home's file; a `.subckt`'s line; a continuation | red |
| `R-* 8` | an input AND the sheet's text: the run uses the input; the tip's three lines | red |
| `R-* 9` | the ask leaves the run folder and `::netlist_dir` alone | green (control: held as built) |
| `R-* 9b` | a bench with no run directory: the start-up file of the folder where netlists go is read, the folder not moved; not looked at with `local_netlist_dir` | red: `{0 trap 0 1 trap}` (the field shows the default, the run the file's) |
| `R-* 10` | global row + row for `op`: the transient runs at the global figure | red: `0.001` |
| S1 | the deck's line after the block | red: `option reltol=1e-3` |
| S2 | no global row: the option table's figure | green (control: as before) |
| S3, S4, S5 | the door's three refusals | red: `{}` and no sentence; `nosuchoption 5` written; `banana` written |
| S6 | what the door still takes | red on found only through what S4 and S5 left in the list there |
| S7 to S10 | the door's words for the list | red: `wrong # args` |
| S11, S12 | `trapezoidal`; the figures that are no setting | red |
| S13 | nothing a run takes is refused | green (control) |
| S14 | the tip with no executable | red: `(no ngspice could not be asked)` |
| S15 | the tip where the listing lacks one option | red: `(/x/sim could not be asked)` |
| D8 (turned), D8b, D9b | an ask with no answer is kept; asked again when the file moves | red: 1 start where 0 is right |
| VA1 to VA6, VA9 | a state loaded under the form | red: `5e-3` kept and written; VA9 `vntol 9e-6` over the loaded row |
| VA7 | one option by another road keeps the other input | green (control: card 12) |
| VA10 | a load asks again, for the loaded state | red: `{0 {}}` (no ask) |
| VB1, VB3, VB5 | two rows of one option: the form opens, one row each | red: `Item 1 already exists` |
| VB2 | the tip of card 13 with the form up | red (the form is not up) |
| VB4 | Delete of the analysis's row | green on found (the half-built form still deletes) |
| VC1, VC2 | no ask at the list's door; no second ask of a silent simulator | red: 1 start at the door, 2 after the second opening |
| VD1, VD3 | the list stores rows as it always did | green (control: the door changes no stored row) |
| VD1b | a row deleted under the editor | red: `{vntol 2u} {vntol 5u}` |
| VD2, VD4, L1b | the log's lines | red: none |
| L3 | the replay in a fresh xschem | red: the list's rows are missing |
| VE1 | the detail line reads as it did (R7 is not built) | green (control) |
| VF1, VF2 | the sheet's figure on screen, and after a new netlist | red: `0.001` |

Turned rows of the first builder, each with its reason in the suite: D8 (an ask with no answer
IS kept now), C8 (three words in the sentence), C21 (two more core procs in its list), U16 and
U37 (the tip of a default ends with the line about the netlist), U18b (reads the line before
that one), the stand-in of `ase::opt_defaults_asked` (it takes the state too), L1 (the road now
also walks the list).

### What I ran, with the verdict lines

Every run through the guard, one after the other. **The last runs, after the last edit of the
pass** (`N2p1/fin3.sh`, `N2p1/logs/fin3.verdicts`; the arms in the order `--nogui`, display,
`--logdir`, then the display arm at `AUDIT_SCREEN=1366x768x24`):

```
== the item's suite after its last edit (the skip line of the arm with no display names the V rows too): three arms, and the display arm at 1366x768
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (82 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (151 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (160 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (151 checks)
== as the regression starts it
nogui rc=0 OVERALL: ok (82 checks)
logdir rc=0 OVERALL: ok (160 checks)
== the banner fence
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
== papers
ISSUE-STAMP: ok (0 problems)
dcases: 504 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=539 dups=
stray entries outside the lists: 0
```

The `skip:` lines of the item's suite in those runs (`N2p1/logs/fin3_*.txt`): `--nogui` one,
`skip: U1..U41 L1..L3 VA0..VA10 VB1..VB5 VC1 VC2 VD1..VD4 VE1 VF1..VF3 -- the form needs a display (this arm has none)`;
the display arm two, `skip: U23 U27 U33 L1 L2 L3 -- the session log is off on this arm (run with --logdir)`
and `skip: VD2 VD4 -- the session log is off on this arm (run with --logdir)`; `--logdir` none.
Both executables were there, so no row of section R was skipped.

**The round before it**, after the last edit of the CODE, with the rows S15, `R-* 9b` and VA10
(`N2p1/fin2.sh`, `N2p1/logs/fin2.verdicts`; the two runs on the code as found are the red-before
evidence and are meant to fail; between this round and the last only one `skip:` line of the
suite was reworded):

```
== the item's suite with the rows S15, R-* 9b, VA10: three arms, and the display arm at 1366x768
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (82 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (151 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (160 checks)
ok_to_run: waited 60 s (GO, HOLD or load)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (151 checks)
== as the regression starts it
nogui rc=0 OVERALL: ok (82 checks)
logdir rc=0 OVERALL: ok (160 checks)
== the code as found, the suite of this pass
FAIL     | test_ase_global_options_2283 run 1/1  RESULT: 35 FAILED (47 passed)
         | FAIL: C8 a word takes the words the option takes, in any case, and refuses another -> {{} {} {ase: method takes one of the words trap, gear, not 'euler'}} (exp {{} {} {ase: method takes one of the words trap, gear, trap
FAIL     | test_ase_global_options_2283 run 1/1  RESULT: 59 FAILED (101 passed)
         | FAIL: C8 a word takes the words the option takes, in any case, and refuses another -> {{} {} {ase: method takes one of the words trap, gear, not 'euler'}} (exp {{} {} {ase: method takes one of the words trap, gear, trap
== fences that read the suite's text
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
== papers
ISSUE-STAMP: ok (0 problems)
dcases: 504 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=539 dups=
stray entries outside the lists: 0
```

**The neighbours and the fences after the last edit of the code** (`N2p1/fin.sh`,
`N2p1/logs/fin.verdicts`; per suite the arms in the order `--nogui`, display, `--logdir` where three
lines stand, `--nogui`, display where two; the suite of the item had 79, 147 and 156 rows then):

```
== the item's suite, three arms, and the display arm at 1366x768
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (79 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (147 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (156 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (147 checks)
== as the regression starts it
nogui rc=0 OVERALL: ok (79 checks)
logdir rc=0 OVERALL: ok (156 checks)
litter in the start folder: 0; tree lines: 10
== the code as found, the suite of this pass
FAIL     | test_ase_global_options_2283 run 1/1  RESULT: 32 FAILED (47 passed)
         | FAIL: C8 a word takes the words the option takes, in any case, and refuses another -> {{} {} {ase: method takes one of the words trap, gear, not 'euler'}} (exp {{} {} {ase: method takes one of the words trap, gear, trap
FAIL     | test_ase_global_options_2283 run 1/1  RESULT: 55 FAILED (101 passed)
         | FAIL: C8 a word takes the words the option takes, in any case, and refuses another -> {{} {} {ase: method takes one of the words trap, gear, not 'euler'}} (exp {{} {} {ase: method takes one of the words trap, gear, trap
== neighbours after the last edits
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (72 checks)
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (105 checks)
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (105 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (38 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (408 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (408 checks)
PASS     | test_ase_run_seed            run 1/1  RESULT: ALL PASS (14 checks)
PASS     | test_ase_run_seed            run 1/1  RESULT: ALL PASS (14 checks)
PASS     | test_ase_predeck_1439        run 1/1  RESULT: ALL PASS (78 checks)
PASS     | test_ase_predeck_1439        run 1/1  RESULT: ALL PASS (78 checks)
PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (72 checks)
PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (392 checks)
PASS     | test_ase_load_reads_unchanged_2128 run 1/1  RESULT: ALL PASS (6 checks)
PASS     | test_ase_load_reads_unchanged_2128 run 1/1  RESULT: ALL PASS (12 checks)
PASS     | test_ase_effective_1442      run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_ase_effective_1442      run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (0 checks)
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (9 checks)
PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (85 checks)
PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (98 checks)
PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (736 checks)
PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (821 checks)
PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_no_untitled_litter      run 1/1  RESULT: ALL PASS (28 checks)
PASS     | test_no_untitled_litter      run 1/1  RESULT: ALL PASS (29 checks)
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
== papers
ISSUE-STAMP: ok (0 problems)
dcases: 504 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=539 dups=
stray entries outside the lists: 0
quiz bank complete: 1
```

**Before the last edits of the code**, the whole list of neighbours and fences
(`N2p1/logs/nb_nogui.verdicts`, `nb_disp.verdicts`). `test_startup_quiz` failed its row A9 there on my
reworded answer (too long): shortened, and green in the round above. `test_ase_optier_0963` on the
display arm: finding F-P4.

`--nogui`: test_ase_optsheet_1441 72, test_ase_dialogs 38, test_ase_effective_1442 102, test_ase_run_seed 14, test_ase_wheel_over_dropdown_1934 0, test_ase_options_1437 75, test_ase_window 72, test_ase_optexport 70, test_ase_optier_0963 111, test_ase_simcaps_0948 211, test_ase_core 698, test_ase_pane_dividers_1737 9, test_ase_simchoice_1395 31, test_ase_predeck_1439 78, test_ase_saved_results_1705 85, test_ase_load_reads_unchanged_2128 6, test_ase_meas_1443 117, test_ase_outputs_tabs 45, test_ase_bar_session_sim_1762 6, test_ase_campaign_form_follows_1940 0, test_ase_campaign_says_why_1947 7, test_ase_choose_applies_all_2185 2, test_ase_cosim_sentence_and_tran_wrap_1949 8, test_ase_status_bar_says_it_1948 8, test_reload_row_with_no_curve_2021 19, test_startup_quiz FAIL (1 failed), test_issue_stamp 102, test_no_untitled_litter 28, test_registered_banner_1626 10, test_home_isolation 123.

Display: test_ase_optsheet_1441 105, test_ase_dialogs 408, test_ase_effective_1442 102, test_ase_run_seed 14, test_ase_wheel_over_dropdown_1934 9, test_ase_options_1437 75, test_ase_window 392, test_ase_optexport 70, test_ase_optier_0963 TIMEOUT (after 200s), test_ase_simcaps_0948 211, test_ase_core 698, test_ase_pane_dividers_1737 75, test_ase_simchoice_1395 31, test_ase_predeck_1439 78, test_ase_saved_results_1705 98, test_ase_load_reads_unchanged_2128 12, test_ase_meas_1443 117, test_ase_outputs_tabs 79, test_ase_bar_session_sim_1762 13, test_ase_campaign_form_follows_1940 44, test_ase_campaign_says_why_1947 17, test_ase_choose_applies_all_2185 26, test_ase_cosim_sentence_and_tran_wrap_1949 28, test_ase_join_run_bars_forms_2188 29, test_ase_status_bar_says_it_1948 48, test_reload_row_with_no_curve_2021 63, test_startup_quiz 821, test_issue_stamp 102, test_no_untitled_litter 29, test_registered_banner_1626 10, test_home_isolation 123.

**The look card, as typed, in the user's form at 1366x768** (`N2p1/reh/start.sh`: the workarea's
start line through `gated_xschem.sh` on a private Xvfb under openbox, HOME a copy of the first
builder's copy of the user's settings; logs `N2p1/reh/logs/a1.txt`, `a3.txt`, `a2.txt`, pictures
`N2p1/reh/shots/`):
- `a1`: the card's steps 1 to 14 with a copy of the user's netlist of the bench in the
  simulations folder (54 lines). Every **See** of the card is in that log as written: the twelve
  fields, the three tips (two lines for `reltol`), the refusal of `abc`, the log's line, the
  list, the short form, and step 13b: `gmin` grey again, `method gear`, the sentence naming
  `(gmin)`, `OK` writing nothing. The picture `a1_r1_E.png` was looked at: the sentence stands in
  two lines over `OK` and `Cancel`, all in view; the form ends at y 763 of 768. Step 14 ended
  xschem with no box (exit 0).
- `a3`: the reader's road (its `r3`): `gmin` typed, `method` emptied, Session > `Load State` >
  `ngspice_state1` > `OK`; the Waveforms window then lay over the form; the fields showed the
  loaded state, the sentence named `(gmin, method)`, `OK` wrote nothing, the title has no ` *`.
- `a2`: the bench `sky130_tests/tb_bandgap`, whose own text holds `.options method=gear`: with no
  netlist on disk the tip of a default ends with the line about the schematic's own text; after
  the main window's Netlist `method` shows a grey `gear` and its tip reads
  `A run uses method gear: the schematic's own text sets it, in the netlist <file>:` /
  `    .options method=gear` / `Nothing is input here. A value input here is written into the simulation deck after that line, and the run then uses it.` /
  `The default of method is trap (asked from /home/analog/.local/bin/ngspice).`
  (1330 pixels wide, inside the 1366).
The card was corrected to that run: its rehearsal note, the bracket of step 5, step 14, and two
bullets of "What this look does not show".


## Choices I made (COMMON point 115), one card each

P1. **Where the sentence of a load stands.** Asked: "says one sentence under the fields". Built:
    under the fields only. Other option: the Command window too (after a load the Waveforms
    window can lie over the form). Undo: one `::ase::echo` line in `ase::ui::gopt_state_loaded`.
P2. **Which doors count as "a state comes into the session".** Built: `ase::ui::load_state_commit`,
    `ase::ui::load_state`, `ase::ui::revert_state`. Not built: a script that calls the core's
    `ase::session_load` or `ase::session_revert` with no `ase::ui::` door; the form then follows
    as for any other change (typed input kept).
P3. **A load also closes the list's row editor and fills the list anew.** Not spelled out; the
    list's rows are addressed by their place, and the editor wrote into the loaded state (VA9).
    Other option: leave the editor up. Undo: three lines of `ase::ui::gopt_state_loaded`.
P4. **A load asks the executable again** for the loaded state (another run folder can hold
    another start-up file). No start where the kept answer fits.
P5. **Where the run folder is not looked at for a start-up file**: a bench with no run directory
    while `local_netlist_dir` is set (the folder cannot be known without moving where netlists
    go), and a `spice.rc` there. The ask then reads the user's own file. A Limit.
P6. **The second ask (`-n`) only where a run reads a start-up file.** Other option: always two
    asks. Where the second gets no answer the tip says the own default is not known apart.
P7. **The sheet's figure is shown as written in the netlist, in lower case** (`0.1u`, `gear`).
    Other option: as a plain number.
P8. **The form reads the netlist again when it gets the keyboard.** Other option: only when it
    opens.
P9. **`Show all` on the list still shows one row per name** (the last stored). Only the plain
    list shows one row per stored row. Other option: both.
P10. **After an analysis's block the global value is written only where it spells a line**; a
    global flag row that is off keeps the option table's line.
P11. **The door refuses an unknown name only on the three-word line.** Asked: "an option name the
    catalogue does not hold" is refused, AND the list writes through the door. The list's editor
    always took any name (ASE-L writes such a row into the deck as typed). Built: the three-word
    line refuses; the list's lines (`add`, `row`, `delete`) take what the list's editor takes.
    Other option: the list refuses unknown names too (it would stop what worked before).
    A global row of an unknown name can still be taken out with three words and an empty value.
P12. **The door reads an option's name in any case** for the table and the check (`RELTOL` is
    checked as `reltol`); the row keeps the name as typed, as before.
P13. **The words of the list's lines**: `add ?key value ...?`, `row <n> <was>`, `delete <n>`,
    places counted from 0 in the state's list. Other option: one line per whole list.
P14. **The row editor remembers the name its row had when it opened** (`ase::ui::listdlg_editor`,
    one line) and Delete takes the name from the list as shown, so that the door's proof is
    real. A row whose name and place are both unchanged is written (a Limit).
P16. **`gmin` and `chgtol` are not bounded** (R8 says "a tolerance or gmin that is not above
    zero" AND "refuse nothing a run takes and uses": measured, a run takes zero for `abstol`,
    `vntol`, `chgtol`, `gmin` and a negative `gmin` and `chgtol`). Built: the narrower reading;
    only what fails or runs another figure is refused. Other option: refuse them. Undo or add:
    the keys `above`, `min`, `max` in the adapter's table.
P17. **The suite starts real runs**: section R starts each executable about twenty times on a
    four-element circuit (one after the other; 2 threads where the case's start-up file can say
    so). Other option: rows that read the deck only.
P18. **The quiz question's answer was reworded** (a grey value is what a run uses anyway).
P19. **A raise on the list's road of section L is caught** so that the rows after it run.
P20. **One more sentence of the tip**, not asked: an executable that ANSWERED, with a listing
    that lacks the one option, was said to be one that "could not be asked". Built:
    `… (the listing of <exe> does not give this option).` (row S15). Undo: one arm of
    `ase::ui::gopt_tip_text` and the key `answered` of `ase::ui::gopt_default`.

## Gaps I know of

* The three last edits of the code have one row each (S15, `R-* 9b`, VA10); the guard of
  `ase::ui::gopt_sheet` for a bench with no run directory under `local_netlist_dir` has none
  (read in the code: it returns before a file is looked for).
* Not driven: a run under way while the tab asks; a second session's form under a load of the
  first (records are per session key; the reader measured two forms before this pass); the
  look card at 1920x1080 in this pass (as typed at 1366x768 only; the suite runs at 1920x1080
  and at 1366x768); a real mouse (the rehearsals send Tk's own key and button events on a
  private Xvfb under openbox).
* `test_ase_global_options_2283` now takes real simulator runs: on a machine with neither
  executable its section R prints `skip:` lines and compares nothing.
* The tip of a field can be long (a netlist path and a quoted line); it wraps at the screen's
  width (`ase::ui::tip_wrapped`). Its place was read at 1366x768 for the look card's tips only.
* The bounds of F7 were measured on one small circuit (an RC with a diode).
* `doc/claude/TEST_LESSONS.md` was not read whole (its sections were looked up by word).
* What a system-wide start-up file of an ngspice installation does to the two asks: not measured.
* Limits of the feature: the issue file's `## Limits`.

## Findings

### F-P1 (older, cured here): the two faults said first, above.

### F-P2 LOW (older, not cured): the list's Delete with `Show all` ticked
`ase::ui::listdlg_delete` sorts the selection as whole numbers; with `Show all` ticked a row
that is not set has the id `opt:<name>`. Read in the code, not driven; as before this item.

### F-P5 LOW (the item's, not changed): the form's line of explanation still says "a default"
`ase::ui::gopt_hint`: `A value in grey italics is a default (its tool-tip says where the figure comes from): …
empty the field to go back to the default.` Where a start-up file or the sheet's own text sets
the option, the grey figure is that one and not a default; the tip says which. Not reworded:
no ruling names the line, it follows the user's own word ("the default value"), and at
1366x768 the form ends 5 pixels above the screen's foot, so a longer line is a risk of its
own. The other way: `… is not input here (its tool-tip says where the figure comes from) …`.

### F-P4 (older, known, not this item's): `test_ase_optier_0963` stands on a display
Run on the display arm among the neighbours it ended as `TIMEOUT … (after 200s)`. It is
registered without a display only, and `doc/claude/TEST_LESSONS.md` says why it stands there
("stalls when it is run on a display", issue 1929: an `xschem load` over a changed sheet asks
and waits). On `--nogui` it passes (111). Nothing changed.

### F-P3 LOW: where the analysis with a row of its own is the LAST of the deck
The line that puts the option back changes nothing that runs, and the listing at the end still
reads the analysis's figure (`runs/*_deck_scoped`: 1e-06 after `option reltol=1e-4`): ngspice
takes an option when an analysis starts. A Limit; nothing built.

## What the driver must decide

1. R7 is not built: the wording of the list's detail line is in the user's queue (open ruling
   `1441`). Either it goes to the user with that ruling, or the driver rules that the two
   phrases may change now; the built variant is ready (path above).
2. P11: the list keeps taking an option name outside ngspice's table (the three-word line
   refuses it). Or refuse there too.
3. P16: `gmin` and `chgtol` of zero or below stay taken (a run takes them). Or refuse.
4. P1: the sentence of a dropped input under the fields only, or in the Command window too.
5. F-P5: the form's line of explanation says "a default" also where the grey figure is a
   start-up file's or the sheet's. Leave, or reword.

Not for a decision, for the driver's eye:
- Section 4 of the research note changed (what today's ask reads; `trapezoidal`; the ranges).
  The first receipt says nothing of it was sent; if it was, these paragraphs are the corrections.
- The look card gained step 13b (a state loaded under the form) and a possible third line in
   step 5's tip; the sheet's own text and a start-up file are NOT on the card (the bench of the
   card sets none of the twelve): they are under "What this look does not show", with the rows.

## Join

Procs CHANGED by the item and the pass together, by full name (`src/ase_window.tcl`):
`ase::ui::apply_theme` (one line), `ase::ui::sim_options_dialog`, `ase::ui::optsheet_fill`,
`ase::ui::optsheet_row` (an optional sixth argument `at`), `ase::ui::listdlg_editor` (one line), `ase::ui::listdlg_ok`, `ase::ui::listdlg_editor_cancel`
(one line), `ase::ui::listdlg_delete`, `ase::ui::load_state_commit` (one line),
`ase::ui::load_state` (one line), `ase::ui::revert_state` (one line); the `simopt` entry of the
variable `ase::ui::listdlg` gained `door ase::ui::set_sim_option`.
Procs ADDED (`src/ase_window.tcl`): `ase::ui::gopt_tab_label`, `ase::ui::gopt_entry`,
`ase::ui::gopt_names`, `ase::ui::gopt_default`, `ase::ui::gopt_sheet`, `ase::ui::gopt_ask`,
`ase::ui::gopt_hint`, `ase::ui::gopt_build`, `ase::ui::gopt_unsay`, `ase::ui::gopt_gone`,
`ase::ui::gopt_style`, `ase::ui::gopt_restyle`, `ase::ui::gopt_suggest`, `ase::ui::gopt_put`,
`ase::ui::gopt_value`, `ase::ui::gopt_begin`, `ase::ui::gopt_key`, `ase::ui::gopt_emptied`,
`ase::ui::gopt_refresh`, `ase::ui::gopt_tab`, `ase::ui::gopt_tip_text`,
`ase::ui::gopt_tip_motion`, `ase::ui::gopt_ok`, `ase::ui::gopt_cancel`,
`ase::ui::gopt_state_loaded`, `ase::ui::set_sim_option`.
Procs CHANGED (`src/ase.tcl`): `ase::opt_scope_plan`; in the adapter
`ase::backend::ngspice::predeck_write` (its text now comes from `predeck_text`); the hook list
of `::ase::register_backend ngspice` (five lines after `effective_lookup`: `global_options`,
`option_defaults`, `option_default_note`, `option_startup`, `netlist_options`).
Procs ADDED (`src/ase.tcl`), core: `ase::global_options`, `ase::opt_defaults_secs`,
`ase::opt_defaults_asked`, `ase::opt_startup_for_run`, `ase::opt_defaults_at`,
`ase::opt_defaults_workdir`, `ase::opt_defaults_forget`, `ase::opt_default_for`,
`ase::opt_netlist_sets`, `ase::global_option_check`, `ase::state_option_global`,
`ase::state_option_set`, `ase::global_option_changes`; adapter:
`ase::backend::ngspice::global_options` (and the table of that name),
`ase::backend::ngspice::option_defaults`, `ase::backend::ngspice::option_default_word`,
`ase::backend::ngspice::option_default_note`, `ase::backend::ngspice::option_startup`,
`ase::backend::ngspice::netlist_options`, `ase::backend::ngspice::predeck_text`.

For the join:
- `ase::ui::load_state_commit`, `ase::ui::load_state`, `ase::ui::revert_state`: each has ONE
  added line, `catch {ase::ui::gopt_state_loaded $key}`, last before the return (in
  `load_state_commit` after `ase::ui::outputs_tab $key measures`). Item D's work at a load of a
  state meets it there: whatever D adds, this line stays after the state is in the session.
  The grep after the merge: `/usr/bin/grep -c 'gopt_state_loaded \$key' src/ase_window.tcl`
  answers 3 (the proc's own line reads `gopt_state_loaded {key}`).
- `ase::ui::listdlg_ok` and `ase::ui::listdlg_delete` serve two lists (Setup > Model Files and
  the options): the new arm is taken only by a list whose entry carries `door`; the lines of
  the other arm are untouched.
- `ase::ui::optsheet_fill` keeps `gopt_refresh` as its last line; a merged
  `ase::ui::sim_options_dialog` keeps what the first receipt's `## Join` says.
- `ase::backend::ngspice::predeck_write`: the lines that composed the file's text moved, word
  for word, into `predeck_text` right under it; `tests/headless/test_ase_predeck_1439` passes.
- No suite of another feature was changed by the pass (the two one-line changes of the first
  builder in `test_ase_optsheet_1441` and `test_ase_wheel_over_dropdown_1934` stand).
- `src/startup_quiz_bank.tcl`: the one question of the item, reworded; its proof gained two
  pieces (`{source startup}` in `ase::opt_default_for`, `{dict set d runs $v}` in
  `ase::ui::gopt_default`), both lines of this item alone.
- The first receipt's `## Join` names issue 2214's look card (its step 3 ends with `OK`, as
  written there); nothing of it moved in this pass.
- Searched before building (COMMON points 76 and 86): `/usr/bin/grep -rln` over
  `doc/claude/issues` for `spiceinit`, `set_sim_option`, `Simulator Options`, `restore`
  with `analysis`, and `tests/headless/owed.sh show` (read only): the issue files that carry `THE RULING IS STILL THE USER'S` or `leave … for me` (twenty,
  none on the options form, the deck's option lines or a start-up file); the owed queue holds
  open rulings on `1437`, `1439`, `1441`, `1442`, `1443`, `1933`, `2214`, `0960`. `1441` covers
  the wording of the list's detail line (R7: not built). `1439` (the start-up file's sentences
  and banner lines) and `1442` (the words of a scope's verdict) are about SENTENCES this pass
  did not touch: `predeck_text` moved the banner's lines word for word, and R3b changes the
  VALUE the deck puts back, not a sentence. `0960` is the capability probe's simulation folder:
  the asks of this item use a folder of their own.

### Housekeeping of the pass

- Nothing committed; no `git stash`, `git reset` or `git checkout -- .`. `git status --short` of
  the copy holds the same ten paths as at the pass's start (six changed, four new). The Before
  copy `/home/analog/g14wb` was only read: its `git status --short` is 0 lines.
- No `kill`, `pkill` or `killall`, no sub-agent. One process tree of mine at a time; every start
  through the guard, at `nice -n 15 ionice -c 3`, with `TMPDIR=/home/analog/t14/n2p1`; xschem only
  through `run_suites.sh` and `gated_xschem.sh` under `env -u DISPLAY AUDIT_DISPLAY=private`.
  ngspice only as `/usr/bin/ngspice` and through the link `~/.local/bin/ngspice`.
- Autosave files (`*~.sch`, `*~.sym`) in the copy: 0 at the start, 0 at the end. Untitled
  files in the copy's root: 0.
- `/tmp/Xschem.log*`: newest `13 00:41:44` before my first start and `13 00:41:44` at the end.
- `/tmp/xschem_emergencysave_*`: 19583 at my start, 19588 at the end; I removed none. Whose the
  new ones are I did not establish: other crews run on this machine. The five carry the times
  03:27:05, 03:38:23, 03:41:34, 03:42:08, 03:51:31 and the cell names `tb`, `tb`, `mpa_a`,
  `bandgap`, `bandgap`. Two of the times (03:41:34, 03:42:08) fall at the ends of two of my
  neighbour runs on the display arm (`test_ase_window`, `test_ase_optexport`), and 03:51:31
  inside a run of the item's suite; the same suites, run again in the later rounds, left none,
  and none came with the rehearsals. My suite's own cells are `gopt_ui` and `c1`.
- `/home/analog/t14/n2p1`: empty at the end (the three session logs of the rehearsals,
  `Xschem.log`, `Xschem.log.1`, `Xschem.log.2`, removed by their literal paths).
- Read only, never written: `~/.xschem`, `~/.spiceinit` (the rehearsal's home is a copy in my
  folder; one rehearsal got a copy of `~/.xschem/simulations/tb_bandgap.spice` there).
- One slip: a five-line scratch file of mine went into the session's scratch folder under
  `/tmp/claude-1000/` (outside the folders I may write); removed at once by its literal path.
- Removals with a variable: one measuring script of mine (`N2p1/m1run.sh`, written 03:17, the
  first measurement) clears its own run folders `N2p1/runs/<exe>_<deck>` with `rm -rf "$r"`
  before it writes them. An inline loop of the same shape was refused by a safety check. Not
  worked round: the scripts after it remove nothing through a variable (`mkdir -p` and
  overwriting), and `m1run.sh` is not to be used again as it stands. The three rehearsal homes (`N2p1/reh/home.a1`, `home.a2`,
  `home.a3`: copies of the settings copy) were removed at the end by their literal paths.

## The last pass

The builder of the last pass, 13 December 2026, started 04:41:36 MST by `date`, 75 minutes. Its
task: the driver's rulings L1 to L7 on the closing read (`/home/analog/gbs15/R14/rulings14_N2c.md`;
the reader's report `/home/analog/gbs15/driver/verify14_N2c.md`). The rule above all of them: the
form never CLAIMS what a run uses where it cannot know it. Probes, logs and the runner of the
final runs: `/home/analog/gbs15/R14/N2l1/` (`fin.sh`, `logs/fin.verdicts`). Tcl only; nothing
was built. The code as this pass found it is `/home/analog/gbs15/R14/snap_N22`.

## What is built

### L1 (F1, HIGH): the sheet's text is read only from THIS bench's current netlist, and the tip claims no more than it read

* **a.** `ase::ui::gopt_sheet` reads the netlist only when its first line (`** sch_path: ...`,
  as xschem writes it) names the session's own schematic (`ase::ui::design_path`, both
  normalized) AND `ase::ui::netlist_stale` answers 0. Else `read` is 0, nothing of the text is
  used, the field shows what it shows with no netlist, and the tip's last line says why
  (`why`: `other`, `nodesign`, `stale`, `local`, `none`). A detector that raises counts as
  "may be older".
* **b.** The sentence `A run uses <name> <figure>: the schematic's own text sets it` is gone.
  The tip says what was READ: `The schematic's own text sets reltol to 1e-5, in the netlist
  <file>:` and the line quoted. A value that is no figure of the option (`{rt}`) is shown as
  the text it is: `sets reltol by the text {rt} (not a figure: what it comes to is the
  simulator's to work out)`.
* **c.** Where a `.control` block of that netlist names the option (`option name=`, `options`,
  `set name`), the tip quotes the line(s) and says `The figure an analysis runs with depends
  on where that line stands among the analyses.` No figure is claimed: with such a line, or
  with a row for one analysis, the start-up file's sentence does not begin `A run uses` either
  but `<exe>, started as a run of this session starts it, answers <name> <figure>`. The line
  about a row for one analysis stays as it was.
* **d.** The sentence the repair pass measured (`... and the run then uses it`) does NOT hold in
  the reader's `*-ctlin` case (row `R-* 13`: with `1e-4` input the run used `7e-5` on both
  executables). It is narrowed, everywhere, to what holds: `A value input here is written into
  the simulation deck after that line; of two such lines the simulator takes the later.` The
  tip over an input says the same and no longer `and the run uses this value`.

### L2 (F2, HIGH by point 66): the cheap half built, the rest a Limit that the tip says

* **a.** MEASURED FIRST, on both executables (`N2l1/rc.sh`, `N2l1/rc_out.txt`, five cases each,
  the same answers on both): a `spice.rc` of the run folder is read where the folder holds no
  `.spiceinit`, INSTEAD of the home's `.spiceinit` (reltol 1e-5, the home's gmin not taken);
  beside a `.spiceinit` of the folder it is not read; a `spice.rc` of the home alone is read;
  with `-n` none is read. So `ase::backend::ngspice::option_startup` answers the folder's
  `spice.rc` (after the two `.spiceinit` cases, before the user's own file), and the ask reads
  a copy of it in its own folder under its own name (key `as`). The home's `spice.rc` was
  already found (`predeck_user_file`).
* **b.** A file the netlist includes is not followed. Where this bench's current netlist holds
  an `.include` / `.inc` line (a `.lib` line is not counted), the tip of a field with nothing
  input ends with `An included file was not read (<the first such line>[, and N more such]):
  what it sets is not shown here.` The Limits of the issue file, the quiz answer and the look
  card's first paragraph now say "what the form could read", not "what a run uses".

### L3 (F3): the state view opened again after its file changed on disk

Why the one place did not see it: `ase::open_state` on an open, clean session goes through
`ase::session_open`, which reads the file anew and replaces the session's state without a word
to any form; the three doors of R2 are `ase::ui` procs that call `gopt_state_loaded` themselves.
`ase::open_state` now keeps the state the session held, and where another came in it calls
`ase::ui::gopt_state_loaded` (under `catch`). Doors checked then (grep over `src/*.tcl` for
every caller of `ase::session_open`, `ase::session_load`, `ase::session_revert`):
`ase::ui::load_state_commit` (Session > `Load State`), `ase::ui::load_state`,
`ase::ui::revert_state`, and `ase::open_state`, which is reached two ways: as the Library
Manager's handler of a state view (`libmgr::view_handler` names it) and from the editor's
descend into a state view (`hi_descend_do_body`, `src/xschem.tcl`); `ase::session_open` has no
other caller. Row VA13; VA14 (the file as it was: nothing dropped, nothing said).

### L4 (F4, F5): the sentence of a load, on the tab in front, only when something was dropped

One line both tabs share, `<form>.said`, above the buttons (`ase::ui::gopt_said`): packed only
while it says something. The row editor of the list counts as "something typed" only when it
is up AND its name or value is not what it opened with (the editor now keeps the value it
opened with, `dlg(<key>,simopt,wasv)`); an editor closed by its corner left only its mark,
which is taken away without a word. Rows VA2 (in view, above the buttons, on `Global`), VA11
(`All options` in front), VA9 (the editor typed in), VA12 (the editor up with nothing typed,
and one closed by its corner: no sentence).

### L5 (F6): with no display the door's refusal is said on standard error

`ase::ui::opt_refused`: the sentence goes to the Command window's channel as before and, where
there is no display (`::has_x` is not set), to standard error; the door answers `{}` as it does
with a display. Every refusal of `ase::ui::set_sim_option` goes through it. Row S20 on
`--nogui` (the bytes written to the channel `stderr` itself are read, by a transformation
pushed on it); `N2l1/p1.log` between the marks `P1-DOOR-BEGIN` and `-END` holds the six
sentences of a probe as a terminal gets them.

### L6 (P11, F9): ONE rule for the list's editor, the door and the check

`ase::opt_row_refusal sim name value`: the name is one plain word (letters, digits,
underscore), in the simulator's table or not; for an option of the `Global` tab the value
passes `ase::global_option_check`. Asked by the door for every row it WRITES (the three-word
line, `add`, `row`) and by the list's editor before it calls the door (the `simopt` entry of
`ase::ui::listdlg` gained `check ase::ui::simopt_row_check`; a refused editor stays up with
what was typed and says the door's sentence). R4 is turned: the three-word line takes a plain
word outside the table (`myfork_opt 5`), as the list does. The check reads a figure one way
(F9): `09`, `08`, `08e-4`, `1e300`, `0000000002` are taken as the decimal figures they are;
`1e400` (it reads as infinite) and `maxord 08` (eight is over six) are refused. A row the list
wrote is one the door takes, so a replay gives it again (rows L1 to L3 on `--logdir`, S4, S16,
S19, VD5).

### L7: the lows

* **F7**: `ase::ui::listdlg_delete` takes out only rows that have a place (an id that is a
  whole number); `Show all` with a row that is not set, `Delete`: nothing raised, nothing
  written; with a set row beside it, that row goes (row VD6).
* **F8**: the door's proof of a row gained the value: `row <n> <was> <wasvalue>`. The list's
  editor gives the value it opened with, so of two rows of one name the edit goes into the row
  that was picked or, where the list changed under the editor, nowhere, with the sentence the
  door already had (row S18; the reader's `TWIN` shape). The four words of an older log line
  (`row <n> <was>`) are still taken.
* **F11**: the parse of the netlist is kept against the text that was read: once for each
  text, not once per field (row `R-* 19`: 1 parse for twelve fields and two tips; 14 on the
  code as found).
* **F12**: where the start-up file a run reads is the one ASE-L writes itself, the tip adds
  `ASE-L writes that file itself at each run: a copy of the user's own start-up file, where
  there is one, and then the START-UP FILE options of this state.` (key `ours` of the adapter's
  answer; row `R-* 18`).
* **F-P5**: the line over the fields reads `A value in grey italics is not input here: it is
  the simulator's default, or what a start-up file or the schematic's own text sets (the
  tool-tip says which, and where the figure comes from). Nothing is written into the
  simulation deck for it. Type a value to set an option; empty the field to go back.` (row VF4).
* **F10, F13**: papers. The issue file (what a grey field shows; the tip's sentences; the
  door's lines; the Limits, F10's sentence among them; Open 3), the quiz answer and its
  explanation, the look card (its first paragraph, step 13b, two bullets of its last list).

### Every sentence a tool tip can say after this pass

`<what>` is one of: `<v> (asked from <exe>)`; `<own> (asked from <exe>)`; `not known apart
(<exe> was asked as a run starts it)`; `<v>, ngspice's documented default (...)` with one of
four reasons (rows U16, S14, S15, U36/U37); `not known`. Read against real runs of both
executables (`/usr/bin/ngspice` 45.2 and the user's build through `~/.local/bin/ngspice`) in
the rows `R-stock n` and `R-own n` named; each row starts the simulator on the deck ASE-L
renders and reads the `option` listing at the run's end.

| the sentence | said when | row, and the run it was read against |
|---|---|---|
| `This is the default of <n>: <what>.` `Nothing is input here, and nothing is written into the simulation deck for it.` | nothing input, nothing read sets it | `R-* 3`, `4`, `5` (abstol), `11`, `12`: fields = run |
| `A run uses <n> <v>: the start-up file <from> sets it, and a run of this session reads that file.` `ngspice's own default is <what>.` | the executable, asked as a run starts it, answered another figure than its own default; no `.control` line and no row for one analysis names the option | `R-* 5` (the home's file), `R-* 15` (the run folder's `spice.rc`): fields = run |
| the same, then `ASE-L writes that file itself at each run: a copy of the user's own start-up file, where there is one, and then the START-UP FILE options of this state.` | that file is ASE-L's own | `R-* 18`: fields = run |
| `A run uses <n> <v>: a run of this session reads the start-up file <from>.` | the program's own default could not be asked apart | no row against a run (a program that answers as a run starts it and not with `-n`: neither executable is one) |
| `<exe>, started as a run of this session starts it, answers <n> <v>: <the same reasons>.` | as the two above, with a `.control` line or a row for one analysis naming the option | `R-* 14`: the transient ran at 0.001, and the tip claims no figure |
| `The schematic's own text sets <n> to <sv>, in the netlist <file>:` / the line / `Nothing is input here. A value input here is written into the simulation deck after that line; of two such lines the simulator takes the later.` / `The default of <n> is <what>.` | this bench's current netlist sets it by an `.options` line | `R-* 1`, `7` (fields = run), `R-* 8` (with `1e-4` input the run used `1e-4`) |
| `... sets <n> by the text <sv> (not a figure: what it comes to is the simulator's to work out), in the netlist ...` | that value is no figure of the option | `R-* 17` (`{rt}`; the run used 1e-5) |
| `<n> is set here to <in>: it is written into the simulation deck after the schematic's own line, which sets <n> to <sv> (in the netlist <file>):` / the line / `Of two such lines the simulator takes the later. Empty the field to go back to the schematic's text. The default of <n> is <what>.` | an input, and the netlist sets it too | VF1b (the form up); the run of `R-* 8` |
| `<n> is set here to <in>. Its default is <what>.` `Empty the field to go back to the default.` | an input, nothing else read | U17 |
| `<n> is set here to <in>. With nothing input a run uses <v>: <reason>.` (or `... <exe>, started as a run of this session starts it, answers <v>: ...`) `ngspice's own default is <what>.` `Empty the field to go back to <v>.` | an input, and a start-up file sets it | no row with the form up; `<v>` is the figure of `R-* 5` |
| the rule: `With an XSPICE code model (an A device) in the circuit ngspice runs trtol as 1, also for a value above 1 set here.` / `ngspice runs an iteration limit below 100 as 100.` | trtol above 1; itl1, itl4 below 100 | U18; measured by the first builder on both |
| `A .control block of the netlist <file> names <n>:` / the line(s) / `The figure an analysis runs with depends on where that line stands among the analyses.` | a command line of this bench's current netlist names it | `R-* 13` (the run used the command line's 7e-5, also with 1e-4 input), `R-* 13b` (1e-5) |
| ``On the tab `All options` <n> is also set for one analysis: <an> <v>.`` | a row for one analysis | U18b, `R-* 14` |
| `An included file was not read (<line>[, and N more such]): what it sets is not shown here.` | nothing input; the netlist includes a file | `R-* 16` (the file set reltol: field 0.001, run 1e-5) |
| `The schematic's own text was not read (no netlist of this bench is on disk): an .options line there is used instead of this figure.` | nothing input; no netlist | U16 |
| `The schematic's own text was not read: the netlist <file> is not this bench's (its first line names <sheet>` or `names no schematic`). An .options line of this bench's schematic is used instead of this figure.` | the netlist on disk is another cell's | `R-* 11`: field `trap`, the run of this bench `trap` (the other cell's netlist said `gear`) |
| `The schematic's own text was not read: the netlist <file> may be older than the schematic (the schematic was saved or changed after the netlist was written). An .options line of the schematic is used instead of this figure.` | the detector answers 1 | `R-* 12`: field 0.001; the netlist written anew: field 3e-5 = run |
| `The schematic's own text was not read: the schematic file of this bench was not found, so the netlist <file> cannot be told to be this bench's. An .options line of the schematic is used instead of this figure.` | the design's file cannot be found | `R-* 11b` (the field shows the default; no run: such a bench cannot be netlisted) |
| `The schematic's own text was not read: netlists go into the schematic's own folder (local_netlist_dir), which this form does not look in. An .options line of the schematic is used instead of this figure.` | `local_netlist_dir` set, no run directory | `R-* 11c` (the sentence), `R-* 9b` (the fields) |

### The rows, and how each was seen red

Red-before: the suite of this pass against the code as found, `snap_N22`'s two Tcl files
sourced over this copy's (`N2l1/red_n22.tcl`): `--nogui` 27 red of 107 (`N2l1/red_nogui.txt`),
a display 39 red of 182 (`N2l1/red_disp.txt`); and once more on the suite as it ends: no
display 31 red of 111 (`N2l1/red_nogui2.txt`), a display 44 red of 187 (`N2l1/red_disp2.txt`). One line each, what the
code as found answered and what it answers now:

| row | the code as found | now |
|---|---|---|
| `R-* 8` (turned) | tip `A run uses reltol 1e-5: the schematic's own text sets it`, `... and the run then uses it.` | `The schematic's own text sets reltol to 1e-5`, `... of two such lines the simulator takes the later.` |
| `R-* 11` | field `gear` and `1e-5` from the other cell's netlist; run `trap`, `0.001` | field `trap`, `0.001` = run; last line `is not this bench's` |
| `R-* 11b` | field `1e-5` from a netlist that cannot be told to be this bench's | field `0.001`, last line `the schematic file of this bench was not found ...` |
| `R-* 11c` | last line `no netlist of this bench is on disk` (one is; it is not looked at) | last line `netlists go into the schematic's own folder ...` |
| `R-* 12` | field `1e-5`, `A run uses reltol 1e-5`, with the detector at 1 | field `0.001`, last line `may be older than the schematic`; written anew: `3e-5` = run |
| `R-* 13` | `A run uses reltol 1e-5` (run: 7e-5) | both lines quoted, no `A run uses` |
| `R-* 13b` | two lines, nothing of the command line | the command line quoted |
| `R-* 14` | `A run uses reltol 1e-5: the start-up file ...` (the transient: 0.001) | `<exe>, started as a run of this session starts it, answers reltol 1e-5` |
| `R-* 15` | fields `0.001 trap 1e-10 300`, run `1e-5 gear 1e-12 100` | fields = run |
| `R-* 16` | no line about the file | `An included file was not read (.include x.inc)` |
| `R-* 17` | `A run uses reltol {rt}` | `sets reltol by the text {rt} (not a figure ...)` |
| `R-* 18` | the file named as the one that sets it, no more | `ASE-L writes that file itself at each run ...` |
| `R-* 19` | 14 parses | 1 |
| S4 (turned) | `'no such' is not an option ngspice is known to take`; `myfork_opt 5` refused | the one rule's sentence; `myfork_opt 5` taken |
| S16 | `{a b} 1 add`, `reltol 0 add`, `reltol banana row`, `{x y} row` all written | all refused, 5 sentences |
| S17 | `09`, `08`, `1e300`, `0000000002` refused | taken |
| S18 | the edit went into the other `gmin` row | refused at the wrong row, written at the right one |
| S20 (`--nogui`) | nothing on standard error | the three sentences, the same the Command window's channel got |
| VA2, VA4 to VA7, VA9 (turned) | the sentence under the fields of `Global` (`.said` is no window) | on the shared line |
| VA11, VA12 | not in view with `All options` in front; said with nothing typed (the reader's `g3.tcl` `LOAD-LIST`, `ED-1` to `ED-3`) | in view; not said |
| VA13, VA14 | the typed input stayed and `OK` wrote it (the reader's `g1.tcl` `R2-d`) | dropped, said, nothing written |
| VD5 | `reltol 0` stored by the editor, a Tcl error at the next line of the row | refused, the editor stays |
| VD6 | `expected integer but got "opt:..."` | nothing raised |
| VF1b | `reltol is set here to 1e-4, and the run uses this value: it is written ...` | `reltol is set here to 1e-4: it is written ...`, no `run uses` |
| VF4 | `A value in grey italics is a default` | the new line |
| VD2, L1b (`--logdir`, turned) | `row <n> <was>` | `row <n> <was> <wasvalue>` |

S19 is new and green in those runs, because the red probe keeps this pass's NEW procs
(`ase::opt_row_refusal`, `ase::ui::simopt_row_check`): on the code as found S19 names a proc
that is not there. Section R's bench is now a real cell of a library of the scratch
(`L/c1`), and every netlist of a case carries the first line xschem writes; rows `R-* 1` to
`10` of the repair pass are otherwise as they were.

### What I ran, with the verdict lines

Every start behind the guard (it waited once, 60 s, in the first runner), niced, one process
tree at a time, `TMPDIR=/home/analog/t14/n2l1`, xschem only through `run_suites.sh` and
`gated_xschem.sh` under `env -u DISPLAY AUDIT_DISPLAY=private`. Five runners, each started only
when the one before had written its end mark (`N2l1/fin.sh`, `fin2.sh` to `fin5.sh`; their
verdict lines are `N2l1/logs/fin*.verdicts`, the whole output of each run beside them).

**The last runs, after the last edit of the pass** (the check's condition made one test, rows
`R-* 11b` and `11c`; `fin6.sh`, then `fin7.sh` for the code as found on a display; the arms in
the order `--nogui`, display, `--logdir`, then the display arm at `AUDIT_SCREEN=1366x768x24`):

```
== start 05:16:25
== the code as found, the suite of this pass, no display: meant to fail
red with no display rc=1 ok=80 red=31 RESULT: 31 FAILED (80 passed)
== the item's suite after its last edit: three arms, and the display arm at 1366x768
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (111 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (187 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (196 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (187 checks)
== as the regression starts it
nogui rc=0 OVERALL: ok (111 checks)
logdir rc=0 OVERALL: ok (196 checks)
== the fences that read the suite's text, and the neighbours of the check
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (72 checks)
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (105 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (38 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (408 checks)
PASS     | test_ase_options_1437        run 1/1  RESULT: ALL PASS (75 checks)
PASS     | test_ase_options_1437        run 1/1  RESULT: ALL PASS (75 checks)
== papers
ISSUE-STAMP: ok (0 problems)
dcases: 504 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=539 dups=
stray entries outside the lists: 0
autosave files in the copy: 0; status lines: 10; ~/.spiceinit: 2026-11-13 11:36:19.859383818 -0700 482; TMPDIR holds: 
== end 05:21:05
red on a display rc=1 ok=143 red=44 RESULT: 44 FAILED (143 passed)
```

**The round before it, after the edits of the suite's two log lines and row VF1b, of the quiz
and of `ase::open_state`** (`fin2.sh`; the same order of arms):

```
== start 05:06:59
== the item's suite after its last edit: three arms, and the display arm at 1366x768
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (107 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (183 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (192 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (183 checks)
== as the regression starts it
nogui rc=0 OVERALL: ok (107 checks)
logdir rc=0 OVERALL: ok (192 checks)
== the quiz after its texts were shortened, and the fences that read the suite's text
PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (736 checks)
PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (821 checks)
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
== papers
ISSUE-STAMP: ok (0 problems)
dcases: 504 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=539 dups=
stray entries outside the lists: 0
== end 05:12:47
```

The `skip:` lines of the item's suite in those runs: `--nogui` one (the rows that need a
display, `U1..U41 L1..L3 VA0..VA14 VB1..VB5 VC1 VC2 VD1..VD6 VE1 VF1..VF4`); the display arm
three (`S20`, which runs with no display; the two lines for the session log); `--logdir` one
(`S20`); the same in the last runs. Both executables were there, so no row of section R was
skipped.

**The neighbours that go through `ase::open_state`, after the last edit of that proc** (the
two states compared as they are written; `fin3.sh`), **and the four other neighbours of the
first round that had run before that edit** (`fin5.sh`); each suite on `--nogui`, then on the
display arm:

```
PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (72 checks)
PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (392 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (38 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (408 checks)
PASS     | test_ase_core                run 1/1  RESULT: ALL PASS (698 checks)
PASS     | test_ase_core                run 1/1  RESULT: ALL PASS (698 checks)
PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (85 checks)
PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (98 checks)
PASS     | test_ase_load_reads_unchanged_2128 run 1/1  RESULT: ALL PASS (6 checks)
PASS     | test_ase_load_reads_unchanged_2128 run 1/1  RESULT: ALL PASS (12 checks)
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (72 checks)
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (105 checks)
PASS     | test_ase_run_seed            run 1/1  RESULT: ALL PASS (14 checks)
PASS     | test_ase_run_seed            run 1/1  RESULT: ALL PASS (14 checks)
PASS     | test_ase_predeck_1439        run 1/1  RESULT: ALL PASS (78 checks)
PASS     | test_ase_predeck_1439        run 1/1  RESULT: ALL PASS (78 checks)
PASS     | test_ase_effective_1442      run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_ase_effective_1442      run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (0 checks)
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (9 checks)
```

**The first round** (`fin.sh`, 04:56:20 to 05:06:56). Its two reds were this pass's own and
are cured in the runs above: the item's suite on `--logdir` (rows L1b and VD2 still expected
the log line of a row's edit without its new last word) and `test_startup_quiz` row A9 (the
reworded answer and explanation were over their budgets of 110 and 420 characters; shortened).

```
== start 04:56:20
== the code as found (snap_N22's Tcl sourced over this copy), the suite of this pass, on a display: meant to fail
red on a display rc=1 ok=143 red=39 RESULT: 39 FAILED (143 passed)
== the item's suite: three arms, and the display arm at 1366x768
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (107 checks)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (182 checks)
FAIL     | test_ase_global_options_2283 run 1/1  RESULT: 2 FAILED (189 passed)
PASS     | test_ase_global_options_2283 run 1/1  RESULT: ALL PASS (182 checks)
== as the regression starts it
nogui rc=0 OVERALL: ok (107 checks)
logdir rc=1 
== neighbours and fences: --nogui, then the display arm
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (72 checks)
PASS     | test_ase_optsheet_1441       run 1/1  RESULT: ALL PASS (105 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (38 checks)
PASS     | test_ase_dialogs             run 1/1  RESULT: ALL PASS (408 checks)
PASS     | test_ase_run_seed            run 1/1  RESULT: ALL PASS (14 checks)
PASS     | test_ase_run_seed            run 1/1  RESULT: ALL PASS (14 checks)
PASS     | test_ase_predeck_1439        run 1/1  RESULT: ALL PASS (78 checks)
PASS     | test_ase_predeck_1439        run 1/1  RESULT: ALL PASS (78 checks)
PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (72 checks)
PASS     | test_ase_window              run 1/1  RESULT: ALL PASS (392 checks)
PASS     | test_ase_load_reads_unchanged_2128 run 1/1  RESULT: ALL PASS (6 checks)
PASS     | test_ase_load_reads_unchanged_2128 run 1/1  RESULT: ALL PASS (12 checks)
PASS     | test_ase_effective_1442      run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_ase_effective_1442      run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (0 checks)
PASS     | test_ase_wheel_over_dropdown_1934 run 1/1  RESULT: ALL PASS (9 checks)
PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (85 checks)
PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (98 checks)
FAIL     | test_startup_quiz            run 1/1  RESULT: 1 FAILED (735 passed)
         | FAIL: A9 every text is inside its budget (question 240, explanation 420, topic 28, option 110 characters) -> {ase-global-options-grey-defau
FAIL     | test_startup_quiz            run 1/1  RESULT: 1 FAILED (820 passed)
         | FAIL: A9 every text is inside its budget (question 240, explanation 420, topic 28, option 110 characters) -> {ase-global-options-grey-defau
PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
ok_to_run: waited 60 s (GO, HOLD or load)
PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks)
PASS     | test_no_untitled_litter      run 1/1  RESULT: ALL PASS (28 checks)
PASS     | test_no_untitled_litter      run 1/1  RESULT: ALL PASS (29 checks)
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks)
PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks)
PASS     | test_ase_optexport           run 1/1  RESULT: ALL PASS (70 checks)
PASS     | test_ase_optexport           run 1/1  RESULT: ALL PASS (70 checks)
PASS     | test_ase_options_1437        run 1/1  RESULT: ALL PASS (75 checks)
PASS     | test_ase_options_1437        run 1/1  RESULT: ALL PASS (75 checks)
PASS     | test_ase_core                run 1/1  RESULT: ALL PASS (698 checks)
PASS     | test_ase_core                run 1/1  RESULT: ALL PASS (698 checks)
== the decks of the committed states, this copy against Before (the closing reader's Before folder, read only)
decks rc=0 files=104 differing=0 CORPUS files=104 with-option-rows=41
== papers
ISSUE-STAMP: ok (0 problems)
dcases: 504 entries, last=headless/test_no_untitled_litter, dups=0
quiz: complete=1 questions=539 dups=
stray entries outside the lists: 0
== end 05:06:56
```

`test_ase_optier_0963` was not run: it stands on a display in Before and After alike (the
repair pass's F-P4, the closing reader's table).

### Rehearsal in the user's form (1366x768, openbox, a copy of the user's settings)

`N2l1/reh/start.sh` (the closing reader's starter with this pass's folders; the copy of the
user's netlist gets the rehearsal tree's path in its first line, as the user's own names the
user's tree). Three runs, logs in `N2l1/reh/logs/`:

* `r1l`: the look card typed from its start line. Every **See** of steps 1 to 13b is what the
  product showed; step 14: xschem ended with status 0 and no box. Step 4: the form 937x510,
  ends at y 763 of 768, `OK` and `Cancel` in view; the line over the fields is the new one.
  Step 5: the tip of `reltol` has two lines. Step 13b: the sentence stands above the buttons
  (y 675 to 719; `OK` at y 725; the form ends at 763 of 768).
* `r2c` (the closing reader's probe of shape a, unchanged): this bench with the netlist of the
  other cell of the same name in the simulations folder: `method` shows the grey default
  `trap` (the reader's run on the code as found: a grey `gear` and `A run uses method gear`),
  and the tip ends `... is not this bench's (its first line names .../sky130_tests/tb_bandgap/...)`.
  After the main window's `Netlist`: `trap`, two lines.
* `r2e`: the other bench, `sky130_tests/tb_bandgap`, whose text holds `.options method=gear`:
  before `Netlist` the same last line (the folder holds the first bench's netlist); after it a
  grey `gear` and `The schematic's own text sets method to gear, in the netlist ...`.

`~/.spiceinit`: `2026-11-13 11:36:19.859383818 -0700`, 482 bytes, before my first run and
after my last; nothing under `~/.xschem` is newer than my start.

## Choices I made (COMMON point 115), one card each

* **L-C1. What "this bench's netlist" is.** Asked: its first line against `ase::ui::design_path`.
  Built: the path after `** sch_path: ` on the first line, normalized, equals the design's
  path; a netlist with no such line, or a session whose schematic file cannot be found, is
  NOT read (`other`, `nodesign`). The other way: read a netlist that has no such line. Undo:
  the two `return` lines after `set dpath` in `ase::ui::gopt_sheet`.
* **L-C2. A detector that cannot answer.** Built: `ase::ui::netlist_stale` raising counts as
  "may be older" (not read). The other way: read. Undo: `set stale 1` to `0` there.
* **L-C3. L1d narrowed everywhere.** Asked: the sentence stays only if it holds in `*-ctlin`;
  it does not. Built: `... is written into the simulation deck after that line; of two such
  lines the simulator takes the later.` in every case, and the input's tip without `and the
  run uses this value`. The other way: keep `and the run then uses it` where no `.control`
  line and no row for one analysis names the option. Undo: the two `set t` lines of the
  sheet's arm in `ase::ui::gopt_tip_text`.
* **L-C4. The start-up file's sentence beside a command line or a row for one analysis.**
  Asked: nothing says what that analysis uses. Built: `<exe>, started as a run of this session
  starts it, answers <n> <v>: ...` there, `A run uses` elsewhere (a figure read from the
  executable's own answer). The other way: the neutral sentence always. Undo: `claim` in the
  tip's proc.
* **L-C5. The ask's copy of a `spice.rc`.** Built: written into the ask's own folder under the
  name `spice.rc`. The other way: under `.spiceinit` (the same text read the same way). Undo:
  in the ngspice backend's ask, the line under the comment `under the name the run folder's
  file has`: the name `.spiceinit` always.
* **L-C6. Which lines count as an included file.** Built: `.include` and `.inc`, anywhere
  outside a `.control` block (inside a `.subckt` too); `.lib` never. The first line is quoted
  and the others counted. Said only over a field with nothing input. The other way: `.lib`
  counted too (every bench with a model library would then carry the line). Undo: the pattern
  of `ase::opt_netlist_notes`' `inc` arm; the sentence is the `inc` block of
  `ase::ui::gopt_tip_text`.
* **L-C7. The shared line.** Built: a label above the buttons, packed only while it says
  something (the form grows by its height); it goes at a key or click in a field of `Global`,
  at the next load, at the form's end. Not in the Command window too (issue file, Open 3). The
  other way: also taken down by a gesture on the list. Undo: `ase::ui::gopt_said` and the label
  `$w.said` of `ase::ui::sim_options_dialog`. (The final pass, ruling M3: the line is now always
  there, empty when it says nothing, and the form no longer grows.)
* **L-C8. "Something typed" in the list's row editor.** Built: its name or value is not what
  it opened with. The other way: any editor that is up. Undo: `set typed 1` in place of the
  comparison in `ase::ui::gopt_state_loaded`.
* **L-C9. L5's "the door's answer says the refusal as it does with a display".** Built: the
  door answers `{}` and writes nothing, as with a display; the sentence is the one the Command
  window's channel gets, on standard error, where `::has_x` is not set. The other way: the
  door raises with the sentence. With a display and the Command window closed nothing changed.
  Undo: the `puts stderr` line of `ase::ui::opt_refused`.
* **L-C10. What the one rule is asked for.** Built: a row that is WRITTEN (the three-word line,
  `add`, `row`); a row is taken out whatever its name (`delete`, and the three-word line with
  an empty value where the state holds that global row), so a row of an older state with
  another kind of name can still be removed. An empty value passes (a flag). The name's case
  is kept as typed. The other way: `delete` under the rule too. Undo: the condition before
  `ase::opt_row_refusal` in the three-word arm of `ase::ui::set_sim_option`. (Corrected by the
  final pass, the reader's F5: the three-word line takes out a global row that HOLDS A VALUE,
  whatever its name; a row with no value, a flag, goes through the rule there and is taken out
  by `delete <n>`.)
* **L-C11. F8 as a proof, not a search.** Built: `row <n> <was> <wasvalue>`; where the list
  changed under the editor the edit is refused with the door's sentence. The other way: find
  the picked row again by what it held. The log line of a row's edit has one word more; a line
  of the first cut with four words is still taken. Undo: the fourth word in
  `ase::ui::listdlg_ok` and the `hv` comparison in `ase::ui::set_sim_option`.
* **L-C12. F11 kept against the text.** Built: the parse is kept per netlist file against the
  text read. The other way: once per repaint. Undo: the `gopt_nl` lines of
  `ase::ui::gopt_sheet`.
* **L-C13. The suite.** Section R's bench is a real cell of a scratch library; each netlist a
  case writes gets a time of its own (the netlist reader keeps a text against size and time);
  standard error is read by a channel transformation (Tcl 8.6's `chan push`). The other way:
  a stand-in for the session's design path, and standard error read from a child process.
  Undo: the suite's `r_netlist`, its lines before it that make the library, and `errcap`.
* **L-C14. The quiz.** The answer and the explanation reworded to "what the form could read";
  the proof gained two pieces. The other way: the question left as the repair pass had it (its
  answer then said "the simulator's default" of every grey figure). Undo: the entry
  `ase-global-options-grey-default` of `src/startup_quiz_bank.tcl`.

## Gaps I know of

* Tip sentences read by no row (the table above): the two of an input beside a start-up file
  (they need the form up with a start-up file in the fixture's run folder), and the one of a
  program whose own default cannot be asked apart.
* L3 cures the options form alone: the other panes of the ASE-L window after `ase::open_state`
  on a changed file are the known gap 0697, not touched.
* A `.control` block or an `.options` line in an INCLUDED file, a `set` line that names a shell
  variable of an option's name, what `ase::ui::netlist_stale` cannot see: Limits of the issue
  file.
* With a display and the Command window closed, where a refusal is seen was not measured.
* Not rehearsed with a real mouse or on the user's X server.
* The red probe keeps this pass's new procs (S19 green in it).
* (Added by the final pass, the reader's F9.) After this pass the list refused an expression
  for one of the twelve (`reltol {rt}`), which it took before the item; ruling M2 of the final
  pass gave that back.

## Findings

### F-L1 LOW (older, met on this pass's road, not cured): the reader of the netlist keeps a text against the file's size and its time in whole seconds

`ase::ui::optsheet_netlist_read` (the reader of the list's `Deck preview`, which the `Global`
fields use too) keeps the text it read against `file size` and `file mtime`. A netlist written
anew within the same second with the same number of bytes (`reltol=1e-5` to `reltol=3e-5`) is
not read again until it changes once more. Seen once in this pass's first run of row `R-own 12`
(`N2l1/s_nogui_1.txt`: field `1e-5`, run `3e-5`); the row now gives each netlist it writes a
time of its own, so it does not depend on the second it runs in. A cure is the reader's (a
change of the file's inode or a short hash), not this item's.

### F-L2 LOW (this pass's): on `--nogui` the suite's own log now holds the door's refusals of section S

The rows of section S that make the door refuse run with no display on that arm, so each
refusal is one line on the suite's standard error (L5 as ruled). No line of them starts with a
death marker; the run's verdict lines are not touched.

### F-L3 LOW (the item's, a Limit): a grey figure can still differ from a run

After this pass each such case either is not shown as a figure of the run or carries the tip's
line that names what was not read: an included file (the `.include` line), a `.control` line
(quoted), another cell's or an older netlist, no netlist. What carries NO line: an `.options`
line inside a model library (`.lib`), and what `ase::ui::netlist_stale` cannot see (a sheet of
the hierarchy no window shows; unsaved changes in a window that is not the current one).

### F-L4 (older, the closing reader's question, not touched): Session > `Load State` logs no line for the state picked

As the reader wrote it under "Older, beside the item": a replay of that road loads nothing.

## What the driver must decide

1. L-C3: the sentence of L1d is narrowed in EVERY case (`of two such lines the simulator takes
   the later`), also where no `.control` line names the option. Keep, or say `the run then uses
   it` where nothing else names the option.
2. L-C1: a netlist whose first line names no schematic is not read (and the tip says `names no
   schematic`). Keep, or read such a netlist.
3. L-C10: `delete` and the three-word take-out take a row of any name; the three-word line
   takes a plain word outside the table (R4 turned by L6, as ruled).
4. L-C7: the sentence of a load stays until a key or click in a field of `Global`, the next
   load or the form's end, and is not in the Command window.
5. F-L1: the reader's cache by size and whole seconds (older): an issue of its own, or a Limit.

## Join

Changed by this pass, by full name. `src/ase_window.tcl`: `ase::ui::sim_options_dialog` (the
label `<form>.said`, made after the buttons are packed), `ase::ui::gopt_default`,
`ase::ui::gopt_sheet`, `ase::ui::gopt_hint`, `ase::ui::gopt_unsay`, `ase::ui::gopt_tip_text`,
`ase::ui::gopt_state_loaded`, `ase::ui::set_sim_option`, `ase::ui::listdlg_editor` (one line:
`dlg(<key>,<which>,wasv)`), `ase::ui::listdlg_ok` (the `check` arm inside the `door` arm; the
fourth word of `row`), `ase::ui::listdlg_editor_cancel` (one line), `ase::ui::listdlg_delete`
(the selection reduced to whole numbers, for both lists); the `simopt` entry of
`ase::ui::listdlg` gained `check ase::ui::simopt_row_check`. ADDED there:
`ase::ui::gopt_said`, `ase::ui::simopt_row_check`, `ase::ui::opt_refused`; the namespace
variable `ase::ui::gopt_nl`.
`src/ase.tcl`: `ase::global_option_check`, `ase::opt_startup_for_run`, `ase::opt_defaults_at`,
`ase::opt_default_for` (the key `ours`), `ase::open_state`; in the adapter
`ase::backend::ngspice::option_defaults` (the copy's name), `ase::backend::ngspice::option_startup`
(`spice.rc`, `ours`, `as`); the hook list of `::ase::register_backend ngspice` gained
`netlist_option_notes` after `netlist_options`. ADDED there: `ase::opt_row_refusal`,
`ase::opt_netlist_notes`, `ase::backend::ngspice::netlist_option_notes`.
`src/startup_quiz_bank.tcl`: the item's one question (`ase-global-options-grey-default`): its
first answer, its explanation, two more pieces of its proof.
`tests/headless/test_ase_global_options_2283.tcl`: section R's fixture and rows `R-* 8`
(turned), `11`, `11b`, `11c`, `12` to `19`; S4 (turned), S16 to S20; VA2, VA4 to VA7, VA9 (turned), VA11 to VA14;
VD2 and L1b (the log line of a row's edit); VD5, VD6; VF1, VF2 (the netlist's first line),
VF1b, VF4; the two `skip:` lines that name row ranges.
Papers: `doc/claude/issues/2283-*.md`, this receipt, `/home/analog/gbs15/R14/cards/N2_look.md`.
No other file. `git status --short` of the copy: the same ten paths as at the pass's start.

For the join:
- `ase::open_state` has lines of this pass BEFORE and AFTER its call of `ase::session_open`
  (the state kept, then the compare and `catch {ase::ui::gopt_state_loaded $key}`): another
  item's change there keeps both. The grep after a merge:
  `/usr/bin/grep -c 'gopt_state_loaded \$key' src/ase_window.tcl src/ase.tcl` answers 3 and 1.
- `ase::ui::listdlg_ok`, `ase::ui::listdlg_delete`, `ase::ui::listdlg_editor`,
  `ase::ui::listdlg_editor_cancel` serve two lists: the `check` arm is taken only by a list
  whose entry carries `check`; the `wasv` mark is set for both and read only by the options.
- The session-log line of a row's edit on the list has one word more (`row <n> <was>
  <wasvalue>`); no suite but the item's reads such a line (grep over `tests/`).
- The repair pass's `## Join` stands for everything else (the three one-line calls at a load,
  `predeck_text`, `optsheet_fill`).
- The earlier receipts' sentence "A run uses ... the schematic's own text sets it" and the
  repair pass's cards P1, P3, P11, P14 are history: this section is what the product does.

### Housekeeping of the last pass

- Nothing committed; no `git stash`, `git reset` or `git checkout -- .`. `git status --short` of
  the copy: the same ten paths as at the pass's start. Before (`/home/analog/g14wb`) was only
  read: 0 lines.
- No `kill`, `pkill` or `killall`; no sub-agent. One process tree of mine at a time: each
  runner was started behind the end mark of the one before (a runner that waits only sleeps).
- xschem only through `run_suites.sh` and `gated_xschem.sh` on a private Xvfb or with no
  display; ngspice only as `/usr/bin/ngspice` and through the link `~/.local/bin/ngspice`
  (the measurement of L2a ran both directly, in scratch run folders with a scratch home).
- Written only in the copy, in `/home/analog/gbs15/R14/N2l1`, in `/home/analog/t14/n2l1` and
  the look card. The readers' folders and `snap_N22` were only read (the reader's probe
  `r2c.tcl`, its `twin.spice`, the readers' `lib.tcl` and the first builder's settings copy
  `N2/reh/home0` were used as they are).
- Autosave files (`*~.sch`, `*~.sym`) in the copy: 0 at the end; untitled files in its root: 0.
- Removals through a variable, none refused: `N2l1/rc.sh` clears its own scratch folder
  `/home/analog/t14/n2l1/rc` before it writes it; `N2l1/reh/start.sh` (the reader's starter)
  removes the rehearsal home it made, `/home/analog/t14/n2l1/rehhome.<name>`; `fin.sh` clears
  its own `N2l1/p1_after` and `N2l1/logs/fin_*`. At the end `/home/analog/t14/n2l1` was
  emptied by literal paths (two probe folders, one copy of the suite as found, the three
  session logs of the rehearsals).
- `/tmp/xschem_emergencysave_*` was not counted at my start, so I say nothing of it.

## The final pass

The driver's rulings on the short read of the last pass (`rulings14_N2c2.md`, M1 to M4), built
by one builder in the copy `g14n2` on 13 December; Tcl only (`src/ase.tcl`,
`src/ase_window.tcl`), the suite, the issue file, this receipt, the look card. Probes and logs:
`/home/analog/gbs15/R14/N2f1` (`snap/` is the code as this pass found it).

## What is built

### M1 (F1, HIGH): the words go from every sentence

`ase::ui::gopt_tip_text` has no `claim` any more: where the executable was asked and answered
another figure than its own default, the sentence is in every case `<exe>, started as a run of
this session starts it, answers <name> <figure>: <the start-up file's reason>.`, and over an
input `<name> is set here to <in>. With nothing input <exe>, started as a run of this session
starts it, answers <figure>: ...`. The default's sentence and the tip's last lines about what
was not read are as they were. The issue file: the paragraph that said when `A run uses` is
said, the example of the tip and one sentence of its own (`Which of two figures a run uses was
measured`) are reworded. The tip of the day never held the words (read; not changed). The look
card held none (read; one line added, see `The look card`).

### M2 (F2): the list goes on taking an expression

`ase::opt_row_refusal` has a fourth argument `expression` (default 0). With 1, a value in
braces or in quotes (`{rt}`, `'a*2'`, `"a*2"`, at least one character inside) is taken before
the option's own check is asked. The list's check (`ase::ui::simopt_row_check`) and the door's
`add` and `row` pass 1; the door's three-word line (the `Global` tab's own) and the tab's `OK`
(`ase::global_option_check`) are as they were: a figure. A bare word (`banana`) and a lone
brace are refused on the list too. The `Global` field shows such a global row as the text it
is, in the look of an input, and `OK` with that field not changed checks and writes nothing.
The issue file's Limit is true again and names the list.

### M4: the lows

* F4: `ase::ui::optsheet_pick` records the name it put into the editor as what the editor
  opened with (`dlg(<key>,simopt,was)`), so a load with nothing typed after it says nothing.
  The door's `add` does not read that mark.
* F6: `ase::ui::optsheet_netlist_read` marks a text read from a file whose time is within the
  last two seconds (or ahead of the clock) as young and does not answer it from the cache: the
  next call reads the file again. A text read when the file was older is kept as before.
* F8: for a netlist whose first line names no schematic the tip's last line is `The netlist
  <file> was not read: its first line names no schematic. An .options line of this bench's
  schematic is used instead of this figure.` Where the line names another schematic the
  sentence is as it was (`... is not this bench's (its first line names <sheet>)`).
* F5: the comment over `ase::ui::set_sim_option` and card L-C10 above say what holds: the
  three-word line takes out a global row that holds a value, whatever its name; a flag row is
  taken out by `delete <n>`.
* F9: the cards L-C5 to L-C14 above carry their `Undo:`, and L-C6, L-C13, L-C14 the other way;
  the Gaps of the last pass say that the list refused an expression.
* F10: see `The rows` below.
* F7: a line of the issue file's Limits; nothing built.

### M3 (F3): the sentence's line, then ONE size

* The line: `$w.said` is packed once, above the buttons, and stays; `ase::ui::gopt_said` only
  sets its text (empty when there is nothing to say). This was the option with fewer lines
  (the code is shorter than it was found).
* ONE size: `ase::ui::gopt_one_size`, called once at the end of `ase::ui::sim_options_dialog`.
  The form is made withdrawn; after one `update idletasks` the form's size is set with `wm
  geometry` to the larger of what the two pages ask for (the page not in front is measured by
  its own requested size), no wider than the screen less 16 pixels and no taller than the
  screen less 64; then the form is shown. A switch of the tab and a sentence on the shared line
  so change no size: the page in front gives the room, the list of `All options` (weight 3)
  and its deck preview (weight 2) take what is left, `OK` and `Cancel` stay packed first at
  the foot.

### Every sentence a tool tip can say after this pass

`<what>` as in the list of the last pass above. `<reason>` is `the start-up file <from> sets
it, and a run of this session reads that file` or, where the program's own default could not be
asked apart, `a run of this session reads the start-up file <from>`; each with `. ASE-L writes
that file itself at each run: a copy of the user's own start-up file, where there is one, and
then the START-UP FILE options of this state` where the file is ASE-L's own.

| the sentence | said when |
|---|---|
| `This is the default of <n>: <what>.` `Nothing is input here, and nothing is written into the simulation deck for it.` | nothing input, nothing read sets it |
| `<exe>, started as a run of this session starts it, answers <n> <v>: <reason>.` `ngspice's own default is <what>.` `Nothing is input here, and nothing is written into the simulation deck for it.` | nothing input; the executable, asked as a run starts it, answered another figure than its own default (EVERY case: rows `R-* 5`, `14`, `15`, `18`, `20`, `21`) |
| `The schematic's own text sets <n> to <sv>, in the netlist <file>:` / the line / `Nothing is input here. A value input here is written into the simulation deck after that line; of two such lines the simulator takes the later.` / `The default of <n> is <what>.` | this bench's current netlist sets it |
| `... sets <n> by the text <sv> (not a figure: what it comes to is the simulator's to work out), in the netlist ...` | that value is no figure of the option |
| `<n> is set here to <in>: it is written into the simulation deck after the schematic's own line, which sets <n> to <sv> (in the netlist <file>):` / the line / `Of two such lines the simulator takes the later. Empty the field to go back to the schematic's text. The default of <n> is <what>.` | an input, and the netlist sets it too |
| `<n> is set here to <in>. Its default is <what>.` `Empty the field to go back to the default.` | an input, nothing else read |
| `<n> is set here to <in>. With nothing input <exe>, started as a run of this session starts it, answers <v>: <reason>.` `ngspice's own default is <what>.` `Empty the field to go back to <v>.` | an input, and a start-up file sets it |
| the rule of the option (`With an XSPICE code model ... ngspice runs trtol as 1 ...`, `ngspice runs an iteration limit below 100 as 100.`) | trtol above 1; itl1, itl4 below 100 |
| `A .control block of the netlist <file> names <n>:` / the line(s) / `The figure an analysis runs with depends on where that line stands among the analyses.` | a command line of this bench's current netlist names it |
| ``On the tab `All options` <n> is also set for one analysis: <an> <v>.`` | a row for one analysis |
| `An included file was not read (<line>[, and N more such]): what it sets is not shown here.` | nothing input; the netlist includes a file |
| `The schematic's own text was not read (no netlist of this bench is on disk): an .options line there is used instead of this figure.` | nothing input; no netlist |
| `The schematic's own text was not read: the netlist <file> is not this bench's (its first line names <sheet>). An .options line of this bench's schematic is used instead of this figure.` | the netlist's first line names another schematic |
| `The netlist <file> was not read: its first line names no schematic. An .options line of this bench's schematic is used instead of this figure.` | the netlist's first line names none (row `R-* 11d`) |
| `The schematic's own text was not read: the netlist <file> may be older than the schematic (the schematic was saved or changed after the netlist was written). An .options line of the schematic is used instead of this figure.` | the detector answers 1 |
| `The schematic's own text was not read: the schematic file of this bench was not found, so the netlist <file> cannot be told to be this bench's. An .options line of the schematic is used instead of this figure.` | the design's file cannot be found |
| `The schematic's own text was not read: netlists go into the schematic's own folder (local_netlist_dir), which this form does not look in. An .options line of the schematic is used instead of this figure.` | `local_netlist_dir` set, no run directory |

Row T1 makes the tip with the tip's own proc over every answer its reader can give and reads
each for `run uses` (and `runs use`, `run then uses`); it reads both lines over the fields too.
It does not read the sentences of the list on `All options` (issue 1441's, not this item's).

### The rows, and how each was seen red

Red-before: the suite of this pass against the code as this pass found it (`N2f1/snap`'s two
Tcl files sourced over the copy's, `N2f1/red_f1.tcl`): `--nogui` 17 red of 123
(`N2f1/red_nogui.txt`); a display with NO window manager (`AUDIT_WM=none`) at 1366x768
23 red of 206 (`N2f1/red2_nowm1366.txt`) and at 1024x600 23 red of 206 (`N2f1/red2_nowm1024.txt`).
The same two no-window-manager runs on the code as it is: 206 of 206 green and 206 of 206 green
(`N2f1/g2_nowm1366.txt`, `g2_nowm1024.txt`).

| row | the code as found | now |
|---|---|---|
| `R-* 5`, `15`, `18` (turned) | `A run uses reltol 1e-5: the start-up file ... sets it ...` | `EXE, started as a run of this session starts it, answers reltol 1e-5: ...` |
| `R-* 20` (the reader's `*-b-stale-su`) | `A run uses reltol 1e-5: ...` with the netlist not read; the run of the sheet netlisted anew: 3e-5 | the neutral sentence, no `run uses` anywhere in the tip; the last line still says `may be older than the schematic` |
| `R-* 21` (the reader's `*-l2-incsu`) | `A run uses reltol 1e-5: ...`; the run: 3e-5 (the included file's) | the neutral sentence; the last line `An included file was not read (.include x.inc) ...` |
| T1 | 60 of the tips made hold the words | none; the neutral sentence is among them |
| S21 | `{rt}` with `add analysis tran`, `'at*2'` with `add`, `{2*rt}` with `row`: all refused (5 sentences) | the three taken and stored as typed; `banana` and a lone brace refused (2 sentences) |
| S22 | the list's check refused `{rt}` | it takes `{rt}` and refuses `banana`; the three-word line and `ase::global_option_check` refuse `{rt}` as before |
| S23 (a control: green before too) | `.options reltol={rt}` in the deck | the same |
| VD7 (a display) | the editor stayed up, nothing stored | `reltol {rt}` stored by the editor, `abstol banana` refused; the `Global` field shows `{rt}` as an input; `OK` writes nothing |
| `R-* 11d` | `... is not this bench's (its first line names no schematic)` | `The netlist RUN/c1.spice was not read: its first line names no schematic. ...` |
| `R-* 22` | the file written again with the same size and time: the tip quoted the OLD line | the line that is in the file; a file with a time 100 s past keeps the text read first (the cache still serves; the last figure of the row is that limit) |
| VA15 (a display) | a load after the product's own insert said `(the row being edited on the list)` | says nothing; with a value typed it says it |
| VG1 (every display arm) | the form has two sizes, one per tab | one, no larger than the screen |
| VG2 (red with no window manager) | `{1 0 1 0 1}`: with `All options` in front the form grew past the lower edge of the screen and `OK` was outside it, at 1366x768 and at 1024x600 (with a window manager the row is green on the code as found: the manager moves the form) | `OK` inside the screen after each of four switches |
| VG3, VG4 (every display arm) | the sentence made the form taller, on either tab | the size is kept, the sentence is in view above the buttons, `OK` inside the screen; a second load empties the line and the size is kept |

VG2 to VG4 with a window manager read the form where the manager put it (the suite prints
which in a `note:` line); with none they first put the form's foot at the lower edge of the
screen, as the reader's `bnowm` probe did. VG5 puts the session's state back (no claim).

F10 (the rows VA4 to VA7, VA9 and VA14): they now read the sentence through the suite's
`said_line` (the shared line, or the line under the fields where the code has no shared line),
and no longer whether the line is mapped (it always is). Run against the code BEFORE the last
pass (`snap_N22`, `N2f1/red_n22b.tcl`, `N2f1/red_n22b_disp.txt`): all six are GREEN there by
themselves. Why: they are rows of the repair pass (what a load drops and what `OK` then
writes), whose claims held before the last pass; the last pass only turned them to the line it
added, so their red in `red_n22_disp.txt` was the missing widget and nothing else. The last
pass's own rows in that run are red by themselves: VA2, VA11, VA12, VA13 (and VA15 of this
pass).

## Choices I made (COMMON point 115), one card each

* **F-C1. What an expression is (M2).** Asked: a value in braces or quotes. Built: the whole
  value begins with `{` and ends with `}`, or begins and ends with `'` or with `"`, with at
  least one character inside; nothing inside is read. The other way: any value that holds a
  brace or a quote. Undo: the `regexp` line of `ase::opt_row_refusal`.
* **F-C2. How the one rule is told who asks (M2).** Built: a fourth argument of
  `ase::opt_row_refusal` (default 0: a figure), 1 from the list's check and the door's `add`
  and `row`. The other way: a second proc for the list. Undo: the argument and its three uses.
* **F-C3. The sentence's line (M3, first half).** Asked: always there, or in place of the line
  of explanation, whichever is fewer lines. Built: always there. The other way would need the
  line of explanation on both tabs (it is on `Global` only). Undo: the `pack $w.said` line of
  `ase::ui::sim_options_dialog` and the body of `ase::ui::gopt_said` (snap).
* **F-C4. The one size (M3, second half).** Built: set once when the form opens, with `wm
  geometry`: the larger of the two pages' requested sizes, at most the screen less 16 pixels
  wide and less 64 high. The form is made withdrawn and shown when it has its size (no jump on
  screen). A form sized by the program keeps that size: it does not follow a later change of
  what its pages ask for. The other way: `wm minsize` for both pages and let the form grow,
  or a frame of fixed size round the pages. Undo: the call of `ase::ui::gopt_one_size` and the
  `wm withdraw` / `wm deiconify` lines.
* **F-C5. The 64 pixels (M3).** The room a title bar and a panel take cannot be asked before
  the form is shown; 64 is my figure. The other way: none left (the form's foot then lies
  under a panel on a screen as short as the form), or the screen's work area where the window
  manager publishes one. Undo: the two numbers in `ase::ui::gopt_one_size`.
* **F-C6. "Written within the last two seconds" (F6).** Built: decided when the file is READ
  (its time against the clock, two seconds or less, or ahead of the clock), and kept with the
  text: a text read young is read again at the next call whatever the clock then says. The
  other way: the clock at the time of the lookup only (a file written twice in one second and
  looked at three seconds later would then give the first text). Undo: the fourth element of
  the cache's entry in `ase::ui::optsheet_netlist_read`.
* **F-C7. F8's sentence.** Asked: `was not read: its first line names no schematic`. Built:
  `The netlist <file> was not read: its first line names no schematic.`, the netlist as the
  subject, and the sentence about this bench's `.options` line kept after it. The other way:
  `The schematic's own text was not read: ...` with the netlist named in brackets. Undo: the
  `if {$nm eq {}}` arm of `ase::ui::gopt_tip_text`.
* **F-C8. F4's mark.** Built: `ase::ui::optsheet_pick` writes the name it inserted into the
  mark the editor already keeps (`was`). The other way: a mark of its own. Undo: its two lines.
* **F-C9. The rows of M3.** With no window manager the rows put the form's foot at the lower
  edge of the screen themselves (a form with no manager opens at the screen's corner, where
  the code as found is in view too); the suite tells "no manager" by the form's corner being
  the place `wm geometry` answers. The other way: rows that run only where `AUDIT_WM=none`.
* **F-C10. Papers.** The issue file: one sentence of its own reworded beside the two the
  ruling names (`Which of two lines the simulator takes was measured ...`). The look card: no
  step changed (none held a changed sentence); one line added under `What this look does not
  show`. The tip of the day: read, not changed.

## Gaps I know of

* The cap of the one size was not exercised: on the fonts of the private display the larger
  page asks for 528 pixels, which both screens (768 and 600 high, less 64) hold. With the
  fonts the reader measured (574 for `All options`) the form at 1024x600 would be 536 high and
  the list shorter; not seen on a screen.
* What the user's Windows X server does with the form was not measured (as before); the form
  no longer grows, so there is nothing left for a window manager to correct.
* The sentence of a load on `Global` takes its extra lines from the foot of that page (the
  empty line under the fields first). A sentence of three lines on a form capped by a short
  screen cuts the last row of fields while it stands; not seen on a screen.
* Section R's netlists carry a time ahead of the clock (the suite's `r_netlist`), so no read
  of that section is answered from the reader's cache any more; `R-* 19` still counts one
  parse (kept against the text), and `R-* 22` reads the cache's two sides by itself.
* T1 reads the tip and the two lines over the fields. The sentences of the list on `All
  options` (its detail line, the deck preview's notes) are issue 1441's and are not read.
* The two tip sentences of an input beside a start-up file are still read by no row with the
  form up (T1 makes them through the tip's proc).
* Not rehearsed with a real mouse.

## Findings

### F-F1 LOW (a paper beside the rulings, not changed): the item's analysis still quotes the words

`doc/claude/code_analysis/ngspice_accuracy_options_2283.md`, under `What today's ask reads`:
the start-up file's figures `are what the tab shows as "a run uses"`. The tab no longer shows
those words. M1 names the form, the look card, the tip of the day and the issue file; this
paper is none of them, so it is said here and left.

### F-F2 LOW (older, met on the way): one of the suites asked for verifies nothing with no display

`test_ase_wheel_over_dropdown_1934` with `--nogui`: `ALL PASS (0 checks)`. Its 9 checks run on
the display arm (green).

### F-F3 LOW (this pass's rows): the first no-window-manager runs read VG2 at the screen's corner

The suite first told "no window manager" by `wm frame`, which Tk answers with its own wrapper
window, manager or not; VG2 then did not move the form and was green on the code as found
(`N2f1/red_nowm1366.txt`, `red_nowm1024.txt`: 22 red). Corrected (the form's corner against
the place `wm geometry` answers) and run again: the `red2_*` and `g2_*` files above, whose
`note:` line says `no window manager holds the form`.

## What the driver must decide

1. F-C5: the margin of the one size (64 pixels high, 16 wide) is my figure.
2. F-C1: on the list any text in braces or quotes is taken for one of the twelve; nothing
   inside is read.
3. F-F1: the analysis paper's sentence: reword it or leave it.

## Join

Files of the item after this pass (all uncommitted in `g14n2`, the driver commits):

* `src/ase.tcl`: `ase::opt_row_refusal` (the fourth argument).
* `src/ase_window.tcl`: `ase::ui::sim_options_dialog` (withdrawn, the line packed, the one
  size, shown), `ase::ui::gopt_one_size` (new), `ase::ui::gopt_said`, `ase::ui::gopt_tip_text`,
  `ase::ui::gopt_default` (comment), `ase::ui::simopt_row_check`, `ase::ui::set_sim_option`
  (its comment, `add` and `row`), `ase::ui::optsheet_netlist_read`, `ase::ui::optsheet_pick`.
* `tests/headless/test_ase_global_options_2283.tcl`: rows `R-* 5`, `15`, `18` turned; `R-* 11d`,
  `20`, `21`, `22`, S21 to S23, T1, VA15, VD7, VG1 to VG5 new; VA4 to VA7, VA9, VA12, VA14 read
  the sentence through `said_line`.
* `doc/claude/issues/2283-*.md`: the paragraph on what the form says of a figure, the example,
  the door's paragraph, four Limits (the list and an expression; the one size; the editor's
  refusals; the reader's cache).
* `doc/claude/left_1915_batch/receipts/R14-N2-fix.md`: the cards L-C5 to L-C14, one Gap of the
  last pass, this section.
* `/home/analog/gbs15/R14/cards/N2_look.md` (outside the tree): one line added.
* Not touched by this pass: `src/startup_quiz_bank.tcl`, `tests/run_regression.tcl`,
  `tests/headless/test_ase_optsheet_1441.tcl`, `tests/headless/test_ase_wheel_over_dropdown_1934.tcl`,
  `doc/claude/code_analysis/ngspice_accuracy_options_2283.md` (the item's, as the last pass
  left them). No registration list changed.

### What I ran, with the verdict lines

Every start through `ok_to_run.sh`, niced, one after another (`N2f1/chainA.sh`, `chainB.sh`,
`chainC.sh`; verdict lines in `N2f1/logs/chain{A,B,C}.verdicts`; the guard waited 9 times, 60
to 120 s each). No `kill`. Private Xvfb throughout, never the user's screen.

| what | verdict |
|---|---|
| the item's suite, `run_suites.sh --nogui` | PASS, 123 checks |
| the same, the display arm (1920x1080, openbox) | PASS, 206 checks |
| the same, `--logdir` | PASS, 215 checks |
| once as the regression starts it (`--nogui --pipe -q --nolog --script`) | rc 0, the whole line `OVERALL: ok (123 checks)` |
| the display arm at `AUDIT_SCREEN=1366x768x24` and at `1024x600x24` (openbox) | PASS, 206 checks each |
| with `AUDIT_WM=none` at 1366x768 and at 1024x600 | 206 of 206 each (`g2_nowm1366.txt`, `g2_nowm1024.txt`) |
| `test_ase_optsheet_1441` | display PASS 105, `--nogui` PASS 72 |
| `test_ase_dialogs` | display PASS 408, `--nogui` PASS 38 |
| `test_ase_window` | display PASS 392, `--nogui` PASS 72 |
| `test_ase_wheel_over_dropdown_1934` | display PASS 9, `--nogui` PASS with 0 checks (F-F2) |
| `test_startup_quiz` | display PASS 821, `--nogui` PASS 736 |
| `test_issue_stamp` | `--nogui` PASS 102, display PASS 102 |
| `test_no_untitled_litter` | `--nogui` PASS 28, display PASS 29 |
| the banner fence `test_registered_banner_1626` | `--nogui` PASS 10, display PASS 10 |
| `test_ase_run_seed` (beside the list: it reads the netlist reader) | `--nogui` PASS 14 |
| `tclsh tests/headless/issue_stamp.tcl` | `ISSUE-STAMP: ok (0 problems)` |
| `tclsh check_lists.tcl /home/analog/g14n2` | `quiz: complete=1 questions=539 dups=`, `stray entries outside the lists: 0` |
| the decks of the 104 committed states against Before | 104 lines, `cmp` with the reader's `N2v/c2/p1_before2/corpus.txt`: the same, byte for byte |
| the look card typed in the user's form at 1366x768 (the reader's probe `r1c2.tcl`, `N2f1/reh/logs/r1f1.txt`, 55 lines) | step 4: the form 937x600, its foot at y 763 of 768, `OK` and `Cancel` in view; step 11: the same size and place with `All options` looked at; step 13: 150 high, the buttons in view; step 13b: the sentence in view above `OK`, the form not grown and not moved |
| after the runs | autosave files in the copy 0; `git status --short` 10 lines, as before the pass |

### The look card

`/home/analog/gbs15/R14/cards/N2_look.md`: no step held a sentence this pass changed (read:
the tip of a start-up file's figure is `not on this card`, and the netlist of its rehearsal
names another schematic, whose sentence is as it was). One line added under `What this look
does not show` (the one size, the neutral sentence, the rows). Rehearsed as typed: the table
above.
