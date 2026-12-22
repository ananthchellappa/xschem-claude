# 2329 — a form that did nothing is no live line of the session log: the Descend form given up or refused, and the opening of the form Create Instance (a log given again stood at the form, or ended with it up)

**STAMP:** `v1 claim=fixed tree=fcc8b7179 stamped=2026-12-18 fix=taken open=8`

Found by hand in December 2026, in the session log (the file of replayable lines a session
writes). Two forms, one rule: **a log given again does not stand at a form.**

## What a designer did and saw

**1. The Descend form.** A block is clicked, then Edit > `Push schematic`: the form `Descend
into x1` comes up. `Cancel`. The session goes on (the Delete key takes the block away). The
session log holds the click, then `hi_descend` as a live line, then `xschem delete`. That log
given again in a fresh xschem (Tools > `Replay action log...`) brings the Descend form up at
the line `hi_descend` and waits there, with nobody to answer it: the Delete is never reached
until somebody closes the form.

**2. The form of the key `i`.** The key `i` (the user's key set: `xschem create_instance`)
brings the form `Create Instance` up; Escape closes it. The log holds `xschem
create_instance` as a live line. Given again in a fresh xschem, that log ends with the form
up, the keyboard in its `Library Name` field: a key pressed then goes into the form, not to
the sheet. Given again in the xschem that wrote the log, the form comes up with the cell it
remembered and takes that symbol on the pointer.

Measured on the code before (18 December 2026, by script on a private display: each session
a fresh xschem with a log of its own, the menu's entry pressed through the menu's own
command, the form answered by its own buttons; the log then given again in one more fresh
xschem through the door's runner; the sheets are files in a scratch folder):

| the session | its log held | that log given again |
|---|---|---|
| the block clicked, Edit > `Push schematic`, `Cancel`, Delete | the click, `hi_descend`, `xschem delete` | the Descend form comes up and the replay waits at it |
| the same while the header's `Text input` waits | the same | the same |
| a busy window (a run's mark and `Text input`), `New tab` then `OK`: refused with the busy sentence | the same | the same |
| the same with `New window` | the same | (not given again: the same lines) |
| a window busy with two commands: no form comes, nothing is said | the same | (the same lines) |
| `hi_descend` typed in the Command window, `Cancel` | the same | the replay waits at the form |
| the form's own key, `Cancel`, Delete | the click, `xschem delete` (no line of the form) | (nothing to wait at) |
| `OK` with `Current window` in a busy window | the click, `# declined: xschem descend`, `xschem delete` | (a comment: nothing to wait at) |
| a resistor clicked, `xschem create_instance`, Escape, Delete | the click, `xschem create_instance`, `xschem delete` | ends with the form `Create Instance` up |
| the form, a symbol picked and put down by a click, Escape | `xschem create_instance`, `xschem instance blk.sym 640 -260 0 0 name=x2 selected`, `xschem unselect_all 1 start` | the same symbol at the same place, and the form up |
| that session's own xschem gives its log again | | a symbol on the pointer and the form up at the end |

**Which writer, since when.** The live `hi_descend` is written by the wrapper of every menu
pick (`::menu_invoke_logged`, `src/action_registry.tcl`): it writes the entry's command where
the pick wrote no line, did not raise and does not begin a gesture, and the form given up
wrote none. Since `0e6cb3cb7` (29 August 2026, issue 0930: every menu pick reaches the log);
the entry itself is of `69bbe8c0c` (26 June 2026). The typed line is written by the Command
window, which writes what was typed where nothing told it otherwise. The form's own key goes
through no wrapper and writes no line, so nothing was wrong there. The live `xschem
create_instance` is written by the command itself, before its form comes up (the
`create_instance` branch of the dispatcher, `src/scheduler.c`), since the command was made
(`663daf0bb`, 20 June 2026).

## What it does now

**1. A Descend form that did nothing tells the wrapper of its press** (`hi_descend_dialog`,
`src/xschem.tcl`, through `door_press_declined`, the helper the tree has for a door that did
nothing). Where the form answered no and no line was written for the press, Edit > `Push
schematic` leaves the comment `# declined: hi_descend`, and a line typed in the Command
window is written as its comment (`# declined: hi_descend`). So it is for `Cancel` (and, by the
code, for Escape and the form's window closed, which leave the form the same way), in a free
window and while the form of another command waits, and for `New tab` or `New window` then
`OK` refused in a busy window. Driven too (rows `D16` to `D21`): `New tab` then `OK` refused
because every place for a tab is taken, or because the bench is edited and its autosave file
cannot be written; the key Escape in the form; the form's window closed; and a typed line of
two commands (`hi_descend ; xschem wire ...`: the comment, then the wire as a line of its
own; `xschem wire ... ; hi_descend`: the wire's line, then the comment). The same in a window busy
with two commands, where the command brings no form up (`hi_descend`, its first lines). A log
given again reads a comment there and goes on: it reaches the Delete and ends as the session
did.

Nothing else is changed: a way down that was made writes the lines it wrote (`xschem descend
...`, `hi_descend_newwin ...`); a refusal that left its own comment keeps that one alone
(`# declined: xschem descend` of `OK` with `Current window` in a busy window, the door's own
line of a tab that was made and taken down again); the form's key and the click of the pick
write no line, as before (a pick the entry armed now writes none either: 3 below); what is said, asked and selected is as it was.

**2. The opening of the form Create Instance is a comment of the log**: `# form opened:
xschem create_instance` in the place of the live line (the `create_instance` branch of the
dispatcher). The key `i`, Edit > `Create Instance` and the line typed in the Command window
all leave that one comment, once (the comment is still the command's own line, so no wrapper
adds a line). What the form puts on the sheet keeps its own line (`xschem instance <symbol>
<x> <y> <rot> <flip> <attributes> selected`), which is all a replay needs: the log given
again puts the same symbol at the same place, lets go what the session let go, and ends with
no form up; given again in the xschem that wrote it, no symbol comes on the pointer.

**3. The pick of Edit > `Push schematic` writes no line of its own.** Where the selection
holds no block (nothing selected, or a wire: any selection with no instance in it) the entry
only arms a pick: `hi_descend: click the instance to descend into (ESC to cancel)`. The
wrapper wrote the entry's command for it, the live `hi_descend`; given again that line armed
the pick with nobody to end it, where the session had ended it by its click or by Escape.
Now the entry is one of the picks that only begin something (`::menu_pick_begins_gesture`,
`src/action_registry.tcl`, the rule issue 2045 gave Tools > `Insert wire`): no line for the
pick; what it leads to writes its own line (the way down, or nothing where the form is then
given up, as for the form's key). The line typed in the Command window is written as typed,
as before.

**4. At the end of a replay the keyboard is where the replay was started from.** A log that
holds the opening of a window (`xschem library_manager`, the first line of every session
that starts with the Library Manager up; `xschem view_prop`, `tclcmd` and their kin) brings
that window up again (since issue 2374 only a log written before it, or one whose opening
was TYPED in the Command window, holds such a line: the start's launch, the menu's pick, the
palette's row and the key write none), and the window takes the keyboard: after the replay a key went into
that window and not to the sheet (the key `w` started no wire). Now the door's runner hands
the keyboard back when it returns (`replay_action_log_run`, `replay_kb_back`,
`src/xschem.tcl`): at once and once more at the editor's next idle turn, to the canvas of
the sheet in front where the run was started from a sheet (the tabs of one window share one
canvas, the one the run was started from; a sheet in a window of its own has its own), else
to the window it was started from (the Command window's line for a typed start). The window
the log opened stays up.
Some windows take no keyboard themselves: the window manager gives it to them when they are
mapped, after the run's end (`View data`, `Execute TCL command`). For those the hand-back is
said again a few times within the first second after the run's end (`::replay_kb_late`),
and **a late one never robs the designer**: where the display says how long ago its last
key, button or pointer move was (`tk inactive`; measured on the private display: 25 ms after
a real move, button or key, growing at rest), a late hand-back acts only when none came
since the run's end. The first late one comes before a held key is let go, so the release
of the key that started the run (the chooser's Return, the Return of a typed start) does not
switch them off. **Nothing at all is handed back when the designer was at work during the
run**: where the display can say, and its last key, button or move came later than a quarter
of a second after the log's lines began to run (the door's own question over unsaved work is
answered before that, so its answer is not counted as work during the run), the keyboard
stays where the log's window took it, as
before this issue (a long replay, a click into another program and keys typed there: handed
on to the sheet those keys would be commands). Nothing is done while the editor cannot say
where the keyboard is (it is in another program), nothing while
a form holds the grab, nothing for a run that is a line of another replay (the run around it
does it), nothing when the window it was started from is gone. No window is raised, the
pointer is not moved, the session log gets no line.
**The door's question over unsaved work, answered by a click on `Yes` in its box**: when the
box has just gone the editor cannot say where the keyboard is until it has read the window
manager's return of it, and that is after the run's end. The hand-back left at that point
and the Library Manager the log opened kept the keyboard (measured on 18 December 2026 on a
private display under openbox: a key `w` typed with no click started nothing). The late
hand-backs are armed there now and each looks again at its own time: the first that can
say puts the keyboard in the sheet, and the key `w` starts its wire (row `K21`).

## Limits

- **The rule of the Descend form is "the form answered no and no line was written for the
  press".** The roads that are roads of the comment, each driven (18 December 2026): `Cancel`,
  the key Escape and the form's window closed; `New tab` or `New window` then `OK` refused in
  a busy window; `New tab` then `OK` with every place for a tab taken (the bench and nineteen
  tabs); `New tab` then `OK` with the bench edited and its autosave file's name taken by a
  folder; a block that cannot be entered (a primitive, an instance whose symbol file is not
  found, a block whose schematic file is not there: the form comes up, and `Cancel` leaves
  the comment); a window busy with two commands, where no form comes; the `Already open`
  box answered `Cancel` (asked through the entry since issue 2350). NOT a road of the
  comment: another tab in front when `OK` is pressed (no line at all is written there). See
  Open, 1.
- **A session that ENDS with the pick of Edit > `Push schematic` still armed is given again
  with nothing in hand.** The pick writes no line (3 above), so nothing in the log arms it
  again (row `P5`). The same kind as the next point.
- **Edit > `Push schematic`, a view of the kind `ngspice_state` chosen in the form and
  `OK`** opens that state in ASE-L (`ase::open_state`) and writes no line of its own: before,
  the wrapper wrote the live `hi_descend` for it, at which a replay brought the form up and
  waited; now nothing is written, as for the form's key. Driven by hand on 18 December
  2026 on a bench of the tree's own library: given again, no form comes, the sheet ends as
  the session's, and the state's window is not opened again.
- **No other door runs this command**: the action table, which the command palette reads,
  holds no row for it, and the toolbar's `Push schematic` runs `xschem descend -fallback`,
  the engine's own way down with its own lines (measured 18 December 2026).
- **`hi_descend view=schematic` (the command with an argument) typed in a window busy with
  two commands is written as typed, a live line**, though the session's press did nothing:
  given again in a free window it goes down. NOT changed: only the bare command, which is the
  form's, tells its wrapper.
- **The late hand-backs of the keyboard stand down for ANY key, button or pointer move since
  the run's end**, because the display does not say which it was: a designer who moves the
  pointer in the first second after a replay keeps the keyboard in a window the window
  manager gave it to (`View data`, `Execute TCL command`); the hand-back at the run's end
  and at the next idle turn, which is what a window that takes the keyboard itself needs
  (the Library Manager), is not touched by that. So is the release of the key that started
  the run, where it comes after the run's end. (A real click is driven, row `K9`; a move alone by
  hand.) The release of the key that started the run no longer does it: the first late
  hand-back comes before it. Where the display cannot say (`tk inactive` answers -1) the
  late ones act whatever the designer did: a click into another window of xschem in that
  second is undone, and the next key goes to the sheet. They are timers: a window the window
  manager maps later than the last of them keeps the keyboard.
- **A LONG replay during which the designer does anything at all, a pointer move included,
  hands nothing back**: the keyboard is where the log's window took it, as before this
  issue. The display cannot tell a move from a key typed into another program, and keys
  handed on to a sheet are commands. So is a key that starts a long replay and is held
  longer than a quarter of a second, and a log whose own quit line asks its question
  (issue 2169) and is answered `Cancel`: the answer is an input during the run, and the
  keyboard stays in the window the log opened, as before this issue (driven once on the
  code before and on this code).
- **After the hand-back the Command window shows the tree's own notice of the window that
  became the active one** (`window 3 activated: <sheet>`, after `window 2 activated: Library
  Manager`), as for any change of the active window. The hand-back says nothing of its own.
- **`Simulation Configuration` is another kind.** After a replay that opens it the keyboard
  is back in the sheet, and the key `w` starts nothing while the form is up. So it is by
  hand, with no replay, on the code before and on this code (measured 18 December 2026: the
  form opened by its own command, a real click on the sheet, the real key `w`: nothing in
  hand; the form closed: `w` starts its command): the form marks its window busy while it is
  up (`simconf`, issue 1963). NOT changed.
- **A symbol left on the pointer when the session ends is not on the pointer after a replay.**
  NOT changed, and so before: the log holds no line for a symbol that was picked and not put
  down (measured: the session's log is the opening's line alone; the replay ends with nothing
  on the pointer; before this change it also ended with the form up, its fields empty). A
  symbol picked and given up by Escape leaves the same one line. See Open, 4.
- **A session that ends with the form Create Instance still up is given again with no form
  up.** That is the rule (a log given again does not stand at a form), and the other side of
  the cure.
- **Other forms still write their opening as a live line.** NOT changed. Measured on 18
  December 2026 (each entry pressed in a fresh xschem with the block selected, the window that
  came closed, the log's line given again in one more fresh xschem). The replay WAITS at the
  form of: Properties > `Edit Header/License text` (`update_schematic_header`), Tools >
  `Insert text` (`xschem place_text`), Tools > `Insert JPG/PNG/SVG image` (`xschem add_image`,
  Tk's file chooser), Symbol > `Set symbol width`, View > `Set snap value`, `Set grid
  spacing`, `Set line width`, `Set grid point size`, Options > `Crosshair size`, Simulation >
  `Set top level netlist name` and the precision's entry (`input_line ...`), Simulation > `Set
  netlist Dir` (Tk's folder chooser), Symbol > `Make symbol from schematic`, File > `Merge`,
  Highlight > `Set schematic to compare and compare with`. The replay goes on and LEAVES UP
  the window of: Tools > `Library Manager` (`xschem library_manager`), `Net highlight
  styles...`, `Calculator`,
  `Results Display Window`, `Execute TCL command`, `Launch ASE-L`, Properties > `View`,
  Symbol > `Place symbol pin`, `Add Wire Label`, View > `Visible layers`, Simulation >
  `Configure simulators and tools`, File > `Component browser`. (Of these, issue 2374 took
  the line off the picks that only bring up a window to look at: `Library Manager`, `Net
  highlight styles...`, `Calculator`, `Results Display Window`, `Execute TCL command`,
  Properties > `View`, View > `Visible layers` and File > `Component browser`; issue 2373
  the two of the Symbol menu.)
  Two entries were not
  measured (their form did not close by its window: Tools > `Search`, View > `Change current
  layer color`: Tools > `Search` writes the live `property_search`, and a replay stands at
the `Search` form; View > `Change current layer color` leaves a line at which a replay
stands at Tk's colour chooser). That makes seventeen entries at whose form a replay waits.
`input_line` is ONE proc behind eight of them (symbol width, snap value, grid spacing, line
width, grid point size, crosshair size, top level netlist name; the precision's entry calls
it inside a substitution and would need a line of its own): one writer at its `Cancel`
would cure seven. Nothing of this is built. Properties > `Edit` already leaves a comment of its own, and File > `Open`,
  `Save as` and Tools > `Replay action log...` the comment `# declined:`. See Open, 5.
- **A session that starts with the Library Manager up begins its log with the live `xschem
  library_manager`.** NOT changed here; **changed by issue 2374** (the bare launch writes no
  line, so such a session's log no longer begins with it). Measured by hand on 18 December 2026, in a fresh start with
  the Library Manager up: after each of eight such logs was given again by Tools > `Replay
  action log...`, the keyboard was in the Library Manager's list and the key `w` started no
  wire; the same log with that one line taken out left the keyboard in the sheet. The line is
still live and the window still comes up; the keyboard is now handed back (4 above). Driven
again by hand on 18 December 2026 in a designer's own form (real menu, real keys, 1920x1080
and 1366x768): after such a log the keyboard is in the sheet and the key `w` starts its
command; with `View data` opened by the log the same; a real click into the Library
Manager's list 200 ms after the door's notice keeps the keyboard there. See Open, 5.
- A log written before this change, with the live `hi_descend` or `xschem create_instance`,
  reads as it did.
- Driven by hand on 18 December 2026 with a real pointer and real keys, on a private display,
  the start line and key set of a designer's own setup, on a bench of the tree's own library:
  Edit > `Push schematic` and `Cancel` (in a free window, and while the `Text input` of
  Shift+B waited), `New tab` and `New window` then `OK` while it waited (refused; the status
  line names the cure), the form's key `e`, the key `i` and Escape, the key `i` with a cell
  typed, a click and Escape; each log given again in a fresh start by Tools > `Replay action
  log...`: no form came up, and the sheet ended as the session's. Escape and the window's
  close on the Descend form are driven by rows (`D18`, `D19`), not by a real pointer. Not
  driven: Windows (the designer's own X server).
- **A line typed while the Descend form is up.** The form holds the pointer and the keys.
  By hand (18 December 2026): a line typed then, with real keys, went to the form, and its
  Return answered the form's `OK` (the way down was made); nothing reached the Command
  window. By a script it can be typed there:
  the typed line is then the press's line, and the form given up adds no comment (measured: a
  wire typed while the form waited, `Cancel`, Delete: the log holds the click, the wire, the
  Delete, and given again ends as the session did).
- The Command window shows the two comments where it showed the live lines.

## Open (the user's to decide)

1. CONFIRM. **The Descend form that answered no and wrote no line leaves `# declined:
   hi_descend`**, on every such road (the first Limit), and in a window busy with two commands
   too. Options: as built; `narrow` (only `Cancel` and the busy refusal of `New tab` / `New
   window`, the roads first found by hand); `nothing` (no line at all, as the form's key).
2. CONFIRM. **The opening of Create Instance is a comment in every case**, worded `# form
   opened: xschem create_instance`. Options: as built; `as-edit-properties` (the wording the
   form Edit Properties has for its opening: `# xschem create_instance — Create Instance form
   opened (non-replayable)`); `nothing` (no line at all).
3. CONFIRM. **The pick of Edit > `Push schematic` writes no line** (built on 18 December
   2026 as `gesture`: a pick that only arms a tool writes no line, the rule issue 2045 gave
   Tools > `Insert wire`). The price is the Limit of a session that ends with the pick armed.
   Options: as built; `leave` (the live `hi_descend`, and a replay that ends with the pick
   armed).
4. CONFIRM. **Nothing is built for a symbol left on the pointer at the session's end.**
   Options: as built; `line` (the log gets a line for a symbol taken on the pointer, so that
   a replay ends with it there).
5. DECIDE. **The other forms whose opening is a live line** (the Limit that lists them), the
   Library Manager's first of all (the Limit after it). Options: `leave`; `library-manager`
   (its opening becomes a comment, as Create Instance's); `waiting-ones` (also the entries at
   whose form a replay waits get the comment of a door given up, one by one); `all` (also the
   windows a replay leaves up).
6. CONFIRM. **A session that ends with the form Create Instance up is given again with no
   form up.** Options: as built; `reopen` (the form's own close writes a line, and the
   opening stays live).
7. CONFIRM. **One tip-of-the-day question, added at the landing** (`replay-hands-keyboard-back`: the
   keyboard after a replay); none for the forms' lines of the log. Options: as built; `ask`.
8. CONFIRM. **The keyboard is handed back at the end of a replay** (4 above), and its late
   hand-backs stand down for any key, button or pointer move of the designer. Options: as
   built; `presses-only` (the late ones stand down only for a key or a button pressed in a
   window of xschem, so that a pointer that moves does not keep the keyboard in a window
   the window manager gave it to); `no-late` (only at the run's end and the next idle turn);
   `nothing` (as before: the keyboard stays where the replay left it).

## Tests

`tests/headless/test_form_given_up_is_no_live_line_2329.tcl` (registered on the display arm;
its rows need the display and print a `skip:` line without one). Every row is a fresh xschem
with a session log of its own; a log is given again in one more fresh xschem through the
door's runner, where a Descend form that comes up and waits is noted and closed so that the
row ends:

- `D1` `D2` (Edit > `Push schematic`, `Cancel`, Delete: the comment; that log given again
  reaches the Delete, ends as the session did and stands at no form);
- `D3` `D4` (the same while the header's `Text input` waits);
- `D5` `D6` `D7` (`New tab`, `New window` then `OK`, refused in a busy window);
- `D8` (a guard: the form's key writes no line and no comment);
- `D9` `D10` (the line typed in the Command window);
- `D11` `D12` `D13` (guards: `OK` that goes down, `OK` refused by the engine in a busy
  window, `OK` with `New tab` that makes its tab: the lines they wrote, and no comment of the
  form beside them);
- `D14` (a window busy with two commands);
- `D15` (one key further on: the form given up, Delete, the key `u`; that log given again);
- `D16` to `D21` (the other roads on which the form does nothing, each with its log given
  again: a full house; the autosave file that cannot be written; Escape; the form's window
  closed; the two typed lines of two commands);
- `P1` to `P6` (the pick of the entry: armed with nothing selected, the block clicked and
  `Cancel`; the block clicked and `OK`; Escape; a wire selected; a session that ends with the
  pick armed, as it is; a guard with the block selected and `OK`; each log given again);
- `K1` to `K13` (the keyboard after a replay, read past the last late hand-back, then a real
  key: the Library Manager, `View data`, `Execute TCL command`, a replay that stops at a
  line, a log whose last line opens a window, a form that waits, a typed start, a replay
  inside a replay, a real click into another window 200 ms after the run's end, the
  keyboard moved by a script then, a window that holds the grab, the window it was started
  from gone, the keyboard in another program);
- `K14` to `K18` (a second tab in front, with the Library Manager and with `View data`; a log
  that makes the tab itself; guards: a log that ends in a window of its own, where the
  keyboard goes to that window's sheet, and a second window with tabs off);
- `K19` (a replay that runs a second and a half, a real click into another program and a
  real key there during it, one more key after its end: nothing is handed back, no key
  lands on the sheet, no setting changes, the log gains no line);
- `K20` (the replay typed over unsaved work, the door's question answered by a stand-in half
  a second later, with a real move of the pointer and no box: an input that came before the
  file's lines began to run is no work done elsewhere);
- `K21` (the menu's door over unsaved work, its question in its own box, answered by a real
  click on `Yes` two seconds later: at the run's end the editor cannot say where the
  keyboard is; past the last late hand-back it is in the sheet, and a real key `w` typed
  with no click reaches it);
- `I1` `I2` (the form opened as the key `i` opens it and closed with nothing picked; given
  again: no form up);
- `I3` `I4` (a symbol picked and put down, Escape; given again: the same symbol at the same
  place, no form up);
- `I5` `I6` (Edit > `Create Instance`, and the typed line: the same comment, once);
- `I7` (the xschem that wrote the log gives it again itself: no symbol on the pointer);
- `I8` (one key further on: a symbol put down, Escape, the key `u`; that log given again).

Rows of other suites that quoted the live `xschem create_instance` were turned: `AL11` of
`test_action_log_libmgr`, the `create_instance` line of `test_selflog_grep_guard`'s list, `L11`
of `test_put_down_selects_2303`.
