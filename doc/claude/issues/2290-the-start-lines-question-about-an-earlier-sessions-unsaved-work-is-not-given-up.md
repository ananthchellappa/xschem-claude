# 2290 — The start line's question about an earlier session's unsaved work is not given up while that work is there

**STAMP:** `v1 claim=fixed tree=fb0fa086e stamped=2026-12-14 fix=taken open=3`

Item S of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`. One
card of the round's decisions page (`autosave-offer-lost-at-start-when-is-it-repaired`); chosen on
the round's decisions page; answered OK there on 13 December 2026. Its second half, the file
kept aside at an edit that comes before the question, is issue 2291. The receipt is
`doc/claude/left_1915_batch/receipts/R14-S-fix.md`; probes, logs and pictures are in
`/home/analog/gbs15/R14/S/`.

## What a user did and saw

xschem is started on a sheet that has an autosave file beside it, newer than the sheet's file:
the unsaved work of an earlier session (one that crashed, or was ended without a save). A start
that keeps its main window on screen asks `Recover unsaved changes?` about a third of a second
after the start (issue 1959). But the question was TRIED for ten seconds only (41 tries, 250 ms
apart) and then given up with no word when, for those ten seconds,

- the main window was not on screen (minimized at once, on another desktop, mapped late by the
  window manager), or
- another dialog of xschem held the keyboard (a grab), or
- something was selected on the sheet, or something was in hand (a wire being drawn, a symbol
  being placed).

Nothing was asked afterwards either, and nothing was said. The file stayed; the first edit of
the new session then wrote this session's sheet over it and the earlier session's work was gone
(measured by the second reader of item J: `/home/analog/gbs15/driver/verify14_J1.md`, F1, and its
follow-up on the user's own start line: lost in 7 starts of 7 with the window minimized for
12 s). With the tip of the day switched on, the tip came alone when the offer had given up.

Measured again by this item on the code before it, each road forced on a private display
(`/home/analog/gbs15/R14/S/logs/roads_before.txt`, 14 December 2026): a grab held 12 s, the
main window minimized 12 s, a device left selected: the offer ended by itself after 10.3 s on
each, no box came then or later (not after the grab went, the window was shown or the selection
was dropped), and the first edit left the autosave file with this session's sheet and nothing
of the earlier work anywhere.

## What it does now

While a file is due (an autosave file newer than its sheet's file stood beside a sheet of the
start line when the start was made):

- **The question is not given up.** The first tries come as before; after them one try a
  second, with no count, until the main window is on screen, no dialog holds a grab and nothing
  is in hand. Then the question comes, as it does at any start.
- **A selection alone does not hold it off** (the editor's state is the selection's bit and no
  other): with a device selected at the start the question comes at the first try. Anything
  else the editor's state holds does hold it off, as before; measured with a symbol being
  placed (row `S2290-B3`), the other things in hand go by the same test and were not each
  forced.
- **The trying ends, unasked, only when nothing is left to ask about**: no window or tab still
  shows the sheet the start line put in it, at the top level and unedited, with such a file
  beside it. That is the case after the sheet was replaced by another, after the way down, after
  an edit (the edit has then kept the file aside: issue 2291), or when the file is gone.
- **The tip of the day waits for the question**, as before, for as long as the question is due,
  and comes after its answer.

With no file due nothing changes: the tries are counted and the offer ends by itself.

- **The box takes the keyboard when it is put up.** Tk asks for the keyboard for the box's default button (`Cancel`) before the box is on
  the screen and gives it at the box's first sight; a window of xschem that asks for the
  keyboard in between drops that request. Now, when the box is on the screen and the
  keyboard is in another window of xschem, it is given to the box's default button, and
  goes back to that window when the box goes (`backup_offer_box_keyboard`, called where the
  box is brought in view, `backup_offer_box_front`; where another program has the keyboard
  nothing is taken from it; the box's words and buttons are untouched). Row `S2290-B11`
  forces the dropped request and was red before. **Measured in the user's form** (`./sky130A/run.sh
  <bench> --norecent`, the Library Manager raised first; `/home/analog/gbs15/R14/S/reh/logs/`
  pb, p0, p1, p2, p3): at the box's first sight the keyboard is in the Library Manager's list
  on every build; a tenth of a second later it is on `Cancel`,
  on the base build too, by Tk itself. So on that start line this changes at most the first
  tenth of a second; what it adds is the case where the request is dropped.

The procs: `backup_offer_launch_show` (the tries), `backup_offer_launch_left` (new: what is left
to ask about), `backup_offer_box_keyboard` (new), one line of `backup_offer_box_front` and four
of `xschem_recover_backup` in `src/xschem.tcl`.

## What a try costs

A try is three questions to the window system and the editor and, while a file is due, one look
at the list of windows and at two file times per sheet of the start line. Measured with Tcl's
`time` on a private display, one sheet on the start line, the machine busy with other work
(`/home/analog/gbs15/R14/S/logs/roads_after.txt`, the lines `COST`, 14 December 2026): a whole
busy try with the window minimized about 13 millionths of a second, of which the look at what is
left about 9. One such try a second is the whole cost while the window is away.

## Limits

- **A Yes with something selected reads the sheet again as any load does: the selection goes.**
- A start that declines the offer by its own rule asks nothing, as before: no display, `--pipe`,
  `--command`, a Tcl file in the sheet's place, `-q` (issue 1959).
- **At the first try, busy or free, that finds nothing left to ask about, the offer ends**: a
  window that at that moment shows another sheet than the start line's, is a level down, or
  whose sheet is already edited is not asked about; with the autosave switched off nothing is
  asked. None of these says a word. An edit made afterwards keeps the file aside (issue
  2291). This is NOT as before for a script that goes a level down and comes up again while
  the question waits: before, inside its ten seconds, the box still came at the top; now the
  first busy try that sees the sheet a level down ends the offer (the review's row
  E9; no hand can go down under a window that is off the screen or under a grab; nothing is
  lost: the file is untouched and the first edit at the top keeps it aside).
- The sheet's FILE given another time while the question waits: the next event marks the
  sheet changed (older, not this item's), the offer then finds an edited sheet and ends, and
  the earlier work is kept aside by issue 2291 (row `S2290-B10`).
- A window that is never shown never asks; its tip of the day never comes either (it waits for
  the question, and would not be seen).
- After the counted tries the question can come up to a second after the window is shown.
- A file that an earlier session leaves beside the sheet AFTER this start was made is not due
  (the look for a due file is made once, at the start), so for it the tries are counted as
  before.

## Open (the user's to decide)

1. The pace after the first ten seconds is one try a second (a reading of "must
   cost nothing a user can notice"). The other ways: go on four times a second, or wait for the
   window's own event of being shown.
2. A sheet that is a level down, or replaced by another sheet, at the first try, busy or free,
   is not asked about, and the offer ends. The other way: go on trying until the start line's
   sheet is in front again.
3. With the window never shown the tip of the day never comes. The other way: let the tip stop
   waiting after its old patience.
