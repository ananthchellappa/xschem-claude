# 1959 — The close from inside a block asks with the autosave off too, and a newer autosave file of an earlier session is offered on the start line and at File > Open

**STAMP:** `v1 claim=fixed tree=ec5d5d852 stamped=2026-12-07 fix=taken open=11`

Two cards of the decision page of the batch `doc/claude/left_1915_batch/`, answered by the user
on the evening of 2026-12-07 and built in its seventh round (a first cut, a second pass after
the second reader, `/home/analog/gbs15/driver/verify7_F.md`, and a small third one):
`close-inside-block-autosave-off-asks-nothing` (option `ask`; issue 1951, Open 4) and
`newer-autosave-file-not-offered-at-open` (option `offer`; issue 1951, Open 9).
Receipt: `doc/claude/left_1915_batch/receipts/R7-F-fix.md`.
Suite: `tests/headless/test_file_doors_ask_1959.tcl` (registered, both arms).

## 1. The close from inside a block, with the autosave off

**What a user did and saw.** On a bench: delete a source, go down into a block (Ctrl-x), type
`set autosave_backup 0` in the Command window, press the window's close button. The editor closed
with no question, and the edit of the bench was left only in its autosave file. With the autosave
on the same close asked `<bench>.sch: UNSAVED data: want to exit?`.

**Why.** Every close that asks through `xschem exit` or the engine's own close of a tab or
window first asks `hierarchy_modified()` whether the window holds unsaved edits. That function
counted the sheets above the one on screen only while `autosave_backup` was on.

**What it does now.** The sheets above are counted by the record the way down made (the autosave
file is this window's and held the sheet's edits when the sheet was left) and by the file still
standing, whatever the setting says at the close. The question is the one of the autosave-on
case, word for word, and names the same sheets (`ask_drop_unsaved()`): with only the bench
edited `tb.sch: UNSAVED data: want to exit?`, with the block edited too
`blk.sch, tb.sch: UNSAVED data: want to exit?` (the suite's fixture). Cancel leaves the window,
the level, the block and the autosave file as they were; the way up then gives the bench with
its edit and its `*`. OK drops what the question named, the autosave file of the bench included,
as it does with the autosave on.

**The doors this cures** (the second reader drove each in the user's form, against the code of
before): the window's close button, the tab menu's Close, File > `Close schematic`, and File >
`Quit Xschem` pressed in another tab. File > `Close schematic` runs `xschem exit` in the user's
menu: before, from inside a block with the autosave off, it asked nothing, cleared the window
AND REMOVED the bench's autosave file; it now asks the question above.

**Not changed:** Ctrl-w and File > `Quit Xschem` pressed from inside the block walk up level by
level and ask their own question at each edited sheet (`Schematic "<cell>" has unsaved changes.
Save changes to this cell before returning to the upper level?`, with Yes, No and Cancel). They
asked before this issue too.

**The order of the questions** at the window's close button (`main_window_close`): first the
box of issue 1946 while a campaign runs (`campaign_close_ask`), then this question (inside
`xschem exit closewindow`). At File > `Close schematic` and the tab menu's Close: this question
alone. Nothing of that order was changed here.

Measured two levels down too (the top sheet edited; the top and the middle sheet edited): the
question names them.

## 2. A newer autosave file with edits nobody sees

**What a user did and saw.** A session ended without a save; beside the bench stood
`<bench>~.sch`, newer than the bench's file. On the start line (`run.sh <sheet>`) no question
came up, the bench opened as saved, and the first Delete replaced that file. File > `Open`: the
same, the bench came into the window as saved. The question existed, but only a few doors asked
it.

**What it does now.** The box `Recover unsaved changes?` comes up

- for the sheet of the start line, once the main window is on screen (and for every window the
  start line opened, each on its top sheet);
- at File > `Open`, the toolbar's Open and Ctrl-o, whether the sheet comes into the window in
  front (`open_in_new_window` off, the default) or into a new tab, also in a tab made with `+`;
- at File > `Open recent`, File > `Open in new window`, and the Library Manager's `Open`.

It reads, on the suite's fixture (the first sentence in the box's heavy face):

