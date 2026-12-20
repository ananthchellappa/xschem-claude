# 2171 — The door into a new tab writes the line that makes its tab into the session log

**STAMP:** `v1 claim=fixed tree=4b5eb1d9e stamped=2026-12-12 fix=taken open=7`

Item D of the twelfth round of the batch `doc/claude/left_1915_batch/`: the card
`the-door-into-a-new-tab-writes-no-line-that-makes-its-tab-into-the-session-log` of the
round's decision page, answered by the user with `repair`. First written down in the Limits
of issue 2077. Receipt: `doc/claude/left_1915_batch/receipts/R12-D-fix.md`; probes and logs
in `/home/analog/gbs15/R12/D/`.

## What a user did and saw

A session started with `--logdir`. The block of the bench is selected and File > `Open
selected schematic in new window` is picked: the block opens in a second tab. The session
goes on (an edit there, a third tab) and ends. The log is then given to a fresh xschem
(Tools > `Replay action log...`).

Measured on the code before this issue (`/home/analog/gbs15/R12/D/logs/today_base.out`):
the door left two lines, `xschem unselect_all` and the way down's own line `xschem descend
-inst x1`, and no line that makes the tab. The same two lines came from the key Alt-e, from
the Descend form's `New tab` and `New window` and from the Cadence-style Ctrl-Shift-x; the
door's line typed in the Command window left only the way down's line. A replay ran that
way down on the bench's own tab, said `replay STOPPED` one line later (`instance not
found`), ended with one tab where the session had three, and left an autosave file beside
the cell. A door whose tab was made and taken down again (the block's schematic could not
be read) left the live line `xschem new_schematic destroy .x1.drw`, which closes whatever
tab has that name at a replay.

## What it does now

Each door that made its tab writes ONE line of its own, the form a script uses:

- File > `Open selected schematic in new window`, Alt-e and the typed line:
  `open_sub_schematic <instance>`
- the Descend form's `New tab` and `New window`, and Ctrl-Shift-x:
  `hi_descend_newwin <instance> <view> <tab|window> <iteration> <mode>`

The way down that the door runs in its new tab writes no line of its own while the door
runs (`newwin_door_descend`, `src/xschem.tcl`: the log's own scope for a composite command,
`xschem log_action -suppress push` and `pop`, closed again on every way out). The lines the
door wrote before stay as they were (`xschem unselect_all`, a click's line) and none of them
runs a second time against the new line: the door's line names its instance, so it does not
need the selection.

**The door's line carries what was answered** (repair pass 1, ruling R3). A bus instance
(`xb[1:0]`) asks `Input number` at the File menu's door, and the block whose `schematic=`
attribute names a missing file asks issue 2119's question; the line now holds both answers,
so a replay asks neither: `open_sub_schematic {xb[1:0]} 2` (the copy that was taken),
`open_sub_schematic x7 1 own` and `hi_descend_newwin x7 <view> tab 1 edit own` (the
cell's own schematic was taken at `Yes`). `newwin_door_answers` reads them after the way
down; `descend_schematic()` leaves the second in the Tcl variable `descend_took_own_last`.

**A hand's change of tab is a line** (ruling R2). A click on a tab's button, the keys that
go to the next and the previous tab (they invoke that button) and Ctrl-Tab, which goes
back to the tab that was in front before, write `xschem new_schematic switch <window>`
when the tab in front really changed (`tab_by_hand`, the command of every tab button;
Ctrl-Tab runs it from `handle_key_press()` of `src/callback.c` with `previous` in the
window's place, and the line
names the window that came in front: the last pass, ruling L2. Until then that key ran in C
and wrote nothing, and an edit typed after it was replayed on the other sheet). Nothing is written when the tab was in front already, inside
a scope that writes nothing, or in a replay's own run; the product's own switches write
nothing, as before. So an edit made on the bench after a look into the block's tab is on
the bench at a replay too.

A door whose tab was made and taken down again leaves the comment of a door that was
stopped, `# declined: <the door's line>`, and no live line of the teardown
(`newwin_door_taken_down`; in `hi_descend_newwin` the same scope around its own teardown).

A replay of the session's log in a fresh xschem ends with the session's three tabs, each on
its level and sheet with its `*`, with no `replay STOPPED` and no autosave file beside the
cell that the session did not have (row L6).

**Two other doors of the File menu, the same class** (the brief's additions; measured on
the code before the round and on item E's copy, identical, `logs/p3a_*.out`):

- File > `Quit Xschem` answered `Cancel` left the live line `quit_xschem` (so did the typed
  line; the key Ctrl-q wrote no line). Now the menu's entry leaves `# declined:
  quit_xschem` and the typed line is written as its comment (`door_press_declined`, called
  by `quit_xschem` when its questions were answered `Cancel`).
- File > `Close schematic` answered `Cancel` left the live line `xschem exit`. Now it
  leaves `# declined: xschem exit` (`close_schematic_entry`, which tells a `Cancel` by what
  is there: a sheet with unsaved changes, and after the command the same tabs, the same tab
  in front, the same sheet, still unsaved; repair pass 1, ruling R4: "unsaved" is any level
  of the window, `xschem get hierarchy_modified`, so one level down with the edit on the
  bench above is a comment too).

