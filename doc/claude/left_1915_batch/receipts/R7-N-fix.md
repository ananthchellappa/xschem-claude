# R7-N: `Run` says when the netlist is older than the saved sheet and names a block edited in another tab (1969); a notice is said in the Simulation Log too, and refusals of the schematic window's keys and entries are said in its status line too (1970)

Seventh round of the batch `doc/claude/left_1915_batch/`, item N, 7 December 2026. Two passes:
the first cut (17:18 to 18:08) and repair pass 2 after the second reader
(`/home/analog/gbs15/driver/verify7_N.md`; 18:36 to 18:57 by the clock of the machine). Copy
`/home/analog/g7n` at `ec5d5d852`, nothing committed, Tcl only (no C function, no rebuild).
Probes and logs: `/home/analog/gbs15/R7/N/` (`runs/`, `reh/`). This receipt describes the
last state.

**Verdict: done in part.** Issue 1969 is whole by the ruling. Issue 1970: the log part is
whole; the status line is built for the doors the ruling names (the table in the issue
file), and of those only the OP Analyzer's entry and key are driven by pressing the door;
see "What is left".

## CLOSING PASS 3 (19:15 to 19:24): four points cured, two written down

The second reader's closing read (`/home/analog/gbs15/driver/verify7_N.md`, "Closing read of
pass 2") said "commit", with points left. This pass cures four of them, each with the
smallest change, and changes nothing else.

**The procs changed in this pass:** `ase::run_stale_saved_why`, `ase::sheet_mark_event`,
`ase::sheet_slot_event` (`src/ase.tcl`); `rdw::_ciw`, `rdw::pick_start`, `rdw::pick_click`,
`rdw::pick_end` (`src/rdw.tcl`). **Added:** `ase::sheet_bak`, the array `ase::sheet_nl`
(`src/ase.tcl`); `rdw::_field_down`, the variable `rdw::fieldsaid` (`src/rdw.tcl`).

1. **P2, done.** Edit, netlist, edit AGAIN, File > Save, `Run` now says the line. The editor
   gives no event for a second edit, but every edit rewrites the sheet's autosave file
   (set_modify()), and at a save the mark goes off before that file is removed
   (save_schematic()): `ase::sheet_slot_event` notes the autosave file's stamp at the netlist
   (`ase::sheet_bak`), `ase::sheet_mark_event` notes it at the save, and
   `ase::run_stale_saved_why` says the line for a bench marked at its netlist when the two
   differ. H1 (no edit between) stays silent: rows S5 and W5 hold it. Row S7 (display arm;
   on `--nogui` it prints `skip:`, since the engine sends its event at a save only with a
   display). Limit: with the autosave off there is no such file, and nothing is said.
2. **P1, done.** The record is kept per netlist file (`sheet_nl(<file>)`: the design, the
   file's stamp, the bench's mark and autosave stamp at the netlist, the count of netlists
   then); a save counts for a netlist when it came at or after that netlist's count. The
   program's one slot is no longer asked by `ase::run_stale_saved_why`. Row W6: two session
   windows on one bench (two run directories), edit, Recreate in window 1, Recreate in
   window 2, File > Save, `Run` in window 1: it runs, no line, and window 1's netlist is
   what a new Recreate writes.
