# 2040 — Two tabs of one xschem on one bench: a tab's way back up looks at the file, shows its own bench, and says so

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=5`

Item E of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`two-tabs-of-one-xschem-still-take-over-each-others-edits-where-two-sessions-no-longer-do`,
answered by the user on 2026-12-08 with `tabs` ("Give two tabs of one xschem what two sessions
now have: a tab's way up looks at the file and shows its own bench, and says so"). Receipt:
`doc/claude/left_1915_batch/receipts/R10-E-fix.md`. It stands on issue 1999, which did this
for two xschem sessions and left two tabs of one xschem as they were.

## What a designer did and saw

One xschem, the tabbed interface. In the first tab a device is deleted on the bench, and the
tab goes down into a block. The same bench is opened in a second tab (the box `Already open`
warns, `OK`), and another device is deleted there. The two tabs write ONE autosave file beside
the bench (`<cell>~.sch`), the later edit over the earlier. Then, measured on a display on the
code before this change:

- Ctrl-e in the first tab: the bench came back with the SECOND tab's edit and without the
  first tab's own, marked as the first tab's unsaved work, with nothing said.
- The second tab SAVED the bench (a save removes the autosave file): the first tab's Ctrl-e
  showed the cell as the second tab saved it, with no mark and nothing said; its own edit
  was gone. From inside its block the first tab counted nothing, and File > `Quit Xschem`
  asked nothing about its bench.
- The second tab was CLOSED with `OK` at `UNSAVED data: want to exit?`: its file stayed (the
  first tab was said to rely on it), and the first tab's Ctrl-e showed the sheet that had
  just been thrown away as its own.

Why: the first tab knew the bench's file by a note of what the file was when it went down,
and every write a tab of the same xschem made to that file renewed the note ("the file is
this session's, whichever tab wrote it last"); a removal a tab of the same xschem made threw
the note away, with the bytes the first tab had kept of its bench.

## What it does now

The note of a level above now also says what ANOTHER tab or window of this xschem did to the
file since this tab went down: wrote a sheet of its own into it, or removed it. A tab's way
back up then does what the way up beside another xschem session does (issue 1999): the file,
where there is one, is left exactly as it is, and the tab shows its OWN bench, as it left it,
from the bytes it kept at the way down, with its `*`, one sentence in the Command window and a
short form on the status line. No box.

1. The other tab WROTE the file (it edited the bench, or went down from it):

   > Going up: the autosave file of 'tb.sch' (tb~.sch) is no longer the file this tab wrote when it went down: another tab or window of this xschem has written it since, and that tab's sheet is in it. That file was left as it is. This tab shows 'tb.sch' with its own unsaved edits, as it left them; they are in no file now. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either save in the other tab and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. While the other tab is open, a save here removes that autosave file and an edit here is written over it.

   Status line: `See the Command window: 'tb.sch' shows this tab's own edits; its autosave file is another tab's.`

2. The other tab REMOVED the file (it saved the bench; or it was closed and its edit thrown
   away, which now takes its own file with it):

   > Going up: the autosave file of 'tb.sch' (tb~.sch) is gone: another tab or window of this xschem has removed it, by a save there or when its own edits were thrown away. This tab shows 'tb.sch' with its own unsaved edits, as it left them, from the copy it kept; they are in no file now. File > Save writes them into the cell (it asks first when the cell on the disk has changed since this tab read it); File > Reload gives them up and shows the cell as it is on the disk.

   Status line: `See the Command window: 'tb.sch' shows this tab's own edits; its autosave file is gone.`

From there:

