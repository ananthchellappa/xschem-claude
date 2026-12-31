# 2381 — In a busy window the tab menu's `Close tab` on a tab that is not in front closes nothing and says why (it closed the tab IN FRONT, with its unsaved edit, or ANOTHER WINDOW); `Edit netlist` and the two `Open` entries there the same

**STAMP:** `v1 claim=fixed tree=5c4b0a0c4 stamped=2026-12-26 fix=taken open=6`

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

**The same fault with a second window.** A third sheet, `t3.sch`, is in a window of its own
(a tab that was detached with the menu's `Detach to window`, or a second schematic window),
with an unsaved wire; the pointer was last on it, its wire is selected and its property form
is open. The main window is free and holds no form. A right click on a tab of the MAIN
window, `Close tab`. Measured on the code before (26 December 2026): the box asked `t3.sch:
UNSAVED data: want to exit?`, the sheet of the OTHER window, for a tab that is not in front
and for the tab in front alike, and `OK` **closed the other window**, with its unsaved wire,
and left its form up (driven with real keys and a real pointer, the box answered `OK`; and
by script with the box answered `Cancel`). `Edit netlist` there looked for the netlist of
the other window's sheet. The cause is the same: the window whose form is up is the current
place and is not left, so no tab of the main window can be looked at from it.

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

3. **`Open symbol` / `Open schematic` where the view is in a tab already, and that tab could
   not be brought in front**, says so (nothing came in front and nothing was said):

   `Open symbol of 't2.sch': nothing was brought in front. This window is busy with another command, so the tab of 't2.sym' could not be brought up. Let the command under way end (close its dialog, or wait for it), then choose Open symbol in the tab's menu again.`

   and in the status line:

   `NOT opened: let the command under way end, then Open symbol again (this window is busy: 't2.sch')`

   `Open schematic` on a symbol's tab says the same with its own label. Nothing else of the
   two entries is changed.
4. **Where the busy place is ANOTHER window** (the second shape above), the entries `Close
   tab`, `Edit netlist`, `Open symbol` / `Open schematic` (the view in a tab already) and
   `Save` (issue 2344) of the main window's tab menu do nothing, on a tab that is not in
   front and on the tab in front alike, and say what a press on a window's toolbar says
   when it could not make its window the current one (issue 2375, `bar_press_refused_say`),
   with the entry and its tab in the place of the button's name. In the Command window:

   `Close tab of 't2.sch': nothing was done. A command is under way in the other window ('t3.sch'), so the window of this press could not be made the current one. Let that command end there (close its dialog, or wait for it), then press again.`

   and short in the status line of the MAIN window, whose tab bar was pressed:

   `Not done (Close tab of 't2.sch'): let the command under way in the other window ('t3.sch') end, then press again`

   The other window's status line gets no line. Nothing is closed, asked, shown, saved or
   brought in front, and no line is written to the session log. When the other window's
   form is closed the short form comes down, and the same pick asks and does what it did.
   (After the first cut of this issue the refusal was already made there, but its short form
   stood in the OTHER window's status line and said `this window is busy`.)
5. **The menu put up for a tab that could not be looked at offers the entries of that tab's
   own kind**, read from its file: a file that ends in `.sym` is a symbol (`Open schematic`,
   no `Edit netlist`), every other one a schematic (`Open symbol`, `Edit netlist`). It
   offered the entries of the kind of the sheet that stayed current.

The sentences of 1 to 3 are one proc, `tab_busy_say`, in the form of the Save's
(`tab_save_busy_say`); where the busy place is another window both procs hand over to
`tab_other_window_say`, which says the sentence of issue 2375.

**What is as it was**: `Close tab` in a free window, on the tab in front and on a tab that
is not, with an unsaved edit and without one (the box `<cell>: UNSAVED data: want to exit?`
with `OK` and `Cancel`, issue 2050's kept doors; the lines of the close, issue 2292);
`Close tab` on the tab that is in front of THE WINDOW THAT IS BUSY (the form is up in that
very tab: the entry asks its box as before); the menu's `Save` in a busy window where the
busy place is the main window (issue 2344: its words and its place). **Where another window
is the busy place, `Close tab` on the tab in front of the free main window is refused like
every other tab's**: before, it asked about the other window's sheet and closed that
window; it could not close its own tab in either state.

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
| `Open symbol` / `Open schematic`, the view in a tab already | nothing comes in front, nothing is said | nothing comes in front, the sentence (above) |
| `Open symbol` / `Open schematic`, the view in no tab | the tab is made (issue 2344, Limits) | the same |
| `Save` | the sentence of issue 2344, no file | the same |
| `Close tab` | the tab in front was asked about and closed | nothing closed, the sentence (above) |
| `Detach to window` | the asked tab becomes a window | the same |

The menu itself, put up for a SYMBOL's tab while a schematic's tab in front is busy, offered
`Open symbol` and `Edit netlist`, the entries of the kind of the tab in front (free: `Open
schematic`, and no `Edit netlist`). Now it offers the entries of the tab's own kind (above).

## Limits

- **`Close tab` on the tab that is in front of a busy window** is not under this rule: it
  asks its own box over the form, as before (issue 2050's open questions; issue 2265,
  Limits).
  (Since issue 2449 it is refused there too, and row `S2` holds that.)
- **The forms that do not mark their window busy**: the Create Instance form, the Add Wire
  Label form and the options form that F3 brings (`Wire options`). With one of them up the
  look at the other tab is made, and `Close tab` on a tab that is not in front asks about
  that tab's own sheet and closes it, as before (driven with real keys on the code before
  and after: the same). The forms that do mark it, each driven: the property form (the key
  `q`, and the typed `xschem edit_prop`), Insert text, Find, the box `Ask Save` of an Open
  over a changed sheet.
- **The second window** was a tab detached to a window and a window made by `xschem
  new_schematic create_window`, each with the property form of its wire up. With the second
  window free and the main window current the entries are as they were. A Waveforms window
  as the busy place was not driven (the sentence then names `the Waveforms window`, by the
  code of issue 2375).
- **The kind of a tab that could not be looked at is read from its file's name alone**: a
  symbol kept under another extension than `.sym` is offered a schematic's entries there.
  The entries that hang on more than the kind are as they were: `Open sim. dir. term.`
  opens nothing and says so (issue 2366), and with `search_schematic` at 1 the other view
  is found from the tab's own file, not from the cell's name.
- **`Open symbol` / `Open schematic` where the view is in NO tab** makes a new tab in a busy
  window, which comes in front while the other sheet's form stays up (issue 2344's Limits).
  Not changed.
  (Since issue 2449 no tab is made there and the entry says its sentence.)
- **The busy window was a form's and a script's mark.** The hand's road was driven with the
  property form of a wire; the campaign's point was stood in by the mark it puts on its
  window (`xschem wait_mark`). Not driven during a real point of a campaign.
- **Where the sentence is seen**: measured on a private display under openbox at 1920x1080
  and at 1366x768, the main window 1110 pixels wide: the status line's label is in view
  (not under the form, not under the Command window) and holds the short form but for its
  last 2 pixels; the Command window's last line is the whole sentence. In a narrower main
  window the short form is cut at its end, where the tab's name stands; the way out is
  first. Not driven in the layout of a workarea's own start line.
  **The short form where another window is busy** is longer than the label: it names WHAT
  was refused first, the entry and its tab, and then the way out, so that the part in view
  holds both names. Measured at 1366x768, the main window at the 1110 pixels it comes up
  with, the label 677 pixels wide, with a cell's real names: `Not done (Close tab of
  'bandgap_core.sch'): let the command under way in the other window ('tb_bandgap.sch') end,
  then press again` needs 946 pixels and is shown up to `... in the other window ('t`, 93
  of its 130 characters; of `Edit netlist`, `Save` and `Close tab of 'a.sch'` 95, 92 and 93
  characters are shown, each with its entry and its tab. The words that are cut are the end
  of the other window's sheet name and `end, then press again`; the Command window has the
  whole sentence. (With the way out first, as issue 2375 wrote the line, the part in view
  was the same for every entry and named neither the entry nor its tab.)
- **With no Command window** (a start with no session log) the status line alone says the
  short form.
- **A window in which a wire or a move is in hand** but no form waits is not busy in this
  sense: the look at the other tab is made and `Close tab` asks about that tab's own sheet,
  as before (driven by script with a wire in hand and with a move in hand, the box answered
  `Cancel`, on the code before and after: the same).
- **Where the look cannot be made for another reason than a busy window** the entries do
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
3. CONFIRM. **`Open symbol` / `Open schematic` where the view is in a tab already says its
   sentence** where that tab could not be brought in front, also when the menu is the one
   of the tab in front. Options: as built; `leave` (nothing is said, as before).
4. CONFIRM. **The menu of a tab that could not be looked at offers the entries of the tab's
   own kind**, read from its file's name. Options: as built; `leave` (the kind of the sheet
   that stayed current, as before).
