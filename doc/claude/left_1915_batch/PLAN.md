# Plan — the repairs of issue 1915 (batch of 2026-12-05)

## Why

Issue 1915 lists fourteen things the crews of the batch `doc/claude/picks_find_zoom_batch/`
found beside their stages and left. They were put to the user on a page, as one card:
leave them listed, repair the ones named, or repair all fourteen. The user chose
**"Repair all fourteen"**, "as a batch of its own".

Two of the fourteen had their own cards, and there the user chose not to build them: item 2
(the Redo history after a netlist: "Leave it") and item 12 (the two zoom chords on a graph
embedded in a schematic: "The viewer only"). The card of the item wins: **twelve are
repaired here, items 2 and 12 are left.**

The user's words for how this batch is run (2026-12-05):

> proceed with the work yourself, after noticing the update to default ngspice (i.e, what
> nspice command gives) - it now points to our custom ver_54.

> you will use batch mode, right? Avoid context filling up unnecessarily. THen, tell the
> batch to keep CPU/RAM usage reasonable - defer to the other big users. Use nice
> processes, make -j, etc

Batch mode is the user's of 2026-12-04: the driver orchestrates and hands off to sub-agent
crews (fix, verify, close) **one at a time** and collects their receipts onto a ledger.

## What changed on the machine: the `ngspice` command

Since 2026-12-05 11:56 the command `ngspice` is the user's own build (it reports
`ngspice-46+`); until then it was the distribution's 45.2 (`/usr/bin/ngspice`, still
there). Every suite that runs a simulation now runs the user's build. The gate of the batch
before this one ran on 45.2. The driver runs one full regression of the untouched tree
first; what it shows red because of the new simulator is stage E, what it shows red because of the load goes to stage D.

## Trees

| what | where |
|---|---|
| the one tree the crews change | `/home/analog/gopw` (built; starts at `63d9e547f`) |
| the untouched base build, for "red first" | `/home/analog/gb15` (the same commit; never edited) |
| probes and logs | `/home/analog/gbs15/<crew>/` (`A`, `B`, `C`, `D`) |
| the probes of the batch before | `/home/analog/gbs/` (read them, issue 1915 names them) |

## Stages

Each stage has one issue file, minted by the driver, and one crew. Stages G and H were added on 2026-12-05 from the user's answers on the batch's page; stage F was taken out by one of them. The items are those of
issue 1915; read each item there first, then the receipt it names in
`doc/claude/picks_find_zoom_batch/receipts/`.

### Stage A — issue 1916: a hierarchy walk and Netlist and Run leave the design window as they found it

Title of the issue file:
`1916-a-hierarchy-walk-and-netlist-and-run-leave-the-design-window-as-they-found-it.md`.
Items 1, 3, 5, 6, 7. Fix box: 75 minutes.

1. **Item 1.** After Simulation > Netlist and Run started while the design window shows a
   lower sheet, the user is on the same sheet with the same zoom and origin.
   `ase::with_design_current` gives the sheet and the level back and not the view. Nobody
   has measured Netlist and Run from a lower sheet: measure it first, on the base build.
   Find in design repairs the view for itself (`ase::ui::var_find_hold`,
   `ase::ui::var_find_release`, `xschem get view`, `xschem set view`); the cure belongs in
   the proc every door goes through, so sweep its other callers too.
2. **Item 3.** `xschem list_hierarchy` leaves the window as it found it: the selection, the
   zoom and origin, `current_dirname`. `hier_instances()` shows how
   (`xschem selection_park`, `xschem selection_unpark`). Sweep the other walks that load
   sheets and come back.
3. **Item 5.** `xschem hier_instances` refuses while a rubber-band selection is under way,
   as it refuses a placement, a move and a drawing.
4. **Item 6.** `xschem hier_instances` lists a sheet once when the top is given under
   another spelling than a lower sheet's.
5. **Item 7.** `xschem netlist -internal` frees the two strings of `sim_buttons_keep()` also
   when no netlist is written (a netlist directory that cannot be written).

For the verifier: both undo engines; the tabbed interface on and off; a second window on
the same design; a walk started on a lower sheet; a modified sheet (nothing may be saved or
lose its modified flag); a selection and a highlight that stood before the walk; a
read-only window.