3. **P4, done.** The pick mode's three short forms are `Click a device; ESC ends (Results
   window)`, `Click a device body or press ESC (no device there)`, `Press ESC: a click
   cannot be resolved in this build`; `rdw::pick_end` takes the pick mode's line down when it
   still stands (`rdw::_field_down`). Row F6: the first form needs no more than 411 px in the
   status line's font, and after `rdw::pick_end` the status line no longer reads it and
   nothing is held. The 411 px are the reader's measurement of the user's window; the row
   measures the text, it does not narrow the window. The other two forms were not driven.
4. **P6, done.** With more than eight other files the line over the bar says `(and N more:
   the Command window names 8 of them)`. Not driven with nine files (the reader's Q11 has
   twelve).
5. **P3 and P5: written down, not repaired** (issue 1969, Limits: netlist, edit, `u` back,
   File > Save, `Run` says the line over a netlist that equals a new one; issue 1970,
   Limits: after a File > Save during a run the end of the log repeats the line in the
   present tense, and a reopened log shows it after the cure).

**Red first:** the pass-2 Tcl rebuilt as a share folder (`/home/analog/gbs15/R7/N/p2_share`:
the first cut's files with the `src/` part of `/home/analog/gbs15/R7/pass_N2.diff` applied):
`test_run_says_stale_netlist_1969`: `RESULT: 2 FAILED (14 passed)`, red S7 and W6;
`test_notice_in_log_and_status_field_1970`: `RESULT: 1 FAILED (10 passed)`, red F6
(`runs/red3_p2_<suite>.out`). On the last state: 16 and 11 checks pass on a display.

**What ran, the last step of this pass** (`/home/analog/gbs15/R7/N/last5.sh`, one suite at a
time):

```text
    nogui rc=0 test_run_says_stale_netlist_1969 PASS | test_run_says_stale_netlist_1969 run 1/1 RESULT: ALL PASS (7 checks)
    nogui rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (3 checks)
    nogui rc=0 test_startup_quiz PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (383 checks)
    nogui rc=0 test_rdw_help PASS | test_rdw_help run 1/1 RESULT: ALL PASS (4 checks)
    nogui rc=0 test_rdw_keys_1245 
    nogui rc=0 test_ase_core PASS | test_ase_core run 1/1 RESULT: ALL PASS (696 checks)
    nogui rc=0 test_ase_window PASS | test_ase_window run 1/1 RESULT: ALL PASS (72 checks)
    nogui rc=0 test_issue_stamp PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    nogui rc=0 test_home_isolation PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
    nogui rc=0 test_ase_saved_results_1705 PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)
    nogui rc=0 test_registered_banner_1626 PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
    DONE nogui 19:21:28
    disp rc=0 test_run_says_stale_netlist_1969 PASS | test_run_says_stale_netlist_1969 run 1/1 RESULT: ALL PASS (16 checks)
    disp rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (11 checks)
    disp rc=0 test_startup_quiz PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (468 checks)
    disp rc=0 test_rdw_help PASS | test_rdw_help run 1/1 RESULT: ALL PASS (7 checks)
    disp rc=0 test_rdw_keys_1245 PASS | test_rdw_keys_1245 run 1/1 RESULT: ALL PASS (106 checks)
    disp rc=0 test_ase_core PASS | test_ase_core run 1/1 RESULT: ALL PASS (696 checks)
    disp rc=0 test_ase_window PASS | test_ase_window run 1/1 RESULT: ALL PASS (392 checks)
    disp rc=0 test_issue_stamp PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    disp rc=0 test_home_isolation PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
    disp rc=0 test_ase_saved_results_1705 PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (92 checks)
    disp rc=0 test_registered_banner_1626 PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
    disp rc=0 test_edited_sheets_say_it_1950 PASS | test_edited_sheets_say_it_1950 run 1/1 RESULT: ALL PASS (33 checks)
    DONE disp 19:24:08
    logdir rc=0 test_run_says_stale_netlist_1969 PASS | test_run_says_stale_netlist_1969 run 1/1 RESULT: ALL PASS (16 checks)
    logdir rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (11 checks)
    DONE logdir 19:24:14
    ALLDONE
