# R5-B2 — issue 1937: a netlist asked from ASE-L inside a block with unsaved edits is refused

Builder B, fifth round, 6 to 7 December 2026 (started 23:27, this receipt 00:25). Copy
`/home/analog/g5b` at `69c1848f5`, nothing committed. Probes, logs:
`/home/analog/gbs15/R5/B/` (`runs/` holds every log named below).

**Verdict: done.**

**Read the section "Second pass" at the end first**: it repairs the second reader's
findings (`/home/analog/gbs15/driver/verify5_B.md`) and holds the last state; the part
between here and there is the first pass as it was handed back.

## What the user saw, and why

A block made editable, a capacitor deleted in it, not saved; Simulation > Netlist >
`Recreate` or `Netlist and Run` from inside it: the netlist and the simulation still held
the capacitor and nothing said so (`/home/analog/gbs15/driver/block_edit_measured.md`).
`ase::netlist` made its trip up to the design (`ase::with_design_current`), which carries
the block's edit and comes back, and the netlister reads every sheet below the design from
its saved file.

## What changed

- New `ase::block_edits_refusal {dpath}` (src/ase.tcl): reads only; answers the sentence
  or nothing. The sheet shown: `xschem get modified`. A sheet between it and the design:
  `xschem get unsaved_levels`. Four sentences (issue file, as printed): the sheet shown;
  the sheet shown made read-only after the edit (names Edit > Make Editable first); a
  sheet in between; a sheet in between with the autosave off (names the setting first).
- `ase::netlist` (src/ase.tcl): asks it inside its round-trip arm, before the trip, and
  raises the sentence.
- `ase::ui::var_find_netlist` (src/ase_window.tcl): asks it before its own trip.
- `ase::ui::optexport` (src/ase_window.tcl): asks it before the folder dialog and says the
  refusal through `ase::ui::door_refused`; `ase::ui::door_done` after an export that
  worked.
- `ase::with_design_current` is NOT changed: the trip still carries a block's edit for
  the one caller that writes no netlist (the highlight door), and rows of issue 1935
  that drive the trip directly stay as they were.
- src/startup_quiz_bank.tcl: `ase-netlist-refused-in-edited-block` (a myth, answer false).
  tests/run_regression.tcl: the suite in `hcases` and `dcases`.

Procs changed: `ase::netlist`, `ase::ui::var_find_netlist`, `ase::ui::optexport`; new:
`ase::block_edits_refusal`.

## The doors (user's form, from inside the edited block; `runs/u2_shown.log`)

Start line, Launch ASE-L, Load State `ngspice_state1`, Ctrl-x into `x1`, Edit > Make
Editable, `c2` deleted with the Delete key, in a copy of the workarea (`startw.sh`,
`U2.tcl`). For every refused door the log reads: no dialog, the netlist files as before,
the autosave files as before (names, sizes, md5, times), the window as before (sheet,
level, title with `*`, zoom, selection).

| door | driven how | what it says |
|---|---|---|
| Netlist > `Recreate` | its menu entry | Command window; `Status: Error` on red; the sentence over the status bar, wrapped, in view (2 lines; 3 for a sheet in between; 5 with the autosave off) |
| `Netlist and Run` | its menu entry | Command window; `Status: Error` on red (no line over the bar: this door never had one) |
| the run key on the design | Ctrl-Alt-Shift-R in the design window | as `Netlist and Run` |
| `Run Campaign` | `ase::ui::camp_run` answered `status nowindow` (the campaign window was not open); the netlist both campaign doors ask, `ase::ui::camp_netlist_text`, raises the sentence | by code: Command window and `Status: Error` |
| `Re-run Point` | `ase::ui::campres_rerun` stopped at "select a point in the table first"; same netlist | by code: `ase::ui::door_refused` (as `Recreate`) |
| Tools > `Export for Optimizer…` | its menu entry | as `Recreate`; NO folder dialog came up |
| Find in design | `ase::ui::var_find_netlist` | `{err <the sentence>}`, which Find prints after "the netlist could not be asked:" |
| `Run` | not driven | not a netlist door: `ase::run_existing` runs the netlist that is there |
| Highlight Non-Converged Nodes | its door answered "no run log" | not refused by design (no netlist); the trip is row K3 |
| OP Analyzer | read | it does not netlist the bench (no `xschem netlist` in src/opa.tcl, src/opa_window.tcl) |

