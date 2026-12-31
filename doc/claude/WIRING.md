# WIRING.md — the wiring & connected-drag reference (for Claude Code)

**Read this before touching anything that creates, moves, deletes, or reroutes wires** —
`move.c`, `select.c` follow-set code, `check.c` trim/break/merge, fluid passes, or any
feature where a drag/rotate/flip must keep wires attached. It condenses the data model,
the END pipeline, every pass's contract, the known landmines, and the open risks.

Line numbers are as of commit `f1692607` (branch `fluid-editing`) and WILL drift — anchor
by function name, use the line as a hint. Companion documents:
`doc/claude/code_analysis/wiring_support_assessment.md` (human-readable assessment +
retrospective), `doc/claude/specs/nice_drag_rerouting.md` (the P1–P8 contract),
`doc/claude/specs/incremental_wire_reroute.md` (mechanism), issues `doc/claude/issues/0079–0111`.

---

## 0. Operating rules (learned the hard way — issues cited)

1. **Every fluid geometry mutation must be verified, then reverted exactly on failure.**
   Tentative-apply → partition verify → exact revert is the house pattern ("never worse").
   Four P1/P2 escapes (0085, 0093-D2, 0102, 0109) came from commit paths that skipped the
   verify. If you add a commit path, arm the safety net (`leg_snap`) or prove why not.
2. **Pick the correct verify direction** (§5). *Restore-START* vs *preserve-pass-entry* vs
   *geometric-vs-name partition*. Wrong choice either never fires or blesses deleting
   load-bearing copper (comment at `move.c:1938-1945`; issue 0104's first fix was rejected
   for comparing across models).
3. **Never enable a translation-written pass under rotation without auditing every
   coordinate expression** — `+delta` arithmetic is everywhere; the transform authority is
   `ROTATION(...)` + pivot rules (§2.4). Bred 0099/0100/0101.
4. **Negate every condition of any gate you write** and classify each negation:
   covered / deferred-with-xfail-test / impossible. 0101's three holes (H1/H2/H3) are the
   negations of 0100's fix gate; 0093/0105/0109 are the same shape.
5. **Every safety decline leaves residue; name the pass that cleans it.** Decline-based
   safety mathematically guarantees dead copper (0088–0092 family). A new decline without
   a designated cleaner is a future issue.
6. **Deferred items must ship as RED/xfail tests, not prose.** ~15 of 33 issues were
   literally pre-written in deferred lists / comments. The one xfail tripwire that existed
   (0104's) worked perfectly.
7. **Repro with the user's exact gesture** — real keysyms (ALT-R = `ROTATE|ROTATELOCAL`,
   callback.c:5100), real GUI callback path, `src/xschem --script src/cadence_style_rc`.
   Headless `move_objects` is byte-identical to the *release* only; per-motion commit bugs
   (0109) need real pointer waypoints under X. See [[green-but-hollow]], [[user-run-config]].
