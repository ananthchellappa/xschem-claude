# 2344 — the tab menu's `Save` on a tab that is not in front names its tab in the session log, and `Open symbol` / `Open schematic` write the line of the tab they make (the log given again wrote ANOTHER sheet's file)

**STAMP:** `v1 claim=fixed tree=2f2021efd stamped=2026-12-17 fix=taken open=6`

Found on 17 December 2026 beside issue 2328, in the proc that issue edits (`tab_ctx_cmd`,
`src/xschem.tcl`). Older than that issue: the entries were like this before it. **A hand's
road**: a right click on a tab of the tab bar, then an entry of its menu. Three things, one
harm: the session's log, given again, wrote the file of ANOTHER sheet.

1. `Save` on a tab that is not in front wrote its line under another tab's lines.
2. `Open symbol` / `Open schematic` made a tab (or brought one in front) and wrote no line.
3. `Save` on a tab that is not in front, in a window busy with another command, saved the
   tab in front in its place and said nothing.

## What a user did and saw

### 1. `Save` on a tab that is not in front

Two tabs, each with an unsaved edit, one of them in front. A right click on the OTHER tab and
`Save` in its menu. The entry looks at that tab without drawing it, saves, and goes back to the
tab in front: the other tab's file is written, its `*` goes, and the tab in front keeps its
unsaved edit. So far right, and nothing of this is changed.

