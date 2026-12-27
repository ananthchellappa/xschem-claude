# R15-B10h: the stimuli editor's Save writes the file that was named (issue 2382); the Hierarchy window's editor is for reading only (issue 2383); no road of the two windows reads a sheet again over its unsaved edits (issue 2398)

Three issues, one commit each. Procs changed or added, by full name:

- issue 2382, `src/xschem.tcl`: `inutile` (changed: its three buttons' commands, one call,
  one comment), `inutile_line` (changed: its answer), `inutile_named`, `inutile_stands_for`,
  `inutile_say` (new).
- issue 2383: in the second part of this file.
- issue 2398 (a third commit): in the third part of this file.
- a fourth commit for the three issues, after a second reading: in the fourth part.
- a fifth, small commit after a third reading: in the fifth part.

# Part 1: issue 2382

## What a designer saw before

Simulation > `Utile Stimuli Editor (GUI)` opens a window on the sheet's stimuli file. Its
`Save` and `Reload` ask `Filename`, show the file's name and take another. Whatever name was
given, the file the window was opened with was written, and read: `other.stimuli` given,
`stimuli.tb` written, no `other.stimuli` made. A name in a folder that cannot be written,
no name at all and a bare name were the same: the first file was written, nothing was said.

Measured on the code before with the suite's own file run through that tree's launcher on a
private display, every press and key a real one (the menu bar's entry by two clicks, the
buttons, the question's OK, the name by End, BackSpace and letters, the corner by Alt+F4).
The table of every answer of the question is in the issue file.

One more thing came out of the measurement: with the stimuli window closed by its corner
while the `Save` question stood, the question's Return gave Tk's error box and left the
first file EMPTY (the file was opened for writing before the text was asked for).

## The cause

`inutile` made the commands of `Save`, `Reload` and `Translate` as strings with the name
it was called with written into them. `Save` and `Reload` put the answer of the question
into a variable (`filename`, at the top level) that nothing read.

## What changed

- `inutile`: the window keeps the file it stands for in `::inutile_file`
  (`inutile_stands_for`, called once when the window is made). `Translate` reads it when it
  is pressed; `Save` and `Reload` call `inutile_named save` and `inutile_named load`.
- `inutile_named`: asks the question with the window's file shown (the question itself,
  `inutile_line`, is not changed), writes or reads the file that was named, and on success
  makes the window stand for it by its whole path (`file normalize`). A write or a read
  that raises changes nothing and says one sentence; so does no name at all, and so does a
  stimuli window that went while the question stood.
- `inutile_stands_for`: the variable, and the title `<the file's last part> - (IN)UTILE
  (Stefan Schippers, sschippe) - <the file>`.
- `inutile_say`: the sentence in the Command window (`ciw_echo`, the colour of an error)
  and in a box over the stimuli window (`tk_messageBox`).
- `inutile_line` (the question): it answers with what its own OK or Return gave, and closed
  by its corner with the name it showed. It reads that name from `tctx::retval`, a slot
  other forms write; before, its answer went nowhere, now it names the file that is
  written, so what another form left in the slot while the question stood must not be
  taken for a name.

## Rows and sentences that held the opposite