```

`test_rdw_keys_1245` skips itself on `--nogui` (the line with no verdict) and passes on the display arm.
`tclsh tests/headless/issue_stamp.tcl` after the last edit of an issue file: `ISSUE-STAMP: ok (0 problems)`.
No source file, suite or issue file was changed after this step began. The full regression was not run.

Statements further down that this pass made stale are corrected in place; where a section
still says "the slot", read "the record of that netlist file".

## The procs changed or added IN REPAIR PASS 2 (full names)

Changed in this pass:

- `ase::run_stale_saved_why` (`src/ase.tcl`): rewritten on the session's record; a third,
  optional argument `full`.
- `ase::ui::runsaved_ask` (`src/ase_window.tcl`): a second, optional argument `full`.
- `ase::ui::do_run_existing`: the Command window is told the `full` form of sentence 4.
- `ase::ui::log_notice`: a second, optional argument (`start` or `end`); the lines of the
  start stay, the end adds.
- `ase::ui::run_started`, `ase::ui::run_finished`: the one line of the first cut now passes
  `start` / `end`.
- `ase::ui::show_log`: two lines, `catch {ase::ui::log_notice_again ...}` after each fill.
- `rdw::_ciw` (`src/rdw.tcl`): a second, optional argument (the short form); `rdw::key`,
  `rdw::pick_start` and `rdw::pick_click` give one at their five calls of it.
- `alt2_toggle_view` (`src/alt2_toggle_view.tcl`): two calls of `xschem::field_say`.
- `make_symbol_dialog` (`src/xschem.tcl`): one call of `xschem::field_say`.
- `opaw::open_on`, `opaw::apply_text` (`src/opa_window.tcl`): give `opaw::say` a short form.

Added in this pass:

- `ase::sheet_trace_cmd`, `ase::sheet_watch`, `ase::sheet_mark_event`, `ase::sheet_slot_event`,
  the variables `ase::sheet_pend`, `ase::sheet_saved`, `ase::sheet_gen`, `ase::sheet_cleared`,
  and a write trace on the variable `ase::netlist_facts_slot` (`src/ase.tcl`).
- `ase::ui::log_notice_put`, `ase::ui::log_notice_again`, the array `ase::ui::lognote`
  (`src/ase_window.tcl`).

## Every proc changed or added by the item (both passes)

Changed: `ase::ui::runstale_ask`, `ase::ui::runstale_why`, `ase::ui::do_run_existing`,
`ase::ui::run_started`, `ase::ui::run_finished`, `ase::ui::show_log` (`src/ase_window.tcl`);
`opaw::say`, `opaw::key`, `opaw::open_on`, `opaw::apply_text` (`src/opa_window.tcl`);
`rdw::_ciw`, `rdw::key`, `rdw::pick_start`, `rdw::pick_click` (`src/rdw.tcl`);
`alt2_toggle_view` (`src/alt2_toggle_view.tcl`); `make_symbol_dialog` (`src/xschem.tcl`).

Added: `ase::netlist_sheets`, `ase::run_elsewhere_why`, `ase::run_stale_saved_why`,
`ase::sheet_trace_cmd`, `ase::sheet_watch`, `ase::sheet_mark_event`, `ase::sheet_slot_event`
(`src/ase.tcl`); `ase::ui::runsaved_ask`, the array `ase::ui::runsaved`,
`ase::ui::lbl_log_notice`, `ase::ui::log_notice`, `ase::ui::log_notice_put`,
`ase::ui::log_notice_again`, the array `ase::ui::lognote` (`src/ase_window.tcl`);
`xschem::field_say` (`src/ciw.tcl`).

Not touched: `ase::ui::nocards_show`, `ase::ui::line_back`, `ase::ui::line_stands` (the ONE
rule of the status bar), `ase::netlist_in_place`, `ase::facts_capture`,
`ase::edited_elsewhere_say`, `xschem::notify`, `ciw_echo`. No existing proc lost an
argument; the three that gained an optional one (`opaw::say`, `rdw::_ciw`,
`ase::ui::log_notice`) have no stand-in in `tests/` (grep).

## Repair pass 2, point by point

**1. H1 (HIGH), ruled: the session's record decides.** `ase::run_stale_saved_why` no longer
trusts the time of the design's own file where this session wrote the netlist.

- The record: `ase::sheet_slot_event` (a write trace on `netlist_facts_slot`, which
  `ase::facts_capture` empties and fills at every netlist ASE-L writes) counts the session's
  netlists (`sheet_gen`), puts an execution trace on `set_tab_names` (the engine's event at
  every change of a sheet's mark) and notes the sheets that hold unsaved edits at that
  moment. `ase::sheet_mark_event` notes the stamp of a sheet's file while a window holds it
  with unsaved edits (`sheet_pend`) and, when that window's mark goes off again AND the
  file's stamp has changed, records a save of this session under the netlist count
  (`sheet_saved`). Edits dropped leave the file as it was and are no save.
- The rule, where the netlist `Run` simulates is the one this session recorded (same design,
  same file, same stamp; since the closing pass the record is kept per netlist file): a block or symbol saved by this session after it: said; the bench's own
  sheet: said only with `schmod` 0 at the netlist (no unsaved edit then) AND a save of this
  session since; a bench marked when its netlist was written: NOT said (H1); a bench's file
  changed by another program: not said.
- With no record (the slot is not of this netlist), and for a block's or symbol's file that
  changed with no save of this session: the times, in the words of a time comparison (M3):
  `ase: the netlist is older than the file of the sheet 'tb.sch': that file changed on disk
  after the netlist was written, and Run simulates the netlist as it was written. Netlist
  and Run takes the file in as it is now.` Same second, a time later than the clock, a
  netlist that does not name the design: nothing, as in the first cut.
- Rows: S5 and W5 (H1's steps: the bench edited, the netlist, File > Save in a later second,
  `Run`: nothing; the file IS newer than the netlist; `Run` goes ahead), S1, S6, W1, W3 (the
  session branch: said; no file's time is set in them), S2 (the time branch: the words, and
  the silences). In the user's form at 1366x768 with the real simulator and a real File >
  Save on a scratch copy of the workarea (`reh/start2.sh`, the second reader's own probe
  `Nv/reh/n6.tcl`, log `reh/logs/h1_1366.txt`): S3, the card's steps: `ase: the netlist is
  older than the saved sheet 'tb_bandgap.sch': that sheet was edited and saved after the
  netlist was written, ...`, two text lines, the deck that ran holds `V4`; S5 and S6, H1's
  steps (`u`, `Netlist and Run`, File > Save 13 s after the netlist, `Run`): `Status:
  Ready`, no line, the deck and the saved sheet both hold `V4`.
- The sibling the reader names (a netlist ASE-L writes from inside a block with the bench
  edited above, then a save of the bench): by the code it is H1's case, since
  `ase::facts_capture` reads the bench's mark with the window on the bench (`schmod` 1):
  nothing said. NOT driven.

**2. M2: the one changed last is named; the Command window lists the others.** The files are
sorted by time, newest first. The line over the bar: `... 'blk.sym' (and 2 more, named in
the Command window): ...`; the Command window's sentence (`full`) ends `Also newer than the
netlist: 'blk.sch', 'tb.sch'.`, up to eight names, then `(and N more)`. Row S3. The count
above eight was not driven.

**3. L5, the papers of issue 1969:** "Where it is not said" has H1's case; "How long it
stands" says that the schematic window's own `Netlist` entry does not take the line down
(another file), from the reader's measurement.

**4. M1: the lines of the start stay; the end adds.** `ase::ui::log_notice $key start` writes
the notice as the log's first lines and remembers it (`lognote(<key>)`); `... end` leaves
them and says at the END what the run was started with, plus every sentence that stands
then and was not among them. Row L5: File > Save during the run: the bar's line goes, the
log keeps its first lines, and after the run's own end the log ends with the sentence the
run was started with, while the bar is empty and the netlist that ran holds `V1`.

**5. L2: the log window closed and opened again** (Simulation > `Log`): `ase::ui::show_log`
asks `ase::ui::log_notice_again` after each fill. During the run (the run's id is the
remembered one): the first lines again. After it: first and last lines, when the log file
the window is filled from is not newer than the run's end. Row L4, both. It shows the run's
record also when the bar's line has gone since: more than the ruling's "while the bar's line
still stands" (decision 9).

**6. M4, ruled: the other doors.** Done through `xschem::field_say`, each with a short form
(the table is in issue 1970): the OP Analyzer's notes at its opening and its `Apply to
sheet`; the five sentences of the Results window's keys; the toggle of the view (no such
view; an untitled sheet); make symbol on a sheet with no file. Rows: F1 and F2 invoke the
entry `OP Analyzer` of the menu bar; F4 presses key 7 on the sheet (the keyboard given to
the sheet first; key 7 is a key of the Cadence profile, so the suite reads the profile's
own binding line out of `src/cadence_style_rc` when the session has none); F5 calls the
procs of three more doors (`rdw::key annotation` with two objects selected,
`alt2_toggle_view` on a cell with no symbol view, `make_symbol_dialog` with no file) and
reads the Command window's count and the status line. **NOT driven at all** (read from the
code): the OP Analyzer's notes and `Apply to sheet` (they need its window and a simulator of
its own), the Results window's object that is no device and the three sentences of its
pick mode, the toggle on an untitled sheet. **Not pressed as a key or entry**: the Results
window key, Alt+2, make symbol (F5 calls their procs).

**7. L1, L3, the second session window:** in the Open lists (1970 Open 2; 1969 Open 1 and
2), as the reader measured them. Not repaired.

## What the first cut built and is unchanged

- `ase::run_elsewhere_why` and its place in `ase::ui::runstale_ask` (a block edited in
  another tab), rows E1, E2, W4.
- `xschem::field_say` and the OP Analyzer's two refusals.
- The head line of the notice in the log and its tag (`asenote`, wrapped by words).
- The order at `Run`: block on the way, block in another tab, bench edited, netlist older
  than a saved sheet; only a `Run` puts the last one up (`runsaved(<key>)`).

## Rows, and how each was seen red

Three codes, the same binary, a private display: the unrepaired Tcl
(`/home/analog/gbs15/R7/N/base_share2`: `git show HEAD:src/<file>` for the seven Tcl files
changed), the first cut (`fc_share`: the unrepaired files with the second reader's diffs of
my first hand-back applied, `Nv/diff_ase.txt`, `diff_asew.txt`, `diff_ciw_opa.txt`), and the
last state. Outputs `runs/red2_<share>_<suite>.out`.

`test_run_says_stale_netlist_1969`:

- on the first cut: `RESULT: 9 FAILED (5 passed)`: red S1, S5, S6, S2, S3, S4, W1, W5, W3;
  green F0, E1, E2, W2, W4. S5 and W5 are H1 (the first cut says the line there).
- on the unrepaired Tcl: `RESULT: 11 FAILED (3 passed)`: green F0, W2, W5 (before the item
  nothing was said in H1's steps, which is what W5 asks for).

`test_notice_in_log_and_status_field_1970`:

- on the first cut: `RESULT: 4 FAILED (6 passed)`: red F5, L2, L5, L4; green F1 to F4, L1, L3.
- on the unrepaired Tcl: `RESULT: 7 FAILED (3 passed)`: green F3, L1, L3.

On the arm with no display the engine sends no event at a change of a sheet's mark, so rows
S1, S5, S6 and S4 give the event by hand there (`ase::sheet_mark_event`, at the two moments
the engine would); on the display arm the engine sends it.

Suite traps met: setting a sheet file's time AFTER the editor has it open makes File > Save
ask a question (the suite hung for its 200 s): the suites set times before a sheet is
opened, or on sheets nobody saves after. A tab is closed from inside it. A row that counts
every line the Command window was told sees the engine's own mirror of a logged step with
the action log on (F4 counts the OP Analyzer's lines).

## What I ran, with the verdict lines

Every suite one at a time through `tests/headless/run_suites.sh` (`/home/analog/gbs15/R7/N/fam.sh`:
`nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private AUDIT_SCREEN=1920x1080x24`), `nogui` = `--nogui`,
`disp` = the display arm on a private Xvfb with openbox, `logdir` = `--logdir` (the action log on).
The outputs are `/home/analog/gbs15/R7/N/runs/fam_<arm>_<suite>.out`.

**The last step of repair pass 2** (`/home/analog/gbs15/R7/N/last3.sh`; both new suites, the family, the
suites of every file touched and the fences, on both arms; the three suites that count the Command
window's lines with `--logdir`):

```text
    nogui rc=0 test_run_says_stale_netlist_1969 PASS | test_run_says_stale_netlist_1969 run 1/1 RESULT: ALL PASS (7 checks)
    nogui rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (3 checks)
    nogui rc=0 test_issue_stamp PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    nogui rc=0 test_home_isolation PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
    nogui rc=1 test_startup_quiz FAIL | test_startup_quiz run 1/1 RESULT: 1 FAILED (382 passed)
    nogui rc=0 test_ase_saved_results_1705 PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)
    nogui rc=0 test_registered_banner_1626 PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
    nogui rc=0 test_edited_sheets_say_it_1950 PASS | test_edited_sheets_say_it_1950 run 1/1 RESULT: ALL PASS (12 checks)
    nogui rc=0 test_ase_netlist_in_block_unsaved_1935 PASS | test_ase_netlist_in_block_unsaved_1935 run 1/1 RESULT: ALL PASS (29 checks)
    nogui rc=0 test_ase_netlist_refused_in_edited_block_1937 PASS | test_ase_netlist_refused_in_edited_block_1937 run 1/1 RESULT: ALL PASS (22 checks)
    nogui rc=0 test_ase_op_cards_on_edited_bench_1938 PASS | test_ase_op_cards_on_edited_bench_1938 run 1/1 RESULT: ALL PASS (26 checks)
    nogui rc=0 test_ase_cosim_sentence_and_tran_wrap_1949 PASS | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1 RESULT: ALL PASS (8 checks)
    nogui rc=0 test_ase_status_bar_says_it_1948 PASS | test_ase_status_bar_says_it_1948 run 1/1 RESULT: ALL PASS (8 checks)
    nogui rc=0 test_ase_run_key_1764 PASS | test_ase_run_key_1764 run 1/1 RESULT: ALL PASS (4 checks)
    nogui rc=0 test_ase_core PASS | test_ase_core run 1/1 RESULT: ALL PASS (696 checks)
    nogui rc=0 test_ase_window PASS | test_ase_window run 1/1 RESULT: ALL PASS (72 checks)
    nogui rc=0 test_ciw_actionlog_output PASS | test_ciw_actionlog_output run 1/1 RESULT: ALL PASS (25 checks)
    nogui rc=0 test_rdw_help PASS | test_rdw_help run 1/1 RESULT: ALL PASS (4 checks)
    nogui rc=0 test_rdw_keys_1245 
    nogui rc=0 test_add_pin_lib_symbol_view PASS | test_add_pin_lib_symbol_view run 1/1 RESULT: ALL PASS (via OVERALL: ok sentinel)
    nogui rc=0 test_opa_window 
    nogui rc=0 test_ase_log_seam_0207 
    DONE nogui 18:51:05
    disp rc=0 test_run_says_stale_netlist_1969 PASS | test_run_says_stale_netlist_1969 run 1/1 RESULT: ALL PASS (14 checks)
    disp rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (10 checks)
    disp rc=0 test_issue_stamp PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    disp rc=0 test_home_isolation PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
    disp rc=1 test_startup_quiz FAIL | test_startup_quiz run 1/1 RESULT: 1 FAILED (467 passed)
    disp rc=0 test_ase_saved_results_1705 PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (92 checks)
    disp rc=0 test_registered_banner_1626 PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
    disp rc=0 test_edited_sheets_say_it_1950 PASS | test_edited_sheets_say_it_1950 run 1/1 RESULT: ALL PASS (33 checks)
    disp rc=0 test_ase_netlist_in_block_unsaved_1935 PASS | test_ase_netlist_in_block_unsaved_1935 run 1/1 RESULT: ALL PASS (33 checks)
    disp rc=0 test_ase_netlist_refused_in_edited_block_1937 PASS | test_ase_netlist_refused_in_edited_block_1937 run 1/1 RESULT: ALL PASS (25 checks)
    disp rc=0 test_ase_op_cards_on_edited_bench_1938 PASS | test_ase_op_cards_on_edited_bench_1938 run 1/1 RESULT: ALL PASS (28 checks)
    disp rc=0 test_ase_cosim_sentence_and_tran_wrap_1949 PASS | test_ase_cosim_sentence_and_tran_wrap_1949 run 1/1 RESULT: ALL PASS (28 checks)
    disp rc=0 test_ase_status_bar_says_it_1948 PASS | test_ase_status_bar_says_it_1948 run 1/1 RESULT: ALL PASS (48 checks)
    disp rc=0 test_ase_run_key_1764 PASS | test_ase_run_key_1764 run 1/1 RESULT: ALL PASS (18 checks)
    disp rc=0 test_ase_core PASS | test_ase_core run 1/1 RESULT: ALL PASS (696 checks)
    disp rc=0 test_ase_window PASS | test_ase_window run 1/1 RESULT: ALL PASS (392 checks)
    disp rc=0 test_ciw_actionlog_output PASS | test_ciw_actionlog_output run 1/1 RESULT: ALL PASS (25 checks)
    disp rc=0 test_rdw_help PASS | test_rdw_help run 1/1 RESULT: ALL PASS (7 checks)
    disp rc=0 test_rdw_keys_1245 PASS | test_rdw_keys_1245 run 1/1 RESULT: ALL PASS (106 checks)
    disp rc=0 test_add_pin_lib_symbol_view PASS | test_add_pin_lib_symbol_view run 1/1 RESULT: ALL PASS (via OVERALL: ok sentinel)
    disp rc=0 test_opa_window PASS | test_opa_window run 1/1 RESULT: ALL PASS (128 checks)
    disp rc=0 test_ase_log_seam_0207 PASS | test_ase_log_seam_0207 run 1/1 RESULT: ALL PASS (49 checks)
    DONE disp 18:55:26
    logdir rc=0 test_run_says_stale_netlist_1969 PASS | test_run_says_stale_netlist_1969 run 1/1 RESULT: ALL PASS (14 checks)
    logdir rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (10 checks)
    logdir rc=0 test_edited_sheets_say_it_1950 PASS | test_edited_sheets_say_it_1950 run 1/1 RESULT: ALL PASS (33 checks)
    DONE logdir 18:55:34
    ALLDONE
