# R12-OPT — issue 2354: the devices' operating points at chosen times of a transient (`infotimes`) in ASE-L, and `Transient Operating Points` in Results > Annotate

Builder's receipt. Copy: `/home/analog/g15opt` (a linked worktree at `0db0b33c3`; nothing
committed by this item). Hand decks, logs, probes and the suites' outputs:
`/home/analog/gbs15/R15/OPT/p1/`. Suite: `tests/headless/test_ase_tran_infotimes_2354.tcl`.
Issue file: `doc/claude/issues/2354-ase-l-transient-operating-points-at-times-infotimes.md`.

## Procs changed and added (full names)

**Added, `src/ase.tcl`:** `ase::itimes_field`, `ase::itimes_on`, `ase::itimes_read`,
`ase::itimes_line_words`, `ase::itimes_spentby`, `ase::itimes_outside`, `ase::itimes_says`,
`ase::itimes_read_offences`, `ase::itimes_feature_offences`, `ase::itimes_rows`,
`ase::itimes_refusals`, `ase::itimes_words`, `ase::itimes_path`, `ase::itimes_tmp_path`,
`ase::itimes_file_of`, `ase::itimes_scan`, `ase::itimes_times`, `ase::itimes_fmt`,
`ase::itimes_index`, `ase::itimes_op_path`, `ase::itimes_op_is`, `ase::itimes_op_write`,
`ase::itimes_report`, `ase::backend::ngspice::tran_infotimes` (and its line in the adapter's
table of hooks, `tran_infotimes`), `ase::backend::ngspice::snapshot_lines`.

**Added, `src/ase_window.tcl`:** the form: `ase::ui::chana_itimes_field`,
`ase::ui::chana_itimes_under`, `ase::ui::lbl_itimes_hint`, `ase::ui::chana_itimes_say`,
`ase::ui::chana_itimes_apply`, `ase::ui::chana_itimes_tip_text`,
`ase::ui::chana_itimes_tip_motion`, `ase::ui::chana_itimes_tip_attach`,
`ase::ui::itimes_summary`; the entry: `ase::ui::lbl_annot_top_menu`, `ase::ui::annot_top_src`,
`ase::ui::annot_top_stat`, `ase::ui::annot_top_stale`, `ase::ui::annot_top_is`,
`ase::ui::annot_top_time`,
`ase::ui::annot_top_suffix`, `ase::ui::annot_top_forget`, `ase::ui::lbl_annot_top_none`,
`ase::ui::lbl_annot_top_nodesign`, `ase::ui::lbl_annot_top_notime`,
`ase::ui::lbl_annot_top_stale`, `ase::ui::lbl_annot_top_noask`,
`ase::ui::lbl_annot_top_failed`, `ase::ui::lbl_annot_top_up`, `ase::ui::lbl_annot_top_down`,
`ase::ui::annot_top_refuse`, `ase::ui::annot_top_picked`, `ase::ui::annot_top_ask`,
`ase::ui::annot_top_ask_cancel`, `ase::ui::annot_top_ask_ok`, `ase::ui::annot_top_show`,
`ase::ui::annot_top_attach`, `ase::ui::annot_top_off`, `ase::ui::annot_top_here`; and the two
namespace variables `ase::ui::topview` and `ase::ui::topwin`.

**Changed, `src/ase.tcl`** (each by a few lines, nothing reordered):

- `ase::backend::ngspice::analysis_types`: one field, `infotimes`, last in the `tran` entry, and
  its comment.
- `ase::analysis_emit_check`: two blocks, each a `catch` round one call
  (`ase::itimes_read_offences` behind issue 2334's block in the part that needs no bench;
  `ase::itimes_feature_offences` behind issue 2334's in the part that has the bench).
- `ase::preset_answer_run`: its condition also asks `ase::itimes_rows`, so that a bench whose
  only use of the executable's answer is this field asks for it.
- `ase::backend::ngspice::render_deck`: `ase::itimes_refusals` joins the refusals of its head;
  the word is appended behind the schedule's words (`ase::itimes_words`); the lines of
  `## Join` below.
- `ase::run_deck`: three deletes before the run, behind the checkpoint's own (the file, the name
  beside it, the file of one point).
- `ase::run_done`: one caught call of `ase::itimes_report`, behind `ase::reconcile_report`.
- `ase::saved_artifacts`: the extension `infotimes` joins the list of what Save copies.

**Changed, `src/ase_window.tcl`:**

- `ase::ui::build`: the fourth checkbutton of Results > Annotate.
- `ase::ui::annot_menu_sync`: the fourth entry's state and tick.
- `ase::ui::annot_ensure_loaded`: asks `ase::ui::annot_top_here` in front of its own question.
- `ase::ui::refresh_status`: the `State:` segment ends with `ase::ui::annot_top_suffix`.
- `ase::ui::close`: the session's record of the entry goes with the session.
- `ase::ui::chana_field_row`: one call of `ase::ui::chana_itimes_field`.
- `ase::ui::chana_show`: the rows of `ase::ui::chana_itimes_under` at both places a field's row
  is made, and `ase::ui::chana_itimes_apply` at the build.
- `ase::ui::arg_summary`: `ase::ui::itimes_summary` behind the schedule's summary.

**Added, `src/op_annot.tcl`:** `op_annot::_tcaption_here` (the time recorded for the file this
window paints from, or nothing; it asks the window one read-only question under a `catch`) and
the namespace array `op_annot::tcaption`.

**Changed, `src/op_annot.tcl`:** `op_annot::text` (the row `time = <t>` in front of a block
while `op_annot::_tcaption_here` answers a time; the proc itself asks the window nothing new,
see F6).

**No C file changed**; nothing was built.

## What is built

The issue file's `What it is now` is the description; in short:

- **The field** `Operating points at times (infotimes):` is the last entry of the transient's
  form (Analyses > `Choose…`, `tran`), under the rows of `Dynamic Parameter`, with a line under
  it that says what the entry is for or reads the list back, names before any run the times the
  run will not reach (where the stop time is a plain number), or gives the first reason for
  which the list cannot be read. Offered where the executable states
  `capability.tran-infotimes` (`ase::sim_features`), greyed with the sentence of
  `ase::feature_why_not` elsewhere; a state that carries times is refused at every door that
  writes or shows a deck, in one sentence that names both cures.
- **The deck** carries `infotimes=[...]` behind the tran line's own words and writes the
  simulator's second plot into `<run directory>/<cell>_ase.infotimes`, in the checkpoint loop
  and at the end of the transient's block.
- **After the run** the designer is told the simulator's own lines about the word and at how
  many of the named times the points were kept (`ase::itimes_report`).
- **Results > Annotate > `Transient Operating Points`** asks which kept time (one: no question;
  none: one sentence with the cure) and puts its values on the schematic through a file of one
  point made from the chosen row; the time is the first row of every device's block and stands
  behind `State:` in the status bar.

### The six lines measured first (hand decks in `p1/m/`, logs beside them)

1. **Plot** (`m1.cir`, fork): `tran 0.1n 20n infotimes=[2n 5n 12n 30n]` ends with status 0,
   `Warning: infotimes: 1 of 4 times are outside the run and are dropped, the first of them
   3e-08 s`, `Run: infotimes 3 of 3 times, vectors 15, devices 4, plot info1`; the second plot is
   never the current plot; the transient's own `write` holds `Transient Analysis` alone.
2. **File**: `write <file> {$infotimes_plot}.all` is byte for byte what `setplot` and a bare
   `write` give (`cmp` same) and leaves the current plot alone; the names are an operating
   point's (`i(@d1[id])`, `@d1[gd]`, `v(@d1[vd])`, `v(out)`, `i(v1)`), `time` is the scale.
3. **Checkpoint pieces** (`m4.cir`, `stop after` 50/100/150/200 points, four times): one plot
   `info1` throughout, holding 1, 2, 3, 3 rows at the stops and 4 at the end; the current plot is
   the transient's at every stop.
4. **Stop**: not made by hand (a Stop is the end of the process; `ngspice -b` has nothing to
   catch it). Through ASE-L, row P10: a transient of 40 ms at 1 ns steps, stopped when the first
   named time (100u) was on disk, keeps that time and not the second (39.9m).
5. **With a temperature schedule on the line** (`m3.cir`): `tran 10u 2m param=temp
   param_vec=[0 27 1m 127] infotimes=[0.5m 1.5m]` and `tran 10u 2m uic infotimes=[0.5m 1.5m]
   param=temp param_vec=[0 27 1m 127] param_step=100u` both run and keep both times (the node
   reads 1.0 then 1.1, and 1.04 then 1.1); a third transient without the word removes the
   variable.
6. **Stock 45.2** (`m1.cir`, `m5.cir`): `Error: unknown parameter on .tran - ignored`, the
   analysis is not run, status 1; with `uic` on the line it runs with not one word about the
   list and keeps nothing.

`ngspice --features` of the fork build (`p1/m/features.fork.txt`): `capability.tran-infotimes=1`,
`capability.tran-infodevices=1`, `capability.tran-temp=1`, `limit.tran-words=none`.

### How the snapshot travels with the results

The file is beside the results file and is named from it (`ase::itimes_file_of`). The run
deletes the one of the run before it; Results > Save copies it (`ase::saved_artifacts`, row K7;
row A11 saves a result, changes the live file and reads the saved one's values); a saved result
in view names its own (`ase::ui::annot_top_src` goes through `ase::result_state`); Delete removes
the folder that holds it; Load State does not touch the run directory. The file of ONE point
that the schematic reads is made in the session's own run directory (path from
`ase::session_state`), never in a saved folder (row A11 lists the saved folder before and
after).

### How the fourth entry lives with the three

It owns no bit of the mask. It chooses which result bits 0 and 1 show: ticked, the values of the
chosen time (and it turns `Operating Point info` on through `ase::ui::annot_apply`, the one
writer of the mask: row B10 of `test_annot_show_menu` still finds one writer); unticked, the
run's operating point. Why: a kept time's values are an operating point, and a symbol has one
place where its operating point is drawn; a fourth bit would need a second set of texts on
every symbol or two results in one text.

## The rows and how each was seen red

`tests/headless/test_ase_tran_infotimes_2354.tcl`, registered in `hcases` and `dcases` of
`tests/run_regression.tcl`, each as a line of its own in front of the last entry.