Looked for with `/usr/bin/grep -rn` under `tests/`, `src/startup_quiz_bank.tcl`,
`doc/claude/TEST_LESSONS.md` and the issue files: the title's words `(IN)UTILE`, the
buttons' paths, `inutile_line`, `inutile_write_data`, `inutile_read_data`,
`inutile_translate`, and the words `stimuli editor` and `Utile Stimuli`. No row reads the
title, the three buttons or the question. Issue 2368's file says in its Limits `The stimuli
window keeps the file it was opened with`: a line is added under it. The comment of that
issue in `inutile` said the same and is reworded. Issue 2160's suite calls
`inutile_translate` by itself: not touched.

## Rows

`tests/headless/test_stimuli_save_named_file_2382.tcl`, registered in both lists beside
issue 2368's suite. Red on the code before means: the suite's file of this copy run through
`/home/analog/g15pk`'s launcher on the display arm.

| row | what | on the code before |
|---|---|---|
| N1 | no display: the window cannot be made | green (as before) |
| S1, S2 | another name, Return and OK: the named file holds the word, the first file byte for byte, the next Save and Translate name the new file | RED |
| S3, S3b, S4 | the same name by Return and by OK; a sheet with no stimuli file yet | green (as before) |
| S5 | another name typed, the question closed by its corner: the window's file is written | green (as before) |
| S14 | another name typed, the slot written by script while the question stands, the corner: the window's file is written and no file of the slot's name is made | green (the answer went nowhere); red with fault m9 |
| S6 | the name of another file that is there: written over, the first file as it was | RED |
| S7, S8, S9 (and -c) | a folder that takes no new file, a folder that is not there, no name: the box's sentence, the Command window's, nothing written | RED |
| S10 | a bare name: made in the folder xschem works in, the whole path in the next question | RED |
| S11 | the titles at the opening and after the Save, of the ten second xschems | RED |
| S12 | the window opened again stands for the sheet's file | RED (its first title) |
| S13 | the stimuli window closed under its question: one sentence, nothing written | RED (the error box, the first file emptied) |
| L1 | Reload, another file's name | RED |
| L2 | Reload, the same name | green (as before) |
| L3 (and -c), L4 | Reload, a file that is not there; the titles after a Reload | RED |
| Z, H | nothing left behind; the test home and the pointer as found | green |

## Faults put in, each seen red

Each put into `src/xschem.tcl` alone, the suite run on the display arm, the cured file put
back and compared.

| fault | rows red |
|---|---|
| m1: `Save` writes the window's file, not the named one | S1 S2 S6 S7 S7-c S8 S8-c S10 S11 S12 |
| m2: after a `Save` or `Reload` the window does not stand for the named file | S1 S2 S6 S10 S11 S12 L1 L4 |
| m3: a write or a read that raises is not caught | S7 S7-c S8 S8-c L3 L3-c |
| m4: the window stands for the name as it was typed, not for its whole path | S10 S11 |
| m5: no guard for a stimuli window that went under its question | S13 |
| m6: the window made again keeps the file of the window before | S12 |
| m7: no name is handed on to the write | S9 S9-c |
| m8: `Reload` reads the window's file, not the named one | L1 L3 L3-c L4 |
| m9: the question closed by its corner answers from the shared slot | S14 |

## States beside the item that were tried

- The window picked again while it stands, and minimized: issue 2368's rows U and M2, green.
- The window opened again after a Save under another name: row S12.
- A sheet with no stimuli file yet: row S3b.
- The question left by Return, by OK and by its corner: rows S1 to S5.
- The stimuli window closed while the question stands: row S13.
- No display: row N1. A session log: the `--logdir` arm; the buttons write no line, before
  and after.

Not tried: a second schematic window or another tab in front while the question stands
(the question holds the pointer and the keys); the call `inutile <file> wait`; the windows
of `include` lines; `Translate` with a file that cannot be written; a full disk.

## The suites near the change, on three arms

Each alone through `tests/headless/run_suites.sh`, a private display at 1920x1080 under
Openbox, checks passed (26 December 2026, all green):

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_stimuli_save_named_file_2382` | 3 | 26 | 26 |
| `test_form_opened_again_2368` | 4 | 22 | 22 |
| `test_form_own_answer_2369` | 4 | 48 | 48 |
| `test_working_folder_put_back_2160` | 14 | 18 | 18 |

The new suite also in a test home that an earlier suite had used, and at 1366x768: 26 and
26. Its `skip:` line: one, on the arm with no display, for rows S and L. On the code
before, display arm: 17 failed, 9 passed (the table above).

Without a display, green: `test_startup_quiz`, `test_selflog_grep_guard`,
`test_home_isolation`, `test_issue_stamp`, `test_registered_banner_1626`,
`test_no_untitled_litter`, `test_ase_saved_results_1705`.

Not run: the whole regression (it is run after the join).

## Quiz

`stimuli-save-writes-the-named-file`, topic `A form's answer`.

## Decisions that are the user's

1. The question closed by its corner still writes the window's file (as before). The other
   way: it writes nothing.
2. A named file that is there is written over with no question. The other way: one question.
3. A bare name is read against the folder xschem works in. The other way: beside the
   window's file.
4. The sentence of a failed Save or Reload is a box over the stimuli window and a line in
   the Command window. The other way: the Command window and the schematic window's status
   line, no box.
5. The title's form.
6. `Reload` is cured with `Save`: it had the same cause, and left alone it would have read
   the first file under the title of another.

## What nobody asked for and a designer can notice

The title of the stimuli window names its file. `Reload` reads the file that was named. The
top-level variable `filename` is no longer written by the two buttons.

# Part 2: issue 2383

Procs changed or added, by full name (`src/xschem.tcl`): `editdata` (changed: a fifth word,
the editor for reading), `editdata_other_text_say` (changed: a second word, the one button
of such an editor), `hier_traversal` (changed: the two calls its `Sch` button makes),
`traversal_editor_reads` (new).

## What a designer saw before

Hierarchy window (`traversal` typed at the prompt), `Sch` of a block that carries its own
subcircuit text: an editor with OK and Cancel. Letters typed into it, OK: nothing saved,
nothing in memory, nothing said. Measured for both calls of that button (the symbol's
text, the instance's own), by real clicks and keys, on the code before.

## What was measured beside it, and what it decided

The Cellview window's `Sch` opens the same editor and takes its answer
(`cellview_edit_item`). With an edit confirmed by OK it loads the symbol into the window,
changes it, saves it (`xschem save fast`: the symbol file is written), loads the sheet
again FROM ITS FILE and reloads the symbols. Measured:

- a clean sheet: the symbol file holds the edit, saved once; the text in memory is the new
  one; the unsaved mark reads 0; `u` changes nothing of it;
- a wire drawn and not saved after the Cellview window was opened: the symbol file is
  written **and the wire is gone**, the unsaved mark reads 0 under a title that still shows
  `*`, and `u` does not bring the wire back. With the autosave on the same; the autosave
  file beside the sheet still holds the wire.

So the Hierarchy window's calls cannot take the answer through that code with nothing lost
and nothing written unasked. The instance's own text adds a second reason (it lives on a
sheet that need not be the one in the window: row H9), and both share a third (the text
the button shows is the text of the walk that made the window). Built: the editor is
opened for reading only and says where the text is edited. The loss on the Cellview
window's road is older and is not changed; it is written down in the issue file's open
list.

