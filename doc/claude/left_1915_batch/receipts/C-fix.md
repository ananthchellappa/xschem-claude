# Receipt — crew C, fix: issue 1918 (items 4 and 8 of issue 1915, Open 2 of issue 1914)

Fix agent of crew C, 2026-12-05, in `/home/analog/gopw` on top of `1eb5bca32`. Base build
`/home/analog/gb15` (`63d9e547f`), run and never edited. Probes and logs:
`/home/analog/gbs15/C/`. Every build, suite, probe and valgrind ran through
`nice -n 15 ionice -c 3`; xschem ran only through `run_suites.sh` and `gated_xschem.sh`
with `env -u DISPLAY AUDIT_DISPLAY=private`, and under valgrind with `env -u DISPLAY
HOME=$(mktemp -d)` and `--nogui`; never on `:0`, `:99` or the user's screen. Builds were
serial `make -C src`. `free -g` read 15 GiB available before each valgrind batch and before
the throwaway copy; `df -h /mnt/c` read 184G free. Nothing is committed. The full
regression was not run. No sub-agent.

One heavy process ran at a time. Four times I started a batch (a list of valgrind runs, or
a list of suites, each list run one after another) with the tool's background switch and
edited files meanwhile; I started no build, suite or probe beside a running batch.

## What was measured on the base build first

