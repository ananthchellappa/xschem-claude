# Eleventh round, item C: Quit and the close of a tab (issues 2104 to 2108)

Built in the linked worktree `/home/analog/g11c` on the round's base `ce551a8a6`, 10 December
2026, by one builder; not committed. Probes, logs and the rehearsal: `/home/analog/gbs15/R11/C/`
(`probe/`, `logs/`, `reh/`). The code before the round: `/home/analog/g11o` (its binary, run
from my copy with `XSCHEM=/home/analog/g11o/src/xschem`).

## Procs and C functions changed or added (full names, for the join)

`src/xschem.tcl`
- `hierarchy_ask`: ONE call added inside the statement that puts the question:
  `[hierarchy_tab_words $action $l $f]` between `[hierarchy_ask_head ...]` and
  `[hierarchy_gone_words $l]`. Nothing else.
- `hierarchy_tab_words` (new), `hierarchy_same_sheet` (new): above `hierarchy_gone_words`.
- `close_schematic_window`: ONE line, first: `if {[quit_second_press]} return`.
- `close_schematic_entry` (new): above `close_schematic_window`.
- `tab_ctx_cmd`: ONE line, first in its `close` arm: `if {[quit_second_press]} { return }`.
  Its line `set remaining_tabs [xschem exit]` is NOT changed.
- `quit_xschem`: its line `if {[winfo exists .ins]} ...` gained `[info commands winfo] ne {} &&`.
- `build_widgets`: the script it gives a SEPARATE window's close button became
  `if {[window_is_viewer <win>] || ![quit_second_press]} {xschem new_schematic destroy <win>
  {}}` (a fifth door with the same cause; narrowed in repair pass 1 to a window that holds a
  schematic). `window_is_viewer` (new, repair pass 1): above `close_schematic_entry`.
- `quit_xschem` also holds, since repair pass 1, the block that refuses a Quit without a
  display over unsaved changes in another tab or window; `hierarchy_tab_words` says how
  far up (three lines). See `## Repair pass 1` at the end.

NOT changed: `quit_ask_all`, `quit_carry`, `quit_forms_up`, `quit_second_press`,
`main_window_close`, `session_close_ask`, `close_without_a_word`, `hierarchy_close`,
`hierarchy_ask_head`, `hierarchy_unsaved_sheets`, `ask_save`, `ase::ui::close_ask_sessions`.

`src/actions.csv`: the row `file.close`, its command `xschem exit` -> `close_schematic_entry`.

`src/save.c`
- `carried_levels_release_wide()` (new), `close_names_own_sheets()` (new) and the static
  `close_own_sheets_only`: one block right above `hierarchy_modified()`.
- `ask_drop_unsaved()`: ONE line in the loop that names the levels above:
  `if(close_own_sheets_only && carried_level(i)) continue;`.

`src/scheduler.c`, the `exit` arm of the dispatcher: the line
`if(!force && !closewindow && has_x && !windows_in_walk()) carried_levels_release();` became a
block that also calls `carried_levels_release_wide()` and `close_names_own_sheets(1)`; one line
`close_names_own_sheets(0);` right before the arm's last `Tcl_SetResult`.

`src/xschem.h`: two `extern` lines after the one of `carried_levels_let_go()`.

`src/startup_quiz_bank.tcl`: four questions, one block after `quit-second-press-asks-again`.

Tests: four new suites, the repaired check, `tests/headless/quit_road_lib.tcl` (a comment
only), `tests/headless/test_close_other_window_1720.tcl` (row T0, off and on: the script's
text it compares), `tests/run_regression.tcl` (two lines in `hcases`, five in `dcases`).

## Join

**Item E (`cfaf4b20c`), the two places.** E's give-up comes FIRST in both.