> Unsaved edits of 'tb.sch' were found in an autosave file newer than the sheet's file. Take them?
>
> <the path of tb~.sch>
>
> It was left by an earlier session that ended without a save, or by another session that has this sheet open now: the two cannot be told apart.
>
> Yes: open the sheet with those edits, marked unsaved (*); File > Save keeps them.
> No: open the sheet as saved and remove that file. Not while another session has the sheet open: it would lose its edits on its way back up from a block.
> Cancel: open the sheet as saved and leave the file; the first edit made here replaces it.

**Which file counts.** The autosave file of the cell (`<cell>~.sch`, `<cell>~.sym`) that is
newer than the cell's own file (or the cell has no file yet), when no window or tab of this
session still HOLDS the sheet with the edits the file holds: on screen with its `*`, or on a
window's way up (`xschem backup mine`). So:

- a file of a session that ended, and a file of another session that is still open (the two
  cannot be told apart; the box says so, and nothing removes such a file without the user's
  answer);
- a file THIS session wrote for a sheet that no window shows any more (the user's ruling of
  2026-12-07). The road: Delete a source on the bench, Ctrl-x into a block, Alt-2 (the window
  then shows the block's symbol at the top level; the bench is in no window, its edit only in
  the file), then File > `Open recent` > the bench: the box comes up; before, nothing was asked
  and the first edit replaced the file;
- never a file whose sheet a window does hold: the bench open with its edit in one tab and
  opened by hand in a second gets the `Already open` question of issue 1954 and no offer.

**The answers.** Yes: the sheet with those edits, under the cell's name, with its `*`; File >
Save then writes them into the cell's file and the autosave file goes (followed: row O9b). No:
the sheet as saved, and the file is removed at once. Cancel (the default, and what Enter
gives): the sheet as saved, the file left as it is; the first edit made in this window replaces
it, as it always did (rows H8, H9: Ctrl-o, then Delete, the file read from disk).

**The start line's offer is for a hand** (the user's rulings of 2026-12-07). It is declined
only where nobody is there to answer: with no display, with `--pipe`, with `-q`, with
`--command`, and with a Tcl file given in place of the sheet. A `--script` file and `--nolog`
do not decline it: a designer's start line may give a script of its own, as `run.sh <sheet>`
gives the workarea's rc. What such a script does to the sheet meanwhile is caught at the
question: when it is due, about 300 ms after the launch, it is asked only about a window that
still shows the sheet the start line put in it, at the top level and without an edit, and an
answer that comes after the sheet or the file changed loads nothing (next paragraph).

**An answer that comes too late.** When the sheet was edited or the file changed while the box
stood, Yes loads nothing and No removes nothing, and the Command window and the status line say
so (`backup_offer_changed_say`; the sentences are in the receipt as the product prints them).

**Never asked:** of a script (`xschem load`, `xschem load_new_window`, and `xschem load -gui`
as script text when the open makes a tab or window, which is also how ASE-L itself opens the
design window), without a display, while the autosave is off, and over a sheet that already
carries unsaved edits.

