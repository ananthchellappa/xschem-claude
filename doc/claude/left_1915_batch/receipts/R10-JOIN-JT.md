# Tenth round, the join J_TEJ: tabs, the way down, the close (items T, E, J; U and D touch it)

Issues 2040 (E), 2050 (J), 2075, 2076, 2077 (T), 2078 (U); 2037 (D) read only. Built on the
merge copy's head `46ba7ea3d` in the linked worktree `/home/analog/g10z1`, 9 December 2026.
Scratch (probes, logs): `/home/analog/gbs15/R10/JT/`. One commit, `fix(join): ...`.

## What met

- **Two marks for one fact** (T's `sch_backup_from_tab[]`, E's `sch_backup_tab[] == 3`): both
  kept, as the driver ruled. T's decides the silent close. Nothing changed.
- **E's row D5** of `test_tab_way_up_shows_own_bench_2040` expected a question at Ctrl-w in a
  block's tab and a `Yes` that saved the bench; issue 2077 makes that close silent. The one
  red of the merged run. A fault of nobody: the two items' rules meet there.
- **The first word of a refusal.** E's literal `Open in new window` in
  `newwin_foreign_refusal` was said at the Descend form's doors too, where T's refusals
  begin `Descend:`.
- **T's F2** (a tab made by the door, then Edit > `Pop`: told `File > Save first`, and that
  save removes the first tab's autosave file).
- **T's F3, second half, and point 6 of J's reader** (the block edited in its tab: the close
  asks about the bench too, and `Yes` writes it from that tab and removes the autosave file
  the first tab relies on).
- **U's JOIN TASK** (a form waits in the window in front: the door goes on).
- **`carry_check()`'s tail** `if(walk && walk != 3)`: stands as picked. **T's way-up log
  lines**: `carried_levels_release()` writes them at its end, before the close's destroy
  line; rows L1, L2 hold it (`--logdir`). The new release (below) writes none: its close
  walks the tab up, and the walk writes them.
- **`hierarchy_ask`** (J and C), read whole: J's one line (`[hierarchy_gone_words $l]` in the
  question) and C's two (`[xschem save asked] ne {1} || [xschem get modified]`, issue 2032)
  stand in different statements and in the right order (the question, then the save of a
  `Yes` for the sheet on screen). Nothing to change.
- **D's Descend-form words against U's `form_other_tab_say`**, read: the Descend form is
  wrapped by D alone (`hi_descend_dialog_body` compares `xschem get window_number` and calls
  `hi_descend_other_tab_say`); no caller of U's `window_form_elsewhere()` or
  `form_other_tab_say` names the Descend form, so one sentence is said there, D's. The two
  sentences have one shape (`<form>: nothing was <opened|changed>, because another tab came
  in front while the form ... was open. <the way out>.`; in the status line the way out
  first). Nothing to change; D's rows G1b, G1c, G3 of
  `test_descend_form_marks_refused_file_2037` hold it.

## What was changed, by proc and function

- `newwin_foreign_refusal` (`src/xschem.tcl`): takes the first words as an argument
  (default `Open in new window`). `newwin_refused_first` hands it its `verb`;
  `hi_descend_newwin` hands the same word to its second call (new local `doorverb`).
- `newwin_refused_first` (`src/xschem.tcl`): at its head, before `newwin_foreign_refusal`,
  the clause of the JOIN TASK: when `alt2::other_mark` answers 1, one sentence in the Command
  window (`Close the dialog of the command under way first, or let that command end: this
  window is busy with it, so nothing was opened (<the door's word>)`) and its short form in
  the status line (`... or let it end (<the door's word>)`), and the door answers 1.
- `carry_check()` (`src/save.c`): the local `also` (the sheet's autosave file is this
  window's by name AND `backup_claimed_elsewhere(bak)` AND
  `sheet_edits_held_elsewhere(name)`); where the write fails (or, for a door before its box,
  the file cannot be written) and the cause is the plain one (not a full disk, a link or a
  folder), the reason is `foreign-autosave-file` and the words are the ones about the other
  tab. The sentence about the other tab is now written once, at the end of the `if(on)`
  block (local `tabwords`), for both roads that say it. A forward declaration of
  `sheet_edits_held_elsewhere()` beside the one of `backup_claimed_elsewhere()`.
