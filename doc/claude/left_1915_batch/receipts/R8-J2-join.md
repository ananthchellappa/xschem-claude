# R8-J2: the join of the save family (issues 1973 to 1975, 1978 and 1979, 1980 and 1981)

Tree: `/home/analog/g8z`, on top of `c65df4562`. Probes and logs: `/home/analog/gbs15/R8/J2/`.
The binary every suite below ran is the one built after the last C change (the sweep of
comments in `src/save.c` and `src/actions.c`; object code as after the repair of J1).

## What is built

One defect of the join was found and repaired (J1); the other join points hold as merged and
got rows.

**J1 (issues 1978 + 1980), repaired.** At File > `Quit Xschem` (and Ctrl-w) from inside a
block, `No` for the block and `Yes` for the bench above, Quit notes the block's autosave file
and removes it after the save. `backup_drop_would_unlink()` (behind `xschem backup droppable`)
did not ask issue 1980's question, and Quit's later `file delete` went by the path alone: an
autosave file that another running xschem had written since was removed, with that session's
edits in it. Seen on this tree before the repair with a real second xschem (rows J1a and J1c
red, `q_nogui_before.log`). Now:
- `backup_drop_would_unlink()` (src/save.c) also asks `backup_is_as_noted()`: `droppable`
  answers exactly what `xschem backup drop` (`remove_backup_file_if_owned()`) would do now.
- The removal comes later, when the window has gone up and its one note is about another file.
  So `hierarchy_carry_saves` notes beside the path what the file is at that moment (new: `xschem
  backup stamp <file>`, `backup_file_stamp()` in src/save.c: device, inode, size, time, the four
  things `backup_is_as_noted()` compares), and the new proc `hierarchy_drop_later`
  (src/xschem.tcl; called by `hierarchy_carry` and `quit_carry` in place of their `file delete`
  loops) removes a file only if it still is that.

**Rows added** (`tests/headless/test_quit_asks_first_1978.tcl`, group J on both arms, T7b and
T7c on a display; `tests/headless/test_discard_removes_autosave_1980.tcl`, group J):