1. `tab_ctx_cmd`, the `close` arm. E's lines (its comment and `catch {xschem
   give_up_under_way door}`) stand right before `set remaining_tabs [xschem exit]`, which I do
   not touch. Mine is the arm's first line, before the tab is switched to. The merged arm:

   ```tcl
       } elseif {$what eq {close}} {
         if {[quit_second_press]} { return }   ;# issue 2105: a Quit is under way, its form comes to the front
         set old [xschem get current_win_path]
         set ntabs [xschem get ntabs]
         xschem new_schematic switch $win_path {} 0 ;# no draw
         # issue 2113: a move or a copy under way in that tab is given up before the box, as
         # Ctrl-w gives it up in the same tab (it was put down and asked about). At the hand's
         # two doors only (here and File > `Close schematic`, actions.csv): `xschem exit` typed
         # or run by a script keeps the rule of issue 1716
         catch {xschem give_up_under_way door}
         set remaining_tabs [xschem exit]
   ```

   (in the file the arm is indented by four blanks less: copy E's lines as E has them and add
   my one line after the `elseif`.) A `Close tab` that is answered with the Quit's form
   switches to no tab and gives nothing up, as E's Join asks of a refused Ctrl-w.

2. `src/actions.csv`, the row `file.close` (CORRECTED in repair pass 1, ruling R2: the first
   version of this point put E's give-up in the row, before my proc, and a refused press of
   this one door would have given a move up). The merged row is MINE, unchanged:

   ```
   file.close,command,file,Close schematic,Ctrl+W,close_schematic_entry,,,Close the current schematic window,,1
   ```

   and E's line goes INSIDE `close_schematic_entry`, after the refusal and before `xschem
   exit`, as at Ctrl-w, the tab menu's `Close tab` and the main window's close button. The
   merged proc, word for word (E's line is the one marked; it is NOT in my copy, the
   subcommand is E's):

   ```tcl
   proc close_schematic_entry {} {
     if {[quit_second_press]} {
       # the press closed nothing, and its record in the session log is no line: the wrapper of
       # every menu pick (menu_invoke_logged) writes the entry's command when nothing else was
       # written, and a replay of that line would close a tab the session did not close
       catch {xschem log_action -nothing}
       return [xschem get ntabs]
     }
     catch {xschem give_up_under_way door}   ;# issue 2113 (item E): after the refusal, as at Ctrl-w
     set r [xschem exit]
     # the session log keeps the line it always had for this entry where the engine wrote none
     # of its own (the box answered Cancel): `xschem exit`, not this proc's name
     catch {
       if {[info exists ::menu_action_log] && $::menu_action_log && ![xschem log_action -emitted]} {
         xschem log_action {xschem exit}
       }
     }
     return $r
   }
   ```

   E's comment in `tab_ctx_cmd` ("At the hand's two doors only (here and File > `Close
   schematic`, actions.csv)") then points at `close_schematic_entry`. THE ROW THE MERGE MUST
   RUN: a move in hand (a block on the pointer), a Quit waiting at `Save State`, File >
   `Close schematic`: the form in front, nothing closed, THE BLOCK STILL ON THE POINTER, no
   sentence of E's in the status line; and with no Quit under way the same entry gives the
   move up before its box (E's rows T). For the session log: if E's give-up writes a line of
   its own, `xschem log_action -emitted` is true after it and my proc adds no `xschem exit`
   for a box answered `Cancel`: read the log's lines for that press on the merged code.
3. `close_schematic_window`: my line is its first, before `close_without_a_word` (where E's
   give-up for Ctrl-w is): a Ctrl-w that is refused gives no move up, as E's Join says.
4. `hierarchy_ask`: E's line stands before `xschem end_live_drag`; mine is inside the
   `ask_save` statement. Both stay as they are.
5. The `exit` arm (`src/scheduler.c`): E reworded the comment above `if(!force)
   end_live_fluid_drag();`; my block starts three lines below it (after the comment of issue
   2077). Different lines; a textual merge may still ask because they are close.
6. E's rows T1 to T6 of the suite of issue 2113 and K11 of `test_drag_abort_backup_1716` press
   the two entries: with the merged lines the give-up still comes before the engine's box.
   E's quiz proof reads `catch {xschem give_up_under_way door}` in the body of
   `::tab_ctx_cmd`: unchanged. My quiz proof of `ctrl-w-under-quits-form-closes-tab` reads
   `close_schematic_entry,,,Close the current schematic window` in `src/actions.csv` and `if
   {[quit_second_press]} { return }` in the body of `::tab_ctx_cmd`: both hold in the merged
   text above.

7. The script of a separate window's close button (`build_widgets`) is not in E's Join. E's
   suite `test_drag_abort_backup_1716` reads it back in rows K15, K16 (they run what they
   read: my guard is in it and lets them through, no Quit is under way) and K15b runs a
   literal of the old text (no guard, the same close): none compares the text. The one row
   that does is T0 of `test_close_other_window_1720`, changed by me.

**Item A (`869f72d03`).**
- The words: my line is added to the question of `hierarchy_ask` at a Quit when another tab
  or window holds the same sheet. A's row Q1 (one bench in two tabs, an edit in each, `Yes`
  at every box: three boxes, xschem ends) counts boxes through a stand-in: the count is not
  changed by me, the words of Quit's two boxes there now carry the line. A's own question
  (`Another tab or window of this xschem has saved ...`) is not touched and names the file.
- I set neither `::ask_save_escape_is_no` nor `::ask_save_return_is_no`, and I do not touch
  `ask_save`.
- `src/save.c`: A's hunks are in `backup_note_identity()`, `load_backup_as_1()`,
  `level_backup_return()`, `save_schematic()`, `load_schematic()` and above
  `file_holds_objects()`; mine are above `hierarchy_modified()` and in `ask_drop_unsaved()`.
  No shared function.
- A row for the join: with A's and my code together, the bench in two tabs, an edit in
  each, File > `Quit Xschem`, `Yes`, `Yes`: the first two boxes carry my line with the two tab
  numbers, the third is A's question about the file. (Not run by me: A's code is not in my
  copy.)

- A ROW FOR THE JOIN (ruling R4; nothing built here, `ask_save`'s packing is A's): on the
  merged code, the box of a two-tab Quit with issue 2104's line, at 1366x768, dragged to
  its least height (`wm minsize`), keeps its three buttons inside its edge. Without A's
  packing (the buttons' row first, issue 2096) the box with my line loses them there (the
  second reader's `pv3.tcl`, rows BOX).

- `quit_xschem` AND ITEM E (the last pass, ruling C4): E does not touch `quit_xschem`; its
  give-up at a Quit is the first line of `hierarchy_ask`, reached through `quit_ask_all`,
  and my block that refuses a Quit without a display returns BEFORE `quit_ask_all`. So in
  the merged text a refused Quit without a display gives no move up, with nothing to write
  by hand. THE ROW THE MERGE MUST RUN: a move in hand, no display, an edit in another tab,
  `quit_xschem`: the error with the sentence, the block still in hand.

**Item B (being built).** The door procs I changed are the six listed at the top. I did not
change `quit_ask_all`, `quit_carry`, `main_window_close`, `close_without_a_word` or anything
that writes, reads or removes an autosave file.

**The quiz bank:** my block of four entries follows the entry `quit-second-press-asks-again`
(issue 2051). Topics: `The box Ask Save`, `Quit: runs and sessions`, `Scripts`, and a new one,
`Closing a tab`.

**`tests/run_regression.tcl`:** `hcases` gains `test_quit_names_the_tab_2104` and
`test_quit_without_display_2106`; `dcases` gains those two and
`test_tab_close_under_quit_form_2105`, `test_close_entries_follow_ctrl_w_2107`,
`test_close_window_restores_prev_tab`; each a line of its own before
`"headless/test_no_untitled_litter"]`.

**A neighbour that rewords** `Schematic "<cell>" has unsaved changes.` or `Save changes before
quitting?` turns rows N1, N3 to N7, K1 to K3 of my suite of issue 2104 (they compare the whole
text); one that changes `UNSAVED data: want to exit?` turns rows S2, S3, G1 to G3 of my suite
of issue 2107.

## What is built

**Issue 2104 (card `name-tab`).** Seen: one bench in two tabs, each with an edit; Quit asked
twice in the same words. Cause: `hierarchy_ask` names the cell only. Built: one line under
the first sentence, `It is the sheet of tab [3], the tab in front (the title bar has its
number).`, and for a tab inside a block `It is the sheet above "blk.sch" in tab [3], ...`;
a window of its own is `window [5]`. Said only at a Quit and only when another tab or window
holds the same sheet (by name, or one file by device and inode: two spellings). The first
sentence, issue 2053's paragraph and the question are as they were. Issue file:
`doc/claude/issues/2104-*.md`.

**Issue 2105 (card `guard`).** Seen: under the form `Save State` of a Quit, Ctrl-w closed
the tab in front; the Quit then asked about the bench again and did not end. Cause: Ctrl-w
and the two entries did not ask issue 2051's rule. Built: `quit_second_press` is asked first
by `close_schematic_window`, by the tab menu's close arm and by the command of File > `Close
schematic` (`close_schematic_entry`). The fourth door (the window's close button with
another tab open) asked it already. A press that is answered with the form writes no line
into the session log. A FIFTH door failed the same way and is cured with them: the close
button of a separate window (`build_widgets`; probe `probe/p_sepwin.tcl`: the window closed,
the bench was asked about twice, xschem did not end). Issue file:
`doc/claude/issues/2105-*.md`.

**Issue 2106 (card `fix`).** Seen: without a display `quit_xschem` raised `invalid command
name "winfo"` after its questions, and xschem did not end; one tab is enough. Cause:
`winfo exists .ins` in its teardown. Built: the line asks only where Tk is there. MEASURED,
as the card asked: without a display only the tab Quit was called in can be asked about.
SINCE REPAIR PASS 1 a Quit there with unsaved changes in another tab or window closes
nothing and says one sentence (`## Repair pass 1`, R1).
Issue file: `doc/claude/issues/2106-*.md`.

**Issue 2107 (card `same`).** Seen: in a block's tab File > `Close schematic` and the tab
menu's `Close tab` named the bench in two states where Ctrl-w does not. Cause: the engine's
box named every level that holds edits; only issue 2077's first mark was asked. Built, in
the `exit` arm of the two entries: a tab whose own sheets hold nothing unsaved and whose
levels above are all only carried closes with no box (`carried_levels_release_wide()`, with
the way-up lines in the session log); otherwise the box leaves a carried level out of the
cells it names. THE BOX STAYS THE ENGINE'S (`OK`, `Cancel`): which box the two entries ask
with is issue 2050's Open 1, an open `rule` of the user's, and is not built. Issue file:
`doc/claude/issues/2107-*.md` (with the table of the three doors, state by state).

**Issue 2108 (card `repair`).** The check `test_close_window_restores_prev_tab` sources
`scratch.tcl`, says `skip:` in words without a display, prints `OVERALL: ok (...)` and
`RESULT:` last, counts a raise as a `FAIL`, and is registered in `dcases`. Its four rows are
unchanged. No product code. Issue file: `doc/claude/issues/2108-*.md`.

All five numbers are used.

## Rows and how each was seen red

Each suite was run on the unrepaired build with the same suite file
(`XSCHEM=/home/analog/g11o/src/xschem`, from my copy's root; `probe/raw1.sh`, logs
`logs/raw_*_o.log`).