**Each cure followed in the user's form:** File > Save, Recreate again: netlist without
`c2`, `Status: Ready`, the line taken down (`u2_shown.log` C2 to C4). Sheet in between:
Ctrl-e brings it back with its edit and `*`, Save, Recreate (`u2_between.log`). With the
autosave off: `set autosave_backup 1`, then the same (`u2_between_aboff.log`). Read-only
block: Edit > Make Editable, Save, Recreate (`u2_ro.log`). Edits on bench and block, on
1366x768: refused for the block; after Save the netlist is without `c2` and without `V4`
and has its cards; back up the bench is without `V4`, with `*` (`u2_bench_1366.log`).

**An unsaved edit on the bench itself is not refused** (row K1, at the top and from inside
a clean block).

**A block with unsaved edits NOT on the way** (another tab; `n1_othertab.log`): not
refused, nothing said; the netlist holds the saved block (`c2` in it), at the top and from
inside the block's instance on the design's tab; the other tab keeps its edit, `*` and
autosave file (same bytes and time). Outside this item (issue 1937, Open 3).

## Rows, and how each was seen red

`tests/headless/test_ase_netlist_refused_in_edited_block_1937.tcl`: 21 checks without a
display (the title leg prints `skip:`), 22 with one. Red on the unrepaired Tcl
(`XSCHEM_SHAREDIR=base_share`, `runs/s1937_base_nogui_3.out`: 13 FAILED, 7 passed; display
arm of the first cut `runs/s1937_base.out`: 12 FAILED, 8 passed): F1, N0, S1 (both rows),
S1u (Undo after the trip brought nothing back), S2, S3, S4, S5, S6, S6c, D1, D2. Guards:
F0, F2, K1, K2, K3, E1, the title leg. Without a display `ase::netlist` takes its script arm
(it loads the design), so the suite spells the window's arm there and row N0 holds the
spelling against the proc's text; with a display the rows call `ase::netlist`.

## What I ran (verdict lines)

Both arms: test_ase_netlist_refused_in_edited_block_1937 ALL PASS (21 / 22). The family
and the fences are listed in `R5-B1-fix.md`. Checks without / with a display:
test_ase_netlist_in_block_unsaved_1935 28 / 32, test_ase_recreate_own_window_1933 2 / 10,
test_ase_core 696 / 696; without one: test_ase_run_campaign_checks_1932 5,
test_startup_quiz 344, test_issue_stamp 102, test_home_isolation 123; with one:
test_ase_netlist_display 6. After the LAST change to src/ase.tcl (the read-only sentence,
inside `ase::block_edits_refusal` alone) I ran again: this suite on both arms,
test_ase_core, test_startup_quiz, test_issue_stamp, test_home_isolation (`--nogui`); the
others ran before it.

## What changed that nobody asked for (against `69c1848f5`)

1. Find in design from inside an edited block, when no instance names the variable and it
   has to ask the netlist, now says the netlist could not be asked, with the sentence.
   Before, it searched a netlist that did not hold the block's edit.
2. Export for Optimizer says its refusal in the session window too and takes that line
   down after an export that worked.
3. From inside an edited block the block's Undo is no longer emptied by a netlist (the
   trip is not made): row S1u.

## Decisions that are the user's

- `Run` is not refused (it writes no netlist). Alternative: a line in the Command window
  that the sheet holds edits the netlist does not (Open 1).
- The highlight door is not refused. Alternative: refuse it like a netlist (Open 2).
- Find in design is refused. Alternative: let it search the saved block and say so.
- A block edited in another tab is not looked at (Open 3).
- With several edited sheets in between only the nearest is named.

## Neighbouring states tried

One level down and two (a sheet in between); the autosave off; the block read-only after
the edit; edits on the bench and in the block; another tab; 1920x1080 and 1366x768; the
bench edit alone from inside a clean block. Not tried: two windows on one cell; a run
under way (the busy refusal of `Netlist and Run` comes first); the campaign window open; a
symbol sheet with unsaved edits; a state loaded from an older file (nothing stored is
read differently).

## New defects beside the item (not cured)

- File > Save on a sheet that is read-only with unsaved edits raises `xschem save:
  schematic is read-only (use 'saveas' to write a copy)` as a Tcl error of the menu entry
  (`/home/analog/gbs15/R5/B/RO.tcl`; the first `u2_ro` run stopped on it).
- The trip from a block edited and then made read-only drops the block's flag: on
  `69c1848f5` row S6 read `modified 0` after a netlist. Netlists no longer make that trip;
  the highlight door still can.

## Files (`git status --short`)

