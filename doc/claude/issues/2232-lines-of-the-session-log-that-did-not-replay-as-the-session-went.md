# 2232 — Lines of the session log that did not replay as the session went: a Quit's save names its tab, a tab's line stops a replay where its tab is not open, a close writes what the session closed, a typed line keeps its first commands

**STAMP:** `v1 claim=fixed tree=971122bfe stamped=2026-12-14 fix=taken open=5`

Item R, part 2, of the second batch of the twelfth round of the batch
`doc/claude/left_1915_batch/`: the card
`older-the-session-log-three-doors-whose-lines-do-not-replay-as-the-session-went` (card N27
of the first batch's open cards), answered `build` under the user's words of 2026-12-10,
"just go with your recommendation for all", and what the readers of issues 2192 and 2231
handed to it. First written down in issue 2171 (Limits; Open 7 to 9), in issue 2192 (Open 4,
5 and 7) and in issue 2231 (Open 4). Receipt:
`doc/claude/left_1915_batch/receipts/R12-R-fix.md`, part 2.

## What a user did and saw

A session started with `--logdir` writes what was done into its log, and Tools > `Replay
action log...` gives a log again. These lines did not do, given again in a fresh xschem, what
the session had done:

1. **A Quit that saved a sheet.** Three tabs with an edit in each, the bench's tab in front;
   File > `Quit Xschem`; `No` for the bench, `Yes` for the second tab, `Cancel` for the
   third. The second tab's file was written. The log held a bare `xschem save` and `#
   declined: quit_xschem`. Given again, that `xschem save` saved the tab in front THERE: the
   bench's file was written, with the edit the session had answered `No` for, and the second
   tab's sheet was not saved. Nothing was asked or said. Where the `Yes` met a file that
   could not be written, the log held the same live `xschem save`, and the replay saved
   wherever it could.
2. **A tab's line whose tab is not open.** A click on a tab writes `xschem new_schematic
   switch .x1.drw`. Given again where no tab of that name is open, the line said nothing and
   every line after it landed on the tab in front.
3. **The block's tab closed without a word.** The bench edited; the block opened in a new
   tab (File > `Open selected schematic in new window`); that tab closed with File > `Close
   schematic` or Ctrl-w: no question, because the edits are the bench tab's. The log held
   `xschem go_back 0` and `xschem new_schematic destroy .x1.drw`. Given again, the destroy
   line asked `UNSAVED data: want to exit?`.
4. **The first of two tabs closed.** File > `Close schematic` (or Ctrl-w) on the main
   window's own sheet with a second tab open wrote `xschem new_schematic destroy .x1.drw`:
   the name of the place that went after the other sheet had been taken into the main
   window. Given again, that line closed nothing and said nothing (the bench stayed, with
   the edits the session had dropped).
5. **A typed line of two commands whose second was stopped.** `xschem wire 600 -300 700
   -300 ; xschem load` typed in the Command window, `save file?` answered `Cancel`: the wire
   was on the sheet, the log held `# declined: xschem load` alone. Given again: no wire.
   The same with `; xschem clear schematic`.
6. **A `Yes` at `save file?` whose save was in no line.** File > `Clear Schematic` on an
   edited bench, `Yes`: the log held `xschem clear schematic` alone; given again the door
   asked `save file?` again, where the session had answered it. The way up (Ctrl-e) from an
   edited block, `Yes`: `xschem go_back` alone; given again the way up asked its question
   again. `xschem wire ... ; xschem load` typed, `Yes`, a file chosen: `xschem load
   {<file>}` alone; given again no wire was drawn and the bench's file, which the session
   had written with the wire, was not written. `xschem load -inplace {<file>}` typed over
   the edited bench, `Yes`: the typed line alone; given again the load went over the edit,
   nothing was asked, and the edit the session had saved stood in an autosave file.

7. **A tab's line in an xschem whose tab of that name holds another sheet** (found by the
   second reader of this issue's first cut). The Quit's log given to an xschem that already
   held a tab `.x1.drw` with another sheet, edited: the save after the tab's line wrote
   THAT sheet's file, with that session's own unsaved edit; the sheet is in no line of the
   log. Nothing was asked or said.
8. **`xschem new_schematic switch` typed with no window name** ended xschem with signal 11
   (older): every unsaved sheet was lost on a typed slip.

## What it does now

1. **A line that a Quit writes in a tab it brought in front names that tab and its sheet.**
   Quit makes each tab or window the current one in turn, to ask about it and to carry the
   answers out. Before a line written there (the save of a `Yes`, a way up of the walk) the
   log now holds that tab's own line, with the file of the sheet the tab showed; and where
   the Quit ends nothing, the tab that is in front then is written the same way. The road
   above writes

        xschem new_schematic switch .x1.drw /home/me/work/t2.sch
        xschem save
        xschem new_schematic switch .drw /home/me/work/tb.sch
        # declined: quit_xschem

   and given again it saves the second tab's sheet, leaves the bench's file as it was and
   ends on the bench's tab. A `Yes` in the tab Quit was pressed in writes the bare `xschem
   save`, as before. A click on a tab and the tab keys write the same line, with the sheet
   (it was the tab's name alone, issue 2171). One proc writes it (`tab_line_log`, for
   `tab_by_hand` and `quit_save_window`; `hierarchy_ask`, `hierarchy_carry_saves`,
   `hierarchy_carry_drops`, `quit_xschem` in `src/xschem.tcl`).
2. **A save whose write failed is a comment**, `# failed: xschem save`, at the command
   `xschem save` (File > Save, the toolbar, a `Yes` of Quit and of a tab's close) and at the
   key Ctrl-s: no live line, so the log given again does not write a file the session left
   as it was (the `save` branch of the dispatcher, `src/scheduler.c`; the Ctrl-s branch of
   `handle_key_press()`, `src/callback.c`).
3. **A tab's line that does not find its tab, or finds another sheet in it, stops the
   replay.** While Tools > `Replay action log...` runs a file, a line `xschem new_schematic
   switch <window> [<file>]` of that file whose window is not open, or whose window holds
   another sheet than the line's file, changes nothing and stops the replay; the Command
   window says one of

        # replay STOPPED in {<the log>}: xschem new_schematic switch .x7.drw: no tab or window of that name is open here, so the lines after this one would land on another sheet. Nothing was changed by this line. Open the tabs as the session that wrote the log had them, then give the log again.
        # replay STOPPED in {<the log>}: xschem new_schematic switch .x1.drw: the tab of that name holds /home/me/work/oth.sch here, and held /home/me/work/t2.sch in the session that wrote the log, so the lines after this one would be carried out on another sheet. Nothing was changed by this line. Open the tabs as the session that wrote the log had them, then give the log again.

   So the save that follows a Quit's line is not carried out on a sheet that is in no line
   of the log (measured before this: it wrote that sheet's file, with that session's own
   unsaved edit). The proof is of the sheet's identity alone: what the xschem that is given
   the log holds unsaved is not asked about and is no reason to stop. The same without a
   display. A line whose tab is open with that sheet, a line with no file (a log written
   before), the command typed or run by a script, and `previous` are as they were (the
   `new_schematic` branch of the dispatcher).
   **A tab whose sheet was never saved** has no file, and so no path to prove: it is named
   after the folder xschem was started in and a running number. Its line carries that
   untitled name, and the replay compares only that the tab it finds shows an untitled
   sheet too, whatever its folder and number; a tab that shows a sheet with a file stops
   the replay as above (rows `R2232-L2`, `L3`; the line stopped every replay in an xschem
   started in another folder).
   **Every writer of a tab's line carries the sheet**: a click on a tab and the tab keys, a
   Quit, and the Cadence-style Ctrl-e hop to the parent window (`cadence::focus_window`,
   `utils/cadence_nav.tcl`, writes through `tab_line_log`; row `R2232-L1`). The hop wrote
   the bare line, and given to an xschem whose tab of that name held another sheet, the
   save after it wrote that sheet's file.
4. **The block's tab closed without a word writes the line that lets a replay's tab let
   go.** Before its `xschem go_back 0` lines the silent close writes `xschem backup
   carried_release above`, the command a close that asks runs before its own walk. Given
   again, the tab gives up its record of the bench's edits (no file is touched), the way up
   shows the bench as its file has it, and the destroy line asks nothing: the replay ends
   on the bench with its edit, one tab (`carried_levels_release()`,
   `carried_levels_release_wide()`, `src/save.c`).
5. **The close of the main window's own sheet writes the command that was given.** With
   another tab or window open, the line is `xschem exit force` only where the sheet held
   unsaved work when the close took it and the discard was answered (the box answered `OK`;
   Ctrl-w answered `No`), and the bare `xschem exit` where the sheet held nothing unsaved
   (File > `Close schematic` and Ctrl-w alike); the line that named the place that went is
   not written. Given again, either closes the sheet in front, as the session did. With
   separate windows (the tabs off) a click into a window writes no line, so the close of
   the main window's sheet writes the window's own line, with its sheet, before its own
   (the `exit` branch of the dispatcher, both arms).
6. **A typed line of several commands keeps the commands typed before a door that writes
   a line of its own**, where the place of that door in the line is certain. `xschem wire
   600 -300 700 -300 ; xschem load` answered `Cancel` writes `xschem wire 600 -300 700
   -300` and then `# declined: xschem load`; answered `Yes` it writes the wire's line,
   `xschem save`, and the open's line where a file was chosen. The place is certain where
   Tcl itself reports the door as the command under way, that text is one of the line's
   commands, and it stands in the typed line once. Where it is not (the door named more
   than once, or inside a substitution, `if`, `catch`, `eval`, `source`, a variable or a
   proc) nothing of the line is written live: the door's comment alone, as before this
   issue (`door_typed_first` in `src/xschem.tcl`; `door_stop_log()`, `ask_new_file()`,
   `go_back()` in `src/actions.c`).
   **One rule for a door GIVEN UP inside such a line**, at its question (`save file?`, the
   question about the bench above a block) and at its form (the Load form left, the Save as
   form left, a door refused, a Quit answered `Cancel`): the commands typed before it stay
   live, the door is its comment, and NOTHING of the line is live from that door onward.
   `xschem load ; xschem wire ... ; xschem clear schematic` with the Load form left and
   `Cancel` at the clear is two comments (row `R2232-L8`; the first door was written live,
   and given again it put the Load form up); `xschem wire ... ; xschem load` answered
   `Cancel` at the question about the bench above is the wire's line and `# declined: xschem
   load` (rows `R2232-A13`, `A14`; it was the line whole and live at the open, one comment
   of the whole line at the clear). A line of ONE command that is not the door itself (a
   `source`, a proc that calls the door) stays whole and live, as it was (issue 2171)
   (`door_stop_log()`; `door_press_declined` in `src/xschem.tcl`).
7. **The save of a `Yes` has its own line at more doors**: File > `Clear Schematic`
   (`xschem save`, then `xschem clear schematic`), the way up (`xschem save`, then `xschem
   go_back`), `xschem load -inplace {<file>}` typed alone (`xschem save`, then the typed
   line), and a typed line of several commands whose door is `xschem clear schematic`,
   `xschem load -inplace {<file>}` or `xschem load {<file>}` (the commands before it,
   `xschem save`, the door's own command: `door_typed_own`). Only where the file was
   written under the sheet's own name, as at File > `Open` (issue 2192): not after `No`,
   not for a read-only sheet, not for a sheet never saved (its Save as form writes its own
   line). File > `Clear Schematic` inside a block with the bench above edited, `Yes` and
   `Yes`: the door's own line now follows the lines of its walk (`xschem save`, `xschem
   go_back 0`, `xschem save`, `xschem clear schematic`); the log ended on the walk, and
   given again on the bench (`clear_schematic()`, `go_back()` in `src/actions.c`; the
   `load` branch of the dispatcher).
   In a typed line of several commands the door's own command stands AFTER the lines of
   its walk above a block (`xschem wire ... ; xschem clear schematic` one level down, `Yes`
   and `Yes`: the wire, `xschem save`, `xschem go_back 0`, `xschem save`, `xschem clear
   schematic`; row `R2232-L4`; written before the walk, the log given again cleared the
   window before the bench was saved, and the bench's file was not written). And the
   commands typed AFTER such a door are each a line of their own after the door's
   (`xschem wire A ; xschem load -inplace {<file>} ; xschem wire B`: wire A, `xschem save`,
   the load, wire B; rows `R2232-L5`, `L6`): the Command window writes them when the line
   has run, where they wrote nothing themselves (`ciw_log_outcome`, `src/ciw.tcl`).
8. **`xschem new_schematic switch` typed with no window name answers an error.** It ended
   xschem with signal 11 (older; a typed slip lost every unsaved sheet), and so did the
   same command with an EMPTY name (`xschem new_schematic switch {}`: what a script's
   `switch $w` hands over when `$w` is empty) and the older twin `xschem switch {}`.
   `switch`, `switch_no_tcl_ctx`, `destroy` and `detach` with no further word, or with an
   empty one, now answer `xschem
   new_schematic <word>: the name of a tab or window is needed after it (xschem tab_list
   shows the names). Nothing was changed.` (the `new_schematic` branch of the dispatcher);
   `xschem switch {}` answers `1`, its word for "no switch was done" (row `R2232-U5`).

No box, no question and no answer of any door changed. The sentences that are new: the two
of point 3 and the one of point 8. What a designer sees in the Command window, which echoes
the log: the lines above where the older ones stood.

## Limits

- **A build without this issue reads the tab's longer line as the short one.** Measured on
  the code before this part and on the code before the batch: `xschem new_schematic switch
  .x1.drw <file>` answers as the line without the file, by hand and at a replay; it does
  not raise, and it proves nothing. A log written by this build, given to such a build,
  saves the tab of that name whatever it holds. For a port: the proof lives in the
  `new_schematic` branch.
- A log written before this issue has no file on its tab lines: the replay finds the tab by
  its name alone, as before.
- For a sheet that has a file the proof compares the file's full name. A log given again
  where the sheets stand in another folder stops at the first tab's line, and the cure
  the sentence names ("open the tabs as the session ... had them") cannot be followed
  there: put the sheets where the log names them, or change the folder in the log's own
  lines (its other lines that name a file would not find it either). A sheet never saved
  is not compared by its folder (point 3).
- **The tab bar's `+` writes no line** (older; met in the user's form by the closing
  read). A session that made its tabs with `+` and then File > `Open` does not replay:
  the log has no line for either `+`, and the replay stops at the first tab's line
  (nothing is written; on the code before this issue the same log wrote two files with
  content the session never gave them). A tab made by `xschem new_schematic create {}
  <file>` typed in the Command window is a line. A card for the next batch.
- **The tab menu's `Close tab` on a tab that is NOT in front** (older) writes `xschem
  new_schematic destroy <window>` after the line of the tab in front; given again that
  line closes nothing, and an edit the session discarded there stays, unsaved. A card for
  the next batch.
- **`xschem load -inplace {<file>}` typed alone one level down, the bench above edited,
  `Yes`** (older): the log holds the walk (`xschem go_back 0`, `xschem save`) and not the
  load; `No`: the way up alone; Ctrl+Shift+N, `Yes`: the walk and no door. Given again
  each ends on the bench. A card for the next batch.
- Row `S6` of `test_selflog_grep_guard` reads the text of the sources: it names the one
  proc that writes a tab's line, and does not see a writer whose line is built in a
  variable on one line and written on the next, a line continued with a backslash, or a
  word of the line held in a variable.
- While a form of a Quit is up (`Save State` holds no grab) a click on another tab writes
  its own line; the Quit then brings its own tab back in front without a line. A log of
  that session given again ends on the tab that was clicked. Not driven.
- A Quit that goes through writes its lines and then the quit line. Given again through
  the door, the quit line asks as File > `Quit Xschem` does (issue 2169).
- `xschem exit force` given again closes the sheet in front and leaves the autosave file
  that the replay's own edit wrote beside the cell: the session's answer had removed its
  own. The next open of that cell offers those edits (rows `R2232-S1` and `R2232-S3` pin
  it). Open 2.
- **The close's line in an xschem with fewer tabs than the session had.** The session
  closed ONE of two sheets; the line given to an xschem with one tab (measured by the
  second reader): `xschem exit`, the sheet saved: the sheet is cleared (`untitled.sch`),
  with a display and with none. `xschem exit`, the sheet edited before the replay: one
  box, then cleared; with no display cleared with no word, the autosave file kept (issue
  2173). `xschem exit force`, the sheet edited before the replay: with a display refused
  with one sentence (issue 2229); with no display cleared with no word and the autosave
  file gone (item RA's rule for no display: the line runs as written). xschem stays open
  in every case: without `closewindow` the line never ends the process. Fewer tabs come
  from a tab's MAKING that did not happen and did not stop the replay. Measured at the
  door's replay: `xschem new_schematic create {} <file>`, `xschem load_new_window <file>`
  and `xschem load -gui <file>` whose file is already open in a tab ask `Already open`;
  answered `Cancel` each makes no tab, answers 1, and the replay goes on (`create` brings
  the tab that shows the file in front, the other two leave the front as it was);
  `open_sub_schematic` of an instance that is not there makes no tab and goes on. A file
  that is not there still gets its tab. Open 8.
- A tab that is NOT the main window's own sheet (the second tab, a separate window),
  edited, closed with File > `Close schematic` answered `OK`, still writes `xschem
  new_schematic destroy <window>`, and that line asks its box again when the log is given
  again (measured by both readers: one box). Open 3.
- (CURED BY ISSUE 2313 on 2026-12-17: the line of work that follows a change of the window
  in front, whoever made the change, is preceded by that window's line; the close of a
  window and a way up of a close are such lines. What is left is in issue 2313's Limits.
  The text below is what was measured before.) With separate windows a click into another window writes no
  line (issue 2171's Limit): an EDIT typed after such a click lands, at a replay, in the
  window the replay has in front. Only the close of the main window's sheet names its window (point 5). The same
  holds after a close: which window is in front after it is in no line, so the lines after
  the close land, at a replay, in the window the replay has in front then, and an `xschem
  save` there writes THAT window's file (measured on 2026-12-14 with three windows
  `tb.sch`, `t2.sch`, `t3.sch`, the middle one closed, then a wire and a save: the session
  wrote `tb.sch`; the replay wrote `t3.sch`, 140 bytes for 119, and left `tb.sch`).
  A WAY UP is such a line too: a window one level down that is closed with Ctrl-w writes
  `xschem go_back 0` with no line of its window before it, and given again the way up
  itself is carried out in the window the replay has in front (measured on 2026-12-14, two
  windows, each one level down, the first closed with Ctrl-w, then a wire and a save: the
  way up went up in the OTHER window and the save wrote that window's bench, 179 bytes for
  158, where the session wrote the main window's sheet, 140). With tabs the tab's own line
  stands before the way up and before the save of the close's question (issue 2292).
- The tab's line stops only a replay of the door (Tools > `Replay action log...`, and
  `replay_action_log <file>` typed by hand). A log given to `source`, or to
  `replay_action_log` by a script, runs as it did. A stop inside a file that a line of
  another file gives to the door does not stop the outer file (item RA's door).
- **A typed line of several commands, what is still lost**:
  the commands AFTER a door that was given up (point 6's rule: `xschem load ; xschem wire
  ...`: the wire is on the sheet and in no line); the commands after a door that went on
  and writes its own line itself, `xschem load` through its form and `xschem go_back`
  (`xschem wire A ; xschem load ; xschem wire B`, `Yes`, a file chosen: wire A, `xschem
  save`, the open's line; wire B is in no line, the files are the session's; row
  `R2232-L7`); the commands after a door answered `Yes` where one of them wrote a line
  itself or met a question that was given up (nothing more is written for the others);
  every command of a line whose
  door is named more than once (`xschem wire ... ; xschem load ; xschem load`: comments
  alone, rows `R2232-F5` to `F7`); every command of a line whose door stands inside a
  substitution (`set r [xschem load]`), inside `if {1} {...}`, inside `eval {...}` or
  inside a proc that calls it; and a typed line one of whose commands writes its own line
  (`xschem delete`): that line is in the log, the commands that write none are not.
- At the two doors that ask about the bench above a block (File > `Open` and File > `Clear
  Schematic` inside a block) `Cancel` there follows point 6's one rule, at the menu's
  entry, the key and the typed line (issue 2192). At File > `Clear Schematic` inside a block answered `Yes`
  and `Yes` (the second reader's case `b1`) this issue writes two lines that the code
  before did not: the `xschem save` of
  the block's file (the session wrote that file; the log given again writes it too) and
  the door's own line after the walk. The two boxes and the answers are as before; no row
  of `test_doors_ask_before_sheet_goes_1994` or `test_typed_reload_and_clear_ask_2029`
  turned.
- **A `No` at `save file?` leaves the door's live line** at File > `Clear Schematic` and at
  the way up (`xschem clear schematic`, `xschem go_back`): given again the box comes again
  (one box each; the safe side), where the session had answered. A read-only sheet with
  edits at File > `Clear Schematic` is the same class. The same before this issue. Open 7.
- A save answered `No` at the question about an empty sheet that would go over a design
  still writes the live `xschem save` (read, not driven). Open 5.
- A typed line of several commands whose last command raises after the door wrote its
  own command (`... ; xschem load -inplace {<a file that is not there>}`, `Yes`): the
  door's command is a live line although the load failed; given again it fails the same
  way and the replay stops there. Read, not driven.
- The key for File > `Clear Schematic` answered `Yes`: read (the same function as the
  menu's entry), not driven by a row (the second reader drove Ctrl-n).

## Open (the user's to decide)

1. **Built** (it was: at the question about the bench above a typed line of two commands
   stayed whole and live at the open and was one comment at the clear). The doors' own
   comment: issue 2192, the user's ruling of 2026-12-12 quoted there. The typed line of
   two commands: point 6's one rule, rows `R2232-A13`, `A14` (the wire's line live, the
   door's comment).
2. **`xschem exit force` given again leaves the autosave file of edits the session
   dropped.** `build`: with `force` the close of a tab removes that file, as the close of
   the last tab does. `leave`: nothing is lost, the next open offers the edits.
   Recommended: `leave`.
3. **A second tab or a separate window, edited, closed with `OK`**: the line asks its box
   again when the log is given again. `build`: a line that does not ask. `leave`: a box is
   the safe side. Recommended: `leave` until a line can name its window AND carry the
   answer.
4. **Built** (it was: a typed line of several commands ending in `xschem clear schematic`
   or `xschem load -inplace {<file>}`, answered `Yes`, has no line of the save): point 7,
   rows `R2232-Y6` to `Y8`.
5. **Built in issue 2293** (2026-12-14). It was: **A save answered `No` before an empty sheet goes over a design** writes the live
   `xschem save`. `build`: a comment, as for the save's other two questions. `leave`.
   Recommended: `build`, after it is measured.
6. (confirm) A save whose write failed is the COMMENT `# failed: xschem save` (the card
   says "nothing is written"): with no line at all the wrapper of the menu pick, or the
   Command window, would write its own live line. And the Quit's save names its tab by the
   tab's own line before it, not by a new word of `xschem save`.
7. **A `No` at `save file?` of File > `Clear Schematic` and of the way up leaves the door's
   live line** (older; the Limit above): the replay asks again. `build`: the line of an
   answered discard, as issue 2231 built for File > `Close schematic`. `leave`: a box is
   the safe side. Recommended: `leave`.
8. **Built in issue 2252** (2026-12-14). It was: **A line that makes a tab and makes none does not stop a replay** (the Limit above, with
   what each line does): the lines after it then run in a session with fewer tabs, and a
   close's line clears the sheet in front. `build`: each of those lines stops the replay
   with one sentence where no tab came of it (three branches of the dispatcher and the
   door of issue 2171). `leave`. Recommended: `build`, as a pass of its own with the
   session's own `Already open` answered `Cancel` told apart from a replay's.
9. **Built** (it was: the Ctrl-e hop's line carries no sheet): point 3, row `R2232-L1`;
   rows `H1` and `H5` of `test_cadence_window_hop_log` read the longer line.
10. **`No` at the question about the bench above is in no line** (File > `Open` and File >
   `Clear Schematic` one level down in a block, and the two typed; measured: rows
   `R2232-A3`, `A6`, `A9`, `A12`). At the open the log and its replay are the same on the
   code before this issue. At the clear they are NOT: before this issue the log held the
   way up alone, and given again it asked nothing and ended on the edited bench; the
   door's own line after the walk (point 7) is what now asks `save file?` there. Neither
   is as the session went. The log holds the way up and the door's own line. Given
   again: the open loads over the edited bench, asks nothing and ends on the same sheets and
   files, but leaves the bench's autosave file, which the session removed; the clear asks
   `save file?` about the edited bench (one box) and, given up there, leaves the bench in
   the window, edited, where the session ended on the empty sheet. `build`: the line of an
   answered discard before the door's own, as issue 2231 built for File > `Close schematic`.
   `leave`: a box is the safe side. Recommended: with point 7, one answer for both.

Not built, and not this issue's: the Descend form's `OK` in a busy window writes `xschem
unselect_all` at every press (it answers the owed `rule 1620`). Whether a replay into a
session that holds unsaved work asks once is the owed `rule 1619`: nothing here asks,
counts or refuses because of unsaved work.

## Look (the user's eyes; typed as it is done, and run off screen in the user's form)

Run off screen as typed here, on a copy of the bandgap bench, the user's start line, the
Library Manager raised first, at 1366x768 (the receipt, "Last pass", has the run). The tabs
are made by a typed line: the tab bar's `+` writes no line yet (the Limits), so a session
that uses it does not replay.

1. Make a scratch copy of the bench's folder with two more copies of its sheet (`tb_b2.sch`,
   `tb_b3.sch`); start `./sky130A/run.sh <copy>/tb_bandgap/schematic/tb_bandgap.sch`. The
   Library Manager is in front.
2. In the Command window type `xschem new_schematic create {} <copy>/tb_bandgap/schematic/tb_b2.sch`,
   Return; the same for `tb_b3.sch`. Do not use the tab bar's `+`.
3. Click the tabs `Main`, `tb_b2`, `tb_b3` in turn; click `tb_b2`, draw a wire; click
   `Main`, draw a wire.
4. File > `Quit Xschem`: `No`, then `Cancel` (nothing closes). Again: `Yes`, then `Cancel`
   (the bench is saved).
5. Click `tb_b3`, click on the sheet, Ctrl-w (it closes, no box). Click `tb_b2`, click on
   the sheet, Ctrl-w, `No`.
6. Type the line of step 2 for `tb_b2.sch` again, draw a wire there, click `Main`, draw a
   wire; File > `Quit Xschem`, `Yes`, `Yes`: xschem ends. The session log's last four
   lines: `xschem save`, `xschem new_schematic switch .x1.drw <.../tb_b2.sch>`, `xschem
   save`, `xschem exit closewindow force`.
7. Put the three sheets back as they were; start again by the line of step 1; Tools >
   `Replay action log...`, the log of step 6. One box, `tb_b2.sch: UNSAVED data: want to
   exit?` (the close of the edited tab, Open 3): `OK`. xschem ends; the three files hold
   the same wires at the same places as the session left them. (A wire's saved name can
   differ: a wire drawn by hand is saved with its net's name, `{lab=#net1}`, a replayed one
   with `{}`; the same before this issue.)

To see: every button of every box in view; the three files after step 7 hold the same
wires at the same places as after step 6.

## Tests

`tests/headless/test_log_lines_replay_as_the_session_went_2232.tcl`, registered in both
lists. Rows `R2232-U*` run on every arm; rows `Q`, `C`, `F`, `Y`, `S` and `T` read the
session log and run with `--logdir` on a display. Every row that says "given again" reads
the END of the log given again in a second xschem on a fresh copy of the files. `Q7` gives
the Quit's log to a second xschem that already holds a tab of that name with another
sheet, edited. `U5` runs the bare sub-words in a second xschem. `T1` runs this file's
groups `Q` and `S` in a second xschem with the tabs off (there row `S5` runs: the close
picked in the main window while the log has the other window in front). Rows `R2232-A1` to
`A15` (issue 2192's two doors at the question about the bench above: File > `Open`, File >
`Clear Schematic` and the two typed, each answered `Cancel`, `Yes` and `No`; `A13` and `A14`
a typed line of two commands; `A15` File > `Clear Symbol`, `Cancel`) give each log again in a
second xschem, `A1` to `A12` on a display AND in one without. Rows `R2232-L1` to `L9` (the
closing read): the hop's line and its stop; the untitled sheet from another start folder and
its stop at a real sheet; the door's line after its walk; the commands typed after a door
that went on; a door given up at its form; the key Ctrl-n at the question about the bench
above. `U5` runs the bare and the empty-name forms and `xschem switch {}` in a second xschem;
`U6` (every arm) runs a second xschem with no display and the session log on: `xschem exit`
on an edited main sheet with separate windows writes the command as it was given. Turned by
the closing read, each with its reason in the row: `R2232-A13`, `A14`; `H1` and `H5` of
`test_cadence_window_hop_log`; row `S6` and the hop's row of table `S1` of
`test_selflog_grep_guard` (one writer); `R2192-L4`, `R2192-Y4`; `D2171-R1`. Turned with their
reason: `R2192-Y4` (`test_given_up_doors_leave_comment_2192.tcl`), `R2231-S9`
(`test_close_schematic_ok_writes_discard_line_2231.tcl`), and row `S6` of
`tests/headless/test_selflog_grep_guard.tcl`, which now names the two procs that write a
tab's line (`cadence::focus_window`, `tab_line_log`) and fails for a third.
