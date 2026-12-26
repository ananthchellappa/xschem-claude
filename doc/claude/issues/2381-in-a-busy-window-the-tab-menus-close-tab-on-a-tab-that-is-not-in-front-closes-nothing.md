# 2381 — In a busy window the tab menu's `Close tab` on a tab that is not in front closes nothing and says why (it closed the tab IN FRONT, with its unsaved edit); `Edit netlist` there the same

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=5`

Written down on 17 December 2026 as a limit of issue 2344 and as entry 3 of its open list;
older than that issue. **A hand's road**: a form of a command is up in the tab in front (the
property form of a wire), a right click on ANOTHER tab of the tab bar, `Close tab` in its
menu. The tab in front was asked about and closed. Now nothing is closed and one sentence
names the cure. Suite: `tests/headless/test_tab_menu_close_in_a_busy_window_2381.tcl`
(registered, both lists).

## What a user did and saw

Two tabs, `tb.sch` in front and `t2.sch` beside it, each with an unsaved wire. In the tab in
front the wire is selected and its property form is open (`Edit Wire properties`, the key
`q`). The form holds no grab, so the tab bar can be reached. A right click on the tab of
`t2.sch` raises that tab's menu; a click on `Close tab`.

Measured on the code before (26 December 2026, a private display, the right click and the
click made by the X server's own pointer; the form was brought up by `xschem edit_prop` on
the selected wire, which is what the key runs; the sheets are copies in a scratch folder):

- the box asked `tb.sch: UNSAVED data: want to exit?`: the sheet IN FRONT, not the sheet of
  the tab that was asked for;
- `OK`: **the tab of `tb.sch` was closed and its unsaved wire was gone.** The main window
  showed `t2.sch`, still unsaved, and the wire's form was STILL UP, now over a sheet it was
  not opened for. No file was written. The session log got `xschem new_schematic switch .drw
  tb.sch` and `xschem exit force`;
- `Cancel`: nothing was closed and nothing was written; the form stayed;
- after the form was closed, the same right click and `Close tab` asked `t2.sch: UNSAVED
  data: want to exit?`, as it should.

Why: a window that is busy with another command (the form of a command waits in it; a point
of an ASE-L campaign holds it) does not change its tab. The entry (`tab_ctx_cmd`,
`src/xschem.tcl`) asks for a look at its tab and did not notice that the look was not made:
it went on and closed whatever was in front.

`Edit netlist` of the same menu has the same cause. In a window marked busy, on the tab of
`t2.sch`, the editor was started on `tb.spice`, the netlist of the tab in front (in a free
window: `t2.spice`). It writes nothing; the designer reads another sheet's netlist under the
name of the tab they pressed.

## What it does now

1. **`Close tab` on a tab that could not be looked at closes nothing and asks nothing.** One
   sentence says so, whole in the Command window:

   `Close tab of 't2.sch': nothing was closed. This window is busy with another command, so the tab could not be brought up for its close. Let the command under way end (close its dialog, or wait for it), then choose Close tab in the tab's menu again.`

   and short in the status line of the main window, the way out first:

   `NOT closed: let the command under way end, then Close tab again (this window is busy: 't2.sch')`

   Both tabs stand with their unsaved edits, the form stays up over its own sheet, no file
   is written, and no line is written to the session log (as the menu's `Save` writes none
   there, issue 2344). The cure was followed as it is written: the form closed by its
   `Cancel`, the same right click and `Close tab`: the box asks about `t2.sch`; `OK` closes
   that tab, `Cancel` leaves both.
2. **`Edit netlist` on a tab that could not be looked at shows nothing** and says, in the
   Command window:

   `Edit netlist of 't2.sch': no netlist was shown. This window is busy with another command, so the tab could not be brought up for its netlist. Let the command under way end (close its dialog, or wait for it), then choose Edit netlist in the tab's menu again.`

   and in the status line:

   `NOT shown: let the command under way end, then Edit netlist again (this window is busy: 't2.sch')`

The two sentences are one proc, `tab_busy_say`, in the form of the Save's
(`tab_save_busy_say`).

