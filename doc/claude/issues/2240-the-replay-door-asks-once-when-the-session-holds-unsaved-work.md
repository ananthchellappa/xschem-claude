# 2240 — The replay door asks once when the session holds unsaved work

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=4`

Item RQ of the second batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
THE USER'S RULING of 12 December 2026 (read from the decisions page at 07:31; the record is
`/home/analog/gbs15/R13/rulings13_USER_0729.md`), card
`replay-into-a-session-with-unsaved-work` (beside issue 1619). Asked: "Tools > `Replay
action log...` in a session that holds unsaved work: should the door ask once before its
first line?" Answer accepted: "Yes: the door asks once when a window holds unsaved work".
The details below (where, the box, its words, what No leaves) are the driver's
(`/home/analog/gbs15/R13/rulings13_RQ.md`, and after the second reader's report
`/home/analog/gbs15/R13/rulings13_RQ_r.md`), each a card that can be overruled (Open).
Receipt: `doc/claude/left_1915_batch/receipts/R12-RQ-fix.md`. Suite:
`tests/headless/test_replay_door_asks_once_over_unsaved_work_2240.tcl`.

## What a designer did and saw

A replayed log runs in the session that replays it. A designer with an unsaved edit on the
sheet picked Tools > `Replay action log...` and a log whose first line was `xschem load
{other.sch}`: the sheet in front was replaced with no box (its autosave copy stayed beside
the file). Nothing said, before the first line, that the replay would run over that work.

## What it does now

Where a person gave the door, it asks once, before the first line of its file, when a
window or tab of this xschem holds unsaved work. The box is the tree's own yes-or-no box
(`ask_save` with `Yes` and `No`, the family of `Save anyway?` of issue 2096), titled
`Replay action log`:

`This session holds unsaved work (<names>). A replayed log can load other sheets over it. Replay here anyway?`

`<names>` are the unsaved sheets' file names without their folders, the window in front
first, at most three, then `and N more` (four unsaved sheets: `tb.sch, other.sch, third.sch
and 1 more`). `y` or a click on `Yes` is Yes; `n`, Return, Escape, a click on `No` and the
box closed by its corner are No; the default ring is on `No`. The box takes the keyboard
and gives it back as every box of that family (issue 2227), and like every one of them it
does not take it from a line of text: WITH THE CURSOR IN THE COMMAND WINDOW'S LINE, ANSWER
BY A CLICK.

- **Yes.** The replay runs exactly as it always did, line for line. A replayed `xschem exit
  force` over the work that was unsaved before the replay is still refused (issue 2229's
  section on that line).
- **No.** Nothing of the file is carried out. The Command window says
  `# replay of {<file>} not started: this session holds unsaved work. Save it, or start a fresh xschem, and replay again.`
  The door answers 0; the older typed command comes back empty. The session's log holds a
  comment, never a live line: `# declined: replay_action_log_dialog` for the menu's entry
  (`door_press_declined`, the rule of issue 2192); for a line typed in the Command window
  THE WHOLE TYPED LINE, `# declined: <the typed line>`, whatever else the line holds
  (`typed_line_declined`). This question is the one a replay of the log does not ask again
  (a fresh xschem holds nothing unsaved), so a live line would carry the refused file out
  there. Where the typed line held more than the door, one more sentence says so:
  `# the typed line held more than the replay: the whole line is in the session's log as a comment, so a replay of that log repeats nothing of it.`
  The palette's press leaves the comment the menu's entry leaves, `# declined:
  replay_action_log_dialog`.
- **A form or a box of xschem is already up** (the Edit Properties form, any `.dialog`): the
  question cannot be asked beside it. The replay is not started, and the sentence says why:
  `# replay of {<file>} not started: this session holds unsaved work, and the question could not be asked while <the form's title> is up. Close it and replay again.`
  The log holds the same comment as after No.
