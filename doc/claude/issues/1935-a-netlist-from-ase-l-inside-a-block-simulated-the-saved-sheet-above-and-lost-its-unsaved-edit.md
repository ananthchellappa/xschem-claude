# 1935 — A netlist from ASE-L from inside a block simulated the saved sheet above and lost its unsaved edit

**STAMP:** `v1 claim=fixed tree=2100f4ecc stamped=2026-12-06 fix=taken open=4`

Item U1 of the fourth round of the batch `doc/claude/left_1915_batch/`. Found and reproduced
in the user's form by the second reader of issue 1926 (`/home/analog/gbs15/driver/verify_O.md`,
item E and section D; probes in `/home/analog/gbs15/R3/Ov/`). It was Open 1 and Open 2 of
issue 1926. The user answered its card on the afternoon of 2026-12-06. The receipt is
`doc/claude/left_1915_batch/receipts/U1-fix.md`; the probes of this item are in
`/home/analog/gbs15/R4/U/`. Older than the batch: the park is from 2026-09-08.

## What a user did and saw

In the Cadence-style sky130 workarea the bandgap bench (`sky130_tests_ase/tb_bandgap`) is
open and editable, with ASE-L launched and a state loaded.

1. Click `V4`, Delete. Do not save: the title shows `tb_bandgap.sch*`.
2. Click `x1`, Ctrl-x. No question is asked; the block opens read-only (browse mode).
3. In the ASE-L window: Simulation > Netlist > `Recreate`, or `Netlist and Run`. No dialog.
4. Ctrl-e, back to the bench.

- The netlist, and with `Netlist and Run` the simulation, were of the SAVED bench: `V4` was
  in the netlist.
- Back at the top `V4` was on the sheet again, the window was read-only and showed no
  unsaved change, and `u` answered `View is Read Only. Use Edit > Make Editable to enable
  editing.`
- The edit was left only in the autosave file `tb_bandgap~.sch` beside the cell. Starting
  again with the same line offered nothing and opened the bench as saved.
- Beside it, with no unsaved edit at all: after a `Recreate` from inside a block the bench
  came back read-only.

With an edit in the block as well, nothing was lost and the netlist was of the edited
bench. The editor's own Netlist button from inside the block never did this.

## Why

To netlist the design, ASE-L goes up to the design's sheet and comes back down
(`ase::with_design_current`). Two things in that trip:

- When the sheet it left had no unsaved edits it switched the autosave off for the trip
  (it "parked" `autosave_backup`), so that an autosave file found beside a sheet above
  would not be read. `go_back()` then read the sheet above from its SAVED file, edits or
  no edits. A block opened read-only never has unsaved edits, so in browse mode this was
  the rule.
- Its climb was the quiet one (`xschem go_back 2` in `ase::hier_ascend_to`). The quiet way
  up keeps the read-only mode of the block it leaves. A sheet read into a read-only window
  is never flagged as modified (`set_modify()`), and the descend that ends the trip then
  recorded "no unsaved edits here" for it (`level_backup_is_mine()`), and recorded it as
  read-only. So the user's own way back read the saved file, read-only.

## The user's choice

"The netlist is of the sheet as you see it, and the bench comes back as you left it. ASE-L
leaves the autosave on when a sheet above holds unsaved edits of this session, and goes up
the ordinary way (one word in its climb, `xschem go_back 0` in `ase::hier_ascend_to`)."
With what it costs, measured by the reader before the choice: no dialog, nothing saved and
nothing thrown away, one draw; the title bar passes through the titles of the sheets
above, a load hook of the user's own (`load_file_postprocess`) runs once more per level,
and the ordinary way up loads the sheet above in full.

The form asked for: the test is "unsaved edits OF THIS SESSION", not "an autosave file
exists" (an autosave file another session left beside a sheet is not this window's work,
and `go_back()` does not read it).

## What it does now

- **One read-only answer of the engine**, `xschem get unsaved_levels` (`src/scheduler.c`,
  listed in `doc/xschem_man/developer_info.html`): the levels of this window, the one shown
  included, whose unsaved edits are in an autosave file this session wrote and that is
  still there. For a level above it is the mark descend recorded (`sch_backup_mine[]`); for
  the level shown, what descend would record now (`level_backup_is_mine()`). It changes
  nothing. It does not look at the `autosave_backup` setting. A `get` answer and not a
  subcommand of its own, because it reads state and takes no argument, like `xschem get
  hierarchy_modified` beside it; one answer for both this issue and issue 1936, which asks
  it about the level shown. No other C was changed: `descend_schematic()`, `go_back()` and
  `load_schematic()` are as they were.
