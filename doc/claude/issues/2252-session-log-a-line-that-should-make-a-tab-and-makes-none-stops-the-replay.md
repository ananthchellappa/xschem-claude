# 2252 — Session log: door lines that did not replay as the session went; first, a line that should make a tab and makes none stops the replay

**STAMP:** `v1 claim=partial tree=fb0fa086e stamped=2026-12-13 fix=partial open=3`

Item C of the third batch of the twelfth round of the batch `doc/claude/left_1915_batch/`:
the card `session-log-door-lines-that-still-do-not-replay-as-the-session-went` (card O20 of
the second batch's open cards), answered `build` under the user's words of 2026-12-10, "just
go with your recommendation for all". The card names seven things. THIS FILE HOLDS THE FIRST
(part 1 of the item); things (2) to (7) are part 2 of the item and are added here by it.
First written down in issue 2232 (Open 8 and the Limit "The close's line in an xschem with
fewer tabs than the session had"). Receipt:
`doc/claude/left_1915_batch/receipts/R14-C-fix.md`.

## What a user did and saw

A session started with `--logdir` writes what was done into its log, and Tools > `Replay
action log...` gives a log again. Four lines of a log make a tab: `xschem new_schematic
create {} <file>`, `xschem load_new_window <file>`, on a display `xschem load -gui <file>`
in a window that holds a sheet, and the line of the door into a new tab, `open_sub_schematic
<name>`. Measured on the code before, with the log given to an xschem that already shows
`<file>` in a tab and the box `Already open` answered `Cancel` (without a display the sheet
is not opened a second time and nothing is asked):

1. `xschem new_schematic create {} <file>` made no tab, brought the tab that shows the file
   in front, answered 1, and the replay went on: the wire of the next line was drawn in
   that tab.
2. `xschem load_new_window <file>` and `xschem load -gui <file>` made no tab, left the
   bench in front, and the replay went on: the wire of the next line was drawn on the bench.
3. `open_sub_schematic <name>` where no instance of that name is on the sheet said `Open in
   new window: no such instance: <name>`, answered 0, and the replay went on on the bench.

In each case the door said `# replayed action log {<the log>}`. The lines after such a line
then run in a session with fewer tabs than the session that wrote the log had; a close's
line among them clears the sheet in front (issue 2232, its Limits).

And the other way round, in the session itself: a line typed in the Command window (`xschem
new_schematic create {} <file>`, `xschem load_new_window <file>`, `xschem load -gui <file>`)
whose file was already open, `Already open` answered `Cancel`, was written into the log as a
live line. Given again, each asked `Already open` again, where the session had answered it.

## What it does now

The rule (the repair pass of the item, the driver's rulings of 2026-12-13): THE LOG SAYS WHAT
THE SESSION DID, AND THE REPLAY ASKS WHAT HAPPENED. A door that made nothing in the session
is a comment in the log; a door that made a tab or a window is a live line; a live line that
at a replay does not make what it made in the session stops the replay. "Made" is asked of
the windows (a tab or window more), never of what a command answered.

1. **A line that should make a tab and makes none stops the replay.** While Tools > `Replay
   action log...` runs a file (and where `replay_action_log <file>` typed by hand asks as
   the door does), a line of that file from which no tab or window came raises, and the
   replay stops there. The lines: `xschem new_schematic create|create_window {} <file>`,
   `xschem load_new_window <file>`, on a display `xschem load -gui <file>` in a window that
   holds a sheet, and the two doors' own lines `open_sub_schematic <name> ...` and
   `hi_descend_newwin <name> <view> tab|window ...` (the Descend form's `New tab` and `New
   window`), these two at EVERY refusal that makes no tab: a name that is not on the sheet,
   a device that is no block, a block whose schematic is not there or cannot be read, a
   view that is gone, a full house. The Command window comes forward and says the door's
   two lines, the first one of the shape

        # replay STOPPED in {<the log>}: xschem load_new_window {<file>}: made no tab or window (the sheet is already open). No later line was carried out: this xschem is not as the session was.
        # replay STOPPED in {<the log>}: open_sub_schematic x1: made no tab or window (it is no block here). No later line was carried out: this xschem is not as the session was.

   The words in the brackets say what was found: `the sheet is already open`, `every place
   is taken`, `the file could not be opened`, `the file was not opened`; for the two doors
   `no instance of that name is on this sheet`, `every place is taken`, the way down's own
   reason in words (`it is no block here`, `the block's schematic is not there`, `the
   block's file could not be read`, ...), or `the door was refused: its own line says why`
   (the door's own sentence stands in the line above). The sentence names NO cure (the
   reader's F5: "open the sheets as that session had them" could be followed only where the
   stop was at the log's first tab line; whether a replay belongs in a fresh xschem is the
   user's open rule 1619). A file is named by its whole path where the sentence then stays
   within its room, else by its last two path parts, else by its name; the log the same way
   in the door's own line, which stays within four lines of the Command window's pane at
   1366x768 (`replay_stop_sentence`, `replay_stop_line`, `replay_stop_front`,
   `tab_door_wraps`, `tab_door_run`, `src/xschem.tcl`; `replay_tab_stop()`,
   `replay_tab_why()`, `src/scheduler.c`).
2. **The session's own press that made no tab is no live line**, at every door that writes
   a line for a tab or a window:
   - a line typed in the Command window and a menu's entry whose whole command is the door:
     `# declined: <the line>` (`tab_made_none`; for the two doors `tab_door_run`);
   - `xschem new_schematic create` given up at `Already open` goes to the tab that shows
     the file: the log holds that tab's own line (`xschem new_schematic switch .x1.drw
     <file>`), and only where the press did bring another tab in front;
   - **one command of several files** (`xschem load_new_window A B`, `xschem load -gui A
     B`) is written ONE LINE PER FILE, each by its own fate: the file given up as its
     comment, the file that made its tab as its live line (`tab_made_one`);
   - **a typed line of several commands** is taken apart at the door where the door's place
     in the line is certain (the rule of issue 2232): the commands before it live, the door
     its comment, the commands after it each as its own line; a door of SEVERAL FILES in
     such a line (`xschem load_new_window A C ; xschem wire ...`) is taken apart at its first
     file and written one line per file, each by its own fate (`tab_door_files`);
   - **the doors that write their own line** ask the windows first (`tab_door_state`,
     `tab_door_log`): the Library Manager's `Open` (both its roads), the file chooser's two
     loads (`file_chooser_place`), File > `Open` into a new tab through the Load form
     (`ask_new_file()`, `src/actions.c`) and `xschem load_new_window` with no file (the
     dispatcher's branch). `Already open` answered `Cancel`, or a full house, leaves `#
     declined: xschem load_new_window ... {<file>}` where the live line stood (File > `Open`
     through the Load form given up at `Already open` writes its older comment `# declined:
     xschem load`, before the new block is reached: measured by the closing reader);
   - File > `Open recent`: the entry's command is `by_hand {xschem load -gui -readonly
     {<file>}}`; given up, it is `# declined: <that command>`, and that log given again
     ends as the session ended (rows `K2252-L5`, `L6`).

No box, no question and no answer of any door changed.

## Limits

- **A log written BEFORE this issue that holds a live line for a door the session gave up**
  (a typed `create` or a two-file line answered `Cancel`, the Library Manager's `Open`
  answered `Cancel`) now stops at that line, where it went on before. The stop is safe and
  says why; such a log cannot be told from one whose session made the tab.
- **A file that is gone at `xschem load_new_window <file>` and at `xschem new_schematic
  create {} <file>` makes a tab with an empty sheet of that name, and the replay goes on**
  (for `create` a box `Unable to open file` comes first). A session can start a new sheet
  exactly so, and the line cannot tell the two apart. `xschem load -gui <file>` of such a
  file makes no tab and stops.
- **`create` goes to the tab that shows the file BEFORE the stop.** After a stopped `xschem
  new_schematic create {} <file>` the tab that shows the file is in front (row `K2252-1`).
- **A typed line of several commands whose door cannot be placed** (the same door named
  twice, a door inside `if` or a proc) stays live as typed, as before this issue; given
  again where the door makes no tab, the replay stops at it. Open 2.
- **OLDER, part 2's: a typed `xschem load A B` or `xschem load -gui A B` in a window that
  holds no sheet yet** puts `xschem load {A}` alone into the log (the engine's own line for
  the first file): B's tab is in no line, and the log given again has one tab fewer and
  draws on A. The same before this issue. With a sheet in the window the line is written
  one line per file, and `xschem load_new_window A B` is two live lines everywhere.
- **OLDER, part 2's: `open_sub_schematic` given up inside a typed line of several commands**
  (`xschem wire ... ; open_sub_schematic V1 ; xschem wire ...`) leaves the door's comment
  alone in the log: the line's wires are in no line, and the log given again has them not,
  with no stop. The same before this issue (the door's older refusal hooks write it; this
  issue's `tab_door_run` tells the wrapper only where its command is the door alone).
- **OLDER, part 2's: a door TAKEN at `Already open`** (answered `OK`: a second view) is a
  live line, and the log given again asks that box again in the middle of the replay; at
  `OK` it ends as the session, at `Cancel` it now stops (it went on before).
- **OLDER, part 2's: File > `Open selected symbol in new window`** (`xschem
  symbol_in_new_window`) is not one of this issue's doors and never stops a replay: with
  nothing selected a box comes in the middle of the replay and the replay goes on.
- **Under a form that holds the grab** (the Descend form up while a replay is started by a
  script or a timer) the two lines of a stop are said but the Command window does not
  come forward (`ase::ui::ciw_front` answers 0 under a grab). No road of the hands leads
  there: neither replay door can be reached while such a form is up.
- **Without a display** `xschem load -gui <file>` loads into the window and is no tab's
  line; and the Descend form's `New window` line makes a place that is left standing when
  its way down is refused (older; nobody presses that form without a display).
- A refused door leaves its block selected (older, issue 2278's line says so in the log):
  after a stop that is what is selected.
- The stop is the door's (issue 2232): a log given to `source`, or to `replay_action_log`
  by a script, runs as it did; a door called by a proc or a script answers as ever.
- Lines before the stopped one have been applied (the door's second line says so; issue
  1619).
- `src/ase_window.tcl` writes `xschem load -gui {<file>}` for the design window of an
  ASE-L session: item D's file, not changed here.

## Open (the user's to decide)

1. (confirm) **What the session's own `Cancel` at `Already open` writes for `create`.**
   Built: the line of the tab that came in front. The other reading: the comment alone
   (then the lines after it replay on the tab that was in front before).
2. (confirm) **A typed line of several commands with a door given up.** Built: taken apart
   where the door's place is certain; else left live as typed (its replay then stops at
   the door). The other reading: such a line is a comment only where nothing of it made a
   tab, a window or a level, which needs the line's end and loses a wire typed in it.
3. Things (2) to (7) of the card: part 2 of the item (the tab menu's `Close tab` on a tab
   not in front; on the one tab answered `OK`; `xschem load -inplace` typed alone answered
   `Yes`; File > `Open in new window` left at the Load form; a save answered `No` before an
   empty sheet goes over a design; Tools > `Replay action log...` whose replay came back).

## Tests

`tests/headless/test_tab_line_that_makes_none_stops_replay_2252.tcl`, registered in both
lists. Every row is a second xschem, a fresh one, on the suite's display where there is one
and without a display else; `Already open` is answered by a stand-in that counts. Rows
`K2252-1` to `K2252-4` (the four lines at the door), `5`, `5b`, `6` (guards), `7` (the
sheets put as the session had them after a stop at the first tab line), `8`, `8b` (the two
doors' lines at every refusal, the reasons in words), `9` (a full house), `10` (guards: the
doors' lines that make their tab), `11` (the length of the stop's line) run on every arm;
`3`, `5b` and the form's `New window` on a display. Rows `T1` to `T4` (a typed line of one
file given up), `T5` to `T11r` (a line that makes one tab and not another: two files, two
commands, `load -gui`, the files the other way round; each log given again), `T13`, `T14`
(the door's line typed for a name that is not there), `L1` to `L4` (the Library Manager's
`Open` given up and taken; each log given again), `L5`, `L6` (File > `Open recent` given
up; its log given again), `T15` to `T17r` (a door of two files beside a wire in one typed
line, the door first and the door last; each log given again) run on a display, in a
second xschem with a session log of its own. Row `K2252-Z`, on every arm: each second
xschem makes its undo folders under its own folder, and none is left at the suite's end.