**A typed line that did work is never turned into a comment** (ruling R1). The comment is
written only where the wrapper's own command IS the door: a typed `quit_xschem`, the File
menu's entry (`door_press_wrapper`, `door_is_whole_line`). A typed `source <file>`, a typed
`replay_action_log_run <file>`, a line of several commands or a proc that reached the Quit
on its way stays the live typed line, as before the round. The same holds now at the doors
into a new tab (`newwin_press_declined` at `Already open` answered `Cancel`,
`newwin_press_not_logged` in a busy window): the eleventh round wrote the whole typed line
as a comment there, and a replay lost the work the line had done.
"The door alone" is decided by cutting the typed text into Tcl commands (the last pass,
ruling L1; `door_line_commands`): exactly one command, whose first word is the door. So
`open_sub_schematic x1 ;# a look`, `open_sub_schematic "x1";`, `quit_xschem;` and
`quit_xschem ";"` are the door alone (a comment when it was refused or given up), and
`open_sub_schematic x1;xschem wire 100 -910 300 -910` is two commands (the live typed
line). The log's line is the typed text as typed; nothing in it is split or rewritten.

**Every way the Quit ends nothing writes no live line** (ruling R5): a second press while
its question is up writes nothing at all; a run or a campaign kept at its box, a window busy
with a netlist, a print or a list of its hierarchy, and a carry that could not save write
the comment, as `Cancel` does.

## Limits

- The third tab of the card's road is made by its own line (`xschem new_schematic create
  {} <file>`), which is older: at a replay that line asks `Already open` of a script too
  where another tab shows the sheet. Row L5 counts that one question; row L6 answers it in
  the fresh xschem. Finding F1 of the receipt.
- A door that was refused or given up writes what issue 2110 made it write where the
  press IS the door: no live line from the File menu's entry, a comment from the typed
  door. Any other typed line that met the door stays live (ruling R1 above).
- Older, not touched: a typed `source <file>` whose file runs a command that writes its
  own line is not written itself; the log holds that command's line alone (measured before
  the repair, `logs/p5_before.out` case A; the same before the round).
- The Quit's saves (older; built in issue 2232). A Quit that saved a sheet at `Yes` wrote a
  bare `xschem save`, which names no window, and a replay ran it on the tab in front THERE
  (measured by the closing reader, three tabs: the replay wrote the BENCH's file, with the
  wire the session had answered `No` for, and did not save `t2.sch`). The save's line is now
  preceded by the tab's own line where the saved sheet is in another tab than the log has
  in front, and a save that FAILED is a comment (`# failed: xschem save`), not a live line.