### Stage B — issue 1917: the Waveform Viewer's zooms: a box let go with Shift or Alt down, one strip's Y step, a wheel zoom as an undo step

Title of the issue file:
`1917-waveform-viewer-zooms-a-box-let-go-with-shift-or-alt-down-one-strips-y-step-and-a-wheel-zoom-as-an-undo-step.md`.
Items 9, 10, 11. Fix box: 75 minutes.

1. **Item 9.** In the viewer a right-button box zoom let go with Shift or Alt down zooms to
   the box as drawn: no reversed window, no dropped zoom. The swap under Shift is in
   `waves_callback()` on purpose and nobody wrote down what it is for: find out from the
   history of that code before changing it, keep the engine's behaviour for a graph
   embedded in a schematic, and cure it on the viewer's side if that is possible
   (issue 1910's `wviewer::strip_release_modified` does this for the left button).
2. **Item 10.** One Y zoom step changes the strip it is made on and no other: a strip on
   automatic range stays automatic. Ctrl-wheel over the Y numbers has the same fault.
3. **Item 11.** A wheel zoom is a step of the viewer's own undo (`wviewer::undo` after a
   zoom takes back the last plot today), and the gesture is in the action log. First see
   what the box zoom, Fit and the zoom keys do with undo and with the log, and follow
   them. A burst of wheel steps is one undo step.

Decisions that are the user's (describe, do not take silently): what a box let go with a
modifier does; what one undo step of a wheel zoom is; what the log line says.
This stage is user-facing: a tip-of-the-day question when the user sees something new
(the zoom undo), the spec, `test_wave_grid` first.

For the verifier: dc, ac and transient strips; two strips in one subwindow and two
subwindows; a locked X axis; cursors on; a drag under way when the wheel turns; undo, then
redo, then a new zoom; a replay of the logged lines gives the same view.

### Stage C — issue 1918: a device highlighted by itself keeps its colour, and the memory undo engine frees what it holds

Title of the issue file:
`1918-a-device-highlighted-by-itself-keeps-its-colour-and-the-memory-undo-engine-frees-what-it-holds.md`.
Items 4, 8, and Open 2 of issue 1914. Fix box: 75 minutes.

1. **Item 4.** A device with `highlight=true` that the user highlighted by itself keeps its
   colour when a later pass clears a net (`propagate_hilights()` clears the instance's
   colour when none of its nets is highlighted). How the engine tells the user's own
   highlight from one that came from a net is the design question of this stage; whatever
   is chosen must survive a descend and a way back, undo, and a netlist. The pick modes
   of issue 1906 colour and uncolour nets: their suites must stay green.
2. **Item 8.** Settle with valgrind whether a hierarchy walk on the memory undo engine
   loses memory (`mem_pop_undo()` for `redo == 4`), and free the six strings of a slot
   (`gptr` to `eptr`) when the undo stack is deleted (Open 2 of issue 1914). The user's
   setup uses the disk engine; nothing on the disk engine may change.

For the verifier: valgrind runs without a display, one at a time; both undo engines; a
highlight made on a lower sheet; `test_mem_undo_header_1914` and the highlight suites.

### Stage D — issue 1919: suites that are red on an untouched build, rows that need a quiet machine, and suites no list runs

Title of the issue file:
`1919-suites-red-on-an-untouched-build-rows-that-need-a-quiet-machine-and-suites-no-list-runs.md`.
Items 13 and 14, and what the driver's baseline run shows red with the new `ngspice`
(the driver adds that list to this stage before the crew starts). Fix box: 90 minutes.

1. **Item 13.** For each red row on the base build: is the product wrong or the row?
   Repair that one. `test_results_select` (SEL462, SEL468, SEL469),
   `test_wave_sigbrowser_keys` (BK22, BK29, BK31), `test_wave_sigbrowser_0312` (BF21a,
   BF24a) and `test_ase_dialogs` (G2sens) on the display arm, `test_ase_log_seam_0207`.
   A product defect found this way is cured here when it is small and described in the
   receipt when it is not.
