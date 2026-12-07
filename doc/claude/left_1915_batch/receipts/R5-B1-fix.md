# R5-B1 — issue 1938: the device OP save cards of a bench with unsaved edits (measured, then built)

Builder B, fifth round, 6 to 7 December 2026 (started 23:27, this receipt 00:20). Copy
`/home/analog/g5b` at `69c1848f5`, nothing committed. Probes, logs:
`/home/analog/gbs15/R5/B/` (`runs/` holds every log named below).

**Verdict: the measurement passes, the refusal is lifted.**

**Read the section "Second pass" at the end first**: it repairs the second reader's
findings (`/home/analog/gbs15/driver/verify5_B.md`) and holds the last state; the part
between here and there is the first pass as it was handed back.

## What the user saw, and why

On a bench with an unsaved edit, ASE-L's netlist (Recreate, Netlist and Run), at the top or
from inside a block, was written without the device OP save cards, and the Command window
alone said why. `ase::op_cards_capture` refused any sheet with unsaved edits
(`ase::design_is_dirty`), the provisional refusal of issues 0632/0633: in August the walk
behind the cards (`op_annot::save_cards`) rewrote the autosave file of blocks never touched
and, over an old autosave file, left cards out silently.

## The measurement (the card's two questions)

User's form: `./sky130A/run.sh sky130A/xschem_libs/sky130_tests_ase/tb_bandgap/schematic/tb_bandgap.sch`
from the copy, Tools > Launch ASE-L, Session > Load State `ngspice_state1`, a copy of the
user's settings in a throwaway HOME, private Xvfb 1920x1080 with openbox (`start.sh`,
`drive.tcl`, `h.tcl`, `M1.tcl`). Keys generated (Delete, Ctrl-x, Ctrl-e, u, U), Recreate
invoked by its menu label. First with the refusal switched off in the probe
(`ase::design_is_dirty` answering 0: `m1_lift_*.log`), then with the built code
(`m1_new.log`, `m1_new_aboff.log`); the unrepaired code beside it (`m1_base.log`, the
share directory `base_share/` = `git show HEAD:src/...`).

Planted before the edit, for (b): `bandgap~.sch` = the saved sheet without its block `x1`,
`bandgap_opamp~.sch` = the saved sheet without `M4` (files of "another session").

