# R15-O: the session log's doors (issues 2313, 2314; parts 2 and 3: issues 2328, 2329)

Item O of the twelfth round, fourth batch, second half, built in three parts in ONE copy
(`/home/analog/g15o`, a linked worktree at `c96749316`), nothing committed. Each part has its own
heading; this file is read by the parts after it.

# Part 1: with separate windows the window a hand brings in front has its line (issue 2313); `xschem switch` with no name refuses (issue 2314)

Builder of part 1. First pass: started 03:30:13 by `date`, handed back at about 04:45. Repair pass
(17 December, its own section below): started 05:48:55, handed back 08:35. Third pass (17 December, its
own section below): started 10:51:59, handed back at about 13:00. Last small pass (17 December, its
own section below): started 13:25:15, handed back at about 15:50 (of that, 6240 s waited at the
guard). The times are by `date`.

**As the copy stands, after the last small pass.** `src/xschem.tcl` is NOT changed by this part: every
proc the first pass added or changed there (`window_front_note`, `window_front_line`, `window_by_hand`,
`tab_line_log`, `tab_line_way_up`, `menu_window_current`, `switch_window`, `key_window_attach`,
`set_bindings`) is as at the base again (`git diff --stat` does not name the file).
**C functions added** (all in `src/util.c`; the ones that are not static have their prototype in
`src/util.h`): `log_front_due` (static), `log_front_separate` (static), `log_front_begin` (static since
the third pass), `log_front_known` (static), `log_front_start` (static), `log_front_unit`,
`log_front_command_begin`, `log_front_stretch`, `log_front_given_line`, `log_front_command_end`,
`log_front_loan`, `log_front_forget`; the file's own variables `log_front_ctx`, `log_front_seen`,
`log_front_begin_ctx`, `log_front_begin_sheet`, `log_front_wrote`, `log_front_entry_ctx`,
`log_front_lender`, `log_front_went`, and since the third pass `log_front_live`, `log_front_given`,
`log_front_dark`, `log_front_dark_ctx`, `log_front_dark_sheet`.
**C functions changed**:
- `log_action()` and `log_action_noecho()` (`src/util.c`): one statement each,
  `if(!log_text_is_comment(s)) log_front_due(s);`, where the line is about to be written.
- `log_action_stash_select_at()` (`src/util.c`): `log_front_due("xschem select_at");` as the click is held.
- `xschem()`, the dispatcher (`src/scheduler.c`): `log_front_command_begin(ev, xschem_depth == 1);` after
  `++xschem_depth;` for every command (it notes for the outermost one, and for a key or a button of a
  drawing area at any depth), and `log_front_command_end();` before `sel_dim_sync();` for the outermost
  command only.
- `xschem_cmds_l()` (`src/scheduler.c`), the `log_action` branch: the `-reset` arm calls
  `log_front_unit();`; the `-suppress` arm calls `log_front_stretch(1)` at a `push` that takes the
  counter from 0 to 1 and `log_front_stretch(0)` at a `pop` that takes it back to 0; the `-noecho` arm
  and the arm of a bare line say `log_front_given_line(1)` before the line and `(0)` after it.
  The first pass's `-front` arm is gone.
- `xschem_cmds_s()` (`src/scheduler.c`), the `switch` branch: no name, or an empty one, raises (issue
  2314, as in the first pass).
- `destroy_window()` (`src/xinit.c`): `log_front_loan(other ? savectx : NULL);` before the close's own
  line and `log_front_loan(NULL);` after it. The first pass's `tab_line_log` statement is gone.
- `free_xschem_data()` (`src/xinit.c`): `log_front_forget(xctx);`.
`src/callback.c` is NOT changed. `switch_window()`, `switch_tab()` and `new_schematic()` of `src/xinit.c`
are NOT changed.

**What `tab_line_log` promises now** (for parts 2 and 3, and for item W): what it promised at the base.
This part does not touch it, and it has no `how` argument. What parts 2 and 3 must know instead:
- A line that is no comment, written through `log_action()`, `log_action_noecho()`, `xschem log_action`
  or the held click, is preceded by ONE line `xschem new_schematic switch <window> [<file>]` where a
  separate schematic window is open and the schematic window in front is not the one the log has in
  front. A row that counts the lines of a session with separate windows counts that line too. With
  tabs alone no byte moves (measured, see "Tabs alone" in the repair pass).
- A line `xschem new_schematic switch <window> ...` that a door writes itself (`tab_line_log`, a typed
  line) tells the writer which window the log has in front: the one it names where that is the window
  in front as it is written; else "not known", and the next live line gets its window's line.
- A line written while the context of another window is lent (`xctx` swapped for the length of a call)
  is taken for a line of the window `xctx` points at, unless the lender is told to the writer first
  (`log_front_loan()`, as `destroy_window()` does). Only `destroy_window()` tells it.
- A Waveforms window in front: a line written there gets no window's line and leaves the log's window
  as it was. No line of this part names a Waveforms window's place.
- Since the third pass, a door's line that is written while the window it made is in front is preceded
  by the line of the window in front as the door's command began, where the log has another one in
  front. A row that counts the lines before such a door's line, with separate windows, counts it.
- Since the third pass, a command made of several steps that keeps its steps out of the log from Tcl
  (`xschem log_action -suppress push` ... `pop`) and leaves ANOTHER window in front: the first line that
  Tcl gives after it (`xschem log_action <line>`, `-noecho`) is taken for its own line and belongs to
  the window in front at the `push`. A composite that gives the front back is not touched.
- Since the third pass, before the first live line of a session that holds a separate schematic window
  the log's window is not known: the first live line gets its window's line. Since the last small
  pass the windows of the start are noted at an outermost Enter of a drawing area too, so a part that
  writes a live line from a widget's own binding (as the status bar's entries do) gets the window's
  line before it where the pointer came through a sheet.
- For item W (a way up where a window loses the front, in `switch_window()` and `switch_tab()`): no door
  of the hand writes anything by itself any more. A line the engine writes inside a switch is a live
  line like any other: the writer asks which window `xctx` is at that moment.

## What is built

### D512, issue 2313 (the held form; the repair pass replaced the first pass's doors)

With a separate schematic window open, the writers of the session log (`log_action()`,
`log_action_noecho()` and the click that `log_action_stash_select_at()` holds) ask, before a line that is
no comment, which window the LOG has in front. Where the schematic window in front is another one, they
first write the line a click on a tab writes, `xschem new_schematic switch <window> <file>`, once. A
window that only came in front (the pointer crossing it, a focus, a posted menu, a script's switch) and
saw no work gets no line. The rule of `log_front_due()`, in the order it asks:
1. a Waveforms window in front: nothing, and the log's window stays;
2. no separate schematic window in the session (tabs alone, one window): nothing; the log's window is
   the one in front;
3. the line is itself `xschem new_schematic switch ...`: nothing; the log's window is the one it names
   where that is the window in front, else not known;
4. (third pass) the line is given by Tcl right after a stretch that wrote no line (`xschem log_action
   -suppress push` ... `pop`) and that left another window in front: it is that stretch's own line,
   and the window the stretch began in gets its line where the log has another one in front; the
   window in front is the log's window;
5. the window in front was not there at the last live line (it was made since): this is the line of
   the door that made it. (Third pass) the window in front as that door's command began gets its line,
   where it was there at the last live line and the log has another one in front. The window in front
   is the log's window (the door that makes a window leaves it in front, at a replay too);
6. the window in front is the log's window: nothing;
7. else the window's line, and the window in front is the log's window.
(Third pass) Until the first live line of the session the windows that are there are noted where a
typed line or a menu's pick begins, at a key or a button of a drawing area and (last small pass) at an
outermost Enter of a drawing area, and the log's window is "not known" while a separate schematic
window is among them: the first live line gets its window's line.
The line names the sheet the window showed when the command began (a command that changes the sheet may
write its line after it did); where the window came in front inside the command, the place alone. (Third
pass) A key or a button of a drawing area notes the window and its sheet again also where it is
carried out inside another command (a guard: the product's own foreground wait was not seen to let
one through).
After a close whose window was the log's window, the log's window is the one the close left in front.
The close of a window that is not in front (its close button) is written as a line of the window in
front (`log_front_loan()`): no window's line names the window that goes.

### D212, issue 2314

`xschem switch` and `xschem switch {}` raise `xschem switch: the name of a tab or window is needed after
it (xschem tab_list shows the names). Nothing was changed.` Everything else the short form took is
answered as before (row `O2314-4`). The command's description in `src/scheduler.c` and in
`doc/xschem_man/developer_info.html` has one sentence more.

## Last small pass (17 December)

After the short closing read of the third pass (`/home/analog/gbs15/driver/verify15_O1d.md`: 1 HIGH
narrow, 0 MEDIUM, 4 LOW) and the driver's rulings 29 to 35 on it (the end of
`/home/analog/gbs15/R15/rulings15_O1.md`; they are the driver's). Started 13:25:15 by `date`. The head
of this part, "What is built", "Gaps I know of", "Findings", "What the driver must decide" and "About
my own runs" are as the copy stands now.

### Ruling 29: BUILT, one statement at one place (`log_front_command_begin()`, `src/util.c`)

The windows of the start are also noted at an OUTERMOST Enter of a drawing area while no live line of
the session has been written. `log_front_start()` itself returns at once where a live line was written,
so the place needs no test of its own for that.
- **The row first, seen red.** Rows `SSa`, `SSb` are the reader's pair `a_g7s` in two processes (the
  steps, not the files): the tabs off, the second window opened at the start by a script that writes
  no line and left in front; an Enter through the main canvas; the pointer onto the main window's snap
  entry and off it (an Enter and a Leave sent to `.statusbar.3`: the entry's own `<Leave>` binding
  writes `xschem set cadsnap 10`); a wire and a save typed; an Enter through the second window's
  canvas, a wire and a save; then that log given again in an xschem started the same way. On the copy
  as it stood (the binary of 12:23:44), `O/p3/l_ss_red.out` (13:27:03): `RESULT: 2 FAILED (72 passed)`:
  `SSa` the log begins `xschem set cadsnap 10`, `xschem wire 100 100 200 100`, `xschem save` with no
  window's line before them; `SSb` the replay answers 1, both wires are in the second sheet, `t2.sch`
  is written with two wires and the bench's file is untouched. As the reader drove it.
- **The cure, then the fence.** After the build (below), `O/p3/l_ss_green.out`: `RESULT: ALL PASS (74
  checks)`: `SSa` now holds `xschem new_schematic switch .drw tb.sch` before `xschem set cadsnap 10`,
  `SSb` ends as the session (each sheet with its own wire, each file written); rows `ST`, `SD`, `TD`,
  `TY` and every other row as they were; tabs alone byte for byte (below). No second place was needed
  and no row of the fence moved, so the stop of the ruling was not met.
- **What is left** is in issue 2313's Limits with the sentence a designer needs: a first live line
  with none of the notes before it (a typed line, a menu's pick, a key, a button, an Enter of a
  drawing area) while another window than the start's is in front: a script that switches and then
  writes a line itself; with `mouse_follows_focus` off, a window brought in front by the keyboard
  focus alone before the pointer entered any sheet. Not driven.

### Every changed source line of this pass (against the driver's `snap_O3`)

`src/util.h` and `src/xinit.c` are the snapshot's. The diffs are kept whole in `O/p3/last_util.diff`,
`O/p3/last_scheduler.diff` and `O/p3/last_suite.diff` (`diff -U0` against
`/home/analog/gbs15/R15/snap_O3`).

