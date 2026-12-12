# 2217 — The tree's own checks: one counted over a whole file and was in no list; some left an autosave file beside a library cell; two could not run on a display

**STAMP:** `v1 claim=partial tree=503fe897f stamped=2026-12-12 fix=partial open=1`

Item X of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
four cards of the batch's decision page, each answered by its recommendation
(`a-check-of-issue-1245-that-is-in-no-list-is-red-because-it-counts-over-a-whole-file`:
`count-and-register`; `three-of-the-trees-checks-leave-an-autosave-file-beside-a-cell-of-the-library`:
`cure`; `two-checks-that-cannot-run-on-a-display-both-are-the-checks-not-the-product`: `both`;
`tip-of-the-day-at-1366x768-the-window-is-right-and-the-checks-figure-is-too-tight`: `row`).
The first three are built in part 1 of the item; the fourth, the row D43 of `test_startup_quiz`,
in part 2 (the section "Row D43 of the tip of the day" below). The receipt is
`doc/claude/left_1915_batch/receipts/R12-X-fix.md`; the probes and logs are in
`/home/analog/gbs15/R13/X/` and `/home/analog/gbs15/R13/X2/`.

**Nothing a designer sees changes.** Every change is in `tests/` and in the papers; no line of
xschem is touched. What changes is what the tree's own checks say, and what they leave behind
in the tree of whoever runs them.

## What a user did and saw

Four things, each met by somebody who ran the tree's checks by hand.

- **A check that stood red with nobody looking.** `tests/headless/test_rdw_seam_1245.tcl`
  (the simulator seam of the Results Display Window, issue 1245) failed one row, G3b, with and
  without a display. The row means to hold that `update_op()` compares the kind of a result
  with `op` and `dc` and with nothing else; it counted that comparison over the whole of
  `src/save.c`. When another function of that file, `raw_dataset_start()`, gained a comparison
  of its own (issue 1650), the count moved and the row went red, although `update_op()` had not
  changed. The check was in neither list of `tests/run_regression.tcl`, so no gate ran it.
- **An autosave file beside a cell of the library.** After a run of
  `tests/headless/run_suites.sh test_readonly_guard` (or of `test_apply_properties_readonly`,
  or, on a display, of `test_edit_vi_prop_readonly` or `test_readonly_action_dispatch`) the
  tree held `xschem_library/examples/Q1~.sch`. These checks load the library's `Q1.sch` and
  edit it in memory, to prove that an edit is possible before they prove that a read-only
  sheet refuses it; the first edit wrote the autosave file, and the check ended with the edit
  unsaved. `git status` does not show the file. It is the file an xschem offers at
  `Recover unsaved changes?` when `Q1.sch` is opened by hand on a display (a start line,
  File > Open): edits of a check, offered as somebody's unsaved work. A script's own
  `xschem load` is never asked.
  A fifth check, `test_load_window_routing`, left `xschem_library/examples/dlatch~.sch` the
  same way when it was started without a display.
  `test_readonly_guard` also ended `NORESULT` under `run_suites.sh` on every arm: it printed a
  verdict word of its own, which that launcher and the regression do not read.
- **Session logs of other sessions pushed out of `/tmp`.** An xschem started on a display
  with neither `--nolog` nor `--logdir` writes its session log, `Xschem.log` or
  `Xschem.log.<n>`, into `$TMPDIR`, else `/tmp`, where ten names are shared by every session
  of the machine. Three registered checks (`test_typeless_symbol_1603`, `test_ps_valid_1350`,
  `test_ev_precision_bound_1606`) started their display children so, and the fence
  `test_t1_display_arm` runs those three in its row TD11: seven logs at every run of the
  fence (measured), and the three start the same children themselves where a run hands them
  a display. Each write took the place of a log somebody else's session had there.
- **Two checks that said nothing about a display.** `test_descend_doors_1228` (the doors into
  a block) refused itself on a display in one second, as a failure with no row run, because
  one of its rows meets the question `Do you want to open this cell's own schematic instead?`
  and the box waits for a person. `test_shape_draw_gate` (nothing stays armed under a shape
  being drawn) stood at the form `Enter text` until its time limit ended it.

## What it does now

- **Row G3b counts inside `update_op()`.** The row reads the text of that one function, from
  its definition line to its closing brace, and counts there. A third word in the guard of
  `update_op()` turns the row red; a comparison in any other function of the file does not;
  a function that is not found is red, and the row's text then holds the word `NOFUNC`
  where its counts would be. The check prints the
  completion line the regression reads and is a case of both lists.
