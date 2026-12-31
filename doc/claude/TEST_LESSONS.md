# Test-writing and gate lessons

Standing lessons for anyone writing or debugging a suite, a fence, a pick mode or
Calculator code in this tree. They were condensed out of `CLAUDE.md` on 2026-11-21 so that
file could shrink; each entry is the rule only. The measurements, incidents and row-by-row
receipts behind them are in `doc/claude/claude_md_history_2026_11_21.md` (search it for the
row or proc name). Unlike that file, this one is current: correct or delete an entry when
it stops being true. Where it differs from `CLAUDE.md`, `CLAUDE.md` wins.

"Counted arm" is the `--nogui` (`hcases`) arm; "display arm" is `dcases`.

## 1. Rows that pass for the wrong reason

- **Assert the path was taken.** A "this click touches nothing" row passes when an earlier
  gate returns before the code under test is reached (`CW13`: no result was loaded, so
  `calc::eval_click` returned before reading the buffer). Add a leg proving the input was
  really parsed or the branch really entered.
- **Assert a trajectory, not an end state**, when two steps cancel (Enter pushes, Pop
  removes: the stack is 0 either way). Record the value after each press.
- **An allow-list that excuses a control by name is a standing hazard** (`CW13`'s
  `$allowed`): a proc that stops being a stub while on the list leaves the row green and
  its sentence false. Keep the claim inside the sweep, or pair an exclusion with a
  deterministic positive drive.
- **A sweep needs a riding count.** A row whose only leg is "nothing leaked" can be
  emptied to one member with no red; assert the population size too (`[mt_sized $n 9]`).
- **Write a fixture leg for any row whose comparand is a snapshot.** A band at the foot of
  a file must open what the band above closed (`calc::close`), or it compares two error
  sentinels and passes.
- **Two numbers a row compares must differ by more than its tolerance, measured when the
  row is written**, with an explicit distinctness leg. The statistic is the adjacent pair
  the row compares, not the range: a per-edge series in periodic steady state repeats to
  about 1e-11 while its range looks ample. Add a control that drives the blind columns by
  name. The mirror case: a level that puts a quantity inside the tolerance door makes a
  discrimination row red on correct code.
- **A comparand that shares the product's loop agrees with its bug.** Give the derivation
  a different mechanism (a single pass holding one open transition, not the same paired
  `foreach`).
- **A suite can pass its full count against a wrong repair of the predicate it covers**
  (`test_calc_cross` against four wrong `calc::cross_pair` tolerances). Build each
  candidate and sweep it; when all fail, leave the predicate, declare the limit and make
  the rejecting sweep a row.
- **A fixture can pre-empt the claim**: `.calc.buf edit reset` right before a click
  empties Tk's undo stack, so a one-step-undo row passes with both `edit separator` calls
  deleted. Drive "the user typed, then clicked".
- **Press the button and assert what it answers.** Reading `wm protocol $w
  WM_DELETE_WINDOW` and then destroying the window travels `<Destroy>` and never
  evaluates the close script.
- **A fence keyed to a symptom dies when something else cures the symptom.** Assert the
  correct shape rather than a wrong one's absence, and re-run the site-by-site sabotage
  after any change in the same file.
- **A band that aborts deletes its rows from the verdict and is not scored as a failure**:
  `group`'s catch turns a bare `expr` or `dict get` on a disposition word or raise
  sentinel into one `ABORTED` line. Route every verb answer through its accessor, and
  make `missing=0` under sabotage an acceptance test.
- **A green gate says nothing about what nothing asserts** (issue 1650: no registered
  suite asserted `integ()`, `deriv()`, `prev()`, `ravg()` or `avg()` on any dataset). A
  (door × fixture) 2×2 needs all four cells. Establish discrimination by building each
  sabotage, not by arguing it.
- **Read the row that already drove a guard before adding it.** Rows `SO3`/`SO4` of band
  `MT27` exist so that refusing a guard is a measurement: a guard that refuses correct
  work is the wrong direction (ADE-L is a floor; a computable answer is returned, not
  clamped). Widen the declaration instead.
- **A key and the row asserting its exact key set land in one commit**; either one alone
  is a gate red.
- **A row that chooses its subject from what the product made can choose around the
  defect.** A leg that took "the first stub whose end points are in order" passed while
  the other stub of every pair was stored end-first and no point on its middle picked it.
  Walk everything the command made and assert the shape of each (rows `L12c`–`L12h` of
  `test_dblclick_connected_grow`).
- **A universal sentence over a fixture of one kind proves the kind, not the rule.** Every
  label of a net carried one name, so "takes only the labels of the first name" passed
  every row; no label sat near a selected wire and off it, so "near counts as on" passed
  too. Give a fixture the member the rule must refuse and the member it must not care
  about (rows `LP1`–`LP4`, `LM1`).
- **`check` compares strings.** An expected list written over several lines is not `eq`
  to the list a row built: canonicalise the literal (`lrange {…} 0 end`). And an error
  string from a `pcall` can have the very length the row expects of its list
  (`ERR:invalid command name "x"` is four words): test the elements' type before
  unpacking, or a row written to fail on the unchanged product throws there instead.

- **A limitation written into a row is a defect with a fence around it** (issue 1734,
  found by the user on the first use of Plot Difference). A Direct Plot emptied a
  difference trace. The documents recorded that as a limit, and rows `GS3` and `GU4` of
  `test_ase_plot_difference_1727` asserted the empty vector as the expected answer, so
  the suite was green because the trace was blank. The row that came closest, `GS2`,
  read a difference after a second difference and passed because that one door had been
  taught not to load the results: it fenced the work-around, on the only door that had
  it. No row pressed Ctrl-4 after a difference. When a document says "X stops working
  after Y", ask whose behaviour that is before a row asserts it. After a plot, drive the
  other doors a user reaches for next (band `GA`: the real key, its clicks, its ESC), and
  read the value where the user reads it (the readout bar): "the trace is still in the
  model" was true while the strip was empty.
- **A spy on a Tcl log seam does not see what the engine logs itself** (issue 1922). The
  replay rows of the viewer record what `wviewer::log_action` is handed and run those
  lines again. The engine writes lines of its own straight to the file
  (`graph_axis_zoom()` logs `xschem graph_axis_zoom ...` for a drag over the axis
  numbers), so the recorded session replayed to the same undo depth while the real log,
  holding both lines, replayed one step short. A row about "the log replays the session"
  reads the FILE (`xschem get actionlog_filename`, its size before the gesture, the lines
  it gained) and runs every one of them (rows `FL8` and `FL9` of
  `test_wave_fit_zoom_undo_1922`); `run_suites.sh` passes `--nolog` on its default arms,
  so such a row prints `skip:` there and runs under `--logdir` and on T1's display arm.
- **A door driven on a stand-in token can refuse for a reason the row is not about**
  (issue 1922). The first cut of row `FD8` handed `wviewer::zoom_to` windows that are not
  whole on a made-up token and read `0`; with the check taken out it still read `0`,
  because the write bracket (`wviewer::with_edit`) refuses a token with no window. The row
  now replaces the bracket with a recorder and asserts that nothing was written; a row
  about a refusal says which refusal by counting what the later stages were handed.
- **A file the product writes is made by the product's own builder in a fixture, cell by
  cell** (the join of issues 1983 and 1985). `test_ase_way_home_three_doors_1983` stood in
  for a campaign and wrote its index file with the product's writer but with rows made by
  hand, `-` in every cell but the name and the exit code. Nothing read the axis cells when
  the suite was written; issue 1985's check (`ase::campaign_rerun_other`) reads them, found
  a table that is not the campaign's and refused every `Re-run Point` of the suite before
  the code under test was reached: its `Re-run Point` rows red on the merged tree, and the
  red hid a defect of the product behind it (the status word written after the way-home
  sentence took that sentence down). The rows are now `ase::campaign_index_row`'s, and row `I1`
  asks the check itself whether the table is the campaign's. A red that reads `{}` where a
  result is expected is first asked "which refusal answered?" (print the line the product
  put up), and the suite is run again with an honest fixture before the product is cleared.
- **A stand-in that reads the windows before it hands on to the product runs the event
  loop first** (the same join, its second commit). `Re-run Point` queues the repaint of
  the tables (`after 0`) for the first wait of the point's run, by when the index says
  `-` and the point is entered as under way. A stand-in for `ase::campaign_rerun` that
  called `update` to read what stood and then called the product's own proc ran that
  repaint early, and the second session window read the table of before the press: a red
  the product does not have. The mode that hands on reads nothing first (mode `product`
  of `test_ase_way_home_three_doors_1983`); what stands meanwhile is read by a poll from
  inside the point's wait.
- **A comparand read back from the product agrees with whatever the product chose** (the
  difference's name, same report). Row `GK7` compared the CIW's *as trace '…'* with the
  vector name read out of the viewer's own model, so any name passed, `expr1` included,
  and no row said what a user reads on the legend. The name was a build's choice nobody
  had ruled. A string a user reads is asserted as a literal the row builds from its own
  inputs (band `GI`: `v(<second>)-v(<first>)`), on the surface that shows it (the strip's
  node token, the readout bar), for a name with a hierarchy path and capitals.
- **No row reads what no row was asked about, and a fresh window is one layout of many**
  (the new strip's X axis, same report; issue 1736). No row of that suite read an axis of
  any strip, and every plot landed in the layout a new viewer has: one subwindow,
  single-plot, nothing split, no strip made by a run's own plot, on a results file of a
  few points that the suite writes. The user's window, on the `tb_bandgap` bench, had
  strips from a run's plot in multi-plot. The closest row, `GK9`, asked which analysis
  the viewer shows. A plot gesture's rows compare the new strip's axes with its
  neighbours' in at least one layout a user makes (band `GZ`), and at least one band runs
  on a file a simulator wrote (`test_wave_expr_reattach_1734`, group `PV7` of
  `test_ase_plot_outputs`).
- **A zoom has two homes, and the view fixtures knew one** (same defect: its cause was
  not in Plot Difference but in the viewer's Replace). The engine's zoom lives on the
  rect; the viewer's own zoom, View > Fit and a marker write the window into the model.
  The bands that own the kept view (`PV` of `test_ase_plot_outputs`, `GZ` and `GV` of
  `test_wave_grid`) put their zoom on the rects only, by a fixture rule that says so
  ("the model is left auto"), so a stored window never met `~` or a run in multi-plot.
  The one row where a stored zoom met a Replace, `GV14` of `test_wave_grid`, had one
  strip in its subwindow and read its X only. Drive a zoom through each door that makes
  one, and read every strip, X and Y.
- **A rule written for one member is read again when a later feature gives it several**
  (same defect). "The strip a Replace leaves keeps the view" was written when a run's
  plot was one strip, and rows `SWD4` and `PO16d` asserted it on a fixture where that
  strip was the only one that came back. Multi-plot gave a run one strip per row, and
  its rows (`PO14`, `PR11`) read which trace lands in which strip and never a window: so
  the first row sat in the window stored for the last row's strip under two green
  suites. When a feature multiplies what a rule speaks of, the rule's rows are run on
  the new shape.
- **Traces of one scale cannot show a strip drawn in another's window** (same defect).
  The view fixtures' vectors all run over one range, so a strip in another strip's Y
  window still held its trace, and "the Y is some strip's fit" passed. Give the rows
  traces whose ranges differ by a large factor and assert that each strip's Y window
  holds its own trace's smallest and largest value, computed from the file's numbers
  (`PV7`, `GZ3`), not only that windows are equal to one another.
- **A screenshot is evidence about the door.** The session could not be replayed: the
  doors that made the picture write no action-log line. The picture named one all the
  same: the sweep took 0.8^4 of the X axis, which is four steps of the viewer's
  zoom-out, and the bottom strip's Y scale was the top strip's. Measure the picture
  before guessing a sequence from the log. And reconcile every picture of a report, not
  the first: the recipe that gave the first screenshot did not give the second without
  one more unlogged door (View > Fit), and the order of the strips in both said which
  door had been pressed before either (issue 1736).
- **A sentence about a thing is checked after the gesture that said it has finished**
  (the review of issue 1734's repair). "Trace '…' is empty … it draws again when …" was
  asserted after a Direct Plot and after a run's plot under Append, where the trace
  stays. Under Replace, the session's default, the same plot removes the trace a moment
  after the load has said the sentence, and no row pressed `~` with a trace that could
  not be evaluated. A row for a message drives every door that can say it, under the
  default settings first, and asserts with the sentence that its subject is still there
  (band `GG` of `test_ase_plot_difference_1727`: the sentence count and the traces left,
  per destination, per subwindow, per tab).
- **A predicate that asks the disk answers for the disk as it is now.** "A database whose
  path is no file exists in memory only" kept a Calculator table, and equally a
  file-read database whose file a run had deleted. Its rows handed the load their own
  keep list or held tables only, so the predicate never met the member it had to refuse.
  This is the "fixture of one kind" entry above again: row `RK6` of
  `test_wave_expr_reattach_1734` gives the predicate one database of each kind in one
  model, and `RV1` deletes the file under a live trace.
- **Every part of a repair has a break that turns a row red, or it has no row.** The
  review removed one line of the repair at a time and two came out with every suite
  green: the records dropped before a restore, and the walk over every tab where the
  shown tab would do. Both were decisions the crew had written down. After a repair,
  list each line that changes behaviour and build the break for each; a sabotage list
  that covers the bands and not the parts leaves this open. The fixtures said why: every
  restore row closed the window first, which drops the records anyway, and every
  Calculator-wave row had one tab.
- **Two orders that agree on the fixture do not say which one the product follows.** Two
  traces computed into one vector draw the expression computed last. A load that took
  "the first in the strips" was wrong, and "the last in the strips" passes a row whose
  later trace also stands later. Give the pair both arrangements (rows `RC4` and `RC5`).
- **A row that fences an economy needs the row where the cheap test and the thing it
  stands for part ways** (the second review of issue 1734's repair). Undo evaluated "the
  vectors the data lacks", and row `RU3` fenced exactly that: nothing else is computed.
  "The data lists the name" stood for "the data holds this trace's vector", and the two
  part ways once a name is handed out again: the trace leaves, a load makes no vector
  for it, a later trace is computed into the free name, undo brings the first one back.
  Its label then stood over the later trace's numbers. `RU3`'s fixture could not show
  it, because every vector there had one owner from start to end. For a skip of the form
  "it is already there", write three more rows beside the fence: the same name with
  other content (`RS1`, `RU5`, `GG14`), what was computed from it (`RS3`, `RU7`), and
  the case where it cannot be rebuilt and must not be left standing (`RS4`, `GG15`). And
  ask of every per-name record what it says once the name has had two owners: the
  analysis on record for the vector was the later trace's (`RS5`, `GG16`).
- **A row added to hold a second direction is red on the unchanged product only if it
  holds the first too.** "After redo the later trace reads its own nets" is green on the
  product that never evaluated at undo, because the vector was never touched. Put the
  undo reading and the redo reading in one row (`GG14`, `GG15`), or the redo row passes
  red-first's test of nothing.
- **Two mechanisms that each give a behaviour hide the removal of either.** The
  tip-of-the-day window kept its size both by a remembered largest size and by keeping
  the size it has; with either taken out every row stayed green (issue 1739). When a
  deliberate break stays green, look for the second mechanism before adding a row, and
  then remove one of the two or break both at once (the suite header's "the size left to
  Tk and no minimum size").

- **Two things that agree because both hit a wall do not agree.** Row `S25` of
  `test_calc_skeleton` asserted that one wheel notch over the function list's scrollbar moves
  it as far as Tk's own binding, and a comment recorded the two figures as equal "to the last
  digit". They were equal because the list could scroll less than three units in all, so 3
  units and Tk's 5 both stopped at its end. Six more catalogue entries gave the list one more
  row and the row went red on a change that touched no wheel code (issue 1760). When two
  measured numbers are equal, check that neither is the end of its range: drive the same
  comparison where there is room left.
- **A row that drives "the first entry" is a row about the alphabet.** Row `S23` of
  `test_calc_skeleton` clicked the function list's first item and expected a token in the
  buffer. A new verb whose name sorts first (`around`, issue 1787) is a measurement, which
  asks for a result and inserts nothing, and the row went red on a change that touched no
  click code. Pick the item by what the row is about (the first whose `calc::fn_action` is
  `insert`), not by where it happens to stand.
- **A relative comparison cannot hold a rounding hair against zero.** Band `MT28` of
  `test_calc_measure` drives one shape on a transient and on an AC database and asks for the
  same numbers on both. A drive whose answer is 0 on one arm and a rounding hair above 0 on
  the other fails it, though the two agree. Drive a shape with no zero in it (the train raised by one), so the
  comparison has something to be relative to (issue 1787).
- **An expected number derived from the formula is not the number the product owes when the
  product works on samples.** `ymax` at a window limit between two samples of `x(5-x)` owes
  the straight line between them (5.7), not the parabola (5.76); the row was wrong and the
  product right (issue 1760, row `EVD8`). Derive from what the samples are.
- **A row that compares against the product's own helper does not see that helper break.** A
  refusal was asserted equal to a sentence built with `calc::nest_say`, the proc that drops
  the translator's opening words; with that proc made to do nothing both sides kept the
  words and the row stayed green. One literal a user reads, beside the built comparands,
  turned the break red (row `EVA6`).

- **A row can hold a known limitation as its expected value.** Three rows of
  `test_ase_simdlg_0937` (`S22`, `S32`, `S45`) expected the bottom bar of one session window
  to name the simulator picked in another, or picked from the Command window; `S45`'s own
  comment called that "the known limitation recorded as D5" and added "the run resolves it".
  They went red the day the bar was made to name what its own run starts (issue 1762), and
  were right to. When a surface is supposed to predict something, assert it against the
  thing it predicts (here: what the run's own step puts in force), and when a repair closes
  a limitation, look for the rows that were written against it.
- **A refresh nobody asked for hides a stale label.** With the per-session bar taken out
  again, the rows that read a bar straight after another window opened stayed green: the
  label widget still held the text of its last repaint, which happened to be right. Only
  the row that repaints every bar first (`BS11`) saw it. Read a label after the repaint a
  user's next gesture causes, not only as it was left.
- **An event the window manager sends can do the job of the code a row is about.** Three
  of the four marks behind "the session used last" (issue 1764: opening a window, a launch
  raising it, closing one) were each also made by the keyboard focus the window manager
  hands over at that moment, so the row stayed green with any one of them taken out. Ask
  before the event loop turns (the opening), take the binding off the window first (the
  raise), or read the record itself (the close): rows `RK5` and `RK6`.
- **A row that fails by ending the suite names nothing.** Helpers that ask about a window
  answer a word for a missing one (`NOBROWSER`, `NOFORM`) instead of raising, so the row
  that asked is the red one (five breaks of `test_ase_save_browse_1763` ended the suite
  until its helpers did).
- **A reference read through the code under test moves with the break.** Row `I3c` of
  `test_selection_dim_1769` compared a highlight's pixel with "its own colour", read a few
  lines earlier by highlighting the same net: a break that dimmed every highlight dimmed
  the reference too, and the row stayed green. Tie the reference to something the code
  under test does not paint (here: the colour must be one of the palette's own, row `I3`).
- **"The canvas equals a fresh redraw" says nothing when both are wrong the same way.** It
  catches a painter that left something stale; it cannot catch a rule the redraw itself
  breaks. Sample a pixel against a colour the suite computes itself as well (rows `F3`,
  `U1` to `U3` of `test_selection_dim_1769`: the dim colour is the suite's own arithmetic).
- **"Is this colour on the screen" is answered yes by an antialiased letter.** The edge of
  a legend letter blends the layer's colour with the background, and a few such pixels
  land exactly on "the layer's colour, 35 percent towards black". Rows `OV6` and `OV7` of
  `test_wave_overlay_latest_1780` asked whether a shade was gone from the canvas and were
  red with the feature right. A curve is thousands of pixels and an edge is a handful, so
  ask for a count (`ov_has`), not for presence. A shade towards white on a dark background
  cannot be made by an edge; that half of the row never lied.
- **A fixture that writes the model where the product writes the strip tests nothing of
  the fold.** The bold trace is written into the strip's rect by a click and reaches the
  model only when something folds the strips. Row `OV16` first set `hilight_wave` in the
  model and rebuilt: the row was green with the fold taken out (break `t45`). Set it where
  a click sets it (`xschem setprop -fast rect 2 <i> hilight_wave <n>`), and say in a
  fixture row that the model does not hold it yet.
- **A row about "this door notes what it read" needs a window that has read nothing.**
  Row `OV15` restored a state into a window that had loaded the same file a moment
  earlier; the note that load left answered for the restore, and the row was green with
  the restore's own note taken out (break `t66`). Use a fresh session.
- **Two paths to one outcome: a row reaches one of them.** "Ctrl-R takes the later
  versions out" has a path for a window that keeps a trace on earlier data and one for a
  window that keeps none. Every row of `test_wave_overlay_latest_1780` went down the
  first, and the second could be deleted with the suite green (break `n5`). When a proc
  branches on a count, write one row per side of the branch (row `OV16`, second half).
- **A helper that looks a thing up by its exact label answers MISSING when the label
  gains a suffix.** `rd_at` of `test_ase_plot_difference_1727` found a read-out entry by
  its name; when a kept trace's name gained its time (`v(b)-v(a)@01:02:03`) two rows went
  red on a value that was right. A helper that searches by name should say which part of
  the name it matches (`rd_plain`), and a row should assert the new part once (`GG18`).

- **A break that turns no row red does not prove the code dead; it proves no row reaches
  it.** Break `m2` of issue 1780 (a file state kept again gets its old kept name) turned
  nothing red, the code was reasoned to be unreachable and taken out, and an hour later a
  check on a longer path (a reload between two selects, then `u`) found the defect it had
  repaired. Before removing code on a loose break, find the caller that could reach it and
  write that scenario; "the sweep spares those copies" was true of one door and not of the
  load that drops them.

- **A repair can mask an older break: run the whole break table again after it, not only
  the new breaks.** Ctrl-R got a second read "as the analysis ASE-L names" when the first
  finds nothing (issue 1780). The row that used to catch break `m6` (Ctrl-R ignores the
  row the dialog chose) used a file that holds one analysis, so the new second read gave
  the unbroken answer and the row stayed green. It needed a file that holds both (row
  `OV27`).

- **A repair that asks a question at another moment needs a row at each moment.** Whether
  a result is the session's own was asked when a waveform was kept; the third repair
  round of issue 1780 notes it when the file is read (`wviewer::read_note`) and asks the
  session only where no note stands. Two legs of band `OV38` that used to turn red when
  the question at the keep was broken stayed green under the same two breaks afterwards:
  the note answered first. The old question is still asked, by a door that notes nothing
  (Results > Select of the last run), and it needed a leg of its own (`OV38` (r)) beside
  the pure checks of `OP5`. When a fact moves from "asked then" to "noted earlier", keep
  one row where the note answers and one where it cannot, and run the old breaks again.

- **A break of the ORDER of two statements needs a variant that changes nothing else.**
  Break `s5` of issue 1780 moved the undo point of a Direct Plot to before its keep, which
  also made the point unconditional, and the one row that turned red was the row for "no
  step when nothing was kept". With the step dropped again when nothing was kept, nothing
  turned red on any arm: a later repair (the undo history pinned with the model) had made
  the order invisible, and the comment beside it still said what the other order "would"
  do. When a table of breaks is carried from another tree or an earlier pass, run it again
  on the code as it is and read WHY each row is red. (Since the user's ruling of
  2026-11-27 every Direct Plot is one undo step, so the row this entry names now asserts
  a step where it asserted none, and `s5` can no longer be built as written: the point
  is `wviewer::plot_undo_open`'s. The builder of that change built the same break again,
  the point taken before the keep, and it still turns no row red.)

- **A fixture where "it stays" and "it is made again" give the same value fences neither.**
  A check said a trace pinned to a copy still loaded stays on it, and the only loaded copy
  in the fixture was the very copy the keep pins to, so a step made plain and pinned again
  read the same. With every pin made plain the whole suite stayed green while the user saw
  run 2 where run 1 was kept. The fixture needed a third copy, loaded and not the keep's
  own (issue 1780, B11). Ask of each "stays" row what the wrong code would leave there.

- **A bound is held by rows that stand ON its edges, on both sides.** Band `S` of
  `test_obj_pos_bounds_1719` stored at positions well past the count and well below -1, and
  with the store factories accepting the count plus one every row stayed green while the
  saved file held a zero object: an off-by-one lets through the edge and nothing else. Give
  each bound the first value past it on each side (`opb_seam_pos`, `opb_door_edge` in
  `obj_pos_bounds_child.tcl`), and break the bound by one in a throwaway copy to see the
  row turn red.
- **A sweep of a verb's doors runs with the state the arm needs, or it measures the guard in
  front of the arm.** A sweep of the index-taking verbs called `xschem raw value` and
  `xschem raw values` with no results file loaded; `xschem raw` answers "No raw file loaded"
  before any arm, so both came back clean with an unbounded read behind them (issue 1719,
  band `R`). A leg that says what state the call was made in (`OPB rawfile ...`) keeps the
  row from passing that way.
- **A row that drives the engine's verb does not press the product's door** (issue 1923,
  the close pass). The rows for "ASE-L's netlist keeps the selection at the design's own
  level" called `ase::with_design_current` with a script of their own that ran
  `xschem netlist`, so the by-product ASE-L runs behind its netlist (the capture of the OP
  save cards, whose walk unselected) was never reached, and the suite was green while
  Netlist > Recreate and Netlist and Run unselected everything with the default
  settings. Press the door the user presses (`ase::ui::do_netlist_recreate`,
  `ase::ui::do_run`), with the settings a new session has, and hold in a fixture row that
  the by-product ran (a counter on `op_annot::save_cards` and on its descents).
- **Two holders that each keep a thing hide the removal of either**: with the door's
  bracket or the capture's bracket taken out, the selection was still kept by the other.
  Each got a row about what only it does (which holder parked, in order; the capture
  called by itself; the draws on a display).
- **A row that says "the window is as it was" must hand the old code something to
  change.** Row `V2` of `test_sod_rect_toggle_1907` (an empty Direct Plot leaves an open
  viewer alone) stayed green with the guard taken out until the results file was written
  again before the gesture: only then does the old read keep the trace on the earlier run,
  which the row compares whole. Take the guard out and see the row red before you trust it.
- **A helper that ends the previous row's mode runs that mode's end.** With the real
  `ase::ui::dp_finish` in place, an `arm` that called `ase::ui::sod_end` plotted the queue
  the row before had left, a viewer came up, the current window moved to it, and the next
  real-event row was told the window shows another design. Drop a mode with
  `ase::ui::sod_release` and the records; end it only where the end is the claim.
- **Rows about "the user's next action" that share one staging can repair each other**
  (issue 1923). After a hierarchical netlist on the memory undo engine the old code said
  nothing was selected while the objects still carried their flags; the first next action
  of the band, a click that selects one more instance, brought the whole old selection
  back, and the move and the Delete placed after it in the same staging were green on the
  unchanged build. Stage each next action by itself (load, select, the call under test,
  ONE action), and run the suite on the unchanged build to see which rows stay green.
- **`xschem undo` after a move is not "the selection as it was"**: a control that moves
  the selection and undoes, and then goes on with "the same selection", goes on with what
  the undo left (issue 1923: Find's hold then parked something else than the row had
  recorded). Take the control in a staging of its own and stage again for the row.
- **A file that exists only while a gesture is under way cannot be made by the gesture's
  one-shot verb**: `xschem copy_objects <dx> <dy>` writes `.selection.sch` and removes it
  in the same call (issue 1923). A row about "the file is still there" writes the file
  itself, says in its name what it stands for, and removes it afterwards.
- **A graph takes no press without a display**: `waves_callback()` returns at once with no
  X connection, so a row that clicks a graph is red with `--nogui` on every build, and red
  "first" for no reason of the repair. Such a row prints a `skip:` line there and runs on
  the display arm (row K11-graph of
  `tests/headless/test_mid_drag_other_button_turn_or_key_2304.tcl`).
- **`xschem instance_bbox` after a copy begun is not the box as loaded**:
  `copy_objects()` START recomputes the boxes of what is selected, and a copy given up
  leaves that box. A row that asks "the device's box is as it was" after a gesture with a
  copy in it takes its comparand from a copy given up, not from the fresh sheet (row C5 of
  the same suite: against the box as loaded it stayed red on the repaired build).
- **A stand-in simulator that outlives xschem is ended by its own next line of output**:
  its output is a pipe to xschem, and a write after xschem has gone ends it (issue 1964:
  a row that reads "the simulator is still there" failed twice on a loaded machine, by
  that reading, which was not seen directly; the rows that read "the simulator was ended"
  could have passed for the same reason). The
  stand-in writes everything it has to say BEFORE the mark the row waits for, and nothing
  while it is held. The same for the process id a row reads: written before the count the
  row polls, or the row reads the previous run's id (a process that is long gone).
- **A wrapper in front of a real simulator takes the simulator's place as a process** (issue
  2325): the guard of the operating point server (`src/opserver.tcl`) signals the process it
  started. Measured with a stand-in for the simulator, a `sleep` that ends by itself, with
  the server started the fifo way (the guard's shell is the same in the other way: read,
  not measured): a wrapper that starts it as a child and waits is gone after
  `opserver::stop` and the child is still there; a wrapper that `exec`s it leaves nothing. So the wrapper prints what it
  has to say and then `exec`s the real program; a filter over the program's standard output
  is a process substitution of that `exec` (`exec "$real" "$@" > >(...)`, bash), and the
  exit status is the program's own (rows C1 and C2 of that issue's suite read the status;
  the filter is shown by the two lines of an analysis' begin and end, which only the wrapper
  prints: a build that keeps a log prints the line of the run's end by itself). Rows behind such a wrapper ask for what holds with any
  simulator behind it (a count that is at least what the wrapper prints, an answer that
  equals the answer without the wrapper's lines), never for a simulator that lacks a feature.

- **A wait that keeps a sentence fresh must look for the event BEFORE it says the sentence
  again.** `while {...} { say ; if {ended} break ; after 20 ; update }` serves the end inside
  `update` and then says the sentence once more before it looks: whatever the end wrote over
  it is covered, and the row cannot fail. Say, `update`, look, break (rows R3 and T1a of
  `test_netlist_lacks_said_at_run_end_2011`: the first form of T1a read the tab's own
  sentence in the label on a build that had written over it).

- **`u u U` and a look at the last sheet cannot tell an empty undo list from a kept one.**
  With one step on the list the three presses end on the sheet they started from either
  way (`u` takes it back, `u` does nothing, `U` makes it again), so a row "u u U change
  nothing: the list is empty" stayed green when the list began to be kept (row B6 of
  `test_undo_kept_across_a_look_2008`, issue 2047). A row about an undo list reads the sheet
  after ONE press, or walks to the list's end and compares the sheets it passed with a hand
  list. And a sheet's signature must hold the kind of object the step touches: a pin is a
  rectangle, and a signature of names, wires and texts saw no step where `u` took a pin off
  (row T2 of `test_in_hand_costs_one_step_2049`).
- **The status line cannot show the ORDER of two writers; the Command window can.** Two
  sentences written by one press leave only the last in the status line, so a row "the press
  says A and not B" that reads the status line passes with B said first. Rows J-1 to J-3 of
  `test_u_gives_up_a_line_or_a_shape_2045` (the give-up's word against issue 2048's
  sentence) are red on the wrong order only with a display, where a stand-in for `ciw_echo`
  counts what the Command window was told; without one they pass either way, and the
  suite's comment says so. Build the wrong order once and read which arm goes red.
- **A note that compares two counters is not a note of WHOSE list it is.** A run of wire
  pieces noted "the list reads cur, head"; a list given back by a way up read the same two
  numbers and was taken for the run's own (rows J-5, J-6 there). A row for such a note makes
  the counts EQUAL on purpose: two steps on the sheet above, two pieces below.
- **A row "the viewer is left as it is" needs something on the strip first, and the real viewer.**
  The model that stands in for the viewer without a display (`rw_stub` of `ase_rows_lib.tcl`) takes
  every row it is handed, so a plot that empties ASE-L's strip and fills it again with rows the real
  viewer would refuse reads "unchanged" there: row `T2147-F2 ... LEAVES THE VIEWER AS IT IS` passes
  on the unrepaired code without a display and is red with one. Plot an earlier run first, compare
  the strips before and after, and count the row as proven only on the display arm; the sentences
  (said once, no `unknown token`, no `could not plot`) are what the arm without a display proves.
- **The row library's stand-in viewer decides a strip's axis from `ase::plot_sim_type`, not from
  the data** (`rw_stub`'s `wviewer::add_trace` in `tests/headless/ase_rows_lib.tcl`), and its
  `wviewer::attach_raw` notes a read every time. So without a display a row cannot read whether
  a DC sweep drawn on a bench that also ticks noise has a linear X, nor whether the plot button
  "read nothing": read the names of the strips there, and the axis and the `could not plot` line
  on the display arm (group `T2147-D` of `test_noise_run_plots_2147`).
- **A gesture and then its opposite proves nothing about a step** (issue 2187): on strips of
  two scales, where each strip moved by a share of its own window, a Shift-wheel notch up and
  then a notch down brought every strip back onto one span, and a Ctrl-Shift-wheel notch in on
  one strip and out on another did the same: both rows were green on the unrepaired code. A row
  about drift steps ONE way (or the same way on two strips), from a fixture made anew, and reads
  the ends after it (rows `K2187-1` and `K2187-4` of `test_wave_wheel_two_scales_2187`).
- **Take the keyboard BEFORE moving the pointer** (issue 2187, the repair pass): an arrow key in
  the Waveforms window steps the strip the pointer was last over, and the helper that gives the
  plot the keyboard (`ms_focus`) moves the pointer. A key helper that sent its `<Motion>` first
  and took the keyboard after it pressed its first key over the FIRST strip, whatever strip the
  row named; the next key was right. Rows about "the pointer on strip N" then pass or fail for
  another strip. And a round trip from the state right after a plot is a row of its own: the
  suite that began every row with a box never saw the full view (rows `K2187-14`).
- **A tolerance on two windows is judged against what the ENGINE writes, at more than one
  width** (issue 2187, the last pass): a box or a middle-button drag is handed over in C, which
  writes each strip's window with eight figures, each strip rounded on its own. A test of "the
  same span to a millionth of the window" held after the suite's one wide box and failed after
  a narrow box late in the run, where eight figures of the ends are coarser than a millionth
  of the width; on a `Log X` strip the same figures are powers. Rows about "after any box"
  draw a wide box AND narrow ones at two places, by real events, and a second road (box,
  notches, drag); a table over widths and run lengths belongs in the receipt (rows
  `K2187-16`).
- **A row about "the strip comes back" needs its sibling "the strip that was apart stays
  apart"** (issue 2187, the small pass): a rule that let a `Log X` strip rejoin the pointed
  strip after a pan past the start of the data was held by a row whose every strip began on
  one span, and by a pure row that said "whatever its window": the second pinned the defect
  (a strip typed apart was taken onto the pointed strip's window, with no `u`). Where a rule
  loosens a test of "the same", write the row of the pair a designer put apart first, at the
  place the rule loosens it (rows `K2187-21`, `K2187-22`).
- **A helper that rests on where a form opens breaks when the form opens elsewhere** (issue
  2142): nine suite helpers opened Graph > `Axes...` and picked a strip in its box only
  `if {$gi != 0}`, because the form opened on the first strip; when it took the last strip
  instead, every row that typed "for strip 0" wrote the last one. A helper sets the box
  whenever it does not read the strip it wants (`if {[$aw.graph get] ne $gi}`), and a row
  about the form's own choice is the only one that reads the box without setting it.
- **How long a line over the ASE-L status bar stands is driven, never read from the callers
  that take it down.** Issue 2147's papers said the short form of a fail-safe sentence "stands
  through a run that fails", read from the two callers of `ase::ui::plot_why` with no text.
  `ase::ui::set_status` takes ANY line over that status bar down at every status word, so the
  line went at the next run's start while the Waveforms window's own row kept it. Drive the
  next thing the user does (a run that fails, a run that plots, a press) and read both places
  after it (rows `T2148-G` of `test_noise_other_doors_2148`).
- **A row for a cure a sentence names FOLLOWS the cure AS THE LINE IS TYPED, from the state the
  line is said in.** Issue 2148's first cut told a refused Direct Plot "select a result of
  another analysis in Results > Select… and press ~". Its row saved such a result BEFORE the
  refusal and made the Direct Plot again without pressing `~`: green, while on the ordinary
  bench the list offers no such result and `~` draws the ticked rows, not the picked net (the
  second reader's F1). A row that makes the cure possible by its own setup, or that does one
  step more or less than the line names, passes on a cure nobody can follow (rows `T2148-DP
  THE CURE FOLLOWED`, `THE KEPT CURE FOLLOWED AS TYPED`, `T2148-DA THE CURE FOLLOWED`).
- **The count of decks does not say which line of a replayed log started the run** (the join
  of the eleventh round, row R4 of `test_run_key_log_line_2125`): with the refused presses of
  the run key written as live lines (the fault of issue 2125, put back in a copy of the Tcl)
  the replay still handed the simulator ONE deck, because the first live line starts the run
  and every later one is refused while it goes. Read also what the replay said (the refusals
  of a run under way among the lines the log gained) and the lines of the replayed part.
- **A row for "the release after X" must be seen to reach its branch** (issue 2162, row G8 of
  `tests/headless/test_action_pos_2162.tcl`): it was written for the re-select that follows a
  click whose move is given up after a stub wire; issue 1976 had closed that branch for every
  click a hand makes, and the row passed on the code before and after. The branch is reached
  only when the undo list moved while the button was down, and the row that stages it types
  `xschem push_undo` between the press and the release (rows U1, U2).
- **A row about WHICH PLACE an action reads needs both directions** (the same suite): one
  place where the first candidate is on an object and the second on nothing, and one the
  other way round. With one direction alone a double click "with the crosshair on the wire"
  was green on the code that read the arrow: the click before it had selected the wire and
  the double, finding nothing under the arrow, left the selection as it was (row D1).
- **A session log row is not red just because a pick moved** (row R1): the click's line is
  written by `log_action_stash_select_at()`, which snaps the place itself, so with a
  crosshair the line was right before the pick was.
- **The last click's line is not in the log yet when the row reads it** (issue 2225). A
  click's `xschem select_at` waits in a one-line holding area until the next line of the
  log is written (so that a descend can take it into its own line), and a row that reads
  "the lines the log gained" right after a click misses the click's line and finds it at
  the head of the NEXT row's lines. The first probe of that issue read four clicks as
  "wrote no line" and one as two lines for that reason. Write a mark line before the read
  (`xschem log_action {# end of the steps}`: a line written by `log_action()` writes the held
  one first, and since the repair pass of issue 2193 so does the Command window's writer
  `log_action_noecho()`; before, a line typed there landed BEFORE the click that came before
  it, and no row had a click held before a typed line) and leave the mark out of what is
  given again. A session that ends with a click and no line after it writes that click at
  its end (issue 2246, `xwin_exit()`): a row about it needs a second xschem that ends, and
  reads that one's log (rows E of `test_log_ends_as_session_2241`). And a row about "the replay ends where the session
  ended" compares the SELECTION and the highlights too, not the sheet alone: three of the
  four clicks of that issue left the sheet right and the selection wrong, and the next key
  of a log acts on the selection. And run such a row WITHOUT a crosshair too, at a place
  between two snap points: the click reads the arrow's place there, and a line that holds
  the snap point finds another object when it is given again (the second reader's F2; rows C
  of `test_log_pickup_and_clicks_2225`). A place on a device (found by its box) keeps the row
  off the zoom; a place beside a wire is found within a distance that grows with the zoom.
  And read the SECOND telling: give the log again by `source` typed in the Command window
  with the session log on, and give THAT session's log again (the door, Tools > `Replay
  action log...`, writes no lines, so it never shows this). A command that acts when it is
  given again writes its own line there, and that line was less than the click's (the
  closing reader's F2 and F3; rows L of the same suite).
- **"From the menu" and "typed" are two doors with two logs** (issue 2245). Edit > `Move
  objects` taken through the menu (`$m invoke [$m index {Move objects}]`) writes NO line for
  its start; the same command typed in the Command window does (`xschem move_objects`), and
  only that log left a replay waiting for a click. A row that stands for the menu takes the
  entry, and a row that stands for the Command window types into its entry; a finding of one
  door is measured at the other before it is said of both. And the selection after a
  put-down and a selection rectangle write no line: a row that compares the whole selection
  at the end of a replay is red there for an older reason (rows T of
  `test_log_ends_as_session_2241` leave the selection out and say so). A plain click on the
  empty sheet that lets a selection go writes `xschem unselect_all` since the user's ruling
  of 12 December 2026 (issue 2242): a row that counts a session's lines counts that one. So
  does a press that begins a wire at a pin or at a wire's end while something is selected.
- **A row that presses "on a wire's end" names what must be there, in its expectation.** A
  second reader's case pressed at 200 100, an end where two wires meet in THAT reader's
  bench; on the suite's own bench nothing ends there, the press was a press on the empty
  sheet, and the row would have been green on the cured code for another cure's reason
  (issue 2242: the empty sheet's press writes the same line). The piece's own line (`xschem
  wire 200 100 300 100`) in the expectation showed it before the build. A free end is yet
  another road (the grab of issue 0017): make the end one where two wires meet and no pin is.
- **A new word on a line of the log: give the line to a build from BEFORE the change, and to
  the command's own refusals.** `xschem move_objects 40 0 kissing stretch deselect` on two
  older builds was carried out with the word dropped (the rejecter of issue 0266 reads the
  two slots after the command's name; words after the deltas are issue 0406's), and the word
  before the deltas was refused: which of the two a design wants is a ruling, so measure it
  before the form is fixed (issue 2243, the receipt's `## Repair pass`). And the menu has more
  than one entry for a verb: issue 2245's first cut drove Edit > `Move objects`, called "the
  menu" right, and missed the entry under it, which takes the wires.
- **`tests/headless/test_readonly_guard.sh` edits a sheet of the tree and leaves it unsaved**:
  after it, `xschem_library/examples/Q1~.sch` stands in the tree and git does not show it.
  Count the autosave files after any suite run by its own launcher.
- **A row that says "it says nothing" reads the whole stream, not the lines it knows**
  (issue 2190). `startline` of `test_start_line_print_exit_code_2190` kept only the lines that
  matched a print's sentences, and row K1 ("ends with 0 and says nothing") passed while the
  stream held two lines of a failed `tkwait` on every `--nogui --svg`. A probe that printed
  the whole stream showed them. The helper now names the first line it does not know
  (`OTHER: ...`), and that also brought out the SVG writer's own older line beside the
  sentence.
- **A row that says "the picture is written" reads the SHEET in the picture** (issue 2189).
  Row N1 answered `svg` for any `<svg ... </svg>` and was green on a file that held the
  background rectangle alone, the same 3096 bytes for every sheet: a second reader found it
  by the one md5 of three sheets. The helper `what` now reads the devices' names in the SVG,
  and the PNG is compared byte for byte with the export the session itself makes on that
  start (`--command "update; xschem print png <file>"`), not with a size.
- **A row that starts a program which may stand gives it a bound that reads as a FAIL in
  words, and the bounds of a suite add up under the launcher's own** (issues 2189, 2190).
  With 40 s a start, the display arm on the code before the cure read `TIMEOUT` from
  `run_suites.sh` (200 s), not the rows' reds. `timeout -k 5 20`, the answer `timed out`,
  and a count of the starts that stand on the code before.
- **A row that says "no stale number is kept" first makes the state that would be stale**
  (the join of issues 2161 and 2187). Band K2187-J4 asks that the lowest X kept per file
  holds no strip's number after a key that renumbers the strips. Its first cut asked the
  Log X strip alone before the key, and stayed green on a probe-only copy of
  `wviewer::x_low` that kept its answers BY STRIP NUMBER: nothing had been kept yet under
  the number the strip moved to. With a step on all four strips before the key (every
  strip asked once) the same copy is red. Fill the store under the old numbers, then
  renumber, then ask.

- **Close a stream on the program itself.** A probe that puts `timeout`, `nice` or `env`
  between a redirection that closes a stream (`<&-`, `>&-`, `2>&-`) and the program under
  test does not test a closed stream on a machine whose coreutils are uutils: they hand
  /dev/null on in its place, and the row is green for a stream that was never closed. Close
  in the `sh` that becomes the program (`timeout <n> sh -c 'exec "$@" >&-' sh <program>`),
  and let one row prove the helper on a stand-in (row C0 of
  `test_start_line_three_things_2238`, issue 2238).

- **A readout between the gesture and the key repairs the state the key meets.** `xschem
  selection`, like everything that calls `rebuild_selected_array()`, makes the list of
  selected objects anew and sets or clears `SELECTION` in `ui_state` from the marks it
  finds. A row that makes a gesture, reads `xschem selection` and THEN presses the Delete
  key tests the key on a state the readout made. On the code before issue 2237 a click on
  the free end of a wire left a mark with the bit down: the Delete key right after the click
  did nothing, and the rows of the first cut (the readout, then the key) showed the key
  deleting a wire. Press the key with nothing between the gesture and it, and give the
  readout a staging of its own (procs `wcase` and `scase` of
  `test_wire_end_click_selects_its_wire_2237`; its rows G2 and G3, which press the key inside
  a logged session, are the ones that found it).

- **The same press can be another gesture without a display, and a switch written `0 && A ||
  B` switches off only A.** Two things row S4 of `test_wire_end_click_selects_its_wire_2237`
  taught. Without a display the press on a wire's end that lies under a second wire did not
  grab the end: it moved the second wire, on the cure and on the code before alike, so the
  row was red for a gesture that never happened. Read, in the row's own values, that the
  gesture took place (the wires after it) before reading what it selected, and where an arm
  cannot make the gesture print a `skip:` that says so. And when a step of a function is
  switched off to see which rows need it, wrap the WHOLE condition: `if(0 && (a) || (b))`
  leaves `(b)` alive, and the run then "proves" that no row needs the step.

- **"A selection that names an object that exists" is satisfied by the WRONG object.** The
  first cut's `u` rows of `test_wire_end_click_selects_its_wire_2237` read only that no entry
  of the selection after `u` named an object that is not there. After a drag of a wire's end
  and `u`, another wire was selected (the one standing where the dragged wire's new record
  had stood), the Delete key right after deleted it, and every such row was green over it. A
  row about a selection reads WHAT is selected (the object by something a designer sees: its
  coordinates, its name), and presses the key that acts on it in a staging of its OWN, with
  nothing between the `u` and the key, reading what the key took from what is left (the
  third and fourth stagings of `wcase` there, and rows Y1 to Y24). The rows as first written
  read the selection between the `u` and the key: the trap of the entry above, one step
  later, and "the Delete key right after the `u`" in their names was not what they did.

- **`xschem getprop wire <n> lab` reads the net's name, not a mark of yours.** A probe that
  gave every wire `lab=<name>` to tell the wires apart read `#net1`, `#net2` after the first
  move: the netlister writes the net's name there. Mark a wire with a token of your own
  (`tag=...`) or tell wires apart by coordinates that no two share. The same for a row that
  proves a property landed on the right wire: write and read a token the product does not
  own (row V3 there writes `tag=XQ` through the form of the key `q`).

- **Measure WHERE a step is pushed before you build "give the step back".** The papers of
  issue 2237 said the grab of a wire's end pushes its undo step at the press; the undo
  position read after the press and after the release (`lindex [xschem get edit_marks] 0 2
  3`) showed the push at the RELEASE, inside `move_objects(END)`. The cure was then not to
  give a step back but not to run the END. The same readout is a cheap row: the position,
  every wire's id (`xschem wire_id <n>`) and the order of the list before and after a gesture
  that must change nothing (row U3 there).

- **A replay "in two processes" needs the second process.** `replay_action_log` in the
  session's own xschem runs on ids, counters and settings the session left; rows V1 to V5
  there write the lines the log gained to a file and start a fresh xschem on the bench as
  saved (`exec ... [info nameofexecutable] --nolog --rcfile <rc> --script <probe> <bench>`,
  as `fresh_replay` of `test_given_up_doors_leave_comment_2192` does), with the helper procs
  handed over by `info args` and `info body`, and compare the two ends as one value, the
  ORDER of the wire list included.

- **A line added "to be safe" gets the same proof as a cure: switch it off and see a row go
  red, or take it out.** When the release of a shape's point was turned from
  `move_objects(END)` to `move_objects(ABORT)` (issue 2237: a click with nothing moved), a
  call was added that made the selection list anew and drew it, on the thought that the END
  had drawn the shape and giving the move up would not. The pixel row written to fence it
  (row P4 there: the window after the click against a fresh redraw) stayed green with the
  call switched off, and so did every line of the probe (the picture, `ui_state`, what is
  selected, after a click, a drag out and back, an Escape with the button held): the shape
  is marked and drawn at the press. The call was taken out. Measure on the code BEFORE the
  change what the window shows, and measure again with the new line off, before the line
  stays.

- **A shape has no readout of its place; its saved text is one, as the LAST readout.** There
  is `xschem wire_coord` for a wire and nothing like it for a line, a rectangle, a polygon or
  an arc. `xschem saveas <a file of the scratch folder> schematic` and the shape's line in
  that file tell where it is (proc `shapetext` there), but it renames the sheet: read it
  last in a staging and load the bench again after it.

- **A click held from the row before is one of the next row's lines, unless the row flushes
  first; and a zoom row is a proof only where the code before is red at that zoom** (issues
  2249, 2250). The line of a click waits for the next line of the log
  (`log_action_stash_select_at()`), so a row that reads "the lines the log gained" after
  `set n0 [logsize]` also gets the click the group before it ended with: the first row of
  `test_ctrl_press_line_2249` counted four lines for three on the code before, and three on
  the code after only because the cure made that last click write a line at once. Write a
  comment line BEFORE the size is read (`xschem log_action {# end of the steps}`, as proc
  `session` of `tests/headless/press_lines_2249.tcl` does), not only after the steps. And a
  row that gives a click's line again "in a zoomed view" names its number of steps from a run
  on the code before: at another window size the view of the whole sheet has another zoom,
  and the row that zoomed in 8 steps was green without the repair (the wire was still within
  the view's distance); 12 steps is red there. Run the row once with `XSCHEM=<the build
  before> tests/headless/run_suites.sh --logdir <suite>` before it counts as a proof.
- **Four things the rows of a selection's line taught** (issues 2250, 2251, 2278).
  (1) `xschem zoom_in` zooms about the pointer's last place: a row that zooms in the session
  after rows that left the pointer elsewhere puts the pointer on its object first (`pl_hover`),
  or its click lands off the window and the row reads "no lines" (row B2250-C5 did, once a
  sweep of clicks stood before it). (2) `tests/headless/run_suites.sh` hands on only the lines
  of a suite that begin `FAIL`, `FATAL` or `skip:`: a failing row's reason printed with blanks
  in front is lost, so the suites of this item print it as `FAIL-why: ...`; and a row whose
  expected value was guessed is corrected from that line, never from a second guess. (3) After
  Escape with `escape_deselects` off the objects stay marked and listed (`xschem selection`,
  `xschem get lastsel`) and the window's selection bit is off (`xschem get ui_state` is 0), so
  the Delete key does nothing: a row that presses a key after such an Escape reads the bit, a
  row that reads the list does not, and the two disagree (row B2251-L13 presses no key there).
  (4) A text's box is not the same in every view: a row that gives a click's line again at
  many views counts the clicks on a text's edge apart (row B2250-C11), or it pins a figure
  that follows the font.
- **Three more from the same item** (issues 2251, 2278). (1) A row that
  asks a proc's body for a call (`regexp ... [info body ::p]`) reads the proc's COMMENTS too:
  a comment that names the command made row B2278-T1 red; take the lines that begin with `#`
  out of the body first. (2) A gesture whose rectangle ends exactly ON an object's coordinate
  takes it at one zoom and not at another (the pixel the pointer stands on is a little beside
  the figure): another bench took a wire's end at x = 200 where the suite's
  bench, with another view of the whole sheet, did not, and the row measured nothing. Give
  the edge ten units of margin. (3) **What a row of the stock profile sees depends on
  which profile the PROCESS ran first, not on the display.** In the stock profile a move
  of a stretched end gives ONE slanted wire where the stock profile was the first one of the
  process, and TWO right-angled wires where it was set after the Cadence profile in the same
  process (the Cadence profile leaves settings behind that the stock settings line does not
  put back). Measured with and without a display, before the issue and after it: the same
  on all four. A session that ran the Cadence rows first and a fresh xschem that did not
  therefore differ in the move's wires; the first write-up of this blamed the display, which
  the measurement did not bear out. A row of that profile compares the ENDS of the selection
  across the two and asks only that the wire went along in both (row B2251-L23s). When a row
  differs between a session and a fresh xschem, vary the ORDER of the profiles before the
  display.

### A fixture cut smaller than the sheet where the fault was met (issue 2394)

- The first fixture for the bus tap's chevron was ONE tap on a bus between a label and a free
  end. On the tree before the change that move was refused for another reason (a pin off its
  net), so the row "refused, the sheet as it was" was green before and after and held
  nothing. The fault needs the neighbours: three taps side by side, the shape of the sheet
  where it was met. Run a new row on the tree before the change and read WHY it is red
  there, not only that it is; a row that is green there holds something else.
- A reader "the run is whole and straight" passed on the tree before for an oblique move with
  a feed under the device's other pin and failed with a label on that pin: the corner fell the
  other way. Before a row holds a shape, make the same move on two fixtures that differ in
  what hangs on the other pin.
- A refusal that a row holds can be the by-product of another fault. Rows of issues 2352,
  2355, 2357 and 2326 hold "refused" for a block moved two pitches of its pins; the refusal
  came from a net label that could not ride the slanted wire of the rigid relay (its pin left
  its net). A cure that let such a label stay made the armed move of that block pass, with
  the relay's wires kept. Before a rule changes, run the suites that hold refusals near it and read WHY each is
  refused (`fluid_last_move_net_change`, the sentence), not only that it is.
- A net label on the far end of a feed is on most sheets: a change of where such a label is
  put changes the saved bytes of a large part of a probe's moves while every netlist stays.
  Compare netlists first, then read a sample of the sheets line by line.
- A row can tell one thing by another thing's side effect. Rows of
  `test_log_pickup_and_clicks_2225` and `test_log_ends_as_session_2241` told "the wires went
  with the device" by the label on a feed's far end standing a move's distance away. That
  ride was the fault of this issue, and its cure turned red rows that say nothing about
  labels. Read the thing itself: the wire that ends on the pin where the device stands now
  (`took` in the second suite).
- A control row is checked against the build it is a control for. Row `L14` of this issue's
  suite was written to hold "a label does not stay on a wire left slanted"; with that test
  taken out of the source the row stayed green, because the move is refused for another
  reason. Its text now says only what it shows. Build the mutant before trusting the row.
- A probe that tells "the move was made" by comparing the saved sheet with the FILE reads
  every step as made on a sheet whose first save differs from its file. Compare with the
  sheet saved after the undo.
- **A suite that moves the X server's own pointer takes it out of the window before it
  ends.** Rows `P1` to `P3` of this issue's suite put the server's pointer over the drawing
  area (a real pointer, `tests/headless/real_keys.py`). Left there, the next suite of the
  same display starts with a pointer over its sheet: a picture row of
  `test_walks_leave_window_1916` (row `C`) was red behind this suite and green behind any
  other. The suite's last step on a display takes the pointer to the screen's corner, and
  row `C2394-Z1` reads what window lies under the pointer then (`winfo containing`): none
  of this xschem. Events given by `xschem callback` move nothing on the server and owe
  nothing.
- **A child xschem whose standard error a row reads is started with `--pipe`**, its input
  from `/dev/null`: without `--pipe` the program sends its own standard output and error to
  `/dev/null` (`main.c`), and the row reads an empty file whatever the program wrote. And
  `::has_x` does not exist in a session with no display: ask `[info exists ::has_x]` first.
- **A typed move with a turn is given its `-anchor`.** `xschem move_objects dx dy rot flip
  <words>` with no `-anchor x y` turns about the point the last press or pointer motion left,
  so the same line lands a device at another place in another start (a probe of this issue
  read two trees apart for that alone). A turn in hand logs the anchor; a row and a probe
  give it, the device's own place.
- **Two saves of one sheet are the same bytes only if the nets were named before both.**
  Naming the nets writes each wire's net into the wire, so a save of a sheet just loaded and
  a save after a refused move differ though nothing moved. A row that compares a sheet's
  bytes reads the nets (`xschem rebuild_connectivity`, `xschem instance_net`) before each
  save.
- **The status line's short form of a sentence is written only where the Command window
  is** (`xschem::short_say`): a suite started with `--nolog` has none, and
  `xschem get statusmsg` then holds what the selection wrote. A row that reads the short form
  asks `winfo exists .ciw.l.t` and prints `skip:` otherwise (it runs with `--logdir`), and
  reads the line when the move returns, before the next `xschem unselect_all`
  (row `C2394-B2s`).
- **Rows made only where a measured condition holds are counted by a row.** Group O of this
  suite makes a row for each turned step whose last resort keeps the nets and leaves the
  others to the older refusals; a last row holds how many of each there are, so a row cannot
  go away unseen.

## 2. Text scans, names and Tcl parse traps

- **An `expr` ternary hands a text that reads as a number back as that number.**
  `set v [expr {$c ? $a : $b}]` with `50e-6` in `$a` stores `5e-5`, with `010` stores
  `8`, and with `nan` raises "domain error" and stops the suite (issue 1927: the first
  wrote a typed range back in another spelling, the last stopped a row that counted
  refused spellings with `lmap ... {expr {... ? $v : [continue]}}`). Where the text
  matters, use `if`; in an `lmap` body use `if {...} { continue } ; set v`.
  A window's id is one of those texts: `[expr {$there ? [winfo id $w] : {gone}}]` hands
  `0x1a00023` back in decimal, and an `eq` with the id read before is false for the same
  window (issue 2267's suite, row D6, red once on the cured code for that reason alone).
  Issue 1930 met it three more times in one afternoon: a spelling helper that built
  `1.5e3` with `[expr {$frac eq {} ? {} : ".$frac"}]` got `10.5e3` (the `.5` came back as
  `0.5`), a row that formatted a number inside a ternary compared `1e-5` against `1e-05`,
  and a probe's own printout showed `500000.0` for a stored `500e3`.
- **Ten to a power and the logarithm of that are not inverse to the last bit.** A row
  that says "the value a field shows reads back as the same stored power" passes on the
  numbers a fixture happens to give and fails on about one eight-figure power in fifteen
  (0.16695416 is one: no decimal text of its value gives that power again). Assert what
  the product guarantees instead (the untouched end keeps its TEXT: row LX5b of
  `test_wave_axes_dialog_1927`), and compare a shown value with a tolerance.
- **Never put a comment between two `switch` patterns.** The trailing argument is parsed
  as a list, so the comment's words become pattern/body pairs: an even word count is a
  silent no-op, an odd one raises "extra switch pattern with no body" out of every arm.
  `info complete` answers 1 either way. On the display arm the odd case can show as a
  `TIMEOUT` with zero `FAIL:` lines, so diagnose on the counted arm. Put prose above the
  proc, and confirm behaviourally with an arm sweep **derived from the proc's own switch
  argument**, never a hand-kept list of kinds.
- **A `calc::*_msg` builder is a `switch` whose arms are `pattern { return …` on one
  physical line, taking three arguments `{kind a b}`.** Bands `MT20/B`
  (`test_calc_measure`) and `S28/8` (`test_calc_skeleton`) derive builders and arms that
  way; an `if` ladder, bodies on following lines, or a different arity fails the sweep for
  every builder in the file.
- **Inside a `"`-quoted check name, `[i]` is command substitution and a nested `"` ends
  the string** while the braces still balance. Quote messages with single quotes. `expr
  {… ? absent : PRESENT}` raises `invalid bareword`.
- **Pin a signature with `info args` and its defaults with `info default`**, not with a
  text scan: every evasion found (a comment copy, an unqualified callee, a backslash
  continuation) defeated a text leg and none defeated the interpreter's own parse. A scan
  over call sites is still useful; declare its blind spellings.
- **A whole-file text scan counts every occurrence, including prose about the predicate**
  (issue 1646). Strip comments first (`wvproc_body`), and for the stripper's non-vacuity
  leg run it on a shipped sibling that does carry a comment.
- **A tip-of-the-day proof names the command it is about, and a row that scans all of
  `src/` for that name then counts the proof's lines.** Row `PR4` of
  `test_ase_plot_difference_1727` ("no door outside the profile runs it") went red on both
  arms when the question for Alt-Shift-D was added, and `test_startup_quiz` alone was run
  for that commit, so the full regression was red until the next one. After adding a
  question, run the suite of the feature it is about as well. A scan for doors passes over
  a proof clause by its shape and still shows any other line of the bank.
- **A comment inside a braced `group` body is still brace-counted.** One `{` in the prose
  with no `}` gives `missing close-brace: possible unbalanced brace in comment`, the suite
  prints no row at all and `run_suites.sh` says `NORESULT (exit 0)`. Spell the brace in
  words.
- **A row's name states its method, not its coverage**, and cross-references to rows are
  checked, not trusted (row `X1` of `test_snprintf_fmt_1608.tcl` derives the real row set
  from the suite's own `check` calls).
- **A probe that lifts a proc must discover everything the proc needs**, and puts the
  failure's cause in the check's name, so a break prints `invalid command name "…"` rather
  than a sentinel.
- **Each suite's `check` has its own signature**: the Calculator suites take `{name got
  want}`, `test_lib_dialog_wayout_0999` takes `{name ok {detail {}}}`.
- House helpers in the Calculator suites: `pcall` takes separate arguments (`pcall mt_load
  ac`, not a braced list); `near` answers the word `ok`, not a boolean; arithmetic on an
  accessor's output is counted by ratchet row `MT29/D`, so use a sentinel-safe proc.
- **A newline inside the brackets of a quiz proof ends the command** (issue 1738): the
  proof is handed to `expr`, and `[P_order file {a}` continued on the next line with
  `{b}]` is `P_order` with two arguments, so the proof RAISES and row A15 reads it as
  false. Keep each `[...]` call of a proof on one line. Evaluate a failing proof clause
  by clause with `catch`: the row's name prints only the proof's first line under `grep`.
- **`string is integer` refuses `clock milliseconds`** (issue 1738, met in a cut that was
  not shipped): the value is wider than 32 bits, so a guard written that way is always
  false and whatever it guards silently never happens. Use `string is wideinteger`, and
  give the row a value the clock really produces, not `1000`.

- **A brace written out in a double-quoted regexp counts against the proc body it stands
  in.** In `"foreach\\s+\\{..."` the two backslashes are one escaped backslash and the brace
  after them is a real one to the parser that looks for the end of the body: a pattern
  with one opening and two closing braces ends the proc early. Keep them paired, or spell
  them `\x7b` and `\x7d` (`t9_byword` of `test_results_select`, issue 1919).
- **A detector that was narrowed to drop a false positive is run beside the old one on a
  table of shapes.** Arm (e) of `t9_byword` stopped taking a list-wrapped capture for the
  blob and with that stopped seeing the same by-word read one name away (`set txt [lindex
  $v 0]`, `lassign $v blob ...`, a two-variable `foreach`, an index past the list's end).
  The suite was green; a probe that ran both detectors over a table of shapes showed
  the silent ones (row `SEL477`). When a cure makes a detector say less, list what the old one
  said on shapes one step from the fixture, and decide each.
- **A command substitution cannot wrap inside its brackets.** In `expr {[P_order file {a}` /
  newline / `{b}] && ...}` the newline ends the command, `P_order` is called with two
  arguments, and the proof is simply false: the suite says "its proof holds" failed and
  nothing about a wrong argument count (a quiz proof, 2026-11-24). Wrap between the `&&`
  terms, never inside `[...]`.

- **`expr` hands a signed number back without its sign.** `[expr {$v > 0 ? "+$v" : "$v"}]`
  answers `40` for 40: the string `+40` looks like a number, and `expr` returns the number.
  A token whose sign is part of its grammar (`4+40` on a graph's colour list) is built
  outside `expr`: `if {$v > 0} { return "+$v" }` (issue 1780, caught by row `OP1`).

- **A new parameter with the name of a local of the proc is overwritten by it, silently.**
  `wviewer::hold_manual` has a local `all` (every strip of the window). A new last
  argument `all` was accepted, defaulted, and then replaced by the strip list on the
  proc's fourth line; the first test of it said `expected boolean value but got "{traces
  ..."` from a background error, far from the cause. Before adding a parameter, search the
  body for `set <name>` and `foreach <name>` (issue 1780: the argument is `every`).
- **In `ase::ui`, a bare `open` or `close` is the session window's proc, not the channel
  command** (issue 1909). `set fd [open $f r]` inside `ase::ui::var_find_netlist` called
  `ase::ui::open` and answered `wrong # args: should be "open key lib cell view"`; a bare
  `close $fd` would have run `ase::ui::close` with the channel as the session key. Write
  `::open`, `::read`, `::close` there. Before using a Tcl built-in inside a namespace,
  `/usr/bin/grep "^proc <namespace>::<word> "` for it.
- **Without a display `xschem get drawcount` never moves**, so a row "nothing was drawn"
  cannot fail on that arm (issue 1909: with a `zoom_full(1, ...)` put into the walk on
  purpose the row stayed green under `--nogui` and went red on the display arm). Run it
  on the display arm only, with a `skip:` line on the other.
- **Two `xschem zoom_full` in a row do not land on the same digits**: the text boxes of
  the instances are measured at the zoom in force (the note in `hier_psprint()`). A row
  "the sheet is shown whole" compares within a few percent, against a control zoom that
  is far off, never with `eq` against an earlier `zoom_full` (issue 1909).
- **A row "X is as it was" needs X away from its resting value first** (issue 1909). The
  rows for the Netlist button passed while every Find turned a green button grey: the
  fixture had never run a netlist, so the button was grey before and after. Put the thing
  in the state a user would have it in (run the user's own netlist, select a wire and a
  pin beside the instance, raise a highlight) and assert THAT in a fixture row, then
  compare.
- **A row that reads the action log needs a run that has one.** `run_suites.sh` passes
  `--nolog`, where `xschem get actionlog_filename` is empty and `xschem log_action
  -emitted` never moves; `run_suites.sh --logdir <suite>` and the regression's display arm
  open one. Read the file's new lines, and print a `skip:` line naming `--logdir` when
  there is no file. A spy on a Tcl logging proc sees only the lines Tcl wrote, never what
  the engine logged on the way (a load, a descend), so it cannot show that those are held.
- **A stand-in for `ciw_echo` must answer nothing, and a row that counts the Command
  window's lines must hold with the action log on.** The engine mirrors every logged
  action through `ciw_echo` (`log_action_echo`, `util.c`) and the answer of that call is
  left as the answer of the command being logged. A wrapper that ends in `catch {...}`
  answers `0`: `xschem save` then answers `0` and `menu_action_logged` echoes it. T1's
  display lane runs with the log on, `run_suites.sh` passes `--nolog`, so such a row is
  green alone and red in the gate (row V8 of `test_edited_sheets_say_it_1950`, issue 1950).
  End the wrapper with `return`, and leave the mirrored command out of the count.
- **A hierarchy walk that must keep the Redo history reads the sheet back with
  `pop_undo(2, 0)` and puts the three undo pointers back by hand** (`hier_instances()`,
  issue 1909). `pop_undo(4, 0)` leaves `head_undo_ptr` at the pointer, and the memory
  engine's also pushes the walk's last sheet into the first redo slot. Rows for it read
  the SHEET after each redo, for one and for two undone edits; the pointers alone prove
  nothing.
- **A row can count the mentions of a word in a proc's body** (row GX7 of
  `test_wave_grid`: `skip_ranges` in `wviewer::capture_live_graph_state`). A note added to
  such a proc must not name the word: key the new code on what the guarded loop did (the
  ends it filled), not on the switch. Before adding a line to a proc, grep the suites for
  the proc's name with `wvproc_body` and `P_body` (issue 1945).
- **A step of the viewer's undo history is told by a mark it carries, never by its value**
  (issue 1945, `wviewer::replace_step_mark`). An edit of an axis made later holds the same
  strips as the step before it; matched by value, the user's own edit is taken for the
  run's step.
- **A quiz statement whose answer is false is `kind myth`**, not `shipped` (the bank's
  header); `test_startup_quiz` leaves the entry out and goes red.
- **A row must live through a proc that is not there**: `dict get` on the `ERR:` text a
  `pcall` hands back stops the whole suite, and the rows after it are then never seen red on
  the older code (issue 1945, row LT1 at first: the display rows did not run on the first
  pass's Tcl). Read a key through a helper that hands the text back when it is no dict.
- **A fixture's data decides what a row about an axis kind can say** (issue 1945, the mark
  of a Log X the user set): the viewer asks the analysis in view for the plot's own kind,
  and the fixture's result is a DC sweep, so "a Bode plot" made by writing `logx 1` into
  the model is not one. Rows about an AC plot go through a real AC result (rows TA of
  `test_wave_empty_strip_and_undo_1945`); the fixture rows state the mirror case.
- **A row that states strips whole breaks on every new key of a strip** (LG6 of
  `test_wave_axes_dialog_1927`, the mark `xkindby` of issue 1945). Before adding a key to
  the strip model, run the suites that compare `[lay]` or the writer's argument whole.
- **A tip-of-the-day proof can quote a whole line of C** (`[P_has src/save.c {if(write_backup_leaving()) return 1;}]`,
  two questions of issues 1952 and 1956). A condition added inside that line reddens row A15
  of `test_startup_quiz` for questions nobody touched (issue 2075). Before changing a line,
  grep the bank for its text; where the questions are still right, shape the change so that
  the quoted line stays (`if(new case) { } else if(write_backup_leaving()) return 1;`).
- **A tip-of-the-day proof cannot find a C sentence that is cut across two source lines.**
  `P_has` looks for the literal in the file's text as it stands, and a message written as
  `"... no tab or window of "` on one line and `"that name is open here ..."` on the next
  is not there whole. Row A15 of `test_startup_quiz` goes red for the new question (issue
  2232). Quote a piece that sits on one physical line, and run the fence after the LAST
  edit of the bank or of the quoted source.
- **A fence that counts a spelling does not count the thing.** Row S6 of
  `test_selflog_grep_guard` counted lines matching `log_action "xschem new_schematic switch`
  and wanted one: a writer that handed the line over as a variable or a list was not
  counted, so the row stayed green while three procs wrote that line (issue 2232). It now
  names the procs whose body holds a writer of the log and the two words on one line, and
  fails for any other. Before adding a writer of a log line, grep the fences for the
  line's text and read what the row is for; when a row counts, ask what it cannot see.
- **A typed line's command under way is what `info frame` says, not what the text says.**
  The frame that the Command window's `uplevel #0` makes reports the top-level command
  under way; inside `if`, `catch` or a substitution it reports the INNER command (the body
  is compiled in line), and for a proc, `eval`, `source` or a variable it reports the
  outer one. A rule that reads the typed text alone cannot tell `p ; xschem load` (the
  door inside `p` stopped) from the door itself (issue 2232, `door_typed_first`).
- **`ciw_type` of the same line twice in a row answers `typed-and-run-by-its-proc`, not
  `typed`.** The Command window's history does not repeat its last line (`ciw_exec`), and
  the fixture (`new_tab_doors_fixture_2109.tcl`) takes a history that did not grow for a
  Return that ran nothing. The line ran once all the same. A row that types one door in a
  loop tests `[string match typed* $how]`, never `$how eq {typed}` (issue 2192's rows
  `R2232-A*`: the first of three in a row answered `typed`, the other two did not).
- **A guard row that expects "the log given again ends as the session did" is measured
  before it is written down.** At the two doors above a block, `No` about the bench had
  never been given again: the open left the bench's autosave file, the clear asked `save
  file?`. A first guess of "as the session" was red on the code as it stood; the rows pin
  what was measured and name it a Limit (rows `R2232-A3`, `A6`, `A9`, `A12`).
- **A second xschem "started in another folder" needs `$PWD`, not only the working
  directory.** xschem names a sheet never saved after `$PWD` of its start. Tcl's `cd` before
  `exec` changes the folder and leaves `env(PWD)` as it was, so the child named its sheet
  after the parent's folder and the row passed on the code it was written to fail (seen
  under a mutation build; row `R2232-L2`, `child_xschem`). Set both, and put both back.
- **With no display a row that stands in for a box measures the stand-in.** Under `--nogui`
  the close's question finds no `tk_messageBox`: the close does not happen and nothing is
  logged. A fixture that defines one answering OK makes "a question answered" in a session
  that has no display. Say in the row which of the two it runs (row `R2232-U6`).
- **Before a session's log is given to a second xschem, put the files back.** A helper that
  does it (`given_again`) hides the step; a direct `fresh_replay` after a session whose
  save wrote a file starts the second xschem on that file, and "nothing was written" then
  reads red for the test's reason (`settle`, row `R2232-L1`).
- **`expr` reads a formatted figure back as a number.** `[expr {$ok ? [format %.2f $v] : $v}]` answers
  `-135.0` for `-135.00`: the branch's text looks like a number, so `expr` returns the number and the
  format is gone. A row that compares a figure as text formats it OUTSIDE `expr` (`if`, or a small proc:
  `cd_fmt` of `tests/headless/test_ac_real_difference_2043.tcl`). Seen as a red on a row whose figure
  was right (issue 2043).
- **A `foreach` in a `group` body runs at global level: its loop variables ARE globals.** A
  loop `foreach {row name answers script} {...}` in a group of
  `test_save_asks_after_another_tabs_save_2096` shared the name `answers` with the list the
  suite's stand-in for `ask_save` takes its answers from (`::answers`): the helper that
  presses the door emptied it, and the next line of the loop body read an empty `$answers`
  (the expected kinds came out wrong for every door with two questions, and the "corner"
  row gave no answer at all). Name loop variables of a group so that they cannot be a
  helper's global (`ans`), or put the loop in a proc.
- **A pin on the END of a call reddens when the call gains an argument.** Row `P2067-1 the plot hands
  the line the analysis it reads` pinned `[dict get $look2023 iq] $sim_t]`, closing bracket included;
  issue 2147 handed the same call one more word after `$sim_t` and the row went red though its claim
  still held. Pin the words that carry the claim, not the bracket after them; and before adding an
  argument to a call, grep `tests/` and the quiz bank for the call's last words.
- **A row that is red on the older code for `wrong # args` or `invalid command name` proves only
  that a door was not there, not what the older code did.** Row `T2147-C1 PURE (R6)` was written
  up as "green before the round too" from reading; run on that code it was red for the count of
  arguments of `ase::ui::plot_unknown_words`. Say which kind of red a row had; where the claim
  is "it answered X and now answers Y", drive the bench (a save, a select, a plot) and read X
  in the red run's output (group `T2147-SD`: `{noise saved noise}` against `{dc saved dc}`).
- **A row that looks for a call in `info body` also finds a comment that names the proc.** Row
  `H2279-A6` (issue 2279) lists the procs of the viewer that ask `wviewer::emptied_fit_y`; its first
  cut listed `wviewer::delete_items` too, whose body only names that proc in a comment. Take the
  comment lines out of a body before searching it (`hf_nocomment` in that suite; `hu_code` does the
  same for a file's text), or the row follows the wording of comments. A pass that words comments
  anew is searched first, each changed comment line against every test file's text: row `W2236-6` held two
  statements of a proc together with the comment between them, and went red in a whole run (2026-12-22;
  `ws_body_code` reads the statements alone).
- **A row for `u` after a plot needs a plot that takes a step.** The command `wviewer::add_trace`
  takes no step of `u`; a row that plots with it and presses `u` takes back the edit BEFORE the plot
  (row `H2279-M10` first read a move taken back as a fault). A Direct Plot (`ase::ui::dp_finish`) and a
  run's plot take one (`wviewer::plot_undo_open`): use those for "one key further on".
- **A regexp with a non-greedy group over the whole of `src/xschem.tcl` may not come back.** A
  row of `test_selflog_grep_guard` cut one proc's text out of the file with
  `regexp {\nproc <name> \{[^\n]*\n(.*?)\n\}\n}`: the suite, which takes seconds, did not come
  back and ended at the runner's timeout (issue 2372). Cut the text with `string first` (the
  proc's first line, then the first closing brace at a line's start after it) and count in
  that piece.

## 3. Tk and event traps

- **`winfo` and `font` do not exist under `--nogui`**: test `info commands winfo` before
  `winfo exists`, or the guard itself raises (row `CF5` of `test_calc_measure`).
  `toplevel`, `bind` and `event generate` are absent too.
- **A Tk button runs its `-command` on release, and only after `<Enter>`**: the working
  gesture is Enter → press → release with explicit `-x`/`-y`, then `<Leave>` to cancel the
  tooltip timer. `invoke` tests `-command`, not the binding.
- **`event generate .calc.buf <KeyPress>` hangs on the display arm** (`focus -force` does
  not help). For an undo-separator claim `.calc.buf insert` is the stronger drive anyway
  (row `CB2`: `insert` leaves the edit unseparated); follow it with `mark set insert
  end-1c`.
- **An event's `-x`/`-y` are screen pixels; a canvas pick works in schematic units.**
  `X_TO_SCREEN` in `src/xschem.h`: pixel = (schematic + origin) / zoom, from `xschem get
  xorigin|yorigin|zoom`. Round-trip through `xschem get mousex|mousey` instead of trusting
  the arithmetic.
- **`callback()` writes `xctx->mousex/mousey` for every event, and the design canvas's own
  `<Configure>` (a re-layout or resize) overwrites the pair** (issue 1659). The three
  click modes (`ase::ui::sod_down_script` and, in the difference flavour,
  `ase::ui::sod_press_script`; `calc::_pick_seize`; `rdw::_pick_seize`) run
  `xschem callback %W 6 %x %y 0 0 0 %s` ahead of their click; any other reader after a
  re-layout with no motion sees a stale pair.
- **A Select On Design or Direct Plot click is taken at the RELEASE, at the point of its
  press** (issue 1902: `ase::ui::sod_up`; the press cannot know whether it starts a
  rectangle). A row that generates only the press, or reads the queue between the press
  and the release, reads nothing. And the second click of a double click is not taken at
  all (issue 1903), so two generated clicks with no `-time` between them are ONE pick:
  give each press a `-time` two seconds later than the last (`ev_press` in
  `test_sod_rect_1902`).
- **Entering Direct Plot or an Outputs flavour of Select On Design CLEARS THE SHEET, and
  the mode's end may put the old highlights back** (issue 1906: `ase::ui::sod_hi_take`,
  `ase::ui::sod_hi_restore`). A row that highlights a net, enters the mode and reads the
  net's colour reads nothing; a row that reads a colour after the mode ended reads what
  stood BEFORE the mode whenever an Outputs flavour ended, or Direct Plot ended with an
  empty queue or a plot that answered 0. A stand-in for `ase::ui::dp_finish` is a plot
  unless it answers exactly `0`. Set the highlights up before the entry and read them
  after the end; read the mode's own colours in between.
- **In an Outputs flavour the timer repaints what `xschem unhilight_all` took** within a
  tick, and brings a sheet in line with the session's rows each time it comes up
  (`ase::ui::sod_hi_saved`). A row that clears the sheet and then lets the event loop run
  reads the colours back. Read straight after the clear, with no `update` in between, or
  expect them.
- **`xschem hilight_snapshot` has a record for every window of the current window's
  design**, so two values taken with a different set of windows open are not equal as
  strings although the current window's record is the same. Compare
  `dict get $snap <window>` records (row `H4` of `test_sod_colours_1906`).
- **A red that follows the ORDER of one `run_suites.sh` call is not your change until the
  same order is red without it.** `test_selection_dim_1769` fails thirteen rows from its
  fixture row on (the wires read back in the selection colour) when it runs as the last
  of the forty-odd suites that touch the pick mode, on the unchanged tree as well; alone,
  and in T1, it passes. The suites of one call share one throwaway HOME. Run the suspect
  alone, and run the same list on the tree before the change.
- **A motion handed to `xschem callback` with a button in its state is the editor's
  drag**: it starts the editor's own selection rectangle. A mode that draws something of
  its own while the button is down takes the button bits out first
  (`$state & ~0x1f00`, `ase::ui::sod_drag`).
- **In a click helper, know what the `update` after the motion does.** With `-when now`
  the event is delivered synchronously and that `update` only exposes the pair to a
  `<Configure>`: move it in front of the motion (`kx_click`). Without `-when now` that
  `update` is what delivers the motion: keep it and drain in front (`pg_click`, which also
  reads the pair back; row `PGC`).
- **`alert_` is not re-entrant** (a fixed `.alert` toplevel, `tkwait`, no grab): a second
  caller raises out of a menu command. For a notice use `catch { ::xschem::notify {…} }`.
  A suite renames `alert_` to a recorder to stop a hang; keep that rename when moving a
  spy to the notice channel.
- **A window mapped, re-mapped or raised under the real pointer gets an Enter from the
  server, and the engine answers an Enter that switches the context with `focus
  <canvas>`.** A row that asks where an OPEN leaves the keyboard focus must park the
  pointer off every window first (`ptr_park` in `test_wave_viewer`), or assert the window
  under the pointer with the answer: the first `G1f` and `KM18` of overnight item 03b asked
  for the focus on the plot canvas and read green on a product that left it on the toplevel
  until they did.
- **A plain `focus <w>` moves the keyboard whenever this application holds it**, between
  toplevels too; only when another application has it does Tk just note `<w>` for later.
  So "plain, never `-force`" does not make a focus call harmless: an open that focused the
  viewer's plot took the next keys typed over the schematic. Ask what the keys typed next
  DO, with the pointer where a user leaves it (row `KM18`), not only where the focus is.
  To see which calls a proc makes, rename `::focus` to a recorder around it; the engine's
  own `focus -force <canvas>` for a new window is in that list too, so filter by target.
- **A viewer shortcut that runs leaves the viewer's context current.** A control that
  follows it and warps the pointer to where it already is gets no Enter and reads the
  wrong context: take the pointer off every window and back first (`ptr_park`, `ptr_back`).
- **`tk::MenuUnpost {}` does not take down a menu posted from a menubar** (F10, an
  Alt-letter): hand it the posted menu, which is the window that has the focus then, and
  release the grab. A menu left up answers `winfo containing` for every later row.
- **`event generate <w> <Motion> -warp 1` moves the real pointer**, and the server sends
  the crossing events itself. `winfo containing` answers `{}` over a window-manager frame
  and over another application: raise the window before warping into it, and assert the
  window under the pointer instead of assuming it.
- **Tk hands a generated key to the window that has the focus, whichever window it is
  generated on.** To send a key "to" a canvas, give it the focus and confirm with `focus
  -displayof`. Code that must act for a window without the focus has to choose the binding
  itself (`wviewer::tag_key_seq`), and its fence is parity with real delivery on the live
  tag (row `KM19`). Tk's choice among bindings is not transitive: of two sequences that
  ask for different modifiers the later bound wins, so three of them can answer by order.
- **A key that opens a modal on a product that still mis-routes it must not be sent
  there.** Ask first, with a key nobody has a use for (the left Shift key), whether the
  product routes a key the way the row needs, and report `not-sent` (rows `KM16`, `KM19`).
  An error raised inside a binding is a background error, and Tk's dialog for it blocks
  the suite: record it for the leg with `interp bgerror {} <recorder>`.
- **A status-bar prompt longer than the bar has room for is never on screen in a window
  whose size nobody set.** The label's request grows the bar, the window grows, the design
  canvas gets a `<Configure>`, the engine blanks `.statusbar.10` on that event, and the
  prompt timer starts the round again. A row that reads the slot once after a click can
  read the sentence in the instant between two rounds: poll for it, then let the event
  loop turn several times and read it again (`prompt_is` in
  `test_ase_plot_difference_1727`). `wm geometry . WxH` pins the window and hides the loop,
  so drive at least one long prompt before the suite sets a geometry.
- **A prompt compared with the mode's record says nothing about the slot.** The record
  holds the whole sentence in any window; the slot is cut to its room, and the room
  depends on the red field beside it (`.statusbar.12`), which the notice channel fills
  whenever the CIW is not mapped. Under `--logdir` the CIW is mapped and that field stays
  empty, so a sentence that is cut for a user with the CIW closed reads almost whole in
  the suite. Put the short form there the way the channel does
  (`xschem::notify_statusbar [xschem::notify_short {} <notice>]`), give the prompt timer
  a few turns, and assert the words the user must see on the widget's own text, in a
  window whose size was put back to unset with `wm geometry . {}` (`slot_tight`, band GQ
  of `test_ase_plot_difference_1727`).
- **After a plot the current context is the viewer's.** A command on the design canvas
  that asks which schematic is current (`ase::session_for_current`) then reads the
  viewer's untitled sheet. A pointer coming back onto the schematic switches it; a suite
  has to do that itself (`xschem new_schematic switch .drw`) before the next generated
  key, and should read the path back.
- **`update idletasks` runs no timers**, so the suite watchdog cannot fire inside a loop
  of it.
- **A generated key with a capital keysym and no Shift in `-state` ran the small
  letter's binding** (measured 2026-11-24 on the viewer canvas): `event generate $w
  <KeyPress> -keysym U` ran the viewer's undo, which is bound to `u`, and with `-state 1`
  it ran the redo, bound to `U`. Pass the Shift state with a capital keysym, and have a
  row that presses a shifted key read something only that key changes (row `RU2` of
  `test_wave_expr_reattach_1734` reads which side of the history a step moved to).
- **A synthetic double click with a second press (`4, 5, 4, -3, 5`) on a free device PIN
  poisons every later row** under `persistent_command`: the abort drops the armed
  wire-draw but the wire command stays remembered, and the next press anywhere starts a
  wire. Tk hands a real double click over as `4, 5, -3, 5`, which leaves nothing behind
  (row `G16c` of `test_dblclick_connected_grow`); keep a second-press stream off pins
  (row `G14c`).
- **Calculator sash geometry**: the window's minimum grows with its font, so the sashes
  are re-derived on every font step; enforce the last pane with a backward cap; take the
  inter-pane gap and the sash-coordinate lead from the live widget (`calc::sash_metrics`),
  never from `-sashwidth` or from extent minus pane extents.
- **A generated drag cannot see a pane hidden under the window that manages it.**
  `event generate` addresses the paned window by name, so the drag rows of
  `test_ase_pane_dividers_1737` stay green with the two `lower` calls of
  `ase::ui::pane_layout` taken out, while on a screen the panes are not seen at all. A
  pane that is managed by a window it is not a child of needs a row on the stacking
  order (`winfo children` lists it lowest first; band `PD0`).
- **A mapped classic paned window stops listening to what its panes ask for.** That is
  what keeps a repaint from moving a divider, and it is also what broke a window that
  used to grow with a live font-size change (issue 1737). No row existed for it; a probe
  that printed the window's and the panes' sizes at the base and with the change, side
  by side, through the same steps, showed it. Before replacing a geometry manager, run
  such a pair for every door that changes what the content asks for.
- **A widget the packer finds no room for is unmapped, and keeps the place it had.**
  `winfo y` and `winfo height` of it read as if it were still on screen. A row about
  what a short window still shows asks `winfo ismapped` first (`w_foot_in` of
  `test_startup_quiz`; its first form passed row `D51` with the buttons gone).
- **Tk makes a toplevel follow its widgets only until the toplevel gets a size from
  outside** (`wm geometry` with a size, a drag of the border, a window manager's own
  size). After that, taller content is cut. A row about a window growing with its
  content runs after such a size (row `D49`), or it tests Tk and passes on a product
  that does nothing.
- **openbox moves a window that grows by Tk's own following back onto the screen, and
  leaves one alone whose size was set with `wm geometry`.** A keep-on-screen row can be
  green for the window manager's reason (row `D54` on the window as it was before issue
  1739). Take the product's own move out and see the row go red.
- **`font actual` reports the size of a font created in pixels (`-size -12`) in
  points.** Code that branches on a size below zero is not reached through it (row
  `D59`).
- **Never `font configure` a `Tk*Font`**: it resizes every other dialog (row `CF18`; row
  `FZ5` of `test_rdw_window_1245`).
- **A binding that destroys its own widget needs a `break`.** Tk runs the class binding
  for the same event afterwards, on a window that is gone, and that raises "bad window
  path name" as a background error, whose dialog blocks. The first double click of
  `test_ase_save_browse_1763` hung on it, with a user's screen the next place it would
  have shown (the browser's `<Double-ButtonRelease-1>`, issue 1763). A suite that presses
  such a gesture records background errors (`interp bgerror {} <recorder>`) and asks for
  none (row `SB3`), so the next one is a red row and not a stall.
- **Two generated presses with no `-time` are a double click.** Tk tells a double click by
  the events' time stamps, and `event generate` gives every event the same one. The second
  `<ButtonPress-3>` of a suite then runs the canvas's `<Double-Button-3>` line (`xschem
  callback %W -3 ...`) and never the press: rows silently test nothing. Give each press a
  `-time` a second later than the last (`press` in `test_selection_dim_1769`), and a
  smaller step when a double click is what is wanted (row `H9`). A real second press
  arrives the same way: Tk hands a double click over as press, release, the double,
  release.
- **The same on an EMPTY sheet, and the suite stands with nothing shown.** Two generated
  clicks on one point of a sheet with nothing under them: the suite of issue 2400 stood at
  the `update` after the second press until its deadman (what waited there was not looked
  at). `run_suites.sh` reports such a stall as `TIMEOUT` and prints none of the suite's
  rows; to find the place, start the suite once directly with a short
  `XSCHEM_SUITE_WATCHDOG_MS`: the deadman names the last line printed. A point of its own
  for every click cures it as a later `-time` does (`into` in
  `test_load_notice_keeps_its_window_2400`).
- **A row that is relative to what it finds takes its "before" from before the fault's own
  step.** Row `P1b` of that suite (the next wire and save write what they should) read the
  window's wires AFTER the step that could wipe it, and was green on the wiped window: one
  wire more than nothing. It reads the count taken before the notice now.
- **A Tk sequence matches a key that carries MORE modifiers than it names.** `<Alt-Key-D>`
  takes Ctrl-Alt-Shift-D, and `<Control-Shift-Key-D>` takes it too. A new chord with three
  modifiers is checked against every two-modifier line on the same letter, on the canvas
  and on every bind tag a window of the session carries (`WaveViewer`), and gets a closer
  match beside each (issue 1769; rows `C1`, `C2`, `W1`).
- **The canvas's `<Enter>` line hands its event over with a state of 0** (`xschem callback
  %W %T %x %y 0 0 0 0`), whatever button or key is held. C code that reads the state of an
  EnterNotify reads nothing. `<Leave>` and `<Motion>` pass `%s`.
- **A write made inside a variable trace is not seen by the other traces.** A trace that
  put `selection_dim` right (true to 1) left the menu's check entry showing the old word:
  Tk's own trace of the variable keeps the tick and did not run for the nested write. Do
  the write when the event loop is idle (`selection_dim_written`, row `M4`).
- **Whether a new toplevel gets the keyboard is the window manager's choice.** A small
  window that calls no `focus` still has the keyboard under openbox the moment it maps. A
  row "the window does not take the keyboard" is a row about the window manager and was
  red on a correct product. Test what the product owns: a key typed on that window does
  the right thing (rows `OV25` of `test_wave_overlay_latest_1780`).

- **`event generate <Key-NAME>` for a keysym the display's keymap does not hold sends a
  key with the keysym `??`**, not the one asked for. On the hidden display `Mode_switch`,
  `Multi_key`, `Hyper_L` and `Scroll_Lock` have no keycode, so a row that "typed" them
  tested an unnamed key. Read `%K` back, or type only keysyms the keymap has (`Super_L`,
  `ISO_Level3_Shift`), and test the rest through the pure helper (issue 1780, rows `OP7`
  and `OV29`).
- **A proc named after a widget command hides that command for its whole namespace.**
  `proc opaw::label` made every `label $path ...` inside `namespace opaw` call the proc
  and raise "wrong # args"; the suite caught it at the first window. Name helpers so
  that they cannot be a Tk command (`opaw::field_label`).
- **A command that opens a modal dialog returns at once under `--nogui` and waits for an
  answer on a display.** A row written on the first arm ("the dialog cannot open, which
  is the cancelled case") sits in `tkwait` on the second until the driver's timeout, and
  that reads as "does not finish under load" (`xschem place_text`, `xschem add_image`, a
  `saveas` that cannot write, a `netlist` over a symbol with no schematic; issue 1919).
  Run the command inside `test_dialog_answer` (`scratch.tcl`), which presses the dialog's
  button from the event loop the way a person does, and assert its outcome on both arms
  (`answered` on a display, `nodialog` without one) so that neither passes by the dialog
  not being there. To find which dialog a suite sits in, print the toplevels and their
  labels from an `after` timer.
- **A bound that takes down only the dialogs it was told about is no bound for the dialog
  nobody expected.** `test_dialog_answer` first destroyed, at its bound, the toplevels its
  buttons name; a question raised in another toplevel kept the script waiting and
  `timeout` was never delivered (issue 1919, row `H4` of `test_placement_preview_doors`).
  At the bound it now takes down every viewable toplevel that was not there when the call
  began, a window of the editor excepted, and the answer's fourth element names what was
  up (path, title, first words). What cannot be ended from a timer: `interp cancel` in an
  `after` script is eaten by that script and the outer `vwait` goes on (measured, Tcl
  8.6.17), so a wait on a variable that hangs on no window is still the watchdog's.
- **A driver scheduled with `after <n>` races the dialog it drives.** The Open dialog
  creates its file list long before it fills it and enters the event loop in between; on
  a loaded machine the timer is due inside the construction and the driver finds the
  list empty (rows `B14`, `B16` of `test_preview_name_inject_1601`). Wait, with a bound,
  for what a person needs before the click (the list on the screen with the file in it)
  and record by name what was missing when the bound ends. To show such a row red on a
  quiet machine, start the driver at once (`after 0`).
- **An entry of a posted menu that lies under the REAL pointer reads `active`, not
  `normal`**, and `tk_popup` maps the menu where the click was. Synthetic events move no
  pointer, so the real one is wherever the last thing that moved it left it. Park it
  before posting, look again once the menu is up, and count the readings that could not
  be taken with it off every window (row `SWK17` of `test_wave_subwindows`).
- **`focus -force` and one `update` do not give a field the focus on a busy machine**:
  the window manager gives it. Wait for `[focus]` to be the field, with a bound, before
  keys or the wheel (`focus_on` in `test_opa_window`).
- **A row that reads a window after a solve says what answered.** An analyzer whose
  solve is not answered puts the inputs back and starts its simulator again, and the
  window then reads as before the user's choice with nothing left to say why (rows
  `L13`, `L14b` of `test_opa_window`). Assert that the same simulator answered and that
  it has one more solve to its name (row `L13a`). To show it red, set the analyzer's
  limit to 1 ms for that one request.
- **A file that xschem reads at startup must not call `bind` (or any Tk command) outside
  a proc.** xschem started with `--nogui` reads `src/ase_window.tcl` too and has no
  `bind`: startup aborts and every suite of that arm answers `NORESULT (binary never
  reported)`, while the display arm is green (issue 1925, a class binding first written
  at file level). Bind from the proc that builds the window (`ase::ui::fit_wheelbind`),
  and run one suite with `--nogui` after any new Tk code.
- **`winfo x` and `winfo y` of a toplevel are not what `wm geometry` takes back.** Under
  openbox they answered the place of the dialog's own window, the title bar not counted,
  so a position made from them walked the window down by its title bar and right by its
  border at every call. And the place `wm geometry` gives goes stale after a size set
  by a script that openbox answers with a move (row K6 of
  `test_ase_form_buttons_in_view_1925`: 65 off). Take the window's real place (`winfo
  rootx`, `winfo rooty`) less the frame, the frame measured once (`ase::ui::fit_pos`,
  `ase::ui::fit_ext`).
- **A suite cannot change the screen: give the product ONE proc that says how much room
  there is and let the suite answer for it** (`ase::ui::fit_room`, rows A to F of
  `test_ase_form_buttons_in_view_1925`). And stand the dialog away from where openbox
  opened it first: a dialog opened with its lower edge at the screen's is kept on the
  screen by the window manager when it grows, and row A1 was green on the code before
  the change until the row moved the dialog itself.
- **A window that Tk makes follow its form has its new height already when a proc looks
  after `update idletasks`**: "did this call change the height" then reads no, and a
  rule that moves a window only when it grew never moves it. Compare with the height
  taken before the rows moved (`ase::ui::fit_mark`, the `h0` of `ase::ui::fit_height`).
- **A row about a layout that moves rows reads the rows it did NOT mean to move as
  well.** The first cut of issue 1925 handed the last rows of a form to another frame;
  the status sentence was then drawn over the `Enable` box, and every row read the
  buttons and the last field. Row K1 asks, for every analysis type and in both layouts,
  that each control is the window at its own centre (`winfo containing`) and that no
  two boxes overlap. A width that depends on who set the size (row K5) is read as what
  the dialog ASKS for: a suite sizes with `wm geometry`, which holds the width.
- **A suite's bench is not as tall as the user's.** A row at the user's screen size
  (a room of 720) was green on a defect the user's bench shows, because this bench's
  form is about a hundred pixels shorter. Make the room relative to the form (row K3:
  it ends 100 above the dialog's lower edge) and keep the faithful size beside it (K4).
- **A row that is right alone and red inside its suite on one screen size is reading what
  the rows before it left.** Row C6 of `test_ase_form_buttons_in_view_1925` was red on
  1280x720 only: rows C4 and C5 leave Advanced open (it is remembered for the window), the
  form C6 opens on was then taller than the screen, and openbox cut the dialog to the
  screen before the product's first look. Print the product's own calls from inside the
  suite (a `trace add execution` in a wrapper that sources it) before guessing; and run a
  suite that reads places on the short screens too (`AUDIT_SCREEN=1280x720x24`).
- **A scroll made at idle right after a text changed stops short**: the label's own lines
  are known, the frames it pushes are not yet arranged, and the old height of the
  scrolled sheet clamps the offset. `update idletasks` first (`ase::ui::fit_show`).
- **A click helper that ends in `<Leave>` raises on the button that closes its own
  dialog**: OK destroys the dialog in the release, and `event generate` on the dead
  button says `bad window path name`. Test `winfo exists` before the Leave (`t_click` of
  `test_ase_campaign_tick_needs_axis_1928`).
- **A row that empties a form's list and fills it again must set again what the form
  takes off with the last entry, unless the form puts it back.** The Campaign form
  clears its tick when the last axis goes (issue 1928). In the first cut it stayed
  clear, and rows GR13 and GS5 of `test_ase_campaign_gui_1464`, which set the axes to
  nothing and back, found a campaign that was off (GR13's then RAN where the row wanted
  a refusal, and left its column in the index for rows GT2 and GT3b). A red like that in
  an old row is a finding about the product first: the second reader read it as one, and
  the form now ticks the box again when an axis is back.
- **A key that is HELD is not a press followed by its release.** The X server repeats a held
  key as a release and a press WITH ONE TIME STAMP, again and again, carrying the chord's
  modifier bit for as long as the modifier is down; `event generate <KeyPress>` then
  `<KeyRelease>` is a tap and tests nothing about a hold. The box `Ask Save` took the repeat
  of the Ctrl-n that had opened it for its `n` (issue 2035), and every probe that pressed
  the key "twice" with a tap saw only half of it. Measure the stream first with real keys
  (a small XTEST helper: `XTestFakeKeyEvent`, key down with no key up, on the private Xvfb;
  log `%K %t %s` of every press and release), then generate that shape in the suite with
  `-time` and `-state` on each event (`held` in `test_ask_save_key_pressed_afresh_2035`). A
  generated key carries time 0 unless it is given one.
- **A door that gains a step which logs itself loses its own line of the action log.** The
  wrappers that log a menu pick, a key and a typed line write their line only when nothing
  logged itself during the pick (`actionlog_cmd_logged`; `menu_action_logged`). Issue 2032 put
  the Save as form inside the `Yes` of File > `Clear Schematic`; the form's save logged
  `xschem saveas {...}`, the pick's `xschem clear schematic` was dropped, and the log replayed
  ended on the saved cell with the design on it. No row saw it, because no row read the log:
  the suite was green with `--logdir`. A row for a door reads the lines the door wrote (the
  log's file, between two marks) AND replays them with `replay_action_log_run` on the state
  the session started from: the window must end where the session ended.
- **A poll that records what it did must take the record's place when the thing STARTS,
  not when it comes back.** `press_poll` of `test_doors_ask_before_sheet_goes_1994` answers
  the product's boxes from an `after` timer and, between two answers, does what a hand does
  while a box waits (a click on the other tab, which ends in an `update`). It appended the
  click's record at the click's return; on a loaded machine the next poll ran inside that
  `update` and answered the box first, so the answer's record stood before the click's and
  row N1, which reads the click at a fixed place of the list, went red in a full regression
  that ran beside four rehearsal agents (green alone and in the run before). Several copies
  of the suite started at once reproduced it at will; the product's state was right in both
  orders. Anything a timer callback does that runs the event loop (`update`, a `tkwait`, a
  command that asks) can be overtaken by the callback's own next round: reserve the place in
  the list first and fill it in after, or keep the next round out until the first is back.
- **One `wm geometry` is not one `<Configure>` everywhere** (as CLAUDE.md held it until
  2026-12-08): one `wm geometry` gives 3 `<Configure>` events on `:0`, 1 on Xvfb. It was
  that file's example of an Xwayland quirk Xvfb does not show, under "Xvfb is not a
  substitute for `:0`".
- **A poll that presses a button by its text needs a way out of a box it did not expect.**
  A row of `test_typed_load_unreadable_refused_2030` waits for the product's alert and
  presses `OK`. On the build before the cure the product put `save file?` there (`Yes`,
  `Cancel`, `No`): no button matched, the box waited for ever, and the whole suite ended in
  the driver's `TIMEOUT` with no row named (2026-12-08). The poll now counts the rounds in
  which a box is up and no button matches; after three seconds it notes
  `<title>:unexpected`, gives the box up by its corner (the `WM_DELETE_WINDOW` protocol, or
  `destroy`), and the row fails with what came up in place of what it expected.

- **A key generated on the canvas while a dialog holds the keyboard never reaches the
  canvas** (issue 2110, row K2): `event generate .drw <Control-Shift-Key-X>` with the
  keyboard in `.dialog` ran no binding of `.drw`, and the row read "nothing asked" for the
  wrong reason. Give the canvas the keyboard first (`focus -force .drw ; update`), as the
  hand's click does, and pin that the door ran (the sentence it says), not only what it did
  not do.
- **`info frame` sees across the event loop** (issue 2110, `newwin_inside_wait`): from a
  binding or a timer that fires inside another command's `tkwait` or `vwait`, the frames of
  the waiting command are listed after the caller's own (measured in the editor: a probe
  put Shift+B's dialog up, ran a proc from a timer inside that wait and printed
  `info frame <n>` for every level: the timer's own callers came first, then `tkwait window
  .dialog` and the key's `xschem callback` line). A test of "am I inside a wait" is then
  true for a suite's own `vwait` as well: a row that drives a door from a timer says whether
  the window is marked.
- **A line logged inside a wait hides the waiting command's own line** (issue 2110, row
  L3): the session log's "already written" flag is one for the session, so a probe that
  selects with `xschem unselect_all` inside the wait of a menu pick or of a typed line takes
  that command's line out of the log on every tree, and a row that compares the log with
  and without a press inside the wait then compares nothing. Select before the opener, or
  drive a door that needs no selection.
- **A toplevel that is withdrawn and laid out before it is given a place comes up at the
  screen's corner** (issue 2155's suite, its helper `form_at`; Tk 8.6, Xvfb with openbox):
  `toplevel .t ; wm withdraw .t ; pack ... ; update idletasks ; wm geometry .t +200+500 ;
  wm deiconify .t` shows the window at `+0+0`, and a row about where a form comes up then
  reads a place nobody asked for. Give the place before the first `update`, and let the
  product hide the form (`place_inside_screen` withdraws it itself and tells it its place
  again before it shows it); take the form's size from a first copy shown at a harmless place.
- **`tkwait visibility` on a window that is already on the screen never returns** (the join
  J_TABS of the eleventh round, a probe of its own): `toplevel .f ; pack ... ; update ;
  tkwait visibility .f` waits for a change of visibility that has already happened, no row is
  printed after it, and the run ends at its `timeout` (`FATAL: signal 15`). For a stand-in
  window of a row wait with a bound: `for {set k 0} {$k < 40 && ![winfo viewable .f]} {incr
  k} { update ; after 50 }` (row J1 of `test_tab_close_under_quit_form_2105`).
- **A box put up by the pointer is measured with the pointer put where the row needs it.**
  `ask_save` places its box by the pointer, so a row about a box near a screen's edge warps
  the pointer first (`event generate . <Motion> -warp 1 -x .. -y ..`, coordinates of `.`),
  reads `winfo pointerxy .` back, and puts the pointer back afterwards; and a row that must
  hold on a smaller screen than the run's stands in for the product's one proc of the room
  (`screen_room`) for its own length only (rows A2096-B4x, B5q; issue 2155's suite does the
  same).
- **A suite about a fault that takes `puts` away writes its rows with the command
  `scratch.tcl` keeps** (issue 2267). On the code before the cure the Execute TCL dialog's
  second press deleted `puts` for the session; a suite that printed its rows with `puts`
  would have died at the first one, with no verdict and no red row. The suite's own writer
  is `::__wd_real_puts stdout ...`, a row reads `puts` as it stands (`info commands ::puts`,
  `::tcl::puts`, the body of `::puts`), and a helper puts the command back before the next
  row. **Its green banner still goes out through `puts` itself**: row `RB2` of
  `test_registered_banner_1626` reads a registered suite's text for a `puts` of the banner,
  and was red for the suite whose every line went through the kept command. And a result
  pane that is not emptied between two rows counts the row before's sentences: empty it
  where the row types its text (the dialog's own `Clear Results`).
- **A step that makes the product wait cannot be followed by code of the same script: the
  next step is a timer's** (issue 2267's rows of the command port and of a text that waits by
  itself). A line written to the port, a key that starts an evaluation, a click that raises
  a box: each is carried out inside the test's own wait loop, and when it waits (a box, a
  `vwait`) that loop does not come back until the product does. A row that then "waits for
  the box and presses the next key" from the same script stands for ever. Send what must
  happen meanwhile from an `after` handler that first polls, with a bound, for a mark the
  waiting text set itself (`set ::T_in 1 ; vwait ...`), and let the waiting text go as that
  handler's last act. The same shape cured a row that read at a fixed 4200 ms after three
  real keys sent at fixed gaps (K1 of that suite): the first key is sent, the box it raises
  gets the next keys as its steps, and each step waits with a bound for what its key does.
- **A row about how a window comes onto the screen compares with the same window made
  without the code under test, not with numbers** (issue 2269, rows G). Where a box is
  placed depends on the fonts and the window manager; what must hold is that it takes the
  same road as before. The row notes every `<Configure>` and `<Map>` of the box (a binding
  on its class), reads the place and size it had when it was put on the screen (the last
  Configure before the first Map), what followed and where it ended, once with the new proc
  stood in for by one that does nothing and once as it is, and asks for the two to be equal;
  it counts the reference roads that have one Map and a place, so that two empty roads are
  not a pass. `run_suites.sh` cuts a `FAIL:` line short: the values of a red row are read
  from a start through `gated_xschem.sh` with the whole output kept.
- **A window whose size changes after its first `update idletasks`, while it is still off the
  screen, can lose its place under openbox: ask the row WHERE the window stands, not only
  whether it is inside the screen** (issue 2269, rows H). A box that got a field in place of
  its label, with no `wm deiconify` in between, was placed by `place_inside_screen` and came
  up at the upper left corner of the screen: inside the screen, its buttons in view, every
  row green, and nowhere near the pointer. The rehearsal of the look card showed it; the
  suite did not, until its row noted at which side of the room the box stands with the
  pointer by the lower right corner and again by the upper left. The cure in the product is
  to bring the layout up to date once more after the size changed and to tell the window its
  place again (`box_text_scrolls`); the lesson for a row is that "inside the screen" is true
  of the wrong place too.
- **A box is "up" for a key only when it has passed its own wait: `winfo ismapped` says 1
  before that, and a key typed BEFORE the box came is the first thing its wait reads**
  (issue 2267, rows K2, K3, W1, W2). `ask_save` shows its box and waits in `tkwait
  visibility`; a key that was already in the queue when the box was asked is handled inside
  that wait, with the box mapped for Tk. A handler that answers the box then destroys it
  under its wait, and whatever the proc does after the wait is skipped (the window's busy
  count stayed up, and the sheet took no Delete: `xschem get semaphore` reads it). Three
  things for a row: (1) a step that types a key "at the box" waits, with a bound, for what
  the box does AFTER its wait (`grab current` is the box: `box_past`), not for `ismapped`;
  (2) a row about a key typed right behind another FORCES the order: the text works without
  the event loop until the key sender has left a mark (`k_hold`), or the keys are sent by a
  synchronous `exec` while the script holds xschem's loop, so that they all wait in the
  queue; (3) the row ends with the user's next action on the sheet (a device selected, the
  key Delete), which a count left up turns red.
- **A row that reads where the keyboard is after a window came up rests the POINTER first.** A
  sheet's canvas takes the keyboard whenever the pointer comes into it (its `<Enter>` binding
  in `src/xschem.tcl`, `autofocus_mainwindow`, and `callback.c` on an `EnterNotify` that
  switches the window: the product's rule between its canvases), and a window that maps or
  restacks under a pointer at rest sends that event with no hand moving. Seen at the join
  J_VIEW of the eleventh round (row `T2148-J` of `test_noise_other_doors_2148`): the keyboard on
  the session window's Outputs table, the pointer left where the test display starts it, over the
  schematic window; a run's plot; the watch of issue 2121 gave the keyboard back to the table,
  and the sheet took it right after. Warp the pointer into the widget the row types in
  (`event generate $w <Motion> -warp 1 -x .. -y ..`) before the gesture, as a hand that works
  there has it; the rows of `test_run_keyboard_stays_2121` rest it on a free spot the same way.
- **"Above its own window" does not say a box is in view** (issue 2130, row K2130-F1): a
  box tied to a window (`wm transient`) is stacked just above THAT window, under whatever lies
  over it, so `wm stackorder <box> isabove <window>` is true for a box nobody can see. Put a
  second window over the first and read what is on the screen at the box's own buttons
  (`winfo containing` at the centre of `OK`, of `Cancel` and between them).
- **A box placed on the dialog whose button raised it is tried with the pointer in the TOP and
  the BOTTOM row of that button, and with a second click once the box is up** (issue 2130's
  repair pass, `ase::ui::confirm_off_pointer`, rows K2130-P2 and P3), the dialog at the screen's edges too: the box
  is centred on the dialog, so only the edges of the button put the pointer in the row of the
  box's own buttons. The middle of the button proves nothing: the first pass and a reader's
  160 cases there were all clean while a double click on `OK` answered the question.
- **Keys typed "before the editor is idle" are typed with no `update` between them, not even
  `update idletasks`** (the join of issues 2117 and 2125, row F2117-Z10): `update idletasks`
  runs the `after idle` scripts, so a key helper that ends in it lets the work a key left for
  the idle moment (the run key's `ase::ui::run_for_window`) run before the next key, and the
  order a fast hand makes (the key, Ctrl-v, then the work) is never reached. Call `xschem
  callback` for each key in a row and `update` once after the last.
- **A new default on a binding tag is measured against every chord that carries MORE
  modifiers than it names** (issue 2161, `wviewer::install_default_binds`): a Tk sequence
  matches such a key too, and between two sequences of which neither names all the
  modifiers of the other the one bound LATER wins. A default of fewer modifiers is bound
  BEFORE the older chords of its letter, and a row types each of them with real keys and
  compares with the code before (rows N2161-K of `test_wave_keep_selected_2161`): reading
  `bind <tag>` does not show which sequence a key runs. The same probe is how a chord is
  shown to be free: type it in the window, tag by tag (`wviewer::tag_key_seq`), with the
  user's profile sourced too; a chord with one more modifier than a bound one is NOT free
  (Ctrl-Alt-d in a viewer was Ctrl-d's Clear All). The cure for such a chord: bind the
  closer sequence, which names the extra modifier, to `{continue}` (rows N2161-C).
- **A key sent as `xschem callback .drw 2 0 0 <key> ...` puts the pointer on the canvas
  corner** (issue 2162): every event's pixel becomes the pointer's place, so the key's own
  action happens there and a click after it reads from there. Carry the pointer's pixel in
  the key event, as X does (`keyat` in `tests/headless/test_action_pos_2162.tcl`).
- **After a key press alone the mouse fields say where the crosshair is DRAWN; after the key
  release they are right again while the drawing is not.** Only a picture of the screen tells
  the two apart (proc `marks` of the item's probes: the pixels of the crosshair's own colour
  in the box around a sheet point).
- **The default `intuitive_interface 1` makes Shift and a press on an object the start of a
  copy**: a row about the Shift band sets it to 0 or stands on an object selected before.
- **A warped motion cannot hold a modifier** (issue 2162, the probe `xshift.tcl`): `event
  generate .drw <Motion> -warp 1 -state 1` is followed by the server's own motion, which
  carries the keys really held (none), so "the crosshair with Shift held" read as if Shift
  did nothing, twice. Warp the pointer first with no state, then hand the Shift motion to
  the editor itself (`xschem callback .drw 6 <x> <y> 0 0 0 1`); and the crosshair goes to
  the nearest pin only when the pointer's snap point CHANGES while Shift is held.
- **An action "with the pointer anywhere in the grid cell" is checked against the same action
  with the pointer ON the crosshair's own pixel** (the probe `same.tcl` of issue 2162): the
  two must leave the same selection, the same highlight, the same thing in hand. That needs
  no rule per action for "the object it names", so it holds with pin selection, the
  Cadence-style keys and a persistent wire command on, as the designer has them.
- **A menu entry whose command is BARE is written by another wrapper** (issue 2171): File >
  `Quit Xschem` is `quit_xschem` with no `menu_action_logged` around it, and the session
  log's line comes from the wrapper of every menu pick (`menu_invoke_logged`,
  `action_registry.tcl`). A helper that looks for its wrapper by the TEXT of the call
  (`newwin_press_declined`) does not find it; `door_press_declined` looks for the frame's
  proc. A row about "what the menu writes" presses the entry itself (`menu_pick`), not the
  command wrapped by hand.
- **A menu entry pressed by a hand is `invoke active`, and `active` is gone once the entry's
  command has run a question's loop** (issue 2171, row R10): a suite's pick by number
  (`$m invoke <n>`) cannot see a helper that reads the entry back through that index. A row
  about the second press of an entry whose question is up presses it as Tk does.
- **A hand picks in Tk's COPY of a window's menu bar, and three things about asking "is this
  menu under a menu bar"** (issue 2327). On X11 Tk shows a copy of the menu a window carries
  (`.#menubar.#menubar#option`, `-type menubar`); the copy is made through `::tk::MenuDup`,
  so it goes through the `menu` wrapper of `src/action_registry.tcl` like any menu, and a
  real pick arrives there, not in the menu a suite's `$m invoke <n>` names. A row about what
  a pick writes picks in the copy too (row S2327-S8 finds it among the window's children).
  `winfo toplevel` of a menu answers the menu itself; a menubutton has a `-menu` of its own
  (`tk_optionMenu`), so "its parent's `-menu` is this menu" is true of an option menu: ask
  that the parent is its own toplevel. And the session log holds a menu entry's `-command`
  with the script's own line ends and blanks: a row trims each line before it compares.
- **A second duty hung on a shared call runs for every caller of that call, the old ones
  and the ones a neighbour adds the same week** (issues 2303 and 2327, found only when the
  two were read together). `xschem log_action -reset` cleared one flag; issue 2303 made it
  also mean "a door's command begins"; issue 2327 called it where a pick ENDS, to put the
  flag back, and an older proc (`ase::ui::answer_logged`) already did the same. Each item's
  rows were green alone. Before a call gets a second meaning, grep every caller
  (`/usr/bin/grep -rn 'log_action -reset' src/*.tcl`) and ask of each whether the new
  meaning is true there; where it is not, give that caller a word of its own (`-reset
  inside`). And when two items of one batch touch one call, a read of the two TOGETHER in a
  copy of the merged code is a stage of its own: the fault needed a real pointer at
  1366x768, where its way from one form's button to the other's did not cross the sheet
  (row S2327-I7 holds the road with generated events).
- **A row about a pick made while another entry's form waits picks the first entry itself
  and does the rest from a timer; and a helper named `entry` hides Tk's** (issue 2327). The
  session log's "a line was written" flag is one for the session, so a pick made inside
  another pick's wait is a row of its own kind: the script picks the first entry and then
  stands in the form's wait; the tick, the second entry and each form's `Cancel` are steps
  of a timer, each waiting with a bound for the forms it names, and a step that picks an
  entry which waits itself hands the next step to a timer first (`steps_run` and `inside`
  of `test_menu_tick_value_in_log_2327`). The timers carry a token that the caller changes
  when the first pick is back, or a step that never met its form acts in the next row's
  form. The first cut of that child script had a helper `proc entry {path}`: every form of
  the product that makes a field with Tk's `entry` then raised `wrong # args`, the pick came
  back at once with the form half built, and the rows were red for the fixture's reason
  (the pick's own error text, kept in the row's record, said so). And a value of the engine
  that no `xschem get` answers can still be read where a bare command switches it and
  writes a Tcl variable: two bare calls read it and put it back (`probes_engine` there).
- **A Tcl stand-in for `xschem log_action` sees only the lines Tcl hands the log** (issue
  2327, the keys). A line the engine writes itself (`log_action()` in C: the copy of a key's
  command that `dispatch_input_action()` writes, a core's own line) passes it by, and under
  the stand-in the mark "a line was written" is never raised, so the engine may write a copy
  it would not write in a session. "The key writes this and no switch beside it" is a row
  over the log's FILE in a session with the log on (a second xschem started with
  `--logdir`); the stand-in proves the Tcl half only. And a key is a real key only when the
  keyboard is in the window first: the child waits for `[focus]` with a bound, warps the
  pointer over the sheet (`event generate .drw <Motion> -warp 1`), sends the chord with
  `tests/headless/real_keys.py`, and then waits with a bound for the setting to change
  (`key` in `test_key_setting_value_in_log_2327`). The engine's own copy of a setting that
  no `xschem get` answers is read there by one key further on: the key writes the menu's
  variable from the engine's value, so the variable after one press tells what the engine
  held (`engine_of`), inside `xschem log_action -suppress push` so that no line is written.
- **`tk inactive` counts a pointer MOVE as input, and there is none without a display.**
  Measured on a private Xvfb (issue 2329): it grows at rest and falls back after a
  real key, a real button AND a real move (XTEST, `tests/headless/real_keys.py`, items
  `k:`, `b:`, `m:`). A row that says "the designer did nothing since" must keep the pointer
  still, and one that says "the designer clicked" needs the real click; under `--nogui`
  neither `tk` nor `focus` is a command.
- **A row that reads where the keyboard is after a window came up waits past the window
  manager.** Some windows take the keyboard themselves at their idle turn (the Library
  Manager); others are given it by the window manager when they are mapped, after the
  command that made them has returned (`View data`, `Execute TCL command`). A row that reads
  `focus` at the return sees the sheet in both cases (rows `K` of
  `test_form_given_up_is_no_live_line_2329` wait past the last timer of the hand-back
  (`kbend`), then press a real key).
- **A row that expects the keyboard in ONE widget reads it through `test_keyboard_where
  <widget> ?bound_ms?`** (`tests/headless/scratch.tcl`; issue 2370), never as `[focus]` or
  `[focus -displayof .]` straight after an `update`: after a top-level is made, mapped,
  raised or closed, a box is answered or a grab is let go, the window manager hands the
  keyboard over in its own time, and the reading at once is a reading of that time (the
  night of 20 to 21 December 2026: whole regressions red in three suites, each for one
  such row, section 5). The helper waits, bounded,
  for the widget the row names and answers where the keyboard IS at the end: the widget,
  another widget, or the empty string when no window of this xschem has it; so a keyboard
  that stays elsewhere is red after the bound, as before. It never gives the keyboard (a
  row that wants it somewhere says `focus -force` itself, before the reading), it
  answers the empty string at once where there is no display, and a wait of a second or
  more is said in a `note:` line of the suite's output. What is run inside the wait can
  hold it longer than its bound. **Where the PRODUCT moved the keyboard (back after a box
  was answered or a small window closed, on to a form that came, to a canvas the pointer
  came back onto) read through `test_keyboard_first <widget> ?bound_ms? ?from?`**: it
  waits only while NO window of this xschem has the keyboard and answers the first widget
  it reads, at once, so a keyboard that went to the sheet first is red, as it must be (a
  key typed meanwhile lands there). Where no window has gone, give it `from`, the widget
  the keyboard was in before the product's action: until a window that comes is on the
  screen the keyboard still reads there, and the helper waits through that widget too (a
  third widget is still answered at once). Read the keyboard FIRST,
  into a variable, when the row's list holds other live readings (the current window, the
  window in front): they are then read after the wait, as they were read after the
  `update`. **Two things it is not for.** (1) A row that says the keyboard did NOT move,
  is NOT in a widget, is in NO window, or that compares a reading before with a reading
  after: a wait for one widget lets a keyboard pass that went away and came back within
  the bound (the detour rows `K7` and `K9` of `test_replayed_quit_box_takes_keyboard_2227`
  keep red, section 5). There the helper is for the FIRST reading alone, with the widget
  the row's own `focus -force` named, so that the comparison starts from a settled
  keyboard; the second reading stays as it is. (A probe that answers "no window" for a
  fixed time does not show such a row red: both readings fall into it, the row compares
  nothing with nothing, and it is green even on a product that takes the keyboard. Make
  the FIRST reading alone late.) (2) A row that compares EVERY line the
  Command window gained since a mark, its last line or a count of its lines: a late
  hand-over writes `window <n> activated: <name>` there (`notify_window_active`,
  `src/ciw.tcl`), and no wait for a widget keeps that line out; such a row leaves the
  line out by its own pattern (`pane` in
  `test_replay_door_asks_once_over_unsaved_work_2240`; `t_ciw_own` in
  `test_ase_run_key_refused_keyboard_2068`, where the count of lines leaves it out too)
  or counts the sentence it is about. To see such a row red without a loaded machine,
  let the product's own proc write the line at the row's reading
  (`notify_window_active 99 <name>`, the product's note of the last window put back).
  A row that waits for the Command window to gain a line takes the wait's answer and
  reads the lines after a line of its OWN: the last line can hold the same sentence from
  the row before (row `J7` there was green with its door made silent).
  The helper's own rows are `tests/headless/test_keyboard_where_2370.tcl`; which of them a
  changed helper turns red is in issue 2370. **And a row "the keyboard is in W" fences the
  product's own call only where nothing else brings the keyboard to W**: the window
  manager gives a top-level the keyboard and Tk passes it to the widget it last noted
  there, and the engine gives a canvas the keyboard when the pointer enters it. Take the
  product's call away once and see the row red (issue 2370, "Limits", names two rows that
  stayed green). The same holds for a probe that makes the product's call LATE: where the
  product gives the keyboard by two calls (the engine for a new window's canvas,
  `ase::ui::runquit_follow` before the box is taken down and again at idle) a probe that
  holds one proves nothing, because the other puts the keyboard right before the row
  reads; hold both.
- **A key generated for a form reaches it only when the form has the keyboard**: `event
  generate .form <Key-Escape>` with the keyboard elsewhere did nothing and the child stood
  until its `timeout` (row `D18` there); `focus -force .form ; update` first.
- **A child's REAL key that lands on a sheet can save the fixture every other child loads.**
  A row typed the real key `a` to show that it went into the Command window's line; with the
  keyboard on the sheet instead, `a` is a command there (make symbol: a question, which the
  child's stand-in answered, and a save of the bench). Three later rows that have nothing to
  do with the keyboard then read a wire nobody had typed. A child that presses real keys
  loads a bench of its own (`ownbench`); a key that only shows where it lands is one that
  does nothing on a sheet; and the row that checks what is left behind compares the
  fixture's files with what the suite wrote (`fxfiles`), not only names of files it expects.
- **A real click that a helper sends and then follows with `update` is not a hand's click on a
  box.** The `update` reads what the window manager does when the box goes (the keyboard
  given back to the main window); a session reads that only when its command has come back.
  A row that answered the door's question that way passed on the code a hand had shown
  wrong. Send the click from a background process while the box waits (the timer that finds
  the button starts it and returns), and let the row report what the editor says of the
  keyboard at the moment under test, so that it is red when the state is not the hand's.
- **A box that waits inside a key's own action is answered by a timer set BEFORE the key.**
  `alert_` waits at its window inside the action (`:`, `_`, Ctrl-$, Shift-A; the palette's
  `Toggle show netlist window`), so the `update` or `vwait` that lets the key in does not
  come back until the box is closed: a probe that sends the key, waits, and then goes to
  answer the box stands until its `timeout` (issue 2327's repair: one probe did). Set `after
  <ms> <proc>` first; the proc runs inside the box's own wait, reads what the row wants
  while the box is up (the setting has not changed yet, the log has no line yet), sends the
  real Return and sets the next timer (`atbox`, `atend` in
  `test_key_setting_value_in_log_2327`). A row that replaces `alert_` by a proc that returns
  at once never sees that the lines come AFTER the box.
- **A state in which the window carries no menu bar** (`xschem fullscreen` twice: `.
  configure -menu {}`) is a state of its own for every row that reads or uses the menu: the
  menu widget still exists by its name (`.menubar`), `<window> cget -menu` is empty. A
  second TAB has no drawing widget of its own (`xschem get current_win_path` says
  `.x1.drw`, `winfo exists .x1.drw` says 0): real keys and clicks go to `.drw`, and `xschem
  fullscreen` takes no window's name there; a second WINDOW (the tabs off) has both.
- **"The same lines as a pick" is not "the same as the session"** (issue 2327, the palette's
  door). A row compared what the palette's entry wrote with what a pick of the setting's bar
  entry writes, and was green while the log held a command the session never ran: the bar
  entry's command (`xschem unselect_all` of Highlight > `Compare schematics`) written after a
  palette command that only set the variable. A row for a door that writes another entry's
  line also reads what the SESSION did (the selection before and after) and gives the log
  again from the same state (row K2327-P3). And "writes nothing in this state" needs a row
  per state, with a control that writes in the plain state: the test of the state could be
  taken out with the suite still green (row K2327-P5).
- **A child xschem that a suite starts for a replay stands in for EVERY box the replayed
  lines can ask** (issue 2171, proc `fresh_replay`; issue 2169, proc `child`):
  `already_open_question`, `alert_`, `tk_messageBox`, `ask_save`, `input_line`, and
  `tk_getOpenFile` on the menu's road. A box that is not answered holds the child until its
  `timeout`, and the row then reads `nofile`, not the fault. A child that must read the
  REAL box answers it by a poll that reads it first (`poll`, row X3 of issue 2169's suite).
- **The poll of a dialog that never came acts in the next dialog that does** (issue 2191).
  On the code before the cure `load_file_dialog` raised before the event loop turned; each
  row's `after 50 [list dlg_poll ...]` was still queued, and all of them fired inside the
  first dialog that did come up, with the bodies of other rows (its red read `the list does
  not hold ~root`, a click of a row three rows earlier). Give each call a token and let the
  poll return when the token is no longer the current one (`dlg` and `dlg_poll` of
  `test_file_dialog_tilde_names_2191`); a red-first run is where such a poll shows.
- **A file dialog is asked with the pattern its door gives it** (issue 2191). `load_file_dialog
  {Open file} *` lists every file; File > Open asks `*.{sch,sym,tcl}`, an export its own
  ending, Save as and Merge `*`. A card that said "File > Open raises in a folder with Word's
  lock file" was measured with `*`: the real Open came up there (row D1c is that control,
  green on the code before). Copy the title and the pattern from the caller (`ask_new_file()`,
  `merge_file()`, `saveas()`, `print_image()`).
- **A window tied before it is first shown is PLACED by another rule** (issue 2272). openbox
  puts an untied form on a free place beside the windows that are up and a tied one
  (`wm transient`) centred over the window it is tied to; a row that reads where a form
  came up moves with the tie. Tk refuses `wm iconify` on a tied window, and never shows one
  whose window is minimized: tie only while that window's `wm state` is `normal` and it is
  mapped (`wviewer::form_tie`). "Above its window" needs a real click to be seen red: an
  untied form on its free place is covered by nothing, so drag it over the window first
  (rows `H2272-V2`, `V3` of `test_form_stays_above_2272`). A place of your own is asked
  for before the first map: `wm withdraw`, `update idletasks` (the form's requested size
  is known only then), `wm geometry +x+y`, `wm deiconify` (`wviewer::form_place`); openbox
  takes it. `wm geometry` of a mapped toplevel gives the FRAME's corner and `winfo rootx`
  the inside's: their difference is the frame, and a row about "whole on the screen" or
  "beside its window" counts it (`hf_outer` there).
- **A tied window goes off the screen with its window, and the keyboard goes elsewhere**
  (issue 2272, found by a second reader with real keys). `wm withdraw` of a toplevel takes
  every window tied to it off the screen too (Tk does it: one `<Unmap>` on the tied
  window), and `wm deiconify` brings both back; `raise_toplevel` does exactly that to
  raise a window, at every plot. While the tied form is off the screen the window manager
  gives the keyboard to the window that had it before, and does not always give it back:
  at 1366x768 under openbox the next real key went to the schematic, at 1920x1080 on the
  same fixture it did not. So: (1) the row that is red at every size counts `<Unmap>` on
  the tied window across the action (`bind $form <Unmap> "+if {{%W} eq {$form}} {incr
  ::n}"`); (2) where the keyboard is must be asked of the WINDOW MANAGER as well as of
  Tk (`xprop -root _NET_ACTIVE_WINDOW`, then that window's `WM_NAME` against `wm title`),
  and proved with a REAL key (`tests/headless/real_keys.py`) whose arrival is recorded by
  a bindtag put first on every widget it could reach (`bind T_Land <KeyPress> {lappend
  ::LANDED [list %W %K]}`): a key that Tk generates goes where Tk believes the keyboard
  is; (3) before the keyboard is read after a plot, wait until the timers a plot leaves
  are gone: `_remap_verify` (the raise's own second look, 150 and 250 ms) and
  `ase::ui::kbd_back` (the watch that hands the keyboard back after a run's plot, up to
  1.5 s) in `after info`; both can still move a window or the keyboard; (4) drive the
  same road for EVERY window tied to that window, not only the ones the change made: the
  Waveforms window's notice box (`wviewer::notice`, tied long before) lost the keyboard
  the same way and was found only by a probe of the state "the box alone" (rows
  `H2272-K4` of `test_form_stays_above_2272`).
- **Where the pointer rests decides a keyboard row about the Waveforms window.** A plot
  under the pointer takes the keyboard when the pointer comes into it. A window raised
  under a pointer that rests over its plot's place gets an `<Enter>` and the keyboard
  with it, whatever the code under test did: park the pointer on a widget that takes no
  keyboard (`event generate $form <Motion> -warp 1 -x 4 -y 4`) before a row that reads
  the keyboard after a raise (row `H2272-R2` was red for that reason alone at first).
- **A keyboard forced onto the plot right after a run's plot is one the product takes
  back.** The plot of a finished run starts a watch (`ase::ui::kbd_back`, issue 2121)
  that takes the keyboard back from the Waveforms window at its next tick, unless a
  button was pressed in that window or the pointer was taken into it. A helper that
  does `focus -force`, asks Tk, and then sends the key passes only while no tick falls
  between its question and the key. When one does, the key goes to the sheet and
  reaches the plot only where the real pointer rests over the Waveforms window
  (`wviewer::key_door`); a suite run alone has a display of its own with the pointer
  over that window, and the display lane of the whole regression has the pointer where
  an earlier suite left it. So the red shows at a gate and nowhere else, in rows that
  move with the clock. Give the sign a click gives first (`ase::ui::kbd_clicked` with
  the window, as `ms_focus` of `wave_xy_lib.tcl` does) or press a button on the plot.
  Row `H2270-W1` puts the tick in that gap by hand and `H2270-W2` is its control: the
  same tick with the sign taken away takes the keyboard.
- **`xschem set modified 0` does not take the sheet's mark off; `xschem set_modify 0`
  does.** A row whose premise is "the sheet is unmodified" reads `xschem get modified`
  after it (rows `H2272-K*a` read `{wires selected modified}` before the road starts).
- **A list of expected values typed by hand can hold one brace too many and still be
  `info complete`**: the script then fails at its END with `invalid command name "}"`,
  after every row printed `ok:`, and the launcher says `NORESULT ... exit 0`. Run a new
  group once through `gated_xschem.sh` and read the last line of its output.

- **`event generate -time` takes a 32-bit time: `[clock milliseconds]` raises there, and a probe
  that raises inside `--command "source <probe>"` leaves xschem OPEN until its `timeout`**
  (issue 2247's look steps: two runs stood 200 s each; the unmasked time raises `integer value
  too large to represent`). Mask the time (`[expr {[clock milliseconds] & 0x3fffffff}]`), and put the whole
  body of such a probe inside one `catch` that writes the error into the probe's own record and
  then exits.

- **A stand-in for `tk_messageBox` does not take the keyboard; the real box does** (issues
  2280 and 2281). The property form checks its fields against the limits when a field loses
  the keyboard (`slickprop::limits_check`, bound to `<FocusOut>`), and the real box `Apply
  your changes to ... before switching?` takes the keyboard: with a word typed and the
  keyboard still in the field, the field is corrected WHILE the box is up, before the answer.
  A row that answers the box through a stand-in never sees that correction, so it proves the
  road only for a field that was left first: leave the field with Tab before the press that
  asks, and drive the real box once in a rehearsal (it is the toplevel
  `<parent>.__tk__messagebox`: read `.msg`, `invoke` its `.yes` from an `after` set before
  the press that raises it).
- **A row about the question's `Yes` says which door asked.** `slickprop::maybe_apply_then`
  is called by a change of the selection (`slickprop::on_selection_changed`) and by Prev and
  Next (`slickprop::nav`), and since issue 2281 the two write differently under `All
  Selected`. A row that calls `slickprop::on_selection_changed` after `xschem select
  instance` is the first door; one that empties the selection WITHOUT telling the form and
  presses Next is the second, and is where issue 2226's sentence for a `Yes` with nothing to
  write to is still met (row `T2226-B3b`).
- **A row that counts the boxes does not read them.** Row `F2280-F6` asked for one box at
  Next and passed while the box named one device and its `Yes` wrote five (issue 2281's
  second reading). Where a box says what its answer will do, the row reads the box's own
  words (`dict get <the stand-in's arguments> -message`) beside what was written, and one
  row drives a state in which the two could differ: a device selected behind the form by a
  typed command, a selected device of another cell (rows `F2281-Y15`, `F2281-Y16`).
- **`auto_reset` takes Tk's own procs away, and the next key into an entry is lost.** A suite
  that changes `PATH` to make a program unfindable called `auto_reset` so that `auto_execok`
  looks again. `auto_reset` also deletes every proc of the auto-load index, Tk's entry
  procs among them; the first key event sent to an entry afterwards loads Tk's library
  again, which raises a background error (`can't set "::tk_strictMotif": Duplicate element
  Combobox.downarrow`), and that key is not typed (issue 2334, row `U6b`: `0 27 5 90` came
  out as ` 27 5 90`). A suite that sends no key never sees it. Let go of what `auto_execok`
  remembers and nothing else: `array unset ::auto_execs`.
- **A key sent by `event generate` goes to the window that holds the keyboard**, not to the
  window named: `event generate $entry <KeyRelease>` with the keyboard elsewhere runs no
  binding of that entry and raises nothing. A row that needs the binding's work calls what
  the binding holds (`uplevel #0 [bind $entry <KeyRelease>]`); a row about real keys gives
  the entry the keyboard first, waits for it with a bound, and prints a `skip:` that names
  the window that had it when it gives up (row `U6b` of issue 2334's suite).
- **A new field of an analysis meets rows of OTHER suites that pin the registry**, and a
  grep for the procs you changed does not find them by itself. For a field of `tran`: row
  `GR8` of `test_ase_core` (the sorted list of every `kind` the registry declares), row `NS1`
  of `test_ase_trnoise_gui_1467` (a stand-in adapter that must register every hook a field
  names with `spentby`), row `DEP1` of `test_ase_dialogs` (every field that `depends` on
  another), and the row of the last item that says where its own field stands. Read what the
  last commit that added such a field had to turn (`git show --stat <commit> -- tests/`)
  before the first run: with the machine held by another session's work, each of these would
  have cost a wait (issue 2334).
- **A probe that makes its text with `expr` tests a number, not the text.** A generator of a
  deck of spellings built the negative ones with `expr {… ? $s : "-$s"}`; `expr` gives back
  a NUMBER where its result looks like one, so the deck held `-1000.0` where the table said
  `-1e3`, and the program was then blamed for rewriting what it never saw (issue 2334). The
  text under test reaches the program as text (`string cat`, `append`, a format with `%s`),
  and the probe prints the line it wrote beside the line the program echoed, so that the
  two can be compared by eye and by a row.

### Keys with a thing in hand: what the rows of issues 2259 to 2262 ran into

- **The right button raises the context menu with a thing in hand too.** The press starts a
  zoom box, the release ends a box of no size, `end_place_move_copy_zoom()` answers 0 for
  it, and `context_menu_action()` runs with the move, the text or the copy still on the
  pointer. A reading of that function alone ("a move under way is put down first") is
  wrong; a row with a stand-in for `context_menu` that counts its calls says which it is.
- **A hand list around `u` and `U` compares the sheet, not the title's mark.** An undo leaves
  `modified` at 1, so a state that holds `xschem get modified` is never "the sheet as
  loaded" again after `u`: compare devices, wires, texts and shapes.
- **Wire ENDS a stretch door took are selected and not listed.** After Ctrl-m, `xschem get
  lastsel` counts three (the device and two wire ends) and `xschem objects -selected` lists
  the device alone; a row about that state reads both.
- **A rule that makes two commands give each other up turns the rows that built the two
  together.** `g_move ; g_poly` (a move, then Shift-P) made "a move under way and a polygon
  begun" in the suites of issues 2205, 2113 and 2114; once the key gives the move up, the
  state is made another way. Grep `tests/` for the gesture, not for the function, and for
  the two keys anywhere in one file: the suite of issue 2114 has them on two lines, was in
  nobody's family, and only that grep found it.
- **Turning such rows to the other ORDER of the two keys is not a road, it is the next
  fault.** The first turn made the state by "the shape begun, then `m`": the same loss was
  there by that order, and when its door was gated too the rows had to be turned a second
  time. When no key makes a state any more, make it by a form a script gives with a place
  (`move_by_script`, `tests/headless/door_in_hand_lib_2113.tcl`: `xschem move_objects start
  <x> <y> kissing stretch`), or past the gates (`xschem test_gate_bypass`), and say in the
  row's text which. Before trusting the turn, try the order you turned to as a user would:
  press the closing click and Escape after it.
- **A command that only WAITS is a third state, and `infix_interface` decides whether a key
  replaces it.** With it off the key of a drawing command assigns `ui_state2` and so
  replaces a move that waits for its click; with it on the key begins the shape at once and
  the wait (`MENUSTART` and its bit) stays up beside it, so the next click is the wait's. A
  gate that asks only the `START*` bits holds both orders of the two commands and misses
  this one (rows QW of `test_draw_key_gives_up_a_move_2259`: an entry of the Edit menu,
  then `r`, with the settings the binary starts with). Try a rule about two commands with
  both values of `infix_interface`, and with each side begun, waiting and resting.
- **A creator that takes marks down is asked whether a thing was taken in hand.**
  `placement_creates()` (select.c) is called by every creator; a script's `xschem instance
  <sym> <x> <y> ...` comes through the same function as a symbol on the pointer. A cleanup
  that is right for "in hand" (take the stretch marks down) is wrong for "placed at a
  place" while a stretch door waits: the row that shows it runs the script line DURING the
  wait and compares the move after it with the same steps without that line (group R of
  `test_text_after_stretch_key_twice_2262`).
- **A seam that clicks "where the pointer is" clicks where the last helper left it.**
  `xschem test_shape_click` (`arm_live` of `test_shape_draw_gate`) gives a shape its first
  point at the pointer's place. After a helper that ends on a click (`poly_more`), the next
  polygon armed that way begins ON that helper's last point, and the helper's last click
  then lands on the polygon's first point and closes it: rows F3 and F4 held "Escape
  commits the polygon" with three points on TWO places, a line there and back, and went
  red when issue 2261 began to count places. Put the pointer somewhere of your own before
  such a seam (`poly_first`), and read the stored object's points once, not only its count.
- **A give-up's sentence is asked in two places.** `statusmsg_hold()` writes the status
  line; the Command window is told by `ciw_echo`, which does nothing under `--nogui`. The
  stand-in of `door_in_hand_lib_2113.tcl` records it (`told`, `::CIW`) on every arm; a row
  that reads only `xschem get statusmsg` passes when the Command window was never told.
- **A row of a door that takes something down reads what the door itself raised (issue
  2285).** The gate that gives a waiting stretch move up stands in `leave_draw_for_move()`,
  which the two no-distance arms of scheduler.c called AFTER they had raised their own
  marks: the gate would have taken down what the same line had just raised (found by
  reading, before any run). The rows of `test_stretch_wait_given_up_2285` read the wait at
  its door (`{1 V1 3}`: it waits, V1, three things) before they give it up; a row that
  reads only the state after the give-up passes on a door that never raised anything.
- **A click on a device takes the twin mark down by itself.** A click is a move that begins
  and ends with no distance, and the move's END takes `connect_by_kissing` down. A row that
  wants the mark to live from a given-up wait to the next key must not click a device
  between (row W-unselect selects by `xschem select instance`), and a row that clicks
  proves nothing about the mark.
- **What a small selection rectangle takes differs between the arms.** A rectangle 48
  units wide and 76 high around RD took RD and its two labels on a display and NOTHING
  under `--nogui` (measured; why was not looked into). Do not pin what a rectangle took;
  compare with the same steps run in the same arm (row W-empty), and draw it wide.
- **`run_suites.sh` shows the failing rows only.** To list the rows that are green on the
  code before (the controls) run the suite once as the lane starts it, which prints every
  row, and subtract the red names of the run on the older binary.
- **A script's own lines are not in the session log; a row that replays typed lines types
  them** (issue 2285, the last pass). `xschem select instance R1` and `xschem move_objects
  40 40` given by the suite's script wrote no line, so the replay of that session moved
  nothing and the row was red for the wrong reason. Type each line as the Command window
  does (the proc `typed` of `test_log_ends_as_session_2241`, copied into row L4 of
  `test_stretch_wait_given_up_2285`): its own entry and `ciw_exec` on a display,
  `ciw_exec`'s sequence without one.
- **"No event between the lines" is a state a row must keep on purpose.** The watch that
  takes a leftover mark down runs at the entry of `callback()`: one `hover` between two
  typed lines hides a fault that a script meets (rows T of the same suite give the lines
  with nothing between; row W-unselect has the event).
- **The engine's pointer place is written by events that carry no pointer** (2026-12-14, issues 2273, 1910). Every
  event that reaches `callback()` writes the place, and a FocusIn brings pixel 0,0 (an Expose a pixel of the top
  row). In the Waveforms window a plain, a Shift and a Ctrl wheel notch took their strip from that place, so a
  notch sent right after a form closed or a window was raised acted for the FIRST strip: the suite
  `test_wave_bare_strip_gesture_2273` was red in 2 of 27 display runs for it, and the fault was the product's and
  older than the suite (in the user's form, with a real pointer: 9 notches of 9 acted for the first strip). The
  notch now takes the strip under its own pixel (`wviewer::wheel`, `wviewer::strip_at_pixel`). For a row: an
  intermittent red after a focus change is read by case before it is called a flake; a row that needs the
  engine's place repeats its Motion until the place is the one it sent (the suites' `i_point` and `j_point`,
  bounded, with a red of their own when the place never arrives), and never sleeps instead.

### A second window at full screen fights the main window for the keyboard when the pointer picks the window (issues 2327, 2345)

Rows `K2327-W3` and `K2327-W4` of `test_key_setting_value_in_log_2327` made a second schematic window and gave
`xschem fullscreen <window>` three times. They were green alone and in the gate, and then stood for minutes or
were red when started with another test home. What decided it was not in the suite: the size of the main window that the
shared test home remembered from the suite before it, and where the pointer happened to rest on the display.
With `mouse_follows_focus` on (the default) an Enter of the other window's canvas makes that window current and
gives it the keyboard; under openbox a full-screen window that loses the keyboard goes under the window that
took it; the two then took turns until they fell together (issue 2345; the step that let the window go for a
moment was cured on 18 December 2026, the pointer still picks the window). A round that ended early read the
state of the WRONG window: the Tcl variable `fullscreen` is kept per window, and until that cure `xschem
fullscreen <window>` acted on the current window whatever name it was given.

- **A row that makes a second schematic window and is not about which window the pointer picks sets
  `::mouse_follows_focus 0` for its round and puts it back.** Other suites of windows already do.
- **A suite that passes in the gate can still depend on what the suite before it left in the shared test
  home.** The instrument that found it: start the NEW suite alone with a test home that holds only what the
  suite before it in the same lane leaves (`XSCHEM_TEST_HOME=<dir>` with that one file), with the time of day
  in front of every line it prints. A stretch of seconds between two rows that are 0.1 s apart on an empty
  home is the finding, whatever the verdict says.
- **While a start prints nothing, count what it does**: `trace add execution xschem enter` with a count by the
  command's first words, written to a file every few seconds, showed the Enter, FocusIn, Expose and Leave of
  the two canvases taking turns; `xwininfo -root -tree` read twice showed the two windows swapping their order.
- **A row that forces a loop of events carries a bound that acts INSIDE the event loop.** While the two windows
  take turns `update` does not come back, so a deadline after it never runs. Row G2345-T1 of
  `test_fullscreen_own_window_2345` puts an execution trace on `housekeeping_ctx` (every change of the current
  window that carries the Tcl settings calls it): the trace counts, and past the row's limit it switches the
  cause off (`mouse_follows_focus` 0). The row is then red by its count and the suite goes on.
- **A pointer warped to the place where it already rests makes no Enter.** A helper that brings the pointer
  into a canvas (`into` of that suite) moves it somewhere else first; the row before had left it there, and the
  window did not become current.
- **Read the state of BOTH windows after a step that names one.** The state is kept per window, the bars are
  widgets of each window and the frame is the window manager's: a step that was carried out in the wrong
  window leaves the right one untouched, which a row that reads one window calls green (rows C and K there).
- **A window manager that leaves the frame as it is can be had under openbox**: make the window
  override-redirect (`wm withdraw`, `wm overrideredirect 1`, `wm deiconify`, then wait until it is viewable:
  openbox's unmap can arrive after the map and leave the window iconic). A step to full screen then changes no
  frame and sends no size event, as with no window manager at all. `wm maxsize` does not hold a frame there
  (helpers `hold_frames` and `remap` of `test_fullscreen_step_leaves_no_guard_2351`).
- **`.drw` is a Tk `frame`, not a canvas.** A helper that asked for the class `Canvas` before typing a key
  skipped the key, and the row that expected "nothing deleted" was green on the binary with the fault.
- **Park the pointer before a window is made**, and bring it in by a move the server confirms (`winfo
  containing`): a pointer left where the new window lands sends an Enter of its own in the middle of the row.
- **A group of rows that makes windows closes them itself**, red or green (`cleanup` there): a red group left
  its second window up and every later group read it.
- **Measure a fit by what the sheet shows, within a tolerance**: the zoom after a step to full screen can
  differ a little from `xschem zoom_full` given then (a bar that wraps after the size event the zoom was given
  at moves the drawing area by a few rows; older). Row G2351-Z1 compares within a twentieth and prints the
  ratios in a `say:` line.
- **A suite of two windows never meets the session with ONE.** The list of window paths that
  `get_tab_or_window_number()` reads knows `.drw` only once a second window or a tab was made: a lookup of the
  main window's own name answers "no such window" before that, and every row that first makes its second
  window is green. Give such a suite a FIRST group that makes nothing (group O of
  `test_fullscreen_own_window_2345`, row G2345-O1), and invoke a menu entry's own command there, not the
  command you believe it holds.
- **Under openbox a full-screen window is in front only while it has the keyboard.** Code that gives the
  keyboard to another window in the same turn that asks for full screen leaves the stepped window BEHIND the
  other one, and every state a row reads by Tcl is as expected: read which window the pointer is over
  afterwards (`winfo containing`) and which is current (row G2345-K2 of that suite caught it).
- **A READ trace on a setting sees the engine's own reads** (`tclgetboolvar` reads through the variable): to
  hold "this sheet is drawn with its own settings", give the two windows different values, trace the reads of
  the global and write down which window is current at each (row G2351-S1 of
  `test_fullscreen_step_leaves_no_guard_2351`). No picture is compared.
- **A key that is pressed several times is a row of REAL keys, pressed several times.** Row G2345-K1 walks a
  window by calling the engine's key entry three times on that window's canvas, and G2345-K2 types ONE real
  key: neither saw the keyboard being handed to another window between two presses, after which the second
  press of a hand stepped the other window. Row G2345-K6 types the key three times through the X server, reads
  BOTH windows after each press, and types one key more (Delete, a device selected in each sheet).
- **What a window manager's timing decides, a row can hold still.** Under openbox the frame mostly comes back
  from full screen after the key's turn has ended, and the Enter that follows then does by itself what the end
  of the key's turn is there for, so a mutant of that end was seen in some runs only. An execution trace on a
  proc the engine calls last in the step (`fullscreen_stepped`) that waits, with NO event served (`after 25`,
  never `update`), until the X server says the pointer rests over the other sheet (`winfo containing` asks the
  server for the frame under the point) puts the frame back inside the key's turn every time
  (`hold_step_back` of that suite).
- **Two starts without two processes**: a row about what the next session finds can swap `USER_CONF_DIR` to a
  folder of the suite's own and call the saver and the reader themselves (`store_geom`, `set_geom`; row
  G2347-G1 of `test_fullscreen_state_belongs_to_frame_2347`, after issue 2339's suite), and put it back.
- **A suite's home has no file of remembered places, so a new window there never takes the road a designer's
  settings take.** `set_geom` gives a new window the place remembered for its sheet; in a throwaway home there
  is none, and the window is shown at its natural size. A window made from a window at full screen came up
  under it, without the keyboard, only where the remembered place was larger than the screen: shown large over
  the resting pointer, then made smaller, it left the pointer to the other window, whose Enter took the
  keyboard back. A row about where a new window lands and who has the keyboard after writes its own file (a
  place larger than the screen, `USER_CONF_DIR` swapped as above), rests the real pointer where the large
  place lies and the final one does not, and reads the current window, the keyboard and `wm stackorder`
  (rows G2345-N1 to G2345-N3 of `test_fullscreen_own_window_2345`). Where the pointer rests is part of the
  scene: say it in the row, do not leave it to the last row's place.
- **Tk's file chooser is kept, withdrawn, for its next use: "the windows that are new" must be asked of the
  MAPPED windows.** `tk_getOpenFile` withdraws `.__tk_filedialog` when it is answered and maps the same window
  again at the next call. A helper that remembered `winfo children .` before a pick and took for the form
  "a toplevel that was not there" found the chooser the first time and never again: the second pick of the
  entry in one xschem had nobody at its chooser, and the step stood until the child's `timeout`. List only
  windows for which `winfo ismapped` holds, before and after (`tops` of
  `test_left_form_and_thing_in_hand_2373`). Tk's colour chooser is destroyed at its end and did not show it.
- **A reader that drops every comment goes blind where an opening line becomes a comment.** Rows that read
  "the line of the entry that waited" through such a reader turned empty, not wrong, when the entry began to
  leave the comment of a door that did nothing; they read through a reader that keeps that one comment
  (`segd` of `test_menu_tick_value_in_log_2327`). Before a change turns a live line into a comment, grep the
  suites for readers that filter on the first character.
- **A row about what ONE call writes takes its starting value right before the call, not before an
  `update`.** An `update` lets the sheet redraw, and a redraw of a sheet with instances reads an open
  Simulation Configuration dialog's boxes into `sim()`: `translate()` asks `sim_is_ngspice` and
  `sim_is_vacask`, both run `set_sim_defaults`, and that proc reads every command box of an open `.sim` back
  into the array. Row G13 of `test_ase_dialogs` took `sim(spice,0,cmd)`, opened the dialog, typed into its
  first command box, ran `update` and then asked whether the case-mode resolve had written the typed text
  into the array: whatever the `update` did was counted against the resolve. It was red in one whole
  regression and green in every run made of the suite alone; with a redraw forced after the `update` it was
  red each time, with the regression's own line. The row now puts the array's value back after the `update`
  and before its question, and it still goes red when the resolve is made to call `set_sim_defaults`. Which
  event redrew the sheet in that one regression was not found. The proof of such a row has two halves: the
  write forced from outside the call (the old row red, the new one green) and the defect put back inside
  the call (the new row red).
- **A rule about the time between two keys is tested on the X server's times, and two rows are closer
  together than the rule's time** (issue 2388, the double press of Escape). The canvas's bindings hand a
  key event's own time (`%t`) to the engine as the last word of `xschem callback`; a row gives that word
  itself (`xschem callback .drw 2 <x> <y> 65307 0 0 0 <ms>`, event 3 for the release) and is then exact
  on every arm, with no wait. A REAL key held down (`real_keys.py`, items `kd:` and `ku:`) is repeated by
  the server as a release and a press that carry one time. A row with real keys reads the times the
  canvas was handed (a binding tag ahead of the canvas's own) and says them in its name or its `skip:`
  line: the helper's wait is the wall clock's, the rule reads the server's. And the last press of one
  row and the first press of the next are a pair unless something ends it: the first tries were red in
  three rows whose own keys were right. Start every case with a key that carries no time.
- **A row with two windows puts the real pointer first, and says which window each key acted on**
  (issue 2388, rows W1 and W2). A key acts on the window it is typed in unless the real pointer rests in
  the canvas of the window that is current (issue 1720), and `xschem callback <other>.drw 2 ...` is such
  a key: the row was green where the pointer rested outside the main canvas and red, both presses on the
  main window, where a suite before it in the same start left the pointer there (the display list's
  order with the session log on; the second and third run of `-n 3`). Move the real pointer into the
  window's canvas from outside it (an Enter is what makes the window current; a motion inside the
  canvas it rests in does not), or make the window current by a script where no pointer can be moved,
  and put `xschem get current_win_path` after each press in the row's result. Rows with real keys that
  find the selection kept check the times the canvas was handed as well: kept by the time and kept by
  the rule under test read the same, and a key that never reached the canvas keeps everything.

### Clicks beside a pin: the view, the scaling and the snap point (issue 2396)

- **A pin's reach is a distance on the screen until it is a snap step** (`pins_in_pick_radius()`:
  12 pixels times Tk's scaling, capped at one snap step), and Tk's scaling is 1 without a display
  and the display's own with one. A row at a view where the screen's distance is the smaller one
  reads a different reach on each arm: the rows `A2396-K` were green on the display arm and red
  with `--nogui` at 15 pixels a snap step. Put such a row at a view where the cap rules (few pixels
  a snap step) or where the reach is far below the distance it tests (many), and say the view in
  the row's name.
- **With the crosshair standing for the pointer the press acts at the snap point, not at the
  pointer** (issue 2162), so a control "a click inside this box takes the box" is a statement about
  the snap point of that click. The first control of the suite clicked a box's middle, whose snap
  point lay outside the box. Work the snap point out for every place of a row, and run the row in
  both forms (crosshair on, off): they differ exactly where the snap point leaves the object.
- **The middle of a device one snap step wide is a tie between snap points.** A click there acts at
  whichever corner the rounding gives, and the corners hold different things (a pin, a wire,
  nothing). Rows click one unit off the middle; the middle itself is for the real pointer.
- **The status line's sentence is a row on every arm, the Command window's only with a display.**
  A sentence written only where `has_x` holds left the `--nogui` rows with an empty status line:
  what a designer reads in the status line is kept by `statusmsg_hold()` with or without a window,
  and the row reads `xschem get statusmsg`.
- **A door's row that counts what the Command window was told counts its own sentence by its first
  words.** With the session log on, the lines the log echoes there arrive beside it.
- **A row that reads the answer of a typed line reads the line that FOLLOWS its echo, not the last
  line the pane gained.** With the session log on, the pane gains the log's own lines after the
  answer: the line of the window when the line is the first one of work in another window
  (`xschem new_schematic switch <window> <file>`), the line of a click made on the way. The rows
  of issue 2379's suite read "the last line", were green on the display arm and red with
  `--logdir` (the echo first, the answer second, the log's lines last).
- **A row about WHERE a typed line acts types a line of several commands and reads what was
  made, not the echo alone.** Issue 2379's first rows typed one command a line; a line that moves
  the place itself and then acts (`xschem load <file>; xschem netlist`, a `descend`, a `go_back`,
  a `switch`, each with a netlist after it) was echoed with the sheet it started on while the
  netlist's file said another sheet. The rows now give the suite a netlist folder of its own and
  compare the files made there. A typed `xschem load` gains `-gui` in its echo, and with tabs on
  its sheet comes up as a tab of the MAIN window whichever window was current.
- **Where a line lands in the pane is read in the pane, not in the proc's text.** A row that
  compared the positions of two calls in `info body ciw_exec` stayed green when the tag of where
  a line ended was written at another place of the pane than the text suggested: with the session
  log on, the log's own lines of a typed line are shown there when the line is logged, after the
  answer. The row now types the line with `--logdir` and compares every line the pane gained
  (issue 2379's row E2); the text the log's file gained is in the same row, as the control.
- **The family of the typed line is wider than the suites that name `ciw_exec`.** Two fixture
  files hold the helper that types a line (`ase_state_lines_fixture_2257.tcl`,
  `new_tab_doors_fixture_2109.tcl`), and the suites that source them name neither the proc nor
  the Command window's line: grep for the fixtures' names too. Whether a suite ever types with a
  second window, a detached tab or a Waveforms window open is not told by its text; a copy of
  `ciw_exec` that notes each echo that ends with a sheet's name (the suite's name from a variable
  of the environment) tells it in one pass (issue 2379's receipt).
- **Without a display the editor closes no window**: `xschem new_schematic destroy <window> {}`
  answers and the window's row stays in `xschem windows`. A row that needs "one window again"
  is a row of the display arm; on the other arm the states are built in an order that never
  needs a close (issue 2379's rows H: the tabs first, then the windows). Two windows with a
  sheet never named are `untitled.sch` and `untitled-1.sch`, never twins; an open file is given
  a second window by `xschem load_new_window -window <file>`, not by `create_window`.
- **Two starts on one copy of a sheet find each other's autosave file**: the second start's first
  edit says `this edit replaced the autosave file ...` and keeps a copy beside the sheet. Each
  start of a probe gets its own copy of the sheet.
- **A mutant's red rows are named after it is built, not before.** The guard of `move_objects()`
  asks whether a move is under way. With that test taken out nothing went red, in this suite or
  in the suites about a thing in hand (issues 2259, 2285), though rows had been named for it: no
  road of a hand leaves only pins selected with a device on the pointer. The rows that hold the
  test (`A2396-D-c4`, and `A2396-D-c5` for the copy) make that state with a script's lines while
  the move is in hand (`xschem select instance R2 clear`, `xschem select pin R2 0`) and read
  that the click puts the move down.
- **A door guarded twice is not shown by a mutant of the door's own line.** The context menu's
  Move and Duplicate ask `pins_alone_block()` themselves and `move_objects()` asks again behind
  them: with the door's line taken out its row stays green. Such a row is seen red on the code
  before the change (the suite's file started with that tree's binary). And the menu is answered
  by a stand-in that counts its calls: the row holds that it was asked once.
- **A click on a locked device reads the same selection whether the lock held or the press took
  the device**: nothing is selected either way. What tells the two apart is what the press did
  instead; on a wire's end under the device it begins a wire (`xschem get ui_state`, bit 1).
  With `persistent_command` on, the clicks after such a row selected nothing until Escape
  (`key 65307`) was sent after `xschem abort_operation`: end the wire with both.
- **A click's line can be held past the group that made it.** The `xschem select_at` of a click
  is written when the next line is. A group that ends with a click on a wire and a move given up
  leaves it held, and it lands in the part of the log the next group reads: rows `A2396-L1` and
  `A2396-L2` went red behind a new group and were green before it. A group that reads a part of
  the log writes a comment line first (`xschem log_action -noecho "# ..."`), which puts the held
  line out before that part begins.
- **The standard error of the session itself is read with `xschem log <file>`** before the door
  and `xschem log` after it (the file is opened anew each time). A sentence that is said on the
  standard error where there is no window is then a row of the `--nogui` arm, with no child
  process.
- **A row about a line of the session log must TYPE the line.** A command a script evaluates
  writes no line there, whatever the command did, so "the door wrote no live line" was green for
  the two doors with a distance while a hand's typed line stood live in the log. Type it through
  the Command window's own entry and `ciw_exec` (the suite's `typed`); where that window is not
  there, make `ciw_exec`'s own sequence, its first step included: it clears
  `::typed_line_declined`, the mark `ciw_log_outcome` reads to write the comment.
- **A typed line that is refused is read by three things: its log line, the selection after it,
  and the log given again.** `deselect` as the last word of a refused move let the selection go:
  the sentence was said, nothing moved, and the row that read only the sheet was green. The rows
  `A2396-T` read the comment, the selection and the mark after each line, then give the
  session's lines to a fresh xschem and compare the end state.
- **One session a kind in a row that types several lines.** After the first line that let the
  selection go every later line met no selection, and the rows of the turns went red for what a
  move's line had done. Each kind loads the sheet again and selects by a typed line.
- **"Small" and "out of reach" are statements at one snap step and one drawn size.** The control
  "a box of 14 by 14 with its pin on a corner is not small" is true at snap 10 and false at snap
  20; a sheet pin is not small at its stock size and is small at half of it. A control says the
  snap step and the size it stands at, and a row at the other value holds the other answer
  (`A2396-R2s`, `A2396-R3`, `A2396-R4`).
- **A place given in units is a different place of the reach on each arm when no crosshair
  stands for the pointer**: the reach is 12 pixels times Tk's scaling, which is 1 with no
  display. At 30 pixels a snap step the place 5 units from a pin was inside the reach on the
  display arm and outside it with `--nogui`, where the click selected nothing. The row's place is
  3 units from the pin, inside the reach on every arm.

### Clicks beside a wire: a pixel of the view, a wire in hand, a near tie (issue 2385)

- **A click handed over in pixels is at its place only to within half a pixel of the view.** The
  rows set the view by the screen's pick distance (12 pixels times Tk's scaling). At a distance
  of 100 units a pixel is 6 units of the sheet with a display and more without one, and a click
  meant 15 units from a wire under a snap of 5 landed on another snap point: red on the display
  arm, green with `--nogui`. A row that clicks keeps the view's pixel well under half the snap
  step it tests; a row that needs a wide view asks a command that takes its place in units
  (`xschem object_at`, `xschem pin_at`).
- **A wire in hand is named by its number on the sheet, read before the drag.** In mid drag its
  coordinates are the moved ones, and its `lab` reads as an unnamed net once it has left its
  label, so a row that named it by either called a right move wrong.
- **A place where two objects are nearly as near is a row only at a snap point.** Inside a
  device's box the wire's end at 22.4 units and the box's edge at 22.5 decide the pick by a
  hair. With a crosshair the press reads the snap point and the row holds; with the arrow a
  pixel's rounding decides it, on one arm one way. The control without a crosshair clicks
  where the two distances keep their order under any rounding.
- **A rule that holds only under a setting needs the same rows with the setting off**, and a
  third state where the setting is on and does not apply (a small crosshair that is drawn while
  the arrow still selects): rows `J2385-C1` to `J2385-C3`.
- **The suite's file on the binary of the tree before**: `XSCHEM=<that tree>/src/xschem` in the
  environment of this tree's `run_suites.sh` starts that binary with its own Tcl files. The
  variable goes after `env`'s options, never between them: `env -u DISPLAY XSCHEM=... -u ...`
  ends at once with exit 127 and no row.
- **A word added to a click's line is looked for in every reader that anchors at the line's
  end.** `pickword` and `nopick` (`tests/headless/press_lines_2249.tcl`) and `hasadd`
  (`test_ctrl_press_line_2249.tcl`) read ` -pick <d>` as the LAST word; with the crosshair in a
  far view the line now ends ` -pick <d> -wire <d>`, and rows `B2250-C9`, `B2250-C10`,
  `B2249-R3` and `B2249-R5` went red until the readers took the second word with the first.
  A row that globs `xschem select_at * -pick *` holds either way. Running each suite that reads
  a click's line with its old text against the new binary finds only the readers whose rows
  click with a crosshair in a far view. **Turn every reader that anchors at the end, also one
  whose rows are green**: `pickword` and `nopick` of `test_log_ends_as_session_2241.tcl` and
  the `regexp` of `test_click_line_pick_distance_2250.tcl` were green because their clicks are
  made with no crosshair or zoomed in, and a row added there later would have read a line
  with ` -wire <d>` as a line with no distance. Grep the pattern, not the red rows.
- **A pick rule in units of the sheet is a rule in pixels at each zoom: sweep it.** One snap
  step beside a wire is 7 pixels either side at 5 pixels a step, 3 at 2.5, one at 1.25, and
  at half a pixel a step only the wire's own pixel row: rows that click at snap points in one
  view were all green while a hand could not hit the wire in a far view. Before a pick rule
  is called done, put a real pointer at every pixel across the object in six zooms and say
  the band of each (the rows `J2385-N1` to `J2385-N6` hold the cure: a third of the screen's
  distance at least).
- **One rule spelled in two functions is fenced only by a row that reads both.** The look and
  the log's word each had the bound; a mutant that changed the log's and left the look's
  was green on three arms. The rule now has one place, and rows read the line under another
  snap step and in a far view (`J2385-L6` to `J2385-L8`).
- **A line that carries a distance is given again where the view's own distance is MORE.**
  The rows gave the click's line again in its own view, zoomed in with no crosshair and in a
  fresh xschem: all three are views where the view's own bound is smaller or absent. A
  mutant that laid the view's larger bound over the word of the line was green on three
  arms. Row `J2385-S6` gives the line again with the crosshair on in a view further out.
- **A view set by a round figure puts a bound exactly on a place.** A third of a screen
  distance of 66 is 22, and whether `12 * zoom * scaling / 3` comes out a hair over or under
  22 changes with the display's scaling: the row that reads the reach every half unit would
  be green on one arm and red on another. The far view of the rows is 67 (a third of it
  22.33, the reach read 22).
- **A checksum of the binary does not show that a mutant was taken out.** `src/scheduler.c`
  compiles its own time in, so the binary differs after every compile of that file. What shows
  it is `cmp` of the sources against the copies kept aside, and `make -q -C src`.

### Clicks one after another at one place (issue 2420)

- **`event generate` without `-time` makes every pair of clicks a double click.** Rows about two
  slow clicks give each press a time more than half a second after the last one; `ev` and `NOW` of
  `test_clicks_go_through_the_objects_2420.tcl` do it.
- **A press on a wire's end that offers no pin begins a wire** on a sheet that can be edited (issue
  2330): a row that means to select the wire there works on a read-only sheet, or clicks the
  wire's middle.
- **`xschem new_schematic create {} <file>` with a file another tab shows waits for an answer.** Give
  the second tab a file of its own.
- **A fixture of devices far apart does not meet a frame or a neighbour's text.** Every round was
  right on such a sheet while, inside a title frame, each second click took the frame. A rule about
  what lies at a place needs a sheet with a frame about it and a text that reaches over; and
  `lrange` the words of `xschem instance_bbox`, a pattern for numbers finds the `e` of `Instance`.
- **A row "as with the switch off" also says what that was.** The double click's row was green over a
  wire with no neighbour, where the grow takes nothing: it now counts what was selected.

## 4. `xschem` command and data traps

- **Whether the ENGINE refused a postfix text cannot be read from a figure, and not from
  `xschem raw add`'s answer** (issue 2163). `raw add` answers 1 for a new vector whatever
  the engine made of the text, and a refused text leaves 0, which a right text can read
  too. A row that asks the engine alone makes the vector empty first, puts a mark at one
  point (`xschem raw add nm`, `xschem raw set nm 2 -777`), evaluates into it and reads the
  point: the mark still there is the refusal (`eng` in `test_calc_number_token_2163`).
  The Calculator's and the viewer's roads ask `wviewer::validate_rpn` first, so a row
  through them proves the check, not the engine: band NT4 gives both one list of tokens.
  And `wviewer::validate_rpn` is called with a whole text AND token by token
  (`wviewer::expr_lost_why`): a rule added there must answer the same for one token alone.
- **A splitter mirrored in Tcl names its characters; `\S` and `string is space` are not C's
  blanks** (issue 2163, its second reading). Tcl's blank class takes a no-break space, an em
  space and a zero-width space; the engine's `my_strtok_r()` takes the six characters of its
  own string. A check that splits with `\S+` passes a text the engine reads as one token,
  and a rule that made the engine stricter about a token then turned a right figure into 0
  with no word (a number before a carriage return). The engine's set stands in the C and in
  `calc::rpn_tokens`, `calc::engine_wsp` and `wviewer::rpn_split`: rows CE13
  (`test_calc_engine`) and CB1 (`test_calc_buffer`) read the C's string, and it was CB1 on
  the display arm, not a grep, that found the third copy. A row for "the two halves agree"
  puts every kind of blank BETWEEN the tokens, not only tokens between spaces (band NT9).

- **A result file written again inside one second, to the same size, is "the same data"
  to the viewer** (issue 1917). `wviewer::attach_raw` tells a re-run from a Direct Plot by
  the file's time and size (`wviewer::attach_stamp`), and the two loads carry the view by
  different rules: the same data keeps every axis as shown, new data fits what nobody
  moved. A probe that wrote its "next run" in a loop got one rule on one line and the
  other on the next, by the clock, and reported the difference as a defect of the gesture
  between them. A row about the next run gives each file a time of its own
  (`file mtime`) and asserts the load's own verdict (`wviewer::attach_record`, key
  `same`) beside what it reads: `realrun` and `sameload` of
  `test_wave_zoom_steps_1917`. A bare `wviewer::regenerate` after `xschem raw new` is a
  third thing, a plain rebuild that carries nothing.

- **xschem reads the sheet on its command line before it runs `--script`** (`Tcl_AppInit`:
  the file, then the script). A probe that sources an rc and then loads a sheet does not
  check the launch a user types, in which the sheet was read without that rc's libraries
  (issue 1900: a look step handed to the user as `run.sh <sheet>` was checked that way and
  showed every symbol missing). Check a launch by starting it: `--pipe -q --command
  "source <report>"` after the user's own words, as `test_workarea_launch_sheet_1900` does.
- **A command run from a key press runs inside the editor's event handler, where
  `xschem go_back` and `xschem descend` do nothing** (`xctx->semaphore`). A row that
  calls the action's proc directly passes on a product that fails from the key: the run
  key of issue 1764 made no deck from two levels down until its work was moved behind
  the key press with `after idle`. Press the key through the callback
  (`xschem callback <canvas> 2 <x> <y> <keysym> 0 0 <state>`), and compare what it did
  and said with the button it stands for, pressed in the same place (rows `RK1`, `RK2`).
- **`xschem bindings dump` answers a list of rows, not lines**: iterate it as a list and
  compare `lindex 4` with the action. A row skipped while the editor is busy has a sixth
  word, `idle`.

- `xschem object_bbox` does not exist; the readers are `xschem wire_coord` and `xschem
  instance_bbox`.
- **What `xschem rect|line|wire x1 y1 x2 y2 ...` answers on success can differ between
  the arms**: `xschem wire` answered the empty string without a display and `0` with one
  (whatever the door's drawing left in the interpreter). A row that compares the answer with
  `{}` passes on one arm and fails on the other; read whether the call raised (`catch`) and
  where the object went (rows `V1` to `V3` of `test_obj_pos_bounds_1719`).
- **A call that can kill the process gets a process of its own**: a row must fail, not take
  its suite with it. A helper that is not named `test_*.tcl` makes the one call, prints
  lines the parent reads and ends with a fixed last line, so "alive to the end" is a leg
  (`obj_pos_bounds_child.tcl`, `divis_zero_child.tcl`). A read just outside an array lands
  inside the heap and answers the same on a broken tree: only valgrind tells, so give it a
  leg that makes every call again in one process (band `M` of `test_obj_pos_bounds_1719`).
- `object_at`'s fourth field is a session-stable id, not a file-stable one: compare fields
  0 and 1 only.
- A net label is a `lab_pin.sym` instance. `lab=` on a wire loads without complaint and
  leaves the net auto-named (`#net1`).
- `xschem net_at` is `point_on_wire_or_pin()`, and a wire always wins `find_closest_obj`
  over an instance it crosses, so the `terminal` class is unreachable on `cmos_inv.sch`:
  use a bare-pin fixture.
- `xschem instance_pin_coord <i> name <pin>` answers `{name} x y` (the name is element 0).
  For a pin name ending in a backslash neither it nor `xschem pinlist <n> name` returns a
  Tcl list: use `ase::ui::sod_term_pin_names` and `ase::ui::sod_term_pin_xy`.
- `xschem raw list` enumerates every variable, AC's expanded columns included, and `raw
  index` indexes the same array. `raw index` is case-insensitive and accepts a bare net
  name, so only a byte comparison of the inventory sees a case error. `raw loaded` answers
  −1 silently where `raw index` and `raw list` raise `No raw file loaded`.
- `xschem raw value` rounds through `%.8g`; compare with `xschem raw values` (`%.16g`).
- **An ASCII results fixture is parsed in single precision** (`my_atof()` in
  `read_raw_ascii_point()`), a binary one is not: a fixture written in both block forms must
  hold numbers that parser takes exactly, or the two forms print differently. `0.046875` came
  back as `0.0468749962747097` from an ASCII block and exactly from a binary one; `0.0625`,
  `0.03125`, `0.140625`, `0.1875` come back as written (issue 2146, the first run of
  `test_raw_noise_read_2146`: 28 ASCII rows red on a correct reader).
- **`xschem get current_win_path` is a context identifier, not a Tk path**: in the tabbed
  interface it answers `.x2.drw` for a schematic drawn on `.drw`, and `bind` on it raises
  (inside `catch` it binds nothing and the mode only looks armed). Resolve the widget from
  `xschem windows` (field 0 the context path, field 1 the toplevel; the main window's
  toplevel is `.`, so its canvas is `.drw`). `switch_window()`/`switch_tab()` return 1
  under `xctx->semaphore`, so verify by walking the window's hierarchy stack, answering −1
  for "not here".
- **A seize must never latch its own scripts as the predecessors**: re-seizing a seized
  canvas makes the restore re-install the seize, permanently (issue 1305). Guard in the
  seize as well as in `pick_start`.
- **`xschem saveas` of an untitled schematic, and `xschem load -gui` over a dirty untitled
  sheet, write `untitled~.sch` in the startup directory** (gitignored, so `git status`
  hides it); it reddens the hygiene rows of the `test_rdw_*` suites. Load the real sheet
  first and assert the glob at the foot.
- `is_generator(NULL)` is that function's cache-free call, not a predicate: null-check
  first.
- **Before fixing a "cosmetic" output, grep for a reader**: `op_annot.tcl` parses the
  netlist's `** sch_path:` comments and suppresses a subtree on a mismatch (issue 1605).
  A fixture for those comments must netlist a subcircuit; a primitive emits no
  `sym_path:` line.

- **A drag that changes which pins are connected takes a different road through
  `move_objects()`, and a suite with no such drag never walks it.** The attempt ladder rolls
  the first route back when the pin partition changes and, when every attempt changes it (the
  user dropped a wire's end on a pin), keeps the SECOND attempt's result. A new placement
  that runs on the first attempt only was therefore silently replaced by the old one in
  exactly the drags that make a connection (issue 1740, row F2 of
  `test_wire_drag_junction_1740.tcl`). Give a wiring suite one drag that lands on a pin.
- **A later pass will "repair" what a new placement leaves on purpose.** The overshoot pass
  of issue 0092 is the one END pass that does not ask whose copper it reshapes; on the result
  of issue 1740's junction pass it took the rest of a wire for an overshoot tail and moved
  the BAR to its tip. It needs a START pin snapshot, so a fixture with no instance at all
  never shows it: rows F1 and F1b carry one label that touches nothing for that reason.
- **A guard copied from another pass brings that pass's purpose with it.** The push-through
  slide counts a new overlap of bounding boxes with another net as a contact, crossings
  included, because it must not park copper near a foreign riser. The same rule in the
  junction pass dropped the plan for every drag across another net's wire, which in a real
  schematic is most of them, and the suite's fixtures had no second net in the way (row F4).
- **`xschem wire` merges and splits as it stores when `autotrim_wires` is on.** Two wires in
  a straight line with nothing at the joint come back as one, and a label does not keep them
  apart; a wire that ends on the middle of another splits it. Read the wire set back before
  trusting a fixture's shape (issue 1740: a "wire that continues the dragged one" could not
  be built that way).

- **The overshoot pass of issue 0092 can delete the wire the user is dragging.** It trims a
  "new dangling stub in line with a continuation at a junction with one perpendicular wire",
  and it does not ask whose wire that is. A dragged wire with a free far end, next to a wire
  the old placement carried, is exactly that shape: a wire through a device pin, one side
  dragged farther than the other side is long, came back with the dragged side GONE (issue
  1741, row H4). When a row's wire set is short by one, read the trace for `overshoot: TRIM`.

- **`xschem netlist <file>` into a directory that cannot be made stops on modal boxes**
  (issue 1916): `set_netlist_dir` raises `tk_messageBox` from Tcl, twice, before the
  dispatcher's own `alert_`. Until issue 1916 `-noalert` kept none of the three away, and
  a suite sat on the first until `run_suites.sh` killed it at its timeout, with the last
  `ok:` line one band earlier. With `-noalert` there is no box now (the answer is `1`,
  and a sentence under `-messages`). Without it, and for every other caller of
  `set_netlist_dir` (Shift-N, Simulate, Waves), answer `tk_messageBox` and `alert_` for
  the row and count them, or use a directory that is there and read-only: that one
  reaches the netlister, which returns without a box. Without a display none is raised,
  so the stall is the display arm's.
- **Read the answer of a command on its failure road too** (issue 1916). `xschem netlist`
  into a directory that cannot be made answered rc 0 and the NAME of the netlist
  directory: the branch set no result there, so the answer was what the last Tcl call
  inside (`set_netlist_dir`) had left. A row that read only the return code was green.
- **A picture row holds the width the X server is given only at the zoom it was taken
  at** (issue 1916). `XLINEWIDTH` (`src/xschem.h`) reads `xctx->change_lw`: with the flag
  0 a line thinner than one pixel is given as width 0, with it 1 as width 1. A cure that
  held the flag at 0 around `change_linewidth(-1.)` was green on every picture row taken
  at a view close in, and changed pixels at the user's next redraw of a view far out.
  When a row guards how lines are drawn, take it once at a view where `xschem get
  line_width` is below 1 and once where it is 2 or more (the floor `xschem get min_lw`
  only shows from 2).
- **A row about what a command LEFT compares with what stood BEFORE the command, and reads
  it before anything in the suite zooms** (issue 1916). Row P of
  `test_walks_leave_window_1916` compared the window after the hierarchical print with a
  redraw after the print and was green while every line was drawn thicker than before it.
  And a picture row placed after a fixture row that called `xschem zoom_full` and
  `xschem set view` (the suite's `whole_sheet`) could not see a line width the walk had
  left in the GCs: any zoom computes the width again. Take the first snapshot before the
  command and the redraw's snapshot right after it; `xschem get line_width` and
  `xschem get min_lw` read the width and its floor without a display, the GCs only show
  in pixels.
- **A control row that asserts a defect turns red the day the defect is cured.** Band P of
  `test_ase_find_var_1909` held "`xschem list_hierarchy`, the same walk, moves the view,
  drops the selection ..." as the proof that its rows could fail; issue 1916 cured the walk
  and the row had to be turned round. When a row leans on another command's misbehaviour,
  say in the row which issue would end it, and grep the suites for the command's name
  before curing it.
- **A fixture schematic with no instance is loaded in symbol mode, and netlisting it stops
  on a question.** `load_schematic()` switches the netlisting mode for a sheet that has no
  instance; `ase::netlist` on it then pops "Please Set netlisting mode (Options menu)" and a
  suite sits there until its timeout, with the last `ok:` line two rows earlier (issue 1761,
  band `DW3`; `test_ase_core`'s round-trip fixture carries one label pin for the same
  reason). Give a fixture sheet one instance, resolved or not. A label symbol that does not
  resolve names no net: read the net's name off the wire (`xschem getprop wire 0 lab`)
  rather than predict it.

- **A viewer rebuild after traces were taken out must come while the strips are still
  the ones on screen, one for one.** `wviewer::view_map` gives each strip its own view by
  place only while the count is unchanged; once a strip was added or removed it matches by
  traces across the whole tab, and a strip of another subwindow that holds the same
  traces as an emptied one takes the emptied strip's view (issue 1765, rows PV5 and PV6;
  the defect issue 1733's review found). Rebuild inside the step that removes the traces,
  as `wviewer::clear_subwin` and `wviewer::owned_clear` do, and only then ready strips.

- **A step taken before a load must be taken back when the load reads nothing.** The
  first cut of issue 1765 renamed the viewer's data and pinned traces to the new name,
  then loaded; a load that read nothing left the rename standing, and the saved state
  named `<file>@held1` as its result. A release before a load had the mirror defect.
  Give the pair one settling step after the load (`wviewer::hold_settle`) and a row
  whose file cannot be read (RK17, RL11).
- **`my_snprintf()` has no `%%`.** It is the tree's own small formatter (`src/util.c`): a
  doubled percent sign ends the output there. Pass the sign as a `%s` argument
  (`sel_dim_toggle()`; row `T2` of `test_selection_dim_1769` reads the whole sentence).
- **`xschem print png|svg` of a selection prints the selection's area and drops the
  selection**; only Ctrl-* prints the window with the selection kept, and it asks for the
  file in a dialog (answer it by replacing `save_file_dialog` for the key press, row
  `X2`). **`xschem undo` after a wire cut does not repaint**: the cut's cue stays on the
  canvas until the next redraw, so load the fixture afresh before reading pixels.
- **A redraw started from the end of `xschem()` must run before the depth returns to 0.**
  `draw()` evaluates Tcl (a symbol's `tcleval()` text), that Tcl runs `xschem` commands,
  and each of them would otherwise reach the same line and start the redraw again
  (`sel_dim_sync()`, issue 1769: found as a suite that never ended, in the only-probes view).
- **Traces pointed at other data make "the same data" false.** A load of a file the
  window attached already is carried as the same data, view and all. After traces were
  moved from an earlier run's data onto that file, a strip zoomed in X kept the earlier
  run's Y window and its trace was off screen: drop the attach record with the move
  (`wviewer::hold_release`), and read the Y window the strip SHOWS, not only a fit made by
  the row (RK13: `rk_y` beside `rk_yfit`).

- **A fold of the viewer's strips made AFTER a model edit that renumbers traces writes the
  old numbers back.** `wviewer::capture_live_view_state` copies the bold trace and the
  selection from the rects into the model. `wviewer::hold_release` took a later version
  of a waveform out of the model (which renumbers the traces after it) and the load that
  follows folded the strips, still numbered the old way, over the result: the bold mark
  ended one trace off. Fold first, edit, and rebuild before anything folds again (issue
  1780, row `OV16`; `wviewer::delete_items` has always done it in that order).

- **Unloading a database by name can leave another one current.** `xschem raw clear <name>
  <type>` of a database that is not the current one moved the engine's current database
  (break `n13`: after it the viewer's plain traces drew from another file). Read the
  current database first and switch back to it (`wviewer::held_sweep`, row `OV18`).
- **`xschem raw value <name> -1` answers only after the operating point was annotated.**
  Point -1 is the one the annotation published; a raw file read by a suite that never
  annotated gives an empty string there, while point 0 holds the value. `opa::raw_value`
  reads -1 first and falls back to point 0 only when the result has a single point.
- **`xschem setprop instance` goes through the PDK's size limits.** Setting W and then nf
  on a MOS can move W: a width that was legal for the old finger count is raised for the
  new one. A row that compares against `xschem translate` after such a change must set
  the properties in an order every step allows, and read them back (row X6 of
  `test_opa_engine`).
- **`expr` around a formatted number undoes the format.** `[expr {$cond ? [fmt $x] : {}}]`
  turns `0.770` into `0.77`: the branch result is parsed as a number again. Return a
  formatted text with `if`, never through `expr` (`opa::cell`).
- **`format %.17g` of a whole-numbered double has no decimal point**, so a text built for
  `expr` from it divides as integers: `(3)/(2)` is 1. Use the string of
  `[expr {double($v)}]`, which reads `3.0` (row F3 of `test_opa_engine`).

- **Read a symbol's template through `slickprop::template_of <path>`, never with a regexp
  over the `.sym` file.** Inside the `K {}` block the file doubles every backslash, so an
  escaped quote in the template (`ad=\\"expr(...)\\"`, every MOSFET symbol has them) reads
  to a regexp as an escaped backslash followed by the closing quote: the match ends there
  and every token after it, `model=` included, is silently missing
  (`test_sky130_geometry_guards`, row T6 was red on all the MOSFETs for it).
- **Inside a braced block, a brace in a quoted string still counts.** A fixture line such
  as `"C {x} 0 0 0 0 {name=R1\n"` (an attribute brace left open on purpose) inside an
  `if {...} {...}` body leaves the whole body unclosed: xschem then stops with `Line No`
  at the `if`, and `info complete` of the file is 0. Write the brace `\{`
  (`test_sky130_geometry_cleanup`, row GC10).
- **A row about "after a preview of other files" needs a state that was never previewed.**
  Restoring a file to bytes an earlier row previewed brings that row's permission back with
  it (the utility's digest is of the bytes): the refusal under test then does not happen,
  and rightly (`test_sky130_geometry_cleanup`, row GC4).
- **`run_suites.sh` keeps no log.** To read a suite's `ok:` lines (did the display rows
  run, or skip?), run its script through `gated_xschem.sh` with the output in a file.
- **`xschem <command>` is dispatched by the command's first letter** into
  `xschem_cmds_<letter>` (`src/scheduler.c`). A branch written into another letter's
  function compiles, is never reached, and the command answers `invalid command`
  (measured 2026-12-03: `instname_hilighted` written beside `hilight_buried`). Call a new
  command once from a probe before building on it.
- **`xschem hilight_netname` does not recolour a net that is highlighted already**
  (the table is written with `XINSERT_NOREPLACE`). To change a colour take it off first
  (`xschem unhilight_netname -fast <net>`), then highlight (`ase::ui::dp_unqueue`).
- **An instance has two boxes, and `xschem instance_bbox` prints the larger one.** A
  click is tested against the box with the instance's texts; a rectangle that must hold
  an instance against the box without them (`inst[].xx1` and its three neighbours), which
  for a net label is the small square at the end of its name. So a box round the end of a
  wire holds the label on that end too (rows `E1`, `E4` of `test_sod_rect_1902`). A
  CROSSING rectangle takes a net label or a pin by its text as well since issue 1904
  (`inst_touched_by_rect()`), and a device still by its body only.
- **A generated drag that starts ON an object is a click on it, and the motion moves
  it.** A test rectangle must start on empty canvas: assert `xschem object_at` of the
  start point is empty, with the instance's box WITH its texts in mind (a point on a
  label's name is on the label). Row `F0b` of `test_select_label_text_1904`; its first
  form started one drag on the label's name and read the wreck of the next row.
- **A net label or a pin has a row of its own in the highlight table, behind two
  blanks** (`inst_hilight_hash_lookup`; any other instance behind one). It comes with its
  net's row and, since issue 1911, goes with it: until then `propagate_hilights()` left it
  when the net was unhighlighted, and `xschem get hilight_nets` answered 1 with nothing
  coloured. A row that reads "what the sheet shows" from `xschem hilight_snapshot` takes
  the net rows and the one-blank rows (`lit` of `test_sod_rect_toggle_1907`: a label's row
  says what its net's says); a row that claims NOTHING is highlighted reads the whole
  table and `xschem get hilight_nets` (rows `H1`, `H2` there).
- **A helper that resets the list a row is about to read hides what the row asks.** Row
  `H1b` of `test_sod_rect_toggle_1907` asked what the mode says at its entry and read the
  CIW list after `arm`, which empties it as its last statement: green on the base build,
  where the sentence is said. The helper now keeps what the entry said (`::armsaid`). Run a
  new row on the base build and read which rows stay GREEN there, not only that some fail.
- **A second mechanism can take over a row when the first is cured.** After
  `wviewer::plot_signals` learned to take out the strips it made, a wholly refused plot
  under multi-plot no longer reaches `wviewer::plot_undo_back`'s rebuild, so the row that
  held "the bold trace survives a refused plot" there (`V4`) stays green with the bold
  repair taken out. The repair got a row of its own on a path that still reaches it (`V9`:
  single-plot, the target moved onto an empty strip). Take each statement out by itself.
- **No command answers the colour an instance is drawn in.** `xschem instname_hilighted`
  reads the table, not the instance; `xschem select_hilight_net` returns at once when the
  engine says no highlight is present, and takes a `highlight=true` device for its net
  whether or not it is coloured. Read the SVG export (`xschem print svg <file>`): an
  instance in a highlight is drawn in that highlight's layer, so the count of elements of
  class `l<layer>` is what is on the sheet in that colour, with and without a display
  (`shown` in `test_own_hilight_stays_1918`). Give the highlights under test layers of
  their own (`-layer`): a style of the cursor resolves to a layer too, and the drill row
  of that suite found the drill's first style on the layer it had chosen.
- **A motion handed to `xschem callback` at the pixel of the motion before it is
  dropped**, so a rubber band keeps the end it had. Two rows that each start a wire and
  place it by clicks at the same two points store the wire in the first row only: in the
  second the rubber never left the start point and the click stores nothing (issue
  1923, band I; green alone, red in a loop). Take the pointer by way of a third point
  before the last click (`two_clicks` in `test_netlist_keeps_selection_1923`).
- **Shift-N, a click and a key can be driven without a display**: `xschem callback
  <canvas> 2|4|6 ...` runs the editor's handler under `--nogui` too, and
  `xschem new_schematic create` makes a second context there. A `skip:` line that says
  "a key needs a window" or "there is one window only" is to be measured before it is
  written (issue 1923: both were untrue, and two bands had no row on that arm).
- **A netlist marks every net with one connection, and a wire an earlier row drew is
  one.** Row `R6` of that suite expected the table to hold the one row under test after
  `xschem netlist` and found three more: the wires its undo rows had drawn in the air.
  Reload the fixture before a row that netlists and then reads the highlight table.
- **The alert of a missing schematic belongs to the netlisters only; the hierarchy list and
  the hierarchical print load a sheet only when its file is there.** A row that needs their
  alert gives them a schematic that exists and cannot be read (mode 0000, with a `skip:`
  when the file is readable all the same, as it is for root). And the print raises that
  alert twice, once per pass. Bands W and T of `test_netlist_holds_window_1924`.
- **`xschem undo` after a Delete brings the object back, not its selection.** A row that
  deletes "the user's selection" as its next action and undoes it must select again before
  the next row reads "the selection is as it was": that suite's first cut read thirty reds
  that were its own, and they looked like the product losing the selection.
- **A gesture made while a modal alert of the engine is up is made from a timer.** The
  command under test sits in the alert's `tkwait`; a poll started before it waits for the
  alert's button, makes the visit (a warp, a click, `focus -force` with the focus read
  back), prints the row about what is current THEN, and invokes the button. A row whose
  old-tree outcome is the death of the process is printed from that timer, before the
  button, or the old tree shows nothing at all (issue 1924).
- **A row that claims a visit reads where the hand is.** "The pointer is in the other
  window and nothing moved" passes just as well when the warp went nowhere: read `winfo
  containing` of the pointer, `[focus]`, the new size or the covered picture inside the
  same timer, and put it in the row (the verifier of issue 1924 found five rows without).
- **The count while an alert is up depends on who started the command**: 1 from a menu or
  a script, 2 from a key (`callback()` holds the window too). And the session window takes
  other lines than the one a row waits for (`window N activated: ...`): a wrapper of
  `ciw_echo` keeps the lines by their first word.
- **`xschem get semaphore` above 0 does not mean "a command is under way in this window".**
  It is up under every modal dialog and every foreground wait as well (`execute_wait`,
  `ase::wait`, a file dialog, the text dialog). A guard keyed on it catches all of them: the
  close pass of issue 1924 refused Quit during a foreground simulation that way, and its own
  rows could not see it, because each of them raised the count through a walk. A guard gets
  a row for the state it must NOT catch (row 32 of `test_netlist_holds_window_1924`), staged
  as the product reaches it; the walks have a mark of their own, `xschem get walk_hold`.
- **`xschem set modified 0` clears nothing and says nothing.** `xschem set` has no
  `modified`; the verb is `xschem set_modify 0`. A fixture proc that "clears the flag" with
  the first leaves the sheet modified: the next `xschem go_back` then stays where it is
  without a display (it would ask to save), and every row after it reads the wrong sheet
  (issue 1926: after a Delete and an Undo one level down, `up` did not move). Read
  `xschem get modified` back in the fixture leg.
- **A way back up to a sheet with unsaved edits loads its autosave file under that file's
  own name**, and gives the sheet its name back after. The check the engine runs after every
  load sees a root sheet of another name and clears the OP annotation switch (`xschem get
  annot_show` reads 0 after the user's own way back, with no walk at all). A trip that used
  to park the autosave never took that road; once it stopped parking it lost the switch
  (issue 1935, first cut). A row about a trip or a walk over an edited sheet reads the
  switch as well as the sheet (row A1 of `test_ase_netlist_in_block_unsaved_1935`).
- **Undo after a descend and a way back is empty.** A descend loads the block in full and
  that clears the undo history of the sheet it leaves. A row that wants "Undo brings the
  edit back" after a trip up and down cannot have it; it compares Undo and Redo with the
  same steps and no trip (rows T3 and O2 of the same suite).
- **An execution trace on `xschem` stages an error inside a walk and tells where the walk
  went, with nothing renamed.** An `enter` trace that raises on the n-th `descend` aborts
  that command with its error; a `leave` trace reads `xschem get sch_path` after each
  descend that answered 1. The list of paths tells a walk that ran over another sheet than
  the one on the screen: on the unrepaired walk of issue 1936 the second block came up
  twice, which no reading taken after the walk shows.
- **A sentence that names a cure gets a row that FOLLOWS the cure and reads the sheet and
  the files after it.** The close pass of issue 1935: a refusal rewritten to name a step
  the user could take ("switch the autosave on and press it again") sent the user into a
  path that lost the edit, and the only row on it read the sentence. One row per cure the
  product names, each order of the steps a user can take them in, followed to its end
  (band Q of `test_ase_netlist_in_block_unsaved_1935`, X1s of
  `test_walk_keeps_unsaved_edit_1936`). And a cure is measured before it is written: with
  the autosave off the user's own way up reads the saved sheet, so "go up and save it"
  loses the edit on the way. (True until issue 1951: the way up now reads the file this
  window wrote whatever the setting says, and a row that measured the old behaviour as its
  control, S4 of `test_ase_netlist_refused_in_edited_block_1937`, went red with the cure.
  A control that measures a defect is a row the cure of that defect must change.)
- **A refusal keyed on the modified flag catches every fixture that leaves a flagged sheet
  behind.** `test_traversal_flag_leak` calls `traversal` on an untitled sheet with one
  resistor, flagged, the autosave off; the first cut of issue 1936 refused it, though no
  walk can leave a sheet without a block. A refusal gets a row for the state it must NOT
  catch (row X5 of `test_walk_keeps_unsaved_edit_1936`), and the family's suites are run
  before the refusal's wording is settled.
- **A write that cannot succeed, for whoever runs the suite: a folder where the file should
  be.** A read-only file does not stop a privileged user, so a row on it needs a `skip:`
  arm (`file writable` after the `chmod`); a folder standing under the file's name cannot be
  opened for writing by anybody (bands D, Q and K of `test_autosave_write_checked_1952`).
  Remove the folder before any step that READS that name: a sheet loaded from a folder
  puts up a box on a display and the suite stalls there, on that arm only (the first cut of
  row K1 timed out on the display arm and passed without one).
- **The held status line is a seam of 255 characters** (`xschem get statusmsg`): a row that
  looks for the end of a long sentence there never finds it. Read the whole sentence where
  the product leaves it whole (`::descend_refused_msg`, the Command window's text). And the
  line on screen holds far less than the seam: at the editor's own window width it has 677
  pixels, 94 characters of the first cut's sentence, which ended in the middle of its first
  way out. A sentence for that line is written short, the way out first, and a row measures it
  in pixels with the line's own font (`font measure [.statusbar.1 cget -font] ...` against
  `winfo width .statusbar.1` at `winfo reqwidth .`: rows P1 of
  `test_descend_refused_without_autosave_1951` and `test_autosave_write_checked_1952`), on
  both screen sizes. Counting characters measured nothing: the font is proportional.
- **`xschem get statusmsg` is the LAST sentence that window was given, also one of an earlier
  row.** A row that says "the line says nothing of X after this step" is red or green by what
  a group before it left there, in that window and in every other tab. Give the line a
  sentence of the row's own first (`xschem statusmsg -hold {...}`) and compare the whole text
  after the step, or ask the Command window's record of this step alone (rows R3 and T1 of
  `test_short_form_after_yes_2038` were first written the other way and were red on the new
  code for an earlier row's sentence).
- **A row that reads the status line after a step selects with `fast`.** `xschem select
  instance <n>` writes the selection's readout into the status line as soon as the time of a
  held line is over, so a row "the line still reads X after the edit", or "the line is empty
  now", is decided by how long the machine took between the sentence and the edit. `xschem
  select instance <n> fast` writes nothing there, and neither do `xschem delete`, `xschem
  unselect_all`, `xschem save` and `xschem set_modify 0` (the helpers `del` and `godown` of
  `test_refusal_line_comes_down_2174`).
- **`xschem new_schematic destroy <tab>` closes a tab only while that tab is the one in
  front.** Asked for the tab in front it closes it and answers 0; asked for a tab that is
  not in front it closes nothing and answers 1 (`destroy_tab()`: "must be in this tab to
  destroy", said at debug level only). So a row that switches to another tab and then
  "closes" the first one closes nothing, and whatever it then asserts about a closed tab is
  about an open one; the answer is no proof either way for a row that does not know which
  tab was in front. Close the tab while it is current and read `xschem get ntabs` after it
  (row G3 of
  `test_descend_form_marks_refused_file_2037` was first written the other way and was red on
  the new code).
- **A structural row can pin, by count, the very spelling a later answer of the user
  changes.** Row E6 of `test_descend_doors_1228` counts the walks that use the bare `xschem
  descend`; giving a walk another form of the verb reddens it in a suite far from the
  change. Before a walk or a door gets another spelling, grep `tests/headless` for the old
  one in a `dd_count`, and change the row with its reason in the same change.
- **A way out is named per case, and each case gets a row that follows it AND a control that
  shows the plain one failing there.** The first cut named File > Save in every refusal; on a
  sheet that is read-only in the editor it answers `schematic is read-only`, in a folder that
  cannot be written `file opening for write failed!` (and on a display that is the editor's
  alert box: a suite that saves there stalls unless it answers `.alert.b1` through
  `test_dialog_answer`; the first cut of row U5 timed out on the display arm only). Rows R3,
  R4, R6 and U5, U7, U8 of the two suites.
- **`xschem apply_properties` reads the form's Symbol field from the Tcl global `symbol`.** A
  row that calls the property form's door directly without setting it (`set ::symbol
  <lib>/<cell>`, with `no_change_attrs` and `user_wants_copy_cell` 0) gets an instance whose
  symbol is missing: the attribute reads right and the export draws `---MISSING SYMBOL---`
  (row UT6b of `test_unworked_text_said_1972`, issue 1972).
- **An export read right after `xschem apply_properties` lacks the edited instance's texts**
  until `xschem unselect_all` (the property form's door leaves the instance in a state the
  export skips; a selection alone changes nothing, and it is the same before issue 1972, an
  older defect of the product listed in that issue's Open list). A row that reads the SVG after
  that door unselects first (`ut_paint` of `test_unworked_text_said_1972`).
- **A row with a brace in a value needs three backslashes in a double-quoted Tcl string**
  (`"m=2*\\\{N"` writes the file's `\{`): with two, the brace counts for the enclosing
  `if {[catch {` block and the suite does not parse (`missing close-brace` at the `source`,
  no row runs). `info complete` on the file's text shows it before the run.
- **A row that reads where the next piece of wire starts must turn a corner.** With
  `autotrim_wires` on (the user's form) two pieces in one line are merged into one wire at the
  click, so `{700 -300 700 -200}` then `{700 -200 700 -100}` reads as one wire from -300 to
  -100, the same whether the second piece started at the right point or not. And a list of
  wire coordinates sorted with `lsort` is sorted as text (`-200` before `-300`): compare the
  whole sorted list, never `lindex ... end` (rows W-14 of `test_u_steps_a_wire_run_2007`,
  issue 2007).
- **`xschem select instance` alone leaves the editor's selection list not rebuilt**: an
  `unselect_all()` that follows without a query in between finds "nothing selected" and
  leaves the objects selected. A row about what a key does to the selection selects with a
  click, as a hand does: row K1 of `test_u_steps_a_wire_run_2007`, written with `xschem
  select instance`, was green on the code before its repair (issue 2007).
- **`return` inside a probe's `after` script that is wrapped in `catch` reads as an error**
  (code 2) with an empty message and whatever `$::errorInfo` held before: a probe said
  `PROBE-ERR` with a git message of an earlier, caught call of the product. Set a flag instead
  of returning (the rehearsal probe of issue 2005).
- **`xschem setprop` answers the instance's name and sets nothing for a value the symbol's
  own check refuses, once that check is loaded.** For a sky130 resistor `xschem setprop
  instance R ns "3\}"` sets the stray brace before the first netlist of the session and leaves
  `ns` as it was after it (the resistors' check is read at the first netlist), with nothing
  said and no error. A row that needs such a value takes it from the sheet's FILE, and reads
  the attribute back (`xschem getprop`) before it goes on (rows R1 and R6 of
  `test_netlist_lacks_said_at_run_end_2011`, issue 2011).
- **At the end of an ASE-L run that ended well the design's tab is in front**, whatever tab
  was: `ase::ui::annot_refresh_after_run` goes to the design's tab with a drawing switch and
  back to where the editor was, and with the editor on a window of its own (the Waveforms
  window) the main window stays on the design. A row about "another tab in view at the
  run's end" ends its run with a failure (`exit 3` of the stand-in) or a Stop, or it reads
  the design's tab without knowing it (`xschem get drw_front_win` says which tab the window
  shows; rows T1a to T1c of `test_netlist_lacks_said_at_run_end_2011`).
- **`xschem selected_set` answers a list**: one selected block reads `{x1}` when it is put
  into another list, and a row that compares it with `x1` is red on both codes. Take
  `[lindex [xschem selected_set] 0]` (rows A2 and A6 of
  `test_refusal_before_already_open_2075`).
- **A second tab on the SAME sheet without a display** is made with `xschem new_schematic
  create noconfirm <file>`: with an empty second word the editor goes to the tab that shows
  the sheet instead (there is no box to ask). Rows of two tabs on one bench then run on
  both arms (`test_one_set_of_words_second_tab_2076`).
- **A suite loads its scratch sheets with the plain `xschem load <file>`, not `xschem load
  -gui`.** `-gui` is the asking form (it asks about a modified sheet and warns for a file
  that is already open), so on the display arm a suite that loads one scratch sheet after
  another with it stands at a box until the launcher's timeout, with no output to read (the
  first cut of `test_one_level_netlist_says_it_2094`, issue 2094: `TIMEOUT` after 200 s on
  the display arm, green without a display).

- **A move that was given up leaves its last pointer place behind, and a row that repeats
  one gesture loses its live step** (issue 2113). `move_objects()` makes a live step only
  when the pointer's grid point is another one than at the step before (`x2`, `y2`), and
  neither Escape nor a door's give-up clears those. A helper `click, m, hover P` run a second
  time in one session, after the first move was given up at P, starts a move that is under
  way and does not follow: the sheet reads as drawn and every "it was given up, the sheet is
  as drawn" row after it passes with nothing to give back. Move the pointer in two steps
  (`hover Q ; hover P`) and keep the leg that says the sheet was NOT the one drawn in
  mid-move (rows `.0` of `test_move_given_up_at_quit_and_way_up_2113`: the leg was red on
  the first run of the suite, on every case but the first).
- **A door pressed by a script is not asked what a hand is asked, and the row then reads
  the script's road** (the join J_HAND of the eleventh round). Issue 2096's question
  (`Another tab or window of this xschem has saved ...`) comes only for a hand: a row that
  called `quit_xschem` from the suite got no question, the `Yes` wrote over the other tab's
  save, and the row was red for a fault of its own. Press as a hand (`::cli_opt_pipe 0`
  and `typed_mark_on` / `typed_mark_off` around the door: `hand` in the suites of issues
  2096 to 2098, row J8 of `test_move_given_up_at_quit_and_way_up_2113`).
- **A click's `xschem select_at` line is written into the session log when the NEXT line is
  written**, so "the lines the door's press gained" holds the line of a click made before
  the door. A row that compares a press with and without a move in hand (the move begins
  with a click) leaves that line out (rows J5, J6 of the same suite).
- **A plain move changes no stored place before its end**: with fluid editing off
  (`quit_road_lib.tcl`'s fixture, the stock settings) `xschem instance_coord` reads the old
  place in mid-move, so "the device is displaced" cannot be read there and "it is in its
  place" proves nothing. Read `ui_state` for "in hand" (bit 32), and use the settings of
  the user's form (`user_settings`, `in_hand_keys_2005.tcl`) where the displaced sheet
  matters (the file of a `Yes`, an autosave file).
- **An armed state is not a thing in hand.** `ui_state` says that a move or a placement is
  under way, not that anything was placed: a command that places nothing can start the move
  on what was already selected, and a row that reads `([xschem get ui_state] & ~8) != 0` as
  "something came in hand" is green on exactly that fault (issue 2384; row C5 of
  `test_doors_write_their_line_2359` stood on it). For a thing a command PLACES, measure the
  thing: the sheet gained the instance, it is the symbol asked for, it and nothing more is
  selected, and after the abort the sheet holds what it held (`t_took` there). A row's own
  library path decides whether the symbol is found at all: say which case the row is.
- **A file count is derived from a control save, not from the file before plus the edit.**
  A save writes the wires as it coalesces them, so the cell file after "an edit and a save"
  need not hold one line more than the file a row started from, nor as many as the sheet
  in memory has wires (row V2 of `test_drag_abort_backup_1716` was red twice that way).
  Save the sheet as drawn with the same edit and nothing in hand first, and compare.

- **"One more device" does not say where it is.** A copy that was put down ON the device it
  was copied from counts as one more instance, and a row that counted instances was green
  on the code with the defect (row F3 of `test_move_given_up_at_quit_and_way_up_2113`, first
  form). Read the place of the thing a gesture made, not only that it was made.
- **A source put back with `cp -p` is not rebuilt.** To see new rows red on the code before
  a cure, the cure was switched off in `src/callback.c`, the binary built and the rows run;
  the file was then put back from a copy made with `cp -p`, whose date is older than the
  object just built, so `make` did nothing and the next runs were still of the binary
  without the cure (the first sign: rows of the cure red in a run that was meant to be
  green). Put a file back with plain `cp`, or `touch` it, and see its name in the `make`
  output before any run that is meant as evidence.
- **A stand-in for `tk_messageBox` is how a row answers the engine's own box** (`<cell>:
  UNSAVED data: want to exit?` of `xschem exit`): it is asked through Tcl, so the row counts
  the calls and answers `ok` or `cancel`; the stand-in for `ask_save` does not see it (rows
  T1 to T7 of `test_move_given_up_at_quit_and_way_up_2113`).
- **A stand-in for a form proc must CHANGE what the engine reads back, not only return
  nothing** (issue 2078, later lines). `tclgetvar()` of a variable that is not there leaves
  `can't read "<name>": no such variable` as the interpreter's result, and C code that reads
  `tclresult()` after it takes that message for a value: a first cut that made the read of
  `tctx::rcode` safe through `tclgetvar()` lived, and wrote the stand-in's text into the
  instance. Row X2078-1 saw it only because its stand-in sets `tctx::retval` to another text
  and the row reads the instance, the undo position and the edited mark afterwards.
  **And try the stand-in in both shapes**: on the instance's editor road the engine takes
  what the proc ANSWERED (`edit_symbol_property()`), so a proc ending with a bare `return`
  and one whose last command answers something (`append`, `set`) are two different cases;
  the first row had only the first shape and was green for less than its name. A token the
  engine wrote is read back by its name (`xschem getprop instance $i <token>`), not by a
  pattern over the whole text: the engine puts it on a line of its own.
- **An instance's box includes its texts, and their extent follows the font and the arm**
  (issue 2162): the box of a resistor read one width on `--nogui` and another with a display.
  A row about "a place beside the instance" stands on the edges the symbol's own lines give.
- **`xschem get mousex_snap` can read `-0`**: compare numbers, not strings.
- **`xschem object_at x y` on a curve (a polygon with `bezier=true`) reads the POINTER for the
  curve's control points, not x and y** (`find_closest_bezier()`, src/findnet.c; with a
  crosshair that stands for the pointer it reads the place asked, issue 2162): while the
  pointer rests on a control point every `object_at` answers the curve. Move the pointer away
  before a row reads other places (the `motion 50 60` after row Q1).
- **An arc's grabbed end turns by the DIRECTION of the drag, not to the pointer** (`move.c`,
  the `SELECTED2` and `SELECTED3` arms of the arc): a row that expects the end to be where
  the pointer went is wrong. Read which angles of the arc's own circle the arc covers before
  and after, and that it is not where a whole move would put it (row E7, proc `arc_cover`).
  And a press a hair below an arc's start (outside its angles) does not take the arc at all.
- **Under a profile with the crosshair, a place "three units inside the box" is two places**
  (issue 2162; row GQ4 of `test_dblclick_connected_grow`, red on the display arm alone): the
  arrow was in a label's box, its snap point 2 units outside it and within the pick distance
  of the wire the label sits on. The click took the wire (it always read the crosshair) and
  the double click grew from the label (it read the arrow) until both read the crosshair. A
  row that means "on this object" under such a profile asserts the object at the place AND
  at its snap point, and stands on a snap point when it can (LF16 of that suite).
- **The nearest-pin search (`find_closest_net_or_symbol_pin()`) offers only what is IN VIEW,
  and the second end of a wire only when its first end is in view too** (issue 2162, rows W1
  and W2 as first written): a row about a snapped wire or the Shift-moved crosshair stands on
  two PINS, in a view set with `xschem zoom_box` that holds both.
- **A step that xschem pipes its netlist through can spin, and then `xschem netlist` never
  comes back** (issue 2175: `src/flatten.awk` on a parameter handed down under its own name).
  That is a blocking `exec`: the suite's watchdog cannot end it, and the launcher's timeout
  ends the suite with no row to read. A row about such a step keeps the text xschem hands to
  it (a wrapper around proc `netlist` that copies its `source_file`), runs the step on it by
  hand under `timeout` as a row of its own (cut = `DOES NOT END`), and asks xschem's own
  Netlist only where that ended (`test_flat_netlist_param_scan_2175`, rows D).
- **A copy of a symbol can hang on files that are no symbol of the sheet** (issue 2176): a
  sheet placed as a symbol takes its pin order from the cell's `.sym`, a symbol file that
  places symbols takes each one's type from that symbol's file. A row about "the symbol saved
  elsewhere" tries the cell placed ONLY as its sheet too, and compares the whole netlist
  with the one a fresh read gives (the bench loaded anew), on four roads: the undo on disk
  and in memory, a whole netlist and a netlist of one level.
- **A step that can write without end gets its output cut as well as its time** (issue 2175,
  a subcircuit that places itself: gigabytes in seconds). `timeout` alone lets a broken limit
  fill the scratch folder before it ends the run: pipe the step through `head -c` and name the
  outcome (`GREW PAST 2 MB`), and ask xschem's own Netlist only where the bounded run ended
  small (`test_flat_netlist_param_scan_2175`, rows R5, R6, P2).
- **A line a netlist step adds to a SPICE file holds no quote and no brace**: `src/break.awk`
  turns a switch at each `'`, `{` and `}` for the rest of the file. And what such a step writes
  on its error output makes Tcl's `exec` raise though the file is written: proc `netlist`
  takes the lines that begin with `flat netlist: ` for the designer and raises for the rest.
- **The error output of a step, merged into its text (`2>@1`, `2>&1`), lands in the middle of
  a line once the text is longer than the step's output buffer** (issue 2247, measured on the
  flat netlist of the tree's bench `tb_bandgap`, the three awk steps by hand with `2>&1` on the
  flatten step: the sentence of the step stood inside a line, behind its first words
  `*--------BEGI`, under `gawk` and `mawk` alike; with the step's first words of that issue it
  stood inside a device's line, behind `AD='INT((1`. Where it lands moves with every byte the
  step writes ahead of it; a short deck's text is written whole after it). A row that reads a
  long output line by line, or compares it with a control, takes the error output apart
  (`2> file`: `f_run_sep` of `test_flat_netlist_param_scan_2175`, rows E3 and E4).
- **A row that pins a sentence as SAID is a claim that the product is wrong there: measure the
  place on the simulator when the row is written** (issue 2247: row `A2247-H3` pinned a comment
  line on `XM1 A B PDKFET W=W AD={W*2}`, a line that stays in the flat netlist; both simulators
  read `W` in `AD` as that line's own field, so the flat netlist was right and the row held a
  false alarm in place until a second reader simulated it). A row for a sentence has a twin
  that reads the place where the sentence must NOT be said, and both are judged by a figure, not
  by the text.
- **A deck handed to ONE step of a pipe is not the text the product hands that step**
  (issue 2247: `src/spice.awk`, the step ahead of the flatten step, takes ` m=<number>` off a
  `.subckt` line and `m=1` off the end of any line; a deck with `.subckt blk A B RV=1k M=1`
  went into the flatten step alone with a parameter `M` and through the product's pipe without
  one, and the two said different things). Measure a claim about a block's parameters through
  all the steps (`awk -f spice.awk -- deck | awk -f flatten.awk`), and say in the row which
  road it takes.
- **A row written to hold on both sides of a coming change proves nothing about the change**
  (issue 2247: row `A2247-H8` took "the name is left and said" OR "the value is put in", so that
  the first half of the work could land alone; it was green before and after the line that puts
  the value in). Make such a row strict in the very change it waited for, and see it red on the
  code before.
- **A control copy of the old code compares "the same bytes" only until the tree means to change
  a line** (issue 2247: every sheet of the library against a copy of the step that holds the old
  search; the new rule for the last word of a line makes some sheets differ on purpose). Do not
  loosen the comparison to "differs somewhere": say WHICH difference is meant (the same head, the
  control's last word a plain name, the tree's another text), count those sheets in a row of
  their own with two named ones, and keep every other difference red.
- **A text that LOOKS bracketed is not one the simulator reads as bracketed: a row for a value
  put into a netlist is judged by the figure, flat against hierarchical** (issue 2247: the
  rows for a name that ends a field handed down a number and read the text; with `{G*2}` the
  step wrote `I=V(N,0)/{G*2}`, and both simulators read braces and quotes inside an expression
  as nothing, `V(N,0)/G*2`: 0.75 V for 3 V; a second reader simulated it). Give each form of value (a number, a name, braces, quotes, a sum with nothing around
  it, a sign) to each place (the end, the middle, in quotes, in braces, a list of points) and
  run both netlists; a text row beside the figure says WHICH text is meant.
- **A deck run by a simulator "as it is written" has a title line, and a helper that picks the
  lines that HOLD a word picks the step's comment lines about that word too** (issue 2287).
  The first line of a netlist is its title, whatever it holds: a row for text ahead of the
  top cell that began its deck with `.param RK=3k` made the HIERARCHICAL side lose the line
  (red for a reason that was not the product's); xschem writes `** sch_path:` first, and so
  does the deck. And a row that read "the lines with `.MODEL`" counted the comment line
  `** flat netlist: the line .MODEL inside ...`: such rows read the lines that BEGIN with
  the word.
- **A rule about "the top cell" or "what stands outside the cells" is run over every kept
  netlist text, and every changed line is put in a kind by a script** (issue 2287: 403 texts).
  No deck of mine had a cell called like the top sheet; four kept texts did, and their flat
  netlist had been another cell's all along. The kind nobody expected is the one to read by
  hand: the first sorting script called tens of thousands of lines "other", and nearly all were the top
  cell that changed and a comparison that did not join `+` lines as the step does.
- **A row that says a netlist line "is right" is asked of a simulator, not of the text**
  (issue 2289): a row of this suite's family held `R1_X1 N 0 R=3K+2K` as the right line for
  `R=RV+RW` handed 3k and 2k. Both simulators read that line as 2K (2 V for the hierarchical
  netlist's 5 V) and said nothing. Give such a row a twin that runs the deck both ways and
  compares the figure (`s_fig` in `test_flat_netlist_outside_cells_2287.tcl`).
- **A row for "this line is left out because the text stands there already" needs the shapes
  where the same text is two lines** (issue 2288): the row held one block placed twice and
  was green while the same `.model` line under two `.if` sections lost its second copy (1 V
  for 5 V, nothing said). Give it the twins: the text under two conditions, twice in one cell,
  twice at the top level, and say in the row WHO wrote it first (another instance). A row
  about a keyword also takes the spelling with nothing behind the word (`.if(a==1)`): a test
  of the first word alone misses it.
- **A sentence of the kind "two cells set one name" is asked of a cell the sheet does not
  place** (issue 2288): a netlist text can hold a cell that no line places (the library's
  `ngspice/buck_boost` does), and that sheet said a clash at every flat netlist for a cell
  its flat netlist never holds. Count what the output will hold, not what the input holds.
- **A cost of a millisecond or two is counted, not timed, on this machine**: the wall clock of
  one netlist moved by 40 % between two runs of the same build (another session's load). Wrap
  the Tcl proc the code asks (`abs_sym_path`) and compare the COUNT of its calls on the two
  builds; the cost of one call comes from the same wrapper (rulings12_F1 R3).
- **`xschem new_schematic create {} <file>` asks `Already open` of a script too** where
  another tab shows the sheet (issue 2171, finding F2 of its receipt, older): a replayed
  log that holds that line stands at the box unless the suite answers it, and a row that
  counts questions counts this one.
- **A tab that is busy cannot be left by `xschem new_schematic switch`** (`switch_tab()`
  returns at once while the tab in front carries a busy count; the join of issues 2172 and
  2174, row `D2172-J4` as first written: six presses "in two tabs" were all made in one).
  Two tabs are busy at once only on the road of issue 2078: `xschem new_schematic create`
  while the first is busy. Assert the tab in front after every switch a row depends on.
- **A window that becomes free takes the line of issue 2172 down at once, and the readout
  then writes** (row `D2172-J5`): after a key's handler has ended on a display the status
  line reads the pointer's readout, not an empty line. Assert that the refusal is GONE
  (`string match {Not going down*}`), not that the line is empty; without a display, and
  after `xschem wait_unmark`, it is empty.
- **A name that starts with `~` is a home folder to `file tail`, `file dirname`, `file
  normalize` and `file join`** (Tcl 8.6; issue 2191): `file tail ~x` raises `user "x" doesn't
  exist`, `file join $dir ~x` answers `~x` alone, `file tail /dir/~x` answers `./~x`. `file
  exists` and `file isdirectory` do not raise. A name read from a folder (`glob -tails`) gets
  `./` in front before such a command, or is joined by hand (`$dir/$name`). A fixture writes
  such a file as `[file join $dir ./$name]`.
- **A second xschem "as a makefile starts it" is `exec ... < /dev/null > out 2> err` with NO
  `--pipe`** (issues 2189, 2190): xschem off the foreground of a terminal sends its standard
  output and error to nowhere (`main()`), so a row that reads the child's standard error with
  `--pipe` reads a form a makefile never has. Drive both forms. The exit status is the
  child's own (`CHILDSTATUS`, with `timeout <n>` in front: 124 is "did not end"); a row
  whose red is a start that never ends costs its whole limit on the code before, so give the
  red-first run a long `SUITE_TIMEOUT`. A session that must stay (no `-q`) is ended by the
  start line's own `--command {after 1500 {exit 7}}`: the code 7 proves the session went on.
- **`xschem hover` can answer a PIN** (issue 2223): with `en_pin_select` on, in the intuitive
  interface, with the object under the action position not selected, no persistent wire
  tool resting (`persistent_command` with `xschem get last_command` not 0) and no command
  mode holding the canvas's press (`cmdmode::holds .drw <ButtonPress-1>`), the outline is on
  the pin a plain press would take (`type pin index <instance> layer <pin>`), not on the
  object. A row that compares `xschem hover` with `xschem object_at` at the same place
  either switches `en_pin_select` off (the rows H of `test_action_pos_2162` do) or expects
  the pin where `xschem pin_at` at `xschem get action_pos` answers one (row H8 of
  `test_hover_pin_release_2223`). A drag row there gives the gesture up
  (`xschem abort_operation`) BEFORE its release: a drag from a pin leaves a wire otherwise,
  and "undo if modified" takes a fixture step back when the flag was never cleared.
- **`xschem hover` can answer a wire's END** (issue 2330): where a plain press would begin a
  wire from a wire's end (the snap point on an end of a wire that is not selected, no pin
  answering there, the intuitive interface, a window that can be edited; with fluid editing
  on not a FREE end under the grab's handle) the outline is `type wire_end index <wire> layer
  <1|2>`, not the wire. A row that expects `wire#<n>` from `xschem hover` at a corner, a T or
  a wire's end on a pin with pin selection off reads the end now; a wire's middle and a free
  end are as before. A click there selects nothing and leaves a wire in hand: a row that
  walks clicks gives the wire up (`xschem abort_operation`, twice where
  `persistent_command` is on) before it reads the next place. **With `cadence_compat` and
  `persistent_command` both off the RELEASE at the press's place gives that wire up**, so a
  row there reads `ui_state` after the PRESS, not after the click (rows `N2162-H7`,
  `C2330-N6`). And **`xschem wire` tidies as
  it stores while `autotrim_wires` is on, and `set ::cadence_compat 1` switches that on**:
  two wires in one line stored one after the other are merged, the third wire of a T splits
  them again, and the list comes out in another ORDER (measured: `{300 0 400 0} {400 0 500 0}
  {400 0 400 100}` with it off, `{400 0 500 0} {400 0 400 100} {300 0 400 0}` with it on). A
  fixture built before the suite's settings and built AGAIN after them has two orders:
  compare wire lists sorted, and name a wire by its place, never by its index, after a
  rebuild (row P9 of `test_hover_wire_end_2330`).
- **In the Waveform Viewer a right-button box in one strip moves the X of EVERY strip of
  its sub-window** (the strips of a sub-window show one X; only the Y is the strip's own).
  A row that zooms one strip and then expects "the untouched strip" on the whole run reads
  the box's X there, and after a longer run a Y fitted over that window (rows NA2221-Z1
  and NA2222-U3 of issues 2221 and 2222 were written so and were red on the repaired code).
  Compare with the same road without the action under test (`seen1 eq seen0`), as row
  `N2161-S ...A STRIP SOMEBODY ZOOMED` does. And **the windows a strip stores are written
  by more commands than the one under test**: a strip or a waveform moved and a split
  store every strip's X and Y (issue 2221, Open 1; a marker placed did too until that
  issue's repair pass), so read `stored` before the action as well as after it.
- **A window that is CARRIED from one rebuild to the next, and not stored, lasts only as
  long as every rebuild carries it.** A row that reads it right after the command proves
  nothing about the designer's next action. The strip a delete empties (issue 2221) kept
  its X after the delete and lost it at the Shared X tick and at `u`, each of which hands
  the first strip's X to the others and takes away what a strip carried when the first
  names none; a right-button box drawn in it then sent every strip a thousand times off
  the data. Try the tick, `u`, `U`, a second tab and back, and a box in THAT strip (rows
  NA2221-D3, D3b, D3c, D7, D7b), and check that every X drawn lies inside the data.
  And the doors that rebuild from the model ALONE carry nothing by design: another result
  from the results bar, `wviewer::display_raw`, a state saved and loaded, the window closed
  and restored (band NA2221-X; the closing reader found the four of them unheld).
- **Which of two key sequences Tk runs is not one order, and a row that binds sequences
  again changes it.** Of two matching sequences neither of which names all the other's
  modifiers, the one bound LATER wins; so a sequence naming four modifiers lost to one
  naming three that was bound after it, and only a sequence that names ALL the modifiers
  of the press is safe. A row that binds the product's sequences again (to try a settings
  file's own binding) makes them the newer ones for every row after it: the row for
  Ctrl-Alt-Shift-D with Caps Lock and Mod4 was green on the faulty code when it stood
  after such a band and red when it stood before it (issue 2222, band NA2222-F before
  band NA2222-C). With Shift and Caps Lock both in the state a generated press delivers
  the SMALL letter: bind `-Key-d`, and print `%K` before believing a sequence.

- **An empty text to `xschem statusmsg` clears nothing** (2026-12-14, issue 2265). `xschem statusmsg {}` releases
  the line's hold and returns at the top of `statusmsg()` (`src/scheduler.c`): the record and the label keep their
  words. To clear the line write one blank (`xschem statusmsg { }`) or give no text. A row that reads "the status
  line no longer reads the line" after such a clear passes whenever another writer comes next (a readout, a
  selection's line) and is red when none does: row `C7-2265` was, once, in the display lane of a whole run, and
  passed 8 times of 8 alone. Assert the clear itself with nothing between (row `D1-2265`).
- **`xschem instance_at` at a fixed sheet point is a figure of one view** (2026-12-14, issue 2275). Its answer
  follows the zoom at which the symbols' boxes were last measured (`xschem update_all_sym_bboxes`): on the shipped
  `cmos_inv.sch` the point `180 -200` answered `R1` at five zooms and `M1` at four, the point `175.175 -199.612`
  `M1` at all nine. Row `K13b` of `test_rdw_window_1245` asserted `R1` and was red in the display lane of a whole
  run (its view there was not read; alone, at the window's starting size, it passed). Find the point at run
  time (the row's own pair is), or read a fixed point without asserting it.
- **"This is the only tab" is not a count of places** (2026-12-14, issue 2292). With a Waveform Viewer window
  beside the one tab the engine counts two places, so a test by the count took Ctrl-w and the tab menu's
  `Close tab` down the road of a tab among others, and the key wrote no line to the session log. Ask the engine
  what the close would do (`xschem get close_ends`) and tell a viewer's place by `window_is_viewer`
  (`one_tab_stands`, `src/xschem.tcl`). A Waveform Viewer window beside the sheet is the user's common state:
  drive every row about tabs, closes and the session log with one open too. Row `WA2194-R4` of
  `test_ase_run_entries_write_run_line_2194` had been green only because the door wrote nothing: a row that
  reads "the log ends with X" after a door also asserts that the door's own line is there.

### Doors, the session log and a child xschem (issue 2359)

- **A session whose log a row reads is a child xschem with a log of its own**:
  `[info nameofexecutable] --nogui --pipe -q --logdir <a folder of the suite's scratch> --script
  [info script]`, its part chosen by a variable of the environment. A run with no display opens
  no session log without `--logdir`. The child that is given the log again runs with `--nolog`
  and prints where it ended (the window in front, the sheet, the level, read-only, `llength
  [xschem windows]`); the row compares that line.
- **With no display `xschem new_schematic destroy <window>` closes nothing and answers 1**, and
  **a read-only window ignores `xschem set_modify 1`**: a child that opened a window ends with
  `exit`, it does not tidy up first.
- **`xschem log_action -reset` and `-emitted` are a promise that a wrapper's line follows.** The
  engine takes a start made between the two for a start that has the wrapper's line (issue
  2303). A door that may end with NO line of its own (the palette's run, issue 2359) does not
  ask them: it reads what the log's file gained since the command began, as
  `settings_by_hand_end` does.
- **A door that did nothing tells only the wrappers it knows.** `door_press_declined` and
  `tab_made_none` (`src/xschem.tcl`) find their wrapper with `door_press_wrapper`: a typed
  line or a menu's pick. A door of another kind that writes a line after the fact (the
  palette) hears nothing from them: at a full house `Create new window/tab` said its sentence
  and the palette's first cut wrote the live line, which stops a replay. Such a door reads
  the count `::door_did_nothing` before and after (`door_did_nothing_note`; row C9-2359, which
  fills the house with `xschem new_schematic create` until the count of `xschem windows`
  stops growing) and leaves `# declined: <command>` where it moved. `tab_made_none` calls
  `door_press_declined` too, so with the count taken out of one of the two a full house of
  tabs turns no row: the row for `door_press_declined` alone goes through a door that refuses
  by its own sentence (`open_sub_schematic` at a full house, row C10-2359).
- **A script's `xschem wire <x1> <y1> <x2> <y2>` writes no line into the session log; a wire
  drawn through the engine's own events does**, with no display too: `xschem callback <win> 6
  <x> <y> 0 0 0 0` (the pointer), `2 <x> <y> 119 0 0 0` (the key `w`), `4 <x> <y> 0 1 0 0` (a
  click), `2 <x> <y> 65307 0 0 0` (Escape). A row about work drawn after going back to a
  window, and its replay, draws it that way (`c_wire` of the suite of issue 2359).
- **A child that reads a file of the tree is mutated in the file.** The children of that suite
  run `[info script]` and source `utils/cadence_nav.tcl` themselves: a proc redefined by a
  script that then sources the suite never reaches them, and a binary of another commit run on
  this tree's suite reads this tree's key file. Keep a copy, change the file, run, put it back
  and `cmp`.
- **After a question box is answered, the window the key was pressed in MAY be in front again
  when the door's command is back**, though the door made a new window (met in one session by
  real keys on 19 December 2026, at `Already open`; in five other sessions by real keys, and
  in the row that answers the same box through `test_dialog_answer`, the new window was in
  front). A cure that reads `xschem get current_win_path` is right in the second state only.
  Find a window a door made by its path (`xschem windows` before and after), and hold that by
  a row that makes the first state by hand (the window made, `xschem new_schematic switch`
  back, then the door's last step: row N6-2359).
- **A probe's box answerer that invokes a button of `tk_messageBox` and then destroys the box
  can turn OK into Cancel** (met on 19 December 2026 at the question `Already open`: with the
  destroy the door did what it does at Cancel, without it what it does at OK; the cause was
  not read). Invoke the button and leave the box to close itself.
- **A replay that stops says its sentence in the Command window and nowhere a child can read
  it otherwise**: with a display and no Command window up, `ciw_echo` writes nothing and
  `replay_action_log_run` only answers 0. A child that is given a log on a display calls
  `ciw_create` first and prints the text of `.ciw.l.t` (rows W2-2359, W3-2359).
- **`wave_xy_lib.tcl` has a `check` and counters of its own.** A suite that has its own reads
  it inside `namespace eval <name> { source ... }` and keeps `fail` and `npass` over the read
  (a `set fail 0` in a namespace's script writes the global that exists); its procs are then
  `<name>::ms_session` and so on (rows W of the suite of issue 2359).
- **A comment the command wrote is its record too.** A first cut of the palette's rule left
  `#=` lines out of "the log gained a line"; `Toggle tip of the day at startup` writes its
  notice as a comment alone, got its bare command as a line, and a replay flipped the saved
  switch (rows K2327-P1 and K2327-P2 of `test_key_setting_value_in_log_2327` caught it).
- **A row that picks a setting's lines by a glob on the setting's name also picks a command
  that begins with that name** (`set ::netlist_show *` matched the suite's own entry `set
  ::netlist_show [expr ...] ; xschem load ...` once the palette wrote entries' commands: row
  K2327-P5). Match the value's shape (`set ::netlist_show ?`).
- **`xschem toggle_show_netlist` and `xschem toggle_draw_pixmap` raise a box that waits**
  (`alert_`): a row that runs them answers `.alert.b1` through `test_dialog_answer`, or it
  stands until the launcher's timeout.
- **`run_suites.sh` prints no row of a suite that timed out.** To see where it stands, start
  the suite once by `tests/headless/gated_xschem.sh --pipe -q --logdir <dir> --script <suite>`
  with `XSCHEM_SUITE_WATCHDOG_MS` below the outer `timeout`: the watchdog's line names the last
  row printed.

### A form's value in the session log (issue 2364)

- **A child's report read line by line breaks on a value that holds a newline.** `xschem
  tab_list` answers one tab per line, an error's text and a menu entry's command can be
  several lines; put into a report as they are, the reader's `lindex` raises `unmatched open
  brace in list` far from the cause, and every row after it is lost. Cut such a value to what
  the row needs before it goes into the report.
- **A script's own `xschem wire` is no line of the session log; the same line typed in the
  Command window is.** A wire that is to show that a replay went on must come out of the
  log: type it, or add it to the copy of the log that is given again.
- **Read a value where it was set, not at the session's end.** A compare leaves the snap and
  the grid at their defaults (that issue's Open list), so a row that read them after the
  last entry held the defaults.
- **A switch to another tab asked for while a form of one value waits is not made**: `xschem
  new_schematic switch` answers and the tab in front stays. A row about "another tab in
  front at OK" cannot be made that way.
- **An entry picked under a standing form is picked from an `after` handler** (the form's
  own wait runs it), by the menu's `invoke`. `invoke` goes past a grab, so such a row shows
  what the proc does and not that the menu bar is live there: which forms hold no grab is
  read in the code or shown by real clicks.
- **A transient form stays above its parent, so stacking cannot show that a door brought it
  to the front.** Wrap `raise` in the second xschem and read its calls, cleared right before
  the pick: a form's own making may call it too.
- **A dead sheet is shown by `xschem get semaphore` and a click through `xschem callback`**
  (a move, a press, a release at the wire's place on the screen): the engine refuses that
  click like a real one while the busy mark is out. Take a control click before, or a wire
  that is off the screen reads as a dead sheet.
- **A form met by a fixed wait is not answered.** A guard that closes whatever still stands
  gives the lines of a form that was left: put what ended each form (the road's own act, or
  the guard) into the row.
- **"Brings the form to the front and nothing else" needs a row for the nothing else.** Wrap
  `focus` and `grab` in the second xschem as `raise` is wrapped, and read the calls made
  during the pick itself, before the next `update`: the event loop's own bindings call
  them too. A helper that types in the Command window gives it the focus itself; leave its
  calls out.

### A form opened again while it stands (issue 2368)

- **A press that opens a form waits inside its own handler**, so the steps after it are
  taken from timers, each when its condition holds (asked with a bound). Hand the condition
  to `expr`: given to `uplevel` as a script, `1` is a command name that raises, the step
  never holds, and the run ends at its `timeout` with no report. Let the LAST step write the
  report and leave from where it stands: the stack cannot unwind while a form still waits.
- **A real click on a window moves the keyboard to it** (the window manager does), so "the
  door moved no keyboard" cannot be read from where the keyboard is afterwards. Wrap `focus`
  and `grab` and keep their calls only between the enter and the leave of the call under
  test (two execution traces).
- **The Cellview window netlists the sheet first.** A sheet with an edit (a wire a probe
  drew) is asked about there, with nobody at the box. Put the wire into the fixture's file.
- **Second xschems that share one fixture hand their writes on**: a symbol file that one
  road wrote turned the row of the next road too. Give each a copy of the fixture.
- **Tk's own error box holds a grab and is gone only when its wait returns.** Answer it in
  one step and press the next button in a later step, when the box is no longer there. Its
  sentence is cut by Tk, so a row compares the fact that it came, or its first words.
- **"Nothing was saved" is two readings**: the file byte for byte as it was, and a count of
  the saves (an execution trace on `xschem` that counts the calls whose first word is
  `save`). A file that was written again with the same bytes passes the first alone.
- **A control that writes by design is named in the row "nothing is left"**: the editor's OK
  after an edit saves into the fixture's symbol file, so that one file of that one second
  xschem is left out there by name, and the control's own row reads what the file holds.
- **A window that is gone does not say that its call is over.** A press taken inside this
  script's own `update` returns before the form's wait has unwound: read the mark and the
  file when a count of the calls that have not returned (enter and leave traces) is 0.
- **A step that types by real keys is not over when its first key has landed.** A step
  engine that arms the next step before a body runs asks the next question inside the body's
  own `update`s. "The text is no longer what it was" is true at the first key, and the next
  step pressed Cancel under the typing. Let the body set a flag as its last word and let
  the next step ask for the flag.
- **A minimized window is two readings and needs a window manager.** `wm state` says
  `iconic` and `winfo ismapped` 0; `raise` alone changes neither. With no window manager
  `wm iconify` does nothing, so the row asks who is live (`xprop -root
  _NET_SUPPORTING_WM_CHECK`, then `_NET_WM_NAME` of that window), names it in its line and
  prints `skip:` naming `AUDIT_WM=openbox` where the window never became `iconic`.
- **Escape and the window manager's close go to the window that holds the keyboard.** Click
  into the form's text first (a line typed there proves where the keys go), then the real
  `Escape` or `Alt_L+F4`; where the keyboard is elsewhere fall back to the form's own
  handler and name the fall-back in the row's notes, so that a green row says how it left.
- **A menu bar's entry is picked on the bar's clone.** Tk shows the bar as `.#menubar`; its
  `xposition` and `yposition` give the word to click, and the menu that comes is the clone
  whose name ends in `#<menu>`. Raise the main window until the word is under the pointer,
  click, wait for the clone to be on the screen, click the entry by its own `yposition`.
- **What a form says is read from where a designer reads it**: the Command window's pane
  from a line count taken right before the press, and the status line's label after it was
  cleared (`xschem statusmsg { }`). A sentence that is said for every press turns the rows
  of the presses that must say nothing; give those rows the same two readings.
- **How often a window was raised is not a row's fact where the window comes back on the
  screen.** The tree's helper for forms (`box_asks_top`) tries again, after a short while,
  as long as no window of the session holds the keyboard, and raises once the form is on
  the screen. On an arm with no real click nothing holds the keyboard, and a window
  brought back from minimized was raised twice there and once with real clicks. Compare
  "it was raised" as yes or no, and count the calls of the form's proc instead (an enter
  trace).
- **A step that is armed before the body before it has run can overtake that body.** The
  steps of these suites arm the next one first, so that they go on from inside a form's
  wait. A body that runs the event loop itself (a click and a key on the sheet, each with
  its `update`) was overtaken, on a loaded machine, by a reporting step whose condition
  was `1`: the report held an empty value and the row was red once in a run that changed
  nothing it reads. The reporting step now waits for the value that body leaves.

### A form that waits under another form (issue 2369)

- **A form that is gone has not answered yet.** A form with no grab that was opened first
  returns only after every form opened after it has returned, whatever order the windows
  were left in. Read the data when a count of the calls that have not returned is 0 (enter
  and leave traces on the forms' procs), not when the window is gone.
- **A key that opens a form does not come back before the form is left.** The script's
  `update` that takes the real key runs the form's wait inside itself. Arm the next step
  before the key is sent, and let the steps go on from inside that wait.
- **A trace's handler written `apply {…}` is resolved where the traced command is called.**
  A trace on `xschem` fires inside the tree's namespaces, and two of them have a proc
  `apply` of their own: the form that calls `xschem get` from there fails with `wrong #
  args: should be "apply"`, and the row reads "the form never came". Write `::apply`.
- **A command of the session log that is several lines long is one reading.** Gather the
  log's lines until `info complete`, then take the numbers that depend on the screen out
  (a click's coordinates), so that a row holds at 1920x1080 and at 1366x768.
- **A netlist made before the form is asked for names the nets.** A wire of the fixture
  written `lab=w` reads `lab=#net1` after it: take the data "before" after that netlist.
- **A row that pins a rule of the cure which no road of a designer turns needs a road of
  its own.** The sheet's property form compares its answer with the text it showed; a form
  that was left must show no difference after its Mode box was changed too. No press of
  the other rows reaches that; the row sets the box by its own event and says so.
- **Measure every row once with empty expectations before pinning them.** The first run
  printed what each road leaves (the data, the netlist, the log's lines); the controls'
  values were pinned from it, the others from what the data was before.
- **Press a button of a form that takes a grab only when the grab is its own.**
  `input_line` waits for its window to be seen and then takes the grab; a button pressed
  as soon as it is mapped deletes the window under that wait, and Tk's error box (which
  holds a grab of its own) then swallows every click after it. Wait for `grab current`.
- **The sheet's context menu comes at the RELEASE of the right button**, and where it
  stays up it goes at a press that a Tk binding of the sheet sees. A press given to the
  engine by `xschem callback` puts no menu up and closes none: the fallback of a display
  that takes no real clicks is the press AND the release for the first, and
  `event generate` on the sheet for the second.
- **An entry of a menu that nobody picks is not a row of the menu.** The first cure of the
  context menu made every entry take what the slot held, and the entry that turns the
  selection (it writes no number) then answered with a form's stale value; a control that
  picks an entry, and a row that picks one of those that act by themselves, found it.
- **A session in which no form has answered has no answer code.** `tctx::rcode` does not
  exist before a form writes it: code that reads it for another purpose fails in a fresh
  session only. Rows that run after a form has answered cannot see it.
- **The text of Tk's error box holds a line break.** Put into a one-line report as it is,
  it cuts the report in two and the row reads "unmatched open brace": flatten it first.
- **"Nothing came of it" has a moment, not a length.** The engine asks for the sheet's menu
  inside the call that takes the right button's release and does what the menu answered
  before that call returns; a form it opens waits inside it. A leave trace on that one
  `xschem callback` says when the answer is spent: "no form came" is read then, and a form
  that did come is seen by its buttons. A count of polls was long enough on a quiet
  machine only.
- **A real click is over when its window has seen it, not when the tool that sent it
  returns.** A window manager that takes a press first, to give the window the keyboard,
  hands it on later; a key sent after the click can then be taken before it. On the sheet
  that order closes a form: a click on the sheet while a form stands is the form's OK (the
  engine's rule), so the form the key had opened was closed, with nothing typed, by the
  click that was sent before the key. Seen once, on a loaded machine. A click on the sheet
  now waits until a binding tag of its own has seen the button go up (a second binding on
  the sheet's own tag would take the engine's away).
- **A row on "another form wrote the slot" needs a writer whose text differs from what the
  form shows.** The stimuli editor writes an empty text: against the sheet's property it
  shows the fault, against an empty header or an empty new text it shows nothing. The
  rows of those two forms use the editor of a block.
- **"Nothing was typed" is a comparison with one text, so try the other texts the form
  ever held.** A rule that compared with the text of the form's opening held every row
  until a box of the form had filled it with another text and the text of the opening
  was typed back: a typed text, dropped by Escape. Type the earlier text after each thing
  that refills the form, and open the form on a text that is not empty (over an empty
  start every wrong rule about "untouched" agrees with the right one).

### A question that names a file, and its box (issue 2382)

- **"The named file holds the text" is green on a code that writes two files.** The row
  types a word of its own, lists EVERY file of its folders that holds the word, and compares
  the first file's bytes with what they were. Read alone, the named file says nothing about
  "and only that file".
- **A box of `tk_messageBox` goes when its own wait is given the turn again, not when its
  button is pressed.** A step taken from a timer runs on top of that wait: it pressed OK by
  a real click and then waited, in the same body, for the box to be gone; the box stood
  until the bound and was destroyed by script (the row was green and its note said the box
  had been closed by script). Press, return, and let the NEXT step wait for the box.
- **A bare name given to a question lands in the folder the program works in** unless the
  program says otherwise (the stimuli editor now takes it beside the window's file). A
  second xschem that drives one works in a folder of its own (`cd` before anything else):
  started by a suite it inherits the folder the suite was started in, and a whole
  regression's row about litter reads that folder.
- **A helper that goes another way when the button is not there makes the row green on a
  window that has no such button.** The step "leave the question by Cancel" closed the
  question by its corner where it found no Cancel, and "by Escape" where the key did
  nothing; both wrote nothing, as the row expects. The helper names the way it took, and
  the row compares that too (`not_taken`): without the button, or without the key's
  binding, the row is red.
- **A box with two buttons is pressed by name, once.** The step that reads a box presses
  its OK; for the one row that needs the other button the row names it (`::boxpress`)
  before the question is left, and the helper sets it back to OK when it has pressed.
- **A folder that takes no new file** is an EMPTY folder with its write permission taken
  (`file attributes -permissions 0555`): the second xschem and the suite both give it back,
  and the sweep of a run that died can still remove an empty one. For root every folder
  takes a file: the row prints `skip:` there.

### A window that only reads, and the road its sentence names (issue 2383)

- **"The text takes no typing" is shown by real keys after a real click, and believed
  because the same keys ARE in the text on the code before.** Tk's `insert` is refused by a
  text that takes no typing too: a helper that puts the letters in by Tk "where the keys
  did not arrive" proves nothing there, and it would name keys that did not arrive.
- **A sentence that names a road gets a row that follows the road by hand** (the row's
  `Sym`, a click on the symbol's sheet, `q`, the form's text, OK, Ctrl-s): with every other
  row green, a renamed entry or a moved key makes the sentence untrue.
- **Under a window manager that gives the keyboard by a click, a key sent after a button
  of ANOTHER window was pressed goes to that window.** The first probe sent `q` right after
  the Hierarchy window's `Sym` and no form came: the hand's click on the sheet comes first.
- **A key that opens a form waits inside the key.** A step that sends `q` and sets its
  stage after it is not left until the form goes, and the step that waits for the stage
  never holds: set the stage, then send the key.
- **A click "on the sheet" at a sheet coordinate can lie outside the view.** Row R1 clicked
  the symbol's sheet at a coordinate above the symbol; the whole view of that symbol does
  not reach it, and the place was on the screen above the window. On the arm with no
  session log the key `q` after it still reached the sheet and the row was green; on the
  arm with one the click took the keyboard out of the second xschem (the row's record: the
  keyboard in none of its windows) and no form came, every time. A click on the sheet now
  asks `winfo containing` for the drawing area at its place first and names what is there
  instead; an empty place is taken a few dots inside the corner of the drawing area; and a
  step that never holds names where the keyboard was and the busy mark's count.
- **A step is started before the body of the step before it runs** (a press that opens a
  form waits in it), so it can be taken while that press is still under way. A step after
  a press that opens a tab also waits for a mark set when the press returned and for
  `xschem get semaphore` to answer 0.
- **A form's OK is over before the key that opened the form has applied the answer.** The
  form's window is gone and the sheet still holds the old text for a moment: a step that
  reads the sheet waits for the form to go AND for `xschem get semaphore` to answer 0.
- **In a tabbed window the path that `xschem get current_win_path` answers for a tab
  (`.x1.drw`) names no Tk window**: the sheet's widget is `.drw` for every tab. A click
  aimed by `winfo rootx` of the tab's path raises `bad window path name`.
- **Before a sentence sends a designer to one of two texts, measure which one the netlist
  holds.** A block whose symbol and whose instance both carry a subcircuit text reads
  `defined in instance spice_sym_def` in its row, and its netlist holds the symbol's (row
  N2): a cure that showed the instance's text first was written down and not built.

### Roads that read the sheet again from its file (issue 2398)

- **The loss shows only with an edit that is NOT saved.** A row that presses the button on
  the sheet as it was loaded is green on a road that reads the sheet again from its file.
  Each such row here draws one wire more first and reads, after the road: the wires in the
  window, the wires in the sheet's file, the unsaved mark, the title's `*`, and the wires
  after the key `u`.
- **A window that holds no grab is asked twice.** The editor of the Cellview window's `Sch`
  stands while the sheet can still be edited: the question "has the sheet unsaved edits" is
  asked at the press AND when the editor's answer comes back (row E3 draws the wire while
  the editor stands; a fault that drops the second question turns that row alone).
- **A sentence that names a cure gets a row that follows the cure** (rows C1 to C3: Ctrl-s
  after a click on the sheet, then the same button again): what holds after the designer's
  NEXT action is the change in its file and the wire in the window and in the sheet's file.
- **The cure is followed from the state in which the sentence is READ.** Row C1 first
  closed the editor that shows the sentence and then followed it, and was green while the
  sentence could not be followed as written: the editor holds the busy mark of the sheet's
  window, and Ctrl-s under it saves nothing and says nothing. The row now tries the step
  with the editor standing first (held as a control: nothing is saved), then takes the
  sentence's own first step. A row that tidies up before it follows a cure tests a cure
  the designer was not given.
- **A proc that a walk calls for every row is driven with every kind of row.** The walk
  that makes the Hierarchy window calls `traversal_setlabels` once for each row while the
  window is made; a guard put into that proc for the press of `Upd` ran there too, and
  with `traversal 0` (a row for every device) put up a box for every device that is no
  block. Rows that only made the window with its default, blocks only, saw none of it.
- **Before a guard says "an empty line applies nothing", measure what an emptied line did.**
  The guard written down for the walk's writes was "no write for a row whose line is
  empty". On the code before, a block's line emptied by hand and `Upd` took the instance's
  own schematic away (back to the symbol's): with that guard the press did nothing and
  said nothing. Two rows (the line emptied where the instance names none, and where it
  names one) were run on the code before first; the guard then asks for the press and
  keeps the second.
- **"One sentence for one press" needs a press with TWO changed lines.** With one changed
  line a fault that refuses the first line and applies the second is green on every row.
- **The commit before, as a whole file put back under the final suite.** A suite grows
  while its cure is built; the first red run then no longer shows the last rows. Putting
  the whole source of the commit before in place for one run, as a fault is put in, shows
  every row of the final suite on the code before.
- **In a library registry of defs only, the line of a block's row holds the whole path** of
  its schematic, not `lib/cell.sch`: a row compares it with the scratch folder cut off.
- **A fault can turn the row of the pointer's place too**: under the fault that makes the
  Hierarchy window again after a refused `Upd`, one second xschem ended without its report
  and did not put the pointer back. Read the rows of the road first.

### Where a window stands, and what orders its children (issue 2442)

- **`winfo geometry` is not what `wm geometry` takes.** Its place is the window's own area, the other's
  the frame's: given back, the window goes down by a title bar. A row that allows "a title
  bar or two" passes on that fault: measure `winfo rootx`/`rooty` before and after, ask for
  equality, and press more than once.
- **`winfo children` answers in stacking order, not in the order of making.** A `raise` or `lower` in
  the program turns a helper that reads a row's labels by their order red (`no row`), also
  in the suites of other issues. Sort the children by name.
- **A subcircuit text in a fixture holds no bare brace**: `[expr {1+1}]` inside a symbol's attributes
  ends the attributes early and the block has no text at all.

### A row compared with a netlist that is made (issue 2454)

- **In a Tcl pattern one greedy part makes a later `.*?` greedy.** `(?:path\n)?\.subckt b(.*?)^\.ends` ran
  to the LAST `.ends` of the file, and every sheet with one block passed. Walk the lines, and keep
  a case with several blocks that differ.
- **A netlist can put up a box** (`has_included_subcircuit`, where a text has no block of the call's
  name): on the display arm the suite stands until its timeout. Stand in for `alert_`.
- **Say beside the comparison what the case is known to hold**: two sides that agree because the
  fixture lost its attribute pass too.
- **Ask twice, with a walk down the hierarchy between.** A question that reads the symbols in memory was
  right on a sheet just loaded and wrong once the sheets below had been visited.
- **Two names with one cell name are a case of their own** (`own`, `lib/own`): the netlisters keep their
  blocks by `get_cell()`, so a comparison of whole names passes every row that has one library.
### A file that "changed on the disk", and a save by a script (issue 2453)

- `file mtime $f <later>` alone is no change any more: the bytes decide. A row about another program's
  write changes the bytes too (append a line), and gives the time afterwards.
- `xschem save` in a suite is a script's save: over a changed file, another tab's save of the same second
  too, it puts no question, writes nothing and answers 0 (`xschem save anyway` writes). A row about the question presses "as a hand" (`typed_mark_on` and `::cli_opt_pipe` 0 for
  the call), or stands in for `save_file_changed_ask` with the hand's half of it.
- A second tab of one file asks `Already open` in a `tk_messageBox`: with no stand-in the suite waits
  there to its timeout, before its first row and with no word.
- A tab with no unsaved edit reads another tab's save at the first event "of a hand"; a row that wants the
  older sheet on such a tab gives it an edit, or no hand.

### A tab's menu and an image's lines (issues 2366, 2367)

- **A tip's proof pins the TEXT of a statement.** `P_body ::<proc> {<literal>}` of
  `src/startup_quiz_bank.tcl` is a `string first` on the proc's body: a variable renamed in
  that statement turns the row "its proof holds" of `test_startup_quiz` for a question that
  is still right. Before a change inside a proc, look for the proc's name in the bank, and
  run that suite after every change of a source file.
- **A command of the session log can be several lines.** A word that holds line ends (the
  attributes of an instance, of an image) is written in braces as it is. A reader that
  splits the log by lines cuts such a command in pieces: gather lines until `info complete`.
- **The values a tab keeps for itself are set while that tab is the current place, and read
  back after anything that makes a window.** In the fixture of issue 2366 a tab given a
  window of its own read the netlist folder of the tab that was in front at the detach
  (that issue's Open list); the row sets the folder again after the detach.
- **A screen grab reads the real pointer**: a row that makes one warps the pointer between
  its events and puts it back, or the row "the pointer stands where it stood" turns.
- **A name as data needs a brace with no partner.** A space, balanced braces, a `$` and
  brackets pass through a word that is wrapped in braces unchanged, so they do not tell a
  line written word by word from one written as a string in braces; a file or a folder
  named with one open brace does (the line is then no complete command).
- **`xschem select rect` at a place that is not there answers 0, selects nothing and lets a
  replay go on**; `xschem rect` with a place outside its layer's list stops it. A row about
  a log that names a place holds which of the two the line under test is.
- **A line that only reads can guard the lines after it.** `xschem getprop rect <layer> <n>
  <token>` raises where place n is not there, and a replay stops at a line that raises:
  written before the line that turns the current layer, it keeps a replay whose list is
  shorter from stopping between the turn and the turn back. Before a cure is ruled out, ask
  which command that exists raises there. The red of such a cure is a SESSION whose log is
  given again; a log written by hand replays the same on the text before.

### A Waveforms window's re-fit and a busy schematic window (issue 2362)

- **A re-fit leaves the Waveforms window the editor's current one** (`wviewer::with_edit`
  does not go back). A probe's `xschem wire` after a resize was refused with `schematic is
  read-only`: take the sheet's window again (`xschem new_schematic switch <its path>`)
  before every edit that follows a resize, a plot or a load that brings the viewer.
- **Count what the timer did, not what the road did.** A load regenerates too, so a count
  of every `wviewer::regenerate` moved with the road. The rows count a regeneration only
  between the enter and the leave of `wviewer::configure_apply` (two execution traces that
  set and clear a flag), and a refusal as a leave of `wviewer::switch_ctx` that answered 0.
- **Wait-and-act is not a cure.** The first cut let the refused re-fit ask again on a
  timer. A timer's work runs inside whatever turns the event loop next, and a re-fit
  leaves another window current: in a replay with a question in its middle the timer came
  due inside the line that made a new window, and the wire and the save after it landed
  in another window than without the resize. Every row of the first cut was green on
  it. The cure that holds leaves the work OWED and lets an event of that window pay
  it, only where the engine has already made that window current.
- **A row about something that acts later must give work after it and read where that
  work landed.** Row `R1` gives a log with the question in its MIDDLE, then a new window,
  a wire and a save, and reads `xschem get current_win_path` after each line (an
  execution trace on `xschem`, with a flag against its own nested call), each window's
  sheet and wires, and the file. Its expectation is the same log with nothing resized, in
  a second child, so the row holds whatever the windows are named.
- **The answer's click must be the X server's own.** With the button invoked by a script
  and the pointer parked the wrong landing did not come; with a real click on `No`
  (`tests/headless/real_keys.py`, started detached from a timer inside the box's wait) it
  came every time. A row that needs it prints a `skip:` where the pointer cannot be driven.
- **Ask the engine where it makes a window current before hooking an event.** A probe
  with a script appended to each binding of the canvas noted `xschem get
  current_win_path` after the engine's handling: current at `<Enter>` (and at the
  `<Motion>` and `<KeyPress>` after it) when nothing is busy; NOT at a `<Motion>` inside
  a window the pointer was already resting in, and never while another window is busy.
  A click arrived as `<Leave>` and `<Enter>` under the window manager, with no press
  reaching the canvas's binding.
- **A guard inside a proc needs a row that brings the state the guard is for.** The
  payment's test of the current window had none: every row that asked for the payment
  with another window current had that window BUSY, where the next proc's own question
  refuses too, so the proc without the test was green. Row `W1` asks with another window
  current and nothing busy. Name, for every `return` of a new proc, the row that is red
  without it.
- **Try a row on a changed proc without touching the tree's file**: the second xschem of
  this suite reads a file named by `WRW2362_FIRST` before its role. The changed proc is
  made by a script from the tree's own text (one line taken out), and a binding's line is
  taken out by a trace on the leave of the proc that binds it.
- **A generated key goes to the widget that holds the keyboard, not to the one named.**
  Row `K1` first had the keyboard in the plot only because the engine's `<Enter>` of the
  row before it had put it there; with that row's proc changed the key went elsewhere
  and `K1` was red for no reason of its own. A row that types a key takes the keyboard
  itself (`focus -force`) and says so.
- **A `<Motion>` with a button bit in its state did not reach the canvas's plain
  `<Motion>` binding** (`event generate ... -state 256`): row `H1` asks through the
  `<Enter>` that carries the button, and expects the motion to ask for nothing.
- **A per-window array cleaned in a proc needs its `variable` line there**: the unset in
  `wviewer::forget` sat inside a `catch` and did nothing until the proc declared the
  array; row `D1` (a window closed while it owes) was red on it.
- **"A timer meets a busy window" has two drives.** By the mark alone: `xschem wait_mark`
  on the sheet's window, let the event loop run, `xschem wait_unmark <token>`. By the
  product's own box: schedule the resize and the answer with `after` BEFORE the call of
  `ask_save` (its wait is where they run), and answer by invoking the button.
- **A state whose load opens the Waveforms window has a fixture**: the steps of row
  `D2257-SD8` of `test_ase_replay_starts_no_simulation_2257.tcl` on
  `run_doors_fixture_2122.tcl` and `ase_state_lines_fixture_2257.tcl` (bench, stand-in
  simulator, one run, the viewer's snapshot saved into the state). A second xschem that
  sources the two and gives `ase::ui::load_state_replay` has the window up.
- **A row that reads the plot's books is not a row about the screen.** Rows `P1`, `W1`
  and `K1` read the size last filled, the debt's note and a band worked out from the
  model's box: all true, and the plot was drawn into the window's old rectangle (a look
  in the user's form found it). Three things say three different facts: the viewer's
  books (the plot is laid out), the engine's rectangle (`xschem globals`,
  `xrect[0].width`, read only while that window is the current one: the engine draws for
  that size) and the X server's picture (it is drawn). A row about what a designer sees
  reads the third: rows `S1` to `S4`. A picture can be right while the engine's size is
  stale (a window made SMALLER is drawn whole through the larger rectangle the engine
  still holds): on such a road read both, as row `S5` does.
- **Reading a window's picture in a suite**: `exec import -silent -window [winfo id $w]
  -depth 8 rgb:<file>` and the file read in binary mode gives three bytes a place, row by
  row (without `-depth 8` there are two bytes a sample here, and the length says so).
  Compare with a picture of the same window on a road known to draw whole (here: resized
  away and back while it is the current window), not with a kept file. Take the pointer
  off the window before each picture: while it rests on a plot the engine draws its
  hover outline round the strip in another colour.
- **The engine carries out a window's size event in the window that is current**
  (`callback()`: `resetwin()` and `draw()`; `handle_window_switching()` visits another
  window for an `<Expose>`, not for a size event). A row that resizes a window with
  `wm geometry` while another window is current drives that road; one that resizes it
  with the pointer in it does not.

### A text sent to the port needs its line end (issue 2371)

A row sent a command to the TCP port with `puts -nonewline`, read "the log gained no line"
for a command of one line, and looked like a fault of the port's writer. The command had
never been carried out: the port's reader (`xschem_getdata`) takes whole lines, and a last
line with no line end is read only where the end of the stream has arrived by the time the
reader runs, so the same send came through for a text of four lines and was lost for a text
of one. Send with `puts`, as `tcp_send` of `test_stdin_tcp_log` does. And where a row reads
"no line was written", check first that the command was carried out at all: here the answer
on the socket was empty too.

### A client's message sent while a window waits, and a child that reads a pipe (issue 2376)

* **A client's message that must arrive while a window is busy is sent from inside the
  wait.** The suite presses Simulate with a stand-in simulator that runs in the foreground
  (a shell script that ends when a file appears) and, from a timer that sees `xschem get
  semaphore` above 0, opens a socket of its own process on the command port, sends the
  message and waits for the answer with a bounded loop of `vwait`. The port's reader runs
  in that loop, so the message is carried out inside the wait of `simulate`, as a real
  client's is.
* **The simulator's settings are each window's own where there is a display** (`::sim`,
  `netlist_dir` go through `save_ctx` and `restore_ctx`): make the window that is to wait
  the current one FIRST and set the stand-in's command after, or the settings land in the
  window the last row left in front and the real simulator's line is looked for.
* **A child xschem with NO session log that is to read its lines from a pipe is started
  without `-q`**: with it and `--nolog` the child leaves at the end of its start and reads
  nothing. A child that keeps a session log (`--logdir <folder>`, the folder made first) reads
  its lines with `-q` and without it (`test_stdin_tcp_log` starts its child with `-q`). End
  the child's text with `exit 0` and bound the child with `timeout`. With `--nolog` the pipe
  is read by Tcl's own reader and `stdin_repl_read` is never called: a row about that reader
  needs a session log.
* **"The session log gained exactly these lines" is false for the first line of work after
  the front changed**: the log's writer puts its own line of the window in front
  (`xschem new_schematic switch <window> <file>`) before it. Read the last line, and allow
  that one line before it.
* **A suite's own proc named `try` replaces Tcl's command of that name** for everything the
  suite reads in afterwards.
* **A rule that asks "is this call the message's own" is asked of Tcl's frames, not of the
  text.** A first rule looked for the call's command text in the message; the program's own
  close script of the main window holds the same words as a client's most likely message, and
  raised in its middle while a message waited. `info frame <n>` gives, for every frame under
  way, the command that frame is at: the frame of a script the event loop runs stands above
  the message's frame, and that frame is at the command that waits (`vwait`, `update`). Three
  things to know: a body of `catch`, `foreach`, `eval {...}` has a frame of its own, so "the
  same frame" is too narrow; a variable's trace set off by a compiled `set` shows NO frame of
  the script that did the write; and a probe that waits for something a waiting message will
  do must start it from a timer INSIDE that wait (the outer `vwait` cannot return before the
  inner one, so a probe that sets the variable after its own wait never gets there).
* **A row for "the mark is cleared after a failure" asks what a mark left behind would
  break.** With the frames a stale mark changes nothing for a script that runs afterwards, so
  "the same command in a script answers 1" passes with the mark never cleared. What it does
  break is a message that was under way before: the row lets a second message (or a line on
  the pipe) fail inside the first message's wait and asks that the first one's own switch
  after the wait still gets the error.
* **A body's frame holds its command as Tcl READ the braced word**: a backslash at a line's
  end, the line end and the blanks after it are one blank there, while the frame below (the
  message's own) still holds the two lines. A rule that compares the two must bring both to
  that one blank, and a row for "a switch inside a body" needs the continued line beside the
  one-line form: every row of the one-line form was green while the continued one went
  through unseen. A message with a backslash-newline, or with a lone brace in a comment,
  also reaches the port's `catch` in another spelling (`list` cannot brace it), so such a
  row is the one that holds "the message's frame is found by the message's text".
* **Two messages in one row get a window name each**, or the row cannot tell whose answer it
  read.
* **A script taken from the product to be run by a row is taken from where the product keeps
  it** (`info body` of the proc that sets it, the braced word found with `info complete`),
  not typed again in the suite: the row then runs the letters the product would run.
* **A row that renames a proc of the product aside puts it back before its check**, and
  guards both renames with `catch`: on a tree before the proc existed the suite must still
  reach its banner.

### A client that closes while its text waits on the command port (issue 2387)

* **What a suite does WHILE a client's text waits runs from a timer, never from the suite's
  own next line.** The port's reader is entered from the event loop of the suite's own wait,
  so the text's `vwait` stands above the suite's step, and a line of the suite that would end
  that wait is not reached until the wait has ended. A first cut of the suite wrote the steps
  one after the other: every row took the text's own bound and proved nothing. The suite's
  proc `during` polls from a timer for the text's "I wait" variable, acts, and ends the wait.
* **A text that waits carries a bound on its repeats and a timer of its own on each wait.**
  Where the reader is entered again inside the wait, nothing of the suite can end those
  waits; with the two bounds the unrepaired reader ends too and the red is a named row.
* **"The text was not started again" cannot be polled for; a later event can.** The client (a
  second process) writes a file when it has closed, and the suite then makes one whole
  exchange of another connection: when that answer is here, the event loop has served the
  port after the close.
* **A socket whose other side has gone raises only once it is reset.** The first write after
  a client's close succeeds (the peer answers it with a reset); a flush after that raises
  `broken pipe`. A row about an answer that cannot be written lets the text write to its own
  connection until that write fails, and what that row leaves on the unrepaired tree (the
  socket, its entries) is taken away before the rows after it.
* **"A line was written" is ONE flag for the program, so a row about the log of a text that
  waits makes something ELSE happen in that wait.** A text clears the flag when it begins
  (`xschem log_action -reset`) and asks it at its end (`-emitted`); whatever is carried out
  inside its wait (another connection's text, a line of the pipe, a line of the Command
  window, a timer's script that writes a line) clears and raises the same flag. A row that
  reads "the log holds the text once" with nothing else in the wait is a control: it was
  green where the reader carried the text out again and again, because the innermost repeat
  wrote the one line. The rows that hold the flag put another connection's text into the
  wait from the timer, read BOTH lines and their order, and one gives the lines the log
  gained to a child xschem (`replay_action_log_run`) and reads what each text did there: a
  count of lines passes on a log that holds a command's own line and then the whole text.
* **A mutant that "behaves the same" is a question about what can run the event loop at that
  place.** "The file event put back before the answer is written" was green in every row,
  since nothing ran the event loop between the text's return and the close. A write trace on
  the port's array that calls `update` when the answer is stored does, and the row with that
  trace is red under the mutant. Before a mutant is written down as the same behaviour, look
  for a trace, a `puts` that was renamed, or a callback that stands at that place.

### Forms in a second xschem: a report of several lines, and a tab in front (issue 2372)

* **A report that holds a text of several lines is not a line.** The second xschem wrote
  each report as one line of a file and the suite split the file at line ends: a property
  of two lines cut a report in two, and the suite died at the first `lindex` with
  `unmatched open brace in list`, which the suite runner shows as `NORESULT ... binary never
  reported` and nothing else. Write each report as ONE WORD of the file (`puts $f [list
  $report]`) and read the file as a list. To see the Tcl error of a suite that gives no
  result, start it once through `tests/headless/gated_xschem.sh` and read its output.
* **`xschem new_schematic switch <tab>` does nothing while a form of the engine waits**
  (the property form holds the window's busy mark). A row of "another tab in front at OK"
  that switches this way reads the write as NOT held back, and is wrong about the product.
  A tab comes in front under such a form by the tab row's ` + ` (`.tabs.add`, whose command
  is `tab_add_by_hand`), as the suite of issue 2078 does it.
* **`xschem get cadsnap` answers nothing**: the snap is the Tcl variable `cadsnap`.
* **A kept log whose witness line stands after an EMPTY line cannot see a comment that
  takes the next line.** The rows kept each step's lines as a log of its own and added one
  line that says a replay came to its end (`"$t\n<the witness>"`). The lines read from the
  log end in a line end already, so an empty line stood between: a comment that ended in a
  backslash continued onto that empty line, the witness ran, and the row was green on the
  fault. Cut the line ends off the text first (`[string trimright $t \n]`), so the witness
  is the very next line.
* **A row of "the door's log given again" reads the windows that came, not only how the
  replay ended.** A live `xschem load` in a log brings the file's form at a replay; the
  suite's watcher closes it, and the replay then ends exactly as it does over the comment
  of a door that was given up. The row was green on the fault until it read the names of
  the windows the watcher had to close.

### A second schematic window, a form that closes, and a start that a pick ended (issue 2373)

* **A form that closes with the X pointer over another schematic window brings THAT window
  in front.** The server sends a crossing event to the window under the pointer when the
  form goes; with two separate schematic windows the next typed line then acts in the
  other one, and the log holds a `xschem new_schematic switch` line nobody asked for. A
  suite that never moves the pointer puts its second window in the quarter of the screen
  farthest from it (`second_window` in the suite of issue 2373) and reads the window in
  front before its rows.
* **A line that a wrapper writes right after its question is the start's own line for the
  engine.** Between `xschem log_action -emitted` (answered 0) and the next line the engine
  takes a live line for the line of the command that just ran: it takes the mark of a
  selection let go off unwritten, and it counts the start of the thing in hand as a line of
  the log, so Escape and `u` write a line for it. A line that is NOT the command's own is
  written after `xschem log_action -reset inside`; the engine's `xschem unselect_all 1
  start` then stands before it.
* **`xschem unselect_all 1 start` does nothing while something is armed or in hand.** A
  replay that still holds a typed start armed keeps the selection through that line. A row
  of "the selection is let go again" must give the log again from a session in which
  something was armed by a LINE (typed in the Command window), not by a key.
* **What is armed cannot be read from the window's state when one armed start takes
  another's place**: the bit that says "armed from a menu or a typed line" stays up. A
  measure by bits sees a start ended only where a bit of it goes down.
* **The engine's mark of a selection let go has no owner.** `xschem get start_let_go`
  answers for the window, also for a mark that an EARLIER start left (a label by its key,
  given up: no line since). A rule that reads "the pick let a selection go" from that answer
  is driven with such a mark before the pick, for every command of the list, with tabs and
  beside a separate window: the commands whose opening lets nothing go (a placing form,
  Merge left) had got an opening line for a mark that was not theirs.
* **A probe sourced at the top level shares its names with its helpers.** `foreach out
  {...}` and `foreach d {...}` at the top level of a probe overwrote the helpers' own
  `::out` (the channel of the probe's report) and `::d`: every session ended at its first
  scenario with "can not find channel named". The loop of a top-level probe lives in a
  proc, or its names carry a mark of their own.

### A replay beside a second window: which lines read events, and a mutant left in the binary (issue 2380)

* **The lines of a log read no events.** A wire, a text, a move, a save, a netlist given
  again run back to back; a crossing event that waits (a form closed with the pointer over
  the other window's sheet) is not carried out by any of them. A row of "the rest of the
  log acts in the other window" whose log holds only such lines is green on a build without
  the cure: the other window becomes current at the first `update` AFTER the replay, which
  is the row's own. The log of such a row holds a line that waits and reads the editor's
  events while its window is not busy (`delay <ms>`), and the row reads the sheets before
  it reads any event itself.
* **A hand at a form of a replayed line must not read events after the form's end.** A
  helper that leaves the form and then calls `update` carries the crossing out itself, and
  the row measures the helper. The helper runs from a timer inside the form's own wait,
  leaves the form by a key generated to it (the chooser by its `WM_DELETE_WINDOW` script)
  and returns; the log's own waiting line reads the events.
* **While a form of a line stands, the other window cannot become current**: the text's
  form marks its window busy, the image's chooser holds the pointer. A pointer moved onto
  the other sheet during the form measures nothing; a door of "the pointer comes while the
  replay waits" is driven during a line that waits with no mark (`delay`).
* **`info frame` in a procedure the engine calls**: frame -1 is the engine's own evaluation
  of the procedure's name, and the command the engine is carrying out is frame -2 (type
  `source` with a `file` for a line of a sourced file, `eval` or `proc` for a command of an
  event or of a procedure).
* **A sheet emptied in its window is not empty in its file.** A helper that clears every
  window between rows also writes the sheets back (`xschem set_modify 1 ; xschem save`), or
  a row that reads the saved file finds the wires of the row before.
* **A C file put back with its old time is not compiled again.** A mutant loop that
  restores `src/*.c` with `cp -p` leaves the mutant's object where it is: `make` finds
  nothing to do and the next mutant runs on two. Put the file back with `cp` and `touch`
  it, and run the suite once with no mutant after the loop: its green is the evidence that
  the binary is the tree's again.
* **A mutant that no row turns red can be a line that does nothing.** Before a row is
  written for it, ask what else does the line's work: here a reset at the replay's start
  and end did what the first command after the replay already did, and the line went.
* **A place in the code "where a hand makes a window current" is also reached by the log's
  own lines.** The log's `xschem new_schematic destroy` goes through `destroy_window()`
  and `destroy_tab()` like the corner's cross, a log's `next_tab` line is the proc the
  tab-turning key runs, and the tab menu's `Close tab` of a tab that is not in front looks
  into it and comes back. A note written at such a place stops a log at its own lines.
  What tells a hand from the log is the command that waits (`vwait`, `tkwait`, `update`)
  between the change and the line of the log, and `info frame` shows it: every row of a
  door has a control of the same change made by a line of the log (the log closes its own
  window and its own tab), and the mutant that drops the test turns the control red.
* **"Who changed it" read at the end of a command names the wrong command where another
  one ends first.** The engine changes the current window in the middle of a command and
  then runs Tcl; where that Tcl waits (a question of a load, a hook that reads events)
  before its first command of the dispatcher, the first command to END after the change
  is an event's, inside the wait, and a test made there sees a wait and calls the log's
  own change a hand's. The sample is taken at a command's start too, and names the
  command the new one is carried out in. The row for it renames the first procedure the
  engine calls after the change (`restore_ctx`) to one that waits for a timer whose script
  is a command of the dispatcher, and reads where the log's next wires land.
* **A row that reads the window right after the hand's event is itself the command that
  sees the change.** `lappend ::hand [cur]` in the timer of a door row is a command of the
  dispatcher inside the wait: with it every door row is green on a build that notes a
  change only at the NEXT command. The row of "the pointer comes to rest and nothing
  follows" ends the log's wait in the timer's own script (the log waits in `vwait ::go`,
  the timer ends with `set ::go 1`) and reads the window only after the replay.
* **Before a row is written for a mutant, count what the engine runs after the change.**
  The command `xschem` wrapped by a Tcl proc for one call (`rename xschem real`; the proc
  notes its arguments and calls `real`) shows every command of the dispatcher that Tcl
  runs inside one command: a switch of window runs several after the change, so a sample
  at the next command's start always comes before the sample at the changing command's
  end, and no row can tell a build without the second from one with it.
* **A row that calls a procedure of the event loop from its own level measures another
  road.** `replay_hold_taken` called by the suite has no waiting command above it and
  answers as for a line of the log. The suite's `byhand` runs the call from a timer under
  a `vwait` of its own; a door is given from a timer that fires inside the log's `delay`.
* **A procedure defined in a sourced file shows that file in its frames.** A frame of type
  `source` names the file a command was READ from, not the file that is being sourced now:
  a walk that looks for "the log's line" compares the frame's file with the files that are
  being given again, and a helper of the suite sourced from the suite's file is not one.
* **A window closed "by the corner" is closed by the script `wm protocol <top>
  WM_DELETE_WINDOW` holds**, called from a timer inside the log's waiting line; a tab by
  the tab menu's own procedure. The row then reads EVERY sheet's file for the lines after
  the stop, the main window's included: a row that reads only the window that went is
  green on a build that draws the rest in the window which became current.
* **"No later line is carried out" needs a log that swallows the stop.** A log whose
  lines stand bare ends at the stop's error anyway; the row's log holds the stopped line
  inside a `catch` and goes on, and reads the door's answer, the line the replay ended at
  and the sheets.

### One typed door pressed while the other waits (issues 2371, 2372)

* **A press that has to be refused is made by a real click or a real key, at a form that
  holds no grab, and its control is the same steps with nothing pressed meanwhile.** A
  button's `invoke` passes a grab that a hand does not pass, so a row at the form of one
  value shows what the code does and not what a person can do. Tools > `Search`'s form
  holds none. The row reads the lines of the door that waited, and they must be the
  control's: a refusal that only says its sentence and still clears the other door's notes
  passes a row that reads the sentence alone.
* **`exec` of the real-key helper stops the event loop**: the click and the keys are
  carried out at the next `update`, so the pane and the field are read after it; and the
  pointer is put back where the second xschem found it, or the row of the suite that reads
  the pointer's place turns red.
* **A helper that cuts a line at its ends cannot see a blank there.** The blank after a
  comment's last backslash, and a text's escaped blank, are read from the line as the file
  holds it; the replay's variable shows the same from the other side.
* **"A pick of the menu bar goes on as before" is read with the WIRES, not only with the
  lines.** Inside the wait of a typed line the pick writes its line and the typed line then
  writes none: the row that reads the pick's line alone passes on a wire that is in no line.
* **A row that reads "the line right after it runs" puts the line that ends in a backslash
  LAST in the piece.** A result's line that ends so and is followed by more lines of a
  result or of an error takes those comments only, and the piece's last live line still
  runs: the row is green on the fault. The carriage return's rows of issue 2372's suite
  write the error of two lines first and the result that ends in a backslash and a
  carriage return last.
* **Both branches of the engine's writer are reached from one second xschem** by
  `encoding system iso8859-1` before the step and the old value after it: the writer asks
  Tcl for the system's encoding at every line. The lines read the same in both, so only a
  mutant in one branch shows that the twin step reached it.
* **A probe's column "at commit X" made of a share directory is X only for the files that
  were copied into it**: the links follow the tree, so once the fix is in the tree the same
  directory reads the fix's files. Copy every file that differs between X and the tree, and
  `cmp` one of them with the text kept from before.

### Two windows, a real pointer and a window that is busy (issue 2375)

* **A helper that reads another window's state by switching to it reads the BUSY window's
  state while the current window is busy.** `xschem new_schematic switch <w>` is refused
  there and raises nothing, so `[xschem get modified]` after it is the current window's.
  Read files while the mark is on, and a window's own flags after the mark is off.
* **`xschem copy_objects` and `xschem move_objects` with no distance only arm a copy or a
  move that waits for its click**: `ui_state` holds no copy bit after them. For "a copy in
  hand" send the key to the drawing area (`xschem callback <canvas> 2 <x> <y> 99 0 0 0`
  with something selected) and read the bit before the row acts.
* **A toolbar button's `-command` is `bar_press_own <window> <name> <command>`**: a row
  about the command the button was given reads its last word (row `I2349-F1`).
* **A click on a command entry of a window's menu bar goes to the copy of the bar that Tk
  shows in the window** (a child of the toplevel of class `Menu` and type `menubar`), by a
  Motion, a press and a release at the entry's place (`xposition`); say in the row's name
  whether the click or a fallback `invoke` reached the entry.
* **A pointer that already rests in a drawing area gets no Enter there.** A helper "into this
  window's drawing area, so that it is current" does nothing when an earlier row left the
  pointer there and made the other window current by a call (a cascade's `-postcommand`):
  the next rows then run with the other window current and may pass or fail for that alone
  (row `L1-2375` did, only on the `--logdir` arm). Leave the drawing area first.
* **A row that asks "does this proc call that one" by the callee's bare name is answered by
  the comment beside the call.** The mutant that took the call out of `toolbar_add` left row
  `N2-2375` green until the row read the call itself (`-command [list <callee> ...`); keep
  that text out of every comment.
* **A suite never destroys the Info window (`.infotext`).** The editor keeps it for the whole
  session, withdrawn, and a hand cannot destroy it; with it gone the next thing that names it
  (the `<Unmap>` binding of every schematic toplevel, the next netlist's messages) raises
  into Tk's error box, which holds a grab and stands the run to its bound. Hide it
  (`wm withdraw .infotext`). A run that stands with nothing of the editor waiting: print
  `grab current` and every toplevel's title from a deadman before looking anywhere else.
* **A form is waited for with a bound, never met by one fixed timer.** `after 400 {...}` set
  before the pointer's walk and before the form's own call answers `no form` on a loaded
  machine with nothing wrong in the editor. Arm a watcher that looks every 100 ms for the
  form's button, up to a bound, and a second bound that closes a form nobody closed (rows
  `R3-2375`, `R5-2375`); the same for a restack after `raise` (row `P7-2375`).
* **A row that presses every button of a bar presses a harmless one first.** While the rule
  holds, each press is refused and runs nothing; where it does not (the tree before the
  change, a mutant) the same loop would open the file chooser and start a run in the other
  window. Row `R7-2375` presses its own added button first and presses no other where that
  one was not refused.
* **A line that an event of the editor takes down needs a row with NO event of the row's
  own.** Rows `R4-2375` and `R5-2375` keep the pointer at rest on the toolbar: a walk into a
  drawing area would write the pointer's readout over the line and the row would be green
  with nothing taken down.
* **The Info window can lie over a drawing area.** A netlist with messages shows it at the
  screen's corner, over the upper window; a pointer warped "into that drawing area" then
  rests on the Info window's text and the window stays not current. On the tree before the
  change a press netlisted the other sheet where the row expected none, the Info window
  stayed up, and a later row (`R6-2375`) was GREEN there because the press was made with the
  wrong window current. The helper that walks into a drawing area hides the Info window
  first, and the row reads which window is current before its press.
* **A mutant tool checks its swap in both directions.** A take-out whose text was not unique
  failed, the script went on, and the runs that followed carried that mutant beside their own.
  Refuse a swap unless the text to replace is there once AND the text to put in is not there
  at all; dry-check every mutant both ways before the first run; make the script say so
  loudly when a take-out fails.

### What follows a Simulate, a second window and a stand-in simulator (issue 2377)

* **The simulator settings are the window's own.** `sim` is one of the arrays a switch of
  window swaps, so settings made once at a suite's top are gone after the first switch:
  `simulate` then takes the default entry, whose terminal program is not there, and its
  alert stands with nobody at it. Set the stand-in in the window that asks, right before
  `simulate` (`t_sim_set` of the suite).
* **A row that is red must not leave the next one at a question.** A row whose commands
  were to close a window left it open where the commands did not run; the next group opened
  the same sheet in a new window, the editor asked about a sheet that is open twice, and the
  run stood to its bound (a mutant's run, 300 s). Each group of rows begins from a known
  state: every tab and window but the main one closed unasked, the main window free and on
  its sheet, the second window made anew (`t_reset`).
* **A mutant made in memory leaves the tree as it is**: a file that swaps a piece of a
  proc's body (`proc <name> [info args <name>] [string map ...]`) and then sources the
  suite, started through `run_suites.sh` by its path. A piece written as a braced word
  needs balanced braces: one that did not parse ended the run with exit 0 and no verdict
  (`NORESULT`), which is no red row.
* **A window marked as a Waveforms window changes the log's lines for the rest of the
  run**: a window's line ends with the word `sheet` from then on. A row that compares such
  lines asks `xschem get wave_viewer_was_open`, as the writers do.
* **A window in the middle of a command cannot be left again**: a helper that goes to a
  window to read its count stays there. `xschem get semaphore <window>` reads it from
  outside.
* **Commands whose every name is `::`-qualified cannot tell at which level they run.** A
  mutant that carried the caller's commands out inside a proc passed every row: the rows'
  commands wrote `::seen`. One row gives the commands the documented shape (a variable of
  the caller's and `$execute(...)` by their bare names) and reads `info level`.
* **A press that may never come back needs a bound of its own, or the red is a stall.** A
  press with the simulator in the foreground waits on `execute(pipe,<id>)`; a timer armed
  before the press takes the runs' records away after its time (the wait ends there) and
  notes that it had to (`t_rescue_arm`): the row then reads "did not come back by itself".
* **Commands that raise at a run's end raise in the event loop**: Tk's own `bgerror` puts
  up a box, and a suite on a display stands at it. The rows keep a collector of their own
  in place while such commands run.
* **A tab or window is the same one by its number, not by its name.** The close of the
  first tab gives the first place to a sheet that is left, and a tab made after a close
  takes the closed one's name: a row about "the window of the press" compares the sixth
  field of `xschem windows`.

### A form of its own, two windows and a real pointer (issue 2378)

* **A form that keeps its fields arms at the key.** The Create Instance form keeps Library,
  Cell and View from one opening to the next, and arms as it opens when they name a symbol.
  A row about "the fields are typed after the pointer crossed another window" must begin
  with the fields empty (the suite's `t_reset` clears `ciform::lib`, `cell`, `view`,
  `instname`), or the symbol is in hand at the key already and the row shows another fault
  than the one it names.
* **Say which way the pointer goes.** With a second window in the middle of the screen,
  "straight to the form" crosses its sheet and makes it the current window. Every row names
  its road: across a window (`to_form <canvas>`), round under the windows (`to_form round`,
  `back_into`), or straight where nothing lies between. A control that must NOT cross takes
  the road round, and reads the current window on the way to prove it.
* **Reading what another tab holds moves the order of the tabs.** Every switch of tab,
  also one that draws nothing, stores the order of the tabs last in front. A helper that
  visits a tab to read it keeps `::tctx::tab_queue` and puts it back, and a row that holds
  "the order is as it was" reads the order BEFORE its own visits (`in_win` of the suite).
* **A command under way in the window in front hides the other window from the row too.**
  With `xschem set semaphore 1` there, no switch arrives, so a helper that visits another
  window to read it reads the window in front instead. Take the count off first, then read.
* **`xschem move_objects` with no word after it puts nothing in hand** (it is the release
  form with no distance). A move that rides the pointer is `xschem move_objects start <x>
  <y>` after a selection; read bit 32 of `xschem get ui_state` to see that it does.
* **The engine's line about a gesture armed while another one was armed goes to stderr**,
  where a suite cannot read it. The fluid trace has the same event as a line of a file:
  `xschem fluid_trace start <file>` before the gesture, `xschem fluid_trace stop` after it,
  and count the lines that hold `leaked-armed`.
* **A new drawing area keeps its own binding of the button's release**, so a script
  appended to the main one's (`bind .drw <ButtonRelease> {+...}`) is never copied to the
  canvas of a window made later (`clone_canvas_bindings` skips a sequence the new canvas
  already has). A hook that must run in a window of its own is bound on that window's own
  canvas, and a row drives the drop there.
* **Three clicks at one place of the main canvas, in three tabs, are a double click.** The
  rows clicked where `into` had put the pointer, which is the same place each time, with no
  time on the events: the third click was taken as a double click on nothing, the sheet's
  own property form (`Text input`) came up and waited, and the suite stood until its
  bound. Every click of the suite carries a time two seconds after the click before
  (`click_here`). To see what a suite stands at, run a copy of it with a timer that prints
  `wm stackorder .`, each window's title and `xschem get semaphore`, and then exits.
* **A row about a pinned proc body.** `test_create_instance` held the whole body of
  `ciform::legacy`; the call is made for the window the form was opened from now, so the
  row holds the call itself with no symbol named. A row that pins a whole body pins every
  later change of it: pin the least text that proves the point.
* **A form's key of the engine's own table runs the form's door in the middle of that key's
  command (issue 2399).** The Add Wire Label form (`l`) and the Add Pin form (`p`) are
  opened by keys of the engine's table: while their door runs, the window of the key
  cannot be left, and a quiet switch away from it does not arrive. The Create Instance form
  of the Cadence key file is opened by a Tk binding and knows no such moment. A row that
  asks a form again from another window presses the form's REAL key: a call of the door
  from the suite's own script would have passed with the name still in hand in the window
  before. The cure for such a door: do nothing now, and run again from `after idle`.
* **A press on an OBJECT in one window while a thing is in hand in another** arms the
  engine's one record again (a `leaked-armed` line of `xschem fluid_trace`); a press on an
  empty place does not. A row that counts that line says where it clicks, and a row about
  "a click elsewhere arms nothing" clicks an empty place.
* **The forms' older headless rows call `arm` and `after_drop` with `winfo` stood in for
  and no `bind` at all** (`test_add_wire_label` W3 to W11, `test_sch_add_pin`). Code added
  to those procs must not reach a Tk command there: the new calls return before `bind`
  where the place's drawing area is the main canvas. Run the forms' own suites with
  `--nogui` after any change of those procs.
* **The pointer onto a point of a sheet**: the screen place is `(x + xorigin) / zoom` of that
  window's own `xorigin`, `yorigin` and `zoom` (read by a visit), from the drawing area's
  corner; `xschem zoom_full` after every load, so that the wire is inside the window. The
  answer to check is `xschem get mousex_snap` and `mousey_snap` of that window.
* **A mutant's old text is handed over as a braced word**, so its braces must pair: take a
  piece of the line that has none (`eq {busy} && $later ne {}`, not the whole `if`).
* **A row that closes a window with a thing in hand opens a red in a neighbour (issues 2378,
  2399).** The engine keeps its one record of a gesture under way open then, and `xschem
  load` does not close it: the NEXT group's count of `leaked-armed` lines was 1, in a row
  that had done nothing. The row that closes the window closes the record too (a move taken
  and given up) and says why.
* **The names read from a sheet's devices include the one in hand**: a thing that rides the
  pointer is a device of the sheet already. After a drop that arms the next name the sheet
  reads `n1 n2` with `n2` in hand; a helper says in its comment which of the two it reads.
* **Something paid at the pointer's `<Enter>` needs a pointer that really comes in.** A
  script's change of window sends no Enter, and neither does a tab brought in front while
  the pointer rests in the sheet: that second road is the tab button's own command
  (`tab_by_hand`), and its row calls that command with the pointer at rest.
* **The red of a row written for a repair is taken twice**: against the unchanged product
  when the row is first written, and at the end against the cure taken out in memory (the
  cure's mutants together in one copy of the suite), because rows go on changing while the
  cure is written and the copy can no longer run the product of before.
* **A key that closes a form takes its release with it**: `event generate <form's field>
  <KeyRelease-Escape>` after the press raises `bad window path name`, the suite dies there
  and the launcher says NORESULT with no row named. Send the press alone, and read a
  NORESULT in the suite's raw output (the launcher shows red rows only).
* **A row about the pointer AT REST must not move it between the door and the click.** The
  doors that send no `<Enter>` (a tab closed by its key, a typed change of tab) are reached
  with the pointer already in the sheet: put it there first (`into`, `onto`), then the door,
  then `click_here`, and read the state once before the press.
* **A press that is used up still sends its release to the engine.** The row reads the sheet
  after the whole click: nothing put down, the new thing in hand; and after the next click.
* **A generated press is not a real press: a real one is preceded by an `<Enter>`.** Under a
  window manager that grabs the pointer at a press (openbox does, at every click) the X
  server sends the widget a `Leave` (mode `NotifyGrab`) and an `Enter` (mode `NotifyUngrab`)
  just before the `ButtonPress`; `event generate <ButtonPress>` sends neither. A door on
  `<Enter>` therefore runs before every real press: it took the pair for the pointer coming
  in, armed, and the same press put the thing down, while the row with generated events
  stayed green. A row about "the first press" presses with `tests/headless/real_keys.py`
  (`bd:1`, read, `bu:1`, read), and a door on `<Enter>` asks the mode (`%m`).
* **To find what ran before a press, put a tag ahead of the widget's own bindings**
  (`bindtags`) that prints every `Enter`, `Leave`, `ButtonPress` and `ButtonRelease` with
  its mode, and `trace add execution` on the procs in question: the order is then read, not
  guessed.
### A tab's menu by a real pointer, and a replay row that was green on the code before (issue 2381)

* **A real right click on a tab's button runs the menu's own event loop inside the `update`
  that carries the click out.** The row's script stands there until the menu goes, so the
  click on the menu's entry is made by a watcher armed BEFORE the right click, which looks
  every 100 ms for the entry to be viewable, up to a bound, and a second bound takes down a
  menu nobody pressed (rows `T2381-H1`, `T2381-H2`). The menu comes up at the pointer; the
  pointer's walk to the entry stays inside it (leaving it destroys it).
* **The same nesting for a form that waits**: the form's call stands, so everything done
  while it is up is done by a watcher armed before the call, and the watcher closes the form
  itself by the form's own `Cancel`.
* **A form or the Command window can lie over the tab bar.** Read what lies under the point
  of the press first (`winfo containing`) and move the form away where it is not the tab's
  button, as a hand moves it; the row reports that the button was under the pointer.
* **A row "the log given again ends as the session ended" is green on a tree whose session
  itself went wrong**: the log of a session that closed the wrong tab closes the wrong tab
  again. Row `T2381-R1` also pins where the replay ends (which tab is left, how many wires),
  and that literal is what turned it red on the code before.
* **A helper that reads every tab by looking at it reads the tab in front for each while the
  window is busy** (as the first bullet of the section above): rows read `xschem tab_list`
  while the mark or the form is up, and each sheet's own count and unsaved mark after it.
* **"The window that is busy" and "the window that was pressed in" are two windows as soon as
  a tab was detached or a second schematic window is open.** Rows that held one window were
  green while the short form went into the other window's status line and said `this window`
  of a window that was free. A row about a sentence of the tab bar is made in both states
  (the form up in a tab of the main window; the form up in a window of its own, the pick in
  the main one) and reads BOTH status lines (rows `T2381-W1`, `T2381-W2`).
* **A sentence looked for from its middle does not pin its beginning, nor that it is said
  once.** `said {: nothing was closed. This window ...}` stayed green with the tab's name
  gone and with the sentence said twice. Give the sentence whole, with the name, and COUNT
  how often it stands in the Command window.
* **Which place is in front after a form closes follows where the pointer rests**, in a
  session with a window of its own: the same steps gave the main window's tab once and the
  other window once. A row after the form leaves that word and the way-back line out, and
  makes the state it needs by `xschem new_schematic switch` itself.
* **A row made with the first tab in front cannot tell "the tab in front" from "the first
  tab".** `W1` and `W2` stayed green with the short form sent to `.drw` whatever the main
  window showed. Make the state once more with another tab in front (`T2381-W3`). The same
  for a rule with two sources: where the kind of a tab comes from the look in a free window
  and from the file's name in a busy one, a row needs a tab for which the two differ
  (`T2381-K2`: a symbol under a name that does not end in `.sym`).
* **One look for the menu at a fixed moment is a flake under load.** The menu put up by
  `tab_context_menu` came later than the one look at 300 ms once in some twenty runs, on a
  machine that ran other work: the row read `no menu`. Look every 100 ms up to a bound and
  act at the second look that finds the menu shown (`menu_watch` of the suite).

### Pixels of small letters, a helper's name, and where a form stands (issue 2389)

* **Small antialiased letters hold almost no pixel of the text's pure colour.** A measure
  that counts only the exact ink colour sees a 14-pixel lower-case name start rows under its
  real top, and sees no letter at all under 8 pixels: "the clear rows between the bar and the
  letters" read 6 and then 0 for a bar that had one clear row. Take the commonest colour as
  the ink for a straight stroke drawn on whole pixels, and count ANY pixel that is neither
  the background nor a colour named beforehand (the pins') as a mark of a letter. Switch the
  grid off first: its points are marks inside a text's box.
* **A helper proc named after a Tk command replaces it for the product too.** A suite's
  `proc grab {x1 y1 x2 y2 ...}` took Tk's `grab` away from every form of the session. Check a
  new helper's name against `info commands` of a plain `wish`.
* **A form opened by a key stands where the window manager puts it, and the place differs by
  arm.** With a session log the Command window is up and the main window stands to its right:
  a form "moved beside the main window" then lay under it, the click meant for the form's
  field went to the sheet, and the letters typed after it were commands of the sheet (the
  suite then stood until its timeout, on that arm only). Move the form
  to the side that has room, bring a form's window to the front before a click into it, wait
  until `winfo containing` names a widget of that window, and type into a field only once
  `test_keyboard_where` says the keyboard is in it. A click that would fall on another
  window, or letters that would go astray, are noted in a list that the row reads.
* **The count of instances is not "the label was put down".** A label in hand is an instance
  already. Wait for the count AND for the placing bit of `ui_state` to be off.
* **A property form adds an attribute on a line of its own** (`subst_token()`), so a record of
  a saved sheet may take several lines: read records by `info complete`, not line by line.
* **A box's edge passes for a bar.** A row that read "a straight run of the ink's colour at
  the top" of a selected label was green while the selection's box lay fused with the bar:
  the run it found was the box's own edge. Take the bar's row and columns from a shot of the
  same place with nothing selected, then read, over those columns only, the rows above the
  bar in the selected shot: clear rows first, then the edge. The same reading serves the
  outline under the pointer and the thing in hand (a shot shifted by a whole number of
  pixels).
* **A fixture that writes a tick the way one road writes it tests that road only.** Every
  fixture held ` overbar=true` on the record's first line, and a reader that took records line
  by line was green; `xschem setprop` and the forms put the attribute on a line of its own.
  Write one fixture through the command.
* **Two twins compare only where their boxes were measured at one zoom.** An instance keeps
  the box of its last measure, and a text's width in units of the sheet moves with the zoom
  (the letters are fitted to whole pixels). A label measured again at the window's zoom beside
  a twin still holding its box from the load differed by more than an underscore's width.
  `xschem update_all_sym_bboxes` after the load brings every box to one zoom.
* **`xschem instance_bbox` answers in six figures.** Two heights taken at y 400 and y 900
  differ in the last figure though the boxes are the same: compare with a tolerance, or
  compare widths of labels that stand at one x.
* **A form that waits for its own end inside the key that opens it** (`tkwait window`: the
  form of a symbol's pin) does not come back to the suite's next line: the row stands until
  the suite's bound. Set the steps up with `after` before the key is pressed, with a second
  `after` that closes the form at a bound of its own. The first `after` asks at short steps
  whether the form's box is on the screen and begins then: one fixed wait is a guess about
  how loaded the machine is.
* **A box that follows the zoom is asked after a history of zooms, not at one zoom.** Zoom
  full reads the kept boxes of the zoom it LEAVES and draws after it: a box measured again
  at every zoom gave another view at every press, and a third more from twenty steps out,
  while every row that asked at one zoom was green. Rows: the fit twice in a row, from far
  out, from far in; the bytes of an export after each; the box the wiring reads at two
  zooms. Run them with a display and with none: the two arms keep different boxes. And put
  the thing that follows the zoom AT the sheet's edge: on a sheet of four labels whose names
  were the edges, no strip above a bar was one, and a change that let the extent read the
  strip again was green until a second sheet had a level label on top.
* **`xschem print` reads the COUNT of the selection, and a `select` by script leaves the
  count to its next reader.** `xschem select instance x` then `xschem print png f` wrote the
  whole view: every row about "the picture of the selection" read the sheet, and each file
  held three bars. Ask `xschem get lastsel` first, as the menu's own door does
  (`export_selection`), and make the row fail where the answer is not what was selected.
* **Whether a picture holds the bar is read in its pixels, not in its bytes.** "The PNG
  differs from its twin's" was true of nine placings whose bar lay on the picture's first
  row. Read the ink of each line from the side of the letters' tops: clear lines, then one
  line of ink by itself, then a clear line, then the letters; the twin's first ink is
  followed by more ink. An SVG's bar is asked for a pixel or more inside the frame, not for
  "inside": it was 0.4 of a pixel inside while the PNG had lost it.
* **With no display a picture's lines are as wide as the session's zoom makes them.** The
  bytes of an SVG after a zoom history differ there in every `stroke-width`, bar or no bar:
  compare the frame and the bar's place on that arm, the bytes with a display.
* **At the fit of a sheet that holds one short label, a row reads the fit and not the
  label.** The window's edge then lies on the label's own box, and whether the fit goes by
  the width or by the height follows the window's shape, which differs by arm: a stroke
  just above the box was in the SVG file on one arm and outside its frame on the other.
  Take the view a step out of the fit for a row about the label itself.
* **A mutant put back leaves a binary that still holds it.** A run of several one-line
  changes that builds only "for the C ones" runs the next Tcl change on the binary of the C
  change before it, and its red rows are the other change's. Build before every run.
* **A row that asks whether a draw site arms a flag needs a text drawn by that site.** Four
  sites (a text of the sheet, a text selected, a thing in hand, a pin's own name) had no row
  because no fixture put a ticked text through them; changing each site's own line stayed
  green. For every site that asks, one row whose fixture goes through it.

### Reading a saved sheet's wires and shapes, and counting undo steps (issue 2390)

* **A wire with an attribute is two lines of the saved file.** xschem writes the wire's own
  net name after the attributes on a line of its own (`N 0 0 100 0 {bus=true` and then
  `lab=#net1}`), so a reader that takes the file line by line gets a record with no closing
  brace, and a list of such records is no list. Read the whole text and match a record up to
  its closing brace (`regexp -all -inline -lineanchor`; `-line` stops a `[^}]` at the line
  end), then take `lab=` out.
* **A click at the sheet's origin can be saved as `-0`.** Measured with no display and
  clicks by `xschem callback`, and with a display and real clicks, in the tree before the
  issue and after it (`N -0 0 100 0`). A row that compares saved coordinates reads `-0` as
  `0`, or draws away from zero.
* **A device moved by a verb and the same device moved by the key need not leave the same
  wires at its OTHER pins.** A row about the feed of one pin reads the wires of that feed
  (by where they lie) and counts slanted wires over the whole sheet; it does not compare the
  whole list.
* **A row that reads nets and kept segments does not see a slanted wire.** Row S6 of
  `test_move_landing_1822_1824` held an accepted move whose sheet has one. A row about what a
  move leaves counts the wires that are neither horizontal nor vertical too.
* **The suites of `tests/headless/wireedit/` are not registered and not in a `test_*` glob of
  the top folder**, and they hold rows of the move's passes that no registered suite has (the
  tapped leg of `test_wireedit_31`). A change of `src/move.c` runs `run_wireedit.sh` too. It
  starts xschem in the root of its tree, and each of its suites leaves the autosave of an
  untitled sheet there (`untitled~.sch`, `untitled_unsaved_<date>_<time>*.sch`): look at
  `git status --short` after it, in every tree it was run in.
* **A change to a pass of the move is read by a differential on the tree's own sheets, not
  only by its rows.** A repair of `insert_exit_stubs` was green on every suite and on its
  own fixtures, and on the tree's sheets it changed what every T gets after a move and made
  the NEXT move refused. The instrument: copies of the tree's sheets, a fixed sample of
  devices, each moved several ways (and two moves one after the other), the saved sheet of
  the tree before against the tree after, byte for byte, with the moves each tree refuses.
  Where the pass is meant to change nothing, "no step differs" is the acceptance; where it
  is meant to change something, every differing step is read.
* **Records sorted as text put `N 2000 ...` before `N 300 ...`.** A row that takes "the
  first n records" of a sorted list takes the fixture's own far wire with them. Leave the
  fixture's objects out by value before taking a range.
* **There is no `xschem get` for the undo position.** Count steps by what `xschem undo`
  takes: one undo after the second object leaves the sheet as it was before the second, the
  next as it was before the first; that also shows that what was set between the two was no
  step.
* **A list written over several lines is not `eq` to the same list built by `lappend`.**
  Pass the literal through `lrange $want 0 end` before comparing it as a string.
* **With the stock settings a wire ends at the click that puts its piece down**
  (`persistent_command` is 0), so "a second piece of the same run" exists only with the
  user's settings. A row about what happens between two pieces says which settings it has.
* **`i` is Create Instance only with the Cadence key file**, whose Tk binding runs `xschem
  create_instance`; `l` and `p` are rows of the key table. A row that wants that form with
  the stock key table runs the command.
* **Many suites given to ONE start of `run_suites.sh` share one test home.** A suite red in
  the middle of such a list may be red by the order: `test_more_sentences_in_status_line_1988`
  gave `RESULT: 4 FAIL` as the third of `test_form_frame_in_view_2155`,
  `test_run_keyboard_stays_2121` and itself, and was green alone. Before blaming the change,
  start the red suite alone, and start the same short list on the tree before: the same rows
  red there say it is the order.
* **A false statement of the quiz bank is kind `myth`.** `shipped` with `ok false` is refused
  when the bank loads, and the fence then counts one question fewer (rows `A1`, `A2` of
  `test_startup_quiz`).
* **A row about a death starts the program as a child and reads how it ended; the signal
  handler EXITS, it is not killed.** `sig_handler()` (main.c) prints `FATAL: signal <n>` and
  `while editing: <cell>` and calls `exit(1)`: Tcl's `exec` reports `CHILDSTATUS` with status
  1, not `CHILDKILLED`, so the row reads the child's output for the `FATAL` line (and takes
  `CHILDKILLED` and status 124 as two more named ends). The child sets `::XSCHEM_TMP_DIR` to
  a folder of its own WITH a trailing slash (`create_tmpdir()` joins the two words with
  nothing between): its undo folders and the emergency folder the handler keeps are then
  under the suite's scratch folder, never in `/tmp`. The child writes what it is about to do
  to a file before each step, so the row's red names the step (`signal 11 after `device 1
  one grid right``). Model: `tests/headless/test_pin_with_no_name_2392.tcl`.
* **`xschem instance_nodemap <n>` begins with the instance's name, and an instance with no
  name gives a list with one word fewer.** Read the pairs from the end, or drop the first
  word only where the count is odd; a pin with no name is shown as `--ERROR--`.
* **A row that reads a written Verilog netlist reads the file's form, not the back end's
  `fprintf`.** `verilog_block_netlist()` prints `input A ;` and `wire A ;`, and the file that
  `xschem netlist` leaves declares the port in the module's head, `input wire A,`: what was
  written is worked over before it lands. A port whose pin has no name is not in the file at
  all. Print the file once and write the pattern from it; row D5v of
  `tests/headless/test_pin_with_no_name_2392.tcl` was red on a right tree for it. And a move
  scripted with `xschem move_objects <dx> <dy> stretch` is not the move of the key `m`: that
  one is logged `kissing stretch` (it also lays the stub between two pins that sit on each
  other). Rows about a connected move use the user's words.

### Rows about slanted wires after a move, and a fixture for a feed laid along pins (issue 2393)

* **Count slanted wires by NUMBER, not by place.** "A slanted wire stands where the loaded
  sheet had none" is also true of a wire slanted as its author drew it that the move shifted
  or took by one end. A row that says a move MAKES no slanted wire compares how many there
  are, or names the drawn ones and asks that no other is there (row `B2393-T3`).
* **Where the stretched feed of a moved pin is laid depends on what holds the feed.** With a
  net label at its far end the label rides and the feed is moved whole; with a corner, or a
  pin that stays, the feed is moved whole and a jog is laid at the far end. The feed is laid
  from the pin's old place to its new one (up a column of the device's own pins, when the
  device moves along the column) only where moving it whole would strand something that
  stands on its middle, a wire label for one (`FLUID_MLH_SPANLOSS` in `fluid_ml_hazards()`;
  the `FLTRACE elbow:` line of the move's trace shows the two corners' hazards; row
  `B2393-P4`). A fixture built to make a feed cross pins is checked by its wires after the
  move before any row is hung on it.
* **A move of two devices whose second step is "the one device again" can land a pin on the
  first move's copper**, which is a connection the user's own move makes and is accepted with
  the refusal on: such a row asks "made, nothing slanted", not "the nets as before" (row
  `B2393-P3`).
* **A row about wires does not read where a label that was NOT picked stands.** Whether a move
  carries such a label is another rule's (issue 2394 changes it), so a row that listed every
  instance's place went red when the two were joined. Read the label's NET where the label
  matters: a wire that has its name only from that label proves by the pins' nets that the
  label is still on it (row `B2393-P4`).
* **A join of two nets that hold only labels does not show in the pins' nets.** A fixture for
  "the new copper lands on another net" puts a device on that net, or the row reads the move's
  verdict with the refusal on (it counts labels) and asks that the sheet with the refusal off
  is the same sheet (rows `B2393-Q1`, `B2393-Q2`).
* **The device that makes a net visible stands clear of the rows the move lays wires on.** A
  capacitor put on the comb of row `B2393-Q3` so that its net column could see a join stood
  first with its body across the feed's row: the outward search will not go through a device
  that stays, the row's answers changed, and the row was red for the fixture, not for the code.
  Put it on the far side of the other net's copper and run the row before trusting it.
* **A sheet of the tree can hold two instances of one name.** `xschem_library/examples/nand2.sch`
  has two transistors named `m1`. A probe that reads nets by instance name
  (`xschem instance_nodemap m1`) answers for the first of them for both, so a line like "pin s
  of m1 changed its net" can be about the other device. Key pins by instance NUMBER and place,
  and read the move's own `pchg:` trace lines (place and net) when the two disagree.
* **With `fluid_editing` off a row sets the two variables after `sheet`** (the suite's `user`
  puts them back at every sheet): `set ::fluid_editing 0 ; set ::wire_exit_stub 1`, then
  `user` again before the next group (row `B2393-G1`).
* **Two moves in a row with the selection KEPT are another road than two picks.** `mv` of
  most suites unselects after each move; what the first move leaves selected (a stem that was
  cut: which piece keeps the record) only shows when the second `xschem move_objects` follows
  with nothing between (row `B2393-S1`). A first move the plain form refuses is counted, not
  read as a second move that was not made.
* **A change to what a move grabs needs a label nobody picked on each kind of pin it reaches.**
  The label's ride reads `wire[].sel` too: ties that began to ride with their device took a
  label on a tied pin along and left its short wire with a free end, and no row of wires and
  nets saw it (the nets were kept, nothing was slanted; the NEXT move was refused). Read where
  the label stands (`places`) after the first move and make the next one (rows `B2393-O4`,
  `B2393-O5`); a move and the move back must give the loaded sheet again.
* **Two labels on one net: the first of the sheet names it, so put the label under test first
  and give it a name of its own.** With the same name on the pin's label and on the feed's far
  label, "the nets are the loaded ones" cannot see the pin's label off its net; with the pin's
  label second, the far label's name is the net's and it cannot either.
* **A label that stays on a short wire is a new place in the pin column: make the move that
  brings another pin of the device onto it.** The move's check takes a free pin that comes
  down on something that stood there as the user's own connection, and a first row of "the
  label stays, the next move is made" never asks it (row `B2393-O6`). A sheet pin (`ipin`,
  `opin`, `iopin`) on the same place never rides and needs the same row.
* **`touch(x1,y1,x2,y2,xa,ya)` with a first segment of no length** answers yes for every point
  with the segment's row: "is this point on that wire" is asked with the stored (ordered) wire
  first and the point last.
* **A row about a move with the wires is run with both forms of the move, the user's first.**
  `xschem move_objects dx dy kissing stretch` (the key `m`) may add a wire at a touching pin,
  so the END counts a pin that leaves its net as a refusal where the plain `stretch` lets the
  move through and lays it another way. A fault of the exit-stub pass that slid a feed off a
  pin of its own net was green in every row that used the plain form only and red with the
  user's form (rows `B2393-O1`, `B2393-O2`).
* **"The next move is refused now" compares two sheets when each binary moved its own.** The
  first move leaves a different sheet on each binary; give both the SAME sheet (save the one,
  load it in the other) before calling the second move's refusal a fault of the newer one.

### A wire that looks like a leftover may be working while the move runs (issue 2397)

- **"Leave the leftover out" passed every arrangement made for it and broke a sheet of the
  tree.** The short wire that the press of a move makes for a label on a pin is left with a
  free end when the label goes with the pin. Not making it cleared every row on arrangements
  of one device, one feed and two labels, and refused a move on a real sheet: the label ride
  is applied after the END's passes, so while they run the short wire is what keeps the label
  on its net and the net on its name, and with unnamed nets the passes lay feeds onto each
  other. Arrangements with ONE named net cannot show that: nothing is there to be shorted to.
  Before a cure that removes copper at the START of a move, run the move on sheets with
  several named nets side by side (the list probes), and read a refused step's trace for the
  names the nets had during the attempts (`FLTRACE pchg: ... snap=<name> now=#net<n>`).
- **A row "there and back is the loaded sheet" says nothing when the first leg is refused**:
  the move back is then a real move from the loaded sheet, and the row is red for a reason of
  its own. Give such a move a row of its own that asserts the refusal (row `F2397-C4`).
- **The free end that a row counts must be told from the user's own.** A wire the user drew
  with a free far end has that free end after the move too; a wire picked with its device and
  moved by the length of its part beyond the pin brings its own free end exactly onto the
  place the label left. The cure took that end for the leftover's until a row moved such a
  wire (rows `F2397-C2`, `B2393-O7`): build the row where the two coincide.
- **Count the free ends that are GONE as well as the ones that came.** A probe that named only
  "a free end the loaded sheet did not have" passed a walk that took out the copper between a
  pin and a free end the user drew: the end was gone with its wire, so nothing was loose. Read
  both sets against the loaded sheet (the ends that came, the ends that went), and for a wire
  the user drew assert its free end by place (row `F2397-D4`).
- **A scene of a real sheet goes into a suite by its mechanism, not by its looks.** The piece
  left hanging on a tail came only where the move fell back to the rigid relay and the short
  wire was laid anew in three pieces; the same tail on a resistor never showed it, because
  there both orthogonal routes keep the nets. The fixture needs what makes the attempts fail
  (other fed pins of the same device, moved by their pitch): read the move's trace for
  `ROLLBACK` and `ACCEPT` before building the row (group D).
- **The hash of a saved sheet cannot see a wire left in two pieces.** With `autotrim_wires` on
  a save writes collinear pieces as one wire, so two programs that differ only by a split in
  memory save the same file. Compare `xschem get wires`, or the wire list in memory, beside the
  hash; and compare two kept sheets as copper (the union of their wires), not as wire lists.
- **A second move of a picked wire must pick it where it now is.** A probe that picks "the
  wire over 440,-40" again after the first move passed on the tree before only because the
  leftover lay there, and stopped with an error once the leftover was gone.
- **A fixture cut down from a sheet must keep what made the PRESS what it was, not only the
  wires of the scene.** The far label of `xschem_library/ngspice/counter_6bit_ngspice.sch`
  was first rebuilt as two devices and two feeds; the row stayed red after the change that
  cured the sheet. The sheet has a label on another, bare pin of the moved device: the press
  ties those two by a short wire, `xctx->kissing` is set, and the mark is made only then.
  Before cutting a scene down, read in the trace of the real move which of its objects the
  press touched, and keep them (row `F2397-D8`: the label `lk`).
- **Measure a cure that cuts wires with the refusal off as a setting of its own, against the
  program before it, line for line.** With `fluid_enforce_invariants` 0 the moves that the
  refusal refuses are MADE, on sheets the cure never sees with it on: there the short wire
  lay over another pin, the walk cut it back to that pin, and the next move dragged that end
  (a slanted wire; a join that the move back no longer healed). The rows of the first form
  ran the refusal off only in moves that are made either way. A list of scenes, each moved
  with every setting and then moved again, compared by key with the same list on the program
  before, finds it; and "the same as before, in every line" is a rule that such a list can
  hold (rows `F2397-A3`, `B7`, `D2`, `D8`).
- **`run_suites.sh` shows the verdict and the `skip:` lines, not a suite's own lines.** A line
  a suite prints for a scan is not in its log: write it to a file named in the environment,
  and take the block out again.
- **What a refused move says with no display** is read in a process of its own
  (`nodisplay_move` in `tests/headless/test_exit_stub_no_slant_2393.tcl`, after
  `test_through_wire_stays_and_far_label_stays_2394.tcl`): the line on its standard error, and
  `fluid_last_move_dev_merges` for a script. Compare that variable with 0, not with a count:
  one short of two pins is counted once for each pair it joins (rows `B2393-O6c`, `B2393-O8`).

### A fault that looks like one already cured is measured before anything is built (issue 2386)

- **The order of the feeds in the sheet decided whether the fixture showed anything.** A block
  with fed pins 20 apart, dragged 40 along its pin column: with the feeds written into the
  sheet from the top pin down the drag is refused and the sheet is as it was; in the order of
  the bench the fault was seen on, the rigid relay is kept and the drag is made. A fixture cut
  down from a sheet keeps the file order of the wires at the moved pins, and the first thing
  read of a new fixture is whether the move was made (`fluid_last_move_net_change`,
  `fluid_last_move_violations`, `fluid_last_move_dev_merges`), before any count of free ends.
- **Compare saved sheets after a netlist, and under one file name.** A netlist writes each
  wire's `lab=` into the wire, so a sheet saved before the first netlist differs from every
  later save by those attributes; and `xschem saveas` under a second name renames the sheet,
  so the netlist written after it differs in its head. Row `H2386-R3`: the netlist first,
  then every save of the comparison under the one name.
- **Name a mutant's red rows after it is built, never before.** The guard for a picked wire in
  `label_ride_drop_tails()` taken out alone reddened no row of the suite: in the row built for
  it (`H2386-C3`) the wire's id from before the press stops the walk first, and the row is
  red only with both taken out. Say which condition a row holds by the mutant that was seen,
  and where a guard is held by another suite's row, name that row.
- **While a device is in hand the labels at the far ends of its feeds stand off their places**
  (on the relay's slanted wires), so every feed's far end reads free. A row that counts free
  ends in hand counts on the side it is about (`H2386-P2`).
- **A row written after the cure landed is seen red by a mutant of the cure, and run on the
  tree before as well.** Green there says the rows hold what is; the mutants say each row can
  fail; the rows that stay green under every mutant are named as what the fault never touched
  (the netlist, the undo), not counted as its fence.
- **The first fixture had ONE pin on the labelled side, and the door needed two.** The leftover
  that was still there came only where the labelled pin moves down into the row of another FED
  pin of the same device, by exactly their pitch: the short wire's bend then falls on a place
  where a wire of the loaded sheet ended. A second block, with two pins on that side, showed
  it in two of its drags. Vary what stands on the other pins of the SAME side, and drag
  by the pins' own pitch, before saying "every neighbour".
- **A matrix of drags that is the same before and after says nothing about a guard it never
  reaches.** With the walk's stop taken out altogether the same matrix did not change in one
  line: none of its drags gets as far as the stop. What fences the stop was found the other
  way round: many scenes run under the two mutants of the new question (it always holds, it
  never holds), and the scenes that DIFFER between them are the ones where the stop decides
  (rows `H2386-K1`, `H2386-K2`). Run the matrix under the mutant before calling it a fence.
- **"The same after the drag" is true of a drag that was never made.** Rows that compare the
  netlist, the undo and the saved sheet before and after a drag were green under a mutant
  that made the drag refused. Such a row also reads where the device stands after the drag
  (`H2386-P3`, `H2386-R3`).
- **A row that reads one side of the sheet passes over what is left on the other.** The row
  for the drag there and back read the labelled pin's side and was green while a wire of one
  snap step stood, one end free, at a fed pin on the other side. A known leftover that is not
  cured gets a row that reads the whole sheet and expects it (`H2386-C4b`), so that the day it
  goes, or grows, a row says so.
- **Statements that only the repaint reads cannot be held by a row.** The last statements of
  `label_ride_drop_tails()` bring the selection's list in step; with them taken out every row
  is green and the list read by a script while the device is in hand is the same, because
  each command that reads it brings it in step itself. Say so in the issue's Limits rather
  than write a row that cannot fail.
- **A question with two flags and two ends needs a row for each.** The walk's new question
  reads "picked whole" and "this end taken along", for a wire's first end and its second. The
  rows of the door held one of the four: the feed ran to the right of its pin (the held end
  its first), and the wire picked whole stood nowhere on the short wire's way. With either
  other flag not read every row was green, while a second door (the bend on the place the
  picked wire's far end stood on) and the door mirrored were open again. Mirror the fixture,
  and move the device by the picked wire's own length, before saying a condition is held
  (`H2386-D4`, `H2386-D5`).

### A new line of the netlister, and a check of every sheet of the tree (issues 2401, 2402)

- **Write `XSCHEM_LIBRARY_PATH` as a script's own global, not as `::XSCHEM_LIBRARY_PATH`.**
  A script that loads sheets from other folders adds them to the search path. With the
  name written `::XSCHEM_LIBRARY_PATH` the path the program searches did not follow, and
  more than a third of the tree's sheets loaded with symbols missing; with the plain name
  at the script's top level it did. A scan that reports nothing on a sheet whose symbols
  are missing has checked nothing there: count the missing symbols and say the number.
- **What is highlighted can be read without a picture.** `xschem unhilight_all`, `xschem
  unselect_all`, the command under test, then `xschem select_hilight_net` and `xschem
  selected_set` give the names of the instances a message highlighted (`W2401-C4`,
  `N2402-C5`). There is no `xschem get` for them.
- **"No netlist byte changed" needs a netlist this change did not write.** The suites hold
  the netlists the program wrote before the line existed, written through a switch of the
  suite itself (`W2401_GOLD_OUT=<folder>` started on that program), so the fixture and the
  row cannot drift apart. Keep the row over EVERY format: a mutant that changed an
  instance's name while the messages were written reached the VHDL netlist and not the
  SPICE one, and one of the five byte rows was red.
- **Two builds' netlists differ in their paths before they differ in anything else.** A
  comparison of every sheet's netlist by md5 between two copies of the tree said every
  file differed; the differences were the tree's path, the throwaway home and the netlist
  folder. Make those three the same text first.
- **A row that says "nothing is said here" is green on the code before by nature.** It is
  seen red only with the guard taken out, and a class may be held by two guards: with the
  tEDAx return of `erc_width_mismatch()` taken out the tEDAx row stayed green, because
  `netlist_line_of_instance()` answers 0 there as well. The mutant has to take the class
  out, not one line.
- **A check that reads names must not raise the parser's box.** `expandlabel()` shows a
  modal box at the first name of a run that does not parse, once (`yyparse_error`). A check
  that reads pin and net names nothing read before would raise it in `xschem
  check_schematic`, and a suite without a display would not see it. Hold the flag around
  the reads and give it back.

### A name that is no list, in a row's own name too (issue 2403)

- **A brace with no partner inside a braced row name ends the suite before its first
  row.** `check {... a name R{5 ...} ...}` makes the whole file an incomplete script:
  `run_suites.sh` shows `NORESULT`, and the error (`missing close-brace`) names no line of
  the row. Write the brace in words (`R, the brace, 5`) and build the name in a variable.
- **Run the suite on the code before and read it row by row.** A new proc that is not
  there yet ends the script at its first call, and every row after it is unseen, not red.
  The suites call such procs through a `safe` proc that answers `{ERR <message>}`, so that
  each row fails on its own.
- **Drive the command the user runs, on a copy.** `chksave::run` raising no error does not
  say that `check_and_save` saves: the row calls `check_and_save` on a copy of the sheet
  in the suite's own folder and reads the file and the status line (`C2403-E1`,
  `C2403-E2`). The status line is `xschem get statusmsg`.
- **Drive the menu entry on the sheet the fault was met on, and read every row of the
  report.** The suite's own fixture put the instance with the failed name script on a net
  of one, and its rows were green. File > Check and Save on the sheet of the report (the
  same instance on a net of four) showed a second row about it, a width line with the
  cure `Make the net 1 wide` for a net that was drawn right. A fixture made for one row
  does not show what a neighbouring check says of the same object (`C2403-N1`,
  `C2403-N2`).

### What a second reading found behind three green suites (issues 2401, 2402, 2403)

- **A sentence that names an element or a net is held against the netlist of EVERY printer
  that can write that line.** The width sentence was derived from one hand-out and checked
  against SPICE, Spectre and the Verilog port list. A line made from `verilog_format`
  writes a pin of several bits another way (the bundle whole for one element, one net for
  each element of a vector), VHDL a third, and there the sentence named an element that
  gets no such net. A row for a sentence reads the netlist line beside it, for each
  printer (`W2401-V1` to `W2401-V5`); where the hand-out was not measured the sentence
  says less.
- **A mutant's row needs a fixture where the fallback answers something else.** With the
  blank taken out of the ends of a name, `x1[1..0] (devices/res.sym)` was still read
  whole: the older cutting behind it stops at a colon, and the name holds none. The row
  uses `x2[3:0]` (`W2401-S8`). The same for a rule held by two tests: every comment line
  of the fixtures also lacked `@name`; the row needs `* @name @pinlist` (`W2401-P1`).
- **A value with a blank needs its quotes in the sheet's text.** `{name=R1: width
  value=1k}` makes an instance named `R1:`; the fixture writes `name="R1: width"`.
- **`xschem selected_set` answers every name between braces.** Compare it as a list
  (`list {*}[xschem selected_set]`), or a name without a bracket reads `{pin}`.
- **On a display a name the parser cannot read stands at a box.** The first such name of
  a run raises `Syntax error in identifier expansion` and waits for an answer: a row that
  checks such a sheet on the display arm ends at the suite's timeout, with nothing said
  of its cause. From the first such sheet on the suite counts `tk_messageBox` instead of
  showing it, and gives the command back at its end. The count is also the only way a
  row sees the parser's flag: no box at a check of a pin name the check reads newly, one
  box at the next check of an instance name, none after it (`W2401-D5`).
- **An order of asks is seen with execution traces.** `trace add execution` on the proc
  and on `xschem` (filtered by its subcommand) writes down who was asked first, without
  renaming anything (`C2403-O1`).

### A highlight is three things, and a row reads only one (issues 2401, 2402)

- **The mark, the pixels and the road are three questions.** `xschem select_hilight_net`
  after `xschem check_schematic` reads the MARK on a road no designer takes. On the roads
  they take the answers differ: a netlist run (the button) draws the instance in the
  highlight colour and keeps no mark, so the next redraw undoes it; Check and Save keeps
  the mark and draws nothing until the next redraw. Before a paper says "highlighted",
  measure the mark AND a picture of a private display, right after the action and again
  after a redraw, on the button and on the menu entry (rows C4 and C5 of
  `test_width_mismatch_2401.tcl` hold the marks; a probe held the pixels).
- **A picture of the display must be taken before the marks are read**: reading them by
  selection draws, and a window moved over the sheet exposes it and draws it too.
- **A rule that is true for the format it was measured in is not a rule for all four**:
  "a bundle of one net is passed over" held where the netlist hands the bundle out net by
  net, and not where a Verilog line writes it whole. Tie a pass-over to the condition that
  was measured (`exact` in `erc_width_mismatch()`), and give its row one format where the
  other answer is right.
- **A row placed after a `xschem load` of another sheet reads that sheet.** A row added
  under a section must load its own fixture (the Spectre row of `only_toplevel` first read
  the block as the top, and was red for a reason of its own).

### A row that puts a proc in a modal box's place does not meet what the box's event loop runs (issue 2412)

A box (`tk_messageBox`, `alert_`, any `tkwait`) runs the event loop until it is answered:
bindings, timers and idle work of the whole program run while the C function that raised
it stands in the middle of its work. A row that replaces the box by a proc that returns at
once (`proc tk_messageBox {args} { incr ::n ; return ok }`) reads the box's text and count
and nothing else: row `L2404-D3` said `a second netlist once more` and was green on a
program that ended with signal 11 at exactly that second netlist, where a `<Visibility>`
binding ran under the box and freed what the netlister had just allocated.

* A row about a road with a box in it meets the REAL box: find it by its window
  (`*__tk__messagebox`, button `.ok`, text in `.msg`) from an `after` script and invoke its
  own button, so that it is the box's event loop that runs the answer. The child's mode
  `road` in `tests/headless/label_parser_ends_child.tcl` is the model; count a box once
  (it is still mapped for a moment after its button was invoked).
* Such a row runs in a child with a timeout: a box nobody answers stands until the timeout.
* A box that is raised when the program is idle (the parser's, since this issue) is not up
  when the command returns: a row with a stand-in proc reads its count after
  `update idletasks`, a row with the real box waits until no box is found.
* Do the road twice and three times, and with a mark on the sheet: this fault needed the
  marks a first netlist leaves.

### A row about input that does not end runs in a bounded child (issue 2404)

- **A row that hands the program a name it may never finish (or may take all memory for)
  starts a child process under `ulimit -v` and `timeout`**, as `kid` of
  `tests/headless/test_label_parser_ends_2404.tcl` does with
  `label_parser_ends_child.tcl`. A red is then a child that died; the suite goes on to its
  next row and the machine keeps its memory. The same holds for a measurement by hand on
  the code before the cure. The in-suite watchdog does not cover this: a loop in C never
  reaches the event loop.
- **The child's script is named by an ABSOLUTE path** (`set here [file dirname [file
  normalize [info script]]]`). The gate hands a suite its own path relative to `tests/`,
  and a child that is started from a folder of its own (`cd "$dir" && ... --script
  "$child"`) then finds no script: with `-q` it ends with status 0 and not one word, so
  every row behind the child is red and nothing says why. Both launchers make the path
  absolute and hide it (the lesson of issue 2239, in section 5, met again): this suite and
  `test_new_name_search_ends_2417.tcl` were green in every targeted gate and red on both
  arms in the whole regression of 2026-12-29, the first one five hours after it landed. A
  suite that starts a child is run once through `tests/run_regression.tcl` itself (a copy
  of it with the three lists cut down to that suite) before it is registered.
- **Seen red against the program before the cure, by its binary and this tree's suite
  file** (`<before>/src/xschem --script <this tree>/tests/headless/<suite>.tcl` through
  the armed launcher): possible only because every row that hands a name to the parser is
  in a child, THE MATRIX TOO. Its names end on today's program; after a slip in one of the
  loops that make indices they are the names that do not, and the process that takes the
  memory would be the suite itself, under `run_suites.sh` and the regression, which give
  it a timeout and no ceiling.
  The mutant whose stepped loop never ends costs row M2 and nothing else, and row M4 holds
  that the suite's own text calls the expander nowhere. Rows the old program passes (the
  matrix, the bound itself) need a mutant each.
- **"Nothing else moves" is a matrix over a fixture the OLD program wrote**, through a
  switch of the suite (`LPE2404_GOLD_OUT`), not a list of expectations typed by the one
  who made the change. Names the old program dies on cannot be in it; say so beside it.
- **An expected value written as a list over several lines is not `eq` to the list the
  code builds**: the line ends and the indent are part of the string. Build the
  expectation with `[list ...]`.
- **The multiplicity `expandlabel` answers is not a count of names where an index is a
  parameter**: `a[w-1:0]` counts -1, `a[w-1:0],b` counts 0. A bound tested on it is passed
  by such a list; count the names of the text.
- **A bound is measured at the callers, not at the function it guards**: the parser ended
  at a bound sixteen times the one it has, and a netlist of a net label that long did not
  (a step of the netlister grows with the square of the names). Measure every road the
  input takes, at the bound's own size, in a bounded child, before the figure is written.
- **A row that reads a box's text reads it whole but for what moves** (`box` of the child:
  every line but the sheet's path): a row on the first line only would not have seen a
  line added to a plain syntax error (rows T3 and D7; the mutant that adds it is red there).
- **A leak in a path that gives up is a slope between two processes**
  (`src/track_memory.awk` over `-d 3 -l <log>`, rows K): the mutant with no
  `%destructor` and the mutant whose rule frees nothing of its own are both red there.
- **The label parser's count is not its verdict, in either direction** (issue 2411):
  `xschem expandlabel` answers a count below zero for most names it cannot read (`RA[3.`,
  `x1,`, `2*`), but for `A.`, `A..` and `A:` it stops at the last character, answers `A 1`,
  and raises its box all the same; and it answers a count below zero WITH NO ERROR for names
  it reads and the forms place: a range that holds a parameter (`DIN[width-1:0]`, the pins
  of `xschem_library/logic`) and a list that collapses to nothing (`0*A`). A judge of "can
  this name be read" that goes by the count, alone or beside something else, is wrong one
  way or the other: the first cut of `xschem expandlabel_why` asked `count < 0 || yynerrs >
  0` and refused the library's own pins. The parser's word is whether it called its error
  function, `yyerror()`. Bison's `yynerrs` alone is not that either: it counts the grammar's
  own syntax errors, and an error the parser calls BY HAND (a negative multiplier) leaves it
  at 0, so `yyerror()` counts into it too; and a name refused before the parse (a piece too
  long, issue 2413) has a reason and no parse. Rows J2, J5 and J6 of
  `test_no_syntax_box_while_typing_2411` hold one name of each kind; a second reader's
  oracle (every name against the box of the program before, a netlist run before each)
  found what the first cut's rows did not hold.
- **The parser raises ONE box between two netlist runs** (`yyparse_error`: 0, then -1 until
  the next `xschem netlist` or the key of a netlist sets it to 0 again). A row that counts
  the box for a second name in one session counts 0 for the wrong reason: run a netlist
  before each name (`box_back` of that suite), and say so in the row.
- **A box raised from inside a command that a key started is seen only with the event loop
  running while the keys are made**: `exec` of the key maker blocks the loop, the keys
  queue, and the box comes up after the last one. Start the key maker through a pipe with a
  `fileevent` and `vwait` its end (`rk` of that suite), and type one key at a time where
  the row says at which key something happened.

### A count for every bit, and rows that say a line is as it was (issue 2407)

- **A fixture sheet finds its own symbols only through the search path.** A sheet under
  `tests/headless/fixtures/` that names `bb_adc8.sym` is not looked up beside the sheet:
  the suite puts the fixture folder in front of `XSCHEM_LIBRARY_PATH` (the plain name, at
  the script's top level). Without it every row runs over a sheet of missing symbols and
  says so only as `Symbol ... not found` among the findings.
- **"As it was" is a file the code before wrote, and a mutant for each way it can break.**
  The rows that say one-bit nets, the sheet's own pins and global nets read as before are
  green on the code before by nature. The sheet `scalar.sch` is compared line for line
  with what that code wrote (`F2407_GOLD_OUT`, row `F2407-S1`), and three mutants were
  seen red there: the direction read for a one-bit pin, the sheet's pins counted, the
  global nets counted.
- **A list of names with brackets is not `eq` to the same names written between braces.**
  `split` gives `{T[7]} {T[6]}`; the row's `{T[7] T[6]}` is another string. Compare
  `[list {*}$got]` with `[list {*}$want]` (row `F2407-R3`).
- **The parser's box is counted from the first row that hands it a name it cannot read,
  not from the row about the box.** The mutant that asks the expander without `-nobox`
  stood at the real box in a row before the stand-in was installed, and the run ended at
  the launcher's timeout: a TIMEOUT where a red row was wanted. The stand-in is installed
  before the first such row (`F2407-R4`), and row `F2407-D3` is then red by the mutant.
- **A name for a round trip comes from the expander.** `y[09]` alone expands to itself; in
  a list it is `y[9]`. A row that writes names as ranges and expands them again takes
  names the expander gave (`x[0:2],y[09:10]`), never one typed with a leading zero.

### A pin that is not counted, and a mutant that stayed in the binary (issue 2408)

- **A source file put back with its old time leaves the mutant in the binary.** A C
  mutant was applied, the binary made, the file put back by a copy that kept the file's
  first time: `make` saw nothing to do, and every later run was a run of the mutant (the
  suite's own rows were red on "clean" code, the netlister wrote `open  net`). Put a file
  back with a NEW time (`touch` it), make, and ask the binary itself before trusting a
  run: `strings src/xschem | /usr/bin/grep -c '<a string only the mutant holds>'` is 0.
- **Width says what a bundle is, the spelling does not.** The first cut took every name
  with a bracket, a comma or a colon for a bus. A scan of every sheet the tree tracks
  showed an instance named as a slot (`U5:3`) and a net written as one bit of a bus
  (`S[5]`) worded and weighed as bundles. Ask the expander how many names a name stands
  for; and scan the tree's own sheets before the commit, because no fixture written from
  the issue's own example holds a name like those (rows `F2407-B6`, `F2407-S1`).
- **"No netlist changes" is a row per sheet and format against files the code before
  wrote**, with the fixture folder written as a token (`<F>`) so that the file holds no
  path of a copy (`T2408_GOLD_OUT`, rows `T2408-N1`). Its mutant is one that cuts a name
  in the node table: a mutant in the messages cannot redden it.
- **A rule that takes something off a count needs a row where nothing is left.** With the
  taps taken off every net, the tapped end of a tap that leads nowhere lost its `open
  net`, and a bus that only two taps are on gained one. The sheet `tap_only.sch` holds
  both and its messages are compared with those the code before wrote (row `T2408-M1`).

### A rule made stricter, its cure, and a door that is measured (issue 2409)

- **Follow the cure the sentence names before the sentence ships.** The first cut said of
  a pin of five bits on `LO`: `a rail on this pin is written 5*LO`. Followed as a user
  would, by renaming the wire's one label, the error moved to the source's pin of one bit:
  a wire has one name. The cure is a label of the pin's own, and the sentence now says so.
  Row `E2409-R5` holds the rename and what it gives; row `E2409-R3` the cure that works.
- **A stricter rule changes another issue's suite: read each new answer, then argue it.**
  `test_width_mismatch_2401.tcl` went red on most of its sentence rows. Each new expectation was derived
  from the rule first (which instances of the sheet now fail it, and why) and only then
  compared with what the run printed; a row whose count moved got a row that names the
  new line (`W2401-A6`, `W2401-B6`), not only a new count.
- **What a door WOULD do is measured with a mutant that does it.** "Would the Netlist
  button turn red if the line counted?" was answered by a build that counts it and the
  same probe on both builds, door by door, not by reading the code. The row that says the
  line is NOT counted (`E2409-X1`, `E2409-D3`) is red on that build.
- **A row that is green on the code before by nature needs a mutant, and a netlist row a
  mutant that writes into a name.** The check writes no netlist, so no mutant of its
  sentences reddens "the netlist is what it was"; one that cuts the node name it reads
  does (`E2409-N1`, `E2409-R4`).
- **A no-connect is a pin for the counts.** The first cut of issue 2409 made a no-connect
  of the wrong width not count: every bit it used to waive was then said again, bit by
  bit, at a netlist run, and the answer of `xschem netlist` turned on sheets that are
  right by their own idiom (one plain no-connect on a whole bus). The ruling took it back:
  the line is said, the counts are left. Scan the tree's own sheets for the ANSWER a rule
  changes, not only for its lines. The row `E2409-G1` compares the nets Check and Save
  names with those the netlist run names, and `E2409-X1` holds the answers.
- **A count of one sheet is not a verdict on the design.** "Not driven" was an ERROR for
  an input alone on its bits; on the tree's own sheets most such rows were false (a line
  of the sheet's code drives the net). The sentence now says what the count knows (`not
  driven on this sheet`), as a warning, and a net the sheet's code names is passed over.
  Before a row becomes an error, read what the scan's new rows are true of, by the drawing.
- **A fixture symbol of type `subcircuit` needs its sheet.** Without it a netlist run asks
  about the missing sheet in a dialog on a display, and the suite stands still there until
  its timeout while `--nogui` is green. Run a new fixture on the display arm before the
  long list, with a timeout.
- **`my_snprintf()` takes no precision.** `"%.60s"` does not cut a string in this tree's
  formatter; copy the bytes. A row that reads the cut text found it (`F2407-Q9`).
- **Ask the parser, not a pattern, whether a name can be read**, with its box held down
  (`yyparse_error = -1`, restored): `expandlabel()` answers `-1` names for a refused name
  and for one that expands to nothing; `expandlabel_collapsed` tells the two apart, and
  `expandlabel_why` is set even while the box is down (`erc_refused_names()`).
- **A cure in a sentence is followed to the letter, by hand, before it ships.** `give this
  pin a label of its own` put a second name on the wire. Rehearse the cure as a reader
  would who knows nothing else (the fixture that passes was drawn by someone who did).
### A netlister that starts a compiler, and golden netlists from the code before (issue 2405)

- **A mutant that changes WHERE the product writes can write into the tree.** The mutant
  that compiled beside the view instead of into the netlist folder left compiled files in
  `tests/headless/fixtures/veriloga_view/`. The row that holds the fixture folder
  (`V2405-K8`) went red in that run, and the files stayed: the next green run would have
  been of a tree with litter, and the cell's view folder then held two files. Count the
  fixture folder's files after every mutant batch, and delete by the literal paths.
- **`xschem netlist` forgets `netlist_name` after a clean netlist.** A suite that netlists
  one sheet twice into a file of its own name sets `netlist_name` before EACH call: the
  second file otherwise takes the sheet's name and a row reads the first file again.
- **`sim` is an array of the program at the top level.** `foreach sim {...}` in a suite
  ends with `can't set "sim": variable is array`. A suite's loop over simulators takes
  another name (`ngs`).
- **A folder of the search path must be there when the path is set.** `set
  XSCHEM_LIBRARY_PATH $D/flat:...` before `file mkdir $D/flat` leaves the folder out:
  the symbol is not found and every later row reads a missing symbol.
- **Golden files written by the code before need a suite that runs on it.** The suite has
  a switch (`V2405_GOLD_OUT`) that writes the netlists of the build under test and
  compares nothing; the code before lacks the procs of the issue, so every row that reads
  an answer of such a proc goes through `safe` or `try_`, and helpers that read a file or
  its time answer empty or 0 for a file that is not there. Otherwise the first missing
  proc ends the suite and every later row is not seen red.
- **A row for "the answer depends on the order" proves the order row.** Bit order on a
  compiled module's bus port is read from a simulation (`V2405-S2`, `V2405-S3`); a second
  deck with the bits the other way round gives another figure (`V2405-S4`), so a module
  whose outputs did not tell the bits apart could not pass the first two.
- **A stand-in compiler makes the refusal rows run everywhere.** A script that prints
  nine lines and exits 1, and one that sleeps, stand for a compile error and a compile
  that does not end (`V2405-R9`, `V2405-R10`); only the rows that need a real compiled
  file skip where the compiler is missing.

### A new line of every block writer, and a row that two empty lists would pass (issue 2406)

- **"The two say the same" passes when both say nothing.** The row that holds Check and
  Save's line against the netlister's compares each with the expected sentence, not the
  two with each other (`E2406-C1`): on the code before both lists were empty and equal.
- **A sentence for Check and Save holds no word `instance`.** `chksave::erc_findings`
  reads the word after `instance` as a name and a click then looks for an instance called
  by the next word of the sentence. The line of this issue says `the symbol` and `the
  cell`; row `E2406-C2` reads that the finding carries no `inst`, and a mutant with the
  word in it went red there.
- **A walk that mirrors the netlister's conditions gets a row for each condition.** Check
  and Save does not run the block writers; `erc_empty_blocks()` asks what their loop and
  their heads ask. Each test it repeats (`<format>_primitive`, `default_schematic=ignore`,
  `<format>_sym_def`) has a row that asks BOTH the netlister and `xschem check_schematic`
  (`E2406-N2` to `N4`): the netlister's half cannot go red there, the walk's half did, by
  a mutant with the three tests taken out.
- **The check of every sheet of the tree found what no fixture held.** Two shipped cells
  give their body as a SPICE file (`spice_sym_def`) and have no schematic: no line in
  SPICE, a true line in the four other formats. The fixture then got a row for such a
  symbol (`E2406-N4`), and the rule went into the issue file.

### What a second reading of a netlister that reads a text found (issues 2405, 2406)

- **A reader of a text reads what the tool behind it reads, or refuses.** The first reader
  of a Verilog-A view took the file's own text; the compiler takes the files it includes,
  its macros and the branches of its `ifdef`. Rows written from views of one plain file
  were green while a value set on the symbol was dropped. The rows now hold a view whose
  parameters come from a macro of an included file (`V2405-P6`, `N18`) and read the result
  from a simulation (`S10`).
- **A file made from other files is stale by what they hold, not by their times.** "Newer
  than its source" missed an included file that changed and a source put back as an older
  file. The note beside the compiled file holds every file read with its size and a sum
  (`N5`, `N7`, `N16`), and "nothing is compiled" is read from the compiled file's own
  time, set by the row (`N17`), and from the runs a stand-in compiler counts (`N29`): a
  time under a bound would pass on a fast machine and fail on a busy one.
- **A row that asks for "no part left" needs a tool that leaves a part.** The stand-in
  compiler that fails wrote nothing, so the removal of the part file could be taken out
  unseen; the row now has one that writes its file and then fails (`R19`).
- **A parameter the simulator owns is measured, not assumed.** `m` on a subcircuit line
  reaches the devices ngspice knows and not a compiled one; and `spice.awk` takes a plain
  `m=1` off a `.subckt` line, so a default written there is gone before the simulator
  reads it. Seen only by simulating (`S8`), on both builds.
- **A new row may have to survive on the code before.** The golden files are written by
  the code before running this suite; a row that calls a proc of the new code outside
  `safe`, or reads a key of its answer with `dict get`, ends that run with a Tcl error
  and no golden file (`dg` in `test_veriloga_view_netlist_2405.tcl`).
- **A variable read in a file a fence covers reddens the fence.** `tclgetboolvar` in
  `src/netlist.c` is read by row `V1` of `test_fluid_capture_1817` as a variable a move
  depends on. Run the suites that scan a file's text for every file a change touches,
  not only the suites of the feature.
- **Memory kept between two runs is read by the suites that run the allocation log.** The
  memory of the last netlist was a table in C that nothing freed: row `V2` of
  `test_own_hilight_stays_1918` reads `Total leaked memory` after a hierarchical netlist
  and went red in the join's gate, not in the feature's suites. What must outlive a run
  is kept in Tcl, or freed where the program frees its other state at exit; and the
  suites of `grep -l 'leaked memory' tests/headless/test_*.tcl` are run before the commit
  of any change that allocates.
- **Code moved off one fence's file lands under the fences of the file it moves into.**
  The functions moved to `src/spice_netlist.c`, where row `P3` of
  `test_vhdl_component_index_1611` reads every `check_lib(1,` line: red in the neighbours'
  run, after both suites of the feature and the first fence were green. The move is
  gated by the suites that name the NEW file, before the commit.

### One preference for a whole Tcl expression, and a body cut by position (issue 2414)

- **In a Tcl regular expression the first quantifier's preference holds for the whole
  expression.** `...\s*\{(.*?)\n\}` begins with a greedy `\s*`, so `(.*?)` is greedy
  too: the "body" of the function was the rest of the file, and the rows after it were
  asked of everything behind the function. The match is quadratic in the text: minutes for
  `src/actions.c`, over the suite driver's bound and under the whole regression's, so the
  suite was green in one and a `TIMEOUT` in the other. Do not mix a greedy and a
  non-greedy quantifier in one expression; cut a body by position (`string first` at the
  head, at its opening brace and at the first line that is `}` alone).
- **A row that cuts a body asserts that the body is small.** `SP6a` asked only that the
  body was not empty, which the rest of the file passes. It now asks for a length under a
  bound as well; a mutant of the function itself then reddens `SP6b` and `SP6c`, which no
  mutant could do while they read half the file.

- **A reader of a text takes a string first** (issue 2405, the fourth pass): a comma, a
  bracket and a directive's word inside a string are text. A row for a macro call must hold
  a string with each of them, and a real text read through the compiler beside the reader
  is the check that finds what a made-up text does not.
- **A fault of a family is looked for in the whole family before the row is written.** Row
  `P19` fenced `expr` on a bare `010` in a macro's argument; the same `expr` on a sum
  (`[010-1:0]`, `veriloga_range`) stood one proc away and was found by the next reader.
  After a fault of one call, grep the file for every call of that kind and judge each.
- **`expr` hands a text that reads as a number on as that number**, also through `?:`:
  `expr {$c ? $a : $b}` answers 8 for `010`, 16 for `0x10`, 1.5 for `1.50`. Where a text
  must stay as written, choose with `if` and `append` (row `P19` of issue 2405: a range
  written `010` through a macro was read as 8).
- **A mutant that skips a step can leave the state that hides the next row.** With the second
  pass of the netlister switched off behind its hand-over, the row after it passed on the
  first row's leftover; the mutant that does not note the late use at all reddens every
  row of the order (`U9` to `U12`).
- **A row that names "another compiler" by a stand-in that can only fail no longer shows
  "nothing is compiled"** once the note names the compiler: give the compiled file a time
  and read that it kept it (`N17`), and count the runs of a stand-in that hands on (`N29`).

- **A row that moves a device away and back tests one route only since issue 2428.** The way back
  gives the kept sheet (`move_back_is_home()`), so a row about what the passes leave on the second
  move has to break the chain first: an edit, another pick, or another distance. And a suite that
  counts moves, sentences or trace lines sees nothing of the trials a refusal makes
  (`move_trial()`); it does see their time where a sheet is large.
- **`run_suites.sh` prints verdict and `FAIL:`/`skip:` lines only**: a crash is `NORESULT` with no
  reason. Run the script once with `gated_xschem.sh` and `XSCHEM=` a wrapper that calls `gdb -batch
  -ex run -ex bt --args` for the place (issue 2428: a pointer into a struct that had been set aside).
- **Two readings of a sheet compared for "nothing happened in between" must leave out what a reading
  writes.** Asking for the nets writes `lab` into every wire's properties, also where there was
  none: a comparison with it in called sheets different that nobody had touched, and only where a
  suite asked for the nets between two moves (issue 2428, `move_back_print()`).
- **A row that hangs on WHEN the program reads a variable turns red when a read goes away.** Row `S7` of
  `test_drag_tclvar_reads` wrote the snap from a read trace on `fluid_editing`; the grab stopped
  reading that one (issue 2428), so the write came after the wires were taken. List the reads of the
  command on both commits (one read trace on every global) before blaming the drag, hang the row on
  a read of the command's own entry, and break the program once to see the row still fail.

## 5. Registration, gates and flakes

- **An issue number can be taken between the mint check and the commit.** The checks of
  CLAUDE.md said 1773 was free at 09:15; a worktree of another clone took it at 10:07,
  while this clone was still building under it and had recorded nothing. A reviewer found
  it by running the worktree glob again. Run the three checks again right before the
  commit, and when another session is minting in the same hours, leave it a block and
  take a number beyond it (issue 1780, `NUMBERING.md`).

- **Derive a registration's trailer delta before the gate; never predict it from the
  registration shape.** Lift `summarize_all` and every proc it needs out of
  `run_regression.tcl`, source `banner_complete` from `tests/banner_rule.tcl`, and run
  them over the suite's real captured output on each arm; then check `planned_cases` in
  the run's header. `skips=` counts lowercase `^skip:` lines only: an uppercase `SKIP:`,
  a `SKIPPED:` or a `RESULT: SKIP` costs none, and a home with no probe-capable ngspice
  adds some.
- To count a registration list, find `set hcases [list` (not a line number), stop at the
  first line with no trailing backslash, and pipe through `/usr/bin/grep -o '"[^"]*"' |
  wc -l`. `grep -c '"headless/'` and `grep -cE '\.log$'` miscount, and an awk slurp
  ending on `^]` reads the whole file.
- A path of 84 characters at `test_op_annot`'s worst-case probe gated clean and 173 did
  not, which is why gate clones live at short paths.
- Check a suite's epilogue against `banner_complete` before registering it; `wvbs_finish`
  (`tests/headless/wvbs_common.tcl`) and the Calculator suites print `OVERALL: ok` for
  that reason.
- Registration shape is measured: run the suite's real output on each arm through
  `tests/banner_rule.tcl`. A display-only suite goes in `dcases` alone. A suite whose
  gesture path crashes under `--nogui` keeps an `hcases` entry as a crash guard and so
  gets two blocks in the verdict (`test_fluid_editing`: `RESULT: SKIP (no X)` in one, its
  checks in the other).
- `test_rdw_window_1245` is registered in both lists since issue 2275 (2026-12-13). Until
  then three of its rows stood wrong unseen (two counted the suite's own clean-up command,
  one pinned a rule issue 1970 had replaced). Its tooltip rows (`FZ11`, `FZ17`, `FZ18`,
  `HT9`, `HT12`, `HT15`) were red on a screen 1366 by 768 (the suite put its windows where
  a larger screen has room) and hold on both sizes since the repair pass of issue 2275.
- T1's `hcases` arm strips `DISPLAY` (`env -u DISPLAY` on `hccmd` and `xtcmd`, fenced by
  rows `X1`–`X4` of `test_home_isolation`); `run_suites.sh --nogui` attaches `:99`, so a
  suite's check count can differ between the two.
- **T1 is the arbiter for the Calculator suites.** A hand loop of `run_suites.sh` back to
  back reddens suites that pass standalone.
- A failing-row set that moves between runs at one commit is a flake. Re-gate; do not
  retry, lengthen or skip inside the suite.
- When triaging a suite, grep `doc/claude/issues/` for the **suite name**, not the
  symptom: an `hcases`-alone trade is often filed deliberately (issues 1647, 1413).
- After any `openbox` cleanup run `devdisplay.sh status`: `wm: openbox (-)` instead of
  `(Openbox)` means the shared display lost its WM. Match a WM by its display, never by
  its name.
- After a delegated crew fails to return, re-run the suites it touched: a red-first row
  may be planted with no fix behind it.
- **A new proc can redden a suite nobody on the job opened.** Some rows derive their
  population from the product's text and hold every member to a hand-kept table: row
  `SVR-D1` of `test_ase_saved_results_1705` reads the Tcl sources results_selection.md R913
  lists for every proc that names one of its artifact-path procs and fails on one its `CLASS`
  table lacks (issue 1727's two readers, red in the full T1 only). Before the gate, grep
  `tests/` for the name of the proc the new one stands beside (`dp_finish` for a sibling
  of Direct Plot's finish) and run every suite that names it. Class the newcomer by what
  the row's rule demands of it, then build the break that class exists to catch.

- **A spy that renames a proc out of its namespace breaks it.** `rename ::wviewer::p
  ::spy_p` moves the proc to the global namespace, where its `variable windows` names
  `::windows`: every call then fails with "can't read windows", inside whatever `catch`
  the caller has. Rename inside the namespace (`::wviewer::spy_p`). (Issue 1765.)
- **A stand-in for a proc that takes a one-shot arm must take the arm.**
  `wviewer::add_trace` takes the display name and the owner mark armed for its window
  (`expr_label_arm`, `owner_arm`). A stub that only records the call leaves the arm
  standing and adds a trace without what the arm carried, so every row downstream reads
  another product (issue 1765: the stub of `test_ase_plot_outputs` added unmarked traces
  and Replace kept them all).
- **A row that binds "a key the product does not use" names a key the product may use
  tomorrow.** Rows KM19 and CG6 bound Ctrl-R on the viewer's tag as their own and removed
  it afterwards; when Ctrl-R became the viewer's Reload they removed the default. Check
  the key against `install_default_binds` when a default is added, and say in the row why
  that key is free.
- **A text fence over a proc's order breaks on an early `return`.** `string first {return}`
  after a branch's opening found the guard `{ return }` on the branch's first line once
  one was added (GX9 of `test_wave_grid`). Anchor on the line that ends the branch
  (`"\n    return\n"`), and on the call's own arguments when the proc gains a second
  call of the same name (`wviewer::attach_raw $key $rf`).
- **The suites of one run share the test HOME, and `~/.xschem/geometry` in it carries one
  suite's windows into the next.** xschem stores a window's place under its schematic's
  name when the window closes and when xschem exits (`store_geom`), and opens the next
  window of that name there (`set_geom`). `test_close_other_window_1720` pins its main
  window with `wm geometry . 900x700+0+0`; the exit stored that as `untitled.sch`, the
  windows `test_undo_dir_fail_1725` opened next came up on top of it and were stored as
  `untitled-1.sch` and `untitled-2.sch` at the same place, and the IX-zoom rows of
  `test_wave_viewer`, which read the strip under the real pointer, went red when that
  suite ran after the two in one `run_suites.sh` list. Alone, and in the regression's
  order, it passed, so the red looked like a flake of a loaded machine; eight loaded
  repeats alone were green, and one list run in the failing order was red every time.
  **A red that follows the order of a list is shared state: run the list again with
  `XSCHEM_TEST_HOME=<dir>` and read what the first suites left there.** A suite that
  pins a window puts the geometry file back at its end and keeps its exit from storing
  (row Z1 of `test_close_other_window_1720`).
- **A function carried into a tree that already repaired the same defect is reviewed
  against THAT tree's version, clause by clause.** Two reviews of issue 1720's
  `destroy_window()` compared it with its own base and passed it; the private tree's older
  repair re-read the context to go back to after the question, the public one did not, and
  a third window closed during the question killed xschem (row `N6`). The reviewers of the
  port found it in minutes by diffing the two versions. Before a port replaces a function,
  list what the replaced version guards and find each guard in the new one.
- **Two lanes (`T1_LANES`, 2026-11-28): each arm has its own test HOME, and what the
  bullet on the shared HOME says holds inside one arm only.** The display lane arms a
  throwaway of its own, so state the headless arm leaves in its HOME no longer reaches a
  display case. `XSCHEM_TEST_HOME=<dir>` (the way to read what a list left behind) runs
  one lane. A two-lane run prints two `test home: throwaway` lines. With two lanes
  `Start X (display arm)` on stdout marks when the run SCORES the case, not when it
  starts; the lane says `lanes: display arm ran X (exit N)` when it has run it.
  A suite that declares `# T1 LANES: runs alone` is run by the run once the lane has
  ended, in either arm; a display case run that way gets the headless arm's private
  display and the run's HOME and startup directory. What was measured and left: issue
  1786.
- **An unsaved buffer's `untitled~.sch` lands in the startup directory, which is `$PWD`,
  not `[pwd]`.** The display lane hands its cases a `$PWD` of their own. A row that
  watches for the file globs `scratch.tcl`'s `test_startup_dir`
  (`test_grid_toggle_sel_gc`). `test_calc_pick` (`pg_untitled_pre`) and
  `test_rdw_keys_1245` (`S1_ROOT0`) still glob the repository root, which is the
  startup directory only for a hand run from the root: by reading, their hygiene rows
  cannot fail under T1 or `run_suites.sh` (not measured with a planted leak).
- **What a killed two-lane run leaves.** The lane stops before its NEXT case; the case
  it was in runs on to its own end or timeout, on the lane's display, and a run started
  meanwhile is not told (the lane has no `results.<pid>.log`). So "zero live-peer lines"
  says no other RUN was live, not that nothing of a killed run was still going. The
  same holds for the case a dead lane was running.
- **Two instances of `test_t1_display_arm` alive at once reddened each other** (rows TD4,
  TD5, TL4; the one counted failure of a full run on 2026-11-28, when two regression runs
  were started in the same second in two clones). `free_num` gave each instance one
  fixture display number, so two instances got neighbours, and row TD5 plants its decoys
  on the next number up: the decoys of one stood on the fixture display of the other.
  Numbers are now taken in pairs. The red did not move between rows of one suite and
  the suite passed alone, which read like a flake; **when a suite is red only while a
  second run is live, look for a machine-wide name it takes (a display number, a file
  under `/tmp`) before calling it load.**
- **A row can be tied to the simulator that happened to be installed** (issue 1920). On
  2026-12-05 the command `ngspice` became the user's own build, and five rows that had
  been green for months went red with the product right: `R3`, `R4`, `R5` and `X5` of
  `test_ase_optier_0963` expected the per-device shape of the operating-point requests,
  which the product takes only where the simulator's `show` printer is unsound, and the
  control of `RS5` of `test_ase_run_seed` expected two runs with no seed to differ, which
  holds only where the simulator seeds itself from the process id. One comment said it
  outright ("this box's real simulator is /usr/bin/ngspice 45.2"). A row that runs the
  installed simulator either pins what it is about (`o_force c` around section R) or asks
  `tests/headless/sim_kind.tcl` which kind it has (`sim_kind_show`, `sim_kind_unseeded`:
  decks of the helper's own, no proc of the product), states its expectation for each
  kind, and prints the kind. Check such a row with each simulator first on PATH
  (`env "PATH=/usr/bin:/bin:$PATH" …` puts the distribution's first; quote it, the PATH
  here has blanks). The mirror: the shape the NEW simulator takes had no registered row
  on a real run at all, because every run section forced the shape it was written for.
  **When the default tool changes, list what the product does differently with it and
  find the row that drives each difference unforced.**
- **`test_ase_optier_0963` is minutes long on ngspice 45.2**: one run of the shipped
  bandgap bench is about half a minute there and under a second on the user's build
  (2026-12-05, loaded machine, low priority), so the whole suite is minutes against
  seconds, near or past the bound at which `run_suites.sh` stops a suite and longer the
  higher the load. With 45.2 first on PATH give it `SUITE_TIMEOUT=1200`; a `TIMEOUT`
  without it is not a red. The first write-up quoted a range of seconds, and the next
  run under load was already past it: a time nothing re-measures is written as its order
  of size, with the day and the conditions.
- **`test_ase_optier_0963` stalls when it is run on a display** (issue 1929, measured on
  the code before and after that change): after its row N3 it does `xschem load` over a
  sheet with unsaved changes, and with a display that asks and waits for a click. It is
  registered without a display only; a `TIMEOUT` of it on the display arm is this, not a
  slow machine. Run a suite the way it is registered before reading its verdict on the
  other arm.
- **`puts` in a session with a window goes to the Command window, not to the process's
  output** (issue 1929): a script handed to the user's start line (`sky130A/run.sh <sheet>
  --command "source …"`) on a private Xvfb ran every step and left an empty output file.
  Such a script appends its answers to a file of its own.
- **A probe that prints the process's environment into a log keeps the session's tokens
  there** (issue 1929: `shell env` in a netlist's control lines, to read one variable). To
  read one variable of the simulator's process write `echo NAME=$NAME`: ngspice answers
  `$NAME` from its environment and says `no such variable` when it is not set.
- **A sentence about what a run draws is checked in every state of the seed, not in the
  plain one** (issue 1920, the close pass). The note of a campaign with no seed and the
  footer of the Tran form were made true for a bench with no seed anywhere and stayed
  untrue for a seed row in the bench's own options (a number, or `random`) and for the
  seed ASE-L adds to an ordinary run. List the places a setting can come from (here
  `ase::seed_source`: the campaign, the options, a value that asks for a new seed, the
  default, none), and give each one a row that RUNS: rows NS6 to NS10 of
  `test_ase_real_sim_1920` run the campaign or the bench and compare the draws with the
  sentence, with the same expectation on both simulators. The list was still short: the
  sheet itself can set the seed (a card, a `setseed`, a `setseed` and a `reset`), and each
  does something else under a campaign (item L of the second round). For the states that
  are too many to run, hold the sentence against the TEXT of the deck with a reader of
  the suite's own that knows the simulator's rule (band ST), and run the corners (band SC).
- **A section that names its binaries by path never runs the one on PATH, and `ok: …
  SKIPPED` is a passed check** (section EE of `test_ase_campaign_1462`, issue 1920). Add
  the resolved command as an entry, take per-binary expectations from a measurement of
  that binary (`tests/headless/sim_kind.tcl`), and print `skip:` for an entry that does
  not run; a row (EE10) counts what a skipped entry scored.
- **A row that counts the lines of a product file that name a thing goes red at the next
  RIGHT line that names it** (`test_waves_gate`, row `SEL429-WB`, 13 December 2026, issue
  2257: the row wanted one line of `src/ase_window.tcl` naming the Select Results dialog
  with its key, the Results menu's entry; a second, right line inside the dialog's own
  proc made it two and a whole T1 red). Count the line the row is about (there: the menu
  entry's own line) and show the row red with a control that spoils that line.
- **Every red that was judged is a line of `doc/claude/FLAKES.tsv`**, so that "which row flakes, on which
  arm, under which load" can be counted and not only read. One line per red, TAB-separated, the columns in the
  file's first line: the date, the host, the commit, how the run was made (`whole-1piece`, `whole-2lanes`,
  `whole-8parts`, a suite list and how many ways, `suite-alone`), the machine's load then, the suite, the arm, the
  row, what the row saw, the verdict (`flake`; `real`: a fault of the product, of the check or of state shared
  between suites, with what cured it; `unjudged`) and how it was judged. A field the record does not hold is `?`,
  never a guess. The last column says where the line comes from and ends in `measured` (written when it
  happened) or `prose` (taken afterwards from a ledger section, an issue file or a commit message; the lines of
  before 2026-12-25 are all `prose`). Add a line for every red you judge, in the commit that records the run; a
  red that turned out to be a real fault is a line too.
- **Known flakes, as CLAUDE.md pointed at them until 2026-11-28**: `test_ase_optier_0963`
  (rows `X1`/`X2`/`X7`, intermittent inside a full T1 only, on a quiet machine too; a
  missing raw prints `NORAW rc={…} wall={…}ms raw={…}`, so read the rc), and one-off
  fixture-display reds in `test_home_isolation` (`H1a`/`H1b`, `H2b`: a failed Xvfb or
  `openbox` spawn).
  - 2026-12-22, one observation: `test_plot_join_keeps_keyboard_2336`, display arm, row
    `J2336-N1` (a first run started while another program has the keyboard: the keyboard
    expected on the session window after the plot, found on the Waveforms window's canvas):
    red once in a whole T1 run of another tree on a loaded machine, green in that tree's
    next whole run at the same commit and in the whole runs of this tree on the same text.
    Forced in a probe: a hand-over of the keyboard to the Waveforms window that comes after
    the watch of `ase::ui::kbd_back` has ended stays, and gives the red line to the letter;
    the same hand-over inside the watch is taken back (the first limit written in the file
    of issue 2121). What handed the keyboard over a second time in that run was not found:
    the pointer at rest over the window and a late answer to `xschem activate_window` were
    ruled out by probes. Nothing was changed. Every row of that suite that expects the
    keyboard off the Waveforms window after a plot (`F1`, `F3`, `L1`, `C4` to `C7`, `N1`)
    meets the same limit. A failing line names a window by its Tk path: in that bench the
    Waveforms window is the first extra window (`.x1`) and the sheet is `.`; read the
    bench's geometry before saying which window a path is.
  - 2026-12-19, one observation: `test_replay_door_asks_once_over_unsaved_work_2240`,
    display arm, row `C1` (the keyboard expected in the Command window's line after the
    box, found in `.drw`): red once in five runs of the suite alone on a clean tree, green
    in the other four and five times of five in a copy that did not touch the row. Nothing
    was changed.
    2026-12-20 and 21: the same suite, byte for byte, red once each in two whole T1 runs of
    another tree on a loaded machine: row `C1` as above, and row `W1` with one line more
    among the Command window's lines, `window 1 activated: CIW`. `notify_window_active`
    writes that line when the window manager hands the keyboard over, which was after the
    row's mark. The suite's reading was repaired, not the rows' facts: `pane` leaves that
    line out, and `kbd_now <widget>` waits, bounded, for the widget a row expects before it
    answers where the keyboard IS; rows `W5` and `C2` hold both. Whether `.drw` was a state
    on the way or the last state is not known: a `C1` red after this wait means that the
    keyboard STAYED in the drawing window, and that is a fault of the hand-back, not of
    the row. A row that compares every line of the Command window since a mark gets that
    line too, whenever a window of the session becomes the active one meanwhile.
    2026-12-21, the same night and the same other tree: `test_check_and_save`, display
    arm, row `CS19`: the keyboard read in NO window right after the report had closed
    (`[focus]` straight after an `update`). Its rows `CS14`, `CS18` and `CS19` now read
    the keyboard with the same bounded wait for the widget they expect (`kbd_settles`);
    row `CS20` holds the reading. **A row that reads `[focus]` right after an `update` is
    reading the window manager's speed**: wait, bounded, for the widget the row expects,
    and answer where the keyboard is.
  - 2026-12-19, two observations in one whole T1 (the display lane, with the machine's
    load at 6 to 7): `test_ase_stopped_run_and_exit_1964`, row `X6` (xschem ended by
    `kill <pid>` during a campaign's point with a number of a foreign process on its list:
    the point's simulator still answered `kill -0` 8 s after xschem had gone; rows `X3`
    and `X5`, the same kill without that number, passed in the same run), and
    `test_fullscreen_step_leaves_no_guard_2351`, row `G2351-S1` (after the step back the
    second window was not the current one when the row's wait ended; rows `B1` and `B4`,
    the same wait, passed in the same run). The commits under test touched neither suite,
    no line of the list of what ends with xschem, and in `src/callback.c` the function
    `check_menu_start_commands()` alone. Each suite alone on the display arm at the same
    commit passed six times of six; the rows were green in the four whole T1 before.
    Nothing was changed; the whole T1 was run again at the same commit and was green.
  - **Four of one kind from 12 to 14 December 2026** (the two of 14 December and the two
    below them): one check of the display lane, inside a whole T1 only, at a wait on the
    window manager, each green alone and in the next whole T1 at the same commit. The cause
    is not found; no observation was changed for.
  - 2026-12-14, one observation: `test_ciw_names_waveforms_window_2123`, display lane,
    rows `V1` and `V2`, inside a full T1 only (the Waveforms window is given the keyboard,
    then the sheet: the Command window said no line of an activation in the 6 s each row
    waits). The suite is of an earlier round and the commit under test did not touch it;
    alone, started as the lane starts it, it passed 15 times of 15, and 4 times of 4 right
    after the case that precedes it in the lane on one shared private display. While it
    ran in the lane the other lane wrote no log. The whole T1, run again at the same
    commit, was green. Nothing was changed.
  - 2026-12-14, one observation: `test_form_after_prev_next_2202`, display lane, row
    `T2202-P7`, inside a full T1 only (a property form half past the room's right edge,
    then Prev or Next onto a device with two more rows: the form's foot stood 40 lower
    than before the press). The suite alone, started as the lane starts it with four
    agents working beside, passed 25 times of 25 at the same commit, and the row was green
    in the whole T1 before and in the two after. `slickprop::fit_again` reads the form's
    height once after `update idletasks` and leaves the form where it is when it has not
    grown by then; that fits the figure, and it was not measured that this is what
    happened. Nothing was changed.
  - 2026-12-13, one observation: `test_file_doors_ask_1959`, display lane, row `T3`,
    inside a full T1 only, with the machine's load at 12 to 13 from other sessions' jobs
    (got `box-never-seen`: the row's bounded wait for the question box ended before the
    box came). The commit under test changed the OP Analyzer's window alone; the suite
    alone, started as the lane starts it, passed 3 times of 3 at the same commit, and the
    whole T1, run again at the same commit, was green. Nothing was changed.
    Since issue 2275 rows `T2` to `T5` wait on the box's own event (its `<Map>`, taken by
    a binding on the class `Dialog`) and a miss says which thing happened:
    `offer-ended-without-a-box`, `box-came-late`, `box-not-in-view-at-the-look`,
    `box-never-came` or `a-second-box-came`, with what the offer's own conditions read
    (the things it calls busy, what its two procs answered, the file's conditions).
    `T_1959_BOX_BOUND=<ms>`, `T_1959_BOX_HIDE=1`, `T_1959_OFFER_BUSY=1` and
    `T_1959_ASK_NOTHING=1` force them. THE SUITE IS REGISTERED: left in the shell that
    starts the regression, a small `T_1959_BOX_BOUND` and `T_1959_OFFER_BUSY=1` redden rows
    `T2` to `T4`, `T_1959_BOX_HIDE=1` and `T_1959_ASK_NOTHING=1` rows `T2` to `T5` (the red
    row's word then carries `switches=`); a `T_1959_BOX_BOUND` above the suite's own bound
    reddens nothing and lets a late box pass. Whenever any `T_1959_*` is set the suite
    prints one `note:` line that names them, on a pass too: read it before the verdict.
  - 2026-12-13, a third observation, the first that named itself: row `T2`, the suite
    alone on a display, load 14 to 17 from other sessions: no box in 20 s, and the start
    line's offer had written its end mark (the main window in view, no grab, no gesture at
    the bound). The offer ended and had not asked: the PRODUCT's side, not a late box and
    not a box out of view. The suite passed in the runs before and after it. Why the offer
    asks nothing there is open (issue 2275, Open 5); the row reads the offer's conditions
    at the moment it ends since then.
    EXPLAINED the same evening, by a forced race and not by a caught red (issue 2275,
    the hunt for row `T7`): the suite's own fixture. `earlier` stamped the bench's file again from the clock after the window had
    loaded it; when the second turned between `fresh` and `earlier` the editor marked the
    sheet as changed at its next event and the offer asked nothing. Forced, cured (the
    bench's file keeps the time `fresh` gave it). The two older `box-never-seen` are the
    same shape; not proved.
  - 2026-12-12, one observation: `test_replayed_quit_box_takes_keyboard_2227`, display
    arm, row `K9`, inside a full T1 only (the widget with the keyboard read as none right
    after the box had gone; the suite alone passed 8 times of 8 and the whole T1, run
    again at the same commit, was green). The row asks `focus -displayof .` at once after
    the box closes, with no wait for the window manager; row `K7` has the same shape.
    Since the third batch of that round both rows wait for the keyboard's place with a
    bound (`kbd_back` in that suite: a loop on `update` with a deadline), and **the wait
    lets only the EMPTY reading pass** (no widget of this xschem has the keyboard: the moment
    the flake showed). The first widget of xschem that has the keyboard is the row's answer:
    a keyboard that goes to the sheet and comes back later is red and named, because a key
    typed meanwhile lands on the sheet. A wait that answers as soon as the EXPECTED widget
    has the keyboard passes that detour, which the old reading saw. **On this display the
    rows' last element cannot be seen red by taking the product's give-back out**
    (`ask_save_kbd_back` made an empty proc): the window manager hands the keyboard back to
    the Library Manager's list by itself within a few milliseconds (measured by the second
    reader of that batch's item G). What the rows prove there is where the keyboard is, not
    which code put it there. The suite carries its own controls, each an environment switch:
    `T_2227_KBD_NOWHERE=<ms>` (the reading is the empty one for that long: the rows wait
    through it, and are red when it outlasts the bound; the READING is stood in for, the
    display cannot make it), `T_2227_KBD_LATE=<ms>` (the keyboard goes to the sheet and comes
    back that much later: red, naming the sheet) and `T_2227_READ_AT_ONCE=1` (reads at once
    as the rows did).
- **Dated T1 figures (none is a baseline).** 2026-11-20, issue 1724's tree on
  `d36cb429e`, clone `~/g1724`, `T1_DISPLAY=private`: `cases=225 blocks=224
  counted_failures=0 skips=13`, `wc -l` 679 (3 `tcases` + 148 `hcases` + 73 `dcases` +
  `xschemtest`). 2026-11-28, `af109173e`: `cases=265 blocks=264 counted_failures=0
  skips=119`.
- **A clone at a deep path invents failures.** `test_op_annot` and
  `test_annot_hier_0911` compare a status-bar sentence that embeds an absolute path,
  which the product elides when long; a deep clone showed 11 failures. Gate in a clone
  at a short path.
- **Scratch that nobody removes fills the Windows C: drive, and then every session
  dies.** 2026-12-02 and 2026-12-03: WSL stopped five times in two days, each time with
  Bun's `Bus error` in every Claude session, and the Linux log simply ended. The chain,
  each link measured: `/tmp` is on the Linux root disk here (`df /tmp`; CLAUDE.md called
  it tmpfs until then); that disk is one file on C: (`ext4.vhdx`), which grows the first
  time Linux writes a block and does not shrink when Linux deletes; Linux's own `df /`
  showed over 600 GB free throughout, so nothing on the Linux side said stop. The
  sessions' scratch folders under `/tmp/claude-1000` held 217 GB of the 303 GB in Linux
  (one session's alone 121 GB: about 400 sub-folders, 375 git clones), agent worktrees
  another 28 GB, and ten gate and port clones made for one issue had stood for a day. C: had
  106 GB free until 2026-12-01 05:40 and none 27 hours later.
  - Read `df -h /mnt/c`, never `df /`, before a clone, a crew or a full T1.
  - Remove a clone, a worktree or a build copy when its stage is done. Save first what
    its source repository lacks: `git diff --binary HEAD`, the untracked files, and any
    commit the source has no object for.
  - Make every copy of the tree a linked worktree (`git -C <tree> worktree add --detach
    <dir> <commit>`; `git worktree remove <dir>` when its run ends), never `git clone`
    or `cp -a`. 2026-12-08, the user's measurement: the 22 full clones a round made that
    evening took 701 MB each, 410 MB of it git history that nothing shared, about 16 GB
    in all; as worktrees each costs its working files, about 0.3 GB. A copy that already
    exists as a clone can be turned in place (the driver's `to_worktree.sh` of that
    round kept each copy's uncommitted work). A worktree's commits live in the source
    repository: cherry-pick them by hash, and never push from one.
  - Deleting in Linux gives Windows nothing back; the file shrinks only when it is
    compacted with WSL shut down (`diskpart`, `compact vdisk`).
  - To see when the space went, read Windows' own log: event 142 of
    `Microsoft-Windows-Ntfs/Operational` carries the lowest and highest free space of
    each hour for about a month. A restart gives a few GB back only because Windows
    shrinks its page file.

- **Row T5 of `test_sky130_geometry_guards` reads the PDK installed on the machine**
  (`sky130A/libs.tech/magic/sky130A.tcl` under `$PDK_ROOT` or `~/pdk`; a skip without one).
  A PDK update that moves a generator's limit reddens it with the tree unchanged: that is
  the row doing its work, and the cure is the table, not the row.
- **`test_sky130_model_bins` runs ngspice on the whole bundled library twice** (the second
  run is the one that must stop). Allow it a minute or two on a loaded machine.
- **A probe run in the gate clone can leave a file that a suite counts.** On 2026-12-03 a
  reviewer's probe left `xschem_library/devices/res~.sym` (an autosave, ignored by git)
  in the gate clone, and row `X8` of `test_op_annot`, which counts the `*.sym` files of
  that folder, went red on both arms of the next full run: four counted lines, none of
  them the change's. Before a gate that follows probes in the same clone, list what git
  ignores there and is new (`git status --short --ignored | /usr/bin/grep '~\.'`), and
  give reviewers a copy of the clone when the gate clone must stay clean.
- **A suite that edits a sheet of the tree and exits leaves `<name>~.sch` beside it**
  (issue 1919). The first edit runs `set_modify()` -> `write_backup()`; a script's `exit`
  is a crash to the product, so the autosave stays. Either edit a copy in
  `test_scratch` (when no row depends on where things are on the screen: a copy's
  title block prints another path, so its full-view zoom is another), or set
  `::autosave_backup 0` before the first load. `test_no_untitled_litter` rows F1 to F4
  hold the second form for the suites that drag the fixtures of `tests/from_user`. A
  suite that skips itself without a display leaves nothing there, so only the display
  arm shows it.
- **A no-log arm that prints `RESULT: ALL PASS` is a hollow pass** (issue 1919: thirty
  suites did, after the word "deferred"). The line is `RESULT: SKIP (no log)`;
  `run_suites.sh` answers it by running the suite again on the same arm with a private
  `--logdir`, and its SKIP line now prints the suite's own reason.
- **`RESULT: ALL PASS` under `run_suites.sh` says nothing about registration**: of the
  suites of five families measured for issue 1919, most passed there and printed no
  `OVERALL: ok` line. Measure with `regression_case_failed` on output captured as the
  driver starts a case: in `tests/`, `--nogui` and no `--logdir` on one arm, a display and
  `--logdir` on the other.
- **A bash wrapper between a launcher and xschem loses the private start directory.** Bash
  replaces an inherited `$PWD` that is not its working directory, and `$PWD` is where an
  untitled buffer's autosave goes. Wrap in something that leaves the environment alone.
- **`gated_xschem.sh` and `run_suites.sh` cannot show what a registered suite leaves in the
  tree: the regression driver's headless arm starts a case with `$PWD` = `tests/`** (row
  `VL9` of `test_regression_concurrency_1476` holds that), and the launchers hand a
  private `$PWD`. Suites registered long ago left `tests/untitled~.sch` that way, and one
  a `test_inv~.sch` beside a bench of the tree (issue 1919, the close, has the list); every
  one was green and clean under the launchers. Before registering a suite, start it as the driver
  does (cwd and `$PWD` = `tests/`, `--nogui --pipe -q --script headless/<t>.tcl`) and look
  at the tree afterwards; a suite that edits its untitled buffer sets
  `::autosave_backup 0` at its head, and one that needs the autosave removes its own file
  at its foot. `test_no_untitled_litter` is the last case of both lists and its row `G1`
  fails on a file left in the startup directory by a case before it.
- **A stand-in for the binary must not ride into the launchers a case starts itself.**
  With `XSCHEM=<stand-in>` in the environment of a case, `run_suites.sh` inside
  `test_untitled_autosave_1486` started the stand-in too, which forced its `$PWD` on the
  nested run: row `D1` went red and a file appeared that the suite does not leave. The
  driver exports no `XSCHEM`; take it out of the environment before the real binary is
  started.
- **A probe that lists "every file newer than the case's start" lists your own edits.**
  Edit nothing in the tree while such a run goes, or read only the names with a `~`.
- **A suite newly registered meets the display lane for the first time in the whole run** (2026-12-14). Both rows
  above passed in the fence, which starts each newly registered suite as the regression starts it but ALONE, and
  one of them 8 times more alone. A row that needs one view, or another writer to follow, can pass every run
  alone and be red beside the other lane. A red there is read by case before it is called a flake.
- **A reworded sentence is grepped for in EVERY suite before the gate** (2026-12-14, issue 2299). The replay
  door's end sentence went from one count ("<n> requests were refused ...") to one count per kind. Three suites
  that count it were turned with the change; a fourth, `test_ase_results_save_select_write_answer_2257`, kept the
  old pattern, matched nothing, and its rows `D2257-P2R6` and `D2257-P2R7` were red in the display lane of the
  whole run (`endsaid {}` where 1 was expected). Nothing before the gate ran it where those rows run: they need
  the session log, so the plain display arm and `--nogui` each pass with 2 checks and `--logdir` runs 15. When a
  change rewords a sentence or changes a sub-command's answer, grep `tests/` for the OLD words and for the
  pattern a suite would use to read them, and run every suite the grep names on the arm where its rows run
  (`run_suites.sh --logdir` for rows about the session log), not only the suites the change's author ran.

### A stand-in that stops a close is bypassed when the road changes (issue 1978)

Two fences died with `NORESULT (exit 0 -- binary never reported)`, not with a red row, when
File > Quit Xschem began to ask every question first: band K of `test_drag_abort_backup_1716`
wrapped `hierarchy_close` to refuse the teardown, and Quit no longer passes that proc; band Q
of `test_close_other_window_1720` answered every `ask_save` alike, and with no Cancel left the
real `exit` ran. A suite that drives a door which can end xschem stands in for `exit` itself
(count it, do not obey it), and gives the answers to a chain of questions in turn. After
changing a road, grep `tests/` for every proc on the OLD road that a suite renames, not only
for the procs whose arguments changed.

**A suite that litters its startup folder is invisible under the launchers (2026-12-08, the
eighth round of the 1915 batch).** `run_suites.sh` and `gated_xschem.sh` give every suite a
private startup folder (`$PWD` is a folder of its own under `tests/headless/.scratch`, and the
launcher changes directory first), so an edit of the untitled sheet with the autosave on
leaves its `untitled~.sch` there and nobody sees it; looking in the folder the launcher was
started from, or in the clone's root, finds nothing whatever the suite did. The full
regression's display lane hands ONE startup folder to all its cases and runs them with
`--logdir`: there the file stays, and row G1 of `test_no_untitled_litter`, the last case, is
red without knowing who left it. What names the case is a copy of the tree whose
`run_regression.tcl` looks into that folder after every display case and writes the case
down; one run of the lane. A suite that must keep the autosave on (it reads the folder beside
a bench for an autosave file) turns it off around every edit of the untitled sheet and reads
`[test_startup_dir]` at its own end (row Z1 of `test_more_sentences_in_status_line_1988`);
show such a row red on a variant of the suite without the guard. Check a hunt's method with a
positive control before believing its silence. Seen again on 2026-12-10 (the eleventh round's
gate): a JOIN's row drew a wire in a new empty tab of a suite that keeps the autosave on, and
every run of that suite under the launchers was green. A row added to such a suite is read
for an edit of an untitled sheet before the join is picked, and the suite carries its own row
Z1 (now also `test_move_given_up_at_quit_and_way_up_2113`). A second way to name the case,
with no copy of the driver: each display suite alone, started as the lane starts it (from
`tests/`, `env PWD=<an empty folder of its own>`, `--logdir`), and a look into that folder
after it.

**A litter check looks in the folder the launcher gives the run, not in the caller's
(2026-12-11, the twelfth round, issue 2173).** Issue 2173 made `xschem exit` without a display
keep an autosave file. Its builder started every suite that reaches that exit from a folder of
his own, looked into that folder afterwards and found it empty: the check could not fail,
because the launcher had changed into a private startup folder and removed it at the end.
Meanwhile the `untitled~.sch` of an edited untitled sheet was being kept in that private
folder, which in the whole regression's lane is `tests/` (row G1 of `test_no_untitled_litter`).
The check that can fail reads the folder where the file LANDS, from inside the run and before
the process ends: `[file dirname [xschem get schname]]` on the untitled sheet, or
`[test_startup_dir]` (row `E2173-W13` of `test_exit_without_display_keeps_autosave_2173`), or
a wrapper that sources the suite and lists `$env(PWD)` when the suite calls `exit`. Show the
check red once on a state that does litter before trusting its silence.

**A door that learns to ask or to refuse turns another suite's rows over, and the rows read
as green claims about the old behaviour (2026-12-08, the ninth round, issues 1994 and 1995).**
Rows L5, L7 and L8 of `test_discard_removes_autosave_1980` stood on "File > Open inside a
block asks nothing" and "a reload of a file that is no sheet empties the window": when the
doors began to ask and to refuse they went red, and one of them (L8, a note does not outlive
its load) had lost its own premise. A row whose premise the change removes is not just
re-pointed at the new value: find another way to make the premise (there, the mark taken off
the edited sheet by hand, so that nothing is asked), and show the rewritten row red once with
its guard taken out of the code. For the reds of a new suite, `XSCHEM=<the old binary>` with
`run_suites.sh` needs only a folder that holds the old binary and the old Tcl together; a
start in the user's form needs the folders beside `src` too, so point its `src` link at a
whole unrepaired tree. A stand-in for `ask_save` gets NO argument for the plain `save file?`
(the words are the proc's default): note the default when the argument list is empty.

**`xschem go_back` does nothing inside a key's handler, and a guard row can inherit the
answer of the row before (2026-12-08, the repair pass of issue 1994).** A walk up the
hierarchy made with `xschem go_back` from Tcl works from a menu entry and silently stays put
from a key bound through the key table (Ctrl-n): the dispatcher's `go_back` branch runs only
while the window's busy count is 0, and the key's handler holds it at 1. The first cut of
"File > Clear Schematic inside a block asks about the bench" passed every row driven
through the menu and cleared nothing through the key; only the row that pressed the key
with the answer No showed it. Drive every door of a change through each way a hand reaches
it (the menu entry AND the key, `xschem callback <win> 2 x y <keysym> 0 0 <state>`), with
the answer that makes the door act, not only with Cancel. And a stand-in's answer is a
global: a guard row "the file dialog cancelled" that did not set `::PICK {}` itself ran with
the name the row before had picked, and was green for another reason on the new code and red
on the old. A row sets every answer it stands on.
The cure of the first half made the next defect: the busy count was taken off for the walk,
an alert with no grab waited inside it, a press on another tab got in, and the count was put
back on a window that was no longer in front: that tab was dead (the closing read found it;
no row pressed a tab while a box waited inside a key's handler). A count that guards a
window is not lowered to get one call through: let that one call through, by name of its
caller (rows N1 to N4 of `test_doors_ask_before_sheet_goes_1994`). And a generated
press and release on a tab's button starts the tab bar's drag handlers, which raise a
background error (`bad window path name ".tabs.mm"`) whose box then holds the suite until
its timeout with nothing printed: press a tab with `<button> invoke`, and when a suite
stalls silently, print `wm stackorder .` from a timer: an `Application Error` box says it.

**A row that registers a simulator isolates the suite first, and an item's own copy does not
run the fence that says so.** Rows added at a join registered a stand-in simulator in a suite
that had none before; row L1 of `test_ase_simchoice_1395` reads every suite's text for a
registration with no `test_sim_registry_isolate` (or redirect) above it, and went red only in
the full regression. When a row is added that calls `ase::sim_register`, put
`catch {test_sim_registry_isolate}` after the suite's `source` lines and run that fence.

- **A stale `src/Makefile` is invisible in the tree** (the why of CLAUDE.md's "Editing
  `src/Makefile.in` obliges you to re-run `./configure`", as that file held it until
  2026-12-08): `src/Makefile` and `config.h` are generated and gitignored with no
  self-regeneration rule, and in-tree `XSCHEM_SHAREDIR` resolves to `src/`, so a Tcl file
  that `make install` never shipped is still found. Only an installed build shows it.
- **How a binary goes stale without anyone building wrong**: `git stash` → build →
  `git stash pop` leaves the binary of the stashed tree under the restored sources, and no
  harness builds. The audit that follows is plausible, with wrong answers.
- **Why `full_audit.sh` counts crash and timeout in one column** (`crash/timeout` in
  `SUMMARY:`): a startup Tcl error popup hangs rather than failing.
- **T1's display arm, lanes and lock, the mechanics** (as CLAUDE.md held them until
  2026-12-08; the knobs, their values and defaults stay there). `T1_DISPLAY=auto` counts
  as another live run on the dev display an `xschem` with `DISPLAY=:99`, or a T1,
  `run_suites.sh` or `full_audit.sh` on the same state dir, matched by `/proc` identity;
  with one lane the `hcases` rows gated on `devdisplay.sh status` follow the run to its
  private Xvfb. With `T1_LANES=2` the display lane is given the display `T1_DISPLAY` picks
  (its own HOME and `$PWD`: the two-lanes bullets above), and the display rows of the
  `hcases` get a private Xvfb; the verdict, which only the run writes, reads as a
  one-lane run's once `lanes=`, pids and times are masked. Fences: rows VL
  (`test_regression_concurrency_1476`), TDL (`test_t1_display_arm`), H8 and X5
  (`test_home_isolation`). A stale publish lock is broken only on evidence: the owner pid
  is gone, or `/proc/<pid>/cmdline` is no longer the script; one that can be neither taken
  nor broken lets the run proceed UNLOCKED with a warning.
- **"Both arms" means the arms a suite is registered for.** A suite that stands in `hcases`
  alone can wait for ever on a display: `test_shape_draw_gate` armed `xschem place_text` in
  its table of competing commands, and with a display that is the modal `Enter text` dialog
  (issue 2045: started on the display arm with a family of suites, it sat there until it was
  stopped; without a display it takes seconds). Issue 2217 gave that suite, and
  `test_descend_doors_1228`, a stand-in for the one box each meets on a display and an entry
  in `dcases`; the lesson holds for every suite still in `hcases` alone. Before a family is run on the display arm,
  read each suite's line in the two lists of `tests/run_regression.tcl` and leave out the
  ones that are in `hcases` only; give every first run on an arm a time limit.
- **A row about the session log needs an edit that IS in the log, and a start that is not
  can be the whole point** (issue 2045). `xschem wire x1 y1 x2 y2` given by the suite writes
  no line; a wire drawn with `w` and two clicks writes `xschem wire ...`. The start of a
  gesture (a wire, a line, a shape, a move by its key, from the menu bar, the context menu
  or the toolbar; a paste by Ctrl-v) writes nothing, so
  a press that only gives the gesture up must not be written as `xschem undo`: given again,
  that line finds nothing in hand and takes back an edit. Compare the SHEETS (the session's
  and the one the log's lines leave on the bench as saved), as rows G of
  `test_u_gives_up_a_line_or_a_shape_2045` do; the rows print `skip:` under `--nolog` and
  run under `--logdir` and on the display lane.
- **A file's number is free the moment its last name and its last descriptor are gone, and
  the disk hands it to the next file made there** (issue 2219). A row that swaps a file by
  delete and create must not count on the new file's number differing from the old one's:
  which number it gets depends on what else is free in the folder, and that moves with every
  other writer (the other lane of a whole regression, a suite beside yours). Row `L4` of
  `test_save_looks_at_the_name_once_more_2036` was green alone and red in a whole run for
  exactly that. The same holds for the product: an identity "by device and file number"
  noted from a descriptor is sound only while a descriptor on that file is still open; after
  the close another file can have it. To test such an identity, FORCE the bad order instead
  of waiting for it: take the lower free numbers first with files of the suite's own
  (`take_below` in that suite), then delete and create; prove the fixture on a file nobody
  holds (`reuse_shown`: the new file has the deleted file's number, read with `file stat`),
  print `skip:` where the file system does not hand numbers over, and read which files the
  process holds open from `/proc/self/fd` (`held`). A row that reads a file which the bad
  order removes guards the read (`file exists` first), or the group aborts where the row
  should be red.

- **The display lane's home is one home for every suite of the lane, and it remembers the
  last window's size** (the launch context's `geometry` file; the first whole run of the
  twelfth round, 11 December 2026). `test_form_stays_other_tab_2165` passed alone, behind
  its neighbour in the list and on every arm of `run_suites.sh`; in the lane it stood behind
  suites that leave a short main window, the next xschem opened at that size, `zoom_full`
  gave another zoom, and its clicks "off the block's middle" met no device. A suite whose
  clicks are worked out from the zoom takes its own window size before its first sheet
  (`wm geometry . {}` gives the size a fresh home shows) or works its places out so that
  no zoom moves them off the thing. To see such a red again, run the suites that stood
  before it in the lane and then the suite in ONE `run_suites.sh` call with
  `XSCHEM_TEST_KEEP_HOME=1`: the kept home shows what was handed on. A suite that passes
  alone has not been run as the regression runs it.
  The same holds for a row that measures a window as it comes up (row R20 of
  `test_ase_tran_infotimes_2354`, 19 December 2026: a status line's label measured in a
  window the lane's home had left 600 px wide, red in the whole run alone): such a row
  takes the window's own size first too. Where the lane's order that led to it is not
  known, a home seeded with a `geometry` file of that size (`XSCHEM_TEST_HOME=<dir>`)
  shows the red again.
- **A fence that reads a source file as text is moved by a respelling that changes
  nothing** (the same run). `test_descend_doors_1228` pins how often one literal call
  stands in `src/xschem.tcl`, and `test_selflog_grep_guard` wants a hand-written log line
  within two lines of its `log_action -emitted` test; an item wrote two of those calls
  with an `expr` in the flag's place and put the log line one branch deeper, and neither
  suite was in that item's own runs because the item had not changed either suite. Before
  a hand-back, `/usr/bin/grep -l` the registered suites for the literal a changed line
  held, and before a gate run every registered suite that reads a source file as text in
  the merged copy.
- **A new suite is seen red against the BINARY of the code before, with nothing put aside**
  (issues 2192 and 2231). The launchers take the binary from `XSCHEM`, and the binary of a
  built tree reads that tree's own Tcl: `XSCHEM=<the tree before>/src/xschem
  tests/headless/run_suites.sh --logdir <suite>`, started in the tree that holds the suite,
  runs the new rows on the old code. Run it again after every row you add: a guard that is
  green on both builds and a row that is red on the old one are told apart only so. The
  launcher prints the `FAIL:` and `skip:` lines and no `note:` line: a value you want to
  read goes into a row.
- **`xschem get ntabs` counts the tabs BESIDE the first** (0 with one tab): a row that
  expects "one tab" from it is red for its own reason (row `R2231-S3`, its first cut).
- **A wrapped menu entry and a bare one are two roads to the session log** (issue 2192).
  A row of `src/actions.csv` whose `nolog` field is 1 is entered bare (File > `Open`, `Save
  as`, `Close schematic`), and the wrapper of every menu's `invoke` writes its line; the
  others go through `menu_action_logged` (File > `Open selected schematic in new window`).
  A rule about "the line the press's wrapper writes" has a row on each road.
- **A row that reads the session's log line alone can pin a fault as the wanted end** (issue
  2192, row `R2192-L2b`, its first cut: "the bench is saved, the log holds the comment and no
  live line" asserted a save that was in no line of the log). A row about what a door writes
  into the log is read at the END of that log given again in a fresh xschem on a FRESH COPY
  of the files the session wrote (the file's bytes, the `*`, the forms and boxes that came),
  and compared with the session's end. Put the files back before the next row.
- **A line the engine writes takes the wrapper's own line out of the log** (issue 2192):
  `menu_invoke_logged` and `ciw_log_outcome` write only where nothing was written. Before a
  door logs a line for work it did on the way (a save before its form), ask whether the
  wrapper's command is that door alone (`door_press_is_own`), and give the row of a typed
  line of two commands (`xschem wire ... ; <the door>`): its first command must stay in the log.
- **The quiz bank's proofs quote calls of the C code too: grep `src/startup_quiz_bank.tcl`
  with `tests/`** (issue 2234). A logging call that went through a new helper
  (`descend_log_line()`) reddened a row of `test_selflog_grep_guard`, found by the grep of
  `tests/`, and row A15 of `test_startup_quiz`, which that grep cannot see: an older
  question's `proof` held the old call word for word. The question was still right; its
  proof follows the call.
- **A row that needs the session log on every arm starts a child xschem with `--logdir`**
  (the suite of issue 2234: `exec timeout <n> [info nameofexecutable] --nogui
  --pipe -q --logdir <a folder of the scratch> --script <file>`). The child's `Xschem.log`
  is the session's; a second child, started with `--nolog`, is the fresh xschem that
  replays it, and the parent compares the files on disk. No row then waits for the
  `--logdir` arm to be run.
- **Before naming a new `xschem` subcommand, grep `src/scheduler.c` for the name in
  quotes** (issue 2228). The dispatcher is one chain of `strcmp`: an older branch of the
  same name wins and the new one is never reached, with no word from the compiler. Mine met
  the older `instance_at <x> <y>`; the call sat inside a `catch` in `slickprop::log_apply`,
  so the form's line silently lost the words it was to gain, and only the rows that read
  the line from the log's file (the `--logdir` arm) and a child's empty report said so.
- **An unregistered suite can leave an autosave file in the tree that git does not show**:
  `test_readonly_guard` edits `xschem_library/examples/Q1.sch` unsaved and leaves
  `Q1~.sch` beside it (and ends `NORESULT` under `run_suites.sh --nogui`, on the code
  before issue 2228 too). After a sweep of suites found by a grep, run
  `find <tree> -name '*~.sch' -not -path '*/.scratch/*'`.
- **A count over a whole source file measures the file, not the function the row is
  about** (issue 2217). Row G3b of `test_rdw_seam_1245` counted a comparison over all of
  `src/save.c` to hold what ONE function compares; another function gained a comparison of
  its own and the row went red with the function unchanged. The suite was in no list, so
  it stood red unseen. Take the count inside the function's own text (`rs_cfunc` there:
  from the definition line at column 0 to the first closing brace at column 0, comments
  blanked first); a function that is not found then counts nothing and the row is red.
- **A check that edits a cell OF THE TREE sets the autosave off before its first load**
  (issue 2217). The first edit writes `<cell>~.sch` beside the cell and a check that ends
  with the edit unsaved leaves it; `git status` does not show it. The check that made it
  never notices: a script's `xschem load` is not asked `Recover unsaved changes?`
  (measured on a display, with the autosave on and off). The file is offered to the next
  person who opens the cell by hand. Section Q of `test_no_untitled_litter` holds the
  checks that load `xschem_library/examples/Q1.sch`; a new one joins by its text only when
  it names `examples/Q1.sch` on one line (as a path, or as the last words of a `file join`).
  A row over text does not see the cell under another spelling, another cell, or a guard
  switched on again: for those the section reads the disk (every `*~.sch` and `*~.sym`
  under `xschem_library` at the suite's head and after each child).
- **A start on a display with neither `--nolog` nor `--logdir` writes a session log into
  `$TMPDIR`, else `/tmp`** (issue 2217), where ten names are shared by every session of the
  machine: a child a suite starts so pushes somebody's log out at every run. Give every
  display child `--nolog` (or `--logdir` with a folder of the suite's own, where a row reads
  the log). Row X2217-TD11L of `test_t1_display_arm` measures it for the children of row
  TD11 by handing them a temp folder inside the fence's scratch and reading it afterwards;
  run any suite by hand with `TMPDIR` set to a folder of your own.
- **A row that runs a child says why the child is red** (issue 2217): its exit status and
  its `FAIL:` lines, `timed out after <n> s`, `no verdict line`, or that the script is not
  there. The child's output file goes with the suite's scratch folder, so a row that says
  only "red" cannot be read after a whole run.
- **A box or a form a suite meets only on a display gets a stand-in for that suite's own
  run, and the stand-in answers ONE thing** (issue 2217). `test_descend_doors_1228` answers
  `yes` to the one question its rows meet and `no` to any other, and a second question is a
  red row: a stand-in that says `yes` to everything would also say it to `Save changes?`.
  A row that reads a sentence where it is said reads it per arm: on a display the status
  line can hold a short form and the Command window the whole sentence (issue 2038).
- **A path that begins `../` is read against the working folder, and the launchers start
  xschem in the tree's root** (issue 2239). `xschem load` of a file that is not there gives
  an empty sheet and no error, so the rows after it were green over nothing. Name a bench
  from the script's own folder (`[file dirname [info script]]`), and give a row over a
  list a count that fails at 0.
- **A suite that needs a display, or the session log, says so on an arm that has none: call
  `arm_need`** (`tests/headless/arm_need.tcl`, issue 2239) before the first Tk command. It
  prints one `skip:` line with the armed spelling and `RESULT: SKIP (...)`; for a missing
  log the line is `RESULT: SKIP (no log)`, which `run_suites.sh` answers by running the
  suite again with a log, so its rows do run. Without it the suite dies at `focus` or
  `winfo`, prints no verdict and the launcher says NORESULT, which reads like a crash. It
  does not excuse a start that asked for a log and has none: that stays a red row. Such a
  suite goes in `dcases` alone (a `RESULT: SKIP` is no completion for the gate), and its
  name goes in the list of `test_arm_need_2239`, which fails for a caller it does not know.
  `arm_need` is not all the gate's start asks of such a suite: it also runs from `tests/`
  (so every file is found from `[info script]`) and in a startup folder the whole lane
  shares (so the autosave is off); the next bullet.
- **Before a suite is registered, start it as the gate starts it; no launcher does** (issue
  2239). `run_suites.sh` and `gated_xschem.sh` go to the tree's root, make the script's path
  absolute and give every run a startup folder of its own. `tests/run_regression.tcl`
  starts a case from `tests/` with a relative script path (`../src/xschem --pipe -q
  --logdir <dir> --script headless/<suite>.tcl`), and one display lane keeps ONE startup
  folder for all its cases. Two things follow. A suite finds its fixture and every file of
  the tree from `[info script]`, never from the working folder: four suites that were green
  under both launchers were red in the gate's line (three died, one at its rows) on a path
  written from the tree's root, `xschem_library/examples/nand2.sch`. And
  a suite that edits the untitled sheet takes the autosave off at its head (`set
  ::autosave_backup 0`) and goes in the `guarded` list of `test_no_untitled_litter`, or it
  leaves `untitled~.sch` in the lane's startup folder and row G1 goes red for whoever runs
  last. Measure both in the gate's line, the cases in list order in one startup folder.
- **A row that reads the stacking order after a `raise` waits for it, bounded** (issue
  2239). The window manager carries out a raise in its own time and `wm stackorder` asks
  the X server; read in the same moment it can still answer the old order (row W7 of
  `test_ase_run_says_no_netlist_1984`, red once in many runs). Wait with the suite's own
  bounded loop, then read and assert. To show such a flake, force it: put the product's
  raise behind `after 300` in memory and the row without the wait is red every time.
- **"The wires were left behind" is a claim about what the wires cover, not about their
  list** (issue 2239). The product breaks a wire in two where a pin comes to rest on it, so
  a row that compares the wires by index sees a "moved" wire where none moved. Compare the
  stretches the wires cover (`wire_cover` in `test_cadence_drag`), and give the instrument a
  row of its own with a split, a shift, an added and a missing wire.
- **A row that says "nothing set" sets nothing first** (issue 2239). A designer's shell
  exports `PDK`; row PK1 of `test_op_param_store_1245` read it as the product's answer for
  "nothing set" and was red for whoever ran it from such a shell. Read what was inherited,
  take it away, then measure. And a row whose wanted value belongs to an arm asks for the
  arm's value (rows NT17 and NT18 of `test_ase_core`: the sink list is empty with
  `--nolog` and `log` with a session log, where the notice must also be in the file).
- **"Stock" means every later switch off, not the one switch the suite knew** (issue 2239).
  `fluid_editing` came after `test_wire_vertex_grab`, is on by default and gates the grab
  of a free end by itself; a row that set `cadence_compat` to 0 and called that stock was
  red from then on. Pin each switch the row is about, and hold what the default does in a
  row of its own.
- **A fixture that plants a file where the product would write it checks that the place is
  inside its scratch** (issue 2239). The OP dump's path is handed to the simulator in lower
  case, folders included; under a tree whose path has a capital letter the saved-results
  suite planted its dumps in a lowercased twin folder outside the tree and left them
  there. The suite now takes a scratch root without a capital (`$TMPDIR`, else `/tmp`).
- **A log line is a Tcl command: match its words, not its braces** (issue 2239). The
  session log writes `xschem instance lab_pin.sym ...`; `test_action_replay.sh` asked for
  `{lab_pin.sym}` and was red on a line that replays.
- **A row that counts what the Command window was told takes its count before the row's
  own clean-up** (issue 2275). With the session log on, a command of the SUITE that is
  logged (`xschem unselect_all` over a selection) is mirrored into the Command window
  through `ciw_echo`; rows `K7` and `K8` of `test_rdw_window_1245` emptied their recorder,
  ran that command and then counted, and were red on the display lane only. Empty the
  recorder after the clean-up, count before it, and end a stand-in for `ciw_echo` with
  `return`.
- **A wait for a box is a binding on the box, not a timer that looks for it** (issue 2275).
  A poll that never met its box went on polling through the rows behind its own and could
  answer THEIR box; and one word (`box-never-seen`) stood for a box that came late and for
  a box that was gone at the second look. Bind the box's `<Map>` on its class, look
  `hold` ms after that, give every way of missing its own word, answer a box that stands
  at every miss, and end the wait in the row that began it. A box can still come AFTER the
  row has its word (the bound is over; the offer's end mark was written by a chain of an
  earlier start), or after the row's own box was answered (a product that asks twice), or
  between two rows: give EVERY state of the wait an arm that answers it, and a row that
  names it. Left standing, it held the suite until its time limit. And DRIVE the case in a
  row that is bounded by a timer of its own (row `T7`: the product made to ask twice), so
  that a wait that loses the arm again gives a red row and not a stall.
- **The suite's watchdog makes `::puts` a Tcl proc** (`tests/headless/scratch.tcl`). A row
  that asks "is `puts` Tcl's own command again" is red in every suite that sources it. Ask
  it of the command UNDER the wrapper: `[catch {info body ::__wd_real_puts}]` is 1 for
  Tcl's own command and 0 for somebody's proc. "The same as before the action" alone is
  the weaker claim: a capture that stood before the row's first read passes it (row `PC6`
  of `test_ciw_puts_capture` was turned that way once and holds both legs since). And
  "under the wrapper" alone passes a capture that stands OVER the wrapper: ask at the
  row's first read that `::puts` itself is the wrapper (its body calls `::__wd_real_puts`).
- **A fixture's places are the screen's** (issue 2275). The six tooltip rows of
  `test_rdw_window_1245` put a window at `+1000+500` and the main window at 761 pixels of
  height; on a screen 1366 by 768 the widget the pointer is sent to is past the screen's
  edge, the pointer stops at the edge and `balloon_show` shows no tip for a pointer that
  is not over the widget. A red on a smaller screen is first asked of the fixture. The
  cure: the place the row asks for AND what the screen allows (`fz_x`, `fz_y`, `ht_main`).
  And an expectation that is one of two rules of the product (a tip 20 px right of the
  pointer where it fits, mirrored to its left where it does not) is worked out from the
  measured pointer, tip and screen, and the row says which rule it asserted: row `FZ18`
  said "20 px right" on every screen and could not hold on 1366 columns.
- **A row that waits for a window the product shows after a delay waits ON the window,
  with a bound** (issue 2275, the repair pass). Rows `HT12` and `HT15` waited a fixed count
  for the 1000 ms tooltip and passed with 0.7 s to spare on a busy machine. `ht_wait_tip`
  ends when the tip is there, or when no show is queued any more and the old wait is over
  (the leg "no tip comes"), or at 8 s, and prints what it saw where a tip was owed.
  A WAIT ON A WINDOW MUST NOT BE WEAKER THAN THE COUNT IT REPLACED: the first cut read the
  tip the moment it came, and a tip taken away 300 ms later passed, where the fixed count
  had read it later and was red. The tip counts when it has stood `HT_SETTLE` ms.
- **A fixture never stamps a file again that a window has loaded** (issue 2275, the hunt
  for row `T7`). `file mtime $f [expr {[clock seconds] - 100}]` before the load and the
  same line after it give two different times whenever the second turns between them, and
  the editor reads "the file's time is not the one I loaded" as an edit at its next event
  (`callback()`): the sheet is marked, the autosave writes, a question about an unedited
  sheet is not asked. The red comes once in some dozens of runs and in no traced run until
  the turn is forced: to force it, wait between the two calls until `clock seconds`
  changes, serving no event. Stamp once, and derive every other time from that file's own.
- **Two Tk message boxes of one parent have one path** (issue 2275, the last pass): Tk
  destroys `.__tk__messagebox` before it makes the next. A net that tells "the row's own
  box" by its path takes a box that replaced it for the same one, and a timer kept for a
  path presses whatever box has it when it fires. Keep `winfo id` beside the path
  (`box_id` of `test_file_doors_ask_1959`), and the title before the row's own box came.
- **The order of two calls that leaves no trace gets no row; say so** (issue 2275). The
  campaign's launch puts the selection back on the last run and then writes the status
  word. With the two turned in memory the short form of issue 2236 was gone at both
  moments a row can read (while the first point runs, after the campaign): a repaint asks
  the mark again. The row that holds is the one that is red with the reset taken OUT.
- **A cure turns the row that PINNED the fault, and that row is in nobody's family by name**
  (issue 2303). Row RD2244-T5 of `test_log_ends_as_session_2241` held "the replay has the
  text NOT selected (older, pinned as it is)", and rows T1 to T3 beside it compared
  everything but the selection for that reason; rows T1 to T3 of `test_sympin_drop_log` held
  the number of words of the pin's line. A line of the log that gains a word: list the
  registered suites that read the log AND place something (`actionlog_filename`, `loggained`,
  `logsize` crossed with `place_`, `-place`, a placing key), run each on `--logdir`, and turn
  the pinning row with its reason in the same change, with the note in the older issue's
  Limits. And a probe that asks the window's pixels whether a thing was painted
  (`xschem window_snapshot diff`) places the thing INSIDE the view first: the fixture's
  usual free place lies above the window at the view of the whole sheet, and both builds
  answered "nothing changed".
- **A suite in a subfolder is run by its PATH, and the folder's own runner is not a
  stand-in for it** (issue 2326). `tests/headless/run_suites.sh` takes a bare name of
  `tests/headless/` or a path with a slash (`tests/headless/wireedit/test_wireedit_09_orphan_stub.tcl`);
  the name `wireedit/test_...` without `.tcl` answers `FATAL: no such test file`.
  `tests/headless/wireedit/run_wireedit.sh` starts every suite of the folder in the tree's
  ROOT on an untitled sheet with the autosave on: each start keeps the autosave file of the
  one before it under a name `untitled_unsaved_<date>_<n>.sch`, and a run leaves those and
  `untitled~.sch` in the root. Look into the root after it (`ls untitled*`), and remove
  what your own run made.
- **A row for "this stub is still removed" needs a stub the gesture MADE, and a wire drawn
  before the gesture is not one** (issue 2326). The older row of the pass that removes
  wires after a move drew its stub and then moved the device in place: it held the pass's
  fault as its feature. A wire is a stub of the move when its free end stood on something
  before the move that the move took away: draw that something (a second wire the user
  selects with the device; autotrim off, or the first wire's end cuts it), and read the
  wire gone on the code before the cure and after it.
- **A row can hold a pass's old behaviour without naming the pass or its sentence: a grep
  of `tests/` does not find it, the run does** (issue 2326). Rows K4 and K10 of
  `test_move_rail_tail_1825` (registered) said that a loose wire on the pin of a dragged
  device goes; no word of them names `remove_move_orphan_wires()` or what it says. Before
  changing what a clean-up pass removes, RUN every registered suite that makes a move with
  wires taken along (`/usr/bin/grep -lE 'stretch|cadence_compat|fluid_edit'
  tests/headless/test_*.tcl`, joined with the registration lists), not only the suites
  that a grep of the pass's name finds.
- **A row about the END's later attempts needs a move the END makes more than once, and
  says in its answer which attempts were made** (issue 2326). A count that is reset per
  attempt and a note carried over the regrab between two legs were each green in every
  row with the line taken out, because no row's move went past the first attempt. A
  fixture in memory that does: `devices/conn_3x1` (three pins one grid pitch apart), a
  wire on each pin, dragged by one pitch both ways at once, so that its pins land on the
  rows of their neighbours' wires. The row turns the trace on for its own steps (`xschem fluid_trace
  start <file of the scratch folder>`, `xschem fluid_trace stop`), reads the lines of the
  LAST END only (every live step of the drag writes its own attempts before it) and puts
  the attempts into the answer it compares: a fixture that no longer reaches the third
  attempt then turns the row red and says so, where a comment would go on saying it does.
  What the sentence counts is told to the Command window with a display only: such a row
  prints its `skip:` with no display and is seen red where it runs.
- **"A line before the next event of the user" is not "the line of that command", and a
  probe's own next line shows it** (issue 2303). A mark made at a key press was to be taken
  off by the line a door writes for a start of its own, and the first cut told that line by
  "a live line with no event of the drawing area since". A tab's button, a form's button
  and a script all write a line with no such event between: the key `t` with its form
  closed, then a tab closed, took the tab's own line for the start's and the mark was lost
  (seen only because the probe closed the tab by a call right after the key). The doors
  that write a command's line say so themselves: `xschem log_action -reset` before the
  command, `-emitted` after it, then the line at once; tell the line by those two calls.
  A command that writes its own line BEFORE its start (`xschem create_instance` on a cell)
  leaves the door silent after the question: the next live line is then nobody's start
  either (row L11; found by reading, after every road of the tables was green).
  A row for it writes a live line straight after the key, with NO hover between (row L10
  of `test_put_down_selects_2303`): the fixtures' habit of a hover after every key hides
  it. And a line written LATE (held until the next line of the log) is read by a row only
  after a line that brings it out: `session` of `press_lines_2249.tcl` writes `# end of the
  steps` for the held click's line, which brings this one out too; a row that reads the
  log's file straight after the gesture reads neither.
- **A line that names no window is read where the replay stands, and the pointer's crossing
  between two separate windows writes no line** (issue 2303, its second part repaired). The
  one line of a start was brought out by the next line of ANY window; with a tab taken out by
  `Detach to window` it then let the OTHER window's selection go, and the replay kept a text
  the session had deleted. A rule that told the two windows apart by which of them WROTE a
  line had the same fault one line further on: where a replay stands is decided by the lines
  that move it, not by who wrote, and the rows had only a click, a put-down or nothing
  between the crossing and the start. A scenario for such a rule needs a line of the
  crossing window that SELECTS NOTHING there (a setting's key, a typed setting): a click's
  line, read in the wrong window, repairs the selection by itself and hides the fault. The
  rule now writes no such line while a second separate schematic window is open. Rows for
  two windows give the crossing as the window's Enter event (`xschem callback <window> 7 0
  0 0 0 0 0`), read each window's end by its own path (the whole of such a replay is not the
  session's, before the cure too: the older limit), and come in pairs: the row where no line
  may be written (a second window open) and its control (the second window closed: the line
  is written again); rows X5 to X14 of `test_put_down_selects_2303`. A rule that never
  writes the line again after a second window was once open reddens the controls. A
  Waveforms window is a context too and is no schematic window: a rule that counts "the
  windows that are open" gets a row with one open (rows X12, X13). And a flag
  that says "a door's command runs" is shown stale by LEAVING it stale: `xschem log_action
  -reset` with no question and no line after it, then the key (row L12). The first cut of
  that row wrote a line after the `-reset`; the line raised the flag "this command logged
  itself", the later question was answered yes, and the row was green on the fault.
- **A click's line read with a thing on the pointer takes the window's bits down, and the
  last click's line is not in the Command window yet** (issue 2303, its third part). A
  control for "the replay door leaves a copy or a text in hand" was given the same log as
  its rows, beginning with `xschem select_at`: read while something is selected that line
  takes every bit of the window down (`unselect_all()`) with no end of what was under way,
  and the control read "nothing in hand" on the build of before too. That is no put-down:
  measured, a move is frozen where it hangs with no undo step, a copy is lost, a paste
  stays on its source, a symbol or a text is left where it hung. A person's door now does
  not start there (rows R-held of `test_put_down_selects_2303`); a row about a thing in
  hand at any OTHER door gives a log that holds no click's line. And a count of what the
  Command window was told, read right after a session's last click, is one short: a
  click's line is held until the next line of the log, in the window as in the file. Write
  a line that brings it out (the mark of the steps' end) before the count is read (row K1
  read 50 for 51). `run_suites.sh` prints a suite's failing rows and its `skip:` lines
  only: a row that is to show its measure prints it in the `FAIL-why:` line of a red, so
  pin a first guess and read the red.
- **The first part of the status line shows where the pointer is** (issue 2303, the rows
  R-wait-*-alone). A row that asked "does a prompt stand in the status line after the door
  that the Escape key takes away" read `.statusbar.1` and `.statusbar.10` and compared the
  two texts: ten rows were red by `mouse = 900 -100 - selected: 1 ...` against another
  place. `.statusbar.1` is a command's prompt only until the next pointer event writes the
  pointer's place over it; read it, drop a text that begins `mouse = `, and compare what is
  left. And "what the key takes away" is measured by pressing the key in the same state in
  the same row, not by a text pinned in the row: the key leaves `DRAW POLYGON!` in
  `.statusbar.10` (older), and a pinned empty text would call that a fault of the door.
- **A refusal is seen red as "the door ran"** (issue 2303, rows R-held). A row for "the
  door does not start" asserts the whole state before and after (both words of the
  window's state, each device's place, the shapes, the selection, the modified mark, the
  pointer's place, the count of replays begun) and the sentence; on the build of before it
  is red in every one of them. A row that asked only "is the thing still in hand" was
  green on that build for a log of put-downs alone.
- **A row that stands on a race is green on a busy machine and red on one at rest; set the
  order from the row** (issue 2336). Rows K2 to K6 of `test_ase_viewer_keys_2220` read where
  the keyboard is after a first run. Three parties decide that: the run-start watch that looks
  at short intervals (`ase::ui::kbd_back`), the window manager that gives a new window the
  keyboard, and the stand-in simulator's end, which starts the plot. The stand-in ends almost
  as it starts, so the plot began before the watch's first look, and whether that look was
  served before or after the Waveforms window had the keyboard was a matter of a few
  milliseconds: green in every whole regression on a loaded machine, red every time the
  machine was at rest, with nothing changed in the code. The row waited long enough; no wait
  would have helped, because the product itself came out two ways. What to do with such a
  row: trace one red run and one green one with the times of the map and focus events and of
  the product's own calls (an execution trace on each proc, a `bind all` line for `FocusIn`
  and `Map`), name the parties, and write a fence that SETS their order. For a party that
  works by `after`, a command `after` of the suite's own in the product's namespace keeps
  that party's request and serves it when the row says (it hides `after` for the whole
  namespace, so it hands every other request to Tcl's own; it answers the `cancel` of its
  own tokens); for a party that is a call, a wrapper around the call waits (bounded) for the
  state the fault needs and then serves the kept request. What the row found at each forced
  moment goes into the row's value, so an order that did not come about is a red row and
  never a green one: rows J2336-F1 to F3 of `test_plot_join_keeps_keyboard_2336`. Such a fence
  is red on the fault on a busy machine too, where the plain row was green. And a stand-in
  simulator that ends at once is not a designer's run: say in the issue file how long a real
  one takes.
  **One order set is one order fenced.** The first cut of that fence set the order the
  diagnosis had traced (the plot begins with the keyboard on the log window) and was green on
  a cure that the plain rows still showed red, less often, on a machine at rest: there the
  run's end was served before the log window was on the screen at all, a second order of the
  same three parties, which the cure did not ask about. Before the fence is called done, list
  for each party whether it can come before or after each other one, and set every order that
  can happen (row J2336-L1 takes the window off the screen as the product makes it and shows
  it when the plot is made). Then run the plain rows on a machine at rest, with the load
  written beside each result: a claim about a machine at rest is not measured on a busy one.
  And a cure that decides ONCE, earlier than the code it stands in for, is tried with the
  person's hand in between: a press made after the decision and before the code acts on it
  (rows J2336-P1 to P3).

- **The simulator behind a bare `ngspice` can change under a round** (2026-12-16). In the middle of a batch the
  link on the search path moved from one build of the fork to the next, and the newer build was installed again
  three times that day, once nineteen minutes into the gate. Every gate before had run with the older build behind
  every suite that starts `ngspice` by name. What was done, in this order: the suites that reach a real simulator
  were run on the code BEFORE the batch with the new build behind the link, so that a red would have had an owner
  (none came on an arm the regression runs); the gate's record notes the link's target and its checksum at the
  start and at the end; a red of a suite that reaches the simulator while the build moved is run again before it
  is believed. For a row: assert the simulator's word (the first words of a `Note:` line, two runs of one build
  that differ or agree), never a figure the simulator computed, and never expect the program on the search path
  to LACK a feature: ask the candidate what it has, or name a build by its path.

- **A timeout on an arm where the suite is not registered is not the gate's** (2026-12-16). In that measurement
  `test_ase_optier_0963` did not end within 400 s on the display arm, three times, with the older build and with
  the newer one; it is in the list of the arm without a display only, where it passes in seconds. Read the two
  registration lists before a red of a hand-run arm is laid at a change's door, and run the suspect once with
  the thing that changed taken away.

- **A list of suites made by NAME misses the suite of another family that moves things, and a suite whose rows
  are skipped without the session log is run with it** (issue 2352). The change refused moves that were made
  before. The suites run for it were listed by name (the suites of the fluid passes, the issue's neighbours,
  the suites that use a real pointer), and two suites named for something else held such a move as made:
  `test_cadence_drag` (a gate dragged by 30 pixels) and `test_rectangle_line_2251` (rows L12 and L19: a wire's
  end picked by a rectangle, then the key `m`). Both went red only in the whole regression. A wider list (every
  suite holding the word `stretch`) had both and saw neither: the second was run without the session log, where
  its L rows are skipped and ONE `skip:` line says so; the first is green or red by the size of the window (the
  next lesson). For a change of what a MOVE does, list the suites by what they DO:
  `/usr/bin/grep -lE 'move_objects|copy_objects|proc drag|dragby|drag1|xschem callback [^ ]+ 4 |callback \$[a-z_:]+ 4 |key 109|k:m( |$|")|bd:1' tests/headless/test_*.tcl`,
  keep the registered ones, run each on the display arm WITH `--logdir`, and read every `skip:` line as rows
  that did not run. The pattern is a start and no proof: a suite that moves things through a helper of another
  name is not on it. The whole regression is the only complete check; a list only brings its reds forward.

- **A drag given in pixels is another move at every window size** (issue 2352). `test_cadence_drag` dragged a
  gate by 30 pixels after `zoom_full`. The zoom follows the window, so the same pixels were 30,30 sheet units
  at one size (made) and 40,40 at another, where the gate's pins land on other nets and a plain drag is refused:
  green on one display and red in the regression's display lane, with no change between the two. Give a drag
  whose outcome depends on where things land in SHEET units, converted to pixels by the zoom and the snap read
  at run time (`drag_by` in that suite), hold in one row that the distance came out as asked, and hold the other
  side of the rule in a row of its own. To see such a red, set the window's size in a scratch copy of the suite
  (`wm geometry . 1000x700` before the first `update`): other `AUDIT_SCREEN` sizes did not show it, that did.

- **A change of a line of the session log names its suites three ways before the gate** (issues 2358 and 2359;
  three reds, each the item's own and none a fault of xschem, the last two found only by a whole regression).
  (1) The suites that hold the OLD line's text: `/usr/bin/grep -l` for that text over `tests/headless/`, each
  hit run with `--logdir` (two rows of `test_wave_close_tab_asks_2306` held the two lines a Waveforms window's
  close wrote before it became one). (2) The suites that read a child's log only ON A DISPLAY: a list made
  with `--logdir` does not hold them, because with no display their rows skip. For a change beside a Waveforms
  window, `/usr/bin/grep -l 'wviewer::open' tests/headless/test_*.tcl` and every hit on the display arm (rows
  `T2344-V1` and `T2344-V3` of `test_tab_menu_save_names_its_tab_2344` held a tab's line as it was written
  beside such a window). (3) A new call from `src/util.c` into another source file: `test_snprintf_fmt_1608`
  links `util.c` alone against stand-in functions it writes itself (its `stubs.c` text), so its driver does not
  link until the new function has a stand-in there; run it on its arm (no display) after any change that adds
  such a call. The whole regression is the only complete check; the three lists only bring its reds forward.

- **A suite that opens windows on a shared display leaves the home's window places and the X pointer as it
  found them** (the suites of issues 2358 and 2359; row PG25 of `test_calc_pick` was red only with the first
  of them earlier in the same start, in an order of suites typed by hand, and green in that order once the
  suite left nothing). In one start of `run_suites.sh` the suites share ONE test home and ONE
  display. A second xschem that a suite starts writes the places of its windows into the home it was given
  (`store_geom`, into `~/.xschem/geometry`, at a window's close and at the program's end; a sheet never saved
  is kept there as `untitled.sch`, the name every later suite's first window has), and a suite that moves the
  real pointer (`real_keys.py`) leaves it where its last step put it. The next suite's windows then come up
  at other places than in a start of its own, one of them may come up under the pointer, the server's Enter
  event makes that one the window in front (`mouse_follows_focus`), and a row that took the window in front
  for granted is red. The regression's own lists may not have that order, so no gate meets it. A suite's OWN
  xschem writes the places too, with no second xschem at all, when it loads a sheet on a display (`xschem
  load` calls the saver; the suite of issue 2360 did, row `D2360-H1`). The cure is in
  the suite that leaves things: every second xschem gets a HOME OF ITS OWN inside the suite's scratch folder
  (`exec env HOME=<its folder>/home ...`), the suite's own xschem keeps no window places (`proc ::store_geom
  {args} {}` before its first window), and the pointer is put back at the end, after the rows' own `catch`.
  Write nothing rather than put back: a suite that restored or deleted files in its home would do so in a
  person's real home when it is run by hand. To measure: a row that compares, at the suite's end, the home's
  listing (every file: name, size, hash) and `winfo pointerxy .` with those taken at its start (rows `O2358-Y`,
  `H1-2359`, `D2360-H1`, `O2361-H` and `E1` of the suite of issue 2362; the listing is taken of a test home only, a person's own home is never walked);
  and from outside, ONE start of `run_suites.sh` with `XSCHEM_TEST_HOME=<an empty folder of yours>` and a
  small probe in a suite's shape given by its path before and after the suite, which writes the same listing
  and the pointer (the probe twice before the suite, so that what a plain start leaves by itself is known).

- **The display lane of a whole regression is such a start too** (2026-12-22; the suite of issue 2318). The
  lane has ONE test home for all its suites, so the regression's own lists do meet an order in which an earlier
  suite has left a clipboard file and a saved window place for `untitled.sch`. Two rows of a new suite were
  green alone and red in the whole run. One clicked with the X server's own pointer in a separate schematic
  window; the main window came up at the saved place and covered the point, and the main sheet took the click.
  One held that the paste row leaves no clipboard file, and found the earlier suite's. A row that presses the
  real pointer reads what stands under its point first (`winfo containing`) and has the window it means raised
  (`ontop18`, `must18`); a row that cannot help writing a file of the home (a copy writes the clipboard file)
  puts back what stood there, the old bytes where a file stood and no file where none did (`keepclip18`, row
  `D2318-H2`). Before a new suite's first whole run, start it once in a home seeded like a used one: a
  `.xschem/geometry` line for `untitled.sch` and a `.xschem/.clipboard.sch`.
- **A row that walks the whole test home meets the regression's own record** (2026-12-20; the home rows of the
  suites of issues 2358 to 2362). A row that holds "this suite leaves the test home as it found it" by listing
  every file under the home at the suite's start and at its end is right when the suite runs alone and when it
  runs in a start of its own. In a whole regression on two lanes it is one of two writers of that home: the
  display lane keeps its record in a file at the top of the main run's throwaway home (`t1_lane_spawn`) and
  appends to it while the suites of the other lane run. The row then reports a change the suite did not make,
  and only when a case of the lane ends between the row's two listings: green in most runs, red in some. The
  listing leaves that one file out. Before such a row is registered, run its suite once beside a writer that
  appends to that file every few milliseconds (a short suite with no display ends between two lines of a slower
  writer and shows nothing either way), and once beside a writer on another file, which must turn the row red.

- **Two whole regressions on one machine, in two trees** (2026-12-20 and 2026-12-21). A whole regression
  announces a live peer only in its own tree. Two of them in two trees of one machine print nothing about each
  other, each takes far longer, and display rows that read the screen or the keyboard after a fixed wait turn
  red in both; the failing rows pass alone at the same commit. Before starting one, look for a live
  `tests/results.<pid>.log` in the other trees' gate copies and wait; a red met this way is still a red, and
  the whole run is made again at the same commit. Where the other tree's runs follow each other with no gap,
  one lane (`T1_LANES=1`) beside them was green here, in 9761 s. The lanes do not reach the three opening
  cases: `create_save`, `open_close` and `netlisting` run a pool of workers that `test_njobs` sizes from the
  processor count, so for its first minutes a one-lane run loads the machine like any other (a load of 32 on
  20 processors for three minutes on 2026-12-21).

- **A row that reads "no timer is pending" at a suite's end reads the machine's pace as well** (issue 2395).
  Row `HY2` of `test_ase_campaign_gui_1464` lists `after info` as the suite's last act. A window the suite
  closed a few lines earlier had left a call armed a moment before (`after <ms>`, cancelled by nobody): on a
  slow machine the call had run by then, on a fast one it had not, and the same row was green there and red
  here in ten starts of ten, and green again when six more checks stood between the close and the row. What
  the row depends on: every delayed call armed for a window is cancelled when that window is destroyed, by
  every way it can go (its button, Escape, the window manager's close, its session's end, its parent). The
  cure is in the product (a `<Destroy>` script), never a wait before the row. To force the case with no
  fixed wait: make the product arm the call (for a size, `wm geometry` and a `vwait` on a variable that a
  `<Configure>` binding of the test sets when it sees the product's note, behind a bound that names itself),
  destroy the window IN THE SAME TURN (no `update`, no `after` in between: a timer cannot fire while no event
  loop runs), and read `after info` and the note at once. A cancel by the noted id is not enough where the
  note is cleared before the window is destroyed (`ase::ui::close` clears `dlg(<key>,*)` first): have one row
  for that door. Rows `D2395-W1` to `W5` of `test_ase_window_timers_gone_2395` are the model.

## 6. Measuring

- **This machine's memory (as CLAUDE.md held it until 2026-11-28)**: 15.35 GiB RAM + 4 GiB
  swap; concurrent T1s add no measurable peak and no OOM kill is recorded. "~7.8 GB" in
  older briefs and ledgers is a fossil; leave dated records carrying it unedited.
- **The harness's "system is running low on memory" is not a memory report** (as
  CLAUDE.md held it until 2026-12-08): it kills background waiters at ~80% of RAM free.
  Hence T1 runs detached (`setsid`) and is polled in the foreground.
- **A break harness that puts a file back with `cp -p` leaves the break in the binary.** The
  restored file carries its old time, older than the object the break built, so `make`
  compiles nothing and the next break is measured on top of the last one. Copy without
  `-p`, or `touch` the file. And a job started with `setsid ... &` has another pid than the
  `$!` the shell printed (setsid forks): a `kill` of that number stops nothing, and two
  jobs then edit one tree. Find the job's own pid before starting a second (backlog batch
  of 2026-11-28, crew A).

- **A break that puts `0 &&` before a test of two arms leaves the second arm live.**
  `if(0 && A || B)` is `(0 && A) || B`: the guard still works through B and no row goes
  red, which reads as a guard no row holds (issue 2326, the delete's guard: its two rows
  were red once the break was written behind the whole test). And a break harness that
  builds inside `( cd <tree> && make > logs/x.txt )` with a path that is relative to
  ANOTHER folder runs no make at all: the shell fails on the redirect, and the next three
  "builds" were measured on one binary with equal answers. Give the log a whole path and
  print how many compile lines the make wrote.
- **"The nets as before" is a field of its own, and it can be red for the fixture's own
  reason.** A row for a wire that is kept (issue 2326, the wire picked together with its
  block) also asked that the block's pins are on the nets of before, and stayed red after
  the cure for ONE distance: the fixture's block, pins one pitch apart with a wire each,
  loses two pins' nets when it is dragged by two pitches with nothing else drawn or picked
  (an older fault of the move, issue 2352). Measure the same steps WITHOUT the thing under
  test before blaming the cure, and let the row compare with that (the same steps, the
  block picked alone) where the fixture is not clean. And reading the nets in a sweep
  (`xschem instance_nodemap`) after each trial made the sweep's restore by `u` fail on one
  bench of three (the sheet was loaded again for each trial; the cause was not looked
  for): count the `RESTORE` lines before trusting a sweep's time.
- **A tally read while its sweep still writes is a smaller sweep, and it looks whole**
  (issue 2355). A sweep by three doors over three benches was tallied while the third bench
  still ran: the table named all three benches and every door, and its figures were short
  of the whole sweep's by a few trials a door. The tell was in the table itself: doors that
  run the same list of trials had unequal trial counts. Tally a sweep only after its log's
  last line (the probe's `END ok`), and print each file's trial count beside the table.
- **A list of "the suites that use this door" made by a pattern is checked against a suite
  known to use it** (issue 2355). The pattern `move_objects[^];]*stretch` stops at a
  bracket, so it missed every suite whose helper builds the line as
  `xschem move_objects {*}[lrange $args 1 end] stretch`: three suites, one of them with four
  rows that hold the very thing the cure refuses. The list looked whole, and every suite on
  it was green. Search wide first (`move_objects.*stretch`, then drop the lines with the
  other word), and run every suite that holds the word at all.
- **Before a wide cleanup call is replaced by a narrow one, list everything the wide one
  did** (issue 2355). `check_collapsing_objects()` at a move given up took the press's short
  wires and, as a side effect, counted the selection again; the narrow deletion by ids did
  not, and a drag out and back left `lastsel` with the deleted wires in it. The new rows
  did not see it: after a plain click the release counts the selection again by itself, and
  the rows read the selected names, which were right. The suites of the road said it (the
  out-and-back and the click suites). Run the suites of the road before the suite of the
  item is believed, and let a row about a selection read its COUNT on every road it has.
- **A sweep that prepares the sheet before each move cannot see the shape that has no
  preparation** (issue 2355). The sweep of the three doors drew a wire from the pin before
  every move of a net label, to have a wire for the move to take along. So a label that
  stands on a device's pin with NO wire, the commonest way a bench has a label, was never
  moved as it stands, and the papers promised that move made where the code refuses it
  (where the label's name stands elsewhere too). The second reader's sweep moved every
  label as the bench has it and found the difference. Sweep the sheet as it is first; a
  preparation is a second sweep, and the account names which shapes each one held.
- **The order in which a scene's wires are drawn decides which route the END of a move
  keeps; build a fixture in the order of the file the fault was seen on** (issue 2352). The
  suite's block, five pins one pitch apart with a wire and a label each, drawn top to
  bottom, did NOT show the bench's fault: its second drag was refused on the code before
  the cure, because the END of the first drag had carried no label onto a pin. Drawn in the
  order of the bench's file (rows 3, 4, 5, 1, 2) the same block showed it wire for wire.
  And a row that holds "the device is there" for a move may hold a net change with it: rows
  of two older suites held moves as made whose result left a pin on another net (the END's
  last resort; a router's leg over a capacitor's pin). Read the net of every pin
  (`xschem instance_nodemap`) before and after in a row about a move. **A row is never
  kept green by switching the refusal off** (`fluid_enforce_invariants 0`): when its
  scene's route turns out to change the nets, change the scene until the route joins and
  parts nothing and keep the row's subject (row T4 of `test_label_ride_net_1831.tcl`: the
  pin that the link reaches was given the label's own net), or let the row hold the
  refusal. A switched-off check passes a row for the wrong reason, and the scene it hid
  was the only one that reached the check's second answer. And a scene that needs a wire
  of no length ON other copper (a pin with its wire) is drawn with `autotrim_wires` 0
  round the `xschem wire`: with the trim on the wire is not kept, the row's "it was there
  before" reads 0, and the row is red for a reason that is not its subject. **A check that
  says something only where several things hold needs a row for each thing**, in a scene
  where that thing alone decides (rows E5 to E8 of the issue's suite): with any one of the
  three exclusions of `fluid_lost_free_ends()` taken out, or the sentence said after a
  refusal too, the suite was still green, because its said row and its silent row shared
  one scene. And **run a row that goes through two windows on the binary of before its
  cure at every screen size it is run at** (row X1): on a smaller screen the row's first form was
  green on both binaries. It took the new window's name from `xschem get
  current_win_path` after `xschem new_schematic create_window`, and the sheet the editor is
  on follows the pointer, which lay over the first window there: every step "in the second
  window" ran in the first, on a device of the fixture that happened to bear the same
  name. Tell a new window by its canvas (the `.x<n>.drw` that was not there before), and
  let the row hold a value that only the other window can give (where its device ends).
- **A script the binary cannot parse exits 0 with no result.** `./src/xschem --script
  <file>` prints `Tcl_AppInit() error: can not execute <file>` and exits 0 when the script
  does not parse (an unbalanced brace inside a `switch` of mutations; stage G of the
  left-1915 batch). A break harness whose verdict line only counts red rows read twenty
  such runs as twenty guards no row holds. Print `NORESULT` when the log has no `RESULT:`
  line, and run `info complete` over a harness script before the first run.
- **A break that takes out a validation can stall the engine instead of reddening a
  row.** With the check of `wviewer::zoom_to` taken out, a window with an end that is no
  number was written to a graph's rect and the redraw did not come back; the suite's
  watchdog cannot fire in a busy C loop, so the outcome was the outer `timeout`. Refuse
  such a case in a band whose write to the canvas is a recorder (row `FD8` of
  `test_wave_fit_zoom_undo_1922`) and keep in the display band only the cases the engine
  survives (row `FL6`).
- **`string is double` is not "a number the engine can take"** (issue 1922, the close
  pass). Tcl 8.6 answers 1 for `inf`, `Infinity`, `NaN`, `1e400` (it overflows to
  infinity), `0x10`, `0b1`, `0o7`, `010` (octal 8, where the engine's `atof` reads 10) and
  for a number with blanks around it. A check that looked for the letters `inf` and `nan`
  after it let `1e400` through, and the engine's redraw never came back. A row about "an
  end that is no number" hands the door the value that overflows as well as the words
  (row `FP8` holds the list; its teeth leg shows what `string is double` says).
- **A recorder in the place of a write bracket cannot see what the script inside it would
  have written** (same pass). Row `FD10` replaces `wviewer::with_edit` and reads the
  caller's variable; with the `setprop` taken out of the bracket's script it stays green.
  The guard inside the bracket is held by the row on the real viewer (`FU30`: the strips
  show what they showed before the box). Say in the receipt which of the two rows holds
  which line.
- **A door that can stall the engine is tried on the real window with the write replaced,
  not left out of the display band** (same pass). Rows `FX1` and `FX2` type `inf` and
  `1e400` into the real Axes dialog and `wviewer::apply_range` while
  `wviewer::set_graphs` and `wviewer::regenerate` are recorders: on the build before the
  cure they are red in seconds, where the door itself was an outer `timeout`.
- **A wrapper that hands the binary a script path it cannot read reports `rc=0`** (same
  pass; the sibling of the unparsable script above). `c_run.sh` was given a bare file name
  after a `cd` into the clone: `couldn't read file`, exit 0, and a verdict line with zero
  probe lines. Give a probe wrapper absolute paths and make its verdict line count
  something the probe must print.

- **Which data a trace shows is three measurements, and the engine's fit is over the X
  window on screen.** A value read in the database the trace names says what it is pinned
  to; the rect's `node` token says what the engine was told; the engine's own Y fit says
  what it draws. The fit covers the visible X window only, so after a zoom two runs that
  differ in amplitude can fit to the same number: pick the window so the expected values
  differ (rows RK3 and RL4, issues 1765 and 1766).

- **The engine's full X fit is the union over the strips that share X.** `xschem setprop
  rect 2 <n> fullxzoom` fits the whole shared-X group (`graph_fullxzoom`), every database
  behind any of its strips. So a row cannot expect one strip fitted to its own, shorter
  sweep beside strips zoomed elsewhere, and a test of "does this window overlap what X fits
  to" on one strip reads the group's union. A repair built on that test did nothing and
  was taken out (issue 1780, B5).

- The linked binary's md5 is not a restore proof (`src/scheduler.c` embeds `__DATE__` and
  `__TIME__`); an object such as `save.o` is reproducible and is the witness.
- `valgrind env -u DISPLAY ./src/xschem` traces `env`; put `env` first.
- `/proc/<pid>/environ` is the exec-time environment, and `pgrep -f` matches the launching
  subshell. Use `pgrep -x <comm>`, and corroborate a display claim with `/usr/bin/grep -l
  'map=1' /tmp/Xschem.log.*`. The race-free probe is one `xev -root -event substructure`
  on a private Xvfb (redirect `TMPDIR`).
- A suite killed from outside prints `FATAL: signal 15` and is scored a death: recognise
  that before diagnosing a hang.
- **A suite that asks every proc of a source file about every line of it grows with the
  square of the file.** `tests/headless/test_wave_add_graph_undo.tcl` derived a call
  graph that way. Measured 2026-11-27, after `src/wave_viewer.tcl` had grown with issue
  1780: 167 s without a display, 140 s of it in that one loop, against the default limit
  of 200 s in `run_suites.sh` (`SUITE_TIMEOUT`). It now asks each line only about the
  names the line holds as a word, and the same graph comes out (compared as sets, the
  old derivation against the new). When a row derives its population from the product's
  text, work out how its time grows with the file before the suite is registered.
- **A suite at 99 % CPU is slow, not stalled.** Before stopping a suite that runs long,
  look at its CPU, then time it once with a long limit (`SUITE_TIMEOUT=600`) and find
  where the time goes. A `TIMEOUT` verdict from the default limit says only that the
  limit was reached.
- **From the backlog batch of 2026-11-28** (`doc/claude/backlog_1128_batch/`):
  - A suite that flips `tabbed_interface` must also call `setup_tabbed_interface`, as the View
    menu does, or the main window keeps the other mode's close script.
  - The wire count of a sheet as loaded is not the count of `N` lines in its file: a load
    splits wires at connections.
  - A scripted `$menu invoke` runs no `-postcommand`: a row about what a menu entry does for
    the user posts the menu first.
  - `xschem log <file>`, the call, then `xschem log` reads a `dbg` line in the same process,
    for a row about a message.
  - A row that destroys a toplevel from Tcl leaves a context nothing can close (issue 1783)
    and goes last in its suite.
  - **`cp -p` of a saved source keeps its old time, so `make` rebuilds nothing** and the break
    (or the restore) runs on the binary from before. Two crews and the driver each lost a run
    to it. `touch` the file after putting it back and look for its name in the make log.
  - A reviewer's proposed cure is a hypothesis: `xctx->pop_undo(0, 0)` for an aborted kissing
    move agreed with the disk engine on a display and crashed without one (issue 1785, item
    4). Run a cure on both arms before it goes in.
- **From the second pass of that batch (the user's rulings on issue 1720, 2026-11-28):**
  - **A key rule needs two doors.** A key the canvas binds itself (`bind .drw <Key-i> {...;
    break}`, many in the Cadence-style profile) never reaches `callback()`. A row that sends
    the key with `xschem callback <canvas> 2 ...` holds the engine's door only; hold the other
    with `event generate` on a canvas-level binding of the row's own (row `Y6` of
    `test_close_other_window_1720`).
  - **A row about which window a key or click acts on says where the real pointer is.** The
    engine asks Tk for the widget under the pointer; park it with `event generate . <Motion>
    -warp 1` over no canvas, or warp it into the canvas the row means, and assert `winfo
    containing` in a fixture leg (rows `Y.f`, `Y8.f`).
  - **Looking at a tab puts it in front.** A fixture helper that switches to a tab to read or
    reset something leaves THAT tab in front; a row about "the tab in front" visits the tab
    it means last and prints which one was in front before the action.
  - **When a ruling changes a rule, grep the other suites for rows that hold the old one.**
    `KM14` and `KM21` of `test_wave_viewer` held "the pointer decides" as a fence around the
    waveform viewer's own rule; they went red only in the neighbour run, and `KM21` was right:
    it described a case the first cut broke (the next click lost). A red fence row is a
    reviewer; read what it protects before changing it.
  - **A review of the repairs found the defects a suite of the builder's own cannot**: four
    blockers in work whose 99 checks were green (a `~` another window relied on, two unasked
    drops in Quit, a hidden tab closed). Each came from a second context or a second answer
    the builder's rows never set up: two windows on one cell, Yes with a save that fails, a
    visit that does not draw. Ask for those three shapes when a close or quit path changes.
  - **`[winfo toplevel .drw].x1` is `..x1`**, a path that never exists, so `winfo exists` of
    it is 0 whatever happened (row `B4`'s first form). Take the toplevel of the window the
    row made (`set top [winfo toplevel $k]`) while it exists.
  - **Two generated `<ButtonPress-1>` at one place are a double click** unless each carries
    its own `-time`; the double click opens a dialog and the probe stalls.
  - **A backslash before a newline inside a non-raw Python string is eaten**, so a Tcl
    continuation line written through a patch script arrives joined. Harmless to Tcl, but a
    later exact-text replace of that line then misses; match by its first words.
  - **A probe runner that changes directory before it opens its log writes the log into
    that directory** (issue 1923: a relative log name put two logs into the untouched base
    build and one into the clone's root; they were moved out). Resolve every path of a
    runner before its `cd`, and never edit a shell script while a run of it is under way:
    `sh` reads the file as it goes and ran half a line of the new text.
  - **A suite run on the unchanged build can sit in a modal box the change is not about**
    (issue 1923: on the build before issue 1916 `xschem netlist -noalert` still raised a
    box for a netlist directory that cannot be made, and the red-first run on the display
    arm waited there). Replace `alert_` and `tk_messageBox` by counters for the whole
    suite and hold the count in a row.
  - **A probe that sources `scratch.tcl` of the base build's tree makes its scratch folder
    in that tree, and sweeps it** (the repairs of issue 1915: a probe harness given the
    base tree's `tests/headless` as its helper directory wrote its fixture under the base
    build's `tests/headless/.scratch`; `test_scratch` roots at the tree of the
    `scratch.tcl` it was sourced from and sweeps that tree's corpses first). Take the
    binary from the base build (`cd` there, its `gated_xschem.sh`) and every helper and
    script by absolute path from the clone.
  - **A row whose defect is a stall cannot be shown red by the suite on the tree before**:
    the run ends at that row by `timeout` and every later row is unseen. Hold the door
    with recorders in place of the calls that reach the engine (band FX of
    `test_wave_fit_zoom_undo_1922`), and put a row that must go through the engine last
    (its FX8); the red is the probe's `rc=124`. `run_suites.sh` prints no row of a suite
    it ends with `TIMEOUT`: take that red log through `gated_xschem.sh ... --script
    <suite>.tcl` under `timeout`, which keeps the `ok:` and `FAIL:` lines before the stall.

- **A move started with a KEY follows the pointer with no button held.** Rows that gave an
  `m` or `c` move a motion with the button mask (`xschem callback .drw 6 x y 0 0 0 256`) ended
  the move instead of following it, read red for that reason, and left a state in which the
  NEXT group's plain click on a read-only sheet raised the box `Read-only view` (a row that
  asserts "nothing is asked" then fails far from its cause). Give a key-started move
  `... 0 0 0 0`, and read the placement or move bit of `xschem get ui_state` in a row of its
  own before the row that needs it (rows U0, U9 of `test_click_leaves_nothing_1976.tcl`).
- **The screen grab can be driven on a display, by warping the pointer.** `grabscreen()` reads
  the REAL pointer (`XQueryPointer`) at the press, the motion and the release, so events given
  through `xschem callback` alone grab nothing. `event generate .drw <Motion> -warp 1 -x .. -y ..`
  before the press and before the release moves it (proc `take`, kind `grab`, of
  `test_given_up_leaves_no_step_1977.tcl`). Display arm only.
- **A second xschem, to see what a START does** (the recovery offer is made only by a start
  line with a display, no `--pipe`, no `--command`): `exec timeout <n> [info nameofexecutable]
  --nolog --rcfile <rc with the fixture's libraries> --script <probe> <sheet>`; the probe
  polls with `after` until `::backup_offer_launch_done` exists, answers the box `Cancel`, writes
  what it saw to a file and exits (proc `second_start`, rows B5 and B7 of the same suite: B7 is
  the control that the box IS seen when there is a file to ask about).
- **A second xschem that LIVES through several turns is a child on a pipe, without `-q`**
  (issue 2300: two sessions that edit one sheet in turns). `set ch [open "|timeout <n> [info
  nameofexecutable] --nogui --pipe --nolog --rcfile <rc> 2> <file>" r+]`, a line of Tcl per
  turn, and after it `puts "DONE"; flush stdout` in the child and a counted `gets` loop for
  that word here. With `-q` the child ends at once (it has no script to run and nothing to
  wait for), and the first `flush` raises `broken pipe`. A child started anew for every turn
  reads the sheet from the disk each time and is another session every time: it does not show
  what two living sessions do to each other's files.
- **A row about "the file another session wrote" writes it IN PLACE and gives it another
  size or another time** (the same issue). The product knows its own autosave file by
  device, inode, size and time of writing, and looks at the BYTES only when that note
  differs: bytes of the same length written into the same file with the time below the second
  kept too are that file to it. Rows `U2300-T1` (another size), `T3` (the same length, three
  seconds later) and `T15` (the same length, the time put back to the same second) of
  `test_autosave_file_not_this_windows_2300` are the shapes; `T11` to `T14` are the other side
  (this window's own bytes with another time or another inode: not kept).
- **What a session in the user's form prints on its terminal is read in a terminal.** An
  xschem that is not in the foreground of its terminal lets go of it at the start (`main()`,
  `cli_opt_detach`: the standard error then leads nowhere), and every launcher that sends
  the output to a file is that case: the record is empty whatever the product prints. Start
  the session in a pseudo-terminal, in its foreground, with a keyboard that stays open:
  `sleep <n> | script -q -e -c "exec timeout --foreground <n> tests/headless/gated_xschem.sh"
  <record>` (plain `timeout` puts the command in a group of its own, which is the
  background; an end of input on that terminal ends an xschem that reads it). A child
  started with `--pipe` keeps its standard error and needs none of this (row `U2300-S23`).
- **A row that takes away every kept name of ONE time stands on that time.** The name of a
  kept copy of an autosave file is made of the file's own time (`backup_keep_aside()`), so
  rows that fill those names to reach the cause "every kept name taken" (`U2300-S8`,
  `S2291-A22b`) lose their cause the moment the product gives the file another time: the copy
  is made, the rows go red, and the sentences they pin are untrue. A change that moves a
  file's time is read against every row and sentence that names the file by its time before
  it is built (issue 2300: that cause keeps the file's time for this reason). And a row that
  matches the words of a way up or of a door accepts `window` or `tab`: the short forms say
  `tab` where the window shows tabs (issue 2102), which only the display arm does.
- **A row whose red is a load that fails records `alert_`, or the display arm waits on it.**
  With no display `alert_` returns at once; on a display it puts up a window and, unless its
  caller asks otherwise, waits for it to close. A row seen red on the copy as it stands meets
  that alert there (it was not let through to see which): replace `::alert_` for the group
  by a proc that appends to the list of boxes, and put the product's own back at the group's
  end (group "S, Yes at the question about a file that cannot be read" of suite 2300).
- **"Read from the code, not driven" is still a claim, and it was wrong.** A gap of item U's
  second pass said a screen grab asked for with a thing in hand "behaves as before": the gate
  that gives the thing up ran AFTER the grab's store and dropped the picture's selection, and
  the new note made that teardown declare nothing, so the picture was on the sheet and in no
  file. The reader drove it in four minutes. Where a door can be driven (this one can, on a
  display, with the pointer warped), drive it before writing what it does; where it cannot,
  write "not known", not what the code seems to say.
- **A reader's own list of what it did not drive is the next brief** (2026-12-14, the replay door's second
  part). The closing read handed back "holds" with a list of roads it had not driven. Sent back to the same
  reader as an addendum, that list found the one fault that mattered (a Waveform Viewer window beside the one
  tab: no line written), which three passes and two reads had not met. A list of roads not driven is never
  filed as a limit before someone has driven the ones a user meets daily.
- **A copy of `src/` kept as "the code before" needs the tree's other folders beside it.**
  The binary finds its libraries from where it stands. A suite whose fixture names its own
  libraries ran true on a bare copy; `test_cadence_drag`, which loads a sheet of the tree, read
  seven rows red on the copy and two with the tree's top folders linked beside the copied
  `src/` (the same two as on the changed build). A red that only the copy shows is the copy's
  until that is ruled out (eighth round of the batch of issue 1915, item U).

- **A share directory that holds the code before a change must hold EVERY Tcl file the
  change touches.** The cheap red (the binary of the clone with `XSCHEM_SHAREDIR` set to
  a folder of links to `src/` and the files of `HEAD` in place of the changed ones, fourth
  round of the batch of issue 1915) showed a leg green on "the old code" that was red on
  it: the folder had been made before `src/ase_window.tcl` was touched, so that file was
  still a link to the changed one. Make the folder from `git diff --name-only` at the
  time of the red, not at the start.
- **Two saves "in one second" are made by setting the file's time back, never by racing the
  clock.** The box `Has been changed since opening.` compares the file's time in whole
  seconds, and issue 2096's question comes only where that box does not. A row that needs
  "both saves fell in one second" would pass or fail by the machine's pace: on a loaded
  machine the second ticks over between the two saves and the other box comes. Give the
  file the time it had before the other tab's save (`file mtime $f $t0`), which is what one
  second leaves; and give the fixture's files an old time first, so that "a while apart" is
  as sure (`same_second` and `reset` in
  `tests/headless/test_save_asks_after_another_tabs_save_2096.tcl`).
- **A source put back with its old time is not compiled again.** A check that switches one
  line off, builds, runs a suite and restores the file with `cp -p` (or from a copy that
  keeps its time) leaves the object file of the switched-off build NEWER than the restored
  source: `make` builds nothing, the next round runs with the last round's line still off,
  and after the last restore the tree's own binary is the mutated one (item A of the
  eleventh round: two of six rounds listed a neighbour's red rows, and the "restored" build
  would have gone to the gate one line short). `touch` every restored source before `make`,
  read the build log for the file's compile line, and run the suite once more on the
  restored build.
- **A probe run through `run_suites.sh` leaves nothing but its verdict line** (the join J_RUN
  of the eleventh round): the launcher prints a passing run's verdict and, of a red one, its
  `FAIL:` lines. A probe that measures writes what it reads to a file of its own.
- **A key sent to the sheet while the Waveforms window is the current one is the viewer's**
  (`viewer_takes_foreign_key()`, src/callback.c; the same join): after a run that plotted,
  `xschem callback $cv 2 ...` with the run key started nothing, and the probe went on as if
  its run were held. `xschem new_schematic switch $cv` before the key, as the suites of
  issues 2122 to 2125 do before every press.
- **`XSCHEM=<the binary before> tests/headless/run_suites.sh <suite>` from the changed copy runs
  the new suite on the old C code** without writing in the old tree: red first for a C change
  (issue 2162). It does not serve for a Tcl change: the binary reads its own `src`.
- **A probe that takes `exit` away must end the process on every path** (issue 2162, my own
  slip): a probe that renamed `exit` to run the head of a suite raised before its last line,
  and xschem stood with `--pipe -q --script` until the launcher's `timeout`, twice (the
  second run was already queued on the same shell line). Wrap the probe's body in `catch`
  and call the real exit after it; queue a second run only behind a check of the first.
- **The binary of the stage before yours, when the copy has no commit of it** (part 2 of an
  item whose part 1 stands uncommitted): copy `src/xschem` BEFORE the first build into a
  folder of links to every other file of `src/`, put a link `xschem_library` BESIDE that
  folder (the binary takes its libraries from the folder above its own: without the link no
  symbol is found, every device is a placeholder with another box, and rows fail for that
  reason alone), and give `XSCHEM=` that copy. The rows of the second part are then seen red
  on the first part's code, not only on the code before the round.

- **A row's evidence goes into the row's value, not into a line the suite prints beside it**
  (issue 2257, the repair pass). `run_suites.sh` hands on a suite's `FAIL:` and `skip:` lines
  and its verdict; a `puts "say: ..."` of the suite is not shown. A row that compared two
  decks byte for byte was red with nothing to read; with the first lines that differ put
  into the compared list (expected: empty) the next run named the cause in its `FAIL:` line.
- **Two xschems of one suite work on two copies of the bench.** The fresh xschem of a replay
  row makes its own copy of the fixture's bench in a scratch folder of its own, and a
  netlist names its sheet in a comment (`** sch_path: <file>`): a deck written by the replay
  is not byte for byte the session's deck there. Compare line for line with that one
  comment left out, and say so in the row; the byte-for-byte figure is measured where one
  workarea is used twice (the rehearsal in the user's form: `md5sum` of the deck before and
  after the replay).
- **A suite that gives the replay door by hand while an ASE-L session of its own reads as
  changed waits at the door's box** (issue 2257, the repair pass: the door's one question
  of issue 2240 counts such sessions too). The menu's entry, the palette and the door's
  command typed in the Command window ask (`replay_door_by_hand`); a script's own call of
  `replay_action_log` or `replay_action_log_run` does not. Row S8 of `test_replay_says_refused_run_lines_2195` stood at the box until the
  launcher's bound and was scored `TIMEOUT`, with no `FAIL:` line to read. Where a row
  gives the door by hand, answer the question by a stand-in for `ask_save` around the one
  call, count how often it was asked, and compare the count with what
  `ase::ui::close_ask_pending` and `replay_unsaved_windows` say is due.
- **A state view made for one row stays in the fixture's library for every row after it**
  (issue 2257, the repair pass). A view `ngspice_state66` made for a display row stood in
  the way of a later row that saves a session onto that name with the session log on:
  the save met the overwrite question, the kept state's line was not written, and two
  rows of ANOTHER arm went red while the arm of the new row stayed green. Give a view a
  name no other row of the suite uses (grep the suite for the name first), and run a
  suite on all its arms after adding a row to one of them.
- **A row that is green on the code before the change claims nothing: put the "before" into
  the row** (issue 2257, the second repair pass). Four rows asserted only that a run line
  was the comment AFTER a change; on the code before, every run of that session was the
  comment, so they were green there. Each now reads the line BEFORE the change in the same
  row and wants it live first: the pair is red on the old code. The same for a count
  compared with a count: `asked == due` passes at 0 == 0; hold `due > 0` beside it.
- **`ase::launch_for_current` raises a session that is already on the design** and makes
  none (issue 2257, the second repair pass). A replay row with TWO sessions of one bench
  cannot open the second one first: the log's own launch line then makes no launched
  session, and the row measures one session where it says two. Let a LINE of the log open
  the second session (`ase::open_state <lib> <cell> <view>`), after the launch's line.
- **A replay row in a second xschem that depends on a file's time must set that time**
  (issue 2257, part 2). The save's line names the results file by its time; the suite's own
  later runs write the same bytes into that file again, so by the time the second xschem
  starts the time is another one and the line (rightly) saves nothing. The second xschem
  gives the file the time the line names before each step, and one step gives it another
  on purpose.
- **A replay row whose second xschem calls a NEW proc reads nothing on the unrepaired
  tree, and that red is for the wrong reason** (issue 2257, the second repair pass). The
  child of the T2 rows read the option values through the proc the repair adds; on the
  product before it the child raised at that call and wrote no answer at all, so every
  replay row said `NO-ANSWER` where the thing to see was `starts 1` and files changed.
  Catch such a call in the child (`if {[catch {newproc} v]} { set v "RAISED:$v" }`) and
  take the red run again: the row must fail on what the replay DID.
- **A row turned from "the replay runs" to "the replay starts nothing" must lose its wait
  for the run** (issue 2257, the third repair pass). The rows waited for a run under way
  or for a deck with a bound of 30 s (`t_until {t_running} 30000`); turned to expect no
  run and left as they were, each would have waited its whole bound and passed. Replace
  the wait by a short settle and READ the thing (`t_running`, decks handed, the sentence
  in the Command window), so that the row is red when a run does start.
- **A suite deleted with the machinery it fenced takes rows of lasting behaviour with it**
  (the same pass). Of the 37 rows of the suite of the session's note, four held something
  the pass keeps (a line given no session, a pick that writes no line, the editor's window
  given back, the door's one question). List a deleted suite's rows one by one against
  "is what it holds still built?" and carry those into a suite that stays, under their
  names.
- **A spy on `xschem log_action` sees a menu pick's line twice where the session log is
  off** (the same pass). A door that writes its own live line is followed by the wrapper
  of the menu's pick, which asks the LOG whether a line was written (`log_action
  -emitted`); with the log off the answer is no, and the wrapper hands the entry's own
  command over too. A row turned from "the door writes a comment and tells the wrapper"
  to "the door writes its live line" was green with the log on and red on the display
  arm without it. Say the arm in the row's expected value, and run a turned row on every
  arm before the end runs.
- **A spy that picks lines by the door's name is blind to a line written under a new
  name** (issue 2257, the last pass). The run of a session named `(unsaved)` went from
  `ase::ui::do_run <session>` to `ase::ui::unsaved_session_did do_run <session>`; the
  spy of issue 2194's suite kept lines that match `ase::ui::do_*`, and its row read
  "nothing was written" where the product had written the line. When a row turns red
  with an EMPTY got, read the row's own filter before the product.
- **A row that compares two answers of the product with each other cannot fail on a
  product that is wrong both times the same way** (the same pass, row X1R9: a replay that
  stopped at one unknown line in both cases passed it). Spell the expected value out.
- **A menu pick made by a child's own script is script text, and the questions asked of a
  hand alone are not asked** (issue 2293, rows `S3`, `S4`: `Save an empty sheet?` did not
  come, also from an `after idle` step, because `info script` is still the child's file).
  Wrap the pick in the mark the Command window sets for a typed line (`typed_mark_on`,
  `typed_mark_off`), or type the command in the Command window's line.
- **`info frame`'s `proc` key names the proc whose call frame is current, not the proc that
  holds the command**: a timer's script run inside a proc's `vwait` carries that proc's name
  (issue 2294: the test for "the Execute TCL dialog's own evaluation" took a timer's call
  for it; row `S11` of the 2240 suite caught it). Test the frame's `cmd` as well, and stop
  the walk at the first `vwait` or `tkwait`.
- **The editor's `simulate` stands at a box where the simulator's command needs a terminal
  that is not installed**, and a child whose boxes are stood in for returns before the
  start: the row then reads "0 starts" for the wrong reason (issue 2298). Give the child a
  command with no terminal (`set sim(spice,$def,cmd) {true}`) and stand in `execute`.
- **A mark that "holds while this is still the file being read" does not hold inside a
  file that the marked door reads** (issue 2294: the palette's mark is gone inside the
  replayed log). What a door must know there is noted by the door for the length of its run.
- **A fault that only valgrind names can still have a picture: ask what the stale data
  DRAWS** (issue 2331). A table of wires by their number, left stale by a drop, read two
  bytes past a block and no plain run ended for it; the same table also counts the
  connection dots, so a junction lost its dot and a plain corner got one, and the SVG export
  draws them from the same counts on both arms (`<circle class="l1"`). The row compares
  the dots with those of the same sheet without the fault's cause, and one row counts the
  dots of that sheet, so the comparison is not of two empty lists. Two more things from the
  same hunt. A probe of a redraw fault puts the VIEW on the place: at a full view the cell of
  an object that lies outside the drawing is never walked, and the run is clean for the wrong
  reason. And a fixture for "the table was built too early" needs what builds it: a device
  whose symbol has a SHOWN text that names a pin's net (`@#0:net_name` of the library's
  `lab_show.sym`, `@#0:resolved_net` of a block of the examples). The library's resistor does
  not: its net-name texts are `hide=instance`, a hidden text is not measured, and a sheet of
  wires and resistors is right on the code before too (found by a probe that placed each
  symbol of the reader's sheet alone; the first guess, from a grep, was the resistor). A
  scratch copy of a sheet whose symbols are named by a folder (`xschem_lib/nm.sym`) comes
  up with every symbol missing unless that folder's parent is on the library path, and then
  measures nothing of them: print one instance's `cell::type` before a clean run is believed.
  A place read from an SVG is turned back into the sheet's units (`cx * zoom - xorigin`):
  two full zooms of one sheet differ when a text's width moves with a net's name.

- **Asking another program for its facts (issue 2332: `ngspice --features`).** What held:
  - *Measure how it is asked before a line is written, on every executable the tree supports,
    with no display and with one.* The comment over `sim_probe_deck` records what an
    interactive ngspice does with no display (a core file) and at the end of its input (it
    spins); behind `-b` and with the null device as the standard input the executable without
    the switch names the word it does not know and ends with status 1, having printed nothing
    on its standard output.
  - *The answer is the standard output alone.* `exec` and a command pipeline fold the standard
    error into the result unless it is redirected, and `exec` drops the last newline, which is
    the one sign that an answer is whole: read a pipeline, keep the newline, send the standard
    error to the null device.
  - *A reader that reads everything can be made to hold everything.* A stand-in that prints
    without end fills the memory in the seconds before the deadline: read in pieces against a
    bound and leave.
  - *One more start moves every row that counts starts or seconds.* Rows J11 and J12 of
    `test_ase_simcaps_0948` count the starts of a stand-in, J6 the wait, J14 the seconds a
    sentence names: the new question had to wait inside the same budget and be counted from
    its own start. Grep the suites for the stand-ins' counters before the first run.
  - *A stand-in's notes do not go into the folder under test.* The row "no file is written in
    the folder" is only true when the stand-in writes its start count, its words and its
    folder beside itself.
  - *A row over "the form's defaults" names the start-up state itself.* What a field shows
    depends on whether a run reads a start-up file, and the HOME of a run by hand has one:
    hand the start-up answer to the proc (`skip 1`) instead of leaving it to the HOME.
  - *A pure reader is red on the code before only because it is not there.* Rows over the
    grammar passed with the adapter's hook taken away; they were seen red on the unchanged
    file. Say which rows are of which kind, and which are controls that are green on both.
  - *A suite finds its real program itself, not through the code under test.* The first cut
    looked for "an ngspice that has the switch" with `ase::sim_features_at`; on the unchanged
    code that search found none and the rows about the real executable printed `skip:`, where
    they should have been red. The suite now starts each candidate itself
    (`exe_states_format`), so a reader that stops believing a real executable fails those rows.
  - *A row about another suite's stand-in may need the new door stood in too.* The fixture of
    `test_ase_simwin_variant_1471` replaces the `capabilities` hook to say what Detect found;
    the new question went round it to the stand-in program, and two rows changed for a reason
    that was not theirs.
  - *A stand-in that fails is not enough: have one that fails ONCE.* The first cut kept "did
    not answer in time" for the session, and every stand-in either answered or never did, so
    no row saw a program that was slow at its first start and well afterwards. What a store
    keeps must be asked of a stand-in that changes its mind (`sw_once`, `d_slow`).
  - *A figure a run uses is asked as a run is started.* The switch reads no start-up file; a
    run reads the installation's and the user's. A stand-in installation is one wrapper that
    sets the start-up folder and one two-line file (`e_site`): without it "the figures are the
    same before and after" was true only of the files on this machine.
  - *Bound a row by what was started and what is no more, not by milliseconds.* The deadline
    rows read the stand-in's start note and whether its process still exists (`pid_gone`);
    a wall-clock bound is a verdict on the machine's pace.
  - *Count two kinds of start apart.* A sum cannot tell "one question and one deck" from "two
    decks": the stand-in notes the question under its own mark (`a_note_question` in
    `test_ase_simcaps_0948`), or the row reads the two counters separately.
  - *A sentence that names a cure is a claim about the code: give the cure a row on its road.*
    "Open this form again" was written for a reason the store kept for the session, and
    "install `timeout`" for a lookup that two places remember as "none" (`cap_timeout_prefix`
    and Tcl's own `auto_execs`). A row that hands the wording proc a token pins the words
    only; the row on the road takes the reason away and asks again (rows R10 to R12, S2 and
    U8 of `test_ase_features_switch_2332`).

- **A row about one option's line in a deck (issue 2333: the transient's accuracy).** What
  held, each found by a row that was red for a reason that was not the code's:
  - *Count the line, not the word.* "The deck does not name the option" matched the fixture
    netlist's own title and would match the scratch folder's name in a path. The rows count
    lines of the option's own shape (`acc_lines` in `test_ase_accuracy_preset_2333`) and the
    fixture's title holds none of the words under test.
  - *"An older state is untouched" is not "load, serialize, compare with the file".* For many
    states of the corpus the serialized text of a loaded state is not the file's bytes, with no
    change of mine in the tree. What a row can hold on every run is narrower: a save gains no
    key of the new field and reading starts no program. The byte comparison is a measurement
    with the commit before as the other side: one probe run on both share folders
    (`XSCHEM_SHAREDIR`), the two outputs compared with `cmp`.
  - *A deck over a corpus state needs the paths its includes name.* Most decks raised on a
    model path variable that was not set; a probe that renders decks of the corpus sets those
    variables to dummy paths first, and reports how many decks it rendered.
  - *"The option does nothing here" is measured on the other program, in the suite.* The
    reason for refusing (a simulator without the option takes the line in silence and gives
    the result of a run without it) is a claim about the stock simulator: one row runs it with
    and without the line and compares the time points (row N11), so the claim has an
    instrument.
  - *What a line leaves behind is tested with a second analysis after it.* Every row with one
    transient was green while the option was put back to the default, also beside a line of
    the schematic that says another word. The defect showed only with two transients in one
    run, the second left alone (rows D10 and P7: on the real executable one note where two
    were due). A line that sets something for one analysis gets a row with a neighbour behind
    it that sets nothing.
  - *A field at its default that writes nothing needs the executable's default, not the
    declared one.* Rows with a stand-in that states another default (S4, D7, D8, U14, U15)
    are what tell "the default is not stored" from "the word `moderate` is not stored".
  - *"Asked once" needs an answer that is NOT kept.* Every row that counted starts of the
    executable used a stand-in whose answer is believed, and a believed answer is kept by the
    file's path, date and size: a form that asked at every read was green on all of them. The
    row that tells the two apart uses a stand-in whose answer is not kept (it answers nothing
    readable) and counts its starts over the opening and over everything after it (row U26).
  - *A refusal at one door says nothing about the writer.* Each door was tested through the
    door; the place that writes the line had no check of its own and no row. One row calls the
    writer past every door (N12) and one takes the deck's own check away and sees the writer's
    raise be the refusal (N13). A check that another check on the same road makes true every
    time has no row that can be red: take it out rather than keep it for show.
  - *"Not offered" has more reasons than the stand-in without the switch.* No simulator found,
    the editor chosen, no program to bound the question, an answer late this time: each is its
    own state of the machine and each got its own row (N16, N18, N19, N20), with the run folder
    listed before and after where "nothing was written" is the claim.
  - *A proc that words the LAST refusal is read right after the refusal it is about.* A row
    added between the refusal and the reading made a second refusal, and the older row read
    that one's sentence (N3).
  - *A row over a window asks `winfo exists` first.* A row that calls a widget of a form that
    the code under test did not leave open raises, and the raise takes the rest of the section
    with it as one red line; the row should fail by itself (U17, U23, U28).
  - *A campaign's refusals need a campaign on the bench.* `ase::campaign_refusals` is silent
    for a bench with no enabled sweep, so a row that expected a sentence got an empty list on
    both sides of the change (N1d).
  - *A value of another program is compared as text.* A level is digits (`^[0-9]+$`, leading
    noughts off); `expr` on `08` raises, and on a long run of digits it makes a float. The
    rows give it `08`, `00`, a sign, a fraction, letters and three hundred nines (row C3b of
    `test_ase_features_switch_2332`).
  - *"Is not read" is counted.* That a deck's text is not read on one road is held by an
    execution trace on the proc that reads it: no call on that road, and a call on the other
    road in the same row, so the count cannot be nought for a reason of the row's own (D16).
  - *A row over the real program compares two runs of the same build with each other, never
    with a figure*, and first shows that the two things it will call equal can differ: the
    netlist's word acts on a transient left alone, the form's word acted on the first one, and
    only then "the transient behind it is, byte for byte, that of the bench with no word"
    (P8 to P10).
- **A cure that changes what a door's click does: find the rows that hold the old form by
  the door's EVENTS, not by the words that describe it** (issue 2357, 2026-12-19). The
  rows were looked for by the sentences of the form ("nothing selected", "without its
  wires"); row `RD2245-M13` of `test_log_ends_as_session_2241.tcl` holds it as `key 109 4 ;
  key 97 4` under other words and went red only in the run. Grep the suites for the
  door's key event and its typed line, read every hit, and run each on the arm where its
  rows run (that suite's M rows run only with `--logdir`).
  - *A count read in the middle of a gesture is compared with the same count before the
    gesture, never with the figure of the row's own shapes*: `xschem get wires` after the
    click read 8 where the block has 5, because the bench under the block has wires of its
    own. The rows assert "no wire added".
  - *A line that takes a state down is held only by a row whose NEXT event would meet that
    state*: the early return of the waiting move's click takes `MENUSTART` down, and with
    that line out every row stayed green, because each row's put-down was a plain click
    and its plain release takes the wait down anyway. Row `D2357-W1` holds Shift at the
    put-down too and then clicks once more. For every line that clears a bit, name the
    later event that would read the bit, and drive it.
  - *Where a pick is driven with a modifier for a move, drive the same pick for a copy*:
    the waiting copy had the same fault in its own arm (rows `D2357-W4`, `D2357-L7`), and
    for a copy a click with Ctrl picks where for a move it does not.
  - *"Nothing was said" is asserted by the kind of line, never by the count of the Command
    window's lines*: a line typed there is itself told to the window, so a row that counted
    every line read 1 at a move that said nothing (row `D2360-Q1` first counted them). The
    rows count the lines of the sentence's own form (`move made, and *`, `move refused*`).
  - *A row that compares two readings with each other holds neither*: row `D2360-S10` first
    asserted "the count is 1 exactly where the pin's name changed" over two net labels of
    different names on one pin, and was green in that part while its scene was not what
    its words said (by the netlist the pin has the first label's name and the second label
    is on a net of its own; moving the first off is refused). Write what each reading IS
    (the name before, the name after, made or refused, the count), measured once by a probe.
  - *A case that starts on a fixture sheet already holds names*: `begin_case` of
    `door_in_hand_lib_2113.tcl` loads a sheet with `l1`, `R1`, `V1` and others, so a scene's
    own `name=l1` is given another name and `xschem getprop instance 0 name` is the
    fixture's first device. Rows `D2360-N1`, `D2360-N2`, `D2360-T2` first read `GONE` and
    `none` for that. Give a scene's devices names the fixture cannot hold, and take a
    nameless device by the index it was placed at (`[xschem get instances] - 1`).

## 7. Scope

- **Before narrowing a unit, ask what the narrowed tree does, not only what it can
  prove.** Split between the decision (a pure proc, gated on the counted arm) and the act
  (display-only, declared), not between fenceable and unfenceable.
