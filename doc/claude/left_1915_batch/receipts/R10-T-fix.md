# R10-T: a second tab beside the bench: the refusal before `Already open`; one set of words for one state; Ctrl-w in a block's tab closes without a word

Tenth round, item T. Issues **2075**, **2076**, **2077** (all three numbers used). Tree
`/home/analog/g10t` (a linked worktree, detached at `70c93099c`), uncommitted. Probes and logs:
`/home/analog/gbs15/R10/T/` (`logs/`, `probe/`, `reh/`). The Before build is `/home/analog/gopw`
(read-only, same commit): the suites of this tree were run against its binary with
`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh ...`.

## Procs and C functions changed or added (full names, for the join)

C, `src/save.c`:
- `write_backup_leaving()` (2076): one local and one line; a leaving write that did not write
  puts `xctx->backup_carried` back. `write_backup()` itself is NOT changed.
- `carry_check()` (static; 2075): its first walk line reads `if(walk == 1 && ...)`; under it a
  block of seven lines for `walk == 3`; after the `nosave = ...` line one line, `if(walk == 3
  && nosave) return 1;` (the repair pass, R1); in the `autosave-write-failed` arm `if(walk ==
  3) { } else if(write_backup_leaving()) return 1;` and `why = (walk == 3) ? "file" : ...`;
  its tail reads `if(walk && walk != 3) {`.
- `door_unwritable_check()` (new, 2075), after `walk_carry_check()`.
- `load_backup_as_1()` (static; 2077): two lines after its `xctx->backup_carried = ...` line
  (`xctx->backup_from_tab = ...`, `xctx->backup_from_tab_seq = ...`).
- `level_from_tab()` (new, 2077), `level_nothing_of_its_own()` (new, static),
  `sheet_edits_held_elsewhere()` (new, static), `carried_levels_release()` (new), all after
  `door_unwritable_check()`. Since the last pass `carried_levels_release()` ends with one
  line that writes the way up into the session log (S1).
- `descend_symbol()`: one line after each of its two `sch_backup_mine[...] =` lines.

C, `src/actions.c`:
- `descend_schematic()`: one line after its `sch_backup_mine[...] =` line.
- `go_back()`: one line after `xctx->sch_backup_mine[xctx->currsch] = 0;`.
- `copy_hierarchy_data()`: one statement after `to->sch_backup_mine[i] = ...`.
- `ask_new_file()` (2075): one `else if` before its `check_loaded` arm.
- `set_modify()` is NOT changed.

C, `src/xinit.c` (2075): `create_new_window()` (a count before its box), `create_new_tab()`
(with every place taken: to the other tab that shows the sheet, or the sentence).

C, `src/scheduler.c`: `xschem_cmds_e()`, the `exit` arm: one line after `if(!force)
end_live_fluid_drag();` (the repair pass, R3); `xschem_cmds_b()`, the `backup` arm:
`unwritable [verb]` and `carried_release` (new); `xschem_cmds_l()`: in the `load` arm a local `full` and one `if(full)`
before the two questions; in the `load_new_window` arm a local `full` and `if(full)` before the
questions of the arm with a name, and one `else if` in the file dialog's arm.

C, `src/xschem.h`: `Xschem_ctx` gains `sch_backup_from_tab[CADMAXHIER]` (after
`sch_backup_mine[]`), `backup_from_tab` and `backup_from_tab_seq` (after `backup_carried`,
whose comment gained two lines); three `extern` lines after `descend_carry_check`.

Tcl, `src/xschem.tcl`: `newwin_refused_first {rawline verb}` (new, after
`newwin_foreign_refusal`); `open_sub_schematic` (its two lines with `already_open_beside_ask`;
they hand in the door's first words, `{} {Open in new window}`, since the repair pass, R2); `hi_descend_newwin` (its
line with `already_open_beside_ask`); `close_without_a_word` (new); `close_schematic_window`
(one line at its head). `src/action_registry.tcl`: `menu_action_logged` (its last line).

Quiz (`src/startup_quiz_bank.tcl`, before the section `This quiz`): `refusal-before-already-open`
(topic `The way down`: it had three), `second-tab-door-speaks-of-other-tab` and
`ctrl-w-in-block-tab-asks-about-bench` (topic `Two tabs on one bench`, new in this copy; item E
adds three under the same name in its copy: five after the join; the third of mine is a false
statement).

Suites: `tests/headless/test_refusal_before_already_open_2075.tcl`,
`test_one_set_of_words_second_tab_2076.tcl`, `test_block_tab_closes_without_a_word_2077.tcl`
(new, each in both lists of `tests/run_regression.tcl`, before `test_no_untitled_litter`).
Changed: `tests/headless/test_doors_count_places_first_2000.tcl` (rows H1 to H3: no box),
`tests/headless/test_close_other_window_1720.tcl` (rows B8.tab and B8.window: no question),
`tests/headless/test_autosave_sentence_names_the_cause_1992.tcl` (row D3: the File menu's
door begins `Open in new window:`; the repair pass, R2). `doc/claude/TEST_LESSONS.md`: three
lessons (sections 2 and 4).

## What is built

**2075, the refusal first** (card `already-open-is-asked-at-doors-that-are-then-refused`,
`first`). "Today" measured on the Before build with the new suite on a display, and it is
what the card says: both doors asked the box and then refused (rows A1, A3: box 1, a tab
given the edits 1, the autosave sentence said); the File menu's entry left a `0` (A5); in a
full house the box and then the sentence (B1 to B5, B7: box 1; B6, File > `Open` with the
setting on: box 2).
- With the edited bench's autosave file a plain file that cannot be written AND the bench's
  own file writable, File > `Open selected schematic in new window` and the Descend form's
  `New tab` / `New window` are refused before the box, with the sentence the way down from
  that window says and the door's own first words (`Open in new window:` at the File menu's
  entry, `Descend:` at the form, `Descend symbol:` for a symbol view). Nothing is written,
  unselected or made; no autosave sentence; no `0` from the File menu's entry. Where the
  bench's own file cannot be written either (a read-only library) the door opens as it
  always did (the repair pass, R1).
- Sibling cured in the same pass: beside ANOTHER SESSION's autosave file both doors asked the
  box before issue 1999's refusal, and the File menu's entry dropped the selection before it
  refused. The refusal is now asked before the box (`newwin_foreign_refusal` is called from
  `newwin_refused_first`; its own lines and the two later calls are untouched).
- In a full house: where another tab shows the sheet the makers go to that tab with no box;
  File > `Open` (setting on), a recent-file entry and `xschem load_new_window` say the
  sentence with no box; where only the tab in front shows the sheet, the sentence.

**2076, one set of words** (card `second-tab-two-corners-...`, `same`). "Today" measured on
the Before build: after a walk the door's tab is told about the other tab (C1); from a second
tab with an edit of its own both doors say `File > Save first` (C3, C4).
- The mark (`backup_carried`) is put back by a leaving write that did not write. Also cured
  by the same line: the way down pressed twice in the door's tab said the file's words the
  first time and the other tab's words the second time (C1b).
- The doors from a second tab speak of the other tab: `newwin_refused_first` asks for the
  window the door is pressed in.

