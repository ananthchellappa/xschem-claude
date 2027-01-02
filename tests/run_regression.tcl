#
#  File: run_regression.tcl
#
#  This file is part of XSCHEM,
#  a schematic capture and Spice/Vhdl/Verilog netlisting tool for circuit
#  simulation.
#  Copyright (C) 1998-2023 Stefan Frederik Schippers
#
#  This program is free software; you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation; either version 2 of the License, or
#  (at your option) any later version.
#
#  This program is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.
#
#  You should have received a copy of the GNU General Public License
#  along with this program; if not, write to the Free Software
#  Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA

set tcases [list "create_save" "open_close" "netlisting"]
# Headless (--nogui) xschem-script self-checks: no gold folder needed; each prints
# "ok - ..." per pass and "... : FAIL" per failure and exits nonzero on any failure.
# summarize_all greps FAIL$, so failures are counted like the golden cases.
# test_ase_rundir_1704 is in BOTH lists (issue 1704): its validator, setter,
# dirty, quit-prompt and busy rows are counted here, and its dialog rows run only
# on the display arm, self-skipping here behind an uppercase `SKIP:` line.
# test_ase_saved_results_1705 is in BOTH lists for the same reason (issue 1705):
# its pure-layer rows count here, its form rows run only on the display arm.
# test_dblclick_connected_grow is in BOTH lists (the double-click grow and the
# net-name labels it takes, ruling of 2026-11-21). The command forms pick and
# select with no window, so the engine rows count here: the rings, the labels on
# them, the scope by symbol, Delete and undo, a move and a copy of the grown
# selection. The rows that send events to the canvas and the rows about the action
# log run on the display arm, which passes --logdir; here the suite names both
# bands in two lines that begin with the lower-case word summarize_all counts
# into `skips=`.
# ISSUE 1919: THE LAST BLOCK OF THIS LIST, from test_ase_bus_bits_0159 on, is the
# suites of the waveform viewer, ASE-L, the undo and the highlight families that
# were in no list and whose fences therefore gated nothing: several had rows red
# on an untouched tree for months. Each was measured as this loop runs it
# (started in tests/, no DISPLAY, --nogui, no --logdir) and scored with
# `regression_case_failed` from tests/banner_rule.tcl; most had to be given the
# whole-line `OVERALL: ok` banner first. The ones that skip themselves on this
# arm (no Tk, or no action log) are in `dcases` alone. What was left out, and
# why, is in doc/claude/issues/1919-*.md.
# THE ENTRIES AFTER test_waves_gate are of that issue's second pass:
# test_placement_preview_doors and test_raw_read_dispatch were in no list
# because their display arm never ended (a modal dialog nobody answered, which
# `test_dialog_answer` of scratch.tcl now answers). The second is here alone:
# on a display it dies in a product abort the issue file describes.
# ISSUE 1920, BOTH ARMS: test_op_dump_altshow (the one-dump shape of the device
# operating-point requests, on a stand-in simulator) was in no list while that
# shape became the one every run takes on a simulator whose `show` printer is
# sound; test_ase_real_sim_1920 drives the same shape, and what a campaign with
# no seed is told, on the simulator `ngspice` resolves to, and prints which
# kind that is (tests/headless/sim_kind.tcl).
# test_no_untitled_litter IS THE LAST ENTRY OF THIS LIST AND OF `dcases`, ON
# PURPOSE (the close of issue 1919). This loop starts every case with $PWD =
# tests/, where a suite that edits its untitled buffer leaves `untitled~.sch` in
# the tree. Its row G1 looks at the startup directory after every other case of
# the arm has run, so the next suite registered with that defect is a counted
# failure of the same run; its row G0 holds this position.
set hcases [list "hilight_hier_oracle" "hilight_hier_dump_replay" \
                 "hilight_xwin_sync_headless" "buried_hilight" \
                 "headless/test_ase_preflight" \
                 "headless/test_ciw_interactive_load" \
                 "headless/test_select_inside_argc" \
                 "headless/test_callback_argc" \
                 "headless/test_getprop_index_bounds" \
                 "headless/test_descend_log_absorb" \
                 "headless/test_fluid_editing" \
                 "headless/test_wire_split" \
                 "headless/test_label_strand_oracle" \
                 "headless/test_label_ride" \
                 "headless/test_dblclick_connected_grow" \
                 "headless/test_check_and_save" \
                 "headless/test_toggle_case" \
                 "headless/test_signal_short_nohier_0230" \
                 "headless/test_sch_add_pin" \
                 "headless/test_add_pin_lib_symbol_view" \
                 "headless/test_add_wire_label" \
                 "headless/test_placement_wire_gate" \
                 "headless/test_shape_draw_gate" \
                 "headless/test_crossview_paste" \
                 "headless/test_paste_modify_flag_0244" \
                 "headless/test_pin_type_edit" \
                 "headless/test_find_helper" \
                 "headless/test_instance_update" \
                 "headless/test_sky130a_libmgr" \
                 "headless/test_gf180mcud_libmgr" \
                 "headless/test_ihp_sg13g2_libmgr" \
                 "headless/test_pdk_launcher" \
                 "headless/test_ciw_actionlog_output" \
                 "headless/test_zero_point_raw_0836" \
                 "headless/test_zero_point_pos_at_0852" \
                 "headless/test_op_annot" \
                 "headless/test_backannotate_digital" \
                 "headless/test_results_freshness" \
                 "headless/test_annot_stale_0684" \
                 "headless/test_annot_blank_cause_0909" \
                 "headless/test_annot_hier_0911" \
                 "headless/test_annot_op_behind_tran_1242" \
                 "headless/test_spice_get_node_0861" \
                 "headless/test_recent_conf_compat_0924" \
                 "headless/test_ase_simreg_0931" \
                 "headless/test_ase_simcaps_0948" \
                 "headless/test_ase_optier_0963" \
                 "headless/test_unused_attr_0970" \
                 "headless/test_auto_specialize_1201" \
                 "headless/test_hash_extra_node_warn_0165" \
                 "headless/test_lib_new_path_guards_0799" \
                 "headless/test_lib_dialog_wayout_0999" \
                 "headless/test_descend_doors_1228" \
                 "headless/test_ase_simdlg_0937" \
                 "headless/test_ase_design_window_ro_1761" \
                 "headless/test_ase_bar_session_sim_1762" \
                 "headless/test_ase_save_browse_1763" \
                 "headless/test_ase_run_key_1764" \
                 "headless/test_ase_replace_keeps_1765" \
                 "headless/test_wave_reload_1766" \
                 "headless/test_wave_overlay_latest_1780" \
                 "headless/test_wave_undo_view_1781" \
                 "headless/test_ase_rundir_1704" \
                 "headless/test_ase_saved_results_1705" \
                 "headless/test_suite_watchdog_1403" \
                 "headless/test_ase_core" \
                 "headless/test_ase_dialogs" \
                 "headless/test_ase_persist" \
                 "headless/test_ase_options_1437" \
                 "headless/test_ase_predeck_1439" \
                 "headless/test_ase_run_seed" \
                 "headless/test_ase_netlist_display" \
                 "headless/test_device_limits" \
                 "headless/test_sky130_res_series" \
                 "headless/test_sky130_geometry_guards" \
                 "headless/test_sky130_model_bins" \
                 "headless/test_sky130_geometry_cleanup" \
                 "headless/test_probes_to_saves_1901" \
                 "headless/test_go_back_readonly_1905" \
                 "headless/test_ase_optsheet_1441" \
                 "headless/test_ase_effective_1442" \
                 "headless/test_ase_meas_1443" \
                 "headless/test_ase_sp_1452" \
                 "headless/test_ase_converge_1459" \
                 "headless/test_ase_conv_gui_1460" \
                 "headless/test_ase_campaign_1462" \
                 "headless/test_ase_campaign_gui_1464" \
                 "headless/test_ase_events_1465" \
                 "headless/test_ase_trnoise_1466" \
                 "headless/test_ase_trnoise_gui_1467" \
                 "headless/test_ase_variant_1470" \
                 "headless/test_ase_simwin_variant_1471" \
                 "headless/test_regression_concurrency_1476" \
                 "headless/test_issue_stamp" \
                 "headless/test_home_isolation" \
                 "headless/test_t1_display_arm" \
                 "headless/test_home_isolation_sh" \
                 "headless/test_untitled_autosave_1486" \
                 "headless/test_input_line_inject_1352" \
                 "headless/test_preview_name_inject_1601" \
                 "headless/test_generator_paren_1604" \
                 "headless/test_hier_pdf_links_1333" \
                 "headless/test_ps_valid_1350" \
                 "headless/test_typeless_symbol_1603" \
                 "headless/test_ev_precision_bound_1606" \
                 "headless/test_snprintf_fmt_1608" \
                 "headless/test_scratch_home_note" \
                 "headless/test_generator_shell_1610" \
                 "headless/test_vhdl_component_index_1611" \
                 "headless/test_svg_export_fail_1614" \
                 "headless/test_raw_schname_0514" \
                 "headless/test_replay_door_1619" \
                 "headless/test_select_log_1620" \
                 "headless/test_selflog_grep_guard" \
                 "headless/test_registered_banner_1626" \
                 "headless/test_divis_zero_1628" \
                 "headless/test_obj_pos_bounds_1719" \
                 "headless/test_sky130_fet_pin_voltage" \
                 "headless/test_sky130_multiplier_shown_1943" \
                 "headless/test_unworked_text_said_1972" \
                 "headless/test_upstream_memsafety_port" \
                 "headless/test_raw_variable_index" \
                 "headless/test_raw_complex_block_2302" \
                 "headless/test_calc_engine" \
                 "headless/test_calc_phase_unwrapped" \
                 "headless/test_calc_scratch_reuse" \
                 "headless/test_calc_cross" \
                 "headless/test_calc_measure" \
                 "headless/test_calc_wave_dest" \
                 "headless/test_calc_selector_names" \
                 "headless/test_calc_engnum" \
                 "headless/test_calc_arg_keys" \
                 "headless/test_calc_stack_gestures" \
                 "headless/test_calc_quotes" \
                 "headless/test_calc_analysis_tokens" \
                 "headless/test_calc_eval_text" \
                 "headless/test_calc_event_verbs_1760" \
                 "headless/test_calc_strobe_1787" \
                 "headless/test_ase_outputs_eval" \
                 "headless/test_ase_optexport" \
                 "headless/test_ase_outputs_tabs" \
                 "headless/test_ase_meas_in_measures_1768" \
                 "headless/test_ase_op_measures" \
                 "headless/test_ase_plot_outputs" \
                 "headless/test_wave_sigbrowser" \
                 "headless/test_wave_grid" \
                 "headless/test_wave_ac_axes" \
                 "headless/test_wave_axis_menu" \
                 "headless/test_node_token_split" \
                 "headless/test_raw_ascii_point_bounds" \
                 "headless/test_del_negative_arg" \
                 "headless/test_nh_editor_persist" \
                 "headless/test_wave_add_graph_undo" \
                 "headless/test_utils_install_0458" \
                 "headless/test_sym_path_paren_1605" \
                 "headless/test_wave_trace_menu" \
                 "headless/test_wave_tabs" \
                 "headless/test_ase_window" \
                 "headless/test_rdw_help" \
                 "headless/test_ase_dc_param_sweep" \
                  "headless/test_wave_subwindows" \
                  "headless/test_drag_tclvar_reads" \
                  "headless/test_drag_abort_backup_1716" \
                  "headless/test_undo_dir_fail_1725" \
                  "headless/test_selection_look_plumbing" \
                  "headless/test_selection_dim_1769" \
                  "headless/test_startup_quiz" \
                  "headless/test_copy_retarget" \
                  "headless/test_pin_at_1724" \
                  "headless/test_ase_probe_deck_1724" \
                  "headless/test_ase_terminal_pick_1724" \
                  "headless/test_pin_marker_1724" \
                  "headless/test_cmdmode_0201" \
                  "headless/test_ase_plot_difference_1727" \
                  "headless/test_sod_rect_toggle_1907" \
                  "headless/test_ase_find_var_1909" \
                  "headless/test_walk_keeps_file_time_1913" \
                  "headless/test_mem_undo_header_1914" \
                  "headless/test_wave_wheel_axis_1910" \
                  "headless/test_walks_leave_window_1916" \
                  "headless/test_wave_zoom_steps_1917" \
                  "headless/test_own_hilight_stays_1918" \
                  "headless/test_wave_expr_reattach_1734" \
                  "headless/test_ase_pane_dividers_1737" \
                  "headless/test_libmgr_raise_1738" \
                  "headless/test_wire_drag_junction_1740" \
                  "headless/test_opa_engine" \
                  "headless/test_fluid_capture_1817" \
                  "headless/test_move_floating_pin_1819" \
                  "headless/test_move_landing_1822_1824" \
                  "headless/test_move_rail_tail_1825" \
                  "headless/test_label_ride_net_1831" \
                  "headless/test_move_landing_guard" \
                 "headless/test_ase_bus_bits_0159" \
                 "headless/test_ase_cosim" \
                 "headless/test_ase_current_repair" \
                 "headless/test_ase_final" \
                 "headless/test_ase_final_gf180" \
                 "headless/test_ase_hier_pick_0161" \
                 "headless/test_ase_hier_plot_0168" \
                 "headless/test_ase_launch" \
                 "headless/test_ase_locked_wire_pick_0160" \
                 "headless/test_ase_print_bracket_0167" \
                 "headless/test_ase_result_case" \
                 "headless/test_ase_savestate_adopt" \
                 "headless/test_ase_simchoice_1395" \
                 "headless/test_ase_sod_case" \
                 "headless/test_ase_unnamed_net" \
                 "headless/test_ase_view" \
                 "headless/test_gf180_ase_defaults" \
                 "headless/test_hilight_case_senders" \
                 "headless/test_raw_case_mode" \
                 "headless/test_raw_read_failure_0306" \
                 "headless/test_results_dialog" \
                 "headless/test_results_select" \
                 "headless/test_scripted_shape_undo" \
                 "headless/test_undo_link_symbols" \
                 "headless/test_undo_selection" \
                 "headless/test_wave_axis_zoom" \
                 "headless/test_wave_casemode" \
                 "headless/test_wave_clear_all" \
                 "headless/test_wave_cursor_crossdb" \
                 "headless/test_wave_drag_preview" \
                 "headless/test_wave_empty_strips" \
                 "headless/test_wave_hilight" \
                 "headless/test_wave_legend" \
                 "headless/test_wave_modes" \
                 "headless/test_wave_sigbrowser_0312" \
                 "headless/test_wave_sigbrowser_0315" \
                 "headless/test_wave_sigbrowser_0318" \
                 "headless/test_wave_sigbrowser_0319" \
                 "headless/test_wave_sigbrowser_2pane" \
                 "headless/test_wave_sigbrowser_digital" \
                 "headless/test_wave_sigbrowser_i11" \
                 "headless/test_wave_sigbrowser_i12" \
                 "headless/test_wave_sigbrowser_i1315" \
                 "headless/test_wave_sigbrowser_i14" \
                 "headless/test_wave_sigbrowser_keys" \
                 "headless/test_wave_sigbrowser_sea" \
                 "headless/test_wave_sigsearch" \
                 "headless/test_wave_snap" \
                 "headless/test_wave_split_strip" \
                 "headless/test_waves_gate" \
                 "headless/test_placement_preview_doors" \
                 "headless/test_raw_read_dispatch" \
                 "headless/test_op_dump_altshow" \
                 "headless/test_ase_real_sim_1920" \
                 "headless/test_ase_campaign_relative_include_1929" \
                 "headless/test_wave_fit_zoom_undo_1922" \
                 "headless/test_wave_axes_dialog_1927" \
                 "headless/test_wave_split_keeps_axis_kind_1942" \
                 "headless/test_wave_empty_strip_and_undo_1945" \
                 "headless/test_wave_axis_undo_and_follow_1971" \
                 "headless/test_ase_number_reader_decimal_1931" \
                 "headless/test_ase_number_readers_1941" \
                 "headless/test_ase_cosim_sentence_and_tran_wrap_1949" \
                 "headless/test_netlist_keeps_selection_1923" \
                 "headless/test_netlist_holds_window_1924" \
                 "headless/test_op_save_walk_keeps_mode_1926" \
                 "headless/test_op_values_stay_on_way_up_1953" \
                 "headless/test_already_open_question_1954" \
                 "headless/test_block_beside_bench_question_1961" \
                 "headless/test_op_values_marked_after_edit_1962" \
                 "headless/test_ase_campaign_tick_needs_axis_1928" \
                 "headless/test_ase_netlist_in_block_unsaved_1935" \
                 "headless/test_walk_keeps_unsaved_edit_1936" \
                 "headless/test_ase_netlist_refused_in_edited_block_1937" \
                 "headless/test_edited_sheets_say_it_1950" \
                 "headless/test_run_says_stale_netlist_1969" \
                 "headless/test_notice_in_log_and_status_field_1970" \
                 "headless/test_ase_op_cards_on_edited_bench_1938" \
                 "headless/test_descend_refused_without_autosave_1951" \
                 "headless/test_autosave_write_checked_1952" \
                 "headless/test_in_hand_not_written_at_the_way_down_1956" \
                 "headless/test_ase_way_home_is_asked_1957" \
                 "headless/test_autosave_written_beside_and_renamed_1958" \
                 "headless/test_file_doors_ask_1959" \
                 "headless/test_save_unwritable_says_1960" \
                 "headless/test_ase_run_campaign_checks_1932" \
                 "headless/test_ase_campaign_while_running_1939" \
                 "headless/test_ase_campaign_says_why_1947" \
                 "headless/test_ase_recreate_own_window_1933" \
                 "headless/test_window_opens_inside_screen_1955" \
                 "headless/test_ase_status_bar_says_it_1948" \
                 "headless/test_ase_run_writes_and_deletes_1968" \
                 "headless/test_ase_campaign_stop_and_front_1946" \
                 "headless/test_ase_campaign_stop_entries_1965" \
                 "headless/test_ase_campaign_form_and_close_1966" \
                 "headless/test_ase_campaign_supply_line_1967" \
                 "headless/test_wait_marks_same_window_1963" \
                 "headless/test_ase_stopped_run_and_exit_1964" \
                 "headless/test_more_sentences_in_status_line_1988" \
                 "headless/test_ase_campaign_rerun_running_dash_1985" \
                 "headless/test_way_down_refused_stays_1982" \
                 "headless/test_quit_asks_first_1978" \
                 "headless/test_ase_run_asks_at_close_1979" \
                 "headless/test_discard_removes_autosave_1980" \
                 "headless/test_alt2_new_tab_and_menu_keys_1981" \
                 "headless/test_ase_run_says_no_netlist_1984" \
                 "headless/test_netlist_unworked_line_said_1989" \
                 "headless/test_undo_snapshot_checked_1973" \
                 "headless/test_save_written_beside_and_renamed_1974" \
                 "headless/test_other_writes_say_it_1975" \
                 "headless/test_wave_follow_at_reload_1987" \
                 "headless/test_phase_rows_plot_1986" \
                 "headless/test_click_leaves_nothing_1976" \
                 "headless/test_given_up_leaves_no_step_1977" \
                 "headless/test_doors_count_places_first_2000" \
                 "headless/test_last_tab_close_empties_undo_2002" \
                 "headless/test_undo_kept_across_a_look_2008" \
                 "headless/test_quit_asks_again_1998" \
                 "headless/test_ase_rerun_point_empty_folder_2016" \
                 "headless/test_ase_rerun_point_keeps_rows_2017" \
                 "headless/test_paste_in_hand_writes_nothing_2005" \
                 "headless/test_text_placed_alone_2006" \
                 "headless/test_u_steps_a_wire_run_2007" \
                 "headless/test_ase_plot_row_cure_2023" \
                 "headless/test_wave_noise_log_x_2024" \
                 "headless/test_wave_made_strip_x_2027" \
                 "headless/test_level_file_of_another_session_1999" \
                 "headless/test_menu_keys_follow_table_2003" \
                 "headless/test_export_view_and_selection_2004" \
                 "headless/test_autosave_mode_and_new_hidden_file_1990" \
                 "headless/test_save_as_removes_old_autosave_1991" \
                 "headless/test_autosave_sentence_names_the_cause_1992" \
                 "headless/test_xschem_save_answers_1993" \
                 "headless/test_netlist_lacks_said_at_run_end_2011" \
                 "headless/test_netlist_device_line_said_2012" \
                 "headless/test_ase_run_key_minimized_ciw_2013" \
                 "headless/test_ase_log_last_line_names_the_door_2014" \
                 "headless/test_ase_delete_gone_result_2015" \
                 "headless/test_way_down_form_and_attribute_2009" \
                 "headless/test_way_down_not_a_schematic_2010" \
                 "headless/test_doors_ask_before_sheet_goes_1994" \
                 "headless/test_unreadable_file_is_not_loaded_1995" \
                 "headless/test_in_hand_given_up_when_sheet_replaced_1996" \
                 "headless/test_typed_reload_and_clear_ask_2029" \
                 "headless/test_typed_load_unreadable_refused_2030" \
                 "headless/test_clear_empties_undo_2031" \
                 "headless/test_ac_sum_of_magnitudes_2019" \
                 "headless/test_ac_real_difference_2043" \
                 "headless/test_row_legend_and_value_cell_2020" \
                 "headless/test_reload_row_with_no_curve_2021" \
                 "headless/test_phase_own_strip_2022" \
                 "headless/test_netlist_or_save_gives_up_a_move_2028" \
                 "headless/test_netlist_block_definition_said_2091" \
                 "headless/test_netlist_value_question_mark_said_2092" \
                 "headless/test_generator_name_no_tail_2093" \
                 "headless/test_way_up_short_form_2042" \
                 "headless/test_u_gives_up_a_line_or_a_shape_2045" \
                 "headless/test_pin_names_stay_on_a_symbol_sheet_2046" \
                 "headless/test_session_asked_again_2052" \
                 "headless/test_ask_save_file_gone_2053" \
                 "headless/test_simulate_stop_line_2054" \
                 "headless/test_refusal_before_already_open_2075" \
                 "headless/test_one_set_of_words_second_tab_2076" \
                 "headless/test_block_tab_closes_without_a_word_2077" \
                 "headless/test_undo_kept_when_block_is_as_it_was_2047" \
                 "headless/test_u_says_why_after_a_way_up_2048" \
                 "headless/test_in_hand_costs_one_step_2049" \
                 "headless/test_readonly_mark_changes_only_when_asked_2033" \
                 "headless/test_save_looks_at_the_name_once_more_2036" \
                 "headless/test_unit_own_strip_2071" \
                 "headless/test_append_plot_undo_2072" \
                 "headless/test_wave_log_strip_own_x_2073" \
                 "headless/test_ase_param_row_handover_2074" \
                 "headless/test_wave_sharedx_user_strip_2082" \
                 "headless/test_wave_typed_x_kept_2083" \
                 "headless/test_wave_y_zoom_at_follow_2084" \
                 "headless/test_wave_undo_follows_view_2085" \
                 "headless/test_wave_undo_row_rule_2086" \
                 "headless/test_one_level_netlist_says_it_2094" \
                 "headless/test_ase_save_device_current_2095" \
                 "headless/test_descend_form_marks_refused_file_2037" \
                 "headless/test_short_form_after_yes_2038" \
                 "headless/test_walks_stay_on_the_sheet_2039" \
                 "headless/test_ase_run_key_refused_keyboard_2068" \
                 "headless/test_ase_results_box_over_dialog_2069" \
                 "headless/test_ase_saved_folder_unreadable_2070" \
                 "headless/test_wave_is_empty_names_saved_2063" \
                 "headless/test_wave_other_doors_no_curve_2064" \
                 "headless/test_wave_one_point_said_2065" \
                 "headless/test_wave_legend_cut_signal_2066" \
                 "headless/test_ase_row_other_kind_cause_2067" \
                 "headless/test_ase_campaign_axis_any_name_2055" \
                 "headless/test_ase_campaign_meas_meaning_2056" \
                 "headless/test_ase_campaign_point_folder_sentence_2057" \
                 "headless/test_ase_campaign_nostart_ase_once_2058" \
                 "headless/test_two_menu_texts_name_their_own_key_2059" \
                 "headless/test_png_pdf_export_no_folder_said_2060" \
                 "headless/test_simulate_no_terminal_said_2061" \
                 "headless/test_setprop_not_taken_said_2062" \
                 "headless/test_save_asks_after_another_tabs_save_2096" \
                 "headless/test_no_save_over_an_unread_change_2453" \
                 "headless/test_move_given_up_at_quit_and_way_up_2113" \
                 "headless/test_wire_or_line_begun_given_up_at_way_up_2114" \
                 "headless/test_wire_and_line_give_each_other_up_2115" \
                 "headless/test_edit_beside_other_tabs_file_2099" \
                 "headless/test_clear_leaves_other_tabs_autosave_2100" \
                 "headless/test_way_up_short_form_says_tab_2102" \
                 "headless/test_way_down_while_a_point_runs_2103" \
                 "headless/test_quit_names_the_tab_2104" \
                 "headless/test_quit_without_display_2106" \
                 "headless/test_raw_noise_read_2146" \
                 "headless/test_plot_no_row_cells_2137" \
                 "headless/test_tab_back_rows_rule_2138" \
                 "headless/test_reload_selected_gone_2139" \
                 "headless/test_replace_plot_step_2140" \
                 "headless/test_run_keyboard_stays_2121" \
                 "headless/test_netlist_last_token_wrapper_2149" \
                 "headless/test_verilog_generator_name_2150" \
                 "headless/test_way_down_of_a_tab_that_only_carried_2097" \
                 "headless/test_no_at_a_save_writes_autosave_2098" \
                 "headless/test_run_from_session_keeps_windows_2122" \
                 "headless/test_ciw_names_waveforms_window_2123" \
                 "headless/test_typed_line_echo_names_its_sheet_2379" \
                 "headless/test_run_key_answers_busy_2124" \
                 "headless/test_run_key_log_line_2125" \
                 "headless/test_thing_in_hand_given_up_by_u_2117" \
                 "headless/test_undo_kept_across_ase_trip_2118" \
                 "headless/test_own_schematic_taken_is_logged_2119" \
                 "headless/test_results_select_is_logged_2120" \
                 "headless/test_door_refuses_while_another_command_waits_2110" \
                 "headless/test_descend_command_says_why_when_busy_2111" \
                 "headless/test_calc_meas_expr_arg_2145" \
                 "headless/test_noise_run_plots_2147" \
                 "headless/test_ase_notice_asked_at_netlist_2126" \
                 "headless/test_ase_load_reads_unchanged_2128" \
                 "headless/test_ase_bus_save_says_it_2129" \
                 "headless/test_ase_campres_picks_apart_2134" \
                 "headless/test_ase_campres_dash_count_2135" \
                 "headless/test_ase_meas_name_like_net_2136" \
                 "headless/test_ase_state_boxes_over_window_2130" \
                 "headless/test_ase_delete_box_names_result_2131" \
                 "headless/test_ase_delete_overwrite_boxes_start_on_cancel_2132" \
                 "headless/test_ase_campres_second_beside_first_2133" \
                 "headless/test_wave_zoom_other_scale_2141" \
                 "headless/test_wave_axes_form_strip_2142" \
                 "headless/test_count_ceiling_2153" \
                 "headless/test_count_correction_said_2154" \
                 "headless/test_noise_other_doors_2148" \
                 "headless/test_form_frame_in_view_2155" \
                 "headless/test_info_window_in_view_2156" \
                 "headless/test_export_names_say_nothing_written_2157" \
                 "headless/test_export_that_writes_takes_line_away_2158" \
                 "headless/test_terminal_doors_no_terminal_said_2159" \
                 "headless/test_working_folder_put_back_2160" \
                 "headless/test_netlist_reads_changed_symbols_2151" \
                 "headless/test_hier_instances_lib_test_keeps_path_2152" \
                 "headless/test_wave_keep_selected_2161" \
                 "headless/test_calc_number_token_2163" \
                 "headless/test_ravg_negative_window_2164" \
                 "headless/test_ase_meas_behind_net_dash_2179" \
                 "headless/test_ase_meas_behind_net_deck_2179" \
                 "headless/test_ase_meas_note_anew_2180" \
                 "headless/test_ase_rerun_front_row_keeps_2181" \
                 "headless/test_ase_campaign_table_unwritable_2182" \
                 "headless/test_action_pos_2162" \
                 "headless/test_exit_without_display_keeps_autosave_2173" \
                 "headless/test_refusal_line_comes_down_2174" \
                 "headless/test_ase_trip_home_takes_its_sheet_2177" \
                 "headless/test_u_says_why_after_ase_trip_2178" \
                 "headless/test_replayed_form_line_keeps_cell_2168" \
                 "headless/test_replayed_quit_line_asks_2169" \
                 "headless/test_ase_tip_wraps_2183" \
                 "headless/test_ase_bracket_device_says_it_2184" \
                 "headless/test_ase_choose_applies_all_2185" \
                 "headless/test_ase_boxes_return_on_focus_2186" \
                 "headless/test_second_door_form_up_2166" \
                 "headless/test_door_refuses_while_form_holds_typed_2170" \
                 "headless/test_new_tab_door_writes_its_line_2171" \
                 "headless/test_way_down_busy_other_reason_2172" \
                 "headless/test_flat_netlist_param_scan_2175" \
                 "headless/test_netlist_sheet_takes_cell_symbol_2176" \
                 "headless/test_start_line_png_svg_end_2189" \
                 "headless/test_start_line_print_exit_code_2190" \
                 "headless/test_file_dialog_tilde_names_2191" \
                 "headless/test_wave_wheel_two_scales_2187" \
                 "headless/test_plot_selected_gone_2188" \
                 "headless/test_limits_line_in_form_2167" \
                 "headless/test_hover_pin_release_2223" \
                 "headless/test_escape_gives_up_a_started_line_2193" \
                 "headless/test_log_pickup_and_clicks_2225" \
                 "headless/test_given_up_doors_leave_comment_2192" \
                 "headless/test_close_schematic_ok_writes_discard_line_2231" \
                 "headless/test_log_lines_replay_as_the_session_went_2232" \
                 "headless/test_replay_says_refused_run_lines_2195" \
                 "headless/test_replay_chooser_lists_session_logs_2196" \
                 "headless/test_typed_replay_asks_at_quit_line_2229" \
                 "headless/test_replay_door_says_chooser_error_2230" \
                 "headless/test_session_ending_in_replay_writes_line_2233" \
                 "headless/test_escape_move_then_polygon_2205" \
                 "headless/test_resting_command_not_in_progress_2206" \
                 "headless/test_save_note_names_the_tab_2197" \
                 "headless/test_whole_sentence_says_tab_2198" \
                 "headless/test_ctrl_w_asks_while_bench_runs_2200" \
                 "headless/test_wave_delete_keeps_windows_2221" \
                 "headless/test_wave_clear_all_undo_2222" \
                 "headless/test_ase_viewer_keys_2220" \
                 "headless/test_plot_join_keeps_keyboard_2336" \
                 "headless/test_replayed_form_line_finds_by_name_2228" \
                 "headless/test_descend_line_names_view_and_copy_2234" \
                 "headless/test_rdw_seam_1245" \
                 "headless/test_calc_device_param_window_2209" \
                 "headless/test_ase_meas_tab_follows_v_2235" \
                 "headless/test_count_word_own_count_2201" \
                 "headless/test_form_after_prev_next_2202" \
                 "headless/test_field_area_follows_screen_2203" \
                 "headless/test_all_selected_says_2226" \
                 "headless/test_cleanup_names_count_above_ceiling_2204" \
                 "headless/test_terminal_setting_unread_says_one_sentence_2215" \
                 "headless/test_terminal_several_words_and_end_step_2216" \
                 "headless/test_start_line_three_things_2238" \
                 "headless/test_ase_run_entries_write_run_line_2194" \
                 "headless/test_ase_netlist_doors_keep_windows_2213" \
                 "headless/test_noise_under_klu_is_a_caution_2214" \
                 "headless/test_arm_need_2239" \
                 "headless/test_hi_descend" \
                 "headless/test_op_param_store_1245" \
                 "headless/test_replay_door_asks_once_over_unsaved_work_2240" \
                 "headless/test_wave_pan_line_axes_form_2207" \
                 "headless/test_noise_spectra_log_y_2208" \
                 "headless/test_dp_noted_noise_agrees_2210" \
                 "headless/test_short_forms_go_at_run_start_2211" \
                 "headless/test_sel_away_short_form_2236" \
                 "headless/test_log_ends_as_session_2241" \
                 "headless/test_wire_end_click_selects_its_wire_2237" \
                 "headless/test_execute_tcl_dialog_one_press_at_a_time_2267" \
                 "headless/test_tall_question_box_scrolls_2269" \
                 "headless/test_ase_global_options_2283" \
                 "headless/test_pins_size_keys_2284" \
                 "headless/test_wave_emptied_undo_plot_2270" \
                 "headless/test_wave_emptied_zoom_door_2271" \
                 "headless/test_form_stays_above_2272" \
                 "headless/test_opa_mismatch_sigma_2282" \
                 "headless/test_draw_key_gives_up_a_move_2259" \
                 "headless/test_delete_gives_up_a_placement_2260" \
                 "headless/test_polygon_below_three_points_2261" \
                 "headless/test_text_after_stretch_key_twice_2262" \
                 "headless/test_stretch_wait_given_up_2285" \
                 "headless/test_paste_gives_up_a_move_2286" \
                 "headless/test_ctrl_press_line_2249" \
                 "headless/test_click_line_pick_distance_2250" \
                 "headless/test_rectangle_line_2251" \
                 "headless/test_own_deselect_line_2278" \
                 "headless/test_flat_netlist_lib_line_keeps_path_2248" \
                 "headless/test_ase_load_and_rundir_write_answer_2257" \
                 "headless/test_ase_kept_state_named_in_log_2258" \
                 "headless/test_ase_replay_starts_no_simulation_2257" \
                 "headless/test_ase_results_save_select_write_answer_2257" \
                 "headless/test_wave_emptied_fit_y_2279" \
                 "headless/test_tab_line_that_makes_none_stops_replay_2252" \
                 "headless/test_way_down_that_stays_stops_replay_2253" \
                 "headless/test_log_writes_name_once_2254" \
                 "headless/test_stopped_form_line_sentence_2255" \
                 "headless/test_replay_holds_editor_simulate_and_netlist_2298" \
                 "headless/test_replay_end_sentence_names_each_kind_2299" \
                 "headless/test_other_form_door_says_2263" \
                 "headless/test_edit_prop_scope_asks_door_2264" \
                 "headless/test_close_quit_say_form_up_2265" \
                 "headless/test_empty_count_all_selected_says_2266" \
                 "headless/test_rdw_window_1245" \
                 "headless/test_undo_move_keep_selection" \
                 "headless/test_dp_refused_short_2276" \
                 "headless/test_sel_file_away_2277" \
                 "headless/test_start_offer_not_given_up_2290" \
                 "headless/test_count_word_after_tab_2280" \
                 "headless/test_yes_writes_named_device_2281" \
                 "headless/test_flat_netlist_outside_cells_2287" \
                 "headless/test_autosave_file_not_this_windows_2300" \
                 "headless/test_quiet_load_notes_file_time_2301" \
                 "headless/test_wave_bare_strip_gesture_2273" \
                 "headless/test_wave_engine_box_pan_with_2274" \
                 "headless/test_put_down_selects_2303" \
                 "headless/test_drag_out_and_back_gives_wire_ends_back_2304" \
                 "headless/test_pin_reach_one_grid_step_2305" \
                 "headless/test_hover_wire_end_2330" \
                 "headless/test_wave_close_tab_asks_2306" \
                 "headless/test_ctrl_w_asks_while_simulate_runs_2308" \
                 "headless/test_refused_close_line_goes_at_apply_2309" \
                 "headless/test_menu_tick_value_in_log_2327" \
                 "headless/test_zero_length_wire_in_file_2331" \
                 "headless/test_wave_second_form_steps_2307" \
                 "headless/test_free_end_stays_when_its_device_is_dragged_2326" \
                 "headless/test_a_drag_never_changes_the_nets_unsaid_2352" \
                 "headless/test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355" \
                 "headless/test_a_waiting_move_takes_the_wires_of_its_pick_2357" \
                 "headless/test_a_pin_that_left_its_net_is_said_2360" \
                 "headless/test_ase_features_switch_2332" \
                 "headless/test_ase_accuracy_preset_2333" \
                 "headless/test_run_log_lines_passed_over_2325" \
                 "headless/test_wave_selected_to_schematic_2335" \
                 "headless/test_ase_tran_temp_schedule_2334" \
                 "headless/test_opa_mm_corner_draw_2316" \
                 "headless/test_text_edge_line_2310" \
                 "headless/test_same_cell_key_selects_2311" \
                 "headless/test_cleanup_names_finger_count_above_range_2312" \
                 "headless/test_short_line_where_you_look_2321" \
                 "headless/test_key_setting_value_in_log_2327" \
                 "headless/test_opa_process_corner_2337" \
                 "headless/test_switch_with_no_name_refuses_2314" \
                 "headless/test_mid_drag_other_button_turn_or_key_2304" \
                 "headless/test_restored_window_cut_to_screen_2339" \
                 "headless/test_info_window_keeps_keyboard_in_sheet_2340" \
                 "headless/test_close_button_says_form_up_2341" \
                 "headless/test_palette_menu_entry_writes_no_line_2342" \
                 "headless/test_compare_with_no_file_gives_up_2343" \
                 "headless/test_held_click_in_scope_close_tab_beside_viewer_2328" \
                 "headless/test_tab_menu_save_names_its_tab_2344" \
                 "headless/test_ase_global_unit_rule_2322" \
                 "headless/test_ase_defas_caution_2324" \
                 "headless/test_same_cell_refusal_where_you_look_2348" \
                 "headless/test_insert_text_while_a_form_waits_2349" \
                 "headless/test_ase_checkpointed_tran_that_fails_2353" \
                 "headless/test_ase_tran_infotimes_2354" \
                 "headless/test_ase_checkpoint_loop_under_interp_2356" \
                 "headless/test_a_replay_goes_on_where_its_session_went_on_2358" \
                 "headless/test_doors_write_their_line_2359" \
                 "headless/test_large_move_no_display_2361" \
                 "headless/test_wave_relayout_waits_2362" \
                 "headless/test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363" \
                 "headless/test_replay_stays_in_the_window_its_lines_left_2380" \
                 "headless/test_load_notice_keeps_its_window_2400" \
                 "headless/test_form_value_in_log_2364" \
                 "headless/test_same_sheet_tab_gets_its_line_2365" \
                 "headless/test_tab_menu_reads_its_own_tab_2366" \
                 "headless/test_tab_menu_close_in_a_busy_window_2381" \
                 "headless/test_tab_menu_busy_window_rest_2449" \
                 "headless/test_image_put_down_gets_its_lines_2367" \
                 "headless/test_form_opened_again_2368" \
                 "headless/test_stimuli_save_named_file_2382" \
                 "headless/test_hierarchy_editor_reads_only_2383" \
                 "headless/test_no_reload_over_unsaved_edits_2398" \
                 "headless/test_form_own_answer_2369" \
                 "headless/test_keyboard_where_2370" \
                 "headless/test_failed_command_is_a_comment_as_a_whole_2371" \
                 "headless/test_what_four_forms_did_reaches_the_log_2372" \
                 "headless/test_left_form_and_thing_in_hand_2373" \
                 "headless/test_results_pick_ends_with_its_window_2319" \
                 "headless/test_held_drag_given_up_when_let_go_elsewhere_2318" \
                 "headless/test_window_to_look_at_writes_no_line_2374" \
                 "headless/test_toolbar_own_window_2375" \
                 "headless/test_client_switch_that_does_not_arrive_2376" \
                 "headless/test_simulate_callback_in_its_own_window_2377" \
                 "headless/test_create_instance_in_the_window_it_was_opened_from_2378" \
                 "headless/test_label_and_pin_forms_in_the_window_they_were_opened_from_2399" \
                 "headless/test_two_forms_in_one_window_2430" \
                 "headless/test_three_forms_the_rest_2448" \
                 "headless/test_way_up_after_the_sheet_above_was_rewritten_2452" \
                 "headless/test_port_message_runs_once_2387" \
                 "headless/test_own_symbols_through_the_registry_2384" \
                 "headless/test_double_esc_deselects_2388" \
                 "headless/test_stdin_tcp_log" \
                 "headless/test_overbar_2389" \
                 "headless/test_f3_command_options_2390" \
                 "headless/test_log_head_names_program_and_commit_2391" \
                 "headless/test_pin_with_no_name_2392" \
                 "headless/test_ase_window_timers_gone_2395" \
                 "headless/test_exit_stub_no_slant_2393" \
                 "headless/test_through_wire_stays_and_far_label_stays_2394" \
                 "headless/test_small_device_pick_and_pins_alone_2396" \
                 "headless/test_clicks_go_through_the_objects_2420" \
                 "headless/test_a_wire_answers_within_one_grid_step_2385" \
                 "headless/test_label_on_fed_pin_leaves_no_loose_end_2397" \
                 "headless/test_no_hook_left_after_a_drag_2386" \
                 "headless/test_width_mismatch_2401" \
                 "headless/test_name_used_twice_2402" \
                 "headless/test_check_and_save_unreadable_name_2403" \
                 "headless/test_label_parser_ends_2404" \
                 "headless/test_new_name_search_ends_2417" \
                 "headless/test_floating_bus_bits_2407" \
                 "headless/test_bus_tap_is_a_connector_2408" \
                 "headless/test_width_is_an_error_2409" \
                 "headless/test_noconn_key_2410" \
                 "headless/test_no_syntax_box_while_typing_2411" \
                 "headless/test_veriloga_view_netlist_2405" \
                 "headless/test_empty_block_said_2406" \
                 "headless/test_os_ahdl_library_2418" \
                 "headless/test_sky130_poly_res_text_2419" \
                 "headless/test_sky130_generic_res_text_2444" \
                 "headless/test_sky130_well_diode_rs_2450" \
                 "headless/test_sky130_diode_rs_2457" \
                 "headless/test_net_names_kept_2458" \
                 "headless/test_copy_keeps_its_devices_2423" \
                 "headless/test_netlist_filter_multiplier_2424" \
                 "headless/test_veriloga_versionless_sheet_2425" \
                 "headless/test_veriloga_empty_block_said_2431" \
                 "headless/test_two_cells_one_name_2433" \
                 "headless/test_hierarchy_row_names_the_netlist_2454" \
                 "headless/test_veriloga_compile_check_2443" \
                 "headless/test_wire_end_on_a_terminal_2427" \
                 "headless/test_drag_there_and_back_2428" \
                 "headless/test_label_on_a_slanted_wire_2434" \
                 "headless/test_sheet_pin_on_a_slanted_wire_2438" \
                 "headless/test_tap_on_a_slanted_wire_2439" \
                 "headless/test_label_dragged_along_its_wire_2440" \
                 "headless/test_label_ride_two_windows_2441" \
                 "headless/test_label_never_joins_two_nets_2436" \
                 "headless/test_trim_keeps_a_parallel_wire_2435" \
                 "headless/test_plot_needed_analysis_2446" \
                 "headless/test_veriloga_check_on_close_2447" \
                 "headless/test_netlist_warning_notice_2455" \
                 "headless/test_no_untitled_litter"]
## `headless/test_undo_move_keep_selection` IS IN BOTH LISTS (issue 2275; the check is of
## issue 0095: an undo after a move keeps the selection). It had been in no list and could
## not be: it printed no completion line this driver reads, and its edits of the untitled
## sheet left `untitled~.sch` in the startup folder. It carries the guard now (row S1 of
## test_no_untitled_litter) and one more case: the name of a pin in a symbol sheet, a text
## the editor makes anew at every restore from the disk, which only the fall-back of
## pop_undo_keep_selection() (the object at the same position in its list) selects again. Every row runs on both arms; no `skip:` line.
## `headless/test_rdw_window_1245` IS IN BOTH LISTS (issue 2275). The check of the Results
## Display Window's own rows (issue 1245) had been in no list since it was written, so three
## of its rows stood wrong unseen: K7 and K8 counted the check's own `xschem unselect_all`,
## which the session log tells the Command window (red with the log on, which is how the
## display lane runs), and HT5 pinned a rule that issue 1970 replaced (red on any display).
## It prints the completion line this driver reads. This arm runs the rows that need no
## window; the rows inside its `live_tk` branches run on the display arm only, and it prints
## no lowercase `skip:` line for them (its floor RWFLOOR fails a run that ran too few rows).
## Its tooltip rows (FZ11, FZ17, FZ18, HT9, HT12, HT15) work their places out from the
## screen and wait on the tip itself (issue 2275): they hold on a screen of
## 1366 by 768 as on the one this driver gives its cases.
## `headless/test_rdw_seam_1245` IS IN BOTH LISTS (issue 2217). The check of the simulator
## seam of the Results Display Window (issue 1245) had been in no list since it was written:
## its row G3b counted a kind of comparison over the whole of src/save.c, went red when
## another function of that file gained one, and stood red unseen. The row counts inside
## update_op() alone now, and the check prints the completion line this driver reads. It
## needs no window; every row runs on both arms and it prints no lowercase `skip:` line.
## `headless/test_arm_need_2239`, `headless/test_hi_descend` AND
## `headless/test_op_param_store_1245` ARE IN BOTH LISTS (issue 2239, the older reds of the
## tree's own checks). The first is new: a suite that needs a display, or the session log,
## and is started without it says so in a `skip:` line and ends, and this is its fence.
## The other two had been in no list: the second printed a sentence of its own that no
## launcher read, the third was red wherever the caller's shell exports PDK. Each prints
## the completion line this driver reads. The first prints one lowercase `skip:` line on
## this arm, for its rows that start a suite on a display.
## `headless/test_ase_run_writes_and_deletes_1968` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1968: Netlist > Recreate is refused during a run; a Run
## that is refused deletes nothing; a Run into a run directory that cannot be written is
## refused; a delete of a saved result that fails says so). This arm runs the rows that
## ask the core (the C rows, with a stand-in simulator); it prints one lowercase `skip:`
## line for the rows that read the session window and the Delete dialog (the W rows).
## `headless/test_wait_marks_same_window_1963` AND
## `headless/test_ase_stopped_run_and_exit_1964` ARE IN BOTH LISTS, registered in the
## change that creates them (issue 1963: a wait marks and unmarks the same window as
## busy; issue 1964: a single run stopped by hand reads stopped, and xschem ends the
## simulator of a running point when it ends). This arm runs what needs no window: the
## mark and its token (M); the stopped run's log and what the Command window is told
## (P); a second xschem ended during a point, started without a display (X).
## `headless/test_ase_campaign_says_why_1947` IS IN BOTH LISTS, registered in the change
## that creates it (issue 1947: while a campaign runs, Load State of its own session and a
## Waveform Viewer that is not open say why they do nothing, and the Campaign form's note
## carries the notice about missing device OP save cards). This arm runs what needs no
## window: the sentences, a script's calls during a point and between two points, another
## session's load. The rows that press the form and the windows' menus print one `skip:`
## line here and run on the display arm.
## `headless/test_window_opens_inside_screen_1955` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1955, an answer of the user of 2026-12-07: a window or
## form that would open off the screen is brought inside it). This arm runs the rule's
## arithmetic (`geom_inside_screen`) against a room the suite sets, and the user's own
## saved positions, read only; its rows about windows print one `skip:` line.
## `headless/test_ase_status_bar_says_it_1948` IS IN BOTH LISTS, registered in the change
## that creates it (issue 1948: a netlist into a run directory that cannot be written
## says what to do; Export for Optimizer asked during a run says so over the status bar;
## the session window comes to the front when it says a refusal; an entry of issue 1933
## that works puts back what the bar showed). This arm runs the rows that ask the core
## (the D rows: the sentences, what must still pass, nothing tried in advance); it prints
## one lowercase `skip:` line for the rows that read the status bar and the windows.
## `headless/test_ase_campaign_stop_entries_1965` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1965: Simulation > Stop stops the session's campaign and
## a point that is run again; the Campaign form's Stop is live during Re-run Point; the
## status follows the index, the sentence names the cure, Campaign Results stays in
## front). This arm runs the command of Simulation > Stop, the index file read from disk,
## what the Command window is told and core's sentence; the rows that press the entries
## and read the windows print one `skip:` line here and run on the display arm.
## `headless/test_ase_campaign_stop_and_front_1946` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1946: a point that Stop interrupts is stopped, not failed;
## the Campaign form stays above the windows its run raises; the main window's close asks
## while a campaign runs). This arm runs what needs no window: a script's stop, the index
## file read from disk, what the Command window is told, an index file written before. The
## rows that press the form, read the stacking and answer the box print one `skip:` line
## here and run on the display arm.
## `headless/test_ase_campaign_while_running_1939` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1939: while a campaign runs, Netlist and Run, Run and a
## second campaign are refused; the index file says `-` for a point that did not run; a
## reason many failed points share is said once with the count). This arm runs what needs
## no window: the sentences, a script's calls while a campaign is under way, the index
## file read from disk, what the Command window is told. The rows that press the session
## window's menu and the Campaign form print one `skip:` line here and run on the display arm.
## `headless/test_ase_netlist_in_block_unsaved_1935` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1935, the user's ruling of the afternoon of 2026-12-06: a
## netlist asked from ASE-L from inside a block is of the sheet above as the user sees it,
## and that sheet comes back as the user left it). This arm runs what needs no window: the
## netlist text, the sheet and the autosave file on disk after the user's way back up, the
## user's next Delete, Undo, Save and edit; two levels; a sheet in between; a window that was
## read-only; browse mode off; the refusal with the autosave off; an autosave file of another
## session. The title legs and the two rows with a second window print `skip:` lines here.
## `headless/test_walk_keeps_unsaved_edit_1936` IS IN BOTH LISTS, registered in the change
## that creates it (issue 1936, the same ruling: a walk into the blocks and back leaves an
## unsaved edit on the sheet, and refuses the sheet when no autosave file holds it). This arm
## runs the doors that need no window (the walk behind the OP saving, its .save file, the two
## PDK walks): the sheet, the autosave file and the blocks entered after each, the user's
## next Undo, Save and edit; the three refusals; an error raised inside a block. The title
## legs and the hierarchy list (traversal builds a window) print `skip:` lines here.
## `headless/test_run_says_stale_netlist_1969` and
## `headless/test_notice_in_log_and_status_field_1970` ARE IN BOTH LISTS, registered in
## the change that creates them (issues 1969 and 1970, the user's answers of the evening
## of 7 December 2026: `Run` says when the netlist is older than a saved sheet and names a
## block edited in another tab; a notice over the status bar is said in the Simulation
## Log too; a sentence of the schematic window's OP Analyzer entry is said in its status
## line too). This arm runs what needs no window (the sentences `Run` says about a saved
## sheet, the Command window's count and the hold of the status line); the rows on a
## second tab, the session window and the Simulation Log print `skip:`.
## `headless/test_edited_sheets_say_it_1950` IS IN BOTH LISTS, registered in the change
## that creates it (issue 1950, the user's answers of 7 December 2026: a netlist names a
## block edited in another tab, `Run` inside an edited block says so, File > Save on a
## read-only sheet names Edit > Make Editable). This arm runs what needs no window: the
## sentence of `xschem save`, its cure, Save as, and the sentence `Run` says; the rows on a
## second tab, the doors of the window and the session window's status bar print `skip:`.
## `headless/test_ase_netlist_refused_in_edited_block_1937` IS IN BOTH LISTS, registered in
## the change that creates it (issue 1937, the user's ruling of the late evening of
## 2026-12-06: a netlist asked from ASE-L from inside a block that holds unsaved edits, or
## below such a block, is refused before anything moves, naming the sheet and File > Save).
## This arm runs what needs no window: the sentence, the sheet, the autosave files and the
## netlist file on disk after each refusal, the user's Undo, each cure followed to a netlist
## that holds the edit, an edit on the bench itself (not refused), Find in design's netlist,
## a symbol with unsaved edits, the one wording of the sentences. The title leg and the two
## rows on where the sentence is shown print `skip:` lines here.
## `headless/test_descend_refused_without_autosave_1951` AND `headless/test_autosave_write_checked_1952`
## ARE IN BOTH LISTS, registered in the change that creates them (issues 1951 and 1952: the
## user's own way down from a sheet with unsaved edits leaves it only when the sheet's
## autosave file holds it, and says why when it does not). This arm reads the sheet, the
## modified mark, the undo list, the files beside the cell and the sentence; the rows on the
## Command window, the title and "no window was put up" print `skip:` lines here.
## `headless/test_in_hand_not_written_at_the_way_down_1956`, `headless/test_ase_way_home_is_asked_1957`
## AND `headless/test_autosave_written_beside_and_renamed_1958` ARE IN BOTH LISTS, registered in
## the change that creates them (issues 1956 to 1958: the way down does not write what is in
## hand and the raw line is not said under the refusal's sentence; ASE-L's own way home is
## asked; the autosave file is written beside the old one and renamed). They share
## `headless/way_down_fixture_1956.tcl` (a fixture, not a suite). The rows read the sheet, the
## modified mark and the files beside the cell from disk; the click that puts a symbol down
## prints a `skip:` line without a display.
## `headless/test_ase_op_cards_on_edited_bench_1938` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1938, the same ruling: measured again, the refusal of issue
## 0632 is lifted and a netlist of a bench with unsaved edits has its device OP save cards).
## Every row needs no window: the cards kept for the netlist's text against the saved
## bench's, the autosave files on the disk (an old one of another session beside both blocks
## is neither read nor written), the sheet, Undo, the next edit, from inside a block and two
## levels down, the autosave off, the OP annotation switch. The same rows run on both arms.
## Second pass: the device set changed and not saved, and the autosave write made to fail
## between two edits, each at Recreate, at Netlist and Run and at the walk of Create device
## OP .save file; the trip from an edited block whose autosave file cannot be written.
## `headless/test_ase_run_campaign_checks_1932` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1932: `Run Campaign` gets the checks of a ticked
## campaign whatever the box says, and an open Campaign Results window follows the
## run). This arm runs the scripted road, which needs no window: the campaign as the
## runner judges it, a run and a re-run of one point refused on a bench with no run
## directory, the notes a run says. The rows that click the Campaign form and read
## the Campaign Results window print one `skip:` line here and run on the display arm.
## `headless/test_ase_recreate_own_window_1933` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1933: Simulation > Netlist > Recreate reaches the
## session's own design window). This arm runs what a script sees of the door: the
## path it answers and the sentence of a design that cannot be found. The card's
## state needs a second window: those rows print one `skip:` line here and run on
## the display arm.
## `headless/test_ase_wheel_over_dropdown_1934` IS IN `dcases` ALONE, registered in
## the change that creates it (issue 1934: the wheel over a drop-down of an ASE-L
## window never changes its value). Every row turns the wheel over a widget on a
## display; with none it prints one `skip:` line and checks nothing, so an `hcases`
## entry would measure nothing.
## `headless/test_op_values_stay_on_way_up_1953` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1953: the OP values stay switched on at the way back up
## to a top sheet with unsaved edits). Every row but the second window's needs no window:
## the switch and the value drawn (read from an SVG print of the sheet) after the user's
## trip down and up, after `xschem load_backup` and after the walks into the blocks, the
## edit and the autosave file read from the disk, another design and the sheet's own
## autosave file opened by hand still switching the values off.
## `headless/test_already_open_question_1954` IS IN BOTH LISTS, registered in the change
## that creates it (issue 1954: the `already open` question sees a sheet a window went
## down from, at the doors a hand uses; the older case is as it was). This arm runs where
## a sheet is held (`xschem check_loaded -above`) and the mark a door puts on its request;
## every row on a box needs a second window and prints a `skip:` line here.
## `headless/test_block_beside_bench_question_1961` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1961: the same box at the doors that open a block beside
## its bench). This arm holds that script text is not asked and that nothing is asked
## without a display; every row on a box prints a `skip:` line here.
## `headless/test_op_values_marked_after_edit_1962` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1962: the OP values of the run before an edit are
## marked). Without a window the rows ask the drawer's own question (`xschem get
## op_values_old`) and read the line in the SVG and PostScript prints; the rows on
## gestures given up and on the window's pixels print a `skip:` line here.
## `headless/test_op_save_walk_keeps_mode_1926` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1926, the user's ruling of 2026-12-06: the walk behind
## the OP saving puts back the mode and the title it found). This arm runs what needs
## no window: with browse mode on (`descend_readonly`, as src/cadence_style_rc sets it)
## the window is as editable after op_annot::save_cards as before it, on every way out
## of the walk; a window that was read-only stays read-only; a sheet with unsaved edits
## keeps them, flagged, and its autosave file (issue 1936);
## ASE-L's Netlist > Recreate; the walks of the two PDK workareas; and the user's next
## Delete after each. The title legs and the hierarchy list print `skip:` lines here.
## `headless/test_move_landing_guard` IS IN `hcases` ONLY, registered in the change that creates it: a
## landing (issue 1819) is excused only when the move joined nothing but what the user's own move joined,
## so a router's leg over a pin of another net beside a landing is refused again. It sends no events and
## maps no window. Epilogue checked against `banner_complete` on real captured output.
## `headless/test_label_ride_net_1831` IS IN `hcases` ONLY, registered in the change that creates it (issues
## 1831, 1827): a label rides only to copper of its own net, and a turned wire takes its labels along. It
## sends no events and maps no window. Epilogue checked against `banner_complete` on real captured output.
## `headless/test_move_rail_tail_1825` IS IN BOTH LISTS, registered in the change that creates it (issue
## 1825): a wire dragged whole keeps its free ends and the labels on them, and what the drag itself left
## over still goes. Band G (a real drag with pointer events) prints one LOWERCASE `skip:` line here: it
## needs a window. Epilogue checked against `banner_complete` on real captured output of both arms.
## `headless/test_move_landing_1822_1824` IS IN BOTH LISTS, registered in the change that creates it
## (issues 1822, 1823, 1824): tied pins that land on their device's other net, a dragged wire that stays
## where it lands, a pin landed on an unnamed rail. Band G (a real drag with pointer events) prints one
## LOWERCASE `skip:` line here: it needs a window. Epilogue checked against `banner_complete` on real
## captured output of both arms.
## `headless/test_move_floating_pin_1819` IS IN BOTH LISTS, registered in the change that creates it
## (issue 1819): a move that lands a floating pin on the net its device's other pin is on is accepted,
## and one where only a leg the router lays makes the contact is still refused. Band G (a real drag with
## pointer events) prints one LOWERCASE `skip:` line here: it needs a window. Epilogue checked against
## `banner_complete` on real captured output of both arms.
## `headless/test_fluid_capture_1817` IS IN BOTH LISTS, registered in the change that creates it (issue
## 1817): with the FLUID trace on a refused move, or a held wire, leaves a test case; what it holds, that
## nothing else changes, and its replay in a fresh process for every kind of move, with symbols changed
## after the capture and with hostile names. Band G (the pointer, the keys, the CIW lines) prints one
## LOWERCASE `skip:` line here: it needs a window. Epilogue checked against `banner_complete` on real
## captured output of both arms.
## `headless/test_opa_engine` IS IN THIS LIST ALONE: the OP Analyzer's engine and its
## resident ngspice (doc/claude/specs/op_analyzer.md), with no window. Its rows from V
## on need a real ngspice, `stdbuf` and `mkfifo`, and from E on the sky130 models too;
## without them each of those rows prints a lower-case `skip:` line, which adds to
## `skips=`. The window is `headless/test_opa_window` in `dcases`.
## `headless/test_wire_drag_junction_1740` IS IN BOTH LISTS, registered in the change that
## creates it (issue 1740: the junctions at the two ends of a wire the user drags are placed
## by their shape, so a bar under a T stays where it is whatever the drag distance). This arm
## drives the scripted release (`xschem move_objects dx dy stretch kissing`) on wire sets
## built in memory and compares the whole wire set. The band that drags with pointer events
## prints one LOWERCASE `skip:` line.
## `headless/test_libmgr_raise_1738` IS IN BOTH LISTS, registered in the change that
## creates it (issue 1738: Ctrl-Alt-S brings the Library Manager forward also when there
## is nothing to locate). This arm has no window to look at: it runs the key's command on
## the untitled schematic of a fresh session and holds that it ends without an error.
## Each band that needs the window prints one LOWERCASE `skip:` line.
## `headless/test_ase_pane_dividers_1737` IS IN BOTH LISTS, registered in the change that
## creates it (issue 1737: the dividers between the ASE-L window's three panes can be
## dragged). This arm runs the arithmetic of a split, which needs no window: a divider's
## place as a fraction of the room and back, the bounds, and what is refused. Each band
## that needs the window prints one LOWERCASE `skip:` line, the spelling summarize_all
## counts.
## `headless/test_wave_expr_reattach_1734` IS IN BOTH LISTS, registered in the change
## that creates it (issue 1734: an expression trace and a Calculator wave keep drawing
## when the viewer's results are loaded again). This arm runs what needs no window, on
## the committed results file a real ngspice wrote: ase::attach_dbs keeping a table the
## Calculator's own producer made, leaving the result it read current and answering its
## slot; the two sentences for a trace that cannot be evaluated; and the spec's rows
## being rows of the file. The bands that need a viewer window and press real keys print
## one LOWERCASE `skip:` line each, the spelling summarize_all counts.
## `headless/test_ase_find_var_1909` IS IN BOTH LISTS, registered in the commit
## that creates it (issue 1909: Find in design and Find next of the ASE-L Design
## Variables pane). This arm runs what needs no window: the whole-word rule, what
## makes one instance a use, what `xschem hier_instances` lists and where it
## descends, a row for each word of "the window is as it was" on both undo
## engines, the uses of the fixture in Find's order, the reading of a netlist's
## text, `xschem window_selection`, and a vector instance on the way. The bands
## that need the ASE-L window and a design window print one LOWERCASE `skip:`
## line each, the spelling summarize_all counts.
## `headless/test_walk_keeps_file_time_1913` AND `headless/test_mem_undo_header_1914`
## ARE IN BOTH LISTS, registered in the commit that creates them (issues 1913 and
## 1914, both found through issue 1909's walk). The first: after `xschem
## list_hierarchy` and after a netlist of each of the five formats the editor
## still knows when it read the file, so a save over a file another writer
## changed asks before it overwrites. The second: the memory undo engine keeps
## the sheet's header text (its licence lines) through an undo, a redo and a
## hierarchy walk, and the save that follows writes it. Neither needs a window;
## both run on both undo engines and print no `skip:` line.
## `headless/test_walks_leave_window_1916` IS IN BOTH LISTS, registered in the
## commit that creates it (issue 1916: a hierarchy walk and Netlist and Run leave
## the design window as they found it). This arm runs what needs no window: the
## selection, the zoom and origin, the sheet's directory and the boxes of the
## instances after `xschem list_hierarchy` on both undo engines and after a
## hierarchical print; the round trip of `ase::with_design_current` from one and
## from two levels down, with an unsaved edit and with a script that raises;
## `xschem hier_instances` refusing a selection box under way and listing a sheet
## reached under two spellings once; and what a netlist that cannot open its file
## keeps, read from two child processes' allocation logs. The rows about the
## buttons, the pixels, a print given up at its file dialog and the two ASE-L
## doors print one LOWERCASE `skip:` line each, the spelling summarize_all counts.
## `headless/test_wave_zoom_steps_1917` IS IN BOTH LISTS, registered in the commit
## that creates it (issue 1917: in the Waveform Viewer a right-button box let go
## with Shift or Alt down zooms to the box as drawn, one Y zoom step writes one
## strip's Y and nothing else, and a zoom step of the wheel or the zoom keys is a
## step of the viewer's undo and a line of the action log, a burst being one
## step). This arm runs the door `wviewer::zoom_step` with its callees replaced
## by recorders: the point, the burst and what ends it, the step that changed
## nothing, the log line; and it reads the real clock of a burst once. The rows
## that drive the real viewer print one LOWERCASE `skip:` line here and run on
## the display arm.
## `headless/test_ase_campaign_tick_needs_axis_1928` IS IN BOTH LISTS, registered in
## the change that creates it (issue 1928: the box that switches an ASE-L campaign
## on needs an axis). This arm runs what needs no window: the state the form's OK
## door stores when a script sets the tick with no axis, what every reader answers
## for a bench stored as on with no axes, and a campaign with an axis as before.
## The rows that click the form print one `skip:` line here and run on the display
## arm.
## `headless/test_ase_form_buttons_in_view_1925` IS IN `dcases` ALONE, registered in
## the change that creates it (issue 1925: Options…, OK and Cancel of an ASE-L form
## stay in view whatever rows the user's clicks bring). Every row reads a dialog
## on a display: where its button row lies, what stands at the centre of OK, a
## scrollbar. With no display it prints one `skip:` line and checks nothing, so
## an `hcases` entry would measure nothing.
## `headless/test_netlist_holds_window_1924` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1924: a netlist, a hierarchy list, a hierarchical
## print and hier_instances hold the window they were asked in). This arm runs
## what needs no window: the count of the window while the netlister runs, read
## by the Tcl hook the driver calls, and afterwards, for every format and option,
## a call made with the count already up, a netlist directory that cannot be
## made, the list, the print and hier_instances. The rows with two windows print
## `skip:` lines here and run on the display arm.
## `headless/test_netlist_keeps_selection_1923` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1923, the user's ruling on Open 1 of issue 1916:
## "A netlist keeps the selection everywhere"). This arm runs what needs no
## window: the selection before and after `xschem netlist` in the five formats,
## hierarchical, current level and `-internal`, on both undo engines, with the
## bytes of the netlist; the user's next select, move, Delete and Undo; a
## selection of parts (ends, sides, points of a polygon); a netlist that fails;
## a move under way; ASE-L's round trip and Find's hold; and, since the close
## pass, Netlist > Recreate pressed at the design's own level with the capture
## of the OP save cards behind it, a menu command that waits for its click, the
## guards of the parking (one call in a process of its own), a netlister that
## ends in another context, Shift-N by its key, and Netlist and Run to the end
## of its run. The pictures, the draws, the door from a lower sheet and Find
## in design print LOWERCASE `skip:` lines here and run on the display arm.
## `headless/test_wave_fit_zoom_undo_1922` IS IN BOTH LISTS, registered in the
## commit that creates it (issue 1922, two rulings on issue 1917: after View >
## Fit the axes are automatic, and every zoom of the viewer is a step of its undo
## and a line of the action log: the right-button box, the drags over the axis
## numbers and Fit beside the wheel and the zoom keys; the pans are not). This
## arm runs the pure procs (`wviewer::zoom_moved`, `wviewer::zoom_wins_ok`) and
## `wviewer::zoom_note` with its callees replaced by recorders: the point and
## what it holds, the line, a gesture that moved nothing, what waits to be
## redone, a burst ended. The rows that drive the real viewer print one
## LOWERCASE `skip:` line here and run on the display arm.
## `headless/test_ase_number_reader_decimal_1931` IS IN BOTH LISTS, registered
## in the change that creates it (issue 1931, the user's answer of 2026-12-06:
## ASE-L's reader of a number takes the digits as decimal whatever zeros lead
## them, and refuses a value that is not finite). Nothing in it needs a
## display; its row NS2 runs the simulator on PATH on a five-line deck and
## prints one LOWERCASE `skip:` line where there is none.
## `headless/test_wave_axis_undo_and_follow_1971` IS IN BOTH LISTS, registered
## in the change that creates it (issue 1971, five answers of the user of the
## evening of 2026-12-07: Linear/Log of the axis menu is an undo step, a press
## of `u` that shows nothing says so in the status line, a strip drops its
## unit for a trace of another unit, only a typed Y range comes back with a
## run's step, a strip the run does not fill takes the axis in view). This arm
## runs the rules on the model; the display arm drives the real viewer, its
## axis menu, a drag, a paste and the keys `u` and `U`.
## `headless/test_wave_empty_strip_and_undo_1945` IS IN BOTH LISTS, registered
## in the change that creates it (issue 1945, three answers of the user of the
## morning of 2026-12-07: a trace that lands on an empty strip nobody set
## anything on gives it its axis kind, a strip that is emptied drops its Y
## unit, and two older defects of `u` in the viewer). This arm runs the moves
## and the delete on the model (`wviewer::move_trace_in_graphs`,
## `wviewer::move_traces_in_graphs`, `wviewer::land_born`,
## `wviewer::strip_emptied`, `wviewer::delete_in_graphs`) and the comparison a
## step of a run's own plot is judged by (`wviewer::same_plot`); it prints one
## lowercase `skip:` line for the rows that drive the real viewer.
## `headless/test_wave_split_keeps_axis_kind_1942` IS IN BOTH LISTS, registered
## in the change that creates it (issue 1942, two answers of the user of the
## late evening of 2026-12-06: a strip split from another takes its axis kind,
## and a field of Graph > Axes... holds eight figures). This arm runs the text
## of a field against the stored number behind it (`wviewer::field_num`,
## `wviewer::field_pair`, `wviewer::axes_shown`, `wviewer::axes_raw`), a move of
## a trace to a strip the command made and to an empty strip that existed, a
## split on the model (`wviewer::move_trace_in_graphs`,
## `wviewer::split_graph_in_graphs`) and the mark of the rule
## (`wviewer::born_rule`); it prints one lowercase `skip:` line for the rows
## that drive the real viewer.
## `headless/test_ase_number_readers_1941` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1941, the user's answers of the late evening of
## 2026-12-06: the numbers of a Monte Carlo distribution and the co-simulation
## supply are decimal, as the forms' are; the Tran form refuses a negative stop
## time). This arm runs the draw, the supply, the forms' gate, the run's gate
## and the two doors behind it (a refused row stops the run before a deck is
## written), and the committed states; its rows CS6 and TR9 run the simulator on PATH on
## decks of a few lines and print LOWERCASE `skip:` lines where there is none.
## The rows that read a window (TF: the Choose Analyses dialog, the session
## window at the run's doors, the Samples field of the Campaign Axis form)
## print one `skip:` line here and run on the display arm.
## `headless/test_ase_cosim_sentence_and_tran_wrap_1949` IS IN BOTH LISTS,
## registered in the change that creates it (issue 1949, two answers of the user
## of 2026-12-07: the sentence for a co-simulation supply that was passed over
## also stands in the ASE-L window, over the status bar; the status line of
## Choose Analyses wraps and the form keeps its width). This arm runs what the
## session window asks of core (SC: ase::cosim_supply_why); the rows that read
## the session window (SW), the Choose Analyses dialog (TW) and, since the
## repair pass, the Results Select and Results Delete dialogs and the browser
## of Save State (RS, RD, SB: their status lines wrap too) print one `skip:`
## line here and run on the display arm. No simulator is started.
## `headless/test_wave_axes_dialog_1927` also holds the rows of issue 1930 (LG
## on both arms, LX and SX on the display arm): a logarithmic axis takes and
## shows the values, and with Shared X Axis on an X typed for any strip moves
## the strips that share it.
## `headless/test_wave_axes_dialog_1927` IS IN BOTH LISTS, registered in the
## change that creates it (issue 1927, two answers of the user of 2026-12-06:
## Graph > Axes... of the Waveform Viewer takes a number with an engineering
## suffix, read as the forms of ASE-L read it, and its OK is an undo step of its
## own that leaves an axis whose fields were not touched as it is). This arm
## runs the reader against ASE-L's own over one list of spellings
## (`wviewer::num_read`, `ase::si_parse`), what a change comes to
## (`wviewer::axes_judge`, `wviewer::axes_one_end`), and the typed command
## `wviewer::axes_apply` with its callees replaced by recorders: the point, what
## the rebuild is handed, the line. The rows that drive the real dialog print
## one LOWERCASE `skip:` line here and run on the display arm.
## `headless/test_own_hilight_stays_1918` IS IN BOTH LISTS, registered in the
## commit that creates it (issue 1918: a device, a net label or a pin that the
## user highlighted by itself keeps its colour when a net is cleared and when the
## sheet is read back, on both undo engines; the memory undo engine frees the
## property strings of its slots, and the oldest undo step after a hierarchy walk
## is the user's sheet). It reads the SVG export of the sheet and the editor's own
## "select what is highlighted", and child processes for what the engine holds at
## exit and for a history that is full. The band about a tab opened by a descend
## prints one LOWERCASE `skip:` line here and runs on the display arm.
## `headless/test_wave_wheel_axis_1910` IS IN BOTH LISTS, registered in the commit
## that creates it (issue 1910: in the Waveform Viewer Ctrl-Shift-wheel zooms X
## alone and Alt-Shift-wheel zooms Y alone, with the pointer anywhere in a
## strip). This arm runs what needs no window: which callee each chord of
## `wviewer::wheel` reaches, with which strip and which axis; the sequences in the
## text of `wviewer::strip_bindings`, in both spellings of the wheel; the three
## older chords as controls; and that the strip generator writes no digital
## token. The rows that send wheel events to the real viewer print one
## LOWERCASE `skip:` line here and run on the display arm.
## `headless/test_sod_rect_toggle_1907` IS IN BOTH LISTS, registered in the commit
## that creates it (issues 1907 and 1908: a rectangle in a pick mode takes back
## the nets that are picked already, and a Direct Plot that ends with nothing to
## plot leaves the Waveform Viewer as it was). This arm runs what needs no window:
## the sentences, the rule for each net of a rectangle in Direct Plot and in the
## two outputs flavours with the colours read from the engine's highlight table,
## a rectangle on a lower sheet, the mode's end with nothing picked or with its
## session gone, and the highlight table after an unhighlight (issue 1911). The
## session is a real one on a state file and a results file the suite writes, so
## no simulator is needed; the mode's records are made by hand, there being no
## canvas to seize. The rows that need real pointer events or the viewer's window
## print one lower-case `skip:` line each.
## `headless/test_ase_plot_difference_1727` IS IN BOTH LISTS, registered in the
## commit that creates it (issue 1727: the Cadence profile's Alt-Shift-D plots the
## difference of two nets picked on the schematic, first minus second since
## issue 1846). This arm
## runs what needs no window, on sheets and an ASCII results file the suite writes
## itself, so no simulator is needed: which analysis is read, as a table over every
## combination of transient, AC and DC sweep present or absent and every word; the
## text that is plotted, its translation by the Calculator and the engine's numbers
## for it, the AC text's among them; the names an analysis of the file holds; what a
## click is on the loaded sheet, each refusal included, and after a descend; every
## sentence; the command's own refusals; and src/cadence_style_rc read as text. The
## bands that press the real chord and click the real canvas cannot run here, and
## the suite says so with one LOWERCASE `skip:` line for each of them -- the spelling
## summarize_all counts, so each is named in this arm's block of the verdict and
## this entry shows in `skips=` on every machine.
## `headless/test_cmdmode_0201` IS IN BOTH LISTS. It is the contract test of
## src/cmdmode.tcl (issue 0201): a command mode registers how it is put down and
## picked back up, and what it holds on a canvas, so that a window made while the
## mode is up gets what the canvas held underneath the mode and not the mode's own
## scripts. This arm runs the legs that need no window, over stub modes the suite
## registers itself: `cmdmode::register` with and without the callback that says
## what a mode holds, `cmdmode::pristine` stepping down through one mode and
## through stacked ones, a callback that raises or answers a malformed list, a ring
## of predecessors, suspend and resume, and that every proc of the namespace
## answers with no Tk -- which only this arm can show. The leg that copies bindings
## between real canvases needs a display; here the suite says so in one line that
## begins with an upper-case word, which summarize_all does not count, so this
## entry adds nothing to `skips=`.
## `headless/test_pin_marker_1724` IS IN BOTH LISTS, registered in the commit that
## creates it (issue 1724, the marker: a pin whose terminal current a Select On Design
## click took carries an upright ellipse, kept by `xschem pin_marker`). This arm runs
## the engine and its caller with no window: the command and its list, `xschem
## unhilight_all`, the list across a descend, an undo and a moved, rotated, flipped or
## deleted instance, a second context, the saved file, the modified flag and the undo
## stack, the doors that put another document in the context, the text rows over the C
## sources and the key bindings, and band G, which goes through ASE-L's real
## `ase::ui::select_on_design` and `ase::ui::sod_click` on a session that has no
## window -- which picks mark and which do not, each flavour's layer and tag, the
## mode's end, Direct Plot's markers and the colours the viewer is handed. Band P
## reads the window, so it cannot run here, and the suite says so with a LOWERCASE
## `skip:` line -- the spelling summarize_all counts. That is deliberate: the band is
## named in this arm's block of the verdict, and this entry shows in `skips=` on
## every machine. Both arms' epilogues were captured with these loops' own command
## lines (run from tests/, the script named relative to it; the display arm on a
## private Xvfb) and scored with `summarize_all` lifted from this file and
## `banner_complete` SOURCED from tests/banner_rule.tcl before the entries went in.
## `headless/test_pin_at_1724` AND `headless/test_ase_probe_deck_1724` ARE IN `hcases`
## ALONE, AND `headless/test_ase_terminal_pick_1724` IS IN BOTH LISTS, registered in
## the commit that creates them (issue 1724: in ASE-L's Select On Design, a click on an
## instance pin queues that terminal's current). Every row of the three runs under
## --nogui:
##   test_pin_at_1724             `xschem pin_at`, the read-only door over the pin
##                                pick's own hit rule, and the `:` lookup rung of the
##                                results database with its Tcl mirror.
##   test_ase_terminal_pick_1724  the pick: which click is on a device pin, what the
##                                simulator calls the current into that pin, the
##                                refusals and the notices. It runs no simulator.
##   test_ase_probe_deck_1724     the deck: a terminal row becomes a `.probe` card and
##                                never a `.save` card, and what the run says about
##                                each card afterwards. It also holds EVERY
##                                real-simulator row of the feature -- band PN, and
##                                band PE, which goes from a click on a sheet to the
##                                vector in the results -- so on a machine where no
##                                ngspice answers `$?probe_version` = 1 the three
##                                suites together print ONE lowercase `skip:` line,
##                                which summarize_all counts, and `skips=` is one
##                                higher there.
## The first and the last run the same rows on the display arm, so a `dcases` entry
## for them would measure nothing more. The pick suite runs the same rows there too,
## and is in `dcases` all the same (see the note there), because that arm is where a
## row of it can stop the run. Each epilogue was captured in exactly this loop's
## shape -- with such an ngspice in reach and without one -- and scored with
## `summarize_all` lifted from this file and `banner_complete` SOURCED from
## tests/banner_rule.tcl.
## `headless/test_copy_retarget` IS IN `hcases` ALONE, registered in the commit that
## creates it (doc/claude/specs/copy_hierarchical.md): the Library Manager's copy of a
## set of cells whose copies point at each other. Everything it fences is files and
## plain data -- which lines of a schematic are instances, the hierarchy below a cell,
## the names the form proposes, copy / use / keep, the refused plans, the copy itself
## byte for byte, the ASE-L states of the copy, the three reference scopes, rollback,
## and the Library Manager's copy / rename commands -- so it runs whole with no
## display. The widgets are `headless/test_copy_form`, in `dcases` alone.
## `headless/test_startup_quiz` IS IN BOTH LISTS, registered in the commit that creates
## it (doc/claude/specs/startup_quiz.md, the tip of the day asked as a quiz). This arm
## runs the decision layer -- the launch gates, the bank's validation, the choice of the
## next question, the saved switch -- and band A, which evaluates the `proof` of EVERY
## question in src/startup_quiz_bank.tcl against this tree, so a renamed menu entry, a
## moved key or a planned feature that has since been built reddens the question that
## talks about it. The dialog (band D) and the real launches on a display (band L) need
## Tk and self-skip here with an UPPERCASE `SKIPPED:`, which summarize_all does not
## count. Both arms' epilogues were captured in exactly these loops' shapes and scored
## with `banner_complete` SOURCED from tests/banner_rule.tcl before the entries went in.
## `headless/test_selection_look_plumbing` IS IN `hcases` ALONE, registered in the
## commit that creates it (doc/claude/selection_look_batch/, the selection looks):
## how `selection_style`, `selection_text_style`, `selection_text_own_px` and
## `selection_halo_width` reach the context through sel_style_sync() (src/xinit.c),
## read back through `xschem get selection_look`, plus an rc file's value winning over
## the default (a child xschem with --rcfile). Every row runs under --nogui, so a
## `dcases` entry would measure nothing more; the pixels and the menu are
## `headless/test_selection_look_pixels`, in `dcases`. Its epilogue was captured in
## exactly this loop's shape and scored with `banner_complete` SOURCED from
## tests/banner_rule.tcl before this entry went in.
## `headless/test_undo_dir_fail_1725` IS IN BOTH LISTS, registered in the change that
## creates it (issues 1725 and 1706: a window whose undo directory could not be created
## keeps its undo in memory instead of crashing xschem when it is closed, and the names of
## temporary directories no longer collide between processes started together). Every door
## runs in a process of its own, started by the suite with --nogui on this arm, each with
## its own temporary directory inside the suite's scratch. The row about the Options
## menu's box needs the per-window Tcl variables of a display and prints one LOWERCASE
## `skip:` line here.
## `headless/test_drag_abort_backup_1716` IS IN BOTH LISTS, registered in the commit
## that creates it (doc/claude/drag_perf_batch/, stage D): issue 1716 (an aborted or
## refused fluid drag must leave the modified flag and the cellName~ backup exactly as
## before the gesture) and issue 1715 (go_back adopts only a ~ this session wrote).
## Bands F/A/R/G run here, through the `xschem move_objects start|step|abort|end` seam
## and `xschem descend`/`go_back`; band E needs real Tk events and self-skips with an
## UPPERCASE `SKIP:`, which summarize_all does not count. Both arms' epilogues were
## captured in exactly these loops' shapes and scored with `summarize_all` lifted from
## this file and `banner_complete` SOURCED from tests/banner_rule.tcl before the entries
## went in.
## `headless/test_drag_tclvar_reads` IS IN `hcases` ALONE, registered in the commit
## that creates it (doc/claude/drag_perf_batch/, the drag frame-time fix): a live-commit
## drag step must not re-read a Tcl variable per pin or per wire, and the C-side cache
## of ::cadsnap (tclgetcadsnap(), src/scheduler.c) must never hand back a stale value.
## Every row runs under --nogui (it drives the `xschem move_objects` seam and reads
## `xschem globals`), so a `dcases` entry would measure nothing more. Its epilogue was
## captured in exactly this loop's shape and scored with `banner_complete` SOURCED from
## tests/banner_rule.tcl before this entry went in.
## `headless/test_ase_dc_param_sweep` IS IN BOTH LISTS, registered in the commit
## that creates it: ASE-L's DC analysis sweeping a DESIGN VARIABLE (a row with
## `swkind variable`), which the ngspice adapter writes as a loop of reloads and
## one `DC transfer characteristic` plot. The counted arm runs the sweep kind,
## the plan and its refusals, the commit door's and the gate's one reader, the
## deck text, the collected vectors, the output advice, and band X: a real
## ngspice run (ASE_DCVAR_NGSPICE, else the fork under XSCHEM_TEST_REAL_HOME;
## each X row prints `skip:` without one). Band G, the DC form itself, is the
## display arm's and prints ONE `skip:` line here. Both arms' epilogues were
## scored with `banner_complete` SOURCED from tests/banner_rule.tcl before this
## entry went in.
## `headless/test_wave_subwindows` IS IN BOTH LISTS (waveform viewer subwindows
## stage 1, doc/claude/specs/waveform_viewer_subwindows.md), registered in the
## commit that creates it. Both arms were captured exactly as the two loops below
## capture them and scored with `banner_complete` SOURCED from
## tests/banner_rule.tcl (1 on each, `regression_case_failed` 0 on each), and
## `summarize_all`, lifted whole out of this file, gave cases +2, blocks +2,
## counted_failures +0, skips +0, `wc -l` +6 -- its only self-skip announcement is
## UPPERCASE `SKIPPED:`. WHY BOTH: the counted arm runs the PURE subwindow model
## rows (grid, cells, normalise, frame masks, add/close, the reuse rules) and the
## no-window guards; the display arm adds every SWG* row (the grid on a real
## canvas, click-to-target, the frame moved in place, the keys, plot/paste/undo/
## tabs scoped to the target subwindow).
## `headless/test_wave_tabs` IS IN BOTH LISTS (waveform viewer subwindows stage 0,
## doc/claude/specs/waveform_viewer_subwindows.md). It was in NEITHER until then,
## and could not have been: it printed only `RESULT:`, so `banner_complete` answered
## 0 on both arms and a registration would have been a standing red (issue 1615's
## shape); it now prints `OVERALL: ok (N checks)` above its `RESULT:` line. Both
## arms were captured exactly as the two loops below capture them and scored with
## `banner_complete` SOURCED from tests/banner_rule.tcl (1 on each,
## `regression_case_failed` 0 on each), and `summarize_all`, lifted whole out of
## this file, gave cases +2, blocks +2, counted_failures +0, skips +0, `wc -l` +6:
## its self-skip announcements are UPPERCASE `SKIPPED:`. WHY BOTH: the counted arm
## runs the PURE tab-model rows and the no-window guards; the display arm adds
## every TG* row (real chords, the tab bar, per-tab content surviving a switch).
## `headless/test_wave_add_graph_undo` IS IN BOTH LISTS, and both halves were
## MEASURED rather than reasoned: each arm was captured exactly as the two loops
## below capture it (`env -u DISPLAY ... --nogui --pipe -q` and
## `devdisplay.sh exec ... --pipe -q --logdir ...`) and scored with
## `banner_complete` SOURCED from tests/banner_rule.tcl, which answered 1 on each
## with `regression_case_failed` 0 on each -- so neither entry is a standing red.
## THE REGISTRATION DELTA WAS DERIVED, not predicted: `summarize_all` was lifted
## whole out of this file's own text (every proc it defines, discovered rather
## than hand-listed) and run over both real captures, giving cases +2, blocks +2,
## counted_failures +0, skips +0 and `wc -l` +6. Zero LOWERCASE `skip:` lines on
## either arm, which is why a both-lists registration costs no skip here -- the
## counted arm's own self-skip announcement is UPPERCASE and `summarize_all`
## counts `^skip:`.
## WHY BOTH ARMS, measured and not argued. The counted arm runs the derivation
## band (the viewer's Graph menu enumerated out of `wviewer::build_menubar` and
## each entry's transitive reach of `wviewer::push_undo`/`wviewer::log_action`
## computed from the file's own call graph) plus a model rig that drives the
## shipped `wviewer::add_graph` with the three Tk/C collaborators stubbed. The
## display arm adds the rows that watch a real strip leave a real canvas, and
## that difference was DEMONSTRATED by attack rather than claimed: with
## `wviewer::state_apply`'s `regenerate` removed -- a model-only undo -- the
## counted arm is ALL PASS and the display arm reddens at row `AD3` reporting a
## model of one strip against a canvas still holding two.
## `headless/test_nh_editor_persist` IS `hcases` ALONE, and the shape was MEASURED rather
## than reasoned: both arms were captured exactly as the two loops below capture them
## (`env -u DISPLAY ... --nogui` and `devdisplay.sh exec ...`) and scored with
## `banner_complete` SOURCED from tests/banner_rule.tcl, which gave 1 on each and
## `regression_case_failed` 0 on each -- so a `dcases` entry would not be a standing red.
## It is not taken because the two arms published the SAME check count: the suite is pure
## Tcl (two conf writers, the startup reader `load_net_hilight_conf`, and a child
## interpreter as its value oracle) and touches no Tk at all, so a display arm would run
## the identical rows a second time and measure nothing new.
## ⚠ IT WAS IN NEITHER LIST UNTIL NOW, WHICH IS WHY ISSUE 0925 SURVIVED A MONTH -- and the
## registration alone would not have caught it. Its bands 1-2 source both conf files BY
## HAND at global script scope, where an unqualified `set` lands where it is wanted, so
## they were green over a reader that discarded every row. Bands 3-5 call the product's
## `load_net_hilight_conf`, and band 4 derives the variable population from the bytes the
## writers emitted rather than from a hand-kept list, so a third persisted variable is
## covered the day a writer starts emitting it. Issue 0925.
## ⚠ THE THREE WAVE/NODE ENTRIES ABOVE ARE ISSUE 1645, and each shape was MEASURED
## rather than reasoned -- `banner_complete` from tests/banner_rule.tcl, sourced and
## run over each arm's real captured output, which is the only method CLAUDE.md
## endorses for this decision. Both sentinel-less suites needed an additive
## `OVERALL: ok` line first, exactly as issue 1615 did to `wvbs_finish`: that proc
## matches a whole-line `OVERALL: ok` and NO `RESULT:` spelling at all, so registering
## a suite that prints only `RESULT: ALL PASS` buys a `HARNESS: ... OVERALL_ok=0 ...
## : FAIL` line for every arm it is registered on, plus row RB2 of
## `headless/test_registered_banner_1626`.
##
## `headless/test_wave_sigbrowser` is `hcases` ALONE. The `dcases` OMISSION IS A RULED
## SHAPE, resting on a reported intermittent failure of this suite's display-arm gesture
## rows BT43/BT44/BM43 that carries no skip announcement; ⚠ nothing here re-measures
## that flake and the crews that looked did not reproduce it, so it is carried as the
## basis of the ruling and not as a finding.
## WHAT THE ENTRY GATES. Issue 1645 repaired row BM05, whose formal-count leg was a
## whole-file `string first` for the signature of `wviewer::plot_signals` over
## src/wave_viewer.tcl read as ONE STRING -- it never passed through `wvproc_body`, the
## only thing that strips comments, and the block comment above `plot_dbs_arm` QUOTED
## that signature verbatim in order to say it was pinned, so the comment was the row's
## own evidence. BM05 now reads the formal list with `info args` and the DEFAULTS with
## `info default`, both off the interpreter's parsed proc, and DERIVES the call-site
## population from the file's own text (`bs_call_sites`: whole-line comments dropped,
## the callee matched as a BARE name in COMMAND POSITION, each command taken as a
## brace-balanced word list), asserting its MEMBERSHIP as an exact set plus every site's
## ARITY, SPELLING and NAMESPACE-QUALIFICATION. A CONTROL leg runs the same derivation
## over a source minted in the suite, so which shapes it admits is re-checked every run
## rather than described in a comment.
## ⚠ NO CHECK COUNTS ARE WRITTEN IN THIS PARAGRAPH, DELIBERATELY. Earlier revisions
## quoted two and both were stale inside one commit. A published count is a figure three
## instruments recompute every run -- `OVERALL:`, `RESULT:`, and a
## `banner_rule`/`summarize_all` capture -- so it is not a baseline. Read the verdict.
## ⚠ THE DEFAULTS ARE FENCED TWICE OVER, AND THE SECOND FENCE IS THE OTHER ENTRY'S.
## `info args` cannot see a default, which is why BM05 carries an `info default` leg.
## But row GS12 of `headless/test_wave_grid` calls `wviewer::plot_signals $tok {vec_e}`
## with TWO arguments and asserts its return, so stripping either default reddens that
## row BEHAVIOURALLY. Measured: with both defaults removed from the real proc, the grid
## suite's `dcases` arm fails GS12 while its `hcases` arm is ALL PASS and never mentions
## GS12 at all. The two real callers that rely on the defaults are
## `wviewer::plot_signals $key $queue $qcolors` in src/ase_window.tcl (THREE arguments)
## and `wviewer::plot_signals $tok [list $rpn]` in src/calculator.tcl (TWO).
## ⚠⚠ AND THE REGISTERED ARM MEASURES LESS THAN HALF THIS SUITE. The `--nogui` arm
## drops whole bands of gesture and viewer rows behind uppercase
## `SKIPPED: <group> group (Tk/X arm only)` announcements. Uppercase
## contributes NOTHING to the trailer's `skips=` (`summarize_all` counts `^skip:`
## lowercase, and this suite prints ZERO of those on either arm), so
## `counted_failures=0` here is a claim about correctness and not about coverage, and the
## trailer cannot say so. Those rows are owed a run outside the gate -- do not "fix" it
## by adding a `dcases` arm until the gesture flake is closed.
##
## `headless/test_wave_grid` is in BOTH lists. The `hcases` entry is a `--nogui` CRASH
## GUARD -- the issues 1483/1492/1493 class, and the same ground on which
## `headless/test_fluid_editing` keeps its `hcases` entry: the question an `hcases` arm
## answers is not "which rows does this reach" but "does the product survive being driven
## with no X at all". ⚠ THAT REASON IS GIVEN HERE BECAUSE IT NEEDS NO MEASUREMENT. An
## arm-to-arm row-set comparison would need one, and nothing re-checks one.
## ⚠ The uppercase `SKIPPED` point is still true and still worth keeping: the counted arm
## drops its GG* band behind `SKIPPED: GG* GUI legs (no DISPLAY)`, uppercase contributes
## nothing to `skips=`, and the `dcases` arm is what actually measures that band. That is
## a reason the `dcases` entry is load-bearing; it was never the reason the `hcases` one
## is.
##
## `headless/test_node_token_split` is `hcases` ALONE. ⚠ THE PREMISE OFFERED FOR THAT
## SHAPE WAS CHECKED AND IS FALSE ON ITS LAST CLAUSE, recorded here so nobody
## re-derives it from the counts: the two arms report the SAME check count with no skip
## on either, and that does NOT mean nothing in the suite is display-dependent. Row
## NINJ3 -- the one asserting that opening a .sch does not EXECUTE the Tcl in a graph
## `node=` field -- is not arm-gated, so it runs and passes on both arms, but the
## walker it attacks sits inside an `has_x` guard and never runs headless. It measures
## nothing here while emitting no skip and moving no count, which is precisely the
## shape a count comparison is blind to, and the issue 1641 shape. The entry is kept as
## ruled and the gap is filed rather than papered over.
## `headless/test_obj_pos_bounds_1719` IS IN BOTH LISTS, registered in the commit that
## creates it (issue 1719: an insert position from the command line is -1 or 0 .. count).
## It needs no window, so both arms run the same rows: the issue's table through `xschem
## rect|line|wire`, one process a call (tests/headless/obj_pos_bounds_child.tcl, a helper
## and not a suite), the store factories' own bound through the `xschem test_store_pos`
## seam, a layer and a logic level far outside their tables, a dataset a results file does
## not hold handed to `xschem raw value` and `xschem raw values`, valid positions landing
## where they say, and every one of those calls again in one process under valgrind. Where
## valgrind is not installed that last leg prints one lowercase `skip:` line, which
## summarize_all counts, so there this entry shows in `skips=`.
## ⚠ `test_divis_zero_1628` IS `hcases` ALONE, AND IT IS NOT A CALCULATOR SUITE even
## though this batch filed it: issue 1628 is a C defect in the RPN ENGINE
## (`plot_raw_custom_data()`'s `DIVIS` arm, src/save.c), so it gates every caller --
## Calculator Evaluate and Plot, graph expression traces, `xschem raw add`.
## `hcases` alone, and NOTHING in it is display-only, which is the surprising part:
## the half of the defect that needs a caller passing `first > 0` is reached through
## `xschem graph_marker add_at` -> graph_marker_create_at -> graph_marker_sample, and
## that evaluates the expression and returns the sample with no X at all. Issue 0325's
## equivalent band (DN12 of `test_del_negative_arg`) needed a DISPLAY and self-skips
## without one; this one does not, so there is no second arm to register and no row to
## skip. It prints NO `skip:` line on any arm -- do not predict the trailer from that
## sentence, read it (CLAUDE.md records three occasions where careful reasoning about
## registration shape got the figure wrong).
## ⚠ `test_del_negative_arg` -- issue 0325, the same defect class in the same function --
## IS NOW REGISTERED, IN `dcases` ALONE (issue 1652). The sentence that stood here said
## it was in neither list and that registering it was "a separate judgement with its own
## gate, not a free addition"; that judgement was made, with its own gate. It needed the
## completion sentinel first: it printed only `RESULT: ALL PASS`, so a T1 entry scored
## `HARNESS: ... (exit=0, OVERALL_ok=0, died=0)` with every one of its own checks passing
## -- the 1615/1626/1645 defect again, and the reason "it passes standalone" is not
## evidence a suite can be registered. The reason the shape is `dcases` ALONE, which is
## not what the arm counts suggest, is in the paragraph beside its `dcases` entry: an
## `hcases` entry MAPS A REAL xschem GUI on whatever `$DISPLAY` the gate inherited, and
## the counted arm is the one loop that does not route through `devdisplay.sh`.
## ⚠ `test_annot_op_behind_tran_1242` IS `hcases` ALONE (issue 1657). It was in neither
## list and printed only `RESULT: ALL PASS`; it carries the rows for the annotate chord of
## the Cadence profile (`cadence::_annot_op_db_ok`), which gained rows R14 to R17 when a
## table holding the noise totals under `op` stopped being published as an operating
## point, so it was given the completion sentinel and registered in the same change. It
## needs no display and has no Tk row: the two arms were measured to run the same rows and
## publish the same check count, so a `dcases` entry would measure the same thing twice.
## ⚠ `test_raw_ascii_point_bounds` IS `hcases` ALONE (issue 1652, issue 0213's fence).
## It needed the same sentinel. The shape was MEASURED, not reasoned: the two arms run
## the IDENTICAL row set, `diff`ed line for line off real captured output, so a `dcases`
## entry would measure exactly what the `hcases` entry already does, twice -- the same
## ground as `headless/test_calc_wave_dest`. It takes no no-X gate and no whole-file
## early exit, and it carries NOTHING display-dependent: `read_raw_ascii_point()` is
## reached through `xschem raw read` with no window and no DISPLAY. Why it belongs in
## front of a gate at all: on an unfixed binary the defect is not a failed check, it is
## a write past `my_calloc(rawvars)` that `xschem raw read` reports as SUCCESS and then
## a SIGABRT in `free_rawfile()` -- the editor is gone, which is a crash the user
## experiences.
## ⚠ AND IT WAS CHECKED FOR THE HAZARD THAT KEPT `test_del_negative_arg` OFF THIS LIST,
## rather than assumed clear: driven `--nogui` with a DISPLAY set and an X server polled
## throughout, it mapped ZERO windows and reported the same count as with DISPLAY unset.
## That is the property an `hcases` entry needs and the property the other suite lacks.
## ⚠ `test_calc_wave_dest` IS `hcases` ALONE (R419-R421,
## `doc/claude/calculator_batch/DESTINATION_CONTRACT.md`), and the shape was MEASURED
## rather than reasoned: both arms of that suite run the IDENTICAL set of checks, because
## nothing in it is display-only -- `wviewer::graph_props` is a pure model-to-rect-text
## generator reachable with no viewer window and no DISPLAY, which is what band WD4's
## own WD0 row asserts before the band runs. So a `dcases` entry would measure exactly
## what the `hcases` entry already does, twice. It carries NO no-X gate and NO
## whole-file early exit, for the reason the `test_calc_cross` note below gives, and
## `banner_complete` was run over its real captured output on BOTH arms before the entry
## went in: 1, with `banner_died` 0, exactly ONE `^RESULT:` line and ZERO `^skip:` lines
## of either case. Do not read that zero as a prediction about the trailer's `skips=` --
## read the trailer.
## ⚠ `test_calc_cross` IS `hcases` ALONE (calculator_batch PLAN rows 7.1 + 7.2,
## `doc/claude/calculator_batch/CROSS_CONTRACT.md`). `cross` is a measurement over
## evaluated samples -- it reads two columns in bulk and divides -- so not one of
## its bands touches a widget and there is no second arm to register.
## It carries NO no-X gate and NO whole-file early exit, deliberately: the early
## exits that `test_calc_buffer` and `test_calc_plot` take print no `OVERALL: ok`, so an
## `hcases` entry carrying one is scored `HARNESS: ... (exit=0, OVERALL_ok=0,
## died=0)` with every one of its own checks passing, which is issue 1615's
## incident exactly. MEASURED before this entry went in, through
## `tests/banner_rule.tcl` itself rather than through `run_suites.sh`:
## `banner_complete` 1, `banner_died` 0, `regression_case_failed 0 <body>` 0, with
## exactly ONE `^RESULT:` line and ZERO `^skip:` lines of either case over the
## suite's real captured `--nogui` output. Do not read that zero as a prediction
## about the trailer's `skips=` -- read the trailer.
## ⚠ THE CALCULATOR HAS SIX SUITES AND THESE THREE ARE THE ONLY `hcases` ONES.
## `test_calc_skeleton`, `test_calc_widgets` and `test_calc_buffer` are `dcases`
## because they build real Tk; `test_calc_engine` and
## `test_calc_scratch_reuse` are the ENGINE half of calculator_batch PLAN phase 3
## (`calc::rpn_of_text`, `calc::tmpvec`, `calc::eval_cursor_point`,
## `calc::eval_rpn`), and not one of those four touches a widget. That is a
## design choice with a purpose: it puts the arithmetic the Calculator reports --
## hand-derived against the committed `tests/headless/data/calc_fixture.raw` --
## and landmine L2's destination discipline in front of the `--nogui` arm, which
## is the arm the other three cannot run on at all. Spec
## doc/claude/specs/calculator.md section 11.1 lists both files as headless, which
## is where the naming comes from.
## ⚠ NEITHER HAS A NO-X GATE, deliberately: there is nothing in either to skip
## without a display, so they print their verdict once and `banner_complete`
## accepts it on every arm (measured through `tests/banner_rule.tcl` itself, not
## through `run_suites.sh`, which is the mistake issue 1626 exists for). Row RB6
## of `test_registered_banner_1626` re-measures that an `hcases` entry does not
## take a no-banner early exit.
## ⚠ `test_calc_engine` SOURCES `tests/headless/scratch.tcl` and writes a
## fixture, which the other four calculator suites do not: its band CE9 needs a
## MULTI-POINT op/dc database -- the first step and the last point have to be
## different numbers, or no row can say which one Evaluate read -- and nothing
## committed in the tree is one. Every write is under `tests/headless/.scratch/`
## and is dropped on the failing exit as well as the passing one.
# ⚠ `test_ev_precision_bound_1606` IS IN `hcases` ONLY, AND ITS DISPLAY ROWS STILL
# RUN. Issue 1606: thirteen sprintf() statements took their precision indirectly
# ("%.*g") and none bounded it, so a precision of 73 or more overran an 80-byte
# buffer and the fortified sprintf killed the process -- `*** buffer overflow
# detected ***`, SIGABRT, rc 134, and main.c's sig_handler does not trap SIGABRT,
# so there is no emergency save. It is FILE-BORNE: a .sch with a `floater=true` T
# record carrying `tcleval([set ::ev_precision 200]...)`, or a .sym with a
# `format="tcleval(...)"`, sets it while the file is merely opened or netlisted.
# Most of the suite is STATIC by necessity and this is not laziness: the clamps
# are deliberately redundant (each writer caps at DTOA_ENG_BUFSIZE - 9 == 71, and
# each use site caps again against its own buffer), and it was MEASURED in this
# batch that with either the kklex() clamp or the dtoa_eng clamp alone present the
# other's removal leaves the behavioural reproducer GREEN, because the survivor
# prints the same 71-digit string. So each clamp is fenced by a named static row
# with comments and `#if 0` regions stripped, and the behavioural rows are
# end-to-end with their own limit stated in their own comment.
# ⚠ AND THE "IS THIS TEXT ACTUALLY COMPILED" PART IS WHAT THREE ROUNDS OF
# INDEPENDENT SABOTAGE BROKE, ONCE PER ROUND, WITH A NEW SPELLING EACH TIME. A `//`
# comment, `#if 0 && 1`, `#ifdef XSCHEM_NEVER`, a `#define` nobody invokes, the
# statement inside a STRING LITERAL, and three regions that are DEAD on this build
# but whose conditions were on the suite's own allowlist (`#ifndef __unix__`,
# `#if HAS_CAIRO!=1`, the `#else` of a `#if 1`) each held a static row's asserted
# statement on a tree where the real one was DELETED, and the suite reported ALL
# PASS -- once at draw_hcursor, where the two bytes the `- 2` pays for were really
# gone, and once at show_node_measures, whose clamp has exactly one fence. So the
# suite now reads the source through ONE C tokeniser (comments out, string and char
# literals marked so a needle can only match at a code position) and a THREE-VALUED
# PREPROCESSOR that drops the branches dead on this build using a MEASURED macro
# table and walks `#else`/`#elif`. Rows Z0-Z4 fence all of it on synthetic snippets
# plus one wired-in check; an undecidable condition (`#ifdef XSCHEM_NEVER`) keeps
# its region and is REPORTED by Z1/Z2 rather than guessed at.
# ⚠ AND A FOURTH ROUND FOUND THREE MORE, NONE OF THEM A PREPROCESSOR SHAPE: legal C
# spelled differently from the needle. A fifth unclamped writer with no spaces round
# its `=`, the same write split over TWO statements through a local, and a new
# unclamped `sprintf (` with one space before the paren all left the suite at ALL
# PASS. Matching a character string was the defect, so the rows now normalise
# whitespace around `= ( ) ,` and `->` on both sides of every match (row Z0c), W4 asks
# whether every WRITE to the field is clamped rather than whether one string appears,
# and W4c asks the same of every READ of the Tcl variable, which catches a value that
# reaches a formatter through a local. ⚠ SEVERAL SHAPES REMAIN OUT OF REACH OF ANY
# STATIC ROW AND NO COUNT OF THEM IS CLAIMED HERE -- among them `if(0) <the guard>`,
# a `%.*` split across adjacent string literals, and a macro alias for the field. Five
# hardening rounds each shipped a number and a crew refuted it every time, because a
# static row over C text decides a set of SPELLINGS, never a property of the program.
# The shapes anyone has actually driven are listed in the suite's own header under
# NAMED LIMITS, as a list that may grow rather than a total; the fences without that
# weakness are the behavioural rows and the compiler-diagnostic rows.
# WHY NOT `dcases` TOO: the four draw.c cursor readouts and the callback.c
# measurement tooltip need a real draw on a real display, but section D spawns its
# own child through `devdisplay.sh exec` (:99, GUI_GATE=0) -- the same pattern as
# `test_typeless_symbol_1603`'s N2 and `test_ps_valid_1350`'s V26 -- so a `dcases`
# entry would cost gate time for zero extra rows. Nothing in the file creates a
# widget. MEASURED 2026-09-25 with the dev display up: `RESULT: ALL PASS (63
# checks)` with `--nogui` and without it, same count either way. On a box with NO
# dev display the D rows self-skip as ONE lowercase `skip:` line (58 checks), so
# this suite adds one skip there and none here; a box with no C compiler or no
# Makefile.conf skips Y1a/Y1b/Y1c as a second one. (43/38 as first landed; 51/46 after
# the first independent sabotage added H2b, W4b, W5b, Z0, Z1, Z2, B0 and B0b
# -- receipts/C2-repair.md; 58/53 after the second added X1c, X1d, Z0b, Z3, Z4, Y1a and
# Y1b -- receipts/C3-close.md; 63/58 after the third added W4c, W4d, X1e, Z0c and Y1c --
# doc/claude/issue_1606_batch/receipts/C4-claims.md.)
#
# ⚠ THE TWO HIERARCHICAL-PDF SUITES ARE IN `hcases` ONLY, AND THAT IS MEASURED.
# They arrived on this branch with the port of the op-wcard hierarchical-PDF
# export fix, and until this line neither ran in the gate -- 110 checks of the
# fix's own coverage, on a feature that on this tree's HEAD CRASHED OUTRIGHT
# (`xschem hier_psprint` on the shipped xschem_library/examples/0_examples_top.sch
# gave `FATAL: signal 11` and wrote no file; after the fix, 99/99 pages, 526
# annotations, ps2pdf exit 0 with empty stderr).
#
# WHY `hcases` AND NOT `dcases`: EVERY export either suite measures happens in a
# SPAWNED `--nogui` child, never in the suite's own interpreter. That is not a
# convenience -- issue 1341 records that the page scale depends on how many times
# the hierarchy has been walked in the process, so one child per arm is what makes
# every measurement a FIRST walk and lets DD-3's absolute (14 congruent link rects
# at 61.487 x 35.135 pt) be asserted at all. Neither suite creates a widget, and
# the one `winfo` in test_hier_pdf_links_1333 only labels which arm it printed
# from. MEASURED both ways on 2026-09-24: with DISPLAY unset and with DISPLAY=:99,
# `OVERALL: ok (89 checks)` and `OVERALL: ok (21 checks)` either way, same counts,
# 8.4 s and 29.1 s. A `dcases` entry would cost ~40 s of gate time for zero rows
# that a display can see. (That 21 is the figure OF THAT MEASUREMENT and is left as
# taken: the 1607 batch appended rows V22-V27 later the same day, so the suite now
# says 27, re-measured on both arms and still the same count either way. The claim
# the sentence makes -- that neither suite's count moves with the display -- is what
# was re-checked, not the absolute.)
#
#   headless/test_hier_pdf_links_1333 -- 89 checks, ~8 s. The /Link annotations:
#     the NULL `type` guard that is the crash (S1, S1b run the shipped example),
#     a link iff a page of that name exists (no dead links, no unlinked pages),
#     the link rect's shape and hotspot, the RULE-1 border scope, and the H6
#     navigation strip. Row N25 is the one that states the SHIPPED DEFAULT of
#     `ps_hier_nav` (`none`, the user's 2026-09-24 ruling); every other N row now
#     turns the strip on EXPLICITLY, because 19 of them used to rely on the old
#     `both` default and a default nothing states is a default nobody can change.
#   headless/test_ps_valid_1350 -- 27 checks, ~31 s. Does what this back end
#     writes actually DISTIL: it runs ps2pdf and reads the PDF back, over a
#     90+ sheet corpus. ⚠ ITS ps2pdf GUARD WAS A SILENT GREEN until 2026-09-24 --
#     `SKIP:` (uppercase, which summarize_all does not collect) plus
#     `RESULT: ALL PASS` plus exit 0, i.e. 21 imaginary checks on a box without
#     ghostscript. It now prints a lowercase `skip:` naming rows V1-V21 and a
#     banner stating what DID run, so `skips=` in the trailer tells the truth.
#     ps2pdf IS present here (/usr/bin/ps2pdf), so that guard contributes 0 skips
#     on this box. ⚠ THE GUARD MOVED DOWN in the 1607 batch: rows V22-V27 (export
#     DETERMINISM -- the same sheet twice, byte for byte, with NO line filtering --
#     plus the static fence for the set_ps_colors() repair, the SVG colour shape,
#     a headless-vs-dev-display colour comparison, and V27, the static fence for
#     the four bounds clamps in svgdraw.c that keep the same over-read out of the
#     SVG back end -- static because a sabotage measured that no behavioural row
#     can fence them: one extra byte of environment flips the consequence on and
#     off) distil nothing and now run ABOVE it, so a box without ghostscript still
#     scores those six. V26 is the only row here that can skip on a healthy box:
#     it self-skips with a `skip:` line when `devdisplay.sh status` does not
#     report the persistent dev display alive, which is one MORE skip on a box
#     that has none (and on a private-Xvfb run, where there is a DISPLAY but no
#     dev display).
#
# BOTH HAD TO LEARN THE COMPLETION BANNER FIRST, exactly as
# test_untitled_autosave_1486 did below: they printed a `RESULT:` line and no
# `OVERALL:` line, which run_suites.sh scores and `regression_case_failed` does
# not. Registering them as they stood would have appended
# `HARNESS: ... did not complete cleanly` and counted two failures in the one file
# whose baseline is ZERO, with all 110 of their own checks passing.
#
#   headless/test_typeless_symbol_1603 -- 9 checks, ~4 s. Issue 1603: xSymbol.type
#     is OPTIONAL and its absence is a NULL POINTER, not "". `xschem sch_pinlist`
#     on a schematic instancing a symbol whose global-attribute record is empty or
#     absent (`K {}`, or a .sym with no G/K record) segfaulted TRULY HEADLESS in
#     two lines of Tcl, and draw_temp_symbol() segfaulted on a display because its
#     guard named `->prop_ptr` where draw_symbol()'s identical expression names
#     `->type`. Both are behavioural rows here (N1, N2). Rows S1/S2 are STATIC and
#     that is measured, not a shortcut: prepare_netlist_structs() calls
#     reset_caches(), which runs set_sym_flags() over every symbol and HEALS the
#     NULL to "" before any netlister sees it (260 and 1576 instrumented visits on
#     the batch's fixture, ZERO NULL), so no input can redden netlist.c's two
#     guards -- while flipping set_sym_flags()'s one `my_strdup2` to `my_strdup`
#     reaches both as sequential segfaults. S3 fences that token; S4 fences draw.c
#     statically so patch (b) is covered on the arm where N2 cannot run.
#     ⚠ ROWS C1/C2 ARE THE CONTROL AND THEY ARE NOT DECORATION: the issue's own
#     premise -- "a symbol with no `type=`" -- does NOT produce a NULL, because
#     set_sym_flags() rewrites a missing token to "". Only an EMPTY OR ABSENT
#     record does. A fixture that gets that wrong makes every other row in the
#     file a tautology, so C1 measures the load-time discriminator and C2 fences
#     the save.c code that makes it one.
#     `hcases` ONLY, and N2 is the one row that can skip on a healthy box: like
#     test_ps_valid_1350's V26 it spawns its display child through
#     `devdisplay.sh exec` (:99, GUI_GATE=0) rather than moving the file to
#     `dcases`, and self-skips with a lowercase `skip:` line when
#     `devdisplay.sh status` does not report the dev display alive -- one MORE
#     skip on a box that has none. MEASURED both ways on 2026-09-24 with the dev
#     display up: `RESULT: ALL PASS (9 checks)` with `--nogui` and without it,
#     same count either way. Nothing here creates a widget.
#
# ⚠ `test_generator_paren_1604` IS REGISTERED IN BOTH LISTS, for the same
# reason the two below are. Issue 1604: `is_xschem_file` took a generator's
# argument list off a name with an UNANCHORED regsub, which ate the first open
# parenthesis and everything after it anywhere in the string, so an ordinary
# schematic saved as `bandgap(rev2).sch` was tested for existence as
# `/lib/bandgap` and answered 0 -- the Insert dialog would not place it and drew
# no preview, and the Open dialog accused it of not being an xschem file.
# `foo (1).sch` is the name a browser or a file manager gives a duplicate, so
# this is ordinary input, and it is stock xschem code on the branch the user
# hands out.
#   headless (here): the S rows (the shipped proc read out of src/xschem.tcl
#     with comments stripped, and the anchored pattern compared character for
#     character with the `is_generator` ERE in src/token.c), the G rows (the
#     strip lifted out of the shipped file and run over a name table with
#     `xschem is_generator` as the oracle) and the F rows (real files on disk
#     with real parenthesised names through the real proc). 41 checks, plus ONE
#     `skip:` line naming the 5 D rows it cannot run.
#   display (`dcases`): the same 41 plus the D rows, which build a real Tk
#     listbox and drive the Insert dialog's own procs. 46 checks.
# The D rows CANNOT run here: they need `toplevel` and `listbox`, neither of
# which exists under --nogui.
# ⚠ `test_preview_name_inject_1601` IS REGISTERED IN BOTH LISTS, for the same
# reason `test_input_line_inject_1352` below is, and it is the WORSE of the two
# defects: issue 1601's payload is a FILE NAME, so nobody has to type anything.
# Four sites spliced the selected file's name into a Tk binding script or an
# `after` script -- both of which are Tcl SOURCE, reparsed every time they fire.
# MEASURED through the shipped Open dialog on :99 at f8647d8d: a real schematic
# called `pwn[set ::CANARY OPEN_DIALOG]ed.sch`, selected with the shipped
# <ButtonRelease-1> binding, executed its own name the moment the preview pane
# was exposed. Also stock xschem code, on the branch the user hands out.
#   headless (here): the S rows (the four sites read out of src/xschem.tcl with
#     comments stripped) and the C rows (the `after cancel` pairing, which is
#     plain Tcl and needs no display). 20 checks, plus ONE `skip:` line naming
#     the 18 B rows it cannot run.
#   display (`dcases`): the same 19 plus the B rows, which put files with
#     hostile names on disk, deliver real <Expose> events and drive the real
#     `load_file_dialog`. 38 checks.
# The B rows CANNOT run here: they need `toplevel`, `winfo`, `bind` and `event
# generate`, none of which exists under --nogui.
# ⚠ `test_input_line_inject_1352` IS REGISTERED IN BOTH LISTS (here and in
# `dcases` below), and the two arms measure different halves. Issue 1352:
# `input_line`'s OK button read `eval $cmd \[.dialog.f1.e get\]`, so the text
# typed into the shipped Simulation > "Set netlist / graph / annotation
# precision" dialog was SPLICED INTO A SCRIPT -- `7 ; set ::INJECTED yes` set
# the precision and ran the second command -- and the same button carries
# "Set top level netlist name" and View > "Set snap value". Stock xschem code,
# on the branch the user hands to other people.
#   headless (here): the S rows, which read the shipped proc out of
#     src/xschem.tcl and redden if the fix is edited away textually. 7 checks,
#     ~5 s, plus ONE `skip:` line naming the 27 B rows it cannot run.
#   display (`dcases`): the same 7 plus the B rows, which open the real Tk
#     dialog, type the hostile text into the real entry and invoke the real OK
#     button from the event loop. 34 checks.
# The B rows CANNOT run here: input_line builds a toplevel and blocks in
# `tkwait`, and neither `toplevel` nor `winfo` exists under --nogui. Registering
# it headless-only would have shipped a suite that never once proves the dialog
# does not execute its input, which is the whole defect.
# ⚠ `test_untitled_autosave_1486` GUARDS A PRODUCT DEFECT AND A HARNESS ONE AT
# ONCE (issue 1486), which is why it is registered here rather than left to
# `full_audit.sh`'s glob. Its U rows hold `clear_schematic()` to removing only a
# backup THIS session wrote -- a plain `xschem clear force` used to delete a
# `untitled~.sch` a previous session had left as crash recovery, i.e. a tester's
# own unsaved work -- and its D rows hold the three drivers to writing that
# autosave into a private `$PWD` instead of the directory the run was launched
# from. Unregistered, a revert of either half is green until somebody runs that
# one suite by hand. MEASURED before registering: run in exactly this arm's
# shape (`--nogui --pipe -q --script`, cwd `tests/`, throwaway HOME) it is
# `RESULT: ALL PASS (13 checks)`, exit 0, ~90 s.
# ⚠ AND IT HAD TO LEARN THE COMPLETION BANNER FIRST. It printed a `RESULT:` line
# and no `OVERALL:` line at all, which `run_suites.sh` scores from `^RESULT` and
# `regression_case_failed` does not: measured, `banner_complete` 0 and
# `regression_case_failed` 1, so registering it as it stood would have appended
# `HARNESS: ... did not complete cleanly` and counted a failure in the one file
# whose baseline is ZERO. That is issue 0689's false red exactly, arriving from
# the other side -- a suite that passes every one of its own checks, scored a
# harness failure by a banner rule it never met. The banner was added to the
# suite in the same change as this line.
#
# ⚠ `test_regression_concurrency_1476` IS THE SUITE FOR THIS DRIVER'S OWN
# CONCURRENCY DEFECT, and the paragraph below about wall-clock cost is answered
# up front: measured 2026-09-17 on this tree, **8.5-8.6 s** for 20 checks (8.53,
# 8.63, 8.63 over three runs) -- 2.1% of T1's ~410 s. The batch plan circulated
# 7.4 s for it; that did not reproduce here, and the cost belongs to whoever runs
# T1 next, so take it from a measurement rather than from a paragraph -- this
# file's own comments above have been wrong that way twice.
# It is not free because four of its rows are BEHAVIOURAL: it runs
# a staggered pair of 1500-job miniature cases and a staggered pair of copies of
# THIS FILE, and a race that is not provoked is a row that proves nothing.
#
# ⚠ IT RUNS TWO REGRESSION DRIVERS WHILE T1 IS RUNNING, AND THAT IS SAFE BY
# CONSTRUCTION, NOT BY LUCK. Both copies are driven with their cwd inside the
# suite's own per-pid scratch, with the case lists neutered to /bin/sh stand-ins,
# so their verdict file and their verdict LOCK are `<scratch>/results.log` and
# never this run's. A row that provoked the collision in `tests/` would corrupt
# the very T1 executing it -- which is face 4 doing exactly what it does.
#
# ⚠ AND IT WAS DELIBERATELY UNREGISTERED UNTIL THE FIX LANDED. While the defect
# was open the suite was RED BY DESIGN, and `full_audit.sh:393` picked it up
# anyway through its `ls "$HERE"/test_*.tcl` glob -- so every audit taken in that
# window showed two reds that were the point. A standing red is a defect, not
# furniture: it is registered here now that both of its rows are green.
# ⚠ ISSUE 1471 (Stage 16 task 2 -- the Simulators-window line and the release
# note) IS IN BOTH LISTS. Headless it is pure Tcl and starts nothing: the two
# schema procs the window paints from, the release note held to its rules, and
# the .state round trip. On the display arm (`dcases`) its WG rows open Setup >
# Simulators… through the real menu, and WG7 presses Detect on apt 45.2 and on
# the fork -- the ordinary capability probe, which crashes neither. Every other
# row requires the counted probe door and the stand-ins' MARK file to stay at 0.
# ⚠ ISSUE 1470 (Stage 16 task 1, "the ngspice you actually have") IS HEADLESS
# ONLY, AND ITS SECTIONS M21 AND EX START REAL SIMULATORS: the fork once for the
# `casemodewrite` header, and the ordinary capability probe once per binary
# present (apt 45.2, the fork, stock 47). ⚠ NONE OF THE LINTER'S ROWS STARTS ONE:
# patterns 1-3 abort apt 45.2, and this batch never crashes the user's simulator,
# so section LN drives the linter over strings. It maps no window -- the
# Simulators-window row is task 2's -- and ends with an explicit `exit`.
# ⚠ ISSUE 1465 (Stage 12, event-driven results) IS HEADLESS ONLY, AND ITS SECTION
# EE STARTS BOTH REAL SIMULATORS. Nothing in it maps a window: the digital pane
# it fills is the existing viewer's, reached through `ase::attach_dbs`, and the
# pixels are a `look` debt rather than a row. It ends with an explicit `exit` for
# receipt 39's C13 reason -- a run door is driven, so rc 10 would otherwise be one
# netlist away.
# ⚠ ISSUE 1466 (Stage 13 task 1, transient noise -- the DECK half) IS HEADLESS
# ONLY, AND ITS SECTION EE STARTS BOTH REAL SIMULATORS, twice each plus a
# `notrnoise` run, and reads every results file back with a SECOND ngspice
# process. It maps no window: task 1 draws nothing by construction, and the Tran
# form's section is task 2's. No row pins a drawn number or a point count -- white
# noise differs every run and the two binaries disagree about point counts --
# so it asserts presence, absence, equality between two seeded runs and an
# order-of-magnitude window.
# ISSUE 0891 -- THE SAME SUITE, RUN AGAIN ON A REAL DISPLAY, BECAUSE THE ARM THE
# USER HAS IS NOT THE ARM THIS RUNNER WAS RUNNING.
#
# A reader would otherwise assume the hcases loop above covers these suites. It
# does not: it hard-codes --nogui, where there is no Tk at all, so every product
# guard of the form "is the waveform window still alive" is unreachable and every
# row that depends on one passes for the wrong reason. Measured: test_op_annot
# was "RESULT: ALL PASS (447 checks)" headless and "RESULT: 2 FAILED" on the dev
# display, on the same binary, for a whole feature -- and the two red rows were
# the acceptance rows of the issue that feature closed. A suite whose subject is
# a WINDOW gets a second run where windows exist.
#
# These run on the PERSISTENT DEV DISPLAY (tests/headless/devdisplay.sh, :99,
# Xvfb + a window manager), never on the invoking $DISPLAY -- that is the human's
# real screen and flooding it is the thing devdisplay.sh exists to stop.
# devdisplay.sh's own `exec` sets GUI_GATE=0 for the child only, so the user's
# Pause/Stop panel is left alone.
# ⚠ AND THREE ASE SUITES JOINED `hcases` ABOVE IN ISSUE 1413, BECAUSE T1 WAS
# BEING QUOTED FOR COVERAGE IT DID NOT HAVE. Measured before that change: T1 ran
# exactly FOUR `test_ase_*` suites -- simreg_0931, simcaps_0948, optier_0963 and
# simdlg_0937 -- and ran `test_ase_core`, `test_ase_dialogs` and `test_ase_persist`
# on NEITHER arm. Seven commits of the analyses batch were reported as "T1 at
# zero", which was true and which said NOTHING about test_ase_core's 289 checks --
# where the analysis registry, the four-state resolver and the Stop warning all
# live. The suites were run separately every time, so the work was verified; the
# NUMBER was quoted for more than it covered.
#
# ⚠ THEY GO IN `hcases`, NOT HERE. test_ase_dialogs is 37 checks headless against
# 236 on a display and test_ase_persist is 44 against 148 -- the headless arm of
# each is a measurement of a MUCH SMALLER THING, not a weaker measurement of the
# same one (issue 1405 cost 100 checks to that distinction). Putting them in
# `dcases` as well is a bigger change than this one and wants its own measurement
# of what the display arm costs in wall-clock here.
#
# ⚠ `test_ase_dialogs` IS IN BOTH SINCE ITEM K1 OF THE SECOND ROUND OF THE 1915
# BATCH (issue 1436; issue 1919, Open 3). Its display arm stayed out while row
# G2sens was red there: the Choose Analyses form showed a sensitivity analysis's
# four AC boxes whatever the mode was. The form now follows a field's `depends`
# (`ase::ui::chana_depends_apply`) and the row reads what is shown. What the
# display arm costs in wall-clock, which the paragraph above asks for, is in
# doc/claude/left_1915_batch/receipts/K1-fix.md.
#
# ⚠ `test_ase_optsheet_1441` IS IN BOTH, AND THE MEASUREMENT IS WHY (issue 1441).
# The paragraph above asks for the wall-clock cost before a `test_ase_*` suite
# joins this list; measured 2026-09-13 on the dev display, its display arm is
# **0.40 s** against 0.10 s headless -- 87 checks against 62 (driver-measured
# 2026-09-13; an earlier draft of this comment said 80 against 55). It is the only
# suite in Stage 7 whose subject is a WINDOW (the options sheet: search,
# changed-only, groups, the badge and the live deck preview), so a T1 that ran
# only its headless arm would cover the schema and none of the pixels. That is
# exactly the gap issue 0891 was filed about, at three tenths of a second.
#
# ⚠ `test_ase_effective_1442` IS DELIBERATELY **NOT** HERE, AND THE SAME
# MEASUREMENT IS WHY. Measured 2026-09-13 on both arms: **92 checks headless and
# 92 on the dev display, the same rows.** Its section UI drives two PURE procs
# (`optsheet_stamp` reads an array, `optsheet_where` reads the catalogue) and
# creates no widget, so the display arm is a weaker measurement of the SAME
# thing rather than a bigger one -- which is the half of issue 1405's
# distinction that argues for leaving a suite out. The day it grows a row that
# maps a window, it earns a line here and the counts will say so.
# ⚠ `test_ase_meas_1443` IS NOT HERE EITHER, FOR `test_ase_effective_1442`'s
# REASON AND WITH THE SAME MEASUREMENT. Measured 2026-09-13 on both arms: **100
# checks headless and 100 on the dev display, the same rows.** (This comment said
# 86/86 until the driver re-ran it from a `RESULT:` line at collection time: the
# suite grew after the sentence was written. Take a suite's number from its
# verdict line, never from a paragraph -- twice already in this batch.) Stage 8 task 1 is
# the DECK half -- the `measurements` state list, the refusal evaluator, the
# `meas` speller and the post-processing producers -- and it creates no widget
# at all: the Measurements sub-dialog, the template picker and the Value-column
# rows are Stage 8 task 2. The day that lands it earns a line here, and its
# counts will say so.
# ⚠ `test_ase_sp_1452` IS NOT HERE EITHER, AND THE MEASUREMENT SAYS SO.
# Measured 2026-09-13 on both arms from the `RESULT:` line: **41 checks headless
# and 41 on the dev display, the same rows** (`diff` of the two ok-lists is
# empty), 0.10 s against 0.30 s. Stage 9's DECK half creates no widget at all --
# the Ports table, the S-parameter surface, the matrix picker and Smith/polar
# are the GUI half. The day that lands it earns a line here and its counts will
# say so.
# ⚠ AND IT IS THE ONE SUITE IN THIS LIST THAT REALLY STARTS A SIMULATOR, TWICE.
# Its section SE renders the deck ASE-L writes, runs it on apt 45.2 AND on the
# fork, and reads `S_1_1` back out of the results file -- issue 1449's lesson
# that two halves of a feature tested in different suites never meet. A binary
# that is not there SKIPS with its path printed, so the log can never confuse
# "not tested" with "tested and fine"; `$ASE_SP_NGSPICE` (colon-separated)
# overrides the search.
# ⚠ `test_ase_converge_1459` IS NOT HERE EITHER, AND THE MEASUREMENT SAYS SO.
# Measured 2026-09-13 on both arms from the `RESULT:` line: **76 checks headless
# and 76 on the dev display, the same rows** (`diff` of the two ok-lists is
# empty). Stage 10 task 1 is the DECK half -- the `CKTncDump` and ladder
# parsers, the `optran` speller, the operating-point save/restore and the
# run-health line -- and it creates no widget at all: the ladder pane, the
# remedy assistant, the canvas highlight and the health strip are Stage 10
# task 2. ⚠ THAT TASK HAS NOW LANDED as `test_ase_conv_gui_1460`, which IS in
# `dcases` below; 1459 itself is still headless-only and still 76/76, because
# nothing it ships draws a pixel.
# ⚠ AND IT IS THE SECOND SUITE IN `hcases` THAT REALLY STARTS A SIMULATOR,
# ON BOTH BINARIES. Its section EE renders the deck ASE-L writes, runs it on apt
# 45.2 AND on the fork, reads the ladder and the starred `Last Node Voltages`
# table back through ASE-L's own parsers, and asks the SURPLUS question -- is
# there a ladder line in that log this parser has never heard of. A binary that
# is not there SKIPS with its path printed; `$ASE_CONV_NGSPICE` (colon-separated)
# overrides the search.
# ⚠ `test_ase_conv_gui_1460` IS IN **BOTH** LISTS, AND THAT IS THE WHOLE POINT
# OF IT. Stage 10 task 2 is the SURFACE -- the ladder pane, the remedy assistant
# with its deck diff, the canvas highlight and the run-health strip -- so its
# widget legs exist only under X and self-skip without one. Measured 2026-09-13
# from the `RESULT:` line: **44 checks headless, 103 on the dev display**. The
# headless arm is not redundant: sections CP NC HL DF RM OP are pure Tcl and are
# where the readers are falsified, and section EE starts a real simulator on both
# binaries on BOTH arms -- it is the row that proves the transient rung's
# checkbox really means OFF, by rendering ASE-L's own deck with the box ticked
# and cleared and running both (rc 0 and `v(1) = 1.413677e-02` against rc 1 and
# `The operating point could not be simulated successfully`, one argument apart,
# identical on apt 45.2 and on the fork).
#
# ⚠ `test_ase_campaign_1462` IS HEADLESS-ONLY, AND THE MEASUREMENT SAYS SO.
# Measured 2026-09-13 on both arms from the `RESULT:` line: **133 checks
# headless and 133 on the dev display, the same rows** (`diff` of the two
# ok-lists is empty). Stage 11 task 1 is the campaign RUNNER and the SAMPLER --
# the shard directory, the one-deck-per-point renderer, `index.tsv` and the Tcl
# random number generator -- and it creates no widget at all: the campaign
# editor, the progress readout and the result table are Stage 11 task 2.
# ⚠ AND IT IS THE THIRD SUITE IN `hcases` THAT REALLY STARTS A SIMULATOR, ON
# BOTH BINARIES. Its section EE runs a four-point campaign on apt 45.2 AND on
# the fork and checks the measurement column against PHYSICS rather than a
# fixture -- the two points whose RC product is equal must agree and the other
# two must not -- then measures the two facts the whole design rests on: that
# `.param x='var(...)'` is **fatal** on 45.2 (`Undefined parameter [var]`,
# `exit(1)`) and works on the fork, and that `setseed` in `<rundir>/.spiceinit`
# is accepted and seeds nothing while the same line in `.control` does. A binary
# that is not there SKIPS with its path printed.
#
# ⚠ AND THE DISPLAY ARM IS WHERE THE CANVAS IS. Section GC loads a real
# schematic and asks `xschem hilight_netname` to light the nodes `CKTncDump`
# starred; there is no canvas at all under `--nogui`, so a suite that ran only
# headless would report the whole of §10a green while lighting nothing.
#
# ⚠ `test_ase_campaign_gui_1464` IS IN **BOTH** LISTS, AND THE MEASUREMENT SAYS
# WHY. Stage 11 task 2 is the SURFACE -- the campaign dialog, the axis editor
# built from the adapter's own field declarations, the `k/N` progress readout,
# the Stop, and §11c's result table with its histogram, its statistics and its
# scatter -- so its widget legs exist only under X and self-skip without one.
# Measured 2026-09-14 from the `RESULT:` line: **78 checks headless, 156 on the
# dev display**. The headless arm is not redundant: sections ST EX RD are where
# §11c's ARITHMETIC is falsified (the sample sigma against the population one,
# a `-` against a zero, `1k` against `string is double`), section RR drives the
# runner through a `/bin/sh` stand-in, and section EE starts a real simulator on
# BOTH binaries on BOTH arms.
# ⚠ AND IT IS THE FOURTH SUITE IN `hcases` THAT REALLY STARTS A SIMULATOR, ON
# BOTH BINARIES. Its section EE runs a three-point resistive-divider campaign on
# apt 45.2 AND on the fork and checks the measurement column against PHYSICS --
# v(out) = 1k/(rtop+1k), so 0.5 / 0.25 / 0.1 -- and then checks the panel's mean,
# sigma, median, histogram and yield against THAT column rather than a fixture.
# A binary that is not there SKIPS with its path printed.
#
# ⚠ AND THE DISPLAY ARM IS WHERE THE CANVAS IS, AGAIN AND MORE SO: the histogram
# and the scatter are the first canvases ASE-L has ever drawn, and `--nogui` has
# no canvas at all. Row GT5 is the one that measures them being THEMED, which is
# a defect a headless arm cannot see and which a `_theme_widget` with no `Canvas`
# arm shipped until this suite existed.
#
# ⚠ `test_ase_trnoise_gui_1467` IS IN **BOTH** LISTS, FOR 1460's AND 1464's
# REASON. Stage 13 task 2 is the SURFACE -- the noise section on the Tran form,
# its Add control, its live readouts, verdicts and seed sentence -- so its widget
# legs exist only under X and self-skip without one: **19 checks headless, 63 on
# the dev display**, measured 2026-09-15. The headless arm is not redundant:
# sections NQ NK NN NO NS NR NZ NC are where the offer is falsified against the
# check the run applies, where the file-size input is read from a header, and
# where the window is linted for simulator words. ⚠ AND ITS SECTION EE STARTS
# BOTH REAL SIMULATORS ON THE DISPLAY ARM ONLY: it types noise into the form,
# presses OK, renders the deck, runs it on apt 45.2 AND the fork, and returns to
# the form to check its file-size estimate against the file that run wrote.
#
# ⚠ `test_snprintf_fmt_1608` IS IN `hcases` ONLY, AND NOTHING IN IT NEEDS A DISPLAY.
# Issue 1608: FIVE my_snprintf() call sites passed USER DATA AS THE FORMAT STRING --
# four `font=` attributes in svgdraw.c (out of a .sch or .sym FILE, or out of the Tcl
# variable `svg_font_name`) and xinit.c's `--rcfile` argument -- so `xschem print svg`
# on a stranger's schematic was enough, HEADLESS, with no display and no Tcl
# evaluation. `font=%nd` printed `*** %n in writable segments detected ***` and exited
# 134: an ATTEMPTED ARBITRARY WRITE whose only obstacle was glibc's PRINTF_FORTIFY,
# which is libc hardening on one platform and not a property of this code. Bounding the
# formatter does NOT close that -- `%nd` is three characters producing no output -- so
# the fix is the `"%s"` form at the five sites, one row each (F1-F4, F4b, F6-F8; F5,
# F9 and F11 are controls), plus a spec whitelist, a digit-run cap and an off-by-one repair
# inside my_snprintf() itself, and ONE OUTPUT-NEUTRALITY GUARD in svgdraw.c: after the
# `"%s"` fix a `font=` value too long for svg_font_family's char[80] arrives EMPTY rather
# than being left out of the buffer, so the exporter emitted `style="font-family:;"` --
# an invalid CSS declaration -- where 91bb1bd7 emitted no attribute at all. F10, F10b and
# F11 fence that: measured against a from-scratch build of 91bb1bd7 over `font=` runs of
# 78, 79, 80, 81 and 2000 characters on both SVG doors, the exports are byte-identical
# for every value containing no `%`.
# WHY `hcases` AND NOT `dcases`: every export is done by a SPAWNED `--nogui` child, no
# row creates a widget, and section G does not run xschem at all -- it compiles the
# tree's own src/util.c with the build's own CFLAGS against link stubs and calls
# my_snprintf() DIRECTLY, one fork per case, so a fortify abort is a recorded outcome
# instead of the end of the run. MEASURED 2026-09-26 on three arms -- `--nogui` with
# DISPLAY unset, the dev display `:99` via `devdisplay.sh exec`, and a private Xvfb
# with no dev display reachable: `RESULT: ALL PASS (37 checks)` on all three, same
# count, and ZERO `skip:` lines on all three, so this suite adds one case and no skip.
# A box with no gcc or no `CFLAGS=` line in the generated Makefile.conf skips the G/W/P
# rows as one lowercase `skip:` line and S3 as a second, and runs only section F, S1,
# S2 and X1.
# (28 checks as first landed, then 33, then 34, now 37, because THREE independent sabotage crews
# in a row found guards that reddened NOTHING. Round one found four -- the spec gate in
# the `p` arm, GUARD 3's digit-run cap, the (D) refusal's NUL write and
# svg_draw_symbol()'s `svg_font_name` site -- plus five shipped source comments citing
# rows that do not exist; those are F4b, G12, G13, G14 and X1, the last of which scans
# src/ for every citation of this suite's rows and asserts the cited row EXISTS. Round
# two found a fifth: the `if(!refuse)` WRAPPER round the strncpy inside my_snprintf,
# which is the half of the fix that stops the out-of-bounds write rather than the half
# that shortens the result. Removed in the `p` or the g/e/f arm alone, every row stayed
# green while 51- and 60-character specs died `*** buffer overflow detected ***`. That
# is G15. Round three added F10, F10b and F11 for the output-neutrality guard above --
# and found that the guard TOOK F4's AND F4b's SABOTAGE OBSERVABLE AWAY: their reverted
# shape was that same empty attribute, so with only a real site reverted the suite came
# back `3 FAILED (31 passed)` with F4 GREEN and the three reds W1, P1 and X1, none of
# which runs the binary. Both fixtures now carry a literal prefix (`Zz%-2000d`) so the
# refusal produces a NON-EMPTY wrong family, and both redden again.
# ⚠ DO NOT CHECK THIS SUITE AGAINST A CHECK COUNT WRITTEN DOWN ANYWHERE: it has
# moved in every round so far and the suite prints both totals on every run.
# receipts/C2-close-gaps.md, C2v-audit.md, C3-final.md, C4-output-neutral.md.)
## `headless/test_lib_dialog_wayout_0999` IS IN BOTH LISTS, and the shape was
## MEASURED rather than reasoned: both arms were captured exactly as the two loops
## below capture them (`env -u DISPLAY ... --nogui` and `devdisplay.sh exec ...`) and
## scored with `banner_complete` SOURCED from tests/banner_rule.tcl, which gave 1 on
## each and `regression_case_failed` 0 on each -- so neither entry is a standing red.
## Both arms are load-bearing and neither subsumes the other. The counted arm runs the
## derivation band, which asks the interpreter which `libmgr::` procs park in a
## command-position wait and then requires every one of them to install a close-button
## way out, so a prompt added later without one reddens the gate's counted arm with
## nobody editing a list. The display arm is the only place the behaviour itself can be
## seen: it opens each derived prompt for real, destroys its toplevel without answering
## it, and asks whether the press came back -- which under `--nogui` cannot run at all,
## because Tk is not loaded and the band self-skips. Issue 0999.
## `headless/test_ase_window` IS IN BOTH LISTS, registered in the commit after the
## one that gave it the plot-destination fences (rows PD1-PD6) and the strip-tooltip
## rows (W1s*) -- which until then gated nothing, since the suite was in neither list.
## The shape was MEASURED: both arms were captured exactly as the two loops capture
## them and scored with `banner_complete` SOURCED from tests/banner_rule.tcl, giving 1
## and `regression_case_failed` 0 on each. Both arms measure: the counted arm runs the
## suite's model, run and lint bands (ISO/H/P/RD/L/R rows), and the display arm is the
## only place the window bands -- PD*, W1s*, the dark-theme and UX rows -- can run,
## since under --nogui they self-skip behind lines that do not start `skip:`, so the
## headless entry adds nothing to `skips=`. It sources scratch.tcl, so the in-suite
## watchdog bounds its event-loop waits (row W20h of test_suite_watchdog_1403).
## ISSUE 1919: THE LAST BLOCK OF THIS LIST, from test_apply_hilight_log on, is the
## display arm of the registration described above `set hcases`. This arm passes
## --logdir, so it is the only place the suites whose witness is the action log
## can run (test_netlist_log, test_selflog_output, test_ase_log_seam_0207,
## test_apply_hilight_log, test_perform_action_undo and test_perform_action_redo);
## each of those says `RESULT: SKIP` on the other arm and is not listed there.
## THE ENTRIES AFTER test_waves_gate are of that issue's second pass:
## test_placement_preview_doors (see above `set hcases`) and
## test_paste_modify_flag_0244, which was in `hcases` alone for the same reason.
## On this arm their dialog rows go through the real dialog and its Cancel.
set dcases [list "headless/test_op_annot" "headless/test_annot_show_menu" \
                 "headless/test_check_and_save" \
                 "headless/test_toggle_case" \
                 "headless/test_annot_stale_0684" \
                 "headless/test_annot_blank_cause_0909" \
                 "headless/test_annot_declutter_1244" \
                 "headless/test_unworked_text_said_1972" \
                 "headless/test_lib_new_path_guards_0799" \
                 "headless/test_lib_dialog_wayout_0999" \
                 "headless/test_ase_simdlg_0937" \
                 "headless/test_ase_design_window_ro_1761" \
                 "headless/test_ase_bar_session_sim_1762" \
                 "headless/test_ase_save_browse_1763" \
                 "headless/test_ase_run_key_1764" \
                 "headless/test_ase_replace_keeps_1765" \
                 "headless/test_wave_reload_1766" \
                 "headless/test_wave_overlay_latest_1780" \
                 "headless/test_wave_undo_view_1781" \
                 "headless/test_ase_rundir_1704" \
                 "headless/test_ase_saved_results_1705" \
                 "headless/test_ase_optsheet_1441" \
                 "headless/test_ase_conv_gui_1460" \
                 "headless/test_ase_netlist_display" \
                 "headless/test_prop_form_readonly" \
                 "headless/test_device_limits" \
                 "headless/test_sky130_res_series" \
                 "headless/test_sky130_geometry_guards" \
                 "headless/test_prop_form_name_scope_1789" \
                 "headless/test_workarea_launch_sheet_1900" \
                 "headless/test_ase_campaign_gui_1464" \
                 "headless/test_ase_trnoise_gui_1467" \
                 "headless/test_ase_simwin_variant_1471" \
                 "headless/test_input_line_inject_1352" \
                 "headless/test_preview_name_inject_1601" \
                 "headless/test_generator_paren_1604" \
                 "headless/test_headless_guards_xarm_1492" \
                 "headless/test_wave_sigbrowser_panes" \
                 "headless/test_wave_viewer" \
                 "headless/test_replay_door_1619" \
                 "headless/test_select_log_1620" \
                 "headless/test_add_wire_label" \
                 "headless/test_dblclick_connected_grow" \
                 "headless/test_select_same_net_by_label" \
                 "headless/test_calc_skeleton" \
                 "headless/test_calc_widgets" \
                 "headless/test_calc_buffer" \
                 "headless/test_calc_plot" \
                 "headless/test_calc_pick" \
                 "headless/test_calc_refusal_ciw" \
                 "headless/test_calc_engnum" \
                 "headless/test_calc_arg_keys" \
                 "headless/test_calc_stack_gestures" \
                 "headless/test_calc_quotes" \
                 "headless/test_calc_analysis_tokens" \
                 "headless/test_ase_outputs_tabs" \
                 "headless/test_ase_meas_in_measures_1768" \
                 "headless/test_ase_interact" \
                 "headless/test_ase_plot_outputs" \
                 "headless/test_ase_persist" \
                 "headless/test_fluid_editing" \
                 "headless/test_wave_grid" \
                 "headless/test_wave_ac_axes" \
                 "headless/test_wave_axis_menu" \
                 "headless/test_del_negative_arg" \
                 "headless/test_wave_crossdb_trace" \
                 "headless/test_wave_add_graph_undo" \
                 "headless/test_viewjob_silence" \
                 "headless/test_wave_trace_menu" \
                 "headless/test_wave_tabs" \
                 "headless/test_ase_window" \
                 "headless/test_hover_highlight" \
                 "headless/test_rdw_help" \
                 "headless/test_cadence_q_scope" \
                 "headless/test_ase_dc_param_sweep" \
                  "headless/test_wave_subwindows" \
                  "headless/test_drag_abort_backup_1716" \
                  "headless/test_obj_pos_bounds_1719" \
                  "headless/test_close_other_window_1720" \
                  "headless/test_undo_dir_fail_1725" \
                  "headless/test_selection_look_pixels" \
                  "headless/test_selection_dim_1769" \
                  "headless/test_grid_toggle_sel_gc" \
                  "headless/test_startup_quiz" \
                  "headless/test_copy_form" \
                  "headless/test_pin_marker_1724" \
                  "headless/test_cmdmode_0201" \
                  "headless/test_cmdmode_descend_0201" \
                  "headless/test_sod_pick_no_select_0204" \
                  "headless/test_sod_rect_1902" \
                  "headless/test_sod_take_back_1903" \
                  "headless/test_select_label_text_1904" \
                  "headless/test_sod_colours_1906" \
                  "headless/test_sod_rect_toggle_1907" \
                  "headless/test_ase_find_var_1909" \
                  "headless/test_walk_keeps_file_time_1913" \
                  "headless/test_mem_undo_header_1914" \
                  "headless/test_wave_wheel_axis_1910" \
                  "headless/test_walks_leave_window_1916" \
                  "headless/test_wave_zoom_steps_1917" \
                  "headless/test_own_hilight_stays_1918" \
                  "headless/test_ase_plot" \
                  "headless/test_rdw_keys_1245" \
                  "headless/test_ase_terminal_pick_1724" \
                  "headless/test_ase_sod_saved_marks_1901" \
                  "headless/test_ase_plot_difference_1727" \
                  "headless/test_wave_expr_reattach_1734" \
                  "headless/test_ase_pane_dividers_1737" \
                  "headless/test_libmgr_raise_1738" \
                  "headless/test_wire_drag_junction_1740" \
                  "headless/test_opa_window" \
                  "headless/test_fluid_capture_1817" \
                  "headless/test_move_floating_pin_1819" \
                  "headless/test_move_landing_1822_1824" \
                  "headless/test_move_rail_tail_1825" \
                 "headless/test_apply_hilight_log" \
                 "headless/test_ase_bus_bits_0159" \
                 "headless/test_ase_cosim" \
                 "headless/test_ase_current_repair" \
                 "headless/test_ase_dirty" \
                 "headless/test_ase_final" \
                 "headless/test_ase_final_gf180" \
                 "headless/test_ase_hier_pick_0161" \
                 "headless/test_ase_hier_plot_0168" \
                 "headless/test_ase_launch" \
                 "headless/test_ase_locked_wire_pick_0160" \
                 "headless/test_ase_log_seam_0207" \
                 "headless/test_ase_print_bracket_0167" \
                 "headless/test_ase_result_case" \
                 "headless/test_ase_savestate_adopt" \
                 "headless/test_ase_simchoice_1395" \
                 "headless/test_ase_sod_case" \
                 "headless/test_ase_unnamed_net" \
                 "headless/test_ase_view" \
                 "headless/test_gf180_ase_defaults" \
                 "headless/test_graph_box_zoom_xy" \
                 "headless/test_hilight_case_senders" \
                 "headless/test_key_graph_context" \
                 "headless/test_netlist_log" \
                 "headless/test_perform_action_redo" \
                 "headless/test_perform_action_undo" \
                 "headless/test_raw_case_mode" \
                 "headless/test_raw_read_failure_0306" \
                 "headless/test_results_dialog" \
                 "headless/test_results_select" \
                 "headless/test_scripted_shape_undo" \
                 "headless/test_selflog_output" \
                 "headless/test_undo_link_symbols" \
                 "headless/test_undo_selection" \
                 "headless/test_wave_axis_zoom" \
                 "headless/test_wave_casemode" \
                 "headless/test_wave_clear_all" \
                 "headless/test_wave_cursor_crossdb" \
                 "headless/test_wave_drag_preview" \
                 "headless/test_wave_empty_strips" \
                 "headless/test_wave_hilight" \
                 "headless/test_wave_legend" \
                 "headless/test_wave_modes" \
                 "headless/test_wave_sigbrowser_0312" \
                 "headless/test_wave_sigbrowser_0315" \
                 "headless/test_wave_sigbrowser_0318" \
                 "headless/test_wave_sigbrowser_0319" \
                 "headless/test_wave_sigbrowser_2pane" \
                 "headless/test_wave_sigbrowser_digital" \
                 "headless/test_wave_sigbrowser_i11" \
                 "headless/test_wave_sigbrowser_i12" \
                 "headless/test_wave_sigbrowser_i1315" \
                 "headless/test_wave_sigbrowser_i14" \
                 "headless/test_wave_sigbrowser_keys" \
                 "headless/test_wave_sigbrowser_sea" \
                 "headless/test_wave_sigsearch" \
                 "headless/test_wave_snap" \
                 "headless/test_wave_split_strip" \
                 "headless/test_wave_viewer_geometry" \
                 "headless/test_waves_gate" \
                 "headless/test_placement_preview_doors" \
                 "headless/test_paste_modify_flag_0244" \
                 "headless/test_op_dump_altshow" \
                 "headless/test_ase_real_sim_1920" \
                 "headless/test_ase_campaign_relative_include_1929" \
                 "headless/test_wave_fit_zoom_undo_1922" \
                 "headless/test_wave_axes_dialog_1927" \
                 "headless/test_wave_split_keeps_axis_kind_1942" \
                 "headless/test_wave_empty_strip_and_undo_1945" \
                 "headless/test_wave_axis_undo_and_follow_1971" \
                 "headless/test_ase_number_reader_decimal_1931" \
                 "headless/test_ase_number_readers_1941" \
                 "headless/test_ase_cosim_sentence_and_tran_wrap_1949" \
                 "headless/test_netlist_keeps_selection_1923" \
                 "headless/test_ase_dialogs" \
                 "headless/test_netlist_holds_window_1924" \
                 "headless/test_op_save_walk_keeps_mode_1926" \
                 "headless/test_op_values_stay_on_way_up_1953" \
                 "headless/test_already_open_question_1954" \
                 "headless/test_block_beside_bench_question_1961" \
                 "headless/test_op_values_marked_after_edit_1962" \
                 "headless/test_ase_form_buttons_in_view_1925" \
                 "headless/test_ase_campaign_tick_needs_axis_1928" \
                 "headless/test_ase_netlist_in_block_unsaved_1935" \
                 "headless/test_walk_keeps_unsaved_edit_1936" \
                 "headless/test_ase_netlist_refused_in_edited_block_1937" \
                 "headless/test_edited_sheets_say_it_1950" \
                 "headless/test_run_says_stale_netlist_1969" \
                 "headless/test_notice_in_log_and_status_field_1970" \
                 "headless/test_ase_op_cards_on_edited_bench_1938" \
                 "headless/test_descend_refused_without_autosave_1951" \
                 "headless/test_autosave_write_checked_1952" \
                 "headless/test_in_hand_not_written_at_the_way_down_1956" \
                 "headless/test_ase_way_home_is_asked_1957" \
                 "headless/test_autosave_written_beside_and_renamed_1958" \
                 "headless/test_file_doors_ask_1959" \
                 "headless/test_save_unwritable_says_1960" \
                 "headless/test_ase_run_campaign_checks_1932" \
                 "headless/test_ase_campaign_while_running_1939" \
                 "headless/test_ase_campaign_says_why_1947" \
                 "headless/test_ase_recreate_own_window_1933" \
                 "headless/test_ase_wheel_over_dropdown_1934" \
                 "headless/test_ase_campaign_form_follows_1940" \
                 "headless/test_window_opens_inside_screen_1955" \
                 "headless/test_ase_status_bar_says_it_1948" \
                 "headless/test_ase_run_writes_and_deletes_1968" \
                 "headless/test_ase_campaign_stop_and_front_1946" \
                 "headless/test_ase_campaign_stop_entries_1965" \
                 "headless/test_ase_campaign_form_and_close_1966" \
                 "headless/test_ase_campaign_supply_line_1967" \
                 "headless/test_wait_marks_same_window_1963" \
                 "headless/test_ase_stopped_run_and_exit_1964" \
                 "headless/test_more_sentences_in_status_line_1988" \
                 "headless/test_ase_campaign_rerun_running_dash_1985" \
                 "headless/test_way_down_refused_stays_1982" \
                 "headless/test_ase_way_home_three_doors_1983" \
                 "headless/test_quit_asks_first_1978" \
                 "headless/test_ase_run_asks_at_close_1979" \
                 "headless/test_discard_removes_autosave_1980" \
                 "headless/test_alt2_new_tab_and_menu_keys_1981" \
                 "headless/test_ase_run_says_no_netlist_1984" \
                 "headless/test_netlist_unworked_line_said_1989" \
                 "headless/test_undo_snapshot_checked_1973" \
                 "headless/test_save_written_beside_and_renamed_1974" \
                 "headless/test_other_writes_say_it_1975" \
                 "headless/test_wave_follow_at_reload_1987" \
                 "headless/test_phase_rows_plot_1986" \
                 "headless/test_click_leaves_nothing_1976" \
                 "headless/test_given_up_leaves_no_step_1977" \
                 "headless/test_doors_count_places_first_2000" \
                 "headless/test_full_tab_row_can_be_reached_2001" \
                 "headless/test_last_tab_close_empties_undo_2002" \
                 "headless/test_undo_kept_across_a_look_2008" \
                 "headless/test_close_button_quits_1997" \
                 "headless/test_quit_asks_again_1998" \
                 "headless/test_ase_rerun_point_empty_folder_2016" \
                 "headless/test_ase_rerun_point_keeps_rows_2017" \
                 "headless/test_ase_rerun_point_bench_words_2018" \
                 "headless/test_paste_in_hand_writes_nothing_2005" \
                 "headless/test_text_placed_alone_2006" \
                 "headless/test_u_steps_a_wire_run_2007" \
                 "headless/test_ase_plot_row_cure_2023" \
                 "headless/test_wave_noise_log_x_2024" \
                 "headless/test_wave_made_strip_x_2027" \
                 "headless/test_level_file_of_another_session_1999" \
                 "headless/test_menu_keys_follow_table_2003" \
                 "headless/test_export_view_and_selection_2004" \
                 "headless/test_autosave_mode_and_new_hidden_file_1990" \
                 "headless/test_save_as_removes_old_autosave_1991" \
                 "headless/test_autosave_sentence_names_the_cause_1992" \
                 "headless/test_xschem_save_answers_1993" \
                 "headless/test_netlist_lacks_said_at_run_end_2011" \
                 "headless/test_netlist_device_line_said_2012" \
                 "headless/test_ase_run_key_minimized_ciw_2013" \
                 "headless/test_ase_log_last_line_names_the_door_2014" \
                 "headless/test_ase_delete_gone_result_2015" \
                 "headless/test_way_down_form_and_attribute_2009" \
                 "headless/test_way_down_not_a_schematic_2010" \
                 "headless/test_doors_ask_before_sheet_goes_1994" \
                 "headless/test_unreadable_file_is_not_loaded_1995" \
                 "headless/test_in_hand_given_up_when_sheet_replaced_1996" \
                 "headless/test_typed_reload_and_clear_ask_2029" \
                 "headless/test_typed_load_unreadable_refused_2030" \
                 "headless/test_clear_empties_undo_2031" \
                 "headless/test_ac_sum_of_magnitudes_2019" \
                 "headless/test_ac_real_difference_2043" \
                 "headless/test_row_legend_and_value_cell_2020" \
                 "headless/test_reload_row_with_no_curve_2021" \
                 "headless/test_phase_own_strip_2022" \
                 "headless/test_netlist_or_save_gives_up_a_move_2028" \
                 "headless/test_netlist_block_definition_said_2091" \
                 "headless/test_netlist_value_question_mark_said_2092" \
                 "headless/test_generator_name_no_tail_2093" \
                 "headless/test_tab_way_up_shows_own_bench_2040" \
                 "headless/test_two_spellings_one_file_2041" \
                 "headless/test_way_up_short_form_2042" \
                 "headless/test_u_gives_up_a_line_or_a_shape_2045" \
                 "headless/test_pin_names_stay_on_a_symbol_sheet_2046" \
                 "headless/test_close_button_tab_asks_2050" \
                 "headless/test_quit_second_press_2051" \
                 "headless/test_session_asked_again_2052" \
                 "headless/test_ask_save_file_gone_2053" \
                 "headless/test_simulate_stop_line_2054" \
                 "headless/test_refusal_before_already_open_2075" \
                 "headless/test_one_set_of_words_second_tab_2076" \
                 "headless/test_block_tab_closes_without_a_word_2077" \
                 "headless/test_undo_kept_when_block_is_as_it_was_2047" \
                 "headless/test_u_says_why_after_a_way_up_2048" \
                 "headless/test_in_hand_costs_one_step_2049" \
                 "headless/test_yes_on_never_saved_sheet_opens_save_as_2032" \
                 "headless/test_readonly_mark_changes_only_when_asked_2033" \
                 "headless/test_ask_save_key_pressed_afresh_2035" \
                 "headless/test_save_looks_at_the_name_once_more_2036" \
                 "headless/test_unit_own_strip_2071" \
                 "headless/test_append_plot_undo_2072" \
                 "headless/test_wave_log_strip_own_x_2073" \
                 "headless/test_ase_param_row_handover_2074" \
                 "headless/test_wave_sharedx_user_strip_2082" \
                 "headless/test_wave_typed_x_kept_2083" \
                 "headless/test_wave_y_zoom_at_follow_2084" \
                 "headless/test_wave_undo_follows_view_2085" \
                 "headless/test_wave_undo_row_rule_2086" \
                 "headless/test_key_mark_own_window_2078" \
                 "headless/test_status_label_follows_tab_2079" \
                 "headless/test_run_end_keeps_tab_in_view_2080" \
                 "headless/test_run_end_back_to_pointer_window_2081" \
                 "headless/test_one_level_netlist_says_it_2094" \
                 "headless/test_ase_save_device_current_2095" \
                 "headless/test_descend_form_marks_refused_file_2037" \
                 "headless/test_short_form_after_yes_2038" \
                 "headless/test_walks_stay_on_the_sheet_2039" \
                 "headless/test_ase_run_key_refused_keyboard_2068" \
                 "headless/test_ase_results_box_over_dialog_2069" \
                 "headless/test_ase_saved_folder_unreadable_2070" \
                 "headless/test_wave_is_empty_names_saved_2063" \
                 "headless/test_wave_other_doors_no_curve_2064" \
                 "headless/test_wave_one_point_said_2065" \
                 "headless/test_wave_legend_cut_signal_2066" \
                 "headless/test_ase_row_other_kind_cause_2067" \
                 "headless/test_ase_campaign_axis_any_name_2055" \
                 "headless/test_ase_campaign_meas_meaning_2056" \
                 "headless/test_ase_campaign_point_folder_sentence_2057" \
                 "headless/test_ase_campaign_nostart_ase_once_2058" \
                 "headless/test_two_menu_texts_name_their_own_key_2059" \
                 "headless/test_png_pdf_export_no_folder_said_2060" \
                 "headless/test_simulate_no_terminal_said_2061" \
                 "headless/test_setprop_not_taken_said_2062" \
                 "headless/test_ase_campres_above_form_after_point_2087" \
                 "headless/test_ase_campres_other_window_after_campaign_2088" \
                 "headless/test_ase_recreate_names_the_bench_2089" \
                 "headless/test_ase_way_home_words_come_down_2090" \
                 "headless/test_save_asks_after_another_tabs_save_2096" \
                 "headless/test_no_save_over_an_unread_change_2453" \
                 "headless/test_move_given_up_at_quit_and_way_up_2113" \
                 "headless/test_wire_or_line_begun_given_up_at_way_up_2114" \
                 "headless/test_wire_and_line_give_each_other_up_2115" \
                 "headless/test_way_up_answered_after_another_tab_2116" \
                 "headless/test_edit_beside_other_tabs_file_2099" \
                 "headless/test_clear_leaves_other_tabs_autosave_2100" \
                 "headless/test_way_up_short_form_says_tab_2102" \
                 "headless/test_way_down_while_a_point_runs_2103" \
                 "headless/test_quit_names_the_tab_2104" \
                 "headless/test_tab_close_under_quit_form_2105" \
                 "headless/test_quit_without_display_2106" \
                 "headless/test_close_entries_follow_ctrl_w_2107" \
                 "headless/test_close_window_restores_prev_tab" \
                 "headless/test_raw_noise_read_2146" \
                 "headless/test_plot_no_row_cells_2137" \
                 "headless/test_tab_back_rows_rule_2138" \
                 "headless/test_reload_selected_gone_2139" \
                 "headless/test_replace_plot_step_2140" \
                 "headless/test_run_keyboard_stays_2121" \
                 "headless/test_netlist_last_token_wrapper_2149" \
                 "headless/test_verilog_generator_name_2150" \
                 "headless/test_way_down_of_a_tab_that_only_carried_2097" \
                 "headless/test_no_at_a_save_writes_autosave_2098" \
                 "headless/test_run_from_session_keeps_windows_2122" \
                 "headless/test_ciw_names_waveforms_window_2123" \
                 "headless/test_typed_line_echo_names_its_sheet_2379" \
                 "headless/test_run_key_answers_busy_2124" \
                 "headless/test_run_key_log_line_2125" \
                 "headless/test_thing_in_hand_given_up_by_u_2117" \
                 "headless/test_undo_kept_across_ase_trip_2118" \
                 "headless/test_own_schematic_taken_is_logged_2119" \
                 "headless/test_results_select_is_logged_2120" \
                 "headless/test_open_asks_already_open_once_2109" \
                 "headless/test_door_refuses_while_another_command_waits_2110" \
                 "headless/test_descend_command_says_why_when_busy_2111" \
                 "headless/test_typed_load_new_window_unreadable_2112" \
                 "headless/test_calc_meas_expr_arg_2145" \
                 "headless/test_noise_run_plots_2147" \
                 "headless/test_ase_notice_asked_at_netlist_2126" \
                 "headless/test_ase_way_home_sentence_comes_down_2127" \
                 "headless/test_ase_load_reads_unchanged_2128" \
                 "headless/test_ase_bus_save_says_it_2129" \
                 "headless/test_ase_campres_picks_apart_2134" \
                 "headless/test_ase_campres_dash_count_2135" \
                 "headless/test_ase_meas_name_like_net_2136" \
                 "headless/test_ase_state_boxes_over_window_2130" \
                 "headless/test_ase_delete_box_names_result_2131" \
                 "headless/test_ase_delete_overwrite_boxes_start_on_cancel_2132" \
                 "headless/test_ase_campres_second_beside_first_2133" \
                 "headless/test_wave_zoom_other_scale_2141" \
                 "headless/test_wave_axes_form_strip_2142" \
                 "headless/test_count_ceiling_2153" \
                 "headless/test_count_correction_said_2154" \
                 "headless/test_noise_other_doors_2148" \
                 "headless/test_form_frame_in_view_2155" \
                 "headless/test_info_window_in_view_2156" \
                 "headless/test_export_names_say_nothing_written_2157" \
                 "headless/test_export_that_writes_takes_line_away_2158" \
                 "headless/test_terminal_doors_no_terminal_said_2159" \
                 "headless/test_working_folder_put_back_2160" \
                 "headless/test_netlist_reads_changed_symbols_2151" \
                 "headless/test_hier_instances_lib_test_keeps_path_2152" \
                 "headless/test_wave_keep_selected_2161" \
                 "headless/test_calc_number_token_2163" \
                 "headless/test_ravg_negative_window_2164" \
                 "headless/test_ase_meas_behind_net_dash_2179" \
                 "headless/test_ase_meas_behind_net_deck_2179" \
                 "headless/test_ase_meas_note_anew_2180" \
                 "headless/test_ase_rerun_front_row_keeps_2181" \
                 "headless/test_ase_campaign_table_unwritable_2182" \
                 "headless/test_action_pos_2162" \
                 "headless/test_exit_without_display_keeps_autosave_2173" \
                 "headless/test_refusal_line_comes_down_2174" \
                 "headless/test_ase_trip_home_takes_its_sheet_2177" \
                 "headless/test_u_says_why_after_ase_trip_2178" \
                 "headless/test_replayed_form_line_keeps_cell_2168" \
                 "headless/test_replayed_quit_line_asks_2169" \
                 "headless/test_ase_tip_wraps_2183" \
                 "headless/test_ase_bracket_device_says_it_2184" \
                 "headless/test_ase_choose_applies_all_2185" \
                 "headless/test_ase_boxes_return_on_focus_2186" \
                 "headless/test_form_stays_other_tab_2165" \
                 "headless/test_second_door_form_up_2166" \
                 "headless/test_door_refuses_while_form_holds_typed_2170" \
                 "headless/test_new_tab_door_writes_its_line_2171" \
                 "headless/test_way_down_busy_other_reason_2172" \
                 "headless/test_flat_netlist_param_scan_2175" \
                 "headless/test_netlist_sheet_takes_cell_symbol_2176" \
                 "headless/test_start_line_png_svg_end_2189" \
                 "headless/test_start_line_print_exit_code_2190" \
                 "headless/test_file_dialog_tilde_names_2191" \
                 "headless/test_wave_wheel_two_scales_2187" \
                 "headless/test_plot_selected_gone_2188" \
                 "headless/test_limits_line_in_form_2167" \
                 "headless/test_ase_join_run_bars_forms_2188" \
                 "headless/test_hover_pin_release_2223" \
                 "headless/test_escape_gives_up_a_started_line_2193" \
                 "headless/test_log_pickup_and_clicks_2225" \
                 "headless/test_given_up_doors_leave_comment_2192" \
                 "headless/test_close_schematic_ok_writes_discard_line_2231" \
                 "headless/test_log_lines_replay_as_the_session_went_2232" \
                 "headless/test_replay_says_refused_run_lines_2195" \
                 "headless/test_replay_chooser_lists_session_logs_2196" \
                 "headless/test_replayed_quit_box_takes_keyboard_2227" \
                 "headless/test_typed_replay_asks_at_quit_line_2229" \
                 "headless/test_replay_door_says_chooser_error_2230" \
                 "headless/test_session_ending_in_replay_writes_line_2233" \
                 "headless/test_escape_move_then_polygon_2205" \
                 "headless/test_resting_command_not_in_progress_2206" \
                 "headless/test_save_note_names_the_tab_2197" \
                 "headless/test_whole_sentence_says_tab_2198" \
                 "headless/test_ctrl_w_asks_while_bench_runs_2200" \
                 "headless/test_wave_delete_keeps_windows_2221" \
                 "headless/test_wave_clear_all_undo_2222" \
                 "headless/test_ase_viewer_keys_2220" \
                 "headless/test_plot_join_keeps_keyboard_2336" \
                 "headless/test_replayed_form_line_finds_by_name_2228" \
                 "headless/test_descend_line_names_view_and_copy_2234" \
                 "headless/test_rdw_seam_1245" \
                 "headless/test_descend_doors_1228" \
                 "headless/test_shape_draw_gate" \
                 "headless/test_calc_device_param_window_2209" \
                 "headless/test_ase_meas_tab_follows_v_2235" \
                 "headless/test_count_word_own_count_2201" \
                 "headless/test_form_after_prev_next_2202" \
                 "headless/test_field_area_follows_screen_2203" \
                 "headless/test_all_selected_says_2226" \
                 "headless/test_cleanup_names_count_above_ceiling_2204" \
                 "headless/test_terminal_setting_unread_says_one_sentence_2215" \
                 "headless/test_terminal_several_words_and_end_step_2216" \
                 "headless/test_start_line_three_things_2238" \
                 "headless/test_ase_run_entries_write_run_line_2194" \
                 "headless/test_ase_netlist_doors_keep_windows_2213" \
                 "headless/test_noise_under_klu_is_a_caution_2214" \
                 "headless/test_arm_need_2239" \
                 "headless/test_hi_descend" \
                 "headless/test_op_param_store_1245" \
                 "headless/test_select_at" \
                 "headless/test_action_log_dispatch" \
                 "headless/test_gesture_end_log" \
                 "headless/test_context_menu_log" \
                 "headless/test_snap_bindkeys" \
                 "headless/test_readonly_action_dispatch" \
                 "headless/test_multi_window" \
                 "headless/test_cadence_drag" \
                 "headless/test_wire_vertex_grab" \
                 "headless/test_load_window_routing" \
                 "headless/test_calc_selector_names" \
                 "headless/test_ase_core" \
                 "headless/test_replay_door_asks_once_over_unsaved_work_2240" \
                 "headless/test_wave_pan_line_axes_form_2207" \
                 "headless/test_noise_spectra_log_y_2208" \
                 "headless/test_dp_noted_noise_agrees_2210" \
                 "headless/test_short_forms_go_at_run_start_2211" \
                 "headless/test_sel_away_short_form_2236" \
                 "headless/test_log_ends_as_session_2241" \
                 "headless/test_wire_end_click_selects_its_wire_2237" \
                 "headless/test_execute_tcl_dialog_one_press_at_a_time_2267" \
                 "headless/test_tall_question_box_scrolls_2269" \
                 "headless/test_ase_global_options_2283" \
                 "headless/test_pins_size_keys_2284" \
                 "headless/test_wave_emptied_undo_plot_2270" \
                 "headless/test_wave_emptied_zoom_door_2271" \
                 "headless/test_form_stays_above_2272" \
                 "headless/test_opa_mismatch_sigma_2282" \
                 "headless/test_draw_key_gives_up_a_move_2259" \
                 "headless/test_delete_gives_up_a_placement_2260" \
                 "headless/test_polygon_below_three_points_2261" \
                 "headless/test_text_after_stretch_key_twice_2262" \
                 "headless/test_stretch_wait_given_up_2285" \
                 "headless/test_paste_gives_up_a_move_2286" \
                 "headless/test_ctrl_press_line_2249" \
                 "headless/test_click_line_pick_distance_2250" \
                 "headless/test_rectangle_line_2251" \
                 "headless/test_own_deselect_line_2278" \
                 "headless/test_flat_netlist_lib_line_keeps_path_2248" \
                 "headless/test_ase_load_and_rundir_write_answer_2257" \
                 "headless/test_ase_kept_state_named_in_log_2258" \
                 "headless/test_ase_replay_starts_no_simulation_2257" \
                 "headless/test_ase_results_save_select_write_answer_2257" \
                 "headless/test_wave_emptied_fit_y_2279" \
                 "headless/test_tab_line_that_makes_none_stops_replay_2252" \
                 "headless/test_way_down_that_stays_stops_replay_2253" \
                 "headless/test_log_writes_name_once_2254" \
                 "headless/test_stopped_form_line_sentence_2255" \
                 "headless/test_tab_bar_doors_write_their_lines_2292" \
                 "headless/test_three_door_lines_replay_as_the_session_2293" \
                 "headless/test_replay_door_writes_its_file_2294" \
                 "headless/test_typed_load_of_two_files_logs_both_2295" \
                 "headless/test_typed_line_keeps_commands_after_a_door_2296" \
                 "headless/test_replayed_second_view_asks_2297" \
                 "headless/test_replay_holds_editor_simulate_and_netlist_2298" \
                 "headless/test_replay_end_sentence_names_each_kind_2299" \
                 "headless/test_other_form_door_says_2263" \
                 "headless/test_edit_prop_scope_asks_door_2264" \
                 "headless/test_close_quit_say_form_up_2265" \
                 "headless/test_empty_count_all_selected_says_2266" \
                 "headless/test_rdw_window_1245" \
                 "headless/test_short_form_at_rerun_point_and_campaign_2275" \
                 "headless/test_undo_move_keep_selection" \
                 "headless/test_ciw" \
                 "headless/test_ciw_puts_capture" \
                 "headless/test_dp_refused_short_2276" \
                 "headless/test_sel_file_away_2277" \
                 "headless/test_start_offer_not_given_up_2290" \
                 "headless/test_count_word_after_tab_2280" \
                 "headless/test_yes_writes_named_device_2281" \
                 "headless/test_flat_netlist_outside_cells_2287" \
                 "headless/test_autosave_file_not_this_windows_2300" \
                 "headless/test_quiet_load_notes_file_time_2301" \
                 "headless/test_wave_bare_strip_gesture_2273" \
                 "headless/test_wave_engine_box_pan_with_2274" \
                 "headless/test_put_down_selects_2303" \
                 "headless/test_drag_out_and_back_gives_wire_ends_back_2304" \
                 "headless/test_pin_reach_one_grid_step_2305" \
                 "headless/test_hover_wire_end_2330" \
                 "headless/test_wave_close_tab_asks_2306" \
                 "headless/test_ctrl_w_asks_while_simulate_runs_2308" \
                 "headless/test_refused_close_line_goes_at_apply_2309" \
                 "headless/test_menu_tick_value_in_log_2327" \
                 "headless/test_zero_length_wire_in_file_2331" \
                 "headless/test_wave_second_form_steps_2307" \
                 "headless/test_free_end_stays_when_its_device_is_dragged_2326" \
                 "headless/test_a_drag_never_changes_the_nets_unsaid_2352" \
                 "headless/test_a_move_with_its_wires_never_changes_the_nets_unsaid_2355" \
                 "headless/test_a_waiting_move_takes_the_wires_of_its_pick_2357" \
                 "headless/test_a_pin_that_left_its_net_is_said_2360" \
                 "headless/test_ase_features_switch_2332" \
                 "headless/test_ase_accuracy_preset_2333" \
                 "headless/test_run_log_lines_passed_over_2325" \
                 "headless/test_wave_selected_to_schematic_2335" \
                 "headless/test_ase_tran_temp_schedule_2334" \
                 "headless/test_opa_mm_corner_draw_2316" \
                 "headless/test_text_edge_line_2310" \
                 "headless/test_same_cell_key_selects_2311" \
                 "headless/test_cleanup_names_finger_count_above_range_2312" \
                 "headless/test_short_line_where_you_look_2321" \
                 "headless/test_key_setting_value_in_log_2327" \
                 "headless/test_opa_process_corner_2337" \
                 "headless/test_opa_font_step_after_device_change_2338" \
                 "headless/test_window_line_at_change_of_front_2313" \
                 "headless/test_switch_with_no_name_refuses_2314" \
                 "headless/test_mid_drag_other_button_turn_or_key_2304" \
                 "headless/test_restored_window_cut_to_screen_2339" \
                 "headless/test_info_window_keeps_keyboard_in_sheet_2340" \
                 "headless/test_close_button_says_form_up_2341" \
                 "headless/test_palette_menu_entry_writes_no_line_2342" \
                 "headless/test_compare_with_no_file_gives_up_2343" \
                 "headless/test_held_click_in_scope_close_tab_beside_viewer_2328" \
                 "headless/test_tab_menu_save_names_its_tab_2344" \
                 "headless/test_ase_global_unit_rule_2322" \
                 "headless/test_ase_defas_caution_2324" \
                 "headless/test_same_cell_refusal_where_you_look_2348" \
                 "headless/test_insert_text_while_a_form_waits_2349" \
                 "headless/test_form_given_up_is_no_live_line_2329" \
                 "headless/test_push_schematic_menu_asks_already_open_2350" \
                 "headless/test_fullscreen_own_window_2345" \
                 "headless/test_fullscreen_step_leaves_no_guard_2351" \
                 "headless/test_resize_other_window_2459" \
                 "headless/test_fullscreen_state_belongs_to_frame_2347" \
                 "headless/test_ase_checkpointed_tran_that_fails_2353" \
                 "headless/test_ase_tran_infotimes_2354" \
                 "headless/test_ase_checkpoint_loop_under_interp_2356" \
                 "headless/test_a_replay_goes_on_where_its_session_went_on_2358" \
                 "headless/test_doors_write_their_line_2359" \
                 "headless/test_large_move_no_display_2361" \
                 "headless/test_wave_relayout_waits_2362" \
                 "headless/test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363" \
                 "headless/test_replay_stays_in_the_window_its_lines_left_2380" \
                 "headless/test_load_notice_keeps_its_window_2400" \
                 "headless/test_form_value_in_log_2364" \
                 "headless/test_same_sheet_tab_gets_its_line_2365" \
                 "headless/test_tab_menu_reads_its_own_tab_2366" \
                 "headless/test_tab_menu_close_in_a_busy_window_2381" \
                 "headless/test_tab_menu_busy_window_rest_2449" \
                 "headless/test_image_put_down_gets_its_lines_2367" \
                 "headless/test_form_opened_again_2368" \
                 "headless/test_stimuli_save_named_file_2382" \
                 "headless/test_hierarchy_editor_reads_only_2383" \
                 "headless/test_no_reload_over_unsaved_edits_2398" \
                 "headless/test_form_own_answer_2369" \
                 "headless/test_keyboard_where_2370" \
                 "headless/test_failed_command_is_a_comment_as_a_whole_2371" \
                 "headless/test_what_four_forms_did_reaches_the_log_2372" \
                 "headless/test_left_form_and_thing_in_hand_2373" \
                 "headless/test_results_pick_ends_with_its_window_2319" \
                 "headless/test_held_drag_given_up_when_let_go_elsewhere_2318" \
                 "headless/test_window_to_look_at_writes_no_line_2374" \
                 "headless/test_toolbar_own_window_2375" \
                 "headless/test_client_switch_that_does_not_arrive_2376" \
                 "headless/test_simulate_callback_in_its_own_window_2377" \
                 "headless/test_create_instance_in_the_window_it_was_opened_from_2378" \
                 "headless/test_label_and_pin_forms_in_the_window_they_were_opened_from_2399" \
                 "headless/test_two_forms_in_one_window_2430" \
                 "headless/test_three_forms_the_rest_2448" \
                 "headless/test_create_instance" \
                 "headless/test_port_message_runs_once_2387" \
                 "headless/test_own_symbols_through_the_registry_2384" \
                 "headless/test_double_esc_deselects_2388" \
                 "headless/test_stdin_tcp_log" \
                 "headless/test_overbar_2389" \
                 "headless/test_f3_command_options_2390" \
                 "headless/test_log_head_names_program_and_commit_2391" \
                 "headless/test_pin_with_no_name_2392" \
                 "headless/test_ase_window_timers_gone_2395" \
                 "headless/test_exit_stub_no_slant_2393" \
                 "headless/test_through_wire_stays_and_far_label_stays_2394" \
                 "headless/test_small_device_pick_and_pins_alone_2396" \
                 "headless/test_clicks_go_through_the_objects_2420" \
                 "headless/test_a_wire_answers_within_one_grid_step_2385" \
                 "headless/test_label_on_fed_pin_leaves_no_loose_end_2397" \
                 "headless/test_no_hook_left_after_a_drag_2386" \
                 "headless/test_width_mismatch_2401" \
                 "headless/test_name_used_twice_2402" \
                 "headless/test_check_and_save_unreadable_name_2403" \
                 "headless/test_label_parser_ends_2404" \
                 "headless/test_new_name_search_ends_2417" \
                 "headless/test_floating_bus_bits_2407" \
                 "headless/test_bus_tap_is_a_connector_2408" \
                 "headless/test_width_is_an_error_2409" \
                 "headless/test_noconn_key_2410" \
                 "headless/test_no_syntax_box_while_typing_2411" \
                 "headless/test_veriloga_view_netlist_2405" \
                 "headless/test_empty_block_said_2406" \
                 "headless/test_os_ahdl_library_2418" \
                 "headless/test_sky130_poly_res_text_2419" \
                 "headless/test_sky130_generic_res_text_2444" \
                 "headless/test_copy_keeps_its_devices_2423" \
                 "headless/test_netlist_filter_multiplier_2424" \
                 "headless/test_veriloga_versionless_sheet_2425" \
                 "headless/test_veriloga_empty_block_said_2431" \
                 "headless/test_two_cells_one_name_2433" \
                 "headless/test_hierarchy_row_names_the_netlist_2454" \
                 "headless/test_veriloga_compile_check_2443" \
                 "headless/test_cellview_hierarchy_refusals_2426" \
                 "headless/test_cellview_hierarchy_rows_by_name_2432" \
                 "headless/test_hierarchy_window_keeps_its_place_2442" \
                 "headless/test_close_first_tab_beside_detached_window_2422" \
                 "headless/test_ctrl_s_over_a_graph_saves_2421" \
                 "headless/test_wire_end_on_a_terminal_2427" \
                 "headless/test_drag_there_and_back_2428" \
                 "headless/test_label_on_a_slanted_wire_2434" \
                 "headless/test_sheet_pin_on_a_slanted_wire_2438" \
                 "headless/test_tap_on_a_slanted_wire_2439" \
                 "headless/test_label_dragged_along_its_wire_2440" \
                 "headless/test_label_ride_two_windows_2441" \
                 "headless/test_label_never_joins_two_nets_2436" \
                 "headless/test_trim_keeps_a_parallel_wire_2435" \
                 "headless/test_rotate_stretch_short_0104" \
                 "headless/test_plot_needed_analysis_2446" \
                 "headless/test_veriloga_check_on_close_2447" \
                 "headless/test_netlist_warning_notice_2455" \
                 "headless/test_no_untitled_litter"]
## `headless/test_undo_move_keep_selection` IS ALSO IN `hcases` (issue 2275; see the note
## there): every row runs on both arms.
## `headless/test_ciw` AND `headless/test_ciw_puts_capture` ARE IN THIS LIST ALONE (issue
## 2275): the Command window's own checks need a display AND the session log, which is how
## this lane starts its cases. Each had been in no list: neither printed a completion line
## this driver reads, and started without a display or without the log each died with no
## verdict. Each now says which arm it needs (`arm_need`; its name is in the list of
## test_arm_need_2239) and prints a `skip:` line and `RESULT: SKIP` where it cannot run.
## `headless/test_short_form_at_rerun_point_and_campaign_2275` IS IN THIS LIST ALONE (issue
## 2275, registered in the change that creates it): the short form about a selected result
## out of reach (issue 2236) driven at `Re-run Point` and at `Run Campaign`, with the
## session window, Campaign Results and the Campaign form up and a stand-in simulator.
## Without a display it prints one lowercase `skip:` line and runs its two end rows.
## `headless/test_execute_tcl_dialog_one_press_at_a_time_2267` AND
## `headless/test_tall_question_box_scrolls_2269` ARE ALSO IN `hcases` (issues 2267 and 2269,
## registered in the change that creates them): under --nogui the first runs its row of the
## command port alone (two lines, no box) and the second its row of the arithmetic, and each
## prints a `skip:` line that names the rows of the dialog and of the boxes.
## `headless/test_replayed_quit_box_takes_keyboard_2227` IS IN THIS LIST ALONE (issue 2227,
## registered in the change that creates it): every row reads where the keyboard is when the
## real box of a replayed quit line is up. Under --nogui it prints a `skip:` line and runs no
## check. The suites of issues 2195, 2196, 2229, 2230 and 2233 ARE ALSO IN `hcases`: there
## they run the rows that need no window and print a `skip:` line for the others.
## `headless/test_rdw_seam_1245` IS ALSO IN `hcases` (see the note there): every row runs
## on both arms. Its sibling `headless/test_rdw_window_1245` IS ALSO IN `hcases` (issue 2275;
## see the note there): this entry runs every row, the ones of its `live_tk` branches too.
## `headless/test_descend_doors_1228` AND `headless/test_shape_draw_gate` ARE ALSO IN
## `hcases`; these entries are their display arms (issue 2217). Until then the first
## refused itself on a display and the second stood at the form `Enter text` until its time
## limit. Each has a stand-in of its own for the one box or form its rows meet on a display
## (the question `Do you want to open this cell's own schematic instead?`, answered `yes`;
## the form `Enter text`, given up), and rows that only a display has: X2217-D1 and
## X2217-D2 of the first, X2217-S1 of the second. In `hcases` each prints one lowercase
## `skip:` line for those rows.
## THE ENTRIES FROM `headless/test_arm_need_2239` TO `headless/test_ase_core` (issue 2239).
## Those from `headless/test_arm_need_2239` to `headless/test_op_param_store_1245` are also
## in `hcases` (see the note there). Those from `headless/test_select_at` to
## `headless/test_load_window_routing` ARE IN THIS LIST ALONE: each needs a display (some
## of them the session log too, which this arm gives),
## had been in no list, and under --nogui prints one `skip:` line and `RESULT: SKIP`
## (tests/headless/arm_need.tcl), which this driver does not read as a completion.
## `headless/test_calc_selector_names` and `headless/test_ase_core` are also in `hcases`;
## these entries are their display arms, where a row of the first and rows NT17 and NT18 of
## the second were red (a fixture row that can only hold without a display, now one `skip:` line
## there; two rows that wanted the sink list of a start without a session log).
## `headless/test_ase_join_run_bars_forms_2188` IS IN THIS LIST ALONE (the join of the twelfth
## round at the ASE-L window, registered in the change that creates it): every row needs the
## session window, its forms and the real buttons. Under --nogui it prints a `skip:` line
## and runs no check (`RESULT: SKIP (no X ...)`).
## `headless/test_tab_way_up_shows_own_bench_2040` AND `headless/test_two_spellings_one_file_2041`
## ARE IN THIS LIST ALONE (issues 2040 and 2041), registered in the change that creates them:
## every row needs a second tab, and a tab needs a display. Under --nogui each prints a
## `skip:` line and runs no check (`RESULT: SKIP (no X)`), so a counted entry would measure
## nothing. `headless/test_way_up_short_form_2042` IS ALSO IN `hcases`: this entry is its
## display arm, which adds the rows that read the status line's label in pixels.
## `headless/test_ase_run_writes_and_deletes_1968` IS ALSO IN `hcases` (see the note
## there): this arm adds the rows at the session window and the Delete dialog (W).
## `headless/test_wait_marks_same_window_1963` AND
## `headless/test_ase_stopped_run_and_exit_1964` ARE ALSO IN `hcases` (see the note
## there): this arm adds the tab work during a campaign and during a run that is waited
## for, with the user's next action in the first tab (T), and the session window's
## status word, colour and Simulation Log after Simulation > Stop (W).
## `headless/test_window_opens_inside_screen_1955` IS ALSO IN `hcases` (see the note
## there): this arm gives a saved place back through `set_geom`, saves through
## `store_geom`, and opens Edit Properties and a pin's form with the pointer at the
## edge of a room that ends inside the screen.
## `headless/test_ase_status_bar_says_it_1948` IS ALSO IN `hcases` (see the note there):
## this arm adds the rows at the session window (E, T, X) and among the windows (F).
## `headless/test_ase_campaign_form_follows_1940` IS IN THIS LIST ALONE, registered in the
## change that creates it (issue 1940: an open Campaign form follows the analyses, the
## Scatter of Campaign Results shows its axis labels whole, and Export for Optimizer,
## `Re-run Point` and Find in design say a failure in the session window too). Every row
## reads a form, a picture or the status line on a display; with none the suite prints
## one `skip:` line and checks nothing, so an `hcases` entry would measure nothing.
## `headless/test_ase_netlist_in_block_unsaved_1935` IS ALSO IN `hcases` (see the note
## there): this arm adds the title after the user's way back up, and the trip with a second
## window on the same design and with the design's window not in front.
## `headless/test_walk_keeps_unsaved_edit_1936` IS ALSO IN `hcases` (see the note there):
## this arm adds the title after each walk and the hierarchy list (traversal).
## `headless/test_ase_netlist_refused_in_edited_block_1937` IS ALSO IN `hcases` (see the
## note there): this arm adds the title after the refusal and where the sentence is shown:
## over the session window's status bar at Netlist and Run, there and in the Campaign form's
## note at Run Campaign, read at the screen size the arm runs on.
## `headless/test_descend_refused_without_autosave_1951` AND `headless/test_autosave_write_checked_1952`
## ARE ALSO IN `hcases` (see the note there): this arm adds the sentence in the Command window,
## the title after the refusal, and that the refusal puts up no window.
## `headless/test_ase_op_cards_on_edited_bench_1938` IS ALSO IN `hcases` (see the note
## there): the same rows with a window, where the walk's way back draws and sets a title.
## `headless/test_op_values_stay_on_way_up_1953` IS ALSO IN `hcases` (see the note
## there): this arm adds the second window, whose switch is its own.
## `headless/test_already_open_question_1954` IS ALSO IN `hcases` (see the note there):
## this arm adds the boxes: the older case on each road as before the issue, the new
## cases through generated keys and menu entries, the same requests as script text, the
## cure the box names, and the real box on the screen.
## `headless/test_block_beside_bench_question_1961` IS ALSO IN `hcases` (see the note
## there): this arm adds the box at the File menu's entry and its stock key, one level
## down, with windows instead of tabs, and at the doors as a hand presses them (the key of
## the Descend form with the block selected and with the pick, Ctrl-Shift-x of the
## Cadence-style keys), and what Cancel leaves.
## `headless/test_op_values_marked_after_edit_1962` IS ALSO IN `hcases` (see the note
## there): this arm adds the gestures given up, with keys in the window, and the line's
## pixels in the PNG print of the window's picture for each rule.
## `headless/test_op_save_walk_keeps_mode_1926` IS ALSO IN `hcases` (see the note
## there): this arm adds what is read off the window: the title after each walk (it
## names the sheet shown, also when a walk leaves the window on a lower sheet), and
## the hierarchy list (traversal), which builds a window.
## `headless/test_move_rail_tail_1825` IS ALSO IN `hcases` (see the note there): this entry is its
## display arm, which adds band G.
## `headless/test_move_landing_1822_1824` IS ALSO IN `hcases` (see the note there): this entry is its
## display arm, which adds band G.
## `headless/test_move_floating_pin_1819` IS ALSO IN `hcases` (see the note there): this entry is its
## display arm, which adds band G.
## `headless/test_fluid_capture_1817` IS ALSO IN `hcases` (see the note there): this entry is its display
## arm, which adds band G.
## `headless/test_opa_window` IS IN THIS LIST ALONE: the OP Analyzer's window
## (doc/claude/specs/op_analyzer.md) with real events, src/cadence_style_rc sourced. It
## leaves at its first line when there is no window. From row L1 on it needs a real
## ngspice, `stdbuf`, `mkfifo` and the sky130 models; without them each of those rows
## prints a lower-case `skip:` line, which adds to `skips=`. Its engine, without a
## window, is `headless/test_opa_engine` in `hcases`.
## `headless/test_wire_drag_junction_1740` IS ALSO IN `hcases` (see the note there): this
## entry is its display arm. It runs the same scripted rows and then the gesture itself on
## the schematic window: a click and a drag of the wire with button and motion events, the
## drag with nothing selected, many motion steps against one, two zoom levels, Escape in
## mid-drag and one undo.
## `headless/test_libmgr_raise_1738` IS ALSO IN `hcases` (see the note there): this entry
## is its display arm. With the Library Manager behind the schematic window it presses
## the Cadence profile's Ctrl-Alt-S on an untitled schematic, and with a wire, two wires,
## a note and an instance of a symbol in no library selected, and reads from the window
## manager that the Library Manager is in front and has the keyboard; also a minimised
## and a closed Library Manager, and a cell that is in a library, located as before.
## `headless/test_ase_pane_dividers_1737` IS ALSO IN `hcases` (see the note there): this
## entry is its display arm. It drags each divider of a real ASE-L window with generated
## button presses, pointer motion and releases on the paned window, and reads the panes'
## sizes off the widgets: after the drag, after what a user does next (rows added, the
## Saves tab, the theme, a state loaded, a window resize, a font-size change), at each
## stop of a drag past a bound, after many drag cycles, and after the window is closed
## and opened again.
## `headless/test_wave_expr_reattach_1734` IS ALSO IN `hcases` (see the note there): this
## entry is its display arm, with src/cadence_style_rc sourced. On a sheet whose nets
## carry the names of the committed real results file, it plots a difference by the real
## chord and clicks, an expression by the Calculator's Plot button, by the Add Trace door
## and by an ASE-L Outputs row, and a Calculator wave, each followed by a real Direct
## Plot (Ctrl-4, a click, ESC), and reads every trace off the viewer's readout bar
## against arithmetic done in the suite on the file's own columns.
## `headless/test_dblclick_connected_grow` IS ALSO IN `hcases` (see the note above
## that list): this entry is its display arm, where the double click is driven as
## the streams of canvas events a pointer makes, under the switches the Cadence-style
## rc sets, and once as generated Tk pointer events; where the grown selection is
## dragged; and where, because this arm passes --logdir, the one log line per gesture
## and per command is counted and replayed.
## `headless/test_select_same_net_by_label` IS IN THIS LIST ALONE: the name-wise
## select on Ctrl+Alt+Shift+LMB. Its contrast row drives the double-click grow, so it
## is registered with the change that moved that row. It is not in `hcases` because
## the whole suite sits behind its display gate: with no canvas it prints an
## upper-case SKIP line and checks nothing. It arms the watchdog below that gate.
## `headless/test_cmdmode_0201` IS ALSO IN `hcases` (see the note there): this entry
## is its display arm, where `clone_canvas_bindings` copies between two real canvases
## while a stub mode holds slots of the source -- a slot the mode took from nothing
## is not copied, one it took from another script gets that script, one the
## destination already binds is kept -- and where `xschem new_schematic
## create_window` makes a real window while a stub mode holds the main canvas's
## press.
## `headless/test_cmdmode_descend_0201`, `headless/test_sod_pick_no_select_0204` AND
## `headless/test_ase_plot` ARE IN THIS LIST ALONE. Each keeps its files in a
## directory of its own process and arms the watchdog (tests/headless/scratch.tcl).
##   test_cmdmode_descend_0201     a descend made while ASE-L's Select On Design
##                                 mode is up puts the mode down and brings it
##                                 back with its queue (issue 0201): every slot
##                                 the mode took goes back to what it held, the
##                                 pick for the instance can receive its click,
##                                 ESC and a click on nothing bring the mode
##                                 back, and a descend into a new window moves
##                                 the mode there.
##   test_sod_pick_no_select_0204  a pick in that mode does not change the
##                                 selection (issue 0204), a pick whose hand
##                                 drifts with the button down included.
## `headless/test_sod_rect_1902` AND `headless/test_sod_take_back_1903` ARE IN THIS
## LIST ALONE, for the same reason as the two above them: they drive the mode with
## real events and leave at their first line when there is no window.
##   test_sod_rect_1902            a press and a drag in that mode take the nets
##                                 of a rectangle (issue 1902): the engine's
##                                 answer for a box, the band that selects
##                                 nothing, the order, buses, and the gesture.
##   test_sod_take_back_1903       a click on what is picked takes it back
##                                 (issue 1903): the trace or the row, the colour
##                                 on the sheet, and a double click as one click.
## `headless/test_select_label_text_1904` IS IN THIS LIST ALONE, for the same
## reason: real pointer events on a real canvas.
##   test_select_label_text_1904   a crossing rectangle takes a net label or a
##                                 pin by its name (issue 1904), in the editor's
##                                 own selection and in the pick rectangle.
## `headless/test_sod_colours_1906` IS IN THIS LIST ALONE: the mode sits on a
## canvas, its end is a real ESC and its timer runs in the event loop.
##   test_sod_colours_1906         a pick mode sets the highlights that stand
##                                 aside and shows its own (issue 1906): the
##                                 engine's snapshot and restore, Direct Plot,
##                                 the saved nets of the outputs flavours, a
##                                 descend and a window linked by one.
## `headless/test_walks_leave_window_1916` IS ALSO IN `hcases` (see the note
## there): this arm adds the colours of the Netlist and Simulate buttons, "nothing
## was drawn" for the list and "a redraw changes no pixel" after the print, a print
## given up at its file dialog, and Netlist > Recreate and Netlist and Run asked
## from a lower sheet through the session window's own doors, with the simulator
## found on PATH (a `skip:` line when there is none).
## `headless/test_wave_zoom_steps_1917` IS ALSO IN `hcases` (see the note there):
## this arm drives the real viewer's canvas with right-button boxes and wheel
## events and reads the strips' windows, the model and the two undo stacks after
## each. The clock of a burst is the suite's own, so no row waits. It prints a
## `skip:` line for the Alt-Shift-wheel rows only on a display where Tk does not
## read modifier Mod1 as Alt. Its last band reads what the NEXT RUN shows after
## a step on X or on Y (an automatic Y is still automatic): the result file is
## written again and loaded as a run loads it.
## `headless/test_netlist_holds_window_1924` IS ALSO IN `hcases` (see the note
## there): this arm adds the user's gesture with two windows, tabs off and on:
## Netlist from the menu bar, the pointer entering (or clicking in, or the
## keyboard focus going to, or a resize of) the other window while the alert is
## up, and the same for the list and the print. On the tree before the guard the
## suite dies at its first such row.
## `headless/test_netlist_keeps_selection_1923` IS ALSO IN `hcases` (see the note
## there): this arm adds the picture of the window before and after the netlist
## and after Shift-N, the draws it took, and ASE-L's session window: Netlist >
## Recreate from a lower sheet, Find in design and then Recreate.
## `headless/test_wave_empty_strip_and_undo_1945` IS ALSO IN `hcases` (see the
## note there): this arm drags a trace onto a strip Graph > Add Graph put
## there, deletes the traces of a strip that reads in deg and splits the Bode
## strip after it, walks `u` and `U` as keys until nothing changes, gives a new
## run on another sweep after `u` of a split, a delete and Move to Separate
## Strip, and drives the door of a run's own plot (`wviewer::owned_clear`).
## `headless/test_wave_split_keeps_axis_kind_1942` IS ALSO IN `hcases` (see the
## note there): this arm splits a strip with Log X in the real viewer by the
## command, by Graph > Split Strip and by the strip's own menu, after a state
## was loaded and inside a box zoom, walks `u` and `U` as keys until nothing
## changes, reads the fields of Graph > Axes... inside a zoom on a
## logarithmic and on a linear strip, with nothing typed, an end typed alone
## and a figure typed, and gives a session log written before the issue
## (`headless/wave_split_1942/`) and one written now again with the proc
## Tools > Replay action log... calls. No row waits.
## `headless/test_wave_axes_dialog_1927` IS ALSO IN `hcases` (see the note
## there): this arm opens the real viewer's Graph > Axes... dialog, fills its
## fields, presses OK, Return, Cancel and the close button, sends `u` and `U` to
## the plot as keys (after Tk says the plot holds the keyboard), and reads the
## strips' windows, the model and the two undo stacks after each, after the next
## run, with a zoom made while the dialog is up, in a second tab and with a
## second viewer window. No row waits.
## `headless/test_wave_fit_zoom_undo_1922` IS ALSO IN `hcases` (see the note
## there): this arm drives the real viewer's canvas: View > Fit and the f key,
## right-button boxes, a left-button drag over the X numbers, a right-button drag
## over the Y numbers and wheel steps, and reads the strips' windows, the model
## and the two undo stacks after each, after `u` and `U`, after the next run
## (a result file written again and loaded as a run loads it), after a session
## saved and restored, and after the logged lines are run again. The clock of a
## burst is the suite's own, so no row waits. It prints a `skip:` line for a
## drag over the axis numbers only when the engine names no such pixel. Rows
## FL8 and FL9 read the session's own action log file, which this driver's
## display arm opens (`--logdir`); a run with no log prints a `skip:` for them.
## `headless/test_own_hilight_stays_1918` IS ALSO IN `hcases` (see the note
## there): the same rows with a window, and the band about a tab opened by a
## descend (the copies of the highlight table such a tab is given).
## `headless/test_wave_wheel_axis_1910` IS ALSO IN `hcases` (see the note there):
## this arm is the one that sends the wheel to the viewer's canvas, as
## `<ButtonPress-4>`/`<ButtonPress-5>` and as `<MouseWheel>`, and reads the
## strips' windows after each event. It prints a `skip:` line for the Alt rows
## only on a display where Tk does not read modifier Mod1 as Alt.
## It also holds what the close of that issue built: the plot box keeps its
## height under both chords on a dc and an ac sweep (`graph_sweep0_fits`, rows
## WK), the chords with Lock and NumLock down and the event stopping at the
## canvas (rows WL), and a button-1 drag let go with Shift or Alt down ending
## as a plain release ends it (`wviewer::strip_release_modified`, rows WR).
## `headless/test_sod_rect_toggle_1907` IS ALSO IN `hcases` (see the note there):
## this entry is its display arm. The mode is entered on the real canvas, a
## rectangle is dragged with real pointer events, ESC is a real key, and the rows
## about the Waveform Viewer read its window, its strips, its tabs and its undo
## history after a plot that drew nothing or only part of what was picked; and
## Ctrl-4 is pressed again with picks queued (issue 1912).
## `headless/test_ase_find_var_1909` IS ALSO IN `hcases` (see the note there):
## this entry is its display arm. The menus are the real ones (their entries, a
## real right-click, what is greyed out), Find and Find next walk a real design
## window that Find itself opens, the netlist is asked for a variable no instance
## names, and two sessions find in two designs.
## `headless/test_walk_keeps_file_time_1913` AND `headless/test_mem_undo_header_1914`
## ARE ALSO IN `hcases` (see the note there): the same rows with a window up,
## where a save goes through the title and the buttons as well.
##   test_ase_plot                 where the results of a finished ASE-L run are
##                                 plotted, and Direct Plot's mode from its entry
##                                 to its end, with the simulator found on PATH.
## The first two drive the mode on a real canvas with real events and leave at
## their first line when there is no window, before the completion line, so a
## `hcases` entry would be a standing HARNESS failure. test_ase_plot has rows that
## need no window, but each of them runs on a display as well, so a `hcases` entry
## would measure nothing more. Where no `ngspice` is on PATH its run legs say so in
## lines that begin with an upper-case word, which summarize_all does not count.
## None of the three prints a lower-case `skip:` line, so none adds to `skips=`.
## `headless/test_rdw_keys_1245` IS IN THIS LIST ALONE TOO: the keys of the Results
## Display Window and its pick mode on a real canvas with real events, with
## src/cadence_style_rc sourced. It leaves at its first line when there is no
## window, before the completion line, and prints no lower-case `skip:` line. Its
## sibling test_rdw_window_1245 is in both lists since issue 2275 (issue 1655 had left
## it out for its tooltip rows; the note under `hcases` says what they need).
## `headless/test_ase_plot_difference_1727` IS ALSO IN `hcases` (see the note there):
## this entry is its display arm, with src/cadence_style_rc sourced. The key is
## pressed as a real key event on the design canvas and the nets are clicked as
## real pointer events; the suite reads the prompt on the status line at each step,
## the one new trace in the session's viewer and its values against the numbers it
## wrote into the results file, the end of the mode on the second net's release,
## ESC, every refusal, a descend between the two clicks, the two example lines of
## the profile uncommented into a rc of their own, the fall-back to the one analysis
## a result holds, Caps Lock, and a canvas made after the profile was sourced.
## `headless/test_ase_terminal_pick_1724` IS ALSO IN `hcases` (see the note there):
## this entry is its display arm. The rows are the same on both arms; what differs is
## the engine. With a window, a sheet that holds an instance whose own name carries an
## equals sign makes the engine ask Tk for a modal message box at a netlist, and a box
## nobody answers stops the run -- the suite stood still on this arm for that reason
## while only its counted arm was registered, and no gate saw it. The suite now puts a
## recorder in the place of `tk_messageBox`, row TPU6 reads what the engine asked for,
## and row TPZ1 fails on any other box asked for in the whole run. It prints no
## lower-case `skip:` line on either arm, so this entry adds nothing to `skips=`.
## `headless/test_pin_marker_1724` IS ALSO IN `hcases` (see the note there): this entry
## is its display arm, where band P runs. It reads the canvas through `xschem
## window_snapshot` -- the ellipse round the pin, taller than wide, in its layer's
## colour, in the window and in the backing pixmap, across a redraw, an expose, a pan,
## a zoom and a rotated instance, and gone after `xschem unhilight_all` -- opens the
## doors that need Tk (File > Open's dialog arm, a -gui open routed to another
## context, a detached window repainted by `clear -all`), and drives ASE-L on the
## screen: a real click through the canvas binding Select On Design seizes, the real
## ESC, and in Direct Plot the real waveform viewer, whose trace has the colour of the
## layer the marker is on.
## `headless/test_copy_form` IS IN THIS LIST ALONE (doc/claude/specs/copy_hierarchical.md).
## It was in neither list: it printed `RESULT: ALL PASS` and no `OVERALL: ok`, so it
## could not be registered as it stood. It now presses the Copy form itself -- a name
## typed in place in the table of cells, a row switched between Copy and Keep with a
## real click, OK refusing a plan on the form, and right-click > Copy end to end
## through the modal form -- and under --nogui it self-skips to zero checks
## (`RESULT: SKIP (no X)`), so a counted entry would measure nothing. Its engine half
## is `headless/test_copy_retarget`, in `hcases`.
## `headless/test_startup_quiz` IS ALSO IN `hcases` (see the note there): this entry is
## its display arm, where band D drives the quiz window through its widgets (an answer
## pressed with the mouse, the "Don't show anymore" box, the Help-menu entries, the
## command palette's toggle, every question of the shipped bank shown and answered) and
## band L starts one child xschem per command line to measure which launches are asked.
## `headless/test_selection_look_pixels` IS IN THIS LIST ALONE, registered in the commit
## that creates it (doc/claude/selection_look_batch/): the selection looks read off the
## window itself through `xschem window_snapshot` (src/scheduler.c) -- after each
## gesture the canvas equals a fresh full redraw in brightbox, bright and halo, the box
## brightbox adds, classic's colour, hidden texts, and the View > Selection look menu.
## Under --nogui it self-skips to zero checks (`RESULT: SKIP (no X: ...)`, the word
## SKIP not at column 0), so a counted entry would measure nothing.
## `headless/test_grid_toggle_sel_gc` IS IN THIS LIST ALONE (issue 0082, extended by the
## same batch to the three selection GCs). It was in neither list until then, and it
## could not have gone into one as it stood: it stored its fixture rect at position
## 100 of an empty array and aborted at exit (rc 134) after printing its banner. Under
## --nogui it prints an uppercase `SKIP:` and zero checks. Both suites' epilogues were
## captured in exactly this loop's shape and scored with `banner_complete` SOURCED from
## tests/banner_rule.tcl before these entries went in.
## `headless/test_obj_pos_bounds_1719` IS ALSO IN `hcases` (see the note there): this
## entry is its display arm. The rows are the same ones; what this arm adds is the doors'
## own drawing of each object they store, which the arm without a display never runs.
## `headless/test_undo_dir_fail_1725` IS ALSO IN `hcases` (see the note there): this
## entry is its display arm. The processes it starts open their windows on the display
## the suite runs on, and the row about the Options menu's box runs.
## `headless/test_drag_abort_backup_1716` IS ALSO IN `hcases` (see the note there):
## this entry is its display arm, where band E drives issue 1716's own gesture with real
## Tk events (press, twelve motions, Escape, release) and issue 1715's walk, both with
## sky130A/cadence_style_rc sourced and its library registry replaced by the suite's
## scratch copy.
## `headless/test_close_other_window_1720` IS IN THIS LIST ALONE (issue 1720), registered in
## the change that creates it: a separate window's close button pressed while ANOTHER window
## is the current context -- the script `wm protocol <toplevel> WM_DELETE_WINDOW` answers is
## evaluated, the product's own UNSAVED prompt is answered by a stand-in for tk_messageBox,
## and one band leaves a keyboard 'm' move live with real Tk events. Under --nogui it
## prints a `skip:` line and runs no check (`RESULT: SKIP (no X)`), so a counted entry
## would measure nothing. Its display-arm output was scored with `banner_complete` SOURCED
## from tests/banner_rule.tcl before this entry went in.
## `headless/test_ase_dc_param_sweep` IS ALSO IN `hcases` (see the note there):
## this entry is its display arm, where band G builds the real DC form -- the
## Sweep variable radios, the relabelled and re-listed name picker, the hidden
## name row for Temperature, the label column that does not move, and the OK
## door writing `swkind variable` only for a design-variable sweep.
## `headless/test_cadence_q_scope` IS IN THIS LIST ALONE: it drives the cadence_style_rc
## q / Alt-Shift-Q bindings with `event generate` and reads the property form; under
## --nogui it self-skips to zero checks, so a counted entry would measure nothing.
## `headless/test_hover_highlight` IS IN THIS LIST ALONE: it drives `.drw` (focus, Enter,
## motion) and has no counted-arm subject. Registered once HV10b (hover in key-8 pick mode)
## went green, i.e. once the status-bar readout stopped growing the window (issue 1659).
## `headless/test_wave_subwindows` IS ALSO IN `hcases` -- see the paragraph there.
## `headless/test_viewjob_silence` IS IN THIS LIST ALONE, AND THE ARM WAS CHOSEN BY
## MEASUREMENT RATHER THAN BY THE SHAPE OF THE SUITE. Both captures were taken exactly
## as the two loops take them -- `env -u DISPLAY ... --nogui` for the counted arm,
## `devdisplay.sh exec` for this one -- and scored with `banner_complete` SOURCED from
## tests/banner_rule.tcl. Both arms answered `banner_complete=1` with
## `regression_case_failed=0`, so the counted arm is registerable; it is left out anyway
## because it self-skips to ZERO checks (`build_widgets` builds no menubar under
## --nogui, and the whole subject is menu entries), and issue 1641's defect was exactly
## a suite sitting green in `hcases` having measured nothing. There is no crash-guard
## reason to keep the counted entry either: the file self-skips before it touches a
## widget, so under --nogui it never reaches the code that would dereference one.
## `headless/test_wave_add_graph_undo` IS ALSO IN `hcases`, AND THIS IS THE ARM
## THAT MEASURES THE ACT: band `AD*` opens a real viewer and watches a strip
## leave the CANVAS when `u` is pressed, which the counted arm's model rig cannot
## see. Measured by attack: see the paragraph under the `hcases` list.
## ⚠ `headless/test_wave_grid` IS ALSO IN `hcases`, AND THIS IS THE ARM THAT MEASURES
## (issue 1645): it is where the GG* band runs, which the counted arm drops behind an
## UPPERCASE `SKIPPED` -- uppercase, so that drop contributes nothing to `skips=` and is
## invisible in the trailer.
## ⚠ The `hcases` entry is NOT a second row set; it is a `--nogui` CRASH GUARD, the
## issues 1483/1492/1493 class, kept on the same ground as
## `headless/test_fluid_editing`'s. The reason its sibling
## `headless/test_wave_sigbrowser` is deliberately NOT here is in the paragraph under
## the `hcases` list.
##
## ⚠⚠ `headless/test_del_negative_arg` IS NOW IN **BOTH** LISTS, AND THE REASON IT WAS
## `dcases` ALONE WAS A DEFECT THAT HAS SINCE BEEN REPAIRED IN TWO PLACES. The record is
## kept because the mechanism is the useful part. `set have_disp` in that suite keyed on
## `[info exists ::env(DISPLAY)]` and NOT on `has_x`, so `--nogui` did not turn its two
## display-dependent bands off: given a DISPLAY, the counted arm ran DN11's graph-door
## leg and DN12's pair, each of which spawns `$xbin --pipe ... --script <child>` with NO
## `--nogui`. MEASURED, not inferred -- driven in this loop's own shape against a private
## X server watched with `xev -root -event substructure`, that server reported 200
## top-level CreateNotify events and TWO MapNotify events for an 1110x791 window, while
## the same run published the DISPLAY-arm check count rather than the no-DISPLAY one.
## ⚠ THE SAME CENSUS OVER ALL OF `hcases` FOUND A SECOND MEMBER ALREADY REGISTERED HERE,
## and its mechanism was different: `test_ase_simcaps_0948` launched its XE11/XE12 child
## with NO DISPLAY GATE AT ALL. So "audit the suites' gate expressions" would not have
## found it, and the guarantee now sits on the `hcases` exec line itself (`env -u
## DISPLAY`, pinned by section X of tests/headless/test_home_isolation.tcl). The suite
## repairs stay, because they also cover a bare hand-typed `./src/xschem --nogui --pipe
## -q --script <t>.tcl`, which is no T1 arm at all and inherits `$DISPLAY`.
## ⚠ WHAT THE SECOND ARM BUYS, which is the only reason to carry two: a box with NO Xvfb
## installed, where the `dcases` entry scores an uncounted `NODISPLAY:` and this suite
## would otherwise measure NOTHING. The display arm's row set is a strict SUPERSET of the
## counted arm's -- measured row name by row name, the counted arm being the same set
## minus DN11's graph-door leg and DN12's two -- so the `hcases` block is not a second
## row set; it is the floor, plus the `--nogui` crash guard the issues 1483/1492/1493
## class needs, on the same ground as `headless/test_fluid_editing`'s entry.
## ⚠ IT ANNOUNCES ITS UNRUN LEGS WITH NO `skip:` LINE AT ALL, ON PURPOSE, so the
## trailer's `skips=` cannot report a missing valgrind or a missing display and the only
## signal is this block's own check count. The suite's header gives the reason: a
## self-skip banner would make `full_audit.sh` score the whole file SKIP and discard
## every check that DID run. The count is published by `summarize_all` from the block's
## last `RESULT:` line, which is why it is not written down here.
##
## ⚠ `headless/test_wave_crossdb_trace` IS `dcases` ALONE (issue 1652), AND AN `hcases`
## ENTRY WOULD BE ACTIVELY MISLEADING RATHER THAN MERELY REDUNDANT. Measured on both
## arms' real captured output: the `--nogui` arm runs the P*/PB*/PS*/PU*/XA* bands and
## the display arm runs those PLUS the whole XB*/XD*/XR*/XS*/XU*/XV* families -- which
## is where row `XB10` lives, the only assertion anywhere that
## `wviewer::browser_plot_ids`' armed per-signal database list is consumed by the plot it
## belongs to (issue 1651 is that hole; this registration is its precondition). ⚠ And it
## announces NONE of that: zero `skip:` lines of either case on either arm, measured with
## `summarize_all`'s own regexp arms. So an `hcases` block would publish a `RESULT: ALL
## PASS` naming well under half the suite's rows, with no skip line beside it, reading
## exactly like a complete pass -- the issue 1641 shape, and the shape a count comparison
## is blind to. The display arm's row set is a strict superset, so nothing is lost.
## ⚠ It is also the one of issue 1652's three suites that does NOT fence the C engine; it
## fences `wviewer::*`, which is Tcl. It went in because its display arm is green and
## clean under `banner_complete`, because it is the cheapest of the three to run, and
## because leaving it out leaves XB10 run by nothing -- not because it is the same class
## as the other two.
## ⚠ It is in `test_suite_watchdog_1403`'s W20h population and the other two are not: it
## issues `update` in command position. It sources `scratch.tcl`, so the watchdog is
## armed and W20h is satisfied -- but a future edit that drops that `source` makes this
## entry W20h's red, and that is what the row is for.
## ⚠ THE FOUR `headless/test_calc_*` ENTRIES ARE `dcases` AND NOTHING ELSE, AND
## ONE OF THEM IS THE REASON ISSUE 1626 EXISTS. The Calculator is Tk: each of
## these four takes a WHOLE-FILE no-X early exit and NONE of them prints a
## completion banner on it. ⚠ THE EXIT LINES ARE NOT ALL THE SAME SPELLING,
## and an earlier revision of this paragraph said they were: three print
## `RESULT: SKIP (...)`, which `full_audit.sh`'s `is_skip` matches, and
## `headless/test_calc_skeleton` prints `RESULT: ALL PASS (0 checks)` -- a
## hollow pass that scores PASS having run nothing, which `test_calc_buffer`'s
## own gate comment calls out and deliberately does not copy. Either way, on an
## `hcases` loop T1 would score the case
## `HARNESS: ... did not complete cleanly (exit=0, OVERALL_ok=0, died=0)` with
## every one of its own checks passing -- issue 1615's incident, and exactly the
## shape row RB6 of tests/headless/test_registered_banner_1626.tcl refuses for
## an `hcases` entry. MEASURED for `headless/test_calc_plot` before it was added
## here, by running `banner_complete` from tests/banner_rule.tcl over both of
## its real captures: display arm 1, `--nogui` arm 0 with
## `regression_case_failed` answering 1. The two headless Calculator suites that
## DO gate on both arms are `headless/test_calc_engine` and
## `headless/test_calc_scratch_reuse` in `hcases` -- they touch no widget, which
## is the whole reason they were split out.
## ⚠ `headless/test_calc_plot` (calculator_batch PLAN 3.3) drives a REAL
## waveform viewer: it opens an ASE-L session and a viewer window, reads the
## committed fixture into that viewer's own context, types into the Calculator's
## buffer and presses Plot, then reads the materialised raw column back and
## compares it with a HAND-DERIVED decibel value, and it loads a SECOND real
## database to fence the cross-database case.
## ⚠⚠ AN EARLIER REVISION OF THIS PARAGRAPH SAID "Nothing in it is reached by
## renaming a product proc aside", AND THAT WAS FALSE IN THE SAME CHANGE THAT
## WROTE IT: the suite renames THREE `wviewer::` procs aside. The record matters
## because band CE4 of `headless/test_calc_engine` reached its target the same
## way and a false comment shipped behind it for a whole stage. Which, what each
## stub stands in for, and what drives the REAL proc:
##   `plot_signals` (band PL5c) -- forced to fail, because once R607's
##       pre-flight has approved an expression nothing in that file can make the
##       seam fail. REAL PROC DRIVEN by PL3/PL4/PL5/PL5b/PL5d/PL5e/PL7/PL7b and
##       by PL5c's own control leg.
##   `log_action` (band PL6) -- captures the replay line, which is the row's
##       subject. ⚠ NO ROW IN THAT FILE DRIVES THE REAL ONE: it is a one-line
##       `catch` around the `xschem log_action` verb, which has its own fence in
##       `headless/test_replay_door_1619`. Named as a gap, not papered over.
##   `current_token` (band PL8) -- answers empty, so emptying the viewer
##       registry really leaves no result. REAL PROC DRIVEN by PL0, through
##       `calc::require_result` -> `calc::viewer_tokens`.
## The suite's own header carries the same list, so neither copy can go stale
## alone without the other contradicting it.
## ⚠ `test_add_wire_label` IS IN **BOTH** LISTS, AND IT COSTS A `skip:` LINE ON
## PURPOSE (issue 1625). It has been an `hcases` entry for a long time and its
## create-form rows gate fine there. Issue 1625 moved the "stack the bus tokens"
## control OFF that form and onto the Edit Properties form, and the six rows that
## fence the new checkbox (V33-V38) drive real Tk widgets, so they SELF-SKIP under
## --nogui and NOTHING in T1 was running them -- a fence for a user-visible control
## that the gate never executed. An adversarial verifier found that, not the crew
## and not the driver. Registering the `dcases` arm is what makes those six rows
## gate. ⚠ AND IT COSTS **NO** `skip:` LINE, WHICH IS NOT WHAT EITHER THE
## ADVERSARIAL VERIFIER OR THE DRIVER FIRST WROTE DOWN. Both predicted the trailer
## would move off `skips=8`; both were wrong, and the driver caught it only by
## checking before committing the claim. This suite announces its skipped bands
## with an UPPERCASE `SKIP:` (three sites: the 0246 W band, V18-V20c, V33-V38),
## and `summarize_all` counts `^skip:` lowercase -- see its own `regexp {^skip:}`
## arm. So the expected movement is 112 -> 113 cases, 111 -> 112 blocks, `skips=`
## UNCHANGED at 8. That is the same mechanism `test_replay_door_1619` used, making
## this the second both-lists entry to cost no skip, and the sixteenth consecutive
## 8 -- which CLAUDE.md is at pains to say is a coincidence of what has been
## registered rather than a property. Read the trailer; do not predict it.
## ⚠ `test_headless_guards_xarm_1492` IS THE ARM THAT MEASURES A GUARD'S OTHER
## HALF. The headless-crash batch added eleven `has_x` guards, and
## `test_callback_argc` -- an `hcases` entry, on a loop that hard-codes --nogui
## -- can only ever see the has_x == 0 half of any of them. Forcing all of them
## to fire unconditionally (no statusbar, no crosshair, no snap cursor, no
## Expose repaint for any GUI user) left twenty display-arm suites BYTE-IDENTICAL
## and a whole T1 at `counted_failures=0`, measured by that batch's verify round.
## The rows in this file are the positives only a display can take, so it is a
## dcase and nothing else; run headless it self-skips with a RESULT line.
## ⚠ `test_generator_paren_1604` IS THE ARM THAT REACHES THE INSERT DIALOG.
## Its D rows build the real `.ins` listbox, put a real `bandgap(rev2).sch` and
## a real `opamp(v3)_final.sym` in `file_chooser(fullpathlist)`, and call the
## shipped `file_chooser_symbol_or_schematic` and `file_chooser_preview` on
## them -- D1 asserting the file is actually handed to `file_chooser_place`,
## which is the cost issue 1604 names first, and D5 that the preview gate opens.
## The `hcases` copy above runs the same file and self-skips all five.
## ⚠ `test_preview_name_inject_1601` IS THE ARM THAT ACTUALLY OPENS THE DIALOG.
## Its B rows write real schematics whose NAMES are Tcl (`q[set ::PWNED
## BRACKET]z.sch`, a close-brace escape, a double-quote escape), hand them to the
## real `file_dialog_display_preview`, `file_chooser_draw_preview` and
## `file_chooser_preview`, deliver real <Expose> events, let the real 200 ms
## `after` fire, and finally drive the shipped `load_file_dialog` from the event
## loop -- asserting a canary in the interpreter never fires. B14 is the row that
## stops the section passing by not happening: it reports whether the dialog
## really opened and really previewed the file. The `hcases` copy runs the same
## file and self-skips all 18.
## ⚠ `test_input_line_inject_1352` IS THE ARM THAT ACTUALLY TYPES. Its B rows
## open the shipped input_line dialog on this display, put `7 ; set ::ILINJ yes`
## (and a `[...]`, a `$...`, a space, a lone `"`, a lone `{`, a lone `}` and an
## embedded newline) into the real entry widget, invoke the real OK button from
## the event loop, and assert the canary never fired while the legitimate value
## landed. The `hcases` copy above runs the same file and self-skips all of it.
## ⚠ `test_wave_viewer` IS A `dcases` ENTRY AND DELIBERATELY NOT AN `hcases` ONE
## (issue 1616). Measured 2026-09-29 at 59a6fcad: the display arm scores 402
## checks and the headless arm 59, because G1-G17 -- the viewer-core band, every
## row that opens a real viewer window -- self-skip without a usable DISPLAY. So
## 343 of its 402 checks are display-only, and an `hcases` copy would spend a
## whole case to re-run the 59 non-GUI rows. Same registration shape as
## `test_wave_sigbrowser_panes` above, and it costs one case and no `skip:` line
## (its self-skip prints uppercase `SKIPPED:`, which summarize_all does not count).
## ⚠ Registering it at all required fixing its epilogue first: it printed only
## `RESULT: ALL PASS`, which `banner_complete` cannot score. See the comment at
## that suite's verdict block, and CLAUDE.md's Harness rules.
## ⚠ `test_replay_door_1619` IS IN **BOTH** LISTS, AND THAT IS THE ONE SHAPE THE
## "skips=8 for thirteen figures" warning in CLAUDE.md says costs a `skip:` --
## except this one does not, and the reason is worth writing down: its ONLY
## display-dependent rows are M2/M3 (the live Tk Tools-menu entry), whose headless
## self-skip prints uppercase `SKIPPED:`, which `summarize_all` neither counts nor
## counts as a skip. So it costs TWO cases and ZERO `skip:` lines. Both arms
## measure something real: the headless arm runs all of bands D*/P*/R*/C*/X*/L*
## -- the actions.csv row, the two procs, the behaviour against the real binary,
## the words the door puts on the CIW (ciw_echo shadowed), the chooser half
## (tk_getOpenFile shadowed) and the child-process log properties -- and
## grep-guards the menu line as M1; the
## display arm additionally proves the menubar really carries the entry with the
## right -command, which is the half of "the user can reach it" that no grep can
## establish. Issue 1619 (the action log's replay door).
## ⚠ `test_select_log_1620` IS IN **BOTH** LISTS FOR THE SAME REASON, AND ITS
## DISPLAY ARM IS THE ONLY ONE THAT MEASURES THE PATH THE USER ACTUALLY TAKES.
## Issue 1620 made `select_all()` and `unselect_all()` record themselves, and the
## two paths are not the same instrument: Stage R of the replay-door batch measured
## a scripted `xschem <verb>` logging 9 of 20 operations while the SAME operations
## driven as real key events logged real replayable commands. So the headless arm
## runs bands G*/W*/Z*/R* -- where the two log sites are (and where they must not
## be), the scripted verb with its EFFECT and a control line, the suppress seam,
## and the record -> replay round trip both ways -- and the display arm adds K1/K2,
## which drive a real Ctrl-A over a real canvas through `xschem callback .drw 2` and
## assert one logged line for it. K1/K2 self-skip headless with an uppercase
## `SKIPPED:`, which `summarize_all` neither counts nor counts as a skip, so this
## entry costs TWO cases and ZERO `skip:` lines.
## ⚠ `test_selflog_grep_guard` IS IN `hcases` ONLY, AND REGISTERING IT AT ALL IS
## THE POINT: it is the tree's executable INVENTORY of the self-log-at-core
## migration -- its own header says the audit's root-cause finding, *"we logged
## verb X, but only from the menu, not the key"*, recurred three or more times
## AFTER being named, because human discipline does not hold -- and until issue
## 1620 it gated NOTHING, being one of the 334-of-418 headless suites in neither
## list. Issue 1620 added two rows to it (the `select_all` core site and the
## `unselect_all` branch site), and CLAUDE.md's bounded rule is that a suite you
## add a fence to, you register in the same change.
## WHY NOT `dcases`: every row is a static scan of source text plus one runtime
## canary, and none of them opens a window. ⚠ AND WHAT THIS ARM MEASURES IS THE
## STATIC SCANS ONLY -- the hcases loop passes no `--logdir`, so S5's runtime
## canary takes its "skipped: no --logdir" arm, which that suite writes as a
## PASSING check rather than a lowercase `skip:` line, so the verdict cannot say
## it did not run. S5 runs under `full_audit.sh`'s `logdir_tests` entry and nowhere
## else; that is pre-existing and was not changed here.
## ⚠ Registering it also required its epilogue: it printed only `RESULT: ALL PASS`
## with no pass counter, which `banner_complete` cannot score. A counter and an
## `OVERALL: ok ($npass checks)` line were added additively -- see the comment at
## that suite's verdict block.
## ⚠ `test_calc_skeleton`, `test_calc_widgets` AND `test_calc_buffer` ARE
## `dcases` ENTRIES AND DELIBERATELY NOT `hcases` ONES (issue 1626). The
## Calculator is Tk, and all three gate on `::has_x`: measured 2026-09-30 at
## 621c1ff5 on this tree, `test_calc_skeleton`'s headless arm prints
## `RESULT: ALL PASS (0 checks)` -- a hollow pass its own source comment flags as
## such -- and `test_calc_widgets` prints `RESULT: SKIP (no X: ...)`. An `hcases`
## entry for either would spend a whole case measuring NOTHING, which is the
## inverse of the defect 1626 is about.
## ⚠ `test_calc_buffer` IS PLAN PHASE 2's BEHAVIOUR FENCE and was added the same
## way, with its epilogue checked against `banner_complete` BEFORE it was
## registered rather than after: captured on both arms through the real binary and
## fed to the predicate this file sources, the display arm answers 1 and the
## headless arm 0, and `regression_case_failed 0 <display body>` answers 0. That
## asymmetry IS the reason for `dcases` only, and it is the check issue 1626 exists
## because nobody ran. Its no-X path copies `test_calc_widgets`' `RESULT: SKIP`
## spelling and claims no completion, for the same reason. Phase 2 also RESTATED,
## in place, the phase-1 inertness bands of the other two -- `S19`/`S22` in the
## skeleton and `CW13` in the inventory -- because the twelve operator keys,
## ClrBuf, Undo and Redo are no longer inert; both suites' check totals moved up
## by the rows that restatement added, and neither lost a row.
## ⚠ REGISTERING THEM AT ALL REQUIRED FIXING THEIR EPILOGUES FIRST, and that is
## the whole of issue 1626: both printed only `RESULT: ALL PASS (N checks)`, which
## `banner_complete` (tests/banner_rule.tcl -- the ONLY Tcl reader, and the one
## this file sources) cannot score, so every passing check in both suites gated
## NOTHING for a month while `run_suites.sh` and `full_audit.sh` -- the two
## readers that are not the gate -- reported them green. (No count here either:
## the sum was the two suites' then-current totals and both move with the phase;
## issue 1626's own table carries the dated figures.) Same defect as issue 1615's
## `test_wave_sigbrowser*` family. An `OVERALL: ok ($npass checks)` line was added
## additively on the SUCCESS PATH ONLY in each suite, `RESULT:` kept last; see the
## comment at each suite's verdict block. `test_calc_widgets`'s no-X path
## deliberately does NOT claim completion -- a `dcases`-only entry never takes it,
## and a path that announced completion when nothing ran would be a worse defect
## than the one being fixed.
## ⚠ AND NOTHING FENCED THE LISTS THEMSELVES until now. A suite's own green run
## says nothing about whether T1 can score it (1615 cost a red gate proving that),
## so `headless/test_registered_banner_1626` in `hcases` above now LIFTS THESE TWO
## LISTS OUT OF THIS FILE'S OWN TEXT at runtime and asserts that every suite they
## name can emit a line `banner_complete` accepts -- resolving each suite's
## `source` chain, a command-substitution word, and one level of `set`/`append`
## assignment, because the tree emits that line several different ways and a
## one-file text scan reaches only the literal one. No count is quoted here: row
## `RB4` of that suite re-measures the gap every run and prints the names, and
## its own control battery says which spellings it accepts and rejects.
## Its row `RB7` asserts the three entries above are in these lists BY NAME, in
## the manner of row `V57` of `tests/headless/test_op_annot.tcl` -- measured: both
## `dcases` entries deleted and the fence still said ALL PASS until that row
## existed. Its row `RB6` asserts the converse for `hcases`: no `hcases` entry may
## take a whole-file no-X early exit from which no banner is reachable -- proc
## calls and the source chain followed, the same machinery the whole-file question
## uses -- which is the shape both calculator suites have, because `RB2` is
## arm-blind (limit `L6`) and would stay green while T1 scored such a case a
## HARNESS failure. ⚠ THAT IS ONE SHAPE ON ONE ARM, not a general guarantee: `L6`
## in that file's header names what it does not read, and T1's own `HARNESS:` line
## is still the backstop. It is in `hcases`, so
## it also checks itself. ⚠ IT IS DELIBERATELY
## NOT A ROW IN section K of `tests/headless/test_audit_classifier.tcl`, which is
## where the three banner READERS are locked together and was the obvious home:
## that suite is in NEITHER list, so a fence placed there would gate nothing --
## issue 1626's own defect one level up.
## ⚠ Do not predict this entry's effect on the trailer's `skips=` figure: neither
## calculator suite emits a lowercase `skip:` line on any arm (measured, all four
## runs), and `summarize_all`'s own arm is `regexp {^skip:}`.
## ⚠ `test_fluid_editing` IS IN **BOTH** LISTS, AND THE `hcases` ENTRY ALONE
## MEASURED NOTHING (issue 1641). That loop hard-codes --nogui, where this suite's
## X gate takes a whole-file early exit printing `RESULT: SKIP (no X)` and
## `OVERALL: ok` -- exit 0 plus a banner, so the case PASSED having run ZERO rows,
## and the verdict carried the words "SKIP (no X)" with no number saying a
## registered case measured nothing. EVERY gesture row runs on the DISPLAY arm,
## which nothing was registered to run, and one of them had been RED there: `FE8`
## pressed a hardcoded schematic point that `sch2scr` rounded 4.3 degrees off its
## own arc's start angle, at a zoom-out added by a change titled for making
## endpoint selection more PRECISE. Its press is now derived from the arc's own
## geometry and the behaviour it fences was measured intact.
## The `hcases` entry STAYS. It is the crash guard: the gesture path dereferences
## the absent `.drw` canvas and SIGSEGVs under --nogui, so the gate must keep
## proving that the self-skip still fires.
## MEASURED BEFORE THIS ENTRY WENT IN, on both of the suite's real captures taken
## with the two loops' own command spellings, scored by `banner_complete` from
## tests/banner_rule.tcl and by `summarize_all` LIFTED out of this file's own text:
## display arm 28 `ok:` rows, exit 0, banner_complete 1, banner_died 0,
## regression_case_failed 0, summarize_all counted_failures 0 / skips 0 in a
## THREE-line block (`RESULT: ALL PASS (28 checks)`); `--nogui` arm 0 rows, exit 0,
## banner_complete 1, the same three-line block (`RESULT: SKIP (no X)`). So this
## entry costs one case, one block, no counted failure and NO `skip:` line -- the
## self-skip is announced with an UPPERCASE `SKIP:` and `summarize_all`'s own arm
## is `regexp {^skip:}`, the same mechanism `test_replay_door_1619` and
## `test_add_wire_label` reached 8 by. DERIVED, not predicted; read the trailer.
## ---------------------------------------------------------------------------
## THE VERDICT NAMES ITSELF, AND NOBODY IS REFUSED (ruling R1, re-decided
## 2026-09-17; doc/claude/harness_concurrency_batch/DECISIONS.md)
## ---------------------------------------------------------------------------
## `results.log` is the name CLAUDE.md's reading instructions, doc/claude/ledger/
## crew.js and the user all spell, so it stays exactly where it is. What changed
## is that NO RUN WRITES THROUGH IT: each run fills its own `results.<pid>.log`
## and copies that onto the canonical name when it is complete. The canonical
## file therefore always holds ONE run's whole answer -- the most recent
## completed one -- instead of a mixture or a truncation, and two runs never
## contend for the file they are still filling.
##
## ⚠ THE PREVIOUS DESIGN REFUSED THE SECOND RUN AND THE USER REJECTED THAT
## SHAPE: "Why not make it fault-tolerant and find a way for both runs to
## proceed? Innovation and progress are about having one's cake and eating it."
## They were right. The constraint the whole choice rested on turned out to be a
## FILENAME CONVENTION, not a property of the system.
##
## ⚠ THROUGHPUT IS NOT THE REASON, AND THE SIGN DEPENDS ON THE WORKLOAD. What
## this buys is that no crew is ever told its verification cannot run right now.
## Anyone who reads it as a speed optimisation will reach for it in the wrong
## place -- which is why the two measurements below are given together: they
## disagree in SIGN, so either one quoted alone is a claim about the other.
##   * a staggered pair of golden CASES: both answers at 64.4 s concurrent
##     against 53.7 s back-to-back -- 20% WORSE, because `open_close` already
##     fans out 16 xargs workers, so a second copy is pure contention.
##   * a staggered pair of FULL T1 runs: both answers at 435 s concurrent
##     against 771 s back-to-back -- ~44% BETTER, because a full run has long
##     serial stretches that interleave into this 20-core box's idle cores. Each
##     individual run still costs ~12% more wall (426-431 s vs 382-389 s).
## Measured 2026-09-17, doc/claude/harness_concurrency_batch/receipts/V4.md.
## The banner below reports the FULL-T1 figures, because a second run of this
## driver is a full T1 -- it said "20% SLOWER" until V4 measured it back-to-back
## rather than deriving it, and that sentence was printed to every crew.
set log_fn     "results.log"          ;# canonical: the most recent COMPLETED run
set run_log_fn "results.[pid].log"    ;# this run's own answer, never shared

## The four running totals the trailer reports.
## ⚠ NONE OF THEM EXISTED. summarize_all returned nothing and its num_fail was
## local, so this driver has never known its own answer -- which is why a
## trailer had to be BUILT rather than merely printed, and why every reader has
## had to re-derive the count by grepping the file afterwards.
set t1_cases    0   ;# cases ENTERED -- one per "Start ..." line
set t1_blocks   0   ;# "Total num fail:" blocks written into the verdict
set t1_failures 0   ;# counted failures: the number whose baseline is ZERO
set t1_skips    0   ;# `skip:` lines carried into the verdict (issue 1487) -- NEVER counted

## $fn is the file to READ; $label is the name to PRINT as the block header.
##
## ⚠ THEY ARE SEPARATE ARGUMENTS ON PURPOSE, AND THIS IS ISSUE 1478 §3's TRAP.
## The per-case file NAME GOES INTO THE VERDICT -- this proc's first act is to
## write it as the block header. Pid-qualify the read name naively and every
## block header in results.log grows a pid: the verdict's CONTENTS change, the
## byte-determinism a green run has today is gone, and any reader keying on the
## literal `headless/<name>.disp.log` stops matching.
##
## 1478 proposed publishing each log back to its canonical name BEFORE
## summarizing. That fixes the header and PUTS THE RACE BACK: between the rename
## and the read, the other run can publish its own file onto that same name and
## be scored instead. Reading the private name while printing the public one is
## what closes both at once, and it is one extra argument.
##
## ⚠ AND IT IS THE VERDICT'S ONLY WRITER OF COVERAGE, WHICH IS ISSUE 1487.
## Until then this proc copied exactly two kinds of line out of a case log --
## the four counted shapes, and the uncounted NOGOLD/NODISPLAY notes -- so a
## case that could not run six of its rows and one that ran every row left
## IDENTICAL blocks: the log name, then `Total num fail: 0`. Measured on the
## stage-F gate that closed the outsider-fixes batch: 8 `skip:` lines in the
## case logs, 0 in the verdict, `test_ase_converge_1459` reporting 70 checks
## where a home with the fork ngspice gets 76 -- and the verdict saying ZERO
## with nothing to distinguish it from the run that got all 76.
##
## That is the 0147 rule again, one level down. 0147 was "a case that verified
## NOTHING must not read as a pass"; this is "a case that verified LESS must not
## read as a case that verified everything". Both are answered the same way:
## print it, loudly, and do not count it.
##
## ⚠ THE ORDER OF THE BRANCHES IS THE SAFETY PROPERTY, NOT A STYLE CHOICE. The
## counted arm is tested FIRST, so the four counted shapes cannot gain or lose a
## member: a `skip:` line whose reason happens to end in the word FAIL scores
## exactly as it scored before this branch existed. Put the skip arm first and
## it becomes an escape hatch -- any suite could hide a failure behind a `skip:`
## prefix. Row V5e pins that by measurement.
##
## ⚠ AND EVERY CARRIED LINE IS TEXT A SUITE WROTE, SO IT IS SANITISED -- see
## t1_carry_line just below, which is this file's own D13.17 rule applied one
## level down.
##
## ONE LINE OF A SUITE'S TEXT, MADE SAFE TO PUT IN THE VERDICT.
##
## The header already defends this invariant for its own user-controlled fields:
## `t1_hdr_word` rewrites `T1-RUN-` to `T1_RUN_` (DECISIONS D13.17) because the
## round-1 regression refuter put a whole forged trailer inside a hostile
## $XSCHEM and got it into a killed run's header, where an unanchored
## `grep T1-RUN-END` -- the natural thing to type -- reads that run as finished.
## Carrying `skip:` and `RESULT:` lines (issue 1487) opened the same door for
## every suite in the tree, and it is not hypothetical: a skip reason that names
## the run's throwaway HOME prints whatever that path contains. MEASURED in item
## E's verify round -- a real suite driven under a HOME whose name held a forged
## `T1-RUN-END ...` produced a verdict carrying TWO lines matching it.
##
## Exactly two structural shapes are rewritten and nothing else:
##
##  1. the sentinel word, as t1_hdr_word does, so only the real trailer and the
##     real header can carry it;
##  2. a `skip:` with no space after the colon, which would otherwise be able to
##     wear the BLOCK-HEADER shape (`^\S+\.log$` -- a whole line, no spaces,
##     ending in `.log`) and make a reader attribute the lines after it to a
##     case that does not exist. D10's contract is `skip: <row> -- <why>` and
##     every emitter in the tree writes the space (measured: zero exceptions
##     across ~40 sites), so this restores the contract rather than editing a
##     suite's words -- and, unlike tightening the regexp to `^skip:\s`, it
##     cannot SILENTLY DROP a future emitter's line, which is the defect 1487 is
##     about. Tightening the regexp would also diverge from run_suites.sh's
##     `grep -E '^skip:'`, and a second spelling of a shared shape is what 0689
##     was.
##
## Nothing else is touched. In particular the SCORING shapes are left alone: a
## `skip:` reason ending in the word FAIL still scores exactly as it did before
## 1487 existed (row V5e), because the counted arm runs first and this proc is
## reached only when printing.
proc t1_carry_line {line} {
  set line [string map {T1-RUN- T1_RUN_} $line]
  regsub {^skip:(\S)} $line {skip: \1} line
  return $line
}

## $extra: counted lines the DRIVER adds to this block without writing them into
## the log first (the display arm's lost-case line: another process may still be
## writing that log). They go under the log's own lines, above `Total num fail:`.
proc summarize_all {fn fd {label {}} {extra {}}} {
  if {$label eq {}} { set label $fn }
  incr ::t1_blocks
  puts $fd "$label"
  set b [catch "open \"$fn\" r" fdread]
  set num_fail 0
  set num_skip 0
  ## The case's LAST `RESULT:` line, held back and printed just above `Total num
  ## fail:` so every block has the same shape and a reader always finds the
  ## check count in the same place.
  ##
  ## ⚠ AND ITS FALLBACK, WHICH IS NOT COSMETIC. This comment used to claim that
  ## an ABSENT line means "the suite never stated a count", and that was false
  ## for two REGISTERED cases: `headless/test_pdk_launcher` ends
  ## `OVERALL: ok (30 checks)` and `headless/test_ihp_sg13g2_libmgr` ends
  ## `OVERALL: ok (67 checks)` -- the counted banner shape banner_complete
  ## tolerates (banner_rule.tcl names both sites) -- and neither prints a
  ## `RESULT:` line at all. So for exactly those two the coverage comparison
  ## 1487 exists to enable still could not be made. MEASURED on a full verdict
  ## of the 87-case tree (`tests/results.1620712.log`): 13 of its 86 blocks
  ## carry no `RESULT:` line, and only these two state a count anywhere; the
  ## other 11 are the three NOGOLD tcases and eight suites ending in a BARE
  ## `OVERALL: ok`, which genuinely state nothing.
  ##
  ## So a banner with a parenthesised trailer is kept as the fallback and used
  ## only when no `RESULT:` line was seen. That adds TWO lines to a full
  ## verdict, not one per block: a bare banner is not carried, because "no count" is the
  ## honest answer there. The predicate is banner_rule.tcl's OWN
  ## `banner_complete`, never a fourth spelling of it -- a copied banner shape
  ## drifts silently, which is the whole of issue 0689 -- plus one clause for
  ## "and it actually carries a trailer".
  set result_line {}
  set banner_line {}
  if (!$b) {
    while {[gets $fdread line] >=0} {
      if { [regexp {FAIL$} $line] || [regexp {GOLD\?$} $line] || [regexp {RESULT\?$} $line] || [regexp {^FATAL} $line]} {
        puts $fd [t1_carry_line $line]
        incr num_fail
      } elseif { [regexp {^(NOGOLD|NODISPLAY)} $line] } {
        # Surface "this case verified NOTHING" in the summary without counting it
        # as a regression (issue 0147). Without this, a case with no baseline
        # reports a bare "Total num fail: 0" and reads exactly like a pass.
        #
        # NODISPLAY is issue 0891's own instance of the same rule: a box with no
        # dev display cannot run the display arm, and turning that into a red
        # would make every headless CI box fail. Turning it into SILENCE is what
        # 0891 actually was, so it is printed, loudly, and not counted.
        puts $fd [t1_carry_line $line]
      } elseif { [regexp {^skip:} $line] } {
        # Issue 1487. `skip: <row> -- <why>` is a suite saying which of its own
        # rows did not run and why (DECISIONS D10 of the outsider-fixes batch
        # made those rows say so by name instead of passing silently).
        # run_suites.sh has printed them under a suite's verdict since D13.11;
        # the regression driver threw them away, so the ONE file CLAUDE.md calls
        # "the only place the answer is" was the only place that could not say
        # what had not been measured.
        #
        # UNCOUNTED, and that is deliberate: a skip is not a failure. Turning
        # lost coverage into a red would make every box without the optional
        # fixtures fail, which is the mistake 0891 made in the other direction.
        puts $fd [t1_carry_line $line]
        incr num_skip
      } elseif { [regexp {^RESULT:} $line] } {
        # The check count, so two verdicts can be compared with `diff` instead
        # of by excavating 88 case logs. This is the half that catches coverage
        # a suite lost WITHOUT saying so: `RESULT: ALL PASS (70 checks)` against
        # a remembered 76 is visible where `Total num fail: 0` is not.
        set result_line $line
      } elseif { [banner_complete $line] && [regexp {\([^)]*\)} $line] } {
        # The fallback for the two banner-only cases -- see `banner_line` above.
        set banner_line $line
      }
    }
    if {$result_line eq {} && $banner_line ne {}} { set result_line $banner_line }
    if {$result_line ne {}} { puts $fd [t1_carry_line $result_line] }
    foreach line $extra { puts $fd [t1_carry_line $line] ; incr num_fail }
    puts $fd "Total num fail: $num_fail"
    close $fdread
  } else {
    # Fail CLOSED (issue 0147): print_results now always writes its log, so a
    # missing one means the case died before reporting. This used to be a
    # non-counting note, which is how 2654 dead jobs summarized as zero failures.
    puts $fd "HARNESS: $label missing ($fn) -- case produced no log (never ran?): FAIL"
    puts $fd "Total num fail: 1"
    set num_fail 1
  }
  incr ::t1_failures $num_fail
  incr ::t1_skips    $num_skip
  return $num_fail
}

source test_utility.tcl  ;# defines $xschem_cmd (used by the headless cases below) + helpers
source banner_rule.tcl   ;# banner_complete / banner_died / regression_case_failed (issue 0689)
source [file join headless dev_display_users.tcl] ;# t1_dev_display_users, shared with xvfb_arm.sh (stage E)

## ⚠ THE CASES WRITE THEIR OWN LOGS, IN THEIR OWN PROCESSES. `tclsh
## open_close.tcl` is a separate pid, so this driver and that case cannot both
## reach for `[pid]` and get the same answer -- the name has to be AGREED.
## print_results reads T1_LOG_TAG out of the environment and t1_run_file (both
## in test_utility.tcl) spells the rule once for both sides. Set before the
## first case starts, and inherited by every child of this interpreter.
## ⚠ EXCEPT IN THE DISPLAY LANE (T1_LANES, see "TWO LANES" below), which is a
## second process of the SAME run: it keeps the tag its run handed it, so the
## display cases it runs write exactly the per-run names a one-lane run writes,
## and the run that scores them reads them where it always has.
## The role is taken from the environment only when all three of its variables
## are there, and they are removed at once, so that no case this lane starts
## (a suite that runs a copy of this driver, say) inherits the role.
set t1_lane {}
if {[info exists ::env(T1_LANE)] && $::env(T1_LANE) eq {display}
    && [info exists ::env(T1_LANE_REC)] && [info exists ::env(T1_LANE_OWNER)]} {
  set t1_lane display
  set t1_lane_rec   $::env(T1_LANE_REC)
  set t1_lane_owner $::env(T1_LANE_OWNER)
}
foreach _v {T1_LANE T1_LANE_REC T1_LANE_OWNER} { catch {unset ::env($_v)} }
if {$t1_lane ne {display}} { set ::env(T1_LOG_TAG) [pid] }

## Restore a canonical name from this run's private one, after the verdict for
## that case is already computed. Same contract as publish_results
## (test_utility.tcl): nothing here can change a result, so a failure is a
## warning and never a death -- the file simply stays under its per-run name.
## ⚠ RENAME, NOT COPY, for the per-case logs: the private name is scratch once
## it has been scored, and leaving 83 of them per run behind would be litter in
## a tree that has already paid for litter (issue 1480). The VERDICT is the
## opposite case and is copied, for the reason given where it is published.
proc t1_publish {priv canon} {
  if {$priv eq $canon || ![file exists $priv]} { return 0 }
  if {[catch {file rename -force $priv $canon} e]} {
    puts "WARNING: could not publish $priv as $canon ($e) -- this run's copy stays there"
    return 0
  }
  return 1
}

## ---------------------------------------------------------------------------
## EVERY CHILD GETS A DEADLINE (issue 1403)
## ---------------------------------------------------------------------------
## This driver had NO timeout on any of its four `exec` sites, so one wedged
## case stopped the whole of T1 for as long as anybody was willing to wait. That
## is not hypothetical: on 2026-09-11 a hand-rolled loop with the same hole sat
## on a hung display-arm suite for EIGHT HOURS AND SEVEN MINUTES
## (doc/claude/code_analysis/a_hung_suite_and_an_unbounded_wait.md). The other
## two drivers have had this all along -- `run_suites.sh` wraps every arm in
## `timeout 200` and `full_audit.sh` in `timeout 300` -- and T1, the one suite
## whose baseline is ZERO, was the one without it.
##
## ⚠ THE DISPLAY ARM IS WHY THE NUMBER IS GENEROUS. `dcases` runs six suites
## under a real X display where a modal dialog can be raised that nothing in a
## `--script` run can click (issue 1375), and a display-arm case is slower than
## its headless twin by a wide margin. 900 s is ~3x full_audit's cap, so it
## bounds a hang without redefining "slow".
##
## ⚠ AND IT SIGNALS THE WHOLE PROCESS GROUP. `timeout` puts the child in its own
## process group and signals the group, so the 16 parallel `xargs` workers that
## `open_close` fans out are reached too -- measured 2026-09-11. Without that a
## kill would orphan them and the next run would inherit the mess.
##
##     T1_CASE_TIMEOUT   seconds per case; 0 disables; unset -> 900
proc t1_timeout {} {
  if {[info exists ::env(T1_CASE_TIMEOUT)]} {
    set v [string trim $::env(T1_CASE_TIMEOUT)]
    if {[string is integer -strict $v] && $v >= 0} { return $v }
  }
  return 900
}
set t1_tmo [t1_timeout]
## The words every child is prefixed with; empty when disabled. --kill-after
## upgrades to SIGKILL for a child that ignores SIGTERM, so "timed out" cannot
## itself become the thing that hangs.
set t1_pre {}
if {$t1_tmo > 0} { set t1_pre [list timeout --kill-after=20 $t1_tmo] }

## ⚠ A TIMEOUT IS A NAMED OUTCOME, NEVER A GAP IN THE LOG. rc 124 is the answer
## "it hung", and it must reach results.log as a counted FAIL that says so --
## otherwise a killed case leaves only whatever it managed to print, which reads
## like a case that merely failed some checks.
proc t1_why {childcode secs} {
  if {$childcode == 124 || $childcode == 137} {
    return "TIMED OUT after ${secs}s and was killed -- nothing after this point ran"
  }
  return "crashed, aborted mid-script, or a check failed"
}

## One header field value, made safe to print (DECISIONS D6). A value with a
## newline in it would start a line of its own, and one ending in `FAIL` would
## make T1-RUN-BEGIN score itself -- so every whitespace or control character
## becomes `_`, and an empty value becomes `-` so the field is never blank.
## ⚠ AND NO VALUE MAY CARRY SENTINEL TEXT (DECISIONS D13.17): `T1-RUN-` becomes
## `T1_RUN_`. The in-tree readers anchor `^T1-RUN-END `, so a header could never
## be mistaken for a trailer by them -- but the round-1 regression refuter put
## `T1-RUN-END cases=87 ...` inside a hostile $XSCHEM and got it into a KILLED
## run's header, where an ad-hoc unanchored `grep T1-RUN-END` (the natural thing
## to type) takes that run as finished.
proc t1_hdr_word {v} {
  regsub -all {[[:space:][:cntrl:]]} $v _ v
  set v [string map {T1-RUN- T1_RUN_} $v]
  if {$v eq {}} { set v - }
  return $v
}

## What `binary=` names (DECISIONS D6, D13.10): the program the cases will
## actually run, resolved the way `exec` resolves it -- auto_execok, then made
## absolute. The field exists for the F10 case (no src/xschem, an installed
## xschem on PATH), and the round-1 header said `binary=xschem` there: the bare
## word, exactly the one case where the reader needs the path. A name that does
## not resolve says so rather than posing as a path.
proc t1_binary_path {cmd} {
  set r [auto_execok $cmd]
  if {[llength $r] == 0} { return "unresolved:$cmd" }
  return [file normalize [lindex $r 0]]
}

## ---------------------------------------------------------------------------
## A PRIVATE Xvfb FOR THE DISPLAY ARM (DECISIONS D8 step 3)
## ---------------------------------------------------------------------------
## Returns {num env-prefix xvfb-pid wm} on success, {} with ::t1_xvfb_why set on
## failure -- `noxvfb` meaning no Xvfb is installed, which is the ONE case the
## arm may report as NODISPLAY.
##
## ⚠ IT IS NUMBERED FROM 100 UP, NEVER `xvfb-run -a`, which starts at :99 and so
## collides with the dev display (F36/0956), and two concurrent T1s can race for
## one number. The server's own lock file settles that race: a server that
## loses it exits at once and the next number is tried.
## ⚠ IT RECORDS ITS PID BEFORE WAITING FOR IT, in the run's own throwaway
## (`.xvfb.pid`), so that a T1 killed at any later instant leaves a record the
## next run's sweep (t1_home_sweep) kills it from. A second copy, in a
## devdisplay-shaped state dir `.xvfb/`, is what lets `devdisplay.sh exec` route
## to it -- so DISPLAY is set per exec and never in this process's ::env, which
## headless cases would otherwise inherit (some spawn xschem without --nogui).
set t1_xvfb_why {}

## ---------------------------------------------------------------------------
## THE PRIVATE DISPLAY'S REAPER (DECISIONS D13.15)
## ---------------------------------------------------------------------------
## A T1 that is killed -9 (or OOM-killed, or loses its terminal: Xvfb survives
## a SIGHUP, it only resets) never reaches its own kill, and the round-1
## regression refuter measured the private Xvfb and openbox then living on,
## reparented to init, holding their lock, until some LATER armed run's sweep
## found them 305 s on -- "no leak" only if somebody runs again. So a small
## detached reaper watches every attempt at a private server. It asks whether
## its owner is still THIS process -- the pid AND its start time, because a pid
## alone recycles -- and when the owner is gone it stops the WM and the server
## and exits. It exits on its own too, as soon as the server is gone (the normal
## path: the owner killed it). It kills only what it can identify: a process
## carrying this attempt's tag (below). The next run's sweep stays the backstop,
## by the sweep's own rule (D13.7): the program's name AND a HOME in its
## /proc/<pid>/environ that is exactly the run directory.
## ⚠ `env -i PATH=...`: it inherits no HOME and none of the harness variables,
## so nothing that looks for a process by this run's HOME mistakes it for part
## of the run -- and `setsid`, where there is one, so that a signal to T1's
## process group (a terminal's hangup) does not take the reaper with it.
## A ZOMBIE OWNER IS A DEAD ONE: a T1 killed -9 lingers in /proc as state Z,
## start time intact, until its parent reaps it -- which a parent that is not a
## shell may not do for a long time (measured: the reaper waited on one for
## over 20 s in row H6 of test_home_isolation.tcl before this line).
## ⚠ IT STARTS BEFORE THE SERVER IS EXEC'D, AND KNOWS IT BY A TAG (D17.7, D20.5).
## Round 2 started it after the up-check, and the round-2 regression refuter
## measured that window at 130-138 ms: a T1 killed -9 inside it left Xvfb :100
## serving for five minutes. Round 3 started it the instant `exec` returned the
## server's pid -- which still left a window, sub-millisecond but real, between
## the exec and the reaper's fork in which a killed T1 left a server that
## nothing watched and nothing recorded (the round-3 regression refuter read it
## off the source; the sweep kills only a RECORDED pid). So now, as the shell
## arm does (xvfb_arm.sh, XSCHEM_TEST_XVFB_TAG), the reaper is started FIRST,
## with a tag unique to this attempt, and the server and its WM are exec'd with
## XSCHEM_TEST_T1_XVFB_TAG=<tag> in their environment. There is then no instant
## at which a server of this run exists with nobody watching: until the record
## names it, the reaper finds it by the tag.
## Its three phases:
##   1. wait (bounded, 10 s) for THIS attempt's server -- the pid the record
##      names, argv[0] Xvfb AND carrying the tag -- watching the owner meanwhile;
##      an owner alive at the end of the wait with no server means the exec
##      failed, and the reaper simply exits;
##   2. while the owner lives, check every $poll s (T1_XVFB_REAPER_POLL, default
##      5) that the server is still there; the normal exit is the owner having
##      stopped it;
##   3. once the owner is gone, stop EVERYTHING carrying the tag -- Xvfb, the
##      WM, and a server still in its `env` stage (the tag is then an argv word)
##      -- rescanning until the scan comes back empty twice, then remove the
##      display's lock if it names a server it stopped.
## Identity is the tag (DECISIONS D13.7): nothing else on the machine carries it.
## ⚠ The poll only bounds how long an ABANDONED attempt's reaper would linger if
## nobody stopped it (t1_private_reaper_stop does, synchronously), and how long a
## killed owner goes unnoticed. Row H7b of test_home_isolation.tcl sets it to 60
## so that a reaper left behind is still there to be seen (the round-3 S14 row).
## ⚠ EACH REAPER RECORDS ITSELF IN ITS OWN FILE, `.xvfb/reaper.<its pid>.pid`, and
## removes it when it exits: a lost race makes two attempts, so two reapers, and
## one shared `reaper.pid` named whichever wrote LAST -- not necessarily the one
## still running (t1_home_kill_xvfb stops every one it finds recorded).
## Positional: $1 owner pid, $2 its start time, $3 run dir, $4 the attempt's
## tag, $5 display number, $6 the configured WM's name (or none), $7 the poll.
set t1_reaper_sh {
o=$1 ost=$2 rd=$3 tg=$4 n=$5 wn0=${6:-none} poll=${7:-5}
case "$poll" in ''|*[!0-9]*|0) poll=5 ;; esac
echo $$ > "$rd/.xvfb/reaper.$$.pid" 2>/dev/null
st() { s=$(cat "/proc/$1/stat" 2>/dev/null) || return 1; s=${s##*) }; case "$s" in Z*) return 1 ;; esac; set -- $s; printf '%s' "${20}"; }
tagged() {
  tr '\0' '\n' < "/proc/$1/environ" 2>/dev/null | grep -qxF "XSCHEM_TEST_T1_XVFB_TAG=$tg" && return 0
  tr '\0' '\n' < "/proc/$1/cmdline" 2>/dev/null | grep -qxF "XSCHEM_TEST_T1_XVFB_TAG=$tg"
}
ours() {
  s=$(cat "/proc/$1/stat" 2>/dev/null) || return 1
  s=${s##*) }; case "$s" in Z*) return 1 ;; esac
  a=$(tr '\0' '\n' < "/proc/$1/cmdline" 2>/dev/null | head -n 1)
  [ -n "$2" ] && [ "${a##*/}" = "$2" ] || return 1
  tagged "$1"
}
bye() { rm -f "$rd/.xvfb/reaper.$$.pid"; exit 0; }
sp=
trap '[ -n "$sp" ] && kill $sp 2>/dev/null; exit 0' TERM
xp=
i=0
while [ $i -lt 100 ]; do
  [ "$(st "$o")" = "$ost" ] || break
  x=$(tr -cd 0-9 < "$rd/.xvfb.pid" 2>/dev/null)
  if [ -n "$x" ] && ours "$x" Xvfb; then xp=$x; break; fi
  sleep 0.1; i=$((i+1))
done
if [ "$(st "$o")" = "$ost" ]; then
  [ -n "$xp" ] || bye
  while :; do
    [ "$(st "$o")" = "$ost" ] || break
    ours "$xp" Xvfb || bye
    sleep "$poll" & sp=$!; wait $sp; sp=
  done
fi
w15=$(printf '%s' "${wn0##*/}" | cut -c1-15)
k=TERM r=0 e=0 xs=
while [ $r -lt 14 ]; do
  f=
  for d in /proc/[0-9]*; do
    c=; read -r c < "$d/comm" 2>/dev/null
    case "$c" in Xvfb|env) ;; *) [ "$wn0" != none ] && [ -n "$c" ] && [ "$c" = "$w15" ] || continue ;; esac
    p=${d#/proc/}
    [ "$p" != "$$" ] || continue
    tagged "$p" || continue
    f="$f $p"
    [ "$c" = Xvfb ] && xs="$xs $p"
    kill -$k "$p" 2>/dev/null
  done
  if [ -z "$f" ]; then e=$((e+1)); [ $e -ge 2 ] && break; else e=0; fi
  [ $r -ge 6 ] && k=KILL
  sleep 0.5; r=$((r+1))
done
lk=$(tr -cd 0-9 < "/tmp/.X$n-lock" 2>/dev/null)
for x in $xs; do
  if [ "$lk" = "$x" ] && [ -z "$(st "$x")" ]; then rm -f "/tmp/.X$n-lock"; fi
done
bye
}
proc t1_private_reaper {rd tag n {wm none}} {
  if {![file isdirectory /proc/self]} { return }
  set ost [t1_self_starttime]
  if {![string is integer -strict $ost]} { return }
  set path /usr/bin:/bin
  if {[info exists ::env(PATH)] && $::env(PATH) ne {}} { set path $::env(PATH) }
  set sid {}
  if {[auto_execok setsid] ne {}} { set sid setsid }
  set poll 5
  if {[info exists ::env(T1_XVFB_REAPER_POLL)] && [string is integer -strict $::env(T1_XVFB_REAPER_POLL)]
      && $::env(T1_XVFB_REAPER_POLL) >= 1 && $::env(T1_XVFB_REAPER_POLL) <= 3600} {
    set poll $::env(T1_XVFB_REAPER_POLL)
  }
  set rp {}
  catch {set rp [exec env -i PATH=$path {*}$sid sh -c $::t1_reaper_sh xschem-t1-reaper [pid] $ost $rd $tag $n [file tail $wm] $poll \
           </dev/null >/dev/null 2>/dev/null &]}
  return $rp
}
## This process's start time (field 22 of /proc/self/stat), or {}.
proc t1_self_starttime {} {
  if {[catch {set f [open /proc/[pid]/stat r]; set st [read $f]; close $f}]} { return {} }
  return [lindex [string range $st [expr {[string last ")" $st] + 2}] end] 19]
}
## Stop the reaper of an ATTEMPT this arm abandons (a lost race, a server that
## never answered): it watches a server that is gone and would otherwise linger
## until its next 5 s poll -- measured in four-way concurrent runs as a reaper
## still alive after the run (row H1b). Only the process `exec` returned, and
## only while its own command line still names the marker and this run dir.
proc t1_private_reaper_stop {rp rd} {
  if {![string is integer -strict $rp] || ![t1_home_pid_running $rp]} { return }
  if {[catch {set f [open /proc/$rp/cmdline r]; fconfigure $f -translation binary
              set c [split [read $f] \x00]; close $f}]} { return }
  if {[lsearch -exact $c xschem-t1-reaper] < 0 || [lsearch -exact $c $rd] < 0} { return }
  t1_home_kill $rp
}

## ---------------------------------------------------------------------------
## IS THE DEV DISPLAY IN USE BY SOMEONE ELSE? (backlog 2026-11-12, stages B, E)
## ---------------------------------------------------------------------------
## t1_dev_display_users and its /proc readers live in
## tests/headless/dev_display_users.tcl, sourced at the top of this file, so
## that xvfb_arm.sh (run_suites.sh, full_audit.sh, gated_xschem.sh) asks the
## SAME question by the same code rather than by a copy that can drift. The
## rule and its exclusions are documented there.

proc t1_private_xvfb {dd} {
  set ::t1_xvfb_why {}
  if {[auto_execok Xvfb] eq {}} { set ::t1_xvfb_why noxvfb ; return {} }
  if {![file executable $dd]} {
    set ::t1_xvfb_why "$dd is missing, so nothing could be routed to a private display"
    return {}
  }
  set rd [t1_home_run_dir]
  if {$rd eq {}} {
    set ::t1_xvfb_why "no run directory could be made under [t1_home_root] to record it in"
    return {}
  }
  set sd [file join $rd .xvfb]
  file mkdir $sd
  set scr 1920x1080x24
  if {[info exists ::env(DEVDISPLAY_SCREEN)] && $::env(DEVDISPLAY_SCREEN) ne {}} {
    set scr $::env(DEVDISPLAY_SCREEN)
  }
  set wm openbox
  if {[info exists ::env(DEVDISPLAY_WM)] && $::env(DEVDISPLAY_WM) ne {}} { set wm $::env(DEVDISPLAY_WM) }
  set tried 0
  for {set n 100} {$n < 200} {incr n} {
    if {[t1_display_lock_held $n] || [file exists /tmp/.X11-unix/X$n]} { continue }
    incr tried
    ## HOME = the run directory that records it, in every mode (D13.7): the
    ## record and the process then name each other, and a sweep or reaper
    ## that finds a pid in the record kills it only if its HOME says so.
    ## ⚠ -noreset (S2c-R2-I). An X server resets when its LAST client goes, and
    ## the up-check below and the WM's claim wait are all short-lived clients
    ## (xdpyinfo, xprop, xlsclients) that come and go before openbox has
    ## connected -- so openbox can arrive in the middle of a reset and die with
    ## "Failed to open the display" (measured: 12 of 360 starts under that exact
    ## client sequence, 0 of 360 with -noreset; H6 saw it as `wm 0`, and the arm
    ## then ran WM-LESS). The persistent dev display never resets either: its
    ## openbox stays connected.
    ## ⚠ THE REAPER FIRST, THEN THE SERVER (D17.7, D20.5; see t1_reaper_sh). The
    ## tag names THIS attempt -- this run, this number, this instant -- and rides
    ## into the server's and the WM's environment, so a T1 killed at any moment
    ## after this line leaves nothing the reaper cannot find, record or no record.
    set tag "t1.[pid].[t1_self_starttime].$n.[clock microseconds]"
    set rp [t1_private_reaper $rd $tag $n $wm]
    if {[catch {exec env HOME=$rd XSCHEM_TEST_T1_XVFB_TAG=$tag Xvfb :$n -screen 0 $scr -nolisten tcp -noreset </dev/null >/dev/null 2>/dev/null &} xp]} {
      t1_private_reaper_stop $rp $rd
      set ::t1_xvfb_why "Xvfb would not start: $xp"
      return {}
    }
    foreach f [list [file join $rd .xvfb.pid] [file join $sd xvfb.pid]] {
      set h [open $f w] ; puts $h $xp ; close $h
    }
    set h [open [file join $sd display] w] ; puts $h :$n ; close $h
    set penv [list env XSCHEM_DEVDISPLAY_DIR=$sd DEVDISPLAY_NUM=$n]
    set up 0
    set lost {}
    for {set i 0} {$i < 100} {incr i} {
      if {![t1_home_pid_running $xp]} { break }
      ## THE LOCK SAYS WHOSE THE NUMBER IS, and it says so before any server
      ## answers: a lock naming another pid means ours lost the race, whether
      ## or not it has exited yet. (devdisplay.sh's `status` now applies the same
      ## rule -- D17.6 -- so it would never call a slow loser up, and waiting
      ## for it to would cost this arm its 10 s bound and then its display.)
      set lk [t1_home_read_int /tmp/.X$n-lock]
      ## (a lock of a dead process is no one's win: our server is about to take it over, issue 2437)
      if {$lk ne {} && $lk ne $xp && [t1_home_pid_running $lk]} { set lost $lk ; break }
      if {![catch {exec {*}$penv $dd status >/dev/null 2>/dev/null}]} { set up 1 ; break }
      after 100
    }
    if {$lost eq {} && $up && [t1_home_read_int /tmp/.X$n-lock] ne $xp} { set lost [t1_home_read_int /tmp/.X$n-lock] }
    ## ⚠ "UP" MUST MEAN *OUR* SERVER ANSWERS, AND ONLY ITS LOCK SAYS WHOSE IT IS
    ## (the D13.14 identity rule; S2c-R2-I). `devdisplay.sh status` asks two
    ## separate questions -- is the recorded pid alive and named Xvfb :$n, and
    ## does SOMETHING answer on :$n -- and two runs that pick the same free
    ## number in the same instant get "yes" to both: the server that loses the
    ## lock does not exit at once (measured: still alive 1.5 s later, 3 of 30
    ## synchronized pairs), while the winner's answers. Both runs then called
    ## the winner's display their own, the loser's openbox lost the screen to
    ## the winner's, and the loser's display cases ran on a server the other
    ## run would kill when IT finished. So: the lock must name the pid we
    ## started, or this number went to someone else -- stop ours, try the next.
    if {$lost ne {}} {
      puts "display arm: :$n went to a concurrent run (its lock names $lost, not our $xp); trying the next number"
      t1_home_kill $xp
      t1_private_reaper_stop $rp $rd
      catch {file delete -- [file join $rd .xvfb.pid] [file join $sd xvfb.pid]}
      if {$tried >= 20} { break }
      continue
    }
    if {!$up} {
      catch {file delete -- [file join $rd .xvfb.pid] [file join $sd xvfb.pid]}
      t1_private_reaper_stop $rp $rd
      if {[t1_home_pid_running $xp]} {
        ## Running but never answering is not a lost race, and trying twenty
        ## more numbers would cost the run minutes to learn the same thing.
        t1_home_kill $xp
        set ::t1_xvfb_why "Xvfb :$n started but did not answer within 10 s"
        return {}
      }
      ## It exited: another server took :$n first. Try the next number.
      if {$tried >= 20} { break }
      continue
    }
    set wmname none
    if {$wm ne {none} && [auto_execok $wm] ne {}} {
      ## Short-lived like its server, and harness state rather than anything
      ## under test, so it gets the RUN's directory as its home in every mode
      ## -- including XSCHEM_TEST_HOME=real, where HOME is the tester's own and
      ## openbox would otherwise leave ~/.cache/openbox there (measured). Its
      ## cache goes with the run directory.
      if {![catch {exec env -u XDG_CACHE_HOME -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_STATE_HOME \
                        HOME=$rd DISPLAY=:$n XSCHEM_TEST_T1_XVFB_TAG=$tag $wm </dev/null >/dev/null 2>/dev/null &} wp]} {
        set h [open [file join $sd wm.pid] w] ; puts $h $wp ; close $h
        set h [open [file join $sd wm] w] ; puts $h [file tail $wm] ; close $h
        set wmname [file tail $wm]
        ## A toplevel mapped before the WM owns the screen is never reparented
        ## (devdisplay.sh's _wm_claimed), so wait for the claim, bounded.
        if {[auto_execok xprop] ne {}} {
          for {set i 0} {$i < 50} {incr i} {
            if {![catch {exec xprop -display :$n -root _NET_SUPPORTING_WM_CHECK 2>/dev/null} o] \
                  && [string match {*window id #*} $o]} { break }
            if {![t1_home_pid_running $wp]} { set wmname "none ($wm died)" ; break }
            after 100
          }
        }
      }
    }
    set h [open [file join $sd screen] w] ; puts $h $scr ; close $h
    return [list $n $penv $xp $wmname]
  }
  set ::t1_xvfb_why "Xvfb is installed but no display number from :100 up could be started ($tried tried)"
  return {}
}

## ---------------------------------------------------------------------------
## TWO LANES (T1_LANES; the user's choice of 2026-11-28)
## ---------------------------------------------------------------------------
## T1 ran every case one after another and kept two or three CPUs busy. With
## T1_LANES=2 the display arm (`dcases`) runs in a
## second process -- the DISPLAY LANE, this same file re-entered with
## T1_LANE=display -- while this process runs the headless arm (`hcases`), so
## the two arms cost the longer of the two instead of their sum. Two lanes and
## no more: the two arms are the two halves that were already separate.
##
##     T1_LANES   1 = one lane: the serial run exactly as it was.
##                2 = two lanes, when the conditions below hold.
##                Unset -> 2 (the default; section VL of
##                test_regression_concurrency_1476.tcl holds it). Anything
##                else -> 1, and said so: an unknown value falls to the shape
##                this file always had.
##
## WHAT DOES NOT CHANGE, AND WHY IT CANNOT:
##   * THE VERDICT. Only this process writes it, and it writes every block
##     itself, in registration order. The display lane only RUNS its cases and
##     records each one's exit status in its record (`done <i> <rc> <case>`);
##     the `dcases` loop below waits for that record and then scores the case
##     with the same banner rule, the same summarize_all and the same counters a
##     one-lane run uses -- after the `hcases` loop has written its blocks. So
##     the blocks, their order, the counts and the trailer are a one-lane run's.
##   * A KILLED RUN. The trailer is still written by this process alone, last.
##     The lane watches its run (pid AND start time) before every case and stops
##     when the run is gone; a lane that dies leaves each case it never recorded
##     scored HERE as a COUNTED failure that says so, never as a gap. Nobody
##     stops the case a dead lane was running: it runs on to its own end or
##     its own timeout, on the lane's display, and no later run is told of it.
##   * THE SAFETY ARMS. The lane's children are the `dcases` loop's own, built on
##     the same line and routed through `$dd exec`; the lane process itself is
##     started with DISPLAY removed (row X5 of test_home_isolation.tcl).
## ISOLATION BETWEEN THE LANES:
##   * HOME. The lane is started with HOME set to the REAL home, so its own
##     t1_arm_home arms a FRESH throwaway -- not a nested reuse of this run's:
##     created by its arm, `.owner` naming the lane's pid, deleted by the lane's
##     own release, swept by the next run if the lane is killed. Its XDG_* are
##     repointed into it by the same arm.
##   * THE DISPLAY. The lane chooses the display arm's display with the code a
##     one-lane run uses (the dev display, or a private Xvfb recorded in ITS run
##     directory and reaped on ITS death). This process takes a PRIVATE Xvfb of
##     its own, before it starts the lane, for the `hcases` rows that route one display
##     child through `devdisplay.sh exec` ($dd_hcvars) -- so no window of the
##     headless arm can land on a display a pixel suite of the display arm is
##     reading. A run that cannot get that display runs one lane: a lane that
##     cannot be isolated is not started.
##   * Two lanes also need a THROWAWAY home (XSCHEM_TEST_HOME=real or =<dir> is
##     one home the tester chose, and two lanes would share it), /proc (to watch
##     each other by), Xvfb, and BOTH lists non-empty. Short of any, one lane.
## ⚠ THE DECISION IS MADE TWICE, ON PURPOSE. Before the header, with no side
## effect, so that `lanes=` says what the run SETS OUT to do (as `planned_cases=`
## does); then after the `tcases` loop, where the headless arm's display and the
## lane are started. A driver COPY's case lists are set just before that loop
## (the fixtures of test_t1_display_arm, test_home_isolation and
## test_regression_concurrency_1476 inject them there), so a copy whose list is
## empty runs one lane under a header that planned two; and a run whose own
## display will not start falls back to one lane. So does a run with no run
## directory, or whose lane will not start (t1_lane_spawn). Each of these says
## so on stdout, in a line starting `lanes:`; the verdict file alone cannot
## tell a header `lanes=2` that ran one lane.
set t1_lanes      1      ;# what this run sets out to do: 1 or 2
set t1_lane_henv  {}     ;# the headless arm's own private display, as dd_env spells one
set t1_lane_pid   {}     ;# the display lane's pid
set t1_lane_lost  {}     ;# why the display lane ended without a case, once it has
set t1_lane_seen  0      ;# when this run last saw the lane's record move (or started the lane)
set t1_script     [file normalize [info script]]
proc t1_lanes_knob {} {
  if {![info exists ::env(T1_LANES)] || [string trim $::env(T1_LANES)] eq {}} { return [list 2 {}] }
  set v [string trim $::env(T1_LANES)]
  if {$v eq {1} || $v eq {2}} { return [list $v {}] }
  return [list 1 "T1_LANES=$::env(T1_LANES) is not 1 or 2"]
}
## Why this run cannot have two lanes, or {} when it can.
proc t1_lane_why_not {} {
  if {![llength $::hcases] || ![llength $::dcases]} { return "one of the two arms has no cases" }
  if {![file isdirectory /proc/self]} { return "there is no /proc to watch the display lane by" }
  if {[t1_home_kind] ne {throwaway}} {
    return "the test home is `[t1_home_kind]` (XSCHEM_TEST_HOME), one home that two lanes would share"
  }
  if {[auto_execok Xvfb] eq {}} { return "no Xvfb is installed for the headless arm's own display" }
  return {}
}
## Before the header: decide what the run sets out to do, which `lanes=` states.
## Nothing is started here.
proc t1_lane_prepare {} {
  lassign [t1_lanes_knob] want note
  if {$note ne {}} { puts "lanes: $note -- running one lane" }
  if {$want != 2} { return }
  set why [t1_lane_why_not]
  if {$why ne {}} {
    puts "lanes: T1_LANES=2 was asked for, but $why -- running one lane, the two arms one after the other"
    return
  }
  set ::t1_lane main
  set ::t1_lanes 2
}
## Back to one lane: the headless arm's display goes, and the arms run in turn.
proc t1_lane_abandon {why} {
  puts "lanes: $why -- running one lane, the two arms one after the other"
  if {[llength $::t1_lane_henv]} { catch {t1_home_kill_xvfb [t1_home_run_dir]} }
  set ::t1_lane_henv {}
  set ::t1_lane {}
  set ::t1_lanes 1
}
## After the `tcases` loop: the headless arm's own display, then the display lane.
proc t1_lane_spawn {dd} {
  set why [t1_lane_why_not]
  set rd [t1_home_run_dir]
  if {$why eq {} && $rd eq {}} { set why "there is no run directory to keep the lane's record in" }
  if {$why ne {}} { t1_lane_abandon "the display lane was not started: $why" ; return }
  set px [t1_private_xvfb $dd]
  if {![llength $px]} {
    t1_lane_abandon "the headless arm's own display would not start ($::t1_xvfb_why)"
    return
  }
  lassign $px n penv xp wm
  set ::t1_lane_henv $penv
  puts "lanes: the headless arm's display rows get a PRIVATE Xvfb :$n of their own (pid $xp, wm $wm)"
  set ::t1_lane_rec [file join $rd lane.display]
  catch {file delete -- $::t1_lane_rec}
  ## ⚠ HOME=<the real home>: the lane's own arm then makes it a throwaway of its
  ## own. `-u DISPLAY`: nothing the lane starts may inherit the launching shell's
  ## screen (its display children are routed through `$dd exec` regardless).
  set lanecmd [list env -u DISPLAY HOME=$::t1_home(real) T1_LANE=display T1_LANE_REC=$::t1_lane_rec \
                    T1_LANE_OWNER=[pid].[t1_self_starttime] tclsh $::t1_script]
  if {[catch {eval exec $lanecmd >@stdout 2>@stderr &} lp] || ![string is integer -strict $lp]} {
    t1_lane_abandon "the display lane would not start ($lp)"
    return
  }
  set ::t1_lane_pid $lp
  set ::t1_lane_seen [clock seconds]
  puts "lanes: 2 -- the display arm runs beside the headless arm, in a lane of its own (pid $lp)"
}
## Is $p still the display lane this run started? Its exec-time environment names
## this run's record -- a pid alone recycles.
## ⚠ ENVIRONMENT OR COMMAND LINE: until `env` has exec'd tclsh the marker is
## one of env's arguments, and after that it is in tclsh's environment.
proc t1_lane_is_mine {p} {
  if {![t1_home_pid_running $p]} { return 0 }
  foreach w {environ cmdline} {
    if {[catch {set f [open /proc/$p/$w r]; fconfigure $f -translation binary
                set e [split [read $f] \x00]; close $f}]} { continue }
    if {[lsearch -exact $e T1_LANE_REC=$::t1_lane_rec] >= 0} { return 1 }
  }
  return 0
}
## The display lane's record, as a dict: lane <pid>, display {<alive> <why>},
## done.<i> <exit status>, name.<i> <the case the lane ran at that place>, end 1.
proc t1_lane_record {} {
  set r [dict create]
  if {[catch {open $::t1_lane_rec r} f]} { return $r }
  while {[gets $f l] >= 0} {
    if {[regexp {^lane ([0-9]+)$} $l -> p]} { dict set r lane $p
    } elseif {[regexp {^display ([01]) ?(.*)$} $l -> a w]} { dict set r display [list $a $w]
    } elseif {[regexp {^done ([0-9]+) (-?[0-9]+) (.*)$} $l -> i c n]} { dict set r done.$i $c ; dict set r name.$i $n
    } elseif {$l eq {end}} { dict set r end 1 }
  }
  close $f
  return $r
}
## Wait for one entry of the record; {} when the lane ended without writing it
## (and ::t1_lane_lost then says how). ⚠ BOUNDED like every wait in this file:
## each case under the lane has t1_timeout's bound, so a lane that has written
## nothing for longer than that (plus the kill-after and slack) is stuck in
## itself, and is stopped. T1_CASE_TIMEOUT=0 removes this bound too.
proc t1_lane_await {key} {
  set budget [expr {$::t1_tmo > 0 ? $::t1_tmo + 140 : 0}]
  while {1} {
    set r [t1_lane_record]
    if {[dict exists $r $key]} { set ::t1_lane_seen [clock seconds] ; return [dict get $r $key] }
    if {[dict exists $r end] || ![t1_lane_is_mine $::t1_lane_pid]} {
      set r [t1_lane_record]
      if {[dict exists $r $key]} { return [dict get $r $key] }
      if {$::t1_lane_lost eq {}} {
        set ::t1_lane_lost [expr {[dict exists $r end] ? "(pid $::t1_lane_pid) ended without running it"
                                                        : "(pid $::t1_lane_pid) exited before recording it"}]
      }
      return {}
    }
    ## A record that is not there (never opened, or deleted under a live lane) has
    ## no mtime: the budget then runs from the last time this run saw the record
    ## move, so the wait is bounded in that case too (row VL11).
    if {[catch {file mtime $::t1_lane_rec} m]} { set m $::t1_lane_seen }
    if {$budget > 0 && [clock seconds] - $m > $budget} {
      set ::t1_lane_lost "(pid $::t1_lane_pid) recorded nothing for over ${budget}s and was stopped"
      puts "lanes: the display lane $::t1_lane_lost"
      t1_home_kill $::t1_lane_pid
      continue
    }
    after 250
  }
}
## After the `dcases` loop: the lane has recorded its last case (or is gone).
## It releases its home and display and exits; wait for that, bounded, so a
## reader of this run's exit never finds the lane's leftovers still standing.
proc t1_lane_finish {} {
  for {set i 0} {$i < 600 && [t1_lane_is_mine $::t1_lane_pid]} {incr i} { after 100 }
  if {[t1_lane_is_mine $::t1_lane_pid]} {
    puts "lanes: the display lane (pid $::t1_lane_pid) had not exited 60 s after its last case -- stopping it"
    t1_home_kill $::t1_lane_pid
  }
}
## ⚠ A CASE THAT MEASURES THE WHOLE CHECKOUT RUNS ALONE. A suite that compares
## `git status`, or every file under the repository newer than a sentinel,
## before and after its session claims that nothing ELSE wrote there either,
## which a headless arm running beside it falsifies on every run. Such a suite says so in its own text, on a line of its own:
##     # T1 LANES: runs alone -- <why>
## and with two lanes the display lane skips it (recording `alone <i>`), and
## the run runs it itself, at its place in the loop, once the lane has ended --
## so nothing else of the run is running. One lane changes nothing. The
## population is derived from the suites' text, not kept here; row VL8 of
## test_regression_concurrency_1476.tcl requires every registered suite that
## asserts over the whole checkout to declare it.
proc t1_lane_alone {case} {
  if {[catch {open ${case}.tcl r} f]} { return 0 }
  set t [read $f] ; close $f
  return [regexp -line {^#+[ \t]*T1 LANES: runs alone\M} $t]
}
proc t1_lane_alone_wait {dc} {
  set e [t1_lane_await end]
  t1_lane_finish
  puts "lanes: ${dc}.tcl runs alone, here, now that the display lane has [expr {$e eq {} ? {gone} : {ended}}]"
}
## In the display lane: is the run that started it still that run?
proc t1_lane_owner_alive {} {
  if {![regexp {^([0-9]+)\.([0-9]+)$} $::t1_lane_owner -> p st]} { return 0 }
  if {![t1_home_pid_running $p]} { return 0 }
  if {[catch {set f [open /proc/$p/stat r]; set s [read $f]; close $f}]} { return 0 }
  return [expr {[lindex [string range $s [expr {[string last ")" $s] + 2}] end] 19] eq $st}]
}

## ---------------------------------------------------------------------------
## THE PUBLISH LOCK -- A SAFETY NET, NOT A GATE (issue 1476 face 4; 0955, 0905)
## ---------------------------------------------------------------------------
## HISTORY, because it is what the code below is shaped by. The verdict file was
## opened mode `w` -- fixed name, truncate, no lock -- so two runs in one tree
## destroyed each other's ANSWER. Measured 2026-09-16 with two copies of this
## driver: the file ends up 13268 bytes, zero NUL bytes, the first run's verdict
## complete and perfectly well-formed, and the second run's ENTIRE verdict simply
## never exists while that run exits 0 printing its Finish lines. Nothing is
## corrupted; a whole run's evidence is gone. That is the DANGEROUS direction --
## the other three faces of 1476 are loud, this one manufactures a phantom PASS
## in the one file CLAUDE.md calls "THE ONLY PLACE THE ANSWER IS". And "I started
## first" was never a defence: measured over ten pairs, nine erased the second
## run and one erased the FIRST.
##
## ⚠ THE FIRST FIX WAS A LOCK THAT REFUSED THE SECOND RUN, AND IT IS GONE. Under
## ruling R1 as re-decided, both runs proceed: each fills its own
## `results.<pid>.log`, so while a run is happening there is NOTHING SHARED left
## to serialise. A lock across a whole regression run was protecting a filename
## convention as if it were physics.
##
## ⚠ WHAT IS KEPT, AND WHY IT IS KEPT RATHER THAN DELETED. One act is still
## shared: copying a FINISHED verdict onto the canonical name. The lock now
## brackets exactly that -- a sub-second critical section instead of a ~410 s
## one -- so the canonical file can never be a mixture of two runs' bytes. And
## the evidence-based stale-lock logic below is the only correct code in this
## tree for "is that pid still the thing that took this": a bare `kill -0`
## answers yes for a RECYCLED pid. Deleting the block would throw that away to
## save nothing.
##
##     T1_LOG_LOCK_WAIT  seconds to wait for the PUBLISH lock (default 60).
##                       ⚠ ITS MEANING CHANGED. It used to be "seconds to queue
##                       behind a whole live regression run before being
##                       refused", default 0 because nobody should wait 400 s by
##                       accident. Nothing queues behind a run any more, so the
##                       only thing it can now wait for is a file copy, and a
##                       default of 0 would make the lock decorative.
##     T1_LOG_LOCK_TTL   seconds after which a lock is broken even though some
##                       process still holds the owner's pid; 0 disables it.
##                       The pid AND its /proc cmdline are the real evidence;
##                       this is only the backstop for a recycled pid. ⚠ ALSO
##                       RETUNED, 14400 -> 300: it had to outlast a whole run,
##                       and now it only has to outlast a copy.
##     T1_VERDICT_KEEP   seconds to keep a DEAD run's results.<pid>.log before
##                       sweeping it (default 86400; 0 disables sweeping).
##
## ⚠ A LOCK MUST NEVER BECOME THE REASON T1 DOES NOT RUN. Every failure of the
## locking machinery itself FAILS OPEN: a lock whose owner is gone is broken on
## evidence, and one that can be neither taken nor broken lets the run proceed
## UNLOCKED with a warning. A tree that cannot be tested is worse than a tree
## tested without a lock.
##
## ⚠ AND `file mkdir` IS NOT A LOCK IN TCL. tests/headless/gui_gate.sh:169 uses
## the mkdir idiom, which is atomic in /bin/sh because mkdir(2) fails on an
## existing directory. Tcl's `file mkdir` SUCCEEDS silently on one (measured on
## tcl 8.6.17: rc 0, no error), so that shape ported here would hand the lock to
## both runs and read as correct. `open ... {WRONLY CREAT EXCL}` is the Tcl
## primitive that carries O_EXCL's guarantee, and it is what this uses.
proc t1_lock_env {name dflt} {
  if {[info exists ::env($name)]} {
    set v [string trim $::env($name)]
    if {[string is integer -strict $v] && $v >= 0} { return $v }
  }
  return $dflt
}

## Is $p a live process OTHER than us, still running what the lock owner recorded?
## A bare `kill -0` answers yes for a RECYCLED pid, which is how an age-only rule
## comes to break a healthy run's lock. On Linux the cmdline settles it; the tag
## is the owner's own script name, so this works for a copy of this driver under
## another name (which is exactly what the 1476 suite runs).
proc t1_lock_owner_alive {p tag} {
  if {![string is integer -strict $p] || $p <= 0} { return 0 }
  if {$p == [pid]} { return 0 }
  if {[file isdirectory /proc]} {
    if {![file isdirectory /proc/$p]} { return 0 }
    if {$tag eq {}} { return 1 }
    set cl {}
    if {[catch {set f [open /proc/$p/cmdline r]; set cl [read $f]; close $f}]} { return 1 }
    return [expr {[string first $tag [string map [list \x00 { }] $cl]] >= 0}]
  }
  return [expr {[catch {exec kill -0 $p}] ? 0 : 1}]
}

## Take the lock. Returns {} when we own it, or a sentence naming the holder.
## ::t1_lock_waited is the pid we queued behind, 0 if we never waited -- the
## caller needs it to know whether the verdict on disk is a live run's.
set t1_lock_waited 0
proc t1_lock_take {lf waitsecs ttl} {
  set deadline [expr {[clock seconds] + $waitsecs}]
  set tag [file tail [info script]]
  if {$tag eq {}} { set tag tclsh }
  set breaks 0
  set said 0
  while {1} {
    if {![catch {open $lf {WRONLY CREAT EXCL} 0600} fh]} {
      catch {puts $fh [list [pid] [clock seconds] $tag]}
      catch {close $fh}
      return {}
    }
    set own {}
    catch {set f [open $lf r] ; set own [string trim [read $f]] ; close $f}
    set opid {} ; set oep 0 ; set otag {}
    catch {set opid [lindex $own 0] ; set oep [lindex $own 1] ; set otag [lindex $own 2]}
    if {![string is integer -strict $oep]} { set oep 0 }
    set age   [expr {[clock seconds] - $oep}]
    set alive [t1_lock_owner_alive $opid $otag]
    if {!$alive || ($ttl > 0 && $age >= $ttl)} {
      incr breaks
      if {$breaks > 3} {
        puts "WARNING: $lf can be neither taken nor broken after $breaks attempts."
        puts "WARNING: running UNLOCKED -- a second run in this tree can still erase this run's verdict."
        return {}
      }
      if {$alive} {
        puts "NOTE: breaking verdict lock $lf -- owner pid $opid is alive but the lock is ${age}s old, past the ${ttl}s TTL (a recycled pid)."
      } else {
        puts "NOTE: breaking stale verdict lock $lf -- owner pid [expr {$opid eq {} ? {?} : $opid}] is no longer running. A killed run leaves this behind."
      }
      catch {file delete -force $lf}
      continue
    }
    if {[clock seconds] >= $deadline} { return "held by pid $opid ($otag), taken [clock format $oep -format {%Y-%m-%d %H:%M:%S}], ${age}s ago" }
    if {!$said} {
      set said 1
      set ::t1_lock_waited $opid
      puts "WAITING for the verdict lock: pid $opid is running $otag here. Queueing for up to ${waitsecs}s (T1_LOG_LOCK_WAIT)."
    }
    after 500
  }
}

set lock_file "$log_fn.lock"

## Verdicts of runs that are no longer alive get swept, or one file per T1 run
## accumulates in tests/ for ever (this tree has already paid for litter --
## issue 1480).
## ⚠ THE FAILURE DIRECTION MUST BE "A LEFTOVER SURVIVES", never "a live run's
## answer is deleted", which is why a pid with /proc present is skipped even if
## it is not a regression run at all. Same contract as sweep_dead_run_dirs, and
## the age floor is there so a crew that finished ten minutes ago can still be
## asked what it found.
proc t1_sweep_verdicts {keep} {
  if {$keep <= 0 || ![file isdirectory /proc/[pid]]} { return {} }
  set now [clock seconds]
  set swept {}
  foreach f [glob -nocomplain -- results.*.log] {
    if {![regexp {^results\.([0-9]+)\.log$} [file tail $f] -> p]} { continue }
    if {$p == [pid] || [file exists /proc/$p]} { continue }
    if {[catch {file mtime $f} m]} { continue }
    if {$now - $m < $keep} { continue }
    if {![catch {file delete -force $f}]} { lappend swept [file tail $f] }
  }
  if {[llength $swept]} {
    puts "swept [llength $swept] dead run verdict(s): $swept"
  }
  return $swept
}

## Which OTHER regression runs are filling a verdict in this tree right now?
## ⚠ THE PER-RUN VERDICT IS ITSELF THE LIVENESS RECORD -- a `results.<pid>.log`
## whose pid is still alive. No registry, no second file to leak, and it is the
## same evidence a reader uses afterwards to decide whose answer a file is.
proc t1_live_runs {} {
  set live {}
  if {![file isdirectory /proc]} { return $live }
  foreach f [glob -nocomplain -- results.*.log] {
    if {![regexp {^results\.([0-9]+)\.log$} [file tail $f] -> p]} { continue }
    if {$p == [pid]} { continue }
    if {[file isdirectory /proc/$p]} { lappend live $p }
  }
  return $live
}

## The display lane (T1_LANES) is part of a run, not a run: it sweeps nothing,
## announces nothing and has no verdict of its own -- its run does all three.
if {$t1_lane ne {display}} { t1_sweep_verdicts [t1_lock_env T1_VERDICT_KEEP 86400] }

## ⚠ A LIVE RUN IS ANNOUNCED, NEVER REFUSED. The operator needs to know which
## file is theirs, because the canonical one is about to be written twice; that
## is the whole of what the old refusal was really for, and it can be said
## without stopping anybody.
set t1_others {}
if {$t1_lane ne {display}} { set t1_others [t1_live_runs] }
if {[llength $t1_others]} {
  puts "############################################################"
  puts "NOTE: another regression run is live in this tree (pid: [join $t1_others {, }])."
  puts "  BOTH RUNS PROCEED. Nobody waits and nobody is refused (ruling R1)."
  puts ""
  puts "  YOUR answer is $run_log_fn. $log_fn will hold whichever run"
  puts "  finishes LAST, and every verdict carries a T1-RUN-BEGIN/T1-RUN-END"
  puts "  pair naming its pid -- so read the trailer, not the filename."
  puts ""
  puts "  THIS IS NOT A THROUGHPUT OPTIMISATION. What it buys is that neither"
  puts "  crew is turned away; speed is a side effect and its SIGN depends on"
  puts "  the workload. Measured 2026-09-17 on a full T1 pair: both answers in"
  puts "  435 s concurrent against 771 s back-to-back (~44% faster), though each"
  puts "  run individually costs ~12% more. On a single-CASE pair it was 20%"
  puts "  SLOWER. Do not reach for concurrency to go faster."
  puts "############################################################"
}

## TWO LANES: decided here, before the header that states it (t1_lane_prepare).
if {$t1_lane eq {}} { t1_lane_prepare }
set t1_started [clock seconds]
## ⚠ THE DISPLAY LANE'S `$fd` IS ITS RECORD, NOT A VERDICT: the one channel it
## writes, and the one its run reads back (t1_lane_record). It never opens a
## results.<pid>.log -- a second one per run would read as a second live run to
## t1_live_runs in this tree.
if {$t1_lane eq {display}} {
  set a [catch {open $t1_lane_rec a} fd]
} else {
  set a [catch "open \"$run_log_fn\" w" fd]
}
if {!$a} {
## ⚠ THIS ONE LINE IS LOAD-BEARING AND IT LOOKS LIKE HOUSEKEEPING. There was no
## `fconfigure` and no `flush` anywhere in this driver, so the verdict channel
## was FULL-BUFFERED AT 4096 B against a ~4785-byte verdict. That is why issue
## 1477's killed runs leave a 0-BYTE file rather than a proportional prefix: the
## typical outcome, not an extreme one. The trailer below survives buffering
## either way (it is written last, then closed); the HEADER does not, and the
## header is the half that says WHOSE answer a file is. Without this line the
## sentinels inherit the exact hole they were added to close.
fconfigure $fd -buffering line
## ⚠ NEITHER SENTINEL MAY END IN `FAIL`/`GOLD?`/`RESULT?` OR BEGIN WITH `FATAL`.
## Those are summarize_all's four counted shapes, and every reader of this file
## -- crew.js, CLAUDE.md's greps, a human -- applies them to the whole verdict. A
## sentinel that scored itself would be a phantom red manufactured by the fix.
## Row V4a of test_regression_concurrency_1476.tcl holds that by measurement.
## ⚠ `home=` AND `binary=` ARE THE TWO FIELDS A USER CONTROLS (DECISIONS D6):
## XSCHEM_TEST_HOME picks the first and $XSCHEM spells the second. Both sit
## BEFORE `canonical=`, which stays last and is ours, and both go through
## t1_hdr_word -- see there for why.
## `lanes=` (T1_LANES) is ours too, and sits before `canonical=` with the others.
if {$t1_lane eq {display}} {
puts $fd "lane [pid]"
} else {
puts $fd "T1-RUN-BEGIN pid=[pid] script=[file tail [info script]]\
 start=[clock format $t1_started -format {%Y-%m-%d %H:%M:%S}]\
 planned_cases=[expr {[llength $tcases] + [llength $hcases] + [llength $dcases] + 1}]\
 verdict=$run_log_fn home=[t1_hdr_word [t1_home_kind]] binary=[t1_hdr_word [t1_binary_path $xschem_cmd]]\
 lanes=[t1_hdr_word $t1_lanes] canonical=$log_fn"
}
foreach tc $tcases {
    ## ⚠ THE DISPLAY LANE RUNS NO `tcases` (T1_LANES): its run ran them before
    ## starting it. Here, INSIDE the loop, because a driver copy sets its lists
    ## on the line just above it, so an earlier `set tcases {}` would be undone.
    ## Measured: the first full two-lane run had its lane run all three again,
    ## beside the headless arm, which no copy injecting `tcases {}` could see;
    ## row VL10 of test_regression_concurrency_1476.tcl keeps a tcase, and was
    ## red on a reset placed before this loop.
    if {$t1_lane eq {display}} { break }
    puts "Start source ${tc}.tcl"
    incr t1_cases
    ## ⚠ PER-RUN NAMES (issue 1478). ${tc}.log is written by the CASE's own
    ## process via print_results, which agrees on the spelling through
    ## T1_LOG_TAG; ${tc}_output.txt is written by the redirection below. Both
    ## were one fixed slot per case NAME rather than per RUN.
    ## The sharpest face lived right here: `file delete -force ${tc}.log` at the
    ## START of the next case could land between the other run's case exiting and
    ## that run's summarize_all, which then took the missing-log branch --
    ## `case produced no log (never ran?): FAIL`, A COUNTED FAILURE THAT NEVER
    ## HAPPENED, in the one suite whose baseline is ZERO.
    set tclog [t1_run_file $tc .log]
    set tcout [t1_run_file $tc _output.txt]
    # Drop any previous run's log FIRST (issue 0147): nothing else deletes it, so
    # a stale <case>.log left on disk was re-grepped and its old FAILs replayed as
    # if they were this run's -- and it survives a "reproduce on a clean baseline"
    # recheck, which makes phantom failures look confirmed.
    file delete -force $tclog
    set childcode 0
    set tccmd [concat $t1_pre [list tclsh ${tc}.tcl]]
    if {[catch {eval exec $tccmd > $tcout} msg opt]} {
      set ec [dict get $opt -errorcode]
      set childcode [expr {[lindex $ec 0] eq "CHILDSTATUS" ? [lindex $ec 2] : 1}]
      puts "Something seems to have gone wrong with $tc, but we will ignore it: $msg"
    }
    ## A kill leaves the case log as whatever the case had written by then, which
    ## summarize_all would read as an ordinary partial result. Say so instead.
    if {$childcode == 124 || $childcode == 137} {
      set af [open $tclog a]
      puts $af "HARNESS: ${tc} [t1_why $childcode $t1_tmo]: FAIL"
      close $af
      puts "TIMEOUT: ${tc} killed after ${t1_tmo}s"
    }
    ## READ the private name, PRINT the canonical one -- see summarize_all.
    summarize_all $tclog $fd ${tc}.log
    t1_publish $tclog ${tc}.log
    t1_publish $tcout ${tc}_output.txt
    puts "Finish source ${tc}.tcl"
  }
  set dd [file join headless devdisplay.sh]
  ## ⚠ AND EVERY CHILD GETS ITS OWN --logdir (issue 1359).  A GUI xschem
  ## launched WITHOUT one writes its action log to /tmp/Xschem.log.N, taking the
  ## lowest free N -- which is exactly where the USER'S OWN interactive sessions
  ## put theirs.  There are ~20 display-arm cases, so one T1 run claimed the
  ## first ~20 slots and overwrote whatever was in them.  MEASURED: a single
  ## solo run destroyed five of the nine /tmp/Xschem.log.* files on this
  ## machine, and a later one destroyed the log the whole RDW batch had been
  ## diagnosed from.  The --nogui arms are safe -- a headless run with no
  ## --logdir creates no log at all (test_action_log.sh case 4) -- so it is
  ## ONLY this arm, and this is the only line that has to change.
  ##
  ## Under the results directory rather than a temp dir, because a display-arm
  ## case that WANTS its action log (there are such cases) can then read it,
  ## and because a stray log left behind is a test artifact where a reader
  ## expects test artifacts.
  set dlogdir [file join [pwd] results .actionlogs]
  file mkdir $dlogdir
  ## TWO LANES (T1_LANES, see there). Here, after the `tcases` loop, because a
  ## driver copy's lists are set just above it: the run starts its display lane,
  ## or goes back to one lane. The display lane, re-entering this file, drops
  ## the headless arm (its run's) and keeps only the display arm.
  ## ⚠ `dd_cases` IS "THE DISPLAY CASES THIS PROCESS RUNS ITSELF", and the
  ## display arm's choice below keys on it: a run with a display lane runs none
  ## (its lane chooses, prints and owns that display), so the rule "no display
  ## case, no display" keeps it from choosing one of its own. The one exception
  ## is a case that declares it runs alone: the run runs it itself, on the
  ## headless arm's private display, with the run's HOME and startup directory.
  if {$t1_lane eq {main}} { t1_lane_spawn $dd }
  if {$t1_lane eq {display}} { set hcases {} }
  set dd_cases $dcases
  if {$t1_lane eq {main}} { set dd_cases {} }
  ## ⚠ WHICH DISPLAY THE ARM RUNS ON (DECISIONS D8). This used to be one line,
  ## `exec $dd start`, run with whatever HOME this process had -- which for a
  ## stranger meant a PERSISTENT Xvfb + openbox started into their real home and
  ## never stopped (audit F36), and under a throwaway HOME is exactly how the
  ## orphan holding :99 on the developer's box was made: started with a HOME
  ## that was deleted under it. Now, in order:
  ##   1. attach to the dev display through the carried state dir;
  ##   2. auto-start it ONLY if that state dir already exists (the tester has
  ##      used it before), and only with the PRE-switch environment, so that a
  ##      long-lived display never inherits a HOME that is about to be deleted;
  ##   3. otherwise, or if that start fails (exit 4 on a foreign :99), a PRIVATE
  ##      Xvfb for this run only (t1_private_xvfb), killed when the arm is done;
  ##   4. NODISPLAY only when no Xvfb is installed at all. An Xvfb that is
  ##      installed and will not start is a COUNTED failure: turning a broken
  ##      display into silence is what issue 0891 was.
  ## ⚠ STEP 3 TURNS 11 UNCOUNTED NODISPLAY LINES INTO 11 COUNTED RUNS on every
  ## box without a dev display, which is why it was measured green on the
  ## private arm before it landed (doc/claude/outsider_fixes_batch/receipts/S2c-T.md).
  set dd_state [file join $env(HOME) .claude xschem_dev_display]
  if {[info exists env(XSCHEM_DEVDISPLAY_DIR)] && $env(XSCHEM_DEVDISPLAY_DIR) ne {}} {
    set dd_state $env(XSCHEM_DEVDISPLAY_DIR)
  }
  set dd_env {}
  set dd_why {}
  set dd_where {}
  set dd_st {}
  set dd_alive 0
  ## ⚠ T1_DISPLAY (backlog 2026-11-12, stage B): which display the arm takes.
  ##   auto     (unset, the default) attach to the dev display as below, UNLESS
  ##            t1_dev_display_users finds another live run on it -- then a
  ##            private Xvfb, and the arm says who it stepped aside for;
  ##   dev      attach whatever else is on it (the pre-stage-B behaviour);
  ##   private  never attach to, nor start, the dev display.
  ## Anything else is read as `private` and said so: a typo must fall to the
  ## direction that cannot disturb another session.
  set t1_display auto
  if {[info exists env(T1_DISPLAY)] && [string trim $env(T1_DISPLAY)] ne {}} {
    set t1_display [string tolower [string trim $env(T1_DISPLAY)]]
    if {$t1_display ni {auto dev private}} {
      if {[llength $dd_cases]} {
        puts "display arm: T1_DISPLAY=$env(T1_DISPLAY) is not auto, dev or private -- using private"
      }
      set t1_display private
    }
  }
  ## No display case, no display: a driver whose list is empty (1476's staged
  ## copies) must not start an Xvfb it will never use.
  if {[llength $dd_cases] && $t1_display eq {private}} {
    puts "display arm: T1_DISPLAY=private -- not attaching to the dev display"
  }
  if {[llength $dd_cases] && $t1_display ne {private}} {
    catch {exec $dd status 2>@1} dd_st
    set dd_alive [expr {[string match {*state:*alive*} $dd_st] ? 1 : 0}]
  }
  if {$dd_alive && $t1_display eq {auto}} {
    set dd_n 99
    if {[info exists env(DEVDISPLAY_NUM)] && $env(DEVDISPLAY_NUM) ne {}} { set dd_n $env(DEVDISPLAY_NUM) }
    regexp -line {^display:\s*:([0-9]+)} $dd_st -> dd_n
    set dd_users [t1_dev_display_users $dd_n $dd_state]
    if {[llength $dd_users]} {
      puts "display arm: the dev display :$dd_n is IN USE by [t1_dev_display_who $dd_users] --\
 using a private Xvfb instead (T1_DISPLAY=dev attaches anyway)"
      set dd_alive 0
    }
  }
  if {$dd_alive} { set dd_where "attached to the dev display (state dir $dd_state)" }
  if {[llength $dd_cases] && !$dd_alive && $t1_display ne {private} && ![info exists dd_users] && [file isdirectory $dd_state]} {
    set dd_so {}
    catch {exec {*}[t1_home_preswitch_env] $dd start 2>@1} dd_so
    catch {exec $dd status 2>@1} dd_st
    set dd_alive [expr {[string match {*state:*alive*} $dd_st] ? 1 : 0}]
    if {$dd_alive} {
      set dd_where "started the dev display (state dir $dd_state, with the pre-switch HOME)"
    } else {
      puts "display arm: the dev display in $dd_state would not start\
 ([string trim [lindex [split [string trim $dd_so] \n] 0]]) -- using a private Xvfb"
    }
  }
  if {[llength $dd_cases] && !$dd_alive} {
    set px [t1_private_xvfb $dd]
    if {[llength $px]} {
      lassign $px dd_num dd_env dd_xpid dd_wm
      set dd_alive 1
      set dd_where "PRIVATE Xvfb :$dd_num for this run only (pid $dd_xpid, wm $dd_wm)"
    } else {
      set dd_why $t1_xvfb_why
      set dd_where "NONE -- $dd_why"
    }
  }
  if {[llength $dd_cases]} { puts "display arm: $dd_where" }
  ## The display lane tells its run what it chose: the run writes the display
  ## arm's NODISPLAY / NOT RUN blocks itself, from this (t1_lane_await display).
  if {$t1_lane eq {display}} { puts $fd "display $dd_alive $dd_why" }
  ## A run with a display lane hands ITS OWN display -- the headless arm's,
  ## started in t1_lane_spawn -- to the hcases rows below, and stops it after
  ## the display arm like any private display of this run.
  if {$t1_lane eq {main}} { set dd_env $t1_lane_henv }
  ## ⚠ THE DISPLAY LANE'S CASES GET A STARTUP DIRECTORY OF THEIR OWN. xschem
  ## names an unsaved buffer `<$PWD>/untitled.sch` and autosaves it beside that
  ## on the first edit (suite_cwd.sh measured ~50 suites that write or delete
  ## that `untitled~.sch`), and rows snapshot `untitled*` in the
  ## startup directory and compare start with end (scratch.tcl
  ## test_startup_dir). With both lanes in tests/ each lane would write the file
  ## the other lane's rows are watching. So the lane hands its cases a private
  ## $PWD -- one directory for the whole lane, as tests/ is one directory for a
  ## one-lane run -- while the cwd stays tests/ (suites resolve fixtures
  ## against it). `env PWD=` goes after $t1_pre and after devdisplay.sh, which
  ## is bash and would re-derive PWD from the cwd. The headless arm keeps tests/.
  set dd_pwd {}
  if {$t1_lane eq {display}} {
    set _sd [file join [t1_home_run_dir] t1_lane_startup]
    file mkdir $_sd
    set dd_pwd [list env PWD=$_sd]
  }
  ## ⚠ CHOSEN BEFORE THE hcases LOOP, AND HANDED TO IT (stage B). Three hcases
  ## suites spawn ONE display child each through `devdisplay.sh exec` and skip
  ## that row when `devdisplay.sh status` says no: test_ev_precision_bound_1606
  ## (D1-D4), test_typeless_symbol_1603 (N2), test_ps_valid_1350 (V26). They ask
  ## devdisplay.sh because that is the only router they have, and status is the
  ## precondition for its exec. With only the carried state dir they could see
  ## nothing but the dev display, so a private-display gate skipped them where
  ## an attached gate ran them. Passing the private arm's state dir and number
  ## points that same router at the display this run actually owns: an attached
  ## run passes nothing (the carried state dir already names the dev display),
  ## ⚠ A run that took NO display -- it stepped aside or was told
  ## T1_DISPLAY=private, and then no private Xvfb would start -- must not pass
  ## nothing: the carried state dir names the dev display, and the rows would
  ## route onto the display this run kept off. It hands a state dir that does
  ## not exist, so they skip (row TD12 of test_t1_display_arm.tcl).
  set dd_hcvars [lrange $dd_env 1 end]
  if {[llength $dd_cases] && ![llength $dd_env] && ![string match {attached *} $dd_where]
      && ![string match {started *} $dd_where]} {
    set dd_hcvars [list XSCHEM_DEVDISPLAY_DIR=[file join [pwd] results .no-display-arm]]
  }
  # Headless self-checks driven directly through the built binary (needs xschem to resolve its
  # share dir: installed, or a source-tree run with XSCHEM_SHAREDIR set). Each case prints
  # "... : FAIL" per failed check (counted by summarize_all's FAIL$ grep) and ends with a
  # completion banner.
  #
  # THE CONTRACT (issue 0689, and the rule itself lives in banner_rule.tcl so the three readers
  # cannot drift): a case passes only if ALL THREE hold --
  #   1. exit code 0                       -- a startup crash (missing share dir) exits nonzero;
  #                                           a binary that never launched raises a
  #                                           non-CHILDSTATUS error and lands here as 1.
  #   2. a whole-line completion banner    -- tolerating the "(N checks)" trailer that seven
  #                                           suites in this tree append. The OLD predicate here
  #                                           was anchored at both ends and scored those a
  #                                           HARNESS failure while every check passed; that
  #                                           false red was filed four times before it was fixed.
  #   3. no column-0 death marker          -- and THIS is the half that was missing. The exit
  #                                           code alone is NOT enough: xschem --nogui --pipe
  #                                           exits 0 on an uncaught MID-SCRIPT Tcl error. The
  #                                           banner alone is NOT enough either, which the old
  #                                           comment here wrongly claimed -- a case that printed
  #                                           a bare banner and THEN died satisfied it and was
  #                                           scored a silent pass. summarize_all never saw that
  #                                           death line either (it neither ends in FAIL nor
  #                                           starts with FATAL).
  # On any miss we synthesize a FAIL line so summarize_all counts the case as failed regardless
  # of log contents, and the line names which of the three conditions gave way.
  foreach hc $hcases {
    puts "Start ${hc}.tcl (headless)"
    incr t1_cases
    ## ⚠ THIS IS THE FILE THE COLLISION WAS REPRODUCED IN, and it is 69 of the
    ## 83 verdict inputs. Measured 2026-09-17 with the tree's own banner_rule.tcl
    ## as the scorer, wrong in BOTH directions: with both children exiting 0 --
    ## the ORDINARY shape, since a suite reporting N failed checks still prints
    ## its banner and exits 0 -- run A's TWO REAL FAILURES were counted as ZERO,
    ## and separately the PASSING run counted a failure it did not earn. The
    ## silent direction is face 4 again, one file upstream of the verdict.
    set hclog [t1_run_file $hc .log]
    set childcode 0
    ## A headless case that declares `# T1 LANES: runs alone` (t1_lane_alone) waits
    ## here for the display lane to end, so nothing else of the run is running
    ## beside it; the cases after it then run with no lane, and the display loop
    ## below reads the records the lane left. Row VL7h.
    if {$t1_lane eq {main} && [t1_lane_alone $hc]} { t1_lane_alone_wait $hc }
    ## ⚠⚠ `env -u DISPLAY` IS THE ONE THING STANDING BETWEEN THIS LOOP AND A REAL
    ## WINDOW ON THE HUMAN'S MONITOR, and it is here rather than in the suites
    ## because the suites are the thing that keeps getting it wrong.
    ## This is the ONLY exec site in this file that starts xschem without routing
    ## the child through `devdisplay.sh exec`, so without this it inherits
    ## whatever DISPLAY the shell that launched T1 had -- on a developer box, the
    ## screen they are looking at. `--nogui` does NOT make that safe: it settles
    ## what THIS child does, and several registered suites spawn a FURTHER xschem
    ## with no `--nogui` of its own (the comment at `set t1_xvfb_why` already says
    ## so). MEASURED, over all of `hcases` driven in exactly this shape against a
    ## private X server watched with `xev -root -event substructure`: one suite
    ## mapped two 1110x791 top-level windows, and its launch had NO DISPLAY GATE
    ## AT ALL -- so no amount of auditing the suites' gate expressions would have
    ## found it, which is why the guarantee is taken out of the suites' hands and
    ## put on this line. ⚠ It was measured NEUTRAL before it was done: every
    ## registered `hcases` suite was run both ways, DISPLAY reachable and DISPLAY
    ## removed, and the published check count was compared suite by suite.
    ## ⚠ `env` goes AFTER $t1_pre and BEFORE the binary: `env` execs without
    ## forking, so `timeout` stays xschem's own direct parent and rc 124 still
    ## reaches `t1_why`. Section X of tests/headless/test_home_isolation.tcl
    ## pins this; row X2 there shows the row really does go red without it.
    ## $dd_hcvars: the private display arm's state dir and number, or nothing
    ## (see `set dd_hcvars`); inside the same `env`, so it changes no routing.
    set hccmd [concat $t1_pre [list env -u DISPLAY {*}$dd_hcvars \
                                    $xschem_cmd --nogui --pipe -q --script ${hc}.tcl]]
    if {[catch {eval exec $hccmd > $hclog 2>@1} msg opt]} {
      set ec [dict get $opt -errorcode]
      set childcode [expr {[lindex $ec 0] eq "CHILDSTATUS" ? [lindex $ec 2] : 1}]
    }
    set body ""
    if {![catch {open $hclog r} rf]} { set body [read $rf]; close $rf }
    set sentinel [banner_complete $body]
    set died     [banner_died $body]
    if {[regression_case_failed $childcode $body]} {
      set af [open $hclog a]
      puts $af "HARNESS: ${hc} did not complete cleanly (exit=$childcode, OVERALL_ok=$sentinel, died=$died) -- [t1_why $childcode $t1_tmo]: FAIL"
      close $af
    }
    summarize_all $hclog $fd ${hc}.log
    t1_publish $hclog ${hc}.log
    puts "Finish ${hc}.tcl (headless)"
  }
  # ISSUE 0891 -- THE DISPLAY ARM. Same three-condition verdict as the headless
  # loop above and the same banner rule out of banner_rule.tcl (never a private
  # predicate: test_audit_classifier.tcl section K locks the three readers
  # together). The ONE difference is the arm: no --nogui, and the child is
  # launched through devdisplay.sh so it lands on :99 and not on the human's
  # screen. Row V57 of tests/headless/test_op_annot.tcl asserts that this loop
  # exists, routes through devdisplay.sh and does NOT pass --nogui -- because a
  # restored arm that nothing notices the removal of is the trap 0891 already
  # sprang once.
  #
  # TWO LANES (T1_LANES, see there): with a display lane this loop runs in BOTH
  # processes. The display lane (`display`) runs each case and records its exit
  # status, and scores nothing; the run (`main`) runs nothing, waits for each
  # record in turn, and scores the case exactly as a one-lane run does -- the
  # launch line below is the same line in both, and the only one there is.
  if {$t1_lane eq {main}} {
    set _ld [t1_lane_await display]
    if {$_ld eq {}} {
      set dd_alive 0
      set dd_why "lane-lost"
    } else {
      lassign $_ld dd_alive dd_why
    }
  }
  set t1_lane_i 0
  foreach dc $dcases {
    incr t1_lane_i
    if {$t1_lane eq {display} && ![t1_lane_owner_alive]} {
      puts "lanes: the run that started this display lane ($t1_lane_owner) is gone -- stopping before ${dc}.tcl"
      break
    }
    if {$t1_lane ne {display}} {
      puts "Start ${dc}.tcl (display arm)"
      incr t1_cases
    }
    ## Per-run name, as for the headless arm (issue 1478): 11 more of the 83.
    set dclog [t1_run_file $dc .disp.log]
    ## Which process runs this case: the display lane, except a case that
    ## declares it must run ALONE (t1_lane_alone), which the run itself runs
    ## once the lane has ended. That process deletes a stale log first.
    set dc_here [expr {$t1_lane eq {} || ($t1_lane eq {main}) == [t1_lane_alone $dc]}]
    if {$dc_here} { file delete -force $dclog }
    if {!$dd_alive} {
      ## nothing to run; the run writes the block from the lane's record
      if {$t1_lane eq {display}} { continue }
      ## ⚠ THIS ARM WRITES ITS OWN BLOCK RATHER THAN CALLING summarize_all, so
      ## the block counter has to be incremented by hand here. Miss it and the
      ## trailer under-reports on every box with no dev display -- which would
      ## make the trailer itself the thing that lies.
      incr t1_blocks
      puts $fd "${dc}.disp.log"
      if {$dd_why eq {noxvfb}} {
        puts $fd "NODISPLAY: ${dc} display arm NOT RUN -- no Xvfb is installed here, so THIS ARM VERIFIED NOTHING. Install Xvfb (the xvfb package) and run again."
        puts $fd "Total num fail: 0"
        puts "NODISPLAY: ${dc} display arm NOT RUN -- this arm verified NOTHING"
      } elseif {$dd_why eq {lane-lost}} {
        ## the lane was gone before it recorded which display it chose: say that,
        ## not that Xvfb failed
        puts $fd "HARNESS: ${dc} display arm NOT RUN -- the display lane ended before it had chosen a display, $t1_lane_lost: FAIL"
        puts $fd "Total num fail: 1"
        incr t1_failures
        puts "DISPLAY ARM FAILED: ${dc} not run -- the display lane ended before it had chosen a display"
      } else {
        puts $fd "HARNESS: ${dc} display arm NOT RUN -- Xvfb is installed but no display could be started ($dd_why): FAIL"
        puts $fd "Total num fail: 1"
        incr t1_failures
        puts "DISPLAY ARM FAILED: ${dc} not run -- $dd_why"
      }
      continue
    }
    if {$t1_lane eq {display} && !$dc_here} {
      puts $fd "alone $t1_lane_i $dc"
      puts "lanes: ${dc}.tcl runs alone -- its run will run it once this lane has ended"
      continue
    }
    set childcode 0
    if {!$dc_here} {
      ## ⚠ {} MEANS THE LANE NEVER RECORDED THIS CASE (it died, was stopped, or
      ## stopped itself): scored below as a COUNTED failure naming the lane.
      set childcode [t1_lane_await done.$t1_lane_i]
      ## ⚠ THE RECORD NAMES THE CASE, AND THE NAME IS COMPARED. The lane reads this
      ## file again when it starts, after the `tcases`. If the file changed in
      ## between (a suite registered or moved while the run was going, in the same
      ## checkout), the lane's i-th case is not this run's i-th, and its exit
      ## status was scored under another name: a case that failed came out green
      ## and a passing one red (measured by the review of this change). A place
      ## whose names differ is scored as a counted failure that says so.
      ## Row VL19 of test_regression_concurrency_1476.tcl.
      if {$childcode ne {}} {
        set _rn {} ; catch {set _rn [dict get [t1_lane_record] name.$t1_lane_i]}
        if {$_rn ne $dc} {
          set _swap "HARNESS: ${dc} (display arm) was not run at its place: the display lane ran `$_rn` there, so tests/run_regression.tcl changed after this run had started -- run it again: FAIL"
          puts "DISPLAY LANE OUT OF STEP: ${dc} -- the lane ran `$_rn` at this place"
          if {![file exists $dclog]} { catch {close [open $dclog a]} }
          summarize_all $dclog $fd ${dc}.disp.log [list $_swap]
          catch {t1_publish $dclog ${dc}.disp.log}
          puts "Finish ${dc}.tcl (display arm)"
          continue
        }
      }
    } else {
      if {$t1_lane eq {main}} { t1_lane_alone_wait $dc }
      ## ⚠ THE TIMEOUT GOES INSIDE devdisplay.sh's exec, NOT AROUND IT.
      ## `devdisplay.sh exec` runs the command as an ordinary child and stays its
      ## parent, so a `timeout` wrapped around the SCRIPT would signal the shell
      ## and leave xschem orphaned on :99. Prefixed here, `timeout` is xschem's
      ## own direct parent and its process group is the one that gets signalled.
      ## ⚠ ON ONE LINE, AND THAT IS LOAD-BEARING. Row V57 of test_op_annot.tcl
      ## isolates the single line in this loop that names $xschem_cmd and demands
      ## the devdisplay routing be on THAT line -- because issue 0894 measured that
      ## a grep over the whole loop answers 1 even with the routing stripped out
      ## entirely (the liveness var is $dd_alive and the NODISPLAY prose contains
      ## the words "devdisplay.sh start"). Splitting this across a continuation
      ## reddened V57 on both arms in T1; do not re-wrap it.
      ## ⚠ $dd_env IS EMPTY ON THE DEV DISPLAY and names the private Xvfb's state
      ## dir and number otherwise (D8): the routing is `$dd exec` either way.
      ## $dd_pwd: the display lane's own startup directory (see `set dd_pwd`), or nothing.
      ## `>>`: the log was deleted above, so this is the same file a `>` made; a case
      ## that outlives a killed lane then ADDS to it and cannot write over a line
      ## the run appended meanwhile (see the lost-case branch below).
      set dccmd [concat $dd_env [list $dd exec] $t1_pre $dd_pwd [list $xschem_cmd --pipe -q --logdir $dlogdir --script ${dc}.tcl]]
      if {[catch {eval exec $dccmd >> $dclog 2>@1} msg opt]} {
        set ec [dict get $opt -errorcode]
        set childcode [expr {[lindex $ec 0] eq "CHILDSTATUS" ? [lindex $ec 2] : 1}]
      }
      if {$t1_lane eq {display}} {
        puts $fd "done $t1_lane_i $childcode $dc"
        puts "lanes: display arm ran ${dc}.tcl (exit $childcode)"
        continue
      }
    }
    if {$childcode eq {}} {
      ## ⚠ THE LOST-CASE LINE GOES STRAIGHT INTO THE VERDICT, NOT THROUGH THE CASE'S
      ## LOG. The lane is gone, but the case it was running may not be: nobody
      ## stops that child, it still holds its log open, and it goes on writing
      ## until it ends or its own timeout stops it. The line used to be appended
      ## to that log and read back by summarize_all. A case that was still
      ## printing wrote over it, and with the lane killed in its last case the run
      ## reported counted_failures=0 (measured by the review of this change in the
      ## public tree, three runs of three). So summarize_all is handed the line
      ## (its `extra`): what the log holds at this moment is carried as ever, and
      ## the line is counted whatever is written there afterwards. It is also
      ## appended to the log for whoever reads that, which the append-mode launch
      ## above now keeps. Row VL5b of test_regression_concurrency_1476.tcl.
      set _lost "HARNESS: ${dc} (display arm) has no exit status: the display lane $t1_lane_lost -- nothing after this point ran: FAIL"
      puts "DISPLAY LANE LOST: ${dc} has no exit status -- the display lane $t1_lane_lost"
      if {![file exists $dclog]} { catch {close [open $dclog a]} }
      summarize_all $dclog $fd ${dc}.disp.log [list $_lost]
      catch { set af [open $dclog a] ; puts $af $_lost ; close $af }
      catch {t1_publish $dclog ${dc}.disp.log}
      puts "Finish ${dc}.tcl (display arm)"
      continue
    }
    set body ""
    if {![catch {open $dclog r} rf]} { set body [read $rf]; close $rf }
    set sentinel [banner_complete $body]
    set died     [banner_died $body]
    if {[regression_case_failed $childcode $body]} {
      set af [open $dclog a]
      puts $af "HARNESS: ${dc} (display arm) did not complete cleanly (exit=$childcode, OVERALL_ok=$sentinel, died=$died) -- [t1_why $childcode $t1_tmo]: FAIL"
      close $af
    }
    summarize_all $dclog $fd ${dc}.disp.log
    t1_publish $dclog ${dc}.disp.log
    puts "Finish ${dc}.tcl (display arm)"
  }
  ## The run waits for its display lane to exit (bounded) before it goes on:
  ## the lane releases its own home and display on the way out.
  if {$t1_lane eq {main}} { t1_lane_finish }
  ## The private display is this run's alone and nothing after this point needs
  ## it: kill it now rather than at exit. (The dev display, attached or started,
  ## is persistent by design and is never stopped by T1.)
  ## In a run with a display lane, that is the headless arm's own display; in
  ## the lane, the display arm's.
  if {[llength $dd_env]} { catch {t1_home_kill_xvfb [t1_home_run_dir]} }
  ## ⚠ THE DISPLAY LANE ENDS HERE. Everything after this line -- xschemtest, the
  ## trailer, the publish -- is its run's, and the lane must never reach it.
  if {$t1_lane eq {display}} {
    puts $fd "end"
    close $fd
    t1_home_release
    exit 0
  }
  # xschemtest.tcl: the broad functional/perf harness. GUARDED (issue 0147) --
  # it used to run AFTER results.log was closed and with no catch, so any failure
  # (e.g. an unresolvable binary) aborted the interpreter with a raw Tcl stack
  # trace and never appeared in the summary at all. Now its outcome is recorded.
  puts "Start xschemtest.tcl"
  incr t1_cases
  set xtlog [t1_run_file stefan_xschemtest .log]
  ## `env -u DISPLAY` for the same reason as the `hcases` loop above: this is the
  ## other exec site here that starts xschem without `devdisplay.sh exec`, so a
  ## child it spawns without `--nogui` would land on the launching shell's
  ## DISPLAY. Measured in exactly this shape against a watched private X server:
  ## zero top-level windows -- this file only DEFINES `xschemtest`, so the strip
  ## is a guarantee about what the harness may grow into, not a repair.
  set xtcmd [concat $t1_pre [list env -u DISPLAY \
                                  $xschem_cmd --nogui --pipe -q --script xschemtest.tcl]]
  if {[catch {eval exec $xtcmd > $xtlog 2>@1} msg]} {
    ## ⚠ THIS ARM ALSO WRITES ITS OWN BLOCK, so it counts its own block and its
    ## own failure. And note it writes one ONLY WHEN IT FAILS -- which is why the
    ## verdict carries one fewer block than there are cases on a green run. That
    ## arithmetic used to have to be remembered; the trailer now states it.
    incr t1_blocks
    incr t1_failures
    puts $fd "xschemtest.tcl"
    puts $fd "HARNESS: xschemtest.tcl did not run cleanly ($msg): FAIL"
    puts $fd "Total num fail: 1"
    puts "xschemtest.tcl FAILED: $msg"
  }
  t1_publish $xtlog stefan_xschemtest.log
  puts "Finish xschemtest.tcl"
  ## ⚠ THE TRAILER IS THE HALF WORTH MORE THAN THE CONCURRENCY FIX, and it closes
  ## two recorded traps that no amount of locking touches:
  ##
  ##   * THE FOSSIL. A stale results.log reads as a perfect clean sweep. Only its
  ##     mtime ever said otherwise, and receipts plus a commit message in this
  ##     tree already carry a case count taken that way -- one of them a number
  ##     that was INDISTINGUISHABLE from the correct one on the day it was taken.
  ##     A trailer naming pid and end time makes a fossil self-identifying FROM
  ##     CONTENT, which is the only thing a reader actually has.
  ##
  ##   * ISSUE 1477's TRUNCATION HOLE. EVERY PREFIX OF A GREEN RUN IS ITSELF A
  ##     GREEN RUN, because all four counted shapes (FAIL$, GOLD?$, RESULT?$,
  ##     ^FATAL) need a line to EXIST -- verified at 1, 10, 40, 80, 120 and 170
  ##     lines of a real 169-line verdict, zero counted failures at every length.
  ##     "No trailer => did not finish" is decidable where "short file" is not.
  ##
  ## ⚠ AND IT STATES THE ARITHMETIC CLAUDE.md SPELLS OUT BY HAND. `cases` is
  ## Start lines; `blocks` is "Total num fail:" lines, normally one fewer; a
  ## short count is a death even when every line present is green.
  ##
  ## ⚠ `skips=` IS HERE BECAUSE OF WHO READS ONLY THIS LINE (issue 1487). A
  ## reader who reads nothing but the trailer sees `counted_failures=0` and
  ## concludes the tree is green AND fully measured, and those are two different
  ## claims. `skips=` separates them: zero failures over N cases, of which this
  ## many rows announced that they did not run. It is a COUNT, never a verdict
  ## -- the names are in the `skip:` lines inside the blocks, which is where the
  ## case they belong to is written. It sits after counted_failures so the two
  ## are read together, and before `end=`, which stays last.
  set t1_ended [clock seconds]
  puts $fd "T1-RUN-END pid=[pid] cases=$t1_cases blocks=$t1_blocks\
 counted_failures=$t1_failures skips=$t1_skips elapsed=[expr {$t1_ended - $t1_started}]s\
 end=[clock format $t1_ended -format {%Y-%m-%d %H:%M:%S}]"
  close $fd

  ## ⚠ COPY, DO NOT RENAME. A rename would hand the canonical name over and
  ## DELETE this run's own answer -- which is precisely the "lost cleanly"
  ## outcome this ruling exists to avoid: the second finisher would erase the
  ## first's verdict, tidily instead of mid-write, and the batch would have
  ## traded a loud data loss for a quiet one.
  ##
  ## The lock is taken HERE and nowhere else: one file copy, not a whole run.
  ## It fails open by construction (t1_lock_take returns a sentence rather than
  ## raising), because a lock must never become the reason T1 has no answer.
  set lock_busy [t1_lock_take $lock_file [t1_lock_env T1_LOG_LOCK_WAIT 60] \
                                         [t1_lock_env T1_LOG_LOCK_TTL 300]]
  if {$lock_busy ne {}} {
    puts "NOTE: publishing $run_log_fn as $log_fn WITHOUT the publish lock ($lock_busy)."
    puts "NOTE: both verdicts are complete under their own names; $log_fn is whichever copied last."
  }
  if {[catch {file copy -force $run_log_fn $log_fn} e]} {
    puts "WARNING: could not publish $run_log_fn as $log_fn ($e)."
    puts "WARNING: this run's verdict is COMPLETE and is in $run_log_fn -- read that."
  }
  catch {file delete -force $lock_file}
  ## The stdout echo says the same two numbers for the same reason the trailer
  ## does (issue 1487): "0 counted failures" alone is a claim about correctness
  ## that reads as a claim about coverage.
  puts "VERDICT: this run's answer is $run_log_fn ($t1_failures counted failure(s) and $t1_skips skipped row(s) over $t1_cases case(s)); published as $log_fn"
  if {$t1_skips > 0} {
    puts "NOTE: $t1_skips row(s) announced that they did NOT run -- `/usr/bin/grep -n '^skip:' $run_log_fn` names them, under the block of the case each belongs to. Zero counted failures is not the same as full coverage."
  }
} else {
  puts "Couldn't open $run_log_fn to write.  Investigate please."
}
## ⚠ THE OWNER DELETES ITS THROWAWAY HOME HERE, AFTER THE TRAILER (DECISIONS D5)
## -- never before it, because every case and every child of this run lives in
## that HOME until the last one has been scored. A no-op for a nested run (it
## owns nothing), for XSCHEM_TEST_HOME=real or =<dir> (nothing to delete but a
## private display's record), and for XSCHEM_TEST_KEEP_HOME=1 (kept, and said).
## A run that dies before reaching this line is collected by the next run's
## sweep, which also kills a private Xvfb it had recorded.
t1_home_release
## ⚠ NOTHING TO RELEASE HERE ANY MORE, AND THAT IS THE POINT. The lock used to be
## held for the WHOLE RUN and released at this line on both arms. It is now taken
## and dropped around the single file copy above, so by the time control reaches
## here this run holds nothing -- and deleting `$lock_file` unconditionally at
## this point would destroy ANOTHER run's publish lock, which is a new defect
## wearing the old line's clothes.
##
## ⚠ A RUN THAT DIES MID-PUBLISH STILL LEAVES THE LOCK BEHIND, ON PURPOSE. There
## is no trap handler here and there should not be one: the next run breaks a
## lock on EVIDENCE -- the owner pid is gone, or its cmdline is no longer the
## script that took it -- never on hope and never on a timer alone. A crashed run
## therefore costs the next one a printed NOTE, not a wedged tree.
