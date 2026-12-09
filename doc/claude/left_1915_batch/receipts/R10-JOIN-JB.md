# R10-JOIN-JB: the save boxes and the typed doors, where items B, C and A meet (J and M touch it), issues 2028, 2029, 2032, 2033, 2035, 2051, 2078

Tenth round, join J_BCA (+M), 9 December 2026, 13:00 to 13:38 by `date`. Copy
`/home/analog/g10z4`, a linked worktree at the merge copy's head `15936bad2`. Probes and logs:
`/home/analog/gbs15/R10/JB/` (`p_never.tcl`, `p_block.tcl`, `p_hand.tcl` the probes and their
`.out`; `run1/`, `run2/` the two passes of the suites with `verdicts.txt`; `red/` every run
that shows a row red; `mutate.py`, `mut_ask_save.tcl`, `mut_2051.tcl` the scratch mutants;
`runall.sh` the load-guarded runner). No new issue number: the join belongs to the issues it
joins.

## What met

1. **The `reload` branch of `xschem_cmds_r()` (`src/scheduler.c`), B and C.** Read whole:
   `load_refused_unreadable()` first (B refuses before any question), then B's typed question
   (anything but Yes returns), `discard_backup_note()`, `give_up_in_hand()`, C's
   `was_readonly = xctx->readonly;` right before the load, the load, then
   `reload_keeps_readonly(was_readonly);` and `if(typed_yes) discard_backup_done();`. The two
   lines after the load do not read each other's state (`remove_backup_file_if_owned()` looks
   at the file's path and owner, never at the read-only mark; `reload_keeps_readonly()` sets
   the mark and the title): the order is right as merged, for the typed Yes, the typed No
   (returns before both), File > Reload (no typed question, the door's own note) and a file
   that cannot be read (returns before both). Nothing to move. Rows R14 to R17 pin it.
2. **`never_saved_form()` (C) against `door_gives_up_in_hand()` (A), `src/actions.c`.** THE ONE
   THING THAT WAS NOT RIGHT TOGETHER, cured here: below.
3. **`saveas()` (`src/actions.c`), C and A.** C's mark (`window_wait_mark()` around the
   form), C's `asked_in` block (returns 0 before anything is written when another window came
   in front), then A's `save_schematic_asked(res)`. Right as merged: the mark is given back
   before A's give-up, C's block returns before it. Rows J8, J9 pin it.
4. **`clear_schematic()` (`src/actions.c`), B, C and A.** Stays `void`. With `cancel`:
   `end_live_fluid_drag()`, B's `clear_asks_above()`, `save(1, 0)` (whose `Yes` gives up by
   issue 1996 and then opens C's form for a never-saved sheet), B's
   `if(above == 1 && !open_carries_above()) return;` (the walk's save of a never-saved bench
   is `xschem save asked`, C's form: given up, the walk stops and nothing is cleared), then
   B's `last_sheet_given_up()` at the end of a clear that happened. Right as merged. Rows
   J10, J11, J13 to J15 pin it.
5. **`ask_save` (`src/xschem.tcl`), C and U.** `if { [winfo exists .dialog] } return`, then
   C's `array unset ::ask_save_up`, then U's `set busy_mark_ [xschem wait_mark]`: a box that
   is asked for while one is up answers Cancel before it forgets the releases the box has
   seen and before it marks the window. Right as merged. Rows J1 to J4 of the 2035 suite and
   J1, J2 of the 2051 suite pin it.
6. **`handle_key_press()` (`src/callback.c`), C, A and U.** The Ctrl-s arm on an untitled
   sheet is `saveas(NULL, SCHEMATIC)` (point 3); on a sheet with a file `save(0, 0)`, A's
   `save_schematic_asked()`. The reload key reads `was_readonly` before its own refusal and
   hands it to `reload_keeps_readonly()` after the load, as the branch does. Nothing to move.
7. **The quiz.** `clear-inside-a-block-asks-about-the-bench` reads
   `if(above == 1 && !open_carries_above()) return;` and `if(above != 1) backup_keep_above();`
   and `typed-reload-is-asked` reads `strcmp(tcleval("typed_reload_ask"), "yes")`: both stand
   word for word in the merged source. `close-button-last-window-can-save`: C's proof line
   `bind .dialog <Return> {ask_save_key .dialog.f1.b1 %K %t 0}` is the merged `ask_save`'s
   line; J's `why` is true of the merged code (the close button of the last window takes
   Quit's road; a tab's own `Close tab` and File > `Close schematic` are `xschem exit`, whose
   box has OK and Cancel). `test_startup_quiz` passes on both arms. No question changed.