` M src/ase.tcl`, ` M src/ase_window.tcl`, ` M src/startup_quiz_bank.tcl`,
` M tests/run_regression.tcl`,
`?? tests/headless/test_ase_netlist_refused_in_edited_block_1937.tcl`,
`?? doc/claude/issues/1937-a-netlist-from-ase-l-inside-a-block-with-unsaved-edits-is-refused-and-names-the-sheet-to-save.md`
(and B1's). The probes saved sheets only in a copy of the workarea under the probe
folder (`startw.sh` makes it afresh per run); I removed it at the end.

## Left

The campaign window's two doors were read by code and through their netlist call, not
clicked. The full regression is the driver's.

# Second pass (7 December 2026, 01:03 to 02:00): the second reader's M1, M2, L2, L3

The reader's report: `/home/analog/gbs15/driver/verify5_B.md`. Probes and logs of this
pass: `/home/analog/gbs15/R5/B/v2/` (a copy of the reader's harness pointed at my folder)
and `/home/analog/gbs15/R5/B/runs/`.

## M1: reproduced, then repaired

Reproduced on the first pass's code (`v2/runs/V_red_1366.log` V2: after the `N&>` button
`Status: Error`, "line over the status bar: {}", the Command window under the other
windows; `v2/runs/C_red.log` C4: the Campaign form's note unchanged).

Changed, by the means Recreate uses at `69c1848f5` (`ase::ui::door_refused`: the Command
window, `Status: Error`, the sentence over the status bar), no new channel:

- `ase::ui::do_run` (src/ase_window.tcl): 3 lines of code after `route_design`: asks
  `ase::block_edits_refusal` and, on a sentence, `ase::ui::door_refused $key $why ; return`.
  It is the door of the menu entry, the `N&>` button and the key on the design.
- `ase::ui::camp_run` (src/ase_window.tcl): 7 lines of code after `route_design`, before
  the form's state is committed: the same question; on a sentence `door_refused`, the
  sentence into the form's own note (`$w.note`, the wrapped row the form already keeps for
  what stops a Run), and the door's answer `status nonetlist`. The later arm (a netlist
  that fails for another reason) is as it was.

For the driver's join with items C and F: these are the only lines of mine in those two
procs; `ase::ui::run_raised`, `ase::ui::set_status`, `ase::ui::status_why`,
`ase::ui::door_refused`, `ase::ui::camp_sync` and `ase::ui::camp_note` are untouched.

## M2: not repaired (the user's)

`Run` inside an edited block: issue 1937, Open 1 now says exactly what the reader saw
(`Status: Ready`, the deck holds the deleted device, no word).

## L2: one wording, and a symbol's own words

`ase::block_edits_refusal`: every arm now says "A netlist of the design reads everything
below the design from its saved file" (true of a block's sheet and of a symbol) and ends
"press this again". A `.sym` shown is called "this symbol". The five sentences are in the
issue file as the suite printed them (`note:` lines of its log).

## L3: the rows call the product's proc on both arms

