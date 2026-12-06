# Receipt — crew H, close: issue 1923 (a netlist keeps the selection on the sheet shown)

Close agent of crew H, night of 2026-12-06, in `/home/analog/gopw` on top of `660f9cafb`.
Base build `/home/analog/gb15` (`63d9e547f`), run and not edited: `git status --short` there
shows only its marker file, and no file of that tree is newer than my first runner. Probes
and logs: `/home/analog/gbs15/H/`, every file of mine prefixed `c_` (the driver-shaped
runs keep the names the fix agent's runner gives them, `e_t1_c_*.txt`), every log written
through an absolute path. Everything ran through `nice -n 15 ionice -c 3`, one heavy
process at a time; xschem ran through `gated_xschem.sh` and `run_suites.sh` under
`env -u DISPLAY AUDIT_DISPLAY=private` (a private Xvfb with openbox from `:200`, or
`--nogui`), through `env -u DISPLAY tests/headless/run.sh` (the golden cases, `--nogui`),
through `env -u DISPLAY HOME=<a folder of mine> ./src/xschem --nogui ... -d 3 -l <log>`
(the allocation log) and, driver-shaped, under `env -u DISPLAY` (arm h) and
`env -u DISPLAY xvfb-run -a -n 380` (arm d). Never `:0`, `:99` or the user's screen.
Nothing is committed. The full regression was not run. The throwaway copy
`/home/analog/gopwx` was made once (two builds: none for the Tcl breaks, one for the C
breaks) and is removed.

## 1. The blocker: ASE-L's doors at the design's own level

Where the park belongs. `op_annot::save_cards` has two callers in the product:
`ase::op_cards_capture` (behind every netlist of ASE-L, through `ase::netlist_in_place`)
and `op_annot::write_save_file` (the Create .save file command of `src/xschem.tcl`). So
the selection got a holder in two places that never hold at the same time.

- `op_annot::sel_keep` and `op_annot::sel_back` (new, `src/op_annot.tcl`). `sel_keep`
  takes the selection off the sheet as a value (`xschem selection_park`) and notes the
  window, the sheet, the hierarchy path, the level and `no_draw`. It answers `{}`, and
  then all is as before, when a gesture is under way (any word of `ui_state` beside
  `SELECTION` and `MENUSTART`, the test of `netlist_sel_keep()`) or when the engine says
  nothing is selected (`xschem get lastsel` and the `SELECTION` word, not the flags on
  the objects). `sel_back` puts it back only into that window on that sheet under that
  path at that level, and then asks for one redraw when the window drew at the start.
- `ase::netlist_in_place` (`src/ase.tcl`) brackets its whole body with the pair: the
  netlist, `ase::op_cards_capture` and `ase::facts_capture`. Its failure road (no netlist
  produced) goes through the same end; the sentence of the error is the one it was.
- `op_annot::save_cards` brackets its oracle netlist and its walk with the same pair,
  after its refusals and before its `catch`, and gives the selection back after
  `op_annot::_restore`. Its `xschem unselect_all` stays (the walk's precondition when
  nothing was parked).

One selection, one holder. At the design's level the door's bracket parks and the
capture's bracket behind it finds nothing; from a lower sheet the round trip of issue
1916 has the selection as a value, and both brackets find nothing; Find in design's hold
likewise. The verifier's cure parked around the capture only; with the bracket around
the whole body the netlister parks nothing either, so the window is drawn once more
than by the same door with nothing selected, where the capture's bracket alone gives
two (break t1 below: the row reads `{1 0 0 2}`).

Why I ask the engine's word and not the flags: my first cut called
`xschem selection_park` whenever no gesture was under way. With a move under way on the
memory undo engine the netlist ends the move and leaves its flags on the objects (open
item 2 of the issue); the capture's bracket then took those flags up and gave them back
as a selection, which the base build does not do. Found by a row of my own
(`c_q2.tcl`), cured before anything else was measured, and shown by `c_p3on.tcl` below.

Measured, the verifier's probes in the clone after the change (`c_probes.sh`, logs
`c_v_*.log`, each compared with the verifier's own log of the clone):

- `v_p2c.tcl` (`c_p2c.log`): Recreate, Recreate, Run, Recreate, Run with OP saving on: 2
  selected before, 2 after, five of five; with it off the same.
- `v_p2.tcl`: at the design's level 8 selected, 8 after Recreate with 0 pixels of
  difference, the same after Netlist and Run and after the run's end, and the move after
  it moves what the same selection moves. From a lower sheet as before (3 of 3, 0
  pixels). Find, a Recreate, Find next: the instance stays selected and Find next goes
  into the block, from the top and from a lower sheet.
- `v_p2b.tcl`: twelve presses, six selections: the same count after each; the call that
  takes the selection is `selection_park` in `op_annot::sel_keep`.
- `v_p6.tcl`, the `V6c` lines: 0 pixels differ right after the door (the verifier had
  2830) and 0 after the next redraw. `v_p6b.tcl`: Find's instance is selected after a
  Recreate in all three states.
- `v_p3.tcl`, the 132 cases of a gesture under way: `c_p3_diff.txt` is empty, the clone
  prints the base build's lines. `c_p3on.tcl` is the same probe for ASE-L's door with OP
  saving ON (the verifier's session had it off): ten cases, two engines, five gestures,
  base and clone print the same lines (`c_p3on_diff.txt`, empty).
- `v_p1.tcl`: 70 of 70 doors; in the failing half 28 lines differ from the verifier's
  log, every one a tEDAx line whose answer went from 0 to 1 and whose Netlist button
  from green to red (item 4); with those two words taken out the logs are the same.
  `v_p1c.tcl`, `v_p1d.tcl`, `v_x2.tcl`, `v_x3.tcl`, `v_d4.tcl`: the verifier's lines.
- `v_p4.tcl`: 40 of 40, the tabbed interface off and on.
- `v_p5.tcl`: the pin-only selection kept; the menu command that waits: 65544 to 65544
  and 2 selected to 2 by `n`, Shift-N and the verb (item 3); the persistent command with
  a segment placed: 9 to 0 and 2 to 0, as before (item 3, left).

## 2. Rows for the guards

In band H of the suite, all on both arms:

- the sheet-and-level test of `netlist_sel_back()`: the verifier's trial (a top sheet
  and a block with the same counts, the stand-in for `netlist` goes down into the block);
- the `ui_state` word given back: the stand-in asks for the menu's Insert wire while the
  netlist runs (`xschem wire` with no coordinates, which needs no display); afterwards
  the window holds 65544;
- a six-element value of `selection_unpark`: read, the partly selected polygon left
  unselected, every other part back;
- the polygon index of a value: the control (the sheet's own index), one past the last
  polygon, far past it, below zero; each call in a process of its own
  (`tests/headless/netlist_keeps_selection_child.tcl`), so that the suite lives when the
  call dies;
- Shift-N by its key is band N now and runs on both arms: `xschem callback <canvas> 2 0
  0 78 ...` writes its netlist without a display too (`c_q1.tcl`).

**No row holds `rebuild_selected_array()` at the head of `netlist_sel_keep()`.** With it
taken out the row I wrote for it (two objects selected with `fast`, then a hierarchical
netlist) stays green: the `select` verb sets the `SELECTION` word itself, so the test
behind the rebuild passes without it. Every selector I read that is reached from Tcl
either sets that word or rebuilds before it returns (`select`, area selection,
`select_dangling_nets()`). I found no door that reaches the netlist with flags on the
objects and the engine's word not yet set. The row stays, named for what it holds (the
`fast` selector, red on the base build); the suite says in a comment that it does not
hold the guard.

## 3. A window that idles with a word of `ui_state`

Built for the menu command that waits for its first click, left for the persistent wire
command after a placed segment.

- **65544** (`MENUSTART` and `SELECTION`; `infix_interface` off and the `w` key, or the
  menu's Insert wire). By the code: nothing is begun, no object rides the pointer, no
  rubber band is up; the command is in `ui_state2`, which neither the parking nor a
  driver writes; the only writer of `ui_state` on the netlister's road is
  `unselect_all()`, which zeroes it only with something selected, so with the selection
  parked the driver meets what it meets when such a command waits and nothing is
  selected. `netlist_sel_keep()` now parks beside `MENUSTART`
  (`if(xctx->ui_state & ~(SELECTION | MENUSTART)) return NULL;`), and
  `netlist_sel_back()` gives the `SELECTION` word back beside the word the window
  holds. By the probe (`c_p5.tcl`, on a display, base and clone, `c_p5_gb15.txt`,
  `c_p5_gopw.txt`): after the verb, the `n` key and Shift-N the two objects are selected,
  `ui_state` is 65544, the next click starts the wire (65545) and the one after it
  places it, exactly as with nothing selected. The base build: 0 selected, the command
  dropped, the clicks do nothing.
- **Behind ASE-L's door with OP saving on** the selection is kept (2 to 2) and the
  waiting command is ended (65544 to 8). That is the capture's walk, not the parking:
  with nothing selected the same door ends it on both builds (`wait-wire nosel asel`:
  65536 to 0), and with OP saving off the command still waits (`aselx`: 65544 to 65544).
  Listed below as a new defect.
- **9** (the verifier's "persistent" state) is not an idle window to the engine, and I
  left it. By the code: under `persistent_command` the click that ends a segment calls
  `new_wire()` with `PLACE` and no `END`, which stores the segment and begins the next
  one at the click with `STARTWIRE` kept; from the first pointer motion on a rubber band
  follows the pointer. The word is the word of the verifier's own gesture case `wire`
  (`v_p3`: `ui 9->0 sel 2->0`), which is decided to stay as on the base build, and the
  engine holds nothing that tells the two apart but a rubber band of length zero, which
  lasts until the pointer moves. The persistent command AT REST (a wire drawn, then
  Esc) holds no word of `ui_state` (`xctx->last_command` only): it is parked like any
  idle window since the fix agent's change, and the next click starts a wire
  (`c_p5.tcl`, the `rest` lines; a row of band I).
- With the `m` key and `infix_interface` off a selection starts the move at once (40),
  so a move that waits for its click with something selected was not reached.

## 4. The tEDAx answer and the table

- `xschem_cmds_n()`'s `netlist` branch (`src/scheduler.c`): `err =
  global_tedax_netlist(...)`. Band F's row no longer leaves tEDAx out: into a directory
  that is there and cannot be written each of the five formats answers 1.
- `global_verilog_netlist()` and `global_tedax_netlist()`: `if(!global)
  str_hash_free(&subckt_table);` beside the `undo_push_drop()` of the same road.

Measured with the allocation log (`c_m7.sh`: `-d 3 -l`, `src/track_memory.awk`, the fix
agent's `m7.tcl`, one run at a time, `c_m7_totals.txt`), bytes left after one and after
four current-level netlists:

| build | SPICE | Verilog | tEDAx |
|---|---|---|---|
| base | 883 / 883 | 253899 / 1012947 | 253899 / 1012947 |
| clone | 883 / 883 | 883 / 883 | 883 / 883 |

883 is what a session that only loads the sheet ends on.

## 5. The question and band W

- `netlist-keeps-selection` (`src/startup_quiz_bank.tcl`): its statement is true after
  item 1 (Netlist and Run keeps the selection; rows of band A press it to the end of its
  run on both arms). The explanation names ASE-L's Netlist and Run with the OP
  parameters saved (409 characters); the proof holds the new literal of
  `netlist_sel_keep()` and the two brackets (`P_order` over `src/ase.tcl` and
  `src/op_annot.tcl`).
- Band W: there is no real reason for a `skip:` on the arm without a display. A second
  context exists there and the stand-in runs, so the band runs on both arms.
- Two skip reasons I had written myself were untrue as well, and I measured before
  keeping them (`c_q4.tcl`): Netlist and Run needs no session window (the run starts and
  ends without a display), so its row runs on both arms; Find in design answers 0 for a
  session whose window is not open, which is now what the `skip:` line says.

## 6. The suite, red first

`tests/headless/test_netlist_keeps_selection_1923.tcl`, in the clone: without a display
ALL PASS, 142 checks, 6 `skip:` lines (the pictures and draws of bands A, N and D, the
round trip from a lower sheet, Find, the count of modal boxes); on the private Xvfb ALL
PASS, 155 checks, no `skip:` line (`c_s_nogui_final2.log`, `c_s_gui_final2.log`).

The same file run by the base build (`c_s_base_nogui_final.log`,
`c_s_base_gui_final.log`): 97 FAILED (45 passed) without a display, 106 FAILED (49
passed) with one. Rows of the new bands that are green on the base build, and why:

- the fixture rows of band A;
- "A memory option on: one more instance selected ... makes nine": on the base build the
  memory engine brings the hidden flags back with that click (the fix agent's finding).
  It is red with both brackets out (t3 below);
- "A a walk that leaves the window on another sheet": the base build unselects before
  its walk; red with the holder's own test out (t5);
- "H a netlister that comes back on another sheet": the base build parks nothing; red
  with the guard out (c2);
- "I the limit ..." (the persistent command with a segment begun) and the two W rows the
  fix agent listed: as before, on purpose.

Breaks made on purpose in the throwaway copy (`c_break.py`, `c_brk.sh`; the clone's
suite file run by the copy; logs `c_s_x_<break>_<arm>.log`). Tcl breaks, no build:

- t1, the bracket of `ase::netlist_in_place` out: the four "the selection had one
  holder" rows, the limit row and the waiting-command row of band A (each reads which
  holder parked), and on a display the two picture rows (the window drawn twice more
  than with nothing selected) and the row from a lower sheet. The selection itself is
  still kept, by the capture's bracket.
- t2, the bracket of `op_annot::save_cards` out: the four rows of "op_annot::save_cards
  called by itself" (the selection gone, the next move moves nothing), and the holder
  rows.
- t3, both out, which is the clone as the verifier met it: every "after Netlist >
  Recreate at the design's own level the same objects are selected" row with the option
  on, the next move, the one more instance (`{1 1 0}`), the next Delete, and on a
  display Netlist and Run, the picture rows, the lower sheet and Find: 18 rows without a
  display, 24 with one.
- t4, the redraw of `sel_back` out: the two picture rows of band A (2233 pixels differ
  right after the door, 0 after the next redraw).
- t5, the test of where the window stands out: "A a walk that leaves the window on
  another sheet".
- t6, the gesture test of `sel_keep` out, and t7, the engine's own word out: the limit
  row of band A, once each.
- t8, the mask without `MENUSTART`: "A a menu command waits for its first click when
  Netlist > Recreate is asked".

C breaks, eight at once, one build (`c_makex_c1+...+c8.log`, no warning), the suite
without a display, 8 FAILED:

- c1, `MENUSTART` out of `netlist_sel_keep()`: the two rows of band I for the waiting
  command;
- c2, the sheet-and-level test out: "H a netlister that comes back on another sheet";
- c3, the `ui_state` word out: "H a command the window took up while the netlist ran";
- c5, a six-element value refused: "H a parked selection with six elements";
- c6, the bounds of the polygon index out: "H a value whose polygon index ...". The
  child's lines: one past the last polygon is taken (4 selected), far past it the
  process ends with no last line, below zero it aborts (134); the suite goes on;
- c7, Shift-N's `netlist_sel_back()` out: band N, on the arm without a display;
- c8, the tEDAx answer dropped again: band F's row;
- c4, the rebuild out: no row (section 2).

## 7. The netlists are the same bytes

The fix agent's comparison once more with the final build (`c_netcmp.sh`, `h_net.tcl`;
`c_net/verdict.txt`): every schematic of `xschem_library/examples` (56) and every bench
of `sky130A/xschem_libs/sky130_tests_ase` (48), five formats, three roads, written by
the clone with everything on the sheet selected and with nothing selected, against what
the untouched base build wrote with nothing selected (the fix agent's run,
`h_net/gb15.<set>.sel0`). 840 and 720 netlists, none empty, 0 lines differ in each of the
four comparisons; the count selected after is the count before in 840 of 840 and 720 of
720. The committed golden cases: `== HARNESS: PASS ==` (`c_gold.log`).

## 8. Suites run

Through `run_suites.sh --nogui` (`c_o_nogui1.log` to `c_o_nogui4.log`), all passed but
one self-skip: `test_netlist_keeps_selection_1923` 142, `test_startup_quiz` 326,
`test_issue_stamp` 102, `test_walks_leave_window_1916` 109, `test_ase_find_var_1909`
184, `test_undo_selection`, `test_ase_netlist_display` 5, `test_op_annot` 486,
`test_ase_core` 695, `test_ase_preflight` 381, `test_op_dump_altshow` 71,
`test_unused_attr_0970` 67, `test_walk_keeps_file_time_1913` 38,
`test_placement_preview_doors` 210, `test_tedax_extra_pinnumber_0179` 10,
`test_home_isolation` 123, `test_registered_banner_1626` 10,
`test_suite_watchdog_1403` 40, `test_ase_trnoise_gui_1467` 19, `test_ase_dialogs` 37,
`test_ase_final` 82, `test_ase_outputs_eval` 73, `test_ase_probe_deck_1724` 230,
`test_annot_blank_cause_0909` 27, `test_ase_window` 72, `test_ase_optier_0963` 111,
`test_no_untitled_litter` 21, `test_netlist_case_collision` 40, `test_netlist_log`,
`test_selflog_grep_guard` 391, `test_scratch_home_note` 22; `test_ase_log_seam_0207`
skips itself there (it needs Tk).

On the private Xvfb (`c_o_gui1.log` to `c_o_gui4.log`):
`test_netlist_keeps_selection_1923` 155, `test_walks_leave_window_1916` 160,
`test_ase_find_var_1909` 296, `test_undo_selection`, `test_ase_netlist_display` 6,
`test_op_annot` 493, `test_placement_preview_doors` 212, `test_ase_core` 695,
`test_ase_window` 392, `test_ase_log_seam_0207` 49, `test_op_dump_altshow` 71,
`test_ase_trnoise_gui_1467` 65, `test_ase_preflight` 381, `test_no_untitled_litter` 21.
**`test_ase_dialogs` on that arm: 1 FAILED (390 passed), row `G2sens`.** The base build
fails the same row with the same values (`c_dialogs_gb15.log`); it is issue 1436, the
suite is registered for the arm without a display only, and it is not this stage's.

Those are the suites the driver named, every `test_op_annot*` there is (one), and every
suite that names a proc or function I changed (`netlist_in_place`, `save_cards`,
`op_cards_capture`, `write_save_file`, `global_tedax_netlist`, `global_verilog_netlist`,
`selection_park`, `selection_unpark`), plus the fences of the registration lists. No
suite timed out; the load was 11 to 20 throughout.

Driver-shaped (`h_t1.sh`, the fix agent's copy of `/home/analog/gbs15/E/e_t1.sh` that
writes into this crew's folder, with the list `/home/analog/gbs15/H/c_list.txt` given by
its absolute path; `e_t1_c_h2.txt`, `e_t1_c_d2.txt`): arm h `T1-PASS banner=1` 142
checks, arm d `T1-PASS banner=1` 155 checks; `test_no_untitled_litter` after it on each
arm `T1-PASS` (19 and 22 checks). No file with a `~` in the tree afterwards.

The build (`c_make1.log`, four compiles): no warning line. `make -C src -n` names no
compile at the end. `tclsh tests/headless/issue_stamp.tcl`: `ok (0 problems)`.
`git status --short --ignored | /usr/bin/grep '~'` is empty.

## 9. Documents

`doc/claude/issues/1923-*.md`: a section for the close pass, the rows, the limits (the
persistent command once a segment was placed; the waiting command behind ASE-L's door;
the guard with no row), Open 1 with what a refusal would break (the verifier's list),
Open 2 and 3 (the hidden flags with a gesture under way; `xschem move_objects` with
nothing selected), `open=3` in the stamp. `doc/claude/specs/ase_l.md`: the paragraph "A
netlist keeps the selection on the sheet shown" (ASE-L's doors, the idle window, the
limit, the two small cures). `doc/claude/TEST_LESSONS.md`: four lessons (a row that
drives the engine's verb does not press the product's door; two holders hide the
removal of either; a motion at the pixel of the motion before it is dropped; a skip
reason is measured before it is written). `tests/run_regression.tcl`: the two notes of
the suite.

## Not measured, or not done

- No valgrind run: the allocation log was the instrument for item 4, and the C change
  beside it is one mask.
- The C breaks were run on the arm without a display only; their rows are the same on
  both arms but for the pixel leg of band N.
- `op_annot::write_save_file` itself was not called (on a display it opens a text
  window); its first statement is the `op_annot::save_cards` the rows call.
- ASE-L's doors in the tabbed interface: not run (`v_p4.tcl` covers the editor's doors
  there).
- Netlist and Run with a gesture under way: Recreate only (`c_p3on.tcl`).
- The Shift-N row still gives its key at the window's corner (the verifier's lesson
  about the object under the pointer); it is green and I did not move it.
- The full regression, by the brief.

## Slips of mine

- The netlist comparison ran past my shell's two minutes and went on in the background;
  I started no other xschem until it had ended.
- The first cut of the capture's bracket took up flags the engine did not call a
  selection (section 1). Two rows of mine clicked the same two points in a loop and
  stored the wire once (a motion at the pixel of the last motion is dropped); both
  corrected before the red-first runs.
- I wrote "the run is started and watched by the session window" as a skip reason before
  measuring it. It was untrue; the row runs on both arms.

## Decisions that are the user's

1. The fix agent's second one stands, and at ASE-L's doors the time is longer: the
   selection is off the picture from the netlist to the end of the capture's walk, and
   comes back with one redraw.
2. The verifier's second one stands: whether "Save device OP parameters" may walk the
   hierarchy in the design window at every netlist of ASE-L at all.
3. The persistent wire command after a placed segment (`ui_state` 9) is treated as a wire
   being drawn: a hierarchical netlist ends it and unselects. To keep the selection
   there the engine would have to tell "the next segment is begun and the pointer has
   not moved" from a wire under way. Whether that is wanted is the user's.

## New defects (not cured, not filed)

1. **The capture's walk ends a menu command that waits for its click.** Base build and
   clone. `infix_interface` off, the `w` key (or Tools > Insert wire), then ASE-L's
   Netlist > Recreate with "Save device OP parameters" on: `ui_state` 65536 to 0, and
   the next click starts no wire. With the option off the command still waits.
   Reproduction: `c_p5.tcl`, the lines `wait-wire nosel asel` and `wait-wire nosel aselx`
   (`c_p5_gb15.txt`, `c_p5_gopw.txt`).
2. **With a move under way on the memory undo engine, the capture's walk goes down into
   the wrong instance.** Base build and clone. One instance selected, `xschem
   move_objects start`, Netlist > Recreate with OP saving on: the netlist ends the move
   and leaves its flags on the objects (open item 2); the walk's own `select` then has
   two instances flagged, `descend` refuses ("not-descendable:resistor"), the session
   says "1 instance(s) ARE in the netlist and the walk could not reach the block", no OP
   card is made below that block, and 2 objects are selected afterwards. On the disk
   engine: 0 selected and the walk is right. Reproduction: `c_q2.tcl`, the `Q2b memory`
   line (`c_q2_gb15.log`, `c_q2.log`).
3. `test_ase_dialogs`, row `G2sens`, is red on a display on both builds: issue 1436, on
   record; named here because a run of this pass met it.

## Time

02:28 to 03:12 by the clock, with the machine's load between 11 and 20; about ten
minutes of that was waiting for suites and for the netlist comparison.
