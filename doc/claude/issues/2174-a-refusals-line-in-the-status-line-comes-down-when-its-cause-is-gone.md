# 2174 — A refusal's line in the status line comes down when its cause is gone

**STAMP:** `v1 claim=fixed tree=5482231da stamped=2026-12-11 fix=taken open=3`

Item E, part 1, of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`a-held-line-of-the-status-line-stays-after-its-cause-is-gone` of the batch's decision page,
answered `take-down` ("A refusal's line comes down when its cause is gone") under the user's
words of 2026-12-10, "just go with your recommendation for all". First written down as Open 4
of issue 2099 and Open 3 of issue 2103 (the eleventh round's item B and its second reader).
Receipt: `doc/claude/left_1915_batch/receipts/R12-E-fix.md`.

## What a user did and saw

Three refusals put a short form in the status line of the schematic window, and nothing took
it down when what it says had stopped being true. Measured on the code before this change:

- The autosave file of the bench is read-only, and an edit is made: `Autosave file is
  read-only: File > Save.` Then File > Save, which works (no `*`, the file written, no
  autosave file left): the status line still reads `Autosave file is read-only: File > Save.`
  The same after the file is made writable and the next edit, whose autosave file is
  written. With two tabs on one bench the line is `Autosave file is read-only: save in the
  other tab and Reload here, or close it and Save here.`, and it stood the same way after
  the save.
- The way down is pressed beside that file: `Not going down: File > Save first (autosave
  file not writable).` Then the file is made writable and the way down is pressed again: the
  window goes down into the block, and its status line still reads `Not going down: ...`.
- While ASE-L runs a point of a campaign again, the way down is pressed: `Not going down: a
  point of a campaign is being run again. Wait for it to end, then go down again.` The point
  ends, and the line stands.

Each stood until something else was said there. A line that says a file is read-only after a
save that worked reads as a new fault.

Why: the status line keeps the last line that was written into it; a refusal's line was
written like any other, and no event looked at it again.

## What it does now

The event that ends the cause takes the line down, if the line the window still shows is
that refusal's. Down means an empty status line.

- The line of an edit whose autosave file could not be written (`Autosave file is read-only:
  ...`, `Autosave file not written ...`, in all its forms, the one that speaks of the other
  tab too) comes down at the next write of the autosave file that works, and when the sheet
  holds nothing unsaved any more: File > Save, File > Reload, another sheet opened in the
  window, a clear.
- The line of a way down that was refused for what the sheet holds (`Not going down: File >
  Save first (autosave file not writable).`, `Not going down: File > Save first, or type set
  autosave_backup 1.`, and the forms about another tab or another session) comes down at the
  same events; the way down that is made is one of them, because it writes the autosave file
  first. The same line said by a door into a new tab or window that was refused (the Descend
  form's New tab and New window, File > Open selected schematic in new window) comes down
  the same way.
- The line of a way down pressed while a campaign, or a point of one, runs comes down when
  the campaign or the point has ended, in every window and tab that still shows it.
- (Joined with issue 2172.) The line of a way down pressed while ANOTHER COMMAND is under
  way in the window (`Not going down: another command is under way in this window. ...`)
  is a fourth refusal of this kind, with its own cause word (`command`): it comes down
  where that window's busy count is 0 again (the dialog closed, the wait ended) and where
  a way down is next entered there. Issue 2172 says where and what is left.

A newer line stays: whatever was written into the status line after the refusal (another
sentence, a selection's readout) is not taken down. While the cause holds the line stays,
and the next press says it again, as before. Each tab and window has its own line: an edit
in another tab, whose autosave file is written, does not take this tab's line down; a tab
that is not in front has its line taken down all the same, and shows an empty status line
when it comes to the front.

The words of the three refusals and the rule "at every press" of issues 2099 and 2103 are as
they were.

## Limits

- Nothing looks at the disk between events. A file made writable by hand leaves the line up
  until the next edit, save or way down in that window, or the next line.
- Only these three refusals and the one of issue 2172. Every other line of the status line stays until the next line,
  as before: a way down refused for another reason (nothing selected, a device that is not a
  block), `Check and Save: read-only, NOT saved`, and the note of a way up (`See the Command
  window: 'tb.sch' comes back with another tab's edits.`), which is no refusal and still
  stands in a tab that was cleared afterwards. The line of a refused Save on a read-only
  sheet had its own take-down before this issue and keeps it.
- With the autosave switched off after the refusal no write is made, so the autosave
  refusal's line stays until a save.
- In a narrow window the short forms are cut at the end, as before (issues 2099, 2102, 2103).
- `xschem set_modify 0` or `xschem set_modify 2` typed by a script reads as "nothing unsaved":
  it takes the line down while the file still cannot be written. The next edit says the
  refusal again.
- The forms for a script: `xschem statusmsg -hold -refusal <cause> <text>` (with `-win <tab>`
  too: the line keeps its mark when that tab comes in front) and `xschem statusmsg -down
  <cause>`. The cause is one word of `autosave`, `down`, `busy`; any other word is a Tcl error
  that names the three (rows `E2174-B5`, `E2174-B6`). `-down` reads one cause word.
- **The join of the twelfth round** (suite `tests/headless/test_ase_join_run_bars_forms_2188.tcl`, row `JA-S4`): by a REAL point run again
  (the `Re-run Point` button, the simulator held), where this issue's rows stand in for the
  campaign: the way down pressed meanwhile is refused, its line is held on the sheet's status
  line while the session window says two sentences of its own over its status bar, and it is
  no longer there when the point has ended.

## Open (the user's to decide)

1. The note of a way up (`See the Command window: ... comes back with another tab's edits.`)
   stays in a tab that is cleared afterwards, over an empty `untitled.sch`. Take it down at
   the clear, or leave it. It is a note, not a refusal, and what stands at a way up is a
   question the user kept (issue 2040), so nothing of it was built here.
2. Down is an empty line. The other way: put back the line that stood before the refusal.
   The status line keeps no earlier line today.
3. **A look is owed**: driven off screen; the user's own eyes on their own screen have not
   seen it.
