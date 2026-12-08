# R9-T: tabs: the other doors count the places first; every tab of a full row can be reached; the close of the last tab empties the undo list

Ninth round, item T. Issues **2000**, **2001**, **2002** (all three numbers used). Tree
`/home/analog/g9t`, uncommitted. Probes and logs: `/home/analog/gbs15/R9/T/`.

## Procs and C functions changed or added (full names)

C:
- `no_place_left` (new, `src/xinit.c`; declared in `src/xschem.h`)
- `create_new_window`, `create_new_tab` (`src/xinit.c`): the count moved to the top, before
  the question `Already open`; the refusal is said
- `schematic_in_new_window`, `symbol_in_new_window` (`src/actions.c`): ask `no_place_left`
  first; answer 0 and 3
- `last_sheet_given_up` (new, `src/actions.c`; declared in `src/xschem.h`)
- `xschem_cmds_e` (`src/scheduler.c`), the `exit` command: one call of `last_sheet_given_up`
  after each of the two `clear_schematic(0, 0)`
- `xschem_cmds_l` (`src/scheduler.c`), the `load_new_window` arm: the guard `no_tab` (three
  lines; item B's door); the help comment of `symbol_in_new_window` in the same file

Tcl (`src/xschem.tcl`):
- `newwin_no_place` (new), `newwin_shown_elsewhere` (new)
- `open_sub_schematic`: asks `hi_descend_house_full` before it asks, writes or unselects
- `tab_ctx_cmd`: its `open` arm asks `hi_descend_house_full` first
- `tabs_fit`, `tabs_fit_short`, namespace `tabsfit` (new)
- `delete_tab`, `set_tab_names`, `setup_tabbed_interface`: each one line that calls or binds `tabs_fit`

Quiz (`src/startup_quiz_bank.tcl`): `full-house-plus-says-so` and `full-tab-row-names-cut`
(topic `User interface`: `Windows and tabs` is full; the topic had two questions, now four),
`last-tab-closed-undo-empty` (topic `User interface` since the join with item H, whose question took the sixth place of `Undo`; it was written under `Undo`: five before, six with it, the cap).

Suites (new; `tests/run_regression.tcl`: 2000 and 2002 in both lists, 2001 in the display
list alone, each before `test_no_untitled_litter`):
`tests/headless/test_doors_count_places_first_2000.tcl`,
`tests/headless/test_full_tab_row_can_be_reached_2001.tcl`,
`tests/headless/test_last_tab_close_empties_undo_2002.tcl`.

Issue files: `doc/claude/issues/2000-other-doors-into-a-new-tab-count-the-places-first.md`,
`2001-every-tab-of-a-full-row-can-be-reached.md`,
`2002-the-close-of-the-last-tab-empties-the-undo-list.md`
(`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`).

## What the repair pass changed (the rulings `/home/analog/gbs15/R9/rulings9_T.md` on the report `/home/analog/gbs15/driver/verify9_T.md`)

Each finding was reproduced first on a build of the first pass's sources (a throwaway copy
`/home/analog/g9tx`: this clone with the files of `/home/analog/gbs15/R9/snap_T1/src`,
built; removed at the end of the pass); the new rows were seen red there
(`/home/analog/gbs15/R9/T/red2-*.log`) and green on this build. Where a line further down
says otherwise, this section holds.

**F1 and F3 (2000): the count comes after the look for a tab that shows the sheet and
after the look at the selection.**
- `create_new_tab`, `create_new_window` (`src/xinit.c`): first the look for a window or tab
  that shows the sheet (the question `Already open`, the way to that tab: as before the
  issue), then `no_place_left`, then the question of issue 1954's other case. When nothing
  shows the sheet the sentence still comes before anything is asked.
- `symbol_in_new_window` (`src/actions.c`), nothing selected: refused (3) only when no
  window shows the symbol; else the old road and the old answer 1.
- `schematic_in_new_window` (`src/actions.c`): the count moved from the top to the two
  places where a place is about to be made: nothing selected and forced (answers 0); a
  block selected whose sheet is to be opened (answers 0). A device that is no block, two
  devices selected, and a block whose sheet a tab already shows (not forced) answer and say
  what they did before the issue.
