# R11-K: the boxes of a session (issues 2130, 2131, 2132, 2133)

Item K of the eleventh round of the batch of issue 1915. Builder's receipt, first cut. Copy
`/home/analog/g11k`, started on the round's trunk `ead893747`; nothing committed. Probes, logs
and the rehearsal: `/home/analog/gbs15/R11/K/` (`logs/verdicts.txt` has one line per run).

Verdict: **done** for the four cards; four open cards and six confirm cards for the user;
nothing measured on the user's own X server (every measurement is under openbox on a private
Xvfb, at 1920x1080 and 1366x768, on the suites' bench and in the user's form).

## Procs and C functions changed or added (full names)

Changed (all in `src/ase_window.tcl`; no C function, no change to `src/xschem.tcl`):

- `ase::ui::lbl_rdel_confirm` (issue 2131): its argument is now the list of names (it was a
  count).
- `ase::ui::rdel_delete` (issues 2131, 2132): hands the names to the sentence; asks
  `ase::ui::confirm_safe_default` for the box it made.
- `ase::ui::rsave_ok` (issue 2132): asks `ase::ui::confirm_safe_default` for the box
  `<name> exists. Overwrite?`.
- `ase::ui::load_state_ok` (issue 2130): names the session window as the window the box stands
  on (the fifth argument of `ase::ui::confirm`, from a variable `over` set on the line before).
- `ase::ui::confirm_over` (issue 2130, repair pass 1): TWO statements added. Before
  `wm geometry`: `catch {set y [ase::ui::confirm_off_pointer $w $over $x $y $bw $bh $fx $fy]}`;
  after `wm deiconify`: `catch {raise $w}`. Shared by every box that is placed over its
  window: the two Results boxes (issue 2069), the Load State box, the two Save State boxes.
- `ase::ui::save_state_ok` (issue 2130): names the Save State dialog, in both calls.
- `ase::ui::campaign_results` (issue 2133): ONE line, in the arm that makes the toplevel:
  `catch {ase::ui::campres_aside_arm $key $w}`.

Added (all in `src/ase_window.tcl`):

- `ase::ui::lbl_fold` (issue 2131), after `ase::ui::lbl_rdel_confirm`.
- `ase::ui::campres_aside_step`, `ase::ui::campres_aside_ms`, `ase::ui::campres_aside_arm`,
  `ase::ui::campres_aside_end` (repair pass 1), `ase::ui::campres_aside_later`,
  `ase::ui::campres_aside`, `ase::ui::campres_aside_on`, `ase::ui::campres_aside_place`
  (issue 2133), between `ase::ui::campres_onscreen` and `ase::ui::campres_follow_ms`.
- `ase::ui::confirm_off_pointer`, `ase::ui::confirm_clear_y` (issue 2130, repair pass 1),
  directly after `ase::ui::confirm_over`.

NOT changed, though the plan row names them: `ase::ui::rdel_dialog` (the dialog is as it was),
`ase::ui::rdel_go` (it already deletes the names it is given), `ase::ui::save_state_modal`
(it waits on the Save State dialog, whose `OK` is `ase::ui::save_state_ok`),
`ase::ui::campres_win` (the reader of the window's path; the window is made by
`ase::ui::campaign_results`), `ase::ui::confirm`, `ase::ui::confirm_safe_default`,
`ase::ui::confirm_owned_by`, `ase::ui::confirm_drop`, `ase::ui::campres_onscreen`,
`place_inside_screen`.

## What is built

### Issue 2130 (card `over`): the boxes of `Load State` and `Save State` over their window

`ase::ui::load_state_ok` and `ase::ui::save_state_ok` asked through `ase::ui::confirm` with no
window named, so the window manager placed the box. They now name it: the session window for
`Discard unsaved edits of this session and load …?` (its browser is destroyed before the box is
made), the Save State dialog for both overwrite questions (`… exists. Overwrite?` and the
read-only one). `ase::ui::confirm_over` (issue 2069) then centres the box on that window,
keeps it whole inside the screen and makes it that window's own for the window manager. Since
repair pass 1 (below) that proc also raises the box once and keeps the row of its buttons off
the pointer.

Measured under openbox (suite, 1920x1080; the same figures at 1366x768): before, the session
window at `+61+92` and the box at `+58+786`, then `+301+212` and `+6+24`; now `+359+250` and
`+599+370`, centred. Save State: before, the dialog at `+201+140` and the box at `+10+795`; now
`+169+173`. The session window or the dialog dragged to the screen's lower right corner: the
box whole inside the screen (at 1366x768: the box at `+1078+636`, `+982+681`). The session
window minimized with the browser up: the box is placed by the window manager, in view
(`+1078+20` at 1366x768), the session window stays minimized. The keyboard is where it was: on
`OK` at Load State (left: open card K-O2), on `Cancel` at Save State.

### Issue 2131 (card `name`): the Delete box names what it deletes

`Delete first?` for one result; `Delete 3 saved results: fourth, third, second?` for up to
three (the order of the list); `Delete 5 saved results: a, b, c and 2 more?` beyond. The
sentence and the deletion read one list (`ase::ui::rdel_delete` gives `$names` to both), so the
box deletes what it names: with three rows asked and another row clicked under the box, `OK`
removed the three and left the fourth (row K2131-D2, on the disk). Long names: the sentence is
folded into lines of at most 72 characters (`ase::ui::lbl_fold`), a name over 64 characters is
shown cut with `…`; the box with three 64-character names is 608 by 150 pixels, whole inside
1366x768 with its buttons, also with the dialog at the screen's corner (the box at `+757+613`).
The replaced result: a line in the issue's Limits, nothing built (the option `check` was not
chosen).

### Issue 2132 (card `cancel`): the two boxes of the Results dialogs start on `Cancel`

`ase::ui::rdel_delete` and `ase::ui::rsave_ok` ask `ase::ui::confirm_safe_default` for their
box, the proc the overwrite box of `Save State` has used since September: the keyboard on
`Cancel`, and Return on the box bound to the dismissal. Before: `Delete`, Return deleted the
result; `Save As` with a name that exists, Return, Return wrote over the saved result and
closed the Save dialog (rows K2132-C1 and K2132-C2 on the code before: `{1 proceed 1 1 0 0
{Deleted 1 saved result.}}` and `{1 1 {keep exists. Overwrite?} proceed 1 1 0 0}`). Now both
Returns leave the disk as it was and the dialog up, saying nothing. `OK` is one click, or Tab
and the space bar (row K2132-C3). The third box of the family (Load State) is left on `OK`
(row K2132-C5).

### Issue 2133 (card `aside`): a second Campaign Results beside the first, or a step off it

`ase::ui::campaign_results` marks a toplevel it makes (`ase::ui::campres_aside_arm`: a mark in
`dlg(<key>,campres,aside)` and a `<Map>` and a `<Configure>` binding). At the window's events
on the screen (`ase::ui::campres_aside`, 60 ms after an event, one call pending at most), for
a second and a half from the first look (`ase::ui::campres_aside_ms`; the place a window
manager gives a new window can arrive after the window is shown, and a single look would then
have read the place of before): the room rule of issue 1932 is asked first (`ase::ui::campres_onscreen`), then, if the window's corner is less
than a step (32 pixels across AND down) from the corner of another session's Campaign Results
(on the screen or minimized), `ase::ui::campres_aside_place` (figures alone) gives a place:
left of that window, else right of it, where the room has the width; else steps of 32 pixels
in four directions until the corner is a step clear of every other; always inside the room.
The window is moved with `wm geometry`; nothing is raised, no keyboard is asked for. A window
painted anew in place (issue 2088), raised (issue 2087) or dragged after that time is never
looked at: the mark is set only where the toplevel is made.

By the card's figures (room 1350 by 720, window 671 by 720 with its frame at `+679+0`): the
second to `+8+0`, a third to `+647+0` (row K2133-P1). Measured: see the issue file and
"The user's form" below.

### The quiz (`src/startup_quiz_bank.tcl`)

- CORRECTED, because this item made it wrong: `results-delete-box-over-dialog` (topic `ASE-L
  saved results`): its question quoted `Delete 1 saved result?`, its explanation said "with
  the keyboard on OK", its proof asked `[ase::ui::lbl_rdel_confirm 1]`.
- Added under a new topic `ASE-L boxes` (3 of 6): `delete-box-names-what-it-deletes` (2131),
  `results-boxes-start-on-cancel` (2132; a false statement), `state-boxes-over-their-window`
  (2130). Added under `Campaign Results` (now 4 of 6): `campres-second-beside-first` (2133).
- Each proof quotes a piece of a line that is this item's alone.

### The suites

New, each registered in BOTH lists of `tests/run_regression.tcl` before
`"headless/test_no_untitled_litter"`:

- `tests/headless/test_ase_state_boxes_over_window_2130.tcl`
- `tests/headless/test_ase_delete_box_names_result_2131.tcl`
- `tests/headless/test_ase_delete_overwrite_boxes_start_on_cancel_2132.tcl`
- `tests/headless/test_ase_campres_second_beside_first_2133.tcl`
- `tests/headless/session_boxes_fixture_2130.tcl`: NOT a suite (it starts no xschem): the
  bench, session window and box helpers of the first three, taken from the suite of issue 2069.

