# 2177 — After a trip of ASE-L the window comes home on the sheet each level stood on (the block's symbol, a second schematic)

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=2`

Item G of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`after-a-trip-of-ase-l-the-window-comes-home-on-the-blocks-schematic-where-you-went-into-its-symbol-or-another-view`
of the round's decision page, taken by the user on 2026-12-10 with `repair` ("The way home
takes the sheet each level stood on"). First written down in issue 2118 (Limits, the paragraph
about the symbol) and as card F-9 of the eleventh round. Receipt:
`doc/claude/left_1915_batch/receipts/R12-G-fix.md`; probes and logs in
`/home/analog/gbs15/R12/G/`. Suite:
`tests/headless/test_ase_trip_home_takes_its_sheet_2177.tcl` (registered, both lists).

## What a designer did and saw

On the bench, `e` on the block `x1`: the form `Descend into x1`; View `symbol`, `OK`. The
title bar says `bandgap.sym (read-only)`. Nothing is edited. In the ASE-L window, Simulation
> Netlist > `Recreate` (or any other entry that needs the design: ASE-L takes the design
window up to the design and back down; Results > `Highlight Non-Converged Nodes` does so
when the last run's log names nodes that did not converge). The title bar then said
`bandgap.sch (read-only)`: the window had come home in the block's SCHEMATIC. Nothing was
asked and nothing said it, and the next edit went into a sheet the designer had not opened.
Run as typed from the start line at 1366x768 on the code before the round, with `Recreate`
(`logs/u10_b.txt`) and with the highlight entry after a node's table was written into the
run's log by hand (`logs/u7_b.txt`).

The same where the form's View list offers a second schematic of the cell and it is picked:
the window came home on the cell's default schematic. The user's bench lists no second
schematic for `x1`; with one added to a scratch copy of the bench (`schematic_alt`, the form
then lists it) and the steps typed as above, the window went from `schematic_alt/bandgap.sch`
to `schematic/bandgap.sch`, and in that library layout the title bar says `bandgap.sch
(read-only)` for both: nothing on the screen showed it (`logs/u9_b.txt`).

Measured on the same road, older and worse than the card says:

- **An unsaved edit left the window.** Down through a second schematic, a wire drawn there
  and not saved, then down into a block inside it, then the trip: the level between came back
  as the cell's DEFAULT schematic, without the wire and without its `*`. The edit was left
  only in the autosave file beside the cell (`<cell>~.sch`), and nothing said so.
- **A read-only level came back editable.** With levels opening editable, a block opened
  read-only as the form `Descend into ...` leaves it, then one block further down, then the
  trip: up again, the block was editable. The other way round (levels opening read-only, a
  block made editable): up again it was read-only.
- With an unsaved edit in the symbol the window did come home in the symbol, but in the
  schematic's mode (`xschem get netlist_type`: `spice` where it was `symbol`).

With an unsaved edit in the sheet the trip left from, the window came home on the right
sheet (the autosave file names it). That is as it was and stays.

## The four roads and the trip's nine checks (listed before anything was changed)

The four roads the second reading of the eleventh round measured (its probes `c5.tcl`,
`c9.tcl`), each measured again here before and after (`m1.tcl`):

1. into the block's symbol, nothing edited (`SYM-x1-noedit`): home on the schematic;
2. into a second schematic of the cell, nothing edited (`VIEW-x1-noedit`): home on the default
   schematic;
3. the same two on a block whose `schematic` attribute names a file that is not there
   (`SYM-x9`, `VIEW-x9`): the question "open the cell's own schematic instead?" came in the
   middle of the trip, and `No` left the window on the bench;
4. with an unsaved edit in the sheet (`VIEW-x1-edit`): home on the right sheet, `u` and `U`
   walk the edit. Right before; it stays.

The trip's nine suites, each run on the three arms after the change:
`test_ase_netlist_in_block_unsaved_1935`, `test_ase_netlist_refused_in_edited_block_1937`,
`test_ase_op_cards_on_edited_bench_1938`, `test_ase_way_home_is_asked_1957`,
`test_level_file_of_another_session_1999`, `test_netlist_keeps_selection_1923`,
`test_netlist_or_save_gives_up_a_move_2028`, `test_tab_way_up_shows_own_bench_2040`,
`test_walks_leave_window_1916`. The rows that had to be TURNED are two of the suite of issue
2118 (`F2118-V1`, `F2118-V2`: road 3), which pinned the question in the trip.

## What it does now

The window comes home on the sheet each level stood on:

- **The symbol.** From `bandgap.sym (read-only)` the title bar says `bandgap.sym (read-only)`
  after the entry (run as typed at 1366x768 with both entries, `logs/u10_a.txt`,
  `logs/u7_a.txt`), and the window is in the symbol's mode again.
- **A second schematic.** Home on that schematic (as typed with the view `schematic_alt`:
  the window is in `schematic_alt/bandgap.sch` after the entry, `logs/u9_a.txt`), also one
  level further down: the user's own way up then shows the second schematic, with its unsaved
  edit and its `*` where it had one. The autosave file is read, not written.
- **The mode of every level.** A level on the way is read-only or editable as it was left,
  whichever way `descend_readonly` is set. The sheet the trip left from kept its mode before
  already.
- **The undo list** (issue 2118) is kept for a level that is a symbol too: an edit drawn and
  SAVED in the symbol can be taken back with `u` after the trip, and `U` draws it again
  (before, the window was in another sheet and `u` found nothing).
- **Nothing is asked and nothing new is said during the trip.** On a block whose `schematic`
  attribute names a missing file, a level entered through the symbol or through a second
  schematic comes home on that sheet and the question does not come: it asked about a
  schematic nobody had gone into. A level the question itself opened (`Yes`) is as issue 2118
  left it.

- **A copy of a bussed block** (`xb[1:0]`, entered through the form with the copy's number).
  The window comes home in THAT copy (the path reads `.xb[0].` again), on its schematic or
  on the second schematic it stood on, with an unsaved edit of the copy on the sheet and its
  `*`; the form `input instance number` is not opened in the middle of the trip; two bussed
  levels one under the other come home too, and so does a bus of ONE copy (`xw[0:0]`: its
  path's name `xw[0]` is not the instance's own either; row `G2177-U9`). Before (older than this issue, and the same after
  its first cut): every trip from inside such a copy ended on the bench with `could not put
  you back where you were: descend into 'xb[1]' failed (xschem descend -inst: instance not
  found)`, and an edit not yet saved in the copy was left in its autosave file alone. From
  the SYMBOL of a bussed block the code before the round opened the form `input instance
  number` in the middle of the trip and came home in a copy's schematic; now nothing is asked
  and the window is in the symbol.

A block that is not bussed, entered plainly, comes home as before, by the same commands as
before.

## The cause

The trip (`ase::with_design_current`, `src/ase.tcl`) reads the path of instance names before
it goes up, and its way home (`ase::hier_redescend`) went down again by those names alone:
`xschem descend -fallback -inst <name>`, which opens the file the block's way down names. The
form `Descend into ...` (`hi_descend_finish`, `src/xschem.tcl`) has two other roads: `xschem
descend_symbol`, and a one-shot (`::hi_descend_view_path`) that makes one way down open a
picked file. Since issue 2118 the trip also reads the sheet of every level (`sheets`). Now
`ase::hier_level_road` reads from that which road a level was entered by, and the way home
takes it: the block's own symbol through `xschem descend_symbol -inst <name>`; another
schematic file that is there through the form's one-shot; everything else as before. The mode
of a level on the way was only given back to a level with unsaved edits; the way down gave
every other level the mode of `descend_readonly`. It is now given back as the climb found it.
No new field in the engine.

A copy of a bussed block has a name of its own in the path (`xb[1]`, `xb[0]` for the two
copies of `xb[1:0]`), and no instance on the sheet above has that name: `xschem descend -inst
xb[1]` answered `instance not found` (the class of issue 0212). `ase::hier_level_inst` leads
the path's name back to the instance (the one whose name the editor expands to a list that
holds it, `xschem expandlabel`) and to the copy's number; the way home then goes down in the
editor's own form for one copy: the instance selected, `xschem descend -fallback <number>`
(`-own` for the level `Yes` opened, the form's one-shot for a second schematic), and
`ase::hier_level_road` is asked with the instance's own name. `descend_schematic()` is not
changed.

The way into a symbol always asks whether the sheet it leaves is carried (issue 1951); the
plain way home has a form that is not asked, for the trip that put the autosave aside, so
that a sheet which only a load flagged does not stop it. For the symbol's road the mark of
such a sheet is taken off first, in that trip only: nothing of the user's is on that sheet
then (the trip puts the autosave aside only when no sheet on the way holds unsaved edits),
and the user's own way up reads the saved file, as after the plain way home (measured before
and after: the same bench).

## Limits

- **A schematic placed as a symbol** (the same file is the block's symbol and its schematic):
  the way home goes down the plain way, as before. The sheet is the same; the window is in
  the schematic's mode where the designer had gone into it as a symbol.
- **An embedded symbol, a generator, a sheet from the web:** the plain way home, as before.
- **A level that stood on a file that is not there any more, or on no file** (the blank page
  of a script's own way down): the plain way home, and the question comes in the trip where
  the block's attribute names a missing file, as before.
- **A level whose sheet is neither the file the plain way names, nor the block's symbol, nor a
  `.sch` file:** the plain way home, as before.
- **The session log** holds `xschem descend_symbol -inst <name>` for the way home into a
  symbol (a replay ends in the symbol). For a second schematic it holds `xschem descend -inst
  <name>`, as it does for the designer's own way down through the form: the log does not
  name the view, so a replay of such a session stands on the default schematic from the
  first way down on. Older than this issue and not changed by it.
  A defect of the session log with a card of its own (the receipt's card G-5: `build`, the
  second batch); since this issue the session itself is right, so the replay now differs from
  it where both were on the default schematic before.
- **A bussed block in the session log.** The way down into a copy writes `xschem descend -inst
  xb[1:0]`, for the designer's own way down and for the trip's way home alike: the line does
  not name the copy and the name is not braced, so a replay STOPS at that line (Tcl reads
  the brackets as a command: `invalid command name "1:0"`) and ends on the bench. Older,
  the same card; since this issue every trip that comes home into a copy writes one such
  line more, where the trip wrote `xschem go_back 0` alone and ended on the bench.
- **A bussed block: what is not led back.** A name of the path that two instances of one
  sheet expand to (the netlister refuses such a sheet) takes the first; the copy's number is
  read from the sheet as it is after the trip's work, so a trip whose own script renames or
  re-ranges the bussed block ends on the bench with the trip's sentence, as before.
- **Nothing new is said during a trip** (issue 1957, Open 2, which the user kept). The line
  the Command window gains for the way home is `xschem descend_symbol -inst <name>` in the
  place of `xschem descend -inst <name>`.
- A trip costs no more time than before on the suites' bench (50 trips each, a block with one
  wire: 9.2 to 9.5 ms after, 9.4 to 9.8 ms before; from the symbol 7.9 to 8.3 ms).
- Tried beside the item: a second tab standing in the same symbol (it is not moved); a bench
  with an unsaved edit above the symbol (kept, with its `*`); the trip's own work flagging the
  bench; both kinds of undo; a sheet saved under another name inside a block before the trip
  (the window comes home on the sheet under its new name; before, on the old file). Not
  tried: a campaign under way; a second ASE-L session window; a bussed block three levels
  deep; a symbol sheet that holds a block.
- **After File > `Save as` inside a block** the window comes home on the NEW file (the next
  edit goes there); before, on the old one. By the rule above: any `.sch` file that is there
  and is not the file the plain way names is taken as the sheet the level stood on.
- **Memory** (the second reading, older, the same before and after): about 7 kB a trip is
  not given back (14 kB with a thing in hand). Not looked into; an open card, `leave`.
- **The blank page of a script's own way down** (`xschem descend` with no `-fallback` on a
  block whose attribute names a missing file) asks for its autosave under the start folder
  (the second reading, older). An open card, `leave`.
- **The join of the twelfth round** (suite `tests/headless/test_ase_join_run_bars_forms_2188.tcl`, rows `JA-T2` to `JA-T4`): the run key, `Run
  Campaign` and `Re-run Point` pressed with the design window one level down and a saved
  result selected (its folder standing and moved away): the editor is home on that sheet each
  time, and the session window's bars read what they read after the same press made from the
  bench.

## Open (the user's to decide)

1. **On a block whose `schematic` attribute names a missing file, a trip from its symbol or
   from a second schematic now asks nothing** and comes home on that sheet. Until now the
   question "open the cell's own schematic instead?" came in the middle of the trip (the
   eleventh round kept that on purpose, because nobody had answered it); with the way home
   taking the sheet the level stood on there is nothing left to ask. The other choice: ask
   all the same.
2. **The mode of a level on the way is given back on the plain road too** (a block made
   editable stays editable, a block opened read-only stays read-only, after any trip from
   below it). The card names the mode of each level; the other reading gives it back only to a
   level that stood on a symbol or on a second schematic.