- `open_sub_schematic` (`src/xschem.tcl`): its own refusals (`select an instance`, `no such
  instance`) come before the count; with nothing selected the count is asked only when no
  other tab shows the sheet (`newwin_shown_elsewhere`, new), else the old road.
- `newwin_shown_elsewhere` (new, `src/xschem.tcl`).
- Rows H1 to H3 (another tab shows the sheet: asked once with a display, the editor goes to
  that tab, the old answer) and H4 to H6 (the typed way with a selection it opens nothing
  for) in `test_doors_count_places_first_2000`: 6 red on the first pass's build on both
  arms. Rows F1 to F8, G1 to G3 stay green.

**F4 (2000, item B's door, the smallest guard):** `xschem_cmds_l` (`src/scheduler.c`), the
`load_new_window` arm, the branch for a file given: three lines, nothing else there.
`int no_tab = 0;` beside `char win_path[...]`; the call
`new_schematic(force_window ? "create_window" : "create", "noconfirm", f, 1)` is put in a
block that notes the context before it and sets `no_tab = (xctx == asked_in)`; the line
that marks a reopened sheet read-only reads `if(reopen && !no_tab && xctx && !xctx->readonly)`.
Row H7 (`-lastclosed` and `-lastopened` in the full house: the sentence once each, the
edited tab in front not read-only): red on the first pass's build (`{0 1 1}`).

**F2 (2001): the cut of a tab's name.** `tabs_fit` and `tabs_fit_short` (`src/xschem.tcl`)
rewritten; `tabs_fit_short` now takes `{name k {mark 0}}`. A row that fits is untouched. A
row that does not: `.sch` out of every tab, a symbol keeps `.sym`, the letters before the
extension cut in the middle to a common length, then a letter more for tabs of different
sheets that read alike while the row has room; in a row too narrow at one letter a tab a
symbol's mark becomes `.s`. Rows S1 to S4 of `test_full_tab_row_can_be_reached_2001`: 4 red
on the first pass's build (16 different names of 20, no symbol marked, `a1.sch` whole
beside cut names).

What the rows of the two families read now, word for word, at 1307 px:
- the user's start (their start line, a copy of their settings, 1366x768, the Tip of the
  day on; `reh/sc/t3.tcl`, `reh/logs/t3_1366.txt`): the bench, its two blocks as symbol and
  schematic, fifteen new tabs: `tb_..ap bandgap.sym ban..mp.sym bandgap ban..mp unt..ed
  unt..-1 unt..-2 unt..-3 unt..-4 unt..-5 unt..-6 unt..-7 unt..-8 unt..-9 unt..10 unt..11
  unt..12 unt..13 unt..14`; none that cannot be reached, none alike, the ` + ` ends at
  x=1238. With five tabs: whole names, as before.
- the family of the suite (`notes2-2001-1920.log`): `tb..00 am..re.sym am..as.sym
  am..up.sym am..ut.sym am..re am..as am..up am..ut ba..ap.sym ba..mp.sym ba..ap ba..mp a1
  b2 tb..01 tb..02 tb..03 tb..04 tb..05`; none that cannot be reached, none alike.
- narrower (the user's start, same log): 1000 px: three pairs alike (`un..2`, `un..3`,
  `un..4`), the row full to x=997; 800 px: `ba..p.sym` twice and four pairs; 640 px: `un`
  fourteen times; fits down to 400 px (x=400, the mark `.s`); at 300 px five widgets
  cannot be reached. These are in issue 2001's Limits.

**F5 (papers):** the quiz `full-house-plus-says-so` no longer names File > `Open` and says
that a tab which shows the sheet is still gone to (its proof follows the new order);
`full-tab-row-names-cut` says the new cut (proof: two calls of `tabs_fit_short`); the help
comment of `xschem symbol_in_new_window` in `src/scheduler.c` names the full house under 3;
issue 2000: "What it does now", the cause, the Limits (the way to a showing tab as before,
the typed command's old answers, the reopen flags, D3 driven) and Open (now three, the
stamp says 3); issue 2001: the cut, the measured row, the Limits with the narrow widths,
Rows with no story of a pass.