- The tab's line names the tab's place (`.x1.drw` is the first tab made beside the
  bench's). It holds while every tab of the session was made and closed by logged lines. A
  replay started with a tab already open, or a tab made by a road that writes no line,
  shifts the names. A line that names a window that is not there said nothing, and the
  next edit landed on the tab in front (older; measured by the closing reader); the replay
  now stops at that line with one sentence (issue 2232). Since issue 2232 the line also
  carries the file of the sheet the tab showed (`xschem new_schematic switch <window>
  <file>`), and a replay stops where the tab of that name holds another sheet.
- File > `Close schematic` of the block's tab while the bench holds an unsaved edit closes
  it without a word. It wrote `xschem go_back 0` and `xschem new_schematic destroy <tab>`,
  and a replay asked `UNSAVED data: want to exit?` at that line (older). The lines now
  begin with `xschem backup carried_release above`, and given again they ask nothing
  (issue 2232).
- A typed line of several commands, or a door inside `if`, `catch`, `after`, `source` or a
  proc of the user's own, stays live whole (ruling R1). Its replay presses the door again,
  and a script is asked nothing there, so the replay may open a tab the session gave up:
  the closing reader's log of four such lines, each answered `Cancel` in the session,
  replayed to 4 tabs where the session had 2, then `replay STOPPED` (the next wire met a
  read-only sheet). Row W2 shows the same in small: the wire of such a line is drawn at
  the replay, in the tab the line's door opened there. Open 10.
- `after idle {open_sub_schematic x1}` typed writes the door twice: the typed line, and the
  door's own line when it runs later; a replay opens two tabs.
- (CURED BY ISSUE 2313 on 2026-12-17: work in another window than the one the log has in
  front is preceded by that window's line. The text below is what was measured before.)
  Separate windows (`tabbed_interface 0`),
  measured, nothing built: a click into another
  window brings that window in front and writes NOTHING into the log (probe `p7c`,
  `logs/p7c.out`), so an edit typed after it lands, at a replay, in the window the replay
  has in front. The parent-window hop of Ctrl-e writes its line (older,
  `test_cadence_window_hop_log`).
- File > `Close schematic` answered `OK` on the one tab wrote `xschem exit`, which asks its
  box again at a replay; it now writes `xschem exit force` (issue 2231; Open 5).
- `hi_descend_newwin`'s line carries the view as the form held it, a list with the
  schematic's path: a log replayed where that path is not there fails at that line, as
  `xschem load_new_window <path>` would.
- A REPLAY THAT MEETS A QUIT (joined with issue 2169; row X6 of
  `tests/headless/test_replayed_quit_line_asks_2169.tcl`). The typed line
  `replay_action_log_run <file>` whose file ends in a quit line answered `Cancel` stays a
  LIVE line of the new log, with its answer `#= 0`: the door of issue 2169 says its sentence
  and does not raise, so the line is neither `# failed:` (the Command window's older comment
  for a typed line that raises, a typed `source <file>` with an error at its end: the same
  before the round) nor `# declined:` (which is for a door that is the line's one command;
  the Quit inside the file is not that line's command). Where that Quit goes through, the
  process ends inside the typed line or the menu's pick and the log holds neither that line
  nor `xschem exit closewindow force` (older; the join's open card JD-O1).

## Open (the user's to decide)

1. (confirm) The line is the door's own command with its instance (`open_sub_schematic
   x1`). The alternative: the line that only makes the tab (`xschem load_new_window
   <file>`), which loses the instance's place in the hierarchy.
2. (confirm) The Descend form's `New tab` and `New window` and Ctrl-Shift-x are cured with
   the card's door: they wrote the same two lines. The alternative: the File menu's entry
   alone, as the card names it.
3. (confirm) A tab made and taken down again is a comment (`# declined: <the door's
   line>`), not the two live lines of making and closing it.
4. (confirm) `Quit Xschem` and `Close schematic` answered `Cancel` are comments in the log.
   The alternative: the live lines, as before.
5. **Built in issue 2231** (it was: `Close schematic` answered `OK` writes a line of its
   own that a replay does not ask about, or stays `xschem exit`).
6. (leave) One instance name with an unbalanced brace (`x{3`) on the sheet stops the
   replay of the door's line for every instance of that sheet (`open_sub_schematic` reads
   `xschem instance_list` as a list; older, and Ctrl-Shift-x raises Tk's error box there
   before and after alike). Recommended: leave.
7. **Built in issue 2232** (it was: the Quit's save says WHICH window was saved, and
   writes nothing for a save that failed).
8. **Built in issue 2232** (it was: a replay stops with one sentence at a tab's line that
   names a window that is not there).
9. **Built in issue 2232** (it was: File > `Close schematic` of the block's tab with the
   bench edited writes a line that a replay does not ask about).
10. (leave) A typed line of several commands, or a door inside `if`, `catch`, `after`,
    `source` or a proc, stays live whole, and its replay presses the door again (Limits).
    The alternative: write such a line so that the door in it is not replayed.
11. **A look is owed**: driven off screen; the user's own eyes on their own screen have not
   seen it.

## Suite

`tests/headless/test_new_tab_door_writes_its_line_2171.tcl` (both registration lists): rows
U1 to U5 (both arms: the door opens as before, typed and by a script; the scope that keeps
lines out of the log is closed again on every way out, a failing way down included), and
with `--logdir` L1 to L4 (each door's lines), L5 (the card's road of three tabs replayed on
the bench), L6 (the same log in a FRESH xschem: three tabs, no `replay STOPPED`, no autosave
file left), L7 and L8 (the Descend form's line and its replay), L9 and L10 (a tab made and
taken down again: the comment, no line of the teardown, and a replay closes nothing), L11
(what must stay: nothing selected, and `Cancel` at `Already open`), Q1 to Q6 (`Quit Xschem`
and `Close schematic` answered `Cancel`, by the menu and typed, on one tab and in a second
tab; a replay of the comment; what must stay at `OK` and on a sheet with nothing unsaved).
Since 2026-12-20 the nothing-selected half of L11 holds the tab's own line (`xschem
new_schematic create 1 <file>`): that arm's line is changed by issue 2365; the `Cancel` half
stays.
Repair pass 1: the card's road changes tabs by clicks on the tab buttons (L5, L6); T1 to T4
(a click on a tab's button is a line, a second click and a bare switch are not; the door,
a click on the bench's tab, an edit, the door again and the Quit, each log replayed in a
fresh xschem; the guards: a scope that writes nothing, the key to the previous tab); R1 and
R2 (three typed lines that did work and met the Quit stay live; the typed `source` replayed
in a fresh xschem draws its wire); R3 (the same at the door into a new tab, `Already open`
and a busy window; the typed door alone is still its comment); R4 to R6 (a bus instance's
copy and the own-schematic `Yes` in the door's line, each replay asks nothing); R7 (`Close
schematic` answered `Cancel` one level down); R8 and R9 (a second press of the Quit, a run
kept at its box); R10 (the menu's entry pressed as Tk presses it, `invoke active`, the
entry no longer active when the question is answered; the question is a stand-in for
`ask_save`).
The last pass: W1 (every arm: the typed text cut into commands, the closing reader's unit
table line by line); W2 to W5 (by the real road: a line of the door and a wire with no
blank at the `;` stays live at `Already open` and in a busy window; the door and the Quit
typed alone with a tail are comments); W6 (Ctrl-Tab by the real key writes the tab's line,
nothing with one tab, and a typed edit after it is on the same sheet in a fresh xschem).