**What is as it was**: `Close tab` in a free window, on the tab in front and on a tab that
is not, with an unsaved edit and without one (the box `<cell>: UNSAVED data: want to exit?`
with `OK` and `Cancel`, issue 2050's kept doors; the lines of the close, issue 2292);
`Close tab` on the tab that IS in front of a busy window (it asks its box as before); the
menu's `Save` in a busy window (issue 2344).

## The menu's other entries in a busy window, on a tab that is not in front

Driven by script on 26 December 2026 on the code before (the window marked busy as a point
of a campaign marks it; what an entry starts outside xschem was noted, not started).

| entry | what it did | now |
|---|---|---|
| `Copy filename` | the asked tab's file name | the same |
| `Open directory` | the asked tab's folder | the same |
| `Open circuit dir. term.` | a terminal in the asked tab's folder (read in the code) | the same |
| `Open sim. dir. term.` | the sentence of issue 2366, no terminal | the same |
| `Edit netlist` | the netlist of the tab in front | nothing shown, the sentence (above) |
| `Open symbol` / `Open schematic`, the view in a tab already | nothing comes in front, nothing is said | the same (Open, 3) |
| `Open symbol` / `Open schematic`, the view in no tab | the tab is made (issue 2344, Limits) | the same |
| `Save` | the sentence of issue 2344, no file | the same |
| `Close tab` | the tab in front was asked about and closed | nothing closed, the sentence (above) |
| `Detach to window` | the asked tab becomes a window | the same |

The menu itself, put up for a SYMBOL's tab while a schematic's tab in front is busy, offers
`Open symbol` and `Edit netlist`, the entries of the kind of the tab in front (free: `Open
schematic`, and no `Edit netlist`). Not changed (Open, 4); `Edit netlist` picked there now
says its sentence.

## Limits

- **`Close tab` on the tab that is in front of a busy window** is not under this rule: it
  asks its own box over the form, as before (issue 2050's open questions; issue 2265,
  Limits).
- **The busy window was a form's and a script's mark.** The hand's road was driven with the
  property form of a wire; the campaign's point was stood in by the mark it puts on its
  window (`xschem wait_mark`). Not driven during a real point of a campaign.
- **Where the sentence is seen**: measured on a private display under openbox at 1920x1080
  and at 1366x768, the main window 1110 pixels wide: the status line's label is in view
  (not under the form, not under the Command window) and holds the short form but for its
  last 2 pixels; the Command window's last line is the whole sentence. In a narrower main
  window the short form is cut at its end, where the tab's name stands; the way out is
  first. Not driven in the layout of a workarea's own start line.
- **With no Command window** (a start with no session log) the status line alone says the
  short form.
- **A window in which a wire or a move is in hand** but no form waits is not busy in this
  sense: the look at the other tab is made and `Close tab` asks about that tab's own sheet,
  as before (driven by script with a wire in hand and with a move in hand, the box answered
  `Cancel`, on the code before and after: the same).
- **Where the look cannot be made for another reason than a busy window** the two entries do
  nothing too and say the same sentence, whose reason is then not the true one. Only a
  script makes such a state: `set tabbed_interface 0` while tabs are open (driven: before,
  `Close tab` on the other tab asked about the tab in front there as well; now nothing is
  asked and nothing is closed). The menu's `Save` says its sentence there in the same way
  (issue 2344).
- **Without a display** there is no tab bar and no tab's menu.

## Open (the user's to decide)

1. CONFIRM. **`Edit netlist` in a busy window shows nothing and says its sentence.** It was
   not named when `Close tab` was asked for; it has the same cause. Options: as built;
   `leave` (it shows the netlist of the tab in front, as before).
2. CONFIRM. **The words** of the two sentences and of their short forms, made after the
   Save's of issue 2344. Options: as built; other words.
3. DECIDE. **`Open symbol` / `Open schematic` where the view is in a tab already**, in a
   busy window: nothing comes in front and nothing is said. Options: `say` (one sentence in
   the same form); `leave` (as now).
4. DECIDE. **The menu of a symbol's tab in a busy window offers the entries of the kind of
   the tab in front.** Options: `own` (the kind is read from the tab's own file where the
   look cannot be made); `leave` (as now).
5. CONFIRM. **A tip-of-the-day question** was added under `A tab's menu`
   (`tab-menu-close-in-a-busy-window`). Options: as built; `none`.

## Tests

`tests/headless/test_tab_menu_close_in_a_busy_window_2381.tcl`, registered on both arms.
Every row is a second xschem with a session log of its own, on the display (the tab bar is
the display's): without a display the rows print a `skip:` line. No sheet of the tree is
saved.

- `H1`, `H1b`, `H2`, `H2b`: the hand's road with a real pointer (the form up, a real right
  click on the other tab, a real click on `Close tab`): both tabs stand, nothing asked, no
  file, the sentence in both places, no line; then the form closed and the same pick in the
  free window, the box answered `OK` (`H1b`) and `Cancel` (`H2b`). Where the display takes
  no real clicks these four print a `skip:` line.
- `S1`: the same by script in a window marked busy, then free; `R1`: that session's log
  given again on a second copy of the files ends as the session ended and writes no file.
- `S2`: a guard, `Close tab` on the tab in front of a busy window asks its box as before.
- `S3`: the busy window in a session with no Command window: the status line alone.
- `N1`: `Edit netlist` on the other tab in a busy window; the menu's `Save` there (issue
  2344) as before; free, `Edit netlist` shows that tab's netlist.
- `C1` to `C4`: guards in a free window: `Close tab` on the tab that is not in front and on
  the tab in front, with an unsaved edit (`Cancel`, then `OK`) and without one.
- `Y`, `Z`: the suite leaves the test home and the X pointer as it found them (every second
  xschem has a home of its own), and nothing of the second xschems is left.

Seen red on the code before: `H1`, `H1b`, `H2`, `S1`, `R1`, `S3`, `N1`. `H2b`, `S2`, `C1`
to `C4`, `Y` and `Z` are guards and were green there.
