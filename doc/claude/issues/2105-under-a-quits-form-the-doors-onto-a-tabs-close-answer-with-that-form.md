# 2105 — Under a form of a Quit, Ctrl-w and the other doors onto a tab's close answer with that form

**STAMP:** `v1 claim=fixed tree=ce551a8a6 stamped=2026-12-10 fix=taken open=2`

Item C of the eleventh round of the batch `doc/claude/left_1915_batch/`: the card
`under-a-quits-form-ctrl-w-still-closes-a-tab-and-the-quit-then-asks-again-and-does-not-end`
of the batch's decision page, answered by the user on 2026-12-09 with `guard` ("Ctrl-w and
the other doors onto a tab's close answer a Quit under way with the Quit's form. As the main
window's close button now does."). First written down in issue 2051 (Limits) and as defect
card O2 of `doc/claude/left_1915_batch/receipts/R10-J-fix.md`. Receipt:
`doc/claude/left_1915_batch/receipts/R11-C-fix.md`.

## What a user did and saw

The bench edited, an ASE-L session with unsaved changes, a second tab in front. File > `Quit
Xschem`: `No` about the bench, `Yes` at `Save State?`. The form `Save State` holds no grab,
so the editor is free under it. A click in the sheet and Ctrl-w: the tab in front closed.
Then `OK` in the form (and `OK` at `Overwrite State`): `Ask Save` came a second time about
the bench, and `No` there did not end xschem; it was still running with the bench edited.

Why: issue 2051 made a Quit that is under way answer its own doors (File > `Quit Xschem`,
the main window's close button) with its form (`quit_second_press`). Ctrl-w
(`close_schematic_window`), File > `Close schematic` and the tab menu's `Close tab` (both ran
`xschem exit`) did not ask that rule. The tab Quit was pressed in was gone when Quit looked
again, and the Quit could not end as it was answered.

The same was measured at a fifth door with the same cause, the close button of a SEPARATE
window that holds a schematic (a second schematic window, a detached tab): under the form
`Save State` the window the Quit was pressed in closed, and after `OK` in the form the bench
was asked about a second time and xschem did not end.

## What it does now

While a Quit is under way and a form of it is up, each door onto the close of a tab or of a
separate window that holds a schematic asks issue
2051's rule first, the one function `quit_second_press`: the form comes to the front with
the keyboard, and the door closes nothing, switches to no tab and asks nothing.

| door | under a Quit's form |
|---|---|
| Ctrl-w | the form in front; nothing closed |
| File > `Close schematic` | the same |
| the tab menu's `Close tab`, on the tab in front or on another tab | the same; no tab is switched to |
| the window's close button, another tab open | the same (since issue 2051) |
| the close button of a separate window that holds a schematic (a second schematic window, a detached tab) | the same; the window stays |
| the close button of a Waveform Viewer's window | NOT held: the viewer closes as it always did, the form stays, the Quit ends as answered |

Under the form `Save State` and under its confirmation `Overwrite State`, a hand reaches all
five. Under the box `Ask Save` of a Quit a hand reaches only the close buttons (the box
holds the windows); a script that calls the other three there is answered the same way.

When the form is answered the Quit goes on as it was answered: with `No` for the bench and
`OK` in the form, the state is saved, the bench is asked about once, and xschem ends.

A press that was answered with the form writes no line into the session log: a replay of
the log closes nothing there.

A press that was answered with the form gives nothing up either: with a block on the pointer
in mid-move, issue 2113's give-up stands after this rule in every one of these doors, so the
block is still on the pointer and no sentence of a give-up is said. `OK` in the form with the
block still on the pointer: the Quit's look again gives the move up then (rows F10, F11, the
join of the eleventh round).

With no Quit under way, or with none of its forms on the screen, each door does what it did
(issue 2051's fail safe: a count that were ever left standing cannot make a tab that cannot
be closed).

Procs: `close_schematic_window` (one line, first), `close_schematic_entry` (new: the command
of File > `Close schematic`, `xschem exit` behind the rule), `tab_ctx_cmd` (one line, first
in its close arm), the row `file.close` of `src/actions.csv` (its command is
`close_schematic_entry`), `build_widgets` (the script of a separate window's close button
asks the rule first, unless the window is a Waveform Viewer's: `window_is_viewer`). Suite:
`tests/headless/test_tab_close_under_quit_form_2105.tcl` (the display arm).

## Limits

- The forms looked for are issue 2051's (`quit_forms_up`): `Save State` with its browser and
  its confirmation, `Save State?`, and whatever window holds the grab. An alert or a file
  dialog of the Quit (the Save as form of a sheet that was never saved) is not one of them
  (issue 2051, Open 1): under those a door goes on as it did.
- The refused press says nothing in the Command window: the form in front is the answer
  (issue 2051, Open 2).
- `xschem exit` and `xschem new_schematic destroy` typed or run by a script are not held.

## Open (the user's to decide)

1. Nothing new. The two that issue 2051 keeps (its Open 1 and 2: the alert and the file
   dialog of a Quit; no sentence at the refused press) hold for these doors too.
2. The close button of a separate window that holds a schematic is held too (repair pass 1
   narrowed it: a Waveform Viewer's window is not held and closes as before the round). The
   card's words are "the other doors onto a tab's close"; issue 2051's Limits named this
   button beside the other three, and it failed the same way. The options: keep it (built);
   hold every separate window, the viewers too; or take it back (one line of
   `build_widgets`). WHICH BOX that button asks with when no Quit is under way is issue
   2050's Open 2, the user's kept question: nothing of it is built here.
