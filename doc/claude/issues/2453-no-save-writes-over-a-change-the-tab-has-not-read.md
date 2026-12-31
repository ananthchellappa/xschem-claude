# 2453 — No save writes over a change on the disk that the tab has not read, without asking; a tab with no unsaved edit shows what another tab saved

**STAMP:** `v1 claim=fixed tree=ddaa433d9 stamped=2026-12-31 fix=taken open=3`

Reported by the second reader of issue 2442: one sheet in two tabs, `Upd` in the Hierarchy window
of one, an edit and a save in the other, and the older line was back in the file with no word.

## Measured on the code before

Every door of a save (Ctrl-s, File > Save, the toolbar, `xschem save` typed, Check and Save, Yes
at a tab's close and at Quit, `xschem save` in a script) against every way the file gets newer.

| the file was written by | a hand's save | a script's `xschem save` |
|---|---|---|
| `Upd`, or a save, in another tab or window, a second or more ago | asks (issue 2096) | with a display a box that nobody answers; with none refused, after a Tcl error about `winfo` |
| the same, within one second | asks (issue 2096) | **the older sheet is written, no word** (the report) |
| another program, a second or more after this tab read it | asks | as in the first row |
| another program, within that second | **the older sheet is written, no word** | **the same** |

So the reported loss is the script's; the hand's loss is the last row. Two more things were met:
a tab with NO unsaved edit went on showing the old sheet and got a `*` at the pointer's first move
over it, for a change nobody had made there; and a file that only got a new time was asked about.

## What it does now

- **A tab with no unsaved edit reads the file again by itself** when another tab or window of this
  xschem wrote it (a save, `Upd`): at the first pointer move, click or key over the sheet, or right after a
  click on its tab. Level, view, read-only mode, highlights and undo steps stay; one line says so. `u` brings the older sheet
  back, with its `*`, and its save asks, also when the tab has saved in between. With something selected
  or in hand, with a form or a box up, with the properties of a graph open, or with a report of Check and
  Save that names devices by number, the sheet waits, without a `*`: those two windows hold an object by its
  number. The Hierarchy, cellview, results and parameter windows find a device by its name and hold nothing up. (`sheet_take_saved()`, `undo_reread_popped()`, src/save.c.)
- **Every read on the undo list counts**, not the last one alone: after `Save anyway` of the sheet below one
  read, `u` below an earlier one asks again. The walk of the Hierarchy window over a tab that waits counts as
  a read too (`undo_reread_note()`, src/save.c).
- **It takes only what that tab wrote**, known by the size and the sum of the bytes. A file with anything
  else in it (a merge that left its marks, a file half written) is another program's change: not read, the
  tab gets its `*`, and its save asks.
- **The question has three answers**: `Save anyway`, `Reload from disk`, `Cancel`. Return, Escape,
  `n` and the box's corner are Cancel, in both boxes (another tab's save; `Has been changed since
  opening.`). `Reload from disk` stops the door it came from: the tab stays, with the file's sheet; Check and Save then says `NOT saved: read again from disk`.
  The undo list
  stays: `u` brings the dropped edits back, the line says so, and the save of that sheet asks.
  (`xschem reload keep_undo`; File > Reload empties the undo list, as before.) Cancel alone has the ring; the keys are `y` (Save anyway), `r` (Reload from disk), `n`.
- **A change within the second is seen**: the nanoseconds, the size and a sum of the bytes are noted
  at each read and write (`sheet_file_changed()`). The bytes decide, so a touched file, a file
  put back as it was, a disk with a coarse clock and a server's clock ask nothing. The bytes are read
  again only when the file's entry on the disk moved.
- **A script is never held by a box.** Over any change its tab has not read (another program's or another
  tab's, in the same second or not, or after `u` back past the read of one): nothing is written, the
  answer is 0, one line says so and names the ways. New: `xschem save anyway` writes it. A file that was
  touched or copied back with the bytes the tab had read is no change, and a script's save writes it (it
  was refused before).
- **The session log**: `xschem save anyway`, `xschem reload keep_undo` and `xschem backup take_saved now` are
  the lines of the three; the log given again ends on the same sheets.

## Limits

- A sheet that came back from its autosave file, a generated sheet and a level carried into a new tab have no
  note of the bytes: there the time in whole seconds decides, as before.
- Another program's write does not refresh a tab with no edit; it gets its `*` as before, and its save asks.
- Two windows side by side: the other one is read again when the pointer comes to it, not before.
- A symbol changed by `Update` of the Cellview window is not read again in tabs that only place it.
- `u` as the first key in a second WINDOW, with no pointer move or click before it: the sheet is read again
  and that read undone by one press. The older sheet shows, with its `*`, and its save asks: nothing is lost.
- The Hierarchy window opened over a tab that waits to be read (something is selected), where the other tab
  has deleted a device: the walk reads the new sheet under itself and stops with "instance not found". It did
  so before this issue. Nothing is written; opened again it shows the sheet.
- `Save anyway` leaves the other tab as it is (issue 2096, Open 5).

## Open (the user's to decide)

1. **`Reload from disk` at Ctrl-w or Quit** leaves the tab open. The other way: the tab closes.
2. **Return is Cancel in the older box too** (it was Yes).
3. **The words of the box and of the lines.**

## Tests

`tests/headless/test_no_save_over_an_unread_change_2453.tcl` (both arms; row E1 is the everyday
case). Rows of the suites of issues 1913, 1974, 1993, 1999, 2040, 2096, 2098, 2197,
2290 and 2301 say what is so now.
