# R7-X: the editor says so when a text of a symbol cannot be worked out (issue 1972)

Builder of item X, seventh round, 2026-12-07. First pass 17:18 to 18:08 MST; second pass (the
second reader's findings, `/home/analog/gbs15/driver/verify7_X.md`) 18:31 to 19:10 MST. Copy
`/home/analog/g7x` at `ec5d5d852`, not committed. Card `evaluated-text-fails-silently` -> `say`.
Probes and logs: `/home/analog/gbs15/R7/X/` (second pass: `p2/`).

A closing pass (the reader's "Closing read of pass 2") 19:13 to 19:25 MST: section "THIRD
PASS" below; where it differs from "SECOND PASS" (what `text_unworked_list` answers, the
"close all" road) the third pass is the last state.

**This top part, "THIRD PASS" and "SECOND PASS" describe the last state.** The sections after "FIRST PASS"
are the first pass's record, kept for its measurements; where they speak of the record of what
was said (its key, when it is forgotten, a sentence per instance, "said again when the sheet is
come back to") the second pass replaces them.

## Procs and C functions changed or added (full names), last state

C, `src/token.c`:
- `tcl_hook2`: changed (first pass). Reads the return code of its `tclvareval` and keeps the
  failed text in the file-static `tcl_hook2_unworked`. What it returns is unchanged.
- `translate`: changed (first pass), one line after its `tcl_hook2` call.
- `text_unworked_say`: new, static (first pass); CHANGED in the second pass (says nothing for a
  context with window number 0; hands the sheet to the record; reads the three answers of
  `text_unworked_new`; cuts a long value at a whole character).
- `text_unworked_stray`: new, static (first pass).
- `text_unworked_forget`: new (first pass); REWRITTEN in the second pass (an instance, `-1` the
  sheet under a hand's load, `-2` the window).
- `text_unworked_forget_name`: NEW in the second pass, static.
- `text_unworked_hand`: NEW in the second pass (declared in `src/xschem.h`).
- `new_prop_string`: changed (first pass: forget at its top); second pass: two calls of
  `text_unworked_forget_name` after the instance's name is set.
- file-statics `tcl_hook2_unworked` (first pass), `text_unworked_any`, `text_unworked_by_hand`
  (second pass).

C, elsewhere:
- `apply_symbol_prop` (`src/editprop.c`): one call `text_unworked_forget(*ii)` (first pass).
- `load_schematic` (`src/save.c`): second pass: the first pass's call in its `if(reset_undo)`
  block is GONE; one call `text_unworked_forget(-1)` after the sheet's name is set.
- `ask_new_file` (`src/actions.c`): second pass, `text_unworked_hand(1)`/`(0)` around its
  `load_schematic`.
- `xschem` (the dispatcher, `src/scheduler.c`), branches `load` and `reload`: second pass, the
  same bracket; branch `clear`: `text_unworked_forget(-2)`.
- `callback` (`src/callback.c`), the Alt-S reload: second pass, the same bracket.
- `destroy_window`, `destroy_tab` (`src/xinit.c`): second pass, `text_unworked_forget(-2)`
  before their `delete_schematic_data(1)`. THIRD PASS: the same one call in
  `destroy_all_windows` and `destroy_all_tabs` (`src/xinit.c`).

Tcl, `src/xschem.tcl`:
- `text_unworked_new`: new (first pass); REWRITTEN in the second pass (answers 0, 1 or 2).
- `text_unworked_rest`, `text_unworked_list`, `text_unworked_drop`: NEW in the second pass.
  THIRD PASS: `text_unworked_list` CHANGED (an optional argument; the sheet in the window by
  default; the sheet's whole file name in every line), `text_unworked_rest` CHANGED (names
  `text_unworked_list all` when its sheet is not the one in the window).
- globals: array `text_unworked` (`win`, `sheet`, `inst`, `text`, `attr`, `msg`, `brief`,
  `rest`, `count`, `rests`, `idle`), arrays `text_unworked_said`, `text_unworked_names`,
  `text_unworked_more`.

Other files: `src/startup_quiz_bank.tcl` (entry `stray-brace-text-said`, topic `Symbol texts`;
its text corrected in the second pass), `tests/run_regression.tcl` (the suite in `hcases` and,
second pass, in `dcases`), `tests/headless/test_unworked_text_said_1972.tcl`,
`doc/claude/TEST_LESSONS.md` (three bullets at the end of section 4; the second corrected),
the issue file.

## THIRD PASS (closing): the one thing the second pass made

The reader's closing read: `/home/analog/gbs15/driver/verify7_X.md`, "Closing read of pass 2".
Nothing else was changed.

1. **`text_unworked_list` answered for the whole session's record** (one level down: 56 lines,
   52 of sheets no window held). Now, with no argument, it answers for the sheet IN THE WINDOW
   it is typed for (`xschem get window_number`, `xschem get schname`: the record's own key),
   which is what the count line names it for; `text_unworked_list all` answers for every sheet
   on record. Every line starts with the sheet's WHOLE file name, so two sheets of one name in
   two folders are told apart (`<folder>/many/schematic/many.sch: QF7: m=2*{N`). With nothing
   to list it says so, and names the `all` form.
   - The count line's words are still true: for the sheet in the window it reads `... Type
     text_unworked_list here to list them all with their values.` (unchanged; row UT11 compares
     the whole line); for a sheet that is NOT the one in the window when the line is said (a
     block the netlister walked through; a sheet left before the event loop came to rest) it
     reads `... Type text_unworked_list all here to list them all with their values.`
     `text_unworked_rest` runs at idle, outside `translate`, so it may ask `xschem get`.
   - The record of a tab or window goes on the "close all" road too: `destroy_all_windows` and
     `destroy_all_tabs` call `text_unworked_forget(-2)` before their `delete_schematic_data(1)`
     (the context being closed is current there, as in `destroy_window` and `destroy_tab`).
     The record is per window number, so "the last window or tab holding the sheet" is each
     window's own record going with it.
   - NOT changed (not on the list): a sheet replaced in its window by another stays on record
     until that file is loaded there again, the sheet is cleared or the window closes; it shows
     only in `text_unworked_list all`. In the issue's Limits.
2. **The count line without an event loop**: left; said in the issue's Limits.

Rows: **UT15** (both arms): on the top the list is the top's one line, one level down the
block's two, each with the sheet's whole file name; `all` holds more, the other block's two
among them; the count line of a block that is not in the window ends `Type text_unworked_list
all here ...`, the fifty-sheet's `Type text_unworked_list here ...`. Its red is the reader's
`q1.tcl` (56 lines one level down on the second pass); I did not keep the second pass's Tcl to
run it against. **UT16** (display; a `skip:` without one): a second tab on the sheet with the
stray brace has its own record and its own one-line list; after `xschem new_schematic
destroy_all force` nothing of that tab is on record. Seen RED on the second pass's binary
before the rebuild (`p3/pre_disp.log`): `{1 1 1 1 clean.sch}` for `{1 1 1 0 clean.sch}`. UT11's
check of the list now matches the whole file name.

What ran, after the last change (`src/xinit.c` changed: a serial `make -C src`, rc 0,
`p3/build.log`):

- the suite (`p3/final_nogui.log`, `final_disp.log`, `final_logdir.log`): `--nogui` `ALL PASS
  (15 checks)` with three `skip:` lines (UT3, UT14, UT16: they need a display); display arm
  `ALL PASS (18 checks)`; `--logdir` `ALL PASS (18 checks)`.
- the five fences, last, on both arms (`p3/fences_nogui.log`, `p3/fences_disp.log`): `--nogui`
  `test_issue_stamp` 102 checks, `test_home_isolation` 123, `test_startup_quiz` 380,
  `test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10: `RESULT: 5/5 runs passed`;
  display arm 102, 123, 465, 92, 10: `RESULT: 5/5 runs passed`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- NOT run again in this pass: the family, the bytes, the timing, the user's form (the pass
  changed two Tcl procs that run only at idle or when typed, and two forgets at a close).
  `text_unworked_list` typed in the Command window was not driven again in the user's form
  (the reader did on the second pass: its answer is shown there, tag `result`).

## SECOND PASS: what the reader found, what was done

**M1 (the record's key): done.** The record `::text_unworked_said` has one element per window
number, SHEET (its file, `xctx->sch[xctx->currsch]`) and instance name. An instance of another
sheet is said for its own sheet (the netlister's walk through blocks that each hold `Q1`), and
a new instance under an old name is said: `new_prop_string` forgets the name it has just given
(`text_unworked_forget_name`). Rows UT12 and UT13.

**M2 (the preview pane): done.** `text_unworked_say` returns at once for a context whose
`window_number` is 0 (the file dialog's preview pane, the scratch contexts: `assign_window_number`
is called only for a window or a tab). Nothing is said and nothing is noted. Row UT14 (display).

**M3 (no flood; ruled): done.** `text_unworked_new` answers 1 for the first new text of a sheet
since the event loop was last idle (said in full by `text_unworked_say`, and on the status
line), 2 for every other new one of that sheet (noted, not said), 0 for what is on record.
`text_unworked_rest`, run by `after idle`, then says ONE line per sheet that has more:
`... and 49 more on many.sch: QF1, QF2, QF3 and 46 others. Each has a text that is not drawn for a stray { or } in a value. Type text_unworked_list here to list them all with their values.`
(`It has` for one more). What to do is in it: `text_unworked_list` answers one line per text on
record (`many.sch: QF7: m=2*{N`). Once per sheet: the record of a sheet is forgotten only when
a HAND loads it (`text_unworked_hand` around the `load_schematic` of File > Open, `xschem
load`, `xschem reload`, Alt-S), so the way down, the way back up and the netlister's walk say
nothing a second time; a value applied (`new_prop_string`, `apply_symbol_prop`) forgets that
instance. A netlist through blocks: one sentence and one count line per sheet. Rows UT11, UT12.
- Timing of the fifty-text sheet (`p2/fifty.tcl`, private display, two runs each; record
  `p2/fifty.txt`): open, zoom to fit, redraw and `update`: FIRST CUT 63 and 81 ms, 50 lines in
  the Command window, the status line on the LAST (`QF49`); SECOND PASS 20 and 19 ms, 2 lines
  (the sentence and the count line; 8 display lines in all), the status line on the FIRST
  (`QF0`). A redraw afterwards, median of 41: 5.0 and 4.8 ms before, 3.9 and 3.7 ms after.
  (The probe's own line count drops the first line and printed 49 and 1; row UT11 reads the
  Command window on the display arm: one sentence, one count line.)

**LOW 1 (the display arm): done.** The suite is in `hcases` AND `dcases`; it passes on the
display arm and with `--logdir` (below).

**LOW 2 (the resistor through `q`): done.** The quiz question now says what is true (an npn's
`m` through `q`; many such values come with a sheet's file); the issue file says the resistor's
form refuses the value and how else it gets into a sheet (its file, `xschem setprop`).

**LOW 3 (the lesson): done.** The second bullet now says "right after `xschem
apply_properties`", that a selection alone changes nothing and that it is an older defect; the
defect is Open 4 of the issue file.

**LOW 4 (the record at a close): done** for a tab and a window that close (`destroy_tab`,
`destroy_window`) and for `xschem clear`. The "close all" paths were NOT done in this pass
(done in the third pass, above). No row:
`xschem clear` measured by a probe (below), the close of a tab or window read in the code.

**LOW 5 (the cut): done** in `text_unworked_say`: the cut backs up to a whole UTF-8 character.
No row; measured by a probe (below).

**LOW 6 (a second window):** the reader measured it (two tabs each say it once; the probe of
my first pass stalled on the `Already open` question). The issue file's Limits say so.

**Not repaired, written into the issue's Open list as the reader measured them:** Open 2 (the
resistor's missing netlist line), 3 (the refused `ns` and its undo step), 4 (the export right
after the form's `OK`), 8 (a misspelt command, a division by zero), 10 (without a display).

### Rows of the second pass and how each was seen red

| row | what it reads | red |
|---|---|---|
| UT11 (two checks) | fifty texts: one sentence, one count line (its whole text), the status line on the first, the list has fifty, redraws add nothing; loaded again by a hand: the two lines again | red on the unrepaired build (nothing said). On the first cut the same sheet said fifty sentences: `p2/fifty.txt`, `first-cut` lines, and the reader's B1 to B3 |
| UT12 | a netlist through two blocks that each hold `Q1` and `Q2` with the value the top's `Q1` was said for: 2 sentences and 2 count lines; nothing at a second netlist, on the way down, on the way back up | red on the unrepaired build. On the first cut: the reader's C1 to C4 (0 sentences for the blocks) |
| UT13 | a copy is said; deleted and made again under the same name: said again | red on the unrepaired build. On the first cut: the reader's A8 to A10 (silent) |
| UT14 (display) | the preview pane drawing the fifty-text sheet: no sentence, no count line, nothing new in the Command window, the status bar's text as it was | green on the unrepaired build (it never spoke). RED with the guard taken out of `text_unworked_say` (a build made for that and undone; `p2/mut_disp.log`): `{1 1 1 2 clean.sch}`. After that run the row was changed to read the status bar's widget instead of `xschem get statusmsg`, which reads the main window's record and had not moved |

Red runs of the whole suite on the unrepaired build (`XSCHEM=/home/analog/gopw/src/xschem`;
`p2/red_nogui.log`, `p2/red_disp.log`): `12 FAILED (2 passed)` without a display, `13 FAILED (3
passed)` with one (UT1 and UT9 are controls; UT14 is green there).

`ut_paint` now ends with `update idletasks` on both arms: the count line is said when the
event loop is idle, and a script has none otherwise.

### What ran in the second pass, after the last change to the code

A serial rebuild after the last change (`nice -n 15 ionice -c 3 make -C src`, `p2/build2.log`):
rc 0; `src/xschem.h` changed, so everything was compiled. One at a time (`p2/last2.sh`):

- my suite (`p2/final_nogui.log`, `final_disp.log`, `final_logdir.log`):
  `--nogui` `ALL PASS (14 checks)` with two `skip:` lines (UT3, UT14: they need a display);
  display arm `ALL PASS (16 checks)`; `--logdir` `ALL PASS (16 checks)`.
- bytes, on the sheet compared in the first pass (an npn with `m=2*{N`, a resistor with
  `ns=3}`, an npn with `m=4`; `prints.tcl` on both builds, `p2/bytes.txt`): `netlist: same
  bytes`, `svg: same bytes`, `ps: same bytes`.
- full redraws, one round each build (`timing.tcl`, private display, medians of 25,
  `p2/timing.txt`): `gates_sky130` (826 instances) 10.5 ms before, 10.8 ms after;
  `test_comparator` 3.2 and 3.3 ms; 200 npn that all fail 0.99 and 0.91 ms (one sentence and
  one count line now, where the first cut said 200).
- the family (the 46 suites of `family.txt`: the registered `test_netlist*`, `test_sky130*` and
  every other registered suite whose text names `tcleval(` or `translate`), `--nogui`
  (`p2/family_nogui.log`): `RESULT: 41/42 runs passed (4 skipped)`; the 4 are display-only; the
  one is `NORESULT | test_annot_declutter_1244`, the same on the unrepaired build (first pass,
  `declutter_before_nogui.log`).
- the family on the display arm (`p2/family_disp.log`): `RESULT: 46/46 runs passed`
  (`test_startup_quiz`, `test_opa_engine` and `test_sky130_multiplier_shown_1943` among them).
- the fences, LAST, on both arms (`p2/fences_nogui.log`, `p2/fences_disp.log`):
  `--nogui`: `test_issue_stamp` 102 checks, `test_home_isolation` 123, `test_startup_quiz` 380,
  `test_ase_saved_results_1705` 79, `test_registered_banner_1626` 10: `RESULT: 5/5 runs passed`;
  display arm: 102, 123, 465, 92, 10: `RESULT: 5/5 runs passed`.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- the user's form for the fifty-text sheet (`start.sh` with `p2/uf2.tcl`: the user's start, a
  copy of their settings, a scratch copy of `test_bipolar`, openbox; the sheet opened by hand
  with `xschem load`; records `p2/userform_d768.out`, `p2/userform_d1080.out`), the same at
  1366x768 and 1920x1080: ONE sentence (`QF0 on fifty.sch: ...`, in view, 4 display lines) and
  ONE count line (`... and 49 more on fifty.sch: QF1, QF2, QF3 and 46 others. Each has a text
  that is not drawn for a stray { or } in a value. Type text_unworked_list here to list them
  all with their values.`, one line in the product, in view, 3 display lines) in the Command
  window (659x292, mapped); the status line names `QF0` (538 px in a label of 874 px, its
  right end at x=1019 of 1366 and x=1573 of 1920). Three redraws: nothing more.
  `text_unworked_list` answers 50 lines, the first `fifty.sch: QF0: m=2*{N`. A reload (by a
  hand): the two lines again. The open took 52 and 41 ms. No autosave file anywhere.
- LOW 4 and LOW 5 measured without a display (`p2/low45.tcl`, record `p2/low45.txt`): a sheet
  with two such npn: 2 elements on record; after `xschem clear force`: 0, and 0 in the index.
  A value of 162 two-byte letters and a brace: the sentence is 301 characters and the value in
  it ends on a whole letter before the dots.

The full regression was not run (the driver's).

### What changed that nobody asked for (second pass)

- A sentence said by the first cut at every way back up and at every reload of fifty texts is
  gone (ruled). The way DOWN into a block whose sentence the netlist's walk already said is
  silent too (once per sheet).
- A new line in the Command window, the count line, and a new command a designer can type,
  `text_unworked_list`.
- `after idle` is used for the count line: a script without an event loop gets it at its next
  `update` or `update idletasks`; a session without a display that never comes to rest never
  says it (nothing reads it there: Open 10).

### Decisions that are the user's (last state; replaces the first pass's list)

1. **Nothing is drawn in place of the text** (as before); the alternative is a mark (`?`).
2. **The count line names three instances and a command for the rest** (`text_unworked_list`).
   The alternatives: no names; all names; a count on the status line too.
3. **The way down into a block that the netlist's walk already said is silent.** The
   alternative: the way down counts as a hand's load and says the block's lines again.
4. **`u`/`U` bringing a stray value back** says it only when it was not said for that instance
   since its attributes were last applied.
5. **A text that comes out as `?`**, a misspelt command, a division by zero: silent (Open 7, 8).
6. **The engine's line on the terminal at every redraw** stays (Open 6); **nothing is readable
   without a display** (Open 10).
7. **The short form on the status line does not name the sheet** (Open 9).
8. **One sentence per instance and cause**, not per text (the resistors' two texts give one).

### What is left (second pass)

- **LOW 4** for the "close all" paths (above); the record at a closing tab or window was read
  in the code, not measured (`p2/low45.tcl` measures `xschem clear`).
- **The user's form** was driven again in this pass only for the fifty-text sheet (above); the
  npn's `m` through `q` at both screen sizes is the first pass's and the reader's measure, and
  the code on that path changed only in what the record's key holds.
- **Not measured in this pass**: two tabs on one file with the new key (the reader measured the
  first cut: one sentence each; the window number is still in the key); a paste from the
  clipboard and the text-editor door of the attributes (both go through `new_prop_string`:
  read, not run); the file dialog driven by clicks (row UT14 drives the pane's command, as the
  reader did); the library sweep of the first pass was not repeated (the second pass says less,
  never more: a sheet that said nothing still says nothing).
- **The count line needs the event loop to come to rest** (`after idle`): in a script without
  one it waits for the next `update`.
- **The hand's doors**: `xschem load` (row UT7, UT11) and `xschem reload` (the user's form)
  were run; File > Open by clicks (`ask_new_file`) and the Alt-S reload (`callback`) carry the
  same two-line bracket and were read, not run. Any script that calls `xschem load` on a sheet
  counts as a hand: its lines are said again after it.
- **A netlist made in a scratch context** (window number 0) says nothing, with the preview
  pane: both are the same test in `text_unworked_say`. Not measured which runs use one.
- The driver's: the full regression; the join of `src/startup_quiz_bank.tcl`,
  `tests/run_regression.tcl` (two lines now: `hcases` and `dcases`), `doc/claude/TEST_LESSONS.md`,
  `src/xschem.tcl` (four procs), `src/scheduler.c`, `src/actions.c`, `src/callback.c`,
  `src/xinit.c`, `src/save.c`, `src/editprop.c`, `src/token.c`, `src/xschem.h` with the other
  items.

Files (`git status --short`, second pass):

```
 M doc/claude/TEST_LESSONS.md
 M src/actions.c
 M src/callback.c
 M src/editprop.c
 M src/save.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/token.c
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1972-the-editor-says-so-when-a-text-of-a-symbol-cannot-be-worked-out.md
?? doc/claude/left_1915_batch/receipts/R7-X-fix.md
?? tests/headless/test_unworked_text_said_1972.tcl
```

# FIRST PASS (17:18 to 18:08): its record

## "Today", measured first on the unrepaired code (`/home/analog/gopw`, same commit)

The card's "Today" is right. In the user's start (cadence_style_rc, a copy of their settings in
a throwaway HOME, a scratch copy of the bench folder `test_bipolar`, private display,
1920x1080; `start.sh 1920x1080 b1080 uf.tcl /home/analog/gopw`, record
`logs/userform_b1080.out`): click the npn, `q`, `2*{N` in `m`, `OK`: the form takes it, the
status line shows the mouse line, the Command window has no line about it, the sheet draws no
multiplier for the npn. And every row of the new suite that reads a sentence is red there
(below).

## The cause

`translate` puts the attribute's value into the symbol's text; `tcl_hook2` hands the text to
Tcl as `tclpropeval2 {<text>}`. A brace without its partner in the value makes that one word
unparseable (`missing close-brace`, or `extra characters after close-brace`), `tclvareval`
fails before `tclpropeval2` runs, resets the result, and `tcl_hook2` answers the empty string.
The only trace was `tclvareval`'s own `dbg(0)` line on the error stream, at every redraw.

## What changed

Nothing in what is worked out or returned. `tcl_hook2` remembers that the call failed;
`translate` then calls `text_unworked_say`, which

1. finds the attribute of the instance whose value holds a stray brace and stands in the
   failed text (`list_tokens`, `get_tok_value(..., 2)`: the value as held, nothing run);
2. asks `text_unworked_new` whether this window (its window number), instance and cause (the
   attribute and value where found, the failed text otherwise) was said already;
3. says it: `::text_unworked(msg)` and `ciw_echo ... error` (with a display only), and
   `statusmsg_hold` with the short form (also `::text_unworked(brief)`). No box. No `winfo`,
   `wm`, `raise`, `focus` or `tk` anywhere in the path; `ciw_echo` guards itself.

The record is forgotten per instance when its attributes are applied (`new_prop_string`,
`apply_symbol_prop`) and per window when a sheet is loaded for the user (`load_schematic` with
`reset_undo`; the netlister's walk loads with `reset_undo` 0 and forgets nothing).

No Tcl in this path calls `xschem` (the proc's header says why: `translate`'s answer is one
static buffer, live in the caller); `text_unworked_say` copies the failed text first because
`get_tok_value` calls `tcl_hook2`.

## The sentences, as the product prints them

(From the suite's sheets, whose rows compare them whole: UT2, UT10.)

- `QL1 on stray.sch: a text of its symbol cannot be worked out and is not drawn. The value of m, 2*{N, has a brace without its partner: look for a stray { or } there (select QL1 and press q); the attribute itself is kept as typed.`
- status line: `Stray { or } in m of QL1: a text of it is not drawn (see the Command window)`
- brace not in an attribute of the instance: `xd1 on dflt.sch: a text of its symbol cannot be worked out and is not drawn: a brace in it has no partner. Look for a stray { or } in an attribute of xd1 (select it and press q) or in the symbol's text: tcleval(v=7{ )` / `Stray { or } in a text of xd1: it is not drawn (see the Command window)`
- a text of the sheet: `A text of the sheet sheettext.sch cannot be worked out and is not drawn: a brace in it has no partner. Look for a stray { or } in: tcleval(a{b)` / `Stray { or } in a text of this sheet: it is not drawn (see the Command window)`

## In the user's form (`start.sh`, `uf.tcl`; records `logs/userform_a1080.out`, `userform_a768.out`)

The two records named here were taken BEFORE the last change of wording (the whole sentence
then began `Q2: a text ...`; it now begins `Q2 on test_bipolar.sch: a text ...`; the status
line's short form is unchanged). The trial was run again at 1920x1080 after it
(`logs/userform_c1080.out`, "The last runs" below), not at 1366x768. Same at 1920x1080 and
1366x768 (openbox):

- `q`, `2*{N` in `m`, `OK`: one sentence. Status line as above; its label is 874 px wide and
  the text measures 530 px, left edge at x=1035 (1080) and x=481 (768), so it ends inside the
  screen on both. Command window: mapped, 659x292 at +630+401 (1080) and +353+245 (768), the
  line in view, tag `error`, wrap `char`, 4 display lines. No new toplevel. The attribute is
  `2*{N`, the sheet is flagged modified, the title has its `*`, the drawn texts are the bench's
  as before (no multiplier for the npn).
- three redraws and a zoom to fit: still one line.
- **the cure the sentence names, followed**: select the npn, `q` (the field holds `2*{N`),
  `4`, `OK`: `m=4` is drawn, nothing new is said.
- the stray value typed again: said again (2 lines). Another stray value (`a}b`): said (3).
- `u` four times walks the four edits back and a fifth changes nothing; `U` four times walks
  them forward. My change adds no undo step. The first `u` brought `2*{N` back and it was said
  (4 lines): it had not been said since the npn's attributes were last applied. The later
  `u`/`U` that bring a stray value back said nothing more (Limits of the issue file).
- one autosave file beside the SCRATCH copy (the edit, as before); none in the tree's bench
  folder.

A first cut did not say the stray value again after a repair through the form (the form's door
is `apply_symbol_prop`, which calls `new_prop_string` only on a rename): seen in this trial,
cured by the call in `apply_symbol_prop`, row UT6b.

## Rows (`tests/headless/test_unworked_text_said_1972.tcl`) and how each was seen red

Red runs: the suite run with `XSCHEM=/home/analog/gopw/src/xschem` (the unrepaired build and
its Tcl), both arms; logs `red_nogui.log`, `red_disp.log`.

| row | what it reads | on the unrepaired build |
|---|---|---|
| UT1 | a sheet with nothing wrong says nothing; its `m=4` is drawn | green before and after (a control) |
| UT2 | the sentence, the short form, `xschem get statusmsg`, one sentence for the sheet | RED on both arms: `{0 {} {} {}}` |
| UT3 | the Command window holds the sentence once, tag `error` (display arm; a `skip:` without one) | RED on the display arm: `{0 0}` |
| UT4 | three more redraws say nothing more | RED: `{0 1}` without a display, `{0 0}` with one |
| UT5 | held: nothing of the value drawn, `m=4` drawn, attribute and netlist line as typed; the netlist adds no sentence | RED in its last element only (the count); the four held elements read the same before and after |
| UT6 | another stray value said once; a whole value drawn and silent; the first stray value again said again (`xschem setprop`) | RED |
| UT6b | the same through the property form's door (`xschem apply_properties`) | RED; and on the first cut of the repair the user's-form trial showed it (step 5: the count stayed at 1) |
| UT7 | another sheet silent; the sheet opened again says it again | RED: `{0 0 {}}` |
| UT8 | the resistor: one sentence, names `ns` | RED: `{0 0 0}` |
| UT9 | held: a stray bracket draws its text as typed and says nothing | green before and after (a neighbour that must not move) |
| UT10 | the other two sentences (the symbol's own default; a text of the sheet) | RED |

Red run verdicts: `RESULT: 8 FAILED (2 passed)` without a display, `RESULT: 9 FAILED (2 passed)`
with one. The rows read `::text_unworked(msg)`, `(brief)`, `(count)`, `xschem get statusmsg` and
the Command window's text; the exports are read from the SVG file.

## What ran, both arms (`env -u DISPLAY AUDIT_DISPLAY=private tests/headless/run_suites.sh [--nogui]`)

My suite, after the last change (logs `final2_nogui.log`, `final2_disp.log`, `final2_logdir.log`):

- `--nogui`: `PASS | test_unworked_text_said_1972 run 1/1 RESULT: ALL PASS (10 checks)`, one
  `skip:` (UT3, the Command window's line needs a display).
- display arm: `PASS | ... RESULT: ALL PASS (11 checks)`.
- `--logdir` (the action log on, COMMON point 27): `PASS | ... RESULT: ALL PASS (11 checks)`.

The family: the registered suites named `test_netlist*` and `test_sky130*` (10) and every other
registered suite whose text names `tcleval(` or `translate` (36), 46 in all; the list is
`family.txt`. `test_sky130_multiplier_shown_1943` is among them (its MS15 holds what is drawn);
issue 1944 has no suite of its own.

- `--nogui` (log `family_nogui.log`; run BEFORE the last two changes: the forget moved into
  `load_schematic`'s `reset_undo` block and the sheet's name added to the sentence):
  `RESULT: 42/43 runs passed (4 skipped)`. The 4 skipped are display-only
  (`test_annot_show_menu`, `test_calc_pick`, `test_fluid_editing`, `test_rdw_keys_1245`). The
  one that did not pass: `NORESULT | test_annot_declutter_1244 (exit 0 - binary never
  reported)`, and it is the same on the unrepaired build (`declutter_before_nogui.log`,
  `XSCHEM=/home/analog/gopw/src/xschem`): not mine.
- display arm (log `family_disp.log`; it ran while the sentence gained the sheet's name, so
  `src/xschem` was relinked under it at 17:47 and its first suites ran the build without the
  sheet's name; no suite of the family but mine reads the sentence): `RESULT: 44/46 runs
  passed`. The two that did not:
  - `FAIL | test_startup_quiz ... 1 FAILED (464 passed)`, row A9: my question's explanation was
    423 characters against a budget of 420. MINE; trimmed (384); rerun below.
  - `TIMEOUT | test_opa_engine run 27/46 (after 200s)` with the load average at 21 to 36 (it
    passed without a display, 321 checks). Rerun once, below (COMMON point 22).
  Reruns on the display arm, after every change: `PASS | test_startup_quiz RESULT: ALL PASS
  (465 checks)` (`quiz_disp.log`); `PASS | test_opa_engine RESULT: ALL PASS (320 checks)`
  (`opa_disp_rerun.log`; the timeout was the load).

The fences, LAST, after every change (`fences_nogui.log`, `--nogui`):
`PASS test_issue_stamp (102 checks)`, `PASS test_home_isolation (123 checks)`,
`PASS test_startup_quiz (380 checks)`, `PASS test_ase_saved_results_1705 (79 checks)`,
`PASS test_registered_banner_1626 (10 checks)`; `RESULT: 5/5 runs passed`.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

The full regression was not run (the driver's).

## The libraries (the brief: every sheet and symbol, no display, count the sentences)

`sweep.tcl` through `gated_xschem.sh --nogui`; record `sweep_after.txt`. Each file is loaded and
exported to SVG (which works out every text); nothing is saved. Run at 17:29, on the build
before the last two changes (where the record is forgotten; the sheet's name in the sentence):
neither decides whether a sentence is said for a sheet just loaded.

- `xschem_library/`: 1894 files, 6553 instances, **0 sentences**, 0 load errors.
- `sky130A/xschem_libs/` (on the workarea's `library.defs`): 932 files, 6845 instances,
  **0 sentences**, 0 load errors.
- control (a scratch sheet with one stray brace): 1 sentence.
- Coverage limit: 1435 `Symbol not found` lines on the error stream, most from
  `xschem_library/gschem_import` (its symbols are not on the path the sweep set up), so those
  instances' texts were not worked out. The engine's own `tclvareval(): error` line appears
  only for the control.

## Time of a full redraw (`timing.tcl`, private display, two rounds alternating, medians of 25; load average 8 to 9)

| sheet | before | after |
|---|---|---|
| `gates_sky130` (826 instances) | 22.1 ms, 15.3 ms | 15.8 ms, 15.8 ms |
| `test_comparator` (173 instances) | 7.3 ms, 4.7 ms | 4.9 ms, 5.0 ms |
| 200 npn, each with a stray brace (scratch) | 2.2 ms, 1.2 ms | 1.2 ms, 1.2 ms |

(Run at 17:30, before the last two changes; neither touches the path of a text that works
out.) No difference above the spread between two runs of the same build. On the scratch sheet the
200 sentences are said once (`sentences=200`), and the status line holds the last. At the zoom
of that sheet the texts may be too small to be drawn; the cost per failing text per redraw
(a walk over the instance's attributes and one Tcl call) was not isolated.

## Prints and netlist (`prints.tcl`, no display; record `prints.txt`)

- SVG and PostScript of a sheet with an npn (`m=2*{N`) and a resistor (`ns=3}`): the same bytes
  before and after (`cmp`). PDF is made before and after. PNG is not made without a display,
  before and after; with one it was made in the user's-form trial (`shots/a1080_2_said.png`).
- A print says nothing more once the sheet's sentences are said (the zoom to fit that precedes
  it had said them); it goes through the same record.
- Netlist: the same bytes before and after (`cmp`). The npn's line carries `m=2*{N mult=2*{N`.

## Neighbouring states tried (`neigh.tcl`; record `neigh.txt`)

| state | what it did |
|---|---|
| a block one level down (`neigh2.tcl`, no display; record `neigh2.txt`) | a top sheet with `QL1` stray and a block whose sheet holds `QB1` stray: the top says `QL1`'s once; the way down says `QB1`'s once (`QB1 on blk.sch: ...`); the way back up says the top's `QL1` again, once |
| a netlist of that sheet | the netlist holds the `QL1` line, the block's `QB1` line and `.subckt blk`. The FIRST run says the block's sentence once (`QB1 on blk.sch: ...`): the walk works the block's texts out. The status line of the top sheet then reads `Stray { or } in m of QB1: ...` (the short form does not name the sheet). Two more runs with a redraw after each: nothing |
| a read-only sheet (file mode 0444), opened again | said once; no file beside it but the sheet |
| no display | every row of the suite but UT3 (a `skip:`); nothing asks a window |
| the action log on (`run_suites.sh --logdir`) | suite green, 11 checks |
| an unsaved edit on the sheet (the user's form) | the sheet stays modified with its `*`, the attribute as typed; the autosave file is the edit's, as before; saying the sentence writes nothing |
| a symbol opened as a sheet | the sweep opens every `.sym` of the two library trees: 0 sentences |
| 200 instances that all fail (`timing.tcl`) | 200 lines, once; the status line holds the last |
| a second window on the same sheet | NOT measured. `xschem new_schematic create {} <the sheet>` in `neigh.tcl` on a private display did not come back within 25 s and I stopped my own probe by its pid. Not looked into (the already-open question of issue 1954, asked off screen, is a guess). The record is kept per window number (`xctx->window_number`) by construction |

Not tried: a second ASE-L session window, a campaign or `Re-run Point` under way (the item adds
no wait, no write and no window; a run's netlist goes through the same netlister measured
above), a run directory that cannot be written, the autosave off (nothing here writes).

## What changed that nobody asked for

- The status line shows the short form for the few seconds `statusmsg_hold` holds it, in place
  of the mouse line, once per sentence.
- Coming back to a sheet (the way back up, a reload) says its sentences again.
- The first netlist that walks into a block with such a text says the block's sentence, on the
  status line of the sheet in view and in the Command window (with the block's sheet named).
- Any other caller of `translate` whose text is a `tcleval(` with a stray brace (an attribute
  the netlister translates, a floater) gets the same sentence, worded for a text.
- Nothing else: the texts drawn, the prints, the netlist and the evaluation are as they were
  (measured above).

## Decisions that are the user's

1. **Nothing is drawn in place of the text** (as before). The alternative: a mark (`?`) where
   the text stands, on screen and in the prints. Chosen: nothing, the plainest, and the prints
   stay byte for byte.
2. **Said again when the sheet is come back to** (way back up, reload). The alternative: once
   per session per sheet. Chosen: again, since the text is again not drawn on a sheet just
   opened.
3. **`u`/`U` bringing a stray value back** says it only when it was not said for that instance
   since its attributes were last applied. The alternative: forget at every undo step (then every `u` on a sheet with
   such a text says it again).
4. **A text that comes out as `?`** (an error inside the expression) is not said. The card's
   title is the stray brace; saying it there too would speak for annotation texts with no
   result (the bench `test_bipolar` draws two `?` as opened).
5. **The engine's line on the terminal at every redraw** stays.
6. **One sentence per instance and cause**, not per text (the resistors' two texts give one).
7. **The whole sentence names the sheet; the short form does not** (it would not fit the status
   line with a long cell name). After a netlist that walked into a block, the status line of the
   bench names an instance of the block. The alternatives: the sheet in the short form too, or
   nothing said for a sheet that is not in view.
8. **The sentence is worded for the stray brace** ("has a brace without its partner"): every
   failure of this call I could produce is one; the engine's own message (`missing
   close-brace`) is not shown.

## New defects met beside the item (not cured)

- **A sky130 resistor whose `ns` holds a stray brace has NO line in the netlist** (older: the
  same on `/home/analog/gopw`). `prints.tcl`: the sheet holds `QL1`, `RS1` (`ns=3}`), `QL2`; the
  netlist has `XQL1` and `XQL2` and no `XRS1`, before and after, and nothing is said at the
  netlist. The resistor's `format` is itself a `tcleval(` and is worked out through
  `tcl_hook2` in the netlister (not through `translate`), so it comes out empty for the same
  cause. Since this item the sheet, when drawn, says `Stray { or } in ns of RS1: ...`; the
  netlist door says nothing. Not built: the card is about the texts, and the netlist had to
  stay byte for byte. Open 2 of the issue file.
- `xschem print svg` right after the property form's `OK`, with the instance still selected,
  gave an export with none of the sheet's `m=` texts in my first trial (`drawn` without
  `xschem unselect_all`; older, the sixth round's probes unselect first). Not looked into.

## Files (`git status --short`)

```
 M doc/claude/TEST_LESSONS.md
 M src/editprop.c
 M src/save.c
 M src/startup_quiz_bank.tcl
 M src/token.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/1972-the-editor-says-so-when-a-text-of-a-symbol-cannot-be-worked-out.md
?? doc/claude/left_1915_batch/receipts/R7-X-fix.md
?? tests/headless/test_unworked_text_said_1972.tcl
```

(`doc/claude/left_1915_batch/CREW_BRIEF.md` was untracked in the copy as given.) `src/xschem.h`
changed, so `make -C src` compiles everything. `NUMBERING.md` is untouched; number 1972 is used.
`doc/claude/TEST_LESSONS.md` gained three entries at the end of its section 4.

## What is left

- **A second window on the same sheet**: not measured (the probe stalled; above).
- **The netlist door**: a sky130 resistor with a stray brace in `ns` has no line in the netlist
  and nothing is said there (older; Open 2 of the issue file). Not built.
- **The family without a display was run before the last two changes** (the forget moved into
  `load_schematic`'s `reset_undo` block; the sheet's name in the sentence). After them ran: my
  suite on both arms and with the action log on, the fences, the display-arm family (relinked
  under it), and what "The last runs" below lists.
- **The cost per failing text per redraw** was not isolated (the timing sheet's texts may be
  too small to be drawn at its zoom).
- PDF and PNG were not read back as text or pixels; the sweep did not resolve the symbols of
  `xschem_library/gschem_import`.
- The driver's: the full regression; the join of `src/startup_quiz_bank.tcl`,
  `tests/run_regression.tcl`, `doc/claude/TEST_LESSONS.md` and `src/xschem.tcl` with the other
  items (my changes there are one entry, one line, three bullets and one proc).

## The last runs (18:02 to 18:05)

One at a time (`last.sh`), after every change to the code:

- `test_startup_quiz`, display arm: `ALL PASS (465 checks)`.
- the user's form again at 1920x1080 with the last wording (`logs/userform_c1080.out`): the
  Command window's line reads `Q2 on test_bipolar.sch: a text of its symbol cannot be worked
  out and is not drawn. The value of m, 2*{N, has a brace without its partner: look for a
  stray { or } there (select Q2 and press q); the attribute itself is kept as typed.` (one
  line in the product), in view, tag `error`, 4 display lines in the 659 px window; the status
  line as before (530 px of 874). The steps (cure, typed again, `a}b`, `u`, `U`) read as in
  the first trial. Not rerun at 1366x768 with the last wording: the Command window there has
  the same size (659x292) and wrap, and the status line's text did not change.
- the registered `test_netlist*` and `test_sky130*` suites, `--nogui`
  (`subset_nogui_after.log`): `RESULT: 10/10 runs passed`.
- `test_opa_engine`, display arm, once more: `ALL PASS (320 checks)`.