- **The five checks leave no autosave file.** Each sets the autosave off before its first
  load. `tests/headless/run_suites.sh test_readonly_guard` now ends `PASS` on the three arms
  (without a display, on one, and with the session log on): it prints the tree's two banner
  lines beside its own word.
- **The registered litter check holds it.** `test_no_untitled_litter`, the last case of both
  lists, has three rows for it. X2217-Q1 is a row over text: it reads every suite that names
  `examples/Q1.sch` on one line, and `test_load_window_routing` by name, and is red when one
  does not set the autosave off before its first load. X2217-Q2 reads the disk: it is red
  when a file `*~.sch` or `*~.sym` stands anywhere under `xschem_library` at the start of
  that check; it names each and removes nothing. X2217-Q3 runs the four checks that load
  `Q1.sch` as children, one after the other: each must report its verdict, and the library
  must hold no autosave file after it that was not there before it. A red row of a child
  says why: its exit status and its `FAIL:` lines, `timed out after 60 s`, `no verdict
  line`, or that the script is not there.
- **No registered check writes a session log outside its own folder.** The display children
  of the three checks are started with `--nolog` (and one more start line of the same shape
  in `test_snprintf_fmt_1608`, which nothing calls today). Row X2217-TD11L of
  `test_t1_display_arm` measures it: the children of row TD11 get a temp folder inside the
  fence's own scratch, and after them no file `Xschem.log*` stands in it.
- **The two checks run on a display.** Each has a stand-in of its own for the one box or form
  its rows meet there. In `test_descend_doors_1228` the question is answered `yes`, and any
  other question is answered `no` and turns a row red; its row C4 reads, on a display, the
  short form in the status line (issue 2038) and the whole sentence in the Command window.
  In `test_shape_draw_gate` the form `Enter text` is given up, as `Cancel` does. Both are
  cases of the display list too, and each ends with the tree's two banner lines, the count
  in the first and `RESULT:` last. Rows that only a display has: X2217-D1 (the scripted door
  asks first, once, and the question names the copy and both files), X2217-D2 (nothing else
  asked a question), X2217-S1 (the form came up once under each shape; the row reads that
  count and nothing else).

## How it is built

- `tests/headless/test_rdw_seam_1245.tcl`: the proc `rs_cfunc` (the text of one C function of
  a file whose comments are blanked), row G3b, the completion line.
- `tests/headless/test_readonly_guard.tcl`, `test_apply_properties_readonly.tcl`,
  `test_edit_vi_prop_readonly.tcl`, `test_readonly_action_dispatch.tcl`,
  `test_load_window_routing.tcl`: `set ::autosave_backup 0` before the first load;
  `test_readonly_guard.tcl` also counts its passed rows and prints the two banner lines.
- `tests/headless/test_no_untitled_litter.tcl`: section Q, rows X2217-Q1 to X2217-Q3; the
  procs `q_lib_tildes` (the autosave files under the library) and `q_why` (why a child gave
  no passing verdict); `run_child` keeps the child's exit status.
- `tests/headless/test_typeless_symbol_1603.tcl` (proc `child`),
  `tests/headless/test_ps_valid_1350.tcl` (proc `child_export`),
  `tests/headless/test_ev_precision_bound_1606.tcl` (proc `child`),
  `tests/headless/test_snprintf_fmt_1608.tcl` (proc `child`): `--nolog` on the display start
  line. `tests/headless/test_t1_display_arm.tcl`: a temp folder for the children of row
  TD11, row X2217-TD11L.
- `tests/headless/test_descend_doors_1228.tcl`: the stand-ins for `ask_save` and `ciw_echo`
  on a display (the second hands on what it is told), row C4's first element by arm, rows
  X2217-D1 and X2217-D2; the refusal on a display is gone.
- `tests/headless/test_shape_draw_gate.tcl`: the stand-in for `enter_text` on a display, row
  X2217-S1.
- `tests/run_regression.tcl`: `headless/test_rdw_seam_1245` in both lists;
  `headless/test_descend_doors_1228` and `headless/test_shape_draw_gate` in the display list
  as well.

## Row D43 of the tip of the day (part 2)

**What was seen.** Row D43 of `test_startup_quiz` shows and answers every question of the
shipped bank and wants no answered window taller than a limit. The limit was 70% of the
screen's height. On a 1366x768 screen that is less than a window the screen shows whole
with `Next question` and `Close` in view, so the row was red there on a window that is
right; on a 1080 screen it is more than the small screen can show, so a question too tall
for the small screen passed where the regression runs.

