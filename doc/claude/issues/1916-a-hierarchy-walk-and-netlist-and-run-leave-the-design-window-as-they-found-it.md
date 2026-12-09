# 1916 — A hierarchy walk and Netlist and Run leave the design window as they found it

**STAMP:** `v1 claim=fixed tree=63d9e547f stamped=2026-12-05 fix=taken open=0`

Stage A of the batch `doc/claude/left_1915_batch/` (the repairs of issue 1915, which the
user ruled on 2026-12-05: "Repair all fourteen", "as a batch of its own"). It cures items
1, 3, 5, 6 and 7 of issue 1915. The measurements and the breaks made on purpose are in
`doc/claude/left_1915_batch/receipts/A-fix.md`; the verifier's findings in `A-verify.md`
and their cures in `A2-fix.md` (the three graded should) and `A3-fix.md` (the notes, and
the siblings of the print defect).

## What the user met

- **Item 1.** In an ASE-L session, Netlist > Recreate or Netlist and Run asked while the
  design window shows a lower sheet (one or more levels inside the test bench) brought the
  user back to the same sheet at the same level, but showing the sheet whole, and with
  nothing selected. Measured on the build before, for the first time: a zoom box on the
  block's sheet came back as the whole-sheet view, and three selected objects as none,
  after Recreate, right after Netlist and Run returned, and after the run had ended.
  Convergence Aids' highlight goes through the same round trip. Find in design had
  repaired the view for itself (issue 1909).
- **Item 3.** `xschem list_hierarchy` left the zoom and origin of the last sheet it
  loaded, dropped the selection, left the window in the directory of the last sheet
  (`current_dirname`) and the boxes of the instances measured at another zoom; it also
  drew every sheet it loaded on the window. The hierarchical print (the same walk) did the
  same and turned a green Netlist button grey; a print given up at its file dialog had
  already dropped the selection, and after it the window no longer repainted: a zoom or a
  pan changed the view and the picture on the screen stayed (found while building this
  stage: `hier_psprint()` zeroed `xctx->do_copy_area` one line before that return, and
  `draw()` copies its pixmap to the window only while the flag is set).
- **Item 5.** `xschem hier_instances` ran while a selection box was being dragged; it
  refuses a placement, a move and a drawing.
- **Item 6.** `xschem hier_instances <top>` listed a sheet twice when the top was a lower
  sheet of the design given under another spelling (a `..` on the way, a symbolic link).
- **Item 7.** As written in issue 1915 (the two strings of `sim_buttons_keep()` stay
  allocated when the netlist directory cannot be written) the item is not there: the
  dispatcher reads the two colours only on the branch that also gives them back, and an
  allocation log of one and of nine such netlists ends on the same total. What IS lost on
  that road was found by the same measurement: a netlist that cannot open its file (a
  netlist directory that is there and cannot be written) kept the netlister's tables,
  about half a megabyte per try for SPICE, in all five formats; and it left a step on the
  undo stack, so the user's first Undo after it changed nothing.
- **Found by the verifier, on the road of item 3.** After the hierarchical print every
  line of the window was drawn thicker (12151 pixels of the window at the same view; the
  line width 1.56 became 4.06 and its floor `xschem get min_lw` 0 became 9), at every zoom
  from then on. The cause is older than the stage: `create_ps()` gave the window back
  after each page with `change_linewidth(xctx->lw)`, which writes the width into the floor.
- **The same cause in the print of one sheet.** `xschem print ps_full <file>` and
  `pdf_full`, and the pictures of a given size (`xschem print ps|pdf|svg|png <file> <w>
  <h>`, with or without a box), raised the floor the same way: from a view close in, the
  floor went from 0 to 18 and the user's next zoom to the same box drew a line 82 pixels
  wide for 18, until the session ended. A user who printed and then zoomed got thicker
  lines. The view that shows only the probes (`xschem only_probes`) wrote the floor the
  same way at every draw: switched on at a view close in, the floor went from 0 to 19,
  and the next zoom to the same box drew 89 pixels for 19, also after the view was
  switched off. And the pages of a hierarchical print depended on the view the window
  had when the print was asked: from a view close in, the first page was printed with
  lines 1.76 wide where the same print asked from the whole sheet gave 0.38 (the two
  other pages 1.99 for 1.66 and 5.01 for 4.18).
- **The same cause as the undo step of item 7, on the road that writes.** A current-level
  netlist that writes its file (`xschem netlist -nohier`, Shift-N) left a
  step on the undo stack in all five formats on both undo engines: the first Undo after
  it changed nothing, and an edit undone before it could not be redone.