- **A second press of the door while its own question stands** (the box is up, the menu's
  entry is picked again): no second box, the second press is not started, and it says
  `# replay of {<file>} not started: answer the question that is already up.`

WHERE it asks (`replay_door_by_hand`, one test for both commands): only where a person gave
the door. (1) The menu's entry, Tools > `Replay action log...`, after the file is chosen
(the wrapper of the press is the menu's and its command is `replay_action_log_dialog`).
(2) A line typed by hand in the Command window whose command is the door
(`replay_door_typed`, the test `replay_action_log_asks` makes for the quit line too): the
typed line itself calls `replay_action_log_run <file>`, the older `replay_action_log
<file>` or `replay_action_log_dialog`; also where the line holds more
(`xschem wire 0 80 100 80 ; replay_action_log_run <file>`, `set r [replay_action_log_run
<file>]`). (3) The command palette's entry `Replay action log...`: its press carries the
mark of a door a hand uses (`by_hand` in `palette_run`, issue 1954; `replay_door_hand_mark`)
and the hand's command is the door's own dialog. At the OUTERMOST replay only: a file that a line of the replayed file gives to
the door is not asked about again. WHEN: the list the door takes at its start is not empty
(`replay_unsaved_windows`: the window in front by `xschem get hierarchy_modified`, the
others by `xschem get unsaved_elsewhere`).
NEVER: in a script (`--script`, a suite, a timer's body; the one exception is in Limits), in
a proc's own call (a designer's proc that calls the door, typed or not), inside a file given
to `source` (typed or not), IN THE EXECUTE TCL DIALOG, for a key that a user binds to the
door (Limits), without a display, for a file that cannot be read (the door's own sentence,
as before), and in a session with nothing unsaved. There the door runs the file as it did
before this issue.
(`replay_unsaved_ask`, `replay_unsaved_due`, `replay_unsaved_names`, `replay_unsaved_words`
in `src/xschem.tcl`; called by `replay_action_log_run` and `replay_action_log`.)

## Found at the rehearsal (12 December): a second Return while the box waits

**What a designer did and saw.** With unsaved work, `replay_action_log_run <file>` typed in
the Command window brings the box, and the cursor stays in the Command window's line (Limits:
the box answers to clicks only). `y` typed there and Return: a second box came, Tk's
`Application Error` (`can't rename to "::ciw_saved_puts": command already exists`), and it
held every click until its `OK`. After `OK` and `No` the Command window also said that the
typed line held more than the replay, which was not true. Nothing was lost.

**Why.** `ciw_exec` (`src/ciw.tcl`) was entered a second time while its first call waited in
the box. It took the `y` out of the line and put it into the history, where
`door_press_wrapper` reads the typed line of the first call (hence the untrue sentence), and
its `rename ::puts` then failed. That weakness is older than this issue; this issue's typed
door, with the rule that a box does not take the keyboard out of a line of text (issue 2227),
made the first road to it.

**What it does now.** The Command window carries out one line at a time. While a line is
under way (for instance a box it raised waits for its answer), a second Return in the Command
window's line carries out nothing and leaves the typed text in the line, and the Command
window says, in the colour of an error: `A command is still under way (a box may be waiting
for its answer): answer it first. This line was not carried out.` The history, `puts`, the
session's log and the first line are untouched. After the box is answered the door says its
one sentence and no other, the session's log holds `# declined: replay_action_log_run <file>`
once, and the text left in the line is carried out by the next Return. A Return on an empty
line says nothing, as before.

**Rows** of `test_replay_door_asks_once_over_unsaved_work_2240` (they need a display): `W1` a
typed line under way and a second Return meanwhile; `W2` the same where the first line ends
in an error; `W3` the road itself (`y` and Return typed while the box stands, then `No`);
`W4` the road with the session's log on.

**Not built here.** The box still does not take the keyboard from the line (Limits). The
Execute TCL dialog's own older fault with a box was not cured here; it is cured since by
issue 2267 (the door is still not asked in that dialog: Limits, Open 4).

