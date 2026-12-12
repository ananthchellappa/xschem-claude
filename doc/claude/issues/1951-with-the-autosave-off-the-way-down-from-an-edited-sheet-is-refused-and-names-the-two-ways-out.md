# 1951 — With the autosave off, the way down from an edited sheet is refused and names the two ways out

**STAMP:** `v1 claim=fixed tree=0104ce013 stamped=2026-12-07 fix=taken open=9`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the morning of 2026-12-07 and built in its sixth round (a first cut, a repair pass and a
closing pass after the second reader, `/home/analog/gbs15/driver/verify6_D.md`): `descend-autosave-off-cure`
(chosen: `refuse`) and `descend-foreign-autosave-file` (chosen: `refuse`). The look that sized
them is `/home/analog/gbs15/driver/look5_descend_autosave_off.md`; it settles the Limits of
issue 1935 and the shape issue 0626 filed in August. Issue 1952 is its companion (a write that
fails). Receipt: `doc/claude/left_1915_batch/receipts/R6-D-fix.md`. Suite:
`tests/headless/test_descend_refused_without_autosave_1951.tcl`.

## What a user did and saw

Going down into a block throws the sheet away and the way back up reads it again. The one thing
that brings unsaved edits back is the sheet's autosave file (`<cell>~.sch` beside the cell). On
the bandgap bench, with the setting typed in the Command window, three shapes lost an edit and
in none of them was anything asked or said:

1. Delete `V4`, Ctrl-x into `x1`, type `set autosave_backup 0`, Ctrl-e: `V4` was back and the
   title had no `*`. The edit was left only in the autosave file.
2. Delete `V4`, autosave off, Delete `V5`, autosave on, Ctrl-x, Ctrl-e: the bench came back with
   its `*`, without `V4` and WITH `V5`. The second Delete was on no sheet and in no file.
3. Autosave off from the start, Delete `V4`, Ctrl-x, Ctrl-e: `V4` was back, no `*`, no autosave
   file. The edit was gone for good.

A fourth case came up while the cure was tried: an edit made with the autosave off, an autosave
file of ANOTHER session beside the cell, the autosave on again, then down and up. The edit was
gone and that file untouched.

## What it does now

