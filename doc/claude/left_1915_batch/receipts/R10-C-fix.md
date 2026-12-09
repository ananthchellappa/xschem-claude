# R10-C: a `Yes` on a never-saved sheet opens `Save as`; the read-only mark; the box takes a key afresh; one more look at the name; the build stops where its flag is missing

Item C of the tenth round, issues 2032, 2033, 2035 and 2036 (all four numbers are used). Copy
`/home/analog/g10c` at `70c93099c`, not committed. The first cut was read by a second reader and
repaired on the driver's rulings, and the repair was read again: `## Repair pass`, `## Last
pass`, `## Cards` and `## Join with A and B` below hold the last state, and the sections
before them were brought to it where a pass changed what they say. Probes, logs and the kept binaries:
`/home/analog/gbs15/R10/C/` (`sc/` the probes, `logs/`, `p0/xschem` the build before the change,
`mine/` a backup of the edited sources, `NOTES.md`). Started 19:36, stopped before the file GO
(about 19:55), resumed 22:37, done 23:35; waited about 12 minutes in all for the load (above 14
before a probe and before several suites of the last two runs).

## The procs and C functions changed or added

C, `src/actions.c`: `sheet_never_saved()` (new), `never_saved_form()` (new),
`reload_keeps_readonly()` (new), `save()` (its `Yes` arm; repair pass: the record of a logged
line taken back after the form saved), `saveas()` (repair pass: the wait mark around the form;
last pass: the window compared after the wait).
C, `src/scheduler.c`: the `save` branch of `xschem_cmds_s()` (the word `asked`), the `saveas`
branch of `xschem_cmds_s()` (the mode only after a write), the `reload` branch of
`xschem_cmds_r()`, `is_untitled_basename()` (no longer static: `sheet_never_saved()` asks it),
the `get` branch (repair pass: the key `never_saved`), the `log_action` branch (last pass: the
word `-nothing`).
C, `src/callback.c`: `handle_key_press()` (the reload key).
C, `src/save.c`: `save_name_holds_it()` (new), `save_not_in_place_alert()` (new),
`save_schematic()`, and the fallback for `O_NOFOLLOW` replaced by an `#error`.
C, `src/xschem.h`: two feature-level blocks taken out; four declarations.
Tcl, `src/xschem.tcl`: `ask_save_key_up` (new), `ask_save_key` (new), `ask_save` (its
bindings), `save_not_in_place_words` (new), `save_not_in_place_alert` (new), `hierarchy_ask`,
`hierarchy_carry_saves`, `hierarchy_carry_drops` (in each, `xschem save` became `xschem save
asked`; last pass: the save's answer is read beside the sheet's mark); repair pass:
`save_never_saved_door` (new), `save_door`; last pass: `save_other_tab_words` (new),
`save_other_tab_alert` (new).
Tcl, `src/action_registry.tcl` (repair pass, last pass): `menu_action_logged`.
`src/startup_quiz_bank.tcl`: six questions added (one of them in the repair pass, which also
corrected the first), one proof corrected.

## What is built

Each card's `Today` was measured first on the code before the change (the binary of
`/home/analog/gopw`, byte-identical to this copy's build of 17:30), then again on the build
after it, with the product's own boxes on a private Xvfb with openbox.

### Issue 2032: `Yes` on a never-saved sheet (card `yes-at-save-file-on-a-never-saved-sheet-...`, `form`)

Today (probe `sc/t1.tcl`, logs `t1_bef_*.txt`): a never-saved sheet with one device; `Yes`
wrote `untitled.sch` (162 bytes) into the startup folder with no form at File > `Open`, Ctrl-o,
File > `Clear Schematic`, Ctrl-n, a typed `xschem load`, Ctrl-w in a second tab, File > `Quit
Xschem` and the close button. The cause: `save()` and the `save` branch of the dispatcher open
the form only for the empty name; an untitled sheet has a name.

Now (`t1_aft_*.txt`): at each of those doors `Yes` opens `Save As (schematic)`; with a library
and a cell given the sheet is written there, the startup folder is empty afterwards, and the
door goes on. `Cancel` in the form, the form closed by its corner, a name that cannot be
written: the door stops, the sheet, its `*` and its autosave file are as they were.

The doors whose `Yes` saves, and what each does:

| door | road | before | now |
|---|---|---|---|
| File > `Open`, Ctrl-o, the toolbar's Open | `ask_new_file()` -> `save(1,0)` | `untitled.sch` written | the form |
| File > `Clear Schematic`, Ctrl-n, `Clear Symbol` | `clear_schematic()` -> `save(1,0)` | written | the form |
| a typed `xschem load`, `load -gui` in place, `-window` | the `load` branch -> `save(1,0)` | written | the form |
| the way down into an embedded symbol | `save(1,1)` (save.c) | (not driven) | the form (by reading: the same `save()`) |
| Ctrl-w, File > `Quit Xschem`, the close button | `hierarchy_ask` -> `xschem save asked` | written | the form |
| Ctrl-w from inside a block of a never-saved bench (the close's walk) | `hierarchy_carry_saves`, `hierarchy_carry_drops` -> `xschem save asked` | written (`t9_bef_yes-save.txt`) | the form when the walk reaches the bench; its Cancel stops the close there (`t9_aft_*.txt`) |
| the way up (`Save changes to this cell before returning...`) | `go_back()` | never an untitled sheet | unchanged |
| File > `Reload` | asks `Are you sure`, saves nothing; refused for a never-saved sheet (issue 1995) | unchanged | unchanged |
| the recent files | a new tab, no question | unchanged | unchanged |
| File > `Close schematic` (the menu), a tab's close button | the box `UNSAVED data: want to exit?` (OK, Cancel): it cannot save | unchanged | unchanged |
| File > `Save`, the toolbar's and the tab menu's Save | `save_never_saved_door` -> `xschem save asked` | `untitled.sch` written, no question | the form, as at the key (repair pass, R3) |

States beside it that were driven (probe `sc/t5.tcl`, `t5_aft_*.txt`): a capacitor in hand at
the `Yes` (given up before the form: the saved file holds the placed device and no capacitor);
the form closed by its corner; a never-saved symbol sheet (`Save As (symbol)`); a second tab
and a click on it while the form waits (nothing switches, the busy count is 1; after the form's
Cancel the count is 0, a key reaches the first tab and both tabs switch); two tabs with Ctrl-w
in the second; an empty never-saved sheet over a cell that holds a design (the question's `No`
stops the door: row Y10).

### Issue 2033: the read-only mark (card `read-only-mark-comes-after-a-cancelled-save-as-...`, `both`)

Today (probe `sc/t2.tcl`, `t2_bef_*.txt`): after File > `Save as` and `Cancel` on an untitled
sheet the title reads `untitled.sch* (read-only)`; measured further (the card had not): the
next Delete key is refused with `View is Read Only.` and File > `Save` is refused with the
read-only sentence. A sheet made read-only became editable by the same cancelled form; a sheet
made editable over a file of mode 444 became read-only again. After File > `Reload`, the reload
key, the toolbar's road and `xschem reload` a sheet made read-only was editable (the next
Delete key removed a device); a block in browse mode came back editable too. The causes: the
`saveas` branch of the dispatcher worked the mode out from the file after every Save as, and
`load_schematic()` sets a sheet that is read anew editable unless its file cannot be written.

Now (`t2_aft_*.txt`): a Save as that wrote nothing leaves the mode and the title; a Reload
keeps a read-only sheet read-only at all four roads; an edit is then refused as it was before
the reload. **The one place where the user changes the mode** is Edit > `Make Read Only` /
`Make Editable` (`toggle_readonly`). **A sheet whose file became writable meanwhile** (opened
read-only because of its file): after a Reload the title still reads `(read-only)`, and Edit >
`Make Editable` makes it editable (case `reload-444-then-writable`).

### Issue 2035: the box and a held key (card `ctrl-n-pressed-twice-or-held-...`, `fresh`)

Today, with REAL keys (probe `sc/t3.tcl`; `sc/xkey.c` presses and lets go through the XTEST
extension, so the server repeats a held key by itself; `t3_bef_*.txt`): Ctrl-n held 2.5 s, Ctrl-n
pressed once more with Control down, and Control let go first with `n` still held each answered
`save file?` with `No`: the window was `untitled.sch`, empty, and the bench's autosave file was
gone. Inside a block the question about the bench was answered the same way. The stream, as
logged: every repeat is a release and a press of `n` with ONE time stamp (press minus release:
0 ms, 46 of 46), carrying the Control bit while Control is down.

Now (`t3_aft_*.txt`): in all four cases the box is still up and the sheet, its edit, its `*`
and the autosave file are as they were; a real Escape then cancels; `n`, `y` and Return pressed
afresh answer No, Yes, Yes as before. The rule is in `ask_save`, so it holds at every door of
the box (the close's and Quit's questions, the bench above a block, `Save anyway?`, the way up).

### Issue 2036, the look (card `link-swapped-in-at-the-last-instant-...`, `look`)

Today: the card's own measurement by a real race stands. Seen again on a build that has the
checks' door and makes the swap but does not look (`p0/xschem_door_without_look`, log
`s2036_dooronly_gui.log`): row L2 read `{1 0 link 1 0 ...}`: the answer 1, no `*`, the cell a
link, the autosave file removed.

