# 1999 — Two xschem on one bench: the way back up, Quit's `Yes` and a close look at the file of the level above

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=7`

Item E of the ninth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on the morning of 2026-12-08 with `repair`:
`quit-yes-for-the-bench-from-inside-a-block-saves-another-sessions-sheet-over-your-edit` ("The
way back up and Quit's `Yes` for a level above look at the file before they take it, and say
so when it is no longer this window's") and
`close-inside-a-block-removes-another-sessions-file-of-the-bench-above` ("The close looks at
the file of each level above as it now does at the sheet on screen"). Receipt:
`doc/claude/left_1915_batch/receipts/R9-E-fix.md`.

## What a designer did and saw

Two xschem are open on one bench. Both write the same autosave file beside it (`<cell>~.sch`).

In this window a device is deleted on the bench, and the window goes down into a block. In the
other xschem another device is deleted on the bench: its sheet goes into the bench's autosave
file, in place of this window's. Then, in this window (all measured with a real second xschem,
still running, on the code before this change):

- Ctrl-e: the bench came back with the OTHER session's edit and without this window's own (the
  deleted device was back, the other one gone), marked as this window's unsaved work.
- File > `Quit Xschem` or Ctrl-w from inside the block, `Yes` for the bench: that sheet was
  saved. The cell on the disk held the other session's edit and not this window's, with
  nothing said.
- `No` for the bench at Quit or Ctrl-w, or a tab closed from inside the block with `OK` at
  `UNSAVED data: want to exit?`: the bench's autosave file was removed, with the other
  session's edits in it.
- ASE-L's netlist from inside the block read the other session's bench.
- When the other session SAVED the bench instead (its save removes the autosave file), this
  window's way up read the cell as that session saved it: its own edit gone, nothing said.
- With one xschem: the bench's autosave file made unreadable while the window was in the
  block: the bench came back EMPTY, with its `*`.

A level above the sheet on screen had a mark ("its unsaved edits are in a file this window
wrote") and no note of what that file was; and the sheet itself was in nothing but that file.

## What it does now

Where the way down marks the level it leaves, it now also notes what the level's autosave file
is (device, inode, size, time: what issue 1980 notes for the sheet on screen) and keeps the
file's bytes in memory.

**The way back up looks at the file first.** A file that is still the one noted and can be
read is read, as before. Otherwise the file, where there is one, is left exactly as it is, and
the window shows its OWN bench, as it left it, from the bytes it kept: with its `*`, and with
one sentence in the Command window and a short form on the status line. No box is put up and
nothing takes the keyboard; a script's way up says what a hand's way up says. The bytes go
through a file of the session's temporary folder; nothing is made beside the cell. Three
cases:

1. The file was written by something else since this window went down (another xschem on the
   bench):

   > Going up: the autosave file of 'tb.sch' (tb~.sch) is no longer the file this window wrote when it went down: something else has written it since, most likely another xschem session that is editing this cell, and then that session's unsaved edits are in it. That file was left as it is. This window shows 'tb.sch' with its own unsaved edits, as it left them; they are in no file now. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' edits in the file. Either save in the other session and take its sheet here (File > Reload, which gives up this window's edits), or close the other session without saving and then File > Save here. While the other session is open, a save here removes its autosave file and an edit here is written over it.

   Status line: `'tb.sch' shows this window's own edits; its autosave file is not this window's (see the Command window).`

2. The file is gone and this xschem did not remove it (another xschem saved the bench or
   closed it; a file removed by hand):

   > Going up: the autosave file of 'tb.sch' (tb~.sch) is gone, and this xschem did not remove it: most likely another xschem session that has this cell open has saved it or closed it. This window shows 'tb.sch' with its own unsaved edits, as it left them, from the copy it kept; they are in no file now. File > Save writes them into the cell (it asks first when the cell on the disk has changed since this window read it); File > Reload gives them up and shows the cell as it is on the disk.

   Status line: `'tb.sch' shows this window's own edits; its autosave file is gone (see the Command window).`