- The next way down from that bench, with no edit in between and the other tab still on it, is
  refused in issue 1992's words about the other tab (`Not going down: save in the other tab
  and Reload here, or close it and Save here.`); nothing is written over the other tab's file.
- Both cures of the first sentence, followed: File > `Save` in the other tab and File >
  `Reload` here shows the cell as the other tab saved it; the other tab closed without saving
  and File > `Save` here writes this tab's sheet into the cell, with nothing asked.
- After the other tab's save, File > `Save` here asks first (`Has been changed since opening.`
  / `Save anyway?`): `No` leaves the cell as the other tab saved it, `Yes` writes this tab's
  sheet. The question holds after another way down and up from that bench too: the way up of
  a level of the tab's own keeps the cell file's time as the tab knew it when it went down
  (it took the time of that moment, and the save then wrote over the other tab's cell with
  nothing asked; the same with another xschem session, issue 1999).
  Since issue 2096 a hand reads the question about the other tab's save in that box's place
  (`Another tab or window of this xschem has saved ...`), at any pace; its `No` and `Yes` do the
  same.
- From inside its block the tab now counts such a bench (its file removed by another tab, its
  bytes held): File > `Quit Xschem`, Ctrl-w, the close button and a tab's close ask about it
  before anything is closed, as they do when another xschem session removed the file (issue
  1999). Before, nothing was asked and the bench's edit went with the tab. Quit's `Yes` for
  that bench walks up, shows the tab's bench and saves it, and that save asks first too:
  `No` there stops the Quit with nothing closed, `Yes` writes the tab's sheet into the cell.
- A tab that is closed with its edit thrown away, or that saves under another name, removes
  its own autosave file also while another tab is below that bench: that tab no longer
  relies on a file that holds another tab's sheet. (Before, the file stayed and the other
  tab's way up read it.)
- Both tabs a level down, each with its own edit of the bench: each comes back to its own
  bench; the one whose file it is, with nothing said.

**What is as before.** One tab alone on a bench: no new question, no new sentence, no new
file.

ONE LINE OF EDITS IN TWO TABS is as before too. A tab that a door opens beside a sheet (File >
`Open selected schematic in new window`, the Descend form's `New tab`) takes the bench with
its unsaved edits along, as the level above its block; it starts from the first tab's very
sheet and holds nothing of its own there. For such a pair the sheets, the counts and the
questions are as before: when the first tab edits the bench again, the block's tab comes up
to the bench as the first tab has it; when the first tab saves the bench, the block's tab
counts nothing, is asked nothing at Quit and comes up to the saved cell; when the first tab
saves the bench and then edits it again, the block's tab comes up to the bench as the first
tab has it then. Ctrl-w in the block's tab asks nothing there and closes the tab, the bench
staying with the first tab, its `*` and its autosave file (issue 2077 of this round; this
issue's row D5 expected one question and a `Yes` that saved that bench, and was turned at
the join).
The same the other way round (the tab made from inside a block goes up to the bench, edits
it, saves it, edits it again: the first tab's way up reads the file or the saved cell). Only
when the block's tab makes an edit of ITS OWN on the bench and goes down again does it hold
a bench of its own, and then it is treated as above.

What is new for such a pair is ONE sentence. Where the bench comes back with edits that the
other tab made to it since this tab went down (its autosave file no longer holds the bytes
this tab left), the way up says so, in the Command window and, short, on the status line:

> Going up: 'tb.sch' comes back with the edits that another tab or window of this xschem has made to it since this tab went down.

Status line: `See the Command window: 'tb.sch' comes back with another tab's edits.`

It is said whether those edits were kept or thrown away in the other tab: an edit made in the
door's tab and thrown away at that tab's close (its autosave file stays while the first tab
relies on it) still comes back in the first tab, as before, and is now said. A tab that only
wrote the same sheet again is said nothing.

**The door into a new tab is refused where the way down is.** After a way up that showed a
tab's own bench beside another tab's file, File > `Open selected schematic in new window`
(and the Descend form's `New tab` and `New window`, which the Cadence-style Ctrl-Shift-x
runs) on a block of that bench is refused with the way down's sentence, before anything is
written or opened; it used to write this tab's
sheet over the other tab's autosave file with nothing said:

> Open in new window: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) holds the edits of another tab or window of this session on the same sheet. Two tabs on one sheet do not keep their unsaved edits apart, and only one of them can keep the sheet: either save in the other tab and take its sheet here (File > Reload, which gives up this tab's edits), or close the other tab without saving and then File > Save here. A save here while the other tab is open removes that autosave file, and the other tab's edits are then in its window only. Nothing was changed.

(That is the File menu's entry. At the Descend form's doors the sentence begins `Descend:`,
the form's own first word, since the join of this round with issue 2075; row T3c.)

Two tabs that both SHOW the bench (neither below it) still write one autosave file in turn.
What File > `Save` removes is not changed (the card
`file-save-removes-the-cells-autosave-file-whoever-wrote-it` was left by the user).

## How the record tells a tab from another session

Issue 1999's record of a level above (`level_backup_note()`: device, inode, size, time of the
autosave file, and its bytes) stays as it is; no second identity. One field is new,
`sch_backup_tab[]`: `backup_note_identity()` sets it to 1 when another tab of this process
writes that file with bytes that are not the bytes this tab kept, and
`level_backup_removed_here()` sets it to 2 (and no longer throws the bytes away) when another
tab of this process removes the file. `level_backup_replaced()` answers "not to be taken" for
1; `level_backup_return()` chooses the words by it. A file that is none of these (not the one
noted, with no word from a tab of this process) is another session's, as before.

The value 3 marks one line of edits in two tabs, which stays as it was: a level copied into
a door's new tab (`level_backup_copy_to()`), a level left by a tab whose sheet was taken from
another tab's file with no edit of its own since (`xctx->backup_shared`, set in
`load_backup_as_1()`, taken off by `write_backup()`, kept by `write_backup_leaving()`), and
the level of a tab whose very sheet another tab has just read from the file
(`level_backup_taken()`). For 3 a write renews the note and a removal voids it, as before.

## Limits

- Two tabs on one bench still write ONE autosave file. After a way up that shows a tab's own
  bench, an edit in that tab is written over the other tab's file and a save there removes
  it (the sentence says so); the other tab then gets the same treatment at its own way up,
  if it is below the bench, and keeps its sheet on screen if it shows it.