Now (probe `sc/t4.tcl`, `t4_aft_*.txt`): with the name swapped for a link, for another file, or
taken away at the look, `xschem save` answers 0, the `*` and the autosave file stay, the link
or the other file is left as it is, the file the link leads to is byte for byte as it was, and
the alert (725 pixels wide, wrapped, inside the screen) says the sentence quoted in the issue
file. **The cure it names was followed right after it**: File > `Save as` under another name
wrote the sheet with its edit and the `*` went. A second File > `Save` is asked `Has been
changed since opening. Save anyway?` (answered No there).

### Issue 2036, the build (card `build-on-another-unix-...`, `loud`)

- The fallback `#define O_NOFOLLOW 0` in `src/save.c` is replaced by an `#error` in the same
  place (inside the unix part). Seen: a copy of `save.c` that asks for the 2001 level stops at
  the `#error` first (`logs/noflag_after.log`); the same copy of the file before the change
  said nothing about the flag (`logs/noflag_before.log`).
- The two lines of `src/xschem.h` are taken out (not moved: see the decisions).
- Built FROM CLEAN before the change and after it (`make -C src clean`, serial): the
  compiler's warnings are the same six, text for text with the line numbers taken off
  (`logs/w_before.txt`, `logs/w_after.txt`; `logs/build_before.log`, `logs/build_after.log`).

### In the user's form

Their rc (the Cadence key form), a copy of their settings in a throwaway HOME with the Tip of
the day up, their start sheet, 1366x768 under openbox (`sc/user.sh`, `sc/t6.tcl`, log
`u1.txt`). Nothing was edited or saved in a sheet of the tree: the never-saved sheet was in a
second tab and the form's `Save` was not pressed there (it was on the fixture). File > `Open`,
`Yes`: the form came at `506x204+0+0`, every button inside the screen, clear of the Tip of the
day; `Cancel` left all as it was. File > `Clear Schematic`, `Yes`, the form closed by its
corner: the same. Ctrl-w, `Yes`, `Cancel`: the tab is still there. `save file?` with a real
Ctrl-n while it is up: the box stays; a real Escape cancels. Down into the first block of the
start sheet (browse mode, `(read-only)`), File > `Reload`, `Yes`: still `(read-only)`; back up
the bench is editable. Afterwards the tree holds no autosave file and no change outside this
item's files.

### A session log replayed

File > `Open` on a never-saved sheet, `Yes`, the form's `Save`, the picked sheet, with the
action log on (`sc/t7.tcl`, `t7_aft_y.txt`). The log holds `xschem saveas {<the name given>}
schematic` and `xschem load {<the picked sheet>}`. Replayed with Tools > `Replay action log...`'s
own proc on a never-saved sheet: the sheet is written under that name again and the session's
sheet is in the window. With the cell's folder gone the replayed `saveas` fails with the save's
alert and the load goes on (`t7_aft_x.txt`): as for any replayed Save as.

## The rows, and how each was seen red

All four suites were run first with the binary and the Tcl of before
(`XSCHEM=/home/analog/gopw/src/xschem tests/headless/run_suites.sh <suite>`).