```

A line with no verdict is a suite that skips itself on that arm (`RESULT: SKIP (needs Tk/X ...)`:
`test_rdw_keys_1245`, `test_opa_window`, `test_ase_log_seam_0207` on `--nogui`); each passes on the display arm.

`test_startup_quiz` was RED in that step on both arms, by my own change: row A15, the proof of the
question `ase-notice-in-simulation-log` asked `ase::ui::log_notice` for the tag `asenote`, which pass 2 moved
to `ase::ui::log_notice_put`. The proof was corrected and the suite, the stamp fence and the 1970 suite
(two rows of it now count the OP Analyzer's lines, not every line) were run again, after the last edit of
a source file, a suite and the issue files:

```text
    nogui rc=0 test_startup_quiz PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (383 checks)
    nogui rc=0 test_issue_stamp PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    nogui rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (3 checks)
    nogui rc=0 test_registered_banner_1626 PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
    DONE nogui 18:56:36
    disp rc=0 test_startup_quiz PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (468 checks)
    disp rc=0 test_issue_stamp PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    disp rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (10 checks)
    DONE disp 18:57:18
    logdir rc=0 test_notice_in_log_and_status_field_1970 PASS | test_notice_in_log_and_status_field_1970 run 1/1 RESULT: ALL PASS (10 checks)
    DONE logdir 18:57:20
    ALLDONE
