# R11-X: forms in view: where a form comes up and its smallest size (issues 2155 and 2156), and a safe read of `tctx::rcode` (issue 2078, later lines)

Item X of the eleventh round, builder's receipt. Copy `/home/analog/g11x` at the round's trunk
`3dc409451`; the code before the round `/home/analog/g11o` (read only: only run and read); probes
and logs `/home/analog/gbs15/R11/X/` (`logs/`, `probes/`, `reh/`). Started 12:03:01 (MST,
2026-12-10, by `date`); the times of the close are in "About my own runs".

**Procs and C functions changed or added** (full names):

- `src/xschem.tcl`, changed: `geom_inside_screen` (ONE argument list changed: a seventh,
  optional parameter `{drawn {}}`; no call site of the tree passes it, no suite stands in for
  the proc), `screen_frame` (its measuring loop is now a call of `screen_frame_read`; what it
  answers is as it was), `infowindow` (three lines where the window is made),
  `schpin::edit_form` (one line).
- `src/xschem.tcl`, added: `screen_frame_read`, `screen_frame_drawn`, `infowindow_inside`.
- `src/property_form.tcl`, changed: `slickprop::edit_form` (one line, before its `raise
  .dialog`); added: `slickprop::min_fields`, `slickprop::min_size`.
- `src/editprop.c`, added: `form_rcode()` (declared in `src/xschem.h` beside
  `window_form_elsewhere()`); changed, each only at its reads of `tctx::rcode`:
  `edit_rect_property()`, `edit_line_property()`, `edit_wire_property()`,
  `edit_arc_property()`, `edit_polygon_property()`, `edit_text_property()`,
  `edit_symbol_property()`, `edit_property()`.
- `src/actions.c`, changed: `attach_labels_to_inst()` (its one read of `tctx::rcode`).
- `src/startup_quiz_bank.tcl`: three questions added under a new topic `Forms in view`
  (`form-frame-counted-at-screen-edge`, `form-smallest-size-keeps-buttons`,
  `info-window-dismiss-in-view`); ONE proof line turned (`form-answer-in-its-own-tab`, see
  `## Join`).
- Tests: `tests/headless/test_form_frame_in_view_2155.tcl` and
  `tests/headless/test_info_window_in_view_2156.tcl` (new, each in BOTH lists of
  `tests/run_regression.tcl`, before `"headless/test_no_untitled_litter"`);
  `tests/headless/test_key_mark_own_window_2078.tcl` (band X2078 added at its end, rows X2078-1 to X2078-5).
- Papers: issues 2155 and 2156 (both numbers used), issue 2078 (a `## Later` section), issue
  1955 (one paragraph that points at 2155 and 2156, before "Which windows go through it"),
  `doc/claude/TEST_LESSONS.md` (two bullets), this receipt.

## What is built

### Issue 2155, card `edit-properties-form-opened-low-on-the-screen-is-cut-by-the-screens-lower-edge` -> `frame`

**Today, measured first on the code before** (`/home/analog/g11o`, the user's start line on a
scratch copy of the workarea with a copy of their settings, Tip of the day on and closed with
its `Close`, off screen, openbox, 1920x1080; `reh/logs/f1_blk_1080_before.txt`): click `x1`,
Ctrl-x, Ctrl-2, click `x8`, `q`: own area 563 to 1093, "form's lower edge 13 px BELOW the
screen"; `wm minsize` reads `1 1`; asked to be 150 high, no button is drawn. The card's Today
holds.

**The cause** is the one the look named: `geom_inside_screen` tested the frame's place with
the window's own height.

**What changed.**

