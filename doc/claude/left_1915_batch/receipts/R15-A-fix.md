# R15-A: the session log, a thing put down replays with the session's selection (issue 2303)

One receipt for the whole item (three parts, one copy). Copy `/home/analog/g15a`, a linked
worktree at `ee873322f`. The code before: `/home/analog/g15base` at the same commit, built,
read only (every "Before" below is its binary, started as `XSCHEM=/home/analog/g15base/src/xschem`
on this copy's suite and probe files, or this copy's binary before its first `make`). Nothing is
committed. Probes, logs and the chain in the user's form: `/home/analog/gbs15/R15/A/`.

# Part 1: the word at the put-down

Builder's receipt, written 15 December 2026. Card `look-a-placement-begun-by-a-key-replays-with-another-selection`
(D427, `build`): the user answered OK on the page's card on 14 December.

**C functions changed or added** (no Tcl proc of the product is changed):

| name | file | what changed |
|---|---|---|
| `PUT_DOWN_SELECTS` | `src/xschem.h` | NEW macro, the word `"selected"`, after the prototype of `hand_start_in_log()` |
| `log_placed_instance()` | `src/callback.c` | the line it writes has a ninth word, `PUT_DOWN_SELECTS` (`av[8]`, `log_action_argv(9, av)`); its comment |
| `end_move_copy_logged()` | `src/callback.c` | the symbol pin's line has a ninth word (`av[8]`, `log_action_argv(9, av)`), the text's line an eleventh (`av[10]`, `log_action_argv(11, av)`); nothing else of the function |
| `put_down_selects()` | `src/scheduler.c` | NEW, static, after `scheduler_readonly_reject()`: 1 when the word is `PUT_DOWN_SELECTS` and nothing is in hand or being drawn (`!(ui_state & ~SELECTION)`); it then lets the selection go (`unselect_all(1)`) |
| `put_down_selected()` | `src/scheduler.c` | NEW, static, beside it: ends the temporary drawing and rebuilds the selection's list |
| `xschem()`, arm `instance` (`xschem_cmds_i()`) | `src/scheduler.c` | `argc==9` with the word in `argv[8]` places as `argc==8` does and then selects the instance made (`xctx->instances - 1`); `argc==9` with anything else is read as before; the arm's doc comment |
| `xschem()`, arm `text` (`xschem_cmds_t()`) | `src/scheduler.c` | after `set_modify(1)`: with the word in `argv[10]` the text made is selected |
| `xschem()`, arm `add_symbol_pin` (`xschem_cmds_a()`) | `src/scheduler.c` | in the coordinate form, after `set_modify(1)`: with the word in `argv[8]` the pin and its name view are selected; the arm's doc comment |

**Other files of the product and the tests:**