| row | what it holds | seen red |
|---|---|---|
| J1a | another xschem wrote the block's file; Quit, `No` block, `Yes` bench: its file stays | on the tree before the repair |
| J1b | the same, `No`, `No` (the road of `xschem backup drop`) | no: issue 1980 already held there |
| J1e | J1a at Ctrl-w's road (`hierarchy_close close`) | no: added after the repair |
| J1c | the other xschem writes the file after Quit noted it and before Quit removes it | on the tree before the repair (by reading, `droppable` alone repaired would leave it red: it needs `hierarchy_drop_later`; that half state was not run) |
| J1d | nobody else wrote it, the block edited twice: Quit still removes this window's file | no |
| J3a, J3a.2 | `Yes` for the bench above, a full disk (the part name leads to `/dev/full`, the stand-in of issue 1974's suite): Quit stops, the alert once, the file as it was, both autosave files kept, no part file; then room again, Quit, `Yes`: saved | no: the join held |
| J3b | the same for the sheet on screen (saved at its `Yes`) | no |
| J3c | a folder that takes no new file, the file writable: the test before the closing lets the `Yes` through and the save is made in place | no |
| T7b, T7c | Quit pressed in the tab Alt-2 made (issue 1981), the bench edited in the first tab one level down: `Ask Save` for the bench, `Cancel` leaves both tabs, the tab in front, the level; then the way up shows the bench with its edit | no |
| J4, J4.2 (1980's suite) | File > `Open`, `Yes` at `save file?`, `No` at `Save an empty sheet?`: the door stops and the autosave file stays; `u` brings the devices back | by a mutation of `save()` (the `Yes` arm answering 0 with the `No` noted): `a_mut.log` |
| J5a, J5b | the note of what this window wrote is of the file after a second write (a new file put in place) and after a write in place: File > `Reload` `Yes` removes it | by a mutation of `write_backup()` (the note taken only at the first write): `a_mut.log` |
| J5c | the bytes put into a file that was there and was not this window's: removed too | no (its first write takes the note) |

The older rows of issue 1980's suite did not hold a second write of the autosave file: under
the two mutations together (one build, the suite on a display) only J5a, J5b, J4 and J4.2 went
red. The mutations were taken out again and the tree rebuilt (the sources compared byte for
byte with the copies kept before them).

**J2.** Row T7 of `test_quit_asks_first_1978` is green on this tree; T7b and T7c drive it from
Alt-2's own tab (the key as it is sent, `xschem callback .drw 2 ... 8`).

**J3, read in the code.** Quit learns that a save failed from the sheet's mark (`xschem get
modified` after `xschem save` in `hierarchy_ask`, `hierarchy_carry_saves`,
`hierarchy_carry_drops`), not from the answer of `xschem save`: it is not blind to a save that
fails issue 1974's way, since `save_schematic()` leaves the mark on every failure and at `No`
of `Save an empty sheet?`. The test before the closing (`hierarchy_saves_can_write`,
`save_file_unwritable`: the file can be written, or with no file the folder) agrees with
`beside_open()`: a read-only file is refused by both; a writable file in a folder that takes
no new file passes and is saved in place (J3c); no file and a folder that takes none is
refused by both. Not changed. `Save an empty sheet?` cannot come up while the closing is under
way: a sheet above the one on screen holds the instance the window went down through, so it is
never empty; for the sheet on screen it is asked at its `Yes`, before anything closes.

**J4, read in the code.** Every caller of `save()` takes -1 as "do nothing": `ask_new_file()`,
`clear_schematic()`, `descend_symbol()` (its `save-cancelled` refusal), the two load arms of
the dispatcher. The callers with `save(0, ...)` never get -1. `save_answered_no()` is 0 after
a `Yes` whose save did not happen, so `discard_backup_note()` is not called there (J4).

**J5, read in the code.** `write_backup()` takes its note (`backup_note_identity()`) at its
end, after the rename, after `part_bytes_in_place()` and after the write in place; every way
out that leaves before it has not changed the file. A write in place that failed leaves the
older note, which the cut file no longer matches: it is never removed by ownership (the safe
side).

**J6.** `test_startup_quiz` is green on both arms: no cap or budget row is red, nothing was
moved.

**J7.** Comments only, in the lines of issues 1973 to 1975 and 1978: the labels of the review
passes are gone from `src/save.c`, `src/actions.c` (the line of `saveas()`),
`src/save_as_form.tcl` and the save and quit procs of `src/xschem.tcl`; each comment cites its
issue. Checked: the C files with comments stripped are the same as before the sweep, the line
counts too (`sweep_apply.py`, `sweep_list.py` in the probe folder). `test_startup_quiz` after it:
green.

**Papers.** `doc/claude/issues/1978-*.md` (the join's paragraph, two Limits) and
`doc/claude/issues/1980-*.md` (the rule names Quit's later removal; the Limit of the levels
above names Quit and Ctrl-w) say the joined state. No new sentence to the user, no new
question, no quiz question (nothing a designer can see changed but a file that stays).

**Procs and functions changed or added:** `backup_drop_would_unlink()`, `backup_file_stamp()`
(new) in src/save.c; the `backup` branch of the dispatcher in src/scheduler.c (`stamp`);
`hierarchy_carry_saves`, `hierarchy_carry`, `quit_carry`, `hierarchy_drop_later` (new) in
src/xschem.tcl.

## What ran

Every suite alone, through `tests/headless/run_suites.sh [--nogui] <suite>` with
`AUDIT_DISPLAY=private` and no `DISPLAY`, at `nice -n 15 ionice -c 3`; all of it after the last
build (`make -C src`, serial) and after the last change to src/. Logs: `tier1_nogui.log`,
`tier1_gui.log`, `tier2_nogui.log`, `tier2_gui.log`, `q_final*.log` in the probe folder. The
verdict lines of these runs (without a display | on a display):

- `test_undo_snapshot_checked_1973`: ALL PASS (24 checks) | ALL PASS (29 checks)
- `test_save_written_beside_and_renamed_1974`: ALL PASS (38 checks) | ALL PASS (46 checks)
- `test_other_writes_say_it_1975`: ALL PASS (16 checks) | ALL PASS (18 checks)
- `test_quit_asks_first_1978`: ALL PASS (23 checks) | ALL PASS (38 checks); once more on a
  display with the action log on (`--logdir`): ALL PASS (38 checks)
- `test_ase_run_asks_at_close_1979`: ALL PASS (4 checks) | ALL PASS (10 checks)
- `test_discard_removes_autosave_1980`: ALL PASS (17 checks) | ALL PASS (41 checks)
- `test_alt2_new_tab_and_menu_keys_1981`: ALL PASS (6 checks) | ALL PASS (41 checks)
- the fences: `test_startup_quiz` ALL PASS (446 checks) | ALL PASS (531 checks);
  `test_issue_stamp`, `test_registered_banner_1626`, `test_home_isolation`,
  `test_ase_saved_results_1705`: ALL PASS on both arms
- the older suites of the family (every `tests/headless/test_*.tcl` that names `backup`,
  `autosave`, `ask_save` or `quit_xschem`: `family.txt`; with the seven above and the fences,
  201 suites on each arm): without a display 156 PASS, 41 self-skipped (they need a display),
  2 FAIL, 2 with no result; on a display 193 PASS, 1 self-skipped, 4 FAIL, 3 with no result.

Every suite that did not pass, by arm:

Without a display
- `test_fluid_capture_1817` (registered on both arms): FAIL, row V1 (`the capture records every
  variable the commit code reads -> {netlist_unworked(brief) tclpropeval2_err}`). Made by
  `e27ea9ab6` (issue 1989: the two variables are read in src/token.c), not by the save family
  and not by this join. Named, not repaired. Red on a display too.
- `test_load_window_routing` (not registered): FAIL, rows LR1b, LR5b, LR5e, LR6: they need a
  window; ALL PASS on a display.
- `test_context_menu_descend_refusal_0249` (not registered), `test_hover_highlight` (display
  arm only): no result line without a display.
- self-skipped: `test_close_other_window_1720` and 40 more, each with its `SKIP (no X ...)`.

On a display
- `test_ase_way_home_three_doors_1983` (registered on the display arm): FAIL, rows R1, R2, R2b,
  R3, R4, R5 (Re-run Point from inside a block does not run). The same six rows with the
  src/xschem.tcl and src/save_as_form.tcl of `c65df4562` put back (`w1983_gui_headtcl_intree.log`),
  and after one rerun: not made by this join. It is where issues 1983 and 1985 meet, the
  other join agent's field (its run of this suite was under way in `/home/analog/gbs15/R8/J1`).
  Named, not repaired.
- `test_fluid_capture_1817`: row V1, as above.
- `test_calc_selector_names` (registered without a display only): row PK11, which asks that
  `winfo` is absent.
- `test_rotate_stretch_short_0104` (not registered): 1 FAIL, `rot180-ip (-30,70): no NEW
  dangling endpoints` (wiring; nothing of the save family).
- `test_descend_symbol` (not registered): an older alert stood on the display (`Unable to open
  file: .../descend_parent.sym`, `alert.png`), which the suite does not stand in for; ended by
  me after three minutes. ALL PASS without a display.
- `test_shape_draw_gate` (registered without a display only): the real dialog `Enter text`
  stood on the display; ended by me. ALL PASS (421 checks) without a display.
- `test_context_menu_descend_refusal_0249` (not registered): no result line.
- `test_placement_wire_gate`: self-skipped (`needs --nogui`).

One run of `test_ase_way_home_three_doors_1983` with a share directory made of links stalled
and was ended by me (`w1983_gui_headtcl.log`): an artefact of that folder, replaced by the run
in the tree named above.

## Gaps I know of

- The rows J3 and T7b/T7c were green at their first run: they pin a join that held, and were
  not seen red.
- J1c stands in for "a question on screen between the note and the removal" with a trace that
  starts the other xschem when the saves are done; the box of a sheet with no answer noted
  (the sheet above an embedded symbol) was not driven with a second xschem.
- The full disk is issue 1974's stand-in (`/dev/full`), not a scratch file system in a
  namespace.
- `save_file_unwritable` passes a sheet whose name is a symbolic link that leads into a folder
  that is not there or takes no file (it tests the link's own folder); `beside_open()` then
  refuses at the save. The Quit stops there with the save's alert and nothing is removed. Not
  changed (issue 1960's proc; a link that leads nowhere above the sheet on screen).
- The sweep left the labels in the lines of issues 1982 and 1989 (src/actions.c,
  `descend_no_sch_file()`: three comments; src/xschem.tcl: the procs of the way down and of
  the netlist's comment): not lines of the three items of this join. `sweep_list.py` in the
  probe folder lists them.
- The suites' own comments still carry pass labels (the sweep was for src/).

## Findings

### F1 (MEDIUM, older in kind; issue 1980's Limit at another door): from one level down, `No` for the bench removes a file another xschem wrote

This window edits the bench and goes down; another xschem makes its first edit on the bench
(its sheet goes into the bench's autosave file); Quit (or Ctrl-w), `No`, `No`. The way up
(`go_back()`, `load_backup_mine()`) reads the other session's file as this window's and notes
it as taken over; the `No` for the bench then removes it. Measured on every run by the `note:`
line J1 of `test_quit_asks_first_1978` (`kept=0`). The other xschem loses nothing while it
lives (its next edit writes the file again); after a crash before that edit its edits are
gone. The cure needs a note per level, taken where the way down writes the file, and a
decision on what the way up shows when the file is no longer that: the card issue 1980 names.
Not built.

### F2 (LOW): after a Quit that a failed save stopped, the autosave file of a sheet answered `No` is offered back

J3a's state: the block was answered `No`, the bench's save failed, the Quit stopped on the
bench; the block's autosave file is kept (issue 1978, Limits). A second Quit knows nothing of
it: it stays, and the next open of the block offers `Recover unsaved changes?` for edits the
user answered `No` to. Nothing is lost. Not built (it needs the first Quit's list kept, and a
rule for what an edit in between does to it).

### F3 (LOW, older): File > Save removes the cell's autosave file whoever wrote it

`remove_backup()` after a good save is by the path alone: with another xschem on the same cell,
a save here removes that session's file. Older than the round, read in the code only, not
driven.

## What the driver must decide

1. F1: card the levels above (a note per level), as issue 1980's Limits already say; or build
   it now.
2. F2: leave (nothing lost), or a card.
3. The labels left in the lines of issues 1982 and 1989 (Gaps): sweep them with the item's own
   join, or leave.