1. `geom_inside_screen` tests the span that is on the screen: the own size and what is drawn
   round it (`screen_frame_drawn`: twice the border; the title bar, the window's menu bar and
   the lower border), read by `screen_frame_read`, the one reading `screen_frame` takes for
   its margins too. Where the frame reads as nothing (no window manager; a display that
   reports the own area) what is drawn is `{0 0}` and the arithmetic is the old one. A caller
   that gives `$frame` and not `$drawn` is answered on the own size (the rows P of issue
   1955's suite pass a frame: they are untouched and green). A window that has to move ends
   where it always did (the room kept for the frame holds what is drawn; the rest is added).
2. `slickprop::min_size` (called once at the end of `slickprop::edit_form`, after the
   read-only line is in): `wm minsize` of the button row's width and of everything the form
   asks for but its field area, plus two rows of fields (`slickprop::min_fields`, 66 pixels;
   all of the fields where they ask for less).
3. `schpin::edit_form` (what `q` opens on a pin): the smallest size it asks for, through the
   floor issue 0006 built for the legacy dialogs (`dialog_minsize_floor`). A sibling of the
   same cause; see `## Decisions that are the user's`, C-X1.

**Measured after, in the user's form** (off screen, openbox; `reh/logs/f1_*_after.txt`):

| run | what | read |
|---|---|---|
| `f1_blk_1080_after` | `x8` in `bandgap`, 1920x1080 | own area 492 to 1022: 58 above the lower edge; asked 360: 360; asked 240 and 150: stops at 337; `minsize 539 337`; at 150 asked: `Prev`, `Next`, `OK`, `Apply`, `Cancel` all drawn |
| `f1_blk2_1080_after` | `x2`, `x9`, `x10` | 58, 58 and 5 above (`x10`, 604 high, is lifted by the window manager as before) |
| `f1_top_1080_after` | `V2`, `V5` on the bench | 58 above, both |
| `f1_ses_1080_after` | as the session goes: `x8`, `Q1`, `x10`, `x8` | all four at 492 to 1022 (the place the first was left at) |
| `f1_blk_768_after` | `x8`, `x10`, `x2`, `x9`, `Q1`, 1366x768 | 58, 5, 58, 58, 58 above |
| `f1_mos_768_after` | `M1`, `M2` at the top of `lvnand`, 1366x768 | own area 32 to 763 (5 above); asked 150: stops at 337, the five buttons drawn; `minsize 539 337` |
| `f1_mos_1080_after` | `M1`, 1920x1080 | 5 above; stops at 337 |
| `f1_ro_1080_after` | `x8` with the block left read-only | see "What I ran" |

No line of any of these logs says `BELOW THE SCREEN`. The look's own sweep by function
(`SWEEP=1`) finds no place left where the rule answers "inside" with the lower edge past the
screen; its last line then fails on its own empty list (`PROBE-ERR can't use empty string as
operand of "+"`: the look's script, not the product), which is why `x2` was run again in
`f1_blk2_1080_after`.

**The forms of issue 1955's suite, before and after** (`probes/p_forms.tcl`, no stand-in for
the room, the same Xvfb with openbox for both codes; `logs/p_forms_1920x1080_{before,after}.txt`,
`logs/p_forms_1366x768_{before,after}.txt`). Edit Properties, the form of a pin, a question
(`alert_`) and the sheet's own properties, each opened by the pointer: with room on every
side; with the frame's lower edge 30 and 1 above the screen's, exactly at it, and 1, 2, 10 and
21 past it; and in the screen's lower right corner. `diff` of the two codes' lines: the only
lines that differ are the four "past" places of each form. Everything that fitted, and the
corner, is at the same place to the pixel. What moved:

- Edit Properties and the pin's form with the frame 1 to 21 past the edge: before, left there
  (own lower edge at 1080 to 1100 of 1080; at 768 the same); after, own lower edge 58 above.
- The question and the sheet's own properties at those places: before, the window manager had
  lifted them itself to 5 above the edge; after, the rule moves them first, 58 above.

### Issue 2156, card `info-window-dismiss-button-below-a-small-screen` -> `fit`

**Today, measured first on the code before** (`reh/logs/info_768_before.txt`, the user's form
at 1366x768; a loose wire put on the bench in memory, `n`): `geometry 90x24+0+400`, own area
420 to 876, "Dismiss ... LOWER EDGE 108 px BELOW THE SCREEN". The card's Today holds.

**What changed.** `infowindow` binds the window's `<Map>`: each time `.infotext` itself comes
up, `infowindow_inside` runs once at the next idle moment (the window is then on the screen
and has its size in pixels; no door of the three is changed, and no `update` is added to the
netlister's road). It asks `geom_inside_screen` with no tolerance for the program's own place
(`::infowindow_place0`) and the tolerance of a saved place for one the user left; for a window
taller than the room it asks about the window's foot, so `Dismiss` comes first. Nothing is
raised, nothing takes the keyboard, the size is never set.

**Measured after, in the user's form** (`reh/logs/info_768_after.txt`,
`info_1080_after.txt`): at 1366x768 `n` brings the window to `90x24+0+234`, `Dismiss` "in
view, 58 px above the lower edge"; `Dismiss` clicked: withdrawn, the keyboard on `.drw`; `n`
again: the same place; moved to `+300+60`, dismissed, `n`: `+300+60`. At 1920x1080: `+0+400`
to the pixel, as before. The keyboard is on the Info window while it is up, on both codes.

### Issue 2078, later lines: every read of `tctx::rcode` after a form is safe

`form_rcode()` answers `""` for a variable that is not there. From a grep
(`/usr/bin/grep -c 'form_rcode()' src/editprop.c src/actions.c`): **17 reads changed in
`src/editprop.c`** (two each in the rect, line, wire, arc and polygon forms' returns, three in
`edit_text_property()`, one in `edit_symbol_property()`, three in `edit_property()`, the
`dbg()` line among them) **and 1 in `src/actions.c`** (`attach_labels_to_inst()`: the same
read after the same kind of form; a sibling the brief did not name). No
`tclgetvar("tctx::rcode")` is left in `src/*.c` but the helper's own comment. `tclgetvar()`
is untouched.

**A defect of my first cut, found by my own row and repaired**: the helper first called
`tclgetvar()` and answered `""` for its NULL. xschem lived, and the stand-in's text was
WRITTEN into the instance: `tclgetvar()` reads with `TCL_LEAVE_ERR_MSG`, so `can't read
"tctx::rcode": no such variable` became the interpreter's result, and `edit_symbol_property()`
takes that result for what the editor returned. Row X2078-1 makes its stand-in change
`tctx::retval` and read the instance after: `{lives 1 0 0 0 0 0}`. The helper now reads with
`Tcl_GetVar(interp, "tctx::rcode", TCL_GLOBAL_ONLY)`, which leaves no message. Where the
variable exists both reads answer the same string and neither touches the result.

### Repair pass 1

After the second reading (`/home/analog/gbs15/driver/verify11_X.md`) and the rulings
(`/home/analog/gbs15/R11/rulings11_X1.md`). The clock: read at 14:13:19 MST, 10 December 2026,
at its start. Changed: `src/editprop.c`, `tests/headless/test_key_mark_own_window_2078.tcl`,
the issue papers 2078 and 2155, `doc/claude/TEST_LESSONS.md`, this receipt. `src/xschem.h`,
`src/actions.c`, the Tcl and the two new suites are as the first hand-back left them.

- **R1, built as ruled.** `edit_symbol_property()`: where `tctx::rcode` is not there, what
  the proc answered is dropped and nothing is written (one line; `form_rcode_there()`, static,
  beside `form_rcode()`; `update_symbol()` gives the edit up on a NULL, as it does for an
  empty answer). Kept: the variable there and empty with an answer is written, as before the
  round. Row X2078-1 has the second stand-in (`proc edit_vi_prop {txtlabel} { append
  ::tctx::retval " x2078tok=1" }`) and the kept shape as a third value. Before this pass
  (`logs/r1_before_pass_2078.txt`): `{lives 1 0 0 1 1 1} {lives 0 0 0 0}`, the stand-in's
  text written, an undo step, the edited mark set. Now: `{lives 1 0 0 1 1 1} {lives 0 1 1 1}
  {lives 1}`. (The third value read `0` in that first run for a reason of the row's own: it
  matched the token with a space in front, and the engine puts the token on a line of its
  own; it reads the token by its name now, `probes/p_keep.tcl`, `logs/r1_keep.txt`.)
- **R2 (a), built inside the bound: a helper and its calls.** `form_retval()` (static,
  `src/editprop.c`): `tctx::retval`, `""` where the variable is not there, read with no
  error message. From a grep (`/usr/bin/grep -c 'form_retval()' src/editprop.c`): the reads
  that are compared (`strcmp()`, `sscanf()`) or copied (`my_strdup()`, `my_strdup2()`,
  `subst_token()`: each takes NULL and an empty text alike, or was not reached with a NULL)
  go through it. **Left on `tclgetvar()`, each for a reason**: the five calls that hand the
  text to `set_different_token()` (rect, line, wire, arc, polygon: that function answers
  "nothing changed" for a NULL and would take every token away for an empty text, so the
  read's meaning would change); the two reads of `place_text()` in `src/actions.c` (they test
  the NULL themselves; no line of that file changed in this pass). Row X2078-5 (a fresh
  xschem of its own; stand-ins that unset `tctx::retval`; `xschem edit_prop` and `xschem
  edit_vi_prop` on a selected text, then on the sheet): before this pass each value `{died:
  FATAL: signal 11}` (the first road, the text, ends xschem); now `{lives 1 1 1 1} {lives 1 1
  1 1} {lives 1 1 1} {lives 1 1 1} lives`. Whether the sheet's road alone died before is not
  measured (the child ends at the text).
- **R2 (b), not built, as ruled**: the sentence stands in C-X4 and in issue 2078's Limits.
- **R3, done**: confirm card C-X5 and a line in issue 2155's Limits (eight forms, 53 pixels,
  the reader's figures).
- **R4, done**: O-X1 and issue 2155's Open 3 name issue 1955's Open 1 and `rule 1955`; the
  sentence about the owed queue is corrected under "Decisions that are the user's".
- **R5, done at 1920x1080; at 1366x768 the two pictures do NOT differ.** Look X-1 is the
  look's own case now (`x8` inside `bandgap`, first view) with the sentence about a server
  that reports no frame. Rehearsed in the user's form (the user's start line by
  `reh/start.sh`, without `--norecent` in these four runs; Ctrl-x, Ctrl-2, click, `q` by look
  L's probe; the whole card with `--norecent`, on the copy, is the last line of this
  section) on the Tcl of HEAD
  (`XSCHEM_SHAREDIR` = a `git archive HEAD src` in my folder with a link `xschem` to the
  binary and `../xschem_library`; the log says `screen_frame_drawn there=0`) and on the copy
  (`there=1`), `reh/logs/x8card_{1080,768}_{head,copy}.txt`:

  | screen | the Tcl of HEAD | the copy |
  |---|---|---|
  | 1920x1080 | `539x530+1245+543`, the form's lower edge 13 px BELOW the screen, `OK` `Apply` `Cancel` 9 below | `539x530+1245+472`, 58 px above, the buttons 62 above |
  | 1366x768 | `539x530+691+160`, 58 px above | `539x530+691+160`, 58 px above |

  At 1366x768 `x8` sits 326 pixels too low for the band in the first view (the main window
  of the settings copy is 1040 high), so both codes bring the form in. No device of `bandgap` can show the cure there
  without moving the sheet: from the sheet file and a line fitted through the five click
  points of the earlier rehearsals (off by 13 pixels at most), the highest device of the
  first view sits at canvas line 441, where a form would have to be at most 264 high to land
  in the band, and the smallest Edit Properties is 297. An estimate, not a run. The card
  says in one sentence that the step shows a moved form on a smaller screen. Steps 3 and 4 with `x8` and `x9`: see the last line of this
  section.
