# 2068 — ASE-L: the run key's two other refusals bring the Command window forward and leave the keyboard on the sheet

**STAMP:** `v1 claim=fixed tree=70c93099c stamped=2026-12-09 fix=taken open=3`

Item R of the tenth round of the batch `doc/claude/left_1915_batch/`: two cards of the batch's
decision page, answered by the user on 2026-12-08
(`run-key-refused-during-a-run-can-still-leave-the-keyboard-on-the-command-window`, option
`same`, and `editor-is-busy-sentence-of-the-run-key-shows-nothing-on-the-screen`, option
`front`; first written down in issue 2013, Limits and Open 4 and 6). Receipt:
`doc/claude/left_1915_batch/receipts/R10-R-fix.md`. Suite:
`tests/headless/test_ase_run_key_refused_keyboard_2068.tcl`.

## What a designer did and saw

**A run under way, the run key pressed on the sheet once more** (Ctrl+Alt+Shift+R, or Tools >
`Netlist and Run (ASE-L)` of the schematic window). The key is refused and the Command window
comes forward with

> ase: a simulation is already running for bench_ase.raw; stop it first (Simulation > Stop)

After it the keyboard was on the Command window: the next key meant for the sheet landed
there. Measured on the code before this issue, off screen under the window manager openbox:
of ten presses with nothing clicked between, one or two were answered; a press left the
keyboard on the Command window, and those that followed were answered by nothing (row R1 of
the suite).

**The editor in the middle of something, Tools > `Netlist and Run (ASE-L)` asked.** The entry
answers

> ase: the editor is busy; Netlist and Run was not started. Press the key again.

in the Command window alone. With that window under the sheet nothing on the screen answered
(rows B1 and B1m).

## What it does now

Both refusals bring the Command window in front of the sheet the way issue 2013 built for the
key refused with the session window minimized (`ase::ui::ciw_front`): a plain raise that is
given a short wait to show, and, only where the window has to be shown anew (the user closed
or minimized it; a display that ignores a raise), the second showing with the keyboard given
back to the sheet a moment later. The keyboard stays on the sheet.

Measured off screen under openbox, at 1920x1080 and at 1366x768: ten presses of the key during
a run with nothing clicked between: ten refused in the Command window, the Command window in
front of the sheet after ten, the keyboard on the sheet after ten; the run went on. The same
with the session window minimized, with a Command window closed by the user (it is on the
screen again, in front; the keyboard is back on the sheet), and with the plain raise stood in
for as ignored. The `editor is busy` sentence: said once, the Command window in front of the
sheet, the keyboard on the sheet, with the session window in view and minimized; the cure as
the sentence names it (the editor idle again, the key pressed again with nothing clicked): the
key is taken and the run starts.

The other doors that brought the Command window forward the older way take the same way, so
the keyboard stays in the window that was pressed in (row R5: before, it went to the Command
window in most presses): an entry of the session window asked while a run of
the session is under way (`Netlist and Run`, `Run`, `Export for Optimizer…`, Netlist >
`Recreate`), `Run Campaign` and `Re-run Point` pressed during a run, and the menu entry Tools >
`Netlist and Run (ASE-L)` of a schematic window asked under a campaign.

- While a box holds the pointer and the keys (it asks something) nothing is brought forward;
  the sentence is in the Command window all the same. The boxes that ask without holding them
  stay above the Command window: `A campaign is running` and `A simulation is running` at a
  close, and a session's own box (`Delete 1 saved result?` and the like: issue 2069), which
  stood hidden under the Command window where its dialog stands in that window's place.
- With no display, and in a session started with no Command window, nothing is done.
- The refusal with the session window minimized (issue 2013) is as it was: it is the same code.

**Where this issue meets the tab in front (issues 2078 to 2081; the join of the tenth round).**

- After each of the three refusals (a run under way, `the editor is busy`, the run's own check
  with the session window minimized) the keyboard is on the sheet and NOT in a box of the
  session that the raise put back above the Command window: a Return typed then runs nothing,
  and the box stays up, unanswered. The same where the Command window had to be shown a
  second time (rows J1 to J3 of `tests/headless/test_ase_run_key_refused_keyboard_2068.tcl`).
- With two tabs, the refusal asked in the tab that is not the bench's leaves that tab in view,
  the keyboard on its sheet, neither tab marked busy, and each tab's status line its own (rows
  J4, J5). The end of a run that was started from the bench's tab, with the other tab in
  front, moves no window and no keyboard; a box that was up stays up, unanswered (row J6).
- **Changed at the join**: Tools > `Netlist and Run (ASE-L)` and Tools > `Show in Signal
  Browser` of a schematic window with tabs are asked of the tab in FRONT, as the run key is
  and as every other menu of the main window is (`ase::menu_win`, `src/ase.tcl`; issue 1720's
  rule). Before, both went to the window's first tab: it came in front, and the run was
  asked of (with no run under way: started for) the first tab's bench, and the first tab's
  browser came up, while another tab was being looked at (rows J7, J8). In a tab whose sheet
  has no session the entry now says what the key says there (`... is not under a registered
  library`, or the `no ASE-L session` line).

## Limits

- The user's own X server was not measured (nothing may be started there). If it ignores a
  plain raise, as an earlier note in the code records, each such press stands for a quarter
  of a second at most, the Command window is shown anew and the keyboard is given back to
  the sheet about a twentieth of a second later, at most three times. That way back is
  measured under openbox only. It needs a look on the user's screen.
- A Command window that the user minimized, or closed with its corner, opens again by itself
  at such a refusal, in front (as for issue 2013).
- The way back of the keyboard looks for about a second and a half and only takes the
  keyboard from the Command window: a click into the Command window in that moment can be
  undone.
- The run KEY itself is not taken by an editor that is busy when the key is pressed (the key
  table skips it): then nothing is said at all, as before. So the key says nothing in three
  states: the editor busy, a campaign under way, a point being run again (measured with a real
  campaign and a real Re-run Point: the key adds no line and brings nothing forward, before and
  after this issue). The sentences of those states come from the menu entry Tools > `Netlist
  and Run (ASE-L)`, and from a key whose editor became busy between the press and its
  handling.
- What makes the editor busy, and for how long, is not this issue's (issue 2078).
- The Command window comes above a Tip of the day that is still up, where the two overlap
  (as for issue 2013).
- The rows of the join are measured under openbox, which gives the keyboard to no window at
  a raise. A window manager that gives the keyboard to a window it raises would put it in the
  box that `ase::ui::ciw_front` puts back above the Command window, with the keyboard on its
  `OK`: the user's own X server was not measured (Open 1's look covers it: after the refused
  key with a box of the session up, is the keyboard on the sheet?).

## Open

1. The look on the user's own screen: after the run key pressed during a run, is the keyboard
   on the sheet (the next key is taken by the sheet)?
   And with a box of the session up (Results > `Delete…`, `Delete`, then a click on the
   sheet and the key): is the keyboard still on the sheet, and not in the box that came back
   above the Command window (the join of the tenth round)?
2. Whether the run key pressed while the editor is busy (so also under a campaign and under
   Re-run Point) should be answered at all (today the key is skipped without a word; only the
   menu entry says the sentence).
3. Whether a Command window the user minimized or closed should stay as it was left at these
   refusals too (issue 2013, Open 2).
