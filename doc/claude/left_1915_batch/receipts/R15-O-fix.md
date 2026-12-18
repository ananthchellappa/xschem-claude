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

# Part 2: a held click's line inside a scope that keeps lines out; the tab menu's `Close tab` beside a Waveforms window (issue 2328)

Builder of part 2 (things L6 and L7 of the brief). Started 16:53:12 by `date` on 17 December 2026,
handed back at about 17:53 (60 minutes of my own work); waited at the guard: 0 s (it printed no wait
in any of my starts). The copy: `/home/analog/g15o`, a linked
worktree at `24118009a` (the user's tree `2f2021efd` with four reviewed items on top, part 1 of
this item among them), clean and built when I began. Nothing committed. Probes, logs and outputs:
`/home/analog/gbs15/R15/O/p4/`. Nothing of part 1's text above is changed.

**C function changed**: `log_action_flush_pending()` (`src/util.c`): two local variables and three
statements (the depth of the scope put aside and put back around the one write; inside a scope
the word to a wrapper put back). No function added, no prototype changed, no other C file.
**Tcl proc changed**: `tab_ctx_cmd` (`src/xschem.tcl`), its `close` arm only: the last `if` of the
arm (three lines of code, one comment). No proc added.
**Suite added**: `tests/headless/test_held_click_in_scope_close_tab_beside_viewer_2328.tcl`,
registered in `hcases` and in `dcases` of `tests/run_regression.tcl`, each time on a line of its
own before `test_no_untitled_litter`. **Issue file added**:
`doc/claude/issues/2328-session-log-a-held-click-inside-a-scope-and-close-tab-beside-a-waveforms-window.md`
(`tree=2f2021efd`; `git -C /home/analog/dev/xschem-claude merge-base --is-ancestor 2f2021efd
fluid-editing` answers 0). **Spec touched**: `doc/claude/specs/action_log_absorb.md`, one bullet
("Replay guard") has a sentence more, so that it stays true. `doc/claude/issues/NUMBERING.md`,
`src/startup_quiz_bank.tcl` and every file of part 1 but `src/util.c`, `tests/run_regression.tcl` and
this receipt are not touched. Parts 1's suites are untouched and green (the runs below).

**Every choice I built that the card does not spell out** (each is in "What the driver must decide"):
1. L6: inside a scope the write leaves the word to a wrapper (`actionlog_cmd_logged`) as it was.
   The brief said "to check in the build: the write sets `actionlog_cmd_logged`, which a wrapper
   of a press reads". Measured: with the write setting it, the wrapper of a press whose command
   ran inside a scope leaves its own line out (row `W1` red: the log held the click's line alone,
   the wrapper's `newwin_door_descend` was gone). Chosen: put it back (two declarations
   and three statements, where the card says three lines). The other option: let it be set.
2. L7: "no switch back" is built as "the way back is made as before, then the main window's own
   place comes in front (`main_window_current`), and no line". Measured: with the way back simply
   left out, a `Close tab` on a tab that is NOT shown, answered `Cancel`, left that hidden tab
   current (row `T9` red: front `.x1.drw t2.sch`, the record of what the main window shows
   `.x1.drw`, and the wire typed next went into the hidden tab's sheet while the log named the
   bench): the fault issue 1720 cured for a look at a tab from a separate window. The other
   option: leave the way back out only where the close went through.