**The box is brought in view** (`backup_offer_box_front`): raised above our other windows once
it is on screen, the Library Manager among them, and moved inside the screen when it reaches
past an edge. Measured with the Library Manager standing over the main window, at 1366x768 and
at 1920x1080 (row H16; and the start line off screen with the windows placed as the second
reader found the user's: the box 367 by 475 pixels, on top, its buttons at y 727 to 755 of 768).

**The tip of the day waits for the box** (found after the landing, in the rehearsal of the
look cards). The start opens both by a timer: the box about 300 ms after the launch, the `Tip
of the day` at 400 ms. The tip waited for a dialog that holds the keyboard, but only for five
seconds, and then came up anyway: over the box, which went on holding the keyboard, so that
neither window could be reached (at 1366x768 the question was hidden and the buttons half
cut). Now the tip waits for as long as a box that asks stands: while the start line's offer
has a file to ask about and has not been answered, and while any dialog holds the keyboard.
After the answer the tip comes as it would have (measured in the user's form at both screen
sizes: the box left waiting 6.5 s, whole on screen and on top, no tip; the tip 0.1 s after the
answer). With no autosave file beside the sheet the tip comes at its time, as before (about
450 ms after the launch, before and after). Rows T1 to T5.

## Limits

- An open by `xschem load -gui` INTO THE WINDOW IN FRONT (an empty untitled window) asks as it
  did before this issue, with or without the mark of a hand; ASE-L's own open of the design
  window takes that road when the window in front is empty.
- The recent list opens a sheet read-only, as before: a sheet taken with Yes there is
  read-only with its `*` (the second reader saw `tb_bandgap.sch* (read-only)`), and File > Save
  answers with the sentence of issue 1950.
- A block reached by the way down is not asked about: a newer file of another session beside a
  block stays where it is, the block opens as saved, and the first edit made in the block
  replaces the file (as before this issue).
- A sheet whose file is read-only on the disk, taken with Yes, comes editable with its `*`;
  File > Save there answers with the alert of issue 1960, which names File > `Save as`.
- At the start line the question waits while something is in hand (a wire being drawn, a
  symbol being placed) or another dialog holds the keyboard, up to ten seconds; after that it
  is not asked for this launch and the file stays.
- File > `Reload` is not a door of the offer.
- The road by Alt-2 itself still drops the bench from the window with no question; only the
  next open of the bench offers its edits.

## Open (the user's to decide)

1. The box has three answers where the old one had two: Cancel leaves the file. The other way:
   Yes and No only, as before.
2. An autosave file OLDER than the cell's file is never offered and never removed: it stays
   until the first edit with the autosave on replaces it, for good on a sheet nobody edits.
   Until now an open by hand into the window in front removed it with nothing said. The other
   way: remove it as before.
3. With the autosave off nothing is offered and edits leave the file alone; after one File >
   `Save` the cell is newer than the file and the file is never offered again, with the
   autosave back on too. (The old box came up with the autosave off; its Yes then did nothing
   and its No removed the file.) The other way: offer it there too and read the file on Yes.
4. OK at the close question with the autosave off now removes the autosave file of the sheet
   above, as with the autosave on (it used to stay, because the sheet was not named).
5. File > `Close schematic`, the tab menu's Close and File > `Quit Xschem` pressed in another
   tab now ask in that state; they asked nothing before.
6. Ctrl-w and File > `Quit Xschem` from inside a block: Cancel at their Save question leaves
   the window one level further up than it was. As before this issue; not changed here.
7. A block reached by the way down is not offered a newer file of another session (see Limits).
8. A sheet taken with Yes over a file that is read-only on the disk comes editable (see Limits).
9. A start line with `--script`, `--nolog`, `--rcfile` or `--tcl` is offered; only `--pipe`,
   `-q`, `--command`, a Tcl file in place of the sheet and a session with no display are not.
10. Edits this session threw away are offered back in words about an earlier or another
    session. File > `Open` on an edited bench answered `No` at `save file?` leaves the
    autosave file behind, as before this issue; the next File > `Open` of that bench now asks
    `Recover unsaved changes?` about it (Cancel is the default, nothing is lost). File >
    `Reload` leaves the same file behind. The other ways: remove the file at those two
    discards, or name the case in the box.
11. The tip of the day now waits for ANY dialog that holds the keyboard at a start, however
    long it stands (it used to come over it after five seconds): also the `Already open`
    question, an error box, a menu left open. The other way: only the offer's box.
