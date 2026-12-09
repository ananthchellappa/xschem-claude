# R10-D — issues 2037, 2038, 2039: the Descend form marks a file that will be refused; a short form after `Yes`; three walks of a hand stay on the sheet

First cut, one repair pass (section `## Repair pass`) and a last pass (section `## Last
pass`, at the end; where the two differ about `reroute_net`, the last pass is the state). The first cut's build was INTERRUPTED and resumed: the session stopped at about 03:28 on 9
December 2026, some twenty minutes after its start at 03:08, and went on at 07:40; the binary
was rebuilt from the sources before anything else was run. Base: `70c93099c` (a linked
worktree, detached HEAD). Nothing is committed. Probes, logs and pictures:
`/home/analog/gbs15/R10/D/`. Waits on load: none in the first cut; two of 60 seconds in the
repair pass (`waits.log`: 08:44:52 at a load of 14.09, 08:54:07 at 14.42).

## Procs and C functions changed or added (full names)

- `src/actions.c`: `descend_sch_file_state()` (new, declared in `src/xschem.h`);
  `descend_no_sch_file()` (asks it in place of its own test); `get_sch_from_sym()` (the short
  form after `Yes`; the walk's form, `fallback == 2`); `descend_schematic()` (clears, and
  after the load says, the whole sentence kept in the new static `descend_fallback_whole`);
  `descend_stay_log_selection()` (new, declared in `src/xschem.h`; repair pass).
- `src/scheduler.c`, `xschem_cmds_d`: the new subcommand `xschem descend_file_state <file>`;
  the verb `xschem descend` takes `-stay` in the place of `-fallback`, and after a refused
  `-stay` asks `descend_stay_log_selection()` (repair pass).
- `src/xschem.tcl`: `hi_descend_dlg_pathtext`, `hi_descend_dlg_pathupd`,
  `hi_descend_dialog_body`, `hi_descend_other_tab_say` (new), `descend_hierarchy`; in the
  repair pass also `reroute_inst`, `reroute_net`.
- `src/wave_viewer.tcl`: `wviewer::hier_walk` (the call; in the repair pass it also leaves
  which block refused in `::wviewer::hier_refused`), `wviewer::browser_descend_to` (one line:
  the top level is named).
- `src/ase_window.tcl`: `ase::ui::var_find_walk`; in the repair pass `ase::ui::var_find_try`
  and `ase::ui::var_find_counted` (new).
- `src/startup_quiz_bank.tcl`: three questions (`descend-form-marks-a-file-it-will-refuse`,
  `descend-own-schematic-after-yes-short-form`, `walks-stay-on-the-sheet`).
- Tests: three new suites; `tests/run_regression.tcl` (both lists);
  `tests/headless/test_descend_doors_1228.tcl`, row E6 (see "What the driver must decide").
- Papers: issues 2037, 2038, 2039; a dated note at the end of issue 1233; three lessons in
  `doc/claude/TEST_LESSONS.md`, section 4.

All three numbers are used.

## What is built

### Issue 2037: the form's `View:` line marks a file that will be refused

Today, measured first (the code before the round, `XSCHEM=/home/analog/gopw/src/xschem`): the
line showed the path alone for a text, a file that cannot be read and a folder, and for the
file a `schematic` attribute names; `OK` was then refused. Cause: `hi_descend_dlg_pathtext`
asked `file exists` alone, while the refusal (`descend_no_sch_file()`) asks more.

Now ONE test, `descend_sch_file_state()`: 0 opened, 1 not there, 2 cannot be read, 3 no
record of a schematic, 4 a folder. `descend_no_sch_file()` refuses by it (its own lines for
the same questions are gone; the words of the refusals are untouched), and the form asks it
through `xschem descend_file_state <file>` (`ok`, `missing`, `unreadable`, `not-a-schematic`,
`folder`). The line: `<path>  (not a schematic)`, `<path>  (cannot be read)`, `<path>  (a
folder, not a schematic)`; `(missing)` and every other line as before.

Two things beside the mark, both from this round's lessons:
- the form dragged narrow: a path with a mark is anchored at its end
  (`hi_descend_dlg_pathupd`), so the file's name and the mark stay in view. Looked at in a
  picture at 460 pixels (`reh/shots/D1n_narrow_crop.png`): the line reads `bandgap.sch  (not a
  schematic)`, `OK` and `Cancel` in view.
- the form is one window's (`hi_descend_dialog_body`): `xschem get window_number` is read
  before the wait and after `OK`; when it is another, nothing is opened and
  `hi_descend_other_tab_say` says one sentence. Measured before (row G1 on the code before the
  round): `OK` given after another tab came in front went down in THAT tab when it held a
  block of the name. Item U builds the same rule for its forms with `form_other_tab_say`;
  mine is a proc of its own so that both can stand (see Join).

### Issue 2038: after `Yes`, a short form that says what was done first

Today, measured: after `Yes` the status line held the old sentence (rows Y1 to Y4 red) and the
Command window had no sentence (Y1b red). Cause: `get_sch_from_sym()` gave the one long
sentence to `descend_speak()` and nothing to the Command window.

Now, on a display: the status line gets `Opened the cell's own schematic, <file>:
'schematic' on '<block>' names <file>, which is not there.`; the whole sentence is kept in
`descend_fallback_whole` and written to the Command window by `descend_schematic()` AFTER the
load, once, with the `note` tag. So a refusal that still comes after `Yes`
(`descend_carry_check()`) leaves no line about a sheet that was not opened (row R2). Without
a display the status text is the whole sentence, as before (row N1; row A7 of the suite of
issue 2009 still holds). Run as typed at 1366x768: 750 pixels in the line of 874, whole.

### Issue 2039: three walks of a hand stay on the sheet

Today, PRESSED first, in the user's form at 1366x768 on a copy of the bench whose block `x1`
has a text under its schematic's name (the code before the round, `TREE=/home/analog/gopw`):
- a row of the Signal Browser (the row `x1` clicked, the key `E`): the schematic window went
  to `bandgap.sch (read-only)`, level 1, no device: the empty sheet. The Command window:
  `xschem descend -inst x1` and `signal browser: descended to x1`
  (`reh/logs/DWtbefore.txt`).
- the search typed in the Command window: `descend_hierarchy x1.M1` answered `M1` and left
  the window on that empty sheet; `select_inst x1.M1` and `probe_net x1.vref` said nothing
  and ended at the top (`reh/logs/D3before.txt`).
- the walk of ASE-L's find was not pressed in the user's form (see Gaps); by its own proc:
  `ok already`, one level down on the empty sheet (row V1 red).

Now the three walks go down by `xschem descend -stay`: refused what `-fallback` is refused
(`descend_no_sch_file()`: missing, cannot be read, not a schematic), with the refusal's
sentence, and NEVER the cell's own schematic in the place of a file a `schematic` attribute
names and that is not there: nothing is asked in a walk, on either arm
(`get_sch_from_sym()`, `stay`). `descend_hierarchy` stops at the first way down that did not
go and answers the empty name. Pressed after: the browser's row leaves the window on
`tb_bandgap.sch`, the status line has the short form (749 pixels in 874), the Command window
the sentence and `signal browser: descend to 'x1' failed: descend refused at 'x1' (returned
to the top level)` (`reh/logs/DWt.txt`); the search: `reh/logs/D3.txt`, `D3b.txt`.

Why `-stay` and not `-fallback` to the letter: with `-fallback` a walk would ask `Do you want
to open this cell's own schematic instead?` in its middle and, without a display, take that
sheet unasked; issue 1233 and row E6 of `test_descend_doors_1228` exist to stop exactly that
for the wave browser's walk (whether the netlist was made from that sheet is not known). The
card's words are "they stay on the sheet and say the sentence"; `-stay` does that in every
case. It is CONFIRM card C1.

## Rows, and how each red was taken

