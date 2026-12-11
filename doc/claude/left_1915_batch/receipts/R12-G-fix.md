# R12-G: ASE-L's trip to the design and back: the way home takes the sheet each level stood on (issue 2177); `u` says one sentence when the undo list could not be kept (issue 2178)

Builder of item G of the twelfth round. Copy: `/home/analog/g12g` (a linked worktree at
`5482231da`; nothing committed). The code before the round, built and read only:
`/home/analog/g11z`. Probes, logs and pictures: `/home/analog/gbs15/R12/G/`. One C file
changed (`src/save.c`): two serial `make` runs, each compiled that file alone.

**Procs changed** (full names): `ase::hier_redescend` (which road each level goes down; the
mode of a level on the way; in the repair pass: the way down into ONE copy of a bussed
block), `ase::with_design_current` (ONE line: `xschem undo_trip back` is asked at the end of
every trip, where it was asked only when a list went aside) in `src/ase.tcl`.
**Procs added:** `ase::hier_level_road`, and in the repair pass `ase::hier_level_inst`, both
in `src/ase.tcl`, right over `ase::hier_redescend`.
**C functions changed** (`src/save.c`): `undo_park_say()`, `undo_trip_park()`,
`undo_trip_back()`, `undo_trip_gone()` (static).
**C function added** (`src/save.c`, static): `undo_trip_note()`; five file-level variables
(`undo_trip_why`, `undo_trip_why_ctx`, `undo_trip_why_lev`, and in the repair pass
`undo_trip_carry`, `undo_trip_carry_cell`) and three macros (`UNDO_WHY_TRIP_SHEET`,
`UNDO_WHY_TRIP_HAND`, `UNDO_WHY_TRIP_KIND`, in `src/save.c`, not in `src/xschem.h`: no header
moved, nothing else is recompiled).
No argument list changed. No new field in `Xschem_ctx`. No call across C files added.
`go_back()` and `descend_schematic()` are not touched. Nothing in `src/ase_window.tcl`.
**The second pass** (ruling R9: finding F9): `undo_trip_written()` (static, `src/save.c`)
changed, `undo_trip_wire_text()` and `undo_trip_wire_cmp()` (static, `src/save.c`) added:
the section `## Second pass`.
**The last pass** (rulings L1 to L5, `/home/analog/gbs15/R12/rulings12_Gc.md`, on the closing
read `/home/analog/gbs15/driver/verify12_Gc.md`): `ase::hier_level_inst` (one number: a bus of
ONE copy is led home too), the comment over `undo_trip_wire_text()` (words only), rows, cards
and papers: the section `## Last pass`.
**The repair pass** (the driver's rulings `/home/analog/gbs15/R12/rulings12_G1.md` on the
second reading `/home/analog/gbs15/driver/verify12_G1.md`) is the section `## Repair pass`
at the end; the sections before it are the first cut's, corrected where the reader found a
paper wrong (each correction says so).

Issue numbers used: 2177 and 2178, both.

## What the user saw and why

**2177.** `e` on `x1`, View `symbol`, `OK`: `bandgap.sym (read-only)`; Results > `Highlight
Non-Converged Nodes`: `bandgap.sch (read-only)`. The trip (`ase::with_design_current`) notes
the instance names of its path and its way home (`ase::hier_redescend`) went down by those
names alone (`xschem descend -fallback -inst <name>`): always the file the plain way down
names. The form's two other roads (`xschem descend_symbol`; the one-shot
`::hi_descend_view_path`, both in `hi_descend_finish`, `src/xschem.tcl`) were never taken
again. The mode (read-only or editable) of a level on the way was given back only to a level
with unsaved edits.

**2178.** Where the trip cannot give the undo list back (`undo_trip_park()`,
`undo_trip_back()`: in every doubt the list is given up), `u` did nothing and said nothing;
a thing in hand stops the list from going aside at all and is itself gone after the trip.

## Measured first ("Today", on the code before the round)

- As the card types it, from the user's start line at 1366x768 (a scratch copy of the
  benches, a copy of the settings, the simulator copy `R9/simbin/ngspice`, 2 threads):
  `ustart_e.sh u7_b b 1366x768 u7.tcl`, record `logs/u7_b.txt`: the form `Descend into x1`
  in view, View list `ngspice_state1 schematic symbol`; View `symbol`, `OK`: title `xschem
  [3] - bandgap.sym (read-only)`; Results > `Highlight Non-Converged Nodes`: title `xschem
  [3] - bandgap.sch (read-only)`; the Command window gained `xschem go_back 0`, `xschem
  descend -inst x1`, `ase: highlighted 1 node that did not converge: VBG`. The card's
  "Today" holds. The same steps on my copy (`logs/u7_a.txt`): `bandgap.sym (read-only)`
  after the entry; the Command window gained `xschem go_back 0`, `xschem descend_symbol -inst
  x1` and the entry's sentence.
- BY HAND THE CARD'S ENTRY MAKES NO TRIP ON THIS BENCH (finding F8): the run converges, the
  log names no node, and Results > `Highlight Non-Converged Nodes` then answers and returns
  before any trip (`ase::ui::conv_highlight_door`). The run above, like the eleventh round's,
  wrote one node's table at the end of the run's log by hand. So the same steps were run as
  typed with an entry that makes the trip by hand, Simulation > Netlist > `Recreate`
  (`u10.tcl`): before `bandgap.sym (read-only)` then `schematic/bandgap.sch (read-only)`
  (`logs/u10_b.txt`); on my copy `symbol/bandgap.sym (read-only)` stays (`logs/u10_a.txt`).
- The second face THROUGH THE FORM'S OWN VIEW LIST, as typed at 1366x768: a scratch copy of
  the bench with a second view of the block's cell (`bandgap/schematic_alt/bandgap.sch`, a
  copy of its schematic; the form then lists `ngspice_state1 schematic schematic_alt
  symbol`), View `schematic_alt`, `OK`, the highlight entry (`u9.tcl`): before, the window
  went from `schematic_alt/bandgap.sch` to `schematic/bandgap.sch` with the title bar saying
  `bandgap.sch (read-only)` for both (`logs/u9_b.txt`; finding F7); on my copy it stays in
  `schematic_alt/bandgap.sch` (`logs/u9_a.txt`).
- The second face on the suites' fixture, with the one-shot set as the form's commit sets it: probe `m1.tcl` on the suites' fixture, both undo
  kinds, 32 rows, `logs/m1_b.txt` (before) and `logs/m1_a.txt` (after). Before: home on
  `blk.sch` from `alt.sch`. The card's "Today" holds there too.
- What the card does not say and `m1.tcl` found before the cure (findings F1 to F3 below):
  an unsaved edit of a level on the way that stood on a second schematic LEFT THE WINDOW; a
  level on the way came back in the mode of `descend_readonly`, not its own; from an edited
  symbol the window came home in the schematic's mode.