**2077, the block's tab closes without a word** (card `ctrl-w-in-a-blocks-tab-...`, `silent`).
"Today" measured on the Before build, the three answers (`logs/ctrlw-before.log`, the fixture,
no display): one question about the bench; `Cancel` leaves all; `No` closes the tab, the
autosave file is written again (its time moves); `Yes` closes the tab, writes the cell
without the deleted device and removes the autosave file, the first tab still `*`. As the
card says.
- File > `Close schematic` and the tab menu's `Close tab` (the `exit` command with no
  `closewindow` and no `force`) ask the same condition and close with no box (the repair
  pass, R3).
- Ctrl-w's road asks `close_without_a_word` first. The conditions are in the issue file. The
  tab lets its record of the carried sheets go (`sch_backup_mine[]`, the kept bytes) and
  `xschem exit force` closes it: no walk up, so the bench's autosave file is not read or
  written (`logs/ctrlw-after.log`: same bytes, same time, for every stand-in answer).

## What a designer notices

- A refusal where there was a box and then a refusal (both families of 2075).
- The File menu's `Open selected schematic in new window` no longer leaves `0` or `1` in the
  Command window.
- From a second tab with edits of its own the two doors say the sentence about the other tab.
- Ctrl-w in a block's tab closes at once while the first tab holds the bench.

## Rows and how each was seen red

All three suites were run against the Before build on both arms (`logs/red-*.log`,
`logs/red2-2076-nogui.log`), then on the changed build (`logs/green-*.log`, `logs/final-*`).

- 2075, no display: A1, A3, A5 (a tab given the edits, the autosave sentence, the `0`), A6
  (the selection dropped), B4 (nothing said) red. On a display also A7, B1, B2, B3, B5, B6
  (asked twice), B7: 12 red. A2, A4, G1 to G4, B0 are guards.
- 2076, both arms: C1, C1b, C3, C4 red. C2, G1, G2 guards.
- 2077, both arms: K1, K3 red (`{... 1 0 0 0 {1 blk.sch} 0 0 1}`: one question, the tab not
  closed). K2, K4, G1 to G6 guards.

## Runs (one suite at a time through `run_suites.sh`, niced, a private Xvfb, the load read before each start)

The last runs, on the last build (`logs/final-nogui.summary`, `logs/final-disp.summary`,
`logs/final-*-logdir.log`): see "Last runs" at the end of this file.

Earlier, on the build before the last small changes (`logs/fam-nogui.summary`,
`logs/fam-disp.summary`): 22 family and related suites per arm green, except
`test_close_other_window_1720` on a display: rows B8.tab and B8.window red (they asked for one
question at Ctrl-w in a tab or window opened on an instance of an edited sheet): turned round
for the card, then green (137 checks). `test_cadence_descend_newwin_ro` (not registered) gives
`NORESULT` on both arms, and on the Before build too (`logs/before-test_cadence_descend_newwin_ro-disp.log`).

Not run: the whole regression; eight copies of a suite at once (point 57 forbids both).

## In the user's form

`reh/start.sh t1_after 170 1920x1080 tb_bandgap reh/sc/t1.tcl` (the ninth round's harness of
look N, its paths turned to this copy; the user's start line on a scratch workarea in a
throwaway HOME made from a copy of their settings, Tip of the day on, a private Xvfb with
openbox). `reh/logs/t1_after.txt`: V4 deleted; x1 clicked; File > `Open selected schematic in
new window`: `Already open`, `OK`; the tab `bandgap.sch (read-only)`, level 1; Ctrl-w there:
"(no window came up)"; in front `tb_bandgap.sch*` with V4 gone; `tb_bandgap~.sch` 3314 bytes
with the same time as before the Ctrl-w; `u` brings V4 back and `U` takes it away again; File
> `Quit Xschem` asks `Schematic "tb_bandgap.sch" has unsaved changes.` (Cancel). One run of
one. That was the first cut. In the repair pass every card's steps were run in the user's
form at 1366x768 on a scratch copy of the bench's folder (`## Cards`): 2075 at its three
doors with both cures, 2077 at Ctrl-w and at File > `Close schematic`, the full house.

## States beside the item that were tried

- a second tab on the same bench with and without an edit of its own; a tab a door opened
  (2076 rows);
- the full house (twenty places), with another tab showing the sheet and without (2075 B);
- another session's autosave file beside the bench (2075 A6, A7);
- a separate window instead of a tab at Ctrl-w (row B8.window of the 1720 suite: no question);
- the first tab closed first; two tabs on the block; the block edited; the bench saved
  meanwhile; the tab went up and down (2077 G);
- no display: every row that needs no box runs on that arm.
Not tried: the autosave off; a read-only library; a run under way; an ASE-L session window on
the bench; a walk under way at Ctrl-w (the guard `xschem get walk_hold` is read only).

## Decisions that are the user's (what changed that nobody asked for)

(The first cut's list. The rulings of the repair pass turned items 1, 2 and 4 into the
confirm cards T3, T4 and T5; the first words of the refusal are card T6; see `## Cards`.)

1. The File menu's entry shows neither `0` nor `1` any more (2075, Open 1). Alternative: keep
   the `1`.