Every red was taken by running the NEW suite against the code before the round, built and
read-only: `XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh [--nogui]
<suite>` from the copy's root (through `/home/analog/gbs15/R10/D/run1.sh`). The binary kept
before the first change is `/home/analog/gbs15/R10/D/p1/xschem`; it was not needed, because
`gopw` runs its own Tcl too.

- `test_descend_form_marks_refused_file_2037`: red without a display M1 M2 M3 M4 M5 O1 O2 O3
  V1 (`red_2037_nogui.log`); red on the display arm those and N1 N2 G1 G1b
  (`red_2037_gui.log`). Green there before and after: the `b` rows (what `OK` does), K1 to K4,
  M6, V2, N3, G2: they hold what must stay.
- `test_short_form_after_yes_2038`: red on the display arm Y1 Y1b Y2 Y3 Y4 T1
  (`red2_2038_gui.log`). P1, P2 (pixel measures of the two texts), R1, R2, R3 are green before
  and after: guards. N1 (no display) is green before and after by design.
- `test_walks_stay_on_the_sheet_2039`: red without a display W1 W1b W2 W3 W4 W5 V1 V1b V2 S1
  S1b S2 S2b S3 S4 A1 A1b A2 B1 K5 (`red2_2039_nogui.log`); on the display arm those and W1c
  W2c W3b S1c S3b (`red2_2039_gui.log`). K1 to K4, S5, S6, A3 are green before and after.

No row waits a fixed time as a proof: the form rows poll for the form with a bound (50 ms
steps, a minute), and each poll's callback re-arms itself only in the branch that does
nothing else.

## What ran, both arms (the first cut; the pass's runs are in `## Repair pass`)

One at a time, through `tests/headless/run_suites.sh [--nogui] <suite>` with `env -u DISPLAY
AUDIT_DISPLAY=private`, at `nice -n 15 ionice -c 3`, after the last change to a source file
(`/home/analog/gbs15/R10/D/batch_final.log`; the logs in `fam/`). `nogui` is the arm without a
display, `gui` the display arm (a private Xvfb, 1920x1080, openbox):

    nogui rc=0 PASS | test_descend_form_marks_refused_file_2037 run 1/1 RESULT: ALL PASS (21 checks)
    gui rc=0 PASS | test_descend_form_marks_refused_file_2037 run 1/1 RESULT: ALL PASS (27 checks)
    nogui rc=0 PASS | test_short_form_after_yes_2038 run 1/1 RESULT: ALL PASS (3 checks)
    gui rc=0 PASS | test_short_form_after_yes_2038 run 1/1 RESULT: ALL PASS (14 checks)
    nogui rc=0 PASS | test_walks_stay_on_the_sheet_2039 run 1/1 RESULT: ALL PASS (31 checks)
    gui rc=0 PASS | test_walks_stay_on_the_sheet_2039 run 1/1 RESULT: ALL PASS (36 checks)
    nogui rc=0 PASS | test_way_down_form_and_attribute_2009 run 1/1 RESULT: ALL PASS (16 checks)
    gui rc=0 PASS | test_way_down_form_and_attribute_2009 run 1/1 RESULT: ALL PASS (36 checks)
    nogui rc=0 PASS | test_way_down_not_a_schematic_2010 run 1/1 RESULT: ALL PASS (29 checks)
    gui rc=0 PASS | test_way_down_not_a_schematic_2010 run 1/1 RESULT: ALL PASS (34 checks)
    nogui rc=0 PASS | test_way_down_refused_stays_1982 run 1/1 RESULT: ALL PASS (41 checks)
    gui rc=0 PASS | test_way_down_refused_stays_1982 run 1/1 RESULT: ALL PASS (48 checks)
    nogui rc=0 PASS | test_more_sentences_in_status_line_1988 run 1/1 RESULT: ALL PASS
    gui rc=0 PASS | test_more_sentences_in_status_line_1988 run 1/1 RESULT: ALL PASS
    nogui rc=0 PASS | test_descend_newwin_return run 1/1 RESULT: ALL PASS
    gui rc=0 PASS | test_descend_newwin_return run 1/1 RESULT: ALL PASS
    nogui rc=1 NORESULT | test_hi_descend run 1/1 (exit 0 — binary never reported)
    gui rc=1 NORESULT | test_hi_descend run 1/1 (exit 0 — binary never reported)
    nogui rc=0 PASS | test_descend_views run 1/1 RESULT: ALL PASS
    gui rc=0 PASS | test_descend_views run 1/1 RESULT: ALL PASS
    nogui rc=0 PASS | test_ase_way_home_three_doors_1983 run 1/1 RESULT: ALL PASS (2 checks)
    gui rc=0 PASS | test_ase_way_home_three_doors_1983 run 1/1 RESULT: ALL PASS (20 checks)
    nogui rc=0 PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (184 checks)
    gui rc=0 PASS | test_ase_find_var_1909 run 1/1 RESULT: ALL PASS (296 checks)
    nogui rc=0 PASS | test_walks_leave_window_1916 run 1/1 RESULT: ALL PASS (151 checks)
    gui rc=0 PASS | test_walks_leave_window_1916 run 1/1 RESULT: ALL PASS (212 checks)
    nogui rc=0 PASS | test_descend_doors_1228 run 1/1 RESULT: ALL PASS (31 checks)
    gui rc=1 FAIL | test_descend_doors_1228 run 1/1 RESULT: 1 FAILED (0 passed)
    nogui rc=0 PASS | test_descend_refusal_channel_0251 run 1/1 RESULT: ALL PASS (via OVERALL: ok sentinel)
    gui rc=0 PASS | test_descend_refusal_channel_0251 run 1/1 RESULT: ALL PASS (via OVERALL: ok sentinel)
    nogui rc=0 PASS | test_descend_inert_class run 1/1 RESULT: ALL PASS (via OVERALL: ok sentinel)
    gui rc=0 PASS | test_descend_inert_class run 1/1 RESULT: ALL PASS (via OVERALL: ok sentinel)
    nogui rc=0 SKIP | test_verb_noun_descend_0200 (self-skipped: needs Tk/X)
    gui rc=0 PASS | test_verb_noun_descend_0200 run 1/1 RESULT: ALL PASS
    nogui rc=0 PASS | test_undo_kept_across_a_look_2008 run 1/1 RESULT: ALL PASS (137 checks)
    gui rc=0 PASS | test_undo_kept_across_a_look_2008 run 1/1 RESULT: ALL PASS (144 checks)
    nogui rc=0 PASS | test_wave_sigbrowser run 1/1 RESULT: ALL PASS (154 checks)
    gui rc=0 PASS | test_wave_sigbrowser run 1/1 RESULT: ALL PASS (373 checks)
    nogui rc=0 PASS | test_wave_grid run 1/1 RESULT: ALL PASS (514 checks)
    gui rc=0 PASS | test_wave_grid run 1/1 RESULT: ALL PASS (768 checks)
    nogui rc=0 PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    gui rc=0 PASS | test_issue_stamp run 1/1 RESULT: ALL PASS (102 checks)
    nogui rc=0 PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
    gui rc=0 PASS | test_home_isolation run 1/1 RESULT: ALL PASS (123 checks)
    nogui rc=0 PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (504 checks)
    gui rc=0 PASS | test_startup_quiz run 1/1 RESULT: ALL PASS (589 checks)
    nogui rc=0 PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (79 checks)
    gui rc=0 PASS | test_ase_saved_results_1705 run 1/1 RESULT: ALL PASS (92 checks)
    nogui rc=0 PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
    gui rc=0 PASS | test_registered_banner_1626 run 1/1 RESULT: ALL PASS (10 checks)
    nogui rc=0 PASS | test_ase_simchoice_1395 run 1/1 RESULT: ALL PASS (31 checks)
    gui rc=0 PASS | test_ase_simchoice_1395 run 1/1 RESULT: ALL PASS (31 checks)
    nogui rc=0 PASS | test_fluid_capture_1817 run 1/1 RESULT: ALL PASS
    gui rc=0 PASS | test_fluid_capture_1817 run 1/1 RESULT: ALL PASS
    nogui rc=0 PASS | test_no_untitled_litter run 1/1 RESULT: ALL PASS (21 checks)
    gui rc=0 PASS | test_no_untitled_litter run 1/1 RESULT: ALL PASS (21 checks)

