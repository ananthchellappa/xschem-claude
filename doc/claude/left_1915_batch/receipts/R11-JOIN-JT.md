# R11-JOIN-JT: the join J_TABS of the eleventh round (the write of a cell and its boxes)

Copy: `/home/analog/g11zt`, a linked worktree at `4c758e3d6` (configured and built by the
driver; the binary was not rebuilt: no C was changed). Scratch, probes and logs:
`/home/analog/gbs15/R11/JT/`. First `date`: 15:00:29 on 10 December 2026.

Items that meet here: A (issues 2096, 2097, 2098), B (2099 to 2103; 2041 and 2101 for the two
spellings), C (2104 to 2108), D (2109 to 2112); E (2113), F (2119), J (2127), X (2155) and Y
(2157 to 2160) touch the same places.

## What the join found

**Nothing of the product was changed.** The merged procs and functions were read whole
(below), every sentence of the join's notes was driven on the merged code by a probe first,
and each held. The join's rows fence what stands; each was seen red against a deliberate
change of the product's Tcl in this copy, put back afterwards (`git diff --stat -- src` is
empty). One thing a user meets at the meeting place is not right and has more than one cure:
the open card O1.

Read whole in this copy: `ask_save`, `ask_save_key`, `hierarchy_ask`, `hierarchy_ask_head`,
`quit_ask_all`, `quit_carry`, `quit_second_press`, `quit_xschem`, `tab_ctx_cmd`,
`file_dialog_ok_goes_in`, the OK button's script in `load_file_dialog`, `place_inside_screen`,
`place_inside_screen_grew`, `simulate_no_terminal`, `descend_busy_say`, `close_schematic_entry` (`src/xschem.tcl`);
`ase::ui::home_mark`, `ase::ui::home_words_down` (`src/ase_window.tcl`); `save_schematic()`,
`carry_check()` (`src/save.c`); `save()`, `descend_schematic()`, `ask_new_file()`, the title's hook in
`set_modify()` (`src/actions.c`); the arm `load_new_window` of `xschem_cmds_l()`
(`src/scheduler.c`). In each the items' lines stand in the order their receipts ask for:
in `tab_ctx_cmd`'s arm `close` C's guard is the first line and E's give-up comes after the
switch and before `xschem exit`; in `save_schematic()` A's question comes first and the
older box under `if(!asked && ...)`; in `carry_check()` A part 2's
`only_carried_and_no_file()` comes before `write_backup_leaving()`; in `ask_new_file()` A's
`door_stop_begin()` and `door_stop_log("xschem load")`, E's `door_before_box()` and D's
`asked_ok` do not share a line.

## The first run, before any change

The suites of the picks of A (`869f72d03`, `8764b4bcf`), B (`2255adb13`), C (`8d770b5bc`),
D (`ead893747`) and Y (`4c758e3d6`), each once on the arms it is registered for
(`hcases`: `--nogui`; `dcases`: `--logdir`, as that arm of `tests/run_regression.tcl` starts
it): every arm PASS, no red (`/home/analog/gbs15/R11/JT/before.txt`). So there was no red
that was the join's work or a fault of the merge.

## The sentences of the join's notes, and their rows

