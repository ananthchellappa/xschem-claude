# 2303 — A placement begun by a key replays with the session's selection: the put-down's line of the session log ends with the word `selected`, and a start that ends in no put-down has one line in the log's file

**STAMP:** `v1 claim=partial tree=ee873322f stamped=2026-12-15 fix=partial open=12`

Item A of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
A look into five things about a press (14 December 2026) measured it; the user answered OK on
the page's card on 14 December. The option taken, word for word:

> Yes, in the next batch, the quiet way: the put-down's own line carries one more word, and
> given again it lets the selection go and selects what it made, as the paste's line already
> does; a keyed placement that is given up writes one line to the log's file only.

The item is built in three parts. **This file says what is built so far: the word at the
put-down, and the one line of a start that lets the selection go and ends in no put-down.**
The roads the look read and did not drive are under "Not built yet".

## What a user did and saw

Click V1, press `t`, type a text, put it down, press Delete: the text is deleted and V1
stays. Tools > `Replay action log...` on that session's log deleted V1 and kept the text.
Press `m` instead of Delete and click 60 to the right: the session moves the text, the
replay moved V1.

The log held two lines for it, `xschem select_at ...` and `xschem text 640 -260 0 0 hello {}
0.4 1`. A placement begun by its key lets the selection go and writes no line for that, and
the put-down's line, given again, made the thing and touched no selection: the replay ended
with V1 selected and the text not, the session with the text selected alone.

Measured on the code before, each case in the user's settings (the Cadence keys) and with
the stock keys and mouse, with V1 clicked first and with nothing selected, the lines given
again in the same xschem and in a fresh one (the rows W of the suite, red there):

| what was put down | begun by | the replay ended with |
|---|---|---|
| a text | the key `t`; `xschem place_text` typed | V1 (or nothing) selected, not the text |
| a symbol | Shift-I; `xschem place_symbol <file>` typed | V1 (or nothing), not the symbol |
| a net label | its key (Alt-Shift-L) | V1 (or nothing), not the label |
| a schematic pin | `xschem add_sch_pin -place` typed | V1 (or nothing), not the pin |
| a symbol pin, on a symbol sheet | `xschem add_symbol_pin -place`, typed or called | the object clicked before (or nothing), not the pin |

A paste was right all along: its line `xschem paste <dx> <dy>` lets the selection go and
selects what it placed.

## What it does now

**The put-down's line ends with one more word, `selected`.** The three lines a put-down
writes are now

    xschem text 640 -260 0 0 hello {} 0.4 1 selected
    xschem instance <symbol> 640 -260 0 0 {name=x2} selected
    xschem add_symbol_pin 640 -260 P9 in 0 1 selected

(a symbol, a net label and a schematic pin are all `xschem instance`). The log holds no line
more than before, and the Command window shows the same lines, each put-down's one word
longer.

**Given again, such a line makes the thing as it always did, then lets go what was selected
and selects what it made**: the text; the instance; the pin and its name. So the replay of
the session above ends with the text selected alone, and the Delete key, `m` with a click,
`u`, `u` and `U` after it end where they end in the session (rows W, in both profiles, in the
same xschem and in a fresh one).

In the user's form (the start line `./sky130A/run.sh` on a copy of the bench
`tb_bandgap.sch`, a copy of the user's settings, 1920x1080): V1 clicked, `t`, `note 2303`
typed into the text form and `OK`, the text put down. The log's two lines, given again in a
fresh xschem through Tools > `Replay action log...`, end with the text selected alone, and
the Delete key takes the text and keeps V1. The build of before, given its own two lines the
same way, ended with V1 selected, and the Delete key took V1.

The word is read wherever the command is given: in a replay, typed in the Command window,
from a script (rows S1, S5, S9; in a fresh xschem through the replay door's runner: rows F1,
F3, F5).