2. **Suites no list runs.** A suite of this family that is green on both arms and in no
   list of `tests/run_regression.tcl` is registered (`test_wave_axis_zoom` is one).
   Measure the whole-line `OVERALL: ok` banner on both arms first.
3. **Item 14.** Rows that read the clock or the pointer: `test_wave_subwindows` SWK17 (a
   menu entry read as `active`, the state of the entry under the pointer), and
   `test_placement_preview_doors` and `test_paste_modify_flag_0244`, which did not finish
   in 900 s on the display arm under load. A wait becomes a bound that was measured; a row
   that reads the pointer parks it first. The machine is loaded today, which is the right
   day to measure this.
4. **Two more, from the driver's baseline run** (green alone on both simulators, red under
   load): `test_opa_window` rows L13 and L14b on the display arm (the triage's guess, not
   confirmed: `opa::_solved` gives a solve 5 s and puts the inputs back when no answer
   came; if that is so the user meets it on a loaded machine too, and it is a product
   matter to describe) and `test_preview_name_inject_1601` rows B14 and B16 (the Open
   dialog is given 6 s to appear).
5. **Handed over by crew A** (receipts `A2-fix.md`, `A3-fix.md`): `test_undo_link_symbols`,
   `test_key_graph_context` and `test_selflog_output` leave `~` backup files in the tree
   they run in; `test_netlist_log` skips itself whole under `run_suites.sh` on both arms
   ("no X") and `test_selflog_output` gives no result there and is in no list;
   `tests/wire_stub_netlabel.tcl` has five rows of band B5 red on the base build and
   leaves a work folder in the root. A suite that leaves files in the tree it runs in is a
   defect of the suite.
6. **Handed over by crews B and C** (receipts `B2-fix.md`, `C-fix.md`, `C2-fix.md`): on the
   display arm the `test_fluid_*` suites or `test_drag_keeps_selection` leave
   `tests/from_user/before_3~.sch` and `before_5~.sch`, and `test_key_graph_context`
   leaves `tb_test_evaluated_param~.sch`: find which suite writes each and cure it there.
   `test_paste_modify_flag_0244` stalled again on the display under load (item 14).

For the verifier: each repaired row is shown red on the base build and green in the clone,
on both arms, and once more with the machine loaded as it is; a row that was repaired by
weakening what it asserts is a finding.

### Stage E — issue 1920: the user's own ngspice build as the default simulator

Title of the issue file:
`1920-the-users-own-ngspice-build-as-the-default-simulator-rows-tied-to-45-2-and-what-the-product-says.md`.
Found by the driver's baseline run of 2026-12-05 and its triage
(`/home/analog/gbs15/driver/baseline_triage.md`, with decks and outputs beside it; read it
first). Fix box: 75 minutes.

The command `ngspice` is now the user's build (`ngspice-54`); the distribution's 45.2 is
still `/usr/bin/ngspice`. Every row of this stage must pass with either one first on PATH
(`env PATH=/usr/bin:/bin:$PATH ...` puts 45.2 first), and say which simulator it ran on
where that matters.

1. `test_ase_optier_0963`, rows R3, R4, R5, X5: the user's build has a sound `show`
   printer, so `ase::op_save_tier` picks shape `d` (one dump file) where the rows expect
   shape `c` (one `.save` card per number). The rows are tied to 45.2. Make them say what
   they mean on both simulators, and **add rows for the shape the user's build takes on a
   real simulator**: this is now the path the user runs, and the triage found no registered
   row on it (`test_op_dump_altshow` uses a stand-in simulator and is in no list of
   `tests/run_regression.tcl`: register it when it is green on both arms).
2. `test_ase_run_seed`, row RS5: on the user's build a deck with no seed draws what seed 1
   draws, on every run; 45.2 draws afresh. Only the row's control depends on that.
3. **What the product says.** `ase::campaign_notes` tells the user that a campaign with no
   seed "will differ the next time"; on the user's build it will not. A sentence that is
   untrue on the user's own simulator is a defect. Either the product knows which kind of
   simulator it has, or the sentence is true for both; describe the choice in the receipt
   as the user's decision and build the one that needs no ruling. Sweep the other messages
   and the documentation of ASE-L for claims about unseeded draws.