Not a pass, and older in each case: `test_hi_descend` (unregistered) reports nothing on
either arm, on the code before the round as well (Defect X3); `test_descend_doors_1228`
refuses to run on a display by its own guard (it is in `hcases` alone) and prints `1 FAILED (0
passed)` there, on the code before the round as well (`old_doors_gui.log`);
`test_verb_noun_descend_0200` skips itself without a display.

Once with the action log on (`run_suites.sh --logdir`): the three suites, ALL PASS (27, 14 and
36 checks). What the doors and the walks write to the action log (`p_alog.tcl`, log in
`alog/Xschem.log`): a refused way down, a refused walk and a refused search write NO `xschem
descend` line; a walk that goes down writes `xschem descend -inst x1`, as before; the way down
after `Yes` writes `xschem descend -inst x9`, as before (older: DEFECT X1). Since the repair
pass a refused walk also writes the selection it leaves (two lines, no line of a way down).

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10d`: `terminators: 2 (want 2); hcases: 342 entries, last=headless/test_no_untitled_litter, dups=0; dcases: 284 entries, last=headless/test_no_untitled_litter, dups=0; quiz: complete=1 questions=307 dups=`.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Join with T, E, H and the others

Per file, what I changed, what each change must keep, and the rows that catch a wrong join.

- `src/actions.c`. Items E and H do not touch this file; item T shares no line with me (its
  one line in `descend_schematic()` stands near `undo_park_level(...)`; A touches
  `go_back()`; B, C, G other functions).
  - `descend_sch_file_state()` (new) and `descend_no_sch_file()`. Keep: the refusal asks
    `descend_sch_file_state(filename)` and nothing else about the file. Rows: O1 (2037); T,
    D, A of `test_way_down_not_a_schematic_2010`. Item B (committed, `/home/analog/g10b`
    `af019b234`) tells "there and cannot be read" from "not there" at a typed load
    (`load_refused_there()`); this test does not: a file in a folder that cannot be searched
    is `missing` here, for the mark and for the refusal alike (issue 2037, Limits).
  - `get_sch_from_sym()`. Keep the three `stay` tests and the `has_x` arm that says the short
    form. Rows: Y1 to Y4, N1 (2038); A1, A2, A3 (2039); A1 to A7 of
    `test_way_down_form_and_attribute_2009`.
  - `descend_schematic()`: three places of mine: `descend_fallback_whole[0] = '\0';` right
    after `descend_clear_error();`, the `if(descend_fallback_whole[0] && has_x && (set_title &
    1))` block right after the two `log_action` lines of the success arm, and the clear before
    the comment `Cadence-style browse mode`. The block must stay AFTER the load. Rows: Y1b,
    R2, R3 (2038).
  - `descend_stay_log_selection()` (new): no sibling. Rows L1 to L3 (2039, `--logdir`).
- `src/scheduler.c`, the branch `descend` of `xschem_cmds_d` (no sibling touches it): `-stay`
  is one `else if` after the `-fallback` test; `if(fallback == 2 && !ret)
  descend_stay_log_selection();` stands inside the `semaphore == 0` arm, after the calls.
  Keep: the string `-fallback` once in that branch and the three calls
  `descend_schematic(..., fallback, fallback, set_title)` (row E1 of
  `test_descend_doors_1228`). The branch `descend_file_state` stands between `descend_pick`
  and `destroy_all`.
- `src/xschem.h`: two `extern` lines after `descend_missing_sym`.
- `src/xschem.tcl`
  - `hi_descend_dlg_pathtext`, `hi_descend_dlg_pathupd`: no sibling. Rows M, N (2037); F1 to
    F8 of the suite of issue 2009.
  - `hi_descend_dialog_body`, `hi_descend_other_tab_say`: WITH ITEM U, which is COMMITTED
    (`/home/analog/g10u`, `f2928cd00`). U's `window_form_elsewhere()` (xinit.c) compares the
    window's NUMBER, and its forms say one sentence through `form_other_tab_say {what
    {cure}}`. Mine compares the same number (`xschem get window_number`, read before the
    wait and after `OK`). MY PROC AND WORDS STAY for the Descend form: they name the sheet of
    the form's own tab and say when that tab was closed (rows G1b, G1c, G3). NO LINE OF U's
    COMMIT MEETS MINE (read from `git diff 70c93099c f2928cd00`): in `src/xschem.tcl` it
    changes `ask_save`, `attach_labels_to_inst`, `cellview_edit_item`, `change_color`,
    `edit_prop_legacy`, `edit_vi_prop`, `edit_vi_netlist_prop`, `editdata`, `input_line`,
    `inutile`, `ngspice::get_voltage`, `reset_colors`, `text_line_legacy` and adds
    `form_other_tab_say` after `newwin_shown_elsewhere`; in `src/wave_viewer.tcl`
    `wviewer::leave_ctx`; in `src/ase_window.tcl` `ase::ui::annot_refresh_after_run` and
    `ase::ui::run_finished`; in `src/actions.c` `place_text()`; in `src/scheduler.c`
    `xschem_cmds_p` and `statusmsg_owed_show()`. It does not wrap the Descend form; the line
    of U's that would otherwise speak there is `form_other_tab_say {Descend}`: `Descend:
    nothing was changed, because another tab came in front while the form was open. Open the
    form again in its own tab.` It must not speak beside mine.
  - `descend_hierarchy`, `reroute_inst`, `reroute_net`: no sibling. Rows S1 to S7, A2, K3, K5,
    K5b, R1 to R4 (2039).
  - T changes `open_sub_schematic`, `hi_descend_newwin`, `newwin_refused_first`: not touched
    by me.
- `src/wave_viewer.tcl`: `wviewer::hier_walk` (one call; `refpre` and the two lines that set
  `::wviewer::hier_refused`; its answers are as they were: row BH of
  `test_wave_sigbrowser_i11` compares one whole), `wviewer::browser_descend_to` (one line).
  S's commit and U's diff touch other procs. Rows W1 to W5, A1, K2, K4, F1 to F3 (2039).
- `src/ase_window.tcl`: `ase::ui::var_find_walk` (one call, one line that sets
  `::wviewer::hier_refused`), `ase::ui::var_find_try`, `ase::ui::var_find_counted` (new). J
  and U touch other procs. Rows V1 to V3, F1 to F3; `test_ase_find_var_1909`.
- `src/startup_quiz_bank.tcl`: my three entries stand after `descend-not-a-schematic-is-refused`
  (no sibling inserts there). THE TOPIC `The way down` IS AT ITS CAP OF SIX when T's question
  lands beside my two (three before the round, two of mine, one of T's). If both land that
  is allowed (six) and nothing moves; if a seventh comes (another item, or a later pass), my
  `descend-own-schematic-after-yes-short-form` moves to `Walks in the hierarchy`, which holds
  one, and T's stays. `info complete` must say 1 after the merge.
- `tests/run_regression.tcl`: three lines before `test_no_untitled_litter` in both lists.
- `tests/headless/test_descend_doors_1228.tcl`, row E6: counts changed (see the decisions).
- Item W (not started) adds a call that tells a session window of a way down: a refused walk
  does not go down, so it has nothing to tell.

## Cards

EVERY CARD WAS RUN AS TYPED on the repair pass's build, off screen: its terminal lines,
verbatim, by a shell in a throwaway HOME (a copy of the user's settings,
`/home/analog/gbs15/R9/C/reh/home0`), at 1366x768 under openbox, with the user's key set,
nothing added to the start line, and its last line `rm -rf ~/r10try_wa` too
(`/home/analog/gbs15/R10/D/reh/typed.sh`, the method of item J; the lines in
`reh/typed/lines_text.txt`, `lines_plain.txt`, `lines_sim.txt`; the steps in
`reh/sc/cards.tcl` and `reh/sc/cards_w.tcl`). Logs in `reh/logs/`: `D1.txt`, `D2.txt`,
`D3.txt`, `DWt.txt` (Look D4), `D3b.txt` (C1), `C2.txt`, `D1n.txt` (C4), `C5.txt`, `C6.txt`,
and `C6before.txt` (C6 on the code before the round); pictures in `reh/shots/`. Each log
ends with what the run left: nothing new or changed in the tree, no autosave file, no
`untitled` file, the recent list untouched, the copy gone after the last line; of `~/.xschem`
only `geometry` (the window's place, as after any start). Checked against the settings
copy: `e` opens the form `Descend into ...`, Ctrl-e goes back up, Alt+F5 brings the Command
window in front. At 1366x768 the user's saved main window (1307x1040) is taller than the
screen and its status line lies below the screen's edge: the cards quote what the Command
window holds.

### Look D1 (issue 2037): the form marks a file that `OK` will refuse

1. A scratch workarea whose block has a text under its schematic's name, and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `printf 'notes of a designer\nnot a schematic\n' > ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Click the block `x1`, press `e`: the form `Descend into x1`; its `View:` line ends
   `.../bandgap/schematic/bandgap.sch  (not a schematic)`.