2. In a full house File > `Open` (setting on) and a recent-file entry say the sentence and do
   not go to the tab that shows the sheet (the card's words; 2075, Open 2).
3. The refusal beside another session's file now comes before the box at the two doors, and
   leaves the block selected (a sibling of the card's case).
4. A block's tab that went up to the bench and came down again asks at Ctrl-w even when
   nothing was edited there (2077, Open 1: in doubt it asks).
5. Rows B8 of the 1720 suite and H1 to H3 of the 2000 suite were turned round: they held the
   behaviour the cards replace.
6. Typed `xschem new_schematic create {} <the sheet in front>` in a full house, without a
   display, says the sentence where it said nothing.

## Join with E and J

Read from `/home/analog/g10e` and `/home/analog/g10j` (read-only), not rebuilt here. The part
about E is the second reader's section "For the join with E"
(`/home/analog/gbs15/driver/verify10_T.md`), as it stands; what the repair pass adds follows
it.

**E (the reader's section).**

Measured on E's binary, one probe each (`logs/p3_e.txt`, `logs/p2_e.txt`), and on After with
the same probes.
- **Ctrl-w in the block's tab after the first tab saved and edited again** (E's row D5 of
  `test_tab_way_up_shows_own_bench_2040`). E: one question, `Yes` writes the cell as the
  first tab's sheet shows it and removes the autosave file, the first tab still `*`. After
  (T): no question, the tab closes, the cell stays as the first tab saved it, the autosave
  file stays, the first tab `*` and asked at its own Ctrl-w. A merged tree must do T's (the
  card's rule): D5 turns to "no question, the tab closed, the cell as saved, the first tab
  `*`". E's rows that answer a question at Ctrl-w in a block's tab while the other tab holds
  the bench turn the same way: read that suite's D rows before the merge.
- **The two marks.** E's `sch_backup_tab[i] == 3` is put on at the way down when
  `xctx->backup_shared` stands (cleared by an edit's `write_backup()`, kept by
  `write_backup_leaving()`) and it comes back after a way up and down with no edit. T's
  `sch_backup_from_tab[i]` is put on at the way down from `backup_from_tab` and the edit
  count, and `go_back()` takes it off for good. One fact, except after a way up with no edit:
  on E's mark that tab would close without a word (row G1 of the 2077 suite turns; that is
  T's Open 1 and the user's to decide), on T's it asks. Whichever is kept, rows K1, K3 (silent),
  G2 (went up, edited, came down: asks), G3, G4 (the first tab gone: asks) of the 2077 suite
  are the fence, with `sheet_edits_held_elsewhere()` kept as the second condition: E's mark
  alone says nothing about the other tab still holding the edits.
- **`carry_check()`**: both changed the first walk line to the same text; keep E's `walk == 2`
  line, then T's `walk == 3` block; T's tail `if(walk && walk != 3)`. **`write_backup_leaving()`**:
  E keeps `backup_shared`, T puts `backup_carried` back after a write that failed: both.
- **`newwin_refused_first`** calls `newwin_foreign_refusal` (E changed one word inside it):
  E's refusal for a file another tab holds that can be written then also comes before the
  box. Run E's door rows after the merge.
- **F2's state** (the door's tab went up, an edit of its own, the first tab's file read-only)
  says `File > Save first` on Before, on T and on E alike. If the join is to meet card 2076
  there, E's test of whose file it is must be asked in `carry_check()` for a tab that owns
  the file after its way up; nothing in either item does that today.
- `sheet_edits_held_elsewhere()` compares names as spelled; under two spellings T asks (the
  safe side). E's `backup_same_file()` could be asked there.
- The quiz topic `Two tabs on one bench`: E three, T two.

(Two lines of the reader's section were taken out in the last pass, as ruled: they spoke of
the first cut. What they said is in the two points below: the check stands after E's call;
the first words at each door.)

**What the repair pass and the last pass add for the join.**
- **The session log at a silent close** (the closing read's F1, ruling S1 of the last pass,
  built): `carried_levels_release()` (`src/save.c`) writes one line `xschem go_back 0` for
  each level the tab is down, at its end, before it answers 1. The destroy line (`xschem
  new_schematic destroy <tab>`) is written afterwards by the close itself, so the way up
  stands before it. E's and J's closes write their own log lines (the walk of
  `hierarchy_carry_drops`, `xschem exit`): after the join the silent close's way up must
  still stand BEFORE the destroy line, and a close that asks must not get it twice (it does
  not reach `carried_levels_release()` with the answer 1). Rows L1 and L2 of
  `test_block_tab_closes_without_a_word_2077` (a display, `--logdir`) replay the log.
- **The narrowed check stands after E's call** (ruling R1): `newwin_refused_first` asks
  `newwin_foreign_refusal` first, then `xschem backup unwritable`. Keep that order. In
  `carry_check()` the pass adds one line after the `nosave = ...` line: `if(walk == 3 &&
  nosave) return 1;` (with its comment); E has no line there.
- **The first words** (ruling R2): at File > `Open selected schematic in new window` T's
  refusal now begins `Open in new window: not going down.`, as E's does: one word at that
  door. At the Descend form's doors T's begins `Descend:` (`Descend symbol:` for a symbol
  view), while E's refusal there is said by `newwin_foreign_refusal` with its own literal
  `{Open in new window}`: for one first word at the form's doors too, the join hands the
  door's word into that proc (T's `newwin_refused_first` has it as its second argument).
- **File > `Close schematic` and the tab menu's `Close tab`** (ruling R3, built): one line in the
  `exit` arm of `xschem_cmds_e()` (`src/scheduler.c`), after `if(!force)
  end_live_fluid_drag();`: `if(!force && !closewindow && has_x && !windows_in_walk())
  carried_levels_release();`. Neither E nor J has a line in that arm (J's change in
  `src/scheduler.c` is the getter `file_gone` in `xschem_cmds_g()`).
- **The block edited in its tab** (the reader's F3, second half; NOT built, by ruling R3):
  Ctrl-w there asks about the block and then about the bench, and `Yes`, `Yes` writes the
  bench from the block's tab as the first tab last autosaved it. J changed the questions at
  Ctrl-w (one box per sheet, `hierarchy_unsaved_sheets`), so whether the bench is left out
  of the questions there is decided at the join. Probe: `/home/analog/gbs15/R10/Tv/probe/p2.tcl`,
  step G5; rows G5 and G5n of the 2077 suite hold what it does today.
- **A second tab that a hand makes with the door and Edit > `Pop`** (the reader's F2; NOT
  built, by ruling R5): after its way up the tab holds the autosave file as its own (`mine` in
  `carry_check()`), so with the file read-only and an edit of its own it is told `File > Save
  first` at the way down and at both doors, on Before, on T and on E's binary alike. Card 2076
  can hold there only with E's test of whose file it is, asked in `carry_check()` for a tab
  that owns the file after its way up: the join's work. Probes:
  `/home/analog/gbs15/R10/Tv/reh/sc/u2.tcl` (steps B5 to B9),
  `/home/analog/gbs15/R10/Tv/probe/p2.tcl` (step CURE). Issue 2076's first Limit and card T9
  say how things stand on this build.

**J.**
- `close_schematic_window`: J did not change its body; T adds one line at its head and the
  proc `close_without_a_word` above it. J's `main_window_close` calls
  `close_schematic_window`, so with both the close button of a block's tab closes without a
  word too.
- J's row H1 (`test_close_button_tab_asks_2050`: inside the EDITED block, the bench edited
  above, a second tab behind) holds the button against Ctrl-w: the block is edited there, so
  T's rule answers 0 and both ask as before.
