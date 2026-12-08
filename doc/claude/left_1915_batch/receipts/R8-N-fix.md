# R8-N: more sentences of the Command window get a short form in the schematic window's status line (issue 1988)

Item N of the eighth round. Card `other-sentences-said-in-the-command-window-alone` -> `schematic`.
Copy `/home/analog/g8n` (base `7d7b1da00`), nothing committed. Probes and logs: `/home/analog/gbs15/R8/N/`
(`logs/`, `p/`, `reh/`). Built between 23:32 on 7 December and 00:06 on 8 December 2026.

## The procs changed or added by the item, the LAST state (both passes; full names)

- `hi_descend_field` (NEW, `src/xschem.tcl`): the short form of a refused way down, said only when the way
  down was pressed (`::hi_descend_pressed`). One caller: `hi_descend_no_place`.
- `hi_descend_house_full` (NEW, pass 2, `src/xschem.tcl`): 1 when every place for a window or tab is taken.
- `hi_descend_no_place` (NEW, pass 2, `src/xschem.tcl`): the refusal's sentence and its short form; answers 0.
- `hi_descend_newwin` (`src/xschem.tcl`): the guard `if {[hi_descend_house_full]} { return [hi_descend_no_place] }`
  as its third statement; `set nwin_before [llength [xschem windows]]` before the opening; the old
  `if {!$res} {...}` is now `if {![newwin_open_ok $res $nwin_before]} { return [hi_descend_no_place] }`.
- `hi_descend_dialog` (`src/xschem.tcl`): marks the press in `::hi_descend_pressed` around
  `hi_descend_dialog_body`, and puts back what the mark was.
- `slickprop::lcv_field_say`, `slickprop::lcv_field_down` (NEW, pass 2, `src/property_form.tcl`).
- `slickprop::lcv_compose_symbol` (`src/property_form.tcl`): three short forms through
  `slickprop::lcv_field_say`; `slickprop::lcv_field_down` on its two roads that refuse nothing.
- New globals: `::hi_descend_pressed`; namespace variable `slickprop::lcv_field`.
- NOT changed any more (pass 2 put them back as at `7d7b1da00`): `hi_descend_dialog_body`,
  `hi_descend_do_body`, `build_widgets`. `op_save_refused_field` is gone.
- `xschem::field_say` is NOT changed. No C. No argument list changed.

## Pass 2 (8 December 2026, 00:27 to 00:56; the rulings `/home/analog/gbs15/R8/rulings8_N.md` on the reader's `/home/analog/gbs15/driver/verify8_N.md`)

The sections after this one describe the FIRST CUT (their headings say so); where they differ, this
section and the issue file are the last state.

### What is built now (the last state)

| door, pressed | Command window (as before) | status line |
|---|---|---|
| property form, a row of Library/Cell/View empty, `Apply` or `OK` | `Library/Cell/View must all be set — master unchanged` | `Fill Library, Cell and View, all three: master unchanged (Edit properties)` |
| property form, nothing found under the three names | `no 'symbol' symbol view for sky130_tests_ase/no_such_cell — master unchanged` | `Name a cell and a view that exist: no 'symbol' view for sky130_tests_ase/no_such_cell (master unchanged)` |
| property form, the View row names a view that is no symbol | `no 'schematic' symbol view for sky130_tests_ase/bandgap — master unchanged` | `Name a symbol view in the View row: 'schematic' of sky130_tests_ase/bandgap is not one (master unchanged)` |
| the Descend form, `New tab` / `New window`, every place taken | `hi_descend: could not open a new window/tab` (now really said) | `Close a window or tab, or choose Current window: no new one could be opened` |

The property form's line is taken down by an `Apply` or `OK` that the form takes, when it still stands. In a
full house the way into a new tab or window opens nothing and takes over nothing (before: the last tab made
was taken over and its unsaved edit lost). Taken out again: the OP save file's line, the three short forms
no press reaches. Quiz: two questions (`prop-form-master-unchanged-in-status-line`,
`descend-no-new-tab-in-status-line`). One suite in both lists. Issue file rewritten to this state.

### Ruling by ruling

