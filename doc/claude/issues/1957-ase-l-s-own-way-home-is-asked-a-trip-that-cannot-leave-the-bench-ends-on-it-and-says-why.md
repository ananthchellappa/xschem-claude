# 1957 — ASE-L's own way home is asked: a trip that cannot leave the bench ends on it and says why

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=4`

One card of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the evening of 2026-12-07 (`ase-way-home-when-autosave-file-not-writable`, option `cure`)
and built in its seventh round, in two passes (the second after the second reader,
`/home/analog/gbs15/driver/verify7_W.md`). Receipt: `doc/claude/left_1915_batch/receipts/R7-W-fix.md`.
Suite: `tests/headless/test_ase_way_home_is_asked_1957.tcl` (registered, both arms).

## What a user did and saw

On the bench: a source deleted, not saved; down into a block; the bench's autosave file made
read-only in a terminal; in ASE-L, Simulation > Netlist > `Recreate` from inside the block;
Ctrl-e. The bench came back as SAVED: the source on the sheet, no `*`, read-only, and nothing
was said. The edit was left only in the autosave file. Measured again on the code before, on
the suite's fixture, with the trip driven as its callers drive it: the trip came home into the
block without a word, and the way up then showed the saved bench, read-only, unflagged.

The user's own Ctrl-e in the same state (no ASE-L): the bench came back with the edit on
screen but read-only and with no `*`, so the next way down left the edit behind.

## What it does now

- **The trip ends on the bench.** The netlist is made of the bench as the user sees it, and
  the way back down into the block is asked as the user's own Ctrl-x is. The bench's autosave
  file cannot be written, so the bench is not left: the window stays on it, with the edit, its
  `*`, editable.
- **What was asked is done all the same.** The netlist is written, of the sheet as it is on
  screen, and the door goes on from it: `Netlist and Run` starts the run and the status word is
  the run's (`Running`, then `Ready`), as before this issue; Netlist > `Recreate` ends with the
  status word as it was found. (The first pass stopped there: no run, `Status: Error`. The
  second reader pressed the doors; nothing that ran before is stopped now.)
- **ASE-L says why the window is on the bench and what to do**, in the Command window and over
  the status bar of the session window: at `Recreate` until the next door, at `Netlist and Run`
  while the run goes on (the run's end takes the line down, and the bar then shows what its
  rule gives: here the notice of issue 1938 that no device OP save cards were added, whose own
  walk could not write the file either). As printed at `Recreate` on the suite's session bench
  (the path is the bench's folder):

  `ase: this window is left on 'bench.sch', above the sheet you were on: it was not taken back down into 'x1'. 'bench.sch' has unsaved edits and its autosave file cannot be written (<folder>/bench~.sch): File > Save first, or make that file and its folder writable, then go down again. The way back up would lose the edits. The sheet is as it was. The netlist was written, of the sheet as it is on screen.`

  Measured off screen at 1920x1080 and at 1366x768 under a window manager (first pass): the
  line is mapped, inside the session window and inside the screen, as wide as the window and
  wrapped.

  **The doors pressed in a session window** (the second reader's probe `p8_ase.tcl`, run again on
  the last state, `/home/analog/gbs15/R7/W/p8/p8.after2.log`; one simulation at a time, two
  threads), from inside the block, the bench edited above:

  | the bench's autosave file | door | what the user has at the end |
  |---|---|---|
  | read-only | `Netlist and Run` | the window on the bench, the edit, its `*`, editable; the netlist of the edited bench; **the run made**, `Status: Ready` |
  | read-only | Netlist > `Recreate` | the same sheet; the netlist; `Status: Ready`; the sentence over the bar |
  | read-only | `Run` | no trip: the netlist on disk is run and the line says it is older than the sheet (as before) |
  | writable | `Netlist and Run`, `Run` | the trip comes home into the block, the run is made, `Status: Ready` (as before) |
  | any, the autosave off | `Netlist and Run`, `Recreate` | refused before the trip, the window stays in the block, no netlist (as before; the refusal the user kept) |

  **In the user's form** (their start line on the bandgap bench, `Launch ASE-L`, Load State
  `ngspice_state1`, off screen at 1920x1080 and at 1366x768): `V4` deleted, Ctrl-x
  into `x1`, the bench's autosave file made read-only, Simulation > Netlist > `Recreate`: the
  title is `tb_bandgap.sch*`, `V4` is gone from the sheet, the sheet is editable, the status
  word is `Status: Ready`, and the line over the status bar is in view, five text lines (on
  the last state, `/home/analog/gbs15/R7/W/reh/logs/W1d.txt`, `W1e.txt`). The file made
  writable again: Ctrl-x goes down, Ctrl-e brings the bench with the edit and its `*`.
- **The user's own Ctrl-e** onto a sheet whose autosave file is read-only brings the sheet
  with its edit, its `*`, editable; the next way down from it is refused as issue 1952 refuses
  it, until the sheet is saved or the file can be written.
- **The trip does not give the block's read-only mode to a sheet it ended on.** A trip that
  ends above where it started (this refusal, or a way home that fails for another reason)
  leaves that sheet in its own mode.

The four things, by name: `load_backup_as_1()` (`src/save.c`: the mode of a sheet read from an
autosave file that cannot be written is the sheet's, not that file's, and the file is noted as
this window's before the flag is set); `ase::hier_redescend` (`src/ase.tcl`: the way home is
asked when the trip carries unsaved edits); `ase::with_design_current` (the mode found at the
start is given back only when the trip came home); `ase::hier_left_above_msg` (the sentence).
Second pass: `ase::netlist` answers the netlist that was written when only the way home was not
made (`::ase::left_above`, `::ase::left_above_note`), and `ase::ui::left_above_said` puts the
sentence over the bar from `ase::ui::do_netlist_recreate` and `ase::ui::do_run`.

## The trips of the fourth and fifth rounds, measured again

On the suite's fixture, from inside the block, browse mode (`descend_readonly 1`):

| the state | the trip | what the user has at the end |
|---|---|---|
| the bench edited, its file writable | made on the edited bench, comes home | the block, read-only as it was; Ctrl-e: the bench with the edit and its `*` |
| the bench clean | comes home | the block; nothing written beside the cell; Ctrl-e: the bench clean |
| the bench edited, the autosave switched off | refused before it starts (issue 1935) | the block; Ctrl-e: the bench with the edit and its `*` |
| the block edited under an edited bench | comes home | the block with its edit, its `*`, editable; the way up: the bench with its edit |
| another session's file beside an untouched bench | comes home | the block; that file as it was; the bench as saved |
| the bench edited, its file read-only | **ends on the bench** | the bench with the edit, its `*`, editable, and the sentence |

## Limits

- **`Netlist and Run` and `Recreate` were pressed on a fixture's session window, `Recreate` also
  in the user's form.** Run Campaign, `Re-run Point` and Export for Optimizer take their
  netlist from the same proc (`ase::netlist`) and so go on too; they were not pressed.
- **Asked only when the trip carries unsaved edits.** A trip over clean sheets parks the
  autosave and comes home in the form of issue 1951 (not asked): a sheet that a load alone
  flags would otherwise stop the way home for an edit nobody made.
- **Only the mode of a sheet read from an autosave file that cannot be written is changed.**
  Every other load of an autosave file takes the mode as before.
- With a display the Command window holds three sentences for such a trip: the notice of issue
  1938 (no OP cards), the editor's own (`Descend: not going down. ...`) and ASE-L's.
- A disk that fills during the trip was not measured. Since issue 1958 a write that fails
  leaves the last good file.
- Without a display the netlist's trip is not made at all (the design is loaded in place), so
  the rows on the doors print `skip:` there.

## Open (the user's to decide)

1. **After `Netlist and Run` has ended the way-home sentence is no longer over the bar** (the
   run's end takes it down; the Command window keeps it). The other choice: it stands until the
   next door, as at `Recreate`.
2. **Three sentences in the Command window** (Limits): keep them, or silence the editor's own
   for a trip of ASE-L.
3. **The user's own Ctrl-e now brings an editable, flagged sheet** where it brought a read-only
   one; the way down from it is refused until the sheet is saved or the file can be written.
4. A look on the user's own screen is owed: everything above was measured off screen.