- A walk of the product from a second tab (the hierarchy traversal, the two `Create ... .save
  file` entries, ASE-L's netlist) is not refused beside another tab's file: its write puts
  that tab's sheet into the shared file, as before. The tab below is told at its way up.
- A level that shared its line of edits with a door's tab stays shared after that tab is
  closed: a THIRD tab that then opens the cell and edits it is read by the first tab's way
  up as before this issue (its sheet shown as the first tab's, nothing said).
- In one line of edits the later tab's edits come back with the bench in the other tab, also
  after the later tab was closed with its edits thrown away (its file stays while the other
  tab relies on it), as before; the one sentence says that they are another tab's (Open 3).
- That sentence is said once, at the first way up that meets the other tab's edits, and that
  way up can be a tool's own trip (ASE-L's netlist from inside the block goes up to the
  bench and comes back down), after which the user's own Ctrl-e says nothing more: the
  trip's way down noted the bench anew.
- ASE-L's refusal of its trip with the autosave off says of a bench that the tab holds in its
  own bytes: `... Nothing was changed: that sheet's edits are held by this window (its
  autosave file is another tab's, or gone), and your own way up shows them.`
- The door into a new tab is refused beside another tab's file only where its write would go
  over that file. Where the file cannot be written the door is as before (item T's corner).
  The Cadence-style Ctrl-Shift-N (the block read-only in a new window, opened by the engine
  itself) writes no autosave file and is not refused: the other tab's file stays.
- A second tab that opened the cell and edited it to the very bytes the first tab left is
  not told apart from the first tab's own sheet (nothing is said, nothing differs).
- With the autosave switched OFF at the way down no file is written; the bytes kept are the
  file's as it stood, which may be another tab's write of a moment before (two tabs both
  showing the bench).
- File > `Quit Xschem` with one tab below the bench and another showing it, each with an edit
  of its own: both benches are asked about. `Yes` for both: the second save asks `Has been
  changed since opening. Save anyway?`, and `Yes` there keeps the sheet saved last (before,
  the first `Yes` saved the OTHER tab's sheet, with nothing said). `No` for the tab below
  and `Yes` for the other: two questions, and the cell holds the other tab's bench; the `No`
  is not asked again after the other tab's save removed the file, in whichever order the
  two tabs made their edits and with the autosave on or off in the other tab (what the tab
  holds is what it held at its `No`: a mark of its file and a mark of the bytes it kept with
  the same sum are the same answer). A sheet above whose file was really written after its
  `No` is asked about again, as before (issue 1998).
  Since issue 2096 the second save of such a Quit, pressed by hand, asks the question about
  the other tab's save in place of `Save anyway?`.
- The two questions of such a Quit read the same (`Schematic "tb.sch" has unsaved changes.`):
  the tab in front is the only hint, and for the tab below that is its block.
- After a Quit that stopped at `Save anyway?` answered `No`, the tab stands on its bench with
  its edit and no autosave file beside the cell until its next edit or way down (issue
  1999's way up from the kept bytes writes nothing: "they are in no file now"; as before for
  two xschem sessions and for two spellings).
- ONE TAB ALONE, ONE CORNER: when the cell's file was changed on the disk by something else
  while the tab was in a block below it, or before it went down (after the tab read it),
  File > `Save` after the way up now asks `Has been changed since opening. Save anyway?`
  (it used to write over the changed cell unasked). With the cell not touched nothing is
  asked, as before.
- After such a way up the bench's undo list is empty: `u` changes nothing there (issue 1999's
  Limit: issue 2008 gives a list back only with the file it noted).
- No bytes are kept for a level whose file the tab could not vouch for at the way down; when
  another tab then wrote the file, the bench is shown as saved and the sentence says that
  the edits are gone.
- The sentence is on the status line and in the Command window (issue 1999's Limit on where
  they are at the user's saved window size holds here too).
- With the tabbed interface off (separate windows) all of this holds the same, and the
  sentences still say `tab` for the other window, as issue 1992's refusal does.
- A sheet that is CLEARED in a tab (its buffer thrown away as a whole) removes the autosave
  file it wrote last without asking who relies on it (`drop_owned_backup()`, older). A tab
  below that holds a bench of its own keeps its bytes since this issue; a tab that shares
  its line of edits with the clearing tab loses the note, as before.

## Open (the user's to decide)

1. From inside its block a tab is now asked about a bench whose file ANOTHER TAB removed by a
   save (built: the tab's edit is unsaved and held). The card `second-tab-through-a-linked-folder-…`
   (issue 2041) read "nothing is asked there, as with one spelling": that held while a tab's
   save threw the other tab's edit away. The alternative: nothing is asked and the edit goes
   with the tab at Quit (the way up would still show it).
2. A tab closed with its edit thrown away now removes its own autosave file while another tab
   is below that bench (built). The alternative: the file stays until the other tab comes up,
   and that tab's way up leaves it too; it is then offered at the next open of the bench.
3. A tab that a door opened beside the bench, or that took the first tab's sheet from the
   file, is one line of edits with it (built). It has two consequences, and the choice is
   between them. (a) As built: an edit made in the door's tab shows in the first tab at its
   way up as its own, also when the designer threw it away at the door's tab's close; one
   sentence now says that the bench comes back with another tab's edits. (b) The other way,
   "every tab keeps what it left, a door's tab too": a save in one tab leaves the other tab
   of the pair asked at Quit about a bench that is saved already, and `Yes`, `Yes` there
   writes an older copy of the bench over the saved cell.
4. The walks from a second tab (Limits) stay as they are; refusing them beside another tab's
   file is not built.
5. File > `Save` after ANY way up to a level the tab left with an edit of its own asks when the
   cell's file was changed on the disk while the tab was below (built: one tab alone too,
   Limits). The alternative: the question only where the way up showed the tab's own bench
   from its bytes, and lost again by the next way down and up.

## Suite

`tests/headless/test_tab_way_up_shows_own_bench_2040.tcl` (the display arm: two tabs need a
display). The rows of two tabs in `tests/headless/test_level_file_of_another_session_1999.tcl`
(O7, O10, O10b, R2, R4) and row G2 of
`tests/headless/test_discard_removes_autosave_1980.tcl` say what two tabs do now.