## What changed

- `editdata`: a fifth word, `reads`. Given, it is the sentence shown above the text; the
  editor then has no OK, its other button says `Close`, and its text is set to take no
  typing once it is filled. The sentence is a label packed before the text, wrapped to the
  window's width at every change of size. Not given, the editor is as it was.
- `hier_traversal`: the two calls of the `Sch` button hand over the sentence
  (`traversal_editor_reads`): for the symbol's text the road by the row's `Sym` and the
  symbol's own form; for the instance's text the instance's form on its sheet, with the
  instance's name and the last part of the sheet's file name.
- `editdata_other_text_say`: asked for another text while an editor for reading stands, the
  sentence of issue 2368 says `close it with Close` in the place of `close it with OK or
  Cancel`. For the editor with OK the sentence is word for word as it was.

## A cure that was written down and not built

A block whose symbol and whose instance both carry a text reads `defined in instance
spice_sym_def` in its row, and the `Sch` shows the symbol's text. Showing the instance's
first looked like the cure of a wrong pointer. Measured first (row N2): the netlist of
such a block holds the symbol's text, so the button and the sentence already name the
text that counts there. Nothing was changed; the issue file's Limits say it, with what was
not measured (an instance that also names a schematic of its own).

## Rows and sentences that held the opposite

`/usr/bin/grep -rn` under `tests/`, the quiz bank and the issue files for `editdata`,
`.editdata.buttons`, `Hierarchy window`, `traversal`, `spice_sym_def attribute`: issue
2368's suite presses the Hierarchy window's `Sch` in two rows (again on the same block;
the two titles) and leaves the editor by `.editdata.buttons.cancel`, which is still there.
It has no row that states the dropped edit (the issue file says "driven once"), so no row
of it is turned; its file gets a line under the limit and under entry 4 of its open list.
Its quiz question's proof reads two pieces of text of `editdata` and of
`editdata_other_text_say`: both are still there, word for word.

## Rows

`tests/headless/test_hierarchy_editor_reads_only_2383.tcl`, registered in both lists after
issue 2382's suite. Red on the code before means: the suite's file of this copy run
through `/home/analog/g15pk`'s launcher on the display arm.