Seen red on the Tcl of the commit before as a share folder (`p1/share_before`: `git show
HEAD:src/ase.tcl`, `HEAD:src/ase_window.tcl`, `HEAD:src/op_annot.tcl`, links for every other
file; `XSCHEM_SHAREDIR`), display arm, the suite as it stands, 12:14
(`p1/red_before.display.rows`; the same figures as at 11:58, before rows U2d and A15 were
written): **37 lines `FAIL`, 7 lines `ok`**. Red: F1 to F7, D1, D2, D3,
D3b, D5, D6, D7, D8, N1, N1b, N1c, N2, N3, O2, K1 to K8, A1, then section A raises at its first
use of the entry (`invalid command name "ase::ui::annot_top_show"`: rows A2 to A15 are not
reached), P1, P2, then section P raises the same way (P3 to P11 not reached), S1, U2, then
section U raises at the form's entry (`invalid command name ".ase4.chana.form.infotimes"`: U2c
to U19 not reached). The seven that hold on both sides say what is unchanged: D4 (a transient
with no list has nothing of this in its deck), N4 (a state keeps the key), N5 and S2 (with the
field empty the bench runs), O1 (the states of before are read), U1 (the fixture opens), U2b
(the form's buttons are on the screen).

Rows that were red on the first cut of the code and are green now (each a repair of this
item, made before the first whole green run): K3 (a file cut short read as whole: F3 below),
and the rows written for parts added on a second look at the build, each seen red by its
sentence or proc not being there before the part was written: A3b (the door takes `5n`), A9b
(the entry in a session with no window says which door takes a time), A13b (kept points of an
earlier run than the deck on disk are refused), A15 (the time over a block is asked for by a
proc of its own: written with the repair of F6). Row U2d (the form with the rows of the dynamic
parameter in it keeps its buttons on the screen) was green at its first run: on the code before
it is not reached, and it was never seen red by itself.

**The two values that differ** (row P3, fork build, through ASE-L, the diode `D1` of the suite's
bench at two times of one run): at 2n `id = 14.89n`, `gd = 575.8n`; at 12n `id = 34.8f`,
`gd = 1.894p`. Each equals what the simulator itself prints for that time from its second plot
(the deck ASE-L wrote, copied into another folder with one `print` line more): `1.489243e-08` and
`5.757643e-07` at `2.000000e-09`; `3.480423e-14` and `1.893994e-12` at `1.200000e-08`. Row P4
reads the diode inside the subcircuit the same way, one level down.

## Join

- **The checkpoint loop of `ase::backend::ngspice::render_deck`.** Above the loop, behind the
  `foreach _ckl [concat $_ck_pre $_ck_spre $_ck_fpre]` block: `set _it_ck {}` and, for a row
  with a list, `set _it_ck [snapshot_lines $state]` with its escapes appended above the loop.
  Inside the loop, between `lappend lines "    shell mv -f $_ck_st $_ck_sf"` and
  `lappend lines {    set appendwrite}`, only for a row with a list, four deck lines:
  `    if $?infotimes_plot` / `      write <tmp> {$infotimes_plot}.all` /
  `      shell mv -f <tmp> <file>` / `    end`. Nothing else of the loop is touched (row D6: the
  checkpointed deck with a list holds every line of the same deck without one).
- **The end of a row's block in `render_deck`**, behind the `event_lines` block: six deck lines
  for a row with a list.
- **`render_deck`'s line of an analysis**: `ase::itimes_words` behind `ase::tsched_words`.
- **The adapter's table of hooks**: `tran_infotimes` behind `tran_schedule`.
- **`tests/run_regression.tcl`**: `"headless/test_ase_tran_infotimes_2354"` in `hcases` and in
  `dcases`, each in front of `"headless/test_no_untitled_litter"]`.
- **`src/startup_quiz_bank.tcl`**: the entry `ase-tran-infotimes` behind `ase-tran-temp-schedule`
  (topic `ASE-L Choose Analyses`).
- **Six suites of other issues, the rows that pin a list this item lengthens** (F2):
  `test_annot_show_menu` B11 (the submenu's entries: the fourth is in the list),
  `test_ase_window` W1a18b (the same list read from the session window),
  `test_ase_accuracy_preset_2333` S1 (the transient's fields: `infotimes` is the last),
  `test_ase_core` GR8 (the registry's kinds: `times`), `test_ase_trnoise_gui_1467` (its stand-in
  adapter names the hook `tran_infotimes`, as it names `tran_schedule`),
  `test_ase_saved_results_1705` SVR-D1 (`ase::ui::annot_top_src` and `ase::ui::annot_top_stale`
  are readers) and SVR-D2 (`itimes_path` copy, `itimes_tmp_path` never).
- **`src/op_annot.tcl`**: `op_annot::_tcaption_here` in front of `op_annot::_db_key`; in
  `op_annot::text` two lines in front of the width pass and one line that writes the row.

## Not built, and what each would take

- **A field for the devices (`infodevices`).** The fork states `capability.tran-infodevices=1`.
  A second entry under the first (`snap devices` in the registry, a second word through the same
  hook and the same refusals), and a reader of device names that follows the netlist's
  hierarchy and spelling, as the operating point's save cards do (`op_annot::save_cards`).
- **A Print door** (ADE-L prints the kept points). A form beside Results > Print that lists the
  variables `ase::itimes_scan` gives against the kept times; nothing of the reader is missing.
- **A device value against the listed times as a curve.** The file is a results file of one
  plot with `time` as its scale; the waveform viewer's reader takes plots by their names
  (`read_dataset`'s arms), so it needs an arm for `Infotimes Snapshot` and a door in the viewer.

## Cards

The choices made in the build, in the repair pass and in the last small pass that a designer
can see, each a line of its own, as they stand after the last small pass (`pass` marks the
repair pass, `last` the last small pass, `one more` the pass after it; cards 33 to 42 are the
built choices of those and of the pass after the join read, and say what was asked, what I
chose, why, and how it is undone; cards 43 to 48 are those of the small pass of 19 December). Each is an entry of the issue
file's `Open` or `Limits` where a designer would notice it.

1. The label `Operating points at times (infotimes)`; the hint line and the tool-tip's words.
2. The field is the last of the transient's form, under `Dynamic Parameter`, not among the
   advanced fields.
3. Numbers only: no design variable, no expression. The refusal names the cure (pass). The
   user's to rule (issue file, Open 3).
4. A comma between times is refused, not taken as a separator, and the refusal says to use
   spaces and a decimal point (pass).
5. A time named twice is one time, in its first spelling: in the line read back, on the deck's
   line and in the count after the run (pass).
6. A file of its own beside the results file (`<cell>_ase.infotimes`), not a plot inside the
   results file.
7. The values reach the sheet through a file of one point made in Tcl
   (`<cell>_ase.infotimes.op` in the session's run directory); it stays there after an untick
   until the next run deletes it.
8. The fourth entry owns no bit of the mask, turns `Operating Point info` on, and unticked
   gives the run's operating point back.
9. The time is seen as a first row `time = <t>` of every device's block, behind `State:` in the
   status bar, and in the sentence; not beside node voltages and branch currents; a sheet with
   no device block shows it only in the status bar; the schematic window is not raised.
10. The tick and the status bar's words are one answer, "the values are on the sheet": off while
    the design's window shows another sheet and while the mask shows nothing of an operating
    point (pass). The status bar follows at the menu's posting and when the session window gets
    the keyboard, not at the instant a key of the schematic changes the mask.
11. The question is a small modeless form with a list, the last kept time chosen, and `OK`,
    `Apply`, `Cancel` (pass: `Apply`). `Apply` leaves the list up with the applied time chosen
    (the list keeps its row by itself) and gives the keyboard back to the list (last: card 39);
    `Cancel` leaves what `Apply` put up; with one kept time nothing is asked; in a session with
    no window the entry names `ase::ui::annot_top_show <key> <seconds>`.
12. The entry picked while it is ticked unticks (a tick is a tick), closes a list that is up,
    and says one sentence, a note (pass: the sentence).
13. A list left up over a newer result: `Apply` and `OK` are refused with the times that result
    holds, and the list is closed (pass).
14. One file per run: the kept points of the last transient of the bench that named times, or
    none where that one reached none; it removes the earlier one's file before it runs (pass).
15. After a run two kinds of line are said (the simulator's own, quoted; the count and the
    door); the count's sentence says `before it failed` / `before it was stopped` where the run
    did not finish, and after a point of a campaign it names the point's folder and no door
    (pass).
16. Where the executable does not have the feature, an entry that holds times stays live so
    that it can be emptied; emptied, it is greyed when the keyboard leaves it.
17. Under the greyed entry the reason is ONE line that names the field above where that field
    says the same reason; whole where no field above says it (pass).
18. The line under the entry lists at most eight times and then `…`.
19. A time is matched to a kept one at twelve significant digits (`ase::itimes_index`).
20. The entry can be pressed where a stopped run left kept points and no results file.
21. The refusals ride on the tokens `schedule` and `preset` that the doors already keep for
    issue 2334's part (`ase::analysis_door_offences` is unchanged).
22. The tip-of-the-day question is in the topic `ASE-L Choose Analyses`.
23. Kept points of an earlier run than the deck now on disk are refused with the sentence the
    results file of such a run gets (`ase::ui::annot_top_stale`), and values that were up go off.
24. `ase::ui::annot_top_show` takes a time as the form writes it (`12n`) as well as in seconds.
25. The field's kind in the registry is a new one, `times`.
26. The row `time = <t>` is asked for by a proc of the drawing's module
    (`op_annot::_tcaption_here`) that ASE-L's record feeds.
27. THE NUMBERS ON THE SHEET ARE THE RESULT IN VIEW'S, OR THEY GO, at the end of a run that
    failed or was stopped, at Session > Load State and at the end of a run of another session
    window on the same results file: for the fourth entry AND for `Operating Point info` / `DC
    Node Voltages` (pass). For the older two this changes what a designer saw before this item:
    after a failed run the sheet is blank where it used to keep the run-before's numbers.
28. The entry that goes off for want of a result says `no result is in view now` (pass).
29. One design window shows one result: where another session window's values (its pick, or
    the result of its run) take this session's kept time off the schematic, this session says
    so once, as a note (pass). Only where the other window did put its own result there
    (last: card 37).
30. The other session windows on the same results file are asked in front of the window whose
    run ended, so that each says its own reason (pass).
31. The session log: the list's opening writes one line, `set ::ase::ui::annot(<key>,top) 0`
    (the line of the entry's tick; given again it changes nothing), and not the entry's call,
    which given again would open the list (last: said as it is; row U20b); `OK` and `Apply`
    write `ase::ui::annot_top_show <key> <time>`; an untick and a pick with one kept time stay the
    two lines of the menu's wrapper (pass).
32. A second xschem on the same run directory is not told: a Limit (issue file, Limit 5).
33. THE KEYS `6` AND `Alt-6` AFTER A DOOR PASSED WITH ANNOTATION OFF (last). Asked: the numbers
    of the run before must not come back at the key, cured at the key, the run's end untouched.
    Chose: the key asks the session (`ase::ui::annot_put_gone`); a file a session put on the
    window itself that is not its result in view any more is taken off; where the session has
    no results now NOTHING IS LOOKED FOR IN ITS PLACE (not the schematic's own
    `<simulation folder>/<cell>.raw` either), the sheet shows nothing, the key's switch stays on
    as it does over a file that is older than the circuit, and one sentence names the cure, on
    the status line and in the Command window. Why: a blank sheet with its cure is never wrong
    data. Undo: the three blocks marked `issue 2354` in `cadence::annot_mode` and the proc.
34. Two sentences, by cause (last). Asked: one sentence that names the cure (run again; run it,
    or load its results). Chose: `… they are from an earlier run, and this state has no results
    now (a failed or stopped run leaves none). Run the simulation again.` where the session's
    results would be where the file was, and `… they are from another run directory, and the
    state loaded now has no results in its own. Run it, or load its results.` where they would
    be somewhere else. Why: the cure differs. Undo: one arm of `cadence::_annot_msg`.
35. Where the session has ANOTHER result in view, the key shows that one (last; not asked, seen
    while measuring). Annotation off, then a state loaded that has results in another run
    directory, or a run that ended well with a kept time up: the key showed the state-before's
    numbers, and the kept time of the run before under its tick. Chose: the file goes the way of
    a database that is out of date and the key puts the result in view up with its unchanged
    line `Loaded results from <file>`; a kept time's tick goes off with the entry's sentence
    (one more: card 41).
    Why: the same cause, one line in the key. Undo: `if {$gone ne {}} { set live 0 }` asks for
    `run` and `state` only.
36. The file that the key puts up for a session is the session's from then on (last; not asked,
    seen while measuring). `6` with no entry of the menu ticked put the session's results up;
    the next run failed with annotation ON and the numbers stayed (before the repair pass and
    after it: the record of the repair pass was written by the menu's door alone). Chose: the
    key tells the session (`ase::ui::annot_put_note`) where it puts up the file the session
    offered. Why: ruling 1's rule through the key. Undo: that one line; row R17 turns red.
37. A session that has nothing of its own to put leaves another session's kept time (last).
    Asked: the other session is told and its file dropped only where the asked session then
    puts its own result. Chose: "nothing to put" is no results file in view, or one older than
    the circuit on screen (`ase::has_results`, the predicate that greys the menu's three
    entries); a one-point file that NO session's record names (the entry just unticked, its
    session closed) still goes, or an untick with no results would leave the values up. Undo:
    the three lines in the last arm of `ase::ui::annot_top_here`.
38. On one run directory a peer's stopped run that kept the shown time leaves the first
    window's values, made again from what the run left, tick and all, and nothing is said
    (last; follows from card 37 and the repair pass's order of asking): as with one window.
39. `Apply` no longer selects the applied row again (last). Asked: a row that sees it, or the
    line out. Chose: the four lines out (the list keeps its row; no difference could be driven)
    and the keyboard's return to the list kept, with row U21c. Undo: put the lines back.
40. THE STATUS LINE HOLDS A SHORT FORM of the key's two sentences (one more). Asked: a short
    form that names the cure and fits the label; the whole sentence stays in the Command window.
    Chose: `Values of an earlier run taken off. Run the simulation again.` and `Values of
    another run directory taken off. Run it, or load results.`, with no first sentence of what
    the key switched on (the sheet shows it). Why: the label shows about a quarter of the whole
    sentence, and the cut fell in front of the cure. Undo: `cadence::_annot_gone_short` and the
    two lines that use it; the whole sentence goes back to the status line.
41. Where the key takes a kept time off for another result in view, the entry says why (one
    more). Asked: the entry's sentence with a reason of its own. Chose: `… a newer result is in
    view; tick the entry again to see that time of the new run.` where the new run kept the time
    too, `… another result is in view; tick the entry again to see that time of it.` where
    another result that holds it came in view, and the entry's unchanged reasons where the
    result does not hold the time; a note, said once, in front of the key's line; the values
    are not made again at the key. Undo: the block under `if {$why eq {other}}` in
    `ase::ui::annot_put_gone`.
42. Where `Operating Point info` is on by the fourth entry's own doing and the result holds no
    operating point (a bench of a transient alone), the sentence about the results file (`ase:
    could not put the results from … onto the schematic …`) is not said (after the join read).
    Asked: one sentence at the untick, which says why; the error still heard by a designer who
    ticks `Operating Point info` themselves. Chose: held back at the one place that sentence is
    said (`ase::ui::annot_ensure_loaded`), by a note of who switched the display on
    (`ase::ui::annot_top_unasked`), so it is also not said where the entry goes off at a door
    and at the end of later runs (measured before: once after every run), until the designer
    ticks or unticks `Operating Point info` or a key of the schematic switches it off. The
    untick's note ends `…, and the result in view holds no operating point to show in its
    place.` Undo: the block in `ase::ui::annot_ensure_loaded`.
43. WHAT THE ENTRY SAYS OF A RESULT THAT KEPT NOTHING IS READ FROM THE RESULT (19 December).
    Asked: the cure that fits what is known of the result in view, its own run and not the
    form's present row; where nothing is known, one sentence with both cures. Chose: the state
    the run was made from (written beside the deck, copied by Save) for what it named, and the
    last line of its log for how it ended; the session's own mark of a stopped run is not
    asked (in memory only, and a run that a script starts does not reset it). Six texts
    (`ase::ui::annot_top_none_says`). Undo: let that proc return its second text always.
44. THE ENTRY GOING OFF OVER SUCH A RESULT SAYS THE WHOLE TEXT, reason and cure, behind `went
    off the schematic:` (19 December). Asked: both places say the same thing for the same
    result. Chose: the same words to the last period, so the sentence of an entry that goes off
    is as long as the entry's own refusal. The other way: the reason alone there (`…: its run
    was stopped before the first of the 2 times it named, 1.5m, was written.`) and the cure
    only at the entry. Undo: the two callers in `ase::ui::annot_top_here` and
    `ase::ui::annot_put_gone` cut the text at its first period.
45. A LOG WITH NO CLOSING LINE READS AS A RUN THAT IS UNDER WAY (19 December): `… its run has
    not written the first of the 2 times it named, 1.5m. Let the run go on past 1.5m and pick
    the entry again (the times are written at a checkpoint and at the transient's end), or name
    an earlier time … and run again.` Not asked by name: the entry
    can be picked while the run goes on, and "run again" alone would be the wrong cure there.
    Amended the same day: that text only while a run of the session's results file is under
    way in this xschem; with no closing line and no run under way (an xschem that ended during
    the run) it is `… its run did not end before the first of the 2 times it named, 1.5m, was
    written. Run again and let the run go on past 1.5m, or name an earlier time … first.`
    (Limit 13 says what stays: a run another xschem makes in that folder.)
46. A RUN THAT ENDED WELL AND KEPT NONE OF ITS TIMES, WHERE THE ROW CANNOT TELL THAT THEY LIE
    OUTSIDE (a stop time that is no plain number), is not said to have them all outside: `…
    its run ended without keeping any of the 2 times it named (the simulator drops a time
    below 0 or later than the stop time, and 0 with initial conditions). Name times within the
    run …` (19 December).
47. "THE TIMES LIE OUTSIDE THE TRANSIENT" AFTER A RUN THAT DID NOT FINISH is said for a run
    that failed and for one that was stopped, and also where an analysis that the deck writes
    IN FRONT of the transient failed (the transient did not run): the row puts every time
    outside, so no run of it keeps one (19 December). By the row where its stop time is a plain
    number; else by the simulator's own warning, taken only where one analysis of the bench
    names times (Limit 14). The two sentences of a run that failed, or was stopped, before its
    times are not reworded. Undo: the first `elseif` of the three in `ase::itimes_report`.
48. A SESSION WITH NO SESSION WINDOW ASKS THE SHEET'S QUESTION AT THE END OF EVERY PLAIN RUN OF
    ITS RESULTS FILE: one that ended well, one that failed, one that Stop ended (19 December).
    Asked: the clearing of a session window's run, without a window. Chose: at the run's end
    and at idle, as the window's; only sessions that have no window and hold a record of
    numbers they put on a sheet, and not the one whose own callback ends the run (it asks
    there: asked twice, a results file that cannot be put up would be named twice). Not asked:
    a session that has a window and whose run a script starts (Limit 15). A question that is
    still waiting when the session's next run is under way is not asked then (a script that
    does not turn the event loop between two runs; found by row P5, red on the cut without
    it): that run's end asks. Amended the same day: a session WITH a window is asked too,
    where the run's own callback does not ask it (a run of its session that a script starts,
    a run of a second session with no window on the same results file); the session whose own
    callback ends the run, and the session windows beside it on the file, are left to that
    callback, so nobody is asked twice (Limit 15 says what stays). Undo: the block in
    `ase::run_done`.

## What I searched (point 76)

`/usr/bin/grep -rli 'infotimes\|Transient Operating Points'` over `doc/claude/issues` and
`sh tests/headless/owed.sh show` (read only), 18 December: no open issue and no owed entry
names the subject, a question the user kept about it, or a ruling on the Annotate submenu's
entries that this build would overrule.

## For the blog post (not written by this item)

**The bench of the tree**: `sky130A/xschem_libs/sky130_tests/test_nfet_TRAN` (library
`sky130_tests`, cell `test_nfet_TRAN`), with its committed state `ngspice_state1`: one nfet
`M1` (W=1, L=0.15) under a poly resistor `R1` to a 1 V supply, its gate pulsed from 0 to 1.8 V
(delay 10n, rise 1n, width 50n, fall 1n, period 100n), an operating point and `tran 1n 200n`.
**The times**: `5n 10.5n 40n 80n` in `Operating points at times (infotimes)`: before the pulse
(the transistor off), in the middle of the gate's rise (in saturation), with the gate high (on,
the drain pulled low) and after the pulse (off again).

Measured on that bench by `p1/probes/bench.tcl` (the fork build, the state as committed with
the four times added to its transient, a run directory in the suite scratch; the schematic of
the tree was loaded and never saved): the run ends with status 0 and keeps all four times
(`Run: infotimes 4 of 4 times, vectors 77, devices 7, plot info1`), and `M1`'s block reads

| time | id | gm | gds | vgs | vth | vds |
|---|---|---|---|---|---|---|
| `5n` | 105.4f | 2.734p | 125.3f | -16.28p | 0.7694 | 1 |
| `10.5n` | 33.11u | 279.4u | 15.79u | 0.8947 | 0.7704 | 0.9673 |
| `40n` | 389.1u | 478.7u | 108u | 1.74 | 0.7809 | 0.6057 |
| `80n` | 105.4f | 2.734p | 125.3f | 36.33n | 0.7694 | 1 |

Unticked, the block is the run's operating point (id 389.1u, gm 478.7u: the state's DC gate
voltage is the pulse's high level). Four pictures of the sheet, made by xschem's own export on
a private display, are in `p1/look/` (`bench_at5n.png`, `bench_at10n5.png`, `bench_at40n.png`,
`bench_at80n.png`): the block begins with `time = 10.5n`, and the currents on the two sources
are that time's. At the zoom of the whole sheet the block overlaps the symbol's own texts, as
the operating point's block does there; the captures want a closer zoom on `M1`.

**The windows in which the feature is seen**:

1. the transient's form (Analyses > `Choose…`, `tran`): the entry, the hint line, then the line
   that reads four times back; with a fifth time behind the stop time, the line that names it;
2. the same form with the stock ngspice chosen in Setup > Simulators…: the entry greyed, the
   reason under it;
3. after the run: the session window's Analyses list with `+ infotimes (4 times)`, and the
   Command window with the simulator's own warning quoted and the sentence about the kept
   points;
4. Results > Annotate posted, with the fourth entry;
5. the question `Transient Operating Points` with the four times;
6. the schematic at two of the times, side by side: `M1`'s block headed `time = 10.5n` and
   `time = 40n`, and the status bar's `State: … — sheet: transient at 40n`.

## What I ran

Every start through `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 …`, one
process tree at a time, `TMPDIR=/home/analog/t15/opt`, xschem only through
`tests/headless/run_suites.sh` and `gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`
(launchers `p1/rs.sh`, `p1/gx.sh`, `p1/fence.sh`; outputs in `p1/out/`, one verdict line per
suite in `p1/fence_*.txt`). The simulator: `~/.local/bin/ngspice`, which is the staged build of
ver_55 (sha256 `2205e069cf50a7d3…` at my first start; **the staged file was replaced at
12:09:06 while I worked**, sha256 `3a8b070cae2406ca…` since, with the same version line
`ngspice-55`, `Creation Date: Fri Dec 18 02:03:20 UTC 2026`, and the same answer to
`--features` for the four keys of the transient; every run of this section dated 12:10 or
later was on the second file, among them the suite's four runs of the table below and the
window probe, whose `M1` values at 10.5n equal those the bench probe read on the first), and
`/usr/bin/ngspice` 45.2; hand decks with `HOME=p1/home` (a `.spiceinit` with
`set num_threads=2`).

**The new suite, three arms and two screens** (18 December, after the last change to it):

| arm | verdict |
|---|---|
| `--nogui` | `RESULT: ALL PASS (64 checks)`; `skip: U1..U19` (no display) |
| display, 1920x1080, openbox | `RESULT: ALL PASS (87 checks)` |
| display, 1366x768, openbox | `RESULT: ALL PASS (87 checks)`; the transient's form asks for 556 of 768 pixels and its row of buttons ends at 757; with `Dynamic Parameter` ticked it asks for 654 and the row ends at 713 |
| `--logdir` | `RESULT: ALL PASS (87 checks)` |

No `skip:` line for a simulator: both were there. Rows P10 and P11 (a run that Stop ends) say
`skip:` on a machine where the long transient ends before its Stop lands or writes no
checkpoint within 60 s; they ran in all four runs above.

**The suites of the family, on the arms they are registered on** (list by `ls` and by `grep`
of the procs and lists this item touches; `p1/list_display.txt`, `p1/list_nogui.txt`):

Display arm, 42 suites: `test_ase_trnoise_gui_1467` (65), `test_ase_saved_results_1705` (98),
`test_annot_show_menu` (36), `test_ase_accuracy_preset_2333` (114),
`test_ase_features_switch_2332` (93), `test_ase_tran_temp_schedule_2334` (125),
`test_startup_quiz` (918), `test_ase_form_buttons_in_view_1925` (28), `test_ase_dialogs` (408),
`test_ase_window` (392), `test_ase_choose_applies_all_2185` (26),
`test_ase_cosim_sentence_and_tran_wrap_1949` (28), `test_ase_dc_param_sweep` (73),
`test_ase_campaign_gui_1464` (164), `test_annot_stale_0684` (56), `test_op_annot` (493),
`test_annot_blank_cause_0909` (27), `test_annot_declutter_1244` (134),
`test_ase_stopped_run_and_exit_1964` (20), `test_simulate_stop_line_2054` (7),
`test_stopped_form_line_sentence_2255` (5), `test_ase_campaign_stop_and_front_1946` (38),
`test_ase_campaign_stop_entries_1965` (30), `test_results_dialog` (57), `test_results_select`
(378), `test_results_select_is_logged_2120` (8), `test_ase_delete_box_names_result_2131` (6),
`test_ase_delete_gone_result_2015` (14), `test_ase_results_box_over_dialog_2069` (14),
`test_ase_results_save_select_write_answer_2257` (2), `test_ase_saved_folder_unreadable_2070`
(9), `test_no_untitled_litter` (31), `test_ase_core` (698),
`test_ase_campaign_form_follows_1940` (44), `test_ase_conv_gui_1460` (105),
`test_ase_join_run_bars_forms_2188` (29), `test_ase_number_readers_1941` (59),
`test_ase_optsheet_1441` (105), `test_ase_wheel_over_dropdown_1934` (9), `test_ase_interact`
(83), `test_ase_persist` (172), `test_ase_final` (82): **each `RESULT: ALL PASS`** with the
check count in brackets. Two of them were red on their first run and are green on the run
counted here: `test_startup_quiz` (row A9: the new question's first option was 126 characters
of 110; shortened) and `test_ase_core` (row GR8: the new kind `times` was not classified; the
row and its comment now hold it).

`--nogui` arm, 28 suites: `test_ase_trnoise_gui_1467` (19), `test_ase_saved_results_1705` (85),
`test_startup_quiz` (833), `test_issue_stamp` (102), `test_home_isolation` (123),
`test_registered_banner_1626` (10), `test_ase_tran_temp_schedule_2334` (98),
`test_ase_accuracy_preset_2333` (82), `test_ase_features_switch_2332` (85),
`test_annot_stale_0684` (56), `test_op_annot` (486), `test_annot_blank_cause_0909` (27),
`test_annot_hier_0911` (15), `test_annot_op_behind_tran_1242` (30), `test_ase_core` (698),
`test_ase_trnoise_1466` (91), `test_ase_optexport` (70), `test_ase_preflight` (381),
`test_ase_dialogs` (38), `test_ase_dc_param_sweep` (59, 1 skipped), `test_ase_window` (72),
`test_ase_stopped_run_and_exit_1964` (15), `test_simulate_stop_line_2054` (3),
`test_results_dialog` (31), `test_results_freshness` (21), `test_results_select` (378),
`test_no_untitled_litter` (30), `test_ase_optier_0963` (111): **each `RESULT: ALL PASS`**.

**A second, wider list on the display arm** (`p1/list_display2.txt`, `p1/fence_display2.txt`,
12:02 to 12:07): the registered suites of the ASE-L, annotation, operating-point and results
families that the first list left out, 115 suites: 114 `PASS`, one `FAIL`,
`test_op_param_store_1245` row D9 (F6). After the repair (12:10 to 12:14,
`p1/fence_rerun2.txt`): `test_op_param_store_1245` `ALL PASS (165 checks)` on the display arm
and on `--nogui`, `test_op_annot` (493 and 486), `test_annot_stale_0684` (56 and 56),
`test_startup_quiz` (918, display), and this item's suite on its four runs above.

**Every registered suite that names `op_annot::text`, `op_annot::_annotated` or the new array,
after the repair, on the arms it is registered on** (`p1/list_optext.display`,
`p1/list_optext.nogui`, `p1/fence_after_repair.txt`, 12:16; the four of the paragraph above
are in the lists and are not repeated). Display: `test_annot_blank_cause_0909` (27),
`test_annot_declutter_1244` (134), `test_annot_show_menu` (36), `test_ase_core` (698),
`test_ase_final` (82), `test_ase_launch` (44), `test_ase_saved_results_1705` (98),
`test_op_dump_altshow` (71), `test_rdw_seam_1245` (49), `test_rdw_window_1245` (274).
`--nogui`: `test_annot_blank_cause_0909` (27), `test_annot_hier_0911` (15), `test_ase_core`
(698), `test_ase_final` (82), `test_ase_launch` (28), `test_ase_saved_results_1705` (85),
`test_op_dump_altshow` (71), `test_rdw_seam_1245` (49), `test_rdw_window_1245` (216): **each
`RESULT: ALL PASS`**. The other suites of the two first lists and of the wider list were not
run again after the repair: it changed `src/op_annot.tcl` and one row of this item's suite,
nothing else. After a last change to a comment of `op_annot::_tcaption_here` (12:17):
`test_op_param_store_1245` (165), `test_op_annot` (486) and this item's suite (64), `--nogui`.

**The suites of the family that are registered only without a display** (`p1/list_nogui2.txt`,
`p1/fence_nogui2.txt`, `--nogui`, 12:14 to 12:15, after the repair): `test_ase_simreg_0931`
(118), `test_ase_simcaps_0948` (211), `test_ase_options_1437` (75), `test_ase_predeck_1439`
(78), `test_ase_run_seed` (14), `test_ase_effective_1442` (102), `test_ase_meas_1443` (117),
`test_ase_sp_1452` (73), `test_ase_converge_1459` (77), `test_ase_campaign_1462` (177),
`test_ase_events_1465` (88), `test_ase_variant_1470` (80), `test_ase_outputs_eval` (73),
`test_ase_op_measures` (20), `test_ase_probe_deck_1724` (230): **each `RESULT: ALL PASS`**.

**The feature through its windows** (`p1/probes/gui.tcl`, output `p1/probes/gui.out`, a private
display, 12:14): the tree's bench `sky130_tests/test_nfet_TRAN` with `ngspice_state1`; the
form's entry typed (`5n 10.5n 40n 80n 300n`: the line under it names `300n` as outside the run
before any run), the list corrected and OK pressed (the Analyses list shows `tran 1n 200n  +
infotimes (4 times)`), Netlist and Run through `ase::ui::do_run` (the Command window:
`the transient kept its devices' operating points at 4 of the 4 times … (5n, 10.5n, 40n and
80n)`), the menu's entry invoked (the question lists `5n 10.5n 40n 80n` with the last chosen,
331 by 186 pixels), the second time chosen and OK: the entry is ticked, the status bar reads
`State: ngspice_state1 — sheet: transient at 10.5n`, `M1`'s block is `time = 10.5n | id =
33.11u | gm = 279.4u | gds = 15.79u | vgs = 0.8947 | vth = 0.7704 | vds = 0.9673`; the entry
invoked again: unticked, `State: ngspice_state1`, `M1` back at the run's operating point
(`id = 389.1u`). No file under `sky130A` changed.

**Rows of other issues' suites this item changed, and why** (each red on its first run here,
by design of the row): `test_annot_show_menu` B11 and `test_ase_window` W1a18b (the list of the
Annotate submenu's entries), `test_ase_accuracy_preset_2333` S1 (the fields behind `accuracy`),
`test_ase_core` GR8 (the kinds the registry declares), `test_ase_trnoise_gui_1467` NS1 (its
stand-in adapter's hooks), `test_ase_saved_results_1705` SVR-D1 and SVR-D2 (the classified
readers and paths).

**The states of before** (`p1/cmp/cmp.tcl`, run by `p1/cmp/run.sh` once on the share folder of
the commit before and once on the copy): for each committed `.state` file, what
`ase::state_serialize` gives, the bytes `ase::state_save` writes, and the deck `render_deck`
gives over one fixed netlist.

    before rc=0 FILES 104 starts=0 lines=8930
    after rc=0 FILES 104 starts=0 lines=8930
    SAME BYTES
    LAST SAVE SAME

**The lists** (12:18, after the last change to any file):
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15opt`: `terminators: 2 (want 2)`,
`hcases: 609 entries, last=headless/test_no_untitled_litter, dups=0`, `dcases: 600 entries,
last=headless/test_no_untitled_litter, dups=0`, `quiz: complete=1 questions=636`, `stray
entries outside the lists: 0`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. `test_issue_stamp` (102) and `test_registered_banner_1626` (10) again, `--nogui`:
`ALL PASS`. Every edited Tcl file answers `info complete` with 1.

**A look without a person** (`p1/probes/look.tcl`, `p1/probes/bench.tcl`, pictures in
`p1/look/`): the sheet as xschem's own export draws it with a kept time's values up; the block
of each device begins with `time = 2n` (the suite's sheet) and `time = 10.5n` (the tree's
bench).

## Gaps I know of

1. **No person has looked at it.** The rows read widgets, `op_annot::text` and files. Six
   pictures of a sheet were made by xschem's own export on a private display (`p1/look/`, see
   `What I ran`) and read by me; the form, the question and the menu were driven by a probe
   that reads their widgets (`p1/probes/gui.out`) and were not captured as pictures. The
   user's own X server was not used.
2. **Doors not driven one by one** with a state that carries times on an executable without the
   feature: the netlist display and the export for an optimiser. They ask
   `ase::analysis_emit_check` through `ase::analysis_door_offences`, whose kept tokens this
   reuses; rows N1 (run), N1c (campaign), N3 (the deck's writer) and U8 (the form's OK) are the
   doors driven.
3. **A campaign's point in view** with the entry: not driven (issue file, Limit 7).
4. **The third entry (`Transient Node Voltages (at cursor)`) ticked together with the fourth**:
   not driven. The sheet has one attached result at a time; the caption `time = …` follows the
   file that is attached, so no value is shown under a wrong time, but which of the two the
   sheet shows after both are ticked is the one attached last.
5. **A design window closed and opened again while the entry is ticked**: the menu shows the
   tick until the next question about the sheet's numbers (`ase::ui::annot_ensure_loaded`)
   makes the values again; not driven.
6. **Two sessions on one run directory, a second xschem on the same run directory**: not driven
   (issue file, Limit 5).
7. **The form dragged short** was not tried by hand. Rows U2b, U2c and U2d hold, at 1920x1080 and
   at 1366x768, that the form's buttons are on the screen and the field with its line is in
   view above them, with the rows of `Dynamic Parameter` in the form as well. At 1366x768 the
   row of buttons ends 11 pixels above the screen's lower edge (757 of 768) with the box
   unticked: the form stands where the product puts it, and it is 56 pixels or so taller than
   before this item (the entry's row and the line under it).
8. **The tool-tip's text** has no row.
9. **A bench with two transients that each name times** (issue file, Limit 2): the deck's lines
   are row D7; the run was not made.

## Findings

### F1. The stock ngspice takes the word in silence behind `uic`

`tran 0.1n 20n uic infotimes=[2n 5n 12n]` in a `.control` block on ngspice 45.2: status 0, a
transient of 220 points, not one word about the list, no second plot (`p1/m/m5.cir`,
`m5.stock.log`). Without `uic` the line is refused (`Error: unknown parameter on .tran -
ignored`, status 1). It is why the doors refuse such a bench instead of letting the simulator
answer; issue 2334's receipt found the same for the schedule's words.

### F2. Seven rows of other issues' suites pin a list this item lengthens

Each reddens by design when the list grows, and each was changed with the reason beside it:
`test_annot_show_menu` B11 and `test_ase_window` W1a18b (the entries of Results > Annotate),
`test_ase_accuracy_preset_2333` S1 (the fields behind `accuracy`), `test_ase_core` GR8 (the
kinds of the registry: `times` is classified as not one number, with its paragraph),
`test_ase_trnoise_gui_1467` NS1 (the hooks of its stand-in adapter),
`test_ase_saved_results_1705` SVR-D1 and SVR-D2 (readers and paths of artifacts). None of them
was reached by the grep for the procs this item calls; four were found only by running the
suites.

### F3. A seek past the end of a file is no error in Tcl

The reader of the kept points (`ase::itimes_scan`) steps over a row's values with `seek`; a
file whose last row was cut short read as whole. It now compares the bytes the header counts
with the bytes behind the header first (row K3 was red on the first cut of the reader).

### F4. The tip-of-the-day bank holds an option to 110 characters

Row A9 of `test_startup_quiz`; the bank's header names the budgets of a question and an
explanation and not this one. The new question's first option was 126 characters and is 106.

### F5. `ase::deck_file` makes the run directory when it is asked for a path

It goes through `ase::rundir`, which creates the folder. `ase::results_stale` asks it on a
read, and so does this item's `ase::ui::annot_top_stale` (the same question, of the kept
points). Not changed here: it is the older proc's behaviour, on a path issue 1705's invariant
about reads names.

### F6. A fence of another issue caught the first cut of the row `time = <t>`

The first cut asked the window for its attached file inside `op_annot::text`. Row D9 of
`tests/headless/test_op_param_store_1245.tcl` holds that the draw-time proc gains no `xschem`
call and no raise site (issue 0447), and went red (`{2 0 0 0}` for `{1 0 0 0}`). That suite
names none of the procs this item calls, so the grep did not reach it; it was found by a
second, wider list on the display arm (`p1/list_display2.txt`, every registered suite of the
ASE-L, annotation, operating-point and results families). The fence was left as it is: the
question moved into `op_annot::_tcaption_here`, beside `op_annot::_annotated`, which asks the
window two questions of the same kind; it asks one, under a `catch`, and only while a file of
a kept time is recorded. Row A15 of this item's suite holds what it answers.

## What the driver must decide

1. **Whether the label, the place of the field and the way the fourth entry lives with the
   three stand** (issue file, Open 1, 2 and 5): each is a card.
2. **Numbers only** (Open 3): ADE-L takes design variables in `infotimes`; taking them here
   means resolving them where the deck is written, as the stop time's are.
3. **Whether a look by the user is owed before the blog post**: the captures of the post are
   that look; nothing was filed in the owed ledger by this item (the ledger is not this copy's
   to write).
4. **The rows of six other issues' suites** this item changed (`## Join`, F2).
5. **Whether `op_annot::_tcaption_here` is the right home of the question the draw asks**
   (F6): it is a proc of the drawing's module that ASE-L's record feeds; the other way is a
   fifth declared row made by ASE-L for each device, which costs a pass over the file per draw.

## Repair pass (18 December)

Started 13:47:27 on the rulings 1 to 20 of `/home/analog/gbs15/R15/rulings15_OPT.md`, after the
second reading `/home/analog/gbs15/driver/verify15_OPT.md`. Folder of this pass:
`/home/analog/gbs15/R15/OPT/p2/` (probes, their outputs, the suites' outputs in `out/`, the
verdict lines in `fam_*.txt`, the changed sentences whole in `sentences.md`). The sections
above this one are as the first build wrote them, with these brought to the last state: the
list of procs (below), `## Cards`, the issue file. Nothing committed.

### Procs of the pass (full names)

**Added, `src/ase_window.tcl`:** `ase::ui::annot_put_note`, `ase::ui::annot_put_is` (and the
namespace variable `ase::ui::annot_put`), `ase::ui::annot_peers`, `ase::ui::annot_peers_idle`,
`ase::ui::annot_top_shown`, `ase::ui::annot_top_bar`, `ase::ui::annot_top_bumped`,
`ase::ui::annot_top_ask_close`, `ase::ui::annot_top_ask_chosen`, `ase::ui::annot_top_ask_apply`,
`ase::ui::annot_top_logged`. **Added, `src/ase.tcl`:** `ase::itimes_cure`.

**Changed, `src/ase_window.tcl`:** `ase::ui::annot_ensure_loaded` (one condition in front of
the currency question, the record at the attach and at the detach), `ase::ui::run_finished`
(two lines on the arm of a run that did not end well; one line on the good arm),
`ase::ui::load_state_commit` (one line), `ase::ui::annot_top_here` (the reasons; the other
session's sentence), `ase::ui::annot_top_show` (the other session's sentence),
`ase::ui::annot_top_time`, `ase::ui::annot_menu_sync` (the tick's answer; the status bar),
`ase::ui::open` at its `<FocusIn>` bindings (one more), `ase::ui::annot_top_forget` (closes
the list), `ase::ui::annot_top_picked` (the list's opening is no line of the log),
`ase::ui::annot_top_ask` (a row of three buttons of its own), `ase::ui::annot_top_ask_cancel`,
`ase::ui::annot_top_ask_ok`, `ase::ui::annot_top_off` (the sentence),
`ase::ui::lbl_annot_top_none`, `ase::ui::chana_itimes_under` (the one line).
**Changed, `src/ase.tcl`:** `ase::itimes_read` (the cure; a time named twice),
`ase::itimes_report` (a fourth argument, how the run ended; a campaign's point),
`ase::run_done` (the call passes how the run ended),
`ase::backend::ngspice::render_deck` (a later transient that names times removes the earlier
one's file: one deck line in front of its analysis line), `ase::backend::ngspice::snapshot_lines`
(the line that removes). **Changed, `src/startup_quiz_bank.tcl`:** the explanation of
`ase-tran-infotimes`.

### Ruling 1, measured first

Probe `p2/m1.tcl` on a private display, the suite's small bench in a session window, a stand-in
executable that states the feature and fails, sleeps until Stop, or writes a new results file;
`p2/out/m1.before.txt` (the code as the first build left it; each door read as it is, then
again after the question was asked by hand at that door) and `p2/out/m1.final.txt` (now).
"Run-before" = the numbers of the run before, `id = 77u`; "kept" = `time = 2n | id = 350u`.

| door | `Operating Point info` alone: as built | the question asked at the door, as built | now | fourth entry ticked: as built | the question asked, as built | now |
|---|---|---|---|---|---|---|
| (a) a run that fails | run-before stays | **run-before stays** | blank | kept stays, tick and suffix stay | blank, one sentence | blank, tick and suffix off, one sentence |
| (b) a run that Stop ends | run-before stays | **run-before stays** | blank | kept stays | blank, one sentence | blank, off, one sentence |
| (c) Load State, another run directory, no result | the other state's numbers stay | **stay** | blank | kept stays | blank, one sentence | blank, off, one sentence |
| (d) the second window's run ends well | the new run's numbers (its own question) | the same | the new run's numbers | the new run's numbers, the first window's tick off with no word | the same | the new run's numbers, off, one sentence |
| (d) the second window's run fails | run-before stays | **run-before stays** | blank | kept stays | blank, one sentence | blank, off, one sentence |

What the measurement decided: for the fourth entry the call at the door was enough. For the
older entries it was NOT (the cells in bold): the currency question (`op_annot::db_current`)
trusts a file on the window that is unchanged or gone where nothing is offered in its place,
so the call returned at once. The cure of the older half is therefore a record of the results
file the session itself attached (`ase::ui::annot_put_note`) and one condition in
`ase::ui::annot_ensure_loaded`: that file, where it is not the session's result in view any
more, comes off. A database from anywhere else is not recorded and is trusted as before.

**The older half is CURED, not stopped: no older row turned red.** `test_annot_stale_0684`,
`test_results_freshness`, `test_op_annot`, `test_ase_window`, `test_annot_show_menu` are green
on their arms with the change (counts under `Suites of the pass`).

The idle refresh at a run's end is `after idle` on both arms, behind the failure's own
sentences on the arm that fails; it raises no window (row R9: with nothing of an operating
point shown, it takes nothing off and attaches nothing).

### The rulings, one line each

| ruling | what was done | rows |
|---|---|---|
| 1 | the three doors, for all the entries (above) | R1, R1b, R2, R2b, R3, R3b, R4, R4b, R5, R5b, R9 |
| 2 | the session whose values another window takes off says its sentence, a note | A18, R6 |
| 3 | after a point of a campaign: the point's folder, no door; Limit 7 | A20 |
| 4 | `before it failed` / `before it was stopped`; the two sentences of a run that kept none; Limit 4 | A19, P10 |
| 5 | one line under the field where the same reason stands above; measured (below) | U27, U27c |
| 6 | built, small: the list's opening is no line; `OK` and `Apply` write `ase::ui::annot_top_show <key> <time>` | U21b (`--logdir` arm) |
| 7 | five rows, each red against its arm taken out (below); row D6's name says what it fences | A8b, A17, A18, R6, R7, R8 |
| 8 | `did not keep that time` | A7, R4b |
| 9 | the refusal names the cure; a comma is not a separator | F3, F7, D8, U3 |
| 10 | (1) a time named twice is one time; (2) the smaller way, (i): the later transient removes the file | F3, D7c, D7b, P8b, P8c |
| 11 | the tool-tip is as wide as the form's other tool-tips (all go through `ase::ui::tip_show`, which wraps at the screen's width: issue 2183's rule): left; a row holds its text | U27b |
| 12 | the count is out of row F3's name | F3 |
| 13 | nothing built; Limit 6 | |
| 14 | one answer for tick and status bar (`ase::ui::annot_top_shown`) | A16, U26 |
| 15 | Limit 11 | |
| 16 | `Apply`; the list closes where the entry goes off | U20 to U25 |
| 17 | the untick's sentence, a note; the file's stay in Limit 5; the unit letter is Limit 12, not built | A8, U23 |
| 18 | the refusal names the stop time; the tip's explanation | A10, U18 |
| 19 | the papers: issue file `What it is now`, Limits 2, 4, 5, 6, 7, 11, 12, Open 3, 7, 9 | `issue_stamp.tcl` |

### What I did NOT do of the rulings, and why

- **Ruling 6, the untick "as its own call" and the pick with one kept time "as the call that
  does it"**: both stay the two lines the menu's wrapper writes (the tick's value at the end of
  the pick, then the entry's command). Given again they do what was done (an untick unticks; a
  pick with one kept time ticks), and the line that said `0` for a pick that ticked is gone
  with the list's opening. Writing a line of their own from inside a menu pick needs the
  wrapper told and a second writer; `ase::ui::answer_logged` refuses under a wrapper by design.
  No row replays a log: U21b reads the line.
- **Ruling 10 (2), (ii)**, the sentence naming the transient it speaks of: not built; (i) makes
  the file the later one's or none, so the count is of the transient the file holds.
- **Ruling 5, the reader's own measurement** (the user's start form, 791 pixels wide): not
  repeated. Measured in the suite's home (below).
- **Ruling 1, a real long run that Stop ends, through the window**: the doors are driven with a
  stand-in executable that sleeps until Stop; rows P10 and P11 hold the real stopped run by the
  core's door, as before.
- **Ruling 16, presses by the X server's pointer**: the rows press through the buttons' own
  bindings (`<Enter>`, `<ButtonPress-1>`, `<ButtonRelease-1>` generated on the button), not
  `invoke`; XTEST was not used.

### Ruling 5, measured

Row U27c, the stock `/usr/bin/ngspice`, a row that carries `2n 5n`, the suite's home (the
default fonts, so a narrower form than the user's):

| screen | before the pass | now |
|---|---|---|
| 1366x768 | the form asks for 744 of 768; the read-back line ends at 530, the buttons begin at 684: in view | asks for 710; the line ends at 496, the buttons begin at 684 and end at 713: in view |
| 1920x1080 | not measured | the form is 667x710; the line ends at 521, the buttons begin at 695: in view |

So in the suite's home the line was in view before too; the one line gives back two text lines
(34 pixels). In the user's start form the second reading found it below the fold; the form
there is wider and its reason four lines: the same three lines less. Not measured there by me.

### The mutants (ruling 7)

`p2/mk_mut.py` takes each arm out of the code as it stands now, as the second reading's
`mk_mut.py` does (`m17` on the line as it is now); `p2/mutrun.sh`, display arm,
`p2/mutants_display.txt`:

| arm taken out | red rows |
|---|---|
| `m13_close_record` | R7 |
| `m14_menu_stopped_run` | R8 |
| `m17_other_session_goes` | A18, R6 |
| `m21_here_foreign_op` | A17 |
| `m34_forget_caption` | A8b |

### Rows red first

The suite as it stands against the code as the first build left it (`p2/share_pass1`: the base
plus the second reading's diff of the first build; the three files' blob names equal the ones
that diff records), display 1366x768, `p2/red_pass1.display.rows`: **35 FAILED, 84 passed**.
Red: F3, F7, D7b, D7c, D8, A7, A8, A10, A16, A18, A19, A20, P8, P10, U3, U18, U20, U21, U22,
U23, U24, U26, U27, U27c, R1, R1b, R2, R2b, R3, R3b, R4, R4b, R5, R5b, R6. (That run was made
before rows P8b and P8c were written; they are a deck line that code does not have.) Green on
both sides, each red against its mutant instead: A8b, A17, R7, R8; R9 holds what is unchanged
(nothing asked where nothing is shown); U25, U27b hold what was there. What the rows of the
older entries read on that code: R1, R2, R3 and R5 the numbers of the run before still on the
sheet (`id = 77u | gd = 7m`, file `tinf_ase.raw`) where the row wants a blank sheet; R4 the new
run's numbers, as the row wants, and red there only by the procs it also asks
(`ase::ui::annot_peers`, `ase::ui::annot_top_shown`) not being there.

### Suites of the pass

Every start behind the guard, niced, one process tree at a time, `TMPDIR=/home/analog/t15/opt`,
a private display or none. Launchers and verdict lines in `p2/` (`rs.sh`, `fence.sh`, `gx.sh`;
`fence_final.txt`, `fence_arms.txt`, `fam2_display.txt`, `fam2_nogui.txt`), all on the code as
it stands at the end of the pass (14:21 to 14:33):

| the item's suite, `test_ase_tran_infotimes_2354` | verdict |
|---|---|
| `--nogui` | `RESULT: ALL PASS (74 checks)`; `skip: U1..U27c R1..R9` (no display) |
| display, 1920x1080, openbox | `RESULT: ALL PASS (121 checks)`; `skip: U21b` (this arm writes no session log) |
| display, 1366x768, openbox | `RESULT: ALL PASS (121 checks)`; the list of the kept times is 331x168 with its three buttons on the screen |
| `--logdir` | `RESULT: ALL PASS (122 checks)`, U21b among them |

The first build's figures were 64, 87, 87, 87.

**The family the second reading ran, and the six other suites whose rows the item changed, each
on the arms it is registered for** (`p2/list_display.txt`, `p2/list_nogui.txt`): display arm
44 suites, **44 `ALL PASS`**; `--nogui` 30 suites, **30 `ALL PASS`**. Among them, with their
check counts (display / `--nogui`): `test_annot_stale_0684` 56 / 56, `test_results_freshness`
- / 21 (and 21 on the display arm in a run of its own at 13:59), `test_op_annot` 493 / 486,
`test_ase_window` 392 / 72, `test_annot_show_menu` 36 / -, `test_startup_quiz` 918 / 833,
`test_ase_optier_0963` - / 111, `test_op_param_store_1245` 165 / 165,
`test_ase_accuracy_preset_2333` 114 / 82, `test_ase_core` 698 / 698,
`test_ase_trnoise_gui_1467` 65 / 19, `test_ase_saved_results_1705` 98 / 85,
`test_ase_tran_temp_schedule_2334` 125 / 98, `test_ase_features_switch_2332` 93 / 85,
`test_issue_stamp` - / 102, `test_home_isolation` - / 123. No `TIMEOUT`, no `NORESULT`.
A first run of the same two lists at 14:09 to 14:20, before the last two edits, had one red on
each arm, `test_ase_saved_results_1705` SVR-D1 (`Seen beside`).

`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15opt` (14:33): `terminators: 2
(want 2)`, `hcases: 609 entries`, `dcases: 600 entries`, both ending in
`headless/test_no_untitled_litter`, `dups=0`, `quiz: complete=1 questions=636`, `stray entries
outside the lists: 0`. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`
(the stamp's `tree=4a341bf48` is unchanged). No whole regression. No commit.

**For the blog post** (the section above): window 5 is now the list with `OK`, `Apply`,
`Cancel`; `Apply` steps through the times with the list up.

### My own runs of the pass

- The clock: started 13:47:27; the last suite ended 14:32:41, the check of the lists and of
  the stamp ran at 14:33. No start of mine waited in the guard that I saw; none began
  between 13:57:25 and 13:57:35.
- Simulators: the user's link `~/.local/bin/ngspice` (sha256 `1918e0bd7ca9f5c5…` at my last
  start) through the suite's own starts, and the stock `/usr/bin/ngspice`; none by hand.
- `/tmp/Xschem.log*`: the newest is `17 20:36:51` before and after: no start of mine wrote
  there. `TMPDIR=/home/analog/t15/opt` on every start; that folder and
  `tests/headless/.scratch` are empty at the end. Autosave files in the copy: 0.
- Every git call of the pass carried `GIT_OPTIONAL_LOCKS=0` (the tree's suites that ask git
  ran as the tree's launcher starts them). `git status --porcelain`: 14 lines, as before the
  pass (11 changed, 3 new). Nothing committed.
- No `kill`, `pkill` or `killall`; no background task of mine was stopped. No process of mine
  is left. Nothing was started in `/home/analog/g15h` or `/home/analog/g15k2`.
- The second reading's folder was read only; what I used of it is copied into `p2/`
  (`mk_mut.py` as a new file of mine; its diff of the first build, applied to the base, as
  `p2/share_pass1`).

### Seen beside

- **A row of another issue's suite went red in this pass's first family run and is green
  again with no change to it**: `test_ase_saved_results_1705` SVR-D1 (every caller of an
  artifact-path proc is classified). The entry's new reason asked `ase::last_rawfile`; it now
  asks `ase::has_results`, the predicate that greys the three entries above it in the menu.
- **The simulator behind the user's link was replaced during the pass** (between 13:57:28 and
  13:57:30; sha256 `1918e0bd7ca9f5c5…`; `--features` unchanged). No run of mine began between
  13:57:25 and 13:57:35. Every real run behind the figures of this section (rows P1 to P11,
  P8b, P8c) is on that file; the figures of the first build, in the sections above, are on
  `2205e069cf50a7d3…` and `3a8b070cae2406ca…`. No figure of this section is compared with one
  of those.
- `ase::ui::annot_peers` asks `ase::live_rawpath` of every open session window at the end of a
  run; that proc goes through `ase::rundir`, which makes a run directory that is not there (the
  older proc's behaviour, F5 above).
- In my first hand-back I counted xschem's own folders in `/tmp`, which the common rules
  forbid; in this pass none was listed, counted or removed.

### Gaps after the pass

1. No person has looked. The list's three buttons were pressed through the buttons' own
   bindings on a private display at 1920x1080 and 1366x768, not by the X server's pointer.
2. The doors of a run that failed or was stopped were driven through the session window with
   a stand-in executable; no real simulator run ended that way through the window in this pass.
3. A second xschem on the same run directory: a Limit, not driven.
4. The status bar follows the sheet when the Annotate menu is posted and when the session
   window gets the keyboard, not at the instant a key of the schematic changes the mask.
5. No row gives a session log again: U21b reads the line `Apply` writes, on the `--logdir` arm.
6. Ruling 5 in the user's start form at 1366x768: not measured (the suite's home was).
7. A campaign's point and a run in pieces that fails: the sentences are held on a state and a
   file of the suite (rows A20, A19); no campaign and no failing run in pieces was run.
8. With two transients that name times and the later one stopped or failed before its first
   checkpoint, the file is gone (removed in front of the later one) and the earlier one's
   points with it: Limit 2 as written.


## Last small pass (18 December)

The driver's rulings 21 to 26 (`/home/analog/gbs15/R15/rulings15_OPT.md`) on the closing read
`/home/analog/gbs15/driver/verify15_OPTc.md`. My folder of the pass is
`/home/analog/gbs15/R15/OPT/p3/`: the probe `m2.tcl` and its outputs `out/m2.before.txt`
(the code as the repair pass left it), `out/m2.before2.txt` (the same code, with the three
sibling cases) and `out/m2.final.txt` (the code as it stands); the changed sentences whole in
`sentences.md`; the diff of `src/` and `utils/` against my state before this pass in
`pass3.diff`; the code before this pass as a share folder in `pre/` (the snapshot's
`src/ase_window.tcl`, the head's `utils/annot_mode.tcl`, links to the rest); the mutants in
`mut/`, their verdicts in `mutants.txt`; the arms in `arms.txt`; the families in
`fam_display.txt` and `fam_nogui.txt`. Nothing is committed.

### Procs of the pass (full names)

New: `ase::ui::annot_put_gone` (src/ase_window.tcl).
Changed: `cadence::annot_mode` and `cadence::_annot_msg` (utils/annot_mode.tcl);
`ase::ui::annot_top_here` (its last arm), `ase::ui::annot_top_ask_apply` (four lines out),
`ase::ui::annot_top_picked` (a comment). `ase::ui::annot_refresh_here` and
`ase::ui::annot_refresh_after_run` (the run's end) are not touched; `src/ase.tcl` and
`src/op_annot.tcl` did not move in this pass.

### Ruling 21, measured first

`m2.tcl`, display arm, the suite's bench with a stand-in executable: a good result on the sheet,
annotation switched off with the key (`cadence::annot_mode none`), the door, then the key. Read
each time: the mask, a device's block, the file on the window, the fourth entry's tick, the
status bar's words, the key's line.

| door passed with annotation off | the key `6` and `Alt-6`, before this pass | after |
|---|---|---|
| (a) a run that fails, `Operating Point info` up before | the run before's `id = 77u`, `gd = 7m` under "These results were already loaded." | blank, the file off the window, one sentence (`… from an earlier run … Run the simulation again.`); pressed again: blank, the key's unchanged "There is no results file at … yet" |
| (a) the same, a kept time (2n) up before | `time = 2n`, `id = 350u` back, with the entry's tick and the status bar's time | blank, tick and status bar's time off, the same one sentence |
| (b) a run that Stop ends | as (a), both | as (a), both |
| (c) Session > Load State, another run directory, no results | the numbers of the state before (`id = 77u`; with a kept time `time = 2n`) | blank, the file off, one sentence (`… from another run directory … Run it, or load its results.`); a kept time's tick off |
| a database loaded by hand from elsewhere, after a failed run | shown, "These results were already loaded." | the same |

Seen while measuring, the same cause through two more ways in (cards 35 and 36):

| case | before this pass | after |
|---|---|---|
| annotation off, a state loaded that HAS results in another run directory, then `6` | the numbers of the state before (`id = 77u`) under "already loaded" | that state's numbers (`id = 99u`), `Loaded results from <its file>` |
| a kept time up, annotation off, a run that ends well and kept another time, then `6` | `time = 2n` of the run before, with its tick | the new run's operating point (`id = 99u`), the tick off |
| `6` puts the session's results up with no entry of the menu ticked, then a run fails with annotation ON | the run before's numbers stay (the record of the repair pass was written by the menu's door alone) | blank |

The door at the run's end is as it was: row F29 of `test_annot_stale_0684` is unchanged and
green, row R9 of the item's suite (a failing run with annotation off takes nothing off) too.
Row V43 of `test_op_annot` (fragments that may stand in `utils/annot_mode.tcl` only): the two
new sentences are minted in `utils/annot_mode.tcl` (`cadence::_annot_msg`, a state `gone`);
`src/ase_window.tcl` holds none of them and none of V43's fragments was added anywhere.

### The rulings, one line each

| ruling | what was done | rows |
|---|---|---|
| 21 | the key asks `ase::ui::annot_put_gone` behind `info commands`; a session's own file that is not its result in view is taken off by the key's own detach; with no results now nothing is looked for in its place and one sentence names the cure; a database from elsewhere is shown as before | R12, R12b, R13, R13b, R14, R14b, R15, R17, R18 |
| 22 | the last arm of `ase::ui::annot_top_here`: another session's kept time is dropped, and that session told, only where the asked session has a result to put (a results file in view that is not older than the circuit); else the arm answers nothing | R10, R10b |
| 23 | no new sentence; sentence 3 is said only where a window put its own values | R10, R10b, R11, R11b, R6 |
| 24 | the issue file ("The session log") and card 31 say the one line the list's opening writes; no line taken out | U20b reads it |
| 25 (1) | row U20b (`--logdir` arm): the tick's line once, the entry's call not at all | red with `ase::ui::menu_opening_unlogged` taken out |
| 25 (2) | row R16: after the session took its own file off, a file of the same path loaded by hand stays at the next question and is shown by the key | red with the note kept at the detach |
| 25 (3) | the four lines that selected the applied row again are out (no difference can be driven: the list keeps its row); the keyboard's return to the list is kept and row U21c sees it | red with the `focus` taken out |
| 26 | nothing built | |

### Rows red first

On the code before this pass (`p3/pre`: the snapshot's `src/ase_window.tcl` and the head's
`utils/annot_mode.tcl`, links to the rest), the item's suite as it stands now:

| arm | result | red rows |
|---|---|---|
| display, 1920x1080 | `RESULT: 10 FAILED (126 passed)` | R10 R11 R12 R12b R13 R13b R14 R14b R17 R18 |
| `--logdir` | `RESULT: 10 FAILED (128 passed)` | the same ten |

What they read there: R12, R13, R14 the numbers of before back under "These results were already
loaded." (`id = 77u | gd = 7m`); R12b, R13b, R14b `time = 2n | id = 350u | gd = 15m` back with
the tick and the status bar's time; R10 and R11 a blank sheet and sentence 3 where no window
had put values; R17 the run before's numbers after the failed run; R18 the state-before's
numbers, and the kept time of the run before.

Green before and after, by what they are for: R10b (sentence 3 where the other window's run
ended well: as now), R11b (the first window's own reason), R15 (a database from elsewhere is
shown as before); and U20b, R16, U21c, each red against its mutant below.

### The mutants of this pass

One changed place each, a share folder each (`p3/mut/<name>`), the item's suite on the display
arm (`mutants.txt`):

| mutant | red rows |
|---|---|
| `mA_opening_logged`: `ase::ui::menu_opening_unlogged` taken out of `ase::ui::annot_top_picked` (the closing read's) | U20b on the `--logdir` arm (`1 FAILED (137 passed)`); none on the display arm, where that row is skipped by name |
| `mB_note_kept_at_detach`: the note not dropped at the detach in `ase::ui::annot_ensure_loaded` (the closing read's) | R16 |
| `mC_apply_no_focus`: the keyboard's return to the list taken out of `ase::ui::annot_top_ask_apply` | U21c |
| `mD_gone_never`: the key does not ask the session | R12 R12b R13 R13b R14 R14b R18 |
| `mE_last_arm_always`: the last arm of `ase::ui::annot_top_here` as before this pass | R10 R11 |
| `mF_key_no_note`: the key does not tell the session of the file it puts up | R17 |
| `mG_gone_looks_elsewhere`: the key looks for a file in the place of the one it took off | R12 R12b R13 R13b R14 R14b |
| `mH_gone_keeps_records`: the kept time's record is left where the key takes its file off | R12b R13b R14b R18 |

The closing read's third mutant (`Apply` does not select the applied row again) has no line to
take out any more.

### Suites of the pass

The item's suite `test_ase_tran_infotimes_2354` on the code as it stands (each by one guarded
start; `arms.txt`), and its figures before this pass (the repair pass's):

| arm | result | before this pass |
|---|---|---|
| no display | `RESULT: ALL PASS (74 checks)`; one `skip:` (U1..U27c R1..R18) | 74 checks |
| display, 1920x1080, openbox | `RESULT: ALL PASS (136 checks)`; `skip: U20b`, `skip: U21b` (this arm writes no session log) | 121 checks |
| display, 1366x768, openbox | `RESULT: ALL PASS (136 checks)`; the same two skips | 121 checks |
| `--logdir` | `RESULT: ALL PASS (138 checks)` | 122 checks |

Sixteen rows are new: U20b (read on the `--logdir` arm), U21c, R10, R10b, R11, R11b, R12, R12b,
R13, R13b, R14, R14b, R15, R16, R17, R18.

The suites the brief names, each on the arms it is registered for, on the code as it stands
(check counts; all `ALL PASS`):

| suite | display | no display |
|---|---|---|
| `test_annot_stale_0684` | 56 | 56 |
| `test_op_annot` | 493 | 486 |
| `test_annot_show_menu` | 36 | not in that list |
| `test_results_freshness` | not in that list | 21 |
| `test_ase_saved_results_1705` | 98 | 85 |
| `test_startup_quiz` | 918 | 833 |

The family. Asked first: which suites of the repair pass's two lists name a proc this pass
changed (`ase::ui::annot_top_here`, `ase::ui::annot_top_ask_apply`, `cadence::annot_mode`,
`cadence::_annot_msg`, or the file `annot_mode.tcl`)? Eleven do (`test_op_annot`,
`test_annot_stale_0684`, `test_annot_declutter_1244`, `test_annot_blank_cause_0909`,
`test_results_freshness`, `test_annot_op_behind_tran_1242`, `test_annot_hier_0911`,
`test_annot_show_menu`, `test_ase_window`, `test_startup_quiz` and the item's own), so the
family was run on the display. Three more suites of the tree name the keys' proc and stand in
neither list; they were added to both arms (`test_op_dump_altshow`, `test_rdw_help`,
`test_wave_sigbrowser_i12`). `test_launch_context` names the file too and stands in no list
of `tests/run_regression.tcl`: not run.

- **Display arm, the code as it stands: 47 of 47 `ALL PASS`** (`fam_display.txt`), no TIMEOUT.
- **No display, the code as it stands: 33 of 33 `ALL PASS`** (`fam_nogui.txt`;
  `test_ase_optier_0963` on this arm only, 111 checks), no TIMEOUT.
- The first run of the display arm (`fam_display.first.txt`, 46 of 47) had one red: row SVR-D1
  of `test_ase_saved_results_1705`, which asks that every proc that reads a results path be
  classified, named `ase::ui::annot_put_gone` and `ase::ui::annot_top_here`. Cured before the
  runs above: `ase::ui::annot_top_here` asks `ase::has_results` (the same answer by the menu's
  own predicate, and no reader of a path), and the new proc is entered as a reader in that
  suite's list (one line; it reads the result in view's path and follows the view).

The other suites that name the keys, on the code as it stands:

| suite | display | no display |
|---|---|---|
| `test_annot_blank_cause_0909` | 27 | 27 |
| `test_annot_declutter_1244` | 134 | not in that list |
| `test_annot_hier_0911` | not in that list | 15 |
| `test_annot_op_behind_tran_1242` | not in that list | 30 |
| `test_ase_window` | 392 | 72 |
| `test_op_dump_altshow` | 71 | 71 |
| `test_rdw_help` | 7 | 4 |
| `test_wave_sigbrowser_i12` | 126 | 40 |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (the stamp is unchanged,
`tree=4a341bf48`). `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15opt`:
`terminators: 2 (want 2)`; `hcases: 609 entries, last=headless/test_no_untitled_litter, dups=0`; `dcases: 600 entries, last=headless/test_no_untitled_litter, dups=0`; `quiz: complete=1 questions=636 dups=`; `stray entries outside the lists: 0`.

### What I did NOT do, and why

- A real simulator through the session window for the keys' doors: the rows and the probe use
  the stand-in executable of the suite (a run that fails at once, one that sleeps until Stop,
  one that copies a results file). The reader's `r2.tcl` and `r6.tcl` hold the real ones; I read
  them and did not run them (they write into the reader's folder).
- A kept time whose result in view still holds the time but was written again by a run that
  ended with annotation off (the same time kept anew): the key shows the run's operating point
  and the tick goes off, where the run's end with annotation on would have made `time = <t>`
  again. Blank-or-current holds; the entry picked again puts the time up.
- After a Stop that left kept points and no results file, with annotation off: the key takes
  the kept time's file off and finds no results file to put up (the sheet is blank, the key's
  unchanged "There is no results file" line); the entry can be pressed again (row R8).
- The note of a session's file goes where the session takes the file off and where
  `ase::ui::annot_put_gone` answers yes; it does not go where the key's older detach takes off
  a results file that changed on disk and then finds nothing to put back. A file of the same
  path loaded by hand after that would still be read as the session's (and taken off with the
  sentence where it is not the result in view): no row, not driven.
- The third key (`Alt-Shift-6`, `cadence::annot_tran`) is not touched.
- Ruling 26: nothing built.

### Seen beside

- A row loop of the repair pass named its variable `top`, the name the suite keeps the session
  window in: from row R3 on, the rows' reading of the status bar answered "no such label", so
  the fourth figure of `sheet` was 0 whatever the status bar said (rows R4, R4b, R5, R5b, R6
  expected 0 there and were green for the wrong reason in that one figure). The loops are
  renamed; those rows now read the label, and stay green; R10 and R11 read it as 1.
- `6` after a state loaded with results elsewhere, and after a good run over a kept time, showed
  numbers that were not the result in view's (cards 35 and 36 and the table above).

### My own runs of the pass

- The clock: started 15:42:58; the last start ended 16:27:16; this section was closed at 16:27:30.
  After the chains a comment in the suite's header was brought up to date, and the suite was
  run once more on its four arms (`arms.last.txt`: 136, 136, 74 and 138 checks, `ALL PASS`).
  No start of mine waited in the guard that I saw.
- Simulators: none by hand. The suites' own starts use the user's link `~/.local/bin/ngspice`
  (sha256 begins `1053daed011bb0e7` when I read it at 16:15, the build since 15:26:38) and the
  stock `/usr/bin/ngspice`; the probe and the rows of this pass use the suite's stand-in
  executable. Every figure of this pass was taken after 15:42, on that build; none is compared
  with a figure of an earlier build.
- Every start behind `sh /home/analog/gbs15/R15/ok_to_run.sh`, at `nice -n 15 ionice -c 3`, one
  process tree at a time (chains of starts, one after the other: `chain1.sh`, `chain2.sh`,
  `chain3.sh`), xschem on a private Xvfb with openbox or with no display
  (`env -u DISPLAY AUDIT_DISPLAY=private`), `TMPDIR=/home/analog/t15/opt`.
- The suite was edited once while a chain was at its mutants (the loop variable): the verdicts
  of that chain are not used; every figure above is from `chain3.sh`, started after the last
  edit of a file a suite reads (16:08:36), or from the no-display family, started at 16:09:25.
- `/tmp/Xschem.log*`: the newest when I looked (16:15) was `/tmp/Xschem.log.2`, written by an
  xschem of another tree (its launch line names another tree); none written, moved or removed
  by me. Nothing of `/tmp/xschem_emergencysave_*` was listed, counted or removed.
- `git status --porcelain`: 15 lines (the 14 of before this pass, and `utils/annot_mode.tcl`),
  head `0db0b33c3`. Every git call carried `GIT_OPTIONAL_LOCKS=0`. Nothing committed.
- No `kill`, `pkill` or `killall`; no background task of mine was stopped. The reader's
  folder was read only (`r2.tcl`, `r3.tcl`, `r6.tcl` read; nothing of them run or copied).
  Nothing was started in `/home/analog/g15h` or `/home/analog/g15k2`.

## One more small pass (18 December)

The driver's rulings 27 to 29 on the short read (`/home/analog/gbs15/driver/verify15_OPTc.md`,
section "Short read of the last small pass": S1, S2). My state before it is the snapshot
`/home/analog/gbs15/R15/snap_OPT3`; the diff of `src/` and `utils/` against it is
`/home/analog/gbs15/R15/OPT/p3/pass4.diff`; the sentences whole are appended to
`p3/sentences.md` (11 to 18). Nothing is committed.

### What was done

| ruling | what was done | rows |
|---|---|---|
| 27 (S2) | new `cadence::_annot_gone_short` (utils/annot_mode.tcl): the status line's short form of the two sentences of state `gone`. In `cadence::annot_mode` the whole sentence goes to the Command window and the session window (`cadence::_annot_ciw`, as before through `cadence::_annot_say`) and the status line holds the short form, through `cadence::_annot_fit` as every line of that key. The older sentences of the key reach the status line as before. | R12, R12b, R13, R13b, R14, R14b hold the short form on the status line and the whole sentence said once; R20 measures |
| 28 (S1) | `ase::ui::annot_put_gone` (src/ase_window.tcl): where it takes a kept time's record off for another result in view, the entry says its sentence (`ase::ui::lbl_annot_top_down`), a note, once. Nothing else of the key's road is changed: the values are not made again there. | R19 |
| 29 | nothing built | |

### Ruling 27, measured

Row R20, on the display arm, the status line's label of the schematic window as it comes up
(the way of row B1 of issue 2352's suite: the label's width less its own border, against
`font measure` in the label's font):

| arm | window | label | room | `…earlier run…` | `…another run directory…` | the whole sentence |
|---|---|---|---|---|---|---|
| display, 1366x768 | 1110 px | 486 px | 482 px | 423 px (59 to spare) | 451 px (31 to spare) | 1598 px |
| display, 1920x1080 | 1110 px | 486 px | 482 px | 423 px | 451 px | 1598 px |
| `--logdir`, 1920x1080 | 1110 px | 677 px | 673 px | 423 px | 451 px | 1598 px |

Against the label the reader measured in its own start form (476 px; with the same 4 px of
border, 472 px of room): 49 px and 21 px to spare, by arithmetic, not measured there. The row
asks for 20 px or more to spare in the window as it comes up, and that the whole sentence does
not fit. A first cut of the row also measured a window 960 wide, as row B1 does: on the display
arm this window's label is 336 px there (527 px on the `--logdir` arm), less than either short
form and less than any sentence of these keys, so that leg was taken out and the row says what
it measures. A designer who makes the schematic window that narrow sees the short form cut;
the Command window has the sentence whole.

### Rows red first

On the code before this pass (`p3/pre3`: the snapshot's `src/ase_window.tcl` and
`utils/annot_mode.tcl`, links to the rest), the item's suite on the display arm at 1366x768:
`RESULT: 7 FAILED (131 passed)`: R12, R12b, R13, R13b, R14, R14b (the status line held the whole
sentence, cut) and R19 (the tick went with no word). R20 is green on both sides: it measures
the two forms that those six rows hold on the status line.

### Suites of the pass

The item's suite `test_ase_tran_infotimes_2354`, each arm by one guarded start (`p3/arms6.txt`),
after the last edit of any file a suite reads:

| arm | result | before this pass |
|---|---|---|
| no display | `RESULT: ALL PASS (74 checks)`; one `skip:` (U1..U27c R1..R20) | 74 checks |
| display, 1366x768, openbox | `RESULT: ALL PASS (138 checks)`; `skip: U20b`, `skip: U21b` | 136 checks |
| display, 1920x1080, openbox | `RESULT: ALL PASS (138 checks)`; the same two skips | 136 checks |
| `--logdir` | `RESULT: ALL PASS (140 checks)` | 138 checks |

Two rows are new: R19, R20. `test_annot_stale_0684` (row F29): `ALL PASS (56 checks)` on the
display arm and with no display. `test_op_annot` (row V43): `ALL PASS (493 checks)` on the
display arm, `ALL PASS (486 checks)` with no display (`p3/fam5.txt`). `test_startup_quiz` was
not run: the bank is not touched. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15opt`: hcases 609,
dcases 600, dups 0, quiz complete 1 with 636 questions, stray 0. The family was not run again.

### What I did NOT do, and why

- The short forms were not measured in the reader's start form (its label of 476 px): the
  figures for it above are arithmetic on the row's measures.
- Sentence 14 of `p3/sentences.md` (another result that holds the time came in view) has no
  row: R19 drives the new run that kept the time, and the one that kept another.
- The key's older long sentences are cut on the status line as before (the ruling's bound).
- No real simulator through the window; the rows use the suite's stand-in executable.

### My own runs of the pass

- The clock: started 16:45:09; the last start ended 16:52:09; this section was closed at 16:53:03.
  No start of mine waited in the guard that I saw.
- Starts: each behind `sh /home/analog/gbs15/R15/ok_to_run.sh`, at `nice -n 15 ionice -c 3`, one
  process tree at a time (`chain5.sh`, then `chain6.sh`, and one probe `m3.tcl` in front of
  them), xschem on a private Xvfb with openbox or with no display, `TMPDIR=/home/analog/t15/opt`
  (0 entries there at the end; `tests/headless/.scratch`: 0; files `*~.sch`, `*~.sym`: 0).
- The first chain's display arms are not used (row R20's first cut); every figure above is from
  `chain6.sh`, started after the last edit of the suite, and for the two older suites from
  `chain5.sh`, started after the last edit of `src/` and `utils/` (16:47).
- Simulators: none by hand; the link's sha256 begins `1053daed011bb0e7` at the end. `/tmp/Xschem.log*`:
  the newest at the end is `18 16:08:41 /tmp/Xschem.log.2`, as at the short read's end (an xschem of another tree); none
  written by me. Nothing of `/tmp/xschem_emergencysave_*` was listed, counted or removed.
- `git status --porcelain`: 15 lines, head `0db0b33c3`; every git call with
  `GIT_OPTIONAL_LOCKS=0`. Nothing committed. No `kill`, `pkill` or `killall`; no background task
  of mine was stopped. `/home/analog/g15k2` was read only (one row of one suite).

## After the join read (18 December)

The driver's rulings on the join read (`/home/analog/gbs15/R15/rulings15_OPT_join.md`; report
`/home/analog/gbs15/driver/join15_OPT.md`, F2 and F3), in the copy `/home/analog/g15j` on
`7eed2a1be`. My folder: `/home/analog/gbs15/R15/OPT/p9/` (the probe `d1.tcl`, its outputs
`out/d1.before.txt` and `out/d1.after.txt`, the arms in `arms.txt`); the diff is
`/home/analog/gbs15/R15/pass_OPTj.diff`. Nothing is committed.

**F2, one sentence.** New `ase::ui::annot_top_unasked`; changed
`ase::ui::annot_ensure_loaded` (the sentence of a results file that could not be put up is
held back where that proc answers 1), `ase::ui::annot_top_show` (notes that it switched
`Operating Point info` on), `ase::ui::annot_top_off` (the note's clause),
`ase::ui::annot_apply` and `ase::ui::annot_menu_sync` (the note of who switched it on goes at
the designer's own tick or untick, and where a key of the schematic switched it off), and the
session's close. Card 42.

The reader's road driven again (`d1.tcl`: the session window, a bench of a transient alone
with the times 5n and 12n, a real run on the simulator behind the user's link, the entry
picked, the list, `OK`, then the entry picked while ticked):

| | before this pass | after |
|---|---|---|
| the entry picked while ticked | two sentences: `ase: could not put the results from '…/tinf_ase.raw' onto the schematic. The reason given was: it could not be read as a results file, or it holds no operating point. …`, then `… went off the schematic: the entry was unticked.` | one: `ase: Transient Operating Points at 5n went off the schematic: the entry was unticked, and the result in view holds no operating point to show in its place.` |
| the end of the next run (`Operating Point info` still on by the entry's doing) | the sentence about the results file, once more | not said |
| the designer unticks `Operating Point info` and ticks it | that sentence, once | that sentence, once |

**Row red first.** A21 (section A, every arm), on the code before this pass (`p9/pre`: the
head's `src/ase_window.tcl`, links to the rest): no display `RESULT: 1 FAILED (74 passed)`,
display `RESULT: 1 FAILED (138 passed)`, A21 alone, which read the error once and the note
without its clause.

**F3, paper.** Limit 4 of the issue file gained the two sentences. Checked against the
reader's road 2 and road 5 first: the Simulation Log's `Run: infotimes 3 of 4 times` beside the
sentence's `at 2 of the 4 times` (the kept file held 22u and 61u; 92u went with the piece
behind the last checkpoint); and the stock ngspice, whose failed run keeps every row, is
refused a bench that names times.

**Runs after the change** (each by one guarded start; `p9/arms.txt`): the item's suite no
display `ALL PASS (75 checks)`, display 1920x1080 `ALL PASS (139 checks)`, `--logdir` `ALL
PASS (141 checks)`, and on the display arm with `/usr/bin` first on the path `ALL PASS (139
checks)`; `test_ase_core` no display `ALL PASS (698 checks)`; `test_ase_preflight` no display
`ALL PASS (381 checks)`; `test_startup_quiz` not run (the bank is not touched);
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. Beside what was asked,
with no display, for the proc that holds the sentence: `test_ase_saved_results_1705` `ALL PASS
(85 checks)`, `test_annot_stale_0684` `ALL PASS (56 checks)`, `test_op_annot` `ALL PASS (486
checks)`, `test_ase_window` `ALL PASS (72 checks)`.

**Two builds of the simulator behind the user's link.** It was replaced at 22:50:34 while this
pass ran (sha256 `b7cbe488…` before, `c505d28f39e38753` after, read at 22:53:32 and at
22:54:59). Every run above was made on the first build and made again on the second
(`p9/arms2.txt`, `out/d1.after.c505.txt`; `p9/arms.b7cbe488.txt` holds the first): the same
check counts, the same verdict of every row on each of the three arms, the same figures of the
road (`time = 5n | id = 341.6u | gd = 13.21m`, one sentence), and row A21 red on the code
before on both. `test_op_annot` and `test_ase_window` ran on the second build only.

**Not done.** The road was driven by the menu's own command and the button's bindings, not by
a real pointer. The display of `Operating Point info` stays on after the untick, as before
(card 8): on such a bench the menu shows it ticked over a sheet with no values. The sentence
is held back by who switched the display on, not by whether the designer has seen it since;
the keys `6` and `Alt-6` say their own line where they are pressed.

## A small pass in the public tree (19 December)

Brief `/home/analog/gbs15/R15/prompts/OPT5.md`: three things that a later reading found, each
measured first. Copy `/home/analog/g15opt2` on `9b493e7ff`; folder
`/home/analog/gbs15/R15/OPT/p10/` (the probes `m.tcl`, `m2o.tcl`, `m2p.tcl`, their outputs in
`out/`, the runs in `arms.txt`, the change as `pass.diff`). Nothing is committed.

### Measured first (the head as it is, real runs on the fork build, no session window)

`out/m.head.display.txt` (a private display) and `out/m.head.nogui.txt` (no display): the same
on both.

1. **The entry's cure.** A transient that names 1.5m and 1.99m (stop 2m), stopped behind its
   first checkpoint and before 1.5m: the entry said `… kept no operating points of its
   transient. Name the times in the transient's form … and run again …`. The same for that
   result saved and selected, for a run that named no time, and for that run after the form's
   row was changed. What the result held: the run's state beside the deck names `1.5m 1.99m`;
   the log's last line is `=== stopped after 0.78 s ===`; the saved folder holds both, and its
   meta says `state_source run` and `stopped 1`. The session's own mark of a stopped run read 1
   over every later run of the probe that ended well.
2. **Times outside the transient.** The form lets them through with a line under the field,
   and the simulator drops them and runs (row P8). A time before a start of saving is kept
   (`tstart` 5n, the time 2n: one row). The deck writes `op`, `dc` and `ac` in front of `tran`
   and `tf`, `noise` and `sens` behind it (`out/m2o.txt`, `out/m2o.2.txt`). With the two times
   30n and 40n behind a stop time of 20n and a transfer function from a source that is not
   there: the run fails (status 1), the Command window says the simulator's `Warning:
   infotimes: 2 of 2 times are outside the run and are dropped …` and then `… the run failed
   before any of the 2 times named in '…' was written (…)`. With a DC sweep of such a source the
   run fails in front of the transient: no warning, the same sentence.
3. **No session window.** Run 1 ends, 5n is put on the sheet (`time = 5n | id = 341.6u | gd =
   13.21m`, the tick on); run 2 of the session is started and stopped: after the stop and the
   event loop the sheet, the file on the window and the tick are as before, with no results in
   view; the same after a run 2 that fails. They went only at the next question asked by hand
   (`ase::ui::annot_ensure_loaded`), with `… at 5n went off the schematic: no result is in view
   now.`

### What is built

Procs (full names). New: `ase::itimes_all_outside`, `ase::itimes_result_facts` (`src/ase.tcl`);
`ase::ui::annot_top_none_says`, `ase::ui::annot_run_ended`, `ase::ui::annot_run_ended_idle`
(`src/ase_window.tcl`). `tests/headless/test_ase_saved_results_1705.tcl`: two entries in the
list of row SVR-D1 (`ase::itimes_result_facts` reader, `ase::run_done` neither). Changed:
`ase::itimes_report` (one case added in front of the two of a run that did not finish; their
words are not touched), `ase::run_done` (asks `ase::ui::annot_run_ended`),
`ase::ui::lbl_annot_top_none` and `ase::ui::lbl_annot_top_notime` (take the session),
`ase::ui::annot_top_picked`, `ase::ui::annot_top_show`, `ase::ui::annot_top_here`,
`ase::ui::annot_put_gone` (the one text).

1. The entry's sentence by what the result holds about its own run: cards 43 to 46; the
   issue file's section "What a result holds about the times its run named" says what a fresh
   result and a saved one hold. Rows A22, A23, A24, A25 (new), A10, P5, U18 (turned).
2. The sentence after a run: card 47. Rows A19b, A19c, P8d (new; P8d is a real run).
3. A session with no window: card 48; the cure is the proc and a short block in `ase::run_done`.
   Rows A26, A26b, A26c, A26d (new; stand-in executables, every arm).

### Rows red first, and the rows that held the old words

On the head's code (`p10/pre`: the head's `src/ase.tcl` and `src/ase_window.tcl`, links to the
rest) with the suite as it is at the end: no display `RESULT: 13 FAILED (73 passed)`, display
`RESULT: 14 FAILED (136 passed)`: the eleven new rows (A19b, A19c, A22, A23, A24, A25, A26,
A26b, A26c, A26d, P8d) and the rows turned to the new words (A10, P5; U18 on the display).

**A red of my own cut, found by row P5.** The first cut asked the window-less session at idle
and nothing more, and passed its three arms. With row A26c added (which leaves the session
with a note of its results file) P5 was red alone on every arm (`1 FAILED (84 passed)` no
display, `1 FAILED (148 passed)` display, `1 FAILED (150 passed)` `--logdir`): the suite does
not turn the event loop between two of its runs, so the question of the first run's end came
up inside the wait for the second, whose start had deleted the results, and the entry went
off in the middle of that run with `no result is in view now`. Cure:
`ase::ui::annot_run_ended_idle` asks nothing while a run of the session's results file is
under way; row A26d holds it (written with the cure; on the head it is red at its last leg,
and it was not run on the cut without the cure, where P5 was the witness).

`/usr/bin/grep -rn` over `tests/` for `kept no operating point`, `Name the times in the
transient`, `failed before any of`, `stopped before any of`, `reached none of the`: hits in
this item's suite alone. Rows that held the old words of the entry's sentence: A10 (now the
sentence with both cures: its fixture has no state of a run), P5 (the entry going off after a
real run with the field emptied: now with the cure of a run that named no time), U18 (as A10,
over the session window's status bar). Rows that hold the sentences after a run and are not
changed: A19, P8, P8b.

### Runs on the tree as it is at the end

Each by one guarded start (`p10/arms.txt`, below its line `== the tree as it is at the end
==`), on the simulator behind the user's link (sha256 `c505d28f39e38753`, read at the start
and at the end): the item's suite no display `ALL PASS (86 checks)`, display 1920x1080 `ALL
PASS (150 checks)` (skips U20b, U21b, as before), `--logdir` `ALL PASS (152 checks)`, display
with `/usr/bin` first on the path `ALL PASS (150 checks)`. With no display: `test_ase_core`
`ALL PASS (699 checks)`, `test_ase_preflight` `ALL PASS (382 checks)`, `test_startup_quiz`
`ALL PASS (837 checks)` (the bank is not touched; the tip was read against the new sentences
and quotes none of them), `test_ase_saved_results_1705` `ALL PASS (85 checks)`,
`test_ase_window` `ALL PASS (72 checks)`, `test_annot_stale_0684` `ALL PASS (56 checks)`,
`test_op_annot` `ALL PASS (486 checks)`, `test_ase_cosim` `ALL PASS (342 checks)`. On a
display: `test_ase_saved_results_1705` `ALL PASS (98 checks)`, `test_ase_window` `ALL PASS
(392 checks)`, `test_annot_stale_0684` `ALL PASS (56 checks)`. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

The three roads driven again on that tree with real runs and no session window
(`out/m.end.display.txt`, `out/m.end.nogui.txt`; the same lines on both): the stopped run and
its saved copy say `… its run was stopped before the first of the 2 times it named, 1.5m, was
written. Run again and let the run go on past 1.5m (…), or name an earlier time … first.`; the
run that named no time says the sentence of before, also after the form's row was changed;
the transfer function behind a transient whose times lie behind its stop time says the
simulator's warning and `… all 2 times named in '…' lie outside the transient, so there was
no operating point to keep before the run failed.`; after the second run was stopped (and
after one that failed) and the event loop the sheet is blank, the file is off the window, the
tick is off, and `… at 5n went off the schematic: no result is in view now.` was said once.

Two holds of the guard fell into the pass (a whole run of the driver's each). The first was
up when I looked at 05:00:25 (my start of 04:58:15 had gone into the guard) and was gone
between 06:28:04 and 06:28:59; the second went up at 06:33:39 (the file's own time) and was
gone by 08:00:21. Nothing of mine was started in them; the
papers and the later rows were written. One background waiter of mine (a script that only
slept) was ended with the harness's TaskStop so that it could be started detached; no `kill`
of any kind.

### Gaps I know of

- The three roads were driven by script (the entry's own command, `ase::ui::do_stop`,
  `ase::run_deck`), not by keys and clicks; the session window's menu was driven only by U18.
- A run that is under way with the entry picked (card 45) is held by a row on a log of the
  suite's own with no closing line, not by a live run.
- The saved result of row A24 is a stopped run with a checkpoint file of the suite's own.
- My display rows read no window's size, so the suite was not run in a home that remembers a
  narrow window.
- "Not asked twice" (the session whose own callback ends the run) is held by row A26c through
  the proc's answer, not by a run through the session's own doors with no window up.
- A session that has a window and whose run a script starts is not asked at that run's end,
  and a question that waits there can still come up inside the wait for its next run: the
  wait for a run under way is in the proc of the window-less sessions alone.
- Limits 13, 14 and 15 of the issue file.

### What the driver must decide

Cards 43 to 48 above, one line each in the hand-back.

## Repair of the small pass (19 December)

Brief `/home/analog/gbs15/R15/prompts/OPT6.md`, the driver's rulings
`/home/analog/gbs15/R15/rulings15_OPT5.md` on the second reading
(`/home/analog/gbs15/driver/verify15_OPT5.md`: holds, five small things). Copy
`/home/analog/g15opt2` on `9b493e7ff`; folder `/home/analog/gbs15/R15/OPT/p11/` (`before/`:
the six files as they stood at the hand-back of the small pass; `pass.diff`: this pass alone
against them; `arms.txt`: the runs; `mut/`: the mutants' share folders). Nothing is committed.

### What is built

1. **A session with a window is asked too** at the end of a run on its results file that its
   own callback does not end. `ase::ui::annot_run_ended` no longer leaves out a session
   because it has a window; it leaves out the sessions that the run's own callback asks: the
   session whose door started the run and the session windows beside it on the file
   (`ase::ui::annot_peers`), so nobody is asked twice. Rows R21 (the window's session, its run
   started by `ase::run_deck`, fails), R22 (a second session with no window on the same
   results file runs by a script and fails), R23 (two session windows on one file, one runs
   through its own door and is stopped: each asked once, the one sentence once), R24 (a
   window's own run that ends well: asked once). The rows count the questions by a trace on
   `ase::ui::annot_refresh_after_run`, which every question at a run's end goes through.
2. **A row for two analyses that name times** (`ase::itimes_all_outside`): row A19d.
3. **`did not end`.** `ase::itimes_result_facts` answers `end running` where the log has no
   closing line and a run of the session's results file is under way in this xschem
   (`ase::run_in_flight`, asked only where the last run is the result in view), and {} where
   none is. `ase::ui::annot_top_none_says` says the sentence of before for `running` and `…
   its run did not end before the first of the 2 times it named, 1.5m, was written. Run again
   and let the run go on past 1.5m, or name an earlier time … first.` for {}. Rows A22 (third
   leg, turned) and A27 (a run under way by a stand-in that sleeps, the entry picked, then
   Stop and the entry picked again).
4. **The issue file**: the two sentences in the list under "with none"; one paragraph on where
   the three sentences for a run stopped, failed or under way are read; Limits 13 and 14 say
   that no run reaches the "ended well, kept none" case and the simulator's line today (a stop
   time that is no plain number fails the run; measured again here, `p11/out/m4.txt`: four
   real runs on the user's link with the stop time a parameter of the netlist, written bare,
   in braces and in quotes, a time behind it and a time within, each failed with the
   simulator's `TSTOP is invalid, must be greater than zero` and kept nothing); Limit 15
   rewritten for what stays. Open 3 and the two sentences of a run that failed, or was
   stopped, before its times are not touched.

### Rows red first

The suite of now on the files as handed back (`p11/pre`, a share folder with the two source
files of `before/`): no display `1 FAILED (87 passed)`, red A22; display `3 FAILED (153
passed)`, red A22, R21, R22. Rows R23, R24, A19d and A27 are green there: they hold what was
true before, and each is turned by a mutant below.

### Runs on the tree as it is at the end

Each by one guarded start (`p11/arms.txt`), on the simulator behind the user's link (sha256
`c505d28f39e38753`, read at the start and at the end).

- The item's suite: no display `ALL PASS (88 checks)`, display 1920x1080 `ALL PASS (156
  checks)`, `--logdir` `ALL PASS (158 checks)`, display with `/usr/bin` first on the path `ALL
  PASS (156 checks)`.
- Mutants (share folders in `p11/mut/`, the item's suite): the session whose own callback
  ends the run not left out (`mA_own_callback_not_left`, display) `2 FAILED (154 passed)`, red
  A26c and R24; the session windows beside it not left out (`mD_peers_not_left`, display) `1
  FAILED (155 passed)`, red R23; the simulator's line taken with two analyses that name times
  (`mB_line_taken_with_two`, no display) `1 FAILED (87 passed)`, red A19d; a run under way not
  told from one that did not end (`mE_under_way_not_told`, no display) red A27; a log with no
  closing line always read as a run under way (`mF_did_not_end_as_under_way`, no display) red
  A22.
- `test_startup_quiz`, run after the last change of a source file: no display `ALL PASS (837
  checks)`, display `ALL PASS (922 checks)`, `--logdir` `ALL PASS (922 checks)`.
- The registered `test_ase_*` suites that name `run_done`, `annot_refresh` or `run_finished`
  (by grep; the arms from the lists of `tests/run_regression.tcl`), with the annotate suites,
  `test_ase_preflight` and `test_ase_optier_0963`, each `ALL PASS`. With no display (check
  counts): `test_annot_stale_0684` 56, `test_op_annot` 486, `test_annot_blank_cause_0909` 27,
  `test_annot_hier_0911` 15, `test_annot_op_behind_tran_1242` 30,
  `test_ase_saved_results_1705` 85, `test_ase_window` 72, `test_ase_core` 699,
  `test_ase_preflight` 382, `test_ase_campaign_1462` 177, `test_ase_campaign_gui_1464` 78,
  `test_ase_campaign_relative_include_1929` 34, `test_ase_campaign_stop_and_front_1946` 18,
  `test_ase_choose_applies_all_2185` 2, `test_ase_conv_gui_1460` 45, `test_ase_cosim` 342,
  `test_ase_log_last_line_names_the_door_2014` 4, `test_ase_meas_1443` 117,
  `test_ase_optier_0963` 111, `test_ase_param_row_handover_2074` 8, `test_ase_plot_outputs`
  131, `test_ase_plot_row_cure_2023` 12, `test_ase_probe_deck_1724` 230. On a display:
  `test_annot_stale_0684` 56, `test_op_annot` 493, `test_annot_blank_cause_0909` 27,
  `test_annot_declutter_1244` 134, `test_annot_show_menu` 36, `test_ase_saved_results_1705`
  98, `test_ase_window` 392, `test_ase_core` 699, `test_ase_campaign_gui_1464` 164,
  `test_ase_campaign_relative_include_1929` 38, `test_ase_campaign_stop_and_front_1946` 38,
  `test_ase_choose_applies_all_2185` 26, `test_ase_conv_gui_1460` 105, `test_ase_cosim` 342,
  `test_ase_log_last_line_names_the_door_2014` 13, `test_ase_param_row_handover_2074` 19,
  `test_ase_plot_outputs` 295, `test_ase_plot_row_cure_2023` 32. No row of another suite
  turned.
- `tclsh tests/headless/issue_stamp.tcl`, after the last edit of the issue file: `ISSUE-STAMP:
  ok (0 problems)`.

One hold of the guard fell into the pass (a whole run of the driver's): the file's own time is
09:49, my start of 09:50:05 went into the guard, it was still up when I looked at 11:19:34 and
the start had run by 11:22:17. Nothing of mine was started in it. No `kill` of any kind; at
the end no process of mine is left, the temp folder and the suites' scratch folder are empty.

### Gaps I know of

- Rows R21 to R24 drive the runs by `ase::run_deck` and by the window's own Run of a netlist
  that is there (`ase::ui::do_run_existing`), with stand-in executables; no key and no click.
- `did not end` is held by a log of the suite's own with no closing line; an xschem that
  ended during a run was not made.
- Rows R23, R24, A19d and A27 hold what was true before this pass too: they are green on the
  files as handed back, and red against the mutants named above.
- "A stop time that is no plain number fails the run" is measured for a parameter of the
  netlist in three spellings; a stop time given by a variable of the simulator's own command
  language was not tried (I know of no field of the forms that sets one in front of the
  transient).
- The family's suites ran once each on each arm; none was run a second time.

## A last small pass (19 December)

Brief `/home/analog/gbs15/R15/prompts/OPT7.md`; the driver's rulings 7 to 11 in
`/home/analog/gbs15/R15/rulings15_OPT5.md` on the closing read
(`/home/analog/gbs15/driver/close15_OPT6.md`: holds, four small things). Folder
`/home/analog/gbs15/R15/OPT/p12/` (`before/`: the six files as they stood before this pass;
`pass.diff`: this pass alone; `arms.txt`: the runs; `pre/` and `mut/`: share folders). Nothing
is committed.

1. **Row A28**: a saved result whose log has no closing line, selected while a run of the
   session is under way: the entry says `did not end` and not to let the run go on. With the
   test `[ase::result_view $key] eq {}` taken out of `ase::itimes_result_facts`
   (`mut/mV_view_test_out`, no display): `1 FAILED (88 passed)`, red A28.
2. **The comment over row SVR-D1's list** in `tests/headless/test_ase_saved_results_1705.tcl`
   says who `ase::run_done` asks now.
3. **The order of the asked: built**, five lines of code and four of comment in
   `ase::ui::annot_run_ended`: a session that shows a kept time's values asks at the next
   turn of the idle queue as before, one that holds only the note of its results file a turn
   later, so also behind the sessions that the run's own callback asks. Row R25 (two session
   windows and a session with no window on one results file; the session with no window put
   the file's numbers, the first window shows a kept time, the second runs through its own
   door and keeps none): the first window's sentence is the one of its own result (`… kept no
   operating points of its transient …`), one sentence, each session asked once. The row on
   the files as before this pass (`pre/`, display): `1 FAILED (157 passed)`, red R25 (the
   note held, one sentence, each asked once, and the sentence not the window's own reason).
4. **The issue file**: the paragraph under "with none" says for a run stopped or failed what
   it said, and for a run under way that no run's end has spoken yet and that the entry is
   live at a session window where the tick of the run before is still on; one sentence on the
   order of the asked beside rows R21 to R24.

Runs, each by one guarded start (`p12/arms.txt`): the item's suite no display `ALL PASS (89
checks)`, display 1920x1080 `ALL PASS (158 checks)`, `--logdir` `ALL PASS (160 checks)`, display with
`/usr/bin` first on the path `ALL PASS (158 checks)`; `test_ase_saved_results_1705` no
display `ALL PASS (85 checks)`, display `ALL PASS (98 checks)`; `test_startup_quiz` no
display `ALL PASS (837 checks)`; `tclsh tests/headless/issue_stamp.tcl` `ISSUE-STAMP: ok (0
problems)`. The first display run of the pass and the first run on the files as before were
made with row R25's scene not yet right (the session with no window did not hold the note:
the file was on the sheet already, and a session that finds its file there attaches nothing)
and are in `arms.txt` above the line `== again … ==`; both were run again. No hold of the
guard fell into the pass; no `kill` of any kind.

Gaps: row R25 makes the note by the product's own proc (`ase::ui::annot_ensure_loaded` on a
sheet with no file), not by an earlier run of that session; the order is held on the three
display arms once each; other suites than those named were not run in this pass.

## About my own runs

- Minutes: started 09:58:28, the last start ended 12:21:37. The hold of the gate of another
  tree lasted from 10:35:53 to 11:41:48 (66 minutes), during which nothing was started and the
  papers, the reviews of my own code and the later rows were written.
- `/tmp/Xschem.log*`: the newest was `17 20:36:51` (`/tmp/Xschem.log`) before my first start
  and is `17 20:36:51` after my last: no start of mine wrote a session log there
  (`TMPDIR=/home/analog/t15/opt` on every start; the throwaway test homes were made there and
  removed by their owners; the folder is empty at the end).
- xschem's own folders in `/tmp`, which do not follow `TMPDIR` (`xschem_web_*`,
  `xschem_undo_*`, `xschem_emergencysave_*`): 120, 1 and 97 that are still there were made
  inside the minutes of my runs, and 239, 3 and 196 of today outside them. Other sessions' runs
  were live in the same minutes (xschem processes started in `/home/analog/gcp0/tests` and
  `/home/analog/g15g` at 12:21), so the names do not say whose they are. What I can say: none
  of my starts timed out; this item's suite left none in its last seven runs (no folder of
  12:13 to 12:18), the window probe left none, and one family suite run again alone with the
  folder counted before and after (`test_ase_tran_temp_schedule_2334`, display, 12:21) left
  none, the two made in that half minute belonging to the two processes named. I removed none.
- Autosave files (`*~.sch`, `*~.sym`, leaving out `tests/headless/.scratch`) in the copy: 0 at
  the start, 0 at the end. `tests/headless/.scratch` is empty at the end.
- One background task of mine (a list of suites waiting in the guard while the hold lasted)
  was ended with the harness's TaskStop so that the order of the runs after the hold was mine
  to set; no `kill`, `pkill` or `killall` was run. No process of mine is left.
- No schematic of the tree was saved: the suite's sheets are files it writes into its scratch
  folder; the probes load `sky130_tests/test_nfet_TRAN` with the autosave off and end with the
  sheet marked unmodified (`git status --porcelain -- sky130A`: nothing).
- `/home/analog/dev/ngspice-ver_55` was read only (its paper and the staged binary through
  `~/.local/bin/ngspice`); `build-ver_55/src/ngspice` was never run.
- `git status --porcelain`: 14 lines (11 changed, 3 new); nothing committed.
