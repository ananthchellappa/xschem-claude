# Receipt — crew C, verify: issue 1918 (items 4 and 8 of issue 1915, Open 2 of issue 1914)

Verify agent of crew C, 2026-12-05, on the uncommitted change in `/home/analog/gopw`
(HEAD `1eb5bca32`). I changed no product code and no suite: `git diff` of the four source
files is byte for byte what it was when I started (compared with a copy taken first,
`v_diff.patch`). My only write in the clone is this file. Base build `/home/analog/gb15`
(`63d9e547f`), run and never edited; `src/hilight.c`, `src/in_memory_undo.c` and `src/save.c`
are the same there as at HEAD, so it is a fair comparand for highlights. Probes and logs:
`/home/analog/gbs15/C/`, every name starting `v_`.

Everything that built or ran went through `nice -n 15 ionice -c 3`, one process at a time,
as lists run one after another (`v_b1.sh` to `v_b9.sh`); xschem only through
`run_suites.sh` and `gated_xschem.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, and under
valgrind with `env -u DISPLAY HOME=$(mktemp -d)` and `--nogui`. Load average was 10 to 15
throughout. `free -g` read 15 to 16 GiB available before the copy and before each valgrind
list; `df -h /mnt/c` 184G free. No sub-agent, no full regression, no commit.

## Findings

**1. should — a value of `xschem hilight_snapshot` written by this build is refused by a
build without the change.** Probe `v_snap.tcl`. The clone writes
`{. { R1} -7 -1007 0 1 1}`; the base build answers `xschem hilight_restore: not a snapshot
(a window's record does not read)` and puts nothing back (`v_snap.new_read_by_base.log`).
The other way works: the base's six-word value reads in the clone, answer 1
(`v_snap.base_read_by_new.log`). What it costs today: I found no way a value leaves the
process. It lives in `ase::ui::sod(<key>,snap)` (the pick modes) and in the hold of Find in
design, both in memory; nothing writes it to a state, a session or a file, and the Tcl
readers take words by index (`ase::ui::sod_hi_steps`). So the user's other build does not
meet it unless a script carries the value across. A form both builds read exists: a record
is read key by key and a key the reader does not know is skipped
(`hilight_snapshot_parts()`), so the mark could travel in a key of its own beside `nets`.
Graded as the driver asked for this case.

**2. should — "With the option off nothing changes" (the issue file, Limits) is not true,
and the case is the default setting.** Probe `v_own.tcl` run with `V_OPT=0` on both builds
(`v_own.new_d_o0.log`, `v_own.base_d_o0.log`): 49 of its 51 lines are the same, two differ.
A net label found by a search on its name (`xschem search exact 0 name l1`), then its net
highlighted in another colour and cleared by name: on the base build the label takes the
net's colour and is plain after the net is cleared, with an empty table; in the clone it
stays in the search's colour while the net is lit and afterwards, until Ctrl-K on the label
or Shift-K. That is defect 5 of the issue file and is meant; but `en_hilight_conn_inst` is
off by default (`set_ne en_hilight_conn_inst 0`), so this is the one thing the user sees
change without touching an option, the issue file says the opposite, and the fix receipt's
two decisions for the user do not name it. For the closer: the sentence, and a third
decision. I did not check whether a row holds it with the option off (K8 and K8b run with
it on).

**3. note — one condition of the change has no row and no visible effect.** With `if(set)`
taken out of the own arm of `propagate_hilights()` (the colour then set in a clear-only
pass too) the suite is green, 70 checks (`v_x5.nogui.log`). In a state where the colour
drawn and the row agree the two forms cannot be told apart.

**4. note — cost.** Probe `v_time.tcl`, three runs per build, alternating, 400 passes
each, the least of three. `xschem_library/ngspice/autozero_comp.sch` (133 instances, 159
wires), three nets lit, `propagate_hilights(1, 1)`: base 28.7 microseconds, clone 35.5
(option off); 27.4 and 38.1 (option on). Every instance highlighted: 26.9 and 32.1.
`xschem_library/rom8k/rom8k.sch` (169 instances): 248.5 and 265.0. So one more lookup per
instance, 7 to 17 microseconds a pass; runs of one build differed by more than that
(27 to 50) on this load. Not something a user sees.

**5. note — a row of the user's own outlives its device.** `v_own.tcl` E and F. R1
highlighted by itself and renamed: the renamed device is plain after the next reload, the
row ` R1` stays, `xschem get hilight_nets` stays 1 with nothing drawn, and a new device
given the name R1 is drawn in the colour at the next reload. The base build does the same
for a plain device; for a `highlight=true` device it dropped the row at the next net
cleared, and now the row stays until Shift-K. The issue file lists it under Limits.

**6. note — `xschem hilight_instname -fast` in a second colour.** `v_own.tcl` A7, A8: the
device is drawn in the new colour while the row keeps the first, and goes back to the first
at the next reload. Without `-fast` the second call changes nothing (A5). The base build
does the same for a plain device.

**7. new defect, not of this stage, on both engines and both builds — undo steps of an
abandoned branch come back.** Probe `v_ring.tcl` (`v_ring.gb15.log`, `v_ring.gopw.log`).
100 edits (the history holds fewer), five undos, ONE new edit, then undo as far as it
goes: the wire count goes 30, 29, 28, 27 and then 106, 105, 104, 103. The last four steps
are sheets of the branch the user undid and replaced. Disk and memory engine alike, base
and clone alike. By reading: `push_undo()` and `mem_push_undo()` set the tail to head
minus the ring size, which after an undo moves the tail back over slots an earlier push
had already given up. A netlist between undo and redo shows it too (`v_p5n.tcl`, the last
walk). Not caused by crew C and not cured: a cure changes the disk engine. For the driver
to file.

**8. observation, not graded — untouched code.** `v_win.tcl` steps 9 and 10: Shift-K
(`xschem unhilight_all`) in a window opened by a descend, after that window went back up
to the top sheet, clears that window and leaves the first window's highlights. I did not
measure the base build in a comparable state (its table was empty by then).

## What held

**Items 4 and 8 reproduced on the base build, gone in the clone.** `p1.tcl` of the fix
agent, both builds (`v_p1.base.log`, `v_p1.new.log`): R1 by itself, a net it does not sit
on lit and cleared: base plain, table empty, `hilight_nets` 0, on both engines; clone R1
drawn, row ` R1 -7`, 1. After a descend and back the same split. Valgrind, the fix agent's
`vg.tcl`, memory engine, one run at a time: base three edits 543 bytes under
`mem_serialize_slot`, clone none; base one edit and four netlists with property strings on
the lower sheet 544 bytes, clone none (`v_vg8.*.log`). The two records every run has
(fontconfig, cairo; 320 and 353 bytes) remain.

**The crash.** `p5.tcl`: base dies with `FATAL: signal 11` at the first walk on the memory
engine; clone gives 79 steps and the top sheet's instances in all eight cases
(`v_p5.base.log`, `v_p5.new.log`). Its neighbours, `v_p5n.tcl`: the hierarchy print
(`xschem hier_psprint`), Find in design's walk (`xschem hier_instances` and
`ase::ui::var_find_order`), two netlists and `xschem list_hierarchy`, a netlist from the
lower sheet, a netlist between five undos and five redos. Base: dead on the memory engine
at the first of them, the print. Clone: all five alive, and each line the same as the disk
engine's.

