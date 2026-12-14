# 2275 — The tree's own checks: three wrong rows of a check that was in no list, a timing row that could not say what it missed, a check that left a file beside a library cell, rows nobody drove

**STAMP:** `v1 claim=partial tree=fb0fa086e stamped=2026-12-13 fix=partial open=4`

Item J of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
Test only: nothing here changes what xschem does. Two cards of the batch's decision page, each
answered by its recommendation (`three-wrong-rows-of-an-unregistered-check`:
`repair-and-register`, the driver's decision on the live page;
`test-only-checks-that-are-red-or-leave-a-file-where-no-gate-runs-them`: `build`), and two
notes the driver added for this item (the check of issue 0095; the two checks of the Command
window). The receipt is `doc/claude/left_1915_batch/receipts/R14-J-fix.md`; the probes and
logs are in `/home/analog/gbs15/R14/J/`.

## What a developer met

1. **`test_rdw_window_1245` was in no list of the regression and three of its rows were
   wrong.** With the session log on (which is how the regression's display lane starts every
   case) rows K7 and K8 were red; on any display row HT5 was red. The product was right each
   time. K7 and K8 count what the Command window was told at a key of the Results window;
   each emptied its recorder, ran the suite's own clean-up `xschem unselect_all`, and counted
   afterwards. With the log on a logged command is shown in the Command window, so the rows
   counted their own command. HT5 held that the key writes nothing into the schematic
   window's status line; since issue 1970 it writes the short form `Click a device; ESC ends
   (Results window)` there, as chosen. A check that is in no list is run by nobody, which is
   how the rows stayed wrong.
2. **Row T4 of `test_file_doors_ask_1959` missed its box once in a whole run on a busy
   machine** (and row T3 once more, on 13 December), and said `box-never-seen` for it. That
   one word stood for two things: the box had not come when the row stopped looking, or it
   had come and was not on screen at the row's second look. A timer that had met no box also
   went on looking through the rows behind its own.
3. **`test_coordlog_precision`, run with the session log on, left
   `xschem_library/examples/nand2~.sch` in the tree.** The check rotates a device of that
   cell and ends with the edit unsaved; the first edit wrote the autosave file beside the
   cell. `git status` does not show it. An xschem opened on that cell by hand afterwards
   offers it as unsaved work.
4. **No row drove the short form of issue 2236 at `Re-run Point` or at `Run Campaign`**: the
   call in `ase::ui::campres_rerun` was read in the proc's text only.
5. **`test_undo_move_keep_selection` (issue 0095), `test_ciw` and `test_ciw_puts_capture`
   were in no list and could not be.** None printed the completion line the regression reads.
   The first left `untitled~.sch` in the folder it was started in. The other two died with no
   verdict where there is no display or no session log, the second at a line that begins with
   a word the regression counts as a failure.

## What it does now

1. **`test_rdw_window_1245`**: K7 takes its count before the row's clean-up; the helper
   `k_reset` empties the recorder after its clean-up; the stand-in for `ciw_echo` ends with
   `return`; HT5 reads that the wide status field holds issue 1970's short form (and no
   longer what it held before the key). The suite prints `OVERALL: ok (<n> checks)` before
   its `RESULT:` line and is in both lists of `tests/run_regression.tcl`.
   **Its six tooltip rows hold on a small screen too** (the repair pass; they were red at
   1366x768 and green at 1920x1080, see "What was looked into"). FZ11, FZ17, FZ18: the
   Results window is put as far right and down as the row asks and the screen allows
   (`fz_x`, `fz_y`). HT9, HT12, HT15: the main window is no higher than the screen less a
   frame and stands at its top-left corner (`ht_main`). FZ18's last leg said "a tip that fits
   stands 20 px right of the pointer" on every screen; beside a window at the screen's left
   edge that tip fits on 1920 columns and cannot on 1366, where the product mirrors it. The
   leg now works out from the measured pointer, the measured tip and the screen's width
   which of the product's two rules applies (`balloon_show`: 20 px right of the pointer, or
   its right edge 20 px left of it) and asserts that one; a `note:` line says which. HT12
   and HT15 waited a fixed count for the product's 1000 ms tooltip (measured by the second
   reader: the tip 1.4 s after the gesture began, the count over at 2.1 s); they wait on the
   tip itself now (`ht_wait_tip`: until its window is there, or no show is queued any more
   and the old wait is over, or 8 s), and print what they saw where a tip was owed and none
   came. **The wait answers a tip only when it has stood `HT_SETTLE` ms without a break**
   (the last pass): the first cut read the tip the moment it came, so a tip the product
   took away 300 ms later passed rows HT12 and HT15, which the old fixed wait had caught.
   A tip that went is no tip; the wait goes on inside the same bound.
   Issue 1655 said these rows are "not stable"; it has a dated sentence now.
2. **`test_file_doors_ask_1959`, rows T2 to T5** (they share the wait): the row waits on the
   box's own event (the `<Map>` of the box's toplevel, taken by a binding on its class) and
   looks at the box the row's hold time after that. A miss says which thing happened:
   `offer-ended-without-a-box` (the start line's offer wrote its own end mark and no box had
   come; read at that very moment), `box-came-late` (no box on screen at the bound; a box
   that comes after it is answered and its time added), `box-not-in-view-at-the-look` (with
   when it came, and whether it still exists and is mapped) or `box-never-came` (the door
   of row T5 ended and had asked nothing). The first two carry what the offer's own
   conditions read: whether the main window is in view, a grab, a gesture under way, whether
   the autosave file is this window's own, whether the sheet is edited, by how much the
   file is newer, how often the product called its box and what the box answered or raised,
   and the windows on screen. Every miss answers a box that stands, a box that comes after
   the row has its word is answered too (its time is added), and each row ends its own
   wait.
   **Every state of the wait answers a box that stands** (the repair pass). A second box in
   one row (a product that asks twice), or a box between two rows, stood until the suite's
   time limit; it is answered with Cancel after half a second, the row under way is red
   with `a-second-box-came at=<ms>`, a new row T6 names every such box of rows T1 to T5,
   and a new row T7 drives the case: for one start the product is made to ask twice, the
   second box must be answered inside the row and named; a timer of the row's own answers a
   box that still stands after 9 s, and the row is then red. The call that is doubled is
   one that SHOWED its box (the last pass): the row doubled the first call that answered 0,
   and a call that asked nothing before the row's own question used the doubling up:
   that gap was forced and closed.
   **The suite's fixture raced the clock's second, and that was the red of row T7 and the
   miss of rows T2 to T4** (the hunt for T7). `earlier` stamped the bench's file again from
   the clock after `fresh` had stamped it and the window had loaded it. When the second
   turned between the two calls the file on the disk was one second newer than the window
   had loaded it; the editor marks such a sheet as changed at its next event, and a
   question about an edited sheet is not asked. In rows T2 to T4 the start line's offer
   then ended without a box (`offer-ended-without-a-box`, seen once in the first pass and
   not understood then); in row T7 the first question came, the sheet was marked while its
   box stood, and the second question showed no box (red twice in the last pass). Forced by
   making the second turn between the two calls: T2 and T7 red on the suite as it was, all
   rows green on the suite as it is. `earlier` now leaves the bench's file as `fresh`
   stamped it and stamps the autosave file from that time. That the reds SEEN were this
   race is an inference (no red run kept a trace; the forced race gives their very value;
   the window measured is a few milliseconds, which makes the turn rarer than the reds
   were): row T7 now prints what its second question met when it shows no box.
   **A box is told by its path and by its creation** (the last pass). Every box of one
   parent has the same Tk path, and the wait compared paths: a box that took the place of
   the row's own while it stood left rows T2, T5 and T6 green, and in rows T3 and T4 it got
   the row's Yes or No. The wait now keeps the X window id beside the path (`box_id`),
   tells the row's own box by the question's title before it comes, and keeps a timer's
   answer for the one box it was set for. A box that replaces the row's own ends the row
   with `the-rows-own-box-was-replaced`, is named in T6 and gets Cancel; a box that comes
   before the row's own is named and gets Cancel, and the row's own still gets its look
   and its answer. LIMIT: a box that comes before the row's own and shows the question's
   very title is taken for the row's own and gets the row's answer (the product's own box
   is then the one named).
   **A miss's record explains itself** (the repair pass): beside the three things the offer
   calls busy it holds what `backup_offer_launch_now` asks first (the window in front, the
   sheet the start noted for it, the sheet it shows now, the level), how often that proc
   and the question's own proc (`xschem_recover_backup`) were called while the row waited
   and what each answered or raised (the product calls the first under a `catch`), then
   what the question asks of the file, the box's calls, and the switches that are set.
   **Four variables of the environment steer this suite, which is in both lists of the
   regression**: `T_1959_BOX_BOUND=<ms>`, `T_1959_BOX_HIDE=1`, `T_1959_OFFER_BUSY=1` and
   `T_1959_ASK_NOTHING=1` (the question's own proc answers "nothing to ask" at once: rows
   T2 to T4 `offer-ended-without-a-box` near 300 ms, row T5 `box-never-came`). Each is for
   seeing the rows red, and the word of a red row names it (`switches=`). **Whenever any
   variable `T_1959_*` is set the suite prints one `note:` line that names them all, with
   what each does, on a pass too** (the last pass: `T_1959_BOX_BOUND=60000` passed every
   row and said nothing anywhere). Left in the shell that starts the regression, switch by
   switch: a `T_1959_BOX_BOUND` below the product's delay before it asks, and
   `T_1959_OFFER_BUSY=1`, redden rows T2 to T4; `T_1959_BOX_HIDE=1` and
   `T_1959_ASK_NOTHING=1` redden rows T2 to T5; a `T_1959_BOX_BOUND` above the suite's own
   bound reddens no row and widens the net (a box that comes later than the suite's bound
   passes), and only the note says so. The suite's header says so.
   **One miss was seen while this item ran** (row T2, on a display, the machine's load at
   14 to 17 from other sessions): no box in 20 s, and the offer's end mark written, with the
   main window in view, no grab and no gesture at that time. So the miss is neither of the
   two things the card names: **the product's offer ended and had not asked**, with the
   autosave file still beside the sheet. Whether it gave up after its tries or found nothing
   to ask, that run's record could not say; the record now holds what tells them apart.
3. **`test_coordlog_precision`** switches the autosave off before it loads the cell and
   finds the cell from its own place (it named it from the working folder). The fence
   `test_no_untitled_litter` holds it twice: by its text (row X2217-Q1) and by running it
   as a child with a log and reading the library's folders after it (row X2217-Q3).
4. **A new suite, `test_short_form_at_rerun_point_and_campaign_2275`** (display arm): with a
   saved result selected and out of reach and its short form over the ASE-L window's status
   bar, `Re-run Point` runs a point and the short form is over the bar again after it (row
   J2275-R1); `Run Campaign` puts the selection back on the last run and the short form goes
   with the mark, read while the stand-in simulator holds the first point and after the
   campaign (row J2275-C1).
5. **`test_undo_move_keep_selection`** prints the completion line, switches the autosave
   off, is in both lists and in the guarded list of `test_no_untitled_litter`, and has one
   more case (rows U7): the name of a pin in a symbol sheet, selected, moved, then `xschem
   undo`. With the undo on the disk the editor makes that text anew at the restore, with a
   new id, and it is still the selected object: only the fall-back of
   `pop_undo_keep_selection()` (it takes the object at the same position in its list) can
   have selected it. With the undo in memory the id is the same (the control). Seen red on
   a build with the fall-back's line for texts taken out (the repair pass): the three
   `U7(disk)` rows after the two `pre:` rows, nothing else.
6. **`test_ciw` and `test_ciw_puts_capture`** say which arm they need (`arm_need`: a display
   and the session log), count their checks, print the completion line, and are in the
   display lane's list. `test_ciw` finds the two files of the tree it reads from its own
   place; `test_ciw_puts_capture` writes its one file into its scratch folder (it wrote it
   into `/tmp`), and its row PC6 compares what `puts` is after a typed line with what it was
   before (it asked for Tcl's own command, which the suites' watchdog wraps). That alone was
   a weaker claim than the row made before: a capture that stands before the suite's first
   line passes it. A third leg (the repair pass) asks what the row asked before, one level
   down: the command UNDER the watchdog's wrapper has no Tcl body, before the first typed
   line and after. That leg alone passed a capture standing OVER the wrapper before the
   suite's first read; the leg also asks (the last pass) that `::puts` itself was the
   watchdog's wrapper, or Tcl's own command, at that first read.

## What was looked into and not changed

- **The six tooltip rows of `test_rdw_window_1245` at 1366x768** (FZ11, FZ17, FZ18, HT9,
  HT12, HT15; red there in 3 runs of 3, green at 1920x1080). The check, not the window. The
  rows put the Results window at `+1000+500` (and `+600+323`) and made the main window 761
  pixels high. Measured at 1366x768: the `aA` button then stood at 1787,929 (1387,739),
  past the screen's edges, and the status field at a height of 820; the pointer the row
  sent there stopped at the screen's edge over another widget, and `balloon_show` shows no
  tip for a pointer that is not over the widget. With the widgets on the screen every
  tooltip comes, whole and readable, at that size (the second reader's pictures). Looked
  into first, then cured in the repair pass ("What it does now", 1).
- **`test_file_menu_log.sh`** (a shell check, in no list). Its second step gives `xschem
  load -gui <file>` the file that its first step has just loaded into the same window, and
  wants one `xschem load {<file>}` line in the session log for it. Measured: that step adds
  NO line to the log, and the check's first xschem then prints nothing after its third step
  (File > `Save`): the six rows of steps 4 to 7 never print, so "1 failed" hides them
  (`process-1: 1 failed / 3 ok (want 9)`). The step stands on the stand-ins of an older
  product (`load_file_dialog`, `save_file_dialog`, `alert_`); the doors have asked other
  things since (a file that is already open, issue 1954; the save-as road). Whether a
  `-gui` load of the file already in the window should write a line is not decided here.
  Not changed: a look of its own, one to two hours.
- **`test_descend_symbol` on a display** (in no list; its header says it is run without a
  display, where it passes). Measured with a timer that lists the windows: after its row
  SNW5 it stands at the product's `Alert` box, which its next step raises (`xschem
  symbol_in_new_window` with nothing selected) and nobody answers; without a display the
  same call says its sentence and returns. The check, not the product: it stands in for
  `ask_save` and not for `alert_`. The cure is a stand-in that notes the sentence and
  returns, as issue 2217 gave `test_descend_doors_1228`, and the completion line; about
  half an hour with the three arms. Not changed.

## Limits

- `test_rdw_window_1245` holds at 1366x768 and at 1920x1080 (three runs each on the
  display arm). Other sizes were not run: row FZ11's second half wants the `aA` tip to fit
  at the button's own place with the window at the screen's left edge, which a screen
  narrower than the window and the tip together cannot give.
- Row H16 of `test_file_doors_ask_1959` (the box above the Library Manager) still waits by
  its own poll (`see_box`: a look every 50 ms with a counted end, one word
  `box-never-seen`); it is another helper than rows T2 to T5 had and was not turned.
- Why the start line's offer ended without asking in that one run is not proved (it was
  seen once here, and most likely twice before as `box-never-seen`). The second reader
  forced the roads on which the product does that (another box, a selection or a gesture,
  or the main window off the screen for the offer's ten seconds: it gives up and says
  nothing; `/home/analog/gbs15/driver/verify14_J1.md`, F1) and measured what is lost then.
  The rows name the miss and read the offer's conditions at the moment it happens.
- Row J2275-C1 does not see the ORDER in which `ase::ui::camp_run` puts the selection back
  and writes the status word. With the two calls turned in memory the row reads the same at
  both moments (a repaint asks the mark again and takes the short form down). The row is
  red when the reset is taken out.
- The new suite sets the state "a selected result out of reach" by the mark's own call
  (`ase::ui::viewaway_note`) on a selection it notes itself; the reading doors that lead
  there are rows W2236-1 to W2236-5 of `test_sel_away_short_form_2236`. It opens no
  Waveforms window: that window's status row at these two doors is not read.
- Rows U7 of `test_undo_move_keep_selection` hold the single-object case. With the pin's
  name selected TOGETHER with another object and the undo on the disk, the name loses its
  selection at `u` (the second reader's measurement; the fall-back runs only where nothing
  resolved by id): the product's, older, not built here.
- `test_coordlog_precision` is still in no list (the fence runs it as a child). Started
  without the session log it ends with no verdict, as before.

## Open

1. `test_file_menu_log.sh` (six rows that never print behind the one that fails) and
   `test_descend_symbol` on a display (it stands at an `Alert` box): cure the checks, or
   leave them out of every list.
2. `test_coordlog_precision`: give it an arm statement and a list entry of its own, or leave
   it to the fence.
3. `test_descend_symbol` works in a folder of a fixed name under `/tmp`, which every session
   on the machine shares; two runs at once would write over each other.
4. (the product's, not a check's) A sheet whose file gets another time on the disk after
   the window loaded it is marked as changed at the window's next event, and the start
   line's offer of an autosave file is then not made, with nobody told. The suite's own
   misses of this kind came from its fixture (the hunt for T7, cured); the product's rule
   stands as it is. In the forced run the record read `backup_mine=1` and the autosave file
   100 s newer than the sheet: this window had written the file again. Whether the edits of
   the earlier session were still in it was not read. To see it: load a cell that has a
   newer autosave file with the offer held back (a box up), give the cell's file another
   time (`touch`), then read the autosave file. Not built here (test only): the product's
   cure is an item of its own.