4. A run of the bandgap bench takes 33 s on 45.2 and 0.6 s on the user's build, so
   `test_ase_optier_0963` alone on 45.2 needs about 260 s: say so where the suite is
   documented, do not shorten what it checks.

For the verifier: each row on both simulators, both arms; the shape `d` rows red with the
reading of the dump broken on purpose; a Monte Carlo campaign with and without a seed on
both simulators, read in the window's own notes.

### Stage F — issue 1921: undo to the end of a full history walks into steps of a branch the user abandoned

**Not run.** The user's ruling of 2026-12-05 on the batch's page: "File it and leave it".
Issue 1921 is filed open with the probe and the reading of the cause; what follows is the
stage as it was planned.

Title of the issue file:
`1921-undo-to-the-end-of-a-full-history-walks-into-steps-of-a-branch-the-user-abandoned.md`.
Found by crew C's verifier beside its stage (`receipts/C-verify.md`, finding 7; probe
`/home/analog/gbs15/C/v_ring.tcl` with its two logs). Not one of the fourteen of issue
1915: the driver added it because it is on the disk engine, which is the one the user
runs, and told the user so. It is a commit of its own, so the user can decline it.
Fix box: 45 minutes.

With more edits than the history holds (`MAX_UNDO`), a few undos and ONE new edit, undo as
far as it goes ends on sheets of the branch the user undid and replaced: in the probe the
wire count goes 30, 29, 28, 27 and then 106, 105, 104, 103. Both engines, base build and
clone alike. The verifier's reading: `push_undo()` and `mem_push_undo()` set the tail to
the head minus the ring size, which after an undo moves the tail back over slots an
earlier push had already given up.

1. Confirm the cause on the base build, in both engines, before changing anything, and
   look at what else reads the tail (`pop_undo()`, `mem_pop_undo()`, the redo arm, the
   `undo_ids` ring of the disk engine, `undo_push_keep()` and `undo_push_drop()` of issue
   1916, the delete and the clear of the history).
2. The cure is the smallest one that holds: a tail that never moves back over a slot it
   gave up. The disk engine is the user's engine: nothing else about it may change (same
   files written, same answers), shown by the same script on the base build and the clone
   for every sequence that does not reach the defect.
3. Rows on both engines: the sequence of the probe; the same with a hierarchical netlist
   or a hierarchy walk between the undos and the new edit; undo to the end, then redo to
   the end, gives the newest sheet; a history that is not full is untouched.

For the verifier: random sequences of edits, undos, redos and new edits around the ring
size on both engines, each step compared with a model that keeps every sheet in a Tcl
list; the suites of the undo family and of issue 1916; valgrind on the memory engine.

### Stage G — issue 1922: View > Fit leaves the axes automatic, and every zoom of the viewer is a step of its undo

Title of the issue file:
`1922-waveform-viewer-fit-leaves-the-axes-automatic-and-every-zoom-is-an-undo-step.md`.
Two rulings of 2026-12-05 on the batch's page, on Open 5 and Open 2 of issue 1917 (read
both there first, with the receipts `B-fix.md`, `B-verify.md`, `B2-fix.md`).
Fix box: 90 minutes.