**The memory engine against the disk engine, step by step.** Probe `v_undo.tcl`: one
pseudo-random sequence (wires, devices placed, deleted, moved, an attribute set, undo,
redo, bursts of up to 100 undos, netlist, `xschem list_hierarchy`, `xschem hier_instances`,
descend and back, and in half the runs highlights of devices and nets), and after every
step the SVG export of one fixed window on the sheet (length and CRC), the instance and
wire counts and the instance names. Twelve sequences of 400 steps (three seeds, with and
without highlight steps, the option on and off) and two of 700 steps weighted towards
edits (up to 165 wires standing, bursts of 93 to 98 undos, so the history was full and
undone to its end): **clone disk against clone memory, no line differs in any of the
fourteen.** In the copy with the three C files put back to HEAD the two engines differed in
17 to 123 steps of every sequence. The first form of the digest zoomed to fit before each
export; there the engines differ on both builds from the first netlist on, because the view
then follows each engine's own bounding boxes. That is not this change and I did not
follow it further.

**Valgrind on such sequences** (clone, memory engine, 250 steps, seed 11 with highlights
and seed 4242 without; `v_vg.*.log`), and on 100 edits, a netlist or `xschem
hier_instances`, undo to the end, and the disk engine once: no invalid read or write, no
use of an uninitialised value, no block lost in a function of xschem.

**The disk engine.** The base build is not a comparand for a walk (stage A changed what a
walk leaves of the view), so I built the throwaway copy with `src/hilight.c`,
`src/in_memory_undo.c` and `src/scheduler.c` put back to HEAD. With the option off: clone
disk against that copy's disk, no line differs in six sequences of 400 steps, with and
without highlight steps. With the option on they differ, in 205 to 329 steps, and I
followed one to its cause (seed 4242, step 38, `v_stop.*`): the netlister had highlighted
the nets it complains about, R1 (`highlight=true`) sat on one, and after the undo the clone
keeps R1 in that net's colour where HEAD set it and took it off again. That is defect 5 of
the issue file, on purpose.