`p1.tcl` and `p2.tcl` (fixture `fx.tcl`: a resistor `R1` with `highlight=true` between two
named nets, a plain resistor, a block; the option `en_hilight_conn_inst` on), without a
display, `p1.base.log` and `p2.base.log`. The colour an instance is drawn in is read from
the SVG export (the count of elements in the highlight's layer), because no command
answers it.

1. Item 4 as filed: `R1` highlighted by itself, a net it does not sit on highlighted and
   unhighlighted: `R1` plain, its row gone, `xschem get hilight_nets` 0. Both engines.
2. The same loss after a descend and the way back (both engines), after an edit and undo,
   a netlist and `xschem list_hierarchy` (disk engine), on a lower sheet after the way up
   and down, and after `xschem hilight_snapshot -clear` with `xschem hilight_restore`
   (what a pick mode does at its entry and end).
3. While a net of `R1` was highlighted in another colour, `R1` showed that colour.
4. A device lit through its net loses colour and row at `xschem propagate_hilights 1 1`,
   and so after an edit and its undo with the net still highlighted: the pass sets the
   colour and clears it again (the `else` that kept `nohilight_pins` at 1 when `set` is
   given). Upstream code, not issue 1911's.
5. A net label found by a search on its name loses its highlight at the next net cleared.
6. Memory engine only: a plain device highlighted after the last edit is drawn plain after
   an undo while the table holds its row; a device highlighted, then an edit, then all
   highlights taken off, then undo: drawn in the colour again with an empty table and
   `hilight_nets` 0 (the slot holds each instance with its colour of the moment).

## Item 8, settled with valgrind

`vg.sh`, `vgs.sh` (the lower sheet with property strings too) and `vg.tcl`;
`--leak-check=full --show-leak-kinds=definite`, no display, one run at a time. The top
sheet's six property strings hold 181 bytes.

Base build, memory engine: one edit 181 bytes in 6 blocks; three edits 543; one edit and
one `xschem list_hierarchy` 362; one edit and four 362; one edit and one netlist 362, four
netlists 362; with property strings on the lower sheet one netlist 544 and four netlists
544, six of those blocks under `mem_push_undo` called from `mem_pop_undo`. Disk engine, one
edit and four walks: only the two records of fontconfig and cairo (320 and 353 bytes) that
every run has.

So a walk loses nothing per walk. The loss is the six strings of every slot the engine
filled, freed nowhere at `mem_delete_undo()`. A walk filled two slots on the base build
(its own push, and the push `mem_pop_undo()` made for `redo == 4`) and filled the same two
again the next time.

After the change, in the clone: the same runs (`vg.new_*.log`, `vg.fin_*.log`,
`vg.fin2_*.log`) show the two library records and nothing else, no invalid read or write
and no use of an uninitialised value; also `p1.tcl` and `p2.tcl` under valgrind, and a run
with 100 edits, a netlist and undo as far as it goes.

## A defect found on the way, cured here: the program dies

`p5.tcl`, base and clone (`p5.base.log`, `p5.new.log`). `undo_type memory`, 100 edits (the
history holds fewer), a hierarchical netlist or `xschem list_hierarchy`, then undo as far
as it goes: on the base build the last step prints `save_inst(): WARNING: inst 0 .ptr = -1`
and the program dies with `FATAL: signal 11`. Cause: the push `mem_pop_undo()` made for
`redo == 4` wrote the sheet the walk loaded last (the lower sheet, its symbols removed)
into the slot above the walk's own, which with a full history is the oldest step. The
disk engine pushes for `redo == 0` only, and the comment above both functions says 4 does
not push. Cured with that one condition. After it both engines give the same answer in all
four cases of the probe (79 steps, the top sheet's instances). This is defect 8 of the
issue file; band U holds it.

## What I changed

- `src/xschem.h`: `Hilight_hashentry.own`; `hilight_inst_own()` declared.
- `src/hilight.c`:
  - `hilight_hash_lookup()`: a new row is nobody's own.
  - `hilight_inst_own()` (new): the user highlights an instance by itself; called from
    `hilight_net()`, `search()` and the dispatcher branch `hilight_instname`.
    `hilight_inst_own_value()` (new, static): is the row the user's, and its colour.
  - `propagate_hilights()`: an instance with a row of the user's own takes that colour and
    no arm that follows a net touches it; a highlighted net of a `highlight=true` device
    counts in a pass that sets and clears at once; in a pass that only clears, such a
    device left with no colour takes its net's.
  - `drill_hilight()`: does not paint over the user's own highlight.
  - `instname_hilighted()`, `unhilight_instname()`, `unhilight_net()`: a net label's or a
    pin's own highlight is answered for and taken off.
  - `copy_hilights()`, `net_hilight_copy_table_from()`: carry the mark.
  - `hilight_snapshot_ctx()`, `hilight_snapshot_record_ok()`, `hilight_snapshot_apply()`:
    a seventh word in each row; six words still read; a bad seventh word refused.
- `src/scheduler.c`: the branch `hilight_instname` calls `hilight_inst_own()`; the
  comments of `hilight_snapshot` and `instname_hilighted`.
- `src/in_memory_undo.c`: `mem_pop_undo()` pushes for `redo == 0` only, and after the slot
  is read back resets the instances' colours and sets them from the table;
  `mem_delete_undo()` frees `gptr`, `vptr`, `sptr`, `fptr`, `kptr`, `eptr` of each slot.
  Nothing in `save.c` is touched: `pop_undo()`, `push_undo()`, `delete_undo()` are as they
  were.
- `tests/headless/test_own_hilight_stays_1918.tcl` (new), registered in both lists of
  `tests/run_regression.tcl`, with a note in each.
- `doc/claude/specs/net_hilight_styles.md`: section 5.5.
- `src/startup_quiz_bank.tcl`: `device-own-highlight-stays` (topic Net highlight, which
  has six questions now; the explanation is 409 characters).
- `doc/claude/issues/1918-*.md` (new; `tclsh tests/headless/issue_stamp.tcl` answers
  `ISSUE-STAMP: ok (0 problems)`).
- `doc/claude/TEST_LESSONS.md`: two entries (reading an instance's colour; a netlist marks
  the wires earlier rows left in the air).

The make log of the clone holds no warning other than the `discards 'const' qualifier`
ones.

## The design, and the one choice in it

The table gets a mark on the row instead of a second kind of token, because rows of the
existing shape are read by name in suites (`{ R1}` in row H2 of
`test_sod_rect_toggle_1907`) and by `xschem display_hilights`. The mark is a field of the
entry, so every place that copies an entry had to carry it: there are three allocation
sites and the value of `xschem hilight_snapshot`, and each has a row.

**The choice: while the user's own highlight of a device and a highlighted net of that
device are both there, the device is drawn in the user's colour.** On the base build it
showed the net's. I built the first because it is what the option off always did (a
device is coloured by its own row only), and because the other reading takes the user's
colour away at the moment a net is highlighted, which is item 4 again in a milder form.
It is one arm of `propagate_hilights()`; the other reading is a small change. This is the
user's to confirm.

## The suite, and red first

`test_own_hilight_stays_1918`: without a display 70 checks and one `skip:` line (band W),
on a private display 72 checks; `OVERALL: ok (70 checks)` as a whole line, `RESULT:` last.
Logs `s1.nogui.log`, `s1.gui.log`, `s1.direct.nogui.log`.

The same file with the base build (`s1.base.nogui.log`, `s1.base.gui.log`): 46 failed and
24 passed without a display, 48 failed and 24 passed with one. The 24 that pass on the base
build are the four fixture rows (D, M, V, U), the controls (K9, L1, L5 on each engine, U2),
K5 and K6 on each engine (taking a highlight off, which worked), D R4 and D R5 (the disk
engine did not have defect 6), M L2 and the three M R6 (the memory engine's slot brought
those colours back), V3 (the settling: four netlists leave what one leaves, on the base
build too), the `hier_instances` row of U1, and the last row. In band U the base build's child
process dies and the two rows say `NO ANSWER`.

Guards taken out in the throwaway copy `/home/analog/gopwx` (`mut.py`; rebuilt each time;
the copy is removed), and the rows that turned red:

| taken out | red |
|---|---|
| the guard in `drill_hilight()` | K10 |
| the clear-only pass colouring in `propagate_hilights()` | K11 |
| the net counted when `set` is given | L2, L3 |
| the two deletes of a label's own row | K8b |
| `instname_hilighted()` answering for a label's own row | K8b (its first word) |
| the seventh word read in `hilight_snapshot_apply()` | P1 |
| the check of the seventh word in `hilight_snapshot_record_ok()` | P3 |
| the mark in `copy_hilights()` | W2 |
| the mark in `net_hilight_copy_table_from()` | W1 |
| the colour replaced in `hilight_inst_own()` | L4 |
| `hilight_inst_own()` in `hilight_net()` | K7 |
| `hilight_inst_own()` in `search()` | K8, K8b |
| the seventh word written | P1, P2 |
| the reset of the colours in `mem_pop_undo()` | M R5 |
| the propagate in `mem_pop_undo()` | M R3, M R4 |
| the six frees in `mem_delete_undo()` | V1, V2 |

Logs `x1.nogui.log`, `x1.gui.log`, `x2.nogui.log`, `x3.nogui.log`. A first build with ten
guards out at once hid one: with the net no longer counted, the device had lost its row
before row L4 asked about it, so L4 passed with the colour replacement out. I took that
one out again in a build without the other.

Not taken out by itself: the arm of `propagate_hilights()` for the user's own row, the call
in the dispatcher branch, and `redo == 0` in `mem_pop_undo()`. The base build is each of
those taken out, and K1 to K4, R1 to R3, R7, the disk band's R6 and two of the three U1
rows are red there.

## Other suites, final build

Without a display, all pass (`fin2.nogui.log`, and `fin3.nogui.log` after the last edits
of the suite's text and the registration notes): `test_home_isolation` 123,
`test_suite_watchdog_1403` 40, `test_audit_classifier` 75, `test_startup_quiz` 322,
`test_issue_stamp` 102, `test_sod_rect_toggle_1907` 23, `test_ase_find_var_1909` 184,
`test_mem_undo_header_1914` 20, `test_walks_leave_window_1916` 109,
`test_walk_keeps_file_time_1913` 38, `test_undo_dir_fail_1725` 28,
`test_paste_modify_flag_0244` 444, `test_pin_marker_1724` 81, and `test_undo_link_symbols`,
`test_undo_selection`, `test_undo_move_keep_selection`, `test_scripted_shape_undo`,
`test_perform_action_clear_drawing`.

On a private display, all pass (`fin2.gui.log`): `test_sod_take_back_1903` 35,
`test_sod_colours_1906` 47, `test_sod_rect_toggle_1907` 36, `test_sod_rect_1902` 52,
`test_startup_quiz` 407, `test_issue_stamp` 102, `test_mem_undo_header_1914` 20,
`test_walks_leave_window_1916` 160, `test_ase_find_var_1909` 296,
`test_walk_keeps_file_time_1913` 38, `test_undo_dir_fail_1725` 30, and the five undo suites
named above. One build earlier, before the condition in `mem_pop_undo()` (`fin.gui.log`):
`test_pin_marker_1724` 151 and `test_selection_dim_1769` 92.

Two builds earlier (before the condition in `mem_pop_undo()`, the comment edits and the
own arm widened to symbols with no type), a wider list of 41 suites that highlight or undo ran
on both arms (`rel.nogui.log`, `rel.gui.log`): without a display 27 passed and 12 skipped
themselves for want of a window; with one 38 passed. What did not pass there:

- `test_paste_modify_flag_0244` on the display arm had run 170 s without ending. Item 14 of
  issue 1915 names it as not finishing there on the base build either. I stopped its
  xschem process (a pid my run had started) so the list could go on; scored `NORESULT`.
- `test_selection_dim_1769` on the display arm: 13 rows red in that list (a wire read as
  `#ffff00`), right after the suite I had stopped on the same private display. Alone it
  passes, twice; after the three suites that preceded it, it passes; on the base build it
  passes. Not reproduced, nothing changed for it.
- `test_key_graph_context` and `test_nh_angle_render` give no result without a display
  (`NORESULT`, exit 0); both pass with one and are in no list of `run_regression.tcl`.

Suites of that list I did not run again on the final build: `test_ase_plot`,
`test_callback_argc`, `test_ase_sod_saved_marks_1901`, `test_ase_terminal_pick_1724`,
`test_hilight_case_senders`, `test_nh_export_custom_color`, `test_ase_sod_case`, the three
`test_fluid_*`, `test_drag_keeps_selection`, `test_ase_hier_pick_0161`,
`test_sod_pick_no_select_0204`, `test_select_label_text_1904`, `test_nh_anim_rearm`,
`test_ase_unnamed_net`, `test_ase_locked_wire_pick_0160`, `test_signal_short_nohier_0230`,
`test_prep_result_contamination_0155`, `test_netlist_case_collision`. All passed in that
wider list on the arms they run on.

## Not measured, not done

- A window opened by a descend as a separate window (`target=new_window`); band W uses a
  new tab, which goes through the same two copies.
- A symbol that carries `highlight=true` itself (the library's `lab_show`, `short`,
  `scope`); the rows put the attribute on the instance. The flag is read from both in one
  expression.
- A highlight style with a colour of its own (not a layer): the rows give every highlight
  under test a layer.
- The Windows build.
- Whether an instance that is deleted or renamed leaves its row in the table: by reading it
  does, as a plain device's row always did.

## Decisions that are the user's

1. The choice above: the user's own highlight of a device wins over the colour of a net
   the device sits on, while both are there. The other reading: the device shows the net's
   colour while the net is highlighted and gets its own back afterwards.
2. On the memory undo engine the highlights are no longer carried by undo and redo: they
   follow the highlight table, as on the disk engine. Before, an undo on that engine could
   bring back a highlight that had been taken off (with an empty table), which reads as a
   defect; said here because it changes what that engine showed.

## New defects, for the driver to file

1. **Cured here, not in issue 1915:** the death described above (memory undo engine, the
   history full, a netlist or `xschem list_hierarchy`, undo to the oldest step). It is
   defect 8 of issue 1918. Reproduction: `/home/analog/gbs15/C/p5.tcl` on the base build.
2. **Suites leave autosave files in the tree.** During my runs these appeared in the
   clone, and I removed them: `xschem_library/examples/nand2~.sch` (each run of
   `test_undo_link_symbols`; crew A reported it), `xschem_library/examples/
   tb_test_evaluated_param~.sch` (during `test_key_graph_context` on the display arm),
   and `tests/from_user/before_3~.sch` with `tests/from_user/before_5~.sch` (on the
   display arm, in the minute `test_fluid_loop_0088`, `test_fluid_reversal_0089`,
   `test_fluid_reversal_0096` and `test_drag_keeps_selection` ran; I did not find which).
   Not run on the base build, where it would write into that tree.
3. **`wc -c CLAUDE.md` in the clone answers 40087.** The file asks to stay under 40,000
   characters; the count in bytes is over, the count in characters I did not take. Not
   touched by this stage.

## Slips of mine

- The first two probes left their fixture folders `fx_<pid>` in `/home/analog/gbs15/C/`;
  removed, and the later probes remove their own.
- The first fixture had wires with a `lab=` attribute and no label, so its nets had no
  names and the first base run of `p1.tcl` measured nothing; the logs kept are of the
  second fixture.

`git status --short --ignored | /usr/bin/grep '~'` prints nothing at the end.
`/home/analog/gopwx` does not exist.