| suite | red on the unrepaired build | green there (controls) |
|---|---|---|
| `test_quit_names_the_tab_2104` (display) | N1, N3, N4, N5, N6, N7, B1: the questions carry no line | N2 (Cancel leaves all), K1 to K4 (what stays), and H1 without a display |
| `test_tab_close_under_quit_form_2105` (display) | F1 to F4 (`{0 0 1 0 1 0 0 1}`: a tab closed; then the bench asked about twice and xschem not ended), F7 (`{0 1 0 1 0 1 1}`: the window closed; the bench asked about twice, xschem not ended), O1, A1 (three boxes of other doors under the Quit's box); F6 with the log on | F5 (the close button, guarded since issue 2051), X1, X2 |
| `test_quit_without_display_2106` (no display) | W1, W2, W4, W5, W6: `RAISED:invalid command name "winfo"`, xschem not ended | W3 (Cancel), W7 (`xschem exit closewindow force`); all rows D on a display |
| `test_close_entries_follow_ctrl_w_2107` (display) | S1 for both entries (`tb.sch: UNSAVED data: want to exit?`), S2 Cancel and OK for both entries and S3 (`blk.sch, tb.sch: UNSAVED data: want to exit?`) | S1's second row, S4, G1 to G3, G9 |
| `test_close_window_restores_prev_tab` | the check as it was (`git show HEAD:`), without a display: `FAIL: CW2 ...`, then `invalid command name "winfo"` at its line 45, no result line (`logs/raw_old2108_nogui.log`) | on a display: 4 checks |


## What changed that nobody asked for

Measured against the code before (the same suites on `/home/analog/g11o`), everything a
designer or a script would notice beyond the cards' own words:

1. Issue 2104's line is also said for a WINDOW OF ITS OWN (`window [5]`), for two spellings of
   one file, and when the other tab holds the bench WITHOUT an edit (one question, with its
   tab named). Confirm cards C1 to C3.
2. Issue 2105: a press that is answered with the form writes no line into the session log;
   File > `Close schematic` runs a proc (`close_schematic_entry`) in place of the bare `xschem
   exit`. For a box answered `Cancel` the log gets the line it always got there, `xschem
   exit` (measured on both builds, `note: F6` of the suite with the log on).
3. Issue 2106: a Quit without a display that used to raise now ENDS xschem. With an edit in
   another tab that edit is not asked about (finding F1).
4. Issue 2107: `xschem exit` typed in the Command window on a display follows the rule too
   (it ran the same lines for issue 2077's first state).
5. Issue 2108: the check's `FAIL:` lines end in ` : FAIL`, as the tree's other checks print
   them.
6. Issue 2105: the close button of a SEPARATE window is held under a Quit's form too (a
   fifth door, not named by the card: confirm card C7).

Nothing else: no file of the tree is written by a probe, no autosave file is written, moved
or removed by a line of mine (rows read the bench's autosave file by bytes and time around
every close).

## Neighbouring states tried

| state | what it did |
|---|---|
| the bench's file gone from the disk, two tabs (issue 2053) | first sentence, my line, the paragraph of 2053, the question (row N5) |
| two spellings of the bench's path (a linked folder, issue 2041) | both questions name their tabs (N6) |
| a tab and a window of its own on one bench | `tab [n]` and `window [m]` (N7) |
| the first tab inside its block | `the sheet above "blk.sch" in tab [n]` (N4, B1) |
| `Yes` for the first tab, then the second question | still names its tab (N3) |
| two new sheets never saved (`untitled.sch`, `untitled-1.sch`) | no line (K4) |
| two tabs on two cells; one tab; Ctrl-w with two tabs on the bench | as before (K1 to K3) |
| no display, two tabs | one question, no line (H1); Quit ends (W5) |
| the real `Ask Save` with the line at 1920x1080 and 1366x768 | 461x164, buttons whole on the screen (B1, twice) |
| under `Save State`, under `Overwrite State`, under the real `Ask Save` | each door answered with the form (F1 to F5, O1, A1) |
| `Close tab` on a tab that is NOT in front, under the form | nothing switched (F4) |
| the close button of a separate window, under the form | the window stays, the form in front (F7) |
| no Quit under way; a count left standing with no form | each door closes its tab (X1, X2) |
| the session log on | a refused press writes no line (F6); the silent close writes the way up before the destroy line (L1) |
| the block's tab: up and down; the block edited; both; saved first | S1, S2, S3, S4 |
| the block's tab edited the bench itself; the first tab gone; a tab on its own sheet | the box names the bench or the sheet, as before (G1 to G3) |
| the autosave off | the two-tab marks come from the autosave file: with it off nothing is carried, and every door asks as before (read in `level_holds_edits()` and `carried_level()`, not driven) |
| a read-only sheet, a campaign or a run under way, a second ASE-L window | not on these doors' new lines; not driven |

## What was run

Build: `make -C src`, serial, behind the guard: rc 0; six warnings, all older ones
(`discards 'const' qualifier` in actions.c, util.c, save.c and three in token.c). The C
edits were built once; everything after it is Tcl and tests.

**My suites, checks per arm** (`tests/headless/run_suites.sh`, a private Xvfb with openbox
for the display runs; the last run of each after the last edit: `logs/fam_2.txt`,
`logs/fam_3.txt`):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_quit_names_the_tab_2104` | 1 (H1); `skip:` N1 to N7, K1 to K4, B1 | 12; `skip:` H1 | 12 |
| `test_tab_close_under_quit_form_2105` | 0; `skip:` every row | 10; `skip:` F6 | 11 |
| `test_quit_without_display_2106` | 7 (rows W) | 7 (rows D) | 7 |
| `test_close_entries_follow_ctrl_w_2107` | 2 (the fixture's E1, E2); `skip:` rows S, G, L1 | 16; `skip:` L1 | 17 |
| `test_close_window_restores_prev_tab` | 0; `skip:` CW0 to CW2b | 4 | 4 |
| `test_close_other_window_1720` (row T0 changed) | `RESULT: SKIP (no X)`, as before | 137 | 137 |

All of them `ALL PASS`. Registered: the suites of issues 2104 and 2106 in both lists; those
of issues 2105 and 2107 and the repaired check on the display arm alone. `test_quit_names_the_tab_2104` also at
1366x768 (`logs/raw_s2104_1366_gui.log`: 12 checks, the real box 461x164).

**The family and the fences** (`logs/famlist.txt`: every registered suite that names a proc,
a function, a menu row or a box I changed, each on the arms it is registered on; the
fences; the two unregistered checks the brief names and `test_multi_window`):

- `--nogui`: 40 runs, 39 `PASS`, one `NORESULT`: `test_multi_window` (not registered; the
  same on the code before: finding F5).
- display: 42 runs, 42 `PASS`.
- `--logdir`: my five, row T0's suite, and `test_block_tab_closes_without_a_word_2077`,
  `test_quit_asks_first_1978`, `test_close_button_tab_asks_2050`,
  `test_quit_second_press_2051`: all `PASS`.
- Fences, the last thing after the last edit: `test_issue_stamp`, `test_home_isolation`,
  `test_startup_quiz`, `test_ase_saved_results_1705`, `test_registered_banner_1626`,
  `test_ase_simchoice_1395`, `test_fluid_capture_1817`, `test_no_untitled_litter`,
  `test_suite_watchdog_1403`: `PASS` on every arm they are registered on.
- After the fifth door was added, the registered suites that read a close script or the
  engine's box and were not in the first list (`logs/fam_4.txt`): 16 suites, 8 runs `--nogui` and 16 on a display, all `PASS`; and the
  unregistered `test_rdw_window_1245` on a display: `1 FAILED (271 passed)`, row HT5, the
  same on the code before (finding F6).

**In the user's form** (the user's start line and settings, off screen, the bench a scratch
copy; `reh/reh_c.tcl`, `logs/reh_*.txt`):

- Issue 2104 at 1366x768 and 1920x1080: the two boxes of a Quit read `... tab [4], the tab
  in front (the title bar has its number).` and `... tab [3], ...`, the main window's title
  showing `xschem [4] - tb_bandgap.sch*` and then `xschem [3] - tb_bandgap.sch*` while each
  box was up; inside the block `It is the sheet above "bandgap.sch" in tab [4], ...`; the
  box 457x164, its three buttons whole on the screen; Ctrl-w's question has no line.
- Issue 2107 at 1366x768: after a way up and down with nothing edited File > `Close
  schematic` closed the block's tab with no box (the Command window's last line `xschem
  new_schematic destroy .x1.drw`); with the block edited the tab menu's `Close tab` and
  File > `Close schematic` asked `bandgap.sch: UNSAVED data: want to exit?` and Ctrl-w
  `Schematic "bandgap.sch" has unsaved changes. ... Save changes before closing?`; after
  `OK` the first tab stood as it was, the bench's file and its autosave file untouched.
- Issue 2105 and issue 2106: not rehearsed there (Gaps).

**Not run:** the full regression (the driver's); the join with items A and E (their code is
not in my copy); a replay of a session log; the suites on the screen `:0`.

**COMMON.md point 76, what was searched:** `tests/headless/owed.sh show` (read only; the open
rules on these doors: 1720, 1978, 1997, 1998, 2040, 2050, 2051, 2052, 2053, 2077) and
`/usr/bin/grep -rlE "THE RULING IS STILL THE USER'S|leave .{1,40} for me"
doc/claude/issues` (hits only in issues 06xx to 09xx and 0299, none on these doors). Kept
for the user and not built: issue 2050 Open 1 with issue 1997 Open 2 and issue 1978 Open 7
(the box of the two entries), issue 2051 Open 1 and 2 (the alert and the file dialog of a
Quit; no sentence at the refused press), issue 1978 Open 5 (separate windows are not
raised at their question).

## Cards

### Decisions that are the user's (open; none is built beyond its narrow reading)

- **O1, when the tab is named (issue 2104, Open 1).** Built: only where another tab or
  window holds the same sheet. Other: every question of a Quit with more than one tab.
- **O2, the name (issue 2104, Open 2).** Built: `tab [3]`, the number in the title bar; the
  tab labels of two tabs on one bench read the same, and the number is on the title bar for
  the tab in front only (the box brings each tab to the front as it asks: the title shows
  that number while the box is up; rehearsed). Others: the place in the row from the left;
  the number on the tab's label too.
- **O3, which doors (issue 2104, Open 3).** Built: Quit alone. Other: the close's question
  (Ctrl-w, the close button on a tab) names its tab too.
- **O4, the box of the two entries (issue 2107, Open 1; issue 2050, Open 1; issue 1997,
  Open 2; `rule` 2050 is in the user's queue).** NOT BUILT: with the block edited the two
  entries name the block alone in the engine's box, whose `OK` drops that edit and which
  cannot save.
- **O5, a Quit without a display over an unasked edit (issue 2106, Open 2; finding F1).**
  BUILT as the fail-safe (nothing closed, the sentence raised): now confirm card C10 below,
  with its three options.
- **O6, `Ask Save` without a display (issue 2106, Open 1; finding F2).**

### Confirm cards (built as my reading; each can be taken back alone)

- **C1** the line is said for a WINDOW OF ITS OWN too (`window [5]`).
- **C2** two spellings of one file are one sheet (device and inode); two new sheets that
  were never saved are two sheets (no line).
- **C3** the other tab holds the bench WITHOUT an edit: one question, and it names its tab.
- **C4** a press answered with the form writes no line into the session log; the command of
  File > `Close schematic` is the proc `close_schematic_entry`, and a box answered `Cancel`
  leaves the line it always left (`xschem exit`; with the menus' logging switched off,
  `::menu_action_log 0`, none, as before).
- **C5** the entries' silent close writes the way up into the session log (one `xschem
  go_back 0` a level) before the line of the close, as Ctrl-w's does.
- **C6** `xschem exit` typed in the Command window on a display follows issue 2107's rule
  too (the same arm; a script without a display is as before).
- **C7** (NARROWED in repair pass 1 to a window that holds a schematic; a Waveform Viewer's
  window closes as it did; the three options are in issue 2105, Open 2) the close button of
  a separate window is held under a Quit's form (issue 2105,
  Open 2). One line of `build_widgets` and row T0 of `test_close_other_window_1720`.
- **C8** `test_close_window_restores_prev_tab` is registered on the display arm alone:
  without a display it has no row to run and says so.
- **C9** issue 2106's cure of the raise is one condition on one line of the teardown: a
  Quit without a display with nothing unsaved elsewhere, or with its own questions answered
  by a script's `ask_save`, ends xschem. What else of that Quit is moved is card C10.
- **C10 (the refused Quit without a display; issue 2106, Open 2).** Built: with unsaved
  changes in ANOTHER tab or window the Quit asks nothing, closes nothing and RAISES one
  sentence that names the sheets and the cure (`quit_xschem force`). Three options, with
  what a script sees for each:
  1. refuse with an error (BUILT): `catch {quit_xschem} r` gives 1 and the sentence; a
     script without a `catch` stops at the Quit, xschem reports the failed script with the
     sentence in it, once; nothing closed, every file as it was;
  2. refuse with a return and one line (built in repair pass 1, taken back by ruling C1):
     `catch` gives 0 and the empty string, the sentence is one line on standard error, the
     script goes on in a session it took for ended;
  3. let the Quit end (the card's one line alone): the script's Quit ends xschem; each edit
     elsewhere is left in its autosave file, and lost with the autosave off.
  To take back to 3: the block in `quit_xschem`; rows W5, W8, R1 to R4, H2.
- **C11 (the line of issue 2104 for a sheet more than one level above).** Built: `It is the
  sheet 2 levels above "blk.sch" in tab [12], ...` for the bench of a tab two levels down
  (`the sheet above "blk.sch"` for the block right above, as before). The other wording,
  as before repair pass 1: `the sheet above "blk.sch"` for every level above (the first
  sentence still names the cell). The way back: the three lines of `hierarchy_tab_words`
  that count the levels, and row N8's second sentence.
- **C-exit-removes-autosave (OPEN; older, NOT built; not sized).** Seen (the closing
  reader's rows `c main1x` and `o main1x` of `/home/analog/gbs15/R11/Cv/c1/chainA.out`, the
  same before the round): without a display, `xschem exit` typed in the LAST tab or window,
  its sheet edited, the autosave on: the sheet is cleared to `untitled.sch` and its
  autosave file is REMOVED, nothing asked, xschem up. `quit_xschem force`, which the
  sentence of C10 names, KEEPS that file. Options: `leave`; or `keep the file as
  quit_xschem force does`. One Limits line is under issue 1978's dated line.

### Look cards (hand steps from S0; each run as typed at 1366x768 in repair pass 1)

How they were run and what was not pressed as a hand does: `## Repair pass 1`, R6.

Steps common to the cards:

- **S0 (a scratch copy of the bench's folder and the start: card L1).** In a second
  terminal: `cd` to the root of the tree, then
  `mkdir -p ~/r11try_c && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r11try_c/`
  and `./sky130A/run.sh ~/r11try_c/tb_bandgap/schematic/tb_bandgap.sch --norecent`. If the
  Tip of the day comes up, press its `Close`. When done, `rm -r ~/r11try_c`.
- **S0w (a scratch workarea and the start: card L2).** In a second terminal: `cd` to the
  root of the tree, then these three lines:
  `mkdir -p ~/r11try_wa && cp -r sky130A ~/r11try_wa/`
  `ln -s "$PWD/src" ~/r11try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r11try_wa/xschem_libs_newsym`
  `cd ~/r11try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
  If the Tip of the day comes up, press its `Close`. When done, `rm -r ~/r11try_wa`.

#### Look L1 (issue 2104): the question of a Quit says which tab it is about

1. S0. Click the source `V5` in the sheet and press the Delete key: the title reads
   `xschem [3] - tb_bandgap.sch*`.
2. Click in the line of the Command window, type
   `xschem new_schematic create {} [xschem get schname]` and press Enter: the box `Already
   open` comes; press `OK`. A second tab `tb_bandgap.sch` is in front, the title reads
   `xschem [4] - tb_bandgap.sch`. Click the source `V4` in the sheet and press the Delete
   key: `xschem [4] - tb_bandgap.sch*`. Both tab labels read `tb_bandgap.sch*`.
3. File > `Quit Xschem`: the box `Ask Save` reads `Schematic "tb_bandgap.sch" has unsaved
   changes.` / `It is the sheet of tab [4], the tab in front (the title bar has its
   number).` / `Save changes before quitting?`, and the title bar behind it reads
   `xschem [4] - ...`. Press `No`.
4. The box comes again; now it reads `... It is the sheet of tab [3], the tab in front
   (the title bar has its number).` and the title bar reads `xschem [3] - ...`. Press
   `Cancel`: xschem is up, both tabs are there, each still with its `*`.
5. Click the block `x1` in the sheet and press Ctrl-x (down into the block): the title
   reads `bandgap.sch (read-only)`. File > `Quit Xschem`: the box reads `Schematic
   "tb_bandgap.sch" has unsaved changes.` / `It is the sheet above "bandgap.sch" in tab
   [4], the tab in front (the title bar has its number).`, `[4]` being the number in the
   title bar. Press `Cancel`.
6. To leave: Ctrl-e (up), File > `Quit Xschem`, `No` at each of the two questions: xschem
   ends; the copy's cell still holds `V4` and `V5`, no autosave file beside it.

#### Look L2 (issue 2105): under the form of a Quit the doors onto a close answer with the form

1. S0w. Click the source `V4` in the sheet and press the Delete key (the title ends in
   `*`). Tools > `Launch ASE-L`; in the ASE-L window Session > `Load State`,
   `ngspice_state1`, `OK`: the ASE-L window's title ends in ` *`; a `Waveforms` window is
   open too.
2. Click the ` + ` at the right of the tab row of the schematic window: a new tab
   (`untitled-1.sch`) comes in front. Click in the line of the Command window, type
   `xschem new_schematic create_window {} {}` and press Enter: a separate schematic window
   (`untitled-2.sch`) opens.
3. Click in the sheet of the main window, then File > `Quit Xschem`: `No` at the question
   about `tb_bandgap.sch`; the box `Save State?` comes, press `Yes`: the form `Save State`
   comes up.
4. Click in the sheet of the main window and press Ctrl-w: the form `Save State` is in
   front again, no tab is closed.
5. The same after each of these, with a click in the main window's sheet before each: the
   tab menu's `Close tab` (right click on the tab in front); File > `Close schematic`; the
   main window's close button; then the close button of the separate schematic window
   (`untitled-2.sch`): every time the form is in front and every tab and window is there.
6. Press the close button of the window `Waveforms tb_bandgap ((unsaved))`: that window
   closes (a viewer is not held); the form stays.
7. Press `OK` in the form, and `OK` at `Overwrite State`: the state is saved in the scratch
   workarea and xschem ends.

What these steps write, as typed (read after each run): nothing in the tree (`git status`
of `sky130A` empty, no autosave file, no `untitled` file); L1 leaves its copy file for file
the tree's; L2 leaves in its scratch workarea the state file of step 7
(`tb_bandgap/ngspice_state1/tb_bandgap.state`) and nothing else; in the settings the
window's place alone (`~/.xschem/geometry`); the recent list is not written.
As run: every box and title in the steps is what the logs hold (L1: the boxes 457x164 and
433x164 with `Yes`, `Cancel`, `No`; L2: after each of the five doors four tabs and windows,
the form in front with the keyboard in its `View` field; after the viewer's button three;
after `OK` and `Overwrite State` xschem ended).

## Gaps I know of

- Issue 2105 is NOT rehearsed in the user's form: its states need an ASE-L session with
  unsaved changes, and the rehearsal runs without ASE-L. Its rows drive the real forms
  `Save State`, `Overwrite State` and the real `Ask Save` on a private Xvfb with openbox.
- Issue 2107: the replay of a session log was not run; row L1 reads the lines.
- The autosave switched off: read in `level_holds_edits()` and `carried_level()`, not driven.
- The tabbed interface OFF (every sheet a window): `window [n]` is driven for a window
  beside tabs (N7) and the fifth door with the interface on (F7); with it off: not driven.
- The Quit's look again (a sheet edited under the form `Save State`, asked about when the
  form is answered) is not driven with two tabs on one bench.
- Item A's and item E's code is not in my copy: the join rows are reasoned, not run.
- In the rehearsal the box `Ask Save` of step 3 was in front and held the window, and the
  keyboard was in the Library Manager's list (the script invokes the entry with no click
  in the main window); at step 5, after a key in the sheet, the keyboard was in the box.
  `ask_save` is not touched by me; not compared with the code before.
- The tab menu's `Detach` (a tab becomes a window) under a Quit's form was not tried: it is
  no close, and the card names the doors onto a close.
- `close_names_own_sheets()` is one switch for the engine, on from the first line of the
  `exit` arm to its last. A second door pressed while that arm's box is up (the close
  button of ANOTHER window: the box holds only its own) asks through the same function with
  the switch on, and would leave a carried sheet out of the cells it names. Not driven.
- Issue 2051's file still says in its Limits that these doors "do what they did". I did not
  edit the older file; issue 2105 says what holds now.

## Findings

### F1 (MEDIUM; an older rule that issue 2106 lets run to its end) -- CURED in repair pass 1

(The first cure below is built, with the sentence reworded and the command it names
measured: see `## Repair pass 1`, R1.)

Without a display a Quit asks about the tab or window it is called in alone (`quit_ask_all`,
its `if {$display}`; issue 1978, "as before"); `quit_xschem` then closes the others with
`xschem new_schematic destroy_all force`. Until issue 2106 the raise came next and xschem
stayed up with the sheet of the main context. Now the Quit ends xschem: an edit in another
tab is ended unasked. With the autosave on it is in its autosave file (measured:
`probe/p_nd_end.tcl`, the folder holds `tb~.sch` after the end); with the autosave off it is
lost (read, not driven). A script meets this, a designer with a display does not.
To see it: `--nogui`, two tabs, an edit in the first, `quit_xschem` in the second.
The fail-safe cure, NOT built (it moves what issue 1978 kept "as before", and it turns row W5
of my suite, H1 of the suite of issue 2104 and any row of the family that quits without a
display over a second edited tab): in `quit_xschem`, first in its `if {$force eq {}}` block,

```tcl
    if {!([info exists ::has_x] && $::has_x)} {
      set there {}
      foreach e [xschem get unsaved_elsewhere] { lappend there [file tail [lindex $e 1]] }
      if {[llength $there]} {
        ciw_echo "Quit: [join [lsort -unique $there] {, }] in another tab or window has\
 unsaved changes and there is no display to ask on. Nothing was closed. Save there, or end\
 with: xschem exit closewindow force" error
        return
      }
    }
```

(`xschem get unsaved_elsewhere` needs no display: read in the dispatcher.)

A narrower cure, also NOT built, that only keeps what the raise happened to keep (the
sheet of the main context when the Quit was called in another tab) and changes no question:
in `quit_xschem`, remember `set pressed [xschem get current_win_path]` at its top, and
before its last `xschem exit closewindow $force`, where there is no display, `$force` was
not given by the caller, `$pressed ne {.drw}` and `[llength [hierarchy_unsaved_sheets]]`:
one sentence and `return`. The other tabs' edits (closed by `destroy_all force` before the
raise, then as now) stay the older rule either way.

### F2 (LOW, older)

The real `Ask Save` without a display raises `invalid command name "winfo"` at the question
(`probe/p_nogui.tcl`). Nothing is closed and nothing lost; the raise is the answer a script
gets. My rows without a display answer through the stand-in of `quit_road_lib.tcl`.

### F3 (LOW, older, beside the item)

At a Quit, `Yes` at `Save State?`, the form's View typed as ANOTHER state that is there,
`OK`, `OK` at `Overwrite State`: `Save State?` comes a second time and the Quit does not
end; no door pressed. The same on the code before (the line `note: O0` of the suite of
issue 2105 prints it on every run). Row O1 compares with that control.

### F4 (LOW, older; the class of COMMON.md point 61)

File > `Close schematic` whose box is answered `Cancel` leaves the live line `xschem exit`
in the session log (through `menu_invoke_logged`): a replay asks again. The same on the code
before (`note: F6`, measured on both builds). Item E's Join says of its row that it writes
no line: with the log on it does, before and after E, and I kept it.

### F5 (LOW, older; the shape of issue 2108 in another check)

`tests/headless/test_multi_window.tcl` (not registered) gives no result without a display:
row MW1, then `invalid command name "winfo"` at its line 52 (at the round's base
`ce551a8a6`), no result line; 15 checks on a display. The same on the code before
(`logs/raw_multiwin_nogui_o.log`, `logs/raw_multiwin_nogui.log`). Not repaired: the card
names one check, and how many unregistered checks of the tree end this way is not measured.

### F6 (LOW, older, beside the item)

`tests/headless/test_rdw_window_1245.tcl` (not registered) on a display: row HT5 (the
sentence a key puts on the status bar's mode slot in a pick mode) fails, 271 rows pass; the
same row on the code before (`logs/raw_rdw_gui.log`, `logs/raw_rdw_gui_o.log`). It reads the
close script of its own window `.rdw`, not a sheet's. Not followed.

## What the driver must decide

1. (DECIDED by ruling R1: the first cure is built.) **F1**: build the guard above (then W5 and H1 are rewritten and the family's rows without
   a display are run again), or leave issue 2106 as the card's one line. Built: the one line.
2. (DECIDED by ruling R2: E's line goes inside the proc, Join point 2.) **The order in the merged row `file.close`** (Join, 2): E's give-up first, as written
   there; or the refusal first (`if {![quit_second_press]} {catch {xschem give_up_under_way
   door}; xschem exit}` loses my log lines: then keep `close_schematic_entry` and put E's
   line inside it, after the refusal).
3. (DECIDED by ruling R3: narrowed to schematic windows.) **C7**, the fifth door: it is in. To take it back: the one line of `build_widgets`, row
   T0 of `test_close_other_window_1720`, row F7 and Open 2 of issue 2105.
4. (DONE, ruling R5: one dated line under it.) **Issue 2051's Limits** name these doors as not held.

## About my own runs

- Every start went through `ok_to_run.sh` at `nice -n 15 ionice -c 3`, one process tree at a
  time, under `timeout`; no `kill`, `pkill` or `killall`; nothing on the user's screen (a
  private Xvfb with openbox for every display run).
- ONE run was started from the root of `/home/analog/g11o` (my first probe without a
  display): `test_scratch` made and removed a folder under its `tests/headless/.scratch`.
  `git -C /home/analog/g11o status --short` printed nothing afterwards. Every later run on
  the code before is from my copy's root with `XSCHEM=/home/analog/g11o/src/xschem`.
- One background run of mine (the first family run) was stopped by me with TaskStop and its
  task id, to read a red of the log arm (F6, since cured); the family was then run whole
  again on the last code (`logs/fam_2.txt`).
- A foreground `sleep` of mine was refused by the harness; waits are bounded polls of a file.
- The first rehearsal of the block's tab went wrong through my own script (an answer armed
  for a box that did not come was given to the next box, `Already open`); run again
  (`logs/reh_b1366.txt` is the second run).
- The rehearsals copy the cut copy of the user's settings (`/home/analog/gbs15/R8/reh/a/home0`)
  into my folder and remove it after; the bench is a scratch copy; the block `bandgap` is
  read from my copy's tree, made editable in memory and never saved (`git status --short
  sky130A` printed nothing after each).
- Guard waits printed by `ok_to_run.sh` in my batch scripts: 60, 300, 120, 60, 60, 240 and
  60 seconds, and several minutes more before the first batch and the first family run; the
  waits inside the family runs are not printed. They are not in my 130 minutes.
- No schematic of the tree was saved by a probe or a test. `NUMBERING.md` is not edited.
- Clock, read from `date`: started 01:49:30, this line written 03:16:53 (MST, 10 December
  2026): 87 minutes on the clock, of which at least 15 were waits at the guard.

## Files changed (`git status --short`, 20 lines; nothing committed)

```
 M src/actions.csv
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/quit_road_lib.tcl
 M tests/headless/test_close_other_window_1720.tcl
 M tests/headless/test_close_window_restores_prev_tab.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2104-quits-question-names-the-tab-where-one-bench-is-open-in-two-tabs.md
?? doc/claude/issues/2105-under-a-quits-form-the-doors-onto-a-tabs-close-answer-with-that-form.md
?? doc/claude/issues/2106-quit-without-a-display-no-longer-raises-invalid-command-name-winfo.md
?? doc/claude/issues/2107-file-close-schematic-and-the-tab-menus-close-tab-follow-ctrl-w-in-a-blocks-tab.md
?? doc/claude/issues/2108-the-check-of-the-tab-a-closed-window-returns-to-skips-in-words-without-a-display-and-is-registered.md
?? doc/claude/left_1915_batch/receipts/R11-C-fix.md
?? tests/headless/test_close_entries_follow_ctrl_w_2107.tcl
?? tests/headless/test_quit_names_the_tab_2104.tcl
?? tests/headless/test_quit_without_display_2106.tcl
?? tests/headless/test_tab_close_under_quit_form_2105.tcl
```

## Repair pass 1

10 December 2026, rulings `/home/analog/gbs15/R11/rulings11_C1.md` (R1 to R8) on the second
reader's report `/home/analog/gbs15/driver/verify11_C.md`. Clock read from `date`: started
03:58:34, this line written 04:24:09 (of the 60 minutes). Where a section above differs from
this one, this one holds.

**Procs changed in the pass:** `quit_xschem` (the block that refuses, before anything is
asked), `build_widgets` (the close script's text), `window_is_viewer` (new, above
`close_schematic_entry`), `hierarchy_tab_words` (three lines). Not changed: `quit_ask_all`,
`ask_save`, `src/wave_viewer.tcl`, any C file (nothing was rebuilt).

### R1 BUILT (the first cure of F1; 11 lines of product code in `quit_xschem`)

Without a display, a Quit while a sheet in ANOTHER tab or window has unsaved changes asks
nothing, closes nothing, ends nothing and writes ONE sentence, word for word:

`Quit: unsaved changes in another tab or window (tb.sch), and without a display Quit cannot
ask about them. Nothing was closed. Save them first, or end without saving: quit_xschem
force`

- WHERE IT IS SAID: on the terminal (standard error). The ruling asks for an `error` line
  in the Command window: without a display there is none (`ciw_echo` returns at once
  there); the same line is handed to `ciw_echo ... error` too, for a session that had one.
- WHAT A SCRIPT GETS: `quit_xschem` returns the empty string, no raise (rows R: `rc=0
  r={}`); xschem is up, both contexts stand, the edit is on its sheet with its mark, every
  file is byte for byte as before.
- THE COMMAND THE SENTENCE NAMES, RUN IN THAT STATE (rows R1 to R4, a child xschem, the real
  end): `quit_xschem force` ENDS xschem; the saved cells are as they were; with the autosave
  ON the autosave file of the unsaved sheet stays on the disk (`tb~.sch`, `other~.sch`: the
  folder after the end is the folder before the Quit); with the autosave OFF there is no
  such file and the edit ends with xschem.
- THE COMMAND OF MY FIRST DRAFT IS NOT THE ONE: `xschem exit closewindow force`, called in
  the context the Quit was refused in, closes that context alone; xschem stays up with the
  other (`note: R5`, `note: R6` of the suite, every run: `STILLUP rc=0 windows=1`, the
  autosave file there). So the sentence names `quit_xschem force`; the quiz question and
  issue 2106's Limits name it too.
- BOTH ORIENTATIONS: the edit in the main sheet and the Quit in the other context (made by
  the item); the edit in the other context and the Quit in the main one (older: that
  context was closed unasked before the raise).
- STAYS: a Quit with nothing unsaved elsewhere ends (W1, W2, W4, W6); the question about
  the context the Quit is called in (a script's own `ask_save`; the real one raises there,
  open card O6); a forced quit and `xschem exit` are not asked (W7).
- ROWS: W5 and H2 turned to the new rule (H1 too: see below); R1 to R4 new, one per
  orientation and autosave setting, through the real end. RED ON THE BUILD OF BEFORE THIS
  PASS (the same suites with the block switched off for one run, `logs/raw_before_2106_nogui.log`,
  `logs/raw_before_2104_nogui.log`): W5 (`save:other.sch` asked, xschem ended), R1 to R4
  (the report holds the line BEFORE alone: the process ended inside the Quit), H2.
- A THING I FOUND IN MY OWN ROW: H1 of the first hand-back said "the bench in two tabs,
  each edited" without a display. Without a display the bench is NOT opened a second time
  (the box `Already open` cannot be asked): the row had one tab. It now says so and reads
  the tab count; the line of issue 2104 has no state to be said in without a display.
- THE GREP (`/usr/bin/grep -rln 'quit_xschem' tests/`: 22 files). The twelve that are
  registered without a display besides mine were run there after the pass, each once: all
  PASS, none stands at its end, none needed a line changed: `test_ase_campaign_form_and_close_1966`,
  `test_ase_campaign_stop_and_front_1946`, `test_ase_log_last_line_names_the_door_2014`,
  `test_ase_run_asks_at_close_1979`, `test_ask_save_file_gone_2053`,
  `test_drag_abort_backup_1716`, `test_level_file_of_another_session_1999`,
  `test_netlist_holds_window_1924`, `test_quit_asks_again_1998`, `test_quit_asks_first_1978`,
  `test_simulate_stop_line_2054`, `test_wave_tabs`. Read: their Quit rows with a second tab
  or window are behind `skip:` without a display (the lines read: the `skip:` of each). The
  display-only ones ran on the display. NOT read line by line: the bodies of those twelve.
- The stop rule did not apply (11 lines; no registered suite but mine changed).
- Issue 1978's Limits: one dated line under the sentence, pointing at issue 2106.
- A child xschem started without `--pipe` did not give its terminal lines to the file it
  was sent to; the rows start it with `--pipe` (`timeout 90`). Not followed.

### R2 DONE (papers only): `## Join`, point 2, corrected

The merged row stays `close_schematic_entry`; item E's line goes inside the proc after the
refusal; the merged proc is there word for word, with the row the merge must run.

### R3 BUILT: the fifth door is narrowed to windows that hold a schematic

`build_widgets` gives a separate window the script `if {[window_is_viewer <win>] ||
![quit_second_press]} {xschem new_schematic destroy <win> {}}`; `window_is_viewer` (5 lines)
reads the Waveform Viewer's own registry at the press (`::wviewer::windows`: a window is
made first and becomes a viewer's after, so the script cannot differ when it is given).
- DRIVEN (row F8, a real Waveform Viewer window of the session, a Quit waiting at `Save
  State`, the viewer's close button): the viewer CLOSES (its toplevel and its context gone,
  nothing asked), the form stays, `OK` in the form: the bench asked about once, xschem ends.
  The same on the code before the round (F8 green on `/home/analog/g11o`); RED on the build
  of before this pass (`logs/raw_before_2105_gui.log`: `{0 1 1 1 1}`, the viewer stood).
- The schematic window's case stays cured: F7 green.
- Row T0 of `test_close_other_window_1720` reads the new text for a schematic window (both
  arms of the interface); row F8b reads that the viewer's window is known and `.drw` is not.
- Issue 2050's Open 2 (which box a separate window's own close button asks with) is the
  user's kept question: NOTHING of it is built in this pass or in the item.

