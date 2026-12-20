# 2363 — A replay goes on at a tab or window whose internal name is shifted

**STAMP:** `v1 claim=fixed tree=ad64bbb83 stamped=2026-12-20 fix=taken open=4`

xschem names its tabs and windows by their place (`.x1.drw`, `.x2.drw`). A Waveforms window
takes a place and no line of the session log opens it, so a schematic tab or window made
after it has another name in the fresh xschem the log is given to. Issue 2358 left that as
its first Limit and its Open 1: the replay stopped at the first line that names such a tab
or window. Here the log itself says which name a new tab or window got, and the replay
keeps the session's name beside the name here. This way was chosen within the batch
that built it (issue 2358's Open 1 stays the user's to decide). A log that gives another
log again keeps its own names, and the inner log its own (the heading `A log that gives
another log again` below). A log that stops ends the log that gave it, up to the log a person gave
(the heading `A log that stops ends the log that gave it` below), but where the door's
line says that its session's own replay had stopped at that same line, in which case the
replay goes on as the session did: on one road of two
sessions' names, driven as a real session, the replay therefore stops where the session
went on (the first Limit; the other way is Open 4). The receipt is
`doc/claude/left_1915_batch/receipts/R15-O-fix.md` (its part on issue 2363); the suite is
`tests/headless/test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363.tcl`.

## What a designer did and saw

Measured on the code before, by real keys and a real pointer on a private display, the
Cadence key file sourced, the log given again in a second, fresh xschem:

1. **A second window.** A Waveforms window is open. Ctrl-n makes a second schematic window
   (`.x2.drw`), a sheet is loaded and a wire drawn there, a wire in the first window, a
   wire in the second again, a save, the second closed by Ctrl-w, a wire in the first. The
   log given again made the second window as `.x1.drw` and stopped at `xschem new_schematic
   switch .x2.drw <sheet> sheet`: `... no tab or window of that name is open here, so the
   lines after this one would land on another sheet. Nothing was changed by this line.
   Open the tabs as the session that wrote the log had them, then give the log again.`
   The advice could not be followed: no door opens a tab at a chosen name.
2. **A tab.** The same with the tab bar's `+` and Shift-Tab: the same stop.
3. **The Waveforms window closed before the second window is made.** The second window
   takes the freed place (`.x1.drw` in the session and here). The replay passed the
   Waveforms window's close (issue 2358) and then refused the second window's close:
   after a passed line no line of the log had proven that name.