The session log (the file of replayable lines a session writes) got the save's line, `xschem
save`, and no line of the tab: the line stood under the lines of the tab in front. `xschem
save` saves the tab in front. Given again (Tools > `Replay action log...`), the log wrote the
file of the tab that was in front, **with that tab's unsaved edit**, and left the other tab's
edit unsaved.

Measured on the code before (17 December 2026, by script on a private display, one fresh
xschem per try with a session log of its own; the sheets are copies in a scratch folder):

- the session: `tb.sch` in front with an unsaved wire, `t2.sch` in the other tab with an
  unsaved wire, the tab menu's `Save` on the other tab: `t2.sch` was written. The log's lines
  after the two wires: `xschem save`, alone;
- that log given again on a second copy of the two files: `tb.sch` was written there, `t2.sch`
  was untouched, and the replay ended with `t2.sch` unsaved where the session ended with
  `tb.sch` unsaved;
- with a Waveforms window's place in front before the menu (the pointer was last over that
  window): the same line alone, the same wrong file at the replay; and after the Save the
  viewer's place was in front again, so a wire typed next was refused there.

### 2. `Open symbol` / `Open schematic`

A right click on a tab and `Open symbol` (on a symbol's tab the entry reads `Open schematic`).
The cell's other view opens in a new tab and comes in front; where it is open in a tab
already, that tab comes in front. A wire drawn there and a save: the symbol's file is written.
The session log had no line for that tab: it held the wire and the save as if they were made
in the tab that was in front before the menu. Given again, no tab was opened, the wire was
drawn into the sheet that was in front, **the save wrote THAT sheet's file with a wire never
drawn there**, and the symbol's file was left without the edit.

Measured on the code before (17 December 2026, the same way):

- two tabs, `tb.sch` in front, `Open symbol` on the tab of `t2.sch`, a wire typed, `xschem
  save`: a third tab with `t2.sym` was made and in front, and `t2.sym` was written. The log
  after the tabs' lines: `xschem wire 0 0 70 0`, `xschem save`. Given again on a second copy
  of the files: two tabs, the wire in `tb.sch`, `tb.sch` written, `t2.sym` untouched;
- `Open schematic` on a symbol's tab: the same with `t2.sch`;
- the symbol in a tab already: the entry brought that tab in front and wrote no line; given
  again the wire was drawn in `tb.sch` and `tb.sch` was written.

### 3. `Save` in a window that is busy with another command

A window that is busy with another command (the dialog of a command waits in it; a point of
an ASE-L campaign holds it) does not change its tab. The entry did not notice: it saved
whatever was in front. Measured on the code before, the window marked busy by script (the mark
a point of a campaign puts on its window): `Save` on the other tab wrote `tb.sch`, the tab in
front, took its `*` away and left `t2.sch` unsaved; nothing was said. **A hand reaches the
menu there**: with the window marked busy and no form holding the pointer, a real right click
on the tab raised the menu and a real click pressed `Save` (measured with a real pointer on a
private display, on the code after the change: the sentence below was said and no file was
written); with a toplevel holding a grab the right click raised no menu. It was not driven
during a real point of a campaign, and which of xschem's own forms hold a grab was not
followed.

## What it does now

1. **`Save` writes its tab's own line before the save's line, and the line of the tab that is
   in front again after it** (the `save` arm of `tab_ctx_cmd`; the line is the one a click on
   a tab writes, `xschem new_schematic switch <window> <file>`, by `tab_line_log`). It is what
   issue 2292 gave the same menu's `Close tab`. The log of the session above now reads

       xschem new_schematic switch .x1.drw <...>/t2.sch
       xschem save
       xschem new_schematic switch .drw <...>/tb.sch

   and given again on a second copy of the files it writes the same file, byte for byte what
   the session wrote, leaves the other untouched and ends as the session ended.
   - **On the tab in front** the entry writes the save's line alone, as before.
   - **With a Waveforms window's place in front before the menu**, the main window's own place
     (the tab it shows) is in front after the Save, as after `Close tab` (issue 2328), and the
     line written after the save's is that tab's; no line names the viewer's place. Where the
     saved tab IS the tab the main window shows, its line stands before the save's and no
     second one follows.
   - **A Save that wrote nothing** (a read-only sheet with an unsaved edit says its sentence,
     issue 1950; the Save as form of a sheet never saved, given up) leaves the two lines of
     the tabs in the log. Given again they bring the tab in front and the other one back, and
     change nothing.
2. **`Open symbol` / `Open schematic` write the line of the tab they make or bring in front**
   (the `open` arm of `tab_ctx_cmd`). Where the entry makes a tab, the line is the entry's own
   command, `xschem new_schematic create 1 <file>`, written by `tab_door_log` as the tab bar's
   `+` writes its line since issue 2292: the live line where a tab came of the press, the
   comment `# declined: ...` where none did. Where the view is in a tab already, the line is
   that tab's, as a click on it writes it (`xschem new_schematic switch <window> <file>`);
   none where that tab was in front before. Given again, the log makes the same tabs, draws
   the wire in the same sheet and writes the same file.
3. **`Save` on a tab that could not be looked at saves nothing and says one sentence**
   (`tab_save_busy_say`): in the Command window `Save of '<file>': nothing was saved. This
   window is busy with another command, so the tab could not be brought up for its save. Let
   the command under way end (close its dialog, or wait for it), then choose Save in the tab's
   menu again.`, and short in the status line, the way out first: `NOT saved: let the command
   under way end, then Save again (this window is busy: '<file>')`. No file is written and no
   line of a save stands in the log.

A hand sees no change at the sheet or on disk in 1 and 2: the Command window's pane, which
mirrors the log, shows the lines. In 3 the tab in front is no longer saved in another tab's
place.

## The menu's other entries (what each one's log holds)

Read in `tab_context_menu` and `tab_ctx_cmd`; the entries marked "driven" were run by script on
a private display on 17 December 2026.

| entry | what it does to a tab that is not in front | what the log holds |
|---|---|---|
| `Copy filename` | reads the tab's file name, no look at the tab | nothing (not driven) |
| `Open directory`, `Open circuit dir. term.`, `Open sim. dir. term.` | read the file name or the netlist folder and start a program outside xschem | nothing (not driven: they start a file manager or a terminal) |
| `Edit netlist` | looks at the tab without drawing it, shows its netlist, comes back | nothing; no file is changed (not driven) |
| `Save` | this issue | the tab's line, the save's, the line of the tab in front again (driven) |
| `Close tab` | issues 2292 and 2328 | the tab's line, the close's, the line of the tab in front again (driven there) |
| `Detach to window` | the tab becomes a window; the tab in front stays in front | its own line names its tab, `xschem new_schematic detach <window>`; given again the log ends as the session (driven, rows `D1`, `D2`) |
| `Open symbol` / `Open schematic` | this issue | the line that makes the tab, or the line of the tab that came in front (driven) |