3. The file is this window's own and cannot be read:

   > Going up: the autosave file of 'tb.sch' (tb~.sch) could not be read. This window shows 'tb.sch' with its own unsaved edits, as it left them, from the copy it kept; they are in no file now. File > Save writes them into the cell (it asks first when the cell on the disk has changed since this window read it); File > Reload gives them up and shows the cell as it is on the disk.

   Status line: `'tb.sch' shows this window's own edits; its autosave file cannot be read (see the Command window).`

From there:

- Beside another session's file (case 1) nothing of this window is written over it unasked.
  The user's own way down is refused by issue 1951's rule (`Not going down: save the other
  session and Reload here, or close it and Save here.`), and so are the product's walks that
  leave the sheet (the hierarchy traversal, Simulation > Graphs > `Create device OP .save
  file`, SKY130 > `Create FET .save file`, the device OP cards of ASE-L's netlist) and the
  doors into a new tab or window (Alt-e), in the way down's words:

  > This command: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) is not this session's: another xschem session is editing this cell and has unsaved edits of its own. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' edits in the file. Either save in the other session and take its sheet here (File > Reload, which gives up this window's edits), or close the other session without saving and then File > Save here. A save here while the other session is open removes its autosave file, and its edits are then in no file. Nothing was changed.

- File > `Reload` answered `Yes` gives the cell as it is on the disk and leaves the other
  session's file.
- File > `Save` saves this window's sheet. When the cell on the disk is no longer the one this
  window read (the other session has saved it), the save asks first (`Has been changed since
  opening. Save anyway?`): the way up keeps the cell file's time as this window knew it.

**Quit's and Ctrl-w's `Yes` for the bench**, from inside the block: the walk goes up as above,
and the cell on the disk then holds this window's edit. The other session, if it is inside a
block too, comes back up to its OWN bench with its `*` (case 2: this window's save removed the
file), and its save asks first.

**The `No` face.** `No` for the bench at Quit or Ctrl-w from inside the block, and the `OK` of
a close's question: this window's edits of the bench are dropped, as answered; the autosave
file with the other session's sheet stays, byte for byte.

**ASE-L's trip** from inside the block (the road of its netlist) reads this window's own
bench. Its way home is asked as the user's own way down is (issue 1957) and is not made: the
window is left on the bench, with its edit and its mark, and ASE-L says why.

**When the bytes cannot be read back** (the temporary folder takes no file), the bench is
shown as saved, the bytes stay with this window, and the sentence says how to get them:

> Going up: the autosave file of 'tb.sch' (tb~.sch) is no longer the file this window wrote when it went down: something else has written it since, most likely another xschem session that is editing this cell, and then that session's unsaved edits are in it. That file was left as it is. This window's unsaved edits of 'tb.sch' are in a copy it kept, and that copy could not be read back through the temporary folder (/tmp): the sheet is shown as saved, without them. This window still holds them until it goes down from this sheet again or is closed: type  xschem backup held <file>  in the Command window to write them into a new file of that name, which File > Open then shows.

Status line: `'tb.sch' is shown as saved: this window's unsaved edits of it are not on the sheet (see the Command window).`

A Quit or Ctrl-w that was answered `Yes` for that bench stops there, on the bench, with that
sentence in the alert a stopped close uses, headed `Quit stopped.` (or `Close stopped.`):
there is nothing to save, and xschem does not end over it.

**A close from inside the block when the bench's file is gone** (another xschem saved the
bench, or its Quit was answered `Yes`, while this window was in the block). The window holds
its bench's bytes and nothing else of it, and every door that closes counts that bench as a
sheet with unsaved edits and asks about it before anything is closed:

- File > `Quit Xschem`, the close button of the last window and Ctrl-w ask, from inside the
  block, `Schematic "tb.sch" has unsaved changes.` / `Save changes before quitting?` (Ctrl-w:
  `before closing?`). `Cancel` leaves the window in the block and the bench's edit held.
  `No` drops the edit; the cell on the disk stays as the other session saved it. `Yes` walks
  up, which shows this window's bench from the bytes, and saves it; since the cell on the
  disk is the other session's, the save asks first (`Has been changed since opening.` /
  `Save anyway?`; that box has `Yes` and `No`, no `Cancel`): `Yes` there writes this
  window's sheet into the cell; `No` there, or the box closed at its corner, STOPS the Quit
  with nothing closed, the window on the bench with its edit and its `*`, the cell as the
  other session saved it.
