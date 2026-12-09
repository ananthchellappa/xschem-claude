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
- **File > `Close schematic` and the tab menu's `Close tab` with the block edited**: they ask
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
   stood on no file). Now: the tab closes at once, and the close writes and removes nothing
   (what that tab's way DOWN wrote before is another matter: the HIGH open card below); the
   bench is asked about in the first tab, at its own Ctrl-w and at Quit; `Yes` there writes
   the bench with all of the first tab's edits (driven: `JT/probe/p3.tcl`). If you changed
   the bench in the second tab while it was up, its close still asks. It is issue 2077's
   answered rule, applied where the way up had hidden the state. **The other way**, not
   built: the question stays as it was, and its `Yes` saves the bench but leaves the
   autosave file while another tab still holds the sheet (that changes what a save removes,
   which issue 2040's card left as it is). To confirm: the silent close.

## Open cards

**HIGH, first on the page: the first tab SAVES the bench while a block's tab is up on it, and
the block's tab then writes its older bench over that save.** Older than the round (the fresh
reader measured the same on the tree of before); found by the fresh read of this join
(`/home/analog/gbs15/driver/verify10_JT.md`, F1 and F2). Steps, as a user meets them: delete
a device on the bench; File > `Open selected schematic in new window` on a block; in the new
tab press Ctrl-e (it shows the bench with its `*`); in the first tab delete another device
and save. Then:
   - Ctrl-w in the second tab, still on the bench: `Schematic "tb.sch" has unsaved changes.
     Save changes before closing?`; `Yes` writes the bench as that tab took it, the second
     device is back on the disk, nothing says that the file was saved meanwhile, the first
     tab reads clean. A saved edit is lost.
   - Or go down into the block in the second tab first: its way down writes the autosave file
     anew with that older bench; its Ctrl-w asks the same question and `Yes` does the same.
   - With no save in the first tab (only the second deletion), the second tab's way down
     alone puts the older bench in the autosave file while the first tab reads `*` without
     that device. Nothing is lost while the session lives; a crash before the first tab's
     next edit would offer the older bench.
   Measured on the second commit's build (`JT/probe/p4.tcl`, `JT/logs/p4_before.log`: S1, S2,
   S3, F2). **The one-condition cure the driver ruled was tried in the working tree and NOT
   built** (the stop of the ruling; `JT/logs/p4_t1.log`): with no autosave write at the way
   down of a tab that only carried the bench and did not edit it, the second and third roads
   are gone (no file made, Ctrl-w asks nothing, the disk keeps the first tab's save; the
   autosave file stays byte for byte and time for time what the first tab wrote) and a window
   alone on its bench writes as before; but the FIRST road has no way down in it and stays
   as it is, and the change alters what a tab shows: the second tab's next way up comes to the
   first tab's bench with nothing said when that bench was edited while the second tab was
   up, and after the first tab closed with `No` the edit that was answered `No` comes back
   in the second tab, unsaid (it stayed dropped before). Options: (a) the cause one step
   earlier: a tab that only carries a bench does not read `*` for it (after its way up it
   shows the line, and its close and its way down neither ask nor write), with the first
   tab's save telling it; (b) the save itself asks when another tab of this session saved the
   file since this tab read it (the same test as open card 5 below); (c) the way-down change
   alone, with a sentence at the next way up. Recommendation: (b) first, because it stops
   the loss at the one place where it happens (the write of the cell) on all three roads,
   then (c).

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
   ONE MORE DOOR (the fresh reader's F6): File > `Open selected schematic in new window` with
   NOTHING selected while a form of a menu's command waits (Tools > `Insert text`) still asks
   `Already open` and makes a tab on the bench, with no sentence: that arm of
   `open_sub_schematic` does not call `newwin_refused_first`. With a block selected the same
   press is refused first (rows J1, J2).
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

5. **Two tabs that BOTH edited the bench: the later `Yes` writes over the other tab's saved
   edit with no word.** (The fresh reader's F3; older.) The block's tab goes up, deletes a
   device on the bench and goes down; its Ctrl-w asks about the bench (rightly). `Yes` saves
   the bench with that deletion and removes the autosave file while the first tab still reads
   `*`; the first tab's own `Yes` afterwards writes ITS sheet (the device back) over that save,
   and nothing says that the file changed. `No` leaves the autosave file holding the edit
   that was answered `No`. Options: the save asks when another tab of this session wrote the
   file since this tab read it; or it refuses with one sentence. Recommendation: it asks.
6. **File > `Close schematic` and the tab menu's `Close tab` ask the engine's box and name the
   bench.** (The fresh reader's F4; left as it was.) In a block's tab after an up-and-down
   with nothing edited: `tb.sch: UNSAVED data: want to exit?`, where Ctrl-w and the close
   button are silent; with the block edited: `blk.sch, tb.sch: UNSAVED data: want to exit?`,
   where Ctrl-w asks about the block alone. `OK` closes the tab and drops the block's edit
   (the box cannot save); the bench, its `*` and its autosave file are untouched in every
   case. Two doors of one tab ask differently. Recommendation: those two doors follow
   Ctrl-w's rule. (Beside it, a Limit that stays: File > `Quit Xschem` asks about the bench
   once per tab that holds it; nothing is lost on any mix of answers.)

## Defect cards

1. **`quit_xschem` with two tabs and no display raises `invalid command name "winfo"` after
   its first answer.** Older, not the join's; met by the fresh reader without a display
   (`--nogui`). A user with a display does not meet it.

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

## Second follow-up (9 December, after the fresh read; a third commit on `9a59644e9`)

**T1 STOPPED, by the ruling's own stop; the code is as the second commit left it.** The ruled
cure (no autosave write at the way down from a level the window only carried and did not
edit) was put in the working tree as ONE condition at the one write of `carry_check()`
(`walk == 0 && xctx->backup_from_tab == 2 && xctx->backup_from_tab_seq == xctx->modify_seq &&
xctx->backup_shared`), built, measured with `JT/probe/p4.tcl` beside the second commit's own
build, and taken out again (`git checkout src/save.c`; logs `p4_before.log`, `p4_t1.log`):

| road | on `9a59644e9` | with the one condition |
|---|---|---|
| S1: tab 2 up; tab 1 deletes R1 and saves; Ctrl-w in tab 2 ON THE BENCH, Yes | one question; the cell holds R1 again | THE SAME: there is no way down on this road |
| S2: the same, tab 2 goes down first | the way down makes `tb~.sch` anew (R1 in it); one question; Yes: R1 again | no file made, no question, the cell without R1 |
| S3: tab 1 saves with no further edit; tab 2 down | the file made anew; one question | no file, no question |
| F2: tab 1 deletes R1, no save; tab 2 down | the file is not what tab 1 wrote (R1 in it) | bytes and time as tab 1 wrote; but tab 2's next way up shows R1 gone, `*`, and says nothing |
| tab 2 up, down; THEN tab 1 deletes R1; tab 2 up | R1 gone, the sentence said | the same |
| tab 1 deletes R1 and closes with No; tab 2 down, up | R1 there (the edit stays dropped) | R1 GONE: the edit answered No comes back, unsaid |
| a window alone: delete, way down | the file written again, same bytes | the same |

Two clauses of the stop are met: the cure of F1 needs more than that one condition at that
one write (S1), and it changes what a tab shows (the last-but-one row, and F2's way up).
So F1 and F2 are ONE open card, HIGH, first under `## Open cards`, with these measurements.
No row was added: a row that held the present behaviour would hold a defect.

**T2, papers and comments (this commit).**

- Issue 2077: the sentence about a bench saved meanwhile has its condition; a first Limit
  (open, HIGH) with the three roads; the Limit about `No` says what the autosave file holds
  afterwards and what the two `Yes` do in turn. Issue 2076, Limits: a primitive selected at
  the File menu's entry is told `Descend:` (older).
- This receipt: confirm card 5 says that it is the CLOSE that writes and removes nothing;
  open card 1 has one more door; open cards 5 and 6 and a defect card are new.
- Source comments of the two commits (`src/save.c`, `src/actions.c`, `src/scheduler.c`,
  `src/xschem.h`, `src/xschem.tcl`): every label of a pass is gone (`the join of`, `the
  follow-up of the join`, `the reader's F2 of item T`, `second half`, `Open 1`); each says
  what the code does and why, with its issue numbers. No line of code changed (`git diff
  9a59644e9 -- src`: comment text only); one serial niced `make` after it.

**What ran** (`JT/t3.txt`, one at a time, the load read before each start): on the
build made after the comment change, the suites of items T, E and J
(`git show --name-only --format= 7baf5d8c5 d4716133e d5d707e9f -- tests/headless`), the
suites that `/usr/bin/grep -l 'write_backup\|autosave\|~.sch' tests/headless/test_*.tcl | head
-40` lists, `test_descend_doors_1228` and `test_startup_quiz`, each on the arms it is
registered for (lists and arms in `JT/t3.arms`): 51 runs on the display arm, 44 without a
display, and the 2077 suite with `--logdir`: 96 runs, 96 PASS. Three of the listed suites
are not registered in `tests/run_regression.tcl` and were not run
(`test_actionlog_suppress_gate`, `test_audit_classifier`, `test_autosave_hook`).
`check_lists.tcl`: `quiz: complete=1 questions=366 dups=`; `issue_stamp.tcl`: `ISSUE-STAMP: ok
(0 problems)`. The probe `p4.tcl` ran twice (the second commit's build; the trial build).
No wait on the load in this pass.