**What it does now.** The limit is 680 px, what a 768 px screen shows whole, on every
screen. The row's sentence names the tallest answered question, its height and the screen
on every run, so neither is quoted here. It was the same question at 1366x768 and at
1920x1080, with the bank of the merged tree and with every question of the batch's other
items joined to it, and no question passed the limit.

**How it is built.** `tests/headless/test_startup_quiz.tcl`: the limit, the tallest
question kept in the loop, the row's sentence.

## Limits

- Row D43 measures the window's requested height with the fonts of the screen it runs on.
  A screen whose fonts are larger than the regression's is not measured by it.
- An autosave file that already stands beside `Q1.sch` when one of the cured checks starts is
  left as it is, byte for byte (measured on a scratch copy of the cell: two of the checks
  without a display, and a script's `xschem load` on a display, which asks no box). Row
  X2217-Q2 is red for such a file, as for any autosave file in the library, and the children
  of row X2217-Q3 are then not started.
- Row X2217-Q2 is red in a tree where somebody has unsaved work on a cell of the library
  open in an xschem, or lost it in a crash: a file it names is then that work.
- Row X2217-Q3 wants each of the four checks to pass as well as to leave nothing, so a red
  row of one of them is red in the regression there. The check that drives keys
  (`test_readonly_action_dispatch`) is run only where the litter check itself has a display;
  without one a `skip:` line names it.
- `test_load_window_routing` is not run as a child: on a display it leaves nothing with or
  without the cure, and without a display four of its rows are red (it needs windows and
  does not say so), so a child run there proves nothing. It is held by the text row, and
  what it would leave (`dlatch~.sch`) by row X2217-Q2 where a case of the regression left
  it before the litter check began.
- Row X2217-Q1 reads text and does not see three things: a guard that is switched on again
  before the load; the cell reached by another spelling (the folder in one variable, the
  name in another); a check that edits another cell of the library. Each of them is held
  only by the rows that read the disk, X2217-Q2 and X2217-Q3: so only when the file is
  left by a case of the regression, or by one of the four children.
- The litter check is the last case of both lists, so in a run with two lanes its children
  can work on `Q1.sch` in the same minute in both. With the cures in place nothing is
  written. With one check uncured, one lane's row can remove the file the other lane's row
  was about to read; and an xschem of a person who edits the library's `Q1.sch` in the tree
  in those seconds would lose its autosave file to row X2217-Q3, the one file that row
  removes.
- xschem's own temp folders (`/tmp/xschem_undo_*`, `/tmp/xschem_web_*`,
  `/tmp/xschem_emergencysave_*`) do not follow `TMPDIR`: a check that ends its children by a
  signal still leaves them in `/tmp`. That is the product; nothing of it is changed here.
- The stand-in of `test_descend_doors_1228` answers `yes` at every door of the suite. What
  `No` does is held by other suites (`test_way_down_form_and_attribute_2009`,
  `test_short_form_after_yes_2038`).
- The other checks that the note at the head of `tests/headless/suite_cwd.sh` names for an
  autosave beside a cell of the tree (the fixtures of `tests/from_user` and of the SANDBOX
  library) were cured by issue 1919 and are held by section F of the litter check.
- The property form's own older checks (`tests/property_form/wrap.tcl`) wrote their verdict
  to one fixed file under `/tmp`; part 2 of the item gave each run a file of its own
  (issue 2239).

## Open (the user's to decide)

1. **`test_readonly_guard` in the regression's lists.** It is green on the three arms and by
   the regression's own rule on both, so it can be a case of both lists (two lines; the
   planned cases would move by two more). Not registered: row X2217-Q3 already runs it as a
   child on both arms and wants its verdict. Recommended: leave it so.

(The row D43, and `test_load_window_routing` without a display, stood here after part 1:
both are built in part 2, the second in issue 2239.)

## Suite

Rows of this issue: G3b of `test_rdw_seam_1245`; X2217-Q1 to X2217-Q3 of
`test_no_untitled_litter`; C4, X2217-D1 and X2217-D2 of `test_descend_doors_1228`; X2217-S1 of
`test_shape_draw_gate`; X2217-TD11L of `test_t1_display_arm`; D43 of `test_startup_quiz`. How each was seen red on the code before: the receipt.
