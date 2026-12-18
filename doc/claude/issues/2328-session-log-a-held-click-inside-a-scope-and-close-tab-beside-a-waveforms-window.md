# 2328 — the session log: a click that is held when xschem ends or a way down is refused inside a scope that keeps lines out is written; the tab menu's `Close tab` beside a Waveforms window leaves the main window's place in front

**STAMP:** `v1 claim=fixed tree=2f2021efd stamped=2026-12-17 fix=taken open=3`

Item O, part 2, of the fourth batch of the twelfth round of `doc/claude/left_1915_batch/`: two
small things of the session log (the file of replayable lines a session writes), found on
15 December 2026 beside two other subjects, each tried by hand first. **Neither is a fault a hand meets**: by
hand the click's line was there in every try, and no wire was refused once the pointer rested
on the sheet. Both are about a log that, given again, ends otherwise than its session did.

## What a user did and saw

### 1. A click's line inside a scope that keeps lines out (a script's road)

A click on the sheet is written `xschem select_at <x> <y> -pick <d>`, but not at once: the line
is HELD until the next line of the log, so that a way down can take it into its own line
(`xschem descend -inst <name>`). Two places write a held line themselves: the end of xschem
(issue 2246) and a way down that finds its window busy with another command (issue 2172: the
click stands before `# declined: xschem descend`).

A SCOPE that keeps lines out (`xschem log_action -suppress push` ... `pop`) is what a replay
runs its file in, what the doors that open a block in a new tab run their way down in, and what
a script uses for a command made of several. Inside one, the write at those two places was
dropped with the scope's own lines, though the click was made before the scope began.

Measured on the code before (17 December 2026, by script, one fresh xschem per try, with a
display and without one; the click handed to the engine's event entry, or `xschem select_at`
where there is no display):

- a click on a block, then a script runs `replay_action_log_run <file>` and the file ends with
  `xschem exit closewindow force`, or with Tcl's `exit`; or the script enters a scope and calls
  `exit`: xschem ended with the block selected, and the log held no line of it. Given again,
  nothing was selected and Delete took nothing;
- a click on a block, the window busy, then the way down the new-tab doors run
  (`newwin_door_descend`) or `xschem descend` between `push` and `pop`, then Delete: the window
  stayed on the bench, the block was deleted, and the log held `xschem delete` alone. Given
  again in a fresh xschem the block stayed (three devices where the session ended with two).

By hand it was never missing (0 of 25 tries on 15 December): every door a hand has writes a line of
its own outside the scope first (the Quit's line, the replay door's line, the new-tab doors'
refusal), and that line writes the click before it.

### 2. `Close tab` with a Waveforms window's place in front (by hand not a fault)

