# Eleventh round, item B: two tabs on one bench, the autosave file and its words (issues 2099 to 2103)

Copy `/home/analog/g11b` (a linked worktree at `ce551a8a6`), nothing committed. The code
before the round is `/home/analog/g11o` (read only; "Before" below). Probes, logs and the
rehearsal are in `/home/analog/gbs15/R11/B/` (`probe/`, `logs/`, `reh/`). Started 01:08:17
on 10 December 2026 by `date`. Item A (issue 2096, `/home/analog/g11a`, `869f72d03`) is NOT
in this copy: `## Join` says where the two meet.

All five numbers are used: 2099, 2100, 2101, 2102, 2103.

## Procs and C functions changed or added (full names, for the join)

`src/save.c`
- `sheet_same_file()` (new, static): one spelling, or `backup_same_file()` on the two
  autosave names (`backup_file_name()` of each). Issue 2101.
- `sheet_edits_held_elsewhere()` (changed): its two `!strcmp(c->sch[..], file)` ask
  `sheet_same_file()`. Its three callers (`carried_levels_release()`, `carried_level()`,
  `carry_check()`: `also`) are not touched. Issue 2101.
- `autosave_file_is_another_tabs()` (new, exported in `src/xschem.h`): would the way down
  from this sheet speak of another tab? The two tests `carry_check()` makes (`also`, `held`).
  Issue 2099.
- `backup_being_taken` (new, static variable) and `load_backup_as()` (changed: sets it
  around its `load_backup_as_1()` call). Issue 2099: the tab a door gives the sheet holds no
  edit of its own yet and keeps today's sentence.
- `drop_owned_backup()` (changed): the file goes only when no other tab or window relies on
  it (`!backup_claimed_elsewhere(xctx->backup_owned) &&` in front of its condition). Issue
  2100.
- `window_shows_tabs()` (new, static) and `level_backup_return()` (changed: a local `bwho`,
  the three `brief` lines and `swhat`). Issue 2102.

`src/actions.c`
- `set_modify()` (changed: one `tclsetvar("autosave_failed_tab", …)` after the two lines
  that set `autosave_failed_why` and `autosave_failed_sys`). Issue 2099.
- `descend_busy_say()` (new, exported in `src/xschem.h`). Issue 2103.

`src/scheduler.c`: the `descend` arm and the `descend_symbol` arm of `xschem_cmds_d()`, one
call each in the branch that answers `busy`. `src/callback.c`: `handle_key_press()`, the
`e` arm and the `i` arm. Issue 2103.

`src/xschem.tcl`
- `autosave_failed_tab_way` (new), `autosave_failed_words` (a fourth argument `tab`),
  `autosave_failed_short` (a second argument `tab`), `autosave_failed_say` (reads
  `::autosave_failed_tab`). Issue 2099. **The proc that holds the words of the sentence with
  no other tab (`File > Save`), which the user's other tree refuses, is
  `autosave_failed_words`** (its short form: `autosave_failed_short`); untouched for that
  case (row C1, C3).
- `descend_busy_words` (new), `descend_busy_say` (new). Issue 2103.

`src/ase.tcl`: `ase::campaign_wait` (two lines: `::ase::campaign_wait_win` set after
`xschem wait_mark`, unset after the `vwait`). Issue 2103.

`src/startup_quiz_bank.tcl`: five questions. `tests/run_regression.tcl`: four entries in
each list. Tests: four new suites, one group in issue 2041's suite, two suites turned.

NOT touched: `carry_check()`, `load_backup_as_1()`, `backup_note_identity()`,
`save_schematic()`, `clear_schematic()`, `go_back()`, `hierarchy_ask`, `quit_ask_all`,
`ask_save`, `ask_new_file()`, any proc of a door (Quit, Ctrl-w, the way up's road), when the
autosave file is written.

## Join

Read A's `## Join` first. Functions and files both items changed:

1. **`level_backup_return()` (`src/save.c`)**. A: a local `told` and one line in its
   `if(ok)` block. Mine, all apart from A's lines:
   ```
   +  const char *bwho;   /* issue 2102: the word of the short forms */
   ...
   +  bwho = (tab || window_shows_tabs()) ? "tab" : "window";      (after `who` is set)
   -    swhat = tab ? "is another tab's" : "is not this window's";
   +    swhat = tab ? "is another tab's" : !strcmp(bwho, "tab") ? "is not this tab's" : "is not this window's";
   ```
   and `who` → `bwho` as the argument of the three `my_snprintf(brief, …)` calls. `who` and
   the whole sentences (`msg`) are as they were. `window_shows_tabs()` is a new function in
   front of the function's comment block.
2. **`handle_key_press()` (`src/callback.c`)**. A: the Ctrl-s arm. Mine: the `e` arm and the
   `i` arm, one line each:
   `if(xctx->semaphore >= 2) { descend_busy_say("Descend"); break; } /* issue 2103 */`
   (and `"Descend symbol"`).
3. **`drop_owned_backup()` (`src/save.c`)** is mine alone, but `clear_schematic()`, which A
   changed (one call before `cancel=save(1, 0);`, one line after the typed line), calls it.
   Nothing to join by hand; rows K1 to K3, N1 to N3 of issue 2100 must be run on the merged
   code (a clear that A's stopped save stopped never reaches `drop_owned_backup()`).
4. **`src/xschem.h`**: two `extern` lines of mine (`autosave_file_is_another_tabs`, after
   `drop_owned_backup`; `descend_busy_say`, after `descend_set_error`).
5. **`src/startup_quiz_bank.tcl`**: my five questions stand after
   `way-up-short-form-pointer-first`; two new topics, `Two tabs, one autosave file` (4) and
   `While a campaign runs` (1). A's questions: read its Join for their topics; the cap is
   per topic, so the two do not add up unless A used one of these two names.
6. **`tests/run_regression.tcl`**: four entries of mine in each list, before
   `"headless/test_no_untitled_litter"]`. Run `check_lists.tcl` on the merged copy.
7. **`src/ase.tcl`** `ase::campaign_wait`: two lines; A did not change it.

8. **Item D, issue 2111** (the Descend form's command pressed while the window is busy
   says `Close the dialog of the command under way first, or let it end` when the target is
   a new tab or window). The form's OK reaches the dispatcher's `descend` arm
   (`hi_descend_finish`): while a point of a campaign holds the window, that arm now says
   MY sentence. Where both hold at one press (a point runs AND the form's target is a new
   tab or window) D's words name a dialog where the cause is a point: the join reads which
   of the two speaks, and D's rows that pin silence at the dispatcher while the window is
   busy must set no campaign (my sentence needs `::ase::campaign_wait_win`, so a row that
   marks the window busy with `xschem wait_mark` alone still reads silence: row U3).

No door proc is changed: not `hierarchy_ask`, `quit_ask_all`, `go_back()`,
`close_schematic_window`, `ask_save`, `ask_new_file()`, `save_schematic()`,
`load_schematic()`, `load_backup_as_1()`, `backup_note_identity()`, `copy_hierarchy_data()`.

**A's box and my rows.** A's question is asked through `ask_save` and only by hand
(`save_saved_elsewhere_ask` answers `unasked` under `--pipe` and where the line was not
typed by hand). Rows A4 and A5 of issue 2099 save under `--pipe`: not asked. Rows K1, K2,
N1, N1f, N2 and N3 of issue 2100 run as a line typed by hand (the suite's `typed`:
`::cli_opt_pipe` 0 and the typed mark), so A's box CAN be asked there; only N3 saves (`Yes`
at `save file?`), no other tab saved the cell before it, and the suite's stub of `ask_save`
holds a second `yes` and takes any box. The B2101 rows close a tab and save nothing.
**A's box and my cards' hand steps**: on none as written. Issue 2099's first way (File > `Save` in the other tab, then
File > `Reload` here) and second way (close the other tab with `No`, then File > `Save`
here) each hold ONE save of the cell, and A's box comes at a SECOND tab's save after
another tab saved. A hand that leaves the ways (File > `Save` in the second tab after the
first tab saved, without `Reload`) meets A's box (`Another tab or window of this xschem has
saved '<cell>' since this tab read it.` / `Save this tab's sheet over it?`): that is A's
road and fits the sentence ("only one of them can keep the sheet"). NOT MEASURED: A's code
is not in this copy; the merge runs my four suites and issue 2041's on the merged build.

**The last clause of issue 2099's words** ("A save here while the other tab is open removes
that autosave file, and the other tab's edits are then in its window only") is the way
down's own (`carry_check()`); it was measured on Before by probe `m1` (`logs/m1_o.log`).
A changed `save_schematic()`: the merge reads once that a save still removes the file there.

## What is built

### Issue 2099 (`other-tab`): the sentence of an edit speaks of the other tab

Before (`logs/m1_o.log`): the bench edited in the first tab, its block opened in a second
tab, the way up there, the autosave file read-only, an edit in the second tab: the Command
window names `File > Save (the save removes that file …)` and the status line says
`Autosave file is read-only: File > Save.`; following it removes the file the first tab
relies on (the first tab keeps its `*`; its edit is then in its window only).