4. **Two windows after the Waveforms window.** The log's `.x2.drw` is open here and shows
   the other window's sheet: the stop `... the tab of that name holds t3.sch here, and
   held t2.sch in the session that wrote the log ...`.
5. **A window before the Waveforms window and one after it**: the stop at the later one
   (`.x3.drw` is not open here).
6. **The second window closed by its corner over an unsaved wire** (the box answered OK):
   given again the replay stopped at the window's line, before the close.

## What it does now

**The log says which name a new tab or window got.** In an xschem where a Waveforms window
has taken a place, the line of a door that made a tab or window is followed by a line of
its own:

    xschem new_schematic create_window {}
    xschem new_schematic made .x2.drw

It is written by the log's one writer (`log_front_due()` and `log_made_write()`,
`src/util.c`), not door by door: the ONE schematic tab or window that is there when a live
line is written, and was not there at the live line before it, is taken for the one that
line's door made (every door writes its line after it made its tab or window), and its
name is written right after that line. Where two or more were made since the live line
before, no name is written for any of them. A session in which no Waveforms window took a
place writes its log as before, line for line (row `K1`).

**The replay keeps the session's name beside the name here.** While the replay door runs a
file, the engine tells every tab or window it makes, with the name and the number it gave
it (`replay_made_tell()`, `src/xinit.c`; `replay_made_note`, `src/xschem.tcl`). At a
`made` line (`replay_made_line`) an entry is made only where the line right before it, by
the file's line number, made exactly one schematic tab or window here: the session's name
beside the name here. WHAT THAT LINE MADE IS READ WHEN THE `made` LINE IS READ, with the
test of the log's writer (`replay_made_here`): of the tabs and windows the engine noted
while the line ran, those that are still open and are no Waveforms window. A Waveforms
window is built on a window and is one only after that window was made, so it is told by
its mark where it stands (the engine's list of what is open, `replay_open_list()`,
`src/scheduler.c`), not at its making; the replay goes to no window to learn it. A line
that brought a Waveforms window alone made nothing the writer would have named: the name
is not followed (rows `HV1`, `HV3` by a script's line, row `HV4` by the line of ASE-L's
Session > `Load State` with a state that says a Waveforms window is open); a line that
made one schematic window and brought a Waveforms window made one (row `HV2`); a tab made and closed again by one line is not
counted (row `NQ`). The name here is read from the engine at the making; never from the
order of the places, never by looking for a sheet. An entry holds the number the engine gave that
tab or window (a number is never given twice), so a tab or window closed by another road,
or one made later at the same place, is never taken for it (row `XE`).

**Every later line that names that place is carried to the entry's tab or window**
(`replay_name_line`, called from the `new_schematic` branch and from `xschem switch`,
`src/scheduler.c`): `switch`, `switch_no_tcl_ctx`, `destroy`, `detach`. Where the line
names a sheet, the entry's tab or window must show it (a never-saved sheet for a
never-saved sheet): the sheet is still compared, as a second check. An entry stands for the
proof of the place that issue 2358 asks for after a passed line: such a line needs no
further proof. A close ends the entry when its tab or window is gone; a `detach` ends it
too. A close asks its box wherever it is carried out, as before (rows `U1`, and `B3` of
issue 2358's suite): no word lets a window go without its question.

**A name the replay holds no entry for goes exactly as issue 2358 has it** (a log written
before this issue has no `made` line at all: rows `W3`, `K1`, and `N2b`, `N8b`, `P2b`, `B3b`
of issue 2358's suite). The lines that go by the order of the places or of the visits
(`xschem exit`, `destroy_all`, `switch previous`, `next_tab`, `prev_tab`) are as issue 2358
has them.

**Never to another window.** Where something does not fit the replay stops with one
sentence in the Command window (the Command window comes in front, and the status line
says `The replay stopped at a line that names a window; see the Command window`, as for
issue 2358's stops). `<line>` is the line as the log has it:

- the name was never made by the replay (the line before its `made` line made no tab or
  window here), or the line before made two or more, or the name was closed or made a
  window of its own by an earlier line, or its tab or window is no longer open: `<line>:
  the line was not carried out. <name> is the name a tab or window had in the session that
  wrote the log, and here that tab or window <reason>. Nothing was closed, drawn or
  changed by this line. Do this step yourself in the tab or window it was meant for, then
  give the lines after this one by hand.` The reasons: `was not made by the replay: the
  line before the line that named it made no tab or window here`; `cannot be told from
  another one: the line before the line that named it made two or more tabs or windows
  here`; `was closed by a line of the log before this one`; `was made a window of its own
  by a line of the log before this one, and the log's name is not followed after that`;
  `is no longer open`.
- the line names a name the log never said was made, and that name here is the tab or
  window the replay made for another name: `<line>: the line was not carried out. <name>
  here is the tab or window that the session that wrote the log had at <other> (the
  replay made it at the line that named it), and the log's own <name> is not known here.
  ...`
- the entry's tab or window shows another sheet than the line names: `<line>: the line
  was not carried out. <name> of the session that wrote the log is <here> here (the
  replay made it at the line that named it), and <here> shows <sheet here> here where the
  session's showed <sheet>. ...`
- a `made` line names a name the replay still holds open (the session had closed that one
  by a step the log does not hold): `<line>: the replay stops here. The line before this
  one made <here> here, and the log says it was <name> in the session that wrote the log;
  but the replay still has <held> open as the session's <name>: the session had closed
  that one by a step the log does not hold. Nothing was changed by this line. Close the
  tab or window the session had closed, then give the lines after this one by hand.`
- a line that fails where it was carried to keeps its own sentence, with the line as the
  log has it: `<line> (carried to <here>, the name the session's <name> has here): <the
  sentence>`.

Typed by hand, in a script or in a sourced file, `xschem new_schematic made <name>` changes
nothing and answers the count of tabs and windows.

## A log that gives another log again: each log's names are its own

A session in which a log was given again (Tools > `Replay action log`) holds the door's own
line `replay_action_log_run <file> <bytes> <checksum>` (issue 2294); that session's log,
given again, runs that file inside its own replay. The names the two logs say are of two
sessions.