- `ase::unsaved_on_the_way` asks it for the levels the trip passes through or stops at.
- `ase::with_design_current`: when such a level exists the autosave stays on for the trip.
  When the autosave is off it refuses before anything moves (below).
- `ase::hier_ascend_to` climbs with `xschem go_back 0`: every sheet above comes back in
  its own mode, and one read from its autosave file is flagged.
- **A sheet in between.** With the design two levels up and an unsaved edit on the sheet
  between (a block made editable and edited, then a descend into its own block), the
  descend back down reads that sheet from its saved file. `ase::hier_ascend_to` notes what
  it finds on each level it passes (sheet, mode, flag), and `ase::hier_redescend` reads the
  edits of such a level back from its autosave file as soon as the window stands on it
  again, before going further down. Without this the edit of the sheet in between left
  the window (it did before this issue too).
- **The OP annotation switch.** A way up that reads a sheet from its autosave file
  switches the OP annotation off (the engine takes the autosave file's name for another
  design: `load_backup_as()`, `annot_show_check_root()`). The trip used to park the
  autosave and never took that road. It reads the switch before it moves and gives it back
  when it is home, so a user reading OP values inside the block keeps them across a
  netlist (row A1; `/home/analog/gbs15/R4/U/runs/P4_new2.out`).

Measured in the user's form on 2026-12-06 (`/home/analog/gbs15/R4/U/r1_new_*.log`; before
the change `r1_base_recreate.log`), the steps above:

- the netlist written from inside the block has no `V4`; `Netlist and Run` simulates it;
- the autosave file is byte for byte the one the Delete wrote, after the netlist and after
  the way back;
- back at the top `V4` is off the sheet, the title is `tb_bandgap.sch*`, the window is
  editable; the next Delete (`V5`) works and the autosave file then holds neither;
- with no edit anywhere the bench comes back editable under `tb_bandgap.sch`, and no
  autosave file is written;
- with edits in the block and above: the netlist has no `V4`, both edits are kept;
- from a bench edited and then made read-only: it comes back read-only, with its `*`;
- with the design's tab not the one shown (a second tab opened on another sheet):
  `Recreate` answers, as before, `ase: design sky130_tests_ase/tb_bandgap is not open in
  this window; open it via Session > Design Window first`, and moves nothing; back on the
  design's tab the edit is on the sheet with its `*` and the autosave file is the one the
  Delete wrote (`r1f_new_recreate_tab2.log`). `Netlist and Run` from there brings the
  design's tab forward, as before, and then does as above: the netlist has no `V4`, the
  simulation runs, and the way back up shows the bench without `V4`, with its `*`
  (`r1f_new_run_tab2.log`).

**The family.** Every caller of the trip gets this, because the change is in the trip:
`ase::netlist` (behind Simulation > Netlist > `Recreate`, `Netlist and Run`, the campaign's
netlist text and the options export), Find in design (`ase::ui::var_find_netlist`) and
Results > `Highlight Non-Converged Nodes` (`ase::ui::conv_highlight_door`).

**The two refusals** (rewritten in the close pass after the second reading,
`/home/analog/gbs15/driver/verify_U.md`). Both are said before anything moves, in the
Command window, where ASE-L writes its notices; the status segment of the session window
turns red and reads `Status: Error`, after `Recreate` as after `Netlist and Run`, and the
next `Recreate` that writes its netlist gives the segment back as it was
(`/home/analog/gbs15/R4/U/r1c_new_recreate_aboff.log`).