## Limits

- **Issue 1619's question is not answered by this**: whether a replay belongs in the
  current session or in a fresh one. The door still replays into the current session; the
  owed rule 1619 stays.
- "Unsaved work" is a sheet: a tab or window whose sheet, or a level above it, holds edits
  that are in no file. A sheet never saved (`untitled.sch` with something drawn on it)
  counts. Unsaved state of the ASE-L window or of a Waveform Viewer does not.
- **A replay makes unsaved work of its own, so a second replay in the same session asks
  about that.** The door asks every time it is due; a `Yes` is not remembered.
- **With the cursor in the Command window's line (or any line of text) the box answers to
  clicks only**, the rule of every `Ask Save` box: answer by a click. A door typed there
  always meets the box that way; so does the menu's entry when the cursor was left in that
  line (the look card clicks the sheet first). Whether a box should take the keyboard from a
  line of text is one question for every door alike and is not answered in this issue.
- **A wire typed in the same line as the refused replay is not replayed.** `xschem wire 0 80
  100 80 ; replay_action_log_run <file>` answered No leaves the wire on the sheet and the
  whole line in the log as a comment; the second sentence says so. (The other side would be
  a live line, and a replay of the log would then carry the refused file out.)
- A typed line with two doors asks at each; after a No at either the whole line is a
  comment, also where the other was answered Yes and ran.
- **A key that a user binds to the action is NOT asked** (measured by the closing reader,
  `/home/analog/gbs15/driver/verify13_RQc.md`, F2). The engine's key table refuses the id:
  `xschem bind key 65478 0 canvas tools.replay_action_log` answers `bind: unknown action
  'tools.replay_action_log'`, and a row for it in `keybindings.csv` is refused at the start.
  The one way left is a Tk binding in a start file (`bind .drw <Key-F9>
  {replay_action_log_dialog ; break}`): a real F9 over an unsaved edit raises no box and the
  file runs. It is asked only where the user's own binding writes the mark of a hand
  (`by_hand replay_action_log_dialog`). No mark was built for keys (Open 4).
- **In the Execute TCL dialog the door is NOT asked**: `replay_action_log_run <file>`,
  `replay_action_log <file>` and `replay_action_log_dialog` given there run the file with no
  question, as before this issue (row X1). A box raised from that dialog's own evaluation
  would stand over the dialog with the keyboard still in its text, where the dialog has an
  older fault of its own with any box (a second Shift+Return while the box stands loses
  `puts` for the session; Escape closes the dialog under the box). That fault was not this
  issue's to cure (Open 4). It is cured since by issue 2267: the dialog evaluates one text
  at a time, stays up while a box waits, and `puts` is whole afterwards. The door is still
  not asked there.
- A hand's door that gives the door's own command with a file (a designer's own menu entry
  whose command is `replay_action_log_run <file>`, or a proc that calls it) is not asked:
  only the entry `Replay action log...` itself is, at the menu and in the palette.
- **A script's timer that lands inside a person's own `update` is asked** (the search for the
  typed line's door stops at `vwait` and `tkwait` only): a line typed in the Command window
  such as `xschem wire 0 80 100 80 ; after 600 ; update`, with a script's timer that calls
  the door during that `update`: the box comes, and after No that person's typed line is a
  comment in the log, whole (the wire is on the sheet and is not replayed). It needs a
  script's timer that calls the door at that moment.
- **The door typed inside `namespace eval`, `apply`, `after 0` or `after idle` is not asked**
  (`namespace eval :: {replay_action_log_run <file>}`, `apply {{} {replay_action_log_run
  <file>}}`, `after 0 {...}`, `after idle {...}` typed in the Command window): the typed line
  itself does not call the door at its own level. The file runs over the unsaved edit and the
  line is live in the log. (`after 0 {door} ; update` in one line IS asked.)
- The names are file names without folders: two unsaved sheets of one name in two folders
  read the same. More than three are counted, not named.
- Not measured on the user's own X server (the look card is the check).

## Open (to decide)

1. CONFIRM. The question is asked only where a person gave the door: the menu's entry and a
   line typed by hand whose command is the door; only at the outermost replay. A script, a
   proc's own call and a file given to `source` replay unasked, as before. (The first build
   asked at the door's own command whoever called it; a batch that replays logs then stood
   at a box.) Recommended: as built.
