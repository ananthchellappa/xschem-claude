# R8 item R — `Run` with no netlist, a refused run under an older notice, `Delete` again (issue 1984): receipt

Copy `/home/analog/g8r` at `7d7b1da00`, uncommitted. Probes and logs: `/home/analog/gbs15/R8/R/`.
One pass, one hour (2026-12-07, 23:32 to 00:32). Issue number 1984 is used.

## Procs changed or added (full names)

**Pass 3 (2026-12-08, 01:44 to 02:14; the last state, see "Pass 3" at the end):**
`ase::preflight_names_short` (`src/ase.tcl`: one string, and `file`/`files` by the number of
include files); `ase::ui::names_refused_done` (`src/ase_window.tcl`, NEW);
`ase::ui::run_raised` (its name arm notes the sentence in `namesaid(<key>)`);
`ase::ui::repair_apply` and `ase::ui::repair_confirm_ok` (one call each). No argument list
changed. `ase::ui::line_back`, `ase::ui::line_stands`, `ase::ui::nocards_show` are untouched.
Quiz: the `why` and the proof of `ase-run-refused-for-output-name-says-short-sentence`.

**Pass 2 (2026-12-08, 01:00 to 01:50; the last state, see "Pass 2" at the end):**
`ase::preflight_names_short` (`src/ase.tcl`, NEW); `ase::ui::names_refused_why`
(`src/ase_window.tcl`, NEW); `ase::ui::run_raised` (its arm for
`ase::preflight_is_name_refusal`); `ase::ui::status_why` (one condition: a minimized window
holds its size too). No argument list changed. `ase::ui::line_back`, `ase::ui::line_stands`,
`ase::ui::nocards_show` are untouched. Quiz: one entry added, one `why` corrected.

**Pass 1:**

- `ase::run_existing` (`src/ase.tcl`): the raise for a missing netlist calls
  `ase::run_no_netlist_why`. No argument changed.
- `ase::run_no_netlist_why` (`src/ase.tcl`, NEW): the sentence, from the netlist file's path.
- `ase::ui::run_raised` (`src/ase_window.tcl`): its last arm. The three lines it had (Command
  window, `set_status fail`, `ase::ui::repair_after_refusal`) now run only for the refusal
  `ase::preflight_is_name_refusal` knows; every other sentence goes up through
  `ase::ui::door_refused` after `ase::ui::repair_banner $key {}`. No argument changed. The
  arms before it (a run under way, `ase::ui::kept_refusal`, `ase::rundir_write_said`) are as
  they were.
- `ase::ui::rdel_go` (`src/ase_window.tcl`): one line, the call of `ase::ui::rdel_reselect`
  after `ase::ui::rdel_fill`.
- `ase::ui::rdel_reselect` (`src/ase_window.tcl`, NEW).
- NOT changed: `ase::ui::line_back`, `ase::ui::line_stands`, `ase::ui::nocards_show`,
  `ase::ui::door_refused`, `ase::ui::do_run`, `ase::ui::do_run_existing`, `ase::saved_delete`,
  `ase::ui::lbl_rdel_failed`, `ase::netlist`, `ase::with_design_current`.
- `src/startup_quiz_bank.tcl`: three entries after
  `ase-delete-of-saved-result-says-delete-failed`. `tests/run_regression.tcl`: one line in
  `hcases` and one in `dcases`, each before `"headless/test_no_untitled_litter"]`.

## What is built

**"Today", measured first** on the unrepaired Tcl (`share_before/`: `git show HEAD:` of
`ase.tcl` and `ase_window.tcl`, the other files of `src/` linked; run through
`gated_xschem.sh` with `XSCHEM_SHAREDIR`), on a small bench with one block and a stand-in
simulator, in the session window by the menu entries' labels:

| card | Today, as measured | row |
|---|---|---|
| `bar` | `Run`, no netlist: `{Status: Error} red`, no line; then Netlist > `Recreate` leaves `{Status: Error} red` | W1, W1b, W1c |
| `repair` | the notice of the earlier netlist stands (`… The netlist was written, without the cards …`); one level down, autosave off, `Netlist and Run`: `{Status: Error} red` and the line is still that notice; the refusal's sentence once in the Command window | W2, W2b |
| `keep` | `Delete failed: … then press Delete again.`; the selection empty; `Delete` again: `Nothing selected.` | W3, W3b |

All three cards' Today texts hold. The `repair` card left open whether the refused press puts
the notice up again or leaves it standing: it puts it up again (`ase::ui::set_status` takes the
line down and asks `ase::ui::nocards_show`), under the press's own red `Error`.

**The cause, by proc.** `ase::ui::run_raised`'s last arm said a refusal in the Command window,
called `ase::ui::set_status $key fail`, and put nothing over the bar; `set_status` asks
`ase::ui::nocards_show`, which put the notice of the earlier netlist up under the new `Error`.
`ase::ui::rdel_go` fills the list anew (`ase::ui::rdel_fill`), which drops the selection.

