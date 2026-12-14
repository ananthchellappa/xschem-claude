# R14-F part 1: with a property form up (issues 2263, 2264, 2265 and 2266)

Item F, part 1, of the third batch of the twelfth round, built in `/home/analog/g14f` on the
landed head `fb0fa086e` (the brief was written against `c81bc62c2`). C and Tcl; `make -C src`
run once, serial (a header changed, so every file was compiled). Nothing committed. Part 2
(issues 2280 and 2281, `/home/analog/gbs15/R14/F/EXTRA.txt`) is NOT built: it was read, and
nothing here has to be taken back for it.

**Procs and C functions changed or added, by full name**

- `src/editprop.c`: added `edit_property_refused()` (the one question of the doors into the
  properties: issue 2166's question, moved here word for word, and issue 2263's second one);
  changed `edit_property()` (its first test is now the call of that function).
- `src/scheduler.c`: changed `xschem()`, the branch `edit_prop` (one call before it sets
  `slickprop_apply_scope`).
- `src/xschem.h`: the declaration of `edit_property_refused()`.
- `src/xschem.tcl`: changed `::form_up_say` (a second, optional word `other`; one condition);
  added `::property_form_up`, `::form_holds_question`; changed `::close_schematic_window` (one
  line before `hierarchy_close close`) and `::quit_xschem` (one line before the questions).
- `src/property_form.tcl`: added `slickprop::count_emptied`, `slickprop::count_emptied_say`;
  changed `slickprop::do_apply` (two places: the read before `xschem apply_properties`, the
  call after a write).