2. CONFIRM. The box's title and words, at most three names, `and N more`; Return and Escape
   answer No. Recommended: as built.
3. CONFIRM. After No: the one sentence, the door answers 0, the session's log holds the
   comment `# declined: ...`; a typed line becomes its comment whole. Recommended: as built.
4. OPEN. Two doors of a person's hand are NOT asked. (a) The Execute TCL dialog: the three
   commands of the door given there run the file with no question, because a box raised
   from that dialog's evaluation met the dialog's own older fault (Limits). (b) A key that
   a user binds to the action: the engine's key table refuses the id, and a Tk binding runs
   the file with no box (Limits). The command palette's entry IS asked, as the menu's entry.
   Options: `leave` (as built); `ask-there-too` (for the dialog after its own fault is
   cured; for a key it needs a mark that tells a key's press from a script, which was not
   built).
   For (a) the condition of `ask-there-too` is met since issue 2267 (the dialog's fault is
   cured); (a) stays open here and is given by the driver to the item that owns the replay
   door (item C, part 2, of the third batch of the twelfth round).
   (a) is BUILT in issue 2294 (2026-12-14): the dialog's own evaluation of the door's three
   commands asks the question (`replay_door_tclcmd`; rows `X1`, `X2`). (b) stays open.

## Look card (for the user's eyes)

AFTER THE START THE KEYBOARD IS IN THE LIBRARY MANAGER's list, and the Command window lies
under the main window. To type in the Command window: click an empty place of the sheet,
then press Alt+F5. With the cursor in the Command window's line a box is answered by a
click (Return and Escape do not reach it), so step 2 clicks the sheet again first.

The start lines, typed at the root of the tree:

```
mkdir -p ~/r13try_rq && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r13try_rq/
printf 'xschem wire 800 -600 900 -600\n' > ~/r13try_rq/one_wire.log
./sky130A/run.sh ~/r13try_rq/tb_bandgap/schematic/tb_bandgap.sch --norecent
```

1. Type the three lines. Close the Tip of the day. Click an empty place of the sheet, press
   Alt+F5. Type `xschem wire 900 -700 1000 -700`, Return (a wire; the title shows a `*`).
2. Click an empty place of the sheet. Tools > `Replay action log...`. In the chooser type
   the whole path of `~/r13try_rq/one_wire.log` (with `/home/<you>` for `~`), press Return.
3. SEE: a box titled `Replay action log`: `This session holds unsaved work
   (tb_bandgap.sch). A replayed log can load other sheets over it. Replay here anyway?`
   with `Yes` and `No`. Do not click. Press Return. SEE: the box goes; no second wire; among
   the Command window's last three lines is `# replay of {/home/<you>/r13try_rq/one_wire.log}
   not started: this session holds unsaved work. Save it, or start a fresh xschem, and
   replay again.` (its last line is `# declined: replay_action_log_dialog`).
   (Before: no box; the file's wire was drawn at once. Without the click of step 2 the
   cursor is still in the Command window's line: then answer the box by a click on `No`.
   The command palette's entry `Replay action log...` asks the same box.)
4. Tools > `Replay action log...` again, the same path, Return. At the box press `y`. SEE:
   the second wire is drawn; the Command window's last line but one is `# replayed action
   log {...}` (the last is `replay_action_log_dialog`).
5. File > `Quit Xschem`; at its box `Ask Save` press `n`.
