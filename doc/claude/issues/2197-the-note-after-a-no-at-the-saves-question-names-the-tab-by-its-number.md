# 2197 — The note after a `No` at the save's question names the tab by its number

**STAMP:** `v1 claim=fixed tree=da2c31c76 stamped=2026-12-11 fix=taken open=1`

Item S of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `after-a-no-at-the-saves-question-this-tab-is-said-about-a-tab-no-longer-in-front`
(card O1 of the tabs join of the eleventh round; issues 2096 and 2098), answered `name`
under the user's words of 10 December 2026 ("just go with your recommendation for all").
The receipt is `doc/claude/left_1915_batch/receipts/R12-S-fix.md`.

## What a designer did and saw

One bench in two tabs, an edit in each. File > `Quit Xschem` pressed in tab [3]: `Yes` for
tab [3], `Yes` for tab [4], and `No` at `Another tab or window of this xschem has saved
'tb.sch' since this tab read it.` The Quit stops and, as a Quit that stops always did, tab
[3] comes back in front. The Command window then read

`Not saved: another tab or window of this xschem has saved 'tb.sch' since this tab read it. The file is as it was saved there, and this tab keeps its sheet. To keep both, save this tab's sheet under another name (File > Save as).`

`this tab` is tab [4]; the tab in front is [3], whose File > `Save as` writes the sheet
that is in the file already. The same after the tab menu's `Save` on a tab that is not in
front. Nothing was lost: tab [4] keeps its `*` and its autosave file.

## What it does now

The note names the tab the question was asked of by the number its title bar shows and
Quit's question names, and says to go there first (`save_saved_elsewhere_note`,
`src/xschem.tcl`):

`Not saved: another tab or window of this xschem has saved 'tb.sch' since tab [4] read it. The file is as it was saved there, and tab [4] keeps its sheet. To keep both, go to that tab and save its sheet under another name (File > Save as).`

A window of its own (the Descend form's `New window`, or the tabbed interface off) is
named `window [4]`, and the note ends `go to that window and save its sheet under another
name (File > Save as).` The words are those of the line Quit's question adds
(`hierarchy_tab_words`).

Words only. What is asked, what a `Yes` and a `No` write and keep, the tab that is in front
after a Quit that stops, and the line of the session log are as they were.

The cure the note names was followed off screen: the tab it names brought in front (its
title bar shows the number the note said), File > `Save as` under another name: the cell
holds the first tab's sheet, the new file the second tab's.

## Limits

- **The question itself names no number.** The box `Another tab or window of this
  xschem has saved 'tb.sch' since this tab read it. Save this tab's sheet over it? ...`
  says `this tab`, or `this window` for a sheet in a window of its own or with the tab
  strip off: the word of the note that follows a `No`, chosen by the same helper
  (`save_saved_elsewhere_who`), so that the two read as one thought. Words only. At a Quit
  the tab it asks about is in front while the box is up; at the tab menu's `Save` on a tab
  that is not in front the box stands over another tab (the title bar shows the asked
  tab's number while the box is up).
- **A sheet whose window carries no number** (none was met; the engine numbers every
  schematic window) is spoken of as before, `this tab`.
- **With no display** nothing is asked and nothing is said, as before.

## Open (the user's to decide)

1. The question's own words at the tab menu's `Save` on a tab that is not in front: name
   the tab by its number there too, or leave it (the card names the note).

## Suite

`tests/headless/test_save_note_names_the_tab_2197.tcl` (both lists; without a display row
S1 alone). Q1 the card's road, Q2 the cure followed, T1 the tab menu's `Save` on a tab not
in front, F1 File > Save in the tab in front, W1 a window of its own; K1 to K3 the
question's own words: `this tab` in a tab, `this window` in a window of its own and in the
main window with the tab strip off. The rows of
`test_save_asks_after_another_tabs_save_2096.tcl` and
`test_no_at_a_save_writes_autosave_2098.tcl` that quoted the note read the new words. The
tip-of-the-day question is `save-note-after-no-names-the-tab`.
