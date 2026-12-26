# R15-B10h: the stimuli editor's Save writes the file that was named (issue 2382); the Hierarchy window's editor is for reading only (issue 2383)

Two issues, one commit each. Procs changed or added, by full name:

- issue 2382, `src/xschem.tcl`: `inutile` (changed: its three buttons' commands, one call,
  one comment), `inutile_line` (changed: its answer), `inutile_named`, `inutile_stands_for`,
  `inutile_say` (new).
- issue 2383: in the second part of this file.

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