Now: where the way down from the sheet would speak of another tab
(`autosave_file_is_another_tabs()`, the two tests of `carry_check()`), the sentence keeps
its cause (`tb~.sch in <folder> is read-only.` …) and then says the way down's own words,
word for word (row A2 holds the two against each other): `That file holds the edits of
another tab or window of this session on the same sheet. Two tabs on one sheet do not keep
their unsaved edits apart, and only one of them can keep the sheet: either save in the other
tab and take its sheet here (File > Reload, which gives up this tab's edits), or close the
other tab without saving and then File > Save here. A save here while the other tab is open
removes that autosave file, and the other tab's edits are then in its window only.` Status
line: `Autosave file is read-only: save in the other tab and Reload here, or close it and
Save here.` The edit is not stopped (row A3). With no other tab: as before, `File > Save`
(rows C1, C3). A full disk, a link and a folder under the file's name keep their own ways
(row C2).

### Issue 2100 (`keep-file`): a clear leaves the autosave file while another tab relies on it

Before (`logs/m1_o.log`): two tabs on one bench (the first went down with its edits in the
autosave file, the second went up to the bench), the sheet cleared in the second tab by
typed `xschem clear` (`No` at `save file?`), `xschem clear force` or File > `Clear
Schematic` (`No`): the autosave file is gone; the first tab comes up to the bench as it was
saved, no `*`, nothing said.

Now: `drop_owned_backup()` leaves the file while `backup_claimed_elsewhere()` says another
tab or window relies on it. By each of the three doors the file stays byte for byte, the
cleared tab is an empty untitled sheet, `u` there brings nothing (every clear empties the
undo list: kept), and the first tab's way up shows the bench WITH its edits and its `*`
(rows K1 to K3); its next edit is in the file with the ones before (K1b to K3b). With no
other tab the clear removes the file as before (N1, N1f). `Yes` at `save file?` is a save
and removes the file, as every save does (N3). `clear_schematic()` is not touched.

### Issue 2101 (`build`): two spellings of one bench are one sheet

`sheet_edits_held_elsewhere()` compared the two paths as spelled. It now asks
`sheet_same_file()`: one spelling, or issue 2041's `backup_same_file()` on the two autosave
names. That one function is what the three places of the join's receipt call (the silent
close `carried_levels_release()`, the close with the block edited `carried_level()`, the
way down's `also` in `carry_check()`), so the three are cured in one place and nowhere else
is touched. Rows `B2101-S1`, `S1b`, `S2`, `S3` are on issue 2041's test sheet
(`tests/headless/test_two_spellings_one_file_2041.tcl`, its linked-folder fixture; display
arm only, as that suite is). **No suite of its own**: the card says "a row on issue 2041's
test sheet".

### Issue 2102 (`tab`): the way up's short form says `tab`

Before (`logs/m1_o.log`), in the first tab AND in a second tab of a window with tabs: `See
the Command window: 'tb.sch' shows this window's own edits; its autosave file is not this
window's.` Now `level_backup_return()` takes the word of its three short forms from
`window_shows_tabs()` (the main window, `.tabs` there): `… shows this tab's own edits; its
autosave file is not this tab's.` (rows W1 first tab, W2 second tab, W3 the file gone). A
window of its own and the main window with the strip taken down keep `this window's` (W4,
W5). The whole sentence in the Command window is as it was (open card 2102-1).

### Issue 2103 (`true`): a way down pressed while a point runs says the true reason

**The card's `Today` is not what the code does** (finding F2): on Before, a way down pressed
while a point runs is not entered and says NOTHING; what the user read (`Not going down:
File > Save first (autosave file not writable).`) is the line of the refusal BEFORE the
point began, still standing in the status line (`logs/m2_o.log`).

Now, in the window that a campaign's wait holds busy (`::ase::campaign_wait_win`, set by
`ase::campaign_wait`): the way down is still not entered (answer 0, `descend_error` =
`busy`), and
- status line, at every press: `Not going down: a point of a campaign is being run again.
  Wait for it to end, then go down again.` (for a campaign under way: `Not going down: a
  campaign is running. …`);
- Command window, once for the point: `Descend: not going down. A point of a campaign is
  being run again in ASE-L, and the schematic window stays where it is until the point has
  ended: wait for it to end, then go down again. Nothing was changed.` (`A campaign is
  running in ASE-L, … until the campaign has ended …`);
- session log: one comment (`# not going down while a point of a campaign runs: xschem
  descend`) and no live line of a way down. Before, a way down run through the session
  log's wrapper (`menu_action_logged {xschem descend -fallback}`, as the command palette
  runs the action table's `edit.push_schematic`) left a live `xschem descend -fallback` and
  a replay went down where the session stayed (`logs/m3_o.log`, row L2). Measured by
  calling the wrapper; the palette's own pick and a line typed in the Command window were
  not driven. Ctrl-x of the user's keys left no line Before and leaves the comment now.

Doors: the dispatcher's `descend` and `descend_symbol` (Ctrl-x and Ctrl-y of the user's
key set, the OK of the Descend form through `hi_descend_finish`, Edit > `Push symbol`, the
toolbar's `Push schematic` button, the command palette, the typed command) and the key arms
`e` and `i` of `handle_key_press()`. The plain key `e` and Edit > `Push schematic` open the
Descend form (`hi_descend`, a Tk binding: measured in the rehearsal), so the `e` arm is
reached by a remapped key (`hi_descend_set_key`) and by `xschem callback`; the `i` arm is
the stock key. A window busy for another reason says nothing, as before (rows U3, U3b;
open card 2103-1).

### Tip-of-the-day questions (five)

`edit-beside-other-tabs-autosave-file`, `clear-leaves-other-tabs-autosave-file`,
`way-up-short-form-says-tab`, `two-spellings-silent-close` (topic `Two tabs, one autosave
file`), `way-down-while-a-point-runs` (topic `While a campaign runs`). `test_startup_quiz`
is green with them.

### Papers

Issue files 2099 to 2103 (What it does now, Limits, Open, Suite; `tclsh
tests/headless/issue_stamp.tcl` → `ISSUE-STAMP: ok (0 problems)`). One line each in issue
2042 (the word since issue 2102) and under issue 2076's Open 1 (`Built as issue 2099`);
their stamps untouched. `NUMBERING.md` not edited.

## Rows and how each was seen red

Each new suite was run on Before with `XSCHEM=/home/analog/g11o/src/xschem` (that binary
reads its own Tcl), display arm unless said (`probe/suite.sh <arm> <suite> <log> o`).

| suite | rows red on Before | rows green on Before (what must stay) |
|---|---|---|
| `test_edit_beside_other_tabs_file_2099` | A1, A2, B1; group C stopped at `::autosave_failed_tab` (no such variable there) | A3, A4, A5, B2 and the fixture's two |
| `test_clear_leaves_other_tabs_autosave_2100` | K1, K1b, K2, K2b, K3, K3b, N2 | N1, N1f, N3 |
| `test_two_spellings_one_file_2041` | B2101-S1, S1b, S2, S3 | its seven older rows |
| `test_way_up_short_form_says_tab_2102` | W1, W2, W3 | W0, W4, W5 |
| `test_way_down_while_a_point_runs_2103` | display: U1, U2, P1, P2, P4; `--logdir`: also L1, L2 (`RESULT: 7 FAILED (6 passed)`) | the other six, U3, U3b, U4 and P3 among them |

Rows turned, not new: four expected short forms of
`test_level_file_of_another_session_1999` and five of `test_way_up_short_form_2042` read
the word by the arm (`b2102`: `tab` with a display, `.tabs` and the main window; else
`window`). They would be red on the changed build as they stood; that is the card's change.

Row L2 was first green on Before for the wrong reason (the block selected by script: the
selection was not in the log, so the replayed way down had nothing to go into); it now
selects by a click through `xschem callback`, and is red on Before.

## Decisions that are the user's

Open cards (not built; the narrow reading is built):

- **2099-1** a tab that takes the bench itself from the file with no edit of its own
  (`xschem load_backup`, row B2) says today's words (the file and `File > Save`) when it
  takes the sheet; the tab of the card's own door (the block opened in a new tab, Edit >
  `Pop`, the file read-only before the `Pop`) says the OTHER-TAB words when it takes the
  sheet, as its way down does. In both the tab's first own edit says nothing new (the
  sentence is said once while the sheet is ahead of its file). The other option: say the
  tab's words once more there. Issue 2040's Open 3 (one line of edits in two tabs) is the
  user's: not built.
- **2099-2** beside a cell whose own file cannot be written the two ways still end with
  `File > Save here`. The other option: the way down's own save words.
- **2099-3** (confirm) the short form keeps the cause in front (`Autosave file is
  read-only:`) and then the way down's two ways. The other option: the way down's short
  form alone. Undo: `autosave_failed_short`.
- **2100-1** a clear typed inside a block's tab still asks about the bench the tab only
  carries (issue 2077's rule is a close's; `rule 2077` is open). Not built.
- **2100-2** no sentence about the file that stays. The other option: one line in the
  Command window at such a clear.
- (The confirm card that stood here, "another tab relies on it" as
  `backup_claimed_elsewhere()` alone, is replaced by repair pass 1: the test is narrower
  now. See cards `2100-3`, `2100-4` and `2100-5` in `## Repair pass 1`. Issue 2040's Open 2
  still holds: a tab whose record says the file holds ANOTHER tab's sheet does not rely on
  it.)
- **2102-1** the whole sentence in the Command window still says `This window shows …` and
  `gives up this window's edits` in a tab. The card names the short form: not built.
- **2103-1** a way down pressed in a window busy for another reason (its own dialog, a wait
  of another feature) says nothing, and a way down run through the log's wrapper still
  leaves a live line in the session log there (finding F1).