- **F1 HIGH, REPAIR (the full house).** `hi_descend_newwin` counts the places first:
  `hi_descend_house_full` reads `xschem get ntabs` (the places beside the first) against the editor's limit
  (`MAX_NEW_WINDOWS`, `src/xschem.h`; Tcl cannot ask for it, so it is written once in that proc and fenced by
  rows D5 and D6, which fill the house with the editor's own command). With every place taken:
  `hi_descend_no_place` (the Command window's sentence as before, the short form when pressed), return 0.
  Nothing is asked, written, unselected or opened. Belt: after the opening `newwin_open_ok $res $nwin_before`
  (the check `open_sub_schematic` already had, issue 0256) so that `xschem get last_created_window` is never
  read when no place was made. No C changed.
  **Where the guard sits, for the join with item W:** in `hi_descend_newwin`, right after
  `lassign $row vname vtype vpath` and `set current_win_path [xschem get current_win_path]`, BEFORE
  `if {![already_open_beside_ask]} { return 0 }`, `newwin_capture_unsaved` and `xschem unselect_all`. I put it
  before the question of issue 1961 on purpose (the reader said "keep `already_open_beside_ask` first"): a
  question whose every answer ends in the refusal is not asked, and `newwin_capture_unsaved` behind it
  writes an autosave file. The second change is the line `set nwin_before [llength [xschem windows]]` just
  above `if {$dest eq {window}} {`, and the test after the opening.
- **F2 MEDIUM, REPAIR.** Two wordings, each true in its case (the reader's second cure): nothing found under
  the three names: `Name a cell and a view that exist: no '<view>' view for <lib>/<cell> (master unchanged)`;
  a view that is found and is no `.sym`: `Name a symbol view in the View row: '<view>' of <lib>/<cell> is not
  one (master unchanged)`. Row PV (the View row `schematic` on a cell that has a schematic view). The quiz
  question's `why` and proof follow.
- **F3 MEDIUM, TAKE OUT.** `op_save_refused_field`, its two calls, rows S1 to S3 and the question
  `op-save-file-not-written-in-status-line` are gone. `git diff src/xschem.tcl` holds no line of the menu
  entry any more, so the two lines the Command window echoed (the reader's F6) are gone with it. The issue
  file says it under Limits.
- **F4 LOW, REPAIR.** `slickprop::lcv_field_say` notes the line it gave; `slickprop::lcv_field_down`, called
  on the two roads of `slickprop::lcv_compose_symbol` that refuse nothing (the rows as they were; a master
  that is taken), blanks the status line when it still reads that line, as `rdw::_field_down` and
  `save_readonly_clear` do. Rows PF1, PF2; N3 (a line that came after is left alone).
- **F5 LOW, TAKE OUT.** The three calls of `hi_descend_field` after `no views found` (two) and `no view "..."`
  are gone, with rows D1, D2; N1 is now on the property form's line; D3 and D4 stay. `hi_descend_field` and
  `::hi_descend_pressed` stay.
- **F6 LOW, papers.** The issue file's Limits say what was measured: at the saved window size (1307x1040) the
  status label's lower edge is at y=1120 on both screens, not in view; with the window made to fit, the label
  is 873 px at 1366x768 and 1427 px at 1920x1080 and each line is whole (`reh/logs/q1_1366.txt`,
  `q1_1920.txt`, lines A, A2). The Limits line on the full house is replaced by what the house does now. New
  rows read `xschem get statusmsg_hold` right after the press, before any `update`.
- The builder's F1, F2 and F5 of the first cut: not built (cards). The first cut's F5 (nothing selected
  after the refused way into a new tab) no longer shows in a full house: the guard sits before the
  unselect, and the rehearsal's H2 follows the cure with the block still selected.

### The other callers that open with `force`, in a full house (measured, not cured)

`xschem schematic_in_new_window force` is asked in three places of `src/*.tcl`: twice in
`hi_descend_newwin` (repaired) and once in `open_sub_schematic` (called by the key arm of `callback.c`
commented `edit schematic in new window`; no menu entry names it). Measured with the house filled for real, the bench edited, another sheet edited in the last
place (`logs/p2_callers_disp.txt`, probe `p/full_house_callers.tcl`, by a script):

| caller | in a full house |
|---|---|
| `open_sub_schematic`, the block selected (O1), or named (O3) | refused in both places: `Open in new window: could not open a new window or tab` (status line, held, and Command window); nothing opened or taken over; BUT `newwin_capture_unsaved` has written the bench's autosave file before the refusal (O3: `tb~.sch` is there after it was removed before), and the selection is dropped |
| `open_sub_schematic`, nothing selected (O2; this arm asks `xschem new_schematic create {} <file>`, no `force`) | answers 1, says nothing, opens nothing; the question `Already open` is asked first; the bench's autosave file is written |
| `xschem schematic_in_new_window force` typed, nothing selected (O4) or the block selected (O5) | answers 1, says nothing in any window, opens nothing, takes over nothing |

In C the only other caller, `callback.c`'s `schematic_in_new_window(1, 1, 0, 0)`, starts a new xschem process
and asks with no `force`.

### Rows of pass 2, and how each was seen red

| row | arm | red |
|---|---|---|
| D4 a script, the full house | both | unrepaired build and first cut: answer 1, no sentence, the editor left on another place one level down, the last place taken over, the autosave files changed (`p2_red_gopw_*.txt`, `p2_red_pass1_*.txt`) |
| D5, D5b pressed, the full house | display | the same two codes: no sentence, no short form; the last place taken over |
| P2 (new words), PV | display | first cut: `Name a cell with a 'schematic' view: none for olib/oblk` (`p2_red_pass1_disp.txt`); unrepaired: no line |
| PF1, PF2 the cure takes the line down | display | first cut: the line still stands (`p2_red_pass1_disp.txt`); green on the unrepaired build, which has no line |
| P1, N1 (moved onto the property form's line) | display | unrepaired build (`p2_red_gopw_disp.txt`) |
| D3, D6, D7, D8, N2, N3, P3, H9, H10 | guards | green before and after (D8: with places free the scripted way into a new place opens it, with a display and without) |

The run on the first cut (`p2_red_pass1_*.txt`) was made with the suite as it stood before three later
edits of rows: PV's words (`is not one`), D5b's read of the selection, and the autosave files read with size
and time; the run on the unrepaired build (`p2_red_gopw_*.txt`) is the final file.

### What I ran in pass 2, with the verdict lines

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh
[--nogui]`, one at a time; logs in `/home/analog/gbs15/R8/N/logs/` (`p2_*`).

- **The suite, last file**: display `OVERALL: ok (18 checks)` at 1366x768 and at 1920x1080
  (`p2_full_1366.txt`, `p2_full_1920.txt`), `--nogui` `OVERALL: ok (5 checks)` with two `skip:` lines
  (the property form's rows; D5, D5b, D6: a form needs a display; `p2_full_nogui.txt`), `--logdir` `PASS`
  (`p2_last_logdir.txt`).
- **Red, the last file on the unrepaired build** (`XSCHEM=/home/analog/gopw/src/xschem`): `--nogui`
  `RESULT: 1 FAIL` (D4; `p2_d8_gopw_nogui.txt`), display `RESULT: 7 FAIL` (P1, N1, P2, PV, D4, D5, D5b;
  `p2_d8_gopw_disp.txt`). **Red on the first cut** (before this pass's change of source): display
  `OVERALL: 7 FAILED (10 ok)` (PF1, P2, PV, PF2, D4, D5, D5b), `--nogui` `OVERALL: 1 FAILED (3 ok)` (D4).
- **The family and the five fences after the last change of source, quiz and issue file**
  (`p2_final_nogui.txt`, `p2_final_disp.txt`):
  - `--nogui`: `RESULT: 19/19 runs passed (5 skipped)`: the new suite, `..._1970` (3 checks), `..._1951`
    (49), `..._1972` (15), `test_rdw_help` (4), `test_descend_doors_1228` (31), `..._1961` (3), `..._1956`
    (52), `test_prop_form_name_scope_1789`, `test_device_limits` (31), `test_op_annot` (486), `..._1926` (48),
    `..._1936` (110), `..._1955` (18), `test_issue_stamp` (102), `test_home_isolation` (123),
    `test_startup_quiz` (418), `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10); the
    five that skip themselves without a display: `test_rdw_keys_1245`, `test_opa_window`,
    `test_cmdmode_descend_0201`, `test_prop_form_readonly`, `test_cadence_q_scope`.
  - display (`SUITE_TIMEOUT=400`, the machine being shared): `RESULT: 23/23 runs passed`: the new suite,
    `..._1970` (11), `..._1951` (53), `..._1972` (18), `test_rdw_help` (7), `test_rdw_keys_1245` (106),
    `test_opa_window` (128), `test_cmdmode_descend_0201` (130), `..._1961` (17), `..._1956` (56),
    `test_prop_form_name_scope_1789`, `test_prop_form_readonly` (7), `test_cadence_q_scope` (29),
    `test_device_limits` (43), `test_op_annot` (493), `..._1926` (78), `..._1936` (160), `..._1955` (36),
    `test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (503),
    `test_ase_saved_results_1705` (92), `test_registered_banner_1626` (10). No timeout, no rerun.
    `test_descend_doors_1228` is left out of the display list: it refuses a display by its own first lines.
- **After that, one row was added to the suite** (D8, a guard: with places free the scripted way into a new
  place opens it; green on the unrepaired build and now, both arms: `p2_d8_*.txt`) and one line to the issue
  file's list of rows. No source changed after the family run. Run again after it, both arms
  (`p2_last_nogui.txt`, `p2_last_disp.txt`): the new suite and the five fences:
  `--nogui` `RESULT: 6/6 runs passed`, display `RESULT: 6/6 runs passed` (`test_issue_stamp` 102,
  `test_home_isolation` 123, `test_startup_quiz` 418 / 503, `test_ase_saved_results_1705` 79 / 92,
  `test_registered_banner_1626` 10), `--logdir` `PASS`. After the one line added to the issue file,
  `test_issue_stamp` once more on both arms: `ALL PASS (102 checks)` twice (`p2_stamp_*.txt`).
- **No litter**: the suite makes untitled tabs and edits an untitled sheet (the property form's rows), and
  `test_no_untitled_litter` runs right after it in both lists. Run from an empty folder on both arms
  (`p2_cwd_disp.txt`, `p2_cwd_nogui.txt`): the folder is empty afterwards. `test_no_untitled_litter` itself
  was not run (its rows on the registered population need the full regression's order).
- `tclsh /home/analog/gbs15/R8/check_lists.tcl /home/analog/g8n`: `hcases` and `dcases` end in
  `test_no_untitled_litter`, no duplicate. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

### The user's form, pass 2 (`reh/probe2.tcl`, `reh/start.sh`; `reh/logs/q1_1366.txt`, `q1_1920.txt`)

Their start line on the scratch workarea, a copy of their settings (`tabbed_interface 1`), the window made
to fit the screen first. Key `q` on the block, the form's `Apply` and `OK`; the house filled with the
editor's own command (19 places beside the first), another sheet with an unsaved edit in the last one; key
`e`, the Descend form, `New tab`, `OK`:

- P1 `Fill Library, Cell and View, all three: master unchanged (Edit properties)` 506 px; P2 `Name a cell
  and a view that exist: no 'symbol' view for sky130_tests_ase/no_such_cell (master unchanged)` 752 px; PV
  `Name a symbol view in the View row: 'schematic' of sky130_tests_ase/bandgap is not one (master
  unchanged)` 781 px; of a label 873 px (1366x768) and 1427 px (1920x1080). PF2 (the View row put back,
  `Apply`): the line is gone, `modified 0`. P4 (`OK` with the Cell row empty): the form closes, the line
  stands. A refused `Apply` puts the form's rows back as they were by itself (my probe's PF1 typed the cell
  after that and got `bandgapbandgap`: the probe's slip, the line it shows is the right one for that name).
- H1 the full house: `Close a window or tab, or choose Current window: no new one could be opened` 562 px,
  held; the Command window's last line `hi_descend: could not open a new window/tab`; 19 places; the editor
  on the first place, level 0, `tb_bandgap.sch`; `x1` still selected; the autosave files (name, size, time)
  as before the press; the last place `bandgap_opamp.sch`, 65 devices, `modified 1`, title `xschem [22] -
  bandgap_opamp.sch*`, as before.
- H2 the cure followed as the refusal left the sheet (key `e` again, `Current window`, `OK`): level 1,
  `bandgap.sch`. H3 the other cure (one tab closed, key `e`, `New tab`, `OK`): the box `Already open` asks
  first, then a new place shows `bandgap.sch` one level down; the last place is untouched.

### What changed that nobody asked for, pass 2

- A scripted `hi_descend ... target=new_tab` (or `new_window`) in a full house now answers 0 with the
  sentence; before it answered 1 after taking over a place.
- An opening that answers 1 without making a place (only the full house is known to do it) is refused
  after the fact too (`newwin_open_ok`), instead of going on with the name of an older place.
- The property form blanks the status line when it still reads the form's own `master unchanged` line and
  an `Apply` or `OK` is taken. Nothing else of the status line is touched.

### Gaps I know of, pass 2

- The full house was filled with tabs and, without a display, with the editor's places; not with 19 windows
  (`New window` takes the same guard; not pressed).
- The first cut's code was run with the suite as it stood then (see the table's last paragraph).
- The limit is a number in `hi_descend_house_full`. If the editor's limit changes, rows D5 or D6 go red; the
  belt (`newwin_open_ok`) still keeps a place from being taken over.
- The belt's road (reached only if the count were wrong) still unselects and writes the autosave file before
  it refuses; not driven, since no state reaches it now.
- Not driven: a block one level down, several devices selected in the property form, a second window.
- PF1 in the user's form was a slip of the probe; the suite's PF1 and the rehearsal's PF2 show the rule.

### What the driver must decide, pass 2

1. The guard sits BEFORE `already_open_beside_ask` (the reader asked to keep the question first). Kept so
   that nothing is asked or written before a refusal; the other way is one line lower, and then the question
   is asked and a modified bench's autosave file is written before the refusal.
2. F2 is repaired with two wordings, not with the reader's single one.
3. The other doors of a full house (the table above) and the window's saved size: cards.

## What is built (first cut)

"Today", measured on the unrepaired build (`/home/analog/gopw/src/xschem`, the same suite file;
`logs/red_final_nogui.txt`, `logs/red_final_disp.txt`), and what stands now:

| door, pressed | Command window (before and now) | status line before | status line now |
|---|---|---|---|
| property form (`q`), a row of Library/Cell/View empty, `Apply` or `OK` | `Library/Cell/View must all be set — master unchanged` | nothing | `Fill Library, Cell and View, all three: master unchanged (Edit properties)` |
| property form, a cell with no such view | `no 'symbol' symbol view for sky130_tests_ase/no_such_cell — master unchanged` | nothing | `Name a cell with a 'symbol' view: none for sky130_tests_ase/no_such_cell (master unchanged)` |
| key `e`, the Descend form, `New tab` / `New window`, none can be opened | `hi_descend: could not open a new window/tab` | the pointer's readout | `Close a window or tab, or choose Current window: no new one could be opened` |
| the way down pressed on a device with no view to offer | `hi_descend: no views found for x1` | nothing | `Select a block with a schematic or symbol view: none found for x1 (Descend)` |
| Simulation > Graphs > `Create device OP .save file`, refused | `Create device OP .save file: <the reason>` AND a box with the reason | the pointer's readout | `OP .save file NOT written: the reason is in the Command window`, under the box and after it |

**The card's "Today" was wrong in three places** (COMMON.md, point 24):

1. The OP save file's refusal is NOT said in the Command window alone: `alert_` puts the reason in a box in
   front of the schematic window. Built all the same, as the card chose (a line under the box and after it);
   it stops nothing. Listed for the driver below.
2. `hi_descend: no views found for ...` is reached by no press as the product stands (`p/p1.log`: a wire or
   a text alone selected gives an empty `xschem selected_set`, so the way down asks for a click, which it
   says in both places already; `hi_descend_enum_views` always offers at least the symbol view of a device
   that is in the list of instances). Its arm has the short form; rows D1, D2 drive it with the list of views
   stood in for as empty.
3. `hi_descend: no view "..." for ...` answers only a typed `hi_descend view=...` (the Descend form offers
   only the views there are). It has a short form in the code (`Choose one of <views>: no view "..." for
   <block> (Descend)`), which is said only under the mark of a press, so today nothing says it; a typed way
   down is answered in the Command window alone (row D3), by the brief's "said by a script is not put in
   the status line".

`hi_descend: cannot descend into ...` is item W's (issue 1982): not touched.

**The pixels** (the user's start: `reh/start.sh`, their start line on a scratch workarea, a copy of their
settings, `tb_bandgap`; `reh/logs/n1_1366.txt`, `n1_1920.txt`): the schematic window is 1307x1040 and the
status line a label of 874 px at 1366x768 and at 1920x1080. Needed: the property form's lines 506 and 667 px,
the Descend form's 562 px, the OP save file's 451 px. Each whole, held. In the suite's own window the label is
677 px (`logs/full_1366.txt`, `full_1920.txt`: 506, 638, 562, 543, 451 px) and each row asks that its line is
whole.

**Pressed as a hand does**: key `q` and key `e` sent to the sheet holding the keyboard (the Cadence
profile's bindings), the forms' own buttons invoked (`Apply`, `OK`), the menu entries invoked (Edit > `Push
schematic`, Simulation > Graphs > `Create device OP .save file`), the box's `OK`. With the Command window
shown and hidden (`wm withdraw .ciw`; rows D1, D2 of the rehearsal: the same line), and absent (`run_suites.sh`
runs with `--nolog`), and with the action log on (`--logdir`).

**The cures named, followed** (rehearsal, right after each refusal): the Cell row put back, `Apply`: no line,
`modified 0` (P3); the Cell row emptied and `OK`: the form closes, the line stands, `modified 0` (P4);
`Current window`, `OK` in the Descend form: level 1, `bandgap.sch` (D3), after one click more than the line
reads (finding F5: the refusal leaves nothing selected). "Close a window or tab" was not
followed: the full house is stood in for. "the reason is in the Command window": the suite reads it there
(S1: the box's words are the Command window's reason).

**Quiz** (`src/startup_quiz_bank.tcl`, topic `Status line`): `prop-form-master-unchanged-in-status-line`,
`descend-no-new-tab-in-status-line`, `op-save-file-not-written-in-status-line`.

**Issue file**: `doc/claude/issues/1988-more-sentences-of-the-command-window-get-a-short-form-in-the-status-line.md`
(`ISSUE-STAMP: ok (0 problems)`). Number 1988 is used.

### Rows, and how each was seen red

`tests/headless/test_more_sentences_in_status_line_1988.tcl`, in `hcases` and `dcases`, each as a line of its
own before `test_no_untitled_litter`. Red = the same suite file run on the unrepaired build,
`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh [--nogui] ...`:

| row | arm | red on the unrepaired build |
|---|---|---|
| D1 key `e`, a device with no view (stood in) | both | the sentence told once, the status line not given, held 0 |
| N1 a redraw says nothing again | both | red with D1 (no line to leave) |
| D2 Edit > `Push schematic`, the same | both | status line empty, held 0 |
| D5 the Descend form's `New tab`, none can be opened | display | the pointer's readout, held 0 |
| P1 the Cell row emptied, `Apply` | display | status line empty, held 0 |
| P2 a cell that is not there, `Apply` | display | no way out in the status line |
| S1 the OP save file, refused | display | the pointer's readout under the box and after it |
| D3, D4 a typed way down; D6 the way down goes down; N2; P3; S2; S3 | guards | green before and after |

S3 (a line that comes while the box is up is left alone when the box is closed) guards this pass's own
second saying; it was red on my first cut, which said the line after the box whatever stood.

### What I ran, with the verdict lines

All through `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui]`,
one at a time; logs in `/home/analog/gbs15/R8/N/logs/`.

- **The new suite**: display arm `PASS | test_more_sentences_in_status_line_1988 run 1/1 RESULT: ALL PASS`
  (`green_disp.txt`; `OVERALL: ok (14 checks)`); `--nogui` the same verdict with three `skip:` lines (D5, P1 P2, S1: a
  form, a menu and a box need a display; `OVERALL: ok (7 checks)`, `full_nogui.txt`); `--logdir` (the action log on) `PASS` (`green_logdir.txt`).
  At 1366x768 and 1920x1080 through `gated_xschem.sh` with `AUDIT_SCREEN` (`full_1366.txt`, `full_1920.txt`).
- **Red first**, the same file on the unrepaired build: `--nogui` `RESULT: 3 FAIL` (D1, N1, D2;
  `red_final_nogui.txt`), display `RESULT: 7 FAIL` (D1, N1, D2, D5, P1, P2, S1; `red_final_disp.txt`).
- **The family and the fences, `--nogui`, the LAST step** (`final_nogui.txt`, after the last change of
  source, suite and quiz): `RESULT: 19/19 runs passed (5 skipped)`: the new suite,
  `test_notice_in_log_and_status_field_1970` (3 checks), `test_descend_refused_without_autosave_1951` (49),
  `test_unworked_text_said_1972` (15), `test_rdw_help` (4), `test_descend_doors_1228` (31),
  `test_block_beside_bench_question_1961` (3), `test_in_hand_not_written_at_the_way_down_1956` (52),
  `test_prop_form_name_scope_1789`, `test_device_limits` (31), `test_op_annot` (486),
  `test_op_save_walk_keeps_mode_1926` (48), `test_walk_keeps_unsaved_edit_1936` (110),
  `test_window_opens_inside_screen_1955`, `test_issue_stamp` (102), `test_home_isolation` (123),
  `test_startup_quiz` (419), `test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10); the five
  that skip themselves without a display: `test_rdw_keys_1245`, `test_opa_window`,
  `test_cmdmode_descend_0201`, `test_prop_form_readonly`, `test_cadence_q_scope`.
- **The family, display arm** (`fam_disp.txt`, after the last change of source): `RESULT: 18/20 runs passed`:
  the new suite, `..._1970` (11), `..._1951` (53), `..._1972` (18), `test_rdw_help` (7), `test_rdw_keys_1245`
  (106), `test_cmdmode_descend_0201` (130), `..._1961` (17), `..._1956` (56), `test_prop_form_name_scope_1789`,
  `test_prop_form_readonly` (7), `test_cadence_q_scope` (29), `test_device_limits` (43), `test_op_annot` (493),
  `..._1926` (78), `..._1936` (160), `..._1955` (36), `test_startup_quiz` (504). The two that did not pass:
  - `test_descend_doors_1228`: `RESULT: 1 FAILED (0 passed)`: the suite refuses a display by its own first
    lines ("This suite has to run without a display", `d1228_mine.txt`); it is a suite of the no-display
    list and passes there (31 checks). Not this change.
  - `test_opa_window`: `TIMEOUT (after 200s)` with the load average at 42 to 46 (other agents' jobs).
    Run again alone, once, as COMMON.md point 22 says, with `SUITE_TIMEOUT=500` and the load at about 20:
    `PASS | test_opa_window run 1/1 RESULT: ALL PASS (128 checks)` in under a minute (`opa_disp_rerun.txt`).


### Neighbouring states

- The Command window shown, hidden, absent, the action log on: the same lines.
- A block one level down: `hi_descend_dialog` is the same door there; not driven one level down.
- A second tab or window: not driven. `xschem statusmsg -hold` writes the window the editor is on.
- A read-only sheet: `slickprop::do_apply` returns before the Library/Cell/View rows are read, so neither
  the sentence nor the line is said, as before (read, not driven).
- No display: the way down's lines are given to the editor's record of the status line (rows D1, D2 green on
  `--nogui`); the property form and the menu do not exist there; nothing calls `winfo` unguarded
  (`xschem::field_say` only calls `xschem statusmsg -hold`).
- A run under way, a second ASE-L session window, a campaign: not on this item's path (no line of the ASE-L
  window is touched).

### What changed that nobody asked for

- `::hi_descend_pressed` is 1 while the Descend form's road runs. Nothing else reads it.
- Nothing else: no sentence of the Command window changed, no count of its lines, no file written, no wait
  added, no proc's arguments changed.

## Gaps I know of (first cut)

- The full house (no free place for a tab or window) is stood in for; the real refusal of
  `xschem schematic_in_new_window` was not produced.
- `no views found` and `no view "..."` have a short form no press reaches today (see above).
- The OP save file's other refusals (a symbol in hand, a paste under way, no folder to write) say the same
  generic line; only the unsaved-edit refusal was driven.
- A second tab, a block one level down, a narrow schematic window: not driven. A window narrower than the
  line cuts its end (the way out is first).
- The family was run as listed under "What I ran": the registered suites that name the touched procs most
  closely, not every registered suite whose text holds `hi_descend`, `slickprop` or `field_say` (the wave
  viewer's, the Calculator's and ASE-L's own were left out); the driver's full regression covers the rest.

## Findings (first cut)

### F1 (LOW, sibling not cured): the click on empty space that ends the way down's pick is said in the Command window alone
`hi_descend_pick_cancel` says `hi_descend: descend cancelled` for both the click on nothing and ESC (two
callers in `src/callback.c`, one proc, no argument). A line after ESC would be noise; telling the two apart
needs an argument from C. Read, not driven. To see: key `e` with nothing selected, click on empty space.

### F2 (LOW, sibling not cured): the property form's corrections of a device limit are in the Command window alone
`devlim::say` (`warning: ...`, one line per correction, at `Apply` and when a field is left). The card names
the sentences about the master; a line per correction could flood. Read, not driven.

### F3 (LOW, beside the item): `property edit not applied: the object being edited no longer exists`
`slickprop::do_apply` says it in the Command window and in a `tk_messageBox`: in view already. Nothing built.

### F4 (LOW, beside the item): the box `No operating-point save cards ...` of the same menu entry is a box alone
The Command window is told nothing there (`build_widgets`, the `elseif` arm). Read, not driven.

### F5 (LOW, older than this item, on its path): the refused way into a new tab leaves nothing selected
`hi_descend_newwin` unselects everything before it asks for the new tab or window, and does not select the
block again when that is refused. Measured in the user's start (`reh/logs/n2_1366.txt`, D2b to D2d): after
the refusal `xschem selected_set` is empty; key `e` again does not bring the Descend form but the pick's own
line, `Descend: click the instance to descend into (ESC to cancel)`; a click on the block then brings the
form, and `Current window` goes down (D3, with the block selected again by the probe). So the cure the new
line names takes one click more than it reads. Not cured: the way down by the pick never had the block
selected, so "select it again" is right for one road and wrong for the other. The same on the unrepaired
code (the unselect is not this item's).

## What the driver must decide (first cut)

1. **The OP save file** (the card's "Today" was wrong: a box says it). Built: the line under the box and
   after it. The other way: take `op_save_refused_field` and its two calls out.
2. **A typed way down** gets no line in the status line (chosen: the brief's rule for scripts). The other
   way: `hi_descend_field` without the mark of a press, whenever a display is there.
3. **F1**: a short form for the click on nothing that ends the pick needs a C change (an argument to
   `hi_descend_pick_cancel` from the click's arm of `callback.c`).
4. **F5**: whether the refused way into a new tab selects the block again (when it was selected before).

## Decisions that are the user's (first cut)

- The words of the five short forms (the table above).
- The OP save file's line is generic (`the reason is in the Command window`): its reasons each name their
  own way out, at lengths the status line cannot hold.
- 1 and 2 of the driver's list.

## Files changed (`git status --short`)

```
 M src/property_form.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1988-more-sentences-of-the-command-window-get-a-short-form-in-the-status-line.md
?? doc/claude/left_1915_batch/receipts/R8-N-fix.md
?? tests/headless/test_more_sentences_in_status_line_1988.tcl
```

`?? doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy before this item and is not mine.
Outside the copy: `/home/analog/gbs15/R8/N/` only (`logs/`, `p/`, `reh/` with a scratch workarea whose `src`
is a link to this copy's, and a copy of the seventh round's settings copy `home0`).