- **Shape 3: the way down is refused.** With the autosave off, Ctrl-x, `e` and Edit > Push
  schematic (both through the descend dialog's OK with `Current window`), the toolbar button,
  `xschem descend` typed, and the way down into the symbol (Edit > Push symbol) do not go down
  from a sheet whose unsaved edits no file of this window holds. The sheet, its `*`, its undo
  list and the files beside the cell are as they were. The status line shows a short form with
  the way out first:

  `Not going down: File > Save first, or type set autosave_backup 1.`

  and the Command window holds the whole sentence:

  `Descend: not going down. 'tb_bandgap.sch' has unsaved edits and the autosave is off: File > Save first, or type set autosave_backup 1 in the Command window, then go down again. The way back up would read the saved sheet and lose the edits. Nothing was changed.`

  Both ways out were followed: File > Save, then Ctrl-x and Ctrl-e: the bench without `V4`,
  saved, no `*`. `set autosave_backup 1`, then Ctrl-x and Ctrl-e: the bench without `V4`, with its
  `*`, the edit in the autosave file.
- **The way out that is named is the one that works for that sheet.**
  - On a sheet that is read-only in the editor and holds an edit (Edit > Make Read Only after
    the edit) File > Save answers `schematic is read-only`, so the sentence names `Edit > Make
    Editable, then File > Save first` (status line: `Not going down: Edit > Make Editable, then
    File > Save, or type set autosave_backup 1.`). Followed: Make Editable, File > Save, down
    and up: saved, no `*`. The setting typed, down and up: the sheet without the device, still
    read-only.
  - On a sheet whose file or folder cannot be written File > Save answers `file opening for
    write failed!`, so the sentence names `File > Save as, into another library that can be
    written (or File > Reload, which gives the edits up)` and does not name the setting, which
    could not write a file there either (status line: `Not going down: File > Save as (another
    library), or File > Reload (autosave off).`). Issue 1952 has how each was followed and
    what it did.
- **Shape 1: the way up reads the file this window wrote**, whatever the setting says at that
  moment. The bench comes back without `V4`, with its `*`. With the autosave off nothing is
  written on that way.
- **Shape 2: the way down from an edited sheet writes the autosave file afresh** while the
  autosave is on, so the file is the sheet as it is on screen. The bench comes back without `V4`
  and without `V5`, with its `*`.
- **Another session's autosave file beside the edited sheet: refused too.** The edit stays on
  the sheet and that file is not touched by the refusal. Status line:

  `Not going down: save the other session and Reload here, or close it and Save here.`

  Command window:

  `Descend: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) is not this session's: another xschem session is editing this cell and has unsaved edits of its own. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' edits in the file. Either save in the other session and take its sheet here (File > Reload, which gives up this tab's edits), or close the other session without saving and then File > Save here. A save here while the other session is open removes its autosave file, and its edits are then in no file. Nothing was changed.`
  (Quoted as a tab prints it since issue 2198; a window of its own, and the main window with the tab strip off, say `window` where this says `tab`.)

  Followed on the fixture (one process; the other session's part done on the files). The first
  choice: the other session's sheet in the cell's file and its autosave file gone, File > Reload
  here: this window shows the other session's sheet, its own Delete given up, no `*`; down and
  up. The second choice: that file gone, File > Save here, down and up: saved, no `*`. A save
  here while that file still stands writes this sheet and removes the file, as the sentence says.
- `off` keeps its meaning: with the autosave off nothing is written beside the cell, by the
  refusal or by any way down or up.
- A script is answered, never asked: `xschem descend` answers `0` and `xschem get descend_error`
  gives `unsaved-not-carried` or `foreign-autosave-file`. No box is put up. The whole sentence
  is in `::descend_refused_msg`, the short form in `::descend_refused_brief`.
- **In view.** The editor's own window is 1110 pixels wide on a 1366x768 and on a 1920x1080
  screen, and its status line then has 677 pixels; every short form is measured against the
  line in pixels by the suites (rows P1), on both screen sizes. The Command window is not
  raised by a refusal; when it lies behind the editor the whole sentence is read there after
  it is brought forward (Alt+F5).

## The cause

`descend_schematic()` (`src/actions.c`) and `descend_symbol()` (`src/save.c`) noted whether the
sheet they left was carried in a file of this window (`level_backup_is_mine()`) and went down
whatever the answer; `go_back()` then read the autosave file through `load_backup_as()`, which
declines while the setting is off. Three places trusted or obeyed the setting where they should
not. Now `descend_carry_check()` (`src/save.c`) is asked before the sheet is left, and
`go_back()` reads a file the descend noted as this window's through `load_backup_mine()`.

## Limits

- **The refusal keeps the other session's file only until your next editing key.** With the
  autosave on every edit writes the sheet to the autosave file under the cell's name, whoever
  wrote the file that stands there: after the refusal one `u` replaces the other session's file
  with this window's sheet, and Ctrl-x then goes down with no word. This is as it was before
  the issue (the card's `Today` text names it) and is not changed here.
- **No order of saving keeps both sessions' edits in the file** (measured by the second reader
  with two xschem processes). The other session saves; File > Save here then asks the editor's
  older question `Has been changed since opening. Save anyway?`, and Yes writes this window's
  sheet over what the other session saved. Neither window loses what it shows; the file holds
  the last save only. So the sentence gives the choice that exists and promises nothing more.
- **A save here while the other session is still open costs that session its edits** when it is
  inside a block: its own Ctrl-e then shows the cell as saved here, with no word there. A
  session that is still on the sheet keeps its edit on screen.
- In the user's own setting (the autosave on from the start) the foreign-file refusal is not
  reached: the first edit replaces the other file. It needs an edit made with the autosave off.
- Not asked, and as they were: the quiet walks that go down without a title (`xschem descend
  <n> 2`: the OP saving, `traversal`, the PDK's .save commands), which have `quiet_walk_refusal`;
  ASE-L's own way home after a netlist asked from inside a block (`ase::hier_redescend`, marked
  with `9` as its last word), which has the gate of `ase::with_design_current` (issue 1952,
  Limits, has the one case that gate does not see); the way down into an EMBEDDED symbol, which
  asks to save as it did.
- The other doors that use the same form are refused the same way when the sheet they would
  leave holds edits no file carries: the Waveform Viewer's and ASE-L's "go to this sheet"
  (`wviewer::hier_walk`, `ase::ui::var_find_walk`), `descend_hierarchy`, the descend dialog
  (`hi_descend_finish`). Each says its own sentence about not arriving; ours is in the status
  line and the Command window. The descend dialog with `New tab` or `New window` opens the block
  in a second view and the first keeps the sheet with its edit, as before.
- An edit made while a sheet is being read (a tidy-up at load) counts as an edit no file holds.

## Open (the user's to decide)

1. **Should this session stop writing over an autosave file it did not write?** Today the next
   edit with the autosave on replaces another session's file (first Limit above). Stopping it
   would keep that file for good; the price is that this session then has no autosave of its
   own for that sheet until it is saved, so a crash loses its edits and every way down from it
   is refused. Not built.
2. A second WINDOW of this session on the same cell counts like another session here (ownership
   of an autosave file is per window). It belongs to the card `two-windows-cure`.
3. ASE-L's own way home is not asked (it behaves as before this issue); see issue 1952, Limits
   and Open.
4. **Closing the window from inside a block while the autosave is off closes with no question**,
   and the edit of the sheet above is left only in its autosave file. The same before this
   issue. Steps (run by the second reader): click `V4`, Delete; click `x1`, Ctrl-x; type `set
   autosave_backup 0`; the window's close button. With the autosave on the same close asks
   `tb_bandgap.sch: UNSAVED data: want to exit?`. Since this issue the user's own Ctrl-e keeps
   that edit, so the close is now the odd one (`hierarchy_modified()`, `src/save.c`, stops at
   the setting). Not built.
5. ASE-L's sentence for "a sheet above this one has unsaved edits and the autosave backup is
   off" (`ase::with_design_current`) says that any way up reads the sheet from its saved file.
   Since this issue the user's own way up keeps the edit, so the sentence is stricter than the
   truth. It loses nothing; its words are corrected where the round's changes are joined. Done at
   the join: the sentence now says that the trip is ASE-L's and needs the autosave on, and that
   the user's own way up reads the edits from the autosave file (row X1b of
   `test_ase_netlist_in_block_unsaved_1935`).
6. The Command window is not raised by a refusal. The other choices: raise it, or a box where a
   hand is there (issue 1952, Open 1).
7. Should the sentence about another session's file name a save here at all? It is named last
   and with its cost.
8. **No menu entry and no box carries the autosave setting** (the second reader walked every
   menu), so the sentence names the typed command `set autosave_backup 1`. The other choice: an
   entry under Options, which the sentence would then name. Not built.
9. **The editor's question about a newer autosave file of an earlier session comes neither on
   the start line nor at File > Open**: the cell opens as saved and the first edit replaces that
   file. The same before this round (the second reader's logs). Not built.
