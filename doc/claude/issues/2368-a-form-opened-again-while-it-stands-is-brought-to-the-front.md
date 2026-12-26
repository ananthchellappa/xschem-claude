# 2368 — A form opened again while it stands is brought to the front, and the editor of a block's own subcircuit text answers with its own text (the editor, the Utile stimuli editor)

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=4`

Two forms were made again while their window stood: the text editor that the button `Sch`
opens for a block whose symbol carries its own subcircuit text (`spice_sym_def`), in the
Cellview window (`cellview` typed at the prompt) and in the Hierarchy window (`traversal`),
and Simulation > `Utile Stimuli Editor (GUI)`. Now each asks first whether its window
stands, brings it to the front and does nothing else. And the editor, left by Cancel or by
its window's close, answered with whatever another form had left in a slot they share,
which the Cellview window saved into the block's symbol file. Now each call of the editor
answers with its own text. A window that was minimized is brought back before it is brought
to the front. And the editor asked for again for ANOTHER text than the one it shows says
one sentence, in the Command window and on the status line. Suite: `tests/headless/test_form_opened_again_2368.tcl`
(registered, both lists).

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

Measured with the question at the head of `editdata` in place and the editor still
answering from the slot the forms share (`tctx::retval`), the same way (the entry of the
Symbol menu by the menu's own `invoke`, the editor's window closed by script, every button
by real clicks):

| what was done | what came |
|---|---|
| Cellview window, `Sch` of a block; while the editor stood, Symbol > `Set symbol width`, 77, OK; the editor left by Cancel | the width was set, and the block's symbol file was saved once more with another text: `spice_sym_def=77` in the place of the subcircuit text, with no word |
| the same, the editor closed by its window | the same |
| Cellview window, `Sch` of a block; while the editor stood, the file chooser's `Edit library paths`, then `Show resulting XSCHEM_LIBRARY_PATH` (the editor that stood went, the paths' own came), that editor left by Cancel, the paths' form by Dismiss | the block's symbol file was saved once with the path's line (`set XSCHEM_LIBRARY_PATH {}` on a bench with no library path) in the place of the subcircuit text |
| a control: a line added in the editor, OK | the edit is in the block's symbol file, saved once |

Measured with the editor answering from a slot of its own, on a private display under the
window manager Openbox, by real clicks and real keys:

| what was done | what came |
|---|---|
| the editor minimized, the `Sch` of its block pressed again in the Cellview window | the editor stayed minimized: `wm state` read `iconic` and the window was not on the screen |
| the stimuli window minimized, its entry picked again on the menu bar | the same |
| Cellview window, `Sch` of a block; the `Sch` of ANOTHER block pressed while the editor stood | the editor of the first block came to the front with the first block's text under a title that named no block (`Symbol spice_sym_def attribute`), and nothing was said |
| Hierarchy window, `Sch` of a block; a line typed into the editor; OK | the block's symbol file is byte for byte as it was, nothing is saved, and nothing is said: no line in the Command window, none on the status line, no box (a limit, below) |

## Why

`editdata` wrote the text it was given into the slot both calls answer from
(`tctx::retval`), took the busy mark (`xschem wait_mark`) and then made its window. The
window's name was taken, the making raised, and the mark was never given back. The editor
that stood, left by Cancel, then answered with what the slot held: the second call's text.
`cellview_edit_item` took that for an edit and saved it into the first block's symbol file.
`inutile` made its window with no question; the menu's wrapper wrote the entry's command
as a failed line, and that command is two lines long.

The editor's answer was read from `tctx::retval` when its window had gone. Other forms
answer from that slot too, and the editor holds no grab: a form answered while it stood
left its value there (`input_line`), and the paths' form (`file_chooser_edit_paths`)
closes an editor that stands and opens its own, whose text went there, while the first
call still waited. `cellview_edit_item` saves whatever differs from the attribute.

## What is built (`src/xschem.tcl`: `editdata`, `inutile`)

One line at the head of each proc, before the slot is written and before the mark is
taken: where the form's window stands it is brought to the front (`raise`; the keyboard is
not moved, nothing is grabbed), a wrapper that writes the press into the session log is
told that the door did nothing (`door_press_declined`), and the proc returns as it returns
for a form that was left. For `editdata` that is the text the call was given, unchanged:
`cellview_edit_item` finds no edit and loads, saves and changes nothing; the Hierarchy
window's two calls and `file_chooser_edit_paths` read no answer. The busy mark's own
mechanics are not touched.

A window that was minimized is brought back first (`wm deiconify`, only where `wm state`
says `iconic`), then brought to the front: raised alone it stayed minimized.

The editor asked for again for another text (`editdata_other_text_say`): the editor keeps
the text its standing call was given (`::editdata_shows`), and a call that finds the window
standing and was given another text says ``The editor is still open on `<the editor's
title>` and shows that text, not the one asked for now: close it with OK or Cancel, then
ask again.`` in the Command window, and a short form with the way out first on the status
line. Given the same text the call says nothing, as before. The title names the block
where the call knows its name without a new argument: the `Sch` buttons of the Cellview
window (`cellview_edit_item`) and of the Hierarchy window (`hier_traversal`) write `Symbol
spice_sym_def attribute: <the symbol>` (the Hierarchy window `Instance spice_sym_def
attribute: <the instance>` where the text is the instance's own). A line `editdata <text>`
typed at the prompt has the title it has (`Edit data`). The sentence goes to the Command
window and the status line alone: the session log gets no line of it.

The editor's own answer (`editdata` and its OK button, nothing else): each call has a slot
of its own. It holds the text the call was given; the editor's OK writes the edited text
into it; the call answers from it and from nothing else. So Cancel and the window's close
answer the text that was given, whatever another form did meanwhile, and no caller is
changed: `cellview_edit_item` takes the answer of its call, the Hierarchy window's two
calls and `file_chooser_edit_paths` read none, and no caller reads the shared slot for
the editor's answer. The shared slot is still written as it was (at the editor's opening
and by its OK).

The session log: the buttons of the two windows have no wrapper and leave no line, before
and after. A line `editdata abc` typed while an editor stands leaves `# declined: editdata
abc`. The stimuli entry's second pick leaves `# declined: inutile [xschem get
current_dirname]/stimuli.[file rootname [file tail [xschem get schname]]]` and no live line.

## Limits

- **The editor still writes the shared slot**, at its opening and by its OK, as before
  (Open 3). No caller of the editor reads it there. Looked for: every line that names
  `editdata` in the tree's `*.tcl`, `*.c`, `*.h`, `*.awk`, `*.py`, `*.sh`, `*.csv` and
  `xschemrc` outside `doc/`: its callers are `cellview_edit_item` (it takes the call's own
  answer), the `Sch` button that `hier_traversal` builds and `file_chooser_edit_paths`
  (both read no answer). What does read the slot is a form that was opened BEFORE the
  editor and still waits when the editor is left: the sheet's own property form
  (`text_line_legacy`), Properties > `Edit Header/License text`
  (`update_schematic_header`), a wire's property form (`text_line_slick`, read by the
  engine's `edit_wire_property`) and Tools > `Insert text` (`enter_text`, read by the
  engine's `place_text`). Walked by real presses: `q` with nothing selected, the `Sch` of a
  block in the Cellview window, the property form closed by its window, the editor left by
  Cancel: the sheet's own property is then the block's subcircuit text, with no word.
  That is issue 2369, cured from those forms' side.
- **The Hierarchy window's editor drops an edit that is confirmed by OK** (the table above;
  Open 4). Its button reads no answer, before and after this issue; the Cellview window's
  button saves the edit. Driven once, on the code as it is now.
  (Since issue 2383 that editor is for reading only: no OK, a text that takes no typing, and
  one sentence in it that names where the text is edited.)
- **Where no display is** `editdata` raises at the making of its window, as before, and the
  busy mark it took stays (it read 1 after the call, before and after this change). No
  button leads there; a script's call does. `inutile` raises there too: asked as the menu's
  entry asks it, it takes no mark; asked with `wait` it takes the mark first and leaves it,
  as `editdata` does (row `N2-2368`).
- **The sentence compares texts, not blocks.** Two blocks that carry the same subcircuit
  text bring the editor to the front with no sentence; the title still names the first.
  And it compares with the text the editor was given, not with what was typed into it
  since.
- **A window that is not minimized but out of sight another way** (another workspace, a
  window manager's shade) is raised as before and nothing else. Not driven.
- **The stimuli window keeps the file it was opened with.** Picked again from another sheet
  it comes to the front as it is. Read in the code, not driven.
  (Since issue 2382 the window stands for the file its last `Save` or `Reload` was given, and
  its title names that file; picked again while it stands it still comes to the front as it
  is.)
- **`Show resulting XSCHEM_LIBRARY_PATH`** of the library paths form closes an editor that
  stands and opens its own, as before. By the code, an edit typed into the editor that
  went is lost with it, with no word (not driven with an edit typed); its caller is
  answered the text it was given.
- **Another tab in front when the editor is left**: `cellview_edit_item` says so and saves
  nothing, as before. Read in the code, not driven.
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
editor (the same, and the typed line's comment in the log); the stimuli entry picked again
(no box, one window, the first pick's line and the comment, the sheet answers, no stimuli
file made); Symbol > `Set symbol width` answered while a block's editor stands and the
editor left by Cancel, and by its window's close (the width set, the block's symbol file
byte for byte as it was, nothing saved); a line added in the editor and OK (the edit in
the file, saved once); the library paths' form under a block's editor (one editor, the
paths' own; the file byte for byte as it was, nothing saved). What is said at the second
ask is read in the same rows, from the Command window's pane and the status line: one
sentence where another text was asked for (another block's `Sch`, the typed line), nothing
where the same text was (the same block's `Sch`, in either window). The status line's
sentence is compared word for word: it names the editor that stands by its title. A second
editor in one session, asked again for another text (the sentence names the title of the
editor that stands now); a line typed into a block's editor and the same block's `Sch`
pressed again (nothing is said: the text that was asked for is the same); the titles the
Hierarchy window gives the editor (a symbol's own text by the symbol's name, an instance's
own text by the instance's name). The editor minimized
and its `Sch` pressed again, the stimuli window minimized and its entry picked again on
the menu bar by real clicks: the window is back (`wm state`), on the screen and in front;
each row names the window manager that was live and prints `skip:` where none minimizes a
window. A line typed into a block's editor by real keys and the editor left by Cancel, by
the key Escape, by the window manager's close (`Alt-F4`): the file byte for byte as it
was, nothing saved. `inutile <file> wait` asked by a script while the stimuli window
stands: the mark as it was. On every arm:
where no display is each form raises at the making of its window and not at the question
whether it stands, and the busy mark there is as the limit above says; nothing is left
beside the fixtures; the test home and the pointer as the suite found them. The no-display
arm has no row that was red on the code before: its first row is a fence against a
question asked without its guard, its second states a limit.

## Open

1. **The mark where no display is** (the second limit): left. The other way: `editdata`
   answers the text it was given where no window can be made, and takes no mark.
2. **The stimuli window and another sheet** (the third limit): left, the smallest. The
   other way: the window that stands is asked whether to load the other sheet's file.
3. **The shared slot is still written by the editor** (the first limit): left, so that a
   script that reads `tctx::retval` after `editdata` finds what it found. The forms that
   wait under the editor and read the slot were walked (the first limit) and are issue
   2369: each of them is to answer with what its own buttons gave, whatever was written
   into the slot while it waited.
4. **The Hierarchy window's editor drops an edit confirmed by OK** (the second limit): an
   older thing beside this issue, left. The ways: the button saves the edit as the Cellview
   window's does; or its editor is read-only and says so.
   (Issue 2383 built the second way, and says why not the first.)