```

After the last edit of an issue file (one paragraph of issue 1970), the stamp fence once more:

```text
    nogui rc=0 test_issue_stamp PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    DONE nogui 18:59:46
    disp rc=0 test_issue_stamp PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    DONE disp 18:59:58
```

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The full regression was not run
(the driver's).


## The user's form (1366x768 unless said; the real simulator, one run at a time)

- Pass 2: `reh/logs/h1_1366.txt` (above, point 1): a scratch copy of the workarea in my
  folder (`reh/wa`, copied from the second reader's), File > Save pressed there; no autosave
  file left; `git status --short sky130A` of the copy empty.
- First cut: `reh/logs/n1_1366.txt`, `n1_1920.txt` (the netlist's time set back: the time
  branch; a block edited in another tab; the notice in the log: at 1920x1080 the log is under
  no window and ends with the notice; at 1366x768 its left 236 of 844 px are under the
  Waveforms window), `n2_1366.txt` (the Command window closed by hand; the cure `Netlist and
  Run` followed), `today_1366.txt` (the unrepaired Tcl: no line, no notice in the log, the
  pointer's readout in the status line). Status line: label 874 px, the first short form
  340 px, at both sizes.
- Pass 2: `reh/logs/m1_1366.txt` (`reh/n7.tcl`, the scratch workarea): M1 and L2 with the
  real simulator: `Run` with `V4` deleted and not saved (the line; the notice as the log's
  first lines), File > Save during the run (`Status: Running`, no line; the first lines
  stay), the run's end after 30 s more (`Status: Ready`, no line; the log starts and ends
  with the notice), the log window closed and Simulation > `Log` (filled from the file,
  whose last line is the simulator's `=== exit 0 after 33.78 s ===`; it starts and ends with
  the notice). The scratch sheet was put back (`u`, File > Save).
- NOT driven in the user's form in pass 2: the time branch's new words; the log opened again
  DURING a run; the new status-line doors; several newer files.

## The cures named, followed

- "press Netlist and Run" (sentence 4): the user's form, first cut (`n2_1366.txt`, B4): the
  line goes; rows S4 and W2 with the netlist alone.
- "save that sheet in its own tab (File > Save) and press Netlist and Run": the first step
  in rows E2 and W4: the line goes.
- "Netlist and Run takes the file in" (the time branch): not driven with that sentence up (a
  netlist anew ends every sentence of this kind: rows S4, W2).
- The status line's cures: not followed (they are selections and menu entries of other
  features).

## Neighbouring states

Tried: the editor on either tab; a third tab with a sheet no design uses; inside a block of
the bench's own window; a run under way and its end; a save during a run; the log closed
and opened during and after a run; the next netlist; no display; the action log on.

NOT tried: a second ASE-L session window (the reader did: no line of the other's; and the
older defect of issue 1969, Open 2); a campaign and `Re-run Point` (they pass none of these
doors); the autosave off; a read-only sheet or library; a run directory that cannot be
written; two ASE-L sessions on two DIFFERENT benches (two session windows on one bench:
row W6 of the closing pass; the record is per netlist file since then).

No step of this item writes, rewrites or removes a file, marks a window busy or waits. NEW
IN PASS 2: two traces (a write trace on `ase::netlist_facts_slot`; an execution trace on
`set_tab_names`, put on at the first netlist of the session). Each handler is one `catch`
around a proc that reads `xschem get` values and one file's time and size; an error in it
cannot reach the editor (the shape of issue 1950's `ase::ui::runstale_trace_cmd`).

## What changed that nobody asked for

1. The sentence about a block in another tab stands over the ASE-L status bar as well as in
   the Command window.
2. A block's or symbol's file changed by another program after the netlist brings the time
   sentence at `Run`.
3. The Simulation Log window holds ASE-L's lines when a notice stands at a run, twice after
   the run (first lines and last lines).
4. The doors of the table replace what stood in the schematic window's status line.
5. From the first netlist of a session on, every change of a sheet's mark runs
   `ase::sheet_mark_event`.

## Decisions that are the user's

1. With no record of the netlist the bench's own file newer than the netlist is said in the
   words of a time comparison, though such a netlist may hold it (issue 1969, Open 7).
2. Only a `Run` puts sentence 4 up; after the cures in turn the bar can be empty until the
   next `Run` (the reader's L3; issue 1969, Open 1).
3. (Cured in the closing pass with the autosave on.) With the autosave off, a bench marked
   when its netlist was written, edited again and saved: nothing is said.
4. The notice in the log is the record of the run and does not follow later edits.
5. The log file on the disk is left alone.
6. Which other sentences of the Command window get the status line (issue 1970, Open 1).
7. At 1366x768 the notice in the log is read from about its 24th column (issue 1970, Open 2).
8. The status line's sentences that carry a reason, a note or values can be cut at their end.
9. A log opened again after the run shows the run's notice also when the bar's line has
   gone since.
10. The quiz: one question about the status line for all its doors, extended; none added.

## New defects met beside the item

None met by me. The reader's: a netlist written from a second session window leaves the
first window's line up until its status next changes (older; issue 1969, Open 2).

## What is left

- The rows of point 6 that do not press the door, and the sentences not driven at all.
- The sentences of issue 1970, Open 1 (the way down's refusals, the property form's, the
  Waveform Viewer's, ASE-L's notes): no short form written.
- The user's form for pass 2's other changes (above).
- A line for `doc/claude/TEST_LESSONS.md` about the suite traps (not added, to keep the join
  small).
- Numbers 1969 and 1970 are both used.

## Files changed (`git status --short`)

```text
 M src/alt2_toggle_view.tcl
 M src/ase.tcl
 M src/ase_window.tcl
 M src/ciw.tcl
 M src/opa_window.tcl
 M src/rdw.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1969-run-says-when-the-netlist-is-older-than-the-saved-sheet-and-names-a-block-edited-in-another-tab.md
?? doc/claude/issues/1970-a-notice-over-the-status-bar-is-said-in-the-simulation-log-too-and-the-op-analyzer-entry-says-its-sentence-in-the-status-line.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md
?? doc/claude/left_1915_batch/receipts/R7-N-fix.md
?? tests/headless/test_notice_in_log_and_status_field_1970.tcl
?? tests/headless/test_run_says_stale_netlist_1969.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item and is not mine.)
Nothing outside the copy and `/home/analog/gbs15/R7/N/` was written.