**F6 (rows):** row T3 of the 2001 suite clicks the last tab with generated events
(`tabclick`: pointer in, press, release at the tab's middle).

**Not repaired (rulings: CARD or another item's):** File > `Clear Schematic` keeps the undo
list; File > `Open` asks `Already open` before the refusal; a wire begun before Ctrl-w `No`
stays in hand; what a cut name keeps and how a full row is reached stay the user's.

**Runs of this pass** (logs `p2-*.log`, `red2-*.log` in `/home/analog/gbs15/R9/T/`; load
average 12 to 20):
- the three suites: `test_doors_count_places_first_2000` no display `OVERALL: ok (18
  checks)`, a display `ok (21 checks)`, `--logdir` PASS; `test_full_tab_row_can_be_reached_2001`
  a display `ok (14 checks)`; `test_last_tab_close_empties_undo_2002` no display and a
  display PASS (unchanged: 14 and 17 checks);
- a display (`p2-disp.log`, 14 suites): 13 PASS: the three, `test_descend_refusal_channel_0251`,
  `test_alt2_new_tab_and_menu_keys_1981` (41), `test_more_sentences_in_status_line_1988`,
  `test_way_down_refused_stays_1982` (48), `test_close_other_window_1720` (137),
  `test_multi_window` (15), `test_wave_tabs` (174), `test_already_open_question_1954` (49),
  `test_descend_newwin_return`, `test_edited_sheets_say_it_1950` (33). **TIMEOUT
  `test_descend_symbol` after 200 s with a display**: not registered for that arm, the
  same on the first pass's build (`/home/analog/gbs15/R9/Tv/s-g9t-disp-test_descend_symbol.log`),
  and `tests/headless/full_audit.sh` names it a box that waits on a display (issue 0414);
  it passes without a display;
- no display (`p2-nogui.log`, 18 suites): 18 PASS: the three, `test_descend_symbol`,
  `test_descend_refusal_channel_0251`, the 1981, 1988, 1982 suites, `test_wave_tabs` (56),
  `test_already_open_question_1954`, `test_descend_newwin_return`, and the fences
  `test_home_isolation` (123), `test_startup_quiz` (458), `test_ase_saved_results_1705`
  (79), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31),
  `test_fluid_capture_1817`, `test_no_untitled_litter` (21); `test_issue_stamp` (102) after
  the last edit of an issue file;
- red on the first pass's build: 2000 no display 7 FAIL and a display 7 FAIL (H1 to H7);
  2001 a display 4 FAIL (S1, S2, S3, and S4 by an abort: no tab ended in `.sym`);
- the user's form on this build: `reh/sc/t3.tcl` at 1366x768 (the bench's blocks in a
  full row, 1307 down to 300 px), `reh/sc/t1.tcl` at 1920x1080 (`reh/logs/t1_1920.txt`:
  the three cards as before this pass: Ctrl-w `No` then `u`, the ` + ` in the full house,
  Alt+E on the block and with nothing selected, the cure followed; twenty new tabs at
  1307 px read `untitled unt..d-1` ... `unt..-19`, the ` + ` ends at x=1264; at 1000 px
  none alike, the row ends at x=995). No `PROBE-ERR`.
- not run: the full regression.

**The simulator (COMMON.md, point 53).** No step of this item starts a simulation, and
`reh/start.sh` had a copy first on its path from the start
(`/home/analog/gbs15/R6/reh/a/bin`, a link to `/home/analog/opx_spike/bin/ngspice_v54`);
it now puts `/home/analog/gbs15/R9/simbin` first. The suite runs took the shell's path,
where `ngspice` is the link into `/home/analog/dev/ngspice-ver_54`: **one suite run of the
first pass reached it**, `test_walks_leave_window_1916` with a display (its row
`R Netlist and Run asked from a lower sheet` runs when `ngspice` is on the path; without a
display the row skips itself). The other suites that start a run use a stand-in. This
pass's suite runs through `rs.sh` have the copy first; the two long lists of this pass
(`p2-disp.log`, `p2-nogui.log`) were started before the rule arrived; by their text none
of their suites runs a real simulator (those that start a run register a stand-in).

**Behaviour of this pass that a designer could notice, beyond the rulings:** in a cut row
a short schematic name loses its `.sch` too (ruling F2 c); a symbol's tab is wider than a
schematic's by its `.sym`; with `Already open` answered "open it beside" in a full house
the refusal is said after that question, and `xschem symbol_in_new_window` then answers 1.

