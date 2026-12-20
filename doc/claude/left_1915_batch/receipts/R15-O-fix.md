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

# Part 4: a replay goes on where its session went on: four lines of the session log (issue 2358)

Cards 575, 597, 740, 793. Built in the copy `/home/analog/g15o4` (a linked worktree at
`9b493e7ff`); records in `/home/analog/gbs15/R15/O/p10/o4/`. Issue file:
`doc/claude/issues/2358-a-replay-goes-on-where-its-session-went-on-four-lines-of-the-session-log.md`.
Suite: `tests/headless/test_a_replay_goes_on_where_its_session_went_on_2358.tcl`.

**Read with the repair pass at the end of this file** (`# Part 4, repair pass`). That pass
took the answered close out whole: `close_discard_answered()`, `close_question_off()`,
`replay_close_line_force`, the word `force` on `xschem new_schematic destroy`, the change
of `replay_quit_of_file` and of the `exit` branch, the rows `A-*` of the suite and the turn
of rows `C3` and `C4` of the tab bar's suite are no longer in the tree. Every sentence of
this part about them (item 4 of What is built, the `A-*` rows, choices 2 and 10, finding
F6, the mutants' red `A-*` rows, the rows `C3` and `C4` under Rows of other suites turned)
records what the first pass built, not what stands. The figure of this part for the code
before (`32 FAILED (22 passed)`) is of the suite of 54 rows as it stood then; the suite of
55 rows as it was handed back measured `34 FAILED (21 passed)` there (the second reader's
run); the figure for the suite as it stands now is in the repair pass's section.

Every proc and C function changed or added:

- `src/draw.c`: `graph_marker_log()` (new, the one writer of a marker's line); its callers
  `graph_marker_add_record()`, `graph_marker_delete_1()`, `graph_marker_delete_all()`,
  `graph_marker_move()`, `graph_marker_anchor_at()`, `graph_marker_label_offset()` (each
  `log_action("xschem graph_marker ...")` became a call of it).
- `src/xinit.c`: `close_discard_answered()`, `close_question_off()`,
  `wave_viewer_was_open()` (new); `destroy_window()`, `destroy_tab()` (changed).
- `src/scheduler.c`: `replay_line_of_door()` (new); the `new_schematic` branch of
  `xschem_cmds_n()` (the word `sheet` of `switch`, the word `force` of `destroy`); the
  `exit` branch of `xschem_cmds_e()` (tells the close that its question was answered);
  `xschem set wave_viewer` in `xschem_cmds_s()` (marks that a Waveforms window took a
  place); `xschem get wave_viewer_was_open` in `xschem_cmds_g()` (new getter).
- `src/util.c`: `log_front_due()` (the word `sheet`).
- `src/xschem.tcl`: `replay_line_passed`, `replay_close_line_force` (new); `tab_line_log`
  (the word `sheet`), `replay_runs_say` (the kind `passed`), `replay_quit_of_file` (it
  steps over the frames of `replay_close_line_force` as it does over those of
  `replay_quit_line_force`: F6).
- `src/wave_viewer.tcl`: `wviewer::marker`, `wviewer::marker_line_head` (new);
  `wviewer::close` (an unknown name at a replay is passed with a note),
  `wviewer::close_window_go` (the corner's and the menu's arms write `wviewer::close
  <name>`).
- `src/xschem.h`: three prototypes. `doc/xschem_man/developer_info.html`: the two words.
- `src/startup_quiz_bank.tcl`: one question, `replay-passes-waveforms-window-lines`
  (topic `Where a replay stops`, now six).

## Measured first, on the code before (real keys, a private display, the tabs on, the Cadence key file, the log given again in a second xschem)

Records `why1.txt` to `why4.txt`, `why_before.txt`, `why_q1.txt`, `why_q2.txt`.

1. Marker (key `m` over a waveform): the log held `xschem graph_marker add_at 0 0 0 10
   <x> <y>`. Given again with no Waveforms window: answer 1, no word, the line carried out
   by the sheet in front. With the Waveforms window open and the sheet in front: 0 markers
   there. On a read-only sheet each of the five marker lines stops the replay
   (`scheduler_readonly_reject`).
2. Close of the Waveforms window: Ctrl-q wrote `xschem new_schematic destroy .x1.drw` and
   `wviewer::close ms/tbv/s1`; File > `Close Window` and the corner the destroy line alone.
   Given again: answer 0, stopped at the destroy line. With a second schematic window made
   after the Waveforms window: the destroy line CLOSED THE SCHEMATIC WINDOW, the later wire
   was drawn in the main sheet, answer 1 (Finding F1).
3. Name differs: the second window's line `xschem new_schematic switch .x2.drw t2.sch`
   stopped the fresh replay with issue 2232's sentence.
4. Answered close: the door table is in the issue file (every door, every answer). The six
   answers that let the window go wrote the bare destroy line and the replay stood at
   `t2.sch: UNSAVED data: want to exit?`.
5. File > `Quit Xschem` with the second window unsaved (measured on the new code; the quit's
   lines were not touched): Cancel `# declined: quit_xschem`; No `xschem exit closewindow
   force` (the replay asks the quit's box at that line, issue 2169's rule; answered Cancel
   it stops); Yes the window's line, `xschem save`, `xschem exit closewindow force` (the
   replay saves and ends xschem).

The viewer's family: the list `FAM` of the suite (every `wviewer::` line that
`wviewer::log_action` writes, and `xschem graph_axis_zoom`), each alone in a file, given
again with no Waveforms window, on a sheet that can be edited and on a read-only one:
none stopped (rows `FW`, `FRO`; green on the code before too). The lines that stopped
were the five marker lines and the close.

## What is built

1. `graph_marker_log()` asks `wviewer::marker_line_head` for the head of the line: in a
   Waveforms window `wviewer::marker <name>`, elsewhere `xschem graph_marker`.
   `wviewer::marker` carries the words out in its window (`wviewer::with_edit`) and gives
   the front back (`enter_ctx`/`leave_ctx`); for a name that is not open, as a line of a
   replayed file (`info level` 1), it calls `replay_line_passed`.
2. `destroy_window()` writes no line for a Waveforms window; `wviewer::close_window_go`
   writes `wviewer::close <name>` at the corner and the menu as the key's arm did.
   `wviewer::close` of a name that is not open, as a line of a replayed file, calls
   `replay_line_passed` and answers 0 as before.
3. `log_front_due()` and `tab_line_log` end the window's line with `sheet` where
   `wave_viewer_was_open()` is 1. The `new_schematic` branch: `switch <name> <file>
   sheet`, the name not open, the line met by the replay door (`replay_line_of_door()`):
   one window with that file comes in front; two or more stop with the new sentence; none
   stops with the old one.
4. `destroy_window()` and `destroy_tab()`: a close whose question was answered (their own
   box, or the `exit` branch's `force` over unsaved work, told by
   `close_discard_answered()`) at the top level writes `xschem exit force` for the window
   in front and `xschem new_schematic destroy <window> force` for another; the reader's
   arm of that word closes with no question (`close_question_off()`) after
   `replay_close_line_force` has refused it over work that was unsaved before the replay.
5. `replay_line_passed`: the note (`replay_say ... note`), counted as the kind `passed`
   (`replay_run_refused`), which `replay_runs_say` names in the end sentence and the short
   line counts.

## Rows, and how each was seen red