- **Added or changed in the repair pass** (the section `## Repair pass (part 1)` below):
  `src/xschem.tcl`: added `::form_line_say`, `::form_line_down`, `::form_holds_ask_say`;
  changed `::form_up_say` (one line more), `::property_form_up` (the list of titles),
  `::form_holds_question` (two more arguments, the rule of ruling R3),
  `::close_schematic_window` (one line more, before `close_without_a_word`), `::quit_xschem`
  (its one line: `$door` passed, the test of `$door` gone), `::ask_save` (ITEM G's proc: its
  first test, ruled by the driver's R5). `src/property_form.tcl`: added
  `slickprop::holds_typed`, `slickprop::press_line`; rewrote `slickprop::count_emptied` and
  `slickprop::count_emptied_say`; changed `slickprop::do_apply` (one variable),
  `slickprop::apply_now` (issue 2226's two lines became one call) and `slickprop::ok` (two
  lines more). No C changed in the repair pass; nothing was built again.
- **Added or changed in the last pass** (the section `## Last pass (part 1)` below):
  `src/xschem.tcl`: added `::form_line_gone` and `schpin::holds_typed`; changed
  `::property_form_up` (the title `Edit Pin` back in its list) and `::form_holds_question`
  (one line more for the pin's form; its answer 0 at the door's own question takes this
  issue's standing line down). `src/property_form.tcl`: changed `slickprop::after_apply`
  (issue 2266's sentence under the corrections' lines). No C changed; nothing built again.
- NOT changed (the neighbours'): `::ask_save`'s helpers, `::alert_`, `::tclcmd`,
  `::tclcmd_ok_button`, `ciw_exec` (item G); `::tab_ctx_cmd`, `::tab_line_log`,
  `::door_press_declined` and the other door-line procs (item C: called, not changed);
  `::hierarchy_ask`, `::hierarchy_close`, `::quit_ask_all`, `slickprop::limits_check`,
  `slickprop::maybe_apply_then`, `devlim::corrections`.

(`::ask_save` itself has one changed line since the repair pass, see above.)

What the first half changed under the brief's names: nothing I build on. `form_up_say`,
`close_schematic_window`, `quit_xschem`, `edit_property()`, the branch `edit_prop` and
`slickprop::do_apply` read at `fb0fa086e` as the brief describes them; `ask_save` has gained
issue 2267's two early returns and issue 2269's call, which do not touch its first line (`if
{[winfo exists .dialog]} return`), the cause of issue 2265.

## Last pass (part 1)

The last small pass, after the closing read (`/home/analog/gbs15/driver/verify14_F2.md`:
0 HIGH, 1 MEDIUM made by the repair pass, 5 LOW) and the driver's rulings L1 to L5
(`/home/analog/gbs15/R14/rulings14_F2.md`, 14 December 2026). Clock by `date`: started 00:35:26 MST on 14 December 2026; rows, the prepared change and the papers
written by 00:48; the chain's first start then waited behind the guard for 3000 s and its
second for 60 s (a whole regression of another copy held the machine); the runs went from
01:34:18 to 01:39:36; closed at 01:41:03. About 18 of the 45 minutes were my own work.
Tcl only: no C changed, nothing built again, nothing committed.

| ruling | what was done | where |
|---|---|---|
| L1 the title `Edit Pin` | **built**: back in the list of titles; rows E1, E2 red first | `property_form_up` |
| L1 the sibling (R3's rule for that form) | **BUILT** (the first of the ruling's two ways: seven lines of product code): a name or a direction typed into `Edit Pin` and not applied holds Ctrl-w (the form's own window), File > `Quit Xschem` and the main window's close button where it ends xschem, with R3's line; rows E3, E5 red first | `schpin::holds_typed`, one line in `form_holds_question` |
| L2 issue 2266's sentence at a press that corrects a number | **BUILT** (two lines): a line of its own under the corrections' lines, at `Apply` and at the `OK` issue 2167 keeps up; rows M4, M5 red first | `slickprop::after_apply` |
| L3 the line goes when its door goes through | **BUILT** (one proc of six lines, one call): the two lines that say `nothing was closed`, in the form's own line and in the status line; row G1 red first | `form_line_gone`, called in `form_holds_question` |
| L4 papers | card K16 (what the user no longer sees), cards K17 and K18 (how to undo), the receipt's two sentences on the pin's form, issue 2265's words (`Edit Pin`; a tab has no close button of its own), issue 2266's Limit on a press that corrects a number | this receipt, the two issue files |
| L4 "The same file in two tabs ... Not driven" | **TAKEN OUT** of issue 2265: not driven by me (the fixture is issue 2077's block tab; I did not make it in the time the ruling gives), and by the reader's reading the sentence was the other way round. Nothing is said of that case now | issue 2265, Limits |
| L5 rows | E1 to E5, G1, M4, M5; C8 (card K11 with the keyboard on the sheet) | the two suites |

**L1, the words.** No new sentence: under `Edit Pin` the doors say issue 2265's two lines
with that title, e.g. ``Close the form `Edit Pin` first: nothing was closed (Close)`` and
``Press OK or Cancel in the form `Edit Pin` first: nothing was closed (Close)`` (whole in
the Command window as for the instance's form). `Edit Pin` has no line of its own: status
line and Command window (issue 2265, Limits). "Holds something typed" is what that form's
Apply would write (`schpin::apply`'s own two tests): card K19.

**L2.** `slickprop::after_apply`, the branch for a press the limits corrected: the text of
`devlim::press_say` (two lines and the closing one, as before) with `slickprop::emptysaid`
appended as one more line. The status line is as before (issue 2167's short form); issue
2226's sentence is not added at such a press, as before.

**L3.** `form_line_gone` is called where `form_holds_question` answers 0 to the door's own
question with a form up (Ctrl-w's second asking, the Quit's one), not at Ctrl-w's first
asking (the `typed` part, after which the door may still be refused). It tests the text's
words by two patterns and touches nothing else: card K20.

**Rows, RED FIRST on the copy as it stood** (the rows written, the product untouched;
`/home/analog/gbs15/R14/F/logs/l0_gui_*`; the chain `/home/analog/gbs15/R14/F/last/chain.sh`
then applied the prepared change `last_product.patch` and ran the rest):
- `test_close_quit_say_form_up_2265`: `5 FAILED (29 passed)`: E1, E2, E3, E5, G1 (under
  `Edit Pin` the question was tried and nothing was said; with a name typed on a clean
  sheet the tab closed and the Quit took its last steps; the line stood after its door had
  closed the tab). Green as they stood, as meant: E4 (nothing typed: the tab closes) and C8.
- `test_empty_count_all_selected_says_2266`: `2 FAILED (13 passed)`: M4, M5 (the form's
  line held the three lines of the corrections and not this issue's sentence).

**Runs after the change** (`/home/analog/gbs15/R14/F/last/chain.out`, logs `l1_*`, `l1s_*`):
| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_other_form_door_says_2263` | ALL PASS (13) | ALL PASS (14) | ALL PASS (1) |
| `test_edit_prop_scope_asks_door_2264` | ALL PASS (9) | ALL PASS (9) | ALL PASS (1) |
| `test_close_quit_say_form_up_2265` | ALL PASS (34) | ALL PASS (36) | ALL PASS (1) |
| `test_empty_count_all_selected_says_2266` | ALL PASS (15) | ALL PASS (16) | ALL PASS (1) |
| `test_second_door_form_up_2166` | ALL PASS (33) | ALL PASS (33) | ALL PASS (1) |

- The two suites with new rows once more on the display arm at `AUDIT_SCREEN=1366x768x24`:
  2266 ALL PASS (15), 2265 ALL PASS (34): rows M4 and M5 hold that OK, Apply and Cancel
  are in view there with four lines in the form's line (the suite's own form).
- Beside them on the display arm, all PASS: `test_limits_line_in_form_2167` (36),
  `test_all_selected_says_2226` (10), `test_form_stays_other_tab_2165` (37),
  `test_pins_size_keys_2284` (126), `test_count_correction_said_2154` (30),
  `test_close_button_tab_asks_2050` (12), `test_block_tab_closes_without_a_word_2077`
  (21), `test_prop_form_readonly` (7).
- The fences on `--nogui`, all PASS: `test_selflog_grep_guard` (392), `test_issue_stamp`
  (102), `test_home_isolation` (123), `test_startup_quiz` (749),
  `test_registered_banner_1626` (10), `test_no_untitled_litter` (28).
- The regression's own start line for the four registered suites (`banner.sh`): 8 of 8
  exit 0, one whole line `OVERALL: ok (<n> checks)`, `RESULT:` the last non-empty line, no
  death marker.
- `check_lists.tcl`: `hcases` 535, `dcases` 515, both end on `test_no_untitled_litter`, no
  duplicate, the quiz bank complete with 552 questions. `issue_stamp.tcl`: `ISSUE-STAMP: ok
  (0 problems)`.
- The skips are the arms' own (the session-log rows on the arms without a log; the rows of
  a form on the arm without a display).

**The look card** `/home/analog/gbs15/R14/F/F1_look.md` is unchanged and was not typed
again: none of its thirteen steps shows the pin's form, a press that corrects a number, or
a door that goes through with the form up.

**Not done in the last pass.** The case of the same file in two tabs (above). No row with a
REAL key from the X server for card K11 (row C8 gives the sheet's window the keyboard and
hands the key to the editor as the suite's other rows do). The rows M4 and M5 ran at
1366x768 in the suite's own form, not in a copy of the user's settings. The whole
regression, the Before binary for the new rows, and the family beyond the suites named
above were not run again.

## Repair pass (part 1)

13 December 2026, 21:17 to 21:50:46 by `date` (35 minutes of the 90; the guard's waits:
none). The driver's rulings `/home/analog/gbs15/R14/rulings14_F1.md` on the second reading
`/home/analog/gbs15/driver/verify14_F1.md` (0 HIGH, 5 MEDIUM, 4 LOW), built in the order
R3, R1, R2, R4, R5; R6 is a Limit; R7. Tcl only.

| ruling | verdict | where |
|---|---|---|
| R3 (F5, older; U1): what is typed into the form is not lost at a close | **built** | `form_holds_question` (the `typed` rule), `slickprop::holds_typed`; `close_schematic_window`, `quit_xschem` |
| R1 (F2): a sentence nobody sees is not said | **built**: the form's own line | `form_line_say`, `form_up_say`, `slickprop::press_line`, `slickprop::apply_now`, `slickprop::ok` |
| R2 (F1): the read-only viewers | **built** | `property_form_up` |
| R4 (F3, U4): every field left empty | **built** | `slickprop::count_emptied`, `slickprop::count_emptied_say` |
| R5 (U3): the other doors that must ask | **built** (1 line in `ask_save`, a proc of 9 lines); File > `Open`, File > `Clear Schematic` and the way up driven | `form_holds_ask_say`, `ask_save` |
| R6 (F4): a typed line of several commands | **NOT built: a Limit** (issue 2265, Open 4) and a line under `## Join` | — |
| R7 F6 | as built; written in issue 2264 as a choice with the other option | papers |
| R7 F7 | **built for this issue's own lines**; NOT for issue 2166's line (card K14) | `form_line_down` |
| R7 F8, F9 | rows and papers, below | — |

**R3.** While the instance's form `Edit Properties` holds a change that was not applied
(`slickprop::is_dirty`) and nothing is unsaved, Ctrl-w, File > `Quit Xschem` (and Ctrl-q)
and the main window's close button where it ends xschem close nothing and say one line
(the words: card K9). With the sheet edited the line is the one first built, and the main
window's close button says it too (`then close the window again`). In
`close_schematic_window` the `typed` rule is asked BEFORE `close_without_a_word`, which
releases things. The read-only viewer holds nothing that can be written: 0 there.

**R1.** `form_line_say <long> <short>`: Command window, status line, and
`slickprop::limits_line $short`, which writes the form's own line where the form is the
instance's (or its read-only viewer) and does nothing under another form. `form_up_say`
writes its line there too when the instance's form is up (issue 2263). Issue 2266's short
sentence is kept by `slickprop::count_emptied_say` (`slickprop::emptysaid`) and written by
`slickprop::press_line` after an `Apply`, and after the `OK` that issue 2226 keeps up
(both short sentences then, issue 2226's first). At a plain `OK` the form is gone: the
status line and the Command window are all there is (issue 2266, Open 2).

**R2.** `Properties (read-only)` and `Pin (read-only)` are in `property_form_up`'s list.
(CORRECTED IN THE LAST PASS, ruling L1: this paragraph said "`Edit Pin`, a title no form
has, is out of it". That was untrue. `Edit Pin` is the title of `schpin::edit_form`, the
form of a pin PLACED on a sheet; `Edit Pin properties`, told by the pattern, is the form
of a SYMBOL's pin. The repair pass took the title out and the doors were silent under that
form again; the last pass put it back, with rows E1 and E2.) The viewer of an instance has
a line of its own; `Pin (read-only)`, `Edit Pin` and the forms that wait have none: status
line and Command window.

**R4.** No rule of the device limits is read any more: every attribute the shown device had
and the edit leaves empty, that a device OTHER than the shown one among the write's targets
has set, is named; several in one sentence. The engine's target list is asked once per
press (it was once per count attribute).

**R5.** `ask_save` returned at once when `.dialog` existed; it now calls
`form_holds_ask_say $ask` first, which says the line when the window in the box's place is
a property form, and nothing when it is the box itself or another form. One road is left
silent by name: `close_schematic_window button` (the main window's close button where it
closes the tab in front: issue 2050's road; row K4).

**R6, not built.** `door_press_declined`'s branch for a typed line of several commands
writes the commands before the door (`door_typed_first`, which walks the call frames and
keeps `::door_typed_rest`) and the comment; the commands behind a door that returned have
not run when the door is refused, and a second door in the same line calls the proc again.
That is not 15 lines and it is the replay door's item's proc. Limit: issue 2265, Open 4.

**R7 F7.** `form_line_say` binds `form_line_down` to the form's end: the status line's copy
of THIS issue's sentences comes down when the form is closed, if the window in front still
reads it (row C7). `Close the form that is open first` is issue 2166's line: its standing
after the form closed is that issue's Open 4, whose recommendation is `leave`, taken under
the user's words of 10 December; it is left (card K14).

### Rows, each red first

Written before the code and run on the copy as it stood (`logs/r0_gui_*`): 2265 `10 FAILED
(14 passed)`: C3 (turned: it had pinned the silent close), K3 (turned: it had pinned the
silent close button), P1, P2, O1, O2, V1, Q6, Q7 and W2 (W2 by its own expectation, put
right: it is green on the code as it stood); 2263 `1 FAILED (12 passed)`: V1; 2266 `3
FAILED (10 passed)`: M1, M2, M3. Rows O3, K4 and C7 were added after the code: O3 and C7
are red and K4 green against the binary of `/home/analog/g14wb` (`logs/rb_gui_*`: 2265 `20
FAILED (7 passed)`, 2263 `9 FAILED (4 passed)`, 2266 `8 FAILED (5 passed)`; that tree's
status empty before and after).

| row | what it drives |
|---|---|
| C3-2265 (turned) | nothing unsaved, a note typed in the form, Ctrl-w: nothing closes; the line in the three places |
| C5-2265 | the same with NOTHING typed: the tab closes as before |
| C6-2265 | the form of the FIRST tab holds a note, Ctrl-w in a second tab with nothing unsaved: that tab closes as before |
| C7-2265 | after the refused Ctrl-w, `Cancel` in the form: the status line no longer reads the line |
| Q6, Q7-2265 | nothing unsaved, a note typed: File > `Quit Xschem`, and the main window's close button's road: xschem does not end (the Quit's last two commands are held back and counted for these rows) |
| K3-2265 (turned) | the main window's close button's road with the tab edited says the Quit's line (`close the window again`) |
| K4-2265 | `close_schematic_window button` (issue 2050's road) is as it was |
| P1, P2-2265 | the viewer `Properties (read-only)`: the Quit with the edit in another tab; Ctrl-w on a sheet edited and then made read-only |
| O1, O2, O3-2265 | File > `Open`, File > `Clear Schematic`, the way up from an edited block |
| V1-2265, V1-2263, M3-2266 | the form's own line: drawn, inside the form, on the screen (the eye's place) |
| W2-2265 | separate windows, File > `Quit Xschem` picked in the first window's menu |
| M1, M2-2266 | `mult` emptied; `mult` and `ns` emptied in one press |

Not written: a row for the hand's click with something typed (the form's own box `Apply
your changes ... before switching?`, part 2's ground: the second reader drove it); a row
for a typed line of two commands (R6 is not built, and a row would pin the Limit).

### Runs after the repair (every start behind the guard; logs `logs/f1_*`, verdict lines `f1_gui.out`, `f1_logdir.out`, `f1_nogui.out`)

**Every verdict PASS; no FAIL, no TIMEOUT; no wait at the guard.**

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_other_form_door_says_2263` | 13 | 14 | 1 |
| `test_edit_prop_scope_asks_door_2264` | 9 | 9 | 1 |
| `test_close_quit_say_form_up_2265` | 27 | 29 | 1 |
| `test_empty_count_all_selected_says_2266` | 13 | 14 | 1 |
| `test_second_door_form_up_2166` | 33 | 33 | 1 |

(The four and issue 2166's were run once more on the display arm after the last change
of a comment in `src/property_form.tcl`: the same figures, `logs/f2_gui_*`.)

The family, from the second reader's grep of the changed procs over `tests/`
(`/home/analog/gbs15/R14/Fv/family_grep.txt`), and the fences:

- **display arm, 40 suites, 40 PASS** (21:31:57 to 21:37:21): the five above and
  `test_all_selected_says_2226` 10, `test_block_tab_closes_without_a_word_2077` 21,
  `test_close_button_quits_1997` 15, `test_close_button_tab_asks_2050` 12,
  `test_close_entries_follow_ctrl_w_2107` 16, `test_close_other_window_1720` 137,
  `test_count_correction_said_2154` 30, `test_count_word_own_count_2201` 10,
  `test_ctrl_w_asks_while_bench_runs_2200` 21, `test_device_limits` 43,
  `test_editprop_preserve`, `test_field_area_follows_screen_2203` 7,
  `test_form_after_prev_next_2202` 12, `test_form_frame_in_view_2155` 17,
  `test_form_stays_other_tab_2165` 37, `test_given_up_doors_leave_comment_2192` 5,
  `test_key_mark_own_window_2078` 36, `test_limits_line_in_form_2167` 36,
  `test_log_lines_replay_as_the_session_went_2232` 8,
  `test_more_sentences_in_status_line_1988`, `test_move_given_up_at_quit_and_way_up_2113`
  231, `test_new_tab_door_writes_its_line_2171` 8, `test_prop_form_name_scope_1789`,
  `test_prop_form_readonly` 7, `test_quit_asks_again_1998` 34, `test_quit_asks_first_1978`
  38, `test_quit_names_the_tab_2104` 13, `test_quit_second_press_2051` 17,
  `test_replayed_form_line_finds_by_name_2228` 54,
  `test_replayed_form_line_keeps_cell_2168` 31, `test_replayed_quit_line_asks_2169` 32,
  `test_session_ending_in_replay_writes_line_2233` 11, `test_shape_setprop_log`,
  `test_tab_close_under_quit_form_2105` 16, `test_pins_size_keys_2284` 126.
- **`--logdir`, 21 suites, 21 PASS** (21:42:39 to 21:46:30): the five above and 2201 11,
  2226 21, 2228 58, 2200 23, 2165 37, 2051 17, 2105 17, 2233 12, 2171 44, 2050 12, 2192
  32, 2232 62, 2169 32, 2168 33, 1997 15, 2167 38.
- **`--nogui`, 20 suites, 20 PASS** (21:46:30 to 21:49:40): the five above (1 each) and
  the fences `test_selflog_grep_guard` 392, `test_issue_stamp` 102, `test_home_isolation`
  123, `test_startup_quiz` 749, `test_registered_banner_1626` 10,
  `test_suite_watchdog_1403` 40, `test_no_untitled_litter` 28,
  `test_ase_saved_results_1705` 85, `test_ase_simchoice_1395` 31,
  `test_fluid_capture_1817`; `test_quit_without_display_2106` 13,
  `test_exit_without_display_keeps_autosave_2173` 13, 2201 7, 2228 43,
  `test_device_limits` 31.
- **`skip:` lines**: display arm `L1-2263`, `L1-2265` (with L2), `T2266-L1` (the session
  log is off there; they run on `--logdir`); `--logdir`: `S2200-N2`, `R2232-U4`;
  `--nogui`: every row of the four suites but their one N or Z row (no display: no form).
- **The regression's own start line** for the four registered suites (my copy of the
  second reader's `banner.sh`; raw output `/home/analog/gbs15/R14/F/bannerd/banner/`):
  without a display (`--nogui --pipe -q --nolog`) and on a display with `--logdir`: 8 of
  8: exit 0, one whole line `OVERALL: ok (<n> checks)`, `RESULT:` the last line, no death
  marker.
- `tclsh /home/analog/gbs15/R14/check_lists.tcl /home/analog/g14f`: `hcases` 535, `dcases`
  515, both end on `test_no_untitled_litter`, no duplicate, the bank complete (552
  questions). `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- On the code before (the binary of `/home/analog/g14wb`), display arm, the rows of the
  last state: 2263 `9 FAILED (4 passed)`, 2265 `20 FAILED (7 passed)`, 2266 `8 FAILED (5
  passed)` (`logs/rb_gui_*`).

### The look card and the rehearsal (ruling R1: each sentence in view without raising the Command window)

`/home/analog/gbs15/R14/F/F1_look.md`, 13 steps, typed once as written at 1366x768 and once
at 1920x1080 in a copy of the user's settings (`look/up.sh`, `look/look.tcl`; real pointer
and keys through XTEST on a private Xvfb, the second reader's helper copied into my folder;
records `look/out/l3.txt`, `l4.txt`; pictures `look/shots/l3_step*.png`). At both sizes:

| after | the form's own line | status line | Command window's last line |
|---|---|---|---|
| Ctrl-w, nothing unsaved, a name typed | IN VIEW (root y 279): ``Press OK or Cancel in the form `Edit Properties` first: nothing was closed (Close)`` | root y 1099: under the edge | under the main window |
| File > `Quit Xschem`, the same state | IN VIEW: ``... (Quit)`` | under the edge | under the main window |
| the main window's close button | IN VIEW: the same | under the edge | under the main window |
| Ctrl-w, the sheet edited | IN VIEW: ``Close the form `Edit Properties` first: nothing was closed (Close)`` | under the edge | under the main window |
| File > `Open`, the sheet edited | IN VIEW: ``Close the form `Edit Properties` first: a question could not be asked, nothing was done`` | under the edge | under the main window |
| `q` on a wire | IN VIEW: `Close the form that is open first` | under the edge | under the main window |
| `Apply` with `mult` emptied under `All Selected` (`look/out/c1.txt`, `c2.txt`, a copy of the block) | IN VIEW (root y 642 of 768, y 954 of 1080): ``mult taken off 3 devices: ...`` | under the edge | under the main window |

The first two starts of the rehearsal were faults of the card and the probe, both run
again: the first draft clicked the source `V1`, which is at root y 794 of 768 at the start
view (the click fell on a pin; `q` gave the pin's viewer); and one start stood at the
probe's 75 s deadman after the Tip of the day was closed by its corner (the probe now
presses its `Close`). The first part's finding F1 below said "the Command window is on the
screen and has every sentence": it is mapped there and lies under the main window, as the
second reader measured; that finding is corrected below.

### What changed that nobody asked for, in the repair pass

1. The form has ONE line: a sentence of this item replaces a sentence that stood there
   (a count the limits corrected, issue 2167; issue 2226's sentence after an `Apply`), and
   stays until the form says something else or closes.
2. After an `OK` that issue 2226 keeps up, the form's line shows issue 2226's short
   sentence AND issue 2266's (it showed the first alone).
3. `ask_save` speaks at EVERY door that asks through it while a property form is in its
   place (the three driven, any other caller: read, not driven), with one generic
   sentence that quotes the question's first line.
4. The second tip of `Closing a tab` and the tip of issue 2226 had proofs that quoted lines
   this pass changed: the first is re-pointed (`[form_holds_question quit $door]`), and
   issue 2226's own line in `slickprop::ok` is kept word for word so that its proof holds.
5. The tips: `form-typed-not-lost-at-close` is new (topic `Closing a tab`, now 4);
   `propform-empty-count-says` and `other-form-door-says-line` say the new places.

### Not done in the repair pass

- R6 (above). The Quit with nothing unsaved and NOTHING typed is not a row (it ends xschem).
- The forms that wait and hold typed text at the menu's Quit with nothing unsaved (issue
  2265, Open 3): not built, the ruling names `slickprop::is_dirty`.
- The Before binary was not run on `--logdir` and `--nogui` for the new rows (display arm
  only). `test_level_file_of_another_session_1999` was not run again (it leaves 50
  emergency folders in `/tmp` per run and reads nothing this pass changed).
- The whole regression. The look card's step 13.

## Cards

The four cards of the item, each answered by its recommendation under the user's words of 10
December 2026 ("just go with your recommendation for all"):

| card | verdict | where |
|---|---|---|
| W14 `older-with-the-instances-form-up-q-or-properties-edit-...` -> `say` | **built**; since the repair pass also in the form's own line | issue 2263 |
| W16 `older-a-typed-xschem-edit-prop-selected-...` -> `build` | **built** (driven first: the typed command DID change `Apply to`) | issue 2264 |
| W17 `older-with-a-property-form-up-ctrl-w-...` -> `build` | **built: the LINE**, at Ctrl-w, File > `Quit Xschem` with its key, the main window's close button where it ends xschem; the read-only viewers; a form that holds a change on a sheet with nothing unsaved; the other doors of `ask_save` | issue 2265 |
| O7 `edit-properties-an-empty-word-as-the-count-...` -> `say` | **built: the sentence only** (ruling 4), for every field left empty (ruling R4) | issue 2266 |

**The choices made for the user while building** (each: what was asked; what was chosen; the
other options; how to undo). K1 to K10 are the first part's D1 to D10 as they stand after
the repair pass; K11 to K18 are the repair pass's.

- **K1 (issue 2263).** Asked: the line for a text, a wire or a shape under the instance's
  form. Chosen: also with nothing selected (the sheet's own property). Other: `leave` that
  door silent. Undo: one test on an empty selection in `edit_property_refused()`
  (`src/editprop.c`), row D5 turned.
- **K2 (issue 2265).** Asked: "ask as ever, or say one line that names the form". Chosen:
  the line. Other: the question raised over the form (it would save or drop the sheet
  without the form's typed text). Undo: none short; the other way is another build.
- **K3 (issue 2265; ruled R2).** Asked: which forms are "a property form". Chosen: the
  instance's form, a text's, a wire's, a shape's and a placed pin's, `Text input`, and the
  two read-only viewers. Other: every window in the question's place, whatever its title
  (issue 2265, Open 2). Undo: the list of titles in `property_form_up`.
- **K4 (issue 2265).** Asked: nothing (found). Chosen: a typed `close_schematic_window`
  refused by the line is a comment in the session log (it was a live line that a replay ran
  as a close). Other: leave the live line. Undo: the two `door_press_declined
  close_schematic_window` calls in `close_schematic_window`, row L2 turned. Its Limit: K15.
- **K5 (issue 2266).** Asked: the sentence under `All Selected`. Chosen: also under `All
  (same symbol)`, with that setting's name. Other: `All Selected` alone. Undo: the word
  `all` out of the test in `slickprop::do_apply`, row F8 turned.
- **K6 (issue 2266; ruled R4).** Asked: "the count field". Chosen: every field left empty;
  the number is the devices that had one of those attributes and lost it, the shown one
  included; said only when a device other than the shown one has it. Other: the count
  attributes of the limits alone (the first part's build); the count of devices written.
  Undo: the two procs `slickprop::count_emptied*`.
- **K7 (issue 2266; ruled R1).** Asked: where the sentence is said. Chosen: at `OK` and at
  `Apply`; Command window and status line; at `Apply` also the form's own line; at `OK`
  the form closes as before. Other: the form stays up at such an `OK` (issue 2266, Open
  2); the Command window raised. Undo: `slickprop::press_line` and its two calls.
- **K8 (issue 2264).** Asked: nothing (found). Chosen: a refused `xschem edit_prop <scope>`
  answers nothing and raises nothing, as the door does. Other: a Tcl error for a script to
  catch. Undo: the one line in the branch `edit_prop` (`src/scheduler.c`).
- **K9 (all four): THE WORDS, each as the product says it** (long form in the Command
  window; short form in the status line and, under the instance's form, in the form's own
  line). The cards ask for "one line that names the form" and "one sentence".
  - Issue 2263, 2264: issue 2166's own line, unchanged: `Close the form that is open first`.
  - Issue 2265, a question to ask: ``Close: nothing was closed, because the question about
    the unsaved changes cannot be asked while the form `Edit Properties` is open. Close
    that form first, then press Ctrl-w again.`` / ``Close the form `Edit Properties`
    first: nothing was closed (Close)``. At the Quit `Quit:` ... `then quit again.` /
    `(Quit)`; at the main window's close button `Quit:` ... `then close the window again.`
  - Issue 2265, NEW (R3), nothing unsaved and the form holds a change: ``Close: nothing was
    closed, because the form `Edit Properties` holds a change that was not applied. Press
    OK or Cancel in that form first, then press Ctrl-w again.`` / ``Press OK or Cancel in
    the form `Edit Properties` first: nothing was closed (Close)`` (the same three endings
    and `(Quit)`).
  - Issue 2265, NEW (R5), another door's question: ``The question `save file?` cannot be
    asked while the form `Edit Properties` is open, so nothing was done. Close that form
    first, then do it again.`` / ``Close the form `Edit Properties` first: a question could
    not be asked, nothing was done`` (the quoted words are the question's own first line).
  - Issue 2266, one field: ``Edit properties: mult was left empty with `Apply to` on `All
    Selected`, so mult was taken off 3 devices (R1, R2, R3). Undo (u) puts it back.`` /
    ``mult taken off 3 devices: the field was empty and `Apply to` is on `All Selected` (u
    undoes it)``.
  - Issue 2266, NEW (R4), several fields: ``Edit properties: mult and ns were left empty
    with `Apply to` on `All Selected`, so they were taken off 3 devices (RA, RB, RC). Undo
    (u) puts them back.`` / ``mult and ns taken off 3 devices: the fields were empty and
    `Apply to` is on `All Selected` (u undoes it)`` (three fields: `a, b and c`; more: `a,
    b, c and 2 more`).
  Other: any other wording. Undo: the strings in `form_holds_question`,
  `form_holds_ask_say`, `slickprop::count_emptied_say` and the suites' `SAY*` / `SW*` procs.
- **K10 (issues 2226 and 2266).** Asked: nothing (found). Chosen: when one press says both
  sentences the status line ends on issue 2266's; the form, which issue 2226 keeps up,
  shows both in its line. Other: issue 2226's last. Undo: the order of the two calls in
  `slickprop::do_apply`.
- **K11 (R3).** Asked: "Ctrl-w ... close NOTHING" while the form holds something typed.
  Chosen: at Ctrl-w only when the form is of the window the key would close; a tab beside
  it with nothing unsaved closes as before (nothing typed is lost; row C6). Other: every
  Ctrl-w refused while any form holds a change. Undo: the argument of
  `slickprop::holds_typed` in `form_holds_question` (0 instead of the test of `close`).
- **K12 (R3).** Asked: "a property form HOLDS SOMETHING TYPED (`slickprop::is_dirty`)".
  Chosen: the instance's form `Edit Properties`, by that proc; not its read-only viewer
  (nothing can be written there); not the forms that wait (`Enter text`, `Edit <kind>
  properties`, `Text input`), which cannot tell (issue 2265, Open 3). Other: refuse the
  menu's Quit under every waiting property form. Undo: `slickprop::holds_typed`.
- **K13 (R5).** Asked: one rule in `ask_save`. Chosen: built there (item G's proc: one
  changed line), with ONE road left silent by its name in the call stack,
  `close_schematic_window button` (issue 2050's road, which the pass was told not to
  touch). Other: speak there too. Undo: the first test of `ask_save`; the `for` line in
  `form_holds_ask_say` for the exemption alone.
- **K14 (R7 F7).** Asked: the line cleared from the status line when the form closes.
  Chosen: built for issue 2265's sentences; NOT for `Close the form that is open first`,
  whose standing after the form closed is issue 2166's Open 4 (`leave` recommended, and
  taken under the user's words). Other: clear that line too (it decides issue 2166's Open
  4 as `clear`). Undo: the `bind` line in `form_line_say`.
- **K15 (R6).** Asked: the typed line taken apart at the door if about 15 lines. Chosen:
  NOT built (above): a Limit, issue 2265 Open 4, and the join's line. Other: build it in
  `door_press_declined` with the replay door's item.
- **K16 (R1).** Asked: the sentence in the form's own line. Chosen: the form has one line
  and the newest sentence stands in it, in place of one that stood there. WHAT THE USER
  THEN NO LONGER SEES (the closing read's F4, measured by its probe `count3.tcl`, variant
  M): after the `OK` that issue 2226 keeps up, the form's line holds that issue's
  instruction (show one of the unwritten devices with Prev or Next and apply there); one
  refused Ctrl-w then puts this issue's line in the form's line AND in the status line,
  and issue 2226's instruction is left in the Command window alone. The same holds for a
  correction's line of issue 2167. Other: both, one under the other. Undo: none short
  (`slickprop::limits_line` holds one text).
- **K17 (R2).** Asked: "any property form in the question's place, the read-only ones
  too". Chosen: `Pin (read-only)` is told by title like the others and has no line of its
  own; `Pin properties (read-only)`, the viewer of a device's pin, is a window of its own
  and not in the question's place: not told. Other: none needed. Undo: the word `{Pin
  (read-only)}` in the list of titles in `property_form_up`.
- **K18 (R3).** Asked: the main window's close button. Chosen: where it ends xschem
  (`quit_xschem {} close`). Where it closes the tab in front (another tab is open) it
  takes issue 2050's road and is left as it was, also with a form that holds a change.
  Other: the `typed` rule there too (it touches the road beside issue 2050's open ruling).
  Undo: the argument `$door` of the one line in `quit_xschem` back to the test `$door eq
  {}` (the main window's close button then ends xschem under the form as before).
- **K19 (L1, the last pass).** Asked: R3's rule for the form `Edit Pin` if about 12 lines.
  Chosen: built (seven lines of product code): "holds something typed" is what that form's
  own Apply would write, a name that differs and is not empty, or another direction (a
  name left EMPTY is not written by Apply and does not hold the door). Other: any
  difference in the field. Undo: the one line of `schpin::holds_typed` in
  `form_holds_question`.
- **K20 (L3, the last pass).** Asked: this issue's standing line taken down when its door
  goes through. Chosen: the two lines that say `nothing was closed`, at the answer 0 of
  the door's own question (Ctrl-w's second asking; the Quit's one); the line of ruling R5
  (`a question could not be asked, nothing was done`) stays: it speaks of another door.
  Other: every line of this issue. Undo: the call of `form_line_gone` in
  `form_holds_question`.

## What is built

(The first part, as it was handed back at 20:25 on 13 December. Where the repair pass
changed a rule, a list or a row count, the section `## Repair pass (part 1)` above holds:
the forms told, the fields that say the sentence, the main window's close button, the
places of each sentence, and the suites' figures.)

**2263.** `edit_property_refused()` asks `form_up_say edit` as before and then, for the door
`edit` only, reads the selection: one pin of a device (its viewer is a window of its own) and
any selection with a device in it are let through; everything else asks `form_up_say edit 1`,
which says the line also when the form that is up is the instance's. Today, measured: the
form of a text was asked for and FAILED (the row's record `{1 1}`: one asking, one failure),
the form of a wire, a rectangle and the sheet's own property was asked for and returned
(`{1 0}`); nothing was said.

**2264.** The branch `edit_prop` calls `edit_property_refused(0)` after it has checked the
word and before it sets the setting; refused, it answers nothing. `edit_property(0)` then
asks the same question a second time when the door is open (it answers 0 and says nothing).
Today, measured (the card said "not driven"): under a text's and a wire's form `current`
became `selected` / `all`, and the next form of two devices came up on `All Selected` / `All
(same symbol)`.

**2265.** `form_holds_question close|quit`: 1 when `property_form_up` names a form (by the
title of `.dialog`: `Edit Properties`, `Enter text`, `Edit * properties`, `Edit Pin`, `Text
input`) AND the door has a question that cannot come (the door's own reading: this window's
`hierarchy_unsaved_sheets` less the carried ones; at a Quit also `xschem get
unsaved_elsewhere` of the other windows). It says the sentence (Command window, tag `error`;
status line through `xschem::field_say`) and the door returns after `door_press_declined`.
WHICH OF THE CARD'S TWO WAYS, and why: the line. "Ask as ever" needs `ask_save` to make its
window beside a form (it is item G's proc), and a question over a form that holds unwritten
text saves or drops the sheet without that text and closes the form's tab; the line loses
nothing and is 2 lines at the doors. Today, measured: `ask_save` was called, returned at
once, the door read a Cancel; with the edit in another tab the Quit brought that tab in front
and back.

**2266.** `slickprop::count_emptied` (before the write, under `All Selected` and `All (same
symbol)`): for each token of a `count` rule that the shown device had and the edit leaves
empty, the names of the devices of the engine's own target list (`xschem highlight_scope
<scope> <id>`) that have the token; nothing unless a device OTHER than the shown one has it.
`slickprop::count_emptied_say` after a write (`did == 1`). What is written is untouched: the
call of `xschem apply_properties` and its arguments are as they were (row Z1 on both arms,
rows F3 to F6).

### Rows, and how each was seen red

The four suites were run on the unrepaired code twice: first in this copy before any change
(`/home/analog/gbs15/R14/F/red_226[3-6]_gui.log`), and at the end, with every row of the last
state, against the binary of `/home/analog/g14wb` (`XSCHEM=/home/analog/g14wb/src/xschem
tests/headless/run_suites.sh ...`, logs `/home/analog/gbs15/R14/F/logs/before_*`; that tree's
`git status` is empty before and after).

| suite | red on the code before | green there (they pin what did not change) |
|---|---|---|
| `test_other_form_door_says_2263` | D1 to D8; L1 (`--logdir`: 1 live `xschem edit_prop`, 0 comments); N2263-0 (`--nogui`) | K1 to K3, U1 |
| `test_edit_prop_scope_asks_door_2264` | S1 to S5, T1 | K1 to K3, N2264-0 |
| `test_close_quit_say_form_up_2265` | C1, C4, Q1 to Q4, T1, W1; L2 (`--logdir`: 1 live `close_schematic_window`); N2265-0 | C2, C3, Q5, K1 to K3, L1 |
| `test_empty_count_all_selected_says_2266` | F1, F2, F7, F8, F9 | Z1, F3 to F6, L1 |

Rows N2263-0 and N2265-0 are red on the code before only because the question they ask is
not there (`wrong # args`, `invalid command name`): they pin what the new procs answer
without a display, not a defect of before.

Row I4 of `test_second_door_form_up_2166` pinned the old silence; it is turned in the same
change (the line, and the Command window's record), with its reason beside it.

Counts on the code before, with the rows of the last state, display arm: 2263 `8 FAILED (4
passed)`, 2264 `6 FAILED (3 passed)`, 2265 `8 FAILED (6 passed)`, 2266 `5 FAILED (5 passed)`.

### The three arms, the last pass

One pass over 31 suites on each arm, 19:49:46 to 20:07:10 (verdict lines in
`/home/analog/gbs15/R14/F/fin.out`, whole logs in `logs/fin_<arm>_<suite>.log`). After it
rows F9 (2266), D8 (2263) and W1 (2265) were added, so those three suites were run again
on the three arms (`logs/g5_*`, `logs/g7_*`, `logs/g9_*`) and their figures below are of
those runs; the fences that read the tree's text were run again last of all (`logs/g10_*`). **Every verdict is PASS;
no FAIL, no TIMEOUT**; two suites that need Tk skip themselves on `--nogui`.

| suite | display | `--logdir` | `--nogui` |
|---|---|---|---|
| `test_other_form_door_says_2263` (new) | 12 | 13 | 1 |
| `test_edit_prop_scope_asks_door_2264` (new) | 9 | 9 | 1 |
| `test_close_quit_say_form_up_2265` (new) | 14 | 16 | 1 |
| `test_empty_count_all_selected_says_2266` (new) | 10 | 11 | 1 |
| `test_second_door_form_up_2166` (row I4 turned) | 33 | 33 | 1 |
| `test_count_word_own_count_2201` | 10 | 11 | 7 |
| `test_all_selected_says_2226` | 10 | 21 | 1 |
| `test_replayed_form_line_finds_by_name_2228` | 54 | 58 | 43 |
| `test_ctrl_w_asks_while_bench_runs_2200` | 21 | 23 | 2 |
| `test_quit_asks_first_1978` | 38 | 38 | 23 |
| `test_form_stays_other_tab_2165` | 37 | 37 | 0 |
| `test_quit_second_press_2051` | 17 | 17 | 0 |
| `test_tab_close_under_quit_form_2105` | 16 | 17 | 0 |
| `test_session_ending_in_replay_writes_line_2233` | 11 | 12 | 2 |
| `test_new_tab_door_writes_its_line_2171` | 8 | 44 | 8 |
| `test_close_button_tab_asks_2050` | 12 | 12 | 0 |
| `test_level_file_of_another_session_1999` | 89 | 89 | 58 |
| `test_selflog_grep_guard` | 392 | 396 | 392 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 833 | 833 | 748 |
| `test_ase_saved_results_1705` | 98 | 98 | 85 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_fluid_capture_1817` | PASS | PASS | PASS |
| `test_suite_watchdog_1403` | 40 | 40 | 40 |
| `test_no_untitled_litter` | 29 | 29 | 28 |
| `test_op_annot` | 493 | 494 | 486 |
| `test_shape_setprop_log` | PASS | PASS | SELF-SKIP (no Tk) |
| `test_editprop_preserve` | PASS | PASS | SELF-SKIP (needs Tk) |
| `test_arm_need_2239` | 21 | 21 | 16 |

The `skip:` lines (a skip is a row that did NOT run on that arm):

- the four new suites, display arm: `L1-2263`, `L1-2265` (and L2), `T2266-L1`: "the session
  log is off on this arm (run with --logdir)"; they run on `--logdir`. On `--nogui` every
  row but the one N or Z row of each suite: "no display: no form comes up".
- `--logdir`, the whole leg: two lines, `S2200-N2` (the door of the key with no display)
  and `G1` of `test_no_untitled_litter` (not started by `tests/run_regression.tcl`).
- display arm, the other suites: the rows L of 2201, 2226, 2228, 2200, 2105, 2233 and 2171
  (they need the session log), `S2200-N2`, `G1`, `W23` of `test_op_annot`.
- The whole regression was not run (the brief leaves it to the driver).

### One key further on (points 110, 111)

- 2263, row D8 (added after the last pass): a line, an arc and a polygon, each selected
  alone (the count of what is selected is read at the door), by `q`: the line; red before.
- 2263, row U1: after the refused door for the text ALPHA the Delete key takes ALPHA alone
  (the texts read by content), `u` brings it back, the form's `OK` writes the typed note into
  x1 and not into x2.
- 2264: after each refused command the next form of two devices is opened by `q` and its
  `Apply to` box is read (`Only Current`).
- 2265, rows C2 and Q5: the cure followed in the state the refusal left (`Cancel` in the
  form, the door again): the question comes; `No` closes the tab, `Cancel` closes nothing;
  the two files are compared with what was written (unchanged in every row).
- 2266, row F1: the key `u` on the sheet gives all five counts back, the redo takes them off
  again, `u` again.
- The session log given again in a FRESH xschem was not driven: the lines this item writes
  are comments (`# declined: ...`), and the one live line of issue 2266's road (`xschem
  apply_properties ...`) is given again in the same process (row L1), as issue 2201's suite
  does.

### The typed second door (point 112)

Row T1-2265: Ctrl-w refused with its line, then `quit_xschem` entered in the Command window:
refused with the Quit's line, nothing closed, no question tried. Row T1-2264: the command
entered twice in the Command window while the text's form waits: refused twice.

### The rehearsal in the user's form (`/home/analog/gbs15/R14/F/reh/`: `start.sh`, `reh.tcl`, `a768.txt`, `b768.txt`, `a1080.txt`)

The start line's own exec (`--script sky130A/cadence_style_rc`, `--norecent`, `--logdir` in my
folder), HOME a copy of the settings copy `/home/analog/gbs15/R10/A/home0`, a COPY of the
bandgap bench and block in my folder, private Xvfb with openbox, 1366x768 (twice) and
1920x1080. What it showed:

- 2263: a hand's click on a wire's middle, `q`: the line, in the Command window (its last
  line) and in the status line. A click on a text, Properties > `Edit`: the same. The cure
  (`Cancel`, then `q`): `Enter text` comes. The FIRST run clicked 10 units from a device's
  pin: with the user's pin selection that selects the PIN, and `q` then opens the pin's
  viewer (no line is due; the issue's Limits say it).
- 2264: `Enter text` waits, `xschem edit_prop selected` entered in the Command window:
  `Apply to` `current -> current`, the line said; the next form of V1 and V3 shows `Only
  Current`.
- 2265: an edit, the form of V1 with `0.5` typed, Ctrl-w (the user's keys close with it
  too): the sentence, the form and `0.5` stay; File > `Quit Xschem`: the Quit's sentence,
  xschem lives. The cure: `Cancel`, Ctrl-w: the box `Ask Save` (`Schematic "tb_bandgap.sch"
  has unsaved changes.`), its three buttons on the screen at both sizes; `Cancel` there.
- 2266: R1, R2, R3 of the block copy given 2, 3, 7 in memory, `All Selected`, `ns` emptied,
  Return: the form closes, the Command window's last line is the whole sentence (`... taken
  off 3 devices (R1, R2, R3) ...`); `u` on the sheet: 2, 3, 7.
- **Where the sentences stand in that layout**: the status line is NOT on the screen at
  either size (the saved main window is 1307x1040; item T's rehearsal measured the same:
  issue 2154, Open 1); the Command window is mapped and on the screen, and has every
  sentence. After a menu's refused press the pane's last line is the session log's comment
  (`# declined: ...`) and the sentence is the line above it.

### States beside, and what each did

- Another tab in front (the form belongs to the first tab): rows D7-2263 and C4-2265: the
  line is said in the window in front, nothing closes, the form keeps what was typed.
- The edit in the other tab at a Quit (row Q3): the line; that tab is no longer brought in
  front.
- A form that waits (`Enter text`) at File > `Quit Xschem` (row Q4): the line names it.
- No display (rows N of each suite): no form, no sentence, the commands answer as before.
- The session log on (`--logdir`): rows L; the suites' records of the Command window leave
  the log's own echo out (the first cut of suite 2265 did not, and was red on that arm only).
- Separate windows instead of tabs (row W1-2265, added after the last pass): the form of the
  first window up, a second window made and edited, Ctrl-w in it: the same line there,
  nothing closes; red before (the question was tried and nothing was said).
- The Command window closed: most rows run with it closed and read the status line; rows T
  open it.
- NOT driven: the Quit, and issue 2263's door, with separate windows; a block one level
  down (the line counts the sheets with the door's own procs, `hierarchy_unsaved_sheets`
  and `hierarchy_level_carried`); a read-only sheet (`slickprop::do_apply` returns before
  this item's lines there); an ASE-L session with unsaved changes at the Quit; a campaign
  or a run under way (their boxes come first, as before).

### What changed that nobody asked for

1. With NOTHING selected under the instance's form, `q` says the line too (the sheet's own
   property; same cause, same silence; row D5). D1 below.
2. `All (same symbol)` says issue 2266's sentence too (row F8). D5.
3. Ctrl-q, the key of File > `Quit Xschem`, says the Quit's line (row Q2): it is the same
   proc with the same `door`.
4. `close_schematic_window` entered in the Command window and refused by the line is a
   comment in the session log, where it was a live line (row L2). D4.
5. At a Quit with the edit in another tab that tab is not brought in front any more (it
   follows from asking nothing).
6. When ONE press both leaves a device of another cell unwritten (issue 2226) and takes a
   count off other devices, the status line now ends on this item's sentence, where it had
   issue 2226's short one; the form's own line keeps issue 2226's, and the Command window
   has both, each once (row F9, red before).
7. The proof of the tip `text-form-second-door` (issue 2166) quoted the C line that moved
   into `edit_property_refused()`; the proof now quotes the line as it stands there.

### Papers

- Issues `2263-...`, `2264-...`, `2265-...`, `2266-...` (new, stamped `tree=fb0fa086e`, an
  ancestor of the user's `fluid-editing`: checked with `merge-base --is-ancestor`); issue
  2166: its Limits and its Open 1 and 3 say what was built, its stamp reads `open=2`.
  `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.
- Tips (four, all `myth`, answer false): `other-form-door-says-line` and
  `edit-prop-scope-asks-door-first` under the NEW topic `Property form doors` (`Property
  form` has the six a topic may have); `close-quit-say-form-up` under `Closing a tab` (now
  3); `propform-empty-count-says` under `Apply to` (now 3). `info complete` of the bank: 1.
- Registration: the four suites in `hcases` and in `dcases`, each on a line of its own
  before `test_no_untitled_litter`. No suite edits an untitled sheet (named sheets in the
  suite's scratch folder; row D7-2263 opens an empty tab and only presses `q` there; `set
  ::autosave_backup 0` at each head).

## What the driver must decide

After the last pass: K19 (what "typed" means in the pin's form) and K20 (which standing
lines are taken down) are new, and the sentence about the same file in two tabs is out of
issue 2265 (not driven). After the repair pass: the choices K9 (the words of every sentence, verbatim there), K11,
K12, K13, K14, K16 and K18 are new and each names its other option; K3, K6 and K7 are the
first part's D3, D6 and D7 as the rulings R2, R4 and R1 changed them; K1, K2, K4, K5, K8
and K10 stand as built. All are under `## Cards`.

## Decisions that are the user's

Not built: each is a choice the cards and the driver's rulings leave open.

- **U2 (issue 2265, Open 1).** The tab menu's `Close tab`, File > `Close schematic` and
  the main window's close button where it closes the tab in front: they stand beside the
  open ruling of issue 2050. Left as they are (row K4). (This entry named "the close
  button of a tab" before the last pass; a tab has none. Only the product's description
  is corrected; the question itself is as the user kept it.)
- **U5 (issue 2266, Open 1).** Whether an emptied field is written at all: the driver's
  ruling 4 is the sentence only; the choice stays the user's.
- **U6 (issue 2265, Open 2).** The forms that are no property form (`Search`, `Add labels
  to instances`, `Input number`) in the question's place. Options: `name` every window
  there | `leave` (built).
- **U7 (issue 2265, Open 3).** Typed text in a form that waits, at the menu's Quit with
  nothing unsaved. Options: `refuse` the Quit under such a form | `leave` (built).
- **U8 (issue 2265, Open 4).** A typed line of several commands whose first is the refused
  close or Quit is replayed one command short (R6, not built). Options: `live` lines for
  the commands behind a door that returned | `leave`.
- **U9 (issue 2266, Open 2).** At `OK` on a screen where the status line is under the edge
  the sentence is in no place in view. Options: `stay` (the form stays up with it) |
  `raise` the Command window | `leave` (built). Beside issue 2154, Open 1.
- U1, U3 and U4 of the first part are BUILT (rulings R3, R5, R4).

What I searched before building (point 76): `owed.sh show` (read only) has open `rule`
entries 1978, 1997, 2050, 2166, 2201, 2226 and `device_limit_focus_scope` on this road; the
two questions the brief names as kept (`count-corrected-at-loss-of-focus-...`,
`yes-at-apply-before-switching-...`) and issue 2050's open list. Nothing of them is built or
decided: `slickprop::limits_check`, the loss of focus, the box of the switch and the three
doors beside issue 2050 are untouched.

## Findings

### F1 (medium, cured by ruling R1): in the user's layout no sentence was in view

CORRECTED in the repair pass. The first part wrote here "the Command window is on the
screen there and has every sentence". Measured by the second reader without raising the
Command window (the saved main window is 1307x1040): at 1366x768 and at 1920x1080 the
status line is at root y 1099, under the screen's edge, and the Command window, mapped at
659x292, is the lowest window of the stack and lies wholly under the main window; at
2560x1440 the status line is in view (root y 1252) and the Command window is still under
the main window. My first rehearsal read the pane's place after a step that had raised
it. Since the repair pass every sentence said while the instance's form is up also stands
in that form's own line, in view at 1366x768 and 1920x1080 (the table under `## Repair
pass (part 1)`). Still in no place in view on those screens: a sentence said at an `OK`
that closes the form (issue 2266, Open 2), and a line said under a form that waits.

### F2 (medium, fixed here): card W16 was a live defect, not a suspicion

The card said "not driven". Driven on the code before: under a text's and a wire's form the
typed command moved `Apply to` to `selected` / `all`, and the next form of two devices came
up on `All Selected` / `All (same symbol)` (rows S1 to S5 red there).

### F3 (medium, built in the repair pass by ruling R5): the same silence at every other door of `ask_save`

`ask_save` returned at once when a form was up, so File > `Open`, File > `Clear Schematic`
and the way up from an edited block were as silent under a property form as Ctrl-w was.
Since the repair pass `ask_save` says one line there (rows O1 to O3).

### F4 (low): after a refused MENU press the Command window ends with the log's comment

With the session log on, the pane's last line is `# declined: ...` and the sentence is the
line above it (seen in the rehearsal). Both are there; the order is the log's echo.

### F5 (low, as before): near a pin, the user's pin selection picks the pin

A click 10 units from a device's pin selects the PIN in the user's settings; `q` then opens
the pin's viewer under the instance's form, a window of its own, and no line is due (issue
2263, Limits). The first rehearsal ran into it; the probe then clicked the wire's middle.

### F6 (low, for the driver): two of the tree's own suites leave emergency folders in /tmp

`test_quit_asks_first_1978` and `test_level_file_of_another_session_1999` end child
sessions by a signal, and each such end makes a folder `/tmp/xschem_emergencysave_<cell>_*`
(they land in `/tmp` although every start of mine had `TMPDIR` set to my own folder). Run
through `run_suites.sh` nothing sweeps them: the 244 folders (1.7 MB) made between 19:37 and 20:02
fall minute for minute on my eleven runs of those two suites, and none came with any other
run of mine. They are in `/tmp`, outside my three folders; I removed none (the rule).

## Join

Every changed place, file by file (the state after the repair pass).

- **`src/scheduler.c`**, `xschem()`, branch `edit_prop`: the line `if(edit_property_refused(0))
  { Tcl_ResetResult(interp); return TCL_OK; }` stands AFTER the test of the scope word
  (`scope must be current|selected|all`) and BEFORE `tclsetvar("slickprop_apply_scope",
  argv[2]);`. The tip `edit-prop-scope-asks-door-first` pins that order (`P_order`).
- **`src/editprop.c`**: `edit_property_refused()` is new, right above `edit_property()`,
  whose first test is now its call. The C line `"form_up_say view" : x == 1 ? ...` ends
  `return 1;` and stands in the new function; the proof of issue 2166's tip
  `text-form-second-door` quotes it so. **`src/xschem.h`**: one declaration after
  `extern void edit_property(int x);`.
- **`src/xschem.tcl`**:
  - `form_up_say`: the second word `{other 0}`, the test `!$other &&` in its second line,
    and after `xschem::field_say $line` the line `if {$other} { catch
    {slickprop::limits_line $line} }` (the tip `other-form-door-says-line` quotes both).
  - right after it, six procs of this item in one block: `property_form_up`,
    `form_line_down`, `form_line_gone` (the last pass), `form_line_say`,
    `form_holds_question`, `form_holds_ask_say`. `property_form_up`'s list of titles holds
    `{Edit Pin}` (the tip `close-quit-say-form-up` quotes it; row E1 drives it).
  - `schpin::holds_typed` (the last pass): new, right above `schpin::edit_form`; called
    from `form_holds_question` in the line after `slickprop::holds_typed`'s.
  - `close_schematic_window`: TWO lines, one on each side of `if {[close_without_a_word]}
    ...`: before it `[form_holds_question close {} typed]`, after it `[form_holds_question
    close]`; both only at `$door eq {key}`, both followed by `door_press_declined
    close_schematic_window`. The order matters: `close_without_a_word` releases things.
  - `quit_xschem`: ONE line between the line of `run_close_ask $again` and the comment `#
    Issue 1978: ALL THE QUESTIONS FIRST`: `if {$force eq {} && [form_holds_question quit
    $door]} ...` (the tip `close-quit-say-form-up` quotes `[form_holds_question quit
    $door]`).
  - **`ask_save` (item G's proc)**: its first test `if { [winfo exists .dialog] } return`
    is now `if { [winfo exists .dialog] } { catch {form_holds_ask_say $ask} ; return }`.
    Item G's copy changes the body of that proc: the join keeps this one line at its head.
- **`src/property_form.tcl`**:
  - `slickprop::do_apply`: `variable emptysaid {}` beside issue 2226's `variable leftsaid
    {}`; the read `set lost ... [slickprop::count_emptied $oldprop $newprop]` right before
    `set did [xschem apply_properties`; the saying `slickprop::count_emptied_say $lost`
    AFTER the `slickprop::left_out_say` block inside `$did == 1`. A neighbour that changes
    `do_apply` keeps both places and their order (issue 2226's sentence first).
  - after `slickprop::left_out_say`: `slickprop::count_emptied`,
    `slickprop::count_emptied_say`, `slickprop::press_line`, `slickprop::holds_typed`.
  - `slickprop::apply_now`: issue 2226's two lines (`if {![llength $press] && ... leftsaid
    ...} { catch {slickprop::limits_line $::slickprop::leftsaid} }`) are ONE line now: `if
    {![llength $press]} { catch {slickprop::press_line $::slickprop::leftsaid
    $::slickprop::emptysaid} }`.
  - `slickprop::after_apply` (the last pass), its branch `if {[llength $press]}`: the text
    of `devlim::press_say` goes into a variable, issue 2266's `emptysaid` is appended as a
    line of its own, and that is what `slickprop::limits_line` gets. A neighbour that
    changes the corrections' lines keeps the append after them (issue 2167's tip quotes
    `devlim::press_say $press $shown`, which stands).
  - `slickprop::ok`, inside issue 2226's `stay` branch: one line before `after_apply`
    (`set empty ...`) and one after issue 2226's own `catch {slickprop::limits_line $left}`,
    which is kept word for word (issue 2226's tip quotes it).
- **`tests/run_regression.tcl`**: the four suites, each on a line of its own, in `hcases`
  and in `dcases`, before `test_no_untitled_litter`, which stays last
  (`check_lists.tcl`: 535 and 515 entries, no duplicate).
- **`src/startup_quiz_bank.tcl`**: five tips of this item: `other-form-door-says-line`,
  `edit-prop-scope-asks-door-first` (the new topic `Property form doors`),
  `close-quit-say-form-up`, `form-typed-not-lost-at-close` (topic `Closing a tab`, now 4),
  `propform-empty-count-says` (topic `Apply to`, 3). One proof of an older tip re-pointed:
  `text-form-second-door` (issue 2166). The last pass added one proof clause to
  `close-quit-say-form-up` (`{Edit Pin}` in `property_form_up`) and one to
  `form-typed-not-lost-at-close` (`schpin::holds_typed` in `form_holds_question`); no
  tip's words changed.
- **`tests/headless/test_second_door_form_up_2166.tcl`**: row I4 turned (it pinned the
  silence issue 2263 cured).
- **With item C** (the door lines and the replay): this item CALLS `door_press_declined`
  at three places (two in `close_schematic_window`, one in `quit_xschem`, which had it)
  and changes none of C's procs. **The replay door's second part**: a typed line of
  several commands whose first is a door that this item refuses
  (`close_schematic_window ; xschem wire ...`, and the same with `quit_xschem`, older) is
  written as the door's comment and nothing from the door onward
  (`door_press_declined`'s branch for such a line): the replay is one command short. The
  commands behind a door that RETURNED should be live lines of their own; the second
  reader's probe is `/home/analog/gbs15/R14/Fv/sess.tcl` with `replay.tcl`. Not built here
  (ruling R6's stop rule; issue 2265, Open 4).
- **With item G**: `ask_save`, above; `alert_`, `tclcmd`, `tclcmd_ok_button`, `ciw_exec`
  are untouched.
- **Part 2 of this item** (2280, 2281) changes `slickprop::maybe_apply_then` and the write
  at its `Yes`, which calls `do_apply`: issue 2266's sentence can be said from that box
  too, and `slickprop::count_emptied` reads `nav(disp_id)` and the scope at the time of
  the write. `slickprop::holds_typed` reads `slickprop::is_dirty` and the form's home
  (`nav(home)`); part 2 changes neither.

## Gaps I know of

- `doc/claude/TEST_LESSONS.md` was not read whole (3141 lines): its section heads, and the
  bullets of sections 3, 4 and 5 on forms, keys, menus, the status line, stand-ins and
  registration were. No lesson was added to it.
- A line, an arc and a polygon under the instance's form are driven by `q` (row D8), not
  by Properties > `Edit`. `Text input` as the form that holds a Quit's question: told by
  its title, driven by the second reader, not by a row. (The placed pin's form `Edit Pin`
  is driven by rows E1 to E5 since the last pass; before it this line said it was told by
  its title, which was untrue after the repair pass.)
- The replay of the session log in a fresh xschem: not driven by me (the second reader
  did: the comments are skipped; the hole is R6's).
- The hand's click on another object with something typed in the form (the form's own
  box of the switch): no row.
- `ask_save`'s other callers (the ASE-L window's, about a dozen in `src/xschem.tcl`) under
  a property form: they now say the generic sentence; read, not driven beyond the three
  doors of rows O1 to O3.
- The same file in two tabs with a form that holds a change (`close_without_a_word`
  answers 1 while a sheet counts as unsaved): the close goes on as before. Not driven.
- The look card's pictures were taken at 1366x768 only; I looked at one (`l3_step4.png`).

## About my own runs

- Every start went through `ok_to_run.sh` at `nice -n 15 ionice -c 3`, with
  `TMPDIR=/home/analog/t14/f`, `env -u DISPLAY AUDIT_DISPLAY=private`, one process tree at a
  time. No start timed out; no dialog stood unanswered.
- One slip of mine: a wait line used `timeout 15 tail --pid=$$ -f /dev/null` inside a
  counted loop (point 103 forbids `tail --pid`); it was bounded and I ended it with the
  harness's TaskStop. Nothing was killed with `kill`.
- No probe or suite of mine deletes by a computed path (point 117): the rehearsal's
  `start.sh` deletes nothing (its HOME copies stay in my folder), `reh.tcl` deletes
  nothing; the four suites drop only their own scratch folder (`test_scratch_drop`).
- **Waits at the guard**: four, 60 s each (240 s in all); none longer.
- **Time**: started 19:14:06, the last run ended 20:23:17 (by `date`, 13 December 2026):
  69 minutes of the 130, the guard's waits included. I stopped there because part 1 is built and its rows are green; the
  gaps above are named, not hidden.
- **Autosave files** in my tree (`*~.sch`, `*~.sym`, `tests/headless/.scratch` left out): 0
  at the start, 0 at the end. `tests/headless/.scratch` is empty at the end.
- **`/tmp/Xschem.log*`**: the newest was `13 18:00:07` before my first start; at the end it
  is `/tmp/Xschem.log.3`, `13 19:49:04`, whose own first lines name another session's start
  (another tree's binary, started in another folder). No start of mine wrote there: mine
  ran with `--logdir` in my folder or with no log.
- **My TMPDIR** `/home/analog/t14/f` is empty at the end; I removed nothing from it (the
  launchers' throwaway homes took themselves away).
- **`/tmp/xschem_emergencysave_*`: 244 new folders are from my runs** (finding F6). I
  removed none.
- Nothing was refused to me by the harness. No process of mine is left.

**The repair pass's own runs** (21:17 to 21:50:46):

- Every start behind `ok_to_run.sh` at `nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t14/f`,
  `env -u DISPLAY AUDIT_DISPLAY=private`, one process tree at a time; nothing built (no C
  changed). Waits at the guard: none.
- One start ended at my probe's own deadman (75 s, exit 9; `look/out/l1.txt`): the Tip of
  the day came up after the probe's first look and was closed by its corner. One start
  ended itself at once (exit 5; `l2`): the card's first draft clicked a source that is
  under the screen's edge. Both run again. No start ended at a `timeout`; no `kill`.
- The second reader's `xin.py` and the head of its `doors.tcl` were COPIED into
  `/home/analog/gbs15/R14/F/look/` (`xin.py`, `lib.tcl`) and its `banner.sh` into my folder,
  with my folder's paths; nothing in `/home/analog/gbs15/R14/Fv/` was changed. `xin.py`
  refuses every display but a local X.Org one numbered 100 or more.
- No probe or script of mine deletes or renames by a computed path (point 117):
  `look/up.sh` copies a HOME and a bench into my folder per tag and deletes nothing;
  `look.tcl` and `cnt.tcl` save no sheet and delete nothing.
- Emergency folders: the family's display leg ran `test_quit_asks_first_1978` once (5
  folders `/tmp/xschem_emergencysave_*`, as finding F6 says); none removed.
- At the end: `git status --short` 18 lines (the same files as after the first part: 9
  changed, 9 new), head `fb0fa086e`, nothing committed; autosave files 0;
  `tests/headless/.scratch` empty; my TMPDIR empty; `/tmp/Xschem.log*` newest still `13
  19:49:04` (not mine); no process of mine left; `/home/analog/g14wb` status empty.

**The last pass's own runs** (14 December 2026, 00:35:26 to 01:41:03):

- ONE chain (`/home/analog/gbs15/R14/F/last/chain.sh`, its output `chain.out` beside it),
  every start behind `ok_to_run.sh` at `nice -n 15 ionice -c 3`, `TMPDIR=/home/analog/t14/f`,
  `env -u DISPLAY AUDIT_DISPLAY=private`, one process tree at a time. Waits at the guard:
  3000 s before the first start and 60 s before the second (a whole regression of another
  copy held the machine until 01:34); none after. No start ended at a `timeout`; no `kill`.
- The product change was prepared on COPIES of three files in my folder
  (`/home/analog/gbs15/R14/F/last/a/` as they stood, `b/` changed), cut as
  `last_product.patch`, and applied to this copy by the chain AFTER the red run (`patch
  -p1`, no backup files; the three files then compared equal to the prepared ones).
  Nothing else wrote product files.
- Not started in the last pass: `test_quit_asks_first_1978` and
  `test_level_file_of_another_session_1999` (the two that leave emergency folders). No
  folder `/tmp/xschem_emergencysave_*` was made inside the window of my runs (01:34:18 to
  01:39:36); the ones newer than that are another run's.
- Deleted by me: two empty marker files of my own in my TMPDIR, by their whole paths.
- At the end: `git status --short` 18 lines (the same files: 9 changed, 9 new), head
  `fb0fa086e`, nothing committed; no `.orig` or `.rej` file; autosave files 0;
  `tests/headless/.scratch` empty; my TMPDIR empty; `/tmp/Xschem.log*` newest still `13
  19:49:04` (not mine); no process of mine left; `/home/analog/g14wb` status empty.
