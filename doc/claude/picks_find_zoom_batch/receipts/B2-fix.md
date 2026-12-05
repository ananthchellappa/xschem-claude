# Crew B, close agent — Stage B: Find in design, Find next (issues 1909, 1913, 1914)

Tree: `/home/analog/gopa`, on top of the fix agent's uncommitted change. Nothing is
committed. My probes and logs are in `/home/analog/gbs/B/close/`; the throwaway copy
`/home/analog/gopax` is mine now (remade from the clone; the guards I took out there are
back in, see the end). Everything that started xschem went
through `run_suites.sh` or `gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`,
valgrind as the brief spells it; nothing ran on `:0`, `:99` or the user's screen.

## What I changed

C.

- `src/spice_netlist.c`. `hier_psprint()` and `global_spice_netlist()`: the time the file
  was read at is saved beside `save_prev_mod` and put back (K2). `hier_instances()`: the
  top is checked before anything moves, a top that is the sheet shown under another
  spelling is found by its device and inode (K8); the sheet is read back with
  `pop_undo(2, 0)` and the three undo pointers are put back, so the Redo history is kept
  (K6); the Netlist and Simulate buttons keep their colours (K1, found on the way).
  `hier_sel_unpark()` now answers whether the selection came back, and its frees are
  `hier_sel_free()`. New: `sim_buttons_keep()`, `selection_park()`, `selection_unpark()`.
- `src/spectre_netlist.c`, `src/verilog_netlist.c`, `src/vhdl_netlist.c`,
  `src/tedax_netlist.c`: the same two lines in `global_spectre_netlist()`,
  `global_verilog_netlist()`, `global_vhdl_netlist()`, `global_tedax_netlist()` (K2).
- `src/in_memory_undo.c`, `src/xschem.h`: `Undo_slot.hptr`; `mem_serialize_slot()` keeps
  the header text and `mem_restore_slot()` puts it back; `mem_snapshot_free()` and
  `mem_delete_undo()` free it (K3).
- `src/scheduler.c`: `xschem netlist -internal` (no button colour of its own, the colours
  the netlister's walk reset are put back, the user's `netlist_postprocess` hook is not
  run); `xschem selection_park`, `xschem selection_unpark <value>`; `xschem get
  netlist_format_attr` (what `xctx->format` holds); `xschem get view` and `xschem set view
  <value>` (origin and zoom with seventeen figures, and the exact way back to them, the
  line width following the zoom); the comment of `hier_instances`.

Tcl, `src/ase_window.tcl`.

- `ase::ui::var_find` is now the door: the replay argument, the held action log, the one
  line of its own. Its old body is `ase::ui::var_find_run`. New `ase::ui::var_find_pick`
  and `ase::ui::var_find_say`: what Find says is kept while the log is held and given to
  `::ase::echo` after Find's line, so the sentences reach the log file as comments under
  it, as every other notice of ASE-L does (under the hold the file half was dropped).
- `ase::ui::var_find_hold` and `ase::ui::var_find_release` replace `var_find_sel_get` and
  `var_find_sel_put` (which are gone): the selection parked, the highlights and markers,
  the view.
- `ase::ui::var_find_netlist_write`: `xschem netlist -noalert -internal`.
  `ase::ui::var_find_netlist`: its own hold of the log is removed (the door holds it).
- `ase::ui::var_find_naming`, `ase::ui::var_find_code_text` (new), used by
  `ase::ui::var_find_inst_use` (K4).
- `ase::ui::var_find_netlist_lines`, `ase::ui::var_find_netlist_uses`,
  `ase::ui::var_find_line_place`, `ase::ui::var_find_how` (K5).
- `src/startup_quiz_bank.tcl`: the proof of `ase-find-variable-in-design` reads
  `ase::ui::var_find_run` (the text it looks for moved there). The question is unchanged.

Tests and documents: `tests/headless/test_ase_find_var_1909.tcl` (new bands R, D, A and
rows in U, E, P, O, N, M, F, X, G); new `tests/headless/test_walk_keeps_file_time_1913.tcl`
and `tests/headless/test_mem_undo_header_1914.tcl`, both registered in both lists of
`tests/run_regression.tcl`; `tests/headless/test_vhdl_component_index_1611.tcl`, row P3
(below); `doc/claude/specs/ase_l.md` (R-FIND3b new, R-FIND4, R-FIND5,
R-FIND7, the engine paragraph, the limits); `doc/claude/issues/1909-*.md` (what was added,
open items now 5), new `doc/claude/issues/1913-*.md` and `1914-*.md`;
`doc/xschem_man/developer_info.html`; `doc/claude/TEST_LESSONS.md` (three lessons).