| row | what | on the code before |
|---|---|---|
| N1 | no display: the editor raises at the making of its window, also when asked for reading only | RED (the fifth word is not taken) |
| N2 | a control: the netlist of a block that carries both texts holds the symbol's | green |
| H1, H2 | `Sch` of a block whose symbol carries the text, and of one whose instance carries its own: no OK, `Close`, a text that takes no typing, the sentence word for word, in view also dragged short; real letters are not in the text; nothing changed, saved or said | RED |
| H3, H4 | the editor left by Escape and by its corner: the same | RED |
| H5 | a wire drawn and not saved while the Hierarchy window stands: it and the unsaved mark stay, nothing written | RED (the editor's shape) |
| H5-u | then `u` takes back the wire and nothing else | green (as before) |
| H6 | another block's `Sch` under the editor: the sentence of issue 2368 names `Close` | RED |
| H7 | `Copy to clipboard` after the letters: the block's text, none of the letters | RED (the letters are in it) |
| H8 | a block that carries both texts: the symbol's text and the symbol's sentence | RED (the editor's shape) |
| H9 | a block one level down: the sentence names the sheet the instance is on, not the one in the window | RED (the editor's shape) |
| R1 | the road of the symbol's sentence by hand (`Sym`, a click, `q`, the form's text, OK, Ctrl-s): the symbol file holds the edit | green (a control) |
| R2 | the road of the instance's sentence by hand (a click on the instance, `q`, the form's line, OK): the instance holds the edit, the sheet is marked | green (a control) |
| C1, C2 | controls: the Cellview window's editor takes typing and its OK saves; the editor of a typed line takes typing | green |
| Z, Y | nothing left behind; the test home and the pointer as found | green |

## Faults put in, each seen red

Each put into `src/xschem.tcl` alone, the suite run on the display arm, the cured file put
back and compared.

| fault | rows red |
|---|---|
| n1: the text still takes typing | H1 H2 H3 H4 H5 H7 H8 H9 |
| n2: the OK stays | H1 H2 H3 H4 H5 H8 H9 |
| n3: the other button still says Cancel | H1 H2 H3 H4 H5 H8 H9 |
| n4: the sentence is made and not shown | H1 H2 H3 H4 H5 H8 H9 |
| n5: the call for a symbol's text hands over no sentence | H1 H3 H4 H5 H6 H7 H8 |
| n6: the call for an instance's text hands over no sentence | H2 H7 H9 |
| n7: the sentence of issue 2368 is not told which editor stands | H6 |
| n8: the instance's sentence names its sheet by the whole path | H2 H9 |
| n9: the sentence does not wrap with the window | H1 H2 H3 H4 H5 H8 H9 |
| n10: the sentence is put under the text | H1 H2 H3 H4 H5 H8 H9 |
| n11: the `Sch` asks for the instance's text first | H8 |

## States beside the item that were tried

- The editor asked for again while it stands, for the same text and for another: issue
  2368's rows, green; row H6.
- The editor left by its button, by Escape, by its corner: rows H1, H3, H4.
- An edit of the sheet that is not saved: rows H5, H5-u.
- The window dragged short (four lines, thirty letters) and a screen of 1366x768: the
  sentence and `Close` whole and inside.
- A block one level down; a block that carries both texts: rows H9, H8.
- No display: rows N1, N2. A session log: the `--logdir` arm.

Not tried: the editor for reading minimized (issue 2368's row M-2368-1, for the Cellview
window's editor, covers the code that brings it back); a second schematic window; a tab switched while the editor stands;
an instance name with brackets in the sentence; an instance that carries its own text and
names a schematic of its own; the detached windows of the non-tabbed interface (the row
R1 follows `Sym` into a tab).

## The suites near the change, on three arms

Each alone through `tests/headless/run_suites.sh`, a private display at 1920x1080 under
Openbox, checks passed (26 December 2026):

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_hierarchy_editor_reads_only_2383` | 4 | 18 | 18 |
| `test_form_opened_again_2368` | 4 | 22 | 22 |
| `test_form_own_answer_2369` | 4 | 48 | 48 |
| `test_stimuli_save_named_file_2382` | 3 | 26 | 26 |
| `test_generator_paren_1604` | 41 | 46 | 46 |
| `test_level_file_of_another_session_1999` | 58 | 89 | 89 |
| `test_traversal_flag_leak` | skips itself (it needs a display) | 11 | 11 |
| `test_cellview_resolve`, `test_save_as_cellview`, `test_actionlog_suppress_gate` | pass | pass | pass |

All green. The new suite also in a test home that an earlier suite had used (18), at
1366x768 on the display arm and on the arm with a session log (18 and 18), and three times
on the arm with a session log (18 each). Its `skip:` line: one, on the arm with no display,
for rows H, R and C. On the code before: 10 failed and 8 passed on the display arm and on
the arm with a session log (the table above); with no display 1 failed (N1) and 3 passed.

A red of the suite's own making, found on the arm with a session log and cured in the
suite before the commit: row R1 clicked the symbol's sheet at a coordinate that the whole
view of the symbol does not reach, a place above the window. With no session log the key
`q` after it still reached the sheet; with one the click took the keyboard out of the
second xschem and no form came, every time. The click now asks for the drawing area at its
place first, and the empty place is taken inside the corner of the drawing area. The
eleven faults above were put in again after that change, with the same rows red.

A second one: at 1366x768 the suite itself had put the editor partly off the screen (a
place chosen for 1920x1080) before it measured whether the sentence is in view. It now
measures where the window manager put the editor, and then moves it.

Without a display, green: `test_startup_quiz`, `test_selflog_grep_guard`,
`test_home_isolation`, `test_issue_stamp`, `test_registered_banner_1626`,
`test_no_untitled_litter`, `test_ase_saved_results_1705`.

Not run: the whole regression (it is run after the join).

## Quiz

`hierarchy-editor-reads-only`, topic `A form's answer`.

## Decisions that are the user's

1. Reading only, or an OK that writes the edit back. Built: reading only, for both kinds
   of text. The other way needs the Cellview window's road to keep the sheet's unsaved
   edits first.
2. The Cellview window's `Sch`, an edit and OK lose the sheet's unsaved edits. Older, not
   changed. It needs an issue of its own.
3. The words of the two sentences, and whether the title should say that the editor reads
   only.

## What nobody asked for and a designer can notice

The button that leaves the editor of the Hierarchy window says `Close`. The sentence of
issue 2368 names `Close` for that editor.

# Part 3: issue 2398

Procs changed or added, by full name (`src/xschem.tcl`): `sheet_unsaved_edits`,
`sheets_above_unsaved`, `unsaved_sheet_say`, `cellview_editor_reads` (new);
`cellview_edit_item`, `cellview_setlabels`, `cellview`, `traversal_setlabels`,
`hier_traversal` (changed: its `Upd` button's command).

## What a designer saw before

Three buttons changed a file by loading it into the window, saving it and loading the
sheet again from its file; an unsaved wire on the sheet was gone after each, with no word.
Measured on `f839aca9a` with real presses and keys, the autosave off and on:

| the button | what came |
|---|---|
| Cellview window, `Sch` of a block with its own text, letters, OK | the symbol's file written; the wire gone; the unsaved mark 0 under a title with `*`; `u` does not bring it back. The same with the wire drawn while the editor stands, and one level down |
| Cellview window, a block's line changed, `Update` | the symbol's file written; the wire gone; the mark 0 under `*`; `u` does not bring it back |
| Hierarchy window, a block's line changed, `Upd` | the sheet read again, changed and SAVED without the wire; the mark 0; `u` does not bring it back; with the autosave on the autosave file gone |
| the same, one level down on a saved sheet under an unsaved one | the sheet in the window becomes the top sheet; the sheet above is left, its wire only in its autosave file |

No other proc of `src/` has the shape (a load of another file, then a load of the sheet
again): `/usr/bin/grep -n 'xschem load .*\$current' src/*.tcl` names these three.

## What changed

Each road asks the engine's own mark of the sheet in the window first (`xschem get
modified`, at whatever level the window is); the Hierarchy window's `Upd`, whose loads set
the level to 0, also asks the engine's list of the levels above (`xschem get
unsaved_levels`). On a sheet with unsaved edits nothing is loaded, changed or written:

- `Sch` opens the editor of issue 2383 for reading, with one sentence that names the cure;
  the sheet is asked again when the editor's OK comes back with an edit;
- `Update` and `Upd` leave the changed line as typed and say one sentence in a box over
  their window and in the Command window; `Upd` does not make the Hierarchy window again.

On a saved sheet the three roads are as they were. The sentences are in the issue file.

The other cure (the symbol or another sheet's instance changed without loading it into the
window) is not as small and was not built.

## Rows

`tests/headless/test_no_reload_over_unsaved_edits_2398.tcl`, registered in both lists
after issue 2383's suite. "On the code before" is the whole `src/xschem.tcl` of `f839aca9a`
put back under the suite as it is committed, display arm.

| row | what | on the code before |
|---|---|---|
| N1 | no display: the two windows raise as before; the roads' question answers as the engine's mark does | RED (the question is not there) |
| E1, E2 | `Sch` on a sheet with an unsaved wire, autosave off and on: the editor for reading, its sentence in view, the wire kept, the mark and the title agree, `u` takes the wire back, nothing written | RED |
| E3 | the wire drawn while the editor stands, OK: nothing saved, one sentence in a box and in the Command window | RED |
| E4 | one level down: the same, the window stays one level down | RED |
| L1, L2 | `Update` with a changed line, autosave off and on: nothing changed, the line as typed, the box's sentence | RED |
| U1, U2 | `Upd` with a changed line, autosave off and on: nothing changed, the Hierarchy window stands with the line as typed, the box's sentence | RED |
| U3 | `Upd` one level down under an unsaved sheet: nothing changed, the way up shows that sheet with its wire | RED |
| C1, C2, C3 | the cure each sentence names, by hand (Ctrl-s, the button again): the change is in its file and the wire in the window and in the sheet's file | RED (the wire is in neither) |
| K1, K2, K3 | controls: the three roads on a saved sheet | green |
| Z, Y | nothing left behind; the test home and the pointer as found | green |

## Faults put in, each seen red

Each put into `src/xschem.tcl` alone, the suite run on the display arm, the cured file put
back and compared.

| fault | rows red |
|---|---|
| k0: the question always answers 0 | N1 E1 E2 E3 E4 L1 L2 U1 U2 C1 C2 C3 |
| k1: `Sch` does not ask at the press | E1 E2 E4 |
| k2: `Sch` does not ask again when the editor's answer comes back | E3 |
| k3: `Update` does not ask | L1 L2 C2 |
| k4: `Upd` does not ask | U1 U2 C3 |
| k5: `Upd` does not ask about the sheets above | U3 |
| k6: `Upd`, refused, still makes the Hierarchy window again | U1 U2 C3 Y |
| k7: the sentence has no box | E3 L1 L2 U1 U2 U3 |
| k8: the box is over the main window, not over the window of the button | E3 L1 L2 U1 U2 U3 |
| k9: `Upd`, refused for a sheet above, still makes the Hierarchy window again | U3 |

## The suites near the change, on three arms

Each alone through `tests/headless/run_suites.sh`, a private display at 1920x1080 under
Openbox, checks passed (26 December 2026):

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_no_reload_over_unsaved_edits_2398` | 3 | 18 | 18 |
| `test_stimuli_save_named_file_2382` | 3 | 26 | 26 |
| `test_hierarchy_editor_reads_only_2383` | 4 | 18 | 18 |
| `test_form_opened_again_2368` | 4 | 22 | 22 |
| `test_form_own_answer_2369` | 4 | 48 | 48 |
| `test_walk_keeps_unsaved_edit_1936` | 110 | 160 | 160 |
| `test_generator_paren_1604` | 41 | 46 | 46 |
| `test_level_file_of_another_session_1999` | 58 | 89 | 89 |
| `test_traversal_flag_leak` | skips itself (it needs a display) | 11 | 11 |
| `test_cellview_resolve`, `test_save_as_cellview`, `test_actionlog_suppress_gate` | pass | pass | pass |

All green. The new suite also at 1366x768 on the display arm and on the arm with a session
log (18 and 18) and in a test home that an earlier suite had used (18). Its `skip:` line:
one, on the arm with no display, for rows E, L, U, C and K. On the code before: 13 failed
and 5 passed on the display arm (the whole source of `f839aca9a` put back, and again
through the launcher of the landed code); with no display 1 failed (N1) and 2 passed.

Without a display, green: `test_startup_quiz`, `test_selflog_grep_guard`,
`test_home_isolation`, `test_issue_stamp`, `test_registered_banner_1626`,
`test_no_untitled_litter`.

Measured once by a probe and not a row: `Upd` with a line that was NOT changed, on a sheet
with an unsaved wire and the autosave off. The Hierarchy window is gone and issue 1936's
sentence comes in Tk's error box; the wire is kept and nothing is written. As before.

Not run: the whole regression (it is run after the join).

## Quiz

`cellview-sch-on-an-unsaved-sheet-reads-only`, topic `A form's answer`.

## Decisions that are the user's

1. The sentences of `Update`, `Upd` and of the late edit are a box over the window and a
   Command window line. The other way: the window's own bottom line.
2. The text typed in the editor is dropped, with a sentence, when the sheet got an edit
   while the editor stood. The other way: the editor is opened again on the typed text.
3. The words of the five sentences.
4. `Upd` one or more levels down makes the sheet in the window the top sheet also when
   every sheet is saved (older; a place lost, no edit). Left.

## What nobody asked for and a designer can notice

`Upd` of the Hierarchy window one level down is refused when a sheet above has unsaved
edits. The Cellview window's `Sch` says a sentence when the sheet was edited while its
editor stood.

# Part 4: a fourth commit for the three issues, after a second reading

A second reading of the three commits found no edit lost and no file written that the code
before did not write on a saved sheet. It found two faults of the middle kind and two small
ones, none in issue 2382's commit; and the four choices that issue 2382 had left open were
decided. Each finding was measured again before anything was changed. Procs changed, by
full name (`src/xschem.tcl`): `traversal_setlabels` (one condition, one word more that
the button `Upd` of `hier_traversal` gives), `cellview_editor_reads`
and `traversal_editor_reads` (words), `inutile_line` (a Cancel, the key Escape),
`inutile_named` (the question left with no answer; a name with no folder; one question
before another file is written over).

## What a designer saw before this commit

| what | on the landed code `5c4b0a0c4` | on the third commit `5a51ec8d2` |
|---|---|---|
| `traversal 0` typed on a SAVED sheet with two devices that are no blocks (issue 0610, open since August) | no box; the sheet's file saved twice, once for each such device: the same bytes, a new time stamp | the same |
| the same, a wire drawn before and not saved, the autosave on | no box; **the wire is gone** (`u` does not bring it back), the mark 0, the file saved twice | **two boxes**, one for each such device, about a line nobody typed (`NOT changed: the sheet tp.sch has unsaved edits; save it, then press Upd again (the line of R1 is left as typed).`); the wire kept, nothing written |
| the Cellview window's `Sch` on an unsaved sheet; the editor says `save it, then press Sch again`; a click on the sheet and Ctrl-s with the editor in view | (no such editor) | nothing is saved and nothing is said: the sheet's window takes no key while the editor stands |
| the Hierarchy window's `Sch` of a block whose instance carries the text; the editor says `on the sheet tc.sch select the instance x7 and press q`; done with the editor in view | (no such sentence) | nothing is selected, no form comes |
| the stimuli editor's `Save`, another name typed, the question closed by its corner | the first file written | the window's file written (the question has no Cancel) |
| `Save`, the name of another file that is there | the first file written | that file written over, unasked |
| `Save`, a bare name | the first file written | a file of that name in the folder xschem works in |

## What changed

- **A line is applied only by a press of `Upd`, never while the window is made**
  (`traversal_setlabels`), and a press with an empty line applies nothing where the
  instance names no schematic of its own (the guard issue 0610 named). `traversal 0`
  writes no file and puts up no box, on a saved sheet and on an unsaved one. Issue 0610's
  file has one line that says so.
- **What the guard by its letter would have taken away, measured first.** "No write for a
  row whose line is empty" was put in and two rows run on the landed code: a block's line
  emptied and `Upd`, where the instance names a schematic of its own, takes that name away
  there (the instance is back on the symbol's schematic); with the guard by its letter the
  press did nothing and said nothing. So the guard asks for the press, and an empty line
  still takes away a name that is there (row K5, a control: the same before and after).
- **The two sentences name their first step.** `Read only: the sheet <name> has unsaved
  edits. Close this window, save the sheet, then press Sch again to change this text.` and,
  for an instance's text, `... To change the text: Close this window first; then on the
  sheet <name> select the instance <x> and press q (Properties > Edit); ...`. The symbol's
  sentence is as it was: `Sym` opens a tab of its own, which takes keys while the editor
  stands (measured by the second reading with a probe; no row drives it that way).
- **The stimuli editor's question has a Cancel**; Cancel, the key Escape and the corner
  write nothing and say nothing.
- **One question before another file that is there is written over**, in the file chooser's
  words, a box over the stimuli window: `Warning: file <the name> already exists.
  Overwrite?` Its Cancel writes nothing.
- **A bare name goes beside the window's file.**
- The box of a failed `Save` or `Reload` is as it was.

## Rows and sentences that held the opposite

- Issue 2382's suite: **S5** and **S14** (the question closed by its corner) held "the file
  the window stands for is written"; **S6** held "written, with no question"; **S10** held
  "made in the folder xschem works in"; **S11** follows S10's file. All turned.
- Issue 2398's suite: **E1, E2, E4** hold the editor's sentence word for word; **C1**
  followed the cure with the editor closed first. Issue 2383's suite: **H2, H9** hold the
  instance's sentence word for word. All follow the new words.
- The answers of three quiz questions and the proof of one quoted the old words.

## Rows

"On the third commit" is the suite as it is committed now, run on the source of
`5a51ec8d2` before the product was changed, display arm.

| suite, row | what | on the third commit |
|---|---|---|
| 2398, T1 | `traversal 0` on a sheet with an unsaved wire and two devices that are no blocks: no box, a row for each, the wire there, `u` takes it back, nothing written | RED (two boxes); on the landed code RED (the wire gone) |
| 2398, T2 | `traversal 0` on a saved sheet: nothing saved, the file's time stamp as it was | RED (saved twice); the same on the landed code |
| 2398, T3 | `traversal 0` on a saved sheet whose device that is no block carries a schematic of its own: nothing saved, the device keeps it | RED (taken away, the sheet saved); the same on the landed code |
| 2398, K4 | `Upd` after the line of a block whose instance names no schematic of its own was emptied: nothing applied, nothing written | RED (the sheet's file saved, the same bytes); the same on the landed code |
| 2398, K5 | a control: a block's line changed to another schematic, `Upd`; the line emptied, `Upd`: the instance's own schematic is taken away, saved once | green; green on the landed code |
| 2398, L3 | `Update` with the lines of two blocks changed on an unsaved sheet: one box, both lines as typed, nothing written | green (the row was missing, the code was right) |
| 2398, C1 | the editor's sentence followed from where it is read: under the standing editor a click on the sheet and Ctrl-s save nothing (a control); Close; Ctrl-s; `Sch` again; the edit is taken | green as a road; E1, E2, E4 RED for the words |
| 2383, R3 | the instance's sentence followed with the editor standing first: nothing selected, no form; after Close the form comes and the edit is in the instance | green as a road; H2, H9 RED for the words |
| 2382, S5, S14, S15, S16 | the question left by its corner, by its corner after the slot was written, by Cancel, by Escape: nothing written, nothing said, the title as it was | RED |
| 2382, S6, S17 | the name of another file that is there: one question; OK writes it; Cancel writes nothing and leaves it byte for byte | RED |
| 2382, S10, S11 | a bare name: beside the window's file; the title names it | RED |
| 2382, L5, L6, L7 | `Reload`: the question left by Cancel, by its corner (nothing read, what was typed stays); a bare name read beside the window's file | RED |

The three suites as committed now, on the display arm (26 December 2026): on the third
commit `5a51ec8d2` issue 2382's 11 failed and 21 passed (red S5 S14 S15 S16 S6 S17 S10
S11 L5 L6 L7), issue 2383's 2 failed and 17 passed (H2 H9), issue 2398's 7 failed and 17
passed (E1 E2 E4 T1 T2 T3 K4; its whole source put back under the suite). Through the
launcher of the landed code `5c4b0a0c4`: 25 failed and 7 passed, 10 failed and 9 passed,
18 failed and 6 passed; with no display 0, 1 and 1 failed (N1 of the two later suites).

## Faults put in, each seen red

Each put into `src/xschem.tcl` alone, that issue's suite run on the display arm, the cured
file put back and compared.

| fault | rows red |
|---|---|
| g1: the making of the Hierarchy window applies a line again (the press is not asked for) | 2398: T3 |
| g2: an empty line is applied also where the instance names no schematic of its own | 2398: K4 |
| g3: the condition of the landed code | 2398: T1 T2 T3 K4 |
| g4: an empty line never applies (the guard by its letter) | 2398: K5 |
| g5: the button `Upd` does not say that it was pressed | 2398: U1 U2 U3 C3 K3 K5 |
| mS, the second reading's own: `Update` on an unsaved sheet refuses only the first changed line | 2398: L3 |
| w1: issue 2398's sentence does not name Close | 2398: E1 E2 E4 |
| w2: issue 2383's sentence for an instance does not name Close | 2383: H2 H9 |
| c1: a question left with no answer is taken as the name it showed | 2382: S5 S14 S15 S16 L5 L6 |
| c1b: the question has no Cancel | 2382: S15 L5 |
| c1c: the question takes no Escape | 2382: S16 |
| c2: no question before another file that is there is written over | 2382: S6 S17 |
| c2b: the overwrite question's Cancel writes all the same | 2382: S17 |
| c2c: the overwrite question comes for the window's own file too | 2382: S1 S2 S3 S3b S4 S5 S14 S15 S16 S6 S17 S7 S8 S9 S10 |
| c3: a bare name is taken in the folder xschem works in | 2382: S10 S11 L7 |

## The suites near the change, on three arms

Each alone through `tests/headless/run_suites.sh`, a private display at 1920x1080 under
Openbox, checks passed (26 December 2026):

| suite | no display | display | `--logdir` |
|---|---|---|---|
| `test_stimuli_save_named_file_2382` | 3 | 32 | 32 |
| `test_hierarchy_editor_reads_only_2383` | 4 | 19 | 19 |
| `test_no_reload_over_unsaved_edits_2398` | 3 | 24 | 24 |
| `test_form_opened_again_2368` | 4 | 22 | 22 |
| `test_form_own_answer_2369` | 4 | 48 | 48 |
| `test_walk_keeps_unsaved_edit_1936` | 110 | 160 | 160 |
| `test_traversal_flag_leak` (issue 0600) | skips itself (it needs a display) | 11 | 11 |
| `test_generator_paren_1604` | 41 | 46 | 46 |
| `test_level_file_of_another_session_1999` | 58 | 89 | 89 |
| `test_working_folder_put_back_2160` | 14 | 18 | 18 |
| `test_own_deselect_line_2278` (it types `traversal 0 0`) | 9 | 9 | 38 |
| `test_op_save_walk_keeps_mode_1926` | 48 | 78 | 78 |
| `test_cellview_resolve`, `test_save_as_cellview`, `test_actionlog_suppress_gate` | pass | pass | pass |

All green. The three suites of the item also at 1366x768 on the display arm (32, 19, 24),
the two later ones there on the arm with a session log too (19, 24): the sentences and
the boxes are whole on that screen. Their `skip:` lines: one each, on the arm with no
display. The suites of the stimuli editor, of issues 2368 and 2369 and of the Cellview
window were run before the condition in `traversal_setlabels` got its last form; that
change is in `traversal_setlabels` and in the command of the button `Upd` only, and every
suite that makes the Hierarchy window was run again after it.

Without a display, green: `test_startup_quiz` (869), `test_selflog_grep_guard`,
`test_home_isolation`, `test_issue_stamp`, `test_registered_banner_1626`,
`test_no_untitled_litter`. `test_startup_quiz` was red once on the way (the answer of the
stimuli question was longer than its budget) and the answer was shortened.

Not run: the whole regression (it is run after the join).

## Quiz

No new question. `stimuli-save-writes-the-named-file` (its answer names the Cancel, the
question before another file is written over and the bare name; three proofs more),
`hierarchy-editor-reads-only` (Close first for an instance's text; one proof more),
`cellview-sch-on-an-unsaved-sheet-reads-only` (close the editor, save, `Sch` again; its
proof quotes the new words).

## Decisions that are the user's

1. An emptied line of a block whose instance names a schematic of its own still takes that
   name away on `Upd` (as before). The other way, the guard by its letter: an empty line
   never applies, and that press does nothing.
2. `Reload`'s question left by Cancel, by Escape or by its corner reads nothing (built: the
   question is one for `Save` and `Reload`, and a Cancel that read the file again would
   drop what was typed). The other way: its corner reads the window's file again, as before.
3. A bare name is taken beside the window's file by `Reload` too, and so is every name
   that is not a whole path (`sub/x.stimuli`), not only a name with no folder at all.
4. OK is the button the overwrite question comes up on, as in the file chooser's.

## What nobody asked for and a designer can notice

The stimuli editor's question has two buttons now. `Reload` with the question closed by
its corner no longer reads the file again. `traversal 0` on a large bench comes up without
writing the sheet's file for every device.

# Part 5: a fifth, small commit after a third reading

A third reading, of the fourth commit, found it to hold, with three small things. Procs
changed, by full name (`src/xschem.tcl`): `inutile_named` (one word), `traversal_setlabels`
(the words of its two refusals).

- **A folder's name given to `Save`** (issue 2382) got the question `Overwrite?` first and
  then, after its OK, the sentence of a file that could not be written: two boxes, the
  first a question with no good answer. The question is now asked for a file only; a
  folder's name gets the one sentence. Row S18, red on the fourth commit (two boxes).
- **`Upd` on a sheet with unsaved edits in the row of a device that is no block** (issue
  2398; its line is empty, as the window made it) was refused with `... (the line of R1 is
  left as typed).`, in a row nobody typed in. The words about the line are now said only
  where the line holds something. Row U4, red on the fourth commit; the other side is
  held by U1, U2 and U3, word for word.
- **Two rows that were missing**, green before and after: R4 of issue 2383 (the symbol's
  sentence followed with the editor for reading left standing: `Sym`, the click, `q`,
  letters, OK, Ctrl-s; the symbol's file is written and the editor stands as it came) and
  L8 of issue 2382 (`Reload`'s question left by the key Escape: nothing read, what was
  typed stays).
- Papers: issue 2398's Limits line for `Upd` in the row of a device that is no block says
  what was measured; its line on what the code before did with `traversal 0` says that
  the outcome differs with the settings; issue 2382 says what a folder's name gets.

## Faults put in, each seen red

| fault | rows red |
|---|---|
| i1: the overwrite question is asked for anything that is there, a folder too | 2382: S18 |
| e1: the key Escape leaves the question as its OK does | 2382: S16 L8 |
| s1: the button `Sym` of a row does nothing while an editor stands | 2383: R4 |
| t1: the refusal never speaks of the line | 2398: U1 U2 U3 |
| t2: the refusal always speaks of the line | 2398: U4 |

## The suites, on three arms

Checks passed, no display / display / `--logdir` (26 December 2026, a private display at
1920x1080 under Openbox): `test_stimuli_save_named_file_2382` 3/34/34,
`test_hierarchy_editor_reads_only_2383` 4/20/20, `test_no_reload_over_unsaved_edits_2398`
3/25/25, `test_form_opened_again_2368` 4/22/22, `test_form_own_answer_2369` 4/48/48,
`test_walk_keeps_unsaved_edit_1936` 110/160/160, `test_traversal_flag_leak` skips
itself/11/11. No display: `test_startup_quiz`, `test_issue_stamp`,
`test_selflog_grep_guard` green. Not run: the whole regression, the 1366x768 screen (the
new sentence is shorter than the one it replaces; no window changed its size).

## Decisions that are the user's

1. After a block's line was EMPTIED by hand on a sheet with unsaved edits, the refusal of
   `Upd` no longer says `(the line of x4 is left as typed)` either: an emptied line cannot
   be told from the empty line the window makes for a device that is no block.