- `hierarchy_ask`, `quit_xschem`, `quit_ask_all`, `quit_carry`, `hierarchy_carry_*`,
  `hierarchy_unsaved_sheets`: not touched by T. Quit asks as before.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_T.md`: 0 HIGH, 2 MEDIUM, 6 LOW),
rulings `/home/analog/gbs15/R10/rulings10_T.md` (R1 to R8). The first cut's binary was kept
first (`/home/analog/gbs15/R10/T/p1/xschem`; beside it `p1/share`, a folder of links to
`src/` with the first cut's `xschem.tcl` from `snap_T1`, so that the kept binary runs the
first cut's Tcl: `XSCHEM=.../p1/xschem XSCHEM_SHAREDIR=.../p1/share`). Logs:
`/home/analog/gbs15/R10/T/logs/` (`p1red-*`, `p2green-*`, `p2-*`), the cards
`/home/analog/gbs15/R10/T/reh/` (`sc/cards.tcl`, `start3.sh`, `logs/T*.txt`).

**What changed, by function.**
- `carry_check()` (`src/save.c`): one line after the `nosave = ...` line, `if(walk == 3 &&
  nosave) return 1;`, with three lines of comment (R1).
- `open_sub_schematic` (`src/xschem.tcl`): its two calls read `[newwin_refused_first {} {Open
  in new window}]` (R2); the comment above `newwin_refused_first` says what its second
  argument is. `hi_descend_newwin` is as in the first cut (`Descend`, `Descend symbol`).
- `xschem_cmds_e()` (`src/scheduler.c`), the `exit` arm: one line after `if(!force)
  end_live_fluid_drag();` and six lines of comment (R3): `if(!force && !closewindow && has_x
  && !windows_in_walk()) carried_levels_release();`.
- `src/startup_quiz_bank.tcl`: the proof of `refusal-before-already-open` quotes the changed
  line of `open_sub_schematic`.
- Suites: `test_refusal_before_already_open_2075` (rows A1 to A4 read the door's first words;
  new A8, R1 to R4), `test_one_set_of_words_second_tab_2076` (C3, C4 read the first words),
  `test_block_tab_closes_without_a_word_2077` (new K5, K6, G1n, G5n),
  `test_autosave_sentence_names_the_cause_1992` (row D3: `Open in new window:` at the File
  menu's door). Papers: issues 2075, 2076, 2077 (2077's stamp: one Open point), this receipt.

**R1, built.** `door_unwritable_check()` answers nothing where `carry_check()` computes
`nosave` (the sheet's own file, or for a sheet with no file its folder, cannot be written):
the door goes on as on Before. With the cell file read-only that is: `Already open`, `OK`,
the block opens in a new tab, nothing is said, the first tab keeps its edit, its `*` and its
autosave file. For a bench with NO file in a folder that cannot be written (the closing
read's F2) "as on Before" is: the box, a tab made and taken down, the autosave sentence and
`Descend: not going down. ... File > Save as ...`; issue 2075 has a Limits line for it. The refusal first stays
where Before refused after the box (the reader's kinds `rofile`, `rodir_rofile`: rows A1 to
A5, A8). Rows R1 to R4 (the cell file and the autosave file read-only; the folder too; each
at the File menu's door and at the form's `New tab`): red on the first cut's binary on both
arms (`p1red-test_refusal_before_already_open_2075-*.log`: refused, no tab). The check stands
after E's call in `newwin_refused_first` (the join section).

**R2, built.** The first words name the door: `Open in new window: not going down. ...` at
File > `Open selected schematic in new window` (and the stock Alt-e, which runs its proc);
`Descend: ...` at the Descend form's `New tab` and `New window` and at the key; `Descend
symbol: ...` at the form's door into a symbol view. One sentence, the door's word handed in.
Rows: A3/A4 (the File menu's door), A1/A2 (the form's `New tab`), A8 (the symbol view), C3
and C4 of the 2076 suite (the second tab's sentence at each door), D3 of the 1992 suite.
A3, A4 and C3 red on the first cut (it said `Descend:` there).

**R3, built (the STOP RULE was not reached).** One line at that door (above) and its
comment; no row outside this item's suites changed its expectation: every suite of the first
cut is green on the pass's build as it stands. File > `Close schematic` runs `xschem exit`;
so does the tab menu's `Close tab`, which therefore follows the same rule. Rows K5 (the File
menu's own command) and K6 (the tab menu's `Close tab`), a display: red on the first cut's
binary (`p1red-test_block_tab_closes_without_a_word_2077-disp.log`: the box `tb.sch: UNSAVED
data: want to exit?`, the tab not closed); without a display the engine never asked. In the
user's form: card T2, step 5. The second half of the reader's F3 (the block edited in its
tab) is not built, by the ruling: one line in the join section.

**R4, built.** G1n: in G1's state (the tab went up and came down) `No` at the question closes
the tab; the first tab keeps the bench with its `*`, its edit and its autosave file (the same
bytes), and the saved cell is untouched. G5n: in G5's state (the block edited in its tab)
`No` at both questions: the block's edit is dropped with its autosave file, the bench stays
with the first tab. Both hold on the first cut too (they are the rows the reader asked for;
B8 of the 1720 suite no longer holds this).

**R5, papers.** Issue 2076's first Limit says what holds: a second tab made with the door and
Edit > `Pop` is still told `File > Save first` at all three doors once the autosave file is
read-only and the tab has an edit of its own. Not cured (the join section; card T9).

**R6, papers.** Issue 2075's Limits: the bench's folder gone (as before); the way down's
`(folder not writable)` for a read-only cell file in a writable folder (the doors no longer
say it: they open there); and where the sentence is read when the status line is below the
screen.

**R7.** The cards are under `## Cards`, each with its steps run as written at 1366x768.

**R8.** The join section takes the reader's section as it stands, and adds the pass's lines.

**Runs of this pass** (one suite at a time, niced, a private Xvfb; the load was read before
each start and the runner waited while it stood at 14 or above: 300 s on the display arm, 240
s without a display).
- The new rows on the first cut (kept binary, first cut's Tcl): on a display 2075 `6 FAILED
  (21 passed)` (A3, A4, R1 to R4), 2076 `1 FAILED (9 passed)` (C3), 2077 `2 FAILED (15
  passed)` (K5, K6); without a display 2075 `5 FAILED (17 passed)` (A3, R1 to R4), 2076 `1
  FAILED (8 passed)` (C3), 2077 `ALL PASS (14 checks)` (its new rows need the engine's box).
- On the pass's build: the three suites on a display `ALL PASS` (27, 10, 17 checks), without
  a display `ALL PASS` (22, 9, 14 checks), with the action log on (`--logdir`) 2075 and 2076
  `ALL PASS` (27, 10).
- Every suite of the first cut, once per arm (`logs/p2-disp.summary`, `p2-nogui.summary`): on
  a display 30 of 30 `PASS` (`test_close_other_window_1720` 137 checks,
  `test_close_button_quits_1997`, `test_doors_count_places_first_2000`,
  `test_autosave_sentence_names_the_cause_1992`, `test_level_file_of_another_session_1999`,
  `test_way_down_refused_stays_1982`, `test_alt2_new_tab_and_menu_keys_1981`,
  `test_hier_close_prompt`, `test_descend_newwin_return`, `test_already_open_question_1954`,
  `test_block_beside_bench_question_1961`, `test_file_doors_ask_1959`,
  `test_last_tab_close_empties_undo_2002`, `test_undo_kept_across_a_look_2008`,
  `test_in_hand_given_up_when_sheet_replaced_1996`, `test_quit_asks_first_1978`,
  `test_descend_refused_without_autosave_1951`, `test_more_sentences_in_status_line_1988`,
  `test_unreadable_file_is_not_loaded_1995`, `test_way_down_form_and_attribute_2009`,
  `test_way_down_not_a_schematic_2010`, `test_menu_keys_follow_table_2003`, `test_issue_stamp`,
  `test_home_isolation`, `test_startup_quiz`, `test_ase_saved_results_1705`,
  `test_registered_banner_1626`, `test_fluid_capture_1817`, `test_ase_simchoice_1395`,
  `test_no_untitled_litter`); without a display 28 of 28 `PASS` (the same list without the
  two display-only suites 1720 and 1997).
- Not run: the whole regression; `test_cadence_descend_newwin_ro` (it reports nothing on any
  build, finding F3).

**Could not do.** Nothing of R1 to R8 was left out. Two things beside them: the key Ctrl-x of
card T6 was pressed in card T9's state, not in T1's; and in the cards' rehearsal a key sent
right after a line typed in the Command window needed a click on the sheet first (the card
says so where it applies).

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_T2.md`: the pass holds; 0 HIGH, 1
MEDIUM from the first cut, 6 LOW), rulings `/home/analog/gbs15/R10/rulings10_T2.md` (S1 to
S3), 9 December. The pass-2 binary was kept first (`/home/analog/gbs15/R10/T/p2/xschem`).
Logs: `/home/analog/gbs15/R10/T/logs/` (`p2red-2077-*`, `p3-*`), the cards as typed
`/home/analog/gbs15/R10/T/reh/` (`typed.sh`, `typed/lines_t.txt`, `sc/tcards.tcl`,
`logs/T*.txt`). Nothing committed; `snap.sh T 3` taken.

