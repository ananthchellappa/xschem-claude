# R12 join J_DOORS (tag JD): the doors, the way down, the session log and the property form

Join of items D (issues 2170 to 2172), E (2173, 2174), C (2168, 2169), G (2177, 2178, 2118),
B part 1 (2165, 2166) and, for `src/callback.c` alone, N2. Copy `/home/analog/g12jd`, a linked
worktree at `f865ce3a1` (the merge copy's commit after item D's pick); probes and logs in
`/home/analog/gbs15/R12/JD/`. First `date` of the join: 11:49:51 on 11 December 2026.

## What met, and what the join changed (by proc and function)

**1. The door's test of the property form asks item B's rule (D with B).**
`newwin_form_typed` (`src/xschem.tcl`) told "the form shows an instance of the window in front"
by `::slickprop::nav(win)` against `xschem get window_number`. It now asks `slickprop::home_away`
of the form's home (`nav(home)`: window, level, file): the door is refused only where that
answers empty (the form's own sheet is in front) and the form holds something typed. A form
with no home noted is asked by its window, as before. Nothing else in the proc changed;
`newwin_form_typed_say` and `newwin_busy_refusal` are as they were.
- Measured on the merge copy before the change: (b) the form typed for a block of the bench's
  tab, a click on the block's tab, the door there: NOT refused, the form stays with what was
  typed, and back on the bench's tab its `OK` writes the name: right already by item B's rule
  (row J1 green before and after). (c) one level down in the form's own window: the door WAS
  refused with `Press OK or Cancel in the Edit Properties form first`, where that `OK` is
  refused by issue 2165 (row J2 red before). After the way up the form's `OK` wrote in both
  states: nothing typed is lost on either road, before or after.

**2. Issue 2172's line comes down with its cause, and is told once per window (D with E).**
Measured first, where a window's busy count comes back: through three functions of
`src/xinit.c` that lower it on the window it was raised on (`window_mark_lower()`: the end of
every key's handler in `callback()`, the forms of `src/editprop.c`, callers in
`src/scheduler.c` and `src/actions.c`; `window_mark_put()`: the branches of `callback()` that take the count off for
a command that switches windows; `window_wait_unmark()`: a feature's wait), and by hand in
`window_release()` and the `ask_unsaved` arm of `src/scheduler.c`, in the close pass of
`src/xinit.c` and in the keys of `handle_key_press()` that load into a new tab. One helper
called by the three functions covers the dialog of a key, the dialog of a menu's command and a
wait: built. The hand-lowered counts are not touched (open card JD-O2).
- `src/xschem.h`: `STATUSMSG_REFUSAL_COMMAND` (the fourth cause's bit) and the field
  `descend_busy_other_told` of the window's context, beside item E's `statusmsg_refusal`.
- `src/scheduler.c`, `statusmsg_refusal_cause()`: the word `command`; the error for an unknown
  word names four. Comments of `statusmsg_refusal_mark()` and of the `statusmsg` branch.
- `src/xinit.c`: new `window_mark_free()` (the count of a live window is 0 and its line is still
  this refusal's: `statusmsg_refusal_down(STATUSMSG_REFUSAL_COMMAND)` through that window's
  context); one call at the end of each of `window_wait_unmark()`, `window_mark_lower()`,
  `window_mark_put()`.
- `src/actions.c`: the file static `descend_busy_other_told` is gone; `descend_clear_error()`
  clears the window's own fact and takes the line down by item E's mark (it compared the status
  line's text and unset `::descend_busy_said` for the whole program); `descend_busy_say_how()`
  hands the window's fact to Tcl (`::descend_busy_other_was`) and sets it on the window.
- `src/xschem.tcl`, `descend_busy_other_say`: `xschem statusmsg -hold -refusal command $brief`;
  the whole sentence is said when this window was not told (or nothing at all is on record:
  `::descend_busy_said` absent, the reset item D's rows use). Not marked `busy`.
- What the merge copy did before (row J4 as measured): with two busy tabs the second WAS told
  its own sentence, but the first, which had never been free, was then told the whole sentence
  again, and again after a way down was entered in the second: 1, 2, 2, 3, 4 sentences for five
  presses. Now 1, 2, 2, 2, 3.
- A tab that is busy cannot be left by a switch (`switch_tab()` returns at once), so two tabs
  are busy at once only when a new tab is made while the first is busy (issue 2078's road):
  the row goes that way.

**3. A replayed session log that meets a Quit (C with D): NOTHING BUILT.** Measured, each case
in a fresh xschem on a display with its own `--logdir`, by the typed
`replay_action_log_run <file>` and by Tools > `Replay action log...` (the chooser answered with
the file); the file draws a wire and then holds `xschem exit closewindow force`
(`/home/analog/gbs15/R12/JD/p3.tcl`, `p3run.sh`, folders `p3/<case>`):

| case | what happened | the NEW session's log |
|---|---|---|
| (b) `Cancel` at `Ask Save`, typed | the wire stays, `# replay stopped at the quit line of {<file>}: Quit was not carried out, xschem stays open; the lines before it have been applied`, answer `0` | `replay_action_log_run <file>` (live), `#= 0` |
| (b) `Cancel`, the menu | the same sentence | `replay_action_log_dialog` (live) |
| (a) the Quit goes through (`No`), typed | xschem ends, status 0 | nothing after the header: neither the typed line nor the Quit's |
| (a) `No`, the menu | xschem ends | nothing after the header |
| a typed `source <file>` with an error at its end (after the wire) | the wire stays, the error is shown | `# failed: source <file>`, `#! <the error>` |

- The closing reader's reading (the typed line becomes `# failed: replay_action_log_run <file>`)
  does not hold: `replay_action_log_run` never raises (it catches the stop, says its sentence
  and answers 0), so the Command window's wrapper writes a live line with its answer. Item C's
  stop turns no live line into a comment.
- `/home/analog/g11z` (the tree before the round) for the typed `source <file>` with an error
  at its end: `# failed: source <file>` and `#! an error at the end of the file`, the wire
  drawn: the same as now (`ciw_log_outcome` has the same text in both trees). And for the typed
  replay of the same file there: xschem ended at the quit line with no question and the log
  held nothing after the header, as in (a) now.
- So: one row that pins both cases (X6 of issue 2169's suite), one Limits line in issues 2169
  and 2171, and open card JD-O1 for (a).

**4. The way down and the way up (D, E, G): nothing changed.** Read whole in the merged copy:
`hi_descend_newwin` (D's scope around `hi_descend_finish`; in the failure branch D's scope
around the teardown and its `# declined:` line, then the switch back, then E's one call
`descend_refused_field_say $b $why`; D's line before `return $ok`), `newwin_descend_failed`
(E's one call, untouched by D), `newwin_refused_first` (D's `newwin_busy_refusal` first, E's
call at the end), `descend_busy_say` (E's hold line with `-refusal busy`),
`descend_busy_other_say` (changed by this join, above), `quit_xschem` (D's hunks at its
returns), `close_schematic_entry` (E's `xschem give_up_under_way door` right above D's
`set was ...`). The order is what each receipt says. Rows `D2171-L10` and `E2174-D8` pass in
this one copy (`--logdir`). Item G's trip: row `D2172-J7`.

**5. `src/callback.c` (N2 with D): nothing changed.** Row `D2171-W6` (a display and `--logdir`)
passes in this copy, and N2's five suites pass on the display arm but for the known red
`test_rdw_window_1245` HT5 (red before my change too, the same row).

**6. Papers.** `doc/claude/TEST_LESSONS.md`: the four lessons of item D's receipt (section 3:
the bare menu entry and its wrapper, `invoke active`, the child's stand-ins; section 4:
`xschem new_schematic create` asks a script too) and two of this join (a busy tab is not left
by a switch; the readout writes after the line came down). `src/startup_quiz_bank.tcl`: no
question added; `new-tab-door-while-form-holds-typed` and `way-down-in-a-busy-window` each say
the joined rule in one more sentence, with proof legs on the join's own lines. Issues 2170,
2172, 2174 ("What it does now", Limits, Open 4 of 2172 turned into a confirm), 2169 and 2171
(one Limits line each).

## Rows added or turned, and how each was seen red

Red was read on the merge commit's own code: the sources of the join set aside (`git stash push
-- src/`), a rebuild, the suites with the new rows, then the sources back and a rebuild
(`red.<arm>.out`). `BRIEF` is issue 2172's short form.

| row | suite | before the join | now |
|---|---|---|---|
| `D2170-J1` (the reader's `a_form2` and the hand's next actions) | 2170, display | green: right already by item B's rule | green |
| `D2170-J2` (one level down, then the way up and `OK`) | 2170, display | RED: the door `{0 0 1 1 0}` (answer 0, the sentence said, the status line names OK, no tab) | `{0 1 0 0 1}` |
| `D2172-J1` (two waits; the line down when the last ends) | 2172, all arms | RED: the line after the last wait `BRIEF` | `{}` |
| `D2172-J2` (a newer line stays) | 2172, all arms | green (a fence) | green |
| `D2172-J3` (the other three causes and this one) | 2172, all arms | RED at its last value: this line after the wait `BRIEF` | `{}` |
| `D2172-J4` (two tabs, told once per window) | 2172, all arms | RED: told `{1 2 2 3 4}`; the second tab's line after its wait `BRIEF`; the first tab's after its wait `BRIEF` | `{1 2 2 2 3}`, `{}`, `{}` |
| `D2172-J5` (Shift+B's dialog closed) | 2172, display | RED: the status line still says `Not going down` | gone |
| `D2172-J6` (a newer line said while the dialog waits) | 2172, display | green (a fence) | green |
| `D2172-J7` (ASE-L's trip home in a busy window) | 2172, all arms; the log with `--logdir` | green (a fence: silent, nothing in the log) | green |
| `D2172-J9`, `D2170-J9` (nothing raised in the background) | display | green | green |
| `E2174-B6` TURNED (a cause that is none of the four; it said three) | 2174, all arms | RED with the turned text: the error named three words | names four |
| `X6` (a file that draws a wire and meets the quit line, both roads, `Cancel` and `No`) | 2169, display | green (a fence: nothing built) | green |

No row was deleted. `D2172-J4` and `D2172-J5` were each wrong once as I first wrote them (six
presses "in two tabs" were all made in one tab, because a busy tab is not left by a switch;
an empty status line was asked where the pointer's readout writes): both are lessons now.

## Join (for the items beside this copy: K, F, M, B part 2; read, not merged)

- **B part 2** (`/home/analog/g12b`, uncommitted): changes `src/property_form.tcl`
  (`slickprop::limits_line*`, `slickprop::apply_now`, `slickprop::ok`, `slickprop::cancel`) and
  two questions of the quiz bank (`form-answer-in-its-own-tab`, `propform-count-corrected-said`).
  Nothing of mine is in that file. `newwin_form_typed` reads `::slickprop::nav(home)` and calls
  `slickprop::home_away` and `slickprop::is_dirty`: if B part 2 renames one, the test follows.
  Rows `D2170-F1` to `F5`, `J1` and `J2` press the form's `OK` (`.dialog.fb.ok invoke`) and
  expect the typed name written and the form closed: they run through B part 2's
  `slickprop::ok` and `slickprop::apply_now` after its pick, and must be run again then.
- **M** (`/home/analog/g12m`, uncommitted): its hunks in `src/xinit.c` are in
  `xschem_startup_abort()`'s ground and `Tcl_AppInit()`; mine are the new `window_mark_free()`
  before `window_wait_unmark()` and one line at the end of each of `window_wait_unmark()`,
  `window_mark_lower()`, `window_mark_put()`. `src/xschem.h`: M adds one line by
  `cli_opt_tcl_command`; mine are after `statusmsg_refusal` in the context and after
  `STATUSMSG_REFUSAL_BUSY`. `src/xschem.tcl`: M's are the file dialog's procs; mine
  `descend_busy_other_say` and `newwin_form_typed`.
- **F** (`/home/analog/g12f`, `73ded143e`): `src/actions.c` in `remove_symbol()` and
  `copy_symbol()`, `src/xschem.h` in the symbol's struct and by `get_sym_type()`,
  `src/xschem.tcl` in `has_included_subcircuit` and `netlist`: no function or proc of mine.
- **K** (`/home/analog/g12k`, uncommitted): the quiz bank and `doc/claude/TEST_LESSONS.md` only.
- `doc/claude/TEST_LESSONS.md`: K, F and M each add hunks in sections 2, 3 and 4; mine are the
  LAST entries of section 3 (before `## 4.`) and of section 4 (before `## 5.`). A conflict
  there keeps both sides.
- `src/startup_quiz_bank.tcl`: no question added or moved; two `why` texts and their proofs
  (`new-tab-door-while-form-holds-typed`, `way-down-in-a-busy-window`).

## Confirm cards

- **JD-C1. The line `Not going down: another command is under way in this window` goes when
  that command has ended** (card D-O2 and Open 4 of issue 2172, built as recommended). The
  dialog closed or the wait ended: the line is gone at once, if nothing newer was said there.
  The alternative: leave it until the next line or the next way down. To take back: the three
  calls of `window_mark_free()`.
- **JD-C2. The whole sentence of issue 2172 is told once per window**, not once for the
  program: a second busy window is told its own, and the first is not told again because of
  it. The rule "again only after a way down was next entered" (Open 3 of issue 2172, still the
  user's) is kept, per window.
- **JD-C3. A door into a new tab is refused for the property form only where the form's own
  sheet is in front** (card D-C1 joined with issue 2165): one level down in the form's window,
  or with another tab in front, the door opens; the form waits and its `OK` writes once its
  sheet is in front again. The alternative: refuse whenever the form holds something typed,
  wherever its sheet is, with a sentence that names the way back instead of `OK`.
- **JD-C4. The cause word is `command`** (`xschem statusmsg -hold -refusal command <text>`,
  `xschem statusmsg -down command`): a script's word, in no sentence a user reads.

## Open cards

### JD-O1. A session that ends inside a replay leaves nothing of it in its log (older)

Measured (the table of point 3): a file given to Tools > `Replay action log...` or typed as
`replay_action_log_run <file>` whose quit line goes through ends xschem inside that line. The
wrapper of the line (the Command window, the menu) writes after its command returns, and the
Quit's own line is not written from inside a replay, so the new session's log holds neither:
a replay of THAT log does not draw what the file drew and does not end. The same before the
round (`/home/analog/g11z`: the quit line ended xschem at once, the log held nothing of it).
The Command window has this rule for one class already: a typed line that begins with `exit`
or `quit` is written before it runs (issue 0129, `ciw_exec`).
- `write-first`: where the door's Quit is about to end xschem (`replay_quit_line`, the Quit
  taken), write the line that is under way (`replay_action_log_run <file>` or
  `replay_action_log_dialog`) into the log first. A replay of that log then runs the file
  again and asks its Quit again.
- `quit-line`: write only the Quit's own line (`xschem exit closewindow force`) from inside the
  replay; the wire is then in no log.
- `leave`: a session that ends inside a replay is a rare end; the file that was replayed still
  holds everything.
Recommendation: `write-first`, in a later batch with the session log's other cards (F2, F5, F7
of item D); not built here: it is older, has more than one cure, and is not in the lines joined.

### JD-O2. Issue 2172's line after a count that code lowers by hand (LOW)

`window_release()` (the end of a walk of the hierarchy) and the `ask_unsaved` arm
(`src/scheduler.c`), the close pass's boxes (`src/xinit.c`) and the keys of
`handle_key_press()` that take their own mark off for a new tab lower the busy count
themselves, not through `window_mark_lower()`. A way down pressed while one of those holds the
window leaves its line as before the join: for the rest of its hold, then until the next move
of the mouse or the next line. Not driven: whether a hand can press a way down during each
(the boxes grab the screen; a walk that waits for a run does not).
- `route`: those places call `window_mark_lower()` (one line each; `window_release()` already
  checks that its window is alive), with a row for the walk.
- `leave`.
Recommendation: `route` for `window_release()` alone, with its row, in the second batch; the
others `leave` (a box that grabs lets no way down be pressed).

### Kept as they are (not this join's to decide)

Open 3 of issue 2172 (once per busy stretch or once until a way down is entered), item D's
cards F2, F4, F5, F7, F8, D-O1, D-O3, D-O4, and Open 1 of issue 2169.

## Look cards

### Item D's look step T5, WHOLE, with item C merged (run as typed at 1366x768, the user's form)

The session of T1 to T4 was typed first in this copy (`reh/reh_d12_tab.tcl`, output
`logs/reh_t.txt`): the door by the File menu, a click on the bench's tab, Ctrl-Tab twice, the
wire typed after Alt+F5, File > `Quit Xschem` answered `No`. Its log ends
`xschem new_schematic switch .drw`, `ciw_create`, `xschem wire 600 -300 700 -300`, `#= 0`,
`xschem exit closewindow force`. Then, in a fresh start on the same bench
(`reh/reh_jd_replay.tcl`; `logs/reh_rno.txt`, `logs/reh_rcan.txt`), the WHOLE log, its last
line included:

T5. THE REPLAY: start again on the same bench (the same start line, with `--norecent`), Alt+F5,
    type `replay_action_log_run <the session's Xschem.log>`. `Already open` is not asked. The
    tabs and the wire are made as in the session, and at the log's last line ONE box comes:
    `Ask Save` (457x164, `Yes`, `Cancel`, `No` at y 496 to 525 of 768): `Schematic
    "tb_bandgap.sch" has unsaved changes. It is the sheet of tab [3], the tab in front (the
    title bar has its number). Save changes before quitting?`
    - `No`: xschem ends, as the session ended; nothing is left beside the bench.
    - `Cancel`: xschem stays with two tabs as the session had them (`tb_bandgap.sch*` at level
      0 with the wire, in front; `bandgap.sch` one level down); the Command window reads
      `# replay stopped at the quit line of {<the log>}: Quit was not carried out, xschem stays
      open; the lines before it have been applied`, then `0`. The autosave file of the unsaved
      bench stands beside it, as for any unsaved edit.
    What item D's receipt wrote for its own copy ("a replay of that line closes the tab in
    front") is no longer true: the tab in front is not closed by force.
    The log of the replay's own session: after `Cancel` its last lines are
    `replay_action_log_run <the log>`, `#= 0`; after `No` it holds nothing of the replay
    (open card JD-O1).

### The join's own two look cards (run as typed at 1366x768, the user's form)

Method: item D's (`reh/reh2.sh`: the user's start line with `--norecent`, a copy of their
settings in a home of the run, a scratch copy of the bench folder `tb_bandgap`, a private
Xvfb under openbox); script `reh/reh_jd_look.tcl`, output `logs/reh_look.txt`. In the user's
saved window (1307x1040) the status line lies under the screen's edge at 768 and at 1080:
its text was read from the label; the Command window (Alt+F5) shows the whole sentences.

**JD-L1. The line `Not going down: another command is under way` goes when the dialog is
closed** (issues 2172 and 2174; replaces step 8e of item D's steps).
1. Click the block `x1`. Shift+B: `Text input` waits (a small dialog at the top of the screen).
2. Edit > `Push schematic`: the form `Descend into x1` comes over it (912x206, `OK` at y 653
   to 682 of 768), target `current`; `OK`: not entered; the status line reads `Not going down:
   another command is under way in this window. Close its dialog or let it end, then go down
   again.`; the Command window's last line `# declined: xschem descend`.
3. `Cancel` in `Text input`: the status line reads the pointer's readout at once (`mouse =
   ... - selected: 0 path: .`), with no move of the mouse: the refusal is gone. Before the
   join it stood there until the hold ended and the mouse moved.

**JD-L2. With the property form holding a typed letter, the door one level down opens, and
the form's `OK` writes after the way up** (issues 2170 and 2165).
1. Click the block `x1`, the key `q`: `Edit Properties` (539x299; `OK`, `Apply`, `Cancel` at
   y 626 to 667 of 768). Type the letter `q` (the name stands selected: the field reads `q`).
2. Click the block once more (the keyboard is on the sheet; the form still holds `q`), the
   key `e`: the form `Descend into x1`, target `current`, `OK`: the title reads `bandgap.sch
   (read-only)`, one level down; `Edit Properties` is still up with `q`.
3. With nothing selected, File > `Open selected schematic in new window`, `OK` at `Already
   open` (365x442, its buttons at y 727 to 755 of 768): a second tab `bandgap.sch`, in front.
   No sentence about the form; the form still holds `q`. Before the join this press was
   refused with `Press OK or Cancel in the Edit Properties form first (Open in new window)`.
   (The tab row then shows two tabs named `bandgap.sch`: the first is the bench's window one
   level down. Item G's finding F7, older.)
4. Click the first tab, then Ctrl-e with the pointer on the sheet: the title reads
   `tb_bandgap.sch`. `OK` in `Edit Properties`: the form closes, the block is named `q`, the
   title reads `tb_bandgap.sch*`.

## What I ran (one process tree at a time; each start `sh /home/analog/gbs15/R12/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, `env -u DISPLAY AUDIT_DISPLAY=private SUITE_TIMEOUT=400 tests/headless/run_suites.sh [--nogui|--logdir] <suite>`)

Builds: `make -C src` three times after the first change (the join's sources; the merge
commit's sources again for the red pass; the join's sources back): rc 0 each, the same five
warnings as the base (`make.log`, `make_before.log`).

**Before any change** (`before.<arm>.out`), the sixteen suites of the section (the picks of D,
E, C, G and B part 1, then `test_replay_door_1619`, `test_cadence_window_hop_log`,
`test_multi_window`): `--nogui` 14 PASS, `test_cadence_window_hop_log` SKIP (no Tk),
`test_multi_window` NORESULT (known, without a display); the display 16 PASS; `--logdir` 16
PASS. No red of the merge.

**After** (`after.<arm>.out`): the same verdicts on the three arms. The counts that moved, and
no other: `test_way_down_busy_other_reason_2172` 13 to 18 (`--nogui`), 19 to 27 (display), 24
to 32 (`--logdir`); `test_door_refuses_while_form_holds_typed_2170` 13 to 16 (display), 17 to
20 (`--logdir`); `test_replayed_quit_line_asks_2169` 31 to 32 (display and `--logdir`).
`test_new_tab_door_writes_its_line_2171` with `--logdir`: 44 checks, no row skipped (L10 and W6
among them); `test_refusal_line_comes_down_2174`: 22 on each arm (D8 and the turned B6).

**N2's five suites on the display arm** (`n2before.display.out`, `n2after.display.out`):
`test_action_pos_2162` 97, `test_calc_pick` 177, `test_dblclick_connected_grow` 189,
`test_rdw_keys_1245` 107 PASS; `test_rdw_window_1245` FAIL, row HT5 alone (273 passed): the
known older red, the same before my change.

**The fences** (`fences.<arm>.out`, `quiz2.<arm>.out`): `test_issue_stamp` 102 and
`test_home_isolation` 123 PASS on `--nogui` and on the display. `test_startup_quiz` was RED
once, by my own text (row A9: the explanation of `new-tab-door-while-form-holds-typed` was 487
characters, the budget is 420); shortened, then PASS: 669 checks (`--nogui`), 754 (display).

**Beside the section's list** (`family.<arm>.out`, the busy-window family, `--nogui` and
display): `test_descend_command_says_why_when_busy_2111`,
`test_door_refuses_while_another_command_waits_2110`, `test_key_mark_own_window_2078`,
`test_open_asks_already_open_once_2109`, `test_wait_marks_same_window_1963`,
`test_way_down_of_a_tab_that_only_carried_2097`: PASS on both arms.

`tclsh /home/analog/gbs15/R12/check_lists.tcl /home/analog/g12jd`: `hcases: 469`, `dcases:
433`, no entry twice, `quiz: complete=1 questions=472`. `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`. No suite was added, so no list changed.

COMMON point 76: `/usr/bin/grep -rl` under `doc/claude/issues` for the two sentences of the
join (`another command is under way`, `Press OK or Cancel in the Edit Properties form first`)
finds issues 2170 and 2172 alone; `bash tests/headless/owed.sh show` (read only) holds no
entry on either question. Open 4 of issue 2172 was this round's own card (D-O2), ruled to the
join with the recommendation `take down`: built, and it is confirm card JD-C1.

## What I did not reach

- The third way the form's sheet can be away (another FILE loaded in place in the form's own
  window and level) has no row; it is the same one condition (`slickprop::home_away`).
- The look cards were typed off screen at 1366x768 only, not at 1920x1080, and not on the
  user's own screen. JD-L1's step 3 reads the status line from its label: in the user's saved
  window that line is under the screen's edge.
- A way down pressed during a walk of the hierarchy or during one of the boxes of open card
  JD-O2 was not driven.
- The whole regression was not run (the join runs its suites; the driver gates the picks).
- Item D's look steps 0 to 11 were not typed again whole; step 8e is replaced by JD-L1.
- The items beside this copy (K, F, M, B part 2) were read by their hunks only; rows
  `D2170-F*` and `J*` must be run again after B part 2's pick (its `slickprop::ok`).

## About my own runs

- Guard waits: none (the load stayed under 14).
- Two probes of mine were wrong before they were right, with no cost but a rerun: the first
  `p3.tcl` ended at once (a session started with `-q` ends when its script ends: a `vwait` was
  missing), and its case pattern `src_err` did not match the tag `z_src_err`, so the first run
  on `/home/analog/g11z` typed an empty line (seen by `wires 1 -> 1` and no echo of the line).
- `/home/analog/g11z` was used read-only for two runs of `p3.tcl` (its launcher, a throwaway
  home, the bench and the log folder in my own folder); `git status --short` there is empty
  before and after. Nothing was run or written in `/home/analog/g12t` or in an item's copy.
- The rehearsals copy the settings folder `/home/analog/gbs15/R8/reh/a/home0` into
  `/home/analog/gbs15/R12/JD/reh/home.<tag>` (one per run) and the bench folder into
  `reh/bench.<tag>`; `git status --short sky130A` in my copy stayed empty.
- No `kill`, no signal. No run stood at a box or reached its `timeout`.