3. Press `OK`: the window stays on `tb_bandgap.sch`. Press Alt+F5 with the pointer over the
   sheet: the Command window comes in front and holds `Descend: not going down. The file of
   the schematic of block 'x1' (bandgap) is there and is not a schematic (it holds no record
   of a schematic): <the file>. Name a schematic in the 'schematic' attribute of 'x1' (q), or
   put a schematic in that file's place, then go down again. Nothing was opened; the sheet
   is as it was.` (On a screen that shows the status line it reads `Not going down: name a
   schematic in 'schematic' on 'x1' (q). bandgap.sch is there and is not a schematic.`)
4. In another terminal: `cd` to the root of the tree, then
   `cp sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch && chmod 000 ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
   Click `x1`, press `e`: the line ends `bandgap.sch  (cannot be read)`. `OK`: the Command
   window holds `Descend: not going down. The schematic of block 'x1' (bandgap) is there and
   cannot be read: <the file>. Make that file readable (its permissions), then go down again.
   Nothing was opened; the sheet is as it was.`
5. In that terminal: `chmod 644 ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
   Click `x1`, `e`: the path alone, no mark. `OK` goes down (`bandgap.sch (read-only)`);
   Ctrl-e comes back up.
6. To leave: File > `Quit Xschem` (nothing is asked), then in a terminal `rm -rf ~/r10try_wa`.

### Look D2 (issue 2038): after `Yes` the status line says what was done first

1. A scratch workarea and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the Command window type `xschem setprop instance x1 schematic nothere.sch` and press
   Enter (the title gets its `*`).
3. Click `x1`, press `e`: the form's line reads `.../r10try_wa/nothere.sch  (missing)`.
   `OK`, then `Yes` at `Do you want to open this cell's own schematic instead?`: the window
   shows `bandgap.sch (read-only)`.
4. Alt+F5 (the pointer over the sheet): the Command window comes in front; under the
   command's line stands `The copy named x1 on this sheet is set to open the schematic file
   nothere.sch, but that file is not there. This cell's own schematic file is bandgap.sch.
   Opened the cell's own schematic instead.` (On a screen that shows the status line it
   reads `Opened the cell's own schematic, bandgap.sch: 'schematic' on 'x1' names
   nothere.sch, which is not there.`: 750 pixels in the line of 874.)
5. Ctrl-e: back on `tb_bandgap.sch*`. Click `x1`, `e`, `OK`, `No`: the Command window holds
   `Descend: not going down. The 'schematic' attribute of block 'x1' names nothere.sch, and
   that file is not there: <the file>. Correct the attribute (q) so that it names a schematic
   that is there, or clear it to go down into the cell's own schematic (bandgap.sch), then go
   down again. Nothing was opened; the sheet is as it was.`
6. To leave: File > `Quit Xschem`, `No` at `Save changes before quitting?`, then in a
   terminal `rm -rf ~/r10try_wa`.

### Look D3 (issue 2039): the search typed in the Command window stays on the sheet

1. A scratch workarea whose block has a text under its schematic's name, and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `printf 'notes of a designer\nnot a schematic\n' > ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the Command window type `select_inst x1.M1` and press Enter: the window stays on
   `tb_bandgap.sch` with `x1` selected; under the command stands `Descend: not going down.
   The file of the schematic of block 'x1' (bandgap) is there and is not a schematic (it
   holds no record of a schematic): <the file>. Name a schematic in the 'schematic' attribute
   of 'x1' (q), or put a schematic in that file's place, then go down again. Nothing was
   opened; the sheet is as it was.`
3. `probe_net x1.vref`, then `descend_hierarchy x1.M1`: the same sentence each time, once
   per command; the window is never on an empty sheet. (Before: the last one left the window
   on `bandgap.sch (read-only)` with nothing on it.)
4. To leave: File > `Quit Xschem` (nothing is asked), then in a terminal `rm -rf ~/r10try_wa`.

### Look D4 (issue 2039): a row of the Signal Browser stays on the sheet

1. A scratch workarea and the start; `--netlist_path` keeps the run's files in the copy, out
   of `~/.xschem/simulations`.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r10try_wa/sim`
   If the Tip of the day comes up, press its `Close`.
2. Tools > `Launch ASE-L`; in the ASE-L window Session > `Load State`, `ngspice_state1`, `OK`;
   Simulation > `Netlist and Run` (about ten seconds, then `Status: Ready`).
3. In the window `Waveforms tb_bandgap`: View > `Signal Browser`; its tree shows `tb_bandgap`
   and under it `x1`.
4. In another terminal:
   `printf 'notes of a designer\nnot a schematic\n' > ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
5. Click the row `x1` in the browser and press `E` (Shift+e): the schematic window stays on
   `tb_bandgap.sch` with `x1` selected. The Command window (Alt+F5) holds the sentence of
   Look D3, then the two lines `xschem unselect_all` and `xschem select instance {x1}` (the
   selection the walk left, as the session log has it), then `signal browser: descend to
   'x1' failed: descend refused at 'x1' (returned to the top level)`. (Before: the window
   went to `bandgap.sch (read-only)`, empty, and the line read `signal browser: descended to
   x1`.)
6. To leave: File > `Quit Xschem`, `No` at `Save State?`, then in a terminal
   `rm -rf ~/r10try_wa`.

### Confirm C1 (issue 2039): the walks ask nothing and never land on the cell's own sheet

What it does now: the three walks go down by `xschem descend -stay`. Where the key `e` asks
`Do you want to open this cell's own schematic instead?` (the block's `schematic` attribute
names a missing file), a walk is refused and asks nothing, with or without a display. The
alternative, the card's words to the letter: the walk asks for the fallback: the question
comes up in the middle of a walk, and without a display the cell's own schematic is taken
unasked, a sheet the netlist may not have been made from (issue 1233).
1. A scratch workarea and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the Command window type `xschem setprop instance x1 schematic nothere.sch` and press
   Enter.
3. Type `select_inst x1.M1` and press Enter: no box comes; the window stays on
   `tb_bandgap.sch*` with `x1` selected; under the command stands `Descend: not going down.
   The 'schematic' attribute of block 'x1' names nothere.sch, and that file is not there:
   <the file>. Correct the attribute (q) so that it names a schematic that is there, or clear
   it to go down into the cell's own schematic (bandgap.sch), then go down again. Nothing
   was opened; the sheet is as it was.`
