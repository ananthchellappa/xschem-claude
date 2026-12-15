# R15-Z: a sheet file that holds a wire of zero length no longer leaves the wire table stale (issue 2331)

Item Z of the fourth batch of the twelfth round. Builder's receipt; nothing is committed. Base:
`ee873322f` (the copy's head and the `tree=` of the new stamp). Copy: `/home/analog/g15z`; the
code before, built, read only: `/home/analog/g15base`. Probes, chains, logs: `/home/analog/gbs15/R15/Z/`
(`probes/`, `chain_*.sh`, `run.sh`, `logs/`, `out/`, `sheets/`). The finding: F1 of
`/home/analog/gbs15/driver/verify15_C2.md`. No card of the user's: the item is a memory fault
found by a reader, built on the driver's brief.

**Functions changed (full names):** `check_collapsing_objects()` and
`fluid_retract_orphan_tail()` (`src/move.c`), one statement each, `xctx->prep_hash_wires = 0`
where a wire was dropped. **Not changed** (read only, other items'): `move_objects()`,
`remove_move_orphan_wires()`, `handle_button_press()`, `pins_in_pick_radius()`, `set_modify()`,
`save_schematic()`; also not `wire_delete_compact()` (`src/store.c`), `load_schematic()`
(`src/save.c`), `hash_wires()`, `update_conn_cues()`, `wire_iterator_next()`. **Tests:** new
`tests/headless/test_zero_length_wire_in_file_2331.tcl`, registered in both lists of
`tests/run_regression.tcl` (before `headless/test_no_untitled_litter`). **Papers:**
`doc/claude/issues/2331-*.md`, landmine 23 of `doc/claude/WIRING.md` section 7, one lesson at
the end of `doc/claude/TEST_LESSONS.md` section 6, this receipt. `doc/claude/issues/NUMBERING.md`
is not edited (the driver's, at the landing). **No tip-of-the-day question:** nothing a designer
does changes; a picture that was wrong in a rare file is right.

## What is built

### The cause, as traced

What the reader left open ("what built the table before the drop"):

1. `load_schematic()` (`src/save.c`) sets `prep_hash_wires = 0` at its head, reads the file
   (`read_xschem_file()`, `load_wire()`: the wire of zero length is stored like any other), and
   calls `link_symbols_to_instances(-1)`.
2. `link_symbols_to_instances()` ends with `symbol_bbox()` for every instance.
   `symbol_bbox_at()` (`src/select.c`) measures every text of the symbol that is not hidden
   through `translate()`; a text that names a pin's net (`@#0:net_name`, `@#0:resolved_net`)
   goes through `get_pin_attr()` to `prepare_netlist_structs(0)`, whose
   `reset_node_data_and_rehash()` calls `hash_wires()`: the table is built over ALL the file's
   wires, the one of zero length among them, and `prep_hash_wires` is 1.
   **Measured, not only read** (`probes/trace.tcl`, the code before, no display): six wires of
   mine with a wire line of zero length first, and ONE device beside them, the first instance
   of each of the twelve symbols `poweramp.sch` places, with its attributes there. The dots
   were wrong (the far junction without its dot) with `mos_power_ampli.sym` alone, whose three
   shown texts are `( @#0:resolved_net )` and its like, and with a symbol of mine whose only
   text is a shown `@#0:net_name`; they were right with no device, with `res.sym`, `capa.sym`,
   `vsource.sym`, `vcvs.sym`, `ammeter.sym`, `lab_pin.sym`, `spice_probe.sym`, `launcher.sym`,
   `ngspice_get_expr.sym`, `simulator_commands.sym`, `title.sym`, and with a symbol of mine
   whose only text is `@name` (`logs/trace_before.txt`). So in the reader's sheet it is the
   BLOCK's symbol that builds the table. The library's resistor does not: its net-name texts
   are `hide=instance`, and a hidden text is skipped before `translate()`. Of the library's
   devices `lab_show.sym`, `scope.sym`, `scope2.sym` and `short.sym` hold such a text shown
   (`/usr/bin/grep -L 'hide=instance'` over the symbols that hold `:net_name`).
3. `check_collapsing_objects()` (`src/move.c`) then drops the wire through
   `wire_delete_compact()`: `xctx->wires` is one less, every wire behind the dropped one is one
   place down, and the flag stayed 1.
4. `update_conn_cues()` (the last line of the load that matters, and every redraw and export
   after it) calls `hash_wires()`, which returns at once, and walks the old table:
   `init_wire_iterator()` sizes its flags for `xctx->wires` wires and `wire_iterator_next()`
   reads and writes the flag of place `xctx->wires`, two bytes past the block, when the view
   holds the cell of the dropped or of the last wire. The dots are counted from the same table.

Why the shipped sheet with 14 such lines shows none: none of the symbols the four
`viewdraw_import` sheets place (`xschem_lib/*.sym`) holds a text that asks for a net (no `@#`,
no `@@`, no `@spice_get`: `/usr/bin/grep -l` over the folder names no file), so step 2 never
builds the table, the flag is still 0 at the drop, and the first `hash_wires()` after it builds
a right one. (The reader's `y_*` runs, and my `vd_*` and `vd2_*` runs, could not have shown anything
either way: a scratch copy of such a sheet comes up with EVERY symbol missing, because the
sheets name their symbols `xschem_lib/<name>.sym` and the copy's folder was not in the search
list. The run `vd3_stock` below has the symbols bound, and is clean on the code before too.) One net-name
label of the library (`lab_show.sym`) added to a scratch copy of each sheet makes the fault show
there (runs `vdr2_*` below). Why `autotrim_wires` 1 hides it at an ordinary load:
`maintain_wire_segments()` sets the flag to 0 itself (its comment names this case), but
`load_schematic()` calls it only with the reset of the undo list, so a load that keeps the list
(`xschem load -noundoreset`, row `Z2331-D5`; `go_back()` with the bit 2 reads a sheet that way,
WIRING.md section 1.5, not driven) has the fault with `autotrim_wires` 1 too.

Why the reader's full-view runs on `poweramp.sch` (`w_mid`, `w_end`) showed none (measured: the
same file is clean at the full view and not with the view on the place; the reason is my
reading): the dropped wire's cell (20400,20500) lies outside the drawing, the full view does not
walk it, and the iterator never meets the stale entry.

### The table: who drops, and who says the tables are stale

Tables that hold objects by their place in an array:

| kind | table | flag | built by |
|---|---|---|---|
| wires | `wire_spatial_table` | `prep_hash_wires` | `hash_wires()` |
| instances | `inst_spatial_table` | `prep_hash_inst` | `hash_instances()` |
| instance pins | `instpin_spatial_table` | `prep_net_structs`, `prep_hi_structs` | `prepare_netlist_structs()` |
| every kind (wires, lines, rectangles too) | `object_spatial_table` | `prep_hash_object` | `hash_objects()`: the test command `xschem test 1` and `xschem test 4` only |
| lines, rectangles | none of their own | | |

`check_collapsing_objects()` drops wires (through `wire_delete_compact()`), lines and rectangles
(by loops of its own; they have no like of `wire_delete_compact()`); it drops no instance.

Callers of `check_collapsing_objects()` (read at `ee873322f`):

| caller | what marks the wire table after the drop, in the caller | before the cure | now |
|---|---|---|---|
| `load_schematic()` (save.c) | nothing (its own mark is at its head, before `link_symbols_to_instances()`); `maintain_wire_segments()` only with the undo reset and `autotrim_wires` 1 | **stale table, flag 1** | marked by the function |
| `kiss_take_back()` | all three flags, right after | safe | safe |
| `copy_objects()`, its END | nothing (`maintain_wire_segments()` with `autotrim_wires` 1); then `draw()` | no mark (a copy collapses nothing, so nothing is dropped unless an object of no length was there before) | marked by the function |
| `fluid_retract_orphan_tail()`, its retract arm | `trim_wires()` on the same line (marks at its head) | safe | safe |
| `fluid_straighten_reversals()`, twice | `trim_wires()` on the same line; at its end all three flags | safe | safe |
| `fluid_collapse_axis_overshoot_stub()`, twice | `trim_wires()` on the same line | safe | safe |
| `fluid_prune_shorting_anchor_tails()` | `trim_wires()`, then all three flags | safe | safe |
| `fluid_ripup_foreign_pin_short()` | all three flags at its end when it changed anything (it did, when the call is reached) | safe | safe |
| `fluid_manhattanize_relay_diagonals()` | all three flags, next line | safe | safe |
| `fluid_shove_body_crossing_backbone()` | all three flags, next line | safe | safe |
| `fluid_shove_jog_separated_trunk()` | all three flags, next line | safe | safe |
| `move_objects()`, its END, the sweep after the wires are placed | `maintain_wire_segments()` (`autotrim_wires` 1) or `trim_wires()` (a stretch move); else nothing: the mark of a moved wire stands BEFORE the fluid block, which can build the table again | **no mark of its own on a plain move** | marked by the function (the caller is not changed) |
| `move_objects()`, its END, the sweep after the exit stubs | nothing | **no mark of its own** | marked by the function (the caller is not changed) |

Callers of `wire_delete_compact()`:

| caller | marks the wire table | before the cure | now |
|---|---|---|---|
| `check_collapsing_objects()` | did not | **stale** | `prep_hash_wires = 0` when a wire went |
| `trim_wires()` (check.c), twice | `prep_hash_wires = 0` in the next statement | safe | safe |
| `delete_wires()` (select.c) | all three flags | safe | safe |
| `remove_move_orphan_wires()` | all three flags | safe | safe (read only) |
| `fluid_remove_redundant_loops()` | all three flags, then builds | safe | safe |
| `fluid_retract_orphan_tail()`, its delete arm | did not; of its three callers `fluid_straighten_reversals()` and `fluid_manhattanize_relay_diagonals()` mark after their loops, `fluid_prune_novel_orphan_stub()` does not | **no mark on one road** | `prep_hash_wires = 0` after the delete |
| `fluid_collapse_axis_overshoot_stub()` | `check_collapsing_objects(); trim_wires();` next line | safe | safe |
| `fluid_prune_anchor_tails()` | all three flags | safe | safe |
| `fluid_prune_shorting_anchor_tails()` | `trim_wires()`, then all three flags | safe | safe |
| `fluid_jog_pin_off_backbone()` | all three flags, then builds | safe | safe |
| `fluid_try_reanchor()` | all three flags, then builds | safe | safe |
| `fluid_manh_commit_path()` | all three flags, then builds | safe | safe |
| `fluid_delete_body_crossing_copper()` | all three flags, then builds | safe | safe |

### The cure

`check_collapsing_objects()`: when `wire_delete_compact()` answers that it dropped a wire, the
function sets `xctx->prep_hash_wires = 0` itself, so every caller of the table above is covered
without a change to any of them. `fluid_retract_orphan_tail()`: the same statement after its
delete. Two statements and their comments; the comment of `wire_delete_compact()` ("callers must
invalidate") stays true as written.

Only the flag of the wire table is set. The mark frees nothing and changes no wire: the next
`hash_wires()` builds the table anew (and sets the dot counts of every wire to "not counted
yet", as every build does). `prep_net_structs` and `prep_hi_structs` are left as they are: the
fluid passes that call the function in the middle of their work hold net names and partitions
across it, and a mark there would make a later `prepare_netlist_structs(0)` free every
`wire[].node` under them (WIRING.md, operating rule 11).

### Valgrind, before and after

Method: the reader's (`/home/analog/gbs15/R15/Cv/r2/run.sh` and its chains Z, V, W, Y), copied
into my folder and pointed at my copy: `valgrind -q --num-callers=14` in the place of the binary
behind `tests/headless/gated_xschem.sh`, off screen (`AUDIT_DISPLAY=private`, 1920x1080, openbox),
a home of my folder, `timeout` on every start, every start behind the guard. "Before" for the
reader's runs is my copy's own binary as it stood (the base's code; `make -q` answered 1 only
after the edit); for the shipped sheets it is `/home/analog/g15base/src/xschem`. Counts are
`Invalid read` / `Invalid write` lines of the log; the logs after are empty files.

| run | what | before | after |
|---|---|---|---|
| `z0` | `poweramp.sch` as shipped, descend and way back | 0 / 0 | 0 / 0 |
| `z1` | + the line `N 20400 20500 20400 20500 {}` at the file's end, the view on the place | **6 / 2** | 0 / 0 |
| `z2` | + a corner at 20000,20000 (no such line) | 0 / 0 | 0 / 0 |
| `z3` | both | **7 / 2** | 0 / 0 |
| `v_off` | the sheet with the line loaded as a second sheet, view on the place | **4 / 2** | 0 / 0 |
| `v_on` | the same with `autotrim_wires` 1 | 0 / 0 | 0 / 0 |
| `w_mid`, `w_end` | the line among the wires / at the end, full view only | 0 / 0 | 0 / 0 |
| `y`, `y_user` | the shipped `dti_28hc_6p5t_40_ffqx1.sch`, full view, stock home / a copy of the user's home | 0 / 0 | 0 / 0 |
| `vd2_stock` | the four `viewdraw_import` sheets with such lines (their symbols missing, see below) and three sheets with none (`poweramp`, `mos_power_ampli`, `cmos_example`), loaded one after the other, the view on the sheet's middle and on EVERY dropped wire's place; stock settings | 0 / 0 | 0 / 0 |
| `vd3_stock` | the four `viewdraw_import` sheets with their own symbols BOUND (the copy's folder in `::pathlist`), the view on every dropped wire's place; stock settings | 0 / 0 | 0 / 0 |
| `vdr2_stock` | the same four sheets with one `lab_show.sym` added to each | **4 / 4** | 0 / 0 |
| `vd2_user` | all eleven sheets with the user's start line (`sky130A/cadence_style_rc` as `--script`, a copy of `/home/analog/gbs15/R9/C/reh/home0/.xschem`; the probe says `autotrim 1 cadence 1`) | 0 / 0 | 0 / 0 |
| `vd2_trim` | all eleven, stock settings with `autotrim_wires` 1 | 0 / 0 | 0 / 0 |

Every error of the "before" logs is `wire_iterator_next()` under `update_conn_cues()` under
`draw()`, "0 bytes after a block" of the iterator's flags (`logs/vg_z1.log`, `vg_z3.log`,
`vg_v_off.log`, `vg_vdr2_stock_before.log`). The reader's counts on its own After build were
6 / 4, 7 / 4 and 4 / 3; mine on the base's code are 6 / 2, 7 / 2, 4 / 2, as the reader's
`z1base` (6 / 2). No other kind of valgrind error in any log (uninitialised, invalid free).

The four shipped sheets WITH their own symbols bound (`vd3_stock`, `probes/zw3.tcl`): my first
runs (`vd_*`, `vd2_*`, and the reader's `y_*` copies) came up with every symbol of the import
as the missing-symbol placeholder (`cell::type` says `missing`): the sheets name their symbols
`xschem_lib/<name>.sym`, and `append ::XSCHEM_LIBRARY_PATH` from a probe did not put the copy's
folder into `pathlist` (`probes/bind.tcl`). With the folder put straight into `::pathlist` the
symbols are bound (`probes/bind2.tcl`: the path exists, six pins on the first instance), and the
four sheets, the view on each dropped wire's place, stock settings: **before 0 / 0, after
0 / 0**. So the shipped sheets do not trip the fault with their symbols either, as the reading
says (no symbol file of that folder holds a text that asks for a net); with one `lab_show.sym`
added they do (`vdr2_stock`, 4 / 4 before, 0 / 0 after).

### The picture

- The suite's rows read the dots (below). On the code before, with the wire line of zero
  length first: the junction at 1300,0 had no dot; last, on the plain corner 200,0: a dot on the
  corner and a dot on the free end 0,0 of the first wire (`touch()` of clip.c answers 1 for a
  segment of no length and any point on its row, so the dead record "touched" that end too).
- Where the base did not go wrong the picture is the same, byte for byte (`probes/same.tcl`,
  SVG exports written by the binary before and by the copy's, no display): the full view of
  `poweramp`, `mos_power_ampli`, `cmos_example`, `loading`, `LCC_instances`, and, for the four
  shipped sheets with such lines, the full view and the view on each dropped wire's place
  (25 pictures; 6, 13, 13 and 51 dots in the four full views): all 30 files identical.

### Nothing else changes (`probes/same.tcl`, `out/before` against `out/after`)

- Five sheets with no collapsing object (scratch copies of `poweramp`, `mos_power_ampli`,
  `cmos_example`, `loading`, `LCC_instances`): each loaded, netlisted (SPICE) and saved under
  another name by both binaries. The five saved files: identical. The five netlists: two
  identical; three differ only in the comment lines that name the tree's own folder
  (`** sym_path:` and `** sch_path:` of the blocks, `/home/analog/g15base/...` against
  `/home/analog/g15z/...`: each binary reads its own tree's library); with the folder's name
  made one, 0 lines differ. Each sheet reads `modified 0` after its load on both.
- A move that collapses a wire: wire 0 of `cmos_example.sch` (30,-310 to 30,-280), its second
  end taken by a stretch box and moved onto the first (`xschem select_inside ... stretch`,
  `xschem move_objects 0 -30`): 39 wires, 38 after the move, 39 after `xschem undo`, 38 after
  `xschem redo`, on both; the sheet saved after each of the three: identical files.
- 44 files compared in all (the netlists, the saved sheets, the pictures, the three saves of the
  move, the probe's own lines), 41 identical, the 3 netlists above, no name on one side only.
- Time of a load (`time {xschem load ...}`, seven loads, microseconds, sorted): the largest sheet
  of the tree by its file, `xschem_library/rom8k/rom3_array.sch` (907460 bytes): before
  87151 88844 89557 92847 93105 93322 99430, after 86236 87302 88371 89033 89049 90347 92777;
  `poweramp.sch` (67 wires): before 11033 to 12350 (median 11169), after 10728 to 12489
  (median 11248). No cost that shows. (The cure runs one statement, and only when a wire was
  dropped.)
- The build: `make -C src` compiled `move.c` alone, no warning; the base's whole build has five
  (`token.c` three, `util.c`, `actions.c`: none in `move.c`); `make -q -C src` answers 0.

### The rows (`tests/headless/test_zero_length_wire_in_file_2331.tcl`, 11 checks, no `skip:` on any arm)

The fixture: six wires (a plain corner at 200,0; a junction at 100,300; a junction at 1300,0,
in another cell of the table), the library's net-name label `devices/lab_show.sym` on the first
wire's end (what builds the table early) and a resistor. The dots are read from the SVG export
(`<circle class="l1"`), turned back into the sheet's units.

| row | what it holds | the code before | now |
|---|---|---|---|
| `Z2331-D0` | the sheet with no such line: six wires, dots at 100,300 and 1300,0 only | green | green |
| `Z2331-D1` | the line FIRST among the wires: the dots of D0 | **red**: `{100,300}` (the far junction has no dot) | green |
| `Z2331-D2` | the line LAST, on the plain corner | **red**: `{0,0 100,300 1300,0 200,0}` (a dot on the corner and on a free end) | green |
| `Z2331-D3` | the line in the middle, on a junction | **red**: `{100,300}` | green |
| `Z2331-D4` | loaded again after another sheet, then `xschem reload` | **red**: `{100,300}` both times | green |
| `Z2331-D5` | `autotrim_wires` 1 and `xschem load -noundoreset` | **red**: `{100,300}` | green |
| `Z2331-H1` | the wire is dropped (six wires, none without length), `modified` 0 | green (the base drops it and leaves the sheet unmarked too) | green |
| `Z2331-H2` | the netlist is that of the sheet without the line | green | green |
| `Z2331-H3` | saved under another name: the bytes of the sheet without the line, six wire lines | green | green |
| `Z2331-H4` | `autotrim_wires` 1, an ordinary load | green | green |
| `Z2331-K1` | a wire's end moved onto its other end: the wire is gone, the dots stay; undo, redo | green | green |

How each red was seen: (1) on my copy's own binary after the edit of `move.c` and BEFORE
`make` (`make -q` answered 1), `--nogui`: `RESULT: 5 FAILED (6 passed)`, D1 to D5
(`logs/suite_old_nogui.out`); (2) after the build, with
`XSCHEM=/home/analog/g15base/src/xschem`, on the display and with `--logdir`: the same five,
the same values (`logs/suite_old_display_*.out`, `suite_old_logdir_*.out`). On the copy's
binary: `RESULT: ALL PASS (11 checks)` on `--nogui`, the display and `--logdir`.

The five red rows are red for the PICTURE. Nothing short of valgrind tells the two builds apart
on the two bytes themselves: the stale flag reads 1 on both builds once the load has returned
(the load's own `update_conn_cues()` builds the table), so `xschem globals` shows no
difference. H1 to H4 and K1 hold what can be held on both sides. `fluid_retract_orphan_tail()`'s
mark has no row: I found no gesture that leaves the table stale there (the cure is by reading).

### Suites run (each one start behind the guard; `--nogui` / the display / `--logdir`)

- The new suite, the copy's binary: 11 / 11 / 11 checks, `ALL PASS`, no `skip:`; the binary of
  the code before: 5 red of 11 on each of the three arms (above).
- Fences, `--nogui`: `test_issue_stamp` 102, `test_home_isolation` 123,
  `test_registered_banner_1626` 10, `test_snprintf_fmt_1608` 48, `test_startup_quiz` 793,
  and two that read `src/move.c` as text: `test_fluid_capture_1817` (ALL PASS, one `skip:`
  "G1-G10 need a display"), `test_drag_tclvar_reads` 41. All `ALL PASS`.
  `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.
- The family: every suite of `tests/headless` whose name holds `wire`, `trim`, `collaps`,
  `load`, `import` or `conn` (`ls | /usr/bin/grep -E`: 38 beside the new one; 18 stand in both
  lists, 7 in one, 13 in none; the list is `/home/analog/gbs15/R15/Z/fam_ordered.txt`).
  - `--nogui`: 27 PASS, 9 that skip themselves for want of a display
    (`test_perform_action_break_wires`, `test_perform_action_wire_cut`, `test_wire_vertex_grab`,
    `test_connected_drag_group_transform_0114`, `test_connected_drag_keeps_selection_0113`,
    `test_load_window_routing`, `test_rotate_stretch_reconnect`, `_0099`, `_0100`), and 2 with
    no result: `test_wire_complete_with_selection` and `test_wire_stub_bindings` ("exit 0,
    binary never reported": they call `winfo` with no display). Both stand in no list, and both
    give the same no-result with the binary of the code before (`logs/suites_base_nogui.txt`):
    older, not the cure's. On the display both pass.
  - the display: 37 PASS, 1 that skips itself (`test_placement_wire_gate`: "needs --nogui").
  - PASS counts, `--nogui` | display: `test_add_wire_label` 234 | 223,
    `test_ase_locked_wire_pick_0160` 17 | 17, `test_placement_wire_gate` 189 | skip,
    `test_u_steps_a_wire_run_2007` 144 | 144, `test_wire_and_line_give_each_other_up_2115`
    41 | 41, `test_wire_drag_junction_1740` 50 | 59,
    `test_wire_end_click_selects_its_wire_2237` 94 | 100,
    `test_wire_or_line_begun_given_up_at_way_up_2114` 51 | 54, `test_wire_vertex_grab`
    skip | 10, `test_wire_stub_bindings` none | 18, `test_dblclick_connected_grow` 144 | 189,
    `test_quiet_load_notes_file_time_2301` 9 | 9, `test_load_window_routing` skip | 14,
    `test_reload_row_with_no_curve_2021` 19 | 63, `test_reload_selected_gone_2139` 14 | 41,
    `test_typed_reload_and_clear_ask_2029` 11 | 57, `test_unreadable_file_is_not_loaded_1995`
    13 | 32, `test_rotate_stretch_reconnect_0100` skip | 51; the rest are in
    `logs/suites_fam_nogui.txt` and `logs/suites_fam_display.txt`, one line a suite, with the
    count of `skip:` lines of each.
  - The `skip:` lines of the family name arms and simulators, none names a wire or a load; I did
    not run the family on `--logdir` (the brief asks `--nogui` and the display).
- `tclsh /home/analog/gbs15/R15/check_lists.tcl /home/analog/g15z`: two terminators, `hcases`
  572 entries, `dcases` 559, no double, the quiz bank complete, no stray entry.
- Not run: the whole regression (the driver's).

## Gaps I know of

- **Doors not driven in the user's form** (keys and clicks of a hand): File > `Open` from the
  menu, the Library Manager, a recent file; a way down into a block whose own file holds such
  a line, and back up; a netlist asked from ASE-L (its quiet walk is stood in for by
  `xschem load -noundoreset`, row D5); a second tab or window; the PDF and PNG exports (they
  read the same counts; only the SVG was read). Driven by script: `xschem load`, `xschem
  reload`, a start with the file on the command line (the reader's `z1`), the user's start
  line under valgrind (`vd2_user`), a move by `xschem select_inside` and `xschem move_objects`.
- **`fluid_retract_orphan_tail()`**: marked by reading, no run shows a fault there before.
- **The two sweeps in `move_objects()`'s END** are covered by the function's own mark; that a
  move could leave the table stale before is read, not shown: `Z2331-K1` is green on both builds.
- **The nets are not marked** (`prep_net_structs`, `prep_hi_structs` stay): a wire of zero
  length that carries `lab=` in its file names its net for the display until the next edit asks
  for the nets again (a netlist always works them out anew). Not measured; older; one line in
  the issue's Limits.
- **`object_spatial_table`** (`xschem test 1`, `xschem test 4`): no edit of the program marks
  it, this one included. To see it: `xschem test 4`, delete a wire, `xschem test 1`. Older,
  a test command; not cured.
- Point 120 of the rules (an event that carries no pointer place) does not apply: the cure
  reads no pointer place.

## Findings

None beside the item. (The reader's F1 is the item.)

## What the driver must decide

- **Choice 1, where the mark stands.** Built: in the two callers that had none
  (`check_collapsing_objects()`, `fluid_retract_orphan_tail()`), as the comment of
  `wire_delete_compact()` asks of a caller. The other option: one statement inside
  `wire_delete_compact()` itself, which covers every caller there is and will be, and changes
  what that comment promises.
- **Choice 2, which flags.** Built: `prep_hash_wires` alone (the table that holds wires by their
  place). The other option: all three flags, as `delete_wires()` does; it would work the nets
  out anew after such a load, and inside the fluid passes that call the sweep it would let a
  later `prepare_netlist_structs(0)` free the net names they hold.
- **Choice 3, the sibling.** `fluid_retract_orphan_tail()` is marked though no run shows a fault
  there. The other option: leave it and name it.
- **Choice 4, what the rows read.** The dots of the SVG export in the sheet's units, not pixels
  of the window.
- **Open 1 of the issue: the four shipped `viewdraw_import` sheets keep their lines.** A save of
  each would take them out. Not rewritten: shipped example files are the user's.
- `doc/claude/issues/NUMBERING.md` does not hold 2331 (left to the landing, as briefed).

## Join

- `src/move.c`: one hunk in `check_collapsing_objects()` (the `if(j)` after
  `wire_delete_compact(wire_doomed_degenerate, NULL)` became a block), one in
  `fluid_retract_orphan_tail()` (after `wire_delete_compact(wire_doomed_flag, doomed)` in its
  `if(keep)` block). Neither is in a function another item of this batch was given.
- `tests/run_regression.tcl`: one entry in each list, `"headless/test_zero_length_wire_in_file_2331"`,
  before `"headless/test_no_untitled_litter"`; `check_lists.tcl` says 572 and 559 entries, no
  double, no stray.
- `doc/claude/WIRING.md`: landmine 23, after the paragraph about issue 2286 that ends landmine
  22. `doc/claude/TEST_LESSONS.md`: one bullet at the end of section 6.

## About my own runs

- Every start (the build, each suite, each valgrind run, each probe) went behind
  `ok_to_run.sh`, niced (`nice -n 15 ionice -c 3`), off screen (`env -u DISPLAY
  AUDIT_DISPLAY=private`), with `TMPDIR=/home/analog/t15/z`, under `timeout`; one process tree
  at a time (serial chains; the harness moved the long ones to the background by itself, and I
  started nothing beside a running one); `make` serial. No `kill`. No permission check refused
  anything. No agent.
- The guard waited about 62 minutes in all (the `.guard` files and the chains' own sums: 2400 s
  + 720 s + 540 s + one wait of about 80 s that I ended). During about half of that I was
  writing; the rest was waiting. Clock: first command 11:43:26, hand-back about 13:20.
- One background chain of mine was ended with TaskStop (`chain_vd.sh`, 12:12) while it slept in
  the guard and no xschem of mine ran: its remaining runs used copies whose symbols were
  missing. No start ended at its `timeout`; I left no folder `/tmp/xschem_emergencysave_*`
  (4932 at my start and at my end) and removed none.
- `/tmp/Xschem.log*`: newest `14 Dec 15:29:00 /tmp/Xschem.log.5` at my start and at my end;
  none written, moved or deleted by me. My temp folder `/home/analog/t15/z` is empty.
- Autosave files (`*~.sch`, `*~.sym`, outside `tests/headless/.scratch`): 0 in
  `/home/analog/g15z` and 0 in `/home/analog/g15base`, at start and at end. `git status
  --porcelain` of `/home/analog/g15base`: nothing. No sheet of a tree was saved or edited: every
  load was of a scratch copy in my folder, except the timed loads of
  `xschem_library/rom8k/rom3_array.sch` of my own copy (read, autosave off, nothing edited).
- The copy of the user's settings (`home_user/.xschem`, from
  `/home/analog/gbs15/R9/C/reh/home0/.xschem`) was used with `--norecent`; no recent file, no
  sheet of another tree was opened.
- My folder keeps the probes, the chains, the logs, the scratch sheets and `out/` (the two
  builds' netlists, saved sheets and pictures).

`git status --porcelain` of the copy:

```
 M doc/claude/TEST_LESSONS.md
 M doc/claude/WIRING.md
 M src/move.c
 M tests/run_regression.tcl
?? doc/claude/issues/2331-a-sheet-file-with-a-wire-of-zero-length-draws-its-dots-from-the-wires-that-are-there.md
?? doc/claude/left_1915_batch/receipts/R15-Z-fix.md
?? tests/headless/test_zero_length_wire_in_file_2331.tcl
```

