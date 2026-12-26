# 2382 — The stimuli editor's `Save` writes the file that was named, and the window then stands for that file (whatever name was given, the file the window was opened with was written); `Reload` the same

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=5`

Written down on 20 December 2026 as an older fault beside issue 2368, measured then with
real presses: Simulation > `Utile Stimuli Editor (GUI)`, `Save`, the name `other.stimuli`
given, `stimuli.tb` written. Now the file that was named is written, and only that file.
Suite: `tests/headless/test_stimuli_save_named_file_2382.tcl` (registered, both lists).

## What a designer did and saw

The stimuli editor is a window on the sheet's stimuli file (`stimuli.<the sheet's name>`
beside the sheet). Its `Save` and its `Reload` ask `Filename` in a small question that shows
the file's name and takes another; the question has one button, OK, and no Cancel.

Measured on the code before (26 December 2026, a private display; the menu bar's entry, the
buttons and the question's OK by the X server's own pointer, the name by real keys, the
question's corner by a real Alt+F4; the window opened on `stimuli.tb`, the word typed into
it first):

| the answer of the question | what came |
|---|---|
| another name (`other.stimuli`), Return or OK | `stimuli.tb` was written, no `other.stimuli` was made, and the next `Save` showed `stimuli.tb` again |
| the same name, Return or OK | `stimuli.tb` was written |
| a sheet that has no stimuli file yet, Return | the file was made |
| another name typed, the question closed by its corner | `stimuli.tb` was written |
| the name of another file that is there | `stimuli.tb` was written, the other file was left |
| a name in a folder that takes no new file, or in a folder that is not there | `stimuli.tb` was written, and nothing was said |
| no name (the line emptied) | `stimuli.tb` was written |
| a bare name (no folder) | `stimuli.tb` was written |
| `Reload`, another file's name | `stimuli.tb` was read again |
| `Reload`, the name of a file that is not there | `stimuli.tb` was read again (what had been typed was gone), and nothing was said |
| the stimuli window closed by its corner while the `Save` question stood, the question then left by Return | Tk's error box (`Error: invalid command name ".inutile.text"`), and **`stimuli.tb` was left empty**: the file was opened for writing before the text was asked for |

## Why

The commands of the three buttons `Save`, `Reload` and `Translate` were made with the name
the window was opened with written into them. `Save` and `Reload` put the answer of the
question into a variable that nothing read, and then wrote, or read, the name in the command.

## What it does now (`src/xschem.tcl`: `inutile`, `inutile_named`, `inutile_stands_for`, `inutile_say`, `inutile_line`)

The window keeps the file it stands for. The three buttons read it when they are pressed.

- **`Save` writes the file whose name was given, and only that file.** The file the window
  was opened with is byte for byte as it was. The window then stands for the named file: its
  title names it, the next `Save` and `Reload` show it in their question, and `Translate`
  writes and translates it.
- **`Reload` reads the file whose name was given**, and the window then stands for that file.
- **The title names the file**, its last part first so that a short title bar still shows
  it: `stimuli.tb - (IN)UTILE (Stefan Schippers, sschippe) - <the whole path>`. Before, the
  title named no file.