- **2103-2** `Stop` is not named in the sentence ("wait for it to end").
- **2103-3** the earlier refusal's line stays in the status line after the file can be
  written again, until something else is said there (it is what the card read); and the new
  line stays after the point has ended, until the next line. The other option: lift a
  refusal's line when its cause is gone.
- **2103-4** (confirm) the Command window is told once per point, the status line at every
  press; the sentence is said only in the window the campaign's wait holds.
- **A look is owed** for each of the four things a designer sees (2099, 2100, 2102, 2103):
  see `## Cards` and `## The last run` for what was driven off screen in the user's form.

## Cards

Every card starts from these lines, typed in a terminal at the root of the tree (they make
a copy of the bench to try on; `reh/lines.txt`, as rehearsed), and ends with `rm -rf
~/r11try_b` after File > `Quit Xschem`:

```
rm -rf ~/r11try_b
mkdir -p ~/r11try_b && cp -r sky130A ~/r11try_b/
ln -s "$PWD/src" ~/r11try_b/src && ln -s "$PWD/xschem_libs_newsym" ~/r11try_b/xschem_libs_newsym
cd ~/r11try_b && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent --netlist_path ~/r11try_b/netlist
```

The autosave file of the bench is then
`~/r11try_b/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`.

**B1 (issue 2099): an edit in a second tab beside the first tab's read-only autosave file.**
- Before: the Command window named `File > Save`, which removes the file the first tab
  relies on.
- Now: the sentence names the two ways of two tabs on one sheet.
- To try: click V4, press Delete. Click the block x1; File > `Open selected schematic in new
  window`; `OK` at `Already open`. In the new tab: Edit > `Pop` (the bench comes, with `*`).
  In a terminal: `chmod a-w` on `tb_bandgap~.sch` beside the bench. Click V1, press Delete.
  Read the Command window and the status line. Click x1, Ctrl-x: the way down says the same
  two ways. Then the first way: click the first tab, File > `Save`; click the second tab,
  File > `Reload`, `Yes` at `Are you sure you want to reload?`: both tabs show the saved
  cell, no `*`, no autosave file.
- The other option: as before (`File > Save`). Undo: the `tab` argument of
  `autosave_failed_words`.

**B2 (issue 2100): a clear in the second tab.**
- Before: the autosave file went with the clear and the first tab came up without its edits.
- Now: the file stays while the first tab relies on it.
- To try: click V4, press Delete. Click x1; File > `Open selected schematic in new window`;
  `OK`. Click the first tab; click V3, press Delete; click x1, Ctrl-x. Click the second tab;
  Edit > `Pop`. In the Command window type `xschem clear`, `No` at `save file?` (or File >
  `Clear Schematic`, `No`). Click the first tab; the pointer on the sheet, Ctrl-e: the bench
  comes with both edits and `*`.
- The other option: as before. Undo: the condition in `drop_owned_backup()`.

**B3 (issue 2102): the way up's short form.**
- Before: `… shows this window's own edits; its autosave file is not this window's.`
- Now: `… shows this tab's own edits; its autosave file is not this tab's.`
- To try: click V4, press Delete; click x1, Ctrl-x. In a terminal copy the bench's file over
  `tb_bandgap~.sch` (what another xschem's write does). Ctrl-e; read the status line.
- Undo: `bwho` in `level_backup_return()`.

**B4 (issue 2103): a way down pressed while a point is run again.**
- Before: nothing was said at the press; the status line still held the earlier refusal.
- Now: `Not going down: a point of a campaign is being run again. Wait for it to end, then
  go down again.` and one sentence in the Command window.
- To try: the steps of card O4 of the tenth round (a campaign of two points; click V4,
  press Delete; click x1, Ctrl-x; `chmod a-w` on the autosave file; Campaign Results, a row,
  `Re-run Point`; while it runs `chmod u+w`, click x1, Ctrl-x). Read the status line and the
  Command window; when the point has ended, Ctrl-x goes down.
- Undo: the two calls of `descend_busy_say()` in `src/scheduler.c` and the two in
  `handle_key_press()`.

## Gaps I know of

- **A's code is not beside mine.** Nothing here was run on a merged build.
- Issue 2103: the key `i` (`Descend symbol` by key) is built and not driven by a row; rows
  U1, U2, P1, P2, P4 drive `xschem descend -fallback`, `xschem descend_symbol` and the key
  arm `e` (through `xschem callback`); the Descend form's OK while a point runs was not
  driven (it reaches the same dispatcher arm; item D's ground, `## Join` point 8).
- Issue 2103: a campaign UNDER WAY (not a point run again) is held only by row U2, which
  stands ASE-L's record in (`::ase::campaign_live` written by the row, the window marked
  busy with `xschem wait_mark`); rows P1 to P4 are a real point run again on issue 2087's
  fixture (a stand-in simulator of the fixture, not ngspice).
- Issue 2103: the sentence relies on `::ase::campaign_wait_win` naming the window the wait
  holds. A campaign started from a second window of ASE-L while the schematic window in
  front is another one: read from the code, not driven.
- Issue 2102: `window_shows_tabs()` asks Tcl for `.tabs`; a way up made while the strip is
  being built or taken down was not driven.
- Issue 2100, three tabs (corrected in repair pass 1: the test was the same for any number
  of tabs, the OUTCOME was not): see `## Repair pass 1`, R1. Four and more tabs, and a tab
  of another line that is cleared while a tab of its own line relies on the file too, were
  not driven.
- Issue 2101: without `__unix__` the spelling alone decides (as `backup_same_file()`): not
  built for Windows, not run there.
- Issues 2099 and 2101 together: the sentence of an edit asks `sheet_edits_held_elsewhere()`
  too (through `autosave_file_is_another_tabs()`), so it knows two spellings of one bench by
  the same test; no row drives the sentence through a linked folder.
- The rows of 2099, 2100 and 2102 that need a read-only file skip for a privileged user
  (`skip:` lines; none skipped here).
- Issue 2103: two campaigns waiting at once (two ASE-L sessions): the inner wait's end
  takes `::ase::campaign_wait_win` away, and a press during the rest of the outer one says
  nothing, as before the change. Read from the code, not driven.
- Issue 2103: the new short form, like every refusal's, stands in the status line after the
  point has ended until another line takes its place (the rehearsal read it there; the next
  click's readout replaced it). Card `2103-3`.
- At 1366x768 with the user's saved geometry the main window is taller than the screen: its
  status line is under the screen's lower edge (picture `reh/shots/b2099_1366_edit.png`).
  Not this item's. In a narrow window the new short forms are cut at their end; the whole
  sentence is in the Command window (Limits of issues 2099, 2102, 2103; the second reading's
  F5).
- Time and memory: see `## Time and memory`. The clear, the way up's word and the refused
  press were not timed: each is asked once per clear, once per way up that says the short
  form, once per refused press.

## Findings

### F1 MEDIUM, OLDER: a way down run through the log's wrapper leaves a live line in the session log when the window is busy and the way down was not entered

`menu_action_logged` writes `xschem descend -fallback` whenever the core logged nothing,
and a way down that the busy gate turned away logs nothing. A replay of that log then goes
down where the session stayed (`logs/m3_o.log`: the replay ends at `1 blk.sch`). The doors
that run the way down through that wrapper are the command palette's `Push schematic` (the
action table's `edit.push_schematic`) and, by the same rule, a line typed in the Command
window; measured by calling the wrapper, neither driven by hand. Cured by
this item ONLY where the new sentence is said (a point of a campaign in the window the wait
holds: rows L1, L2). For every other busy cause (a dialog of the window's own, another
feature's wait) it is as it was. Card, not built: `2103-1`.

### F2 LOW (paper): card 2103's `Today` names a refusal that was not made

On Before nothing is said at the press while the point runs; the line the card quotes is the
earlier refusal's, still in the status line. The chosen option ("says the true reason: a
point is running") is built as it reads; the look card should say what the user saw
(`2103-3`).

### F3 LOW, OLDER: a clear typed inside a block's tab asks about the bench the tab only carries

`logs/m4_b.log`: the door's tab still inside the block, `xschem clear` or File > `Clear
Schematic`: `save file?` about `tb.sch`, which that tab only carries. `No` leaves the file
(before and after this item); `Yes` saves the bench from that tab. Issue 2077's rule is a
close's and `rule 2077` is open: card `2100-1`, not built.

## What the driver must decide

1. Whether issue 2101 may stand without a suite of its own (its four rows are on issue
   2041's sheet, display arm only, as the card says).
2. F1: a card for the user (`2103-1`), or a later item.
3. The merge: `level_backup_return()` and `handle_key_press()` are in both items (hunks in
   `## Join`); my four suites, issue 2041's and the two turned suites on the merged build.
4. The look cards B1 to B4 (`## Cards`): a look is owed for each.

## COMMON point 76: what was searched

Read only: `tests/headless/owed.sh show` (a `rule` is open for every issue of 1980 to
2095 that these cards touch; nothing added, nothing cleared); the Open lists of issues 2040
(Open 2: a tab's close removes the file while another tab is below: the clear uses the same
test, so it follows the close, confirm card `2100-3`; Open 3: one line of edits in two
tabs: nothing built that marks or asks a tab with no edit of its own, open card `2099-1`),
2041 (Open 1 Quit under both spellings, Open 2 `Already open` through a link: neither
built), 2077 (Open 1: a close's rule; the clear's question left as it is, card `2100-1`),
2076 (Open 1 is card 2099 itself), 2042, 2087. In repair pass 1 the confirm card that named
`2100-3` here is `2100-5`; issue 2040's Open 3 is named by card `2100-3` (side (a) carried
to the clear as the close has it, not turned); the open defect card `2100-4` (a tab of
ANOTHER line; not built) is none of issue 2040's five open questions (corrected in the
last pass).

## Suites run (the changed build; `probe/runfam.sh`, verdict lines in `/home/analog/gbs15/R11/B/logs/fam_1.txt`)

One run of each, serial, behind the guard; ended 02:01:50 by `date`. Every line is PASS or
a display-only suite's SKIP on `--nogui`; nothing failed, timed out or died. The figure is
the suite's own check count on that arm.

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_edit_beside_other_tabs_file_2099` | PASS 12 | PASS 13 | PASS 13 |
| `test_clear_leaves_other_tabs_autosave_2100` | PASS 12 | PASS 13 | PASS 13 |
| `test_way_up_short_form_says_tab_2102` | PASS 5 | PASS 9 | PASS 9 |
| `test_way_down_while_a_point_runs_2103` | PASS 7 | PASS 12 | PASS 14 |
| `test_two_spellings_one_file_2041` | SKIP (no X) | PASS 11 | PASS 11 |
| `test_level_file_of_another_session_1999` | PASS 58 | PASS 89 | PASS 89 |
| `test_way_up_short_form_2042` | PASS 4 | PASS 6 | PASS 6 |
| `test_tab_way_up_shows_own_bench_2040` | SKIP (no X) | PASS 32 | PASS 32 |
| `test_one_set_of_words_second_tab_2076` | PASS 13 | PASS 15 | PASS 15 |
| `test_block_tab_closes_without_a_word_2077` | PASS 18 | PASS 21 | PASS 23 |
| `test_typed_reload_and_clear_ask_2029` | PASS 11 | PASS 57 | PASS 71 |
| `test_clear_empties_undo_2031` | PASS | PASS | PASS |
| `test_autosave_sentence_names_the_cause_1992` | PASS 25 | PASS 32 | PASS 32 |
| `test_discard_removes_autosave_1980` | PASS 17 | PASS 41 | PASS 41 |
| `test_way_down_refused_stays_1982` | PASS 41 | PASS 48 | PASS 48 |
| `test_ase_campres_above_form_after_point_2087` | PASS 2 | PASS 12 | PASS 12 |
| `test_alt2_new_tab_and_menu_keys_1981` | PASS 6 | PASS 41 | not run |
| `test_autosave_mode_and_new_hidden_file_1990` | PASS 32 | PASS 32 | not run |
| `test_backup_recovery` | PASS | PASS | not run |
| `test_descend_refusal_channel_0251` | PASS | PASS | not run |
| `test_op_values_stay_on_way_up_1953` | PASS 25 | PASS 27 | not run |
| `test_refusal_before_already_open_2075` | PASS 22 | PASS 31 | not run |
| `test_save_written_beside_and_renamed_1974` | PASS 38 | PASS 46 | not run |
| `test_untitled_autosave_1486` | PASS 13 | PASS 13 | not run |
| `test_wait_marks_same_window_1963` | PASS 3 | PASS 15 | not run |
| `test_status_label_follows_tab_2079` | PASS 0 | PASS 12 | PASS 12 |
| `test_close_other_window_1720` | SKIP (no X) | PASS 137 | not run |
| `test_ase_campaign_while_running_1939` | PASS 13 | PASS 22 | not run |
| `test_ciw_interactive_load` | PASS 12 | PASS 12 | not run |
| `test_ase_way_home_words_come_down_2090` | PASS 2 | PASS 16 | PASS 16 |
| `test_ase_way_home_is_asked_1957` | PASS 24 | PASS 29 | not run |
| `test_issue_stamp` | PASS 102 | not run | not run |
| `test_home_isolation` | PASS 123 | not run | not run |
| `test_startup_quiz` | PASS 579 | PASS 664 | not run |
| `test_ase_saved_results_1705` | PASS 79 | not run | not run |
| `test_registered_banner_1626` | PASS 10 | not run | not run |
| `test_ase_simchoice_1395` | PASS 31 | not run | not run |
| `test_fluid_capture_1817` | PASS | not run | not run |
| `test_selflog_grep_guard` | PASS 391 | PASS 391 | not run |
| `test_no_untitled_litter` | PASS 21 | PASS 21 | not run |

The first five are mine (four new suites and issue 2041's with the B2101 rows), the next two
are the turned ones, then the family of the brief, then the suites a grep of `tests/` found
for the procs, C functions and sentences I changed, then the fences.

`skip:` lines of my suites, by arm:
- `--nogui`: `B2102-W0 B2102-W4 B2102-W5 B2102-W9` (the tab strip and a window of its own
  need a display; W1 to W3 hold `this window's` there); `B2103-P1` to `P4`, `P9` (a point
  run again needs ASE-L's windows); `B2103-L1 B2103-L2`; `B2099-C9`, `B2100-N9` (a
  background error is raised only where Tk's event loop runs); `B2101-S1 S1b S2 S3` (issue
  2041's suite is display-only: `RESULT: SKIP (no X)`).
- display: `B2103-L1 B2103-L2` (the session log is read only with `--logdir`).
- `--logdir`: none; rows L1 and L2 ran there.

After that run three suites got one line each (a `skip:` line for `B2099-C9` and `B2100-N9`
without a display; `B2102-W9` named in the skip line that left it out) and the papers
changed. Run again (`probe/runlast.sh`, `/home/analog/gbs15/R11/B/logs/last_1.txt`, ended
about 02:21 by `date`): `test_edit_beside_other_tabs_file_2099` PASS 12 / 13 / 13,
`test_clear_leaves_other_tabs_autosave_2100` PASS 12 / 13 / 13,
`test_way_up_short_form_says_tab_2102` PASS 5 / 9 / 9 (`--nogui` / display / `--logdir`),
`test_issue_stamp` PASS 102 on `--nogui`. No other suite was run again after those edits:
they change no code and no other suite's text.

## The cards driven in the user's form (`reh/typed.sh`, `reh/cards.tcl`, logs `reh/logs/`)

The card's terminal lines as typed (`reh/lines.txt`: a copy of `sky130A` in a throwaway
HOME made from the user's settings as the earlier rounds copied them, the user's start line
with `--norecent`), off screen on a private Xvfb with openbox at 1366x768, the simulator
copy `/home/analog/gbs15/R9/simbin/ngspice` (`set num_threads=2`). Devices by a click and
the Delete key, the way down by a click on x1 and Ctrl-x, the way up by Edit > `Pop`, tabs
by a click, files by the File menu, boxes by their buttons. After each run: nothing new or
changed in the tree's `sky130A`, no autosave file in the tree, the throwaway HOME removed.

