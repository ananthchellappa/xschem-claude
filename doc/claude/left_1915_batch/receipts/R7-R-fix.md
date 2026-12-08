# R7 item R — the run directory and the deck (issue 1968): receipt

Copy `/home/analog/g7r` at `ec5d5d852`, uncommitted. Probes and logs: `/home/analog/gbs15/R7/R/`.

## THE THIRD PASS (closing; the reader's "Closing read of pass 2", six points): procs changed or added

This section is the last state; it holds over the second pass's section below where they differ.

Changed in the third pass:
- `ase::campaign_step`, `ase::campaign_run_points` (`src/ase.tcl`): one optional last
  argument `session` each (handed on by `ase::campaign_run` and `ase::campaign_rerun`). The
  one stand-in for `ase::campaign_step` in `tests/` takes `args`.
- `ase::campaign_nostart`, `ase::campaign_nostart_reset`: one optional argument `session`;
  the record is a dict by session. `ase::campaign_run`, `ase::campaign_rerun`: empty their
  own session's.
- `ase::saved_delete`: a result that is off the list after a failure in part says `partoff`
  and hands the result's folder to the label.
- `ase::ui::lbl_rdel_failed`: one optional last argument `folder`; the wording for `partoff`
  and `gone`.
- `ase::ui::camp_nostart_line` (now takes the session's key), `ase::ui::camp_nostart_show`,
  `ase::ui::campres_rerun` (ask with the key), `ase::ui::campaign_dialog` (one line at its
  end).
Added: `ase::ui::camp_nostart_max {}`, `ase::ui::camp_nostart_note {key}`.
Tests: rows C4g (its words), C4p, W9, W9b of the new suite; row EF12b of
`test_ase_effective_1442`. Quiz: the `why` of `ase-refused-run-deletes-nothing` and of
`ase-campaign-point-that-did-not-start-says-why` (and the latter's proof).

Per point:
1. **P1, done.** The line carries the reason's first line, cut at
   `ase::ui::camp_nostart_max` characters, and ends `(the Command window has the whole
   reason)` when it left something out; the Command window has the whole reason
   (`ase::campaign_step`, as before). Measured at 1366x768 under openbox with a reason of 21
   lines AND the notice about the OP cards in the note (`p3/gui1366.now.log`, the suite run
   with `AUDIT_SCREEN=1366x768x24 AUDIT_WM=openbox`): the form `824x651+0+92`, its bottom at
   743 of 768, a note of 6 lines, no button cut. Row W9. (That the second pass's code put
   the whole reason there is the reader's measurement, `Rv/p2/b2_g7r_long.log`; I kept no
   copy of that code to run the row on. On the unrepaired Tcl the new rows are red: below.) A first line longer than the cap loses its end,
   and with it a cure that stood there: the folder's sentence of the user's bench is about
   210 characters.
2. **P3, done: the sentence says what works.** Off the list after a failure in part:
   `Delete failed: <name> could not be removed whole (<the system's words>). It is off the
   list now, and what is left of it is in <folder>: make that folder and what it holds
   writable and remove it by hand.` Still on the list: `… then press Delete again.` as
   before. Row C4p makes it on a REAL folder (a sub-folder that cannot be emptied, the
   reader's way), reads which of the two is so, and follows the cure the sentence names: on
   this file system the result was off the list, the folder named was removed by hand, gone.
   The receipt's sentence of the second pass that `part` "is reached through a stand-in
   only" was not so and is put right below; `gone` is still reached through a stand-in only.
3. **P2, done.** One record per session; rows W9 and W9b read that another session's key
   sees nothing and that emptying another's leaves this one.
4. **P6, done.** The form opened again while the line still stands over the status bar shows
   it in its note again (`ase::ui::camp_nostart_note`: the same record, and only while the
   bar still says it). Row W9b.
5. **P4, done.** The question's `why` names the three things done before the deletes and
   says what can still fail after them (the write of the deck, the start of the program).
6. **P5, done.** EF12b counts the anchors EF12 now measures against (six).

What ran in the third pass (logs in `/home/analog/gbs15/R7/R/p3/`):
- The new suite: headless `ALL PASS (15 checks)`, display `ALL PASS (29 checks)`, with
  `--logdir` `ALL PASS (29 checks)` (`logdir.log`), and once at 1366x768 under openbox
  (`gui1366.now.log`, `ALL PASS (29 checks)`).
- Headless, `last.nogui.log`: 17 of 18; the one red was test_startup_quiz, row A9 (the
  reworded explanation of point 5 was 460 characters of a budget of 420). Shortened, and
  the suite run again: `ALL PASS (385 checks)` (`quiz.nogui.log`). The others:
  test_ase_run_writes_and_deletes_1968, test_ase_effective_1442,
  test_ase_saved_results_1705, the nine campaign suites (test_ase_campaign_1462,
  test_ase_campaign_form_follows_1940, test_ase_campaign_gui_1464,
  test_ase_campaign_relative_include_1929, test_ase_campaign_says_why_1947,
  test_ase_campaign_stop_and_front_1946, test_ase_campaign_tick_needs_axis_1928,
  test_ase_campaign_while_running_1939, test_ase_run_campaign_checks_1932),
  test_ase_status_bar_says_it_1948, test_ase_cosim_sentence_and_tran_wrap_1949,
  test_issue_stamp, test_home_isolation, test_registered_banner_1626.
- Display, `last.gui.log`, `RESULT: 18/18 runs passed`: the same eighteen, the quiz suite
  first (after its cure).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- On the unrepaired Tcl (`before/share`, display, `gui.before.log`): rows C4g and C4p red
  (`Save failed`); at W9 the suite raises there, because the row asks
  `ase::campaign_nostart`, which that code does not have, so W9 and W9b were not seen red
  as rows by me: their red on the second pass's code is the reader's measurement.
- Not run in this pass: the rest of the family (test_ase_core, test_ase_window,
  test_ase_dialogs and the others of the second pass's lists), the user's form, the full
  regression (the driver's).

## THE SECOND PASS (after the second reader, `/home/analog/gbs15/driver/verify7_R.md`): procs changed or added

This section is the last state; where a later section of the first pass says otherwise, this
one holds (the first pass's sections are kept as its record and corrected where they were
wrong).

Changed in the second pass:
- `ase::run_deck` (`src/ase.tcl`): the save of the co-simulation map and every delete of the
  last run's files moved below the co-simulation build and the deck's rendering, directly
  above the deck's write. No line added or removed in the group; its order kept.
- `ase::saved_delete`: counts the result's entries through `ase::saved_entries`; its comment
  put right (L1).
- `ase::campaign_step`: remembers the reason of a point that did not start.
  `ase::campaign_run`, `ase::campaign_rerun`: empty that record when they begin.
- `ase::ui::do_netlist_recreate`: takes a standing door's sentence down first
  (`ase::ui::door_done`), notes its own line (`ase::ui::busy_line_note`).
- `ase::ui::busy_said`: notes its line. `ase::ui::run_finished`: asks the notes
  (`ase::ui::busy_line_lift`).
- `ase::ui::netlist_display_text`: the no-netlist sentence during a run.
- `ase::ui::camp_run`, `ase::ui::campres_rerun`: show a point that did not start.

Added in the second pass:
- `ase::saved_entries {p}`, `ase::campaign_nostart {}`, `ase::campaign_nostart_reset {}`
  (`src/ase.tcl`).
- `ase::ui::busy_line_note {key msg lk}`, `ase::ui::busy_line_lift {}`,
  `ase::ui::camp_nostart_line {}`, `ase::ui::camp_nostart_show {key where}`
  (`src/ase_window.tcl`).

No argument list of an existing proc changed. `ase::ui::line_back`, `ase::ui::line_stands`,
`ase::ui::nocards_show`, `ase::ui::entry_refused`, `ase::ui::status_back` are used, not
changed: the new line of a campaign's point goes up through `ase::ui::entry_refused` (with
its `keep`: the word is the campaign's own `Error`) or `ase::ui::campres_refused`; the lift
in another window asks the cause now (`ase::run_in_flight` of the results file the line
names), takes the line down only where it still stands as that entry's own, and gives the
bar back through `ase::ui::status_back`.

Rows of other suites changed in the second pass: **EF12** of `test_ase_effective_1442` (it
pinned the deletes above the pre-deck plan, "the first line that may write"; the user's
answer puts them below the rendering, so its bounds are now: with its siblings, below the
gate of a run under way, below the rendering, above the deck's `open`); **T6** of
`test_ase_status_bar_says_it_1948` again (after the refused Recreate the word is `Running`).
Quiz: `ase-refused-run-deletes-nothing` reworded with a proof of the order; two questions
added (`ase-campaign-point-that-did-not-start-says-why`,
`ase-display-with-no-netlist-during-a-run`).

### Per point of the driver's message

1. **H1, done.** Order of `ase::run_deck` as left: (a) a run under way; a campaign; the
   simulator's choice and `ase::run_precheck`; the netlist read; pre-flight notes and gate;
   (b) `ase::rundir`; `ase::run_write_refusal`; (c) the co-simulation map computed (not
   saved); the pre-deck start-up file delivered; the capability and variant reports; the
   co-simulation report and `ase::cosim_build` (three raises); the operating-point tier
   armed; the event inventory; `render_deck` (the renderer's raises) and the disarm; the
   record's plans; (d) **the group**: `ase::cosim_save_map`, `ase::cosim_clear_artifacts`,
   the results file, the probe notes, the plot map, the checkpoint and its temp, the
   effective values, the measurements, the run state, the event VCDs; (e) the deck opened
   and written; the run state written; the command composed; the reports; the log header;
   `execute`. Kept: the group is below the gate of a run under way (issue 1430); rows SC7
   (1443), RN1/RN2 (1439: the pre-deck delivery after the gate and before the rendering),
   CD9 and LN10 (1470), PW3 (1724), SVR20 (1705) pass unchanged; EF12 re-anchored (above).
   What can still fail after the group: the deck's `open` for a reason the disk did not
   show, `run_cmd` raising, `execute` not starting the program: then the last run's results
   file, plot map, values and run state are gone, the log has this run's header, and the
   deck is this run's (or the last run's when the `open` failed). What a run refused in (c)
   leaves changed: the pre-deck start-up file (this run's) and models that built. The
   pre-deck file was left where it was on purpose: the event inventory must be asked with
   it in place, and row RN2 pins it before the rendering.
   Rows: C5 (a deck that cannot be rendered: `ase: temperature must be numeric: 'abc'`), C6
   (a model that does not build; the card put into the netlist by hand, the build a
   stand-in that raises in `ase::cosim_build`'s words; the real build script was the
   reader's probe `Rv/pv3.tcl`, not run again by me), C6c (a Run after both runs). Both read
   the four files' bytes after the refusal.
2. **H2, done as ruled** (the refusal stays; the sentence in view). `Run Campaign`: the first
   point that did not start, with its reason and cure, as the first line of the form's note
   (`ase::ui::camp_note_refused`), over the status bar (`ase::ui::entry_refused`, keep) and
   on the line above the table of Campaign Results when that window is open
   (`ase::ui::campres_say`). `Re-run Point`: `ase::ui::campres_refused` (the line above the
   table and over the status bar, `Status: Error`), said after the table's repaint (the
   repaint's change of selection gives the line back to the window: `after idle`). The
   index file has no reason column and none was added. Rows W8, W8b, W8c (the cure
   followed). Under "Decisions that are the user's" below.
3. **M1, done.** Rows W7 (Recreate in the second window) and W7b (Run asked there: the same
   defect since the sixth round, cured with it).
4. **L3, done.** Row W6; row T6 of the 1948 suite reads `Running` again.
5. **L1 done** (the comment). **L2 done in part**: row C4g for the `gone` wording, which
   showed that it could not be reached at all (the count of a folder's entries took `.` and
   `..` for entries; repaired in `ase::saved_entries`). (Put right in the third pass: `part`
   IS reached by a real delete, when the result's folder holds a sub-folder that cannot be
   emptied; row C4p. `gone` is reached through a stand-in only.) **L4 done** (the issue file: sections 1 to 4, Limits,
   Open).
6. **M3, written** into the issue's Open 6 as the reader measured it. Not repaired.
7. **M2, written** into the issue's Open 4 and here: after a refused `Netlist and Run`
   (read-only deck), the cure, then `Run`: with an edit saved on the sheet the run simulates
   the circuit of before the edit, green and with no line (before this issue the refused
   press had written the netlist anew). The reader's probe: `/home/analog/gbs15/R7/Rv/pv4.tcl`,
   `pv4_g7r.log`, `pv4_gopw.log`. Item N's line at `Run` is meant to cover it; to be tried on
   the joined code with exactly these steps.

### Rows of the second pass and how each was seen red

On the unrepaired Tcl (`before/share`, display arm, `p2/gui.before.log`): `RESULT: 19 FAILED
(7 passed)`; of the new rows red C5, C6 (all four files LOST), C4g (`Save failed`), W6, W7,
W7b (the line of `Run` asked in the second window stood after the run: the sixth round's
own), W8 (the campaign green, the point's file 354), W8b (531); green C6c, W8c (controls).
On the first pass's code C4g was red (`could not be removed whole and some of its files are
gone` for a folder left empty) and W8b was red on my first cut of this pass (the table's
repaint took the line down): `p2/nogui.now.log` and the first `p2/gui.now.log` run. M1 on
the first pass's code is the reader's WA3 (`Rv/pv_after.log`); L3 its S2 (`Rv/pv2_after.log`).

### Decisions that are the user's (the second pass)

- **A campaign's point whose own folder cannot be written is refused** (ruled by the driver
  to stay; a card for the user). Before: `Run Campaign` again and `Re-run Point` ran that
  point, the campaign read green, and the point's results file held two, then three runs.
  Now: the point is refused and counted as failed, the campaign ends `Status: Error`, and
  the sentence with its cure is in the form's note, over the status bar and (Re-run Point)
  above the table. The alternative: ask at the session's `Run` and `Netlist and Run` only.
- The line of a point that did not start is shown for ANY reason a point does not start (a
  refused pre-flight, a model that does not build), not only for the folder: one reason in
  view, the first; the others are in the Command window. Nobody asked for the wider case.
- A refused `Recreate` during a run takes down another entry's sentence that stood over the
  run (as a `Recreate` that worked there did), so that the word is `Running`.
- The issue's Open list (seven points).

### What ran in the second pass

Logs in `/home/analog/gbs15/R7/R/p2/`; all after the last edit of `src/` and `tests/`.
- The new suite: headless `ALL PASS (14 checks)` with one `skip:` line for the W rows;
  display `ALL PASS (26 checks)`; with `--logdir` `ALL PASS (26 checks)` (`logdir.log`).
- Headless, `fam.nogui.log`, `RESULT: 32/32 runs passed`: the first pass's family and
  fences (test_ase_run_writes_and_deletes_1968, test_ase_status_bar_says_it_1948,
  test_ase_saved_results_1705, test_ase_campaign_while_running_1939, test_ase_run_key_1764,
  test_ase_core, test_ase_window, test_edited_sheets_say_it_1950, test_ase_dialogs,
  test_ase_recreate_own_window_1933, test_ase_cosim_sentence_and_tran_wrap_1949,
  test_ase_op_cards_on_edited_bench_1938, test_netlist_keeps_selection_1923,
  test_op_dump_altshow, test_op_save_walk_keeps_mode_1926, test_walks_leave_window_1916,
  test_issue_stamp, test_home_isolation, test_startup_quiz (385 checks),
  test_registered_banner_1626), the suites whose rows pin the order inside `ase::run_deck`
  (test_ase_effective_1442, test_ase_meas_1443, test_ase_predeck_1439,
  test_ase_variant_1470, test_ase_probe_deck_1724, test_ase_cosim), and the campaign's
  (test_ase_campaign_1462, test_ase_campaign_gui_1464, test_ase_campaign_says_why_1947,
  test_ase_campaign_stop_and_front_1946, test_ase_run_campaign_checks_1932) and
  test_ase_netlist_display.
- Display, `fam.gui.log`, `RESULT: 23/23 runs passed`: those of that list that are
  registered for the display arm (the list is `p2/fam_d.txt`; test_ase_core and the five
  order-pinning suites other than test_ase_cosim are registered headless only and were not
  run on a display in this pass), with test_ase_campaign_form_follows_1940.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- NOT RUN in this pass: the 92 other suites that only name `rundir` or `Recreate` (they ran
  headless in the first pass, before the deletes moved); the full regression (the driver's).

In the user's form, 1366x768, the real simulator (`reh/ustart.sh b1366 … u2.tcl`, record
`reh/ulogs/b1366.txt`):
- `Netlist and Run`, the netlist removed during the run, Netlist > `Display`: `Status:
  Error` and `ase: no netlist yet: …/tb_bandgap.spice. A simulation is running: wait for it
  to end, or stop it (Simulation > Stop), then Simulation > Netlist > Recreate.` (2 lines, in
  view). `Recreate`: `Status: Running` orange with the refusal's sentence, nothing written.
  The run ends: green `Ready`, no line; `Recreate` then writes the netlist. (The sentence's
  way was followed.)
- Simulation > Campaign…, one axis of two values, `Run Campaign` (green); the first point's
  folder 0555; `Run Campaign`: `Status: Error`, the sentence over the status bar and as the
  first line of the form's note; the point's results file the same size. THE CAMPAIGN FORM
  STANDS OVER THE LINE OF THE STATUS BAR there (`covered-by(.ase4.camp.note)`; the form is
  kept in front of the session window since the sixth round), which is why the note carries
  it. The form grew by the line from 943x664+0+79 to 943x744+0+0, lower edge 764 of 768,
  `Run Campaign`, `Stop` and `Results…` in view. `Results…`, the first row, `Re-run Point`:
  the sentence on the line above the table (in view), `Status: Error`; Campaign Results
  667x690, `Re-run Point` in view.
- The cure followed (the point's folder made writable, `Re-run Point`): the line above the
  table reads `… 2 of 2 points ran, 0 failed.`, no line over the status bar, the point's
  results file one run.
Not driven in the user's form in this pass: two session windows (rows W7, W7b only); 1920x1080.

Met beside the item in this pass, not cured (older, the same before): after a `Re-run Point`
that works, the status word stays the `Status: Error` of the campaign that failed (the
record's last line; row E10 of the 1948 suite does not read the word either).

## Procs changed or added in the first pass (full names)

Changed:
- `ase::run` (`src/ase.tcl`): two refusals asked before the netlist (a run under way;
  `ase::run_write_refusal`).
- `ase::run_deck` (`src/ase.tcl`): `ase::run_write_refusal` asked after `ase::rundir`, above
  the first delete (`ase::cosim_save_map`).
- `ase::saved_delete` (`src/ase.tcl`): the folder of the saved results asked first; a failure
  says `rdel_failed` and what is left; of several, both said (`rdel_some`).
- `ase::ui::do_netlist_recreate` (`src/ase_window.tcl`): refused during a run, first statement.

Added:
- `ase::run_write_refusal {state}` (`src/ase.tcl`, beside `ase::rundir_write_why`).
- `ase::netlist_busy_msg {key}` (`src/ase.tcl`, beside `ase::run_busy_msg`).
- `ase::ui::lbl_rdel_failed {name root why {left whole}}`, `ase::ui::lbl_rdel_some {n failed}`
  (`src/ase_window.tcl`, beside `ase::ui::lbl_rdel_none`).

No argument list of an existing proc changed. No C. No new way to put a sentence up: the
Recreate refusal goes through `ase::ui::entry_refused $key $m 0 {} 1` exactly as
`ase::ui::busy_said` does; the run's refusals go through `ase::ui::run_raised` unchanged
(`ase::rundir_write_said`). `ase::ui::line_back`, `ase::ui::nocards_show` untouched.

Tests and text: `tests/headless/test_ase_run_writes_and_deletes_1968.tcl` (new, in `hcases`
and `dcases` of `tests/run_regression.tcl`), rows E6 and T6 of
`tests/headless/test_ase_status_bar_says_it_1948.tcl` turned round, row RD1 of
`tests/headless/test_ase_cosim_sentence_and_tran_wrap_1949.tcl` given the new words, `ase::run_write_refusal`
entered in row SVR-D1's list of `tests/headless/test_ase_saved_results_1705.tcl` (`neither`,
with its reason), four questions and one corrected `why` in `src/startup_quiz_bank.tcl`, the
issue file `doc/claude/issues/1968-*.md`.

## "Today", measured first on the unrepaired Tcl

`before/share` in the probe folder holds HEAD's `ase.tcl`, `ase_window.tcl`,
`startup_quiz_bank.tcl` beside links to the rest of `src/`; the suite was run with
`XSCHEM_SHAREDIR` on it (`nogui.before.full.log`, `gui.before.full.log`).

- `recreate-during-a-run-rewrites-the-deck`: TRUE in substance, wrong in one word. Recreate
  during a run is taken and the NETLIST `<cell>.spice` is written anew (its time moved); the
  deck `<cell>_ase.spice` is not touched (same bytes). Row T6 of the sixth round's suite pinned
  "a Recreate that works" during a run.
- `refused-run-has-deleted-last-results`: TRUE. Results file, plot map, effective values, run
  state all gone after the refused `Run`; `Netlist and Run` also wrote the netlist anew.
- `run-appends-in-read-only-directory`: TRUE. With a stand-in simulator that appends as the
  real one does, the results file went 177 -> 354 bytes under a green Ready.
- `failed-delete-says-save-failed`: TRUE for the words (`Save failed: error deleting "…":
  permission denied`). What the failed delete left: the result WHOLE and still listed (the
  tree delete fails on the folder before it removes a file). Of two results asked with one
  failing, the line said `Deleted 1 saved result.` and nothing of the other.

## What changed, and why (by proc)

1. **Recreate during a run.** `ase::ui::do_netlist_recreate` asked the campaign
   (`ase::ui::camp_busy`) and not the run. It now asks `ase::ui::run_busy` first and says
   `ase::netlist_busy_msg` (issue 1939's form: what runs, what is not done, the two ways out;
   the way to stop read from `ase::ui::menu_path_stop`) in the Command window (`note`, the
   Command window raised as `ase::run_refuse` does) and over the status bar with `keep`.
   Netlist > Display only reads (`ase::ui::netlist_display_text`): not touched.
2. **Before anything is deleted.** `ase::run_deck` deleted from `ase::cosim_save_map` on and
   met the read-only deck only at its `open`. `ase::run_write_refusal` (reads the disk:
   `ase::rundir_write_why $state {} <deck>`; nothing tried, made or written; a run directory
   that is not there is not made by it) is asked after `ase::rundir`, above the first delete.
   `ase::run` asks it, and a run under way, before `ase::netlist`.
3. **The read-only run directory.** The same call: `ase::rundir_write_why` answers its
   sentence when the run directory is not writable. Nothing else is asked: a read-only results
   file in a writable directory is not looked at.
4. **The failed delete.** `ase::saved_delete` said `rsave_failed`. It now refuses before
   touching anything when the folder of the saved results is not writable, and a failure found
   by trying says what the disk shows after it (`whole`, `part`, `gone`, by the count of the
   result folder's entries before and after). `ase::ui::lbl_rdel_failed` reads no file: an
   empty `why` is the caller's word for "the folder cannot be written, nothing was tried".

Order on the run's road as it was: in flight; campaign; simulator choice; precheck; netlist
read; pre-flight notes and gate; run directory made; **deletes** (co-simulation map and
VCDs, results file, probe notes, plot map, checkpoint and its temp, effective values,
measurements, run state, event VCDs, pre-deck file); reports; co-simulation build (can raise);
deck rendered (can raise); **deck opened for writing (raised here for a read-only deck or
directory)**; run state written; log header; simulator started (a program that is not
runnable is stopped by the precheck, above the deletes: measured, see "What is left").
As the FIRST pass left it: the same, with **the run directory and the deck asked** between
"run directory made" and the deletes. The second pass moved the deletes below the build and
the rendering: the order as it is now is at the top of this receipt (point 1).

## Rows and how each was seen red

Unrepaired Tcl, headless (`nogui.before.full.log`): `RESULT: 6 FAILED (4 passed)`; red C1 C2
C2n C3 C4 C4b; green C0 C1c C1n C2c (controls: what must still run). Display
(`gui.before.full.log`): `RESULT: 11 FAILED (5 passed)`; red also W1 W5 W2 W3 W4; green W1b
(the run's end and a Recreate that works). W5 is red before only through the netlist's time
(the wire and the edited flag were kept before too). Repaired: all green on both arms (below).

## Neighbours tried

| state | what it did |
|---|---|
| writable directory, read-only old results file | runs, one run in the file (C1n) |
| run directory not there | made, `Netlist and Run` runs (C1n) |
| read-only deck, `Run` | refused, nothing deleted (C2, W3) |
| read-only deck, `Netlist and Run` | refused, netlist not written anew (C2n) |
| read-only directory, `Netlist and Run` | refused as before, same sentence (C1) |
| the BENCH's run directory read-only, `Run Campaign`, `Re-run Point` | refused as before (rows E2, E10 of the 1948 suite, green) |
| a POINT's own folder read-only, `Run Campaign`, `Re-run Point` | refused, NOT as before (it ran and its file grew); the sentence in view (W8, W8b; the second pass) |
| a run under way, script's `ase::run` | refused, netlist not written anew (C3) |
| a run under way, an unsaved wire, Recreate | refused, wire and edited flag kept (W5) |
| a run under way, a Display's Error standing, Recreate | the Display's sentence down, `Running`, the refusal's sentence up (W6; row T6 of the 1948 suite; the second pass) |
| no display | C rows run; nothing in the changed paths calls `winfo`, `wm`, `raise`, `focus` unguarded (`ase::run_ciw_raise` guards itself) |

States of COMMON.md point 32 that this item can meet:
- **A second ASE-L session window**: driven in the second pass (rows W7, W7b): the line goes
  when the run ends. The first pass had it by reading only: the question is
  `ase::ui::run_busy` of the window's own state (the lock is the results file), so a session
  on another bench is not refused, and a second state view that writes the same results file
  is refused with the sentence in its own window, its status word left as found; that line
  is then the entry's own and goes with that window's next entry that works or its next
  status (the same as `Run` asked there since the sixth round), not with the other window's
  run ending.
- **A campaign under way / `Re-run Point` under way**: `Recreate` is refused by issue 1939's
  check as before (the session's own lock is not held by a point; `ase::ui::camp_busy` comes
  next in the proc): rows of test_ase_campaign_while_running_1939 green on both arms.
- **A run directory that cannot be written**: the item itself.
- **No display**: the C rows; the family green on the headless arm.
- A block one level down with the bench edited above, the autosave off, a read-only sheet, a
  sheet of a read-only library: the new refusals come before the design is reached
  (`Recreate`) or before the netlist (`Netlist and Run`), and `Run` never reaches the sheet,
  so these states are not met by the new lines; the entries that work are unchanged.

## Decisions that are the user's

The last state is the list at the top of this receipt and the issue file's Open list (seven
points). The first pass listed six, of which two are gone (the refusals after the first
delete are repaired; `Error` left as found is `Running` now).

## Files changed (`git status --short`)

    M src/ase.tcl
    M src/ase_window.tcl
    M src/startup_quiz_bank.tcl
    M tests/headless/test_ase_cosim_sentence_and_tran_wrap_1949.tcl
    M tests/headless/test_ase_effective_1442.tcl        (the second pass: row EF12)
    M tests/headless/test_ase_saved_results_1705.tcl
    M tests/headless/test_ase_status_bar_says_it_1948.tcl
    M tests/run_regression.tcl
    ?? doc/claude/issues/1968-recreate-is-refused-during-a-run-a-refused-run-deletes-nothing-a-run-into-a-read-only-run-directory-is-refused-and-a-failed-delete-says-so.md
    ?? doc/claude/left_1915_batch/receipts/R7-R-fix.md
    ?? tests/headless/test_ase_run_writes_and_deletes_1968.tcl

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as handed over.)
For the join: in `src/ase.tcl` the diff of `ase::run_deck` is large because one block of its
body (from `ase::cosim_save_map $state $cosim` to `catch {ase::event_vcd_clear $state}`, with
its comments) moved down unchanged, to directly above `set deckpath [ase::deck_file $state]`.

## In the user's form (their start line, a copy of their settings, the real simulator at 2 threads)

`/home/analog/gbs15/R7/R/reh/ustart.sh a1366 … 1366x768 u.tcl` (the method of
`/home/analog/gbs15/R6/R/reh2/`): `./sky130A/…/cadence_style_rc`, Tools > `Launch ASE-L`,
Session > `Load State`, `ngspice_state1`, Setup > `Run Directory…` to a fresh folder; every
entry invoked from its menu, the run key sent to the sheet. Record: `reh/ulogs/a1366.txt`.
(The throwaway HOME's `.spiceinit` carries `set num_threads=2`; the thread count of the
simulator was not read back with `ps`.)

- U2 `Netlist and Run`, and during the run Netlist > `Recreate`: `Status: Running` orange, the
  sentence over the bar (2 text lines, in view, window 1047x546 with its lower edge at 601 of
  768) and in the Command window; still running; the netlist not written anew, same bytes; the
  deck same bytes. The run ends after 12.5 s: green `Ready`, no line. `Recreate` then: `Ready`,
  no line, the netlist written anew.
- U3 the run directory 0555, its files writable, `Run`: `Status: Error` red, the sentence (2
  lines, in view) and in the Command window; every file's size as before, the results file
  the same bytes. `Netlist and Run` and the run key on the sheet: the same sentence, files as
  before. **Cure one followed** (the directory made writable): `Run` runs to green `Ready`.
  **Cure two followed** (Setup > `Run Directory…`, another folder): `Netlist and Run` runs to
  green `Ready`.
- U4 the deck read-only, `Run`: the sentence of issue 1948 (2 lines, in view); every file as
  before, none gone. `Netlist and Run`: the same, the netlist not written anew. **Cure
  followed** (the deck made writable): `Run` runs to green `Ready`.
- U5 a result saved, the folder of the saved results 0555, Results > `Delete…`, the row
  clicked, `Delete`, `OK` in the box: the dialog's line reads `Delete failed: reh1 could not be
  removed and is still there, because the folder of the saved results, …, cannot be written:
  make that folder writable, then press Delete again.`, in view, 661 px wide in a dialog of
  673 px (673x348+0+395 on 1366x768, lower edge 763), `Delete` and `Close` in view; one row in
  the list, the result's files as before. **Cure followed** (the folder made writable),
  `Delete`, `OK`: `Deleted 1 saved result.`, the list empty, the folder gone.

No autosave file was left in the tree. The same record at 1920x1080 (`reh/ulogs/a1920.txt`,
taken with the machine's load average at 35 to 38, runs of 25 to 40 s): the same words and
states at every step; the session window 1047x546+0+0 with the line in view (2 text lines);
the Delete dialog 673x348+1245+0, its line 661 px wide, `Delete` and `Close` in view.

## What ran, on both arms (run_suites.sh, `env -u DISPLAY AUDIT_DISPLAY=private`)

Logs in `/home/analog/gbs15/R7/R/`. The new suite: headless `RESULT: ALL PASS (10 checks)`
(one `skip:` line for W1 W1b W2 W3 W4 W5), display `RESULT: ALL PASS (16 checks)`.

Family and fences, headless (`fam.nogui.log`, `RESULT: 20/20 runs passed`):
test_ase_run_writes_and_deletes_1968, test_ase_status_bar_says_it_1948,
test_ase_saved_results_1705, test_ase_campaign_while_running_1939, test_ase_run_key_1764,
test_ase_core, test_ase_window, test_edited_sheets_say_it_1950, test_ase_dialogs,
test_ase_recreate_own_window_1933, test_ase_cosim_sentence_and_tran_wrap_1949,
test_ase_op_cards_on_edited_bench_1938, test_netlist_keeps_selection_1923,
test_op_dump_altshow, test_op_save_walk_keeps_mode_1926, test_walks_leave_window_1916,
test_issue_stamp, test_home_isolation, test_startup_quiz, test_registered_banner_1626.

Family, display (`fam.gui.log`, `RESULT: 16/17 runs passed`): the same list without the four
fences and with test_ase_campaign_form_follows_1940. The one red was row RD1 of
test_ase_cosim_sentence_and_tran_wrap_1949, which matched the words `Save failed: error
deleting…`; its other measurements held with the longer sentence (the dialog keeps its width
and height, the sentence on more than one line inside it, `Delete` and `Close` in view). The
row was corrected and the suite run again: `RESULT: ALL PASS (28 checks)` (`rd1.gui.log`).

Rows E6 and T6 of test_ase_status_bar_says_it_1948 went red with the change, as they must
(`gui.1948.log`: E6 "Run runs to the green Ready with no sentence", T6 "a Recreate that works"
during a run), and were turned round.

Every other registered suite whose text names `rundir` or `Recreate`, headless
(`rest.nogui.log`, the list in `rest_h.txt`): `RESULT: 92/92 runs passed`.
The same on the display arm, the ASE-L suites first (`rest.gui.log`, the list in
`rest_d_ordered.txt` without its `test_wave*` lines): 27 of 47 passed, none red, when I
stopped the batch myself at 17:55 to keep time for the fences (load average 33 to 39 from
other sessions' jobs; the 28th, test_ase_plot_outputs, was 128 s into its run and has no
verdict). NOT RUN on the display arm: test_ase_plot_outputs and the 19 after it in that
list, and the 33 `test_wave*` suites of `rest_d.txt`.

The last step of the pass, after the last edit of `src/` (`last.nogui.log`, `last.gui.log`,
`last.logdir.log`):
- headless, `RESULT: 6/6 runs passed`: test_ase_run_writes_and_deletes_1968 (10 checks),
  test_ase_saved_results_1705 (79), test_issue_stamp (102), test_home_isolation (123),
  test_startup_quiz (383), test_registered_banner_1626 (10).
- display, `RESULT: 4/4 runs passed`: test_ase_run_writes_and_deletes_1968 (16),
  test_ase_saved_results_1705 (92), test_ase_cosim_sentence_and_tran_wrap_1949 (28),
  test_ase_status_bar_says_it_1948 (48).
- the new suite with the action log on (`run_suites.sh --logdir`): `ALL PASS (16 checks)`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

The suites that run a real simulator through `run_suites.sh` used that launcher's own
throwaway HOME, which has no `.spiceinit`: their simulator took its default thread count.
The full regression was not run (the driver's).

## What changed that nobody asked for

- A script's `ase::run` during a run is refused before the netlist is written (it was refused
  after). Same sentence.
- `Netlist and Run` refused for a read-only deck or run directory asks before the netlist;
  for the read-only deck the netlist is no longer written anew (Open 6 of the issue).
- `Delete…` of several results says both what went and what did not (Open 4).
- `Delete…` with the folder of the saved results read-only no longer drops the result's
  slots from the registry of results in view before it fails (`ase::saved_registry_drop` is
  now after the check); a designer sees no difference.
- Row RD1 of `test_ase_cosim_sentence_and_tran_wrap_1949`, rows E6 and T6 of
  `test_ase_status_bar_says_it_1948`: expectations changed with the product (named above).
- The `why` of the quiz question `ase-run-directory-unwritable-sentence` said that a Run that
  only rewrites the files of the last run still runs: corrected.

## Not relevant to this item, said so it is not asked

Undo, the autosave file, something in hand, a window marked busy: no step of this change
reads or writes the sheet, waits, or marks a window. No stored or typed value is read
differently, so no older file is replayed. No argument list changed.

## New defects met beside the item (not cured)

- The card's word: Recreate never rewrote the deck `<cell>_ase.spice`, it rewrote the netlist
  `<cell>.spice` (the deck is rendered from it at the next run).
- `ase::netlist` called by a script during a run still writes the netlist (the door is the
  session window's entry; the core proc has many callers and was not given the refusal).
  Probe: hold a run as row C3 does and call `ase::netlist $state`.
- The schematic window's own netlist command during a run, when its netlist directory is the
  run directory: not looked at.

## What is left

- (The first pass left here: a co-simulation model that does not build and a deck that
  cannot be rendered still lost the last run's results. Repaired in the second pass: rows
  C5, C6.) A simulator that is not runnable is refused above the deletes (probe
  `probe_left.tcl`, `probe_left.log`: `REFUSED — … is not marked as a program you can run …
  Nothing was generated`, the results file the same size before and after).
- After the last run's files have gone a run can still fail to start (the deck's `open` for
  a reason the disk did not show, `run_cmd`, `execute`): read, not driven; the top of this
  receipt says what is then on disk.
- M2 of the second reader (after a refused `Netlist and Run`, the cure, then `Run`, an edit
  saved on the sheet is not simulated; the reader's probe `Rv/pv4.tcl`, `pv4_*.log`): not
  repaired here; item N's line at `Run` is meant to cover it; to be tried on the joined code.
- M3 of the second reader (a script's `ase::netlist` and the schematic window's own netlist
  command still write under a run): not repaired; the issue's Open 6.
- The campaign point's own read-only folder: driven through the form in the second pass
  (rows W8, W8b, W8c).
- The display arm of 53 suites that only name `rundir` or `Recreate` (above): not run.
- (A second ASE-L session window: driven in the second pass.)
- Issue number 1968 is used; no other number was taken. `NUMBERING.md` not edited.