## Limits

- **`Close tab` in a window that is busy with another command closes the tab in front, not
  the tab it was asked for** (older, NOT changed here: what the tab's `Close tab` does is
  left as it is). Measured on 17 December 2026 by script, the window marked busy: `Close tab`
  on the other tab closed the tab of `tb.sch`, the one in front, and `t2.sch` was what was
  left. Which sheet the close's box names where the tab in front is edited was not driven.
  See Open, 3.
  (Since issue 2381 the entry closes nothing there, asks nothing and says its sentence; the
  box named the sheet in front.)
- `Edit netlist` in a busy window shows the netlist of the tab in front (by the code: the
  same refused look); it writes nothing and changes no file. Not changed.
  (Since issue 2381 it shows nothing there and says its sentence.)
- `Edit netlist`, `Copy filename` and the three entries that start a program write nothing and
  change no sheet: left as they are. With a Waveforms window's place in front before the
  menu, `Edit netlist` comes back to that place, as before.
- **Which file "the cell's other view" is**: in a library that keeps a cell's views in
  folders (`<cell>/schematic/<cell>.sch`, `<cell>/symbol/<cell>.sym`) the entry named a file
  that is not there and opened an empty sheet; it opens the other view's own file since
  issue 2346.
- **`Open symbol` / `Open schematic` in four more states**, driven by script on 17 December
  2026 with the log given again, and they hold: a Waveforms window's place in front before
  the menu; a separate schematic window IN FRONT before the menu (one open beside the tabs is
  row `F5`); a full house (the entry says that there is no place, makes no tab and writes no
  line); a busy window (the entry MAKES the tab there, it comes in front and its line is
  written: making a tab is not refused by a busy window, older). No row of the suite holds
  these four.
- **The short form of the busy `Save` on the status line is cut where the window is narrow**:
  at a main window 1000 pixels wide it ends after "(this window is bu": the way out is seen
  whole, the tab's name is not. The Command window shows the whole sentence.
- **With a separate schematic window open beside the tabs the fault of `Save` was not
  there**: the writer of issue 2313 already wrote the tab's line before the save's and the
  window's line after it (measured on the code before, rows `M1`, `M2`). The lines stand once
  each, as before. After the log given again the main window SHOWS the saved tab where the
  session showed the other one; the place in front, the sheets and the files are the same
  (older, the same before this change).