### R4 DONE (a row for the merge, nothing built): `## Join`, under item A

### R5 DONE (papers, and one wording corrected)

- Issue 2106's Limits are rewritten to what R1 leaves true, both orientations; issue 2051's
  and issue 1978's Limits each got one dated line under the old sentence.
- A TAB TWO LEVELS DOWN, DRIVEN (row N8: bench, middle block, block; the second tab edits
  the bench and the middle block and shows the block; another tab is inside the middle
  block): its two questions read
  `Schematic "mid.sch" has unsaved changes. It is the sheet above "blk.sch" in tab [12], the
  tab in front (the title bar has its number).` and
  `Schematic "tb2.sch" has unsaved changes. It is the sheet 2 levels above "blk.sch" in tab
  [12], the tab in front (the title bar has its number).`
  Before the pass the second read `the sheet above "blk.sch"` too: the sheet above the
  block is the middle block, not the bench, so the line named the wrong sheet; corrected in
  `hierarchy_tab_words` (three lines: one level up reads as before, further up the count
  is said).

### R7 DONE: row F9 presses Ctrl-w through the key's own arm of the engine

`xschem callback <win> 2 100 100 119 0 0 4` under the form `Save State`: closed 0, the form
in front; after that Quit the same key closes its tab: closed 1. Red on `/home/analog/g11o`
(`{0 0 1 0 1 0 0 1}`: the tab closed under the form).