| the sentence | what was measured on the merged code | rows |
|---|---|---|
| THE ROAD: one bench in two tabs, each edited, File > `Quit Xschem`, `Yes`, A's question, `No`, the autosave file | The order is: box 1 names the first tab (`tab [3]`), `Yes` saves it at once; box 2 names the second tab; its `Yes` meets A's question (two buttons); `No`: the Quit stops, both tabs stay, the cell is as the first tab saved it, the autosave file holds the second tab's sheet; a second Quit asks about the second tab alone, by its number (`JT/p1.out`) | `A2098-J1` |
| ...under two spellings of the file's name | every answer is the one a single spelling gives | `A2098-J2`, `J4` |
| ...with the first tab's file read-only (B's words) | read as the first tab's AUTOSAVE file (B's rows B2099-B1): the second tab's edit says, once, the sentence that speaks of the other tab and its two ways; the first tab's `Yes` removes the read-only file with its save; after the `No` the file is there again, writable, with the second tab's sheet | `A2098-J3`, `J4` |
| the way down: J (`down`), B (`true`), F (the own-schematic line), A part 2, one row, the session log on | one tab that only carried the bench: under a point of a campaign the press is refused with B's sentence, a comment in the log, J's words stay; with the window free the press takes the cell's own schematic after `Yes` (`xschem descend -own -inst x9` in the log), makes no autosave file, J's words are down; the way up shows the bench as saved, with A's sentence (`JT/p2.out`) | `A2097-J1`, `J2` (the log) |
| `ask_save`'s packing; ruling R4 of C: the two-tab Quit's box at 1366x768 dragged to `wm minsize` | 457x164 comes down to 457x110; `Yes`, `Cancel`, `No` whole inside its edge; inside the screen before and after | `A2096-B5q` |
| ruling R5 of A: the ten-line box at 1366x768, dragged to its least height, under X's rule | 457x225 comes down to 457x110; both buttons whole inside its edge; by the pointer at the screen's lower right corner it is brought inside by `place_inside_screen`, and `geom_inside_screen` (the frame counted, issue 2155) answers its place unchanged before and after the drag. The same figures on a real 1366x768 Xvfb with openbox and with the room stood in for on 1920x1080 (`JT/p3_1366.out`, `JT/p3.out`) | `A2096-B4x` |
| `tab_ctx_cmd` after Y: `Close tab` still follows C's and E's rules | Y's two terminal entries say their box and leave the folder; a move under way and a Quit's form up: `Close tab` asks nothing, closes nothing, the move still under way (C before E); the Quit gone: the move is given up before the engine's one box (`JT/p5.out`) | `J1` of `test_tab_close_under_quit_form_2105` |
| `load_file_dialog`'s OK runs `file_dialog_ok_goes_in`: D's doors through that dialog still ask `Already open` once | File > `Open` (the setting on): once; OK opens the tab, Cancel nothing. File > `Open in new window`: once where the tab in front shows the sheet itself; NOTHING where another tab shows it, which is how that road was before this round and the one before (issue 1954, its Open point 4; the `rule` 1954 is in the user's queue): not built (`JT/p4.out`) | `T2109-J1`, `J2`, `J9` |
| D's `## Join`: `menu_invoke_logged`, and what the trunk held when D was built | `git diff ce551a8a6 HEAD -- src/action_registry.tcl` holds no line of `menu_invoke_logged` (Y changed the export procs of that file, nothing else did). D's log rows ran green on the merged code with `--logdir` in the first run (`T2109-L1` to `L3`, `T2110-L1` to `L3`, `L6` to `L8`, the suite of issue 2112). The reader's road R5 read again: the door answered OK leaves `xschem descend -inst x1` and no line of the tab, as in its table (`JT/p6.out`; the card `B-door-not-in-log` stands). Where A part 2 and D share a function (`ask_new_file()`): File > `Open` into the window, `save file?` `Yes`, `No` at A's question: the door stops before its Load form, the autosave file is written, the log holds one comment and no live line | `A2098-J5`, `J6` (the log) |

## The rows, and how each was seen red

Nothing was red before the join. Each row was run against a change of the product's Tcl made
for the run alone (logs `JT/logs/mutA_*.txt`, `mutB_*.txt`):

| rows | the change made for the run | what the row read |
|---|---|---|
| `A2096-B4x`, `A2096-B5q` (and A's own `B4`) | in `ask_save` the label packed before the buttons' row, as before issue 2096 | the buttons not in view after the drag: `{1 0 1}` |
| `A2098-J1`, `J3` | `hierarchy_tab_words` taken out of the question of `hierarchy_ask` | boxes 1 and 2 are not the tab's box: `0 0` |
| `J1` of `test_tab_close_under_quit_form_2105` | in `tab_ctx_cmd`'s arm `close`, E's give-up put before C's guard | under the Quit the move is given up and its sentence said |
| `A2097-J1` | `ase::ui::home_words_down` returns at once | the words of the trip still stand after the way down |
| `T2109-J1`, `J2` | `file_dialog_ok_goes_in` answers 1 always | the form stays at OK, nothing is asked, no tab |

`A2098-J2` and `J4` compare a road with the same road under one spelling: they go red when
the two differ. `A2097-J2`, `A2098-J5` and `J6` rest on C code (`descend_busy_say()`,
`descend_schematic()`, `backup_after_declined_save()`, `door_stop_log()`): not rebuilt for a
red; the items' own rows were red on the code before their cure (their receipts).

Where the rows are: `test_no_at_a_save_writes_autosave_2098.tcl` (group J, after W; its
stand-in for `Ask Save` now keeps the words), `test_way_down_of_a_tab_that_only_carried_2097.tcl`
(group J, after K; the same), `test_save_asks_after_another_tabs_save_2096.tcl` (group B,
after B5), `test_tab_close_under_quit_form_2105.tcl` (group J, after X),
`test_open_asks_already_open_once_2109.tcl` (group J, before L). No new suite; no list of
`tests/run_regression.tcl` is changed. No row of an item was turned or removed.

## Papers

Issue files 2096, 2097, 2098 and 2109: the rows' paragraph at the end of each; issue 2098
gains one Limits line (the tab in front after a Quit that stopped at a `No` about another
tab). No stamp line is changed. `doc/claude/TEST_LESSONS.md`: two lines at the end of
section 3.

## What was run after the last edit

`run_suites.sh` with `SUITE_TIMEOUT=400` on a private Xvfb with openbox, one suite at a time
(`/home/analog/gbs15/R11/JT/after.txt`, whole outputs in `JT/logs/after_*.txt`; the suite of
issue 2096 once more after its last line, `after2_*`): the suites of the picks of A, B, C,
D and Y again, `test_startup_quiz`, `test_issue_stamp`, `test_home_isolation`, and the suites
whose rules the new rows read (`test_move_given_up_at_quit_and_way_up_2113`,
`test_own_schematic_taken_is_logged_2119`, `test_ase_way_home_sentence_comes_down_2127`,
`test_form_frame_in_view_2155`), each on the arms it is registered for: EVERY ARM PASS, no
`FAIL`, `TIMEOUT` or `NORESULT`. The five suites that gained rows, `--logdir` arm, checks
before and after: issue 2098's 31 and 37, issue 2097's 15 and 17, issue 2096's 82 and 84,
issue 2105's 14 and 15, issue 2109's 11 and 14. The suites of issues 2097 and 2098 also on
the display arm with no session log: PASS, with `skip: A2097-J2` and `skip: A2098-J6`.

`tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11zt`: `terminators: 2 (want 2)`,
no duplicate in either list, `quiz: complete=1`. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

## COMMON point 76: what was searched

`/usr/bin/grep -rl -i 'Already open' doc/claude/issues`, crossed with `spelling`, `linked
folder`, `symbolic`: issues 1954 (Open 3 and 4) and 2101 (`The box Already open through a
linked folder is as it was (issue 2041, Open 2)`) hold the two things the probes met
(`Already open` is not asked for a second spelling of the path; File > `Open in new window`
asks nothing where another tab shows the sheet). `bash tests/headless/owed.sh show` (read
only): the `rule` entries 1954, 1978 and 2041 are open. Nothing of them was built. For the
open card O1: the words `pressed in`, `tab in front`, `back to the tab` in issues 1978,
2096, 2098 and 2104: no issue holds the question.

## What I did not reach

- The rows' reds for C code (above): not rebuilt.
- The road with the CELL's file read-only (the notes' "the first tab's file" was read as its
  autosave file, B's words).
- The drag of a box's edge by the pointer, as a hand drags it: the rows and the rehearsal
  set the box's height (`wm geometry`), on Xvfb with openbox; the user's Windows X server is
  the look card.
- G part 2's run key inside a menu pick's wait (it calls `xschem log_action -nothing` as D's
  door does): J_RUN's place, not driven here.

## About my own runs

One process tree at a time, each start behind `ok_to_run.sh`, niced; the guard never waited.
One probe of mine stood until its own `timeout 400` (`JT/p5.tcl`, its first version: `tkwait
visibility` on a window already shown; nothing of the product; nothing was signalled; the
lesson is in `TEST_LESSONS.md`). No C was built. Nothing was written outside
`/home/analog/g11zt` and `/home/analog/gbs15/R11/JT/`; the rehearsal's throwaway home was
under that folder and is removed.

## Confirm cards

none

## Open cards

### O1. After a `No` at the save's question, `this tab` is said about a tab that is no longer in front

Measured (`JT/p1.out`, `JT/p7.out`, the rehearsal `JT/reh/logs/jt1_1366.txt`; row
`A2098-J1` pins the tab in front): one bench in two tabs, an edit in each. File > `Quit
Xschem` pressed in tab [3]: `Yes` for tab [3], `Yes` for tab [4], `No` at `Another tab or
window of this xschem has saved ...`. The Quit stops and, as a Quit that stops always did,
tab [3] comes back in front. The Command window's last three lines then read:

    Not saved: another tab or window of this xschem has saved 'tb_bandgap.sch' since this tab read it. The file is as it was saved there, and this tab keeps its sheet. To keep both, save this tab's sheet under another name (File > Save as).
    # not saved, answered No: xschem save
    window 3 activated: tb_bandgap.sch

`this tab` is tab [4]; the tab in front is [3], whose File > `Save as` writes the sheet that
is already in the file. Nothing is lost (tab [4] keeps its `*`, its sheet is in the autosave
file), and a second Quit asks about tab [4] by its number. The same after the tab menu's
`Save` on a tab that is not in front (`No` at the question: the tab that was in front comes
back). The words are item A's (the user's card, answered `ask`); the way back to the pressed
tab is Quit's older rule (issue 1978) and the tab menu's.

Options:
1. The note names the tab where it can be another than the one left in front: `... tab [4]
   keeps its sheet. To keep both, go to that tab and save its sheet under another name (File
   > Save as).` (the number is the one C's box and the title bar show).
2. A door that a `No` at this question stopped leaves the asked tab in front (the Quit stops
   on the tab whose save was declined, as its second pass already does for a save that
   fails; a Cancel still goes back to the pressed tab).
3. As it is: the line `window 3 activated` stands two lines under the note.

Recommendation: 1 (words only, true wherever the user is left; it uses the name C's box
already gave the tab). Not built: a choice of words in a sentence the user answered a card
about.

### Not new, measured again on the merged code (the user's, in the queue)

- File > `Open in new window` asks `Already open` where the tab in front shows the sheet
  itself and NOT where another tab shows it: issue 1954, Open point 4 (`rule` 1954). The
  join's notes said "still ask `Already open` once" of both doors; row `T2109-J2` pins what
  stands.
- A second spelling of the bench's path (a linked folder) is opened in a second tab with no
  `Already open`: issue 1954, Open point 3; issue 2041, Open 2 (`rule` 2041).

## Look cards

### Look JT-1 (issues 2096, 2098, 2104): a Quit with one bench in two tabs

Run as typed at 1366x768, off screen, in a throwaway home (the tenth round's method;
`/home/analog/gbs15/R11/JT/reh/typed_jt.sh`, `cardjt1.tcl`; log `reh/logs/jt1_1366.txt`:
every step read as written below). Not pressed as a hand does: the drag of the box's edge in
step 5 (rows `A2096-B5q`, `B4x` set the height) and the `ls` of step 7.

- **S0.** In a second terminal: `cd` to the root of the tree, then
  `mkdir -p ~/r11try_jt && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r11try_jt/`
  and `./sky130A/run.sh ~/r11try_jt/tb_bandgap/schematic/tb_bandgap.sch --norecent`. If the
  Tip of the day comes up, press its `Close`. When done, `rm -r ~/r11try_jt`.

1. S0. Click the source `V5` in the sheet and press the Delete key: the title reads
   `xschem [3] - tb_bandgap.sch*`.
2. Click in the line of the Command window, type
   `xschem new_schematic create {} [xschem get schname]` and press Enter: the box `Already
   open` comes; press `OK`. A second tab is in front, the title reads `xschem [4] -
   tb_bandgap.sch`. Click the source `V4` and press the Delete key: `xschem [4] -
   tb_bandgap.sch*`.
3. Click the label of the FIRST tab in the tab row (the left one): the title reads
   `xschem [3] - tb_bandgap.sch*`.
4. File > `Quit Xschem`: the box `Ask Save` reads `Schematic "tb_bandgap.sch" has unsaved
   changes.` / `It is the sheet of tab [3], the tab in front (the title bar has its
   number).` / `Save changes before quitting?`. Press `Yes`.
5. The box comes again, now for `tab [4]`, and the title bar behind it reads `xschem [4] -
   ...`. Drag the box's lower edge up as far as it goes: `Yes`, `Cancel` and `No` stay in
   view (the text is cut). Press `Yes`.
6. A box `Ask Save` with two buttons comes: `Another tab or window of this xschem has saved
   'tb_bandgap.sch' since this tab read it.` / `Save this tab's sheet over it?` / `No leaves
   the file as it was saved there ...`. Press `No`.
7. xschem is up with both tabs. The first tab is in front, its title `xschem [3] -
   tb_bandgap.sch` with no `*`; the other tab's label reads `tb_bandgap.sch*`. The Command
   window reads `Not saved: another tab or window of this xschem has saved 'tb_bandgap.sch'
   since this tab read it. ...`, then `# not saved, answered No: xschem save` and `window 3
   activated: tb_bandgap.sch` (the open card O1 is about the first and the last of these
   lines). In another terminal,
   `ls ~/r11try_jt/tb_bandgap/schematic/` shows `tb_bandgap~.sch`: the second tab's sheet.
8. File > `Quit Xschem`: one box, about `tab [4]`; press `No`: xschem ends, and
   `tb_bandgap~.sch` is gone.
