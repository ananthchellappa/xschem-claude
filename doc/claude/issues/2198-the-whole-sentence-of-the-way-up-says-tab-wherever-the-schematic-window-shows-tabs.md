# 2198 — The whole sentence of the way up says `tab` wherever the schematic window shows tabs

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=2`

Item S of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `words-left-as-they-were-around-two-tabs-and-the-autosave-file`, answered
`tab-words` under the user's words of 10 December 2026: ITS FIFTH THING ONLY ("Say `tab`
in the whole sentence too (five), and leave the rest"). It is Open 1 of issue 2102. The
receipt is `doc/claude/left_1915_batch/receipts/R12-S-fix.md`.

## What a designer did and saw

In a tab of the schematic window, an edit on the bench, the way down into a block, another
xschem session writes the bench's autosave file meanwhile, the way up. Since issue 2102 the
status line says `See the Command window: 'tb.sch' shows this tab's own edits; its autosave
file is not this tab's.` The whole sentence in the Command window still said `window`:

`Going up: the autosave file of 'tb.sch' (tb~.sch) is no longer the file this window wrote when it went down: ... This window shows 'tb.sch' with its own unsaved edits, as it left them; ... (File > Reload, which gives up this window's edits), ...`

So did the refusal of the way down beside such a file: `... (File > Reload, which gives up
this window's edits), or close the other session without saving and then File > Save here.`

## What it does now

Both sentences say `tab` wherever the schematic window shows its tab strip
(`window_shows_tabs()`, the rule of issue 2102), in the first tab and in every other tab:

`Going up: the autosave file of 'tb.sch' (tb~.sch) is no longer the file this tab wrote when it went down: something else has written it since, most likely another xschem session that is editing this cell, and then that session's unsaved edits are in it. That file was left as it is. This tab shows 'tb.sch' with its own unsaved edits, as it left them; they are in no file now. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' edits in the file. Either save in the other session and take its sheet here (File > Reload, which gives up this tab's edits), or close the other session without saving and then File > Save here. While the other session is open, a save here removes its autosave file and an edit here is written over it.`

`Descend: not going down. 'tb.sch' has unsaved edits, and the autosave file beside it (tb~.sch) is not this session's: another xschem session is editing this cell and has unsaved edits of its own. Only one of the two sessions can keep the cell: no order of saving keeps both sessions' edits in the file. Either save in the other session and take its sheet here (File > Reload, which gives up this tab's edits), or close the other session without saving and then File > Save here. A save here while the other session is open removes its autosave file, and its edits are then in no file. Nothing was changed.`

The other whole sentences of the way up follow the same word (`level_backup_return()`,
`src/save.c`): the file gone (`This tab shows 'tb.sch' ... since this tab read it`), the
copy that could not be read back (`This tab's unsaved edits ... This tab still holds them`)
and the edits that are gone (`This tab's unsaved edits of ...`). `window` stays in a window
of its own, in a main window whose tab strip is switched off, and in a session with no
display. Where another tab of this xschem wrote or removed the file the sentence said `tab`
already (issue 2040) and is as it was.

Only the word. What the way up shows, keeps and writes, and what the way down refuses, are
as they were: every row of the suite reads the sheet, its mark, the level and the file
beside the sentence.

## Limits

- **The other five things of the card are as they were** (the user's choice): the words of
  a tab that takes the bench from the autosave file with no edit of its own; `File > Save
  here` beside a cell whose own file cannot be written; a clear typed inside a block's tab;
  a clear that leaves the autosave file for the other tab; `Wait for it to end` in the
  sentence about a point being run again.
- **The word follows the tab strip as it is when the sentence is said.**
- **Other sentences of the editor that say `this window` in a tab** (the undo list's, a
  window that is busy, a file changed on the disk) were not looked at: these two functions
  only.

## Open (the user's to decide)

1. The way down's refusal beside another session's file (`carry_check()`) says the word
   too. It is the same phrase (`gives up this window's edits`) and the plan found the card's
   sentence in both functions; the card's own example is the way up. Keep it, or leave the
   way down's sentence at `window`.
2. Other sentences that say `this window` in a tab (issue 2102, Open 2) are still not
   looked for.

## Suite

`tests/headless/test_whole_sentence_says_tab_2198.tcl` (both lists; without a display rows
W1 to W3 and D1 hold `window`). W1 the first tab, W2 a second tab, W3 the file gone, W4 a
window of its own, W5 the strip taken down, D1 the way down refused in a tab, D2 in a
window of its own. The rows of `test_way_up_short_form_says_tab_2102.tcl`,
`test_level_file_of_another_session_1999.tcl` and
`test_descend_refused_without_autosave_1951.tcl` that pinned `this window` in these
sentences read the word by the arm. The tip-of-the-day question is
`way-up-whole-sentence-says-tab`.