Rows of the tenth round that turned, each with its old and new claim:

| suite, row | old claim | new claim | why |
|---|---|---|---|
| `test_ase_results_box_over_dialog_2069` W1 | the box `Delete 1 saved result?`, the keyboard on its OK | the box `Delete first?`, the keyboard on its Cancel | 2131, 2132 |
| same, W2 | dialog off the screen: inside, above, keyboard on OK | inside, above, keyboard on Cancel | 2132 |
| same, W3 | `keep exists. Overwrite?` centred, inside, above, keyboard on OK | the same, keyboard on Cancel | 2132 |
| same, W6 | windows minimized: the box on its dialog, keyboard on OK | the same, keyboard on Cancel | 2132 |
| `test_ase_saved_results_1705` SVR33 | `lbl_rdel_confirm 1` and `3` say `Delete 1 saved result?`, `Delete 3 saved results?` | `lbl_rdel_confirm {r1}` says `Delete r1?`, three names `Delete 3 saved results: r1, r2, r3?` | 2131: the argument is the names |
| same, SVR47 | the box's text equals `lbl_rdel_confirm 2` | the box says `Delete 2 saved results:` and names `second` and `third` | 2131 |

The helper `t_where` of the 2069 suite now answers the BUTTON that holds the keyboard
(`proceed`, `cancel`) where it answered 1 or 0 for "on OK"; rows W7 and W13 read the same
places as before. No row of the tenth round pressed Return to answer `OK` in a Delete or
Overwrite box: W10 and W11 press Return on `Cancel` (kept, green), W13 presses Return on `OK`
in the Load State box (kept, green: that box is left on `OK`).

### Repair pass 1 (after the second reading; 10 December 2026, begun 11:40)

The second reader (`/home/analog/gbs15/driver/verify11_K.md`) found 1 HIGH and 1 MEDIUM made
by this item (both issue 2130) and 5 LOW. The rulings are `/home/analog/gbs15/R11/
rulings11_K1.md` (R1 to R6). "The first cut" below is this copy's Tcl as handed back at 10:43,
kept as a share folder (`/home/analog/gbs15/R11/K/before_p1`) and run through
`XSCHEM_SHAREDIR`, as the reds of the first pass were.