| case | (a) a block's autosave file written or rewritten | (b) cards | the edit |
|---|---|---|---|
| top, autosave on, planted files (`m1_lift_plant`, `m1_new`) | no: both planted files same size, md5 and mtime to the ns | 468 lines, md5 equal to the saved bench's | kept, `*`, u/U walk it, next edit writes both |
| inside the block, same | no | 468, same md5 | kept; back up: `V4` off, `*` |
| two levels down, same | no | 468, same md5 | kept |
| the three again with NO file beside the blocks (`m1_lift_noplant`) | none appears; only `tb_bandgap~.sch`, same bytes | 468, same md5 | kept |
| top, autosave switched off after the edit (`m1_lift_aboff_after`, `m1_new_aboff`) | nothing written at all | none: the walk refuses the sheet before it moves and names File > Save (issue 1936's refusal) | kept |
| top, autosave off before the edit (`m1_lift_aboff_before`) | nothing written | none, same sentence | kept |
| inside the block, autosave off | the trip's refusal 2 of issue 1935, nothing moves | no netlist | kept in the window; the user's own Ctrl-e then loses it (the engine's, listed in issue 1935) |

Neither (a) nor (b) happens. Cause, by name: `go_back()` reads an autosave file only for a
level `level_backup_is_mine()` recorded at descend (issue 1715), and the walk holds the
sheet through `quiet_walk_keep` / `quiet_walk_back` (issue 1936).

## What changed

- `ase::op_cards_capture` (src/ase.tcl): the `ase::design_is_dirty` arm is gone; the walk
  is asked whatever the flag. When the walk raises its own refusal (`quiet_walk_sentence`)
  the sentence is said in this door's words (it ends "Save the sheet (File > Save), then
  netlist again. The netlist was written, without the cards.").
- `quiet_walk_keep`, `quiet_walk_back` (src/xschem.tcl) and the new
  `op_annot::switch_back` (src/op_annot.tcl): the OP annotation switch is read before the
  walk and given back after it. **This was a defect my first cut made**: with the refusal
  lifted, `Netlist and Run` on an edited bench switched the OP annotation off (row S1 red:
  `{1 1}` before, `{0 1}` after). The sibling doors of the same walk (Create device OP
  .save file, traversal, the two PDK `.save` commands) lost the switch before this round
  (row S2 red on `69c1848f5`); cured in the same pass.
- `ase::design_is_dirty`: body untouched, comment says it has no caller in the product.
- tests/headless/test_ase_core.tcl rows C12, C13 (they held the refusal).
- src/startup_quiz_bank.tcl: `ase-op-cards-on-edited-bench`. tests/run_regression.tcl:
  the suite in `hcases` and `dcases`.

Procs changed: `ase::op_cards_capture`, `quiet_walk_keep`, `quiet_walk_back`; new:
`op_annot::switch_back`. (B2's are in its own receipt; both items touch src/ase.tcl.)

## Rows, and how each was seen red

`tests/headless/test_ase_op_cards_on_edited_bench_1938.tcl` (16 checks on both arms).
Red on the unrepaired Tcl (`XSCHEM_SHAREDIR=base_share`, `runs/s1938_base_nogui.out`: 7
FAILED, 8 passed): A1, P1, B1, B2 (no cards), X1 (the older sentence), S1 (no cards), S2
(the switch came back 0). S1's leg on the switch was red on my first cut
(`runs/s1938_nogui_1.out`). Guards: F1, A2, A3, A4, A5 (Undo until nothing changes and
Redo until nothing changes, after two Deletes and the netlist, against the same steps with
no netlist; added after the red run), P2, X1's second row, X2, E1.
`test_ase_core` C12 (4 rows) and the new C13 row: red on the unrepaired Tcl
(`runs/core_base_nogui.out`: 5 FAILED).

## What I ran (verdict lines)

`--nogui` arm: test_ase_op_cards_on_edited_bench_1938 ALL PASS (16), test_ase_core (696),
test_op_annot (486), test_walk_keeps_unsaved_edit_1936 (110),
test_op_save_walk_keeps_mode_1926 (48), test_ase_netlist_in_block_unsaved_1935 (28),
test_netlist_keeps_selection_1923 (146), test_walks_leave_window_1916 (151),
test_op_dump_altshow (71), test_startup_quiz (344), test_issue_stamp (102),
test_home_isolation (123), test_ase_saved_results_1705 (79), test_netlist_holds_window_1924
(17). Display arm: 1938 (16), test_ase_core (696), 1936 (160), 1926 (78), 1935 (32), 1923
(159), 1916 (212), test_annot_declutter_1244 (134), test_annot_show_menu (36),
test_ase_netlist_display (6). `test_ase_ckpt_settle_1776` named in COMMON.md: no file of
that name in this copy. `test_annot_declutter_1244` is display-only (NORESULT without one).

## A fence I met (lesson 8)

My first spelling wrote the switch in `quiet_walk_back` with `xschem set annot_show`: rows
N22 and Y10 of test_op_annot went red (`{3 1}` for `{2 1}`: they count the writers of the
switch in src/xschem.tcl; test_annot_show_menu and test_annot_declutter_1244 count them
too). The write now lives in `op_annot::switch_back` (src/op_annot.tcl), beside the trip's
own give-back in src/ase.tcl, and the counts are as before. **The driver may prefer to
list a give-back in those fences instead**; I did not edit another feature's rows.

## What changed that nobody asked for (against `69c1848f5`)

1. At the top of an edited bench a netlist now WRITES the bench's own autosave file
   (`xschem backup write`, then each way back), with the bytes it held; before, it wrote
   no file. Never a block's.
2. The walk runs on an edited bench (in `m1_lift_plant.log` the walk's last write is a
   quarter of a second after the netlist file); the
   selection (`V5`), the zoom and Undo/Redo are as before (`m1_new.log` M4, M4u, M4U).
3. The Command window's sentence with the autosave off is new wording.
4. Create device OP .save file, traversal and the PDK `.save` commands on an edited sheet
   now keep the OP annotation switch.

## Decisions that are the user's

- With the autosave off an edited bench still gets no cards, said in the Command window
  alone (issue 1938, Open 1). Alternative: say it in the session window's status too.
- Issues 0632, 0633, 0628 still read "provisional"; not edited (Open 2).

## Neighbouring states tried

Inside the block; two levels down; old files beside both blocks; no file beside them;
autosave off before and after the edit; the annotation on; something selected; a block
edited in another tab (`n1_othertab.log`: its autosave file untouched, the netlist and the
cards are of the saved block); edits on the bench and in the block (B2 refuses, then after
Save the netlist has cards: `u2_bench_1366.log` C3). Not tried: two windows on one cell; a
run under way; the four-block bench `tb_charge_pump` for the cards (the walk there is held
by the 1936 suite); an older saved state (no stored value is read differently).

## New defects beside the item (not cured)

- The user's own Ctrl-e up to an edited bench switches the OP annotation off (the
  engine's, issue 1935 Limits): `m1_new.log` M9 reads `annot=0` after `annot=1` in M8.
- With the autosave off BEFORE the edit, the user's own Ctrl-x into a block loses the
  bench's edit without a question (`m1_lift_aboff_before.log` M5 to M9; issue 1935 Limits).

## Files (`git status --short`)

` M src/ase.tcl`, ` M src/op_annot.tcl`, ` M src/xschem.tcl`, ` M src/startup_quiz_bank.tcl`,
` M tests/headless/test_ase_core.tcl`, ` M tests/run_regression.tcl`,
`?? tests/headless/test_ase_op_cards_on_edited_bench_1938.tcl`,
`?? doc/claude/issues/1938-a-bench-with-unsaved-edits-was-simulated-without-device-op-save-cards.md`
(and B2's). No autosave file is left in the copy; `git status --short sky130A` is empty.

## Left

`ase::design_is_dirty` has no caller in the product. The full regression is the driver's.

# Second pass (7 December 2026, 01:03 to 02:00): the second reader's H1 and L1

The reader's report: `/home/analog/gbs15/driver/verify5_B.md`. Probes and logs of this
pass: `/home/analog/gbs15/R5/B/v2/` (a copy of the reader's harness pointed at my folder;
nothing was written in the reader's) and `/home/analog/gbs15/R5/B/runs/`.

## H1: reproduced, then repaired. **C changed.**

Reproduced on the first pass's code before any change, the reader's steps in the user's
form (`v2/runs/H_red.log`): after `Recreate` 468 cards, and the first `u` shows the names
`{E5 V1 V2 V3 V5 x1}` unchanged: `V5` was already back on the sheet.

Cause: `quiet_walk_refusal` asked `xschem backup write` under `catch` and then asked the
engine whether a file of this session exists for the level. `write_backup()` answered
nothing and checked nothing, and the file of the EARLIER edit said yes.

What I chose: **the write reports itself.** `write_backup()` (src/save.c) now returns 1
only when the file was opened, every byte taken (`ferror`), flushed (`fflush`) and closed
(`fclose`) without an error; `xschem backup write` (src/scheduler.c) answers that 1 or 0;
the prototype in src/xschem.h. Nothing else in C: what is written, when, the path
remembered as this session's, `set_modify()`, `descend_schematic()` and `go_back()` are
untouched. `quiet_walk_refusal` (src/xschem.tcl) lets a walk start only on an answer of 1;
`ase::with_design_current` (src/ase.tcl) asks the same answer for the sheet it leaves from
(since issue 1937 only the highlight door makes that trip from an edited block). Not a
test of "is the file writable": a full disk fails at the write or the flush, and that is
what is checked.

**What it cannot see:** (1) the check is made once, before the walk; each way back of the
walk writes the same file again from what it read (the engine's `load_backup_as()` and
`set_modify(1)`), unchecked, so a disk that fills up DURING the walk can still cut the
file; (2) a file system that takes the bytes and loses them later; (3) the user's own
edits: a write that fails there still says nothing (issue 1938, Open 3 and 4).

Built with `nice -n 15 make -C src` (`runs/make2.log`: exit 0; the header moved, so every
file was compiled; the warnings are the older ones about `const`).

## The trip from inside a CLEAN block that reads a stale bench file

Measured again after the repair (the reader's `B2.tcl`, `v2/runs/B2_p2.log`). **The same
check does not serve there, and nothing was changed**: when the netlist is asked from
inside the clean block the bench's later edits are in no window and in no file. They left
at the user's own Ctrl-x, which keeps a sheet only through its autosave file. A cure sits
in the user's own way down (the open question): `set_modify()` remembering that the
buffer is ahead of its file, and `descend_schematic()` / `descend_symbol()` writing and
checking, or asking, before they leave the sheet; about three hours with rows, in
src/actions.c and src/save.c. Steps: `set autosave_backup 0`; Delete a source on the bench;
`set autosave_backup 1`; Ctrl-x into `x1`; Recreate (the netlist holds the source); Ctrl-e
(the source is back on the sheet).

## Rows (the reader's L1), and how each was seen red

In `tests/headless/test_ase_op_cards_on_edited_bench_1938.tcl`, at three doors each:
`Recreate` (`ase::netlist_in_place`), `Netlist and Run` (`ase::run`, with `ase::run_deck`
replaced so that no simulator starts) and the walk of Create device OP .save file
(`op_annot::save_cards`).

- D1-recreate, D1-run, D1-save: the DEVICE SET changed and not saved. A second block `x2`
  placed: the cards are both blocks'. `x1` then deleted: the cards are `x2`'s alone, none
  names `x1`.
- H1-recreate, H1-run, H1-save: the autosave file made read-only between the Delete of
  `V4` and the Delete of `V5`. The walk does not start; `V5` stays off the sheet; Undo
  brings `V5` back and then `V4`; the file has its size and time; the sentence names File >
  Save. H2: the same two Deletes with the file writable (`xschem backup write` answers 1,
  every card).

Red: on the first pass's Tcl as the share directory, with this pass's binary
(`runs/s1938_p1_nogui.out`: 3 FAILED, 20 passed): H1-recreate, H1-run, H1-save, each
reading `V5` on the sheet 1 and 468 cards. On `69c1848f5`'s Tcl
(`runs/s1938_base_nogui_p2.out`: 13 FAILED, 10 passed): the first pass's seven and
D1-recreate, D1-run, H1-recreate, H1-run (by the sentence), H1-save (`V5` back: the fourth
round's walk), H2 (no cards). D1-save is a guard on both.

## The reader's H1 steps driven again in the user's form

`v2/runs/H_p2.log` (the reader's `H.tcl`, `Recreate`): H3 reads no cards, the sentence of
the autosave file that does not hold the edits, the file with its size, md5 and time; H4:
`u` gives `{E5 V1 V2 V3 V5 x1}` (`V5` back by Undo), `u` again `V4` back, `U`, `U` end on
`{E5 V1 V2 V3 x1}`. `v2/runs/H2_p2.log` (`Netlist and Run`): the run ends `Status: Ready`,
the netlist and the deck are without `V5`, the sheet is without `V5`, the next netlist is
without `V5`. Create device OP .save file: the reader's `H3.tcl` stopped at the entry (my
repair raises the refusal's alert, and that probe invokes the menu before it arms its
answer); `v2/H3b.tcl` reads and answers the alert, at 1920x1080 and at 1366x768
(`v2/runs/H3b_p2.log`, `v2/runs/H3b_p2_1366.log`): see the lines below.

## Procs and functions changed in the second pass (this item)

C: `write_backup()` (src/save.c: returns int), the `backup write` arm of `xschem()`
(src/scheduler.c), the prototype in src/xschem.h. Tcl: `quiet_walk_refusal`
(src/xschem.tcl), `ase::with_design_current` (src/ase.tcl: one condition and the answer
kept). None new. With the first pass: `ase::op_cards_capture`, `quiet_walk_keep`,
`quiet_walk_back`, `op_annot::switch_back` (new in the first pass).

## What changed that nobody asked for (second pass)

- `xschem backup write` answers `1` or `0` where it answered nothing. The two other
  callers in src/xschem.tcl (`newwin_capture_unsaved`, the quit question) use it as a
  statement.
- A failed autosave write prints one more line on stderr (`write_backup(): the write of
  <file> failed`), as a file that cannot be opened always has.
- A walk asked from a menu on a sheet whose autosave file cannot be written now shows the
  fourth round's alert (and ASE-L's netlist its Command window sentence) where it used to
  run.

Create device OP .save file with the autosave file read-only between the two Deletes
(`v2/runs/H3b_p2.log`, `v2/runs/H3b_p2_1366.log`): an alert `Alert` with the walk's
sentence ("tb_bandgap.sch has unsaved edits, and the autosave backup is off or its file
does not hold these edits. This command goes down into the blocks and reads the sheet
again on the way back, which would lose the edits. Save the sheet first (File > Save),
then run it again. Nothing was changed."), 746x135 at 201,320, its `OK` button ending at
y 455 and x 947: in view on 1920x1080 and on 1366x768; the same sentence in the Command
window with the entry's label in front; after OK `u` brings `V5` back, `u` again `V4`,
`U`, `U` end on `{E5 V1 V2 V3 x1}`. On the first pass's code and on `69c1848f5` the walk
ran and `V5` was back on the sheet (the reader's `H3_before.log`, `H3_after.log`).

## What I ran after the last change (second pass; verdict lines in `runs/fam2.nogui.verdicts`, `runs/fam2.disp.verdicts`)

One suite at a time, `nice -n 15 ionice -c 3 env -u DISPLAY AUDIT_DISPLAY=private
SUITE_TIMEOUT=900 tests/headless/run_suites.sh [--nogui] <suite>`, all ALL PASS, checks
without / with a display: test_ase_op_cards_on_edited_bench_1938 24 / 24,
test_ase_netlist_refused_in_edited_block_1937 22 / 25, test_ase_netlist_in_block_unsaved_1935
28 / 32, test_walk_keeps_unsaved_edit_1936 110 / 160, test_op_save_walk_keeps_mode_1926
48 / 78, test_netlist_holds_window_1924 17 / 133, test_netlist_keeps_selection_1923
146 / 159, test_walks_leave_window_1916 151 / 212, test_ase_core 696 / 696, test_op_annot
486 / 493, test_backup_file (ALL PASS, it prints no count) on both,
test_drag_abort_backup_1716 73 / 111, test_startup_quiz 344 / 429, test_home_isolation
123 / 123, test_issue_stamp 102 / 102, test_ase_saved_results_1705 79 / 92,
test_ase_run_campaign_checks_1932 5 / 25, test_ase_recreate_own_window_1933 2 / 10;
without a display only: test_op_dump_altshow 71; with one only: test_annot_declutter_1244
134, test_annot_show_menu 36, test_ase_netlist_display 6. No red, no TIMEOUT.
`tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.

Red runs kept: `runs/s1938_p1_nogui_b.out` (the first pass's Tcl: H1-recreate, H1-run,
H1-save, H3: 4 FAILED, 20 passed), `runs/s1938_base_nogui_p2.out` (`69c1848f5`).

## Decisions that are the user's (second pass)

- What a netlist does when the bench's autosave file does not hold the sheet: I kept "the
  netlist is written, the cards are not, the Command window says why" (the first pass's
  promise). The other way: refuse the netlist (issue 1938, Open 1).
- The engine's own silent autosave failure, the clean-block trip that reads a stale file,
  a disk filling during a walk, the annotation tick, Undo after the user's own descend:
  issue 1938, Open 3 to 6. Nothing of them is built.

## Left (second pass)

H1 with a really full disk was not driven (the read-only file is the stand-in; the full
disk is seen by the same return value at the write, the flush or the close). H1 through
`traversal` and through the campaign door was not driven (both pass through
`quiet_walk_refusal`; the campaign's netlist through `ase::netlist_in_place`, row
H1-recreate). The first part of this receipt describes the first pass; where it differs
from this section, this section holds.

# Third pass (7 December 2026, 01:56 to 02:16): the reader's second look

The reader's section "Second look" of `/home/analog/gbs15/driver/verify5_B.md`. Probes and
logs: `/home/analog/gbs15/R5/B/v2/` (`X2.tcl` and `v2.tcl` copied from the reader's folder,
`X2b.tcl` mine) and `/home/analog/gbs15/R5/B/runs/`.

## MEDIUM: a netlist written without cards says so in the session window. Repaired.

Reproduced on the second pass's code (`v2/runs/X2_red.log` C2: the `N&>` button,
`Status: Ready`, "line over the status bar: {}", no cards).

What changed:

- `ase::op_cards_capture` (src/ase.tcl): the sentence of the walk's refusal also says
  what will read blank, and is kept for the design's sheet; the next capture of that sheet
  ends it. New `ase::op_cards_unsaved_why {sheet}` reads it (namespace variable
  `ase::op_cards_whyd`).
- New `ase::ui::nocards_show {key}` (src/ase_window.tcl): shows that sentence with
  `ase::ui::status_why`, the line over the status bar that the session window already has.
- My exact lines in procs other items touch, one each:
  in `ase::ui::set_status`, right after its `ase::ui::status_why $key {}`:
  `  catch {ase::ui::nocards_show $key}   ;# issue 1938: the reason of a netlist without cards stays`
  in `ase::ui::do_netlist_recreate`, right after its `ase::ui::door_done $key`:
  `  catch {ase::ui::nocards_show $key}   ;# issue 1938: written without its cards, said in view`
  Nothing in `ase::ui::do_run`, `ase::ui::camp_run`, `ase::ui::run_raised`,
  `ase::ui::status_why` or `ase::ui::door_refused` in this pass: every run door changes the
  status when the run starts and when it ends, and `set_status` puts the line back each
  time. The status word and its colour are the run's.

The sentence as printed (Command window and the line, `v2/runs/X2b_p3.log`): "ASE: no
device OP save cards were added — tb_bandgap.sch has unsaved edits, and the autosave backup
is off or its file does not hold these edits. Collecting the cards goes down into the
blocks and reads the sheet again on the way back, which would lose the edits. Save the
sheet (File > Save), then netlist again. The netlist was written, without the cards: after
a run from it the OP values of the devices (id, gm, vth and the others) read blank."

**In the user's form, both sizes** (`v2/runs/X2b_p3.log` 1920x1080, `X2b_p3_1366.log`
1366x768; the reader's steps, then every door, then the cure): after the `N&>` button
`Status: Ready` on Green and the line whole, inside its window, on screen and wrapped
(y 961..1047 of 1080; y 487..573 of 768, window bottom 601), the `N&>` button and the
status segment in view; the same line after Netlist > Recreate, after Netlist and Run by
the menu, after the run key on the design, and after the campaign's netlist followed by
the status a run sets. Cure: File > Save (the line stands until the next netlist), then
Recreate: no line, 468 cards; the `N&>` button after it: no line.

**A name I had to change (lesson 8).** I first called the reader `ase::op_cards_why`: that
is an older proc of src/ase.tcl (the word of a refusal kept with a netlist's text), and
mine replaced it for two suite runs (`runs/s1938_*_p3a.out`, `_p3b.out`). Renamed before
the family ran; every run named below is after the rename.

## LOW

- L2: the trip's own refusal in `ase::with_design_current` now reads "This goes up to the
  design and comes back to this sheet, which would lose them. Save this sheet first (File >
  Save), then press this again." (row H3 reads it; a dated note under the sentence quoted
  in issue 1935).
- L1 and the cut file: issue 1938, Limits (the reader's table of `X3.tcl`, `X3b.tcl`) and
  Open 3 (a failed write leaves a cut file and says so only on stderr; with no file or a
  read-only one the bench comes back as the SAVED sheet without its `*`; the netlist of
  that other bench ends `Status: Ready` with no word).

## Rows, and how each was seen red

In `tests/headless/test_ase_op_cards_on_edited_bench_1938.tcl`: N0, N1 (the reason kept
for the sheet: why, what reads blank, the cure; gone at the netlist that has its cards),
N2 (with a display: the line over the session window's status bar, whole and on screen,
while a run is under way and after it has ended well, gone after File > Save and the next
netlist), X1 and H3 (the new words). Red on the second pass's Tcl as the share directory
(`runs/s1938_p2_*.out`). `test_ase_core` C13 reads the new tail.

## What changed that nobody asked for (third pass)

- After a run that ended well with the line up, a later Recreate that works takes the
  line down through `ase::ui::door_done`, which also turns the green of that run to the
  resting `Ready` (the line then comes back if the netlist still has no cards).
- The Command window's sentence grew by its last clause.

## Procs changed in the third pass

Changed: `ase::op_cards_capture`, `ase::with_design_current` (words), `ase::ui::set_status`
(one line), `ase::ui::do_netlist_recreate` (one line). New: `ase::op_cards_unsaved_why`,
`ase::ui::nocards_show`.

# Fourth pass (7 December 2026, 02:21 to 02:35): the reader's third look

The reader's section "Third look" of `/home/analog/gbs15/driver/verify5_B.md`.

## MEDIUM: the notice is no refusal. Repaired.

Reproduced on the third pass's code in the user's form at 1366x768 (the reader's `W.tcl`,
`v2/runs/W_red_1366.log`): W4 `Status: Ready` on the resting colour while "a simulator of
this session still running: 1"; W7 `Status: Error` turned to `Status: Ready`.

Cause: `ase::ui::door_done` took any sentence over the status bar for a refusal's and
reset the status. It is the one caller of `ase::ui::status_why_text`.

My exact lines:

- in `ase::ui::door_done`, its first line, one condition added:
  `  if {[ase::ui::status_why_text $key] eq {} || [ase::ui::nocards_standing $key]} { return 0 }`
- the predicate, new, in src/ase_window.tcl: `ase::ui::nocards_standing {key}` -> 1 when
  the line over the status bar is the notice `ase::ui::nocards_show` put up (not a
  refusal's sentence, not nothing).
- `ase::ui::nocards_show`: remembers what it put up (the array `ase::ui::nocards`), and
  when the reason has ended takes its own line down with `ase::ui::status_why $key {}`,
  touching nothing else (on the third pass the stale line went through `door_done` and
  `set_status idle`, which is what reset the status).

With only the notice standing the doors do what they do with nothing standing. With a
real refusal standing `door_done` lifts it as before (`set_status idle`), and the notice
comes back by the hook in `ase::ui::set_status`.

**In the user's form at 1366x768 after the repair** (`v2/runs/W_p4_1366.log`, the reader's
steps and then the other callers of `door_done`, the notice standing throughout):
Display during the run leaves `Status: Running` on orange (W3, W4); the run ends `Status:
Ready` on Green (W5); Display after a failed run's status leaves `Status: Error` on red
(W7); Export for Optimizer (the folder dialog answered by the probe, 6 files exported),
`Re-run Point` (no campaign results: it stops before its netlist), Highlight
Non-Converged Nodes (it stops before its trip) and Recreate after a good run each leave
`Status: Ready` on Green with the line up (W9 to W12).

## Row, and how it was seen red

N3 in `tests/headless/test_ase_op_cards_on_edited_bench_1938.tcl` (with a display): the
three steps (Display while a run is under way, Display after a run that failed, Recreate
after a run that ended well), word and colour before and after each, without the notice
and with it standing. Red on the third pass's file as the share directory
(`runs/s1938_p3_disp.out`): with the notice `{Status: Running} orange` became `{Status:
Ready} #f2f2f2`, `{Status: Error} red` the same, `{Status: Ready} Green` the same.

## LOW: Open list only (no code)

Issue 1938, Open 7 (the notice outlives the switch "Save device OP parameters": it needs
a call where the switch is committed and the reason dropped in core, more than a few
lines) and Open 8 (Run Campaign clicked with the reason standing: the campaign runs, the
form says nothing about the cards and covers nearly all of the line). The stamp counts 8.

## Procs changed in the fourth pass

Changed: `ase::ui::door_done` (one condition), `ase::ui::nocards_show`. New:
`ase::ui::nocards_standing`. Nothing in src/ase.tcl, nothing in C.

## What I ran after the last change (fourth pass; verdict lines in `runs/fam4.verdicts`)

One at a time through `run_suites.sh`, all ALL PASS: test_ase_op_cards_on_edited_bench_1938
26 checks without a display, 28 with one at 1920x1080 and at 1366x768;
test_ase_netlist_refused_in_edited_block_1937 22 / 25 / 25; test_ase_recreate_own_window_1933
2 / 10; the suites that read the status word, without / with a display: test_ase_interact
10 / 83, test_ase_persist 64 / 172, test_ase_plot 31 / 161, test_ase_plot_outputs 131 / 295;
without a display: test_ase_core 696, test_startup_quiz 344. `tclsh
tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`. The rest of the family
was not run again in this pass (the change is in src/ase_window.tcl alone: one condition
in `ase::ui::door_done`, `ase::ui::nocards_show`, the new predicate).
