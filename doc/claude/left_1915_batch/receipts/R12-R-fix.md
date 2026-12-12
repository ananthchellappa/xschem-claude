# R12-R-fix — item R of the second batch of the twelfth round: doors given up, refused or answered, and what the session log holds

This receipt is one file for the item's two parts. Part 1 is below; part 2 (issue 2232) adds
its own heading.

# Part 1 (issues 2192 and 2231), the builder's receipt, 11 December 2026

**Procs and C functions changed or added (full names).**

- `door_line_is` (NEW, `src/xschem.tcl`): one command whose first words are the door's.
- `door_press_declined` (`src/xschem.tcl`): one line added, a door of several words is asked
  through `door_line_is`; a door of one word (its callers in `quit_xschem`) is told as before.
- `form_up_say` (`src/xschem.tcl`): where it answers 1 it calls `door_press_declined`.
- `newwin_door_refused` (NEW, `src/xschem.tcl`): `door_press_declined open_sub_schematic`,
  then `newwin_refuse`.
- `open_sub_schematic` (`src/xschem.tcl`): its refusals at a full house (three places) and
  for a selection with no block call `newwin_door_refused` in place of `newwin_refuse`.
- `close_schematic_entry` (`src/xschem.tcl`): the line it hands to the log (issue 2231).
- `door_press_is_own` (NEW, `src/xschem.tcl`): 1 where a line a door writes for itself takes
  no other line out of the log (the wrapper's own command is the door, or no wrapper writes
  the press).
- `ask_new_file()` (`src/actions.c`): one call where the Load form answered no name; and,
  where the `Yes` of its `save file?` wrote the sheet, the save's own line `xschem save`,
  written before the form.
- `saveas()` (`src/actions.c`): one call where the Save as form answered no name.
- `src/startup_quiz_bank.tcl`: two questions, topic `Session log: doors given up`.
- `tests/run_regression.tcl`: the two suites, in both lists, before `test_no_untitled_litter`.
- `doc/claude/TEST_LESSONS.md`: three bullets at the end of section 5.

Nothing of `quit_xschem`, of the replay's procs, of `door_stop_log()`, `open_asks_above`,
`clear_asks_above` or of the `exit` branch of `src/scheduler.c` was changed.

## What is built

**Issue 2192** (`doc/claude/issues/2192-*.md`): a door of a menu that was given up at its form
or refused wrote nothing itself, and the wrapper of the menu pick (`menu_action_logged`,
`menu_invoke_logged`) then wrote the entry's live line. Now the door tells the wrapper,
through the one rule the first batch built for the Quit (`door_press_declined`), and the log
holds `# declined: <the door's line>`:

| door | before | now |
|---|---|---|
| File > `Open`, the Load form left with Cancel | `xschem load` | `# declined: xschem load` |
| the same on an edited sheet, `save file?` answered `Yes`, the form left | `xschem load` (given again it asked `save file?` again) | `xschem save`, then `# declined: xschem load` |
| the same, a file chosen at the form | `xschem load {<file>}` (given again it loaded over the unsaved edit) | `xschem save`, then `xschem load {<file>}` |
| File > `Save as` / `Save as symbol`, the form left (F2 of the rehearsal) | `xschem saveas` / `xschem saveas {} symbol` | `# declined: xschem saveas` / `# declined: xschem saveas {} symbol` |
| File > `Open selected schematic in new window`, refused at a full house or for a selection with no block | `open_sub_schematic` | `# declined: open_sub_schematic` |
| Properties > `Edit`, `View`, `Edit with editor`, refused while `Enter text` is up (F1 of the rehearsal) | `xschem edit_prop`, `xschem view_prop`, `xschem edit_vi_prop` | `# declined: xschem edit_prop` (and the two others) |

The same line typed in the Command window becomes its comment (`typed_line_declined`). The
comment is written only where the wrapper's own command IS the door (confirm card C41):
`door_line_is` asks for ALL the door's words, because the first word of these doors is
`xschem`. Under any other form than the text's `View data` still opens and `xschem view_prop`
stays live (confirm card C22; row `R2192-L11`).

**The save of a `Yes` at `save file?` of File > `Open`** has its own line, `xschem save`, in
the words the Ctrl-s branch of `callback()` and the `save` branch of the dispatcher write. It
is written in `ask_new_file()` only, right after `save(1, 0)` answered 1 and before the Load
form, for every road into that function (the menu, Ctrl-o, the toolbar, the typed line), where
three things hold: the file was written (`save()` answered 1: not `No`, not a read-only
sheet); the sheet had a file of its own (`sheet_never_saved()` was 0 before the save: a sheet
never saved goes through the form `Save as`, which logs `xschem saveas {<name>} ...`
itself); and the line takes no other line out of the log (`door_press_is_own`: a typed line
that drew a wire before `xschem load` keeps its live line, whole, and gets no `xschem save`).
The comment of the form given up is then true, and a file chosen is saved to first.