- **A name that cannot be written writes nothing and says one sentence**, in a box over the
  stimuli window and in the Command window; the window still stands for its file:
  `NOT saved: the stimuli file '<the name>' could not be written (permission denied). The
  window still stands for '<its file>'. Press Save again and give the name of a file that
  can be written.` The words in the brackets are the system's own (`no such file or
  directory` for a folder that is not there). No name at all: `NOT saved: no file name was
  given. The window still stands for '<its file>'. Press Save again and give a name.`
- **A name that cannot be read changes nothing in the window and says** `NOT loaded: the
  stimuli file '<the name>' could not be read (no such file or directory). The text in the
  window is as it was, and the window still stands for '<its file>'. Press Reload again and
  give the name of a file that is there.`
- **The stimuli window closed while its question stands**: nothing is written, no error box,
  and one sentence: `NOT saved: the stimuli window was closed while its question stood, and
  its text went with it. Nothing was written.`
- **A bare name** is read against the folder xschem works in, as Tcl reads it; the window
  then stands for the file by its whole path, which the title and the next question show.
- The same name, a sheet with no stimuli file yet, and the question closed by its corner are
  as they were: the file the window stands for is written.
- **The question answers with what its own OK or Return gave**, and closed by its corner
  with the name it showed. It shows its name from a slot that other forms write too; what
  one of them left there while the question stood names no file now (before, the answer
  went nowhere, so it did not matter).
- The window opened again (Dismiss, the entry picked again) stands for the sheet's own
  stimuli file again.

The sentence is said in a box because the stimuli window has no line of its own and may
cover the schematic window's status line; the tool's own word for a missing name is a box
too, and before this change a failed write could only have come as Tk's error box.

## Limits

- **The question closed by its corner writes the file the window stands for** (the question
  has no Cancel and answers the name it showed), as before. Open 1.
- **The name of another file that is there is written over with no question.** Before, no
  name but the first was ever written. Open 2.
- **A bare name lands in the folder xschem works in**, not beside the sheet. The title and
  the next question show the whole path. Open 3.
- **`Translate` asks no name**: it writes the window's text into the file the window stands
  for and translates that file, as before. Where that file cannot be written it raises Tk's
  error box, as before (by the code, not driven).
- **`Reload` drops what was typed into the window with no question**, as before.
- **A write that fails after the file was opened** (a full disk) leaves the file cut, as
  before; the sentence says that the file could not be written. By the code, not driven.
- **The window's file is one for the program.** Picked again from another sheet while it
  stands, the window comes to the front as it is and keeps its file (issue 2368).
- **The windows of the `include` lines** (one per line of the text that begins with
  `include`) have their own `Save` and `Reload`, which ask no name: not changed.
- **The session log** gets no line of the window's buttons, before and after. The entry's
  own line, given again, opens the window on the sheet's stimuli file.
- **Where the Command window is closed** the sentence is in the box, and in the pane when
  the Command window is opened again. By the code, not driven.
- **Where no display is** the window cannot be made, as before (row N1).

## Open (the user's to decide)

1. **The corner of the question.** Left as it was: it writes the file the window stands
   for. The other way: a question closed by its corner writes nothing.
2. **A named file that is there.** Written over with no question (the name was typed). The
   other way: one question before a file other than the window's own is written over.
3. **A bare name.** Read against the folder xschem works in. The other way: beside the file
   the window stands for.
4. **Where the sentence is said.** A box over the stimuli window and a line in the Command
   window. The other way: the Command window and the schematic window's status line, as
   the editor's sentence of issue 2368, and no box.
5. **The title's form** (the file's last part, the tool's own title, the whole path).

## Tests

`tests/headless/test_stimuli_save_named_file_2382.tcl`. With a display, each row in a fresh
xschem with a home, a folder and a copy of the fixture of its own; the menu bar's entry, the
buttons, the question's OK and the box's OK by real clicks, the name by real keys, where the
display takes them (a row names what was not real). `Save` by the answer of the question:
another name left by Return and by OK; the same name left by Return and by OK; a sheet with
no stimuli file yet; another name typed and the question closed by its corner; the name of a
file that is there; a name in a folder that takes no new file, in a folder that is not
there, no name; a bare name; the slot the question shows its name from written by script
while the question stands, the question then closed by its corner. Each row reads the files that hold the typed word, the first
file's bytes, the name the next `Save` shows, the file that next `Save` writes, and the file
`Translate` writes and hands to the translation (the translation itself is stood in for).
The sentence is read in the box and in the Command window. The titles at the opening and
after the `Save`. The window opened again. The window closed under its question. `Reload`:
another file's name, the same name, a file that is not there. On every arm: where no
display is the window cannot be made; nothing is left behind; the test home and the pointer
as the suite found them.