- **R1 (F1, HIGH): the box comes to the FRONT once at its making. Built in the SHARED proc
  `ase::ui::confirm_over`, for all callers**: `catch {raise $w}` directly after
  `wm deiconify $w`. Only the box is raised; the keyboard is not asked for; a box the window
  manager places (its window not on the screen) is not raised, as before the round. Suite
  2069 and the Results boxes' rows stayed green on the three arms, so the caller-only form
  was not needed. NOT built: the box starting on `Cancel` (open card K-O2, the user's).
- **R2 (F2, MEDIUM): no button of the box under the pointer. Built in the SHARED proc too**:
  `ase::ui::confirm_over` asks `ase::ui::confirm_off_pointer` for the box's place down before
  it sets it; the figures are `ase::ui::confirm_clear_y` (no window asked, so the arm without
  a display tries them). When the pointer would lie in the ROW of the box's buttons (the
  buttons' frame, 16 pixels of gaps and the frame's lower edge counted in, across the whole
  box), the box goes up or down, the shorter way that stays inside the screen and on its
  window, until the pointer is above or below that row; with no such place it stays. The
  row, and not each button, on purpose: it needs no figure of where a button lies inside the
  box before the box is shown, and it errs to the safe side. The Results boxes kept every
  row (they lie well clear of their dialog's buttons; in the reader's double-click table of
  40 cases at each size no box stands at another place than in the reader's run).
- **R3 (F3, LOW)**: the mark `dlg(<key>,campres,aside)` is dropped when its time is over (a
  timer set at the first look, `ase::ui::campres_aside_ms` + 60 ms) and when the window is
  destroyed (a `<Destroy>` binding): `ase::ui::campres_aside_end`. A window that goes takes
  its two timers with it (that one and a look still pending), cancelled by their script,
  because a session that closes clears `dlg` before it destroys its windows. Row K2133-A7.
  The two bindings stay; the reader's count is in issue 2133's Limits.
  **A defect of my own first form of this repair, found by the family run and cured in this
  pass**: the timer was left pending when its window was gone, and row HY2 of
  `test_ase_campaign_gui_1464` (no timer of the suite's left at its end) went red on the
  display arm (`1 FAILED (163 passed)`, three `ase::ui::campres_aside_end` timers listed;
  `logs/rfam_gui_test_ase_campaign_gui_1464.log`). After the cure: 164 checks green, and row
  K2133-A7 reads that no timer of the rule is left once the window is closed.
- **R4 (F4, LOW)**: nothing built. K-C6 says the cost in full with the reader's two steps and
  stands in issue 2133's Open list (Open 4; the stamp says `open=4`); K-L3's last sentence
  reads "after its first second and a half a place you give it by hand stays" and says that
  at 1920x1080 the window manager's own placing already puts the second a step off.
- **R5 (F5, LOW)**: the proof of `state-boxes-over-their-window` pins code: `set over [dict get
  $wins $key]`, `[list ase::ui::do_load_state_from $key $path] $over` (the comment moved to a
  line of its own, the window to a variable) and `catch {raise $w}` in
  `ase::ui::confirm_over`; its explanation says the boxes come up in front. K-O3 says that
  row K2130-L5 pins the built option and turns with the answer `free`. `NUMBERING.md` is the
  driver's (not edited). Row SVR47's either order: unchanged (the list's order is the saved
  time; the row reads both names).
- **R6 (F6, F7, older LOW)**: not built; defect cards K-D3 and K-D2 below, with the reader's
  steps.

Rows, red on the first cut and green now (suite `test_ase_state_boxes_over_window_2130`, whole
output kept in `/home/analog/gbs15/R11/K/logs/full_r1p_*` (first cut) and `full_r1_*`, the
same at 1920x1080 and at 1366x768; row K2133-A7 in `full_r2p_*` and `full_r2_*`):

| row | red on the first cut, as printed | now |
|---|---|---|
| K2130-P1 (both arms) | `RAISED:invalid command name "ase::ui::confirm_clear_y"` five times | `{100 94 103 136 100}` |
| K2130-F1 | `{1 {.ase5.body.ana .ase5.body.ana.tv .ase5.body.ana} 0 1 1 1 1}`: on the screen at the box's `OK`, middle, `Cancel` is the second session window; the box not above it; windows lowest first `. .ase4 .ase4.confirm .ase5` | `{1 {box box box} 1 1 1 1 1}`; windows `. .ase4 .ase5 .ase4.confirm` |
| K2130-P2 | `{1 1 0 0 0}` at each of the three places: the box's `OK` under the pointer, the state written over, the dialog gone | `{1 1 1 1 1}` three times: at 1920x1080 the dialog's `OK` `48x29+14+582`, the pointer `+38+584`, the box's `OK` at `+14+547` (first cut: `+14+557`); at 1366x768 `+14+426`, `+38+428`, `+14+391` (first cut `+14+401`) |
| K2130-P3 | `{1 1 1 1 0 0 1 1}`: with the pointer where the box's `OK` comes, the box stood at the same place, its `OK` under the pointer | `{1 1 1 1 1 1 1 1}`: the pointer away: the box's middle on the dialog's (0 across, 0 down); the pointer there: 23 pixels higher, the same place across |
| K2133-A7 | `{1 1 1 1 0 1 0}`: the mark stayed after the window was closed, a look's timer was still pending then, and the mark stayed with the window left alone | `{1 0 0 1 1 1 0}` |

Guards of the first pass, all green before and after the repair: every other row of the four
suites, of suite 2069 and of suite 1705.

The suites after my LAST change of any product, suite or quiz file (`src/ase_window.tcl`
and the suite of issue 2133 at 12:09:00, the cure of the timer above; the quiz bank 11:48:03,
the fixture and the suite of issue 2130 by 11:49:27; the first run of this table ended
12:09:57, tags `rq` and `rq1366`; one process tree at a time, each behind the guard, niced).
The same table was green before that last change too (tags `rp`, `rp1366`, 11:51 to 11:54):

| suite | `--nogui` | display | `--logdir` | display at `AUDIT_SCREEN=1366x768x24` |
|---|---|---|---|---|
| `test_ase_state_boxes_over_window_2130` | PASS 2, 1 skip | PASS 13 | PASS 13 | PASS 13 |
| `test_ase_delete_box_names_result_2131` | PASS 2, 1 skip | PASS 6 | PASS 6 | PASS 6 |
| `test_ase_delete_overwrite_boxes_start_on_cancel_2132` | PASS 1, 1 skip | PASS 7 | PASS 7 | PASS 7 |
| `test_ase_campres_second_beside_first_2133` | PASS 4, 1 skip | PASS 11 | PASS 11 | PASS 11 |
| `test_ase_results_box_over_dialog_2069` | PASS 1, 1 skip | PASS 14 | PASS 14 | |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 | PASS 92 | |
| `test_ase_window` | PASS 72 | PASS 392 | | |
| `test_ase_dialogs` | PASS 38, 1 skip | PASS 408 | | |
| `test_startup_quiz` | PASS 616 | PASS 701 | | |
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 | |
| `test_ase_campaign_gui_1464` (row HY2) | PASS 78 | PASS 164 | | |

Each `skip:` line names the rows that need a display. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)` (12:23:21, after the last edit of an issue file at 12:11). The
family and the fences after the repair: "The runs", its last block.

The reader's probes, copied into `/home/analog/gbs15/R11/K/rep/` (`p1.tcl`, `p23.tcl`, `ku.tcl`
with my scratch workarea's name) and run on the repaired copy (`rep/pr.sh`, logs in
`rep/logs/`: `*_rep_*` before the cure of the timer, `*_rep2_*` after it, the same tables),
beside the reader's own tables (`/home/analog/gbs15/R11/Kv/logs/`):

| probe, part, rows | the reader's table (the first cut) | after the repair |
|---|---|---|
| `p23.tcl` `two`, T4 (1366x768 and 1920x1080) | the box `287x99+499+310`, above the second window 0, under the box's middle `.ase5.body.ana.tv` | the same place, above the second window 1, under the box's middle `.ase4.confirm` (the box) |
| same, T5 | the active window `Load State`, Tk's keyboard on the box's `OK`; the first session window raised: the box in view | the same; the box was in view before that raise |
| same, T6 | at the box's middle `.ase5.body.ana.tv`; ONE Return: the edit kept 0 | at the box's middle `.ase4.confirm`; ONE Return: the edit kept 0 (open card K-O2: the question is now in view first, as before the round) |
| `p23.tcl` `strip`, Q6, the read-only box, the pointer in row 2 of the dialog's `OK`, the dialog left, bottomleft, topleft | `own state as it was 0`, `dialog still up 0` (three places, both sizes) | `own state as it was 1`, `dialog still up 1` (three places, both sizes); the box's `OK` 10 pixels higher (`+14+391` for `+14+401` at 1366x768) |
| same, the dialog mid, row 2 | the pointer on the box's row between its buttons (`.ase4.confirm.btns`), nothing written | the box 10 pixels higher, nothing written |
| same, row 14 of the dialog's `OK`; the box `State … exists. Overwrite?` at the five places | nothing written | nothing written (the one-line box 1 pixel higher where the pointer was on its lower edge) |
| `p1.tcl` `keys` (60 box answers, 1366x768) | | line for line the reader's table (times aside): every answer as it was |
| `p1.tcl` `dbl` (40 cases at 1366x768, 40 at 1920x1080: a double click at the middle of the button that raises the box) | nothing destroyed in any | line for line the reader's table (times aside): no box at another place, nothing destroyed in any |
| `ku.tcl` road U3, the user's form at 1366x768 (`reh/logs/U3rep_1366.txt`) | U3.1 the schematic window used: the box `505x108+589+239` wholly under it (at its `OK`, middle, `Cancel`: `.drw`); U3.2 the Waveforms window used: the box's `OK` half under it | U3.1 and U3.2: at the box's `OK`, middle and `Cancel`: the box; windows lowest first `.ciw .libmgr .x1 .ase4 . .ase4.confirm` and `.ciw .libmgr . .ase4 .x1 .ase4.confirm`. ONE Return there still empties the run directory typed before (K-O2). The tree's `sky130A` clean after the run |

What changed in this pass that the rulings do not name: the quiz question's explanation
gained "and come up in front of the other windows" (the proof pins the raise); the fixture
`tests/headless/session_boxes_fixture_2130.tcl` gained four helpers (`t_wait`, `t_clickat`,
`t_point`, `t_onscreen`); `ase::ui::load_state_ok` holds the session window in a variable
`over` (for R5's proof). Nothing else.

What this pass did NOT run: the whole regression (the driver's); the user's own X server; a
click or a key that passes the X server and the window manager (the rows and the reader's
probes generate them; "a window used" is a raise and the keyboard given to it); the
read-only box of Save State in the user's form (its case needs a state opened read-only);
the first cut's reds for the reader's probes (the reader's own logs are that table); the
`--logdir` arm of `test_ase_window`, `test_ase_dialogs`, `test_startup_quiz` and of the wider
family list; a replay of the session log (K-D3: nothing of these roads is in it); other
window managers than openbox.

## Rows and how each was seen red

"Before" is the Tcl of `/home/analog/g11o` (the code before the round) AND the Tcl of this
copy's starting commit `ead893747`, each kept as a share folder (`/home/analog/gbs15/R11/K/
before_o`, `before_k`) and run with this copy's binary through `XSCHEM_SHAREDIR` (the binary
is the trunk's in both: the roads are Tcl). Every red below was seen on BOTH folders, with the
whole output kept (`logs/full_before_*`).

| row | red before, as printed | green before (a guard) |
|---|---|---|
| K2130-L1 | the box at `+58+786` and `+6+24`, not centred: `{0 1 1 proceed}` twice | |
| K2130-S1 | the box at `+10+795`: `{0 1 1 cancel}` | |
| K2130-L5 | `{1 0 1 1 0 1}`: the box stayed on the screen when the session window was minimized, and lay UNDER the session window when that came back | |
| K2130-G1 L2 L3 L4 S2 S3 | | yes: the window manager's own placing is inside the screen; the answers are not changed |
| K2131-N1 N2 | `{Delete r10a saved results?}` ... (the count's proc given names) | |
| K2131-D1 | `{Delete 1 saved result?}` | |
| K2131-D2 | `{Delete 3 saved results?}`; the three were deleted, `fifth` kept (that half was right before) | |
| K2131-D3 | the short sentence, a box 192 by 82 | |
| K2131-D4 | | yes: the short box fitted |
| K2132-C1 | `{1 proceed 1 1 0 0 {Deleted 1 saved result.}}`: Return deleted | |
| K2132-C2 | `{1 1 {keep exists. Overwrite?} proceed 1 1 0 0}`: written over, the dialog closed | |
| K2132-C3 | the keyboard started on OK, Tab took it to Cancel | |
| K2132-C4 | the same start (`forced proceed`) | |
| K2132-G1 C5 C6 | | yes (C6, the keyboard left in `Save As`: the question is asked again and nothing is written, before and after) |
| K2133-P1 P2 | no such proc (`RAISED:invalid command name ...`); also on the arm without a display | |
| K2133-A2 A3 A4 A6 | the windows at one place (`0 0` and `0 0`; A6: both at the room's edge), at 1920x1080 and at 1366x768 | |
| K2133-A1 A5 | | yes: on the suite's bench openbox places the two apart at both sizes (before, at 1366x768: `+0+0` and `+713+0`); a dragged window stayed before too |

## What was run (the repaired build; one process tree at a time, each behind the guard)

See "The runs" at the end of this file, written from `logs/verdicts.txt` after the last pass.

## What changed that nobody asked for

1. **The box of `Load State` and the overwrite box of `Save State` belong to their window for
   the window manager** (`wm transient`, inside `ase::ui::confirm_over`): each stays above its
   window and is minimized and brought back with it. Before, a box left up stayed on the screen
   when the session window was minimized (row K2130-L5: red before). The same came with issue
   2069 for the Results boxes. Open card K-O3.
2. **Return with the keyboard on `OK` cancels in the Delete and Overwrite boxes** (after one
   Tab from `Cancel`). Before, the keyboard started on `OK` and Return there answered `OK`.
   It is what `ase::ui::confirm_safe_default` does in the Save State box (row K2132-C4). Open
   card K-O1.
3. **The Delete box can be taller and wider** (up to five lines of 72 characters).
4. **A Campaign Results made anew is brought inside the room at its first look even when more
   than a second and a half passed since it was made** (the room rule's own answer ends 1.5 s
   after a repaint; on a machine that slow the window was left where the window manager cut
   it). Not seen as a difference on this machine.
5. `ase::ui::lbl_rdel_confirm` takes names: a script of the user's that called it with a
   number gets `Delete 3?`. No caller in the tree but `ase::ui::rdel_delete`.

## Neighbouring states tried

- **A second session window**: issue 2133 is that state; a third (row K2133-A3, and the
  rehearsal). Each session window has its own box (`<its window>.confirm`): a box of one is not
  touched by the other (read, not driven).
- **A window minimized**: the session window minimized before the box (K2130-L3) and with the
  box up (K2130-L5); the first Campaign Results minimized (K2133-A4); the session and
  schematic windows minimized under the Delete box (2069's W6, green).
- **At the screen's edge, 1366x768**: K2130-L2, K2130-S1, K2131-D4 and the whole four suites
  once with `AUDIT_SCREEN=1366x768x24`.
- **No display**: the G rows and the P rows; every suite of the family on `--nogui`.
- **The dialog under the box used meanwhile**: another row clicked under the Delete box
  (K2131-D2); another name typed under the Overwrite box (2069's W12, green).
- **`Cancel`, Escape, the box closed by its corner**: K2130-L4, K2130-S3, 2069's W4 (green).
- **A campaign under way**: Load State then closes its browser and asks nothing
  (`ase::ui::camp_busy`, before the box; unchanged, read; the suite of issue 1947 is green).
  Campaign Results opened while a campaign runs is made by the same proc and is looked at the
  same way (read, not driven).
- **The session log** (COMMON point 61): none of these roads writes a line there
  (`ase::ui::log_action` is not called by any proc of this item; grep). The four suites pass
  with the log on (`--logdir`).
- **An older file**: nothing stored or typed is read differently.
- Not met by this item: a block one level down, the autosave, a read-only sheet, a run
  directory that cannot be written (the delete's and the save's own refusals are unchanged:
  the suites of issues 2015 and 2070 are green), undo (no step is pushed).

## The user's form

The user's start line on `tb_bandgap` in a scratch workarea of a throwaway HOME (a copy of
the user's settings as the earlier rounds copied them: the Tip of the day on, `.spiceinit`
with `num_threads=2`), off screen on a private Xvfb at 1366x768 under openbox, the menus
pressed by their labels, the forms by their own fields and buttons (the method and helper
library of the tenth round, `/home/analog/gbs15/R10/K/reh/lib`, read only; my launcher,
lines and probe: `/home/analog/gbs15/R11/K/reh/typed.sh`, `lines_k.txt`, `k.tcl`; the logs
`reh/logs/KA_1366.txt`, `KApre_1366.txt`, `KB3_1366.txt`, `KC_1366.txt`, `KA_1920.txt`). The
start closes the Tip of the day with its `Close`, as a hand does (not in `KC_1366`). After each run: xschem ended by File > `Quit Xschem`,
nothing new or changed in the tree's `sky130A`, no autosave file in the tree.

**The card's "Today" for issue 2133, measured first** (`KApre_1366`, the Tcl of this copy's
starting commit): Tools > `Launch ASE-L`, Session > `Load State` (`ngspice_state1`), Setup >
`Run Directory…`, Simulation > `Campaign…` with a Temperature axis `27 85`, `Run Campaign` (21
s), `Results…`; a second session window from the Command window's line (`ase::open_state
sky130_tests_ase tb_bandgap ngspice_state1`), the same run directory, `Campaign…`, `Results…`:
the first Campaign Results at `663x690+679+0`, the second at `663x690+679+0`. The card is
right.

**After** (`KA_1366`, the same steps): the first at `663x690+679+0`, the second at
`663x690+8+0`, already there 1.2 s after the press; its line above the table and its two
buttons in view; the keyboard on the new window (the window manager gave it, as before). The
same line typed again opens no third window (the state has its window already). The second
dragged onto the first (`+679+0`) and raised: still at `+679+0` two seconds later.

**The boxes** (`KB3_1366`):

1. Setup > `Run Directory…` (the session reads as changed), Session > `Load State`,
   `ngspice_state1` clicked, `OK`: the box `Discard unsaved edits of this session and load
   sky130_tests_ase/tb_bandgap/ngspice_state1?` (505 by 108) at `+588+219`; the session window
   at `+317+0` (1047 by 546): the box's middle 0 across and 35 above the window's middle;
   whole inside the screen, `OK` and `Cancel` in view, above its window, no window over it,
   the keyboard on `OK`. `Cancel`: the session still reads as changed.
2. The session window dragged to `+1166+618` (most of it off the screen), the same: the box
   at `+859+604`, whole inside the screen, its buttons in view, above its window.
3. Session > `Save State` (the form holds `sky130_tests_ase/tb_bandgap/ngspice_state1`; it
   came up at `+983+579`), `OK`: the box `State sky130_tests_ase/tb_bandgap/ngspice_state1
   exists. Overwrite?` (625 by 88) at `+739+617`, whole inside the screen, above the form, the
   keyboard on `Cancel`. Return: the box gone, the state's file byte for byte as it was
   (md5), the form still up.
4. Simulation > `Netlist and Run` (8.7 s, `Status: Ready` on green, `ase: simulation finished
   (exit 0)`), Results > `Save…`, `r10a` typed in `Save As`, `OK`: `ase: Saved r10a.`
5. Results > `Save…` again, `r10a` typed, Return in the field: the box `r10a exists.
   Overwrite?` (224 by 88) at `+919+72`, its middle on the Save dialog's middle (`666x232+698+0`),
   the keyboard on `Cancel`. Return once more: the box gone, the saved result's description
   file as it was (md5), the Save dialog still up, its line empty.
6. Results > `Delete…` (`673x348+691+0`), the row `r10a` clicked, `Delete`: the box `Delete
   r10a?` (173 by 88) at `+941+130`, its middle on the dialog's middle, the keyboard on
   `Cancel`. Return: the box gone, `r10a` on the disk, the dialog's line empty.
7. `Delete` again, `OK` in the box: `r10a` gone from the disk, the dialog says `Deleted 1
   saved result.`, and the Command window `ase: Deleted 1 saved result.`

**With the Tip of the day LEFT UP** (`KC_1366`; the Tip at `636x435+387+251`): the box of
Load State at `+588+219` and the overwrite box of Save State at `+739+617` each come up above
the Tip and under no window, whole inside the screen, the keyboard on `OK` and on `Cancel` as
above. **The session window minimized** with the Load State browser still up, `OK` there:
the box is on the screen at `505x108+859+0` (the window manager's place), its two buttons in
view, under no window; the session window stays minimized.

**At 1920x1080** (`KA_1920`, the two Campaign Results): the first at `663x728+1233+0`, the
second at `663x728+1233+274`: openbox itself puts the second 274 pixels down, more than a
step, so the rule leaves it there (both title bars show; whole inside the room). Dragged onto
the first, it stays. The same steps on the code before were not run at this size.

Not rehearsed in the user's form: the boxes at 1920x1080 (the suites ran there); the session
window minimized AFTER a box came up (row K2130-L5 on the suite's bench); long names in the
Delete box (rows K2131-D3 and K2131-D4 at both sizes); a third session window (the same
state opens the same window; row K2133-A3 on the suite's bench).

## Gaps I know of

- **The user's own X server was not measured**: every figure is under openbox on a private
  Xvfb. That a new box is given the keyboard, and that a box is kept above and minimized with
  its window, is the window manager's doing.
- The two boxes of the Results dialogs were not driven again with the Tip of the day left up
  (issue 2069 measured that: above it); the two boxes of issue 2130 were (above it).
- At 1920x1080 in the user's form the window manager itself puts the second Campaign Results
  274 pixels below the first: they still overlap for most of their area. The card's case (one
  exactly on the other) does not arise there, and the rule does not act.
- A box of one session window with a box of another session window up at once: driven by the
  second reader's probe (row T2 of `p23.tcl`, part `two`; after the repair too): each box is
  its own session's, and `OK` in one leaves the other's edit.
- After repair pass 1: the box is raised ONCE. A box that a script asks for (no click) comes
  in front too (the reader's row T3: above the second window, after the repair). A window of
  another program was not put over the session window.
- The clicks and keys of the new rows are Tk's (`event generate`, the pointer put there); a
  window "used" is a raise and the keyboard given to it. A click that passes the X server
  and the window manager was not made.
- Whether the lower edge of the frame that openbox draws around the box takes a click meant
  for the dialog under it: after the box went up the pointer can lie on that edge (the rows
  read "no window of xschem under the pointer" there); nothing is written either way.
- `ase::ui::campres_aside` was not driven on a machine so slow that the window takes more
  than a second and a half to come up (point 4 above).
- The full regression was not run (the driver's).

## Findings

The second reader's findings F1 to F7 and what became of each are in "Repair pass 1" above
(F1, F2, F3, F5 repaired; F4 a card; F6, F7 older, defect cards). The defect cards of this
item, none repaired here:

### K-D1 (LOW; older in the Save State box, brought to the two Results boxes by the card's own rule; my finding F1 of the first pass): with the keyboard on `OK`, Return cancels

In every box that starts on `Cancel` (the Save State box since September; now three), Return
cancels wherever the keyboard is: `ase::ui::confirm_safe_default` binds Return on the box's
window to the dismissal. Tab to `OK` and Return cancels. Not a loss of data (it fails safe);
a designer who tabs to `OK` and presses Return sees the box go and nothing happen, with no
word. Its question is open card K-O1. Cure's size: one binding on the `OK` button in
`ase::ui::confirm_safe_default` and a row, about ten minutes.

### K-D2 (LOW, OLDER; the reader's F7, my F2 of the first pass, now measured): a Campaign Results opened again by its own form loses the place it was dragged to

`ase::ui::campaign_results` without `inplace` destroys the toplevel and makes it again
(`ase::ui::dialog_frame`), so the window manager places it anew. The reader's steps, in the
user's form at 1366x768 (`/home/analog/gbs15/R11/Kv/reh/logs/U1b_after_1366.txt`, step 8): two
session windows on one bench, each with its Campaign Results up; the second dragged to
`+100+100`; `Results…` pressed again in its own Campaign form: the window is at `+8+0` (the
rule of issue 2133 acts on the window made anew; `+1233+274` at 1920x1080). On the code
before the round, the same press: back at `+679+0`. The place was lost before this item too.
Not on the card's road (the card is about a second session's window). In the Limits of
issue 2133.

### K-D3 (LOW, OLDER; the reader's F6): the session log holds no action line for a result deleted, saved or written over, a state saved or loaded

The reader's steps (`/home/analog/gbs15/R11/Kv/p1.tcl` with the session log on,
`Kv/logs/p6log_after_1366.txt`, the log itself in `Kv/logs/ld_p6log_after_1366/Xschem.log`):
start xschem with `--logdir <folder>`; in a session, Results > `Save…` a name and again the
same name (`OK` in the box), Results > `Delete…` a row (`OK` in the box), Session > `Save
State` (`OK` in the box), Session > `Load State`; read the log. After 60 box answers (three
results deleted, three written over, three states written) it holds `xschem load`, `xschem
netlist` and comment lines (`#= ase: Deleted 1 saved result.`, `#= ase: Saved keep.`, `#= ase:
state saved to …`, `#! ase: cannot save …: permission denied`): no line asks a box and none
answers one. So a replay cannot stand at a box, and it deletes and writes over nothing: it
does NOT end with the session's files (what the session deleted is still there). The item
added no line and took none away.

## What the driver must decide

Nothing that blocks the join. For the join: the section "Join" below. The cards are the
user's.

## Cards (the one list)

**Confirm cards** (a choice made in order to build at all; each is in its issue's Open list):

- **K-C1 (issue 2133, Open 1).** Built: "on the first" is less than a step (32 pixels) across
  AND down between the two windows' corners. Other: only exactly at one place.
- **K-C2 (issue 2133, Open 2).** Built: beside means left of the other window first, then
  right of it; a step is 32 pixels (a title bar). Other: right first.
- **K-C3 (issue 2133, Open 3).** Built: a minimized Campaign Results counts. Other: only one
  that is on the screen.
- **K-C4 (issue 2131, Open 2).** Built: the first THREE names, then `and <n> more`. Other: all
  names (a taller box).
- **K-C5 (issue 2130).** Built: the Load State box stands on the SESSION WINDOW (its browser
  is closed before the box is made). Other: keep the browser open under the box and stand on
  it; that changes when the browser closes, which the card does not ask.
- **K-C6 (issue 2133, Open 4).** Built: a new Campaign Results is looked at for a second and
  a half from its first look on the screen, at every event that gives it a place (the place
  a window manager gives a new window can arrive after the window is shown; the room rule of
  issue 1932 answers a window that grew for the same time). Its cost, in full, as the second
  reader measured it in the user's form at 1366x768: in that time a window you drag is moved
  again. Dragged onto the first: moved off again (to `+8+0`; at 1920x1080 to `+562+0`, where
  the code before the round kept it). Dragged toward the screen's right edge (to `+1066+200`
  about half a second after it showed): 40 ms later at `+679+0` (the room's rule, as before
  the round) and 10 ms later at `+8+0`, because the first lies at `+679+0`: it lands on the
  other side of the screen. After the time a place given by hand stays (`+100+100` held).
  Other ways: ONE look at the window's first showing (a drag is never answered; a place that
  the window manager gives late is read as the place of before, and the card's case comes
  back), or no rule except where the window is as tall as the room (1366x768).

