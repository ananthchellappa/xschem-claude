# 2303 — A placement begun by a key replays with the session's selection: the put-down's line of the session log ends with the word `selected`, and a start that ends in no put-down has one line in the log's file

**STAMP:** `v1 claim=fixed tree=ee873322f stamped=2026-12-15 fix=taken open=18`

Item A of the fourth batch of the twelfth round of the batch `doc/claude/left_1915_batch/`.
A look into five things about a press (14 December 2026) measured it; the user answered OK on
the page's card on 14 December. The option taken, word for word:

> Yes, in the next batch, the quiet way: the put-down's own line carries one more word, and
> given again it lets the selection go and selects what it made, as the paste's line already
> does; a keyed placement that is given up writes one line to the log's file only.

The item was built in three parts, and this file says what stands after the third: the word
at the put-down; the one line of a start that lets the selection go and ends in no put-down;
and the roads the look had read and not driven, each measured first (the section "The roads
that were read and not driven"), with what was built there: Tools > `Replay action
log...` gives up a tool that only waits for a click before the log's first line, and does
not start while the window holds a thing on the pointer or a shape is begun.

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
- **A log given again while something is in hand or a shape is begun** (a move or a copy
  under way, a paste, a symbol, a text or a pin on the pointer, a rectangle, a polygon or an
  arc begun, a selection rectangle, a zoom box, a pan). Where a PERSON gives the log through the door
  (Tools > `Replay action log...`, the door typed in the Command window, the palette's entry,
  Tools > `Execute TCL command`) the door does not start: nothing is touched, the question
  over unsaved work is not asked, and the Command window is told `# replay: {<file>} was not
  replayed: the schematic window it would run in has something on the pointer or a shape
  begun; put it down or press Escape, then replay again.` (rows R-held-*). After the sentence
  the Command window comes in front of the schematic window, as it does when a replay stops
  at a line (issue 2252): the keyboard stays where it is and the thing still hangs (row
  R-held-front; open point 17). A Command window that was closed or minimized is opened
  again by the refusal, the tree's way at a stop (measured by a probe and with a real
  pointer, not a row). In a session with no Command window (`--nolog`) nothing is said
  anywhere at a refusal, as at the door's other refusals: the status line is not written,
  the thing still hangs, and a click and `u` work as ever (measured with a real pointer).
  With the deselect mode (the key `d`) beside the thing in hand, one press of the Escape
  key ends the mode alone and the thing still hangs: the door refuses again until the thing
  is put down or a second press of Escape ends it (measured by a probe; the door's refusal
  there: row R-held-move-beside-deselect-mode). NOT refused, and as before this issue: the same log
  given by a script's call of the runner (`replay_action_log_run <file>` in a script's own
  code), by the older command `replay_action_log <file>` typed by hand, by `source <file>`,
  or where a door's line is read inside a replay. Measured there, with a log whose first
  line is a click's line (`xschem select_at`) and something selected: a move under way is
  frozen where it hangs with NO undo step (`u` does not bring the device back), a copy on the
  pointer is lost, a paste stays on the place it was copied from, exactly on its source, and
  a symbol or a text is left on the sheet where it hung. A click's line read while something
  is selected takes every bit of the window down (`unselect_all()`, `src/select.c`), with no
  end and no abort of what was under way; that function is not changed here. With a log of
  put-downs alone the thing stays in hand, the put-downs' lines make their things and select
  nothing, and the line of a start lets nothing go. The cure there is Escape or a put-down
  before the log is given.
- **A tool that only waits is given up where the file's lines begin to run, also when no
  line of it then runs** (an empty file, comments alone, a first line that fails). Nothing is
  lost: the tool is armed again by its key.
- **At a script's call of the runner, at the older command `replay_action_log <file>` typed
  by hand and at `source <file>` no tool is given up, and nothing tells the person so**: with
  a tool armed the put-downs' lines select nothing, the replay ends with the selection of
  before them, and the Delete key takes what was selected before (the first: row
  R-left-wire-rest-script; the other two measured by a probe, with V1 selected: the Delete
  key takes V1, no word).
  A symbol, a text, a pin or a paste IN HAND there is given up, in every
  window and tab, before the log's first line since issue 2448, except at `source <file>`.
- **A log written by a session of an earlier build of this issue, whose door ran with a tool
  armed** (the door then gave nothing up, or gave up a wire tool alone), now replays with its
  put-downs selected where that session ended with the selection of before them: the door's
  line read inside a replay gives the tool up, as the door of this build does.
- **Which window.** The tool given up, the window asked whether it holds something, and the
  window the log's lines act in are the same one: the CURRENT window, the one whose drawing
  area the pointer was in last, whichever window's menu is picked. With two tabs it is the
  tab in front: a tool armed in the other tab stays armed there (row R-tab-not-in-front).
  With two separate windows: measured by a probe (not a row).
- **A person's door picked while a replay waits at a form** is treated as a line of that
  replay: the door tells "a replay is under way" from "a person gave it" by the replay being
  under way, so nothing is refused there and the tool is given up as for a door's line (read
  in `replay_action_log_run`; not driven: no road of a person to it was found).
- **While a part of the screen is being grabbed for a picture** the pointer is held for the
  whole screen until the grab ends, and the Escape key does not end it: a person cannot
  reach a door there, and nothing is built for it.
- **A descend that waits, whose start a click has taken down.** A person reaches it: Edit >
  `Push schematic` with nothing selected, then the key `9` of the Cadence key set (the click
  mode that highlights nets), then a click on the empty sheet. The mode takes the click, the
  click's release takes the menu's start down, and the descend still waits beside the mode.
  The Escape key ends both there and stores nothing, and the door gives both up the same way
  (rows R-wait-descend-burned-*). The same descend with the click mode gone and nothing else
  up was reached by no road that was driven (a click on the empty sheet, a drag, a pan, the
  key `w`, the menu's wire, the two click modes of the net highlight); the door has nothing
  to give up there by its test and refuses nothing (read, not driven).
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
  (driven with real keys; no row). **Cured by issue 2374 for the key:** the plain key `l`
  writes no opening line (the menu's entry writes none since issue 2373); the rows of this
  suite that count the session's lines after the key `l` count one line fewer.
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
  event of the drawing area, made while another door's command still runs). It can be
  driven: the chooser of File > `Merge` is a window of its own and the text form opens
  beside it, and with the form of Tools > `Search` up the toolbar's `Insert Text` button
  still lets the selection go (the form alone does not open). With NO tick of a menu's
  checkbox meanwhile and a pointer that does not cross the sheet between the entry and the
  button (generated events, or a way over the menu bar and the toolbar alone) the start has
  no line: the session ends with nothing selected and the replay keeps the selection, as
  before this batch. With a real pointer whose way from the entry to the button crosses the
  sheet the file holds the start's line and the replay ends as the session. With a tick made
  meanwhile the merged code writes the start's line (the menu wrapper of issue 2327, which
  is not in this item's copy).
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

## The roads that were read and not driven (the third part)

The look had read these roads in the code and not driven them. Each was driven on the build
of before this issue first, with V1 (on the symbol sheet: pin A) clicked before, the
session's lines given again in a fresh xschem and the Delete key pressed in both. They were
driven by the suite's rows (generated presses and keys in the user's settings, with
`persistent_command` on and off; the right button's menu answered by a stand-in that gives
the entry picked, the text form and the file dialog answered by stand-ins), not with a real
pointer. The real menu of the right button offers `Insert text`, `Insert symbol` and `Paste
clipboard` only when NOTHING is selected (`context_menu`): a person reaches these three
entries with nothing selected only. The rows of the menu's three entries below give the
entry's number with V1 selected, which that menu does not offer: they pin the code beneath
the menu. The road a person walks (nothing selected, `Insert text` put down, `Paste
clipboard` put down) is two rows more, G-ctx-text-nosel-put and G-ctx-paste-nosel-put: the
session and the replay in a fresh xschem agree at the end and after the Delete key.

| road | before this issue, the replay in a fresh xschem | now |
|---|---|---|
| the number of the right button's `Insert text` given with V1 selected: the form closed with nothing typed; a text typed, Escape | ends with V1 selected where the session has nothing selected; the Delete key takes V1 | as the session; the file has the one line `xschem unselect_all 1 start` |
| the same, the text put down | V1 selected, not the text; the Delete key takes V1 | the text alone selected; the Delete key takes the text. No line of a start: the put-down's line says it |
| the number of the right button's `Insert symbol` given with V1 selected: Escape | V1 selected; the Delete key takes V1 | as the session |
| the same, the symbol put down | V1 selected, not the symbol | the symbol alone selected |
| the number of the right button's `Paste clipboard` given with V1 selected (RD copied before): Escape | V1 selected; the Delete key takes V1 | as the session |
| the same, the copy put down | as the session (the paste's own line) | the same, and no line more |
| the Insert key: Escape | V1 selected; the Delete key takes V1 | as the session |
| the Insert key: the symbol put down | V1 selected, not the symbol | the symbol alone selected |
| the Insert key: the file dialog cancelled | as the session (nothing is let go, V1 stays selected) | the same, and no line |
| `xschem add_symbol_pin -place` given bare on a symbol sheet (pin A clicked before), Escape | pin A selected where the session has nothing selected | as the session |
| `xschem add_wire_label -place` given bare with a name set, Escape | V1 selected; the Delete key takes V1 | as the session |

(The two `-place` commands through their forms, the Add Pin form and the form Add Wire
Label, are the roads of the section above.)

Nothing had to be built for them: each of these starts comes through a function or a
command the second part already follows (`placed_alone()`, `place_symbol()`, `merge_file()`,
the two `-place` commands), and the right button's menu writes no line at the pick, so its
three entries are starts as a key's. They are rows now (G-ctx-*, G-insert-*,
G-sympin-cmd-sel-esc, G-label-cmd-sel-esc, each with `persistent_command` on and off).

**Tools > `Replay action log...` with a tool armed** was the one road with a fault left.
With `persistent_command` (the user's setting) the wire tool stays armed after every wire.
A log given again in that state by the menu's entry replayed as before this issue: a
put-down's line never touches what a window has in hand or is drawing, the armed tool read
as that, and the line selected nothing. Measured before the cure, with a log of three lines
(a click on V1, a text and a symbol put down): after `w` and a wire drawn, after `w` alone,
with a wire begun, after Tools > `Insert wire` and a wire, with a line begun (Shift-L), with
`m` pressed and nothing selected, and with the door typed in the Command window
(`replay_action_log_run <file>`) after a wire, the replay ended with V1 selected, and the
Delete key took V1 and kept the symbol (rows R, red there).

**Now the door gives up a tool that only waits, before the log's first line**, as the
Escape key gives it up there, and keeps what is selected: a wire or a line that waits for
its next click, and EVERY command that only waits for its first click, whichever door armed
it (a wire, a line, a move, a copy; the key `r`, Shift-P, Shift-C, Ctrl-Shift-C and the
toolbar's rectangle, polygon, arc and circle; View > `Zoom box`; the two wire cuts of Tools;
Shift-D; Shift-R and Shift-F with nothing selected; Edit > `Push schematic` with nothing
selected), and the click modes, which hold no object either: the net highlight pick, the
unhighlight pick, and the mode that deselects one at a time. In each of them the Escape key stores nothing, deletes nothing and leaves the
selection (rows R-wait-*-alone read the same after the door and after the key; the status
line holds no prompt after the door that the key takes away). With a click mode beside
another of these (the key `d`, the deselect mode, with the wire tool resting, a wire begun
or a line begun; the highlight mode with the deselect mode) one press of the Escape key
ends the mode alone and the tool still waits; the door gives up until none of them waits,
so the replay ends with what the log put down selected there too, and the session's own
log given again in a fresh xschem ends the same (rows R-beside-*; before this the door
ended the mode alone, V1 stayed selected and the Delete key took V1). It does so when a person
gives the log (the menu's entry, the door typed in the Command window), after the door's
own question about unsaved work was answered Yes, and also where that question is not due
(`w` alone leaves nothing unsaved). The replays above now end with the symbol alone
selected, and the Delete key takes the symbol and keeps V1 and the text (rows R-wire-*,
R-w-alone, R-line-begun, R-m-waiting, R-wait-*). The question answered No gives nothing
again and gives nothing up: the wire tool is still armed (row R-no). No line is written for
it and no simulation is stopped: the log of a session that drew a wire and then gave a log
again holds the wire's line and the door's own line, and given again in a fresh xschem it
ends as that session did (row R-relog).

**The door's own line read while a log is being given again gives the tool up too**, where
its file runs (the line passed the check of its record, or its chooser was answered by a
person): that line is the record of a person's door, which gave the tool up. It matters
where the start is itself a line of the log: V1 clicked, `xschem wire` typed in the Command
window, the door. The session ends with the symbol selected and nothing armed; before this,
its own log given again in a fresh xschem ended with V1 selected and the wire command armed,
and the Delete key took V1 there (rows R-relog-typed-wire, R-relog-typed-wire-begun,
R-inside-record, R-inside-chooser). Nothing is refused inside a replay, a line without the
record of its log still stops the replay there, and no line is written for the give-up.

**With a thing on the pointer or a shape begun a person's door does not start** (the Limit
"A log given again while something is in hand or a shape is begun"): everything is as it
was, the next click puts the thing down as ever, and `u` takes that put-down back whole
(rows R-held-*). With a real pointer in the user's form (1366x768 and 1920x1080): V1 clicked,
`m`, the pointer moved; Tools and its entry clicked on the real menu bar (the menu opens
while V1 hangs, and V1 stays where it hung); the log's name typed in the real chooser: V1
still hangs at the same place, no box comes, and the Command window, which lay under the
schematic window, is in front of it with the sentence in red; the keyboard is still in the
drawing area. The pointer back on the sheet and a click put V1 down, and `u` brings it back
to its first place; the Escape key there instead ends the move with V1 at its first place
(at 1366x768 with the window in front; the two sizes before that, with the sentence still
under the schematic window). After a refusal by the menu's entry the Command window is
above the schematic window, the keyboard where it was and the thing still in hand (row
R-held-front, red with the one line taken out).

**The session of fifty gestures** the look counted (the user's settings: clicks, fourteen
placements begun by their keys of which one is given up, wires, drags, a copy, a paste, a
rectangle, deletes, `u`, a zoom) is row K1. The log's file gains 52 lines and the Command
window is told 51: the one line the window is not told is `xschem unselect_all 1 start`, for
the one symbol that is given up (Shift-I with something selected, then Escape). Thirteen
put-downs' lines end with the word `selected`, and no put-down has a line more. On the
build of before this issue the same session wrote 51 lines and showed 51, none with the
word. The 52 lines given again in a fresh xschem end as the session did (the same device
selected, the same devices, wires and texts), and the Delete key after them takes the same
device in both. This session ends with a click, whose own line says what is selected, so
its replay ended as the session before this issue too; what the issue changes in it is the
selection between its lines, which the rows W and G read.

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

13. **Tools > `Replay action log...` gives up a tool that only waits for a click**, before
   the log's first line, as the Escape key gives it up there, with the selection kept. Built
   (rows R). The other option: leave it, with the sentence "press Escape before the replay"
   (a replay right after a wire then ends with another selection than the session, in the
   user's own settings). To undo: take the one call of `replay_door_tool_given_up` out of
   `replay_action_log_run` (`src/xschem.tcl`); the rows R-wire-*, R-w-alone, R-line-begun,
   R-m-waiting, R-wait-* and R-inside-* turn.
14. **Which tools the door gives up**: a wire or a line that waits for its next click,
   every command that only waits for its first click, and the click modes (net highlight,
   net unhighlight, deselect one at a time: point 16) (ruled by the driver: the card's words
   are "an armed tool that holds no object is given up, as the
   Escape key does"; the Escape key stores nothing in any of them). NOT given up: a thing on
   the pointer and a shape begun (the Escape key closes and stores a polygon begun of three
   points: an edit nobody asked for); there the door does not start (point 16). The other
   option: the narrower set of before (a wire, a line, a waiting move or copy: the fault of
   this issue then stands at every other command that waits). To change it: the test of
   `armed_tool_given_up()` (`src/scheduler.c`). With a click mode beside another of them
   the give-up is repeated until none waits (ruled by the driver; one press of Escape ends
   the mode alone there, and a tool left armed is the fault of this issue again): the one
   call is made once for each bit of the mask at most. The other option there: refuse. To
   undo: the loop in `armed_tool_given_up()`; rows R-beside-* turn.
15. **Where the tool is given up**: when a person gives the log (the menu's entry, the door
   typed in the Command window, the palette's entry, Tools > `Execute TCL command`), and
   where the door's own line is read inside a replay and its file runs (ruled by the driver:
   that line is the record of a person's door). Not when a script calls the door's runner
   and not for the older command `replay_action_log <file>` typed by hand or `source`: there
   nothing is given up and nothing tells the person so (the Limit above). The other option:
   at every call of the runner, a script's too (a script that arms a tool and then gives a
   log would have the tool taken from it). To change it: the test before the call in
   `replay_action_log_run`.
16. **With a thing on the pointer or a shape begun, a person's door does not start** and
   says one sentence (ruled by the driver: the card's words end "A move, a copy or a thing
   in hand is not given up by it", and before this the log's first click line froze a move
   with no undo step, lost a copy and left a paste on its source). Built (rows R-held-*).
   The click modes (net highlight, net unhighlight, deselect one at a time) hold no object
   and only wait for a click: ruled by the driver, they are given up with the tools that
   wait, where the Escape key gives them up; it ends each of them and stores nothing
   (measured; rows R-wait-hilight-mode-*, R-wait-unhilight-mode-* and
   R-wait-deselect-mode-*). The other option for them: refused with the things in hand. To
   change that: the one mask `ARMED_TOOL_WAITS` that both tests read (`src/scheduler.c`);
   those rows turn. To undo the refusal whole: take the test with `replay_door_in_hand` out
   of `replay_action_log_run`.
17. **After the refusal's sentence the Command window comes in front** (ruled by the driver:
   a refusal nobody sees is not a refusal that names its cure). The sentence is said in the
   Command window, in the form of the door's other refusals (`# replay: {<file>} was not
   replayed: ...`), and in the user's form that window lies under the schematic window. It
   is brought forward by the tree's own way at a replay's stop (`replay_stop_front`, issue
   2252). Measured with a real pointer at 1366x768, V1 moved with the key `m` and hanging,
   the menu's entry and the real file chooser: V1 still hangs at its place, the keyboard is
   still in the drawing area, a click on the sheet puts V1 down and `u` brings it back
   whole, and the Escape key ends the move instead. Built (row R-held-front). With no
   Command window nothing is said at all. The other option: the sentence in the Command
   window alone, which nothing on the screen then shows. To undo: take the one call of
   `replay_stop_front` after the sentence out of `replay_action_log_run`; row R-held-front
   turns.
18. **The door asks the engine by a command of its own, `xschem in_hand_or_begun`** (1 or 0;
   it changes nothing). A person can type it. The other option: a word of `xschem
   escape_armed_tool`; an xschem without the word would then give the tool up where it was
   only asked. To undo: the arm in `xschem_cmds_i()` and `replay_door_in_hand`.

Not touched: issue 1619's open point 5 (whether a replay runs into the current session or a
fresh one) and its menu wording. Not touched: issue 1620's open points 1, 3 and 4. No menu entry and no chord is added, and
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
right after a replayed put-down), R (the command the door calls, by hand, on every arm;
Tools > `Replay action log...` picked or typed with a tool armed or a command that waits,
with a thing on the pointer or a shape begun (the door does not start), from a quiet window
(it starts), and the door's own line read inside a replay: these need a display with the
menu bar), K (the session of fifty gestures and the count of its lines). Rows
W, G, K, X and L6 to L12 need the session log:
`tests/headless/run_suites.sh --logdir`, and the display lane of the full regression. Row L
of `tests/headless/test_text_after_stretch_key_twice_2262.tcl` quotes the text's line and
was turned with it.
