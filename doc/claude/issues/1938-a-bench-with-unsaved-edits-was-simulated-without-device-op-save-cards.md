# 1938 — A bench with unsaved edits was simulated without device OP save cards

**STAMP:** `v1 claim=fixed tree=69c1848f5 stamped=2026-12-07 fix=taken open=8`

Item B1 of the fifth round of the batch `doc/claude/left_1915_batch/`. It was Open 4 of
issue 1935 and Open 1 of issue 1936, and before them issues 0632 and 0633 (the refusal was
filed as provisional on 2026-08-23). The user answered its card on the late evening of
2026-12-06. The receipt is `doc/claude/left_1915_batch/receipts/R5-B1-fix.md`; the probes
are in `/home/analog/gbs15/R5/B/`; the second reader's report is
`/home/analog/gbs15/driver/verify5_B.md`.

## What a user did and saw

On the bandgap bench (`sky130_tests_ase/tb_bandgap`) with ASE-L launched, a state loaded and
Save device OP parameters on (the default): click `V4`, Delete, do not save, then Simulation
> Netlist > `Recreate` or `Netlist and Run`, at the top or from inside a block.

- The netlist was written, of the bench as seen, WITHOUT the device OP save cards: the run
  saved no gm, gds, vth of any device.
- Only the Command window said so: "ASE: no device OP save cards were added — this
  schematic has unsaved edits, and walking a dirty sheet rewrites the `~` autosave backups
  of ancestor cells you never touched. Save the schematic, then netlist again."

## Why it was refused

The cards are collected by going down into every block and back
(`op_annot::save_cards`). In August 2026 that walk, started on a sheet with unsaved edits,
(a) rewrote the autosave file of blocks the user never touched, and (b) over an old
autosave file beside a block it walked the old content and left cards out, with nothing
said (issue 0632). `ase::op_cards_capture` therefore refused such a sheet.

## The user's choice

"Measure it again, and lift the refusal only if it passes. Now that the walk keeps the
edit: on a bench with an unsaved edit, is the autosave file of a block you never touched
still rewritten, and are cards still left out over an old one? If neither happens, the
refusal goes."

## The measurement

In the user's form (their start line, a copy of their settings, a private screen), on the
bandgap bench, 6 December 2026, with the refusal switched off for the measurement and then
again with the built code (`/home/analog/gbs15/R5/B/runs/m1_*.log`). An OLD autosave file
of another session was planted beside both blocks the walk passes: `bandgap~.sch` (the
saved sheet without its block `x1`) and `bandgap_opamp~.sch` (without the transistor
`M4`). `V4` deleted at the top, not saved. `Recreate` at the top, from inside the block
and from two levels down:

| question | answer |
|---|---|
| (a) the autosave file of a block never touched: written? | no: with no file beside the blocks none appears |
| (a) ... rewritten? | no: both planted files keep their bytes and the time they were written, to the nanosecond, through all three netlists |
| (b) cards left out over an old one? | no: the same cards as on the saved bench, the same text, all three times |
| the bench's own autosave file | rewritten by the walk with the bytes it held (the engine's way back, as on the user's own way up) |
| the edit | on the sheet, with its `*`; `u` brings `V4` back and `U` takes it again; the next edit writes both into the autosave file |

Why it passes now: since issue 1715 a way back up reads an autosave file only for a level
this session left with unsaved edits (`go_back()`, `level_backup_is_mine()`), so a file
beside a block the user never touched is neither read nor written; and since issue 1936
the walk keeps the sheet it starts from (`quiet_walk_keep`, `quiet_walk_back`).

## What it does now

- `ase::op_cards_capture` no longer asks whether the sheet has unsaved edits: a netlist of
  an edited bench, at its top or from inside a block, has its device OP save cards, and
  the Command window counts them as on a saved bench. The cards are those of the sheet on
  screen: with a second block placed and not saved they are both blocks', with the first
  block then deleted they are the second's alone (rows D1).