**Open cards** (not built; each with my recommendation):

- **K-O1 (issue 2132, Open 1; defect card K-D1).** Return with the keyboard on `OK` after a
  Tab cancels, in the three boxes that start on `Cancel`. Options: `ok-on-ok` (Return answers
  the button that holds the keyboard) or `leave`. Recommendation: `ok-on-ok`: a designer who
  took the keyboard to `OK` means it, and the first Return (the one the card is about) still
  cancels. Hand steps: Results > `Delete…`, click a row, `Delete`, Tab, Return: the box goes,
  the row is still listed.
- **K-O2 (issue 2130, Open 1; issue 2132, Open 2).** The box `Discard unsaved edits of this
  session and load …?` starts with the keyboard on `OK`. Measured by the second reader, on the
  suites' bench and in the user's form: ONE Return at that box drops the session's unsaved
  edits (the run directory typed before was gone), before the round and after it. In the
  first cut of this item the box could also lie under another window while it held the
  keyboard (the reader's F1); with repair pass 1 the question is in view first, as it was
  before the round. The card `cancel` names two boxes and the brief leaves this one. Options:
  `cancel` (start on `Cancel` as the others; Return then drops nothing) or `leave`.
  Recommendation: `cancel`: it is the same kind of question, and its `OK` loses work.
- **K-O3 (issue 2130, Open 2).** The Load State box now goes off the screen with a session
  window that is minimized while the box is up, and comes back with it. Options: `with` (as
  built, as the Results boxes since issue 2069) or `free` (placed over the session window but
  not tied to it). Recommendation: `with`. Row K2130-L5 pins the built option: answered
  `free`, that row turns and is rewritten with the answer.
- **K-O4 (issue 2131, Open 1).** `Delete r10a?` without quotes, as the card writes it; a
  result called `all` reads `Delete all?`. Options: `quotes` (`Delete 'r10a'?`) or `leave`.
  Recommendation: `leave` (the card's own words), unless names like that are in use.

**Defect cards** (none repaired here; section "Findings"): K-D1 (LOW: Return on `OK` cancels;
its question is K-O1), K-D2 (LOW, older: a Campaign Results opened again by its own form
loses the place it was dragged to), K-D3 (LOW, older: the session log holds no action line
for these roads, so a replay does none of them).

**Look cards**: K-L1, K-L2, K-L3 (section "Look" below; each step was pressed by a rehearsal
at 1366x768).

## Join

Nothing of the committed units was changed in what it does; none of the procs this item
changed was changed by a committed unit (`git log -L`, as the driver's note says). Receipts
read before placing a box: `R11-G-fix.md` (which window a run leaves in front; the keyboard
after a run key) and `R11-C-fix.md` (Quit's boxes and `Save State?`): neither touches
`ase::ui::confirm`, `ase::ui::confirm_over` or the three callers this item changed. The
overwrite box that comes up from a Quit (`Save State?` > Yes > the Save State dialog >
`OK`) is the same `ase::ui::save_state_ok` and now stands on that dialog
(`test_quit_asks_first_1978`, `test_quit_asks_again_1998`, `test_tab_close_under_quit_form_2105`
were run: see "The runs").

Meetings with the items that are being built beside this one:

- **Item M (`/home/analog/g11m`, issues 2134 to 2136), `ase::ui::campaign_results`.** This
  item's ONE line is the `catch {ase::ui::campres_aside_arm $key $w}   ;# issue 2133: a window
  made anew` right after `set w [ase::ui::dialog_frame $w [ase::ui::lbl_campres_title]]`, in
  the `else` arm at the top of the proc. M's lines in that proc start 36 lines further down
  (the table's headings from `ttk::treeview $w.tv`, the three `-values [ase::ui::
  campres_pick_names $cols]`): no line is shared. This item's new procs stand between
  `ase::ui::campres_onscreen` and `ase::ui::campres_follow_ms`; M's `ase::ui::campres_picks`
  and `ase::ui::campres_run_line` are elsewhere. The suite of issue 2133 opens Campaign
  Results through `cr_results` of `tests/headless/campres_fixture_2087.tcl` and reads only the
  windows' places: a change of M to the table's columns or the line above it does not reach
  its rows. Quiz: M adds under `Campaign table` and `Measurements`; this item under `Campaign
  Results` (4 of 6 after it) and `ASE-L boxes` (3 of 6).
- **Item J (`/home/analog/g11j`, issues 2126 to 2129).** `ase::ui::load_state_ok` is this
  item's: in the arm of a session that reads as changed, a comment line and `set over [dict
  get $wins $key]` before the `ase::ui::confirm` call, and `$over` as that call's last
  argument. J changes
  `ase::ui::do_load_state_from` (four lines at its end) and `ase::session_dirty`; no line is
  shared. Rows of this item that read `ase::session_dirty` after an edit made with
  `ase::session_update` (the folder of the saved results changed): K2130-L1 (its first
  element), K2132-C5, and the fixture's `t_edit`. If J's rule made such an edit read as
  unchanged, the box of Load State would not come up and these rows would say so (`no box`):
  they then need an edit J counts as one. K2130-L4 reads the edit itself, not the flag.
- **Items T part 2 and S**: no proc and no suite in common (grep of their diffs for the procs
  above: none).
- The lists: this item's four lines stand before `"headless/test_no_untitled_litter"` in
  both; M adds three lines at the same place: both sets are kept, in any order.
- `tests/headless/test_ase_results_box_over_dialog_2069.tcl` and
  `tests/headless/test_ase_saved_results_1705.tcl` are changed by this item (the table above);
  no other item of the round changes them (grep of the four copies' `git status`).

### The second reader's "For the join", whole (`/home/analog/gbs15/driver/verify11_K.md`)

- The receipt's list of procs changed or added is WHOLE against `git -C /home/analog/g11k diff` (changed:
  `ase::ui::rsave_ok`, `ase::ui::rdel_delete`, `ase::ui::lbl_rdel_confirm`, `ase::ui::load_state_ok`,
  `ase::ui::save_state_ok`, `ase::ui::campaign_results`; added: `ase::ui::lbl_fold` and the seven
  `ase::ui::campres_aside*`). No C function; `src/xschem.tcl` untouched. Its `## Join` section names M, J, the
  two lists and the two turned suites; it does not name what a merged copy must RUN:
- **Item M** (`ase::ui::campaign_results`; the line above the table keeps one height): keep this item's one line
  `catch {ase::ui::campres_aside_arm $key $w}` directly after `set w [ase::ui::dialog_frame $w …]` in the `else`
  arm. The window's HEIGHT is what makes the card's case (at 1366x768 it is as tall as the room, so every window
  lands at `+679+0`); if M changes the height, the place changes. Run on the merged copy:
  `test_ase_campres_second_beside_first_2133` on the three arms and at `AUDIT_SCREEN=1366x768x24`, and the look
  card K-L3 in the user's form at 1366x768 (my `Kv/reh/tv.sh … ku.tcl CARD=U1` reads the two places).
- **Item J** (a session reads as unchanged right after a load): rows K2130-L1 to L5, K2132-C5 and the fixture's
  `t_edit` make their unsaved edit with `ase::session_update` (the folder of saved results) and need the Load
  State box to come up; if J's rule does not count that edit, they print `no box`. Run
  `test_ase_state_boxes_over_window_2130` and `test_ase_delete_overwrite_boxes_start_on_cancel_2132` on the three
  arms on the merged copy; the look card K-L1 makes its edit with Setup > `Run Directory…` and must still raise
  the box (my road U2 reads `ase::session_dirty` after that step: 1 today).
- The quiz: `ASE-L boxes` holds 3 questions, `Campaign Results` 4 after this item (the cap is 6); `test_startup_quiz`
  green in the copy (616 checks); run it again after M's questions go in beside these.
- `tests/headless/session_boxes_fixture_2130.tcl` starts nothing by itself (`test_home_isolation` green, 123
  checks). The four suites stand before `"headless/test_no_untitled_litter"` in both lists.
- `doc/claude/issues/NUMBERING.md` in the copy ends at "the next free number is 2096": 2130 to 2133 are the
  driver's to enter.
- If F1 or F2 is repaired in `ase::ui::confirm_over`, the Results boxes of issue 2069 change with it: suite 2069
  on the three arms, and my `Kv/p1.tcl` (both parts) and `Kv/p23.tcl` (parts `two`, `strip`) give the tables again
  in two minutes (`Kv/pr.sh <tag> <tree> <probe> 380 KV_PART=<part> AUDIT_SCREEN=1366x768x24`).

### What repair pass 1 adds to that

- F1 and F2 ARE repaired in `ase::ui::confirm_over`, so the Results boxes of issue 2069 are
  made by the changed proc: on a merged copy run `test_ase_results_box_over_dialog_2069`,
  `test_ase_saved_results_1705` and this item's four suites on the three arms, and the four
  at `AUDIT_SCREEN=1366x768x24` (here: all green, "Repair pass 1"). The reader's probes are
  copied in `/home/analog/gbs15/R11/K/rep/` and give the tables again in two minutes
  (`rep/pr.sh <tag> <tree> <probe> 380 KV_PART=<part> AUDIT_SCREEN=1366x768x24`).
- The procs changed or added since the reader's list: `ase::ui::confirm_over` (two
  statements), `ase::ui::load_state_ok` (the window in a variable), `ase::ui::campres_aside_arm`
  and `ase::ui::campres_aside` (one statement each); added `ase::ui::confirm_off_pointer`,
  `ase::ui::confirm_clear_y`, `ase::ui::campres_aside_end`. No other item's diff holds
  `confirm_over` (grep of the copies' `git diff` was made in the first pass for the callers;
  the driver's merge shows it for this proc).
- A suite of another item that reads WHERE a box of `ase::ui::confirm` stands, with the
  pointer left in the row of that box's buttons by an earlier step, would now find the box
  up to a row's height higher or lower. None of the suites run here does (the family table
  in "The runs").
- Item J's rule and the rows that need an edit J counts: K2130-F1, K2130-P2 and K2130-P3 use
  the same `t_edit` as K2130-L1 (the reader's note on J holds for them too).
- The quiz: `ASE-L boxes` still holds 3 questions, `Campaign Results` 4; one proof and one
  explanation changed (`state-boxes-over-their-window`).
- `doc/claude/issues/NUMBERING.md`: still the driver's; issue 2133's stamp now says `open=4`.
- Two lessons for `doc/claude/TEST_LESSONS.md`, NOT written there (the file is every item's;
  the driver places them once): (1) "above its own window" (`wm stackorder <box> isabove
  <window>`) does not say a box is in view: a box tied to a window is stacked just above
  that window, under whatever lies over it; read what is on the screen at the box's buttons
  (`winfo containing`) with a second window over the first. (2) A box placed on the dialog
  whose button raised it must be tried with the pointer in the TOP and BOTTOM rows of that
  button and a second click once the box is up, the dialog at the screen's edges: the
  middle of the button proves nothing (the first pass and the reader's 160 cases at the
  middle were all clean).

## COMMON point 76: what was searched

`/usr/bin/grep -rl -i -E "THE RULING IS STILL THE USER'S|leave .{0,40} for me"
doc/claude/issues` (20 files), then those files for `Delete Results`, `saved result?`,
`exists. Overwrite`, `Campaign Results`, `Load State`, `keyboard on`: none. `tests/headless/
owed.sh show` read (no `add`, no `clear`): no entry about the Results boxes, the state boxes
or where Campaign Results comes up. Nothing of this item was built under a delegation: the
four cards are the user's own answers of 9 December.

## About my own runs

- One background chain at a time, each suite behind the guard, niced; no `kill`.
- Time and memory (COMMON point 72): nothing of this item grows with the design: the Delete
  sentence reads three names; the look at a new Campaign Results reads one window per session,
  at the window's own events, for a second and a half.
- **A rehearsal stood until its timeout** (`KB_1366`, 300 s, exit 124): my probe typed
  Return's release into a box that the press had already taken away and raised, and its
  ending proc was not in the helper library I had sourced. I waited for the timeout (nothing
  signalled), repaired the probe, and ran it again twice (`KB2_1366` ended at a helper that
  was missing too; `KB3_1366` is the whole run).
- **One chain was cut short with TaskStop on purpose** (task `bzlqc1ewc`): the `--logdir`
  arm of the wider grep list, left out for time; `ps` showed nothing left of it.
- **One run stood and was stopped with TaskStop**: the first red run on the Tcl of before
  stood at xschem's start because the share folder I had made lacked `systemlib/`
  (`load_schematic(): unable to open file: .../systemlib/font.sch`). I stopped that chain with
  the harness's TaskStop (task `brjcmjjv0`), checked with `ps` that nothing of it was left,
  added the folder and ran the chain again.
- The guard made me wait once, 60 seconds (`logs/guard.txt`), in the first pass; in repair
  pass 1 it never waited; no HOLD came in my time.
- Repair pass 1: three chains, each started after the one before had ended or was stopped
  (`chainR1.sh`: the two changed suites, repaired and on the first cut; `chainR2.sh`: the
  asked-for suites, the reader's probes, the user's form, the family; `chainR4.sh`: all of
  that again after the last change, then the fences). **`chainR2.sh` was cut with TaskStop
  on purpose** (task `btocu02lu`, at 12:08) once its family part had shown the red of row
  HY2: what was left of it would have run on code I was about to change; `ps` showed no
  process of my copy left before the next start. No `kill`; no run stood until its timeout.
  I wrote nothing into the reader's folder `/home/analog/gbs15/R11/Kv/` (its three probes
  are copied into `K/rep/`).
- Row K2132-C4 was first written to expect a delete (I took a line left by the row before for
  the row's own): corrected before any hand-back; the row now runs before the delete.

## Look (cards for the user's own screen; the steps as rehearsed off screen at 1366x768)

Start line for all three, from the root of the tree, in a terminal:
`./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
then close the Tip of the day with its `Close`, Tools > `Launch ASE-L`, and in the ASE-L window
Session > `Load State`, click `ngspice_state1`, `OK`.

- **K-L1 (issues 2130, 2132: the boxes of a state).** In the ASE-L window: Setup > `Run
  Directory…`, type a folder of your own, `OK` (the session now has an unsaved change).
  Session > `Load State`, click `ngspice_state1`, `OK`: the box `Discard unsaved edits of
  this session and load …?` stands on the middle of the ASE-L window. Click `Cancel`. Drag
  the ASE-L window most of the way off the lower right corner of the screen and do the same:
  the box is whole on the screen. Click `Cancel`. Session > `Save State`, `OK`: the box `State
  … exists. Overwrite?` stands on the Save State dialog; click `Cancel`, then `Cancel` in the
  dialog. And the box in front (repair pass 1): drag the ASE-L window back, Session > `Load
  State` (the browser comes up); click in the schematic window; then click the browser again
  (move the schematic window by its title bar if it covers the browser), `ngspice_state1`,
  `OK`: the box `Discard unsaved edits …?` is in view, in front of the schematic window, not
  under it. Click `Cancel`.
- **K-L2 (issues 2131, 2132: the boxes of the saved results).** Simulation > `Netlist and
  Run`, wait for `Ready`. Results > `Save…`, type `r10a` in `Save As`, click `OK`. Results >
  `Save…` again, type `r10a`, press Return in that field: the box `r10a exists. Overwrite?`
  comes up on the dialog; press Return once more: the box goes and nothing is written (the
  dialog is still up); click `Cancel` in the dialog. Results > `Delete…`, click the row
  `r10a`, click `Delete`: the box reads `Delete r10a?`; press Return: the box goes, the row
  is still listed. Click `Delete` again and click `OK` in the box: the row is gone and the
  dialog says `Deleted 1 saved result.`
- **K-L3 (issue 2133: two Campaign Results).** In the ASE-L window: Setup > `Run Directory…`,
  a folder of your own, `OK`; Simulation > `Campaign…`, `Add…`, Kind `Temperature`, values
  `27 85`, `OK`; `Run Campaign`, wait for its end; `Results…`: Campaign Results comes up. In
  the Command window's line type `ase::open_state sky130_tests_ase tb_bandgap ngspice_state1`
  and press Return: a second ASE-L window. In it: Setup > `Run Directory…`, the same folder,
  `OK`; Simulation > `Campaign…`, `Results…`: the second Campaign Results comes up beside the
  first (or a step off it), not on it. Wait two seconds, then drag it onto the first: after
  its first second and a half a place you give it by hand stays. (On a screen of 1920x1080
  the window manager's own placing already puts the second a step off the first: 274 pixels
  lower, lying over most of it, with this change and without it; the rule does not act
  there. The card's case is a screen where the window is as tall as the room, as 1366x768.)

The step of K-L1 added in repair pass 1 was rehearsed by the reader's road U3, copied
(`/home/analog/gbs15/R11/K/reh/logs/U3rep_1366.txt`): there the click in the schematic window
and the click back on the browser are each a raise with the keyboard given (a generated
click does not pass the window manager); the browser's row and `OK` are clicked.

The menu words are the product's (`Setup` holds `ase::ui::lbl_run_dir_menu`, `Simulation`
holds `ase::ui::lbl_camp_menu` and `ase::ui::lbl_netlist_and_run`; `Session` holds `Load State`
and `Save State`; `Results` holds `Save…` and `Delete…`), and the rehearsal pressed each by
its label. In the axis form the values go in the list field beside the kind.

## The runs

Every run: `sh /home/analog/gbs15/R11/ok_to_run.sh && nice -n 15 ionice -c 3 env -u DISPLAY
AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui|--logdir] <suite>` (the display
arm: a private Xvfb, 1920x1080, openbox), one at a time; the logs are
`/home/analog/gbs15/R11/K/logs/<tag>_<arm>_<suite>.log`, one verdict line each in
`logs/verdicts.txt`. A figure is the suite's check count; `1 skip` on the arm without a
display is the suite's one line for its rows that need windows (read: each names only that
arm). No `skip:` line on the display arm or with the session log on, in any of the six suites
this item added or changed.

**The last code** (after the last change to `src/ase_window.tcl`, the look that holds for a
second and a half), tag `fin`:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_campres_above_form_after_point_2087` | PASS 2, 1 skip | PASS 12 | PASS 12 |
| `test_ase_campres_other_window_after_campaign_2088` | PASS 2, 1 skip | PASS 14 | PASS 14 |
| `test_ase_campres_second_beside_first_2133` | PASS 4, 1 skip | PASS 10 | PASS 10 |
| `test_ase_delete_box_names_result_2131` | PASS 2, 1 skip | PASS 6 | PASS 6 |
| `test_ase_delete_overwrite_boxes_start_on_cancel_2132` (tag `fin2`, with row K2132-C6) | PASS 1, 1 skip | PASS 7 | PASS 7 |
| `test_ase_results_box_over_dialog_2069` | PASS 1, 1 skip | PASS 14 | PASS 14 |
| `test_ase_state_boxes_over_window_2130` | PASS 1, 1 skip | PASS 9 | PASS 9 |
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 |
| `test_startup_quiz` | PASS 616 | PASS 701 | PASS 701 |

**The fences, last** (tag `last`, 10:40 to 10:43, after the last edit of every file of this
item): on `--nogui` the six suites this item added or changed and `test_issue_stamp`,
`test_home_isolation`, `test_startup_quiz`, `test_registered_banner_1626`,
`test_ase_simchoice_1395`; on the display arm the six again: 17 runs, all green (2130: 1 and
9 checks; 2131: 2 and 6; 2132: 1 and 7; 2133: 4 and 10; 2069: 1 and 14; 1705: 79 and 92).

The four new suites also ran whole at `AUDIT_SCREEN=1366x768x24` on the display arm (through
`tests/headless/gated_xschem.sh`, the whole output kept in `logs/full_after3_1366_*` for 2130
and 2133, `logs/full_after_1366_*` for 2131, `logs/full_after4_1366_*` for 2132): 9, 6, 7
and 10 checks, all green.

**The family and the fences**, tag `fam` (run between 10:05 and 10:22; the code then differed
from the last code only in `ase::ui::campres_aside` and `ase::ui::campres_aside_later`, which
were changed at 10:15: the suites that open a Campaign Results and ran before that are run
again in the table above; the third arm of the wider grep list was left out for time: it is
asked only of the suites an item adds or changes):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_campaign_axis_any_name_2055` | PASS 10, 1 skip | PASS 12 | not run |
| `test_ase_campaign_gui_1464` | PASS 78 | PASS 164 | not run |
| `test_ase_campaign_meas_meaning_2056` | PASS 28, 2 skip | PASS 32 | not run |
| `test_ase_campaign_point_folder_sentence_2057` | PASS 8, 1 skip | PASS 10 | not run |
| `test_ase_campaign_relative_include_1929` | PASS 34, 1 skip | PASS 38 | not run |
| `test_ase_campaign_rerun_running_dash_1985` | PASS 13, 1 skip | PASS 31 | not run |
| `test_ase_campaign_says_why_1947` | PASS 7, 1 skip | PASS 17 | not run |
| `test_ase_campaign_stop_and_front_1946` | PASS 18, 1 skip | PASS 38 | not run |
| `test_ase_campaign_stop_entries_1965` | PASS 9, 1 skip | PASS 30 | not run |
| `test_ase_campres_above_form_after_point_2087` | PASS 2, 1 skip | PASS 12 | PASS 12 |
| `test_ase_campres_other_window_after_campaign_2088` | PASS 2, 1 skip | PASS 14 | PASS 14 |
| `test_ase_campres_second_beside_first_2133` | PASS 4, 1 skip | PASS 10 | PASS 10 |
| `test_ase_cosim_sentence_and_tran_wrap_1949` | PASS 8, 1 skip | PASS 28 | not run |
| `test_ase_delete_box_names_result_2131` | PASS 2, 1 skip | PASS 6 | PASS 6 |
| `test_ase_delete_gone_result_2015` | PASS 11, 1 skip | PASS 14 | PASS 14 |
| `test_ase_delete_overwrite_boxes_start_on_cancel_2132` | PASS 1, 1 skip | PASS 6 | PASS 6 |
| `test_ase_dialogs` | PASS 38, 1 skip | PASS 408 | PASS 408 |
| `test_ase_dirty` | SKIP SKIP (ASE dirty-prompt GUI l | PASS 41 | not run |
| `test_ase_form_buttons_in_view_1925` | PASS 0, 1 skip | PASS 28 | PASS 28 |
| `test_ase_log_last_line_names_the_door_2014` | PASS 4, 1 skip | PASS 13 | not run |
| `test_ase_recreate_own_window_1933` | PASS 2, 1 skip | PASS 10, 1 skip | not run |
| `test_ase_rerun_point_bench_words_2018` | PASS 2, 1 skip | PASS 15 | not run |
| `test_ase_rerun_point_empty_folder_2016` | PASS 8, 1 skip | PASS 12 | not run |
| `test_ase_rerun_point_keeps_rows_2017` | PASS 7, 1 skip | PASS 9 | not run |
| `test_ase_results_box_over_dialog_2069` | PASS 1, 1 skip | PASS 14 | PASS 14 |
| `test_ase_run_campaign_checks_1932` | PASS 5, 1 skip | PASS 25 | not run |
| `test_ase_run_key_refused_keyboard_2068` | PASS 2, 1 skip | PASS 21 | PASS 21 |
| `test_ase_run_says_no_netlist_1984` | PASS 2, 1 skip | PASS 18 | not run |
| `test_ase_run_writes_and_deletes_1968` | PASS 15, 1 skip | PASS 30 | not run |
| `test_ase_save_browse_1763` | PASS 2, 11 skip | PASS 12, 1 skip | PASS 12, 1 skip |
| `test_ase_saved_folder_unreadable_2070` | PASS 5, 1 skip | PASS 9 | PASS 9 |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 | PASS 92 |
| `test_ase_savestate_adopt` | PASS 13 | PASS 27 | PASS 27 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 | PASS 31 |
| `test_ase_state_boxes_over_window_2130` | PASS 1, 1 skip | PASS 8 | PASS 9 |
| `test_ase_way_home_three_doors_1983` | PASS 2, 1 skip | PASS 20 | not run |
| `test_home_isolation` | PASS 123 | PASS 123 | PASS 123 |
| `test_issue_stamp` | PASS 102 | PASS 102 | PASS 102 |
| `test_netlist_unworked_line_said_1989` | PASS 19, 2 skip | PASS 26 | not run |
| `test_no_untitled_litter` | PASS 21, 1 skip | PASS 21, 1 skip | not run |
| `test_quit_asks_again_1998` | PASS 11, 1 skip | PASS 34 | not run |
| `test_quit_asks_first_1978` | PASS 23, 1 skip | PASS 38 |   |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | PASS 10 |
| `test_run_from_session_keeps_windows_2122` | PASS 1, 1 skip | PASS 10 | not run |
| `test_run_key_answers_busy_2124` | PASS 4, 2 skip | PASS 9 | not run |
| `test_startup_quiz` | PASS 616 | FAIL 1 FAILED (700 passed) | PASS 701 |
| `test_tab_close_under_quit_form_2105` | PASS 0, 1 skip | PASS 13, 1 skip | not run |
| `test_window_opens_inside_screen_1955` | PASS 18, 1 skip | PASS 36 | PASS 36 |

- `test_startup_quiz` on the display arm of that table was red ONCE, by this item: row A15,
  the proof of `results-boxes-start-on-cancel` (a regular expression over a line continuation
  that a proc's body does not hold). The proof was replaced by plain `P_body` tests of this
  item's own lines; the suite is green on the three arms in the first table.
- `test_ase_dirty` prints its own `SKIP` without a display (it is a display suite).
- The suites come from a grep of `tests/` for every proc this item changed and the sentences
  it reworded (`lbl_rdel_confirm`, `rdel_delete`, `rsave_ok`, `load_state_ok`,
  `save_state_ok`, `campaign_results`, `confirm_safe_default`, `.confirm`, `saved result?`,
  `exists. Overwrite`), plus the brief's family and the fences of COMMON points 15, 47 and 55
  (`test_issue_stamp`, `test_home_isolation`, `test_startup_quiz`,
  `test_ase_saved_results_1705`, `test_registered_banner_1626`, `test_ase_simchoice_1395`,
  `test_no_untitled_litter`). `test_fluid_capture_1817`, `test_wave_grid` and
  `test_vhdl_component_index_1611` were not run: no C code, no variable the C code reads, no
  line of `src/wave_viewer.tcl` and no netlister line was touched.
- NOT run: the full regression (the driver's); `test_no_untitled_litter` with the session log
  on; the wider list's `--logdir` arm.

**Repair pass 1, after its last change** (12:09:00; chain `chainR4.sh`, 12:09 to 12:23; 108
runs of suites: 107 PASS and the one self-skip below). The asked-for suites, tags
`rq` and `rq1366`: the table in "Repair pass 1". The family, tag `rfam2`, on the arm without
a display and on the display arm (the `--logdir` arm was run before the last change only,
tag `rfam`, for thirteen suites of the family: green):

| suite | `--nogui` | display |
|---|---|---|
| `test_ase_campaign_axis_any_name_2055` | PASS 10, 1 skip | PASS 12 |
| `test_ase_campaign_gui_1464` | PASS 78 | PASS 164 |
| `test_ase_campaign_meas_meaning_2056` | PASS 28, 2 skip | PASS 32 |
| `test_ase_campaign_point_folder_sentence_2057` | PASS 8, 1 skip | PASS 10 |
| `test_ase_campaign_relative_include_1929` | PASS 34, 1 skip | PASS 38 |
| `test_ase_campaign_rerun_running_dash_1985` | PASS 13, 1 skip | PASS 31 |
| `test_ase_campaign_says_why_1947` | PASS 7, 1 skip | PASS 17 |
| `test_ase_campaign_stop_and_front_1946` | PASS 18, 1 skip | PASS 38 |
| `test_ase_campaign_stop_entries_1965` | PASS 9, 1 skip | PASS 30 |
| `test_ase_campres_above_form_after_point_2087` | PASS 2, 1 skip | PASS 12 |
| `test_ase_campres_other_window_after_campaign_2088` | PASS 2, 1 skip | PASS 14 |
| `test_ase_cosim_sentence_and_tran_wrap_1949` | PASS 8, 1 skip | PASS 28 |
| `test_ase_delete_gone_result_2015` | PASS 11, 1 skip | PASS 14 |
| `test_ase_dirty` | SKIP SKIP (ASE dirty-prompt GUI l | PASS 41 |
| `test_ase_form_buttons_in_view_1925` | PASS 0, 1 skip | PASS 28 |
| `test_ase_log_last_line_names_the_door_2014` | PASS 4, 1 skip | PASS 13 |
| `test_ase_recreate_own_window_1933` | PASS 2, 1 skip | PASS 10, 1 skip |
| `test_ase_rerun_point_bench_words_2018` | PASS 2, 1 skip | PASS 15 |
| `test_ase_rerun_point_empty_folder_2016` | PASS 8, 1 skip | PASS 12 |
| `test_ase_rerun_point_keeps_rows_2017` | PASS 7, 1 skip | PASS 9 |
| `test_ase_run_campaign_checks_1932` | PASS 5, 1 skip | PASS 25 |
| `test_ase_run_key_refused_keyboard_2068` | PASS 2, 1 skip | PASS 21 |
| `test_ase_run_says_no_netlist_1984` | PASS 2, 1 skip | PASS 18 |
| `test_ase_run_writes_and_deletes_1968` | PASS 15, 1 skip | PASS 30 |
| `test_ase_save_browse_1763` | PASS 2, 11 skip | PASS 12, 1 skip |
| `test_ase_saved_folder_unreadable_2070` | PASS 5, 1 skip | PASS 9 |
| `test_ase_savestate_adopt` | PASS 13 | PASS 27 |
| `test_ase_simchoice_1395` | PASS 31 | PASS 31 |
| `test_ase_way_home_three_doors_1983` | PASS 2, 1 skip | PASS 20 |
| `test_netlist_unworked_line_said_1989` | PASS 19, 2 skip | PASS 26 |
| `test_no_untitled_litter` | PASS 21, 1 skip | PASS 21, 1 skip |
| `test_quit_asks_again_1998` | PASS 11, 1 skip | PASS 34 |
| `test_quit_asks_first_1978` | PASS 23, 1 skip | PASS 38 |
| `test_run_from_session_keeps_windows_2122` | PASS 1, 1 skip | PASS 10 |
| `test_run_key_answers_busy_2124` | PASS 4, 2 skip | PASS 9 |
| `test_tab_close_under_quit_form_2105` | PASS 0, 1 skip | PASS 13, 1 skip |
| `test_window_opens_inside_screen_1955` | PASS 18, 1 skip | PASS 36 |

`test_ase_dirty` skips itself without a display (as in the first pass). The fences, last, tag
`rlast`: `test_issue_stamp` PASS 102 on the display arm and with the session log on (and on
the arm without a display, tag `rq`), `test_registered_banner_1626` PASS 10,
`test_home_isolation` PASS 123, `tclsh tests/headless/issue_stamp.tcl` `ok (0 problems)`;
`test_startup_quiz` PASS 616 and 701 (tag `rq`, after the last change of the bank).

Before that last change (chain `chainR2.sh`, cut at 12:08): the same asked-for table green
(tags `rp`, `rp1366`), thirteen suites of the family green on three arms (tag `rfam`),
and ONE red: `test_ase_campaign_gui_1464` on the display arm, row HY2 (the timer my first
form of R3 left behind; "Repair pass 1", R3). It is green in the table above.

## Files changed (`git status --short`)

```
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_results_box_over_dialog_2069.tcl
 M tests/headless/test_ase_saved_results_1705.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2130-ase-l-the-boxes-of-load-state-and-save-state-come-up-over-their-window.md
?? doc/claude/issues/2131-ase-l-the-delete-box-of-saved-results-names-what-it-deletes.md
?? doc/claude/issues/2132-ase-l-the-boxes-delete-and-overwrite-of-the-results-dialogs-start-on-cancel.md
?? doc/claude/issues/2133-a-second-campaign-results-comes-up-beside-the-first-or-a-step-off-it.md
?? doc/claude/left_1915_batch/receipts/R11-K-fix.md
?? tests/headless/session_boxes_fixture_2130.tcl
?? tests/headless/test_ase_campres_second_beside_first_2133.tcl
?? tests/headless/test_ase_delete_box_names_result_2131.tcl
?? tests/headless/test_ase_delete_overwrite_boxes_start_on_cancel_2132.tcl
?? tests/headless/test_ase_state_boxes_over_window_2130.tcl
```

Also in `/home/analog/gbs15/R11/K/`: `before_o/` and `before_k/` (the Tcl of before, for the reds), `logs/`, `probe/`, `reh/` (the rehearsal). Nothing committed.
