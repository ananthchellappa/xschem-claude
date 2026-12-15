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