- **R6, run**: see the table. `tests/symbol_pin_scope.tcl` runs under the armed launcher
  from `tests/` (`headless/gated_xschem.sh --nogui --pipe -q --nolog --script
  symbol_pin_scope.tcl`): `symbol_pin_scope: ALL PASS`. `tests/property_form/wrap.tcl` (it
  sources `body.tcl`): see the line under the table.
- **R7, done, nothing built**: defect cards D-X1 and D-X2 under `## Cards`.

**After the last change of code and suites** (the build of this pass, `make -C src` rc 0,
`logs/r1_make.txt`; every start behind the guard, `nice -n 15 ionice -c 3`, a private Xvfb;
logs `/home/analog/gbs15/R11/X/logs/r6_*.txt`; all PASS):

| arm | suites and checks |
|---|---|
| display 1920x1080, openbox (`r6_fam_disp.txt`, `r6_side_disp.txt`) | 2155: 17, 2156: 10, 2078: 36; R6's family: `test_prop_form_readonly` 7, `test_pin_rename_propagate`, `test_add_wire_label` 223, `test_perform_action_attach_labels`, `test_dblclick_connected_grow` 186, `test_ask_save_key_pressed_afresh_2035` 23; beside them 1955: 36, 1925: 28, `test_editprop_preserve`, `test_edit_vi_prop_readonly`, `test_copy_form` 78, `test_selflog_output` 90, `test_shape_setprop_log`, `test_perform_action_change_elem_order`, `test_device_limits` 43, `test_selflog_grep_guard` 391, `test_startup_quiz` 706 |
| `--nogui` (`r6_fam_nogui.txt`, `r6_side_nogui.txt`) | 2155: 9, 2156: 1, 2078: 0 (every row says `skip:`, X2078-1 to X2078-5 among them); the family: `test_pin_rename_propagate`, `test_add_wire_label` 234, `test_perform_action_attach_labels`, `test_dblclick_connected_grow` 144, `test_ask_save_key_pressed_afresh_2035` 2, and `test_prop_form_readonly` skips itself (needs Tk); beside them 1955: 18, 1925: 0, `test_edit_vi_prop_readonly`, `test_perform_action_change_elem_order`, `test_device_limits` 31, `test_selflog_grep_guard` 391, `test_startup_quiz` 621; `test_editprop_preserve`, `test_copy_form`, `test_selflog_output`, `test_shape_setprop_log` skip themselves (no Tk) |
| `--logdir` (`r6_logdir.txt`) | 2155: 17, 2156: 10, 2078: 36 |
| display 1366x768, openbox (`r6_768.txt`) | 2155: 17, 2156: 10, 2078: 36 |
| display, `AUDIT_WM=none` (`r6_wmnone.txt`) | 2155: 14 (`skip: D2 D4 D5`), 2156: 10, 2078: 36 |
| after the papers (`r6_fen_nogui.txt`, `r6_fen_disp.txt`) | `test_issue_stamp` 102, `test_home_isolation` 123, `test_no_untitled_litter` 21, `test_registered_banner_1626` 10, on `--nogui` and on the display arm; then `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`, and `check_lists.tcl`: two terminators, no duplicate, the quiz bank complete |