**Highlights and undo, what the user sees.** Probe `v_hu.tcl`, option off, a plain device
and a net, both builds and both engines. Base disk: a lit net stays lit through an edit,
undo and redo; a device whose highlight was taken off after the edit is plain after undo; a
device highlighted after the edit stays lit through undo; a lit device deleted comes back
lit. Base memory: the second is drawn in the colour with an empty table, the third is plain
while the table holds it. Clone disk is line for line the base disk; clone memory is line
for line the clone disk. So the fix agent's sentence is right: the disk engine never
carried highlights in its undo steps, and the memory engine now does what it does.

**The own highlight** (`v_own.tcl`, option on; disk and memory give the same 51 lines).
Made on a lower sheet: stands after the way up and down, after a net of the device lit and
cleared below, after an edit, undo and a netlist on top; Shift-K on top clears it. The same
name on two levels: each keeps its own colour, taking one off leaves the other. A copy
(`xschem copy_objects`) and a paste do not carry it. Deleted and undone: back in its
colour, redo and undo again the same. `xschem hilight` on the selected device marks the row,
`xschem unhilight` takes it off. The netlist text is the same with and without it. A bus
instance `RB[3:0]`: stands while its bus net is lit and after, taken off by `xschem
unhilight_instname`. A device with no `highlight=true`: as on the base build. `xschem
hilight_instname` answers the empty string, an unknown instance is an error, a second call
changes nothing. A sheet with a label that has no name, a device with no attributes at all
and a symbol that states no type (`v_noname.tcl`): no crash on either engine through a
pass, undo, redo, descend, netlist and select-all-and-highlight.

**A second window** (`v_win.tcl`, on a private display): a descend into a new window. The
mark is in the new window's table; a highlight made below reaches the first window's table
marked; `xschem hilight_snapshot -clear` and `xschem hilight_restore` give both windows
back as they were (answer 2); the second window gone up to the top sheet draws R1.

**A pick mode** (`v_pick.tcl`, on a private display: the fixture and harness of
`test_sod_colours_1906` with R1 given `highlight=true` and put on a net). Direct Plot's
mode entered and left with Esc, nothing picked: the value is the one that stood, R1 marked,
and still after a net lit and cleared and a descend and back. A net picked and the plot
declined: R1's own colour is back. The outputs flavour entered, a net picked, ended: as it
stood, and still after an edit and undo. On the base build R1 is gone after each. A plot
that is made leaves its picks and nothing else, as issue 1906 built it.

## Guards taken out

In `/home/analog/gopwx` (`v_mut.py`, one build after another, rebuilt each time, the suite
without a display; `v_b6.verdict`, `v_x1.nogui.log` to `v_x5.nogui.log`). The three the fix
agent had not taken out by themselves, and four more:

- the own arm of `propagate_hilights()`: K1 K2 K3 K4 K7 K8 K8b K11 L4 R1 R2 R3 R6 R7 P1,
  on both engines;
- `hilight_inst_own()` in the dispatcher branch `hilight_instname`: K1 to K4 K10 K11 L4 R1
  R2 R3 R6 R7 P1 P2; in the same build `redo == 0` in `mem_pop_undo()`: the two U1 rows of
  a walk on the memory engine;
- "a row that is the user's keeps its colour" in `hilight_inst_own()`: K4; the check of the
  seventh word: P3; the six frees in `mem_delete_undo()`: V1 V2 (one build, three bands);
- a new row marked as the user's (`hilight_hash_lookup()`): thirty-four rows;
- `if(set)` in the own arm: none (finding 3).

The copy is removed.

## Suites, in the clone

`test_own_hilight_stays_1918`: without a display 70 checks and one `skip:` line, on a
private display 72. With the base build without a display: 46 failed, 24 passed
(`v_s1.base.nogui.log`).

Without a display, all pass (`v_s2.nogui.log`): `test_mem_undo_header_1914` 20,
`test_walks_leave_window_1916` 109, `test_startup_quiz` 322, `test_issue_stamp` 102,
`test_sod_rect_toggle_1907` 23, `test_ase_find_var_1909` 184, `test_pin_marker_1724` 81,
`test_undo_dir_fail_1725` 28, `test_callback_argc` 50, `test_hilight_case_senders` 21,
`test_selection_dim_1769` 34, `test_selflog_grep_guard` 391, `test_ase_plot` 31,
`test_walk_keeps_file_time_1913` 38, and `test_undo_selection`,
`test_scripted_shape_undo`, `test_undo_link_symbols`, `test_undo_move_keep_selection`,
`test_perform_action_clear_drawing`. `test_sod_colours_1906` and `test_sod_take_back_1903`
skip themselves there.