The whole suite on the code before: a before-build made as `git -C
/home/analog/dev/xschem-claude worktree add --detach /home/analog/g15o4b 9b493e7ff`,
configured, `make -C src` (behind the guard), the suite copied in and started by that
tree's own `tests/headless/run_suites.sh` on the display arm; the worktree was removed
right after (`git -C /home/analog/dev/xschem-claude worktree remove --force
/home/analog/g15o4b`). Verdict: `RESULT: 32 FAILED (22 passed)` (`before_final_disp.out`,
every child's report and log in `why_before_final.txt`).

Red on the code before (32): `X1`, `M1`, `M2`, `M3`, `M4`, `FW`, `FRO`, `CK1`, `CK2`, `CM1`,
`CM2`, `CC1`, `CC2`, `CN1`, `N1`, `N2`, `N3`, `N4`, `N7`, `A-KEY-NOa`, `A-KEY-NOb`,
`A-MENU-OKa`, `A-MENU-OKb`, `A-CORNER-OKa`, `A-CORNER-OKb`, `A-TABKEY-NOa`, `A-TABKEY-NOb`,
`A-TABMENU-OKa`, `A-TABMENU-OKb`, `A-TABFILE-OKa`, `A-TABFILE-OKb`, `A-OTHER`.
(`FW` and `FRO` are red there by the four `wviewer::marker` lines of the list alone, which
the code before does not know; no other line of the family stopped.)

Green on the code before, the guards (22): `FO`, `CM3`, `N5`, `N6`, `A-OLD`, `Z`, and the
`Cancel` and `Yes` rows of every door (`A-KEY-CANCELa/b`, `A-KEY-YESa/b`,
`A-MENU-CANCELa/b`, `A-CORNER-CANCELa/b`, `A-TABKEY-CANCELa/b`, `A-TABKEY-YESa/b`,
`A-TABMENU-CANCELa/b`, `A-TABFILE-CANCELa/b`).

An earlier form of the suite on the code before (in this copy, before any edit):
`RESULT: 43 FAILED (11 passed)` (`before_disp.out`); its rows were reshaped since (the
first line of three sessions, row `N7` by the tab key, the word `sheet` only beside a
Waveforms window), so the figure above is the one that counts.

Mutants on the display arm (each applied to the copy, the suite run, the files put back
from saved copies and compared; `mut/mutants.verdict`):

```
note | FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 5 FAILED (49 passed) | red: X1 M2 CK2 CM2 CC2 
front | FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 1 FAILED (53 passed) | red: M3 
closeline | FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 5 FAILED (49 passed) | red: CM1 CM2 CC1 CC2 CM3 
always | FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 5 FAILED (49 passed) | red: A-KEY-YESa A-TABKEY-NOa A-TABKEY-YESa A-TABMENU-OKa A-TABFILE-OKa 
two | FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 1 FAILED (53 passed) | red: N4 
make back rc=0
files as saved
MUTANTS-END 04:57:01
```

`note`: `replay_line_passed` says and counts nothing. `front`: `wviewer::marker` does not
give the front back. `closeline`: the corner's and the menu's arms of
`wviewer::close_window_go` write no line. `always`: `tab_line_log` ends every line with
`sheet`. `two`: with two windows on the sheet the last one is taken (a C mutant, rebuilt
and built back). Not run as mutants: the finder by the sheet, the writers of the answered
line in `destroy_window()` and `destroy_tab()`, the engine's silence for a Waveforms
window, the writers never writing the word: the rows that hold them are red on the code
before (`N2`, `N3`, `N7`; the `A-*-NO*` and `A-*-OK*` rows; `CK1`, `CM1`, `CC1`, `CN1`).

Row `A-GUARD` was added last. Red on the copy as it stood before its repair
(`g1_disp.out`: `RESULT: 1 FAILED (54 passed)`; the report: `door raised 0 answer {1}`,
`said 0`, `session places 1 ...`: the forced close TOOK the window that held unsaved work
before the replay began, F6).

## Rows of other suites turned (each with its reason beside it)

- `test_wave_snap.tcl` `SZS8`, `SZS9`: they read the words `log_action("xschem
  graph_marker add_at ...` in `src/draw.c`; the words now stand in the calls of
  `graph_marker_log()`. What they pin (the position in the line) is as it was.
- `test_window_line_at_change_of_front_2313.tcl` `VAa`, `VDa`, `VSa`, `VBa`, `VCa`: the
  window's lines written after a Waveforms window took a place end with `sheet`. `VSb`:
  said that the fresh replay STOPS at the second window's line; it now finds the window by
  its sheet and ends as the session. `VCa`, `VCb` (a stand-in: a schematic window with the
  viewer's mark, closed through the engine alone): no close line is written, and given
  again the stand-in's sheet stays open; written out of `road` with the reason.
- `test_held_click_in_scope_close_tab_beside_viewer_2328.tcl` `T5`, `T6`: the tabs' lines
  beside a Waveforms window end with `sheet`.
- `test_tab_bar_doors_write_their_lines_2292.tcl` `V8`: the same word. `C3`: the tab menu's
  `Close tab` on an edited tab answered OK wrote `xschem new_schematic destroy .x1.drw`; it
  now writes `xschem exit force`. `C4`: said that the log given again asks its box again
  (the stand-in counted one box); it asks none.

## Choices of my own (each a card)

1. The word `sheet` is written ONLY in an xschem where a Waveforms window took a place
   (`wave_viewer_was_open()`). My first cut wrote it on every window's and tab's line: about
   forty registered suites pin such lines, and every log would have changed. Other option:
   every line. Undo: drop the test of `wave_viewer_was_open(0)` in `log_front_due()` and
   `tab_line_log`.
2. The answered close is `xschem exit force` after the window's line (issue 2231's line
   and its guard), not a new word on the destroy line; only the corner of a window that is
   not in front gets `destroy <window> force`. Rule entries `2231` and `2232` of the owed
   list are open: an answer there to the line's form applies to these doors too.
3. The marker's line became the viewer's own (`wviewer::marker <name> ...`) through one C
   writer; the sheet's graphs keep `xschem graph_marker ...`.
4. All three doors of the Waveforms window's close write the one line `wviewer::close
   <name>`; the engine's `xschem new_schematic destroy <place>` is no longer written for a
   Waveforms window (it was the line that closed a schematic window, F1).
5. By its sheet only where the name is NOT open, only for a line met by the replay door,
   and with no note when found.
6. Two or more windows with the sheet: the replay stops (new sentence).
7. A passed line is counted in the end sentence and the short line as the kind `passed`.
8. The note is said only for a line of a replayed file (`info level` 1) while a replay is
   under way; a script's own `wviewer::close` of a name that is gone says nothing, as before.
9. The other lines of the viewer's family are left with no note.
10. One level down an answered close keeps its old line (the replay asks there).
11. A new getter, `xschem get wave_viewer_was_open` (the Tcl writer needs the C flag).

## What changed that nobody asked for

- A Waveforms window closed through the engine alone (`xschem new_schematic destroy
  <its place>` typed, or `xschem exit` typed with it in front) writes no engine line; the
  typed line itself is in the log as typed.
- `xschem get wave_viewer_was_open` exists.
- `wviewer::marker` and `wviewer::marker_line_head` are new public procs of the viewer.

## What a log written before does with the new code

The marker's `xschem graph_marker ...` lines: as before (rows `FO`, and by reading). The
Waveforms window's close as `xschem new_schematic destroy .x1.drw`: as before, F1's case
included (not driven on the new code with an old log). A window's line without `sheet`:
stops as it did (row `N6`). The bare destroy line over unsaved work: asks its box (row
`A-OLD`).

## Neighbouring states tried

- The marker's log given again with the Waveforms window open and the sheet in front (row
  `M3`): my first cut left the viewer in front after the marker and the next line
  (`xschem delete`) was refused read-only; `wviewer::marker` now gives the front back.
- A window's line where one, two and no window show the sheet (rows `N3`, `N4`, `N5`).
- The corner of a second window that is not in front (row `A-OTHER`).
- With no display (row `X1`, every arm): the passed lines, the notes in the output, exit 0.
- `u` one key after the replay's end (rows `M2`, `C*2`, `A-*b`).

## Gaps I know of

Not driven in the user's form, door by door:
- The Waveforms window was opened by the suite's calls (`wviewer::open`, a raw file
  attached), not by a run of ASE-L; no simulation was started.
- Typed lines went through the Command window's entry by `ciw_type` (the text put in, a
  Return generated), not by real keys in that entry.
- Menu entries (File > `Close schematic`, File > `Close Window`, File > `Quit Xschem`, the
  tab menu's `Close tab`) were invoked by their own command, not by a real click on the
  menu; the corner by the script the window manager's close button runs.
- The second tab was made by the tab bar's `+` invoked, the tab changed by the real key
  Shift-Tab (a real click on a tab beside a Waveforms window did not change the tab in my
  harness: F4).
- The replay door was the call `replay_action_log_run <file>` in the second xschem, not
  Tools > `Replay action log...` by hand.
- 1366x768, the user's own start line and settings, a home with a remembered window
  place, the user's Windows X server: not driven.
- The whole regression was not run (the brief says so).
- Mutants: five were run (above); the other arms rest on the run on the code before.
- `log_front_due()` (the C writer of the word, separate windows with the tabs off) is held
  by rows `N1`, `N2` (a window made by Ctrl-n) and by issue 2313's rows `VA` to `VS`; with
  the tabs off the new suite drives nothing.
- A log of before with F1's case on the new code: not driven.
- The close of a schematic window that asked nothing, after a Waveforms window took a
  place (the issue file's second Limit): read, not driven.

## Findings

### F1 HIGH, older, on the item's road (cured for a log written from now on): a Waveforms window's close line closed a SCHEMATIC window when the log was given again

A session: a Waveforms window, then a second schematic window (Ctrl-n), the Waveforms
window closed, a wire in the second window. The close's line named the place `.x1.drw`,
which in a fresh xschem is the second schematic window: the replay closed it, drew the
wire in the main window's sheet and answered 1 with no word (`why_before.txt`, `nc`). Row
`CN1`. A log written before still does this.

### F2 MEDIUM, older, beside the item (not cured): a window made under the pointer before the session's first line of work gets its window's line in front of the line that makes it

Ctrl-n as the very first thing of a session: the log began with `xschem new_schematic
switch .x2.drw <folder>/untitled-1.sch` and only then `xschem new_schematic create_window
{}`; a replay stops at the first line. Seen on the code before as well (`why_before.txt`,
`nm/s`); it comes and goes with where the new window appears under the pointer. Issue
2313's writer (`log_front_start()` notes the new window as known at an Enter before any
line of work). My sessions begin with a wire typed for the main sheet. In the issue
file's Limits.

### F3 MEDIUM, older, beside the item (not cured, read not driven): a close that asked nothing still names the place

After a Waveforms window took a place, `xschem new_schematic destroy .x2.drw` of a saved
second window names a place that is another one in a fresh xschem; the replay stops there
(`closed no tab or window`). The cure would be the same word and finder on the destroy
line. In the issue file's Limits and Open 6.

### F4 LOW, not understood, maybe my harness: beside a Waveforms window a real click on a tab's button gave a press and no release

On the private display (openbox) a real click (XTEST) on the tab `Main`, with a Waveforms
window open and a second tab in front: the press reached `.tabs.x0`, no release did, the
button's command did not run and the tab did not change, in three tries (`why_a8.txt`:
`leave x0 mode NotifyGrab`, `enter x0 mode NotifyUngrab`, `press on x0`, no `release
x0`). The same real click changes the tab where no Waveforms window is open (rows
`A-TAB*`). Row `N7` uses the real key Shift-Tab. Not looked into further.

### F5 LOW, not understood, maybe my harness: the Command window's keyboard brought the Waveforms window in front

In one of three like sessions, after the real pointer was moved into the main canvas, the
keyboard given to the Command window made the Waveforms window the window in front again
(five rounds, `why_a11.txt` line 89), and a typed wire was refused read-only. The kept
questions `viewer_keys_focus_elsewhere` and `viewer_mirror_state_keys` are about this
ground; nothing here touches them.

### F6 HIGH, made by this part and cured in it: the guard of the forced close never refused

`replay_close_line_force` asks `replay_quit_of_file` whether the line is a line of the
replayed file; that proc walks the frames and stepped only over the quit lines' own procs,
so from my guard it always answered 0 and `xschem new_schematic destroy <window> force`
closed a window that held unsaved work BEFORE the replay began. Found by reading while the
mutants ran; no row held it. Row `A-GUARD` (red first, above); `replay_quit_of_file` now
steps over the guard's frames too. The quit lines' suites were run again after it.

## What the driver must decide

1. The word `sheet` only where a Waveforms window took a place (built), or on every line.
2. The answered close as `xschem exit force` (built; rule entries 2231 and 2232 are open),
   or a word on the destroy line.
3. F3: the close that asked nothing after a Waveforms window: cure it the same way, or leave.
4. F2: the window's line in front of the line that makes its window: an item of its own?
5. The passed line counted in the short line (built), or noted in the Command window only.
6. Rows `VCa`, `VCb` of issue 2313's suite turned (a stand-in's close writes no line now).

## Cards

- Choices 1 to 11 above, each: asked; chosen; the other option; how to undo (choice 1 and
  2 carry theirs; the others undo by taking the named arm out).
- F1 to F5.

## The build and the runs on the copy as it stands

`make -C src` behind the guard: rc 0 each time (`make1.out`, `make2.out`; the last one after
the mutants, `mut/make_back.out`); the warnings are the older ones (`actions.c`, `util.c`,
`token.c`: const qualifiers). Every run is `tests/headless/run_suites.sh` behind the guard,
niced, `env -u DISPLAY AUDIT_DISPLAY=private` (my `run.sh`); a suite's output is
`fam_<suite>_<arm>.out`.

The new suite, three arms: `--nogui` ALL PASS (2 checks: `X1`, `Z`; the other rows need a
display; one `skip:` line names them), display ALL PASS (55 checks), `--logdir` ALL PASS
(55 checks); in the first two batches below the figure is 54, before row `A-GUARD` was
added. The suite prints the whole line `OVERALL: ok (<n> checks)` before its `RESULT:`
line on each arm.

First batch (`batch1.verdict`):

| suite | arm | verdict |
|---|---|---|
| `test_a_replay_goes_on_where_its_session_went_on_2358` | `--nogui` | PASS RESULT: ALL PASS (2 checks) |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | `--logdir` | PASS RESULT: ALL PASS (54 checks) |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | display | PASS RESULT: ALL PASS (54 checks) |
| `test_wave_snap` | `--nogui` | PASS RESULT: ALL PASS (64 checks) |
| `test_wave_snap` | display | PASS RESULT: ALL PASS (106 checks) |
| `test_window_line_at_change_of_front_2313` | display | PASS RESULT: ALL PASS (74 checks) |
| `test_wave_close_tab_asks_2306` | `--nogui` | PASS RESULT: ALL PASS (9 checks) |
| `test_wave_close_tab_asks_2306` | display | PASS RESULT: ALL PASS (57 checks) |
| `test_held_click_in_scope_close_tab_beside_viewer_2328` | `--nogui` | PASS RESULT: ALL PASS (15 checks) |
| `test_held_click_in_scope_close_tab_beside_viewer_2328` | display | FAIL RESULT: 2 FAILED (24 passed) |
| `test_form_given_up_is_no_live_line_2329` | display | PASS RESULT: ALL PASS (57 checks) |
| `test_log_ends_as_session_2241` | `--nogui` | PASS RESULT: ALL PASS (10 checks) |
| `test_log_ends_as_session_2241` | display | PASS RESULT: ALL PASS (10 checks) |
| `test_log_lines_replay_as_the_session_went_2232` | `--nogui` | PASS RESULT: ALL PASS (9 checks) |
| `test_log_lines_replay_as_the_session_went_2232` | display | PASS RESULT: ALL PASS (8 checks) |
| `test_close_schematic_ok_writes_discard_line_2231` | `--nogui` | PASS RESULT: ALL PASS (4 checks) |
| `test_close_schematic_ok_writes_discard_line_2231` | display | PASS RESULT: ALL PASS (3 checks) |
| `test_tab_bar_doors_write_their_lines_2292` | display | FAIL RESULT: 3 FAILED (46 passed) |
| `test_replay_end_sentence_names_each_kind_2299` | `--nogui` | PASS RESULT: ALL PASS (6 checks) |
| `test_replay_end_sentence_names_each_kind_2299` | display | PASS RESULT: ALL PASS (6 checks) |
| `test_startup_quiz` | `--nogui` | PASS RESULT: ALL PASS (838 checks) |
| `test_startup_quiz` | display | PASS RESULT: ALL PASS (923 checks) |
| `test_startup_quiz` | `--logdir` | PASS RESULT: ALL PASS (923 checks) |
| `test_close_other_window_1720` | display | PASS RESULT: ALL PASS (137 checks) |
| `test_wave_grid` | `--nogui` | PASS RESULT: ALL PASS (525 checks) |
| `test_wave_grid` | display | PASS RESULT: ALL PASS (782 checks) |
| `test_replay_door_asks_once_over_unsaved_work_2240` | `--nogui` | PASS RESULT: ALL PASS (7 checks) |
| `test_replay_door_asks_once_over_unsaved_work_2240` | display | PASS RESULT: ALL PASS (44 checks) |
| `test_typed_replay_asks_at_quit_line_2229` | `--nogui` | PASS RESULT: ALL PASS (4 checks) |
| `test_typed_replay_asks_at_quit_line_2229` | display | PASS RESULT: ALL PASS (21 checks) |

The two FAIL lines of the first batch are the rows `T5`, `T6` of issue 2328's suite and
`C3`, `C4`, `V8` of issue 2292's suite as they stood before I turned them (above); both
suites are green in the second batch.

Second batch (`batch2.verdict`):

| suite | arm | verdict |
|---|---|---|
| `test_tab_bar_doors_write_their_lines_2292` | display | PASS RESULT: ALL PASS (49 checks) |
| `test_held_click_in_scope_close_tab_beside_viewer_2328` | display | PASS RESULT: ALL PASS (26 checks) |
| `test_last_tab_close_empties_undo_2002` | `--nogui` | PASS RESULT: ALL PASS |
| `test_last_tab_close_empties_undo_2002` | display | PASS RESULT: ALL PASS |
| `test_exit_without_display_keeps_autosave_2173` | `--nogui` | PASS RESULT: ALL PASS (13 checks) |
| `test_exit_without_display_keeps_autosave_2173` | display | PASS RESULT: ALL PASS (2 checks) |
| `test_replayed_quit_line_asks_2169` | `--nogui` | PASS RESULT: ALL PASS (13 checks) |
| `test_replayed_quit_line_asks_2169` | display | PASS RESULT: ALL PASS (32 checks) |
| `test_tab_line_that_makes_none_stops_replay_2252` | `--nogui` | PASS RESULT: ALL PASS (12 checks) |
| `test_tab_line_that_makes_none_stops_replay_2252` | display | PASS RESULT: ALL PASS (38 checks) |
| `test_wave_delete_keeps_windows_2221` | `--nogui` | PASS RESULT: ALL PASS (4 checks) |
| `test_wave_delete_keeps_windows_2221` | display | PASS RESULT: ALL PASS (76 checks) |
| `test_wave_keep_selected_2161` | `--nogui` | PASS RESULT: ALL PASS (7 checks) |
| `test_wave_keep_selected_2161` | display | PASS RESULT: ALL PASS (84 checks) |
| `test_run_from_session_keeps_windows_2122` | `--nogui` | PASS RESULT: ALL PASS (1 checks) |
| `test_run_from_session_keeps_windows_2122` | display | PASS RESULT: ALL PASS (10 checks) |
| `test_menu_tick_value_in_log_2327` | `--nogui` | PASS RESULT: ALL PASS (6 checks) |
| `test_menu_tick_value_in_log_2327` | display | PASS RESULT: ALL PASS (40 checks) |
| `test_wave_tabs` | `--nogui` | PASS RESULT: ALL PASS (56 checks) |
| `test_wave_tabs` | display | PASS RESULT: ALL PASS (177 checks) |
| `test_wave_subwindows` | `--nogui` | PASS RESULT: ALL PASS (302 checks) |
| `test_wave_subwindows` | display | PASS RESULT: ALL PASS (610 checks) |
| `test_wave_viewer` | display | PASS RESULT: ALL PASS (538 checks) |
| `test_close_button_quits_1997` | display | PASS RESULT: ALL PASS (15 checks) |
| `test_quit_asks_first_1978` | `--nogui` | PASS RESULT: ALL PASS (23 checks) |
| `test_quit_asks_first_1978` | display | PASS RESULT: ALL PASS (38 checks) |
| `test_ase_saved_results_1705` | `--nogui` | PASS RESULT: ALL PASS (85 checks) |
| `test_ase_saved_results_1705` | display | PASS RESULT: ALL PASS (98 checks) |
| `test_registered_banner_1626` | `--nogui` | PASS RESULT: ALL PASS (10 checks) |
| `test_issue_stamp` | `--nogui` | PASS RESULT: ALL PASS (102 checks) |
| `test_home_isolation` | `--nogui` | PASS RESULT: ALL PASS (123 checks) |
| `test_fluid_capture_1817` | `--nogui` | PASS RESULT: ALL PASS |
| `test_fluid_capture_1817` | display | PASS RESULT: ALL PASS |
| `test_no_untitled_litter` | `--nogui` | PASS RESULT: ALL PASS (30 checks) |
| `test_no_untitled_litter` | display | PASS RESULT: ALL PASS (31 checks) |

Third batch, after the last source change (the guard's repair in `replay_quit_of_file`, a
comment in `src/scheduler.c`; rebuilt, `make3.out`, rc 0), `batch3.verdict`:

| suite | arm | verdict |
|---|---|---|
| `test_a_replay_goes_on_where_its_session_went_on_2358` | display | PASS RESULT: ALL PASS (55 checks) |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | `--nogui` | PASS RESULT: ALL PASS (2 checks) |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | `--logdir` | PASS RESULT: ALL PASS (55 checks) |
| `test_startup_quiz` | `--nogui` | PASS RESULT: ALL PASS (838 checks) |
| `test_startup_quiz` | display | PASS RESULT: ALL PASS (923 checks) |
| `test_startup_quiz` | `--logdir` | PASS RESULT: ALL PASS (923 checks) |
| `test_typed_replay_asks_at_quit_line_2229` | `--nogui` | PASS RESULT: ALL PASS (4 checks) |
| `test_typed_replay_asks_at_quit_line_2229` | display | PASS RESULT: ALL PASS (21 checks) |
| `test_replay_door_asks_once_over_unsaved_work_2240` | `--nogui` | PASS RESULT: ALL PASS (7 checks) |
| `test_replay_door_asks_once_over_unsaved_work_2240` | display | PASS RESULT: ALL PASS (44 checks) |
| `test_replayed_quit_line_asks_2169` | `--nogui` | PASS RESULT: ALL PASS (13 checks) |
| `test_replayed_quit_line_asks_2169` | display | PASS RESULT: ALL PASS (32 checks) |
| `test_log_lines_replay_as_the_session_went_2232` | `--nogui` | PASS RESULT: ALL PASS (9 checks) |
| `test_log_lines_replay_as_the_session_went_2232` | display | PASS RESULT: ALL PASS (8 checks) |
| `test_close_schematic_ok_writes_discard_line_2231` | `--nogui` | PASS RESULT: ALL PASS (4 checks) |
| `test_close_schematic_ok_writes_discard_line_2231` | display | PASS RESULT: ALL PASS (3 checks) |
| `test_tab_bar_doors_write_their_lines_2292` | display | PASS RESULT: ALL PASS (49 checks) |
| `test_window_line_at_change_of_front_2313` | display | PASS RESULT: ALL PASS (74 checks) |
| `test_registered_banner_1626` | `--nogui` | PASS RESULT: ALL PASS (10 checks) |
| `test_no_untitled_litter` | `--nogui` | PASS RESULT: ALL PASS (30 checks) |

The gate's own rule over the new suite's whole output (through `gated_xschem.sh`, read
with `banner_complete` and `banner_died` of `tests/banner_rule.tcl`; `banner.verdict`):
`--nogui`: `banner_complete 1 banner_died 0`, `OVERALL: ok (2 checks)`; display:
`banner_complete 1 banner_died 0`, `OVERALL: ok (55 checks)`.

Run `g2_disp.out` (the suite with row `A-GUARD` after the guard's repair): ALL PASS (55
checks).

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15o4`: `hcases: 614 entries, last=headless/test_no_untitled_litter, dups=0`; `dcases: 608 entries, last=headless/test_no_untitled_litter, dups=0`; `quiz: complete=1 questions=641 dups=`; `stray entries outside the lists: 0`.

Not run: the whole regression. Not registered, not run: `test_wave_markers` (issue 1488's
stall under `run_suites.sh`), `test_close_window_force`, `test_pristine_untitled_viewer_0172`,
`test_cadence_window_hop_log`. The suites I ran are the ones a grep of `tests/` found for
the literals and procs I changed (`graph_marker add_at`, `new_schematic destroy .x`,
`xschem exit force`, `new_schematic switch <window> <file>` beside a Waveforms window,
`wviewer::close`, `close_window_go`, `replay_runs_say`); a suite that builds such a line
from variables would not be found that way.

## Join notes

- `src/xschem.tcl`: `tab_line_log` (issues 2171, 2292, 2313 touch it), `replay_runs_say`
  (issue 2299's list of kinds: one more pair at its end). `replay_quit_of_file` (issues 2229
  and 2232: the list of procs it steps over has one more name, and a second pattern beside
  `*::replay_quit_line*`). `src/xinit.c`:
  `destroy_window()`, `destroy_tab()` (issues 2231, 2232, 2313's `log_front_loan`).
  `src/scheduler.c`: the `new_schematic` branch (issue 2232's fence stands before the new
  block; the new block runs only with the word `sheet`). `src/util.c`: `log_front_due()`.
- Before a merge: `/usr/bin/grep -n 'wave_viewer_was_open\|graph_marker_log\|replay_line_passed\|replay_place_arm\|replay_place_named\|replay_close_line_place' src/*.c src/*.h src/*.tcl`.
- `tests/run_regression.tcl`: one line in each list, before `"headless/test_no_untitled_litter"]`.
- No pass, ruling, card or role label stands in a source comment or a suite.

## About my own runs

- Begun 03:17:14 by `date` (19 December); ended 08:12: about 135 minutes of my own
  work (the rest of that span I stood at the guard). The guard (`ok_to_run.sh`) held me twice behind a HOLD file: from 04:59 to 06:29 (about 90 minutes; I wrote papers for about 12 of them) and from 06:35 to 08:00 (about 86 minutes); every other start went through at once.
- One run (`g1_disp.out`, two minutes) began at 04:57:02, as the HOLD file of 04:57
  appeared: the guard had let it through a moment before, and it ran beside the start of
  that whole run.
- Every build, suite and xschem start went through `ok_to_run.sh`, niced, one process tree
  at a time (a batch runs its suites one after another), `TMPDIR=/home/analog/t15/o4`,
  `env -u DISPLAY AUDIT_DISPLAY=private`. Real keys only on that private display. Nothing
  was started on the user's screen. No `kill`, no signal, no agent of my own; no
  permission check refused a step.
- The before-build `/home/analog/g15o4b` was a linked worktree of the user's tree's
  history (`df -h /mnt/c`: 182G free before), removed with `worktree remove --force`.
- `/tmp/Xschem.log*`: the newest is `18 23:57:57` (`/tmp/Xschem.log.5`) before my first
  start and after my last: none written. Autosave files (`*~.sch`, `*~.sym`) in the copy
  outside the suites' scratch: 0 before, 0 after. No schematic of the tree was saved. My
  temp folder is empty.
- No commit; `NUMBERING.md` not touched; `~/.xschem` not read or written (the suite's
  second xschems start with `--rcfile` of their own and the Cadence key file of the tree).
- Not read whole: `doc/claude/TEST_LESSONS.md` (its headings and section 5's rules as
  CLAUDE.md gives them). `bash tests/headless/owed.sh show` was read (not changed): the
  kept entries `viewer_keys_focus_elsewhere` and `viewer_mirror_state_keys` stand and
  nothing here settles them; rule entries `2231`, `2232`, `2169` and `1619` stand.
- `git status --short` of the copy:

```
 M doc/claude/issues/2306-waveform-viewer-ctrl-w-asks-before-it-closes-a-tab-that-holds-hand-work.md
 M doc/claude/issues/2313-session-log-with-separate-windows-the-window-a-hand-brings-in-front-has-its-line.md
 M doc/claude/left_1915_batch/receipts/R15-O-fix.md
 M doc/xschem_man/developer_info.html
 M src/draw.c
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/util.c
 M src/wave_viewer.tcl
 M src/xinit.c
 M src/xschem.h
 M src/xschem.tcl
 M tests/headless/test_held_click_in_scope_close_tab_beside_viewer_2328.tcl
 M tests/headless/test_tab_bar_doors_write_their_lines_2292.tcl
 M tests/headless/test_wave_snap.tcl
 M tests/headless/test_window_line_at_change_of_front_2313.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2358-a-replay-goes-on-where-its-session-went-on-four-lines-of-the-session-log.md
?? tests/headless/test_a_replay_goes_on_where_its_session_went_on_2358.tcl
```

## Lessons (for the ledger; `doc/claude/TEST_LESSONS.md` is not touched by this part)

- A session whose FIRST line of work is a door that makes a window under the pointer can
  write that window's line in front of the door's line (F2): begin a logged session with a
  line of work in the main sheet.
- A line typed in the Command window goes to the window in front: give the canvas the
  pointer AND the keyboard first, and open a Waveforms window after the first typed line
  (F5).
- A real click on a tab's button beside a Waveforms window may give no release (F4): use
  the tab's real key.
- A row that reads a C literal (`SZS8`, `SZS9`) turns when the literal moves to a helper:
  grep `tests/` for the format string before moving a `log_action` call.
- A change of what one log line holds has a wide reach: about forty suites pin a window's
  or a tab's line. Narrow the writer to the state that needs the new word.

# Part 4, repair pass: the answered close out; a close line closes only the window the log named; the finder where the name is open (issue 2358)

The second reader's verdict on part 4 was DOES NOT HOLD: four HIGH (two made by the part: a
line of the part's own log closed another window than the session closed and let its
unsaved wire go; the new word `force` on a destroy line let unsaved work go with no box
when typed or run from a script; two older: an older log's close line of a Waveforms window
closed a schematic window, and a close that asked nothing closed another window than the
session's), three MEDIUM, two LOW (`/home/analog/gbs15/driver/verify15_O4.md`). This pass
carries out the driver's six points on it (`/home/analog/gbs15/R15/rulings15_O4.md`; they
are the driver's decisions, not the user's). Built in the same copy `/home/analog/g15o4`
(uncommitted on `9b493e7ff`). Records: `/home/analog/gbs15/R15/O/p11/before/` (the nineteen
files of the part as they stood when this pass began), `/home/analog/gbs15/R15/O/p11/pass.diff`
(this pass alone, against them), `/home/analog/gbs15/R15/O/p11/o4r/` (the runs).

## Taken out, whole: the answered close

- `src/xinit.c`: `close_discard_answered()`, `close_question_off()` and their two statics
  are gone; `destroy_window()` and `destroy_tab()` ask and write as at `9b493e7ff` (the one
  change left in `destroy_window()` is thing 2: a Waveforms window's close writes no line of
  the engine). `src/xschem.h`: their two prototypes.
- `src/scheduler.c`: the `exit` branch of `xschem_cmds_e()` has no hunk left; the arm
  `destroy <window> force` of the `new_schematic` branch and its sentence in the command's
  description are gone.
- `src/xschem.tcl`: `replay_close_line_force` is gone; `replay_quit_of_file` has no hunk left.
- `doc/xschem_man/developer_info.html`: the sentence on `force`.
- The suite: every row `A-*` (the doors' rows, `A-OTHER`, `A-GUARD`); `A-OLD` stays as row `B1`.
- `tests/headless/test_tab_bar_doors_write_their_lines_2292.tcl`: rows `C3` and `C4` are
  as at `9b493e7ff` again (the tab menu's `Close tab` answered OK writes `xschem
  new_schematic destroy .x1.drw`; the log given again asks its box again).
- The papers: issue 2358 (thing 4 of What it does now, the Open item, the Tests line; a
  heading of its own says that the answered close is not built in this part and why), issue
  2313 (its Limit on a close answered `No` reads as at `9b493e7ff` again), the tip (no word
  of it was there), this receipt (a note at the head of Part 4).

The proof asked for:

```
$ GIT_OPTIONAL_LOCKS=0 git diff 9b493e7ff -- src doc/xschem_man tests | /usr/bin/grep -c "^[+-].*\(close_discard_answered\|close_question_off\|replay_close_line_force\|destroy <win> force\|destroy <window> force\)"
0
$ /usr/bin/grep -c "close_discard_answered\|close_question_off\|replay_close_line_force" src/*.c src/*.h src/*.tcl doc/xschem_man/developer_info.html | /usr/bin/grep -v ":0$" | wc -l
0
$ GIT_OPTIONAL_LOCKS=0 git diff 9b493e7ff -- src/xinit.c | /usr/bin/grep "^@@"
@@ -3713,6 +3713,16 @@ void windows_redraw_owed(void)
@@ -3846,9 +3856,16 @@ static void destroy_window(int *window_count, const char *win_path, int dr)
$ GIT_OPTIONAL_LOCKS=0 git diff 9b493e7ff -- src/scheduler.c src/xschem.tcl | /usr/bin/grep "^@@" | /usr/bin/grep -c "xschem_cmds_e\|replay_quit_of_file"
0
$ GIT_OPTIONAL_LOCKS=0 git diff 9b493e7ff -- src doc/xschem_man | /usr/bin/grep "^[+-].*force"
(no line)
```

`xschem exit force` and the lines of issue 2231 are untouched (the `exit` branch has no
hunk; `test_close_schematic_ok_writes_discard_line_2231` below).

## What is built

1. **A close line at the replay's door closes only the window the log named** (the second
   point). In the `new_schematic` branch of `xschem_cmds_n()` (`src/scheduler.c`), with a
   display and only for a direct line of the file the door carries out
   (`replay_line_of_door()`): a window's line `switch <place> <file> [sheet]` tells
   `replay_place_named` the place and the sheet the log names for it; a line `destroy
   <place>` whose place is open here is first shown to `replay_close_line_place` with the
   sheet that place shows here (`{}` for a Waveforms window), which raises where the close
   is not to be carried out; the branch returns the error and the door stops with its own
   stop line and the Command window in front. `replay_close_line_place` answers at once
   for a log that shows no Waveforms window (`::replay_viewer_log`, set by
   `replay_place_arm` from the file the door reads: a line that begins `wviewer::` or
   `ase::`, or a window's line that ends with the word `sheet`); else it lets the close go
   only where `::replay_places` holds, for that place, the sheet it shows here (two
   untitled sheets count as the same); else it says the short line `The replay stopped at
   a close line` (at the idle moment after the door's end sentence) and raises the
   sentence of the issue file. `replay_place_arm` is called by one new line of
   `replay_quit_arm`; the outermost door forgets the places.
2. **The finder where the line's name is open and shows another sheet** (the third point).
   The block of the first pass was asked only where the name is not open; now it is asked
   for every window's line with the word `sheet` at the door: the name wins only where the
   window of that name shows the line's sheet; else exactly one window with the sheet is
   taken; two or more, or none, stop with the two sentences of the issue file (the
   sentence of none is new for such a line: its advice, `Open that sheet in a tab or a
   window of its own`, can be followed). The window in front is looked at first. Size:
   19 lines of code added and 14 taken out in that block, comment lines not counted (`diff` against the pass's start) (the bound was 25).
3. **Papers and rows** (the fourth point): issue 2306's Limit and the tip no longer say that
   an older log `stops at that close as it did`; issue 2358's Limits are reworded (the
   close that asked nothing; an older log whose Waveforms window left no line; what the
   finder does not reach; a stop that was not needed); row `VCb` of
   `tests/headless/test_window_line_at_change_of_front_2313.tcl` says in its name that it
   is the stand-in's own case; the stamp of issue 2358 is `claim=partial ... open=6`.

## Rows, and how each was seen red

New rows of the suite: `N8`, `N9`, `N10` (the finder), `P1` to `P4` (the close line),
`B1` to `B6` (the answered close asks its box). The suite has 43 rows now.

The whole suite on the code before: `/home/analog/gbs15/R15/O/p11/o4r/before.sh` made a
linked worktree (`git -C /home/analog/dev/xschem-claude worktree add --detach
/home/analog/g15o4c 9b493e7ff`), configured it, built it (`make -C src`, behind the guard),
copied the suite in, started it by that tree's own `tests/headless/run_suites.sh` on the
display arm and removed the worktree (`git -C /home/analog/dev/xschem-claude worktree
remove --force /home/analog/g15o4c`): `FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 27 FAILED (16 passed)`
(`o4r/before.verdict`, `o4r/before_disp.out`, every child's report and log in
`o4r/why_before.txt`). This is today's figure for the suite as it stands.

Red on the code before (27): `X1`, `M1`, `M2`, `M3`, `M4`, `FW`, `FRO`, `CK1`, `CK2`, `CM1`, `CM2`, `CC1`, `CC2`, `CN1`, `N1`, `N2`, `N3`, `N4`, `N5`, `N7`, `N8`, `N9`, `N10`, `P2`, `P3`, `B3`, `B7`.

Green on the code before, the guards (16): `FO`, `CM3`, `N6`, `P1`, `P4`, `B1`, `B2`, `B4`, `B5`, `B6`, `B10`, `B11`, `B12`, `B8`, `B9`, `Z`.

What the code before did in this pass's rows (`o4r/before_disp.out`):

- `P2` (three saved windows after a Waveforms window, the second closed with the third in
  front): the log given again answered 1 with no word and ended with `places 2 front
  tb.sch ... {tb.sch:3:{R1}:{}:1 t2.sch:1:{R2}:{}:0}`: the THIRD window was closed, the
  second stayed open, and the last wire went into the bench.
- `P3` (an older log, a run's line, the Waveforms window's close as `destroy .x1.drw`):
  answered 1 with no word, `places 1 ... {tb.sch:2:{R1}:{}:1}`: the schematic window was
  closed and the wire went into the bench.
- `N8`, `N9` (two windows, two tabs after a Waveforms window): the replay stopped at the
  first window's line with `the tab of that name holds t3.sch here, and held t2.sch in the
  session that wrote the log ... Open the tabs as the session that wrote the log had them`.
  `N10`, `N5`: the sentence of none was the older one.
- `B3`, `B7`: red there for another reason (the code before writes no word `sheet`, so the
  replay stops at the window's line before the close line is reached). `B2`, `B8`, `B9`
  and the rows of the forced line (`B4` to `B6`, `B10` to `B12`) are green there: the code
  before never honoured the word. They are guards against what the first pass built; how
  they stand on the part as it stood when this pass began is the next paragraph.

The same suite on the part AS IT STOOD WHEN THIS PASS BEGAN (`o4r/prepass.sh`: a second
linked worktree at `9b493e7ff`, the eight source files of `O/p11/before/src/` copied over
it, configured, built, the suite on the display arm, the worktree removed): `RESULT: 18
FAILED (25 passed)` (`o4r/prepass.verdict`, `o4r/prepass_disp.out`, `o4r/why_prepass.txt`).
Red there: `N4`, `N5` (the two sentences are reworded), `N8`, `N9`, `N10`, `P2`, `P3`,
`B2`, `B3`, `B4`, `B5`, `B6`, `B10`, `B11`, `B12`, `B7`, `B8`, `B9`. What it did:

- `B2`: the close wrote `xschem new_schematic destroy .x2.drw force`. `B3`, that log given
  again: answered 1, no box, `places 2 front tb.sch ... {tb.sch:3:{R1}:{}:1
  t2.sch:2:{R2}:{}:1}`: the THIRD window was closed with its unsaved wire and no question,
  and the last wire went into the bench (the report's first finding, seen again).
- `B4` to `B6`, `B10` to `B12`: `asked {}`, `places 1`: the window with its unsaved wire
  was closed with no box, typed, from a script, from a sourced file, from a procedure and
  at an idle moment (the report's second finding, seen again).
- `B8`: the box was not asked at the replay.

## Mutants (each applied to the copy, the suite on the display arm, the files put back from saved copies and compared)

```
doorq | FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 3 FAILED (40 passed) | red: P2 P3 B3 
sign | FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 2 FAILED (41 passed) | red: P4 B1 
finder | FAIL     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: 3 FAILED (40 passed) | red: N8 N9 N10 
make back rc=0
files as saved
MUTANTS-END 11:37:50
```

- `doorq`: `replay_close_line_place` answers at once (the door's question out).
- `sign`: the test for a Waveforms window in the log out (every log is asked).
- `finder`: a window's line goes by its name wherever that name is open (the new branch
  out; `src/scheduler.c`, built with the mutant and built back).

## Rows of other suites

- `tests/headless/test_tab_bar_doors_write_their_lines_2292.tcl`: `C3`, `C4` put back as at
  `9b493e7ff`; `V8` keeps the word `sheet` (first pass).
- `tests/headless/test_window_line_at_change_of_front_2313.tcl`: `VCb` reworded (its
  expectation is unchanged: the stand-in's sheet is opened by a line of the log, which no
  real Waveforms window is).
- No other row of another suite was turned in this pass. The rows the first pass turned
  for the word `sheet` and the marker's writer stand (`VA`, `VD`, `VS`, `VB`, `VC` of 2313;
  `T5`, `T6` of 2328; `SZS8`, `SZS9` of `test_wave_snap`).

## Cards

Every choice of my own in this pass, one card each (none of them is the user's ruling; the
six points of the driver are not listed here: they were carried out as worded, but for the
one deviation card 7 names).

1. **Where the close line's question is asked, and with what.** In the `new_schematic`
   branch itself (C), before the close: the test for "a direct line of the file the door
   carries out" is `replay_line_of_door()`, the sheet the place shows here is read from the
   place's own context, and the rule is three small procs of `src/xschem.tcl`. A Waveforms
   window standing at that place here stops the line as well (the sentence says `a
   Waveforms window`). The other way (the trial's): the whole test in Tcl, the level handed
   over by the line.
2. **A place that is not open here is not asked about.** The close's own older sentence
   stands (`closed no tab or window (no tab or window of that name is open)`), and the
   replay stops as it did. The other way: the new sentence there too.
3. **Which file shows the sign.** Every file the door reads during one outermost replay (the
   log itself, and a file that a line of it gives to the door); once one shows a Waveforms
   window, every close line of that replay is asked. The file read is the one the door
   reads (for a log that is still written: its first bytes). The other way: the outermost
   file alone.
4. **How the stop is said.** The door's own stop line (`# replay STOPPED in {<log>}: ...`)
   with the Command window in front, and the short line `The replay stopped at a close
   line; see the Command window`, said one idle moment after the door's end sentence, so
   that the count of passed lines does not stand in its place. The other way: a sentence
   of its own in the Command window (the trial's).
5. **Two untitled sheets count as the same sheet** for a close line, as they do for the
   finder.
6. **The finder: the name wins where the window of that name shows the line's sheet**, also
   where a second window shows the same file. The other way: two windows with the file
   stop the replay whatever the name.
7. **The first hand of the report, given again, stops with the close line's sentence and
   asks NO box** (rows `B2`, `B3`). The brief's words for that hand were "the box, and on
   Cancel the stop". Its log shows a Waveforms window and its place is another window here
   than the log named, so the door's question (the second point) answers before the
   close's own box is reached: nothing is closed and no unsaved work goes. The box and the
   stop on Cancel are held where the close is carried out: row `B1` (a log with no
   Waveforms window) and rows `B7` to `B9` (a log with one, the place being the window the
   log named; `B9`: answered OK as in the session, the replay ends as the session did).
8. **The other three ways of a forced close line have rows too** (`B10` a sourced file,
   `B11` a procedure that a line of a replayed file calls, `B12` an idle moment), beside the
   three the brief asked for (`B4`, `B5`, `B6`).
9. **The stamp of issue 2358 is `claim=partial`, `open=6`**: three of its four lines are
   cured, the fourth is not built. The other way: `claim=fixed` with the fourth as a Limit.
10. **Row `VCb` of issue 2313's suite is reworded, not re-pinned.** Its name says that it is
    the stand-in's own case; what it expects is unchanged.
11. **Part 4 of this receipt is kept as the first pass's record**, with a note at its head
    that names what is no longer in the tree, and its merge note corrected. The other way:
    every sentence of it rewritten.
12. **The descent Limit is left as a stop.** A window closed while it shows another sheet
    than its last window's line named (a descent, a load) stops the replay in a log that
    shows a Waveforms window. Telling the windows apart by what the log's lines made of
    them, and not by the sheet, would let that close through; it is not built: the point
    as worded compares the sheet, and a file that a line gives to the door could shuffle
    the places unseen.

## Gaps I know of (what I did not drive)

Door by door, what I did not drive in the user's form:

- **The user's screen.** Every row ran on a private Xvfb with openbox. Keys and the pointer
  are the X server's own (`tests/headless/real_keys.py`): Ctrl-n, Shift-Tab, Return and
  Escape at the boxes. Nothing was looked at on the Windows X server or on Xwayland.
- **A window's corner** is the window manager's own request evaluated (`wm protocol <top>
  WM_DELETE_WINDOW`), not a click on the decoration. The tab bar's `+` is `.tabs.add
  invoke`. A line typed in the Command window is `ciw_type` after the real pointer and the
  keyboard were brought to the window it is for.
- **The menus.** File > `Close schematic`, the tab menu's `Close tab`, Ctrl-w and File >
  `Quit Xschem` were driven in the first pass for the answered close; their rows went out
  with it and no menu was driven again in this pass. That an answered close writes the
  line it wrote is held at one door (the corner of a window not in front, rows `B2`, `B7`)
  and, for the other doors, by `git diff 9b493e7ff` showing no change in `destroy_window()`
  and `destroy_tab()` beyond the Waveforms window's own close, and by rows `C3`, `C4` of the
  tab bar's suite being green as they were.
- **An older log with a real run.** Row `P3` is a log written by hand in the words the code
  before wrote (a wire, `ase::ui::do_run <name>`, the second window, the engine's close
  line). No session with a real simulation was made on a build of the code before; at the
  replay the run's line says that no such session is open and goes on.
- **The Waveforms window** is a real one (`wviewer::open` with a results file, as a run's
  end opens it), brought up by a script's steps, not by a run.
- **The sentence's cure** (`Close the window the session closed yourself, then give the
  lines after this one by hand`) was not followed through by a hand.
- **A close line of a TAB at the replay's door** in a log that shows a Waveforms window: not
  driven (rows `P` are windows; row `B5` is a typed line for a tab; the hook is the same
  code for both).
- **A Waveforms window standing at the close line's place here**, and **two untitled
  sheets**: the proc was called alone in a plain `tclsh` (it stops, with `a Waveforms
  window` in its sentence; it lets the close of an untitled sheet go); not in an xschem.
- **A file that a line of the log gives to the door** (the sign and the places across two
  files): read, not driven.
- **The Limits `a stop that was not needed`** (a window closed with no line of work before
  it, or after a descent or a load): read from the code, not driven.
- **Without a display** nothing of this pass is asked (`has_x`); row `X1` alone runs there.
- **The whole regression** was not run (the driver's gate).

## Findings

### F1 MEDIUM, older, a Limit (not cured): after a Waveforms window took a place, a close of a schematic window made after it still stops the replay

The close line names a place. In the usual session (a run opens the Waveforms window, then
a second window or tab is made) that place is another one in a fresh xschem: where it is
not open the replay stops with the older `closed no tab or window`, where it is another
window it now stops with the new sentence (rows `P2`, `B3`). Nothing is closed wrongly any
more, and the replay does not go on as its session did. Finding the window to close by its
sheet is the piece the issue file names under its own heading and its Open 6.

### F2 LOW, made by this pass, a Limit (read, not driven): a stop that was not needed

In a log that shows a Waveforms window, the close of a window that no window's line of the
log named (opened and closed with no line of work in between), or that shows another sheet
than its last line named (a descent, a load), stops the replay also where the place is the
same window here. The second point as worded compares the sheet; card 12 says what the
other way is and why it is not built.

### F3 LOW, older, beside the item (not touched): the reason of a stopped close line names a tab where the place is a window

With the tabs on, a close line of a separate WINDOW that is not in front, whose box is
answered Cancel, stops the replay with `closed no tab or window (the tab of that name is
not in front)`: the place is a window, and the reason is the Cancel (row `B8` holds the
sentence as it is; the words are those of the `new_schematic` branch at `9b493e7ff`).

### F4 LOW, a fact for the driver: the engine names the window in front before a close line of another window

A window closed by its corner while another is in front writes that other window's line
(`xschem new_schematic switch .drw tb.sch sheet`) and then the close line (row `B7`'s log,
`o4r/why_1.txt`, `b7/s`). So at a replay such a close line is met with its place not in
front, as in the session.

## What the driver must decide

1. **Card 7.** The first hand of the report, given again, stops with the close line's
   sentence and asks no box (rows `B2`, `B3`), where the brief's words were "the box, and
   on Cancel the stop". The box and the stop on Cancel are held by rows `B1`, `B8`; the
   answer OK as in the session by row `B9`. Accept, or say that the close's own box is to
   come first.
2. **F2 / card 12.** A window closed after a descent or a load, or with no line of work
   before it, stops the replay in a log that shows a Waveforms window. Leave it a Limit,
   or have the windows told apart by what the log's lines made of them.
3. **Card 9.** The stamp of issue 2358 reads `claim=partial`, `open=6`.
4. **F3.** The older reason `the tab of that name is not in front` for a window whose box
   was answered Cancel: leave, or a number of its own. Row `B8` holds the words as they are.
5. **F1.** The close of a window made after the Waveforms window still stops the replay
   (now safely). It is the piece named under the issue file's own heading and its Open 6.

## The runs on the copy as it stands

```
disp | PASS     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: ALL PASS (43 checks) | 11:28:15
nogui | PASS     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: ALL PASS (2 checks) | 11:28:15
logdir | PASS     | test_a_replay_goes_on_where_its_session_went_on_2358 run 1/1  RESULT: ALL PASS (43 checks) | 11:30:12
nogui | PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (838 checks) | 11:30:25
disp | PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (923 checks) | 11:31:04
logdir | PASS     | test_startup_quiz            run 1/1  RESULT: ALL PASS (923 checks) | 11:31:46
BATCH-END 11:31:46
nogui | PASS     | test_wave_snap               run 1/1  RESULT: ALL PASS (64 checks) | 11:40:33
disp | PASS     | test_wave_snap               run 1/1  RESULT: ALL PASS (106 checks) | 11:40:35
disp | PASS     | test_window_line_at_change_of_front_2313 run 1/1  RESULT: ALL PASS (74 checks) | 11:41:06
nogui | PASS     | test_wave_close_tab_asks_2306 run 1/1  RESULT: ALL PASS (9 checks) | 11:41:07
disp | PASS     | test_wave_close_tab_asks_2306 run 1/1  RESULT: ALL PASS (57 checks) | 11:41:53
nogui | PASS     | test_held_click_in_scope_close_tab_beside_viewer_2328 run 1/1  RESULT: ALL PASS (15 checks) | 11:41:55
disp | PASS     | test_held_click_in_scope_close_tab_beside_viewer_2328 run 1/1  RESULT: ALL PASS (26 checks) | 11:42:04
disp | PASS     | test_form_given_up_is_no_live_line_2329 run 1/1  RESULT: ALL PASS (57 checks) | 11:43:25
nogui | PASS     | test_log_ends_as_session_2241 run 1/1  RESULT: ALL PASS (10 checks) | 11:43:26
disp | PASS     | test_log_ends_as_session_2241 run 1/1  RESULT: ALL PASS (10 checks) | 11:43:27
nogui | PASS     | test_log_lines_replay_as_the_session_went_2232 run 1/1  RESULT: ALL PASS (9 checks) | 11:43:28
disp | PASS     | test_log_lines_replay_as_the_session_went_2232 run 1/1  RESULT: ALL PASS (8 checks) | 11:43:29
nogui | PASS     | test_close_schematic_ok_writes_discard_line_2231 run 1/1  RESULT: ALL PASS (4 checks) | 11:43:30
disp | PASS     | test_close_schematic_ok_writes_discard_line_2231 run 1/1  RESULT: ALL PASS (3 checks) | 11:43:31
disp | PASS     | test_tab_bar_doors_write_their_lines_2292 run 1/1  RESULT: ALL PASS (49 checks) | 11:43:46
nogui | PASS     | test_replay_end_sentence_names_each_kind_2299 run 1/1  RESULT: ALL PASS (6 checks) | 11:43:46
disp | PASS     | test_replay_end_sentence_names_each_kind_2299 run 1/1  RESULT: ALL PASS (6 checks) | 11:43:47
disp | PASS     | test_close_other_window_1720 run 1/1  RESULT: ALL PASS (137 checks) | 11:44:01
nogui | PASS     | test_wave_grid               run 1/1  RESULT: ALL PASS (525 checks) | 11:44:04
disp | PASS     | test_wave_grid               run 1/1  RESULT: ALL PASS (782 checks) | 11:44:14
nogui | PASS     | test_replay_door_asks_once_over_unsaved_work_2240 run 1/1  RESULT: ALL PASS (7 checks) | 11:44:15
disp | FAIL     | test_replay_door_asks_once_over_unsaved_work_2240 run 1/1  RESULT: 1 FAILED (43 passed) | 11:44:21
nogui | PASS     | test_typed_replay_asks_at_quit_line_2229 run 1/1  RESULT: ALL PASS (4 checks) | 11:44:21
disp | PASS     | test_typed_replay_asks_at_quit_line_2229 run 1/1  RESULT: ALL PASS (21 checks) | 11:44:22
nogui | PASS     | test_last_tab_close_empties_undo_2002 run 1/1  RESULT: ALL PASS | 11:44:23
disp | PASS     | test_last_tab_close_empties_undo_2002 run 1/1  RESULT: ALL PASS | 11:44:24
nogui | PASS     | test_exit_without_display_keeps_autosave_2173 run 1/1  RESULT: ALL PASS (13 checks) | 11:44:24
disp | PASS     | test_exit_without_display_keeps_autosave_2173 run 1/1  RESULT: ALL PASS (2 checks) | 11:44:25
nogui | PASS     | test_replayed_quit_line_asks_2169 run 1/1  RESULT: ALL PASS (13 checks) | 11:44:26
disp | PASS     | test_replayed_quit_line_asks_2169 run 1/1  RESULT: ALL PASS (32 checks) | 11:44:33
nogui | PASS     | test_tab_line_that_makes_none_stops_replay_2252 run 1/1  RESULT: ALL PASS (12 checks) | 11:44:35
disp | PASS     | test_tab_line_that_makes_none_stops_replay_2252 run 1/1  RESULT: ALL PASS (38 checks) | 11:44:44
nogui | PASS     | test_wave_delete_keeps_windows_2221 run 1/1  RESULT: ALL PASS (4 checks) | 11:44:45
disp | PASS     | test_wave_delete_keeps_windows_2221 run 1/1  RESULT: ALL PASS (76 checks) | 11:45:00
nogui | PASS     | test_wave_keep_selected_2161 run 1/1  RESULT: ALL PASS (7 checks) | 11:45:00
disp | PASS     | test_wave_keep_selected_2161 run 1/1  RESULT: ALL PASS (84 checks) | 11:45:15
nogui | PASS     | test_run_from_session_keeps_windows_2122 run 1/1  RESULT: ALL PASS (1 checks) | 11:45:16
disp | PASS     | test_run_from_session_keeps_windows_2122 run 1/1  RESULT: ALL PASS (10 checks) | 11:45:54
nogui | PASS     | test_menu_tick_value_in_log_2327 run 1/1  RESULT: ALL PASS (6 checks) | 11:45:55
disp | PASS     | test_menu_tick_value_in_log_2327 run 1/1  RESULT: ALL PASS (40 checks) | 11:46:05
nogui | PASS     | test_wave_tabs               run 1/1  RESULT: ALL PASS (56 checks) | 11:46:05
disp | PASS     | test_wave_tabs               run 1/1  RESULT: ALL PASS (177 checks) | 11:46:07
nogui | PASS     | test_wave_subwindows         run 1/1  RESULT: ALL PASS (302 checks) | 11:46:08
disp | PASS     | test_wave_subwindows         run 1/1  RESULT: ALL PASS (610 checks) | 11:46:43
disp | PASS     | test_wave_viewer             run 1/1  RESULT: ALL PASS (538 checks) | 11:47:14
disp | PASS     | test_close_button_quits_1997 run 1/1  RESULT: ALL PASS (15 checks) | 11:47:16
nogui | PASS     | test_quit_asks_first_1978    run 1/1  RESULT: ALL PASS (23 checks) | 11:47:18
disp | PASS     | test_quit_asks_first_1978    run 1/1  RESULT: ALL PASS (38 checks) | 11:47:23
nogui | PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (85 checks) | 11:47:24
disp | PASS     | test_ase_saved_results_1705  run 1/1  RESULT: ALL PASS (98 checks) | 11:47:26
nogui | PASS     | test_registered_banner_1626  run 1/1  RESULT: ALL PASS (10 checks) | 11:48:03
nogui | PASS     | test_issue_stamp             run 1/1  RESULT: ALL PASS (102 checks) | 11:48:12
nogui | PASS     | test_home_isolation          run 1/1  RESULT: ALL PASS (123 checks) | 11:48:54
nogui | PASS     | test_fluid_capture_1817      run 1/1  RESULT: ALL PASS | 11:49:01
disp | PASS     | test_fluid_capture_1817      run 1/1  RESULT: ALL PASS | 11:49:10
nogui | PASS     | test_no_untitled_litter      run 1/1  RESULT: ALL PASS (30 checks) | 11:49:19
disp | PASS     | test_no_untitled_litter      run 1/1  RESULT: ALL PASS (31 checks) | 11:49:30
nogui | PASS     | test_ase_run_entries_write_run_line_2194 run 1/1  RESULT: ALL PASS (5 checks) | 11:49:35
disp | PASS     | test_ase_run_entries_write_run_line_2194 run 1/1  RESULT: ALL PASS (5 checks) | 11:49:48
nogui | PASS     | test_replay_holds_editor_simulate_and_netlist_2298 run 1/1  RESULT: ALL PASS (2 checks) | 11:49:48
disp | PASS     | test_replay_holds_editor_simulate_and_netlist_2298 run 1/1  RESULT: ALL PASS (13 checks) | 11:49:51
nogui | PASS     | test_new_tab_door_writes_its_line_2171 run 1/1  RESULT: ALL PASS (8 checks) | 11:49:52
disp | PASS     | test_new_tab_door_writes_its_line_2171 run 1/1  RESULT: ALL PASS (8 checks) | 11:49:53
nogui | PASS     | test_block_tab_closes_without_a_word_2077 run 1/1  RESULT: ALL PASS (18 checks) | 11:49:53
disp | PASS     | test_block_tab_closes_without_a_word_2077 run 1/1  RESULT: ALL PASS (21 checks) | 11:49:55
nogui | PASS     | test_key_setting_value_in_log_2327 run 1/1  RESULT: ALL PASS (2 checks) | 11:49:55
disp | PASS     | test_key_setting_value_in_log_2327 run 1/1  RESULT: ALL PASS (42 checks) | 11:50:30
nogui | PASS     | test_short_line_where_you_look_2321 run 1/1  RESULT: ALL PASS (7 checks) | 11:50:31
disp | PASS     | test_short_line_where_you_look_2321 run 1/1  RESULT: ALL PASS (40 checks) | 11:50:32
disp | PASS     | test_replayed_second_view_asks_2297 run 1/1  RESULT: ALL PASS (9 checks) | 11:50:35
disp | PASS     | test_replay_door_writes_its_file_2294 run 1/1  RESULT: ALL PASS (40 checks) | 11:50:46
disp | PASS     | test_replayed_quit_box_takes_keyboard_2227 run 1/1  RESULT: ALL PASS (16 checks) | 11:51:21
BATCH-END 11:51:21
issue_stamp rc=0 ISSUE-STAMP: ok (0 problems)
check_lists rc=0 quiz: complete=1 questions=641 dups= stray entries outside the lists: 0 
FINAL-END 11:51:24
```

The first block is the new suite and the quiz suite on three arms (`o4r/arms.verdict`), the
second the family runs, each suite on the arms it is registered for (`o4r/list_fam.txt`,
72 runs, outputs `o4r/fam_<suite>_<arm>.out`), the third the fences. All of it ran on the
copy as it stands (the mutants ran between the first and the second block; the files were
put back, compared and the copy built again before the second block).

**Every non-PASS, by name:** `test_replay_door_asks_once_over_unsaved_work_2240` on the
display arm, row `C1`, once (`RESULT: 1 FAILED (43 passed)`): after the door's box was
answered `No` by a real click, the keyboard was on `.drw` and not in the Command window's
line. Two more runs of that suite on that arm right after the others were green (`o4r/rerun.verdict`):

```
run 2 | PASS     | test_replay_door_asks_once_over_unsaved_work_2240 run 1/1  RESULT: ALL PASS (44 checks) | red:  | 11:54:21
run 3 | PASS     | test_replay_door_asks_once_over_unsaved_work_2240 run 1/1  RESULT: ALL PASS (44 checks) | red:  | 11:54:27
RERUN-END 11:54:27
```

The door's question over unsaved work answers before `replay_quit_arm` is reached, so no
line of this pass runs in that row; the first pass's runs of it were green. A red seen once
is still a red: it is the driver's to gate again.

The suite's whole output through `tests/headless/gated_xschem.sh` on two arms, with the
gate's own rule (`tests/banner_rule.tcl`) over it (`o4r/banner.verdict`):

```
nogui rc=0
disp rc=0
nogui banner_complete 1 banner_died 0 OVERALL: {OVERALL: ok (2 checks)}
disp banner_complete 1 banner_died 0 OVERALL: {OVERALL: ok (43 checks)}
BANNER-END 11:56:25
```

`check_lists.tcl`: `hcases: 614 entries`, `dcases: 608 entries`, `dups=0`, `quiz:
complete=1 questions=641`, `stray entries outside the lists: 0` (`o4r/check_lists.out`); no
list changed in this pass.

## About my own runs

- The clock: begun 09:55:13. Until 10:13:00 the edits (18 minutes). From 10:13:00 the first
  start (the build) stood at the guard under the HOLD file: `ok_to_run: waited 4200 s`
  (70 minutes; the papers, the rows and the scripts of this pass were written meanwhile,
  blind). The build began 11:23:00; the last run ended 11:56:25. No other start waited at
  the guard.
- Blind rows: the first run after the hold had 41 of 43 rows green; two expectations of
  mine were wrong (`P4`: the short line of a window is its own line of the pointer's place
  where the replay said nothing; `B8`: the older reason's words, finding F3). No source
  line was changed after the first build.
- Every start went behind `ok_to_run.sh`, niced, one process tree at a time, on a private
  display (`AUDIT_DISPLAY=private`, `DISPLAY` unset); `TMPDIR=/home/analog/t15/o4`, left
  empty. No `kill`. No commit, no push, `NUMBERING.md` untouched.
- Two linked worktrees were made and removed, one after the other, both as
  `/home/analog/g15o4c` (`git -C /home/analog/dev/xschem-claude worktree add --detach ...
  9b493e7ff`, `... worktree remove --force ...`; `df -h /mnt/c`: 180G free before each):
  the code before, and the part as it stood when this pass began. `/home/analog/g15o4b`
  was not touched.
- `/tmp/Xschem.log*`: the newest is of `18 23:57:57`, as before the pass. No `*~.sch` in
  the copy (`git status --short`). The copy holds 17 changed files and one new suite and
  one new issue file, uncommitted on `9b493e7ff`.
- `pass.diff` was made by `o4r/passdiff.sh` (each of the nineteen files against its copy in
  `O/p11/before/`).
- Files of this pass (`pass.diff`, thirteen): `src/scheduler.c`, `src/xinit.c`,
  `src/xschem.h`, `src/xschem.tcl`, `src/startup_quiz_bank.tcl`,
  `doc/xschem_man/developer_info.html`, the issue files 2306, 2313 and 2358, this receipt,
  the suite, `tests/headless/test_tab_bar_doors_write_their_lines_2292.tcl`,
  `tests/headless/test_window_line_at_change_of_front_2313.tcl`. Against `9b493e7ff` the
  copy holds 17 changed files (`git diff --stat 9b493e7ff`) and the two new files.
- My own work: 18 minutes before the hold and 35 after it (11:23 to 11:58), 53 of the 90;
  the wait at the guard was 70 minutes.

# Part 4, third pass: stopped at the safety question of its first point; nothing is built (issue 2358)

The brief of this pass (`/home/analog/gbs15/R15/prompts/O4r3.md`) asked for four things and,
inside the first, a question to answer from the code before building: is there a door that
closes a window that is not in front with no window's line above the close? "If there is
one, STOP and hand back with it: nothing is built then." There is one. Nothing of the four
points is built; the nineteen files of the part compare equal with their copies in
`/home/analog/gbs15/R15/O/p13/before/`, and this section is the pass's only change
(`/home/analog/gbs15/R15/O/p13/pass.diff`). Records: `/home/analog/gbs15/R15/O/p13/o4r3/`.

## The door

**The window manager's close button of a window that is not in front.** `destroy_window()`
(`src/xinit.c`) writes the close line with the context of the window that goes lent to it
(`log_front_loan()`), and `log_front_due()` (`src/util.c`) writes a window's line before a
live line only where the log's window (`log_front_ctx`) is not the window in front; for a
lent close the window in front is the lender. So where the session's last line was a line
of the window in front, the close line of the OTHER window is written with nothing above
it: the hand never went to the window it closed. Seen in three logs besides the code: the
sessions of rows `P1` and `B2` (`O/p11/o4r/why_1.txt`, `p1/s`: `xschem load {t3.sch}` /
`xschem wire` / `xschem save` / `xschem new_schematic destroy .x2.drw`), the second
reader's session with a real click on the button
(`/home/analog/gbs15/R15/Ov/p11/user/logs/p1w_b.sessionlog`: `create_window {}` / `load
{three.sch}` / `wire` / `destroy .x2.drw`), and this pass's probe below.

The other doors the brief names do write the line, read in `log_front_due()` and its
callers and seen in rows of the suite, not driven again in this pass: a key or a typed
line in the window (a live line of a window that is not the log's window gets its window's
line first: rows `N1`, `B7`), a click in it (the same path: `xschem select_at` asks
`log_front_due()` itself), the tab bar and the tab's key (a tab is closed in front, and its
change writes the tab's line: `tab_line_log`, row `N7`), Alt-Tab and then a key (the key is
an event of that window's drawing area, the path of a key).

## Why the cure of the first point is not safe with it

The cure reads a close line that stands above every sign by its name. That is the loss of
the second point again where three things meet: (1) a place was taken by a Waveforms window
that wrote no line (an ASE-L state opened by hand takes the place `.x1.drw` and the log
holds no line of the opening: the closing read's sessions `t_iiin_*`,
`/home/analog/gbs15/R15/Ov/c4/tmpdir_logs/L_t_iiin_b`; the suite's own Waveforms window,
opened by a script's steps, is the same); (2) a third window was made from the second
(Ctrl-n pressed in it), so no hand's change of front wrote a window's line; (3) the second
was closed by its corner while the third is in front, and the session's first sign comes
later. The close line then names `.x2.drw`, which is the THIRD window in a fresh xschem.

Measured with a probe made of the suite's own harness (real keys Ctrl-n, the corner as the
window manager's request, a private display; `o4r3/probe_suite.tcl`, started as a temporary
file of `tests/headless/` and removed; `o4r3/probe.verdict`, `o4r3/why_probe.txt`):

```
the session's log:  xschem wire 400 400 500 400
                    xschem new_schematic create_window {}
                    xschem load {t2.sch}
                    xschem wire 0 100 100 100
                    xschem save
                    xschem new_schematic create_window {}
                    xschem load {t3.sch}
                    xschem wire 0 100 100 100
                    xschem save
                    xschem new_schematic destroy .x2.drw
                    xschem new_schematic switch .drw tb.sch sheet      <- the first sign
                    xschem wire 300 300 400 300
                    xschem new_schematic switch .x3.drw t3.sch sheet
                    xschem wire 0 200 100 200
the session's end:  places 2 front t3.sch ... {tb.sch:2:{R1}:{}:1 t3.sch:2:{R3}:{}:1}
given again, the copy as it stands:  stops at the close line with thing 4's sentence and
                    the short line; places 3 ... {tb.sch:1 t2.sch:1 t3.sch:1}: nothing closed
given again, the close line by its name (the sign not yet up at that line: replay_place_arm
replaced in that child by one that leaves ::replay_viewer_log at 0):
                    the close line CLOSED THE THIRD WINDOW with no word (it is saved), the
                    bench's wire was drawn, and the replay stopped three lines later at
                    `switch .x3.drw t3.sch sheet` (no window shows t3.sch);
                    places 2 ... {tb.sch:2:{R1}:{}:1 t2.sch:1:{R2}:{}:0}: the session kept
                    t3.sch and closed t2.sch, the replay kept t2.sch and closed t3.sch
```

With unsaved work in the third window its box would ask; saved, it goes with no word and
the lines after it land elsewhere or stop: the fourth finding of the first report.

## For the driver (not built, not a ruling)

A sign that stands where the place is TAKEN would make the first point's cure safe: the
line that point 14 (b) of the rulings names, or a word on the line that makes a window
after a Waveforms window took a place (as the word `sheet` on a window's line: the engine
knows it at that moment, `wave_viewer_was_open()`). Then `t_wr` and `t_nr` (no Waveforms
window yet when their window is made) carry no sign above their close, and the shape above
carries one. Either changes a line of the log in sessions with a Waveforms window only.
Points 2 and 3 (the two sentences) do not depend on this; point 4's Limits do.

## Cards

1. **The whole pass stopped**, not its first point alone: I read "nothing is built then"
   for the pass, so the two sentences and the Limits are not built either. The other way:
   points 2 and 3 built now, point 4 for the state as it stands.
2. **A probe was driven before stopping**, so that the door is measured and not only read:
   one temporary file of `tests/headless/` made from the suite (its helpers, one session,
   two replays), started once on the display arm behind the guard and removed; it is no
   row of the suite.
3. **This section is written although nothing is built**: the hand-back is twelve lines.

## About my own runs

- The clock: begun 13:18:10, the probe started 13:24:54 and ended within the minute; no
  start waited at the guard; no build (no source line changed), no suite, no fence: the
  tree is as the closing read left it. One process tree, niced, a private display,
  `TMPDIR=/home/analog/t15/o4` left empty. No `kill`, no commit.
- Not driven: the same shape with an ASE-L state opened by hand in place of the suite's
  Waveforms window (taken from the closing read's logs); a real click on the window
  manager's button (taken from the second reader's log); the other doors of the question
  (read in the code and in rows of the suite).


# Part 4, fourth pass: the close-line check on the log's own evidence was written and measured, then taken back at the brief's safety clause (issue 2358)

The brief of this pass (`/home/analog/gbs15/R15/prompts/O4r4.md`) replaced the sign by a
rule on the log's own evidence: a close line of the door is refused ONLY where the last
window's line of the log for that place was carried to another place, found by its sheet;
everywhere else it is carried out by its name. It kept the clause of the third pass: "if
you find a shape where this rule closes a window that the code at 9b493e7ff did not close,
or drops or draws anything it did not, STOP and hand back with the probe." There is such a
shape (S, below). So the rule is NOT in the tree: the nineteen files of the part stand as
they stood when this pass began (they compare equal with
`/home/analog/gbs15/R15/O/p14/before/`), and this section is the pass's only change
(`/home/analog/gbs15/R15/O/p14/pass.diff`). What was written (the rule, its rows, the
papers) is kept whole in `/home/analog/gbs15/R15/O/p14/o4r4/attempt/` and
`o4r4/attempt.diff` (against the files as they stood), with its runs, so that a next pass
starts from it.

## The shape (S)

A Waveforms window took a place (`.x1`). A second window (`.x2.drw`): made, worked in,
saved, never come back to. A third (`.x3.drw`), and the hand goes away from it and comes
back, so the log holds its window's line `xschem new_schematic switch .x3.drw t3.sch
sheet`. Then the second is closed by the window manager's button while the third is in
front: `xschem new_schematic destroy .x2.drw`, with no window's line of `.x2.drw` anywhere
in the log.

In a fresh xschem the second window is `.x1.drw` and the third `.x2.drw`. The third's line
is found by its sheet at `.x2.drw`: the log has shown that the name `.x2.drw` is the
session's THIRD window here. The rule as briefed asks only whether the close line's own
place had a line carried elsewhere; `.x2.drw` had none, so the close is carried out by its
name and closes the third window. The code at `9b493e7ff` stops at the third's window's
line (no window of that name is open) and closes nothing; the copy as it stands stops at
the close line with its sentence.

Measured with a probe made of the suite's own harness (the session by real keys Ctrl-n and
typed lines, the button as the window manager's request, a private display; the copy built
WITH the rule for it; `o4r4/probe_suite.tcl`, started as a temporary file of
`tests/headless/` and removed; `o4r4/probe.verdict`, `o4r4/why_probe.txt`):

```
the session's log:  xschem wire 400 400 500 400
                    xschem new_schematic create_window {}
                    xschem load {t2.sch}
                    xschem wire 0 100 100 100
                    xschem save
                    xschem new_schematic switch .drw tb.sch sheet
                    xschem wire 300 300 400 300
                    xschem save
                    xschem new_schematic create_window {}
                    xschem load {t3.sch}
                    xschem wire 0 100 100 100
                    xschem new_schematic switch .drw tb.sch sheet
                    xschem wire 310 310 410 310
                    xschem save
                    xschem new_schematic switch .x3.drw t3.sch sheet
                    xschem wire 0 150 100 150
                    xschem save
                    xschem new_schematic destroy .x2.drw
                    xschem wire 0 200 100 200
the session's end:  places 2 front t3.sch ... {tb.sch:3:{R1}:{}:0 t3.sch:3:{R3}:{}:1}
given again, the rule as briefed (s/ra):  door answer 1, no box, no word;
                    places 2 front tb.sch ... {tb.sch:4:{R1}:{}:1 t2.sch:1:{R2}:{}:0}
                    the THIRD window was closed (it is saved: no box), the second stays
                    open, and the session's last wire of the third went into the bench
```

The same by a log written by hand for four windows (S4: here `.x1.drw` t2, `.x2.drw` t3,
`.x3.drw` t4; the log's `.x4.drw` is found at `.x3.drw`; then the log's `destroy
.x2.drw`): the rule as briefed closes the window with t3 where the session closed the one
with t2 (`q/qa`: `places 3 ... {tb.sch:0 t2.sch:0 t4.sch:2}`).

## Two rules that hold in S (tried in the probe's second xschems only, by replacing the two procs there; not built)

- **VB**: a close line is also refused where ANOTHER place of the log was found at the
  close line's place. In S it stops, the three windows stay
  (`s/rb`). In S4 it does not: the close line's place is no place another was found at,
  and the window with t3 is closed as by the rule as briefed (`q/qb`).
- **VC**: once any window's line of the log was found at another place, a close line is
  carried out only for a place whose own last window's line went by its name. In S and in S4 it stops and every window stays (`s/rc`,
  `q/qc`).

Either is a few lines in `replay_place_named` and `replay_close_line_place`. VC stops one
shape more than is needed: after some window's line was found elsewhere, the close of a
window made BEFORE the Waveforms window took its place (its name is the same here) that no
window's line of its own named.

## What was written and how it ran (kept in `o4r4/attempt/`, not in the tree)

- `src/scheduler.c`, the hook of the `new_schematic` branch of `xschem_cmds_n()`: a window's
  line of the door tells `replay_place_named` the place it was carried to (`switch_by_sheet`
  or its own name); a close line whose place is open here asks `replay_close_line_place
  <place>`. `src/xschem.tcl`: `replay_place_named <place> <sheet> <to>` keeps `{sheet to}`
  only for a place carried elsewhere and forgets it at a later line by its name;
  `replay_close_line_place` raises for a place that has an entry, with the sentence that
  names the session's sheet and the place it stands at here; `replay_place_arm` and
  `replay_viewer_log` are gone, the outermost door forgets the places by one line of
  `replay_quit_arm`. Lines of code against the files as they stood: `src/scheduler.c` 14
  added, 18 removed; `src/xschem.tcl` 9 added, 19 removed (comment lines not counted).
- Rows of the suite: `P2`, `P3` turned back (the close is carried out by its name, as at
  `9b493e7ff`); `B3` with the new sentence; new `P5` (a string whose second line begins
  `ase::`), `P6`, `P7`, `P8` (the closing read's three sessions, their lines), `P9` (a
  place whose line went by its name, a descent, its close), `P10` (found elsewhere, then
  by its name: closed), `P11` (found elsewhere, then a line of the place alone: refused).
- The first run of the suite with the rule built (display arm): `RESULT: ALL PASS (50 checks)`
  at its first run (`o4r4/stage_1.verdict`, `o4r4/why_1.txt`, `o4r4/disp_1.out`): every row
  written blind held, the descent included. The other arms, the six suites, the mutants and
  the red-first run were not started (the stop came first); their scripts are in `o4r4/`.
- The papers (issue 2358's thing 4 and Limits, issue 2306's sentence) were rewritten for
  the rule and are in `o4r4/attempt/` with the rest.

## A second thing the probe shows, older than this pass (the finder as it stands)

Shape T, the finder of the third thing as it stands in the tree: the log's `.x2.drw` is
found by its sheet at `.x1.drw`; then a line of that place ALONE (`xschem new_schematic
switch .x2.drw`, as the engine writes it where a window came in front as its key was
pressed: the closing read's `t_ivo2` has one), then a wire. The line of the place alone
goes by its name to the window of that name here, which is another window, and the wire is
drawn into ITS sheet, with no word: `t/ta`: `door raised 0 answer {1}`, `places 3 front
t3.sch ... {tb.sch:0 t2.sch:1:{R2}:{}:1 t3.sch:1:{R3}:{}:1}` (the session drew both wires
in t2). The code at `9b493e7ff` stops at the first line. This is not the close line's
rule; it is in the tree since the finder was built, and a line of the place alone after its
place was found elsewhere could follow the same entry (go where the place was found) or
stop.

## Cards

1. **The pass stopped at the clause and the tree was put back**, with the attempt kept
   aside whole. The other way: the rule left in the tree with VB or VC added.
2. **The probe measures the built rule itself** (the copy was built with it for the
   probe's run and built back after), and two other rules by replacing two procs in the
   probe's second xschems.
3. **Entries only for places carried elsewhere.** A place that has an entry is never
   closed by a line of the door, so "a close that is carried out forgets its place" has no
   line of code in the attempt; the third mutant asked for has nothing to take out (the
   one written in its place: a later line by its name does not replace the entry, which
   turns `P10`).
4. **A close line is asked about only where its place is open here**, so that the
   sentence's "is another window here" is true; a place that is not open keeps the older
   sentence.
5. **A line of the place alone is not told to the rule**: it names no sheet and goes by
   its name; an entry made before it stays, and the close is refused (row `P11`).

## About my own runs

- The clock: begun 13:32:40 under the HOLD file; the code, the rows, the papers, the scripts
  and the probe were written blind until the hold was lifted (the first start waited
  `3841 s` at the guard: 13:40 to 14:44). The build with the rule ended 14:44:40, the suite
  14:46:34, the probe 14:46:42. Then the nineteen files were put back as they stood
  (`o4r4/revert.sh`; `o4r4/revert.verdict`: 0 files differ from `O/p14/before/`).
- **The binary of the copy is still the one built with the rule.** The build after the
  put-back and one run of the suite on the display arm are queued behind the guard
  (`o4r4/revert.sh`, started 14:47), and a new HOLD file stands since about 14:47: they
  run when it is lifted and write `REVERT-END` into `o4r4/revert.verdict`. Until that line
  is there, nothing is to be started in `/home/analog/g15o4` (the hook in the binary calls
  `replay_place_named` with three words, the proc of the tree takes two), and the first
  thing to do there is to read that file.
- Every start went behind `ok_to_run.sh`, niced, one process tree at a time, on a private
  display, `TMPDIR=/home/analog/t15/o4` (empty). No `kill`, no commit. No worktree was made.
- Not driven: shape S with a real ASE-L state and a real click on the window manager's
  button (the Waveforms window is the suite's, the button is the window manager's request
  evaluated); S4 and T are logs written by hand; the rule's other arms, mutants and
  red-first run.

# Part 4, fifth pass: the finder out; one rule for every line that names a window after a passed line (issue 2358)

The driver's rule of point 29 (rulings15_O4.md), with the three amendments of points 32 to
34 that came while it was written, is built in `/home/analog/g15o4` on top of the files as
they stood (kept in `/home/analog/gbs15/R15/O/p15/before/`; the pass's change is
`O/p15/pass.diff`; its scripts and outputs are in `O/p15/o4r5/`). No commit.

## What is built, by name

- `src/scheduler.c`, the `new_schematic` branch of `xschem_cmds_n()`: the finder is out
  (the block that looked for the one window that shows a line's sheet, `switch_by_sheet`,
  and its `new_schematic()` call to another place), and the close line's hook with it. In
  their place ONE hook: a line of the door whose sub-word is `switch` (not `previous`),
  `switch_no_tcl_ctx`, `destroy` or `detach` is shown to `replay_place_line()` (a new
  static helper beside `replay_line_of_door()`), which calls the Tcl proc of the same name.
  For a window's line (`switch <place> <file> sheet`) the hook counts, over every tab and
  window, the ones that show the line's sheet (a never-saved sheet for a never-saved
  sheet, `is_untitled_basename()`; a Waveforms window shows none) and whether the place of
  the line's name is one of them. Issue 2232's fence after it is as at `9b493e7ff`.
- `src/scheduler.c`, `replay_order_line()` (new, static, before `xschem_cmds_d()`): called
  from the `exit` branch (every form but the quit line `closewindow force`), from `xschem
  destroy_all`, from `xschem new_schematic destroy_all` and `switch previous`, and from
  `xschem switch previous`. The short form `xschem switch <place>` is shown to
  `replay_place_line()` as a line of a place alone.
- `src/xschem.tcl`: `replay_place_line` and `replay_order_line` (new), the state
  `replay_places` (the proven places) and `replay_passed`; `replay_line_passed` raises the
  flag; `replay_quit_arm` forgets both at the outermost door; `next_tab` and `prev_tab`
  call `replay_order_line` first. Out: `replay_place_arm` (the reading of the file for a
  sign), `replay_viewer_log`, `replay_place_named`, `replay_close_line_place`.
- `src/wave_viewer.tcl`, `wviewer::close_line` (new) and `src/xinit.c`, `destroy_window()`:
  the engine calls it where it closes a Waveforms window, and it writes `wviewer::close
  <name>`; `wviewer::close` leaves the name for it while the window goes
  (`wviewer::going`); `wviewer::close_window_go` writes no line any more. One place for
  every road (point 33).

## The size in `src/`

Counted with `diff` against the files as they stood when this pass began (`O/p15/before/src/`):
`src/scheduler.c` +67 -72, `src/xschem.tcl` +46 -43, `src/wave_viewer.tcl` +12 -12, `src/xinit.c`
+3 -3, `src/util.c` +2 -2 (a comment), `src/startup_quiz_bank.tcl` +1 -1 (the tip's proof names
the new writer): **131 lines added, 133 removed**. That holds the three amendments and the short
form `xschem switch`; the rule of point 29 alone stood at +110 -114 in the two files before they
were added. So the copy is smaller in `src/` than it stood, by two lines.

## The passed points (where PASSED is raised)

One place raises it, `replay_line_passed`, and two callers reach it:

1. `wviewer::marker <name> ...` called at the top where that Waveforms window is not open;
2. `wviewer::close <name>` called at the top where that Waveforms window is not open.

Looked for others where this piece goes on and `9b493e7ff` stopped, and found none that is
not one of these two by the log's own line: the session's marker (it was `xschem
graph_marker add_at ...`, refused on the read-only viewer) is now line 1; the session's
close of a Waveforms window by any road (it was the engine's `xschem new_schematic destroy
<the viewer's place>`, at which the replay stopped or closed the schematic window of that
name) is now line 2, since `wviewer::close_line`. The viewer's other lines (`FAM` of the
suite) went on at `9b493e7ff` too and raise nothing. A window's line with the word `sheet`
is read by `9b493e7ff` as a line with a draw word (`atoi("sheet")`), by its name with
issue 2232's fence: it goes on there exactly where it goes on here before a passed line.

## Every form of a line that names a window, and the hook that sees it

| line | written by | seen by |
|---|---|---|
| `xschem new_schematic switch <place> <file> sheet` | `log_front_due()` (util.c), `tab_line_log`, a click on a tab (`tab_by_hand`) | the hook of the `new_schematic` branch, as a window's line: it proves or does not; after a passed line carried only on proof |
| `xschem new_schematic switch <place> <file>` (no word: a session with no Waveforms window, a log of before) | the same writers | the same hook, as an other line: by its name before a passed line (issue 2232's fence), on proof after |
| `xschem new_schematic switch <place>` (the place alone) | `log_front_due()` where the window came in front inside its command; `tab_line_log 1` below the top level | the same hook, other line |
| `xschem new_schematic destroy <place>` | `destroy_window()`, `destroy_tab()` (xinit.c) | the same hook, other line; its place's proof is forgotten |
| `xschem new_schematic detach <place>` | the tab's menu (`xschem log_action "xschem new_schematic detach ..."`, xschem.tcl) | the same hook, other line; its place's proof is forgotten |
| `xschem new_schematic switch_no_tcl_ctx <place>` | no writer of the log (typed) | the same hook, other line |
| `xschem switch <place>` (the short form; it also takes a sheet's name) | no writer of the log (typed) | `replay_place_line()` from the `switch` branch, other line |
| `xschem exit`, `xschem exit force`, `xschem exit closewindow` | `tab_close_line`; the exit arm (the main window's close, a tab's close) | `replay_order_line()` from the `exit` branch |
| `xschem destroy_all [force]`, `xschem new_schematic destroy_all [force]` | no writer found | `replay_order_line()` |
| `xschem new_schematic switch previous`, `xschem switch previous` | no writer (the hand's door writes the place, `tab_by_hand`) | `replay_order_line()` |
| `next_tab`, `prev_tab` | no writer (the keys invoke the tab's button) | their first line calls `replay_order_line` |
| `xschem exit closewindow force` | the session's end | not seen: issue 2169's `replay_quit_line` asks as Quit does |
| `xschem new_schematic create ...`, `create_window ...` | the doors | not seen: they name no place that exists |
| `wviewer::...`, `ase::...` | the viewer, ASE-L | they name a key, no place |

Not seen by any hook, and written by no writer of the log I found (a hand can type them in
the Command window, which logs them as typed): `xschem fullscreen <window>`, `xschem
callback <window> ...`, `xschem callback_key_window <window>`, `xschem window_selection
<window>`, `xschem statusmsg -win <window>`, `xschem preview_window ... <window>`,
`xschem net_hilight_test_now` and `net_hilight_dump_pixmap` with a window. Found by a grep
of the command heads of `src/scheduler.c` for a window's path; not searched further.

## The argument, and what I did to break it

Before a passed line the hook returns without a word for every line (`replay_place_line`
returns where `replay_passed` is 0, after it has kept or forgotten the proof), and the
fence below it is the code of `9b493e7ff`: a line goes by its name or stops as there. One
difference stays from the first pass and is no window's matter: a window's line with the
word `sheet` is redrawn (`9b493e7ff` read the word as the draw word 0). After a passed
line every line the two hooks see is either carried out at the place of its own name with
a proof, or refused; no line is carried to another place (there is no call of
`new_schematic()` with another name than the line's left in the branch).

What I did to break it:

- Every row below was run on three builds: the copy as it is, the files as they stood when the
  pass began, and `9b493e7ff` itself (a linked worktree of my own, `/home/analog/g15o4c`,
  configured and built twice, removed; the reader's copy `/home/analog/g15o4b` was not started
  in). The table says what each did with each log.
- **I found no log where the rule closes a window, draws a line or drops a sheet that
  `9b493e7ff` does not.** In every row where the two differ the rule does LESS: it refuses a
  close, a line or an `xschem exit` that `9b493e7ff` carries out by the name.
- One sentence of the brief is not what the build of `9b493e7ff` does, and the rows show it:
  "what Before does with both logs (it stops at the passed line)". The line `wviewer::close
  <name>` of a window that is not open did nothing and said nothing at `9b493e7ff`, and the
  replay WENT ON by the names (rows `R5a` to `R11e` on that build: the door answers 1). It
  stopped there for the SESSION's own log, which at `9b493e7ff` held the engine's `xschem
  new_schematic destroy <the viewer's place>` at that point (rows `CM2`, `CC2` red there). So
  for the same LOG the comparison is: `9b493e7ff` carries out every later line by its name,
  the rule a subset of them. In row `R6` (the reader's ordinary shape) `9b493e7ff` closes the
  FIRST window where the session closed the one made last; the rule refuses.
- A passed marker (`wviewer::marker`) is the one point where `9b493e7ff` stops with the same
  log (`invalid command name`) and this piece goes on: every line after it is, by the letter,
  one that `9b493e7ff` does not carry out. That is the item itself (the first pass); what the
  rule adds is that from there on a line that names a window is carried out only on proof. A
  line that names no window acts on the window in front; I reasoned the front as the reader
  did (a hand's change of window after a line of a Waveforms window writes that window's
  line, because the writer never takes a Waveforms window for the front) and found no hole;
  not driven with real keys in this pass.

## The rows

The suite has 70 checks on the display arm (`--logdir` and `--nogui` below). Three builds:
NOW (the copy), STOOD (the files when the pass began, 36 red of 70), BASE (`9b493e7ff`, 35 red
of 70). "red" is the row's verdict on that build; what the build did with the log follows.

| brief's row | suite row | the log | NOW | STOOD | BASE (`9b493e7ff`) |
|---|---|---|---|---|---|
| 1 | `P6`, `P7`, `P8` | the three shapes of the closing read (their lines, this suite's sheets) | go through as their sessions | red: stopped at the close line | green: go through |
| 2 | `R2a` | shape S by its lines | stops at the third's window's line (`.x3.drw` not open), three windows kept, no wire after it | red: the finder went on, the third's wire was drawn, stopped at the close line | green: the same stop |
| 2 | `R2b` | S4 | stops at the window's line, four windows kept | red: went on by the finder, stopped at the close | green: the same stop |
| 2 | `P1`, `P2` | the real session of three windows, the second closed by its corner with the third in front (no window's line above the close) | the Limit that stays: the close goes by its name and closes the third | `P2` red: it stopped at the close line (its other sentence) | green (the same as NOW) |
| 3 | `R3a` | the reader's A-1, whole | stops at the first window's line whose name is not open; no second untitled window, no wire in another sheet | red: went on by the finder to the close of the other untitled window and stood at its `UNSAVED` box until the child's time ran out (row `Z` red with it: what that child left) | green: the same stop |
| 3 | `R3b` | after a passed line, a window's line of a never-saved sheet, two never-saved windows here | refused: `2 tabs or windows here show untitled.sch`; no wire | red: carried by the name, the wire drawn | red: carried by the name, the wire drawn (the same window here) |
| new (point 32) | `R10` | two never-saved windows visited in turn, no passed line | goes through, two wires in each | green | green |
| 4 | `R4` | a window's line whose name is another window here, a line of the place alone, a wire | stops at the first line, no wire anywhere | red: the first line found its sheet elsewhere, the line of the place alone went by its name and THE WIRE WAS DRAWN IN THE OTHER SHEET | green: the same stop |
| 5 | `R5a` | passed line; a window made, worked in, saved, closed at once | the close is refused, the window stays | red (it stopped too, with its other sentence) | red: carried out by the name (the right window here), the wire after it in the bench |
| 5 | `R5b` | the same with the window's line of it at its own name before the close | the close is carried out, the replay goes on | green | red only for the short line of the passed line: the same end |
| 6 | `R6` | run, plot, window C, the plot closed, window D, closed at once | refused at the close, C and D open | red (stopped, other sentence) | red: CLOSES C, where the session closed D; the wire after it in D |
| 7 | `R7a` | passed line, `xschem exit` in the main window, a second window open | refused, both sheets where they were | red: carried out, the second sheet taken into the main window, the wire drawn there | red: the same as STOOD |
| 7 | `R7b` | the same with no passed line | as `9b493e7ff`: carried out | green | green |
| 8 | `R8a` | a place proven, closed by its close line, the name used again, a passed line, a close of the name | refused: no proof is left (with the forgetting out, mutant `forget`, the close is carried out and the new window goes) | red (stopped, other sentence) | red: closes the new window |
| 8 | `R8b` | the same with a tab closed by its line and `xschem exit` | refused | red | red: closes the new tab |
| point 34 | `R11a` to `R11e` | passed line, three windows, then `switch .x1.drw` alone / `switch previous` / `xschem destroy_all` / `new_schematic destroy_all` / `next_tab` | each refused, nothing closed, no wire | red: each carried out | red: each carried out |
| 9 | `P5`; `P3`, `P6`, `P7` | a string whose second physical line begins `ase::`; logs with a run's line and no word `sheet` | nothing new stops: they go by their names | red (`P5` to `P9`, `P3`: the reading of the file for a sign stopped them or let them go another way) | green |
| point 33 | `CK1`, `CM1`, `CC1`, `CS1`, `CE1` (and their `..2`) | the Waveforms window gone by the key, the menu, the corner, a script's call, the engine's close of its place | ONE line `wviewer::close ms/tbv/s1` each, and given again it is passed with its note | `CS`, `CE` red: no line at all | red: the engine's line, or two lines |

Rows that turned from "the finder goes on" to "stops as before the item": `N2`, `N3`, `N4`,
`N5`, `N7`, `N8`, `N9`, `N10`, `B3` (red on STOOD, green on BASE except `N7` to `N9`, whose
SESSION halves are red there: no word `sheet`).

Arms of the copy: display ALL PASS (70 checks), `--logdir` ALL PASS (70 checks), `--nogui` ALL PASS
(2 checks: `X1`, `Z`).

## The mutants

Each applied to `src/xschem.tcl` alone, the suite on the display arm, the file put back
(`o4r5/mut/mutants.verdict`: `file as saved`).

| mutant | red rows |
|---|---|
| (a) `unique`: the uniqueness out of the proof | `R3b` (1) |
| (b) `passed`: the flag never raised | `R3b R5a R6 R7a R8a R8b R11a R11b R11c R11d R11e` (11) |
| (c) `forget`: the forgetting at a close line and at a line that goes by the order out | `R8a R8b` (2) |
| (d) `order`: the refusal of the lines that go by the order out | `R7a R11b R11c R11d R11e` (5) |

## Rows of other suites

Run on their registered arms (`o4r5/runs.verdict`, `runs2.verdict`, `runs3.verdict`), every one PASS at
the end:

- `test_window_line_at_change_of_front_2313` (display): first run 1 FAILED, row `VCa`: its
  stand-in for a Waveforms window, closed through the engine alone, now leaves the viewer's own
  line (`wviewer::close o2313`) where it left none: point 33 at work. The row's expected lines
  and the comment above it were turned; second run ALL PASS (74). Its row `VSb` is back at its
  text of `9b493e7ff` (the replay stops at the second window's line) and passes.
- `test_tab_bar_doors_write_their_lines_2292` (display, 49), `test_held_click_in_scope_close_
  tab_beside_viewer_2328` (15 and 26), `test_wave_close_tab_asks_2306` (9 and 57),
  `test_log_lines_replay_as_the_session_went_2232` (9 and 8),
  `test_replay_door_asks_once_over_unsaved_work_2240` (7 and 44): no row turned.
- Beyond the brief's list: `test_log_ends_as_session_2241` (10 and 10),
  `test_tab_line_that_makes_none_stops_replay_2252` (38),
  `test_replay_end_sentence_names_each_kind_2299` (6 and 6), `test_wave_snap` (106), and three of the suites that close a Waveforms window by a script's call and read a log:
  `test_menu_tick_value_in_log_2327` (40), `test_short_line_where_you_look_2321` (40),
  `test_run_from_session_keeps_windows_2122` (10).
- `test_startup_quiz` with no display: ALL PASS (838). `tclsh tests/headless/issue_stamp.tcl`:
  ok (0 problems). `check_lists.tcl`: no duplicate, no stray entry.

## Cards

Choices of my own beyond the brief and the rulings:

1. **A proof is forgotten when its close line is SHOWN, not when the close was carried out**,
   and all proofs at every line that goes by the order and is not refused (before it is known
   whether an `xschem exit` went through its questions). A forgotten proof can only refuse more.
2. **`detach`**: read in `detach_tab()` (xinit.c): the context is given a toplevel of its own
   and I found no change of its place name; the proof is forgotten at a `detach` line anyway.
3. **The short form `xschem switch <place>` and `xschem switch previous` are hooked too**
   (named by no ruling; found by a grep of the command heads): the same rule as the long forms.
4. **`xschem exit closewindow` (no `force`)** counts with the lines that go by the order; only
   the quit line `closewindow force` is left to issue 2169's question.
5. **After a passed line the three reasons of a window's line are one sentence of the piece**,
   said before issue 2232's fence; before a passed line the fence's own two sentences stand,
   as at `9b493e7ff`.
6. **A Waveforms window at the place of a window's line shows no sheet**: it never proves, and
   after a passed line the sentence says `shows a Waveforms window here`. Before a passed line
   as at `9b493e7ff` (its buffer is a never-saved sheet for the fence).
7. **`wviewer::close` leaves its window's name for the engine** (`wviewer::going(<place>)`,
   taken by `wviewer::close_line`): it forgets the window before the engine closes it.
8. **The two short lines**: `The replay stopped at a line that names a window` and `... that
   names no window`.
9. **A Limit added to the issue**: a key of the hand that runs `next_tab` or `prev_tab` at the
   top while a replay waits at a box is taken for a line of the log. Read, not driven.
10. **Rows**: `P10`, `P11` of the fourth pass's kept suite are replaced by rows `R`; `N3` to
    `N5`, `N7` to `N10` and `B3` turned to stops; issue 2313's bullet and its suite's row
    `VSb` are put back to their text at `9b493e7ff` (the replay stops there again).
11. **The size**: the three amendments and the short `xschem switch` were built inside the
    brief's clause (smaller than the copy stood); comments were shortened for it.

## About my own runs

- Every start went through `ok_to_run.sh`, niced, one process tree at a time, on a private
  display; no `kill` of any kind. The guard was held from the pass's start to 16:00; the build of
  the copy was the queued rebuild of the fourth pass, which built these sources when the guard
  lifted.
- The item's suite: display ALL PASS (70 checks), `--logdir` ALL PASS (70), `--nogui` ALL PASS
  (2). First run on the display arm: 2 FAILED (68 passed), both expectations of mine (`R5b`:
  the short line counts the passed line; `B3`: the second window's name is not open at its
  line), no code changed after it.
- NOT DRIVEN: the ASE-L window closed and a plot that drew nothing closed again (both call
  `wviewer::close <key>`, the script's road of row `CS1`; no ASE-L session was opened);
  `detach` (no row); `switch_no_tcl_ctx`, `xschem switch <place>`, `xschem switch previous`,
  `prev_tab`, `xschem exit force` and `xschem exit closewindow` after a passed line (the same
  two procs, no row of their own); a passed MARKER as the passed line (the rows use the
  close's line); the rows `R` are logs written by hand and windows made by a script, not
  sessions by real keys (the rows `N`, `P1`, `B2` are); the window in front after a passed
  line with real keys; the 89 suites that call `wviewer::close` were not run beyond the ones
  named above: a session log of theirs now holds the viewer's line where the engine closed a
  Waveforms window, so a row that reads such a log can turn in a whole regression.
- The temp folder `/home/analog/t15/o4` is left empty; the worktree `/home/analog/g15o4c` is
  removed.

# Part 4, sixth pass: six small things after the short read (issue 2358)

The driver's points 35 to 37 (rulings15_O4.md) after the reader's short read
(`/home/analog/gbs15/driver/close15_O4b.md`). Built in `/home/analog/g15o4` on the files as
they stood (kept in `/home/analog/gbs15/R15/O/p17/before/`; this pass alone is
`O/p17/pass.diff`; scripts and outputs in `O/p17/o4r6/`). No commit.

## What changed, by name

- `src/scheduler.c`, `replay_place_line()`: it now takes the line's own words and hands the
  line on as it was given (`Tcl_Merge` of them), and it finds what the place shows here for
  EVERY line it is shown (the loop that was in the `new_schematic` branch moved into it), so
  the short form `xschem switch <place>` is quoted as itself and a line with no sheet can
  say what its place shows. The hook of the `new_schematic` branch is one call.
- `src/xschem.tcl`, `replay_place_line`: its first word is the line; a line with no sheet
  is let through where it goes to `.drw` (the main window's name is never another
  window's; not a close or a `detach` of that name), also after a passed line; the reason of a refused line with no sheet says what
  the place shows here and that the line carries no proof of its window.
- No change for `detach` (it forgets the proof: the safe side); no change for a window's
  line of `.drw` WITH its sheet (checked as built).

Lines in `src/` against the files as they stood: `src/scheduler.c` +34 -35, `src/xschem.tcl` +9 -5, in all **43 added, 40 removed**.

## The sentences as the screen has them now

A line with no sheet at a place that is not proven (row `R13d`, the short form):

    xschem switch .x1.drw: the line was not carried out. The replay has gone on at a line of
    a Waveforms window that could not be given again, so a tab or window can have another
    name here than in the session that wrote the log, and .x1.drw shows <the sheet's file>
    here, and nothing proves that it is the window the session had at that name: this line
    carries no proof of its window (it names no sheet with the word `sheet`: a close, a line
    of the place alone, or a line of a log written before sheets were named), and no line of
    the log before it has proven .x1.drw. Nothing was closed, drawn or changed by this line.
    Do this step yourself in the tab or window it was meant for, then give the lines after
    this one by hand.

Where the place is not open the reason begins `<place> is not open here, and nothing proves
...`. A window's line of a sheet that two windows show (row `R12a`):

    xschem new_schematic switch .x1.drw <file> sheet: the line was not carried out. The
    replay has gone on at a line of a Waveforms window that could not be given again, so a
    tab or window can have another name here than in the session that wrote the log, and 2
    tabs or windows here show <file>, the sheet that .x1.drw showed in the session that
    wrote the log. Nothing was closed, drawn or changed by this line. Do this step yourself
    in the tab or window it was meant for, then give the lines after this one by hand.

The two short lines are as they were.

## Rows

Seven checks more (77 on the display arm). Red first on the files as they stood when the pass
began (`o4r6/stage_0.verdict`, the new rows on the old code):

| point | row | the log | on the files as they stood | now | on `9b493e7ff` (my own build, worktree `/home/analog/g15o4c`, removed) |
|---|---|---|---|---|---|
| 4 | `R13a` | passed line; `xschem new_schematic switch .drw <bench>` (no word `sheet`); a wire; a second window in front | RED: refused, the wire not drawn, the line named without its file | carried by its name, the wire in the main window's sheet | the same end (`tb.sch` 1 wire, the second sheet 0); red there only for the short line that counts the passed line |
| 4 | `R13b` | the same with the short `xschem switch .drw` | RED: refused, named as `xschem new_schematic switch .drw` | carried, the wire in the main window's sheet | the same end |
| 4 | `R13c` | the same line for `.x1.drw` with its file and no word | not run there (the suite stopped at this row: my helper had its new form); the reader measured the refusal (`nosheet`) | refused with the new reason, no wire | carried by the name, the wire in the second sheet |
| 1, 5 | `R13d` | the short `xschem switch .x1.drw` | not run there; the reader measured it named as `xschem new_schematic switch .x1.drw` (`short`) | refused, quoted as `xschem switch .x1.drw`, says what `.x1.drw` shows here | carried by the name |
| 6 | `R12a`, `R12b` | passed line; two windows here on ONE SAVED sheet; a window's line of the first, of the second | not run there; the reader measured the refusal (`two`) | each refused with the sentence of two, no wire | carried by the name |

Row 6 red on a mutant instead: the uniqueness out of the proof (`&& $shown == 1` out) reddens
`R3b`, `R12a`, `R12b` (3 FAILED, 74 passed; the file put back as saved).

The stop clause of point 4: with the same log the copy does at a line of `.drw` with no sheet
what `9b493e7ff` does, because the line is left to the code of `9b493e7ff` (issue 2232's
fence and the switch by the name). Measured: `R13a`, `R13b` end alike on both builds. The
three shapes the brief names, reasoned and not driven: after a passed line `xschem exit` is
refused while another schematic tab or window is open, so `.drw` cannot take another
window's sheet after one, and before one it holds what `9b493e7ff`'s holds; with the tabs on
`.drw` is the main tab in both; a main window whose sheet an earlier line changed meets
the fence as on `9b493e7ff` (`switch .drw <file>` stops where `.drw` shows another sheet).
I found no log where it draws, closes or drops what `9b493e7ff` does not.

Arms of the copy after the last change: display ALL PASS (77 checks), `--logdir` ALL PASS (77),
`--nogui` ALL PASS (2).

## Point 7, driven once

- **A Quit with the plot up** (row `Q1`: a real Waveforms window up, File > `Quit Xschem`'s
  command): the session ends at status 0; the log's last line is `xschem exit closewindow
  force` and the log holds NO line for the Waveforms window: at xschem's own end the window
  goes with no `wviewer::close` line. The same on `9b493e7ff` (the row is green there). That
  log given again in a fresh xschem ends xschem at the quit line, status 0, nothing said.
  Nothing wrong in what it does; it is the one road of point 33 that writes no line (no
  line after it could meet the flag: the log ends there). Not changed.
- **A script's call of `wviewer::close`** (rows `CS1`, `CS2`, in the suite since the fifth
  pass): the session's log holds ONE `wviewer::close ms/tbv/s1` and no `destroy` line; given
  again the line is passed with its note and the replay goes on to the session's end.

## Cards

1. **The whole line is quoted**, with its file and its last word, as `Tcl_Merge` gives the
   line's words back (a word with a blank comes in braces); before, the sentence named the
   command and the place alone.
2. **`.drw` is let through for the lines that GO to it with no sheet** (`switch` with or
   without a file, `switch_no_tcl_ctx`, the short `xschem switch`), not for `destroy .drw`
   or `detach .drw`: those need the proof like any other place (no door of a session writes
   them; what the engine does with them I did not read).
3. **A Quit with the plot up writes no line for the Waveforms window** (row `Q1`): see point
   7. Left as it is; it is the one road of point 33 with no line.

## About my own runs

- Every start through `ok_to_run.sh`, niced, one process tree at a time, on a private display;
  no `kill` of any kind; no wait at the guard.
- After the last change of `src/xschem.tcl`: the item's suite on three arms (above);
  `test_window_line_at_change_of_front_2313` display ALL PASS (74);
  `test_replay_door_asks_once_over_unsaved_work_2240` ALL PASS (7 and 44); `test_startup_quiz`
  with no display ALL PASS (838); `issue_stamp.tcl` ok (0 problems); `check_lists.tcl` no
  duplicate, no stray entry. A comment of the suite's head was completed after these runs; the
  `--nogui` arm was run once more after it.
- NOT DRIVEN: `destroy .drw` and `detach .drw` after a passed line (read: they need the proof);
  `switch_no_tcl_ctx .drw`; the three shapes of the stop clause as rows (reasoned above); the
  Quit by a real click on the menu (its command was called); the rows are logs written by hand.
- The temp folder `/home/analog/t15/o4` is left empty; the worktree `/home/analog/g15o4c` is
  removed.

## Issue 2358, after the join: two rows of the 2306 suite turned (19 December, by the driver)

The joined runs with the session log named what no run of the item had started:
`test_wave_close_tab_asks_2306` with `--logdir`, rows `D2306-L6` and `D2306-L7`. They held
the lines a Waveforms window's close wrote after its question was answered `Close window`:
two for Ctrl-q (the engine's destroy line, then `wviewer::close <session>`), the destroy
line alone for File > `Close Window`. Since this issue every door writes the one line
`wviewer::close <session>`, which is what the rows met. Both rows now hold that one line;
issue 2306's file says which lines the doors write now and which they wrote when it was
built; this issue's Tests section lists the two rows. No line of `src/` is changed by it.

## The session log's second piece (19 December): Ctrl-Shift-N, Alt-i and the Command palette's entries (issue 2359)

Brief `/home/analog/gbs15/R15/prompts/O5.md`; copy `/home/analog/g15o5b` cut from `927456546`
(a linked worktree, built there); folder `/home/analog/gbs15/R15/O/p12/o5/`. No commit.

Changed: `cadence::open_inst_sch_readonly` (`utils/cadence_nav.tcl`); the `i` arm of
`handle_key_press()` (`src/callback.c`); `palette_run` (`src/action_registry.tcl`);
`door_press_declined` and `tab_made_none` (`src/xschem.tcl`: one line at the top of each).
Added (`src/action_registry.tcl`): `::palette_line_waited`, `::palette_line_tops`,
`::palette_line_begin`, `::palette_line_ran`, `::palette_line_doors`,
`::palette_line_door_did_nothing`, `::palette_line_due`, `::palette_line`, and the two counters
`::palette_line_waits`, `::palette_line_depth`; (`src/xschem.tcl`): `door_did_nothing_note` and
its counter `::door_did_nothing`.
New suite `tests/headless/test_doors_write_their_line_2359.tcl` (both lists, before
`test_no_untitled_litter`). Turned: row `K2327-P5` of `test_key_setting_value_in_log_2327.tcl`
(one glob); one comment of `test_palette_menu_entry_writes_no_line_2342.tcl`. Quiz question
`log-palette-entry-writes-its-line`, topic `Command palette` (the fourth of six). Papers: the
issue file `2359-*.md`, the Limits of issues 2313, 2342 and 2327, `TEST_LESSONS.md` (a block at
the end of section 4), this part.

## What is built

**Part A, Ctrl-Shift-N on a block.** As the user's note says, with one guard of mine. After
`xschem schematic_in_new_window force window` answered that it opened, `cadence::
open_inst_sch_readonly` writes `xschem new_schematic create_window noalert <the sheet the new
window shows>` where another window is in front than before the open, then sets read-only and
writes `xschem set readonly 1`. Checked in this tree: `schematic_in_new_window()`
(`src/actions.c`) opens a block with `new_schematic("create_window", "noalert", <file>, ...)`
when `window` is given. The engine's writer already knows a door whose line comes after its
window was made (`log_front_due`, issue 2313): with a separate window open the parent's own
line is put first.

**Part B, Alt-i.** Measured first: the key calls `symbol_in_new_window(0)` and nothing writes a
line (rows B1, B2 red). Cured the same way: the key's arm writes `xschem symbol_in_new_window`,
the line of File > `Open selected symbol in new window`, where the function answers 1 (opened)
or 2 (went to the tab that holds it); 0 and 3 leave no line.

**Ctrl-Shift-X, confirmed only.** `cadence::descend_into_inst_newwin_ro` writes
`hi_descend_newwin x1 {...} window 1 readonly` once and ends one level down, read-only, in a
second window (row A3, green before and after). With no display its `Already open` question
is not asked.

**Part C, the palette.** The table first (below), then one rule at one place: `palette_line`,
called by `palette_run` after the entry's command and after `settings_by_hand_end`. It writes
the entry's command (`# failed: <command>` for one that raised) unless
1. the log's file gained a line while the command ran (the engine's, a setting's value, a
   comment): read from the file, as `settings_by_hand_end` reads it;
2. the table marks the entry `nolog`, or `menu_pick_begins_gesture` answers 1 for the command;
3. the command only began something: `vwait`, `tkwait window` or `tkwait variable` was called
   while it ran (a form, a box, a chooser; a trace on the two commands for the length of the
   run; `tkwait visibility` is left out, it waits for no answer), the window's `ui_state`
   gained a bit other than the selection's (a thing in hand, a command armed), or a toplevel
   that holds no drawing area came up.
4. a door inside the command said that it did nothing. `door_press_declined` and
   `tab_made_none` (`src/xschem.tcl`) tell only the wrappers they know (`ciw_exec`,
   `menu_invoke_logged`, `menu_action_logged`: `door_press_wrapper`); the palette is none of
   them, so at a full house `Create new window/tab` made no tab, said so, and my first cut
   wrote the live line (given again it stops a replay: issue 2252). Both procs now count the
   press (`door_did_nothing_note`), and the rule reads the count before and after. Found by
   reading my own rule against issue 2252's; row C9.
Not through `xschem log_action -reset` / `-emitted`: those tell the engine that a wrapper's line
follows (`start_let_go_scope()`, issue 2303), and an entry that takes a thing in hand gets no
line here.

### The table of Part C

Both sweeps: `sweep.tcl` in the folder, run on a private display with `--logdir`, every entry
found in `$::action_table` (type `command`, a command) and run by `palette_run` with the block
`x1` selected on a scratch sheet (two devices, two wires); a poller answers and notes any box.
Raw: `table_raw.tsv` (before, the palette as it stood at `927456546`), `table_after_raw.tsv`
(after); joined: `table.tsv`; as a page: `table.md` (165 lines, one an entry).

| | entries |
|---|---|
| the palette can run | 165 |
| not run through it | 63: 44 the table marks `nolog` (their key and the File menu write no line by that mark), 19 that end, write, start a program or a simulation, open a chooser, or are `waves <kind>` beside `waves op` |
| run | 102 |
| ... the engine writes the command itself (before and after: the same lines, once) | 41 |
| ... no line before | 61 |
| ...... a form, a box or a window came up | 23 |
| ...... a thing in hand or a command armed | 6 |
| ...... neither | 32 |

After the change (the sweep run twice more, the last time on the code as it stands:
`table_after2_raw.tsv`, the same lines as the first), of the 61: **30 write their own command** (each the entry's command, word
for word: 20 have an entry of the menu bar with the same command, whose pick writes that
line; 10 have no entry of the bar (the scrolls, the pans, `Raise CIW window`, the view
toggle), and their keys write that line by the code of `dispatch_input_action()`, not measured)
and **31 still write none** (the 23, the 6, `Toggle tip of the day at startup`, whose notice is
a comment, and `Show in Signal Browser`). The 41 are unchanged, byte for byte.
The 30: `file.clear_schematic file.clear_symbol file.new_window_tab file.open_sub_sym edit.pop`,
six `hilight.*` (`highlight_net_pin_mismatches_on_sel_instances select_overlapped_instances
propagate_highlight_selected_net_pins highlight_selected_net_pins select_hilight_nets_pins
un_highlight_selected_net_pins`), `sym.unselect_attached_floaters`,
`tools.select_all_connected_wires_labels_pins tools.select_conn_wires_stop_at_junctions
view.redraw view.zoom_full view.zoom_in view.zoom_out view.toggle_colorscheme waves.clear`, the
four scrolls, the four pans, `tools.raise_ciw view.toggle_view_type`.
More than one cause, as the brief foresaw: (a) the entry acts and nobody writes (built); (b)
the entry opens a form or a window whose bare command, given again, waits with nobody there
(not written: the menu bar writes it today, which is the next piece's subject); (c) the entry
takes a thing in hand that the table does not mark `nolog` (not written; the menu bar writes
`xschem net_label 2` and the like today).

### The table, entry by entry

`before` and `what came up or changed` are of the first sweep; `after` is of the last one.
`not run`: the entry was not run through the palette (the reason in brackets).

| # | entry (id) | command | engine writes it | before: the palette left | what came up or changed | menu bar | after: the palette leaves |
|---|---|---|---|---|---|---|---|
| 1 | file.clear_schematic | `xschem clear schematic` | no | no line | instances,wires,lastsel,ui_state,sheet,sel | same command | xschem clear schematic |
| 2 | file.clear_symbol | `xschem clear symbol` | no | no line | instances,wires,lastsel,ui_state,sheet,sel | same command | xschem clear symbol |
| 3 | file.component_browser | `action_component_browser` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 4 | file.open | `xschem load` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 5 | file.open_new_window | `xschem load_new_window` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 6 | file.open_last_closed | `xschem load -gui -lastclosed -readonly` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 7 | file.open_most_recent | `xschem load -gui -lastopened -readonly` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 8 | file.new_window_tab | `xschem new_schematic create` | no | no line | instances,wires,lastsel,zoom,xorigin,yorigin,current_win_path,ui_state,sheet,nwin,sel | same command | xschem new_schematic create |
| 9 | file.open_sub_sch | `open_sub_schematic` | no | no line | Dialog:.__tk__messagebox | same command | no line |
| 10 | file.open_sub_sym | `xschem symbol_in_new_window` | no | no line | instances,wires,texts,lastsel,zoom,xorigin,yorigin,current_win_path,ui_state,sheet,nwin,sel | same command | xschem symbol_in_new_window |
| 11 | file.delete_files | `xschem delete_files` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 12 | file.save | `xschem save` | not run | not run (writes) | | same command | not run |
| 13 | file.merge | `xschem merge` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 14 | file.reload | `action_reload` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 15 | file.check_and_save | `check_and_save` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 16 | file.save_as | `xschem saveas` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 17 | file.save_as_symbol | `xschem saveas {} symbol` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 18 | file.new_process | `xschem new_process` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 19 | file.close | `close_schematic_entry` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 20 | file.quit | `quit_xschem` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 21 | file.im_exp.eps | `export_selection eps` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 22 | file.im_exp.svg_sel | `export_selection svg` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 23 | file.im_exp.png_sel | `export_selection png` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 24 | file.im_exp.pdf_sel | `export_selection pdf` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 25 | file.im_exp.pdf | `xschem print pdf_view` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 26 | file.im_exp.pdf_full | `xschem print pdf_full` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 27 | file.im_exp.pdf_hier | `xschem hier_psprint` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 28 | file.im_exp.png | `xschem print png_view` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 29 | file.im_exp.svg | `xschem print svg_view` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 30 | toolbar.netlist | `xschem netlist -erc` | yes | xschem netlist -erc | Dialog:.__tk__messagebox | same command | xschem netlist -erc |
| 31 | toolbar.simulate | `simulate_from_button` | not run | not run (simulator) | | same command | not run |
| 32 | edit.undo | `xschem undo; xschem redraw` | yes | xschem undo |  | same command | xschem undo |
| 33 | edit.redo | `xschem redo; xschem redraw` | yes | xschem redo |  | same command | xschem redo |
| 34 | edit.copy | `xschem copy` | yes | xschem copy |  | same command | xschem copy |
| 35 | edit.cut | `xschem cut` | yes | xschem cut | instances,lastsel,modified,ui_state,sel | same command | xschem cut |
| 36 | edit.paste | `xschem paste` | yes | xschem unselect_all 1 start | instances,modified,ui_state,sel | same command | xschem unselect_all 1 start |
| 37 | edit.delete | `xschem delete` | yes | xschem delete | instances,lastsel,modified,ui_state,sel | same command | xschem delete |
| 38 | edit.select_all | `xschem select_all` | yes | xschem select_all | lastsel,sel | same command | xschem select_all |
| 39 | edit.deselect_mode | `xschem deselect_mode` | not run | not run (nolog) | | no entry of the bar | no line (the table marks it nolog) |
| 40 | edit.duplicate_objects | `xschem copy_objects` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 41 | edit.move_objects | `xschem move_objects` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 42 | edit.move_objects_stretching_attached_wires | `xschem move_objects stretch` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 43 | edit.move_objects_adding_wires_to_connected_pins | `xschem move_objects kissing` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 44 | edit.horizontal_flip_in_place_selected_objects | `xschem flip_in_place` | yes | xschem flip_in_place | modified | same command | xschem flip_in_place |
| 45 | edit.vertical_flip_in_place_selected_objects | `xschem flipv_in_place` | yes | xschem flipv_in_place | modified | same command | xschem flipv_in_place |
| 46 | edit.rotate_in_place_selected_objects | `xschem rotate_in_place` | yes | xschem rotate_in_place | modified | same command | xschem rotate_in_place |
| 47 | edit.vertical_flip_selected_objects | `xschem flipv` | yes | xschem flipv 20 30 | modified | same command | xschem flipv 20 30 |
| 48 | edit.horizontal_flip_selected_objects | `xschem flip` | yes | xschem flip 20 30 | modified | same command | xschem flip 20 30 |
| 49 | edit.rotate_selected_objects | `xschem rotate` | yes | xschem rotate 20 30 | modified | same command | xschem rotate 20 30 |
| 50 | edit.push_schematic | `xschem descend -fallback` | yes | xschem descend -inst x1 | instances,wires,lastsel,zoom,xorigin,yorigin,currsch,ui_state,sheet,sel | other command | xschem descend -inst x1 |
| 51 | edit.push_symbol | `xschem descend_symbol` | yes | xschem descend_symbol -inst x1 | instances,wires,texts,lastsel,zoom,xorigin,yorigin,currsch,ui_state,sheet,sel | same command | xschem descend_symbol -inst x1 |
| 52 | edit.pop | `xschem go_back` | no | no line |  | same command | xschem go_back |
| 53 | help.show_keybindings | `show_bindkeys` | no | no line | Toplevel:.bk,Dialog:.alert | same command | no line |
| 54 | help.keybindings_cheatsheet | `show_keybindings_help` | no | no line | Toplevel:.keybindings_help | same command | no line |
| 55 | help.tip_of_the_day | `startup_quiz::show` | no | no line | Dialog:.startup_quiz | same command | no line |
| 56 | help.tip_of_the_day_startup | `startup_quiz::toggle` | no | no line |  | no entry of the bar | no line |
| 57 | help.about_xschem | `about` | no | no line | Dialog:.about | same command | no line |
| 58 | hilight.set_schematic_to_compare_and_compare_with | `if {[xschem compare_schematics] >= 0} {set compare_sch 1}` | no | no line | Dialog:.load, compare_sch | same command | no line |
| 59 | hilight.swap_compare_schematics | `swap_compare_schematics` | no | no line | Dialog:.__tk__messagebox | other command | no line |
| 60 | hilight.highlight_net_pin_mismatches_on_sel_instances | `xschem net_pin_mismatch` | no | no line |  | same command | xschem net_pin_mismatch |
| 61 | hilight.highlight_duplicate_instance_names | `xschem check_unique_names 0` | yes | xschem check_unique_names 0 |  | same command | xschem check_unique_names 0 |
| 62 | hilight.rename_duplicate_instance_names | `xschem check_unique_names 1` | yes | xschem check_unique_names 1 |  | same command | xschem check_unique_names 1 |
| 63 | hilight.select_overlapped_instances | `xschem warning_overlapped_symbols 1; xschem redraw` | no | no line |  | same command | xschem warning_overlapped_symbols 1; xschem redraw |
| 64 | hilight.propagate_highlight_selected_net_pins | `xschem hilight drill` | no | no line |  | same command | xschem hilight drill |
| 65 | hilight.highlight_selected_net_pins | `xschem hilight` | no | no line |  | same command | xschem hilight |
| 66 | hilight.send_selected_net_pins_to_viewer | `xschem send_to_viewer` | not run | not run (program) | | same command | not run |
| 67 | hilight.select_hilight_nets_pins | `xschem select_hilight_net` | no | no line |  | same command | xschem select_hilight_net |
| 68 | hilight.un_highlight_all_net_pins | `xschem unhilight_all` | yes | xschem unhilight_all |  | same command | xschem unhilight_all |
| 69 | hilight.un_highlight_selected_net_pins | `xschem unhilight` | no | no line | lastsel,ui_state,sel | same command | xschem unhilight |
| 70 | hilight.show_labels_on_unconnected_instance_pins | `xschem show_unconnected_pins` | yes | xschem show_unconnected_pins | Dialog:.alert, lastsel,ui_state,hilights,sel | same command | xschem show_unconnected_pins |
| 71 | select.same_net_by_label | `xschem select_same_net` | not run | not run (nolog) | | no entry of the bar | no line (the table marks it nolog) |
| 72 | select.same_net_by_label_add | `xschem select_same_net add` | not run | not run (nolog) | | no entry of the bar | no line (the table marks it nolog) |
| 73 | prop.edit | `xschem edit_prop` | no | no line | Dialog:.dialog | same command | no line |
| 74 | prop.edit_with_editor | `xschem edit_vi_prop` | not run | not run (editor) | | same command | not run |
| 75 | prop.view | `xschem view_prop` | no | no line | Toplevel:.view2 | same command | no line |
| 76 | prop.toggle_ignore_attribute_on_selected_instances | `xschem toggle_ignore` | yes | xschem toggle_ignore |  | same command | xschem toggle_ignore |
| 77 | prop.change_selected_object_insertion_order | `xschem change_elem_order -1` | yes | xschem change_elem_order -1 | Dialog:.dialog | same command | xschem change_elem_order -1 |
| 78 | prop.edit_header_license_text | `update_schematic_header` | no | no line | Dialog:.dialog | same command | no line |
| 79 | prop.edit_file_danger | `xschem edit_file` | not run | not run (editor) | | same command | not run |
| 80 | simulation.set_netlist_dir | `set local_netlist_dir 0; set_netlist_dir 1` | not run | not run (chooser) | | other command | not run |
| 81 | simulation.configure_simulators_and_tools | `simconf` | no | no line | Dialog:.sim | same command | no line |
| 82 | simulation.list_running_sub_processes | `list_running_cmds` | no | no line | Dialog:.processlist | same command | no line |
| 83 | simulation.send_highlighted_nets_to_viewer | `xschem create_plot_cmd` | not run | not run (program) | | same command | not run |
| 84 | simulation.graph.add_waveform_graph | `xschem add_graph` | no | no line | ui_state,sel | same command | no line |
| 85 | sym.make_symbol_from_schematic | `xschem make_symbol` | not run | not run (writes) | | other command | not run |
| 86 | sym.make_schematic_from_symbol | `xschem make_sch` | not run | not run (writes) | | same command | not run |
| 87 | sym.make_schematic_and_symbol_from_selected_components | `xschem make_sch_from_sel` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 88 | sym.attach_net_labels_to_component_instance | `xschem attach_labels` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 89 | sym.create_symbol_pins_from_selected_schematic_pins | `schpins_to_sympins` | yes | xschem copy ¦ xschem unselect_all 1 start | lastsel,ui_state,sel | same command | xschem copy ¦ xschem unselect_all 1 start |
| 90 | sym.place_symbol_pin | `xschem add_symbol_pin` | no | no line | Toplevel:.addpin | same command | no line |
| 91 | sym.place_schematic_input_port | `xschem net_label 2` | no | no line | ui_state | same command | no line |
| 92 | sym.place_schematic_output_port | `xschem net_label 3` | no | no line | ui_state | same command | no line |
| 93 | edit.add_wire_label | `xschem add_wire_label` | no | no line | Toplevel:.addlabel | same command | no line |
| 94 | sym.place_net_wire_label | `xschem net_label 0` | no | no line | ui_state | same command | no line |
| 95 | sym.change_selected_inst_texts_to_floaters | `xschem floaters_from_selected_inst` | yes | xschem floaters_from_selected_inst | texts,lastsel,modified,sel | same command | xschem floaters_from_selected_inst |
| 96 | sym.unselect_attached_floaters | `xschem unselect_attached_floaters` | no | no line |  | same command | xschem unselect_attached_floaters |
| 97 | edit.add_pin_stubs | `xschem add_pin_stubs` | yes | xschem add_pin_stubs |  | same command | xschem add_pin_stubs |
| 98 | sym.list.print_list_of_highlight_nets | `xschem print_hilight_net 1` | yes | xschem print_hilight_net 1 | Toplevel:.view2 | same command | xschem print_hilight_net 1 |
| 99 | sym.list.print_list_of_highlight_nets_with_buses_expanded | `xschem print_hilight_net 3` | yes | xschem print_hilight_net 3 | Toplevel:.view3 | same command | xschem print_hilight_net 3 |
| 100 | sym.list.create_labels_from_highlight_nets | `xschem print_hilight_net 4` | yes | xschem unselect_all 1 start ¦ xschem print_hilight_net 4 | lastsel,ui_state,sel | same command | xschem unselect_all 1 start ¦ xschem print_hilight_net 4 |
| 101 | sym.list.create_labels_from_highlight_nets_with_i_prefix | `xschem print_hilight_net 2` | yes | xschem unselect_all 1 start ¦ xschem print_hilight_net 2 | lastsel,ui_state,sel | same command | xschem unselect_all 1 start ¦ xschem print_hilight_net 2 |
| 102 | sym.list.create_pins_from_highlight_nets | `xschem print_hilight_net 0` | yes | xschem unselect_all 1 start ¦ xschem print_hilight_net 0 | lastsel,ui_state,sel | same command | xschem unselect_all 1 start ¦ xschem print_hilight_net 0 |
| 103 | tools.insert_symbol | `xschem place_symbol` | not run | not run (nolog) | | no entry of the bar | no line (the table marks it nolog) |
| 104 | tools.insert_text | `xschem place_text` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 105 | tools.insert_wire | `xschem wire` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 106 | tools.insert_snap_wire | `xschem snap_wire` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 107 | tools.insert_line | `xschem line` | not run | not run (nolog) | | other command | no line (the table marks it nolog) |
| 108 | tools.insert_rect | `xschem rect` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 109 | tools.insert_polygon | `xschem polygon` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 110 | tools.insert_arc | `xschem arc` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 111 | tools.insert_circle | `xschem circle` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 112 | tools.insert_jpg_png_svg_image | `xschem add_image` | not run | not run (chooser) | | same command | not run |
| 113 | tools.grab_screen_area | `xschem grabscreen` | not run | not run (program) | | same command | not run |
| 114 | tools.search | `property_search` | no | no line | Dialog:.dialog | same command | no line |
| 115 | tools.align_to_grid | `xschem align` | yes | xschem align | modified | same command | xschem align |
| 116 | tools.execute_tcl_command | `tclcmd` | no | no line | dialog:.tclcmd | same command | no line |
| 117 | tools.join_trim_wires | `xschem trim_wires` | yes | xschem trim_wires |  | same command | xschem trim_wires |
| 118 | tools.break_wires_at_selected_instance_pins | `xschem break_wires` | yes | xschem break_wires |  | same command | xschem break_wires |
| 119 | tools.remove_wires_running_through_selected_inst_pins | `xschem break_wires 1` | yes | xschem break_wires 1 |  | same command | xschem break_wires 1 |
| 120 | tools.break_wires_at_mouse_position | `xschem wire_cut noalign` | no | no line | ui_state | same command | no line |
| 121 | tools.break_wires_at_mouse_position_align_cut_point | `xschem wire_cut` | no | no line | ui_state | same command | no line |
| 122 | tools.select_all_connected_wires_labels_pins | `xschem connected_nets` | no | no line | lastsel,sel | same command | xschem connected_nets |
| 123 | tools.select_conn_wires_stop_at_junctions | `xschem connected_nets 1` | no | no line | lastsel,sel | same command | xschem connected_nets 1 |
| 124 | tools.net_hilight_style_editor | `net_hilight_style_editor` | yes | net_hilight_style_set_live {  {0 7 1 {} 0 0 none 0} ¦ {1 8 1 {} 0 0 none 0} ¦ {2 9 1 {} 0 ... | Toplevel:.nhse | same command | net_hilight_style_set_live {  {0 7 1 {} 0 0 none 0} ¦ {1 8 1 {} 0 0 none 0} ¦ {2 9 1 {} 0 ... |
| 125 | calc.open | `calc::open` | no | no line | Toplevel:.calc | same command | no line |
| 126 | wave.show_in_signal_browser | `ase::show_in_browser_for_current` | no | no line |  | other command | no line |
| 127 | ase.netlist_and_run | `ase::ui::run_for_current` | not run | not run (simulator) | | other command | not run |
| 128 | view.redraw | `xschem redraw` | no | no line |  | same command | xschem redraw |
| 129 | view.zoom_full | `xschem zoom_full` | no | no line |  | same command | xschem zoom_full |
| 130 | view.zoom_in | `xschem zoom_in` | no | no line | zoom,xorigin,yorigin | same command | xschem zoom_in |
| 131 | view.zoom_out | `xschem zoom_out` | no | no line | zoom,xorigin,yorigin | same command | xschem zoom_out |
| 132 | view.zoom_box | `xschem zoom_box` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 133 | view.toggle_colorscheme | `xschem toggle_colorscheme` | no | no line | dark_colorscheme | same command | xschem toggle_colorscheme |
| 134 | view.toggle_selection_dim | `xschem toggle_selection_dim` | yes | xschem set selection_dim 1 |  | other command | xschem set selection_dim 1 |
| 135 | view.selection_dim_percent | `selection_dim_percent_ask` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 136 | view.dim_colors | `color_dim` | no | no line | Dialog:.dim | same command | no line |
| 137 | view.change_current_layer_color | `change_color` | no | no line | TkColorDialog:.__tk__color | same command | no line |
| 138 | view.reset_all_colors_to_default | `reset_colors 1` | no | no line | Dialog:.__tk__messagebox | same command | no line |
| 139 | view.show.visible_layers | `select_layers; xschem redraw` | no | no line | Dialog:.sl | other command | no line |
| 140 | waves.external_viewer | `waves external` | not run | not run (program) | | same command | not run |
| 141 | waves.clear | `xschem raw_clear` | no | no line |  | same command | xschem raw_clear |
| 142 | waves.op | `waves op` | no | no line | TkFDialog:.__tk_filedialog | same command | no line |
| 143 | waves.dc | `waves dc` | not run | not run (aswaves.op) | | same command | not run |
| 144 | waves.ac | `waves ac` | not run | not run (aswaves.op) | | same command | not run |
| 145 | waves.tran | `waves tran` | not run | not run (aswaves.op) | | same command | not run |
| 146 | waves.noise | `waves noise` | not run | not run (aswaves.op) | | same command | not run |
| 147 | waves.sp | `waves ac` | not run | not run (aswaves.op) | | same command | not run |
| 148 | waves.spectrum | `waves ac` | not run | not run (aswaves.op) | | same command | not run |
| 149 | view.scroll_up | `xschem scroll up` | no | no line | yorigin | no entry of the bar | xschem scroll up |
| 150 | view.scroll_down | `xschem scroll down` | no | no line | yorigin | no entry of the bar | xschem scroll down |
| 151 | view.scroll_left | `xschem scroll left` | no | no line | xorigin | no entry of the bar | xschem scroll left |
| 152 | view.scroll_right | `xschem scroll right` | no | no line | xorigin | no entry of the bar | xschem scroll right |
| 153 | view.pan_up | `xschem pan up` | no | no line | yorigin | no entry of the bar | xschem pan up |
| 154 | view.pan_down | `xschem pan down` | no | no line | yorigin | no entry of the bar | xschem pan down |
| 155 | view.pan_left | `xschem pan left` | no | no line | xorigin | no entry of the bar | xschem pan left |
| 156 | view.pan_right | `xschem pan right` | no | no line | xorigin | no entry of the bar | xschem pan right |
| 157 | view.snap_half | `xschem snap half` | yes | xschem set cadsnap 5 |  | no entry of the bar | xschem set cadsnap 5 |
| 158 | view.snap_double | `xschem snap double` | yes | xschem set cadsnap 10 |  | no entry of the bar | xschem set cadsnap 10 |
| 159 | view.toggle_show_netlist | `xschem toggle_show_netlist` | yes | set ::netlist_show 1 | Dialog:.alert, netlist_show | no entry of the bar | set ::netlist_show 1 |
| 160 | view.toggle_draw_pixmap | `xschem toggle_draw_pixmap` | no | no line | Dialog:.alert | no entry of the bar | no line |
| 161 | edit.toggle_stretch | `xschem toggle_stretch` | yes | xschem set enable_stretch 1 | enable_stretch | no entry of the bar | xschem set enable_stretch 1 |
| 162 | edit.toggle_orthogonal_wiring | `xschem toggle_orthogonal_wiring` | yes | xschem set orthogonal_wiring 1 | orthogonal_wiring | no entry of the bar | xschem set orthogonal_wiring 1 |
| 163 | tools.raise_ciw | `ciw_create` | no | no line |  | no entry of the bar | ciw_create |
| 164 | tools.replay_action_log | `replay_action_log_dialog` | not run | not run (nolog) | | same command | no line (the table marks it nolog) |
| 165 | view.toggle_view_type | `alt2_toggle_view` | no | no line |  | no entry of the bar | alt2_toggle_view |

## The rows, and how each was seen red

Every run named below was made on the copy as it stands (the last change of code at 13:42;
the runs after it between two holds of the guard, 14:43 to 14:48 and 16:00 to 16:07).

`tests/headless/test_doors_write_their_line_2359.tcl`: 5 | 5 | 14 checks (no display |
display | `--logdir`); the two short arms print one `skip:` line naming C1 to C9.
- `A1-2359`, `A2-2359`, `B1-2359`, `B2-2359`: red on the binary as it stood, before any edit
  (`runs/red_nogui_1.out`: `4 FAILED (1 passed)`; A1's log held no line from `create_window`
  on, A2 and B2 ended `win=.drw sheet=top.sch nwin=1`). B's cure is in C: the rows were red
  before `make`, green after it.
- `A3-2359`: a control, green before and after.
- `C1-2359`, `C2-2359`, `C3-2359`, `C6-2359`: red on the palette as it stood
  (`runs/red_logdir_hand.out`), and red again on the last fixture with the rule's writer taken
  out (`mut_palette_off.tcl`, `runs/mut_palette_off.out`: `4 FAILED (8 passed)`): C1's replay
  left the wire on the block's pin (`{1 2}` for the session's `{1 1}`), C2's replay emptied
  the parent sheet (`{0 0}` for `{2 2}`) and ended in the first window, C3's replay was not
  zoomed, C6 had no comment.
- `C8-2359` (the tabs off, the entry that opens the symbol's window): added after the first
  cut; red with the writer out (`runs/mut_palette_off2.out`: C1 C2 C3 C6 C8 red), green with it.
- `C9-2359` (every place for a tab taken, `Create new window/tab`): the row of the door count
  (rule item 4). Green with the count read; red with the reading taken out
  (`mut_door_count_off.tcl`, `runs/mut_door_count_off.out`: `{1 1 {{xschem new_schematic
  create}}}` for `{1 1 {}}`, the other 13 rows green).
- `C4-2359`, `C5-2359`, `C7-2359`: controls (what must not change), green with the writer out
  and with it. C7 first ran after the cure: before, it stood at the box of `xschem
  toggle_show_netlist` until the launcher's timeout (my row lacked the answerer).

## The runs on the copy as it stands

Own suite 5 | 5 | 14, run after the last change of code. Fences, each `ALL PASS` unless said: `--logdir`:
`test_palette_menu_entry_writes_no_line_2342` (8), `test_key_setting_value_in_log_2327` (44),
`test_menu_tick_value_in_log_2327` (43), `test_replay_door_asks_once_over_unsaved_work_2240`
(54), `test_replay_door_writes_its_file_2294` (40), `test_window_line_at_change_of_front_2313`
(74), `test_cadence_window_hop_log`, `test_doors_count_places_first_2000`,
`test_typed_load_of_two_files_logs_both_2295` (10), `test_action_log_dispatch` (17),
`test_log_ends_as_session_2241` (73), `test_tab_line_that_makes_none_stops_replay_2252` (38),
`test_given_up_doors_leave_comment_2192` (32), `test_form_given_up_is_no_live_line_2329` (57);
display: `test_key_setting_value_in_log_2327` (42),
`test_palette_menu_entry_writes_no_line_2342` (3), `test_same_cell_refusal_where_you_look_2348`
(34), `test_close_window_force`; no display: `test_selflog_grep_guard` (392),
`test_startup_quiz` (838, with the new question), `test_same_cell_refusal_where_you_look_2348`
(6), `test_issue_stamp` (102, with the new issue file), `test_home_isolation` (123),
`test_registered_banner_1626` (10), `test_ase_saved_results_1705` (85),
`test_suite_watchdog_1403` (40). Run again after the last change of code: the own suite on
its three arms, the two 2327 suites, 2342, 2240, 2294, 2252, 2192, 2329, the quiz, the stamp,
the self-log guard and the watchdog suite; not run again after it: 2313, 2241, 2000, 2295,
`test_action_log_dispatch`, `test_cadence_window_hop_log`, 2348, `test_close_window_force`,
`test_home_isolation`, 1626, 1705 (they were green on the cut of 13:15, before the door count,
the left-out `tkwait visibility` and the comment rule). `test_palette` on the
display says `NORESULT`: it prints no verdict line by its nature (three lines of text and
`exit 0`), before as after.

Rows of other suites that turned, and why:
- `K2327-P1`, `K2327-P2` of `test_key_setting_value_in_log_2327` were red on my FIRST cut and
  are green on the last: the first cut left `#=` comments out of "the log gained a line", so
  `Toggle tip of the day at startup` got its bare command and a replay flipped the saved
  switch. The rule now counts every line the command wrote. Nothing of those rows changed.
- `K2327-P5` (turned, one glob): its own palette entries begin with `set ::netlist_show [expr
  ...] ; ...`, which the palette now writes as the entry's command; the row picked "the
  setting's lines" by `set ::netlist_show *`. It now picks `set ::netlist_show ?` (the value
  alone behind the name). What the row asserts is as it was.
- `test_startup_quiz` row `A9` was red once on my first wording of the question (245 and 437
  characters for 240 and 420); shortened, green.

## In the user's form (a private display, real keys and a real pointer)

`look_csn.tcl`, the Cadence key file sourced (`src/cadence_style_rc`), tabs on, `--logdir`:
the block picked by a real click on its name (`xschem selection`: instance 0), Ctrl-Shift-N by
the real key (`real_keys.py`, `Control_L+Shift_L+n`): `.x1.drw` came in front on `blk.sch`,
read-only. The log's live lines: `xschem select_at -10 -30 -pick ...`, `xschem new_schematic
create_window noalert <blk.sch>`, `xschem set readonly 1`. That log given again in a fresh
xschem with the key file (`replay_action_log_run`): rc 0, two windows, `.drw` on `top.sch` (2
devices, 2 wires, editable) and `.x1.drw` on `blk.sch`, read-only, in front
(`look_session2.txt`, `look_replay2.txt`).
The last run (`look_session5.txt`, `look_replay5.txt`, rc 0 both) went on: the real `w` in the
new window brought the box `Read-only view` (`View is Read Only. Use Edit > Make Editable to
enable editing.`), answered OK, and no wire was made (0 wires before and after); a real click
there selected the device of the block's sheet (`xschem select_at 0 -20 ...`, a line of the
new window, no window's line before it). That log given again: rc 0, the same two windows,
sheets, wires and read-only. The replay ends with the new window in front; the session's
pointer had gone back over the first window with no work there (no line, issue 2313's rule).
NOT established: the wire in the parent after going back. The probe worked out the pointer's
place in the new window's zoom, no wire was made in the parent and no line was written for it.

## Gaps I know of

- **The user's form is driven for the click, the key, the refused wire in the new window, the
  log and its replay**; the wire in the parent after going back is not (above). No row presses
  the real keys: the suite goes through the proc the key is bound
  to, the engine's key entry and the palette's own run proc.
- **A Waveforms window open before the key** (the word `sheet` of issue 2358 on a window's
  line): not driven and not written as a row. Issue 2358 is not in this base, and a row that
  holds on this base would only say that a Waveforms window gets no window's line (issue 2313's
  rule), which the 2313 suite says. To be run after the join: Ctrl-Shift-N with a Waveforms
  window open, the log given again.
- **Alt-i on a display, tabs on and off, real key**: not driven; the rows press the key through
  `xschem callback` with no display. With tabs on the door makes a tab, and the palette row C2
  drives the same engine function on a display with tabs.
- **19 entries not run through the palette** (the table's `not run` lines that are not `nolog`).
  By reading, the rule gives them their bare command where it neither waits nor writes:
  `xschem send_to_viewer`, `xschem create_plot_cmd`, `waves external` (start or feed a viewer
  program), `xschem make_symbol`, `xschem make_sch` (write a file), `xschem grabscreen`,
  `simulate_from_button`, `ase::ui::run_for_current`, `xschem edit_vi_prop`, `xschem edit_file`
  (a replay holds runs and editors, issue 2298), `xschem save` (the engine writes it), `waves
  <kind>` (a chooser where no results are loaded). Each is what its menu entry writes today.
- **Not tried**: a second ASE-L session window, a campaign under way, twenty tabs open, the
  palette opened from a second window with the pointer over the first (the window a line
  belongs to is the one of the last event of a drawing area, as for the engine's own palette
  lines before), undo and redo after the new lines (no undo step is made by them), a row of a
  designer's own in the table.
- **Pace**: a comment that a timer writes while an entry's command runs the event loop without
  waiting (a report of an open Waveforms window during a command that calls `update`) counts
  as "the log gained a line", and the entry then leaves no line, as before the change. Not
  measured.
- `A2`/`B2` run the replay with `--nolog`; the user's road (Tools > `Replay action log...`
  with a display) is driven once by the look probe for A, not for B.

## Findings

### F1 (older, LOW): Ctrl-Shift-N says the wrong reason when every place is taken
`schematic_in_new_window()` answers 0 for "every place is taken" too (issue 2000 says its own
sentence there), and `cadence::open_inst_sch_readonly` then adds `selected instance has no
schematic view`. Read, not driven. Not changed.

### F2 (older, LOW): `xschem toggle_draw_pixmap` and `xschem toggle_show_netlist` tell with a box that waits
From the palette and from a typed line the box must be answered before anything else; the
pixmap switch has no line in the log from the palette (before and after).

## Choices of my own (one card line each)

- C-1 Ctrl-Shift-N: the window's line only where another window is in front after the open.
  Other: the note's three lines whenever the engine answers 1.
- C-2 Alt-i: the menu entry's line (`xschem symbol_in_new_window`, reads the selection at a
  replay), written for answers 1 and 2. Other: a line that names the symbol's file.
- C-3 The palette: no line for an entry that waited at a form or a box, took a thing in hand
  or brought up a window (23 + 6 entries measured), though the menu bar writes the bare
  command for those today. Other: write as the menu bar does (a replay then waits at the
  form).
- C-4 The palette: every line the command wrote counts as its record, comments too (the tip
  of the day's notice). Other: live lines only (then `startup_quiz::toggle` is written and a
  replay flips the saved switch; rows K2327-P1/P2 forbid it).
- C-5 The palette does not use the wrappers' `-reset`/`-emitted`; it reads the log's file.
  Other: the wrappers' way (changes what a start from the palette leaves, issue 2303).
- C-10 The palette leaves NO line where a door said that it did nothing. Other: the comment
  `# declined: <command>`, as the menu's wrapper leaves.
- C-11 The count sits in `door_press_declined` and `tab_made_none` (one line each), not in a
  fourth wrapper known to `door_press_wrapper`. Other: make `palette_run` a wrapper there
  (touches every caller's `switch`).
- C-12 `tkwait visibility` is no wait for an answer. Other: every `tkwait`.
- C-6 A failed entry leaves `# failed: <command>` (it left nothing in the log before, only a
  line on stderr). Other: nothing.
- C-7 A quiz question was added (`Command palette`), though the brief leaves it to "a designer
  sees something new". Other: none.
- C-8 The stamp's `tree=` is `9274565467e`: the base's name is all digits at nine characters,
  and the stamp's grammar wants a letter.
- C-9 Row K2327-P5 turned by its glob, not by a new expectation of the entry's own line.

## What the driver must decide

- Nothing of F1 or F2 is built; both are older and beside the item.
- C-3: whether the palette is to write the bare command of a form's entry before the piece on
  the menu entries at whose form a replay waits.
- The Waveforms row after the join with issue 2358.

## Join

- `palette_run` (`src/action_registry.tcl`) is issue 2327's and 2342's ground: my lines are
  the four around `by_hand` (`set row`, `palette_line_begin`, `palette_line_ran`,
  `palette_line`); `settings_by_hand_begin` / `_end` are called as before and BEFORE
  `palette_line`. Grep after a merge: `::settings_by_hand_end $note $cmd` then `::palette_line
  $pnote $row $cmd $rc` (the quiz proof quotes the second).
- A piece that teaches `menu_pick_begins_gesture` (or the table's `nolog` column) about the
  form entries is followed by the palette with no change: `palette_line_due` asks both.
- `door_press_declined` and `tab_made_none` (`src/xschem.tcl`) are issues 2192's, 2252's and
  2329's ground: my line is the first of each body (`door_did_nothing_note`), before `lassign
  [door_press_wrapper] w own`. A piece that adds a proc of that kind (a door that tells its
  wrapper it did nothing) calls `door_did_nothing_note` too, or the palette writes that
  door's live line.
- `tests/run_regression.tcl`: one line in each list before `test_no_untitled_litter`.
- The quiz bank: my entry is the last of the file; `info complete` says 1.

## About my own runs

- Every start behind the guard, niced, one process tree at a time.
  No `kill`; two background tasks of my own that slept in the guard were ended with the
  harness's TaskStop (a look run's replay, and the third batch before its last three steps,
  which the fifth batch then ran). The guard waited twice: 4320 s from 13:31 (the hold of gate
  12) and 4200 s from 14:51 (gate 13). Five starts ended at a timeout: the suite's first
  `--logdir` run at the launcher's 200 s (row C7 stood at a box; 13:07), my own run of it with
  a 90 s watchdog (rc 124; 13:08), and three sessions of the look probe (rc 124: each stood at
  the product's `Read-only view` box, which belongs to the new window, where my answerer did
  not look until the last run). Each may have left an undo folder
  `/tmp/xschem_emergencysave_*`: not listed, not removed.
- One slip: the second batch was started under an outer `timeout 300` around runners that
  hold longer ones (point 108). It ended in time; nothing was cut.
- No start of mine wrote `/tmp/Xschem.log*`, read by the files' times: the newest was
  `18 23:57:57` at 13:26, after my first runs; at 16:10 four files there are newer (13:58,
  14:12, 14:28 and 15:10 of the 19th), every one inside my two waits in the guard, when no
  process of mine ran (my runs: 12:51 to 13:28, 14:43 to 14:48, 16:00 to 16:08). TMPDIR
  `/home/analog/t15/o5` is empty: the three look sessions that ended at their timeout each
  left a folder `xvfb-run.*` with one `Xauthority` file there, which I removed by name after
  seeing that no process of mine lived. Autosave files in the copy: 0 at the start, 0 at the end.
  Nothing was started on the user's screen; no schematic of the tree was saved.
- Time: 12:50 to 16:10 by `date`, of which 142 minutes in the guard and about 80 of work.

## The repair of the session log's second piece (19 December, 17:03 to 17:30): the note arm of Ctrl-Shift-N, the arms that had no row, the palette's comment of a door that did nothing (issue 2359)

After the second reading of the part above (`/home/analog/gbs15/driver/verify15_O5.md`: one
older fault in the item's own key, four small things). Records:
`/home/analog/gbs15/R15/O/p16/` (`before/`: the files as they stood; `pass.diff`: this pass
alone; `runs/`: every run; `probes/`, `look_*`: the look). Nothing committed.

### What is built

- **Ctrl-Shift-N on a `lib/cell` note** (`cadence::open_file_readonly_newwin`,
  `utils/cadence_nav.tcl`) wrote `xschem set readonly 1` and no line for the window. Both
  arms of the key now end in one proc, `cadence::new_window_readonly`: where a window came
  that was not there before (found by its path in `xschem windows`), its line `xschem
  new_schematic create_window noalert <the sheet>` is written, the window is made read-only
  and `xschem set readonly 1` is written; where none came, nothing is written and nothing is
  made read-only.
- **The palette leaves `# declined: <command>`** where a door inside the entry's command said
  that it did nothing and wrote nothing itself (`palette_line_due` answers 2,
  `src/action_registry.tcl`); an entry marked `nolog` leaves none.
- **`tkwait visibility` is counted as a wait again** (the arm is out): see the six arms below.
- No change of code for Alt-i's box; a Limit names it.

### The note arm: reds first, the rows, the cases

On the key file as it stood (`runs/red2_nogui_filesasstood.out`, no display; and
`runs/red4_logdir_keyfile_asstood.out`, a display and the session log): N1 N2 N3 N4 (N5) red
and nothing else. N2 is the reading's own finding: the log given again ended with ONE window,
the parent read-only, two wires. N3 and N4 showed a fault of the session itself: where no
window came, the key made the window it was pressed in read-only, and the wire after it was
refused.

| case | what the key writes | the log given again |
|---|---|---|
| a note, a new window comes (N1, N2; the look) | the window's line, then the read-only line | two windows, the cell's at level 0 and read-only, the parent editable with the wire drawn after going back |
| the cell already open in a window, no display (N3) | nothing (no window comes) | as the session: two windows, the parent editable with its wire |
| the cell already open in a window, the question `Already open` answered OK (N5; the look, real keys) | the two lines for the third window | three windows, both of the cell read-only, the parent editable with both wires |
| the same, answered Cancel (the look, real keys) | nothing | two windows, the parent editable with both wires |
| every place taken (N4) | nothing | the parent editable with its wire; no window more than the log's own lines make |
| a note that names no cell (N4) | nothing | the same |

No case was found where the log given again opens a window, makes a sheet read-only or draws
a line that the session did not.

**Met while driving by real keys, and cured in the same proc.** With the cell already open and
the question answered OK by a real key, the new window was up and the window the key was
pressed in was in front again when the open was back. A first cut of the helper (the new
window read as "the window in front") wrote nothing there and left the third window
EDITABLE and without a line: the replay had two windows where the session had three
(`look_session2.txt`, `look_replay2.txt`). The window is now found by its path
(`look_session3.txt`, `look_replay3.txt`: three windows in both, both of the cell
read-only). Row N5 answers the same box through `test_dialog_answer` and does not meet that
state (it passed on the first cut: `runs/mut3_frontonly_logdir.out`); row N6 makes the state
by hand and is red on the first cut (`runs/mut4_frontonly_logdir.out`).

### In the user's form

`probes/look_note.tcl`, `look.sh` (the Cadence key file sourced, tabs on, a private display,
`tests/headless/real_keys.py`): a real click on the note (picked: type 16), real
Ctrl-Shift-N (a second window on the cell's sheet, level 0, read-only), a real click back in
the parent, `w`, two clicks, Escape (the wire), the note clicked and the key again (the
question answered by its own button, OK in run 3, Cancel in run 4), a second wire. Then a
fresh xschem on the same parent, the real Tools > `Replay action log...` clicked in the menu
bar and the log's name typed into its chooser by real keys. Run 3: session and replay both
`.drw` editable with 4 wires, `.x1.drw` and `.x2.drw` on the cell's sheet at level 0,
read-only. Run 4: both `.drw` editable with 4 wires and `.x1.drw` read-only. Two slips of my
probe, both run again: the wire needs `w`, a click, a click with the key file (run 1 drew
none); my box answerer destroyed the box after pressing OK, which the door took as Cancel
(run 1).

### The arms that had no row

| arm | row | red by |
|---|---|---|
| `door_did_nothing_note` in `door_press_declined` | C10 (`Open selected schematic in new window` at a full house: the door refuses by its own sentence) | the count taken out of that proc |
| Alt-i writes no line where nothing opened | B3 (every place taken) | the line written at answer 3 |
| Alt-i writes its line where the window that shows the symbol comes in front | B4 (the key again from the parent) | the line left out at answer 2 |
| Ctrl-Shift-N's lines only where a window came | N3, N4 | the guard taken out of the helper (first and final helper) |
| the table's `nolog` mark | C11 (an entry of the suite's own, marked and unmarked) | the mark not read |
| `tkwait visibility` not counted as a wait | none: **the arm is out** | |

One cycle with the five mutations at once (`mutants.sh`: the binary rebuilt, the suite on two
arms, the files put back and compared, the binary rebuilt; md5 of the binary after it as
before it): `runs/mut_nogui.out` B3 B4 N3 N4 red; `runs/mut_logdir.out` B3 B4 N3 N4 C10 C11
red; every other row green. The guard of the final helper alone: `runs/mut2_guard_nogui.out`,
N3 N4 red. **No session can be written for `tkwait visibility`:** the Tcl of the tree calls
it for forms, boxes and a window to read (`.dialog`, `.alert`, `.symview`), which the rule's
other arms see, and the engine calls it only at a start that writes a picture; so the exemption went
out and every `tkwait` counts.

### The palette's comment

On the palette as it stood (`runs/red3_logdir_palette_asstood.out`): C9 and C10 red (no
comment). Row C9 is turned (it read "no line"; it now reads the comment `# declined: xschem
new_schematic create` and no live line). No row of another suite turned: the palette's entry
of `Replay action log...` is marked `nolog` and leaves nothing, as rows P3 of the suites of
issues 2294 and 2240 read; where a door writes its own comment the log gained a line and the
palette adds none.

### The papers

Issue 2359: the note arm in "What a designer did and saw" and "What it does now" (the
sentence "already wrote its two" is gone); the Limit of forms (for `Edit` the menu bar and
the palette leave the same engine's comment; the other entries were not picked by the bar);
a Limit that with the Cadence key file Alt-i is that file's `i`; a Limit for the box `Unable
to open file` at a replay of Alt-i's line and why the line stays; the timer's comment only
with `WVDIAG` set; Open 1's other option is a comment; the Limit "a door that did nothing
leaves no line" is gone; rows N1 to N6, B3, B4, C9 to C11. Issue 2313: the Limit names the
note arm, the key file's `i` and the box. `TEST_LESSONS.md`: five lessons more in the block
of this issue. Source comments: the rule over `palette_line`, `door_did_nothing_note`.

### The runs on the copy as it stands

`test_doors_write_their_line_2359`: **11 | 11 | 24** (no display | display | display with the
session log), after the last change (`batch2.txt`). Neighbours, with the session log: 2294
(40), 2240 (54), 2192 (32), 2252 (38), 2329 (57), 2342 (8), 2327 key (44), 2327 menu tick
(43), 2313 (74), 2000, `test_cadence_window_hop_log`, `test_close_window_force`, 2348 (35),
`test_selflog_grep_guard` (396); no display: 2240 (7), 2192 (5), 2252 (12), 2342 (2), 2327
key (2), 2327 menu tick (6), 2000, `test_startup_quiz` (838). `ISSUE-STAMP: ok (0
problems)`; `check_lists.tcl`: 0 stray entries, the quiz bank complete. All PASS. The suites
of issues 2294 to 2327 and the quiz ran before the last change of `utils/cadence_nav.tcl`.
Two of them read that file: `test_startup_quiz` (a proof of the bank reads it) and
`test_key_setting_value_in_log_2327` (its rows C source `src/cadence_style_rc`, which sources
it). Both are green on the copy as it stands: the closing read ran them
(`/home/analog/gbs15/driver/close15_O5.md`), and the last pass below ran them again. The
item's suite, the four suites that go through the key file's procs, 2313 and the stamp ran
after that change. The whole regression was not run.

### Choices of my own

- **R-1** Where no window comes, Ctrl-Shift-N on a note no longer makes the window it was
  pressed in read-only (a change of what the session does, not only of the log).
- **R-2** Both arms through one proc: the block arm's read-only line is now written only
  where a window came too (no session reaches the difference).
- **R-3** The new window is found by its path; the window that was in front after the open
  is left in front (after the question that is the window the key was pressed in).
- **R-4** The palette's order: the `nolog` mark first, then "the log gained a line", then the
  door's count. An entry that waited at a form which was given up, whose door wrote nothing,
  gets the comment, as the menu's wrapper writes it.
- **R-5** `door_press_declined`'s `nothing` (a second press of Quit) is not told apart: its
  only caller's entry is marked `nolog`.
- **R-6** Row C11 by an entry of the suite's own; rows N1 to N4 draw the wire through the
  engine's own events, since a script's `xschem wire` writes no line.

### What I did not drive

- The note's cell open in a TAB (the engine asks the same question there); every place taken
  on a display by a real key (row N4 runs in a child without a display).
- Alt-i by a real key on a display (rows B1 to B4 go through the engine's key entry); the
  box `Unable to open file` at a replay (the reading's measurement stands).
- The Waveforms-window row for issue 2358: not in this base; after the join.
- The whole regression.

### About my own runs

Every start behind the guard, niced, one process tree at a time; the guard never made me
wait. No `kill`; no start ended at a timeout. Two rebuilds of the binary for the mutants;
the files compared after each put-back. TMPDIR `/home/analog/t15/o5` is empty; nothing was
started on the user's screen; no schematic of the tree was saved. Time: 17:03 to 17:30 by
`date`.

## A last pass on the papers of issue 2359, and one measurement on both trees (19 December, 18:00 to 18:07)

After the closing read (`/home/analog/gbs15/driver/close15_O5.md`: three small things, all in
the papers). No line of `src/`, `utils/` or a suite is changed. Records:
`/home/analog/gbs15/R15/O/p18/` (`before/`, `pass.diff`, `probes/pal_open.tcl`, `look.sh`,
`session_*.txt`, `replay_*.txt`).

- **Three sentences.** Issue 2359 and the lesson in `TEST_LESSONS.md` now say that after the
  question `Already open` the window the key was pressed in MAY be in front again when the
  open is back (met in one session by real keys; in five other sessions the new window was
  in front), and that the helper finds the new window by its path for both states. The
  sentence above about the suites run before the last change of the key file is corrected
  (two of them read that file). Open 4's title says "came".
- **Left as they are by this pass's rule:** the helper's comment in `utils/cadence_nav.tcl`
  and the comment over row N6 in the suite state the first of the two states as what
  happens after the question.

**The measurement.** The palette's `Open selected schematic in new window` with nothing
selected, by real keys on a private display, the Cadence key file sourced and the tabs on:
Ctrl-Shift-P, the label typed, Return; the box `topn.sch is already open in this tab or
window` answered by a real click on its OK; one wire by `w`, a click, a click, Escape in the
tab that came; then the log given again by `replay_action_log_run` in a fresh xschem on the
same sheet.

| tree | places open in the session | the log's lines | places after the replay, and the wire |
|---|---|---|---|
| Before (`/home/analog/g15o5v`, `927456546`) | two tabs on `topn.sch`: `.drw` with 2 wires, `.x1.drw` in front with 3 (the wire `100 50 250 50` there) | `xschem wire 100 50 250 50` alone | one tab, `.drw`, 3 wires: the wire is in the first tab |
| After (`/home/analog/g15o5b`) | the same | the same | the same |

Before does the same as After: older, and no cure is built here. The issue's first Limit
names the case as measured. (`session_before1.txt`, `replay_before1.txt`,
`session_after2.txt`, `replay_after2.txt`; `session_after1.txt` is a first run that stopped
at a slip of my probe, which took a tab's path for a widget, before the wire.) The Before
tree is unchanged after the runs (`git status --short` empty, the binary's md5 as before).

Runs on the copy as it stands: `ISSUE-STAMP: ok (0 problems)`;
`test_doors_write_their_line_2359` with the session log 24;
`test_key_setting_value_in_log_2327` with the session log 44; `test_startup_quiz` without a
display 838. All PASS. No suite reads `doc/claude/TEST_LESSONS.md` (the suites that name it
do so in comments). Every start behind the guard, which never made me wait; no `kill`, no
start ended at a timeout; TMPDIR `/home/analog/t15/o5` is empty.

After that pass, by the driver: the two comments it left (the helper's in
`utils/cadence_nav.tcl`, the one over row N6 in the suite) now say that the window the key
was pressed in MAY be in front again, as the papers do. No line of code is changed by it.

## Issue 2359 after its join with issue 2358: Ctrl-Shift-N with a Waveforms window open (19 December, 18:20 to 18:36)

On the joined state (`b5e5ceb77`, the copy `/home/analog/g15o5j`). No line of `src/` or
`utils/` is changed; the suite gained rows W1 to W4, the issue file one Limit, the lessons
two. Records: `/home/analog/gbs15/R15/O/p19/` (`before/`, `pass.diff`, `probes/wv_csn.tcl`,
`look.sh`, `session_*.txt`, `replay_proc_*.txt`, `replay_menu_*.txt`, `runs/`).

**Measured first, by real keys** (a private display, the Cadence key file sourced, tabs on, the
session log; `session_b4.txt` the block arm, `session_n4.txt` the note arm; three earlier
runs of the block arm and two of the note arm gave the same lines). A Waveforms window with one waveform was brought up by a
script's steps, as issue 2358's suite brings it up; then a real click on the block (on the
note), real Ctrl-Shift-N, in the window that came a real click on its device, a real click
back in the parent, and a wire by `w`, a click, a click, Escape. Each log was then given
again in a fresh xschem with NO Waveforms window, once by `replay_action_log_run` and once
by the real Tools > `Replay action log...` with the log's name typed into its chooser.

| | block arm | note arm |
|---|---|---|
| places in the session | `.drw` the parent, editable, 3 wires (the new one `100 50 250 50`); `.x1.drw` the Waveforms window; `.x2.drw` the block's sheet, level 0, read-only, its device selected | the same (`.x2.drw` the note's cell) |
| the log's lines, in order | `xschem select_at -10 -30 -pick ...` ; `xschem new_schematic create_window noalert <blk.sch>` ; `xschem set readonly 1` ; `xschem select_at -10 -30 -pick ...` ; `xschem new_schematic switch .drw <topn.sch> sheet` ; `xschem unselect_all` ; `xschem wire 100 50 250 50` | the same but for the first (`xschem select_at 30 -190 -pick ...`) |
| the replay, by the proc and by the menu | ENDED (answer 1; no box, no sentence): `.drw` the parent, editable, 3 wires with `100 50 250 50`; `.x1.drw` the block's sheet, level 0, read-only, its device selected | the same |

The new window has another name in the replay (`.x1.drw`) than in the session (`.x2.drw`);
the key's lines and the work after it name no window but `.drw`, and every line was carried
out in the window the session did it in.

**Not done by real keys:** the device in the new window was not let go. A click on nothing
there (three places tried, the view made wider by script for the last) and the Escape key
left it selected in every session; I did not read why (my probe or the read-only window).
So the later click on it wrote no line, and a later line that names the new window was not
made by real keys: row W3 makes it with the engine's own lines.

**The rows** (a display and the session log; the session in the suite's own xschem with the
viewer opened by the procs of `wave_xy_lib.tcl`, the replay in a fresh child on the same
display, the Command window up there):
- `W1-2359`: with the viewer holding `.x1.drw`, the key on a block opens `.x2.drw` on the
  block's sheet, read-only, the parent not; the key's two lines stand in order.
- `W2-2359`: the lines up to the wire given again with no Waveforms window: no line raised,
  `.x1.drw` on the block's sheet at level 0 and read-only, the parent editable with the wire.
- `W3-2359`: with the later lines `xschem new_schematic switch .x2.drw <blk.sch>` and `xschem
  select_all`: the replay STOPS at the first (answer 0) and the Command window says `# replay
  STOPPED in {<the log>}: xschem new_schematic switch .x2.drw: no tab or window of that name
  is open here, so the lines after this one would land on another sheet. Nothing was changed
  by this line. Open the tabs as the session that wrote the log had them, then give the log
  again.`; nothing is selected by it in any window, and the windows are as in W2.
- `W4-2359`: W1 and W2 on a `lib/cell` note.

No replay drew, closed, made read-only or dropped anything in another window than the
session did. The stop of W3 is the limit issue 2358's file names (a replay does not go on at
a window whose name is shifted); the issue file of 2359 says so, with no promise.

**One change of the suite's child:** the child that is given a log brings the Command window
up when it has a display (`ciw_create`), as a designer's session has it, and prints what
the replay said; without it a stopped replay says nothing a row can read. Rows A2, B2, B4, N2
to N4 run their children without a display and are as they were.

Runs on the copy as it stands (`batch.txt`): `test_doors_write_their_line_2359` **11 | 11 |
28** (no display | display | display with the session log);
`test_a_replay_goes_on_where_its_session_went_on_2358` with the session log 77; all PASS.
`ISSUE-STAMP: ok (0 problems)`; `check_lists.tcl`: 0 stray entries, the quiz bank complete.
The rows were not seen red: they hold what the code as it stands does, and no cure is built.
Every
start behind the guard, niced, one process tree at a time, each under a timeout; no `kill`;
nothing started or changed in `/home/analog/g15trunk`; TMPDIR `/home/analog/t15/o5j` is
empty. The guard made one start wait: the stamp's check, 5400 s (18:34:50 to 20:04:50; a
HOLD file had come up at 18:34:01, after the suites' runs had ended). My own work: 18:20 to
18:35, and the closing lines after the wait.

After that pass, by the driver: the two skip lines of the suite name rows W1 to W4, and the
reason of the first now says what holds for all the rows it names (the palette, the engine's
question about a cell already open and the key beside a Waveforms window are windows). After
it the suite: 11 | 11 | 28, all PASS; `ISSUE-STAMP: ok (0 problems)`.

**Read afterwards (19 December, 20:09 to 20:15; measured only, no file changed; records
`/home/analog/gbs15/R15/O/p20/`): the device that stayed selected was the probe's doing, not
the window's.** A real click on empty canvas lets the device go in every scene tried: the
parent, the window Ctrl-Shift-N opened (read-only, and after `xschem set readonly 0`), the
parent made read-only, a second editable window, and the same two in the copy before this
issue. The three clicks of the earlier probe: one was inside the device's own box (the new
window comes zoomed full on its one small device); one was 0.6 sheet units outside it, where
by `action_pos()` a press takes the crosshair's place, snapped to the grid, on the box's
edge (read from the code and from the click lines, not measured at that pixel); one was off
the canvas and off the screen. Escape keeps the selection with `escape_deselects 0`, the
setting as shipped (`escape_do()` in `src/callback.c`), and lets it go with 1.

## Found by the landing's whole regression (19 December, 20:47 to 22:01)

The whole regression of the merge copy with issues 2358 and 2359 ended with four counted
lines in two suites, both this item's own and neither a fault of xschem:

- `tests/headless/test_snprintf_fmt_1608.tcl` (the no-display lane): its row `G11` builds a
  small program from `src/util.c` alone, linked against the suite's own stand-in functions.
  This item's `log_front_due()` asks `wave_viewer_was_open()` (`src/xinit.c`), for which the
  suite had no stand-in, so the program did not link and every row that needs it failed. The
  suite gained the stand-in. It is the one suite of the tree that links a source file this
  way (a search of `tests/` for its stand-in file's name finds it alone).
- `tests/headless/test_tab_menu_save_names_its_tab_2344.tcl` (the display arm): rows
  `T2344-V1` and `T2344-V3` open a Waveforms window and then compare the session log's lines.
  A tab's line there now ends with the word this item adds beside a Waveforms window; the two
  rows held the form before it. They were turned; row `T2344-V2`, which gives that log again
  in an xschem with no Waveforms window, passed unchanged in the same run.

After the repair, in the item's copy: the first suite passes on its one arm (no display),
the second on both of its arms. Neither suite was in the joined runs before the whole
regression: the first is not a reader of the session log, and the second's rows that read
it run on the display arm only.

## A test's repair: the suites of issues 2358 and 2359 leave the shared test home and the X pointer as they found them (20 December, 03:38 to 04:09)

Found by the second reading of the patch for the other tree
(`/home/analog/gbs15/driver/portread15l.md`, its point 1 and finding M1): there a row of a
later suite (`test_calc_pick`, row PG25) was red whenever
`test_a_replay_goes_on_where_its_session_went_on_2358` had run earlier in the same start. No
file of `src/` is changed; no commit. Built in `/home/analog/g15h1` (a linked copy at
`d5f04737f`); records in `/home/analog/gbs15/R15/H1/p1/` (`before/`, `pass.diff`, `h1/`).
Every start below is one start of `tests/headless/run_suites.sh` on a private display with
openbox, behind the guard.

### What the suite of issue 2358 left (measured first, the suite as it stood with the new row alone)

| arm | made in the test home | changed, gone | the X pointer, start to end |
|---|---|---|---|
| display | `.xschem/geometry`, 5944 bytes (crc32 `f2d33728`) | nothing | (960,540) to (81,207) |
| session log (`--logdir`) | `.xschem/geometry`, 5944 bytes (crc32 `eb68b2d3`) | nothing | (960,540) to (81,207) |

`.xschem/geometry` is the file of the windows' places. `store_geom` (`src/xschem.tcl`)
writes it at a window's close and at the program's end (called from `src/scheduler.c` and
`src/xinit.c`). After the suite it held 66 lines, written by the suite's second xschems: 64
places under the names of the suite's own fixture sheets, and `untitled.sch` and
`untitled-1.sch` at `700x480+0+0`. `untitled.sch` is the name every later suite's first
window has, so that line is the one that reaches the suites after it. The pointer was left
where the last second xschem had put the real one (`real_keys.py`). Outside the suite's own
row, the home after the whole start held that file and the window manager's own log
(`.cache/openbox/openbox.log`, the harness's).

### The same red in this tree?

| one start, private display | `test_calc_pick` | PG25 |
|---|---|---|
| the suite as it stood, then `test_calc_pick` | ALL PASS, 177 checks | green |
| the order the other tree's list had: the suite as it stood, `test_annot_show_menu`, `test_ase_cosim`, `test_ase_current_repair`, `test_ase_netlist_doors_keep_windows_2213`, `test_ase_plot`, `test_ase_plot_difference_1727`, `test_ase_plot_outputs`, `test_ase_replace_keeps_1765`, `test_ase_window`, `test_calc_pick` (one suite of that list is not in this tree), once | 2 FAILED (175 passed) | RED, 2 rows (the window in front is `.x1.drw` where the row expects the first window): the same red as in the other tree |
| the same order with the CURED suite in the first place, once | ALL PASS, 177 checks (all eleven suites PASS) | green |

### The cure, in the suite alone: nothing is written (the first of the two ways)

1. `child`: every second xschem is started with a HOME OF ITS OWN inside its own folder
   (`exec env HOME=<its folder>/home ...`).
2. The suite's own xschem keeps no window places: `proc ::store_geom {args} {}` right after
   the home and the pointer are noted (its own windows' closes and its own end would write
   the same file).
3. The pointer is put back where the suite found it (`real_keys.py`, `m:<x>,<y>`), after the
   rows' own `catch`, so also where a row failed or the suite stopped early.

Why this and not "note what the home held and put it back": it is smaller (three places, no
copy of the home), it cannot go wrong where a row fails, and above all it never deletes or
rewrites a file of the home. A suite that restored a home would, run by hand with a person's
own home, delete what that person or another session made there meanwhile.

### The row

`O2358-Y`: at the suite's end the home's listing (every file: name, size, crc32; the suite's
scratch folder apart) equals the listing at its start, and the pointer stands where it
stood. The listing is taken of a test home only (the harness's throwaway, or the folder
named by `XSCHEM_TEST_HOME`); with a person's own home the row prints `skip:` and nothing
is walked. Red first on the suite as it stood, both arms: `1 FAILED (77 passed)`, the row
saying `{+ .xschem/geometry 5944 ...} {81 207}` where it expects `{} {960 540}`.

From outside, the cured suite between snapshots (`h1/ptr.tcl`, a probe in a suite's shape
that writes the home's listing and the pointer; twice before the suite, once after; display
arm, an empty folder as the test home): after a plain start and end the home holds
`.xschem/geometry` of 42 bytes (a plain xschem's own main window, written at its end); after
the cured suite's start and END it holds the same file with the same hash, and the pointer
is at (960,540) in all three. On the session-log arm the home after the cured suite alone
holds the window manager's log and nothing else.

### The suite of issue 2359, measured the same way (the probe before and after)

| arm | checks | what it left | the pointer |
|---|---|---|---|
| display | 11 | nothing (`.xschem/geometry` as a plain start leaves it, same hash) | (960,540), not moved |
| session log | 28 | `.xschem/geometry` grown from 40 to 143 bytes: `topn.sch`, `untitled.sch` and `top.sch` at `1110x761+808+0`, `blk.sym` at `1110x740+0+285` | (960,540), not moved |

It leaves places on the session-log arm (the rows that open windows run there only), so it
is cured the same way: `t_child` gives every child a home of its own, the suite's own xschem
has `proc ::store_geom {args} {}`, and a row `H1-2359` (the same listing and pointer, given
at every end of the suite through `t_finish`). It does not move the real pointer, so nothing
is put back there. Red first on a copy with the row and no cure,
session-log arm: `1 FAILED (28 passed)`, the row saying `{+ .xschem/geometry 143 ...} {960 540}`.
After the cure, between snapshots on the session-log arm: the file as a plain start leaves
it (40 bytes, the same hash before and after the suite), the pointer at (960,540); on the
display arm the home after the suite alone holds the window manager's log and nothing else.

The suite of issue 2362 is not in this copy: not measured.

### The runs after the cure

| start | verdict |
|---|---|
| the 2358 suite, no display | ALL PASS, 3 checks |
| the 2358 suite then `test_calc_pick`, display (the final text) | ALL PASS, 78 checks; ALL PASS, 177 checks, PG25 green |
| the 2358 suite, session log | ALL PASS, 78 checks |
| `test_home_isolation`, no display | ALL PASS, 123 checks (twice: after each suite's launcher changed) |
| `test_wave_close_tab_asks_2306`, no display / display | ALL PASS, 9 / 57 checks |
| `test_tab_menu_save_names_its_tab_2344`, no display / display | ALL PASS, 0 / 34 checks |
| `test_doors_write_their_line_2359`, no display / display / session log | ALL PASS, 12 / 12 / 29 checks |

`tclsh tests/headless/issue_stamp.tcl`: ok (0 problems). `check_lists.tcl` on this copy: no
double entry, `test_no_untitled_litter` last in both lists, no stray entry.

### Not driven

The cured suites in the other tree (the port carries them there); the whole regression and
its display lane; which of the suites between moves the pointer in the list's order (not
looked for: with the cured suite first the order is measured as a whole); a run by hand with
a person's own home (the rows' `skip:` there is read, not run); the suite of issue 2362. What
every plain xschem leaves at its own end (its main window's place under `untitled.sch`, 40
to 42 bytes measured) is the harness's own and is not changed here: a suite that needs its
first window at a known place still has to ask for it.

## The same repair, second part: the suites of issues 2360, 2361 and 2362 (20 December, 05:54 to 06:13)

The three suites that came in after the first part, measured and cured the same way. No file
of `src/` is changed; no commit. Built in `/home/analog/g15h2` (a linked copy at
`f4e134e74`); records in `/home/analog/gbs15/R15/H2/p1/` (`before/`, `red/`, `probes/`,
`runs/`, `snaps/`, `pass.diff`). Every start is one start of `tests/headless/run_suites.sh`
on a private display with openbox, behind the guard.

### What each suite left (measured first, each suite alone as it stood)

From outside: an empty folder as the test home, the probe `probes/ptr.tcl` (the home's
listing, the lines of `.xschem/geometry` and the pointer) twice before the suite and once
after, one start a suite and arm (`runs/b_*.out`, `snaps/b_*`).

| suite | arm | in the test home | the X pointer, start to end |
|---|---|---|---|
| `test_wave_relayout_waits_2362` | display | `.xschem/geometry` written again (42 bytes before and after, crc32 `bab0e2e5` to `3656a1dc`) | (960,540) to (1916,1076) |
| | session log | the same file written again (40 bytes, `5fc6fca7` to `40c42217`; its one line `untitled.sch 1110x761+808+0`) | (960,540) to (1916,1076) |
| | no display | nothing | none |
| `test_a_pin_that_left_its_net_is_said_2360` | display | the same file written again (42 bytes, `811b09be` to `926ccc67`; the line `untitled.sch 1110x761+404+132` with a later time) | (960,540) to (1354,865) |
| | session log | written again (40 bytes, `e88b54c5` to `51f55997`; `untitled.sch 1110x761+808+0`, a later time) | (960,540) to (1758,733) |
| | no display | nothing | none |
| `test_large_move_no_display_2361` | display | nothing (`.xschem/geometry` 42 bytes, `b1cc5150` before and after, the same line) | (960,540), not moved |
| | session log | nothing (40 bytes, `ce64df77` before and after) | (960,540), not moved |
| | no display | nothing | none |

On every arm the listing held nothing else than that file and the window manager's own log.
The line's third word is a time, so the hash moves with every writing. For the suite of
issue 2360 the place in the line is the same before and after; for that of issue 2362 the
probe did not yet write the lines at its first start (the size is the same before and
after, one line). No place of a fixture's sheet and no second line was left by any of the
three: what reaches a later suite here is the pointer (the suite of
issue 2362 parks it in the screen's corner, that of issue 2360 leaves it where its last real
click was).

Who writes: the engine's `load` branch of `scheduler()` calls `store_geom` as well as a
window's close and the program's end do. The second xschems of the suite of issue 2362 load
their bench with the shared home; the suite of issue 2360 starts no second xschem and loads
its bench in its own window. A suite that sources `scratch.tcl` writes nothing at its own
end (`__scratch_cleanup_all` turns `store_geom` off there), which is why the suite of issue
2361, whose children have no display, leaves nothing.

### The rows, red first on the suites as they stood (the row alone, no cure; `red/`)

One start an arm, the three suites in the order 2362, 2360, 2361, a throwaway home.

| row | display | session log | no display |
|---|---|---|---|
| `E1` of the suite of issue 2362 | RED: `{+ .xschem/geometry 40 faff4f1d} {1916 1076}`, expected `{} {960 540}` (`1 FAILED (15 passed)`) | RED: `{+ .xschem/geometry 40 d44b5e80} {1916 1076}` | green (the rows that open windows need a display) |
| `D2360-H1` | RED: `{~ .xschem/geometry 40 4488ea93 was 40 faff4f1d} {1758 733}`, expected `{} {1916 1076}` (`1 FAILED (30 passed)`) | RED: `{~ .xschem/geometry 40 788954e0 was 40 d44b5e80} {950 997}` | green |
| `O2361-H` | green | green | green |

`O2361-H` was never red: that suite leaves nothing and has no cure. The row is there because
it costs no second start; it brings the two listing procs it needs and nothing else.

### The cure, in each suite alone

- The suite of issue 2362: `child` starts every second xschem with a home of its own in the
  scratch folder (`exec env HOME=<scratch>/home_<role> ...`); the suite's own xschem has
  `proc ::store_geom {args} {}`; after the rows' own `catch` the pointer is put back where
  the suite found it (`real_keys.py`, `m:<x>,<y>`). The second line is the first part's and
  was not measured apart here: this suite's own xschem loads no sheet and opens no second
  window today.
- The suite of issue 2360: `proc ::store_geom {args} {}` after the fixtures are read, and
  the pointer put back after the last group (each group catches its own error).
- The suite of issue 2361: nothing.

### The runs after the cure

| start | verdict |
|---|---|
| ONE start, display, an empty folder as the home: the probe twice, the suite of 2362, the probe, that of 2360, the probe, that of 2361, the probe, `test_calc_pick`, `test_wave_viewer` | all PASS: 16, 31, 9, 177 and 538 checks |
| ONE start, session log, the same with the probes and the three suites | all PASS: 16, 31, 9 checks |
| ONE start, no display: the three suites, `test_home_isolation` | all PASS: 3, 27, 9 and 123 checks |

The counts before were 2 / 15 / 15, 26 / 30 / 30 and 8 / 8 / 8 (no display / display /
session log): each suite has one row more on each arm, no `skip:` line more. Between the
snapshots before and after each cured suite the pointer is at (960,540) every time. Around
the suite of issue 2362 `.xschem/geometry` has the same hash before and after on both arms
(`45298e88`, `a4b91742`). Around the other two the line keeps its place and its size and
carries a later time, and by that time it was written when the probe before the suite
ended (the snapshot is taken inside the probe's own run, and the probe does not source
`scratch.tcl`); what the suite itself writes from its start to its last row is what its
row holds.

`tclsh tests/headless/issue_stamp.tcl`: ok (0 problems). `check_lists.tcl` on this copy: no
double entry, `test_no_untitled_litter` last in both lists, no stray entry.

### Not driven

The whole regression and its display lane; the cured suites in the other tree; a run by hand
with a person's own home (the rows' `skip:` there is read, not run); a second xschem's own
`note:` about its home (its home is no longer the harness's throwaway by name, so
`scratch.tcl` may print its note into that child's output file in the scratch folder: not
read); `O2361-H` on a suite changed so that it leaves something.

## A replay goes on at a tab or window whose internal name is shifted (20 December, from 05:59): issue 2363

The piece issue 2358 named in its first Limit and its Open 1, built the way of the driver's
recommendation: the log says which name a new tab or window got, and the replay keeps the
session's name beside the name here. Issue file:
`doc/claude/issues/2363-a-replay-goes-on-at-a-tab-or-window-whose-name-is-shifted.md`. Suite:
`tests/headless/test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363.tcl`, in both
lists. Base `ad64bbb83`; nothing committed.

## What is built

- **The writer** (`src/util.c`): `log_front_due()` notes, in an xschem where a Waveforms
  window took a place (`wave_viewer_was_open()`), the ONE schematic tab or window that is
  there and was not known at the live line before; `log_made_write()` writes `xschem
  new_schematic made <name>` right after the live line, on every way out of `log_action()`
  and at the end of `log_action_noecho()`. Two or more made since the live line before: no
  name for any. No Waveforms window: no line, the log as it was.
- **The engine tells the replay what it makes** (`src/xinit.c`): `replay_made_tell()`, at
  the successful end of `create_new_window()` and of `create_new_tab()`, while the replay
  door runs a file: the name and the number (`window_number`) of the new one, to
  `replay_made_note` (`src/xschem.tcl`), which keeps it with the file and the line number of
  the line being carried out (`replay_line_at`, from `info frame`).
- **The `made` line at the replay** (`src/scheduler.c`, the `new_schematic` branch;
  `replay_made_line`, `src/xschem.tcl`): an entry `session's name -> {name here, number}`
  only where the line right before it made exactly one tab or window here. Typed by hand, in
  a script or a sourced file the line changes nothing and answers the count.
- **A line that names a place** (`replay_name_line()` in `src/scheduler.c`, for `xschem
  new_schematic switch|switch_no_tcl_ctx|destroy|detach <place>` and the short `xschem
  switch <place>`; `replay_name_line`, `replay_name_done`, `replay_name_failed` in
  `src/xschem.tcl`): a name with an entry is carried to the entry's tab or window (the line
  is given again with the name here; `replay_mapped` lets it pass the checks of issue 2358
  once), after the sheet is compared where the line names one; a name with no entry goes on
  to `replay_place_line()` as before. `replay_open_list()` gives the tabs and windows here
  with their numbers and sheets.
- **The stops** (`replay_name_stop`): the five sentences of the issue file, each with the
  line as the log has it; the short line `The replay stopped at a line that names a window`
  is said the way issue 2358's is.
- **The entries go at the outermost door's start** (`replay_quit_arm`).
- **A tip of the day**: `replay-follows-window-name-of-log`, topic `Separate windows` (3 of
  6 with it; `Where a replay stops` holds 6 and is full). Statement 235 characters,
  explanation 393. No older tip said that a replay stops at a window made after a Waveforms
  window (looked for: `of that name`, `another name`, `internal name`, `stops at`).
- **The papers**: the issue file; issue 2358's file (its Open 1 keeps its text and gains
  the one line; its first Limit is a pointer; two more Limits and its Tests name the rows
  that changed).

## The rows, and how each was seen red

The suite in its final rows was run on the code before (the four source files of
`ad64bbb83` put back and built, then the final ones put back and built: `o6/before.verdict`):
display **20 FAILED (8 passed)**, no display **1 FAILED (2 passed)**. Red there: `X1 W1 W2
T1 T2 F1 D1 B1 U1 L1 S1 S2 G1 G2 G3 G4 G5 G6 G7 G8`. Green there, and why: `W3` and `K1`
(guards: a log of before, a session without a Waveforms window), `W4` and `W5` (the replay
in an xschem that already has a second window, and where a Waveforms window is open: the
names are the session's there, so the code before went through too; they hold that an entry
does no harm), `L3` (no name for a line that makes two: the code before writes none
either), `Z`, `Y` (nothing left behind), and `L2` in the form it had then (that log named no
place again; the row was then made to visit every tab and window it made, and in that form
it was NOT run on the code before).

Mutants, each built and the suite run (`o6/mut.verdict`):

| taken out | rows red |
|---|---|
| in `src/xschem.tcl`: the line-number test of `replay_made_line`; the two-makings note of `replay_made_note`; the other-name test, the sheet test of `replay_name_line`; the still-open test of `replay_made_line`; the close and the `detach` arms of `replay_name_done`. In C: `if(made != 1)` of the writer; the door test of the `made` line; the writer's gate always open | `G7`, `G8`, `G3`, `G4`, `G2`, `G5`, `G6`; `L3`; `X1`; `K1`, `B1` (11 red, display) |
| the writer's gate always closed | `W1 W2 T1 T2 F1 D1 B1 U1 L1 S1 S2` (11 red, display) |
| `replay_made_tell()` not called | `X1` (no display) |
| `!mapped_call` out (a carried line meets the checks again) | `X1` (no display) |

After the mutants the four source files are the final ones byte for byte (`cmp`), and built.

## Stopped: a road on which a carried line lands in a tab that is not the session's

Found at 07:08 by reading, measured at 07:12 (`/home/analog/gbs15/R15/O/p21/nest/`: the two
probes, their logs and reports), with no display and the tabs on. Building stopped there, as
point 4 of the brief says; NO rule was added for it.

- **The road**: a log that gives another log again. A session in which a log was replayed
  holds the door's own line `replay_action_log_run <file> <bytes> <checksum>` (issue 2294);
  given again, that line runs the inner file inside the outer replay. The names are ONE list
  (`::replay_names`) for every file the replay runs: the entry an inner `made .x1.drw` makes
  stays when the inner file has ended, and a later line of the OUTER log that names `.x1.drw`
  (the outer session's own tab) is carried to the tab the inner log made.
- **Measured** (`nest/made/report.txt`): inner log `xschem new_schematic create`, `xschem
  new_schematic made .x1.drw`, `xschem wire 0 0 100 0`; outer log `xschem new_schematic
  create`, `xschem wire 0 100 100 100`, `replay_action_log_run inner.log 84 393f1ce0`,
  `xschem new_schematic switch .x1.drw {untitled-1.sch}`, `xschem wire 0 200 100 200`. The
  door answers 1, no word; `.x1.drw` 1 wire, `.x2.drw` 2 wires; `::replay_names` is
  `.x1.drw {.x2.drw 5}`. The outer log's last wire is in the tab the inner log made.
- **The same without the inner `made` line** (`nest/nomade/report.txt`; what the code before
  does at that line): `.x1.drw` 2 wires, `.x2.drw` 1: as the session.
- Both tabs show a never-saved sheet, so the sheet's check lets the line through. A line
  that names no sheet (a close by a window's corner while another is in front) would be
  carried the same way whatever the sheets are: read, not driven.
- **What the names would have to be** (not built): kept for each file under way; an inner
  file's entries end with it; a line looks its name up from the innermost file outward (in
  the outer session the inner log's lines were resolved that way too); the engine's note of
  a making kept for every file under way, so that the outer log's own `made` line after the
  door's line finds its tab. About 25 lines of `src/xschem.tcl` in `replay_made_note`,
  `replay_made_line`, `replay_name_line`, `replay_name_done`, and rows of two logs.

## The runs on the copy as it stands

Every start behind the guard, niced, one process tree at a time, private display.

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363` | ALL PASS (3) | ALL PASS (28) | ALL PASS (28) |
| `test_a_replay_goes_on_where_its_session_went_on_2358` (rows turned) | ALL PASS (3) | ALL PASS (84) | ALL PASS (84) |
| `test_window_line_at_change_of_front_2313` (rows `VSa`, `VSb` turned) | ALL PASS (0 checks: its rows need a display) | not run | ALL PASS (74) |
| `test_startup_quiz` (after the tip and the last change of a source file) | ALL PASS (842) | ALL PASS (927) | ALL PASS (927) |
| `test_snprintf_fmt_1608` | ALL PASS (48) | | |
| `test_doors_write_their_line_2359` | in the 86 | | ALL PASS (29) |
| `test_wave_close_tab_asks_2306` | in the 86 | | ALL PASS (64) |
| `test_log_ends_as_session_2241` | in the 86 | | ALL PASS (73) |
| `test_form_given_up_is_no_live_line_2329` | in the 86 | | ALL PASS (57) |
| `test_action_log_dispatch`, `test_alt2_new_tab_and_menu_keys_1981`, `test_apply_hilight_log`, `test_ase_campres_other_window_after_campaign_2088`, `test_ase_design_window_ro_1761`, `test_ase_dialogs`, `test_ase_kept_state_named_in_log_2258` | in the 86 | | ALL PASS (17, 41, no count, 14, 7, 408, 13) |

- **The 86**: every registered suite of the no-display list whose name holds `log` or
  `replay`, or `tab`, `tabs`, `window`, `windows`, `newwin`, `detach` as a word, with
  `test_home_isolation` (123 checks) and `test_issue_stamp` (102): 86 of 86 PASS
  (`o6/fam_nogui.txt`, `o6/f_n_*.out`).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
  `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15o6`: two terminators, 620
  and 614 entries, no entry twice, none outside the lists, the quiz bank complete.
- **NOT RUN, because building stopped**: the rest of the display list. It was 194 suites
  on `--logdir` (`o6/t1.full.txt`, `o6/t2.full.txt`, `o6/t3.full.txt`: the registered log,
  replay, tab and window family, and every suite that names `wviewer::open`); the first 12
  ran (the table), the lists were then emptied so that the batch ended by itself. Not run:
  182 of the 194, by name `o6/t1.full.txt` from its 13th line on and all of
  `o6/t2.full.txt` and `o6/t3.full.txt`; among them nearly every suite that names
  `wviewer::open` (102 by `o6/list_viewer.txt`).

Rows of other suites turned, each with its reason in its name:
`tests/headless/test_a_replay_goes_on_where_its_session_went_on_2358.tcl`: `N1` (the log
gains the name's line), `N2`, `N7`, `N8`, `N9` (the replay goes on where it stopped), `P2`
(the close closes the session's window), `B3` (the close is reached and asks its box;
answered Cancel it stops); new there `N2b`, `N8b`, `P2b`, `B3b` (what a log of before does,
the old expectations) and `R5c`, `R6b` (the logs of `R5a`, `R6` with their names).
`tests/headless/test_window_line_at_change_of_front_2313.tcl`: `VSa` (the File menu's `Open
in new window` beside a real Waveforms window: its line is followed by the name), `VSb`
(that log given again ends as the session; it stopped at the window's line).

## In the user's form (a private display, real keys and a real pointer)

Driven in the suite's second xschems, the log given again in a fresh one: Ctrl-n, Ctrl-w,
Shift-Tab, Return and Escape at the `UNSAVED data` box as real keys; lines typed in the
Command window; the tab bar's `+` by its button's command; the window's corner by the
script the window manager's button runs. NOT driven in the user's form, door by door:
Ctrl-Shift-N and Ctrl-Shift-X (the fixture's block could not be descended into from the
second xschem: `l_s_d(): Symbol not found`), File > `Open in a new window or tab` in my own
suite (issue 2313's row `VSa` picks it in the menu), the tab menu's Open entries, File >
Open recent, the Library Manager, the tab menu's other-view entry, Alt-i, the Command
palette's rows, ASE-L's Session > `Design Window`, `xschem schematic_in_new_window` typed,
`detach` by its door (row `G6` is a log written by hand), the Cellview form's buttons, the
Load form's further files, Make symbol; every stop row `G` is a log written by hand; the
nested road above is two logs written by hand with no display.

## Gaps I know of

- The road above: not safe, not cured.
- The display list was not run to its end (above).
- `L2` in its last form (every made tab and window named again) was not run on the code
  before; its first form was green there.
- The reason `is no longer open` has no row (an entry's tab closed by a road the entry does
  not see).
- Form A (a word on the making line) was not driven on the code before: read only.
- The tip says a replay "ends as the session did": true on the driven roads; the nested
  road is not in it.
- No lesson was added to `doc/claude/TEST_LESSONS.md`.

## Findings

### F1 (mine, HIGH): a log that gives another log again carries an outer line to the inner log's tab
The heading `Stopped` above. A regression against the code before on that road.

### F2 (mine, LOW): the writer names by "made since the live line before", not door by door
A tab or window made by a step that writes no line gets its name after the next live line;
given again that line makes none, the name is not followed, and its lines stop the replay
(rows `S1`, `S2`). No road was found on which that puts a line into another tab: the one
tried, a door that opens a sheet a tab already shows, writes `# declined:`.

### F3 (older, LOW): doors that make a tab and write no line
`cellview_edit_item`, `cellview_edit_sym`, `hier_traversal`, `load_additional_files`,
`make_symbol_dialog` call `xschem load_new_window <file>` with no `tab_door_log`; a replay
does not make those tabs. Not changed.

## Choices of my own (one card line each)

- C-1 A line of its own (`xschem new_schematic made <name>`), not a word on the making
  line. Other: a word (every making command and the code before would have to take it).
- C-2 The log's one writer writes it, for the ONE tab or window made since the live line
  before. Other: each door writes the name it read from the engine.
- C-3 An entry only where the `made` line is the file's next line after a line that made
  exactly one tab or window here. Other: after the last making, wherever it stands.
- C-4 An entry is the engine's number of the tab or window (`window_number`), not its name.
- C-5 A `made` line whose line before made none does not stop the replay; the first line
  that names it does. Other: stop at the `made` line.
- C-6 `detach` ends the entry and a later line that names it stops. Other: the name goes
  by itself again, as issue 2358 has a name with no entry.
- C-7 A name with no entry that here is the tab or window of another name's entry: a stop
  at the line that names it. The brief names that case at the making; the number makes it
  impossible there.
- C-8 A second `made` line for a name whose tab or window the replay still holds open: a
  stop there.
- C-9 Typed by hand the `made` line answers the count of tabs and windows and raises
  nothing, as the code before answered a word it does not know.
- C-10 The line is echoed in the Command window like any line of the log (the issue file's
  Open 1).
- C-11 The tip is under `Separate windows`.
- C-12 In issue 2358's suite the old expectations were kept as rows of a log of before
  (`N2b`, `N8b`, `P2b`, `B3b`), beside the turned rows.
- C-13 The batch of other suites was ended by emptying its lists (no signal) when the road
  was found.

## What the driver must decide

- F1: whether the names are kept for each file under way (the cure named above), or a
  nested log's `made` lines are not followed at all, or the item is put back.
- F2 / C-2: whether the generic writer stays or each door writes its name.
- The issue file's three Opens (the echo of the line; `detach`; a tab made with no line).
- Whether the display list is run to its end before or after F1's cure.

## Cards

1. **A replay goes on at a window made after a Waveforms window**: built for one log; not
   finished (F1).
2. **The session log gains a line**: `xschem new_schematic made <name>` after the line of a
   door that made a tab or window, only where a Waveforms window had taken a place.
3. **A close carried to a window with unsaved work asks its box**, as before.

## About my own runs

- No `kill` of any kind; no wait at the guard (0 s at every start; no HOLD stood); no
  commit; `NUMBERING.md` not touched; nothing written outside `/home/analog/g15o6`,
  `/home/analog/gbs15/R15/O/p21/` and `/home/analog/t15/o6` (left empty).
- The red of the first rows was taken on the unchanged binary and Tcl before `make`
  (06:14, 18 FAILED of 22); the final rows once more on the code before (06:57, above).
- Records: `/home/analog/gbs15/R15/O/p21/` (`before/` the files as they stood, `o6/` the
  runs, the mutants, the lists and the suite's parts with their generator, `nest/` the
  road, `pass.diff`).

## Issue 2363, the names kept for each file under way (20 December, from 07:20): the cure of the nested replay

The driver's decisions after the stop (`/home/analog/gbs15/R15/rulings15_O6.md`), built in
the same copy; nothing committed. This part's own change is
`/home/analog/gbs15/R15/O/p21/pass2.diff` (against the work as it stood, kept in
`O/p21/standing/`); the first part's diff stays `O/p21/pass.diff`.

## What is built

All of it in `src/xschem.tcl`; no C changed, no build.

- **One list of names for each file under way**: `::replay_names` is `file -> {name ->
  entry}`, the files being those of `replay_quit_files`. `replay_made_line` enters a `made`
  line's name in the list of the file whose line it is, and no other.
- **A file's list goes when the door leaves the file**: `replay_names_drop`, called by
  `replay_quit_disarm`, which the door reaches at the file's end, at a stop and at an error
  (both of its callers hold the file's run in a `catch`). All lists go at the outermost
  door's start (`replay_quit_arm`), as before.
- **A line looks in the list of its own file only** (`replay_name_line`,
  `replay_name_done`): the innermost file under way. No line is carried by an entry of
  another file.
- **Where its own file holds no entry for the name** (`replay_name_line`): a file further
  out holds an entry for that name, or a file under way holds a live entry whose tab or
  window here bears that name: a stop, said as the other stops are (`replay_name_stop`: the
  sentence in the Command window, the short line in the status line). Three sentences: the
  one the own file's case had, and two that say `This log is being given again by a line of
  another log, and ...` (the issue file quotes them). Else `{}`: the line goes on to
  `replay_place_line()` as issue 2358 has it.
- **The engine's note of a making for each file under way**: `replay_lines_at` gives every
  file under way with the number of its line that is being carried out (from `info frame`);
  `replay_made_note` keeps the note for each of them (`::replay_made` is `file -> {line name
  number}`, or `{line}` where that line made two or more); `replay_line_at` is the innermost
  file's alone.

## The rows, and how each was seen red

Red first on the work as it stood (`src/xschem.tcl` of before this part put in place, the
suite in its last form; outputs in `/home/analog/gbs15/R15/O/p21/red2/`):
`full_standing_disp.out` **9 FAILED (28 passed)**: `X1 XN NA NB NC ND NF NG NE2`;
`full_standing_nogui.out`: `X1 XN` red. What each showed there:

| row | on the work as it stood | now |
|---|---|---|
| `XN`, `NA` (the probe's two logs; no display and display) | `.x1.drw` 1 wire, `.x2.drw` 2: the outer log's last wire in the inner log's tab; a name left after the replay | `.x1.drw` 2, `.x2.drw` 1; no name left |
| `NB` (an inner line names a name the outer log holds) | carried to the outer log's tab, its wire drawn there, no word | the inner log stops with the sentence, its wire drawn nowhere |
| `NC` (an inner log that ends by a stop) | the outer log's later wire in the inner log's tab; a name left | the outer log's line goes to its own tab; no name left |
| `ND` (three logs deep) | a stop at the inner log's `made` line (the name was held for the middle log's tab) | every log's wires in its own tab (4, 3, 2) |
| `NF` (an inner line names a name that here is the outer log's tab) | a stop with the own file's sentence | a stop with the sentence that names the other log |
| `NG` (the outer `made` after the door's line of an inner log that made two) | not followed, with the reason `made no tab or window here` | not followed, with the reason `made two or more` |
| `NE2` (a real session's log given again) | a stop at the tab's line (`was not made by the replay`) | ends as the session did |
| `X1` (its count of names after the replay) | 1 | 0: a log's names end with it |

`NE1` (the real session) was green on the work as it stood: the writer is not changed.

**Measured first, then rowed**:
- What the door does to the outer file when an inner file stops: THE OUTER LOG GOES ON with
  the line after the door's line and the door answers 1 (older; rows `NB`, `NC` hold it as
  it is).
- What a real session writes after the door's line (Tools > `Replay action log...` picked
  in the menu of a second xschem beside a Waveforms window, the chooser a stand-in that
  gives the file; the inner log makes one tab): `replay_action_log_run inner.log 151
  5a46336f` and right after it `xschem new_schematic made .x2.drw` (row `NE1`).

Mutants of this part's lines, each alone, the rows of the nested logs on the display
(`o6/chainA.verdict`, `o6/m2_*.out`):

| taken out | rows red |
|---|---|
| the drop of a file's names at `replay_quit_disarm` | `XN NA NB NC ND NF NG` (a name left after the replay) |
| the own file (every line looks in the outermost file's list) | `XN NA NB NC ND NF` |
| the stop where a file further out holds the name | `NB` |
| the stop where the name here is a tab a file further out made | `NF` |
| the note kept for the files further out | `NG NE2` |
| the two-makings arm of the note | `NG` |

With none taken out the same rows are green (11 checks), and `src/xschem.tcl` is this part's
text byte for byte (`cmp`).

## The runs on the copy as it stands

Every start behind the guard, niced, one process tree at a time, private display; no wait
at the guard.

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363` | ALL PASS (4) | ALL PASS (37) | ALL PASS (37) |
| `test_a_replay_goes_on_where_its_session_went_on_2358` | ALL PASS (3) | ALL PASS (84) | ALL PASS (84) |
| `test_doors_write_their_line_2359` | ALL PASS (12) | ALL PASS (12) | ALL PASS (29) |
| `test_window_line_at_change_of_front_2313` | ALL PASS (0: its rows need a display) | ALL PASS (74) | ALL PASS (74) |
| `test_startup_quiz` | ALL PASS (842) | ALL PASS (927) | ALL PASS (927) |
| `test_snprintf_fmt_1608`, `test_home_isolation`, `test_issue_stamp` | ALL PASS (48, 123, 102) | | |

`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
`tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15o6`: two terminators, 620
and 614 entries, no entry twice, none outside the lists, the quiz bank complete.

**The lists** (`o6/b_nogui.txt`, `o6/b_logdir.txt`, `o6/b_unreg.txt`: every registered suite
that names a `replay_` proc or `wviewer::open`, with the log, replay, tab and window family):

- no display: 196 of 196 PASS (`o6/b_n_*.out`).
- `--logdir`: 20 of the 240 run, all PASS (`o6/b_l_1.out`, `o6/b_p_1.out`):
  `test_ase_kept_state_named_in_log_2258` (13), `test_ase_replay_starts_no_simulation_2257`
  (27), `test_block_tab_closes_without_a_word_2077` (23), `test_count_word_after_tab_2280`
  (15), `test_door_refuses_while_another_command_waits_2110` (22),
  `test_door_refuses_while_form_holds_typed_2170` (20), `test_fullscreen_own_window_2345` (29),
  `test_given_up_doors_leave_comment_2192` (32),
  `test_held_click_in_scope_close_tab_beside_viewer_2328` (26),
  `test_key_setting_value_in_log_2327` (44), `test_tab_bar_doors_write_their_lines_2292` (49),
  `test_tab_menu_save_names_its_tab_2344` (34), `test_wave_close_tab_asks_2306` (64),
  `test_replay_door_writes_its_file_2294` (40), `test_log_lines_replay_as_the_session_went_2232`
  (62), `test_replay_door_1619` (65), `test_replay_door_asks_once_over_unsaved_work_2240` (54),
  `test_log_ends_as_session_2241` (73), `test_form_given_up_is_no_live_line_2329` (57),
  `test_tab_line_that_makes_none_stops_replay_2252` (38).
- **NOT RUN, because building stopped again**: 220 of the 240 on `--logdir` (the names of
  `o6/b_logdir.txt` but for the 20 above) and the 30 suites of neither list
  (`o6/b_unreg.txt`). No row of another suite went red in what ran; none was turned in
  this part.

## Stopped again: after a stop of the inner log the outer log goes on in the tab in front

Found at 07:48 by reading what rows `NB` and `NC` had measured (a stop of an inner log does
not stop the outer one), driven at 07:50 as a real session and its log given again
(`/home/analog/gbs15/R15/O/p21/nest2/`: `session_new_disp.out.why`,
`session_standing_disp.out.why`, the probes with no display and their reports). Building
stopped there; no rule was added.

- **The session** (a second xschem, the tabs on, the Cadence keys, a Waveforms window open):
  the tab bar's `+` (a tab `.x2.drw`, never saved, nothing drawn), Shift-Tab to the main
  tab, a wire and a save; Tools > `Replay action log...` picked in the menu (the chooser a
  stand-in) with a log of another session, of two tabs and no Waveforms window, that names
  ITS `.x2.drw` (`xschem new_schematic create`, twice; `xschem new_schematic switch .x2.drw
  {untitled-1.sch}`; `xschem wire 0 0 100 0`). In the session that line went by its name to
  the session's own `.x2.drw` and drew there; one more wire by hand went there too. Report:
  `after the inner log: front .x2.drw {.drw:2 .x2.drw:1 .x3.drw:0 .x4.drw:0}`, `at the end:
  ... .x2.drw:2 ...`. The log holds NO window's line after the door's line.
- **Given again, as built in this part**: `door raised 0 answer {1}`, `at the end: front
  .x3.drw {.drw:2 .x1.drw:0 .x2.drw:0 .x3.drw:1}`. The inner log stopped at its line (a
  name the outer log holds); the outer log went on and drew its last wire in `.x3.drw`, the
  inner log's second tab, where the session never drew.
- **Given again on the work as it stood** (one list): `at the end: front .x1.drw {.drw:2
  .x1.drw:2 .x2.drw:0 .x3.drw:0}`: as the session (the never-saved sheets' running numbers
  apart).
- **The same two logs without the name's line** (what the code before the item writes and
  does; no display, logs written by hand in the session's form, `report_real_nomade_new.txt`):
  `front .x2.drw {.drw:2 .x1.drw:0 .x2.drw:2 .x3.drw:0}`: both wires in the inner log's
  first tab, no word.
- So: the code before the item is wrong here with no word; one list was right here and
  wrong on the road of the first stop; the names per file with a stop of the inner log
  cure the first road and leave this one, because the outer log goes on after an inner
  log's stop (older) and the session's log names no tab after the door's line.

## Gaps I know of

- The road above: not cured.
- The display list was not run to its end (the table of the lists).
- The three arms were run for the item's suite, the suites of issues 2358, 2359, 2313 and
  the quiz; the other suites that name a `replay_` proc or `wviewer::open` ran on the arms
  the lists say, not on all three.
- `NE1`/`NE2` drive ONE real session (the inner log makes one tab); the session above is
  a probe, not a row: a row that holds what is true there would hold the fault.
- The reason `is no longer open` still has no row.

## Findings

### F6 (mine with the decision built, HIGH): after the inner log's new stop the outer log draws in another tab
The heading `Stopped again`. A real session's road; the door answers 1.

### F7 (older, MED): a stop of an inner log does not stop the outer one
`replay_action_log_run` as a line of a log: where the inner file stops at a line, its stop
is said, the door's line returns, and the outer file's next lines are carried out in
whatever tab is in front (rows `NB`, `NC` hold it as it is). Every stop of an inner log
that the session did not have leaves the outer log's next line where the session's was
not. Not changed.

### F8 (older, LOW): the session's log holds no window's line after the door's line
A replay in a session can leave another tab in front than the one the log had in front;
the next live line gets no window's line (the session above). Read from the log; the
writer was not read for why.

## Choices of my own (one card line each)

- C-14 An entry of a file further out counts for the stop whatever it holds (a tab, or a
  name noted as not followed).
- C-15 The own file's case keeps its sentence; the two cases of a file further out say
  `This log is being given again by a line of another log, and ...`.
- C-16 A file's names are dropped where the door leaves the file (`replay_quit_disarm`),
  not also where it begins: the one drop has a mutant row.
- C-17 Rows `NF` (the other arm of the stop) and `NG` (two makings inside the inner log)
  were added beside the rows asked for.
- C-18 The batch was ended and started again around the probes by a stop file (no signal).
- C-19 The second stop is in the issue file as a heading and the stamp says `partial`.

## What the driver must decide

- F6: carry (one list, or the lookup from the innermost file outward), stop the OUTER log
  too when an inner log stops by one of the new sentences, or let the door of a log given
  inside a log leave the tab in front as it found it; or put the nested road back.
- F7: whether an inner log's stop ends the outer log (older, wider than this item).
- The suites not yet run.

## About my own runs

- No `kill` of any kind; no wait at the guard; no commit; `NUMBERING.md` not touched;
  nothing written outside `/home/analog/g15o6`, `/home/analog/gbs15/R15/O/p21/` and
  `/home/analog/t15/o6` (left empty). A probe suite was made in `tests/headless/`
  from the suite's own parts for the red runs, the mutants and the probes, and
  removed each time; it is not in the tree.
- `src/xschem.tcl` was put back to the work as it stood for the red runs and the two
  comparisons, and to this part's text after each (`cmp` with `O/p21/new/xschem.final.tcl`).

# Issue 2363, a log that stops ends the log that gave it (20 December, from 08:03)

Third part of this item, in the same copy `/home/analog/g15o6`, nothing committed. It
builds the driver's decision R7 of `/home/analog/gbs15/R15/rulings15_O6.md` (the
driver's, not the user's own); R1 to R4 stay as built, R8 (F8) is left.

## Measured first (one probe each, `O/p21/red3/measure_*`)

- **(a) A live session whose replay of a log stopped.** No Waveforms window: a wire, a
  save, Tools > `Replay action log...` (the chooser a stand-in) with a log whose second
  line names a tab that is not open, one more wire by hand. The stop is said in the
  Command window, and THE SESSION'S OWN LOG HOLDS THE DOOR'S LINE ALL THE SAME:
  `xschem wire 400 400 500 400`, `xschem save`, `replay_action_log_run inner.log 178
  <checksum>`, `xschem wire 0 200 100 200`. What follows the door's line is the hand's
  wire, with no window's line.
- **(b) That log given again, on the code before the item** (the four source files of
  ad64bbb83, built) **and on the work as it stood**: the inner log stops again at its
  line 2, THE OUTER LOG GOES ON, the door answers 1, the end is the session's (three
  wires). So F7 was true on a real nested log: the outer log went on after an inner stop;
  on this road it happened to end as the session, because the session had gone on by hand
  on the same sheet.

## What is built (`src/xschem.tcl`, Tcl only; no C file changed in this part)

- `replay_action_log_run`: where the file it ran stopped (a stop of the replay or an
  error of a line) and the door was given by a line of a file under way, it says the
  file's stop as before and then RAISES, as that line's error, `replay_action_log_run
  {<file>}: that log stopped at its line <n> (its own sentence is above). No later line
  was carried out: do the rest by hand, from the line after the one that log stopped at.`
  The file further out stops there by the door's own older way (`# replay STOPPED in
  {<that file>}: ...`), and its door raises in turn: one sentence a file, up to the door
  a person gave, which answers 0 and raises nothing, as before.
- `replay_ended_sentence` (the sentence, in the form of `replay_stop_sentence`),
  `replay_ended_line` (the line of the file given to `source`, from the error's own
  record), one line of `replay_action_log` (it notes that line in `::replay_ended_at`).
- `replay_action_log_dialog`: a line `replay_action_log_dialog` of a log (an older log's
  line; a person answers the chooser) whose chosen log stops puts its two notes back and
  raises the same error.
- NOT changed: a stop at a quit line that a person answered at its box (issue 2169; row
  `Q15` of its suite holds that the outer log goes on to its own quit line). A kept
  matter; named in the issue file's Limits.
- A tip of the day, `replay-inner-stop-ends-outer-log`, under `{The replay door's own
  line}` (3 of 6).

## Rows, red first on the work as it stood (`O/p21/red3/rows_standing_*`)

Display: 9 FAILED (34 passed): `XS NB NC NF NH NI NJ NK1 NK2`. No display: 1 FAILED (4
passed): `XS`. Of these `NK1` (the real session) was red by my own expectation of the
session's tab list alone (the list holds the Waveforms window's place); it was corrected
from the measurement, and `XS`, `NH`, `NI`, `NJ` also held a list written without its
braces, corrected the same way: their red on the work as it stood is the door's answer 1
and the wire drawn after the door's line (the reports are in the `.why` file).

- `NK1`, `NK2` (a): the real session beside a Waveforms window whose replay of another
  session's log went, by name, to the session's own tab; its log given again: the inner
  log stops at its line 3, the outer log stops at the door's line, the hand's wire is
  drawn nowhere (`.drw:2 .x1.drw:0 .x2.drw:0 .x3.drw:0`; before: `.x3.drw:1`), both
  sentences in the Command window.
- `NH`, `XS` (b): an inner stop where no log names a tab it made: the outer log stops.
- `NI` (c): an inner line that raises an error of its own (`error {...}`). Before, the
  door treated it as any stop: said it, answered 0 to the line and the outer log went on.
  Now the outer log stops at the door's line (line 2 named).
- `NJ` (d): three deep, three sentences, the outermost door answers 0.
- `NB`, `NC`, `NF` turned (they held that the outer log goes on); `ND`, `NE1`, `NE2`,
  `NA`, `NG`, `XN` unchanged and green (e).
- `XT`: a `replay_action_log_dialog` line whose chosen log stops (no display, a stand-in
  chooser), added after the dialog's change.
- Row `M4` of `tests/headless/test_replay_door_writes_its_file_2294.tcl` TURNED: the log
  of a session whose replay stopped at a failing line, given again, held `door 1` and the
  session's end; it now holds `door 0` and one wire (the hand's wire is not drawn).

## Mutants (`O/p21/o6/mut3.py`, no display, the text put back and compared after)

- `noraise` (the door's raise taken out): `XS`, `XT` red.
- `noline` (the line's number not read): `XS` red.
- `nodialog` (the dialog's raise taken out): `O2363-XT` red. The no-display rows on the work as it stood, with the final rows (`red3/rows_final_standing_nogui.out`): `O2363-XS O2363-XT` red.

## Runs (all behind the guard, niced, one at a time, a private display)

- The item's suite, final text: no display `a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 PASS (ALL PASS (6 checks))`; display `a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 PASS (ALL PASS (44 checks))`; session-log arm `a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 PASS (ALL PASS (44 checks))`.
- The suites of issues 2294, 2358, 2359, 2313: display: replay_door_writes_its_file_2294 PASS (ALL PASS (40 checks)); a_replay_goes_on_where_its_session_went_on_2358 PASS (ALL PASS (84 checks)); doors_write_their_line_2359 PASS (ALL PASS (12 checks)); window_line_at_change_of_front_2313 PASS (ALL PASS (74 checks)). No display: replay_door_writes_its_file_2294 PASS (ALL PASS (0 checks)); a_replay_goes_on_where_its_session_went_on_2358 PASS (ALL PASS (3 checks)); doors_write_their_line_2359 PASS (ALL PASS (12 checks)); window_line_at_change_of_front_2313 PASS (ALL PASS (0 checks)). Session-log
  arm: replay_door_writes_its_file_2294 PASS (ALL PASS (40 checks)); a_replay_goes_on_where_its_session_went_on_2358 PASS (ALL PASS (84 checks)); doors_write_their_line_2359 PASS (ALL PASS (29 checks)); window_line_at_change_of_front_2313 PASS (ALL PASS (74 checks)).
- The quiz suite and `test_home_isolation`, no display: startup_quiz PASS (ALL PASS (843 checks)); home_isolation PASS (ALL PASS (123 checks)). The quiz suite on the display: startup_quiz PASS (ALL PASS (928 checks)).
- Read for an inner stop and then run with no display alone: form_given_up_is_no_live_line_2329 PASS (ALL PASS (0 checks)); log_writes_name_once_2254 PASS (ALL PASS (9 checks)); new_tab_door_writes_its_line_2171 PASS (ALL PASS (8 checks)); replay_door_asks_once_over_unsaved_work_2240 PASS (ALL PASS (7 checks)); replay_says_refused_run_lines_2195 PASS (ALL PASS (2 checks)); replayed_quit_line_asks_2169 PASS (ALL PASS (13 checks)); tab_line_that_makes_none_stops_replay_2252 PASS (ALL PASS (12 checks)); way_down_that_stays_stops_replay_2253 PASS (ALL PASS (11 checks)); typed_replay_asks_at_quit_line_2229 PASS (ALL PASS (4 checks)).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`:
  both lists whole, no duplicate, no stray entry, the bank complete.
- An earlier run of the item's suite on the session-log arm (`o6/r_2363_logdir.out`) was
  red in `XS`, `NH`, `NI`, `NJ` by the list written without its braces alone, and the
  first display run of the new text (`o6/r_2363_disp.out`) in those and `NK1`; corrected,
  the runs above are the record.

## Not run, not driven

- The suites that name `replay_action_log_run` or a `replay_` proc beyond the five above
  (list `O/p21/o6/replay_named.txt`), the 220 on the session-log arm and the 30 in
  neither list: not started (the driver runs the lists in the merge copy). Read for an
  inner stop: `test_form_given_up_is_no_live_line_2329`, `test_log_writes_name_once_2254`,
  `test_new_tab_door_writes_its_line_2171`,
  `test_replay_door_asks_once_over_unsaved_work_2240`,
  `test_replay_says_refused_run_lines_2195`, `test_replayed_quit_line_asks_2169`: no row
  of theirs was found to hold an inner log that stops with the outer one going on, but
  they were run on this text with no display alone (all PASS). A suite whose session replays a log that stops and
  whose log is then given again would go red as `M4` did.
- The mutants were run with no display alone: the sentence's words are held by the
  display rows (`NB` to `NK2`) with no mutant of their own.
- The stop at a quit line inside an inner log: not driven on this text (not changed).

## The stop clause

With this built, no road was found on which a line of a log is drawn, or closes or
changes something, in a tab or window other than the session's where the code before the
item did not: after any stop of an inner log nothing more of any log is carried out. What
it costs is written in the issue file: a log of a session in which a replay stopped and
the designer went on by hand now stops at the door's line (measured (a), row `M4`), and
on the road of two sessions' names the replay stops where the session went on (Open 4).

# Issue 2363, the door's line says where its session's replay stopped (20 December, from 08:47)

Fourth part, on the door alone (`src/xschem.tcl`; no C file, nothing of the names kept
for each file). It builds the driver's decision R9 of
`/home/analog/gbs15/R15/rulings15_O6.md` (the driver's, not the user's own). The third
part stands under it.

## What is built

- **The writer.** `replay_action_log_run`: where a door that is not given by a line of a
  file ran a file that stopped (an error of a line; not the answered quit line), the
  record it keeps for its line gains one word, `replay_ended_word` of `::replay_ended_at`:
  the line's number, or `unknown`. The record is what every writer of the line passes to
  `replay_door_line`: `::replay_door_rec_last` for `replay_dialog_line` (the menu's and
  the palette's entry, `replay_action_log_dialog` typed), the argument of
  `replay_door_typed_line` (the door typed alone; `door_typed_given_up`, the typed line
  taken apart). `replay_action_log` typed by hand adds the word the same way before its
  own call of `replay_door_typed_line`. How each learns the outcome: all three are called
  after the file ran, with the record in hand. `replay_quit_line_under_way` (a session
  that ends inside the replay) writes `::replay_dialog_rec`, set before the file runs: no
  word, as before.
- **The reader.** A fourth optional argument `at` of `replay_action_log_run`. Given by a
  line of a file: the file stops at the line `at` names: answers 0, raises nothing; it
  stops with no `at`, or another: the third part's stop, `replay_ended_sentence` naming
  both lines where there are two; it runs to its end with an `at`: the stop with the
  sentence that it ran to its end here and stopped at its line <m> in the session.
- **Outside a replay** (pasted, typed, a script's call) the word is taken and compared
  with nothing; the door writes its own line for what happens here.
- The line: `replay_action_log_run <file> <bytes> <checksum> <line>`; a replay that ran
  to its end writes `replay_action_log_run <file> <bytes> <checksum>` as before.

## Rows, red first on the third part's text (`O/p21/red4/`)

- The item's suite, no display: 4 FAILED (7 passed): `XA XC XD XW`. `XB` (another line
  named) is green there for another reason: the older door refuses a fourth word, so the
  log that holds the line stops; its mutant below shows the row.
- `test_replay_door_writes_its_file_2294`, display: 6 FAILED (39 passed): `M3 M4 TS1 TS2
  OS1 OS2`. `M4b` (the older form) is green on both texts, as it must be.
- The display rows `NM NN NO NP` have the bodies of `XA XB XC XD`; they were not run on
  the third part's text by themselves.
- Rows: `M3` asserts the door's line with its word; `M4` is back to "ends as the session
  ended"; `M4b` the older form (stops at the door's line); `TS1`/`TS2` the door typed
  alone with a file that stops and its log given again; `OS1`/`OS2` the older command
  typed alone; `TS3`/`TS4` the door inside a typed line of several commands; `XA`/`NM` (a); `XB`/`NN` (b, two lines named in the sentence); `XC`/`NO`
  (c); `XD`/`NP` three deep, the middle door's line names the stop: goes on (`NJ`: it
  does not: climbs); `XW` what the door keeps for its line (the word after a stop,
  nothing after a whole run, its own word where it was given one). A replay that ran to
  its end writes the line as before: rows `M1`, `P1`, `T1`, `T6`, `T8`, `O1` of issue
  2294's suite, unchanged and green.

## Mutants (`O/p21/o6/mut4.py`, no display; the text put back and compared after)

- (a) the comparison out (always the stop): `XA XD` red.
- (b) any word goes on: `XB` red.
- (c) the stop of a log that runs to its end out: `XC` red.
- the writer's word out: `XW` red.

## The literal of the door's line beside a stop, suite by suite

Turned: `test_replay_door_writes_its_file_2294` (`M3`, `M4`; `M4b`, `TS1` to `TS4`,
`OS1`, `OS2` new). Read and left: `test_new_tab_door_writes_its_line_2171` (the line of a
session that ends inside the replay: no word), `test_replayed_quit_line_asks_2169` and
`test_replay_door_asks_once_over_unsaved_work_2240` (logs written by hand, their inner
logs do not stop by an error), `test_form_given_up_is_no_live_line_2329` and
`test_put_down_selects_2303` (they match `replay_action_log_run *`),
`test_log_writes_name_once_2254` (it takes the record off the end of the line: a word
after it would break that row if its session's replay stopped; it does not).

## Runs (behind the guard, niced, one at a time, a private display)

- The item's suite: no display `a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 PASS (ALL PASS (11 checks))`; display `a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 PASS (ALL PASS (53 checks))`; session-log arm `a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 PASS (ALL PASS (53 checks))`.
- `test_replay_door_writes_its_file_2294`: display `replay_door_writes_its_file_2294 PASS (ALL PASS (47 checks))`; no display `replay_door_writes_its_file_2294 PASS (ALL PASS (0 checks))`; session-log arm
  `replay_door_writes_its_file_2294 PASS (ALL PASS (47 checks))`.
- The suites of issues 2358, 2359, 2313, 2169, 2229, 2233, 2240, 2252 on the display: a_replay_goes_on_where_its_session_went_on_2358 PASS (ALL PASS (84 checks)); doors_write_their_line_2359 PASS (ALL PASS (12 checks)); window_line_at_change_of_front_2313 PASS (ALL PASS (74 checks)); replayed_quit_line_asks_2169 PASS (ALL PASS (32 checks)); typed_replay_asks_at_quit_line_2229 PASS (ALL PASS (21 checks)); session_ending_in_replay_writes_line_2233 PASS (ALL PASS (11 checks)); replay_door_asks_once_over_unsaved_work_2240 PASS (ALL PASS (44 checks)); tab_line_that_makes_none_stops_replay_2252 PASS (ALL PASS (38 checks)).
- The same eight, the quiz suite and `test_home_isolation` with no display: a_replay_goes_on_where_its_session_went_on_2358 PASS (ALL PASS (3 checks)); doors_write_their_line_2359 PASS (ALL PASS (12 checks)); window_line_at_change_of_front_2313 PASS (ALL PASS (0 checks)); replayed_quit_line_asks_2169 PASS (ALL PASS (13 checks)); typed_replay_asks_at_quit_line_2229 PASS (ALL PASS (4 checks)); session_ending_in_replay_writes_line_2233 PASS (ALL PASS (2 checks)); replay_door_asks_once_over_unsaved_work_2240 PASS (ALL PASS (7 checks)); tab_line_that_makes_none_stops_replay_2252 PASS (ALL PASS (12 checks)); startup_quiz PASS (ALL PASS (843 checks)); home_isolation PASS (ALL PASS (123 checks)).
- The quiz suite on the display: startup_quiz PASS (ALL PASS (928 checks)).
- The eight on the session-log arm: a_replay_goes_on_where_its_session_went_on_2358 PASS (ALL PASS (84 checks)); doors_write_their_line_2359 PASS (ALL PASS (29 checks)); window_line_at_change_of_front_2313 PASS (ALL PASS (74 checks)); replayed_quit_line_asks_2169 PASS (ALL PASS (32 checks)); typed_replay_asks_at_quit_line_2229 PASS (ALL PASS (22 checks)); session_ending_in_replay_writes_line_2233 PASS (ALL PASS (12 checks)); replay_door_asks_once_over_unsaved_work_2240 PASS (ALL PASS (54 checks)); tab_line_that_makes_none_stops_replay_2252 PASS (ALL PASS (38 checks)).
- `test_log_writes_name_once_2254` and `test_new_tab_door_writes_its_line_2171` on the
  display: log_writes_name_once_2254 PASS (ALL PASS (10 checks)); new_tab_door_writes_its_line_2171 PASS (ALL PASS (8 checks)).
- `test_replay_says_refused_run_lines_2195` and `test_put_down_selects_2303` on the
  display: replay_says_refused_run_lines_2195 PASS (ALL PASS (11 checks)); put_down_selects_2303 PASS (ALL PASS (127 checks)).
- `test_form_given_up_is_no_live_line_2329` on the display: form_given_up_is_no_live_line_2329 PASS (ALL PASS (57 checks)). The quiz suite on the
  session-log arm: startup_quiz PASS (ALL PASS (928 checks)).
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`:
  both lists whole, no duplicate, no stray entry, the bank complete.

## Not run

- Every other suite that names `replay_action_log_run` or a `replay_` proc (list
  `O/p21/o6/replay_named.txt`), the rest of the session-log arm's list and the suites in
  neither list: not started.
- The mutants on a display: the sentences of (b) and (c) are held by rows `NN` and `NO`
  with no mutant of their own.

## Choices

- The word is the bare number of the line, `unknown` where the error names none;
  `unknown` never matches (the stop).
- The word names the line, not the reason of the stop (a Limit).
- Outside a replay the word is taken and compared with nothing.
- A log that ran to its end where a word is given still says `# replayed action log`
  before the stop of the door's line.
- Rows `TS3`, `TS4` of issue 2294's suite (the door inside a typed line of several
  commands, with a file that stops) were added after the first runs; their red on the
  third part's text is `red4/2294_final_standing_disp.out`.
- The tip `replay-inner-stop-ends-outer-log` was changed so that its statement stays
  true.

# Issue 2363, what a line made is read when the line is back; the door's word before the answered quit line (20 December, from 12:31)

Fifth part: `src/xschem.tcl`, one line of `src/scheduler.c`, the item's suite, the box's
answer procs of issue 2358's suite (tests only), the issue file. It builds the driver's
decisions R10 to R14 of `/home/analog/gbs15/R15/rulings15_O6.md` (the driver's, not the
user's own) after a second reading of the fourth part. No commit.

## Measured first

- **The fourth part's text and binary, the new rows** (`O/p22/red5/rows_standing_*`): with
  no display 1 FAILED of 13 (`XQ`); on the display 8 FAILED, 57 passed (`XQ HV1 HV2 HV3 NQ
  QC QD QF`). `QC` and `QF` were red there by two faults of the rows themselves, found in
  that run's reports and repaired before the green runs: a wire typed by hand that touched
  a wire of the first session's log (the session joins the two, the replay does not: the
  counts differ), and the window in front after a quit line answered Cancel (it leaves the
  window it asked for in front). `XE` is green on that text: it is the row that was
  missing, and it is proven by its mutant.
- **Session > `Load State`** (`O/p22/o6/probe1_disp.out.why`, a probe suite made from the
  suite's own parts, run once and removed): a state on disk whose `viewer` says a Waveforms
  window is open, a log `ase::launch_for_current` / `ase::ui::load_state_replay <key>
  <state>` / `xschem new_schematic made .x2.drw` / `xschem new_schematic switch .drw` /
  `xschem new_schematic switch .x2.drw` / a wire. On the new text the door answers 0 and
  the replay stops at `xschem new_schematic switch .x2.drw` with the sentence of the line
  that brought a Waveforms window; the tabs are `.drw .x1.drw`, the bench has no wire. The
  road can be driven by a row: it is row `HV4`. A Waveforms window carries its mark as
  soon as `wviewer::open` returns, inside the line that brought it: the replay reads the
  mark when the `made` line is read, visits no window and waits for no timer.
- **The box that a late real key did not answer** (`O/p22/o6/probe3_disp.out.why`; three
  second xschems, each the session of row `U` up to the close by the window's corner, the
  first key withheld, every step written as it happened). The box of that close is Tk's
  own message box (`.x2.__tk__messagebox`, OK and Cancel), not `ask_save`'s `.dialog`:
  `ask_save_key` has no part in it. When the box is up Tk's keyboard is in its OK button
  and the X server's keyboard is in the box's own window, and both are still there 1.5 s
  later. (a) A real Return sent then, with no other step, answers the box. (b) After
  `focus -force <the box's button>` it answers the box. (c) After `focus -force <the
  box's top-level>` it does NOT: the keyboard leaves the button for the top-level
  (`FocusOut .x2.__tk__messagebox.ok`, `FocusIn .x2.__tk__messagebox`), the real key
  arrives there (`KeyPress W=.x2.__tk__messagebox K=Return`) and nothing is carried out:
  Tk's message box carries Return out only where the keyboard is in one of its buttons
  (`bind $w <Return> {if {[winfo class %W] in "Button TButton"} {%W invoke}}`,
  `msgbox.tcl`), and its `<FocusOut>` rule takes the button's default mark away, so every
  later key fails too. The main window's callback never saw the key (the box holds the
  grab). That is why a second key after `focus -force $b` stood at the box in the rows
  where a second window is closed by its corner. The same call was in the landed
  `answer_next` for a box that Tk does not report the keyboard in after 15 looks.

## What is built

- **What a line made is read when the line is back** (`src/xschem.tcl`).
  `replay_made_note` keeps every making of a line with its name and the engine's number;
  `replay_made_here` (new) reads them when the `made` line is read: those still open by
  name AND number that are no Waveforms window are the schematic tabs and windows the
  line made, with the writer's own test (`log_front_due()`, `src/util.c`).
  `replay_made_line` makes an entry only where that list holds exactly one; where it holds
  none and the line brought a Waveforms window the reason kept for the name says so (`was
  not made by the replay: the line before the line that named it brought a Waveforms
  window here and made no schematic tab or window`). `replay_open_list()`
  (`src/scheduler.c`) gives a fifth word for each open tab or window: 1 for a Waveforms
  window. The replay visits no window and sets no timer.
- **The door's word before the answered quit line.** `replay_action_log_run`: a file
  given by a line of another file that ends at its answered quit line (asked and
  answered Cancel, or an `exit force` refused) where the door's line holds a word raises
  `replay_ended_sentence <file> end <word>`: that log ran to its end here and stopped at
  that line in the session. With no word it answers 0 as before.
- **The line a file stopped at** (`replay_ended_line`): the LAST `(file "<path>" line
  <n>)` of the error's record, read line by line, the path taken whole between the first
  and the last double quote of its line.
- **The item's suite** (`tests/headless/test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363.tcl`):
  rows `XE`, `XQ` (every arm), `HV1` to `HV4`, `NQ`, `QA` to `QF` (the display). Its home
  row leaves out the one file `lane.display` at the top of the test home.
- **The box's answer in the second xschems** (the item's suite, and the same procs in
  `tests/headless/test_a_replay_goes_on_where_its_session_went_on_2358.tcl` as a change of
  its own, `O/p22/b9.diff` against `ad64bbb83`): `answer_next` sends one real key and
  `answer_again` looks 15 times, 100 ms apart; where the SAME box still stands (its path,
  its X window, its text) the keyboard is asked for `box_kbd` of the box and the key is
  sent again, at most 4 times; a box that stands after the last writes a line into the
  second xschem's report. `box_kbd`: the widget of the box that has the keyboard, else
  the one that had it last (`focus -lastfor`), else for Tk's message box its default
  button; never that box's top-level. `answer_next` cancels a look that is pending. A key
  is sent only while that box stands; the item's `answer_keys` (several boxes, one key
  each) does the same.
- **The issue file**: what a line made and when it is read; the Load State road; a log
  written by the code before lands as it landed before (a Limit, with the measured road);
  the door's word in the code before stops with Tcl's own sentence; the quit line's case
  of the door's word; the Limits on a path with a newline and on a close answered Cancel.

## Rows, red first on the fourth part's text

- The whole suite on the fourth part's text AND binary (`O/p22/red5/rows_standing_*`,
  the rows as first written): with no display 1 FAILED of 13: `XQ`; on the display 8
  FAILED (57 passed): `XQ HV1 HV2 HV3 NQ QC QD QF` (`QC`, `QF` by the rows' own two
  faults, above).
- The rows as they stand, on the fourth part's Tcl text with the new binary (the fifth
  word of the engine's list is not read by that text), the suite's short form on the
  display (`O/p22/red5/mini_standing_disp.out`): 7 FAILED (42 passed): `XQ HV1 HV2 HV3
  HV4 NQ QD`. `QA`, `QB`, `QC`, `QE`, `QF` are green there: they hold the sessions, the
  same answers and the door's line with no word, which this part does not change; `XE`
  is green there (its mutant below).
- On the new text: no display ALL PASS (13 checks), the display ALL PASS (66 checks),
  the session-log arm ALL PASS (66 checks).

## Mutants (`O/p22/o6/mut5.py`; the built text put back and compared after)

With no display, the whole suite, one mutant a run:

| mutant | what it takes away | rows red |
|---|---|---|
| `m1` | an entry is live by its name alone (the engine's number not compared) | `XE` |
| `m5` | the FIRST file of the error's record | `XQ` |
| `mq` | a path that holds a double quote is not read | `XQ` |
| `noraise` | the stop of an inner file does not raise | `XS XT XB` |
| `noline` | the line a file ended at is not read | `XS XA XD XW XQ` |
| `nodialog` | the dialog's line does not raise | `XT` |
| `ma` | a word that names the same line still stops | `XA XD` |
| `mb` | another line than the word's does not stop | `XB` |
| `mc` | a log that ran to its end where a word is given does not stop | `XC` |
| `mw` | the writer adds no word | `XW XQ` |

On the display, the suite's short form (49 checks), mutants of different procs in one run:

| mutants | what they take away | rows red |
|---|---|---|
| `r10a` + `r11` + `m1` | a Waveforms window is counted as made; the door's word is not compared at an answered quit line; an entry live by its name alone | `HV1 HV2 HV3 HV4` (`r10a`), `QD` (`r11`), `XE` (`m1`): 6 FAILED (43 passed) |
| `r10b` | everything a line made is counted, open or not, Waveforms window or not | `HV1 HV2 HV3 HV4 NQ`: 5 FAILED (44 passed) |

## The box's answer, proven by a variant (`O/p22/o6/variant.py`)

The variant withholds the FIRST real key of every box (`answer_next`, and `answer_keys`
in the item's suite): only a later look, 1.5 s after, can answer a box.

In this copy (the item's code, issue 2358's suite with its rows as turned for this item):

- VARIANT disp 2358: PASS ALL PASS (84 checks) (14:59:16)
- VARIANT logdir 2358: PASS ALL PASS (84 checks) (15:08:26)
- VARIANT disp 2363: PASS ALL PASS (66 checks) (15:27:07)
- VARIANT logdir 2363: PASS ALL PASS (66 checks) (15:36:22)
- with the first key sent (the suites as they are):
  - new disp 2363: PASS ALL PASS (66 checks) (14:56:19)
  - new logdir 2363: PASS ALL PASS (66 checks) (15:13:40)
  - new disp 2358: PASS ALL PASS (84 checks) (15:16:20)
  - new logdir 2358: PASS ALL PASS (84 checks) (15:18:55)
  - new nogui 2358: PASS ALL PASS (3 checks) (15:18:56)

Not measured: `b9.diff` alone on `ad64bbb83` (the landed product code and the landed
rows); the procs do not read the product's code.

## Runs (behind the guard, niced, one at a time, a private display; `O/p22/o6/chainF.verdict`, `chainG.verdict`)

- test_startup_quiz disp: PASS ALL PASS (928 checks) (15:19:47)
- test_replay_door_writes_its_file_2294 disp: PASS ALL PASS (47 checks) (15:20:05)
- test_replay_door_writes_its_file_2294 logdir: PASS ALL PASS (47 checks) (15:20:26)
- test_replayed_quit_line_asks_2169 disp: PASS ALL PASS (32 checks) (15:20:34)
- test_home_isolation disp: PASS ALL PASS (123 checks) (15:21:29)
- test_startup_quiz nogui: PASS ALL PASS (843 checks) (15:27:24)
- test_replay_door_writes_its_file_2294 nogui: PASS ALL PASS (0 checks) (15:27:24)
- test_replayed_quit_line_asks_2169 nogui: PASS ALL PASS (13 checks) (15:27:26)
- test_replayed_quit_line_asks_2169 logdir: PASS ALL PASS (32 checks) (15:27:32)
- test_doors_write_their_line_2359 disp: PASS ALL PASS (12 checks) (15:27:37)
- test_window_line_at_change_of_front_2313 disp: PASS ALL PASS (74 checks) (15:28:06)
- test_typed_replay_asks_at_quit_line_2229 disp: PASS ALL PASS (21 checks) (15:28:07)
- test_log_lines_replay_as_the_session_went_2232 disp: PASS ALL PASS (8 checks) (15:28:09)
- test_session_ending_in_replay_writes_line_2233 disp: PASS ALL PASS (11 checks) (15:28:14)
- test_replay_door_asks_once_over_unsaved_work_2240 disp: PASS ALL PASS (44 checks) (15:28:20)
- test_tab_line_that_makes_none_stops_replay_2252 disp: PASS ALL PASS (38 checks) (15:28:32)
- test_doors_write_their_line_2359 logdir: PASS ALL PASS (29 checks) (15:28:51)
- test_window_line_at_change_of_front_2313 logdir: PASS ALL PASS (74 checks) (15:29:19)
- test_typed_replay_asks_at_quit_line_2229 logdir: PASS ALL PASS (22 checks) (15:29:20)
- test_log_lines_replay_as_the_session_went_2232 logdir: PASS ALL PASS (62 checks) (15:29:56)
- test_session_ending_in_replay_writes_line_2233 logdir: PASS ALL PASS (12 checks) (15:30:01)
- test_replay_door_asks_once_over_unsaved_work_2240 logdir: PASS ALL PASS (54 checks) (15:30:09)
- test_tab_line_that_makes_none_stops_replay_2252 logdir: PASS ALL PASS (38 checks) (15:30:19)
- test_doors_write_their_line_2359 nogui: PASS ALL PASS (12 checks) (15:30:23)
- test_window_line_at_change_of_front_2313 nogui: PASS ALL PASS (0 checks) (15:30:23)
- test_typed_replay_asks_at_quit_line_2229 nogui: PASS ALL PASS (4 checks) (15:30:24)
- test_log_lines_replay_as_the_session_went_2232 nogui: PASS ALL PASS (9 checks) (15:30:25)
- test_session_ending_in_replay_writes_line_2233 nogui: PASS ALL PASS (2 checks) (15:30:25)
- test_replay_door_asks_once_over_unsaved_work_2240 nogui: PASS ALL PASS (7 checks) (15:30:26)
- test_tab_line_that_makes_none_stops_replay_2252 nogui: PASS ALL PASS (12 checks) (15:30:28)
- test_startup_quiz logdir: PASS ALL PASS (928 checks) (15:31:07)
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. `check_lists.tcl`: both lists whole, no duplicate, no stray entry, the bank complete.
- The guard held every start from 13:10 to 14:50 (`ok_to_run: waited 6001 s`).

## Not run

- `b9.diff` alone on `ad64bbb83` (the landed product code and rows): not run; the variant
  and the regular runs are of this copy.
- The whole regression: not run. `test_snprintf_fmt_1608`: not run (`src/util.c` is not
  changed by this part).
- The display mutants one by one, and on the whole suite: run two and three in one run
  on the suite's short form.
- Session > `Load State` by its menu entry's click: not driven (the door's command as a
  line of a log, row `HV4`).
- Every other suite that names a `replay_` proc, and the suites in neither list: not
  started.

## The stop clauses

- The replay visits no other window and sets no timer to learn what a line made: the
  mark of a Waveforms window is read from the engine's list of what is open, where the
  window stands, when the `made` line is read.
- A door's line with no word is read as before (rows `QE`, `QF`; row `Q15` of issue
  2169's suite): no log that the landed code replays to its end and whose session ended
  there is stopped.
- Rows of landed suites that turned: none. Issue 2358's suite (3, 84, 84 checks), issue 2294's (0, 47, 47) and issue 2169's (13, 32, 32) pass as they stood on the three arms.

## Choices

- The engine's list of what is open gains a fifth word (one line of C) for the Waveforms
  window's mark; the sheet's label in that list is not read for it.
- A line that brought a Waveforms window and made no schematic tab or window has a reason
  of its own in the sentence; a line that made nothing keeps the one it had.
- The door's word is compared at both ends of an answered quit line: the box answered
  Cancel, and an `exit force` line that was refused.
- `replay_ended_line` reads the error's record line by line; a path that holds a newline
  gives no line (`unknown`, a Limit in the issue file).
- In the real sessions of rows `QA` to `QF` the sheets are marked saved by a script's call
  before File > `Quit Xschem` is given by its command, so that the quit asks nothing in
  the session that writes the log; the boxes at the replays are the product's own,
  answered by real keys.
- The Load State road is driven by the door's command as a line of a log
  (`ase::ui::load_state_replay <key> <state>`), with a state written by `ase::state_save`;
  the menu's entry was not clicked.
- The box's answer: a box is the same box by its path, its X window and its text; the
  key is sent again at most 4 times, 1.5 s apart; where it never answers, the second
  xschem's report says so and the row falls by its own timeout, as before.
- `pass5.diff` holds the change of issue 2358's suite too (the same lines as `b9.diff`).
- The mutants on a display were run on a short form of the suite (its first real-session
  rows `W` to `S` left out; made by `O/p22/o6/gen_mini.py`, removed after), two or three
  mutants of different procs in one run.

# Issue 2363, the sentence at a quit line that is not carried out (20 December, from 16:13)

Sixth part, small: the quit-line arm of `replay_action_log_run` (`src/xschem.tcl`), four
rows of the item's suite, the issue file, and the number recorded as taken. It builds
the decisions R15 to R17 of `/home/analog/gbs15/R15/rulings15_O6.md` (the batch's, not
the user's own) after the closing read.

## What is built

- A door's line with a word, and a file that ends at a quit line that is not carried out
  (asked and answered so that xschem stays, or an `xschem exit force` refused): the door
  has both numbers (`::replay_ended_at`, the word). The quit line AFTER the word's line:
  `replay_ended_sentence <path> end <word>`, as it was. BEFORE it: `replay_ended_sentence
  <path> <n> <word>`, the sentence of two lines. The stop itself is as it was.
- **Chosen, at the word's line:** the stop at that line meets the door's line; the door
  says nothing more, answers 0 and the file that holds the door's line goes on (the same
  comparison as for a stop by an error).
- **Chosen, where a number is not known** (the error's record names no line, or the word
  is `unknown`): the sentence of two lines, which then reads `before its last line` or `at
  a line that is not known`; it claims no line carried out beyond the session's.
- The issue file: the cases of a quit line under the door's word, the choice at a refused
  `xschem exit force`, "ran past the line it names" only where the quit line stands after
  it; no path outside the tree (the five looks are named by what they showed; the folder
  of the first probes is not named); two sentences that named a role of the batch are
  reworded, one of them in issue 2358's file.

## Rows, red first on the text as it stood (`O/p23/red6_mini_disp.out`, the suite's short form on the display)

3 FAILED (50 passed): `QG` (a refused `xschem exit force` as the inner log's line 2, the
word 3: the sentence said that the log ran to its end), `QH` (the word 2: the door's line
stopped), `QJ` (a quit line that asks, answered Cancel by a real key, line 2, the word
3). `QI` (the word 1, the refused line after it) is green there and stays green. On the
new text all four are green.

## Runs (behind the guard, niced, one at a time, a private display; `O/p23/chain6.verdict`)

- test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 nogui: PASS ALL PASS (13 checks) (16:18:00)
- test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 disp: PASS ALL PASS (70 checks) (16:22:46)
- test_replayed_quit_line_asks_2169 disp: PASS ALL PASS (32 checks) (16:22:52)
- test_replayed_quit_line_asks_2169 nogui: PASS ALL PASS (13 checks) (16:22:53)
- test_replay_door_writes_its_file_2294 disp: PASS ALL PASS (47 checks) (16:23:03)
- test_window_line_at_change_of_front_2313 disp: PASS ALL PASS (74 checks) (16:23:25)
- test_snprintf_fmt_1608 nogui: PASS ALL PASS (48 checks) (16:23:29)
- test_issue_stamp nogui: PASS ALL PASS (102 checks) (16:23:38)
- test_startup_quiz nogui: PASS ALL PASS (843 checks) (16:23:50)
- test_startup_quiz disp: PASS ALL PASS (928 checks) (16:24:29)
- test_a_replay_goes_on_where_its_session_went_on_2358 nogui: PASS ALL PASS (3 checks) (16:24:29)
- test_a_replay_goes_on_where_its_session_went_on_2358 disp: PASS ALL PASS (84 checks) (16:26:38)
- test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363 logdir: PASS ALL PASS (70 checks) (16:31:25)
- `tclsh /home/analog/gbs15/R15/check_lists.tcl`: both lists whole, no duplicate, no stray entry, the bank complete. `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

## Not run

- The whole regression. The mutants of the parts before (their anchors in the quit-line arm moved with this part).
- The session-log arm of the neighbours (run in the part before); the variant with the first key withheld (the box procs are not changed by this part).
- The two cases chosen where a number is not known have no row: the code is read, not driven.