- `test_yes_on_never_saved_sheet_opens_save_as_2032` (the display arm's list): before, 13 rows
  red (Y1, Y1b, Y2, Y3, Y4, Y5, Y6, group Y stopped at Y10, H1, H2, R1, R2, L1): each `Yes`
  wrote an `untitled*.sch` into the startup folder. After the first cut: 19 checks; after the
  repair pass (rows S, W and G): 31, and 40 with the action log on; after the last pass (rows
  W4 to W6, G10, G11): 36 and 47.
- `test_readonly_mark_changes_only_when_asked_2033` (both lists): before, 9 rows red with a
  display (A1, A2, A3, A4, R1, R2, R3, R4, R7) and 8 without one (no R3). After the first cut:
  15 and 14; after the repair pass (row A6): 16 and 15.
- `test_ask_save_key_pressed_afresh_2035` (the display arm's list): before, 10 rows red (K1,
  K2, K3, K4, K5, K12, K13, D1, D2, D3); D1 read the cleared window and the removed autosave
  file. After: 19 checks. Its keys are generated in the measured shape of the server's stream.
- `test_save_looks_at_the_name_once_more_2036` (both lists): before, 9 rows red (L1 to L8:
  the look is not made, so nothing can be swapped at it). On the build with the door and no
  look, 6 rows red with the damage itself (L2, L2b, L4, L5, L6, L7). Rows B1 and B3 red over
  the source text of before (`sc/brows.tcl` over `git show HEAD:src/save.c` and `xschem.h`:
  `B1 1 0`, `B3 1`). After: 17 checks on both arms.

No suite of mine was run eight copies at once (COMMON, point 57 forbids it); the polled hands
in them record before they act and take a box down with a named answer when it is still up.

## What was run, with the verdict lines

(These are the first cut's runs; the runs on the repair pass's build are in `## Repair pass`.)

Both arms through `tests/headless/run_suites.sh`, one at a time (`logs/VERDICTS`,
`logs/VERDICTS.first`). The last runs, after the last build:

All of these ran after the last build (58 runs: 56 pass; `test_save_as_form` reports `NORESULT`
without a display, as on the code before the change (new defect N3); `test_close_other_window_1720`
skips itself without a display). The family the brief names, the suites that press keys into the
box or read the save's alerts, and the fences of COMMON.md points 8, 15, 47 and 55:

    no display             | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (2 checks)
    display                | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (19 checks)
    no display             | PASS test_readonly_mark_changes_only_when_asked_2033 RESULT: ALL PASS (14 checks)
    display                | PASS test_readonly_mark_changes_only_when_asked_2033 RESULT: ALL PASS (15 checks)
    no display             | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (2 checks)
    display                | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (19 checks)
    no display             | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    display                | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    no display             | PASS test_pristine_untitled_basename RESULT: ALL PASS (2 checks)
    display                | PASS test_pristine_untitled_basename RESULT: ALL PASS (2 checks)
    no display             | PASS test_untitled_name_dir_0323 RESULT: ALL PASS (8 checks)
    display                | PASS test_untitled_name_dir_0323 RESULT: ALL PASS (8 checks)
    no display             | PASS test_doors_ask_before_sheet_goes_1994 RESULT: ALL PASS (3 checks)
    display                | PASS test_doors_ask_before_sheet_goes_1994 RESULT: ALL PASS (94 checks)
    no display             | PASS test_file_doors_ask_1959 RESULT: ALL PASS (16 checks)
    display                | PASS test_file_doors_ask_1959 RESULT: ALL PASS (64 checks)
    no display             | PASS test_xschem_save_answers_1993 RESULT: ALL PASS (17 checks)
    display                | PASS test_xschem_save_answers_1993 RESULT: ALL PASS (17 checks)
    no display             | PASS test_save_unwritable_says_1960 RESULT: ALL PASS (10 checks)
    display                | PASS test_save_unwritable_says_1960 RESULT: ALL PASS (18 checks)
    no display             | PASS test_no_untitled_litter RESULT: ALL PASS (21 checks)
    display                | PASS test_no_untitled_litter RESULT: ALL PASS (21 checks)
    display, action log on | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    display, action log on | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (19 checks)
    display, action log on | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (19 checks)
    no display             | PASS test_autosave_mode_and_new_hidden_file_1990 RESULT: ALL PASS (32 checks)
    display                | PASS test_autosave_mode_and_new_hidden_file_1990 RESULT: ALL PASS (32 checks)
    no display             | PASS test_save_written_beside_and_renamed_1974 RESULT: ALL PASS (38 checks)
    display                | PASS test_save_written_beside_and_renamed_1974 RESULT: ALL PASS (46 checks)
    no display             | NORESULT test_save_as_form (exit 0 — binary never reported)
    display                | PASS test_save_as_form RESULT: ALL PASS
    no display             | PASS test_readonly RESULT: ALL PASS
    display                | PASS test_readonly RESULT: ALL PASS
    no display             | PASS test_reopen_readonly RESULT: ALL PASS
    display                | PASS test_reopen_readonly RESULT: ALL PASS
    no display             | PASS test_unreadable_file_is_not_loaded_1995 RESULT: ALL PASS (13 checks)
    display                | PASS test_unreadable_file_is_not_loaded_1995 RESULT: ALL PASS (32 checks)
    no display             | PASS test_in_hand_given_up_when_sheet_replaced_1996 RESULT: ALL PASS (17 checks)
    display                | PASS test_in_hand_given_up_when_sheet_replaced_1996 RESULT: ALL PASS (35 checks)
    no display             | PASS test_other_writes_say_it_1975 RESULT: ALL PASS (16 checks)
    display                | PASS test_other_writes_say_it_1975 RESULT: ALL PASS (18 checks)
    no display             | PASS test_quit_asks_first_1978 RESULT: ALL PASS (23 checks)
    display                | PASS test_quit_asks_first_1978 RESULT: ALL PASS (38 checks)
    no display             | PASS test_check_and_save RESULT: ALL PASS (15 checks)
    display                | PASS test_check_and_save RESULT: ALL PASS (21 checks)
    no display             | SKIP test_close_other_window_1720 (self-skipped: nothing runs without a display)
    display                | PASS test_close_other_window_1720 RESULT: ALL PASS (137 checks)
    no display             | PASS test_autosave_sentence_names_the_cause_1992 RESULT: ALL PASS (25 checks)
    display                | PASS test_autosave_sentence_names_the_cause_1992 RESULT: ALL PASS (32 checks)
    no display             | PASS test_fluid_capture_1817 RESULT: ALL PASS
    display                | PASS test_fluid_capture_1817 RESULT: ALL PASS
    no display             | PASS test_ase_simchoice_1395 RESULT: ALL PASS (31 checks)
    display                | PASS test_ase_simchoice_1395 RESULT: ALL PASS (31 checks)
    no display             | PASS test_issue_stamp RESULT: ALL PASS (102 checks)
    no display             | PASS test_home_isolation RESULT: ALL PASS (123 checks)
    no display             | PASS test_startup_quiz RESULT: ALL PASS (506 checks)
    no display             | PASS test_ase_saved_results_1705 RESULT: ALL PASS (79 checks)
    no display             | PASS test_registered_banner_1626 RESULT: ALL PASS (10 checks)

## Decisions that are the user's (what changed that nobody asked for)

1. **A Save as that FAILED leaves the mode too**, not only one that was cancelled. A sheet made
   editable over a file that cannot be written, File > `Save as` pressed on its own library:
   after the alert it used to be read-only again (issue 1960 said so, rows A4 and A5 of
   `test_save_unwritable_says_1960` read it). It now stays editable, as the user made it; the
   next File > `Save` says the same alert again. Those two rows are turned and the sentence in
   issue 1960's file is corrected. The alternative: only a form that was given up leaves the
   mode, and a write that failed works it out from the file as before (a sheet made read-only
   by the user then still comes back editable after a failed Save as).
2. **A block in browse mode stays read-only through a Reload.** Before, a Reload made it
   editable with nothing said.
3. **A sheet opened read-only because of its file stays read-only through a Reload after the
   file became writable**; Edit > `Make Editable` is the door.
4. **Ctrl-y, Alt-y, Ctrl-n and Alt-n no longer answer the box** (they did). The alternative:
   only the repeat is dropped; Ctrl-n pressed a second time then answers `No` again, which the
   card's title names.
5. **A held Return or Escape repeats without answering** a box that came up under it: File >
   `Clear Schematic` chosen in the menu with Return held (before, the repeat answered `Yes`:
   the bench was saved and cleared). Not at the box of a line typed in the Command window:
   that box does not hold the keyboard, before or after (card C6).
6. **The window is busy while the Save as form is up, at every road to the form** (no key
   edits, no tab switch, nothing said). In the first cut only at a `Yes`; since the repair
   pass at File > `Save as` and the keys too (R2, the cure of N2).
7. **File > `Save` from the menu, the toolbar's Save and the tab menu's Save on a never-saved
   sheet open the Save as form**, as Ctrl-s does (repair pass, R3; they wrote `untitled.sch` in
   the startup folder). A typed or scripted `xschem save` writes as before.
8. **"Never saved" is the tool's untitled name with no file under it.** A sheet the user named
   at the start (`xschem newcell.sch`, no file yet) is written under that name at a `Yes`.
9. **The cure the alert of issue 2036 names is `Save as` with another name**, because a second
   File > `Save`, answered `Yes` at `Save anyway?`, writes through the link.
10. **The two lines of `xschem.h` were taken out, not moved.** Moved to where they take effect
    they would set the 2001 level for every file and name the level twice in `save.c`.
11. **The checks' door `::save_last_look_for_test`** stands in the product, read at the look
    and not used (as issue 1990's `::part_file_full_for_test`).
12. `xschem save` takes a word, `asked`, and `xschem get` a key, `never_saved`; a session log
    gets `xschem saveas {<name>} schematic` at such a `Yes`, followed by the door's own line
    (repair pass, R1); after File > `Clear Schematic` answered `Yes` the new sheet is
    `untitled.sch` (it was `untitled-1.sch`, because `untitled.sch` had just been written).

## New defects met beside the item (not cured)

- **N1 (CURED in the repair pass, R3).** File > `Save` (menu), the toolbar's Save and the tab
  menu's Save on a never-saved sheet wrote `untitled.sch` in the startup folder with nothing
  said (`t1_bef_save-menu.txt`, `t1_aft_save-menu.txt`).
- **N2 (older; CURED in the repair pass, R2; driven: `sc/t8.tcl`, `t8_aft_x.txt`).** File > `Save as` on an edited bench, a
  click on another tab while the form waits, then the form's `Save`: THE OTHER TAB'S sheet is
  written under the name given and that tab is renamed to it; the bench is still unsaved. The
  form has no grab and File > `Save as` does not mark the window busy, so `saveas()` saves
  whatever window is current when the form ends. The mark is now in `saveas()` itself, around
  the call that waits for the form.
- **N3.** `tests/headless/test_save_as_form` (not registered) reports `NORESULT` on the arm
  without a display, on the code before the change too.
- **N4.** ASE-L's `Save State?` box (`ase::ui::ask_save_close`) takes `y` and `n` the old way.
  No door opens it with `y` or `n`, so a held key does not answer it today.

## Gaps I know of

- The user's Windows X server was not measured for what it sends for a held key (issue 2035,
  Limits and Open 3): a look for the user with the stock keys.
- The way down into an embedded symbol from a never-saved sheet was read, not driven.
- Closing the window by its close button while the form waits: the reader drove it at a `Yes`
  (its question comes over the form; `Cancel` at both leaves all as it was); a `Yes` at that
  second question was not driven by either of us.
- No other unix and no Windows build was made.
- The full regression was not run (the driver's).

## What the driver must decide

Nothing is left for a ruling of mine: R1 to R9 and S1 to S3 are built or written as ruled
(`## Repair pass`, `## Last pass`). For the join: `saveas()` is A's function too and
`hierarchy_ask` is J's too; the places are in `## Join with A and B`.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify10_C.md`: 0 high, 2 medium, 4 low)
and the rulings `/home/analog/gbs15/R10/rulings10_C.md` (R1 to R9), 9 December, 00:09 to 00:45.
The first cut's binary was kept first (`/home/analog/gbs15/R10/C/p1/xschem`). Nothing
committed; `snap.sh C 2` taken. Probes of the pass: `/home/analog/gbs15/R10/C/sc/r1.tcl` (the
action log at every door), `r2.tcl` (the mark at the keys' roads), the reader's `Cv/sc/p2.tcl`
run again; the cards: `/home/analog/gbs15/R10/C/reh/`.

**How each red was taken.** The new rows were written first and run on the tree as the first
cut left it (its build is the kept `p1/xschem`; its Tcl unchanged), BEFORE any line of C or Tcl
of this pass (`logs/r_cut1_2032_gui.log`, `r_cut1_2032_logdir.log`, `r_cut1_2033_gui.log`):

- display arm, 7 rows red: S1, S2, S3 (File > `Save` and the toolbar's Save wrote
  `untitled.sch`, no form), W1, W1b, W2 (the click on the other tab was taken:
  `front-stays=0 busy=0`, and the file held blk's pin and no `V1`), L1 (the litter of S).
- with the action log on, 15 rows red: those seven and G1, G2 (replayed: `{0 1 0}`, the saved
  cell with the device, where the session ended on `{1 0 0}`), G3, G4, G5, G8, G9; G6 was red
  by the row's own mistake (the log also holds the answer line `#= <file>` of a command; the
  row now leaves such lines out) and is green on the first cut once corrected.
- NOT red on the first cut, and meant so: W3, W3b (a key's road: the key's handler held the
  window already, the tab click was never taken there), S4, S5, G7 (unchanged behaviours).
- A6 of the suite of issue 2033 (R4) is green on the first cut and red on the code before the
  round (`logs/r_bef_2033_gui.log`): it reads what R5 keeps. In that run it was red as an ABORT
  of group A (its `xschem save` raised there: the sheet was read-only again), not by its own
  line; since the last pass the row catches the raise and is red by name on the code before
  the round (`logs/t_bef_2033_gui.log`: `FAIL: A6 ... {0 raised 1 1 0 1 1 1}`).

**R1 (F1, the action log): built.** After a form that saved, `save()` takes back the record
that a line was logged (`actionlog_cmd_logged = 0`), so the wrappers of a pick, a key and a
typed line write the door's own line after the form's. Measured at every door, before the
change (`logs/r1_aft_cut1.txt`) and after it (`logs/r1_aft_p2.txt`, `r1_aft_p2b.txt`), each on a
never-saved sheet with one device, `Yes`, the form's `Save`:

| door | the log's lines on the first cut | after the pass |
|---|---|---|
| File > `Clear Schematic` | the `saveas` line alone | the `saveas` line, `xschem clear schematic` |
| Ctrl-n (stock key) | the `saveas` line alone | the `saveas` line, `xschem clear schematic` |
| File > `Clear Symbol` | the `saveas` line alone | the `saveas` line, `xschem clear symbol` |
| `xschem clear schematic` typed in the Command window | the `saveas` line alone | the `saveas` line, `xschem clear schematic` |
| File > `Open`, a sheet picked | the `saveas` line, `xschem load {<sheet>}` | the same |
| File > `Open`, the file dialog cancelled | the `saveas` line alone | the `saveas` line, `xschem load` (what a cancelled Open logs: a replay shows the dialog) |
| Ctrl-w in a tab (the reader's row `L.c`) | the `saveas` line, `xschem new_schematic destroy ...` | not touched by the pass |
| File > `Quit Xschem` | the `saveas` line (before the round: `xschem save`) | the same |
| `Yes` and the form's `Cancel`, `Cancel` at the question | `xschem clear schematic` | the same |

The record is taken back only in `save()`'s `Yes` arm, where the door goes on to something
else; on the road `xschem save asked` (the close's and Quit's `Yes`, File > `Save`) the form's
line is the whole record. Rows G1 to G7 read the log and replay it.

**R2 (O1, my N2): cured in `saveas()`, for ALL SIX CALLERS.** `window_wait_mark()` before the
one `tcleval()` that waits for the form and `window_wait_unmark()` right after its answer is
copied; the mark that `never_saved_form()` had is taken out (the form's own wait has it).
Measured:

- the menu's road (the reader's `p2.tcl`, `logs/p2_aft_p2.txt`): with the form up a click on
  the other tab leaves `tb.sch` in front (`sem=1`); the form's `Save` writes `mine.sch` with
  `V1` and no `R7` (485 bytes: the bench); the other tab is `other.sch`, untouched.
- the keys' roads (`logs/r2_aft_p2.txt`): Ctrl-s on a never-saved sheet (K1 `Save`, K2
  `Cancel`), Ctrl-Shift-S (K3) and Ctrl-Alt-s, Save as symbol (K4): the count while the form
  is up is 2 (the key handler's own and the mark: it nests), the tab click is not taken, the
  file holds this sheet; afterwards every tab comes in front, its count is 0 and the key `w`
  reaches it. No window is left deaf.
- the form's own buttons under the mark: `Legacy Xschem` brings its file dialog (B1) and
  `Browse…` its Library Browser (B2); after `Cancel` the counts are 0.
- `xschem saveas <name>` typed: answered 1, no form, nothing marked (T1).
- kept: the answer 1 or 0 and the read-only lines after it in the `saveas` branch (rows A1 to
  A6 of the suite of issue 2033); nothing of A's is in this copy.

**R3 (my N1): BUILT.** File > `Save` from the menu, the toolbar's Save and the tab menu's Save
on a never-saved sheet open the Save as form (`save_never_saved_door`, asked by
`menu_action_logged` and `save_door`; `xschem get never_saved`; `xschem save asked`). The test
is `sheet_never_saved()` (the untitled name and no file under it), which every sheet the
key's test (`untitled` anywhere in the path) takes for never-saved passes too, and which does
not send a saved sheet in a folder called `untitled...` to the form. A typed or scripted
`xschem save` is unchanged (row S4). About seventeen lines of code, over the stop rule's
ten. Grepped first: the suites that press the menu's or the toolbar's Save
(`test_edited_sheets_say_it_1950`, `test_save_reload_copy_selflog`, `test_save_unwritable_says_1960`,
`test_xschem_save_answers_1993`) do it on a sheet that has a file; no row outside this item's
suites changed its expectation, and `test_no_untitled_litter` is green on both arms. Log:
the form's `Save` logs the `saveas` line alone; the form given up logged `xschem save asked` at
the menu and nothing at the toolbar's button (measured: `r1_aft_p2b.txt`, rows C, C2, D, D2, D3);
since the last pass it logs nothing at the menu either (S1).

**R4 (rows):** G1 to G9 read the action log; A6 of the suite of issue 2033 reads the next File
> `Save` on the sheet a failed Save as left editable (the same alert again, the file as it
was). **R5:** stands (card C1). **R6:** NOT built; issue 2035's sentences say what holds (the
rule is for a box that holds the keyboard; at the box of a typed line no key answers, before
or after; the held Return of the menu is the measured case); card C6. **R7:** one Limits line
in issue 2032 (a replayed Save as into a cell whose folders are gone). **R8:** `## Cards`
below, every card run as typed. **R9:** `## Join with A and B` below.

**Also in the pass:** the quiz question of issue 2032 is corrected (File > `Save` and the
toolbar's Save open the form) and one question is added for the form's wait (topic `Save as`,
now 4; a false statement); a second bullet in `doc/claude/TEST_LESSONS.md` section 3, right
after the first (a door that gains a step which logs itself loses its own line).

**The suites, on the pass's build** (one at a time, `tests/headless/run_suites.sh`; 62 runs: 59
pass after the quiz question was shortened, 1 self-skip, 1 `NORESULT` that is the same on the
code before the round, and the one red named below):

    no display             | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (2 checks)
    display                | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (31 checks)
    no display             | PASS test_readonly_mark_changes_only_when_asked_2033 RESULT: ALL PASS (15 checks)
    display                | PASS test_readonly_mark_changes_only_when_asked_2033 RESULT: ALL PASS (16 checks)
    no display             | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (2 checks)
    display                | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (19 checks)
    no display             | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    display                | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    no display             | PASS test_doors_ask_before_sheet_goes_1994 RESULT: ALL PASS (3 checks)
    display                | PASS test_doors_ask_before_sheet_goes_1994 RESULT: ALL PASS (94 checks)
    no display             | PASS test_autosave_mode_and_new_hidden_file_1990 RESULT: ALL PASS (32 checks)
    display                | PASS test_autosave_mode_and_new_hidden_file_1990 RESULT: ALL PASS (32 checks)
    no display             | PASS test_xschem_save_answers_1993 RESULT: ALL PASS (17 checks)
    display                | PASS test_xschem_save_answers_1993 RESULT: ALL PASS (17 checks)
    no display             | PASS test_save_written_beside_and_renamed_1974 RESULT: ALL PASS (38 checks)
    display                | PASS test_save_written_beside_and_renamed_1974 RESULT: ALL PASS (46 checks)
    no display             | PASS test_save_unwritable_says_1960 RESULT: ALL PASS (10 checks)
    display                | PASS test_save_unwritable_says_1960 RESULT: ALL PASS (18 checks)
    no display             | NORESULT test_save_as_form (exit 0 — binary never reported)
    display                | PASS test_save_as_form RESULT: ALL PASS
    no display             | PASS test_readonly RESULT: ALL PASS
    display                | PASS test_readonly RESULT: ALL PASS
    no display             | PASS test_reopen_readonly RESULT: ALL PASS
    display                | PASS test_reopen_readonly RESULT: ALL PASS
    no display             | PASS test_untitled_name_dir_0323 RESULT: ALL PASS (8 checks)
    display                | PASS test_untitled_name_dir_0323 RESULT: ALL PASS (8 checks)
    no display             | PASS test_pristine_untitled_basename RESULT: ALL PASS (2 checks)
    display                | PASS test_pristine_untitled_basename RESULT: ALL PASS (2 checks)
    no display             | PASS test_file_doors_ask_1959 RESULT: ALL PASS (16 checks)
    display                | PASS test_file_doors_ask_1959 RESULT: ALL PASS (64 checks)
    no display             | PASS test_unreadable_file_is_not_loaded_1995 RESULT: ALL PASS (13 checks)
    display                | PASS test_unreadable_file_is_not_loaded_1995 RESULT: ALL PASS (32 checks)
    no display             | PASS test_in_hand_given_up_when_sheet_replaced_1996 RESULT: ALL PASS (17 checks)
    display                | PASS test_in_hand_given_up_when_sheet_replaced_1996 RESULT: ALL PASS (35 checks)
    no display             | PASS test_other_writes_say_it_1975 RESULT: ALL PASS (16 checks)
    display                | PASS test_other_writes_say_it_1975 RESULT: ALL PASS (18 checks)
    no display             | PASS test_quit_asks_first_1978 RESULT: ALL PASS (23 checks)
    display                | PASS test_quit_asks_first_1978 RESULT: ALL PASS (38 checks)
    no display             | PASS test_check_and_save RESULT: ALL PASS (15 checks)
    display                | PASS test_check_and_save RESULT: ALL PASS (21 checks)
    no display             | SKIP test_close_other_window_1720 (self-skipped: nothing runs without a display)
    display                | PASS test_close_other_window_1720 RESULT: ALL PASS (137 checks)
    no display             | PASS test_autosave_sentence_names_the_cause_1992 RESULT: ALL PASS (25 checks)
    display                | PASS test_autosave_sentence_names_the_cause_1992 RESULT: ALL PASS (32 checks)
    no display             | PASS test_fluid_capture_1817 RESULT: ALL PASS
    display                | PASS test_fluid_capture_1817 RESULT: ALL PASS
    no display             | PASS test_ase_simchoice_1395 RESULT: ALL PASS (31 checks)
    display                | PASS test_ase_simchoice_1395 RESULT: ALL PASS (31 checks)
    no display             | PASS test_wait_marks_same_window_1963 RESULT: ALL PASS (3 checks)
    display                | PASS test_wait_marks_same_window_1963 RESULT: ALL PASS (15 checks)
    no display             | PASS test_no_untitled_litter RESULT: ALL PASS (21 checks)
    display                | PASS test_no_untitled_litter RESULT: ALL PASS (21 checks)
    display, action log on | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (40 checks)
    display, action log on | PASS test_readonly_mark_changes_only_when_asked_2033 RESULT: ALL PASS (16 checks)
    display, action log on | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (19 checks)
    display, action log on | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    no display             | PASS test_issue_stamp RESULT: ALL PASS (102 checks)
    no display             | PASS test_home_isolation RESULT: ALL PASS (123 checks)
    no display             | FAIL test_startup_quiz RESULT: 1 FAILED (506 passed)   <- row A9: the corrected question's explanation was 443 characters (budget 420); shortened
    no display             | PASS test_startup_quiz RESULT: ALL PASS (507 checks)   <- run again after it
    no display             | PASS test_ase_saved_results_1705 RESULT: ALL PASS (79 checks)
    no display             | PASS test_registered_banner_1626 RESULT: ALL PASS (10 checks)

After the last change of a paper (the issue files, this receipt): `test_issue_stamp` once more
without a display, ALL PASS (102 checks), and `tclsh tests/headless/issue_stamp.tcl`: `ok (0
problems)`.

**The load.** Read before every build, suite, probe and card; above 14.0 a `sleep 60`:
4 waits of 60 seconds in this pass (14.35, 14.31, 17.76, 18.32), 240 seconds in all; every start was made at 14.0 or below. One process tree at a time. Each card's throwaway HOME, with its scratch copy,
was removed at the run's end; nothing was written into the user's `~/.xschem`.

**What I could not do.** The user's Windows X server (card C-L3 is the look for it). A `Yes`
at the close button's question while the Save as form waits. Item A's and item B's code is
not in this copy: the join points are named, not run.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify10_C2.md`: the pass holds; 0 high, 2
medium, 4 low) and the rulings `/home/analog/gbs15/R10/rulings10_C2.md` (S1 to S3; R3 kept), 9
December, 01:09 to 01:30. The pass-2 binary was kept first
(`/home/analog/gbs15/R10/C/p2/xschem`). Nothing committed; `snap.sh C 3` taken.

**How each red was taken.** The new rows were written first and run on the pass-2 build as it
stood (its binary is the kept `p2/xschem`, its Tcl unchanged), BEFORE any line of this pass
(`logs/t_p2bin_2032_gui.log`, `t_p2bin_2032_logdir.log`):

- display arm, 5 rows red: W4, W4b (File > `Save as`, File > `Create new window/tab` picked
  while the form waits, the form's `Save`: the answer 1, the cell's folder written with the
  new tab's empty sheet, no alert), W5, W5b (the close's `Yes`: `hierarchy_ask` answered
  `saved` and the file was written), W6.
- with the action log on, 7 rows red: those five, G9 (the line `xschem save asked`) and G10
  (replayed, the form came).
- W6 first aimed at the wrong tab (the row before it leaves the new tab in front) and was red
  for that; aimed right, it is red on the kept pass-2 binary (`logs/t_p2kept_2032_gui.log`:
  `{another-tab-in-front=1 1 0 ...}`: the file written, no alert) and green on the last build.
- Not red on the pass-2 build, and meant so: G8 and G11 (the form that saved logs its line
  once; a sheet that has a file logs `xschem save`).
- A6 of the suite of issue 2033 now fails by name on the code before the round (a `catch`,
  two lines): `logs/t_bef_2033_gui.log`, 10 rows red there (A1 to A4, A6, R1 to R4, R7).

**S1 (F1): a Save as form given up at File > `Save` logs NOTHING.** `menu_action_logged` notes
the pick as recorded with no line (`xschem log_action -nothing`, one new arm in the
dispatcher's `log_action` branch: the flag is raised with nothing written), so that the
wrapper of every menu pick (`menu_invoke_logged`) adds none either; without it that wrapper
writes the entry's own command. Rows G8 to G11 pick File > `Save` IN THE MENU ITSELF: the form
that saved logs `xschem saveas {<name>} schematic` once (G8); the form given up logs nothing
(G9); that session replayed on a never-saved sheet brings no form and writes nothing, and the
sheet is as the session left it (G10); a sheet that has a file logs `xschem save` (G11). The
sentence of issue 2032 follows.

**S2 (F2): another window in front after the form's wait: NOTHING IS WRITTEN.** In `saveas()`:
the window is noted before the form (`Xschem_ctx *asked_in = xctx;`, with the sheet's name for
the sentence) and compared after the wait (the pointer is compared, never read); when another
window is current, the folders the form made go again (`saveform::drop_made_dirs`), one alert
says so (`save_other_tab_alert`, xschem.tcl; quoted in issue 2032) and the answer is 0, that
of a form given up. A form that was cancelled says nothing. Everything R2 keeps is kept (the
mark and its give-back are untouched, three lines above). So that the door of a `Yes` STOPS:
`save()` already answers -1 for a form that did not save (File > `Open`, File > `Clear
Schematic`, a typed load); the close's and Quit's procs asked only whether the sheet IN FRONT
reads modified, which is the new tab by then, so `hierarchy_ask`, `hierarchy_carry_saves` and
`hierarchy_carry_drops` now read the answer of `xschem save asked` too. Measured:

- the reader's `p17.tcl` on the last build (`logs/p17_aft_p3.txt`): `X.menu-newtab`, `X.newtab`,
  `X.recent`, `X.libman`: `mine.sch NOT ON DISK`, the alert, `tb.sch` as it was.
- the reader's `p18.tcl` (`logs/p18_aft_p3.txt`): `Z.ctrl-w`, `Z.clear`, `Z.open`: nothing
  written, the alert (`726x152`, inside the screen at 1366x768), and afterwards three tabs:
  the bench, the never-saved sheet with its `*`, its device and `untitled~.sch`, and the new
  tab untouched; no tab closed, nothing cleared, nothing loaded.
- **the cure the alert names was followed** (card C3 as typed): the sheet's tab clicked, File
  > `Save as` again, `Save`: the sheet is written.
- rows W4 to W6; after each, every tab's busy count is 0.

The three sentences were read again: issue 2032 says what `Save` writes and when it writes
nothing; the quiz question's `why` says a menu pick can still bring another tab in front and
that `Save` then writes nothing and says so (356 characters); card C3 has the step.

**S3.** C-L3's step 2 says what a hand does so that `Clear Schematic` IS the marked entry.
Every card carries its own start lines. The quiz needle of the corrected question reads the
code line (`&& [save_never_saved_door]`), not a name a comment holds. The join section names
J's change of `hierarchy_ask`, writes the merged order of the `reload` branch out with B's
lines, and S2's lines in `saveas()` beside A's. A6: above. One line more in issue 2032's
Limits (the title while the form of the tab menu's Save waits for a tab that is not in front).

**Cards touched and run again as typed** (1366x768, the user's key set, a throwaway copy of
their settings): C-L3 (`reh/logs/typed_L3.txt`: the File menu posted by a click on `File`,
`Clear Schematic` marked at once, a real Return held two seconds) and C3 (`typed_C3.txt`: in
the scratch workarea, with the menu pick, the alert and the cure followed). After both: no
recent list, `geometry` alone in `~/.xschem`, the tree's `sky130A` clean, no autosave file in
the tree, no `untitled` file at its root.

**The suites, on the last build** (one at a time; 34 runs: 33 pass, 1 self-skip): the four of
the item on both arms and with the action log on; the five the rulings name on both arms; and,
for the procs the pass touched (`hierarchy_ask` and the walk, `saveas()`, `menu_action_logged`),
`test_close_other_window_1720`, `test_quit_asks_first_1978`,
`test_doors_ask_before_sheet_goes_1994`, `test_save_unwritable_says_1960`,
`test_edited_sheets_say_it_1950` on both arms, `test_save_reload_copy_selflog` with the log on,
and `test_issue_stamp`:

    no display             | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (2 checks)
    display                | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (36 checks)
    no display             | PASS test_readonly_mark_changes_only_when_asked_2033 RESULT: ALL PASS (15 checks)
    display                | PASS test_readonly_mark_changes_only_when_asked_2033 RESULT: ALL PASS (16 checks)
    no display             | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (2 checks)
    display                | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (19 checks)
    no display             | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    display                | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    no display             | PASS test_wait_marks_same_window_1963 RESULT: ALL PASS (3 checks)
    display                | PASS test_wait_marks_same_window_1963 RESULT: ALL PASS (15 checks)
    no display             | PASS test_no_untitled_litter RESULT: ALL PASS (21 checks)
    display                | PASS test_no_untitled_litter RESULT: ALL PASS (21 checks)
    no display             | PASS test_xschem_save_answers_1993 RESULT: ALL PASS (17 checks)
    display                | PASS test_xschem_save_answers_1993 RESULT: ALL PASS (17 checks)
    no display             | PASS test_file_doors_ask_1959 RESULT: ALL PASS (16 checks)
    display                | PASS test_file_doors_ask_1959 RESULT: ALL PASS (64 checks)
    no display             | PASS test_startup_quiz RESULT: ALL PASS (507 checks)
    display                | PASS test_startup_quiz RESULT: ALL PASS (592 checks)
    no display             | SKIP test_close_other_window_1720 (self-skipped: nothing runs without a display)
    display                | PASS test_close_other_window_1720 RESULT: ALL PASS (137 checks)
    no display             | PASS test_quit_asks_first_1978 RESULT: ALL PASS (23 checks)
    display                | PASS test_quit_asks_first_1978 RESULT: ALL PASS (38 checks)
    no display             | PASS test_doors_ask_before_sheet_goes_1994 RESULT: ALL PASS (3 checks)
    display                | PASS test_doors_ask_before_sheet_goes_1994 RESULT: ALL PASS (94 checks)
    no display             | PASS test_save_unwritable_says_1960 RESULT: ALL PASS (10 checks)
    display                | PASS test_save_unwritable_says_1960 RESULT: ALL PASS (18 checks)
    no display             | PASS test_edited_sheets_say_it_1950 RESULT: ALL PASS (12 checks)
    display                | PASS test_edited_sheets_say_it_1950 RESULT: ALL PASS (33 checks)
    display, action log on | PASS test_yes_on_never_saved_sheet_opens_save_as_2032 RESULT: ALL PASS (47 checks)
    display, action log on | PASS test_readonly_mark_changes_only_when_asked_2033 RESULT: ALL PASS (16 checks)
    display, action log on | PASS test_ask_save_key_pressed_afresh_2035 RESULT: ALL PASS (19 checks)
    display, action log on | PASS test_save_looks_at_the_name_once_more_2036 RESULT: ALL PASS (17 checks)
    display, action log on | PASS test_save_reload_copy_selflog RESULT: ALL PASS
    no display             | PASS test_issue_stamp RESULT: ALL PASS (102 checks)

`tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10c`: `hcases` 341, `dcases` 285,
each ending with `test_no_untitled_litter`, no duplicate; the quiz bank complete, 310
questions. `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.

**The load.** Read before every build, suite, probe and card; no wait was needed in this pass
(every start at 14.0 or below). One process tree at a time; a run of the new rows that hung
at an overwrite question on the pass-2 build was stopped by its task and left no process.

**Not done.** The user's own X server (card C-L3). A second top-level window (tabs only, as
the reader). Nothing of A's, B's or J's code is in this copy: the join points are named, not
run.

## Cards

EVERY CARD WAS RUN AS TYPED, off screen: the card's terminal lines, verbatim, by a shell in a
throwaway HOME (a copy of the user's settings: the Cadence key set, the Tip of the day as they
have it), at 1366x768 under openbox, with nothing added to the start line
(`/home/analog/gbs15/R10/C/reh/typed.sh`, the method of item J's `## Last pass`; the lines in
`reh/typed/lines_c.txt`, `lines_wa.txt`, `lines_wa_ro.txt`; the steps in `reh/cards.tcl`,
sourced from the HOME's `~/.xschem/colors`). One start per card; logs
`reh/logs/typed_L1.txt`, `typed_L2.txt`, `typed_L3.txt`, `typed_C1.txt` to `typed_C6.txt`. What
a card says is seen is what its log holds. A key that is held and the chords of C2 were
pressed as real keys (the XTEST helper). After every run: no recent list in the HOME before
or after, in `~/.xschem` the window's place alone (`geometry`), `git status` of the tree's
`sky130A` empty, no autosave file in the tree, no `untitled` file at the tree's root.
In the last pass C-L3 (step 2 reworded; run with the File menu posted by a click on `File`,
the closing reader's `Cv/reh/c_l3.tcl`) and C3 (now in the scratch workarea, with the menu
pick and the cure) were run again as typed on the last build; the other cards changed only in
that each now carries its own start lines.

Every card works on a scratch copy and carries its own start lines. `--norecent` keeps the
copy out of File > `Open recent`; xschem remembers the window's place (`~/.xschem/geometry`),
as after any start. Nothing is written into the tree or into `~/.xschem/simulations`; no card
netlists or simulates.

### Look C-L1 (issue 2032): `Yes` on a never-saved sheet opens the Save as form

1. The start, in a scratch workarea.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench, the library `sky130_tests_ase`
   and the folder xschem was started from are the copy's (18 MB).
2. Click the ` + ` at the right of the tab row: a new tab `untitled.sch` comes in front.
3. Tools > `Insert wire`, click twice on the sheet, press Escape: the title reads
   `untitled.sch*`.
4. File > `Open`. The box `save file?` comes: `Yes`. The form `Save As (schematic)` comes
   (Library and Cell empty, View `schematic`): press its `Cancel`. No file dialog comes; the
   tab still reads `untitled.sch*` with its wire.
5. File > `Clear Schematic`, `Yes`, the form's `Cancel`: the same, nothing is cleared.
6. Ctrl-w. The box reads `Schematic "untitled.sch" has unsaved changes.` / `Save changes
   before closing?`: `Yes`. In the form type `sky130_tests_ase` beside Library and `try_c`
   beside Cell, press `Save`: the tab closes and `tb_bandgap.sch` is in front.
7. In the second terminal: `ls ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/try_c/schematic/`
   prints `try_c.sch`; `ls ~/r10try_wa/untitled*` prints `No such file or directory`.
8. To leave: File > `Quit Xschem` (nothing is asked); `rm -r ~/r10try_wa`.

Seen as typed (`typed_L1.txt`): every step as written; the form at `506x204+0+0`, its
buttons inside the screen. Before the round each `Yes` wrote `untitled.sch` into the folder
xschem was started from and went on.

### Look C-L2 (issue 2033): the read-only mark changes only when you change it

1. The start, in a scratch workarea.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench, the library `sky130_tests_ase`
   and the folder xschem was started from are the copy's (18 MB).
2. Edit > `Make Read Only`: the title reads `tb_bandgap.sch (read-only)`.
3. File > `Reload`, `Yes` at `Are you sure you want to reload?`: the title still reads
   `(read-only)`. (Before: the mark was gone.)
4. Click `V4`, press Delete: the box `View is Read Only.` comes; `OK`. `V4` is still there.
5. Edit > `Make Editable`: the title reads `tb_bandgap.sch`.
6. Click the ` + ` at the right of the tab row.
7. File > `Save as`; press the form's `Cancel`: the title reads `untitled.sch`, with no
   `(read-only)`. (Before: `untitled.sch (read-only)`.)
8. Tools > `Insert wire`, click twice, Escape: the wire is drawn, the title reads
   `untitled.sch*`. (Before: refused.)
9. To leave: File > `Quit Xschem`, `No` at the question about `untitled.sch`; `rm -r ~/r10try_wa`.

Seen as typed (`typed_L2.txt`): every step as written.

### Look C-L3 (issue 2035): a key that is HELD is no answer (the look that needs your own X server)

1. The start, on a scratch copy of the bench's folder.
   In a second terminal: `cd` to the root of the tree, then
   `mkdir -p ~/r10try_c && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_c/`
   `./sky130A/run.sh ~/r10try_c/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench shown is the copy's.
   Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
2. Click `File` in the menu bar. `Clear Schematic` is the first entry and is marked at once;
   if it is not, put the pointer on it, or press Down or Up until it is the marked entry.
   Then press Return and HOLD it for two seconds. The box `save file?` comes and STAYS for as
   long as the key is down. Let go: it is still there. Press Escape: the box goes; the title
   still reads `tb_bandgap.sch*` and `V4` is still gone. (Before: the held key answered `Yes`:
   the bench was saved and the window cleared.)
3. In the second terminal: `grep -c 'name=V4' ~/r10try_c/tb_bandgap/schematic/tb_bandgap.sch`
   prints `1`: nothing was saved.
4. To leave: File > `Quit Xschem`, `No`; `rm -r ~/r10try_c`.

Seen as typed (`typed_L3.txt`, the last pass's run): the File menu posted by a click on `File`
in the menu bar, `Clear Schematic` marked at once, a real Return held two seconds on the
off-screen server: the box up with the keyboard on it during the hold and after it, gone at
Escape, the copy's file still with `V4`. What YOUR X server sends for a held key is what this
look is for: if the box goes while the key is down, say so. The keys of your set that raise
this box (Ctrl-w on a tab with edits; Ctrl-e from an edited block) are not among its answer
keys, so holding them never answered it; with the stock keys it was Ctrl-n.

### Look C-L4 (issue 2036): no steps for a hand

The swap must fall in the instant between the save's rename and its look; a hand cannot make
it without a race. The rows: L2 to L7 of
`tests/headless/test_save_looks_at_the_name_once_more_2036.tcl` (the swap is made at that very
call), B1 to B4 for the build.

### Confirm C1 (ruling R5): a Save as that FAILED leaves the sheet as you made it

1. The start, in a scratch workarea whose bench file cannot be written.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `chmod a-w ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench opens with `(read-only)` in the
   title (its file in the copy cannot be written).
2. Edit > `Make Editable`.
3. Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
4. File > `Save as`. The form comes filled (Library `sky130_tests_ase`, Cell `tb_bandgap`):
   press `Save`. The alert `'tb_bandgap.sch' was NOT saved: its file cannot be written. ...`
   comes: `OK`. The title reads `tb_bandgap.sch*`, with NO `(read-only)`. (Before: read-only
   again.)
5. Click `V3`, press Delete: it goes (the sheet is still editable).
6. File > `Save`: the same alert again; `OK`.
7. In the second terminal:
   `grep -c 'name=V4' ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
   prints `1`: the file is as it was.
8. To leave: File > `Quit Xschem`, `No`; `rm -rf ~/r10try_wa` (the copy holds a file that
   cannot be written).

Seen as typed (`typed_C1.txt`): every step as written. The other way would be: only a
CANCELLED form leaves the mode, and a sheet you made read-only comes back editable after a
Save as that failed.

### Confirm C2: Ctrl-y, Alt-y, Ctrl-n and Alt-n no longer answer the box; `y`, `n`, Return and Escape pressed afresh do

1. The start, on a scratch copy of the bench's folder.
   In a second terminal: `cd` to the root of the tree, then
   `mkdir -p ~/r10try_c && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_c/`
   `./sky130A/run.sh ~/r10try_c/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench shown is the copy's.
   Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
2. File > `Clear Schematic`: the box `save file?`. Press Ctrl-y, then Alt-y, then Ctrl-n, then
   Alt-n: the box stays each time. (Before: Ctrl-y and Alt-y answered `Yes`, Ctrl-n and Alt-n
   `No`.) Press Escape: the box goes, the bench is as it was.
3. File > `Clear Schematic` again, press `y`: the bench is saved and the window is cleared.
4. In the second terminal: `grep -c 'name=V4' ~/r10try_c/tb_bandgap/schematic/tb_bandgap.sch`
   prints `0`: the copy was saved without `V4`.
5. To leave: File > `Quit Xschem`; `rm -r ~/r10try_c`.

Seen as typed (`typed_C2.txt`), the chords pressed as real keys: every step as written.

### Confirm C3 (rulings R2 and S2): while the Save as form is up the schematic window takes no key and no tab click; after a menu pick that brings another tab in front the form's Save writes nothing

1. The start, in a scratch workarea.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench, the library `sky130_tests_ase`
   and the folder xschem was started from are the copy's (18 MB).
2. Click the ` + ` at the right of the tab row, then click the first tab (`tb_bandgap.sch`).
3. Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
4. File > `Save as`: the form comes (Library `sky130_tests_ase`, Cell `tb_bandgap`). Click the
   tab `untitled.sch`: nothing happens, the bench stays in front. Click `V3` and press Delete:
   nothing is selected and nothing goes. Nothing says why. (Before: the tab came in front,
   and the form's `Save` then wrote THAT tab's sheet under the name given.)
5. With the form still up: File > `Create new window/tab`. A new tab `untitled-1.sch` comes in
   front (a menu pick is not stopped). In the form type `try_c3` beside Cell and press `Save`.
   The alert comes: `'tb_bandgap.sch' was NOT saved: another tab came in front while the Save
   as form was up, and the form's Save would have written that tab's sheet under the name
   given. Nothing was written.` / `To save it: bring its tab in front and press File > Save
   as again.` `OK`. (Before: the EMPTY new sheet was written as `try_c3.sch`, and the bench
   stayed unsaved with nothing said.)
6. In the second terminal:
   `ls ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/ | grep -c try_c3` prints `0`.
7. Click the tab `tb_bandgap.sch*`, File > `Save as`, type `try_c3` beside Cell, `Save`: the
   title reads `try_c3.sch`. In the second terminal:
   `ls ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/try_c3/schematic/` prints `try_c3.sch`.
8. To leave: File > `Quit Xschem` (nothing is asked); `rm -r ~/r10try_wa`.

Seen as typed (`typed_C3.txt`, the last pass's run): every step as written; the alert at
`733x152`, inside the screen.

### Confirm C4 (ruling R3): File > `Save` and the toolbar's Save on a never-saved sheet open the form

1. The start, in a scratch workarea.
   In a second terminal: `cd` to the root of the tree, then these three lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench, the library `sky130_tests_ase`
   and the folder xschem was started from are the copy's (18 MB).
2. Click the ` + ` at the right of the tab row: a new tab `untitled.sch` comes in front.
3. Tools > `Insert wire`, click twice on the sheet, press Escape: the title reads
   `untitled.sch*`.
4. File > `Save`: the form `Save As (schematic)` comes; `Cancel`. The title still reads
   `untitled.sch*`. (Before: `untitled.sch` was written into the folder xschem was started
   from, with nothing said.)
5. Press the toolbar's Save button (its tip reads `Save File`): the form comes; type
   `sky130_tests_ase` beside Library and `try_c4` beside Cell, `Save`: the title reads
   `try_c4.sch`.
6. In the second terminal: `ls ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/try_c4/schematic/`
   prints `try_c4.sch`; `ls ~/r10try_wa/untitled*` prints `No such file or directory`.
7. To leave: File > `Quit Xschem`; `rm -r ~/r10try_wa`.

Seen as typed (`typed_C4.txt`): every step as written; the toolbar is on screen in your
settings. A typed `xschem save` on such a sheet still writes `untitled.sch`.

### Confirm C5: the new sheet after a `Yes` is `untitled.sch`; a Reload keeps `(read-only)` on a sheet whose file became writable

1. The start, in a scratch workarea whose bench file cannot be written.
   In a second terminal: `cd` to the root of the tree, then these four lines:
   `mkdir -p ~/r10try_wa && cp -r sky130A ~/r10try_wa/`
   `ln -s "$PWD/src" ~/r10try_wa/src && ln -s "$PWD/xschem_libs_newsym" ~/r10try_wa/xschem_libs_newsym`
   `chmod a-w ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
   `cd ~/r10try_wa && ./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench opens with `(read-only)` in the
   title (its file in the copy cannot be written).
2. In the second terminal:
   `chmod u+w ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`.
3. File > `Reload`, `Yes`: the title still reads `(read-only)`. (Before: editable.)
4. Edit > `Make Editable`: the title reads `tb_bandgap.sch`.
5. Click the ` + ` at the right of the tab row; Tools > `Insert wire`, click twice on the
   sheet, press Escape: the title reads `untitled.sch*`.
6. File > `Clear Schematic`, `Yes`; in the form `sky130_tests_ase` and `try_c5`, `Save`: the
   tab is an empty sheet called `untitled.sch`. (Before the round: `untitled-1.sch`, because
   `untitled.sch` had just been written.)
7. In the second terminal: `ls ~/r10try_wa/sky130A/xschem_libs/sky130_tests_ase/try_c5/schematic/`
   prints `try_c5.sch`.
8. To leave: File > `Quit Xschem`; `rm -r ~/r10try_wa`.

Seen as typed (`typed_C5.txt`): every step as written.

### Defect C6 (ruling R6, older, NOT built): the question raised by a line typed in the Command window takes no key

1. The start, on a scratch copy of the bench's folder.
   In a second terminal: `cd` to the root of the tree, then
   `mkdir -p ~/r10try_c && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r10try_c/`
   `./sky130A/run.sh ~/r10try_c/tb_bandgap/schematic/tb_bandgap.sch --norecent`
   If the Tip of the day comes up, press its `Close`. The bench shown is the copy's.
   Click the source `V4` and press the Delete key: the title reads `tb_bandgap.sch*`.
2. Click in the line of the Command window (`xschem CIW`), type `xschem clear schematic` and
   press Return: the box `save file?` comes. Press Escape: the box stays. Press `n`: the box
   stays and the letter stands in the Command window's line. Click the box's `Cancel`: it
   goes; the bench is as it was.
3. To leave: File > `Quit Xschem`, `No`; `rm -r ~/r10try_c`.

Seen as typed (`typed_C6.txt`), Escape and `n` pressed as real keys: every step as written;
the keyboard is on the Command window's line while the box is up. The same on the code before
the round. The cure would be to give that box the keyboard; the rule of issue 2035 would then
hold there too.

### What changed that nobody asked for: which card holds each point of the reader's list

1. A Save as that failed leaves the mode: confirm C1.
2. Ctrl-y, Alt-y, Ctrl-n, Alt-n no longer answer the box: confirm C2.
3. The action log gets `xschem saveas {<name>} schematic` at a `Yes` (at Ctrl-w in place of
   `xschem save`), followed by the door's own line: asked for by the user's card
   `yes-at-save-file-on-a-never-saved-sheet-...`, option `form` (the form's save is a Save as);
   look C-L1 shows the door, rows G1 to G11 read the log.
4. The new sheet after File > `Clear Schematic` answered `Yes` is `untitled.sch`: confirm C5.
5. While the form is up the window takes no key and no tab click, with nothing said; after a
   menu pick that brings another tab in front the form's Save writes nothing and says so:
   confirm C3.
6. A Reload keeps `(read-only)` on a sheet whose file became writable meanwhile: confirm C5.
7. A Return held in the File menu no longer saves and clears: look C-L3, asked for by the
   user's card `ctrl-n-pressed-twice-or-held-...`, option `fresh`.

Since the repair pass: File > `Save` and the toolbar's Save on a never-saved sheet open the
form: confirm C4.

`::save_last_look_for_test`: a Tcl variable that `save_name_holds_it()` (save.c) reads with
`Tcl_GetVar` at the look and does not use; nothing under `src/` sets it, and a user who sets
it by typing changes nothing (only a trace of their own would run). The suite of issue 2036
puts a read trace on it to swap the name at that call. The older one of the kind is issue
1990's `::part_file_full_for_test`, which does act.

## Join with A and B

A is `8fe0da022` in `/home/analog/g10a`; B is `af019b234` in `/home/analog/g10b`; J is
`ba449ebe4` in `/home/analog/g10j` (each read with `git show` there; nothing of theirs was
run or rebuilt here).

**The reader's section, as it stands** (`verify10_C.md`, "For the join with A and B"):

- `never_saved_form()` and A's `door_gives_up_in_hand()`: at the `Yes` of `save()` the line
  above C's (`give_up_in_hand()`, issue 1996) has already given up; C's own `give_up_in_hand()`
  matters only on the road `xschem save asked` (the close's and Quit's `Yes`). A's
  `save_schematic_asked()` inside `saveas()` gives up AFTER the form gave a name ("a form that
  is given up leaves it under way"); C gives up BEFORE the form, so a form cancelled there has
  already dropped what was in hand. The brief asks for A's give-up first, then the form: put A's
  `door_gives_up_in_hand("Save", 1)` and `door_gave_up_say()` in `never_saved_form()` in place of
  `give_up_in_hand()`, as the receipt says. C's line in `save()` must stay before the
  `save_schematic()` / `save_schematic_asked()` of the `Yes` arm.
- The `reload` branch: B's first cut returns early on anything but Yes and adds `if(typed_yes)
  discard_backup_done();` after the load. C's `was_readonly = xctx->readonly;` stands right
  before the load, after B's early returns, and `reload_keeps_readonly(was_readonly);` right
  after the load: both run after B's Yes. Keep both lines after the load; `int was_readonly;`
  and `int typed_yes = 0;` both at the head of the block.
- `doc/claude/TEST_LESSONS.md`: C adds one bullet in **section 3, "Tk and event traps"**, before
  the bullet "A poll that records what it did…"; B adds its bullet at the end of the same
  section. Different places: keep both.
- `src/startup_quiz_bank.tcl`: the proof line of `close-button-last-window-can-save` (C) and
  the `why` of the same question (J); `info complete` and `test_startup_quiz` after the join.
- If O1 is cured in `saveas()`, that function is A's too.

**Plus, since the repair pass:**

- **`src/actions.c`, `saveas()` (R2), beside A's line.** Mine: the declaration `int tok;` at
  the head of the function, and inside the arm `if(!f && has_x)` three lines around the form's
  call: `tok = window_wait_mark();` before `tcleval(name);`, and `window_wait_unmark(tok);`
  after `my_strncpy(res, tclresult(), S(res));`. A's: `save_schematic(res, 0)` became
  `save_schematic_asked(res)` further down, in `if(!save_schematic...(res)) {`. Different
  lines of one function: keep both. The mark is given back BEFORE A's give-up and the write,
  so A's sentence and the save run with the window no longer marked, as before.
- **`src/actions.c`, `save()`, the `Yes` arm.** Mine is now a block right after
  `give_up_in_hand();`: `if(has_x && sheet_never_saved()) { if(!never_saved_form()) return -1;
  actionlog_cmd_logged = 0; return 1; }`. It must stay before the `save_schematic()` of that
  arm; A's change is in the arm below it.
- **`src/actions.c`, `never_saved_form()`** no longer marks the window (the form's own wait
  does); it is `give_up_in_hand();` and `return saveas(NULL, type);`. A's
  `door_gives_up_in_hand("Save", 1)` with its `door_gave_up_say()` may take the place of
  `give_up_in_hand()` there, before the form.
- **`src/actions.c`, before `int save(`.** A adds `save_schematic_asked()`, B a function too,
  mine `sheet_never_saved()`, `never_saved_form()`, `reload_keeps_readonly()`: keep all.
- **`src/scheduler.c`.** Mine: the `get` key `never_saved` (before `netlist_type`), the word
  `asked` and its arm in the `save` branch, `if(xctx && saved)` in the `saveas` branch, two
  lines and a declaration in the `reload` branch (B's are there too: the reader's bullet),
  `is_untitled_basename()` without `static`. A's hunks are in other branches.
- **`src/action_registry.tcl`, `menu_action_logged`** (R3, S1): one block before the line `##
  issue 1954: a menu entry is a door a hand uses`; its inner line is `if {![xschem log_action
  -emitted]} { xschem log_action -nothing }`. Neither A nor B changes that proc.
- **`src/xschem.tcl`.** Mine: `ask_save` and two procs before it, the three `xschem save
  asked` lines of `hierarchy_ask`, `hierarchy_carry_saves`, `hierarchy_carry_drops`, two procs
  before `save_empty_over_design_words`, one line in `save_door` and the proc
  `save_never_saved_door` after it. A changes `check_and_save`; B `open_asks_above`,
  `clear_asks_above`, `open_carries_above` and the toolbar's Reload. ONE proc is changed by two
  of us: `hierarchy_ask`, by J and by me (below). B's typed doors ask through `save()` and
  `ask_save`: the form, its log lines and the key rule hold for them with nothing more
  (measured for a typed `xschem clear schematic`).
- **`src/startup_quiz_bank.tcl`.** Mine: six questions before the section `This quiz` (topics
  `Save as` 4, `Read-only files` 3, `File permissions` 2, `The box Ask Save` 1; two true,
  three false, one multiple choice) and the PROOF line of `close-button-last-window-can-save`
  (the box's Return binding). J's (`ba449ebe4`) changes the `why` of that same question, four
  lines above: the hunks do not touch; keep J's `why` and my proof line. After the join:
  `info complete`, the topic counts, `test_startup_quiz`.
- **`doc/claude/TEST_LESSONS.md`, section 3.** Mine: two bullets, one after the other, before
  the bullet "A poll that records what it did…" (a key that is held; a door that gains a step
  which logs itself). B's is at the end of the same section. Keep all three.
- **`tests/run_regression.tcl`.** Mine: two lines in `hcases` and four in `dcases`, before
  `test_no_untitled_litter`; `tclsh /home/analog/gbs15/R10/check_lists.tcl <copy>` after the
  join.
- **`tests/headless/test_save_unwritable_says_1960.tcl`** rows A4 and A5 and one sentence of
  issue 1960's file are turned by decision 1, which ruling R5 keeps.

**Plus, since the last pass:**

- **`src/xschem.tcl`, `hierarchy_ask`: J's and mine.** J (`ba449ebe4`) changes the line that
  puts the question: `set ans [ask_save "[hierarchy_ask_head $old $l $f $cell][hierarchy_gone_words
  $l]\n\nSave changes before $verb?"]`. Mine are the lines right after `if {$ans eq {yes} && $l
  == $cur} {`, three lines below J's: a comment of three lines and `if {[xschem save asked] ne
  {1} || [xschem get modified]} { return cancel }`, in place of `xschem save` and its `if`. J's
  hunk ends on the `if {$ans eq {yes} ...` line as context and mine begins on the next, so a
  merge may stop there: keep J's `set ans` line and my lines after the `if`. In
  `hierarchy_carry_saves` and `hierarchy_carry_drops` mine is one line each (`if {[xschem save
  asked] ne {1} || [xschem get modified]} { return 0 }`); neither A nor J changes those.
- **`src/scheduler.c`, the `reload` branch: the merged order, written out** (B's `af019b234`
  and mine land on the same two spots):

      else if(!strcmp(argv[1], "reload"))
      {
        int typed_yes = 0;                 /* B */
        int was_readonly;                  /* C */
        if(!xctx) {...}
        if(load_refused_unreadable("reload", xctx->sch[xctx->currsch])) {...}   /* as it was */
        if(has_x && xctx->modified && !discard_backup_noted() && typed_load_asks()) {
          ...                              /* B: its question; anything but Yes returns here */
          typed_yes = 1;
        }
        if(typed_yes) discard_backup_note();                                    /* B */
        give_up_in_hand();
        unselect_all(1);
        remove_symbols();
        text_unworked_hand(1);
        was_readonly = xctx->readonly;     /* C: right before the load, after B's early returns */
        discard_backup_loaded(load_schematic(1, xctx->sch[xctx->currsch], 1, 1));
        reload_keeps_readonly(was_readonly);                                    /* C */
        if(typed_yes) discard_backup_done();                                    /* B */
        text_unworked_hand(0);

  The two lines after the load may stand in either order.
- **`src/actions.c`, `saveas()` (S2), beside A's.** Mine, since the last pass: two
  declarations at the head (`Xschem_ctx *asked_in = xctx;`, `char asked_name[PATH_MAX];`), the
  line `my_strncpy(asked_name, filename, S(asked_name));` after the first copy of the sheet's
  name, and right after `window_wait_unmark(tok);` the block `if(xctx != asked_in) { if(res[0])
  { tcleval("catch {saveform::drop_made_dirs}"); tcl_call("save_other_tab_alert", asked_name,
  NULL, NULL); } return 0; }`. A's `save_schematic_asked(res)` is further down. Keep both: my
  block returns before A's give-up and before the write, so with another window in front
  nothing of A's runs and nothing is in hand to give up in the wrong window. B's commit has no
  hunk in `saveas()`.
- **`src/scheduler.c`, the `log_action` branch (S1):** one arm, `-nothing`, right after the arm
  `-reset`. Nobody else changes that branch.
- **`src/startup_quiz_bank.tcl`:** the needle `[P_body ::menu_action_logged {&& [save_never_saved_door]}]`
  and the `why` and proof of `save-as-form-keeps-its-tab` changed in the last pass; J's `why` of
  `close-button-last-window-can-save` and my proof line of it are as in the reader's bullet.
- **`doc/claude/TEST_LESSONS.md`, section 3:** B's bullet ("A poll that presses a button by its
  text…") is the last one of the section, right before `## 4.`; my two stand before the bullet
  "A poll that records what it did…". The hunks do not touch; all three stay in section 3.

## The files changed

`git status --short` after the last pass (the untracked `CREW_BRIEF.md` was there at the start):

     M doc/claude/TEST_LESSONS.md
     M doc/claude/issues/1960-a-save-where-the-file-cannot-be-written-says-so-and-names-save-as-with-another-library.md
     M src/action_registry.tcl
     M src/actions.c
     M src/callback.c
     M src/save.c
     M src/scheduler.c
     M src/startup_quiz_bank.tcl
     M src/xschem.h
     M src/xschem.tcl
     M tests/headless/test_save_unwritable_says_1960.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2032-yes-on-a-never-saved-sheet-opens-the-save-as-form-first.md
    ?? doc/claude/issues/2033-the-read-only-mark-changes-only-when-the-user-changes-it.md
    ?? doc/claude/issues/2035-the-box-ask-save-takes-a-key-only-when-it-is-pressed-afresh.md
    ?? doc/claude/issues/2036-a-save-looks-at-the-cells-name-once-more-and-the-build-stops-where-its-flag-is-missing.md
    ?? doc/claude/left_1915_batch/receipts/R10-C-fix.md
    ?? tests/headless/test_ask_save_key_pressed_afresh_2035.tcl
    ?? tests/headless/test_readonly_mark_changes_only_when_asked_2033.tcl
    ?? tests/headless/test_save_looks_at_the_name_once_more_2036.tcl
    ?? tests/headless/test_yes_on_never_saved_sheet_opens_save_as_2032.tcl
