# 2096 — A save asks first when another tab of this xschem saved the file since this tab read it

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-09 fix=taken open=7`

Item A, part 1, of the eleventh round of the batch `doc/claude/left_1915_batch/`: the cards
`two-tabs-on-one-bench-the-tab-that-only-looked-writes-its-older-bench-over-what-the-other-tab-saved`
and `two-tabs-that-both-edited-the-bench-the-later-yes-writes-over-the-other-tabs-saved-edit`,
both answered `ask` by the user on 2026-12-09. The receipt is
`doc/claude/left_1915_batch/receipts/R11-A-fix.md`. The second step of the first card (the way
down of a tab that only carried the bench) is issue 2097; the autosave file after a `No` at a
Quit is issue 2098.

## What a user did and saw

Two tabs of one xschem on one bench each hold a sheet of their own, and a save writes the
sheet of the tab that saves.

**The tab that only looked.** A device deleted on the bench; File > `Open selected schematic
in new window` on a block; in the new tab the way up to the bench (it shows the bench with
its `*`); in the first tab another device deleted and the bench saved. Then the second tab
goes down into the block again, and Ctrl-w there asks `Schematic "tb.sch" has unsaved
changes.` / `Save changes before closing?`. `Yes` wrote the bench as that tab had taken it:
the second device was back on the disk, the first tab read clean, and nothing had said that
the file was saved meanwhile. A saved edit was lost.

**Both tabs edited.** The block's tab goes up, deletes a device on the bench, goes down; its
Ctrl-w asks about the bench and `Yes` saves it. The first tab, still marked, then saved its
own sheet over that save, the device back, with nothing asked.

Why nothing was asked. The one box a save had for a file that changed under it, `Schematic
file: <path>` / `Has been changed since opening.` / `Save anyway?`, compares the file's time
in whole seconds with the time the tab knew. It does not come

- after a way up that takes the file's time anew without reading the file: the way up of a
  level that shares its line of edits with another tab (the close of the block's tab walks
  up to the bench that way), at any pace;
- when the other tab's save and the time the tab knew fall in one second.

Measured on the code before this change (`/home/analog/gbs15/R11/A/logs/t1_today_gui.log`):
with the saves a while apart, the tab that stayed UP on the bench (the card's first road)
and the first tab of the second card were asked `Save anyway?`, a box that does not say who
changed the file; the tab that went down again (the card's second road) was asked nothing;
with both in one second nothing was asked on any road.

## What it does now

**The save asks, at any pace.** When another tab or window of this xschem has saved the file
since this tab read it, a save in this tab first puts up the box `Ask Save` with two buttons:

`Another tab or window of this xschem has saved 'tb.sch' since this tab read it.`
`Save this tab's sheet over it?`
`No leaves the file as it was saved there and this tab's sheet as it is; File > Save as then writes this tab's sheet under another name.`

- `Yes` (the button, or the key `y`) writes this tab's sheet, as the user said; the tab reads
  clean and its next save asks nothing.
- `No` (the button, the key `n`, the Return key, Escape, the box closed by its corner) writes
  nothing. The file is as the other tab saved it, this tab keeps its sheet and its `*`, and
  the door that asked stops: the tab is not closed, xschem does not quit, the way up is not
  made, the sheet is not cleared, the Load form does not come, the editor of `xschem
  edit_file` is not opened. The Command window says `Not saved: another tab or window of
  this xschem has saved 'tb.sch' since this tab read it. The file is as it was saved there,
  and this tab keeps its sheet. To keep both, save this tab's sheet under another name (File
  > Save as).` (Since issue 2197 the note names the tab by its number: `... since tab [4]
  read it ... tab [4] keeps its sheet. To keep both, go to that tab and save its sheet
  under another name (File > Save as).`)
- **Return is `No` in this box, and the default ring is on `No`.** In every other `Ask Save`
  box Return is `Yes`; here a Return pressed afresh after the door's own box wrote this tab's
  sheet over the other tab's save, the box unread. A key that is held is not taken, as in
  every `Ask Save` box (issue 2035).