8. **Item M** (`xschem_cmds_s()`: M's `setprop` arm, C's `save`/`saveas` arms; and
   `menu_action_logged`). C's block in `menu_action_logged` (`src/action_registry.tcl`) runs
   only for `xschem save` on a never-saved sheet and returns; an export or a Simulate press
   goes through `by_hand` as before, writes its own comment, and the wrapper adds no line
   (`xschem log_action -emitted`). Row L1 and card C3 of M say what the merged code does: the
   2060, 2061 and 2062 suites pass with `--logdir` (rows L1, L2 run there).

## What was wrong together, and the change

On a NEVER-SAVED sheet C's `never_saved_form()` gave up what was in hand with issue 1996's
`give_up_in_hand()` before it opened the form. That is the give-up of a door that puts
another sheet in the window: it says nothing, and it drops a wire, a line or a shape being
drawn too. A's rule for a save (issue 2028) is `door_gives_up_in_hand("Save", 1)`: a move, a
copy, a thing being placed and a paste are given up, one sentence says so, a wire being drawn
goes on. So the same door did two things: File > `Save`, the toolbar's Save and the `Yes` of
the close and of Quit said `Move given up, as Escape does: the file is saved from the sheet as
drawn` on a sheet that has a file, and on a never-saved sheet gave the move up with no word
and dropped a wire being drawn, also when the form was then given up. The data was right in
both (measured: the file held the sheet as drawn at every door, `p_never.out`); the word was
missing.

**`never_saved_form()` (`src/actions.c`):** `give_up_in_hand()` is replaced by
`door_gives_up_in_hand("Save", 1)` BEFORE the form, and `door_gave_up_say()` with
`door_save_tail()` after it (said only when the window is still the one the door was pressed
in). After the form's Save the sentence is the save's own; after a form that is given up it
is `Move given up, as Escape does`, with no word about a file. `saveas()` then finds nothing
in hand and says nothing a second time. At the `Yes` of `save()` (File > Clear, File > Open,
a typed clear) issue 1996's give-up has run before `never_saved_form()` is called: unchanged
and silent, as on a sheet that has a file. No other line of source is changed.

## Rows, and how each was seen red

`tests/headless/test_yes_on_never_saved_sheet_opens_save_as_2032.tcl`, band J (display):