On a private display, all pass. `test_selection_dim_1769` three times, 92 each
(`v_s3.seldim.gui.log`); the red the fix agent saw once did not come. The pick modes
(`v_s4.gui.log`): `test_sod_take_back_1903` 35, `test_sod_colours_1906` 47,
`test_sod_rect_toggle_1907` 36, `test_sod_rect_1902` 52, `test_sod_pick_no_select_0204` 75,
`test_select_label_text_1904` 12, `test_ase_terminal_pick_1724` 272,
`test_ase_hier_pick_0161` 22, `test_ase_locked_wire_pick_0160` 17,
`test_ase_sod_saved_marks_1901`, `test_calc_pick` 177, with `test_mem_undo_header_1914` 20
and `test_walks_leave_window_1916` 160. The rest (`v_s5.gui.log`): `test_startup_quiz` 407,
`test_issue_stamp` 102, `test_ase_find_var_1909` 296, `test_pin_marker_1724` 151,
`test_undo_dir_fail_1725` 30, `test_callback_argc` 36, `test_hilight_case_senders` 30,
`test_ase_plot` 161, `test_nh_editor_persist` 22, `test_cmdmode_descend_0201` 130,
`test_signal_short_nohier_0230` 11, `test_typeless_symbol_1603` 9,
`test_walk_keeps_file_time_1913` 38, and `test_hover_highlight`, `test_undo_selection`,
`test_scripted_shape_undo`, `test_undo_link_symbols`, `test_undo_move_keep_selection`,
`test_perform_action_clear_drawing`. No `TIMEOUT` (the lists ran with `SUITE_TIMEOUT=1200`).

`tclsh tests/headless/issue_stamp.tcl` answers `ISSUE-STAMP: ok (0 problems)`.

## Not run, not measured

- Of the suites that mention a highlight, the registered ones I did not run:
  `test_ase_conv_gui_1460`, `test_ase_design_window_ro_1761`, `test_ase_plot_outputs`,
  `test_ase_preflight`, `test_ase_simreg_0931`, `test_calc_wave_dest`,
  `test_divis_zero_1628`, `test_node_token_split`, `test_op_annot`,
  `test_placement_wire_gate`, `test_rdw_keys_1245`, `test_rdw_window_1245`,
  `test_registered_banner_1626`, `test_snprintf_fmt_1608`, the `test_wave_*` ones. None
  names a function of the change. `test_key_graph_context` and `test_selflog_output` name
  one, are in no list and leave files or give no result under the runner (stage D's
  matter); not run.
- A simulation after the highlight: the fixture is not a circuit a simulator runs. The
  netlist text was compared.
- Real key presses for K, Ctrl-K and Shift-K: I ran the commands the keys call. Esc was
  pressed for real in the pick-mode probe only.
- A second tab on the same sheet by loading it twice: the editor asks before it opens a
  sheet that is open, and my first probe waited on that question (below). Band W of the
  suite covers the tab a descend opens.
- The guards the fix agent had shown red I did not repeat, the three above excepted.
- The Windows build.

## Decisions that are the user's (from this pass)

1. The one of finding 2: a net label found by a search on its name keeps the search's
   colour when its net is highlighted and cleared, with the option off too.
2. Whether the snapshot value has to read in a build without the change (finding 1).

## Slips of mine

- The first form of the window probe opened the same sheet in a second window, where the
  editor asks a question, and it waited on a private display. I stopped my own two xschem
  processes and my list `v_b8.sh` by pid, after reading each one's command line; the probe
  now uses a descend and carries a deadline. Log of the stopped run: `FATAL: signal 15`.
- The first form of the pick-mode probe did not parse (an open brace of the harness I had
  cut out of the suite); it ran nothing. Repaired and run.
- Twice a process listing came back whole into my output.
- `test_undo_link_symbols` left `xschem_library/examples/nand2~.sch` in the clone on each
  arm (known, stage D); removed.

`git status --short --ignored | /usr/bin/grep '~'` prints nothing at the end.
`/home/analog/gopwx` and `/home/analog/gbs15/C/v_fx` do not exist. No process of mine is
left. `/home/analog/gb15` shows only its marker file.