A Waveforms window stands beside the main window and the pointer was last over it, so its place
is the one in front for xschem. A right click on the main window's tab and `Close tab`: the
sheet is closed (on the one tab: cleared), and the entry then went BACK to the place that was
in front before, the viewer's, and wrote its line, `xschem new_schematic switch <the viewer's
place> <an untitled sheet>`.

A hand sees nothing of that: once the tab menu is gone the pointer rests over the sheet, and
that brings the main window's place in front again, with no line (15 December: 17 of 17 wires
drawn in the main window's sheet). But a script that types next acted in the viewer's place
(`xschem wire` there is refused), and the session's log, given again, went to the viewer's
place and stopped at its next line. Measured on the code before (17 December 2026, by script on
a private display): after the close the place in front was the viewer's; the log held `xschem
exit`, then the viewer's line; given again in a fresh xschem the replay was stopped at that
line.

## What it does now

1. **The held click's line is written whatever the scope's depth** (`log_action_flush_pending()`,
   `src/util.c`: the depth is put aside for that one write and put back). A session that ends
   inside a scope, or meets a busy window at a way down inside one, has the click in its log,
   and the log given again selects what the session had selected: a Delete after it takes the
   same thing. Nothing else of the scope is written: a click made INSIDE the scope is not held
   (as before), a line given inside it after the click's is kept out (as before), and the
   scope's depth is what it was.
   **At the end of xschem the line of a start that let the selection go is written with it.**
   Where a thing was taken in hand after the click (the start lets the selection go, issue
   2303) and xschem then ends inside a scope, the line of that start (`xschem unselect_all 1
   start`) is written after the click's, with the depth put aside for it too (`xwin_exit()`,
   `src/xinit.c`). The click's line alone left a log that, given again, ended with the block
   selected where the session ended with nothing selected, and a Delete after it took the
   block (measured on the first cut of this change, rows `LG1`, `LG2`).
   **The write tells the wrapper of a press that a line was written**, inside a scope as
   outside one. A press whose command ran a way down that was refused inside a scope (a
   menu's entry or a typed line that runs `newwin_door_descend` in a busy window) leaves the
   click's line alone in the log, no line of its own: a live line of a way down that was not
   made, standing after the click's, went down into the block the click selected when the log
   was given again (measured on the first cut, rows `W1`, `W2`).
2. **After the tab menu's `Close tab` the main window's own place is in front where the place
   in front before was a Waveforms window's, and no line names the viewer's place** (the
   `close` arm of `tab_ctx_cmd`, `src/xschem.tcl`). The log then holds the close's line and
   goes on with the lines of the main window's sheet; given again it ends as the session
   ended. Where a REAL tab was in front before the close, that tab is in front again and its
   line is written after the close's, as before. This holds whether the close went through or
   was given up at its box (`Cancel`): in both the main window's place, which is the tab the
   main window SHOWS, is in front.

A hand sees no change at the sheet: the pointer already did what the entry now does. The one
thing a hand can see is in the Command window's pane, which mirrors the log: the line of the
viewer's place no longer appears there after such a close.

## Limits

- **Thing 1 writes the click's line, at the end of xschem the line of a start that let the
  selection go, and nothing more.** The comment of a way down that was refused inside a scope
  (`# declined: xschem descend`) is still kept out with the scope's lines.
- **A wrapper's own line where a click was held.** Before this change a press whose command
  ran a refused way down inside a scope (`newwin_door_descend` given through a menu's wrapper
  in a busy window) wrote that command as a live line and no click; that log given again
  stayed on the bench, because nothing was selected there. With the click's line before it
  the same live line goes down (measured), so the click's line now stands alone. Where NO
  click was held the wrapper writes its line as it did (a live line of a way down that was
  not made): older, a script's road, not built here.
