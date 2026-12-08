# 1969 — `Run` says when the netlist is older than the saved sheet, and names a block edited in another tab

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=7`

Item N of the seventh round of the batch `doc/claude/left_1915_batch/`: two cards the user
answered on the evening of 2026-12-07, both from the Open list of issue 1950 (Open 1, 2 and
4). Built in three passes (a first cut, a repair pass and a small closing pass after the
second reader, `/home/analog/gbs15/driver/verify7_N.md`). The receipt is
`doc/claude/left_1915_batch/receipts/R7-N-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R7/N/`. The suite is `tests/headless/test_run_says_stale_netlist_1969.tcl`.

## What a user did and saw

In the ASE-L window, with a netlist of the bench written:

1. **The sheet saved after its netlist.** Delete a device on the bench, File > `Save`,
   Simulation > `Run`: the run went ahead on the netlist written before the edit, the deck
   held the deleted device, and nothing was said. (Issue 1950's line of `Run` speaks of
   unsaved edits; once the sheet is saved it goes.)
2. **A block edited in another tab.** The block of the bench open in a second tab, a device
   deleted there and not saved; Simulation > `Run` asked on the bench's tab: `Status:
   Running`, then `Status: Ready`, no line over the status bar and none in the Command
   window.

Both were seen on the code before this change: with the suite's rows W1 and W4, and in the
user's form at 1366x768 (`/home/analog/gbs15/R7/N/reh/logs/today_1366.txt`).

## The user's choices

1. "`Run` says that the netlist is older than the saved sheet. Until the next netlist; the
   product can compare the times of the two files. The run goes ahead."
2. "`Run` says the same line as the netlist. The line that names the sheet edited in another
   tab, in the Command window, and the run goes ahead." (The schematic window's own
   `Netlist` button was offered as another option and was not chosen: it is as it was.)

After the first cut the second reader found the first line said over a netlist that HELD
everything that was saved (edit the bench, `Netlist and Run`, File > `Save`, `Run`). The
ruling that followed: where this session wrote the netlist its own record decides; where it
has no record of the netlist the times of the files are all there is, and the words are
then those of a time comparison.

## What it does now

Each sentence is copied from a run.

**1. The netlist is older than a saved sheet** (`ase::run_stale_saved_why`, asked by
`ase::ui::do_run_existing` through `ase::ui::runsaved_ask`). `Run` goes ahead and says, in
the Command window and over the status bar of the ASE-L window (the user's form at
1366x768, the card's own steps: `Netlist and Run`, Delete on `V4`, File > `Save`, `Run`;
`reh/logs/h1_1366.txt`):

> ase: the netlist is older than the saved sheet 'tb_bandgap.sch': that sheet was edited and
> saved after the netlist was written, and Run simulates the netlist as it was written then.
> To simulate the sheet as saved, press Netlist and Run.

*Where this session wrote the netlist `Run` simulates* (any netlist of ASE-L in this
session, the file still as it was written), the session's own record decides
(`ase::sheet_mark_event`, the editor's event at every change of a sheet's mark of unsaved
edits; `sheet_nl(<netlist file>)`, what was noted when that netlist was written). The
record is kept per netlist file, so each session window's `Run` asks about the netlist it
runs: a netlist written from a second session window between changes nothing (row W6).

- a block or a symbol that a tab or window of this session saved after that netlist: said (a
  netlist reads every block from its saved file);
- the bench's own sheet: said when it was edited after the netlist and saved by this session
  since: it held no unsaved edit when the netlist was written, or (it held one, and) it was
  edited AGAIN after the netlist: edit, netlist, another edit, File > `Save`, `Run` says the
  line (row S7). The second edit is told from the sheet's autosave file, which every edit
  rewrites;
- **not said** when the bench held unsaved edits when its netlist was written and was not
  edited again: that netlist was written from the window and holds them, so a File > `Save`
  after it brings no line
  (edit, `Netlist and Run`, File > `Save`, `Run`: no line; row W5 and, in the user's form,
  `reh/logs/h1_1366.txt` steps S5 and S6: `Status: Ready`, nothing over the bar, the deck and
  the saved sheet both hold `V4`).

*Where this session has no record of the netlist* (a netlist of an earlier session; a
netlist file changed since it was written), and for a block's file that changed with no save
of this session (another program: a checkout, a copy, a `touch`), the times of the two files
are all there is, and the sentence says only that:

> ase: the netlist is older than the file of the sheet 'tb.sch': that file changed on disk
> after the netlist was written, and Run simulates the netlist as it was written. Netlist and
> Run takes the file in as it is now.

*What is compared there:* the time of the netlist file `Run` simulates (`<cell>.spice` in the
run directory) against the time of the file of every sheet and symbol the netlist names as
its source (its `sch_path:` and `sym_path:` comment lines, `ase::netlist_sheets`).

*Where it is not said:*

- the netlist was written from the bench with its unsaved edits, and the bench was saved
  after it (above);
- the bench's own file was changed by another program while this session's netlist stands
  (the netlist is of the window, not of the file);
- by times: two files of the same second; a time later than the clock reads now;
- the netlist does not name the design's own file as its source; there is no netlist file.

*Several newer files:* the one changed last is named. The line over the status bar counts
the others (`... 'blk.sym' (and 2 more, named in the Command window): ...`); the Command
window's sentence ends with them: `Also newer than the netlist: 'blk.sch', 'tb.sch'.` (up to
eight names, then a count; with more than eight the line over the bar says `(and 11 more:
the Command window names 8 of them)`).

*How long it stands.* Until the next netlist ASE-L writes into the run directory: Simulation
> Netlist > `Recreate` and `Netlist and Run` take it down (rows W2, S4; the user's form). The
schematic window's own `Netlist` entry does NOT: in the user's settings it writes another
file (`~/.xschem/simulations/<cell>.spice`) and leaves the run directory's netlist as it was
(the second reader's measurement).

**2. A block edited in another tab or window** (`ase::run_elsewhere_why`, asked by
`ase::ui::runstale_ask`). `Run` goes ahead and says, in the Command window and over the
status bar:

> ase: 'bandgap.sch' has unsaved edits in another tab or window that the netlist does not
> hold: Run simulates the netlist as it was written last, without them. To simulate with
> them, save that sheet in its own tab (File > Save) and press Netlist and Run.

Only a sheet the netlist was made from is named, and only a sheet below the design. The
other tab keeps its edit and its `*`. The line goes at File > `Save` in that tab, with the
ASE-L window not touched (row W4).

**The order at `Run`, one sentence at a time:**

1. a block with unsaved edits on the way down in the bench's own window (issue 1950);
2. a block with unsaved edits in another tab or window (this issue);
3. the bench edited since its netlist and not saved (issue 1950);
4. the netlist older than a saved sheet (this issue).

A line about unsaved edits still goes at File > `Save`, as the user confirmed for issue
1950; the next `Run` then says sentence 4 (row W3). Only a `Run` puts sentence 4 up.

## Limits

- The session's record of a save needs a display (the engine tells Tcl of a change of a
  sheet's mark only with one). With no display only the times are asked.
- With the autosave off (`autosave_backup 0`) a second edit after a netlist written from an
  edited bench cannot be told: edit, netlist, another edit, File > Save, `Run`: nothing.
- Netlist, an edit, `u` back to the netlisted sheet, File > `Save`, `Run`: the line is said
  (`that sheet was edited and saved after the netlist was written`), over a netlist that
  equals a new one: the editor's mark stays on after `u` (the second reader's P3).
- A save that leaves the file's time and size as they were (the same second, the same size)
  is not seen as a save.
- With blocks edited in two other tabs, one is named; the other once the first is saved.
- The bench itself open a second time with unsaved edits in the other copy is not named.
- A file the netlist does not name with a `sch_path:` or `sym_path:` line (an included model
  or subcircuit file) is not asked.
- A run directory on a file system whose clock differs from this machine's can make the time
  comparison wrong by that difference (the second reader's L6; not probed).
- A campaign's points and `Re-run Point` do not ask these questions.

## Open

1. After the cures in turn the bar can be empty over a netlist that is older than saved
   files: a block edited in another tab + the bench edited: `Run` names the block; File >
   Save there: the line becomes the bench's sentence; File > Save on the bench: no line,
   until the next `Run` says sentence 4 (the second reader's L3, `p1.log` E1 to E4, the
   user's form `n5_1366.txt` C7). Built so because "gone at a save" was confirmed. Should
   the line change to sentence 4 at the save instead?
2. A netlist written from a SECOND ASE-L session window on the same bench leaves the first
   window's line up until that window's status next changes. Older: the same with issue
   1950's sentence on the tree before this round (the second reader's `p3_gopw.log`).
3. The sentence about a block in another tab stands over the status bar as well as in the
   Command window; the card named the Command window.
4. Should the schematic window's own `Netlist` button name a block edited in another tab
   (the option `both` of the card, not chosen)?
5. Should the sentence give the two times?
6. Should a save of the same second be named after all?
7. With no record (an earlier session's netlist) the bench's own file newer than the netlist
   is said in the words of a time comparison, though that netlist may hold it. Say nothing
   there instead?