1. *The sheet shown has unsaved edits, and the autosave is off or its file does not hold
   them* (it could not be written). The words are true in both cases: with the autosave
   switched off after an edit, the edit is in a file, and the way back would still not
   read it. With the autosave on, the trip first writes the
   autosave file from the sheet as it is on screen (`xschem backup write`, the verb every
   edit writes it with), so an edit made while the autosave was off is carried like any
   other. It carries the sheet only when the engine then names the level shown (`xschem
   get unsaved_levels`); otherwise:

   > ase: 'blk.sch' has unsaved edits, and the autosave backup is off or its file does not
   > hold these edits. Netlisting the design from here leaves this sheet and comes back, which
   > would lose them. Save this sheet first (File > Save), then press it again. Nothing was
   > changed.

   (Since 2026-12-07, issues 1937 and 1938: a NETLIST asked from such a sheet is refused
   earlier, in other words, and this sentence is left to the one door that still makes
   the trip from an edited sheet and writes no netlist, Results > Highlight Non-Converged
   Nodes. Its middle now reads "This goes up to the design and comes back to this sheet,
   which would lose them. Save this sheet first (File > Save), then press this again." It
   is also said when the autosave file could not be written.)

   Before the close pass this sentence said "or switch the autosave on (type: set
   autosave_backup 1 ...) and press it again", and doing exactly that lost the edit: the
   trip left the block and came back to the saved one (the reader's finding 1; rows Q1, Q2).
   Now File > Save works, and so does switching the autosave on and pressing again: no
   order of (autosave off, edit, autosave on, press) loses an edit (rows Q1 to Q4).

2. *A sheet above holds unsaved edits and the autosave is off* (switched off after the edit
   was made):

   > ase: 'tb_bandgap.sch', a sheet above this one, has unsaved edits and the autosave backup is
   > off. Netlisting the design from here goes up through that sheet and comes back down, and
   > ASE-L makes that trip only with the autosave on. Switch the autosave on again, then press
   > this again (type: set autosave_backup 1 in the Command window). Nothing was changed: the
   > edits are in that sheet's autosave file, and your own way up reads them from it.

   (Reworded at the join of the sixth round of the batch of issue 1915. Until issue 1951 the
   sentence said that with the autosave off any way up reads the sheet from its saved file,
   and that was so; since issue 1951 the user's own way up reads the autosave file this
   window wrote, whatever the setting: row X1b. The paragraph below is the account of the
   time before that.)

   This one cannot name File > Save. The sheet to save is above the one shown, and with
   the autosave off the user's own way up reads the saved sheet too: measured with no
   netlist at all, the edit is off the window after Ctrl-e (row X1's note). The setting is
   the one step that loses nothing there, so the sentence names it and says not to go up
   first. Following it works (row X1; in the user's form `r1c_new_recreate_aboff.log`).

No sentence carries an issue number. The older text of refusal 1 (issue 0626) named
"Options > Autosave backup", a menu entry that does not exist (Open 1).

## Rows

`tests/headless/test_ase_netlist_in_block_unsaved_1935.tcl`, in both lists of
`tests/run_regression.tcl`. Three levels in a scratch folder, browse mode on, and once with
it off. The trip is driven as its callers drive it, with the netlist Find in design writes.
Each row reads the netlist text, the sheet, the title and the autosave file on disk after
the user's next action.

- F: the fixture, and the engine's answer. A: the OP annotation switch across the trip.
- N: the netlist has no deleted device; the window is back in the block; the autosave file
  is the one before.
- T: the user's way back up: the sheet, its `*`, Delete and Undo, Undo and Redo against the
  same steps with no netlist, Save, the next edit against the same steps with no netlist.
- M: the same through a caller of its own, the netlist Find in design reads.
- L: two levels up; an edit on the sheet in between.
- B: edits in the block and above. C: no edit anywhere. R: a window that was read-only.
- O: browse mode off. X: the refusal for a sheet above, and its cure followed. G: an
  autosave file of another session.
- Q (close pass): the sheet shown edited while the autosave was off: the refusal, File >
  Save followed, the autosave switched on and the press again, an edit made with the
  autosave off after one that was written.
- W (display arm): a second window on the same design; the design's window not in front.

The suite's header names which rows are red without the change and which are guards.
`test_ase_core` row RT6 reads the corrected sentence. The tip of the day
`ase-netlist-in-block-sees-unsaved-bench` is new.

## Limits

- **Undo at the top after the way back does nothing, with or without a netlist.** The
  user's own descend clears the undo history of the sheet it leaves: Delete `V4`, Ctrl-x,
  Ctrl-e, `u` leaves `V4` off the sheet, with ASE-L not even launched
  (`/home/analog/gbs15/R4/U/r1_base_none.log`). So the trip has no history of the sheet
  above to keep, and `u` after it does what it does after the plain way down and back (rows
  T3 and O2 hold exactly that). Keeping that history means a change in `descend_schematic()`
  (Open 2).
- **Undo in a block with unsaved edits is gone after the trip** (the second reader's
  finding 4, older): block made editable, one Delete, `Recreate`, then `u`: the instance
  count stays (`r1_new_editblock.log`, step E3b; the same before the change,
  `r1_base_editblock.log`). The descend that ends the trip clears it, and since this change
  the climb clears it too. Not the same line as this cure (Open 3).
- **The device OP save cards of a bench with unsaved edits.** After the netlist ASE-L
  collects the devices by walking the design (`op_annot::save_cards`). It refuses that walk
  on a sheet with unsaved edits (`ase::op_cards_capture`, issue 0632) and says so in the
  Command window. A netlist from inside a block with an unsaved edit above now reaches that
  refusal, as a netlist at the top of an edited bench always has: the netlist is written
  without the device OP save cards. Left as it is (Open 4).
- **The user's own way back up to a sheet with unsaved edits switches the OP annotation
  off**, with or without a netlist (older, the engine's; `runs/P4_new2.out`, line
  `plain-edit`: the switch reads 1 in the block and 0 at the top). The trip no longer adds
  to it and does not cure it.
- **An edit on a sheet ABOVE made while the autosave was off is gone at the user's own
  descend**, with or without a netlist (the engine's): Delete a device at the top, switch
  the autosave off, edit again, switch it on, Ctrl-x, Ctrl-e: the second edit is off the
  sheet (row Q's note Q5). The trip is asked from inside the block, after that descend,
  and has nothing left to carry; the write that protects the sheet SHOWN cannot reach it.
- **A sheet edited while the autosave was off, with ANOTHER session's autosave file beside
  it, the autosave on again, then the netlist asked from that sheet** (the second reader's
  second look, T1, `/home/analog/gbs15/R4/Uv/second/FC.tcl`, row 4c, measured through a
  walk; the trip writes the file of the sheet shown with the same verb): the write before
  the trip replaces that foreign file with the sheet in the window. The first commit of
  this issue did not write there. The editor's own next edit with the autosave on
  overwrites the file the same way. A foreign file beside a clean sheet is untouched (row
  4d, and row G1 of the suite).
- **Not measured in the second reading:** two windows on one cell after the close pass
  (the reader's fixture stalled on the question the editor asks when a second window opens
  a cell that has unsaved edits in the first; row W1 of the suite opens the second window
  by script, where no question is asked); an untitled sheet; a 1366x768 screen (no dialog
  of this issue is involved; the status segment was read on 1920x1080).
- **Two windows on one cell share one autosave file** (older; the second reader's finding
  6, `/home/analog/gbs15/R4/Uv/FB2.tcl`, rows F4a to F4h): window 1 edits the top and goes
  into the block; a second window on the same cell opens the saved sheet and makes an edit
  of its own. The netlist asked from window 1's block is of the second window's edit, and
  window 1 comes back showing it. Read by the reader, not run: the user's own way back
  reads the same file with no netlist.
- The title bar passes through the titles of the sheets above during the trip, and a
  `load_file_postprocess` hook runs once more per level (the user's choice).
- The netlister reads the sheets BELOW the design from their files: an unsaved edit in a
  block is kept by the trip and is not in the netlist. That is the netlister's, with or
  without ASE-L.
- The wires of a sheet above are tidied by the ordinary way up as by any load
  (`autotrim_wires`).

## Open

For the user to decide.

1. **The autosave has no menu entry.** One refusal has to name the setting (`set
   autosave_backup 1`, refusal 2 above). An entry under Options would be the other way.
2. **Should a descend keep the undo history of the sheet it leaves?** Today it clears it,
   so after any way down and back `u` cannot take back an edit made before the descend.
3. **Should the trip keep the undo history of an edited block it starts from?** Today the
   block's Undo is empty after a netlist asked from inside it.
4. **From inside a block, a bench with unsaved edits is simulated without device OP save
   cards** (the second reader's finding 4, measured: `/home/analog/gbs15/R4/Uv/FB_new.out`
   row A1, `n_new_newwin.log`). The Command window, and nothing else, says "ASE: no device
   OP save cards were added — this schematic has unsaved edits, and walking a dirty sheet
   rewrites the `~` autosave backups of ancestor cells you never touched. Save the
   schematic, then netlist again." (Until the text pass it also carried "(issue 0632,
   ruling pending)"; the rest is word for word.) Before this issue the saved bench
   was netlisted, with its cards. It is what a netlist at the design's own level has always
   done on an edited bench. Since issue 1936 the walk keeps such edits, so the older
   refusal of issue 0632 could be lifted; it is not lifted here.
