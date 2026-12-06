# S1 — fix receipt: the last rows of an ASE-L form stay in view (issue 1925)

Third round of the batch, item S1. Agent S, copy `/home/analog/g3s` (base `cd35ea035`), 6 December
2026, 10:12 to 11:30 MST for both items of this agent. Probes, their logs and pictures:
`/home/analog/gbs15/R3/S/` (`p1.tcl` to `p9.tcl`, `logs/`). Nothing committed.

## What the user saw, and why

Analyses > `Choose…`, `tran`, the triangle `▸ Noise sources (0)`: the section opened and
`Options…`, `OK`, `Cancel` were no longer in the dialog; no scrollbar; the dialog had to be
resized by hand.

**Reproduced in the user's form** (`start.sh`: `./sky130A/run.sh …/tb_bandgap.sch` from the
copy, a copy of `~/.xschem` and `~/.spiceinit` in a throwaway HOME, private Xvfb, Tools >
Launch ASE-L, Session > Load State `ngspice_state1`, Analyses > `Choose…`; clicks as Enter,
press, release). Probe `p1.tcl`, logs `logs/b1920.txt`, `b1366.txt`, `bnowm.txt`. The form asks
(`winfo reqheight`) 393 as opened, 520 with `tran`, 793 with the noise section open, 984 with
one source added, 1068 with Advanced open too.

| condition | shown? | numbers (before the change) |
|---|---|---|
| (a) the dialog holds a height | **yes**, every arm | held at 520 (`wm geometry 789x520`, what a drag leaves): section opened, `winfo height` 520, `reqheight` 793, dialog top 20, lower edge 540, OK row ends at 807: 267 under the edge. Add: 998. Advanced: 1082. The window found at OK's place was the session window behind it |
| (b) less screen room than the form asks | **yes** | 1920x1080, dialog at the very top (+1129+0): Advanced opened, height 1068, lower edge 1088 of 1080, OK row ends 1082. 1366x768: the section alone, height 793, lower edge 813 of 768, OK row ends 807 |
| (c) the window manager does not grant what Tk asks | **not shown** | with no window manager (`start.sh … none`) Tk got every size it asked for; openbox granted them too and moves a growing dialog back onto the screen by itself (the rehearsal on the build before, S1 `003.out`: 393 to 476 moved the frame from +662 to +579). No arm here refuses a size. The user's Windows X server was not tried (never start a window there) |

Does ASE-L store and restore this dialog's geometry? **No.** `~/.xschem/geometry` holds main
windows per schematic; the only `wm geometry` calls in `src/ase_window.tcl` before this change
were in `ase::ui::chana_fit_height`.

**The cause, by proc.** The dialog is a grid in a toplevel, and its size was left to Tk except
in `ase::ui::chana_mode_changed` (item K1), which called `ase::ui::chana_fit_height` after a pick
moved a row. `ase::ui::nz_toggle`, `ase::ui::nz_add`, `ase::ui::nz_del`, `ase::ui::nz_pick`, the
function switch in `ase::ui::nz_write`, `ase::ui::chana_adv_toggle` and every other rebuild
through `ase::ui::chana_show` did not; and nothing anywhere knew how much room the screen has.

## What changed

`src/ase_window.tcl`, one helper beside `ase::ui::dialog_buttons` (the head comment there is the
design):