- **Issue 2103, card B4** (`reh/logs/b2103_1366.txt`): a campaign of two points (24.8 s);
  V4 deleted, Ctrl-x into the block, `chmod a-w` on the autosave file, a row of Campaign
  Results, `Re-run Point`. While the point ran: the window on the bench, busy, the status
  line still `Not going down: File > Save first (autosave file not writable).` (the card's
  `Today`). After `chmod u+w`, click x1 and Ctrl-x: not entered (`busy`), status line `Not
  going down: a point of a campaign is being run again. Wait for it to end, then go down
  again.`, the whole sentence once in the Command window; pressed again: the status line
  the same, the Command window still one sentence. After the point: not busy; Ctrl-x goes
  down into the block.
- **Issue 2099, card B1** (`reh/logs/b2099_1366.txt`): the sentence and the status line
  with the two ways at the edit in the second tab; Ctrl-x there refused with the same two
  ways (`Not going down: save in the other tab and Reload here, or close it and Save
  here.`); then the first way: File > `Save` in the first tab (the cell holds its edit, no
  autosave file), File > `Reload` in the second (`Yes`): both tabs on the saved cell, no `*`.
- **Issue 2102, card B3** (`reh/logs/b2102_1366.txt`): `See the Command window:
  'tb_bandgap.sch' shows this tab's own edits; its autosave file is not this tab's.`
- **Issue 2100, card B2** (`reh/logs/b2100_1366.txt`): V4 deleted; the block opened in a
  second tab; in the first tab V3 deleted and Ctrl-x into the block; in the second tab Edit
  > `Pop` (the bench with both edits, `*`), `xschem clear` typed in the Command window, `No`
  at `save file?`: the tab is `untitled.sch`, `tb_bandgap~.sch` is still beside the bench,
  `xschem undo` there (by command) brings nothing; the first tab, Ctrl-e: the bench with `*`, V4 and V3 gone from
  the sheet, the saved cell untouched, the autosave file there.
- Not driven in the user's form: File > `Clear Schematic` and `xschem clear force` (rows K2,
  K3 only); issue 2099's second way (row A5 only); a campaign under way (row U2 only);
  1920x1080; the user's own screen. A look is owed for B1 to B4.

## About my own runs and waits

- One xschem, suite, build or simulation at a time, every start behind the guard, `nice -n
  15 ionice -c 3`. Beside a run that waited in the guard: only text edits and three
  one-line `tclsh` parse checks of the suites.
- **One run stood and ended at its own `timeout`** (exit 124, 02:04:26 to about 02:09:30):
  the first rehearsal of card B1 pressed the stock key `e` in the second tab; in the user's
  key set that key opens the Descend form (`Descend into x1`, OK / Cancel), and the script
  did not answer it. Nothing was signalled. The step was changed to Ctrl-x and run again
  (`reh/logs/b2099_1366_stood.txt` keeps the first run; `b2099e_1366.txt` reads the form).