4. To leave: File > `Quit Xschem`, `No` at `Save changes before quitting?`, then in a
   terminal `rm -rf ~/r10try_wa`.

### Confirm C2 (issue 2039): the three walk commands are refused for scripts too, and a name on no sheet selects nothing

What it does now: `select_inst`, `probe_net` and `descend_hierarchy`, which scripts call
too, are refused where a hand is: the walk ends at the first block it could not go into and
answers no name. A first name that is on no instance of the sheet ends the walk with a
sentence and selects nothing; before, `select_inst nosuch.R1` selected the device `R1` of
the sheet in view and answered `R1`. The alternative: a script's call keeps the old landing.
1. A scratch workarea and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the Command window type `select_inst nosuch.M1` and press Enter: nothing is selected,
   the window stays on `tb_bandgap.sch`, and under the command stands `Search: no instance
   'nosuch' on tb_bandgap.sch; the walk ends here and nothing was selected.` (The sheet it
   names is the one the name was looked for on. For a name further down, `select_inst
   x1.nosuch.R1`, it names `bandgap.sch`, and the search then goes back to the top as it
   always did: the sentence is read with the window on the bench.)
3. Type `select_inst x1.R1` and press Enter: it answers `R1`; the window shows `bandgap.sch
   (read-only)` with `R1` selected, as before. Ctrl-e comes back up.
4. To leave: File > `Quit Xschem` (nothing is asked), then in a terminal `rm -rf ~/r10try_wa`.

### Confirm C3 (issue 2037): `OK` given after another tab came in front opens nothing

What it does now: the form `Descend into ...` is for the tab it was opened in. When another
tab is in front at `OK`, nothing is opened and the Command window says `Descend: nothing was
opened, because another tab came in front while the form 'Descend into x1' was open. Go to
the tab of tb.sch, where the form was opened, and go down again.`; when the form's own tab
was closed meanwhile it says `Descend: nothing was opened, because the tab of tb2.sch, where
the form 'Descend into x1' was opened, was closed.` Before, `OK` went down in the tab that
had come in front. NO STEPS FOR A HAND: while the form is up it holds the pointer and the
keyboard, so a click on another tab or a key of the main window does not reach them; only a
run that ends, a script or a timer can bring another tab in front. Driven by a script: rows
G1, G1b, G1c, G2, G3. The alternative: bring the form's own tab back in front and go down
there.

### Confirm C4 (issue 2037): in a narrow form a marked path is cut at its beginning

What it does now: a path with a mark (`(missing)` too) keeps its end in view, so the file's
name and the mark stay. The alternative: cut at its end, as every other line, the mark being
the first thing lost.
1. A scratch workarea whose block has a text under its schematic's name, and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `printf 'notes of a designer\nnot a schematic\n' > ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. Click the block `x1`, press `e`. Drag the form's right edge to the left until the line is
   cut: `bandgap.sch  (not a schematic)` stays in view, `OK` and `Cancel` too (in the
   rehearsal the form was given the width of 460 pixels by a command; picture
   `reh/shots/D1n_narrow_crop.png`). Press `Cancel`.
3. To leave: File > `Quit Xschem` (nothing is asked), then in a terminal `rm -rf ~/r10try_wa`.

### Confirm C5 (issue 2038): the whole sentence is written when the sheet is open, as a notice

What it does now: the Command window's sentence comes after the sheet has been opened, in
the colour of a notice; a way down that is refused after `Yes` (the autosave off and an edit
on the bench) says its own refusal and nothing about a sheet opened (row R2 of the suite of
issue 2038). The alternative: plain, like the command's line.
1. A scratch workarea and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the Command window type `xschem setprop instance x1 schematic nothere.sch` and press
   Enter.
3. Click `x1`, press `e`, `OK`, `Yes`: the window shows `bandgap.sch (read-only)`.
4. Alt+F5: the Command window comes in front and holds `The copy named x1 on this sheet is
   set to open the schematic file nothere.sch, but that file is not there. This cell's own
   schematic file is bandgap.sch. Opened the cell's own schematic instead.`
5. To leave: File > `Quit Xschem`, `No` at `Save changes before quitting?`, then in a
   terminal `rm -rf ~/r10try_wa`.

### Confirm C6 (issue 2039): `reroute_net` places nothing after a walk that found nothing; `reroute_inst` ends at the top

What it does now: `reroute_net <net> <new>` stops when its net was not found: nothing is
placed, selected or highlighted, and no undo step is pushed (it pushes its step only once
the net is found).
Before (the code before the round, run `C6before.txt`): `reroute_net x1.VCC NEWNET`, the
block `x1` having a text under its schematic's name, placed two labels `NEWNET` on the BENCH,
at the devices of the bench's own net `VCC` (the title got its `*`, `x1` and `V2` were left
selected, nothing was said, and Quit asked `Save changes before quitting?`). `reroute_inst`
after a refused walk ends at the top level, as before the round. The alternative: none
offered; an edit on a sheet nobody named is not kept.
1. A scratch workarea whose block has a text under its schematic's name, and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `printf 'notes of a designer\nnot a schematic\n' > ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the Command window type `reroute_net x1.VCC NEWNET` and press Enter: the title stays
   `tb_bandgap.sch` (no `*`), nothing is selected, no label is placed; under the command
   stands the sentence of Look D3.
3. Type `reroute_inst x1.R1 name P NEWNET` and press Enter: it answers `0`; the window is on
   `tb_bandgap.sch`, and `x1`, the block that refused, is left selected (as after
   `select_inst`).
4. To leave: File > `Quit Xschem` (nothing is asked), then in a terminal `rm -rf ~/r10try_wa`.

### Defect X1 (older, NOT built): a replay of the session log does not take the cell's own schematic

After `Yes` at the own-schematic question the session log holds the bare `xschem descend
-inst x1`. Replayed, the line goes down into the file that is not there and the replay ends
one level down on an empty sheet. The second reader's replay (`/home/analog/gbs15/R10/Dv/alog.sh
a yes`; mine again on the pass's build, `/home/analog/gbs15/R10/D/rv/alog.sh a yes`):
session `at={1 blk.sch} instances=3`; log line `xschem descend -inst x9`; replay `at={1
gone.sch} err=load-failed instances=0`. The same on the code before the round. Steps as far
as a hand can. Steps 1 to 4 are those of Look D2 and were run as typed with it; the chooser
of step 6 was read in `replay_action_log_dialog`, not pressed, and the replay itself was
run by probe.
1. A scratch workarea and the start.
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
2. In the Command window type `xschem setprop instance x1 schematic nothere.sch` and press
   Enter.
3. Click `x1`, press `e`, `OK`, `Yes`: the window shows `bandgap.sch (read-only)`. Note the
   session log's name in the title of the Command window (Alt+F5): `xschem CIW -
   /tmp/Xschem.log.<n>`.
4. File > `Quit Xschem`, `No` at `Save changes before quitting?` (the log outlives the quit).
5. Make the workarea anew and start again:
   In a second terminal, `cd` to the root of the tree, then:
   `rm -rf ~/r10try_wa`
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`.
6. Tools > `Replay action log...`: a file chooser opens whose filter `Action logs (.log)`
   does NOT list `Xschem.log.<n>`; pick the filter `All files`, go to `/tmp` and open the log
   of step 3. The window ends one level down on `nothere.sch` with nothing on it, where the
   session stood on `bandgap.sch`.
7. To leave: File > `Quit Xschem`, `No` if asked, then in a terminal `rm -rf ~/r10try_wa`.

### Defect X2 (older, NOT built): a hierarchical `reroute_net` drops the bench's undo list