- **`Save` on a tab whose sheet was never saved, and on a tab one level down in a block**:
  driven by script on 17 December 2026 and they hold (the Save as form answered with a name:
  the tab's line, the form's own line `xschem saveas {<name>} schematic`, the line of the tab
  in front, and given again the same file is written from the same tab; the form given up:
  the two lines of the tabs; one level down: the tab's line names the block's sheet and given
  again the block's file is written). No row of the suite holds these three.
- By hand, with wires drawn by the pointer, the file a replay wrote differed from the
  session's in one line, the new wire's property (`{lab=#net1}` against `{}`); with typed
  wires the two files are the same byte for byte (row `A2`). Older; the cause was not
  followed.
- A log written before this change holds the save's line alone, and no line for a tab made by
  `Open symbol` / `Open schematic`, and reads as it did.
- The typed `xschem save`, the key, File > `Save` and the toolbar's Save act on the tab in
  front and were not changed.

## Open (the user's to decide)

1. CONFIRM. **With a Waveforms window's place in front before the menu, the main window's
   place is in front after the Save**, as after `Close tab` (issue 2328). Options: as built;
   `back` (the viewer's place is in front again, with no line of it: the line of the main
   window's tab is then left out too, and a script's next line acts in the viewer).
2. CONFIRM. **A Save that wrote nothing leaves the two lines of the tabs.** Options: as
   built; `none` (no line of a tab where the save wrote none; the entry cannot know that
   before the Save as form is answered, so the save's line would then have to be written by
   the entry itself, after the tab's).
3. DECIDE. **`Close tab` in a busy window closes the tab in front, not the tab asked.**
   Options: `refuse` (it closes nothing and says the sentence `Save` says there);
   `leave` (as now).
   (Built as `refuse` by issue 2381.)
4. CONFIRM. **`Save` in a busy window saves nothing and says its sentence.** Options: as
   built; `wait` (the entry saves once the window is free; not built).
   (Since issue 2381: where the place that is busy is ANOTHER WINDOW than the main one, a
   tab that was detached or a second schematic window with its form up, the sentence above
   said `this window is busy` of a window that was free and its short form stood in the
   other window's status line. There the entry now says what a press on a window's bars
   says, issue 2375: a command is under way in the other window, named by its sheet; the
   short form stands in the main window's status line. Still nothing is saved. Rows `W1`
   and `W2` of `test_tab_menu_close_in_a_busy_window_2381`.)
5. CONFIRM. **The line of `Open symbol` / `Open schematic` is the entry's own command**,
   `xschem new_schematic create 1 <file>` (it asks no `Already open`, as the entry asks
   none). Options: as built; `load` (the line a load into a new tab writes, `xschem
   load_new_window {<file>}`).
6. CONFIRM. **No tip-of-the-day question**: a designer at the sheet sees no change but the
   sentence of a `Save` in a busy window. Options: as built; `ask` (one question under the
   session log's topic).

## Tests

`tests/headless/test_tab_menu_save_names_its_tab_2344.tcl`, registered on both arms. Every row
is a second xschem with a session log of its own, on the display (the tab bar is the
display's): without a display the rows print a `skip:` line. No sheet of the tree is saved:
the sheets are files written into the suite's scratch folder, and a log is given again on a
second copy of them.

- `A1` (the session: the file written, the log), `A2` (the log given again on a second copy:
  the same file, byte for byte; the other untouched; the end as the session's), `A3` (a guard:
  `Save` on the tab in front writes the save's line alone).
- `R1`, `R2` (the other tab read-only with an unsaved edit: no file, the two lines of the
  tabs; given again).
- `V1`, `V2` (a Waveforms window's place in front before the menu: the session, the log; given
  again), `V3` (the viewer's place in front, `Save` on the tab the main window shows).
- `M1`, `M2` (a guard: a separate schematic window in front before the menu; given again).
- `B1` (`Save` on the other tab in a window marked busy: no file, the sentence in the Command
  window and the status line, no line of a save).
- `F1`, `F1R` (`Open symbol` on the tab that is not in front, a wire, a save: the tab, the
  file, the log; given again on a second copy: the same tabs, the same file byte for byte),
  `F2`, `F2R` (`Open schematic` on a symbol's tab), `F3`, `F3R` (the symbol is in a tab
  already: that tab's line), `F4` (a guard: the symbol's tab is in front already: no line),
  `F5`, `F5R` (`Open symbol` with a separate schematic window open beside the tabs: the line
  that makes the tab stands once; given again).
- `D1`, `D2` (a guard: `Detach to window` on a tab that is not in front; given again).

Seen red on the code before each change: `A1`, `A2`, `R1`, `V1`, `V2`, `V3` (the `Save`);
`B1` (the busy window); `F1`, `F1R`, `F2`, `F2R`, `F3`, `F3R`, `F5`, `F5R` (the two `Open`
entries). `A3`, `R2`, `M1`, `M2`, `F4`, `D1` and `D2` are guards and were green.