5. CONFIRM. **A tip-of-the-day question** was added under `A tab's menu`
   (`tab-menu-close-in-a-busy-window`). Options: as built; `none`.
6. CONFIRM. **Where another window is the busy place, the words and the place are those of
   issue 2375's sentence**, for `Close tab`, `Edit netlist`, the two `Open` entries and the
   menu's `Save` of issue 2344 (whose own words stood there before, in the other window's
   status line). Options: as built; `own` (each entry keeps words of its own there).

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
- `S2`: `Close tab` on the tab in front of a busy window is refused as well (issue 2449; it was a
  guard of the box it asked before).
- `S3`: the busy window in a session with no Command window: the status line alone.
- `N1`: `Edit netlist` on the other tab in a busy window; the menu's `Save` there (issue
  2344) as before; free, `Edit netlist` shows that tab's netlist.
- `W1`, `W1b` (a tab detached to a window) and `W2`, `W2b` (a second schematic window): the
  other window current with the property form of its wire up, the main window free; `Close
  tab`, `Edit netlist`, `Save`, `Open symbol` on a tab of the main window and `Close tab` on
  its tab in front: nothing done, the sentence once in the Command window, the short form
  in the MAIN window's status line and none in the other window's, no line; then the form
  closed: the short form has come down and the same `Close tab` asks about its own tab.