- **What is still refused**, by the walk and not by ASE-L: a sheet whose unsaved edits are
  not in an autosave file of this window AS THE SHEET IS NOW. Two cases: the autosave is
  off; or the write of the file from the window, which the walk asks for before its first
  step, did not happen (the file is read-only, the disk is full, a quota). The way back
  would read an older sheet. The netlist is written, of the bench as seen, without the
  cards, and the Command window says, in this door's words:

  > ASE: no device OP save cards were added — tb_bandgap.sch has unsaved edits, and the
  > autosave backup is off or its file does not hold these edits. Collecting the cards goes
  > down into the blocks and reads the sheet again on the way back, which would lose the
  > edits. Save the sheet (File > Save), then netlist again. The netlist was written, without
  > the cards: after a run from it the OP values of the devices (id, gm, vth and the others)
  > read blank.

  The same sentence stands over the status bar of the session window (third pass, below).
  Following it works: after File > Save the next netlist has every card (row X2).
- **The OP annotation switch is kept across the walk.** A way back that reads a sheet from
  its autosave file switches the OP annotation off (the engine takes the autosave file's
  name for another design). With the refusal lifted a user reading OP values on an edited
  bench would have lost them at every `Netlist and Run`. `quiet_walk_keep` now reads the
  switch and `quiet_walk_back` gives it back (`op_annot::switch_back`). The same walk
  behind Simulation > Graphs > `Create device OP .save file`, `traversal` and the two PDK
  `.save` commands lost the switch on an edited sheet before this issue; they keep it now
  (row S2).

Measured with the built code in the user's form (`m1_new.log`): 468 cards for 78 devices at
the top, from inside the block and from two levels down, as on the saved bench; the
annotation switch on before and after; `V5` selected before and after; the zoom unchanged.

## The autosave write that did not happen (second pass, the second reader's H1)

What the reader did on the first cut of this issue: Delete `V4` (the autosave file is
written); the file made read-only (the stand-in for a full disk); Delete `V5` (the editor
cannot write the file and says nothing); `Recreate` or `Netlist and Run`. The netlist was
without `V5`, with 468 cards, `Status: Ready`; **`V5` was back on the sheet**, the first `u`
showed nothing, and the next netlist held `V5`. The walk asked for the file to be written,
did not learn that it was not, and its way back read the file of the EARLIER edit. Create
device OP .save file did the same before this issue (the walk of the fourth round).

Now:

- `write_backup()` (`src/save.c`) answers whether the file holds the buffer: 1 only when
  the file was opened, every byte taken, and the flush and the close succeeded. `xschem
  backup write` answers that 1 or 0 (it answered nothing before). **C changed**: `src/save.c`,
  `src/scheduler.c`, `src/xschem.h`. What is written, when, and which file counts as this
  session's are as before; the editor's own edits do not read the answer.