**What changed.**

1. `bar`. `ase::run_existing` raises `ase::run_no_netlist_why`'s sentence (the file, why, both
   cures); `ase::ui::run_raised` puts it up through `ase::ui::door_refused` (issue 1933's
   entry, the one the run directory's sentences of issue 1948 use at this very place, so the
   word and the line are noted by `ase::ui::door_note` and lifted by `ase::ui::door_done` /
   `ase::ui::door_back` / `ase::ui::line_back`). As printed:
   `ase: no netlist to run: <run directory>/bench.spice is not there, and Run simulates the netlist on disk without writing one. Press Simulation > Netlist and Run, or Simulation > Netlist > Recreate and then Run.`
2. `repair`. The same arm: the refused press's own sentence stands over the bar, so the notice
   does not (`ase::ui::nocards_show` never takes a refusal's place: unchanged). Decided by
   what is true of the netlist on disk: the netlist there is still the earlier one, byte for
   byte (row W2), still without its cards, so the notice is true and comes back when the
   refusal's sentence is lifted (`ase::ui::line_back` asks the cause again: row W2b, Netlist >
   `Display`), with the word the bar showed before the refusal. The one rule is not changed.
3. Siblings, same cause, cured in the same arm: every other sentence that reached that arm
   (a simulator that cannot be started: row W4; the other refusals of `ase::netlist` and
   `ase::with_design_current`; a raise of the simulator's adapter). The first pass left the
   refusal for output names (`ase::preflight_is_name_refusal`) as it was and said that it
   "has its own offer over the bar": WRONG, it has one only when something can be corrected
   (the second reader's F1). Repaired in the second pass: see "Pass 2", F1.
4. `keep`. `ase::ui::rdel_reselect`: of the names asked, the rows still in the list are
   selected again after the fill, for every kind of failure; a row not asked is not.

**Cures followed by hand, right after the failure** (rows, and `probe_p.tcl`, logs
`probe_p.1366x768.log`, `probe_p.1920x1080.log`):

- `Run`, no netlist, then Netlist > `Recreate`: the bar back to `{Status: Ready} Green` (what
  it showed), no line, the netlist there; `Run` runs (W1). Then `Netlist and Run`: runs, green
  `Ready`, no line (W1b).
- The autosave refusal: `set autosave_backup 1`, `Netlist and Run` again from the block:
  `{Status: Ready} Green`, no line, the run made (`simulation finished (exit 0)`), still in
  the block; the way up shows the bench with its edit, `modified 1` (probe P3, both sizes).
- `Delete failed … press Delete again`: the folder made writable, `Delete` and `OK` with no
  click in the list: `Deleted 1 saved result.` (W3; W3b for one of two).

**States beside the item** (what each did):

- A second session window with a run directory of its own: its `Run` says the sentence over
  ITS bar, naming its file; the first window's word and line untouched (W1c).
- The run key on the sheet, one level down, the autosave off: the same refusal over the bar,
  heard once, the session window in front of the sheet, the window still in the block (P2).
- `Run`, no netlist, with the Delete dialog up: sentence in view, the dialog still there (P5).
- 1366x768 under openbox: the line 74 pixels high, its bottom edge at y=507 of 768, in view
  and wrapped (the rows' `t_why` answers `OUT-OF-VIEW` / `NOT-WRAPPED` otherwise).
- A run directory that cannot be written: the arm of issue 1948 comes first, unchanged
  (`test_ase_run_writes_and_deletes_1968` green on both arms).
- No display: nothing new calls `winfo` unguarded (`ase::ui::rdel_reselect` asks
  `ase::ui::rdel_win` first); C1 runs there.
- `Run Campaign`, `Re-run Point`: they write the netlist themselves
  (`ase::ui::camp_netlist_text` calls `ase::netlist`), so no "no netlist" refusal exists for
  them. Pressed by the second reader (`verify8_R.md`: both write the netlist and run).
- A campaign under way: `ase::ui::camp_busy` answers before `ase::ui::run_raised` is reached
  (pressed by the second reader). `Re-run Point` under way: READ, not pressed by either.

**Rows, each seen red first.** `tests/headless/test_ase_run_says_no_netlist_1984.tcl`: C1 (both
arms), W1 W1b W1c W4 W2 W2b W3 W3b (display). Red: the first cut of the suite was run before
any file of `src/` was changed (`red.disp.verdict.txt`: 7 failed and W2b passed, because the
fixture had not gone down into the block; with the way down made, 8 of 8 failed); W4 and the
last W3b were added later and seen red, with all the others, in the final suite's run against
`share_before/` ("Runs, last state"). W3b's one failing delete is a stand-in for
`ase::saved_rmtree`, as in `test_ase_run_writes_and_deletes_1968`. Green on the repaired tree.

**What changed that nobody asked for** is under "What the driver must decide" (D1 to D4).

## Runs, last state

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] …`; logs in `/home/analog/gbs15/R8/R/`. The
load average of the machine was 20 to 45 throughout.

- **Red, the final suite on the unrepaired Tcl** (`share_before/`):
  `red.final.disp.full.log` `RESULT: 9 FAILED (0 passed)`; without a display
  `red.final.nogui.full.log` `RESULT: 1 FAILED (0 passed)`.
- **The suite, repaired tree** (`mine.last*.out`): display `ALL PASS (9 checks)`; `--nogui`
  `ALL PASS (1 checks)` and one `skip:` line naming W1 W1b W1c W4 W2 W2b W3 W3b; `--logdir`
  `ALL PASS (9 checks)`; display at `AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`
  `ALL PASS (9 checks)`.
- **The family and every registered suite that drives a door touched**, after the last change
  of `src/` (`final.disp.out`, `final.nogui.out`; the list is `wide.txt`, 24 suites):
  - display: 22 of 24 passed; `test_ase_plot_outputs` and
    `test_wave_empty_strip_and_undo_1945` `TIMEOUT (after 200s)`. Both run the real simulator;
    rerun once (COMMON point 22) with `SUITE_TIMEOUT=400` and `set num_threads=2` in the
    `.spiceinit` of a home of my own (`rerun.disp.out`): `ALL PASS (295 checks)` and
    `ALL PASS (70 checks)`, `2/2 runs passed`. The first run of these two was without that
    `.spiceinit` (the runner's own throwaway home): eight threads, my miss.
  - display, by name: `test_ase_run_writes_and_deletes_1968` 30, `test_ase_status_bar_says_it_1948`
    48, `test_ase_saved_results_1705` 92, `test_ase_op_cards_on_edited_bench_1938` 28,
    `test_ase_run_key_1764` 18, `test_edited_sheets_say_it_1950` 33,
    `test_run_says_stale_netlist_1969` 16, `test_ase_core` 696, `test_ase_window` 392,
    `test_ase_preflight` 381, `test_ase_number_readers_1941` 59, `test_ase_simreg_0931` 118,
    `test_ase_netlist_refused_in_edited_block_1937` 25, `test_ase_campaign_while_running_1939`
    22, `test_ase_campaign_form_follows_1940` 44, `test_ase_run_campaign_checks_1932` 25,
    `test_ase_cosim_sentence_and_tran_wrap_1949` 28, `test_ase_run_seed` 14,
    `test_netlist_keeps_selection_1923` 159, `test_walks_leave_window_1916` 212,
    `test_wave_ac_axes` 67 checks, all `ALL PASS`.
  - `--nogui`: `28/28 runs passed` (the 24, and `test_issue_stamp` 102, `test_home_isolation`
    123, `test_startup_quiz` 419, `test_registered_banner_1626` 10 checks).
- **The fences once more, as the last step** after the suite's last edit (a helper of the suite
  only; `fences.last.nogui.out`): `test_issue_stamp` 102, `test_home_isolation` 123,
  `test_startup_quiz` 419, `test_registered_banner_1626` 10, `test_ase_saved_results_1705` 79
  checks, `5/5 runs passed` on `--nogui`; `test_issue_stamp` again after the issue file's last
  edit (`stamp.last.nogui.out`): `ALL PASS`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Gaps I know of

- NOT driven in the user's form (their start line, a copy of their settings, the bandgap bench,
  the real simulator): there was no time for it inside the hour. Everything above is on the
  suite's small bench with a stand-in simulator, at 1920x1080 and 1366x768 under openbox.
- `Run Campaign`, `Re-run Point`, a campaign under way: read in the code, not pressed.
- A read-only sheet, a sheet of a read-only library: not tried (the item reads no sheet).
- The refusal for output names was not pressed after the change; its three lines are the old
  ones, moved under an `if`, and the rows `FX1723*` of `test_ase_window` are green.
- Undo: the item changes nothing on a sheet; not walked.
- An older saved state: no stored or typed value is read differently.
- The second reader should press: a refused run whose sentence is long (several lines) at
  1366x768, for the room the line takes from the panes.

## Findings

### F1 LOW: the sentence of a simulator that is not there is said twice in the Command window

Before this item too (`red.final.disp.full.log` and `green.disp.full.log`, the `say:` line of
W4: told 2 on both). `ase::run_precheck` says it and raises it; `ase::ui::run_raised` says it
again (through `::ase::echo` before, through `ase::ui::door_refused` now). Not cured: beside the
item. Over the status bar it stands once.

### F2 MEDIUM: the notice's record is by sheet, not by netlist file (measured; before this item too)

`ase::op_cards_unsaved_why` keeps the reason per design sheet (issue 1938). The card's rule is
"what is true of the netlist on disk". Two cases the record cannot tell, both measured on the
repaired tree (`probe_f2.tcl`, `probe_f2.log`; nothing of this item is on their path):

- F2a: a second session window on the same bench, whose run directory holds no netlist, shows
  `… The netlist was written, without the cards …` over its status bar at its next change of
  the status.
- F2b: the netlist file removed by hand while the notice stands: at the next change of the
  status the line still says `The netlist was written`.

So "the notice comes back when the netlist on disk is still that one" (D4) is asked of the
sheet's record, not of the file. A cure is a record by netlist file (its path and stamp), set
in `ase::op_cards_capture` and asked in `ase::ui::nocards_show`. NOT built: it changes issue
1938's record under the one rule's proc, which items K and W also pass through, and there was
no time left to run the family after it.

## What the driver must decide

- **D1 (the user's).** The wording of the `Run` sentence is mine: it replaces `ase: no netlist
  artifact: … (run Simulation > Netlist > Recreate first)`. Alternative: the old words with the
  second cure added.
- **D2 (the user's).** Wider than the two cards: EVERY run that started nothing now says its
  sentence over the bar (not only "no netlist" and "refused before any netlist"), and the
  session window comes to the front for it, also from the run key on the sheet
  (`ase::ui::door_refused` calls `ase::ui::status_front`). Alternative: only the two cases, by a
  test of the sentence; the other refusals would stay in the Command window alone.
- **D3 (the user's).** After such a refusal an entry that works (Netlist > `Recreate`,
  `Display`) now puts back what the bar showed before the refused press (issue 1948's rule),
  where `Status: Error` stayed before. Alternative: leave `Error` until the next run.
- **D4 (the user's).** The notice of the earlier netlist comes back when the refusal is lifted
  and that netlist is still on disk. Alternative: it stays down until the next netlist. See F2:
  "still on disk" is asked of the sheet's record, not of the file.
- **For the join.** Items K and W go through the same entries. `ase::ui::run_raised` is the one
  proc of theirs I changed (its last arm only); `ase::ui::do_run` and
  `ase::ui::do_run_existing` are untouched. The background runs of suites were single
  `run_suites.sh` calls, one at a time, started detached so the papers could be written
  meanwhile; nothing else ran in the background.

## Files changed (`git status --short`)

```
 M src/ase.tcl
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1984-ase-l-run-with-no-netlist-says-why-over-the-status-bar-a-refused-run-under-an-older-notice-and-delete-again-after-a-failed-delete.md
?? doc/claude/left_1915_batch/receipts/R8-R-fix.md
?? tests/headless/test_ase_run_says_no_netlist_1984.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item.)

## Pass 2

2026-12-08, 01:00 to 01:50. The second reader's report: `/home/analog/gbs15/driver/verify8_R.md`;
the rulings: `/home/analog/gbs15/R8/rulings8_R.md`. Probes and logs of this pass:
`/home/analog/gbs15/R8/R/` (`p2.*`, `probe_d.*`) and `/home/analog/gbs15/R8/R/uf/` (my copy of
the reader's start-line harness: `start.sh`, `sc/u9.tcl`, `sc/u10.tcl`, `logs/u9a.txt`,
`logs/u10a.txt`, `shots/`).

### What is built

**F1 REPAIR (a run refused for output names): done.** Rows C2 (both arms), W5, W5b.

- `ase::preflight_names_short {scan newer}` makes ONE short sentence from the scan
  (which output, what the netlist on disk does not have, the cure; several outputs: a count
  and the first). `ase::ui::names_refused_why` asks the scan
  (`ase::preflight_session_scan`) and whether the sheet is newer than the netlist
  (`ase::ui::runstale_ask`, then `ase::ui::runsaved_ask`: the session's own record first, the
  files' times second). `ase::ui::run_raised`'s name arm: the offer is worked out
  (`ase::ui::repair_after_refusal`), what the bar showed is noted (`ase::ui::door_note`),
  `ase::ui::set_status $key fail`, the sentence goes up through `ase::ui::door_refused` (with
  `noted` and `keep`: the line, the window to the front), and the offer is put next to the
  status bar again (`ase::ui::repair_banner`), where it stood.
- The older notice is down for it by the one rule, unchanged (row W5: the notice stands, `Run`
  refused: the line is the short sentence; at the start line `logs/u10a.txt` step 2, and step 3:
  Netlist > `Display` works and the notice is back, green `Ready`).
- The long reason is in the Command window ONCE: `ase::preflight_gate` says it line by line,
  and the arm no longer says the joined lines again (rows W5, W5b count the head: 1; at the
  start line `1 refusal head(s)`, 1487 and 687 chars, where the reader counted two).
- Driven at the user's start line (`tb_bandgap`, `ngspice_state1`, a copy of the settings, the
  real simulator at 2 threads, 1366x768 under openbox; `logs/u9a.txt`):
  - a netlist of another circuit on disk, `Run`: `ase: the run was not started: 14 outputs ask
    for something the netlist on disk does not have (the first: '-i(v2)' asks for current 'v2').
    Correct those names in the Outputs pane (Edit… on the row), or press Simulation > Netlist and
    Run if the netlist on disk is not this sheet's. The full reason is in the Command window.`
    3 text lines, lower edge at y=735 of 768, no offer. `Netlist and Run`: runs (16.7 s), green.
  - a real renamed net (label `p1`, `VBG` to `VBG2`, not saved; an output `v(vbg2)`), `Run`:
    `… the output 'v(vbg2)' asks for voltage 'vbg2', which the netlist on disk does not have.
    The sheet is newer than that netlist: press Simulation > Netlist and Run. …` 2 text lines.
    `Netlist and Run`: runs (17.2 s), green.
  - the other way (the output asks for the old `v(vbg)`), `Netlist and Run`: refused after the
    netlist, `… Correct that name in the Outputs pane (Edit… on the row), or press Simulation >
    Netlist and Run if the netlist on disk is not this sheet's. …`; the name corrected, `Run`:
    runs (13.7 s), green.
- WITH a correction to offer, the offer (`Apply Corrections`, its own words and two buttons)
  stands under the sentence, next to the status bar, where it stood. The sentence does not
  speak of it: a first cut ended `A correction is offered below (Apply Corrections).`, which
  would have been false as soon as `Dismiss` was pressed, and was taken out before the last
  runs. The offer itself was NOT produced in a row of mine or at the start line (rows
  `FX1723*` of `test_ase_window` press it and are green: see the runs).
- Papers: the issue file is rewritten for the last state (its section 3; "has its own offer"
  is gone), the receipt's item 3 above is corrected in place.

**F2 KEEP: nothing done.**

**F3 REPAIR, the half this item made visible: done, small.** Row W8. `ase::ui::status_why` held
the window's size only for a window on the screen; one condition more (`wm state` is
`iconic`). Red on this pass's Tcl without that condition (`share_nof3/`): `back with the line
884x554+0+0` against `884x480+0+0`. At the start line (`logs/u9a.txt` step 5): `1047x546+317+162`
before, brought back with the line (86 px, in view), and after Netlist > `Recreate`; the reader
had `1047x632+317+76` and then `1047x546+317+76`. The three procs of the one rule are byte for
byte (see the md5 lines in the runs). The other half (nothing on the screen answers the run key
while the session window is minimized) is NOT built, as ruled: issue file, Open 2.

**F4 REPAIR: three rows, done.**

- W6: a run that FAILED, `Run` with no netlist (the sentence), Netlist > `Recreate`: the red
  `Error` that stands is the failed run's. Red on the Before Tcl: no sentence at the refused
  press.
- W7: the chord typed on the canvas with the schematic window over the session window: the
  sentence, the session window over the sheet, the keyboard still on the sheet. Red on the
  Before Tcl: no sentence, nothing came forward. (`skip:` when the canvas cannot get the
  keyboard.)
- W3c: a failed delete, the cure, `Delete` (deleted), `Delete` once more: `Nothing selected.`,
  no box, nothing removed. Red on the Before Tcl: `Nothing selected.` one press early.

**F5 REPAIR: done.** The quiz question
`ase-refused-run-says-its-own-sentence-not-the-older-notice` says what the product does ("for
as long as the sheet's last netlist was written without its cards"; its proof reads
`ase::op_cards_unsaved_why` too); one question added for F1
(`ase-run-refused-for-output-name-says-short-sentence`, topic `ASE-L Run and the sheet`). The
issue file and this receipt: as above. My F2 of the first pass (the notice by netlist file) is
NOT built, as ruled (item X's).

### Rows, red first

The suite has 16 rows now (C1 C2; W1 W1b W6 W1c W4 W7 W8 W2 W2b W5 W5b W3 W3b W3c). Against the
Before Tcl (`share_before/`, `p2.share_before.disp.full.log`): `RESULT: 16 FAILED (0 passed)`.
Against this pass's Tcl without the F3 condition (`share_nof3/`): W8 red for the window's
size. Two rows of the first pass changed with this pass: the fixture of W2/W2b now makes a good
run first (the bar's green `Ready`), and the sheet's mark is taken off with `xschem set_modify
0` (the first pass wrote `xschem set modified 0`, which does nothing: the sheet stayed marked
through the later rows; no row of the first pass read it).

### Gaps I know of

- The offer WITH corrections (`Apply Corrections` under the short sentence) was not produced by
  me, on the fixture or at the start line: its place next to the status bar is held by rows
  `FX1723*` only. NOT pressed either: `Apply Corrections` and `Dismiss` with the short sentence
  over them. By reading, the sentence stays after both until the next entry that works or
  the next run (after `Apply Corrections` it then names an output that has been rewritten):
  no lift was built for it.
- The refusal for names in include files gets the short form with a count and no name
  (`ase::preflight_names_short`, the `incrows` arm): read, not pressed, no row.
- The start line was driven at 1366x768 only in this pass (not 1920x1080).
- `1920x1080`/`1366x768` for the suite: the display arm's default and one run at
  `AUDIT_SCREEN=1366x768x24` (see the runs).
- In `sc/u9.tcl` my own undo of the rename ran in another window's context, so the bench of the
  SCRATCH workarea ended the probe still marked and an autosave file was left beside the
  scratch cell (removed after; nothing saved, nothing in a tree).

### Findings

#### F1 LOW: when nothing tells the session that the sheet is newer, the first cure named is the correction of the name

With a netlist of another circuit put into the run directory by another hand, the cure is
`Netlist and Run`; the sentence names it second ("or press … if the netlist on disk is not this
sheet's"), after "Correct those names". The ruling's order is kept ("else correct the output's
name"); the tail is mine. The session has a record that could tell this case (the stamp of the
netlist it wrote last, `ase::netlist_facts_slot`): not used, it would be one more sentence.

#### F2 LOW: `xschem set modified 0` does nothing

The engine has `xschem get modified` and no `set` of it (read in `src/scheduler.c`), so the
line does nothing and the sheet's mark stays; `xschem set_modify 0` takes it off. Many suites
write the first form to take the mark off (list them with
`/usr/bin/grep -l 'xschem set modified 0' tests/headless/*.tcl`;
`test_ase_run_writes_and_deletes_1968` and `test_ase_status_bar_says_it_1948` among them).
Whether a row of theirs passes for the wrong reason was not looked into. Not this item's.

### What the driver must decide

(Answered by the closing read and "Pass 3" below: the half is kept and `Netlist and Run` is
named first; `Apply Corrections` now takes the sentence down.)

- The tail of the sentence in F1 (issue file, Open 4): keep "or press Simulation > Netlist and
  Run if the netlist on disk is not this sheet's", or drop it for the ruling's bare "correct
  the name".
- The words "asks for voltage 'vbg2'" take the kind from the run's check (`voltage`,
  `current`); the ruling said "which output, what the netlist on disk does not have".
- F3's other half and my first-pass F2 are cards / item X, as ruled.

### Runs, last state of pass 2

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] …`, one suite at a time (the batches detached
as single runner calls, as in pass 1); logs in `/home/analog/gbs15/R8/R/`. Load average 14 to
20. `SUITE_TIMEOUT=400` and a home of my own with `set num_threads=2` for the batches; nothing
timed out.

- **The suite on the Before Tcl** (`share_before/`): display `RESULT: 16 FAILED (0 passed)`
  (`p2.share_before.disp.full.log`), without a display `RESULT: 2 FAILED (0 passed)`
  (`p2.share_before.nogui.full.log`).
- **The suite, last state** (`p2.mine.last*.out`): display `ALL PASS (16 checks)`; `--nogui`
  `ALL PASS (2 checks)` and one `skip:` line naming the fourteen W rows; `--logdir`
  `ALL PASS (16 checks)`; display at `AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`
  `ALL PASS (16 checks)`.
- **The family, every suite that reads the line over the bar, the offer or the window's size,
  and the reader's fences** (`p2.list.txt`; run before the offer's clause was taken out of the
  sentence, a change of `ase::preflight_names_short` and its two callers only):
  - display (`p2.family.disp.out`), `23/23 runs passed`: `test_ase_run_says_no_netlist_1984`
    16, `test_ase_status_bar_says_it_1948` 48, `test_ase_op_cards_on_edited_bench_1938` 28,
    `test_ase_run_writes_and_deletes_1968` 30, `test_ase_run_key_1764` 18, `test_ase_window`
    392, `test_ase_preflight` 381, `test_ase_recreate_own_window_1933` 10,
    `test_ase_number_readers_1941` 59, `test_ase_campaign_form_follows_1940` 44,
    `test_ase_campaign_says_why_1947` 17, `test_ase_campaign_stop_and_front_1946` 38,
    `test_ase_campaign_stop_entries_1965` 30, `test_ase_campaign_while_running_1939` 22,
    `test_ase_cosim_sentence_and_tran_wrap_1949` 28, `test_ase_run_campaign_checks_1932` 25,
    `test_ase_stopped_run_and_exit_1964` 20, `test_notice_in_log_and_status_field_1970` 11,
    `test_ase_way_home_is_asked_1957` 29, `test_edited_sheets_say_it_1950` 33,
    `test_run_says_stale_netlist_1969` 16, `test_ase_core` 696, `test_ase_saved_results_1705`
    92 checks.
  - `--nogui` (`p2.family.nogui.out`), `27/27 runs passed`: the same 23, and `test_issue_stamp`
    102, `test_home_isolation` 123, `test_startup_quiz` 420, `test_registered_banner_1626` 10
    checks.
- **After the last change of `src/`, as the last step** (`p2.last.disp.out`,
  `p2.last.nogui.out`): display `7/7 runs passed` (`test_ase_window` 392, `test_ase_preflight`
  381, `test_ase_status_bar_says_it_1948` 48, `test_ase_recreate_own_window_1933` 10,
  `test_ase_run_key_1764` 18, `test_ase_op_cards_on_edited_bench_1938` 28,
  `test_ase_run_writes_and_deletes_1968` 30); `--nogui` `8/8 runs passed` (`test_ase_core` 696,
  `test_ase_preflight` 381, `test_ase_window` 72, `test_issue_stamp` 102, `test_home_isolation`
  123, `test_startup_quiz` 420, `test_registered_banner_1626` 10,
  `test_ase_saved_results_1705` 79), the issue file and the quiz bank in their last state.
- **The one rule**: the text of `ase::ui::line_back`, `ase::ui::line_stands` and
  `ase::ui::nocards_show` against `git show HEAD:src/ase_window.tcl`, by md5 of each proc's
  text: the same, all three.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- **The start line** (`uf/start.sh`, 1366x768, the real simulator at 2 threads): `uf/logs/u9a.txt`
  (the name refusal three ways; the minimized window) and `uf/logs/u10a.txt` (under the notice;
  the notice back after Netlist > `Display`); pictures in `uf/shots/`.

`git status --short` is the list under "Files changed" above, unchanged in its entries.

## Pass 3

2026-12-08, 01:44 to 02:14. The reader's closing read: section `## Closing read of pass 2` of
`/home/analog/gbs15/driver/verify8_R.md` (C1, C2, C3); the driver's points for this pass are
in its message (C2 repair with one row, `Dismiss` and the include-file names folded in; C1
repair, one string, one row; kept: the second half of the sentence, not naming `Apply
Corrections` in it, three lines in view at both sizes). Logs of this pass:
`/home/analog/gbs15/R8/R/p3.*` and `/home/analog/gbs15/R8/R/uf/logs/v3p3.txt`, `u11a.txt`.
The second pass's Tcl is kept as a share directory (`share_p2/`) and its diff as `pass2.diff`.

### What is built

**C2 REPAIR: done.** Row W9. `ase::ui::run_raised`'s name arm keeps the sentence it put up in
`namesaid(<key>)`. `ase::ui::names_refused_done` lifts it the door's own way
(`ase::ui::door_own_done`: only while that sentence is the one that stands; the bar shows again
what it showed before the refused press; the notices are asked by the one rule). It is called
by `ase::ui::repair_apply` when `ase::preflight_fix_session` rewrote something, and at the end
of the include files' path, `ase::ui::repair_confirm_ok`. `Dismiss` does not come there: the
sentence stays, as the reader kept it. Row W9, on a bench with one block: an output asks for a
net inside the block, the block is renamed and netlisted: the sentence and, under it and next
to the status bar, the offer (`… it looks renamed 'xb'. Apply Corrections rewrites 1 output
row …`), the long reason's head once; `Dismiss`: the offer goes, the sentence stays; pressed
again, `Apply Corrections`: the output reads `v(xb.MID)`, the offer AND the sentence are gone,
`Status: Ready`; `Run` runs. Then a name in an include file (`.nodeset v(x1.MID)=0.5`): the
sentence for the file, `Apply Corrections` asks, `OK`: the file reads `.nodeset v(xb.MID)=0.5`,
the sentence gone, `Status: Ready`; `Run` runs. Red on the second pass's Tcl: after `Apply
Corrections` `{Status: Error} #f2f2f2` with the sentence standing (the reader's finding, on
the fixture). At the start line (`uf/logs/v3p3.txt`, my copy of the reader's `sc/v3.tcl`, step
E): after `APPLY CORRECTIONS pressed` `Status: Ready`, no line, no offer; `Dismiss`: the
sentence stays; again and `Apply Corrections`: `Ready`, no line.

**C1 REPAIR, one string: done.** Rows C2, W5, W5c. When the session does not know the sheet to
be newer the sentence now reads `… Press Simulation > Netlist and Run if the sheet changed
since that netlist or the netlist is not this sheet's; else correct that name in the Outputs
pane (Edit… on the row). The full reason is in the Command window.`: `Netlist and Run` FIRST,
both of its cases kept (the second half the reader kept is its second case), the correction of
the name second. The `newer` form is as it was. Row W5c is the reader's steps (a net renamed
and netlisted while not saved, the name put back, `Run`): that sentence, and `Netlist and Run`
then runs to the green `Ready`; red on the second pass's Tcl for the order. The string was
chosen by measurement in the user's fonts and window width (`uf/sc/u11.tcl`, `uf/logs/u11a.txt`:
DejaVu Sans 12, wrap 1033 px): with the longest heads met (`15 outputs …`, `9 outputs … 'v(x1.adj2)'
…`) it takes 3 lines (356 to 363 chars); the reader's example wording (`… if the sheet was
changed after that netlist was written (or the netlist is not this sheet's); otherwise …`) took
4. At the start line (`v3p3.txt`): steps A, B and E, each `3 text lines`, lower edge 763 of
768; step B's last `Run` is C1's case.

**C3: done with the two above.** The row W9 has the offer under the sentence, `Dismiss`,
`Apply Corrections` and the names of an include file. The include form says `in the include
file` for one file and `in the include files` for several (row C2, both). The issue file's
section 3 says what `Apply Corrections` and `Dismiss` do to the sentence.

**Kept, nothing done:** the second half of the sentence (now the second case of the first
half), no word of `Apply Corrections` in the sentence, three lines.

### Rows, red first

18 rows (C1 C2; W1 W1b W6 W1c W4 W7 W8 W2 W2b W5 W5b W5c W9 W3 W3b W3c). Against the second
pass's Tcl (`share_p2/`, `p3.share_p2.disp.full.log`): C2, W5 (the words), W5c (the order), W9
(the sentence after `Apply Corrections`) red, the other 14 green. Against the Before Tcl
(`share_before/`, `p3.share_before.disp.full.log`): `RESULT: 18 FAILED (0 passed)`. The
block of the suite's fixture got an inner net (`MID`, a second resistor) for W9.

### Gaps I know of

- After `Apply Corrections` the word comes back on the resting colour (`{Status: Ready}
  #f2f2f2` on the fixture and at the start line), not on the green of the last good run: the
  lift puts the green back and the bench's write that follows (`ase::ui::populate`) takes the
  colour off, as after every write of the bench. Issue file, Open 4.
- The start line was driven at 1366x768 only in this pass; the window's width is the same at
  1920x1080 by the reader's figures (`1047x546`), so the three lines are measured for both
  only through that.
- `Apply Corrections` for an include file at the start line: not driven (row W9 only).
- `Cancel` of the include files' question: read, not pressed (nothing is lifted there; the
  offer and the sentence stay).
- Step F of the reader's probe (a plain missing node is a caution) starts the simulator; my
  copy of it ran one simulation at 2 threads; its step G after that is not a measure of F3.

### Findings

None new in the product. The first pass's F1 (the simulator's sentence twice in the Command
window) and the second pass's F2 (`xschem set modified 0` does nothing) stand as filed.

### What the driver must decide

- The words of C1's string are mine (measured to three lines): `Press Simulation > Netlist and
  Run if the sheet changed since that netlist or the netlist is not this sheet's; else correct
  that name in the Outputs pane (Edit… on the row).`
- Nothing else.

### Runs, last state of pass 3

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
tests/headless/run_suites.sh [--nogui|--logdir] …`, one suite at a time (the batch detached as
a single runner call per arm); logs in `/home/analog/gbs15/R8/R/`. Nothing timed out.

- **The suite on the Before Tcl** (`share_before/`): display `RESULT: 18 FAILED (0 passed)`
  (`p3.share_before.disp.full.log`). **On the second pass's Tcl** (`share_p2/`): 4 red (C2, W5,
  W5c, W9), 14 green (`p3.share_p2.disp.full.log`).
- **The suite, last state**: display `ALL PASS (18 checks)` (`p3.last.disp.out`); `--nogui`
  `ALL PASS (2 checks)` and one `skip:` line naming the W rows (`p3.last.nogui.out`);
  `--logdir` `ALL PASS (18 checks)` (`p3.mine--logdir.out`); display at
  `AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox` `ALL PASS (18 checks)` (`p3.mine.1366.out`).
- **Display arm, after the last change of `src/ase.tcl` and `src/ase_window.tcl`**
  (`p3.last.disp.out`), `5/5 runs passed`: the suite 18, `test_ase_window` 392 (the rows
  `FX1723*` of the offer and its press among them), `test_ase_status_bar_says_it_1948` 48,
  `test_ase_recreate_own_window_1933` 10, `test_ase_preflight` 381 checks.
- **`--nogui`** (`p3.last.nogui.out`): the suite 2, `test_issue_stamp` 102,
  `test_home_isolation` 123, `test_registered_banner_1626` 10, `test_ase_saved_results_1705`
  79, `test_ase_preflight` 381, `test_ase_window` 72, `test_ase_core` 696 checks, all
  `ALL PASS`; `test_startup_quiz` RED in that run, `1 FAILED (419 passed)`: row A9, the
  explanation of `ase-run-refused-for-output-name-says-short-sentence` was 545 characters
  against a budget of 420 (my text of this pass). Shortened to 407; then
  (`p3.quiz.nogui.out`) `test_startup_quiz` `ALL PASS (420 checks)` and `test_issue_stamp`
  `ALL PASS (102 checks)`, `2/2 runs passed`. Only the quiz bank's text changed after the
  runs above.
- **The one rule**: `ase::ui::line_back`, `ase::ui::line_stands`, `ase::ui::nocards_show`
  against `git show HEAD:src/ase_window.tcl`, md5 of each proc's text: the same, all three.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- **The start line**, 1366x768, no simulator run but the one of the probe's step F:
  `uf/logs/v3p3.txt` (steps A, B, E as above), `uf/logs/u11a.txt` (the lines the candidate
  strings take).

`git status --short`: the entries under "Files changed" above, unchanged.