**A start that lets the selection go and ends in no put-down has one line in the log's
file, `xschem unselect_all 1 start`.** A placement begun by its key lets go what is selected
when it starts. Where a put-down follows, its line says so (the word, or a paste's `xschem
paste <dx> <dy>`), and nothing more is written. Where none follows, nothing said it: V1
clicked, `t` and Escape ended with nothing selected in the session and with V1 selected in
the replay, and the Delete key then took V1 there alone. With the word, a second case was
worse than before: a thing put down and then the NEXT start given up (the instance form of
the key `i` takes the next symbol in hand after every put-down, until Escape) ended with the
thing put down selected in the replay alone, and the Delete key took it there.

The line is written where the selection is let go, not where a thing in hand is given up:
Escape, `u`, the Delete key, another tool's key, a form's Close and its window destroyed all
give up by roads of their own, and `t` with its form closed and nothing typed lets the
selection go and never takes a thing in hand. It is written LATE, because a put-down may
still follow: before the next line of the log (a comment's too; with tabs, before the line
a change of tab writes) and when xschem ends; and only while no second separate schematic
window is open ("Tabs and windows" below). It
goes to the log's file alone and is not shown in the Command window (the rule of issue 2278
for a deselect xschem made). Given again it lets the whole selection go; with something in
hand or being drawn it does nothing at all (rows L1, L2). It makes no undo step and does
not mark the sheet changed.

The starts that are followed (each lets a selection go, with the session log on):

| the start | by |
|---|---|
| a text | the key `t`; the toolbar's `Insert Text` button |
| a symbol | Shift-I; the instance form of the key `i`, at every symbol it takes in hand |
| a net label | its key (Alt-Shift-L); the form `Add Wire Label` of the plain key `l`, at every label it takes in hand |
| a schematic pin, a symbol pin | the Add Pin form, at every pin it takes in hand |
| a paste | Ctrl-v |

The same start asked in the Command window or picked in a menu has a line of its own
(`xschem place_symbol <file>`, `xschem paste`, ...), which given again lets the selection go
itself: it gets no second line (rows W of the typed starts; rows G-typed-symbol-sel-esc
and G-menu-paste-sel-esc, each given up by Escape). One case apart, measured: Tools >
`Insert text` with the pointer moved over the sheet while its form `Enter text` waits. The
file then holds `xschem unselect_all 1 start` and, after it, the entry's own `xschem
place_text`; given again the two end as the session (rows
G-menu-text-sel-moved-formcancel). With the pointer at rest while the form waits the file
holds the entry's line alone (rows G-menu-text-sel-formcancel). The Limit "A door that
begins and never asks" says why.

Measured, each road by keys and presses in the user's settings, with `persistent_command` on
and off, the session's lines given again in a fresh xschem without and with a display, and
the Delete key pressed after it in both: the end and what the Delete key takes are the
session's on every road (rows G): the instance form and the Add Pin form (on a schematic and
on a symbol sheet) after a put-down, given up by Escape on the sheet, the form's Close, the
form's window destroyed, `u`, the Delete key, `w`, `w` and a wire drawn, a field changed;
both forms with a thing in hand and V1 clicked before; `t`, Shift-I, the net label key and
Ctrl-v given up with V1 clicked before; `t` with its form closed and nothing typed, with V1
clicked before and after a text or a symbol was put down; and eighteen next gestures after
a text, a symbol and a net label put down by their keys. The two doors that were found
unfollowed after that: the form `Add Wire Label` of the plain key `l` (a name typed, the
label in hand, Escape on the sheet; the same after a click on an empty place, which does not
put the label down) and the toolbar's `Insert Text` button (the form closed with nothing
typed; a text typed and Escape on the sheet). In the user's form, with real keys and a real
click at 1920x1080, the log of each given again through Tools > `Replay action log...` ends
with nothing selected and the Delete key on V1 takes nothing, as the session (before: V1
selected, and the Delete key took V1). A label put down on a wire through the form and a
text put down from the button write no line of a start: the put-down's line says it. The
form closed with no name typed lets nothing go and writes none.

**Tabs and windows.** A put-down in a second tab or in a second window leaves the other's
selection alone (rows X1, X3). A start given up in one tab has its line before the line
that makes or brings up the next tab (row X2): that line is written when the new tab is in
front, and the log given again is still in the tab that was left when it reads it. With a
second SEPARATE schematic window open (a tab taken out by `Detach to window`, a window of
the window interface, a window a script made) NO line of a start is written, before a line
of the log and when xschem ends alike: the pointer's crossing between two windows writes no
line, so the log cannot say in which of the two a replay reads the line, and read in the
other window it let that window's selection go. The log is then, for that start, what it
was before this issue (rows X5 to X10 and X14). Once the second window is closed, a start
given up after that has its line again (rows X11, X12). A Waveforms window is no schematic
window: beside one sheet it turns nothing off, and a line written from it brings the
sheet's line of a start out, right before it (rows X12, X13). The Limit "Two separate
windows" says what a replay of a session with two windows keeps.

**What stays as it was:**

- The same commands without the word make the thing and leave the selection alone (rows S2,
  S6, S10), so a log written before the word replays as it did: `xschem select_at 0 0`
  followed by the old line ends with V1 selected and the thing made, as it always did (rows
  F2, F4, F6).
- `xschem instance ... <prop> <n>` with a number in the word's place (the form for placing
  many instances) is read as before (row S3).
- A word after `xschem text ...` that is not `selected` is not read, as before (row S6).
- A symbol that is refused (on a symbol sheet) is refused with the word too, and nothing is
  let go (row S11).
- **With something in hand or being drawn** (a copy on the pointer, a paste, a text, a
  symbol or a net label being placed, a wire or a shape begun, a tool that waits for its
  first click), the line with the word makes its thing and leaves the selection as it is:
  what is in hand stays in hand and Escape still gives it up (rows S7, S8). Letting the
  selection go there would leave the thing in hand on the sheet with no put-down (seen with
  the test taken out: a copy in hand stayed for good). A MOVE under way is another matter:
  see the Limits.

## Limits

- **The line of a start is written late.** The log's file does not hold it until the next
  line of the log is written or xschem ends in an orderly way (File > Quit, Tcl's `exit`). A
  session that is killed right after such a start, or a log copied while the session still
  runs, lacks that one line, and replays as before this issue: with the selection still
  there.
- **Between a start by a key and its put-down** the replay still holds the selection of
  before; nothing between the two is a line of the log, so nothing reads it.
- **Tools > `Replay action log...` picked in an xschem where a tool still waits for its next
  click** (the wire tool, which `persistent_command` leaves armed after every wire; `w`
  pressed and no wire begun): the put-down's line makes its thing and selects nothing, and
  the line of a start lets nothing go, as with anything else in hand. The replay then ends
  with the selection it had before those lines, as before this issue. Press Escape before
  the replay and it ends as the session. (Whether the replay door should give an armed tool
  up itself is the third part's to measure.)
- **A log that holds the line of the instance form (`xschem create_instance`, the key `i`)**
  ends, given again in a fresh xschem with a display, with the form `Create Instance` open,
  its fields empty and the keyboard in it; the sheet and the selection are the session's.
  Given again in the xschem that wrote it, the form opens on the cell it remembers and takes
  that symbol in hand: the replay ends with a symbol on the pointer and one symbol more than
  the session, and the lines after it select and let go nothing. Older, the same before this
  issue; it is the line of a form, not of a put-down, and is not cured here. The line of the
  form Add Wire Label (`xschem add_wire_label`, the plain key `l`) is of the same kind: given
  again in a fresh xschem with a display it leaves that form open with the keyboard in its
  name field where the session had closed it; the sheet and the selection are the session's
  (driven with real keys; no row).
- **A line that makes an undo step, read while a MOVE is under way** (a line typed in the
  Command window or run by a script in the middle of a move: `xschem instance ...`, `xschem
  text ...`, `xschem wire ...`, with the word or without): the thing is made and the move
  stays in hand; Escape then takes that step back instead of the move's: the thing made is
  gone and the device stays where it hung. One `u` after it puts the device back. Older, the
  same before this issue, and the same for any command that makes a step there.
- **A line with the word typed by hand with something selected, then `u`**: the thing made is
  gone and what was selected before is not selected again (before the word the typed line
  left the selection alone, through `u` too). It follows from "lets the selection go".
- **An xschem of before this issue, given a log of this one.** `xschem text ... selected`
  and `xschem add_symbol_pin ... selected` do what they did (the word is not read: the thing
  is made, the selection stays). `xschem instance ... selected` is read as that xschem's
  form for many instances with the number 0: the symbol is placed and one undo step is made,
  the selection stays, and the command itself does not paint the symbol. Tools > `Replay
  action log...` redraws the sheet when it ends, so after a replay there the symbol is on
  screen; typed by hand it shows at the next redraw. `xschem unselect_all 1 start` is read
  as `xschem unselect_all 1`: the selection is let go, and it is let go with something in
  hand too (a copy in hand then stays on the sheet: row L3 shows what that plain command
  does). (Measured on the build of before this issue.)
- **A start that has a line of its own is told by the door that writes it** (driven: a line
  typed in the Command window, Edit > `Paste` picked in the menu; such a door asks xschem
  whether the command logged itself and then writes its line). A start begun by a script's
  own call, a binding of the user's or a proc with no such door has no line of its own and
  gets the file's line. So does a start whose command writes its line FIRST and lets the
  selection go afterwards: `xschem create_instance` asked on a cell (driven: typed with the
  cell; the key `i` and Edit > `Create Instance` come to the same command where the form
  remembers a cell) writes the form's line and then takes the symbol in hand; that line given again in a fresh xschem opens the form
  empty and lets nothing go, so the start is followed as a key's (row L11, row
  G-typed-iform-cell-sel-formesc). Where the door writes the command's line from the
  engine itself (a key that the key table binds to a command with a line of its own, such
  as a binding of the user's to `xschem place_symbol <file>`: read, not driven), the file
  can hold that line beside the door's own, one more than it needs; given again it lets go
  what the next line lets go anyway. The context menu's `Insert text`, `Insert symbol` and
  `Paste clipboard` write no line of their own at the pick (read: `ctxmenu_log_cmd`); with
  something selected the context menu does not offer them (at V1 and at an empty place it
  holds the selection's entries), so no live selection is let go through it.
- **Two separate windows.** The pointer's crossing from one separate schematic window to
  another writes no line (older, and not this issue's), so a replay reads every line after
  a crossing in the window it stood in before. The line of a start names no window. Written
  with two windows open it was read in the wrong one, whichever rule chose where to write
  it: V1 clicked in the first window, a text clicked in the second, `t` cancelled in the
  first, the Delete key in the second deleted the text in the session and nothing in the
  replay; and the same one line further on, with a line of the first window that selects
  nothing (the key `y`, a typed setting) before the start and after it. So while a second
  separate schematic window is open no line of a start is written at all, before a line and
  at xschem's end, and the mark is taken off: a start given up in a session that merely HAS
  a second window open is not cured, and its replay keeps the selection that start let go,
  as before this issue. A window that is closed while it is marked has no line either (it
  is still open when its own `xschem new_schematic destroy` line is written); its selection
  goes with it. A window counts from its making to its closing: a tab taken out by `Detach
  to window`, a window of the window interface (`tabbed_interface` off), a window a script
  made. A Waveforms window does not count. It is told by the mark `wviewer::open` puts on
  its context once its window is up; from the window's making until then it counts as a
  schematic window, so a start whose mark is asked by a line written in that instant (a
  line a timer writes inside a viewer's opening) has no line (read; not driven on this
  rule). Driven with a tab taken out by `Detach to window` and with the window interface,
  the crossing given as the window's Enter event; and with a real pointer and real keys in
  the user's settings at 1920x1080, both ways (V1 clicked, a text put down in the second
  window, the snap chord, `t` cancelled and the snap chord again in the first, the Delete
  key in the second): the file holds no line of a start, and given again through Tools >
  `Replay action log...` the second window's text is deleted as in the session.
- **The line of a start typed by hand while a move is in hand** does nothing in the session
  (the move stays in hand) and is written to the file as typed. Given again, where nothing
  is in hand, it lets the selection go, and the move's own line after it moves nothing.
  Typed in the middle of a move: left, as the Limit on a line read while a move is under way.
- **A door that begins and never asks.** A start is taken for a start inside a door's
  command from that door's `xschem log_action -reset` until its question, a line of the log
  or the next key, button or pointer event of the drawing area. A door's command that
  itself waits while the pointer moves over the sheet (a form that is open, with no grab,
  while the command runs) is then followed as a key's start, whether it let the selection
  go before the pointer moved or after: the file holds the line of a start beside the
  door's own, one more than it needs. Measured with Tools > `Insert text`, V1 selected: the
  entry lets V1 go, its form `Enter text` waits, the pointer moves over a place of the sheet
  that no form covers, the form is closed: the file holds `xschem unselect_all 1 start` and
  then `xschem place_text` (with the pointer at rest, or moved over the form alone:
  `xschem place_text` alone). Harmless when the log is given again: the door's own line
  lets go what the start's line let go (rows G-menu-text-sel-moved-formcancel).
- **A start made by a toolbar button while a menu entry's form waits** (a start that is no
  event of the drawing area, made while another door's command still runs): read, not
  driven (the forms that wait with no grab are one window, so a second cannot be opened
  beside the first). That start would be taken for the waiting entry's own, and the entry's
  line, written when its form ends, would take the mark off with no line of a start: a
  replay would keep that selection.
- **A report line (`#=`, `#!`) does not bring the line out**, as it does not bring out a
  click's held line: both wait for the next line that is a command or a comment of the log.
- **Not followed**: `xschem add_graph` and `xschem add_image`. Each has one door, its menu
  entry (Simulation > Graph > `Add waveform graph`, Tools > `Insert JPG/PNG/SVG image`),
  and that door writes the command's line, which given again lets the selection go itself
  (driven with V1 clicked first: the graph given up by Escape; the image's file chooser
  cancelled). Called with no door that logs them (a script's own call) they let the
  selection go with no line, as before. No key and no toolbar button gives either.
  `xschem place_text` and `xschem add_wire_label -place` ARE followed now: the mark is made
  in the command, and a door that writes the command's line (typed, Tools > `Insert text`)
  takes it off, unless the pointer moved over the sheet while the door's form waited: then
  the file holds both lines (the Limit "A door that begins and never asks"). The screen grab comes through a function that is followed and was not
  driven.
- **A symbol that is put down together with something else** (a scope with its graph) has
  the comment line `# place symbol (instance not cleanly recordable)` as before, and no
  word; a start that let a selection go before it then has its line in the file before
  that comment.
- **A sheet that is read-only** refuses the three put-down commands as before, with the word
  or without, with `xschem <command>: schematic is read-only (use Edit > Make Editable to
  enable editing)`; the sheet and the selection are as they were. The key `t` there puts up
  the box `Read-only view` and lets nothing go; no line is written.

## Not built yet (the third part of this issue)

**The roads the look read and did not drive**: the context menu's entries, the Insert key
and `xschem add_symbol_pin -place` through its form have no rows of their own; a
tool that is armed in the xschem a log is given again in (the Limit above); and the look's
session of fifty gestures given again in a fresh xschem, with the count of its lines.

## Open (the user's to decide)

Built on the driver's recommendation where the card does not spell it out, under the user's
standing delegation, open for the user on the decisions page:

1. **The word is `selected`**, the last word of the line. Built. The other option: another
   spelling. In an older xschem the word of `xschem instance` is read as a number, so it must
   not begin with a digit other than 0.
2. **With something in hand the line with the word leaves the selection alone** (the thing
   is still made). Built. The other option: give up what is in hand first, as a paste's
   command does; that is a second behaviour for a typed line, and no replay needs it.
3. **The line of a start is `xschem unselect_all 1 start`**: the command that lets the
   selection go, with one word more. Built. The other option: a command of its own. An older
   xschem reads this one as `xschem unselect_all 1`, which is what the session did.
4. **The line of a start is written late and to the file alone** (before the next line of
   the log, or when xschem ends; with a second separate schematic window open not at all:
   point 9). Built. The other option the card named and did not take:
   a line at every start, shown or not, whether a put-down follows or not.
5. **A log that holds `xschem create_instance` ends with the form `Create Instance` open**
   (the Limit above; older). Left. The other option: the line of a form opens no form when
   it is given again, as the Descend form's line; it is the same kind of line and is sized
   with that one.
6. **A line read while a move is under way, then Escape** (the Limit above; older). Left:
   nobody types a line in the middle of a move, and one `u` puts the device back.

7. **With tabs, every tab's mark is asked before every line of the log**, so the line of a
   start given up in the tab that is left stands before the line a change of tab writes
   (row X2). Built. The other option: only the tab in front is asked (a start given up in
   one tab, then the `+` of the tab bar, then leaves that tab's selection standing in the
   replay). To undo: take the loop over the other contexts out of `start_let_go_due()` and
   `start_let_go_at_end()` (`src/save.c`); row X2 turns.
8. **A paste's put-down writes no line more**: its own line `xschem paste <dx> <dy>` lets the
   selection go and selects the copy when it is given again. Built. The other option: one
   line more in the file at every keyed paste that had a selection before it. To undo: take
   the calls of `start_let_go_put_down()` at the paste's put-down out of `src/callback.c`;
   the rows G of a paste then count one line more.
9. **With a second separate schematic window open no line of a start is written** (a tab
   taken out by `Detach to window`, a window of the window interface, a window a script
   made), before a line and at xschem's end alike; once that window is closed a start given
   up after it has its line again. Built (rows X5 to X11, X14), as the smallest rule that
   fails safe: two rules that told the two windows apart by which of them wrote a line each
   let a replay keep a text the session had deleted. With it the log of a session with two
   windows is, for a start, what it was before this issue, and a start given up there is
   not cured. The other option: the rule follows where a replay stands. xschem keeps the
   window a replay of the log so far would be in (moved by the lines `xschem new_schematic
   create`, `detach`, `switch`, `destroy` and by a close) and writes the line only for a
   mark of that window. It cures a start given up in the window the replay stands in; its
   cost is a second state that must follow every line that moves a replay, and rows X7, X9,
   X10 and X14 turn again. To undo, or to take the other option: `start_let_go_own()` in
   `src/save.c` is the one place that decides.
10. **A Waveforms window does not count as a separate schematic window**: beside one sheet
   the line of a start is written as with the sheet alone, and a line written from the
   Waveforms window brings the sheet's line out before it. Built (rows X12, X13). It is
   told by the context's mark `wave_viewer`, which `wviewer::open` sets (`xschem set
   wave_viewer 1`) once the window is up; a mark asked in the instant between has no line
   (the Limit "Two separate windows"). The other option: as any separate window, no line
   while a Waveforms window is open (a session of one sheet and its Waveforms window then
   loses the cure). To undo: take the `wave_viewer` test out of `start_let_go_own()`
   (`src/save.c`); rows X12 and X13 turn.
11. **`xschem add_graph` and `xschem add_image` are left unmarked** (their one door, the menu
   entry, writes the command's line). Left. The other option: mark them as the text's and
   the label's commands, for a script's own call. To build it: one call of
   `start_let_go_note()` before the `unselect_all(1)` of each arm in `src/scheduler.c`, as
   the `place_text` arm has it, and a row each.
12. **A door's command is over at the next key, button or pointer event of the drawing
   area**, where before only its question or its line ended it (a door that began and never
   asked left the next key's start looking like a start of its own, and a later question
   could take that start's line off: row L12). Built. It errs to one line more in the file
   (the Limit "A door that begins and never asks"). To undo: take the `else` branch out of
   `start_let_go_scope()` (`src/save.c`); row L12 turns.

Not touched: issue 1620's open points 1, 3 and 4. No menu entry and no chord is added, and
the line of a start is no line of a deselect the user made: it goes to the file alone, as
issue 2278 built it for xschem's own deselects.

## Suite

`tests/headless/test_put_down_selects_2303.tcl`, registered in both lists of
`tests/run_regression.tcl`. Rows S (the three commands by hand, every arm), F (lines written
by hand, given to a fresh xschem by the replay door's runner, every arm), W (the session's
own lines and their replay), L (the line of a start: by hand and in a fresh xschem on every
arm; where and when it is written, with the session log), G (the roads of a start that
lets the selection go with no put-down after it), X (a second tab, a second window, two
separate windows and the end of xschem with two, a Waveforms window beside the sheet, `u`
right after a replayed put-down). Rows
W, G, X and L6 to L12 need the session log:
`tests/headless/run_suites.sh --logdir`, and the display lane of the full regression. Row L
of `tests/headless/test_text_after_stretch_key_twice_2262.tcl` quotes the text's line and
was turned with it.