`reroute_net` walks with undo switched off (`xschem set no_undo 1` before `probe_net`). A
way down and up in that state drops the bench's undo list, whether the net is found or
not: after `reroute_net xm.xt.IN NEWNET` (and after a plain look down and up between
`xschem set no_undo 1` and `0`) `u` takes back nothing. Probe `p_r2c.tcl`, variants V1, V2,
V4; the same order of calls before the round. A script's helper.

### Defect X3 (older, NOT built): the unregistered suite `test_hi_descend` reports nothing

`tests/headless/run_suites.sh [--nogui] test_hi_descend` gives `NORESULT (exit 0 — binary
never reported)` on both arms, on the code before the round as well
(`old_hi_descend_nogui.log`). It gates nothing.

## What changed that nobody asked for (measured against the code before the round)

1. `select_inst`, `probe_net`, `descend_hierarchy` called by a script are refused where a
   hand is, and a first name on no sheet selects nothing and says a sentence (C2).
2. `descend_hierarchy` answers the empty name after a refusal (it answered the last name),
   and typed alone it stays on the sheet that holds the refused block.
3. `reroute_net` places nothing when its net was not found (C6); `reroute_inst` ends at the
   top after a refused walk, as before the round.
4. The browser's own line names `the top level` where it ended `(returned to )`.
5. In a narrow form a path with `(missing)` is cut at its beginning too (C4).
6. `OK` in the Descend form after another tab came in front does nothing (C3).
7. After a refused walk the session log (and, with the log on, the Command window) has two
   lines, `xschem unselect_all` and `xschem select instance {<block>}`.
8. One press of Find passes over the other uses under a block that refused, unwalked.
9. Two new spellings a script can use: `xschem descend_file_state <file>`, `xschem descend
   -stay ...`.
10. Row E6 of `test_descend_doors_1228` pins other figures.
Nothing else: the doors that ask for the fallback go through the same refusals with the same
words (the family suites of issues 1982, 2009, 2010, 1988 and 1983 pass on both arms), and
without a display the status text after a fallback is as it was.

## States beside the item that were tried

- Two tabs: `Yes` in a second tab (row T1); the form's `OK` after another tab came in front
  and after its own tab was closed (rows G).
- A block one level down (rows W4, S4, R1, R2c, F3); a walk started inside a block (W5, S7); a
  vector instance on the way (V1, V3, L3).
- An unsaved edit on the bench: every refusal row compares the level, the devices, the
  wires, the `*`, the bytes of the autosave file and the files beside the cell (`stands`).
- Undo: after two refused walks `u` takes back the wire drawn before them and `U` draws it
  again (row B1); after a stopped `reroute_net` the same (R2b);
  `test_undo_kept_across_a_look_2008` passes on both arms.
- The autosave off, an edit on the bench, `Yes`: refused, nothing said of a sheet opened.
- A file that cannot be read at that moment (M2, M5); a folder (M3); an empty file (K3).
- No display: every suite on the `--nogui` arm.
- The form at 1366x768 with the longest path of the rehearsal (inside the screen, `OK` and
  `Cancel` in view) and dragged to 460 pixels.
- The action log on (`--logdir`), with replays (rows L).
Not tried: something in hand (a symbol being placed) during a refused walk; a run under way;
a second ASE-L session window (nothing of mine is put up or taken down there); twenty tabs
(no door into a new tab is changed); the disk undo engine for `reroute_net`'s step.

## Gaps I know of