- Waits of the guard (its own lines): 240 s in three waits during the building (60, 60, 120), 120 s before the second rehearsal of card B1, 420 s before the rehearsal of card B2, 240 s before the timing probe on Before: 1020 s in all, each for the load (14 or more); no HOLD was met.
- No simulation but the rehearsal's campaign (two points and one point again, `num_threads=2`).
- Nothing written outside `/home/analog/g11b` and `/home/analog/gbs15/R11/B/`; the
  rehearsals' throwaway HOMEs were under `/home/analog/gbs15/R11/B/reh/` and are removed.
- Not run: the full regression (not mine to run); anything on a merged build; Windows.

## Time and memory (`probe/t1.tcl`, display arm, the fixture of issue 1956; `logs/t1_b.log`, `logs/t1_o.log`)

The new test on the walk's road is `sheet_same_file()` inside
`sheet_edits_held_elsewhere()`: for each other tab and each of its levels, a comparison of
the spelling, and where the spelling differs two `stat` calls. Measured as 100 ways down and
up in the first tab, three times, with the bench edited and eight other tabs that each
carry the bench (opened by the door on the block); the machine's load was about 14.

| | one tab, no edit | nine tabs, the bench edited | resident memory, start to end |
|---|---|---|---|
| the changed build | 9.2, 8.7 ms each | 14.8, 17.0, 15.4 ms each | 37.8 MB to 58.8 MB |
| Before | 9.7, 9.4 ms each | 13.4, 14.6, 13.9 ms each | 37.9 MB to 58.8 MB |

With nine tabs the changed build's mean is about 1.4 ms above Before's (15.7 against 14.0
ms for a way down and its way up), inside the spread of its own three repetitions (14.8 to
17.0) on a machine at that load: the two are not told apart by this probe. With one tab
there is no difference to see. The probe was not repeated on a quiet machine.

No allocation is added (two path buffers on the stack in `sheet_same_file()` and one in
`autosave_file_is_another_tabs()`); the memory figure is the eight tabs.

## Files changed (`git status --short`: 24 lines; nothing committed)

```
 M doc/claude/issues/2042-the-way-ups-short-form-begins-with-the-pointer-to-the-command-window.md
 M doc/claude/issues/2076-one-set-of-words-for-a-second-tab-beside-a-file-that-cannot-be-written.md
 M src/actions.c
 M src/ase.tcl
 M src/callback.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_level_file_of_another_session_1999.tcl
 M tests/headless/test_two_spellings_one_file_2041.tcl
 M tests/headless/test_way_up_short_form_2042.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2099-the-sentence-of-an-edit-beside-another-tabs-autosave-file-speaks-of-the-other-tab.md
?? doc/claude/issues/2100-a-clear-leaves-the-autosave-file-while-another-tab-relies-on-it.md
?? doc/claude/issues/2101-two-spellings-of-one-bench-are-one-sheet-to-the-silent-close-and-the-words.md
?? doc/claude/issues/2102-the-way-ups-short-form-says-tab-wherever-the-schematic-window-shows-tabs.md
?? doc/claude/issues/2103-a-way-down-pressed-while-a-point-of-a-campaign-runs-says-the-true-reason.md
?? doc/claude/left_1915_batch/receipts/R11-B-fix.md
?? tests/headless/test_clear_leaves_other_tabs_autosave_2100.tcl
?? tests/headless/test_edit_beside_other_tabs_file_2099.tcl
?? tests/headless/test_way_down_while_a_point_runs_2103.tcl
?? tests/headless/test_way_up_short_form_says_tab_2102.tcl
```

## The last checks, and the time

After the last edit, at 02:25:57 by `date`:
- `tclsh tests/headless/issue_stamp.tcl` → `ISSUE-STAMP: ok (0 problems)`;
- `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11b` → `hcases: 395 entries`,
  `dcases: 351 entries`, each ending in `headless/test_no_untitled_litter`, no entry twice;
  the quiz bank complete, 382 questions, no key twice;
- every Tcl file I changed parses (`info complete`); `git diff --check` is silent;
- `src/xschem` (built 01:37:50) is newer than every C source and header; three builds in
  all, each `make -C src` with exit 0 (`logs/make1.log` to `make3.log`);
- no throwaway HOME, no scratch folder and no autosave file is left in the copy or in
  `/home/analog/gbs15/R11/B/reh/`.

Started 01:08:17, the last run ended 02:25:37: 77 minutes by the clock, 1020 s of them the
guard's waits.

## Repair pass 1 (the rulings `/home/analog/gbs15/R11/rulings11_B1.md` on the reading `/home/analog/gbs15/driver/verify11_B.md`)

Started 03:04:02 by `date`. `git status --short` before the pass: 24 lines. Where this
section and an older one differ, this one holds. Probes of the reader: read only
(`/home/analog/gbs15/R11/Bv/`); my logs of the pass: `/home/analog/gbs15/R11/B/logs/`
(`r1_*`, `r3_*`, `p1_*`, `fam_p1.txt`, `make4.log` to `make9.log`).

### Procs and C functions changed or added in the pass (full names)

`src/xschem.h`: the field `backup_line_of` of `Xschem_ctx` (new, after
`backup_owned_known`); the comment of `autosave_file_is_another_tabs`.
`src/save.c`: `backup_line_note()`, `backup_line_read()`, `sheet_other_tab_is_below()` (new,
static); a forward declaration of `backup_same_file()`; `drop_owned_backup()`,
`load_backup_as()`, `load_backup_mine()`, `autosave_file_is_another_tabs()` (changed);
**`load_schematic()` (one call, `backup_line_read(ffname);`, right after `my_strdup2(_ALLOC_ID_,
&ffname, ...)`: a function item A changed too)**.
`src/actions.c`: `set_modify()` (the value handed to `autosave_failed_tab` is the number).
`src/xschem.tcl`: `autosave_failed_tab_way` (an argument `tab`), `autosave_failed_words`
(hands it on), `autosave_failed_say` (ONE argument, as before; it reads
`::autosave_failed_tab`, whose values are 0, 1 and 2, set by `set_modify()` alone).
`src/startup_quiz_bank.tcl`: two questions' proofs and one question's text.
Suites: rows added in four (below). No file is new; no list changed.

### What changed, by ruling

**R1: BUILT, inside the stop rule (the rows green at 03:14).** A clear leaves the autosave
file only when another tab relies on it AND the tab that is cleared is of that tab's line
of edits. The record is `xctx->backup_line_of`: the autosave file whose sheet this window
TOOK (`load_backup_as()`: a door that opens the sheet in a new tab, `xschem load_backup`;
`load_backup_mine()`: the way up into a level that shares one line, `sch_backup_tab[]` 3),
set where `xctx->backup_shared` is set by the take, and unlike that flag kept through the
window's own edits; the tab the sheet was taken FROM gets it at the same moment when it
shows the sheet (a tab below notes itself at its way up). It goes when the window reads
that cell from its own file again (`backup_line_read()` in `load_schematic()`: File >
`Reload`, File > `Open`, a way up with no file) and at the clear. Files are compared as
issue 2041 compares them. A tab of another line (it opened the cell again from its own
file) removes the file at its clear, as before the round and as its close does.