- What is right today and stays (the brief's Mind): with an unsaved edit in the sheet the trip
  left from, home on the right sheet and `u`, `U` walk the edit (`VIEW-edit`, `SYM-edit`: the
  same before and after; rows `G2177-V2`, `S3`); the undo list is kept for a block with no
  unsaved edit, and now for a level that is a symbol too (`SYM-saved`: before `u` found
  nothing because the window was in `blk.sch`; after `u` takes the saved wire back, row
  `G2177-S4`).
- 2178 before: rows `G2178-H1`, `H2`, `H3`, `H5`, `S1`, `K1`, `K2` red on the code before, per
  undo kind (`logs/red_test_u_says_why_after_ase_trip_2178.txt`: 14 FAIL lines): `u` changed
  nothing and the status line kept the mark the row had put there.

## What is built

**2177** (`src/ase.tcl`; about 20 lines of code):
- `ase::hier_level_road <instance> <sheet the level stood on> <file the plain way names>`
  answers `symbol` (the sheet is the block's own symbol file), `view` (another `.sch` file
  that is there, and the plain way's file is no generator and no web address) or `plain`.
- `ase::hier_redescend`: `symbol` goes down with `xschem descend_symbol -inst <name>`, `view`
  with `::hi_descend_view_path` set for that one `xschem descend -fallback -inst <name>
  <form>`, `plain` and the level `Yes` opened (`-own`, issue 2118) as before. For the symbol's
  road in the trip that put the autosave aside the mark of the sheet above comes off first
  (`descend_symbol()` has no form that is not asked; see the issue's Cause: the same bench at
  the user's way up as after the plain way home, measured, `m2.tcl`).
- `ase::hier_redescend`: a level on the way gets the mode the climb found on it (`passed`),
  edited or not.

**2178** (`src/save.c`, one line in `src/ase.tcl`):
- `undo_trip_park()` notes for the window and the level whether a thing is in hand (not with
  the undo off), and that a list went aside; `undo_trip_gone()` turns that into "the undo was
  switched" when the window's undo is deleted while the list waits; `undo_trip_back()` hands
  the reason to `undo_trip_note()`, which writes issue 2048's record (`undo_park_gone()`:
  `xctx->undo_gone`, `xctx->undo_gone_cell`) only in the window and on the level the trip left
  from. `undo_park_say()` says it at `u` in words of the trip.
- The sentences, as printed: short `Undo: nothing to take back after ASE-L went up and back:
  <why>.`, whole `Undo: nothing to take back on <sheet> after ASE-L took this window up to the
  design and back: <why>. Edits made from now on can be undone.`, with `<why>` one of `this
  sheet may not be as it was left`, `a thing in hand was given up`, `the undo was switched
  meanwhile`. Status line (held) and Command window; stderr also without a display.
- Nothing is said during the trip (ruling 9; row `G2178-H1b` reads the status line and the
  Command window right after the trip).

Both: two tip-of-the-day questions under the topic `ASE-L from inside a block` (it held 2,
now 4): `ase-trip-home-takes-its-sheet` (false statement), `undo-says-why-after-ase-trip`
(true). The `why` of issue 2118's question `undo-kept-across-ase-trip` ended "u finds
nothing to take back, as it did before": now "...and the status line says why".
Issue files 2177 and 2178 (stamps checked: `ISSUE-STAMP: ok (0 problems)`); two lines in
issue 2118 (its Limits paragraph and its Open 2 say what was built since; its stamp is not
touched).

## Rows, and how each was seen red

`tests/headless/test_ase_trip_home_takes_its_sheet_2177.tcl` (registered in `hcases` and
`dcases`, before `test_no_untitled_litter`). On the code before the round (the suite's file
and fixtures of my copy, the binary and the Tcl of `/home/analog/g11z`: `red.sh`,
`logs/red_test_ase_trip_home_takes_its_sheet_2177.txt`, a display): 28 FAIL lines, 6 ok.
- RED before, per undo kind: `S1` (symbol, not edited), `S2` (read-only kept), `S3` (edited
  symbol: the window's mode), `S4` (saved edit and `u`), `V1` (second schematic), `V3` (one
  level further: the way up), `V4` (unsaved edit on the level between, its autosave file not
  touched), `R1`, `R2` (the mode of a level on the way, both ways round), `Q1`, `Q2` (a block
  whose attribute names a missing file: nothing asked), `B1` (the parked trip, a flagged
  bench), `B2` (an unsaved bench above the symbol); once: `F1` (`hi_descend inst=x1
  type=symbol`), `N1` (the new proc is not there).
- Green before and after (what stays): `V2` (an unsaved edit in the second schematic), `P1`
  (a block entered plainly, `u`), `E1`, `E2`.
- `L1` runs only with the session log on (`--logdir`): the trip from the symbol writes
  `xschem go_back 0`, `xschem descend_symbol -inst x1`.

`tests/headless/test_u_says_why_after_ase_trip_2178.tcl` (registered in both lists). On the
code before (`logs/red_test_u_says_why_after_ase_trip_2178.txt`, a display): 15 FAIL lines
(corrected in the repair pass: I wrote 14 and named the fifteenth, `P1n`, two lines below).
- RED before, per undo kind: `H1` (a wire, a copy on the pointer, the trip, `u` says why),
  `H2` (the whole sentence in the Command window, once), `H3` (`u` again says it again, `U`
  nothing), `H5` (no edit, a symbol being placed), `S1` (the sheet came back otherwise), `K1`
  (the other undo kind), `K2` (the undo off during the trip).
- Green before and after: `H1b` (nothing said during the trip), `H4`, `N1` to `N5` (not
  said: the list kept; no step; the bench; the undo off before the trip; a trip that ended
  above).
- `P1`, `P1n` (a display): the three short forms against the status line in pixels: 618,
  659 and 658 of 677 at the editor's own window width (1110). Since the last cut of the suite
  `P1n` is red on the code before (the forms are taken only where they are said).

Turned, with their reason, in `tests/headless/test_undo_kept_across_ase_trip_2118.tcl`:
`F2118-V1` (per undo kind) and `F2118-V2`: they pinned "the question comes in the trip, once,
and `No` leaves the window on the bench" for a level entered through a view or the symbol on
a block whose attribute names a missing file. Now: nothing asked, home on that sheet
(`{{{1 alt.sch} 0} 0 ok {1 alt.sch}}`, `{{{1 blk.sym} 0} 0 ok {1 blk.sym}}`). Open card G-1.

## What I ran, on the three arms

One suite at a time through `tests/headless/run_suites.sh` of my copy (`rs.sh`: `--nogui`,
the display arm on a private Xvfb with openbox at 1920x1080, `--logdir`), each start behind
the guard and niced, `SUITE_TIMEOUT=400`. The whole list ran from 04:03 to 04:16, after the
last change of code (the last `make` at 03:52, the two lists at 03:56, the quiz bank at
04:01); `tclsh tests/headless/issue_stamp.tcl` after the last edit of an issue file: `ok (0
problems)`. Checks counted by each suite (`logs/tally.txt`, `logs/s_a_<arm>_<suite>.txt`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_undo_kept_across_ase_trip_2118` | 38 | 43 | 43 |
| `test_u_says_why_after_a_way_up_2048` | 42 | 44 | 44 |
| `test_ase_way_home_is_asked_1957` | 24 | 29 | 29 |
| `test_own_schematic_taken_is_logged_2119` | 7 | 7 | 13 |
| `test_ase_way_home_sentence_comes_down_2127` | 2 | 16 | 16 |
| `test_ase_netlist_in_block_unsaved_1935` | 29 | 33 | 33 |
| `test_ase_netlist_refused_in_edited_block_1937` | 22 | 25 | 25 |
| `test_ase_op_cards_on_edited_bench_1938` | 26 | 28 | 28 |
| `test_level_file_of_another_session_1999` | 58 | 89 | 89 |
| `test_netlist_keeps_selection_1923` | 146 | 159 | 159 |
| `test_netlist_or_save_gives_up_a_move_2028` | 847 | 844 | 844 |
| `test_tab_way_up_shows_own_bench_2040` | SKIP (no X) | 32 | 32 |
| `test_walks_leave_window_1916` | 151 | 212 | 212 |
| `test_descend_refused_without_autosave_1951` | 49 | 53 | 53 |
| `test_undo_kept_across_a_look_2008` | 137 | 144 | 144 |
| `test_undo_kept_when_block_is_as_it_was_2047` | 58 | 58 | 58 |
| `test_u_gives_up_a_line_or_a_shape_2045` | 166 | 166 | 185 |
| `test_thing_in_hand_given_up_by_u_2117` | 2 | 2 | 36 |
| `test_hi_descend` | NORESULT | NORESULT | NORESULT |
| `test_descend_doors_1228` | 31 | 1 FAILED (0 passed) | 1 FAILED (0 passed) |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_home_isolation` | 123 | 123 | 123 |
| `test_startup_quiz` | 641 | 726 | 726 |
| `test_ase_saved_results_1705` | 79 | 92 | 92 |
| `test_registered_banner_1626` | 10 | 10 | 10 |
| `test_ase_simchoice_1395` | 31 | 31 | 31 |
| `test_fluid_capture_1817` | PASS | PASS | PASS |
| `test_ase_trip_home_takes_its_sheet_2177` | 34 | 34 | 35 |
| `test_u_says_why_after_ase_trip_2178` | 30 | 32 | 32 |
| `test_no_untitled_litter` | 21 | 21 | 21 |
| `test_ase_core` | 697 | 697 | 2 FAILED (695 passed) |

Every verdict that is not a pass, and why it is not mine:
- `test_hi_descend`: `NORESULT` on the three arms (`exit 0 -- binary never reported`). It is
  in no list of `tests/run_regression.tcl` and prints no banner; the same on the code before
  (`logs/s_b_nogui_test_hi_descend.txt`).
- `test_descend_doors_1228` with a display and with `--logdir`: `1 FAILED (0 passed)`. It is
  registered in `hcases` alone (the arm without a display), where it passes with 31 checks;
  with a display the same on the code before (`logs/s_b_display_test_descend_doors_1228.txt`).
- `test_ase_core` with `--logdir`: `2 FAILED (695 passed)`, rows `NT17` and `NT18` (issue
  0658, the viewer's channel); the same two on the code before
  (`logs/s_b_logdir_test_ase_core.txt`), as the eleventh round's second reading found them.
- `test_tab_way_up_shows_own_bench_2040` skips itself without a display.

The `skip:` lines of my suites, by arm: `G2177-L1` without the session log (`--nogui`, the
display): it ran with `--logdir` (35 checks there). `G2178-P1` without a display: it ran on
the display and with `--logdir`. `F2118-V1-disk V2-disk`, `F2118-V1-memory V2-memory` and the
`F2118-D` rows without a display: they ran on the other two arms (43 checks). No `skip:`
line of the three is left unrun.

Each of my two suites and the suite of issue 2118 alone as the full regression's display
lane starts it (`lane.sh`: a startup folder of its own, the session log on, a display):
exit 0, nothing left in the startup folder, `git status --short` of my copy as before (11
lines). `/home/analog/g11z` shows no change. Neither suite edits an untitled sheet.

After the last change of a paper and of the question bank (04:26) the fences ran once more
on the three arms (`test_startup_quiz`, `test_issue_stamp`, my two suites, the suite of issue
2118, `test_registered_banner_1626`, `test_home_isolation`, `test_no_untitled_litter`):
24 of 24 PASS, 04:27 to 04:34 (`test_startup_quiz` 641 / 726 / 726, `test_issue_stamp` 102 on
each, `test_ase_trip_home_takes_its_sheet_2177` 34 / 34 / 35, `test_u_says_why_after_ase_trip_2178`
30 / 32 / 32, `test_undo_kept_across_ase_trip_2118` 38 / 43 / 43, `test_registered_banner_1626`
10, `test_home_isolation` 123, `test_no_untitled_litter` 21). Nothing of the tree was changed
after that run but this receipt.

The netlist a trip writes, byte for byte against the code before (COMMON.md point 81;
`m7.tcl`, the scratch folder's name taken out, `logs/nl_a/`, `logs/nl_b/`): from the plain
block, from its symbol and from a second schematic the trip's netlist of the bench is the
same file on both builds (`cmp`: no difference), and the same on the three roads. The way
home runs after the trip's work; nothing of this item is on the netlister's road.

Suites found by a grep and not by the family's name (COMMON.md point 68): `/usr/bin/grep
-rln` over `tests/` for `hier_redescend`, `with_design_current`, `undo_trip`,
`undo_park_say`, `UNDO_WHY`, `hi_descend_view_path`, `could not put you back`,
`view-missing`. Corrected in the repair pass: I wrote that the list above "holds every
registered suite it named", and it did not. Three registered suites that the grep names were
missing (`test_short_form_after_yes_2038`, `test_walks_stay_on_the_sheet_2039`,
`test_way_down_form_and_attribute_2009`), and five more hold the sentence of the function I
changed, `nothing to take back` (`test_export_view_and_selection_2004`,
`test_pin_names_stay_on_a_symbol_sheet_2046`, `test_status_label_follows_tab_2079`,
`test_wave_axes_dialog_1927`, `test_wire_or_line_begun_given_up_at_way_up_2114`). The second
reader ran the eight (all PASS); the repair pass ran them again on the arms each is
registered for: the table of `## Repair pass`. Still NOT run: `test_op_annot`,
`test_ase_optier_0963` and `test_cadence_descend_newwin_ro` (they name
`hi_descend_view_path` for their own way down; my code sets it only inside a trip) and
`test_snprintf_fmt_1608` (it links `src/util.c`; I added no call across C files).


## What changed that nobody asked for

Measured against the code before (`m1.tcl`, `m2.tcl`, `m3.tcl`, `m5.tcl`, both builds):
1. On a block whose `schematic` attribute names a missing file, a trip from its symbol or from
   a second schematic asks nothing and comes home there; before, the question came in the
   trip (card G-1).
2. The mode of a level ON THE WAY is given back on the plain road too (card G-2).
3. From a symbol the window is in the symbol's mode after a trip (`netlist_type` `symbol`),
   also where it came home right before (an unsaved edit).
4. The Command window's line of the way home into a symbol is `xschem descend_symbol -inst
   <name>` where it was `xschem descend -inst <name>`; the session log holds the same line.
5. `u` on a sheet a trip left from can now write one line into the status line and the
   Command window (2178). `xschem undo_trip back` is asked at the end of every trip.
6. A plain block: the same commands, the same lines, the same time (9.2 to 9.5 ms a trip
   after, 9.4 to 9.8 ms before, 50 trips; `logs/m3_a.txt`, `logs/m3_b.txt`). Memory: nothing
   is kept that was not kept (three integers and a pointer for the note).
7. (Added in the repair pass; the second reading's F5.) After File > `Save as` inside a block
   the window comes home on the NEW file and the next edit goes there; before, on the old
   file. It was in the issue's Limits and in "The neighbouring states tried", not in this
   list. By rule: `ase::hier_level_road` answers `view` for ANY `.sch` file that is there and
   is not the file the plain way names. A line of confirm card G-2.
8. (The second reading's eighth.) From the SYMBOL of a bussed block the code before opened
   the editor's form `input instance number` in the middle of the trip and came home in a
   copy's schematic; since the first cut nothing is asked and the window is in the symbol.
9. (The repair pass, by ruling R1.) From inside a copy of a bussed block a trip comes home in
   that copy; before, on the bench with the trip's sentence.
10. (The repair pass, by ruling R2.) `u` says the sentence also after a second trip.
11. (The second pass, by ruling R9; added to this list in the last pass.) With a highlight
    standing in the window, `u` after a trip takes back the last edit where it took nothing.
12. (The second pass, wider than ruling R9; accepted, ruling L6.) A block's file in which only
    the ORDER of the wire records changed during a trip, or only white space at the end of a
    wire's attributes, no longer gives the list up (before: given up, silently).
13. (The repair pass, with ruling R1; the closing reader's F8.) From a copy of a bussed block
    the session log gains `xschem descend -inst <the whole name>` at every trip, where the
    trip wrote `xschem go_back 0` alone (it ended on the bench). A replay cannot run that
    line (card G-5); the designer's own way down already wrote it.
14. (The last pass, by ruling L1.) From the one copy of a bus of ONE copy (`xo[0:0]`) a trip
    comes home in it; before, on the bench with the trip's sentence.

## Cards

Every card of the item stands under this one heading (gathered in the last pass, ruling L4):
the confirm and open cards G-1 to G-9 first, then the look cards G-A, G-B and G-C.

### Confirm and open cards: the decisions that are the user's

(Rewritten in the repair pass by rulings R4, R5, R7 and R8; the tables are the second
reader's, `/home/analog/gbs15/driver/verify12_G1.md` sections 3 and 4.)

**G-1 (CONFIRM; issue 2177 Open 1).** A block whose `schematic` attribute names a file that is
not there; you went into its symbol, or into a second schematic picked in the form; a trip
of ASE-L. Before: the box "...open this cell's own schematic instead?" came in the middle of
the trip and `No` left the window on the bench (the eleventh round's last ruling kept that).
Built: nothing is asked, the window is on the sheet you went into. `keep` / `ask all the
same`. The reader's table (its probe `p2.tcl`, rows `G1 *`; both undo kinds the same):

| road into `x9` | edit | Before: the trip | After: the trip |
|---|---|---|---|
| plain (the question at the way down answered `Yes`) | none / in the block / on the bench | nothing asked, home on `blk.sch` | the same, line for line |
| symbol | none | 1 question; `No`: on the BENCH; `Yes`: on `blk.sch` (a sheet never opened) | nothing asked, home in `blk.sym` |
| symbol | a wire in the symbol | 1 question; `No`: on the bench (the wire only in `blk~.sym`); `Yes`: home with the wire | nothing asked, home with the wire and `*` |
| symbol | a wire on the bench | 1 question; `No`: on the bench with its wire; `Yes`: `blk.sch` | nothing asked, home in `blk.sym`, `tb~.sch` untouched |
| second schematic | none / a wire there / a wire on the bench | as for the symbol (`alt.sch` for `blk.sym`) | nothing asked, home on `alt.sch`, edits kept |

The autosave files are the same bytes over every one of these trips on both builds. Nothing
that `No` protected is unprotected now: `No` kept the window off the cell's own schematic at
the price of leaving it on the bench; the trip never goes to that schematic on these two
roads now, and the edit that `No` left only in an autosave file is on the sheet.

**G-2 (CONFIRM; issue 2177 Open 2).** The mode of a level on the way (read-only, editable) is
given back after every trip, also for a block entered plainly. Before: every such level came
back in the mode of `descend_readonly` (a block opened read-only by the form came back
EDITABLE where levels open editable). `keep` / `only for a level that stood on a symbol or a
second schematic`. The reader's measurement (`p2.tcl`, rows `MODE *`): 44 trips with a
control beside each (a level read-only by the form, by `descend_readonly`, by a file
read-only on disk, a level `Yes` opened, a level made editable under `descend_readonly`;
each as the last level and as a level on the way): the mode after the trip equals the
control's in 44 of 44, and the next wire is taken or refused as in the control; no level came
back editable where it was read-only. Before: 4 rows per undo kind came back EDITABLE.
A second line of this card (the second reading's F5, the seventh change): **after File >
`Save as` inside a block the window comes home on the new file**, and the next edit goes
there; before, on the old file. `keep` / `home on the old file`.

**G-3 (CONFIRM; issue 2178 Open 1).** The words of the sentence: "ASE-L went up and back",
"ASE-L took this window up to the design and back", "a thing in hand was given up", "this
sheet may not be as it was left", "the undo was switched meanwhile". `keep` / other words.
The reader read them on screen as the receipt writes them (its section 5b; the cards as
typed, its section 9).

**G-4 (OPEN, older, not built; recommendation `say`, the second batch).** A wire being drawn
(key `w`, one click) when a trip starts is let go by the trip with no word; the undo list is
kept and `u` takes the edit before it back (`m3.tcl`, rows `WIRE-hand-*`, the same before and
after). Not under the card's "thing in hand" as the engine counts it
(`undo_park_in_hand()`). `say` (one sentence at the next `u`) / `leave`.

**G-5 (OPEN, a DEFECT of the session log, older, not built; recommendation `build`, the
second batch, with item N2's card of the pick-up after `m`; ruling R4).** The line the form
`Descend into ...` writes into the session log does not name the view (`xschem descend -inst
x1` for a second schematic), and for a bussed block it does not name the copy (`xschem
descend -inst xb[1:0]`, for the designer's own way down and for the trip's way home alike).
A replay of a session that went down through a second schematic stands on the default
schematic from that way down on, and every edit of the replay after it goes into ANOTHER
FILE than the session's; a replay of ANY way down into a bussed block STOPS at that line:
Tcl reads the brackets of the unbraced name as a command (`# replay STOPPED in {...}: invalid
command name "1:0"`) and the replay ends on the bench (the closing reader's `c13.tcl`, the
same on the code before; CORRECTED in the last pass: I wrote that such a replay opens the
form `input instance number`: it never reaches it). Older, the session log's own defect; and
since ruling R1 every trip that comes home into a copy writes one such line more (`xschem
go_back 0`, `xschem descend -inst xb[1:0]`), where the trip wrote `xschem go_back 0` alone
and ended on the bench. Since this item the session itself is right after a trip, so the two now differ
where both were on the default schematic before (the reader's table, its F3):

| session | session ends, Before | replay, Before | session ends, After | replay, After |
|---|---|---|---|---|
| symbol | `blk.sch` | `blk.sch` | `blk.sym` | `blk.sym` |
| second schematic | `blk.sch` | `blk.sch` | `alt.sch` | **`blk.sch`** |
| plain | `blk.sch` | `blk.sch` | `blk.sch` | `blk.sch` |
| a copy of a bussed block (`xb[1:0]`, by the form) | on the BENCH (the trip could not come home) | stops at the line of the way down (`invalid command name "1:0"`), on the bench | in the copy | **stops at the same line, on the bench** |

`build` (the log's line names the view and the copy, and holds the name so that a replay
reads it as a name) / `leave`.

**G-6 (OPEN, older, not built; recommendation `say`, the second batch; ruling R5).** The undo
list of a level ON THE WAY is given up by a trip with no word: in `x1` a wire, not saved;
down into `x2`; a trip; up again to `x1`: `u` there takes nothing back and says nothing (the
wire stays with its `*`). The sentence of issue 2178 is noted only for the level the trip
left from. The bench itself keeps its list. `say` (the same sentence at that level's `u`) /
`leave`. One line in issue 2178's Limits now.

**G-7 (OPEN, older, LOW; recommendation `leave`; ruling R8).** About 7 kB a trip is not given
back (14 kB with a thing in hand), the same before and after the round (the reader's
`p7.tcl`: 1.1 to 1.8 MB per 200 trips on every road and both undo kinds, both builds).
`leave` / `look into it`.

**G-8 (OPEN, older, LOW; recommendation `leave`; ruling R8).** The blank page of a script's
own way down (`xschem descend` with no `-fallback` on a block whose attribute names a
missing file) asks for its autosave under the START folder (`<start folder>/colib/gone~.sch`;
nothing was written, the folder is not there). `leave` / `repair`.

**G-9 (CONFIRM; built in the second pass by ruling R9; finding F9, older, issue 2118's).**
What is left out when the trip asks whether the sheet came back as it was left: **the `lab`
attribute of every wire, the ORDER of the wire records, and white space at the END of a
wire's attributes** (of any wire, with a `lab` or without); nothing else. The order and the
white space are wider than ruling R9's words (mine; kept as built by ruling L6); the second
choice at the end of this card takes the order back.
Why: the netlister owns that attribute. It writes the net's name into the wires
(`lab=#net1`, `lab=A`) and writes it again at every netlist. The cause as measured (the
closing reader; corrected in the last pass: I wrote "in a session that had netlisted"):
while something is highlighted in the window (the netlister's own error marks, a probe;
ASE-L's entries leave one: after `Recreate` and after `Netlist and Run` in 16 of 16 typed
rounds on the user's bench) every way down names the nets of the sheet it enters, and the
way home of a trip is such a way down. A netlist with nothing highlighted leaves the list
kept on the code before the round; a highlight with no netlist gives it up there. So in a
session of ASE-L the wire the designer drew came back from every trip with that name in it, the
sheet was not byte for byte the sheet that was left, and the undo list was given up: inside
a block a wire, File > Save, Simulation > Netlist > `Recreate`, `u` took nothing back, at the
first press and at every later one (and with this item's first cut `u` said "this sheet may
not be as it was left" each time). The name is not the designer's edit, and a step of the
undo list brings its own names back. Now `u` takes the wire back and says nothing, through
`Recreate`, the netlist itself and `Highlight Non-Converged Nodes` after a netlist; after
`u` and `U` the sheet netlists to the netlist written before the `u`.
Why the order: File > `Save` writes joined the wires the window holds split (56 records for
the window's 59 on the user's bench), the read on the way home splits them again and the
pieces go to the end of the list: the wire drawn last stood at index 58 of 59 before the
entry and at 55 of 59 after it, the same 59 records (the closing reader's `gc.tcl`; my dump:
the same 10759 bytes with one record moved). With the `lab` rule alone `u` still took nothing
back there.
Why the white space: the netlister puts a newline in front of its token when the wire has
another attribute (`bus=true`, then `lab=X` on the next line). What is built takes white
space off the end of ANY wire's attributes, so a file in which only that changed during a
trip (`foo=1` followed by a newline) keeps the list too (the closing reader's control
`WSPACE`); `u` gives back the step's own records.
What still gives the list up, with the sentence: a wire's place, any other attribute of a
wire (`bus=true`), any other object's text (a device's value), a wire more or less.
`keep` / `keep the lab rule, compare the order again` (then, on the user's bench, `u` after
a netlist of a new wire takes nothing back and says the sentence) / `give the list up as
before`.

Not built because the user kept the question (COMMON.md point 76): anything said DURING a
trip (issue 1957 Open 2; ruling 9). What I searched: `/usr/bin/grep -rln` of
`hier_redescend`, `with_design_current`, `undo_trip`, `way home` under `doc/claude/issues`
against the marks `THE RULING IS STILL THE USER'S` and `for me` (nothing); `tests/headless/
owed.sh show` read for `trip`, `way home`, `undo`, `descend`, `1957`, `2118`, `2048` (rule
0643 is about the tails of a refusal, rule 1375 about a box of `descend -fallback` under
`--script`: neither is this ground).

### Look cards (for the page; typed from the first line; each was run as typed off screen at 1366x768)

**Look G-A (issue 2177).** 1. From the copy's root: `./sky130A/run.sh
sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`. Close the Tip of
the day if it is up. 2. Tools > `Launch ASE-L`; in ASE-L: Session > `Load State`, click
`ngspice_state1`, `OK`; Simulation > `Netlist and Run`; wait for `Status: Ready`. 3. In the
schematic window click the block `x1`, press `e`: the form `Descend into x1`. In its View
list pick `symbol`, press `OK`. The title bar says `bandgap.sym (read-only)`. 4. In ASE-L:
Simulation > Netlist > `Recreate`. 5. Look at the schematic window's title bar: it still
says `bandgap.sym (read-only)` (before: `bandgap.sch (read-only)`). 6. To leave: Ctrl-e (or
Edit > `Pop`), File > `Quit Xschem`; nothing was edited. (Corrected in the repair pass: I
wrote `Pop schematic`; the entry reads `Pop`, `src/actions.csv` id `edit.pop`.)
Run as typed at 1366x768 on my copy and on the code before (`u10.tcl`, records
`logs/u10_a.txt`, `logs/u10_b.txt`; the menus' entries and the form's View entry were
invoked, the key `e` was a key event on the sheet). The entry of step 4 is NOT Results >
`Highlight Non-Converged Nodes`: on this bench the run converges, and that entry makes no
trip when the log names no node (`ase::ui::conv_highlight_door`; the eleventh round's card
F-9 and my runs `u7.tcl` wrote one node's table into the log by hand). With that table the
same holds (`logs/u7_a.txt`, `logs/u7_b.txt`).

**Look G-B (issue 2178).** Steps 1 and 2 as above. 3. Click `x1`, press Ctrl-x: the title bar
says `bandgap.sch (read-only)`; Edit > `Make Editable`. 4. Click a device (the run clicked
the label `l1`), press Ctrl-c, then Ctrl-v, move the pointer: a copy hangs on it. 5. In
ASE-L: Simulation > Netlist > `Recreate`. 6. Back in the schematic window the copy is gone
and the status line says `Netlist: pending paste abandoned` (the netlist's own word, as
before the round). 7. Press `u`: nothing changes on the sheet. WHERE THE SENTENCE IS READ
(ruling R3): (a) the status line, the one line at the bottom edge of the schematic window:
`Undo: nothing to take back after ASE-L went up and back: a thing in hand was given up.` If
the bottom of the window is under the screen's edge (the window opens 1040 lines high: on a
screen of 768 lines the status line is wholly under the edge, on one of 1080 lines it is cut
through), drag the window's lower border up first, or read (b). (b) Press Alt+F5 (Tools >
`Raise CIW window`): the Command window comes to the front (`u` does not bring it up), and
its last lines hold `Undo: nothing to take back on bandgap.sch after ASE-L took this window
up to the design and back: a thing in hand was given up. Edits made from now on can be
undone.` 8. In ASE-L press Simulation > Netlist > `Recreate` ONCE MORE. If you pressed Alt+F5
in step 7 the keyboard is now in the Command window's entry line, and a `u` typed there goes
into that line: CLICK THE SCHEMATIC WINDOW'S TITLE BAR first, then press `u`: the same
sentence in both places (ruling R2: a second trip keeps it; before the repair pass `u` was
silent after the second press). 9. To leave: click the schematic window's title bar again if
you raised the Command window once more, then Ctrl-e, File > `Quit Xschem`; nothing was
edited. (Step 8's click was added in the last pass, ruling L5, on the closing reader's typed
run `gb.tcl`; the click itself was not typed by me.)
Run as typed at 1366x768 on my copy and on the code before (`u11.tcl`, records
`logs/u11_a.txt`, `logs/u11_b.txt`; the way down was Ctrl-x as a key on the sheet, the user's
key set; `Make Editable` and the ASE-L entry were invoked; Ctrl-c, Ctrl-v and `u` were keys of
the sheet). On the code before, step 7: the status line keeps `Netlist: pending paste
abandoned` and the Command window gains only `xschem undo`.
The card's own road (an EDITED block and Results > `Highlight Non-Converged Nodes`, which
alone makes the trip from an edited block) was run too, with a wire drawn first and one
node's table written into the run's log by hand (`u8.tcl`, `logs/u8_a.txt`,
`logs/u8_b.txt`, `logs/u8_a2.txt`): after the entry the Command window gained `xschem go_back
0`, `xschem descend -inst x1` and the entry's sentence, nothing else, and nothing in the
status line; `u`: 59 wires stay, the same two sentences as above; `u` again: the same;
Shift-u: nothing new. On the code before: `u` leaves the pointer's read-out in the status
line. Finding F6: with the copy of the settings the schematic window is 1307x1040 at 52,50 on
that 1366x768 screen, so its status line stands at y=1069, under the screen's edge, as every
status-line sentence of the editor does in that form: on such a screen the window is made
smaller first, or the sentence is read in the Command window.

**Look G-C (issue 2118's comparison; ruling R9; rewritten in the last pass by ruling L2).**
READ THIS BEFORE STEP 1: the card saves the block's file (steps 5 and 8), and any File >
`Save` of this block writes the file anew with your settings (the version line, wire records
joined and split anew, the netlister's names: the circuit is the same, the file is not: 42
lines differ after step 8). So the card's first line keeps a copy of the file and its last
line puts it back: with both typed, no file of the tree is left changed.
0. From the copy's root: `cp sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch bandgap.sch.kept`
1. `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`.
Close the Tip of the day if it is up. 2. Tools > `Launch ASE-L`; in ASE-L: Session > `Load
State`, click `ngspice_state1`, `OK`. 3. In the schematic window click `x1`, press Ctrl-x;
Edit > `Make Editable`. 4. Press `w`, click twice in an empty place right of the drawing,
Escape: a short wire. 5. File > `Save`. 6. In ASE-L: Simulation > Netlist > `Recreate`. 7. In
the schematic window press `u`: the wire is gone and the status line says nothing of the undo
(before the round the wire stayed; with this round's first cut the status line said "this
sheet may not be as it was left"). Shift-u: it is back. 8. Leave: `u`, File > `Save`, Ctrl-e,
File > `Quit Xschem` (nothing is asked).
9. From the copy's root: `mv bandgap.sch.kept sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch`
The block's file is then the file it was. If line 0 was skipped, `git checkout --
sky130A/xschem_libs/sky130_tests_ase/bandgap/schematic/bandgap.sch` gives the same file back
(not run by me; the file is a tracked one, `git ls-files`).
Rehearsed once AS WRITTEN at 1366x768 from the user's start line, on a scratch copy of the
workarea with a copy of the settings (`/home/analog/gbs15/R12/G/ugc.sh`, `u14.tcl`, which is
the closing reader's `gc.tcl`; records `logs/gc14.txt`, `logs/gc14_lines.txt`): line 0 exit
0; step 4: 59 wires; step 7: `u` 58 wires, the status line holds the pointer's read-out,
Shift-u 59; step 8: after File > `Save` the block's file is NOT the tree's (md5 `e9188872`,
42 lines differ), Ctrl-e goes up, Quit asks nothing; line 9 exit 0. After line 9 every one
of the 1349 files under `sky130A` of the scratch workarea has the md5 it had before line 0,
none is new, `bandgap.sch.kept` is gone, and the block's file is the tree's byte for byte.
NOT measured: where the user's own settings put the netlist of step 6 (the launcher sends
the netlists to a folder outside the workarea, `--netlist_path`, as in every rehearsal of
this round).

## Join

**The way down and up with the session log (items C, D, E).**
- `ase::hier_redescend` (`src/ase.tcl`) is where I changed which command goes down. The
  session log of a trip from a symbol now holds `xschem go_back 0` then `xschem descend_symbol
  -inst <name>` (row `G2177-L1`, `--logdir` only): a replay ends in the symbol, where the
  session ended. From a second schematic the trip writes `xschem descend -inst <name>`, the
  line the designer's own way down through the form writes too (the view is in no line of the
  log: finding F4, older).
- `descend_symbol()` and `descend_schematic()` are NOT changed; if C, D or E change what
  `descend_symbol()` logs or asks, the symbol's road of the trip follows it. `go_back()` is
  not touched.
- `undo_park_say()` (`src/save.c`) is called at the same place (`run_core()`,
  `src/scheduler.c`, not changed). If another item moves or guards that call, issue 2178's
  sentence moves with issue 2048's.
- `undo_trip_park()`, `undo_trip_back()`, `undo_trip_gone()`, `undo_trip_note()` (`src/save.c`)
  are this item's alone in the round as far as the plan says; item Z works in `src/save.c`
  on `beside_close()`, `part_is_ours()`, `save_name_holds_it()`: other functions, no shared
  line.
- In `ase::with_design_current` the variable `undokept` is still set by the line of issue
  2118 (`catch {set undokept [xschem undo_trip park]}`) and is no longer read: left as it
  stood so that that line is untouched; the join may drop the variable.
- Rows the join must keep green together: `G2177-L1`, `F2118-V1`, `F2118-V2` (turned),
  `F2118-S4` (it counts `xschem undo_trip` in the body of `ase::with_design_current`: still
  2).

**The comparison of the trip's two sheets (the second pass; for the items that change
`src/save.c`: A, E, F, Z).**
- `undo_trip_written()` (static) writes the sheet for the comparison of `undo_trip_park()`
  and `undo_trip_back()` through `write_xschem_file()`, which is NOT changed. For the length
  of that one call every wire's `prop_ptr` points at a copy without the `lab` token
  (`undo_trip_wire_text()`, static, new: `subst_token(prop, "lab", NULL)` and the white space
  at the end taken off) and the array `xctx->wire` is sorted (`qsort` with
  `undo_trip_wire_cmp()`, static, new); before the function returns the array is copied back
  as it was, wire for wire, and each wire has its own string back. So:
  an item that makes `save_wire()` read the wires through another array than `xctx->wire`
  (its coalescing copy is made only under `coalesce_wires_on_save`, which `save_schematic()`
  alone sets) changes what this comparison sees; an item that makes `write_xschem_file()`
  re-enter the event loop, free a wire's attributes, or read a wire by its INDEX during the
  write (the selection, the spatial tables) would meet the borrowed pointers and the other
  order. None is so today: `save_wire()` reads each wire's place, id and attributes from the
  array in its order, and what is in hand is known by its id (`skip_in_hand()`).
- Item Z's functions (`part_open_new()`, `part_is_ours()`, `beside_close()`,
  `write_backup()`, `save_schematic()`) and item A's (`rpn_number()`,
  `plot_raw_custom_data()`) are not touched; no line of theirs is near (the two functions
  stand between `undo_trip_note()` and `undo_trip_park()`).
- Rows that hold the rule: `G2178-W4` (every arm), `G2177-E-flow-*`, `G2177-E-Highlight` (a
  display).

**Added in the repair pass (the second reader's four points, and what the pass built).**
- **R4's defect, for items C, D and E** (they work on the way down, the way up and the
  session log): the line the form `Descend into ...` writes does not name the VIEW (`xschem
  descend -inst x1` for a second schematic) and, for a bussed block, not the COPY (`xschem
  descend -inst xb[1:0]`, the whole name, not braced): a replay of a second schematic stands
  on the default schematic; a replay of ANY way down into a bussed block STOPS at the
  brackets of that line (`invalid command name "1:0"`) and ends on the bench (corrected in
  the last pass: it does not reach the form `input instance number`; older, the session
  log's own defect, and one line more at every trip that comes home into a copy since ruling
  R1). Not built here (card G-5, the second batch). An item that changes
  what `descend_schematic()` logs (`log_action_descend()`, `src/util.c`) changes the line of
  the trip's way home with it; row `G2177-L2` replays the SYMBOL's road and stays green only
  while that road's line is `xschem descend_symbol -inst <name>`.
- The three `UNDO_WHY_TRIP_*` are 7, 8 and 9 in `src/save.c` and continue the numbers 1 to 6
  of `src/xschem.h`; `why[]` in `undo_park_say()` is indexed by them. An item that adds a
  reason in `xschem.h` must not take 7 to 9 and must add its text at the same place of the
  table.
- In `ase::hier_redescend` the lookup `xschem get_sch_from_sym <name>` reads AND CLEARS the
  form's one-shot: `::hi_descend_view_path` is set AFTER it and cleared after the one `xschem
  descend`; the `-own` arm comes first. A merged proc must keep that order. Since the repair
  pass the lookups take `$iname` (the instance's own name, from `ase::hier_level_inst $n`),
  and a new FIRST arm (`$copy > 0 && $road ne {symbol}`) goes down into one copy: `xschem
  unselect_all`, `xschem select instance $iname fast`, `xschem descend -own|-fallback $copy
  $form`. The three older arms keep `$n` and their literal texts (three questions of the
  bank prove on them).
- In `ase::with_design_current` the line `catch {xschem undo_trip back}` is asked at every
  trip and stands after the way home and after `xschem load_backup $entrysch`: a neighbour's
  early return in the restore part must not skip it (the carried note of ruling R2 is given
  back there too).
- I named items Z and H; the prompt names A, E, F, Z for `src/save.c` and H, J, K for
  `src/ase.tcl`. At the reader's reading `g12a`, `g12e`, `g12z` showed no change in the two
  files, `g12h` only `ase::meas_*`, `ase::campaign_*`, `ase::optexport*`, and there was no
  folder `g12f`, `g12j`, `g12k`: that overlap is still not read.
- Rows the join keeps green together, now: `G2177-L1`, `G2177-L2` (`--logdir`), `G2177-U*`,
  `G2177-E-*` (a display), `G2178-T-*`, `F2118-V1`, `F2118-V2`, `F2118-S4`.
- The bank: a third entry, `ase-trip-home-into-the-copy-of-a-bussed-block` (topic `ASE-L from
  inside a block`, 5 of 6 now); its proof reads the body of `ase::hier_redescend`.

**ASE-L's files `src/ase_window.tcl` and `src/ase.tcl` (items H, J, K).**
- I changed nothing in `src/ase_window.tcl`.
- In `src/ase.tcl`: `ase::hier_level_road` and `ase::hier_level_inst` (both new, placed right
  over `ase::hier_redescend`; the second leads the path's name of a copy of a bussed block,
  of one copy or of several, back to its instance and the copy's number),
  `ase::hier_redescend`, `ase::with_design_current` (one line and its comment, near the end
  of the proc: `catch {xschem undo_trip back}`). Item H's copy (`/home/analog/g12h`, read):
  its changes in `src/ase.tcl` are the Measurements' procs (`ase::meas_*`,
  `ase::campaign_*`, `ase::output_known_nodes`, ...): no proc of mine, no line near mine.
- `src/startup_quiz_bank.tcl`: my two entries stand after `recreate-in-block-names-the-bench`
  (topic `ASE-L from inside a block`, 4 of 6 now); H added entries elsewhere. After the join:
  `echo 'puts [info complete [read [open src/startup_quiz_bank.tcl]]]' | tclsh` says 1 here.
- `tests/run_regression.tcl`: two lines in each list, right before
  `"headless/test_no_untitled_litter"]`.

## The neighbouring states tried

- Both kinds of undo, every row. No display (`--nogui`), a display, the session log on.
- A level two down, through a second schematic; an unsaved edit on the level between.
- A bench with an unsaved edit above the symbol (carried trip: the way home is asked, form
  `1`); the trip that put the autosave aside with a bench its own work flagged.
- A second tab on the same bench standing in the same symbol (`m4.tcl`): the trip in the
  first tab does not move the second; `u` there says nothing.
- A read-only level (the form's default), `descend_readonly` on and off.
- Something in hand (COMMON.md point 29): a copy after Ctrl-v, a symbol being placed, a wire
  being drawn (`m3.tcl`); inside a symbol sheet `xschem place_symbol` takes nothing in hand.
- A trip that ends above (the block's file away): no note (row `G2178-N5`). Not tried by me:
  the window closed during the trip (the engine's check of the window is the one issue 2118
  has; the second reading of the eleventh round drove it for the list).
- A sheet saved under another name inside a block before the trip (`m5.tcl`, `SAVEAS`): home
  on the sheet under its new name; before, on the old file.
- A way home that is refused (an unsaved bench whose autosave file cannot be written when the
  trip comes home; `m5.tcl`, `REF-enter`, `REF-entersym`): from the symbol as from the block
  the trip ends on the bench with the same sentence (`ase: this window is left on 'tb.sch',
  above the sheet you were on: ...`), the bench's edits and its `*` kept; the same before and
  after.
- The second face through the form's own View list, as typed, on a scratch copy of the user's
  bench with a second view `schematic_alt` (`u9.tcl`, `logs/u9_a.txt`, `logs/u9_b.txt`).
- A block with no edit and only a thing in hand (`m6.tcl`): the sheet is not flagged, a
  netlist of the design is not refused from it, the trip is made, the thing is given up and
  `u` says the sentence (a copy after Ctrl-v; a symbol being placed).
- Not tried: a campaign under way, `Re-run Point` under way, a second ASE-L session window, a
  run directory that cannot be written, the user's own screen.

## Findings

### F1 HIGH, older, CURED by this item: an unsaved edit of a level on the way left the window
Down through a second schematic of the cell, a wire drawn there and not saved, down into a
block inside it, any trip of ASE-L: the level between came back as the cell's default
schematic without the wire and without its `*`; the edit was only in `<cell>~.sch` beside
the cell and nothing said so (`m1.tcl`, `VIEW-two-midedit-*`, `logs/m1_b.txt`). After: the
way up shows the second schematic with the wire and its `*`, the autosave file untouched
(row `G2177-V4`).

### F2 MEDIUM, older, CURED: a level on the way came back in another mode
A block opened read-only (as the form leaves it) with levels opening editable came back
EDITABLE after a trip from below it; the other way round a block made editable came back
read-only (`MID-ro0-form-*`, `MID-ro-plain-*`). Rows `G2177-R2`, `R1`. Card G-2.

### F3 LOW, older, CURED: the window's mode after a trip from an edited symbol
Home in the symbol, but `xschem get netlist_type` said `spice` where it said `symbol`
(`SYM-edit-*`). Row `G2177-S3`.

### F4 MEDIUM (LOW before this item), older cause, NOT built: the session log does not name the view picked in the form
The way down through a second schematic picked in the form writes `xschem descend -inst
<name>` into the session log, the line of the plain way down (through the form's own View
list as typed: `logs/ld_u9_a/Xschem.log`, line 31; with the one-shot set by hand: `m5.tcl`,
`LOG-view`; the same on both builds): a replay of such a session stands on the cell's DEFAULT schematic from that
way down on. Before this item a trip brought the session itself to the default schematic,
so a replay that held a trip ended where the session ended, by accident; now the session
stays on the second schematic and the replay does not. The cause is the form's line, not the
trip's (the trip writes the same line as the designer's own way down). Its place:
`descend_schematic()` (`src/actions.c`), where the way down knows that the file came from the
form (`descend_sch_origin` 3). On the join's ground with the session log (items C, D, E).
Card G-5 (OPEN): `log the view` (a line that a replay can take to the same sheet) / `leave`.
The symbol's road replays right (`xschem descend_symbol -inst <name>`, row `G2177-L1`).

### F5 LOW, older, NOT built: a wire being drawn is let go by a trip with no word
Card G-4.

### F6 LOW, older, NOT built: at 1366x768 with the copy of the settings the status line is under the screen's edge
The schematic window comes up 1307x1040 at 52,50 on a 1366x768 screen (the geometry of the
settings copy), and the status line's row is at y=1069 (`logs/u8_a2.txt`). Every sentence
the editor says there (issue 2048's, the refusals of the way down, this item's) is out of
view in that form until the window is made smaller; the Command window has the whole
sentence. Not this item's to change.

### F7 LOW, older, on the card's own road: in the user's library layout the title bar cannot tell two schematics of a cell apart
Both are `<view>/bandgap.sch`, and the title bar says `bandgap.sch (read-only)` for either
(`logs/u9_b.txt`): before this item the trip moved the window from one to the other with
nothing on the screen changing. Cured by 2177 for the trip; the title bar itself is as it was.

### F8 LOW, older (the eleventh round's card F-9 and this round's card as the user read it): the card's hand steps name an entry that makes no trip on the user's bench
"Results > `Highlight Non-Converged Nodes`" after `Netlist and Run` on `tb_bandgap`: the run
converges, the log names no node, and the entry returns before any trip. The off-screen runs
of both rounds wrote a node's table into the log by hand. By hand the same is seen with
Simulation > Netlist > `Recreate` (look G-A above, run as typed).

### F9 HIGH by what the designer loses, older (issue 2118's check; `u` does the same Before and After), found in the repair pass, CURED in the second pass (ruling R9; `## Second pass`): with a highlight standing in the window, as in every session of ASE-L after an entry (I wrote "in a session that netlists": corrected in the last pass), the undo list is not kept across a trip
Steps (`/home/analog/gbs15/R12/G/rp/q3.tcl`, a real session in the user's library layout,
records `logs/q3_a.txt`, `logs/q3_b.txt`): a session; from the block's symbol one press of
Simulation > Netlist > `Recreate` (or the netlist itself); up; into the block `x1` by the
form, editable; a wire drawn; then ANY trip (Results > `Highlight Non-Converged Nodes`, or
the trip with an empty script); `u`.
- With NO netlist before in the session: `u` takes the wire back, on both builds (the row
  `F2118-D2`, and the second reader's 900 quiet trips, are of this kind).
- With one netlist before: `u` takes NOTHING back, on both builds. Before: nothing is said
  (the status line keeps the pointer's read-out). After: `Undo: nothing to take back after
  ASE-L went up and back: this sheet may not be as it was left.`
**The designer's ordinary flow** (`rp/q4.tcl`, `logs/q4_a.txt`, `logs/q4_b.txt`; a real
session, no netlist before): inside the block a wire is drawn, File > Save, Simulation >
Netlist > `Recreate`, `u`; three times over. At EVERY press, the first included, `u` takes
nothing back on both builds (the netlist the trip itself writes names the wire). Before:
nothing said. After: the sentence above, each time. So the list of issue 2118 comes back
only from a trip that writes no netlist in a session that has written none: the suites'
trips and `Highlight Non-Converged Nodes` before any netlist, which a real session never
is.
Cause, measured (a temporary dump of the two sheets `undo_trip_back()` compares, taken out
again before the last build; `logs/f9_sheet_before_trip.txt`,
`logs/f9_sheet_after_trip.txt`): ONE line differs, the wire the designer drew: `N 300 300 400
300 {}` when the list went aside, `N 300 300 400 300 {lab=#net1}` after the trip. While a
highlight stands in the window (as measured by the closing reader; I wrote "once the session
has netlisted"), the trip's way home names the new wire in its attributes; issue 2118 gives
the list back only when the sheet is byte for byte the sheet that was left. So in a real
session (every one has a netlist after the first `Netlist and Run`) the list of an edited
block is given up at every trip that is made from it (`Highlight Non-Converged Nodes` from
an edited block; the netlist entries from a block whose edits are SAVED, which keep their
steps on the list). This item's sentence now says so at the `u`; the words "this sheet may
not be as it was left" are true to the byte and alarming for what happened (a net's name in
a wire's attributes). Not built: no ruling asks for it, it is issue 2118's rule ("in every
doubt the list is given up"), and what may be left out of that comparison is a choice. Card
G-9, sized: about 30 to 40 lines of C in `undo_trip_back()` (`src/save.c`): the two written
sheets are compared with the `lab` attribute of every wire left out (the netlister rewrites
it at every netlist; a step of the list brings its own back); rows: the flow above for both
undo kinds through `Recreate`, the netlist and `Highlight Non-Converged Nodes` after a
netlist, and a control where a wire's coordinates differ (the list is still given up). What
it changes for this item: the sentence "this sheet may not be as it was left" would then be
left for a sheet that really came back otherwise. Row `G2177-E-Highlight` runs BEFORE the suite's first netlist for this reason and says
so.

## Gaps I know of

- Not run: the full regression (the driver's); the port; anything on a merged copy.
- The two look cards were run as typed off screen at 1366x768 only (not at 1920x1080, not on
  the user's screen); menu entries were invoked, not clicked.
- The second face of 2177 (a second schematic) has no hand steps on the user's bench as it is
  (its form lists none for `x1`): it was typed on a scratch copy with a view added (`u9.tcl`).
  The suite's rows set the one-shot as the form's commit sets it (the suites' library is flat
  and the form lists only `schematic` and `symbol` there).
- An embedded symbol, a generator, a sheet from the web, a schematic placed as a symbol: the
  plain road by rule (`ase::hier_level_road`), not driven by a row (the issue's Limits).
- 2178 with the Command window closed: not driven; the sentence goes the road of issue
  2048's (`undo_say()`), which I did not change.
- A text and a pin being placed at the trip: by the engine's list (`undo_park_in_hand()`),
  not driven; a copy and a symbol are.

## What the driver must decide

(After the repair pass. Points 1 to 5 of the first cut were ruled in
`/home/analog/gbs15/R12/rulings12_G1.md`: G-1, G-2, G-3 stand as CONFIRM cards, G-4 and G-5
are open cards of the second batch, the look card with `Recreate` stands.)

1. **F9 / card G-9: ruled (R9) and BUILT in the second pass**; the card is a CONFIRM card
   now (what the comparison leaves out, and why).
2. Whether the note of issue 2048 (after a way down and up) should be carried over a trip
   too. Not built: that issue's own row `N4` takes its note off at a second look, and ruling
   R2 names the note of issue 2178.
3. Nothing else: the rulings R1, R2, R3 and R6 are built, the cards of R4, R5, R7 and R8
   are written (`## Repair pass`).

## Repair pass

The coordinator's message was read at 05:22 (by `date`; limit 100 minutes, to 07:02). The
rulings: `/home/analog/gbs15/R12/rulings12_G1.md`; the second reading:
`/home/analog/gbs15/driver/verify12_G1.md`. The reader's probes were copied into my folder
(`/home/analog/gbs15/R12/G/rp/`: `lib.tcl`, `p1.tcl`, `p2.tcl`, `p5.tcl`, `p13.tcl`,
`p14.tcl`, `p15.tcl`) and run from there (`pg.sh`); nothing was written in the reader's
folder. Records: `/home/analog/gbs15/R12/G/logs/` (`tally.txt` from `=== chain R start`).

### What changed, by ruling

**R1 (the reader's F10, HIGH, older): BUILT, in Tcl; `descend_schematic()` is not changed.**
- Measured first, on my copy before any edit, with the reader's three probes
  (`logs/p13_a_m0.txt`, `logs/p14_a_m0.txt`, `logs/p15_a_m0.txt`): 8 of 12 trips of `p13`
  and 8 of 12 presses of `p15` left the window on the bench (every one from a copy's
  schematic or second schematic; the 4 from the symbol came home), and `p14`'s unsaved wire
  was left in `blk~.sch` / `alt~.sch` alone. As the reader found.
- The engine has the door (so the pass did not stop at the measurement): with the instance
  selected, `xschem descend -fallback|-own <copy's number> <form>` goes into that copy
  (`descend_schematic()`'s own argument; the dispatcher's form `descend [-fallback] [n]
  [notitle]`).
- Built: `ase::hier_level_inst` (new, `src/ase.tcl`) leads a name of the path back to
  {the instance's own name, the copy's number}: number 0 when the name is an instance's own
  (`xschem instance_number`), else the instance whose name `xschem expandlabel` expands to a
  list that holds it (only names with `[`, `,` or `*` are expanded, and only when the plain
  lookup found nothing). `ase::hier_redescend` asks it once a level, takes the instance's
  own name for its lookups (`xschem get_sch_from_sym`, `xschem getprop instance ...
  cell::name`) and for `ase::hier_level_road`, and a new first arm goes down into the copy:
  the selection cleared with no line of the session log (`xschem log_action -suppress push`
  / `pop` round `xschem unselect_all`, as `xschem descend -inst` clears it), `xschem select
  instance <name> fast`, `xschem descend -own|-fallback <number> <form>`, the form's one-shot
  set round it for a second schematic. Nothing is asked in the trip. The three older arms
  are untouched.
- After (`logs/p13_a_fin.txt`, `logs/p14_a_fin.txt`, `logs/p15_a_fin.txt`): `p13` 12 of 12
  trips home in the copy they left; `p14`: after the trip the wire is on the sheet with its
  `*` and `u` takes it back, both undo kinds, the three roads; `p15` 12 of 12 presses of the
  real entries home on the same sheet in the same copy. The reader's 204 trips on blocks
  that are not bussed again on the new code: 408 `HOME-OK` with the controls, no `BAD`
  (`logs/p1_a.txt`); its mode rows and G-1 rows line for line as its own record (`diff`:
  nothing; `logs/p2_a.txt`).
- The neighbours (`rp/r1n.tcl`, `logs/r1n_a_s2.txt`, both undo kinds, 17 of 17 SAME): a
  bussed block written as a list (`xl,xr`), an ascending range (`xu[0:2]`), four levels deep
  (a copy, two plain blocks, a copy again: each level of the way up as it was left), a copy
  read-only by the form (read-only after, a wire refused), a second tab standing in ANOTHER
  copy of the same block (not moved), a selection standing on the bench when the way home
  starts (the trip writes `xschem go_back 0`, `xschem descend -inst xb[1:0]`: the two lines a
  block that is not bussed writes; before the scope above it wrote `xschem unselect_all`
  between them, `logs/r1n_a.txt`).
- Time: measured, built and seen on the three probes between 05:22 and 05:26; its rows by
  05:31. Inside the 45 minutes.

**R2 (the reader's F1, MEDIUM): BUILT, in C.** `undo_trip_park()` keeps the reason and the
sheet's name of a note of a trip that waits when the next trip starts (this window, this
level, this sheet, the list empty: `undo_trip_carry`, `undo_trip_carry_cell`), and
`undo_trip_note()` puts it back at the trip's end when the trip has nothing newer to say,
the window stands on that level and sheet, and the list is still empty. Nothing is said
during the trip. The reader's `p5` on the new build (`logs/p5_a_r2.txt`): `TWICE-disk` and
`TWICE-memory` say the sentence in the status line and the Command window after the second
trip, nothing during it; its 18 rows of 50 trips: 900 of 900 `u` took the edit back and said
nothing.

**R3 (papers): DONE.** Look card G-B, steps 7 and 8, and issue 2178 ("Where it is read") say
where the sentence is read: the status line at the bottom of the schematic window; the
Command window after Alt+F5. Run as typed, below.

**R6 (papers and rows): DONE.** The seventh change is item 7 of "What changed that nobody
asked for" and a second line of confirm card G-2; `Pop` in look G-A; 15 for 14; the eight
suites are in the table below; `G2177-L2` REPLAYS the symbol's road (the session's lines of
the log through `replay_action_log_run`); `G2177-E-Recreate`, `G2177-E-netlist` and
`G2177-E-Highlight` drive the real entries in a session.

**Cards (R4, R5, R7, R8): WRITTEN, nothing of them built.** `## Decisions that are the
user's`: G-1, G-2, G-3 CONFIRM with the reader's tables; G-4 open (`say`); G-5 (R4: the
session log names neither the view nor the copy: `build`, the second batch); G-6 (R5: the
list of a level on the way: `say`, the second batch); G-7 and G-8 (R8: `leave`). Limits
lines: issue 2177 (the session log, a bussed block in the log, memory, the blank page, Save
as), issue 2178 (a level on the way, the netlister's names in the wires, a second trip). `## Join`
names R4's defect for items C, D and E, with the reader's four points.

### What I changed that no ruling asked for

1. A third question in the bank, `ase-trip-home-into-the-copy-of-a-bussed-block` (the topic
   holds 5 of 6), and the `why` of `undo-says-why-after-ase-trip` reworded (a second press;
   Alt+F5; 409 of 420 characters) with one more proof term.
2. The way down into a copy clears a standing selection inside a scope that writes no line
   of the session log (above): otherwise a trip from a copy could write a line a trip from a
   plain block does not.
3. The note is carried also while the undo is off (row `T-off`): `u` says nothing while it
   is off, and why once it is on again, as after one trip.
4. In "What it does now" and "The cause" of the two issue files: the paragraphs of what R1
   and R2 built. Issue 2118's file: not touched in the pass.
5. For finding F9 a temporary dump stood in `undo_trip_back()` for one build and one probe
   run; it was taken out before the next build (`/usr/bin/grep -c` of its two marks in
   `src/save.c`: 0).

### What is not done

- **F9 / card G-9** (HIGH, older, issue 2118's): in a session of ASE-L (a highlight stands) the undo list is
  not kept across a trip; `u` now says "this sheet may not be as it was left" at every such
  `u`. Measured, sized, not built in this pass. (BUILT in the second pass, below.)
- The note of issue 2048 is not carried over a trip (that issue's row `N4` takes it off at a
  second look; R2 names the note of issue 2178).
- A bussed block from the user's start line: the user's bench holds none; R1 was driven
  through the real entries on the suites' session bench (group `E`) and the reader's `p15`.
- The repair pass's rows against MY FIRST CUT: the first cut cannot be run any more (nothing
  is stashed). Red on the first cut is the measurement above (`*_m0.txt`, taken on my copy
  before the first edit of the pass) for R1 and the reader's `TWICE` rows for R2; red on the
  code before the round is in the table.
- Look card G-A was not run again (its one change is the label `Pop`); neither card at
  1920x1080; the full regression (the driver's).

### The rows of the pass, and red on the code before the round

`test_ase_trip_home_takes_its_sheet_2177`, per undo kind: `U1` (two copies and four: the
first, one between and the last; the schematic and a second schematic; 10 trips a kind, each
home in its copy, nothing asked, the form of the copy's number not opened), `U1b` (the log
scope closed again), `U2` (an unsaved wire in the last copy of two: on the sheet with its
`*`; `u`, `U`), `U3` (the last copy of four on a second schematic, the wire, its autosave
file untouched), `U4` (two bussed levels one under the other, a wire in each), `U5` (a copy
on a second schematic, read-only, as a level ON THE WAY), `U6` (the level `Yes` opened on a
bussed block: `-own` with the copy's number), `U7` (the symbol of a bussed block, a wire),
`U8` (`ase::hier_level_inst` by itself). Once: `L2` (the replay), `L3` (the trip's lines from
a copy with a selection standing; both `--logdir`), `E-Highlight`, `E-Recreate`, `E-netlist`
(a display).
`test_u_says_why_after_ase_trip_2178`, per undo kind: `T-hand`, `T-sheet`, `T-kind` (the
cause, a second trip, `u` says it, once in the Command window, nothing during the second
trip; two trips more and `u` says it again), `T-quiet` (eight trips, an edit before each and
`u` after each: every `u` takes its edit back and says nothing), `T-own` (the note waits, an
edit of one's own, a trip: that list is kept), `T-newer` (the second trip gives up a thing
in hand: the newer cause), `T-off` (the undo off during the first trip, a second trip while
off), `T-left` (the designer went up and down between the trips: nothing is said).
On the code before the round (my suites' files, the binary and the Tcl of
`/home/analog/g11z`; `logs/s_b_*`): the suite of 2177 `47 FAILED (8 passed)` on a display
and `50 FAILED (8 passed)` with `--logdir`: of the pass's rows red there `U1` to `U7` per
kind, the group at `U8` (the proc is not there), `E-Highlight`, `E-Recreate`, `E-netlist`,
`L2`, `L3`; green there and after `U1b`. The suite of 2178 `25 FAILED (23 passed)`: of the
pass's rows red `T-hand`, `T-sheet`, `T-kind`, `T-newer`, `T-off` per kind; green there and
after `T-quiet`, `T-own`, `T-left` (what stays).

### The runs, with their counts

After the last change of code (`src/ase.tcl` at 05:51; the last `make` at 05:48, which
compiled `src/save.c` alone, exit 0, no warning), of a suite (05:51) and of the bank
(05:39), one suite at a time through `run_suites.sh` (`rs.sh`), 05:51 to 05:57:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_trip_home_takes_its_sheet_2177` | 52 | 55 | 58 |
| `test_u_says_why_after_ase_trip_2178` | 46 | 48 | 48 |
| `test_undo_kept_across_ase_trip_2118` | 38 | 43 | 43 |
| `test_startup_quiz` | 642 | 727 | 727 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_own_schematic_taken_is_logged_2119` | 7 | 7 | 13 |
| `test_ase_way_home_is_asked_1957` | 24 | 29 | |
| `test_ase_way_home_sentence_comes_down_2127` | | 16 | |
| `test_walks_leave_window_1916` | | 212 | |
| `test_netlist_keeps_selection_1923` | 146 | 159 | |
| `test_registered_banner_1626` | 10 | 10 | |
| `test_home_isolation` | 123 | 123 | |
| `test_no_untitled_litter` | 21 | 21 | |
| `test_thing_in_hand_given_up_by_u_2117` | | | 36 |
| `test_u_gives_up_a_line_or_a_shape_2045` | | | 185 |

`tclsh tests/headless/issue_stamp.tcl` after the last edit of an issue file: `ISSUE-STAMP: ok (0 problems)`.
Each of the three suites alone as the full regression's display lane starts it (`lane.sh`):
exit 0, `OVERALL: ok` with 58, 48 and 43 checks, nothing left in the startup folder, `git status --short` of my copy 11 lines as before; `/home/analog/g11z` shows no change.

The family and the eight suites of R6, on the arms each is registered for (05:36 to 05:43,
after the last `make` that changed what the binary does, 05:35; since then `src/save.c`
changed in two comments and `src/ase.tcl` in the scope round `xschem unselect_all`, and the
suites nearest to that line ran again in the table above). All PASS:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_u_says_why_after_a_way_up_2048` | 42 | 44 | |
| `test_ase_way_home_is_asked_1957` | 24 | 29 | |
| `test_own_schematic_taken_is_logged_2119` | 7 | 7 | 13 |
| `test_ase_way_home_sentence_comes_down_2127` | 2 | 16 | 16 |
| `test_ase_netlist_in_block_unsaved_1935` | 29 | 33 | |
| `test_ase_netlist_refused_in_edited_block_1937` | 22 | 25 | |
| `test_ase_op_cards_on_edited_bench_1938` | 26 | 28 | |
| `test_level_file_of_another_session_1999` | 58 | 89 | |
| `test_netlist_keeps_selection_1923` | 146 | 159 | |
| `test_netlist_or_save_gives_up_a_move_2028` | 847 | 844 | |
| `test_tab_way_up_shows_own_bench_2040` | SKIP (no X) | 32 | |
| `test_walks_leave_window_1916` | 151 | 212 | |
| `test_descend_refused_without_autosave_1951` | 49 | 53 | |
| `test_undo_kept_across_a_look_2008` | 137 | 144 | |
| `test_undo_kept_when_block_is_as_it_was_2047` | 58 | 58 | |
| `test_u_gives_up_a_line_or_a_shape_2045` | 166 | 166 | 185 |
| `test_thing_in_hand_given_up_by_u_2117` | 2 | 2 | 36 |
| `test_short_form_after_yes_2038` (R6) | 3 | 14 | 14 |
| `test_walks_stay_on_the_sheet_2039` (R6) | 47 | 55 | 59 |
| `test_way_down_form_and_attribute_2009` (R6) | 16 | 36 | 36 |
| `test_export_view_and_selection_2004` (R6) | 30 | 73 | |
| `test_pin_names_stay_on_a_symbol_sheet_2046` (R6) | 135 | 147 | |
| `test_status_label_follows_tab_2079` (R6; in `dcases` alone) | | 12 | |
| `test_wave_axes_dialog_1927` (R6) | 77 | 221 | |
| `test_wire_or_line_begun_given_up_at_way_up_2114` (R6) | 51 | 54 | |
| `test_home_isolation` | 123 | 123 | |
| `test_registered_banner_1626` | 10 | 10 | |
| `test_no_untitled_litter` | 21 | 21 | |
| `test_ase_saved_results_1705` | 79 | 92 | |
| `test_ase_core` | 697 | 697 | |

Reds met on the way and cured before the table above (each a row or a text of mine, none of
the product): `G2177-E-Highlight` first stood after the suite's netlist rows and met finding
F9 (moved before them, and the finding written); `G2177-U6` expected the question at the way
down, which is not asked without a display (the row no longer counts it); `G2177-L2` expected
a wire that a script's `xschem wire` does not write into the session log (the row reads the
log's lines and where the replay ends); `test_startup_quiz` row `A9`: my reworded `why` was
469 characters for 420 (shortened to 409).
`test_tab_way_up_shows_own_bench_2040` skips itself without a display, as before. Not run
again in the pass: `test_hi_descend` (unregistered, NORESULT before and after the round),
`test_descend_doors_1228` with a display (registered without one), `test_ase_core --logdir`
(`NT17`, `NT18`, older), `test_ase_simchoice_1395`, `test_fluid_capture_1817`.

**Look card G-B as typed, with its new steps** (`u12.tcl`, from the user's start line on a
scratch copy of the bench folder with the copy of the settings, 1366x768, the simulator copy
`/home/analog/gbs15/R9/simbin/ngspice`; record `logs/u12_a.txt`): after `Recreate` the
status line says `Netlist: pending paste abandoned`; `u`: the short sentence in the status
line (its label at y=1069 on that screen, under the edge), the whole sentence in the Command
window; Alt+F5 as a key on the sheet: the stacking goes from `.ciw .libmgr .ase4
.ase4.logwin .x1 .` to `.libmgr .ase4 .ase4.logwin .x1 . .ciw` (the Command window in front),
and it holds the whole sentence; `Recreate` a SECOND time, `u`: the same sentence in both
places. Nothing was saved; the scratch copy and the settings copy were removed.

### What the closing reader should press

1. **R1, other shapes of a bussed block:** a bussed block whose `schematic` attribute names
   ANOTHER file that is there; a symbol sheet that holds a bussed block; a copy entered
   read-only by `descend_readonly` (the key, not the form); a name with a multiplier
   (`2*xb[1:0]` expands one name twice: the first place is taken); a trip whose own work
   deletes or renames the bussed block; a campaign's netlist from inside a copy.
2. **R1 and the session log:** the trip's lines from a copy against the lines from a plain
   block when the trip's work leaves a selection, a thing in hand, or a highlight on the
   bench; `xschem get actionlog_suppress` after a way home that FAILS in the copy's arm (the
   scope is closed by its own `catch`; row `U1b` reads it after trips that came home).
3. **R2:** the first trip in one window and the second in another; a second trip that ends
   above (the note is dropped, by rule); the undo switched to the other kind BETWEEN the two
   trips; a way up and down between them (row `T-left`: nothing said); a tab closed while a
   carried note waits; fifty presses in a row with no edit (the sentence at each `u`, nothing
   else).
4. **F9:** inside a block a wire, File > Save, Simulation > Netlist > `Recreate`, `u`
   (nothing is taken back; the sentence names the sheet): whether the sentence there is one
   the user should read at every netlist, until card G-9 is ruled.
5. **`-own` with a copy's number on a display:** the question once at the way down, none in
   the trip (row `U6`), and `No` at the way down (no level is opened; no trip to make).
6. **The papers:** card G-5's table against a replay of a way down into a copy (I wrote here
   that the form `input instance number` opens in the replay; the closing reader replayed it:
   it stops at the brackets of the line; card G-5 is corrected); look card G-B's steps 7 and
   8 by hand.

## Second pass

The coordinator's message was read at 06:00 (by `date`; limit 50 minutes, to 06:50); ruling
R9 at the end of `/home/analog/gbs15/R12/rulings12_G1.md`. Records:
`/home/analog/gbs15/R12/G/logs/` (`tally.txt` from `=== chain S start`; the red records
`red2_*.txt`; the two sheets of the user's block `f9b_real_block_before_trip.txt`,
`f9b_real_block_after_trip.txt`).

### What changed

**In `src/save.c`, one function and two new ones, all static, all the trip's own:**
`undo_trip_written()` (it writes the sheet for `undo_trip_park()` and `undo_trip_back()`),
`undo_trip_wire_text()` (new), `undo_trip_wire_cmp()` (new). `undo_trip_back()`'s own lines
are as they were: it compares the two written sheets byte for byte, and both are now written
- **without the `lab` attribute of every wire** (ruling R9): `subst_token(prop, "lab", NULL)`,
  and the white space at the end of the wire's attributes taken off (the netlister puts a
  newline in front of the token when the wire has other attributes: `bus=true\nlab=X`);
- **with the wires in one order** (NOT in ruling R9; mine, and why is below): `qsort` by
  place, then by the attributes as compared.
For the length of the one call of `write_xschem_file()` (not changed) each wire points at its
attributes without the token and the array stands sorted; before the function returns the
array is copied back as it was, wire for wire, and each wire has its own string back. No
other function of `src/save.c` is touched (not `part_open_new()`, `part_is_ours()`,
`beside_close()`, `write_backup()`, `save_schematic()`, `rpn_number()`,
`plot_raw_custom_data()`, nor `write_xschem_file()`, `save_wire()`). No temporary dump is
left (`/usr/bin/grep -c` of its marks in `src/save.c`: 0).

**Why the order of the wires, which the ruling did not name.** With the `lab` rule alone the
suites' session flow was green, and the flow AS TYPED on the user's bench was not: from their
start line, with the copy of their settings, in `bandgap`: a wire by the keys, File > Save,
Simulation > Netlist > `Recreate`, `u`: nothing taken back, and the sentence (`u13.tcl`,
first run). The two sheets of that comparison, dumped once (the dump taken out again): 10759
bytes each, the same records, ONE of them at another place: the wire just drawn, last of the
88 lines when the list went aside, at line 85 after the trip. File > `Save` writes joined the
wires the window holds split, the read on the way home splits them again and the pieces go to
the end of the list (the closing reader's measurement; I wrote here "the editor puts its
wires in order"); the window before the trip had the new wire last. The order in which a sheet's wires are listed is not the designer's, as a net's name in
a wire is not. Without it ruling R9's own flow is not cured on the user's bench; with it:
`u13.tcl` again: round 1 `u`: 59 wires to 58, nothing said, Shift-u 59 again; round 2 the
same (60, 59, 60) (`logs/u13_a.txt`). A third choice of card G-9 gives it back.

**The white space,** measured: on a build without that line the round of the flow with a
wire that has another attribute (`bus=true`) is red (`logs/red2_2177_display_without_the_trim.txt`).

**Beside the code:** a question of the bank, `undo-after-netlist-in-a-block` (topic `Undo and
blocks`, 5 of 6 now; 186 and 334 characters), with a proof on the two new functions; row
`G2177-E-Highlight` back behind the suite's netlists; issue 2118's Limits, issue 2178's
Limits, card G-9 (CONFIRM), `## Join` (the comparison, for items A, E, F, Z).

### The rows, and how each was seen red

In `test_ase_trip_home_takes_its_sheet_2177`, group `E` (a real session; a display):
- `G2177-E-flow-disk`, `G2177-E-flow-memory`: in the block a wire, File > Save, `Recreate`,
  `u`; a wire, File > Save, the netlist itself, `u`; a wire that has another attribute
  (`bus=true`), File > Save, `Recreate`, `u`; a wire (not saved), `Highlight Non-Converged
  Nodes`, `u`: each `u` takes its wire back and says nothing. RED on the repair pass's code
  (`logs/red2_2177_display_before_second_pass.txt`: every round `0:Undo: nothing to take back
  after ASE-L went up and back: this sheet may not be as it was left.`).
- `G2177-E-flow-<kind>-netlist`: after `u`, `U` and File > Save the session's netlist is the
  one written before the `u`, byte for byte. Green before too (what stays).
- `G2177-E-Highlight` stands behind the suite's netlists again: RED there on the repair
  pass's code (the same record), green now.
In `test_u_says_why_after_ase_trip_2178`, group `W`, per undo kind, every arm (the trip's
work writes the bench's netlist with `xschem netlist`; the block's resistor is not wired to
its pin A, and the designer's wire joins them):
- `W1`: a wire, File > Save, a netlist, `u`, three times over (the wire that joins the
  resistor to A, one that lengthens that net, one that hangs free): taken back, nothing said,
  and the netlist had `R1 A B 1k`. `W2`: after a netlist an unsaved wire and a trip without
  one; a saved wire with `bus=true` and a netlist. `W3`: a wire, save, netlist; `u`, save,
  netlist (the resistor is off A); `U`, save, netlist: the first netlist again, byte for
  byte. These three WERE green on the repair pass's code too: nothing was highlighted on
  the suites' fixture, and the netlister's name reaches the window's wires only while a
  highlight stands (the closing reader's F3). Since the last pass (ruling L3) the group goes
  down with a highlight standing on the bench, and the three are red on the code before the
  round on every arm: `## Last pass`.
- `W4`, the controls (the block's file is changed on disk while the window is above): only
  the wire's `lab` differs: kept; only the ORDER of the wire records differs: kept; the
  wire's place differs, the wire has another attribute, a device's text differs: given up,
  and `u` says that the sheet may not be as it was left. RED on the repair pass's code for
  `lab` (`logs/red2_2178_display_before_second_pass.txt`: `lab:ok:0:sheet`), RED for `order`
  on the build with the `lab` rule alone (`logs/red2_2178_display_order_before.txt`:
  `order:ok:0:sheet`); the three that give the list up are the same before and after.
On the code before the round (`/home/analog/g11z`, a display): the suite of 2177 `49 FAILED
(10 passed)`, the suite of 2178 `27 FAILED (29 passed)`.

### The runs, with their counts

After the last change of code (the last `make` at 06:13, `src/save.c` alone, exit 0, no
warning) and of a suite (06:12), one suite at a time (`rs.sh`), 06:14 to 06:19:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_trip_home_takes_its_sheet_2177` | 52 | 59 | 62 |
| `test_u_says_why_after_ase_trip_2178` | 54 | 56 | 56 |
| `test_undo_kept_across_ase_trip_2118` | 38 | 43 | 43 |
| `test_u_says_why_after_a_way_up_2048` | 42 | 44 | 44 |
| `test_undo_kept_across_a_look_2008` | 137 | 144 | 144 |
| `test_undo_kept_when_block_is_as_it_was_2047` | 58 | 58 | 58 |
| `test_startup_quiz` | 643 | 728 | 728 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_u_gives_up_a_line_or_a_shape_2045` | 166 | 166 | not run |
| `test_thing_in_hand_given_up_by_u_2117` | 2 | 2 | not run |
| `test_mem_undo_header_1914` | 20 | 20 | not run |
| `test_undo_snapshot_checked_1973` | 24 | 29 | not run |
| `test_ase_netlist_in_block_unsaved_1935` | 29 | 33 | not run |
| `test_ase_netlist_refused_in_edited_block_1937` | 22 | 25 | not run |
| `test_netlist_keeps_selection_1923` | 146 | 159 | not run |
| `test_netlist_or_save_gives_up_a_move_2028` | 847 | 844 | not run |
| `test_ase_way_home_is_asked_1957` | 24 | 29 | not run |
| `test_registered_banner_1626` | 10 | 10 | not run |
| `test_no_untitled_litter` | 21 | 21 | not run |

Every figure is an `ALL PASS (<n> checks)` of one run through `run_suites.sh` on my build, with
`skips=0` and no `FAIL` line in its output (`logs/s_a_<arm>_<suite>.txt`). Nothing was red
at the end. The same chain on the code before the round, a display: the suite of 2177 `49
FAILED (10 passed)`, the suite of 2178 `27 FAILED (29 passed)` (`logs/s_b_display_*.txt`).

`tclsh tests/headless/issue_stamp.tcl` after the last edit of an issue file: `ISSUE-STAMP: ok (0 problems)` (run at 06:21; the issue files were last written at 06:14). The
three suites lane-style (`lane.sh`): exit 0 each, `OVERALL: ok` with 62, 56 and 43 checks, nothing left in the startup folder, the tree at its 11 status lines.
The probes again on the last code: the ordinary flow in a session (`rp/q4.tcl`,
`logs/q4_a_t.txt`): 3 of 3 presses of `u` take the saved wire back after `Recreate` (`dw=-1`), nothing said, Shift-u brings it again; a netlist earlier in the session, then a trip (`rp/q3.tcl`,
`logs/q3_a_t.txt`): 6 of 6 rows, `u` takes the wire back, nothing said; the reader's quiet trips and `TWICE` rows (`logs/p5_a_t.txt`):
18 rows of 50 trips, 900 of 900 home as left, 900 of 900 edits taken back by `u`, 0 sentences; `TWICE-disk` and `TWICE-memory` say the sentence (the carried note, ruling R2); its bussed edits (`logs/p14_a_t.txt`): 6 of 6 edits in the copy of a bussed block taken back by `u` after the trip, its 6 controls as before; its 204 trips (`logs/p1_a_t.txt`):
408 `HOME-OK`, 0 `BAD`, 0 `ABORT`.
valgrind (memcheck) over the suite of 2178 without a display, the new functions on every
trip of it (`logs/vg_t_2178.log`): the suite `ALL PASS (54 checks)`; `ERROR SUMMARY: 0 errors from 0 contexts`; definitely lost 512 bytes in 2 blocks, indirectly lost 161 bytes in 6 blocks, the same two figures as the run before the order rule was built (`logs/vg_s_2178.log`), so nothing of the new functions is lost. Time of a trip from the plain block with a wire, 50 trips (`rp`-style probe `m3.tcl`, `logs/m3_a.txt`, run at 06:21): 8.2 ms (disk undo) and 7.6 ms (memory undo); the first cut measured 9.2 to 9.5 ms with the same probe, so the copy and the sort are not seen in it on a sheet of this size.
As typed from the user's start line (`u13.tcl`, 1366x768, a scratch copy of the bench folder
and of the settings; the saves went into the scratch copy only, which was removed): above.

### What the closing reader should press

1. **A sheet whose wires the window holds SPLIT and File > Save writes joined** (the user's
   `autotrim_wires`: a wire that passes a pin or a label): whether the block read afresh
   holds the same wire records as the window held. Where it does not, the list is still
   given up, with the sentence: not looked into (the user's `bandgap` came back with the same
   records in another order).
2. **The sort of `xctx->wire` for the length of the write:** anything `write_xschem_file()`
   reads of a wire by its index; the array after a write that fails; two wires at one place
   with the same attributes; a wire whose attributes are only `lab` and white space; a wire
   with attributes over several lines; a sheet of some thousand wires (time: the sheet is
   written twice a trip as before, now with a copy of the array and a sort).
3. **A `lab` the designer typed into a wire** (Edit attributes on a wire): the netlister
   writes over it; whether any road keeps a designer's `lab` on a wire that this rule would
   then not see.
4. **After the list came back:** `u` and `U` with the wires in another order than when the
   steps were recorded (both undo kinds hold whole sheets; rows `E-flow`, `W1`, `W3`).
5. **The three that must still give the list up** in a real session, not only on the
   suites' fixture: a wire moved by another xschem's save, a device's value changed in the
   file during the trip.
6. The flow by hand on the user's screen (look card below).

**Look card G-C** stands under `## Cards` (the look cards) since the last pass, rewritten by
ruling L2: as it stood here its step 8 left the block's file changed in the tree (the closing
reader's F2).

## Last pass

The coordinator's message was read at 07:12 (by `date`; limit 40 minutes, to 07:52). Rulings
L1 to L6: `/home/analog/gbs15/R12/rulings12_Gc.md`, on the closing read
`/home/analog/gbs15/driver/verify12_Gc.md` (its findings F1 to F8; its probes were read and
one was copied, nothing was written in its folder). Records: `/home/analog/gbs15/R12/G/logs/`
(`tally.txt` from `=== chain L start`; the red records `red3_*.txt`; `gc14*.txt`).

### What changed, ruling by ruling

- **L1, BUILT (the reader's F1).** `ase::hier_level_inst` (`src/ase.tcl`): a bussed instance
  whose name expands to ONE copy is taken as one of several is (`$mult < 1` where it read
  `$mult < 2`; two lines of its comment). The copy arm of `ase::hier_redescend` is not
  changed: it goes down with the number 1 as it does for the first copy of several, and the
  editor's door takes it with nothing asked. Rows, both undo kinds, every arm: `G2177-U9`
  (new; the bench of group `U` holds `xw[0:0]`): from inside its one copy, on the block's
  schematic and on a second schematic picked by the form, an unsaved wire, a trip: home in
  `.xw[0].` on that sheet with the wire and its `*`, nothing asked, the form of the copy's
  number not opened; `u` takes the wire back, `U` draws it again. `G2177-U8` asks two names
  more (`xw[0]` is led to `xw[0:0]`, number 1; the whole name is its own, number 0). SEEN RED
  on my code as it stood (`logs/red3_2177_display_one_copy_before_L1.txt`, `4 FAILED (57
  passed)`: `U8` and `U9`, both kinds; `U9` got `ase: could not put you back where you were:
  descend into 'xw[0]' failed (xschem descend -inst: instance not found). You are now in
  tb.sch`, the wire not on the sheet). My very first run of the new row was red for the
  row's own fault (its name held `[0:0]` inside quotes, Tcl ran it as a command and the
  group stopped): mended, and run red again for the product's reason before the proc was
  changed.
- **L2, BUILT (F2).** Look card G-C, rewritten under `## Cards`: it says BEFORE step 1 that
  it saves the block's file; its line 0 keeps a copy of the file (`cp ... bandgap.sch.kept`),
  its line 9 puts it back (`mv`), and the `git checkout -- <file>` line is named for a
  skipped line 0. Rehearsed once as written at 1366x768 from the user's start line on a
  scratch copy of the workarea: after line 9 all 1349 files under `sky130A` have the md5 they
  had before line 0, none is new, the kept copy is gone.
- **L3, BUILT (F3).** Group `W` of `test_u_says_why_after_ase_trip_2178`: a proc `intoh`
  (`xschem hilight_netname IN` on the bench, then the way down) takes the place of `into` in
  `W1`, `W2` and `W3`; `W1` also asserts that the highlight stood (`xschem get
  hilight_nets` is 1). The number of checks is the same. SEEN RED on the code before the
  round with that line, on a display and without one: `W1`, `W2`, `W3` (and `W4`), both
  kinds, on both arms (`logs/red3_2178_b_display_with_highlight.txt`: `33 FAILED (23
  passed)`, 27 before the line; `logs/red3_2178_b_nogui_with_highlight.txt`: `30 FAILED (24
  passed)`, 24 before the line). Green on my build on the three arms.
- **L4, BUILT (F4, F7, F8; papers).** The cause as measured ("while something is highlighted
  in the window every way down names the nets of the sheet it enters, and the way home of a
  trip is such a way down"; a netlist with nothing highlighted does not do it, a highlight
  with no netlist does) in issue 2118's Limits, issue 2178's Limits, card G-9, this receipt
  (finding F9, `## Second pass`) and the comment over `undo_trip_wire_text()` in
  `src/save.c` (words only; the file was compiled once more). Why the order differs, as
  measured (File > Save writes joined the wires the window holds split; the read on the way
  home splits them again and the pieces go to the end), in the same places. One `## Cards`
  (confirm and open cards G-1 to G-9, then looks G-A, G-B, G-C). "What changed that nobody
  asked for": items 11 to 14. Card G-5: the measured words and a fourth row of its table (a
  replay of ANY way down into a bussed block stops at the brackets of the logged line,
  `invalid command name "1:0"`, and ends on the bench; older; one such line more at every
  trip that comes home into a copy since ruling R1); `## Join`: the same sentence put right,
  and `ase::hier_level_inst` in its list of procs; issue 2177's Limits line "A bussed block
  in the session log" says the same. F1's limit needs no paper: it is cured (L1), and issue
  2177 names the bus of one copy with its row.
- **L5, BUILT (F5; words).** Look G-B, step 8: after Alt+F5 the keyboard is in the Command
  window's entry line; the step says to click the schematic window's title bar before `u`;
  step 9 says it for Ctrl-e.
- **L6 (accepted as built).** Card G-9's first sentence names the three things left out (the
  `lab` attribute of every wire, the order of the wire records, white space at the end of a
  wire's attributes) and says that its second choice takes the order back.

### What is not done, and what I did not measure

- The click of look G-B's step 8 was not typed by me (a title bar is the window manager's;
  the words are the closing reader's cure on its typed run `gb.tcl`).
- Card G-C's `git checkout -- <file>` line was not run (the scratch workarea is not a
  checkout); the file it names is tracked. Where the user's own settings put the netlist of
  step 6 was not measured (the launcher's `--netlist_path`).
- L1's row makes the trip from the one copy on two roads with an unsaved wire. Not run: a
  bus of one copy under another bussed level, its copy entered with `Yes` on a missing
  schematic (`-own`), a file made read-only. The symbol's road of a one-copy bus holds the
  whole name in the path, as every bussed block does (row `U8`: number 0).
- The session log's defect itself (card G-5) is not built, as ruled (R4).
- No question of the bank was added or changed: the question on the copy of a bussed block
  holds for one copy as written; `test_startup_quiz` is green.

### Changed in this pass that no ruling named

- Row `G2177-U8` asks two names more (with L1's row).
- `W1` asserts that the highlight stood (with L3's line).
- One comment line of the suite of 2177 (group `E`) had "in a session that has netlisted":
  reworded with L4.
- Issue 2177: the bus of one copy named in "A copy of a bussed block"; its Limits line on a
  bussed block in the session log put right (L4 names card G-5 and the join; the issue held
  the same untrue sentence).
- In my folder: `ugc.sh` (the launcher of the user's start line with the card's first and
  last line typed round it and every file compared), `u14.tcl` (a copy of the reader's
  `gc.tcl`), `chainL.sh`.

### The runs, with their counts

After the last change (`src/ase.tcl` at 07:15, the two suites at 07:14 and 07:19, the
comment of `src/save.c` and the issue files at 07:19; `make -C src` at 07:20: `src/save.c`
alone, exit 0, no warning), one suite at a time through `run_suites.sh` on my build, 07:20
to 07:22 (`chainL.sh`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_ase_trip_home_takes_its_sheet_2177` | 54 | 61 | 64 |
| `test_u_says_why_after_ase_trip_2178` | 54 | 56 | 56 |
| `test_undo_kept_across_ase_trip_2118` | 38 | 43 | 43 |
| `test_startup_quiz` | 643 | 728 | 728 |
| `test_issue_stamp` | 102 | 102 | 102 |
| `test_ase_way_home_is_asked_1957` | 24 | 29 | not run |
| `test_u_says_why_after_a_way_up_2048` | 42 | 44 | not run |
| `test_undo_kept_across_a_look_2008` | 137 | 144 | not run |
| `test_undo_kept_when_block_is_as_it_was_2047` | 58 | 58 | not run |

Every figure is an `ALL PASS (<n> checks)` with `skips=0`; nothing was red at the end. The
suite of 2177 counts two checks more on each arm than in the second pass (`U9`, both kinds);
the suite of 2178 counts the same. `tclsh tests/headless/issue_stamp.tcl` after the last
edit of an issue file: `ISSUE-STAMP: ok (0 problems)`. The three suites lane-style: exit 0
each, `OVERALL: ok` with 64, 56 and 43 checks, nothing left in the startup folder, the tree
at its 11 status lines. On the code before the round (the copy's suites, `/home/analog/g11z`'s
binary and Tcl): the suite of 2177 `49 FAILED (10 passed)` on a display and `44 FAILED (8
passed)` without one; the suite of 2178 `33 FAILED (23 passed)` on a display and `30 FAILED
(24 passed)` without one. Look card G-C as written (`ugc.sh`, once, 07:16 to 07:17): above,
ruling L2. Not run in this pass: the other suites of the family, the probes of the earlier
passes, valgrind (no line of C code changed; the comment alone).

## About my own runs

174 starts, each behind the guard (`sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15
ionice -c 3 ...`), one process tree at a time: 2 serial `make` (each compiled `src/save.c`
alone); 143 suite runs (134 through `run_suites.sh`, of which 4 with the binary and the Tcl
of the code before; 2 whole outputs on the code before for the red rows; 4 on my build while
the suites were written; 3 lane-style); 15 probe runs on the suites' fixture (`m1` to `m7`,
both builds; 2 of them ended at once on a package the editor's Tcl does not have); 14 starts
from the user's start line at 1366x768, 13 of which came up, each with one simulation
through `/home/analog/gbs15/R9/simbin/ngspice` (the record prints the path) with `set
num_threads=2` from the settings copy's `.spiceinit`.
- The guard held me three times, 240 s in all (load over 14); no HOLD file was met.
- One probe stood at a box (`m3.tcl`, its row with `xschem place_text`, which opens the text
  form): I stopped my own background task with the harness's TaskStop after 190 s, read with
  `ps` that its processes were gone, took the row out and ran the probe again. No `kill` of
  any kind.
- One start from the user's start line did not come up (exit 127: my own unquoted `PATH` in
  the launcher); corrected and run again.
- The first cut of the suite of issue 2178 had three rows of mine wrong (they expected an
  untouched status line where the key writes the pointer's read-out) and a short form that
  fitted the status line by one pixel: the rows read `quiet` now and the form is shorter (618
  of 677 pixels).
- Nothing of a tree was saved; the scratch copies of the bench (18 MB each, one at a time)
  and the throwaway homes were removed by the launcher; my probes' scratch folders are
  removed. No worktree was made. `/home/analog/g11z`: `git status --short` empty.
- Time: started 03:34; the last run ended 04:34 and the receipt was closed at 04:36 (by
  `date`); the guard's waits are the 240 s above.

**The repair pass (05:22 to 05:58 by `date`).** 178 starts more, each behind the guard and
niced, one process tree at a time (each chain ran its starts one after the other, and no
start was made beside a chain): 6 serial `make` (each compiled `src/save.c` alone; one of
them held the temporary dump of finding F9 and the next took it out); 150 suite runs (144
through `run_suites.sh`, 7 of them with the binary and the Tcl of the code before, for the
red rows; 6 lane-style); 21 probe runs (`pg.sh`, each under its own `timeout 300` or `400`:
the reader's `p13`, `p14`, `p15` three times over, `p5`, `p1`, `p2`, and mine `q1` to `q4`
and `r1n` in `rp/`, 2 of them on the code before); 1 start from the user's start line
(`u12.tcl`, one simulation through `/home/analog/gbs15/R9/simbin/ngspice`).
- The guard never made a run wait in the pass (no `ok_to_run: waited` line in its records);
  no HOLD file was met.
- No run stood; nothing was stopped; no `kill` of any kind. Another session's xschem was
  running on the machine (`/tmp/claude-1000/s/...`): not mine, not touched.
- One waiting loop of mine (a bounded `sleep` loop reading a chain's end line, no xschem) was
  moved to the background by the harness after 180 s and ended by itself.
- Nothing of a tree was saved. The probes saved only in their scratch folders (`q4.tcl`
  saves its own scratch cell three times, by design of the flow it measures) and removed
  them; `scratch/` is empty; the scratch copy of the bench and the settings copy of `u12`
  were removed by the launcher. No worktree was made. `/home/analog/g11z`: `git status
  --short` empty. My copy: 11 lines, the same files as below. `CLAUDE.md` untouched.

**The second pass (06:00 to 06:25 by `date`).** 124 starts more, each behind the guard and
niced, one process tree at a time: 6 serial `make` (each compiled `src/save.c` alone: the
`lab` rule; a build without the white-space line, to measure that it is needed, and the build
that put it back; a build with a temporary dump of the two compared sheets and the build that
took it out; the order rule); 105 suite runs (97 through `run_suites.sh` one at a time, 4 of
them with the binary and the Tcl of the code before; 6 lane-style; 2 under valgrind); 10
probe runs, each under its own `timeout` (`q3`, `q4`, the reader's `p5`, `p14` twice over,
its `p1` once, `m3` once); 3 starts from the user's start line at 1366x768 (`u13.tcl`: on the
`lab` rule alone, where the list was still given up; with the dump; on the last code), each
with one simulation through `/home/analog/gbs15/R9/simbin/ngspice` (the record prints the
path). The first of the three records was written over by the last; the same red is in
`logs/u13_dbg.txt`.
- The guard never made a run wait in the pass (no `ok_to_run: waited` line in the records
  written since 06:00); no HOLD file was met.
- No run stood; nothing was stopped; no `kill` of any kind.
- The temporary dump: `src/save.c` was put back from a copy kept beside the records and
  built again; `/usr/bin/grep -c` of the dump's marks in `src/save.c`: 0. The two dumped
  sheets are kept as `logs/dump2_then.txt`, `logs/dump2_now.txt` and, named,
  `logs/f9b_real_block_before_trip.txt`, `logs/f9b_real_block_after_trip.txt`.
- Nothing of a tree was saved. `u13.tcl` saves the block twice, in its scratch copy of the
  bench folder only, which the launcher removed with the settings copy; the suites and the
  probes save in their own scratch folders and remove them; `scratch/` is empty. No worktree
  was made. `/home/analog/g11z`: `git status --short` empty. My copy: 11 lines, the same
  files as below. `CLAUDE.md` untouched.

**The last pass (07:12 to 07:22 by `date`).** 40 starts more, each behind the guard and
niced, one process tree at a time (the chain ran its starts one after the other; while it ran
I wrote papers and started nothing): 1 serial `make` (`src/save.c` alone, for the comment;
exit 0, no warning); 38 suite runs (35 through `run_suites.sh` one at a time, 6 of them with
the binary and the Tcl of the code before; 3 lane-style); 1 start from the user's start line
at 1366x768 (`ugc.sh`, look card G-C as written; no simulation is in the card).
- The guard never made a run wait in the pass (no `ok_to_run: waited` line in the records
  written since 07:12); no HOLD file was met.
- No run stood; nothing was stopped; no `kill` of any kind. Every start had its own
  `timeout` (the suites' `SUITE_TIMEOUT`, the card's `timeout 400`).
- Nothing of a tree was saved. The card saves the block twice, in its scratch copy of the
  workarea only (inside my folder; the launcher removed it with the settings copy);
  `scratch/` is empty. Nothing was written in the reader's folder (one probe copied from
  it). No worktree was made. `/home/analog/g11z`: `git status --short` empty. My copy: 11
  lines, the same files as below. `CLAUDE.md` untouched.

## Files changed (`git status --short`)

```
 M doc/claude/issues/2118-the-undo-list-of-a-block-is-kept-across-ase-ls-trip-to-the-bench-and-back.md
 M src/ase.tcl
 M src/save.c
 M src/startup_quiz_bank.tcl
 M tests/headless/test_undo_kept_across_ase_trip_2118.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2177-after-a-trip-of-ase-l-the-window-comes-home-on-the-sheet-each-level-stood-on.md
?? doc/claude/issues/2178-u-says-one-sentence-when-the-undo-list-could-not-be-kept-across-ase-ls-trip.md
?? doc/claude/left_1915_batch/receipts/R12-G-fix.md
?? tests/headless/test_ase_trip_home_takes_its_sheet_2177.tcl
?? tests/headless/test_u_says_why_after_ase_trip_2178.tcl
```