## What is left after the closing read (no code changed)

Four LOW findings of the closing read (`/home/analog/gbs15/driver/verify9_T.md`, section
"Closing read of the repair pass") are left as they are, and are now written in the issue
files' Limits. C1, C2 and C3 belong to the user's decision on the card about what a cut
name keeps: C1, a row of many symbols gives its room to the mark `.sym` (nineteen symbols:
two pairs alike at 1307 px, `a.sym` five times at 1000 px); C2, such a row needs 639 px and
at 500 px three of its widgets are beyond the edge, where the user's own row fits down to
400 px; C3, the letter more can go to tabs it does not tell apart, and `my.design.v2.sch`
reads `my...v2` (issue 2001, Limits). C4: in a full house `Already open` answered "open it
beside" is asked once and then refused, where before it was asked and then nothing was
said (issue 2000, Limits). After these edits `tclsh tests/headless/issue_stamp.tcl` and
`test_issue_stamp` without a display were run again (the hand-back gives their answers).

## What is built

### "Today", measured first on the unrepaired build (`/home/analog/gopw/src/xschem`, my suites run against it)

All three cards' "Today" hold. Two things the cards do not say were found on the way:
the keys' road along the tab row (`next_tab`) visited 14 of 20 tabs and never came back
(row T7 on the unrepaired build), and the tab menu's `Open` of the other view, refused in a
full house, still switched the tab in front to the symbol's kind of netlist (row F7).
`u` after Ctrl-w and `Yes` walked the saved bench into the untitled window too (row U2).

### 2000: the doors of a full house

Every door that makes a tab or a window, with every place taken:

| door | command | before | now |
|---|---|---|---|
| the ` + ` of the tab row; File > `Create new window/tab` (Ctrl+T) | `xschem new_schematic create` | nothing, one line on stderr | the sentence, both places |
| File > `Open selected schematic in new window` (Alt+E), a block selected | `open_sub_schematic` | `Already open` asked, autosave file written, selection dropped, then its sentence | its sentence first; nothing else |
| the same, nothing selected | `open_sub_schematic` | `Already open` asked, nothing said, answered 1 | its sentence first, answers 0 (another tab shows the sheet asked for: gone to, as before) |
| `Open selected symbol in new window` (Alt+I) | `xschem symbol_in_new_window` | nothing said, answered 1 | the sentence, answers 3 (a tab that shows the symbol: gone to, as before) |
| the tab menu's `Open` of the other view | `tab_ctx_cmd <tab> {open ...}` | nothing said, the tab's netlist kind changed | the sentence, the tab keeps its kind |
| typed | `xschem schematic_in_new_window force [window]` | answered 1, nothing said | answers 0, the sentence (a selection it opens nothing for: as before) |
| File > `Open`, the recent files, the Library Manager's open (into a new tab) | `xschem load_new_window` | nothing said | the sentence; **`Already open` is still asked first** when another tab shows the sheet (not changed: File > `Open` is item B's) |
| the Descend form, `New tab` / `New window` | `hi_descend_newwin` | issue 1988's sentence | as it was (row F8: its own sentence once, the new one not) |
| Alt+2 below the top level | `alt2_toggle_view` | issue 1981's own count and sentence | as it was (not changed; `test_alt2_new_tab_and_menu_keys_1981` green) |
| a Waveform Viewer window | `xschem new_schematic create_window <path> {}` | refused on stderr | the sentence; the viewer's own door was not driven |
| a new process (Alt+Shift+E and the like) | `new_xschem_process` | needs no place | as it was |

Sentences, as the product prints them (user's start, `reh/logs/t1_1366.txt`):
`New window or tab: could not open one, every place is taken (close a window or tab first)`
in the Command window, `Close a window or tab: no new one could be opened` in the status
line; `Open in new window: could not open a new window or tab` in both for Alt+E.

The cure the sentences name, followed right after the refusal in the user's start (step 10
of the probe): the last tab clicked, Ctrl-w, the ` + ` again: places beside the first 18,
then 19; nothing said.

### 2001: the tab row

