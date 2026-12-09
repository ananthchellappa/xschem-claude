# 2032 — `Yes` on a sheet that was never saved opens the `Save as` form first

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item C of the tenth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on 2026-12-08
(`yes-at-save-file-on-a-never-saved-sheet-writes-untitled-sch-in-the-startup-folder`, option
`form`; found where the doors of issue 1994 and the save met). The receipt is
`doc/claude/left_1915_batch/receipts/R10-C-fix.md`; the probes and logs are in
`/home/analog/gbs15/R10/C/`. Issues 2033, 2035 and 2036 are the same item's other cards.

## What a designer did and saw

A sheet that was never saved has a name all the same: `untitled.sch`, in the folder xschem was
started from. A device placed on it, then File > `Open`: the question `save file?` came, and
`Yes` wrote the sheet as `untitled.sch` in that folder and went on to the file dialog. No
`Save as` form came, and nothing said where the design had gone. Measured on the code before
this change at every door whose `Yes` saves, each with one device on a never-saved sheet:

| door | what `Yes` did |
|---|---|
| File > `Open`, Ctrl-o | `untitled.sch` written in the startup folder, then the file dialog |
| File > `Clear Schematic`, Ctrl-n (stock keys) | the same, then the window cleared (`untitled-1.sch`) |
| `xschem load <file>` typed in the Execute TCL dialog | the same, then the file loaded |
| Ctrl-w in a second tab (`Save changes before closing?`) | the same, then the tab closed |
| File > `Quit Xschem`, the window's close button (`Save changes before quitting?`) | the same, then xschem ended |

## What it does now

`Yes` on a never-saved sheet opens the `Save as` form (`Save As (schematic)`: Library, Cell,
View, `Browse…`, `Save`, `Legacy Xschem`, `Cancel`) before anything else. With a library and a
cell given and `Save` pressed, the sheet is written there, the window's autosave file in the
startup folder goes (issue 1991's rule), and the door goes on: the file dialog comes, the
window is cleared, the tab closes, xschem ends. Nothing named `untitled` is written in the
startup folder. Measured at every door of the table above.

- **`Cancel` in the form, or the form closed:** the door stops. The sheet, its device, its `*`
  and its autosave file are as they were; no file dialog comes, nothing is cleared, no tab
  closes, xschem does not end.
- **A save that fails** (a folder that takes no file): the save's own alert comes, the door
  stops, nothing is taken.
- **An empty never-saved sheet over a cell that holds a design:** the question before an empty
  sheet goes over a design is put as before, and its `No` stops the door.
- **`No` and `Cancel` at the question itself** are as they were: no form.
- **A symbol sheet** (`untitled.sym`) gets the form for a symbol.
- What is in hand (a symbol being placed, a text, a paste) is given up before the form comes,
  as at every `Yes` that saves (issue 1996).
- **A move or a copy under way** (the join with issue 2028). At File > `Save`, the toolbar's
  and the tab menu's Save and at the `Yes` of the close and of Quit it is given up before
  the form comes, by the save's own give-up, and one sentence says so when the form is done:
  `Move given up, as Escape does: the file is saved from the sheet as drawn` after the
  form's Save, `Move given up, as Escape does` after a form that is given up (the sheet,
  its `*` and its undo list are then as they were before the move). It was given up there
  with no word. A wire being drawn goes on behind the form, as at every other save. At
  Ctrl-s and File > `Save as` the form comes first and its Save gives up before the write,
  as on a sheet that has a file: a form given up there leaves the move under way.
- While the form is up the window is marked busy: no key edits the sheet and no click on
  another tab puts another sheet under the save.

**File > `Save` from the menu, the toolbar's Save and the tab menu's Save on a never-saved
sheet open the form too**, as Ctrl-s always did (they wrote `untitled.sch` into the startup
folder with nothing said: measured before). `Save` in the form writes the sheet under the name
given; `Cancel` leaves the sheet, its `*` and its autosave file. A typed or scripted `xschem
save` is not changed: it writes under the name the sheet has.

