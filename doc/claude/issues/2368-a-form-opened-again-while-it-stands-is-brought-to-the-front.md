# 2368 — A form opened again while it stands is brought to the front (the editor of a block's own subcircuit text, the Utile stimuli editor)

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=3`

Two forms were made again while their window stood: the text editor that the button `Sch`
opens for a block whose symbol carries its own subcircuit text (`spice_sym_def`), in the
Cellview window (`cellview` typed at the prompt) and in the Hierarchy window (`traversal`),
and Simulation > `Utile Stimuli Editor (GUI)`. Now each asks first whether its window
stands, brings it to the front and does nothing else. Suite:
`tests/headless/test_form_opened_again_2368.tcl` (registered, both lists).

## What a designer did and saw

Measured on the code before, on a private display, the buttons pressed by real clicks
(the stimuli entry by the menu's own `invoke`):

| what was done | what came |
|---|---|
| Cellview window, `Sch` of a block; `Sch` of the SAME block again while the editor stood; the editor left by Cancel | an error box (`Error: window name "editdata" already exists in pa...`). After the editor was closed the busy mark of the sheet's window read 1 and stayed: a click on a wire selected nothing for the rest of the session. Ctrl-a still selected everything (the engine skips, while a window is busy, every click and only the keys it marks for that) |
| the same, the second press on ANOTHER block's `Sch`; the editor left by Cancel | the same box and the same dead sheet, and the first block's symbol file was written with the other block's subcircuit text, with no word |
| Hierarchy window, `Sch` of a block twice | the same box, the same dead sheet |
| `editdata abc` typed in the Command window while the editor of a block stood; the editor left by Cancel | no box (the Command window shows the error), `# failed: editdata abc` in the session log, the same dead sheet, and the block's symbol file written with `abc` in the place of its subcircuit text |
| Simulation > `Utile Stimuli Editor (GUI)` picked again while its window stood | an error box (`Error: window name "inutile" already exists in par...`); the session log held, after the first pick's line, `# failed:` and under it the entry's command once more as a live line. No busy mark was left (no caller asks this form to wait) |

Controls of the same run: the mark read 0 at the start, and 0 after ONE editor opened and
left by Cancel, with the click selecting the wire.

## Why

`editdata` wrote the text it was given into the slot both calls answer from
(`tctx::retval`), took the busy mark (`xschem wait_mark`) and then made its window. The
window's name was taken, the making raised, and the mark was never given back. The editor
that stood, left by Cancel, then answered with what the slot held: the second call's text.
`cellview_edit_item` took that for an edit and saved it into the first block's symbol file.
`inutile` made its window with no question; the menu's wrapper wrote the entry's command
as a failed line, and that command is two lines long.

## What is built (`src/xschem.tcl`: `editdata`, `inutile`)

One line at the head of each proc, before the slot is written and before the mark is
taken: where the form's window stands it is brought to the front (`raise`; the keyboard is
not moved, nothing is grabbed), a wrapper that writes the press into the session log is
told that the door did nothing (`door_press_declined`), and the proc returns as it returns
for a form that was left. For `editdata` that is the text the call was given, unchanged:
`cellview_edit_item` finds no edit and loads, saves and changes nothing; the Hierarchy
window's two calls and `file_chooser_edit_paths` read no answer. The busy mark's own
mechanics are not touched.

The session log: the buttons of the two windows have no wrapper and leave no line, before
and after. A line `editdata abc` typed while an editor stands leaves `# declined: editdata
abc`. The stimuli entry's second pick leaves `# declined: inutile [xschem get
current_dirname]/stimuli.[file rootname [file tail [xschem get schname]]]` and no live line.

## Limits

- **The editor's answer still lies in a slot that other forms write** (Open 1): measured
  after this change, by script.
- **Where no display is** `editdata` raises at the making of its window, as before, and the
  busy mark it took stays (it read 1 after the call, before and after this change). No
  button leads there; a script's call does. `inutile` raises there too and takes no mark.
- **The stimuli window keeps the file it was opened with.** Picked again from another sheet
  it comes to the front as it is. Read in the code, not driven.
- **`Show resulting XSCHEM_LIBRARY_PATH`** of the library paths form closes an editor that
  stands and opens its own, as before. Read in the code, not driven.
- **The first pick's line of the stimuli entry is live, as before**: given again it opens
  the window, which does not wait.
- **Which keys are dead under a mark that was left** was measured for Ctrl-a alone (it
  acts).

## Rows

`tests/headless/test_form_opened_again_2368.tcl`. With a display, each in a fresh xschem
with a home, a session log and a copy of the fixture of its own: the Cellview window's
`Sch` pressed again on the same block, after a control of one editor opened and left (no
error box, one editor that shows what it showed, brought to the front, no call of `focus`
or `grab` inside the second call, the mark at 0 and a click and Ctrl-a that select after
the editor is left, both symbol files as they were, no line in the log); the `Sch` of
another block pressed under the first block's editor (neither symbol file written); the
Hierarchy window's `Sch` again; `editdata abc` typed in the Command window under a block's
editor (the same, and the typed line's comment in the log); the stimuli entry picked again (no box, one window, the
first pick's line and the comment, the sheet answers, no stimuli file made). On every arm:
where no display is each form raises at the making of its window and not at the question
whether it stands; nothing is left beside the fixtures; the test home and the pointer as
the suite found them. The no-display arm has no row that was red on the code before: its
first row is a fence against a question asked without its guard.

## Open

1. **The editor's answer and every other form's share one slot.** Measured after this
   change (by script: the button, the entry and the form's OK invoked): the Cellview
   window's `Sch` of a block, then, while the editor stands, Symbol > `Set symbol width`
   answered 77, then the editor left by Cancel: the block's symbol file is written with
   `spice_sym_def=77` and the subcircuit text is gone from the file, with no word. Older
   than this issue and not cured by it. The cure: the editor keeps its answer in a slot of
   its own call (a few lines of `editdata`; the form of the library paths that closes a
   standing editor needs the slot per call). The other way: `cellview_edit_item` saves
   only on the editor's OK.
2. **The mark where no display is** (the second limit): left. The other way: `editdata`
   answers the text it was given where no window can be made, and takes no mark.
3. **The stimuli window and another sheet** (the third limit): left, the smallest. The
   other way: the window that stands is asked whether to load the other sheet's file.
