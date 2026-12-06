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