**The Save as form marks its window busy at every road to it** (File > `Save as`, File > `Save
as symbol`, their keys, Ctrl-s on an untitled sheet, the `Yes` above). Before, at File > `Save
as`, a click on another tab while the form waited was taken, and the form's `Save` then wrote
THAT tab's sheet under the name given and left the sheet that was meant unsaved, with nothing
said (measured: the file held the other tab's device). Now the click is not taken, no key
edits the sheet, and `Save` writes the sheet the form was opened for; after `Save` or `Cancel`
every tab answers again.

A pick in the menu bar is not stopped by that mark: File > `Create new window/tab`, an entry
of File > `Open recent`, the Library Manager's open still bring another tab in front while
the form waits (measured). The form's `Save` then writes NOTHING: the folders the form made
for a new cell go again, the save answers 0, and an alert says so (the Command window holds
it too):

> 'tb.sch' was NOT saved: another tab came in front while the Save as form was up, and the form's Save would have written that tab's sheet under the name given. Nothing was written.
>
> To save it: bring its tab in front and press File > Save as again.

At the form of a `Yes` the door then stops, as for `Cancel`: no tab is closed, nothing is
cleared, nothing is loaded; the never-saved sheet is still in its tab with its `*` and its
autosave file, and the new tab is untouched (measured at Ctrl-w, File > `Clear Schematic` and
File > `Open`). The cure the alert names was followed: the sheet's tab clicked, File > `Save
as` again, `Save`: the sheet is written. At a key's road the key's own handler holds the window too; the form's
mark comes on top of it and is given back (measured: the count is 2 while the form is up and 0
after it, and a key reaches every tab).

**The action log.** After a `Yes` whose form saved, the log holds the form's line with the
name given and then the door's own line, in that order: `xschem saveas {<name>} schematic`,
then `xschem clear schematic` (File > `Clear Schematic`, Ctrl-n, a line typed in the Command
window), `xschem clear symbol`, or `xschem load {<the picked sheet>}`. Replayed with Tools >
`Replay action log...` on a never-saved sheet, those lines write the cell again and end where
the session ended, with no question. A form that was given up logs what a `Cancel` at the
question logs. File > `Save` on a never-saved sheet logs the form's line alone, once; with the
form given up it logs nothing, at the menu, at the toolbar's button and at the key, so a
replay of such a session neither waits at a form nor writes a file the session did not
write. A sheet that has a file logs `xschem save`, as before.

"Never saved" means: the sheet has the name the tool gave (`untitled.sch`, `untitled-<n>.sch`,
the same with `.sym`) and no file stands under that name. A sheet called `untitled.sch` that
has a file is saved into it, as any other sheet.

## How it is built

- `sheet_never_saved()` and `never_saved_form()` (actions.c). `save()` calls the form in its
  `Yes` arm: every door that asks `save file?` goes through it (`ask_new_file()`,
  `clear_schematic()`, the `load` branch of the dispatcher, the way down into an embedded
  symbol). `never_saved_form()` gives up what is in hand and calls `saveas()`, which is File >
  `Save as`'s own road. After a form that saved, `save()` takes back the record that a line
  was logged (`actionlog_cmd_logged`), so that the door's own line follows the form's.
- `saveas()` marks the window busy around the one call that waits for the form
  (`window_wait_mark()`, `window_wait_unmark()`: issue 1963), for all its callers, and after
  the wait compares the window with the one the form was opened for (the pointer is compared,
  never read): when it is another, nothing is written (`save_other_tab_alert`, xschem.tcl).
  `hierarchy_ask`, `hierarchy_carry_saves` and `hierarchy_carry_drops` read the answer of
  `xschem save asked` beside the sheet's mark.
- `save_never_saved_door` (xschem.tcl), asked by `menu_action_logged` (action_registry.tcl)
  for File > `Save` and by `save_door` for the toolbar's and the tab menu's Save; it asks
  `xschem get never_saved` and runs `xschem save asked`. For a form given up there,
  `menu_action_logged` notes the pick as recorded with no line (`xschem log_action -nothing`).
- The close's and Quit's questions save with `xschem save`. They now say `xschem save asked`
  (`hierarchy_ask`, `hierarchy_carry_saves`, `hierarchy_carry_drops` in xschem.tcl); the
  dispatcher's `save` branch takes the word `asked` and, with a display, opens the form for a
  never-saved sheet. A form that is given up leaves the sheet modified, which those procs
  already read as a save that did not happen.

## Limits

- A plain `xschem save` (typed, or a script's) on a never-saved sheet writes under the name
  the sheet has (`untitled.sch` in the startup folder), as before.
- A replayed Save as into a cell whose folders are gone fails (the form made them in the
  session; a replay makes none), and the save's alert (issue 1960's sentence) then says the
  folder "is read-only on the disk" of a folder that is not there; the replay goes on.
- While the Save as form is up the schematic window takes no key and no tab click, and
  nothing says so; the window's close button still asks its own question over the form, and
  the menu bar is live (a pick that brings another tab in front makes the form's `Save`
  write nothing, see above).
- While the form of the tab menu's Save waits for a tab that is not in front, the title
  reads that tab's name over the other tab's drawing; after `Cancel` or `Save` the title, the
  front tab and both sheets are right.
- Without a display no question is put at any of these doors, as before.
- File > `Reload` on a never-saved sheet is refused (issue 1995) and saves nothing; the recent
  files open a new tab and ask nothing.
- A sheet opened under a name that has no file yet (`xschem newcell.sch`) is written under
  that name at a `Yes`: the name and the place are the user's own.
- A close from inside a block of a never-saved bench (measured): the form comes when the
  close's walk reaches the bench, and its `Cancel` stops the close there, on the bench. When
  the startup folder cannot be written, the close's test before the walk stops it first, with
  its own sentence (`Go up to it (Ctrl-e), then File > Save as; or answer No for it.`; read,
  not driven).
- The form is the one of File > `Save as`: it comes where that form comes (not by the pointer)
  and has no grab.

## Open (the user's to decide)

1. File > `Save`, the toolbar's Save and the tab menu's Save on a never-saved sheet now open
   the form, as Ctrl-s does. The alternative: as before (they write `untitled.sch` in the
   startup folder with nothing said).
2. The window is busy while the Save as form is up, at every road to the form. The
   alternative: no mark, and a click on another tab while the form waits saves that tab's
   sheet under the name given.
3. The test for "never saved" is the tool's untitled name with no file under it. The
   alternative: any sheet whose name has no file (also one the user named at the start).

## Suite

`tests/headless/test_yes_on_never_saved_sheet_opens_save_as_2032.tcl` (the display arm's list:
the questions and the form need a display). Rows Y: File > `Clear Schematic` and File > `Open`
with `Yes` and a name, with the form given up, with a name that cannot be written, `No`,
`Cancel`, a sheet called `untitled.sch` that has a file, a named sheet, an empty sheet over a
design. Rows H: the close's and Quit's question. Rows R: the product's own form, filled and
given up. Rows S: File > `Save` from the menu and the toolbar's Save on a never-saved sheet,
and a script's `xschem save`. Rows W: two tabs and a click on the other one while the form
waits, at File > `Save as` and at a key's road; File > `Create new window/tab` picked while
the form waits, at File > `Save as`, at the close's `Yes` and at File > `Clear Schematic`. Rows
G (with the action log on): the log's lines after a `Yes` whose form saved, replayed; a form
given up; File > `Save` picked in the menu itself, saved and given up, the given-up session
replayed. Row L: nothing named
`untitled` is written in the startup folder.