- `quiet_walk_refusal` (`src/xschem.tcl`, the one question every quiet walk asks: ASE-L's
  cards, Create device OP .save file, the PDK's `.save` commands, `traversal`) lets the
  walk start only on an answer of 1. Otherwise it refuses before anything moves, with the
  sentence that names File > Save (for ASE-L's netlist the one above).
- ASE-L's own trip from inside a block whose sheet has unsaved edits
  (`ase::with_design_current`; after issue 1937 only Results > Highlight Non-Converged
  Nodes makes it) asks the same answer.

The reader's steps again in the user's form (`/home/analog/gbs15/R5/B/v2/runs/H_p2.log`,
`H2_p2.log`, `H3_p2.log`; before the repair `H_red.log`): after `Recreate`, after `Netlist
and Run` and after Create device OP .save file the sheet is without `V5`, `u` brings `V5`
back and then `V4`, the file is as it was; ASE-L's netlist is written without the cards
and says the sentence above.

**What this cannot see.** The check is made once, before the walk. During the walk each
way back to the sheet writes the same file again from what it read (the engine's step, as
on the user's own way up), and that write is not checked: a disk that fills up DURING the
walk can still cut the file. A file system that accepts the bytes and loses them later is
not seen either. Both would take the walk keeping a copy of its own (Open 4).

## A netlist written without the cards says so in the session window (third pass)

What the second reader saw on the second pass (its second look, `X2.tcl`): Delete `V4`, the
autosave file made read-only, Delete `V5`, the `N&>` button; then Results > Annotate >
`Operating Point info` and down into the opamp. `Status: Ready` on green, no line over
the status bar, the sentence in the Command window alone, under the other windows; every
transistor read `id =`, `gm =` and the others with nothing after the sign. A bench in a
folder the user cannot write, edited and simulated, got that at every run.

Now the sentence above is kept for the design's sheet (`ase::op_cards_unsaved_why`) and
the session window shows it over its status bar (`ase::ui::nocards_show`), the line the
doors' refusals use, at every door that netlists: the `N&>` button, Netlist and Run in
the menu, the run key on the design, Netlist > `Recreate`, the campaign's netlist. The run
is NOT refused and the status word is what the run makes it (`Running`, then `Ready` on
green). The line is put back after every change of the status, so it stands while the run
is under way and after it has ended; it goes at the first netlist of the sheet that has
its cards (after File > Save).

Driven in the user's form at 1920x1080 and at 1366x768
(`/home/analog/gbs15/R5/B/v2/runs/X2b_p3.log`, `X2b_p3_1366.log`; before the repair
`X2_red.log`): the receipt `R5-B1-fix.md` (third pass) has the readings.

**The line is a notice, not a refusal (fourth pass).** On the third pass a door that merely
worked took the line for the sentence of a refusal and reset the status: with the notice
up, Simulation > Netlist > `Display` during a run turned `Status: Running` to `Status:
Ready` while the simulator was still running, the red of a failed run went the same way,
and a Recreate after a good run turned its green to the resting colour (the second
reader's third look, `W.tcl`, `Y.tcl`). Now `ase::ui::nocards_standing` answers whether
the line over the bar is the notice, and `ase::ui::door_done` leaves the status alone
then; a real refusal is lifted as before and the notice comes back after it. When the
reason has ended the notice takes itself down and touches nothing else.

## Rows

`tests/headless/test_ase_op_cards_on_edited_bench_1938.tcl`, in both lists of
`tests/run_regression.tcl`. A copy of the shipped library in a scratch folder, the bandgap
bench. Each row reads the cards kept for the netlist's text, the netlist file, the sheet
and the autosave files on the disk (names, sizes, times).

- F: the saved bench (the reference). A: the unsaved Delete, the netlist at the top: the
  cards, the files, the sheet, Undo and Redo, the next edit; Undo and Redo to their ends
  against the same steps with no netlist.
- P: an old autosave file of another session beside both blocks: no card left out, neither
  file read, written or removed.
- B: from inside the block and from two levels down.
- D: the device set changed and not saved (a block placed, a block deleted), at
  `Recreate`, at `Netlist and Run` (the simulator not started) and at the walk of Create
  device OP .save file.
- H: the autosave write made to fail between two edits, at the same three doors: the
  sheet, Undo, the file, the sentence; and the same steps with the file writable.
- N (third pass): after a netlist written without the cards the reason is kept for the
  design's sheet and is gone at the netlist that has its cards; with a display, the session
  window shows it over its status bar, whole and on screen, through a run and after it.
  N3 (fourth pass): Display while a run is under way, Display after a run that failed,
  Recreate after a run that ended well: the word and the colour of the status after each
  are the run's, with the notice standing as without it.
- X: the autosave off: the sentence, nothing moved, the cure followed.
- S: the OP annotation switch and the selection across the netlist; the switch across the
  walk itself.

`test_ase_core` rows C12 and C13 held the refusal and are rows of this issue now. The tip of
the day `ase-op-cards-on-edited-bench` is new.

## Limits

- **The bench's own autosave file is written by the walk** (issue 1936, Limits): once from
  the window before the first descend and again by each way back that reads the sheet from
  it, with the bytes it held. Before this issue a netlist at the top of an edited bench
  wrote no file at all. An edit made while the autosave was off is brought into the file
  by that first write, and the file appears if there was none.
- **With the autosave off, or a file that cannot be written, there are no cards** on an
  edited bench; the Command window and the line over the session window's status bar say
  so, and the OP values of that run read blank (Open 1).
- **From inside a block with no edit, the bench above is read from its autosave file as
  that file is** (older, the same on both trees; nothing of it is changed here). The edit
  leaves the window at the user's own Ctrl-x, before any netlist is asked, and the user's
  own Ctrl-e does the same with no netlist at all. Measured by the second reader
  (`/home/analog/gbs15/R5/Bv/X3.tcl`, `X3b.tcl`, logs `runs/X3_after.log`,
  `runs/X3_before.log`, `runs/X3b_*.log`), by the state of the bench's autosave file when
  the user presses Ctrl-x:

  | the bench's autosave file | the netlist written from inside the block | said | the bench after the user's Ctrl-e |
  |---|---|---|---|
  | good (`V4` deleted, the file holds it) | of the bench as edited, with its cards | nothing to say | as edited, `*` |
  | stale (`V5` deleted with the autosave off, then on again; no write failed) | holds `V5`, with cards, `Status: Ready` | nothing | `V5` is back, `*` stays |
  | unwritable (read-only, then `V1` deleted) | holds `V1` (the file's sheet), with cards, `Status: Ready` | nothing | the SAVED sheet: `V4` and `V1` both back, no `*`, and the bench read-only (the read-only bench comes from the stand-in, a read-only file; a full disk would not do that) |
  | absent (`V4`, `E5` deleted, the file removed by hand) | the saved bench, both sources in it, with cards, `Status: Ready` | nothing; the engine asks nothing at Ctrl-x | the saved sheet, no `*`; `u` does nothing |

  So with no file, or a read-only one, the bench comes back as the SAVED sheet WITHOUT its
  `*`: nothing on screen tells the designer that edits went. And in all three bad cases the
  netlist and the simulation are of a bench the designer no longer had on screen, and end
  `Status: Ready` with no word (Open 3).
- **The user's own way back up to an edited bench switches the OP annotation off** (older,
  the engine's; issue 1935, Limits), and the tick in Results > Annotate stays set (Open 5).
- A block with unsaved edits in ANOTHER tab or window is read from its saved file by the
  netlist and by the walk; its autosave file is not touched (measured,
  `/home/analog/gbs15/R5/B/runs/n1_othertab.log`).
- `ase::design_is_dirty` is left in `src/ase.tcl` with no caller in the product: two
  suites rename it.
- Measured on the bandgap bench (one block under the bench, with blocks of its own). The
  four-block case of issue 1936 is held by that issue's suite for the walk, not here for
  the cards.

## Open

For the user to decide.

1. **An edited bench whose autosave file does not hold it (the autosave off, a file that
   cannot be written) is netlisted and simulated without the cards.** The session window
   and the Command window say so and name File > Save; the OP values of that run read
   blank. The other way: refuse the netlist itself.
2. **The older issues 0632, 0633 and 0628** describe the refusal as provisional and
   waiting for a ruling. This issue is that ruling for ASE-L's netlist; their files are not
   edited here.
3. **An autosave write that fails says nothing in the editor itself** (older). A failed
   write leaves a CUT file where a good one stood (the file is opened for writing first,
   as before this issue) and says so only on stderr. After it the title has its `*`, and
   the user's own Ctrl-x and Ctrl-e bring back what the file holds, or, with no file or a
   read-only one, the SAVED sheet without its `*`; ASE-L's netlist asked from inside a
   block with no edit is then of that other bench and ends `Status: Ready` with no word
   (the table under Limits). A cure is in the user's own way down (`set_modify()` remembering that the buffer
   is ahead of its file, `descend_schematic()` writing and checking, or asking, before it
   leaves the sheet): about three hours with rows, in `src/actions.c` and `src/save.c`.
   Nothing of it is built.
4. **A disk that fills up during a walk.** The walk could keep its own copy of the sheet
   and put it back when the file it reads was cut: about two hours, `quiet_walk_keep` and
   `quiet_walk_back`.
5. **The tick of Results > Annotate stays set after the user's Ctrl-e switched the OP
   annotation off** (older, on both trees; the reader's F7).
6. **After the user's own descend and way back up, `u` no longer undoes the bench's edit**
   (older; issue 1935, Open 2; the reader's F11).
7. **The notice outlives the switch.** With "Save device OP parameters" switched off after
   a netlist without cards, the line still says "Save the sheet … then netlist again"
   until the next netlist is written; under the red of a failed run it reads like that
   run's reason. The other way: the notice goes down when the switch is taken off (no
   cards are wanted any more) and comes back only at a netlist that wanted cards and has
   none. Not built: it needs a call where the switch is committed and the reason dropped
   in core, more than a few lines.
8. **Run Campaign with the reason standing.** Clicked in the Campaign form: the campaign
   runs, the line stands in the session window, the form says nothing about the cards and
   covers nearly all of the line.