Without a display the suite now calls `ase::netlist` too: the word `has_x` stands for the
length of the call, and is taken away around the netlister's own body
(`ase::netlist_in_place`), which cannot run under it. Row N0 (the door's text) is gone.

## Rows, and how each was seen red

In `tests/headless/test_ase_netlist_refused_in_edited_block_1937.tcl`: Y1 (a symbol), W1
(one wording), and with a display M1 (`ase::ui::do_run` from inside the edited block: the
sentence over the session window's status bar, on screen) and M2 (`ase::ui::camp_run` with
the Campaign form open: the sentence in the form's note and over the status bar, the
form's button still on screen). M1 and M2 read the screen they run on; the suite was run
at 1920x1080 and with `AUDIT_SCREEN=1366x768x24`. Red on the first pass's Tcl as the share
directory (`runs/s1937_p1_nogui.out`: 2 FAILED, 20 passed: Y1, W1; `runs/s1937_p1.out`: 4
FAILED, 21 passed: Y1, W1, M1, M2).

## The reader's M1 steps driven again in the user's form (both screen sizes)

`v2/runs/V_p2_1366.log`, `v2/runs/V_p2.log` (the reader's `V.tcl`: the user's own window
layout, nothing moved by the probe, the `N&>` button clicked inside the edited block):
`Status: Error`, and the sentence over the status bar, mapped, at y 507..573 of the
screen on 1366x768 and on 1920x1080, wraplength 1033 in a window of 1047 (three lines).

`v2/runs/C_p2.log`, `v2/runs/C_p2_1366.log` (the reader's `C.tcl`, `Run Campaign` clicked
in the Campaign form inside the edited block): the form's note reads the sentence, the
session window has `Status: Error` and the same sentence over its status bar; no file new
or changed, the session's state, the autosave files and the window as before. Picture at
1366x768: `v2/runs/C_p2_1366.log.c4.png` (the note in four lines above the form's buttons,
`Run Campaign`, `Stop`, `Results…`, `OK` and `Cancel` all in view; the form is 943x444).
`Re-run Point` was not clicked in these runs (no results row: the campaign was not run
first; the reader's C5 on the first pass showed its line, and that door is unchanged).

The sentence as printed there: "ase: 'bandgap.sch' has unsaved edits. A netlist of the
design reads everything below the design from its saved file, so the netlist and the
simulation would be without these edits. Save this sheet first (File > Save), then press
this again. Nothing was changed."

## Procs changed in the second pass (this item)

`ase::block_edits_refusal` (wording, the symbol), `ase::ui::do_run`, `ase::ui::camp_run`.
None new. With the first pass: `ase::netlist`, `ase::ui::var_find_netlist`,
`ase::ui::optexport`, `ase::block_edits_refusal` (new in the first pass).

## What changed that nobody asked for (second pass)

- `Run Campaign` asks about the block before the form's state is committed to the
  session (the first pass, and the fourth round's refusals, came after that commit).
- The first pass's sentences changed in two places ("reads everything below the design",
  "press this again").

## What I ran after the last change (second pass)

The list with every count is in `R5-B1-fix.md` (second pass), all ALL PASS on both arms.
This item's suite: `test_ase_netlist_refused_in_edited_block_1937` 22 checks without a
display (two `skip:` lines: the title leg, and rows M1 and M2), 25 with one, at 1920x1080
and with `AUDIT_SCREEN=1366x768x24` (`runs/s1937_disp1366_p2b.out`). The doors' own
suites: test_ase_recreate_own_window_1933 2 / 10, test_ase_run_campaign_checks_1932
5 / 25, test_ase_netlist_display 6 (display). Red runs kept: `runs/s1937_p1_nogui.out`,
`runs/s1937_p1.out` (the first pass's Tcl), `runs/s1937_base_nogui_p2.out`,
`runs/s1937_base_p2.out` (`69c1848f5`: 14 and 16 FAILED).

On the arm without a display the door's fake `has_x` made every draw of a trip write a
line on stderr (`invalid command name "winfo"`); a `winfo` that answers 0 stands in for
the length of the call, and the suite's output has none of those lines now.

## Decisions that are the user's (second pass)

- A symbol with unsaved edits is refused like a block, in its own words (issue 1937,
  Open 4).
- `Run` stays as it is (Open 1, with what the reader saw).

## Left (second pass)

`Re-run Point` was not clicked again (unchanged door). The symbol row flags the symbol by
command. The first part of this receipt describes the first pass (its door table says
"no line over the bar" for Netlist and Run and reads the campaign doors by code); where
it differs from this section, this section holds.

# Third pass (7 December 2026, 01:56 to 02:16)

Nothing of this item's own code changed in the third pass (`ase::block_edits_refusal`,
`ase::netlist`, `ase::ui::do_run`, `ase::ui::camp_run`, `ase::ui::var_find_netlist`,
`ase::ui::optexport` are as the second pass left them). Two things of issue 1938's third
pass stand beside it (details in `R5-B1-fix.md`, third pass):

- The trip's own refusal in `ase::with_design_current` (the reader's L2) no longer speaks
  of netlisting and says "press this again": only Results > Highlight Non-Converged Nodes
  reaches it from an edited sheet.
- The line over the status bar is shared: a netlist written without its cards now leaves
  its reason there (`ase::ui::nocards_show`, called by `ase::ui::set_status`). A refusal of
  this item is said after `set_status` (`ase::ui::door_refused`), so it replaces that line,
  and the line comes back at the next change of the status while the reason stands.

This item's suite after the third pass: 22 checks without a display, 25 with one, at
1920x1080 and at 1366x768 (verdict lines in `runs/fam2.nogui.verdicts`,
`runs/fam2.disp.verdicts`, the lines after the second `FAM2-DONE`).

# Fourth pass (7 December 2026, 02:21 to 02:35)

Nothing of this item's own code changed. `ase::ui::door_done`, which Recreate, Export for
Optimizer, `Re-run Point`, Netlist > Display and the highlight door call when they work,
got one condition for issue 1938's notice (`R5-B1-fix.md`, fourth pass): a refusal of
this item standing over the status bar is lifted by it exactly as before.