**S1, BUILT (one line of product code; the STOP RULE was not reached).** In
`carried_levels_release()` (`src/save.c`), after the tab has let its record go and before
the function answers 1: `for(i = 0; i < xctx->currsch && i < CADMAXHIER; ++i)
log_action("xschem go_back 0");`, with six lines of comment. Both doors of the silent close
ask that function (Ctrl-w through `xschem backup carried_release`; File > `Close schematic`
and the tab menu's `Close tab` in the `exit` arm), so both write the way up, one line for each
level the tab is down, before the close's own line `xschem new_schematic destroy <tab>`. The
log line only: the tab is not walked up, no file is read or written (in card T2's run the
autosave file's time is the same to the nanosecond before and after each close), and a close
that asks does not reach that line. Nothing else of the session changes; the Command window
shows the two lines, as it shows every log line.
- Rows L1 (Ctrl-w) and L2 (File > `Close schematic`, the File menu's own command) of
  `test_block_tab_closes_without_a_word_2077`, on a display with the action log open: the
  card's session made with the commands a hand's clicks run (`xschem select_at`, `xschem
  delete`, the door, the close), then the session's new log lines replayed by
  `replay_action_log` on the bench as saved: the log holds the way up before the destroy
  line, and the replay ends at level 0 on `tb.sch` with its `*` and the edit, as the session
  did. Without the action log they print `skip:` (the plain arms; the display lane of the
  whole regression runs with the log).
- Red first on the kept pass-2 binary with this tree's Tcl (the change is C only;
  `XSCHEM=.../p2/xschem XSCHEM_SHAREDIR=/home/analog/g10t/src`, `run_suites.sh --logdir`,
  `logs/p2red-2077-disp.log`): `2 FAILED (17 passed)`, L1 and L2 alike: the log held no way
  up (`{0 0}`) and the replay ended at `{1 blk.sch}`, unedited mark and all, where the
  session had ended at `{0 tb.sch}` with its `*`.
- In the user's form (card T2 as typed): after each silent close the session log reads
  `xschem descend -inst x1`, `xschem go_back 0`, `xschem new_schematic destroy .x1.drw`.

**S2, cards.** `--norecent` is on the start line (the lines file `reh/typed/lines_t.txt`),
and the head says what is true: nothing in the tree; in the settings the window's place
alone. T4 is by File > `Open` only, with one sentence about the recent-file entry as
measured off screen (row T2075-B5). T2 has an `ls -l` after step 3 and "as before this
close"; T1 step 3 names the two lines under the sentence and says to bring `xschem CIW` to
the front; T6 says that the entry's refusal for a device that is no block begins `Descend:`.
T2 says the session log's line in one sentence. S0 names the terminal xschem holds and the
second terminal, and every card has its last step.
**Every card ran AS TYPED** at 1366x768 with the user's key set in a throwaway HOME, the
last step included: T1, T2, T3, T4, T5, T7, T8, T9 (T6 has no run of its own). In every run:
every step seen as written; xschem ended at the card's Quit (`exit=0`; T1, T3, T4, T8 with
no box, T2, T5, T7, T9 after `No`); `~/.xschem/recent_files` absent before and after; of
`~/.xschem` only `geometry` written; the copy against the tree's: equal after T2, T3, T4, T5
and T8, the bench's file changed after T1, T7 and T9 (each card saves it in a step);
`git status --short --untracked-files=all -- sky130A` empty, no autosave file in the tree,
no `untitled` file at its root; the card's `rm -rf ~/r10try_t` left nothing. Each run's
throwaway HOME was removed at its end.

**S3, papers.** Issue 2075: one Limits line for a bench with no file in a folder that cannot
be written (the box, a tab made and taken down, two sentences, as before; not "opens"); the
receipt's R1 paragraph says the same. Issue 2077: the session log's line, a Limits line (the
making of the door's tab is not in the log) and rows L1, L2. The join section: the two stale
lines of the reader's copied section are out, and the closing read's F1 with S1 is named
there (E's and J's closes write their own log lines; the silent close's way up stays before
the destroy line).

**Runs of this pass** (one process tree at a time, niced, a private Xvfb; the load was read
before every start, with a wait of 60 s while it stood at 14 or above: the suite runner and
the card launcher recorded no wait; the build started at 7.21).
- On a display (`logs/p3-disp.summary`): 6 of 6 `PASS`: `test_refusal_before_already_open_2075`
  (27 checks), `test_one_set_of_words_second_tab_2076` (10),
  `test_block_tab_closes_without_a_word_2077` (17), `test_autosave_sentence_names_the_cause_1992`
  (32), `test_doors_count_places_first_2000`, `test_close_other_window_1720` (137).
- Without a display (`logs/p3-nogui.summary`): 5 of 5 `PASS` (22, 9, 14, 25 checks and the
  2000 suite); `test_close_other_window_1720` skips itself there (it needs a display).
- With the action log on (`run_suites.sh --logdir`): 2075 `PASS` (27), 2076 `PASS` (10), 2077
  `PASS` (19: with L1 and L2).
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10t`: both lists end with
  `test_no_untitled_litter`, no duplicates, the quiz bank complete. `tclsh
  tests/headless/issue_stamp.tcl`: `ok (0 problems)`.

**Not done.** Nothing of S1 to S3. Beside them: the replay itself is not a step for a hand
(the entry's file chooser cannot be pressed off screen; rows L1 and L2 replay through the
proc the entry runs); a tab two levels down at a silent close writes two lines by the loop,
and no row drives two levels.

## Cards

(As rewritten in the last pass.) Each with the steps as the user types them: their start line,
their keys (Delete; `e` opens the form `Descend into ...`; Ctrl-x goes down into the selected
block; Ctrl-e goes up; Ctrl-w closes the tab), menus by their labels, and a command typed in
the Command window where no menu entry does it. The devices are those of `tb_bandgap` (the
sources `V4`, `V3`, `V1`; the block `x1`). EVERY CARD WORKS ON A SCRATCH COPY OF THE BENCH'S
FOLDER (`~/r10try_t`). Nothing is written in the tree: after every run `git status --short
--untracked-files=all -- sky130A` was empty, with no autosave file in the tree and no
`untitled` file at its root. In the settings the window's place alone is written
(`~/.xschem/geometry`, as after any start); `--norecent` on the start line keeps the copy out
of File > `Open recent` (the list's file was absent before and after every run). No card
netlists or simulates, and none asks for a `git` command.

Every card ran AS TYPED at 1366x768 with the user's key set, every step seen as written, the
last step included: the terminal lines are run verbatim by a shell whose HOME is a throwaway
copy of the user's settings (`/home/analog/gbs15/R10/T/reh/typed.sh`, the lines in
`reh/typed/lines_t.txt`; the steps in `reh/sc/tcards.tcl`, sourced from the HOME's
`~/.xschem/colors`, so nothing is added to the start line; logs `reh/logs/T1.txt`, `T2.txt`,
`T3.txt`, `T4.txt`, `T5.txt`, `T7.txt`, `T8.txt`, `T9.txt`, each ending with what the run left:
the recent list, the copy against the tree's, the tree, the `rm -rf`). Card T6 has no run of
its own: it is read off the runs of T1, T3 and T9.

**Where a sentence is read.** With the saved window size (1307x1040) on a 1366x768 screen the
status line of the schematic window lies below the screen (by 352 pixels in the runs), and a
refused pick shows no box. The sentence is in the Command window (`xschem CIW`), which lies
under the schematic window there: bring it to the front to read it.

Steps common to the cards:

- **S0 (the scratch copy and the start).** In a terminal: `cd` to the root of the tree, then
  `mkdir -p ~/r10try_t && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_t/`
  and `./sky130A/run.sh ~/r10try_t/tb_bandgap/schematic/tb_bandgap.sch --norecent` (xschem
  holds that terminal until it ends). If the Tip of the day comes up, press its `Close`. The
  bench shown is the copy's; the block `x1` is the tree's and is only read.
- **The second terminal.** Open a second terminal and `cd ~/r10try_t/tb_bandgap/schematic`:
  the bench is `tb_bandgap.sch`, its autosave file `tb_bandgap~.sch`. Every `chmod`, `cp` and
  `ls` of a card is typed there.
- **S1.** Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
- **S2 (the block in a second tab).** Click the block `x1`; File > `Open selected schematic
  in new window`; the box `Already open` comes: press `OK`. A second tab `bandgap.sch` comes
  in front (the title reads `bandgap.sch (read-only)`).
- **The last step of every card.** File > `Quit Xschem` with the answer the card names, then
  in the second terminal `rm -rf ~/r10try_t`. For a card's next start make the copy anew.

### Look T1 (2075): the refusal comes before `Already open` at the three doors, then both cures

What it does now: with the edited bench's autosave file not writable, File > `Open selected
schematic in new window` and the Descend form's `New tab` and `New window` are refused at
once: no box, no tab, one sentence. Before: the box `Already open` at each of the three
doors, `OK`, then the autosave sentence and the refusal (and a `0` under them at the File
menu's entry).
Steps:
1. S0, S1.
2. Second terminal: `chmod a-w tb_bandgap~.sch`.
3. Click `x1`; File > `Open selected schematic in new window`: no box and no new tab. Bring
   the window `xschem CIW` to the front: it reads `Open in new window: not going down.
   'tb_bandgap.sch' has unsaved edits and its autosave file cannot be written
   (<home>/r10try_t/tb_bandgap/schematic/tb_bandgap~.sch): File > Save first, or make that
   file and its folder writable, then go down again. The way back up would lose the edits.
   The sheet is as it was.`, and under it two lines: the click's (`xschem select_at ...`) and
   the pick's (`open_sub_schematic`). There is no `0`. `x1` is still selected.
4. Click `x1`; press `e`; in the form `Descend into x1` choose `New tab`, then `OK`: no box,
   no tab; the Command window reads the same sentence beginning `Descend:`.
5. Click `x1`; `e`; `New window`; `OK`: the same, and no second window.
6. The first cure. Second terminal: `chmod u+w tb_bandgap~.sch`. Click `x1`; File > `Open
   selected schematic in new window`: the box `Already open`; `OK`: the tab `bandgap.sch`
   opens. Press Ctrl-w there: the tab closes with no box (card T2).
7. The second cure. Second terminal: `chmod a-w tb_bandgap~.sch`. Click `x1`; the same entry:
   refused as in step 3. File > `Save`: the title reads `tb_bandgap.sch` with no `*`; `ls` in
   the second terminal shows `tb_bandgap.sch` alone. Click `x1`; the entry again: `Already
   open`, `OK`, the block opens in a second tab.
8. File > `Quit Xschem`: xschem ends with no box (nothing is unsaved). `rm -rf ~/r10try_t`.

### Look T2 (2077): Ctrl-w and File > `Close schematic` in the block's tab are silent; the bench is asked about in its own tab and at Quit

What it does now: the tab that holds the edit asks. In the block's tab Ctrl-w and File >
`Close schematic` close the tab with no box; the first tab keeps `tb_bandgap.sch*` and the
autosave file is not touched. The close writes the tab's way up into the session log before
its close line (the Command window shows `xschem go_back 0` and `xschem new_schematic destroy
.x1.drw`; the tab itself is not walked up), so that log replayed (Tools > `Replay action
log...`) ends on the bench as the session did (rows T2077-L1 and L2; the replay is not a
step of this card). Before: Ctrl-w asked `Schematic "tb_bandgap.sch" has unsaved changes.` /
`Save changes before closing?`, and File > `Close schematic` asked a box with no title,
`tb_bandgap.sch: UNSAVED data: want to exit?`.
Steps:
1. S0, S1, S2.
2. Second terminal: `ls -l` (note the time of `tb_bandgap~.sch`). In the block's tab press
   Ctrl-w: no box; the tab is gone; the first tab reads `tb_bandgap.sch*` with `V4` gone.
   `ls -l` again: both files as before the Ctrl-w.
3. Click `x1`; File > `Open selected schematic in new window`; `OK`: the second tab again.
   `ls -l`: the door has written `tb_bandgap~.sch` anew (note its time).
4. File > `Close schematic` in that tab: no box; the tab is gone; the first tab reads
   `tb_bandgap.sch*`. `ls -l`: both files as before this close.
5. In the first tab press Ctrl-w: the box `Ask Save` reads `Schematic "tb_bandgap.sch" has
   unsaved changes.` / `Save changes before closing?` (Yes, Cancel, No). Press `Cancel`.
6. File > `Quit Xschem`: the box `Ask Save` reads `... Save changes before quitting?`. Press
   `Cancel`. File > `Quit Xschem` again, `No`: xschem ends. `rm -rf ~/r10try_t`.

### Confirm T3: a pick of File > `Open selected schematic in new window` shows neither `0` nor `1` under it

What it does now: the Command window shows the lines of the pick and what the door says, and
no answer under it. Before: `1` under a pick that opened a tab, `0` under a refused one.
The alternative: keep the `1` and leave out only the `0`.
Steps:
1. S0 (nothing is edited in this card).
2. Click `x1`; File > `Open selected schematic in new window`; `Already open`, `OK`: the tab
   `bandgap.sch` opens. The Command window's new lines end with `window <n> activated:
   bandgap.sch`; there is no line `1`.
3. Ctrl-w in that tab: it closes (nothing is unsaved).
4. Click the source `V4`; the same entry: nothing opens, and the Command window's last line
   reads `Descend: not going down. 'V4' is not a block: its symbol is a 'vsource', and there
   is no sheet under it. Select a block (a symbol that has a schematic) and go down again.
   Nothing was changed.`; there is no line `0` under it.
5. File > `Quit Xschem`: xschem ends with no box. `rm -rf ~/r10try_t`.

### Confirm T4: with every place taken File > `Open` says the sentence, with no box, and stays in the tab in front

What it does now: where another tab shows the sheet asked for and no tab can be made, File >
`Open` (with `open_in_new_window` on) says `New window or tab: could not open one, every
place is taken (close a window or tab first)` and nothing else happens. It does not go to the
tab that shows the sheet. Before: the box `Already open` first, twice when answered `OK`;
`Cancel` said nothing and stayed, `OK` said the sentence. The alternative: go to the tab that
shows the sheet, as File > `Open selected schematic in new window` does in a full house.
A recent-file entry does the same as File > `Open` (the sentence, no box, the tab in front
stays; before: the box once): measured off screen by row T2075-B5 of
`test_refusal_before_already_open_2075`, which runs the entry's own command. It is not a
step here: with `--norecent` the copy is not under File > `Open recent`, and an entry of that
name in your own list is the tree's bench.
Steps:
1. S0. Second terminal: `cp tb_bandgap.sch ~/r10try_t/other.sch`.
2. Press the ` + ` at the end of the tab row until it makes no more tabs: nineteen presses
   make a tab each (twenty tabs; the row cuts their names), the next one makes none and the
   Command window reads the sentence above.
3. Click the last tab (an untitled sheet). In the Command window type `xschem load
   $env(HOME)/r10try_t/other.sch` and press Enter: that tab shows `other.sch`.
4. Type `set open_in_new_window 1` and press Enter. File > `Open`: in the dialog `Load file`
   type the bench's whole path (`/home/<you>/r10try_t/tb_bandgap/schematic/tb_bandgap.sch`;
   the first tab shows it) in the field ` File:` and press `OK`: no box; the Command window
   reads the sentence; `other.sch` stays in front.
5. Type `set open_in_new_window 0` and press Enter. File > `Quit Xschem`: xschem ends with no
   box. `rm -rf ~/r10try_t`.

### Confirm T5: a block's tab that went up to the bench and came down again, with no edit, still asks at Ctrl-w

What it does now: the tab closes without a word only while it never went up to the bench. A
tab that did asks, as before, even when nothing was edited there (the editor does not compare
the two tabs' sheets). The alternative: it closes without a word while the other tab holds
the bench, whatever the tab looked at (item E's mark would give that at the join).
Steps:
1. S0, S1, S2.
2. In the block's tab press Ctrl-e: the tab shows the bench, `tb_bandgap.sch*`, with `V4`
   gone (two tabs read `tb_bandgap.sch*`).
3. Click `x1` and press Ctrl-x: the tab shows `bandgap.sch (read-only)` again.
4. Press Ctrl-w: the box `Ask Save` reads `Schematic "tb_bandgap.sch" has unsaved changes.` /
   `Save changes before closing?`. Press `Cancel`: both tabs stay.
5. Ctrl-w again, `No`: the tab closes; the first tab reads `tb_bandgap.sch*`. File > `Quit
   Xschem`, `No`: xschem ends. `rm -rf ~/r10try_t`.

### Confirm T6: the first words of the refusal name the door

What it does now: the refusal about the autosave file begins `Open in new window: not going
down.` at File > `Open selected schematic in new window` (item E's refusal at that entry
begins so too), `Descend: not going down.` at the Descend form's `New tab` and `New window`
and at the key Ctrl-x, and `Descend symbol: not going down.` at the form's door into a symbol
view. The status line's short form begins `Not going down:` at all of them. Not every refusal
of that File menu entry begins with its name: the one for a device that is no block begins
`Descend:` (card T3, step 4), as it did. Before this item's repair pass every door's refusal
about the autosave file began `Descend:`. The alternative: one first word at every door.
Steps: card T1, steps 1 to 5 (the File menu's entry, then the form's two doors); for the key,
card T9, step 7 (Ctrl-x there reads `Descend: not going down. ...`). The symbol view was not
driven by hand (row A8 of `test_refusal_before_already_open_2075`).

### Confirm T7: Ctrl-w in the block's tab is silent in three more states than the card drove

What it does now: the rule is "another tab holds the bench with its edits, and this tab holds
nothing of its own above the block". It also holds, and the tab closes with no box, when (a)
the first tab saved the bench and edited it again, (b) the first tab itself went down into
the block, (c) the autosave was switched off after the door. Before: a question in each.
Steps:
1. S0, S1, S2.
2. (a) Click the first tab; File > `Save` (the title loses its `*`); click `V3`, Delete (`*`
   again). Click the second tab; Ctrl-w: no box, the tab is gone. Second terminal, `ls -l`:
   `tb_bandgap.sch` has the time of the save, `tb_bandgap~.sch` the time of the second edit.
3. (b) Click `x1`; File > `Open selected schematic in new window`; `OK`. Click the first tab;
   click `x1`; Ctrl-x (the first tab shows `bandgap.sch (read-only)`). Click the second tab;
   Ctrl-w: no box, the tab is gone. In the first tab Ctrl-e: `tb_bandgap.sch*`, `V4` and `V3`
   gone.
4. (c) Click `x1`; File > `Open selected schematic in new window`; `OK`. In the Command
   window type `set autosave_backup 0` and press Enter. Click the second tab, then an empty
   place of its sheet (the keyboard is on the Command window after the typed line); Ctrl-w:
   no box, the tab is gone; the first tab reads `tb_bandgap.sch*`. Type `set autosave_backup
   1` and press Enter.
5. File > `Quit Xschem`, `No`: xschem ends (the copy's bench is as step 2 saved it, without
   `V4`). `rm -rf ~/r10try_t`.

### Defect T8 (older, not built): with a place free File > `Open` on a sheet another tab shows asks `Already open` twice

What it does: with the setting `open_in_new_window` on, File > `Open` of a sheet that another
tab shows asks the box `Already open`, and after `OK` asks the same box again; after the
second `OK` the sheet opens in a new tab. The Open command asks, and the command it then runs
asks again. The same on the code before this round.
Steps:
1. S0. Second terminal: `cp tb_bandgap.sch ~/r10try_t/other.sch`.
2. Press the ` + ` once (a second tab, untitled). In the Command window type `xschem load
   $env(HOME)/r10try_t/other.sch` and press Enter: that tab shows `other.sch`.
3. Type `set open_in_new_window 1` and press Enter. File > `Open`: in the dialog `Load file`
   type the bench's whole path in ` File:` and press `OK`: the box `Already open` reads
   `tb_bandgap.sch is already open in another tab or window. ...`; `OK`: the same box again;
   `OK`: a third tab opens on `tb_bandgap.sch`.
4. Type `set open_in_new_window 0` and press Enter. File > `Quit Xschem`: xschem ends with no
   box. `rm -rf ~/r10try_t`.

### Defect T9 (older, not built): a second tab beside the first tab's autosave file is told `File > Save`, which removes that file

What it does: a second tab on the bench that a hand makes with File > `Open selected
schematic in new window` and Ctrl-e holds the first tab's edit. When the autosave file is
read-only and the tab makes an edit of its own, the edit's sentence and all three doors name
`File > Save`; following it writes the cell from the second tab and removes the autosave
file, while the first tab still reads `*` and its edits live in its window only. The same on
the code before this round and on item E's build; the join may cure the doors (it needs item
E's test of whose file it is).
Steps:
1. S0, S1, S2.
2. In the new tab press Ctrl-e: it shows the bench, `tb_bandgap.sch*`, with `V4` gone.
3. Second terminal: `chmod a-w tb_bandgap~.sch`.
4. In that second tab click `V1` and press Delete. The Command window reads
   `'tb_bandgap.sch': the autosave file of this edit could not be written: tb_bandgap~.sch in
   <home>/r10try_t/tb_bandgap/schematic is read-only. This edit and the ones after it are in
   the window only, and a crash would lose them. To keep them: File > Save (the save removes
   that file, and the next edit makes a new one); or make that file writable, and the next
   edit writes it.`
5. Click `x1`; File > `Open selected schematic in new window`: no box; `Open in new window:
   not going down. ... File > Save first, or make that file and its folder writable, then go
   down again. ...`.
6. Click `x1`; `e`; `New tab`; `OK`: the same sentence beginning `Descend:`.
7. Click `x1`; Ctrl-x: the same sentence beginning `Descend:`.
8. File > `Save` in that tab: its title loses the `*`; second terminal, `ls -l`: the cell is
   written (smaller: neither `V4` nor `V1` in it) and `tb_bandgap~.sch` is gone.
9. Click the first tab: it still reads `tb_bandgap.sch*`, with `V1` on the sheet and `V4`
   gone; its edits are in no file.
10. File > `Quit Xschem`, `No` at the question about the first tab's bench: xschem ends.
    `rm -rf ~/r10try_t`.

## Gaps I know of

- In the user's form the cards drove, as typed: 2075 at its three doors with both cures (T1),
  2077 at Ctrl-w and File > `Close schematic` (T2) and in three more states (T7), the full
  house at File > `Open` (T4; the recent-file entry by its row only). Not driven in the user's form: the door from a second tab
  opened on the saved bench (2076's met case: the fixture's rows C3, C4 and the reader's
  probe); a read-only library (rows R1 to R4 only); the tab menu's `Close tab` (row K6 only);
  the form's door into a symbol view (row A8 only); separate windows in a full house.
- Not driven at all: File > `Open` (setting on) from an untouched untitled tab in a full
  house; the autosave off before the door at 2077; something in hand at the silent close (a
  wire begun, a symbol being placed: by reading it goes with the tab).
- Row C1b follows C1 in one tab (after a walk); the second press alone, with no walk before,
  is not a row of its own.
- A level that is copied from the tab the door was pressed in (the door pressed one level
  down) is marked by `copy_hierarchy_data()`; no row drives a door pressed inside a block.
- The two ways out the sentence about the other tab names were followed by the reader
  (`/home/analog/gbs15/R10/Tv/probe/p4.tcl`, CUREA, CUREB), not by me.
- In the first cut one build of one file (`save.c`, a few seconds) was started while the load
  read 14.24. In the repair pass every start waited while the load stood at 14 or above.

## Findings

### F1 LOW (older, beside the item): File > `Open` with `open_in_new_window` on asks `Already open` twice with a place free
`ask_new_file()` asks, and `xschem load_new_window`, which it then runs, asks again. Seen in a
full house on the Before build (row B6: asked 2); with a place free the same two lines run
(read, not driven). Not cured: the card names the full house.

### F2 LOW (older, beside the item): the sentence of an edit in a second tab names `File > Save`, which removes the first tab's autosave file
`logs/words.log`, line `W2 the second tab's own edit said`: `... To keep them: File > Save (the
save removes that file, and the next edit makes a new one) ...`, said in a second tab beside
the first tab's read-only autosave file. The way down and now the doors speak of the other
tab there; this sentence (issue 1992's) does not. 2076, Open 1.

### F3 LOW (older): `test_cadence_descend_newwin_ro` reports nothing
`NORESULT (exit 0 -- binary never reported)` on both arms and on the Before build. It is not
registered.

## What the driver must decide

1. The cards under `## Cards`: two looks (T1, T2), five confirms (T3 to T7), two older
   defects (T8, T9).
2. At the join with E: the two marks and E's row D5 (it turns with T); the first words of
   E's refusal at the Descend form's doors (T's `newwin_refused_first` hands the door's word
   in, `newwin_foreign_refusal` has its own); the second tab made by the door and Edit > `Pop`
   (the reader's F2, card T9), which needs E's test of whose file it is.
3. At the join with J: the block edited in its tab (the reader's F3, second half): whether
   the bench is left out of Ctrl-w's questions there.

## Files changed (`git status --short`, not committed)

```
 M src/action_registry.tcl
 M src/actions.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M doc/claude/TEST_LESSONS.md
 M tests/headless/test_autosave_sentence_names_the_cause_1992.tcl
 M tests/headless/test_close_other_window_1720.tcl
 M tests/headless/test_doors_count_places_first_2000.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2075-the-refusal-comes-before-the-already-open-box.md
?? doc/claude/issues/2076-one-set-of-words-for-a-second-tab-beside-a-file-that-cannot-be-written.md
?? doc/claude/issues/2077-ctrl-w-in-a-blocks-tab-closes-without-a-word-while-another-tab-holds-the-bench.md
?? doc/claude/left_1915_batch/receipts/R10-T-fix.md
?? tests/headless/test_block_tab_closes_without_a_word_2077.tcl
?? tests/headless/test_one_set_of_words_second_tab_2076.tcl
?? tests/headless/test_refusal_before_already_open_2075.tcl
```

## Last runs (the last build and the last Tcl; each suite once per arm, one at a time)

Without a display (`logs/final-nogui.summary`): 18 of 18 `PASS`:
`test_refusal_before_already_open_2075` (17 checks), `test_one_set_of_words_second_tab_2076`
(9), `test_block_tab_closes_without_a_word_2077` (12), `test_doors_count_places_first_2000`,
`test_autosave_sentence_names_the_cause_1992` (25), `test_level_file_of_another_session_1999`
(57), `test_way_down_refused_stays_1982` (41), `test_descend_refused_without_autosave_1951`
(49), `test_block_beside_bench_question_1961` (3), `test_alt2_new_tab_and_menu_keys_1981` (6),
`test_issue_stamp` (102), `test_home_isolation` (123), `test_startup_quiz` (504),
`test_ase_saved_results_1705` (79), `test_registered_banner_1626` (10),
`test_fluid_capture_1817`, `test_ase_simchoice_1395` (31), `test_no_untitled_litter` (21).

On a display (`logs/final-disp.summary`): 16 of 16 `PASS`: the three new suites (22, 10, 13
checks), `test_doors_count_places_first_2000`, `test_autosave_sentence_names_the_cause_1992`
(32), `test_level_file_of_another_session_1999` (87), `test_way_down_refused_stays_1982` (48),
`test_close_other_window_1720` (137), `test_descend_refused_without_autosave_1951` (53),
`test_block_beside_bench_question_1961` (17), `test_alt2_new_tab_and_menu_keys_1981` (41),
`test_quit_asks_first_1978` (38), `test_startup_quiz` (589), `test_issue_stamp` (102),
`test_home_isolation` (123), `test_no_untitled_litter` (21).

With the action log on (`run_suites.sh --logdir`, `logs/final-*-logdir.log`):
`test_refusal_before_already_open_2075` `PASS` (22 checks), `test_one_set_of_words_second_tab_2076`
`PASS` (10 checks).

One red on the way, made by this item and repaired: `test_startup_quiz` without a display,
3 failed (`logs/last-test_startup_quiz-nogui.log`): two of my texts over the bank's budget, and
two older questions whose proofs quote the line `if(write_backup_leaving()) return 1;`, which
my first cut had changed. The line stands again (`else if(write_backup_leaving()) return 1;`)
and the texts are shorter; a lesson is in `doc/claude/TEST_LESSONS.md` (section 2), with two
more in section 4.

Waited for the load: 60 seconds recorded by the runner (one wait in `logs/fam-nogui.summary`);
the single command lines did not record theirs. `check_lists.tcl`: both
lists end with `test_no_untitled_litter`, no duplicates, the quiz bank complete.
`tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.

The cure the refusal of 2075 names (`File > Save first, or make that file and its folder
writable, then go down again`) is followed by rows D5 and D8 of
`test_autosave_sentence_names_the_cause_1992` through the same door, with this item's check in
front of it: green on both arms. The two ways out the sentence about the other tab names
(2076) were not followed by hand in this pass (issue 1992's Limits say which one was).
