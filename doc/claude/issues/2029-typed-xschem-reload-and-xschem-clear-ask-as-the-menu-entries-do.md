# 2029 — `xschem reload` and `xschem clear schematic` typed by hand ask as the menu entries do, and a clear that asks nothing leaves the autosave files of the sheets above

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-08 fix=taken open=3`

Item B of the tenth round of the batch `doc/claude/left_1915_batch/`: the card
`typed-xschem-reload-and-typed-xschem-clear-still-ask-nothing`, answered `ask` by the user on
2026-12-08 (issue 1994, Limits and Open 5; issue 2008, "What else changed"). The receipt is
`doc/claude/left_1915_batch/receipts/R10-B-fix.md`; probes and logs are in
`/home/analog/gbs15/R10/B/`. Issues 2030 and 2031 are the same item's other two cards.

## What a designer did and saw

- A device deleted on the bench, then `xschem reload` typed in the Command window: the sheet
  was read again from its file with nothing asked, and the edit was gone. File > `Reload`
  asks `Are you sure you want to reload?` first.
- A device deleted on the bench, a look into a block, then `xschem clear schematic` typed
  there: the window became an empty untitled sheet with nothing asked about the bench, and
  the bench's autosave file was removed. The bench's edit was then in no window and in no
  file. File > `Clear Schematic` asks about the bench since issue 1994.
- `xschem clear force`, typed or run by a script inside a block, removed the bench's autosave
  file in the same way.

## What it does now

**`xschem reload` typed by hand** (the Command window, the Execute TCL dialog) over a sheet
with unsaved edits brings a box titled `Reload`:

> Are you sure you want to reload?

with `Yes` and `No`; `No` has the keyboard. `Yes` reads the sheet again from its file, and the
autosave file of the dropped edits goes, as after File > `Reload`. `No`, Return, Escape and
the box closed by its corner reload nothing: the sheet, its edits, its mark (`*`), its undo
list and its autosave file are as they were, and `u` afterwards still takes the last edit
back.
Not asked: a reload a script makes, a typed one over a sheet with no unsaved edit, one in a
session started with `--pipe`, a line handed in on the pipe or the port, and any reload when
there is no display. Inside a block the question is about the sheet on screen; the sheets
above stay above with their edits. A sheet whose file is gone or cannot be read is refused
with the reload's own sentence (issue 1995) and nothing is asked; the file is looked at once
more after `Yes`, in case it went while the box was up.

**`xschem clear schematic` and `xschem clear symbol` typed by hand inside a block** ask about
every edited sheet above first, with the question of File > `Clear Schematic`:

> Schematic "tb_bandgap.sch" has unsaved changes.
>
> Save changes before the window is cleared?

(`Yes`, `Cancel`, `No`), then `save file?` about the sheet on screen if it has edits. `Yes`
saves that sheet, `No` drops its edits with their autosave file, `Cancel` clears nothing and
leaves the window in the block with everything as it was. After the answers the window shows
an empty untitled sheet at its top level.

**A clear that asks nothing about the sheets above** (`xschem clear force`, typed or run by a
script, and a script's `xschem clear schematic`) leaves the autosave file of every edited
sheet above beside its cell. The window shows an empty untitled sheet at its top level; the
sheets above are in no window, their files are as they were saved, and their unsaved edits
are in their autosave files. File > `Open` of such a sheet, and a plain `xschem load <file>`
typed in the Command window, offer them (`Recover unsaved changes?`), and `Yes` there gives
the sheet with its edits, marked `*`; the other loads do not offer (see Limits). The autosave
file of the sheet ON SCREEN goes with the clear, as before.

**File > `Reload`'s own question no longer takes a closed box for a Yes.** The menu entry and
the toolbar's Reload ask `Are you sure you want to reload?` in the box `Alert`, with `Yes`
and `No`. Closed by its corner or with Escape, that box reloaded: the unsaved edits were gone
and their autosave file was removed with no `Yes` given (older than this issue). The corner
and Escape now answer `No`; Return presses the button that holds the keyboard, which is `Yes`
when the box comes up, as before. The same holds wherever that alert asks with `Yes` and
`No`: the classic file dialog's `Overwrite <file>?` (closed by its corner it wrote over the
file) and its two `... Continue?` questions. An alert with `OK` alone is as it was.
The answer is the question's own: it stays `No` when the door is pressed a second time while
the box is up, when another alert is asked for meanwhile, and when a tab is closed or left
under the question (in each of these the corner still reloaded). And the question is about
the sheet in front when it is asked: when that tab is closed or left while the box is up, a
`Yes` given afterwards reloads nothing (it reloaded the sheet of the tab that had come in
front, and that sheet's unsaved edits were gone).

**A typed line whose question was answered `No` or `Cancel` is a comment in the action log.**
The Command window writes every typed line into the session's action log. A typed `xschem
reload` answered `No`, a typed `xschem clear schematic` answered `Cancel`, and a typed `xschem
load` answered `Cancel` at `save file?` went in as commands, and a replay of the log (Tools >
`Replay action log...`), which is a script and is asked nothing, then ran them over the
sheet. Such a line now reads `# declined: xschem reload`; a replay leaves the sheet, its
edits and its autosave file. The same for a typed load that is refused (issue 2030) and for a
typed clear or load stopped by a `Yes` for a sheet above that could not be saved: the line
did not run, and it is a comment. A line that ran is logged once, as a command, as before.

