# 2313 — Session log: with separate windows, the window a hand brings in front has its line

**STAMP:** `v1 claim=fixed tree=87d1c663c stamped=2026-12-17 fix=taken open=4`

Item O, part 1, of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`: the
thing `c2-close-with-separate-windows-not-tabs-after-a-window-is-closed-the-log-holds-no-line-sa`
(a written Limit of issues 2232 and 2292, sent on to this batch as an item of its own: "with
separate windows: a window's line at every change of the window in front, as tabs have it").

## What a user did and saw

The session log is the file of replayable lines a session writes; Tools > `Replay action
log...` gives it again. With tabs (the default), every click on a tab writes the tab's own
line, `xschem new_schematic switch <window> <file>`, so a replay follows the session from tab
to tab.

With SEPARATE WINDOWS (the setting `tabbed_interface 0`, or a tab taken out with `Detach to
window`) the window that keys, menus and typed commands act on is the one the pointer rests
in. Nothing wrote a line when that changed. A designer with three windows (`tb.sch` in the
main window, `t2.sch` and `t3.sch` opened with File > `Open in new window`) moved the pointer
into the main window, drew a wire and saved. The log held

    xschem load_new_window {.../t2.sch}
    xschem load_new_window {.../t3.sch}
    xschem wire 100 100 200 100
    xschem save

and given again in a fresh xschem the wire and the save were carried out in the window made
last: **`t3.sch` was written with a wire the session never drew there, and `tb.sch` was not
written**. A click on a device and the Delete key deleted the device of that other window.
The same after a close: with the second window brought in front and closed, the lines after
the close were carried out in the third window where the session had gone back to the main
one; and a window one level down, closed with Ctrl-w, had its way up (`xschem go_back 0`)
carried out in another window.

Measured on the code before the change, each as a session and its replay in a fresh xschem
(suite rows in brackets): the pointer itself [E], an Enter through a window's canvas [X], the
keyboard focus with `mouse_follows_focus` off [F], a key typed in another window [K] (under
the Cadence key set too, with a key that set binds on the canvas itself [KC]), a menu
of another window posted [M] and an entry of it picked by keys [MK], the close of the
window in front after a hand's Enter [C] and after a script's switch [CS], a window one
level down closed after a script's switch [U], a click, Delete, undo and redo in the window
the pointer came into [Q], the key `q` and its form answered OK there [QF], a script's
switch and then a typed line [S1], a Waveforms window that the product opened and the
hand's return to the main window [VA, VB; VD with the tabs on and a window made as Ctrl-n
makes it], a Waveforms window closed while it is in front [VC], a Quit with three windows
[QT], and with the tabs on a tab detached to a window [D] and a detached window closed
while it is in front [DC]. In every one the replay wrote another window's file.

## What it does now

**Work in another window than the one the log has in front is preceded by that window's own
line**, the line a click on a tab writes:

    xschem new_schematic switch .x1.drw /home/me/work/t2.sch

(the window, and the file of the sheet it shows). The log's own writers write it (`log_action()`,
`log_action_noecho()` and the click that `log_action_stash_select_at()` holds, through
`log_front_due()`, `src/util.c`), right before the next line of work (a line that is no
comment), and only where the schematic window in front is not the one the log has in front.

- **A window that only came in front gets no line.** A pointer that crosses a window on its
  way to another, a posted menu taken down again, a window looked at and left: nothing is
  written. The Enter of a canvas, the keyboard focus, the key door and a posted menu write
  nothing by themselves (row `H1`).
- **Once.** Work in the same window again, also after a travel through other windows and
  back, has no second line (rows `H2`, `P`). A session of three windows with thirteen lines
  of work in turns holds nine window's lines, one for each time the window of the work
  changed (row `H3`).
- **By these roads into the window, where a line of work follows there**: the pointer, the
  keyboard focus, a key, a menu, a script's `xschem new_schematic switch` (row `S1`), or the
  product itself: a Waveforms window that opened and took the front, after which the hand
  goes back into a schematic window (rows `VA`, `VB`, `VD`); a Waveforms window closed while
  it is in front, after which the main window is in front by the product's rule (row `VC`).
  The line is asked for as the work's line is written, and that is in the middle of its
  command for most lines; the lines that are written after their command left another
  window in front are the next paragraph's. The roads that are not covered are in the
  Limits, each by name.

**A line belongs to the window its command began in.** A line written in the middle of its
command is written in that window, and the window in front then is the one that is asked.
Where the line is written after the command left ANOTHER window in front, the window the
command began in gets its line:

- **The line of a door that makes a window** is written while the window it made is in
  front (`xschem schematic_in_new_window` and `xschem symbol_in_new_window` typed or picked
  in a menu; `xschem load_new_window ...`; Ctrl-n). Where the window the door was used in
  is not the one the log has in front, that window's line stands before the door's line.
  A door that READS its own window (the block selected there) is then carried out at a
  replay where the session used it: the block's sheet opens, the wire drawn there is in
  the block's file and the bench's file is not written (rows `TD`; `TY` for the block's
  symbol). For a door that does not read its window it is one line more and the same end
  (row `DC`: `xschem new_schematic switch .drw ...` before `xschem load_new_window ...`).
- **The own line of a replay run inside the session** (`replay_action_log_run <file>`
  typed, or Tools > `Replay action log...`; and of every command made of several steps that
  write no line, `xschem log_action -suppress push` ... `pop`) is a line of the window the
  replay began in, never of the window it arrived in. After it the log's window is the one
  the replay left in front, so work in the first window again has that window's line
  (rows `RI`: a file whose first line names no window and whose later line goes to the
  second window; given again in a fresh xschem each file is as the session wrote it).
- **A session that begins with two schematic windows** (the second opened by the start, a
  script or `--command`, with no line): until the first line of work the writer knows the
  windows that the start opened, and with a separate schematic window among them it does
  not know which one a replay will have in front, so the first line of work has its
  window's line (rows `ST`; rows `SD` where that first line is a typed door that reads its
  window: the line of the window it was typed for is the log's first line; rows `SS` where
  it is the line the status bar's snap entry writes as the pointer leaves it). The windows
  of the start are noted where a typed line or a menu's pick begins, at a key or a button
  of a drawing area, and at the pointer's Enter into a drawing area. With one schematic
  window, and with tabs alone, nothing is written that was not written before.
- **A key or a button of a drawing area that is carried out inside another command** notes
  its window and its sheet again, so a window's line written there names the sheet the
  window shows as the click or the key arrives, not the one it showed when the outer
  command began (rows `WT`). This is a guard, not a road of the product that was seen: the
  rows stand in for the wait of `xschem simulate`, and with the product's own foreground
  wait (the `Fg` box of Simulation > `Configure simulators and tools`) the hand's clicks
  and keys in another window are not carried out while it waits (see the Limits).

**What the log has in front** is kept at the writer: the window in front when the last line
of work was written; the window that a window's line names (a click on a tab, a typed
switch); a window made since the last line of work (a door that opens a window leaves it in
front, in the session and at a replay, so the work that follows there needs no line); after
a close, the window the close left in front (`log_front_command_end()`); before the first
line of work of a session with a separate schematic window, none (`log_front_start()`).

**A close is a line of work.** Where the window that closes is in front and the log has
another one in front (a script brought it there), the window's line stands before the
close's (row `CS`); after a hand's Enter and a close it stands once (row `C`). The close
button of a window that is NOT in front is carried out from the window in front, which
stays in front: no line names the window that goes (rows `N`, `NU`; `log_front_loan()`,
called from `destroy_window()`, `src/xinit.c`). The same for **a way up that a close
writes and the save of a close's question**: they are lines of work (row `U`: `xschem
new_schematic switch .x1.drw .../blk.sch` before `xschem go_back 0`).

**Which sessions.** Only while the session holds a separate schematic window: the tabs off
and a second window; with the tabs ON a window made by Ctrl-n (`xschem new_schematic
create_window {}`), by the Library Manager's `New window` or by `xschem load_new_window ...
-window`; a tab detached to a window. With the user's settings (the tabs on, the Cadence key
set) that is from the first Ctrl-n on, and it costs one line before work in another window
(row `VD`). **With tabs alone nothing is asked and the log is byte for byte what it was**:
the tabs' own doors write the tab's line (row `T`; one rehearsed session with three tabs, a
Waveforms window, the Cadence key set, clicks on tabs, the hand's doors on the main canvas,
a script's switch of tab, a close with its question, a descent and its way up, run on the
code before and on this code: the two logs are the same, the receipt has it).

**A Waveforms window** holds no sheet. No line names its place, and a line written while it
is in front gets no window's line (row `VC`: its close's line).

**The sheet in the line** is the one the window showed when the command began (an event of
a drawing area, a typed line or a menu's pick as they begin, the end of a command that wrote
a line or that left another window in front: `log_front_begin()`), because a command that
changes the sheet may write its line after it did.

**The line is no command's own line.** It does not tell a wrapper that its command logged
itself (row `W`: `xschem log_action -emitted` answers 0 after it), and it is not taken for
the line of a thing that just came in hand: a copy carried by the pointer into another
window and given up there with `u` writes what it wrote before (row `Y`). It is shown in the
Command window as a tab's line is.

Given again in a fresh xschem, each of the sessions above ends as it ended: the same window
in front, the same sheets, the same file written (rows `b` of every pair), one key further
on too (rows `Q`, `QF`, `MK`).

## Limits

- **The window in front at the session's END is not in the log where no line of work
  followed the last change.** A replay ends with the window of its last line of work in
  front (or the one a door or a close left there). The same for a script's or the
  product's switch that no work follows.
- **A Waveforms window that held a place before a second schematic window was opened stops
  the fresh replay at that window's line.** Windows are named by their place (`.x1.drw`,
  `.x2.drw`, in the order they were made); a Waveforms window takes a place, and no line of
  the log opens it, so in a fresh xschem the schematic window made after it has another
  name. The replay carries out the lines up to the window's line and stops there with
  issue 2232's sentence (`... no tab or window of that name is open here, so the lines
  after this one would land on another sheet. Nothing was changed by this line. Open the
  tabs as the session that wrote the log had them, then give the log again.`). Before this
  issue the same log wrote both windows' work into one sheet and saved it, with no
  sentence. The sentence's advice cannot be followed there: nothing a hand does opens a
  Waveforms window in that place of a fresh xschem (rows `VS`). Not built: a window's line
  that finds its window by its sheet where the name is not open (Open 4).
- **Where the window came in front inside the very command that writes the line**, the line
  names the place alone, with no sheet: issue 2232's fence by the sheet does not hold for
  that line (the one by the name does).
- **A click on a window's title bar, with `mouse_follows_focus` on** (the default; the
  Cadence key file leaves the setting as it is): measured twice with a real pointer and
  real keys under openbox, with two results. With the stock keys the click brought no
  window in front and the first key typed in that window did; with the Cadence key file
  sourced the click brought the window in front before any key. Either way the window's
  line comes with the next work there.
- **`xschem symbol_in_new_window` for a symbol that another window already shows** makes
  no window: it goes to that window, and its line is written after it did. The line of
  the window it ARRIVED in (`xschem new_schematic switch <that window> <the symbol>`)
  stands before the door's line, not the line of the window it was used in. Given again,
  the door is carried out in the symbol's own window, where it does nothing, and the
  replay ends as the session (driven by the closing read; the menu's entry has the same
  shape by its code). `xschem schematic_in_new_window` for a block whose sheet another
  window already shows stays where it is with separate windows.
- **The line of a BLANK window names the folder xschem was started in** (`xschem
  new_schematic switch .x1.drw <that folder>/untitled.sch`), as a blank tab's line does
  (older, beside this issue). Such a log given again from another folder stops at that
  line with issue 2232's sentence and changes nothing. Give it again from the folder the
  session was started in.
- **A start that lets the selection go and ends in no put-down still has no line while a
  separate schematic window is open** (issue 2303's Limit, not changed). Measured by the
  second reading with a second window open: a click on a device, the key `t`, its form
  given up with Escape: the session ends with the device let go, the replay with it
  selected, and Delete then deletes it at the replay only. Lifting the Limit needs
  `start_let_go_own()` (`src/save.c`) changed and three rows of issue 2303's suite turned,
  and it would still be wrong where a script or the product switched: left.
- **Shift-E in the Waveforms window (issue 2335)** brings the design's window in front by
  the product's own switch and writes its one line, `wviewer::waves_to_schematic ...`.
  With a separate schematic window open that line is a line of work like any other: it is
  preceded by the design window's line where the log has another window in front. Not
  driven with separate windows here. The press's line needs the ASE-L session and its
  Waveforms window up, which no line of the log opens.
- **A window the replay worked in and that is not in front at its end keeps its picture**
  until it is drawn again (the key `f`, a wheel notch, an Expose): issue 2294's Limit, not
  changed here.
- **A log written before this change** holds no window's lines and is read as it was: its
  lines are carried out in the window the replay has in front (row `Ec`).
- **A line names its window by its place and its sheet**: a replay begun with other windows
  open, or with a window made by a road that writes no line, stops at the line with one
  sentence and changes nothing, as for a tab's line (issue 2232).
- **The status bar's snap and grid entries write a line when the pointer LEAVES them**
  (`xschem set cadsnap <v>`, `xschem set cadgrid <v>`: their `<Leave>` binding, older, the
  value is the same). That line is a line of work like any other, so a window that the
  pointer only crossed OVER ONE OF THOSE TWO ENTRIES gets its window's line before it, with
  no work done there. Harmless at a replay. "A window that only came in front gets no
  line" holds for a pointer that keeps off those two entries.
- **The Cadence key Ctrl-Shift-N** (`cadence::open_inst_sch_readonly`: the selected block's
  sheet, read-only, in a new window) and **the key Alt-i** (the selected block's symbol in a
  new window) wrote no line at all when this issue was closed. Since issue 2359 each writes
  the line of its door (`xschem new_schematic create_window noalert <sheet>` and `xschem set
  readonly 1`, on a block and on a `lib/cell` note; `xschem symbol_in_new_window`), and the
  log given again opens that window. With the Cadence key file the key Alt-i is that file's
  `i` (the form `Create Instance`), so the key reaches this door only without that file; and
  where the session's press met the box `Unable to open file`, the line given again meets
  the same box (issue 2359, Limits).
- **A door's key typed in a window that only the keyboard brought in front** (the pointer
  on no canvas). The window a door's line belongs to is noted as the key arrives, and that
  is still the window that was in front before the key: the key itself brings its window
  in front, inside its command. For Ctrl-n, which does not read its window, the line
  before the door's line may name that other window: one line, the same end. The key
  Alt-e writes a line of its own before it makes its window (`xschem unselect_all`), and
  that line has the right window's line. By reading, not driven.
- **A session that begins with two schematic windows (the tabs off, a launch with two
  sheets): what is left.** The windows of the start are noted where a typed line or a
  menu's pick begins, at a key or a button of a drawing area, and at the pointer's Enter
  into a drawing area (rows `ST`, `SD`, `SS`). The first line of work has no window's line
  only where none of these came before it AND another window than the one the start left
  in front is in front as it is written: a script that switches the window and then writes
  a line itself; with `mouse_follows_focus` off, a window that the keyboard focus alone
  brought in front while the pointer has entered no sheet yet, and a first line from the
  status bar's snap or grid entry. What a designer meets there: the log given again in an
  xschem started the same way carries that first work out in the window the start left in
  front, and a save writes that window's file. Not driven. With the tabs on a session
  begins with one schematic window and this is not met.
- **After a close of the window the log has in front**, the writer takes the window the
  close left in front. The session picks that window by its own order of windows, and a
  replay by its own; they agreed in every pair driven. A session whose windows were raised
  in another order than they were made was not driven: there the work right after a close
  may be carried out in another window when the log is given again.
- **A close of a second window that was answered `No`** (Ctrl-w on a window that holds an
  unsaved edit, the box `Ask Save`) writes the window's line and `xschem new_schematic
  destroy <window>`, and nothing that says the answer (older, beside this issue). The log
  given again stops at that line with the engine's own box, `<sheet>: UNSAVED data: want to
  exit?` (`OK`, `Cancel`); answered `OK`, the replay ends as the session did. Driven with a
  real pointer in the user's form (the tabs on, the second window made by Ctrl-n); `Cancel`
  was not pressed.
- **Inside a command that waits.** Driven with the product's own foreground wait of
  Simulate (`xschem simulate` with the `Fg` box ticked: `execute_wait`; a command that
  takes its time stood in for the simulator): while it waits, the hand's clicks and keys
  in other windows are NOT carried out; the window in front stays the waiting one and
  nothing is written. So the road of rows `WT` (the hand at work in two windows during
  `xschem simulate`) arises only with the rows' stand-in, which puts up no mark of a wait;
  the note taken again at a key or a button of a drawing area inside another command is a
  guard. Not driven: the other waits that go through `execute_wait` (the external editor
  of the netlist, the PDF conversion) and the wait for the GAW viewer. If one of them let
  the hand through, a line written there by another road than a key, a button, a typed
  line or a menu's pick would name its window by the place alone, without the sheet.
- **The own line of a command made of several steps** belongs to the window it began in
  only where its steps are kept out of the log from Tcl (`xschem log_action -suppress
  push` ... `pop`), where it left another window in front, and for the first line that
  Tcl gives after it. A replay run inside the session is such a command (rows `RI`); the
  others (ASE-L's and the Waveforms window's composites) leave the window in front as it
  was and are not changed by this.
- **Lines that the product writes while it lends a schematic window** (ASE-L and the
  Waveforms window work on the design's window and give the front back) are lines of work
  in that window and get its line; the hand's next work in its own window gets that
  window's line. More lines, the same end. Not driven.
- **Without a display** there are no windows: nothing of this is asked, and the rows print
  a `skip:` line there.
- **Not driven**: a log whose own lines open the Waveforms window (a run of ASE-L given
  again); ASE-L's roads that leave or lend the design's window (`ase::ui::raise_window_entry`
  through `route_design`, `run_for_window`, `select_on_design`,
  `ase::show_in_browser_for_current`, the `annot_*` procs, `load_state_replay`);
  `alt2::activate`; the undo in memory.

## Open (the user's to decide)

1. **Held, or at the change.** Built: the line is held and written right before the next
   line of work in a window the log does not have in front. The other way (this issue's
   first cut): a line at every change of the window in front, also for a window only
   crossed; a session of three windows then wrote 60 window's lines for 25 lines of work.
2. **A window made by Ctrl-n, or a tab detached to a window, with the tabs on** gets the
   lines too (by the kind of window, not by the setting). The other way: only where
   `tabbed_interface` is 0; a session with such a window then replays its edits in the
   wrong window, as before (rows `VD`, `D` red).
3. **A script's or the product's own switch** is covered where a line of work follows.
   The other way: only the hand's doors (the first cut; row `S1` red, and the cases of a
   Waveforms window with it).
4. **The stop at a window's line whose name is not open** (the second Limit) stays as the
   fail-safe. A cure, not built: the line finds its window by its sheet where the name is
   not open.

## Tests

`tests/headless/test_window_line_at_change_of_front_2313.tcl`: every row is a second xschem
with a session log of its own on the suite's display, and its replay in a third one on the
files as they were, in an xschem that writes a session log of its own. Seen red on the code
before the change (the whole suite run on a build of it): all rows but the guards `Ec` (a
log of before), `Na`, `Nb` (the close button of a window not in front), `NUa`, `NUb` (the
same with that window one level down) and `T` (the tabs on: the lines as they were); `Z`
(no second xschem is left) is red there because the replay of row `TY` stands until its
`timeout`.
The rows of the held form (`H1a`, `H2a`, `H3a`), of a script's switch (`S1`), of the
Waveforms window (`VA`, `VB`, `VC`, `VD`) and of the wrapper's word (`W`) were seen red on
this issue's first cut too. Rows `VS` are the second Limit, driven: the session's log names
the second window by the place after the Waveforms window's, and the fresh replay stops at
that line. In row `QF` the form of the key `q` is stood in for (it answers
`tag=XQ`, OK) and the object is a wire, whose form is the one-line one; the form of a device
was not driven. Rows `VA`, `VB`, `VD` and `VS` open a real Waveforms window; row `VC` and row `P`
use a stand-in (the mark of its context, the viewer's own record). The rows need the
display: without one the suite prints two `skip:` lines and checks nothing, and it is
registered in the display list alone.

The rows of "a line belongs to the window its command began in" (`TDa`, `TDb`, `TYa`,
`TYb`, `RIa`, `RIb`, `STa`, `STb`) were seen red on the held form as it stood before that
rule (the suite run on that build): no line of the second window before the typed door's
line and the wire written into the bench's file; the replay's own line under the line of
the window it arrived in and the bench saved with two wires for three; no line before the
first wire of a session begun with two windows and both wires in the second sheet's file.
Row `DCa` turned with the rule: a door used in the main window while the log has the
detached window in front now has the main window's line before its own (one line more);
`DCb`, that log given again, ends as the session, as before. Rows `WT` were seen red on the
build before the note is taken again at a key or a button carried out inside another
command, rows `SD` on the build that still took the note again at the end of a door's
command before the session's first line of work, and rows `SS` on the build that noted the
windows of the start at a typed line, a menu's pick, a key or a button only (no line
before the snap entry's line; given again, both wires in the second sheet and that file
written with them). In rows `TY` no work is done in the symbol's window. Rows `WT` are a
guard of the note alone: the door is the real `xschem simulate`, but its wait is the rows'
own stand-in (the proc `simulate` replaced by one that drives the hand's clicks and keys,
with no mark of a wait), and the product's own foreground wait lets no such click or key
through. In rows `ST`, `SD` and `SS` the start is a script's `xschem new_schematic create`
before the session's first line; in rows `SS` the pointer's way is an Enter sent to the
main canvas and an Enter and a Leave sent to the snap entry (its own binding writes the
line).