| row (the reader's name) | before the round | before this pass | now |
|---|---|---|---|
| `B2100-T3b` (`3b`): a third tab TOOK the sheet, no edit, cleared; then the second cleared | file gone, first tab up as saved: edits lost | file stays, first tab up with its two edits | the same: file stays, byte for byte, first tab up with its two edits and `*` |
| `B2100-T3c` (`3c`): a third tab from the cell's own file edits and is cleared | file gone, first tab up as saved | **file stays with the thrown-away sheet, first tab up to it with `*`** | file gone; first tab up as saved (RD, R1, V1 there, no `*`); the second tab still shows the two edits |
| `B2100-T3n` (`N-three-tabs`): ...then the second tab cleared too | no file, first tab up as saved | **first tab up to the thrown-away sheet** | no file after either clear; first tab up as saved |
| `B2100-T2o` (`N-other-tab-edited-on-bench`): two tabs from the cell's own file, each with an edit, the second cleared with `No` | no file left | **the file left with the thrown-away sheet** | no file left; the first tab keeps its edit, and its way down and back up writes its own sheet |
| `B2100-T1o` (mine): the tab the sheet was taken from is cleared while the tab that took it is below with an edit of its own | file gone; that tab comes up with both edits from the bytes it kept, no file behind them | file stays | file stays; that tab comes up with both edits |

Rows K1 to K3b and N1 to N3 are as they were (two tabs). In `3c` and `T3n` the first tab's
own two edits are in no file, before the round and now: they went when the third tab's edit
was written (the older core, below), not at the clear.

NOT built, as ruled: the older core (the reader's row `3a`, no clear at all). Open defect
card `2100-4` below (a tab of another line: none of issue 2040's five open questions, as
the last pass corrected its pointer).

**R2: as built, said on the papers.** Limits of issue 2100 (fifth point), confirm card
`2100-3` now names issue 2040's Open 3, row `B2100-T1e` (the cleared tab held an edit of
its own: the file stays with all three edits, the first tab comes up with them and the way
up's sentence about another tab's edits; red before the round).

**R3: BUILT.** `autosave_file_is_another_tabs()` answers 2 when the tab that holds the
edits is DOWN IN A BLOCK below the sheet and no other tab shows the sheet with edits
(`sheet_other_tab_is_below()`); the whole sentence then begins its first way with the way
up there. The short form is the same in both states. The two sentences, word for word,
after `'tb.sch': the autosave file of this edit could not be written: tb~.sch in <folder>
is read-only. This edit and the ones after it are in the window only, and a crash would
lose them.`:

- the other tab ON the sheet (the card's words, unchanged; row A1): `That file holds the edits of another tab or window of this session on the same sheet. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either save in the other tab and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. A save here while the other tab is open removes that autosave file, and the other tab's edits are then in its window only.`
- the other tab DOWN IN A BLOCK (row D1): `That file holds the edits of another tab or window of this session on the same sheet. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either go up to this sheet in the other tab (it is down in a block, and a save there now saves the block), save it there and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. A save here while the other tab is open removes that autosave file, and the other tab's edits are then in its window only.`

The way down's own sentence (issue 2076) is built by `carry_check()` in C, not by these
lines: NOT changed; one line in the Limits of issue 2099 and under issue 2076's Open 1; row
D1 holds that it still says `either save in the other tab`. Row D2: the first way followed
as the new words say (the other tab goes up, File > Save there, File > Reload here): the
cell holds the OTHER tab's edit and both tabs show it with no `*`, no autosave file is
left. **This tab's own edit is given up by the Reload, as the words say** ("which gives up
this tab's edits"); the second way (close the other tab with `No`, File > Save here) is the
one that keeps both (the reader's row `deep1 way(b)`, row A5).

**R4: NOT built.** Open defect card `B-held-line` below (one class with `2103-3`).

**R5:** one line in the Limits of issues 2099, 2102 and 2103; the figures in pixels are
taken out of this receipt.

**R6:** `### Join after the pass` below.

**R7: six rows.** `B2101-S4` (`..` in the path) and `B2101-S5` (a relative path) at the
silent close; `B2101-S6` the clear of issue 2100 under the second spelling; `B2101-S7` the
sentence of issue 2099 under the second spelling; `B2103-U5` the key `i` and `B2103-U6`
the Descend form's OK (`hi_descend_finish`) while a point is run again. All six red on the
code before the round, green before and after this pass (they hold what was built). Issue
2101 stands without a suite of its own.

**R8:** issue 2100's Limits (R1, R2) and Open list; open card `2099-1`, issue 2099's
Limits and the comment at `autosave_file_is_another_tabs()` say what the product does on
the card's own door; `## Cards` begins with the lines that make the copy; the quiz proofs
quote code only (`descend_busy_say("Descend");`, `my_itoa(autosave_file_is_another_tabs())`,
`backup_same_file(xctx->backup_owned, xctx->backup_line_of)`, `if(r)
backup_line_note(cellfile);`, `set first {save in the other tab}`), and the question
`clear-leaves-other-tabs-autosave-file` now says which second tab it speaks of (the one a
door opened beside the first).

**R9:** my F1 stays the open card `2103-1`, `cure` recommended; after the merge the helper
it would use is item A's `door_stop_log()` (a door that was stopped writes a comment, not a
live line).

### Rows of the pass and how each was seen red

- `B2100-T3c`, `T3n`, `T2o`: red on the build of before this pass (`logs/r1_2100_gui_prepass.log`:
  the one condition of `drop_owned_backup()` taken back, built, run, put back, built again,
  `cmp` clean; `RESULT: 3 FAILED (16 passed)`), and the reader's logs `p1b_b.P`, `p1_b.P` say
  the same of that build. Green on the code before the round (the pass restores that outcome).
- `B2100-T3b`, `T1e`, `T1o`: red on the code before the round (`logs/r1_2100_gui_o.log`:
  K1 to K3b, N2, T3b, T1e, T1o red), green before this pass (they hold what must stay).
- `B2099-D1`: red before the cure of R3 (`logs/r3_2099_gui_prepass.log`) and on the code
  before the round; `B2099-D2` green on both (the road the new words name works; it holds
  it).
- `B2101-S4` to `S7`, `B2103-U5`, `U6`: red on the code before the round
  (`logs/p1_o_*.log`), green before this pass.
- Row `B2100-T1e` was red once WITHOUT a display in this pass (the first run on that arm):
  it counted the sentence in the Command window, which is told only with a display. It now
  reads the way up's own sentence (`::way_up_shared_msg`) on both arms and the count with a
  display. Found by the family run, which I stopped with TaskStop (my own task) and started
  again after the repair.

### Join after the pass (R6)

1. **`level_backup_return()` (`src/save.c`), the ONE textual conflict with A** (the reader's
   dry merge): A's three lines and my one line are both inserted right after `const char
   *Who;`. The merged text is both (declarations only: C89 holds), in this order:
   ```
     const char *who;    /* ...and then the words are a tab's */
     const char *Who;
     /* issue 2096: what this level was told of another tab's save of the cell; the bytes shown
      * below are the sheet as it was left, so it holds for them */
     int told = (level >= 0 && level < CADMAXHIER) ? xctx->sch_saved_elsewhere[level] : 0;
     const char *bwho;   /* issue 2102: the word of the short forms */
   ```
   A's second line (in the `if(ok)` block) and my `bwho = ...`, `swhat = ...` and the three
   `my_snprintf(brief, ...)` lines do not touch.
2. **`load_schematic()` (`src/save.c`), new in this pass.** A: one line after the
   `time_last_modify` lines of the named-file arm and one in the no-file arm. Mine: one line
   near the top, far from both:
   ```
      my_strdup2(_ALLOC_ID_, &ffname, trim_chars(fname, " \t\n"));
   +  backup_line_read(ffname); /* issue 2100: the cell read from its own file is not another tab's line */
      if(reset_undo) {
   ```
3. `load_backup_as()` and `load_backup_mine()` (mine: one line each after the call) wrap
   `load_backup_as_1()` (A's): two functions, no shared line.
4. `tests/run_regression.tcl`: every item inserts before
   `"headless/test_no_untitled_litter"]`; a list join (two conflicts with A, two with E by the
   reader's dry merge); `check_lists.tcl` on the merged copy.
5. **Item E** (`/home/analog/g11e`, `cfaf4b20c`) changes `handle_key_press()` (four hunks
   elsewhere; mine: the `e` and `i` arms) and `xschem_cmds_d()` (the click-to-descend arm;
   mine: the busy branches of `descend` and `descend_symbol`): no shared line. E and A both
   change `clear_schematic()`, which calls my `drop_owned_backup()`; E also changes
   `go_back()`, `descend_schematic()`, `descend_symbol()`, `hierarchy_ask`,
   `main_window_close`, `tab_ctx_cmd`, `ask_new_file()`: I change none of them.
6. **Item C** (Quit and the close of a tab; not read by me): R1 makes the clear follow what
   a tab's CLOSE does with the autosave file (a tab of another line removes its file, a tab
   of the same line leaves it). If C changes what the close does there, the clear's rows
   T3c, T3n, T2o and T1e must be read again beside C's.
7. **Rows to run on the merged build:** K1 to K3b, N1 to N3 and the six T rows of
   `test_clear_leaves_other_tabs_autosave_2100`; the B2101 rows S1 to S7 of
   `test_two_spellings_one_file_2041`; rows D1, D2 of
   `test_edit_beside_other_tabs_file_2099`; the two turned suites.
8. **Hand roads that meet item A's box** (the reader's, by reading A's rule; not measured:
   A's code is not here): (1) card B1's first way, if the hand presses File > `Save` in the
   second tab in place of File > `Reload` after the first tab saved; (2) the sentence's
   second way when the other tab had SAVED earlier in the session after this tab read the
   cell: A's box comes at the save the sentence names, and `Yes` is the right answer; (3)
   the first way when THIS tab saved earlier: the other tab's File > `Save` meets A's box.
   A `No` at A's box in a clear's `save file?` road stops the clear before
   `drop_owned_backup()`.
9. Finding F1 (card `2103-1`): after the merge its cure would use A's `door_stop_log()`.

### Cards changed and added

- `2099-1`: reworded (above, `## Decisions that are the user's`).
- **`2099-4` (confirm, R3):** when the other tab is down in a block the whole sentence says
  to go up there first (the words above). The other option: the card's words in every
  state. Undo: the `tab == 2` arm of `autosave_failed_tab_way`.
  To try (S0 as in `## Cards`): click V4, Delete; click x1, File > `Open selected schematic
  in new window`, `OK`; first tab: click x1, Ctrl-x; second tab: Edit > `Pop` (the bench, V4
  gone); in another terminal `chmod a-w
  ~/r11try_b/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap~.sch`;
  second tab: click V1, Delete: the Command window says `... either go up to this sheet in
  the other tab (it is down in a block, and a save there now saves the block), save it there
  and take its sheet here (File > Reload, which gives up this tab's edits), or ...`; first
  tab: Ctrl-e (the bench, V4 gone, `*`), File > `Save` (no box, no `*`, no autosave file
  left); second tab: File > `Reload`, `Yes`: V4 gone, V1 back, no `*`; the first tab shows
  the same. Rehearsed in this form off screen (`reh/logs/b2099d_1366.txt`, card `B2099d` of
  `reh/cards.tcl`; exit 0, nothing written in the tree).
- **`2100-3` (confirm, R2; names issue 2040's Open 3):** an edit thrown away at the clear of
  a tab of the same line comes back in the first tab with the way up's sentence, as at that
  tab's close. If you choose side (b) of issue 2040's Open 3, the clear follows.
  To try (S0 as in `## Cards`): click V4, Delete; click x1, File > `Open selected schematic
  in new window`, `OK`; first tab: click V3, Delete, click x1, Ctrl-x; second tab: Edit >
  `Pop`, click V1, Delete, type `xschem clear force` in the Command window; first tab,
  Ctrl-e: V4, V3 and V1 are gone from the bench, `*`, and the Command window says `... comes
  back with the edits that another tab or window of this xschem has made ...`. Driven on
  the fixture (row T1e) and rehearsed in this form off screen (`reh/logs/b2100e_1366.txt`,
  card `B2100e`: the autosave file stays at the clear; the first tab comes up without V4, V3
  and V1, with `*`, the status line `See the Command window: 'tb_bandgap.sch' comes back
  with another tab's edits.`; the cell on the disk holds all three; exit 0).
- **`2100-4` (OPEN DEFECT, older, HIGH by the readers; not built; `leave` recommended):** a
  THIRD tab that opens the bench again from its own file and edits it takes the first tab's
  edits out of the autosave file, at that edit, with or without a clear (the same before
  the round). To try (S0 as in `## Cards`): click V4, Delete; click x1, File > `Open
  selected schematic in new window`, `OK`; first tab: click V3, Delete, click x1, Ctrl-x;
  second tab: Edit > `Pop` (the bench, V4 and V3 gone); in the Command window type `xschem
  load_new_window ~/r11try_b/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
  and Enter: a box `Already open` comes (`... is already open in another tab or window,
  which went down from it into a block and now shows bandgap.sch ...`), `OK`: a third tab
  with the bench as saved (V4, V3, V1 there); click V1, Delete; first tab, Ctrl-e: V4 and V3
  are BACK and V1 is gone, `*`, the status line `See the Command window: 'tb_bandgap.sch'
  comes back with another tab's edits.`; the second tab still shows the bench without V4
  and V3. WITH A CLEAR: before the Ctrl-e, type `xschem clear force` in the third tab (no
  box): the autosave file goes, and the first tab then comes up to the cell AS SAVED (V4,
  V3, V1 there, no `*`) with NO sentence in the status line or the Command window; the
  second tab still shows the two edits. Where the tab that edits and is cleared is the one
  that had taken the edits (card `2100-5`'s steps), they are then in no window and no file.
  The edits left the file at the other tab's EDIT, before the clear.
  ONE MORE STATE of the same ground (the closing reader's row `c2`, not driven by me): with
  the first tab down in the block and a tab of another line ON the bench with an edit, the
  sentence of issue 2099 in the door's tab says `save in the other tab`; that saves the
  OTHER line's sheet, and after the Reload the first tab's edit is in no window and no file.
  Options: `leave` (the box `Already open` says that two tabs on one sheet do not keep their
  edits apart; issue 2040's five open questions all stay as they are: a tab of ANOTHER line
  is none of them, its Open 3 is about a tab of the SAME line), or keep the first tab's
  edits apart from a tab of another line (not sized). Rehearsed as typed off screen:
  `reh/logs/b21004_1366.txt`, with the clear `reh/logs/b21004c_1366.txt` (exit 0, nothing
  written in the tree).
- **`2100-5` (confirm, R1):** "of the same line of edits" is: the tab took its sheet from
  that autosave file, or is the tab it was taken from; a tab that read the cell from its
  own file is of another line, also after it took the sheet earlier and then reloaded.
  To try (S0 as in `## Cards`): click V4, Delete; click x1, File > `Open selected schematic
  in new window`, `OK`; first tab: click V3, Delete, click x1, Ctrl-x; second tab: Edit >
  `Pop` (V4 and V3 gone), File > `Reload`, `Yes` (the bench as saved: from here a tab of
  another line); click V1, Delete; type `xschem clear force` in the Command window; first
  tab, Ctrl-e. As built: the file goes at the clear, and the first tab comes up to the cell
  as saved (V4, V3, V1 there), no `*`, nothing said; the deletes of V4 and V3 are then in
  no window and no file (they left the file at the V1 edit). Without the V1 edit the file
  stays and the first tab comes up without V4 and V3, with `*`. The other option (the first
  cut's: the file stays whenever another tab relies on it): at the same steps the file
  stays holding the sheet that was thrown away, and the first tab comes up to THAT sheet (V4
  and V3 there, V1 gone) with `*` and `... comes back with the edits that another tab or
  window of this xschem has made ...`. Undo: the second half of the condition in
  `drop_owned_backup()`. Rehearsed as typed off screen: `reh/logs/b21005_1366.txt`, without
  the edit `reh/logs/b21005a_1366.txt` (exit 0).
- **`B-door-not-in-log` (OPEN DEFECT, older, MEDIUM by the closing reader; issue 2077's
  Limits; NOT built; `leave` or `repair`, not sized):** File > `Open selected schematic in
  new window` leaves `xschem unselect_all` and `xschem descend -inst x1` in the session log
  and no line that makes the tab: `menu_action_logged` adds its own line only when the core
  logged nothing. A replay of the log of these roads therefore does not end as the session
  did (the closing reader's `/home/analog/gbs15/R11/Bv/c1/p7rec.tcl`, `p7rep.tcl`; the same
  before the round; not driven by me). Road of row `B2100-T3c`: the session ends with three
  tabs and no autosave file; the replay stops at once (`# replay STOPPED ...: xschem descend
  -inst: instance not found`) and ends with ONE tab, one level down in the block, the
  bench's autosave file beside the cell. Road of issue 2099's sentence with the other tab
  below (the file made read-only between two parts of the log): the first part stops the
  same way, and the second then meets the box `Schematic "blk" has unsaved changes ... Save
  changes`, where a replay by hand would wait, and ends with one tab. `leave`: the log of a
  road through that door is a record and not a script; `repair`: the door writes the line
  that makes its tab.
- **`B-held-line` (OPEN DEFECT, older, MEDIUM by the reader; `take-down` recommended, or
  `leave`; one class with `2103-3`):** a held line of the status line stays after its cause
  is gone. The reader's steps (`/home/analog/gbs15/R11/Bv/probe/p6.tcl`; in the user's form
  `/home/analog/gbs15/R11/Bv/reh/logs/v2099b_1366.txt`, step 7): card B1 up to the sentence;
  Ctrl-w in the first tab, `No`; File > `Save` in the tab that is left (no `*`, the cell
  holds both edits, no autosave file): the status line still reads `Autosave file is
  read-only: save in the other tab and Reload here, or close it and Save here.`, and still
  after the next edit, whose autosave file is written. The same before the round with
  `Autosave file is read-only: File > Save.`, with one tab too. Not built.
- `2103-1` (R9): stays open, `cure` recommended.

### Suites after the pass

One serial run behind the guard (`/home/analog/gbs15/R11/B/logs/fam_p1.txt`, ended 03:40:42
by `date`; the same lists as the run of the first hand-back, `probe/runfam.sh`): `--nogui`
37 PASS and 3 `SKIP (no X)` (`test_two_spellings_one_file_2041`,
`test_tab_way_up_shows_own_bench_2040`, `test_close_other_window_1720`: they need a
display), display 34 PASS, `--logdir` 18 PASS. No FAIL, no TIMEOUT, on any arm. Checks:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_edit_beside_other_tabs_file_2099` | 14 | 15 | 15 |
| `test_clear_leaves_other_tabs_autosave_2100` | 18 | 19 | 19 |
| `test_way_up_short_form_says_tab_2102` | 5 | 9 | 9 |
| `test_way_down_while_a_point_runs_2103` | 9 | 14 | 16 |
| `test_two_spellings_one_file_2041` | SKIP (no X) | 15 | 15 |
| `test_level_file_of_another_session_1999` | 58 | 89 | 89 |
| `test_way_up_short_form_2042` | 4 | 6 | 6 |

Where the arms differ the rows that need a display (or the session log) print `skip:` under
the verdict. The rest of that run: the nine family suites, the fifteen suites a grep of
`tests/` found for what was changed, and the fences (`test_issue_stamp`,
`test_home_isolation`, `test_startup_quiz` on both arms, `test_registered_banner_1626`,
`test_selflog_grep_guard` and `test_no_untitled_litter` on both arms, with three more), all
PASS.

### In the user's form after the pass

Off screen, the card's terminal lines as typed (`reh/typed.sh`), both ended by themselves
with exit 0 and wrote nothing in the tree: card `2099-4` (R3; `reh/logs/b2099d_1366.txt`)
and card `2100-3` (R2; `reh/logs/b2100e_1366.txt`); what each showed is written in the
cards above.

### Timing after the pass

`probe/t1.tcl` (`logs/t1_p1.log`), one way down and up: one tab 8.8 and 9.5 ms; nine tabs
on the edited bench 13.3, 13.1 and 12.1 ms. Before the round (`logs/t1_o.log`) 9.7 and 9.4;
13.4, 14.6 and 13.9 ms. Inside the spread of the machine's load.

### Not run in the pass

- A build merged with items A, C and E, and every row on it; the full regression; Windows;
  the user's own screen (the looks are owed as before).
- The reader's row `3a` (card `2100-4`: not built, not driven by me); four and more tabs;
  separate WINDOWS in place of tabs for the four T rows; the three hand roads that meet item
  A's box (A's code is not in this copy).
- Card `B-held-line` in the user's form (the reader rehearsed it); cards `2100-4` and
  `2100-5` were typed in the last pass (`## Last pass`).
- The code before the round on the `--nogui` and `--logdir` arms after the pass (its display
  arm was run for the four suites named above).

### Runs, waits and the state left

- Every start through the guard; it waited 60 + 300 + 60 s in the pass where it printed a
  line (the suite driver's own waits are not printed). One background run of mine was
  stopped with TaskStop (above); nothing was signalled; every other run ended by itself.
- `git status --short`: 24 lines before the pass and 24 after it (no new file in the tree:
  the pass changed files the round had already changed or made). `git diff --check` silent;
  `ISSUE-STAMP: ok (0 problems)`; the lists hold 395 and 351 entries with no double; every
  edited Tcl file is complete; the binary is newer than every source; no autosave file, no
  scratch and no throwaway HOME of mine is left. Nothing is committed.
- The pass began 03:04:02 and these lines were written 03:44, both by `date`.

## Last pass (the rulings `/home/analog/gbs15/R11/rulings11_B1c.md` on the closing read `/home/analog/gbs15/driver/verify11_B1c.md`)

Began 04:24:40 by `date`. NO source of the product changed in this pass (`src/save.c` is
byte for byte the file of before it, `cmp`): two rows, papers and cards.

### C1: state `d`, measured; the SECOND branch (the sentence stands as built)

State `d`: the first tab deletes RD; the door's tab comes up to the bench (takes the sheet,
makes no edit) and goes down again; the file is made read-only; the first tab deletes V1.
Probe `probe/m5.tcl` on the fixture, display arm (`logs/m5_b.log` this copy, `logs/m5_o.log`
the code before the round):

| | the edit's sentence in the first tab | the first tab's way down, pressed next | its way down pressed in place of the edit |
|---|---|---|---|
| before the round | `... To keep them: File > Save ...`; status line `Autosave file is read-only: File > Save.` | refused: `Not going down: save in the other tab and Reload here, or close it and Save here.`; the whole sentence `... holds the edits of another tab or window of this session on the same sheet ... either save in the other tab and take its sheet here ...` | the same refusal |
| now | the sentence for a tab that is down in a block; the short form | the same as before the round, word for word | the same |

The way down from the first tab DOES speak of the other tab in state `d`, before and after
the round (`carry_check()`: its test `also`, through `sheet_edits_held_elsewhere()`, which
counts a level that was left again after a way up with no edit). So the edit's sentence
stands as built: one state, one set of words. Nothing is built, and nothing inside
`carry_check()` or `sheet_edits_held_elsewhere()` is touched. One Limits line in issue 2099
names the state, says that every edit is then this tab's, that the first line of the
sentence is not so there and that the SECOND way keeps both edits.

Row `B2099-D3` pins it: the whole sentence is the one for a tab below, the short form, the
way down's refusal and its first way; then the SECOND way followed as typed (the other tab
closed without saving, File > Save here): RD and V1 are both gone from the cell, the tab
has no `*`, no autosave file is left. Red on the code before the round (the sentence),
green on the build of before this pass and now.

The clause of ruling R3 "both edits are in the cell and in view" is taken out of the text
of repair pass 1 above: it cannot hold with a Reload, and the words on screen say so.

### C2, C3, C5: papers (nothing built)

- Issue 2100's point THREE TABS and card `2100-4` say what a designer sees after such a
  clear: the first tab comes up to the cell AS SAVED with NO sentence; the edits left the
  file at the other tab's EDIT, before the clear; where the tab that reloaded was the only
  one showing them, they are then in no window and no file. One more line on the card: the
  closing reader's row `c2` (a tab of another line ON the sheet: the first way saves THAT
  tab's sheet).
- The pointer of card `2100-4` and of issue 2100's Open 4 is corrected: a tab of ANOTHER
  line is none of issue 2040's five open questions (its Open 3 is about a tab of the SAME
  line); `leave` leaves all five as they are. The two older sentences of this receipt that
  named issue 2040 for that card say so too.
- One Limits line each in issues 2099 and 2100: the door's tab is not in the session log
  (issue 2077's Limits), so a replay of these roads stops at the door. New defect card
  `B-door-not-in-log` (older, NOT built, `leave` or `repair`, not sized), in `### Cards
  changed and added` above.
- `autosave_failed_say` takes ONE argument, as before; 1 and 2 are values of
  `::autosave_failed_tab`: the sentence of repair pass 1 is corrected.
- The Open lists of issues 2099 and 2100 name their Limits by their words, not by a
  position that moved.

### C4: cards `2100-4` and `2100-5` typed in the user's form

Both are rewritten above from S0 with the user's names and keys, and were run AS TYPED off
screen at 1366x768 (`reh/typed.sh`, cards `B21004`, `B21004c`, `B21005`, `B21005a` of
`reh/cards.tcl`; each ended by itself, exit 0, nothing written in the tree):

- The ONE way named to open the bench again in a third tab: in the Command window, `xschem
  load_new_window ~/r11try_b/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
  and Enter. A box `Already open` DOES come on that way (`... is already open in another tab
  or window, which went down from it into a block and now shows bandgap.sch ...`); the card
  names its answer, `OK`.
- `reh/logs/b21004_1366.txt`: the first tab comes up with V4 and V3 BACK and V1 gone, `*`,
  `See the Command window: 'tb_bandgap.sch' comes back with another tab's edits.`; the
  second tab still shows the bench without V4 and V3.
- `reh/logs/b21004c_1366.txt` (the third tab cleared before the way up): the autosave file
  is gone after the clear; the first tab comes up with V4, V3 and V1, no `*`, nothing in
  the status line or the Command window; the second tab still shows the two edits.
- `reh/logs/b21005_1366.txt` (card `2100-5`: Edit > `Pop`, File > `Reload`, `Yes`, V1
  deleted, `xschem clear force`): the file goes at the clear; the first tab comes up as
  saved, no `*`, nothing said. `reh/logs/b21005a_1366.txt` (no edit after the Reload): the
  file stays; the first tab comes up without V4 and V3, with `*`.

### C6: a netlist beside the record; one row, no code

Row `B2100-T4n` is the probe: the door's tab took a BLOCK's sheet (the bench under a
parent sheet, `par.sch`, made in the scratch folder; the record names that block's autosave
file); `xschem netlist` in that tab (its walk reads the block below it from its own file)
and in the first tab; then the door's tab is cleared. Outcome: the file is byte for byte
the same after the two netlists and after the clear, and the first tab comes up to the
block with its two edits and `*`: the record is still there after the netlists. No code.
Seen red: on a build where `backup_line_read()` takes the record off at ANY read (its
same-file test taken out, built, the suite run: `RESULT: 1 FAILED (19 passed)`, row T4n
alone; `logs/lp_2100_gui_mut.log`; the source put back, `cmp` clean, built again), and on
the code before the round. By reading: a walk reads the sheets BELOW the one the window
shows, and the record names the autosave file of the sheet the window shows.

### Suites after the last pass

One serial run behind the guard (`/home/analog/gbs15/R11/B/logs/fam_lp.txt`, 04:36:37 to
04:41:13): `--nogui` 12 PASS and 2 `SKIP (no X)`, display 11 PASS, `--logdir` 10 PASS; no
FAIL, no TIMEOUT. Checks:

| suite | `--nogui` | display | `--logdir` |
|---|---|---|---|
| `test_edit_beside_other_tabs_file_2099` | 15 | 16 | 16 |
| `test_clear_leaves_other_tabs_autosave_2100` | 19 | 20 | 20 |
| `test_way_up_short_form_says_tab_2102` | 5 | 9 | 9 |
| `test_way_down_while_a_point_runs_2103` | 9 | 14 | 16 |
| `test_two_spellings_one_file_2041` | SKIP (no X) | 15 | 15 |
| `test_tab_way_up_shows_own_bench_2040` | SKIP (no X) | 32 | 32 |
| `test_one_set_of_words_second_tab_2076` | 13 | 15 | 15 |
| `test_block_tab_closes_without_a_word_2077` | 18 | 21 | 23 |
| `test_level_file_of_another_session_1999` | 58 | 89 | 89 |
| `test_way_up_short_form_2042` | 4 | 6 | 6 |

Also `--nogui`: `test_issue_stamp` 102, `test_startup_quiz` 579, `test_home_isolation`
123; `test_no_untitled_litter` 21 on both arms.

Red on the build of before this pass: nothing (no product code changed; the two new rows
are green on it). On the code before the round, display arm (`logs/lp_2099_gui_o.log`,
`logs/lp_2100_gui_o.log`): 2099 A1, A2, B1, D1, D3 and group C stopped (it reads a
variable that is new); 2100 K1 to K3b, N2, T3b, T1e, T1o, T4n.

### Not run in the last pass

A build merged with items A, C and E; the full regression; Windows; the user's own screen;
the family and grep-found suites beyond the ten above (no product code changed since the
run of repair pass 1); the closing reader's rows `c2` and the two replays (cards
`2100-4`, `B-door-not-in-log`: by its logs); cards `B-held-line`, `2099-1`, `2103-1`,
`2103-3` in the user's form; a netlist from a sheet ABOVE the one whose record is held
(the tab would have left that sheet); `xschem hier_instances` and the print of a hierarchy
beside the record.

### Runs and the state left

Every start through the guard, one process tree at a time, each under `timeout`; the guard
printed no wait in this pass (the suite driver's own are not printed). No run stood;
nothing was signalled. `git status --short`: 24 lines before the pass and 24 after it;
`git diff --check` silent; `ISSUE-STAMP: ok (0 problems)`; the lists hold 395 and 351
entries with no double; the binary (built 04:30:25 from the source as it stands) is newer
than every source; no autosave file and no throwaway HOME of mine is left. Nothing is
committed.
The pass began 04:24:40 and these lines were written 04:42, both by `date`.