**What was found on the first form of this item** (one list of names for every file the
replay runs; measured with no display, the tabs on, two logs written by hand, the outer
one with the door's own record of the inner one):

    inner.log:  xschem new_schematic create
                xschem new_schematic made .x1.drw
                xschem wire 0 0 100 0
    outer.log:  xschem new_schematic create
                xschem wire 0 100 100 100
                replay_action_log_run inner.log 84 393f1ce0
                xschem new_schematic switch .x1.drw {untitled-1.sch}
                xschem wire 0 200 100 200

The outer session had its own tab at `.x1.drw` and the inner log's tab at `.x2.drw`. Given
again, the replay answered 1 with no word and drew the outer log's last wire in the tab
the inner log made (`.x1.drw` one wire, `.x2.drw` two): the name the inner log said was
still held when the inner file had ended. Building stopped there; what follows was decided
within the batch and built after.

**What it does now** (`src/xschem.tcl`):

- **The names are kept for each file under way.** A file's `made` lines make entries in
  its own list alone (`replay_made_line`). A file's list goes when the door leaves the file,
  at its end, at a stop or at an error (`replay_names_drop`, called by `replay_quit_disarm`);
  all go at the outermost door's start.
- **A line looks in the list of its own file, and in no other** (`replay_name_line`). No
  line is carried by an entry of another file. The two logs above now end as the session:
  `.x1.drw` two wires, `.x2.drw` one (rows `XN`, `NA`); three logs deep, each with a tab of
  its own, the middle and the inner one both saying `.x7.drw`, every log's wires are in its
  own tab (row `ND`).
- **Where its own file holds no entry for the line's name, and a file further out holds
  one for that name, the replay of the inner log stops** (row `NB`): `<line>: the line was
  not carried out. This log is being given again by a line of another log, and that other
  log holds <name> as the name of a tab or window of its own session; this log does not say
  that it made <name>, so it cannot be told which tab or window the line means. Nothing was
  closed, drawn or changed by this line. Do this step yourself in the tab or window it was
  meant for, then give the lines after this one by hand.`
- **Where that name here is the tab or window a file under way made for another name, it
  stops too**: for the line's own file with the sentence above (`<name> here is the tab or
  window that the session that wrote the log had at <other> ...`, row `G3`), for a file
  further out with `<line>: the line was not carried out. This log is being given again by
  a line of another log, and <name> here is the tab or window that the session of that
  other log had at <other> (the replay made it at the line that named it); this log's own
  <name> is not known here. ...` (row `NF`). Else the line goes as issue 2358 has it.
- **The engine's note of a making is kept for each file under way** (`replay_lines_at`,
  `replay_made_note`): a tab or window made while an inner file runs counts for the inner
  file's line and for the door's line of each file further out. A real session was read
  first (Tools > `Replay action log...` picked in the menu beside a Waveforms window, the
  inner log makes one tab): its log holds the door's line and, right after it, the name of
  that tab:

      replay_action_log_run inner.log 151 5a46336f
      xschem new_schematic made .x2.drw

  Given again in a fresh xschem the outer log's name is kept for the tab the inner log
  made, its lines are carried there, and the replay ends as the session did (rows `NE1`,
  `NE2`; on the first form it stopped at the tab's line). Where the inner log made two or
  more, the outer name is not followed and its line stops the replay (row `NG`).
- **After a stop of an inner log the outer log stops too**, at the door's line (the next
  heading; rows `NB`, `NC`, `NF`). Before that was built the outer log went on with the
  line after the door's line, on the sheet and in the tab or window in front then: an
  older hazard, for every stop of an inner log, cured there. The inner log's names are
  gone with it either way.

## A log that stops ends the log that gave it

**Built.** A log given again by a line of another log (the door's line,
`replay_action_log_run <file> <bytes> <checksum>`) that stops at one of its lines now
stops the log that gave it, at the door's line, and so on up to the log a person gave.
No line after a door's line of a log that stopped is carried out, but where the door's
line itself says that the session's replay stopped at that same line (below: `The door's
line says where its session's replay stopped`). The stop of each log is
said once in the Command window, in the form of the door's other stops: the inner log's
own sentence first, then for each log further out `# replay STOPPED in {<that log>}:
replay_action_log_run {<the log it gave>}: that log stopped at its line <n> (its own
sentence is above). No later line was carried out: do the rest by hand, from the line
after the one that log stopped at.` The door a person gave answers 0, as at any stop, and
raises nothing. It holds for every stop of an inner log: a line that names a tab or
window the replay cannot tell (this issue's and issue 2358's sentences), and a line that
raises an error of its own. A line `replay_action_log_dialog` of a log (an older log's
line: the chooser opens and a person answers it) whose chosen log stops ends the log that
held it the same way (row `XT`). The code: `replay_action_log_run`,
`replay_ended_sentence`, `replay_ended_line`, `replay_ended_word`, two lines of
`replay_action_log` and the end of `replay_action_log_dialog` (`src/xschem.tcl`). The tip of the day is
`replay-inner-stop-ends-outer-log` (`src/startup_quiz_bank.tcl`).

**What it was, measured before it was built.**

- *After a stop of an inner log the outer log went on* (older than this item; on the code
  before it the door answered 1 and the outer log's later lines were carried out on the
  sheet, and in the tab or window, that was in front then). A real session with no
  Waveforms window: a wire, a save, Tools > `Replay action log...` with a log whose second
  line names a tab that is not open (`xschem wire 0 0 100 0`, `xschem new_schematic switch
  .x8.drw {untitled.sch}`, `xschem wire 0 50 100 50`): the replay stops there in the
  session, its sentence in the Command window, and the designer draws one more wire. THE
  SESSION'S OWN LOG HOLDS THE DOOR'S LINE ALL THE SAME (`replay_action_log_run inner.log
  <bytes> <checksum>`, written whether the log went through or stopped), followed by the
  wire drawn by hand and by no window's line. Given again on the code before this item
  and on the work before this heading alike: the inner log stops again, the outer log
  goes on, the door answers 1, three wires as in the session.
- *The road of two sessions' names.* A Waveforms window is open. A tab is made
  (`.x2.drw`, never saved, nothing drawn); back in the main tab, a wire and a save. Tools
  > `Replay action log...` with a log of ANOTHER session, one of two tabs and no Waveforms
  window, which names ITS `.x2.drw`: `xschem new_schematic create`, `xschem new_schematic
  create`, `xschem new_schematic switch .x2.drw {untitled-1.sch}`, `xschem wire 0 0 100
  0`. In the session that line went, by its name, to the session's own tab `.x2.drw` and
  drew there (no stop); the designer then drew one more wire, which went there too. The
  session's log ends with the door's line and that wire: no window's line after the
  door's line. Given again in a fresh xschem (the session's tab is `.x1.drw`, the inner
  log's tabs `.x2.drw` and `.x3.drw`): the inner log's line names a name the outer log
  holds and the inner log stops there (its wire is drawn nowhere); before this heading
  was built the outer log went on and ITS LAST WIRE WAS DRAWN IN `.x3.drw`, a tab the
  session never drew in. Now the outer log stops at the door's line and that wire is
  drawn nowhere (rows `NK1`, `NK2`).

**The door's line says where its session's replay stopped.** A session in which a replay
stopped holds the door's line all the same, followed by what the designer did by hand
after the stop (the first measurement above); that log given again has to go on past the
door's line, as the session did. So where the log a person's door gave stopped at one of
its lines, the door's line carries one more word after the record, the number of that
line:

    replay_action_log_run stops.log <bytes> <checksum> 2

(`unknown` in the number's place where the error names no line.) A replay that ran to its
end, and one that stopped at an answered quit line, write the line as before, byte for
byte. Every writer of the line takes the word with the record (`replay_door_line`): the
menu's and the palette's entry and `replay_action_log_dialog` typed (`replay_dialog_line`),
the door typed alone and the typed line taken apart at the door (`replay_door_typed_line`),
the older command `replay_action_log <file>` typed by hand. Read inside a log that is
being given again (`replay_action_log_run`, its fourth argument):

- **the inner log stops at the line the word names**: its stop is said as before, the
  door answers 0 and raises nothing, and the log that holds the door's line goes on, as
  the session did (rows `XA`, `NM`; three logs deep `XD`, `NP`; real sessions: rows `M3`,
  `M4`, `TS1` to `TS4`, `OS1`, `OS2` of issue 2294's suite);
- **the inner log stops and the door's line has no word, or names another line**: the
  door's line stops as above; where there are two lines the sentence names both: `...
  that log stopped at its line <n>, and in the session that wrote this log it stopped at
  its line <m> (its own sentence is above). No later line was carried out: do the rest
  by hand, from the line after the one that log stopped at here.` (rows `XB`, `NN`);
- **the inner log runs to its end and the door's line has a word**: lines ran here that
  the session never carried out, and the door's line stops: `... that log ran to its end
  here, and in the session that wrote this log it stopped at its line <m> (lines of it
  were carried out here that the session never carried out). No later line was carried
  out: compare this xschem with the session's, then do the rest by hand.` (rows `XC`,
  `NO`);
- **the inner log ends at a quit line that is not carried out and the door's line has a
  word**: a quit line that asked and was answered so that xschem stays, or an `xschem
  exit force` that the replay refused because the sheet in front held unsaved work
  before the replay began (the word is compared at both, before the door answers 0). The
  log's writer puts no word on a door's line for such an end, so a word says that the
  session's replay ended by an error at the line it names; the door's line is met by a
  stop at that line alone, and what it says goes by where the quit line stands:
  - AFTER the line the word names, the log went on past that line: the door's line stops
    with the sentence of the case above (rows `QA` to `QD`, real sessions whose inner
    log is a session's own log with its quit line; row `QI`, a refused `xschem exit
    force`);
  - BEFORE it, nothing was carried out here that the session did not carry out: the
    door's line stops with the sentence of two lines, `... that log stopped at its line
    <n>, and in the session that wrote this log it stopped at its line <m> ...` (row
    `QG`, a refused `xschem exit force`; row `QJ`, a quit line that asked);
  - AT it, the log stopped at the line its session's replay stopped at: the door's line
    is met, the door says nothing more and the log that holds it goes on (row `QH`);
  - where the quit line's number is not known (the error's record names no line), or the
    word is `unknown`, the sentence of two lines is said with `before its last line` or
    `at a line that is not known` in the number's place: it claims no line carried out
    beyond the session's.

Given by a person or a script outside a replay (the line pasted or typed with its word)
the word is taken and compared with nothing; the door writes its own line for what
happens here (row `XW`).

**What it costs.** A log written BEFORE this by a session whose replay stopped holds the
door's line without the word: given again it stops at the door's line, where the session
went on (it cannot be told that the session's replay had stopped there). Row `M4b` of
issue 2294's suite holds it. Before this issue such a log went to its end, and it ended
as the session had only where the stop of the inner log had left the same sheet and the
same tab or window in front.

**Not changed, where the door's line has no word.** A stop at a quit line that a person
answered at its box (issue 2169): the log that gave that log goes on after it, as before
(row `Q15` of that issue's suite; rows `QE`, `QF`: a real session and its log given
again). Where the door's line has a word, see the last case above.
The older command `replay_action_log <file>` as a line of a log raised its file's error
to the log that held it before this item and still does.

## Why a line of its own, and not one more word on the making line

- The making lines are of many commands, each with its own words (`xschem new_schematic
  create_window {} [file]`, `xschem new_schematic create [{} file]`, `xschem
  load_new_window [-window] <file>`, `hi_descend_newwin <instance> <row> <place> <count>
  <mode>`, `xschem symbol_in_new_window`, `xschem load -gui <file>`). A word more would
  have to be taken by every one of them, and the code before would read it as a word of
  its own command (a file, a mode). Read in the code, not driven.
- A line of its own was driven on the code before (below): it does nothing there.
- One writer adds the line after any door's line, also a door written later; a word needs
  every door changed.

## What a log written before does with the new code

It holds no `made` line, so the replay makes no entry and every line goes as issue 2358
has it. Where the shifted name is not open here, or shows another sheet, the replay stops
at the shifted window's line with the sentence it had (rows `W3`, and `N2b`, `N8b`, `B3b`
of issue 2358's suite), and a close line before any passed line goes by its name (row
`P2b` there). WHERE THE SHIFTED NAME IS THE NAME OF ANOTHER PLACE HERE THAT PASSES THE
LINE'S PROOF, THE LINE IS CARRIED OUT THERE, as it was before this issue: not cured (a
Limit). Measured in a real session beside a Waveforms window (a wire, Ctrl-n, a wire, the
tab bar's `+`, two wires, Ctrl-w of the window answered No, two wires, the quit) whose log
the code before wrote: given again, the window's line `xschem new_schematic switch
.x2.drw <untitled-1.sch> sheet` passes its proof at the SECOND place made here (a
Waveforms window in the session moves the place's name and the number of a never-saved
sheet by one together), the close closes the TAB with its two wires where the session
closed the window, and the two later wires land in the bench (14 wires there; the session
12). The code before does the same with that log and with a log of this code; this code
on its own log of that session ends as the session did. Five looks were taken of it:
the session on the code before; its log given again to the code before, and to this
code; the log this code writes of the same session given again to the code before, and
to this code.

## What a log written by the new code does in the code before

Driven on the binary and the Tcl of the commit before (logs written by hand in the new
form): `xschem new_schematic made <name>` is no sub-command there; the command does nothing
and answers the count of tabs and windows, with no word and no stop. A door's line with
the line its session's replay stopped at (`replay_action_log_run <file> <bytes>
<checksum> <line>`) stops the replay there with Tcl's own sentence, `wrong # args: should
be "replay_action_log_run path ?bytes? ?sum?"`; nothing lands. Every other line goes as
it went in the code before (the road of the heading above included), and no work lands in
another window than before.

## The doors that make a tab or window, the line each writes, and the name

Every door below writes its line after it made its tab or window, so the writer's name
follows that line. "Driven" names the row; every other door is not driven in the user's
form.

| door | its line today | the name follows |
|---|---|---|
| Ctrl-n (`cadence::new_blank_window`) | `xschem new_schematic create_window {}` | driven by the real key: rows `W1`, `D1`, `B1`, `L1` |
| the tab bar's `+` (`tab_add_by_hand`) | `xschem new_schematic create` | driven by the button's own command: rows `T1`, `L1` |
| `xschem new_schematic create_window {} <file>` typed in the Command window | the typed line | driven: row `L1` |
| `xschem new_schematic create {} <file>` typed | the typed line | driven: row `L1` |
| `xschem load_new_window <file>` typed | the typed line | driven: row `L1` |
| File > Open in a new window or tab, and its key | `xschem load_new_window {<file>}` (the engine's own, after the form) | not driven |
| the tab menu's Open entries, File > Open recent, the Library Manager's open in a window | `xschem load_new_window [-window] {<file>}` (`tab_door_log`) | not driven |
| the tab menu's entry to the other view of a cell | `xschem new_schematic create 1 <file>` (`tab_door_log`) | not driven |
| Ctrl-Shift-N, Ctrl-Shift-X, the Descend form's new tab or window (`hi_descend_newwin`, `open_sub_schematic`) | the door's own line (`hi_descend_newwin ...`) | not driven here (the fixture's block could not be descended into from the second xschem); issue 2359's suite presses Ctrl-Shift-N beside a Waveforms window |
| Alt-i (`xschem symbol_in_new_window`) | `xschem symbol_in_new_window` | not driven |
| the Command palette's rows | the line of the door the row runs | not driven |
| ASE-L's Session > Design Window (`ase::ui::design_window`) | `xschem load -gui {<design>}` and `xschem set readonly 1` | not driven |
| `xschem schematic_in_new_window` typed | the typed line | not driven |
| `detach` (a tab made a window of its own) | `xschem new_schematic detach <name>` | makes no new name: no `made` line; given again the line is carried to the entry's tab and ends the entry (row `G6`) |
| the Cellview form's Sym and Sch buttons (`cellview_edit_item`, `cellview_edit_sym`, `hier_traversal`), the Load form's further files (`load_additional_files`), the symbol opened after Make symbol (`make_symbol_dialog`) | none: the engine's `xschem load_new_window <file>` writes no line where a file is named (older, not changed here) | as for a script's call, below; not driven |
| a script's `xschem new_schematic create...` (a sourced file, a hook: no line) | none | the name follows the next live line; given again the name is not followed and its lines stop the replay (rows `S1`, `S2`; Limits) |
| one typed line that makes two | the typed line | no name for either (row `L3`) |

## Which Limits of issue 2358 this cures, and which stay

- Its first Limit (the replay does not go on at a window whose name is shifted): cured for
  a log that says which name its tabs and windows got. It stays for a log written before,
  and for a tab or window whose name the log does not say (below).
- "Before any passed line a line that names a place with no sheet goes by its name" (its
  rows `P1`, `P2`): cured where the log says the name (row `P2` there now closes the
  window the session closed); it stays for a log written before (row `P2b`) and for an
  older log's close of a Waveforms window (row `P3`).
- "After a passed line a close of a window that no window's line has proven is refused"
  (its rows `R5a`, `R6`): cured where the log says the name (rows `R5c`, `R6b` there, row
  `F1` here); it stays for a log written before.
- "Two windows that show the same sheet stop a window's line after a passed line": for a
  name the replay holds an entry for, the sheet is compared with the entry's own tab or
  window alone. Read in the code, not driven.
- Every other Limit of issue 2358 stays as it is written there.

## Limits

- **A log that gives another log again.** A line of the inner log that names a name the
  outer log holds, or a name that here is a tab or window the outer log made, stops the
  inner log (rows `NB`, `NF`, `NK2`), also where in the session the inner log's line had
  worked in the outer session's tab of that name: the log cannot tell. The outer log then
  stops at the door's line (the heading `A log that stops ends the log that gave it`): ON
  THIS ROAD THE REPLAY STOPS WHERE THE SESSION WENT ON, and the lines after the door's
  line are left for a hand. A name an inner log says is never the outer log's: where the
  outer session went on working in a tab an inner log made, the outer log reaches it by
  its own name's line after the door's line, and only where the inner log made exactly
  one tab or window (row `NG`).
- **A log written before the door's line had its word**, by a session in which a replay
  stopped and the designer went on by hand, stops at the door's line when it is given
  again (the same heading, `What it costs`): the session went on, the replay does not.
- **The word says the line, not the reason.** An inner log that stops at the line the
  word names, for another reason than in the session, goes on as if it were the same
  stop: the lines before that line were carried out both times, the line itself neither
  time.
- **`unknown` in the word's place** (the error named no line) never matches: that log
  given again stops at the door's line.
- **A stop at a quit line that a person answered** does not stop the log further out
  where the door's line has no word (the same heading, `Not changed`). Where it has one,
  the door's line stops unless the quit line is the line the word names; the inner log
  ran past the line it names only where the quit line stands after it (row `QD`), and
  the sentence says so only there (rows `QG`, `QJ` for a quit line before it).
- **A log written by the code before** (no name's line) lands as it landed before: where
  the shifted name is another place here that passes the line's proof, the line is
  carried out there (the heading `What a log written before does with the new code`). The
  log holds nothing the replay could tell the two places by.
- **A path that holds a newline** is not read by the line a file ended at
  (`replay_ended_line` reads the error's record line by line): the door writes `unknown`.
- **An inner log that ends before its last line with no error** (a `return` at the top of
  a file written by hand) is not a stop: the log that gave it goes on. A session's log
  holds no such line.
- **The name is written by the log's writer, not by each door.** It names the one tab or
  window made since the live line before, after the first live line that follows the
  making. Where a step that writes no line made it (a script's call, a hook, the doors of
  the table that write none), the next live line is followed by its name. Given again,
  that line makes no tab or window, the name is not followed and the replay stops at the
  first line that names it, with the sentence (rows `S1`, `S2`; before this issue it
  stopped there too). A live line that brings a WAVEFORMS WINDOW when it is given
  again is one that makes none in the session's count (ASE-L's Session > `Load State`,
  `ase::ui::load_state_replay ...`, where the state says a Waveforms window is open): the
  Waveforms window is not counted, the name that follows such a line is not followed and
  the first line that names it stops the replay, with the sentence that the line before
  brought a Waveforms window and made no schematic tab or window (rows `HV1`, `HV3`,
  `HV4`). A
  live line that makes a SCHEMATIC tab or window when given again, where it made none in
  the session, would take that name: none was found. The one tried, a door that opens a
  sheet which a tab already shows (`xschem load_new_window <file>` typed), makes no tab
  and writes `# declined:`, a comment, which no name follows.
- **One line that makes two or more tabs or windows** gets no name for any of them (row
  `L3`); their lines go as issue 2358 has them (a stop at a shifted name).
- **A session in which no Waveforms window took a place writes no name.** A tab or window
  made by a script there still shifts the names in a fresh xschem; not cured.
- **A making line that spans two physical lines of the log** (a file name that holds a
  newline) is not the line right before its `made` line by the file's line number: no
  entry, and a stop at the first line that names it. Not driven.
- **`detach` ends the entry**: a later line that names the detached tab stops the replay
  (row `G6`), though the tab is still open.
- **The lines that go by the order** (`xschem exit`, `destroy_all`, `switch previous`,
  `next_tab`, `prev_tab`) are not carried by an entry: as issue 2358 has them.
- **A close answered Cancel at its box** stops the replay with the older reasons: `closed no
  tab or window (the tab of that name is not in front)` where the tab or window is not in
  front (rows `U1`, `QB`), `closed no tab or window (the close was not carried out)` for a
  window that is in front.
- **The doors not driven** are in the table above, each by name.
- **Without a display** there are no windows: row `X1` drives a tab made, named and
  followed there, rows `XN`, `XS` and `XT` logs that give another log again; every other
  row needs a display and real keys.

## Open (the user's to decide)

1. **The name's line is a line of the log like any other**: it is echoed in the Command
   window after the door's line. The other way: written to the log's file alone.
2. **`detach` ends the name.** A later line that names the detached tab stops the replay.
   The other way: the name is followed to the window the tab became.
3. **A tab or window made by a step that writes no line** gets its name after the next
   live line (Limits). The other way: a name only after the line of a door known to make a
   tab or window, door by door.
4. **An inner log's line that names a name the outer log holds stops both logs** (the
   first Limit), where the session went on. The other way: carry the inner log's line to
   the outer session's tab or window of that name, as the session did. It was not built,
   because the log cannot tell that road from an inner log that names a tab of its own.

## Tests

`tests/headless/test_a_replay_goes_on_at_a_window_whose_name_is_shifted_2363.tcl`,
registered in both lists of `tests/run_regression.tcl`. Rows `X1`, `XN`, `XS` and `XT` run on every arm; the
other rows need a display and real keys. Rows `W` hold the road with a second window (the
session, the replay, a log of before, a replay in an xschem that already has a second
window, a replay where a Waveforms window is open), `T` the tab, `F` the Waveforms window
closed first, `D` two windows, `B` a window before and one after, `U` the close over
unsaved work, `K` a session without a Waveforms window, `L` the doors and one line that
makes two, `S` a tab made by a script, `G` the stops (logs written by hand), `XN` and `N`
a log that gives another log again (`XN`, `XS`, `XT`, `XA` to `XD` and `XW` with no
display; `NA` to `NP` logs written by hand, `NE1`, `NE2`, `NK1` and `NK2` real sessions and their logs given again;
`XS`, `XT`, `NB`, `NC`, `NF`, `NH`, `NI`, `NJ` and `NK2` hold that a log which stops ends the
log that gave it: `XT` by a `replay_action_log_dialog` line, `NH` where no log names a tab it made, `NI` a line that raises an error of
its own, `NJ` three logs deep; `XA` to `XD`, `XW` and `NM` to `NP` hold the door's line with the
line its session's replay stopped at: the same line, another line, a log that runs to
its end, three logs deep, and what the door keeps for its line), `Z` and `Y`
that the suite leaves no second xschem, the test home and the pointer as it found them.
Rows of issue 2358's suite were turned, each with its reason in its name: `N1` (the log
gains the name's line), `N2`, `N7`, `N8`, `N9` (the replay goes on where it stopped), `P2`
(the close closes the session's window), `B3` (the close is reached and asks its box);
rows `N2b`, `N8b`, `P2b`, `B3b` hold what a log of before does, rows `R5c`, `R6b` the logs
of `R5a` and `R6` with their names. In issue 2294's suite
(`tests/headless/test_replay_door_writes_its_file_2294.tcl`) row `M3` now asserts the
door's line with its word, row `M4` holds again that the log ends as the session ended,
row `M4b` is the log's older form (no word: it stops at the door's line), and rows `TS1`,
`TS2`, `OS1`, `OS2` are the door and the older command typed alone with a file that
stops, rows `TS3`, `TS4` the door inside a typed line of several commands, each with its
log given again.

Rows added with what a line made being read when the line is back, and with the word of
the door's line compared before the answered quit line: `XE` (no display) an entry holds
the engine's number, so a tab closed by a script's call and one made later at the same
place is not taken for it; `XQ` (no display) the line a log stopped at is read from the
LAST file of the error's record, also where the path holds a double quote; `HV1` to `HV4`
and `NQ` a line that brings a Waveforms window, one that also makes a schematic window,
the line of Session > `Load State`, and a tab made and closed by one line, each followed
by a `made` line; `QA` to `QF` REAL sessions whose inner log is a session's own log with
its quit line: `QA` writes it, `QB` gives it again with the close answered Cancel and
goes on by hand (its door's line holds the word), `QC` gives `QB`'s log again with the
same answer (it ends as the session ended, the wires counted sheet by sheet), `QD` with
the other answer (the inner log runs past the line and ends at its quit line: the door's
line stops, the outer wires are drawn nowhere), `QE` and `QF` the same road where the
door's line has no word (unchanged: the outer log goes on); `QG`, `QH`, `QI` logs
written by hand whose inner log ends at a refused `xschem exit force`, before, at and
after the line the door's line names; `QJ` the same with a quit line that asks and is
answered Cancel by a real key, before that line.

The suite's own second xschems: a box is answered by one real key, and where the same box
(its path, its X window, its text) still stands 1.5 s later the keyboard is asked for it
again and the key is sent again, a bounded number of times (`answer_next`, `answer_again`,
`answer_keys`). The keyboard is asked for the widget of the box that had it (`box_kbd`),
never for the top-level of Tk's own message box: measured, a real Return that arrives at
that top-level answers nothing (Tk carries Return out only in one of the box's buttons),
and asking the keyboard for the top-level takes it away from the button. The same procs
are in issue 2358's suite. The home row leaves out the one file `lane.display` at the
top of the test home, the regression's own record in a whole run on two lanes.