1. **"Repair: after Fit the axes are automatic."** View > Fit writes four numbers into the
   model of every strip it fits (`wviewer::fit` reads the engine's fit back), so after Fit
   no axis of the subwindow is automatic and the next run with larger signals is drawn in
   the fitted windows. After the repair a Fit shows the whole wave and the next run is
   fitted again by itself. What a later zoom is measured against
   (`wviewer::drawn_refresh`) and what a saved session holds hang on the read-back: both
   must still be right (a zoom step straight after Fit; a session saved after Fit and
   restored; Fit on a strip whose Y the user had set by hand, which Fit is meant to
   replace). The `f` key calls the same `wviewer::fit`; sweep the other doors that fit (a
   fit of one strip, the fit after a plot) for the same write. Only the model after Fit was
   measured so far (the verifier of stage B read `0 1 2 4` on both strips): measure the run
   after Fit on the base build first, with signals twice as high.
2. **"Every zoom: also the box, a drag on the axis numbers, and Fit."** Today the wheel
   zooms, the zoom keys and View > Zoom In and Zoom Out are steps of the viewer's undo
   (`wviewer::zoom_step`); the right-button box zoom, a drag on the axis numbers and Fit
   are not, and `u` after one of them takes back the edit before it. After the repair `u`
   takes back that zoom and `U` gives it again; an automatic axis comes back as automatic.
   Pans stay out (the user's choice). The box and the axis drag are made by the engine
   (`waves_callback()`): take the point on the viewer's side, as issue 1917 cured the box
   on the viewer's side, and leave a graph embedded in a schematic as it is. One drag is
   one step. **Each of these steps writes a line to the action log that replays it**: the
   fix agent of stage B left these zooms out because the engine's gestures have no command
   to replay them with (`receipts/B-fix.md`, decision 2), and an undo step with no line
   makes a replayed session undo the wrong thing. So the stage adds the command a line
   needs (the windows the zoom ended on, for the strips it changed), and a replay of a
   session with a box, a drag, a Fit and `u` between them ends on the same windows, model
   and undo depth. The card the user confirmed said the box writes no line; the driver
   told the user on 2026-12-05 that this ruling changes that. The line per wheel notch
   stays as confirmed.
3. The question `wv-zoom-undo` of the quiz bank and the spec say which zooms are steps:
   correct both.

For the verifier: undo and redo across a mix of wheel, box, axis drag and Fit on two
strips and two subwindows; a box or a drag given up (Esc, a release where it began) takes
no step; `u` after a pan still does what it did; Fit, then a run with signals twice as
high and half as high; a saved session; an embedded graph unchanged (logs of base and
clone identical); the suites of issue 1917 and of the viewer's undo (`test_undo_view_1781`).

### Stage H — issue 1923: a netlist keeps the selection on the sheet shown

Title of the issue file:
`1923-a-netlist-keeps-the-selection-on-the-sheet-shown.md`.
The user's ruling of 2026-12-05 on Open 1 of issue 1916: "A netlist keeps the selection
everywhere". Fix box: 75 minutes.

A netlist asked on the sheet shown (`xschem netlist`, the Netlist button, the keys, ASE-L's
Netlist and Run and Recreate when the window shows the design's own level, where
`ase::with_design_current` makes no round trip) unselects everything, as it always did;
since issue 1916 the same netlist asked from a lower sheet through ASE-L gives the
selection back. After the repair the selection is the same before and after a netlist, in
all five formats, hierarchical, current level only (`-nohier`) and `-internal`.

1. Measure first what the netlisters need the selection off for (the `unselect_all()`
   calls of the five `global_*_netlist()` functions and of the passes they call), and
   whether anything reads the selection while a netlist is made.
2. Park the selection before and put it back after, the way the hierarchy list and the
   print do since issue 1916 (`hier_sel_park()`, `hier_sel_unpark()` behind
   `hier_win_keep()` and `hier_win_back()`): by kind and place, without a draw in between,
   the user's `.selection.sch` untouched, also when the netlist fails (no file, a
   directory that cannot be written, an ERC stop).
3. **The netlists must stay the same bytes**: the example schematics and the bench
   netlists, five formats, the three roads, against the base build (stage A's verifier did
   this comparison; its probes are in `/home/analog/gbs15/A/`).
4. The round trip of issue 1916 (`ase::design_trip_home`) and Find in design park the
   selection themselves: nothing may be put back twice or lost between the two.

For the verifier: a selection of every kind of object (wires, instances, texts, a
rectangle, a polygon with some points selected, a pin of an instance), with a move or a
placement under way (the netlist is refused or leaves it alone, as before), both undo
engines, a second window on the same design, a netlist from a lower sheet through ASE-L,
Simulate and the simulation that follows; the suites of issue 1916.

### Stage R — the repairs after the review pass

Three read-only reviewers went over everything the batch changed in the product, at
`660f9cafb`, by reading (reports `/home/analog/gbs15/driver/review_c.md`,
`review_viewer.md`, `review_ase_harness.md`; each finding has a probe). With them are the
small repairs the driver collected from the crews' receipts and from the checks of the
page's cards. Nothing here is confirmed by a run yet: **each item is reproduced by a probe
first; one that does not reproduce is written down as refuted and not cured.** No issue of
its own: each cure is recorded in the issue file of the stage it belongs to (1916, 1917,
1918, 1920, 1922, 1923), with its row in that stage's suite. Box: 90 minutes, in this
order; what does not fit is listed as left.

The viewer (`src/wave_viewer.tcl`):
1. **V2.** After a wheel zoom in X, leaving the tab and coming back makes the automatic Y
   count as moved (`tab_view_moved`, `tab_freeze` with `select_tab` and `view_x_step`), so
   the next run is drawn in the old Y window: item 10 of issue 1915 back through a tab
   switch. Second leg: a tab hidden when the run arrives puts the old run's Y back on
   every strip zoomed in X, which the tab on screen does not do.
2. **V1.** `wviewer::finite_num` checks each end alone: ends near 1e308 pass and their span
   is infinite, the same stall as `inf` (bound the probe with `timeout`). The check must
   cover what the engine computes from the two ends, at all three doors.
3. **V6.** The Axes dialog and a typed or scripted `wviewer::apply_range` refuse equal
   limits with a sentence and put reversed limits in order, as `wviewer::zoom_to` does;
   what the wheel's pan does through `apply_range` is not changed.
4. **V7.** A whole number written with a leading zero is read as the decimal number it
   means at the three doors (the Axes dialog took `05` before the batch and refuses it
   now, with the wrong reason).
5. **V3.** The strip index of a typed `zoom_to` is checked as Tcl reads it and written as
   the engine's `atoi` reads it (`0x1`, `01`, `+1`, `010`): one reading.
6. **V4, V5** if cheap: a wheel burst does not reach across a tab switch;
   `strip_drag_release` does not silence the engine's line unless `zoom_note` wrote its own.

ASE-L (`src/ase.tcl`, `src/ase_window.tcl`): every sentence about a seed is held against
the deck the run that follows really gets.
7. **S3.** A campaign switched on WITH a Seed plus `seed random` (or a refused value) in
   the options: the Tran footer says "repeats exactly under the seed" while a single Run
   renders an ordinary deck that draws afresh.
8. **S1, S2.** With a campaign on and no Seed the Tran footer is silent about the `seed=1`
   a single run carries; a seed row the simulator refuses gets the no-seed sentence, which
   names the Options as the place to set a seed to a user who did.
9. **S5.** `ase::campaign_seed_honoured` reads a seed row as Tcl does and ngspice reads it
   with `atoi`: `0x10`, `0b101`, `0o17` are refused by the simulator and honoured by the
   sentence; `08`, `12.5`, `1e3`, `5abc` the other way round. A seed row with no value.
10. **S4, S6, S7** if cheap: the campaign sentences never see a seed the netlist or the
    pre-commands set; the tip-of-the-day `run-default-seed` is untrue with a campaign on;
    `ase::ui::var_find_release` lacks the window check `ase::design_trip_home` has.

The C:
11. **C2.** The hierarchy list (on the menu: Simulation > Changelog from current
    hierarchy) and the hierarchical print have none of `hier_instances()`'s guards against
    a placement or a move under way, and since issue 1916 the parked selection hands the
    gesture's bits back on a sheet that was cleared. Compare base and clone first. The
    cure is NOT a refusal: with a gesture under way they park nothing, as
    `netlist_sel_keep()` does, and behave as on the base build.
12. **C1.** `hier_psprint()` given up at the file dialog returns without a redraw although
    its collect pass drew every lower sheet into the pixmap.
13. **C3.** `propagate_hilights()` looks an instance up before the `type &&` test: reorder.

Decided and not to be built here: a netlist asked while a gesture is under way is not
refused (Open 1 of issue 1923); the engine's redraw is not guarded against an infinite
end (Open 3 of issue 1922); the seed sentences keep the words of `receipts/E2-fix.md`
except where an item above makes one untrue.


## The second round (chosen by the driver on the user's word of 5 December 23:40)

The first round (stages A to E, G, H and the repairs after three readings) is in the
user's tree at `ba26812d6` since 6 December 06:03, behind a full regression. What follows
was chosen on the driver's recommendation while the user slept; each choice is a card of
the decisions page, each item is ONE commit of its own, and the round has a regression of
its own, so the user can overrule one without touching the rest. The build before this
round, for before-and-after readings, is `/home/analog/gopa` at `ba26812d6` (never edited).

**K1. Choose Analyses, `sens`: the four AC boxes follow the mode** (issue 1919, Open 3;
issue 1436). `ase::ui::chana_show` builds every field that is not `advanced` and does not
read a field's `depends`. Chosen: the boxes sweep, points, start and stop are shown when
the mode is AC and hidden when it is not; what was typed is kept for the next time AC is
chosen; a value hidden with the mode on DC does not reach the deck (it did not before).
Row G2sens of `test_ase_dialogs` is rewritten to read what is shown, both modes, and a
change of the mode with the form open. No other field of that form depends on a mode
today; the cure reads `depends` generally and a row says which fields of every analysis
have one. A tip-of-the-day question.

**K2. OP Analyzer: the sentence "inputs put back" stays until the user's next change**
(issue 1919, Open 2, the first decision). After a solve that got no answer, and after a
size the models refuse when ngspice did not keep its circuit, the status line that says
the inputs were put back is not wiped by the reload and the solve that follow; it goes
with the user's next change. The limit stays a fixed 5 s (`solve_timeout_ms`): decided,
nothing built for it. Rows in the OP Analyzer's suites, with the missing answer forced
as `test_opa_engine` forces it. A tip-of-the-day question only if the bank has none that
the sentence makes untrue and the change is seen by a user: say which.

**L. A campaign with no Seed is seeded by ASE-L, and a seed card on the sheet does not
take the spread out of a seeded campaign** (issue 1920; cards "campaign-seed" and
"seed-card-in-netlist"). With the Seed box empty and no seed row in the bench's options,
the points of a campaign run under ASE-L's default seed, each point with its own draw,
the same again the next time, on either simulator, as an ordinary run already does. A
seed row in the bench's options (a number, or `random`) is left as it is and reaches
every point. The campaign's note says which seed was used; the note, the Tran form's
second sentence and the tips `campaign-no-seed` and `run-default-seed` are reworded to
what is then true. S4: a seed card written in the netlist itself (`.option seed=N` in a
code block; `setseed` in a control block, to be MEASURED first under a campaign on both
simulators) must not make every point of a seeded campaign draw the same: the campaign's
seed wins at its points, as it wins over a row of the options; with no Seed in the
campaign and such a card on the sheet, the card stands and the note says that the points
draw alike. If making the campaign's seed win needs more than the deck writer (the order
of two cards, or one line in the control block), stop and report: then the note alone
says it. Every sentence is held against runs on both simulators (the ngspice of PATH
and `/usr/bin/ngspice`), as band NS of `test_ase_real_sim_1920` does.

