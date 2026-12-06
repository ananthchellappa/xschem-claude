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
  - the older refusal of the trip (issue 0626) named a menu entry that does not exist; its
    last wording, and what the trip now does before it refuses, are in "Close pass" below.
- `src/op_annot.tcl`: the sentence of `op_annot::_assert_saveable` (last state in the
  close pass of `U2-fix.md`).
- `tests/headless/test_ase_core.tcl` row RT6 reads the sentence as it now is.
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
| Delete `V4`, Ctrl-x, `set autosave_backup 0`, `Recreate` / `Netlist and Run` | refused, no netlist written, the sentence in the Command window and `Status: Error` in the session window (after `Recreate` too since the close pass, `r1c_new_recreate_aboff.log`); nothing moved; with the autosave on again, as the sentence says, `Recreate` writes the netlist without `V4` and Ctrl-e gives `V4` off, `*` |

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
4. Two older sentences changed (last state: "Close pass").
5. The ERC highlights the netlister leaves are those of the netlist it wrote: with `V4`
   deleted the net `START` is among them.

## Decisions that are the user's

1. **The refusal for a sheet above with the autosave off.** Chosen: refuse and name the one
   step that loses nothing there, the autosave on again (close pass). The other way: go on
   as before (the saved sheet is netlisted and the edit leaves the window).
2. **The two older sentences.** `ase::with_design_current` (row 3 of its table) and
   `op_annot::_assert_saveable` told the user to "turn Options > Autosave backup on". No
   such menu entry exists (`/usr/bin/grep -n -i autosave src/xschem.tcl`: only the default
   and comments). My first cut named the setting instead; the second reader found that
   following it lost the edit. Last state (close pass): both name File > Save, and the
   autosave file is written from the window before the trip or the walk. The other way for
   the setting itself: add a menu entry (Open 1 of the issue).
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

## Close pass (after the second reading, `/home/analog/gbs15/driver/verify_U.md`)

2026-12-06, 16:58 to the hand-back, on top of the checkpoint `b1cfe41bd`, uncommitted.
Probes and logs in `/home/analog/gbs15/R4/U/` (`r1c_*.log`, `runs/c_*.out`; the product
files of `b1cfe41bd` as a share directory in `cp_share/`).

**R1 (the reader's finding 1, HIGH): done.** The refusal for "the sheet shown has unsaved
edits and the autosave is off" told the user to type `set autosave_backup 1` and press
again; inside a block edited while the autosave was off that ran the trip and the block
came back as saved. In `ase::with_design_current`, for a flagged sheet shown:

- with the autosave on, the autosave file is first written from the sheet as it is on
  screen (`xschem backup write`; R3 below);
- the sheet is carried only when `xschem get unsaved_levels` then names the level shown;
- otherwise (the autosave off, or a file that cannot be written) the trip refuses, and the
  sentence names File > Save and no setting.

Every order of (autosave off, edit, autosave on, press) followed to its end, rows Q1 to
Q4 of the suite: nothing is lost. Seen red on `b1cfe41bd` (`runs/c_cp_1935_nogui.out`,
`RESULT: 4 FAILED (24 passed)`): Q1 (the sentence), Q2 (after the typed cure and the press
the block showed R3 again, not flagged, no autosave file), Q4 (the edit made with the
autosave off was gone), X1 (the sentence). Q3 (File > Save followed) is a guard.

**The sentences, before and after** (the sheet's name stands for `<cell>`):

| where | at `2100f4ecc` | at `b1cfe41bd` | now |
|---|---|---|---|
| `ase::with_design_current`, the sheet shown is flagged and no autosave file holds it | ase: '`<cell>`' has UNSAVED edits and autosave backup is off. Netlisting the design from here has to leave this level and come back, and with no autosave backup that round trip silently REVERTS unsaved edits (issue 0626). Save this cell, or turn Options > Autosave backup on, and press it again. | the same up to "(issue 0626).", then: Save this cell (File > Save), or switch the autosave on (type: set autosave_backup 1 in the Command window), and press it again. | ase: '`<cell>`' has unsaved edits that are not in an autosave file (the autosave backup is off, or the file could not be written). Netlisting the design from here leaves this sheet and comes back, which would lose them. Save this sheet first (File > Save), then press it again. Nothing was changed. |
| `ase::with_design_current`, a sheet above is flagged and the autosave is off | (no such refusal: the saved sheet was netlisted) | ase: '`<cell>`', a sheet above this one, has UNSAVED edits and the autosave backup is off. Netlisting the design from here has to go up through that sheet, and with the autosave off it would be read from its saved file: the netlist would not hold the edits and they would leave the window. Go up and save that sheet (File > Save), or switch the autosave on (type: set autosave_backup 1 in the Command window), and press it again. Nothing was changed. | ase: '`<cell>`', a sheet above this one, has unsaved edits and the autosave backup is off. Netlisting the design from here goes up through that sheet, and with the autosave off any way up reads it from its saved file: the edits would leave the window. Switch the autosave on again before you go up or press this again (type: set autosave_backup 1 in the Command window). Nothing was changed. |

**One sentence still names the setting, and that is measured, not kept by oversight.** For
a sheet ABOVE the one shown, File > Save cannot be the cure: to save it the user has to go
up, and with the autosave off the user's own way up reads the saved sheet (row X1's note:
Delete at the top, descend, autosave off, way back with no netlist: the device is on the
sheet again, not flagged; the autosave file still holds the Delete). "Go up and save that
sheet", which my first cut said, would have lost the edit on the way to the cure. The
setting is the one step that loses nothing there (the reader's finding 5 measured that it
works), so the sentence names it and says not to go up first. This departs from the
letter of R2 ("every sentence names File > Save"); it is the driver's to accept or to
change. `test_ase_core` row RT6 reads the first sentence (File > Save, no setting, no
issue number).

**R3 for the trip: the sheet shown is cured the same way as the walks; the sheets above
cannot be, and it is in Limits.** `xschem backup write` before anything moves brings the
autosave file of the sheet shown up to date (row Q4: an edit written, then one made with
the autosave off, the autosave on again, the netlist asked: both come back). A sheet ABOVE
has the same hole, but one step earlier and not in the trip: the edit made while the
autosave was off is gone at the user's own descend, with no netlist at all (row Q's note
Q5: at the top after Ctrl-x and Ctrl-e the device deleted first is off, the value set with
the autosave off is back at its saved one). The trip is asked from inside the block, after
that descend; nothing of that edit is left to carry. Worded in the issue's Limits.