- **Red on the code before the change** (`red/2032.before.log`, `red/2032.before2.log`: 15
  FAILED, 65 passed; after it 80 passed): J1.0.s, J1.1.s (File > Save from the menu, fluid
  editing off and on), J2.0.s, J2.1.s (the toolbar's Save), J3.s (a copy, the form given
  up), J4 (the close's `Yes`), J5 (Quit's `Yes`, the form given up): the sentence was not
  said. J6, J7 (a wire being drawn at File > Save, the form's Save and its Cancel): the wire
  was dropped. J16.g_symbol, J16.g_text, J16.g_paste: given up with no word. J16.g_line,
  J16.g_rect, J16.g_poly: the shape begun was dropped.
- **Green before and after, seen red on a scratch mutant** (`mutate.py`, `red/*.mutC.log`):
  J8, J9 (Ctrl-s and File > Save as: the form first, the give-up at its Save) with
  `save_schematic_asked(res)` in `saveas()` made `save_schematic(res, 0)`: the sentence went.
  The file's content did NOT turn red there: in this fixture the half-made move is not in
  the sheet's data when the write runs; A's own rows S of the 2028 suite hold that part. J14
  (a typed clear inside a block, `Yes` for the never-saved bench, the form given up) with
  `if(above == 1 && !open_carries_above()) return;` made to go on: the bench was cleared.
- **Pins, not seen red** (no line of the merged code is theirs alone): J0, J1.0, J1.1, J2.0,
  J2.1, J3, J3.u, J5.u, J6.e, J7.e, J8.c, J8.e, J9.c, J9.e, J10, J11 (a typed clear with a
  move under way), J12 (a typed reload of a never-saved sheet: refused, the move stays in
  hand), J12.e, J13, J15, J16.*.e.

`tests/headless/test_typed_reload_and_clear_ask_2029.tcl`, group R (display): R14 (typed
reload over unsaved edits on a sheet made read-only, Yes: read-only still AND the autosave
file gone) red on the mutant that drops the two lines after the load (`ro=0 title=0 edit=1`,
`files=tb~.sch`); R16 (File > Reload's own proc on the same sheet) red on the same mutant
(`ro=0`). R15 (No) and R17 (the file gone: refused before any question) are pins, not seen red.

`tests/headless/test_ask_save_key_pressed_afresh_2035.tcl`, band J (display): J1 (the box
asked for again while it is up: Cancel at once, one mark) red with U's `wait_mark` line moved
above the `winfo exists` return (`{{} 2 1}`); J2 (the box has not forgotten the release it
saw) red with C's `array unset` moved above it (the held n answered No) (`mut_ask_save.tcl`,
`red/2035.mut_a.log`, `mut_b.log`). J3, J4 (the box closed by its corner, three buttons and
two) are pins: red on mutant b only through the mark J1 left.

`tests/headless/test_quit_second_press_2051.tcl`, band J (display): J1, J2 (two edited tabs,
Quit, two real boxes: the key that answered the first, still held, is no answer to the
second; a second press of Quit under it asks nothing; after Cancel no tab is busy) red with
the key rule taken out before the band (`mut_2051.tcl`, `red/2051.mut_key3.log`: the held key
answered No, xschem "ended", one tab was left). The first cut of the row STALLED on that
mutant (TIMEOUT twice, `red/2051.mut_key.log`, `mut_key2.log`): the row now stops when the
second box is gone, so a regression there is a red and not a wait.

No row of an item was turned or deleted.

## The roads driven (probes, facts only)

- `p_never.out` (the merged code BEFORE the change; a never-saved sheet, a move, a copy, a
  wire; fluid editing off and on; the form's Save and its Cancel; 160 lines): at every door
  the file held R9 where it was drawn. Ctrl-s and File > Save as: the move was still in hand
  while the form waited, given up at the form's Save, said. File > Save, `save_door`, the
  close's and Quit's `Yes`: given up before the form, nothing said. A typed clear's `Yes`:
  given up, the form, cleared; the form given up: nothing cleared. A typed reload: refused,
  nothing asked, the move still in hand.
- The same file, fluid editing ON at the close's, Quit's and the typed clear's question: the
  live drag is ENDED as its release would end it BEFORE the question (issue 1716,
  `end_live_fluid_drag()`), so `Yes` writes the WHOLE move through the form (`res={380 260}`)
  and `u` takes it back. This is A's open card C1 ("a move under way at Quit, the close
  button and the way up"); it is the same on a sheet that has a file and is not changed here.
- `p_block.out` (below a never-saved bench, a typed `xschem clear schematic`): the bench is
  asked about with the clear's words; `Yes` and the form's Save: written, cleared, the
  autosave file gone; `Yes` and the form given up: the window stands on the bench with its
  device, its `*` and its autosave file, the line noted as declined; No: cleared; Cancel:
  still in the block. The real box asked for again while up: `{}` at once, the count of
  marks 1 before and after; closed by its corner: `{}`, the count 0 afterwards.
- `p_hand.out` (after the change; a symbol, a text, a paste, a line, a rectangle, a polygon,
  a move; File > Save, the close's `Yes`, Ctrl-s; Save and Cancel; 96 lines): the file is
  `C=1 N=1 L=0 B=0 P=0 A=0 T=0` in every case; Escape afterwards leaves the sheet as drawn
  in all 48.

## What ran

One process tree at a time, `nice -n 15 ionice -c 3`, the load read before each start
(120 s waited in all, in the closing pass). Builds: one full, then five of `make -C src`
(the change, the mutants in, the mutants out, the code before the change for the J16 rows,
the change again; `cmp` of `git diff -- src` against the saved diff after each way back).

- **First pass, before any change** (`run1/verdicts.txt`): the 30 suites of B, C, A, J and M
  on their registered arms, 54 runs: 54 PASS.
- **Closing pass** (`run2/verdicts.txt`): the same 54 runs: 54 PASS; `--logdir` on the
  display arm for the 2029, 2060, 2061, 2062 and 2028 suites: PASS; `test_startup_quiz` no
  display (569 checks) and display (654): PASS; `test_issue_stamp` (102), `test_home_isolation`
  (123): PASS. ONE non-PASS in that pass: the 2032 suite with `--logdir`, my row J12 (it
  counted the Command window's lines, and the session log adds one): the row now reads the
  refusal's own sentence; rerun display 80 checks PASS, `--logdir` 91 checks PASS.
- After the last edits: the 2032 suite (display, `--logdir`), the 2051 suite (17 checks),
  the 2029 suite (no display 11, display 57), the 2035 suite (23), the 2028 suite (display,
  844): PASS.
- `tclsh /home/analog/gbs15/R10/check_lists.tcl /home/analog/g10z4`: `quiz: complete=1
  questions=372`, no duplicate in either list. `tclsh tests/headless/issue_stamp.tcl`:
  `ISSUE-STAMP: ok (0 problems)`. Nothing named `untitled*` is left in the tree.

## What I did not reach

- The confirm card's steps were NOT run as typed with the user's settings (no rehearsal
  harness in the time): the rows drive the entries' own commands (`menu_action_logged {xschem
  save}`, `save_door`, `hierarchy_ask close|quit`).
- A full T1 was not run (the driver's).
- The user's Windows X server: nothing was looked at there.
- The box raised by a TYPED line that then gets a second typed line (C's defect card C6: the
  keyboard stays in the Command window): driven at the box (`ask_save` asked for again), not
  through the Command window's entry.

## Lessons for `doc/claude/TEST_LESSONS.md` (not written there: several joins meet in that file)

- A row that counts the lines the Command window was told is another number with the
  session log on (`--logdir`): the log's own outcome line comes too. Read the sentence
  (`::load_refused_said`, the status line), not the count (row J12, red in its first cut on
  that arm only).
- A polled hand that presses a door a second time "under the box" must look first whether
  the box is still up. When the code under test regresses and the box is gone, the second
  press starts a new question inside the hand's own handler, nothing answers it, and the
  row is a TIMEOUT where it should be a red (band J of the 2051 suite, its first cut).

## Confirm cards

### JB-1: on a never-saved sheet a save says what it gave up, and leaves a wire being drawn

Built (the change above). Steps (NOT run as typed: see "What I did not reach"): 1. Start
xschem with no file. Put a device on the sheet (right-click on the sheet, `Insert symbol`,
pick one, click to put it down), click it, press `m`, move the pointer, do not click.
2. File > `Save`. Before: the resistor jumped back with no word and the Save as form came. Now: the
same, and when the form is done the status line reads `Move given up, as Escape does: the
file is saved from the sheet as drawn` (after `Cancel` in the form: `Move given up, as Escape
does`; the sheet, its `*` and `u` are as before the move). The same at the toolbar's Save and
at `Yes` in the question of the close button and of File > `Quit Xschem`. With a wire being
drawn instead of a move: the wire goes on after the form, as after a save of a sheet that
has a file (it was dropped). The other way: leave the silent give-up there.

## Open cards

### JB-2: at Ctrl-s and File > Save as the form comes first; at File > Save the give-up does

Measured (rows J1, J8, J9): on a never-saved sheet with a move under way File > `Save` gives
the move up and then opens the form; Ctrl-s and File > `Save as` open the form with the move
still under way and give it up when the form's Save writes; `Cancel` there leaves the move
in hand. Both write the sheet as drawn. Options. `keep`: as built (A's rule at the key and
at Save as: "a form that is given up leaves it under way"; a `Yes` gives up first, since its
door leaves the sheet). `first`: the key and Save as give up before the form too (one order
at every door; a `Cancel` then loses the move). `after`: File > Save opens the form first
too. Recommended: `keep`; the file is right at every door and no data is at stake.

Standing cards of the items that this place touches, not built here: A's C1 (a fluid move at
Quit, the close and a clear is put down before the question: the roads above); C's C6 (the
question raised by a typed line takes no key).