| file | what |
|---|---|
| `tests/headless/test_put_down_selects_2303.tcl` | NEW, the issue's suite |
| `tests/run_regression.tcl` | one line in each list, before `test_no_untitled_litter` |
| `src/startup_quiz_bank.tcl` | one question, `put-down-line-selects-what-it-made` |
| `doc/claude/issues/2303-a-thing-put-down-replays-with-the-sessions-selection.md` | NEW |
| `tests/headless/test_text_after_stretch_key_twice_2262.tcl` | row L: the text's line it quotes whole (in the title and in the `lsearch -exact`) has the word |
| `tests/headless/test_log_ends_as_session_2241.tcl` | rows RD2244-T1 to T3 compare the selection too (`same`, were `same_but_sel`); row RD2244-T5 pinned "the replay has the text NOT selected" and now holds that it IS; the comment over the group. The proc `same_but_sel` stays defined and has no caller left |
| `tests/headless/test_sympin_drop_log.tcl` | rows T1 to T3 pinned a line of 8 words; they ask for 9 with `selected` the last; one header comment line |
| `doc/claude/issues/2244-*.md` | two Limits and its Open item 1 carry a note "cured by issue 2303"; its stamp says `open=0` (`tree=` and the date kept, as issue 2205's precedent) |
| `doc/claude/TEST_LESSONS.md` | one bullet at the end of §5: a cure turns the row that PINNED the fault; grep the suites for the cured sentence before the family runs; a pixel probe places its thing inside the view |

`NUMBERING.md` is not edited.

## What the user saw, and why

Click V1, press `t`, put the text down, press Delete: the session deletes the text and keeps
V1; Tools > `Replay action log...` on that session's log deleted V1 and kept the text.

Two causes, one for each half of the gesture (the look `/home/analog/gbs15/driver/look14_LC.md`, F3):
- **The start.** A placement begun by its KEY lets the selection go (`unselect_all(1)` in
  `placed_alone()`, `place_symbol()`, the `place_text` arm, the `-place` arms, `merge_file()`)
  and writes no line for it. Not touched by this part.
- **The put-down.** `end_move_copy_logged()` (`src/callback.c`) writes the put-down at three
  places (`log_placed_instance()`, the symbol pin's line, the text's line). Given again,
  those commands made the thing and touched no selection. The paste's line (`xschem paste
  <dx> <dy>`, `merge_file()`) lets the selection go and selects what it placed: that is the
  model.

## "Today", measured first on the code before (point 24)

All on `/home/analog/g15base`'s code (this copy's binary before its first `make`, and
`XSCHEM=/home/analog/g15base/src/xschem` afterwards), with the new suite's rows:

- The card's `Today` holds: every keyed and every typed placement of the five kinds replays
  with another selection than the session (the 34 rows W red, in the user's settings and
  with the stock keys; the old lines and where each replay ended are in `logs/old-logdir.out`
  and `logs/base3-logdir.out`, lines `FAIL-why: A2303-W`). The `m` key with a click after the
  replay moved V1 where the session moved the thing put down: a difference of the SHEET, not
  only of the selection (the look had pressed Delete only).
- The number of lines the log gains is as the look counted: 1 for a keyed put-down, 3 for a
  typed start (start, `xschem abort_operation 1`, the put-down), one more with a click
  before. The rows pin these figures on both binaries, so "no line more than before" is
  measured, not assumed.
- **What an xschem of before reads in a put-down's line with one word more** (rows S1, S5,
  S9, F1, F3, F5 on the old binary; probe `probes/pb_older.tcl`, `logs/older-base.out` and
  `logs/older-new.out`):

  | the line, by hand | on the build of before | on this copy |
  |---|---|---|
  | `xschem instance devices/res.sym 120 60 0 0 {name=R77 value=1k} selected` | answers 1, the device is made (read as the form for many instances, number 0), one undo step (`u` takes it away), V1 stays selected; the command paints nothing (0 pixels of the window changed; a redraw after it changes 1602) | the device is made and painted, R77 alone is selected |
  | the same line through the replay door's runner | clean; the device is made, V1 stays selected; the door redraws at its end (1602 pixels changed by the replay, 0 by a redraw after it) | clean; R77 alone selected |
  | `xschem text 120 60 0 0 word2303 {} 0.4 1 selected` | the word is not read: the text is made and painted, V1 stays selected | the text is made, it alone is selected |
  | `xschem add_symbol_pin 100 100 P9 in 0 1 selected` | the word is not read: the pin is made, the object selected before stays selected (row S9 on that build) | the pin and its name are selected |

  So a log with the word, given to an older xschem, replays exactly as a log of before does
  there (the thing made, the selection untouched), and nothing is lost; the one difference is
  that a symbol's line typed BY HAND there paints at the next redraw. This is the issue's
  Limit, as measured.

## What changed

The three writers end their line with the word `selected` (`PUT_DOWN_SELECTS`, `src/xschem.h`).
The three arms read it: the thing is made exactly as before, THEN `put_down_selects()` lets
the selection go and the arm selects what it made (`select_element()` on the last instance;
`select_text()` on the last text; `select_box()` on the pin's rectangle and `select_text()`
on its name view), then `put_down_selected()` rebuilds the selection's list. Not through
`place_symbol()`'s own "selected" flag (the brief: since issue 2262 it also means "taken in
hand").

The log holds no line more; the Command window shows the same lines, each put-down's one
word longer. A line without the word, a number in the word's place (`xschem instance ...
<prop> <n>`) and another word after `xschem text ...` are read as before.

No other writer of these three lines exists: `src/*.c` and `src/*.tcl` searched for a
`log_action` call or a Tcl writer that spells `xschem instance`, `xschem text` or
`xschem add_symbol_pin` (the hits are `xschem select instance ...` lines, the comment line
`# place symbol (instance not cleanly recordable)` and `xschem create_instance`).

## Every choice built that the card does not spell out (point 115)

| what was asked | what I built | the other option |
|---|---|---|
| the spelling of the "one more word" | `selected`, as the LAST word of each of the three lines | another spelling; it must not begin with a digit other than 0 (an older xschem reads the ninth word of `xschem instance` with `atoi`: a nonzero number there means "not the first call" and makes no undo step) |
| the line given with something in hand or being drawn (a typed line, a script; no replay has it) | the thing is made and the selection is left as it is (`ui_state & ~SELECTION`, the test `xschem pick_band start` uses) | give up what is in hand first, as `merge_file()` does for a paste: a second behaviour for a typed line. Without any test, `unselect_all()` takes every bit of `ui_state` down and a copy in hand stays on the sheet with no put-down (measured with the test taken out: rows S7 and S8 red, `logs/noguard-gui.out`) |
| the word in the place of the number `n` of `xschem instance ... <prop> <n>` | read as "placed as with `<prop>` alone, drawn, one undo step", then the selecting | a tenth word after a number: an older xschem then places NOTHING (it knows 7, 8 and 9 words only), so the ninth place it is |
| the status line while a line with the word is read | the selects are quiet (`fast` 1: no "selected element" text into the status line or the info window at every replayed put-down) | the texts a click writes |
| the pin's line | the pin's rectangle AND its name view are selected, as the session's put-down leaves them | the rectangle alone |
| a symbol's line that places nothing (row S11: on a symbol sheet the command answers 0 and makes no device, as before) | the selection is left as it is | let it go anyway |

## Rows, and how each was seen red

Suite `tests/headless/test_put_down_selects_2303.tcl`, in both lists before
`test_no_untitled_litter`. Point 122: the rows were run on this copy's binary BEFORE the
first `make` (`logs/old-logdir.out`, 22 of the then 32 red), and the final rows again on
`/home/analog/g15base`'s binary (`logs/base3-logdir.out`, `logs/base3-nogui.out`):

| rows | on the build of before | on this copy |
|---|---|---|
| S1, S4, S5, S9 (the three commands with the word) | RED: the selection of before stays (S1 `{{inst V1}}`, S5 `{{inst RD} {inst V1}}`, S9 `{{rect 5 A}}`), and the Delete key then takes V1, V1 and RD, pin A | green |
| S2, S3, S6, S10 (without the word, a number, another word) | green: these say what STAYS | green |
| S7, S8 (something in hand) | green there (that build selects nothing) | green; RED with the one test `ui_state & ~SELECTION` taken out of `put_down_selects()` and the copy rebuilt (`logs/noguard-gui.out`: S7 the copy in hand stayed for good, 14 devices after Escape for 13; S8 the first text stayed) |
| S11 (on a symbol sheet the symbol's line with the word: refused as before, answers 0) | green there | green: no device made, pin A stays selected |
| F1, F3, F5 (lines by hand with the word, a fresh xschem) | RED: the object selected before is selected at the end, the Delete key takes it | green |
| F2, F4, F6 (lines of before the word) | green: a log of before replays as it did | green, with the same end |
| W-user-* and W-stock-* (32 rows: 8 kinds, an object clicked first or nothing selected, two profiles) | RED, all 32: no word on the line, and the replay here and in the fresh xschem end with another selection | green |
| W-user-label-on-wire-sel, -nosel | RED | green |
| E1, E2 (the fixture's) | green | green |

In figures: with the session log 41 red and 12 green on the build of before, 53 green on this
copy; without it (`--nogui`, the display) 7 red and 12 green on the build of before, 19 green
on this copy (the 34 rows W are one `skip:` line there: they need the log).

## What is built

The word at the put-down, whole, at the three writers and the three arms the brief names:

| door | writer | reader | rows |
|---|---|---|---|
| a text put down (the key `t`; `xschem place_text` typed) | the text's line of `end_move_copy_logged()` | arm `text` | S5, S6, S8, F3, F4, W-*-text-key-*, W-*-text-typed-* |
| a symbol, a net label, a schematic pin put down (Shift-I; the net label key; `xschem place_symbol`, `xschem add_sch_pin -place` typed) | `log_placed_instance()` | arm `instance` | S1 to S4, S7, S11, F1, F2, W-*-symbol-*, W-*-label-key-*, W-*-schpin-typed-*, W-user-label-on-wire-* |
| a symbol pin put down, on a symbol sheet (`xschem add_symbol_pin -place`, typed and called) | the symbol pin's line of `end_move_copy_logged()` | arm `add_symbol_pin` | S9, S10, F5, F6, W-*-sympin-* |

One tip-of-the-day question (`put-down-line-selects-what-it-made`, topic `{Session log:
selections}`, a false statement: the replay no longer deletes V1). The issue file, with
`tree=ee873322f` (the commit this copy was cut from; `git -C /home/analog/dev/xschem-claude
merge-base --is-ancestor ee873322f fluid-editing` answers 0), claim `partial` while parts 2
and 3 are not built.

NOT built, by the brief: the give-up's line (part 2), the roads not driven (part 3).

## Decisions that are the user's

No open card: nothing was left unbuilt for a choice. Confirm cards (a choice I had to make
to build at all; each is a row of the table "Every choice built" above), built on the
driver's recommendation, under the user's standing delegation, open for the user on the
decisions page:

1. **The word is `selected`**, the last word of each of the three lines.
2. **With something in hand or being drawn, the line with the word makes its thing and
   leaves the selection as it is.** No replay meets it; a typed line or a script can.

Searched before building (point 76): `doc/claude/issues` for the marks `THE RULING IS STILL
THE USER'S` and `leave` .. `for me` together with "put down", "placement", "session log",
"replay" (ten files, none on this question); `tests/headless/owed.sh show` (read only: the
entries on the session log are 1619's menu wording and where a replay runs, and the rule
entries of issues 2098 to 2168; none covers a put-down's selection). Issue 1620's open
points 1, 3 and 4 are the user's: no line is added for a deselect, and the C function
`unselect_all()` writes none.

## In the user's form

`user/run_user.sh` (the look's method): the user's start line `./sky130A/run.sh <sheet>`
from this copy's root on a scratch copy of ONE sheet (`tb_bandgap.sch`, copied to
`user/sheet/tb_scratch_2303.sch`; the tree's sheet is not touched), a copy of the user's
settings (`/home/analog/gbs15/R9/C/reh/home0/.xschem` copied into `user/home`; `~/.xschem`
neither read nor written), a private Xvfb with openbox at 1920x1080, `TMPDIR=/home/analog/t15/a`.
Presses, releases, motions and keys are generated (`xschem callback`), each key with the
pointer's place.

- **The session** (`user/logs/session.txt`): V1 clicked; `t`; the REAL text form came up
  (`Enter text`), `note 2303` was put into its text field and its `OK` invoked; the text put
  down at 770 -290. The log gained `xschem select_at 240 -290 -pick 20.26675057` and `xschem
  text 770 -290 0 0 {note 2303} {} 0.4 1 selected`. The text alone is selected; the Delete
  key takes the text, V1 stays.
- **A fresh xschem** (`user/logs/replay.txt`): the menu entry Tools > `Replay action log...`
  invoked (the file chooser alone answered by a stand-in for `tk_getOpenFile`) on those two
  lines: the door answers 1, the text alone is selected; the Delete key takes the text, V1
  stays. As the session.
- **Before** (`user/logs/replay_base.txt`): the build of before (`USTART=user/start_base.sh`:
  the same start line from `/home/analog/g15base`), given the two lines as that build writes
  them: V1 selected after the replay; the Delete key takes V1 (25 devices of 26) and the
  text stays.

## The states beside the item, tried (points 10, 32, 63)

`probes/pc_states.tcl`, `logs/states-new.out` (this copy; a session, the replay here and in
a fresh xschem, then `m` with a click, the Delete key, `u`, `u`, `U`): the undo in memory
(a text, a symbol): SAME at every step; the undo switched off (`xschem set no_undo 1`): SAME
at every step; one level down (x1 clicked, `xschem descend` typed, inside R1 clicked, `t`,
the text put down, the Delete key, `u`, `u`, `U`): SAME at every step. Something in hand:
rows S7, S8. A symbol sheet: rows S9 to S11, F5, F6. Both profiles: rows W. A net label on a
wire that is cut there: rows W-user-label-on-wire. NOT tried: a second tab or window, a
read-only sheet (read: the refusal comes first), a sheet of a read-only library, ASE-L
windows (nothing of this part reads a window or a setting but `ui_state` of the current one).

## What changed that nobody asked for (point 2)

Measured against the build of before with the same rows: nothing but the word and its
reading. The lines' other words, their number, what the three commands answer, the undo
steps (rows S4, W: `u`, `u`, `U`), the `*`, what is drawn, are as before; the selects of a
line with the word write no text into the status line (a choice named above). One thing a
user of the forms CAN meet is F1 below: it is made by this part and closed by the second.

## Gaps I know of

- **The give-up's line is not built** (the second part): a placement begun by its key and
  given up has no line. See F1: until it is built, the word alone makes three roads of two
  forms end with another selection than the session where they ended alike before.
- **Not driven in the user's form, door by door** (point 121):
  - the key `q` after a put-down (the form answered OK): not driven; the rows compare WHICH
    object is selected (by its name or its words) and drive `m`, the Delete key, `u`, `u`, `U`;
  - the context menu's entries, the Insert key, the Add Pin and Add Wire Label forms: the
    third part's; of these I measured two forms by script only (`probes/pa_roads.tcl`: the
    forms' `<ButtonRelease>` hooks are Tk bindings that a generated `xschem callback` does
    not fire, so the probe calls the hook's proc itself);
  - a symbol pin: its start is the command `xschem add_symbol_pin -place` (typed in the
    Command window, and called as the Add Pin form calls it), not the form;
  - Tools > `Replay action log...`: the rows give the lines to the door's runner
    (`replay_action_log_run`); in the user's form the menu entry itself was invoked, with
    the file chooser answered by a stand-in (`tk_getOpenFile`);
  - a read-only sheet: read in the code only (the refusal comes before anything of mine).
- **No row asks an xschem of before for the new line**: the suite cannot name another build.
  It is measured by hand (`logs/older-base.out`) and written into the issue's Limits.
- **`tests/headless/test_action_replay.sh` is read, not run.** It is not registered and is a
  shell suite: `run_suites.sh` takes `.tcl` suites only, and my two start lines are the only
  ones I may use. It drops a symbol, sources the log and compares a state file and the saved
  sheet; read: its state file holds the zoom and the objects, not the selection, and its
  `grep` for the symbol's line is a prefix. The unregistered `test_perform_action_*.tcl`,
  `test_action_log_libmgr.tcl`, `test_shape_setprop_log.tcl` and
  `test_cadence_window_hop_log.tcl` call `xschem instance` or `xschem text` in the forms
  without the word (read as before) and pin no put-down's line: read, not run.
- **`doc/claude/TEST_LESSONS.md` was not read whole** (3662 lines): its outline and the
  bullets on the session log and the replay were read, then the lesson of this part added.
- **1366x768**: nothing of this part puts up a box, a form or a sentence; not measured.
- `doc/xschem_man/developer_info.html` still shows the two commands' old synopsis: the page
  is not kept in step with the command comments (it lacks every command of the last
  months), so it is left as it is.

## Findings

### F1 HIGH if the word lands without the give-up's line: three roads of two forms replay worse than before

Made by this part; closed only by the second part. Probe `probes/pa_roads.tcl`, this copy
(`logs/roads-new.out`) against the build of before (`logs/roads-old.out`), six roads, each:
the session, the replay in a fresh xschem (one with no display: `pl_fresh` starts it
`--nogui`), then the Delete key in both.

The two forms re-arm a placement after every drop (`ciform::after_drop` for the instance
form of the key `i`, i.e. `xschem create_instance`; `addpin::after_drop` while a name is
still queued). The re-armed start lets the selection go and writes no line; the user's
Escape gives the new thing up and writes no line. So the session ends with NOTHING selected,
and the log's last line is the last put-down.

| road | before | this copy |
|---|---|---|
| instance form, nothing selected, one drop, Escape | SAME | **DIFFERS**: the replay ends with x2 selected; Delete takes x2 in the replay only |
| instance form, nothing selected, two drops, Escape | SAME | **DIFFERS**: x3 selected; Delete takes x3 in the replay only |
| Add Pin form, nothing selected, one drop, Escape with a name still queued | SAME | **DIFFERS**: p1 selected; Delete takes p1 in the replay only |
| instance form, V1 clicked first, one drop, Escape | DIFFERS (V1 selected; Delete takes V1) | DIFFERS (x2 selected; Delete takes x2) |
| Add Pin form, V1 clicked first, one drop, Escape | DIFFERS (V1; Delete takes V1) | DIFFERS (p1; Delete takes p1) |
| Add Pin form, the queue runs out (two drops, no Escape) | DIFFERS (nothing selected, session has p2) | **SAME** |

The same in an xschem WITH a display that did not write the log (`probes/pd_iform_display.tcl`,
`logs/iformdisp-new.out`, this copy; the session of the instance form's roads ends with
nothing selected): the two lines with the word end with x2 selected and the Delete key takes
x2; the two lines as the build of before writes them end with nothing selected, as the
session. With V1 clicked first: x2 with the word, V1 without it.

With the give-up's line (a line that lets the selection go, written when a placement begun
without a log line of its own is given up) all six should read SAME, since the session's
last act is that give-up: expected from the code, NOT measured (the line is not built). So
parts 1 and 2 land together or not at all, and the second part's rows must hold
the re-armed placement of both forms, not only a key followed by Escape. The issue's Limits
say this in the user's words.

### F2 MEDIUM, older, both builds: a log holding `xschem create_instance` replayed in the xschem that wrote it leaves a symbol on the pointer

Same probe, the lines "replay here" of the three instance-form roads, alike on both builds:
`xschem create_instance` given again re-opens the instance form, and the form takes the
symbol it remembers in hand; the replay ends with a symbol on the pointer (`ui_state` 8224,
one device more than the session), and the put-downs' lines make their symbols beside it
(with something in hand they select nothing, on both builds). The probe's fresh xschem has
no display (`pl_fresh` starts it `--nogui`), so no form opens there and it ends with nothing
in hand. A fresh xschem WITH a display (`probes/pd_iform_display.tcl`, `logs/iformdisp-new.out`: the lines given to an xschem that did not write them) opens the instance form and leaves it OPEN at the replay's end, with nothing in hand (the form remembers no symbol there). Not made by this item and not in its three parts as briefed (the
start's line, not the put-down's). Written into the issue's Limits.

## What the driver must decide

1. **F1**: parts 1 and 2 land together; the second builder is told to make the six roads of
   `probes/pa_roads.tcl` read SAME and to hold the two forms' re-armed placement in rows.
2. **F2**: a card, the third part, or left as a Limit (it is in the issue as one).
3. **Two confirm cards for the page** (the word `selected`; with something in hand the
   selection is left): the texts are the first two rows of "Every choice built".
4. **Rows of other items turned** (`test_log_ends_as_session_2241` RD2244-T1 to T3 and T5,
   `test_text_after_stretch_key_twice_2262` L, `test_sympin_drop_log` T1 to T3) and issue
   2244's stamp set to `open=0` with its notes: the reason for each is in "Join".
5. **`tests/headless/test_action_replay.sh`** (not registered): read, not run by me; one run
   of it by the driver on the display arm would close that gap.

## Join

- `src/scheduler.c`: nobody else changes it in this half. `src/callback.c`:
  `end_move_copy_logged()` and `log_placed_instance()` are this item's alone; parts 2 and 3
  build in the same copy on top of this.
- `tests/run_regression.tcl`: one line `"headless/test_put_down_selects_2303" \` in each
  list, before `"headless/test_no_untitled_litter"]`. `tclsh
  /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15a` after this part: both lists well
  formed, no entry twice, the quiz bank complete.
- `src/startup_quiz_bank.tcl`: one question, id `put-down-line-selects-what-it-made`, topic
  `{Session log: selections}` (the fourth of at most six), after `own-deselect-line-file-only`.
  Its proof quotes three pieces that are this item's alone: the `#define` in `src/xschem.h`,
  `av[10] = PUT_DOWN_SELECTS;` in `src/callback.c`, `put_down_selects(argv[10])` in
  `src/scheduler.c`.
- **Suites of other items turned with their reason** (point 68): each pinned the fault this
  part cures or the line's old length. Row L of `test_text_after_stretch_key_twice_2262.tcl`
  quotes the text's line whole. Rows RD2244-T1 to T3 of `test_log_ends_as_session_2241.tcl`
  compared everything BUT the selection because the selection differed; T5 pinned "the
  replay has the text NOT selected". Rows T1 to T3 of `test_sympin_drop_log.tcl` asked for a
  line of exactly 8 words (seen red in the family on the display and with the log, then
  turned). `doc/claude/issues/2244-*.md`: two Limits and its Open item 1 carry a note "cured
  by issue 2303", its stamp says `open=0`.
- **For the other tree** (point 91): the rule sits in two places a port can call: any writer
  of a put-down's line ends its argument list with `PUT_DOWN_SELECTS`; the three arms call
  `put_down_selects(<the word>)` AFTER the thing is made and `put_down_selected()` after
  their own select calls. Where that tree has a put-down writer of its own, it needs the
  word too, or its lines replay as before the word (which is safe: nothing breaks). Where
  that tree has suites of its own that pin a put-down's line whole or count its words, they
  turn as the three above did: grep them for `xschem instance `, `xschem text ` and
  `add_symbol_pin ` before its whole run.
- **For parts 2 and 3**: the suite's letters S, F and W are taken (E is the fixture's).
  `probes/pa_roads.tcl` is the probe of F1 and F2: after the give-up's line is built its six
  roads should read `SAME` in the fresh xschem. The suite carries its own state reader
  (`ST2303`: devices, wires, texts, pins, the selection by identity, what is in hand) into
  the fresh xschem through the settings string; a later part can reuse it.

## What I ran

Every start through `/home/analog/gbs15/R15/A/run.sh` (the guard, `nice -n 15 ionice -c 3`,
`env -u DISPLAY AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t15/a`, the launchers'
timeouts), one at a time. The full regression was not run (the driver's).

- **Builds**: `make -C src`, serial, three times (the first build; the copy with the one
  test taken out of `put_down_selects()`; the test put back), each rc 0. Warnings: 5, the
  build of before has the same 5; none in `callback.c` or `scheduler.c`.
- **The issue's suite**, final rows: `--nogui` PASS 19 checks, the display PASS 19, `--logdir`
  PASS 53. One `skip:` line on the two arms without the log (the 34 rows W). On the build of
  before: `--logdir` 41 FAILED (12 passed), `--nogui` 7 FAILED (12 passed).
- **The family** (`logs/family1.txt`; `listA.txt`, 53 suites, on three arms; `listB.txt`, 47
  more that read the log, with the log; 206 runs): `--nogui` 48 PASS and 5 SKIP
  (`test_drag_keeps_selection`, `test_gesture_end_log`, `test_paste_at_log`,
  `test_rotmove_drop_log`, `test_sympin_drop_log`: they need X or Tk); the display 51 PASS,
  1 SKIP (`test_placement_wire_gate` needs `--nogui`), 1 FAIL; `--logdir` 98 PASS, 1 SKIP
  (the same), 1 FAIL. The one FAIL on both is `test_sympin_drop_log`, rows T1 to T3 (above):
  turned, run again: the display PASS, `--logdir` PASS. No TIMEOUT, no NORESULT. The family
  holds the seven suites the brief names, `test_selflog_grep_guard` (392, 392 and 396
  checks), `test_text_after_stretch_key_twice_2262` (17, 17, 20), `test_add_wire_label`,
  `test_gesture_end_log`, `test_paste_at_log`, `test_rotmove_drop_log`. It prints 110
  `skip:` lines, every one a suite's own (an arm without a display or without the log); the
  names are in `logs/family1.txt`.
- **The fences**, first pass (`logs/fences1.txt`), `--nogui` and the display, all PASS:
  `test_issue_stamp` 102 and 102, `test_home_isolation` 123 and 123, `test_startup_quiz` 794
  and 879, `test_ase_saved_results_1705` 85 and 98, `test_registered_banner_1626` 10 and 10,
  `test_ase_simchoice_1395` 31 and 31, `test_fluid_capture_1817`, `test_no_untitled_litter`
  30 and 31.
- **The last pass**, after the last edit of a file (`logs/fences2.txt`): 30 runs, 05:28:48 to 05:35:22
  (`LAST-END`), 29 PASS and 1 SKIP, no FAIL, no TIMEOUT, no NORESULT. On `--nogui`, the
  display and `--logdir`: the issue's suite 19, 19 and 53 checks;
  `test_text_after_stretch_key_twice_2262` 17, 17 and 20; `test_log_ends_as_session_2241`
  10, 10 and 73; `test_sympin_drop_log` SKIP (no Tk), PASS and PASS. On `--nogui` and the
  display: `test_issue_stamp` 102 and 102, `test_home_isolation` 123 and 123,
  `test_startup_quiz` 794 and 879, `test_ase_saved_results_1705` 85 and 98,
  `test_registered_banner_1626` 10 and 10, `test_ase_simchoice_1395` 31 and 31,
  `test_fluid_capture_1817` PASS and PASS, `test_selflog_grep_guard` 392 and 392,
  `test_no_untitled_litter` 30 and 31. The whole family was NOT run again after the last
  edits (a comment line of the suite's head, one paragraph of the issue file, the bullet in
  `TEST_LESSONS.md`, this receipt): no C file, no row and no Tcl of the product changed
  after `logs/family1.txt`, except the rows of `test_sympin_drop_log` and
  `test_log_ends_as_session_2241` that this pass ran. After one more sentence in the issue's
  Limits (05:37): `tclsh tests/headless/issue_stamp.tcl` `ok (0 problems)` and
  `test_issue_stamp` again, 102 and 102.
- **By hand**: `tclsh tests/headless/issue_stamp.tcl` answers `ISSUE-STAMP: ok (0 problems)`
  after every edit of an issue file; `info complete` of the quiz bank 1;
  `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15a`: both lists end once, no
  entry twice.
- **Probes** (each a `gated_xschem.sh` start): `probes/pa_roads.tcl` on both builds,
  `probes/pb_older.tcl` on both builds, `probes/pc_states.tcl` and `probes/pd_iform_display.tcl`
  on this copy; the user's form
  three times (the session, the replay, the replay on the build of before).

## About my own runs

- **The guard**: every build, suite and probe start stood behind
  `sh /home/analog/gbs15/R15/ok_to_run.sh`. It waited 0 s at every start until 04:00:47. Then the first run of the last pass stood behind `/home/analog/gbs15/R14/HOLD` (written 04:00:14, another tree's whole regression) and the guard printed `ok_to_run: waited 5281 s` (88 minutes, to 05:28:48), and once more `waited 60 s` at 05:36 (the load); while the hold stood nothing new was started and nothing was killed (papers and one probe file were written).
- **Starts**: 287 guard files in `logs/` (a tag run again overwrites its own), 3 in
  `user/logs/`, 3 builds. No `-n` repeat. No run met its timeout; nothing was killed. One
  foreground wait of mine was moved to the background by the harness after 180 s and ended
  by itself.
- **No permission check refused anything.**
- **The user's screen**: no start had a `DISPLAY` (every one `env -u DISPLAY
  AUDIT_DISPLAY=private`). `/tmp/Xschem.log*`: the newest is of 14 December 15:29:00, before
  my first start (15 December 03:23:39) and at the end: no start of mine wrote there.
- **Litter**: autosave files (`*~.sch`, `*~.sym`, `untitled*.sch`) in this copy 0 and in
  `/home/analog/g15base` 0, at the start and at 05:36; `/home/analog/g15base` clean by `git
  status`; the user's-form sheet folder holds its one scratch sheet and no `~` file.
  `/tmp/xschem_emergencysave_*`: 0 folders made in the two windows where a start of mine ran
  (03:23:00 to 04:00:47 and 05:28:48 to 05:36:30); 97 were made between 04:00:47 and
  05:28:48, the hold, when no process of mine ran (the other tree's whole regression): not
  mine, not touched. `/home/analog/t15/a` held three `Xschem.log*` files of the three starts
  in the user's form; removed at the end by their whole paths, the folder is empty.
- **The clock**: begun 03:11:45 by `date`. 49 minutes were used when the hold began (04:00:47); the hold's 88 minutes do not count; work went on from 05:28:48 and this receipt was closed at 05:38:36: about 60 of the 120 minutes used.

# Part 2: the one line of a start that lets the selection go and ends in no put-down; the repairs of part 1

Builder's receipt, written 15 December 2026 (begun 06:55:21 by `date`). On top of the
checkpoint `2bbd39053` (part 1 as built and read), so `git diff` in the copy is this part
alone. Built on the driver's rulings on the reading of part 1
(`/home/analog/gbs15/R15/rulings15_A1.md`; they are the driver's, under the user's standing
delegation, open for the user on the decisions page), which win over the brief's line "Part
2". The card is the one of part 1: the user answered OK on the page's card on 14 December.

**C functions changed or added** (no Tcl proc of the product is changed):

| name | file | what changed |
|---|---|---|
| `START_LET_GO`, `START_LET_GO_LINE` | `src/xschem.h` | NEW macros: the word `start` and the line `xschem unselect_all 1 start` |
| `Xschem_ctx`: `start_let_go`, `start_let_go_fresh` | `src/xschem.h` | NEW fields of the window's context, beside `hand_start_fresh` |
| `start_let_go_note()` | `src/save.c` | NEW: called by a start right before its `unselect_all()`; with the log on and a selection to let go it marks the window |
| `start_let_go_scope()` | `src/save.c` | NEW: follows a wrapper of the log (`-reset`, `-emitted`) and an event of the drawing area, to tell a start that has a line of its own; a wrapper whose command wrote a line itself writes none, and a mark made in that command then waits like any other |
| `start_let_go_put_down()` | `src/save.c` | NEW: the put-down's line takes the mark off |
| `start_let_go_due()` | `src/save.c` | NEW: asked by the log's writers before a line: 1 = a marked window's line is due first; every window's mark is asked and taken off (which of them has its line was turned twice since: `# Part 2, the repair pass` and `# Part 2, the second repair pass`) |
| `start_let_go_write()` | `src/util.c` | NEW: writes `START_LET_GO_LINE` into the log's file alone |
| `log_action()`, `log_action_noecho()`, `log_action_stash_select_at()` | `src/util.c` | right after `log_action_flush_pending()`: `if(start_let_go_due(...)) start_let_go_write();` (not in the call that writes a click's held line) |
| `xwin_exit()` | `src/xinit.c` | the same, after its `log_action_flush_pending()` |
| `placed_alone()` | `src/callback.c` | `start_let_go_note()` before its `unselect_all(1)` |
| `log_placed_instance()`, `end_move_copy_logged()` | `src/callback.c` | `start_let_go_put_down()` before each of the three lines with the word, and before the paste's line `xschem paste dx dy` |
| `callback()` | `src/callback.c` | `start_let_go_scope(0)` beside `hand_start_event()` |
| `place_symbol()` | `src/actions.c` | `start_let_go_note()` before the `unselect_all(1)` of its `draw_sym & 4` arm |
| `merge_file()` | `src/paste.c` | `start_let_go_note()` before its `unselect_all(1)` |
| `xschem()`, arms `add_symbol_pin` and `add_sch_pin` (`xschem_cmds_a()`) | `src/scheduler.c` | `start_let_go_note()` before the `unselect_all(1)` of `-place` |
| `xschem()`, arm `unselect_all` (`xschem_cmds_u()`) | `src/scheduler.c` | reads the word `start`: nothing is done while something is in hand or being drawn; else the selection is let go and the arm's own line, with the word, goes to the file alone. The words are read before `had_sel` (no change for the words of before); the `pin_sel_active` term is as it was; the arm's doc comment |
| `xschem()`, arm `log_action` (`xschem_cmds_l()`) | `src/scheduler.c` | `-reset` calls `start_let_go_scope(1)`, `-emitted` calls `start_let_go_scope(2)` |
| comment over `put_down_selects()`; doc comment of the arm `text` | `src/scheduler.c` | the repairs of part 1 (comments only) |

**Other files:**

| file | what |
|---|---|
| `tests/headless/test_put_down_selects_2303.tcl` | rows L, G and X; the stand-ins of the text form and the file dialog take their answers from `::TXTSEQ` and `::SYMRET`; `pl_fresh` gets a twin that starts the fresh xschem WITH a display for a form's road; the head comment names the controls |
| `tests/headless/test_snprintf_fmt_1608.tcl` | one stub, `start_let_go_due()` (the suite links `src/util.c` alone; point 87) |
| `tests/headless/test_log_ends_as_session_2241.tcl` | the proc `same_but_sel` and its comment line are gone (no caller) |
| `src/startup_quiz_bank.tcl` | one question more, `start-given-up-line-file-only`, topic `{Session log: selections}` (the fifth of at most six), after part 1's; and the first term of the proof of `own-deselect-line-file-only` follows the respelled line of the `unselect_all` arm (finding F6) |
| `doc/claude/issues/2303-*.md` | rewritten to the state after this part |
| `doc/claude/issues/2244-*.md` | its two notes made true of the state after this part; its stamp's date is today's |
| `doc/claude/specs/action_logging.md` | the put-down's lines with the word, and the line of a start |
| `doc/claude/TEST_LESSONS.md` | one bullet at the end of section 5 |

`NUMBERING.md` is not edited. No file of `src/*.tcl` but the quiz bank is changed.

## What is built

Part 2, whole, as ruling 1 words it, and the repairs of part 1:

| what | where | rows |
|---|---|---|
| the mark, where a start lets a live selection go | `start_let_go_note()`, called by `placed_alone()`, `place_symbol()`, `merge_file()` and the two `-place` arms | G (every road), L6 |
| a put-down's line takes the mark off and writes nothing more | `start_let_go_put_down()` in `log_placed_instance()` and `end_move_copy_logged()` | G (the roads that end in a put-down, with the count of lines), W |
| ONE line to the file alone before any other line and when xschem ends | `start_let_go_due()`, `start_let_go_write()`, the log's three writers, `xwin_exit()` | L6, L8, L9, L10, L11, X2 |
| a start with a line of its own gets none | `start_let_go_scope()`, the `log_action` arm | L7, G-typed-symbol-sel-esc, G-menu-paste-sel-esc, the typed rows W |
| given again: the whole selection is let go with nothing in hand, nothing is done with something in hand | the `unselect_all` arm, the word `start` | L1 to L5, every row G (a fresh xschem without and with a display) |
| the reader's tables T1, T2, T3 as rows | the tables `ROADS` (39 roads) and `NEXT` (18 gestures after a text, a symbol and a net label) of the suite, each for `persistent_command` 1 and 0 | G |
| the repairs of part 1 | below | X1 to X4 and the papers |

One tip-of-the-day question more (`start-given-up-line-file-only`). Issue 2303 says the
state after this part (`claim=partial`, `open=6`, `tree=ee873322f`).

NOT built, by the rulings: an armed tool where the log is given again (ruling 2: part 3
measures), the form `Create Instance` open at a replay's end (ruling 3: second half), the
roads the look read and did not drive (part 3).

## The repairs of part 1 (rulings 2, 4, 5, 6 and 9)

| ruling | what was done |
|---|---|
| 2 (a tool armed where the log is given again) | not built (part 3 measures). The comment over `put_down_selects()` no longer says "a log given again has nothing in hand": it names the two places that have (a tool that waits for its next click; the instance form's remembered symbol in the xschem that wrote the log). Issue 2303 has the Limit, with the cure a user has today (Escape before the replay) |
| 3 (the form `Create Instance` open at a replay's end) | not built. Issue 2303's Limit says it in the user's words; an open card below |
| 4 (a line read while a move is under way) | issue 2303 no longer names "a move under way" among the states that are left alone; its Limit says what happens and that one `u` puts the device back; a card (leave) |
| 5, the quiz question | `put-down-line-selects-what-it-made` stays in the bank: its sentence about a symbol is true of the instance form of the key `i` now (rows G-iform-*, the reader's road in the user's form below). Checked against that form: see "In the user's form" |
| 5, the comments | over `put_down_selects()` (above); the arm `text` has its line for the word |
| 5, the spec | `doc/claude/specs/action_logging.md`, the section on the gesture ENDs |
| 5, the read-only Limit | the three commands: driven by the reader (the report's line on that Limit: refused with the sheet's sentence, nothing changed), not again by me; the key `t` there: driven by me (`probes2/pe_states.tcl`): the box `Read-only view`, nothing let go, no line. The issue's Limit no longer says "read in the code" |
| 5, issue 2244 | both notes; the stamp `stamped=2026-12-15` |
| 5, the day of the user's OK | 14 December stays, as ruled |
| 6, `same_but_sel` | gone |
| 6, rows | X1 (a second tab), X2 (a start given up in one tab, then the next tab), X3 (a second window, by `Detach to window`), X4 (`u` right after a replayed put-down with V1 clicked first) |
| 6, the controls | named in the suite's head comment, by name |
| 6, a fresh xschem WITH a display | every form's road of rows G (the suite's own `pl_fresh` twin), and rows X |
| 9 (a line with the word typed, then `u`) | a Limits line |

## "Today", measured first on the checkpoint (point 24)

The reader's four road probes, copied to `probes2/` (nothing was written in
`/home/analog/gbs15/R15/Av/`), on this copy's binary before its first `make` of this part
(`logs/ck-*.out`, `logs2/batch_ck.txt`):

| probe | roads | end and Delete both SAME on the checkpoint | with this part |
|---|---|---|---|
| `va_roads.tcl` (table T1), `persistent_command` 1 | 22 | 7 | 22 |
| the same, `persistent_command` 0 | 22 | 7 | 22 |
| the same, the fresh xschem with a display | 22 | 7 | 22 |
| `va_roads2.tcl` (table T2) | 11 | 3 | 11 |
| `va_roads4.tcl` (F3) | 3 | 1 | 3 |
| `va_next.tcl` (table T3) | 54 | 45 | 54 |

The reader's tables hold on the checkpoint as the reader wrote them. With this part every
one of the 90 roads reads SAME at the end AND after the Delete key, in all four ways each
probe was run: `persistent_command` 1 and 0, the fresh xschem without and with a display
(on the last build: `logs/n4-va_*.out`, sixteen runs, 360 road-runs, none DIFFERS, none
RAISED; the same on the second and the third build, `logs/n2-va_*.out`, `logs/n3-va_*.out`).

**The roads that still differ are the replay in the xschem that wrote the log**, on the
twelve instance-form roads (`iform_*` of T1 and T2: the form opens on the cell it remembers
and takes that symbol in hand; one symbol more, a symbol on the pointer: the reader's F4,
older, the same on the build of before). On the checkpoint 34 roads differed there
(15 + 8 + 2 + 9), now those 12 and no other.

## What changed

**The mark.** A start that lets the selection go calls `start_let_go_note()` right before
its `unselect_all()`. With the session log on and a selection to let go (the test the
`unselect_all` arm uses for its own line) the window is marked: one flag of its context
(`start_let_go`), and a second beside it that says the mark was made while a wrapper's
command ran (`start_let_go_fresh`).

**The mark comes off with no line** at a put-down's line that selects what it made (the
three lines with the word, and a paste's `xschem paste dx dy`), and at the line a door
writes for a start of its own (below).

**The mark comes off with ONE line to the file alone**, `xschem unselect_all 1 start`,
before any other line `log_action()`, `log_action_noecho()` or a click
(`log_action_stash_select_at()`) writes (a comment line of theirs too; a report line `#=`
or `#!` of `log_output()` does not bring it out), and when xschem ends (`xwin_exit()`). A
click's held line is older than the mark and is written before it.

**Given again** the line lets the whole selection go and does nothing else; with something
in hand or being drawn (`ui_state & ~SELECTION`, the test of `put_down_selects()`) it does
nothing at all. It makes no undo step and does not mark the sheet changed. Its own line,
when it is given again in a session that keeps a log, goes to the file alone, with the
word.

## The starts: which are marked, which are left, and why

| start | marked | why |
|---|---|---|
| the key `t` (`placed_alone()`) | yes | driven: T1, T2, T3, F3's roads |
| Shift-I (`start_place_symbol()` -> `place_symbol()`) | yes | driven |
| the net label key (`place_net_label()` -> `place_symbol()`) | yes | driven |
| the instance form of the key `i` (`ciform::arm` -> `xschem place_symbol` -> `place_symbol()`), at every symbol it takes in hand | yes | driven: the roads the word made worse |
| the Add Pin form on a schematic (`add_sch_pin -place`) and on a symbol sheet (`add_symbol_pin -place`), at every pin it takes in hand | yes | driven |
| Ctrl-v (`merge_file()`) | yes | driven |
| the same starts typed in the Command window or picked in a menu | marked, and the mark is taken off by the door's own line | the start has a line of its own; driven typed (`xschem place_symbol <file>`, `add_sch_pin -place`, `add_symbol_pin -place`) and by Edit > `Paste` |
| `xschem create_instance` on a cell, typed (the form's line is written first, then the symbol is in hand) | marked, and the mark STAYS through the form's line | that line given again in a fresh xschem opens the form empty and lets nothing go; driven typed (rows L11, G-typed-iform-cell-sel-formesc). The key `i` and the menu's entry come to the same command; the key's binding calls it with no wrapper, so its mark waits in any case; neither was driven on a cell the form remembers |
| the context menu's `Insert text` (`placed_alone()`), its `Insert symbol` and the Insert key (`start_place_symbol()`), its `Paste` (`merge_file()`), the screen grab (`placed_alone()`), the Library Manager's and the annotator's `xschem place_symbol` | marked, because they come through the three functions | NOT driven: part 3's roads. Read: the context menu's three picks write no line of their own (`ctxmenu_log_cmd` has NULL for them), so they are starts as a key's. A key the key table binds to a Tcl command with a line of its own (`dispatch_input_action()` writes it from C, not through `-reset`/`-emitted`) gets the file's line beside its own |
| `make_schematic_symbol_from_sel()` (`place_symbol()` with `draw_sym` 4) | reaches the note with nothing selected (it deletes the selection first) | read |
| `xschem place_text` (the arm of `xschem()`) | left | the door driven to it has a line of its own (typed: rows L7 and the typed rows W); the menu's entry is such a door too and was not driven; a call with no such door was not measured |
| the net label form (`xschem add_wire_label -place`) | left | part 3 measures it first (the brief) |
| `xschem add_graph`, `xschem add_image` | left | not on the card, not measured |

## Every choice built that the rulings do not spell out (point 115)

| what was asked | what I built | the other option |
|---|---|---|
| the spelling of the "ONE line" | `xschem unselect_all 1 start`: the command that lets the selection go, with one word more | a command of its own. An older xschem reads this one as `xschem unselect_all 1`: it lets the selection go, with something in hand too (measured on the checkpoint's binary: row L1 green there, L2 red) |
| "a start that has no line of its own (`hand_start_in_log()` says so)" | NOT `hand_start_in_log()` itself: it is noted only when a thing comes in hand, and `t` with its form closed takes nothing in hand (F3). The start is told by the wrapper of the door: a mark made between the wrapper's `xschem log_action -reset` and its `-emitted` is taken off by the live line that follows the `-emitted` at once | the rule of `hand_start_line()` ("a line before the next event of the user"): built first and taken out: a tab's button writes a line with no event of the drawing area between, and the mark of the key `t` was lost (`logs/n2-states.out`, the line TABCLOSE; row L10) |
| which window's mark a line brings out | EVERY window's, not only the one in front | the window in front alone: built first and taken out: the line that makes a tab is written when the new tab is in front, and the mark of the tab that was left stayed (row X2 red) |
| "when ... the window's context goes" | nothing is written there. A tab closed from in front has its line before the close's lines by the rule above (measured: `logs/n3-states.out`, TABCLOSE); a context that goes takes its mark with it | a line at `delete_schematic_data()`: it would stand AFTER the close's line and be read by another window |
| "when the log is closed" | `xwin_exit()`, beside the held click's line. No call closes the log's file (`/usr/bin/grep fclose(actionlog_fp)` over `src/`: nothing), so the end of xschem is the one place | none |
| a paste's put-down | its line `xschem paste dx dy` takes the mark off, as the lines with the word do (given again it lets the selection go and selects the copy) | one line more in the file at every keyed paste that had a selection before it |
| a put-down whose line is a comment (`# place symbol (instance not cleanly recordable)`) | the mark stays and its line is written before that comment | none (the comment selects nothing) |
| the arm's own line when the line is given again in a session with a log | to the file alone, with the word (`xschem unselect_all 1 start`), so that a second log holds the same words | shown |
| a report line (`#=`, `#!`, `log_output()`) | does not bring the line out, as it does not bring out a held click's | bring it out there too |
| a wrapper whose command wrote a line itself BEFORE it let the selection go (`xschem create_instance` on a cell) | the mark waits for the next line like a key's: the file's line stands after the form's line and before the next one | take the form's line for the start's own: built first (it fell out of the rule above) and taken out: that line given again in a fresh xschem lets nothing go, and with a live line straight after it the mark was lost (row L11 red on that binary) |

## Rows, and how each was seen red

Point 122: the rows were run on the binary that was still the checkpoint's, after the C
files were edited and before `make` (`logs/old2-logdir.out`, with the session log): **75
FAILED (171 passed)**: L2, L6, L8, L9, X2, and the 70 rows G of the 35 roads on which the
session writes the line (each for `persistent_command` 1 and 0). Green there, and why:

| rows | on the checkpoint | what they are |
|---|---|---|
| L1, L4 | green | an older xschem reads the line as `xschem unselect_all 1` and lets the selection go: what the Limit says |
| L3, L5 | green | controls (the plain command over a copy in hand; a click's line alone) |
| L7 | green | the typed start with a line of its own writes no line of this part, before and after |
| the rows G of the roads with no such line (`*-queue-runs-out`, `text-drop*`, `text-t-esc`, the dialog cancelled, `iform-sel-noarm-esc`, and the fifteen next gestures of T3 that let nothing go) | green or red as part 1 left them (the reader's tables) | controls: no line is added where a put-down follows or nothing is let go |
| X1, X3, X4 | green | part 1's cure in a second tab and window, `u` after a replayed put-down (the reader measured them SAME) |
| S, F, W | as part 1 left them | part 1's |

Added AFTER the first `make` and so not run on the checkpoint's binary: L10 (seen red in
another form: the probe line TABCLOSE of `logs/n2-states.out`, where the first cut lost the
mark), `G-iform-fields-drop-drop-esc` (the road first driven the key `i` by `xschem
callback`, which is a Tk binding there and did nothing: the row was green over zero lines;
it now calls what the key calls and counts the session's lines), `G-typed-symbol-sel-esc`
and `G-menu-paste-sel-esc` (controls), and the count of the session's lines in every row G.

**The suite once on the build of before the batch** (`/home/analog/g15base/src/xschem`,
`logs/base6-logdir.out`, with the session log; the suite as it stood before L11 and the
last road): **194 FAILED (57 passed)**. Of this part's rows, red there: L2, L6, L8, L9,
L10, X1 to X4 and 72 of the 92 roads G (each for `persistent_command` 1 and 0),
`G-iform-fields-drop-drop-esc` among them. Green there: L1, L3, L4, L5, L7 and twenty
roads: `G-typed-symbol-sel-esc`, `G-menu-paste-sel-esc`, `G-iform-sel-noarm-esc`,
`G-symbol-sel-I-dialogcancel`, `G-text-t-esc` and fifteen of the next gestures of T3
(controls: nothing is let go with no line there).

**L11** was written after the third `make`, for a defect found by reading (finding F2). It
was run on that binary before the repair in C (`logs/old3-logdir.out`): **1 FAILED (251
passed)**, L11 alone, with three lines where four are due (the line of the start missing);
green after the repair (`logs/new7-logdir.out`). `G-typed-iform-cell-sel-formesc` was added
after it and is green on both (the form's own Escape writes no line, so the next line is
the fixture's comment, which brought the line out before the repair too): it pins the
road, L11 is the witness.

## What I ran

Every start behind the one guard, niced, off the user's screen, with
`TMPDIR=/home/analog/t15/a` (`run.sh`, `user2/run_user.sh`). The logs are in
`/home/analog/gbs15/R15/A/logs/`, the lists of a batch in `logs2/`.

- **Builds**: `nice -n 15 make -C src`, five times, rc 0 each (`logs2/make1.txt` to
  `make5.txt`). The first three compiled every file that reads `src/xschem.h` and printed
  five warnings each, the five the checkpoint's build prints (`actions.c`, `util.c`,
  `token.c` three times; none in a line of this part). The last two compiled `save.c`
  alone, with no warning. `make -q -C src` after the last: rc 0.
- **The issue's suite on the last build** (`logs/new8-*.out`): `--logdir` ALL PASS (254
  checks); the display ALL PASS (24 checks); `--nogui` ALL PASS (24 checks), each of the
  last two with the four `skip:` lines of the rows that need the session log (W, L6 to
  L11, G, X).
- **The reader's road probes on the last build** (`logs/n4-va_*.out`, sixteen runs: four
  probes, `persistent_command` 1 and 0, the fresh xschem without and with a display): 90
  roads, 360 road-runs, none DIFFERS at the end or after the Delete key, none RAISED.
  "replay here" DIFFERS on the twelve form roads in each of the four ways (48 lines) and
  on no other.
- **The reader's other probes on the last build**: `vd_tabs.tcl` (15 SAME, none DIFFERS),
  `vd_wins.tcl` (9, none), `va_undo.tcl` with the undo on disk and in memory (28 and 28,
  none), `vf_armed.tcl` (the table as the reader has it), `vb_cross.tcl` (the eight sheets
  byte for byte those of the earlier builds, `cmp`), and my `pe_states.tcl` (its lines as
  on the third build).
- **The family on the last build** (`fam2.sh`, `logs2/family3.txt`), chosen by `grep`
  over `tests/headless`: (a) the suites whose text names a function this part changes or
  calls (`placed_alone`, `merge_file`, `place_symbol(`, `xwin_exit`, the log's writers,
  `hand_start_event`, `hand_start_line`, `end_move_copy_logged`, `log_placed_instance`,
  `unselect_all(`, the three arms); (b) the suites that read the log's file and name a
  start this part follows (`place_symbol`, `place_text`, the two `-place` commands, the
  two forms, `create_instance`, the keys of a text, a symbol, a net label and a paste).
  Part 1's list A and the registered suites of (a): 67 suites on three arms. Part 1's
  list B and the registered suites of (b) that are not among those: 47 suites on
  `--logdir`. The suites of (a) and (b) that are not registered: 24 on `--logdir`
  (without `in_hand_keys_2005`, a fixture, and `test_wave_markers`, which times out under
  `run_suites.sh` on either display: issue 1488). **272 runs: 262 PASS, 8
  self-skips** (a suite's own rule for an arm: `test_drag_keeps_selection`,
  `test_gesture_end_log`, `test_paste_at_log`, `test_rdw_keys_1245`,
  `test_rotmove_drop_log` and `test_sympin_drop_log` on `--nogui`,
  `test_placement_wire_gate` on the two arms with a display), **2 red**: the two suites of
  finding F5, not registered, red with the same sentence on the build of before. No
  TIMEOUT. 121 `skip:` lines (80 on `--nogui`, 35 on the display, 6 on `--logdir`); none
  names a row of this part (the issue's suite runs with the session log there). The same
  family on the third build (`logs2/family2.txt`) gave the same verdict and the same count
  of checks in every run but the issue's suite (251 checks then, 254 now).
- **The fences, last, on the three arms** (`logs2/fences.txt`): sixteen suites
  on `--nogui`, the display and `--logdir`, 48 runs. Green on the three arms, with the
  checks of each arm in that order: `test_issue_stamp` (102, 102, 102),
  `test_home_isolation` (123, 123, 123), `test_ase_saved_results_1705` (85, 98, 98),
  `test_registered_banner_1626` (10, 10, 10), `test_selflog_grep_guard` (392, 392, 396),
  `test_fluid_capture_1817` (ALL PASS three times), `test_ase_simchoice_1395` (31, 31,
  31), `test_snprintf_fmt_1608` (48, 48, 48), `test_no_untitled_litter` (30, 31, 31), the
  issue's suite (24, 24, 254), `test_log_ends_as_session_2241` (10, 10, 73),
  `test_own_deselect_line_2278` (9, 9, 38), `test_select_log_1620` (31, 34, 34),
  `test_text_after_stretch_key_twice_2262` (17, 17, 20), `test_sympin_drop_log` (it skips
  itself with no Tk on `--nogui`; ALL PASS on the two others). **`test_startup_quiz` was
  RED in that run on the three arms, 1 FAILED each** (row A15: finding F6). After the
  proof's repair it was run again on the three arms (`logs/fq-test_startup_quiz-*.out`):
  ALL PASS (795, 880, 880 checks). 19 `skip:` lines in the fences' run (10 on `--nogui`, 8
  on the display, 1 on `--logdir`), eight of them the issue's own four on the two arms
  without the session log. After the fences' run nothing of the tree changed but that one
  proof term and this receipt.
- **By hand**: `tclsh tests/headless/issue_stamp.tcl` after the last edit of an issue
  file: `ISSUE-STAMP: ok (0 problems)`. `tclsh /home/analog/gbs15/R15/check_lists.tcl
  /home/analog/g15a`: two
  terminators, `hcases` 572 entries and `dcases` 559 with no entry twice, the quiz bank
  complete with 598 questions and no id twice, no stray entry. `git -C /home/analog/dev/xschem-claude merge-base
  --is-ancestor ee873322f fluid-editing`: rc 0 (the stamp names a commit of the user's
  tree).
- **Points 96 and 118**: `/usr/bin/grep -rn` over `tests/` for what I respelled or moved:
  `hand_start_event` (no suite), `actionlog_cmd_logged = 0` (`test_selflog_grep_guard`
  counts it in `src/callback.c`, where nothing of it moved: green on three arms),
  `log_action_noecho(` (one suite's comment), the old one-line `if(had_sel)` of the
  `unselect_all` arm (no suite), the papers I reworded (three suites name the spec in a
  comment; none reads a sentence of an issue file or of the spec).
- **NOT run**: the full regression (not a builder's); `tests/headless/test_action_replay.sh`
  (a shell suite; part 1's note stands).

## In the user's form

The start line `./sky130A/run.sh <sheet> --norecent` from the copy's root, on a scratch copy
of the bench sheet in my folder (`user2/sheet/tb_scratch_2303v.sch`, 26 devices), with a
copy of the user's settings (`user2/home`: the Cadence keys, `persistent_command` 1, the
crosshair, tabs), on a private Xvfb with openbox, 1920x1080; real events on the drawing
area and on the forms (`event generate`). The reader's scripts, copied (`user2/`), and one
of mine (`vu_session_t.tcl`). Logs: `user2/logs/`.

| road | the session, this build | its lines given again in a fresh xschem by Tools > `Replay action log...` |
|---|---|---|
| the key `i`; Library `devices`, Cell `vsource`, View `symbol` typed into the form; two put-downs; Escape on the sheet (the reader's road) | 28 devices, nothing selected; four lines: `xschem create_instance`, two `xschem instance ... selected`, `xschem unselect_all 1 start`; the Delete key takes nothing | nothing selected; the Delete key takes nothing: 28 and 28 (on the checkpoint the reader measured V7 selected and 27 against 28). The form `Create Instance` is up at the end, its fields empty (ruling 3: left). The same at 1366x768 |
| V1 clicked; the key `t`; the form `Enter text` closed by the Escape key | nothing selected, nothing in hand; the log's file has no live line right after it; with the next line of the log it has the click's line and `xschem unselect_all 1 start`; the Command window's pane does not hold that line; the Delete key with the pointer on V1 takes nothing | nothing selected; the Delete key takes nothing: 26 and 26 |
| the second road on the build of before the batch, its own log given to itself | the same end; the log has the click's line alone | V1 selected; the Delete key takes V1: 25 against the session's 26 |

The second road is the quiz question `start-given-up-line-file-only` as it is worded (the
click, `t`, Escape, the replay in a fresh xschem). The first is the sentence of part 1's
question `put-down-line-selects-what-it-made` about a symbol, on the form that made it
untrue after part 1: true now.

No file was left beside the sheet (`ls user2/sheet/` after the runs: the sheet alone).
The seven runs were made again on the last build (`logs2/user_runs4.txt`): the same lines
and the same ends, no `BGERROR` line in any.

## The states beside the item, tried (points 10, 32, 63, 83, 110)

`probes2/pe_states.tcl` (mine), `probes2/vd_tabs.tcl`, `vd_wins.tcl`, `va_undo.tcl`,
`vf_armed.tcl`, `vb_cross.tcl` (the reader's, copied); each on the last build
(`logs/n4-states.out`, `n4-tabs.out`, `n4-wins.out`, `n4-undo-disk.out`, `n4-undo-mem.out`,
`n4-armed.out`, `cross/out/n4_*`), with the same lines as on the two builds before it:

- **Something in hand** when the line is given: a copy by `c`, a move by `m`, a paste, a
  text by `t`, a symbol by Shift-I, a net label, the wire tool waiting for its first click,
  a wire begun, a rectangle begun, a selection rectangle being dragged: nothing changes
  (ten states, `ui_state` and the selection read before and after), and Escape after it
  leaves the sheet as the bench (ten of ten).
- **Typed in the Command window**: with V1 selected the log gains the one line and V1 is
  let go; typed again with nothing selected the log gains the typed line, as it does for
  the plain `xschem unselect_all` (the same two figures for both spellings).
- **A second tab, a second window**: the reader's eight roads read SAME; rows X1 to X3. A marked tab that is closed from in front: its line
  stands before the tab's own line and the close's.
- **Undo**: the reader's `va_undo.tcl`, the undo on disk and in memory: no DIFFERS. The
  line makes no step (row L1).
- **A log of before, and part 1's log, on this build**: the saved sheets are byte for byte
  those the build of before and the checkpoint save (`cmp`, four kinds each;
  `cross/out/`).
- **A tool armed where the log is given again** (`vf_armed.tcl`): the reader's table,
  unchanged (part 3's).
- **A read-only sheet**: the key `t` puts up the box `Read-only view` (`View is Read Only.`)
  and lets nothing go; no line.
- **A thing in hand when the next start begins** (V1 clicked, Shift-I, then `t`, the text
  put down): the log is the click's line and the text's; the replay ends as the session.
- **With the log off** (`--nolog`) and **in a replay** (the log's writers held off)
  nothing is marked and the line writes nothing: read (`start_let_go_note()` asks
  `log_action_on()`, `start_let_go_write()` the same two things); rows L1 to L5 give the
  line with the log off, and every row G gives it inside a replay.
- NOT tried: one level down, a sheet of a read-only library, ASE-L windows, the undo
  switched off (nothing of this part reads the level, a library or the undo list).

## What changed that nobody asked for (point 2)

Measured against the checkpoint with the same rows and probes:

- The log's FILE holds one line more for every start that let a selection go and ended in
  no put-down. The Command window shows nothing more (row L6; the user's form above).
- The count of lines of every road is pinned in rows G and W: no line is added where a
  put-down follows.
- `xschem unselect_all <n> start` given by a script: before this part the word was not
  read (the selection was let go and the line `xschem unselect_all <n>` was shown); now the
  line goes to the file alone and nothing is done with something in hand.
- Nothing else: the three put-down lines, the click's held line and when it is written,
  what `u`, Escape and the Delete key write, the undo steps, the saved bytes.

## Gaps I know of

- **Part 3 is not built**: the context menu's entries, the Insert key, the two `-place`
  commands through their forms (the net label form is not followed at all), an armed tool
  where the log is given again (ruling 2), the look's session of fifty gestures and its
  count of lines.
- **Not driven in the user's form, door by door** (point 121):
  - driven there: the key `i` with the form's three fields typed, two put-downs, Escape on
    the sheet; a click on V1, the key `t`, Escape in the form `Enter text`; Tools > `Replay
    action log...` (the entry invoked, the file chooser alone answered by a stand-in); the
    Delete key.
  - NOT driven there, driven by the suite's rows (`xschem callback` with the user's
    settings and the forms' own procs, off screen): Shift-I and its file dialog, the net
    label key, Ctrl-v, the Add Pin form on a schematic and on a symbol sheet, the forms'
    Close and their window destroyed, `u`, `w`, a field changed, the eighteen next
    gestures, a second tab and a second window, the typed starts, Edit > `Paste`.
  - NOT driven anywhere: the context menu's `Insert text`, `Insert symbol` and `Paste`; the
    Insert key; the screen grab; the Library Manager's and the annotator's placement; a key
    the user bound to a command; Edit > `Create Instance` picked in the menu, and the key
    `i` on a cell the form remembers; File > `Quit` picked in the menu (row L9 ends a
    child xschem by `exit` and reads its log); a session of real length (the look's fifty
    gestures: part 3).
- **A start whose door writes its line from C** (a key the key table binds to a command
  with a line of its own, `dispatch_input_action()`): read, not driven; such a start gets
  the file's line beside its own (one line more than needed; it lets go what the next
  line lets go anyway). The context menu's `Insert text`, `Insert symbol` and `Paste`
  write no line at the pick (read: `ctxmenu_log_cmd`), so they are starts as a key's.
- **A session that is killed** right after such a start has no line for it (the line is
  written late): a Limit, as ruled.
- **Rows added after the first `make`** (above) were not run on the checkpoint's binary;
  they were run on the build of before the batch, and L11 on the binary before its repair.
- **The wrappers were not read one by one.** The rule leans on every wrapper asking
  `xschem log_action -emitted` after its `-reset` (the doors driven do: the Command window,
  Edit > `Paste`). A wrapper that asks without the first call, or the reverse, was not
  looked for; read: a mark is taken off with no line only by a live line straight after a
  question that was answered "no", with no event of the drawing area between.
- **Time and memory**: nothing of this part loops; `start_let_go_due()` reads twenty
  pointers at every line of the log. Not measured.
- `doc/claude/TEST_LESSONS.md` was not read whole (its outline, and the bullets on the
  session log and the replay).

## Findings

### F1 (medium): "a start with no line of its own" cannot be told by `hand_start_in_log()`

The ruling names that test. It is noted only when a thing comes IN HAND
(`hand_start_note()`), and the start that lets the selection go need not take anything in
hand (`t` with its form closed: the reader's F3), so it cannot carry the mark's rule. Built
instead: the two calls every wrapper of the log makes around its command (`xschem
log_action -reset`, `-emitted`), followed by `start_let_go_scope()`. The looser rule of
`hand_start_line()` was built first and lost a mark (row L10). Where the built rule errs
it errs to one line more in the file.

### F2 (medium, mine, repaired): a command that writes its line before its start

Found by reading after every road of the tables was green. `xschem create_instance` writes
the form's line and THEN takes the form's symbol in hand. Under a wrapper (typed with a
cell) the cut of the third `make` held that mark for "the wrapper's line, which comes
now"; that wrapper writes no line (its command logged itself), so the NEXT live line with
no event of the drawing area between took the mark off with no line (row L11 writes that
line by `xschem log_action`; a tab's button writes one the same way, which is L10's
ground), and such a log given again keeps V1 selected. Row L11, red on that binary, green
after three lines in `start_let_go_scope()`. No road of the reader's
tables shows it: each has a hover or the fixture's comment between.

### F3 (low): a key the user binds to a command with a line of its own gets the file's line beside it

`dispatch_input_action()` writes such a command's line from C and makes neither call, so
the start is taken for a key's: `xschem unselect_all 1 start`, then the command's line.
One line more than needed; given again it lets go what the next line lets go anyway. Read,
not driven. The cure would be the two calls in that function (not this item's function in
this half, not measured: not built).

### F4 (low, older): `xschem create_instance <lib cell view>` typed is written as `xschem create_instance`

The arm writes a fixed line, without the cell (measured: the lines of row
G-typed-iform-cell-sel-formesc). Given again the form opens empty where the session had a
symbol in hand. It belongs to the card of ruling 3 (the line of the form), second half.

### F5 (low, older): two suites that are not registered are red with the session log, on the build of before too

`test_action_log_libmgr` (`NORESULT`, exit 1, the binary never reported) and
`test_altf5_ciw` (`FAIL - un-bound Alt-F5 no longer raises CIW`), on `--logdir`, the same
sentence on `/home/analog/g15base/src/xschem` (`logs/base-libmgr.out`,
`logs/base-altf5.out`). Not this item's; nothing gates them.

### F6 (low, mine, repaired): the proof of an older quiz question quoted the line I respelled

`own-deselect-line-file-only` (issue 2278's question) proves itself with the line
`if(own) log_action_noecho("xschem unselect_all"); else log_action("xschem
unselect_all");` of the `unselect_all` arm. This part made that one line three (the word
`start` first). I had looked for the respelled lines in `tests/` and not in
`src/startup_quiz_bank.tcl`; the fence `test_startup_quiz` said it (row A15, red on three
arms). The proof's first term is now `else if(own) log_action_noecho("xschem
unselect_all");` (once in `src/scheduler.c`); the question's sentences are as they were
and still true. The lesson is already in `doc/claude/TEST_LESSONS.md` ("A tip-of-the-day
proof can quote a whole line of C"); point 96's grep should name the bank beside `tests/`.

## Decisions that are the user's

Searched before building (point 76): `doc/claude/issues` for the marks `THE RULING IS STILL
THE USER'S` and `leave` .. `for me` together with "deselect", "unselect_all", "given up",
"session log" (two files, both about result files: none on this question);
`tests/headless/owed.sh show` (read only: nothing on a selection's line). Issue 1620's open
points 1, 3 and 4 are the user's and are not touched: no menu entry, no chord, nothing of
`test_selflog_grep_guard`, and the `pin_sel_active` term of the arm's gate stands as it was.

Open cards (each is an Open item of issue 2303):

1. **A log that holds `xschem create_instance` ends with the form `Create Instance` open**
   (ruling 3; older). Left. The other option: the line of a form opens no form when it is
   given again; it goes with the Descend form's line to the second half.
2. **A line read while a move is under way, then Escape** (ruling 4; older). Left.

Confirm cards (a choice I had to make to build at all; the table "Every choice built"):

3. **The line is `xschem unselect_all 1 start`.**
4. **It is written late, to the file alone** (the ruling; said here because a designer who
   reads the log's file sees it).
5. **Every window's mark is brought out by the next line**, not only the one in front.
6. **A paste's put-down writes no line more** (its own line lets the selection go).

Part 1's two confirm cards stand (the word `selected`; with something in hand the line
leaves the selection).

## What the driver must decide

1. **F1**: confirm the wrapper's two calls as the test of "a line of its own" (ruling 1
   names `hand_start_in_log()`), or rule another.
2. **F3**: a key bound to a command with a line of its own: leave the one line more, or
   give part 3 the two calls in `dispatch_input_action()`.
3. **"When the window's context goes"** (ruling 1): nothing is written at the context's
   end itself. A close that writes a line brings the mark out before it, and so does the
   end of xschem; only `xschem new_schematic destroy_all` called with no line before it
   drops the marks of the windows it closes, and no replay can tell (those windows are
   gone in it too). Read in `destroy_all_windows()` and `destroy_all_tabs()`, not driven.
   Confirm, or rule a line there.
4. **F4**: the typed cell lost from the form's line goes to ruling 3's card, or is its own.
5. **F5**: whose the two red unregistered suites are.
6. **A report line (`#=`, `#!`) does not bring the line out** (as it does not bring out a
   held click's): confirm.

## Join

- **`src/scheduler.c`**: the arms `unselect_all`, `log_action` (`-reset`, `-emitted`),
  `add_symbol_pin`, `add_sch_pin`, and two comments. Nobody else changes the file in this
  half.
- **`src/util.c`**: `log_action()`, `log_action_noecho()` and
  `log_action_stash_select_at()` each call `start_let_go_due()` right AFTER their
  `log_action_flush_pending()`. Item O part 2 (second half) changes
  `log_action_flush_pending()`: the order to keep is the held click's line, then the line
  of a start, then the line that is being written.
- **`src/save.c`**: new code only, in one block after `hand_start_in_log()`; no function
  of before is changed (`hand_start_event()` is as it was). `start_let_go_scope(2)` reads
  `actionlog_cmd_logged`: it must be called where the `-emitted` arm answers, before a
  wrapper's own line.
- **`src/xinit.c`**: `xwin_exit()` only. `switch_tab()` and `switch_window()` (O and W in
  the second half) are NOT touched: the mark of a tab that is left is brought out by the
  next line of the log, whoever writes it.
- **`src/callback.c`**: `callback()` has one call more beside `hand_start_event()` (W
  changes `callback()` in the second half). `placed_alone()`, `log_placed_instance()`,
  `end_move_copy_logged()`: this item's.
- **Item S** (`::menu_invoke_logged`, `src/action_registry.tcl`): a start picked in a menu
  is told by that proc's two calls, `xschem log_action -reset` before the command and
  `xschem log_action -emitted` after it, with the entry's line written at once after the
  question. If S moves either call, row `G-menu-paste-sel-esc` shows it (the session then
  writes `xschem unselect_all 1 start` before `xschem paste`): run that row in the merged
  copy.
- **Item B** (the END of a drag): the reader's note of part 1 stands; the rows G of a paste
  (`G-paste-sel-ctrlv-esc`, `G-*-then-ctrl-c-ctrl-v-esc`) go through `move_objects()` and
  are run in the merged copy too.
- **`tests/run_regression.tcl`**: not changed by this part (the suite was registered by
  part 1). **`src/startup_quiz_bank.tcl`**: one question, id
  `start-given-up-line-file-only`, after `put-down-line-selects-what-it-made`; its proof
  quotes `#define START_LET_GO "start"` (`src/xschem.h`), the comment `start_let_go_note();
  /* issue 2303: with no put-down after it` (`src/callback.c`) and
  `fputs(START_LET_GO_LINE "\n", actionlog_fp);` (`src/util.c`), all this item's alone.
  One term of an older question's proof is changed (`own-deselect-line-file-only`: finding
  F6); if another item respells the `unselect_all` arm it breaks again.
- **`tests/headless/test_snprintf_fmt_1608.tcl`**: one stub line after `hand_start_line`'s.
- **For the other tree** (point 91): the rule is five calls. A start that lets the
  selection go calls `start_let_go_note()` before its `unselect_all()`; a writer of a
  put-down's line that selects what it made calls `start_let_go_put_down()` before the
  line; the log's writers call `start_let_go_due()` after the held click's line and before
  their own; `callback()` and the `log_action` arm (`-reset`, `-emitted`) call `start_let_go_scope()`. Where that
  tree has a start or a put-down writer of its own, it needs the one call; without it that
  start replays as before this issue. Where that tree's suites count the lines of the
  log's FILE after a keyed start that is given up with something selected, they gain the
  line: grep them for the keys of a placement crossed with `loggained`, `logsize`,
  `actionlog_filename`.
- **For part 3**: the suite's letters S, F, W, L, G and X are taken. `road2303` is the
  runner of one road (the session, a fresh xschem without or with a display, the Delete
  key, the count of lines); a road of part 3 is one line of the table `ROADS`.
  `A2303_WHY=1` in the environment prints every road's lines. The reader's probes are in
  `/home/analog/gbs15/R15/A/probes2/`.

## About my own runs

- **Time**: begun 06:55:21 by `date`; this receipt was closed at 08:38:13: 102 minutes of the 160. **Waits of the guard: none** (no
  `.guard` file of this part holds a wait line; the one in `logs/` that does is part 1's,
  of 05:28).
- **One process tree at a time.** The family and the last runs each ran as ONE script in
  the background, one start after the other, and nothing else of mine was started while
  one ran; I wrote papers meanwhile.
- **A run that stood.** The first run of `probes2/pe_states.tcl` pressed `t` on a
  read-only sheet and stood at the modal box `Read-only view`. I did not end it: it ended
  at its own `timeout 400` (`FATAL: signal 15` in its output). It left a folder
  `xvfb-run.*` in my temp folder, removed at the end by its whole path. The probe got
  stand-ins for the box and ran in a second.
- **Seven starts that did nothing.** The first batch of the user's-form runs ended at once
  (rc 1, 0 s each): the start scripts I copied were not executable. `chmod +x` on my
  copies, run again.
- **A probe's own fault.** My session probe sent a key release to the text form after the
  key press had closed it (`BGERROR: bad window path name ".dialog"` in two logs of that
  batch); the probe was repaired and the runs made again (no such line since).
- **A slip.** Once I made two temp files `/tmp/x_*.$$` while building a list (made and
  removed in the same command) where my own folder was the place.
- **The folder of the code before** (`/home/analog/g15base`) was read only: its binary
  through `XS=` (three suite runs), its `./sky130A/run.sh` from its root for two
  user's-form runs on my scratch sheet. `git -C /home/analog/g15base status --short` at the end: no line.
- **Litter**, at my start (07:01:59) and at the end: 
  - the newest `/tmp/Xschem.log*`: `14 15:29:00 /tmp/Xschem.log.5` then and now;
  - autosave and untitled files in the copy and in the code before (`*~*.sch`, `*~*.sym`,
    `untitled*.sch`): 0 then, 0 now (one `bench~.sch` stood in `tests/headless/.scratch/`
    while a suite of the family ran, and went with that suite's folder);
  - `git status --short` in the copy: no line then; the sixteen files of this part and
    this receipt now;
  - `/home/analog/t15/a`: empty then. My runs left ten `Xschem.log*` there (the logs of
    the user's-form sessions) and the `xvfb-run.*` folder of the run that stood; removed
    by their whole paths; empty now;
  - `/tmp/xschem_emergencysave_*`: 4802 folders then, 4814 now, none touched. The twelve,
    by the time of the one `undo0` file each holds: eight `blk_*` and two `tb_*` of
    07:48:49 to 07:48:58, two `bench_*` of 08:21:37 and 08:25:08. Such a folder is the
    undo folder of an xschem that ended by a signal. The two `bench_*` fall inside the
    family's second run; the first five of the ten fall in the last second of the
    family's first run (it ended at 07:48:50), the other five after it, when no start of
    mine ran (the next was at 07:49:23). No run of mine reported a TIMEOUT or a death in
    those windows, the same suites left none of the `bench_*` kind in the first run and
    none of the `blk_*` kind in the second, and the fences' run left none. `blk` and `tb`
    are names of the batch's shared fixtures, so I cannot say whether the ten are a child
    of a suite I ran or another session's; I did not find the suite.
- No `kill`, `pkill` or `killall`. No commit, no `git stash`, `reset` or `checkout`.
  Nothing written outside `/home/analog/g15a`, `/home/analog/gbs15/R15/A/` and my temp
  folder; `/home/analog/gbs15/R15/Av/` was copied from, never written.

# Part 2, the repair pass

**Replaced since** (`# Part 2, the second repair pass`, below): the window rule this section
built for ruling 1 (a mark has its line where its own window wrote the log's last line and
writes the next; the static `start_let_go_last`; the choices on "a line of another separate
window", "where another separate window wrote the log's LAST line" and "at xschem's end" in
the table of choices; rows X7 and X9 as controls). What this section says of that rule is
what was built then, not what the code does now. What it says of rulings 2 to 7 stands.

Builder's receipt of the repair pass, written 15 December 2026 (begun 10:29:07 by `date`).
On top of part 2 as it was read (uncommitted on the checkpoint `2bbd39053`); nothing is
committed. Built on the driver's rulings on the second reading
(`/home/analog/gbs15/R15/rulings15_A2.md`: rulings 1, 2, 3, 5 and 6; ruling 4 is a Limits
line). Folder of this pass: `/home/analog/gbs15/R15/A/r2/` (`logs/`, `probes/`, `probes1/`,
`user/`, the scratch build `bld/`).

**C functions changed or added in this pass** (no Tcl proc of the product is changed):

| name | file | what changed |
|---|---|---|
| `start_let_go_due()` | `src/save.c` | a window's mark has its line only where `start_let_go_own()` says so; the window that writes is noted (`start_let_go_last`); the marks are off either way, as before |
| `start_let_go_own()`, `start_let_go_tab()`, `start_let_go_last` | `src/save.c` | NEW (static): whose line brings a mark out |
| `start_let_go_at_end()` | `src/save.c`, `src/xschem.h` | NEW: the end of xschem asks every standing mark the same test, with nobody writing after it |
| `start_let_go_scope()` | `src/save.c` | one line: an event of the drawing area ends a door's command too (it ended only the door's question) |
| the long comment over `start_let_go_note()` | `src/save.c` | the bullet "EVERY window's mark" is replaced by "WHOSE LINE BRINGS A MARK OUT"; two bullets follow the code |
| `xwin_exit()` | `src/xinit.c` | calls `start_let_go_at_end()` where it called `start_let_go_due(0)` |
| `xschem()`, arm `add_wire_label` (`-place`) | `src/scheduler.c` | `start_let_go_note()` before its `unselect_all(1)` |
| `xschem()`, arm `place_text` | `src/scheduler.c` | `start_let_go_note()` before its `unselect_all(1)` |

**Other files:** `tests/headless/test_put_down_selects_2303.tcl` (rows L12, X5 to X9, nine
roads G; `tabs2303` answers the two ends too; the head comment), the issue file
(`doc/claude/issues/2303-*.md`: the windows, the two doors, four Limits, cards 7 to 12,
`open=12`), `doc/claude/specs/action_logging.md` (one sentence), `doc/claude/TEST_LESSONS.md`
(one bullet at the end of section 5), this receipt. The quiz bank,
`tests/run_regression.tcl`, `NUMBERING.md` and `test_snprintf_fmt_1608.tcl` are not changed
(the new function is called from `src/xinit.c`, which that suite does not link).

## What is built, by ruling

| ruling | built | rows |
|---|---|---|
| 1 (who brings a mark out) | a mark has its line before a line of its OWN window, or before a line written from a tab when the marked window is a tab too (a change of tab); never before a line of another separate window; at xschem's end only for the window that wrote the log's last line. And (my choice, below) not where another separate window wrote the log's last line before the start | X5, X6, X8 (red before), X7, X9 (controls), X1 to X3 and the tab roads as they were |
| 2 (the two doors) | the form Add Wire Label's `-place` and the `place_text` command mark their start; the table of the family below | eight rows G red before (`lform-sel-label-esc`, `lform-sel-label-click-esc`, `tbar-text-sel-formcancel`, `tbar-text-sel-esc`, each with `persistent_command` on and off); six controls (`lform-sel-label-put-on-wire`, `lform-sel-noname-close`, `tbar-text-sel-put`) |
| 3 (a row for the click) | the road `t-sel-formcancel-click-RD` (two rows G) | red on the break (below) |
| 4 | one Limits line (the line typed by hand while a move is in hand) | none |
| 5 (papers) | the suite's head comment names the controls the reading listed; issue 2303's Open list holds cards 7 (the window rule, as turned) and 8 (a paste's put-down); its sentence about a second window says what ruling 1 leaves; its Limits name what ruling 2 leaves (`add_graph`, `add_image`) and correct the sentence on the context menu | none |
| 6 (the wrapper's flag) | built, one line in `start_let_go_scope()` | L12 (red before: the mark was LOST there) |

## Ruling 1: measured before a line was changed, and after

**Before** (the copy as it stood, `logs/w2-a0.out`; the checkpoint's binary built in my own
scratch, `bld/`, a copy of the copy's `src` folder with the nine files part 2 changed taken
from `git show 2bbd39053:src/<file>`, `logs/mk-ck.txt`, `logs/w2-ck0.out`): the probe
`probes/w2_marks.tcl` whole. The three window scenarios of the ruling differed from the
checkpoint's replay on the copy as it stood (the line `xschem unselect_all 1 start` in the
file, and the replay's end another: the text kept, or the second window's selection let go);
the tab scenarios read SAME but `tab_markB_destroy_all` (the probe's own bare command: the
reading called that run void). Rows X1 to X3 green (the suite on that binary:
`logs/s2303-old3-logdir.out`).

**After** (`logs/w2-n1.out` against `logs/w2-ck0.out`, the lines, the fresh xschem's end and
the end after the Delete key of each scenario, `diff` of the three kinds of line):

| | scenarios | the file's lines and the replay's two ends |
|---|---|---|
| two separate windows | eleven (`win_*`) | ten are the checkpoint's, line for line; `win_two_marks_then_end` has the one line more (its start's own window wrote the last line and writes the next) and both ends of its replay are the checkpoint's |
| tabs | the seven the reading counted, and `tab_markB_destroy_all` | the lines and both ends are those of the copy as it stood (the scratch folder's name apart) |

**The rule in the code.** Tabs are the contexts with an empty `top_path` (they share the
main window); a tab taken out by `Detach to window` has one. `start_let_go_own(m, by)`: the
mark of `m` has its line when (a) the window that wrote the log's last line is `m`, is no
longer open, never was, or is a tab while `m` is a tab; and (b) the window that writes now is
`m`, or is a tab while `m` is a tab. So the tab's line is told from a window's crossing
without changing what a change of tab writes: `switch_tab()`, `switch_window()` and the
lines they write are not touched.

## Ruling 2: the four roads red first, and the family

Red on the copy as it stood, by the reading's own roads: `logs/rb-a0.out`
(`key_l_form_label_esc`, `tbar_text_formcancel`, `tbar_text_esc`: DIFFERS at the end and
after the Delete key; `key_l_form_label_put` too) and in the user's form with REAL keys and
a REAL click at 1920x1080 (`user/logs/s-` and `r-l_form_esc-a0-1920.txt`,
`-tbar_text_cancel-a0-1920.txt`: the replay ends with V1 selected and the Delete key takes
V1). After: the eight roads read SAME (`logs/rb-n1.out`), and in the user's form both logs
given again end with nothing selected, the Delete key takes nothing, `u` leaves all as it is
(`user/logs/*-n1-1920.txt`). The count of lines is pinned in the rows: one line of a start
where the label or the text is given up, none where it is put down (the put-down's line
says it), none where the form is closed with no name typed.

**Every call of `unselect_all()`** (`callers.py` in the pass's folder lists them from
`src/*.c` with the function or the command's arm: `callers.txt`), by what it is:

| site | door | marked | why |
|---|---|---|---|
| `placed_alone()` | the key `t`, the context menu's `Insert text`, the screen grab | yes (part 2) | a start with no line |
| `place_symbol()` | Shift-I, the Insert key, the toolbar's `Insert Symbol`, the context menu's `Insert symbol`, the instance form of the key `i`, the net label key, the Library Manager's and the annotator's placement; typed and picked: the door's line takes the mark off | yes (part 2) | the same |
| `merge_file()` | Ctrl-v, the toolbar's `Paste`, the context menu's `Paste clipboard`; Edit > `Paste` and a typed `xschem paste`: the door's line takes the mark off | yes (part 2) | the same |
| arms `add_symbol_pin -place`, `add_sch_pin -place` | the Add Pin form (the key `p`), at every pin | yes (part 2) | the same |
| arm `add_wire_label -place` | the form Add Wire Label (the plain key `l`; the menu's entry `Add Wire Label` opens the same form), at every label | **yes (this pass)** | the form gives the command with no line |
| arm `place_text` | the toolbar's `Insert Text` (bare, no line); Tools > `Insert text` and typed: the door's line takes the mark off | **yes (this pass)** | the button's start had no line |
| arm `add_graph` | Simulation > Graph > `Add waveform graph` | no | its one door writes the command's line, which given again lets the selection go; no key, no toolbar button; driven (SAME) |
| arm `add_image` | Tools > `Insert JPG/PNG/SVG image` | no | the same; driven once in this pass (below) |
| `handle_button_press()` (four), `add_wire_from_inst()`, `add_wire_from_wire()` | a press on the empty sheet, on a pin, on a wire's end | no | no start of a placement: each writes `xschem unselect_all` itself (`log_selection_let_go()`, issue 2278) or the press's own `xschem select_at` |
| `grab_free_wire_vertex()` | a press on a wire's free end | no | the click's own line (the reading drove it: SAME released in place) |
| `handle_button_release()` (three), `handle_motion_notify()`, `handle_enter_notify()` | the end of a click, a selection rectangle begun, a copy from another xschem given up | no | the gesture's own line |
| `handle_key_press()` (two) | the netlist key (the selection is parked and put back), the key that reads the sheet again | no | no start; a load |
| commands with a line of their own: `abort_operation()`, the arms `copy_objects`, `move_objects`, `descend`, `descend_symbol`, `reload`, `load`, `select_at`, `select_inside`, `unselect_all`, `clear_drawing`, `instance_number` in `run_core()`; `ask_new_file()`, `clear_schematic()`, `descend_schematic()`, `go_back()`, `descend_symbol()`, `save_schematic()`, `load_sheet_as_is()`, `pop_undo()`, `mem_restore_slot()`, `delete_schematic_data()` | typed, picked, a key | no | the command's line says it |
| no start and no gesture: `change_layer()`, `edit_property()`, `net_hilight_mode_click()`, the selection helpers of `select.c`, `unhilight_net()`, `compile_font()`, `show_unconnected_pins()`, the netlisters, `hier_psprint()`, `compare_schematics()`, the arm `preview_window`, `put_down_selects()` | | no | read only |

**The image's menu entry, driven once** (`probes/rb_roads.tcl`, road `menu_image_cancel`,
`logs/rbimg-n1.out`): V1 clicked, Tools > `Insert JPG/PNG/SVG image`, the file chooser
cancelled (a stand-in for the chooser, in the session and in the fresh xschem). V1 is let
go at the pick; the file holds `xschem select_at ...` and `xschem add_image`; given again
in a fresh xschem with a display the end is the session's (nothing selected) and the Delete
key takes nothing: SAME and SAME. The graph's entry in the same run: SAME (`xschem
add_graph`, `xschem abort_operation 1`). With a file chosen (an image in hand): not driven.

## Ruling 3: the row that is red on the break

The break of the reading (`log_action_stash_select_at()` without its question: a click does
not bring the line out), built in my scratch copy from the copy's sources of this pass
(`m6.sh`, `logs/mk-m6.txt`), the suite on that binary with the log
(`logs/s2303-m6-logdir.out`): **3 FAILED (273 passed)**:
`G-t-sel-formcancel-click-RD-p1` and `-p0` (the file: the click on V1, the click on RD,
then the start's line; given again RD is let go and the Delete key takes nothing where the
session took RD) and X7 (the start's line no longer stands between the two clicks). On the
copy's own build both roads are green and the file reads click, start's line, click.

## Ruling 6: the wrapper's flag

One line: an event of the drawing area sets `start_let_go_wrap` to 0 whatever it was (it
did so only for the value "the door has asked"). Row L12 shows what could be lost: `xschem
log_action -reset` with no question and no line after it, then `t` and its form closed
(V1 let go), then a question `-emitted` answered "no" and a live line at once: on the copy
as it stood the start's mark was taken for that door's and NO line was written (the row's
answer there: two lines, the click's and the live line); now the line is there. The doors
that begin and never ask are `ase::ui::run_key_logged` (read) and any door whose command
raises before its question.

## Rows, and how each was seen red (point 122)

The new rows on the binary that was still part 2's, after the C files were edited and
before `make` (`logs/s2303-old3-logdir.out`, with the session log): **12 FAILED (264
passed)**: L12, X5, X6, X8 and the eight rows G of ruling 2. Green there, and why:

| rows | what they are |
|---|---|
| X7, X9 | controls of X5, X6 and X8: the start's own window wrote the last line and writes the next (or xschem ends); the line was written before too. Red only on a rule that is too strict |
| `G-lform-sel-label-put-on-wire`, `G-lform-sel-noname-close`, `G-tbar-text-sel-put` | controls: a put-down's line, or nothing let go; they pin "no line of a start there" on the two commands that are marked now |
| `G-t-sel-formcancel-click-RD` | green on part 2's binary (the order was right); red on the break (ruling 3) |

After `make` (`logs/s2303-n1-logdir.out`): ALL PASS (276 checks).

**The suite once on the build of before the batch** (`/home/analog/g15base/src/xschem`,
`logs/s2303-base.out`, with the log): 215 FAILED (61 passed). Of this pass's rows, green
there: X5, X8 and `G-lform-sel-noname-close` (both settings): no line of a start exists on
that build, so the log of two windows is what X5 and X8 ask, and the form closed with no
name lets nothing go. They are named as controls in the suite's head comment, beside the
names the reading listed (L1, L3, L4, L5, L7 and twenty roads G).

## What I ran

Every start behind the one guard, niced, off the user's screen (a private Xvfb with
openbox), with `TMPDIR=/home/analog/t15/a`: `run.sh`, `user/run_user2.sh`, and the chains
`c1.sh` to `c4.sh`, `roads.sh`, `m6.sh`, `final.sh` (each one script, one start after the
other). Logs: `logs/`, `user/logs/`.

- **Builds**: `nice -n 15 ionice -c 3 make -C src` in the copy once, after the rows were
  seen red (`logs/mk-n1.txt`: rc 0, five warnings, the five of the checkpoint's build:
  `actions.c`, `util.c`, three in `token.c`; none in a line of this pass); two in my scratch
  copy of the source folder (`logs/mk-ck.txt` the checkpoint, `logs/mk-m6.txt` the break;
  five warnings each). A last one in the copy after three lines of a comment in `save.c`
  were reworded (`logs/mk-n2.txt`: `save.c` alone compiled, no warning, rc 0, `make -q`
  rc 0): `src/save.o` and `src/xschem` have the md5 they had before it, so every run in
  this section is a run of the code as it stands. The scratch copy is removed.
- **The issue's suite**: on the binary that was still part 2's, 12 FAILED (264 passed); after
  `make`, `--logdir` ALL PASS (276 checks), the display 24, `--nogui` 24, the last two with
  the four `skip:` lines of the rows that need the session log (W, L6 to L12, G, X).
  Run again on the three arms after the rows' last edits (the words of the skip line, the
  helper that enters the second window after a detach, X8's Enter event): 276, 24 and 24,
  ALL PASS (the first three runs of `logs/family.txt`).
- **`test_log_ends_as_session_2241`** on the three arms: ALL PASS (10, 10, 73 checks).
- **The fences on the three arms** (`logs/first.txt`: 30 runs, 30 PASS, the suite and 2241
  among them; 12 `skip:` lines, six on `--nogui` and six on the display, eight of them the
  issue's own): `test_issue_stamp` (102, 102, 102), `test_home_isolation` (123, 123, 123),
  `test_startup_quiz` (795, 880, 880), `test_registered_banner_1626` (10, 10, 10),
  `test_snprintf_fmt_1608` (48, 48, 48), `test_own_deselect_line_2278` (9, 9, 38),
  `test_selflog_grep_guard` (392, 392, 396), `test_select_log_1620` (31, 34, 34).
  `tests/headless/test_action_replay.sh` (it arms itself): `RESULT: ALL PASS`
  (`logs/replay_sh.out`).
- **The first reader's 90 roads in 4 ways** (`probes1/`, copies; `logs/va_*-n1-*.out`,
  sixteen runs): 360 road-runs, none DIFFERS at the end or after the Delete key, none RAISED.
  "replay here" differs on the twelve instance-form roads in each of the four ways and on no
  other, as before. **The lines of every road are those of the reading's runs on the copy as
  it stood** (`diff` of the `lines {` rows of the sixteen pairs against
  `/home/analog/gbs15/R15/Av/r2/logs/va_*-a-*.out`: no line differs): a session of one window
  writes what it wrote.
- **Its tab and window probes** (`logs/vdtabs-n1.out`, `vdwins-n1.out`): 15 and 9 SAME, none
  DIFFERS.
- **The reading's roads, whole** (`probes/rb_roads.tcl`, `logs/rbmore-n1.out`; the three
  roads of Tools > `Insert text` left out, whose replay stands at the modal form): 38
  verdicts, 36 SAME at the end and after the Delete key. DIFFERS: `typedstart_in_move_put`
  (ruling 4: left) and `freeend_drag` (older, the drag's own comment line: the reading's
  table). RAISED: `menu_symbol_esc` and `menu_symbol_put` (the probe names the entry
  wrongly: the reading's void runs) and `typed_text_cancel_then_click` (its fresh xschem
  stood at the modal form; the session's lines of that road are `xschem select_at`,
  `xschem place_text`, `xschem select_at`: the typed door's line took the mark off).
- **Tools > `Insert text` picked in the menu** (`probes/rb_roads.tcl`, road
  `menutext_session_formcancel`, `logs/rbmenutext-n1.out`): V1 clicked, the entry picked,
  the form cancelled. The file holds `xschem select_at ...` and `xschem place_text` (the
  door's line: no line of a start); nothing is selected at the end; given again in the
  xschem that wrote it: SAME. The fresh xschem stands at the modal form (not read).
- **The user's form, real keys and a real pointer** (`user/`, the reading's scripts copied;
  the start line `./sky130A/run.sh <a scratch copy of the bench sheet> --norecent`, a copy
  of the user's settings in a throwaway home; each log given again in a second fresh xschem
  by the entry Tools > `Replay action log...`, then the real pointer on V1, the real Delete
  key, the real `u`): seven roads at 1920x1080 and at 1366x768 (`i`, `t_put`, `t_cancel`,
  `paste_esc`, `label_esc`, and this pass's two, `l_form_esc` and `tbar_text_cancel`), a
  session and its replay each (`sh usum.sh` reads them; `logs/user-fin.txt`): in all
  fourteen the session and the replay agree at the end, after the Delete key and after `u`
  (what is selected, the devices, the texts, the wires, what is in hand; the forms that are
  up are printed, not compared); no run raised and none left a file beside the sheet. The
  lines of the two new roads: the click, `xschem add_wire_label` (the key's own line), the
  start's line; and the click, the start's line. **Seen there, older:** the replay of
  `l_form_esc` ends with the form Add Wire Label open and the keyboard in its name field
  (the key's line opens it and no line closes it), as the replay of `i` ends with the form
  `Create Instance` open (issue 2303's Limit and card 5): a sentence is added to that Limit;
  not cured, no row. The stage at the small screen was cut short after four roads for the
  machine's load (a switch file my launcher reads; no process stopped) and its other three
  roads were run from the family's list, right after the suite.
- **The family** (`logs/family.txt`; `plan_fam.txt` is the list): part 2's lists (67 suites
  on three arms, 47 and 24 on `--logdir`), the suites of `tests/headless` that name what this
  pass touched and were in no list (`fam_extra.txt`, by `/usr/bin/grep -rl` for
  `add_wire_label`, `addlabel::`, `place_text`, `ToolInsertText`, the detach of a tab,
  `log_action -reset`: nineteen, on `--logdir`), and the reading's list of suites that read
  the log and name an `unselect_all` line (`fam_reader21.txt`, on `--logdir`). **299 runs:
  289 PASS, 8 SKIP, 1 FAIL, 1 NORESULT** (`sh sum.sh`). The eight are the eight of part 2's
  family (suites that skip themselves on an arm: `test_placement_wire_gate` on the display
  and on `--logdir`; `test_drag_keeps_selection`, `test_gesture_end_log`,
  `test_paste_at_log`, `test_rdw_keys_1245`, `test_rotmove_drop_log`,
  `test_sympin_drop_log` on `--nogui`), and the two reds are part 2's two: `test_altf5_ciw`
  (FAIL) and `test_action_log_libmgr` (NORESULT, exit 1) on `--logdir`, not registered, red
  on the build of before the batch too (part 2's F5). The runs this pass adds to part 2's
  272 all PASS. The list was run in an order of its own (the suite first, then the suites
  nearest to what changed on `--logdir`, where the log is on; the two other arms pass
  `--nolog`, and `start_let_go_note()` does nothing with no log): `plan_fam.txt` is the list
  as run, `plan_fam_299.txt` as first written.
- **By hand**: `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15a`: the two
  lists have no duplicate and no stray entry and the quiz bank is complete (this pass adds
  no suite and no question). `tclsh tests/headless/issue_stamp.tcl` after each edit of the
  issue file: `ISSUE-STAMP: ok (0 problems)`; the stamp's `tree=ee873322f` is an ancestor
  of the user's branch (`git merge-base --is-ancestor`, rc 0). `make -q -C src`: rc 0 after
  the last build. `git status --porcelain`: the seventeen ` M` lines of part 2 and no other
  (this pass adds no file to the tree). `CLAUDE.md` is not changed.
- **After the last edits** (a sentence of the issue file's Limits; the comment in `save.c`):
  `test_issue_stamp`, `test_snprintf_fmt_1608` and `test_selflog_grep_guard` once more on
  `--nogui`: ALL PASS (102, 48, 392 checks; `logs/z-*.out`).
- **Points 96 and 118**: `/usr/bin/grep -rn` over `tests/` and `src/startup_quiz_bank.tcl`
  for what I respelled or moved: `start_let_go` (the stub of `test_snprintf_fmt_1608`,
  whose function keeps its name and arguments; the bank's proof quotes the call in
  `src/callback.c`, not changed), "EVERY window's mark" and "every window's mark" (part
  2's receipt alone), "before the next line of the log" (this suite's head comment and the
  quiz question's `why`: both about one window, still true; the spec's sentence is
  reworded). No suite reads a sentence of the issue file.
- **NOT run**: the full regression (not a builder's).

## Every choice built that the rulings do not spell out (point 115); each is a confirm card

| what was asked | what I built | the other option |
|---|---|---|
| "a mark that no line of its own window follows is not written" | a line of another separate window takes the mark OFF (it does not wait for a later line of its own window) | let it wait: the start's line would then stand after lines the replay read in the other window |
| the three window scenarios "replay as the checkpoint does" | no line either where another separate window wrote the log's LAST line before the start (issue 2303's card 9): the third scenario (`win_two_marks_no_line_between`) needs it, because there the start's own window does write the next line, and that line was read in the other window | the rule's words alone ("a line of its own window"): that scenario then differs from the checkpoint |
| a Waveforms window | it is no window of this rule: a line written while it is the current context counts as a line of the window that wrote before (card 10), so a session of one sheet and its Waveforms window logs as it did. Read in the code (`wave_viewer`); NOT driven | as any separate window: a report line of the Waveforms window between a start and the sheet's next line would take the mark off |
| "at xschem's end the line is written only for the window that wrote the log's last line" | also where NO window wrote a line yet, or the window that did is closed (a session of one window whose selection came with no line must end as it did: row L9) | nothing there |
| ruling 2, "an unmarked start ... is marked too, or named in the Limits" | `add_graph` and `add_image` are left unmarked and named in the Limits (card 11): each is reached by its menu entry alone, which writes the command's line | mark both arms as the two others |
| ruling 2, where the mark is made | in the command's arm (`place_text`, `add_wire_label -place`), so every door to the command is followed, and a door that writes the command's line takes the mark off | at the button and in the form's Tcl (a Tcl proc of the product changed) |
| ruling 6, "one line" | in `start_let_go_scope()`: an event of the drawing area ends a door's COMMAND, not only its question (card 12). It errs to one line more where a door's command waits while the pointer moves over the sheet before it lets the selection go (read, not driven) | in `start_let_go_due()` (a line ends it): built first and taken out, it did not cure the row's case (no line follows the `-reset` there) |
| rows for ruling 1 | five (X5 to X9): the ruling asked for the one that crosses back | one |

## Join (what this pass changes in the join section of part 2)

- **`src/save.c`**: `start_let_go_due()` is rewritten in place (one block, after
  `hand_start_in_log()`, as before); `start_let_go_at_end()` is new; `start_let_go_scope()`
  has one line changed. The rule reads two fields of a window's context that other items
  own: `top_path` (empty: a tab of the main window) and `wave_viewer`.
- **`src/xinit.c`**: `xwin_exit()` calls `start_let_go_at_end()`. `switch_tab()` and
  `switch_window()` are still NOT touched; the sentence of part 2 "the mark of a tab that is
  left is brought out by the next line of the log, whoever writes it" now holds for a line
  written from a TAB only.
- **`src/scheduler.c`**: the arms `add_wire_label` (`-place`) and `place_text` have the one
  call more, each right before the arm's `unselect_all(1)`.
- **`src/util.c`, `src/callback.c`, `src/actions.c`, `src/paste.c`, the quiz bank,
  `tests/run_regression.tcl`, `tests/headless/test_snprintf_fmt_1608.tcl`**: not changed by
  this pass.
- **Items O and W** (second half: `switch_tab()`, `switch_window()`, `callback()`): a writer
  of the log's file that either adds asks `start_let_go_due()` as before. If one of them
  makes the pointer's crossing between two windows write a line, the limit "Two separate
  windows" can go: the test is `start_let_go_own()` alone. Rows X5 to X9 are run in the
  merged copy (they read `top_path` through `Detach to window`).
- **Item S** (`::menu_invoke_logged`): as part 2 says; and Tools > `Insert text` now leans
  on the same two calls (its start is marked in the command): driven once by a probe (below),
  no row.
- **For the other tree**: the rule is six calls (part 2's five and `start_let_go_at_end()`
  in the function that ends xschem), and two more starts carry the note. Where that tree has
  a window kind of its own, `start_let_go_tab()` is the one place that says which windows
  share a tab bar.

## Not driven (point 121)

- Two separate windows: only a tab taken out by `Detach to window`, the crossing given as
  the window's Enter event by `xschem callback`, never a real pointer moved between two
  windows; the window interface (`tabbed_interface` off) not at all; three windows not.
- A Waveforms window beside the sheet: read only.
- A separate window closed after it wrote the log's last line: `start_let_go_last` is then
  compared with the open contexts by address and never read through (read). A later window
  that is given the same address before any line is written would be taken for it: not
  driven, and I found no road to it (a new tab and a detach write their own line first,
  `xschem new_schematic create` and `xschem new_schematic detach`; the window interface
  not driven). The closing read found two: a Waveforms window opened after the close, and
  a window a script made in the window interface; the start's line was lost there. The
  pointer is gone since the second repair pass.
- The form Add Wire Label with real keys: the road `l_form_esc` (a name typed, Escape on
  the sheet) at both screen sizes; its put-down on a wire, its Close, its window's corner,
  `u`, and the form opened by its menu entry only by `xschem callback` and the form's own
  procs (the suite's rows), or not at all (Close, the corner, `u`, the menu entry).
- The toolbar's Insert Text with a real click: the form's Cancel only; a text typed and
  given up, and put down, by the suite's rows (`invoke`).
- Tools > `Insert text` and a typed `xschem place_text` on a real display with the pointer
  moved over the sheet while the form is up (the Limit "A door that begins and never asks").
- The image's menu entry with a file chosen (cancelled only).
- The family's runs that the cut left (above): on no arm.

## About my own runs

- **Time**: begun 10:29:07; the last chain ended 13:34:13 and the last build 13:34:32 (by
  `date`). The guard made my starts wait 5641 s in all, about 94 minutes (the load of other
  sessions was 14 to 19 for most of the time from 12:00 to 13:07, and at times before); summed from the lines the
  guard printed, as I noted them, because a later run of the same name writes over its
  `.guard` file.
- **One start at a time**: each chain is one script whose starts follow one another. Beside
  a running chain I ran only `tclsh` (the stamp check, the list check, `info complete`),
  `sh -n`, `python3` on my own scripts, `ps` and greps: no xschem, no build.
- **No `kill`, no stop of a task.** One run stood: the fresh xschem of the road
  `typed_text_cancel_then_click` (`rbmore`) at the modal form `Enter text`, ended by its own
  `timeout 150`; the chain's last run (Tools > `Insert text` picked in the menu) stands
  there by design and ended the same way (its session wrote `xschem select_at ...` and
  `xschem place_text`: the door's line, no line of a start).
- **The plan changed while the chain ran**, with no process stopped, because the guard let
  a start through only every few minutes: the family's list was put in another order
  before its loop opened it, and twice more in the part the loop had not read (the same
  lines, the same bytes, written in place); the user's-form stage at the small screen was
  cut short by a switch file that my launcher reads, and its last three roads were run from
  the list. Nothing was left out in the end.
- **Litter**: my scratch build `bld/` and my own `/home/analog/t15/a/Xschem.log*` are
  removed by their whole paths. Not touched: `/tmp/Xschem.log*` (the newest is still
  `/tmp/Xschem.log.5` of 14 December), every `/tmp/xschem_emergencysave_*` (114 are newer
  than my start: the suites of the emergency save make them, and other sessions' runs; I
  cannot tell them apart and removed none). No `*~.sch`, `*~.sym` or `untitled*.sch` is
  left in the copy; `tests/headless/.scratch` is empty; `git -C /home/analog/g15base status
  --short` is empty; `user/sheet` holds the sheet alone.

# Part 2, the second repair pass

Builder's receipt of the second repair pass, written 15 December 2026 (begun 15:33:38 by
`date`). On top of part 2 and its first repair pass (both uncommitted on the checkpoint
`2bbd39053`); nothing is committed. Built on the driver's rulings on the closing read
(`/home/analog/gbs15/R15/rulings15_A2c.md`: rulings 1 to 5; ruling 6 is one Limits line;
rulings 7 to 9 are not this pass's). Folder of this pass: `/home/analog/gbs15/R15/A/r3/`
(`logs/`, `probes/`, `user2/`, `user3/`, `ld/`).

**C functions changed** (no Tcl proc of the product is changed; `src/save.c` alone):

| name | what changed |
|---|---|
| `start_let_go_own()` | takes no window any more: 1 when NO open context is a separate schematic window (a non-empty `top_path` and no `wave_viewer`) |
| `start_let_go_due()`, `start_let_go_at_end()` | ask that one test once; every mark that is asked is taken off, as before; nothing is noted about who writes |
| `start_let_go_last` | GONE, with the two places that set or read it |
| the long comment over `start_let_go_note()` | the bullet "WHOSE LINE BRINGS A MARK OUT" is replaced by "WHERE A MARK HAS ITS LINE" |

**Other files:** `tests/headless/test_put_down_selects_2303.tcl` (rows X7 and X9 turned; new
rows X10 to X14 and four rows G-menu-text; the helpers `wave2303`, `end2303` with the second
window's selection, `road2303` with a road's own settings; the head comment), the issue
file (`doc/claude/issues/2303-*.md`: "Tabs and windows", the Limits "Two separate windows",
"A door that begins and never asks", a new Limit on a toolbar button pressed while a menu
entry's form waits, "Not followed", the sentence under the table of the starts, open points
4 and 7 to 12, each with how to undo it; `open=12` as before),
`doc/claude/specs/action_logging.md` (one sentence), `doc/claude/TEST_LESSONS.md` (the
entry on two windows), this receipt (three sentences of the two sections above, and this
section). Not changed: every other C file, `src/xschem.h`, the quiz bank,
`tests/run_regression.tcl`, `NUMBERING.md`, `test_snprintf_fmt_1608.tcl` (the function it
stands in for keeps its name and its argument), `CLAUDE.md`.

## Ruling 1: red first, then the rule

**Red on the copy as it stood** (15:36 to 15:37, before a line was changed; the binary's
md5 `7c86996f…`, the one of the first pass's last build; `logs/red.txt`, `logs/w3-a0.out`,
`e3-a0.out`, `v6-a0.out`), the closing reader's three scenarios by its own probes:

| scenario | the file's last lines | the log in a fresh xschem |
|---|---|---|
| `worse_Ay_markA_Ay_winB_delete` | `set enable_stretch 1`, `xschem unselect_all 1 start`, `set enable_stretch 0`, `delete` | the second window's text `hello1` STAYS (the session deleted it) |
| `end_Btext_Ay_markA` | `set enable_stretch 1`, `xschem unselect_all 1 start` | the second window's text is not selected (the session's is) |
| `wave6_closed_lastB_viewer_markA_Adelete` | `new_schematic destroy .x1.drw` (no line of a start) | V1 still selected, the Delete key takes it (11 devices; the session 12) |

**The rule in the code.** `start_let_go_own()` answers 1 only when no open context (the
current one and every entry of `get_save_xctx()`) has a non-empty `top_path` without being
a Waveforms window (`wave_viewer`). `start_let_go_due()` and `start_let_go_at_end()` ask it
once and take every standing mark off, written or not. Tabs (an empty `top_path`) are as
they were: every tab's mark is asked before every line. Nothing a change of tab, a detach
or a close writes is touched; `switch_tab()`, `switch_window()` are not touched.

**After** (the same three; `logs/w3-n1.out`, `e3-n1.out`, `v6-n1.out`): no line of a start in
the first two, and the fresh xschem deletes the text / has the text selected, as the
session; in the third the line is the log's last, nothing is selected in the fresh xschem
and the Delete key takes no device (12 and 12).

## The measure: two windows against the checkpoint, one window against the copy before this pass

The checkpoint's binary is the first reader's (`/home/analog/gbs15/R15/Av/r2/bld/xschem.ck`,
the one the closing read used; it holds no `unselect_all 1 start` string; I built none).
"The file's lines" are the `lines {…}` record a probe prints for each scenario (the session
log's live lines of that scenario, the pick word apart); `cmp.py` of the pass's folder
compares two runs of one probe scenario by scenario, the scratch folder's own name apart,
the file's lines alone or every record of the scenario (the session's end, the fresh
xschem's end, both after the Delete key).

**Two separate windows, the copy after this pass against the checkpoint's binary** (the
same probe on both; the checkpoint's runs are the closing read's `Av/c2/logs/w2-ck.out`,
`w3-ck.out`, `e3ck-u.out` and, for the window interface, my own `logs/w3wi-ck.out`,
`w2wi-ck.out`):

| probe | interface | scenarios | with a second separate window open when the start is asked | of those, the file's lines the checkpoint's | every record the checkpoint's |
|---|---|---|---|---|---|
| the first reader's `w2_marks.tcl` (`logs/w2-n1.out`) | tab bar, `Detach to window` | 17 | 9 (`win_*`) | 9 | 9 |
| the same steps, `w2wi.tcl` (`logs/w2wi-n1.out`) | window interface | 9 | 9 | 9 | 9 |
| the closing reader's `w3_more.tcl` (`logs/w3-n1.out`) | tab bar | 17 | 13 | 13 | 13 |
| the same, `WININT=1` (`logs/w3wi-n1.out`) | window interface | 16 | 12 | 12 | 12 |
| the closing reader's `e3_end.tcl` (`logs/e3-n1.out`) | tab bar, xschem's end | 5 | 5 | 5 | 5 |

**0 scenarios differ from the checkpoint with a second window open** (48 scenario runs).
The scenarios that differ from the checkpoint, each by the one line `xschem unselect_all 1
start`: the six `tab_*` of `w2_marks.tcl` (one window with tabs), `one_markA_descend_back_
click`, and the three in which the second window is CLOSED before the start
(`closed_lastB_markA_Aclick`, `closed_lastB_markA_Adelete`, `closed_lastB_typeddestroy_
markA_Aclick`, with the tab bar and with the window interface): one window again, the line
is written, as the first pass has them (`closed_lastB_markA_Adelete` is the one whose
replay is better than the checkpoint's: nothing selected, the Delete key takes nothing).

The `closed_*` scenarios with a separate schematic window open at that moment, where no
line is written now: `closed_markB_then_Aclick` (the mark is the closing window's own, and
that window is still open when its `destroy` line is written: one line fewer than the first
pass, the checkpoint's file; the replay ends as the session); `closed_lastB_newC_markA_
Aclick` (a new window by `+` and `Detach to window` after the close: no line, as the first
pass); `closed_lastB_bareC_markA_Aclick` with the window interface (a window a script made
with no line: no line now by the rule; the first pass lost it natively and wrote it under
valgrind).

Against the copy before this pass, the same five probes differ in: the three `worse_*`
(the line is gone, the text is deleted in the replay as in the session), `closed_markB_
then_Aclick` (above), each with the tab bar and with the window interface, and `win_two_
marks_then_end` (its one line more is gone: the checkpoint's file).


**One window, the copy after this pass against the copy before it** (the first pass's and
the closing read's runs on the binary of before this pass; every record of every scenario):

| what | runs | records that differ |
|---|---|---|
| the first reader's 90 roads in 4 ways (`va_roads`, `va_roads2`, `va_next`, `va_roads4`; `persistent_command` on and off, the fresh xschem without and with a display) | 16 runs, 360 verdicts | 0; no verdict DIFFERS at the end or after the Delete key, none RAISED |
| its tab probe `vd_tabs.tcl` and its window probe `vd_wins.tcl` (put-downs, no start given up) | 5 and 3 scenarios | 0 |
| the eight `tab_*` scenarios of `w2_marks.tcl` (the seven the second reading counted and the one it called void) | 8 | 0 |
| the two doors' roads of the first pass (`rb_roads.tcl`: `key_l_form_*`, `tbar_text_*`, `order_t_formcancel_then_click_RD`) | 8 roads | 0 |
| rows X1 to X3, and every row of the suite that this pass did not turn | the suite on three arms | green as before |
| one sheet and a Waveforms window (`v3_wave.tcl`, six scenarios) | 6 | 1: `wave_markS_newtab_close_sheetline` (below) |


## A Waveforms window

A line written from a Waveforms window with a mark waiting on the sheet, measured on the
copy before this pass (the closing read's `wave_markS_addgraph_sheetline`, `Av/c2/logs/
v3-a.out`) and after it (`logs/v3-n1.out`): the same four lines, `select_at V1`, `xschem
unselect_all 1 start`, `wviewer::add_graph <key>`, `select_at RD`: the mark's line comes out
right before the Waveforms window's line; the fresh xschem runs past that line (it has no
such viewer) and ends with RD selected, and the Delete key takes RD, as the session. Pinned
in row X13 (the wave suites' fixture viewer, no simulator; the row reads that the context
in front IS a Waveforms window when the line is written).

**The one difference in a one-window session**: `wave_markS_newtab_close_sheetline` (V1
clicked, the viewer opened, `t` cancelled on the sheet, `wviewer::new_subwin` and
`close_subwin` in the viewer, RD clicked). Before this pass the file had NO line of a
start there (the closing read's F7, second road: a report line of the viewer's opening had
made the viewer "the window that wrote the log's last line"); now the line stands before
`wviewer::new_subwin`, as part 2's code had it, and the fresh xschem ends as the session.
The other five scenarios of that probe are record for record what they were.

F7's first road (`wave6_closed_lastB_viewer_markA_Adelete` of `v6_wave.tcl`,
`logs/v6-n1.out`): every record is the one of the closing read's run on part 2's binary
(`Av/c2/logs/v6-p2.out`): the line is written, nothing is selected in the fresh xschem, the
Delete key takes no device. Row X12.

The context that is about to become a Waveforms window counts as a schematic window from
its making until `wviewer::open` marks it: a mark asked by a line written in that instant
has no line. Nothing is built for it; the issue's Limit "Two separate windows" says it.
Not driven on this rule.


## The real pointer

The closing reader's two-window road `w3` in the user's form (its scripts copied into
`user3/`; the start line `./sky130A/run.sh <a scratch copy of the bench sheet> --norecent`,
a copy of the user's settings in a throwaway home, REAL pointer motion, clicks and keys by
XTEST on a private Xvfb 1920x1080 under openbox): V1 clicked; a second window (the `+` and
`Detach to window` invoked by the script, the window placed by the script); the real
pointer into it, `t`, `hello`, OK, a real click; the real pointer back into the first
window, Alt-Down, `t`, the form's Cancel, Alt-Up; the real pointer into the second window;
Delete. The file now (`user3/lines/w3-a-1920.txt`): `select_at 240 -290`, `new_schematic
create`, `new_schematic detach .x1.drw`, `text -40 -60 … hello … selected`, `set cadsnap
5`, `set cadsnap 10`, `delete`: the closing read's file less the one line `xschem
unselect_all 1 start`. Given again in a second fresh xschem through Tools > `Replay action
log...` (the door answered 1): **the second window's text is deleted, as in the session**,
and `u` with the real pointer in the second window brings the deleted text back, as the
session's `u` (before this pass: the text stayed, and `u` took its put-down back). V1 is
still selected in the first window of the replay (the older limit). The same road with the
window interface (`WININT=1`: `tabbed_interface` off, the second window by a typed `xschem
new_schematic create`): the same file without the `detach` line, and the same replay: the
text is deleted, `u` brings it back (`user3/logs/s-` and `r-wi-w3-a-1920.txt`).

**The user's form, as before this pass** (the first pass's scripts copied into `user2/`;
the same start line, real keys and a real pointer, each log given again in a second fresh
xschem through Tools > `Replay action log...`, then the real pointer on V1, the real Delete
key, the real `u`): the key `i` with two symbols put down and Escape, `t` put down, `t`
cancelled, the net label key (Alt-Shift-L) given up, each at 1920x1080 and at 1366x768,
sixteen starts. The eight files of the sessions' lines are byte for byte the first pass's
(`cmp` of `user2/lines/*.txt` against `/home/analog/gbs15/R15/A/r2/user/lines/`), and the
summary of each road (the end, after the Delete key, after `u`: the session against the
replay) is line for line the first pass's (`logs/usum-before.txt`, `logs/usum-n1.txt`):
same, same, same on all eight; no run raised, none left a file beside the sheet.



## Ruling 2 (no code): Tools > `Insert text` with the pointer moved while its form waits

The suite's stand-in for the form `Enter text` moves the pointer over the sheet once while
"the form waits" (`::MOVE2303`: one motion event of the drawing area given from inside the
stand-in, where the real form waits with no grab), then answers as the form closed with
nothing typed. Rows `G-menu-text-sel-moved-formcancel-p1` and `-p0`: V1 clicked, the entry
picked in the menu bar, the pointer moved, the form closed: the file holds the click's
line, `xschem unselect_all 1 start`, `xschem place_text`; the three lines given again in a
fresh xschem with a display (the form answered there as in the session) end with nothing
selected and the Delete key takes nothing, as the session. The controls
`G-menu-text-sel-formcancel-p1` and `-p0` (the pointer at rest): the click's line and
`xschem place_text`, no line of a start. All four are green on the copy as it stood (the
ruling changes no code): they pin what is. The papers say it now (the issue's sentence
under the table of the starts, the Limit "A door that begins and never asks", "Not
followed").

## Rulings 3, 4, 5 and 6

- **3 (papers)**: the comment over `start_let_go_note()` says the rule and nothing of who
  wrote; issue 2303's "Tabs and windows", its Limit "Two separate windows", its open point
  4; `doc/claude/specs/action_logging.md`; the two sentences of this receipt (the table of
  part 2's functions; "I found no road to it"), and a note at the head of the first repair
  pass's section that its window rule is replaced; the `TEST_LESSONS.md` entry (the pair is
  now the row where no line may be written, a second window open, and its control, the
  second window closed; and why a click's line between the crossing and the start hides
  the fault).
- **4 (the cards)**: each of issue 2303's open points 7 to 12 says how to undo it. Point 7
  is now what is left of it (with tabs every tab's mark is asked before every line); point
  9 is the rule of ruling 1 with the reading's way (i) as the other option and its cost;
  point 10 says how a Waveforms window is told and names the instant before.
- **5 (rows)**: below; no more than the rulings name, and the two controls X11 and
  G-menu-text-sel-formcancel.
- **6**: one Limits line in the issue file (a start made by a toolbar button while a menu
  entry's form waits: read, not driven).

## Rows, and how each was seen red (point 122)

The suite with the new rows on the binary that was still the first pass's, after
`src/save.c` was edited and before `make` (`logs/s2303-old-logdir.out`, with the session
log): **5 FAILED (280 passed)**: X7, X9, X10, X12, X14. After `make`
(`logs/s2303-n1-logdir.out`): ALL PASS (285 checks).

| row | on the binary before | what it is |
|---|---|---|
| X7 (turned) | RED | a second window open, the start's own window wrote the last line and writes the next: no line (it asked for the line before) |
| X9 (turned) | RED | the same at xschem's end: no line (it asked for the line before) |
| X10 | RED | the closing read's `worse_Ay_markA_Ay_winB_delete`: both lines of `y`, no line of a start, the text deleted in the fresh xschem as in the session |
| X14 | RED | `end_Btext_Ay_markA`: the log ends with the line of `y`, and the fresh xschem has the second window's text selected as the session's end |
| X12 | RED | the last writer closed by its corner, a Waveforms window opened, a start given up on the sheet: the line is the log's last, and the Delete key takes no device in the fresh xschem, as in the session |
| X11 | green | control: the second window closed by its corner, then the start and a click: the line stands between the close's line and the click's. Red on a rule that never writes the line again once a second window was open |
| X13 | green | pins what a one-window session does: a line written from the Waveforms window brings the sheet's mark out right before it; the fresh xschem ends as the session |
| G-menu-text-sel-moved-formcancel p1, p0 | green | ruling 2: pins both lines and the replay's end (no code changed) |
| G-menu-text-sel-formcancel p1, p0 | green | its control: one line with the pointer at rest |
| X5, X6, X8 | green | as they were (no line with a second window open); the words of X6 and X8 no longer name who wrote |

## What I ran

Every start behind the one guard as the left side of the start's own `&&`, niced, off the
user's screen (a private Xvfb with openbox), with `TMPDIR=/home/analog/t15/a`: `run.sh`,
`user2/run_user2.sh`, `user3/run_user3.sh`, and the chains `red.sh`, `c1.sh`, `c2.sh`,
`c3.sh` (each one script, one start after the other). Logs: `logs/`, `user2/logs/`,
`user3/logs/`.

- **Build**: `nice -n 15 ionice -c 3 make -C src` in the copy once, after the rows were
  seen red (`logs/mk-r3.txt`: rc 0; `save.c` alone compiled, no warning in it; the other
  objects are the first pass's, whose build had the five warnings of the checkpoint's:
  `actions.c`, `util.c`, three in `token.c`). `make -q -C src`: rc 0. No scratch build.
- **The issue's suite**: on the binary that was still the first pass's, 5 FAILED (280
  passed); after `make`, `--logdir` ALL PASS (285 checks), the display 24, `--nogui` 24,
  the last two with the four `skip:` lines of the rows that need the session log (W, L6 to
  L12, G, X). Not edited after those runs.
- **`test_log_ends_as_session_2241`** on the three arms: ALL PASS (73, 10, 10 checks).
- **The probes** (above): the three red scenarios before and after; `w2_marks.tcl`,
  `w3_more.tcl` and `e3_end.tcl` with the tab bar, `w3_more.tcl` and `w2wi.tcl` with the
  window interface, the last two on the checkpoint's binary too; `v3_wave.tcl`,
  `v6_wave.tcl`; `vd_tabs.tcl`, `vd_wins.tcl`; the 90 roads in 4 ways (sixteen runs); the
  two doors' eight roads.
- **The real pointer**: the road `w3` twice (tab bar, window interface), a session and its
  replay each; the user's form, four roads at two screen sizes, a session and its replay
  each (above).
- **The fences on the three arms** (`logs/first.txt`: 24 runs, 24 PASS; two `skip:` lines):
  `test_issue_stamp` (102, 102, 102), `test_home_isolation` (123, 123, 123),
  `test_startup_quiz` (795, 880, 880), `test_registered_banner_1626` (10, 10, 10),
  `test_snprintf_fmt_1608` (48, 48, 48), `test_own_deselect_line_2278` (9, 9, 38),
  `test_selflog_grep_guard` (392, 392, 396), `test_select_log_1620` (31, 34, 34): the
  check counts of the first pass. `tests/headless/test_action_replay.sh` (it arms itself):
  `RESULT: ALL PASS` (`logs/replay_sh.out`).
- **The closing reader's door roads** (its scripts in `user3/`, real keys and a real
  pointer, each session given again through the Replay door; `sh doorcmp.sh` compares the
  session's file and the summary of session and replay with the reader's records of
  before this pass): fifteen roads at 1920x1080, a session and its
  replay each (thirty starts). Thirteen: the session's file is the reader's line for line
  (the pick word apart) and so is the summary of the session and of its replay. Two differ
  from the reader's records, neither in what xschem writes for the same gesture.
  `l_put_wire`: in my run the real click landed on a wire and the label was put down (the
  file: `xschem add_wire_label`, the put-down's line with `selected`, no line of a start;
  the label selected at the end in the session and in the replay); in the reader's run at
  this size the click missed the wire and the road ended by its Escape. `menu_text_move2_
  cancel` (Tools > `Insert text`, the real pointer moved over a place of the sheet that no
  form covers, the form's Cancel): the same file as the reader's (`select_at`, `xschem
  unselect_all 1 start`, `xschem place_text`); the reader had not given it again, here it
  is: the Replay door answered 1 and the replay ends as the session (nothing selected, the
  Delete key on V1 takes nothing, `u` changes nothing). The two roads at 1366x768
  (`l_put_wire`, `tb_esc`) were NOT run.
- **The family** (`logs/family.txt`; `plan_fam.txt` is the list as run: the first pass's
  list less the suites of the fences, the `--logdir` arm first and in it first the
  suites that open a second window, a new tab or a Waveforms window): **166 runs, all on
  `--logdir`: 163 PASS, 1 SKIP, 1 FAIL, 1 NORESULT** (`sh sum.sh`). The three are the
  three the first pass's family had on that arm: `test_placement_wire_gate` (it skips
  itself there), `test_altf5_ciw` (FAIL, the same row: `un-bound Alt-F5 no longer raises
  CIW`) and `test_action_log_libmgr` (NORESULT, exit 1), the last two not registered and
  red on the build of before the batch too (part 2's F5). The 62 suites that open a second
  window, a new tab or a Waveforms window were run first: 61 PASS and the one NORESULT.
  The loop was ended at 17:26 by a switch file of my own (no process stopped): **127 runs
  of the list were NOT run** (one on `--logdir`, `test_xschem_save_answers_1993`; the 63
  on the display and the 63 on `--nogui`, the two arms that pass `--nolog`, where
  `start_let_go_note()` does nothing).

- **By hand**: `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15a`: the two
  lists have no duplicate and no stray entry and the quiz bank is complete (this pass adds
  no suite and no question). `tclsh tests/headless/issue_stamp.tcl` after each edit of the
  issue file: `ISSUE-STAMP: ok (0 problems)`; the stamp's `tree=ee873322f` is an ancestor
  of the user's branch (`git merge-base --is-ancestor`, rc 0). `git status --porcelain`:
  the seventeen ` M` lines of part 2 and no other (this pass adds no file to the tree).
- **Points 96 and 118**: `/usr/bin/grep -rn` over `doc`, `tests`, `src` and `CLAUDE.md` for
  the sentences of the replaced rule ("wrote the log's last line", "own window wrote",
  "line of its own window", "whose line brings", `start_let_go_last`): what is left is the
  name of row X7 (it says what that scenario does: the start's own window wrote the last
  line and writes the next, and no line is written) and the first repair pass's section of
  this receipt (what was built then; its head says it is replaced). No suite but the
  issue's own names the line of a start; `test_snprintf_fmt_1608`'s stand-in keeps its
  name and argument; the quiz bank's proof quotes `src/callback.c`, not changed.
- **NOT run**: the full regression (not a builder's).


## Every choice built that the rulings do not spell out (point 115); each is a confirm card

| what was asked | what I built | the other option | how to undo it |
|---|---|---|---|
| "no context is open that is a separate schematic window" | asked at the moment the line would be written, of every open context, the one that writes included. So a window that is closed while it is MARKED has no line before its own `xschem new_schematic destroy` line (it is still open then): `closed_markB_then_Aclick` of the closing read writes one line fewer than the first pass, the checkpoint's file, and its replay ends as the session (the window and its selection are gone) | leave the context that writes its own close out of the count | a second argument of `start_let_go_own()` for the context to leave out, given by the close; no row asks for either today |
| a Waveforms window "does not turn the line off" | also a mark made in a Waveforms window's OWN context (if a start there can let a selection go: read, not driven) is under the one test: it has its line where no separate schematic window is open. The first pass wrote none for it where a tab wrote the log's last line | no line for a mark of a Waveforms window | in `start_let_go_due()` and `start_let_go_at_end()` skip a marked context whose `wave_viewer` is set |
| rows of rulings 1 and 2, "no more" | two controls more than the rulings name: X11 (the second window closed by its corner, then the start: the line is written; the pair of the lesson without a Waveforms window) and `G-menu-text-sel-formcancel` (the pointer at rest: one line) | the rows the rulings name alone (X12 is then the only row with the line written after a close) | delete the two `check` calls; nothing else reads them |
| ruling 2's row, "the pointer moved over the sheet while the form waits" | the suite's stand-in for the form gives ONE motion event of the drawing area from inside the form's wait (`::MOVE2303`), then closes the form with nothing typed; the fresh xschem answers the form the same way | the real form with a real pointer (XTEST) in a suite: the closing read drove it by hand (`menu_text_move2_cancel`) | take `::MOVE2303` out of the stand-in and the four rows |
| X12, "a start given up on the sheet, Delete" | the Delete key is pressed AFTER the steps' end marker, in the session and in the fresh xschem (the reading's scenario has it inside the steps, where it writes no line); the Waveforms window is closed before the sheet is read | the Delete inside the steps | move `wkey2303 65535` into the row's steps |
| issue 2303's open point 7 | reworded to what is left of it (with tabs every tab's mark is asked before every line): its words "a line of the start's OWN window ... never a line of another separate window" were the replaced rule | leave the point out (point 9 carries the rule) | the issue file's text alone |
| the checkpoint's binary | the first reader's `Av/r2/bld/xschem.ck` (the first pass's own was removed); taken for the checkpoint's on the closing read's word and on its having no `unselect_all 1 start` string; not built anew | build one from `git show 2bbd39053:src/…` | a build in a scratch copy |


## Join (what this pass changes in the join sections above)

- **`src/save.c`**: `start_let_go_own()` is the one place that decides whether a start's
  line is written; it reads `top_path` and `wave_viewer` of every open context. No other
  file of the product is changed by this pass.
- **Items O and W** (`switch_tab()`, `switch_window()`, `callback()`): if one of them makes
  the pointer's crossing between two windows write a line, the limit "Two separate windows"
  can go by one edit of `start_let_go_own()`; rows X5 to X10 and X14 then turn.
- **Item S** (`::menu_invoke_logged`): not touched. The roads of the join with issue 2327
  (the closing read's table) are the driver's, in the merged copy; the new rows
  G-menu-text press the entry with the wrapper as it is in this copy.
- **For the other tree**: where that tree has a window kind of its own that is no schematic
  window (as the Waveforms window here), `start_let_go_own()` is the place that says so.

## Not driven (point 121)

- **Two windows with a real pointer**: the one road `w3` at 1920x1080, with the tab bar and
  with the window interface, on the copy after this pass. Not at 1366x768; not the roads
  `w1` and `w2` of the closing read (their files held no line of a start before this pass
  either); not on the checkpoint's binary (the scripted probes compare with it).
- **Three windows; a window attached again as a tab; the main window closed while a
  detached one stays**: not driven.
- **A window a script made with the tab bar on**: it is a tab there (the closing read's
  void scenario); with the window interface it is driven (`closed_lastB_bareC_markA_Aclick`).
- **A Waveforms window in the user's form** (Launch ASE-L, Load State, a run): NOT driven.
  What is driven is the wave suites' fixture viewer beside one sheet, by `xschem callback`
  (rows X12, X13; the probes `v3_wave.tcl`, `v6_wave.tcl`).
- **A line written in the instant before a context is marked a Waveforms window** (the
  closing read's second road of F7: a timer's report line inside a viewer's opening): not
  driven on this rule; the Limits clause says what the rule does there.
- **A start made in a Waveforms window's own context**: read only (the second card above).
- **Ruling 2's row with a real pointer**: the suite gives the motion from inside its
  stand-in for the form; the real form with a real pointer is the closing read's road
  `menu_text_move2_cancel`, run again here at 1920x1080 with its replay (above).
- **A descend between the mark and the line**: not driven (ruling 5: not built). By
  reading, a descend keeps the context, and the rule reads no state of its own.
- **A start made by a toolbar button while a menu entry's form waits** (ruling 6 (a)):
  read only; one Limits line.
- **The join with issue 2327**: not mine (the merged copy).
- **Not run**: 127 runs of the family (above); the two door roads at 1366x768; the first
  pass's whole road probe (`rb_roads.tcl` without `ONLY`, 38 verdicts: its eight roads of
  the two doors are run); the window interface on the display and `--nogui` arms of
  anything; the full regression (not a builder's).


## About my own runs

- **Time**: begun 15:33:38; the last chain ended 17:26:37 (by `date`). The guard made my
  starts wait 2821 s in all, about 47 minutes, in 28 waits, the longest 420 s (the load of
  other sessions stood between 13 and 16 for most of the time); summed from the `.guard`
  file each start leaves (`sh sum.sh`).
- **One start at a time**: each chain is one script whose starts follow one another, and
  the next chain was started after the last one's end line. Beside a running chain I ran
  only `tclsh` (the stamp check, the list check, `info complete`), `sh -n`, `python3` on my
  own scripts, `ps` and greps: no xschem, no build.
- **No `kill`, no stop of a task.** No run of mine ended at its `timeout` and none stood at
  a dialog (every chain line says `rc=0`; the one `rc=1` is the suite on the old binary,
  with its five rows red).
- **The plan changed while the chains ran**, with no process stopped: the two door roads at
  1366x768 were set aside by the runner's own switch file (`SKIPLIST`) while the guard held
  every start for minutes; the whole road probe was taken out of the family's script before
  that script was started; the family's loop was ended before its next start by a switch
  file (`STOP_FAM`).
- **My waits**: counted loops of `sleep 10` with a bound, each printing why it stopped;
  the harness moved two of them to the background after 180 s, where each ended at its
  bound. One `sleep 45` in the foreground early on.
- **Litter**: my own ten `/home/analog/t15/a/Xschem.log*` (the user's-form starts write
  their session log into the temp folder) are removed by their whole paths; the folder is
  empty. Not touched: `/tmp/Xschem.log*` (the newest is still the one of 14 December
  15:29), every `/tmp/xschem_emergencysave_*` (4948 entries, none newer than my start).
  No `*~.sch`, `*~.sym` or `untitled*.sch` is left in the copy; `tests/headless/.scratch`
  is empty; `git -C /home/analog/g15base status --short` is empty; `user2/sheet` and
  `user3/sheet` hold their one sheet alone.
- **Disk**: `df -h /mnt/c`: 109G free at my start and at my end; my folder is 3.1M.
- **Permission checks**: none refused anything.
- I wrote only in `/home/analog/g15a`, in `/home/analog/gbs15/R15/A/r3/` and in my temp
  folder. No commit, no copy of a tree, no build outside the copy.