**R4 (finding 5, LOW): done.** The session window has a way: `ase::ui::set_status <key>
fail`, which a refused Netlist and Run uses (`ase::ui::run_raised`). A refused `Recreate`
now sets it (`ase::ui::do_netlist_recreate`, `ase::ui::recreate_refused`): the segment
turns red and reads `Status: Error`. The next `Recreate` that writes its netlist gives the
segment back as it was before the refusal (`ase::ui::recreate_written`), unless a run or
anything else wrote the segment in between (`ase::ui::set_status` forgets what was kept).
It holds for every error of `Recreate`, not only this refusal. In the user's form
(`r1c_new_recreate_aboff.log`): after the refusal `Status: Error` (background red); after
the sentence's cure and `Recreate` again, the netlist has no `V4` and the segment reads
`Status: Ready` on its own background. No row: a row needs a session window, and the suites
of the session window were run instead (below).

**Text only.** Finding 4 is Open 4 of the issue, worded as the reader measured it, and not
lifted. Finding 6 (two windows on one cell share one autosave file) is in Limits with the
reader's probe.

**What changed that nobody asked for, in this pass.** A refused `Recreate` turns the
session window's status red for every error of that entry. With the autosave on, a trip
asked from a flagged sheet writes that sheet's autosave file once more before it moves
(the bytes it held when the last edit was written; rows T, B and Q read them).

The runs of the close pass are at the end of `U2-fix.md`.

## Text pass (after the reader's second look; words only, no behaviour changed)

2026-12-06, 17:30 to the hand-back, on top of the checkpoint `4e0a3577f`, uncommitted. The
sentences above this section are as they stood at their own pass; these are the last.

| where | at `4e0a3577f` | now |
|---|---|---|
| `ase::with_design_current`, the sheet shown is flagged and the trip cannot carry it | ase: '`<cell>`' has unsaved edits that are not in an autosave file (the autosave backup is off, or the file could not be written). Netlisting the design from here leaves this sheet and comes back, which would lose them. Save this sheet first (File > Save), then press it again. Nothing was changed. | ase: '`<cell>`' has unsaved edits, and the autosave backup is off or its file does not hold these edits. Netlisting the design from here leaves this sheet and comes back, which would lose them. Save this sheet first (File > Save), then press it again. Nothing was changed. |
| `ase::op_cards_capture`, a netlist of a bench with unsaved edits (older; now also reached from inside a block) | ASE: no device OP save cards were added — this schematic has unsaved edits, and walking a dirty sheet rewrites the `~` autosave backups of ancestor cells you never touched (issue 0632, ruling pending). Save the schematic, then netlist again. | ASE: no device OP save cards were added — this schematic has unsaved edits, and walking a dirty sheet rewrites the `~` autosave backups of ancestor cells you never touched. Save the schematic, then netlist again. |

- The first said the edits "are not in an autosave file" also when they were in one and the
  autosave had been switched off after the edit. The new words are true in both cases the
  sentence is said in.
- The second lost its issue number and the words about a ruling; the rest is word for
  word. Row C12 of `test_ase_core` quoted the issue number: it now reads the cure
  ("Save the schematic, then netlist again.") and that neither the number nor the word
  "ruling" is there.
- The sentence for a sheet above (the one that names the setting) is unchanged; the reader
  measured it right to depart.
- Row Q1 of the suite reads the opening words of the first sentence.
- Issue 1935: both sentences as they now read (the refusal, and Open 4); Limits gained the
  reader's T1 (a foreign autosave file beside a sheet edited while the autosave was off is
  replaced by the write before the trip) and what the second reading did not measure (two
  windows on one cell, an untitled sheet, 1366x768).

The runs of the text pass are at the end of `U2-fix.md`.

## At the merge (the driver, 6 December)

Item C of the same round (issue 1933) built a general line for a door of the session window
that does nothing (`ase::ui::door_refused`, `ase::ui::door_done`: `Status: Error`, the
sentence over the status bar, taken down when the door then works). Both items had changed
`ase::ui::do_netlist_recreate`. The merged proc uses the general line; this item's
`ase::ui::recreate_refused`, `ase::ui::recreate_written` and the `recr_prev` they kept are
gone. What a user sees after a refused Recreate is the same red `Status: Error`, now with the
sentence over the status bar as well.