`src/util.c`, the one statement (in `log_front_command_begin()`):
```
-    if(event == KeyPress || event == ButtonPress) log_front_start();
+    if(event == KeyPress || event == ButtonPress || (outermost && event == EnterNotify)) log_front_start();
```
`src/util.c`, comments only (the comment above the statics, twice; the comment above
`log_front_command_begin()`):
```
- *   (log_front_start(): the list taken where a typed line or a menu's pick begins and at a
- *   key or a button of a drawing area), and with a separate schematic window among them
- *   the log's window is not known: the first line of work gets its window's line.
+ *   (log_front_start(): the list taken where a typed line or a menu's pick begins, at a key
+ *   or a button of a drawing area and at an outermost Enter of one), and with a separate
+ *   schematic window among them the log's window is not known: the first line of work gets
+ *   its window's line.
- *   key or a button of a drawing area also where it arrives inside a command that waits),
+ *   key or a button of a drawing area also where it is carried out inside another command),
- * inside another one counts where it is a key or a button of a drawing area: the outer one
- * waits in an event loop of its own (a simulator run in the foreground) and the hand works
- * meanwhile, in the window that event finds in front */
+ * inside another one counts where it is a key or a button of a drawing area, which then
+ * notes the window that event finds in front (a guard: a foreground wait of the product was
+ * not seen to let one through). The windows of the start are noted at a key or a button, and
+ * at an outermost Enter too: the pointer's way into a window is then enough, for a first
+ * line that comes by no key, button, typed line or menu (the status bar's snap entry) */
```
`src/scheduler.c`, a comment only (in the dispatcher `xschem()`, above the block that calls
`log_front_command_begin()`):
```
- /* issue 2313: a command begins. The outermost one, and a key or a button of a drawing area at
-  * any depth (the hand at work in another window while a command waits in an event loop of
-  * its own), note the window in front and its sheet, for the window's line of the session
-  * log (util.c); an event of a drawing area says its kind */
+ /* issue 2313: a command begins. The outermost one, and a key or a button of a drawing area
+  * carried out inside another command (a guard), note the window in front and its sheet, for
+  * the window's line of the session log (util.c); an event of a drawing area says its kind */
```
`tests/headless/test_window_line_at_change_of_front_2313.tcl`: the header's line of rows `ST` gains
`SS`, the header's line of rows `WT` and the comment above them say that they are a guard with a
stand-in for the wait, and the rows `SSa`, `SSb` are added after row `SDb`:
```
-#            window's line (`SD`: that first line is a typed door that reads its window)
-#   O2313-WT a command that waits in an event loop of its own while the hand works in two
-#            windows by turns, by clicks and keys, one level down in one of them meanwhile
+#            window's line (`SD`: that first line is a typed door that reads its window;
+#            `SS`: it is the line the status bar's snap entry writes as the pointer leaves it)
+#   O2313-WT clicks and keys of two windows by turns carried out INSIDE another command (a
+#            stand-in for a wait; a guard), one level down in one of them meanwhile
+  # the same start as rows ST, and the session's FIRST live line is the one the status bar's
+  # snap entry writes as the pointer leaves it (no typed line, no menu, no key or button of a
+  # drawing area before it): the windows of the start are known at the Enter that brought the
+  # main window in front
+  set SNAP "event generate .statusbar.3 <Enter> -when now\nupdate\nevent generate .statusbar.3 <Leave> -when now\nupdate"
+  fixture ss
+  set r [child ss a 0 1 "$START\nenter .drw\nrep \"main \[front\]\"\n$SNAP\nrep \"snap \[front\]\"\nciw_type {xschem wire 100 100 200 100}\nciw_type {xschem save}\nenter .x1.drw\nciw_type {xschem wire 0 100 100 100}\nciw_type {xschem save}\nupdate\nrep \"session \[ends\]\"\nleave"]
+  check "O2313-SSa THE FIRST LIVE LINE OF A SESSION THAT BEGINS WITH TWO SCHEMATIC WINDOWS IS THE STATUS BAR'S SNAP ENTRY'S, THE SESSION: the second window is opened at the start by a script that writes no line and is in front, an Enter through the main canvas, the pointer onto the main window's snap entry and off it (the entry's own Leave binding writes its line), a wire and a save typed, an Enter through the second window's canvas, a wire and a save: the main window's line stands before the entry's line (status; the report; the log's lines; the files on the disk)" \
+    [list [lindex $r 0] [lindex $r 1] [loglines ss a] [disk ss]] \
+    [list 0 [list {start .x1.drw} {main .drw} {snap .drw} "session $stend"] [list $SW0 {xschem set cadsnap 10} $W $S $SW1 {xschem wire 0 100 100 100} $S] $stdisk]
+  set lf [logfile ss a]
+  fixture ss
+  set r2 [child ss b 0 1 "$START\n$::AGAIN" $lf]
+  check "O2313-SSb THAT LOG GIVEN AGAIN in an xschem started the same way ends as the session ended: each sheet with its own wire, each file written (status; the report; the files on the disk)" \
+    [list [lindex $r2 0] [lindex $r2 1] [disk ss]] [list 0 [list {start .x1.drw} "door 1 $stend"] $stdisk]
-  # when the waiting command began
+  # when the waiting command began. A guard of the note alone: the stand-in puts up no mark
+  # of a wait, and with the product's own foreground wait the hand's clicks and keys in
+  # another window are not carried out
```
(The title of row `SSa` is cut here at `...`; `O/p3/last_suite.diff` has it whole. Nothing else of the
copy's sources changed; the issue file and this receipt are the papers.)

### Rulings 30 to 34: the papers

- **30** (the reader's F2). Rows `WT` and the note stay. What the reader drove is now what the papers
  say: with the product's own foreground wait of Simulate (`execute_wait`, a command that takes its
  time behind it) the hand's clicks and keys in other windows are NOT carried out while it waits, so
  the road of rows `WT` arises only with the rows' stand-in for `simulate`, which puts up no mark of a
  wait. Changed: issue 2313's paragraph under "What it does now" (a guard, not a road that was seen),
  its Limit "Inside a command that waits", its Tests paragraph; this receipt's paragraph for ruling 25
  (third pass, below, marked); the three source comments quoted above and the suite's two comments no
  longer say that a hand works while a command waits.
- **31** (the reader's F3). Issue 2313's Limits name `xschem symbol_in_new_window` for a symbol that
  another window already shows (it makes no window and goes to that one; the ARRIVED window's line
  stands before the door's line; given again the door does nothing in the symbol's own window and the
  replay ends as the session). My second card of the third pass and item 3 of "What the driver must
  decide" name it too.
- **32** (the reader's F4). **My F14 is withdrawn**: it was not a fault of the product: the Tip of the
  day lay over the place my script clicked (the wire key reached the sheet, both clicks landed on the
  Tip); with the Tip gone the first wire of a tab just opened is drawn at once (the reader: 20 of 20 on
  the code before, on the landed code and on the copy). Look card (a), step 2, now reads as the ruling
  words it; the step's first click stays. Tried once more with the Tip closed first (below).
- **33** (the reader's F5). The Limit on the start says what is left after ruling 29, what a designer
  meets, and that with the tabs on it is not met. The Limit on a command that waits: ruling 30. The
  sentence about `mouse_follows_focus` says only what was measured: neither `src/cadence_style_rc` nor
  the user's settings file names the setting (read: `/usr/bin/grep -n mouse_follows_focus` answers
  nothing for either), so the Cadence key file leaves it at the default, on; with it on, a click on a
  title bar brought no window in front with the stock keys (the second reading) and brought it in
  front with the Cadence key file sourced (the short closing read), both under openbox.
- **34** (older, beside the part, NOT built). Issue 2313's Limits name it: a window's line of a blank
  window names the folder xschem was started in (`.../untitled.sch`), as a blank tab's line does; such
  a log given again from another folder stops at that line. **A note for the next batch**: the line of
  a sheet that was never saved could name the window alone (the fence by the sheet holds nothing for
  a file that does not exist), for a blank tab as for a blank window; it is the tab's own line too
  (`tab_line_log`, issue 2232's fence), so it is not this part's to change alone.
  **Card** (asked; chosen; the others; undo). Asked: a Limit by name, a note, a card. Chosen: not
  built. The others: (a) write the place alone for a sheet whose file does not exist, in the writer
  of this part only (`log_front_due()`: the sheet left out where `stat` finds no file): the window's
  line and the tab's line would then differ for the same blank sheet; (b) the same in `tab_line_log`
  and in the fence of issue 2232, which is another item's code. Undo: nothing to undo.

### The look card (a), step 2, as it stands now (ruling 32)

The cards of the third pass (below) hold but for this step:

2. Answer or close the Tip of the day first (it lies over the sheet), and move the Library Manager
   off the sheet. Click once on an empty place of the sheet (after the start the keyboard may be the
   Command window's or the Library Manager's). File > `Open in new window`, pick `/tmp/look/two.sch`
   (it opens as the second tab). Draw a wire.

**Tried off screen once more** (13:31, inside the whole list's runner, the binary of 13:27:53; the
user's form at 1366x768, the pointer, the clicks and the keys real ones; `O/p3/look/`: `card_a.tcl`,
`report_a.txt`, `log_a.txt`, `card_a.png`). As the start left the screen, the widget under the pointer
at the first wire's place was the Tip of the day's (`.startup_quiz.q`; the Tip up at 589x361+261+167,
the Library Manager at 760x460+604+251): the reader's measure, met again. The Tip closed by its Close
button and the Library Manager moved off the sheet (its place set: a stand-in for the drag): under the
pointer `.drw`. One real click on an empty place: the keyboard at the canvas. File > `Open in new
window` (the entry invoked, the Load form stood in for), and the wire in the second tab with NO click
before it: drawn at once. Then the first tab (a real click on the tab, a wire) and the second tab
again: 1 and 2 wires. The log's live lines are those of the third pass's card (a).

### Ruling 35: the build and the runs on the copy as it stands

All through `tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh` with `env -u DISPLAY
AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t15/o`, niced, each start behind the guard, one process
tree at a time. Outputs: `/home/analog/gbs15/R15/O/p3/`.
- **The build of my own** after the one statement: `make -C src`, serial, niced, behind the guard
  (`head30.sh`, `make_10.log`): rc 0, 13:27:50 to 13:27:53 (`util.c` and `scheduler.c` compiled, the
  link); **the binary is `/home/analog/g15o/src/xschem` of 13:27:53**. One warning, the old one
  (`util.c:222`, in `my_strndup`), not in my lines. No C file changed after it (the suite's three
  comment lines were changed at 13:30, before its three runs of the list).
- **My suite right after the build** (`l_ss_green.out`): `RESULT: ALL PASS (74 checks)`.
- **The whole list as ONE background runner** (`batch30.sh`, from 13:29:07; head `batch30_head.txt`,
  the family `batch30.txt` with its outputs in `runs30/`, the fences `batch30_fences.txt`):
  - tabs alone against the code before (`tabs_alone/log5_before.txt`, `log5_after.txt`): 38 lines
    each, `cmp`: the same (`TABS-ALONE: THE SAME`);
  - my suite on the code before (`XSCHEM=/home/analog/g15f/src/xschem`, `l_base.out`): `RESULT: 68
    FAILED (6 passed)`: every row but `Ec`, `Na`, `Nb`, `NUa`, `NUb`, `T`; rows `SS` red there too;
  - look card (a) with the Tip closed first (above);
  - issue 2232's suite with the tabs off (`R2232_TABS=0`, `t2232_tabsoff.out`): `RESULT: ALL PASS (15
    checks)`;
  - **the family, 43 suites on three arms, 129 runs (13:31:39 to 13:55:14): display 43 PASS; `--logdir`
    43 PASS; `--nogui` 32 PASS and 11 SKIP (suites that need a display and say so); 0 FAIL, 0 TIMEOUT,
    0 NORESULT.** Checks, display / `--logdir` / `--nogui`: issue 2313's suite 74 / 74 / 0; issue
    2314's 6 / 6 / 5; issue 2232's 8 / 62 / 9; issue 2292's 49 / 49 / 0; issue 2171's 8 / 44 / 8;
    issue 2293's 13 / 13 / 0; issue 2303's 127 / 431 / 27; issue 2327's 40 / 43 / 6; issue 2335's
    133 / 138 / 62: the third pass's figures but for my suite's two rows more;
  - **the fences, 10 suites on `--nogui` and on the display, 20 runs (13:55:14 to 15:42:55, with one
    wait of 6120 s at the guard after the third of them, behind the HOLD file of the driver's whole
    regression): 20 PASS; 0 SKIP, 0 FAIL, 0 TIMEOUT, 0 NORESULT.** Checks, `--nogui` / display:
    `test_issue_stamp` 102 / 102; `test_home_isolation` 123 / 123; `test_startup_quiz` 814 / 899;
    `test_ase_saved_results_1705` 85 / 98; `test_registered_banner_1626` 10 / 10;
    `test_ase_simchoice_1395` 31 / 31; `test_fluid_capture_1817` PASS / PASS (it prints no count);
    **`test_snprintf_fmt_1608` 48 / 48** (the fence of issue 1608); `test_no_untitled_litter` 30 / 31;
    `test_suite_watchdog_1403` 40 / 40;
  - the runner's tail (`tail30.txt`, each step behind the guard): the summary of the 149 runs
    (`runs30_summary.txt`, by `O/p1/mk_runs.py`); **the stamp check** `tclsh
    tests/headless/issue_stamp.tcl` (`stamp30.out`): `ISSUE-STAMP: ok (0 problems)`; **`make -q -C
    src`: exit 0** at 15:42:57, the binary still the one of 13:27:53.
- **Look cards (b) and (c) once more, after the runner** (`look31.sh`, 15:43:27 to 15:43:48, each card
  behind the guard; the user's form at 1366x768 on a private display, the binary of 13:27:53; the
  pointer, the clicks and the keys real ones; `O/p3/look/`: `card_b.tcl`, `report_b.txt`, `log_b.txt`,
  `card_c.tcl`, `report_c.txt`). Both rc 0. Card (b): the Tip closed by its Close button, the pointer
  into the middle of the sheet (under it `.drw`), one real click, a real Ctrl-n: one window made,
  `.x1.drw`, in front. The log's live lines: `xschem library_manager` (the start's own),
  `xschem new_schematic create_window {}` with no window's line before it, the `xschem load` of the
  second sheet and two wires there with no window's line (the door's line stands for the window), the
  pointer across the first window's sheet without a line, ONE `xschem new_schematic switch .drw …`
  before the first window's two wires, ONE `xschem new_schematic switch .x1.drw …` before the last
  wire. Line for line the third pass's card (b) but for the wires' coordinates (`cmp_p2_b.txt`,
  `cmp_p3_b.txt`: the pointer was put elsewhere for the key). Card (c): that log given again in a new
  session by Tools > `Replay action log...`: it answers 1; the first sheet has 2 wires, the second 3.
  In the user's form the start itself writes a live line (`xschem library_manager`) with one window
  open, so the new place does nothing on this road; the card says that the road is as it was.
- **Not run**: the whole regression and `full_audit.sh` (the driver's).

## Third pass (17 December)

After the closing read (`/home/analog/gbs15/driver/verify15_O1c.md`) and the driver's rulings 21 to 28 on
it (the end of `/home/analog/gbs15/R15/rulings15_O1.md`; they are the driver's). Started 10:51:59 by
`date`. The head of this part, "What is built", "Gaps I know of", "Findings", "What the driver must
decide" and "About my own runs" are as the copy stands now; the section "Repair pass" below is the
record of that pass, and where it says "a window made since the last live line: nothing" the door's
line now gets the line of the window its command began in (below).

### What is built, ruling by ruling

**Ruling 21 (a line belongs to the window its command began in).** Built in `log_front_due()` and in
the notes the dispatcher gives it, as the smallest form that turns the rows of rulings 22 to 24 green
and moves no other row but `DCa`. A line written in the middle of its command is still asked by the
window in front as it is written (rulings 1 to 12 stand on that). The window the command BEGAN in is
asked instead for the two kinds of line that are written after their command left another window in
front:
- *the line of a door that made a window* (the window in front as the line is written was not there at
  the last live line): the window in front as the door's command began (`log_front_begin_ctx`: the
  begin of a typed line or a menu's pick, an event of a drawing area, the end of the command before)
  gets its line, with the sheet it showed then, where the log has another one in front. So that the
  note outlives the door's own command (the Command window gives a typed door's line after the door
  returned), `log_front_command_end()` no longer takes the note again for a window made since the last
  live line;
- *the own line of a stretch that wrote no line* (`xschem log_action -suppress push` ... `pop` from
  Tcl, the counter from 0 to 1 and back) which left another window in front, where Tcl gives that line
  right after it (`xschem log_action <line>`, `-noecho`): the window in front at the `push`
  (`log_front_stretch()`, `log_front_dark_ctx` with its sheet) gets its line where the log has another
  one in front. The wait for that line ends at the first live line, at the begin of a typed line or a
  menu's pick, and at any event of a drawing area.
After either the log's window is the window in front as the line is written (what the command left in
front), as before.

**Ruling 22 (the typed door that reads its window).** Rows `TDa`, `TDb` are the reader's pair `a_g5b`
(steps taken, not the files): the block selected in the second window by a typed line, a wire in the
main window, an Enter through the second window's canvas with no work, `xschem schematic_in_new_window`
typed, a wire and a save in the block's window. The log now holds `xschem new_schematic switch .x1.drw
tbb.sch` before `xschem schematic_in_new_window`; given again in a fresh xschem the door answers 1,
four places, the wire in the block's sheet, `blk.sch` written, the bench's file not. Rows `TYa`, `TYb`
drive `xschem symbol_in_new_window` the same way (no work in the symbol's window): the second window's
line before the door's line, and the replay ends with the block's symbol in front in a fourth place.
On the build before the rule the replay's door found nothing selected in the main window, and the
replay child of `TY` stood until its `timeout`.
**Row `DCa` turned, as ruled.** Its road: the tabs on, the second sheet's tab detached to a window
(the log has that window in front), an Enter through the main canvas, then File > `Open in new window`
picked in the MAIN window for the third sheet. Before: `xschem new_schematic detach .x1.drw`, `xschem
load_new_window {t3.sch}` with no line between them. Now `xschem new_schematic switch .drw tb.sch`
stands before the door's line. What the row proves now: a door used in a window the log does not have
in front gets that window's line before its own, also where the door does not read its window; one
line more, and `DCb` (that log given again) ends as the session, unchanged.

**Ruling 23 (a replay run inside the session; ruling 13 is replaced).** Rows `RIa`, `RIb` are the
reader's pair `a_g3c`: a wire in the main window, `replay_action_log_run <file>` typed (the file: a
wire, `xschem new_schematic switch .x1.drw`, a wire; it ends with the second window in front), an
Enter through the main canvas, a wire, a save. The log now holds `xschem wire 100 100 200 100`,
`replay_action_log_run inner.log 92 42b21bab` with NO line of the second window before it, then
`xschem new_schematic switch .drw tb.sch` before the work after it (the log's window after the replay's
line is the one the replay left in front). Given again in a fresh xschem: the bench with its three
wires, written; the second sheet with its one.

**Ruling 24 (a session that begins with two schematic windows).** Rows `STa`, `STb` are the reader's
pair `a_g7`: the second window made by the start's script with no line and left in front, an Enter
through the main canvas, a wire and a save, the same in the second window. The log now begins with
`xschem new_schematic switch .drw tb.sch`. Given again in an xschem started the same way each file is
written with its own wire. How: until the first live line `log_front_start()` takes the list of the
windows that are there and sets the log's window to "not known" while a separate schematic window is
among them. With one schematic window and with tabs alone nothing more is written (row `T`, the
tabs-alone session below, and every row that begins with one window: unchanged).
Rows `SDa`, `SDb` are rulings 22 and 24 met in one session, found by reading my own code while the
guard held my starts: the start selects the block in the second window and leaves the main window in
front, and the session's FIRST line is `xschem schematic_in_new_window` typed for the second window. The
first build of the rule took the note of the window again at the end of every command for as long as
no live line was written, so the note of the window the door began in was lost before the door's line
was given. `log_front_command_end()` now takes it again only for a window the writer knows (one test
less: `!log_front_live ||` is gone). The log's first line is `xschem new_schematic switch .x1.drw
tbb.sch`; given again in an xschem started the same way the door opens the block from the second
window, the wire is in the block's sheet and that file is written.

**Ruling 25 (the note taken at depth 1 only).** Read for ten minutes: which commands run an event loop
inside themselves while the hand can work in another window. The forms hold the pointer and the
keyboard (a grab), so no hand works elsewhere while one is open. The waits that do not: `execute_wait`
(`vwait execute(pipe,<id>)`: the simulator where `sim(<tool>,<n>,fg)` is set, which is the `Fg` box of
Simulation > `Configure simulators and tools` and is 0 for every entry as shipped; the external editor
of the netlist and of the data viewers; the PDF conversion) and the wait for the GAW viewer
(`vwait gaw_fd`). `xschem simulate` is the door found: the outermost command for the length of the
simulator's run. The cure is the same note taken again: `log_front_command_begin(ev, outermost)` is
called for every command, and inside another command it counts where it is a KeyPress or a
ButtonPress of a drawing area. Rows `WTa`, `WTb`, seen red first (below).
**Corrected in the last small pass (ruling 30): the door was found by READING and does not open.** The
short closing read drove the product's own foreground wait of Simulate (`sim(spice,0,fg)` 1,
`execute_wait`, a command that takes its time behind it): while it waited, the real pointer, clicks
and keys in two other windows were not carried out, the window in front stayed the waiting one, and
the log holds `xschem simulate` alone. So no hand works in another window while a foreground Simulate
waits, and the road of rows `WT` arises only with the rows' stand-in for `simulate`, which puts up no
mark of a wait. The note and the rows stay as a guard; no paper and no source comment says any more
that the road arises. Not driven by anyone: the external editor's and the PDF conversion's waits (they
go through `execute_wait` too) and the wait for the GAW viewer.

**Ruling 26 (Limits, each by name).** Issue 2313's Limits now name: the status bar's snap and grid
entries (their line as the pointer leaves them); the Cadence key Ctrl-Shift-N, which writes no line
(with the sentence what to use instead; the key Alt-i by its code the same); a door's key typed in a
window that only the keyboard brought in front; a session of two windows whose first live line comes
by a road that notes no windows; the order of windows after a close; what is noted inside a command
that waits; and which commands made of several steps have their own line taken for the window they
began in. The old Limit on a replay run inside a session is gone (rows `RI`). "Whatever brought the
window in front" is reworded to the roads that hold where a line of work follows, with a pointer to
the Limits.

**Ruling 27 (the look cards; the old F9).** The cards as they stand now are below, with the reader's
three corrections, and were tried again at 1366x768 in the user's form. The receipt's F9 is reworded.

**Ruling 28.** The whole list on the copy as it stands, after a build of my own: below.

### Rows seen red first (this pass)

On the copy's binary as it stood at the start of the pass (07:41:05), the suite with the eight new
rows: `/home/analog/gbs15/R15/O/p2/r3_red_1.out`, `RESULT: 9 FAILED (59 passed)`:
- `TDa` no line of the second window before `xschem schematic_in_new_window`; `TDb` the door answers 1
  with 3 places for 4, the wire in the bench, `tb.sch` written with 2 wires, `blk.sch` untouched.
- `TYa` no line before `xschem symbol_in_new_window`; `TYb` status 124 (the replay child stood until
  its `timeout 90`); `Z` (no child of the suite left) red with it.
- `RIa` `xschem new_schematic switch .x1.drw t2.sch` before `replay_action_log_run inner.log 92
  42b21bab`; `RIb` the bench saved with 2 wires for 3, the second sheet with 2.
- `STa` no line before the first wire; `STb` both wires in the second sheet, `t2.sch` written with 2.
The 59 older rows green. After the rule (the binary of 11:06:49), `r3_rule_1.out`: the eight rows with
the wanted values, `Z` green, `DCa` turned, every other row as it was.
Rows `WTa`, `WTb`, `SDa`, `SDb` were written after that and seen red on the binary of 11:06:49 (the
rule built; the note not yet taken inside a waiting command, and still taken again at the end of a
door's command before the first live line): `r3_wt_red.out` (12:22:13), `RESULT: 4 FAILED (68 passed)`:
- `WTa` the main window's two lines name the place alone (`xschem new_schematic switch .drw`), and the
  second window's last line names `tbb.sch` where the window shows `blk.sch`; `WTb` the log given
  again answers 0: it stops at that line, the block's device is not deleted, the main window is in
  front.
- `SDa` no line of the second window before the typed door's line; `SDb` the door is carried out in
  the main window (nothing selected there, no window opens: 2 places for 3), the wire is drawn into
  the bench and `tb.sch` is written with it, `blk.sch` is untouched.
The 68 other rows green on that binary (the eight rows of rulings 22 to 24 with their filled values
among them).

### Tabs alone, byte for byte (this pass)

The rehearsed session of the repair pass (`O/p1/tabs_alone/tabs_alone.tcl`: three tabs, a Waveforms
window, the Cadence key set, clicks on tabs, the hand's doors on the main canvas, a script's switch of
tab, a close with its question, a descent and its way up), run once on the code before
(`/home/analog/g15f/src/xschem`) and once on the copy as it stands (the binary of 12:23:44), in the
whole list's runner: `O/p2/tabs_alone/log4_before.txt` and `log4_after.txt`, 38 lines each, `cmp`: the
same (`TABS-ALONE: THE SAME` in `O/p2/batch20_head.txt`). `log4_after.txt` is also the same file as the
repair pass's `O/p1/tabs_alone/log3_after.txt` (`cmp`).

### The look cards as they stand now (ruling 27), and the try off screen

Use two sheets that may be thrown away (copies of two of your own, say `/tmp/look/one.sch` and
`/tmp/look/two.sch`); nothing is saved in these cards. The Command window's title bar names the session
log's file; a wire is the key `w`, a click where it begins, a click where it ends, Escape.
In these cards "no line" and "ONE line" speak of lines `xschem new_schematic switch ...` only. With
your settings the Command window also shows, as before this change, a note `window <n> activated:
<sheet>` every time a window or a tab comes in front (crossings included), `new blank window: .x1.drw`,
and the doors' own lines (`xschem load_new_window {...}`, `xschem new_schematic create_window {}`,
`xschem load {...}`, and `xschem library_manager` from the start).

**Card (a): two tabs, as before.**
1. `cd ~/dev/xschem-claude && ./sky130A/run.sh /tmp/look/one.sch --norecent`
2. Click once on an empty place of the sheet (after the start the keyboard may be the Command
   window's or the Library Manager's). File > `Open in new window`, pick `/tmp/look/two.sch` (it opens
   as the second tab). Click once on an empty place of that sheet too, then draw a wire.
3. Click the first tab, draw a wire. Click the second tab, draw a wire.
4. Read the Command window. Expected, and the same as before this change: each click on a tab wrote
   `xschem new_schematic switch .drw /tmp/look/one.sch` or `... .x1.drw /tmp/look/two.sch`, each wire its
   `xschem wire ...`; no other line `xschem new_schematic switch ...`.
5. Quit, answering the questions with the discard.

**Card (b): a Ctrl-n window, work in each window by turns.**
1. The same start line. Click once on an empty place of the sheet. Ctrl-n (a blank window; it may come
   up exactly over the first one: drag it aside by its title bar until both sheets show). In it File >
   `Open`, pick `/tmp/look/two.sch`.
2. Draw a wire in the new window. Move the pointer across the first window's sheet and back without
   doing anything there (keep off the status bar's SNAP and GRID entries: they write a line of their
   own when the pointer leaves them). Draw a second wire in the new window.
3. Go into the first window and draw two wires there.
4. Go back into the new window and draw one wire.
5. Raise the Command window (it may lie partly under the two windows) and read it. Expected: no line
   `xschem new_schematic switch ...` for step 2's crossing; ONE line `xschem new_schematic switch .drw
   /tmp/look/one.sch` before the first wire of step 3 and none before its second; ONE line `xschem
   new_schematic switch .x1.drw /tmp/look/two.sch` before the wire of step 4.
6. BEFORE quitting, in a terminal: `cp <the file the Command window's title names> /tmp/look/b.log`.
   Then quit, answering the questions with the discard.

**Card (c): that log given again in a fresh xschem.**
1. The same start line as card (b), in the same folder, with the same two files (the log names the
   sheets by their whole paths): `cd ~/dev/xschem-claude && ./sky130A/run.sh /tmp/look/one.sch
   --norecent`
2. Tools > `Replay action log...`, pick `/tmp/look/b.log`.
3. Expected: a second window opens with `two.sch`; the first window's sheet has its two wires, the
   second window's its three, each where card (b) drew them; the second window is in front; nothing
   was asked and nothing was saved. Quit with the discard. (Started on copies of the two sheets in
   another folder, the log loads the session's own second sheet and stops at the first window's line
   with one sentence, and nothing is written: the reader's measure.)

**Tried off screen again** on a private display of 1366x768 with a window manager, in that form, with
a copy of the user's settings as the home (the tabs on, the Cadence key set, the Library Manager up),
on two scratch copies of sheets of the tree. Scripts, reports, logs and pictures:
`/home/analog/gbs15/R15/O/p2/look/` (`card_a.tcl`, `card_b.tcl`, `card_c.tcl`, `helpers.tcl`,
`run_card.sh`, `real_input.py`; `report_a.txt`, `report_b.txt`, `report_c.txt`; `log_a.txt`, `log_b.txt`,
`log_c.txt`; `card_a.png`, `card_b.png`, `card_b_before_raise.png`, `card_c.png`). This time the pointer,
the clicks and the keys are REAL ones, made by the X server (XTEST, `real_input.py`, which refuses any
display that is not an Xvfb of this machine): the pointer into the sheet, the click on an empty place,
the wire key, the wire's two clicks, Escape, Ctrl-n, the clicks on the tabs. Stood in for: the menus'
entries (invoked) and the Load form (its answer), the drag of the Ctrl-n window (the two windows'
places set), the raise of the Command window, and the replay's door (its command, not the Tools
menu's chooser). What they showed (the second try, 12:53 to 12:54, on the binary of 12:23:44):
- **The first click is needed** (the reader's first correction). After the start the keyboard was at
  the Library Manager's list (in the reader's run, at the Command window): a real `w` with the pointer
  in the sheet and no click before it drew nothing. After one real click on an empty place of the
  sheet the keyboard was at the canvas, and nothing was selected.
- (a) the log's live lines: `xschem load_new_window {.../look_two.sch}`, a wire, `xschem new_schematic
  switch .drw .../look_one.sch`, a wire, `xschem new_schematic switch .x1.drw .../look_two.sch`, a wire:
  the tabs' own lines at the real clicks on the tabs, no other line `xschem new_schematic switch ...`.
  In both tries the FIRST wire in the second tab was not drawn until I had clicked once on an empty
  place of that tab's sheet (the keyboard was at the canvas by Tk's word both before and after that
  click); the tab had been opened by my stand-in of the menu and its form, so whether a hand that
  picks the entry with the mouse meets it I did not drive (F14). The card's step 2 says the click.
- (b) the real Ctrl-n made one window, `.x1.drw`, at 683x652+60+31 over the first one (not exactly
  over it in my home; the main window's own place was the one my first try had left). After the two
  windows were set side by side: the log's live lines are `xschem new_schematic create_window {}`,
  `xschem load {.../look_two.sch}`, two wires, `xschem new_schematic switch .drw .../look_one.sch`, two
  wires, `xschem new_schematic switch .x1.drw .../look_two.sch`, one wire. The real pointer across the
  first window's sheet brought that window in front (the Command window shows `window 3 activated:
  look_one.sch`, then `window 4 activated: look_two.sch`) and wrote no line `xschem new_schematic
  switch ...`. Picture `card_b.png`: the two windows side by side take the screen's width, the Command
  window raised over them shows those lines and its title names the log's file.
- (c) the same start line in the same folder with the same two files, `replay_action_log_run
  .../log_b.txt`: it answered 1; the second window is in front with `look_two.sch`; the first sheet
  holds 2 wires, the second 3, as card (b) ended; nothing saved.
- My first try of this pass (12:27, inside the whole list's runner) is not the record: its card (b)
  script took the window in front after the real Ctrl-n for the new window, and that time the window
  in front was still the first one (the new window had been made; the script then sent a second
  Ctrl-n and stopped at a menu path of no window). After the real Ctrl-n the window in front was the
  first one in one try and the new one in the other: the card does not depend on it (step 1 goes on
  in the new window's own File menu, step 2 draws there).
- The cards leave autosave files beside the two scratch sheets (wires drawn, nothing saved); the
  runner removes those two files of mine by name after each card.

### The runs on the copy as it stands (this pass)

All through `tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh` with `env -u DISPLAY
AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t15/o`, niced, each start behind the guard, one process
tree at a time. Outputs: `/home/analog/gbs15/R15/O/p2/`.
- **The build of my own** after the last change of a C file: `make -C src`, serial, niced, behind the
  guard (`head20.sh`, `make_9.log`): rc 0, 12:23:06 to 12:23:44; **the binary is
  `/home/analog/g15o/src/xschem` of 12:23:44**. The five warnings it prints are the old ones
  (`actions.c:724`, `util.c:222` in `my_strndup`, `token.c:1696` to `1698`), none in my lines. `make -q
  -C src` after it: rc 0. Every run below used that binary.
- **My suite right after the build** (`r3_wt_green.out`): `RESULT: ALL PASS (72 checks)`: the four rows
  seen red at 12:22 turned green, no other row moved.
- **The whole list as ONE background runner** (`batch20.sh`, 12:25:12 to 12:53:30; head
  `batch20_head.txt`, the family `batch20.txt` with its outputs in `runs20/`, the fences
  `batch20_fences.txt`; summary `runs20_summary.txt` by `O/p1/mk_runs.py`):
  - tabs alone against the code before: 38 lines each, the same (above);
  - my suite on the code before (`XSCHEM=/home/analog/g15f/src/xschem`, `r3_base.out`): `RESULT: 66
    FAILED (6 passed)`: every row but `Ec`, `Na`, `Nb`, `NUa`, `NUb`, `T` (`Z` is red there because the
    replay child of row `TY` stands until its `timeout`);
  - issue 2232's suite with the tabs off (`R2232_TABS=0`, `t2232_tabsoff.out`): `RESULT: ALL PASS (15
    checks)`;
  - **the family, 43 suites on three arms, 129 runs: display 43 PASS; `--logdir` 43 PASS; `--nogui` 32
    PASS and 11 SKIP (suites that need a display and say so); 0 FAIL, 0 TIMEOUT, 0 NORESULT.** Checks,
    display / `--logdir` / `--nogui`: issue 2313's suite 72 / 72 / 0; issue 2314's 6 / 6 / 5; issue
    2232's 8 / 62 / 9; issue 2292's 49 / 49 / 0; issue 2171's 8 / 44 / 8; issue 2293's 13 / 13 / 0;
    issue 2303's 127 / 431 / 27; issue 2327's 40 / 43 / 6; issue 2335's 133 / 138 / 62. The other 34
    suites are the list of the repair pass, unchanged (`runs20_summary.txt` has each);
  - **the fences, 10 suites on two arms, 20 runs: 20 PASS**; `--nogui` / display: `test_snprintf_fmt_1608`
    48 / 48; `test_startup_quiz` 814 / 899; `test_issue_stamp` 102 / 102; `test_home_isolation` 123 /
    123; `test_registered_banner_1626` 10 / 10; and `test_ase_saved_results_1705`,
    `test_ase_simchoice_1395`, `test_fluid_capture_1817`, `test_no_untitled_litter`,
    `test_suite_watchdog_1403`.
- **After the list** (`tail21.sh`, 12:53:46 to 12:54:24): the three look cards once more (above), the
  summary, and `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- Not run: the whole regression (`tests/run_regression.tcl`), by the brief; `tests/headless/full_audit.sh`.

### Confirm cards of this pass (asked; chosen; the other option; how to undo)

1. **The form of the rule.** Asked (ruling 21): a line belongs to the window the command began in;
   "the smallest form that turns the three rows green". Chosen: the window in front as the line is
   written stays the owner of a line written in the middle of its command; the window the command began
   in is the owner of a door's line (written while the window it made is in front) and of the own line
   of a stretch that wrote none and left another window in front. The other option: the window in
   front as the outermost command began owns EVERY line. Not taken: a key typed in a window that is
   not in front brings its window in front inside its own command (`handle_window_switching()`,
   `src/callback.c`), so the key's own line belongs to the window after that switch, and rows `K`,
   `KC`, `MK` assert it. To undo: in `log_front_due()` take out the two arms that set `w` to
   `log_front_dark_ctx` and to `log_front_begin_ctx`, and in `log_front_command_end()` the test
   `log_front_known(xctx)`; rows `TD`, `TY`, `RI` go red and `DCa` turns back.
2. **Which stretch.** Asked (ruling 23): the replay's own line is a line of the window the replay began
   in. Chosen: the note is taken at Tcl's `xschem log_action -suppress push` and `pop` (the replay's
   door and every composite that keeps its steps out of the log that way), it counts only where the
   stretch left ANOTHER window in front, and only for a line that Tcl gives (`xschem log_action
   <line>`, `-noecho`) before any other live line, typed line, menu's pick or event of a drawing area.
   The other option: a call from the replay's door alone (`replay_action_log_run`, `src/xschem.tcl`)
   that tells the writer its window. Not taken: `src/xschem.tcl` stays the base's in this part, and
   the composites of the new-window doors have the same shape. What it costs: none of the composites
   that give the front back (ASE-L's, the Waveforms window's) is touched, because the test is "another
   window in front at the `pop`". To undo: take `log_front_stretch()` and its two calls in the
   `-suppress` arm out; rows `RI` go red.
   *Named in the last small pass (ruling 31)*: one door of the hand hops between windows that are
   ALREADY open and writes its line after the hop: `xschem symbol_in_new_window` for a symbol that
   another window already shows (`symbol_already_open()`, `src/actions.c`; the menu's entry by its
   code). It makes no window and is no stretch from Tcl, so this card's rule does not reach it: the
   ARRIVED window's line stands before the door's line. Driven by the short closing read (its pair
   `a_h6`): given again the door does nothing in the symbol's own window and the replay ends as the
   session. In issue 2313's Limits.
3. **Where the windows of the start are noted.** Asked (ruling 24, the reader's direction): the list
   taken at the begin of every outermost command while no live line was written. Chosen: at the begin
   of a typed line or a menu's pick (`xschem log_action -reset`) and at a KeyPress or a ButtonPress of
   a drawing area, while no live line was written. The other option, the direction as worded. Not
   taken: the Command window gives a typed door's line with a command of its own (`xschem log_action
   -noecho <line>`), which is an outermost command that begins AFTER the door made its window; the
   list taken there holds the new window, the writer takes it for a window of the start and writes its
   line before the door's line, and the log given again stops at a window that is not made yet. What
   it leaves: a session of two windows whose first live line comes by another road (the status bar's
   entries, a script's own line) has no window's line there, as before (a Limit). To undo: call
   `log_front_start()` from `log_front_command_begin()` for every outermost command.
   *The last small pass (ruling 29)* added one more place, as ruled: an outermost Enter of a drawing
   area. An event of a drawing area is not the command that gives a typed door's line, and no event
   loop runs between a typed command and its line, so the reason above does not reach it (rows `TD`,
   `TY`, `SD` green with it). The status bar's entry is cured by it (rows `SS`). To undo that place:
   take `|| (outermost && event == EnterNotify)` out of `log_front_command_begin()`; rows `SS` go red.
4. **Before the first live line the log's window is "not known"** while a separate schematic window is
   open (ruling 24: "the first line of work has its window's line"). Chosen: so, also where the first
   work is in the window the start left in front (one line, `xschem new_schematic switch <window>
   <sheet>`, which a replay started the same way carries out as a switch to the window it has in front
   already). The other option: take the window in front at the start for the log's window; not taken:
   which window a start leaves in front is the start's own business (a script, the order of the
   command line's sheets), and the line makes the log say it. With one schematic window nothing is
   written. To undo: in `log_front_start()` set `log_front_ctx` to the window in front always.
5. **No "the log's window is the one in front" at the end of every command.** Asked (ruling 21): "after
   the command the log's window is the one the command left in front". Chosen: it is so after every
   live line (the window in front as it is written), after a door's line and a stretch's own line
   (the window the command left in front), and after a close (the window the close left in front). It
   is not set at the end of a command that wrote a line in the middle and went on: a command that
   waits in an event loop would take a window the hand only crossed for the log's. To undo: set
   `log_front_ctx` in `log_front_command_end()` where a line was written.
6. **Inside a command that waits: keys and buttons only** (ruling 25). Chosen: the note is taken again
   at a KeyPress or a ButtonPress of a drawing area at any depth; a typed line and a menu's pick took
   it at any depth already. The other option: every event of a drawing area at any depth. Not taken:
   a command that makes a window runs that window's first Expose and Enter inside itself, and the note
   of the window its door began in would be lost before the door's line. To undo: in
   `log_front_command_begin()` return where `outermost` is 0.
   *The last small pass (ruling 30)*: it stays, as a guard; the product's own foreground wait was
   driven by the short closing read and lets no key or button of another window through.
7. **`log_front_begin()` is static now**, called through `log_front_unit()` (the `-reset` arm) and
   `log_front_command_begin()`. Nothing outside `src/util.c` called it but the `-reset` arm.
8. **Row `TY` does no work in the symbol's window**, and the start of rows `ST` is a script's `xschem
   new_schematic create {} <sheet>` before the first line of the session (the reader's steps; a launch
   with two sheets and the tabs off was not driven).

## Repair pass (17 December)

After the second reading (`/home/analog/gbs15/driver/verify15_O1.md`) and the driver's twelve rulings on it
(`/home/analog/gbs15/R15/rulings15_O1.md`; they are the driver's). Started 05:48:55 by `date`. The sections
below this one that are headed "first pass" are the record of 16 December and are kept as that: where
they describe the doors of the hand writing a line (`window_by_hand`, `window_front_line`, `-front`), that
code is gone. The head of this part, "What is built", "Gaps I know of", "Findings", "What the driver must
decide" and "About my own runs" are as the copy stands now.

### What is built, ruling by ruling

**Ruling 1 (the held form, at the one writer).** Built as "What is built" above says it: `log_front_due()`
in `src/util.c`, asked by the three writers before a line that is no comment. The hand's four doors write
nothing by themselves: `src/xschem.tcl` is the base's again. Confined to a session that holds a separate
schematic window (`log_front_separate()`: a context beside the first that is no Waveforms window and has
a top-level window of its own), so the tabs off with a second window, a Ctrl-n window, a Library Manager
`New window`, `xschem load_new_window ... -window` and a detached tab all count, and tabs alone do not.
The written Limit (the window in front at the session's END) is the first of issue 2313's Limits.

**Ruling 2 (the decision is against what the LOG has in front).** By construction: there is no memory of
the hand's left window any more. Rows `VAa`/`VAb` (the reader's `a_v3a`: tabs off, a real Waveforms window
came in front, the hand back in the main canvas), `VDa`/`VDb` (`a_v3d`: the tabs ON and a window made as
Ctrl-n makes it), `VBa`/`VBb` (`a_v2b`: the stale memory), `VCa`/`VCb` (its case 4, by the suite's
stand-in). No line names a Waveforms window's place: `log_front_due()` writes nothing while one is in
front, and `ends` of the rows would show a line that did.

**Ruling 3 (a script's or the product's own change of window).** Covered by the same rule. Rows `S1a`/`S1b`
(a script's `xschem new_schematic switch .x1.drw`, then a typed wire) and `VAa` to `VDb` (`wviewer::open`
through the product's own road, then work).

**Ruling 4 (the stop stays).** Nothing of the code; the sentence's words are not changed. Issue 2313's
second Limit says what happens and why the advice cannot be followed. I added a pair of rows that drive it
in the held form (`VSa`/`VSb`, see the confirm cards).

**Ruling 5 (a Ctrl-n window with the tabs on gets the lines).** Issue 2313, "Which sessions": with the
user's settings that is from the first Ctrl-n on, one line before work in another window. Row `VD`; look
card (b).

**Ruling 6.** Cards 2, 3 and 6 to 12 stand as built. What cards 4 and 5 write now:
- card 4, a menu posted in another window: the posting writes NOTHING. A pick of an entry that writes a
  line gets the window's line before it, where the log has another window in front (rows `Ma`/`Mb`: the
  main window's File menu posted and taken down, then a typed wire; `MK`: the second window's Edit >
  `Undo` picked by keys). A menu posted
  and taken down with no pick writes no line. The rows' proof is kept: the replay ends as the session.
- card 5, the close of the window in front: the close's line is a line of work. Where the log already has
  that window in front, nothing stands before it (after a hand's Enter and work there); where a script or a
  bare Enter brought the window in front, ONE window's line stands before the close's (rows `C`, `CS`).
  The first pass's statement in `destroy_window()` is gone. Proof kept: rows `Cb`, `CSb`.
- card 7's second half: rows `Wa`/`Wb` (the reader's `a_n1`, step 8): after `xschem log_action -reset` a
  click whose line is preceded by the window's line, `xschem log_action -emitted` answers 0.

**Ruling 7.** `xschem switch <no such window>` answers 1 in silence as before; issue 2314's Limits say so.
Nothing of the code.

**Ruling 8.** Issue 2303's Limit is left; issue 2313's Limit about it now carries the reader's `a_s1`
measurement (a click on a device, the key `t`, Escape: let go in the session, selected at the replay).

**Ruling 9 (the papers).** Issue 2313 from "What it does now" on is written again for the held form; the
Limit on a title bar says what the reader drove; the notes of issues 2171, 2232 and 2292 that name this
cure are worded for it; the tip question `window-in-front-in-session-log` is written again and its proof
names the writer. The look cards are below.

**Ruling 10.** Driven: row `MK` (an entry of a menu of another window picked by keys: the Edit menu of the
second window posted, Down to `Undo`, Return); rows `QTa`/`QTb` (a Quit with three windows: the questions
come in the order the base asks them, and the log given again ends the fresh xschem with each wire saved
into its own file). Left as "Not driven" in issue 2313 by name: a log whose own lines open the Waveforms
window; ASE-L's roads.

**Ruling 11.** Not this part's; nothing done. The Limit of issue 2313 that named a measurement of mine is
reworded: with separate windows that press was not driven here.

**Ruling 12.** See "The runs on the copy as it stands" below.

### Rows seen red first

- **On the copy as it stood at this pass's start** (the first pass's build: a line at every door of the
  hand), the suite with the new rows: `O/p1/r_eager_1.out`, `RESULT: 15 FAILED (39 passed)`. Red: `H1a` (a
  window only crossed got its line), `H2a` (a second line after a travel), `H3a` (the session of three
  windows, the reader's `a_c1`: 21 window's lines where there are 9 changes of the window that work was
  done in), `S1a`, `S1b` (a script's switch, then a wire), `VAa`, `VAb`, `VDa`, `VDb`, `VBa`, `VBb`, `VCa`,
  `VCb` (the Waveforms window), `Wa`, `Wb` (the wrapper's word). Green there: `H1b`, `H2b`, `H3b` (with
  a line at every crossing the replay ended alike: these three are guards of the replay, the proof of
  the held form is in their `a` rows) and the 36 rows of the first pass.
- **On the code before the part** (`XSCHEM=/home/analog/g15f/src/xschem`, read only), the suite as it
  stood then (58 rows): `O/p1/r_base_1.out`, `RESULT: 51 FAILED (7 passed)`. Green there, the guards: `Ec`,
  `Na`, `Nb`, `NUa`, `NUb`, `T`, `Z`. Rows `MK`, `QTa` and `QTb` are among the 51: the Quit's questions come
  in the same order on the code before (`asked .drw tb.sch`, `asked .x1.drw t2.sch`) and its own lines
  are the same; the two window's lines before the wires are what is new, and without them the replay
  saved both wires into one file.
- **This pass's first cut of the writer** (before `log_front_loan()`): `O/p1/r_held_1.out`, rows `Na`,
  `Nb`, `NUa`, `NUb` red (F7); before the begin note at a command's end: row `KCa` with the place alone.
- **Issue 2232's suite with the tabs off**, this pass's first cut (before `log_front_forget()`):
  `O/p1/t2232_tabsoff_1.out`, `RESULT: 3 FAILED (12 passed)`, rows `R2232-S2`, `S4`, `S5` (F6); on the copy
  as it stands: `O/p1/t2232_tabsoff_2.out`, `RESULT: ALL PASS (15 checks)`.
- **`VSa`/`VSb`** were written on the copy as it stands and read off the running program
  (`O/p1/r_held_4.out`: the two rows with their measured values against a placeholder, the 58 others
  green), then seen red on the code before, with the whole suite as it stands (60 rows):
  `O/p1/r_base_2.out`, `RESULT: 53 FAILED (7 passed)` (the same seven guards green). `VSb` there: the
  replay is NOT stopped (`door 1`), all three wires land in the second sheet, `t2.sch` is written with
  two of them and the bench's file with none. On this code: stopped (`door 0`), the bench's wire in the
  bench and saved, the second sheet with its first wire, unsaved, nothing else written.

### Rows of the first pass that asserted a line AT a crossing, turned

- `C` (was: an Enter through the second window writes its line, the close writes none more): now the
  Enter writes nothing and the close's line is preceded by ONE window's line. It proves that the close is
  a line of work and that the line stands once.
- `P` (was "once at the door": a script's switch, an Enter, an Expose, a wire gave one line at the Enter):
  now "ONCE BEFORE THE WORK": the same steps give one line, right before the wire. It proves that neither
  the script's switch, nor the Enter into the window already in front, nor a visit by an Expose adds a line.
- `Da` (the tabs on, one tab detached to a window): the detached window's line no longer stands at the
  Enter into it. The log has that window in front since its detach (the tab in front was the one
  detached), so the wire and the save there need no line; the main window's line stands before the main
  window's wire. It proves that a detach leaves the log's window where the session's is.
- `DCa` (two tabs detached, the second after an Enter through the main canvas): no main window's line
  before the line of the door that opened the third sheet any more. That door's line is written after
  its window is made, the window is one made since the last line of work, and it is the log's window
  from then on. The replay ends as the session (`DCb`): the door does not read the window it is used in.
- `Ua` (a way up that a close writes): the window's line before `xschem go_back 0` now names the sheet
  the window showed when the command began (`blk.sch`, one level down), not the place alone. Proves the
  rule of the sheet at the command's begin.
Every `b` row of these pairs is unchanged: the replay ends as the session.

### Tabs alone, byte for byte

One rehearsed session with the tabs on and NO separate schematic window, run as a second xschem with a
session log of its own, once with the binary of the code before (`/home/analog/g15f/src/xschem`, read
only; its `src/xschem.tcl`, `src/util.c`, `src/scheduler.c` and `src/xinit.c` have the md5 of this copy's
base) and once with this copy's binary as it stands (`/home/analog/g15o/src/xschem` of 07:41:05). The
session (`O/p1/tabs_alone/tabs_alone.tcl`): the Cadence key set, three tabs by the File menu, a REAL
Waveforms window opened by the product and left through the main canvas, clicks on tabs, the four doors
of the hand on the main canvas (an Enter, the keyboard focus, a key, a posted menu), a script's switch of
tab, into the Waveforms window and back, the undo key, a key that the Cadence set binds on the canvas, a
tab closed with its question, a new tab with a bench, a descent and its way up, the tab bar's plus, a
save. The two logs, with the folders' names and the X server's window ids taken out (the header lines
`# launch:` and `# cwd:` left out):

    wc -l log3_before.txt log3_after.txt   ->  38 and 38
    cmp log3_before.txt log3_after.txt     ->  no output: THE SAME

(`O/p1/tabs_alone/log3_before.txt`, `log3_after.txt`, of the last sequence of runs. The comparison was
made three times in this pass, each time the same: `log_before.txt` against `log_after.txt` on the
writer's first cut, `log2_*` on the binary of 06:53:38 with `log_front_forget()`, `log3_*` on the binary
the runs below used.) And the suites
of issues 2171, 2232, 2292 and 2293 on three arms are in the runs below.

### The look cards (ruling 9), as the user types them, and the try off screen

Use two sheets that may be thrown away (copies of two of your own, say `/tmp/look/one.sch` and
`/tmp/look/two.sch`); nothing is saved in these cards. The Command window's title bar names the session
log's file; a wire is the key `w`, a click where it begins, a click where it ends, Escape.

**Card (a): two tabs, as before.**
1. `cd ~/dev/xschem-claude && ./sky130A/run.sh /tmp/look/one.sch --norecent`
2. File > `Open in new window`, pick `/tmp/look/two.sch` (it opens as the second tab). Draw a wire.
3. Click the first tab, draw a wire. Click the second tab, draw a wire.
4. Read the Command window. Expected, and the same as before this change: each click on a tab wrote
   `xschem new_schematic switch .drw /tmp/look/one.sch` or `... .x1.drw /tmp/look/two.sch`, each wire its
   `xschem wire ...`; no other line.
5. Quit, answering the questions with the discard.

**Card (b): a Ctrl-n window, work in each window by turns.**
1. The same start line. Ctrl-n (a blank window). In it File > `Open`, pick `/tmp/look/two.sch`.
2. Draw a wire in the new window. Move the pointer across the first window and back without doing
   anything there. Draw a second wire in the new window.
3. Go into the first window and draw two wires there.
4. Go back into the new window and draw one wire.
5. Read the Command window. Expected: nothing for step 2's crossing; ONE line
   `xschem new_schematic switch .drw /tmp/look/one.sch` before the first wire of step 3 and none before
   its second; ONE line `xschem new_schematic switch .x1.drw /tmp/look/two.sch` before the wire of step 4.
6. BEFORE quitting, in a terminal: `cp <the file the Command window's title names> /tmp/look/b.log`.
   Then quit, answering the questions with the discard.

**Card (c): that log given again in a fresh xschem.**
1. `cd ~/dev/xschem-claude && ./sky130A/run.sh /tmp/look/one.sch --norecent`
2. Tools > `Replay action log...`, pick `/tmp/look/b.log`.
3. Expected: a second window opens with `two.sch`; the first window's sheet has its two wires, the
   second window's its three, each where card (b) drew them; the second window is in front; nothing
   was asked and nothing was saved. Quit with the discard.

**Tried off screen** on a private display of 1366x768 with a window manager, in that form
(`XSCHEM=/home/analog/g15o/sky130A/run.sh tests/headless/gated_xschem.sh <sheet> --norecent --logdir <a
folder of mine> --command "cd <my folder> ; after 3000 {source card_<x>.tcl}"`), with a copy of the user's
`~/.xschem/xschemrc` and `startup_quiz_done` as the home's settings (the tabs on, the Cadence key set,
the Library Manager up), on two scratch copies of sheets of the tree. Scripts, reports, logs and
pictures: `/home/analog/gbs15/R15/O/p1/look/` (`card_a.tcl`, `card_b.tcl`, `card_c.tcl`, `helpers.tcl`,
`run_card.sh`; `report_a.txt`, `report_b.txt`, `report_c.txt`; `log_a.txt`, `log_b.txt`, `log_c.txt`;
`card_a.png`, `card_b.png`, `card_c.png`). What they showed:
- (a) the log's lines: `xschem load_new_window {.../look_two.sch}`, a wire, `xschem new_schematic switch
  .drw .../look_one.sch`, a wire, `xschem new_schematic switch .x1.drw .../look_two.sch`, a wire: the
  tabs' own lines at the clicks, nothing else.
- (b) the log's lines: `xschem new_schematic create_window {}`, `xschem load {.../look_two.sch}`, two
  wires, `xschem new_schematic switch .drw .../look_one.sch`, two wires, `xschem new_schematic switch
  .x1.drw .../look_two.sch`, one wire. The Command window shows the same (picture `card_b.png`: both
  windows and the Command window fit the screen; its title names the log's file). With these settings
  the pointer's crossing did not change the window in front; the wire key typed in the other window did.
- (c) `replay_action_log_run .../log_b.txt` in a fresh start of the same form answered 1; the second
  window is in front with `look_two.sch`; the first sheet holds 2 wires, the second 3, as card (b) ended.
- In the try the Load form is answered by a stand-in, the wires are events sent to the canvas (the wire
  key, two clicks, Escape), Ctrl-n is the key sent to the canvas, the tabs are their buttons invoked, and
  the replay's door is called by its command, not through the Tools menu's chooser.
- A slip of the try, not of the product: the first run of card (b) after a run of card (a) met the
  question about unsaved work kept beside a sheet (card (a) had drawn wires and left without saving, so
  autosave files stood beside my scratch sheets) and ended at its `timeout` (rc 124). The runner now
  removes those two files of mine by name before and after each card. A user who quits with the discard
  does not meet it.

### The runs on the copy as it stands

All on the copy as it stands: the binary `/home/analog/g15o/src/xschem` of 07:41:05, every run one start
behind the guard at `nice -n 15 ionice -c 3`, on a private display, with `TMPDIR=/home/analog/t15/o`, one
at a time (`O/p1/batch10.sh`; the verdict lines `O/p1/batch10.txt` and `batch10_fences.txt`; each run's
output `O/p1/runs10/<suite>.<arm>.out`; the table below from `O/p1/runs10_summary.txt`).

**The family: 43 suites on three arms, 129 runs: 118 PASS, 11 SKIP, 0 FAIL, 0 TIMEOUT.** Display 43 PASS;
`--logdir` 43 PASS; `--nogui` 32 PASS and 11 SKIP (each of the 11 is a suite that says it needs a display
and checked nothing there). The suites of issues 2171, 2232, 2292, 2293, 2303, 2327 and 2335 are the
third to the ninth line. Checks per suite, display / `--logdir` / `--nogui` (`PASS` where the suite's
banner gives no count; `0` where a suite's rows all need the display and it prints `skip:` lines):

    test_window_line_at_change_of_front_2313             60 / 60 / 0
    test_switch_with_no_name_refuses_2314                6 / 6 / 5
    test_log_lines_replay_as_the_session_went_2232       8 / 62 / 9
    test_tab_bar_doors_write_their_lines_2292            49 / 49 / 0
    test_new_tab_door_writes_its_line_2171               8 / 44 / 8
    test_three_door_lines_replay_as_the_session_2293     13 / 13 / 0
    test_put_down_selects_2303                           127 / 431 / 27
    test_menu_tick_value_in_log_2327                     40 / 43 / 6
    test_wave_selected_to_schematic_2335                 133 / 138 / 62
    test_actionlog_suppress_gate                         PASS / PASS / PASS
    test_apply_hilight_log                               PASS / PASS / SKIP
    test_ase_plot_difference_1727                        209 / 211 / 53
    test_cadence_window_hop_log                          PASS / PASS / SKIP
    test_ciw_actionlog_output                            25 / 25 / 25
    test_close_other_window_1720                         137 / 137 / SKIP
    test_close_schematic_ok_writes_discard_line_2231     3 / 12 / 4
    test_close_window_restores_prev_tab                  4 / 4 / 0
    test_context_menu_log                                8 / 8 / SKIP
    test_ctrl_w_asks_while_bench_runs_2200               21 / 23 / 2
    test_ctrl_w_asks_while_simulate_runs_2308            33 / 36 / 3
    test_drag_abort_backup_1716                          113 / 114 / 75
    test_hover_pin_release_2223                          41 / 43 / 13
    test_log_ends_as_session_2241                        10 / 73 / 10
    test_multi_window                                    15 / 15 / SKIP
    test_netlist_holds_window_1924                       133 / 133 / 17
    test_own_deselect_line_2278                          9 / 38 / 9
    test_rdw_window_1245                                 274 / 274 / 216
    test_replay_door_1619                                65 / 65 / 63
    test_run_from_session_keeps_windows_2122             10 / 10 / 1
    test_selflog_grep_guard                              392 / 396 / 392
    test_selflog_output                                  90 / 90 / SKIP
    test_status_label_follows_tab_2079                   12 / 12 / 0
    test_tab_close_under_quit_form_2105                  16 / 17 / 0
    test_thing_in_hand_given_up_by_u_2117                2 / 36 / 2
    test_way_down_busy_other_reason_2172                 27 / 32 / 18
    test_way_down_that_stays_stops_replay_2253           17 / 17 / 11
    test_wave_close_tab_asks_2306                        57 / 64 / 9
    test_wave_second_form_steps_2307                     15 / 15 / 6
    test_sod_pick_no_select_0204                         75 / 75 / SKIP
    test_verb_noun_descend_0200                          PASS / PASS / SKIP
    test_cmdmode_descend_0201                            130 / 130 / SKIP
    test_calc_pick                                       177 / 177 / SKIP
    test_rdw_keys_1245                                   107 / 107 / SKIP

The 11 skips, all on `--nogui`: `test_apply_hilight_log`, `test_cadence_window_hop_log` (no Tk),
`test_close_other_window_1720`, `test_context_menu_log`, `test_multi_window`, `test_selflog_output`,
`test_sod_pick_no_select_0204`, `test_verb_noun_descend_0200`, `test_cmdmode_descend_0201`,
`test_calc_pick`, `test_rdw_keys_1245` (each: no X).

**The fences: 10 suites on two arms (`--nogui`, display), 20 runs: 18 PASS, 2 FAIL** in the list's run:
`test_snprintf_fmt_1608` on both arms, `RESULT: 23 FAILED (25 passed)` (F10: that fence links the tree's
own `src/util.c` against link stubs of its own, and the writer's new references had no stub). After three
stubs were added to that suite's `stubs.c` text, it was run again on both arms: `RESULT: ALL PASS (48
checks)` twice (`O/p1/r_1608_x--nogui.out`, `O/p1/r_1608_x.out`). Checks per fence, `--nogui` / display,
of the list's run:

    test_issue_stamp                                     102 / 102
    test_home_isolation                                  123 / 123
    test_startup_quiz                                    814 / 899
    test_ase_saved_results_1705                          85 / 98
    test_registered_banner_1626                          10 / 10
    test_ase_simchoice_1395                              31 / 31
    test_fluid_capture_1817                              PASS / PASS
    test_snprintf_fmt_1608                               FAIL / FAIL
    test_no_untitled_litter                              30 / 31
    test_suite_watchdog_1403                             40 / 40

**After the stubs** (the one file that changed after the list is that suite's own text, and then the
header comment of my suite), run again one at a time behind the guard: `test_home_isolation`,
`test_registered_banner_1626`, `test_suite_watchdog_1403`, `test_snprintf_fmt_1608` and `test_issue_stamp`
on `--nogui` and on the display: 10 PASS (`O/p1/batch11_fences.txt`: 123, 10, 40, 48 and 102 checks on
each arm); my suite on three arms: `ALL PASS (60 checks)` on the display and on `--logdir`, 0 checks on
`--nogui` (`O/p1/batch12.txt`).

**Before the list, on the same source text**: issue 2232's suite run directly with the tabs off
(`R2232_TABS=0`, `O/p1/t2232_tabsoff_2.out`): `RESULT: ALL PASS (15 checks)`; my suite on the code before
(`O/p1/r_base_2.out`): `53 FAILED (7 passed)`, as it must be; the tabs-alone comparison and the three
look cards (above). `tclsh tests/headless/issue_stamp.tcl` answers `ISSUE-STAMP: ok (0 problems)`;
`make -q -C src` answers 0.

**Not run**: the full regression (not this part's to run); any suite outside this list; nothing on the
user's screen; the Shift-E probe of the first pass (not this part's by the driver's ruling).

### Confirm cards of this pass (asked; chosen; the other option; how to undo)

1. **Where the writer lives.** Asked: "at the one writer". Chosen: one function, `log_front_due()`, asked
   by the three places that put a live line into the log (`log_action()`, `log_action_noecho()`, the held
   click of `log_action_stash_select_at()`), with the begin and end of the outermost command told to it by
   the dispatcher `xschem()`. Other option: in Tcl, around `xschem log_action` (misses every line the C
   code writes itself). Undo: take out the three `log_front_due(...)` statements; everything else is dead
   code then.
2. **A window made since the last line of work needs no line.** Asked: the ruling says the log's window is
   set "after every logged line that itself leaves another window in front (the doors that open a window,
   a close)". Chosen: the writer keeps the list of contexts at the last live line; a window in front that
   was not there then is taken for the log's window, whether the door wrote its line before it made the
   window or after. Other option: a table of the doors that open a window. Undo: the `log_front_seen`
   loop in `log_front_due()`. A context that is freed is taken out of that list (`log_front_forget()`,
   from `free_xschem_data()`): without it the next window made could be given the freed address and be
   taken for the one that went (seen: issue 2232's suite with the tabs off, rows `S2`, `S4`, `S5` red on
   this pass's first cut, a stray `xschem new_schematic switch .x1.drw ...` after `xschem exit`).
3. **After a close of the log's window**, the log's window is the one the close left in front at the end
   of the outermost command (`log_front_command_end()`). Other option: "not known" (one more window's line
   after every such close). Undo: the `went` lines of `log_front_command_end()`.
4. **The close button of a window that is not in front** (`destroy_window()` lends that window's context
   for the close): the lender is told to the writer (`log_front_loan()`), so no line names the window
   that goes and the line is taken for one of the window in front. Other option: let the writer take the
   lent context for the window in front; the close's line was then preceded by the closing window's line
   and the replay closed it as the window in front, leaving another window in front than the session
   (rows `Na`, `Nb`, `NUa`, `NUb` red on this pass's first cut). Undo: the two `log_front_loan` statements.
5. **The sheet in the line** is the one the window showed when the command began; where the window came in
   front inside the command, the place alone (issue 2313's third Limit). Other option: always the sheet
   shown as the line is written (wrong after a command that changes the sheet and writes its line after:
   a way up). Undo: `log_front_begin()` and its callers.
6. **A window's line that a door or a typed line writes itself** (`xschem new_schematic switch ...`) sets
   the log's window: to the window it names where that is the window in front as it is written, else to
   "not known". Other option: parse the name and look the window up (more code for a typed line that names
   a window it then fails to bring in front).
7. **`src/xschem.tcl` is wholly the base's again**, `tab_line_way_up` included (the first pass let it
   write with separate windows too). The way up that a close writes is a live line and gets the window's
   line from the writer (row `U`). Other option: keep the first pass's change there (a second line).
8. **The rows open a REAL Waveforms window** (`library_new_view`, `ase::session_open`, `wviewer::open`) in
   `VA`, `VB`, `VD`, `VS`; `VC` and `P` keep the stand-in (the mark of the context and the viewer's own
   record), because the close of a real one asks its own questions (issues 2306 to 2308 have their suites).
9. **The Quit row (`QT`) drives schematic windows only**, three of them, with a stand-in for `ask_save`
   that reports who was asked: the order is the base's (seen on a build of the code before:
   `r_base_1.out`). The order of the questions with a Waveforms window among them is what the suites of
   issues 2306, 2307 and 2308 fence; they are in the list of the runs.
10. **A pair for ruling 4's stop (`VSa`/`VSb`)**, not asked for as a row: so that the Limit is a thing
    driven in the held form. Undo: take the pair out; nothing else names it but issue 2313's Tests.
11. **The second xschems of the suite work in their own folder** (`cd $d` as they start): a blank sheet
    one of them would save lands in the suite's scratch folder, never in the tree's root.
12. **The tip question's proof** names three texts of the code (`P_has` on `src/util.c` twice and on
    `src/scheduler.c`). Other option: a proof by a run (the bank's proofs are textual).

## First pass (16 December): measured first, each road by which another window comes in front (the code before, then the first pass's code)

The three sections from here to "Files changed" are the first pass's record, kept as it was written:
"this code" in them is the first pass's build (a line at every door of the hand), which the repair pass
replaced. The copy as it stands is described above.

Measured by running the finished suite on the build of before the batch
(`XSCHEM=/home/analog/g15base/src/xschem`, `O/p1/base_2313_e.out`; the functions concerned did not change
between that build and this copy's base) and on this copy. Three windows unless said: `tb.sch` in the main
window, `t2.sch` (`.x1.drw`) and `t3.sch` (`.x2.drw`) by File > `Open in new window`, the last in front.
"Session" is what the session did; "given again" is its log in a fresh xschem on the files as they were.

| road (row) | before: the log | before: given again | now |
|---|---|---|---|
| the real pointer into the main canvas, a wire, a save (`E`) | no window's line | wire and save in `.x2.drw`: `t3.sch` WRITTEN, `tb.sch` not | `switch .drw tb.sch` before the wire; ends as the session |
| an Enter through `.x1.drw` (`X`) | none | `t3.sch` written for `t2.sch` | `switch .x1.drw t2.sch`; as the session |
| the keyboard focus to `.x1`, `mouse_follows_focus` 0 (`F`) | none | `t3.sch` written | the line; as the session |
| a key (`u`) typed in `.x1.drw`, the pointer on no canvas (`K`) | `xschem undo` alone | `t3.sch` written | the window's line, then `xschem undo`; as the session |
| the same under the Cadence key set (`src/cadence_style_rc`), the canvas-bound key `0` (`KC`) | `xschem unhilight_all` alone | `t3.sch` written | the window's line, then `xschem unhilight_all`; as the session |
| the main window's File menu posted (`M`) | none | `t3.sch` written | `switch .drw tb.sch`; as the session |
| an Enter through `.x1.drw`, File > `Close schematic` there (`C`) | `destroy .x1.drw` alone | the window is closed from `.x2.drw`, which stays in front: `t3.sch` written | the window's line (twice: the hand's and the close's), the close; the main window in front after it, as the session |
| a script's switch to `.x1.drw`, File > `Close schematic` (`CS`: the reader's case of 14 December) | `destroy .x1.drw` alone | `t3.sch` written | the window's line before the close's; as the session |
| the close button of `.x1`, which is not in front (`N`) | `destroy .x1.drw` | as the session (the window in front stays) | the same: no line more |
| the close button of `.x1`, one level down in a block and not in front (`NU`) | `destroy .x1.drw` alone (no way up) | as the session | the same: no line more |
| `.x1.drw` one level down in a block, a script's switch to it, the close key's command (`U`) | `go_back 0`, `destroy` | the way up is carried out in `.x2.drw`, `t3.sch` written | `switch .x1.drw` (the place alone), `go_back 0`, `destroy`; as the session |
| an Enter through `.x1.drw`, a click on R2, Delete, `u`, redo, a wire, a save (`Q`) | no window's line | **R3 of `t3.sch` is deleted and `t3.sch` written** | the line before the click's; R2 of `t2.sch`, as the session |
| an Enter through `.x1.drw`, a wire typed there, a click on it, the key `q` and its form answered OK with `tag=XQ` (the form stood in for), a wire, a save (`QF`) | no window's line | **the tag is written on a wire of `t3.sch`**, `t3.sch` written with both wires | the line before the first wire; the tag on the wire of `t2.sch` and on no other sheet, as the session |
| a copy carried from `.x1.drw` into the main canvas and given up with `u` (`Y`) | no window's line | `t3.sch` written | both windows' lines; as the session (see F2) |
| the tabs on, one tab detached to a window: an Enter into it, a wire, a save, an Enter into the main canvas, a wire, a save (`D`) | none | both wires in `t2.sch`, `tb.sch` not written | each window's line; as the session |
| the tabs on, two tabs detached to windows (the second after an Enter through the main canvas), a script's switch to the first, File > `Close schematic` there (`DC`) | the two `detach` lines and `destroy .x1.drw`, no window's line | the window is closed from `.x2.drw`, which stays in front: `t3.sch` written | `switch .drw tb.sch` at the Enter, `switch .x1.drw t2.sch` before the close; the main window in front after it, as the session |
| the tabs on, three tabs: a click on a tab, the four doors on the main canvas, a script's switch, a close (`T`) | the tabs' lines | | the same lines, byte for byte |
| a script's switch, then a wire (`P`) | none | (in the window the replay has in front) | none: as with tabs (a Limit) |
| through a Waveforms window to the main window (`P`, a stand-in by the viewer's own record) | none | | the main window's line; none for the Waveforms window's place |
| Shift-E in the Waveforms window (issue 2335), the tabs off (a probe, not a row) | (the base has no issue 2335) | | the press's one line, `wviewer::waves_to_schematic ...`, and no window's line at the press (the product's own switch); the next door of a hand writes its window's line with the sheet the press walked to. The press's line given again in the same start: green (band `X2335-L`). The whole log given again in a FRESH xschem: NOT measured (it needs the ASE-L session and its Waveforms window up there); in the issue's Limits |

The card's note "every window the log worked in drawn at the end" was not chosen and is not built:
a replay draws the window in front at its end (issue 2294's Limit); not measured again here.

## First pass: the suites, and how each row was seen red

`tests/headless/test_window_line_at_change_of_front_2313.tcl` (display only: `dcases`). Every pair is a
second xschem with its own `--logdir` (the session) and a third (the replay) on the files as they were,
started with a `--logdir` of its own too. 36 checks.
- Red on the build of before the batch, one run of the whole suite as it stands
  (`O/p1/base_2313_e.out`, 29 red of 36):
  `Ea Eb Xa Xb Fa Fb Ka Kb KCa KCb Ma Mb Ca Cb CSa CSb Ua Ub Qa Qb QFa QFb Ya Yb P Da Db DCa DCb`.
- Green there, as guards: `Ec` (a log of before is read as it was), `Na` `Nb` (the close button of a
  window not in front), `NUa` `NUb` (the same with that window one level down: measured on both builds
  after `tab_line_way_up` lost its test of the setting, the same lines on both), `T` (the tabs: its
  expected lines are the base's own), `Z`.
- `KC`, `QF` and `DC` were written after the cure, their expected values read off this copy's running
  program, and then seen red on the base. `DC` as first written (ONE detached window) had its replay row
  green on the base (`O/p1/base_2313_b.out`: the detached window is in front at the replay anyway); it was
  made a road of two detached windows, and both its rows are red there.
- `Ya` `Yb` were also red on this part's own first cut (F2): `O/p1/after_2313_b.out`.
- A first run on this copy before any change of the source (`O/p1/before_2313_b.out`): 22 red of 25.

`tests/headless/test_switch_with_no_name_refuses_2314.tcl` (both lists).
- Red on the binary not yet built again (`O/p1/before_2314_nogui.out`): `O2314-1`, `-2`, `-4`, `-5`.
- `O2314-3` (the two forms' words) is a guard, green before; `O2314-6` (typed in the Command window)
  was written after the build, its text read off the running program.

Row `R2232-U5` of `test_log_lines_replay_as_the_session_went_2232` is turned (`twin 0 1` to `twin 1 1`).

## First pass: what I ran

Every start behind the guard (`sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 ...`),
one process tree at a time, `env -u DISPLAY AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t15/o`, through
`tests/headless/run_suites.sh` (the batches) or `tests/headless/gated_xschem.sh` (single runs and probes).
The outputs are in `/home/analog/gbs15/R15/O/p1/`.

**The copy as it stands at the end.** No file of the product changed after 04:03:22 (`src/xschem` is of
04:03:47; `make -q -C src xschem` answers 0). The suite of issue 2313 changed last at 04:38 (rows `KC`,
`QF`, `DC`, `NU`; the replays started with a session log of their own) and was run after that; the suite of
issue 2314 at 04:05:31, before the second batch.

1. **The two builds** after the C changes (`make -C src`, serial): `make_1.log`, `make_2.log`, rc 0, no
   warning line.
2. **This part's two suites as they stand, three arms** (`batch5.txt`, 04:38:25 to 04:38:57):
   `test_window_line_at_change_of_front_2313`: display PASS 36 checks, `--logdir` PASS 36 checks, `--nogui`
   PASS 0 checks with two `skip:` lines (`O2313-E to O2313-D ... (no display)`, `O2313-Z`);
   `test_switch_with_no_name_refuses_2314`: display PASS 6, `--logdir` PASS 6, `--nogui` PASS 5 with one
   `skip:` line (`O2314-6 the line typed in the Command window (no display)`).
3. **The suite of issue 2313 as it stands on the build of before the batch** (`base_2313_e.out`):
   `RESULT: 29 FAILED (7 passed)`; green there: `Ec`, `Na`, `Nb`, `NUa`, `NUb`, `T`, `Z`.
4. **The family and the neighbours on the final code of the product, three arms** (`batch2.txt`, 04:07:05 to
   04:20:58; 36 suites, 108 arms): **102 PASS, 6 SKIP, 0 FAIL, 0 TIMEOUT.** The six SKIP are suites that
   check nothing without a display and say so themselves (`RESULT: SKIP`), all on `--nogui`:
   `test_close_other_window_1720`, `test_context_menu_log`, `test_cadence_window_hop_log`,
   `test_multi_window`, `test_apply_hilight_log`, `test_selflog_output`. Checks by arm (`pass`: a suite
   that prints no count; the suite of issue 2313 held 28 of its 36 checks then, see item 2):

| suite | display | logdir | nogui |
|---|---|---|---|
| `test_window_line_at_change_of_front_2313` | 28 | 28 | 0 |
| `test_switch_with_no_name_refuses_2314` | 6 | 6 | 5 |
| `test_log_lines_replay_as_the_session_went_2232` | 8 | 62 | 9 |
| `test_tab_bar_doors_write_their_lines_2292` | 49 | 49 | 0 |
| `test_three_door_lines_replay_as_the_session_2293` | 13 | 13 | 0 |
| `test_close_schematic_ok_writes_discard_line_2231` | 3 | 12 | 4 |
| `test_close_other_window_1720` | 137 | 137 | SKIP |
| `test_new_tab_door_writes_its_line_2171` | 8 | 44 | 8 |
| `test_way_down_busy_other_reason_2172` | 27 | 32 | 18 |
| `test_way_down_that_stays_stops_replay_2253` | 17 | 17 | 11 |
| `test_context_menu_log` | 8 | 8 | SKIP |
| `test_cadence_window_hop_log` | pass | pass | SKIP |
| `test_selflog_grep_guard` | 392 | 396 | 392 |
| `test_close_window_restores_prev_tab` | 4 | 4 | 0 |
| `test_ctrl_w_asks_while_simulate_runs_2308` | 33 | 36 | 3 |
| `test_multi_window` | 15 | 15 | SKIP |
| `test_netlist_holds_window_1924` | 133 | 133 | 17 |
| `test_tab_close_under_quit_form_2105` | 16 | 17 | 0 |
| `test_apply_hilight_log` | pass | pass | SKIP |
| `test_wave_selected_to_schematic_2335` | 133 | 138 | 62 |
| `test_thing_in_hand_given_up_by_u_2117` | 2 | 36 | 2 |
| `test_put_down_selects_2303` | 127 | 431 | 27 |
| `test_own_deselect_line_2278` | 9 | 38 | 9 |
| `test_menu_tick_value_in_log_2327` | 40 | 43 | 6 |
| `test_actionlog_suppress_gate` | pass | pass | pass |
| `test_ciw_actionlog_output` | 25 | 25 | 25 |
| `test_selflog_output` | 90 | 90 | SKIP |
| `test_log_ends_as_session_2241` | 10 | 73 | 10 |
| `test_replay_door_1619` | 65 | 65 | 63 |
| `test_status_label_follows_tab_2079` | 12 | 12 | 0 |
| `test_ase_plot_difference_1727` | 209 | 211 | 53 |
| `test_ctrl_w_asks_while_bench_runs_2200` | 21 | 23 | 2 |
| `test_drag_abort_backup_1716` | 113 | 114 | 75 |
| `test_hover_pin_release_2223` | 41 | 43 | 13 |
| `test_rdw_window_1245` | 274 | 274 | 216 |
| `test_run_from_session_keeps_windows_2122` | 10 | 10 | 1 |

5. **The fences, two arms** (`batch2_fences.txt`, 04:20:58 to 04:26:11; 9 suites, 18 arms): **18 PASS.**

| suite | nogui | display |
|---|---|---|
| `test_issue_stamp` | 102 | 102 |
| `test_home_isolation` | 123 | 123 |
| `test_startup_quiz` | 814 | 899 |
| `test_ase_saved_results_1705` | 85 | 98 |
| `test_registered_banner_1626` | 10 | 10 |
| `test_ase_simchoice_1395` | 31 | 31 |
| `test_fluid_capture_1817` | pass | pass |
| `test_snprintf_fmt_1608` | 48 | 48 |
| `test_no_untitled_litter` | 30 | 31 |

   **Five fences again after the last change of the suite and of the papers** (`batch6_fences.txt`,
   `batch7_fences.txt`, 04:40:00 to 04:44:24; `--nogui` and display): 10 PASS of 10 arms:
   `test_issue_stamp` 102 and 102 checks, `test_registered_banner_1626` 10 and 10, `test_home_isolation`
   123 and 123, `test_selflog_grep_guard` 392 and 392, `test_suite_watchdog_1403` (its row about every
   registered suite; not in the batch above) 40 and 40.
6. **The first batch**, on this part's first cut (before F2's cure; `batch1.txt`, 03:53:23 to 04:01:52; 20
   suites, 60 arms): 55 PASS, 5 SKIP (the first five of item 4's list), 0 FAIL. Superseded by item 4.
7. **Probes** (each one xschem through `gated_xschem.sh`):
   - `probe_wsg.tcl` (`probe_wsg.out`, `wsg_log/Xschem.log`): the suite of issue 2335 with the tabs OFF and
     the log on: 137 pass, 1 red (`X2335-W`, "a design the press opened in a new tab ... the tab that was
     shown is shown": `.drw` for `.x2.drw`); its band `X2335-L` (the press's line, and that line given again
     in the same start) green.
   - `probe_wsg_off.tcl` (`probe_wsg_off.out`): the same with this part's doors taken out in Tcl
     (`window_by_hand` a plain call, `window_front_line` and `tab_line_log` doing nothing): the SAME one row
     red with the same value, 137 pass. So that red is not made by this part (F5). The same probe timed the
     doors: one `window_front_note` 1.4 microseconds, a door that changes nothing 2.9 microseconds (2000
     calls each, one run, the load about 7).
   - `probe_tabs_viewer.tcl` (`probe_tabs_viewer.out`, `tv_log/Xschem.log`): the suite of issue 2335 as it
     is (the tabs on, a real Waveforms window, the log on) with a counter on `window_front_line`: ALL PASS
     (138 checks); the doors asked 125 times, wrote 0 lines; no `new_schematic switch` line in the log.
8. **The lists and the papers**: `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15o`:
   terminators 2, no duplicate, `quiz: complete=1`, no stray entry;
   `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

**Not run**: the full regression (not this part's to run); any suite outside items 4 and 5; nothing on the
user's screen, on `:0` or on the dev display (every start `AUDIT_DISPLAY=private`); no simulator by hand.
The suites of item 4 and four of the nine fences of item 5 were NOT run again after the last change of
the suite of issue 2313 (no file of the product changed since; the five fences that read the suites' and
the papers' text were).

## Files changed (`git status --short`, this part, as the copy stands)

```
 M doc/claude/issues/2171-the-door-into-a-new-tab-writes-the-line-that-makes-its-tab-into-the-session-log.md
 M doc/claude/issues/2232-lines-of-the-session-log-that-did-not-replay-as-the-session-went.md
 M doc/claude/issues/2292-session-log-the-tab-bars-plus-and-close-tab-write-their-lines.md
 M doc/xschem_man/developer_info.html
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/util.c
 M src/util.h
 M src/xinit.c
 M tests/headless/test_log_lines_replay_as_the_session_went_2232.tcl
 M tests/headless/test_snprintf_fmt_1608.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2313-session-log-with-separate-windows-the-window-a-hand-brings-in-front-has-its-line.md
?? doc/claude/issues/2314-xschem-switch-with-no-name-refuses-with-a-sentence.md
?? doc/claude/left_1915_batch/receipts/R15-O-fix.md
?? tests/headless/test_switch_with_no_name_refuses_2314.tcl
?? tests/headless/test_window_line_at_change_of_front_2313.tcl
```

Nothing is committed. `src/xschem.tcl` is not in the list any more (the base's again); `src/util.c`,
`src/util.h` and `tests/headless/test_snprintf_fmt_1608.tcl` are new in it. The third pass changed, of
these 17: `src/util.c`, `src/util.h`, `src/scheduler.c`, issue 2313's suite, issue 2313's file and this
receipt; the list is the same 17 at its end. The last small pass changed, of these 17: `src/util.c`
(one statement, three comments), `src/scheduler.c` (one comment), issue 2313's suite (rows `SS`, three
comments), issue 2313's file and this receipt; the same 17 at its end.
`doc/claude/issues/NUMBERING.md` is not touched (the driver's). Probes, logs and outputs are in
`/home/analog/gbs15/R15/O/p1/` (the third pass's in `/home/analog/gbs15/R15/O/p2/`), outside the copy.

## Join (as the copy stands)

- `src/callback.c` and `src/xschem.tcl`: not touched.
- `src/util.c`: the block of issue 2313 stands between `log_action_flush_pending()` and the comment
  "Append one action to the log" (the variables and functions named in this part's head), with one
  forward declaration of `log_front_due()` before `log_action_flush_pending()`; one statement each in
  `log_action_stash_select_at()`, `log_action()` and `log_action_noecho()`. `src/util.h`: the prototypes
  of the functions that are not static (named in this part's head), after `log_action_on`.
- `src/scheduler.c`, none of its places beside another item's: (1) the `switch` branch of
  `xschem_cmds_s()`; in the `log_action` branch of `xschem_cmds_l()`: (2) `log_front_unit();` in the
  `-reset` arm, (3) `log_front_stretch(1)` and `(0)` in the `push` and `pop` of the `-suppress` arm,
  (4) `log_front_given_line(1)` ... `(0)` around the line of the `-noecho` arm and of the bare-line
  arm; in the dispatcher `xschem()`: (5) a block of its own after `++xschem_depth;` that calls
  `log_front_command_begin(ev, xschem_depth == 1);` and (6) `log_front_command_end();` before
  `if(xschem_depth == 1) sel_dim_sync();`. After a join a build says whether a call is missing (each
  function is called from `src/scheduler.c`), and
  `/usr/bin/grep -n 'xschem switch: the name of a tab or window' src/scheduler.c` answers one line.
  A part that adds a way to keep lines out of the log from Tcl other than `-suppress push`/`pop`, or
  a way to give a line other than `xschem log_action <line>` and `-noecho`, is not seen by (3) and (4).
- `src/xinit.c`: two statements around the close's line in `destroy_window()` and one at the top of
  `free_xschem_data()`, right after `window_wait_forget(xctx);`.
- `src/startup_quiz_bank.tcl`: two entries right after the entry `tab-click-in-session-log`
  (`window-in-front-in-session-log`, topic `Separate windows`; `switch-with-no-name-refuses`, topic
  `Scripts`). The proofs quote `if(!log_text_is_comment(s)) log_front_due(s);`, the writer's own
  `"xschem new_schematic switch "` and `if(xschem_depth == 1) log_front_command_end();`, and
  `"xschem switch: the name of a tab or window is "`: lines of this part alone.
- `tests/headless/test_snprintf_fmt_1608.tcl`: three link stubs (`get_save_xctx`, `Tcl_Merge`, `Tcl_Free`)
  with one comment, right after the stub `Tcl_DStringFree` and before the closing brace of `stubs.c`'s
  text. A part that adds a reference to `src/util.c` adds its stub there too.
- `tests/run_regression.tcl`: `"headless/test_switch_with_no_name_refuses_2314"` in `hcases` and in
  `dcases`, `"headless/test_window_line_at_change_of_front_2313"` in `dcases` alone (its rows need the
  display, as issue 2293's), each before `"headless/test_no_untitled_litter"`. As in the first pass.
- Older papers changed: a dated note "CURED BY ISSUE 2313" in front of the Limit of issues 2171, 2232
  and 2292 that this part cures, worded for the held form; their measured text is left.
- Row `U5` of issue 2232's suite was turned in the first pass and is as it was left then.
- Issue 2303's rule (`start_let_go_own()`, `src/save.c`) is not changed (F3).

## Confirm cards of the first pass, as they stand now

1. **When the line is written**: superseded by the driver's ruling (held); see the repair pass.
2. **Which windows**: by the kind of window (a top-level schematic window beside the main one), not by
   the setting. Stands; now `log_front_separate()`. Undo: `!tclgetboolvar("tabbed_interface")` there.
3. **The way up and the save of a close's question** are lines of work and get the window's line with
   separate windows (row `U`). Stands, by the writer; `tab_line_way_up` is the base's again.
4. **A menu posted in another window**: writes nothing now; a pick that writes a line gets the window's
   line (rows `M`, `MK`).
5. **The close of the window in front**: a line of work; ONE window's line before it where the log has
   another window in front, none else (rows `C`, `CS`).
6. **A Waveforms window's place is never written.** Stands (`log_front_due()` asks `wave_viewer` first).
7. **The window's line is no command's own line.** Stands; it is put into the file by the writer itself,
   so there is no `-front` flag any more (rows `W`, `Y`).
8. **`xschem switch` with NO word at all** raises too. Stands.
9. **A tip question for issue 2314.** Stands.
10. **Registration** of issue 2313's suite in the display list alone. Stands.
11. **The stamps name `87d1c663c`.** Stands.
12. **`doc/xschem_man/developer_info.html`** and the description of `switch`: one sentence. Stands.

## What changed that nobody asked for (against the code before; as the copy stands)

- With a separate schematic window open, the Command window and the log show one line
  `xschem new_schematic switch <window> <file>` before the first line of work in a window the log does
  not have in front. Nothing for a window only crossed.
- With the tabs on and a Ctrl-n window or a detached tab: the same (the driver's ruling: wanted). With
  tabs alone, also with a Waveforms window beside them: no byte (row `T`; "Tabs alone" above).
- With separate windows a close one level down has the window's line, with the sheet it showed, before
  its way up; the save of a close's question likewise.
- A script that ran `xschem switch` or `xschem switch {}` outside a `catch` stops at that line now.
- Since the third pass (ruled, named here because a log reads differently): one line `xschem
  new_schematic switch <window> <file>` more before the line of a door that makes a window, where the
  door is used in a window the log does not have in front (row `DCa`); before the own line of a replay
  run inside the session where the log has another window in front than the one it began in; and as
  the FIRST line of work of a session that begins with a separate schematic window, also where that
  work is in the window the start left in front.
- Since the last small pass (ruled): in a session that begins with a separate schematic window, the
  line that the status bar's snap or grid entry writes as the pointer leaves it has the window's line
  before it where it is the session's first live line and the pointer came through a sheet.

## Gaps I know of

As the copy stands after the third pass. What was NOT driven, or driven by a stand-in:
- **The rule of the third pass** is driven by typed doors (`xschem schematic_in_new_window`, `xschem
  symbol_in_new_window`), a typed `replay_action_log_run`, a script's start and, for the waiting
  command, the real door `xschem simulate` with the simulator's wait stood in for (the proc `simulate`
  replaced). Not driven: Tools > `Replay action log...` through its chooser inside a logged session; a
  foreground simulator's own wait; the external editor's and the GAW viewer's waits; a launch with two
  sheets and the tabs off (`cadence::open_launch_sheet`); the menu's entries of the two typed doors
  with the rule (the closing read drove File > `Open selected schematic in new window`, which was
  right before the rule and writes a line of its own first).
- **Where the first live line of a session of two windows comes by a road that notes no windows**:
  cured in the last small pass for the pointer's way (an outermost Enter of a drawing area notes
  them; rows `SS`, the status bar's snap entry). What is left, by the code, not driven: no typed line,
  menu's pick, key, button or Enter of a drawing area before that line while another window than the
  start's is in front (a script that switches and writes a line; the keyboard focus alone with
  `mouse_follows_focus` off). The grid entry has the same binding as the snap entry and was not
  driven by a row of its own.
- **Rows `WT` are a guard with a stand-in** (last small pass): the product's own foreground wait of
  Simulate lets no click or key of another window through (the short closing read drove it), so no
  road of the product is known that carries a key or a button out inside another command while the
  hand is in another window.
- **The hand's events**: an Enter is sent to the canvas (its own binding runs) in every row but `E`, which
  moves the real pointer; the keyboard focus (row `F`) is a FocusIn sent to the toplevel with
  `mouse_follows_focus` 0; a key (rows `K`, `KC`, `Q`, `QF`) is sent to the canvas; a menu is posted by
  `post` (rows `M`, `MK`; in `MK` the Down and Return keys are sent to the posted menu); the close button
  (row `N`) is the window manager's protocol script. A window manager's own focus change and a click on a
  title bar were driven by the second reading, not by me.
- **The look cards** were tried off screen by events sent to the widgets (the wire key, a click, Escape,
  Ctrl-n, the tabs' buttons), the Load form stood in for by its answer, and the replay's door called by
  its command (`replay_action_log_run <file>`), not through Tools > `Replay action log...` and its chooser.
  The user's Windows X server needs the user's own look.
- **A door that leaves another window that was already open in front and writes its own line after it did**
  (not a close, not a new window: a hop between windows that logs itself): the writer asks which window is
  in front as the line is written, so the arrived window's line stands BEFORE the door's line. Driven only
  as far as the family's suites drive such doors (`test_cadence_window_hop_log`, whose door writes the
  window's line itself). No row of mine.
- **A replay run inside a logged session with a separate window**: driven now (rows `RI`, the closing
  read's pair); a file that closes a window and opens another, and a file whose first line names its
  window, were driven by the closing read on the repair pass's code and not again by me.
- **A door that makes a window and writes its only line after it did, used in a window the log does not
  have in front**: cured by the rule of the third pass (rows `TD`, `TY`, `DC`). The door that READS its
  own window through the menu, `Open selected schematic in new window`, writes `xschem unselect_all`
  before it makes the window and had its window's line already.
- **The form of the key `q` for a device** (`edit_prop`): not driven (row `QF` drives a wire, its form
  stood in for). The undo in memory: not driven.
- **A Quit with a Waveforms window among several windows**: not driven by a row of mine (row `QT` has
  three schematic windows); the suites of issues 2306, 2307 and 2308 are in the runs.
- **Shift-E in the Waveforms window with separate windows** (issue 2335): not this part's by the driver's
  ruling; the first pass's probe was not repeated on the held form.
- **A log whose own lines open the Waveforms window; ASE-L's roads that lend or leave the design's
  window**: not driven (named in issue 2313's Limits).
- **Without a display** there are no windows: the suite of issue 2313 prints two `skip:` lines and checks
  nothing there; the writer is asked there too and finds no separate window. The family's suites ran on
  `--nogui`.
- **1366x768**: nothing of this part adds a form, a box or a status line. The look cards were tried at
  that size.

## Findings

### F1 HIGH, older, the item's own road (cured): given again, a session of separate windows wrote another window's file and deleted another window's device

Measured in the first pass at every road (row `Qb` on the code before: the click and the Delete key of
the second window took R3 of the third window's sheet, and `t3.sch` was written without it). Cured now
wherever a line of work follows, whoever brought the window in front (rows of roads `E` to `U`, `S1`,
`VA` to `VD`).

### F2 HIGH, made by the first pass's first cut, cured there, and held by the held form: the window's line was taken for the line of a copy's start

`hand_start_line()` (`src/save.c`) took the first pass's line for the line of a start. In the held form
the window's line is put into the file by `log_front_due()` itself, not through `log_action()`: the
wrapper's word and the start's note do not see it (rows `Ya`, `Yb`, `Wa`).

### F3 LOW, older, beside the item (not built; the driver ruled: left): issue 2303's Limit about separate windows

`start_let_go_own()` (`src/save.c`) still writes no line for a start that lets the selection go and ends
in no put-down while a separate schematic window is open. Issue 2313's Limits carry the second
reading's measurement.

### F4 MEDIUM, older (cured by the held form): a script's or the product's own switch wrote no line

Rows `S1`, `VA`, `VB`, `VC`, `VD`: red on the first pass's build, green now.

### F5 LOW, beside the item, not this part's (the driver takes it to the gate's join): row `X2335-W` of issue 2335's suite is red with the tabs off

As in the first pass; not looked at again.

### F6 HIGH, made by this pass's first cut and cured in it: a window made after a close was taken for the window that went

The writer keeps the contexts that were there at the last live line. After `xschem exit` of the main
window's sheet with a second window open (the other sheet is taken in, the emptied window goes) the next
window made was given the freed context's address, was taken for a window that had been there, and its
line `xschem new_schematic switch .x1.drw <file>` was written BEFORE the line of the door that makes it:
given again, the replay stopped there (no such window yet). Seen in issue 2232's suite with the tabs off
(rows `R2232-S2`, `S4`, `S5`, and through them `R2232-T1` on the `--logdir` arm; `O/p1/t2232_tabsoff_1.out`).
Cured: `free_xschem_data()` tells the writer (`log_front_forget()`), which drops the address everywhere.
The first run of the whole list was stopped by me at that red (see "About my own runs").

### F7 MEDIUM, made by this pass's first cut and cured in it: the close button of a window not in front was written as a close of the window in front

`destroy_window()` lends the closing window's context for the close; the writer took it for the window
in front and put that window's line before the close's: the replay closed it as the window in front and
ended with another window in front than the session (rows `Na`, `Nb`, `NUa`, `NUb` red). Cured:
`log_front_loan()`.

### F8 HIGH as the closing read drove it (its F2), cured in the third pass: a replay run inside a logged session was written under the line of the window it ARRIVED in

What I wrote here after the repair pass (work after the replay lacks its line) did not occur when the
reader drove it. What did: the replay's own line is written after the file ran, with the window the
replay left in front, and the writer put THAT window's line before it; the log given again ran the
file from the wrong window and saved the bench with two wires for three. Cured by the rule of the
third pass (the own line of a stretch that wrote none belongs to the window the stretch began in), rows
`RIa`, `RIb`, seen red first. The note is taken at Tcl's `xschem log_action -suppress push` and `pop`
and counts only where the stretch left another window in front, so the brackets around things that
give the front back take no line away from the common road (my worry of the repair pass).

### F9 LOW, older, beside the item (answered by the closing read): a wire typed one level down is refused, and the log says so

In the rehearsed tabs-only session (`O/p1/tabs_alone/tabs_alone.tcl`) the line `xschem wire 0 0 100 0`
typed in the Command window after `xschem descend -inst x1` IS in both logs, as the comment `# failed:
xschem wire 0 0 100 0` (my comparison counts live lines, so I missed it): under the Cadence key set the
descent opens the block read-only and the typed wire is refused with a sentence (`xschem wire:
schematic is read-only (use Edit > Make Editable to enable editing)`). Nothing is wrong there.

### F10 MEDIUM, made by this pass and cured in it: the fence of issue 1608 no longer built its driver

`tests/headless/test_snprintf_fmt_1608.tcl` compiles the tree's own `src/util.c` and links it against
link stubs that the suite writes itself (`stubs.c`), one for each thing `util.c` refers to and does not
define. The writer of this part refers to `get_save_xctx()`, `Tcl_Merge()` and `Tcl_Free()`: the driver
did not link, row `G11` said so and every `G` row failed with it (`RESULT: 23 FAILED (25 passed)` on both
arms, in the whole list's run). Cured in the suite, as the issues before did it (2117, 2303, 2225,
2254): three stubs with a comment; `ALL PASS (48 checks)` on both arms. It showed only in the whole
list: the first held build of this pass never reached the fences (its list was stopped at F6).

### F12 HIGH as the closing read drove them (its F1 and F3), cured in the third pass: a typed door that reads its window, and a session that begins with two schematic windows

- A typed (or a script's) `xschem schematic_in_new_window` in a window the log does not have in front
  had no line of that window before it; the log given again carried the door out in the window the
  replay had in front, drew the wire into the bench and wrote that file. Cured by the rule of the third
  pass, rows `TD` (and `TY` for `xschem symbol_in_new_window`), seen red first.
- The first line of work of a session that begins with two schematic windows had no window's line; the
  log given again in an xschem started the same way drew both wires into the second sheet and wrote
  that file. Cured (rows `ST`), seen red first.
- The two met in one session (found by reading my own first build of the rule, HIGH of the same kind,
  made and cured in the third pass): the first line of such a session is a typed door that reads its
  window. Rows `SD`, seen red on the first build of the rule.

### F13 LOW, in the new code, by reading (third pass; not driven beyond rows `WT`): what a waiting command and a keyboard-only window leave

- Inside a command that waits in an event loop of its own, the window and its sheet are noted again at
  a key or a button of a drawing area, a typed line and a menu's pick; a line written there by another
  road names its window by the place alone where the window came in front during the wait (issue
  2313's Limits). *The last small pass (ruling 30)*: the short closing read drove the product's own
  foreground wait of Simulate and no click or key of another window was carried out while it waited;
  the road does not arise there, and the note is a guard.
- The window a door's line belongs to is noted as the door's key ARRIVES. A key typed in a window that
  only the keyboard brought in front (the pointer on no canvas) brings its window in front inside its
  own command (`handle_window_switching()`, `src/callback.c`, which this part does not touch), so the
  note is the window that was in front before. For the doors by key that I read: Alt-e writes a line of
  its own before it makes its window (`xschem unselect_all`), which gets the right window's line;
  Ctrl-n does not read its window (one line that may name the other window, the same end). I found no
  door by key that reads its window and writes its only line after the window is made. In the Limits.
- By its code the key Alt-i (`symbol_in_new_window(0)` called from `callback()`) writes no line at all,
  where the menu's entry and the typed command write theirs: older, beside the item, not driven.

### F14 WITHDRAWN (the last small pass, ruling 32): the first wire in a tab just opened IS drawn; the Tip of the day lay over the place my script clicked

Not a fault of the product. The short closing read measured it (the first wire drawn at once in 20 of
20 on the code before, on the landed code and on the copy, with the Tip gone; never with the Tip
where the hand clicks: the wire key reaches the sheet, both clicks land on the Tip, the Escape closes
it), and my own try of the last small pass met the same: the widget under the pointer at the first
wire's place was `.startup_quiz.q`; with the Tip closed first the wire is drawn with no click before
it. What made the wire appear in my third pass was the Tip going away, not the click on the sheet.
Look card (a) step 2 says "answer or close the Tip of the day first" now. What I wrote then, kept as
the record:

Look card (a), both tries of the third pass, the tabs on, the user's settings: after File > `Open in
new window` had opened the second tab (the entry invoked and the Load form stood in for), the real key
`w`, two real clicks and Escape drew no wire and wrote no line, with the keyboard at the canvas by Tk's
word; after one real click on an empty place of that sheet the same keys drew it. Not this part's code
(the same on a tab, where this part asks nothing). Whether a hand that picks the menu's entry and the
form with the mouse meets it was not driven; the card's step 2 says the click.

### F11 LOW, beside the item (answered by the closing read): the File menu's `Open selected schematic in new window` declined in a second window with the block selected

The closing read drove the entry with a real pointer (its pair `a_g5d`): it opens the block, and the
log holds `xschem new_schematic switch .x1.drw tbb.sch`, `xschem unselect_all`, `open_sub_schematic x1`.
The decline in my probe was my stand-in's Cancel at the `Already open` box. What I wrote then:


In the probe `O/p1/os_probe/os_probe.tcl` (the tabs off, a bench with a block in the second window, the
block selected there, `lastsel` 1) the entry of the second window's File menu, invoked by its index,
wrote `# declined: open_sub_schematic` and opened nothing; the proc called directly right after
(`open_sub_schematic`) opened the block in a third window. The probe answers the `Already open` box with
Cancel by a stand-in, which may be the whole reason; no refusal sentence was caught. Not this part's
code; whether it is a fault was not looked into.

## Lessons (for the ledger; `doc/claude/TEST_LESSONS.md` is not touched by this part)

- **A line written right after a door's event is read by whatever reads "the next line".** The first
  pass's first cut wrote the window's line after the Enter that had just taken a carried copy in hand,
  and `hand_start_line()` took it for the line of that start (F2). A line that is not a command's own is
  put into the file beside the roads that set `actionlog_cmd_logged` and `hand_start_fresh`.
- **A replay row is a guard, not a proof, where the replay ends alike without the line.** Rows `H1b`,
  `H2b`, `H3b` were green on the build that wrote a line at every crossing; row `DC` with ONE detached
  window was green on the code before. Run every new pair on the code before and read BOTH rows red, or
  say which one is the guard.
- **A list of addresses kept across commands must be told when a thing is freed.** The next window made
  was given the freed context's address and was taken for the one that went (F6). It showed only in a
  suite that closes a window and makes one right after, with the tabs off, on the `--logdir` arm: a
  neighbour's suite, not mine. Run the family before the receipt, and on every arm.
- **A new reference in `src/util.c` needs a link stub in the fence of issue 1608**
  (`tests/headless/test_snprintf_fmt_1608.tcl`, `stubs.c`): it links the real file. Run that fence
  after any change of `util.c` that calls something new (F10).
- **`xctx` is not always the window in front.** `destroy_window()` lends the closing window's context for
  the length of the close; whoever asks "which window is in front" inside it gets the wrong one (F7).
- **"The window in front as the line is written" is the wrong owner for a line written after its
  command left another window in front** (F8, F12): a door that makes a window, a composite that keeps
  its steps out of the log and gives its own line afterwards. Drive each such door typed, not only the
  hand's roads: the hand's own door wrote a line first (`xschem unselect_all`) and hid the case.
- **A rule and a second rule meet** (rows `SD`): the first line of a session and a door's line were
  each right alone and wrong together. Write the row of every pair of new rules.
- **A look card is tried with real keys** (`tests/headless/real_keys.py`, or XTEST for the pointer too):
  a key that Tk generates goes to the widget Tk believes has the keyboard, and the first try of the
  repair pass could not see that the first key after the start lands elsewhere.
- **Before a real click is called lost, ask which widget is under the pointer** (`winfo containing`
  at the pointer's place): my F14 was the Tip of the day lying over the place my script clicked, not
  a fault of a tab. A look script takes the start's windows off the sheet first, or says where they
  lie, as a designer would see them.
- **A door found by reading is not a road until it is driven**: `xschem simulate` with a foreground
  wait was read as a command the hand can work beside; driven, its wait lets no click or key of
  another window through. Write "by reading" on such a paragraph, and the comment in the source says
  "a guard".

## What the driver must decide

As the copy stands after the last small pass (what rulings 13 to 35 answered is gone from this list:
the form of the rule, the start's windows, the door that hops for an end that does not differ, the
rows `WT` as a guard, F14 withdrawn):
1. What is left of the start with two schematic windows after ruling 29 (a Limit, not driven): a first
   live line with no typed line, menu's pick, key, button or Enter of a drawing area before it, while
   another window than the start's is in front (a script that switches and writes a line itself; with
   `mouse_follows_focus` off, the keyboard focus alone before the pointer entered any sheet). Accept.
2. The line of a blank window, and of a blank tab, names the folder xschem was started in (ruling 34:
   a Limit, a note for the next batch, the card in the last small pass's section; not built).
3. The Cadence key Ctrl-Shift-N and, by its code, the key Alt-i write no line (older, beside the item;
   Limits): whether they become an item.
4. The pair `VSa`/`VSb` (ruling 4's stop, driven) was not asked for as a row: kept unless told to drop.

## About my own runs

- **First pass**: started 03:30:13 by `date`, closed at 04:45; own work about 75 minutes; waited at the
  guard 0 s; nothing killed, no run met its `timeout`.
- **Repair pass**: started 05:48:55 by `date`; this receipt was closed at 08:36. Own work about
  105 minutes of the 150. **Waited at the guard: 4622 s in all** (the sum of every
  `ok_to_run: waited` line of this pass's outputs, about 77 minutes: the build of 06:53 alone 1261 s, the
  first run after it 1081 s; the load stood at 14 to 24 from other sessions between 06:30 and 08:00).
  The own-work figure is the time by `date` less the stretches in which I only waited for a start.
- **Last small pass**: started 13:25:15 by `date`; this receipt was closed at about 15:50. **Waited at
  the guard: 6240 s in all** (the sum of every `ok_to_run: waited` line of `O/p3/*.txt` and
  `O/p3/look/out_*.txt`: 120 s inside the family, on the load, and 6120 s, 13:55:45 to 15:37:42, behind
  the HOLD file of the driver's whole regression, in the fences; every other start went through at
  once). Own work about 50 minutes of the 75: 13:25 to about 14:03 (the row, the statement, the build,
  the papers, the look scripts, while the one runner ran) and 15:38 to 15:50 (the results read, the
  two look cards, this receipt's last lines); from about 14:03 to 15:37 I only waited, in bounded
  polls of the HOLD file. **Which binary**: built by me once, `O/p3/make_10.log`, **13:27:53**; rows
  `SS` were seen red on the binary of 12:23:44 (the third pass's); every run of "Ruling 35" above but
  the red one and the one on the code before used the binary of 13:27:53. **One process tree at a
  time, and every start behind the guard**: the build, the suite, the one runner with its tail (the
  summary, the stamp check, `make -q`) and the look cards; no `sh -n`, `make -q`, `python3` or `tclsh`
  was started outside it in this pass (file tools only: `grep`, `sed`, `cp`, `diff`, `ls`, `date`,
  `sleep`). Nothing stopped, no run met its `timeout`, no permission check refused a step. At the end:
  `/home/analog/t15/o` empty (the two session logs of the tabs-alone probe removed by name after their
  headers were read); no process of mine; `git status --short` the same 17 files on `c96749316`; no
  `untitled*` in the tree's root; no autosave file outside `tests/headless/.scratch`; `/tmp/Xschem.log*`
  listed only (the newest, `/tmp/Xschem.log.9` of 17 December 14:18:32, is a session of the user's
  other tree by its header, written while my runner stood behind the HOLD).
- **Third pass**: started 10:51:59 by `date`; this receipt was closed at about 13:00. **Waited at the
  guard: 3840 s** (one wait, 11:17:43 to 12:21:26, behind the HOLD file of the driver's whole
  regression; every other start went through at once). Own work about 95 minutes of the 150: the
  time by `date` less the stretches of that wait in which I only waited (I wrote the papers, the
  look scripts and the two runners during the rest of it).
- **Which binary in the third pass**: built by me twice with `make -C src`, serial, niced, behind the
  guard: `O/p2/make_8.log` (11:06:49, the rule) and `O/p2/make_9.log` (**12:23:44**, with the note
  taken inside a waiting command and the one test less in `log_front_command_end()`). The rows of
  rulings 22 to 24 were seen red on the binary of 07:41:05 (the repair pass's), rows `WT` and `SD` on
  the binary of 11:06:49; every run of "The runs on the copy as it stands (this pass)" used the
  binary of 12:23:44.
- **Third pass, one process tree at a time; slips**: (1) `sh -n` on my two runner scripts and `make -q
  -C src` once were started outside the guard (a syntax check and a question to make; the first while
  my one pending start was waiting behind the guard, the second before the list began); (2) three
  small edits of the pass were made with `python3` as the editor during that wait. Nothing of the
  product was started beside a running batch. No run of the third pass met its `timeout` but the
  replay children that the red runs were meant to show (row `TYb` on the binary of 07:41:05 and on
  the code before: status 124 at the suite's own `timeout 90`). Nothing was stopped by me.
- **Third pass, a slip in a suite caught before any run**: an edit of mine joined `set VB` and its
  text (`set VB"..."`), which would have ended the suite at that line; found by reading before the
  guard let the run through, repaired, and the run of 12:22 is the first one of that text.
- **Third pass, the end state**: `/home/analog/t15/o` is empty (two `Xschem.log` files of the
  tabs-alone probes removed by their full names); no process of mine is left; `git status --short`
  names the same 17 files; no `untitled*` in the tree's root; autosave files in the copy outside
  `tests/headless/.scratch`: 0 (two beside my scratch sheets in `O/p2/look/sheets/`, removed by name
  after each card). `/tmp/Xschem.log*`, listed read only: the newest is `/tmp/Xschem.log.9` of 17
  December 12:11:44, a time at which the guard held every start of mine; none is of my runs. A copy
  of the user's settings was READ for `O/p2/look/home/.xschem/` from my own copy in `O/p1/look/home/`.
  `/home/analog/g15f` and `/home/analog/gbs15/R15/Ov/r2/` were only read. No permission check refused
  a step. No commit, no stash, no reset, no sub-agent, no `kill`.
- **Which binary** (repair pass): `/home/analog/g15o/src/xschem`, built by me in this pass with `make -C src`, serial,
  at `nice -n 15 ionice -c 3`, behind the guard: `make_5.log` (06:11:47, the held writer), `make_6.log`
  (06:53:38, with `log_front_forget()`), `make_7.log` (07:41:05: `util.c` compiled again after a change I
  had made and taken out; the source is the text of 06:53). The runs of "The runs on the copy as it
  stands" all used the binary of 07:41:05. The warnings the builds print are in lines that are not
  mine (`actions.c`, `util.c` in `my_strndup`, `token.c`).
- **One process tree at a time**, with one slip: at about 06:20 I ran `./src/xschem --help` (behind the
  guard, with no display) while a background batch of mine was running. No repeat.
- **Three runs of mine were stopped by me with the harness's TaskStop**, none by `kill`: the first
  whole list (`batch8.txt`) at the red of issue 2232's suite on the `--logdir` arm (F6; the run of
  `test_tab_bar_doors_write_their_lines_2292 [logdir]` it was in was cut by that stop: a named outcome,
  not a result); the second whole list (`batch9.txt`, eleven starts in) because I was about to change the
  writer again (the change was taken out, see Gaps). No process of mine was left after either (`ps`).
- **One run met its `timeout`**: look card (b), second try (rc 124 after 150 s): it stood at the question
  about unsaved work kept beside a sheet, which my own first try of card (a) had left beside my scratch
  sheets (see the look cards).
- The stopped and the timed-out runs left their temp folders in `/home/analog/t15/o`; I removed them by
  their full names (each held one `Xauthority` or one `Xschem.log` of that run). **`/home/analog/t15/o`
  is empty at the end.**
- The look cards start through `tests/headless/gated_xschem.sh`, whose folder is the tree's root; their
  first statement (`--command "cd /home/analog/gbs15/R15/O/p1/look/work ; ..."`) moves to my scratch
  folder before the Ctrl-n of card (b), and no card saves anything. No `untitled*` file is in the tree's
  root at the end. The second xschems of my suite now `cd` to their own scratch folder as they start.
- `/tmp/Xschem.log*`, listed read only: the newest is `/tmp/Xschem.log.7` of 16 December 22:30:27 at the
  start and at the end. None is of my runs.
- Autosave files (`*~.sch`, `*~.sym`) in the copy outside `tests/headless/.scratch`: 0 at the end. Two
  were made beside my scratch sheets in `O/p1/look/sheets/` by the cards and removed by name.
- A copy of the user's `~/.xschem/xschemrc` and `startup_quiz_done` was READ into
  `O/p1/look/home/.xschem/` for the look cards; nothing was written in `~/.xschem`, `~/.spiceinit`,
  `/tmp/Xschem.log*`, any ngspice tree, `/home/analog/private` or another session's folder.
  `/home/analog/g15f` was only read (its binary run through `XSCHEM=` and as the second xschem of the
  tabs-alone probe). No folder `/tmp/xschem_emergencysave_*` was listed or removed.
- No permission check refused a step. No commit, no stash, no reset, no sub-agent.
- After the whole list one more file changed, a suite's own text (the stubs of F10). The fences that read
  the tree's text were run again after it (see the runs).
- `check_lists.tcl` of the earlier rounds is not in this round's folder: not run. The registration lists
  were not touched in this pass; `test_registered_banner_1626` and `test_home_isolation` are in the runs.