8. **After every fix ask**: (a) what does the new guard over-protect? (0091→0092)
   (b) what residue does the decline leave, who cleans it? (0086/0087→0088)
   (c) what do downstream passes do with the new output? (0109's push-through→0111).
9. **Ordering is load-bearing.** The END pass order encodes ≥7 hard edges (§4). Never
   insert/move a pass without walking the dependency list. Especially: NOTHING that
   collapses jogs may run after `insert_exit_stubs` (0111 invariant, move.c:6925-6932).
10. **Watch pointer/index staleness**: `xctx->wire` reallocs on every `storeobject` and
    every snapshot restore — re-fetch local aliases (move.c:6333-6334, 6438). Indices are
    invalidated by every `trim_wires`/`wire_delete_compact`; only `wire[].id` is stable.
11. **`prepare_netlist_structs(0)` frees every `wire[].node` string** — never hoist a
    `node` pointer across anything that might call it (UAF, move.c:3948-3953).
12. **fltrace, not stderr** — GUI launch freopens stderr to /dev/null. `FLUID_TRACE=path`
    writes to a dedicated file (`fltrace()`, move.c). While the trace is on, a refused or held
    move leaves a test case in `<log>_refused_<n>/` (issue 1817, `src/fluid_case.tcl`): read
    `why.txt` first, then make the move again with
    `./src/xschem --nogui --pipe -q --nolog --script <folder>/case.tcl`, which says whether the
    verdict, the reasons and the geometry are the recorded ones. A variable move.c newly reads
    goes into `fluid_case::vars` (row V1 of `test_fluid_capture_1817`).

---

## 1. Data model

### 1.1 The wire record (`xWire`, xschem.h:497-513)
- `x1,y1,x2,y2` doubles, **unordered** endpoints; routines normalize ad hoc
  (`order_wire_points` move.c:1097, `order_wire_coords` move.c:1806). An **unordered wire
  silently breaks `touch()`** → pin lands on a fresh `#net` with no visible error
  (move.c:1799-1805). Always order after rewriting endpoints.
  `wire_store()` does not order either, so each door that makes a wire has to: the
  `xschem wire` branch (scheduler.c) and `load_wire()` (save.c) order before they
  store. `add_pin_stubs()` (actions.c) did not order at all until 2026-11-22: it
  stored each stub pin-first, so for a stub running toward smaller coordinates
  `touch()` answered no at every point and `dist()` measured only to the nearer end
  point. Nothing touched that stub and a point on its middle picked nothing, until a
  save and load put it in order (rows L12c–L12h of
  `tests/headless/test_dblclick_connected_grow.tcl`). `merge_wire()` (paste.c:
  `xschem merge`, and paste, which reads the clipboard file through it) did not
  either: it stored the four numbers as its file wrote them. The move that places a
  merge orders the wires it moved when it ends (measured 2026-11-22: `xschem merge`,
  then `xschem move_objects`), so a wire written end-first stayed in that state only
  when the pending placement was dropped without that end, as `xschem unselect_all`
  drops it (rows L12i and L12j there; row LF17 holds the loader and the
  `xschem wire` branch to the same numbers). Both order before they store now.
- `sel`: 0 | `SELECTED`(whole) | `SELECTED1`(endpoint-1 moves) | `SELECTED2`(endpoint-2
  moves). Grabbed-at-both-ends folds to `SELECTED` (select.c:1040-1045). `SELECTED4` =
  transient doom mark in `break_wires_at_pins`. Partial-select **is** the stretch handle
  and drives `place_moved_wire`'s four branches.
- `node`: resolved net name, owned by the netlister; freed + rebuilt by every
  `prepare_netlist_structs(0)`; `#netN` numbering is traversal-order-dependent (never
  compare across rebuilds — use partition vectors, §5).
- `end1,end2`: lazy viewport-scoped junction-dot counters, tri-state stale (-1). NOT
  usable as degree — fluid code uses `fluid_deg_at` (full scan) instead.
- `id`: session-stable, monotonic, never reused; stamped at birth (`wire_store`
  store.c:369); split gives the new piece a fresh id; **trim's collinear merge loses the
  absorbed wire's id** (check.c:388). `wire_index_from_id` = O(W) scan by design.

### 1.2 Connectivity = coordinates, nothing else
There is **no net graph**. Wire A connects to B iff an endpoint lies on the other's span —
exact-double `touch()` (clip.c:234-245, needs ordered segment; mishandles zero-length
wires — see the degenerate skips in move.c:2504-2511). A pin connects iff a wire touches
its exact center. Consequences:
- **Every coordinate coincidence is an electrical event.** A route passing *through* a
  point where something else ends changes the netlist (0104, 0107).
- "Same net?" is answered by name compare after a full-sheet flood, or by geometric
  union-find `fluid_loop_partition` (move.c:2496, O(W²)).
- ~24-30 `prepare_netlist_structs(0)` calls per gesture in move.c — each a full
  free-everything flood. This is the interactive-performance ceiling.
- Sub-grid jitter breaks connectivity; tolerance is inconsistent (§7.6).

### 1.3 Mutation funnel (all wire birth/death goes through these — store.c:339-433)
`wire_store` (birth; pos>=0 shifts every index ≥ pos; a pos outside -1, 0..`xctx->wires`
is appended, `store_insert_pos()`, issue 1719), `wire_store_split`,
`wire_delete_compact` (death; every index ≥ first deletion changes). Callers own hash/
netlist invalidation (`prep_hash_wires/prep_net_structs/prep_hi_structs = 0`).
Normalizers: `trim_wires` (check.c:182 — break at T, dedup, merge collinear pin-aware;
heavy renumbering), `maintain_wire_segments` (= attach-split + trim, autotrim mode),
`check_collapsing_objects` (move.c:151, kills zero-length), `remove_move_orphan_wires`
(move.c:1706; not a wire the user dragged too, nor one that the moved pin only landed on, issue 1825). `break_wires_at_point/at_pins` push their OWN undo — **never call
mid-END-pipeline**. Save-time coalescer `merge_collinear_wires` works on a scratch copy.
**The dedup asks the LINE (issue 2435)**: `check_includes()` compared box and direction only, so a slanted
wire was deleted by a longer parallel one beside it, by every tidy, a load with autotrim included. A new
"is it the same line" test needs a point of the one on the other, not only equal directions.
**The weld of `trim_wires` keeps a change of thickness (issue 2390)**: two pieces in one line
are welded only where their `bus` values are the same, so a thick piece (`bus=true`) drawn on
from a plain one stays a wire of its own through every tidy (a piece drawn, a load, a
stretch). Before, the wire that kept its place kept its own attributes and the other's were
gone. A piece put down INSIDE a wire of the other thickness now has its stretch (plain, thick,
plain): the break cuts the covering wire at the piece's ends, the dedup drops the covering
wire's middle, and the weld leaves the three. Rows `F2390-S9` and `F2390-S10` of
`tests/headless/test_f3_command_options_2390.tcl`. A piece that lies only PARTLY along such a
wire: who keeps the shared stretch goes by where the pieces lie; no row holds it.
**What the kept joint means for a move (issue 2390)**: a joint between a thick and a plain
piece in one line is a place where two wires END, at every setting. Every pass that reads
"another wire's end is here" as "a corner is here" meets it (§7 item 24), and the clean-up
passes of the move leave a thick wire out (`if(xctx->wire[..].bus != 0.0) continue;`, as
before), so beside a thick piece a move does not always lay the copper the same sheet all
plain gets: a detour one grid beyond the pin, a jog, a dead-end stub. That is a known limit;
no row holds the copper there. What a row does hold: at a BARE joint (the two pieces in one
line and nothing else ending there) the pass that makes the exit stub declines, so the pieces
stay one straight run (§7 item 24). At a T one of whose halves is thick the pass does what it
does at an all-plain T: the leg is slid alone and the stem is cut where it lands, each piece
as thick as it was (§7 item 24, issue 2393).

### 1.4 Spatial hash
Four toroidal bucket tables (NBOXES=50 mod-aliased, netlist.c:433-444) of **array
indices** — invalidated by any compaction; the stale-flag trap (`prep_hash_wires==1` with
a stale table silently serves garbage, check.c:679-684). Fluid predicates bypass it
entirely and do O(W) scans; if you need the pin table, `prepare_netlist_structs` must run
first (it's built only there).

### 1.5 An instance's body, as the wiring reads it (`inst_wire_box`, select.c)
Every place of the wiring that asks where an instance's body lies (may a wire run here, which
way does a wire leave this pin, what does a wire cross) reads the box through
`inst_wire_box(i, notext, ...)`, never `inst[i].x1..y2` or `xx1..yy2` directly. For every
instance but one kind the helper answers those very fields (the same doubles as before issue
2284). The one kind is a pin of the sheet that is drawn at a size of its own (`pin_scale`,
`inst_pin_scale(i) != 1`): its drawn box grows and shrinks with the size, and the wiring must
not follow it, so the helper answers the box the pin has at the stock size, which
`symbol_bbox()` measures in the same call as the drawn one and keeps beside it in the instance.
`symbol_bbox()` writes those kept boxes at EVERY call, for every instance (for an instance with
no size: the two boxes it has just measured), so for an instance that was measured once the
helper never answers a box nothing wrote: a pin given its size with no measurement
(`xschem setprop -fast`, `xschem replace_symbol ... fast`) is read with the stock box of its
own last measurement (rows M7 to M10).
With no pin sized the wiring is what it was; with pins sized, a drag lays the wires it lays
with the pins at the stock size (rows M1 to M6 of `test_pins_size_keys_2284`). The readers:
`get_pin_escape_normal`, `fluid_seg_crosses_body`, `fluid_perp_extent`,
`fluid_reroute_around_obstacles`, `fluid_offset_foreign_pin_landing` (move.c) and
`break_wires_at_pins` (check.c). A new reader of an instance's box in a pass takes the helper
too. The drawn box stays what a click, the hover, a selection rectangle, the selection's
footprint (`sel_entry_fp`) and Zoom full read; a captured case (`fluid_case_begin`) records the
drawn box and its replay measures the pin anew.

A second kind is an instance that shows a name under a bar (issue 2389: a label or a pin of
the sheet with `overbar=true` whose name begins with an underscore, an instance of a block
whose pin name is barred). `symbol_bbox()` sets `INST_BARBOX` on it at every measure and
clears it on every other instance; `set_inst_flags()` keeps the bit. Its drawn box holds a
strip above the bar, for the eye and the pointer. The strip is counted in pixels, so in
sheet units it is another size at every zoom: `overbar_boxes_sync()` brings it to the zoom
at a draw, and the instance says how much of its box the strip is (`bar_x`, `bar_y`). The
wiring's box is not that drawn box: the helper answers the box WITHOUT the strip, which
`symbol_bbox()` measures in the same call and keeps in the fields a sized pin's stock box
is kept in. That box is of the instance's last measure and does not follow the zoom: a zoom
measures no name, it moves the strip and writes nothing else of the instance (rows Z3 and
Z4 of `test_overbar_2389`). So where a wire may go beside a barred label is the same at
every zoom. The
sheet's extent (`calc_drawing_bbox()`) reads the drawn box less the strip, for the same
reason (rows Z1 and Z2). Its readers: `zoom_full()` (Zoom full, the zoom to the selection
and to what is highlighted, the whole-sheet exports; all with the fit's margin), the page's
direction in `create_ps()`, `xschem get bbox`, `bbox_selected` and `bbox_hilighted`, the
point a selected group is turned or flipped round (`standalone_group_transform()`,
src/callback.c), the region a logic step redraws (src/hilight.c), and the pictures of a
selection (`xschem print pdf|ps|eps|png|svg` with something selected). Those pictures are
cut at the extent with NO margin, so they alone add the strip back, as it is at the
picture's own zoom: `print_selection_cut()` (src/scheduler.c) sets the view for the cut and
`selection_bars_extent()` (src/select.c) measures the selected barred names at that zoom
into locals; no kept box is written (rows Q1 to Q5).
### 1.5 How the window holds a wire is not how the file holds it, and one reload does not tidy (issue 1926, its Limit)
An ordinary load tidies the wires when `autotrim_wires` is on (`load_schematic()`, save.c:
`maintain_wire_segments()`): two wires of the file that meet end to end with no pin there are
ONE wire in the window, and a wire of the file that runs through a device pin is TWO. The
file is not rewritten for it and the title stays clean. `load_schematic()` does that only
when it is called with the reset of the undo list. The quiet way back up of a walk through
the hierarchy is called without it (`go_back()` with the bit 2, actions.c: `xschem go_back
2`), so after such a walk the window holds the wires as the FILE holds them, with new wire
ids, no undo step and a clean title. The walk a designer meets is the one behind ASE-L's
netlist with `Save device OP parameters` on (the default): the first netlist from ASE-L
after a load, with no unsaved edit on the bench, reads the bench again that way. Measured
on the bench `tb_bandgap` (the look of 2026-12-12, `/home/analog/gbs15/driver/look13_LB.md`,
thing 1; the steps and the figures are in issue 1926, Limits): a wire the window held as one
is two after it, a wire it held as two pieces at a pin is one, and what was selected is no
longer selected (`selection_unpark()`, spice_netlist.c, gives nothing back when the object
counts differ); the second netlist keeps the selection. The file, the netlist and the title
are untouched, and the next wire edit, move, copy or delete tidies the whole sheet again
(`maintain_wire_segments()` at their ends). With an unsaved edit on the bench the walk reads
the autosave file, which holds the pieces as the window has them, and nothing changes.
**Nothing is cured: it is the limit the user chose on 2026-12-06** (not chosen: tidying in
the editor for every quiet walk). What it means for wiring work: a wire's number, its id and
even whether it is one record or two do not survive a netlist asked from ASE-L; a probe or a
row that reads the wires before and after such a netlist compares the file's records, not
the window's, and a sheet "cut in two by Netlist and Run" is this and no pass of the END.

---

## 2. Gesture lifecycle

### 2.1 Entry (callback.c)
- Cadence plain LMB drag / `m` key: `connect_by_kissing=2` armed **before**
  `select_attached_nets()` (ordering load-bearing) then `move_objects(START,0,0,0)`
  (callback.c:6232-6236, 4813-4818). Ctrl = detached; Shift = copy; `Shift+M` = rigid move.
- **Where a press is read (issue 2162): `action_pos()` (callback.c), not `xctx->mousex`.** With a
  crosshair that stands for the pointer (`draw_crosshair` on, and `use_cursor_for_selection` set
  or the full-size crosshair) it is the pointer's snap point, else the raw pointer as before. The
  object of the press, its pin, the verb-noun pick-ups of `check_menu_start_commands()`, the
  re-selects of the release (at the PRESS's place, `action_pos_of()`: a pixel or two of
  motion under the drag threshold does not move them to another snap point), the double
  click's seed and the HANDLE tests (`edit_wire_point()`,
  `edit_line_point()`, `edit_rect_point()`, `edit_arc_point()`, `edit_polygon_point()`) all ask
  it. So with such a crosshair ON a free wire end the end is always the thing grabbed
  (`grab_free_wire_vertex()` matched the snap point exactly already; its `edit_wire_point()`
  then read the arrow and, 7.4 pixels from the end, handed the press to `add_wire_from_wire()`).
  A wire END that lies off the snap grid cannot have the crosshair on it: with the wire
  selected and the arrow on that end, the press takes the wire the crosshair is on and the
  drag moves it whole (rows O1, O2); a finer snap, or Ctrl and a rectangle around the end,
  reaches the end (a plain rectangle takes nothing or the whole wire).
  Only the PLACE of the press changed: nothing in `move.c`, the follow set or a pass reads it.
  What stays at the raw pointer on purpose: the selection rectangle's corners (`select_rect()`),
  the snap cursor's nearest pin (`find_snap_position()`), `waves_selected()`. Rows:
  `tests/headless/test_action_pos_2162.tcl` (bands E, O and U for the wiring side).
- **A start that comes to nothing takes back what it did (issue 1976).** `connect_by_kissing()`
  pushes an undo step and mints zero-length stubs at the kissed pins, and EVERY plain press on a
  device is such a start. `connect_by_kissing()` notes the undo list before its push
  (`undo_gesture_note()`, save.c); the three ways a start comes to nothing (`move_objects(ABORT)`,
  `copy_objects(ABORT)`, and the zero-delta early return of END: a drag out and back) call
  `kiss_take_back()` (move.c), which takes out the press's own stubs
  (`wire_delete_compact(wire_doomed_kiss_stub, NULL)`: no length, and an id the press stamped;
  since issue 2355. Until then `check_collapsing_objects()` stood here and took EVERY wire, line
  and box of no length that the sheet held, with no undo step, at every click on a device whose
  press mints a stub: row K1 of `tests/headless/test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355.tcl`),
  counts the selection again where a stub went (`rebuild_selected_array()`: the stubs are
  selected with what moves, and the old cleanup counted again as a side effect; without it a
  drag out and back leaves `lastsel` with the stubs in it: row K2 there, rows D4, U1, U3, U5 of
  `tests/headless/test_drag_out_and_back_gives_wire_ends_back_2304.tcl`, B2 of
  `tests/headless/test_click_leaves_nothing_1976.tcl`)
  and puts the list back (`undo_gesture_drop()`). It does NOT reload the sheet, so the selection survives
  like after any other aborted move. Never take a start back with `pop_undo(0, 0)`: at the head
  of the list the user's undo first saves "the sheet as it is now", stubs included, as a redo
  step. A move that is MADE keeps the push as its one undo step (`move_objects(END)` uses the
  note up). Rows: `tests/headless/test_click_leaves_nothing_1976.tcl`.
  The third of them, the drag out and back, also gives back the wire ends its press took
  (issue 2304, landmine 12). What is selected after it, as measured: where the device pressed
  was part of the selection (Shift and a click, a rectangle), the selection is the one before
  the press; where it was not, the device pressed ALONE is selected, as after a click (the
  press replaces the selection, not the END).
- **`u` and `U` end a gesture the way Escape does (issues 1976, 1977, second pass).** The `undo`
  and `redo` arms of `run_core()` (scheduler.c) call `undo_gives_up_gesture()` before the undo
  list moves: a placement in hand goes through `leave_placement_for()`, a paste through
  `leave_merge_for()`, and a move, a copy or a drag under way through `abort_operation()`, i.e.
  `move_objects(ABORT)` / `copy_objects(ABORT)`. That is then all the key does, for `u` and for
  `U` alike. So ABORT can now be reached from a KEY in mid-drag with the button still held; the
  release that follows finds no move and does nothing (rows U5, U6). Before, the pop ran over
  the half-made gesture and saved the mid-move sheet as the step to redo.
- **`u` inside a run of wire pieces steps the run one point; with nothing of the run down it
  gives the wire up (issue 2007).** `new_wire()` (actions.c) notes at every click of a run the
  point the wire in hand starts at (`xctx->wire_run_x/y[]`, `wire_run_n`, `wire_run_top`) and
  the undo list as the run leaves it (`wire_run_cur`, `wire_run_head`). `wire_run_step(redo)`
  pops the list as the key always did and moves `nl_x1/nl_y1` (and the constraint anchor
  `mx_double_save/my_double_save`) to the noted point, only while the list still reads as the
  run left it; `U` steps forward the same way. The pop ends in an unselect that can zero
  `ui_state`: the step puts `STARTWIRE`, `ui_state2` and `last_command` back. Where it cannot
  step, `undo_gives_up_wire_or_waiting()` (scheduler.c) gives up a wire, a wire command that
  waits for its first click (`MENUSTART` with `MENUSTARTWIRE`) and a waiting move or copy
  (`MENUSTARTMOVE`, `MENUSTARTCOPY`) through `escape_gesture()` (callback.c: Escape without
  `tclstop`; for `u` without the deselect of `escape_deselects`:
  `escape_gesture_keeping_selection()`). Rows:
  `tests/headless/test_u_steps_a_wire_run_2007.tcl`. A row that reads where the next piece
  starts must turn a corner: with `autotrim_wires` two pieces in one line are merged.
- **A netlist or a save the designer asks for gives up a move or a copy under way first (issue
  2028).** Before, both ended a move in mid-air with neither END nor ABORT run: the netlist
  drivers `push_undo()` the sheet as the live step of `move_objects()` has it, `unselect_all(1)`
  zeroes `ui_state`, and `pop_undo()` reads that sheet back as a finished edit;
  `save_schematic()`'s own `unselect_all(1)` did the same and the half-made move went into the
  cell's file. Now `door_gives_up_in_hand()` (callback.c) runs `abort_operation(0)` for a move or
  a copy, i.e. `move_objects(ABORT)` / `copy_objects(ABORT)`: the block goes back, the kissed
  start is taken back (`kiss_take_back()`), no undo step is left and the selection stays
  (that arm of `abort_operation()` returns before it unselects, whatever `escape_deselects`
  says). Called by the `netlist` branch of `xschem()` and the Shift-N arm of the key handler,
  after their `leave_placement_for()` / `leave_merge_for()` and before `netlist_sel_keep()`, so
  that the netlist then keeps the selection too (issue 1923); and by `save_schematic_asked()`
  (actions.c), which is `save_schematic()` for the saves a person asks for: `save()` when it is
  neither asked a question nor `fast`, `saveas()`, the save `Make symbol` makes first, and the
  `Yes` of the way up in `go_back()` (a move under way was given up before the question there,
  issue 2113 below). There
  a placement and a paste in hand are given up as well (`all` != 0: issue 0358's door).
  `door_gave_up_say()` says one sentence when the door's work is done. So ABORT is now reached
  from a third family of doors, in mid-move, with or without the pointer moved.
  The same hook stands before the two other walks that read the sheet back, the
  `list_hierarchy` and `hier_psprint` branches of `xschem()` (with `all` != 0: they have no
  teardown of issue 0263's kind), and before the checks of `check_and_save` (xschem.tcl:
  `xschem give_up_under_way save`, then `... said` once the save is done).
  **A trip through the hierarchy must give the move up BEFORE it leaves the sheet.** ASE-L's
  trip to the bench (`ase::with_design_current`, ase.tcl) left the sheet by a scripted
  `go_back` with `STARTMOVE` still up. From a block with an unsaved edit the bit stood over
  the bench with nothing selected and the trip died with signal 11 (the door that gets
  there is Results > `Highlight Non-Converged Nodes`; the netlist's doors are refused from
  an edited block, issue 1937, and Find refuses in mid-move); from a block with no unsaved
  edit the move was dropped silently. The trip now calls `xschem give_up_under_way` (the same
  `door_gives_up_in_hand()`) before its safety gate, whose autosave write would otherwise
  write the half-made move. And `door_gives_up_in_hand()` does not ABORT a move or copy bit
  that stands with NOTHING selected (`rebuild_selected_array()`, `lastsel == 0`): that is the
  mark of a move whose sheet has left the window or whose selection a caller parked, and
  `move_objects(ABORT)` would put the old sheet's wires into the one shown. For that state
  `xschem give_up_under_way` answers -1 (`door_in_hand_left()`), and the trip is refused
  with the engine's own sentence instead of leaving the sheet: a trip from there was the
  same crash. A placement or a paste in hand at the trip is left to the trip, as before (it
  drops it; a block that was cut comes back where it was cut from). NOT changed:
  `save_schematic()` itself, `xschem save fast` and the autosave write (they leave a thing in
  hand out and in hand: issues 1956, 1962, 2005); a wire, a line or a shape being drawn (nothing
  of it is on the sheet); a save on a sheet with no unsaved edit, which writes nothing and
  leaves the move under way. Rows: `tests/headless/test_netlist_or_save_gives_up_a_move_2028.tcl`.
- **Every door whose box can save gives a move under way up before its question (issue 2113);
  the way up gives a wire, a line or a shape begun up when the level is left (issue 2114).**
  From issue 1716 to issue 2113 these doors ENDED a live fluid drag as its release would
  (`end_live_fluid_drag()`: the block put down where the pointer was, the question then asked
  about it, and a `Yes` wrote the displaced block into the cell). Now they call
  `door_before_box()` (callback.c: the one function of every such door: the way up, the verb
  of `hierarchy_ask`, the open and the clear in place, the embedded way down, and before
  their `xschem exit` the tab menu's close and File > `Close schematic`; a typed `xschem exit`
  keeps the old rule). It is `door_gives_up_move()` and, after a move or a copy was given up,
  the teardown of a wire or a line begun with it (the command goes off, as at Escape).
  **A shape begun is dropped BEFORE the move is aborted**: `door_gives_up_in_hand()` calls
  `abort_shape_draw()` first, because `abort_operation()` runs `new_polygon(END)` ahead of
  its move arm, which stores the polygon with a `push_undo()` of the sheet in mid-move, and
  the block was then not back (Escape on the canvas did the same until issue 2205, which
  closes the polygon AFTER the move's ABORT: its bullet below).
  `door_gives_up_move()` is `door_gives_up_in_hand(what, 0)`, i.e.
  `abort_operation(0)` and so `move_objects(ABORT)` / `copy_objects(ABORT)` for a move or a
  copy with something selected, and only when that gave nothing up `end_live_fluid_drag()` (a
  move's bit with nothing selected, a placement or a paste in hand: a no-op unless a dirty
  fluid stretch is still live). The question asks only about edits made before the move; with
  none, no box comes. The doors: `go_back(confirm)` (actions.c); every question of
  `hierarchy_ask` and its two callers that look before it asks, `close_without_a_word` and
  `main_window_close` (xschem.tcl: Quit, Ctrl-q, the main window's close button on either
  road, Ctrl-w; `xschem give_up_under_way door`); `ask_new_file()` in place and
  `clear_schematic(cancel)` (their `save file?`); the embedded arm of `descend_symbol()`
  (save.c). So ABORT is now reached from a fourth family of doors, again with the button
  possibly still held (Ctrl-e, Ctrl-q or Ctrl-w in mid-drag): the release that follows finds
  no move. NOT changed, and still on the rule of issue 1716 (`end_live_fluid_drag()`), because
  their box cannot save or they ask nothing: `xschem exit` without `force` (File > `Close
  schematic`, the tab menu's `Close tab`), `destroy_window()` / `destroy_tab()` and the closing
  of the other tabs and windows at a Quit, `descend_schematic()` and the plain arm of
  `descend_symbol()`; and a script's way up (`go_back(0|2)`), which asks and gives up nothing.
  A paste in hand (also a block that was CUT and taken up again) is left to the door, as
  before: the `Yes` gives it up at its save (issue 2028; the user's answer on its Open 6).
  A wire, a line, a rectangle, a polygon or an arc begun stayed in hand across the way up
  (`go_back()` ends in an unselect that keeps `ui_state` when nothing is selected) with its
  start point on the sheet that was left: the next click stored a wire from there on the
  sheet above. `go_back(confirm)` reads what is begun FIRST (the give-up of a move takes the
  bit with it, as Escape does, and the save of a `Yes` unselects), and right before its
  `unselect_all(1)`, i.e. AFTER the question, calls `abort_wire_line_command()` or
  `abort_shape_draw()` (the gates' teardowns: rubber erased, the bit and the command mode off,
  nothing stored, no undo step; a polygon is dropped, not closed): at a Cancel, and when the
  save of a `Yes` does not happen, the level stays and nothing is given up there. With a move also under way both go before the
  question and one sentence names both. `go_back()` also notes the number of its window
  before the question and leaves nothing when another window is current after it (issue
  2116: a script made a tab while the box was up; the `Yes` then ran in that tab's context
  at its top sheet and `xctx->currsch` went below 0). `door_gave_up_say()` says each give-up
  once (kinds 5 to 9 are the wire, the line and the three shapes; a new kind goes at the end
  of its table), `door_before_box_say()` the move's and the pair's.
  **A move and a copy start their count of live steps at their own start**: `move_objects(START)`
  and `copy_objects(START)` set `x2`, `y2` to the start point. END cleared them and ABORT did
  not, so after any give-up the next move's first step was missed when the pointer went
  straight to the place of the last one (the no-motion test at the head of RUBBER). The two
  scripted seams (`xschem move_objects start`, the wire label's form) already seeded them.
  Rows: `tests/headless/test_move_given_up_at_quit_and_way_up_2113.tcl`,
  `test_wire_or_line_begun_given_up_at_way_up_2114.tcl`,
  `test_way_up_answered_after_another_tab_2116.tcl`; bands O, V and K of
  `test_drag_abort_backup_1716.tcl` hold both rules side by side.
- **A line and a shape follow the wire's rule (issue 2045).** `new_line()` notes its run in the
  SAME fields (`line_run_note()`, actions.c: each first click starts the note afresh, and
  `xctx->wire_run_what` says whose note it is), so `wire_run_step()` steps a run of line pieces
  too: it asks which of `STARTWIRE` and `STARTLINE` is set. Until issue 2115 BOTH could be set:
  `w` pressed with a line begun did not give the line up, and Shift-L with a wire begun left
  the wire's bit (the clicks went to the command pressed last, and both hung on the pointer).
  Now every arm of the wire command (`w`, the snap wire's keys, the context menu's
  `Insert wire`, `xschem wire`, `xschem wire gui`, `xschem snap_wire`) and of the line command
  (the `l` fallback, the context menu's `Insert line`, `xschem line`, `xschem line gui`, which
  is Shift-L) calls `leave_other_draw_for()` (callback.c) beside `leave_shape_draw_for()`: a
  draw of the OTHER kind that is begun goes through `abort_wire_line_command()` and one held
  sentence names it (`Wire: in-progress line abandoned`). Every gate names what went since
  then: `leave_wire_draw_for()` and the Descend pick's sentence ask `wire_line_is_line()`
  (scheduler.c) BEFORE `abort_wire_line_command()` and say `line` or `wire`. A command pressed with its own
  kind begun (the next piece of the run) is not touched, and a command of the other kind
  that only waits for its click is replaced by the arm, as before. A new arm of either
  command needs the call (rows X9, X10; `tests/headless/test_wire_and_line_give_each_other_up_2115.tcl`).
  `undo_gives_up_wire_or_waiting()` takes `STARTLINE` and a waiting `MENUSTARTLINE` as a wire.
  A rectangle, a polygon, an arc, a circle or a zoom box begun (or its command waiting for the
  first click) is given up by the gate the `undo` arm always called (`leave_shape_draw_for()`,
  callback.c, which now answers whether it gave something up), and for `u` that is then the
  whole key: before, the pop ran on and took back the edit made before. `U` with a shape begun
  is as it was (the shape goes and the step is made again). A line BEGUN and given up says
  `Undo: in-progress line abandoned` on the status line, as a shape says its word; a wire says
  none, and since issue 2206 a line command that only waits for its first click says none.
  Rows: `tests/headless/test_u_gives_up_a_line_or_a_shape_2045.tcl`.
- **A wire or line command that only RESTS or only WAITS is taken off with no word (issue
  2206).**
  `abort_wire_line_command()` answers 1 for three states: a wire or a line begun, a command
  that waits for its first click, and a command that only rests (`last_command` alone: after
  the Escape that ends a line's run, after the double click that ends a wire). The gates
  said `<Command>: in-progress line abandoned` for all three. `leave_wire_draw_for()` and
  the `descend_pick` branch (scheduler.c) now ask `wire_line_only_rests()` BEFORE the
  teardown and say nothing for the second and the third state (nothing is begun in either);
  the teardown is unchanged (the command must go off, or its next click starts a wire under
  the new command). Only a wire or a line BEGUN (`STARTWIRE`, `STARTLINE`) is named, at
  every door, `u` included. Rows:
  `tests/headless/test_resting_command_not_in_progress_2206.tcl`.
- **Escape with a move under way and a polygon begun: the move's ABORT runs first (issue
  2205).** `abort_operation()` closed the polygon first (`new_polygon(END)`: a `push_undo()`
  of the sheet as the move's live steps had it) and came to `move_objects(ABORT)` after it:
  the block was put down or the polygon lost, and the undo list held the sheet in mid-move.
  Now the close is made in the move's arm, after the ABORT and before
  `clear_orphan_gesture_bits()` (which would drop the polygon). Only a move by itself: a
  copy under way and a thing being placed keep the old order (a copy was right). The doors
  that are not Escape still DROP a polygon (`abort_shape_draw()`). Rows:
  `tests/headless/test_escape_move_then_polygon_2205.tcl`.
- **The run's note does not outlive the list it was taken on (join of issues 2007, 2045 with
  2047).** A wire or a line begun in a block stayed in hand across the way up (`go_back()`
  ends in an unselect that keeps `ui_state` when nothing is selected); since issue 2114 the
  way up a hand makes gives it up (above), and it still crosses a script's way up
  (`go_back(0|2)`). The note compares only
  the two numbers `wire_run_cur`/`wire_run_head`, and the list that `undo_park_back()`
  (save.c) gives back to the sheet above can read the same two: `wire_run_step()` then popped
  a step of the sheet above as a piece of the run below. `undo_park_back()` starts the note
  anew where it gives a list back (`wire_run_n = wire_run_top = 0`, the start at `nl_x1/nl_y1`,
  the two numbers of the list that came back), as `wire_run_step()` does for a run it cannot
  step. A list that does NOT come back is empty, and a note with a piece in it never reads an
  empty list. In the `undo` arm of `run_core()` the order is: the shape gate,
  `wire_run_step()`, `undo_gives_up_wire_or_waiting()`, `undo_gives_up_gesture()`, and only
  then `undo_park_other_level()` and `undo_park_say()` (issues 2047, 2048), so that a press
  which gives something up says nothing about the list. Rows J-1 to J-6 of the same suite.
- **A `u` that only gave something up is a comment in the session log, not `xschem undo`
  (issue 2045).** The start of a wire, a line or a shape begun by its key, of a waiting
  command and of a move or a copy taken by its key or a drag is not in the log, so the line
  given again took back an edit the session kept. The `undo` arm of `run_core()` raises
  `undo_only_gave_up` at its three returns of that kind (the shape gate,
  `undo_gives_up_wire_or_waiting()`, and `undo_gives_up_gesture()` when what hangs is a move or
  a copy alone: no paste, nothing being placed), and the `undo` arm of `core_log_action()`
  writes `# undo: what was begun is given up, no edit is taken back`. A paste and a thing
  being placed keep `xschem undo` (their start can be in the log: a command). The start is
  not in the log whichever door of a hand begins the gesture: a pick of the menu bar that
  only begins one (Tools > `Insert wire`, `Insert line` ..., Edit > `Move objects`, View >
  `Zoom box`) writes no line (`menu_pick_begins_gesture`, action_registry.tcl), as the key,
  the context menu and the toolbar write none; before, the menu's `xschem line gui` given
  again left a command waiting for ever and the next `xschem undo` of the log only let it
  go. Only a line typed in the Command window is still written as typed. Rows G and G-menu
  of the same suite, by replay, under `--logdir`.
- **The session log's line of a move says whether the move took the wires on its pins (issue
  2225).** `end_move_copy_logged()` (callback.c) writes the word `stretch` after `kissing`
  when two things hold BEFORE the END: the move's own note `xctx->move_took_wires` (the
  window's; set by the doors of callback.c that call `select_attached_nets()` and the START
  in one step: the click that picks an object up after the Cadence `m`, `m` with a
  selection, the plain drag, and the other profile's `m` with `enable_stretch`, its stretch
  drag, and Ctrl-m / Ctrl-Shift-M with `infix_interface` on), and the engine's mark
  `xctx->stretch_select`, which the END's passes read. The one-shot arm of `xschem
  move_objects` runs `select_attached_nets()` for that word before its START. Before, the
  line was `move_objects dx dy kissing` and its replay moved the selection without its
  follow-set: wires went, the labels on their far ends stayed. **The mark alone is not the
  record of "this move took its wires"**: a stretch door pressed with nothing selected raises
  it and then waits for its click (until issue 2357 that click picked the object up without
  a follow-set; since then it takes the wires and sets the note itself, §9). Until issue 2285 nothing took it down when a stretch move that waited for
  its click was given up, and the END of the NEXT move still read it; now the give-up takes
  it down (landmine 21). The note is taken down at the END and
  at the next press or key that finds no move under way (`callback()`). A NEW door that
  begins a move right after `select_attached_nets()` sets the note, or its line is a rigid
  move's. Rows P of `tests/headless/test_log_pickup_and_clicks_2225.tcl`, by replay, under
  `--logdir` (P16 and P17 are the two cases of the mark alone).
- **A door that replaces the sheet in the window gives up what is in hand (issue 1996).**
  `give_up_in_hand()` (callback.c) is called by `ask_new_file()` and `clear_schematic()`, by
  the in-place road of the dispatcher's `load` branch (not at its `-nodraw` / `-noundoreset`
  passing loads), by its `reload` branch and by the reload key, after the door's questions
  are answered and before the old sheet is taken down. It is `abort_operation()` after
  `abort_shape_draw()` (a polygon begun is dropped, not closed and stored), run until no wire
  or line command is left on. `save()` calls it too, before the write, at the `Yes` of a door
  that asks `save file?` (a symbol in hand was written into the file). So ABORT is now also
  reached from a load and from that save; a wire begun
  (`STARTWIRE`) no longer survives into another sheet, nor does a selection rectangle being
  dragged (`STARTSELECT`). The ways down and up, a new tab and a new window do not call it
  themselves (the way up has lines of its own for a move, a copy, a wire, a line and a
  shape: issues 2113 and 2114 above); the way down into an embedded symbol reaches it through `save()` when its
  `save file?` is answered `Yes`. Rows: `tests/headless/test_in_hand_given_up_when_sheet_replaced_1996.tcl`.
- **The lines of a press with a modifier, and what a click's line carries (issues 2249, 2250).**
  `handle_button_press()` skips its unselect for Shift AND for Ctrl, so the press's line carries
  `add` for both (`select_at_add`, read by `select_object()`) WHEN SOMETHING WAS SELECTED AT THE
  PRESS (an object or a pin); with nothing selected the line is the plain one, which lets go in
  a replay whatever the session let go without a line: a Ctrl drag of an object that was
  not selected moves it WITH the selection, and a replay must too. A Ctrl click with no drag
  goes to the launcher's road of `handle_button_release()` (ABORT of the armed move,
  `unselect_all`, the object selected alone, `launcher()`, which takes it off again): the two
  places there call `launcher_logged()`, which writes `xschem select <kind> <n> clear` when the
  one object is gone from the selection. The number is read AFTER the ABORT and before
  `launcher()`, with no END in between (landmine 20 does not reach it). And every click's line
  (at the arrow's place, or at the snap point where the crosshair stands for the pointer) ends
  with `-pick <d>`, the view's pick distance
  (`view_pick_dist()`, findnet.c), which the command gives to `find_closest_obj()` for its one
  look (`set_pick_dist()`): a new door that calls `find_closest_obj()` between the command's
  two `set_pick_dist()` calls would read the given distance. Nothing of the wire passes is
  touched. Rows: `tests/headless/test_ctrl_press_line_2249.tcl`,
  `tests/headless/test_click_line_pick_distance_2250.tcl`.
- **A selection rectangle's line is proved on the live marks (issue 2251).** The three places
  of `handle_motion_notify()` that begin a rectangle note the selection first
  (`rect_line_begin()`), and the release (`handle_button_release()`, after `select_rect(END)`)
  calls `rect_line_end()`: it saves the marks of every object (`sel_marks_walk()`, select.c),
  carries the command of the line out on the marks as they stood before the rectangle
  (`select_inside()` or `select_touch()`, with the figures as the line prints them), compares,
  and PUTS THE SESSION'S MARKS BACK, with `xctx->first_sel`. Between the save and the put-back
  the `.sel` fields are not the session's: nothing there may read them for an edit, and a new
  field that rides with a selected object (as `selected_point[]` of a polygon does) must be
  taken into the walk. The band of a pick mode (`xctx->nl_probe`) has no line. Rows:
  `tests/headless/test_rectangle_line_2251.tcl`.
- **Which of the press's two wire arms takes a wire's end is ONE function's answer (issue
  2330): `press_wire_end()` (callback.c).** `handle_button_press()` asks it once and then calls
  `grab_free_wire_vertex()` (fluid editing, no Shift and no Ctrl, a FREE end) and
  `add_wire_from_wire()` (every other end of a wire that is not selected: the stock gesture;
  a click leaves the wire in hand with `cadence_compat` or `persistent_command` on, and with
  both off the release gives it up) in the order they always had; the dashed hover outline asks
  the same function (`hover_press_wire_end()`), so it is a box on the END where a wire would
  be begun and stays on the wire where the end is grabbed. The geometry has one spelling each:
  `wire_end_on()` (the snap point exactly on an end) and `wire_handle_at()` (the grab's handle
  about an end, read at `action_pos()`; `edit_wire_point()` asks it too). A free end whose
  handle the arrow is outside of (no crosshair standing for the pointer, zoomed in) is still
  TRIED by the grab, which selects the wire and hands the press on to the stock gesture: the
  answer `PRESS_END_TRY` keeps that road as it was, select and unselect included. A new arm
  between the pin test and these two, or a new condition in either, goes INTO
  `press_wire_end()`, or the outline lies again. Nothing of move.c, of the follow set or of a
  pass is touched. Rows: `tests/headless/test_hover_wire_end_2330.tcl` (band N holds the
  press as it was, band W walks outline against click, row T1 holds the one call).
- Tip/edge grabs (`grab_free_wire_vertex`, `try_grab_shape_point`) bypass
  `select_attached_nets` → **no** `stretch_select`, no fluid pipeline, no verdict at the END.
  **So a wire's end is grabbed by itself only where it is FREE (issue 2427)**: where a plain
  drag takes the wires along (`cadence_compat` or `enable_stretch`), `edit_wire_point()` says no
  for an end on a pin or on another wire, and the press on the selected wire goes on to the armed
  drag of the whole wire (kissing 2, `select_attached_nets()`, its line in the session log).
  Before, that end was pulled off the pin with no word. Where a plain drag leaves the wires
  behind, the end is grabbed as before and `end_shape_point_edit()` says that it came off, asked
  of the nets after the END (`wire_on_net_of_place()`: with orthogonal wiring a leg of the wire
  can stay on the pin). Rows: `tests/headless/test_wire_end_on_a_terminal_2427.tcl`.
- Mid-drag transforms: ALT-R = `ROTATE|ROTATELOCAL` (callback.c:5100), Shift-R = `ROTATE`,
  ALT-F/Shift-F flips — they only accumulate `move_rot/move_flip`; nothing bakes until
  END/commit_now.

### 2.2 Follow set (`select_attached_nets`, select.c:1579-1689)
Sets `stretch_select=1` (the master gate); snapshots `fluid_startsel_wires` (count of
user-selected wires BEFORE grabbing — the user-vs-tool ownership discriminator) and
`fluid_startsel_id[]` (session-stable ids, issues 0091/0093); marks follow wires
SELECTED1/SELECTED2 by `endpoint_near` (cadsnap/2) to moving pins / selected-wire ends;
snapshots grabbed endpoint coords into `stretch_grabbed_xy` (consumed by
`remove_move_orphan_wires`; **retaken at MOVED coords by mid-gesture regrabs** — unusable
for pristine-anchor reasoning, move.c:2904-2907; use `fluid_start_endpoint_at`/
`fluid_start_deg_at` instead).

**The free ends of before the move (issue 2326).** Behind those points, in the same list,
`select_attached_nets()` notes the ones that hang FREE at the press: an end on no pin of any
instance and on no other wire (`touch()` over every other wire, `endpoint_near` at cadsnap/2
over every pin: the two tests `remove_move_orphan_wires()` makes after the move).
`stretch_grabbed_nfree` counts them; they are the points `[stretch_grabbed_n,
stretch_grabbed_n + stretch_grabbed_nfree)` of `stretch_grabbed_xy`, so they are freed with
it and no free site knows of them. Unlike the grabbed points this note IS pristine: it is
taken at the press only, and the regrab between the two legs (`select_attached_nodraw`)
carries it over as it is (also when that regrab grabs no wire). Each read of it stands
behind a test that the list is there: `remove_move_orphan_wires()` behind a hit of
`coord_was_grabbed()` (an empty list has no hit), and that regrab's own arm of
`select_attached_nets()` behind its test of the pointer (every free sets it NULL). A new
reader must keep that order: the count is not reset where the list is freed (issue 2326,
Limits). Two edges of the note, both in that issue's Limits: a wire that only the regrab
takes (the first leg put a pin on its end) has no entry in it, so its free end is not
protected; and the note guards this pass only (risk §11.19).

**What a wire-driven grab means downstream (issue 1740).** The WIRE arm above grabs every
endpoint coincident with an end of a whole-selected wire, with no through-run skip (that skip
is the ELEMENT arm's). Until 1740 those followers were laid by `place_moved_wire()`'s generic
L, whose orientation `recompute_orthogonal_manhattanline()` picks by the LONGER component:
for a follower perpendicular to the dragged wire that is drag distance against follower
length, so the bar under a T moved on a long drag and stayed on a short one (0014's result
held only for short drags), and a corner was carried on a long drag and overshot on a short
one (0092). `fluid_place_wire_junctions()` (§3 step 3b, §4) now decides those two shapes by
shape, and since issue 1741 two more: W is a HALF of a run with one perpendicular wire on
the joint, and W is a half of a run THROUGH a fixed pin. A follower shape it does not plan
(a corner on a pin, anything diagonal, any drag with a rotation) still takes the length rule.

**The selection after ABORT (issue 1741).** `move_objects(ABORT)` takes the grabbed followers
out of the selection, by
`fluid_startsel_id`. It only takes wires OUT (the user's own keep the state they have: a wire
held by one end stays held by one end), where END's ownership normalize also makes the user's
wires whole. Before that, Escape in mid-drag left every follower selected; a plain click hid
it, because the Cadence release collapses the selection to the clicked object. A new ABORT
path must keep the clean-up BEFORE the lines that free `fluid_startsel_id`. The REFUSE block
of the END verdict restores a snapshot taken after the grab, so it needs the same clean-up;
it runs after the ids were freed and works from a copy (`ref_uid`) taken just before.

**The way back, and the trials of a refusal (issue 2428).** `xctx->move_back` keeps the sheet of
before a move that took wires along (END, accept arm: the enforcement snapshot is handed over, or
one is taken where there is none, fluid editing off included), what was picked, the way gone since
and `modify_seq` with `cur_undo_ptr`. `move_back_start()` arms it at the next START only if
nothing was declared, undone or redone since, the pick is the same and the sheet still has the print
(`move_back_print()`: objects, ids, places, properties, the pins of the symbols in use) it was left with;
the print is asked again where the set is home. A door that changes the sheet and tells nobody is
so seen without being known. The pick is the USER's (`move_pick_note()`): wire ends on the pins of
picked devices, which an END without fluid editing leaves selected, are not in it. A move that left
an object of the pick where it was keeps nothing (`move_back_all_moved()`); a live step or an END whose
total brings the set home (`move_back_is_home()`) takes the kept places and wires
(`sheet_back_apply()`) in place of the whole pipeline. So a pass sees no such move, and
release == stepwise holds because both ask the same. Texts, properties and symbols are never taken
from the kept sheet. `clear_schematic()` and the end of a window drop it.
After a refusal `move_advice()` runs further moves by `move_trial()`: `move_objects()` calls itself
from its own END with `has_x` 0, no draw, a dummy `push_undo`, `modify_hold`, the trace and the
case off, and puts back the sheet, the four id counters, the undo triple, the START notes and the
`fluid_last_move_*` answers. `drag_elements` is down in a trial: with it up, the END of a button's
drag returns before it reads the distance it was given. State added to a gesture that outlives its END belongs in that list.
The turn, the flip and the pivot of the refused move go with the trial (`trial_turn`), and every trial is
asked for first (`trial_time()`, `fluid_trial_seconds`).

**A run through a moved pin, by the door that adds no wire (issue 2394).** The ELEMENT arm's
through-run skip (`wire_through_tap_arm()`) is the armed doors' alone, because only they put a
short wire at the pin in exchange (`connect_by_kissing()`). The door that takes the wires
along and adds none (`stretch_select` with `connect_by_kissing` 0) therefore takes BOTH halves
of the run by their ends at the pin, and the END lays each half as a corner of its own (the
run is bent where the corners fall that way: that is this door's nature, and stays). With
`autotrim_wires` 0 a run is one record with no end at the pin (§1.5), nothing is taken, and a
move off the run's line is refused for a pin off its net. The fault was at the END's ladder
(§3): a bus tap moved ONE grid across its bus, so that its other pin stands on the bus's
line, has no corner of either half that keeps the tap's two pins apart; both orthogonal
attempts are rolled back, the rigid relay keeps the nets and is ACCEPTED, and
`fluid_manhattanize_relay_diagonals()` finds no corner to put in its place either (0107
keeps the diagonal then). Two slanted halves that meet at the pin, a chevron, were saved and
nothing was said; the armed doors refuse the same move (their short wire would join the
tap's pins). Now `move_objects(END)` reads the result right after that pass (`relay_slant`):
TWO wires that the move slanted (`fluid_wire_made_slanted()`: the same wire by its id,
straight in the START wire set, or a wire the move made; a wire the user drew slanted and
the move carries or stretches is not one) and that meet end to end, after a relay, in a move
of that door (`enf_nokiss`), with orthogonal wiring; and the verdict refuses on it as it
refuses a short (sheet, selection, undo list and modified flag as the START found them). The
sentence is `fluid_move_said()`'s fifth (`a wire would be left slanted in two pieces`), said
only where nothing else refuses the move; its ending names what is made at that place (two
grids, one grid the other way, a move along the wire: each followed on the taps of the
example sheets) and not the move without its wires, which takes the tap off its bus with no
word. What it does NOT read, on purpose, in a move with no turn and no flip: ONE slanted
wire. The half of a run slanted at a T by the short piece at a moved pin comes through the
same relay, and a row of issue 2390's suite (`F2390-M7`) holds a device on a T's end moved
along as made: that fault has its own cure in the pass that makes the piece.
**A move that turned or flipped is not read** (`enf_turned`: `move_rot`, `move_flip`; one
device or several, in place or made during a move; the block's gate is `!enf_turned`).
Devices whose pins stand ON one run, at a wire's end, at a corner or at a T's stem, turned
or flipped together, and one device turned or mirrored: where the pins change places along
a wire both orthogonal attempts are rolled back, the relay is accepted and step 13 leaves
what it cannot lay straight; the move is made with those slanted wires, the nets kept, and
nothing is said. No sentence names a way that lays every such turn straight, and a turn in
hand is an everyday move: a straight route after a turn is an open point of the issue.
`fluid_wire_made_slanted()` also answers 0 for a wire that lies whole on a wire that was
slanted at the START (a piece of a wire the user drew slanted, cut where a pin came to
stand on it: the cut gives the piece a new id, and two such pieces meet at a pin between
them, which is the shape the reading asks for).
**What the reading found is published as the older findings are**: one line on stderr
(`fluid_editing INVARIANT (P4): ...`, by `dbg(0, ...)` in the verdict) and
`fluid_last_move_net_change` 3 where no net changed (1 and 2 come first), with the refusal
on and off; so a session with no window and a script read the refusal (§3 step 14).
Edges, all in the issue's Limits: with `fluid_enforce_invariants` 0 there is no snapshot to
go back to and the relay is kept; for a move with no turn the armed doors' kept relays are
not read; a route that lifts the run around the moved device is laid by no door. Making
this door leave the run and put the short wire itself, as the armed doors do, is not the
cure: measured, it refuses moves that are made today (the device's other pin in the short
wire's way, where today's two corners go round it) and changes the saved sheet in a large
part of the probe's moves; the patch, records and figures are with the receipt.

### 2.3 START snapshots (`fluid_snapshot_partition`, move.c:2262)
Four snapshots, all position-indexed by an instance×pin walk that must be replicated
byte-identically in every consumer (§7.5):
- `fluid_snap_pinnet[]` — strdup'd per-pin net names (P2/device-merge checks).
- `fluid_snap_id[]` — canonical name partition (rename-immune; `fluid_build_partition`).
- `fluid_start_wire[]` — normalized span+lab set (novelty scoping, issue 0088), and each wire's net and
  which of its ends are held (issue 1819).
- `fluid_geo_snap_id[]` — **geometric** partition via `fluid_loop_partition` (issue 0104;
  the name partition merges disjoint same-name islands like GND/VDD and misses
  spice_ignore wires).
Plus the Phase-II full-geometry snapshot `xctx->fluid_reroute_snap` (an undo slot taken
after kissing) + the 4 session-stable id counters.

### 2.4 RUBBER live-commit protocol (move.c:6112-6139)
Fluid stretch: each snap step = `fluid_reroute_restore()` (full `mem_restore_slot` back to
pristine + restore ui_state + **4 id counters** for deterministic tool-wire ids +
`rebuild_selected_array` + `movelastsel=lastsel`) then set `commit_now=1` and fall through
the shared END commit with the TOTAL delta. Release==stepwise by construction. Rotation is
re-applied from pristine each step, never incrementally. `set_modify` deliberately not
called mid-drag. ABORT and real END both roll dirty geometry back to pristine before
pop/push_undo.

### 2.5 Transform math
`ROTATION(rot,flip,pivotx,pivoty,x,y,rx,ry)` (xschem.h:386): **flip first, then rotate**,
about pivot. Pivot = grab snap `xctx->x1/y1` for rigid rotate; per-object origin for
rotatelocal; **rotatelocal + partial follow wire needs the owning instance's origin**,
found by scanning selected instances' pristine pins (move.c:6382-6403, issue 0100).
Commit rule: only SELECTED endpoints get ROTATION+delta; the anchored endpoint stays at
its **pristine** coordinate (move.c:6404-6419) — this is *the* stale-anchor source (§8,
class C). **Instances commit AFTER wires** (move.c:6754-6775): during the wire pass
`get_inst_pin_coord` returns PRE-move coords; every helper must add ROTATION/delta itself
(relied on at move.c:2194, 4760). Pre-move lookup under rotation uses the hand-down
statics `fluid_stretch_premove_x/y` (valid for exactly one `place_moved_wire` call); the
inverse-ROTATION fallback assumes the global pivot and is wrong under rotatelocal.

---

## 3. Master END pipeline (`move_objects`, `(what&END)||commit_now`, move.c:6154-7137)

**A move is ended only by END or ABORT, never by a deselect.** `unselect_all()` zeroes
`ui_state` wholesale when something is selected, and a move under way always has something
selected: an unselect in mid-gesture leaves the half-made move on the sheet (the device where
the pointer was, the short wires of `connect_by_kissing()`, the live fluid steps), and this
pipeline (its checks, its refusal, its declaration) never runs for it. A door that drops the
selection to place something alone therefore gives the gesture up FIRST: `placed_alone()`
(callback.c; the `t` key, the context menu's `Insert text`, the screen grab) calls
`abort_operation(0)` while `STARTMOVE|STARTCOPY` is set, then unselects (issue 2006; rows E, F, D
of `tests/headless/test_text_placed_alone_2006.tcl`). `merge_file()` unselects too, for the
copy it brings: since issue 2286 it calls `leave_move_copy_for()` first (landmine 22). **A
symbol taken in hand does the same since issue 2410**: `xschem place_symbol` (scheduler.c) and
`start_place_symbol()` (callback.c) call `leave_move_copy_for("Insert symbol")` after their
other gates, because `place_symbol()` unselects. Before, every door that ends in that verb (a
key of the Cadence key file, the Create Instance form's arming, a script) left the block of a
move under way where the pointer was, with no undo step and the sheet not marked, and the
gesture's snapshot leaked (`fluid_gesture_arm() re-armed`); rows `N2410-M1` to `M6` of
`tests/headless/test_noconn_key_2410.tcl`; row `N2410-M9` holds the stock Insert key.
**The other things taken in hand lost the block the same way, by measure with real keys, and
give the move up by the same call since that issue's last pass**: the net label's arm
(`place_net_label()` in actions.c: word `Pin` at the keys of the pins, `Net label` at the key
of a net label; `xschem net_label`), the Add Pin form's arming in a schematic and its twin in a
symbol view (scheduler.c, word `Add Pin`), the Add Wire Label form's arming (word `Add Wire
Label`) and `xschem add_graph` (word `Add graph`); rows `N2410-M10` and `N2410-M11`. Each
call stands after the door's older gates and before the thing is in hand, so a placement or a
paste that rides the move's bit is left to them; a form that issues its `-place` at every key
says the sentence once, and nothing with no move under way (row `N2410-M12`). **Which doors give a move up, then**: the drawing commands (issue 2259), a
paste and a merged file (issue 2286), the key of a text (`placed_alone()`, issue 2006), a
symbol, a pin, a net label, a graph (issue 2410). A copy under way loses nothing at any of
them (it changes nothing until it is put down) and is given up with the same sentence. NOT
measured: Add image and the `place_text` verb called by a script in mid-move. With
the button still held, the release
that follows finds no move and does nothing, as after `u` in mid-drag.
(A grabbed END or POINT is the exception: `shape_point_selected` stays up through the ABORT, so
the release still reaches `end_shape_point_edit()`. Every arm then only marks its object
again and runs no END, issue 2237: `shape_point_end_or_give_up()` and the wire arm find no
`STARTMOVE` and zero deltas. Landmine 20.)

Outer scaffold: `for(attempt=0..2)` × `for(leg=0..nlegs-1)`.
- `leg_snap` P2 safety net armed on **four** branches (all fluid+stretch+ortho):
  diagonal decomposition (nlegs=2, rot-free, `fluid_startsel_wires==0`, issue 0081);
  rotated/flipped stretch (0102); pure-axis tool-owned-only (0109); **mixed-selection
  rot-free** (`fluid_startsel_wires>0`, nlegs=1, hardening B2 — closes the 0093-D2 hole).
  The X-then-Y decomposition and the push-through slide stay tool-owned-only (their gates
  are unchanged); the mixed arm only VERIFIES. **A gesture outside these arms commits
  sight-unseen** (`if(!leg_snapped) break`) — with B2 the only rot-free stretch left
  unarmed is a zero-delta one (no motion, cannot short). Caveat: arming a mixed drag makes
  the ladder RUN, but a pure-axis collinear plow has a degenerate relay it cannot repair —
  that residue is REFUSED by the B3 enforcement gate, not fixed here (risk §11.2).
- Attempts: 0 = normal (push-through slide on); 1 = single-pass ortho diagonal;
  2 = rigid diagonal relay (`leg_ortho=0`, `manhattan_lines=0`, `diag_relay=1`).
  Verdict per attempt: `prepare_netlist_structs(0)` + `fluid_partition_changed()==0`
  accepts; attempt-2-still-dirty restores attempt-1's result from `alt_snap`
  (**zero/nonzero only — partition-diff counts are cascade-sensitive, never compare
  magnitudes**, move.c:7012-7034). An attempt in which a pass was kept from undoing the user's
  own landing of a bare pin (issue 1824, `fluid_g.land_held`) is accepted when the partition is
  START's plus the landings (`fluid_at_landing()`).

Ordered passes per leg (gates in brackets):

```
 1. pre-commit: dirty rollback + push_undo (END only)
 2. update_symbol_bboxes
 3. compute_wire_slide + fluid_slide_push_through      [ortho, pure-axis, rot-free]
 3b. fluid_place_wire_junctions                         [fluid+stretch, ortho, rot-free, attempt 0;
    issue 1740] writes BOTH endpoints of each wire the USER dragged and of the wires at its two
    ends (ANCHOR / CARRY, §4); the WIRE case of step 4 skips every wire it wrote
    (`fluid_junction_placed`). Wires it gives no plan go through step 4 unchanged.
    Two consumers of `fluid_g.junc_wrote` (set when it wrote, cleared at each attempt top):
    `fluid_collapse_axis_overshoot_stub` (step 9f) returns at once, because the only tail it
    could find is one the drag made on purpose and its shove would move the BAR to that
    tail's tip; and the attempt verdict keeps the attempt-0 result aside (`j_snap`, `j_part`)
    when it changed the pin partition. If attempt 1 (generic route) changes the partition to
    the SAME vector, the change is the user's (a wire end dropped on a pin) and `j_snap`
    takes `alt_snap`'s place as the result kept when the relay is not clean either.
 4. per-object commit loop: WIRE→place_moved_wire (elbow: hazards>future>P6),
    0102 axis-degenerate relay bend; then ELEMENT commit (AFTER wires!)
 5. fluid_shove_connected_wire                          [fluid+stretch, rot==flip==0]
    fluid_reroute_around_obstacles                      [same]
    fluid_offset_foreign_pin_landing                    [same + pure-axis delta]
 6. check_collapsing_objects
 7. maintain_wire_segments | trim_wires                 [autotrim | stretch]
 8. remove_move_orphan_wires                            [stretch]
    (it answers a count and says nothing, issue 2326: the END says the sentence once, in
    its accept arm, with the count of the attempt that is kept: `orph`, put aside with
    `j_snap`/`alt_snap` as `orph_j`/`orph_alt`. It leaves a wire whose free end was free
    at the press: section 2.2. The count is this pass's alone. Step 13 took such a wire
    after an accepted relay and had no count to give; since the second part of issue 2326 it
    leaves it, §11.19)
 9. END cleanup cluster [!commit_now, fluid+stretch+leg_ortho+final leg;
    rotfree = rot==0&&flip==0] — as of Track D (D3) driven by the pass table
    `fluid_end_passes[]` (move.c, after manhattanize): array order = execution order;
    gate bits END_ONLY|ORTHO|FINAL_LEG|ROTFREE_ONLY|ROTATED_ONLY|NEEDS_RIPPED|
    SETS_RIPPED|MANUAL_SITE replace the inline `if(!rotfree)`/`if(ripped)` checks
    (ROTATED_ONLY = the old `if(!rotfree)`); ripup's int return threads via SETS_RIPPED.
    The driver fltraces `pass <name>: run` per firing. insert_exit_stubs (step 10) and
    manhattanize (step 13) are MANUAL_SITE entries — cataloged for order/contract,
    still called at their own sites (different gate sets: the stub pass is NOT END-only
    and fires for wire_exit_stub without fluid; manhattanize is per-gesture):
    a. fluid_ripup_foreign_pin_short  (+ fluid_jog_pin_off_backbone)   → ripped
    b. fluid_prune_shorting_anchor_tails
    c. fluid_remove_redundant_loops
    d. if(!rotfree) fluid_prune_anchor_tails            ← must precede (e), 0110
    e. fluid_straighten_reversals                        (0111 reschedule inside)
    f. fluid_collapse_axis_overshoot_stub
    g. if(ripped) fluid_prune_novel_orphan_stub
10. insert_exit_stubs + check_collapsing_objects        [rot==flip==0, final leg]
    ← INVARIANT: after all straighteners; nothing jog-collapsing after it (0111)
11. unselect_partial_sel_wires; ownership normalize (0091/0093 by id)
12. if(nlegs==2 && leg==0) move_regrab_follow_set
—— per gesture, after the attempt loop ——
13. fluid_manhattanize_relay_diagonals                  [accepted relay only —
    that path had leg_ortho==0 and SKIPPED steps 5-10 entirely]
13b. fluid_shove_body_crossing_backbone                 [0132 §11.9c/§11.9d; the COMPLEMENTARY path:
    !diag_relay accepted pure-ortho, rot-free, startsel==0 — BODY-driven shove of an engulfed
    same-net perpendicular backbone. Gate (§11.9d): same-net copper strictly INSIDE the body
    along-span by > 1 grid — a pin MID-run (copper both sides) OR a ONE-SIDED inward feed (pin on
    the run's END, diving through the body); a clean escape feed ≤1 grid inside declines. Runs
    LIVE on every RUBBER step AND the real END (§11.9d: the body shoves its own copper on the
    slightest drag, like the pin-driven shove, not only at release) — on CLEAN post-attempt-ladder
    geometry; mem-snapshot + dual partition verify, exact revert. release==stepwise-safe: each
    RUBBER step + END restore-to-pristine and re-derive, so the shove never accumulates. Do NOT
    resite into the shared commit block — THAT dirty-state siting bred phantom merges (issue doc)]
14. END finalizers: clear stretch state (exactly once — per-leg clearing = UAF),
    fluid_check_move_invariants → ROLLBACK-OR-REFUSE on a residual P2 short/dev-merge when
    `fluid_enforce_invariants` (hardening B3): restore the `enf_snap` pristine snapshot (taken at
    push_undo), drop the undo push, ciw_echo, skip set_modify; else set_modify, draw.
    Since issue 2352 the same refusal on a NET CHANGE that is not the user's own
    (`fluid_nets_changed()`: a pin off the net it was on, or two nets joined that the move
    itself, with no router, did not put together), and for a move whose press put short wires
    at its pins (`xctx->kissing`) too: its snapshot is taken at the same place with no push
    (the press pushed), and a refusal takes out the press's own short wires (no others: a
    wire or a line of no length that the sheet held stays, also one on a pin of the moved
    device; the press's are told by the wire ids it stamped) and puts the undo list back by
    the press's own note. Where the move is MADE, the same place says a drawn wire that
    the move took (`fluid_lost_free_ends()`: a free end of the START with no wire on it
    now; `fluid_last_move_lost_ends`; two sentences, nothing refused). Asked of an ARMED move (`connect_by_kissing`): the plain
    drag, the key that takes the wires along armed, the line the session log writes for
    them. Since issue 2355 asked of the move that takes the wires along UNARMED too
    (`xctx->stretch_select` with `connect_by_kissing` 0: Control-M, the Edit menu's "Move
    objects stretching attached wires", a typed `xschem move_objects dx dy stretch`), with
    the one change that gesture makes by itself left out of the question
    (`fluid_own_partition()`, §9); its refusal's sentence ends with what works by that door.
    Since issue 2360 that one change is SAID where the move is made (`fluid_own_parted()`,
    `fluid_parted_said()`: the pins that the change left on another net; one
    line in the Command window that names the first pin and the number, the short one in
    the status line; `fluid_last_move_pins_left`, 0 at a refusal). The line ends with the
    one thing that keeps the pin on its net, a plain drag after an Undo (it lays the wire,
    `connect_by_kissing()`), or with `Undo brings it back` where a plain drag is not that
    move: the move turned or flipped what was picked, or the keys are not the Cadence
    ones and a drag there moves nothing or leaves the wires. A no-connect marker's pin
    is no company: a pin that parts from it alone is not counted, and the marker's own
    pin never is. The verdict and the passes that lay or remove copper are not touched
    by it.
    Only where the grab ran on a selection (`xctx->stretch_grab_sel`, written by
    `select_attached_nets()`). A door of that move pressed with nothing picked waits for
    its click, and since issue 2357 the click runs the grab on what it picks
    (`check_menu_start_commands()`), so that move is asked too. The count of changed pins (`fluid_last_move_disconnects`) is still
    only published; the verdict is `fluid_last_move_net_change`: 0, 1 a pin off its net, 2 a
    join, and since issue 2394 3 where no net changed and the kept relay left a wire slanted
    (§2.2), so that it is not 0 after any move the END refuses for the nets or for a slanted
    wire (a refusal for a short alone reads `fluid_last_move_violations` or
    `fluid_last_move_dev_merges`, as before).
```

Hard ordering edges (all documented in-code, all discovered by bugs):
- ripup **first**: straighten pass-2 is the designated pruner of ripup's orphaned riser
  tails (move.c:3912-3913, 6862).
- de-short (a,b) before aesthetics (c,e,f): aesthetic passes verify against *pass entry* —
  an unfixed short entering them is **frozen in as the invariant they preserve**.
- trim/orphan before loops (c): needs deduped geometry.
- anchor-tails (d) before straighten (e): a dangling tail holds the jog endpoint at
  degree 2, masking the staircase (0110).
- straighten (e) before exit stubs (10); the reverse antagonism (collapse-onto-pin →
  re-jog) is solved *inside* straighten by the 0111 pin-landing reschedule (far-target
  first, else collapse to pin+grid×normal, skip if already there).
- orphan-stub (g) after straighten: its target only becomes prunable once straighten
  deletes the riser it was joined to.
- manhattanize (13) last: the relay path skipped everything; it self-gates on
  partition-clean entry and carries its own stale-feed prune. That prune goes on from the far
  end of the stub it took out last (issue 2429): copper hung on that stub now ends free there,
  at a place that was no START junction (a corner laid new, or the old place of a turned
  device's pin), and the START-degree gate alone left it. A free end the user drew stays: a
  place with START degree 1 and no pin at the START is never taken.

---

## 4. Pass catalog (one line each; full details in the issue docs)

| pass (move.c) | bred by | scope gates | transform | verify |
|---|---|---|---|---|
| `place_moved_wire` elbow flip :1173 | Ph-III/0085 | partial-sel, snapshot present | pick less-hazardous L (BRIDGE/MOVPIN/FPIN/STRAY/SPANLOSS via `fluid_ml_hazards` :4709) | severity compare only |
| P6 bias `fluid_p6_bias_ml` :2179 | P6 | many declines (see :2183-2215) | prefer along-normal exit L | veto-based |
| `fluid_place_wire_junctions` (`fj_classify_end`, `fj_carry_ok`, `fj_verify`) | **1740** | wires in `fluid_startsel_id` (the user's own), whole-selected, axis-aligned; per END of such a wire: no moving pin there, every other wire there a plain follower grabbed at that point | **ANCHOR** (two perpendicular followers forming a straight run, a fixed pin and one wire continuing the dragged one allowed with them; or a corner wire that cannot be carried): the followers keep their line, the shared point moves by the drag's component ALONG that line, the dragged wire stretches. **CARRY** (one perpendicular follower, nothing else, no pin; far end free or met only by one or two stationary wires parallel to the dragged one; no pin and no other wire's end on it): the follower goes with the dragged wire's end and the wires at its far end have that endpoint moved. Endpoints are written directly: no elbow, no jog, nothing for an END pass to tidy, so it holds on named nets | whole plan before any write: axis kept and no endpoint with two targets; nothing stationary (pin, end of an unplanned wire) left off the copper; no NEW bbox or exact contact with stationary other-net copper (union of old spans and the rigid translation grandfathered). A pin a reshaped wire would newly land on fails the plan too. Contact with other-net copper is `fluid_seg_exact_touch` only: a plain crossing must NOT fail the plan (it did in the first build, and every drag across another net lost its plan). Fail: retry without CARRY, then with straight runs only (corners left to `place_moved_wire`), then no plan. Attempt 0 only (`fluid_g.junction_on`), so the leg_snap ladder rolls a partition change back to the old placement, except the same-vector case of §3 step 3b. A follower that is whole-selected without being the user's (grabbed at both ends: the bar piece between two dragged pillars) counts as a half of a run only when the plan targets BOTH its ends. **Issue 1741, two more shapes, both where ONE wire continues the dragged wire W past its end and must stay put:** HALF (one perpendicular wire P on the joint: W's end keeps to P's line, P is grown at the joint or at its far end so that it holds both the joint and W's end) and THROUGH (a fixed pin on the joint: the point wire `connect_by_kissing()` minted there is stretched into the link). Kept at every level. Without them the other half was carried on a long drag, and for THROUGH `fluid_collapse_axis_overshoot_stub` then TRIMMED the dragged wire itself (it is not prot[]-gated; §8 rule 8c). **Two more rules (1741 review):** the dragged wire never leaves the plan with no length, nor turned round at a HALF/THROUGH end (a bare far end stops one grid short, anything else fails the plan); and **level 3, HOLD**: when levels 0 to 2 fail for a wire with a HALF/THROUGH end, `fj_freeze_wire` targets every grabbed endpoint at its two ends to its own place, so the generic placement never runs for that shape. `fluid_g.junc_frozen == 2` (the held wires are the whole drag) makes the END verdict take the REFUSE branch: no undo step, flag as it was |
| `fluid_slide_push_through` :1456 | 0109/0112 | pure-axis, pin dragged past anchor | promote stub+legs to translate | future-hazard + NEW-foreign-wire-contact decline (0112: bbox touch, pre-existing pair contact grandfathered — the leg_snap verify is label-blind and cannot catch these) |
| `fluid_shove_connected_wire` :5709 | shove decision | pure-axis, rot-free | shove perpendicular stub/riser | partition |
| `fluid_reroute_around_obstacles` :5148 | 0083 | one moving-pin endpoint, straddle detected | 3-leg detour outside body, outward row search | 9 guards/candidate, declines to baseline |
| `fluid_offset_foreign_pin_landing` :5467 | 0083 | pure-axis leg | V-H-V offset solder joint | partition |
| `fluid_ripup_foreign_pin_short` :3918 | 0094/0098/0105 | device pin-pair merge, axis-aligned pair only | slide whole backbone / jog around pin | restore-START (name); **1824: a commit that would part the user's own landing is taken back, `fluid_landing_stays()` — asked by all three rows here** |
| `fluid_jog_pin_off_backbone` :3769 | 0098/0106 | called from ripup only | gap + 3-seg bump ±1 grid, 0106 gap expansion | restore-START; 1824 |
| `fluid_prune_shorting_anchor_tails` :3682 | 0104 | novel-span, no-pin free end, live deg≥1 | delete-only, greedy, commit only at full restore | restore-START (**geometric**); 1824 |
| `fluid_remove_redundant_loops` :2761 | 0088 | chord + clean interior + novelty commit gate; START-cycle decline | delete-only fixpoint | preserve-entry (geometric) |
| `fluid_prune_anchor_tails` :3577 | 0103 | **only !rotfree**; deg-0 free end at pristine junction | delete-only | preserve-entry |
| `fluid_straighten_reversals` :3093 | 0089/0090/0096/0110/0111/**0137**/**0138** | novel-SPAN, deg==1 corners, not prot[], no explicit lab. **0137: ALSO admits a non-novel jog that is a moved-pin escape-stub OVERSHOOT (`fluid_jog_is_moved_pin_escape_overshoot`: same-side reversal, nearer neighbour on a MOVED pin, stub >1 grid, rot==flip==0) — min-copper compaction of the push-only pipeline's un-reclaimed retreat slack; the verified 0111 pin-landing slide then compacts it to the 1-grid escape.** **0138: the escape-overshoot admits EXPLICIT (named) nets too (buses excluded) — the slide is a same-net inward shorten the partition/foreign verify keeps rename-safe; the pass-1 explicit-lab skip is bypassed ONLY for a verified overshoot. Adds an OUTWARD SEARCH (pin+1,+2,… nearest verifying row, ≤8) so a sibling holding the 1-grid row (after_41: TRIANG at y=130) pushes the other net one grid out (CTRL1 y=140), and a mandatory BODY GUARD on every overshoot slide (else a named trunk shoved clear of a device — 0136 — gets pulled back THROUGH it).** | slide jog (near→far; 0111 pin-landing reschedule + 0138 outward search), tail retract | preserve-entry + foreign-merge + (0138) body guard |
| `fluid_collapse_axis_overshoot_stub` :3362 | 0092 | brand-new dangle (START-deg==0); **deliberately not prot[]-gated**; **1825: not where `fluid_users_part()` finds the user's own free end on the stub (then only what is past it is cut), and no trim of a stub with a wire the user dragged whole on it** | shove riser or trim stub | preserve-entry |
| `fluid_prune_novel_orphan_stub` :4085 | 0094-tail | `if(ripped)` only; free-end START-deg==0; **1825: not a wire of the user's (`fluid_wire_is_users`), nor a stub with a free end on it that the drag carried** | retract/delete | preserve-entry |
| `insert_exit_stubs` :1816 | P3 / 0132 / **0135 D2** / **1823** / **2390** / **2393** | rot-free, one wire exactly on pin; **2390, 2393: a wire that goes on in the leg's own line at the leg's far end is never dragged sideways. At a BARE JOINT (every wire that ends there lies ACROSS the normal) the pass declines before anything is searched or slid (`FLTRACE exitstub: DECLINE ... a bare joint in the leg's line`). At a T whose stem leaves the far end along the normal, the slide's way, at least as far as the slide, the leg is slid ALONE and the stem is CUT at the leg's new end (`... the leg is slid alone, wire N is cut ...`); at a T with no such stem it declines (`DECLINE ... a T in the leg's line`). With no wire across the normal there (a plain corner; a wire slanted as drawn) every end at the corner is dragged as before. 2393: the leg is followed over pins of devices that MOVE (`run[]`, up to `EXIT_STUB_RUN_MAX` pieces) and the whole run is slid; a moving pin that was on the fed pin's net at START ends the run and nothing is pulled off it (`ownfar`, `DECLINE ... the leg's far end is on a moving pin of the leg's own net`); where the run's far end cannot be taken along it is cut one grid beyond the last moving pin and tied by a piece one slide long. Every place where that puts a wire END or new copper is asked first (`exit_stub_point_on_foreign()`, `exit_stub_pin_on_piece()`, the foreign-lab guard): the slid places of the moving pins, the slid line (a pin), the cut point, the tie; a place that is not clean is not taken, the cut is tried further along (`EXIT_STUB_CUT_MAX`), then the next distance; none clean, or a run of more pieces than `run[]` holds: nothing is slid at that pin (with `fluid_enforce_invariants` 0: the leg alone as before the run was followed, `exit_stub_drag_corner()`). 2393: where the leg, its run and every wire at the far end are wires the user selected and the move carried whole (`fluid_wire_rode_whole()`), nothing is slid: a rigid move changes no wire's shape (§7 item 24);** **1823: not a leg of a wire the drag carries whole that the user's own move put on a net it was not on; 1824: not a wire that stays, of a net a landing is held on (`fluid_leg_was_landed()`)** | slide the perpendicular pin-incident leg out along the escape normal + fill the pin gap with a stub. **DISTANCE: normally 1 grid; 0135 D2 — when the CURRENT feed leg grazes/crosses the moved instance's OWN pin-inclusive body (`graze`), OUTWARD-SEARCH `d=1..6` for the nearest row that clears the body AND shorts no foreign net (walks a grazing whole-TRANSLATED feed off its body edge — the two-leg/diagonal decomposition pure-translates a `SELECTED`-whole feed so the elbow/P6 layer never re-orients it, after_39 REF)** | **0132: DECLINE if stub/leg threads the own PIN-INCLUSIVE body (`fluid_seg_crosses_sel_body`, escape-normal exempt) — guards the `get_pin_escape_normal` text-inflated-bbox mis-pick on corner pins. 0134: DECLINE if the slid stub/leg touches a DIFFERENT-net-label wire (`fluid_seg_touches_foreign_lab`). 0135 D2 search per-distance: own-body-cross → continue; STATIONARY-body cross → BREAK/decline (local beautifier never detours a feed past another device — this is what stops R18's grazing feed from flinging 8 grids past C12 in the 0090 staircase); foreign short → continue (try a farther row → walks REF past LED's row). NON-grazing keeps `dmax==1` → byte-identical. NO partition snapshot: the slide never disconnects by construction (pin gap stubbed, corner + its wires dragged together); the foreign-lab guard is the short guard (as 0134); `mem_restore_slot` `unselect_all`s and would strip the pin loop's `.sel`. Unlabeled-foreign gap pre-existing/shared with 0134, B3-backstopped** |
| `fluid_manhattanize_relay_diagonals` :4214 (`fluid_try_reanchor` :4188) | 0107/0108/0130/0133/0132 | accepted relay, entry partition-clean | re-anchor to live same-net copper (**0132: body-aware — reject a candidate whose leg crosses a moved body**), else `fluid_manh_route` (body-free L/Z/escaped-stub route around the PIN-INCLUSIVE body, else body-crossing, else keep diagonal); stale-feed prune; **then `fluid_reroute_body_crossing_feeds` (0132)**. **2326: a diagonal that is the first wire of a run the user left free (`fluid_run_is_users_free`) is not re-anchored: its far end is no anchor, and `fluid_manh_route` shapes it from the pin to that end** | restore-START per candidate; blind to a run with no pin on it, hence the 2326 guard |
| `fluid_reroute_body_crossing_feeds` / `_delete_body_crossing_copper` / `_wire_end_on_moved_pin` / `_nearest_outside_body_anchor` / `_net_crosses_sel_body` :4520+ | 0132 (§11.9e P-D) | body dropped on its OWN copper: a moved pin's net crosses the body (2nd incremental drag) | re-route the pin feed to nearest same-net vertex OUTSIDE the union body box (`fluid_manh_route`), then verified-delete the redundant through-body backbone — **deletes even NAMED copper** when the pin partition is provably unchanged without it (§11.1 crack). **§11.9e: NEVER delete a wire whose endpoint is on a moved pin (`fluid_wire_end_on_moved_pin`) — that is the pin's own lead; when the pin sits inside the pin-inclusive box its lead MUST cross the box, and the partition-verify is fooled by a transient relay weld a later prune removes → the delete would orphan the pin (after_37 REF-net-drop)**. **2326: the feed is the FIRST wire at the pin, and a wire the user drew comes before the lead the relay adds for a label on the pin; a run the user left free is not laid anew to an anchor that is no place of its own (the next wire at the pin that is no such run is the feed, or the pin has none), and the delete never takes a wire of such a run (`fluid_run_is_users_free`)** | `fluid_manh_route` partition-verify + per-delete restore-START + moved-pin-lead protect + the 2326 guard for copper with no pin on it |
| `fluid_manh_route` / `_manh_commit_path` / `_manh_pushpath` :4498 | 0133 | manhattanize per relay diagonal | enumerate L / Z (grid channels) / escaped-stub L/Z, index-sort by (len,legs), commit first body-free (pref0) else any (pref1) | partition-verify + exact revert per candidate |
| `fluid_shove_body_crossing_backbone` :6790 | 0132 §11.9c/§11.9d/**§11.9f**/**0135 D1** | LIVE every RUBBER step + real END on the `!diag_relay` pure-ortho path; **ALSO END-only on the `diag_relay` path (§11.9f) — invoked twice, once per axis, by scoping `xctx->delta[xy]` to a single axis (the internal pure-axis gate would else decline a diagonal); delta is read ONLY at that gate**, rot-free, startsel==0; **0135 D1 ESCAPE-SIDE gate (:7074): DECLINE when the moved pin's lead escape normal has a component ALONG the shove axis OPPOSING the relocation dir (`dirpos`) — the per-axis SPOOF makes `dirpos` mis-model a pin whose real escape is on the OTHER axis, so the rebuild lands the backbone one grid past the FAR body edge and drags the feed THROUGH the body (after_39 REF's horizontal feed shoved south to ct=100). Legit perp-backbone shoves have escape ⊥ shove-axis (en=0) → untouched**; owning inst ≥2 pins (1-pin symbols straddle the pin — CRITICAL over-fire, review wf_cff67bed); pin column strictly in OWN body; same-net perp copper strictly INSIDE the body along-span by **> 1 grid** (§11.9d: covers a pin MID-run *and* a ONE-SIDED inward feed with the pin on the run's END; excludes a clean escape feed leaving the body within a grid — the TRIANG +y exit); no pin on run; EVERY wire endpoint on run = plain same-net axis corner else DECLINE (bus/diag/foreign); new backbone welds no foreign copper, crosses no other moved / stationary body | BODY-driven shove: collapse run to pin, rebuild ONE backbone 1 grid past OWN body edge (not union — fling guard) spanning [pin..corners] (dead overhang dropped), translate attachments (pin-row overlap dedup), re-feed via jog; may reshape NAMED copper (§11.1 crack #2, prop copied) | mem-snapshot + restore-START name AND preserve-entry geometric, exact revert |
| `fluid_shove_jog_separated_trunk` :7326 | **0136** (after_40); **0139** (after_42) | per-axis END on BOTH diag_relay + pure-ortho sites (same per-axis spoof as the shove); rot-free, startsel==0. The COMPLEMENT of the pin-incident shove: a body-threading same-net backbone NOT incident to any moved pin (one JOG off the pin column — the delta didn't align pin.col with trunk.col; after_35 aligned them → pin-incident shove fired instead). Gates: **PRE-EXISTING span** (`!fluid_wire_is_novel_span` — never a fresh reroute detour leg, wireedit_36 case j; **0139: OR `fluid_wire_pretracked_shrink` — re-admit a novel-span wire that is collinear INSIDE a start footprint AND has an endpoint on a MOVED pin's column, i.e. a pre-existing trunk a SECOND gesture merely SHRANK as its end tracked the pin (after_42 LED crossbar x2 90→80); a genuine detour leg is neither**); **LOAD-BEARING bridge** (dooming the run via `fluid_loop_partition` doomed-mask must change the pin partition — never a redundant user-ring/loop edge the body merely overlaps, wireedit_45 U/T; **0139: pin-partition is BLIND to a SINGLE-PIN net (after_42 `#net1` = LED pin + dead-end rail) → WIRE-level cut-edge fallback: flood touch-connectivity with the run doomed, a genuine bridge disconnects its attachments; a ring keeps them reachable via its other arc → still redundant**); **FOLLOW net** (a moved pin carries the node — only own copper, §11.1); no moved pin on run (shove's job), no fixed pin on run; attachments all plain same-net axis thin wires | TRANSLATE (not collapse): shift the run to `ct` = 1 grid past the crossed body edge (side the attachments lean toward first, then the other; body-free side wins — CTRL1 x=140→170), move each attachment's near end to ct. **0139: STEP `ct` grid-by-grid FURTHER out (bounded 12) when a NEIGHBOUR net's copper occupies the one-grid line (after_42: REF `#net2` crossbar straighten parked at y=−170, so `#net1` → y=−180); a BODY block still fails the side. The resulting rail mid-span crossing of the neighbour shares no endpoint → benign near-miss (0136 defect 2), verify-clean.** No new wires (named rail reshaped, never renamed) | body-free precheck (sel+stationary body, foreign-weld) THEN mem-snapshot + DOUBLE partition-verify (restore-START name AND preserve-entry geometric), exact revert |
| `fluid_inst_body_box` / `_seg_crosses_sel_body` / `_union_sel_body_box` :4415 | 0130/0133 | manhattanize route pick | **PIN-INCLUSIVE** box = symbol no-text bbox (`sym->minx..maxy` rotated, spans all pins; excludes @name text); strict-interior crossing over SELECTED bodies WITH escape-normal exemption (box-centre dominant axis, NOT get_pin_escape_normal) | pure geometric (no verify) |
| `fluid_nets_changed` (asked by `fluid_check_move_invariants`, the END gate; no pass: it lays nothing) | **2352** | a fluid stretch END (armed with `connect_by_kissing`, or since issue 2355 unarmed with `stretch_select` and `stretch_grab_sel`: then against `fluid_g.own_id`); joins not asked for a selection turned in place | none: answers 1 (a pin off its net) or 2 (a join that is not the move's own), and the END refuses on it | START partition (name) against now; the joins against `fluid_user_joins(1)` |

Dangling-tail candidacy exists in **4 variants with deliberately different START-degree
thresholds** — that split IS the domain contract (0103 deg-0 vs 0104 deg≥1, stated at
move.c:3671-3672). Don't "unify" them without preserving the domains.

---

## 5. Verify-direction taxonomy (get this wrong and you ship or freeze corruption)

- **Preserve-pass-entry** (geometric `fluid_loop_partition` base-vs-now): loops(0088),
  straighten, overshoot(0092), anchor-tails(0103), novel-orphan-stub, manhattanize prune.
  Semantics: "my cleanup must not change connectivity from what I found."
- **Restore-START, name-based** (`fluid_partition_changed()==0` vs `fluid_snap_id`):
  ripup, jog, manhattanize core, the attempt-ladder verdict. Semantics: "the gesture as a
  whole must end where it started." Inherits the same-name-island blindness.
- **Restore-START, geometric** (`fluid_part_diff_pairs==0` vs `fluid_geo_snap_id`):
  prune_shorting_anchor_tails only (0104). Needed when same-name islands exist.
- Never compare across models (0104 lesson). Never trust diff *counts*, only zero/nonzero.
- Foreign-copper (pin-less labeled net) blindness of all pin-indexed partitions is patched
  by ad-hoc guards in three inconsistent flavors: reach-set (`fluid_slide_merges_foreign`
  :3044 + 2 inline copies) vs node-string (`fluid_seg_welds_foreign` :4163, needs fresh
  prepare). Prefer reach-set (no staleness/UAF exposure) for new code.

## 6. Scope-gate vocabularies (who may touch a wire)

- **Novelty** ×3: `fluid_wire_is_novel` (span+lab; 0088 commit gate only),
  `fluid_wire_is_novel_span` (span-only, lab-independent — the straightener's primary
  gate; a `#netN` renumber must not read as novel, move.c:2447-2453), and the implicit
  id-counter-reset trick. Known weakness: trim split/weld launders spans (risk §11.11).
- **Ownership** `prot[]`: flood from `fluid_startsel_id` (`fluid_mark_user_protected`
  :3076) — "selection wins" per touch-component. Deliberately NOT used by overshoot
  (0092) and absent from novel-orphan-stub. **prot[] must be realloc'd+refilled per
  fixpoint iteration** — trim grows `xctx->wires` mid-pass (move.c:3105-3110).
- **Explicit label** `fluid_wire_explicit_lab` :2471 (**not** `is_auto_net_name()` — i.e. not
  a literal `#net<digits>` — or contains `[`/`:`) = universal hard decline (except loops'
  own sole-carrier logic :2719-2735). Note this makes **every named rail and every bus a
  repair blackout** (risk §11.1). The test was `lab[0] != '#'` until issue 0162: a
  user-authored `lab=#foo` failed it and every de-shorter treated the user's net as tool
  copper. The H2 sole-carrier guard in `fluid_loop_eligible` carries the same swap. Since issue
  1824 the unnamed net of a landing that a de-shorter was kept from undoing counts as explicit
  too, for the rest of that attempt (`fluid_net_was_landed()`): its names are compared as of the
  last `prepare_netlist_structs()`, so a pass that takes a change back must have the nets re-read.
- **The user's own copper after the move** (issue 1825). Every novelty test asks what was at a place
  BEFORE the drag. A wire dragged whole is at a new place, so its free end passes for a tail the drag
  left, and its span for copper the drag made. `fluid_users_part()` carries each START end the way the
  commit's WIRE case does and says whether a stub has the user's own end on it;
  `fluid_wire_is_users()` says whether a wire is, or lies where, a wire the user dragged whole. It is
  what seeds `prot[]`: the id alone is lost when a trim merges the user's wire into another one, or
  splits it (the new piece gets a new id). A pass that removes copper has to ask one of the two.
- **A run the user left free** (issue 2326, its second part): `fluid_run_is_users_free(k, jx, jy, ...)`.
  All the copper that is reached from wire k without going through the joint (jx,jy), a moved pin
  or an end of the wire that is asked about: it may bend and branch; it does not come back to the
  joint (a ring at a pin is not this); no pin of any device stands on it, asked along each wire
  AS IT LIES AFTER THE RELAY and not only at its ends (a pin that stood on the inside of a wire
  as it was drawn, a wire label, is not on the diagonal the relay made of that wire: such a run
  is taken for one the user left free and kept, with the label on it); and each end of it that
  stands on nothing now was a free end of the user's at the START (`fluid_end_was_users_free()`):
  an end that did not move has START degree 1 where it stands (`fluid_start_deg_at()`); an end
  that the selection took along (the user selected the wire with its device) stands where the
  START has nothing, and is asked at the place it left (`fluid_start_end_moved()`, the mark
  `fluid_users_part()` reads). Drawn work that was not dragged, or that was dragged whole with
  its device: the two tests above do not know the first. It carries no connection, so every
  pin-indexed verify is blind to its loss (the same
  blindness as for pin-less labelled copper, §5). The three places of step 13 that lay a wire anew
  or delete one ask it. An end with START degree 2 or more that the move left over is a tail of the
  move and is not this. Copper of a net that is named only by a wire's own `lab` (no label symbol
  anywhere on it) and ends free cannot be told from it and is left alone too: the safe side.
- **START-degree thresholds** — see pass catalog note.

## 7. Landmines checklist (walk before ANY move.c change)

1. `xctx->manhattan_lines` is a global mutated per-wire inside `place_moved_wire` and
   forced 0 for the relay attempt (restored :7070) — code in between sees the override.
2. Instances commit after wires (§2.4). Reordering breaks ~8 helpers silently.
3. Re-fetch `wire`/`line` aliases after every restore/storeobject (UAF history).
4. `movelastsel = lastsel` re-sync ritual at 5 sites — all defending the dce0bea6
   symbol_bbox heap overflow. Any new restore path must repeat it (plus ui_state +
   4 id counters + `rebuild_selected_array`).
5. Snapshot index alignment: the instance×pin walk (skip ptr<0; label-skip rule differs
   by consumer — intentional) must match `fluid_snapshot_partition` byte-identically;
   guarded only by pin-count bailouts, which **silently disable all fluid safety**.
6. Tolerance split: `point_near_pin`/`fluid_pin_on_seg` = cadsnap/2; `fluid_moving_pin_normal`
   / manhattanize pin test = exact `==` (deliberate, must match `insert_exit_stubs`).
   A sub-grid pin passes the tolerant test and fails the exact one — silent fall-through.
7. Known predicate drift (fix opportunistically): `fluid_deg_at` :2479 and
   `fluid_is_chord` :2600 **lack the degenerate-wire skip** their siblings carry;
   cadsnap fallback 10.0 (:3779) vs 1.0 (:3228).
8. `stretch_select`/`stretch_grabbed_xy`/`fluid_startsel_*` freed exactly once at real
   END/ABORT — folding into the per-step commit = UAF on step 2. (And, with NO move under
   way, where a stretch door that only waited is given up: `stretch_wait_given_up()`,
   landmine 21. It returns at once while `STARTMOVE|STARTCOPY` is up. The zero-delta return
   of END calls it too, after its bit is down, and then frees what it already freed: the
   frees below the call are no-ops on NULL, keep them; landmine 12, issue 2304.)
9. File-scope statics as hidden parameters with validity windows: `fluid_stretch_premove_*`
   (one place_moved_wire call), `fluid_leg_future_dx/dy` (one leg), `fluid_slide_pushthrough_on`
   (one attempt), doom watermarks. An early return inside the attempt loop can leak them.
   **As of Track D (D1/D2) these + the four START snapshots are fields of the one file-scope
   `Fluid_gesture fluid_g` (armed at START by `fluid_gesture_arm`, freed at END/ABORT/clear by
   `fluid_gesture_free`); each field carries its validity-window comment. The early-return leaks
   above are byte-identically harmless — every watermark is re-written before its next read, and
   `n >= watermark` is equal for -1 and 0 over wire indices ≥ 0 — but stay tidy when adding fields.**
10. `leg_snap`/`alt_snap` stack slots must be memset before `mem_snapshot_alloc`.
11. All fluid helpers fail-safe to no-op when `fluid_snap_pinnet==NULL` — a gesture that
    skipped the snapshot silently degrades to naive routing (log-only backstop only).
12. Zero-delta early-out of `move_objects()` END: it tested deltas only and was
    transform-blind (risk §11.8), and skipped kissing cleanup. (The kissing cleanup is done
    there since issue 1976: `kiss_take_back()`, section 2.1. Since issue 2304, part 3a, the
    return also asks `move_rot` and `move_flip`: a drag that was turned or flipped in its
    middle is no drag that ends where it began and goes on to the END, wherever it is let
    go; its mirror in `end_move_copy_logged()` (callback.c) asks the same, so the turn has
    its undo step and its line, `xschem move_objects 0 0 <rot> <flip> ...`. The return of
    `copy_objects()` END still asks the distance alone: a turned copy let go where it began
    makes no copy on top of its original. That return now takes the turn back as the ABORT
    arm does (the preview erased, `move_rot` and `move_flip` zeroed,
    `update_symbol_bboxes(0, 0)`): before, the original kept the box of the turned preview
    and answered no click where it is drawn. `handle_button_release()` (callback.c) has
    three tests that take a release with no pointer motion for a click (the plain click, the
    Ctrl click of a launcher, the END's own); each asks `move_rot` and `move_flip` too, so a
    press that was turned with the button held and never moved is ended, not aborted,
    whichever of Shift and the button is let go first.)
    **Since issue 2304 it gives back the wire ends the press took.** The press of a drag
    that takes wires (the two arms of `handle_button_press()`, callback.c, that call
    `select_attached_nets()`: the Cadence drag, the other keys' drag with `enable_stretch`)
    marks the wires on the pins by an end. The END's tail and the ABORT take them out again;
    this return skipped both and left them selected: drawn, counted in the status line, and
    at the NEXT move counted as the user's own wires (`fluid_startsel_wires`), which that
    move's END then left selected whole, so that the Delete key took the wires with the
    device. The return now calls `stretch_wait_given_up(0)` (select.c, landmine 21) right
    after it takes `STARTMOVE` down (the function answers 0 while the bit is up): every wire
    the press's grab changed gets the state it had before the press, by the record
    `select_attached_nets()` keeps. That is the rule of a wait given up, not the ABORT's and
    not the END tail's: a wire the user held by ONE end is held by that end again (the END
    tail would make it whole), and it holds with fluid editing off too (the fluid ABORT's
    rule is behind `fluid_editing`). When a wire's state changed the return sets
    `xctx->movelastsel = xctx->lastsel` (the function makes the selection list anew) and
    draws the window again: without the redraw the wire ends stay drawn selected until the
    next redraw (rows P2 and P3 of the suite below were red on a build without it).
    The live fluid steps are rolled back above the return (`fluid_reroute_restore()`), so
    the wires are the ones the record names. A drag that took no wires (Ctrl, Shift, the
    settings the binary starts with) records nothing and the call does nothing. The test
    is still only for a drag (a move by `m` put down where it was taken runs the whole END,
    landmine 20 (a)) and, since part 3a, only for a drag with no turn left in it.
    **Who reaches an END of a held drag (issue 2304, part 3a).** Only the release of the
    left button. `handle_button_release()` (callback.c) ended the drag at the release of ANY
    button, so a wheel notch (a press and a release of button 4 or 5), the middle or the
    right button put the device down in mid-drag. `held_drag()` now sends another button's
    release back before the END (the middle button's pan still ends there), and
    `handle_button_press()` lets through only the wheel with no modifier, Shift or Ctrl and
    the plain middle button. A KEY in the middle of a held drag gives the drag up before it
    does its work (`held_drag_key()`: `abort_operation()`'s road, so the ABORT's rules for
    the wire ends hold), unless it is the drag's own (a modifier, Escape, `u`, the redo, the
    turn and flip keys, `h` and `v`, an action of the binding table that moves the view). After such a give-up
    `xctx->drag_given_up` stands until the button is let go: no selection rectangle on the
    way, and that release is nothing. Where that release never comes (a box the key raised
    took it), the next press of the left button takes the mark down, in
    `handle_button_press()` BEFORE a graph takes the press: after it, the graph's own
    release was swallowed. A wire's end or a shape's point dragged by itself
    (`xctx->shape_point_selected`, no `drag_elements`) is NOT under these rules: its release
    is the one that runs `end_shape_point_edit()`, which takes the half selection of the end
    down, so a key's give-up there needs that cleanup too (issue 2304, Limits).
    **A held drag whose release is carried out for another tab or window (issue 2318).**
    Code of the program can bring another tab or schematic window to the front while the
    button is down; `callback()` then carries the release out for THAT window, and the
    drag's own END never runs: the drag's tab kept a move under way with no button down,
    and the next click there put the device down. Every release of the left button now
    notes each OTHER context that holds such a drag, or a selection box
    (`held_drag_release_elsewhere()`, the mark `xctx->drag_let_go_elsewhere`), and that
    context gives the drag up before it carries out the designer's next press, release or
    pointer step in it (`held_drag_let_go_watch()`, beside `stretch_wait_watch()`): by
    `door_gives_up_in_hand()`, so the ABORT's rules for the wire ends hold; a box is taken
    down as `escape_terminal()` takes one down (the unselect box that its key puts up,
    `DESEL_AREA`, stands with no button by design and is passed over). The watch takes
    `drag_elements` down with
    the note, also where a door or a key gave the move up first: left up, the next move by
    its key was a held drag for a wheel notch, whose release put it down. The release
    itself takes `drag_elements` down in every OTHER context that holds it with no move or
    copy under way (a drag given up by Escape, `u` or a door while its button was down,
    the button then let go elsewhere): left up there, a move by its key was a held drag
    that a click in another window noted. Where a box of the program took the release
    in the drag's own tab, the watch takes that mark down at the context's next press,
    release, pointer step or key whose state shows the left button up; with the button
    still down the mark stays (the pointer draws no selection rectangle then), except at a
    key bound through `key_binding`, whose state never holds the button's bit (issue
    2318's Limits). A KEY sets no
    give-up off: the key itself goes on after the watch, and with the move gone `u` took
    back the edit made before the drag and a turn key turned the device in place. A key
    as the first step back is a key in the middle of a held drag (`held_drag_key()`), and
    the note comes down at the next press, release or pointer step, or at a key press
    that finds no move, copy or box left (so a move that key takes in hand is no held
    drag). Not inside `switch_tab()` or `switch_window()`: the program's own code visits
    another context and
    returns while a button is down, and a drag still held goes on after it; and the ABORT
    draws, which needs its own window in front. Rows:
    `tests/headless/test_held_drag_given_up_when_let_go_elsewhere_2318.tcl`.
    **The selection file of a copy (`sel_file`, `.selection.sch` in the user's
    configuration folder).** `copy_objects()` START writes it (`save_selection(1)`): a
    second window takes the copy from it, and `handle_enter_notify()` pastes it into a
    window with nothing selected. The END removes it, and since issue 2304 the ABORT does
    too: left behind by a copy given up with the selection kept, it came back as a paste in
    hand as soon as nothing was selected and the pointer entered the drawing area (a copy
    given up, then the Delete key: the deleted device on the pointer). The file is the one
    sign the windows share, so the give-up reaches them all: a second window that took the
    copy up and holds it in hand gives it up at its next Enter (`handle_enter_notify()`,
    the arm of a paste whose file is gone; its sheet whole), and a copy of its own under
    way in another window ends the same way, as both already did when an END removed the
    file. Rows of
    `tests/headless/test_mid_drag_other_button_turn_or_key_2304.tcl`. The pass that removes wires after a
    move is never reached by a zero-distance END; until issue 2326 it had said its sentence
    at the live steps on the way out all the same, for a wire the roll-back above then
    brought back. Since issue 2326 the pass says nothing (the END's accept arm does, once),
    so a drag out and back says nothing, and a wire drawn from the pin to a free end is not
    removed by the pass on the way either (section 2.2). Rows of
    `tests/headless/test_drag_out_and_back_gives_wire_ends_back_2304.tcl` and
    `tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl`.
13. **The label rider set (`xctx->label_ride`, `wire_label_ride.md` S1) has TWO site constraints,
    both silent when broken.** (a) `label_ride_apply()` must sit between the last geometry mutation
    and the `move_rot=move_flip=0; x1=y1=deltax=deltay=0.;` pair — it is the first statement after
    `xctx->ui_state &= ~STARTMERGE;`. Four lines later, beside `pin_views_reconcile_after_move()`,
    it reads zeroed gesture state and becomes a no-op **that still looks correct on an unrotated
    pure translate**. (b) `label_ride_free()` must run AFTER the apply, not beside
    `my_free(&xctx->fluid_startsel_id)` a few lines above it, which would destroy the riders first.
    Owner resolution is likewise two mandatory steps — resolve the id, then `touch()`-verify, else
    geometrically re-find the collinear wire through the START anchor: `wire_store_split` keeps the
    source id on the TAIL, so an id-only lookup binds to the wrong half (spec §11 B, §14.8). And
    the resolved wire must then be grown into its collinear RUN — under autotrim a label sits at a
    split point where TWO wires contain its anchor, so binding to one makes the result depend on
    `xctx->wire[]` order (§14.4). Anything that consumes a captured owner id has all three
    obligations.
14. **A net label pin is not a segment boundary (`wire_label_ride.md` S2), and the two guards that
    say so are a matched pair with ASYMMETRIC symptoms.** `break_wires_at_attach_points()` skips
    `inst_is_netlabel()` and `any_inst_pin_at(x, y, skip_labels)` skips it too, both behind
    `label_splits_wires` (default 0). Relaxing only the merge is loudly visible (two abutting
    halves at a label never weld — a permanent fragment). Relaxing only the splitter is **not**:
    `maintain_wire_segments()` splits and welds inside one call, so `xschem get wires` looks right
    while every edit churns `set_modify(1)`. The witness for that direction is a label at a wire
    **CROSSING**, where four endpoints make `end1/end2` non-zero, the merge is refused before
    `any_inst_pin_at()` is consulted, and the split becomes permanent — plus the §4.4 short.
    `label_splits_wires` must keep its **own** gate: `trim_wires`' `split_active`
    (`autotrim_wires`, cached once) exists for spec D2 byte-stability, and folding the two makes
    the escape hatch stop switching while every default-path test stays green (spec §15.1–15.2).
15. **Removing manufactured endpoint coincidence removes rescues you did not know keyed on it.**
    The S2 mask removal (§9, P1 label strand) is the worked example: the split placed a mid-span
    label on a wire endpoint, and *both* `connect_by_kissing()`'s wire-endpoint tether and
    `select_attached_nets()`' `endpoint_near` ELEMENT arm fired only because of that coincidence.
    Before deleting any geometry-manufacturing pass, grep for consumers of the coincidence it
    manufactures, not just for callers of the pass.
16. **The net-label RIDER SET has TWO arms whose selection predicate is INVERTED, and one shared
    resolver (`wire_label_ride.md` S3).** `label_ride_capture()` walks the instances once: a label
    with `inst[].sel` SET is a LEASH rider (the label is being dragged, gated on
    `connect_by_kissing`), a label with it CLEAR is a RIDE rider (its copper is being dragged, gated
    on `label_ride`). Getting either backwards is silent. Owner resolution is
    `label_ride_owner_at(wid, net, anchor, direction)` / `label_ride_run_at(...)` — parameterised, NOT
    duplicated, because the two modes ask the SAME question about different anchors and LEASH's
    DECLINE condition ("the owner no longer holds the START anchor") is RIDE's entry condition.
    RIDE additionally requires that nothing STATIONARY still holds the anchor
    (`label_ride_anchor_held()`): a label at an L-corner or a crossing whose copper only partly
    moves must stay put, or the ride strands it off the half that stayed. RIDE places the label by
    target-pin → rot/flip bake → **solve for the origin via `get_inst_pin_coord()`**, never
    translate-then-rotate (an off-origin pin travels ~28 units under a 90° rotate), and never by
    accumulating a delta — which is also why a duplicate rider is a no-op on a rigid translate and
    the `sel` guard's real content is ROTATELOCAL and partially-selected owners, not a "2× delta".
    **The re-find asks for the NET too** (issue 1831): a collinear wire through a point can be another
    net's, and the label named it. `ride_net_start()` keeps, with the first rider, which device pins and
    which wires were on which geometric net; `ride_net_is()` answers for a wire as it is now. Anything else
    that finds a wire for a label by geometry has the same obligation. A label whose wire is not found, and
    whose old place is not on its net any more, goes to the nearest copper of it (`label_ride_lost()`).
    The apply now has TWO call sites: the END one (landmine 13 above, unchanged) and a live one
    gated on `commit_now` at the tail of the shared commit block. The END call cannot be hoisted to
    the live site — it must also precede the refuse block — and the live call must not free the
    rider set.

18. **`fluid_g.junc_placed` is keyed by wire INDEX and lives for one commit loop (issue 1740).**
    `fluid_place_wire_junctions()` builds it on pristine geometry right before the loop;
    `place_moved_wire()` only appends, so the indices hold until the loop ends, and the first
    trim after it invalidates them. It is cleared at the top of every leg and after the attempt
    loop. Never read it from an END pass. The pass itself reads `wire[].sel` as START left it
    (it runs after `compute_wire_slide()`, which may promote), and decides scope by wire **id**
    (`fluid_startsel_id`), never by index: a live step restores the whole wire array.

19. **A gesture that pushes undo when it STARTS must give the push back when it is given up
    (issues 1976, 1977).** The kissed press, the paste (`merge_file()`), a symbol, a text, the
    three pin/label forms, a graph, an image and a screen grab all push before the user has done
    anything (a graph and an image did not push at all until the second pass: a thing put down
    had no step). Each notes the list first
    (`undo_gesture_note(kind)`), and its teardown (`kiss_take_back()`, `abort_pending_merge()`,
    `abort_placement_preview()`) takes the push back only while `undo_gesture_holds(kind)`: one
    push since the note and nothing else. A teardown that deletes with `delete(1)` instead leaves
    a step that holds the thing that was given up, and `u` puts it on the sheet. A placement's
    note dies with its stamp (`clear_placement_preview()`), so a thing put down keeps its step.
    A new arm that pushes: note before the push, or its Escape leaves a step.
    **A paste declares nothing until it is put down (issue 2005).** `merge_file()` holds its
    `set_modify(1)` while the copy is in hand (`xctx->modify_hold`), `abort_pending_merge()`
    holds the declaration of its delete while nobody else declared an edit since the arm
    (`seq == xctx->merge_modify_seq`), and the accept arm of `move_objects(END)` declares the
    edit of the put-down. The paste takes the creator's note (`placement_creates()`), so
    `in_hand_begin()` (save.c) leaves the copy out of a write that leaves the sheet. A teardown
    that restores the flag or removes the autosave file after a paste is wrong now: nothing
    was declared, so there is nothing to put back.
    A paste in hand is always selected, so a bare `unselect_all()` drops `STARTMERGE` and
    leaves the copy on the sheet (ungated on purpose, issues 0123, 0262): that copy is declared
    at the entry of the next `callback()` (`declare_paste_left_in_place()`, on the note
    `xctx->merge_undeclared`), never inside `unselect_all()` (nor at the `unselect_all` verb:
    the form's way down unselects and descends in one step, and the copy must stay out of
    that write), whose bracketed callers put
    `ui_state` back. `set_modify()` takes the note off when it clears the flag with no paste
    in hand: a save unselects, writes the sheet with that copy and comes there.
    **A paste that is the CUT of this sheet is the exception** (`clipboard_cut_note()` at the
    three doors of a cut, `clipboard_holds_this_cut()` in `merge_file()`, `xctx->merge_is_cut`):
    the block lives nowhere but in the clipboard, which the next Ctrl-c of any xschem writes
    over, so it is declared at Ctrl-v and written while it hangs, and `abort_pending_merge()`
    restores for it what it restored before issue 2005. The cut also notes where the undo
    list stood after its step (`xctx->cut_undo_cur`): below it (`u` took the cut back) a paste
    is a copy again; a load that empties the list sets it to "not known", and a list that comes
    back after a look (`undo_park_back()`, issue 2008) brings its place back. Delete, Ctrl-x and the `delete` and
    `cut` verbs with a paste in hand are the give-up (`paste_in_hand_given_up()`), not a
    declared `delete(1)` of the selection.
17. **`sel_array` is NOT the delete set.** `rebuild_selected_array()` admits any object with a
    non-zero `sel`, but `delete()` (and `delete_wires`, `del_rect_line_arc_poly`) removes only
    `sel == SELECTED` **exactly**. A stretch box-select marks a wire/line `SELECTED1`/`SELECTED2`
    and a rect `SELECTED1..4` — a real user selection of one ENDPOINT that `delete()` deliberately
    leaves alone. So any code that reads `sel_array`, remembers what it saw, and later re-selects
    it with `select_*(..., SELECTED, ...)` has **PROMOTED partial selections to full ones and
    widened a delete**. Issue **0241**'s first build did exactly that: scoping the placement
    teardown to a stamped selection made it destroy three stretch-selected wires the *unscoped*
    code had left standing — and `set_modify(save)` then reported the document clean, which is the
    very lie 0241 existed to fix. Caught by the adversarial review of the fix, not by any test.
    **Filter on the `sel` VALUE, not on membership in `sel_array`.**
20. **A wire's number does not survive `move_objects(END)`, and its id may not either.** Where
    the END lays a wire whose one end moved by the manhattan rule (`place_moved_wire()`), an end
    that stays on the wire's own line (a click with no motion included) leaves the OLD record
    as a leg of no length and stores the wire itself as a NEW record at the end of the list,
    with a fresh id and the old record's `prop_ptr`; `check_collapsing_objects()` then removes
    the old record and every wire behind it moves one number down. A trim after it renumbers
    again. So code that reads `sel_array[0].n`, calls the END and then writes `wire[n]` writes
    the NEXT wire of the list (issue 2237: `end_shape_point_edit()` marked it selected; the
    last wire of the list was right by accident). Two more things travel with it:
    `check_collapsing_objects()` makes the selection list anew when it removed anything, at a
    moment when the worked wire's old record is gone and its new one carries no mark, so it
    finds nothing and takes `SELECTION` down in `ui_state`; a `.sel` written after that with
    only `need_reb_sel_arr = 1` is a mark nothing draws and the Delete key does not see (the
    key asks the bit), until the next command that calls `rebuild_selected_array()`. And the
    same pass removes a LINE of no length and a RECTANGLE of no width or height and moves the
    ones behind them down: an index into `line[c]` or `rect[c]` read before the END is as
    stale. **Read the identity BEFORE the END and find the object AFTER it**: for a wire the
    id AND the geometry (`wire_after_end_edit()` in callback.c: the id's record if it holds
    the released point, else the piece that carries the grabbed end's mark, else the wire from
    the released point to the end that stayed, else the wire through the released point
    toward that end, else nothing); for a line or a rectangle `gfx_index_from_id()`. Then
    mark, call `rebuild_selected_array()` and draw (`draw_selection()`), as
    `drag_sel_restore_now()` does. Fenced by `test_wire_end_click_selects_its_wire_2237`,
    whose rows press the Delete key with nothing between the gesture and the key (a readout of
    `xschem selection` in between makes the list anew and hides the dead key).
    **Four more things the new record misleads, and what holds each now.**
    (a) *A click that moves nothing ran the whole END*: a new record, a new id, an undo step
    that changed nothing (the step is pushed by the END, not by the press: `move_objects(START)`
    pushes nothing for a grab). The wire arm of `end_shape_point_edit()` now gives the move up
    with `move_objects(ABORT)` when the deltas are zero and the grab was not turned or flipped
    (the same test the zero-delta early-out of landmine 12 lacks), and marks the wire by the
    number it had at the press, which nothing renumbered. The line, rectangle, polygon and arc
    arms do the same through `shape_point_end_or_give_up()` (their END stored nothing anew,
    but pushed an empty undo step that a replay of the session log does not make). They
    need no drawing of their own after the give-up: measured, the window and the selection
    are what the END left (the shape was marked and drawn at the press, and it keeps its
    record). A grab that was turned or flipped still goes through the END with nothing
    moved, and a move by `m` put down where it was taken still makes its empty step (the
    issue file's Limits).
    (b) *`pop_undo_keep_selection()` (select.c) re-selected by PLACE* when no noted id resolved
    and the counts were the same: after `u` of a drag along the wire that was the wire standing
    where the new record had stood, and the Delete key took it. The fallback now takes only an
    object whose id the restore itself minted (an id above the counters read before the pop:
    the disk side channel bailed, issue 0095's case); an id that was given back belongs to
    another object. The id counters must stay monotonic across `pop_undo` for that test.
    (c) *A line that names a wire by number* (`xschem setprop wire <n> ...`, written by the
    property form) after a DRAG of an end names another wire in a replay of the session log:
    the drag is a comment there (issue 0005) and the list keeps its order. Not cured; cured for
    the click by (a).
    (d) *`drag_sel_restore_now()` restores by ids noted at the press*: a selected wire that
    followed a dragged device along its own line has a new id after the END and is not found
    (nothing is selected; older, not cured).
    And at a PIN the END's split hands the grabbed end's partial mark to BOTH halves
    (`break_wires_at_attach_points()`), where `trim_wires()` hands it to one: after the finder
    the wire arm takes every other `SELECTED1`/`SELECTED2` off and redraws (only that wire's
    end was selected when the grab began). All four have one root, which is not built: the wire
    would have to keep its record through `place_moved_wire()` when its end stays on its line.
21. **The stretch mark outlives a stretch move that waited and never began (issue 2262).**
    `select_attached_nets()` raises `xctx->stretch_select` and counts the wires the user had
    selected (`fluid_startsel_wires`, with the id snapshot of issue 0091); only the END and
    the ABORT of `move_objects()` (and `clear_schematic()`) take the mark down. A stretch door
    that WAITS for its click (Ctrl-m and Ctrl-Shift-M with `infix_interface` off, Edit >
    `Move objects stretching attached wires`) calls it at the key, with no move begun: Escape,
    `u` or another command then end the wait and the mark stays up, and a second press of the
    door counts the wire ends the first press took as the USER's wires. Every move that
    begins after it runs as a stretch move: for a text, a symbol or a copy being placed the
    START and the END gave those two wires back, whole and selected, beside the thing put
    down (the Delete key then deleted them, and the session log's line of the put-down,
    which wants the placed thing alone, was a comment). **The mark has a twin**,
    `xctx->connect_by_kissing`, raised to 2 at the key of the stretch move that inserts wires
    (Ctrl-Shift-M, Alt-m and Alt-c with either set of keys; Shift-M with the stock keys;
    `xschem move_objects kissing`),
    read at the START of a move or a copy and taken down at its END and its ABORT: a wait
    that is given up leaves it up too, and a copy pasted after it was put down wired to its
    source. Since issue 2262 a thing taken in hand takes BOTH marks down first
    (`placement_creates()`, select.c; not while a move or a copy is under way). A creator
    that a script calls with a place takes nothing in hand and leaves them
    (`placement_creates_placed()`: `place_symbol()` without its in-hand bit, `create_pin()`
    with no selection asked): taking the stretch mark down there, with the door's wire ends
    still selected, turned the next plain move into a drag of two wire ends.
    **Since issue 2285 the wait's give-up takes everything its door raised down, in one
    function**, `stretch_wait_given_up()` (select.c): the wires whose selection the door's
    grab CHANGED get the state they had (the record `xctx->stretch_wait_id/_was/_now`, kept
    by `select_attached_nets()` at every call that is not the regrab between two legs; a wire
    the user selected since is not touched, and what the user had selected is never taken
    out), the stretch mark goes down with its snapshots as the ABORT of `move_objects()`
    frees them, and the twin goes down. It does nothing while a move or a copy is under way:
    their END and ABORT own the marks. It is called where the same step goes on to read the
    marks or to draw: the bottom of `abort_operation()` (Escape, `u`, every door that runs
    that road with no move under way), `leave_draw_for_move()` (a door of a move or a copy:
    the same door again, or another; the wait's own bits go down there too, for a plain
    wait as for a stretch one, because a door that BEGINS its move at once, `m`, `c` or
    Shift-M with a selection and the Cadence keys, otherwise has the wait's click begin
    that move a second time where it should put it down; the arm then raises its own, so in
    the two no-distance arms of scheduler.c the gate now stands BEFORE
    `connect_by_kissing = 2` and `select_attached_nets()`), the head block of `leave_move_copy_for()` (a drawing command's
    door and, since issue 2286, a paste's), `placement_creates()`, and the arm of the COMMAND
    `xschem unselect_all` in `xschem()` (not the C function `unselect_all()`: a move typed
    with a distance right after the command, with no event between, read the twin mark of
    the door that waited). Every other way a wait
    ends (the zoom box, a wire cut, the click on the empty sheet with
    nothing selected) is caught by the state itself at the entry of `callback()`
    (`stretch_wait_watch()`: a mark up with no move, no copy and no wait standing is a
    leftover), before the event is carried out. NOT at the entry of `xschem()`: the form
    with a distance (`xschem move_objects dx dy`) is the waiting move's own carrying out
    (issue 2245) and reads the marks. So a plain move, a copy or a cut-and-paste after a wait
    that was given up is what it is with no wait before it. If you add a door that calls
    `select_attached_nets()` or raises `connect_by_kissing` without starting the move in the
    same step, call `leave_draw_for_move()` BEFORE it raises anything, and make its wait the
    one `stretch_wait_watch()` knows (`MENUSTART` with `MENUSTARTMOVE` or `MENUSTARTCOPY`):
    a wait of another shape is taken for a leftover at the next event. Rows of
    `tests/headless/test_stretch_wait_given_up_2285.tcl`.
    **And Escape leaves the selection LIVE (issue 2285).** `abort_operation()` ends with
    `ui_state = 0`, which took the window's selection bit (`SELECTION`) down beside the
    gesture bits while the objects stayed selected (`escape_deselects` off, as shipped): the
    Delete key and the context menu's `Delete` ask the bit and did nothing.
    `selection_stays_live()` (callback.c) follows each `ui_state = 0` of that function and
    raises the bit when something is selected. A new `ui_state = 0` owes the same.
22. **A move and a drawing give each other up at their doors, in both orders (issue 2259).**
    `leave_move_copy_for()` (callback.c) stands at every arm of the rectangle, the polygon,
    the arc, the circle, the wire, the line and the snap wire (their keys, the verbs of the
    menu and the toolbar in scheduler.c, the context menu's entries), after the arm's other
    gates: a move or a copy under way is given up there. `leave_draw_for_move()` stands at
    every door of a move or a copy (the keys `m`, `c` and Shift-M with their modifiers, the
    arms of `xschem move_objects` and `xschem copy_objects` that take no distance, the
    context menu's `Move` and `Duplicate`): a wire, a line or a shape begun is given up
    there, and a drawing command that waits or rests goes off; a move or a copy that only
    waits for its click goes off at the drawing command's door the same way (with
    `infix_interface` on the key begins the shape at once and the wait stayed up beside it:
    its click then began the move under the shape). Before them, a shape
    completed with a move under way was stored with a `push_undo()` of the sheet as the
    live move had it (`end_place_move_copy_zoom()` asks the shape's bits before the move's),
    the move's next step took it away, and Escape put the block down. So NO key, menu entry
    or toolbar button makes "a move under way and a shape begun" any more. A script still
    does, by a form with a place or a distance, which neither gate stands at (`xschem
    move_objects start x y` with a shape begun; `xschem rect x1 y1 x2 y2` with a move under
    way, which still stores into the mid-move sheet): that state is what
    `abort_operation()`'s `poly_after_move` arm (issue 2205) and the doors of issue 2113
    answer, and their suites make it that way (`move_by_script`,
    tests/headless/door_in_hand_lib_2113.tcl). If you add a door that begins a move, a copy
    or a drawing, it owes the other side's gate. And since issue 2261 `new_polygon()` stores
    nothing below three distinct places at any of its ends, with no `push_undo()` and no
    `set_modify()`.
    **A paste is a door of the same rule (issue 2286).** `merge_file()` (paste.c), the one
    funnel of every paste and merge (Ctrl-v, Edit > `Paste`, the toolbar, the context menu's
    `Paste`, `xschem merge <file>`, the selection sent from another window, the replay's
    `xschem paste dx dy`), calls `leave_move_copy_for()` after its three other teardowns and
    before its `push_undo()`: a move or a copy under way is given up by its own give-up
    (`Paste: move given up, as Escape does`). Before, its `unselect_all(1)` took the move's
    bit with neither END nor ABORT run (section 3): the device stayed where the pointer had
    it, a stretch move's wires stayed bent, and the paste's undo step held that sheet. It
    must stay BEFORE the line that puts `xctx->paste_from` back (the ABORT clears it).
    Rows of `tests/headless/test_paste_gives_up_a_move_2286.tcl`.
23. **A drop of a wire marks the wire table stale AT THE DROP, never "at the caller's next mark" (issue 2331).** `hash_wires()` builds anew only when `prep_hash_wires` is 0, and anything between a caller's own mark and the drop can have built the table again: `load_schematic()` marked at its head, `link_symbols_to_instances()` measured a symbol whose SHOWN text names a pin's net (`@#0:net_name`, `@#0:resolved_net`: `prepare_netlist_structs()` builds the table), and `check_collapsing_objects()` then dropped a file's wire of zero length under a table that named a place past the array's end (dots counted against a dead wire, `wire_iterator_next()` two bytes past its flags). `check_collapsing_objects()` marks by itself now, and so does the delete arm of `fluid_retract_orphan_tail()`; a new caller of `wire_delete_compact()` writes `xctx->prep_hash_wires = 0` in the same statement block as the call. Rows of `tests/headless/test_zero_length_wire_in_file_2331.tcl`.

24. **"Another wire's end is at this point" is not "a corner is at this point" (issue 2390).**
    `insert_exit_stubs` slides the leg at a moved pin one grid ALONG the pin's normal and
    moves the end of every wire that meets the leg's far end with it. That is right for a wire
    that leaves the far end along the normal (it grows or shrinks) and wrong for one that
    leaves it ACROSS the normal, in the leg's own line: one end of it moves sideways and the
    wire is neither horizontal nor vertical. Issue 2390 made a new place where such a wire
    stands: a change of thickness in one line, which `trim_wires` no longer welds (§1.3).
    **What the pass does about it (issues 2390, 2393): a wire ACROSS the normal at the far
    end is never dragged.** The wires that end at the far end are sorted: `across` (a wire of
    some length across the normal), the others, and `reach` (how far the longest wire that
    leaves the far end along the normal, the slide's way, goes).
    - a BARE joint (only wires across the normal): the pass declines, after the four older
      tests of the pin (one wire end on the pin, that leg across the normal, its far end on no
      fixed pin, another wire's end at the far end) and before anything is searched or slid,
      and the feed stays as the move put it. What that leaves undone is §11 item 21. With the
      tidy on, two plain pieces in one line with nothing else at their joint are one wire.
      Rows `F2390-M1` to `F2390-M4`, `F2390-M6` and `F2390-K4`;
    - a T with a STEM (`reach` at least the slide): the leg is slid ALONE, its new end lands
      on the stem and the stem is CUT there in the same pass (the piece BEYOND the leg's new
      end keeps the stem's record, its id and its selection mark; the short piece from the
      old joint to the leg's new end is a new wire), so three wire ENDS meet at the leg's
      new end. Which piece keeps the record decides what the NEXT move of a selection that
      holds the stem carries: with the record on the short piece the long one was left
      behind (row `B2393-S1`). A leg that only touched the stem's middle was the cure that was
      taken back (§11 item 20). Rows `B2393-T1` to `B2393-T3`, `B2393-N1`; `F2390-M7`;
    - a T with nothing to land on (the stem the other way, shorter than the slide, slanted):
      the pass declines, no exit stub. Rows `B2393-T4`, `B2393-T5`, `B2393-T7`;
    - no wire across the normal (a plain corner; a wire slanted as its author drew it, alone):
      every end at the corner is dragged as it always was (rows `F2390-M5`, `B2393-T8`,
      `B2393-T13`).
    The tap that `tests/headless/wireedit/test_wireedit_31_tapped_leg_connectivity.tcl`
    holds (the exit stub is made, the tapped pin stays on its net) is a T with a stem: the
    tap is the stem, cut where the leg lands, and the other half of the tapped leg stays
    where it was.
    **A feed that the move laid across a pin of a device that MOVES TOO** is a row of pieces
    (the tidy cuts a wire at every pin it runs over). The pass follows the leg over such
    pins (`run[]`), another device's or the other pins of its own, and slides the run whole;
    the far end is then sorted as above. Where the far end cannot be taken along (a pin that
    stays, a free end, a wire across the normal with no stem) the run is cut one grid beyond
    the last moving pin and a piece one slide long ties the slid part to what stays, so that
    no stationary device is in the slide's way.
    **A moving pin of the leg's OWN net is not such a pin: nothing is pulled off it.** A pin
    that was on the fed pin's net at START (another pin of the moved device tied to this one
    by the leg, a pin of another moved device on the same net) is fed by the leg itself. The
    pass reads the START names (`exit_stub_start_net()`, `fluid_moving_pin_net()`; the
    snapshot's own walk, §7.5): the run is not followed beyond such a pin, it is the far end
    (`ownfar`) and is treated as the pin of a device that stays is: with no run before it
    the pass declines, with a run before it the run is tied there. Sliding the run off it took
    that pin off its net: with a move that may add a wire at a touching pin (`kissing
    stretch`) the END then refused a move that the tree before made straight (rows
    `B2393-O1`, `B2393-O2`).
    **Ties along a device's own pin column ride with the device (`select.c`).** With ties from
    pin to pin along a column the middle pin sits on a straight run of two wires. The grab of a
    connected move armed for touching pins leaves such a run alone (`wire_through_tap_arm()`:
    a pin on a bus is given a short wire instead). That rule is for a run that STAYS: where both
    arms end on a pin of something selected (`point_on_selected_inst_pin()`) the run moves
    whole, and is grabbed at the middle pin like any wire end. Left ungrabbed the two ties were
    held at the middle pin's old place and a move along the column laid one over the new places
    of the device's other pins (a short; refused, or made with the refusal off). This is what
    keeps the decline above safe for the NEXT move: ties that stay in the column after a
    sideways move ride with the device when it then goes along the column (row `B2393-O3`). A
    run with one arm that stays is the tap it was. Only with `fluid_editing` on: with it off
    the pass below drags the corner at a moving pin as it always did, and a tie grabbed whole
    would be pulled off the middle pin, where the tap's short wire kept that pin on its net.
    **A grab that carries a wire whole changes what every reader of `wire[].sel` sees: a label
    nobody picked on a pin of the moving device stays (`label_ride_on_carried_pin()`,
    `move.c`).** `label_ride_capture()` takes an unselected label along with ANY wire the move
    carries when nothing that stays holds its place. Ties left at the old place held a label on
    a tied pin; ties that ride took it along, while `connect_by_kissing()` had already made the
    short wire at that pin for it (the label is an unselected pin touching a moving one): the
    short wire was left with a free end and the label stood in the pin column. So a label on a
    pin of a moving device under a TIE (a wire carried whole whose two ends both stand on pins
    of what moves) is no rider: it stays on the far end of its short wire (rows `B2393-O4`,
    `B2393-O5`). A wire carried whole that goes on elsewhere (one the user picked with the
    device) is no tie and carries its label as before (row `B2393-O7`). Asked only in the
    connected drag (no short wire is made otherwise) and before issue 2394's question for a
    wire held by one end (`r->part`), which is untouched: a label on the held end of such a
    wire goes with the pin; where a tie and such a wire meet at the pin the label stays.
    **The label kept so is not something that stood for a pin to land on.** The END's picture
    of the user's own move (`fluid_user_picture()`, issue 1819) takes every pin that stays as
    a place where a moved pin may land. A label kept on its short wire is joined to a pin of
    the moving device by copper this move made: another pin of that device that comes down on
    it is shorted to the labelled pin's net, by no landing. `label_ride_capture()` lists these
    labels at every START (`fluid_kept_label[]`; sheet pins on a tied pin too, which never
    ride), and the picture leaves them out, so the move is refused (rows `B2393-O6`,
    `B2393-O6b`). Nothing else of what a landing excuses is changed: a wire that stays and
    passes the labelled pin, or a pin of a device that stays there, is still a place to land.
    **The short wire made for a label that then goes with the pin is taken out after the ride,
    never left out at the press (issue 2397).** A label on the end of a feed that the move holds
    by that end, or under a wire the move carries whole, is a rider and goes with the pin; the
    short wire that `connect_by_kissing()` made at the pin for it then stands from the place the
    label left to the pin, one end free, and at the next move that leftover holds the label back
    (it is copper that stays). Leaving the short wire out at the press is the cure that was tried
    twice and taken back: `label_ride_apply()` runs AFTER the passes (item 13), so until then
    the label stands at its old place and the short wire is the only copper that keeps it on
    its net and the net on its NAME; with none, the passes read the net unnamed, the ones that
    never touch a named net (section 6) lay feeds of different nets onto each other, and every
    attempt changes the nets (the move of `x3` in `xschem_library/binto7seg/top.sch` 30 right
    and 20 up was refused). So: `label_ride_capture()` marks the rider (`Label_ride.tail`:
    every label of the ride, in a move whose press made short wires. Not only the one that
    stands exactly on a pin of a moving device: a label at the FAR end of a short feed comes to
    the pin too where the feed's piece at the pin is dragged off by a neighbour's exit stub,
    and the feed's other piece is then left from the neighbour's corner to the place the label
    stood, one end free, on the neighbour's net; rows `F2397-D8`, `F2397-D9`. A press that
    made no short wire marks nothing, and that piece stays. In a turned or mirrored step the
    piece is the whole feed as laid anew, a slanted wire in it; group O of the 2394 suite
    takes the step with the refusal off as its oracle, so it differs there by exactly those
    pieces (`OGONE` in that suite). What ends on a far label's place
    after its feed was laid as a corner is never a wire from before the press:
    `place_moved_wire()` keeps the old record on the piece at the MOVED end and stores the far
    end's piece anew; and a far label that stays is itself the pin that stops the walk, row
    `F2397-D10`), and `label_ride_drop_tails()` runs right after
    `label_ride_apply()` at both of its sites, before the END's verdict. From the place the
    label left: no pin of any instance there (the label, if its ride was declined: then the
    short wire holds it and stays), exactly one wire ending there and nothing else on that end
    (a second end or a wire passing is the feed's own corner or the feed stretched over the
    place), the wire not one the user selected and the move carried whole
    (`fluid_wire_rode_whole()`, `label_ride_users_end_at()`: such a wire is stored anew with a
    new id, and its own free end can come to stand exactly on that place). Then the wire is cut
    back to the first place on it where another wire ends, a pin stands, or a free end stands
    that the user drew and the move did not hold, or taken out and the walk goes on from its
    other end. The free end: an end of a START wire whose `sel` has neither `SELECTED` nor
    that end's bit, with no other START wire on it (`fluid_start_deg_at()` 1). It stays where
    it is (issue 2326), and where the short wire was laid over it the piece from there on is
    its copper to the pin: a tail from the labelled pin that `fluid_reroute_body_crossing_feeds()`
    lays anew from the pin out onto the short wire's own pieces (the device moved along the
    tail by its length and across it), or a tail shorter than the move along it. Taken out
    whole there, the tail's free end was left on nothing. Beyond the first piece the walk never
    goes over a place where a wire of the START ENDED and that end STAYED (`fluid_start_deg_at()`
    with `label_ride_start_end_stays_at()`: the wire not selected whole, that end not taken
    along; issue 2386, below): a corner or a free end the user drew is there, and what
    hangs on it is the user's wire as the move laid it (a tail no longer than the short
    wire's first piece: its second leg lies under the short wire's and ends on the tail's own
    free end). It does go over a place where the START had no wire (the short wire laid as a
    corner by a slanted move) and over a place that a wire of the START only PASSED and no
    wire passes now: a move that falls back to the rigid relay has the short wire laid anew
    in three pieces round the pin's way out (`fluid_manh_route()`), and with a tail drawn from
    the pin along that way out, the device moved across it, the last piece lies on the line
    the tail had and the middle one ends on it. Do not stop the walk at "the START had copper
    here": that leaves the middle piece hanging on the tail with a free end nobody drew. Where
    the walk ends on other wires after it took a piece out, the wire the piece hung on was
    cut there for the piece's end alone, and `trim_wires()` is run once (the tidy every pass
    of the END runs after it takes copper out): the tail is one wire again. A wire with an id
    from before the press is cut only from the label's place back to where the pin went (the
    tidy off joins the shortened feed and the short wire into the feed's old span), or back to
    the user's own free end on it (the pin went along a tail past the tail's free end and
    comes back: the tail, the short wire over it, one wire with the tail's id). It needs the START's wires, so with `fluid_editing`
    off it does nothing. With the refusal off (`fluid_enforce_invariants` 0) it does nothing
    either, and the move ends as it did before issue 2397: a move that joins nets is made
    then, the short wire can lie over another pin of the device, and cut back "to the first pin
    on it" it ended on that pin and went along with the next move (a slanted wire; a join of
    gate and bulk that stayed after the move back; rows `F2397-A3`, `B7`, `D2`, `D8`). Do not
    let a pass that cuts wires run in the setting where the END's verdict cannot refuse what it
    left. Where it took wires out it brings the selection's list in step
    (`rebuild_selected_array()`, `movelastsel`): the repaint of a live step walks that list by
    index, and a wire picked with the device is in it. With the tidy off a move neither along
    nor across the feed still leaves the short wire's second piece: the END welds it to the
    feed as laid anew, the welded wire has the feed's id from before the press, and such a
    wire is cut only at the walk's first step (row `F2397-A6` holds it as it is). What it does
    NOT reach: a move along the pin column is refused where
    the short wire lies over another pin of the device, as before (the short wire is there
    while the passes and the verdict's attempts run). Rows of
    `tests/headless/test_label_on_fed_pin_leaves_no_loose_end_2397.tcl`.
    **The same leftover where the tail is picked and carried with its device (issue 2386).** A
    block with fed pins on one side and a label on a pin of the other, a wire drawn from the
    labelled pin along its way out and picked with the block, both dragged across that wire:
    where the rigid relay is the move kept, `fluid_reroute_body_crossing_feeds()` reads the
    carried wire as a run the user left free and the press's short wire as the feed, and
    `fluid_manh_route()` lays the short wire in three pieces round the first snap step of the
    carried wire, which is cut there. That is no fault of either: until the ride the label
    stands at its old place and the three pieces are its feed (with `label_ride` 0, and with
    no drawn wire, they are what the move ends in, and no end of them is free). The ride then
    takes the label off their far end; `label_ride_drop_tails()` takes them out and the tidy
    makes the carried wire one wire again. With the refusal off they are left (above). Whether
    such a drag is made at all hangs on the order the other pins' feeds have in the sheet: the
    same block with them written from the top pin down is refused. Rows of
    `tests/headless/test_no_hook_left_after_a_drag_2386.tcl`: the real pointer's drag, its
    neighbours, the netlist and the saved sheet before the drag, after it and after the undo.
    Read them against a change of the walk: its stop at "a wire of the START ended here" (row
    `H2386-R1` is red where it stops at any copper of the START), the rule for the refusal off
    (`H2386-C6`), a picked wire whose free end comes to the label's old place (`H2386-C3`).
    **The walk's stop at a START wire's end asks whether that end stayed (issue 2386).** A block
    with two fed things on pins of one column: a label on the upper pin, a feed on the lower, a
    wire drawn up from the upper pin and picked with the block, the block dragged down by the
    pins' pitch and a little sideways. The short wire is laid as a corner whose bend falls on
    the place the lower pin stood on. A wire of the START ended there, the lower pin's feed, so
    the walk stopped and the second piece was left from that place to the upper pin, one end
    free. But that end was HELD by the move (it was on a moving pin) and went with its pin:
    nothing of the START is at the place any more. "A wire of the START ended here" is a reason
    to stop only for an end that is where it was; ask the START record's `sel` of that end, as
    the walk's search for a free end the user drew does. Do not drop the stop: with it gone a
    tail with a corner that the user drew from the labelled pin is taken out whole, and a free
    end the user drew is moved (rows `H2386-K1`, `H2386-K2`, `F2397-D5`). The door's rows are
    `H2386-D1` and `D2`; with the refusal off both pieces stay (`H2386-K4`).
    **A run is tied only to copper of the fed pin's own net; the stem of a T on a pin of another
    net is not cut.** Both are asked of the START names. (a) Where a pin that was on another
    net stands on the run's last piece beyond the last crossed pin, far end included
    (`exit_stub_other_net_pin_on()`, any instance, a label too), the run is that net's own wire
    laid in the fed pin's line (the short wire of a touching pin laid along the next pin's
    feed): no place is clean (`otherrun`). (b) Where the leg's far end lies on a moving pin of
    another net and a wire leaves it along the normal, that wire may be the pin's own: the leg
    is not slid onto it. In both the pass slides nothing and the END refuses; with the refusal
    off the corner is dragged as it always was. Rows `B2393-Q4`, `B2393-Q5`.
    **With `fluid_editing` off the pass is the one it was.** The toggle `wire_exit_stub`
    reaches it alone (`move_objects()`: `wire_exit_stub || fluid_editing`); there is no START
    snapshot then and nothing at the END checks the nets. Everything above leans on that
    check, so none of it is asked there: the leg is slid one grid and its corner dragged
    (`exit_stub_drag_corner()`), the bare joint of issue 2390 declined, as before. `enforce`
    in the pass means `fluid_editing` AND `fluid_enforce_invariants`. Rows `B2393-G1` (the
    pass), `B2393-G2` (the grab).
    **A wire END that the pass makes on another wire is a connection, also where the two only
    crossed before** (§1.2). The cut makes two ends on the feed's old line where there was a
    wire's middle, the tie has two ends, and every piece of a slid run ends at the slid place
    of a moving pin. So, per distance of the outward search, the pass asks each of those
    places for a wire of another net label that goes through or ends there
    (`exit_stub_point_on_foreign()`, the foreign-lab guard for the tie) and for a pin of any
    instance, a label's too (`exit_stub_pin_on_piece()`: the slid line of a run, the tie
    beyond its start). A place that is not clean is not taken: the cut is tried further along
    the last piece, a grid at a time (`EXIT_STUB_CUT_MAX` places, each short of the piece's
    far end; never through a device that stays), then the next distance. Where none is clean
    nothing is slid at that pin, the feed stays across the moving pin and the END refuses
    the move. A run of more pieces than `run[]` holds is not slid in part either: the pass
    declines whole at that pin. With `fluid_enforce_invariants` 0 nothing refuses, so at
    both of these declines the leg alone is slid as it was before the run was followed
    (`exit_stub_drag_corner()`: the next piece comes off the crossed pin, slanted), and no
    pin is joined to the feed that the old slide did not join. Rows `B2393-Q1` to `B2393-Q3`
    (`Q3`: the last place the cut is tried at, and the one beyond it), `B2393-L1`. `touch()` with a first segment of NO length answers yes for every point of
    that segment's row: ask "is this point on that wire" with the wire first. Row S6 of
    `tests/headless/test_move_landing_1822_1824.tcl` holds that move as accepted; rows
    `B2393-P1` to `B2393-P4` hold the sheets. With the tidy off such a feed is ONE wire across
    the pin: slid as a leg where its far end can be taken along, left (and the move refused)
    where it cannot, as before (row `B2393-P2b`).
    **A rigid move changes no wire's shape (issue 2393).** Where the leg, every piece of its
    run and every wire at the far end are wires the user selected and the move carried whole
    (`fluid_wire_rode_whole()`: the wire lies within the moved image of one START wire of the
    user's), the pass does nothing at that pin. The whole sheet selected is the plain case
    (rows `B2393-W1`, `B2393-W1b`); a wire that only followed, or that the move took along by
    itself, is not that (rows `B2393-W3`).
    The other places that take "the wires at the corner" along already read it right:
    `fluid_slide_push_through` declines on a neighbour that is not perpendicular,
    `fluid_straighten_reversals` takes perpendicular neighbours only, and `compute_wire_slide`
    marks the neighbour's END selected, so the move lays that neighbour as a corner (a jog,
    never a slant; a thick and plain joint there gives the shape an all-plain T gives).
    Before a new pass drags a neighbour's end: ask which way the neighbour leaves the point.
25. **Every net extraction of a move runs over the move's own wires of no length, and a pin of the sheet need not have a name (issue 2392).**
    Where a wire is stretched along its own line, `place_moved_wire()` leaves the old record
    as a leg of no length at the moved pin (item 20), and `check_collapsing_objects()` drops
    it only AFTER the fluid passes: the passes that call `prepare_netlist_structs(0)` in
    between (`fluid_shove_connected_wire()` is the first on a pure-axis move with
    `orthogonal_wiring`) read the nets with that leg on the sheet (seen under gdb with a
    watchpoint on the wire; `connect_by_kissing()` was not called by the scripted
    `move_objects <dx> <dy> stretch`, its stubs are the same shape where a door arms them).
    `touch()` answers yes for a wire of no length and ANY point of its row (§1.2), so in that
    extraction the leg is one net with every pin of its row inside the same hash square
    (measured: a pin 112 units away) and, by the same test in `wirecheck()`, with every wire
    end there (read, not measured): the names a pass reads there can be wider than the
    copper. With that, a pin rectangle that has no `name=` two units from
    its named twin on the same row (the symbols of `xschem_library/viewdraw_import` draw every
    pin so) was handed to `instcheck()` (netlist.c), which gave `strcmp()` the NULL that
    `my_strdup()` makes of an empty name: signal 11 at any connected move on that folder's
    seven sheets, and at a plain netlist on three of them. Cured where the NULL was read
    (`instcheck()`, and the two other readers of a pin's name through `my_strdup()`:
    `hilight_net_pin_mismatches()`, `net_name()`): a pin with no name is the twin of no pin.
    NOT cured: `touch()` itself (issue 2392, Open 1). A pass that compares net names read
    during a move must not take "same name" on a row that holds such a leg for "same copper".
    Looked for since and not found: a move where this takes a pin off its net or ends the
    program (the swept one-grid moves and two-move sequences read by net group, fixtures with
    every pin on one row; records named in the receipt `R15-B8a-fix.md`).
    The words matter: a probe that moves with `xschem move_objects <dx> <dy> stretch` does not
    make the move of the key `m`, which is logged `kissing stretch` and also lays the stub
    between two pins that sit on each other. With `stretch` alone such a pin comes off its
    net (older than issue 2392; the same on the tree before); with `kissing stretch` none
    did on the seven sheets. Probe and gate with the user's words first.
    Before a new reader of a pin's name, a symbol's type or an instance's name is written:
    `my_strdup()` gives NULL for an empty value, `my_strdup2()` and `get_tok_value()` do not.
    Rows: `tests/headless/test_pin_with_no_name_2392.tcl`.

## 8. Root-cause classes from issues 0079–0111 (name the class before fixing)

A **Unverified commit path** (0085/0093/0102/0109) · B **Trigger-bound detection** — the
contact matrix {endpoint-on-pin, pin-on-span, endpoint-on-span, collinear} × {own/foreign}
× {moving/stationary} × {perp/parallel} was never enumerated; each cell found by a user
(0083/0085/0094/0098/0105/0106/0109; 0112 found by the A3 audit fold-in) · C **Stale anchor** — pristine-anchor-by-design +
no liveness concept for vacated points (0103/0104/0108/0111) · D **Decline residue** —
cleanup accreted shape-by-shape (0088/0089/0090/0092/0096/0111; **0240**: `abort_operation()`'s
STARTWIRE/STARTLINE arm returned early to preserve persistent command mode and thereby skipped the
WHOLE teardown below — with a placement preview co-armed on top of a live wire draw, `ui_state = 0`
dropped `START_SYMPIN` before `delete()` could run, orphaning the preview instance in the drawing
with `sympin_preview`/`wirelabel_preview` stuck at 1 → callback.c's click-select guard
(`!sympin_preview`) false forever = unrecoverable UI. **An early return inside a teardown function
is a class-D generator: gate the ONE step you meant to skip, do not `return`.** The same teardown
has three more class-D holes, each filed with a measured headless repro: **0241** it deleted the
SELECTION rather than the preview, so a `Ctrl+A` in between wiped the schematic — FIXED 2026-08-08,
and it is the class's *scope* lesson rather than its *early-return* one: a teardown that acts on
"whatever is selected" is trusting an invariant established by a DIFFERENT function at a DIFFERENT
time, across a window in which a modeless form lets the user run arbitrary commands. **A teardown
must name what it is tearing down.** The fix stamps the preview's per-object session-stable ids at
all twelve arm sites (`stamp_placement_preview()`, select.c) and re-selects exactly those before
the `delete()`, with "resolves to nothing → delete nothing" as the backstop. It also let the
0243 F2 decline guard come out, so the modal-gesture rule is now uniform: every verb cancels, none
refuses; **0242** every
other actor that clears `START_SYMPIN`/`STARTMOVE` — `unselect_all()` at select.c:1258, i.e.
paste/merge/redo/place_text/place_symbol/add_graph/add_image — skipped the teardown entirely and
orphaned the preview — FIXED 2026-08-08, and it is the class's *coverage* lesson: 0243 built the
right helper and called it from the wire/line verbs only, so nine further doors kept the defect
for another two issues. **A teardown extracted for one caller is a rule, and a rule needs a call
at EVERY arm — enumerate them from the state the teardown owns, not from the verbs the bug report
named.** The doors were found by arming a preview and firing all seventeen candidate verbs at it —
and that census was still FIVE ARMS SHORT, because a verb census enumerates verbs, not arms. The
twelve `stamp_placement_preview()` sites are the arms; four are the form re-arms that must NOT be
gated, and five had no gate at all — including `place_net_label()` (Alt+Shift+L, Ctrl+P,
Ctrl+Shift+P and the scripted `xschem net_label`), four everyday keybindings on one helper,
measured `orphan=1` on all four label types. It was found by the TRIPWIRE firing on an unrelated
run, which is the argument for building the detector before declaring the census closed. Two structural notes worth
more than the fix: (a) the orphan is not a stray glyph but a *connected, netlist-visible*
`lab_pin`/`ipin` silently renaming the net it sits on, and on the merge doors the document then
reported itself CLEAN (`modified` 1 → 0, issue **0244** — FIXED 2026-08-08: the merge arms latch
`xctx->pre_merge_modified` before the first mutation and restore it instead of writing 0 flat, and
the same fix's part B narrows their `delete(1)` to a 0241 stamp, so `Ctrl+V` + `Ctrl+A` + ESC no
longer wipes the drawing either; its census found the corollary that **nothing tears down a pending
`STARTMERGE`**, so a second `Ctrl+V` or any placement arm silently COMMITS the pending paste —
issue **0265**, FIXED 2026-08-08 and the MERGE DIMENSION of this class: `STARTMERGE` had one setter
and three teardown-bearing clears, and every other way the bit vanished was `unselect_all()`'s
wholesale `ui_state = 0` — which a pending paste ALWAYS reaches, because the selection is what the
drag carries. The fix is the class's own prescription applied a third time: factor the teardown
(`abort_pending_merge()`), gate every ARM (`leave_merge_for()`, 24 sites = the merge funnel + the
twelve `stamp_placement_preview()` arms + the eleven wire/line draw arms), never the shared
primitive. Two lessons the placement dimension did not teach. (i) **A cross-check between two
gate helpers is a census in itself**: `leave_merge_for()` has 24 sites to `leave_placement_for()`'s
23, and the +3/−2 difference IS the analysis — the three modeless form `-place` arms carry no
placement gate (they re-arm themselves) and were doors; `undo`/`redo` carry one and must NOT get a
merge gate, because a pending merge is undo-covered and a `delete()`+`push_undo` in front of the pop
would make undo RESTORE the paste. (ii) **Bounding a gesture's lifetime against every ARM does not
bound it against the COMMIT forms**, which are ratified as ungated (replay/test seams) — so issue
**0267**, predicted to fall out of 0265, measured UNCHANGED after it and needed its own mechanism
(`xctx->modify_seq`: `set_modify()` bumps a sequence on every declaration of dirtiness, the merge
latches it at the arm, and the teardown restores `pre_merge_modified` only while the two still
match). Both FIXED. **Class-D status after 0269 (2026-08-09): the MODAL-GESTURE half of this class is
CLOSED.** Phase 3 gave the SHAPE draws the fourth teardown/gate pair — `abort_shape_draw()` /
`leave_shape_draw_for()` — called from **41** arms enumerated from the state rather than the verbs,
so all four families (wire/line draw, shape draw, placement preview, pending merge) now cancel each
other in every direction and both interface branches. Its census produced four more filed defects,
three of which are the class in new dimensions: **0271** — a merge did NOT cancel a live wire draw,
the one direction three documents asserted was already covered and nothing ever asserted in a test
(`wire gui` + `merge` → `ui_state` 297); **0272** — `xschem circle` and `xschem zoom_box` carried no
gate at all, because phase 1 enumerated by VERB and their key twins were gated; **0270** — the
polygon arm dirtied a clean document with nothing stored, harmless while ESC (which commits) was the
only exit and a lie the moment a gate could abandon the gesture. The fourth, **0268**
(`ui_state2` survived ESC), was adjudicated **inert** by enumerating all 24 readers — every one
dominated by a `MENUSTART` test in `ui_state`, every arm ASSIGNING `ui_state2` wholesale — and fixed
for the shape family as a by-product. Two lessons: (i) **a direction that is documented as covered
and never asserted is a direction nobody re-checks** (0271); (ii) **enumerate the arms from the
STATE the teardown owns, not from the verbs a report names** — 0242 and 0265 wrote that down, and
0272 is the residue of the one phase written before it.

**A FIFTH family, 2026-08-10 (issue 0257): the persistent CLICK MODES.** `abort_click_mode()`
(callback.c) ends interactive net-highlight / net-unhighlight / deselect-one-at-a-time. They belong
to this class even though they own no band and no preview: they own **Button-1 from a resting
`ui_state` bit**, and `handle_button_press()` dispatches all three with a `return` **before** the
single `check_menu_start_commands()` call site — so an armed verb-noun descend pick (the one arm
that call site owns) could never receive its click. Measured under xvfb: the press resolved nothing,
the matching release cleared `MENUSTART` and left `MENUSTARTDESCEND`, and `cmdmode` stayed suspended
for the rest of the session. The gate is at the verb (`xschem descend_pick`, scheduler.c) and takes
**two** teardowns — `abort_wire_line_command()` and `abort_click_mode()` — because a **resting wire
command** was the fourth swallower and the only *mutating* one: under `persistent_command` the press
handler tests `last_command` alone and called `start_wire()`, so the click meant as "descend into
this instance" **began a wire draw on it** (`ui_state` 65536 → 65537 across the pick press; no wire
was ever committed, so the damage is the started draw plus the stranded state). This is the first
member of the family whose teardown has **no `leave_*_for()` wrapper**: its only caller arms a HELD
prompt one statement later, and a held line displaces the previous held line, so the gate message
would be destroyed by the very arm that asked for the teardown — hence `abort_click_mode()` returns
the *name* of what it ended and the caller composes one sentence (issue 0241's rule, satisfied by
composition rather than by a second message).

**AND A CORRECTION TO 0268's ADJUDICATION.** That inertness argument was "all 24 readers are
dominated by a `MENUSTART` test in `ui_state`". There is now **one reader that is not**:
`descend_pick_arm_live()` (callback.c), the ESC continuation's guard, reads `MENUSTARTDESCEND`
**alone** — deliberately, because `handle_button_release()` clears `MENUSTART` unconditionally on any
Button1Mask release, so the state that most needs ESC is precisely the one where `MENUSTART` has
already been burned. Anyone re-deriving 0268's argument must exclude this reader; anyone adding a
*sixth* `ui_state2` bit must keep assigning `ui_state2` wholesale at the arm, which is what still
makes reading the discriminator alone safe. The release-side unconditional `MENUSTART` clear was
deliberately **not** touched: it is the terminal of every menu-armed gesture and its residue is
asserted on by `test_shape_draw_gate.tcl` (421) and `test_placement_wire_gate.tcl` (171).

**Class-D correction, 2026-08-09: `netlist` WAS a door, and a terminal one (issue 0263, FIXED).**
This document, the 0242 census and the phase plan all recorded `netlist` as a deliberate non-door
residue — "it netlists a live preview but clears no gesture bits". Measured, that is false on the
hierarchical arm. `global_*_netlist()` `push_undo()`s the document WITH the preview, then
`unselect_all(1)` zeroes `ui_state` wholesale (a live preview is always selected), then
`pop_undo(2,0)`'s `clear_drawing()` clears `sympin_preview`/`wirelabel_preview`/`preview_sel`, and
the final `pop_undo(4,0)` restores the snapshot with the preview **baked in as an ordinary
instance**: `ui 16424 → 0`, `sp 1 → 0`, three ESCs later the stray `lab_pin` still standing with
`modified == 0`, and a leaked fluid snapshot that outlives the next file load. The deck was wrong
too, in every backend (`R1 FOO GND 1k` for `R1 net1 GND 1k`) — an undropped label renames the whole
NET via `name_nodes_of_pins_labels_and_propagate()` + `name_attached_nets()`. Fixed by gating the
two netlist VERBS (`scheduler.c`'s branch, `callback.c`'s Shift-N, the latter necessarily ABOVE its
own `unselect_all(1)`) with `leave_placement_for()` + `leave_merge_for()` — **not** by filtering the
traversal, because `preview_sel`, the identity such a filter would key off, is destroyed by the
driver's own `clear_drawing()` before the pass that needs it. Two lessons for this class: (iii) **a
verb that only READS can still be a door, if the way it reads is push_undo → mutate → pop_undo**;
(iv) **a census row that says "not a door" is a claim, and an unasserted claim rots** — this one sat
in four documents for a day. `save` had the identical blindness (issue 0358) until issue 2028 gave
the saves a person asks for the same gate (`save_schematic_asked()`, §2.1).

**A SIXTH swallower, 2026-08-11 (issue 0245, FIXED): a Tk-level KEY SEIZE.** The five families above
are all C-side doors. This one is not a door at all — it is a *Tcl binding that steals the key that
ends the gesture*. The three modeless placement forms (Add-Pin, Add-Wire-Label, Create-Instance)
bind `<Key-Escape>`, and **Tk fires the most specific binding for a bindtag and routes the key to
`[focus]`** — so with a form open, Escape ran the form's handler (`armed 0`; `abort_if_placing`,
itself gated on `START_SYMPIN`; `destroy`) and the sixteen lines of `case XK_Escape:` never ran at
all. Measured under xvfb: an armed `xschem wire` (`ui_state 65536`, `ui_state2 1`) survived Escape
**byte-identically** and the next canvas click called `start_wire()` — `ui 65536 → 65537`,
`last_command 0 → 1`. Same damage shape as 0257's resting-wire swallow: *the click that was meant to
dismiss something began a wire draw instead.* Three consequences for anyone working in this family:
(1) the ESC terminal now has a **name and a Tcl entry point** — `escape_terminal()` (callback.c),
exposed as **`xschem escape`** — and it is the only teardown in the tree that clears
`MENUSTARTWIRE`: `abort_operation()` alone leaves `ui_state 0` with `ui_state2 1` (measured; pinned
by row **I4** in `test_placement_wire_gate.tcl`, 187). (2) It is **not** `abort_operation()` and must
not be folded into it — 24 call sites in callback.c alone, and a `.load` Cancel must never set
`tclstop`. (3) When enumerating who can end a wire gesture, **enumerate the Tk bindings too, keyed
on `[focus]`, not just the C verbs** — a per-toplevel grab swallows the key exactly as effectively
as one on `.drw`, which is why `.mkinst` (issue **0395**) and ASE's `sod` seize (issue **0394**) are
still open with the identical shape.

~~What is left of class D is only ONE known, deliberate residue, **0262**~~ — **CORRECTED
2026-08-11.** There were at least TWO doors, not one: the bare `xschem unselect_all` verb (**0262**)
*and* `save`/`saveas`/Ctrl+S through `save_schematic()`'s own `unselect_all(1)` (**0358**, still
open, and it PERSISTS the orphan); and the bare verb is **GUI-reachable** after all — the default
Ctrl+Button2 chord and the Hilight ▸ Compare-schematics menu item both fire it (**0397**), against
0262's own "not reachable from the GUI" premise. **CLASS D IS NOW ANSWERED IN TWO PARTS
(0262 decision D9, ratified 2026-08-11).** **A — the TERMINAL half is answered ONCE, class-wide, not
door by door:** `check_placement_preview_invariant()` no longer only reports, it REPAIRS —
`repair_orphan_placement_preview()` (callback.c) clears `sympin_preview`, `wirelabel_preview` and
(when no other gesture owns the shared slot) the `preview_sel` stamp at the two funnels every actor
passes through, `xschem()` entry before dispatch and `callback()` entry. It **deletes nothing**, so
every door named or unnamed goes from *terminal* to *orphan-only*, and **no verb acquires a
`delete()` for the sake of the flags alone** — the bare verb stays ungated permanently (866 scripted
/ 82 C call sites, dominant idiom `unselect_all ; select <thing>`, a housekeeping PREFIX; issue
0123's objection unchanged). **B — a door that additionally COMMITS or PERSISTS the orphan still
needs its own VERB gate**, because a repair is retroactive and cannot un-write a file or un-emit a
deck: `netlist` has that gate (**0263**), `save` did not (**0358**) and has it since issue **2028**
(`save_schematic_asked()`, actions.c: the saves a person asks for; §2.1). What the repair knowingly
KEEPS: the object the user never dropped, its net rename, and the modify flag as the door left it
(**0398**). Asserted in `tests/headless/test_placement_preview_doors.tcl` section F, 29 checks
(177 → 206). Plus the wire-family `ui_state2`
residue, measured, inert, and asserted-as-present in issue 0268 rather than silently left) — a decline residue
becomes data corruption the moment the residue is a netlist object; (b) the invariant
"`sympin_preview` must never outlive `START_SYMPIN`" was UNTESTABLE before the fix, because the
three form `-place` arms themselves raised `sympin_preview` BEFORE the preview existed and held it
across the whole arm — and `place_symbol()` re-enters `xschem()` through its own `tcleval`s, so the
desync signature was also the normal mid-arm state. **A flag and the bit it shadows are one fact:
write them together, or you cannot assert either.** Making the pair atomic took the tripwire
(`check_placement_preview_invariant()`, callback.c, at the entry of `callback()` and `xschem()`)
from 11 false positives on a healthy 6-keystroke arm to exactly one true report — the one door
deliberately left ungated (the bare `xschem unselect_all` verb, issue **0262**: it arms nothing, so
the "whatever you just pressed is what you meant" rule has no subject, and gating it would put a
`delete()` behind ~~817~~ **866** scripted call sites, re-measured 2026-08-11, plus 82 C ones).
**That atomicity is now load-bearing in a second way (0262, 2026-08-11): the tripwire REPAIRS, so a
false positive costs state rather than a log line.** Any new placement arm that raises
`sympin_preview` without `START_SYMPIN` in the same breath will have the flag cleared under it
mid-gesture — the detection condition was deliberately NOT widened for the same reason (0262 D5:
`place_net_label()` sets `START_SYMPIN` with no `sympin_preview` and stays outside it, recorded as
doors note F17). `netlist` used to netlist a live preview and was filed
as "not a door" on the same reasoning — measured FALSE and FIXED 2026-08-09, issue **0263**: it
clears the bits AND commits the object, and it is now gated at both its verbs (see the class-D
correction above);
**0243** the ESC path leaked `STARTRECT|STARTARC|STARTZOOM|MENUSTART` past ALL THREE of
`abort_operation()`'s early returns, plus `STARTWIRE|STARTLINE` on the subset where
`last_command == 0` — FIXED 2026-08-07, and it is the sharpest statement of the class: the
`STARTMOVE` branch `return`s to keep an aborted move's selection, and that `return` skipped the
`ui_state = 0` that was the ONLY sink for every gesture bit no callee owns, so the rubber band was
re-stroked forever with nothing left to erase it — and the next click was eaten by the orphan
gesture, committing a stray rectangle. The fix is one `clear_orphan_gesture_bits()` shared by all
three returns; fixing only the branch the repro used would have left two textually identical
siblings leaking. **If a teardown must return early, it owes by hand every clear the
terminal would have done.** 0243 also added the class's mirror-image gate: `leave_placement_for()`
(placement dropped before a wire/line arms) opposite `leave_wire_draw_for()` (wire dropped before a
placement arms) — two modal gestures may not coexist in EITHER order, and both gates live at the
verbs, never at the shared primitive the click path also uses. **0247** (FIXED 2026-08-08) is the
completion of that gate and the class's other lesson: the rule was applied one verb at a time, so
after 0240 and 0243 F1 exactly four of the arms had it and thirteen did not — including the SHAPE
draws (`r`, `P`, arc, circle), which 0247 had written off as "a much milder clash" until the user
demonstrated the identical dead end in cadence mode (`w`, click, `r` → `ui=65537`, the rectangle can
never start). **When a rule needs a call at every arm, enumerate the arms from the ui_state bits
they set, not from the ones the bug report happened to name** — and gate BOTH interface branches of
every key, since `infix_interface 0` (cadence) arms `MENUSTART` and starts the gesture on the first
CLICK, which is precisely the click the live draw was stealing. Its user-visible half needed
**0248** first: the gate's statusbar line was destroyed before it could be read, by the coordinate
readout on the next 8-pixel mouse move AND, for placement verbs, by `select.c`'s object-info line
one call after the arm. A message that explains a discarded gesture now HOLDS the field
(`statusmsg_hold()`, 5 s or until the next ButtonPress).) · E **Transform
blindness** — scattered `+delta` (0099/0100/0101/0102) · F **Selection/ownership debt** —
follow set lives in `wire.sel`; Phase-I decoupling never built (0079/0091/0093/0095/0097/0113 —
0113: keyboard-`m` placement commits on the PRESS, so the RELEASE's cadence deselect-others
collapsed the moved multi-selection; latched `place_click_committed`) · G **Decomposition
future-blindness** (0081/0086/0087) · H **Blanket gates / ordering** (0091/0098-B/0110/0103)
· I **Live-commit overlay must be identity** (0080/0082/0084/0115) — under
`fluid_reroute_dirty` the geometry is ALREADY committed with the full move transform, so
`draw_selection()` must paint it with NO extra transform. 0080 zeroed the delta (translation
ghost at 2·δ); 0115 also zeroes `move_rot/move_flip/rotatelocal` (a mid-drag ALT-R re-rotated the
committed overlay about the pivot → highlight ghost hundreds of units off). Any NEW move-preview
state added to `draw_selection_impl` must be neutralized in the same wrapper. · J **Transform
altitude** — a per-object (`ROTATELOCAL`) transform applied to a multi-object group instead of a
rigid group op about a shared pivot (0114: in-drag ALT-R/F/V; 0116-bug2: standalone ALT-R/F, group
pivot = grid-snapped selection bbox centre — coerce to group ROTATE/FLIP when >1 user object). Also
**transform latency** — a mid-drag ALT-R/F during a LIVE fluid stretch must `commit_now` (re-run the
RUBBER commit) so it repaints without a mouse jiggle; a bare move_rot/flip bump only shows on the
next motion (0116-bug1; release==stepwise keeps the END result identical). · K **Intermediate-leg
strokes bypass the overlay wrapper** (0117) — `select_wire(fast&2==0)` strokes the highlight
DIRECTLY via `drawtempline`, NOT through `draw_selection()`, so landmine I's neutralization does not
protect it. `move_regrab_follow_set()` (between the X and Y legs, `nlegs==2`) calls
`select_attached_nets()` on the X-moved-not-yet-Y geometry; without suppression that strokes a ghost
highlight into `save_pixmap` at the leg-A pin row that the END redraw never clears. Fix: the regrab
sets `xctx->select_attached_nodraw` so those grabs pass `fast=3` (SET only, no stroke). Any new
between-leg / intermediate-geometry SET re-derivation must likewise suppress drawing. NB: does NOT
reproduce in the scripted/headless END (its full `draw()` flushes over the stroke) — interactive/WSLg
blit timing only.

Open issues as of f1692607: **0079** (follow-set drawn as selection), **0084** (replay
grep), **0101** (rotatelocal H1/H2/H3 tears).

## 9. Invariant contract & enforcement status

P1 connectivity = P2 no-short > P3 escape-perp > P5 no-body-cross > P4 Manhattan > P7
stability > P6 min-bends (nice_drag_rerouting.md §4; merged 25-invariant checklist in the
spec digest). Enforcement TODAY:
- P2 no-short/merge: enforced on `leg_snap`-armed paths via the attempt ladder AND, as of
  hardening B3, by the END gate `fluid_check_move_invariants` — its P2 return
  (shorts + dev_merges) drives ROLLBACK-OR-REFUSE when `fluid_enforce_invariants` is set (the
  default). A short no healer can repair (named-rail blackout, degenerate relay) is REFUSED,
  not saved. Escape hatch: `set fluid_enforce_invariants 0` reverts to log-only.
  Both P2 sub-signals are now **DELTA vs the gesture-START baseline**, not absolute: the
  device-merge pass always was (compares `fluid_snap_pinnet[]` start-vs-end), and since issue 1819 it
  does not count a floating pin (on an automatic name at START, with no pin but its own device's on it:
  issue 1822) that the user's own move lands on its device's other net. `fluid_user_joins()` says what the
  move itself joins: the START sheet with only what the drag carries whole moved, and no router
  (`fluid_user_picture()`); a pin that only a router-made leg reaches still counts. The landing is excused
  only when the move joined nothing else that the user's own move did not join
  (`fluid_joins_are_users()`): beside a router's leg over a pin of another net it counts as before, or
  that net would be merged with nothing left to count it (`test_move_landing_guard`). The same picture is
  read before the verdict, by the exit stub (1823) and the de-shorters (1824), with the labels that will
  ride left out: they are still at their START places then, and `label_ride_apply()` has yet to run. The
  label-short pass
  (`fluid_count_label_shorts`) was ABSOLUTE until issue 0123 and vetoed valid moves whenever ANY
  pre-existing naming short existed on a FOREIGN net the gesture never touched. Now the pristine
  enforce snapshot also captures `enf_short_base = fluid_count_label_shorts()`, and the gate refuses
  on `max(0, end_shorts − base) + dev_merges`. Landmine: a schematic can carry a legit-looking
  short at rest (multiple conflicting `lab_pin`/`ipin` names on one net); the gate must never punish
  an unrelated move for it.
- P1 disconnect: ~~still **log-only**~~ the COUNT is still only published (Tcl var
  `fluid_last_move_disconnects`: cascade-sensitive, §5, never compare it). **Since issue 2352
  the END gate refuses on the zero/nonzero question behind it**, `fluid_nets_changed()`,
  asked before `fluid_gesture_free()`: 1 when two pins that were on one net at START are
  apart (a pin was taken off its net: a label carried onto a slanted wire off the grid, a
  branch cut from its run by a dragged label), 2 when two that were apart are on one net and
  the user's own move did not put them together (`fluid_user_joins(1)` and
  `fluid_joins_are_users()`, the picture of issue 1819: a pin or a wire the drag carries,
  landed on other copper, is the user's and stays), 0 otherwise. Published as
  `fluid_last_move_net_change`. **Two things are the user's own and are not asked**, each
  found by a suite that went red without it: a move that took no wire along
  (`connect_by_kissing` and `stretch_select` both 0, read at the END's entry, before they
  are taken down); the joins of a selection turned in place, whose wires
  `fluid_user_picture()` leaves out (`test_move_rail_tail_1825` R23).
  **The move that takes the wires along and adds none is asked since issue 2355**
  (`stretch_select` with `connect_by_kissing` 0: Control-M, the Edit menu's "Move objects
  stretching attached wires", a typed `xschem move_objects dx dy stretch`; until then it
  changed the nets unsaid; asked only where `xctx->stretch_grab_sel` is up too, which
  `select_attached_nets()` writes with the mark: 1 where something was picked at the grab,
  0 where the grab ran on nothing, which is a door pressed with nothing picked: the move
  then waits for its click. **Since issue 2357 that click takes the wires of what it
  picks**: `check_menu_start_commands()` (callback.c, the `MENUSTARTMOVE` branch) finds
  `stretch_select` up with `stretch_grab_sel` 0 and something selected (picked by this
  click, or by a typed line while the move waited) and calls `select_attached_nets()`
  again, which writes the mark 1; it sets `xctx->move_took_wires`, so the session log's
  line of the move carries `stretch`, also where the start is itself a line of the log (a
  start with nothing picked takes no wire when it is given again either). The doors:
  Control-M and Control-Shift-M, the Edit menu's "Move objects stretching attached wires", a typed
  `xschem move_objects stretch` or `kissing stretch`, and with the default keys the key
  `m` when `enable_stretch` is on. The key `m` of the Cadence keys had this all along
  (`MENUSTARTSTRETCH`: its click raises the kissing arm and grabs). Until issue 2357 the
  click of the other doors picked the object up WITHOUT its wires and the move was not
  asked. The mark stays 0 only where no click of a waiting move follows the empty grab: a
  line with a distance and no word after such a start (an older session log), which
  takes no wire and is not asked. A copy that waits takes no wire at its click
  (`xschem copy_objects stretch` typed: the copy goes alone). In the same branch, and in
  the branch of a copy that waits (`MENUSTARTCOPY`), also since issue 2357:
  **a click that finds a move or a copy already in hand** (`STARTMOVE` or `STARTCOPY` up
  with the wait) takes the wait down and answers 0, so the click is the put-down of what
  is in hand and a move goes through the END; the move's branch also takes down
  `MENUSTARTNETS`, so `ui_state2` is what every put-down leaves. The ways the wait and a
  thing in hand stand together: the first click came with Shift held (for a copy, with
  Ctrl too: a click with Ctrl on a waiting move picks nothing), and the ButtonRelease arm
  takes `MENUSTART` down only for a plain release; a door that waits was chosen from the
  Edit menu or typed while a thing was in hand (`leave_draw_for_move()` leaves a thing
  in hand alone and the arm then raises the wait; the keys ask for nothing in hand
  themselves; a door with a word, `stretch` or `kissing`, takes no wire then and arms
  nothing, says one line in the Command window and has its typed line written to the
  log as a comment: the `move_objects` and `copy_objects` arms of scheduler.c, rows W7,
  W9, W10 and L8 to L10); a thing was taken in hand while the move or the copy waited
  (`xschem place_symbol`, a script's `xschem move_objects start`). Before, the click
  called `move_objects(START)` or `copy_objects(START)` a second time: for a move the
  first distance stayed, unasked and with no line in the log (measured by Control-M, the
  block picked first or not, and by the key `m` of the Cadence keys); a copy began again
  and stayed in hand; a symbol in hand was not placed by the click (rows W of
  `tests/headless/test_a_waiting_move_takes_the_wires_of_its_pick_2357.tcl`).
  The mark goes down with `stretch_select`
  at the END, at a move given up and where a door that waited is given up, and the next
  grab writes it anew), **with the one change it makes by itself left out**: no wire is
  put at a pin that stands on another device's pin, so a moved pin leaves the pin it stood
  on (`test_drag_abort_backup_1716` V5/V6 hold as made a move that does; since issue 2360
  the END says it and counts the pins, `fluid_own_parted()`). `fluid_own_partition()`,
  called by `fluid_snapshot_partition()` for such a move alone, writes the partition to
  compare with into `fluid_g.own_id`: the START's ids, and each moving pin that stands on
  a pin of what stays, WITH NO WIRE ON THAT PLACE, in a net of its own. What follows where
  the moving pin is a NET LABEL's and the staying one a device's: the reference keeps the
  device's pin with the other members of its net (the name held them together, and the name
  goes with the label), so the label moved off is REFUSED, "a pin off its net", where its
  name stands elsewhere too, and made where it does not; the device moved off the label is
  made either way (rows N1 to N6 of the issue's suite). A wire's end or
  inside on that place keeps the two together in the reference: the wire goes along with
  the pin, and a result that parts them is asked about like any other. `fluid_nets_changed()`
  reads `own_id` where there is one, else `snap_id`; the joins are asked as for the armed
  move. Its refusal's sentence has its own ending (`fluid_move_said(said, nokiss)`: a plain
  drag, another distance, the move without its wires; the move without its wires first
  where all that was picked is net labels): the armed ending's "Undo that move,
  then make the whole distance in one drag" is not what cures this door. A WIRE picked whole
  and moved by this door off a pin, or off a wire that taps it, is no own change either: it
  is refused (where the wire ends on a pin the armed drag lays a wire from the pin and is
  made; the move that leaves the wires takes the wire away, with its labels: rows C2r, C3r,
  C7.1r, C7.2r and C2, C3, C7.1, C7.2 of `tests/headless/test_label_ride_net_1831.tcl`). Rows:
  `tests/headless/test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355.tcl`. A wire picked whole and dragged off the pin it ends on
  is no third case: the armed drag lays a new wire from the pin to it and the pin stays on
  its net (row M1 of the suite below). The refusal is the P2 one (same snapshot, same
  restore), its sentence `move refused: would take a pin off its net ...` when no short or
  merge is counted beside it. Before it, a move whose three routes all changed the
  partition kept the second ("last resort") and stood with the changed nets. Rows:
  `tests/headless/test_a_drag_never_changes_the_nets_unsaid_2352.tcl` (row J1 is refused by
  the second answer alone; row T4 of `test_label_ride_net_1831.tcl` is the same move with
  the joined pin on the label's net from the start, made).
- **A kissed END is refusable (issue 2352).** `connect_by_kissing()` pushes the undo step of
  a move whose pin stands on another device's pin or on the inside of a wire, so the END's
  pre-commit block pushed none for it, and it took the enforcement snapshot only beside its
  own push: `enf_snapped` was 0 and the gate could refuse nothing, whatever it counted. A
  block dragged by the pitch of its pins comes to that state by the tool's own doing: the
  accepted relay of the first drag carries the net label at a wire's far end along the wire
  and can put it down ON the block's pin, and the next press is a kissed one. Now the pre-commit block takes the snapshot for a kissed fluid stretch too
  (no push), remembers the press's note of the undo list before it is used up
  (`undo_gesture_holds(GEST_UNDO_KISS)`), and a refusal takes out the press's own short
  wires (`wire_doomed_kiss_stub()`: no length, and an id that the press stamped,
  `xctx->kiss_id_before` < id <= `xctx->kiss_id_after`, two fields of the context noted
  round the call of `connect_by_kissing()` at the START of a move and of a copy. They are
  the sheet's own: a press in another window while a move is in hand here writes that
  window's, not these (row X1 of the issue's suite; with the ids in one place for all
  windows that press made the refusal take a wire of no length the sheet held on a pin);
  `check_collapsing_objects()`, which `kiss_take_back()` used for a
  move given up until issue 2355, would also take a wire or a line of no length that the
  sheet held, with no undo step: row T7; and length with selection alone took a wire of no length that
  lies on a pin of the moved device, which the grab selects: row T8) and puts the list
  back as the press found it.
- **A made move that took a drawn wire says so (issue 2352).** `fluid_lost_free_ends()`,
  called by `fluid_check_move_invariants()` before `fluid_gesture_free()`: an end of a
  START wire that the move did not take along (not selected, not grabbed), that no other
  START wire touched (`fluid_start_deg_at()` is 1), that stood on no pin
  (`fluid_g.start_pinxy`, the pins' places taken at the START in the walk of `snap_id`),
  and that no wire covers now. The accept arm of the END says it
  (`fluid_lost_end_said()`); the refuse arm does not. It sees an end left with NO wire on
  it: a piece of the wire left on its free end is not seen (the label road), nor an end
  the move carried. Rows E1 to E8 of the same suite (E5 to E7: a scene for each of the three
  things it leaves out, where that alone decides; E8: a refused try that left an end bare
  says its refusal alone), row P6 by a real pointer and a real key. The edit is held (`modify_hold`) as for every
  refusable END.
- P1 **label strand**: also log-only (`fluid_last_move_label_strands`, `fluid_count_label_strands`,
  wire_label_ride.md S0 / issue 0237). A net label that sat on copper at START and touches none at
  END — the wire translated out from under it and the net silently reverted to `#netN`. A DELTA
  against a START baseline of label instance **ids** (`fluid_g.strand_id`, captured in
  `fluid_snapshot_partition`, freed in `fluid_discard_snapshot`), because 1.7% of the shipped
  corpus parks labels off copper on purpose. "On copper" is **pin-aware** — a wire span OR another
  instance's pin at the same coordinate; 36% of shipped labels sit on a device pin with no wire.
  Deliberately NOT in the refuse signal: S0 is instrumentation, and the rider that will actually
  prevent the strand is S1/S3. This oracle is the only diagnostic those stages have.
- P1 **label leash**: ENFORCED as of `wire_label_ride.md` S1 — and it is the first P1 sub-signal
  that is. `connect_by_kissing()` no longer mints a rescue stub at a `type=label` instance's pin
  (`inst_is_netlabel()`, check.c); instead a per-gesture **rider set** (`xctx->label_ride`,
  `label_ride_capture/apply/free` in move.c) remembers which copper each MOVING label sat on at
  START, and at END a label that left it is projected back on. Three things about that sentence
  are load-bearing and each was a bug in a draft: the test is **"left ITS OWNER"**, not "is off
  all copper" — the weak form lets a drag onto a neighbour's wire, a device pin or another
  label's anchor silently re-attach the label to a different net (R7, spec §14.1); the owner is
  the **collinear RUN** through the anchor, not one wire record, because autotrim splits at every
  attachment point and binding to one half makes the clamp depend on wire array order (§14.4);
  and an owner that no longer contains the START anchor means the owner MOVED (a stretch pulling
  the wire along with the label), where the leash must DECLINE, not fight it.
  Scope, deliberately narrow: LEASH is gated on `xctx->connect_by_kissing`, so only the CONNECTED
  drag changes; the rigid move, the Ctrl+LMB detach and the issue-0238 keyboard stretch paths are
  byte-identical and still strand (the S0 oracle above still reports them). ~~The label ride for a
  moving WIRE (RIDE) is S3 and does not exist yet.~~ **RIDE LANDED 2026-08-06 — see the next
  entry.**
- P1 **label ride**: ENFORCED as of `wire_label_ride.md` S3, behind `label_ride` (default 1). The
  other direction of the same cell: the WIRE moves, rotates or flips and a STATIONARY net label
  follows it, **its own `rot`/`flip` included** (R3, the Cadence behaviour). Same rider set, second
  arm, opposite selection predicate (landmine 16). This is what closes issue **0237** — measured on
  its own repro, `strands` 1 → 0 and the net `#net1` → `VOUT`, in BOTH the stock and the
  `cadence_compat` config — and it removes `connect_by_kissing()`'s wire-endpoint TETHER for labels
  (change #8) in the same switch, so `label_ride 0` restores the stub *and* withdraws the ride
  rather than leaving an end-of-stub label with neither. Not gated on `connect_by_kissing`: the
  rider does not need kissing armed, which closes the *wire-moving* direction of issue **0238**'s
  label half (the label-moving direction stays with 0238's own fix — spec §16.7). Both modes apply
  LIVE as of S3: a second `label_ride_apply()` call gated on `commit_now`, release == stepwise
  measured for each (`test_label_ride.tcl` N8 and V43). Ground truth: `test_label_ride.tcl` sections
  V and U (157 checks), `test_label_strand_oracle.tcl` A/C/D + their `label_ride 0` legacy legs,
  `test_wire_split.tcl` W7b2. Spec §16.
  Related predicate change: `fluid_label_on_copper()` (S0) now delegates to
  `fluid_point_on_copper(x, y, skip)`, whose pin arm **skips net labels** — a naming anchor is not
  copper (§5.2). Without that, two labels at one coordinate each read the other as copper, so both
  can be dragged off a wire with the leash declining and the strand oracle scoring 0.
- P1 **label ride, a wire held by ONE end (issue 2394)**: RIDE gave the label the move's whole
  transform whenever its owner carried any `sel`, so a label on the FAR end of a feed (or
  inside it) whose device was moved along the feed was put one move's distance along the
  lengthened wire: the place it was given is on the wire, so no later test took it back. `label_ride_capture()` now notes in the
  rider (`Label_ride.part`) that the owner is held by one end (`SELECTED1` or `SELECTED2`)
  and the label does not stand on that end; `label_ride_apply_ride()` leaves such a label
  where it is while a STRAIGHT wire of its net (`ride_net_holds()` with `ride_net_is()`)
  still holds that place, and only otherwise goes on to the ride as it was (the corner that
  took the wire away from under it; the wire laid slanted by the rigid relay or by wiring
  that is not orthogonal). The straight-wire test is load-bearing: a label cannot ride a
  slanted wire to a grid point, so a relay that slants a labelled feed was refused for the
  label's pin off its net, and the rows of issues 2352, 2355, 2357 and 2326 that hold
  "refused" for a block moved two pitches of its pins rest on exactly that. With the label left
  on the slanted wire's end the armed move of that block is made (the block 40 lower, the
  relay's wires kept): those rows hold it. A label ON the held end still goes with the pin, a wire carried
  whole (`SELECTED`) still carries its label, and the label a move itself carries (LEASH) is
  not touched. Rows L of `test_through_wire_stays_and_far_label_stays_2394.tcl`.
- P1 **label ride, a slanted wire (issue 2434)**: `label_ride_project()` onto a slanted run gives a
  place between grid points that `touch()` (exact) finds on the wire or beside it by the rounding.
  `label_ride_settle()` takes it from there, for the ride, the leash and `label_ride_lost()`: a grid
  point of the run that no other net's wire passes, else the label's old place, else a wire's end.
  One case is left as it was ON PURPOSE: orthogonal wiring with fluid editing (the refusal
  on or off), a wire that was straight and that the rigid relay slanted, the place beside the wire. The END
  refuses many such moves for that very label (the rows of 2352, 2355 and 2357 that hold "refused");
  settled, the block would move and leave slanted wires. Where the END does not refuse it, the
  label stands beside its wire, as before. Rows of `test_label_on_a_slanted_wire_2434.tcl`.
- P1 **label ride, a crossing (issue 2436)**: a label's pin on a point where another net's wire passes
  joins the two. `label_ride_joins()` asks that of every place the ride or the leash gives, on level, upright
  and slanted wires, and `label_ride_settle()` then takes the free grid point beside it. Not a crossing:
  a wire with the label's own name (read with the label lifted off, or a dragged label names the
  other wire itself) and the wires of a label that stood on both at the START (`Label_ride.tie`).
  Rows of `test_label_never_joins_two_nets_2436.tcl`.
  What was on which net at START (`xctx->ride_net`) is the window's own, as the riders are, and is freed with
  them (issue 2441): one static record was emptied by a drag in a second window. For a label on a wire held
  by one end (`r->part`) `label_ride_settle()` asks the grid points inside and the ends together where an end was the
  nearest place. Rows of `test_label_ride_two_windows_2441.tcl`.
- P1 **what rests on the inside of a held wire (issues 2438, 2439)**: a wire held by one end is laid straight to its other
  end when wires are not kept orthogonal, and what touched it between was left beside it. `wire_rest_split()` runs
  once per commit (END and each live step), right before the leg and attempt snapshots, when the distance is known and
  the undo step is taken: it cuts such a wire at the place nearest to the held end where something that
  stays rests: a pin of a device or a sheet pin, a wire's end that is not taken along, a net label that something
  else holds (`label_ride_anchor_held()`: it ties a crossing). The held piece keeps the wire's index, id and
  selection; the rest is a new, unselected wire. No cut: where the wire as it will lie holds the place (`trim_wires()`
  welds a piece left in line), where a wire of another net passes that place with no end (the cut's end would join the
  two: a device pin on a crossing does not), with `autotrim_wires` (the wire is in pieces there already), and with
  `orthogonal_wiring`. With orthogonal wiring and no autotrim it was tried: more of the nets are kept, but moves that
  kept their nets before do not any more, or are refused. Not covered: a wire carried whole (`connect_by_kissing()` puts short wires at its ends
  only). A pin that moves too and stands on the inside of a held wire gets a short wire first (`wire_rest_tie()`: connect_by_kissing()
  passes over a wire that is held), minted at each commit and gone with the roll-back; its staying end is a place to
  cut at. None for a door that ties nothing, for a turned or flipped selection, where the wire as it will lie holds the pin's
  new place, and where the short wire would run over a pin of another net (`wire_rest_tie_shorts()`).
- **A picked wire between two things that stay, moved along its own line (issue 2440)**: `wire_along_stays()` answers its id, and the
  commit loop passes over it and over the short wires of no length at its ends; the label ride goes on as if it had
  moved. One wire picked whole and nothing but net labels beside it; both ends on a pin or a wire that stays, and no
  wire taken along at either end. The label's span gate in `label_ride_apply_ride()` does not hold for such a wire (its label
  stops at the end however far the drag went), and an END that leaves every label where it was (`wire_along_idle()`) puts
  back the sheet and the undo counters by the way of a refusal, with nothing said.
- P1 **label strand, `cadence_compat` regression as of S2**: `wire_label_ride.md` S2 (2026-08-06)
  stops a `type=label` pin splitting a wire (`break_wires_at_attach_points`) and stops it blocking
  the collinear rejoin (`any_inst_pin_at`'s new skip-labels arg), behind
  `label_splits_wires` (default 0). Connectivity at rest is unchanged — `touch()` is
  interior-inclusive, corpus-verified — and the leash is unaffected. **But the split was MASKING
  issue 0237 for the autotrim user, and S2 removes the mask.** Two rescues key on the endpoint
  coincidence the split manufactured: `connect_by_kissing()`'s wire-endpoint tether (still alive;
  it goes with S3) and `select_attached_nets()`' `endpoint_near` ELEMENT arm. Measured, one gesture
  (label stationary, wire translates, kissing armed): autotrim-off `strands 1`; autotrim-on
  pre-S2 `strands 0`; autotrim-on S2 `strands 1`. So the cadence user now matches the default user
  instead of being accidentally protected — no new failure class, but strictly worse than before
  until **S3/RIDE** lands. Mitigation: `set label_splits_wires 1` restores the mask exactly. Ground
  truth: `test_label_strand_oracle.tcl` D0–D2 / DM0–DM2, `test_wire_split.tcl` `W7b`. Spec §15.3.
  **RESOLVED the same day by S3** (entry above): the ride does not care whether the wire was split,
  so all three rows now read `strands 0` / `VOUT` and `label_splits_wires 1` is back to being an
  escape hatch rather than a mitigation. The D/DM anchors were re-authored to the S3 result and each
  kept a `label_ride 0` legacy leg, so the measurement above is still executed on every run.
- P4: never asserted; relay may legally save diagonals ("electrically correct beats pretty").
- P3/P5/P6/no-dead-copper: produced procedurally by the healer ladder, never verified.
- P7: approximated by prot[] + novelty; never asserted globally.
- P8 determinism: id-counter reset trick + pure-function pass design; asserted only by
  release==stepwise tests.

## 10. Testing (see tests map; traps first)

- **CI is a hole**: run_regression runs `test_fluid_editing` with `--nogui` where it
  SELF-SKIPS → permanent hollow pass; the 52-test wireedit suite and all 16 gesture tests
  are manual-only; GitHub CI xvfb audit is `|| true`. A fluid regression cannot fail CI.
- Tiers: **wireedit** (true headless, `xschem move_objects dx dy stretch`, predicates.tcl
  P1–P7) · **gesture** (real X callbacks `xschem callback $WIN 4/6/5 ...`; keysyms for
  ALT-R; self-skip without X) · **test_fluid_editing** (tip-grab basics).
- Net readback: `xschem resolved_net 0` then `getprop wire <i> lab` — **bare
  `resolved_net` stamps every wire with the selected net and hides shorts**.
- ERC readback: `xschem set infowindow_text {}` then the command, then
  `xschem get infowindow_text` — `statusmsg(str,2)` appends there. Do **not** assert "the net is
  highlighted" after a netlist run: `traverse_node_hash()` highlights every undriven/open net too,
  so the assertion passes with the highlight code deleted. Probe through `xschem list_hilights`,
  which runs `prepare_netlist_structs(1)` without that pass
  (tests/headless/test_signal_short_nohier_0230.tcl).
- `wire_coord` endpoint order is not canonical — normalize before compare.
- Fixture conventions (`tests/from_user/`): `before_N.sch` user pre-state (N = fixture
  generation: before_3→0085-0090, before_7→0099-0104, before_8→0105-0111); `after_M.sch`
  the buggy save (global counter); `preferred_M.sch` hand-authored target (P6 oracle);
  `after_M_fixed.sch` post-fix reference. Much of the corpus is **untracked** — commit
  new evidence files.
- New gesture test: copy the 0111 test shape (~150 lines, self-contained); transcribe
  waypoints from the user's FLUID_TRACE log; RED-first against exact coordinates from
  after_M; prefer HERE-relative fixture paths.
- Every new predicate/check needs a sabotage variant ([[green-but-hollow]]). Two shapes of hollow
  check found in the 0247 work: (a) a predicate satisfied by something OTHER than the fix — `r` on a
  MENU-armed wire "clears the wire arm" is green with the gate deleted, because the shape arm
  ASSIGNS `ui_state2` wholesale; (b) a sabotage run that lies because `make` did not rebuild —
  restoring a file with an old mtime (or rewriting it inside the same second) leaves the sabotaged
  `.o` linked in, so the NEXT variant's red set is the previous one's. **`rm` the object file, do
  not trust the timestamp**, and re-run the clean baseline after every restore.
- **The `move_objects` sub-verbs are lowercase-only, and the mismatch is now a `TCL_ERROR`** (issue
  **0266**, fixed). `scheduler.c` compares `argv[2]` against `"start"`/`"step"`/`"end"`/`"abort"`, and
  a slot that is neither one of those, nor the flag word `kissing`/`stretch`, nor a number
  (full `strtod` parse) is refused with a message naming the token:
  `xschem move_objects: unrecognized argument "END": expected sub-verb start|step|end|abort
  (lowercase), flag kissing|stretch, or a numeric <dx> <dy>`. Both delta slots **of that one-shot
  form** are validated the same way, so `40 END`, `40 {}`, `kissing 40 40` and a truncated
  `move_objects 40` all error too.
  **SCOPE — read this before trusting the check** (measured 2026-08-12, adversary pass of item D10):
  the rejecter guards `argv[2]`/`argv[3]` of the ONE-SHOT form and **nothing else**. Still silent,
  still `atof`/`atoi`, still rc 0: the sub-verb coordinates — `move_objects end END 40` commits at
  `dx=0` (`N 0 40 100 40` where `end 40 40` gives `N 40 40 140 40`), `end 40` commits at `(0,0)`,
  `start END END` anchors at `(0,0)` — issue **0405**; and the trailing transform slots —
  `0 0 1 0 -anchor 50` silently drops the `-anchor` and rotates about the wrong pivot
  (`N 0 0 0 100` vs the full line's `N 100 0 100 100`), `0 0 1` drops the rotation, `0 0 X 0 …`
  reads `atoi("X")=0`, and `40 40 GARBAGE` ignores the tail — issue **0406**. So a truncated
  *emitted* action-log line (the emitter writes `dx dy rot flip [-anchor ax ay] [kissing] [stretch]`) can
  still replay as a DIFFERENT transform with no diagnostic.
  Commit with `xschem move_objects end <dx> <dy>`, `xschem move_objects <dx> <dy>` or
  `xschem paste <dx> <dy>` (all → `ui_state 8`) — and note the `end` form's own deltas are the
  unvalidated ones (0405), so a scripted commit still wants the deltas spelled out literally.
  HISTORY, because it is what a stale test transcript will show: until the fix `xschem move_objects
  END` matched none of the four literals, fell into the one-shot form's `else` and merely armed a
  **deferred menu move** (`ui_state |= MENUSTART`) — nothing committed, no error, and a following
  assertion measured a still-pending gesture. Measured on a pending paste: `ui_state 296 → 65832`,
  and the next ESC still deleted the paste; it cost issue 0244's original control row D its meaning.
  `move_objects END 40 40` was worse: `argc` alone put it on the commit path with
  `dx = atof("END") = 0.0`, writing the document at the wrong coordinate with rc 0.
  The rejecter validates only the TYPE and COUNT of the arguments and runs BEFORE the
  `connect_by_kissing` / `select_attached_nets()` side effects — it adds no state precondition to the
  pure-commit coordinate form (landmine 2 below), and `scheduler_readonly_reject` still runs first so
  a read-only buffer answers "read-only" even for a bad spelling. The arm-on-an-unknown-slot defect
  is **six more verbs wide** and untouched: `copy_objects`, `rect`, `polygon`, `line`, `arc` and
  `circle` all answer rc 0 to `<verb> END` and arm `MENUSTART` — issue **0404**.
- **`move_objects abort` is the constructor for a `STARTMERGE`-without-`STARTMOVE` state**: it
  clears `STARTMOVE` and returns before the END tail's `STARTMERGE` clear, so
  `merge` → `move_objects abort` → `abort_operation` reaches `abort_operation()`'s *second*
  (non-nested) merge arm, which had been assumed untestable headlessly (issue 0244 section C).
- **Constructing a state the product now refuses**: the modal-gesture gates make the co-armed state
  (a live wire draw + a second gesture) unbuildable from any verb, which is what
  `abort_operation()`'s teardown tests need. `xschem test_gate_bypass 0|1` is the test-only seam for
  exactly that; bracket only the CONSTRUCTOR with it, never the behaviour under test, and pin the
  seam itself (default off + it really disables a gate) so a forgotten `1` cannot fake a pass.
- **A GUI-mode test cannot print to stdout unless `--pipe` is given** — and with `--pipe` xschem
  blocks reading stdin, so `after` timers never fire. Drive such a test at SOURCE time with
  explicit `update` calls (`tests/headless/test_statusmsg_hold_0248.tcl` is the worked example:
  synthesized `<Motion>`/`<ButtonPress-1>` through the Tk bindings, then `.statusbar.1 cget -text`).

## 11. Open risks — predicted next failures (verified against source; check before
declaring any wiring feature done, convert to xfail tests when touching the area)

1. **Named-rail blackout**: `fluid_wire_explicit_lab` hard-declines VDD/GND/bus copper in
   EVERY de-shorter → the whole 0094-0106 repair family is inert on real (labeled)
   schematics. All historical fixtures used auto `#net` copper. **MITIGATED (hardening B3)**:
   such a short no longer SAVES silently — the END enforcement gate REFUSES the whole move and
   leaves the schematic byte-identical (test_wireedit_54). The REPAIR gap remains: the de-shorters
   still can't reshape named copper (the jog could safely relax — bump inherits the lab), so the
   user gets a refusal, not a routed result. Relaxing the jog for named rails is the open follow-up.
2. **Mixed-selection rot-free commits sight-unseen** (0093-D2): ~~both diagonal and
   pure-axis `leg_snap` arms require `fluid_startsel_wires==0`; only the rotated arm
   doesn't.~~ **PARTLY FIXED (hardening B2)**: a 4th arm now arms `leg_snap` for
   nlegs==1 rot-free mixed selections, so no mixed drag commits UNVERIFIED
   (test_wireedit_53). The attempt ladder REPAIRS a mixed short only when the relay is
   non-degenerate (a diagonal drop lifts the plow off the row); a **pure-axis collinear**
   mixed drag (after_26 topology, drag along the anchor row) has a degenerate relay the
   ladder cannot repair — that residue is caught by the B3 enforcement gate (rollback-or-
   refuse), not repaired. Push-through stays tool-owned-only, so a mixed pure-axis drag
   still plows at attempt 0.
3. **Multi-pin devices**: ripup's pair-axis derivation `else continue` (:3964-3968) skips
   any non-axis-aligned merged pin pair (transistor gate/drain) → short saved. Whole
   wireedit suite is transistor-free. **Delta-sweep evidence (hardening C4,
   `c4_transistor`):** a leg-across-nmos short from an R18 drag is REFUSED by B3 (repair still
   owed), but dragging the NMOS ITSELF DISCONNECTS its d/s pins (the 2-pin follow set doesn't
   cover a 4-pin device) — a P1 partition change that B3 does NOT refuse (disconnect is
   log-only, §9), so it SAVES **even under enforcement** (an enforcement gap). Pinned as an
   xfail RED in `tests/headless/fuzz/test_fuzz_c4_blindspots.tcl`.
4. **0101 rotatelocal tears** (documented OPEN): strap between co-selected instances (H1),
   wire-grab follower (H2), tolerant-grab vs exact-== owner match (H3) under ALT-R.
5. **1-pin labels have no owner pass**: ripup skips label instances (:3940) and needs a
   pin *pair*; dragging a lab_pin onto foreign copper / legs across label pins /
   label-occupied anchors (0103/0104 prunes require free end on NO pin) are unhandled.
   The wire-stub+netlabel feature mass-produces these shapes.
6. **T-tap on follow-wire interior**: SPANLOSS is only an orientation-chooser input; when
   both L orientations lose the tap, nothing restores it. Pin-less labeled branch variant
   is silent (partition blind).
7. **Jog landing gaps**: pin on a foreign wire's free ENDPOINT (jog needs both-side
   extension, :3854) and 1-grid-pitch parallel channels (bump fixed at ±1 grid, no
   outward search) — direct 0098→0105→0106 series continuation.
8. **Zero-delta early-out transform-blind** (:6187): in-place ALT-R/flip during a fluid
   hold is silently discarded; return-to-origin leaks kiss stubs + consumed undo slot.
   (Of the return-to-origin leaks: the kiss stubs and the undo slot are cured, issue 1976;
   the wire ends the press took are given back, issue 2304, landmine 12. The discarded
   turn is cured for a move, issue 2304, part 3a: landmine 12, also where the pointer never
   moved. A copy by Shift and a drag that is turned and let go where it began still makes
   no copy, and its return now takes the turn's preview and boxes back: landmine 12.)
9. **Rotation lacks the Layer-2/3 + exit-stub machinery** (gates :6788, :6933): rotated
   drops near a straddle save diagonals or shorted ortho where the translated twin routes
   clean; straighten can land arrivals ON a rotated pin (0111 reschedule is rot-gated off).
   The 0110 un-gating argument applies verbatim — audit and un-gate. **PARTLY MITIGATED (0130/0133)**:
   the manhattanize pass — the only shaper on the accepted rotated relay — now runs `fluid_manh_route`,
   which reshapes each relay diagonal into a body-free L / Z / escape-stub route around the
   **PIN-INCLUSIVE** body (`fluid_inst_body_box` = symbol no-text bbox spanning all pins, with a
   box-centre escape-normal exemption for pin feed legs), so the common rotated drag no longer saves
   wires that thread under the pins or a leftover diagonal (test 0130, after_33). REMAINING gap:
   (a) a **fully congested** layout (no body-free route verifies) still falls back to a body-crossing
   route (never worse), the elbow/reroute/exit-stub layers stay gated off — un-gating is the complete
   fix. ~~(b) second incremental drag onto own copper (after_32)~~ **FIXED (0132)**: the phase-1
   re-anchor is now body-aware (rejects a candidate whose leg crosses a moved body → falls through to
   `fluid_manh_route`), and a new END phase `fluid_reroute_body_crossing_feeds` re-routes each moved
   pin whose net threads the body to an outside-body anchor then **verified-deletes** the redundant
   through-body backbone (`fluid_delete_body_crossing_copper` — removes even NAMED copper when the pin
   partition is provably unchanged without it, a first verified crack in the §11.1 blackout). Test
   `test_fluid_rotate_second_drag_0132.tcl`. ~~(§11.9b) STILL OPEN — the PURE-ORTHO variant (after_34)~~
   **FIXED (0132 §11.9b)**: the SAME body-on-own-copper defect via a plain +dx translation of an
   already-rotated body (move_rot==0, accepts at attempt 0, `diag_relay==0`) NEVER reaches
   `fluid_manhattanize_relay_diagonals` (trace: `manhattanize_relay_diagonals: SKIP`) so the 0132
   reroute doesn't fire. ROOT CAUSE (traced, NOT the earlier `place_moved_wire` guess): `place_moved_wire`
   lays a CLEAN +y feed (`100 80 100 90`); the END-cluster **`insert_exit_stubs`** then SLIDES it -x back
   through the body because `get_pin_escape_normal`'s nearest-edge test on the TEXT-INFLATED `inst.x1..y2`
   mis-picks a -x/Left normal for the rot-1 solar_ctl TRIANG pin (a corner pin of an asymmetric symbol),
   so a route already exiting +y straight reads as "bends at the pin → slide". (The reverted hoist of
   `fluid_reroute_body_crossing_feeds` to every accepted fluid stretch false-fired on ordinary 2-pin
   moves and deleted legit copper — that whole approach was wrong; the real defect was never in the elbow
   or a reroute.) FIX: a pin-inclusive body-box guard in `insert_exit_stubs` (move.c ~2046) — if the stub
   or the slid leg would thread the moved instance's OWN `fluid_inst_body_box` (escape-normal exempt),
   DECLINE the slide and keep the pre-slide over-the-top route. Never worse (P3 aesthetic pass; a TRUE
   outward normal slides AWAY from the body and is exempt, so ordinary device feeds are untouched); gated
   `fluid_editing` so the legacy `wire_exit_stub` feature is byte-identical. Test
   `test_fluid_ortho_second_drag_0132.tcl` (P5 promoted xfail→hard check; XPASS), evidence
   `before_10.sch`/`after_34.sch`. Regression: wireedit ALL PASS, all 15 `test_fluid_*` GREEN.
   ~~(§11.9c) the CTRL1 sibling (after_35): BODY-driven backbone shove~~ **FIXED (0132 §11.9c)**: the
   SAME gesture left a second defect on the OTHER pin — CTRL1's stationary vertical backbone
   `N 140 -20 140 100` perpendicular to the move, engulfed by the advancing body (pin (140,80) landed
   mid-run), threading it in the save. PIN-driven shove never matches (needs a parallel stub driven
   past its junction), reroute/delete layers gated `diag_relay`. FIX: `fluid_shove_body_crossing_backbone`
   (move.c) — a per-gesture real-END pass on the accepted PURE-ORTHO path (`!diag_relay`), sited AFTER
   the attempt ladder + trim/cleanup/ownership-normalize on CLEAN committed geometry (an earlier
   mid-gesture siting fought dirty transient state — phantom merges — and was reverted; timing IS the
   fix). Gates: pure-axis, rot-free, `fluid_startsel_wires==0`, pin column strictly inside own body
   box, same-net perpendicular THROUGH-RUN with copper strictly BOTH sides of the pin (excludes
   one-sided escape feeds — the over-fire guard), no foreign pin on the run, no pin-less foreign weld.
   REBUILD: collapse run to pin, ONE new backbone at `fluid_grid_above(body edge)` spanning only
   [pin..attachment corners] (dead overhang DROPPED — shoving it would cross the foreign rail),
   attachments translated, pin re-fed via jog; mem-snapshot + dual verify (restore-START name AND
   preserve-entry geometric partition) with exact revert. Reshapes NAMED copper under verify (second
   §11.1 crack; props copied from the run, never renamed). Test `test_fluid_ortho_ctrl1_shove_0132.tcl`
   (P5 promoted xfail→hard; new P5b WHOLE-NET body-clearance invariant — the after_34 single-wire-check
   lesson — sabotage-verified RED on after_35). Evidence `after_35.sch`/`after_35_fixed.sch`.
   ~~(§11.9d) the SECOND-generation incremental drag (after_36): the one-sided inward feed~~
   **FIXED (0132 §11.9d)**: every subsequent +dx drag re-engulfs the previously-shoved backbone and
   lands the moved pin on the run's END (copper only on the body-interior side), so the feed threads
   the WHOLE body to reach its rail yet reads as a "one-sided escape" — the after_35 shove's
   strictly-both-sides over-fire guard DECLINED it and the through-body wire was saved (the user's
   after_36 complaint, recreated on every incremental drag). ROOT CAUSE: the both-sides gate was a
   crude proxy for "threads the body"; it rejected BOTH the CTRL1 inward feed (bad) and the TRIANG +y
   escape (good). FIX: re-gate on `min(run_hi,ahi) − max(run_lo,alo) > grid` — same-net copper strictly
   INSIDE the body along-span by more than one grid (the user's spec: own copper stays ≥1 grid outside
   the body). A pin mid-run OR a one-sided inward feed both qualify; the TRIANG +y exit (2.5 < grid
   inside) still declines. The downstream rebuild already handles a pin at the run END (span from
   palong + corners, jog re-feed). Also (user request) the shove now fires LIVE on every RUBBER
   live-commit step, not only at the LMB release — the `!commit_now` gate at the call site was dropped;
   release==stepwise-safe because each RUBBER step and the real END both restore-to-pristine and
   re-derive from the total delta (verified: FLUID_TRACE shows `bodyshove … SHOVED` under a
   `what=RUBBER commit_now=1` step and again at `what=END`, identical result). Test
   `test_fluid_ortho_ctrl1_shove_0132.tcl` drag-2 (was xfail, promoted to hard check + drag-2 P5b
   whole-net clearance). Evidence `before_10.sch`/`after_36.sch`. Guards G1–G5
   (`test_fluid_bodyshove_guards_0132.tcl`) unaffected — all first-drag pin-mid-run, identical gate.

   ~~(§11.9e) the DIAGONAL drag (after_37, defect P-D "ref-net-drop"): a moved pin's OWN feed deleted~~
   **FIXED (0132 §11.9e)**: a two-axis drag (delta +20,−10) whose pure-ortho X-then-Y decomposition
   shorts + rolls back to the rigid `diag_relay` fallback. The fallback is repaired ONLY by
   `fluid_manhattanize_relay_diagonals` (the whole `!diag_relay` ortho shove/END battery is gated off);
   its post-accept cleanup `fluid_reroute_body_crossing_feeds` → `fluid_delete_body_crossing_copper`
   DELETED REF's own feed `-60 -140 120 -140` because REF's pin (120,-140) lies strictly INSIDE the
   pin-inclusive body box (under rot1 the symbol-left pins map to the box interior, so the lead must
   cross the box — yet it is clear of the real device-body polygon at y=-140 vs body y[-120,50]). The
   delete's partition-verify passed because a transient relay weld momentarily bridged REF to sibling
   copper; a later prune removed the weld → REF ORPHANED, and the surviving LED net annexed #net1. It
   SAVED silently because a P1 disconnect is not in the B3 refuse signal (`fluid_check_move_invariants`
   returns `short_delta + dev_merges`, disconnects excluded — the documented log-only P1 design). ROOT CAUSE (from the
   trace, NOT the static after-file): at the accepted state both nets were connected (partition_changed
   =0); the corruption is entirely in the diag_relay cleanup's false-positive deletion. FIX:
   `fluid_wire_end_on_moved_pin` — the delete NEVER removes a wire whose endpoint is exactly on a moved
   (SELECTED) instance pin; that is the pin's lead and deleting it can only orphan the pin. Safe for the
   §11.9b self-drop case (there the feed is re-routed body-free first so it is not a delete candidate;
   the deleted stale backbone does not touch the pin). Reproduction NEEDS a real-X multi-motion gesture
   (a single `move_objects` starts from pristine and does not accumulate the RUBBER history the END
   cleanup consumes — it does not reproduce the orphan). Test
   `test_fluid_diagonal_ref_drop_0132.tcl` (self-skips without DISPLAY; geometric pin-touch check —
   `instance_net` reports a phantom auto-name for an orphaned pin and cannot tell connected from
   orphaned). Verified: real gesture REF geom-connected 0→1 pre/post-fix, both top nets stay separate;
   5 fluid suites green; wireedit 57/57. Evidence `before_10.sch`/`after_37.sch`.

   ~~(§11.9f) the DIAGONAL drag (after_37, defects P-A/P-C): CTRL1 vertical left threading the body~~
   **FIXED (0132 §11.9f)**: on the same diagonal drag the CTRL1 x=140 backbone (the moved pin lands on
   it MID-SEGMENT) is left threading x1's body. The diag_relay cleanup
   (`fluid_manhattanize_relay_diagonals` → `fluid_reroute_body_crossing_feeds`) can only RE-ROUTE a
   moved pin's feed to an existing same-net vertex; the nearest outside-body vertex is IN-COLUMN
   (140,100) so the feed never pulls past the body edge, and the verified delete reverts the vertical
   as LOAD-BEARING (only path to the naming label l1). The sideways body-driven shove
   (`fluid_shove_body_crossing_backbone`, §11.9c/d) is the one pass that fixes this — but it derives
   its motion axis from `xctx->delta[xy]` and PURE-AXIS-gates itself off (returns 0) for a diagonal
   delta (both nonzero). FIX: on the diag_relay branch, right AFTER the manhattanize (so wires are
   already Manhattan), run the shove ONCE PER AXIS by scoping `xctx->deltax/deltay` to one axis at a
   time (x-run: deltay→0; y-run: deltax→0; restored after). `delta` is read ONLY at the shove's
   pure-axis gate (6833-6835, verified — every downstream gate uses xmove/pc/palong), so the spoof is
   side-effect-free; each pass double-verifies with exact revert, so a pin whose run is on the other
   axis, escapes the body within a grid, or would short is left byte-identical (never worse). END only
   (rides under the END-only diag manhattanize). Result: CTRL1 shoved to x=160 (one grid past body
   edge 150), pin re-fed via jog; REF/LED untouched (the y-run pass DECLINES REF's horizontal feed).
   Test `test_fluid_diagonal_ref_drop_0132.tcl` extended with P-A/P-C body-clearance checks (same
   gesture; 9 checks). Verified: CTRL1 SHOVED trace, ctrl1_shove 14/14 (ortho path untouched), P-D
   preserved, wireedit 57/57.

   ~~(§11.9g) the DIAGONAL drag (after_37, defect P-B): old-elbow overhangs left dangling~~
   **FIXED (0132 §11.9g)**: the same diagonal drag leaves DANGLING named-copper stubs at the OLD
   pin-riser elbows the moved pin vacated — TRIANG's `80 90 100 90` (free at 80,90) and CTRL1's elbow
   (free at 120,100). The diag_relay stale-feed prune (0108, inside `fluid_manhattanize_relay_diagonals`)
   that should retract these SKIPPED them via the §11.1 named-rail blackout
   (`if(fluid_wire_explicit_lab(i)) continue;`): both overhangs carry an explicit lab. trim keeps each
   fragment SPLIT at the riser T (100,90 / 140,100), so they are WHOLE stubs with no interior junction
   → `fluid_retract_orphan_tail` reaches its DELETE branch, which refused named copper
   (`&& !fluid_wire_explicit_lab(kw)`). FIX: (1) drop the prune's per-wire §11.1 gate so named copper
   reaches the pruner (RETRACT is already name-safe — keeps the wire+lab, partition-verified); (2) add
   `fluid_same_name_survivor(kw,ox,oy)` + an `allow_named_stale` param so the DELETE branch may remove a
   named stub ONLY when its label survives on live copper touching the FAR end AND the partition is
   preserved. The survivor check closes the pin-indexed partition-verify's blind spot (a pin-less named
   net — a `lab=VDD` stub — is invisible to `fluid_loop_partition`, so partition-equal alone would let
   the SOLE carrier of a name be deleted, silently dropping the label); requiring a same-lab survivor
   guarantees the last carrier is never removed. Scoped by flag to the diag_relay prune ONLY (the other
   two `fluid_retract_orphan_tail` callers pass 0 → byte-identical §11.1 delete-blackout); the per-end
   gates (drag-orphaned NOW, not on a pin, START deg≥2 = was a real junction, never a user's deliberate
   deg≤1 named-stub tip) scope it to genuinely stale elbows. Because the prune runs BEFORE the §11.9f
   shove, it deletes the x=140 elbow tails first and the shove then moves a CLEAN CTRL1 to x=160 (no
   residual dead branch). Result: TRIANG = `100 70 100 90`+`100 90 220 90`+`220 20 220 90`; CTRL1 =
   `140 70 160 70`+`160 -20 160 70`+`160 -20 220 -20` — both clean. Test extended (12 checks; the 3 P-B
   checks FAIL without this). Verified: ctrl1_shove 14/14, bodyshove_guards 14/14, rotate_body/second
   green, wireedit 57/57 (incl wireedit_54 named-rail). ALL FOUR after_37 defects (P-A/P-B/P-C/P-D) fixed.
10. **Mid-drag unguarded keys**: Delete and descend 'e' run during STARTMOVE (no
    `!(ui_state&STARTMOVE)` guard) → undo corruption / resurrected geometry / UAF class.
    Sweep the whole key dispatch.
11. **Novelty laundering**: trim's split/weld makes untouched user copper read novel-span
    → straighten reshapes user detours (P7). Fix: id watermark (`id <= START counter` ⇒
    pre-existing) + sub-span-of-START-span test — both strict narrowings.
    **Dual (0139, after_42)**: the OPPOSITE hazard — a MULTI-GESTURE drag SHRINKS a
    pre-existing trunk (its end tracks a moved pin's column, per-gesture snapshot re-captured
    each arm) so it reads novel and the jog-trunk shove WRONGLY skips it, leaving a body-cross.
    Fix: `fluid_wire_pretracked_shrink` re-admits a novel wire that is collinear inside a
    START footprint AND has an endpoint on a moved-pin column. Novelty is a two-sided gate:
    over-fire (laundered user copper) AND under-fire (pin-tracked shrink) both bite.
12. **rot180 relay-bend × manhattanize composition**: the 0102 midpoint bend's anchor-side
    half survives as a dangling saved diagonal (manhattanize gate needs an endpoint
    exactly on a SELECTED pin; stale-feed prune needs START-deg≥2; orphan-stub runs only
    `if(ripped)` in the block the relay skipped).
13. **Corner-slide promotion has no foreign-wire landing guard** (0112 sibling, review
    wf_bfc3c5e4 verified): the perpendicular corner-slide in `compute_wire_slide` rigidly
    translates promoted copper with only pin-corridor vetoes; a slid corner landing its
    span on a label-only foreign net's wire endpoint welds it silently (pin-indexed
    verifies blind, backstop log-only). Same fix shape as the push-through's
    `fluid_pushthrough_new_foreign_contact`; needs its own RED test first.
14. ~~**Ripup jogs the wrong pin → welds 1-grid-apart neighbor buses → cleanup deletes both
    nets** (0134, after_38)~~ **FIXED (0134)** — but the *true* root was NOT the ripup jog
    (static analysis mis-fingered it; runtime tracing corrected it, like 0132 P-D).
    `doc/claude/issues/0134-*.md`. Diagonal drag (-20,-10) of a device with two NORTH-edge
    input pins on parallel buses one grid apart (REF y=-140, LED y=-150). The accepted path is
    END **attempt=0 (leg-split, `diag_relay=0`)**, and the wire that welds REF↔LED is
    **`insert_exit_stubs` (:1996) sliding REF's exit leg one grid north (y=-140→y=-150) onto
    LED's bus** — the documented no-short gap (comment ~:8500: the exit slide can shift a leg
    one grid onto a DIFFERENT net's wire, caught log-only). It had only a body-cross decline,
    no foreign-net decline. **FIX** (2 hunks, gated `fluid_editing`): (a) `insert_exit_stubs`
    foreign-net guard — `fluid_seg_touches_foreign_lab` (:1996) + decline (:2094): DECLINE the
    slide if the stub/leg touches a stationary wire of a different net label (P3, never worse);
    (b) pure-ortho body-shove **per-axis spoof** (:8705): a diagonal drag now accepted on the
    pure-ortho path needs `fluid_shove_body_crossing_backbone` fed ONE axis at a time (it
    pure-axis-gates off a diagonal delta) — mirrors the §11.9f diag_relay site (:8680); restores
    the after_37 CTRL1 x=160 shove that (a) exposed. RED test
    `test_fluid_diagonal_neighbor_bus_0134.tcl` 10/10; ref_drop_0132 12/12; exit_stub_0111 20/20.
    **0135 D1 (follow-on of hunk-2, FIXED)**: the per-axis spoof made the shove run on diagonal drags,
    exposing an over-fire — on a SW diagonal (−10,+20) of solar_ctl the y-run shove dragged REF's
    HORIZONTAL escape feed one grid past the FAR (south) body edge (`ct=100`), threading the whole body
    (after_39). `dirpos` (motion "ahead") mis-models a pin whose real escape is on the other axis. FIX:
    an escape-side decline gate in the shove (:7074) — DECLINE when the pin's lead escape normal opposes
    the relocation dir along the shove axis; legit CTRL1 shoves (escape ⊥ shove axis) untouched.
    `doc/claude/issues/0135-*.md`, test `test_fluid_diagonal_shove_throughbody_0135.tcl`. **0135 D2 (FIXED,
    route-quality, candidate #1 / §11.9a)**: the same drag left REF's declined feed exiting perpendicular-WEST
    grazing the body top, not NORTH along its lead normal. Root (trace, not static — the P6 hypothesis was
    wrong, P6 is never called for REF): after leg-0 the `move_regrab_follow_set` re-selects REF's feed as
    `SELECTED`-whole, so leg-1 takes `place_moved_wire`'s pure-translation branch and the fixture's horizontal
    orientation is preserved (grazing once the body moves under it). FIX: `insert_exit_stubs` turns its
    single-grid slide into an OUTWARD SEARCH `d=1..6` for grazing feeds (own-body → continue; STATIONARY body
    → break/decline; foreign short → continue), walking REF past LED's y=−130 to a clean y=−140 north exit;
    non-grazing keeps `dmax==1` byte-identical. Dissolves D1 at the source in this fixture. Test extended (9
    checks, 3 D2 RED pre-fix); wireedit 57/57 (the STATIONARY-body break closed a 0090-staircase regression).
    **STILL LATENT (no test reaches it after the fix, so NOT fixed):** the ripup jog
    (`fluid_ripup_foreign_pin_short` :4220 → `fluid_jog_pin_off_backbone` :4071) CAN still jog
    the wrong pin (walks pin-pairs **in index order**, reaches the non-invader first) and its
    verify (:4188) is **pin-pair-indexed + single-pin-net BLIND** (orphaned/merged singleton
    ids :2483 ≡ START singleton :2481 → `partition_changed()==0` masks an orphan/weld). Add its
    foreign-touch + no-orphan guard WITH a test that forces attempt=1 before touching that
    load-bearing function. **Route-quality (defect C) — ROOTED (candidate #1)**: `get_pin_escape_normal`
    now derives the moved pin's outward normal from the symbol **lead geometry**
    (`get_pin_lead_normal`, move.c: pin-rect-centre tip → the `L` lead line ending there → tip−inner,
    rotated by the inst rot/flip) instead of the text-inflated-bbox nearest-edge PROXY, gated
    `fluid_editing` (legacy `wire_exit_stub` path byte-identical; ambiguous/absent lead falls through
    to the proxy). This feeds the P6 L-elbow bias (`fluid_p6_bias_ml`), so TRIANG (solar_ctl rot1,
    symbol +x lead → world +y/south) exits VERTICALLY rather than staircasing — and nmos4 bulk `b`
    (near-centre) now escapes +x (its lead) not the proxy's −y (into the body). The raw ml default
    (`recompute_orthogonal_manhattanline` actions.c, |dx| vs |dy|, tie→ml=2) is unchanged but overridden
    by the p6 bias when a lead resolves; `dir=in|out` (electrical) is NOT used. Test
    `tests/headless/wireedit/test_wireedit_28_escape_normal.tcl`.
15. ~~**Body engulfs a same-net trunk NOT incident to a moved pin → saved through the body** (0136,
    after_40)~~ **FIXED (0136)**. SE diagonal drag (+60,+30) of solar_ctl; accepted END attempt=0
    leg-split (`diag_relay=0`, pure-ortho). CTRL1 reaches its label through a STATIONARY x=140 trunk the
    advancing body now engulfs, connected to the moved pin (150,100) through a JOG (150,130)→(140,130) —
    so the trunk column x=140 is NOT any moved pin's column. `fluid_shove_body_crossing_backbone` is
    pin-incident (seeds the run at the pin's OWN column :7056/:7067/:7077) → invisible (all pins decline
    `corners=0`); the diag_relay reroute/delete is gated off on the ortho path AND its nearest-outside
    anchor is the pin's own riser end (the §11.9f situation that needed a SHOVE, not a reroute). FIX: new
    `fluid_shove_jog_separated_trunk` (pass catalog) — TRANSLATE a PRE-EXISTING, LOAD-BEARING (bridge),
    jog-separated same-net trunk 1 grid past the crossed body edge (x=140→170) + re-anchor attachments,
    body-free + DOUBLE-verified, exact revert. Two over-fires gated during dev: a NOVEL detour leg
    (novelty gate, wireedit_36 j) and a REDUNDANT user-ring edge (bridge gate, wireedit_45 U/T).
    `doc/claude/issues/0136-*.md`, test `test_fluid_jog_separated_trunk_0136.tcl` (RED→GREEN, self-skips
    without X); wireedit 57/57. **DEFERRED (defect 2, `neighbor-net-riser-near-miss`):** REF's #net2
    riser `130 -130 130 -110` crosses the LED #net1 rail at (130,-120) — a 4-way crossing, NOT a short
    (no endpoint coincidence); a separate REF/LED routing near-miss, no test yet.
    **NOTE (0136 defect 2, superseded analysis):** the REF/LED crossing is TOPOLOGICALLY FORCED, not a
    routable defect — REF{pin,src} and LED{pin,src} interleave on the convex hull (the two nets are
    LINKED), so a crossing is forced by the Jordan curve theorem for ANY routing; before_39 carried it
    too (at (-50,-140), near the sources), the drag only RELOCATED it to the pin-exit. There is also no
    invariant against different-net wire crossings (WIRING §9: P1/P2/P3/P4/P5-BODY/P6/P7 — none forbid a
    wire-wire cross; a non-endpoint cross is electrically correct, drawn with no junction dot). Left as-is
    (WONTFIX class): not an invariant violation, and unremovable without moving a fixed terminal.
16. ~~**Push-only pipeline leaves un-reclaimed retreat slack → non-minimal copper** (0137)~~ **FIXED
    (0137).** Minimum copper is a first-class goal on EVERY move, not just P3/P5 compliance. The
    push-through slide shoves a moved pin's perpendicular jog OUT on approach but nothing pulls it IN on
    retreat; the stretched escape stub becomes pre-existing copper the straightener's novelty gate
    protects, so the overshoot grows 2·δ per round trip (before_41: up30/dn30 → copper 130 vs minimal 70,
    unbounded). FIX: `fluid_jog_is_moved_pin_escape_overshoot` re-admits exactly that reversal shape into
    `fluid_straighten_reversals`, whose verified 0111 pin-landing slide compacts it to the 1-grid escape;
    narrow (moved pin only = P7 guard; rot==flip==0; reversal-only = shorten-safe), never worse by the
    pass's own exact-revert verify. `doc/claude/issues/0137-*.md`,
    `test_fluid_compact_escape_stub_0137.tcl` (RED→GREEN), wireedit 57/57.
    **Extended by 0138 (FIXED):** the reclaim BAILED on explicit (named) nets, so `after_41`'s TRIANG/CTRL1
    crossbars stayed stranded (y=150/160) while the auto `#net` pins compacted. Fix opens the escape-overshoot
    to named nets (buses excluded; verify keeps it rename-safe), adds an OUTWARD SEARCH (nearest verifying
    row when a sibling holds the 1-grid row → CTRL1 y=140) and a BODY GUARD on every overshoot slide (so the
    named-net reclaim never plows a device — keeps 0136 fixed). `doc/claude/issues/0138-*.md`,
    `test_fluid_compact_named_crossbar_0138.tcl` (RED→GREEN, 13/13), stable fixpoint. **STILL OPEN (min-copper
    family):** multi-jog staircases whose whole run could shift. Extend the predicate family RED-first as
    cases surface.
17. ~~**Second gesture buries a pin-tracked trunk in the moved body** (0139, after_42)~~ **FIXED (0139).**
    Sibling of 0136, SAME fixture/symbol/pass. A TWO-gesture drag of solar_ctl: gesture 1 drags the LED
    `#net1` crossbar to y=−130 (clear then), gesture 2 advances the body top to y=−140 engulfing it; the
    moved pin's stub stretches south to the trapped elbow (80,−130) → crossbar threads the body. The 0136
    `fluid_shove_jog_separated_trunk` — the pass built for exactly this — declined for TWO independent
    over-strict gates: (a) its `!fluid_wire_is_novel_span` PRE-EXISTING gate read the crossbar as
    this-drag copper because gesture 2 SHRANK its span (x2 90→80, the end tracked the LED column; per-arm
    snapshot re-capture — landmine 11 dual); (b) its pin-partition LOAD-BEARING gate is BLIND to a
    SINGLE-PIN net (`#net1` = LED + dead-end rail). FIX (3 parts): `fluid_wire_pretracked_shrink`
    re-admits a collinear-inside-START, endpoint-on-moved-pin-column shrink; a WIRE cut-edge fallback
    (flood with run doomed) for the 1-pin case; and the side loop STEPS the target grid-by-grid past a
    NEIGHBOUR net (REF `#net2` at y=−170 → `#net1` to y=−180). Result: crossbar y=−130→−180, body-clear,
    nets distinct (the rail's mid-span crossing of #net2 at (−50,−170) shares no endpoint → benign, per
    0136 defect 2). `doc/claude/issues/0139-*.md`, `test_fluid_second_gesture_body_cross_0139.tcl`
    (RED→GREEN 13/13, baseline fails exactly the 3 body-cross checks), wireedit 57/57, 0136 11/11.

15. ~~**A user-authored `#` label is read as regenerable by the fluid label guards**~~
    **FIXED (0162)**. `fluid_wire_explicit_lab` (~:2945) returned `lab[0] != '#' ||
    strpbrk(lab, "[:")` and the H2 doom guard (~:3196) exempted `lab[0] == '#'`; both now test
    `is_auto_net_name()` (strictly `#net<digits>`), so a user-authored `lab=#foo` is protected
    like any other name. The symptom was worse than "drops a label": `fluid_wire_explicit_lab`
    is the **universal named-copper decline** consulted by 12 call sites, so a `#foo` net was
    reshapeable by every de-shorter (measured on the 0105 topology: a `#foo` backbone was
    rebuilt as a jog, 16→17 wires, where a `VDD` backbone is a blackout and the move is
    REFUSED; and on the 0088 loop, 2 of the user's 4 wires deleted). The direction is monotone
    (`is_auto_net_name` ⊂ `[0]=='#'`) — it can only protect MORE copper — and a sweep of every
    committed `.sch`/`.sym` found zero non-`#net<digits>` `#` labels, so nothing in-tree moves.
    **Consequence to know:** a `#foo` net now inherits the named-rail blackout of risk §11.1 —
    the de-shorters decline and the END gate REFUSES instead of rerouting.
    **Caveat:** the H2 half has **no discriminating fixture** — sabotaging it either way changes
    nothing, and a 36-shape sweep on an H2-only diagnostic build found zero differences (the
    branch only fires when the loop pass would doom the LAST carrier of a name, which a
    lab_pin-named net never presents). Kept as policy alignment, verified by inspection only.
    `doc/claude/issues/0162-*.md`, test `test_wireedit_58_user_hash_label_0162.tcl` (9 checks,
    three-way VDD/`#foo`/`#net99` comparison so it cannot pass by blanket-protecting `#`).

18. **`cut`/`delete` leave a live gesture pointing at freed objects** (issue 0242 census, measured
    2026-08-08): with a placement preview armed, `xschem cut` / `xschem delete` remove the preview
    instance but leave `ui_state == 16416` (`SELECTION|STARTMOVE`) with `instances == 0` — a
    STARTMOVE whose moved set no longer exists. It self-heals on ESC (`move_objects(ABORT)` finds
    nothing to restore) and produced no orphan and no stuck flag in the census, so it is NOT the
    0242 defect and was left alone. It is still a dangling-gesture window of the §11.10 family:
    any pass that walks the move set between the free and the ESC is walking freed ids, and the
    same shape reached from a path that DOES iterate (a fluid RUBBER step, a live re-derivation)
    is the UAF §11.10 predicts. The general fix is the one §11.10 wants anyway — a gesture that
    owns its object set and is closed when that set dies, not a bit that outlives it.

19. ~~**After an accepted rigid relay a wire the user drew to a free end can go, unsaid**~~
    **CURED for the three places that were found (issue 2326, its second part).** A device
    whose pins stand one grid pitch apart with a wire on each, moved by one pitch along the
    row of its pins: attempts 0 and 1 change the partition and are rolled back, attempt 2 (the
    rigid relay) is accepted with the drawn wire still there, and step 13
    (`fluid_manhattanize_relay_diagonals()`) then lost the run to the free end at one of
    three lines, each behind a partition verify that cannot see copper with no pin on it:
    (a) **phase 1, the re-anchor** (`fluid_try_reanchor()`, called for each relay diagonal):
    the drawn wire, now a diagonal from the moved pin to its own free end, was re-anchored to
    the closest copper of the pin's net; the free end went with it (the wire gone whole).
    (b) **the feed of a moved pin** (`fluid_reroute_body_crossing_feeds()`): the feed is the
    first wire at the pin in index order, and a wire the user drew stands before the lead the
    relay adds for a label on that pin. Where the pin's net crosses the moved body (a lead or
    a drawn wire along the side of the box is enough), the drawn wire was laid anew from the
    pin to the nearest place outside the box, the label's: its free end gone, or, where phase
    2 had made it an L, its second leg left on nothing; and the new route beside the lead
    closed a small loop at the pin. (c) **the verified delete**
    (`fluid_delete_body_crossing_copper()`): once (b) leaves the run alone, a leg of it that
    lies under the moved body is "stale through-body copper" of the pin's net, and the
    delete's verify passes for it. All three now ask `fluid_run_is_users_free()` (§6): (a)
    skips the re-anchor and lets `fluid_manh_route()` shape the diagonal from the pin to the
    free end; (b) takes the next wire at the pin that is no such run for the feed (none: the
    pin has no feed to lay anew), unless the anchor is a place of the run itself (its own end
    or corner: laid anew to that it keeps its end, as before); (c) never deletes a wire of
    such a run. The trace names each (`FLTRACE bodycross: feed [...] of moved pin ...
    re-routed to anchor`, `... is a run the user left free, the anchor ... is not on it`,
    `KEEP a run the user left free`; the re-anchor's line was there). Rows: group D of
    `tests/headless/test_free_end_stays_when_its_device_is_dragged_2326.tcl` (a block of the
    suite's own, five pins 20 apart on one side and one on the other; each of the three lines
    and each test inside `fluid_run_is_users_free()` has a row that is red without it).
    The question knows a free end that did not move and one that moved with the selection:
    with the device AND its drawn wire selected (a click, a
    Shift-click) the wire's free end stands, after the move, where the START snapshot has
    nothing; read there, its START degree is 0 and (b) took the wire for the feed again
    (dragged by one or two pitches, or by `m`). `fluid_end_was_users_free()` reads such an end
    at the place the selection took it from; rows D19 to D23 and L3 of that suite.
    **Still open.** (0) A RING of wires at a moved pin (it leaves the pin and comes back to
    it, no free end) is still taken for copper of the net: its first wire is laid anew to
    the anchor, the rest is deleted or pruned, and a loop of the lead and the new route is
    left. Older than issue 2326; row D17 of that suite holds it as it is, so a cure turns
    that row. (1) After the cure a run the user drew can lie UNDER the moved body
    (the block was moved onto its free end): it is kept, and nothing says so. (2) Other
    passes of the END that delete or re-lay copper behind a pin-indexed verify were not
    read for this blindness; the sweep that found the three places draws one straight wire
    from each pin of three benches and no other shape. (3) With a
    flip in the middle of the drag (Shift-F) a run still goes in some trials of that sweep,
    unsaid, by three roads that are not this question: the flip lays the drawn wire ON the
    moved pin's own feed, step 7's trim merges the two and (b) re-routes the feed (no run is
    left to ask about); a pin symbol flipped onto the wire's own free end makes it a wire of
    no length (step 6); a net label flipped (the label ride). (4) A wire drawn INTO the
    block's own body from one of
    its pins, the block moved both ways at once so that a neighbouring pin lands on that
    wire: no route of the END is clean (`partition_changed` is not 0 in any of the three
    attempts, `(last resort)`), step 13 does not run, the cleanup pass removes one wire in
    the result that is kept and the END says so once. Why the note of the press does not
    hold the wire there was not looked into. **The result that is kept there has other nets
    than the START** (pins of the block on their neighbours' nets), and so has the same
    block moved straight down across that wire, where nothing is said at all: a move that
    changes the partition and is kept is issue 2352, older than this risk and wider (it
    needs no drawn wire: the bench's block dragged by the pitch twice; the suite's block of
    group D dragged by two pitches). **Since issue 2352 such a move is refused** (§9: the
    END gate asks `fluid_nets_changed()`, and a move whose press put short wires at its
    pins is refusable): the kept "last resort" result that leaves a pin on another net no
    longer stands, so shape (4) is refused both ways, and so is the block of group D
    dragged by two pitches (rows R3, D12, D18 and D20 of that suite hold the refusal).

20. **A T at the far end of the leg at a moved pin: the other half of the bar was left
    slanted** (older than issue 2390; CURED by issue 2393, §7 item 24). `insert_exit_stubs`
    dragged every wire end at the leg's far end one grid along the pin's normal; where the leg
    is one half of a bar with a stem at the joint, the other half got one end moved sideways.
    It showed after a device at the bar's end was moved sideways and after a move of the whole
    sheet, on sheets with no thick wire. Two cures were tried in issue 2390 and taken back,
    and what each met is why the cure is shaped as it is:
    - **decline at every such far end**: the exit stub is no longer made at a tapped leg
      (`test_wireedit_31` goes red), and where the stub is what takes the feed off its own
      device's edge the whole move is refused;
    - **slide the leg alone, its new end onto the stem's middle**: no slanted wire, but the
      leg is then tied to the stem BY TOUCH (§1.2), made after the END's own tidy has run.
      The move's passes do not carry such a tie: the next move of a device at the stem's far
      end was refused where it was made before, and with `fluid_enforce_invariants` off it
      was made and a pin came off its net.
    The cure leaves ENDS at the joint: the stem is cut where the leg lands, in the same pass;
    where there is no stem to land on the pass declines. It was read by a differential on the
    tree's own sheets, one move and two moves in a row (the figures are in the receipt of
    issue 2393). STILL OPEN beside it: a move that falls back to the engine's last resort
    (a device whose pin sits ON a through wire) lays slanted wires by design; that is not this
    pass.

21. **A bare joint of a thick and a plain piece in a feed: what the decline of item 24 (§7)
    leaves undone** (issue 2390; OPEN). (a) The moved pin gets no exit stub there, and the
    outward search that walks a feed lying along its own device off it is not reached, so a
    connected move can be refused where the same sheet all plain makes it. (b) On a sheet
    with a thick and a plain piece in one line more connected moves are refused than on the
    same sheet all plain, and some the other way round, most of them with no decline of the
    pass; the cause was not looked for (the clean-up passes leave a thick wire out, §1.3).
    (c) A refused move leaves the sheet as it was; with `fluid_enforce_invariants` 0 the
    same move is made and can end in another circuit. The figures are in the issue's
    receipt. Such a joint is made only by the wire's `Thick` option or by hand in a wire's
    properties.
22. **A drag there and back can leave a wire of one snap step from a fed pin into its block's
    body, one end free** (issue 2386, its Open 2 and 3; older than issue 2352). CURED by issue
    2428 where nothing is edited between the two drags: the way back gives the kept sheet
    (§2.2, "the way back"). OPEN with an edit in between. A block with three or more fed pins in one column, dragged
    along that column by two pin pitches where the rigid relay is the move kept, let go, and
    dragged back. The order of the feeds in the file is no condition: it only decides which
    way the first drag is made. The cause, from the trace: in the FIRST drag
    `fluid_manh_route()` makes the relay's slanted feed square with its first leg one snap
    step TOWARD the box, so the feed's long leg reaches one snap step past the pin column
    (`manh: ... -> 3-leg route via (...)`, then `fluid_reroute_body_crossing_feeds()`: `KEEP
    moved-pin lead`). In the drag back no pass lays anything: the pin's leg goes with the pin,
    the middle leg shrinks to no length, the pin's leg comes to lie on the last snap step of
    the long leg, `trim_wires()` cuts the long leg at the pin and the step beyond stays a wire
    of its own. The END's passes that take leftovers out take only copper that is new in their
    own move (section 4), and to the drag back that step is copper of the sheet. The nets are
    kept and the netlist is the same bytes; nothing says it. One gesture that goes and comes
    back before the button is let go leaves nothing. With a label on a pin of the other side
    and no wire drawn from it (the label stays there on three pieces, §7 item 24) a second such
    step is left at the label. Row `H2386-C4b` holds the cure of the first.
23. **With one leg of a drawn corner picked, a rest of a label's short wire stays with a free
    end** (issue 2386, its Limits and Open 4; OPEN, not cured there). A wire drawn from the
    labelled pin up and then sideways to a free end, the first leg picked with the device, the
    pin taken into the row of the other leg beyond its free end. `label_ride_drop_tails()`
    goes on over the corner (both ends there were held) and its search for "a free end the
    user drew and the move did not hold" reads the START record only: it cuts the piece back
    to the unpicked leg's free end, which the move slid away with the picked leg. The search
    would have to ask whether a wire still ends on that place now. Row `H2386-K5` holds the
    rest as it is; with both legs picked nothing is left.

Below-cut (quality, keep on radar): elbow legs through pin-less stationary bodies (no
body class in `fluid_ml_hazards`); two moved devices sharing a channel (NULL node treated
as same-net :5681-5707); bus quality debt accumulates monotonically (every cleaner
declines buses); stacked coincident pins poison `fluid_geo_snap_id`.

## 12. Structural backlog (agreed direction; sequence matters)

R1 **CI wiring** (0.5-1d): wireedit + gesture tests under xvfb as hard gate; fix
full_audit is_skip; commit the untracked repro corpus. Prerequisite for everything.
  **LANDED 2026-08-09 (issues 0350/0351/0352), with one correction to the plan above.**
  `full_audit.sh`'s `is_skip` was unanchored *and* ranked ahead of `is_pass`, so a token
  inside a check name scored a whole passing suite SKIP — and SKIP can fail neither the
  audit nor CI. It is now line-anchored, guarded by `has_failure()`, and the chain is a
  testable `classify NAME OUT EC` verb locked by `tests/headless/test_audit_classifier.tcl`.
  The gesture suites did NOT go behind xvfb: all eleven are measured to pass with
  `DISPLAY` unset (eight of them outside `full_audit`'s `nogui_tests`), so they went into
  the cheap deterministic `Headless gate` step with `AUDIT_MIN_PASS` == the exact suite
  count — that floor is what makes a PASS→SKIP flip fail CI. The wireedit suite was
  already a hard gate (hardening plan A3). The "untracked repro corpus" turned out not to
  be a corpus: `_g5/_g6/_g10/_g11/_*fixtures/` are dead July diff-dialog scratch referenced
  by no test, and `undo_link_child/` is test leakage — inventory and cleanup recipe in
  issue 0352. Only `tests/headless/test_descend_inert_class.tcl` was genuinely missing
  from the tree and is now committed and gated.
R2 **`Fluid_gesture` context struct** (2-3d): replace the file-scope statics; lifecycle
arm-at-START/free-at-END; enables per-pass harness (`xschem fluid_pass <name>`).
R3 **Unified predicate layer** (2d): one deg_at (degenerate skip), one touch body, one
foreign-copper guard (reach-set), one tolerance policy, one `fluid_wire_eligible(w, bits)`.
R4 **Pass table + contracts** (2-3d): {name, gates, verify_direction, mutation_class,
after:...} driving the cleanup cluster; per-pass decline-reason trace; idempotence checker
(run cluster twice = fixpoint — the 0111 oscillation oracle).
R5 **Split move.c** (2-4d after R2-R4): fluid_verify.c / fluid_predicates.c / fluid_heal.c
/ fluid_place.c; add `pin_coord_asof(phase)` accessor.
P0 **Enforcing END gate** (~2-3wk with txn primitive): promote
`fluid_check_move_invariants` from log-only to rollback-or-refuse on every commit path —
the single highest-leverage change (kills class A+B ≈ 11 historical issues).
P1/R6 **Incremental connectivity** (id-keyed union-find maintained through the store.c
funnel): kills the ~30 full floods/gesture and O(W²) verifies — the ceiling on per-step
routing. P2 **birth/purpose metadata** (origin gesture + served anchor per wire id): makes
the stale-anchor family a query. P5 **occupancy index**: prerequisite for the spec's
A*/Lee solver. **Anti-recommendation**: do NOT build the Phase-6 solver before R2-R4 —
it would just become pass #10 in the soup.
Process: delta-sweep fuzzer over before_3/5/7/8 × grid×[-15..15]² × {plain, m, ALT-R,
ALT-R², split-gesture} asserting {partition clean, Manhattan, no novel deg-0 end, no
novel copper through bboxes, length ≤ k·Manhattan-distance} — would have caught ~11 of
the historical issues pre-user.

## 13. Symbol quick map

`move.c`: move_objects :5986 (START :6009, RUBBER :6112, END :6154), place_moved_wire
:1149, compute_wire_slide :1539, insert_exit_stubs :1816, escape normal
get_pin_escape_normal :1896 (0134: lead-geometry primary source `get_pin_lead_normal` just above it,
fluid-gated; proxy is the fallback), snapshots :2262-2328, novelty :2432-2478, partition/verify
:2232/2378/2496/3641, healers (§4 table), obstacle router :5148, restore/discard
:5935/5955, regrab :5975, invariant check :5869, FLTRACE :1986.
Track-D gesture context: `typedef struct {...} Fluid_gesture` + the one instance `fluid_g`
(declared ahead of the first consumer, ~:1437) hold the four START snapshots AND the folded
hidden-parameter scratch (slide_pushthrough_on / leg_future_* / stretch_premove_* / *_doomed_from);
lifecycle `fluid_gesture_arm` / `fluid_gesture_free` (the latter also called by clear_schematic).
Since issue 2448 `fluid_g` is the record of the CURRENT tab or window: it lives in `xctx->fluid_gesture`,
made and freed with the context (`fluid_gesture_make` / `fluid_gesture_drop`).
Track-D pass table (D3): `Fluid_pass` typedef + FLUID_PASS_* gate bits + `Fluid_verify_dir`/
`Fluid_mut_class` enums + `static const Fluid_pass fluid_end_passes[]` (all just after
fluid_manhattanize_relay_diagonals); the END cluster driver loop lives at the old call site
inside move_objects (§3 step 9). Observability + oracles (D4/D5/D6, same region after the table):
`fluid_pass_skip_gate` (SKIP-reason name), `fluid_wsig_*` (id-keyed changed-count / geom-set
compare), `fluid_dump_wires` (FLUID_TRACE_DUMP), `fluid_end_cluster_idempotence_probe`
(FLUID_IDEMPOTENT_CHECK, called after insert_exit_stubs), `fluid_harness_snapshot_arm` /
`fluid_harness_run_pass` (the `xschem fluid_snapshot arm` / `xschem fluid_pass <name>` verbs in
scheduler.c `xschem_cmds_f`). Env knobs: FLUID_TRACE (per-pass firing + changed=N),
FLUID_TRACE_DUMP (wire-array dump), FLUID_IDEMPOTENT_CHECK (fixpoint oracle; `run_wireedit.sh
--idempotent`). All default-off / byte-identical.
`select.c`: select_attached_nets :1579, select_wire fold :1040.
`callback.c`: cadence drag :6213-6268, 'm'/'M' :4796-4891, mid-drag transforms
:4592/:5100/:5124 (ALT-R/F/V coerce ROTATELOCAL→group via `connected_drag_group_transform`
when >1 user object, issue 0114); placement-commit latch `place_click_committed`
set at the end_place_move_copy_zoom press site, consumed at handle_button_release top
(forces mouse_moved=1 to suppress the cadence deselect-others, issue 0113).
`check.c`: trim_wires :182, maintain_wire_segments :725, break_wires_at_attach_points :672.
`store.c`: wire funnel :339-468. `netlist.c`: prepare_netlist_structs :1663,
get_inst_pin_coord :753, touch → clip.c:234. `xschem.h`: xWire :497, ROTATION :386,
sel macros :258, fluid xctx fields :1286-1299.
Tcl feedback to user: `ciw_echo` ([[ciw-feedback-channels]]), never puts/statusbar.

**Maintenance**: when you fix a wiring issue, update §11 (retire the risk or add the new
one), the pass catalog if a pass changed, and the ordering list if the pipeline moved.