3. L7: a `Close tab` that was GIVEN UP (`Cancel`) with the viewer's place in front before leaves
   the main window's place in front too, and writes no line of the viewer's place. The card names
   the close; the given-up close was measured here (rows `T8`, `T9` red on the code before: the
   same line of the viewer's place in the log). The other option: after a `Cancel` back to the
   viewer's place with no line.
4. No tip-of-the-day question: neither thing is one a designer at the sheet notices (by hand the
   click's line was never missing and no wire was refused). The other option: one question under
   the session log's topic.
5. The rows of L6 run on all three arms (each row is a second xschem with a log of its own, also
   without a display, where the click is `xschem select_at` and the Delete `xschem delete`); the
   brief asked for the `--logdir` arm.

## What is built

### L6 (look LA's F3, cure (a)), issue 2328, thing 1

`log_action_flush_pending()` takes the held line out of its slot and hands it to `log_action()`,
which returns at once while `actionlog_suppress` is above 0: the line was gone. Now the depth is
put aside for that one write (`actionlog_suppress = 0` ... `= depth`). The click was made outside
every scope (`log_action_stash_select_at()` holds nothing inside one), so it is no line of the
scope. The two callers that come here inside a scope are `xwin_exit()` (`src/xinit.c`) and the two
arms of `descend_busy_say_how()` (`src/actions.c`); `log_action()`, `log_action_noecho()` and
`log_action_stash_select_at()` test the scope before they call it, as before. Inside a scope
`actionlog_cmd_logged` is put back after the write (choice 1). Nothing else is changed: the line is
mirrored to the Command window as every held line is; the window's line of part 1 was written when
the click was held (`log_front_due("xschem select_at")`) and is not asked again here.

### L7 (look LB's F3, cure 1), issue 2328, thing 2

The `close` arm of `tab_ctx_cmd`: where the place in front before the close (`$old`) is a Waveforms
window's (`window_is_viewer`), the way back to it is made as before (`xschem new_schematic switch
$old {} 1`: it ends the look at the tab, issue 1720), then `main_window_current` brings the place
the main window shows in front (the call the main window's menus and its close button make, the
switch the pointer's return onto the sheet makes), and `tab_line_log` is not called: no line names
the viewer's place. Where `$old` is a real tab, the arm is what it was (the way back and
`tab_line_log`).

## "Today", measured on this copy before any edit (the binary and the Tcl of `24118009a`)

Through my suite, each row a fresh second xschem with its own log (`red_nogui.out` 17:04:05,
`red_disp.out` 17:04:26; `RESULT: 16 FAILED (5 passed)` on the display):
- **L6, the quit road: as the look said.** A click on the block (held: no line in the file), then
  `replay_action_log_run <file>` by a script with a file that ends `xschem exit closewindow force`,
  the same with `exit`, and a bare `xschem log_action -suppress push ; exit`: xschem ended with
  status 0 and the log held NO live line (rows `Q1` to `Q3`, with a display and without). Given
  again: nothing selected, Delete took nothing, three devices (`Q4`).
- **L6, the busy way down: as the look said.** A click, `xschem wait_mark`, `newwin_door_descend`
  by name (and `push` / `xschem descend` / `pop`), then Delete: the level stayed 0, the block was
  deleted, the log held `xschem delete` alone (`B1`, `B3`); given again the block stayed (`R1 x1
  xr` where the session ended with `R1 xr`; `B2`, `B4`). With a display and without.
- **L7: as the look said, in a script's run.** A Waveforms window beside the one tab, its place in
  front, `tab_ctx_cmd .tabs.x0 close`: after the close the place in front was `.x1.drw
  untitled.sch`; the log held `xschem exit`, `xschem new_schematic switch .x1.drw untitled.sch`,
  and the wire typed next was refused there (`# failed: xschem wire 100 100 200 100`); given again
  in a fresh xschem the replay answered 0 (`T1`, `T2`). Measured beside it: a second tab closed
  from the viewer's place (`T6`: the same line of the viewer's place; `T7` the replay answered 0);
  the close given up at its box (`T8`, `T9`: the viewer's place in front and its line).
No road had lost its fault on the joined code.

## Rows, and how each was seen red

All rows are in the one suite (23 on the display). On the code before (above): red `Q1` `Q2` `Q3` `Q4` `B1` `B2` `B3`
`B4` `G2` `W1` `T1` `T2` `T6` `T7` `T8` `T9`; green the guards `G1`, `T4`, `T5`, the row `Z`, and
`T3` (the scripted session itself ended in the viewer's place, so its log given again beside a
viewer ended the same; it is a row of the state after the change). In the first run without a
display `G1` was red by my row's own form of the selection (`{{x1}}` for `{x1}`), corrected before
the display run, where it was green on the code before.
- `W1` proves choice 1: red on the binary that held the cure without the flag put back
  (`variant_nogui.out` 17:05:05, `RESULT: 1 FAILED (11 passed)`: the log `{xschem select_at
  <place>}` alone).
- `T9` proves choice 2: red on the Tcl that left the way back out (`literal_disp.out` 17:05:36,
  `RESULT: 1 FAILED (20 passed)`: `front .x1.drw t2.sch the main window shows .x1.drw`, the
  session's sheets `tb.sch:0:0 t2.sch:2:1`).
- The rows for the cure in C ran on the old binary first (the two red runs above), then `make`.
- `S1`, `S2` (a separate schematic window) were written after the build and seen red with the one
  statement of the write taken out again for one run (`s_red_disp.out`; "The build" below).

## The build

`make -C src`, serial, niced, each behind the guard:
- 17:05:01 (`make1.out`; `util.c` compiled and the link): the cure without the word to a wrapper
  put back, for the run that shows row `W1` red; 17:05:26 (`make2.out`): the function as it
  stands. rc 0 each. One warning, the old one (`util.c:222`, `-Wdiscarded-qualifiers`), not in my
  lines.
- 17:33 (`make_red.out`, `make3.out`): the one statement `actionlog_suppress = 0;` taken out for
  one run of the suite (rows `S1`, `S2` were written after the build: see below), then
  `src/util.c` put back from my copy of it and built again. `md5sum` of `src/util.c`, `src/util.o`
  and `src/xschem` before and after: the same (`md5_before_detour.txt`, `md5_after_detour.txt`).
  **The binary is `/home/analog/g15o/src/xschem` of 17:33:17, byte for byte the one of 17:05:27
  that the family ran on.** `make -q -C src`: exit 0 at the end.

## The runs on the copy as it stands

All through `tests/headless/run_suites.sh` or `tests/headless/gated_xschem.sh` with `env -u DISPLAY
AUDIT_DISPLAY=private`, `TMPDIR=/home/analog/t15/o`, niced, each start behind the guard, one process
tree at a time (the list as ONE background runner, `batch.sh`, with part 1's `run_batch.sh`).
- **My suite, as it stands with rows `S`** (`batch2.txt`, 17:33:28 to 17:33:44): `--nogui` `ALL
  PASS (12 checks)`, the display `ALL PASS (23 checks)`, `--logdir` `ALL PASS (23 checks)`. Its one
  `skip:` line, on `--nogui`: rows `S1`, `S2` and `T1` to `T9` (the display's; they ran on the other
  two arms).
- **My suite as the display lane starts it** (from the copy's root, `gated_xschem.sh --pipe -q
  --logdir <my folder> --script <suite>`; `lane.out`, 17:31:18, before rows `S`): `ALL PASS (21
  checks)`; after it `git status --short` as below, no `untitled*` and no `*~.sch` in the root.
- **Rows `S1`, `S2` red** (`s_red_disp.out`, 17:33, the statement out): `RESULT: 12 FAILED (11
  passed)`: `Q1` to `Q4`, `B1` to `B4`, `G2`, `W1`, `S1` (the log: the second window's line, then
  `xschem delete`, no click's line), `S2` (the block stays: `R1 x1 xr`).
- **The family, 44 suites on three arms, 132 runs (17:07:53 to 17:26:33; `batch.txt`, the outputs
  in `runs/`, the summary `runs_summary.txt`): display 44 PASS; `--logdir` 44 PASS; `--nogui` 40
  PASS and 4 SKIP (`test_context_menu_log`, `test_close_other_window_1720`, `test_select_at`,
  `test_multi_window`: they need a display and say so); 0 FAIL, 0 TIMEOUT, 0 NORESULT.** Checks,
  `--nogui` / display / `--logdir`: issue 2232's suite 9 / 8 / 62; issue 2231's 4 / 3 / 12; issue
  2292's 0 / 49 / 49; issue 2293's 0 / 13 / 13; issue 2172's 18 / 27 / 32; issue 2253's 11 / 17 /
  17; issue 2171's 8 / 44 on `--logdir`; `test_context_menu_log` SKIP / 8 / 8; issue 2313's 0 / 74
  / 74; issue 2314's 5 / 6 / 6; `test_key_setting_value_in_log_2327` 2 / 42 / 44;
  `test_menu_tick_value_in_log_2327` 6 / 40 / 43; `test_actionlog_suppress_gate` PASS on each (it
  prints no count); `test_snprintf_fmt_1608` 48 / 48 / 48; `test_startup_quiz` 825 / 910 / 910;
  `test_home_isolation` 123 / 123 / 123; `test_issue_stamp` 102 / 102 / 102. The 27 more came
  from a grep of `tests/` for `tab_ctx_cmd`, the held click, `descend_busy_say` and
  `newwin_door_descend`: `test_close_other_window_1720` SKIP / 137 / 137 (its rows `F5` to `F7`
  hold the look at a tab from a separate window), `test_tab_close_under_quit_form_2105` 0 / 16 /
  17, `test_log_ends_as_session_2241` 10 / 10 / 73 (issue 2246's rows: the click once at each way
  out), `test_log_pickup_and_clicks_2225`, `test_escape_gives_up_a_started_line_2193`,
  `test_descend_log_absorb` 23 on each, `test_selflog_grep_guard` 392 / 392 / 396,
  `test_way_down_while_a_point_runs_2103`, `test_refusal_line_comes_down_2174`,
  `test_descend_doors_1228`, `test_select_at`, `test_multi_window`,
  `test_close_button_tab_asks_2050`, `test_close_entries_follow_ctrl_w_2107`,
  `test_block_tab_closes_without_a_word_2077`, `test_undo_kept_across_a_look_2008`,
  `test_last_tab_close_empties_undo_2002`, `test_move_given_up_at_quit_and_way_up_2113`,
  `test_put_down_selects_2303` 27 / 127 / 431, `test_replay_end_sentence_names_each_kind_2299`,
  `test_replay_door_1619`, `test_way_down_of_a_tab_that_only_carried_2097`,
  `test_netlist_holds_window_1924`, `test_save_note_names_the_tab_2197`,
  `test_doors_count_places_first_2000`, `test_edited_sheets_say_it_1950` (every figure is in
  `runs_summary.txt`). The family ran with my suite of 21 rows (12 / 21 / 21); the suite's text
  changed after it by rows `S` alone.
- **The fences, 5 suites on `--nogui` and on the display, 10 runs (17:26:33 to 17:29:01): 10
  PASS.** `test_ase_saved_results_1705` 85 / 98; `test_registered_banner_1626` 10 / 10;
  `test_ase_simchoice_1395` 31 / 31; `test_fluid_capture_1817` PASS / PASS; `test_no_untitled_litter`
  30 / 31.
- **After rows `S` were added** (`batch2_fences.txt`, 17:33:44 to 17:35:36, `--nogui`):
  `test_home_isolation` 123, `test_registered_banner_1626` 10, `test_no_untitled_litter` 30,
  `test_issue_stamp` 102: PASS.
- **The rest of part 1's family, which my first list left out: 24 suites on three arms, 72 runs
  (17:39:18 to 17:48:37; `batch3.txt`, `runs3/`, `runs3_summary.txt`): display 24 PASS; `--logdir`
  24 PASS; `--nogui` 15 PASS and 9 SKIP (they need a display and say so); 0 FAIL, 0 TIMEOUT, 0
  NORESULT.** Among them `test_wave_close_tab_asks_2306`, `test_status_label_follows_tab_2079`,
  `test_close_window_restores_prev_tab`, `test_ciw`, `test_ciw_actionlog_output`,
  `test_selflog_output`, `test_own_deselect_line_2278`, `test_thing_in_hand_given_up_by_u_2117`,
  `test_wave_selected_to_schematic_2335`. And `test_suite_watchdog_1403` on `--nogui` and on the
  display: 40 / 40.
- **The stamp check** `tclsh tests/headless/issue_stamp.tcl` (`stamp.out`, 17:31, and `stamp2.out`
  at the end, after the issue file's last edit): `ISSUE-STAMP: ok (0 problems)`.
- **Not run**: the whole regression and `full_audit.sh` (the driver's).

## L7 in the user's form, with a real pointer and real keys (after the change)

The probe of 15 December for this thing (`/home/analog/gbs15/R15/LB/sc/c2.tcl` with its helpers and
runner), copied into `O/p4/hand/` with my folders in the place of its own, on THIS copy: the user's
start line from a scratch workarea (a copy of the copy's tracked `sky130A`, links to the copy's
`src` and `xschem_libs_newsym`), a copy of the settings in a HOME of my own, 1920x1080, openbox;
every press, motion and key made by the X server (XTEST); BY SCRIPT only the Waveforms window
brought up and the reads. Five tries, 17:29:17 to 17:30:30 and 17:36:00 (`hand/chain.out`,
`hand/logs/c2_*.txt`, the sessions' logs in `hand/ld/`), each `exit=0`, 0 probe errors:
- `c2_click_1`, `c2_noclick_1` (the wire typed in the Command window, with and without a click on
  the sheet first), `c2_key_noclick_1` (the wire by the key `w`), `c2_sheet_noclick` (the pointer
  over the sheet before the tab). After `Close tab`, in all four: the place in front `.drw` (sheet
  `untitled-1.sch`), the title `xschem [3] - untitled-1.sch`, the tabs `untitled-1.sch` and `+`, no
  box, the pointer at 740,244 over `.drw`, the keyboard in `.drw`: word for word the record of 15
  December (`LB/logs/c2_click_1.txt`). The wire: 1 wire in the main window's sheet, 0 in the
  viewer's place, in all four. **The one difference: `new in the session log: {xschem exit}`, where
  the record of 15 December has `{xschem exit // xschem new_schematic switch .x1.drw
  <workarea>/untitled.sch}`.** At Quit the box `Ask Save` names `untitled-1.sch`, answered `No`.
- `c2_cross_click` (after the close the pointer moved over the viewer's drawing area, no click):
  the viewer's place in front and the keyboard in the viewer, the line cannot be typed: line for
  line the record of 15 December (the pointer decides; the issue's Limits).
"Today" by hand was NOT measured again on this copy before the edit (the hand run was prepared
after it): the comparison is the record of 15 December; `tab_ctx_cmd` at `24118009a` is the proc
of that day's code in its `close` arm (part 1 left `src/xschem.tcl` as at its base).


## What changed that nobody asked for (against the code before)

- L6: the click's line written inside a scope is mirrored to the Command window's pane at that
  moment, as every held line is when it is written.
- L6: a script that set the scope's depth by hand to switch the log off and never took it back: a
  click made before that is written at the end of xschem (it was dropped). In the issue's Limits.
- L7: the Command window's pane, which mirrors the log, no longer shows the line of the viewer's
  place after such a close.
- L7: the main window is drawn once more inside the entry (the switch of `main_window_current`
  draws), where the pointer's return drew it before.
- L7: choice 3 (the given-up close).
Nothing else: with a real tab in front before the close the arm runs the lines it ran (rows `T5`,
and issue 2292's suite, untouched, on three arms).

## The neighbouring states I tried, and what each did

- A scope inside a scope (`G2`): the click is written, the depth is 2 after it, a line given inside
  is kept out.
- A click made inside the scope (`G1`): not held, not written, as before.
- No display (`Q`, `B`, `G`, `W` rows on `--nogui`): the same lines.
- A second tab, a real tab in front (`T5`); a second tab, the viewer's place in front (`T6`, `T7`);
  the one tab edited and `Cancel` (`T8`); a hidden second tab edited and `Cancel` (`T9`).
- A log written before, with the viewer's line (`T4`): reads as it did (the replay answers 0, the
  viewer's place in front, no wire on the main sheet).
- One key further on: after the click's line given again, Delete (`Q4`, `B2`, `B4`); after the
  close, a wire typed (`T1`, `T6`, `T8`, `T9`) and the log given again in a second process (`T2`,
  `T3`, `T7`). NOT pressed after these: `u`, the redo, the form of the key `q`.
- A separate schematic window, the tabs on, made as Ctrl-n makes it (`S1`, `S2`): the window's own
  line of part 1 is written when the click is held, the click's line after it at the busy way down
  inside the scope, the Delete's after that; given again it ends as the session. With the tabs OFF:
  not driven (`tab_ctx_cmd` is the tab bar's; L6's write asks nothing of the windows).

## Join

- `src/util.c`: one function, `log_action_flush_pending()`, beside part 1's writer; no line of
  part 1's functions is touched. A merge that carries part 1's `static void log_front_due(const
  char *line);` right above the function keeps it. The landmark after the merge: in
  `log_action_flush_pending()` the order `actionlog_suppress = 0;`, `actionlog_flushing = 1;`,
  `log_action("%s", line);`, `actionlog_flushing = 0;`, `actionlog_suppress = depth;`,
  `if(depth) actionlog_cmd_logged = logged;`.
- `src/xschem.tcl`: `tab_ctx_cmd`, the `close` arm's last `if`. Item W (a move up where a window
  loses the front) works in `switch_window()` and `switch_tab()`: this arm now makes two switches
  where the place before was a viewer's (back to the viewer, then to the main window's place).
- Part 3 (issue 2329, `hi_descend`): nothing of it is touched. The comment of a way down refused
  inside a scope is still kept out (the issue's Limits): part 3's "what the declined road writes"
  is written outside a scope.
- `tests/run_regression.tcl`: one line in each list after `test_switch_with_no_name_refuses_2314`.
- `tests/headless/test_snprintf_fmt_1608.tcl` (it links `src/util.c` alone): no new call across C
  files, no stub needed; run on three arms (below).

## Gaps I know of

Not driven in the user's form, door by door:
- L6: nothing by hand (no hand road reaches it; the look's 25 hand tries stand). The click is the
  engine's event entry (`xschem callback`) on my fixture bench, the Delete the key's event; without
  a display the commands. The replay door by hand (Tools > `Replay action log...`) was not driven.
- L6: a campaign's point under way (the second arm of `descend_busy_say_how()`, `# not going down
  while a point of a campaign runs`): read, not driven. Separate schematic windows with the tabs
  off, a second ASE-L session window: not driven.
- L7 by hand: the one tab alone (five tries above). NOT by hand, by script only (rows `T5` to
  `T9`): a second tab beside; the close given up at its box; an edited sheet. The whole hand
  session's log given again was not driven (rows `T2`, `T3`, `T7` give the lines again in a second
  process). A replay by hand while a form waits (the busy window of L6 reached through Tools >
  `Replay action log...`): not driven.
- L7: 1366x768; the user's own window places and their Windows X server; a tab detached to a
  window; the tab menu's `Close tab` while the main window is busy; a tab one level down.
- `u`, the redo and the form of the key `q` after either thing: not pressed.

## Findings

### F1 LOW, on L6's road: a way down refused inside a scope leaves no comment (older, not built); a wrapper's own line (made worse by this part's first cut; turned in the repair pass below)

`menu_action_logged {newwin_door_descend}` in a busy window. On the code before, the log held the
live line `newwin_door_descend` and no click, and that log given again STAYED on the bench
(nothing is selected in a fresh xschem). With this part's first cut the click's line stood
before that live line, and that log given again went down where the session stayed: not older,
made by the first cut (this paragraph said "older, a script's road, not built here"; corrected
after the second reading, which measured it). The repair pass below turns it: the log is the
click alone (rows `W1`, `W2`). The comment of the refused way down (`# declined: xschem
descend`) is still kept out with the scope's lines: older, a script's road (the real doors
refuse before they enter the scope), not built.

### F2 LOW, older, beside L7 (the look's F4, a card; not built): a wire refused in a viewer's place is pointed to Edit > `Make Editable`

Seen here as the log's comment `# failed: xschem wire 100 100 200 100` in the runs on the code
before.

## What the driver must decide

1. L6, the word to a wrapper inside a scope: put back (built) or set (choice 1 above).
2. L7, the form of "no switch back": the way back and then the main window's place (built), or the
   way back left out where the close went through (choice 2).
3. L7, a `Close tab` given up with the viewer's place in front before: the main window's place in
   front (built) or back to the viewer with no line (choice 3; CONFIRM card 1 of the issue).
4. No tip-of-the-day question (choice 4; CONFIRM card 3 of the issue).

## About my own runs

- Every start (4 builds, the suite's runs, the three runners, the stamp checks, the lane run, one
  probe, the five hand tries) went through `sh /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15
  ionice -c 3 ...`, one process tree at a time, on a private display (`env -u DISPLAY
  AUDIT_DISPLAY=private`), with `TMPDIR=/home/analog/t15/o`. The guard never waited. First start
  17:04:05, last 17:50 (the stamp check).
- `/tmp/Xschem.log*`, read only: the newest before my first start and after my last is
  `/tmp/Xschem.log.9` of 17 December 14:18:32. No start of mine wrote there. The five hand tries
  wrote their session logs into my temp folder (the user's start line carries no `--logdir`):
  copied to `O/p4/hand/ld/` and removed from `/home/analog/t15/o` by their full names; the folder
  is empty at the end.
- Autosave files (`*~.sch`, `*~.sym`) in the copy outside `tests/headless/.scratch`: 0 at my start,
  0 at the end; none in my folders.
- The hand tries read a kept copy of the user's settings (`/home/analog/gbs15/R9/C/reh/home0/.xschem`)
  into `O/p4/hand/home/.xschem`, and the probe and runner of `/home/analog/gbs15/R15/LB/` (read,
  copied with my folders in the place of its own). Nothing was written in `~/.xschem`,
  `~/.spiceinit`, `/tmp/Xschem.log*`, an ngspice tree, another agent's copy or folder.
  `/home/analog/g15j` was neither read nor run. No simulation was started. No folder
  `/tmp/xschem_emergencysave_*` was listed or removed.
- Left in my folder for whoever reads after me: `O/p4/hand/` (the scratch workarea `wa`, 18 MB, a
  copy of the copy's tracked `sky130A`; the HOME; the probe and the runner; the records). Nothing
  of it is in the copy.
- One slip against point 108, without effect: the second small runner had `timeout 1500` outside
  three runs that each hold `SUITE_TIMEOUT=900`; the three ended in 16 s.
- One bounded poll of my runner's file (`timeout 290`) was moved to the background by the harness
  and ended by itself; nothing else ran beside the runner.
- No permission check refused a step. No commit, no stash, no reset, no sub-agent, no signal sent.
- `git status --short` at the end:
  ```
   M doc/claude/left_1915_batch/receipts/R15-O-fix.md   (this part appended)
   M doc/claude/specs/action_log_absorb.md
   M src/util.c
   M src/xschem.tcl
   M tests/run_regression.tcl
  ?? doc/claude/issues/2328-session-log-a-held-click-inside-a-scope-and-close-tab-beside-a-waveforms-window.md
  ?? tests/headless/test_held_click_in_scope_close_tab_beside_viewer_2328.tcl
  ```

# Repair pass after the second reading (17 December)

The second reading of part 2 (`/home/analog/gbs15/driver/verify15_O2.md`, findings F1 to F6) and
the driver's rulings on it (`/home/analog/gbs15/R15/rulings15_O2.md`, 7 points) are what this
pass builds. Started 19:40:47 on the copy as part 2 left it (`/home/analog/g15o`, the files of
the hand-over kept by the driver in `/home/analog/gbs15/R15/snap_O5/`). My folder:
`/home/analog/gbs15/R15/O/p5/`. Every changed source line of the pass against that snapshot is
in `O/p5/repair_pass_code.diff` (`src/util.c`, `src/xinit.c`, `src/xschem.tcl`,
`tests/run_regression.tcl`, part 2's suite); the new suite and the new issue file are whole
files. Nothing of part 1 and nothing of part 2 beyond what a ruling names was touched.

## What is built

| ruling | what | where | rows, red first |
|---|---|---|---|
| 1 (F1, REPAIR) | at xschem's end inside a scope the line of a start that let the selection go is written after the click's | `xwin_exit()`, `src/xinit.c` | `LG1`, `LG2` |
| 2 (D1/F2, `tell`) | the click's line written inside a scope leaves the word to a wrapper set | `log_action_flush_pending()`, `src/util.c` | `W1` (turned), `W2` |
| 3 (F3, CURE, issue 2344) | the tab menu's `Save` on a tab not in front writes its tab's line before the save's and the line of the tab in front again after it | the `save` arm of `tab_ctx_cmd`, `src/xschem.tcl` | `A1`, `A2`, `R1`, `V1`, `V2`, `V3` of the new suite; under "Issue 2344" below |
| 4 (F4, a Limit) | nothing built; issue 2328's Limits name it; the spec's bullet "Replay guard" corrected | issue 2328; `doc/claude/specs/action_log_absorb.md` | none |
| 5 (D2, D3, D4) | stand as built | | |
| 6 (F5 papers, F6 rows) | each paper corrected as the reading lists it; the rows of rulings 1 and 2 | below | |
| 7 | an own build and my whole list on three arms | "The build" and "The runs" below | |

### Ruling 1: `xwin_exit()`

The second reading's F1: since part 2 the click's line is written at an end inside a scope, and
the line of a start that let the selection go after that click (`xschem unselect_all 1 start`,
issue 2303) was still kept out by `start_let_go_write()`'s own test of the scope: the log, given
again, ended with the block selected where the session ended with nothing selected, and a
Delete after it took the block. Made by part 2 (before it both lines were missing, and the log
given again ended as the session did).

Built, the ruling's first form: `xwin_exit()` puts the depth aside around its own call of
`start_let_go_write()` and puts it back.

```c
 int depth;
 ...
 log_action_flush_pending();
 ...
 depth = actionlog_suppress;
 actionlog_suppress = 0;
 if(start_let_go_at_end()) start_let_go_write();
 actionlog_suppress = depth;
```

A start made INSIDE a scope leaves no mark (`start_let_go_note()` asks `log_action_on()`), so
only the line of a start made before the scope is written, as the click's.

### Ruling 2: `tell`

`log_action_flush_pending()` no longer puts the word to a wrapper back after its write inside a
scope: the local `logged` and the statement `if(depth) actionlog_cmd_logged = logged;` are gone,
and the comment says what the write tells. A wrapper whose command made the click's line be
written (a way down refused in a busy window inside its scope) then writes no line of its own.

### Rows of rulings 1 and 2 (part 2's suite)

`W1` turned (the log is the click's line alone), `W2` new (that log given again: on the bench,
the block selected, Delete takes it), `LG1` new (a click on the block, `xschem place_symbol
devices/res.sym`, a replay whose file ends xschem: the log holds the click's line and the line
of the start), `LG2` new (that log given again: nothing selected, Delete takes nothing, the
block stays). They run with a display, without one and with the session log on.

Seen RED on the copy as part 2 left it, before either repair (19:43:00 to 19:43:10):
`O/p5/red12_--nogui.out` `RESULT: 4 FAILED (11 passed)`, `O/p5/red12_disp.out` `RESULT: 4
FAILED (22 passed)`; on both arms the four rows and no other:

- `W1`: the log `xschem select_at <place>`, `newwin_door_descend`;
- `W2`: given again `door 1 level 1 selected {}`, devices `R1` (inside the block's sheet);
- `LG1`: the log the click's line alone;
- `LG2`: given again `selected {x1}`, after Delete devices `R1 xr` (the block taken).

After the two repairs and a build (19:45:55 to 19:46:03): `O/p5/green12_nogui.out` `ALL PASS
(15 checks)`, `O/p5/green12_disp.out` `ALL PASS (26 checks)`.

### Rulings 4 and 6: the papers

- Issue 2328, "What it does now" 1: the line of the start at the end, and the write that tells
  the wrapper, each with its rows; the sentence "a Delete after it takes the same thing" now
  holds where a start let the selection go too.
- Issue 2328, Limits: the first bullet is split and says what was measured (on the code before
  the log of the wrapper's line alone stayed on the bench; with the click before it, it went
  down; now the click stands alone); a new bullet names F4 (a way down that SUCCEEDS inside a
  scope takes the held click into no line: older, not built, for the session log's further
  part); the bullet on the tab menu's other entries names what followed for `Save` and points
  to issue 2344.
- Issue 2328, Open, the second entry: `tell` is what is built, `put back` the other option.
  Tests: `W2`, `LG1`, `LG2` and how they were seen red.
- `doc/claude/specs/action_log_absorb.md`, the bullet "Replay guard": its first sentence said
  stash, flush and absorb all respect the scope. Corrected: stash does; flush writes a line held
  before the scope (issue 2328); absorb takes it out of the slot inside a scope and the line it
  goes into is kept out (the Limit above).
- This receipt, part 2's F1: corrected in place (the wrapper's line was not "older": the first
  cut made that log go down).

### Choices of my own in rulings 1 and 2

**Card R1. Where the depth is put aside for the line of the start.**
Asked: the ruling gives two forms ("`xwin_exit()` writes both held things under one
putting-aside of the depth, or `start_let_go_write()` gets the same putting-aside").
Chose: in `xwin_exit()`, around its one call.
Others: inside `start_let_go_write()`: it has other callers (the click's stash, the writers),
where the scope's test must hold as it does.
Undo: the declaration and the three statements around the call in `xwin_exit()`.

**Card D1. The word to a wrapper after the click's line is written inside a scope (turned).**
Asked: part 2 wrote the click's line with the depth put aside; `log_action()` then sets the
word that tells a wrapper its command wrote a line.
Built first (part 2): the word put back inside a scope, so that a wrapper wrote what it wrote
before (row `W1` then held the live line `newwin_door_descend` after the click's).
Why it was turned (ruling 2, on the second reading's F2): that live line is a way down the
session did not make. On the code before, its log given again stayed on the bench, because
nothing was selected; with the click's line before it the same log went down into the block
the click selected. Left set, the wrapper writes no line and the log given again ends as the
session did (rows `W1`, `W2`).
Others: `put back` (as part 2 built).
Undo: put `int logged = actionlog_cmd_logged;` and `if(depth) actionlog_cmd_logged = logged;`
back in `log_action_flush_pending()`; rows `W1` and `W2` then go red.

# Issue 2344: the tab menu's `Save` on a tab that is not in front (ruling 3)

Issue file: `doc/claude/issues/2344-tab-menu-save-on-a-tab-that-is-not-in-front-names-its-tab-in-the-session-log.md`
(stamp `tree=2f2021efd`, the stamp check green). `NUMBERING.md` is not edited (the driver's).
Suite: `tests/headless/test_tab_menu_save_names_its_tab_2344.tcl`, registered in both lists of
`tests/run_regression.tcl` right before `test_no_untitled_litter`.

## Measured first, on the copy before the cure (the second reading's road, rows `sv`, `svr` of its probe 5, as rows of the new suite)

`O/p5/red3_disp.out` (19:50:46 to 19:50:50, a private display): `RESULT: 6 FAILED (3 passed)`.

- `A1`, the session (two tabs, each with an unsaved wire, `tb.sch` in front, `tab_ctx_cmd
  .tabs.x1 save`, a wire typed): `t2.sch` written and no other; the log after the two wires:
  `xschem save`, `xschem wire 100 100 200 100`, no line of a tab.
- `A2`, that log given again on a second copy of the files: **`tb.sch` written, `t2.sch`
  untouched**; the end `sheets {tb.sch:2:1 t2.sch:1:1}` against the session's `{tb.sch:2:1
  t2.sch:1:0}`.
- `V1`, a Waveforms window's place in front before the menu: `t2.sch` written; after the Save
  the place in front is the viewer's (`.x2.drw untitled.sch`); the typed wire is refused there
  (`# failed: xschem wire 100 100 200 100`); the log holds `xschem save` alone.
- `V2`, that log given again: `tb.sch` written.
- `V3`, the viewer's place in front, `Save` on the tab the main window shows: the right file,
  the viewer's place in front after it, the wire refused.
- `R1` (the other tab read-only with an unsaved edit): no file, no line: red only by the two
  lines the cure adds.
- Green there: `A3` (a guard: `Save` on the tab in front), `R2`, `Z`.

The same rows on the code before the part (the built copy `/home/analog/g15l` at `19669cae7`,
one run, `XSCHEM=/home/analog/g15l/src/xschem` with my copy's suite; 20:15:47 to 20:15:51):
`O/p5/before_g15l_disp.out` `RESULT: 6 FAILED (7 passed)`, red `A1`, `A2`, `R1`, `V1`, `V2`,
`V3`; green the guards `A3`, `R2`, `M1`, `M2`, `D1`, `D2` and `Z`.

**With a separate schematic window open beside the tabs the fault is not there** (rows `M1`,
`M2`, written after the cure and green on the code before too): part 1's writer (issue 2313)
already wrote the tab's line before the save's and the window's line after it. After the cure
each line stands once (the entry's own lines; the writer adds none).

## What is built

The `save` arm of `tab_ctx_cmd` (`src/xschem.tcl`), as issue 2292 built the `close` arm:

```tcl
      set other [expr {$old ne $win_path && [xschem get current_win_path] eq $win_path}]
      if {$other} { catch {tab_line_log} }
      save_door   ;# issue 1950: a read-only tab says the cure and the way back below is still made
      xschem new_schematic switch $old {} 0 ;# no draw
      if {$other} {
        if {[window_is_viewer $old]} { catch {main_window_current} }
        set now_ [xschem get current_win_path]
        if {$now_ ne $win_path && ![window_is_viewer $now_]} { catch {tab_line_log} }
      }
```

(with its comment; the two lines `set old ...` and `xschem new_schematic switch $win_path {} 0`
before it are as they were). `tab_line_log` is the one writer of a tab's line (`xschem
new_schematic switch <window> <file>`). On the tab in front (`$other` 0) nothing is added.

After the cure: `O/p5/green3_disp.out` and `O/p5/green3_--logdir.out` `ALL PASS (11 checks)`;
`O/p5/green3_--nogui.out` `ALL PASS (0 checks)` with the two `skip:` lines (the tab bar is the
display's, as in the suite of issue 2292). With the two rows `M` added: `O/p5/final3_disp.out`
and `O/p5/final3_--logdir.out` `ALL PASS (13 checks)`, `O/p5/final3_--nogui.out` `ALL PASS (0
checks)` and the two `skip:` lines (20:16:12 to 20:16:23).

## The siblings: every entry of the menu, by its label

| entry | on a tab that is not in front | what its log holds | here |
|---|---|---|---|
| `Copy filename` | reads the file name; no look at the tab | nothing | by the code; left |
| `Open directory`, `Open circuit dir. term.`, `Open sim. dir. term.` | start a program outside xschem with the file's folder or the netlist folder | nothing | by the code (not started: a file manager, a terminal); left |
| `Edit netlist` | looks at the tab without drawing it, shows the netlist, comes back | nothing; no file changed | by the code; a Limit of issue 2344; left |
| `Save` | the cure | the tab's line, `xschem save`, the line of the tab in front again | rows `A`, `R`, `V` |
| `Close tab` | issues 2292, 2328 | the tab's line, the close's, the line of the tab in front again | their suites |
| `Detach to window` | the tab becomes a window, the tab in front stays | `xschem new_schematic detach .x1.drw`: its line names its tab; given again the log ends as the session | driven: guard rows `D1`, `D2`, green before and after; nothing built |
| `Open symbol` / `Open schematic` | makes a tab with the other view and leaves it in front (or brings that view's tab in front) | **nothing** | driven (`O/p5/probe3_disp.out`, rows `O1`, `O2` of that run, taken out of the suite after it): finding F7 below; NOT built; DECIDE |

So `Save` was the one entry that wrote a live line under another tab's line. `Detach to window`
writes a live line too and names its tab in it.

## Choices of my own in issue 2344

**Card S1. With a Waveforms window's place in front before the menu, the place in front after the Save.**
Asked: the ruling wants the rows "with the viewer's place in front before the menu too" and
the line of the tab in front again after the save; the way back leads to the viewer's place,
and a line of that place is what part 2 took out of `Close tab`.
Chose: as `Close tab` since issue 2328: the way back is made (it ends the look at the tab), then
the main window's own place comes in front (`main_window_current`), and the line written is
that tab's. No line names the viewer's place. Where the saved tab is the tab the main window
shows, its line stands before the save's and no second one follows (row `V3`).
Others: `back` (the viewer's place stays in front, no line after the save's: the lines of the
session's next work in the main window would then be carried out in the saved tab at a
replay); the viewer's place's own line (a replay without a viewer stops there).
Undo: the statement `if {[window_is_viewer $old]} { catch {main_window_current} }`.

**Card S2. A Save that wrote nothing leaves the two lines of the tabs.**
Asked: the read-only sheet says its sentence and saves nothing; the Save as form of a sheet
never saved can be given up.
Chose: the two lines are written whenever the entry acts on a tab that is not in front. Given
again they bring that tab in front and the other one back and change nothing (rows `R1`, `R2`).
The tab's line has to stand BEFORE the save's, and the entry cannot know before the form is
answered whether a line follows.
Others: `none` (no line of a tab where the save wrote none; the entry would then write the
save's line itself).
Undo: test `[save_readonly_case]` before the first `tab_line_log` for the read-only case.

**Card S3. The rows give the log again on a SECOND COPY of the files, with the folder's name turned in the log.**
Asked: the ruling's rows ("after the log is given again on a second copy of the files").
Chose: `fixture <name>` writes one more folder with the two sheets and its own library list;
the session's log is copied with the first folder's name turned into the second's
(`second_copy_log`) and given again there in a fresh xschem; the files of both folders are
compared byte for byte with what they were (`fxget`, `fxdiff`).
Others: putting the first folder's files back and giving the log again there (as the suite of
issue 2292 does for its rows that save).
Undo: none needed; a row's matter.

**Card S4. No tip-of-the-day question for issue 2344.**
Asked: "a tip question only if a designer will notice the thing at the sheet".
Chose: none. The sheet, the file written and the tab in front are what they were; the change is
two lines in the log (and in the Command window's pane, which mirrors it).
Others: one question under the session log's topic.

**Card S5. `Open symbol` / `Open schematic` is not built.**
Asked: the ruling's siblings are the entries that act on a tab not in front "and write a live
line"; an entry that writes nothing and changes no file is a Limit.
Chose: not built, measured, named in issue 2344's Limits and its Open list, and put to the
driver (F7). It writes no line, so it is outside the ruling's words; but it is not harmless as
the netlist's entry is: it makes a tab or changes the tab in front.
Others: build it in this pass (the line of the tab's making, `xschem new_schematic create {1}
<file>`, as the tab bar's `+` since issue 2292; the tab's line where it only brings a tab in
front; and a line for the `xschem set netlist_type symbol` it runs after the making; rows of
its own).

## Findings

### F7 MEDIUM as driven, older, a hand's road (not built; DECIDE): the tab menu's `Open symbol` / `Open schematic` writes no line

`O/p5/probe3_disp.out`, rows `O1`, `O2` (19:51:40 to 19:52:45; the run also holds a probe row
`O3` of mine that stood at a box and ended at its `timeout 60`, status 124, with two undo
folders left under its own scratch folder: the probe's fault, taken out).

- The session: two tabs (`tb.sch` in front, `t2.sch`), `tab_ctx_cmd .tabs.x1 {open
  <...>/t2.sym schematic}`: a third tab `.x2.drw` with `t2.sym` is made and is in front; a wire
  typed next is drawn there (`sheets {tb.sch:1:1 t2.sch:1:1 t2.sym:1:1}`). The log's lines
  after the head: `xschem wire 100 100 200 100`, alone.
- That log given again: no tab is made (`places 2`), and the wire is drawn in `tb.sch`
  (`sheets {tb.sch:2:1 t2.sch:1:1}`).

The same on the tab in front (by the code: the arm does not ask which tab is in front). Not
driven: the road where the other view is in a tab already (the arm brings it in front with the
bare switch, which writes no line); what a save made in the new tab writes at a replay.

## Gaps I know of

- Not driven: `Save` on a tab not in front whose sheet was never saved (the Save as form); a
  tab one level down in a block; a real right click with a pointer (the rows call
  `tab_ctx_cmd` with the tab's button, as the suites of issues 2292 and 2328 do).
- The rows `M1`, `M2` hold one state of a separate schematic window (it is in front before the
  menu, the saved tab is not shown). A separate window that is NOT in front, and a tab that
  was detached, were not driven.
- The four entries that start a program or copy a name were read, not started.

# The build and the runs of the repair pass (ruling 7), what the driver must decide, my own runs

## The build

- `make -C src`, serial, niced, behind the guard, after the two C repairs (19:45:40 to 19:45:42):
  rc 0; `xinit.o` and `util.o` compiled, the link; one warning, the old one (`util.c:222`,
  `-Wdiscarded-qualifiers` in `my_strndup`); `O/p5/make1.out`. `make -q` exit 0 then.
- The `save` arm is Tcl, read at xschem's start: no build for it.
- At the end: `make -C src` behind the guard (20:30:35): "Nothing to be done for 'all'", rc 0, no
  warning; `make -q` exit 0; the binary is the one of 19:45:42 that every run of the pass after
  the two C repairs used (`O/p5/make_end.out`).

## The runs on the copy as it stands

All through `tests/headless/run_suites.sh` on a private display, one start at a time.

- **The whole list of part 2 with the new suite** (`O/p5/batch.sh`; 19:56:57 to 20:15:20; lines
  in `O/p5/batch.txt` and `O/p5/batch_fences.txt`, the outputs in `O/p5/runs/`, the table in
  `O/p5/runs_summary.txt`): the family of `O2.md`, 45 suites on three arms, 135 runs: with a
  display 45 PASS, with the session log on 45 PASS, without a display 41 PASS and 4 that skip
  themselves there (`test_context_menu_log`, `test_close_other_window_1720`, `test_select_at`,
  `test_multi_window`); 0 FAIL, 0 TIMEOUT. The fences, 5 suites on two arms: 10 PASS.
- Checks without a display / with one / with the session log on, from that run: part 2's suite
  15 / 26 / 26; the new suite 0 / 11 / 11 (and 0 / 13 / 13 after the rows `M`, run again alone:
  `O/p5/final3_*.out`); the suite of issue 2292 0 / 49 / 49; of issue 2303 27 / 127 / 431;
  of issue 2313 0 / 74 / 74; of issue 1950 12 / 33 / 33; of issue 2197 3 / 12 / 12;
  `test_startup_quiz` 825 / 910 / 910; `test_home_isolation` 123 / 123 / 123;
  `test_issue_stamp` 102 / 102 / 102.
- **The rest of part 1's family and the fences of a registration** (`O/p5/batch3.sh`, after the
  rows `M` were added): 24 suites on three
  arms, 72 runs (20:16:41 to 20:28): with a display 24 PASS, with the session log on 24 PASS,
  without a display 15 PASS and 9 that skip themselves there; 0 FAIL, 0 TIMEOUT.
  `test_suite_watchdog_1403` (40 / 40), `test_registered_banner_1626` (10 / 10),
  `test_home_isolation` (123 / 123) and `test_issue_stamp` (102 / 102) without a display and
  with one: 8 PASS (to 20:30:22). `O/p5/batch3.txt`, `O/p5/batch3_fences.txt`,
  `O/p5/runs3_summary.txt`, the outputs in `O/p5/runs3/`.
- **The stamp check** (`tclsh tests/headless/issue_stamp.tcl`): `ISSUE-STAMP: ok (0 problems)` after the
  last edit of the two issue files (20:30:38).

## What the driver must decide

1. **F7** (`Open symbol` / `Open schematic` of the tab menu write no line; the lines after them
   land in another sheet at a replay): an issue of its own with a build (`line`), or the Limit
   it is now. Outside ruling 3's words (it writes no live line), so not built.
2. Card S1: with a Waveforms window's place in front before the menu, the main window's place
   is in front after the Save (as `Close tab`); the other is `back`.
3. Card S2: a Save that wrote nothing leaves the two lines of the tabs; the other is `none`.
4. Card S4: no tip-of-the-day question for issue 2344.
5. Issue 2344's stamp says `open=4` (its Open list has four entries: three CONFIRM, one
   DECIDE); issue 2328's stays `open=3`. The wording of both Open lists is the driver's.

## About my own runs (the repair pass)

- Own work from 19:40:47 to 20:31 by `date`. The guard never waited (no line `ok_to_run: waited`
  in the runners' files, none seen at a start by hand).
- Every start (one build, the suites' runs, the two runners, the Before run) went through `sh
  /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, one process tree at a
  time, on a private display (`env -u DISPLAY AUDIT_DISPLAY=private`), with
  `TMPDIR=/home/analog/t15/o`.
- `/home/analog/g15l`: one start, the Before run of the new suite's rows (20:15:47, 4 s), with
  my copy's suite and that copy's binary; nothing was written there (the suite's scratch folder
  is under my copy's `tests/headless/.scratch`).
- A probe row of mine (`O3` in `O/p5/probe3_disp.out`) stood at a box and ended at its own
  `timeout 60`; no signal was sent. Two bounded waits on a runner's file were moved to the
  background by the harness and ended by themselves; nothing else ran beside a runner.
- `/tmp/Xschem.log*`, read only: the newest before my first start and after my last is
  `/tmp/Xschem.log.9` of 17 December 14:18:32. No start of mine wrote there.
- Autosave files in the copy outside `tests/headless/.scratch`: 0. The temp folder at
  the end: empty.
- Nothing was written in `~/.xschem`, `~/.spiceinit`, `/tmp/Xschem.log*`, another agent's copy
  or folder. No folder `/tmp/xschem_emergencysave_*` was listed or removed. No simulation was
  started. No permission check refused a step. No commit, no stash, no reset, no sub-agent, no
  signal sent. `doc/claude/issues/NUMBERING.md` is not edited.
- `git status --short` at the end:
  ```
   M doc/claude/left_1915_batch/receipts/R15-O-fix.md
   M doc/claude/specs/action_log_absorb.md
   M src/util.c
   M src/xinit.c
   M src/xschem.tcl
   M tests/run_regression.tcl
  ?? doc/claude/issues/2328-session-log-a-held-click-inside-a-scope-and-close-tab-beside-a-waveforms-window.md
  ?? doc/claude/issues/2344-tab-menu-save-on-a-tab-that-is-not-in-front-names-its-tab-in-the-session-log.md
  ?? tests/headless/test_held_click_in_scope_close_tab_beside_viewer_2328.tcl
  ?? tests/headless/test_tab_menu_save_names_its_tab_2344.tcl
  ```

# Second repair pass (17 December)

After the closing read of the repair pass (`/home/analog/gbs15/driver/verify15_O2c.md`, findings
C1 to C6) the driver's rulings 12 to 14 (the third section of
`/home/analog/gbs15/R15/rulings15_O2.md`) are this pass's whole list. Started 20:52:35 on the copy
as the repair pass left it (the files of that hand-over kept by the driver in
`/home/analog/gbs15/R15/snap_O6/`). My folder: `/home/analog/gbs15/R15/O/p6/`. Against that
snapshot four files differ, and this receipt (this section appended): `src/xschem.tcl`
(`O/p6/second_pass_code.diff`: 32 lines added, none removed or changed), the suite of issue 2344
(`O/p6/second_pass_suite.diff`: 107 added, 14 removed), issue 2328's file (`O/p6/2328_issue.diff`:
11 added) and issue 2344's (`O/p6/2344_issue.diff`: 141 added, 54 removed). No C changed: no
build.

## What is built

| ruling | what | where | rows, red first |
|---|---|---|---|
| 12 (C1, CURE, issue 2344) | `Open symbol` / `Open schematic` write the line that makes their tab, or the line of the tab they bring in front | the `open` arm of `tab_ctx_cmd`, `src/xschem.tcl` | `F1`, `F1R`, `F2`, `F2R`, `F3`, `F3R` (the closing read's `f7s`, `f7b`, `f7c`, each with a save and its log given again) |
| 13 (C2, the `save` arm) | where the tab asked for could not be looked at, nothing is saved and one sentence names the cure | the `save` arm of `tab_ctx_cmd`; `tab_save_busy_say` (new) | `B1` |
| 13 (the `close` arm) | NOT touched | a Limit of issue 2344 by name; its Open list, entry 3 | none |
| 14 (C3; C6) | one Limit more in issue 2328; the three lines of the papers | the two issue files | none |

### Ruling 12: the `open` arm

Read first: a door into a new tab writes the line that makes its tab (issue 2171:
`open_sub_schematic <name>` for a block's door; the engine's `xschem load_new_window {<file>}`
for a file's door), and since issue 2292 the tab bar's `+` writes its own command through
`tab_door_state` / `tab_door_log` (the live line where a tab came of the press, `# declined:
<line>` where none did); a hand's change of tab writes that tab's line (`tab_by_hand`,
`tab_line_log`). The arm now does both, with the same two helpers:

```tcl
      if {$found} {
        set before_ [xschem get current_win_path]
        xschem new_schematic switch $tabname {} 1 ;# draw
        if {$before_ ne $tabname && [xschem get current_win_path] eq $tabname} { catch {tab_line_log} }
      } elseif {[hi_descend_house_full]} {
        newwin_no_place   ;# issue 2000: no place: said, and this tab keeps its kind
      } else {
        set st_ [tab_door_state]
        xschem new_schematic create {1} $counterpart
        catch {tab_door_log [list xschem new_schematic create 1 $counterpart] $st_}
        if {$filetype ne {symbol} } { xschem set netlist_type symbol}
      }
```

Added: the three statements with `before_`, `st_` and `tab_door_log`, and the comment above the
`if`. The line written is `xschem new_schematic create 1 <file>` (the file by its whole path, as
the arm hands it to the command).

### Ruling 13: the `save` arm, and what a hand reaches

```tcl
      set old [xschem get current_win_path]
      xschem new_schematic switch $win_path {} 0 ;# no draw
      if {[xschem get current_win_path] ne $win_path} { tab_save_busy_say $filename ; return }
```

(the third statement and its comment are new; what follows is the repair pass's) and

```tcl
proc tab_save_busy_say {f} {
  set name {that tab} ; if {$f ne {}} { set name "'[file tail $f]'" }
  if {[info procs ciw_echo] ne {}} {
    catch {ciw_echo "Save of $name: nothing was saved. This window is busy with another command, so the tab could not be brought up for its save. Let the command under way end (close its dialog, or wait for it), then choose Save in the tab's menu again." error}
  }
  catch {xschem::field_say "NOT saved: let the command under way end, then Save again (this window is busy: $name)"}
  return 0
}
```

beside `save_door`, in the form of `newwin_busy_say` (the whole sentence in the Command window,
the short form, the way out first, in the status line).

**Can a hand reach the tab's menu in a window that is busy? Yes, where no form holds the
pointer.** `O/p6/busy_hand.tcl`, one xschem on a private display (`:203`, openbox), the sheets
copies in `O/p6/busy_fx`, a REAL right click and a REAL click by the X server's own test events
(`O/p6/xt.py`, the helper of part 2's hand tries; it refuses any display that is not an Xvfb of
this machine); 20:57:52 to 20:58:16, on the code after the cure; `O/p6/busy_hand.txt`:

- A, the window marked busy by script (`xschem wait_mark`, the mark a point of a campaign puts
  on its window), nothing holding the pointer: the right click on the other tab raised the
  menu, the click on `Save` pressed it; no file written (`tb.sch=5435a29b t2.sch=3dd329e8`, both
  still unsaved), the status line and the Command window hold the sentence.
- A2, the window free again (a control): the menu, `Save`: `t2.sch` written (`3d903b0b`), `tb.sch`
  not.
- B, the window marked busy and a toplevel holding a grab (a stand-in for a form that takes the
  pointer): the right click raised no menu.

Not driven: a real point of a campaign; which of xschem's own forms hold a grab.

### Ruling 14: the papers

- Issue 2328, Limits: one bullet more, by name: a press whose command is the refused way down
  AND more work loses the line of that work where a click was held (the closing read's C3, its
  rows `tw2`, `tw1`, `tw0`).
- Issue 2344 (C6): the "Not driven" of a never-saved tab and of a tab one level down now says
  they were driven by script and hold, with what each log holds; the Limit of `Open symbol`
  with its "was not driven" is gone (the entry is cured, and what a save wrote is in "What a
  user did and saw"); the closing read's C4 (a wire drawn by hand: one line of the written
  file differs) and C5 (after a replay the main window shows the saved tab) are Limits.
- Issue 2344 says what it covers now (three things: the `Save`, the two `Open` entries, the
  `Save` in a busy window); `Close tab` in a busy window is a Limit by name and entry 3 of its
  Open list; the stamp says `open=6` and the Open list has six entries.

## Rows, and how each was seen red

All in `tests/headless/test_tab_menu_save_names_its_tab_2344.tcl` (its head says what it covers
now). On the copy as the repair pass left it, before either change (20:55:44 to 20:55:51, a
private display): `O/p6/red_disp.out` `RESULT: 7 FAILED (14 passed)`, the seven new rows and no
other:

- `B1`: in the busy window `tb.sch` (the tab in front) was written, the log holds `xschem save`,
  the status line holds the pointer's line and the Command window no sentence;
- `F1`: the log after the tabs' lines is `xschem wire 0 0 70 0`, `xschem save`; `F1R`, given
  again on a second copy: `places 2`, the wire in `tb.sch`, **`tb.sch` written**, `t2.sym` not;
- `F2`, `F2R`: the same for `Open schematic` on a symbol's tab (`tb.sch` written at the replay);
- `F3`: no line of the tab that came in front; `F3R`: the wire in `tb.sch`, `tb.sch` written.

`F4` (a guard: the symbol's tab is in front already, no line) was green there. After the two
changes (20:56:25 to 20:56:31): `O/p6/green1_disp.out` `ALL PASS (21 checks)`.

`F5`, `F5R` (`Open symbol` with a separate schematic window open beside the tabs, where issue
2313's writer writes too) were written after the cure and are green on it (`O/p6/f5_disp.out`
`ALL PASS (23 checks)`): the line that makes the tab stands once. Seen red on the code before
the part (the built copy `/home/analog/g15l` at `19669cae7`, one run with
`XSCHEM=/home/analog/g15l/src/xschem` and my copy's suite, 21:18:45 to 21:18:51):
`O/p6/before_g15l_disp.out` `RESULT: 15 FAILED (8 passed)`, red `A1 A2 R1 V1 V2 V3 B1 F1 F1R F2
F2R F3 F3R F5 F5R`, green the guards `A3 R2 M1 M2 F4 D1 D2` and `Z`. There `F5`'s log ends
`xschem new_schematic switch .drw`, `xschem wire 0 0 70 0`, `xschem save`, and `F5R` writes
`tb.sch`.

## Choices of my own

**Card O1. The line of the tab that `Open symbol` / `Open schematic` makes.**
Asked: "what a door into a new tab writes (issue 2171's line that makes the tab)".
Chose: the entry's own command, `xschem new_schematic create 1 <file>`, through `tab_door_log`,
as the tab bar's `+` writes its own command since issue 2292. Given again it makes the tab with
the same file and leaves it in front, and it asks no `Already open`, as the entry asks none.
Others: `xschem load_new_window {<file>}` (the line of a load into a new tab; another command
than the entry runs).
Undo: the two statements with `st_` and `tab_door_log`.

**Card O2. No line for the `xschem set netlist_type symbol` the arm runs after the making.**
Asked: the arm sets the new tab's kind after `create` where the entry's tab is a schematic.
Chose: no line. By the code the load of a symbol's file sets that kind itself
(`load_schematic()`, `src/save.c`: a file that reads as a symbol, or a name ending in `.sym`
that is not there yet), so the tab a replay makes has it. Rows `F1R`, `F2R`: the file
written at the replay is byte for byte the session's.
Others: a second live line.
Undo: none (nothing built).

**Card O3. Where the view is in a tab already, a line only where the tab in front changed.**
Chose: the rule of `tab_by_hand` (a click on a tab that is in front writes nothing): row `F4`.
Others: the line always.

**Card B1. How the `save` arm knows that the look was refused, and what it says.**
Asked: "where the switch to the asked tab was refused (a busy window)".
Chose: the place in front after the switch is not the tab asked for (the test the repair pass's
`$other` already made); the arm returns before anything else. The sentence is one, in the form
of `newwin_busy_say`; it names the tab's file.
Others: asking the window's busy count (`xschem get semaphore`) before the switch.
Undo: the one statement in the arm; the proc.

**Card B2. `Edit netlist` is left.** By the code the entry makes the same look, which a busy
window refuses the same way, and then shows the netlist of the tab in front. It writes nothing
and changes no file; the ruling names the `save` arm alone. A Limit of issue 2344; F8 below.

**Card T. No tip-of-the-day question.** A designer meets the sentence of a refused `Save` only in
a busy window; the rest is the log's.

## Gaps I know of

- `Open symbol` / `Open schematic`: not driven with a Waveforms window's place in front before
  the menu, with a separate schematic window IN FRONT before the menu (one open beside the
  tabs: rows `F5`, `F5R`), at a full house, in a busy window, and by a real right click.
- `B1` holds the window busy by the script's mark; the real pointer's try (above) ran on the
  cured code only.
- The closing read's rows `nsv`, `nsg`, `lvl` (a never-saved tab, the tab one level down) are in
  no row of the suite.

## Findings

### F8 LOW, older, by the code (not driven, not built): `Edit netlist` of the tab menu in a busy window shows the netlist of the tab in front

The `netlist` arm of `tab_ctx_cmd` makes the look the `save` arm makes and goes on whatever is in
front. It writes nothing and changes no file.

## What the driver must decide

1. F8: a Limit (as now), or the sentence of the `save` arm there too.
2. Card O1: the form of the line that makes the tab (the entry's own command, built).
3. Issue 2344's Open list has six entries now (`open=6`): two kept from before, `Close tab` in
   a busy window (DECIDE, the measurement in its Limit), the `Save` in a busy window, the form
   of the `Open` entries' line, no tip question. Their wording is the driver's.

## The runs on the copy as it stands

All through `tests/headless/run_suites.sh` on a private display, one start at a time; without a
display / with one / with the session log on.

- **The whole list of part 2** (`O/p6/batch.sh`; 21:00:13 to 21:18:11; `O/p6/batch.txt`,
  `O/p6/batch_fences.txt`, the outputs in `O/p6/runs/`, the table in `O/p6/runs_summary.txt`):
  the family of `O2.md`, 45 suites on three arms, 135 runs: with a display 45 PASS, with the
  session log on 45 PASS, without a display 41 PASS and 4 that skip themselves there; 0 FAIL,
  0 TIMEOUT. The fences, 6 suites on two arms (`test_suite_watchdog_1403` and
  `test_registered_banner_1626` among them, both run after the rows `F5` were in the suite):
  12 PASS.
- From that run: part 2's suite 15 / 26 / 26; the suite of issue 2344 0 / 21 / 21, and with the
  rows `F5`, `F5R`, run again alone, 0 (the two `skip:` lines) / 23 / 23 (`O/p6/final_--nogui.out`,
  `O/p6/f5_disp.out`, `O/p6/final_--logdir.out`); the suite of issue 2171 8 / 8 / 44; of issue
  2292 0 / 49 / 49; of issue 2303 27 / 127 / 431; `test_issue_stamp` 102 / 102 / 102.
- **The stamp check** (`tclsh tests/headless/issue_stamp.tcl`) after the last edit of the two
  issue files (21:19): `ISSUE-STAMP: ok (0 problems)`.
- Not run in this pass: the rest of part 1's family (the 24 suites of the repair pass's second
  runner).

## About my own runs (the second repair pass)

- Own work from 20:52:35 to 21:20 by `date`. The guard never waited (no line `ok_to_run: waited` in the runner's files, none at
  a start by hand).
- Every start (the suite's runs, the probe with the real pointer, the runner) went through `sh
  /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, one process tree at a
  time, on a private display, with `TMPDIR=/home/analog/t15/o`. No build (no C changed);
  `make -q -C src`: exit 0, the binary of 19:45:42.
- The probe `O/p6/busy_hand.tcl` ran through `tests/headless/gated_xschem.sh` (a throwaway
  HOME, a private display); its sheets and its undo folder are under `O/p6/`.
- `/tmp/Xschem.log*`, read only: the newest before my first start and after my last is `/tmp/Xschem.log`
  of 17 December 20:36:51, older than this pass (the closing read names it: an xschem of another
  tree). No start of mine wrote there.
- Autosave files in the copy outside `tests/headless/.scratch`: 0. The temp folder at
  the end: empty.
- Nothing was written in `~/.xschem`, `~/.spiceinit`, `/tmp/Xschem.log*`, another agent's copy
  or folder; `/home/analog/g15l` was not started in this pass. No folder
  `/tmp/xschem_emergencysave_*` was listed or removed. No simulation was started. No permission
  check refused a step. No commit, no stash, no reset, no sub-agent, no signal sent.
  `doc/claude/issues/NUMBERING.md` is not edited.
- `git status --short` at the end:
  ```
   M doc/claude/left_1915_batch/receipts/R15-O-fix.md
   M doc/claude/specs/action_log_absorb.md
   M src/util.c
   M src/xinit.c
   M src/xschem.tcl
   M tests/run_regression.tcl
  ?? doc/claude/issues/2328-session-log-a-held-click-inside-a-scope-and-close-tab-beside-a-waveforms-window.md
  ?? doc/claude/issues/2344-tab-menu-save-on-a-tab-that-is-not-in-front-names-its-tab-in-the-session-log.md
  ?? tests/headless/test_held_click_in_scope_close_tab_beside_viewer_2328.tcl
  ?? tests/headless/test_tab_menu_save_names_its_tab_2344.tcl
  ```

# Third small pass (17 December)

Found by hand on 17 December (`/home/analog/gbs15/driver/look23b.md`, Findings, 2), in a library
that keeps a cell's views in folders (`<cell>/schematic/<cell>.sch`, `<cell>/symbol/<cell>.sym`):
the tab menu's `Open symbol` on a block's tab opened an EMPTY sheet `<cell>/schematic/<cell>.sym`,
a file that is not there; older, and in the path of what the second repair pass changed (the
entry's line names that file). The driver's rulings for this pass: cure it as issue 2346, the
smallest cure, rows red first by the menu's own road, the papers. Started 22:16:37 on the copy
committed and clean at `0636e2d07`. My folder: `/home/analog/gbs15/R15/O/p7/`. No C changed: no
build.

## What is built

One proc, new, right before `tab_context_menu` (`src/xschem.tcl`), with its comment:

```tcl
proc tab_other_view_file {f ext} {
  set dir [file dirname $f]
  lassign [expr {$ext eq {.sym} ? {schematic symbol} : {symbol schematic}}] own other
  if {$f ne {} && [file tail $dir] eq $own} {
    set o [file join [file dirname $dir] $other [file rootname [file tail $f]]$ext]
    if {[file isfile $o]} { return $o }
  }
  return [abs_sym_path $f $ext]
}
```

and the two places of `tab_context_menu` where `$search_schematic` is not 1:

```tcl
      set counterpart [tab_other_view_file $filename .sym]   ;# issue 2346
      ...
      set counterpart [tab_other_view_file $filename .sch]   ;# issue 2346
```

(each was `set counterpart [abs_sym_path $filename <ext>]`). The two arms of `$search_schematic ==
1` are as they were. Nothing else of the source changed: `git diff 0636e2d07 -- src/xschem.tcl` is
`O/p7/third_pass_code.diff`.

Where the tab's file sits in the folder of its own view and the other view's file is there in
the folder beside it, that file is answered; in every other case what `abs_sym_path $f $ext`
answers, by the same call as before.

## Rows, and how each was seen red

In `tests/headless/test_tab_menu_save_names_its_tab_2344.tcl` (its head names issue 2346 as its
fourth thing), a group `L` on a fixture `lib` with the folder layout (`cella` with both views,
`cellb` with a schematic and no symbol, `cellc` with a symbol and no schematic). The rows go by
the menu's own road: `menu_pick` puts the menu up for the tab's button with `tab_context_menu`
(what the right click's binding runs) and presses the entry's own button; `menu_offers` reads
the file from the entry's own command and takes the menu down unpressed.

On the copy as it stood at `0636e2d07` with the rows added, before the change (22:18:04 to
22:18:13, a private display): `O/p7/red_disp.out` `RESULT: 3 FAILED (24 passed)`:

- `L1`: after `Open symbol` the tab's file is `lib/cella/schematic/cella.sym`, kind symbol, 0
  devices, 0 lines (an empty sheet); the wire and the save wrote that stray file (`the stray
  file 10`), the symbol's own file was not written, and the log's line is `xschem new_schematic
  create 1 lib/cella/schematic/cella.sym`;
- `L1R`: the log given again on a second copy makes the same empty tab and writes the same
  stray file there;
- `L2`, the mirror: after `Open schematic` on the symbol's tab the file is
  `lib/cella/symbol/cella.sch`, 0 devices; the save wrote that stray file (`01`).

`L3` (the guard) was green there. After the change (22:18:28 to 22:18:38): `O/p7/green_disp.out`
`ALL PASS (27 checks)`: `L1` `front .x2.drw lib/cella/symbol/cella.sym kind symbol devices 0 lines
6`, that file written, no stray file, the line names it; `L2` `lib/cella/schematic/cella.sch kind
spice devices 1`.

## Choices of my own

**Card V1. The proc sits beside `tab_context_menu` and asks for the file itself.**
Asked: "one small proc beside `chksave::own_symbol` or beside `tab_context_menu`".
Chose: beside the menu, its one caller; it tests the folder's name and `file isfile`, and hands
every other case to the same `abs_sym_path` call as before.
Others: beside `chksave::own_symbol`, or calling it (it answers `{}` for a cell with no symbol
and knows the one direction only).
Undo: the proc and the two calls.

**Card V2. The rows press the entry's button, with no real pointer.**
Chose: `tab_context_menu <the tab's button>` and `.ctxmenu.b6 invoke` 400 ms later, inside the
suite's second xschem; the file the entry opens is the one the menu itself worked out.
Others: a real right click (the helper of the second repair pass's probe); not built into a row.

**Card V3. The two folder names are the words `schematic` and `symbol`.** As
`chksave::own_symbol` has the one. A view folder of another name gets what it got.

**Card V4. The guard row reads what the entry offers and opens nothing** (four tabs, the file
in each entry's own command): the cases that must not move are answers of the same call as
before (a typed `create` of a file that is not there stood at a box in a probe of the repair
pass, so the guard opens none).

## Gaps I know of

- No real right click; no hand's try in the user's own library (the rows' fixture has the same
  folder layout, written by the suite).
- `L2` has no row that gives its log again (`L1R` holds that for `Open symbol`).
- Windows was not driven.

## Findings

### F9 LOW to MEDIUM, older (not built: the ruling leaves those arms; DECIDE): with `search_schematic` at 1 the entry offers the other view of the tab in FRONT

`O/p7/ss_probe.tcl`, one xschem on a private display through `gated_xschem.sh` (22:18:55, 2 s),
`O/p7/ss_probe.txt`: two tabs, `tb.sch` in front. The menu put up for the tab of `t2.sch` offers
`open {t2.sym}` with the setting at 0 (as it comes) and `open {tb.sym}` with it at 1; the menu of
the tab in front offers `tb.sym`. The two arms read `xschem get current_name`. A Limit of issue
2346 and entry 2 of its Open list.

## What the driver must decide

1. F9: the two `search_schematic == 1` arms (follow the menu's own tab, or leave).
2. Issue 2346, Open 1: a cell in folders whose other view is not there yet keeps the empty sheet
   beside the tab's own file (as before, by the ruling); the other is to name it in the other
   view's folder.
3. Issue 2346's stamp: `tree=0636e2d07`, `open=3` (two CONFIRM, one DECIDE); its wording is the
   driver's. `NUMBERING.md` is not edited.

## The runs on the copy as it stands

All through `tests/headless/run_suites.sh` on a private display, one start at a time; without a
display / with one / with the session log on.

- **The whole list of part 2** (`O/p7/batch.sh`; 22:19:06 to 22:37:49; `O/p7/batch.txt`,
  `O/p7/batch_fences.txt`, the outputs in `O/p7/runs/`, the table in `O/p7/runs_summary.txt`),
  started after the change and the rows were in: the family of `O2.md`, 45 suites on three
  arms, 135 runs: with a display 45 PASS, with the session log on 45 PASS, without a display 41
  PASS and 4 that skip themselves there; 0 FAIL, 0 TIMEOUT. The fences, 6 suites on two arms:
  12 PASS.
- From that run: the suite of issue 2344 (with the rows `L`) 0 (the two `skip:` lines) / 27 /
  27; part 2's suite (issue 2328) 15 / 26 / 26; the suite of issue 2171 8 / 8 / 44; of issue
  2292 0 / 49 / 49; of issue 2303 27 / 127 / 431; `test_startup_quiz` 825 / 910 / 910;
  `test_issue_stamp` 102 / 102 / 102 (run after issue 2346's file was written).
- **The stamp check** (`tclsh tests/headless/issue_stamp.tcl`) at the end (22:38):
  `ISSUE-STAMP: ok (0 problems)`.
- Not run in this pass: the rest of part 1's family (the 24 suites of the repair pass's second
  runner).

## About my own runs (the third small pass)

- Own work from 22:16:37 to 22:39 by `date`. The guard never waited (no line `ok_to_run: waited` in the runner's files, none at
  a start by hand).
- Every start (the suite's runs, one probe, the runner) went through `sh
  /home/analog/gbs15/R15/ok_to_run.sh && nice -n 15 ionice -c 3 ...`, one process tree at a
  time, on a private display, with `TMPDIR=/home/analog/t15/o`. No build; `make -q -C src`:
  exit 0.
- `/tmp/Xschem.log*`, read only: the newest before my first start and after my last is `/tmp/Xschem.log`
  of 17 December 20:36:51, older than this pass. No start of mine wrote there.
- Autosave files in the copy outside `tests/headless/.scratch`: 0. The temp folder at
  the end: empty.
- Nothing was written in `~/.xschem`, `~/.spiceinit`, `/tmp/Xschem.log*`, another agent's copy
  or folder; `/home/analog/g15l` was not started. No folder `/tmp/xschem_emergencysave_*` was
  listed or removed. No simulation was started. No permission check refused a step. No commit,
  no stash, no reset, no sub-agent, no signal sent.
- `git status --short` at the end:
  ```
   M doc/claude/issues/2344-tab-menu-save-on-a-tab-that-is-not-in-front-names-its-tab-in-the-session-log.md
   M doc/claude/left_1915_batch/receipts/R15-O-fix.md
   M src/xschem.tcl
   M tests/headless/test_tab_menu_save_names_its_tab_2344.tcl
  ?? doc/claude/issues/2346-tab-menu-open-symbol-in-a-library-with-view-folders-opens-the-symbols-own-file.md
  ```

# Last small pass of issue 2346 (17 December)

After the short read of the third small pass (`/home/analog/gbs15/driver/verify15_O2c3.md`,
findings E1 and E2) and one thing the driver found. Started 22:47:06 on the copy committed and
clean at `09213f413`. My folder: `/home/analog/gbs15/R15/O/p8/`. No C changed: no build.

## What is built

1. **E1, the file beside wins where it is there** (`tab_other_view_file`, `src/xschem.tcl`;
   `O/p8/last_pass_code.diff`). The proc now asks first what `abs_sym_path $f $ext` answers; a
   file that is there is the answer; only where it is not there, the other folder's file where
   that one is there; else the old answer. The proc as it reads now:

   ```tcl
   proc tab_other_view_file {f ext} {
     set beside [abs_sym_path $f $ext]
     if {$f eq {} || [file isfile $beside]} { return $beside }
     set dir [file dirname $f]
     lassign [expr {$ext eq {.sym} ? {schematic symbol} : {symbol schematic}}] own other
     if {[file tail $dir] eq $own} {
       set o [file join [file dirname $dir] $other [file rootname [file tail $f]]$ext]
       if {[file isfile $o]} { return $o }
     }
     return $beside
   }
   ```

   New: the two lines with `beside` at its head and `return $beside` at its end (it was `return
   [abs_sym_path $f $ext]`); the test `$f ne {}` moved from the `if` of the folder into the
   first return. The comment above the proc says the rule. The mirror is the same code.
2. **The stamp of issue 2346's file**: `tree=24118009a` (it was `tree=0636e2d07`, a commit of
   this copy alone); `git merge-base --is-ancestor 24118009a HEAD` holds here.
3. **Issue 2346's papers (E2)**: "What it does now" says "where no file of the other view lies
   beside the tab's own"; the Limits name the rule in one bullet (the file beside wins; the
   folder above is not asked whether it carries the cell's name); the real right click is said
   driven by hand on 17 December, on scratch copies of two cells of the tree's own library;
   Tests name `L4`. `NUMBERING.md` is not edited.

## The row, red first

`L4` in `tests/headless/test_tab_menu_save_names_its_tab_2344.tcl`, beside `L3`, on two more
cells of the fixture's `lib`: `celld` (`schematic/celld.sch`, `schematic/celld.sym` beside it,
`symbol/celld.sym` in the folder beside) and `celle`, the mirror. It reads what the menu's entry
offers for each tab (`menu_offers`), opening nothing.

On the copy as it stood at `09213f413` with the row added (22:47:35 to 22:47:48, a private
display): `O/p8/red_disp.out` `RESULT: 1 FAILED (27 passed)`, `L4` alone: `Open symbol:
lib/celld/symbol/celld.sym`, `Open schematic: lib/celle/schematic/celle.sch` (the files of the
folders beside). After the change: `Open symbol: lib/celld/schematic/celld.sym`, `Open
schematic: lib/celle/symbol/celle.sch`, and `L1`, `L1R`, `L2`, `L3` as they were.

## The runs on the copy as it stands

Through `tests/headless/run_suites.sh` on a private display, one start at a time, each behind
the guard, niced (22:48:24 to 22:49:04): the suite of issue 2344 with a display `ALL PASS (28
checks)`, with the session log on `ALL PASS (28 checks)`, without a display `ALL PASS (0
checks)` and its two `skip:` lines (`O/p8/final_disp.out`, `O/p8/final_--logdir.out`,
`O/p8/final_--nogui.out`); `test_issue_stamp` without a display `ALL PASS (102 checks)`
(`O/p8/stamp_nogui.out`); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0
problems)`. Nothing else was run in this pass. The guard never waited. No commit, no signal
sent, no permission check refused a step.

# Part 3: a form's own line in the session log: the Descend form given up or refused, the opening of the form Create Instance (issue 2329)

18 December 2026, on `/home/analog/g15o` at `fcc8b7179` (clean and built at the start). Not
committed. The choices named below are the driver's, taken on the user's page under the
user's standing words; the user can overrule each. Folder of this part:
`/home/analog/gbs15/R15/O/p9/`.

## The answer the brief asks for first

**A symbol that was picked in the form and put down IS put at the same place by a replay.**
The put-down has its own line (`xschem instance <symbol> <x> <y> <rot> <flip> <attributes>
selected`), and that line alone makes the instance. Measured on the copy before any change
(rows `I3`, `I4` of the new suite; `today_why.txt`, sessions `i3`, `i4`): the session's log is
`xschem create_instance`, `xschem instance blk.sym 640 -260 0 0 name=x2 selected`, `xschem
unselect_all 1 start`; given again in a fresh xschem the sheet holds `x2 blk.sym 640 -260 0
0`, nothing is selected, nothing is on the pointer, as the session. What differed was the
form: up after the replay, closed in the session. The roads `iform-*` of issue 2303's suite
hold the same (they pass before and after). So there is no finding of that kind; the cure is
one writer.

## Measured first, on the copy before the cure

Each session a fresh xschem with its own log (`--logdir`), the entry pressed through the
menu's own command, the form answered by its own buttons, then the log's lines; the log then
given again in one more fresh xschem through `replay_action_log_run`, where a Descend form
that comes and waits is noted and closed so that the row ends. `O/p9/today_why.txt` (the rows'
sessions) and `O/p9/today_why2.txt` (with the sessions run for their lines alone):

| the session | its log | given again |
|---|---|---|
| `d1` the block clicked, Edit > `Push schematic`, `Cancel`, Delete | click, `hi_descend`, `xschem delete` | `stood at {.hi_descend}` |
| `d3` the same while the header's `Text input` waits | the same | the same |
| `d5` a run's mark and `Text input`, `New tab` then `OK`: the busy sentence, no tab, `Already open` not asked | the same | the same |
| `d7` the same with `New window` | the same | |
| `d14` a window busy with two commands: no form comes | the same | |
| `d9` `hi_descend` typed in the Command window, `Cancel` | the same | `stood at {.hi_descend}` |
| `d8` the form's key (`by_hand {hi_descend}`), `Cancel` | click, `xschem delete` | |
| `d12` `OK`, `Current window`, busy | click, `# declined: xschem descend`, `xschem delete` | |
| `d11` `OK`, `Current window`, free | click, `xschem unselect_all`, `xschem descend -inst x1 1 -mode edit` | |
| `d13` `OK`, `New tab`, free | click, `xschem unselect_all`, `hi_descend_newwin x1 {schematic schematic blk.sch} tab 1 edit` | |
| `i1` a resistor clicked, `xschem create_instance`, Escape, Delete | click, `xschem create_instance`, `xschem delete` | ends with `forms {.ciform}` |
| `i5` Edit > `Create Instance`, Escape, Delete | the same | |
| `w7` `xschem create_instance` typed, Escape, Delete | the same (the line once) | |
| `i3` the form, a symbol picked and put down, Escape | `xschem create_instance`, `xschem instance blk.sym 640 -260 0 0 name=x2 selected`, `xschem unselect_all 1 start` | the same sheet, `forms {.ciform}` |
| `i7` that xschem gives a copy of its own log again | | `a symbol is on the pointer 1, forms {.ciform}, devices 6` |
| `w3` a symbol picked and given up by Escape | `xschem create_instance` | `forms {.ciform}` |
| `w1` a symbol left on the pointer at the session's end | `xschem create_instance` | nothing on the pointer, `forms {.ciform}` |
| `w5` Edit > `Push schematic` with nothing selected (a pick is armed), the block clicked, `Cancel`, a resistor clicked and deleted | `hi_descend`, click, `xschem delete` | the resistor gone, and `in hand 65536`: the pick still armed |
| `w10` a wire typed in the Command window while the Descend form waits (by a script), `Cancel`, Delete | click, `xschem wire 0 0 50 0`, `xschem delete` | as the session |

**The writers, by name, and since when** (`git log -S`):

- the live `hi_descend`: `::menu_invoke_logged` (`src/action_registry.tcl`), the wrapper of
  every menu pick: `xschem log_action $cmd` where the pick emitted nothing, did not raise and
  does not begin a gesture. The form given up returns 0 from `hi_descend_dialog_body` and told
  nobody; the busy refusal of `New tab` / `New window` goes through `newwin_busy_refusal` and
  `newwin_press_not_logged`, which tells `menu_action_logged` and `ciw_exec` and not this
  wrapper; `tab_door_run` is not on that road (the door is called by the form's proc). Since
  `0e6cb3cb7` (29 August 2026, issue 0930); the entry is of `69bbe8c0c` (26 June 2026).
  Items S and U of this batch did not change that statement (issue 2342 added the palette's
  and the Help entries' commands to `::menu_pick_begins_gesture`; issue 2327 the settings'
  lines and the pick inside a pick).
- the typed `hi_descend`: the Command window (`ciw_exec`), which writes the typed line where
  nothing told it otherwise.
- **the form's own key writes no line** (`hi_descend_keybind_script`: `by_hand {hi_descend}`,
  no wrapper), so nothing was wrong on that road. In the user's key set the key is `e`
  (`hi_descend_key`; driven by hand below). Shift-E, which opened no form in the look's one
  try, and Ctrl-x (`cadence::descend_into_inst`) were not driven here.
- the live `xschem create_instance`: the command itself, `log_action("xschem
  create_instance")` in the `create_instance` branch of the dispatcher (`src/scheduler.c`),
  before the form comes up and whatever comes of it; the lcv argument was never in the line.
  Since `663daf0bb` (20 June 2026, the commit that made the command).

## What is built

The whole code change is `O/p9/part3_code.diff` (three files; 95 lines of diff).

1. **`hi_descend_dialog` (`src/xschem.tcl`)**, after the form's body has answered:

   ```tcl
   if {[string is false -strict $res] && ![catch {xschem log_action -emitted} e_] && !$e_} {
     catch {door_press_declined hi_descend}
   }
   ```

   `door_press_declined` is the tree's helper for a door that did nothing: the menu's entry
   (wrapper `menu_invoke_logged`, own command `hi_descend`) gets `# declined: hi_descend`, a
   line typed in the Command window its comment, a press with no wrapper (the key, the click
   of the pick) nothing. The test of `-emitted` keeps what a refusal wrote itself as the only
   line (`# declined: xschem descend`, the door's own comment of a tab taken down again).
2. **`hi_descend` (`src/xschem.tcl`)**, where the window is busy with two commands and the
   command returns with no form:

   ```tcl
   if {![llength $args]} { catch {door_press_declined hi_descend} }
   ```
3. **The `create_instance` branch of the dispatcher (`src/scheduler.c`)**:
   `log_action("# form opened: xschem create_instance");` in the place of
   `log_action("xschem create_instance");`, with the comment that says why; the branch's
   header comment says "It leaves a comment in the session log" where it said "Logs itself so
   the launch is replayable".
4. Two comments that described the live line were brought up to date: the block over
   `put_down_selects()` (`src/scheduler.c`) and the block of `start_let_go_scope()`'s rule
   (`src/save.c`), one sentence each. No code there.
5. The suite `tests/headless/test_form_given_up_is_no_live_line_2329.tcl`, registered in
   `dcases` before `test_no_untitled_litter`; the issue file; three rows of other suites
   turned (below); three sentences of `doc/claude/specs/cadence_create_instance.md` that said
   the launch is a replayable line.

## Rows, and how each was seen red

`O/p9/red_disp.out` (00:36, the copy as it stood, nothing changed): `16 FAILED (3 passed)`:
`D1` to `D10`, `D12`, `I1` to `I5`. In that run the guards `D8` and `D12` were red only by a
constant of mine in the expected end (the fixture's device names, `devices/res.sym` for
`devices/res`); their log lines were the ones they have now (`today_why.txt`). The red of the
others is the lines of the table above.

`O/p9/red_disp3.out` (00:42, the cure of `hi_descend_dialog` in, the line of the window busy
with two commands switched off, the engine not built yet): `8 FAILED (14 passed)`: `D14`
(`hi_descend` live), `I1` to `I7` (the live `xschem create_instance`; `I2`, `I4` the form up;
`I7` `a symbol is on the pointer 1, forms {.ciform}, devices 6`). `D1` to `D13` and `Z` green.

`O/p9/after_disp.out` (00:42:55, all in, built): `ALL PASS (22 checks)`.

Two rows were written after the cure and were never seen red: `D15` (the form given up,
Delete, the key `u`; that log given again) and `I8` (a symbol put down, Escape, the key `u`;
given again), the "one key further on" of the common rules. With them the suite has 24
checks.

## Rows of other suites turned (they quoted the live line)

`/usr/bin/grep -rn create_instance tests/` before the change; three places quoted the line as
a line of the log:

- `AL11` of `tests/headless/test_action_log_libmgr.tcl` ("launch logs replayable `xschem
  create_instance`"): now the comment, and no live line. This suite is not registered
  (`full_audit.sh` runs it with its own start line); run by hand (below): `ALL PASS`, 13
  `ok:` lines.
- the `create_instance` line of the list of `tests/headless/test_selflog_grep_guard.tcl`: the
  pattern is the comment's now.
- `L11` of `tests/headless/test_put_down_selects_2303.tcl`: red on the session-log arm after
  the change (`1 FAILED (430 passed)`, `O/p9/runs/test_put_down_selects_2303.logdir.out` of
  00:45), its expected first line is the comment now. Its roads `iform-*` did not move.

No sentence the product says was respelled.

## In the user's form, with a real pointer and real keys

The user's start line, key set and settings, tabs on, the bench of the tree's own library on
a private display (the runner of part 2, `O/p4/hand/run.sh`, throwaway HOME; probe
`O/p9/hand/o3.tcl`; reports `O/p9/hand/o3_*.txt`). Real: every click, key and menu pick. By
script: the reads, and the copy of the session log into my folder before the quit. Each log
then given again in a fresh start by Tools > `Replay action log...` (real clicks, the file's
name typed, Return).

| the road | the session's new lines | given again |
|---|---|---|
| the block clicked, Edit > `Push schematic`, `Cancel`, Delete | click, `# declined: hi_descend`, `xschem delete` | the block gone, 25 devices as the session, no form |
| Shift+B (`Text input` waits, the window's count 1), Edit > `Push schematic`, `Cancel`, `Text input` cancelled, Delete | the same | the same |
| the same, `New tab` then `OK`: the status line says `Close the dialog of the command under way first, or let it end (Descend)`, no tab | the same | the same |
| the same with `New window` | the same | the same |
| the key `e`, `Cancel`, Delete | click, `xschem delete` | |
| the block clicked, the key `i` (the keyboard is in the form's `Library Name` field), Escape, Delete | click, `# form opened: xschem create_instance`, `xschem delete` | the block gone, no form |
| a click on the sheet, the key `i`, the block's own library, cell and `symbol` typed, a click on the sheet, Escape | `# form opened: xschem create_instance`, `xschem instance <lib>/<cell> 1170 -620 0 0 name=x2 selected` | `x2` of that cell at 1170 -620, no form |
| the same up to the symbol on the pointer, the session left there | `# form opened: xschem create_instance` | 26 devices, nothing on the pointer, no form |

Two things of these runs that are not the cure's:

- the copy of the log was taken before the session ended, so the line that lets the
  selection go at the end (`xschem unselect_all 1 start`, written at the next line or at the
  end: issue 2303) is not in the copy of the put-down's road; that replay ends with `x2`
  selected where the session had let it go. The suite reads the log after the session ended
  (`I3`, `I4`: equal ends).
- **after every one of these replays the keyboard is in the Library Manager's list**, and a
  key `w` pressed then starts no wire: finding F1 below.

**A line typed while the Descend form waits** (`O/p9/hand/o3_typed_while.txt`): the form
holds the grab and the keyboard; `xschem wire 800 -100 900 -100` and Return typed with real
keys went to the form, the Return answered its `OK`, and the way down was made (`xschem
descend -inst x1 1 -mode read` in the log); the Command window gained nothing (its field was
not in view at that moment, so no click was made into it).

Not driven by hand: Escape and the window's close button on the Descend form; `hi_descend`
typed in the Command window (rows `D9`, `D10` drive it by the Command window's own field);
the form of `q` answered `OK` after the roads; redo; Windows.

## Other forms that write their opening as a live line

By the same search (a dispatcher branch that logs itself before it brings its form up: one
more, `library_manager`; and the wrapper's line for an entry whose command brings a form up
and writes nothing). Census `O/p9/probe/census.tcl`, results `O/p9/probe/census.txt`: 41
entries of the menu bar, each in a fresh xschem with the block selected, every window that
came closed, the log's new lines read; where a window came and a live line was written, that
line given again in one more fresh xschem.

- **The replay WAITS at the form** (15): Properties > `Edit Header/License text`; Tools >
  `Insert text`, `Insert JPG/PNG/SVG image`; Symbol > `Set symbol width`, `Make symbol from
  schematic`; View > `Set snap value`, `Set grid spacing`, `Set line width`, `Set grid point
  size`; Options > `Crosshair size`; Simulation > `Set netlist Dir`, `Set top level netlist
  name`, `Set netlist / graph / annotation precision`; File > `Merge`; Highlight > `Set
  schematic to compare and compare with`.
- **The replay goes on and LEAVES the window up** (12): Tools > `Library Manager`, `Net
  highlight styles...`, `Calculator`, `Results Display Window`, `Execute TCL command`, `Launch
  ASE-L`; Properties > `View`; Symbol > `Place symbol pin`, `Add Wire Label`; View > `Visible
  layers`; Simulation > `Configure simulators and tools`; File > `Component browser`.
- A comment already, nothing to wait at: Properties > `Edit` (`# xschem edit_prop current —
  Edit Properties form opened (non-replayable)`), File > `Open`, `Save as`, Tools > `Replay
  action log...` (`# declined: ...`), View > `Other...` of the dim amount.
- No window came: Tools > `OP Analyzer`, `Show in Signal Browser` (each says why on a block),
  Symbol > `Place net wire label`, `Place schematic input port` (a thing on the pointer),
  Options > `Half Snap Threshold`.
- Not measured: Tools > `Search` and View > `Change current layer color` (the session stood
  after the window was closed by the script and ended at its `timeout 40`).

Nothing was built for them.

## Choices of my own

1. **The rule of the Descend form.** Asked: the narrow case (`Cancel`; `New tab` / `New
   window` refused in a busy window) writes a comment. Chose: ONE test where the form's body
   has answered ("it answered no and no line was written for the press"), which also covers,
   by the code, a block with no view, another tab in front at `OK`, a full house, `Already
   open` answered Cancel and the refusal for the bench's autosave file: each left the same
   live line. Other: a call at `Cancel` and a second one for the two destinations (two sites
   and a test of the destination). Undo: narrow the test in `hi_descend_dialog`.
2. **A window busy with two commands.** Asked: nothing. Chose: the command's silent return
   there tells the wrapper too (row `D14`, red first), since it is the same entry, the same
   line and the same wait at a replay. Other: leave. Undo: take the line out of `hi_descend`.
3. **The opening of Create Instance is a comment in EVERY case.** Asked: "a form opened and
   closed with nothing picked leaves a comment line". Chose: the command's own line becomes
   the comment whatever comes of the form, the one writer that cures it: any live opening
   makes a replay end with the form up. Other: a comment only where nothing was put down (a
   second writer at the form's close, and a note of what was put down).
4. **The comment's wording**, `# form opened: xschem create_instance`. Other: the wording the
   Edit Properties form has (`# xschem edit_prop current — Edit Properties form opened
   (non-replayable)`); its dash is not ASCII, and this line is a C string.
5. **The suite is registered on the display arm alone** (every row needs the forms); without
   a display it prints its `skip:` lines and `OVERALL: ok (0 checks)`.
6. **No tip-of-the-day question**: no key, entry or sentence changes; the Command window
   shows a comment where it showed the live line.
7. **With `A2329_WHY=<a file>` the suite runs eleven more sessions for their lines alone**
   (no check), the instrument of the table above.
8. **`test_action_log_libmgr` was run by `gated_xschem.sh --pipe -q --logdir <a folder under
   my temp folder>` with `XSCHEM_AL_LOGDIR`**, the one start of mine that is not in the
   prescribed form (`--nolog`): the suite needs its log, and `run_suites.sh` does not give it
   that variable.

## Gaps I know of

- Escape and the window's close button on the Descend form are covered by the code alone
  (they leave the form by the way `Cancel` does); no row presses them.
- The roads of choice 1 beyond the driven ones (no view, another tab in front, a full house,
  `Already open` Cancel, the autosave refusal) have no row.
- `D14` raises the window's count by `xschem set semaphore`, as the suite of issue 2111 does;
  two commands that wait for real were not driven for it.
- The busy rows mark the window by `xschem wait_mark` and call the header's form by its proc;
  the real key (Shift+B) was driven by hand only.
- No replay row for `D7` and `D14` (their logs are line for line `D5`'s).
- A log given again inside a session that is itself logged (what the comment adds to the
  outer log) was not looked at.
- Windows was not driven.

## Findings

### F1 MEDIUM, older, in the user's form (not built; DECIDE): a log of the user's start begins with `xschem library_manager`, and after a replay the keyboard is in the Library Manager

The user's start has the Library Manager up, and its opening is the log's first line, live
(`xschem library_manager`, the `library_manager` branch of the dispatcher). By hand, 8 of 8
replays by the door in a fresh start of a log with that first line: afterwards the keyboard is in the Library Manager's
list (`.libmgr.pw.lib.lb`), the Command window's last line is `window 2 activated: Library
Manager`, and the key `w` starts no wire. The same log with that one line taken out
(`O/p9/hand/o3_nolm_again.txt`): the keyboard is in the sheet and `w` arms the wire. It is
card 563's own symptom ("a key pressed then goes into the form, not to the sheet") through
another form. One writer would cure it (that branch's two `log_action` lines); not built: the
brief lists the other forms and builds nothing for them.

### F2 MEDIUM, older (not built; DECIDE): Edit > `Push schematic` with nothing selected leaves the live `hi_descend`, and a replay ends with the pick armed

With nothing selected the entry arms a pick (`hi_descend_pick_arm`) and answers 1, so the
wrapper writes `hi_descend`. The click that names the block and the form's answer write
nothing. Given again (`w5`, `w6`, before and after this change): the line arms the pick
again, the lines after it run, and the replay ends with the pick armed (`in hand 65536`),
which the session had ended: the next click in that xschem is taken for the pick. The cure
would be the wrapper's rule for a pick that only begins a gesture (`::menu_pick_begins_gesture`,
issue 2045), a second writer: not built.

### F3 LOW to MEDIUM, older (not built; DECIDE): 15 entries at whose form a replay waits, 12 whose window it leaves up

The list above. The ones a replay waits at are the first thing's defect on other entries
(the session went on; the replay does not until somebody answers the form).

### F4 LOW, measured, nothing built (the card says so): a symbol left on the pointer at the session's end

The log holds no line for a symbol taken on the pointer and not put down. A replay ends
with nothing on the pointer; before this change it also ended with the form up, its fields
empty; now with no form. A symbol picked and given up by Escape leaves the same one line.

## What the driver must decide

1. F1: the Library Manager's opening line (`comment` as Create Instance now; `leave`).
2. F2: the pick armed by Edit > `Push schematic` (`gesture`; `leave`).
3. F3: the other forms (`leave`; `waiting-ones`; `all`).
4. Choices 1 and 2: the breadth of the Descend form's rule (as built; `narrow`).
5. Choices 3 and 4: the opening of Create Instance always a comment, and its wording.
6. Choices 5 and 6: the suite on the display arm alone; no tip-of-the-day question.


## The build

`make -C src`, serial, niced, behind the guard (00:42): `src/scheduler.c` and `src/save.c`
compiled, the binary linked, status 0, no warning line (`O/p9/make.out`); `make -q` 0. The
binary of the runs below is that one (`O/p9/batch_head.txt`: 00:42:30).

## The runs on the copy as it stands

Through `tests/headless/run_suites.sh` on a private display, one start at a time, each behind
the guard, niced.

- **This part's suite**, after its last change (01:16 to 01:17; `O/p9/final_disp.out`,
  `final_disp--nogui.out`, `final_disp--logdir.out`): with a display `ALL PASS (24 checks)`,
  with the session log on `ALL PASS (24 checks)`, without a display `ALL PASS (0 checks)` and
  its two `skip:` lines.
- **The family on three arms** (01:05 to 01:11; `O/p9/batch.txt`, `O/p9/runs/`): 33 suites,
  99 runs. The brief's list (the suites of issues 2303, 2313, 2328, 2342, 2344, 2111, 2292
  and the four `test_replay_door*`) and this part's suite: every run PASS (the suite of issue
  2303 with the log on `ALL PASS (431 checks)` after `L11` was turned). The neighbours of the
  changed procs (21 suites: the Descend form's, the instance form's, the way down's, the
  context menu's, the self-log guard): PASS but for three suites that are NOT registered and
  answer the same on the base (`/home/analog/g15l`, clean at `fcc8b7179`, read and run only:
  `O/p9/before_*.out`): `test_altf5_ciw` (with a display PASS; with the log on `FAIL - un-bound
  Alt-F5 no longer raises CIW`, the same on the base; without a display no banner, the same),
  `test_cadence_descend_newwin_ro` (no banner on any arm, the same on the base),
  `test_create_instance` (with a display and with the log on `ALL PASS`; without a display no
  banner, the same). Three suites skip themselves without a display
  (`test_cmdmode_descend_0201`, `test_sod_pick_no_select_0204`, `test_context_menu_log`).
- **Fences** on two arms (01:11 to 01:15; `O/p9/batch_fences.txt`): `test_startup_quiz`,
  `test_home_isolation`, `test_issue_stamp`, `test_registered_banner_1626`,
  `test_suite_watchdog_1403`, `test_no_untitled_litter`: 12 runs PASS.
- `test_action_log_libmgr` (not registered) by its own start line (choice 8): `ALL PASS`
  (`O/p9/al_libmgr.out`).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
- `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15o`: `terminators: 2 (want
  2)`, `hcases: 604 entries`, `dcases: 594 entries` (one more: this suite), both ending at
  `test_no_untitled_litter`, `dups=0`, `stray entries outside the lists: 0`, `quiz:
  complete=1 questions=631`.

The whole regression was not run (not this part's to run).

## About my own runs (part 3)

- Own work 00:24:31 to 01:20 by `date` (about 56 of the 130 minutes); the guard waited 1 s in all.
- **One breach of "one process tree at a time", mine**: from 01:12 to 01:14 four short runs
  on the base copy (`O/p9/before_*.out`) ran beside the fences batch, which was still under
  way: I read the family list's `BATCH-END` line as the end of both lists. The fences that
  ran meanwhile (`test_home_isolation` with a display, `test_issue_stamp`,
  `test_registered_banner_1626`) are PASS; nothing was run again for it.
- Two hand runs ended at their own `timeout 120` (00:54 to 00:58: the first tries of the busy
  roads): the form of a real Shift+B waits inside the key's own handler, and my probe's next
  step stood behind it; the probe now does those steps from inside that wait. Two sessions
  of the census ended at their `timeout 40` (forms whose wait does not end when a script
  closes their window). Each left an `xvfb-run.*` folder or nothing; my temp folder
  (`/home/analog/t15/o`) is empty again (my session logs, the folder of choice 8 and the two
  `xvfb-run.*` folders removed by their literal names).
- No commit, no signal sent, no agent of my own, no permission check refused a step.
  Nothing was started on the user's screen; no schematic of the tree was saved (the hand
  runs answered `No` at the quit's question). `/tmp/Xschem.log*` was read only: the newest
  is `/tmp/Xschem.log` of 17 December 20:36:51, not mine. Autosave files in the copy: 0.
- `git status --short` of the copy: `src/save.c`, `src/scheduler.c`, `src/xschem.tcl`,
  `doc/claude/specs/cadence_create_instance.md`, `tests/run_regression.tcl`, three turned
  suites, and new: the suite, the issue file (and this receipt's part).

## Repair pass after the second reading (18 December): part 3

Rulings 9 to 17 of `/home/analog/gbs15/R15/rulings15_O3.md`, in the brief's order (9, 10, 13,
11, 12, 15, 17, 16, 14). Folder `/home/analog/gbs15/R15/O/p10/`. Before copy:
`/home/analog/g15j` (`fcc8b7179`), run through `XSCHEM=/home/analog/g15j/src/xschem`.

## What is built (repair pass)

**Ruling 9, the keyboard after a replay (cure (b), second form; cure (a) not built).**
`src/xschem.tcl`: `replay_kb_home`, `replay_kb_target`, `replay_kb_give`, `replay_kb_back`,
`replay_kb_back_late`, the list `::replay_kb_late`, and one line in `replay_action_log_run`
(the hand-back hangs on the unset of a local, so no return is missed; not for a run that is
a line of another replay). At the return and at the next idle turn the keyboard goes to the
canvas of the sheet in front (a start from a sheet) or to the window the run was started
from; three late hand-backs within the first second act only when `tk inactive` says that
no key, button or move came since the run's end (where it answers -1 they act). Nothing
when the keyboard is in another program, while a grab stands, or when the window is gone.
Plain `focus`, not `focus -force`.

- `tk inactive`, measured on the private display (`p10/probe/inactive.txt`): at rest it
  grows (1762 to 2762 ms over one second); 25 ms right after a real pointer MOVE, 25 after a
  real button, 26 after a real key; about 725 ms 700 ms later. Without a display there is no
  `tk` and no `focus` command (`inactive_nogui.txt`): the proc answers at its first test.
- Rows `K1` to `K13` of `test_form_given_up_is_no_live_line_2329` (each a fresh xschem; the
  row waits 1300 ms past the run's end, then reads where the keyboard is; a real key by
  `tests/headless/real_keys.py`): `K1` the Library Manager, `K2` `View data`, `K3` `Execute
  TCL command`, `K4` a replay that stops at a line, `K5` a log whose last line opens the
  window, `K6` a form that waits keeps the keyboard, `K7` the typed start (keyboard back in
  the Command window's line), `K8` a replay that is a line of another replay (the inner one
  hands nothing back, the outer one once), `K9` a real click into the Command window's line
  200 ms after the run's end keeps the keyboard there and a real key `a` goes there, `K10`
  the keyboard moved by a script then is brought back, `K11` a grab at the run's end, `K12`
  the window it was started from closed by the log's last line (nothing done, no timer left,
  nothing raised), `K13` the keyboard in another program (a `wish` of its own). Every row
  also shows: no timer of the hand-back is left, the session log grew by 0 bytes after the
  run's end.
- Red first: with the hand-back switched off in the child (`A2329_NOKB=1`, `k_red_nokb.out`):
  `K1` `K2` `K3` `K4` `K5` `K7` `K9` `K10` red (keyboard in `.libmgr.pw.lib.lb`, `.view2`,
  `.tclcmd`; the real key `w` reached the sheet 0). With the designer's test switched off
  (`A2329_NOIDLE=1`, `red_noidle_nopickline.out`): `K9` red (keyboard back in `.drw`, the key
  `a` not in the Command window). On Before (`red_before2.out`): `K1` to `K5`, `K7` to `K10`
  red. `K6` `K11` `K12` `K13` are guards (green on Before too; `K6` was red in the first
  of these runs by a slip of the row's own reading, put right before the next run).
- `Simulation Configuration`: ANOTHER KIND, a written Limit. By hand's means with no replay,
  on Before and on this code (`p10/probe/simconf_before.txt`, `simconf_after.txt`): the form
  opened by its own command, a real click on the sheet (keyboard `.drw`), the real key `w`:
  nothing in hand; the form closed: `w` starts its command. The form marks its window busy
  while it is up (`simconf`, issue 1963).
- In the user's form (`p10/hand/kb_*.txt`: the user's start line and key set, tabs on, the
  Library Manager up, the real menu Tools > `Replay action log...`, the file typed with real
  keys): a log of `xschem library_manager` and a wire, at 1920x1080 and 1366x768: the
  keyboard is in `.drw`, the real key `w` starts its command (`ui_state` 0 to 65536). A log
  that opens `View data`, both sizes: the same, `View data` up. A real click 200 ms after the
  door's notice (1920x1080; it landed in the Library Manager's view list, which covered the
  Command window's line there): the keyboard stays in the Library Manager, the key `a` did
  not reach the Command window's line.
- The Command window after the hand-back shows the tree's own notice `window 3 activated:
  <sheet>` after `window 2 activated: Library Manager` (measured, `simconf_after.txt`): it is
  the notice of any change of the active window; the hand-back says nothing of its own. See F1.
- No tip-of-the-day question (my judgement: nobody looks this up).

**Ruling 10, the pick of Edit > `Push schematic`.** The one line in
`::menu_pick_begins_gesture` (`src/action_registry.tcl`) with its comment. Rows `P1` to `P6`:
`P1` armed, the block clicked, `Cancel`, a resistor clicked, Delete; `P2` armed, the block
clicked, `OK`, a wire; `P3` armed, Escape, a click, Delete; `P4` a wire selected (the pick is
armed too; Delete takes the wire; Escape); `P5` the Limit as it is (a session that ends
armed: the log given again ends with nothing in hand); `P6` a guard (the block selected,
`OK`, a wire: the lines of before). `c1` and `okcur` of the table are `D1`/`D2` and
`D11`/`P6`. Red before the line (`red_noidle_nopickline.out`) and on Before: `P1` to `P5`
(the live `hi_descend` in the log; `P1` `P3` `P4` given again ended otherwise than the
session). Measured too: the action table, which the palette reads, has NO row for this
command; the toolbar's `Push schematic` runs `xschem descend -fallback`
(`p10/probe/palette.txt`). NOT driven: a block whose chosen view is an ASE state view (F2).

**Ruling 13, six roads as rows.** `D16` a full house, `D17` the autosave file that cannot be
written (with `New tab`), `D18` Escape, `D19` the form's window closed, `D20` `hi_descend ;
xschem wire 0 300 100 300` typed, `D21` `xschem wire 0 300 100 300 ; hi_descend` typed; each
with Delete after it and its log given again. Red on Before (`red_before2.out`): all six (the
live `hi_descend`, or the typed line whole; given again the replay stood at `.hi_descend`).

**Rulings 11, 12, 16, 14 (papers).** `doc/claude/specs/cadence_create_instance.md` section
3.3, first point, turned (no row of `tests/` greps it). Issue 2329: the first Limit names
only roads that are roads; `nothing selected` widened to a selection with no instance in it;
Limits for the typed line with an argument in a window busy twice, for the session that ends
with the pick armed, and the seventeen entries with the two named and `input_line`'s share.

**Ruling 15, issue 2350.** Read first: issue 1961's file whole; the open issues that name
`already_open_by_hand` or `hand_mark_push` (1961 and 1994, no other); `owed.sh show` (rule
1961 waits; its five Open points are the box's first sentence, every time or only with
edits, a read-only block, the File menu's `Alt+E`, script text). Nothing there says the
menu's road is meant to ask nothing or keeps that question. Built: `hi_descend_pressed_in_menu`
and one test in `hi_descend` (`src/xschem.tcl`): a press of the bare command that came
through the wrapper of a menu pick as the entry's whole command runs the form under
`by_hand`. The entry's `-command` is not touched (choice 3). Issue file
`doc/claude/issues/2350-edit-push-schematic-asks-already-open-as-the-forms-key-does.md`
(stamp `tree=fcc8b7179`), suite `test_push_schematic_menu_asks_already_open_2350` (`M1` to
`M10` and `Z`), registered in `dcases` before `test_no_untitled_litter`. Red before the
change (`m_red.out`): `M1` `M3` `M5` `M6` `M7` (the box asked 0 times, the block opened).
`NUMBERING.md` not edited.

**Ruling 17 (card 851), measured, one test built.** A sheet with no device (the file of a
new cell's schematic) in a tab: the engine answers `symbol` where `tab_context_menu` asks
what the tab holds, so the menu offered `Open schematic` with the tab's OWN file, in a
library with folders and in one folder, with and without a symbol (`l5_first.out`): the
pick only brought that tab in front. One test in `tab_context_menu`: a tab whose file is a
`.sch` is a schematic. Rows `L5` (red first) and `L6` (the pick makes the symbol's tab) in
`test_tab_menu_save_names_its_tab_2344`; a paragraph and the rows in issue 2346's file (its
stamp renewed to `fcc8b7179`).

## Cards

- 842 (the pick): built as `gesture`; Limit: a session that ENDS armed is given again with
  nothing in hand (row `P5`). Issue 2329, Open 3 (now CONFIRM).
- 841 (other forms): seventeen entries at whose form a replay waits; Tools > `Search` and
  View > `Change current layer color` named; `input_line` one proc behind eight, one writer
  cures seven. Nothing built.
- The keyboard after a replay: issue 2329, point 4, Open 8 (as built; `presses-only`;
  `no-late`; `nothing`). A LOOK card at the landing: the user's Windows X server was not driven.
- `Simulation Configuration`: a written Limit of issue 2329 (so by hand too).
- Issue 2350: Open 1 to 3. Issue 2346: the new paragraph (card 851).
- The typed `hi_descend view=schematic` in a window busy twice: a written Limit.

## Choices of my own (repair pass)

1. Plain `focus`, never `-force`: nothing is taken from another program.
2. The late hand-backs follow `tk inactive` as ruled, which a pointer MOVE resets too (F3).
3. Ruling 15's mark is taken inside the command, where its press came through the menu's
   wrapper; the entry's text stays `hi_descend`, because the wrapper writes and compares it
   (written at the entry it would have changed the comment and the pick's rule).
4. Ruling 17's test is by the file's extension.
5. `tests/headless/real_keys.py` (shared) gained two items, `m:<x>,<y>` and `b:<n>`.
6. Instruments in the 2329 suite's child (`A2329_NOKB`, `A2329_NOIDLE`), for the reds.
7. Issue 2329 `open=8`; issue 2346 restamped; no tip-of-the-day question for 9, 15, 17.

## Gaps I know of (repair pass)

- An ASE state view chosen in the form: not driven (F2).
- A pointer move alone after the run's end: by the rule and the measured `tk inactive`, not
  driven as a whole.
- The hand look's real click landed in the Library Manager, not in the Command window's
  line (row `K9` has the Command window's line).
- Issue 2350 is driven by script only (the real box in `M7`); not by a real pointer in the
  user's form. The user's Windows X server: nothing driven.
- The click road of the hand looks at 1920x1080 only.

## Findings (repair pass)

### F1 LOW (DECIDE): the Command window shows `window N activated: <sheet>` after the hand-back
The tree's own notice of a change of the active window; true (the keys go to the sheet
again). Left as it is. To hide it the hand-back would have to switch that notice off.

### F2 LOW, by the code, not driven: the entry, an ASE state view chosen, `OK`
`hi_descend_do` routes it to `ase::open_state`, which writes no line. Before the pick's
cure the wrapper wrote the live `hi_descend` (a replay brought the form up and waited); now
no line. A written Limit of issue 2329.

### F3 MEDIUM (DECIDE): a pointer that MOVES in the first second keeps the late hand-backs off
As ruled (`no input of the designer`), and `tk inactive` cannot tell a move from a press.
It touches only the windows the window manager gives the keyboard to late (`View data`,
`Execute TCL command`); the Library Manager's case is cured at the run's end and the next
idle turn. Option `presses-only` of issue 2329's Open 8 would note presses in xschem's own
windows instead.

### F4 LOW, about my own rows, ONE observation not explained: a wire nobody typed, in one run
See "About my own runs (repair pass)".

## What the driver must decide (repair pass)

- F3 MEDIUM: the late hand-backs stand down for a pointer MOVE too (as ruled; `presses-only`
  is the other cut, issue 2329 Open 8).
- F1 LOW: the Command window's own notice `window N activated: <sheet>` follows the hand-back.
- F2 LOW: the entry with an ASE state view chosen now leaves no line; not driven.
- Ruling 15's mark sits in the command, not in the entry's `-command` (choice 3; issue 2350
  Open 2).
- F4: one observation of my rows that I could not explain or repeat (below): leave, or have
  the three rows read again under the whole regression.
- Ruling 17 was one test, so it is built (issue 2346's paragraph); say if it should have
  been a Limit only.

## The build (repair pass)

No C file changed in this pass (`src/xschem.tcl`, `src/action_registry.tcl` only); `make -C
src -q` answers 0; the binary is the one of part 3 (00:42:30).

## The runs on the copy as it stands (repair pass)

- `test_form_given_up_is_no_live_line_2329` (`p10/final_arms.txt`, after the last edit of the
  suite): display `ALL PASS (49 checks)`, `--nogui` `ALL PASS (0 checks)` with two `skip:`
  lines, `--logdir` `ALL PASS (49 checks)`, the display once more `ALL PASS (49 checks)`. On
  Before: `39 FAILED (10 passed)` (`red_before2.out`).
- `test_push_schematic_menu_asks_already_open_2350`: display 11, `--nogui` 0 (skips), `--logdir`
  11. `test_tab_menu_save_names_its_tab_2344`: display 30, `--nogui` 0, `--logdir` 30.
- The family of part 3 with the eight replay-door suites and issue 1961's, 37 suites on three
  arms (`p10/batch.txt`, 04:23:00 to 04:32:07): 102 PASS; the nine others are the nine of
  part 3's list and answer the same on the base: `test_altf5_ciw` (`--nogui` no banner,
  `--logdir` FAIL), `test_cadence_descend_newwin_ro` (no banner on any arm),
  `test_create_instance` (`--nogui` no banner), all three unregistered; `--nogui` self-skips
  of `test_cmdmode_descend_0201`, `test_sod_pick_no_select_0204`, `test_context_menu_log`.
  The eight replay-door suites: `test_replay_door_1619` 65/63/65,
  `..._asks_once_over_unsaved_work_2240` 44/7/54, `..._says_chooser_error_2230` 6/1/6,
  `..._writes_its_file_2294` 40/0/40, `test_replayed_quit_box_takes_keyboard_2227` 16/0/16,
  `test_libmgr_raise_1738` 24/4/24, `test_tab_line_that_makes_none_stops_replay_2252`
  38/12/38 (display/`--nogui`/`--logdir`), and this part's suite.
  `test_block_beside_bench_question_1961` 17/3/17.
- The six suites that use `tests/headless/real_keys.py`, display arm (`batch_keys.txt`): PASS
  (33, 47, 7, 42, 57, 139 checks).
- Fences, `--nogui` and display (`batch_fences.txt`): `test_startup_quiz` 828/913,
  `test_home_isolation` 123/123, `test_issue_stamp` 102/102, `test_registered_banner_1626`
  10/10, `test_suite_watchdog_1403` 40/40, `test_no_untitled_litter` 30/31. No question of
  the bank was changed.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `check_lists.tcl`: terminators 2, `hcases` 604, `dcases` 595 (one more: the suite of issue
  2350), no dups, no strays, quiz complete, 631 questions.

The whole regression was not run (not this pass's to run).

## About my own runs (repair pass)

- Own work 03:43:31 to 04:44 by `date` (about 61 of the 110 minutes); the guard waited 0 s
  at every start.
- **One observation I could not explain or repeat (F4).** In ONE run of the 2329 suite
  (`p10/red_noidle_nopickline.out`, 04:00 to 04:02) the rows `D20` and `D21` read `xschem get
  wires` as 2 after one wire typed in the Command window, and `P4` read 1 after the Delete
  had taken the typed wire. It was the run in which the child of `D18` stood at the form
  until its `timeout 60` (my row's key did not reach the form; cured in the row). In the
  nine later runs that reached those rows (display, `--logdir` and Before) each shows one
  wire, by its place. Two probes of a typed wire, with and without a log, give one wire. My
  guess (the bench's autosave file written into the fixture once `D17` had removed the
  folder) was NOT confirmed by a probe (`p10/probe/autosave.txt`: no such file is written).
  Row `D17` now switches autosave off before it removes the folder and row `Z` also looks
  for `*~.sch` in the fixture: a precaution, not a cure of a known cause.
- One probe ended at its own `timeout 120` (before 03:50: `p10/probe/inactive.tcl`, after
  its figures were written). Row `D18`'s child ended at its `timeout 60` once (above).
- **A permission check refused one command** (about 04:09): a background start that began with
  `rm -f` of a marker file named through a shell variable. I dropped the removal (the file
  did not exist) and started the runs without it; nothing was worked round.
- The simulator behind `~/.local/bin/ngspice`: sha256 begins `ef172526b47403e3` at my first
  read (04:13:23), at the batch's start (04:23:00) and at its end (04:38:49). No run of mine
  was alive across 04:12:56 to 04:12:57 (the runs before ended 04:11:35, the next began
  04:13:17).
- No commit, no signal sent, no agent of my own. Nothing was started on the user's screen;
  no schematic of the tree was saved. `/tmp/Xschem.log*` was read only (the newest is
  `/tmp/Xschem.log` of 17 December 20:36:51, not mine). Autosave files in the copy: 0. My
  temp folder is empty again (five session logs of the hand looks, two probe folders and one
  `xvfb-run.*` folder removed by their literal names).
- `git status --short` of the copy: 18 lines: part 3's eleven, and of this pass
  `src/action_registry.tcl`, `tests/headless/real_keys.py`,
  `tests/headless/test_tab_menu_save_names_its_tab_2344.tcl`, issue 2346's file,
  `doc/claude/TEST_LESSONS.md`, and new: issue 2350's file and its suite. The code's diff of
  both passes: `/home/analog/gbs15/R15/O/p10/code.diff`.

## Second repair pass (18 December): part 3

Rulings 24 to 29 of `/home/analog/gbs15/R15/rulings15_O3.md`, in the brief's order (24, 26, 25,
29, 27, 28). Folder `/home/analog/gbs15/R15/O/p11/`. Before copy `/home/analog/g15j`. The
pass's whole change of `src/xschem.tcl` against the snapshot of the first pass:
`p11/pass_xschem.diff` (no other source file changed; no C).

## What is built (second repair pass)

**Ruling 24 (a tab other than the first in front).** The one condition in `replay_kb_target`:
where the sheet in front has no window of its own, the canvas the run was started from. Rows
`K14` (a second tab in front, the Library Manager), `K15` (the same, `View data`), `K16` (a
log that makes the tab itself), and two guards `K17` (a log that ends in a window of its
own: the keyboard goes to THAT window's sheet) and `K18` (tabs off, a second window in
front: its own canvas). Red on the copy as it stood (`p11/red1.out`): `K14` `K15` `K16`
(keyboard in `.libmgr.pw.lib.lb` / `.view2`, the real key `w` reached the sheet 0). In the
user's form by the real menu and real keys, a second tab in front, at 1920x1080 and
1366x768 (`p11/hand/q_tab2.txt`, `q_tab2s.txt`): the keyboard is in `.drw`, `w` starts its
command in the sheet in front.

**Ruling 26 (the one that guards data).** `replay_action_log_run` notes when the file's lines
begin to run (`::replay_kb_began`, beside the mark of issue 2294; see F1 below for why not at
the proc's entry); `replay_kb_back` asks `tk inactive` once at the end: where it can say and the designer's
last input came later than `::replay_kb_grace` (250 ms) after that begin, nothing at all is
handed back. Row `K19` (the steps of C-3: a replay that blocks a second and a half, a real
click into another program and a real key there during it, one more real key after its
end): the keyboard stays in the Library Manager's list, the other program got its key, the
setting the key `y` switches on a sheet is as it was, the log grew by 0 bytes. Red on the
copy as it stood: the keyboard handed on to `.drw`, the setting switched, the log 28 bytes
longer.
- The quarter, measured in the user's form (`p11/hand/q_*.txt`; a short log that opens `View
  data`, the run takes 5 to 6 ms): the chooser's Return held 90 ms: the release comes 129 ms
  after the run's begin; held 200 ms: 237 ms; a real click on the chooser's `Open`: the last
  input is 930 ms BEFORE the begin; a real double click on the file (second press held 120
  ms): the last input read is the press, 3 ms before the begin; the typed start, Return held
  90 ms: 130 ms. All five are cured for a short log (keyboard in `.drw`, or in the Command
  window's line for the typed start; `w` starts its command).
- A LONG log (`q_longmove.txt`: the run takes 1512 ms; Return held 60 ms; the pointer MOVED
  over the sheet 0.98 s into the run, no click, no key): nothing is handed back; the
  keyboard is in `View data`, where the window took it, and `w` starts nothing: as before
  the item. A written Limit of issue 2329, with the key held longer than the quarter.

**Ruling 25.** `::replay_kb_late` is `{40 150 400 900}`; each late one asks against the run's
END, as built. Of the five looks: `k2d_real_view` and `k2d_typed_view90` race the window
manager against 40 ms, so they are looks in the user's form (`q_ret90`, `q_typed90`: cured),
not rows; `k2d_c100_view` is row `K9` (the Library Manager's log, the click at 200 ms);
`k2d_other100_view` has no row of its own (row `K19` holds a real click into another program
and row `K13` the keyboard there at the start); `k2d_m50_view` races by its nature: none.

**Ruling 29 (issue 2346).** Measured first (`p11/l_red.out` on the copy as it stood,
`l_before.out` on Before; a library with view folders): a new cell's empty schematic, no
symbol: Before `Open schematic` with the tab's own file, on the copy an empty tab
`<cell>/schematic/<cell>.sym` and its live line; a schematic with a device, no symbol: that
empty tab on both; a symbol with no schematic: an empty tab `<cell>/symbol/<cell>.sch` on
both; in one folder: the empty sheet beside the tab's own file. The tree's door, pressed
(`p11/newview.txt`): the Library Manager's menu of a cell (right click) holds `New view…`;
it brings the window `New view in <cell>` with the kinds `schematic symbol verilog veriloga
text ngspice_state1`. Built: `tab_other_view_not_there`, `tab_other_view_say` and one arm in
`tab_ctx_cmd`: in a library with view folders, where the other view's file is not there,
nothing is opened; `xschem::short_say` says the short form in the status line and the whole
sentence is in the Command window; the log gets `# declined: xschem new_schematic create 1
<file>`. In one folder as it was. Rows `L7` `L8` `L9` (red first) and the guard `L10` in
`test_tab_menu_save_names_its_tab_2344`; issue 2346's file: the paragraph, Open 1 turned
(options `folder`, `as-it-was`).

**Ruling 27 (the rows).** Row `K9` types the real key `,` (no command on a sheet). Every `K`
child that presses real keys or can get one loads a bench of its own (`ownbench`; `K8`'s
pair does not: its session's log is the thing given again). Row `Z` compares the fixture's
files with what the suite wrote (`fxfiles`). The mutant "the canvas the run was started
from, always" is seen by `K17` (`p11/mut_home.out`); "`focus -force`" by `K1` to `K5`,
through an execution trace on `focus` inside the hand-back (`mut_force.out`: `asked with
-force` not 0). Both were put into my copy for one run each and taken out (`cmp` with the
kept file).

**Ruling 28 (papers).** Issue 2329: item 4 true for tabs, with the first late hand-back and
the rule of ruling 26; the Limit of `tk inactive` answering -1 says what that does; the box
`Already open` answered `Cancel` is with the roads of the comment; the state view "driven by
hand"; a new Limit for a long replay. Issue 2350: driven by hand; a line typed in the
Command window IS asked, before and now. `doc/claude/TEST_LESSONS.md`: the two figures
dropped; the lesson on the autosave file replaced by what the closing read found (a child's
real key that lands on a sheet can save the fixture). No row of `tests/` greps a respelled
sentence (`/usr/bin/grep -rn` for `New view`, `has no symbol view yet`: only the new rows).

## Cards

- The keyboard after a replay (issue 2329, point 4, Open 8): now also on a tab other than
  the first; a first late hand-back before a held key is let go; nothing handed back when
  the designer was at work during the run. Limits: a pointer that moves in the first second
  (ruling 18), a long replay with any input during it, a key held longer than a quarter of a
  second at the start of a long replay, `tk inactive` answering -1. LOOK at the landing: the
  user's Windows X server.
- Issue 2346, Open 1: built for a library with view folders (nothing opened, the Library
  Manager's `New view…` named); the undo is `folder` or `as-it-was`.
- The second wire of the first pass's F4: explained by the closing read (row `K9`'s real key
  `a`, with the instrument that lets the late hand-backs rob it, saved the fixture's bench);
  cured in the rows by ruling 27.

## Gaps I know of (second repair pass)

- `k2d_other100_view` has no row of its own.
- The folder test of ruling 29 knows the two names `schematic` and `symbol` only (a Limit in
  issue 2346's file).
- Not driven: the user's Windows X server; ruling 29 by a real pointer in the user's form
  (rows put the menu up by the proc a right click runs and press the entry's own button).

## Findings (second repair pass)

### F1 MEDIUM, made and cured inside this pass: the door's own question counted as work elsewhere
My first cut of ruling 26 noted the begin at the entry of `replay_action_log_run`. A replay
given by hand over unsaved work asks its own question there (issue 2240), and the
designer's answer comes later than a quarter of a second: nothing was handed back (row
`K20`, red: `p11/red2.out`, keyboard in `.libmgr.pw.lib.lb`). The begin is now noted where
the file's lines begin to run. In the user's form (`p11/hand/q2_unsaved.txt`): the question
answered by a real click on `Yes` 1.8 s later, the keyboard back in `.drw`, `w` starts its
command. I stopped my own background batch (TaskStop, 06:40) to put this in before the runs.

### F2 LOW (as ruled, for the card): a quit line's question inside the log, and a key held long
A log whose quit line asks (issue 2169) is answered during the run: nothing is handed back
then. Not driven. A key that starts a LONG replay and is held longer than the quarter: the
same (a Limit of issue 2329).

## What the driver must decide (second repair pass)

- F1: the begin of ruling 26 is noted where the file's lines begin to run, not at the entry
  of the runner (else the door's own question over unsaved work switched the cure off).
- F2: a quit line's question inside the log counts as work during the run (by the code).
- Ruling 29's sentence names the Library Manager's `New view…` for both kinds; the Symbol
  menu's `Make symbol from schematic` is the other door for a symbol and is not named.
- Ruling 29's folder test knows the two names `schematic` and `symbol` only.
- `k2d_other100_view` has no row of its own; say if one is wanted.

## The runs on the copy as it stands (second repair pass)

- `test_form_given_up_is_no_live_line_2329` after its last edit (`p11/final_arms.txt`): display
  `ALL PASS (56 checks)`, `--nogui` `ALL PASS (0 checks)` with two `skip:` lines, `--logdir`
  `ALL PASS (56 checks)`.
- `p11/batch.txt` (06:45 to 06:51:23, three arms, display/`--nogui`/`--logdir`):
  `test_push_schematic_menu_asks_already_open_2350` 11/0/11;
  `test_tab_menu_save_names_its_tab_2344` 34/0/34; the replay-door suites
  `test_replay_door_1619` 65/63/65, `..._asks_once_over_unsaved_work_2240` 44/7/54,
  `..._says_chooser_error_2230` 6/1/6, `..._writes_its_file_2294` 40/0/40,
  `test_replayed_quit_box_takes_keyboard_2227` 16/0/16, `test_libmgr_raise_1738` 24/4/24,
  `test_tab_line_that_makes_none_stops_replay_2252` 38/12/38: 30 runs, 30 PASS.
- The six suites that use `tests/headless/real_keys.py`, display arm (`batch_keys.txt`): PASS
  (33, 47, 7, 42, 57, 139 checks). `test_startup_quiz` 828/913 and `test_issue_stamp`
  102/102 (`--nogui`/display): PASS.
- On Before: `test_tab_menu_save_names_its_tab_2344` `6 FAILED (28 passed)` (`l_before.out`).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`:
  terminators 2, `hcases` 604, `dcases` 595, no dups, no strays, quiz complete.
- `make -C src -q` answers 0 (no C changed).

The whole regression was not run (not this pass's to run).

## About my own runs (second repair pass)

- Own work 06:23:03 to 06:58 by `date` (about 35 of the 75 minutes); the guard waited 0 s at
  every start.
- I stopped ONE background task of my own with TaskStop (06:40, the first start of this
  pass's batch, three runs in) to put the cure of F1 in before the runs; I looked at the
  process list afterwards (read only): nothing of mine was left. The batch was started again
  whole at 06:45.
- Two mutants were put into `src/xschem.tcl` of my copy for one run of the suite each and
  taken out again (`cmp` with the kept file: the same).
- No commit, no signal sent, no agent of my own, no permission check refused a step.
  Nothing was started on the user's screen; no schematic of the tree was saved.
  `/tmp/Xschem.log*` was read only (the newest is `/tmp/Xschem.log` of 17 December 20:36:51,
  not mine). Autosave files in the copy: 0. My temp folder is empty again (ten session logs
  of the hand looks and two folders of the stopped batch removed by their literal names).
- `git status --short` of the copy: 18 lines, the same files as after the first pass. The
  code's diff of all passes: `/home/analog/gbs15/R15/O/p11/code.diff`; this pass's change of
  `src/xschem.tcl` alone: `p11/pass_xschem.diff`.

## Last small pass (18 December): part 3

The driver's rulings 34 to 37 after the brief closing read of the second repair pass
(`/home/analog/gbs15/driver/verify15_Oc2.md`: its M-1, the question answered under its
point 4, its S-1 to S-3). Folder `/home/analog/gbs15/R15/O/p12/`; the state before this pass
is `/home/analog/gbs15/R15/snap_O11/`. No C changed; nothing committed.

## What is built (last small pass)

### Ruling 35 (M-1): the door's question in its own box, answered by a real click
- **The row first.** `K21` of `test_form_given_up_is_no_live_line_2329`: a wire typed (unsaved
  work), the keyboard in the sheet, Tools > `Replay action log...` picked from the menu (the
  chooser answered by a stand-in with the file), the door's REAL box `Replay action log`. A
  timer finds `Yes` a second and a half later and starts `tests/headless/real_keys.py` in
  the background (a wait of half a second, the move, the click), so that the click comes
  about two seconds after the box, while the box waits, as a hand's does. Then the wait
  past the last late hand-back and a real key `w` with no click before it.
- **Red on the copy as it stood** (`p12/red3.out`: `1 FAILED (56 passed)`; the child's report
  in `p12/why2.txt`): at the run's end the editor says the keyboard is in `{}`; past the last
  late hand-back it is in `.libmgr.pw.lib.lb`, hand-backs that moved it 0, the key `w`
  reached the sheet 0. As the reader measured by hand.
- **The suite's helper `rk` cannot be the hand here, the suite's own background start can.** A
  first form of the row sent the click through `rk` (which ends in `update`) and was GREEN on
  the copy as it stood (`p12/red1.out`, 57 checks; `p12/why1.txt`: the editor said `.drw` at
  the run's end): that `update` read the window manager's return of the keyboard, which a
  session reads only after the run. The row now reports what the editor says at the run's
  end and expects `{}` there, so a run that does not make the hand's state is red, not
  green for another reason. A lesson of it is in `doc/claude/TEST_LESSONS.md`.
- **The cure**: the half `|| [focus] eq {}` is out of the first test of `replay_kb_back`.
  `replay_kb_give` still does nothing while the editor cannot say where the keyboard is; the
  late hand-backs are armed and each looks again at its own time. The comment block above
  says so.
- **Green** (`p12/green1.out`: `ALL PASS (57 checks)`; `p12/why3.txt`): the editor says `{}` at
  the run's end, the keyboard is in `.drw` past the last late hand-back, moved once, the key
  `w` reached the sheet 1.
- The mutant that forces the keyboard (`focus -force` in `replay_kb_give`), one run on the
  display arm, taken out again (`cmp` with the kept file: the same): `5 FAILED (52 passed)`,
  rows `K1` `K2` `K3` `K5` `K4` (`p12/mut_force.out`). Row `K19` (the designer at work in
  another program) is green in every run of this pass.

### Ruling 36 (S-3, S-2)
- Row `K20`'s sentence says what it drives: the door's question answered by a stand-in (no
  box is made), an input that came before the file's lines began to run. The suite's header
  the same.
- The row that sees the half ruling 35 takes out is `K21`: red with the half in (the copy
  as it stood, above), green with it out.
- Issue 2329: the sentence on the door's question now says that its answer is not counted
  as work during the run, and a paragraph of its own says what a click on `Yes` in the box
  left (the Library Manager kept the keyboard) and what it is now, with its row. "Nothing
  is done when the keyboard is in another program" became "while the editor cannot say
  where the keyboard is". The row list: `K20` as it drives, `K21` new.

### Ruling 34: `Open symbol` names the Symbol menu's entry first
- The labels are the menu's own (`$topwin.menubar.sym add command -label "Make symbol from
  schematic"` in `src/xschem.tcl`; `$w.mcell add command -label "New view…"` in
  `src/library_manager.tcl`).
- `tab_other_view_say`, the symbol case: whole `Open symbol: the cell <cell> has no symbol
  view yet, so nothing was opened. Make one with Symbol > `Make symbol from schematic` (with
  this cell's schematic in front), or in the Library Manager: right-click the cell, then
  `New view…`.`; short `No symbol view of <cell> yet (Symbol > Make symbol from schematic)`.
  The schematic case is as built.
- **"with this cell's schematic in front" is mine**: the menu's entry runs
  `make_symbol_dialog [xschem get schname]`, the sheet in front, and the tab's menu can be
  put up for a tab that is not in front (the rows do exactly that). Without those words a
  designer who follows the sentence makes a symbol of another cell.
- Rows `L7` `L8` turned and **red first** on the copy as it stood (`p12/l_red.out`: `2 FAILED
  (32 passed)`), `L9` (the schematic case: the Library Manager alone) and `L10` (guard) green
  there; after the change `ALL PASS (34 checks)` (`p12/l_green.out`). Each row now says
  which door the Command window names first and which the status line names.
- Issue 2346's file: the two sentences as they are worded now, what the reader measured of
  the Symbol menu's entry in a library with view folders, what was not driven (that entry
  on a new cell's still empty schematic), Open 1, the rows.
- No tip names either door (`/usr/bin/grep` of `src/startup_quiz_bank.tcl` for the two
  labels and for the tab menu's two entries: nothing), so none was changed.
- `/usr/bin/grep -rn` of `tests/` and `src/` for the respelled words: only the suite's rows
  and the proc.

### Ruling 37 (S-1)
- One Limit in issue 2346's file: the short sentence is cut where the window is narrow; the
  whole sentence is in the Command window. The figures in it are the reader's, taken with
  the older, shorter wording, and the Limit says so; the new short sentence for a symbol is
  nine characters longer and was not measured in pixels.

## Cards

- The keyboard after a replay (issue 2329, point 4, Open 8): on a tab other than the first;
  a first late hand-back before a held key is let go; nothing handed back when the designer
  was at work during the run; **and now after the door's own question over unsaved work
  answered by a click in its box** (row `K21`). Limits: a pointer that moves in the first
  second (ruling 18), a long replay with any input during it, a key held longer than a
  quarter of a second at the start of a long replay, a log whose own quit line asks its
  question, `tk inactive` answering -1. LOOK at the landing: the user's Windows X server.
- Issue 2346, Open 1: built for a library with view folders (nothing opened; for a symbol
  the Symbol menu's `Make symbol from schematic` named first and the Library Manager's `New
  view…` second, for a schematic the Library Manager's `New view…`); the undo is `folder` or
  `as-it-was`. Limits: the folder test knows the names `schematic` and `symbol`; the short
  sentence is cut in a narrow window.
- The second wire of the first pass's F4: explained by the closing read (row `K9`'s real key
  `a`, with the instrument that lets the late hand-backs rob it, saved the fixture's bench);
  cured in the rows by ruling 27.

## Gaps I know of (last small pass)

- `K21` drives the menu's door and a click on `Yes`. Not driven: the typed start over unsaved
  work with the real box; the box answered by a key; the palette's entry.
- `K21` rests on the window manager's timing (the editor says `{}` at the run's end): it was
  so in every run of this pass (the figures below); a run where the editor can say would be
  red at that word, by design.
- Not driven: the Symbol menu's entry on a new cell's still empty schematic (the sentence
  names it there too, as ruled); the new short sentence's width; the user's Windows X server.

## What the driver must decide (last small pass)

- The words "(with this cell's schematic in front)" in the symbol sentence: mine, for the
  reason above. Without them the sentence is shorter and, for a tab not in front, wrong.
- The lesson added to `doc/claude/TEST_LESSONS.md` (seven lines): outside the four rulings;
  the tree's standing rule asks for it. Drop it if the pass must hold the rulings alone.
- The Limit of issue 2329 that says "by the code" of a quit line's question (ruling 31: the
  reader drove it once) is NOT turned: it was not in this pass's list.

## The runs on the copy as it stands (last small pass)

- `p12/batch.txt` (08:06:44 to 08:14:09, display/`--nogui`/`--logdir`, 33 runs, 33 PASS):
  `test_form_given_up_is_no_live_line_2329` 57/0/57 (two `skip:` lines without a display);
  `test_push_schematic_menu_asks_already_open_2350` 11/0/11;
  `test_tab_menu_save_names_its_tab_2344` 34/0/34; `test_replay_door_1619` 65/63/65;
  `..._asks_once_over_unsaved_work_2240` 44/7/54; `..._says_chooser_error_2230` 6/1/6;
  `..._writes_its_file_2294` 40/0/40; `test_replayed_quit_box_takes_keyboard_2227` 16/0/16;
  `test_libmgr_raise_1738` 24/4/24; `test_tab_line_that_makes_none_stops_replay_2252`
  38/12/38; `test_startup_quiz` 913/828/913.
- Row `K21` green with the editor's `{}` at the run's end in three runs with a display
  (`green1.out`, and the batch's display and `--logdir` arms).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`:
  terminators 2, `hcases` 604, `dcases` 595, no dups, no strays, quiz complete.
- `make -C src -q` answers 0 (no C changed).

The whole regression was not run (not this pass's to run).

## About my own runs (last small pass)

- Own work 07:53:43 to 08:15 by `date` (about 22 of the 40 minutes); the guard waited 0 s at
  every start.
- One mutant was put into `src/xschem.tcl` of my copy for one run of the suite and taken out
  again (`cmp` with the kept file: the same).
- No commit, no signal sent, no agent of my own, no permission check refused a step.
  Nothing was started on the user's screen; no schematic of the tree was saved. My temp
  folder is empty; autosave files in the copy: 0.
- `git status --short` of the copy: 18 lines, the same files. This pass's changes against
  `snap_O11`: `p12/pass.diff`; of `src/xschem.tcl` alone: `p12/pass_xschem.diff`.