- The cure the box names holds: File > `Save as` under another name writes this tab's sheet
  there with nothing asked, and the cell stays as the other tab saved it.

Nothing is written before the answer. A save that fails after `Yes` says what it always said
and the question comes again at the next save. The box comes in front of the schematic window
and of the Tip of the day, holds the keyboard, and stands inside the screen with its two
buttons in view at 1366x768 and at 1920x1080; dragged to its least height it keeps its
buttons and cuts its text, as every `Ask Save` box now does (the buttons' row was under the
text and went out of view first).

**At every door whose `Yes` saves**: File > `Save`, Ctrl-s, the toolbar's Save, Ctrl-w and a
tab's close button, the window's close button, File > `Quit Xschem` (each tab is asked about
its own bench, and a `No` here stops the Quit with every tab standing), the way up from a
block (`Save changes to this cell before returning to the upper level?`; after a `No` two
sentences stand in the Command window, `Not saved: ...` and `Not going up: '<cell>' was not
saved, and its unsaved edits are still in the window. Save it under another name (File >
Save as), or go up again and answer No to drop the edits.`), the doors that put another
sheet in the window (File > `Clear Schematic`, File > `Open`), and `xschem edit_file`.

**One question per save.** This question comes whenever the session knows that another tab
saved the file, whatever the file's time says. The older box, `Schematic file: <path>` / `Has
been changed since opening.` / `Save anyway?`, comes only for a change that no tab or window
of this xschem is known to have made (another program, another xschem), and alone.

| road | before | now |
|---|---|---|
| first card, road one (the second tab stays up on the bench), the saves a while apart | `Save anyway?` | this question |
| the same, both in one second | nothing | this question |
| first card, road two (the second tab goes down again), at any pace | nothing | this question |
| first card, road three (no save in the first tab) | nothing | nothing: no tab saved the file |
| second card (both edited), the saves a while apart | `Save anyway?` | this question |
| the same, both in one second | nothing | this question |
| one tab, the file changed by another program | `Save anyway?` | `Save anyway?` |

**The older box, where it still comes.** Two things changed in it, for the same reason (a
`No` must be safe at every door): Escape answers `No` (it did nothing: that box has no
`Cancel`); and its `No` stops File > `Clear Schematic` and File > `Open` too. Those two doors
went on after it: the sheet was cleared with the edit in no file, and the Load form came. Now
the sheet stays with its `*` and its autosave file, as at Ctrl-s, File > `Save`, Ctrl-w and a
Quit, which stopped before. Its words, its buttons and its Return (`Yes`) are as they were.

**The other tab after a `Yes`: one note.** The tab whose save was written over still shows the
sheet it had saved, and it is not marked. Right after the write the Command window says, once
(and the session log holds the same words as a comment): `Saved over what another tab or
window of this xschem had saved in 'tb.sch'. A tab or window that still shows that sheet holds
it in its window alone: closing it, or a Quit, may not ask about it. File > Save as there
keeps it under another name.` No box, nothing brought in front. Not said after a `No`, nor for
a script's save.

**What a tab is told travels with its sheet.** The test rests on what the session itself
knows, not on the file's time: a save that worked tells every other tab that holds the same
file, as the sheet it shows or as a level above it (two spellings of one file are one file,
by issue 2041's test). A tab is told nothing more once it reads the file (an open, File >
`Reload`, a way up that reads the saved cell) or writes it. A sheet that comes back from its
autosave file is still the older sheet and is still asked about: after a way down and up,
after a netlist. A tab that takes its sheet from the file another tab wrote AFTER that tab's
save has the newer sheet and is asked nothing.

**A script and a session with no display are asked nothing.** `xschem save` in a file that is
read as a script, in a session started with `--pipe`, and with no display is as before: the
older box when the file's time differs, else the sheet is written and the command answers 1
(issue 1993's answer: 1 when the file holds the sheet, 0 when the save did not happen).
Typed in the Command window it is a hand's save: it asks, and a `No` answers 0.

**The session log.** A save that was answered `No` (at this question, and at `Save anyway?`)
is written as the comment `# not saved, answered No: xschem save`, so a replay of the log
does not write a file the session left as it was. It used to be the live line `xschem save`.
File > `Clear Schematic` and File > `Open` that were stopped leave a comment too, in place of
the door's own line (which a replay ran: it cleared the sheet the session had kept, or waited
at the Load form): `# not saved, answered No: xschem clear schematic` (or `xschem load`) after
a `No`, Escape or the corner at one of the save's questions; `# declined: ...` after Cancel at
`save file?` (older: that line was live before this issue); `# failed: ...` after a `Yes`
whose write failed.