- A tab's own close (File > `Close schematic` with another tab open) and a separate window's
  close button ask `tb.sch: UNSAVED data: want to exit?`, as they ask about any edited sheet
  above: `Cancel` leaves the tab as it was, `OK` closes it and the edit goes, as answered.
- Quit pressed in another tab asks about that bench too.

A file this xschem removed itself (a save in another tab, a discard) does not count: that
edit is saved or thrown away already, and nothing is asked about it, as before.

**One xschem with two tabs is as before**: a second tab that writes the bench's file keeps it
this session's (the first tab's way up reads it), and a second tab that saves the bench removes
the file itself, so the first tab's way up reads the saved cell, with nothing said. With nobody
else on the bench there is no new question, no new sentence and no file left.

**The walks ask about another session's file only.** The question a walk and a door into a
new tab ask before they write (`xschem backup foreign`) reads and writes nothing. A file that
another tab or window of this same xschem holds is not another session's: from a second tab
on the same bench the traversal, the two `Create ... .save file` entries, ASE-L's netlist and
Alt-e do what they did before this issue (the walk's own write puts that tab's sheet into
the file the two tabs share; where the file is read-only the walk is refused in its own
words, `... has unsaved edits, and the autosave backup is off or its file does not hold these
edits. ... Save the sheet first (File > Save), then run it again.`). The user's own way down
from such a tab is refused in words about the other tab (issue 1992).

## Limits

- The close from inside the block asks about a bench whose file is gone only while this
  window holds the bench's bytes. A level whose file this window could not vouch for at the
  way down has none (below), and is not asked about, as before.
- Ctrl-w from inside the block now asks about such a bench BEFORE it walks up, as Quit does
  (it used to ask on the bench, after the walk, and a `Cancel` there left the window on the
  bench).
- At Quit's look again (issue 1998): a bench above answered `No` whose autosave file goes, or
  comes, before the look again is asked about a second time, with the plain sentence
  (`has unsaved changes.`): the sheet itself did not change.
- After a way up that shows the bench from the kept bytes because the file was another
  session's or gone, the bench's undo list is empty (issue 2008 gives a list back only with
  the file it noted): `u` does nothing there. After a file that could not be read the list
  is back, and `u` undoes the last edit of the bench.
