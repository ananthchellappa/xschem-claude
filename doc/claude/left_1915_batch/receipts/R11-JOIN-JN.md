# R11-JOIN-JN: the join J_NET of the eleventh round (the netlist's writers and the property form)

Copy: `/home/analog/g11zn`, a linked worktree at `3d353f06f` (the merge copy's commit after item
V's pick; configured and built by the driver). Scratch, probes, mutation runs and logs:
`/home/analog/gbs15/R11/JN/`. First `date`: 15:48:48 on 10 December 2026; this receipt was
written at 16:18:35.

Items that meet here: U (issues 2149, 2150), V (2151, 2152), W (2153, 2154; 2062 for the typed
command), X (2155, 2156).

## What the join found

**Nothing of the product was changed.** Every sentence of the join's notes was driven on the
merged code by a probe first, and each held: the two netlist items are right together on all
four writers, and the two items of the property form do not meet in a line (the sentence of
issue 2154 stands in the schematic window's status line, not in the form). The join's rows
fence what stands; each was seen red with one item's work switched off (below). One state at
the meeting place is not what the user's rule for forms asks, is older, is written as a Limit
of issue 2155 and has more than one cure: the open card O1.

Read whole in this copy, each once: `format_part_wrapper()`, the head of
`print_spice_element()` down to its parse loop, the heads of `print_vhdl_primitive()` and
`print_verilog_element()` (`src/token.c`); `verilog_block_netlist()`
(`src/verilog_netlist.c`); `link_symbols_to_instances()`, `sch_placed_as_symbol()`,
`reread_file_state()`, `reread_symbol_in_place()`, `netlist_reread_kept_say()`,
`netlist_reread_changed_symbols()` and, of `load_sym_def()`, its head down to the read loop
and its tail from the loop's end (the 600 lines of the loop between them were searched for
every line that names the list's length, the file's note or a return, and not read line by
line) (`src/save.c`); `remove_symbol()` (`src/actions.c`); the Shift-N arm of
`handle_key_press()` (`src/callback.c`); `drc_check_as()`, `drc_check_cell()`
(`src/editprop.c`); in `src/scheduler.c` the arms `netlist`, `load_new_window`,
`end_live_drag`, `print`, `setprop` whole, the arm `undo` (one line, to `perform_action()`)
and the `undo` arm of `run_core()`; `slickprop::watch_limits`, `limits_inputs`, `set_field`,
`limits_check`, `update_warning`, `load_pos`, `min_size`, the tail of `edit_form` from the
call of `place_inside_screen` to its return, `field_limits`, `limit_widgets`,
`devlim::register`, `spec`, `to_um`, `fmt`, `whole_text`, `corrections`, `say`, `drc_group`,
`clamp_edit`, `not_taken` (`src/property_form.tcl`); `edit_prop`, `place_inside_screen`,
`place_inside_screen_grew` (`src/xschem.tcl`). Not read: `devlim::judge`, `violations`,
`rule_text`, the body of `edit_form` above its tail, `geom_inside_screen`.

What the reading says of the order of the items' lines:

- The `netlist` arm: the options are read, the two teardowns and the give-up of a move come
  first, `keep_symbols` is set from `-keep_symbols`, the selection is parked, THEN
  `netlist_reread_changed_symbols()` (V), then `netlist_unworked_begin()`, the driver, the
  selection back, `netlist_unworked_end()`. The key of a netlist of this level has the same
  order. The standing check of the limits (`drc_check_cell()`, W's grouping in
  `drc_check_as()`) runs inside the drivers, so after V's read: row V2151-J4.
- The four printers: U's `format_part_wrapper(inst, &format)` stands after the format is
  settled and before `s=format` in each; in `print_spice_element()` it comes after
  `resolve_netlist_format()`, `warn_unused_instance_attr()` and `netlist_unworked_uses()`.
  It reads the template of `xctx->sym[xctx->inst[inst].ptr]`: after V's read that is the
  symbol read again, in the same place of the list (row JN1's V2, row JN4).
- `load_sym_def()` ends with ONE `xctx->symbols++`; `remove_symbol()` moves entries only
  behind the one it frees, so on the last entry it moves nothing.
- Item Y's pick has no hunk in `src/scheduler.c`; item W's has none either (it reads what
  `setprop` already did: `devlim_not_taken()` before the undo step, `devlim_clamp()` after
  the write). The `print` arm was read all the same.
- Who reads `devlim::corrections` in the merged copy: `slickprop::limits_check` (`lassign
  $fix tok value msg short`, kept), `devlim::clamp_edit` (`lindex $fix 2`, `lindex $fix 3`),
  `devlim::not_taken` (`lassign $fix f v msg`). All three take a fix of three or four
  elements. No other file of `src/`, `sky130A/` or `xschem_library/` calls it (the quiz bank
  names it in a proof).

## Rows, and how each was seen red

All fence what stands. "Red" below is a run of the suite with one thing switched off; the
wrapper scripts and their outputs are in `/home/analog/gbs15/R11/JN/mut/`.

`tests/headless/test_netlist_last_token_wrapper_2149.tcl` (helper `lt_netlist` takes the
flags of `xschem netlist`):

- **JN1** SPICE: a source's symbol saved elsewhere with `tcleval(@name @pinlist dc=@value)`
  while the sheet is open: the first netlist has `V1 A 0 dc=3` (the instance's value) and
  `V2 A 0 dc=7` (the saved template's), the device after it and the list's order as they were.
- **JN2** Spectre, **JN3** a primitive's VHDL and Verilog formats, **JN4** a netlist of one
  level with a saved template value that ends in a backslash (the row reads that value from
  the sheet's copy too: the line alone cannot tell it from a plain 1).
- Red, two ways. With V's read off (`set keep_symbols 1`, the one switch that turns it off):
  JN1 to JN4 red, the lines are the old format's. With U's parting off (ONE build with
  `if(1) return;` at the head of `format_part_wrapper()`, put back with `git checkout --
  src/token.c` and built again; `git diff --stat -- src` is empty): JN1 to JN4 red with the
  saved format's line and no value (`V1 A 0 dc=`, `vsource 'ac='`, `after 2 ns *`), beside
  U's own LT rows.

`tests/headless/test_verilog_generator_name_2150.tcl`:

- **VG5** the suite's sheet of three generators: its ordinary symbol saved elsewhere with a
  `verilogprefix`: the first Verilog netlist names `pp_vplain` beside `vgen_tcl_VDD
  vgen_tcl_VSS pre_vpre_tcl_VDD`, no `@`, no backslash, the list as it was.
- **VG6** a scratch copy of the tree's `xschem_library/generators/test_generators.sch` with
  `tier.tcl`, `res.tcl` and a copy of `res.sym`; `res.sym` saved elsewhere with another word in
  its `verilog_format`; undo on disk and in memory: the first Verilog netlist has the saved
  line and `res_tcl_100`, the next is the same text, a fresh read gives the same text.
- Red with V's read off: VG5, VG6.

`tests/headless/test_netlist_reads_changed_symbols_2151.tcl`:

- **V2151-J1** (V's reader's note) `xschem load_symbol`, the one command that calls
  `load_sym_def()` for a file: a symbol's file, then a sheet placed as a symbol that places
  symbols the list does not hold: the list is ONE longer each time, its names before in the
  same places. Not seen red (no switch makes `load_sym_def()` append two).
- **V2151-J2** the FIRST and the LAST symbol of the list saved elsewhere at once: both read
  into their places, the line between them as it was, the next netlist the same file. The
  place that already held "the list's names in order are the same" is V2151-S2 (a symbol in
  the middle); J2 adds the two ends, where `remove_symbol()` frees the entry right behind the
  one read again.
- **V2151-J3** THE ROAD for a block: saved elsewhere with `tcleval(@name @pinlist w=1
  @symname)`: `x1 A B w=1 blk_j3` and one definition, SPICE and Spectre.
- **V2151-J4** V with W's standing check: a symbol saved elsewhere with a `drc=` checker it
  did not have: the first netlist after the save collects the checker's finding.
- Red with V's read held off for the whole suite (a trace keeps `keep_symbols` at 1): J2, J3,
  J4 red (and 32 of V's own rows); J1 green, as it must be.

`tests/headless/test_count_correction_said_2154.tcl`:

- **JN1** who calls `devlim::corrections`: the three procs above, one file; the sweep says it
  went through more than 500 procs and more than 20 files. Red with a fourth caller defined.
- **JN2** (both arms) one edit with a size off its limit (a fix of three) and a count off its
  limit (a fix of four), rules in both orders, through the whole-string form
  (`devlim::clamp_edit`): both corrected and told once each, the status line holds the
  count's short form whichever comes last; the typed command's refusal (`devlim::not_taken`)
  raises as before. **JN3** (display) the same list through the form's check of a field
  that is left (`slickprop::limits_check`).
- **JN4** (display) a room of 1366x768, the pointer low in it, `5000` typed into `ns` and
  the field left: the sentence is in the status line, the form asks for the size it asked
  for, its smallest size is the one read when it was built, a second reading is the same,
  the five buttons are whole and the form is inside the room. **JN5** asked to be 150 high
  it stops at its smallest height. **JN6** opened on the plain resistor, `Prev` onto the
  counted one (the form gains a line), the sentence up, asked to be 150 high: the five
  buttons whole and inside the room.
- Red: with `devlim::say` not saying the short form: JN2, JN3, JN4, JN6 (and 13 of W's rows);
  with `slickprop::min_size` emptied: JN5, JN6. JN2 and JN3 were also red once on my own
  wrong reading of the plain resistor's state (W's rows K3 leave it at `value=1u m=3`); the
  rows now read what it holds.

## What I ran

One process tree at a time, every start behind `ok_to_run.sh`, niced; suites through
`run_suites.sh` with `AUDIT_DISPLAY=private`, probes and mutation runs through
`gated_xschem.sh` with `timeout 400`.

- Before any change (15:49:33 to 15:52:55, `before.txt`): the suites of U, V, W, X on the arms
  they are registered for, 24 runs: all PASS.
- After the rows (16:07:12 to 16:10:44, `after.txt`): the same on their arms, with
  `test_startup_quiz` (both arms), `test_issue_stamp`, `test_home_isolation`, and the four
  changed suites with `--logdir`: 32 runs, all PASS. After the last edits (16:14:57 to 16:15:31,
  `final.txt`): the four changed suites on `--nogui`, the display and `--logdir`, 12 runs, all
  PASS (2149: 23 checks on each; 2150: 6; 2151: 49, 52, 52; 2154: 17, 30, 32);
  `test_issue_stamp` and `test_startup_quiz` (`--nogui`) once more after the edit of issue
  2155's file (`after2.txt`): PASS.
- After this receipt and a last change of one comment (16:19:49 to 16:21:08, `last.txt`): 2149 on its
  three arms, `test_issue_stamp`, `test_startup_quiz` and `test_home_isolation` (`--nogui`):
  all PASS.
- `tclsh /home/analog/gbs15/R11/check_lists.tcl /home/analog/g11zn`: `terminators: 2`, no
  duplicates, both lists end at `test_no_untitled_litter`, `quiz: complete=1 questions=442`.
  `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. Both are run again
  after this receipt is in (see the commit).
- `skip:` lines of the last runs, each a row another arm ran: 2151 `--nogui`: F1, F2, Z6 (a
  second tab, the Command window: the display ran them); 2154 `--nogui`: F1 to F5, G1 to G4,
  JN3 to JN6 (the form: the display ran them), L1, L2 (the log: `--logdir` ran them); 2154
  display: L1, L2; 2153 `--nogui`: F1 to F3, D7; 2062: C1, C2 (`--nogui`), C2 (display: needs
  `--logdir`, not run by me for that suite); 2155 and 2156 `--nogui`: every D and I row; the
  two sky130 suites `--nogui`: F1 to F8.

## About my own runs

- Six probes (`probes/p1` to `p6`), each ended by itself; two starts of probe 4 (the first
  pressed `Next` where `Prev` was meant). No run stood at a dialog, none ended at its timeout.
- ONE mutation build (`make_mut.log`) and the build that put it back (`make.log`); the suites
  of the after-run started after the second.
- The launcher prints a suite's `skip:` lines and not its `note:` lines: JN6's note (the
  heights) is in the suite's output only; the figures are in O1 below, from probes 4 and 6.
- Nothing of the tree was saved; the scratch copies of `test_generators.sch`, `tier.tcl`,
  `res.tcl` and `res.sym` are made in the suite's scratch folder and go with it.
- Waited on the load: 120 s in all.

## COMMON point 76: what I searched

`bash tests/headless/owed.sh show` (read only) and `/usr/bin/grep -rl` under
`doc/claude/issues` for `smallest size`, `min_size`, `minsize`, `saved elsewhere`, `read
again`. Open and the user's, near these places and not touched: `rule 1955` (how far past an
edge a place may stand) with its look, and `rule device_limit_focus_scope` (the form's check
when the whole form loses the keyboard, and over a scope of several): rows JN3, JN4 and JN6
leave the field with Tab on one displayed instance, which neither question is about. O1's
question is in no open issue but the Limits of issue 2155.

## What I did not reach

- `warn_unused_instance_attr()` is handed the format before `format_part_wrapper()` parts it
  (issue 0970 beside 2149): whether it warns of a last token that runs into the parenthesis
  was not probed. It is item U's ground alone.
- The six generator lines of `sky130_tests`' `test_generators` after a read again: VG6 uses
  the copy under `xschem_library/generators` (one generator line), VG5 three names.
- tEDAx on THE ROAD; the one state in which nothing is read again (ruled, not widened, not
  probed with a wrapped format); a flat netlist (never run).
- The whole regression; a look by hand; the user's Windows X server.
- `load_sym_def()`'s read loop line by line (see above).

## Confirm cards

none

## Open cards

**O1. Edit Properties after `Prev` or `Next` onto a device with more rows: the form grows
downwards and is not brought inside again, and its smallest size is not read again.**
Older (issue 1955's rule looks at a form for 1.5 s from its first appearance; issue 2155
reads the smallest size once), written as two Limits of issue 2155, met at the join because
it is the one place where the form gains a line after it is built. Measured in a room of
1366x768 on the private display (openbox), the pointer at 650 of 768, a plain resistor and
a sky130 resistor selected, `Properties` > `Edit` (the key `q` in the stock set):

| | the form | its foot | `OK`'s foot | smallest height |
|---|---|---|---|---|
| opened (on the plain resistor) | 539x379+441+311 | 710 | 706 | 297 |
| after `Prev` (the sky130 resistor) | 539x419+441+311 | 750 | 746 | 297 (a reading then: 337) |
| opened on the sky130 resistor alone | 539x555+441+135 | 710 | 706 | 337 |

The rule keeps 48 pixels free under a form for a task bar: after `Prev` the button row
stands 36 to 40 pixels into that band (inside the 768 room, so rows JN4 to JN6 are green).
Dragged to the stale smallest height the buttons are whole and the field area keeps 26
pixels, not its two rows (66). Options: **A** leave it (today). **B** after `Prev`, `Next`
and a change of the master in the form, read the smallest size again and hand the form to
`place_inside_screen` again: it moves up by what it gained when its foot would pass the edge
(two lines in `slickprop::nav`; a form dragged shorter than the new smallest size grows to
it at that press). **C** hold the form's height at `Prev`/`Next`: the field area gives way
by the rows gained and scrolls, nothing moves. My recommendation: **B**, because it is what
the form does when it opens on that device, and the user's rule of 6 December ("a dialog
whose rows grow keeps its buttons in view or scrolls") names both B and C as right, which
is why it is a card and not built. Whether a task bar covers that band on the user's
Windows X server needs a look of the user's own.

## Look cards

none
