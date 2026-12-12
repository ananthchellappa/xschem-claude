# R12-T: Edit Properties: a word typed as a count leaves each device its own count; `All Selected` says what was not written and keeps a typed value; the form keeps its foot after `Prev` and `Next`; the field area follows the screen's height (issues 2201, 2202, 2203, 2226)

Item T of the second batch of the twelfth round, builder's receipt. Copy `/home/analog/g13t` (a
linked worktree at the merge copy's head `e167d3484`); the code before, read only:
`/home/analog/g13eb` (only its binary was started, through my copy's launchers with
`XSCHEM=/home/analog/g13eb/src/xschem`, with my suite and probe files). Probes, logs and the
rehearsal: `/home/analog/gbs15/R13/T/` (`probes/`, `logs/`, `reh/`). Started 05:21:42 on
2026-12-12 (MST, by `date`), limit 07:11:42; the end time is in `## Last figures`. The guard
never waited (0 s: no `ok_to_run: waited` line in any log). All four issue numbers are used.
Nothing is committed.

**After the second reading the item was repaired: `## Repair pass`, at the end, is read
last, and where it differs from a section above it, it holds** (the third door of issue
2226 is out, the form stays after an `OK` that left devices out, a press on another device
fits the form too, `Cancel`'s restore is in the session log). Procs and functions of the
pass: changed `slickprop::do_apply`, `slickprop::maybe_apply_then`, `slickprop::ok`,
`slickprop::nav`, `slickprop::on_selection_changed`, `slickprop::restore_selection`,
`slickprop::unwritten_say`, `scope_targets()` (`src/editprop.c`); added
`slickprop::unwritten_down`, `slickprop::unkept_say`, `slickprop::unkept_line`.

**Procs and C functions changed or added, by full name**

- added: `devlim_clamp_own()` (`src/editprop.c`, static: the body `devlim_clamp()` had, with
  one more word; `devlim_clamp()` now calls it with the old text twice, so `xschem setprop
  instance` in `scheduler()` is as it was and no call crosses a C file).
- changed: `apply_symbol_prop()` (`src/editprop.c`: it notes each device's own text before the
  write and hands it on).
- changed: `devlim::corrections`, `devlim::clamp_edit` (`src/property_form.tcl`: an optional
  seventh word, `args`; a caller with six words is as it was).
- added: `slickprop::scope_written`, `slickprop::unwritten_say`, `slickprop::left_out_say`
  (issue 2226); `slickprop::fit_height`, `slickprop::fit_again` (issue 2202);
  `slickprop::fields_cap`, `slickprop::fields_room` (issue 2203).
- changed: `slickprop::do_apply` (the two notes of a press, the stop before anything is
  written, the sentence after the write), `slickprop::apply_now` (the form's line after an
  Apply), `slickprop::maybe_apply_then` (its `yes` arm), `slickprop::nav`,
  `slickprop::on_identity_changed` (two lines each), `slickprop::edit_form` (one line: the
  field area's height).
- changed: `alert_` (`src/xschem.tcl`: one line, `dialog_minsize_floor .alert`).
- not touched: `slickprop::log_apply` and the branch `apply_properties` of `scheduler()`
  (RC's), `ask_save` (RA's; see F3), `slickprop::limits_check`, `slickprop::limits_line`,
  `slickprop::limits_min`, `slickprop::min_size`, `slickprop::load_pos`,
  `slickprop::after_apply`, `slickprop::refind`, `slickprop::adopt_selection`,
  `place_inside_screen`,
  `geom_inside_screen`, `devlim::not_taken`, `devlim::fingers`, `devlim::drc_group`.
  (`slickprop::ok`, `slickprop::on_selection_changed` and `slickprop::restore_selection`
  stood in this list after the first pass; the repair pass changed all three.)

## Cards

(After the second reading these cards moved: T-3 is built, T-5 is taken out, T-6 is `stay`,
and three open cards and a look card were added. The list that holds now is in
`## Repair pass`.)

- CONFIRM T-1 (issue 2201, Open 1): a device whose own count was above the ceiling ends at
  the ceiling when a word is typed for several devices. Alternative: left at its old count.
- CONFIRM T-2 (issue 2202, Open 1): "the edge" is the upper edge of the band kept for a task
  bar (48 pixels above the screen's foot). Alternative: the screen's own foot (the card's
  measured case then does not move). See `## Decisions that are the user's`, 2.
- OPEN T-3 (issue 2202, Open 2): a click on another device with more rows still grows
  downwards. Options `build` (one line; recommended) or `leave`.
- OPEN T-4 (issue 2203, Open 1): no band for a task bar under a form that fills the screen.
  Options: `leave` (built; the two screens the card named are exactly as they were) or
  `band` (48 pixels kept; 41 pixels less of the fields at 1366x768).
- CONFIRM T-5 (issue 2226, Open 1): `Yes` at `Apply your changes ... before switching?` with
  nothing to write to keeps the form where it is, as `Cancel` does. Alternative: go over to
  the clicked device and say the value was given up.
- OPEN T-6 (issue 2226, Open 2): after `OK` over devices of two cells the form closes and
  the sentence is in the Command window and in the status line, which in the copy of the
  user's settings lies under the screen's edge at 1366x768 and 1920x1080 (the rehearsal).
  Options `leave` (built; recommended) or `stay` (the form stays with the sentence in its
  line; a second `OK` closes).

## What is built

### Issue 2201 (card P 2201, `build`)

Measured first on `/home/analog/g13eb` (`logs/today_eb_768.log`): five sky130 resistors with
counts 2, 3, 5000, 7, 1000, `All Selected`, `abc`, `OK`: `ns 2 2 2 2 2`, five warnings each
`ns set to 2`; the card's Today holds. Cause and cure: issue 2201's file. After
(`logs/today_t_768.log`): `ns 2 3 1000 7 1000`, each warning with its own count; `u` gives
`2 3 5000 7 1000`.

### Issue 2226 (card N21, `build`)

Measured first on `/home/analog/g13eb`: (1) `L 3 3 value 1k 2k`, told nothing, the form
closed; (2) `OK`: nothing written, the form closed, nothing said; `Apply`: nothing written
and the field back at the old value, nothing said. Both of the card's doors hold, and the
Apply variant is the same door. After: the sentences of issue 2226's file; the form stays at
(2) with the typed value at `OK` and `Apply`. What `All Selected` would write is asked of
the engine (`xschem highlight_scope selected <id>`, which answers the list the outline is
drawn by), not worked out a second time in Tcl.

### Issue 2202 (card P 2202, `replace`)

Measured first on `/home/analog/g13eb` at 1366x768, the pointer at 650: opened on the plain
resistor the form's foot is at 711; after `Prev` onto the sky130 resistor 751 (`OK`'s at
746), the smallest size still `539 297`. The card's Today holds to the pixel. **The card's
cure as worded ("read the smallest size again and bring the form inside again. Two lines.")
does not move the form in that case, measured:** `place_inside_screen` leaves a form that is
inside the screen where it is (751 is inside 768), and the placing rule puts a form 48 clear
of the foot while a device gains 40, so a form placed by the pointer never passes the
screen's own foot at `Prev`. What is built instead is the card's own sentence ("the form
moves up by what it gained when its foot would pass the edge") with the edge read as the
band's (confirm card T-2). It is a helper of the form (`slickprop::fit_again`), not
`place_inside_screen`: that rule also judges the x axis and would pull a form the user put
half past a side edge back inside at every `Prev` (measured within 1.5 s of the form's
appearance, where the older watch still runs: x from 1116 to 819).

After (`logs/p2202_t_768.log`): foot 711 before and after, y 311 to 271, smallest size
`539 337`; back: `539 297`, y stays 271; master changed: the same; opened high: grows down;
half past the right edge: x stays 1116; dragged to 297, then `Prev`: 337, the five buttons
whole.

### Issue 2203 (card P 2203, `build`)

Measured first on `/home/analog/g13eb` at 1024x600: the form of the fixture's symbol with 30
attributes is 731 high (Library, Cell and View; the card's 691 is the form with the one
Symbol row), its foot at 752 of 600, `OK`'s at 747, not on the screen. Measured too what the
built rule of issue 2167 already does there ("a form the screen cannot hold gives the room
from its field area"): it acts when a line is put up, not when the form opens; nothing
bounded the area at the opening. After (`logs/p2203_t_1024x600.log`, `..._1366x768.log`,
`..._1920x1080.log`): 600: area 308, form 579, foot 600, `OK`'s 595, five buttons whole and
on the screen with the pointer high, in the middle and low, the last field in view after a
scroll; 768 and 1080: area 460, as before.

The question box: measured on `/home/analog/g13eb`: `alert_` (Yes, No) natural 379x84,
smallest size `1 1`, asked to be 60 high it is 60 and both buttons are cut; the word with
`OK` the same. `ask_save` (`save file?`) already stops at 360x110 with its buttons whole
(issues 2096 and earlier): the brief's "your one line there" has nothing to do there, and
the one line is in `alert_`, which is the box the card and issue 2155's Limit name.

## Rows, and how each was seen red

Red runs: my suite files run by `/home/analog/g13eb/src/xschem` through my copy's
`run_suites.sh` (`logs/s2201_eb_nogui.log`, `s2201_eb_logdir.log`, `s2202_eb_disp.log`,
`s2203_eb_disp.log`, `s2226_eb_logdir.log`).

| suite | red on the code before | green there (what must stay as it was) |
|---|---|---|
| `test_count_word_own_count_2201` | T2201-Z1, Z3, Z4 (`2 2 2 2 2`), F1, F2, L1 | Z2, Z5, Z6, Z7, F3 |
| `test_form_after_prev_next_2202` | T2202-N1, P1 (foot +40, y the same, smallest size -40), P2, P3, P5, P6, P7, P9 (`{60 40 1}` where `{60 0 1}`: a form at the room's top went 40 past its foot) | P4, P8, P10 |
| `test_field_area_follows_screen_2203` | T2203-N1, S1 (foot out, five buttons out), S3, S4 (460 where 66), A1; S2 is red there only because `slickprop::fields_cap` is not a proc yet (its values, 460 and the five buttons, are the same before and after) | A2 |
| `test_all_selected_says_2226` | T2226-N1, A1, A2, A3, B1, B2, B3 | B4, L1, L2 (nothing was written before either) |

Row T2226-B3 on the code before: `{1 {1k 2k 3k 1p 2p} 1 C1 1p {} C1}`: the form went over
to the capacitor, the typed value gone, nothing said.

The row P9 and P10 of 2202 and the last cut of `slickprop::fields_room` came after the
first red runs: both suites were run again by the code before at 06:22
(`logs/E3_test_form_after_prev_next_2202_disp.log`: 8 red, 3 green;
`logs/E3_test_field_area_follows_screen_2203_disp.log`: 6 red, 1 green).

### Runs on my build, AFTER the last edit of a source file (06:17 to 06:26; `logs/set_E1.txt` to `set_E5.txt`)

| suite | `--nogui` | display (openbox) | `--logdir` |
|---|---|---|---|
| `test_count_word_own_count_2201` | PASS 7 (1 `skip:` line: the form's rows) | PASS 10 (skip: L1) | PASS 11 |
| `test_form_after_prev_next_2202` | PASS 1 (1 `skip:` line) | PASS 11 | PASS 11 |
| `test_field_area_follows_screen_2203` | PASS 1 (1 `skip:` line) | PASS 7 | PASS 7 |
| `test_all_selected_says_2226` | PASS 1 (1 `skip:` line) | PASS 8 (skips: L1, L2) | PASS 10 |
| RC's `test_replayed_form_line_finds_by_name_2228` | PASS 43 | PASS 54 | PASS 58 |
| RC's `test_replayed_form_line_keeps_cell_2168` | PASS 20 | PASS 31 | PASS 33 |

The same hour, after the last edit: display: `test_limits_line_in_form_2167` 36,
`test_form_frame_in_view_2155` 17, `test_window_opens_inside_screen_1955` 36,
`test_form_stays_other_tab_2165` 37, `test_second_door_form_up_2166` 33,
`test_count_ceiling_2153` 53, `test_startup_quiz` 796; `--nogui`: `test_startup_quiz` 711,
`test_issue_stamp` 102, `test_no_untitled_litter` 21, `test_registered_banner_1626` 10,
`test_home_isolation` 123, `test_limits_line_in_form_2167` 7, `test_count_ceiling_2153` 49:
all PASS. With no window manager (`AUDIT_WM=none`, display): 2203 PASS 7, 2202 PASS 11.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `make -C src -q`: 0
(the binary is the one built from the C as it stands).

### Runs BEFORE the last edit (the edit: the kept title bar in `slickprop::fields_room`, 06:14, a path a display with a drawn frame does not take)

- Family, three arms (05:55 to 06:10, `logs/set_A.txt`, `set_D.txt`): 2167 7 / 36 / 38; 2165
  0 with 37 skips / 37 / 37; 2166 1 / 33 / 33; 2155 9 / 17 / 17; 2153 49 / 53 / 53: all PASS.
- Neighbours, `--nogui` and display (`logs/set_B.txt`), all PASS, the display-only ones a
  SKIP on `--nogui`: `test_count_correction_said_2154` 17 / 30, `test_device_limits` 31 / 43,
  `test_sky130_res_series` 23 / 34, `test_sky130_geometry_guards`,
  `test_sky130_geometry_cleanup`, `test_prop_form_name_scope_1789`, `test_prop_form_readonly`,
  `test_instance_refusal`, `test_window_opens_inside_screen_1955` 18 / 36,
  `test_export_view_and_selection_2004` 30 / 73,
  `test_door_refuses_while_form_holds_typed_2170` 3 / 16, `test_key_mark_own_window_2078`
  0 / 36, `test_prop_form_field_width_0170`, `test_cadence_q_scope`, `test_editprop_preserve`,
  `test_more_sentences_in_status_line_1988`, `test_vpwl` 13 / 21, `test_vpulse` 6 / 11,
  `test_isources` 9 / 14.
- Fences, `--nogui` (`logs/set_C.txt`): `test_ase_saved_results_1705` 79,
  `test_selflog_grep_guard` 392, `test_ase_simchoice_1395` 31, `test_fluid_capture_1817`:
  PASS.
- No window manager (`logs/set_W.txt`): 2201 PASS 10, 2226 PASS 8, 2167 PASS 36.

No run of mine ended other than PASS on my build, apart from the reds I repaired on the way
(named in `## About my own runs`). The whole regression was not run (the brief).

## Files changed (`git status --short`)

```
 M src/editprop.c
 M src/property_form.tcl
 M src/startup_quiz_bank.tcl
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2201-a-word-typed-as-a-count-leaves-each-device-its-own-count.md
?? doc/claude/issues/2202-edit-properties-after-prev-or-next-reads-its-smallest-size-again-and-keeps-its-foot.md
?? doc/claude/issues/2203-the-field-area-of-edit-properties-follows-the-screens-height.md
?? doc/claude/issues/2226-apply-to-on-all-selected-says-what-it-did-not-write-and-keeps-a-typed-value.md
?? doc/claude/left_1915_batch/receipts/R12-T-fix.md
?? tests/headless/test_all_selected_says_2226.tcl
?? tests/headless/test_count_word_own_count_2201.tcl
?? tests/headless/test_field_area_follows_screen_2203.tcl
?? tests/headless/test_form_after_prev_next_2202.tcl
```

`doc/claude/issues/NUMBERING.md` is not touched: the four numbers were handed to this item.

## Decisions that are the user's

1. **(2201) A count above the ceiling comes to the ceiling** (card T-1). What I chose: the
   rule one device always had, applied to each device's own count. The alternative: such a
   device keeps its out-of-range count.
2. **(2202) The edge is the band's** (card T-2). The card's cure was measured and does not
   move the form in the card's own case; I built its sentence against the band. The
   alternative leaves the measured case as it is (the foot 40 into the band). Nothing of
   `rule 1955` (the tolerance) is touched: no place is judged, only a growth of the form's
   own.
3. **(2202) The click on another device is not built** (card T-3): the card names three
   doors. Probe: `probes/p_today.tcl`, line `T 2202 click from R9 onto RA`: foot 751 on both
   builds.
4. **(2203) No band under a form that fills the screen** (card T-4).
5. **(2226) `Yes` with nothing to write to stays** (card T-5). Needed for the sentence to be
   true; it is a third door of the card's one cause.
6. **(2226) Where the first sentence is said after `OK`** (card T-6): the card keeps the
   form in the second case only, so at `OK` the form closes as chosen.
7. **(2226) The sentence names ONE cure** (`Only Current` and `OK`). "Select the devices
   again" also works (the form asks, `Yes` writes: row B2), and is left out of the sentence:
   it leans on the form writing into a LATER selection, the ground of issue 2166's Open 2
   ("a form writes only into what was selected when it opened. Left to the user": that one
   is about a text's form; this is the instance's, as built since the form became
   modeless). Nothing of it is changed.

## What I searched before building (COMMON.md, points 76 and 86)

`/usr/bin/grep -rln 'All Selected' doc/claude/issues` (2165, 2167, 1789: read; 1789 is
fixed, open=0); the marks `THE RULING IS STILL THE USER'S` and `for me` against the words
`All Selected`, `Apply to`, `task bar`, `smallest size`, `property form`, `Edit Properties`
(one file, 0812, about a raw file's path: not near); `tests/headless/owed.sh show` (read
only; `logs/owed_show.txt`): `device_limit_focus_scope` (the check at a loss of focus: not
touched; row T2201-F3 pins that it is as it was), `rule 1955` (the tolerance: not touched),
the entries of 2167 and 2168 (the form's line and the replayed line: used as they stand).
`kept_check.md` and `confirm_check.md`, my four lines each. Choices I took that no card
names: the six cards above and decision 7.

## Findings

### F1 (LOW, older, beside): `xschem apply_properties selected` right after `xschem select` writes nothing

The branch `apply_properties` of `scheduler()` does not bring the engine's list of what is
selected up to date before it asks for the scope's devices. Typed as two commands (`xschem
select instance RB`, then the line with `selected`) it answers 0 and writes nothing until
something reads the list (`xschem get lastsel`, a click, the form's outline). Met by row
T2201-Z4's first cut on `--nogui`; my suites read the list once after selecting. The same
on `/home/analog/g13eb`. It is RC's branch; RC's receipt has it as its F1 in another shape
(after a second load). Cure: one `rebuild_selected_array()` in that branch. Not built.

### F2 (LOW, older, beside): the form of a sky130 resistor opened low ends with its foot 4 above the screen's, not 48

`probes/p_today.tcl`, line `T 2202 alone on RA`: at 1366x768 with the pointer at 650 the
form of the sky130 resistor alone is 555 high and ends at 764 of 768 on both builds (the
plain resistor's at 711). It grows after the placing rule looked and is lifted by the window
manager (issue 2155's Limit "a form that grows past the screen after it is shown"). The
buttons are whole. The card's Today says 710 for that form; here it is 764. Not on a card.

### F3 (a note for the plan, not a defect): `ask_save` needed no line

See issue 2203, Limits. The brief's line "your one line there is its smallest size" was
written before the box was measured.

## Gaps I know of

- No row drives the legacy editor (the one that waits for its form) through
  `apply_symbol_prop()`; it has the same cure by the same function.
- The rows of 2202 and 2203 answer for `screen_room` (a room inside the suite's display);
  on real screens of 1024x600, 1366x768 and 1920x1080 the same was measured by the probes
  (`logs/p2202_t_768.log`, `logs/p2203_t_*.log`) and in the rehearsal.
- A read-only view: `OK` and `Apply` are greyed, so 2201 and 2226 are not reached; `Prev`
  and `Next` work there and go through `slickprop::fit_again` like any other: not driven by
  a row.
- Two tabs: the form's stops for another tab in front come BEFORE my lines in
  `slickprop::do_apply` and are untouched (`test_form_stays_other_tab_2165`, 37 rows green);
  no row of mine drives `All Selected` across tabs.
- The undo step of a press that left every count as it was (issue 2201, Limits): older, not
  cured.

## What changed that nobody asked for

1. `alert_`'s box can no longer be made SMALLER than it asks for, at every caller (a
   question and a word alike). It could before, down to nothing.
2. Each `OK` and `Apply` under `All Selected` asks `xschem highlight_scope` once more (the
   outline is drawn again as it stood).
3. After `Prev`, `Next` and a master change the form may stand higher than before (the foot
   kept), and after going back it stays at that height (issue 2202, Limits).
4. The form's own line (issue 2167's, `slickprop::limits_line`) now also carries the two
   sentences of issue 2226; it goes as that line goes (the fields shown anew, the form
   closed).
5. `Yes` at the form's question with nothing to write to no longer goes over to the clicked
   device (card T-5).
6. The engine calls `devlim::clamp_edit` with seven words. A workarea that replaced that
   proc with one of six words does NOT raise there (corrected at the second reading, F9):
   `tcleval()` answers the empty string, nothing is corrected and nothing is said: the
   limits are silently off at every edit of the form. The tree has no other definition
   (`/usr/bin/grep -rn` over `tests/`, `sky130A/`, `src/`).
7. Where the frame round the form reads as nothing, the form of many attributes at 1366x768
   shows one pixel less of its fields than before (issue 2203, Limits).

## States beside the item, and what each did

- Several devices of ONE cell: nothing said, all written (T2226-A3). One of another cell:
  `1 of the 3 selected devices was not written` (A3).
- Nothing typed and nothing selected: `OK` closes, nothing said (B4). `Only Current` and
  nothing selected: written to the shown device (B4).
- The form dragged to its smallest: after `Prev` it grows to the new smallest (T2202-P6);
  at 1024x600 dragged short: five buttons whole (`logs/p2203_t_1024x600.log`).
- A form half past the right edge by hand: stays (T2202-P7).
- A correction's line right after `Next`: its own rule (T2202-P8;
  `test_limits_line_in_form_2167` green on three arms).
- A remembered place (the second form of a session, a size of its own): `Prev` leaves its
  height, the field area gives the rows (`logs/p2202_t_768.log`, lines `T g`).
- With the session log on: the press that wrote nothing writes no line (T2226-L2); the
  line of T2201-F1's `OK` given again ends where the session ended (T2201-L1).
- No display: none of the new procs asks a window (`T2202-N1`, `T2203-N1`, `T2226-N1`; the
  first cut of `slickprop::fit_again` did, and the row found it).
- No window manager (`AUDIT_WM=none`): the frame reads as nothing there and the placing rule
  keeps a title bar free above a form. The first cut of `slickprop::fields_room` counted only
  the frame as drawn, and T2203-S1 and S3 were red there (`OK`, `Apply` and `Cancel` under the
  room's foot); it now counts that title bar and the border the rule counts, and the suites
  are green there. At 1366x768 the area is then 459 against 460, the form with the two
  filling the screen to the pixel (issue 2203, Limits; row T2203-S2 says which it saw).
  Which of the two cases the user's own Windows X server is was not measured.

## The rehearsal in the user's form

The user's start line (the rc `sky130A/cadence_style_rc`, plus `--logdir` into my folder), a
fresh copy of the settings copy `/home/analog/gbs15/R7/J/home0` as HOME, a COPY of the one
bench folder `tb_bandgap` in my folder, a private Xvfb with openbox, at 1366x768 and at
1920x1080 (`reh/start.sh`, `reh/reh.tcl`; records `reh/a768.txt`, `reh/a1080.txt`). The
form is opened with the key `q`, `Apply to` is set through its own box, the value is typed
into the field and Return is pressed there. Nothing was saved; the autosave was off for the
time of the probe; `find /home/analog/g13t -name '*~.sch'` is 0 after it. Seen, the same at
both sizes unless said:

- **A (2226, two cells)**: V1, V3 and E5 selected, `All Selected`, 0.5, Return: V1 and V3
  have 0.5, the form closes, the status line holds `1 of the 3 selected devices was not
  written (another cell): show one of them with Prev or Next and apply there`. **In the
  copy of the user's settings the schematic window is 1040 high and its status line is under
  the screen's edge** (its foot at 1090 of 768, at 1120 of 1080); the Command window is
  mapped, on the screen, and has the whole sentence as its last line (card T-6).
- **B (2226, nothing selected)**: a real click on the empty sheet (the form keeps V1, its
  list empty), 0.7, Return: nothing written, the form stays, the field holds 0.7, the line
  and the status line hold the sentence, the line whole, the five buttons whole and on the
  screen (the form's foot at 760 of 768, 916 of 1080). Dragged to its smallest (382 with
  the line), Return again: the five buttons whole, the line whole, the field area at its
  two rows. The cure (`Only Current`, Return): V1 has 0.7 and the form closes. `u` gives
  it back.
- **C (2202, 2203)**: the form on V5 with V1 selected too, the pointer low: foot 711 of
  768 (948 of 1080), five buttons whole; `Next`: both sources are cells of a library (three
  rows each), nothing is gained and nothing moves. In the user's benches every device is a
  cell of a library, so the growth of issue 2202 needs a symbol named by its file. A
  question dragged to 40 high stays at its 84, `Yes` and `No` whole.
- **D (2201)**: the block's own sheet loaded in place (my copy's `bandgap.sch`; nothing
  saved), R1, R2, R3 given 2, 3 and 7 in memory, `All Selected`, `abc`, Return: `R1 2 R2 3
  R3 7`, the form stays, its line holds R1's and R2's sentences and `and 1 more: see the
  Command window`, the status line `... (+2 more)`, the five buttons whole, the form's foot
  at 768 of 768 (the line's own rule: up by what is missing).

The forms I touched, off screen at the three sizes and dragged short: Edit Properties at
1024x600, 1366x768 and 1920x1080 with the pointer high, in the middle and low, and dragged
to 100 pixels at each (`logs/p2203_t_*.log`: five buttons whole and on the screen every
time); with a line of mine at 1366x768 and 1920x1080 and dragged to its smallest (B above);
the box of `alert_` at 1024x600, 1366x768 (`logs/today_t_*.log`) and 1920x1080 (row
T2203-A1, the rehearsal): it stops at the size it asks for.

## Join

- **RC** (`slickprop::log_apply`, the branch `apply_properties`): not touched. Every line my
  doors write goes through `slickprop::log_apply` as it stands; my stop in
  `slickprop::do_apply` returns BEFORE the engine is called, so it writes no line. RC's two
  suites are green on the three arms after my last edit (table above).
- **RA** (`ask_save`): not touched.
- **R part 2 and JL (the session log's lines)** (corrected at the last pass): at the
  question's `Yes` NOTHING is restored and no line is written; the logs of that road are
  those of the code before the item (the repair pass took the first cut's door out). At the
  question's `Cancel` `slickprop::restore_selection` runs: `xschem unselect_all` (written as
  ever), then one `xschem select instance <name>` line for each device put back, or, where
  a device of the restore is not found again by its name, no such line and ONE comment
  `# not replayed: the selection the form put back (<n> devices): <name> is not found again
  by its name`. Where the selection already is what it must be: nothing, not even
  `xschem unselect_all`.
- **Two items in one function**: `slickprop::do_apply` holds B's stops (issue 2165), RC's
  cell words and mine. The order a merge must show, top to bottom: the `switch --
  [slickprop::home_away $nav(home)]` block; `if {[xschem get readonly]} { return 0 }`;
  `slickprop::refind`; then `set leftout {}` and the block that ends in
  `slickprop::unwritten_say` / `return -1`; then `slickprop::lcv_compose_symbol`. After the
  write: `slickprop::log_apply $line`, then the `slickprop::left_out_say` block, inside the
  `elseif {$did == 1}` arm. Grep: `/usr/bin/grep -n 'home_away \$nav(home)\|slickprop::refind  \|unwritten_say$\|lcv_compose_symbol     \|log_apply \$line\|left_out_say \[' src/property_form.tcl`.
- **`slickprop::maybe_apply_then`**: B's stops of issue 2165 (`set st
  [slickprop::stays_elsewhere]` and its two returns) stand ABOVE the `yes` arm and must stay
  above it; `set ::slickprop::unkept {}` is the proc's first line, above them. The `yes`
  arm, top to bottom (as the last pass left it): `set nm [slickprop::disp_name]`, `set id0`
  (the device shown), `set ::slickprop::switching 1`, `slickprop::do_apply`, `set lost`,
  `uplevel #0 $action`, then the `if {$lost}` block that calls `slickprop::unkept_say $nm
  <1 where the form went over, 0 where it kept its device>`.
- **`slickprop::nav`, `slickprop::on_selection_changed`**: `set h0 [slickprop::fit_height]`
  stands before `slickprop::maybe_apply_then`, and `catch {slickprop::fit_again $h0}` then
  `slickprop::unkept_line` after it: the two must WRAP what a neighbour adds between them.
  **`slickprop::on_identity_changed`**: `set h0` after the template check, `fit_again` the
  proc's last line: the same wrap.
- **`slickprop::ok`**: the block of issue 2226 stands after the limits' stay (`if {[llength
  $press] && ...}`) and before `set ::tctx::rcode {ok}`.
- **`alert_`**: `catch {dialog_minsize_floor .alert}` stands after `catch
  {place_inside_screen .alert}` and before `tkwait visibility`; B's answer slot is above it.
- **`slickprop::edit_form`**: the one line `set ih [slickprop::fields_room $ih]` stands
  where the cap line stood, before `.dialog.fa.c configure -width $iw -height $ih`.
- **`slickprop::restore_selection`, `slickprop::found_by_name` and `scope_targets()`** (the
  repair pass and the last pass): the Tcl lines and the one C line go together (the lines
  select; the engine must read the selection as it is). `slickprop::found_by_name` stands
  right after `slickprop::restore_selection`; the restore writes its lines after its loop,
  all of them or the one comment.
- **The port**: the C change and the Tcl change of the limits go together (the engine hands
  seven words). New Tcl under the old engine is as before the item; the OLD Tcl under the
  new engine does not raise and the limits are silently off at every edit of the form (the
  reader's F9): one without the other must not be ported.
  `tests/run_regression.tcl`: four lines in each list, before `test_no_untitled_litter`.
- **The quiz**: four questions; topics `Apply to` (new, 2 questions) and `Forms in view`
  (3 before, 5 now); `Property form` was full. Each proof quotes a line that is mine alone.
- **Look cards and older papers** (point 90): issue 2155's two Limits about `Prev` and
  `Next` and its Limit about 1024x600 are answered by issues 2202 and 2203; issue 2167's
  Open 9 and 10 (cards B2-9, B2-10) by issue 2226. I changed none of those files. No look
  card of the tree names the sentences I added.

## About my own runs

- The guard: 0 s waited (no `ok_to_run: waited` line in any log or set file). One process
  tree at a time: the sets were serial scripts (`runset.sh`, `all.sh` in my folder), the
  guard before each start, started detached under one `timeout`, and I read their verdict
  files while they ran; nothing else of mine ran beside them. Nothing was stopped by hand;
  no `kill` of any kind.
- Every start carried `TMPDIR=/home/analog/t13/t`, `env -u DISPLAY` and
  `AUDIT_DISPLAY=private`; the rehearsal carried `--logdir` into `reh/ld`, the probes
  `--nolog`. `/tmp/Xschem.log*` was listed (read only) before the first start and after the
  last: the newest time is the same (`## Last figures`). `/home/analog/t13/t` is empty.
- One wait of mine (a bounded `until` loop on a verdict file) was moved to the background by
  the harness after 180 s; it ended by itself.
- Reds on my build on the way, each repaired before the runs in the tables: the first cut of
  2202 armed a `<Configure>` watch after the size had already come (rewritten to read after
  `update idletasks`); `slickprop::fit_again` asked a window with no display (T2202-N1);
  rows of 2226 read the Command window where `--logdir` also echoes logged commands (the
  rows now read only the form's own sentences); T2201-Z4 and Z5 on `--nogui` (finding F1:
  the suite reads the selection list first); T2203-S1 and S3 with no window manager (above).
- Left in my folder: `reh/home.a768` and `reh/home.a1080`, the two copies of the settings
  copy the rehearsal ran in (a folder each; `rm -r` is not mine to run), and `reh/wa`, the
  bench copy. Nothing of them is in the copy.
- The red runs on the code before started only its binary (`XSCHEM=`); nothing was written
  or built in `/home/analog/g13eb`; `/home/analog/g13trunk` and `/home/analog/g12t` were
  never started.

## What the driver must decide

1. **Card T-2 (2202, confirm)**: "the edge" built as the band's (48 pixels above the
   screen's foot), because the card's cure as worded does not move the form in the card's
   own measured case. Recommendation: keep; ask the user to confirm.
2. **Card T-3 (2202, open)**: the click on another device still grows downwards (the card
   names three doors). Recommendation: `build` in a later item (one line in
   `slickprop::adopt_selection`'s path), after the user's word.
3. **Card T-4 (2203, open)**: no band for a task bar under a form that fills the screen.
   Recommendation: `leave`.
4. **Card T-6 (2226, open)**: after `OK` over two cells the form closes; the sentence is in
   the Command window and in a status line that is off the screen in the user's settings.
   Recommendation: `leave`, and put the question to the user with the rehearsal's figures.
5. **Cards T-1 and T-5 (confirm)**: a count above the ceiling comes to the ceiling; `Yes`
   with nothing to write to stays as `Cancel`. Recommendation: keep both.
6. **A look for the user's own screen**: the forms at the user's Windows X server (which
   frame case it is) and the status line under the screen's edge in the user's settings.
   The ledger is not mine to write: the driver records the look if it agrees.
7. **Findings F1 and F2** (older, beside the item): an item of their own, or none.

## Last figures

- Clock (`date`, MST, 2026-12-12): started 05:21:42, ended 06:28:19; the limit was 07:11:42.
  The guard's wait: 0 s.
- Autosave files (`*~.sch`, `*~.sym`) in `/home/analog/g13t`: 0 before the first start, 0
  after the last.
- `/tmp/Xschem.log*` (listed read only): newest time `12 04:53:52` before my first start and
  `12 04:53:52` after my last; 10 files; none written, moved or removed by a start of mine.
- `/home/analog/t13/t`: empty.
- `git status --porcelain`: 14 lines (5 changed, 9 new); HEAD `e167d3484`; nothing committed.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.


## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify13_T1.md`) and the driver's
rulings on it (`/home/analog/gbs15/R13/rulings13_T.md`). Clock (`date`, MST, 2026-12-12):
start 07:43:52, limit 08:58:52; the end and the guard's wait are in `### Last figures of the
pass`. Nothing is committed. Files of the pass in my folder: `repair/` (the form file as it
stood before the pass, `pf_pre.tcl`, made from `git show HEAD:` and the first pass's diff;
`p_sel.tcl`), `reh/reh2.tcl`, `reh/start2.sh`, `reh/b768.txt`, `reh/b1080.txt`, `all2.sh`,
`logs/set_G*.txt`.

"Red first on my copy as it stood": the suite as it is now, run with `src/property_form.tcl`
as it stood before the pass put in its place for that run and the repaired file put back
after it (`cmp` said so each time): `logs/pre_2226_logdir.log`, `logs/pre2_2226_logdir.log`,
`logs/pre_2202_disp.log`. On the code before the item: `logs/eb2_2226_logdir.log`.

### Each ruling

1. **BUILT: the third door is out.** `slickprop::maybe_apply_then`: the `yes` arm calls
   `slickprop::do_apply` and then the action, as before the item; nothing is restored and
   no road of the item writes `xschem unselect_all`. For that one call (`slickprop::
   switching`) `slickprop::do_apply` does not take the stop of the empty selection: the
   engine is asked as it always was and writes nothing. New: `slickprop::unkept_say` (the
   ruling's sentence, in the Command window) and `slickprop::unkept_line` (the same words in
   the form's own line, put by `slickprop::nav` and `slickprop::on_selection_changed` once
   the form has gone over and found its place). Rows: T2226-B3 (a press on a capacitor,
   `Yes`), T2226-L3 (that `Yes` writes no line), T2226-B5 (the reader's B1: the empty
   sheet), T2226-B6 (the reader's B7), T2226-L4 (two xschem: the reader's `p3s`/`p3r` road
   with real presses on the sheet). Red first on my copy as it stood: B3, L3 (`{xschem
   unselect_all}`), B5, B6, L4 (session `{6k 6k 3k 1p 2p} {R1 R2}`, replay `{1k 2k 3k 1p
   2p}`). Issue 2226's point 3 is rewritten.
2. **BUILT** (11 lines of Tcl, 1 line of C). `slickprop::restore_selection`: each device
   put back is written into the session log as `xschem select instance <name>`, through
   `xschem log_action`, after the `xschem unselect_all` that was written already; nothing
   is done where the selection already is what it must be. Measured first
   (`logs/p_sel.log`): the replay door takes such lines, answers 1 and the devices are
   selected: no new word. With the Tcl alone the replay had both devices selected and wrote
   none (`logs/r2_2226_logdir.log`): the engine read its list as it stood before the lines
   (my finding F1 of the first pass). So `scope_targets()` (`src/editprop.c`) builds the
   list again for `selected`: one line. Row T2226-L5 (two xschem, the reader's `p3c` road):
   red on my copy as it stood AND on the code before the item (session `{6k 6k ...} {R1
   R2}`, replay `{1k 2k ...} {}`).
3. **NOT BUILT, papers.** Issue 2201's third Limit is made true (the field left before
   `OK`, the shown device above the ceiling: 1000 into every selected device); the tip
   `propform-word-count-own` now says "press Return there" and names the ceiling. No row
   pins the fault as good. Card T-7 below.
4. **NOT BUILT, papers and a turned row.** T2226-B2 drives the presses one by one, each
   answered `Cancel`, and asserts the sentence, the form up and the typed value kept; it
   says nothing of what a `Yes` writes. Issue 2226's Limit and Open 1 say the road in true
   words. Card T-8 below.
5. **BUILT: `stay`.** `slickprop::ok`: an `OK` that wrote and left selected devices of
   another cell out shows the fields anew and stays with the short sentence in its line;
   the next `OK` closes, writes nothing and writes no log line. Rows: T2226-A1 (the form
   up with the sentence, the five buttons whole, its foot on the screen; the second `OK`
   closes; ONE `u` gives all back), T2226-A3 (Return in the field for both presses; three
   devices of one cell: `OK` closes at once), T2226-L1 (ONE line for the two `OK`). Red
   first on my copy as it stood: A1, A3. At 1366x768: the suite run with
   `AUDIT_SCREEN=1366x768x24` (`logs/set_G6.txt`) and the rehearsal (foot 760 of 768).
6. **BUILT.** `slickprop::unwritten_say` notes the words it held; `slickprop::
   unwritten_down`, called by `slickprop::do_apply` where the press wrote, puts an empty
   line where the status line still reads them. Row T2226-B6 (red first on my copy as it
   stood: the status line still read `Nothing was written` after the write).
7. **BUILT.** `slickprop::on_selection_changed`: `set h0 [slickprop::fit_height]` before and
   `catch {slickprop::fit_again $h0}` after. Row T2202-P11 (red first on my copy as it
   stood: the foot +40, the smallest size not read again).
8. **Papers.** T-1, T-2 (the band is a constant of 48), T-4: issue files 2201 and 2202,
   `## Ruled at the second reading`; F9: `## Join` and "nobody asked" point 6 above; F10:
   issue 2201's first Limit; F13, F14: issue 2202's Limits; F11: below; F12: the look card
   below; the reader's "older, beside": cards T-9 to T-11 below.

### Rows said for what they are (F11)

- T2203-S2 FENCES WHAT STANDS: on the code before it is red only because `slickprop::
  fields_cap` is not a proc there; with the cure out and the proc kept it is green.
- T2201-F3 drives the loss of focus with the SHOWN DEVICE IN RANGE only. The out-of-range
  case is card T-7; no row pins it.
- T2226-L2 proves only the `OK` and the `Apply` that wrote nothing; the question's `Yes` is
  L3 and L4, its `Cancel` L5.
- T2226-L4 asserts the SHEET after the replay, not what is selected there (see "did not
  foresee", 2).
- The rows of 2202 and 2203 answer for a stand-in `screen_room`.

### Cards after the pass

- T-1 CONFIRMED as built (the driver's ruling): a device above the ceiling ends at the
  ceiling. T-2 CONFIRMED: the band, a constant of 48. T-3 BUILT. T-4 `leave` CONFIRMED.
  T-5 TAKEN OUT (ruling 1). T-6 `stay` BUILT.
- **OPEN T-7 (the user's; on the owed `device_limit_focus_scope`, nothing of which is
  changed)**: five resistors with 2, 3, 5000, 7 and 1000 strips are selected, the form
  shows the one with 5000, `Apply to` is on `All Selected`; you type `abc` into `ns`, press
  Tab and then `OK`: all five have 1000, and nobody typed it. (With `OK` or Return pressed
  while the keyboard is still in `ns` each keeps its own count.) Options: `own` (each keeps
  its own count there too; recommended) or `leave`.
- **OPEN T-8 (the user's; the question issue 2166's Open 2 leaves open)**: with something
  typed, a press on a device makes the form ask `Apply your changes to RA before
  switching?`; `Yes` writes the value into the device just pressed, not into RA. Since the
  form now stays with the typed value after a click on the empty sheet, a designer who
  presses a device next meets it. Options: `named` (`Yes` writes into the device the
  question names; recommended) or `leave`.
- **OPEN T-9 (older, beside)**: an EMPTY word typed as the count under `All Selected` takes
  `ns` off every selected device (the symbol's own 1 then holds where a device had 5000 or
  7), the form closes and nothing is said. Options: `say` (one sentence with the number of
  devices; recommended) or `leave`.
- **OPEN T-10 (older, beside)**: `xschem setprop instance RC ns abc` is refused and RC
  keeps 5000, where the form brings the same device to 1000: two doors, two rules. Options:
  `leave` (a typed command that is refused changes nothing and says so; recommended) or
  `same`.
- **OPEN T-11 (older, beside)**: a question of `alert_` with a text taller than the screen
  has its buttons under the screen's foot (305x1104 at 1024x600); Return and Escape still
  answer; since this item the box cannot be made smaller than it asks. Options: `scroll`
  (the text scrolls and the buttons stay in view; recommended, the third batch) or `leave`.
- **LOOK (the user's own X server; the ledger is not mine to write)**. Rewritten at the
  last pass. Start xschem as always on `tb_bandgap` (the start line of the design's
  `run.sh`: xschem with `--script sky130A/cadence_style_rc`).
  **(c), GIVEN AS WRITTEN at 1366x768 off screen** (generated presses and keys, the key to
  the window that holds the keyboard; `reh/look_c.tcl`, record `reh/c768.txt`):
  1. Only where the schematic window is taller than the screen (so it is at 1366x768 with
     these settings: 1307x1040): type `wm geometry . 1300x700+20+20` in the Command window,
     click once on an empty place of the sheet and press `f`. (Seen: `V1`, `V3`, `E5` then
     stand on the screen.)
  2. Click `V1`, Shift-click `V3`, Shift-click `E5`. (Seen: the three selected.)
  3. Press `q`. (Seen: the form, on `V1`.)
  4. Set `Apply to` to `All Selected`.
  5. Replace what is in `value` by 0.5: click in the field, press End, Backspace until it is
     empty, type 0.5. (Seen: the field held `0` and reads `0.5`.)
  6. Press Return. LOOK: `V1` and `V3` have 0.5; is the form still up with `1 of the 3
     selected devices was not written (another cell): show one of them with Prev or Next
     and apply there` in its own line, its five buttons whole, the form above the other
     windows. (Seen: yes; the form at `778x390+179+345`, its foot at 755 of 768.)
  7. Press Return again. (Seen: the form closes; the keyboard is back on the sheet.)
  8. Press `u`. (Seen: `V1` and `V3` are 0 again.)
  **(a) NOT RUN AS WRITTEN**: the way down (a click on the block `x1`, then `e`) stood at
  something my probe did not answer, and the probe ended at its own bound of 200 seconds
  (`reh/c768.txt`, the last lines). What was run, in the repair pass, with the block's
  sheet loaded by command and `q` given as a key (`reh/b768.txt`, `reh/b1080.txt`): go down
  into the bandgap block, press `q` on `x5` (11 fields, the most I found; no symbol with 30
  attributes in the benches I could read). LOOK: is the form's foot on the screen with
  `OK`, `Apply`, `Cancel` whole. With the form up type in the Command window `screen_frame
  .dialog` (the third number is 0 where the frame is read, 30 where it reads as nothing)
  and `slickprop::fields_room 2000` (460 or 459 at 1366x768). Seen then: `8 30 0 48` and
  `460`; the foot at 764 of 768 and 1076 of 1080.
  **(b) NOT RUN AS WRITTEN** (the drag of the form was given by a command): select `R12`
  and `x5` in the block, press `q`, drag the form low (its foot some 30 pixels above the
  screen's), press `Next`. LOOK: do the five buttons stay under the pointer, and does a
  task bar cover the lowest 48 pixels. Seen in the repair pass: `OK` did not move (both are
  cells of a library: no rows gained), the foot at 738 of 768 and 1050 of 1080.

### What changed that nobody asked for (the pass)

1. `xschem apply_properties selected ...` right after `xschem select instance ...` (a
   script, a replayed line) now writes the selected devices; before it wrote nothing until
   something read the selection (my finding F1, cured by the one C line).
2. `Cancel` at the question now writes `xschem select instance <name>` lines into the
   session log, and they are echoed in the Command window as logged commands are. Where the
   selection already is what it must be the restore does nothing (no `xschem unselect_all`).
3. After the `OK` that left devices out the form stays and shows its fields anew: a script
   that pressed `OK` once and waited for the form to close needs a second press there.
4. A held `Nothing was written` status line gives way to an empty line at the press that
   writes (the coordinates come back at the next motion).
5. One more sentence at the question's `Yes` (the Command window, the form's line).
6. The tips `propform-word-count-own`, `propform-all-selected-says-unwritten` and
   `propform-prev-next-foot-stays` are re-worded; two have one more proof literal.

### Gaps of the pass

- No two-xschem row for `OK`, `OK` over two cells (T2226-L1 counts the lines: one).
- The replay rows start their second xschem on the suite's display, not `--nogui`.
- The restore's lines name a device by its name: two devices of one name on a sheet are
  not told apart. Not driven.
- `Prev` or `Next` answered `Yes` with nothing to write to says the sentence by the same
  lines; no row drives it (with the shown device selected there is something to write).
- The legacy editor, a read-only view, two tabs: as in `## Gaps I know of`.

### What the rulings did not foresee

1. Ruling 2 needed one line of C: the lines alone select, and the engine read the list as
   it stood (measured). It also cures finding F1.
2. Ruling 1's two-xschem row: at the question's `Yes` the press that asked is not in the
   log (older; the reader's F1, second bullet), so after the replay the two resistors are
   still selected where the session ends with the capacitor selected. The SHEETS are the
   same. Row L4 asserts the sheet.
3. Ruling 1's sentence after a press on the EMPTY sheet: the form keeps its device and the
   typed value still stands in its field (as it always did), so "was not kept" is true of
   the sheet, not of the field. Built as ruled; said in issue 2226's Limits. My
   recommendation: for that case end the sentence at "was not written" (the driver's to
   rule).
4. Ruling 5 with a correction of the limits at the same `OK`: the form's line AND the
   status line hold the limits' sentence, as before; the left-out sentence is in the
   Command window only (corrected at the last pass: measured by the closing reader). In the
   copy of the user's settings that sentence is then in view nowhere.
5. The look card's point (a): no symbol with 30 or more attributes in the benches I could
   read, so the frame case is asked by two typed commands.

### Runs after the last edit of a source file

The last edit of a source file was at 07:58 (`src/startup_quiz_bank.tcl`; the form's Tcl
and the C before it; `make -C src` at 07:56, `logs/make2.log`, rc 0, no warning; `make -q`
0 at the end). All runs through `runset.sh`, the guard before each start
(`logs/set_G0.txt` to `set_G7.txt`, 07:59 to 08:16; `logs/set_H1.txt` to `set_H3.txt`,
08:16 to 08:17).

| suite | `--nogui` | display (openbox) | `--logdir` |
|---|---|---|---|
| `test_count_word_own_count_2201` | PASS 7 | PASS 10 | PASS 11 |
| `test_form_after_prev_next_2202` | PASS 1 | PASS 12 | PASS 12 |
| `test_field_area_follows_screen_2203` | PASS 1 | PASS 7 | PASS 7 |
| `test_all_selected_says_2226` | PASS 1 | PASS 10 (skips: L1 to L5) | PASS 15 |
| RC's `test_replayed_form_line_finds_by_name_2228` | PASS 43 | PASS 54 | PASS 58 |
| RC's `test_replayed_form_line_keeps_cell_2168` | PASS 20 | PASS 31 | PASS 33 |
| `test_limits_line_in_form_2167` | PASS 7 | PASS 36 | PASS 38 |
| `test_form_stays_other_tab_2165` | PASS 0 (37 skips) | PASS 37 | PASS 37 |
| `test_second_door_form_up_2166` | PASS 1 | PASS 33 | PASS 33 |
| `test_form_frame_in_view_2155` | PASS 9 | PASS 17 | PASS 17 |
| `test_count_ceiling_2153` | PASS 49 | PASS 53 | PASS 53 |
| `test_count_correction_said_2154` | PASS 17 | PASS 30 | PASS 32 |
| `test_window_opens_inside_screen_1955` | PASS 18 | PASS 36 | PASS 36 |
| `test_device_limits` | PASS 31 | PASS 43 | PASS 43 |
| `test_issue_stamp` (after the last edit of an issue file) | PASS 102 | PASS 102 | PASS 102 |
| `test_home_isolation` | PASS 123 | PASS 123 | PASS 123 |
| `test_startup_quiz` | PASS 711 | PASS 796 | PASS 796 |
| `test_registered_banner_1626` | PASS 10 | PASS 10 | PASS 10 |
| `test_selflog_grep_guard` | PASS 392 | PASS 392 | PASS 396 |
| `test_ase_saved_results_1705` | PASS 79 | PASS 92 | PASS 92 |
| `test_no_untitled_litter` | PASS 21 | PASS 21 | PASS 21 |

Beside them, display: `test_cadence_q_scope` 29, `test_prop_form_name_scope_1789`,
`test_editprop_preserve`, `test_door_refuses_while_form_holds_typed_2170` 16,
`test_key_mark_own_window_2078` 36: PASS. With no window manager (`AUDIT_WM=none`):
`test_all_selected_says_2226` PASS 10, `test_form_after_prev_next_2202` PASS 12. At
1366x768 (`AUDIT_SCREEN=1366x768x24`): `test_all_selected_says_2226` display PASS 10,
`--logdir` PASS 15. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

One red on the way, a row's own fault: at 1366x768 T2226-A1 was red on the display and
with `--logdir` (`logs/set_G6.txt`): my measure of the form's foot counted the title bar
twice, and the form stood with its foot exactly at the screen's (the line's own rule: up
only by what is missing). The measure was corrected in the suite file at 08:08 (no source
file) and the suite run again on the three arms, at 1366x768 and with no window manager
(`set_H1` to `set_H3`): green. The whole regression was not run.

### Last figures of the pass

- Clock (`date`, MST): start 07:43:52, end 08:17:43; the limit was 08:58:52. The guard waited
  60 s once (`logs/set_G0.txt`: the load).
- One process tree at a time: the foreground runs one after the other; the long set as ONE
  task of the harness under `timeout 2700` (no `setsid`, no `nohup`), and while it ran I
  only wrote papers. No `kill` of any kind. Every start: `TMPDIR=/home/analog/t13/t`,
  `env -u DISPLAY AUDIT_DISPLAY=private`; the rehearsal `--logdir` into `reh/ld`.
- `ps -eo pid,etimes,args | /usr/bin/grep '[g]13t/'` at the end: nothing.
- Autosave files in `/home/analog/g13t`: 0 before the pass, 0 after.
- `/tmp/Xschem.log*`: newest time `12 04:53:52` before the pass and after it; 10 files.
- `/home/analog/t13/t`: empty. `git status --porcelain`: 14 lines, as before the pass.
- Left in my folder (no `rm -r`): `reh/home.b768`, `reh/home.b1080` (copies of the settings
  copy), `repair/wa` (one bench of two resistors).


## Last pass

After the closing read (`/home/analog/gbs15/driver/verify13_Tc.md`) and the driver's rulings
(`/home/analog/gbs15/R13/rulings13_T_last.md`). Clock (`date`, MST, 2026-12-12): start
10:01:52, limit 10:51:52; the end is in `### Last figures of the last pass`. Nothing is
committed. No C was touched: nothing was built. Files of the pass in my folder: `last/`
(the form file as it stood before the pass, `pf_before_last.tcl`; the new rows' text),
`reh/look_c.tcl`, `reh/start3.sh`, `reh/c768.txt`, `all3.sh`, `logs/set_K*.txt`,
`logs/last_pre6_2226_logdir.log` (the new rows on the form as it stood).

### Ruling by ruling

1. **F1: BUILT, all or nothing.** `slickprop::restore_selection` selects as before and
   writes its `xschem select instance <name>` lines only where EVERY device put back passes
   `slickprop::found_by_name` (new: the name is not empty, is not digits only, and `xschem
   instance_id <name>`, the engine's own lookup, answers this device's number). Else no
   line and ONE comment through `xschem log_action`, `# not replayed: the selection the
   form put back (<n> devices): <name or "a device with no name"> is not found again by its
   name` (braces, a backslash and line ends of a name are written as other signs, so that
   the comment stays one line a replay skips). Rows, each with two xschem, on the suite's
   one bench (eight devices more on it): T2226-L6 (the fixture read back), L7 (a twin
   name), L8 (a name of digits), L9 (no name), L10 (`R[1:0]`) and L11 (`R 2`) as they
   were. Seen red first on the form as it stood (`logs/last_pre6_2226_logdir.log`): L7 (the
   replay wrote the FIRST `R9`: `9k 2k ...`), L8 (it wrote the device at the list's place
   7), L9 (it wrote `R6` alone, a part of the set); L6, L10, L11 and T2226-L5 green there
   and after. One Limit in issue 2226.
2. **F2: BUILT.** `slickprop::maybe_apply_then` notes the device shown before the question
   and tells `slickprop::unkept_say` whether the form went over; the sentence ends `was not
   kept` where it did and `was not written; it is still in the form` where it kept its
   device. Rows: T2226-B5 turned (the empty sheet: the new end; red first on the form as
   it stood), T2226-B3 as it was (a device of another cell: `was not kept`). Issue 2226's
   point 3 and its Limit say both ends.
3. **F3: NOT BUILT** (as ruled). One Limit line in issue 2226.
4. **F4: papers.** `## Join`: the bullet "R part 2 and JL" rewritten to what the code does
   (nothing at `Yes`; the lines or the comment at `Cancel`); the "not touched" list at the
   top no longer names `slickprop::ok` and `slickprop::on_selection_changed`; "did not
   foresee" 4 corrected (the status line holds the limits' sentence); issue 2226's Limit
   about the press's line corrected (written at the session's next logged command).
5. **F5: the look card.** Point (c) rewritten with a first step, "replace what is in
   `value`", and its start line, and GIVEN AS WRITTEN off screen at 1366x768 by generated
   presses and keys: every step did what the card says (`reh/c768.txt`). Points (a) and
   (b): NOT run as written, said so in the card with the reason for each.
6. **F6, F7.** The rows of ruling 1; one Limit line in issue 2202 (a form put low by hand
   moves up by more than it gained). Nothing built for F7.

Not touched: the two cards kept for the user (T-7, a count corrected at the loss of focus;
T-8, `Yes` at `Apply your changes to RA before switching?`).

### What I did not foresee

1. **The rows of ruling 1 could not use a second sheet.** My first cut loaded a second
   bench for them; the second xschem's door then refused every road, the plain ones too:
   RC's rule looks a line for more than one device up by its NUMBER, and a sheet loaded
   second in a session has other numbers than in a fresh xschem (the door's words: `a
   device named R[1:0] stands under number 5, but a line for more than one device is not
   looked up by name`). So the eight devices went onto the suite's one bench (its first
   load), after the five every older row names. For the join: a two-xschem row of a line
   for several devices needs a session that loaded its sheet once.
2. **A replay after the comment ends with nothing selected**, where the session has the
   devices selected: the sheets differ where the session's later `OK` wrote (as before the
   lines existed, and as ruled); said in issue 2226's Limits.
3. **The look card's point (a) cannot be given as written from point (c)'s state**: after
   the click on the block and `e` the session stood at something I did not read (the probe
   ended at its own bound). Not looked into further: no time left in the pass. The driver
   may want (a) typed by a later reader from a fresh start.
4. The suite's replay rows now say what the second xschem's door said where it does not
   answer 1 (a seventh word of the row, empty when green): it is how 1 was found.

### Runs after the last edit of a source file

The last edit of a source file was at 10:11 (`src/property_form.tcl`; no C, nothing
built, `make -C src -q` 0). All runs through `runset.sh`, the guard before each start
(`logs/set_K1.txt` to `set_K5.txt`, 10:16 to 10:22); the guard never waited in this pass.

| suite | `--nogui` | display (openbox) | `--logdir` |
|---|---|---|---|
| `test_count_word_own_count_2201` | PASS 7 | PASS 10 | PASS 11 |
| `test_form_after_prev_next_2202` | PASS 1 | PASS 12 | PASS 12 |
| `test_field_area_follows_screen_2203` | PASS 1 | PASS 7 | PASS 7 |
| `test_all_selected_says_2226` | PASS 1 | PASS 10 (skips: L1 to L11) | PASS 21 |
| RC's `test_replayed_form_line_finds_by_name_2228` | PASS 43 | PASS 54 | PASS 58 |
| RC's `test_replayed_form_line_keeps_cell_2168` | PASS 20 | PASS 31 | PASS 33 |

Once on the display: `test_limits_line_in_form_2167` 36, `test_form_stays_other_tab_2165`
37, `test_second_door_form_up_2166` 33, `test_form_frame_in_view_2155` 17,
`test_count_ceiling_2153` 53, `test_count_correction_said_2154` 30,
`test_window_opens_inside_screen_1955` 36, `test_device_limits` 43: all PASS.
`test_startup_quiz`: `--nogui` PASS 711, display PASS 796. `test_all_selected_says_2226`
at 1366x768 with `--logdir`: PASS 21; with no window manager on the display: PASS 10.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13t`: hcases 501 entries, dcases
467, both ending in `headless/test_no_untitled_litter`, dups 0; quiz complete, 514
questions, no duplicate; stray entries 0.

Reds on the way, rows' own: the first cut of the rows of ruling 1 (a second sheet: see
"did not foresee", 1) and a file name the second xschem could not open (`{...}.said`):
both in the suite file, before the form's Tcl was changed. The whole regression was not
run.

### Last figures of the last pass

- Clock (`date`, MST): start 10:01:52, end 10:23:34; the limit was 10:51:52. The guard's wait
  in this pass: 0 s.
- One process tree at a time; the long set as ONE task of the harness under `timeout 2700`,
  each suite under the runner's own bound inside it; no `setsid`, no `nohup`, no `kill`, no
  signal. Every start: `TMPDIR=/home/analog/t13/t`, `env -u DISPLAY AUDIT_DISPLAY=private`.
  The look probe's start ran past the harness's 180 s and went on as its task; it ended at
  its own bound (exit 3), and nothing else of mine ran beside it.
- `ps -eo pid,etimes,comm,args | /usr/bin/grep -E 'g13t/|t13/t/' | /usr/bin/grep -v grep` at
  the end: nothing of mine runs.
- Autosave files in `/home/analog/g13t`: 0 before the pass, 0 after. `/home/analog/t13/t`:
  empty. `/tmp/Xschem.log*`: newest time `12 04:53:52` before and after; 10 files.
- `/tmp/xschem_emergencysave_*`: 17970 folders before the pass, 18009 after. The 39 new
  ones are named `/tmp/xschem_emergencysave_tb_<letters>`, each holds `undo0`, and they
  appeared at 10:20 and 10:21, while my runs of RC's two suites and of the family ran: a
  suite of those leaves them. NOT removed, by the rule (list: `logs/emerg_newest.txt`).
- `git status --short`: 14 lines, as before the pass.
- Left in my folder (no `rm -r`): `reh/home.c768`, `last/`.

## The driver's own check (after the last pass), 10:36 on 12 December

Read by the driver: the last pass's source diff (`slickprop::restore_selection`, `slickprop::found_by_name`,
`slickprop::unkept_say` and the `yes` arm that calls it). Run by the driver in this copy, one start at a time,
each on the `--nogui` arm, a private display and `--logdir`, with a temp folder of its own: the item's four
suites, the two replayed-form-line suites (`test_replayed_form_line_finds_by_name_2228`,
`test_replayed_form_line_keeps_cell_2168`), the property form's family (`test_count_ceiling_2153`,
`test_count_correction_said_2154`, `test_form_frame_in_view_2155`, `test_form_stays_other_tab_2165`,
`test_second_door_form_up_2166`, `test_limits_line_in_form_2167`, `test_window_opens_inside_screen_1955`,
`test_device_limits`) and the fences (`test_startup_quiz`, `test_issue_stamp`, `test_no_untitled_litter`,
`test_home_isolation`, `test_registered_banner_1626`). Every run said PASS; the stamp check said ok; the
lists hold no stray entry; `make -C src` had nothing to do. No session log was written outside the temp
folder and no autosave file was left in the copy.
Not run by the driver: the whole regression (once, in the merge copy, before the landing); the look card's
points (a) and (b) as typed (the rehearsal after the landing types them from a fresh start).