## How it is built

- The `reload` branch of the dispatcher asks `typed_reload_ask` (xschem.tcl) when the line
  was typed (`typed_load_asks()`, issue 1994's way of telling a hand from a script), there is
  a display and the sheet has unsaved edits; after `Yes` it notes and removes the autosave
  file by issue 1980's rule (`discard_backup_note()`, `discard_backup_done()`). A reload whose
  door has asked already (File > `Reload`'s own proc typed by name) is not asked twice
  (`discard_backup_noted()`, actions.c).
- `clear_asks_above` (xschem.tcl) takes a typed line (`typed_load_by_hand`) as a door a hand
  uses, beside the menu entry and the key.
- `clear_schematic()` (actions.c) calls `backup_keep_above()` (save.c) before it removes the
  autosave file this window wrote last, when no answer about the sheets above is held: when
  that file belongs to a sheet above the one on screen, the window gives its claim up and the
  file stays.
- `alert_` (xschem.tcl), where it asks with `Yes` and `No`, keeps the answer in a slot of the
  call's own, made once the box exists and starting from No; every way out writes it, and
  Return presses the button that holds the keyboard. `action_reload` and the toolbar's Reload
  note what the question is about (`reload_asked_about`) and reload only when the same window
  still shows the same sheet at the `Yes`.
- `typed_line_declined` (xschem.tcl; `typed_line_declined()` in actions.c for the clear, the
  load and the walk up that stops, `open_carries_above()`) notes a typed line that did not
  run; `ciw_log_outcome` (ciw.tcl) then writes the line as a comment. `ciw_exec` takes the
  note down before each line.

## Limits

- A typed reload over a sheet with no unsaved edit is not asked; File > `Reload` asks always.
- The typed reload's box is Tk's own message box with `No` first; File > `Reload`'s alert has
  `Yes` first, and Return there reloads, as before.
- After `xschem clear force` inside a block, a typed `xschem load -inplace <bench>`, a load
  typed in the Execute TCL dialog and a script's load of the bench make no offer of the
  autosave file that was left, and the next edit of the bench rewrites that file (the older
  rule of those loads; the same on the code before this issue for any autosave file no window
  wrote).
- In a session started with `--pipe` a typed reload and a typed clear are not asked, the rule
  of the typed load (issue 1994, Open 3).
- `xschem clear force` typed by a person still drops the unsaved edits of the sheet on screen
  with their autosave file and asks nothing, as its name says.
- A script's `xschem clear schematic` with a display still asks `save file?` about the sheet
  on screen when it has edits, as before; about the sheets above it asks nothing.
- A sheet above whose autosave file was removed by another session, and whose edits this
  window held only in memory (issue 1999), is lost at a clear that asks nothing, as before.
- The undo list of the cleared sheet and the lists kept for the sheets above are emptied by
  every clear (issue 2031).
- The action log: the Execute TCL dialog writes no line of its own into it, so a declined
  line leaves nothing there. A typed line of several commands of which one was declined goes
  in whole as a comment.

## Open (the user's to decide)

1. A typed reload over a sheet with no unsaved edit could ask too, as the menu entry does.
   Left out: nothing is lost there but the undo list.
2. `No` has the keyboard in the box, so a Return held after the typed line reloads nothing.
   The menu's alert has `Yes` first.
3. The offer at the next open of a bench whose autosave file a clear left speaks of "an
   earlier session that ended without a save, or another session"; it is this session's own.

## Suite

`tests/headless/test_typed_reload_and_clear_ask_2029.tcl` (both registration lists): rows R
(the typed reload: each answer, the file gone before and while the box is up, a script, a
session started with `--pipe`, inside a block), C (the typed clear inside a block), K (the
clears that ask nothing, one level down and two, on both arms), X (the product's own boxes
answered with generated clicks and by the corner, the lines typed in the Command window).
A tip-of-the-day question (`typed-reload-is-asked`, topic `Typed commands`).