**M1. Can a hand reach the netlist abort?** (issue 1919, Open 1 and 7). No product
change. With the mouse and the menus only (events through `xschem callback` and Tk
events, as a user's hand makes them; no script-only verb): can a window with no drawing
area become current, a second window be open, and a netlist meet a symbol with no
schematic; and does xschem stop answering when the pointer enters, or the focus goes to,
the other window while the alert is up? Reproductions to start from:
`/home/analog/gbs15/D/v_rrd_cut.tcl`, `/home/analog/gbs15/D/v_abort_small.tcl`. The
answer is yes with the gesture, or no with what was tried; a guard of the five
netlisters is built only on a yes, as a stage of its own after a card.

**M2. `test_rotate_stretch_short_0104`, row "rot180-ip (-30,70)"** (issue 1919, Open 4).
One hour, nothing built: is the loose wire end at (-120,-50) the product's or the row's?
The case by hand: one device moved with its wires following (`m`), Alt-R twice during
the drag, dropped 30 left and 70 down. Read `doc/claude/WIRING.md` first. The answer
names the pass that leaves the end (or the row's mistake) and gives the case to try in
the user's tree; a repair of the wiring code comes back to the user as a card.

Not in this round: everything on the card "What the readers named and I left".

## After the crews (the driver)

One full regression of the clone, at low priority, with the suites of each family that no
list runs; the commits brought to the user's tree and built there; issue 1915 marked item
by item; a page for the decisions and the things for the user's eyes, with entries on the
owed ledger; a patch for the private tree.