- **`xschem netlist -noalert` raised modal boxes.** With a netlist directory that cannot
  be made: three (two of `set_netlist_dir`, one of the dispatcher), also with `-internal`
  (the netlist ASE-L's Find asks for) and `-nohier`; and the command answered with the
  name of the netlist directory it had given back, not with a failure. A suite sat on the
  first box until its timeout.
- **Made by this stage, found by the verifier: the end of the round trip was not tied to
  its window.** With a second window of the design open, a trip whose own window was
  closed while its script ran gave that window's view and selection to the other one when
  it showed the same sheet under the same path. The older lines of the same unwinding
  were not tied to the window either: the other window was walked down by the trip's
  instance names (measured: from the block's sheet into the block inside it) and given
  the closed window's read-only flag.
- **Find in design's lookup and a symbolic link.** With the window on a block's sheet
  opened by a symbolic link, `xschem hier_instances <top>` lists that sheet once, under
  the link's name (the sheet shown), while the instance that leads to it names the file.
  `ase::ui::var_find_order` looked sheets up by spelling: it read one sheet of three, and
  a use on the block's sheet or below it was not found.

## What was built

- `ase::with_design_current` (`src/ase.tcl`) takes the view (`xschem get view`), the
  selection (`xschem selection_park`) and the window (`xschem get current_win_path`)
  before the round trip and hands them to the new `ase::design_trip_home`, which gives
  view and selection back (`xschem set view`, `xschem selection_unpark`) only when the
  window is the one the trip left and shows the sheet they were taken from, under the
  same hierarchy path. It runs after the unsaved edits are read back and before the one
  repaint of the trip. When the trip's window is gone at the end, none of the unwinding
  runs on the window that is current in its place (the walk back down, the read-only
  flag, the unsaved edits, the redraw). Every door through the proc gets it:
  `ase::netlist` (Recreate, Netlist and Run), `ase::ui::conv_highlight`'s caller, and
  Find's netlist (which still takes view and selection first: its selection must be off
  the sheet before the netlister runs in place).
- `hier_psprint()` (`src/spice_netlist.c`), for the list and the print: `hier_win_keep()`
  before anything moves and `hier_win_back()` when the sheet is back, also on the return
  for a print given up at the file dialog. They carry the view (put back the way
  `xschem set view` does), every instance's cached box and flags, the selection
  (`hier_sel_park()`, `hier_sel_unpark()`), `current_dirname` and the colours of the
  Netlist and Simulate buttons (`sim_buttons_keep()`); and the line width the window drew
  with and its floor (`xctx->lw`, `xctx->min_lw`), put back as they were and not computed
  again, with the GCs set for them: the window after the list, the print and a print given
  up shows the picture it showed before, also with a width the user had set by hand. The
  list no longer draws the sheets it loads; the print draws the user's sheet once at its
  end. The return for a print given up at the file dialog gives `xctx->do_copy_area`
  back, so the window repaints.
- `linewidth_back()` (`src/xinit.c`): a line width and its floor put back as kept, the
  GCs set for them, nothing computed and the floor not written from the width.
  `change_linewidth()` is split for it (`linewidth_apply()` is the half that sets the
  GCs, the selection GCs, the drawing area and the cairo contexts). Used by
  `hier_win_back()`, by `create_ps()` at the end of a whole-sheet print, by
  `ps_embedded_graph()`, six times by the dispatcher's `print` branch
  (`src/scheduler.c`) for the pictures of a given size, and by `draw()` around the
  highlights of the only-probes view. After every print verb, and in and after that
  view, the line width and its floor are those of before, and so they are at the user's
  next zoom. The pages of a hierarchical print are the same whatever view the window
  had (they are the pages the build before printed from the whole sheet). What still
  writes the floor is what is meant to: a width the user gives (`xschem line_width`,
  `xschem set line_width`, Ctrl-plus and Ctrl-minus, the start-up option).
- `hier_instances()`: refuses while `STARTSELECT` is set, with the way out in the
  sentence; tells the files of the walk apart with the new `hier_seen_file()`, by device
  and inode where a file has them, so one sheet under two spellings is one sheet whether
  it is the sheet shown, the top or a lower one (the test for the sheet shown alone is
  gone: one mechanism).
- `ase::ui::var_find_order` (`src/ase_window.tcl`) looks a sheet up by what the file is
  (`ase::ui::var_find_file_key`, which also follows a symbolic link that is the last
  component of the name); the file it answers is still the name the design reaches the
  sheet by.
- `global_spice_netlist()`, `global_spectre_netlist()`, `global_verilog_netlist()`,
  `global_vhdl_netlist()`, `global_tedax_netlist()`: the return for a netlist file that
  cannot be opened frees the tables made before it, and takes back the step
  `push_undo()` had put on the undo stack (`undo_push_keep()`, `undo_push_drop()` in
  `src/netlist.c`: the three undo pointers put back by hand, as `hier_instances()` does,
  so the Redo history is kept on that road too).
- The same five, at their end: a run with `global` 0 (the current level only) calls
  `undo_push_drop()`, since nothing reads that step back. After `xschem netlist -nohier`
  and Shift-N the user's next Undo takes their last edit and the Redo history is the one
  from before the netlist. The netlists are the same bytes (twelve example
  schematics, five formats, three roads, against the build before).
- The dispatcher's `netlist` branch reads its options before it first asks for the
  netlist directory and hands `-noalert` on (`set_netlist_dir_alert()` in
  `src/actions.c`, the third argument `quiet` of the Tcl proc `set_netlist_dir`): with
  the flag no modal box is raised for a directory that cannot be made, the reason goes
  to stderr, the command answers `1`, and with `-messages` a sentence that names the
  directory and the way out. Without the flag the boxes are raised as before; the other
  callers of `set_netlist_dir` (the Simulation menu's Set netlist Dir and its
  local-directory choices, the Shift-N key, Simulate, Waves, Edit netlist, the start of
  the program) keep theirs.

## Rows

`tests/headless/test_walks_leave_window_1916.tcl`, registered in `hcases` and `dcases`.
Band L (`xschem list_hierarchy`, both undo engines), P (the print), C (a print given up at
its file dialog), V (the print of one sheet, every verb, and the only-probes view on the
display arm), R (the round trip: called
directly from one and two levels down, with an unsaved edit, with a script that raises,
through Netlist > Recreate and Netlist and Run of a real session window, and with its
window closed in the middle while another window of the design is open), H (the
selection box and the two spellings), N (a netlist that writes nothing: the buttons, the
directory setting, the user's next two Undo and a Redo in each of the five formats on
both undo engines, and the allocation totals of two child processes; `-noalert` with a
directory that cannot be made: the boxes raised and the answer; and the history on both
sides of a netlist, `n_hist`: with two of four edits undone before it, the next Undo and
four Redo, and with nothing undone a Redo, the instances, two Undo and a Redo, for a
netlist that cannot open its file, hierarchical and current-level, for a current-level
netlist that writes its file, for a hierarchical one (the Undo and one Redo only), and
for Shift-N by its key on the display arm).
The line width and its floor are a row of every "as it was" band; on the display arm
bands L, P and C compare the window with the picture from BEFORE the walk, as the walk
left it and after the user's next redraw, band L also at a view far out where a line is
thinner than a pixel, and band V compares the window at the user's next zoom to the same
box with the picture from before each print; band L holds a width set by hand; band R
holds one block used twice (the same file under two hierarchy paths). Band H holds the
window on a sheet opened by a symbolic link (made in the scratch folder) and what Find's
lookup reads from the list. Each "as it was" row has its fixture row, and each band ends
on the user's next Delete and Undo.

## Repairs after the review pass (2026-12-06, receipt `R-fix.md`)

- **The hierarchy list and the hierarchical print asked while a gesture is under way
  park nothing (C2).** Both read the sheet back, so the object a gesture holds comes
  back an ordinary object of the sheet; with the selection parked around the walk the
  gesture's bits came back as well. Reproduced, base build and this tree side by side
  (`c2.tcl` in `/home/analog/gbs15/R/`): a placement under way, then `xschem
  list_hierarchy`: the base build ends the gesture (`ui_state` 0, nothing selected); this
  tree handed `ui_state` 8232 back with the placed instance selected, and Esc then left
  that instance on the sheet, selected. The same for a move and for the print. Now
  `hier_psprint()` keeps the window only when no gesture is under way
  (`hier_gesture_under_way()`, the rule `netlist_sel_keep()` has, which asks the same
  function): with one, the list and the print do what they did before this issue, line
  for line in the probe. No refusal. Rows G (four groups: a placement and a move, the
  list and the print), on both arms.
  **Changed by issue 2028 (2026-12-08).** The list and the print now give up what is in
  hand BEFORE the walk, as Escape does, and say so in one status-line sentence: a move or
  a copy goes back and what it held stays selected, a symbol, a text or a paste in hand
  is taken off the sheet (it used to stay on it as an ordinary object). Rows G assert
  that since then: after a placement the instance is NOT on the sheet, after a move the
  device is still selected. A wire begun still follows the pointer.
  `doc/claude/issues/2028-a-netlist-or-a-save-gives-up-a-move-under-way-first.md`.
- **A print given up at its file dialog draws the user's sheet once (C1).** The collect
  pass of the print draws every lower sheet into the window's pixmap before the dialog
  opens; the return gave the window back without a redraw, so the screen showed the
  user's sheet and the pixmap a lower one, which the next Expose copied onto the screen.
  Reproduced: after the given-up print and an Expose of the canvas 24325 pixels differed
  from the picture before. `hier_psprint()` now asks `hier_win_back()` for the redraw on
  that return. Row C "after an Expose of the whole canvas" (display arm).
- **Find's release is given to the window it was taken from (S7).**
  `ase::ui::var_find_hold` notes the window, and `ase::ui::var_find_release` gives
  nothing to another one, the check `ase::design_trip_home` has. Reproduced: Find's hold
  taken in a second window on the same sheet under the same path, that window closed,
  the release: the first window got the closed window's view and selection and a
  redraw. Rows R (group R6, display arm).
- **Refuted, not cured (C3):** `propagate_hilights()` looks an instance's own highlight
  up before the test of the symbol's type, and the lookup reads the type. A probe of
  thirty steps on two symbols that state no type (placed beside a highlighted net,
  highlighted by themselves, undo, redo, a netlist, a descend and the way back, with
  `xschem propagate_hilights` after each) met no symbol without a type there; the
  reviewer found no road either. The order is left as it is.

## Limits

- The Redo history still ends after `xschem list_hierarchy`, the hierarchical print and
  every hierarchical netlist: the user's ruling on item 2 of issue 1915 ("Leave it"). A
  current-level netlist keeps it, as a netlist that cannot open its file does.
- A polygon of which only some points were selected came back unselected (the limit of
  `hier_sel_walk()`, as for `xschem hier_instances`). Lifted under issue 1923: the parked
  selection carries the points.
- After the round trip the sheet's objects have new session ids, as after any way up and
  down; the selection comes back by kind and place.
- The boxes of the instances are not kept over the round trip. On a saved sheet they come
  back as they were. On a sheet with an unsaved edit they are measured again when the
  edits are read back, at the zoom of the trip's own descend: in the fixture six of seven
  boxes move, a corner by up to 1.6 units on boxes 20 to 65 units across (a row of band R
  holds a bound of 3). The list and the print give the boxes back exactly
  (`hier_win_back()`); that helper lives inside `src/spice_netlist.c` and the trip is Tcl.
- The round trip tells its window by the window's path. A window closed and another
  opened under the same path while one script runs is taken for the same window. And a
  script that leaves ANOTHER window current while the trip's own window is still open
  (no door of ASE-L does) leaves the trip's window where the script left it, with
  drawing still held (`xschem get no_draw`); the other window is no longer touched.
- The collect pass of the print keeps its own copy of the zoom and of the boxes
  (`hier_psprint()`, the block under issue 1334); it was left as it is.
- After `xschem print ps_full` and `pdf_full` the window shows the whole sheet, as it
  always did (`create_ps()` ends on `zoom_full()`), drawn with the line width of the view
  the user had until the next zoom. The line width and its floor are what this issue
  gives back; whether the view should come back too is not decided here.

## Open

Nothing here. What stood as Open 1 (a netlist asked on the sheet shown still unselects
everything, while the same netlist asked from a lower sheet through ASE-L keeps that
sheet's selection) was ruled on 2026-12-05 and is built under issue 1923.

## The user's rulings of 2026-12-05, on the page of the repair batch

Entered on the page of the repair batch (https://claude.ai/artifact/AnFMqNShwHJzeLTudMYgbn).

Decided:

- A netlist asked on the sheet shown drops the selection: **"A netlist keeps the selection
  everywhere"**. The other choices were to leave the two cases different, and to drop the
  selection after a netlist from a lower sheet too. Built under issue 1923 (stage H of
  `doc/claude/left_1915_batch/`).

Confirmed as built:

- Netlist and Run, Netlist > Recreate and the highlight of Convergence Aids from inside a
  block give back the selection as well as the view.
- The hierarchy list and the hierarchical print leave the window as they found it; the
  list draws no sheet it loads.
- The pages of a hierarchical print do not depend on the zoom of the window.
- A print and the only-probes view leave the line width and its floor as they were.
- After `xschem print ps_full` and `pdf_full` the window shows the whole sheet, as it
  always did; the view is not given back.
- The sentence `xschem hier_instances` refuses with while a selection box is being
  dragged.
- A netlist of the current level only keeps the Redo history; a hierarchical one still
  ends it (the ruling on item 2 of issue 1915 stands).
- `xschem netlist` into a netlist directory that cannot be made: no box with `-noalert`,
  and the answer `1` with and without the flag.