**Since issue 2453** the box has three answers (Save anyway, Reload from disk, Cancel; `No` above is
Cancel), the older box takes the same keys, a script is refused in place of a box, and a tab with no
unsaved edit reads the other tab's save by itself.

## Limits

- **The other tab after a `Yes` reads as saved, and closing it asks nothing** when it holds no
  edit: its sheet (what it had saved) is then in its window alone. A File > `Quit Xschem`
  pressed elsewhere closes it unasked; its own close asks only after its window has seen
  that the file's time moved (a while after the save, at its next key or pointer move). The
  note above says so; File > `Save as` there keeps the sheet (measured: it writes that tab's
  sheet with nothing asked). A mark on that tab was built and taken out again: with it File
  > `Quit Xschem` answered `Yes` at every box never ended (each `Yes` marked the other tab,
  and Quit looked again). Open 5.
- **Both causes together** (another tab saved the file, then another program wrote it): this
  question alone is asked, and its `Yes` writes over the other program's bytes too; its `No`
  leaves the file as that program wrote it, not "as it was saved there".
- File > `Open recent` and the other doors that load a named file over the window still leave
  their own line in the session log when a `No` or a Cancel stopped them (older; File >
  `Clear Schematic` and File > `Open` leave a comment now).
- **After a `No` under Ctrl-w pressed in a block** (the first card's second road) the tab
  stands on the BENCH: the close had walked up to save it, and stays where it asked. Nothing
  is lost; the user is one level above the block the key was pressed in.
- **Two xschem SESSIONS on one cell** are as issue 1999 left them: this test knows only the
  tabs and windows of one xschem. Between sessions the older box alone stands, with its whole
  seconds (the card `has-been-changed-since-opening-compares-whole-seconds`, left by the user).
- A line typed in the Command window that loads another sheet (`xschem load <file>`) opens it
  beside the sheet, in a new tab or, with the tabs switched off, in a new window: it saves
  nothing and asks nothing, with either box.
- The session log holds no switch of tabs (older): the log of a session that worked in two
  tabs is replayed in one, so its saves are made by the tab in front. A session that ended
  in a `No` replays to the same cell file; one that ended in a `Yes` does not.
- The box and the Command window say `this tab` in a separate window too (the tabs switched
  off).
- With the action log on, the Command window shows the log's own line under the sentence:
  `# not saved, answered No: xschem save`.
- The answer belongs to the window that asked: when another tab came in front while the box
  waited (a script can do that; a hand cannot, the box holds the pointer), a `Yes` writes
  nothing.
- **A question that a `Yes` could not hurt.** Told once, a tab is asked until it reads or
  writes the file, also when its sheet happens to hold everything that was saved (the other
  tab saved with no further edit; both tabs took one sheet and one of them saved it).
- **The older bench in the autosave file.** On the first card's third road (no save in the
  first tab) the second tab's way down still writes the bench as it took it into the autosave
  file. Nothing is lost while the session lives. That is issue 2097.
- **After a `No`** at a Quit, and on the first card's first road at Ctrl-w, Ctrl-s and File >
  `Save`, the tab stands with its sheet and, as before, with no autosave file until its next
  edit or way down. That is issue 2098.
- **Something in hand at Ctrl-s or File > Save** is given up before the question, as before
  every save a hand asks for (issue 2028); a `No` then leaves the sheet without it.