**Issue 2231** (`doc/claude/issues/2231-*.md`): File > `Close schematic` answered `OK` on the
one tab writes `xschem exit force` in place of the bare `xschem exit`. `Cancel` (`# declined:
xschem exit`), a sheet with nothing unsaved (`xschem exit`), a tab that is not the only one
(the engine's own line) and the bare `xschem exit` are as they were.

Measured first (the card said "read, not measured"): on a display the replayed bare line
ASKS ITS BOX AGAIN. Row `R2231-S4` on the code before: one box in a fresh xschem; in the
user's form the real box `.__tk__messagebox` came up at the replay
(`/home/analog/gbs15/R13/R/reh/logs/c26r_before_1366.txt`).

## Rows, and how each was seen red

The code before is `/home/analog/g12t`, built. My suites were run against ITS binary (it reads
its own Tcl): `XSCHEM=/home/analog/g12t/src/xschem tests/headless/run_suites.sh --logdir
<suite>` from my copy (`/home/analog/gbs15/R13/R/run_before.sh`). Logs of the last such run:
`/home/analog/gbs15/R13/R/logs/test_given_up_doors_leave_comment_2192_rp4before_logdir.txt` (23 red, 9
green) and `test_close_schematic_ok_writes_discard_line_2231_before3_logdir.txt` (3 red, 9 green).

- `test_given_up_doors_leave_comment_2192`: RED before: U1 (no such proc), L1, L2, L2b, L3,
  L6, L6b (a house that is full for real), L7, L8, L9, L10, L11, L12, L13 (each showed the live line; L13: the fresh replay asked
  the forms `load saveas`, one `.dialog` came up, the end was not the session's) and L13b (the
  fresh replay without a display: the end was not the session's); Y2, Y3, Y6, Y7 (no line of
  the save; the log given again did not end where the session ended), Y5 and Y8 (the live
  line of the open where the comment belongs), D2 and D3 (the live line). GREEN
  before and after: U2, U3 (the refusals answer as before), L4 and L4b (a typed
  line of two commands, and a typed `source` of a file of two lines, stay live), L5 (the key
  Ctrl-o writes nothing on a sheet as saved), Y4 (a typed line that drew a wire, `Yes`: live,
  whole), D1 (three doors done: their live lines with the file's name).
- The rows of the save's line were seen red a second way, on this copy with the save's line
  taken out: one run of the suite with `door_press_is_own` standing in as "no" (a file of
  three lines beside the suite for that run, removed after it;
  `/home/analog/gbs15/R13/R/logs/r_tmp_part1_state_2192_rp4_logdir.txt`): 5 red (L2b,
  Y2, Y3, Y6, Y7), 27 green.
- The two conditions of the save's line were each seen to hold a row. With the helper
  standing in as "yes" for every line (the same kind of file, one run,
  `r_tmp_helper_yes_2192_rp2_logdir.txt`): Y4 alone red, the log held `xschem save` in place
  of the typed line that drew the wire. With the test of a sheet never saved taken out of
  `ask_new_file()` in a build made for one run and put back
  (`test_given_up_doors_leave_comment_2192_mut_logdir.txt`): Y8 alone red.
- `R2192-L11` is not a guard: it is red on the code before, where Properties > `Edit` under
  the sheet's own form left the live line. It pins that the rule is per door: under a form
  that is not the text's, `View` is not refused and keeps its live line, `Edit` is refused
  and leaves its comment.
- `test_close_schematic_ok_writes_discard_line_2231`: RED before: S1 (`xschem exit`), S4 (the
  fresh replay on a display: one box, the end not the session's), S5 (the fresh replay
  without a display: `tb~.sch` kept). GREEN before and after, as guards: U1, U2, S2 (what the
  line does), S3 (the session's end), S6 (Cancel; nothing unsaved), S7 and S8 (the Limit one
  level down), S9 (the first of two tabs).

## Runs: three arms, the last pass

`--nogui` / the display / `--logdir` (`/home/analog/gbs15/R13/R/logs/*_rp5_*.txt` for the first suite, `*_rp3_*.txt` for the
second; the last build):

- `test_given_up_doors_leave_comment_2192`: 5 / 5 / 32 checks, ALL PASS. `skip:` on the first
  two arms: the rows L, Y and D (they read the session log).
- `test_close_schematic_ok_writes_discard_line_2231`: 4 / 3 / 12 checks, ALL PASS. `skip:`
  the rows S on the first two arms; U2 on the two arms with a display (it is the row without one).

The family and the fences, each ALL PASS on the arms named (`*_f1_*.txt`, `*_f2_*.txt`):

- on all three arms: `test_open_asks_already_open_once_2109`, `test_second_door_form_up_2166`,
  `test_new_tab_door_writes_its_line_2171`, `test_exit_without_display_keeps_autosave_2173`,
  `test_doors_ask_before_sheet_goes_1994`, `test_typed_reload_and_clear_ask_2029`,
  `test_door_refuses_while_another_command_waits_2110`,
  `test_block_tab_closes_without_a_word_2077`, and, found by a grep of `tests/` for the procs,
  the C functions and the log lines I touched: `test_close_entries_follow_ctrl_w_2107`,
  `test_door_refuses_while_form_holds_typed_2170`,
  `test_save_asks_after_another_tabs_save_2096`, `test_tab_close_under_quit_form_2105`,
  `test_yes_on_never_saved_sheet_opens_save_as_2032`, `test_doors_count_places_first_2000`,
  `test_refusal_before_already_open_2075`, `test_move_given_up_at_quit_and_way_up_2113`,
  `test_no_at_a_save_writes_autosave_2098`, `test_edited_sheets_say_it_1950`,
  `test_replayed_quit_line_asks_2169`, `test_xschem_save_answers_1993`, `test_select_log_1620`;
- `--nogui` and the display: `test_file_dialog_tilde_names_2191`,
  `test_readonly_mark_changes_only_when_asked_2033`, `test_drag_abort_backup_1716`,
  `test_pin_marker_1724`, `test_startup_quiz`, `test_ase_saved_results_1705`,
  `test_ase_simchoice_1395`, `test_fluid_capture_1817`, `test_no_untitled_litter`;
- `--nogui`: `test_selflog_grep_guard` (row S2: the entry's line is handed on as a variable,
  under its `log_action -emitted` test), `test_descend_doors_1228`, `test_issue_stamp`,
  `test_home_isolation`, `test_registered_banner_1626`, `test_save_reload_copy_selflog`.

`test_startup_quiz` was red once (row A9: my first explanation was longer than the budget);
shortened, green. `test_action_replay.sh` (not registered, by hand): RED at one row, `log
missing placed instance`, the SAME on the code before (finding F7).

`tests/headless/test_file_menu_log.sh` belongs to the family too (it names
`menu_action_logged` and drives the File menu's lines; not registered, run by hand): RED at
one row, `-gui load logs resolved file once` (`process-1: 1 failed / 3 ok (want 9)`), the
SAME on the code before and with the save's line in
(`/home/analog/gbs15/R13/R/logs/test_file_menu_log_sh_rp1.txt` against
`/home/analog/gbs15/R13/Rv/logs/test_file_menu_log_sh_g12t.txt`: the verdict lines are
equal). Not mine and not cured here.

## In the user's form

The first batch's rehearsal scripts for its F1 and F2, copied into my folder and pointed at
my copy (`/home/analog/gbs15/R13/R/reh/`: the user's start line, a copy of their settings,
the Tip of the day on, 1366x768 under openbox, real forms, buttons clicked):

- F2 (`logs/c13r_1366.txt`): File > `Save as`, `Legacy Xschem`, `Cancel`: the session log's
  one line is `# declined: xschem saveas`; replayed in a fresh xschem no window comes up.
  Before (`/home/analog/gbs15/R12/reh/a/logs/c13r_1366.txt`): `.saveform` came up and waited.
- F1 (`logs/c07r_1366.txt`): the rehearsal's card 7 road (`./sky130A/run.sh tabA.sch tabB.sch
  --norecent`, a click on the text, `q`, the form typed into, Properties > `Edit`, `OK`): the
  log holds `# declined: xschem edit_prop` between the click's line and the three `xschem
  setprop` lines; replayed in a fresh xschem no form comes up and the sheet ends as the
  session's (`ALPHA typed`, 0.7, bold). Before: `.dialog 'Enter text'` came up and waited.
- N26 (`logs/c26r_1366.txt`, `sc/c26r.tcl`, mine): a device deleted, File > `Close schematic`,
  the REAL box, `OK` clicked: the log ends `xschem delete | xschem exit force`; replayed in a
  fresh xschem no box comes, the sheet is `untitled.sch` and the folder holds no `nand2~.sch`.
  Before (`logs/c26r_before_1366.txt`): the log ends `xschem exit`; the replay brought the
  box up; after `Cancel` the sheet was `nand2.sch*` and `nand2~.sch` stood beside it.

Each of the three also at 1920x1080 (`logs/*_1920.txt`): the same lines, the same end.

With the real forms on the fixture, before and after
(`/home/analog/gbs15/R13/R/logs/probe1_before.txt`, `probe1_after.txt`): the Load form's
`Cancel`, the Save as form's `Cancel`, `Legacy Xschem` and `Cancel`, the setting
`open_in_new_window` on, the tabs off (one window).

## What changed that nobody asked for

Measured by the guards above and by `probe1` on both builds. One thing a designer can see:
the Command window echoes the log's line, so after such a press it shows `# declined: xschem
edit_prop` (or the other comments) where it showed the live line. After a `Yes` at the
`save file?` of File > `Open` (the menu, Ctrl-o, the toolbar, the typed line) the log, and
so that echo, hold one line more than before, `xschem save`: for the key and the toolbar it
is a line where they wrote none. Nothing else: no sentence, no box, no file, no selection,
no undo step.

## States beside the item that I tried

| state | what it does |
|---|---|
| the toolbar's `Open`, the Load form left | nothing written, before and after (`probe1` P3) |
| the key Ctrl-o, the form left | nothing written, before and after (row L5) |
| `save file?` answered No, then the form left | the comment; the sheet keeps its edit (row L2) |
| `save file?` answered Yes, then the form left | `xschem save`, then the comment; given again in a fresh xschem on a fresh copy the file is written, no `*`, no box, no form (row L2b) |
| the same, a file chosen | `xschem save`, then `xschem load {<file>}`; given again: saved, then loaded (row Y2) |
| the same typed (`xschem load`), the form left | `xschem save` alone (the Command window adds no line where the engine wrote one); given again: the session's end (row Y3) |
| a typed line that drew a wire and then `xschem load`, Yes, the form left | the typed line, live and whole, no `xschem save`: as before; given again it asks `save file?` again (row Y4) |
| the same, a file chosen | `xschem load {<file>}` alone, as before: neither the typed line nor the save is in a line; given again the edit is lost unasked (the closing read's measure; open card O6) |
| Yes on a sheet never saved, its form `Save as` given up | the door stops before the Load form; `# declined: xschem load` (the engine's `door_stop_log()`); no line of a save (row Y5) |
| Yes on a sheet never saved, a name given at `Save as` | the form's own `xschem saveas {<name>} schematic`, no `xschem save`; then the Load form; left there: the comment; given again: the session's end, the named file written (row Y8) |
| a read-only bench with edits, its box answered OK | nothing can be written; the Load form comes; left there: the comment alone, no line of a save (row Y5) |
| Yes whose write failed; `No` at `Save anyway?` | the door stops with the comments of issue 2096 (`# failed:`, `# not saved, answered No:`), as before (read; `door_stop_log()` untouched; not driven) |
| the file chosen is open in another tab, `Already open` answered Cancel, after a Yes | `xschem save`, then the first batch's `# declined: xschem load`; given again: the session's end (row Y6) |
| the key Ctrl-o on an edited sheet, Yes, the form left | `xschem save` alone (no wrapper writes a key, so no comment); given again: the session's end (row Y7) |
| `open_in_new_window` on | the comment (`probe1` P8) |
| a typed line of two commands; a typed `source` of a file | stays live, whole (rows L4, L4b) |
| the door's line typed, bare and by the block's name | its comment (row L8) |
| the tabs off, one window, Close schematic `OK` | `xschem exit force` (`probe1` P9) |
| one level down, the bench above edited, `OK` | the bare `xschem exit`, as before (rows S7, S8) |
| the first of two tabs, `OK` | the engine's own line, as before (row S9; finding F1) |
| no display | the entry asks nothing, keeps the autosave file, hands on the bare line (row U2); the doors of 2192 answer as before (rows U2, U3 of that suite) |
| a log written before | holds the live lines and replays as it did; nothing reads differently |

## Decisions that are the user's

Open cards (not built; today's behaviour kept):

- **O1 (2192, Open 2)** File > `Open in new window` left at the Load form still writes the live
  `xschem load_new_window` (`probe1` P4, the same before). `repair`: one line in the
  `load_new_window` branch of `src/scheduler.c`. `leave`. The card names File > `Open`.
  I recommend `repair`: it is the same form left the same way, and the live line waits at
  the form when the log is given again.
- **O2 (2231, Open 1)** One level down with the sheet above edited the `OK` still writes the
  bare `xschem exit`: there `xschem exit force` leaves the autosave file of the sheet above,
  which the session's `OK` removed (row S8). `build`: a word of its own for the command.
  `leave`. I recommend `leave`: the bare line asks, which is the safe side, and a new word
  of the command is a larger choice than this state is worth.
- **O3 (2231, Open 2)** The tab menu's `Close tab` on the one tab, `OK`: no line at all in the
  log (`probe1` P5, the same before). `build`: the entry's line. `leave`. I recommend
  `build`, with the three lines of part 2's N27: a sheet cleared with nothing in the log is
  the larger gap, and the entry runs the same command as File > `Close schematic`.
- **O4 (2231, Open 3)** `xschem exit` typed and answered `OK` stays the live typed line
  (`probe1` P6, the same before). I recommend `leave`: a typed line is written as it was
  typed, and a log that asks again loses nothing.
- **O5 (2192, Open 3)** Properties > `Edit` whose own form is given up leaves the live `xschem
  edit_prop`; replayed, the form waits (`probe2`, measured after; it is not a refused door).
  I recommend `leave`: the door did open its form, and to tell "given up" from "confirmed
  with nothing changed" the form itself would have to tell the wrapper.
- **O6 (2192, Open 7)** Two typed roads whose `Yes` saves and whose save is in no line of
  the log, both the same on the code before the batch: `xschem wire ... ; xschem load`
  typed, `Yes`, A FILE CHOSEN (the log: `xschem load {<file>}` alone; given again: session
  `written 1`, replay `written 0`, nothing asked); `xschem load -inplace {<file>}` typed,
  `Yes` (the log: the load's line alone; given again the same loss). `build`: the save's
  line where the open goes on to log its own line, and at the in-place arm of the
  dispatcher's `load`. `leave`. I recommend `build`, in part 2 with N27 (1) and the older
  finding F4: there the helper's reason (keep the typed line) does not hold, because the
  open's own line has taken the typed line already.
- The two doors of 2192 at the question about the bench above: yours by name (issues 1994
  and 2029); nothing changed.

Confirm cards (a choice I had to make to build):

- **C1** The line of an answered discard is `xschem exit force`, an existing form of the
  command (no new word, no change of the `exit` branch). The alternative: a new word.
- **C2** `Save as symbol` given up gets the same comment with its own words (`# declined:
  xschem saveas {} symbol`): it is the same line of `saveas()`.
- **C3** A typed `xschem load` left at the Load form, and the door's line typed and refused,
  become the typed line's comment (the first batch's form for a typed line that did nothing).
- **C4** The refusal after the count (the tab could not be made although a place was counted
  free) is not given the comment and is left as it was. NOBODY MEASURED IT, neither I nor
  the second reading: the editor's own commands do not produce that state (it needs the
  making of the tab to fail after the count said yes). What the log holds there is read off
  the code only: the door's own `newwin_refuse`, and the wrapper's live line.

## Findings

F3 was made worse by this item's comment and is cured for File > `Open` (below). The others
are older: the same on `/home/analog/g12t`, and none of them is cured here.

### F4 HIGH by the rule of point 98, older: `Cancel` at `save file?` after a typed line of two commands loses the first command in the log
`xschem wire 600 -300 700 -300 ; xschem load` (or `; xschem clear schematic`) typed, `save
file?` answered Cancel: the wire is on the sheet, the log holds `# declined: xschem load` and
no line of the wire; replayed, no wire (`/home/analog/gbs15/R13/R/logs/probe4_before.txt`,
`probe4_after.txt`; `probe4.tcl`). Cause: `door_stop_log()` (`src/actions.c`) writes its comment
whatever the typed line was, and the Command window then writes no line of its own (read,
not measured apart: the same door also marks the typed line declined). It stands at the doors of
issues 2096 and 2029 (the latter has an open `rule`). Cure's size: the engine's comment
through `door_press_declined`, a few lines; not on my cards.

### F1 MEDIUM, older: the first of two tabs closed with `OK` replays as nothing closed
File > `Close schematic` on the first tab with a second tab open writes `xschem new_schematic
destroy .x1.drw` (the sheets are swapped before the tab goes). Replayed in a fresh xschem the
line closes nothing and says nothing: two tabs, the bench with the edits the session dropped
(`/home/analog/gbs15/R13/R/logs/test_close_schematic_ok_writes_discard_line_2231_m1_logdir.txt`).
Beside part 2's N27 (2).

### F3 HIGH as the item first left it, cured for File > `Open`: the save made by `Yes` at `save file?` was in no line of the log
Older in its cause (the `Yes` logged nothing) and made grave by the item's comment. Measured
on both builds: on the code before, the log held the live `xschem load`; given again it asked
`save file?` again and a person there could answer `Yes` and reach the session's end. With
the comment in place of that line and no line of the save, the log given again ended with
the bench's edit unsaved, its `*`, the file on disk the old one, and nothing asked: a press
that did its work was under a comment. I had ranked that "MEDIUM, older" and pinned it as
good in row `R2192-L2b`; both were wrong. Now the save has its own line (`## What is
built`), row L2b reads `xschem save` before the comment and the end of that log given again, and rows Y2, Y3, Y6 and Y7 read the
end of the log given again. It still stands at the other doors whose `Yes` saves (`## Repair
pass`, the list): part 2's N27 (1).

### F2 LOW, older: the tab menu's `Close tab` on the one tab writes no line (open card O3).

### F5 LOW, older: File > `Open in new window` left at the Load form (open card O1).

### F6 LOW, older: Properties > `Edit` whose form is given up waits at a replay (open card O5).

### F7 LOW, older: `tests/headless/test_action_replay.sh` is red at `log missing placed instance`
Not registered; the same against the binary of the code before
(`/home/analog/gbs15/R13/R/logs/test_action_replay_before_display.txt`).

## Gaps I know of

- The full house of rows U3, L6, L8 and L12 is a stand-in for `hi_descend_house_full` (the
  door's own count); row L6b fills the house for real, by the editor's own command.
- `new_file_browser` on (File > `Open` through the other form): not measured.
- `xschem load {}` typed is rewritten to `xschem load -gui {}`, opens no form and stays a
  live line (the same on the code before; it does nothing when the log is given again).
- A typed line of two commands that ends in `xschem load`, answered `Yes`: no `xschem save`
  is written (it would take the typed line, and its first command, out of the log). Where
  the Load form is then left, the typed line stays live, whole, and given again it asks
  `save file?` again, as before the item (row Y4). Where a FILE IS CHOSEN, the open's own
  `xschem load {<file>}` is the one line of that press: the typed line with its wire and the
  save are in no line, and given again the load goes over the unsaved edit, nothing asked,
  the bench's file not written (measured in the closing read on both builds, road
  `p-two-commands-chosen` of `/home/analog/gbs15/R13/Rv/c/pI_after.txt` and
  `pI_before.txt`: the same on the code before the batch). Open card O6.
- `xschem load -inplace {<file>}` typed over the edited bench, `Yes`: the session writes the
  bench, the log holds the load's line alone, the save is in no line; given again the load
  goes over the unsaved edit, nothing asked, the file not written (road `n-inplace-Yes` of
  `Rv/c/pJ_after.txt` and `pJ_before.txt`: the same on the code before). Open card O6.
- Work typed in the dialog of Tools > `Execute TCL command` is in no line of the log
  (older). After it (`xschem wire ... ; xschem load` typed there, `Yes`, the form left) the
  door's `xschem save` given again writes the bench's file without that work, where the
  code before wrote no file; Ctrl-s after the same work gives the same log and the same
  replay on the code before (roads `x-execute-tcl-wire` of `Rv/c/pJ_*.txt` and
  `s-exec-tcl-wire-then-ctrl-s` of `Rv/c/pL_*.txt`).
- One bench in two tabs, the other tab saved meanwhile: the save's line given again met a
  box in 1 run of 3 (`Save anyway?`; roads `two-tabs-*` of `Rv/c/pL_after.txt`,
  `pL_after2.txt`, `pL_after3.txt`); Ctrl-s in place of the door flips the same way on the
  code before (`pL_before.txt`, `pL_before2.txt`). No row of mine has the bench in two tabs.
- A file chosen at the Load form whose name cannot be written between braces is not logged
  by the open; after a `Yes` the log then holds `xschem save` and no line of the open, where
  the wrapper wrote the live `xschem load` (read, not measured).
- The key Ctrl-o on an edited sheet answered `Yes` now writes `xschem save` (the same line of
  `ask_new_file()`; row Y7). The toolbar's `Open` there: read (the same function, no
  wrapper), not driven.
- The other doors whose `Yes` saves are measured once each and not built (`## Repair pass`).
- The keys Alt-e and Ctrl+Shift+Q at a refused door: read (no wrapper writes a key), not
  measured.
- `doc/claude/TEST_LESSONS.md` was read in parts before the suites were written (its lines
  on the session log, on a child xschem for a replay, on polls, and the end of section 5),
  not whole.

## Join

- `tests/run_regression.tcl`: my two lines stand before `"headless/test_no_untitled_litter"]`
  in both lists; `tclsh /home/analog/gbs15/R13/check_lists.tcl /home/analog/g13r` after a join.
- `src/startup_quiz_bank.tcl`: my block stands right before the line `# ... This quiz`; the
  topic `Session log: doors given up` is mine alone (two questions; part 2 may add).
- `close_schematic_entry`: part 2 (N27 (3)) changes the same proc. The line is now chosen
  in a variable (`set line ...`) and handed on once, under the `log_action -emitted` test:
  row S2 of `test_selflog_grep_guard` needs a literal `xschem log_action {xschem ...}` within
  two lines of that test, so keep the variable.
- `door_press_declined`: item S and part 2 call it from `quit_xschem` with a door of one
  word; that road is unchanged. After a merge `/usr/bin/grep -c '\[door_line_is ' src/xschem.tcl`
  answers 1: the one call, inside `door_press_declined`.
- `open_sub_schematic`: `/usr/bin/grep -c 'newwin_door_refused "Open in new window' src/xschem.tcl`
  is the number of early refusals; item RC works beside (the door's line).
- `src/actions.c`: one call each in `ask_new_file()` and `saveas()`, both `tcleval("catch
  {door_press_declined {xschem ...}}")`; item RA changed other functions of that file.
- `ask_new_file()` also writes `log_action("xschem save")` after its `save(1, 0)`, under
  `door_press_is_own {xschem load}` (`src/xschem.tcl`). Part 2's N27 (1) builds the save's
  line at the Quit: the same writer and the same helper take the other doors there (File >
  `Clear Schematic` and the way up log no line of their `Yes` today). After a merge
  `/usr/bin/grep -c 'door_press_is_own' src/actions.c` answers 2 (the comment and the call).
- **For the join agent JL, issue 2231's Limits.** Its last line says what is true of THIS
  copy: `xschem exit force` given again takes what the sheet holds, also what it held before
  the replay began, and removes that sheet's autosave copy, where the bare line asked. The
  cure is the replay's (item RA: a replayed `xschem exit force` whose sheet held unsaved
  work when the replay began is not carried out, says one sentence and stops). With RA's
  refusal in, JL reads that Limits line again and rewrites it to the joined state, and adds
  the row that holds it: the rows `X1force` and `X2force` of
  `/home/analog/gbs15/R13/Rv/pB.tcl` (one tab with a device deleted and unsaved and its
  autosave copy beside; two tabs with the edited bench in front; the line given: no box
  today, the refusal then).
- For the join agent JL: the comments of this part are written only through
  `door_press_declined`; the engine's `door_stop_log()` is untouched (finding F4).

## Cards

- `doors-given-up-or-refused-that-still-leave-a-live-line-in-the-session-log` (P, issue 2192):
  its two free doors, with F1 and F2: built. Its two other doors: the user's by name.
- `file-close-schematic-answered-ok-on-the-one-tab-still-writes-a-live-xschem-exit-into-the-session-log`
  (N26, issue 2231): built, for the top level; one level down is open card O2.
- Issue number 2232 is part 2's; not used here.

## What I searched (points 76 and 86)

`tests/headless/owed.sh show` (read only): the open `rule` entries 1994, 2029 (the two doors
left alone), 2050 (the box of File > `Close schematic` with the block edited: only the line
after the answer was changed, at the top level, where that box names one sheet), 1620 (not
touched). `doc/claude/issues` for the marks `THE RULING IS STILL THE USER'S` and `for me`
with the words of my doors: nothing that covers them. The two checks of the plan
(`kept_check.md`, `confirm_check.md`) for my cards: NEAR N54 and N55, met C41, C22, C45.

## About my own runs

- The guard waited once, 120 s (the load), before the last run of two fences; 54 minutes by
  `date` from 21:24 to 22:19, that wait included. One process tree at a time; serial `make` once
  (`/home/analog/gbs15/R13/R/logs/make1.txt`; one older warning, `add_ext`).
- `test_descend_doors_1228` is red on the display arm (0 passed), the same against the
  binary of the code before: it is registered for the arm without a display only.
- The user's-form runs start xschem without `--logdir`, so the product wrote its session
  logs under `/tmp/Xschem.log*`, as every such start does; I did not remove them (the names
  are shared with other sessions). My scratch workareas under
  `/home/analog/gbs15/R13/R/reh/home` are removed.
- For the "before" of `test_action_replay.sh` a copy of the script with the other binary
  stood in `tests/headless/` for one run and was removed.
- One shell call of the last pass (the fences on the display arm, one after the other) was
  moved to the background by the harness after 180 s and ended by itself with status 0;
  nothing else was started while it ran.
- No process of mine is left. Beside my copy and my folder, only the product's own session
  logs under `/tmp` (above) and the launchers' throwaway homes, which they remove.

## Repair pass

After the second reading (`/home/analog/gbs15/driver/verify13_R1.md`) and the driver's
rulings (`/home/analog/gbs15/R13/rulings13_R.md`), 11 December 2026 from 23:51 by `date`.
The sections above describe the state after this pass.

**Ruling 1: cure (a) was built, inside its bound.** In `ask_new_file()` only: the save's
own line, `log_action("xschem save")`, right after `save(1, 0)` answered 1 and before the
Load form. Size: 23 lines in that function, 15 of them the comment (two declarations, the
save's answer kept, one `if` of two lines); beside it one helper in `src/xschem.tcl`,
`door_press_is_own` (6 lines of code under its comment). Nothing of `open_asks_above`,
`clear_asks_above`, `door_stop_log()` or `door_stop_begin()` was touched: the two doors at
the question about the bench above log what they logged.

Why the helper: a wrapper writes its own command only where nothing else was written
(`menu_invoke_logged`, `ciw_log_outcome`). A line of the engine written for `xschem wire ... ;
xschem load` typed and answered `Yes` would have taken the typed line, and its wire, out of
the log: a press that did work, lost. So the line is written only where the wrapper's own
command IS `xschem load`, or where no wrapper writes the press (a key, the toolbar, a
script); every other line stays live as it was before the item (row `R2192-Y4`).

What the door does where the `Yes` saved nothing, and what the log holds (rows `R2192-L2`,
`R2192-Y5`, `R2192-Y8`; the last line of the table is read in `save()`, not driven):

| the `Yes` (or the answer in its place) | the door next | the log |
|---|---|---|
| `No` at `save file?` | the Load form comes | left there: `# declined: xschem load`; no line of a save |
| a read-only sheet with edits (its box `OK`) | the Load form comes | left there: `# declined: xschem load`; no line of a save |
| a sheet never saved, the form `Save as` given up | the door stops; no Load form | `# declined: xschem load` (the engine's `door_stop_log()`) |
| a sheet never saved, a name given | the Load form comes | the form's own `xschem saveas {<name>} schematic`; no `xschem save` |
| the write failed; `No` at `Save anyway?` | the door stops | `# failed: xschem load`; `# not saved, answered No: xschem load` |

The first batch's comment at `Already open` answered Cancel, after a `Yes`: measured (row
`R2192-Y6`). It had the same fault (the bench saved, the log held the comment alone), and
the same line cures it: the save's line is written before the form, so the log holds `xschem
save` and then `# declined: xschem load`, and given again it ends where the session ended.

**Rows turned and added** (`tests/headless/test_given_up_doors_leave_comment_2192.tcl`; each
`Y` row, `L2b` and `D1` is read at the END of the log given again in a fresh xschem on a fresh copy
of the bench: the replay's answer, nothing raised, no `replay STOPPED`, no form, no
`.dialog`, no box, the end equal to the session's tab by tab with no `*`, and the bench's
file equal to the one the session wrote):

- `R2192-L2b` TURNED (it asserted the fault): `Yes`, the form left: the live line `xschem
  save` before the comment, and the log given again writes the file, no `*`, no box, no
  form, the session's end.
- `R2192-L11` renamed for what it pins (it is not a guard: red on the code before).
- `R2192-Y2` `Yes`, a file chosen (saved, then loaded).
  `R2192-Y3` the same typed. `R2192-Y4` a typed line that drew a wire first: live, whole.
  `R2192-Y5` `Yes` where the save did not happen (a sheet never saved with its form given up;
  a read-only bench). `R2192-Y6` `Already open` answered Cancel after a `Yes`. `R2192-Y7`
  the key Ctrl-o, `Yes`, the form left: the save's line, no comment. `R2192-Y8` a sheet
  never saved, `Yes`, a name given at `Save as`, the Load form left: the form's own line, no
  bare `xschem save`, the comment.
- `R2192-D1` three doors DONE keep their live line with the file's name (File > `Save as`
  with a name, File > `Open selected schematic in new window` on the block, File > `Open`
  with a file chosen), and that log given again reaches the session's end. `R2192-D2` the
  REAL Load form and the REAL form of `Save as`, each left by Escape and by the close
  button of its window: the comment, no live line. `R2192-D3` the door typed in another
  spelling (`::xschem load`, two blanks, a comment behind `xschem saveas`, a `;` behind).

Seen red: against the binary of the code before, `--logdir`: 23 red, 9 green (the rows
named under `## Rows`). On this copy with the save's line taken out (the helper standing in
as "no" for one run): L2b, Y2, Y3, Y6, Y7 red, the other 27 green. The helper standing
in as "yes": Y4 alone red. The test of a sheet never saved taken out (one build): Y8 alone
red.

**Runs of this pass** (`/home/analog/gbs15/R13/R/logs/`): the two suites on `--nogui` / the
display / `--logdir`: 5 / 5 / 32 and 4 / 3 / 12, ALL PASS (`*_rp5_*.txt` and `*_rp3_*.txt`, the last build). The family, one
suite at a time (`family_rf.txt`, `*_rf_*.txt`), ALL PASS: on `--logdir` the 29 suites of
that file (the doors that ask, save, open and close; the two selflog suites; the suites a
grep of `tests/` found for `ask_new_file`, File > `Open` and Ctrl-o); on `--nogui` and on
the display the eleven nearest (2109, 2096, 1994, 2029, 2032, 2098, 2171, 1993, 1995, 1996,
1980). The fences last, ALL PASS (`fences_rfe.txt`, and again after the last change of the suite for
the four that read the suites' text, `*_rp4_nogui.txt`): `test_startup_quiz` 684 on
`--nogui` and 769 on the display, `test_selflog_grep_guard` 391, `test_issue_stamp` 102,
`test_home_isolation` 123, `test_registered_banner_1626` 10, `test_no_untitled_litter` 21
and 21, `test_ase_saved_results_1705` 79 and 92, `test_descend_doors_1228` 31 (`--nogui`,
its arm). After the last build the two suites on the three arms and five of the nearest on
`--logdir` (2109, 2096, 1994, 2032, 2029) once more: ALL PASS. The family and the fences
ran before the last rows were added and row L2b was given its replay, and before the build
was made again from the same source; they were not all run again.
`test_file_menu_log.sh`: red at its one row, the same as on the code before (above).

**The other doors whose `Yes` at `save file?` saves, measured once each** (the bench edited,
`save file?` answered `Yes`; `/home/analog/gbs15/R13/R/probe5.tcl`, `probe5_after.txt`). Not
built: they are part 2's (N27 (1)).

| door | `save file?` asked | the file written | a line of the save in the log |
|---|---|---|---|
| File > `Clear Schematic` | yes | yes | NO: `xschem clear schematic` alone |
| File > `Open recent` (the menu's own entry) | no: it made a tab beside the edited sheet | no | no save to log |
| a tab's close (Ctrl-w on the edited second tab) | yes | yes | YES: `xschem save`, then `xschem new_schematic destroy <tab>` |
| the Library Manager's open (its command `by_hand {xschem load -gui <file>}`, not through its window) | no: a tab beside | no | no save to log |
| the way down (the key `e` on the block, the bench edited) | no: the edit stays in the sheet above | no | no save to log |
| the way up (Ctrl-e in the edited block) | yes | yes | NO: `xschem go_back` alone |

**Ruling 2**: nothing built; issue 2231's Limits say what is true of this copy, and `##
Join` holds the line for JL. **Rulings 3 and 4**: not in this pass. **Ruling 6**: the
Findings' head and F3, issue 2192's Open 4, the family's `test_file_menu_log.sh`, the Gaps
line for `xschem load {}` typed, card C4 (nobody measured it). **Ruling 7**: O1 to O5 stay
open, each with my recommendation.

A third question in the quiz bank, topic `Session log: doors given up`
(`open-yes-then-form-left-logs-the-save`), for the save's line.

**What I could not do, and what is read and not driven**: card C4 is not measured; the
Library Manager's open was measured by its command, not through its window; the toolbar's
`Open` with a `Yes` is read, not driven; a failed write and `No` at `Save anyway?` at this
door are read; `new_file_browser` on is not
measured; the user's-form rehearsal was not run again for the `Yes` road (the second
reading's script `Rv/reh/sc/c30r.tcl` is the one to run after the join); nothing was run
with the other items in.

**About this pass's runs**: 27 minutes by `date`, from 23:51 to 00:19 of 12 December; one
process tree at a time, each behind the guard, niced; the guard never made me wait. Serial `make` three times (`logs/make_repair.txt`, then
`make_mutant.txt` for the one run with a test taken out, then `make_repair2.txt` from the
source put back: `/usr/bin/grep -c MUTANT src/actions.c` answers 0; the one older warning,
`add_ext`). The family and the fences ran as one shell call each in the background, one
suite after the other; nothing else was started while either ran. A temporary file stood
beside the suite for one run each (`tests/headless/r_tmp_part1_state_2192.tcl`,
`r_tmp_helper_yes_2192.tcl`) and is removed.
No process of mine is left.

## Last pass

After the closing read (`/home/analog/gbs15/driver/verify13_Rc.md`: the repair holds; 0
HIGH, 0 MEDIUM, 6 LOW) and the driver's rulings (`/home/analog/gbs15/R13/rulings13_R_last.md`),
12 December 2026 from 00:47 by `date`. Papers, one red run and one look card. No change of
the product's code: `git diff --stat` is the same before and after
(`/home/analog/gbs15/R13/R/logs/last_stat_before.txt`), the binary is rebuilt and newer than
`src/actions.c`. The sections above describe the state after this pass.

**1. Papers, in true words (the closing read's F1 and F3).** Issue 2192's Limits and this
receipt's Gaps no longer say "asks `save file?` again" for every typed line of two commands
answered `Yes`: that holds where the Load form is LEFT (row Y4). Where a FILE IS CHOSEN the
log holds `xschem load {<file>}` alone, and given again the edit is lost unasked. And
`xschem load -inplace {<file>}` typed and answered `Yes`: the save is in no line. Both are
the same on the code before the batch; one open card for both, with the measure: **O6**
(issue 2192, Open 7; the stamp says `open=7`). The states table and point 6 of the decide
list say the same.

**2. Two Gaps lines (the closing read's F2 and F6, both older)**: work typed in the dialog
of Tools > `Execute TCL command` is in no line, so the door's `xschem save` given again
writes the file without it (Ctrl-s does the same on the code before); one bench in two
tabs: the save's line given again met a box in 1 run of 3 (Ctrl-s the same). Both also in
issue 2192's Limits.

**3. The red run for `wrote == 1`.** In a scratch build with that test taken out of the
`if` in `ask_new_file()` (`logs/make_last_mutant.txt`), the suite on `--logdir`
(`logs/test_given_up_doors_leave_comment_2192_lastmut_logdir.txt`): 2 red, 30 green. Red:
`R2192-L2` (`No` at `save file?`: the log held `xschem save` where nothing was saved) and
`R2192-Y5` (the read-only bench). The source was put back (its md5 the same as before the
run; `/usr/bin/grep -c MUTANT src/actions.c` answers 0) and the binary built again. The
test of `filename` stays, and the comment beside it now says that it is true at every call
today (each caller passes NULL) and why it stays: four comment lines reworded in place, no
line added or removed, no code token changed; built again after it
(`logs/make_last_final.txt`).

**4. The look card, typed once from its first line** in the user's form: their start line,
a copy of their settings, the Tip of the day on, the Library Manager raised with the
keyboard, 1366x768 off screen under openbox, the real box and forms, real keys
(`/home/analog/gbs15/R13/R/reh/`: `lines/c30u.txt`, `sc/c30u.tcl`, log
`logs/c30u2_1366.txt`; a first run with `./src/xschem --norecent` on a copy of `nand2.sch`,
where no Library Manager comes, is `logs/c30r_1366.txt`: the same end).

**LOOK L-R1: File > `Open` on an edited sheet answered `Yes`, and its log given again.**

In a terminal, from the tree's root:

    rm -rf ~/r12try_b && mkdir -p ~/r12try_b && cp -r sky130A ~/r12try_b/
    ln -s "$PWD/src" ~/r12try_b/src && ln -s "$PWD/xschem_libs_newsym" ~/r12try_b/xschem_libs_newsym
    cp doc/claude/left_1915_batch/receipts/R12-B-sheets/tabA.sch doc/claude/left_1915_batch/receipts/R12-B-sheets/tabB.sch ~/r12try_b/
    cd ~/r12try_b && ./sky130A/run.sh tabA.sch tabB.sch --norecent

It shows: the schematic window with `tabB.sch` in front, the Library Manager raised over
it, the Tip of the day (close it), and the Command window, whose title names the session's
log: `xschem CIW - /tmp/Xschem.log.<n>`. Note that name.

1. In the Command window type `xschem wire 600 -300 700 -300` and press Enter. A wire is on
   the sheet and the title reads `tabB.sch*`.
2. File > `Open`. The box `Ask Save` comes (`Yes`, `Cancel`, `No`): press `Yes`. The form
   `Load file` comes: press `Cancel`. The title reads `tabB.sch`, with no `*`.
3. In a second terminal: `cp /tmp/Xschem.log.<n> ~/yes_road.log` (the name from the Command
   window's title), then `tail -2 ~/yes_road.log`. It shows the two lines `xschem save` and
   `# declined: xschem load`.
4. File > `Quit Xschem`. xschem closes.
5. In the first terminal type the four lines of the start again: a fresh copy of the two
   sheets, a fresh xschem. `tabB.sch` shows no wire.
6. Tools > `Replay action log...`. The dialog `Replay action log` comes with the keyboard in
   `File name:`. Type `~/yes_road.log` and press Return.
   It shows: the wire on `tabB.sch`; the title `tabB.sch` with NO `*`; NO box and NO form
   (the windows are the schematic window, the Command window and the Library Manager); the
   Command window says `# replayed action log {<your home>/yes_road.log}`. In the second
   terminal `ls ~/r12try_b` shows no `tabB~.sch`.

As rehearsed: after step 2 `modified=0`, `wires=1`, the sheet's md5 `f1c7a4a86451` (the
fresh copy's is `d40c1d36284c`); the session's log: `xschem library_manager`, `xschem wire
600 -300 700 -300`, `#= 0`, `xschem save`, `# declined: xschem load`. After step 6:
`modified=0`, `wires=1`, the md5 `f1c7a4a86451` again, no window beside the three, the
folder with no `tabB~.sch`. The log is copied BEFORE the Quit on purpose: the Quit adds its
own line, and a replayed quit line asks (issue 2169), which is not this card's look. What
the rehearsal does not show: the user's own screen and the Windows X server; 1920x1080.

**Runs after it** (`logs/*_last_*.txt`, the last build), `--nogui` / the display /
`--logdir`: `test_given_up_doors_leave_comment_2192` 5 / 5 / 32,
`test_close_schematic_ok_writes_discard_line_2231` 4 / 3 / 12, ALL PASS; `test_issue_stamp`
102 and `test_selflog_grep_guard` 391 on `--nogui`, ALL PASS. Nothing else was run again.

**About this pass's runs**: one process tree at a time, each behind the guard, niced, under
a `timeout`; the guard never made me wait; serial `make` three times (the scratch build, the
source put back, the comment). The rehearsals' throwaway folders under
`/home/analog/gbs15/R13/R/reh/home` are removed (`r12try_b`, `r12try_m`, `yes_road.log`);
they started xschem without `--logdir`, so the product wrote its own `/tmp/Xschem.log.<n>`,
left as they are. No sheet of the tree was edited: the rehearsals work on copies in my
folder. `find /home/analog/g13r -name '*~.sch' -not -path '*/.scratch/*' | wc -l` answers 0.
No process of mine is left.

## Files changed (`git status --short`)

     M doc/claude/TEST_LESSONS.md
     M src/actions.c
     M src/startup_quiz_bank.tcl
     M src/xschem.tcl
     M tests/run_regression.tcl
    ?? doc/claude/issues/2192-a-door-given-up-or-refused-leaves-a-comment-in-the-session-log.md
    ?? doc/claude/issues/2231-file-close-schematic-answered-ok-on-the-one-tab-writes-the-line-of-an-answered-discard.md
    ?? doc/claude/left_1915_batch/receipts/R12-R-fix.md
    ?? tests/headless/test_close_schematic_ok_writes_discard_line_2231.tcl
    ?? tests/headless/test_given_up_doors_leave_comment_2192.tcl

## What the driver must decide

1. F4 (HIGH by the rule, older): to part 2 by the ruling; it stands beside the open `rule`
   2029.
2. F1 (MEDIUM, older): to part 2 of this item (beside N27 (2)) by the ruling.
3. F3: cured for File > `Open`; the other doors of its list are part 2's (N27 (1)).
4. Open cards O1 to O6 (each with my recommendation), confirm cards C1 to C4 (C4: nobody
   measured it). The look card L-R1 (`## Last pass`) is yours to file.
5. F7: `test_action_replay.sh` is red on the base at one row; the brief names it family.
6. The save's line is not written for a typed line of two commands (row Y4): with the form
   left that line asks again when the log is given again; with a file chosen the log holds
   the open's line alone and the edit is lost unasked, as on the code before (open card O6,
   with `xschem load -inplace {<file>}` typed: part 2's).