- **A press whose command is the refused way down AND more work loses the line of that
  work where a click was held** (made by the write that tells the wrapper; a script's road).
  Measured on 17 December 2026 by script: a click on the block, the window busy, one press of
  a wrapper with `newwin_door_descend ; xschem wire 0 0 70 0`. Before this change the log held
  the wrapper's text and no click, and given again it stayed on the bench and the wire was
  drawn, as the session ended. Now the log holds the click's line alone: the wire the session
  drew is in no line, and the log given again has no wire. No door of a hand reaches it:
  `newwin_door_descend` has one caller (`open_sub_schematic`), which does no more work after
  a refusal. The plain `xschem descend ; xschem wire ...` under a wrapper loses the wire's
  line with and without a held click, before this change and after it: the older rule of a
  wrapper whose command wrote a line of its own.
- **A way down that SUCCEEDS inside a scope on the block the held click selected takes the
  click into no line** (older, not built here). `log_action_descend()` (`src/util.c`) takes
  the held click out of its slot to put it into its own line (`xschem descend -inst <name>`),
  and that line is kept out with the scope's lines. Measured on 17 December 2026 by script,
  the same before and after this change: a click on the block; inside a scope `xschem
  descend`, which goes down, and `xschem go_back`; the block selected again by a command that
  writes no line; Delete. The log holds `xschem delete` alone, and given again the block
  stays. It is the third place where a click held before a scope is lost inside it; the two
  others are cured here. Which doors of a hand reach it was not followed. Left for the
  further part of the session log.
- A script that switches the log off with a scope and never ends it: a click made BEFORE that
  is now written at the end of xschem or at the next busy way down; before, it was dropped.
- The ORDER of a held click and the line of a result is as it was. An end that is not orderly
  (a signal, a crash) writes nothing, as before (issue 2246).
- **Thing 2: the pointer still decides.** Where the pointer moves onto the Waveforms window
  after the close (measured with a real pointer, no click), the viewer's place is in front
  again and has the keyboard, with no line: the rule of issue 1720, not of the close. A tab
  menu that hangs over the Waveforms window, so that the pointer rests there once the menu is
  gone, was not driven.
- **A log written before this change that holds the viewer's line reads as it did**: the
  replay goes to that place and stops at the next line that edits (row `L2328-T4`).
- The tab menu's `Save` on a tab that is not in front wrote its line under another tab's
  line, and the log given again wrote another sheet's file: cured as issue 2344 (the tab's
  line before the save's, the line of the tab in front again after it; with a viewer's place
  in front before the menu, the main window's place in front after the Save, as here). The
  netlist's entry looks at its tab and comes back to the place in front before, a viewer's
  too, as before: it writes nothing and changes no file.
- Ctrl-w, File > `Close schematic` and the main window's close button were not changed and
  not driven with a viewer's place in front.
- A wire refused in a viewer's place is told that the schematic is read-only and is pointed
  to Edit > `Make Editable`, a cure that is a schematic's (read on 15 December in a script's run;
  here the refused wire was seen as the log's comment `# failed: xschem wire 100 100 200 100`):
  not touched here.

## Open (the user's to decide)

1. CONFIRM. **A `Close tab` that was answered `Cancel`, with a Waveforms window's place in
   front before**, also leaves the main window's place in front (the chosen option names the
   close; a close given up was measured here and had the same line of the viewer's place in its log).
   Options: as built; `back` (after a `Cancel` the viewer's place is in front again, with no
   line: a script's next line then acts in the viewer).
2. CONFIRM. **The click's line written inside a scope tells the wrapper of the press that a
   line was written** (so the wrapper writes no line of a way down that was not made, and the
   log given again ends on the bench as the session did). Options: as built; `put back` (the
   wrapper writes what it wrote before: built first and turned; measured, with the click's
   line before it the log given again goes down into the block, rows `L2328-W1` and
   `L2328-W2` red).
3. CONFIRM. **No tip-of-the-day question**: a designer at the sheet notices neither thing.
   Options: as built; `ask` (one question under the session log's topic about a log that a
   script's run ends).

## Tests

`tests/headless/test_held_click_in_scope_close_tab_beside_viewer_2328.tcl`, registered on both
arms; every row is a second xschem with a session log of its own, so the rows of thing 1 run
with a display, without one and with the session log on; the rows of a separate schematic
window (`S`) and of thing 2 (`T`) need the display.

- Thing 1: `Q1` to `Q3` (the three ends inside a scope), `Q4` (the log given again, then
  Delete), `B1` to `B4` (the two busy ways down, then Delete; given again), `G1` (a click made
  inside the scope is not written), `G2` (a scope inside a scope: the depth and the lines kept
  out are as before), `W1` and `W2` (the wrapper of a press whose way down was refused inside
  a scope: the log is the click alone; given again it ends on the bench, the block selected),
  `LG1` and `LG2` (a click, a thing taken in hand, the end inside a scope: the click's line
  and the line of the start that let the selection go; given again nothing is selected and
  Delete takes nothing), `S1` and `S2` (the same click and busy way down in a separate
  schematic window: the click's line stands after that window's own line, issue 2313, and
  before the Delete's; given again).
- Thing 2: `T1` to `T3` (the one tab: the place in front, the log; given again without and
  with a viewer beside), `T4` (a log of before reads as it did), `T5` (a real tab in front:
  the way back and its line stay), `T6` and `T7` (a second tab, the viewer's place in front),
  `T8` (the one tab, `Cancel`), `T9` (a second tab that is not shown, `Cancel`: the place in
  front is the tab the main window shows).

Seen red on the code before, both things before any edit: `Q1` to `Q4`, `B1` to `B4`, `G2`,
`W1`, `T1`, `T2`, `T6` to `T9`. `G1`, `T4` and `T5` are guards and were green; `T3` was green
there because the scripted session itself ended in the viewer's place. `S1` and `S2` were
written after the build and seen red with the one statement of the write taken out again for
one run (with it out, every row of thing 1 but `G1` is red). `W1` (as it reads now), `W2`,
`LG1` and `LG2` were seen red, with a display and without one, on the first cut of this change
(the click written, the word to the wrapper put back, the line of the start kept out), before
the two repairs.