- ASE-L's `Find in design` was not pressed by me in the user's form; the second reader
  pressed it on `tb_bandgap` (every use is on the bench there, so no walk starts). The rule
  of one refusal per press was driven through `ase::ui::var_find_try` (rows F, and the
  reader's `p_find.tcl`: one refusal sentence where there were five).
- Defect X1's replay through the menu was not run as typed (the replay itself was, by probe).
- The Tcl copy of the test (`descend_file_not_a_schematic`, for the doors that ask a box
  before they make a tab) still stands beside the one test (T's ground).
- The older twin of R2 is not cured (a device row of the wave browser: Limits of issue 2039).

## Findings

### F1 LOW (older): the session log's line for the way down after `Yes` (Defect X1)
### F2 LOW (older): a hierarchical `reroute_net` drops the bench's undo list (Defect X2)
### F3 LOW (older): `test_hi_descend` reports nothing (Defect X3)

## What the driver must decide

- D1: row E6 of `test_descend_doors_1228` (registered, `hcases`) pins `-stay` at
  `descend_hierarchy` and the wave browser's walk; issue 1233 has a dated note.
- D2: the quiz topic `The way down` is at six with T's question (see the join section).
- D3: Defect X2 (the undo list after a hierarchical `reroute_net`) is new on the list.

## Repair pass

The second reader's report: `/home/analog/gbs15/driver/verify10_D.md`; the rulings:
`/home/analog/gbs15/R10/rulings10_D.md`. Built: R1 to R4; papers and cards: R5 to R7. The
first cut's binary was kept first (`/home/analog/gbs15/R10/D/p2/xschem`).

What was built:
- R1. `reroute_inst`: the way back to the top where the walk answered no name (the reader's
  F4: the first cut ended at `{1 mid.sch}`, the code before the round at `{0 tb.sch}`).
  `reroute_net`: it stops when `probe_net` answers the empty name; nothing is placed,
  selected or highlighted. (In this pass the step it pushed first was taken back with
  `xschem undo 4 0`; that took a step of the user's when a script had switched undo off
  before the call, and is REPLACED in the last pass: the step is pushed only once the net is
  found. See `## Last pass`.) The calls for a
  net and an instance that are found are untouched (rows R3, R4, green before and after).
- R2. `descend_stay_log_selection()`: after a refused `xschem descend -stay` the session log
  gets `xschem unselect_all` and `xschem select instance {<name>}` (the shape of a selection
  typed as a command), and still no `xschem descend` line. The reader's sessions on the
  pass's build (`rv/alog.sh a walkdel`, `a seldel`): session `instances=13`, log lines
  `{xschem unselect_all} {xschem select instance {xt}} {xschem delete}`, replay
  `instances=13`. A search TYPED in the Command window writes the same two selection lines
  into the session log, and NOT its own typed line (the closing read's run as typed,
  `/home/analog/gbs15/R10/Dv/reh/logs/P_VT.txt`: `select_inst x1.M1` typed, then the Delete
  key: the log ends `xschem unselect_all`, `xschem select instance {x1}`, `xschem delete`,
  and the three lines replay to the session's 25 devices); the Command window does not show
  the two lines under a typed search (my run `reh/logs/D3.txt`). The older twin
  (a device row of the wave browser, row K4) is NOT the same call: its selection is made by
  `wviewer::hier_stay` after the refused way down; it is not cured and has a Limits line.
- R3. `ase::ui::var_find_try` notes the block that refused (`::wviewer::hier_refused`, set by
  `wviewer::hier_walk` after its way back and by `ase::ui::var_find_walk` at a vector
  instance; the walk's answer keeps its shape) and passes the later uses under it over
  without a walk; `ase::ui::var_find_counted` puts their count into the entry of the use that
  met the refusal. The reader's `p_find.tcl` on the pass's build: `passed over=1`, refusal
  sentences 1 (5 before), `4 more uses under xt passed over, not walked to`.
- R4. F9: `hi_descend_other_tab_say` names the sheet of the form's tab and says when that tab
  was closed (a tab is closed only while it is in front: the row closes the form's own tab
  from under the form). F11: `descend_hierarchy` says `Search: no instance '<name>' on
  <sheet>; the walk ends here and nothing was selected.` (four lines). F7, F13: the papers
  and the rows below.
- R5 (not built): Defect X1 with the replay; Limits lines in issues 2037 (a folder that
  cannot be searched; a path of the Windows build), 2038 (where the short form is cut) and
  2039 (a search typed from inside a block).
- R6: every card carries its own start lines; Look D1 quotes the Command window's sentence;
  Confirm C1 to C6; all cards with steps were run as typed again on the pass's build.
- R7: the join section above.

New rows, and how each red was taken:
- On the FIRST CUT, before any change of this pass (the copy as the first cut left it, the
  new rows added first): `run_suites.sh --nogui test_walks_stay_on_the_sheet_2039`: R1 R2 R2b
  F1 F2 F3 K5b red (`r2red_2039_nogui.log`); with `--logdir` on the display arm also F1b F2b
  L1 L1b L2 L3 K5c (`r2red_2039_logdir.log`).
- R2 and R2b are red on the code before the round too
  (`XSCHEM=/home/analog/gopw/src/xschem`, `r2red_before_2039_nogui.log`: four labels placed
  on the bench); R1 is green there (the first cut made it).
- G1b, G1c, G3 of `test_descend_form_marks_refused_file_2037` are a Tcl matter: taken with
  the first cut's binary and the first cut's Tcl (`XSCHEM=/home/analog/gbs15/R10/D/p2/xschem
  XSCHEM_SHAREDIR=/home/analog/gbs15/R10/D/p2/share`, where `share` links the copy's `src`
  and holds `xschem.tcl`, `wave_viewer.tcl`, `ase_window.tcl` of
  `/home/analog/gbs15/R10/snap_D1`): `r2red2_2037_gui.log`.
- Green before and after, by design: R3, R4 (what is found), S7 (a search started inside a
  block ends on the bench, older).
- R2c and R2d were added after the pass's first red run, so I did not see them red; they
  ARE red on the first cut and on the code before the round (the closing read's runs
  `c1_2039_nogui.log` and `bb_2039_nogui.log` in `/home/analog/gbs15/R10/Dv/`: R2c four
  labels placed, R2d a step left in the undo list). R2c says only what holds one level down:
  see Defect X2.

What ran on the pass's build, one at a time, after the last change to a source file
(`batch_r2a.log`, `batch_r2b.log`; `logdir` is the display arm with the action log on):

    nogui rc=0 PASS | test_walks_stay_on_the_sheet_2039 ALL PASS (43 checks)
    gui rc=0 PASS | test_walks_stay_on_the_sheet_2039 ALL PASS (51 checks)
    logdir rc=0 PASS | test_walks_stay_on_the_sheet_2039 ALL PASS (55 checks)
    nogui rc=0 PASS | test_descend_form_marks_refused_file_2037 ALL PASS (21 checks)
    gui rc=0 PASS | test_descend_form_marks_refused_file_2037 ALL PASS (29 checks)
    logdir rc=0 PASS | test_descend_form_marks_refused_file_2037 ALL PASS (29 checks)
    nogui rc=0 PASS | test_short_form_after_yes_2038 ALL PASS (3 checks)
    gui rc=0 PASS | test_short_form_after_yes_2038 ALL PASS (14 checks)
    logdir rc=0 PASS | test_short_form_after_yes_2038 ALL PASS (14 checks)
    nogui rc=0 PASS | test_descend_doors_1228 ALL PASS (31 checks)
    gui rc=1 FAIL | test_descend_doors_1228 1 FAILED (0 passed)
    nogui rc=0 PASS | test_way_down_form_and_attribute_2009 ALL PASS (16 checks)
    gui rc=0 PASS | test_way_down_form_and_attribute_2009 ALL PASS (36 checks)
    nogui rc=0 PASS | test_way_down_not_a_schematic_2010 ALL PASS (29 checks)
    gui rc=0 PASS | test_way_down_not_a_schematic_2010 ALL PASS (34 checks)
    nogui rc=0 PASS | test_way_down_refused_stays_1982 ALL PASS (41 checks)
    gui rc=0 PASS | test_way_down_refused_stays_1982 ALL PASS (48 checks)
    nogui rc=0 PASS | test_more_sentences_in_status_line_1988 ALL PASS
    gui rc=0 PASS | test_more_sentences_in_status_line_1988 ALL PASS
    nogui rc=0 PASS | test_descend_newwin_return ALL PASS
    gui rc=0 PASS | test_descend_newwin_return ALL PASS
    nogui rc=1 NORESULT | test_hi_descend run 1/1 (exit 0 — binary never reported)
    gui rc=1 NORESULT | test_hi_descend run 1/1 (exit 0 — binary never reported)
    nogui rc=0 PASS | test_descend_views ALL PASS
    gui rc=0 PASS | test_descend_views ALL PASS
    nogui rc=0 PASS | test_ase_way_home_three_doors_1983 ALL PASS (2 checks)
    gui rc=0 PASS | test_ase_way_home_three_doors_1983 ALL PASS (20 checks)
    nogui rc=0 PASS | test_ase_find_var_1909 ALL PASS (184 checks)
    gui rc=0 PASS | test_ase_find_var_1909 ALL PASS (296 checks)
    nogui rc=0 PASS | test_startup_quiz ALL PASS (504 checks)
    gui rc=0 PASS | test_startup_quiz ALL PASS (589 checks)
    nogui rc=0 PASS | test_wave_sigbrowser ALL PASS (154 checks)
    gui rc=0 PASS | test_wave_sigbrowser ALL PASS (373 checks)
    nogui rc=0 PASS | test_wave_sigbrowser_i11 ALL PASS (50 checks)
    gui rc=0 PASS | test_wave_sigbrowser_i11 ALL PASS (74 checks)
    nogui rc=0 PASS | test_wave_grid ALL PASS (514 checks)
    gui rc=0 PASS | test_wave_grid ALL PASS (768 checks)
    nogui rc=0 PASS | test_walks_leave_window_1916 ALL PASS (151 checks)
    gui rc=0 PASS | test_walks_leave_window_1916 ALL PASS (212 checks)
    nogui rc=0 PASS | test_undo_kept_across_a_look_2008 ALL PASS (137 checks)
    gui rc=0 PASS | test_undo_kept_across_a_look_2008 ALL PASS (144 checks)
    nogui rc=0 PASS | test_ase_saved_results_1705 ALL PASS (79 checks)
    gui rc=0 PASS | test_ase_saved_results_1705 ALL PASS (92 checks)
    nogui rc=0 PASS | test_registered_banner_1626 ALL PASS (10 checks)
    gui rc=0 PASS | test_registered_banner_1626 ALL PASS (10 checks)
    nogui rc=0 PASS | test_ase_simchoice_1395 ALL PASS (31 checks)
    gui rc=0 PASS | test_ase_simchoice_1395 ALL PASS (31 checks)
    nogui rc=0 PASS | test_fluid_capture_1817 ALL PASS
    gui rc=0 PASS | test_fluid_capture_1817 ALL PASS
    nogui rc=0 PASS | test_home_isolation ALL PASS (123 checks)
    gui rc=0 PASS | test_home_isolation ALL PASS (123 checks)
    nogui rc=0 PASS | test_no_untitled_litter ALL PASS (21 checks)
    gui rc=0 PASS | test_no_untitled_litter ALL PASS (21 checks)

Not a pass, and older in each case: `test_descend_doors_1228` refuses to run on a display by
its own guard; `test_hi_descend` reports nothing on either arm (Defect X3).
`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10d`: `terminators: 2 (want 2); hcases: 342 entries, last=headless/test_no_untitled_litter, dups=0; dcases: 284 entries, last=headless/test_no_untitled_litter, dups=0; quiz: complete=1 questions=307 dups=`.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`; `test_issue_stamp`
on both arms after the papers: ALL PASS (102 checks) on each (`batch_r2c.log`).

## Last pass

The closing read: `/home/analog/gbs15/driver/verify10_D2.md`; the rulings:
`/home/analog/gbs15/R10/rulings10_D2.md` (S1, S2). The pass-2 binary was kept first
(`/home/analog/gbs15/R10/D/p3/xschem`); the change is Tcl alone, so the binary is the same.

S1, the one change (`reroute_net`, `src/xschem.tcl`): the undo step is pushed only ONCE THE
NET IS FOUND; a call that finds nothing pushes nothing and takes nothing back. The pass-2
lines that read `xschem get level_moves` and ran `xschem undo 4 0` are gone. How the found
cases stay what they were:
- a net asked on the sheet in view at the top level (no dot in its name, level 0: `flat`):
  no way down or up can happen, so `xschem push_undo` after `probe_net` lands on the same
  sheet with the same content as the push that came first before, with undo as the caller
  left it; `xschem set no_undo 1` follows it, as before, ahead of the labels;
- any other call sets `xschem set no_undo 1` before the walk, as before, and pushes
  nothing: the step pushed first before was lost with the list at the first way down or up
  (Defect X2), so its absence changes nothing that can be read.
The stop lets go of the selection only where the walk made one (not `flat`); a call on the
sheet in view leaves the user's selection alone, as before the round.

Measured with the closing read's probes on the last build (copies in
`/home/analog/gbs15/R10/D/rv/`, logs `rv/logs/n_r1b.P`, `n_r1.P`, dump `rv/n_r1_dump.txt`):
- its case (`p_r1b.tcl`): a device deleted by a click and the Delete key, `xschem set no_undo
  1`, `reroute_net NOSUCH NEW` or `reroute_net xt.IN NEW`: `instances=12` after the call (the
  device stays deleted), `u,u,U,U` = `13 13 12 12`, as on the code before the round (pass 2:
  `instances=13`, `13 13 13 13`);
- its 58 rows of `p_r1.tcl`: the rows and the sheet dumps of the FOUND cases (`reroute_net IN
  NEW` on the bench, `x1.A` one level down, `xm.xb.A` two down, `reroute_inst R1 name P`) are
  identical to the code before the round and to pass 2. Against pass 2 only the rows `k2` of
  the calls that find nothing differ: `14 14 13 12 12` where pass 2 and the code before had
  `14 14 13 13 13`: the step that waited for Shift-u is KEPT now (the reader's F2, settled
  by the same change).

Rows (`test_walks_stay_on_the_sheet_2039`, group R), and how each red was taken:
- R5, R5b (a hand's Delete, undo switched off by a script, a `reroute_net` that finds
  nothing: flat, and through the refused block): RED on the pass-2 build, the rows added
  first and the copy as pass 2 left it (`run_suites.sh --nogui`, `r3red_2039_nogui.log`: `{0
  1 1 {1 0 1 1}}`, the deleted device back on the sheet). On the code before the round
  (`XSCHEM=/home/analog/gopw/src/xschem`, `r3before_2039_nogui.log`) R5 is green (the sheet
  and the list were left alone there) and R5b red (three labels placed on the bench).
- R6 (the same with undo on): green on pass 2 and now; red on the code before the round (its
  empty step on top: `{0 1 0 0}`).
- R7 (a net that is found, after a hand's edit, with its undo walk `{0 1 0 3}`): green on the
  code before the round, on pass 2 and now: the found case as it is.
- R2 to R2d, R3, R4 hold as they were.

S2, papers and cards:
- `doc/claude/TEST_LESSONS.md`: the lesson says what the tab-closing command answers (0 when
  it closes the tab in front, 1 and nothing closed for a tab that is not in front).
- This receipt: a search typed in the Command window writes the two selection lines into the
  log and not its own typed line; R2c and R2d are red on the code before and on the first
  cut; item U is committed as `f2928cd00` and no line of it meets mine (the join section
  lists what it touches).
- "The walk ends here" is read on the bench after `select_inst` and `probe_net` went back to
  the top: issue 2039 and Confirm C2 say where; Confirm C6 says `x1` is left selected after
  `reroute_inst`.
- Issue 2039's Limits: the redo steps after `u` (a found net's labels drop them, as any edit;
  a call that finds nothing keeps them now); the two things a replay still cannot do (a name
  with a brace that is not closed; the device row of the wave browser).
- Defect card X1 has its own start lines and says that the chooser's filter `Action logs
  (.log)` hides `Xschem.log.<n>`: the hand picks `All files`.
- Confirm C6 was run as typed again on the last build (`reh/logs/C6.txt`: the title without
  `*`, nothing placed or selected after `reroute_net`; `x1` selected after `reroute_inst`;
  Quit asks nothing; the copy gone after the last line). The other cards' steps did not
  change.

What ran on the last build, one at a time (`batch_r3a.log`, `batch_r3b.log`, `batch_r3c.log`;
`logdir` is the display arm with the action log on):

    nogui rc=0 PASS | test_walks_stay_on_the_sheet_2039 ALL PASS (47 checks)
    gui rc=0 PASS | test_walks_stay_on_the_sheet_2039 ALL PASS (55 checks)
    logdir rc=0 PASS | test_walks_stay_on_the_sheet_2039 ALL PASS (59 checks)
    nogui rc=0 PASS | test_descend_form_marks_refused_file_2037 ALL PASS (21 checks)
    gui rc=0 PASS | test_descend_form_marks_refused_file_2037 ALL PASS (29 checks)
    logdir rc=0 PASS | test_descend_form_marks_refused_file_2037 ALL PASS (29 checks)
    nogui rc=0 PASS | test_short_form_after_yes_2038 ALL PASS (3 checks)
    gui rc=0 PASS | test_short_form_after_yes_2038 ALL PASS (14 checks)
    logdir rc=0 PASS | test_short_form_after_yes_2038 ALL PASS (14 checks)
    nogui rc=0 PASS | test_descend_doors_1228 ALL PASS (31 checks)
    nogui rc=0 PASS | test_undo_kept_across_a_look_2008 ALL PASS (137 checks)
    gui rc=0 PASS | test_undo_kept_across_a_look_2008 ALL PASS (144 checks)
    nogui rc=0 PASS | test_startup_quiz ALL PASS (504 checks)
    gui rc=0 PASS | test_startup_quiz ALL PASS (589 checks)

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10d`: `terminators: 2 (want 2);
hcases: 342 entries, last=headless/test_no_untitled_litter, dups=0; dcases: 284 entries,
last=headless/test_no_untitled_litter, dups=0; quiz: complete=1 questions=307 dups=`.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. Waits on load in
this pass: none.

Not done: Defect X1's chooser step was not pressed (read in `replay_action_log_dialog`);
no row of mine switches the undo engine for `reroute_net` (the reader's rows `memory undo`
and `40 steps pushed before` of `p_r1b.tcl` read the same on the last build as on the code
before the round for `reroute_net NOSUCH NEW`; for `reroute_net xt.IN NEW` the code before
placed its labels and the last build places nothing).

## Files changed

`git status --short`:

     M doc/claude/TEST_LESSONS.md
     M doc/claude/issues/1233-three-scripted-hierarchy-walks-still-use-the-bare-verb.md
     M src/actions.c
     M src/ase_window.tcl
     M src/scheduler.c
     M src/startup_quiz_bank.tcl
     M src/wave_viewer.tcl
     M src/xschem.h
     M src/xschem.tcl
     M tests/headless/test_descend_doors_1228.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2037-the-descend-form-marks-a-schematic-file-that-the-way-down-will-refuse.md
    ?? doc/claude/issues/2038-after-yes-at-the-own-schematic-question-the-status-line-says-what-was-done-first.md
    ?? doc/claude/issues/2039-three-walks-that-a-hand-starts-stay-on-the-sheet-where-a-blocks-schematic-cannot-be-opened.md
    ?? doc/claude/left_1915_batch/CREW_BRIEF.md
    ?? doc/claude/left_1915_batch/receipts/R10-D-fix.md
    ?? tests/headless/test_descend_form_marks_refused_file_2037.tcl
    ?? tests/headless/test_short_form_after_yes_2038.tcl
    ?? tests/headless/test_walks_stay_on_the_sheet_2039.tcl