`tests/property_form/wrap.tcl` (it sources `body.tcl`; its verdict goes to its own fixed file
`/tmp/sh_pf_test.log`, which my runs therefore wrote; copies in `logs/`): on a display, started from `src/` as its header says, through the armed
launcher (`logs/r6_pf_disp_copy_log.txt`): 287 `PASS` lines, one `FAIL` (`PF9a tested a
meaningful number of real instances (> 50)`), `DONE`. The code before the round
(`/home/analog/g11o`'s binary and its own files, my launcher; `logs/r6_pf_disp_g11o_log.txt`)
gives the same 287 and the same one `FAIL`: older, not this item's. On `--nogui` it does not
run whole on either code (`ERROR: invalid command name "font"` after 35 `PASS` lines): it
needs Tk.

Not run in this pass: `test_readonly_guard` and `test_apply_properties_readonly` (forbidden
in this copy: D-X1); the full regression; a `:0` run; the user's own screen; the ASE suites
of the first hand-back's list (`test_ase_window`, `test_ase_saved_results_1705`,
`test_ase_simchoice_1395`), `test_netlist_log`, `test_netlist_case_collision`,
`test_fluid_capture_1817` (no line they read changed in this pass; green after the first
hand-back's last change); the reader's probe `c_real.tcl` (the real forms' roads) on the
new build; Look X-1 with `--norecent` on the Tcl of HEAD; Look X-2 again (no line of the
Info window changed).

**The reader's own two probes on the new build** (copies in `probes/`; `logs/r1_c_f1.txt`,
`logs/r1_c_standin.txt`, his log `Xv/logs/c_standin_after.txt` beside it): `c_f1`: after
`xschem edit_vi_prop` with his stand-in the instance reads `name=M2 model=p w=WP l=LLP m=1`,
`modified=0`, the variable still not there. `c_standin`: `U nothres inst` went from `same=0`
(`name=XVNEW`, `mod=1`) to `same=1`; `U unsetrv text` and `U unsetrv sheet` now answer
`same=1` and the probe reaches its `XVC END` (it ended at the text before); `S cancres inst`
is written as before (`same=0`, `name=XVNEW`: kept); the `Eok nothret` rows are as before
(R2 (b)); every other line differs by the count of edits alone, one less after the write
that no longer happens.

**The whole of Look X-1 as typed** (the start line with `--norecent`, 1920x1080, the copy;
`reh/logs/x8full_1080_copy.txt`): `x8` comes up at `539x530+1245+472`, 58 px above the edge;
dragged short it stops at 337 high with `Prev`, `Next`, `OK`, `Apply`, `Cancel` whole;
`Cancel`, then `q` on `x9`: `539x337+1245+472`, where the first form was left and as high,
the buttons in view. No autosave file in the tree after it.

## Rows

How each was seen red: the suites as they stand, run on the code before with
`XSCHEM=/home/analog/g11o/src/xschem tests/headless/run_suites.sh <suite>` from my copy (the
launcher of my copy, the binary and the Tcl of `/home/analog/g11o`).

`tests/headless/test_form_frame_in_view_2155.tcl` (`logs/s2155_disp_before.txt`,
`logs/c2_2155_before.txt`):

| row | red on the code before | |
|---|---|---|
| P1 the look's three forms are moved up | `{+1245+543 +1217+775 +1288+727}` (left) | |
| P2 every place with the frame 1 to 21 past is moved | `{0 {1 1 1 1}}` (none of 21) | |
| P3 the tolerance counts on the frame | `{+1245+545 +1245+546}` | |
| P4 the right edge | `{+1379+100 +1380+100}` | |
| P5 taller than the room keeps its corner | green before (must not change) | |
| P6, P7 where the frame reads as nothing: issue 1955's answers | green before (must not change) | |
| P8 a caller that gives a frame only | green before (must not change) | |
| P9 no display: the usual sizes, no error (`--nogui` arm only) | green before (`logs/z_nogui_before.txt`) | |
| D1 what the display reports as drawn | `{no proc}` | |
| D2 a live form 1, 10, 20 past the room | `{{0 0 0} {0 0 0} {0 0 0}}` | |
| D3 a frame that ends exactly at the edge is not moved | green before (must not change) | |
| D4 Edit Properties by the pointer, 18 past | `{0 0 0}` | |
| D5 the next form of the session | `{0 0 0}` | |
| D6 the form has a smallest size | `{0 0}` | |
| D7 asked 150 high: stops, five buttons whole, fields scroll | `{0 0 0 0 0 0 0 1}` | |
| D8 asked 100 wide | `{0 0 0 0}` | |
| D9 the pin's form asked 40 high | `{0 0 0 0}` (`logs/c2_2155_before.txt`) | |

`tests/headless/test_info_window_in_view_2156.tcl` (`logs/s2156_disp_before.txt`): red before:
I1, I2, I3 (`{1 0 0 1}` each: on the screen, `Dismiss` not in the room), I1b (`{-280}` for
58), I6 (`{{150 30} 0 0}`: the program's place not moved), I9 (`{0 1}`), I7 (`{0 0 1}`).
Green before, must not change: I4, I5 (a place that fits is kept to the pixel), I8 (shown
again, nothing moves). N1 (`--nogui` arm only: the netlister's call raises nothing): green
before.

`tests/headless/test_key_mark_own_window_2078.tcl`, band X2078 (`logs/s2078_disp_before.txt`):
X2078-1 to X2078-4 each `{died: FATAL: signal 11}` on the code before (the fresh xschem's
death is read from its output and named; with `timeout 60` in front a stall would read
`TIMED OUT`); the suite's other 31 rows are green there. On my first cut (see above)
X2078-1 read `{lives 1 0 0 0 0 0}` and X2078-2 to 4 `{lives 1 1 0}` (`logs/s2078_disp_a1.txt`).
Since repair pass 1 row X2078-1 tries the stand-in in both shapes and row X2078-5 is new: see
"Repair pass 1" for what each read before it.

The polls: every wait in the two new suites is `wait_for` or `stable` (a bound, no fixed
sleep as a deadline; the two `after 300` lines stand before a READING of what the display
reports, not before a verdict). No poll of mine keeps a record of what it did, so none can be
overtaken by its own next round. No row reads the session log or the Command window.

## What I ran

One process tree at a time, each start behind `sh /home/analog/gbs15/R11/ok_to_run.sh &&
nice -n 15 ionice -c 3`, `env -u DISPLAY AUDIT_DISPLAY=private`, serial `make`. The verdict
lines are in `/home/analog/gbs15/R11/X/logs/`.

**Builds.** `make -C src` twice (`logs/make1.txt`: every object, `src/xschem.h` changed;
`logs/make2.txt`: `editprop.o` after the repair of my first cut). No warning names
`editprop.c`; the six `discards 'const' qualifier` warnings in `actions.c`, `util.c`,
`save.c` and `token.c` are at lines I did not touch.

**After my last change of the product** (C: 12:22; Tcl: the pin form's line and a comment,
12:40; the suites' own last edits: 2078's band 12:22, the 2156 suite 12:38, the 2155 suite
12:46) **the suites below ran, one batch after the other** (`logs/f_*.txt`, 12:48 to 12:55;
`logs/c2_*.txt`, 12:41 to 12:47):

| arm | suites and checks | verdict |
|---|---|---|
| display, 1920x1080, openbox (`f_disp.txt`) | `test_form_frame_in_view_2155` 17, `test_info_window_in_view_2156` 10, `test_window_opens_inside_screen_1955` 36, `test_key_mark_own_window_2078` 35, `test_ase_form_buttons_in_view_1925` 28, `test_editprop_preserve`, `test_apply_properties_readonly`, `test_edit_vi_prop_readonly`, `test_copy_form` 78, `test_save_as_form`, `test_netlist_log` (its run with `--logdir`), `test_netlist_case_collision` 41, `test_selflog_grep_guard` 391, `test_ase_window` 392 | 14/14 runs passed |
| display, the fences and the text readers (`c2_disp.txt`, after the last product change, before the 2155 suite's last edit) | `test_startup_quiz` 706, `test_issue_stamp` 102, `test_home_isolation` 123, `test_ase_saved_results_1705` 92, `test_registered_banner_1626` 10, `test_fluid_capture_1817`, `test_selflog_output` 90, `test_shape_setprop_log`, `test_device_limits` 43, `test_no_untitled_litter` (and the two new suites and 1955 once more) | 13/13 |
| `--nogui` (`f_nogui.txt`) | 2155: 9 (rows P; `skip: D1 ... D9 every row reads a window on a display`), 2156: 1 (`skip: I1 ... I9 every row reads the Info window on a display`), 2078: 0 (every row says `skip:`, X2078-1 to 4 among them: "no display: the editor's road and the forms need one"), 1955: 18, 1925: 0 (all `skip:`), `test_edit_vi_prop_readonly` (`skip: EVP2`, `EVP5-setup`, `EVP5`: no X), `test_netlist_log`, `test_netlist_case_collision` 40, `test_selflog_grep_guard` 391, `test_ase_window` 72, `test_issue_stamp` 102, `test_home_isolation` 123, `test_startup_quiz` 621, `test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10, `test_fluid_capture_1817`, `test_ase_simchoice_1395` 31, `test_no_untitled_litter` 21 (it and `test_fluid_capture_1817` each print one `skip:` line of their own) | 18/18 passed; `test_editprop_preserve` and `test_copy_form` skip themselves (need Tk) |
| `--logdir` (`f_logdir.txt`) | 2155: 17, 2156: 10, 2078: 35 (and 1955: 36 in `c2_logdir.txt`) | 3/3 (4/4) |
| display, 1366x768, openbox (`f_768.txt`; `c2_768.txt`) | 2155: 17, 2156: 10 (and 1955: 36, 1925: 26 in `c2_768.txt`) | 2/2 (4/4) |
| display, no window manager, `AUDIT_WM=none` (`f_wmnone.txt`; `c2_wmnone.txt`) | 2155: 14 (`skip: D2 D4 D5 the frame's top reads as nothing on this display: there is no band of a title bar's height to open a form in`), 2156: 10 (and 1955: 36) | 2/2 (3/3) |

**The suites that read `src/editprop.c` as text** (from `/usr/bin/grep -rl 'editprop\.c'
tests/`), on the `--nogui` arm, after my last change of the C code (`logs/fam_nogui_1.txt`,
12:37 to 12:40): `test_device_limits` 31 (`skip: FL0 ... FL11`: the form needs Tk; on the
display arm 43), `test_ev_precision_bound_1606` 68, `test_perform_action_change_elem_order`,
`test_resolved_net_templ_fallback_0164` 23, `test_wave_axis_menu` 29, `test_calc_engine` 335,
`test_op_annot` 486: green; `test_selflog_output` and `test_shape_setprop_log` skip
themselves there and are green on the display arm (above). `tests/symbol_pin_scope.tcl` (a
case of the top list that names the file) was NOT run.

**On the code before** (`XSCHEM=/home/analog/g11o/src/xschem`, display arm): the three
suites, for the reds of "Rows" (`logs/c2_2155_before.txt`: 12 FAILED, 5 passed;
`logs/s2155_disp_before.txt` is the run before row D9 was written: 11 FAILED;
`logs/s2156_disp_before.txt`: 7 FAILED, 3 passed; `logs/s2078_disp_before.txt`: 4 FAILED,
31 passed); the two new suites on `--nogui` (`logs/z_nogui_before.txt`: P1 to P4 red, P5 to
P9 green; N1 green); `test_save_as_form` on `--nogui`
(NORESULT there too, finding F2); the two Q1 suites on `--nogui` (finding F5).

**Probes** (`probes/`, each through `tests/headless/gated_xschem.sh` with `timeout 400`):
`p_forms.tcl` on both codes at both sizes (above); `p_short.tcl` (the sibling forms asked
short, before the pin form's line: `logs/p_short_after.txt`); `p_saved.tcl` on both codes
(O-X1, and the reading in full screen); `p_format.tcl` (finding F4).

**The user's form** (`reh/start.sh`, after look L's method: the user's start line through
`sky130A/run.sh` on a scratch copy of the tree's `sky130A` inside a throwaway HOME that is a
copy of look L's settings copy, the Tip of the day on; private Xvfb, openbox): the runs of
the tables above, plus `f1_ro_1080_after` (`x8` with the block left read-only: the form
`Properties (read-only)`, 491x557, 58 above the lower edge; `minsize 491 364`, the red line
counted; asked 150 high: stops at 364, the five buttons drawn).

**The rehearsal of the look cards as typed** (`reh/start2.sh` with `RUNSH=runsh_nr.sh`: the
start line carries `--norecent`; 1366x768 and 1920x1080):

- Look X-1 (`reh/logs/x1card_768_after.txt`, `x1card_1080_after.txt`; the look's script
  clicks the device and presses `q` with the pointer on it; the drag is a size asked for by
  the script): `V5`, `q`: own area 288 to 710 of 768 (600 to 1022 of 1080), 58 above; asked
  360: 360; asked 240 and 150: stops at 337, `Prev`, `Next`, `OK`, `Apply`, `Cancel` drawn;
  `Cancel`; `V2`, `q`: the form at 288 to 625 (600 to 937), where and as high as the first
  was left, the five buttons in view. Step 2's "move the xschem window down" was NOT
  rehearsed: off screen `V5` already stands low enough in the opening view for its form to
  pass the edge.
- Look X-2 (`reh/logs/look2_768_after.txt`, `look2_1080_after.txt`, `look2_768_before.txt`;
  the menu entry invoked by its label, the drag made by the script with `wm geometry`,
  Escape sent with the keyboard on the window): step 2: the window at `+0+234` on 768 (it
  is moved there; `+0+400` on 1080), `Dismiss` in view; step 3: `Dismiss` 226 below the
  screen, Escape: withdrawn, the entry unticked; step 4: the window at `+300+234` (`+300+546`
  on 1080), `Dismiss` 58 above the lower edge. On the code before, step 4 ends with
  `Dismiss` 226 below the screen. After Escape the keyboard is on the Library Manager's
  list on both codes (the window manager's choice; nothing of mine).

## Join

- **`src/startup_quiz_bank.tcl`, one proof line of ANOTHER item's question turned**:
  `form-answer-in-its-own-tab` (issue 2078, topic `Busy windows`) quoted
  `window_form_elsewhere(own_n, strcmp(tclgetvar("tctx::rcode"),"") != 0, "Edit text")` in
  `src/editprop.c`; that line now reads `strcmp(form_rcode(),"")`. The proof quotes the new
  text; the question and its `why` are untouched. Row A15 of `test_startup_quiz` was red on
  it between my change of the read and this turn (`logs/fam_nogui_1.txt`). A port of this
  item needs that proof line with it.
- **`src/property_form.tcl`, W** (`/home/analog/g11w`, uncommitted, read only): W changes
  `slickprop::limits_check`, the `devlim::` procs and a comment that stands AFTER
  `slickprop::edit_form`; I add two procs BEFORE the header comment of `slickprop::edit_form`
  and one line inside it (`catch {slickprop::min_size}`, right before `raise .dialog`). No
  hunk of mine is inside a `devlim::` proc and none meets a hunk of W's. If W's form ever
  gains a LINE after it is built, the smallest size (read once, at the end of `edit_form`)
  does not count it: call `slickprop::min_size` again after the line is in.
- **`src/xschem.h`**: my one line stands right after `window_form_elsewhere()`'s; R
  (`/home/analog/g11r`) and V (`/home/analog/g11v`) add lines elsewhere in the file.
  **`src/actions.c`**: mine is one line in `attach_labels_to_inst()`; V changes
  `remove_symbol()` and `copy_symbol()`.
- **`src/xschem.tcl`**: none of `screen_frame`, `geom_inside_screen`, `infowindow`,
  `schpin::edit_form` was changed by a committed unit of this round (the brief's `git log -L`;
  I did not meet a foreign hunk in them).
- **K** (`/home/analog/g11k`): its uncommitted diff does not name `place_inside_screen`,
  `geom_inside_screen`, `screen_frame` or `screen_room` (grep of `git diff` there, read only).
  ASE-L's windows do not call the shared helper (they have `ase::ui::fit_room`); the helper's
  callers are `set_geom`, `geom_remembered_inside`, `place_inside_screen`,
  `calc::restore_layout_body` and now `infowindow_inside`.
- **`doc/claude/TEST_LESSONS.md`**: one bullet added at the end of section 3 and one at the
  end of section 4. R (`/home/analog/g11r`) and T part 3 (`/home/analog/g11t`) have
  uncommitted changes in that file: if they append at the same two places, both stay.
- **`tests/run_regression.tcl`**: two lines in each list after
  `"headless/test_ase_bus_save_says_it_2129"`, before `"headless/test_no_untitled_litter"`;
  `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11x` after it: `terminators: 2`,
  no duplicates, both lists end at `test_no_untitled_litter`, `quiz: complete=1`.
- **`tests/headless/test_key_mark_own_window_2078.tcl`** is the tenth round's suite (display
  list only): my band is appended after the suite's `catch` block and before `t_finish`,
  rows named `X2078-n`.
- **The quiz**: topic `Forms in view` is new and holds three questions; each proof quotes a
  line of mine alone (`screen_frame_drawn $win`, `slickprop::min_size`, `after idle {catch
  infowindow_inside}`).
- Look cards of other items that name the `Info window` (U's Look U-2 says "close it with
  `Dismiss`"): on a 768 screen the button is now in view; nothing in their words changes.

Since repair pass 1, in `src/editprop.c` only: two static helpers beside `form_rcode()`
(`form_rcode_there()`, `form_retval()`), one line of `edit_symbol_property()` (the answer
dropped where `tctx::rcode` is not there), and the reads of `tctx::retval` in
`edit_rect_property()`, `edit_line_property()`, `edit_wire_property()`,
`edit_arc_property()`, `edit_polygon_property()` (the `my_strdup()` copy of each; the
`set_different_token()` line beside it is untouched), `edit_text_property()`,
`update_symbol()`, `change_elem_order()` and `edit_property()`. An item that adds a read of
`tctx::retval` after a form in that file takes `form_retval()`. `src/xschem.h` and
`src/actions.c` did not change in this pass. In the suite of issue 2078 the band X2078 has a
proc `x_run` and a second child script; the rows are X2078-1 to X2078-5.

## Cards

One list. Nothing here is written to the owed ledger by me; a look or a ruling is cleared by
the user only.

**Look X-1 (issue 2155): Edit Properties opened low on the screen. OWED ON THE USER'S OWN
SCREEN** (the answer card asks for it; off screen it was run on Xvfb with openbox only, where
the place a window reports is its frame's).
1. In a terminal, from the root of the tree:
   `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`.
   Close the Tip of the day with its `Close`.
2. Click the block `x1` and press Ctrl-x (down into `bandgap`, read-only), then Ctrl-2 (Make
   Editable). Do not zoom or move the sheet. Click `x8`, leave the pointer on it, press `q`.
   To see, on a 1920x1080 screen with xschem's window as it starts: `Edit Properties` by the
   pointer, whole, with `OK`, `Apply`, `Cancel` and the form's lower border in view (off
   screen: the form's lower edge 58 pixels above the screen's; before the round the same
   press put it 13 pixels BELOW the screen, the lower edge of `OK`, `Apply` and `Cancel` 9
   below). On your own screen please say which: whole, cut by the screen's edge, or under the
   task bar. If your X server reports a window's own corner and no frame (the reading issue
   1955 has of the Windows X server), the test there is the old one and the form may still
   come up cut by the height of its title bar: this look is what tells. On a smaller screen
   (1366x768) `x8` sits lower in the first view and the form was brought in before the round
   too: the step then shows the place of a moved form, not the cure.
3. Drag the form's lower edge up as far as it goes.
   To see: the list of fields gets shorter and scrolls; the form stops while `Prev`, `Next`,
   `OK`, `Apply` and `Cancel` are still whole (off screen the form of `x8` went from 530 to
   337 pixels high).
4. Press `Cancel`. Click `x9`, press `q`.
   To see: the form comes up where the first one was left and as high as you left it, its
   buttons in view.

**Look X-2 (issue 2156): the `Info window` after it was left low.**
1. The same start line.
2. Menu View > `Show / Hide` > `Show ERC Info window`. The `Info window` comes up at its
   usual place (near the left edge, below the middle).
3. Drag it down by its title bar until its `Dismiss` button is below the lower edge of the
   screen. Click into the window and press Escape: it goes away.
4. View > `Show / Hide` > `Show ERC Info window` again.
   To see: the window comes up moved up, `Dismiss` whole and above the task bar (before the
   round it came up where you left it, the button below the screen).

How the two looks were rehearsed as typed is in "What I ran" and in "Repair pass 1".

**Confirm C-X1 (built): the form `q` opens on a pin has a smallest size too.** The card
names Edit Properties. The pin's form comes through the same door (`slickprop::edit_form`
hands a pin to `schpin::edit_form`) and lost its three buttons the same way (measured:
`logs/p_short_after.txt` before the line, `minsize {1 1}`, asked 60 high: `OK:0 Apply:0
Cancel:0`). One line. The alternative: take the line out; `q` on a pin then has a form that
can be dragged over its buttons.

**Confirm C-X2 (built): two rows of fields stay at the smallest size** (66 pixels;
`slickprop::min_fields`). A figure had to be chosen to build. The alternatives: one row, or
none (the form stops at its buttons).

**Confirm C-X3 (built): the Info window's tolerance**: none for the program's own place, the
tolerance of a saved place (16 pixels) for a place the user left the window at. It is issue
1955's rule for forms, carried over. The alternative: none at all.

**Confirm C-X4 (built): a variable `tctx::rcode` that is not there reads as a form given up**
(nothing is written), in `attach_labels_to_inst()` too, and on the instance's editor road,
where the engine takes what the proc ANSWERED: with the variable not there that answer is
dropped (`edit_symbol_property()`). The text beside it, `tctx::retval`, is read the same way
where it is compared or copied (`form_retval()`). The safe read cures the session that has
shown no form; a later session reads the last form's answer (where the last form was
confirmed the variable still holds `ok`, and a stand-in that sets nothing but the text is
written at the sheet, the wire and the text: before the round and now). The brief's words;
the alternative has none that is safe.

**Confirm C-X5 (follows from the card's cure; built): eight forms opened low that were whole
in view now come up 53 pixels higher.** The question (`alert_`), the sheet's own properties,
the wire's form, the text form, Search, attach labels, `save file?` and the one-line
question, opened by the pointer with their frame's lower edge 1 to 21 pixels past the
screen: openbox itself lifted them before and they stood whole, own lower edge 5 pixels above
the screen's (763 of 768, 1075 of 1080); now the rule moves them first and they stand 58
above (710 of 768, 1022 of 1080). At the right edge, frame 1 past: 6 to 7 pixels further
left. Nothing is out of view on either code; only Edit Properties and the pin's form were
cut before, which is the card (the second reader's `Xv/probes/p_place.tcl`,
`Xv/logs/d_place_768_openbox.txt`, `d_place_1920x1080_openbox.txt`). The alternative: count
the frame for Edit Properties and the pin's form only (the one test is then two).

**Open O-X1 (built as the card's words say, "the one test"): a SAVED or remembered place is
tested with its frame as well. It is ONE question with issue 1955's Open 1 (how far past an
edge a place may stand) and the open owed ruling `rule 1955`** ("16 px tolerance, the
margins, a saved place near an edge is used"): this item changes what that tolerance is
measured on, the frame where one is read. Under a window manager that draws a frame, a main
window, a Waveform Viewer or the Calculator saved with its frame 17 pixels or more past the
lower edge (own area inside, or within the tolerance), and a form left there earlier in the
session (the file dialog, the simulation configuration, the graph dialog, the Tcl command
window, the hierarchy traversal, Edit Properties), is now brought inside when its place is
given back; before, it stayed until the own height at the frame's place passed the edge by
more than 16. Measured on the main window under openbox (`probes/p_saved.tcl`,
`logs/p_saved_{before,after}.txt`): a saved place with the frame 17, 30 and 60 past the
lower edge is answered moved (`900x600+100+372`), where the code before answered each as
saved; 16 past and less is answered as saved by both. The second reader's measures: such a
place moves by 74 pixels or more, once (the session keeps the new place; a saved entry of the
main window is moved by the same amount at every start, never back and forth). Nobody asked
for this by name; it follows from one shared test. On a display that reports the own area
(the reading issue 1955 has of the user's own X server) nothing changes. Recommendation:
keep (one test, one meaning of "inside"). The alternative: count the frame only where the
tolerance is 0 (a place the program chose), about three lines.

**Open O-X2 (built): the Info window taller than the screen puts `Dismiss` first** and its
title bar past the upper edge (the brief's words: "the button in view first"). It can be
closed and made lower by its lower edge, not dragged by its title bar. Recommendation: keep.
The alternative: make the window lower (issue 1955 never changes a size).

**Defect D-X1 (older, LOW; nothing built): three suites leave an autosave file beside a
cell of the tree.** `test_apply_properties_readonly` (both arms), `test_readonly_guard` and
`test_edit_vi_prop_readonly` (the display arm; on `--nogui` it leaves nothing) load
`xschem_library/examples/Q1.sch` and edit with the autosave on; each run leaves
`xschem_library/examples/Q1~.sch` (the `.gitignore` hides it from `git status`; a later
xschem that opens `Q1.sch` in that tree may offer it). None of the three is a case of
`tests/run_regression.tcl`, so the full regression does not leave it; a run by hand or an
audit does. Steps: `tests/headless/run_suites.sh test_edit_vi_prop_readonly`, then `ls
xschem_library/examples/Q1~.sch` (`logs/r7_q1_disp.txt`; `test_apply_properties_readonly`
on the code before the round too; the second reader met it with `test_readonly_guard`). The
cure: one line in each suite (`set ::autosave_backup 0` before the load).

**Defect D-X2 (older, LOW; nothing built): at 1024x600 two forms are taller than the
screen.** Edit Properties of a symbol with 30 attributes is 691 high (the field area's cap
of 460) and comes up at `+281+0` with its frame's foot at 712 of 600: its buttons, at its
foot, are 112 below the screen. The sheet's own properties ask 749 (frame's foot at 770: 170
below a 600 screen and 2 below a 768 one); that form has its buttons at its top, in view.
The smallest size of Edit Properties (297, with its frame 318) fits 600. Steps: the second
reader's `Xv/probes/p_min.tcl` on `AUDIT_SCREEN=1024x600x24` with openbox
(`Xv/logs/p_min_1024x600_openbox_after.txt`). Recommended: build (the field area's cap
follows the screen's height). Not asked of this item: the card names 1920x1080 and 1366x768,
where the form fits.

## Decisions that are the user's

The cards are the list under `## Cards` (confirm C-X1 to C-X5, open O-X1 and O-X2).

Searched first (COMMON point 76): `/usr/bin/grep -rln -i` under `doc/claude/issues` for `info
window`, `infowindow`, `minsize`, `smallest size`, `dragged short`; the marks `THE RULING IS
STILL THE USER'S` and `for me` meet none of the hits. `bash tests/headless/owed.sh show` (read
only) holds `rule 2078` (the tenth round's two open points of issue 2078, not this read) and
**`rule 1955`** (windows and forms open inside the screen: the 16 pixels of tolerance, the
margins, a saved place near an edge is used): O-X1 stands on that ground and names it. My
first receipt said the queue held nothing on a form's place; that was wrong (the second
reader's F3). Nothing in the queue is on a smallest size or the Info window. Issue 0006
(resolved, June) built `dialog_minsize_floor` for the legacy dialogs and called the slick
form "unaffected"; the pin's form now uses that floor.

What changed that nobody asked for, beside the cards: a form whose own area ended exactly at
the screen's edge (only its 1-pixel lower border past it) is now moved up by 58 like every
form that passes the edge; the eight forms of C-X5.

## Neighbouring states tried (COMMON 10, 32, 39, 43)

- 1920x1080 and 1366x768, openbox, the Tip of the day on (it comes up and is closed with its
  `Close` in every rehearsal run): above.
- No window manager (`AUDIT_WM=none`): see "What I ran" (the frame reads as nothing; the rows
  about the band say `skip:`).
- A block one level down, made editable (`x8` in `bandgap`), and left read-only (`RO=1`: the
  form `Properties (read-only)` with its red line; the smallest size is read after that line
  is in): see "What I ran".
- As the session goes (the remembered place): `f1_ses_1080_after`.
- A second tab, a second ASE-L session window, a campaign under way, a run directory that
  cannot be written, the autosave off: not on this item's road (it writes nothing, waits for
  nothing, marks no window busy and puts no sentence up). Not tried.
- No display: `geom_inside_screen` answers before any of the new lines (its `screen_room`
  fails first); `infowindow` returns before the window is made; `slickprop::min_size` is
  called only from the form. Rows P9 and N1 on the `--nogui` arm.
- An older file read as it was (COMMON 11, 67): the `geometry` file is read as before and
  never rewritten by this; rows U1 and U2 of issue 1955's suite (the user's own saved places,
  read only) are green on the display arm.
- Something in hand, undo, the session log (COMMON 29, 61, 63): this item pushes no undo
  step, writes or reads no sheet and logs no line; rows X2078-1 to 4 read the undo position
  and the edited mark after each road and find them as before.

## Time and memory (COMMON 72)

`geom_inside_screen` asks the display five more things per call (`screen_frame_read`);
`slickprop::edit_form` runs one more `update idletasks` and one `wm minsize`; the Info window
is looked at once per showing. Not timed: nothing here grows with a design's size.

## About my own runs

- **My first cut of the safe read was a defect** (it lived and wrote the stand-in's text
  into the instance): found by row X2078-1, repaired before anything else was built on it;
  described under "Issue 2078, later lines".
- **Two rows of my first 2155 suite were red on my own code** (D2, D3): my helper built its
  form withdrawn, laid it out and only then gave it a place, and Tk showed it at `+0+0`
  (finding F4; `logs/s2155_disp_a1.txt`, `logs/p_format.txt`). The helper was turned; the
  product was right.
- **Row A15 of `test_startup_quiz` was red once** on the `--nogui` arm
  (`logs/fam_nogui_1.txt`): a proof of the tenth round quoted the read I replaced. Turned
  (`## Join`), green after (`logs/c2_nogui_quiz.txt` and the last runs).
- **My first probe of the forms' places read the title bar wrong** (it took the menu's list
  for the menu bar and placed its "edge" rows 29 pixels off): its two logs are deleted, the
  probe was turned to read the frame on a plain window, and run again at both sizes.
- **`xschem_library/examples/Q1~.sch` appeared in my copy** during my first `--nogui` batch
  (finding F5: a suite of the family leaves it, on the code before too). Removed; the suite
  was left out of my last `--nogui` run.
- **One command of mine read where it should not have**: a grep for the guard's wait line
  over this session's whole task-output folder (`tasks/*.output`) instead of my own task
  files. It printed the start of another agent's task output of this same session; nothing
  was written, nothing of it was used.
- No run of mine timed out or stood at a dialog; nothing was signalled (`kill`, `pkill` and
  `killall` were never run); `/home/analog/g11o` was only run and read (`git status --short`
  there: nothing); every rehearsal's throwaway HOME (a copy of look L's settings copy, with a
  scratch copy of the tree's `sky130A` in it) was removed by its own start script, and no
  autosave file was left in the tree by a rehearsal (`autosave files in the TREE: []` in
  every `done` line but the one that found F5's file).
- **The guard `ok_to_run.sh` never waited** (no HOLD; its wait line appears in none of my
  commands' outputs, in none of my four background tasks' outputs and not in
  `logs/final_waits.txt`); the load read 8 to 11 at the starts I looked at.
- **Time**: started 12:03:01; the product's last change 12:40; the last runs ended 12:58:38
  (`test_issue_stamp` once more on `--nogui`, after the last edit of an issue file: 102
  checks) and 12:59:02 (the two new suites on the code before, `--nogui`); the papers closed at 12:59:19 (all by `date`, MST). Under the limit of 110
  minutes.

- **Repair pass 1.** `tests/symbol_pin_scope.tcl` left a folder `symbol_pin_scope_work/` at
  the root of my copy (its own scratch, `./symbol_pin_scope_work` of where it is started);
  I removed it. `tests/property_form/wrap.tcl` writes its verdict to the fixed file
  `/tmp/sh_pf_test.log`: my runs wrote that file (outside my two folders; it is the suite's
  only way to answer). After the display batch of this pass `xschem_library/examples/Q1~.sch`
  was in my copy again (14:28:39) though neither forbidden suite was run: `test_edit_vi_prop_readonly` leaves it too, on the display arm only (run alone to tell,
  `logs/r7_q1_disp.txt`; on `--nogui` it leaves nothing, which is all the first hand-back
  had measured). I removed
  it. A `git archive HEAD src` of my copy stood in my folder for the rehearsal of Look X-1
  (`/home/analog/gbs15/R11/X/pre`); removed at the end. Two background batches of mine, one
  after the other, never two at once; no `kill`; the guard never made me wait.

## Gaps I know of

- **The user's own X server and window manager are not measured** (Look X-1 is owed there;
  the answer card asks for it). Off screen everything was read on Xvfb with openbox, where a
  window's place is its frame's, and with no window manager, where the frame reads as
  nothing. If the user's server reports the own area, issue 2155's first part changes nothing
  there, and what could hide the buttons is the task bar (the card's second cure, not built).
- **A drag by hand was not driven.** The smallest size is read back (`wm minsize`) and a size
  asked for by the program is held to it by Tk; a drag is stopped by the window manager from
  the hint Tk sets. The look cards' drags were made by the script (`wm geometry`).
- **Neither suite was run on `:0`** (Xwayland; CLAUDE.md asks for one run of a GUI feature's
  suite there): the round forbids every display but the private one. A `suite` debt for the
  driver to record for `test_form_frame_in_view_2155` and `test_info_window_in_view_2156`.
- A window manager other than openbox; a second monitor. With the main window in full screen
  the frame reads as nothing (measured: `logs/p_saved_after.txt`, its last line), so the
  band is back for a form by the pointer there; a form was not opened in full screen (issue
  2155's Limits).
- The start's own line for an Info window that was left shown (`show_infowindow` set in the
  settings) was driven as row I3 does it (the same `wm deiconify`), not from a start line.
  Step 2 of Look X-1 ("move the xschem window down") was not rehearsed (see "What I ran").
- The questions (`alert_`) have no smallest size (finding F3); the text editor form, the
  "unsaved changes" question, the search and attach-labels forms and a one-line question were
  not measured for one.
- The smallest size of Edit Properties is read once, when the form is built: not after `Prev`
  or `Next`, and not after a line another item may add to the form later (`## Join`, W).
- The full regression was not run (the driver's). The suites that read `src/editprop.c` as
  text were run on the `--nogui` arm only, and two of them and three of the family skip
  themselves there (see "What I ran").

## Findings

### F1 LOW, older, the engine (met on my own road and cured there only): `tclgetvar()` of a variable that is not there leaves an error message as the interpreter's result

`tclgetvar()` (`src/scheduler.c`) reads with `TCL_LEAVE_ERR_MSG`. Code that calls it for a
variable that may not exist and reads `tclresult()` afterwards takes `can't read "<name>": no
such variable` for the value it expected. On the editor's road that wrote a stand-in's text
into an instance (my first cut; `logs/s2078_disp_a1.txt`, row X2078-1 `{lives 1 0 0 0 0 0}`).
Cured for `tctx::rcode` by `form_rcode()`. Not searched: the other places where a
`tclgetvar()` stands between a `tcleval()` and the `tclresult()` that reads its answer. A
grep of `src/*.c` for those is an item of its own (not built: beside my item).

### F2 LOW, older: `test_save_as_form` reports nothing on the `--nogui` arm

`NORESULT | test_save_as_form (exit 0 -- binary never reported)` on my copy and on the code
before (`logs/fam_nogui_1.txt`, `logs/c2_nogui_saveas_before.txt`). It is not in
`tests/run_regression.tcl`, so it gates nothing; on the display arm it passes.

### F3 LOW, older, a sibling not cured: a question (`alert_`) has no smallest size

`logs/p_short_after.txt`: `question natural 379x84 minsize {1 1} ... asked short -> 379x60 ;
buttons whole: Yes:0 No:0`. The cure would be one line in `alert_`
(`catch {dialog_minsize_floor .alert}` after its `place_inside_screen`), a proc item B of
this round changed; not built here: the card names Edit Properties, and nobody drags a
question short. For the join or a card.

### F4 LOW, Tk, in a test helper only: a toplevel withdrawn and laid out before it is given a place comes up at `+0+0`

`logs/p_format.txt` (lines P1 to P5). Met in the first cut of my suite's `form_at`, which now
builds the form, gives it its place and hands it to the rule. The product's
`place_inside_screen` tells a hidden form its place again before it shows it.

### F5 LOW, older, a suite of the family: `test_apply_properties_readonly` leaves an autosave file beside a cell OF THE TREE

It loads `xschem_library/examples/Q1.sch`, edits it in memory with the autosave on, and
leaves `xschem_library/examples/Q1~.sch` behind, on the `--nogui` arm and on the display arm
(git ignores `*~.sch`, so `git status` does not show it; the rehearsal's own check for
autosave files in the tree did). The same on the code before:
`logs/q1_before_test_apply_properties_readonly.txt` and `logs/q1_after_...` (each run alone
on `--nogui`, the folder listed after each: `Q1~.sch` after both;
`test_edit_vi_prop_readonly` leaves nothing); after my last display batch:
`logs/f_litter_disp.txt`. The suite is not registered, so `test_no_untitled_litter` never
sees it. Not cured (beside my item; the cure is one line at the suite's top,
`set ::autosave_backup 0`). I removed the file after each of my runs and left the suite out
of my last `--nogui` run; my copy holds no such file at hand-back.
**Corrected in repair pass 1**: "`test_edit_vi_prop_readonly` leaves nothing" holds for
`--nogui` only. On the display arm that suite leaves the file as well (run alone,
`logs/r7_q1_disp.txt`); my display batch above ran both suites, so its file told nothing
about which. The card is D-X1.

## What the driver must decide

1. **O-X1**: a saved or remembered place is now tested with its frame too (one shared test).
   Keep (my recommendation) or narrow to places the program chose (about three lines).
2. **The look on the user's own screen is owed** (Look X-1; the card asks for it) and a `:0`
   run of the two new suites: both are debts for the driver to record (`owed.sh add look`,
   `owed.sh add suite`); I did not write the ledger.
3. **F3**: a smallest size for the questions (`alert_`, one line in a proc of item B): build
   at the join, card it, or leave it.
4. **F1**: a sweep of `tclgetvar()` before `tclresult()` in `src/*.c` as an item of its own;
   **F5**: one line in `test_apply_properties_readonly` (it leaves `Q1~.sch` in the tree).
5. **C-X1**: the pin's form was given a smallest size beyond the form the card names
   (a confirm card; one line to take out if the answer is no).

Since repair pass 1:

6. **Look X-1 shows the cure on a 1920x1080 screen only** (R5): at 1366x768 the card's case
   gives the same picture on both codes, and the card says so. If a look at the small size is
   wanted, it needs a device that sits in the band there; I found none in the first view.
7. **O-X1 is one question with issue 1955's Open 1 and `rule 1955`** (R4): the page should
   show them as one card.
8. **D-X1** names three suites that leave `Q1~.sch` (the third, `test_edit_vi_prop_readonly`
   on the display arm, was found in this pass: it stood in my own list of suites); **D-X2**
   is the 1024x600 defect. Both are older; nothing is built for either. **A copy that runs
   any of the three wants `rm xschem_library/examples/Q1~.sch` after it.**
9. The debts of point 2 stand (the look on the user's own screen; a `:0` run of the suites):
   I did not write the ledger.

## `git status --short`

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/issues/1955-a-window-or-form-that-would-open-off-the-screen-is-brought-inside-it.md
 M doc/claude/issues/2078-the-busy-mark-of-a-key-is-taken-off-the-window-that-got-it.md
 M src/actions.c
 M src/editprop.c
 M src/property_form.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_key_mark_own_window_2078.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2155-the-frame-counts-in-the-test-that-keeps-a-form-inside-the-screen-and-edit-properties-has-a-smallest-size.md
?? doc/claude/issues/2156-the-info-window-is-kept-inside-the-screen-when-it-comes-up.md
?? doc/claude/left_1915_batch/receipts/R11-X-fix.md
?? tests/headless/test_form_frame_in_view_2155.tcl
?? tests/headless/test_info_window_in_view_2156.tcl
```

Not shown by git (ignored): nothing of mine; `xschem_library/examples/Q1~.sch` (finding F5,
card D-X1) is removed. Nothing is committed. The same 16 lines after repair pass 1 (no new
file; `src/actions.c` and `src/xschem.h` did not change in it).
