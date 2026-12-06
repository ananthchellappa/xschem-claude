# U1 — a netlist from ASE-L from inside a block, with an unsaved edit on the sheet above (issue 1935)

Fix agent, 2026-12-06, 14:55 to the hand-back. Copy `/home/analog/g4u` (clone at
`2100f4ecc`), nothing committed. Probes, logs and the unrepaired Tcl:
`/home/analog/gbs15/R4/U/` (`base_src/`, `base_share/`, `U1.tcl`, `u1.sh`, `r1_*.log`,
`r1f_*.log`, `runs/`). Issue file: `doc/claude/issues/1935-*.md`. Item 2 of the same agent
is in `U2-fix.md`; the two share one addition to the engine and the family runs at the end
of this receipt.

## What the user saw, and why

The card's steps, reproduced first on the unrepaired Tcl in the user's form
(`r1_base_recreate.log`: the start line `./sky130A/run.sh`, a copy of `~/.xschem` as HOME, a
private Xvfb with openbox, menus invoked by label, keys and clicks generated): Delete of
`V4` at the top of `tb_bandgap`, no save, Ctrl-x into `x1`, Simulation > Netlist >
`Recreate`, Ctrl-e. The netlist's top section held `V4`; back at the top `V4` was on the
sheet, read-only, not flagged; `u` answered "View is Read Only".

Cause, by proc: `ase::with_design_current` parked `autosave_backup` at 0 whenever the sheet
it left was clean, so `go_back()` read the sheet above from its saved file
(`load_backup_as()` declines with the autosave off). And `ase::hier_ascend_to` climbed with
`xschem go_back 2`, the quiet way up, which keeps the read-only mode of the block: a sheet
read from its autosave file into a read-only window is not flagged (`set_modify()`), and
the descend that ends the trip then recorded neither its edits (`level_backup_is_mine()`)
nor its mode.

## What changed

- `src/scheduler.c`: ONE read-only answer, `xschem get unsaved_levels`: the levels of this
  window, the one shown included, whose unsaved edits are in an autosave file this session
  wrote and that is still there (`sch_backup_mine[]` for a level above,
  `level_backup_is_mine()` for the level shown; `autosave_backup` is not consulted). A
  `get` answer beside `xschem get hierarchy_modified`, because it reads state and takes no
  argument. It names the level shown too because item 2 asks exactly that question about
  it; one answer serves both. No other C. Its line is in
  `doc/xschem_man/developer_info.html`. Rebuilt with `nice -n 15 make -C src`, no warning.
- `src/ase.tcl`:
  - `ase::unsaved_on_the_way` (new): the first level the trip passes through or stops at
    that the engine names, or nothing.
  - `ase::with_design_current`: with such a level the autosave is NOT parked; with such a
    level and the autosave off the trip refuses before anything moves.
  - `ase::hier_ascend_to`: `xschem go_back 0`. It also notes, for the levels it passes
    through, the sheet, its mode and its flag as each lands.
  - `ase::hier_redescend`: a level the climb passed through that held unsaved edits gets
    them read back from its autosave file (`xschem load_backup <sheet> 0`) as soon as the
    window stands on it again, in its mode, before the next descend. Found by my own row L2:
    without it an edit on a sheet BETWEEN the design and the sheet shown left the window
    (it did on the unrepaired code too).
  - `ase::with_design_current` reads the OP annotation switch before it moves and gives
    it back when it is home (see "New defects met").
  - the older refusal of the trip (issue 0626) names the setting instead of a menu entry
    that does not exist (see "Decisions").
- `src/op_annot.tcl`: the same correction in `op_annot::_assert_saveable`'s sentence.
- `tests/headless/test_ase_core.tcl` row RT6 reads the corrected sentence.
- New suite, registered in `hcases` and `dcases`; quiz question
  `ase-netlist-in-block-sees-unsaved-bench`; `doc/claude/specs/ase_l.md` (the trip);
  issue 1926 (Open, Limits, stamp `open=0`).

## The user's form, after the change

`r1_new_recreate.log`, `r1_new_run.log`, `r1_new_noedit.log`, `r1_new_editblock.log`,
`r1_new_ro.log`, `r1f_new_recreate.log` (the last state of the code, with the Command
window read), `r1f_new_recreate_aboff.log`, `r1f_new_run_aboff.log`:

| the user's steps | read after the user's next action |
|---|---|
| Delete `V4`, Ctrl-x, `Recreate`, Ctrl-e | netlist without `V4` (one line less in the top section); at the top `V4` off the sheet, `tb_bandgap.sch*`, editable; next Delete (`V5`) works, the autosave file then holds neither |
| the same with `Netlist and Run` | the simulation ran that netlist (`Status: Ready`); the same at the top |
| no edit, Ctrl-x, `Recreate`, Ctrl-e | the bench is editable under `tb_bandgap.sch`, no autosave file |
| Delete `V4`; the block made editable, one Delete there; `Recreate`; Ctrl-e (No to the block's question) | netlist without `V4`; the block's edit kept until the No; at the top `V4` off, `*` |
| Delete `V4`, Edit > Make Read Only, Ctrl-x, `Recreate`, Ctrl-e | `tb_bandgap.sch* (read-only)`, `V4` off the sheet, Delete answers "View is Read Only" |
| Delete `V4`, Ctrl-x, a second tab opened on `bandgap_opamp` (the design's tab not shown), `Recreate`, the design's tab clicked, Ctrl-e (`r1f_new_recreate_tab2.log`) | ASE-L's older answer "design ... is not open in this window; open it via Session > Design Window first", no netlist, nothing moved; on the design's tab `V4` off, `*`, the autosave file unchanged |
| the same with `Netlist and Run` (`r1f_new_run_tab2.log`) | ASE-L brings the design's tab forward, as before; netlist without `V4`, `Status: Ready`; Ctrl-e: `V4` off, `*`, the autosave file unchanged |
| Delete `V4`, Ctrl-x, `set autosave_backup 0`, `Recreate` / `Netlist and Run` | refused, no netlist written, the sentence in the Command window (`Status: Error` after Netlist and Run); nothing moved; with the autosave on again Ctrl-e gives `V4` off, `*` |

The autosave file: the same md5 after the Delete, after the netlist and after the way back
in every run.

**Undo, measured.** The acceptance asked that `u` bring `V4` back at the top. It cannot,
and not because of the trip: the user's own descend clears the undo history of the sheet
it leaves. `r1_base_none.log`: Delete `V4`, Ctrl-x, Ctrl-e, `u`, with ASE-L not launched:
`V4` stays off (25 instances before and after `u`). So what the trip can hold is "Undo and
Redo do what they do after the same way down and back with no netlist": rows T3 and O2.
Finding 4 of the reader (Undo in an edited block is empty after a netlist asked from inside
it) is still there, measured the same before and after (`r1_base_editblock.log`,
`r1_new_editblock.log`, step E3b). The line that clears it is the descend that ends the
trip, and now the climb as well: not the line of this cure, so it is in the issue's Limits.

## The family

Every caller reaches the change through `ase::with_design_current`:

| caller | how a user reaches it | probed |
|---|---|---|
| `ase::netlist`, from `ase::ui::do_netlist_recreate` | Simulation > Netlist > `Recreate` | user's form |
| `ase::netlist`, from `ase::run` (`ase::ui::do_run`) | `Netlist and Run` | user's form |
| `ase::netlist`, from `ase::ui::camp_netlist_text` | the campaign's netlist | not driven; same call |
| `ase::netlist`, from `ase::optexport_compose` | the options export | not driven; same call |
| `ase::ui::var_find_netlist` | Find in design | row M1 calls this proc itself; the other rows drive the trip with its netlist command |
| `ase::ui::conv_highlight_door` | Results > `Highlight Non-Converged Nodes` | not driven; same call |

`ase::op_cards_capture` and `ase::facts_capture` run inside `ase::netlist_in_place`, at the
design's level, after the netlist; they do not use the trip.

Other parks of `autosave_backup` in `src/*.tcl`:

- `op_annot::_park_backup` (the walk behind the OP saving): parks only when the sheet the
  walk starts from is not flagged. The walk goes BELOW that sheet and never loads a sheet
  above it, and the blocks below hold no unsaved edits (a way up from an edited block asks
  first). It could throw an edit out only when the sheet held one without its flag, which
  is what a walk left behind before item 2; item 2 keeps the flag. Probe: band C of
  `test_walk_keeps_unsaved_edit_1936` (no edit: as before) and band I (a walk started in an
  edited block: the sheet above untouched).
- `wviewer::with_edit` (`src/wave_viewer.tcl`): around a change of the viewer's own
  untitled sheet, so that no `untitled~.sch` is written for it. It makes no way up or down
  and runs no `update`. Read, not run.

## Rows, and how each was seen red

`tests/headless/test_ase_netlist_in_block_unsaved_1935.tcl`. Red was seen by running the
suite with the unrepaired Tcl as the share directory (`XSCHEM_SHAREDIR=…/base_share`, the
four product files of `2100f4ecc`) and the new binary: `runs/d_base2_1935_nogui.out`,
`RESULT: 17 FAILED (7 passed)` (`runs/d_base_1935_nogui.out` is the same run before rows
A1 and M1 were added).

- Red there: N1, T1, T2, T3, T4, T5 (its band aborted on a read-only sheet), M1 (the
  netlist Find in design reads held the deleted device), L1, L2, C1, C2, R2, O1, O2, X1,
  and G1 by its leg on the mode.
- Green there (guards): F0, F1, N2, B1, R1, E1. F2 reads the engine's new answer and is
  green with the new binary whatever the Tcl.
- A1 was added after that run. Its legs on the switch are green on the unrepaired Tcl (the
  trip never read the autosave file there; `runs/P4_base.out`, line `trip-edit`) and were
  red on my first cut: `runs/P4_new.out`, line `trip-edit` (the switch reads 0 in the
  block after the trip); `runs/P4_new2.out` is the repair. On the unrepaired Tcl the row
  is red by its leg on the netlist.
- The display arm on the unrepaired Tcl: `runs/d_base_1935_disp.out`, `RESULT: 20 FAILED
  (7 passed)`: the rows above, the two title legs, A1, and W1 and W2.

## What changed that nobody asked for

Measured or read against the unrepaired code; each is also under "Decisions" where a
designer would notice it.

1. Every trip, with or without an unsaved edit, now climbs the ordinary way: the title bar
   passes through the titles of the sheets above, a `load_file_postprocess` hook runs once
   more per level, the sheets above are tidied as on any load, the action log line of the
   climb reads `xschem go_back 0` where it read `xschem go_back 2`. (The user's choice.)
2. The netlist of a bench with unsaved edits has no device OP save cards
   (`ase::op_cards_capture` refuses to walk such a sheet, issue 0632), and the Command
   window says so (`r1f_new_recreate.log`, step E3). Before, the saved bench was netlisted
   and it had its cards. This is what a netlist at the top of an edited bench has always
   done.
3. A new refusal: an unsaved edit above and the autosave off.
4. Two older sentences changed (below).
5. The ERC highlights the netlister leaves are those of the netlist it wrote: with `V4`
   deleted the net `START` is among them.

## Decisions that are the user's

1. **The refusal with the autosave off.** Chosen: refuse and name both cures. The other
   way: go on as before (the saved sheet is netlisted and the edit leaves the window).
2. **The two older sentences.** `ase::with_design_current` (row 3 of its table) and
   `op_annot::_assert_saveable` told the user to "turn Options > Autosave backup on". No
   such menu entry exists (`/usr/bin/grep -n -i autosave src/xschem.tcl`: only the default
   and comments). Chosen: both now say "switch the autosave on (type: set autosave_backup 1
   in the Command window)", and RT6 reads that. The other way: add the menu entry.
3. **The device OP save cards on an edited bench** (point 2 above). Left as it is, as the
   brief says. With item 2 the walk keeps unsaved edits, so the refusal could go.
4. **Undo** (two questions, in the issue's Open 2 and 3).

## New defects met, not cured

- **The user's own way back up to a sheet with unsaved edits switches the OP annotation
  off.** Older, in the engine: `load_backup_as()` loads the autosave file under its own
  name before it restores the sheet's, and `annot_show_check_root()`, which runs after
  every load, takes the root's name for another design and clears the switch. To see it
  (`/home/analog/gbs15/R4/U/P4.tcl`, `runs/P4_new2.out`, line `plain-edit`; no ASE-L in
  it): `xschem set annot_show 1` at the top, Delete a device, descend, go back up:
  `xschem get annot_show` reads 0. On the fixture, not in the user's form.
  My first cut of the trip met it (the trip now reads the edited sheet from its autosave
  file): after a netlist asked from inside the block the switch was off. The trip now
  reads the switch before it moves and gives it back when it is home (row A1). The
  engine's own road is not changed.
- **The action log holds the trip's own moves** (`xschem go_back 0`, `xschem descend -inst
  x1` in the Command window after a `Recreate` from inside a block:
  `r1f_new_recreate.log`, step E3). Older: the trip pushes no log hold; the climb's line
  read `xschem go_back 2` before.

## What I ran

One at a time, `nice -n 15 ionice -c 3`, `PDK` unset, `AUDIT_DISPLAY=private`, through
`tests/headless/run_suites.sh` (`/home/analog/gbs15/R4/U/suite.sh`, verdict lines in
`runs/verdicts.txt`; the table is at the end of `U2-fix.md`, for both items).

## Files changed (both items)

See `U2-fix.md`.