- Only saves of a sheet tell the other tabs (`save_schematic()`). A cell that another tab
  writes by another road (Make schematic from symbol, a copy made in the Library Manager) is
  not told; the older box stands there.

## Open (the user's to decide)

Seven choices of this issue are the user's. Four were taken by the driver on the user's
behalf on 2026-12-09 (delegated) and are BUILT, each can be turned; one is open; two are
built and to confirm.

1. BUILT (delegated): this question comes whenever the session knows another tab saved the
   file, at any pace. The other way: the older box first when the file's time differs, this
   question only where that box does not come.
2. BUILT (delegated): `Save anyway?` answered `No` stops File > `Clear Schematic` and File >
   `Open` too. The other way: those two doors go on after that `No`, as they did.
3. BUILT (delegated): Return answers `No` in this box. The other way: Return answers `Yes`,
   as in every `Ask Save` box.
4. BUILT (delegated): Escape answers `No` in the box `Save anyway?`. The other way: Escape
   does nothing there, as before.
5. OPEN, NOT BUILT (the card `the-other-tab-after-a-yes-reads-as-saved-and-closing-it-asks-
   nothing`; it is the state of issue 2040's open item 3 (b), `rule 2040` in the user's
   queue). `leave` (as now, recommended): the tab whose save was written over reads as saved,
   closing it asks nothing, and one note says so at the `Yes`. `mark`: that tab reads `*` and
   is asked at its close; measured costs: File > `Quit Xschem` answered `Yes` loops unless it
   is cured with it, and a tab that only looked at the bench is asked about changes nobody
   made.
6. BUILT, to confirm: a script, a `--pipe` session and a session with no display are asked
   nothing. The other way: there the save is refused and `xschem save` answers 0.
7. BUILT, to confirm: the session log writes a `No` at `Save anyway?` as a comment too. The
   other way: only this issue's `No`.

## Rows

`tests/headless/test_save_asks_after_another_tabs_save_2096.tcl`, registered on both arms.
R: the first card's three roads. C: the second card. D: every door, `No` and the corner. Y:
`Yes`, the next save, the other tab's next save, the one note at the `Yes` and the other tab
as it then reads (not marked), the cure the note names, `xschem edit_file`, a save that
fails after `Yes`. Q: one bench in two tabs with an edit in each, File > `Quit Xschem`, `Yes`
at every box: xschem ends. U: the undo list after `No`. O: the
saves a while apart: the same question, at File > Save, Ctrl-w, File > Clear Schematic, File >
Open and on road one. X: a change no tab made: the older box, alone, and its `No` at File >
Clear Schematic, File > Open and Ctrl-s. M: a netlist, a way down and up, a reload, the cure
the box names, the other tab's later sheet, two spellings, a third tab that takes the older
sheet (opened on the bench, and from below it), a bench that comes back from the bytes the
tab kept, a tab opened after the save. S: a script's `xschem save` (both arms) and one a hand
types. B: the boxes themselves: this box's buttons, keys (Return, y, Escape, the corner) and
default ring, inside the screen, dragged to its least height; a door's own box and any other
box with two buttons, whose keys are as they were; Escape in `Save anyway?`. L (the action
log open): the log after `No` and after `Yes`, the first replayed, the log of the first
card's second road answered `No`, replayed, and the two doors stopped by `No`, Escape or
Cancel: the comment, no live line, and the log replayed in a fresh xschem ends on the bench
with the edit. With no display the suite runs S1 alone and says
so (`skip:`): the question needs a display.

The join of the eleventh round (items A, C and X; `doc/claude/left_1915_batch/receipts/R11-JOIN-JT.md`)
added B4x and B5q: this box, and the box of a two-tab Quit with issue 2104's line put up by
the Quit itself, on a 1366x768 screen by the pointer at its lower right corner: each comes up
inside the screen by the test that counts the frame (issue 2155), and dragged to its least
height it keeps its buttons whole inside its edge and stays inside.