- ASE-L's questions about sheets with unsaved edits above or in other tabs (`xschem get
  unsaved_levels`, `xschem get unsaved_elsewhere`) name such a bench too. With the autosave
  OFF its trip to the design from inside the block is refused for it (before, the trip was
  made and the bench came back as the other session saved it, with nothing asked):

  > ase: 'tb.sch', a sheet above this one, has unsaved edits and the autosave backup is off. Netlisting the design from here goes up through that sheet and comes back down, and ASE-L makes that trip only with the autosave on. Switch the autosave on again, then press this again (type: set autosave_backup 1 in the Command window). Nothing was changed: that sheet's autosave file is gone (most likely another xschem saved the cell or closed it), its edits are held by this window, and your own way up shows them.

  The cure it names, followed: the trip is made, shows the bench with the edit, comes back
  into the block and writes the bench's autosave file anew. Driven through
  `ase::with_design_current`, not through the session window's buttons.
- ONE XSCHEM, THE SAME BENCH UNDER TWO SPELLINGS OF ITS PATH. "Removed by this xschem" is
  told by the path as it is spelled. The bench edited in the first tab and left for its
  block; the same bench opened in a second tab through a LINKED folder (another spelling of
  the same file), edited and saved there: that save removes the autosave file under the other
  spelling, so the first tab is not told. From inside its block the first tab then counts
  its bench, Quit asks about it, and `Yes` followed by `Yes` at `Save anyway?` writes the
  first tab's bench over what the second tab saved. Before this issue nothing was counted
  and nothing asked, and the cell stayed as the second tab saved it. With one spelling
  nothing is asked, as before. Open 7.
- After such a way up this window's edits of the bench are on the screen and in no file,
  until its next edit or save: a crash in between loses them. Beside another session's file
  an edit there is written over that file, and a save there removes it (both older: two
  sessions write one file); the sentence says so.
- The bare commands a script can type from a bench that came back beside another session's
  file (`xschem descend 1 2` or `1 6` and `xschem go_back 2`; `op_annot::_descend_to` called
  alone) ask nobody: they come back with the cell as saved, and the `*` stays on. The user's
  own way down, the product's walks and ASE-L's way home are refused there instead.
- Two tabs of one xschem on one bench still write one autosave file in turn: a walk from the
  second tab is not refused, and its write puts that tab's sheet over the first tab's (as
  before; only another session's file stops a walk).
- There is no second look between the look at the file and its read: a file replaced in
  that moment is read as this window's, as before.
- Where the system gives no time below the second, a file another session rewrote in place
  within the same second and to the same size is not told apart (issue 1980's limit).
- Whose the file is cannot be known: the words are "something else has written it since, most
  likely another xschem session".
- No bytes are kept for a level whose file this window could not vouch for at the way down.
  Such a level comes back as it always did (an unreadable file: an empty sheet with its `*`).
  A level left with the autosave switched off, whose file another session had replaced before
  the way down, has no bytes either: its way up shows the cell as saved and says that the
  edits are gone (it used to show the other session's sheet).
- Bytes that could not be read back stay with the window until it goes down from that sheet
  again or the tab is closed; `xschem backup held <file>` writes them into a NEW file (a name
  that is there already is not written, and it says so; no link is followed), and only while
  the sheet they are of is the one on screen (after File > Open of another cell in the tab it
  names that sheet and writes nothing, until the sheet is opened in the tab again). Nothing
  else reads them.
- The sentence is on the status line and in the Command window. At the user's saved window
  size the status line is below the screen's edge, and the Command window can be behind
  (the card `status-line-below-the-screen-edge-at-the-saved-window-size`, left by the user).
  In a narrow window the status line cuts the short form's end: where its label is 677 px
  wide the short form needs 729 px, and what is cut is `(see the Command window)` (at the
  user's window size, 874 px, it is whole).
- The way back up from an embedded symbol is not looked at (it reads the cell from the disk,
  as before).
- At Quit answered `Yes` the sentence of the way up goes to the Command window, which closes
  with xschem; the save has done what was answered. See Open 3.
- The bytes are kept in memory, one copy of the autosave file for each level above that holds
  unsaved edits, until the way back up or the close.

## Open (the user's to decide)

1. Quit, the close button, Ctrl-w and a tab's close from inside the block when the bench's
   file is gone: they ask about the bench, counting a level by the bytes this window keeps
   as well as by the file (built). The alternative: they ask nothing and the bench's edit
   goes with the window, as before this issue.
2. What the way up shows when the file is not there to be taken: this window's own bench from
   the kept bytes (built). The alternatives: the cell as saved with a sentence that the edit
   is gone; or a way up that is refused.
3. Quit's `Yes` for such a bench saves this window's edit and ends (built). The alternative:
   Quit stops on the bench, so that the sentence about the other session is read before
   anything is saved.
4. A box of its own for the sentence of the way up (its own window, no focus taken, its text
   replaced at the next way up, gone with its tab, for a way up made by hand only). Not
   built: the sentence goes by the status line and the Command window, as the way down's
   refusal does.
5. A save after such a way up asks `Has been changed since opening. Save anyway?` when the
   cell on the disk is not the one this window read (built; the way up used to take the cell
   file's time of that moment, and the save then asked nothing).
6. With one xschem, a bench whose autosave file was removed by hand, or cannot be read, while
   the window was in the block now comes back with its edits and a sentence (built; it used
   to come back as saved, or empty).

7. One xschem, the bench open in two tabs under two spellings of its path (a linked folder),
   saved in the second tab while the first is inside its block (Limits): the first tab is
   asked about its bench at Quit, and its `Yes`, `Yes` writes over the second tab's save
   (not built). Should the two spellings be told as one file (by device and inode), so that
   nothing is asked there, as with one spelling; or is the question, behind `Save anyway?`,
   right for an edit that is unsaved?

## Suite

`tests/headless/test_level_file_of_another_session_1999.tcl` (both arms; the other xschem is a
real one, still running; the rows of a close's box, of tabs and of what the status line and
the Command window show need a display). Rows J are the close from inside the block when the
bench's file is gone; rows K the removals this xschem makes from Tcl and ASE-L's refusal.