- `carried_level()`, `carried_levels_let_go()` (`src/save.c`, new, after
  `carried_levels_release()`): the two tests of `carried_levels_release()` for ONE level,
  and the release of every such level with no condition on the sheet on screen and no log
  line. `xschem backup carried_level <l>` and `xschem backup carried_release above`
  (`src/scheduler.c`, the `backup` arm); two `extern` lines in `src/xschem.h`.
- `hierarchy_level_carried` (`src/xschem.tcl`, new): 1 for a `close` outside a walk when
  `xschem backup carried_level` says so. `hierarchy_ask`: one line, such a level above the
  sheet on screen is not asked about. `hierarchy_close`: after the questions and before the
  walk, `xschem backup carried_release above`.
- `src/startup_quiz_bank.tcl`, `ctrl-w-in-block-tab-asks-about-bench`: the `why` said the
  block's tab asks when the block was edited; it now says that it then asks about the block
  alone; three proof clauses for the join. No question added (the topic counts are as they
  were).

## Rows, and how each was seen red

Red: the changed suites run on the merge copy's own build and its own `src/xschem.tcl`
(`git show HEAD:src/xschem.tcl` put in place for the run, the join's copy put back after),
display arm, values in `/home/analog/gbs15/R10/JT/red_values.txt`.

| row | suite | before | after |
|---|---|---|---|
| D5 (turned) | 2040 | on the merged copy `{1 {} 0 1 0 0 1}` against E's `{1 save:tb.sch 0 1 0 0 0}`: no question, the cell as tab 1 saved it | nothing asked, the tab closed, the cell as saved, tab 1 in front with its edit, its `*` and `tb~.sch` |
| T3c (turned) | 2040 | both form doors `... 1 0`: the sentence began `Open in new window:` | begins `Descend:` |
| A7 (turned) | 2075 | `{0 0 0 0 1 x1}`: no line beginning `Descend: not going down.` | one |
| J1 | 2075 | `{1 0 1 0 0 {}} 1 0 {1 blk.sch}`: `Already open` asked, a tab made and given the edits, no sentence | the sentence once, nothing asked or made |
| J2 | 2075 | `{0 0 1 0 0 {}} 1 0 {1 blk.sch}`: a tab made and given the edits | the same |
| J3 (a fence) | 2075 | green before and after: the form's own command is stopped by `hi_descend`'s older guard; the row holds that nothing is asked, made or written | |
| F1 | 2076 | `autosave-write-failed`, `File > Save first (autosave file not writable).` | `foreign-autosave-file`, the words about the other tab |
| F2, F3 | 2076 | the same at the File menu's command and the form's `New tab` | the same words, each door's first word |
| F4 | 2076 | the first tab, edited again beside it: `File > Save first` | the words about the other tab |
| G5n (turned) | 2077 | two questions (the block, then the bench) | one, about the block |
| G5y | 2077 | `{2 1 0 1 {1 0} 0 {0 tb.sch} 1 0 0}`: two questions, the bench's file written from the block's tab, the autosave file gone, the first tab still `*` | one question; the bench's file, the first tab's `*` and edit, the autosave file's bytes and time as they were |

Rows F, G5n, G5y, A7 were red on both arms; J and the 2040 rows need a display.

## What ran

One suite at a time through `tests/headless/run_suites.sh` (`env -u DISPLAY
AUDIT_DISPLAY=private SUITE_TIMEOUT=400`, niced; the load read before each start), logs in
`/home/analog/gbs15/R10/JT/logs/`, one verdict line per run in `pre.txt`, `red.txt`,
`j1.txt`, `j2.txt`, `post.txt`, `fin.txt`, `rel.txt` there.

- **Before any change** (`pre.txt`): the 26 suites of T, E, J, U, D on the display arm, the
  17 of them registered without a display on that arm, and `--logdir` for
  `test_block_tab_closes_without_a_word_2077` and `test_walks_stay_on_the_sheet_2039`: 44
  PASS, one FAIL, `test_tab_way_up_shows_own_bench_2040` on the display arm (row D5: the
  join's work, no fault of the merge).
- **The rows red** (`red.txt`): above.
- **After the join, on the join's build** (`post.txt`): the same 45 runs, 45 PASS.
  `test_startup_quiz` on both arms, `test_issue_stamp` and `test_home_isolation` without a
  display (`fin.txt`): PASS.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10z1`: `quiz: complete=1
  questions=366 dups=`, no duplicate in either list. `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`.
- **Beside the items** (`rel.txt`): the other suites that drive the procs changed here
  (`open_sub_schematic`, `hi_descend_newwin`, `hi_descend target=new...`,
  `close_schematic_window`, `hierarchy_close`, `main_window_close`), once on the display
  arm: 30 of 31 PASS. The one that is not: `test_hi_descend`, `NORESULT (exit 0 -- binary never
  reported)`: it prints no result line at all, is not registered in
  `tests/run_regression.tcl`, and says the same with the merge copy's own `src/xschem.tcl` put
  back and without a display (`hid.txt`, `hid2.txt`): older, not the join's.
- Two probes on a private display through `tests/headless/gated_xschem.sh`
  (`/home/analog/gbs15/R10/JT/probe/p1.tcl`, `p2.tcl`; logs `logs/p1.log`, `logs/p2.log`):
  what the two open cards below are measured with.
- The full regression was not run here: the driver gates the merge copy.

The load was read before every build, suite and probe; a start waited 60 seconds while it
was 14 or more: 11 waits, 660 seconds in all (`waits.log`).

## What I did not reach

- **The user's form at the user's screen sizes** (1366x768, the user's key set): no card was
  rehearsed as typed. The rows drive the doors by their own commands (the File menu's entry
  through `menu_action_logged`, the Descend form's doors, `close_schematic_window`).
- **File > `Close schematic` and the tab menu's `Close` with the block edited**: they ask
  the engine's box, as before; only Ctrl-w's road and the close button on a tab (the one
  function) leave the bench out. Not driven.
- **File > `Quit Xschem`** with a door's tab: asks about the bench in each tab that holds
  it, as before (E's and T's Limits). Not changed, not driven beyond the items' own rows.
- **Two spellings of one bench** (issue 2041) at the two places that ask
  `sheet_edits_held_elsewhere()`: read, not driven (the fourth open card).
- **Separate windows instead of tabs** for the new rows: not driven.
- The quiz topic `The way down` (at its cap of six): nothing added; `Two tabs on one bench`
  as it was.

## Confirm cards

1. **In a block's tab with the block edited, the close asks about the block alone.** (An
   older fault with one fail-safe cure in the lines joined; built.) Before: Ctrl-w and the
   close button on a tab asked about the block and then about the bench the first tab is
   still editing; `Yes` there wrote the bench's file from the block's tab and REMOVED the
   autosave file while the first tab still read `*` (row G5y red: `{2 1 0 1 {1 0} 0 {0
   tb.sch} 1 0 0}`). Now: one question, about the block; the bench, its `*` and its autosave
   file stay with the first tab, which asks about it at its own close and at Quit. It is
   issue 2077's rule, level by level. To confirm: that the bench is not offered for saving
   from the block's tab.
2. **A tab made by File > `Open selected schematic in new window`, then Edit > `Pop`, is told
   of the other tab.** (Older, the second reader's F2 of item T; built.) With the autosave
   file read-only and an edit of its own, the way down and both doors said `File > Save
   first`; they say `Not going down: save in the other tab and Reload here, or close it and
   Save here.` To confirm: the words (they are issue 2076's own).
3. **A door pressed while a form of a menu's command waits is refused first, with one
   sentence.** (The driver's ruling R2 of item U; built as written.) `Close the dialog of the
   command under way first, or let it end (Open in new window)` in the status line, the
   whole sentence in the Command window. To confirm: the words, taken from Alt-2's refusal.
4. **The quiz answer of `ctrl-w-in-block-tab-asks-about-bench`** says that an edited block is
   asked about alone.
5. **A block's tab that went up to the bench and came down again, with nothing changed
   there, closes without a question.** (The follow-up; it was open card 2.) You delete a
   device on the bench, open a block in a second tab, press Ctrl-e there to look at the bench,
   go down again, and press Ctrl-w. Before: `Schematic "tb.sch" has unsaved changes. Save
   changes before closing?`, and `Yes` wrote the bench's file from that second tab and
   removed the autosave file, while the first tab still showed `*` (no edit was lost; its `*`
   stood on no file). Now: the tab closes at once, nothing is written or removed, and the
   bench is asked about in the first tab, at its own Ctrl-w and at Quit; `Yes` there writes
   the bench with all of the first tab's edits (driven: `JT/probe/p3.tcl`). If you changed
   the bench in the second tab while it was up, its close still asks. It is issue 2077's
   answered rule, applied where the way up had hidden the state. **The other way**, not
   built: the question stays as it was, and its `Yes` saves the bench but leaves the
   autosave file while another tab still holds the sheet (that changes what a save removes,
   which issue 2040's card left as it is). To confirm: the silent close.

## Open cards

1. **Ctrl-Shift-x (and the File menu's entry) pressed while a KEY's dialog waits still asks
   `Already open` and makes a window.** This is the state of U's card O3 and of issue 2078's
   Open 2, and the clause of the JOIN TASK does NOT cure it. Measured (`p2.tcl`): with
   Shift+B's dialog `Text input` up, `xschem get semaphore` is 1, `::key_mark_win` is
   `.drw`, `alt2::other_mark` answers 0, and each of the three doors asks `Already open`
   (answered Cancel in the probe). The Cadence-style Ctrl-Shift-x is a Tk binding
   (`src/cadence_style_rc`: `bind .drw <Control-Shift-Key-X> {by_hand
   {cadence::descend_into_inst_newwin_ro}; break}`): it carries no mark of its own, and the
   one mark on the window is taken for "the key's own". Options: (a) the door also refuses
   when it runs inside another command's wait, which Tcl can tell (`info frame` lists an
   enclosing `tkwait`/`vwait`; checked in `tclsh` 8.6.17, not in the editor); (b) the forms
   of keys take a mark of their own (`xschem wait_mark`), so that the count is 2 there;
   (c) the rc's keys go through the editor's key table. Recommendation: (a), with a row in
   U's state (Shift+B, then the rc's own binding), because it asks the fact itself; it needs
   a read of every caller of the two doors that sits inside a wait of its own.
2. (Moved to the confirm cards, number 5: built at the follow-up, by the driver's ruling.)
3. **The Descend form's command pressed while the window is busy says nothing.** `hi_descend`
   returns at its first line when the window's count is 2 or more (older than both issues):
   nothing is asked or made (row J3), and nothing is said. Options: the JOIN TASK's sentence
   there for a target that is a new tab or window; or as it is. Recommendation: the
   sentence.
4. **The same bench under two spellings of its path.** `sheet_edits_held_elsewhere()`
   compares the sheets' paths as they are spelled; under two spellings the silent close asks
   (the safe side), the new level test asks (the safe side), and F2's cure falls back to
   `File > Save first` (as before the join). Option: it asks `backup_same_file()` on the two
   autosave names (issue 2041's test). Recommendation: build it with a row on issue 2041's
   fixture; it is small, and was left out here only because no row could be written in the
   time.

## Follow-up (9 December, the driver's ruling on open card 2; a second commit on `1ca31408e`)

**The ruling.** Cure (a) of open card 2 is issue 2077's answered rule applied where T's own
mark could not see the state; built, nothing else. Open cards 1, 3 and 4 stay open.

**What was changed, by function.**

- `carried_level()` (`src/save.c`): beside T's mark, a level is one the window only carries
  when `xctx->sch_backup_tab[l] == 3` (E's mark: the level shares one line of edits with
  another tab) AND `xctx->sch_backup_from_tab[l] == 2`; then, as before, another tab must
  still hold the sheet with its edits (`sheet_edits_held_elsewhere()`).
- The value 2, and why E's mark alone is not enough: `level_backup_taken()` puts 3, from
  outside, on the level of a window that DID edit the sheet, when another tab takes that
  sheet byte for byte. So the window notes for itself that it only carried the level:
  `go_back()` (`src/actions.c`) remembers T's mark before it clears it (`carried`), and when
  the sheet was then read from the shared line's file (`took`, `xctx->backup_shared`) it
  sets `xctx->backup_from_tab = 2`; `level_from_tab()` hands that value on at the next way
  down, only while the count of edits has not moved since the load (T's own test). An edit
  while up, a level the window edited itself, a way up that showed the window's own bytes:
  no 2, and the level asks.
- `level_nothing_of_its_own()` reads `== 1`: T's silent close (`carried_levels_release()`),
  the two menu entries and what one tab vouches for another (`sheet_edits_held_elsewhere()`)
  are exactly as they were. Two comments in `src/xschem.h`.
- No Tcl changed: the close leaves the level out through `hierarchy_level_carried`, lets it
  go (`xschem backup carried_release above`) and walks the tab up, so the way up is in the
  session log before the destroy line.
- `src/startup_quiz_bank.tcl`, `ctrl-w-in-block-tab-asks-about-bench`: the `why` said the
  tab asks about the bench "when it went up to the bench itself"; now "when it edited the
  bench itself"; two proof clauses.

**Rows** (suite of issue 2077), red on `1ca31408e`'s own build before the C change, both arms
(`JT/red_values2.txt`):

| row | on `1ca31408e` | now |
|---|---|---|
| G1 (turned) | `... 1 1 0 0 {1 blk.sch}`: one question, Cancel left the tab | no question, the tab closed, the first tab in front |
| G1n (turned) | one question (answered No) | none |
| G1s (new) | `{1 0 1} {{0 tb.sch} 1 0 0 0}`: one question, Yes taken: the cell's file written, the autosave file gone, the first tab `*` | `{0 0 1} {{0 tb.sch} 1 0 1 1} {1 1 0}`: nothing asked, written or removed; the first tab's own Ctrl-w asks about the bench |
| G2n (new, a guard) | green: the bench edited while up, the close asks; Cancel and No leave the first tab its `*`, its sheet and an autosave file | green |
| G1c (new, a guard) | green: the first tab edited the bench and went down itself, the door's tab went up; the first tab's close asks | green |

G2n and G1c cannot be red on the old state: they hold what must stay. G1c is the road where
E's mark alone cannot tell (the level carries 3 and was edited here); it asks.

**The probe** (`JT/probe/p3.tcl`, `logs/p3.log`): the first tab deletes RD; the block's tab
goes up and down; the first tab then deletes R1; Ctrl-w in the block's tab with Yes armed:
0 questions, the tab closed, the cell as it was, the autosave file there; the first tab's own
question answered Yes: the cell holds neither RD nor R1 (V1 and x1 there), the first tab
reads clean, its autosave file is gone by its own save.

**Roads where the marks cannot tell, and what they do.**

- A level the window edited, which another tab then took byte for byte (E's mark 3 from
  outside): no 2, asks (row G1c).
- The same window after it went up to that level again and came down with no edit: its own
  mark was 0 when it came up, so no 2: asks, also when every edit it made is on the other
  tab's sheet. The safe side.
- A door's tab that went up, where `go_back()` showed the window's own bytes instead of the
  file (the file was written or removed by another tab meanwhile: marks 1, 2): no 2, asks.
- The same bench under two spellings: `sheet_edits_held_elsewhere()` says no, asks (open
  card 4).
- The two menu entries in the state of row G1: the engine's box, as before (read, not driven).

**What ran** (`JT/fu.txt`, one at a time, the load read before each start): on the
follow-up's build (one serial niced `make` after each C change) the suites of issues 2077,
2075, 2076 on both arms and 2040 on the display arm, the 2077 suite with `--logdir`,
`test_startup_quiz` on both arms, and item J's eight suites on the arms they are registered
for (`test_ase_campaign_stop_and_front_1946`, `test_ask_save_file_gone_2053`,
`test_session_asked_again_2052`, `test_simulate_stop_line_2054` on both;
`test_close_button_quits_1997`, `test_close_button_tab_asks_2050`,
`test_close_other_window_1720`, `test_quit_second_press_2051` on the display arm): 22 runs,
22 PASS. `check_lists.tcl`: `quiz: complete=1 questions=366 dups=`; `issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. A first start of these runs was stopped by me (my own
process, by its pid) when `test_startup_quiz` showed two reds of my own making on the display
arm (`fu_stopped.txt`): the corrected answer was 448 characters against a budget of 420, and
my first form of the `go_back()` line broke the text `!load_backup_mine(filename,
set_title)` that the proof of `descend-refused-autosave-off` reads word for word; the answer
was shortened, the line put back as it was with `else took = 1;` under it, and everything
was built and run again. No wait on the load in the follow-up (11 waits in all for the join).