### R6 DONE: two look cards, hand steps from S0, each run as typed at 1366x768

How they were run: the card's terminal lines verbatim in a throwaway HOME (a copy of the
cut copy of the user's settings), off screen at 1366x768 with openbox, by the tenth round's
method (`reh/typed_c.sh`, a copy of `/home/analog/gbs15/R10/J/reh/typed.sh` with my paths);
clicks, the Delete key, the Command window's line typed key by key, menus by their words,
the user's keys. Logs: `/home/analog/gbs15/R11/C/reh/logs/c2104_1366.txt`,
`c2105b_1366.txt` (and `c2105_1366.txt`, the first run without the viewer's step). One
step is NOT pressed as a hand does: the tab menu's `Close tab` is run by its command
(`tab_ctx_cmd <tab> close`), not by the right click that opens the tab's menu.

(The two cards, their common steps and what they write are under `## Cards`, `### Look cards`.)

### What was run after the pass (the last run of each after the last edit)

`logs/p1_fam.txt`, `logs/p1_fam2.txt` (`run_suites.sh`, `SUITE_TIMEOUT=400`, a private Xvfb
with openbox):

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_quit_names_the_tab_2104` | 2 (H1, H2) | 13 | 13 |
| `test_tab_close_under_quit_form_2105` | 0, `skip:` every row | 13; `skip:` F6 | 14 |
| `test_quit_without_display_2106` | 11 (W1 to W7, R1 to R4) | 7; `skip:` R1 to R4 | 7 |
| `test_close_entries_follow_ctrl_w_2107` | 2 | 16 | 17 |
| `test_close_window_restores_prev_tab` | 0, `skip:` in words | 4 | 4 |
| `test_close_other_window_1720` | `RESULT: SKIP (no X)` | 137 | 137 |

All `ALL PASS`. Every suite R1's grep named: the twelve registered without a display, there
(all PASS); `test_close_button_quits_1997`, `test_close_button_tab_asks_2050`,
`test_quit_second_press_2051`, `test_tab_way_up_shows_own_bench_2040`,
`test_two_spellings_one_file_2041`, and again `test_quit_asks_first_1978`,
`test_quit_asks_again_1998`, `test_wave_tabs`, `test_drag_abort_backup_1716` on a display
(all PASS). Fences after the last edit: `test_issue_stamp`, `test_home_isolation` (my rows
start a child xschem as `test_level_file_of_another_session_1999` does: G2 green),
`test_startup_quiz` (both arms), `test_registered_banner_1626`, `test_no_untitled_litter`
(both arms), `test_suite_watchdog_1403`, `test_ase_saved_results_1705`,
`test_ase_simchoice_1395`, `test_fluid_capture_1817`: all PASS. `check_lists.tcl`: 2
terminators, 393 and 352 entries, no duplicate, the bank complete.

RED on the build of before this pass: W5, R1 to R4, H2 (R1, the block off for one run);
F8 and F8b (R3, `window_is_viewer` answering 0 for one run). On `/home/analog/g11o`: the
2105 suite 9 FAILED (F1 to F4, F7, F8b, F9, O1, A1), F8 green there. N8's second sentence
is the changed wording (not run on the build before).

### Cards changed and added in the pass

- O5 is BUILT: now confirm card **C10**: without a display a Quit with unsaved changes in
  another tab or window closes nothing and says one sentence (issue 2106, Open 2). To take
  back: the block in `quit_xschem`; rows W5, R1 to R4, H2.
- **C7** is narrowed (a window that holds a schematic); its three options are in issue
  2105, Open 2 (keep; hold the viewers too; take back).
- **C11** (new, confirm): the line of issue 2104 says how far up for a sheet more than one
  level above (`the sheet 2 levels above "blk.sch"`).
- **L1**, **L2** (new, look): above.
- O6 (`Ask Save` without a display) stays open. Nothing of issue 2050's Open 2 is built.

### Not run in the pass

The full regression. The join with A and E. The suites on `:0`. The bodies of the twelve
suites of R1's grep were not read line by line (their `skip:` lines and their verdicts
were). The tab menu's `Close tab` of card L2 by a real right click. The cards at 1920x1080.
A replay of a session log. The rows of N8 and the cards on the build before the pass.

### Files (`git status --short`)

20 lines before the pass, 22 after: the two older issue files that got a dated line
(`1978-*.md`, `2051-*.md`). Nothing committed. Guard waits printed in the pass: 60 and 120
seconds, more inside the suite runs (not printed).

## Last pass

10 December 2026, rulings `/home/analog/gbs15/R11/rulings11_C1c.md` (C1 to C6) on the closing
reader's report `/home/analog/gbs15/driver/verify11_C1c.md`. Clock read from `date`: started
05:35:11. Where a section above differs from this one, this one holds. Product code changed
in the pass: the block of `quit_xschem` alone (Tcl; nothing rebuilt).

### C1 BUILT: the refused Quit without a display RAISES its sentence, said once

`return -code error` with the sentence; `puts stderr` and `ciw_echo` are OUT: the raised
message reaches the output by itself in every form I could start. The sentence, word for
word (unchanged but for C2): `Quit: unsaved changes in another tab or window (tb.sch), and
without a display Quit cannot ask about them. Nothing was closed. Save them first, or end
without saving: quit_xschem force`.

WHERE IT IS SAID, form by form (`probe/p_forms.tcl`, `logs/raw_pforms_nogui.log`: a child
xschem per form, both streams to one file, the lines that hold the sentence counted):

| how xschem is started (all `--nogui`) | lines with the sentence | what comes with it | does the script go on |
|---|---|---|---|
| `--pipe -q --script job.tcl`, the Quit not caught | 1 | xschem's report `Tcl_AppInit() error: can not execute <job.tcl>, please fix:` above it and `Line No: 2` under it | no: it stops at the Quit; with `-q` xschem then ends (exit 0) |
| `--pipe -q --script job.tcl`, `catch {quit_xschem} r` | 0 of xschem's own | the `catch` gives 1, `r` is the sentence, the first line of `errorInfo` is the sentence | yes, told |
| `--pipe --script setup.tcl`, `quit_xschem` typed at the prompt | 1 | the bare sentence | the next typed line runs (each line is its own command) |
| `--pipe -q --command "...; quit_xschem; ..."` | 1 | `tcleval(): evaluation of script: <the command> failed` above it | no: the rest of the command is not run |
| `-q --script job.tcl` WITHOUT `--pipe`, the output a file | 0 (0 bytes in the file) | nothing: xschem detaches there and sends both streams away (older, for every error) | no |

The last line is issue 2106's new Limits line; its proof is the reader's probe
`/home/analog/gbs15/R11/Cv/c1/p_child.tcl` (`nopipe_q`: `out.txt bytes=0`) and the last
form of mine.

ROWS, each still through what it read before: W5 and H2 (the stand-in arm): the Quit's
result is `RAISED:` and the sentence, nothing asked, both tabs stand, xschem not ended, the
files and the autosave file as they were. R1 to R4 (a child xschem, the real end, both
orientations, the autosave on and off): `AFTER rc=1 r={<the sentence>} windows=2 edit={1 0}
same=1` (the process up, the edit on its sheet with its mark, every file byte for byte as
before), no line `Quit:` on the child's terminal (it caught the error), then `quit_xschem
force` ends it and the folder is as before the Quit.

### C2 BUILT: a name that stands for more than one sheet says how many

The block counts the FILES behind each name (one file listed twice counts once): `tb.sch
(2 sheets)`. Row W8 (the reader's case made small): `tb.sch` edited in the main tab,
`sub/tb.sch` edited in a second tab, the Quit in a third: `... or window (tb.sch (2
sheets)), and without a display ...`, nothing asked, three tabs stand.

### C3 DONE (cards), C4 DONE (`## Join`), C5 DONE (one open card, one Limits line)

- `## Cards`: C9 reworded to what holds; C10 with its three options and what a script sees
  for each; C11 with both wordings and its way back; `### Look cards` holds S0, S0w, L1 and
  L2 (moved from `## Repair pass 1`, unchanged); the open card `C-exit-removes-autosave`
  (older, NOT built, not sized).
- `## Join`: the line for `quit_xschem` and item E, with the row the merge must run.
- Issue 1978: the Limits line under its dated line. Issue 2106: what it does now (the
  raise, what a script sees, two sheets of one name), the Limits line for the form without
  `--pipe`, Open 2 with the three options.

### RED on the build of before this pass

The same suites with `src/xschem.tcl` of before the pass put back for one run
(`logs/raw_lb_2106_nogui.log`, `logs/raw_lb_2104_nogui.log`): W5, W8, R1, R2, R3, R4
(6 FAILED, 6 passed: the Quit returned the empty string, `rc=0`) and H2.

### What was run after the pass (`logs/l_fam.txt`, the last run of each after the last edit)

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_quit_names_the_tab_2104` | 2 | 13 | 13 |
| `test_tab_close_under_quit_form_2105` | 0, `skip:` in words | 13 | 14 |
| `test_quit_without_display_2106` | 12 (W1 to W8, R1 to R4) | 7 | 7 |
| `test_close_entries_follow_ctrl_w_2107` | 2 | 16 | 17 |
| `test_close_window_restores_prev_tab` | 0, `skip:` in words | 4 | 4 |
| `test_close_other_window_1720` | `RESULT: SKIP (no X)` | 137 | 137 |

All `ALL PASS`. Without a display also `test_quit_asks_first_1978`,
`test_level_file_of_another_session_1999`, `test_wave_tabs`, and the fences
`test_home_isolation`, `test_startup_quiz`, `test_registered_banner_1626`,
`test_no_untitled_litter`, `test_suite_watchdog_1403`, `test_issue_stamp`: all PASS.
`check_lists.tcl` and `issue_stamp.tcl`: as before, no problem.

### Not run in the pass

The full regression (the driver's). The other nine suites of R1's grep without a display
(they passed after repair pass 1; none calls the refused Quit: the closing reader's point
3). The suites on a display beyond the six above. The look cards again (no step of L1 or
L2 is without a display). A move in hand with item E's code (the join's row).

### Files (`git status --short`)

22 lines before the pass, 22 after. Nothing committed. Clock: started 05:35:11, this line
written 05:41:56.