- `ase::ui::fit_arm top ?pinrows?` arms a dialog; `ase::ui::fit_mark` / `ase::ui::fit_height`
  bracket an action that moves rows; `ase::ui::fit_room` is the ONE proc that says how much room
  the screen has (the screen less 48 pixels at the bottom); `ase::ui::fit_layout` (from the
  dialog's `<Configure>`, through `ase::ui::fit_later` and `ase::ui::fit_idle`) decides, from the
  height the dialog HAS, whether its rows scroll.
- Scrolling moves no widget path: `ase::ui::fit_enter` hands the rows to `fitsheet` and the
  pinned rows to `fitpin` with `grid -in` (`ase::ui::fit_adopt`), `fitstrut` keeps the toplevel
  asking for the form's height, `ase::ui::fit_place` places them and the scrollbar `fitsb`.
  Probe `p9.tcl`: Tk 8.6.17 keeps a row's options across `grid configure -in` and remembers its
  frame across `grid remove`.
- Wheel (`ase::ui::fit_wheel_in`, `ase::ui::fit_wheel`), wheel over a picker
  (`ase::ui::fit_wheelbind`, `ase::ui::fit_wheeltags`: the form scrolls, the pick stays), focus
  (`ase::ui::fit_see`), a table in a row of weight gives way first (`ase::ui::fit_elastic`).
- `ase::ui::chana_fit_height` is now a door to `ase::ui::fit_height` (kept: rows of K1 count
  its calls). `ase::ui::choose_analyses` arms rows 8 and 9; `ase::ui::chana_show`,
  `ase::ui::nz_toggle`, `nz_add`, `nz_del`, `nz_pick`, `nz_write` (function switch) mark and fit.
- The family: `ase::ui::camp_axis_editor` (armed; `camp_axis_kind_changed`,
  `camp_axis_dist_changed` fit), `ase::ui::conv_dialog` (rows 6 and 7; `conv_sync` fits),
  `ase::ui::measurements_dialog` (armed; `ase::ui::meas_show` is now a wrapper that fits around
  `ase::ui::meas_show_rows`, the old body).

**Decisions built in** (they are in the issue's Open list): the dialog moves up by exactly what
is missing and is NOT moved back when the rows leave; a dialog is not moved for having been
opened low, only for growing (or for opening taller than the room); 48 pixels left for a task
bar.

## After the change, in the user's form

Probe `p2.tcl`, logs `logs/a1920.txt`, `a1366.txt`, `anowm.txt`; picture
`logs/a1366_step5_crop.png` (the form scrolled to its end on 1366x768).

- 1920x1080, openbox, dialog opened by the window manager at +0+662: `tran` 520 high, lower
  edge 1031; section opened 793, edge 1031; Add 984, edge 1031 (top moved up each time by what
  was missing, room ends at 1032); Advanced: form asks 1068, dialog 1011 high (room), scrolls,
  OK row ends 1025, OK is the window at its own place; scrolled to the end the last line of the
  section ends at 873, above `Options…` at 953; one wheel notch moves the offset 57 to 17. All
  closed: 520 again, top stays where it went.
- Held at 520: section 793, Add 984, Advanced 1011 with scrollbar, `sens` 476, `tran` 1011.
- Dragged to 400: scrollbar at once, OK row ends 414 in a dialog ending 420; the next click
  that moves rows gives it the form's height (604).
- 1366x768: the section opens into a dialog 699 high (the room), scrolling, OK row ends 713.
- No window manager: the same, the room 1032.

## Rows

`tests/headless/test_ase_form_buttons_in_view_1925.tcl`, new, 16 checks, display arm, in
`dcases` of `tests/run_regression.tcl`. Without a display it prints one `skip:` and checks
nothing. It replaces the answer of `ase::ui::fit_room`.

**Red first.** There is no base build any more, so the unrepaired code was a share directory:
`/home/analog/gbs15/R3/S/base_src` = symlinks to the copy's `src/` with `ase_window.tcl` taken
from `git show HEAD:`, run as `XSCHEM_SHAREDIR=…/base_src tests/headless/gated_xschem.sh --pipe -q
--nolog --script tests/headless/test_ase_form_buttons_in_view_1925.tcl` (the binary is the same).
Log `logs/red_1925_base.log`: `RESULT: 15 FAILED (1 passed)`.

| row | what it reads | red on the unrepaired code |
|---|---|---|
| A1 | nobody sized it, moved to stand 30 px above the end of the room; every control pressed | `{tran 1 0 1 1} {open 1 0 1 1} …`: past the room |
| B1 | dragged 70 px short; every control | `{0 1 0 0}` at once and after each click |
| C1 | a room 430 high; every control | past the room at each step |
| C2 | scrollbar shown, last field under the fold, reached by scrolling, above `Options…` | `{0 0 1 1 1 {1 0 1 1}}` |
| C3 | the wheel over a field | `{0 0}` |
| C4 | the wheel over a picker: form scrolls, pick stays | `{0 0}` (the pick changed) |
| C5 | a field under the fold takes the keyboard | `{1 1}` (it was never under a fold) |
| C6 | opens on a form taller than the room | `{{1 0 1 1} NOPROC}` |
| D1 | dragged 150 px short with no click after; then taller | `{0 1 0 0}` |
| E1 | made 50 px taller, top of the screen: grows, goes back, width and place the same | `{1 0 {0 1 0 0}}` |
| E2 | the sentence under the form grows with no click | `{{0 1 0 0} 0 0 1}` |
| F1 | 30 px above the end of the room: lower edge exactly at the end, top went up, not back | `{1 0 0 1 1}` |
| G1 | Campaign Axis held at its shortest kind, tallest picked | `{0 1 0 1}` |
| G2 | Convergence held, every tick box pressed | `{restore 0 0 0 1} {health 0 0 0 1}` |
| G3 | Measurements held at its shortest kind, tallest picked | `{0 1 0 1}` |
| H1 | Measurements 20 px short: the list gives way, nothing scrolls | green there by design (what must not change) |

Rows shown red with one piece taken out of the repaired code: H1 with `ase::ui::fit_elastic`
answering 0 (`red_h1.tcl`, `logs/red_1925_h1.log`: `H1 -> {0 0 {1 1 1 1}}`); E2 with its clause
taken out of `ase::ui::fit_idle` (`red_e2.tcl`, `logs/red_1925_e2.log`: `E2 -> {{1 1 1 1} 0 0 0}`).
Two rows were green for the wrong reason on the way and were rebuilt: A1 (openbox kept the
dialog on the screen by itself until the row moved it first) and E2 (Tk followed a dialog the
rule had handed back, until the row stood on a height the user holds); both are in
`doc/claude/TEST_LESSONS.md` §3 or the row's own comment.

## What was run (one suite at a time, `nice -n 15 ionice -c 3`, `AUDIT_DISPLAY=private`)

Logs `logs/fin_*`, `logs/end_*`, `logs/end2_*`. Display arm, then `--nogui`; all `PASS`:

| suite | display | no display |
|---|---|---|
| test_ase_form_buttons_in_view_1925 | 16 checks | 0 checks, 1 `skip:` |
| test_ase_dialogs (rows of K1 among them) | 408 | 38 |
| test_ase_trnoise_gui_1467 | 65 | 19 |
| test_ase_campaign_gui_1464 | 164 | 78 |
| test_ase_conv_gui_1460 | 105 | 45 |
| test_ase_meas_in_measures_1768 | 189 | 122 |
| test_ase_persist | 172 | 64 |
| test_ase_real_sim_1920 | 93 | 89 |
| test_ase_interact | 83 | 10 |
| test_ase_dc_param_sweep | 73 | 59 (1 skipped) |
| test_ase_optsheet_1441 | 105 | 72 |
| test_ase_saved_results_1705 | 92 | 79 |
| test_ase_simcaps_0948 | 211 | 211 |
| test_ase_trnoise_1466 | 91 | 91 |
| test_ase_core | 695 | 695 |
| test_ase_window | 392 | 72 |
| test_startup_quiz | 415 | 330 |
| test_issue_stamp | 102 | 102 |
| test_registered_banner_1626, test_suite_watchdog_1403, test_home_isolation | 10, 40, 123 | 10, 40, 123 |
| test_wave_sigsearch, test_wave_sigbrowser_digital (they name `dialog_frame`) | 250, 82 | not run |

Also: the two new suites four times each on the display arm (`logs/soak_new_disp.log`, 8/8);
once with `AUDIT_WM=none` (pass) and once with `AUDIT_SCREEN=1366x768x24` (pass, after row F1
was moved 40 lines up so that its room ends inside that screen). The suites after the last
change to the helper (the clause of `ase::ui::fit_idle`): the `end_*` and `end2_*` logs; the
`fin_*` runs of the rest are from before that clause. The full regression was not run.

One thing met on the way: the first cut bound the wheel tag at file level, and xschem with
`--nogui` aborted at startup (`invalid command name "bind"`), every `--nogui` suite `NORESULT`;
cured before anything else was run (`ase::ui::fit_wheelbind`), and written into TEST_LESSONS.

## The other dialogs, each checked

Probe `p4.tcl` (`logs/fam_before.txt`, `fam_after.txt`), `p5.tcl` (`logs/others.txt`).

| dialog | what moves its rows | measured | done |
|---|---|---|---|
| Campaign Axis | Kind; distribution | 313 to 336 over its kinds; held at the shortest, the tallest: OK row out before. Distribution: no change of height | armed |
| Convergence | a tick brings a sentence | 567 to 627 | armed |
| Measurements | Kind of a measurement | 406 to 658 over its kinds; held at the shortest: OK row out before; its list is a row of weight | armed, with `ase::ui::fit_elastic` |
| Campaign | the note's sentences | asks 424 with no axis; dragged 80 short the table gives way, buttons in view | not armed: needs nothing for a held height; it does not know the room of the screen |
| Analysis Options (`Options…` in Choose Analyses) | Add puts a line in a table | asks 234; dragged 80 short: buttons in view (the button row is packed first) | not armed |
| Setup (`ase::ui::setup_dialog`), Matrix (`ase::ui::matrix_dialog`) | Add puts a line in a table | not measured (they need an analysis type that has them). Setup is packed like Analysis Options, by reading; Matrix is on the scaffold | not armed, **not checked on screen** |
| Simulation Options | the list is a table with its own scrollbar | dragged 80 short: `Close` in view | not armed |
| Campaign Results (`ase::ui::campaign_results`) | histogram and scatter panes | not measured: it has no `btns` row and a layout of its own | **left**: needs more than the shared helper |

## Files (`git status --short`, both items of this agent)

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/specs/ase_l.md
 M src/ase_window.tcl
 M src/startup_quiz_bank.tcl
 M tests/headless/test_ase_campaign_gui_1464.tcl      (item S2)
 M tests/headless/test_ase_dialogs.tcl                (a comment and a row's title: the K1 door)
 M tests/run_regression.tcl
?? doc/claude/issues/1925-a-section-that-opens-in-choose-analyses-pushes-the-buttons-out-of-view.md
?? doc/claude/issues/1928-a-campaign-ticked-on-with-no-axis-is-stored-on-and-shown-off.md   (item S2)
?? doc/claude/left_1915_batch/receipts/S1-fix.md
?? doc/claude/left_1915_batch/receipts/S2-fix.md      (item S2)
?? tests/headless/test_ase_campaign_tick_needs_axis_1928.tcl   (item S2)
?? tests/headless/test_ase_form_buttons_in_view_1925.tcl
```

Tip question: `form-buttons-stay-in-view` (topic `ASE-L analyses`, true). Spec:
`doc/claude/specs/ase_l.md`, "The last rows of a form stay in view (issue 1925)", and the K1
paragraph above it.

## Decisions that are the user's

1. 48 pixels left free at the bottom of the screen (`ase::ui::fit_room`). Other: none, or
   another figure.
2. The dialog is not moved back down when the rows leave. Other: back to where it was.
3. A dialog dragged shorter than its form grows again at the next click that moves rows
   (K1's rule, kept as the brief says). Other, now possible: keep the user's height and scroll.
4. `Options…`/`Detect` and `OK`/`Cancel` stay at the bottom of Choose Analyses; the two
   sentences above them scroll with the form. Other: keep them too.
5. A look on the user's own screen (a `look` debt for the driver to file): the steps of the
   card `look-seed-line`, then the dialog dragged short to see the scrollbar.

## New defects met beside the item (not cured)

- **The wheel over a picker of a form that does NOT scroll steps the pick** (ttk's own
  behaviour; row C4 on the unrepaired code shows it: the pick changed). In a dialog that scrolls
  it no longer does; in every other ASE-L form a turn of the wheel with the pointer over
  `Mode` or `Kind` still changes the value. To see it: Choose Analyses, `sens`, pointer over
  the Mode picker, one wheel notch.
- **The wheel over the noise table (or another list) of a form that scrolls moves the list and
  the form together.** Mine, left: it needs a rule for which of the two the wheel belongs to.

## What is left

- Campaign Results, and Setup and Matrix on screen (above). Campaign, Analysis Options and
  Simulation Options do not know the room of the screen (they do not grow by rows).
- Not tried on the user's Windows X server, nor under a window manager that refuses a size:
  the layout follows the height the dialog really has, so a refused size ends in the scrolling
  form, but no arm here shows it.
- Two monitors of different heights: the room is the taller one's.
- The probe folder: the throwaway HOME of the probes (a copy of the user's settings) was
  removed at the end; `start.sh` says in its head how to make it again. `base_src` (symlinks to
  the copy's `src/` and the `ase_window.tcl` of `HEAD`) is kept, so the reds can be seen again
  with the command above.

## Close pass (after the second reader, `/home/analog/gbs15/driver/verify_S.md`)

6 December 2026, 12:06 to 12:42 MST, on top of the checkpoint `af53cce37`, uncommitted. The
reader's findings were read in full and its two pictures looked at
(`/home/analog/gbs15/R3/Sv/logs/a_a1366_2open_crop.png` against `a_a1920_2open_crop.png`: the
`Enable` box gone under the status sentence where the form scrolls).

| | finding | cause, by proc | cure | row (red on the first cut) |
|---|---|---|---|---|
| R1 | `Enable` hidden under the status sentence whenever the form scrolls | the sheet's column 0 had no widget of its own once `Options…` was in `fitpin` (`ase::ui::fit_enter` copied the weights, not the widths) | `ase::ui::fit_columns`: each column of both frames gets, as its least width, the widest widget that stands in it alone in either | K1: every analysis type, plain and scrolling: `Enable`, status, `Options…`, `Detect`, `OK`, `Cancel` each the window at their own centre, no two boxes overlap. Red: `enable is not the window at its own centre`, `enable and status overlap`, … for every type |
| R2 | a refused `OK` in a form scrolled down: the reason above the dialog's top | the status line (row 2) scrolled with the form | **taken: the row is pinned.** `ase::ui::fit_arm $w {2 8 9}`: while the form scrolls, `Enable` and the status line stand above `Options…`; a dialog that shows all of its form is as before. And the field named is scrolled into view by `ase::ui::chana_ok` itself (`ase::ui::fit_see`), not by the focus alone | K2: scrolled to the end, `abc` in Stop time, `OK`: the sentence wholly inside dialog and room, at its own centre, Stop time in view. Red: `{1 0 1 0 0 1 …}` |
| R3 | after `Add` on a small screen the new fields under the fold | nothing scrolled for rows that came | `ase::ui::fit_reveal` (from `ase::ui::fit_height_do`): the widgets that were not there at `ase::ui::fit_mark` are scrolled into view, never past the first of them, not past the pressed control (`ase::ui::fit_clicked`) when both have room | K3 (the room ends 100 above the dialog's lower edge; red: first and last field not in view), K4 (rooms of 720 and 672, the two small screens less 48: green on the first cut too, this bench's form is shorter than the user's) |
| R5 | 13 px narrower at the next click after the window manager made the dialog shorter | the two frames asked for less width than the one grid (776 for 789), and Tk follows the asked width of a dialog the window manager sized | the same `ase::ui::fit_columns`; `ase::ui::fit_strut` now asks the one grid's width | K5: what the dialog asks for, plain and scrolling (red: `{1 0 1}`). **From the window manager's side: no `xdotool`, no `wmctrl` here, so the reader's way** (`wmresize.py`, probe `p11.tcl`, the user's form, 1366x768): first cut `789x370` then the triangle `776x699`; now `789x699`, Add `789x699` (`logs/r5_new.txt`, `r5_cut1.txt`) |
| R6 | `OK`/`Cancel` 21 px off the screen after a script-set size that openbox answered with a move | `ase::ui::fit_pos` read the place from `wm geometry`, which was stale | `ase::ui::fit_pos` = the window's real place (`winfo rootx`, `winfo rooty`) less the frame; the frame's border and title bar measured once (`ase::ui::fit_ext`) | K6: 60 above the screen's edge, made 120 taller by a script, the triangle: lower edge inside the room. Red: `{0 {1 0 1 1}}`; the row prints how stale `wm geometry` was (65) |
| R7 | text | | issue 1925: Open 1 to 4 are the reader's finding 7 with its numbers; Limits name the Windows X server and where the helper depends on the window manager | |

**Why pinned, for R2.** The other way (scroll so that the sentence and the field are both seen)
cannot hold when the field is far below the sentence: on 1280x720 the view is about 570 high
and a field of a noise source is further than that from row 2. Pinned costs the tall screen
nothing: a dialog that shows all of its form keeps `Enable` and the status line above the
form. What a designer sees on a small screen: `Enable` and the sentence just above `Options…`
(where Cadence's form has `Enabled`). Picture: `logs/c1366_refused_crop.png`. The same choice
for the family: Measurements row 3 (`Enable`, status), Convergence row 5 (the note), Campaign
Axis row 5 (the note).

**In the user's form after the repairs** (probe `p12.tcl`, `logs/c1366.txt`, `c1280.txt`;
1366x768 and 1280x720): section open, scrolling: `Enable` at x 584 to 673 in view, the status
from x 711, both in view; Add: offset 83 (131 on 1280), Target picker, first and last field
and the Add button in view; `abc`, scrolled to the end, `OK`: the sentence `This tran analysis
cannot read 'abc' as a number for 'Stop time (s)'.` in view at 613 of a dialog from 20 to 719,
Stop time in view, the keyboard in it.

**Rows.** `test_ase_form_buttons_in_view_1925` now has 22 checks (K1 to K6 new; C2 puts the
form back at its top first, since `Add` now scrolls its fields into view). On the first cut
(`XSCHEM_SHAREDIR=/home/analog/gbs15/R3/S/cut1_src`, `ase_window.tcl` of `af53cce37`):
`5 FAILED (17 passed)`: K1, K2, K3, K5, K6 (`logs/red_cut1_test_ase_form_buttons_in_view_1925.log`).
K4 is green there, said above.

**Run again**, one at a time, `AUDIT_DISPLAY=private`, low priority (`logs/cp_*`), all `PASS`:

| suite | display | no display |
|---|---|---|
| test_ase_form_buttons_in_view_1925 | 22; three times in a row 3/3; `AUDIT_SCREEN=1366x768x24` 22; `AUDIT_WM=none` 22 | 0 checks, 1 `skip:` |
| test_ase_campaign_tick_needs_axis_1928 | 10; 1366x768 10; no window manager 10 | 3 (+1 `skip:`) |
| test_ase_dialogs | 408 | 38 |
| test_ase_campaign_gui_1464 | 164 | 78 |
| test_ase_real_sim_1920 | 93 | 89 |
| test_ase_trnoise_gui_1467 | 65 | 19 |
| test_ase_conv_gui_1460 | 105 | 45 |
| test_startup_quiz | 415 | 330 |
| test_issue_stamp | 102 | 102 |
| test_ase_meas_in_measures_1768, test_ase_persist, test_ase_window, test_ase_interact, test_ase_optsheet_1441 | 189, 172, 392, 83, 105 | not run again |

The last edit of the helper (one line of `ase::ui::fit_idle`: what `ase::ui::fit_mark` noted
is dropped before a look that is no action) came after the first of these runs; the suites
that open an armed dialog were run again after it (`logs/cpz_*`, the three-in-a-row run and
the two other arms included): the same verdicts. `test_ase_real_sim_1920` and
`test_startup_quiz` were not run again after that line.

`test_startup_quiz` went red once on the way (the proof of `form-buttons-stay-in-view` named
the pinned rows `{8 9}`, and its explanation then ran 20 characters over the budget); the
question now says that `Enable` and the status line stay too. The full regression was not run.

**Files changed in the close pass:** `src/ase_window.tcl`, `src/startup_quiz_bank.tcl`,
`tests/headless/test_ase_form_buttons_in_view_1925.tcl`,
`tests/headless/test_ase_campaign_tick_needs_axis_1928.tcl`,
`tests/headless/test_ase_campaign_gui_1464.tcl`, `doc/claude/specs/ase_l.md`,
`doc/claude/TEST_LESSONS.md`, both issue files, both receipts.

**Left, and decisions.** Issue 1925's Open list (seven items; 5 is new: where `Enable` and
the status line stand while the form scrolls). Not done: a row that resizes from the window
manager's side (no tool here; the cause has row K5 and the probe above); a tooltip while the
form scrolls; Setup and Matrix on screen; the user's Windows X server. The throwaway HOME made
again for the probes of this pass was removed at its end; `cut1_src` (the first cut as a
share directory) is kept beside `base_src`.

## Third pass (after the reader's second look, the top of `/home/analog/gbs15/driver/verify_S.md`)

6 December 2026, 13:02 to 13:28 MST, on top of the checkpoint `e358b757d`, uncommitted. Issue
1928 was not touched. The reader's picture `second/logs/s5_v1366_A_refused_crop.png` looked at.

| | finding | cause, by proc | cure | row (red on `e358b757d`) |
|---|---|---|---|---|
| T1 | a status sentence wider than the dialog pushed `Detect` and `Cancel` off the right edge while the form scrolls | as the reader read it: `ase::ui::fit_columns` gave the pinned frame a least column width from the unwrapped status label, in a dialog whose width is held | `ase::ui::fit_columns`: no column of either frame is wider than the room its frame has; a label of the pinned rows that the product does not wrap (`ase::ui::fit_sentence`: the status line) counts for no more than that room and gets a `-wraplength` to it, so the pinned part grows by lines and the form's part gives way (`ase::ui::fit_place`). `ase::ui::fit_leave` puts the label's own `-wraplength` back, so the plain layout is as before | L1, L2 (rooms 720 and 672): the long refusal from the form, 200 characters through `ase::ui::dialog_status`, and the fonts raised; red: `status is not wholly inside the dialog`, `detect …`, `cancel …`. `k_faults` (rows K1, K2) now also asks that each control is wholly inside the dialog |
| T2 | the suite red on 1280x720: C6, E1, F1 | **C6 was a real effect, not the row.** Measured (probe `p15.tcl`, the suite itself with the helper's calls printed, `logs/p15_1280.log`): no call of `ase::ui::fit_height_do` when the dialog opened. Rows C4 and C5 leave Advanced open, so the form C6 opens on is taller than a screen of 720; openbox cuts it to the screen (`663x695`), it scrolls at its first look, and `ase::ui::fit_idle` ended there before it asked for the room. In isolation (Advanced closed, probe `p14.tcl`) the same row was right, with the frame read as `1 20`: the reader's guess about `ase::ui::fit_ext` is not what happened. What a user would meet: a dialog that opens taller than the screen stays as tall as the screen, its last row in the strip kept free for a task bar. Why the first cut was green there was not measured | `ase::ui::fit_idle`: the first look asks for the room also when the dialog scrolls already (`logs/p15_1280_after.log`: `fit_height_do 695 695 1`, then `663x409`). E1 and E2 compute the screen they need and print a `skip:` on a shorter one; F1 takes its place from the screen | on 1280x720: 24 checks pass, one `skip:` (E1 E2) |
| T3 | another type clicked with the section open scrolled the type row away | `ase::ui::fit_reveal` showed the rows the click brought and let the pressed control go | `ase::ui::chana_show`: when the type that stands is another one than before, the form is shown from its top (`ase::ui::fit_top`) | K7; red: offset 0.26, the `tran` button not in view |
| T4 | the seed sentence cut at the fold after the three values are typed | no click, so nothing was revealed | `ase::ui::nz_texts` calls `ase::ui::fit_show` at idle when the sentence changed: it is scrolled into view, the field with the keyboard kept in view. (It took one more thing than the call: the proc settles the frames first, or the sheet's old height stops the scroll short of the last line) | K8, which is green on `e358b757d` too on the suite's bench. Measured in the user's form instead (probe `p16.tcl`, `logs/t1366.txt`, `t1280.txt`): the card's three values typed, the sentence's last line in view (top at 489, pinned rows from 613 on 1366x768; 441 and 565 on 1280x720) |
| T5 | full-width fields and tables 5 px under the scrollbar | the sheet's columns had the one grid's least widths in a frame one scrollbar narrower | the same cap of `ase::ui::fit_columns`: the sheet's room is the dialog's width less the scrollbar | no row of its own |
| text | Open 5 | | the reader's S6 as measured | |

**In the user's form** (probe `p16.tcl`, 1366x768 and 1280x720): the refusal of 102 characters:
the label 640 wide in a dialog 789 wide, on two lines, `Enable`, the sentence, `Options…`,
`Detect`, `OK`, `Cancel` all inside the dialog (picture `logs/t1366_refused_crop.png`); `sens`
then `tran` clicked: offset 0, the `tran` button in view.

**The longest refusal.** Rows L1 and L2 use the longest sentence the reader's two looks met
from the form (the noise source that names nothing). I did not list every refusal the form
can say and measure each; it is in the issue's Limits.

**Rows.** `test_ase_form_buttons_in_view_1925` has 26 checks at the default screen (L1, L2,
K7, K8 new). On `e358b757d` (`XSCHEM_SHAREDIR=/home/analog/gbs15/R3/S/cut2_src`):
`3 FAILED (23 passed)`: L1, L2, K7 (`logs/red_cut2_1925.log`); K8 green there (above).

**Run, all AFTER the last edit of code (13:16) and of the issue file and the spec (13:17)**;
one at a time, `AUDIT_DISPLAY=private`, low priority, logs `logs/t3_*`; all `PASS`:

| suite | display | no display |
|---|---|---|
| test_ase_form_buttons_in_view_1925 | 26, three times in a row 3/3; `AUDIT_SCREEN=1366x768x24`: 24 and one `skip:` (E1 E2); `AUDIT_SCREEN=1280x720x24`: 24 and the same `skip:`; `AUDIT_WM=none`: 26 | 0 checks, 1 `skip:` |
| test_ase_dialogs | 408 | 38 |
| test_ase_campaign_gui_1464 | 164 | 78 |
| test_ase_trnoise_gui_1467 | 65 | 19 |
| test_ase_conv_gui_1460 | 105 | 45 |
| test_ase_real_sim_1920 | 93 | 89 |
| test_startup_quiz | 415 | 330 |
| test_issue_stamp | 102 | 102 |
| test_ase_campaign_tick_needs_axis_1928, test_ase_meas_in_measures_1768, test_ase_persist, test_ase_window | 10, 189, 172, 392 | not run |

On 1366x768 E1 and E2 now print the `skip:` too (they ran there before): the screen they ask
for is reckoned with a margin. This receipt and two entries of `doc/claude/TEST_LESSONS.md`
were written after those runs; nothing else was.
The full regression was not run.

**Files changed in the third pass:** `src/ase_window.tcl`,
`tests/headless/test_ase_form_buttons_in_view_1925.tcl`, `doc/claude/specs/ase_l.md`,
`doc/claude/TEST_LESSONS.md`, the issue file of 1925, this receipt.

**Left.** A row that can go red for T4 on the suite's bench; a row for T5; the list of every
refusal the form can say; the sentences other than the seed sentence that change while the
user types (issue file, Limits); the user's Windows X server. Probe folder: the throwaway HOME
is removed again; `cut2_src` (the close pass as a share directory) is kept beside `base_src`
and `cut1_src`.