`tabs_fit` keeps the row inside the window: a row whose names fit is untouched; else `.sch`
goes out of every tab, a symbol keeps `.sym`, and what stands before the extension is cut
in the middle to a common length (`tabs_fit_short`), with a letter more for tabs that read
alike while there is room. Measured by the pixels of
the drawn widgets (`winfo ismapped`, `winfo x` + `winfo width` against the row's width,
`winfo width` against `winfo reqwidth`, `winfo containing` at a tab's middle):

| window | screen | tabs | cannot be reached | the ` + ` ends at | names read |
|---|---|---|---|---|---|
| 1307 (the user's saved size) | 1366x768 | 20 (the bench, two symbols, two schematics, fifteen new) | 0 | x=1238 | `tb_..ap bandgap.sym ban..mp.sym bandgap ban..mp unt..ed unt..-1` ... `unt..14` |
| 1000 | 1366x768 | the same 20 | 0 | x=997 | `tb..p ba..ap.sym ba..mp.sym ba..ap ba..mp un..d un..-1 un..2` ... (three pairs alike) |
| 640 | 1366x768 | the same 20 | 0 | x=636 | `tb b..p.sym b..p.sym ban ba unt un` ... |
| 400 | 1366x768 | the same 20 | 0 | x=400 | `t ba.s ba.s b b u` ... |
| 300 | 1366x768 | the same 20 | 5 | | |
| 1300 (the suite) | 1920x1080 | 20 | 0 | | `tb_.._19` and the like |
| 1300, unrepaired build | 1920x1080 | 20 | 13 of 21 widgets | | whole names |

### 2002: the close of the last tab

`last_sheet_given_up` runs the undo engine's delete right after the close has emptied the
sheet. User's start (`reh/logs/t1_1920.txt`, `t1_1366.txt`): click `V4`, Delete, Ctrl-w,
`No` at `Save changes before closing?` (the box came up at 406x130, `No` pressed):
`untitled.sch`, 0 devices; `u`; Shift-u; `u`, `u`: each time `untitled.sch`, 0 devices, no
mark of an edit. The autosave file beside the bench was removed by the `No` as before.

## Rows, and how each was seen red

Red = the suite of this tree run with `XSCHEM=/home/analog/gopw/src/xschem` (the unrepaired
build with its own Tcl), logs `red-*.log`.

- 2000, no display: F1 F2 F3 F4 F5 red (5 FAIL). With a display: F1 to F7 red (7 FAIL):
  F3 `{{0 0} {1 0} 1 1 0 1 1}` (one box, state changed), F4 one box and answer 1, F6 nothing
  said, F7 netlist kind changed.
- 2001, a display: T2 T3 T4 T5 T7 red (5 FAIL): 13 widgets not reached at 1300 px, 16 at
  800 px, `next_tab` 14 of 20. T2b was written after the first cut and not run against it.
- 2002, no display: U1 U1b G1 U2 U3 red on both engines (9 FAIL); U4 is display-only and
  was not run red on its own (same C arm as U3).
- Guards green on both builds: F0 F8 G1 G2 G3 (2000), T1 T6 (2001), G2 G3 (2002; G3 was
  added after the red runs).

## Runs (this tree, `run_suites.sh`, `env -u DISPLAY AUDIT_DISPLAY=private`, nice 15)

Logs in `/home/analog/gbs15/R9/T/`. The load average was 13 to 20 during the runs; no
suite timed out.

- The three new suites: `test_doors_count_places_first_2000` no display `OVERALL: ok (11
  checks)` (F6 F7 skipped: widgets), a display `ok (14 checks)`, `--logdir` PASS;
  `test_full_tab_row_can_be_reached_2001` a display `ok (10 checks)`, no display `ok (0
  checks)` with its `skip:` line (registered in the display list alone), also at
  `AUDIT_SCREEN=1366x768x24` (the run before row T2b: `ok (9 checks)`);
  `test_last_tab_close_empties_undo_2002` no display `ok (14 checks)` (U4 skipped twice:
  a widget), a display `ok (17 checks)`, `--logdir` PASS.
- Family and fences, no display (`family-nogui.log`, 27 suites): 24 PASS; SKIP
  `test_close_other_window_1720` (`RESULT: SKIP (no X)`); NORESULT
  `test_cadence_descend_newwin_ro`, `test_context_menu_descend_refusal_0249` (not
  registered; they print no result on either arm, the same on the unrepaired build:
  `base-noresult-disp.log`).
- Family, a display (`family-disp.log`, 28 suites): 25 PASS, the same two NORESULT, and
  **FAIL `test_descend_doors_1228` (`1 FAILED (0 passed)`): registered in the no-display
  list alone, and it fails the same way on the unrepaired build**
  (`base-test_descend_doors_1228-disp.log`); green without a display (31 checks).
- `--logdir` (`family-logdir.log`): the suites of 2000, 2002 and 1988, 3/3 PASS.
- Other suites that name a proc I changed (`more-nogui.log`, `more-disp.log`):
  `test_ase_campaign_form_and_close_1966`, `test_block_beside_bench_question_1961`,
  `test_multi_window` (display-only: NORESULT without one), `test_op_dump_altshow`,
  `test_op_values_marked_after_edit_1962`, `test_raw_ascii_point_bounds`,
  `test_raw_read_dispatch`, `test_raw_read_failure_0306`, `test_vcd_read`, `test_wave_grid`,
  `test_calc_skeleton`: PASS on both arms.
- Suites that use the close command (`xschem exit`) or count the places and were not in
  the family (`exit-nogui.log`, `exit-disp.log`): `test_ase_stopped_run_and_exit_1964`,
  `test_drag_abort_backup_1716`, `test_given_up_leaves_no_step_1977`, `test_pin_marker_1724`,
  `test_scripted_shape_undo`, `test_selflog_grep_guard`, `test_wave_clear_all`,
  `test_wave_viewer_geometry`, `test_workarea_launch_sheet_1900`, and the unregistered
  `test_close_window_force`, `test_close_with_viewer`, `test_pristine_untitled_viewer_0172`,
  `test_reopen_recent`: PASS on both arms (three skip themselves without a display).
  **`test_rdw_window_1245` (not registered): green without a display, FAIL row HT5 with a
  display, twice, and the same on the unrepaired build** (`base-test_rdw_window_1245-disp.log`).
- The fences, LAST, no display (`fences-nogui.log`): 13/13 PASS: `test_issue_stamp` (102
  checks), `test_home_isolation` (123), `test_startup_quiz` (458), `test_ase_saved_results_1705`
  (79), `test_registered_banner_1626` (10), `test_ase_simchoice_1395` (31),
  `test_fluid_capture_1817`, the three new suites, `test_alt2_new_tab_and_menu_keys_1981`,
  `test_more_sentences_in_status_line_1988`, `test_no_untitled_litter` (21). The issue files
  were edited after that run (wording): `test_issue_stamp`, `test_startup_quiz` and
  `test_registered_banner_1626` were run once more after it (PASS), and
  `tclsh tests/headless/issue_stamp.tcl` after the last edit says `ISSUE-STAMP: ok (0 problems)`.
- Family suites green on both arms: `test_alt2_new_tab_and_menu_keys_1981` (6 / 41 checks),
  `test_more_sentences_in_status_line_1988`, `test_way_down_refused_stays_1982` (41 / 48),
  `test_close_other_window_1720` (display: 137), `test_already_open_question_1954`,
  `test_quit_asks_first_1978`, `test_untitled_autosave_1486`, `test_undo_dir_fail_1725`,
  `test_mem_undo_header_1914`, `test_edited_sheets_say_it_1950`,
  `test_descend_refused_without_autosave_1951`, `test_netlist_holds_window_1924`,
  `test_wait_marks_same_window_1963`, `test_walks_leave_window_1916`,
  `test_ase_run_asks_at_close_1979`, `test_undo_snapshot_checked_1973`,
  `test_descend_newwin_return`, `test_descend_refusal_channel_0251`; display only:
  `test_wave_tabs`, `test_window_opens_inside_screen_1955`.
- `tclsh /home/analog/gbs15/R9/check_lists.tcl /home/analog/g9t`: terminators 2, no
  duplicates, `test_no_untitled_litter` last in both lists, quiz complete.
- The user's form (their start line on a scratch copy of the workarea in a throwaway HOME
  with a copy of their settings, the Tip of the day on, the window at its saved 1307x1040):
  `reh/sc/t1.tcl` at 1920x1080 and 1366x768 (`reh/logs/t1_1920.txt`, `t1_1366.txt`: the
  three cards, the cure followed, the window dragged to 1000 and 640 px), `reh/sc/t2.tcl`
  at 1366x768 (`reh/logs/t2_1366.txt`: File > `Close schematic`, Ctrl-w `Yes`, the tab
  menu's Close, an edit in the empty window). No `PROBE-ERR` in the last runs; no autosave
  file left in the tree.
- Not run: the full regression (the driver's).

## States beside the item that were tried

- Twenty tabs for real (every suite and the user's start); one place free (G1 to G3).
- The bench edited with its autosave file on disk, another edited sheet in the last tab
  (2000: not taken over, row F1 to F4).
- Both undo engines (2002). `Yes`, `No`, `Cancel` at the close question; the tab menu's
  Close; a typed `xschem exit`; a tab that is not the last.
- The tabbed interface off, the only window closed by `xschem exit force` (probe
  `probe/doors-*.txt`, line S2).
- The window at 1307, 1300, 1000, 800, 640 and 1900 px; screens 1920x1080 and 1366x768;
  the Tip of the day on (it came up and was closed, as the user does).
- The action log on (`--logdir`): the suites of 2000 and 2002 and 1988's.
- The last tab closed from inside a block with the bench above edited too (two questions,
  `No` to each: `untitled.sch`, ten `u` and ten `U` change nothing; the unrepaired build
  gives the same there), and an edited sheet made read-only and closed (ten `u` change
  nothing; on the unrepaired build one `u` brought the sheet back): `probe/block-mine.txt`,
  `probe/block-gopw.txt`.
- File > `Open`'s command in the full house, by a hand and by a script, onto a sheet nobody
  shows, a sheet the first tab shows, and from an untouched untitled tab (which it takes
  over, as before); a forced real window; the Waveform Viewer's way to a window:
  `probe/doors-gui.txt`, `probe/doors-nogui.txt`.
- A tab torn off into a window of its own beside a full row (`probe/detach.txt`): the row
  keeps 19 tabs inside the window; a door pressed in the detached window in the full house
  says its sentence in THAT window's status line (`Open in new window: could not open a new
  window or tab`; `Close a window or tab: no new one could be opened`) and the first
  window's line is left alone; the detached window closed, the ` + ` opens a tab again; no
  background error.
- NOT tried: a symbol or a wire
  in hand at the close (`xschem wire gui` begins no wire without a display, so the probe's
  lines W0 to W2 say nothing about it); a Waveform Viewer window asked for in a full house
  through the viewer's own door; a second ASE-L session (no line of this item goes to an
  ASE-L window); a run under way.

## Decisions that are the user's

1. **2001, how a full row is reached, and what a cut name keeps**: built: one line; in a
   cut row no `.sch`, `.sym` whole, the first and last letters of what stands before the
   extension. The others: wrap onto a second line; scroll with arrows.
2. (Answered by the repair pass: a sheet another tab shows is gone to as before.)
3. **2000, a typed command gets the status line's short form too** (issue 1988 kept a
   typed `hi_descend` out of it).
4. **2000, the answers of two typed commands changed in a full house**, where a place
   would have been made: `xschem schematic_in_new_window force` 1 -> 0,
   `xschem symbol_in_new_window` 1 -> 3.
5. **2002, File > `Clear Schematic` / `Clear Symbol` keep the undo list** (the sibling, below).
6. **2002 holds after `Yes` too** (the saved sheet is not walked back into the untitled
   window), and for the only window with the tabbed interface off.

## Gaps I know of

- File > `Open` in a full house still asks `Already open` before the refusal when another
  tab shows the sheet: `xschem load_new_window` asks before it reaches the makers; left
  for item B's door.
- The sibling of 2002 is NOT cured: `xschem clear` (File > `Clear Schematic`, Ctrl+N) keeps the undo
  list, and `u` brings the replaced sheet back under the new name (probe line S1). The
  command is what the tree's suites use between rows; emptying the list there could not be
  gated in this item's time.
- `test_descend_newwin_refusal_1773`, named in the brief, does not exist in the tree; run
  in its place: `test_descend_newwin_return`, `test_descend_refusal_channel_0251`,
  `test_cadence_descend_newwin_ro`, `test_context_menu_descend_refusal_0249`.

## Findings

### F1 (medium, a sibling not cured): File > `Clear Schematic` (Ctrl+N) keeps the undo list

`xschem clear force` after an edit, then `xschem undo`: `untitled.sch` shows the replaced
sheet's devices again, marked edited (`probe/doors-gui.txt` and `doors-nogui.txt`, line
S1). Same cause as 2002 (`clear_schematic()` keeps the list). Not cured: `xschem clear` is
the command most suites of `tests/headless/` use between their rows
(`/usr/bin/grep -l 'xschem clear' tests/headless/*.tcl`), and what a reset of the undo list
there does to them needs the full regression.

### F2 (low): File > `Open` in a full house asks `Already open` before the refusal

`by_hand {xschem load_new_window <a sheet the first tab shows>}`: the question, then the
sentence (`probe/doors-gui.txt`, line D2). The question is asked in the `load_new_window`
arm of the scheduler before the makers are reached. File > `Open` is item B's door.

### F3 (low, older, seen beside the item): File > `Close schematic` and Ctrl-w ask differently

In the user's start, File > `Close schematic` on the edited bench asks
`tb_bandgap.sch: UNSAVED data: want to exit?` with `OK` and `Cancel` (no way to save from
the box); Ctrl-w asks `Save changes before closing?` with `Yes`, `Cancel`, `No`
(`reh/logs/t2_1366.txt`, steps 2 and 3). Not touched.

### F4 (low, older, cured on the way): the keys' road along a full tab row

On the unrepaired build `next_tab` visits 14 of 20 tabs and does not come back to the
first (row T7 red there): it orders the tabs by where they are on the screen, and a tab
with no room has no place. With the row inside the window it visits all twenty.

### F5 (note): a suite named in the brief does not exist

`test_descend_newwin_refusal_1773`: no such file. And `test_descend_doors_1228` is red with
a display on the unrepaired build too (it is registered for the no-display list alone); so
is row HT5 of the unregistered `test_rdw_window_1245`.

## What the driver must decide

1. F1: whether File > `Clear Schematic` / `Clear Symbol` empty the undo list too (one
   line in `clear_schematic()` instead of the two calls; needs the full regression).
2. F2: whether File > `Open` counts the places before `Already open` (item B's door).
3. The names in a crowded row: cut in the middle with `.sch` left out (built), or wrap, or
   scroll (Decisions 1).
4. (Closed by the repair pass: a tab that shows the sheet is gone to as before.) Left for
   the join: the three lines of the `load_new_window` arm in `xschem_cmds_l`
   (`src/scheduler.c`), item B's door: `int no_tab = 0;`, the block around
   `new_schematic(force_window ? "create_window" : "create", "noconfirm", f, 1)`, and
   `if(reopen && !no_tab && xctx && !xctx->readonly)`.
5. Joins: `src/xschem.tcl` (`open_sub_schematic`, `tab_ctx_cmd`, `set_tab_names`,
   `delete_tab`, `setup_tabbed_interface`), `src/xinit.c` (`create_new_tab`,
   `create_new_window`), `src/scheduler.c` (`exit` arm; `load_new_window` arm), `src/actions.c`
   (`schematic_in_new_window`, `symbol_in_new_window`), the bank and both lists.

## Files (`git status --short`)

```
 M src/actions.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2000-other-doors-into-a-new-tab-count-the-places-first.md
?? doc/claude/issues/2001-every-tab-of-a-full-row-can-be-reached.md
?? doc/claude/issues/2002-the-close-of-the-last-tab-empties-the-undo-list.md
?? doc/claude/left_1915_batch/CREW_BRIEF.md   (was there before this item)
?? doc/claude/left_1915_batch/receipts/R9-T-fix.md
?? tests/headless/test_doors_count_places_first_2000.tcl
?? tests/headless/test_full_tab_row_can_be_reached_2001.tcl
?? tests/headless/test_last_tab_close_empties_undo_2002.tcl
```

`src/xschem.h` changed, so every object was rebuilt (`nice -n 15 make -C src`, serial);
`src/Makefile.in` is untouched. No autosave file is left in the tree
(`git status --short --ignored | /usr/bin/grep '~'`: nothing).