- `W3`: the same state with ANOTHER tab in front of the main window (`t2.sch`); `Close tab`
  and `Save` on the first tab and `Close tab` on the tab in front: the short form stands in
  the status line the main window shows.
- `O1`: `Open symbol` where the symbol is in a tab already, in a busy window: the sentence;
  free, the symbol's tab comes in front with its line.
- `K1`: the menus of a schematic's tab and of a symbol's tab in a free window and in a busy
  one are the same; `Open schematic` picked on the symbol's tab there says its sentence;
  the mirror, a symbol's tab in front and busy.
- `K2`: a guard in a free window: a symbol kept under a name that does not end in `.sym`
  (`t4.sym.orig`) is offered a symbol's entries, the kind being what the look at the tab
  reads; the file's name decides only where the look could not be made.
- `C1` to `C4`: guards in a free window: `Close tab` on the tab that is not in front and on
  the tab in front, with an unsaved edit (`Cancel`, then `OK`) and without one.
- `Y`, `Z`: the suite leaves the test home and the X pointer as it found them (every second
  xschem has a home of its own), and nothing of the second xschems is left.

The rows that read a sentence in the Command window give it whole, with the name of its
tab, and count it: said once is 1.

Seen red on the code before: `H1`, `H1b`, `H2`, `S1`, `R1`, `S3`, `N1`, `W1`, `W2`, `O1`,
`K1`, `W3`. `H2b`, `S2`, `W1b`, `W2b`, `K2`, `C1` to `C4`, `Y` and `Z` are guards and were
green there.