## The closed list

**K1, cured.** Asked through Find, the netlist leaves the design window where it was.
The words, each with a row in band X read after a redraw, in four outcomes (the netlist
does not name the variable; it names it on a line that is no element's; it cannot be
written; it names it on an element's line and Find goes there) and once more with the
window standing on a lower sheet: the sheet, level, flags and view; the selection of an
instance, a wire and a pin with which was first; the pixels; the highlights (the user's
own kept, `hilight_nets` as before, none of the netlister's marks); the pin markers; the
Netlist button; the user's hook not run; the time the file was read at; the action log.
`xschem hilight_snapshot` and `xschem hilight_restore` of issue 1906 do carry what the
netlister marks (they are entries of the same highlight table), so they are the door for
the highlights. The selection got an engine door of its own, the parking of
`hier_instances()` as a value.
Found while writing these rows, not in the verifier's list: the row for the Netlist
button passed although the button was wrong, because the fixture had never run a netlist
and the button was grey before and after. With a netlist of the user's first, `xschem
hier_instances` itself turned a green button grey (probe `pb.tcl`: Green, then
`#888888`), so every Find did, netlist or not: each sheet the walk brings back ends in
`set_modify(-2)`. Cured in `hier_instances()` and in the `-internal` netlist
(`sim_buttons_keep()`), with the row "R <engine> the Netlist and Simulate buttons keep
the colours ..." and the X rows on a coloured button.
Also found there: with the window on a lower sheet the round trip of
`ase::with_design_current` gave the sheet back whole (zoom and origin differed) and gave
its objects new session ids. Find now puts the view back with `xschem get view` and
`xschem set view`. `xschem origin x y zoom` was not enough: the three numbers came back
equal and 4437 pixels still differed, because that command leaves the line width of the
zoom the window came from (without the `zoom_box` in the fixture the pixels were equal;
with seventeen figures instead of sixteen they still differed). `xschem set view` ends in
`change_linewidth(-1.)`, as every zoom command does.

**K2, cured (issue 1913).** The verifier's cure, in the six functions. Rows in the new
suite for `list_hierarchy` and a netlist of each of the five formats, both engines.

**K3, cured at the root (issue 1914).** The memory engine's slot carries the header text.

**K4, cured. THE DRIVER'S CHOICE, not the user's ruling.** The nine attributes do not
count, on the instance and in the symbol's template; a comment line of a code block does
not count. My reading inside it: "a code block" is an instance whose symbol type is
`netlist_commands` (all eight code and netlist symbols of `devices` have that type); on
any other device a line of a value that starts with `*` is the rest of an expression and
still counts. A comment that starts with `;` in the middle of a line still counts (the
verifier's case `code-semicolon`; not in the list).

**K5, cured.** The three cases of the reader and the sentence.

**K6, built.** It was clean and small, inside `hier_instances()` alone: the comment there
says why the redo slots are untouched. Rows read the sheet after each redo.
What it does NOT cover: `xschem list_hierarchy` and a netlist still end the Redo history,
so a Find that has to ask the netlist ends it too. The spec and the issue file say so.

**K7, a row for each of the eight guards and the row that passed for another reason;
none was removed**, except the hold of the action log inside
`ase::ui::var_find_netlist`, which the hold in `ase::ui::var_find` now covers.

**K8, cured.**

**A red the fix agent left, cured.** `tests/headless/test_vhdl_component_index_1611.tcl`,
row P3, was red in the clone before I touched it and green on the base build: it reads
every `check_lib(1,` line of the four sibling netlisters and which index the line tests
its symbol with, and `hier_instances_expands()` had added a second such line to
`src/spice_netlist.c`, spelled through a pointer. The line is spelled with the index now
and the row expects two lines for that file, with the reason written above it.

## Red first

On the base build (`/home/analog/gb07`, the suite files of the clone, no display):
`test_walk_keeps_file_time_1913` 24 failed and 14 passed (every K and Q row, six walks
on two engines; the controls pass), `test_mem_undo_header_1914` 9 failed and 11 passed
(band M's U, S and W rows and row E; two of the nine are the `hier_instances` rows, red
there only because the base has no such command).

In `/home/analog/gopax`, guards taken out, rebuilt each time, the Find suite on the
display arm with an action log (`run_suites.sh --logdir`):

- Round 1 (`x_find_logdir.log`, 54 rows red): the six restoring lines of K2 (the X rows
  "the time the file was read at", and the two P control rows); the restoring line of K3
  (P memory "the sheet's objects" and "the header text"); `pushed` forced to 0 (nine R
  rows on both engines); the restore of `prev_set_modify` (R "the title loses its `*`",
  both engines); the restore of `xctx->format` (P "the format attribute", both);
  `hier_sel_walk(NULL, 0)` (D "on a sheet whose objects are not the ones ..."); the top
  check (E "a top that is a symbol, a directory or no file"); `top_is_shown` (E the `..`
  row and the symbolic link row); `-internal` made a no-op (X "the Netlist button", "the
  hook was not run"); in Tcl the highlights' restore (X "the highlights", three
  outcomes); the hold of the log (F "that line is ALL the log gets", X "the action log",
  four outcomes); `-noalert` (A); the origin guard (G); first listing wins (O); the
  `ase::ui::pane_selected` call (M "clears the other panes at once"); the naming list cut
  to `name lab` (six U rows); the comment strip (two U rows); the three cases of the
  reader (three N rows); the closed-window sentence (G).
- Round 2 (`x2_find_logdir.log`, 19 red): the selection not parked (X "the selection of
  every kind", "the pixels", and the older row "on a line no instance answers to"); no
  line of Find's own (F "each writes ONE line", the log rows); the replay argument
  ignored (three F rows, and three after them as a consequence); the old sentence (O, N
  and X); the button's restore of the `-internal` netlist (X "the Netlist button").
- Round 3 (`x3_find_gui.log`, 3 red): the button's restore of `hier_instances()` (the R
  row on both engines, and the X button row).
- The same copy, the two new suites without a display (`x_1913_1914_nogui.log`): 24 red
  and 8 red.

The view's restore from a lower sheet was seen red in the clone itself before I built it
(`{zoom xorigin yorigin}` differ, then 4437 pixels with the rounded values).

## The verifier's probes, run again in the clone

Logs `re_*.log`. `a1.tcl`: the memory engine's state is SAME after the command (it was
DIFF in `header_text` and the objects); "undo, command, redo" gives 1 then 2 on both
engines; top=symbol, top=dir and top=missing are errors that name the file; top spelled
with `..` lists `tb.sch` once. One more change it shows: a relative top that resolves to
no file was passed over in silence and is an error now ("there is no such file"; the
message also says where it was looked for). `a2.tcl`: the header is kept and the saved
file carries TOP LICENCE; two edits, undo, walk, redo gives +2 on both engines; the
embedded-symbols, generator and deleted-file windows are SAME on the memory engine. Its
220 calls took 21.6 and 24.1 ms per call on the disk engine against the verifier's 16.2
and 15.0, with a load average of 11 to 12 against 8; I did not separate the two causes.
`a4.tcl`: the header text is 21 characters after a plain undo and after a redo. `b1.tcl`:
the nested subcircuit's outer line is placed in `outer.sch`, the `.control` lines read
".control line", the indented continuation is joined; its cases `code-comment` and
`code-semicolon` still answer a use, because the probe gives them a resistor's type (the
suite's row gives a code block's). `b2.tcl`: `x` finds only the device whose width is
`x`; `nfet`, `true`, `alt2` and `colib` find nothing; the top under another spelling and
through a symbolic link is listed once. `c1.tcl`, tabs on and off: the design window with
an unsaved wire, an instance and a wire selected, a highlight and a view is SAME after
the netlist was asked; the button is unchanged; the hook ran 0 times; the save asks once
and the other writer's resistor stays; Find next with the window closed says it is
closed. `c2.tcl` (run with `--logdir`, not with the default log): each Find adds one
line, `ase::ui::var_find colib/tb/w 0 wn`, `... 1 wn`, `... 0 nowhere`. `c3.tcl`:
`hilight_nets` 0 to 0, the snapshot 129 to 129 characters, 0 pixels differ after a
redraw. `e1.tcl` with `list_hierarchy`, `netlist` and `hier_instances`: 0 warnings before
and after, the question comes once, the resistor stays, both engines. `a3.tcl`, `a5.tcl`
and `av.tcl` showed no finding of my list and were not run again.

## valgrind

`p_vg.tcl`, no display, `--leak-check=full`: both engines; the command with good and bad
tops; redo after it; `selection_park` and `selection_unpark` with a good value, across a
netlist, on a changed sheet and with seven malformed values; `list_hierarchy`; a netlist
and an `-internal` netlist of each of the five formats; `xschem get netlist_format_attr`;
`xschem get view` and `xschem set view` with a good value and five bad ones; undo, redo
and a save. Run twice, on the build before my last edits (`vg.log`) and on the final one
(`vg_final.log`). No invalid read or write, no use of an uninitialised value; the two
"definitely lost" records are the verifier's (fontconfig, 320 and 353 bytes); the
"possibly lost" ones are blocks of Tcl's own allocator, the same in both runs; none names
a function of xschem.

## Suites

Through `run_suites.sh`, `AUDIT_DISPLAY=private`, one suite at a time per arm. Two
passes: a wide one on the build before my last edits (the comment edits, the top's error
text, `xschem get view` and `xschem set view`, Find's notices after its line, the spelling
of the `check_lib` line), and the stage's suites again on the final build.

On the final build (`final_nogui.txt`, `final_gui.txt`, `final_logdir.log`):

- `test_ase_find_var_1909`: without a display 170 checks and 11 `skip:` lines (for each
  undo engine the title, the drawing count, and the title and buttons after a save; the
  five display bands); on the display arm 281 checks and 7 `skip:` lines, the rows that
  read the action log; with `run_suites.sh --logdir` 288 checks and no skip.
- `test_walk_keeps_file_time_1913`: 38 and 38. `test_mem_undo_header_1914`: 20 and 20.
- Both arms, PASS: `test_startup_quiz` (318, 403), `test_issue_stamp` (102, 102),
  `test_vhdl_component_index_1611` (18, 18), `test_sod_rect_toggle_1907` (23, 36),
  `test_undo_dir_fail_1725` (28, 30), `test_undo_link_symbols`,
  `test_hier_pdf_links_1333` (89, 89), `test_ps_valid_1350` (28, 28).
- Without a display, PASS: `test_ase_core` (695), `test_auto_specialize_1201` (85),
  `test_netlist_case_collision` (40), `test_selflog_grep_guard` (391).
- Display arm, PASS: `test_sod_colours_1906` (47), `test_ase_window` (392, alone),
  `test_ase_plot_outputs` (295, alone).
- `test_ase_dialogs`, display arm: 1 failed, 390 passed, row G2sens, with the value the
  fix receipt gives for the base build.
- After registering the two new suites, without a display, PASS:
  `test_suite_watchdog_1403` (40), `test_home_isolation` (123), `test_audit_classifier`
  (75).
- `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.

The wide pass: every registered suite that mentions `undo` or runs `xschem netlist`
(`/usr/bin/grep -l`, then the two lists of `tests/run_regression.tcl`), with the suites
that name a function I changed and the ones the driver named: 94 on the arm without a
display and 72 on the display arm (`hlist.txt`, `dlist.txt`; verdicts in
`stream_nogui.txt` and `stream_gui.txt`).

- Without a display: 90 PASS; 3 skip themselves without a display (`test_fluid_editing`,
  `test_netlist_log`, `test_sod_colours_1906`); 1 FAIL, `test_vhdl_component_index_1611`
  row P3, the red described above, green on the final build.
  PASS, with check counts where the suite prints one (names without `test_`):
  add_wire_label 234, annot_hier_0911 15, ase_campaign_gui_1464 78, ase_core 695, ase_dialogs 37, 
  ase_find_var_1909 170, ase_plot_difference_1727 53, ase_plot_outputs 131, ase_preflight 381, 
  ase_probe_deck_1724 230, ase_replace_keeps_1765 78, ase_run_key_1764 4, ase_simdlg_0937 5, 
  ase_simreg_0931 118, ase_terminal_pick_1724 272, ase_trnoise_gui_1467 19, ase_window 72, 
  auto_specialize_1201 85, backannotate_digital 84, calc_cross 187, calc_measure 507, 
  calc_selector_names 139, calc_stack_gestures 6, calc_wave_dest 125, callback_argc 50, 
  check_and_save 15, ciw_interactive_load 12, crossview_paste, dblclick_connected_grow 144, 
  device_limits 31, drag_abort_backup_1716 73, drag_tclvar_reads 41, find_helper 126, 
  fluid_capture_1817, hash_extra_node_warn_0165 15, hier_pdf_links_1333 89, instance_update 95, 
  label_ride 165, label_ride_net_1831, mem_undo_header_1914 20, move_floating_pin_1819, 
  move_landing_1822_1824, move_rail_tail_1825, netlist_case_collision 40, obj_pos_bounds_1719 285, 
  op_annot 486, opa_engine 374, paste_modify_flag_0244 444, perform_action_clear_drawing, pin_at_1724 
  97, pin_marker_1724 81, pin_type_edit, placement_preview_doors 206, placement_wire_gate 187, 
  probes_to_saves_1901, ps_valid_1350 28, raw_ascii_point_bounds 511, replay_door_1619 63, 
  sch_add_pin 34, select_log_1620 31, selection_dim_1769 34, selflog_grep_guard 391, shape_draw_gate 
  421, signal_short_nohier_0230 11, sky130_geometry_guards, sky130_res_series 23, 
  sod_rect_toggle_1907 23, startup_quiz 318, sym_path_paren_1605 13, toggle_case 12, 
  typeless_symbol_1603 9, undo_dir_fail_1725 28, undo_link_symbols, unused_attr_0970 67, 
  upstream_memsafety_port 13, walk_keeps_file_time_1913 38, wave_add_graph_undo 22, 
  wave_expr_reattach_1734 35, wave_grid 508, wave_overlay_la1780 167, wave_reload_1766 8, 
  wave_sigbrowser 154, wave_subwindows 302, wave_tabs 56, wave_trace_menu 71, wave_undo_view_1781 8, 
  wire_drag_junction_1740 50, wire_split, zero_point_pos_at_0852 41, zero_point_raw_0836 74
- Display arm: 65 PASS. `test_vhdl_component_index_1611` as above. `test_ase_dialogs`
  G2sens as above. `test_ase_window` 1 failed of 392 beside my probes, ALL PASS alone on
  the final build. `test_ase_plot_outputs` timed out at 200 s beside my probes and
  passed alone. `test_netlist_log` prints no verdict under `run_suites.sh` without
  `--logdir` (the fix receipt met the same). `test_paste_modify_flag_0244` and
  `test_placement_preview_doors` timed out at 200 s, in the stream and again alone:
  see the new defects, 5. Both pass without a display (206 and 444 checks).
  PASS (names without `test_`):
  add_wire_label 223, annot_declutter_1244 134, ase_campaign_gui_1464 162, ase_core 695, 
  ase_find_var_1909 272, ase_plot_difference_1727 208, ase_replace_keeps_1765 274, ase_run_key_1764 
  18, ase_simdlg_0937 55, ase_terminal_pick_1724 272, ase_trnoise_gui_1467 63, auto_specialize_1201 
  85, calc_buffer 131, calc_pick 177, calc_plot 133, calc_refusal_ciw 28, calc_skeleton 630, 
  calc_stack_gestures 22, calc_widgets 271, check_and_save 21, close_other_window_1720 137, 
  dblclick_connected_grow 186, device_limits 43, drag_abort_backup_1716 111, fluid_capture_1817, 
  fluid_editing 28, hier_pdf_links_1333 89, mem_undo_header_1914 20, move_floating_pin_1819, 
  move_landing_1822_1824, move_rail_tail_1825, netlist_case_collision 41, obj_pos_bounds_1719 285, 
  op_annot 493, opa_window 124, perform_action_clear_drawing, pin_marker_1724 151, ps_valid_1350 28, 
  rdw_keys_1245 106, replay_door_1619 65, select_log_1620 34, selection_dim_1769 92, 
  selection_look_pixels 201, selflog_grep_guard 391, sky130_geometry_guards, sky130_res_series 34, 
  sod_colours_1906 47, sod_rect_toggle_1907 36, sod_take_back_1903 35, startup_quiz 403, toggle_case 
  13, undo_dir_fail_1725 30, undo_link_symbols, walk_keeps_file_time_1913 38, wave_add_graph_undo 32, 
  wave_expr_reattach_1734 76, wave_grid 762, wave_overlay_la1780 801, wave_reload_1766 43, 
  wave_subwindows 609, wave_tabs 174, wave_trace_menu 407, wave_undo_view_1781 50, wave_viewer 536, 
  wire_drag_junction_1740 59

Not run: the full regression; anything on `:0`.

## What is left, or not measured

- Time: about 95 minutes on the clock against a box of 70, most of the overrun in the
  wide pass of suites and in the timing comparison of the two slow ones.

- A Find that asks the netlist ends the Redo history of the design window. Keeping it
  means taking the netlisters' walks apart as `hier_instances()` was; not built.
- K6 with the undo ring full (more edits than slots) and with a push that does not take
  (the disk engine failing over to memory) is argued in the comment, not measured.
- The memory undo engine on the user's path (Find through the ASE-L window with
  `undo_type memory`): band X runs on the default engine. Bands P, R and D and the two
  new suites run both.
- The tabbed interface off for `c2.tcl` and `c3.tcl` (`c1.tcl` ran both ways).
- No row drives a fluid-editing drag and reads the header text (issue 1914, open 1).
- The hierarchical PDF print after the cure of issue 1913 (the same function, no row).
- `xschem hier_instances` with a top that is the same file as a LOWER sheet under
  another spelling is still listed twice; only the sheet shown is recognised.
- Nothing ran on `:0`. The suites of this stage that draw (band X's pixels) ran on a
  private Xvfb with openbox.

## Decisions that are the user's

1. Which attributes count as a use (K4 is the driver's list), and whether a `;` comment
   or a `*` line outside a code block should count.
2. One line per Find in the action log, with the moves held (K8), against PLAN.md's
   "what `wviewer::browser_descend_to` leaves there is the model": a replay now re-does
   the Find itself, opening the design window if it must.
3. Whether a Find that asks the netlist should keep the Redo history (see what is left).
4. On the memory undo engine the header text now follows the undo history, as on the
   disk engine: an undo that goes back past a change of the header brings the older one.
5. The fix agent's and the verifier's open decisions stand (the driver's choices, the
   pick mode, the letter case).

## New defects, beside the list

1. **Right after a Find, 115 pixels beside the found element differ from a redraw of the
   same window**, with and without the netlist; a redraw brings them back, and the
   element does show as selected (524 pixels differ from the window with nothing
   selected, 409 after a redraw). `/home/analog/gbs/B/close/c3b.tcl` (the verifier's
   `c3.tcl` with `wn` in place of `nowhere`), display arm: the box is x 530 to 592, y 294
   to 323. A plain `xschem unselect_all; xschem select instance` does not do it
   (`psel.tcl`: 0 pixels on the base build and in the clone). Not looked into.
2. **`ase::with_design_current` does not put the view back** on the lower sheet it
   returns to (the descend that ends the round trip shows the sheet whole), although its
   header says the user is put back exactly where they were. Find repairs it for itself;
   the proc's other caller, `ase::netlist` (Netlist and Run from a lower sheet), was not
   measured. Seen through Find: band X, "nowhere, asked from a lower sheet", before the
   repair.
3. **`xschem list_hierarchy` and every netlist end the Redo history** (the verifier's
   finding 2, on the base walks): two edits, Undo, `xschem netlist`, Redo brings nothing
   back. `a2.tcl` with `VWALK=netlist` in `/home/analog/gb07`.
4. `test_ase_dialogs`, row G2sens, is red on the display arm here as on the base build
   (the fix receipt's defect 4).
5. **`test_placement_preview_doors` does not finish on the display arm, on the base
   build either.** `SUITE_TIMEOUT=900 env -u DISPLAY AUDIT_DISPLAY=private
   tests/headless/run_suites.sh test_placement_preview_doors`, the base build and the
   clone side by side: TIMEOUT after 900 s in both (`slow_gb07.txt`, `slow_gopa.txt`),
   load average about 10. `test_paste_modify_flag_0244` right after it was still running
   in both after 260 s when I stopped my two runs (it timed out at 200 s twice in the
   clone before that); its verdict on the display arm is not known for either build.
   Whether these are stalls or only the load, I did not look.

## Autosave files and what I left

`git status --short --ignored | /usr/bin/grep '~'` in the clone, at my start and at my
end: the same six files, all older than the stage (`tilde_before.txt`, `tilde_now.txt`).
In between, a suite of the wide pass wrote `xschem_library/examples/nand2~.sch` there
(the fix receipt met the same from `test_ase_window` or `test_ase_dialogs`); I removed it.
In `/home/analog/gb07` the list is the one the verifier left. I ran two suites of the
base build in that tree for the timing comparison above; they wrote only their scratch
folder under `tests/headless/.scratch`, and I removed the one my stopped run left, as in
the clone. Nothing of mine is left in `/tmp` (no `xschem_find_*` folder). I stopped two
processes, both my own: the two xschem of that comparison, by pid. My probes worked on
copies in `/home/analog/gbs/B/close/` and in the verifier's own fixture folders, which
its helpers remove. `/home/analog/gopax` is left in place: it holds the clone's sources
as of my last edits, with a build of them (no guard is out in it any more).
