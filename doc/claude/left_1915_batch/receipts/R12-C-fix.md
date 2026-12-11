# R12-C: a replay of the session log: the line of a property form's OK keeps the device's own cell; a quit line met by the replay asks as File > Quit Xschem does (issues 2168 and 2169)

Item C of the twelfth round, builder's receipt. Copy `/home/analog/g12c` (a linked worktree at
the round's base `5482231da`); the code before the round `/home/analog/g11z` (read only; started
only through its own launcher, with my probe and suite files; `git status --short` there is
empty after my runs). Probes and logs: `/home/analog/gbs15/R12/C/`. Started 04:27:28 (MST,
2026-12-11, by `date`), limit 06:27:28. Both issue numbers are used. Nothing is committed.

**Procs and C functions changed or added, by full name**

- changed: `apply_symbol_prop()` (one more argument, `cell`), `apply_instance_properties()` (one
  more argument, `cell`), `update_symbol()` (its one call hands on `NULL`), all `src/editprop.c`;
  the declaration of `apply_instance_properties()` in `src/xschem.h`.
- changed: the branches `apply_properties` and `exit` of `scheduler()` (`src/scheduler.c`).
- changed: `slickprop::do_apply` (`src/property_form.tcl`); `replay_action_log_run`
  (`src/xschem.tcl`).
- added: `replay_quit_line`, `replay_quit_of_file`, `replay_quit_arm`, `replay_quit_disarm`, the
  global array `replay_quit` and the global list `replay_quit_files` (`src/xschem.tcl`; the
  first pass's `replay_quit_say` was taken out by the repair pass); while the door runs a file, a stand-in for
  `::exit` (the real command is kept as `::replay_quit_exit` and put back at the door's end).
- not touched: `edit_property()`, `slickprop::on_selection_changed`, `slickprop::maybe_apply_then`
  (B's); `door_stop_log`, `menu_action_logged` (D's); `quit_xschem`, `quit_ask_all`,
  `replay_action_log`, `replay_action_log_dialog` (read, called, not changed).

## Cards

- `a-replayed-line-of-a-property-forms-ok-changes-the-devices-cell` -> `build`: **built**, issue
  2168. "Today" measured on `/home/analog/g11z` first, in a fresh xschem, both faces: holds.
- `a-session-log-given-again-whole-closes-xschem-over-unsaved-edits` -> `build`: **built**, issue
  2169. "Today" measured first: holds, and it is wider than the card says (two tabs or two
  windows: the line closes the one in front by force and xschem stays up; card 2169-3 below).
- `skip` (the other option of the second card) is not built. `rule 1619` is not decided:
  nothing of what the door asks before it starts, its wording or its session is changed.

### Steps to type (repair pass, R6)

Each card below was done once, off screen at 1366x768, in the user's form (their start
lines, a copy of their settings, the Tip of the day on, the Library Manager and the Command
window up); logs in `/home/analog/gbs15/R12/C/reh/logs/t_*.txt`, probe
`/home/analog/gbs15/R12/C/r/t.tcl`. In every run the box `Ask Save` came up at 406x130+624+369,
whole on the screen, `Yes`, `Cancel` and `No` each in view.
WHO DID WHAT AS WRITTEN (last small pass, L6). In the repair pass I ran every card through
the door's proc, with the form, the wire, `Delete` and the tab by their commands. The closing
reader (`/home/analog/gbs15/driver/verify12_Cc.md`, point 7) then ran every card at 1366x768
and at 1920x1080 with the real chooser, `V1` picked by a generated click, `q`, `Delete` and the
typed values by generated keys, every button by a generated click: all ten sessions end as
the cards say, but for the key `w` and the two things of the note below. In the last small
pass I ran the LOOK card again at both sizes with the steps as they read now
(`/home/analog/gbs15/R12/C/rc/logs/look_c_1366.txt`, `look_c_1920.txt`; the reader's launcher,
copied): the sheet clicked first, then `w`, two clicks, `Esc` (wires 11 to 12, seen); the
Library Manager closed by its title bar's button before each chooser (the chooser whole in
view, under nothing, the keyboard in `File name:`, both times at both sizes); the boxes
answered by clicks. Keys and clicks are GENERATED on the widgets; real key presses were made
by nobody.
WHY MY FOUR TRIES AT THE CHOOSER FAILED in the repair pass: my probe defined `proc menu {m
label}`, which replaced Tk's own `menu` command; the chooser builds its file-type menu with
it, `tk_getOpenFile` raised `wrong # args: should be "menu m label"`, and
`replay_action_log_dialog` swallowed that under its `catch` and answered 0 at once (found by
the closing reader; the chooser works on this code and on the code before).

The start lines, typed at the root of the tree:

```
mkdir -p ~/r12try_c && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r12try_c/
./sky130A/run.sh ~/r12try_c/tb_bandgap/schematic/tb_bandgap.sch --norecent
```

For every card below (last small pass, L3 and L4):
- AFTER THE START THE KEYBOARD IS IN THE LIBRARY MANAGER's list, not in the sheet. Before a key
  that acts on the sheet, click the sheet: an empty place before `w`, the device before `q`
  and `Delete`. (Measured: a `w` with the keyboard in the Library Manager does nothing; after
  a click on the sheet `w`, a click, a second click and `Esc` draw the wire. Tools > `Insert
  wire` starts a wire too.)
- BEFORE EACH Tools > `Replay action log...` move the window `Library Manager` aside, or close
  it by the button of its title bar: at 1366x768 it covers part of the chooser (`File name:`
  and the file list). A replay brings it back (the log's first line is `xschem
  library_manager`), so do it again before "again".
- ANSWER EACH BOX `Ask Save` BY A CLICK on its button. At a replayed quit line the box comes up
  without the keyboard (the Library Manager's list has it), so `y`, `n`, Return and Escape do
  nothing there (an open card below).

**LOOK card (new): the box at a replayed quit line** (issue 2169; a look debt for the user's
eyes, the driver's to file).
1. Type the two lines. Close the Tip of the day. In the Command window type `xschem get
   actionlog_filename`: it answers with a name such as `/tmp/Xschem.log.1`.
2. Click `V1`, key `q`; in Edit Properties type `0.1` in `value`, `OK`. File > `Quit Xschem`,
   `No`. In the terminal, with the name you were given: `cp /tmp/Xschem.log.1
   ~/r12try_c/session.log` (the file's last line is the Quit's own, `xschem exit closewindow
   force`).
3. Start again with the second line. Draw a wire: click an empty place of the sheet, key `w`,
   a click, a second click a little to the right, `Esc`: the title shows a star. Close the
   window `Library Manager` (or drag it aside). Tools > `Replay action log...`, type
   `/home/<you>/r12try_c/session.log` in `File name:`, `Open`. LOOK: ONE box `Ask Save` comes
   up, whole on the screen, `Yes`, `Cancel` and `No` in view: `Schematic "tb_bandgap.sch" has
   unsaved changes.` / `Save changes before quitting?`. Click `Cancel`: xschem stays, the wire and the star are there, `V1` reads `0.1`, and
   the Command window says `# replay stopped at the quit line of
   {/home/<you>/r12try_c/session.log}: Quit was not carried out, xschem stays open; the lines
   before it have been applied`. Before this round xschem ended at once with no question.
4. Close the `Library Manager` again (the replay brought it back). Tools > `Replay action
   log...` again, the same file: the box again. Click `No`: xschem ends, the saved file is as
   it was.

**CONFIRM 2168-1: a replayed form line that cannot find its instance stops the replay.**
1. Start with the second line (`~/r12try_c/session.log` from the look card). Click `V1`, key
   `Delete`: the title shows a star.
2. Tools > `Replay action log...`, the file, `Open`: nothing changes, no box comes, and the
   Command window says (two lines; the second is the door's own, older):
   `# replay STOPPED in {/home/<you>/r12try_c/session.log}: xschem apply_properties: the instance of this line (V1, number 5) is not on this sheet under that number; the line changed nothing. The numbers are those of the session that wrote the log: replay it in an xschem started the same way`
   `# (lines before the failing one have already been applied; undo is per line)`
   Before this round the line changed nothing, the replay went on to the quit line, and
   xschem ended there with the deletion unsaved and no question (by row I1 on the code before
   and the second card's "Today"; not run in this form on the code before).
3. File > `Quit Xschem`, `No`.
The alternative: the replay goes on past such a line and says at its end how many lines found
no instance. (Tried and NOT a way to this stop: going down into `x1` first; the sheet there is
read-only and the door says `xschem apply_properties: schematic is read-only (use Edit > Make
Editable to enable editing)`. File > `Reload` first: it waits at the box `Alert`, `Are you sure you want to
reload?`, `Yes` / `No`, which my probe's poll did not know; answered `Yes` it reloads: the
closing reader.)

**CONFIRM 2168-3: a box `No change properties` left ticked does not hold a replayed line.**
1. Start with the second line (`~/r12try_c/session.log` from the look card). Click `V1`, key
   `q`; tick `No change properties`, type `0.5` in `value`, `OK`: `V1` keeps its `0` (the box
   holds the form's own change, as before this round).
2. Tools > `Replay action log...`, the file, `Open`: `V1` reads `0.1`: the box left ticked does
   not hold the log's line. (The box `Ask Save` of the quit line comes up: `Cancel`.) Before
   this round `V1` stayed `0` and the Command window said `# replayed action log`.
3. File > `Quit Xschem`, `No`.
The alternative: the command keeps reading the box, and a box left ticked by an earlier form
holds every replayed line with no word.

**CONFIRM 2169-2: a typed `exit` at the end of a log is a quit line too.**
1. Start with the second line. In the Command window type `xschem get actionlog_filename`,
   then type `exit`: xschem ends. In the terminal: `cp /tmp/Xschem.log.1
   ~/r12try_c/session.log` (with the name you were given; its last line is `exit`).
2. Start again. Draw a wire. Tools > `Replay action log...`, the file, `Open`: the box `Ask
   Save`, as in the look card; `Cancel`: xschem stays, the sentence is in the Command window.
3. Again, `No`: xschem ends.
The alternative: only `xschem exit closewindow force` asks, and a log that ends in a typed
`exit` ends xschem unasked. (Not a quit line, after the repair: an `exit` run by a timer, a key
binding or a proc while the replay runs.)

**CONFIRM 2169-3: with several tabs the quit line is a Quit of the whole session.**
1. Start with the second line (`~/r12try_c/session.log` from the look card). Draw a wire. File
   > `Create new window/tab` (Ctrl+T): a second, empty tab. Click the first tab (the bench).
2. Tools > `Replay action log...`, the file, `Open`: the box `Ask Save` for `tb_bandgap.sch`;
   `Cancel`: BOTH tabs stand, the wire is there. Before this round the line closed the tab in
   front by force, its edit with it, and xschem stayed up on the other tab.
3. Again, `No`: xschem ends, both tabs with it.
The alternative: the line asks about the tab in front alone and closes only that tab.

### Open cards written by the last small pass (L3, L7; nothing built)

- OPEN, recommendation `build`: THE BOX AT A REPLAYED QUIT LINE TAKES THE KEYBOARD. In the
  user's form the box `Ask Save` of a replayed quit line comes up without the keyboard: the
  log's own first line raises the Library Manager, whose list keeps it (every box of the door
  that was written down: the closing reader's 11 and 8 of mine, two of those with the tried line, at 1366x768 and 1920x1080); at File
  > `Quit Xschem` by hand the box has it. The box takes clicks; its keys do nothing. One line
  at the door (`update idletasks` before the question) was tried and changed nothing; it is
  not in the code, and `ask_save` was not touched. Options: `build` (the box at the door
  takes the keyboard itself; real key presses measured first), `leave` (answer by a click, as
  the LOOK card says).
- OPEN, recommendation `build` in the session-log item of the next batch: a session that ENDS
  at a replayed quit line (`No` or `Yes`) writes no end into its own log (the Quit runs
  inside the replay's suppress scope; the log ends with the menu's `replay_action_log_dialog`).
  Options: `build` (the end is written), `leave`.
- OPEN, the same recommendation: `replay_action_log_dialog` swallows every error of the
  chooser and answers 0 with no word. Options: `build` (the door says the error in the
  Command window), `leave`.
- OPEN, the same recommendation: the chooser of Tools > `Replay action log...` opens with the
  filter `*.log`, which does not show the session logs themselves (`Xschem.log.<n>`).
  Options: `build` (the filter shows them), `leave`.
("A door answered `Cancel` leaves the live line `quit_xschem`" is in item D's brief already.)

## What is built

### Issue 2168 (the line of a property form's OK or Apply)

Cause: `apply_symbol_prop()` read the cell from the Tcl variable `symbol` (the Symbol field of
whatever form was opened last; empty in a fresh xschem) and the box `No change properties` from
the variable `no_change_attrs`; the line the form writes carries neither.

1. The command has a last word of its own: `xschem apply_properties <scope> <number> <new>
   <old> [keep_name] [cell]`. No `cell`: `apply_instance_properties()` hands the instance's own
   cell on (a copy), and the variable is not read. The cure is on the side that READS: in a
   log written before, every line that left the cell alone replays right (measured with the log
   the code before wrote, in both states of the defect). Two kinds of older line do not: a line
   whose form changed the cell (it names no cell: the device keeps its cell and takes the
   line's attributes) and a line written under the ticked box (it holds the typed text): issue
   2168, Limits (repair pass, R5).
2. `slickprop::do_apply` hands the form's Symbol field over at every `OK` and `Apply` (the form
   does what it did, an emptied Symbol field included), and the line it writes names the cell
   only when the field is not the instance's own cell (read before the apply). A line of an `OK`
   that left the cell alone is word for word the line of before.
3. Sibling, same cause, cured: the box `No change properties`. The command no longer reads
   `no_change_attrs`; the form hands the old text over as the new one when its box is ticked, in
   its call and in its line. A box left ticked by an earlier form held every replayed line with
   no word (measured on the code before: nothing changed, `# replayed action log`).
4. Sibling, the brief's "the replay must not report success where it changed nothing it was
   asked to": at the door (`replay_quit(live)`) a line whose number is no instance of the sheet,
   or an instance with another name than the line's old text has, changes nothing and raises;
   the door stops and says so. Measured on the code before: the bench loaded a second time in
   the tab gives new numbers, every line answered `-1`, nothing changed, the door said
   `# replayed action log`; a number that was another device edited that device. The sentence
   names the way out, and the way out was followed (the same log in a fresh xschem started as
   the session was: replays whole, probe `p1/B_after.out`). Only a line of the file is looked
   at (`info level` of its caller): the form's own call, made by a proc while a line of a
   replay waits, is answered as ever (row I4).
5. Older crash on the same line, gone: with the variable `symbol` UNSET the command ended xschem
   with signal 11 (`my_strncpy()` from a null pointer). A fresh xschem has the variable, empty,
   on both arms (probe `c1n.tcl`), so this needs a script that unsets it; row Z1.

The sentences, copied from the running product (probe `p1/L_after.out`, `p1/s_g12c.out`):

`# replay STOPPED in {/home/analog/gbs15/R12/C/p1/live_before.txt}: xschem apply_properties: the instance of this line (RD2, number 2) is not on this sheet under that number; the line changed nothing. The numbers are those of the session that wrote the log: replay it in an xschem started the same way`
followed by the door's own `# (lines before the failing one have already been applied; undo is per line)`;
`xschem apply_properties: the instance of this line (R9, number 3) is another instance on this sheet; the line changed nothing. The numbers ...` (first pass; after the repair pass, R2, this one reads `... (R1, number 3) is not the device this sheet has under that number (R2); the line changed nothing. The numbers ...`).

### Issue 2169 (a quit line met by the door)

The lines a session writes when it ends, one session per door, measured (probe `c2.tcl` phase S;
the same on the code before and after):

| door | the log's last line | what the replay did with it before | now, at the door |
|---|---|---|---|
| File > `Quit Xschem` | `xschem exit closewindow force` | ended xschem unasked; with a second tab or window: closed the one in front by force | asks as File > `Quit Xschem` |
| the close button | the same | the same | the same |
| Ctrl-q | the same | the same | the same |
| typed `quit_xschem` | the same | the same | the same |
| typed `xschem exit closewindow` | the same | the same | the same |
| typed `exit` | `exit` | ended xschem unasked | asks as File > `Quit Xschem` |

1. `replay_action_log_run` arms and disarms (`replay_quit_arm`, `replay_quit_disarm`) around
   the one call of `replay_action_log`. The seam itself is not changed.
2. The `exit` branch of `scheduler()`, for `closewindow` with `force`, asks `replay_quit_line`
   first. With no replay of the door under way it answers nothing and the line runs as written.
   At the door, for a line of the file, it runs `quit_xschem`: every question of issue 1978,
   once. Still alive afterwards: it raises, the `source` stops, the door says one sentence and
   answers 0. The end that the asked Quit runs itself is let pass (asked once).
3. A typed `exit` is a quit line too: while the door runs a file `::exit` is a stand-in that
   asks `replay_quit_line` first; the real command is back whatever way the replay ends.
4. Two guards against a second question, each with a row: a line `xschem exit closewindow`
   WITHOUT `force` in a file asks its own older box and nothing more (the branch sets
   `replay_quit(asking)` before it runs `exit`; row T4); a Quit that is not a line of the file
   (a line `quit_xschem` in the file; File > `Quit Xschem` or the close button pressed by hand
   while a line of the replay waits) is not asked again at its own forced end (`info level` of
   the line's caller; row Q14, with a control that takes the rule out and goes red).
5. The sentence, copied from the running product (`p2/Ra_cancel.out`):
   `# replay stopped at the quit line of {/home/analog/gbs15/R12/C/p2/quit_menu.log}: Quit was not carried out, xschem stays open; the lines before it have been applied`
   It is said in the Command window, where the door says its other outcomes. (Repair pass,
   R4: the first pass also wrote it on stderr where there is no Command window; that leg is
   taken out.)
6. Without a display (REPAIR PASS, R1: this point replaces the first pass's): no box can come
   up, so the quit line is not asked about; it runs as written and xschem ends at it, as on
   the code before, with an unsaved edit too (its autosave file left beside the cell); an edit
   in another tab: the tab in front is closed by force and xschem stays up, as on the code
   before. Nothing is written on the terminal. The first pass stopped there with `invalid
   command name "winfo"` on stderr, and a run without `-q` stood for ever (the second reader's
   F1). See `## Repair pass`.

Measured with real processes after the last change of code (`p2/Ra_*.out`, `p2/Wa_*.out`,
`p2/Na_*.out`; the box answered by a poll): Cancel: alive, one box `Ask Save`, the door answers
0, the wire on the sheet, `bench~.sch` beside the cell; No: xschem ended, the saved file without
the wire, the autosave file gone (as at File > `Quit Xschem`); Yes: ended, the file holds the
wire; nothing unsaved: ended; the log that ends in a typed `exit`: the same; two tabs and two
separate windows: both stand after Cancel; No at each box ends xschem, both autosave files
gone. Sessions still end by each of the six doors and write the same last line (`p2/ld_Sa_*`).
The probes of both cards were run once more after the last change (05:33).

## Rows, and how each was seen red

(First pass. The repair pass changed row W1 of 2169 and added rows to both suites: `## Repair
pass`, "Rows added or changed".)

Both suites were run on `/home/analog/g11z` through its own launcher
(`tests/headless/gated_xschem.sh ... --script /home/analog/g12c/tests/headless/<suite>.tcl`).

`tests/headless/test_replayed_form_line_keeps_cell_2168.tcl` (after: 13 / 21 / 23 checks on
`--nogui` / the display / `--logdir`):
- red on the code before, `--nogui`: K1, K3, K4, K6, S1, I1, I2; then Z1 ends that xschem with
  `FATAL: signal 11` (Z is the last group for that reason). With a display and the log on also
  I1b, F2, F3, F5, F7 (`s2168_before_final_nogui.out`, `s2168_before_logdi.out`).
- green on the code before, as guards of what must not change: K2, K5, K7, I3, I4, F1, F1b,
  F3b, F4, F6.
- The first cut of the suite unset the variable in five rows; a fresh xschem has it, empty, so
  on the code before every row died at the first one. Corrected: the rows set it empty, one row
  (Z1) keeps the unset state.

`tests/headless/test_replayed_quit_line_asks_2169.tcl` (after: 15 / 19 / 19):
- red on the code before, `--nogui`: Q2, Q3, Q4, Q6, Q7, Q8, Q9, Q10, W1; on the display also
  T1, T2, T3, T5 (`s2169_before_final_noguinolog.out`, `s2169_before_final_nolog.out`).
- green on the code before, guards: Q1, Q5, Q11, Q12, Q13, Q14, T4.
- Q14 guards a hole of my own first cut (below, "About my own runs"); seen red with a control
  copy of the suite that takes the level rule out of `replay_quit_line`
  (`s2169_control_nolevel.out`: asked twice, xschem not ended).
- T4 guards the mark that the `exit` branch sets before it runs `exit`. Seen red with a second
  control copy that takes that mark back (`s2169_control_nomarker.out`: T4 and Q14 red, the
  other 17 green).
- Rows read the sheet, the tabs, the bytes of the autosave files from disk, what was asked and
  how often xschem ended (`exit` and `Ask Save` are stand-ins that record; T3 answers the real
  box by a poll with a bound). No fixed wait is a deadline.

`skip:` lines, each arm: 2168 `--nogui`: I1b, F1 to F7 (no display); the display: F1b, F3b (no
session log); `--logdir`: none. 2169 `--nogui`: T1 to T5; the display and `--logdir`: W1 (it is
the row of the arm without a display).

Registered in BOTH lists of `tests/run_regression.tcl`, as two lines before
`"headless/test_no_untitled_litter"]`, which stays last in both.

## What changed that nobody asked for (measured against the code before)

1. `xschem apply_properties` called by a script no longer reads the variables `symbol` and
   `no_change_attrs`. The suites that set `::symbol` before they call the command set the
   instance's own cell there (`test_unworked_text_said_1972`, `test_count_correction_said_2154`,
   `test_sky130_geometry_guards`, `test_pin_rename_propagate`, `test_device_limits`): all green.
   A script that set another cell there to change the cell must now give it as the last word.
   None in the tree.
2. At the door a replayed line of the form that finds no instance, or another, stops the replay
   (it went on). Card 2168-1.
3. At the door, with several tabs or windows, the quit line is a Quit of the whole session; it
   closed the one in front by force and left xschem up. Card 2169-3.
4. A typed `exit` at the end of a log asks at the door. Card 2169-2.
5. A typed `exit <n>` met by the door ends xschem with status 0 (the Quit's own end), not `<n>`.
   Issue 2169, Limits.
6. Nothing at the form: the property form's own suite `tests/property_form/wrap.tcl` gives 287
   PASS and 1 FAIL (`PF9a`, a count of real instances) on the code before and after alike
   (`pf_g11z.log`, `pf_g12c.log`; run from copies of the wrapper that write their log into my
   folder instead of `/tmp`).

## States beside the item, and what each did

- A second tab; two separate windows (the tabbed interface off): measured, above.
- Scope `all` (`p1/s_g12c.out`): both plain resistors take the value and keep their cell; on
  the code before both lost it.
- A read-only sheet: the command is refused as before (`schematic is read-only ...`).
- `u` after a replayed line: one step gives back the value and the cell (rows K2, K5, F3, F7).
- The Command window closed: the sentence is in its pane (row T5).
- 1366x768 under openbox: both suites green (`suites/*.1366.out`). No form or box is added or
  changed; the box at the quit line is File > `Quit Xschem`'s own `Ask Save`.
- A log written by the code before: replayed on the new code, both cards (`p1/Bold_after.out`,
  `p1/Cold_after.out`; `p2/quit_menu.log` and `p2/quit_typed_exit.log` were written by the code
  before).
- Not tried: an unsaved ASE-L session, a simulation or a campaign under way at the quit line
  (Quit's own roads, not changed); a block one level down; the autosave off.
- Time and memory: no loop and no allocation that grows; one `Tcl_GetVar` per `xschem
  apply_properties`, one small script per forced `xschem exit closewindow`.

## In the user's form (their start line, a copy of their settings, the Tip of the day on)

Folder `/home/analog/gbs15/R12/C/reh/` (`run.sh`, `lines.txt`, `common.tcl`, `s1.tcl`, `s2.tcl`,
`logs/`): the start lines run as typed from the root of the tree, in a throwaway HOME that holds
a copy of the user's settings, off screen under openbox:
`mkdir -p ~/r12try_c && cp -r sky130A/xschem_libs/sky130_tests_ase/tb_bandgap ~/r12try_c/` and
`./sky130A/run.sh ~/r12try_c/tb_bandgap/schematic/tb_bandgap.sch --norecent`.

- Session 1 (1366x768, `logs/a1_1366.txt`): the Tip of the day closed by its `Close`; Edit
  Properties on `V1`, `0.1` typed in `value`, `OK`; File > `Quit Xschem`, `No`. The log's line:
  `xschem apply_properties current 5 {name=V1 value="0.1"} {name=V1 value=0} 1`; its last line:
  `xschem exit closewindow force`.
- Session 2 on the new code (1366x768 and 1920x1080, `logs/a2_1366.txt`, `logs/a2_1920.txt`): a
  wire drawn (title `tb_bandgap.sch*`), the WHOLE log of session 1 given to the door. `V1` reads
  `0.1` and is still `devices/vsource`. At the quit line ONE box: `Ask Save`, `Schematic
  "tb_bandgap.sch" has unsaved changes.` / `Save changes before quitting?`, 406x130, whole on the
  screen at both sizes, on top of the stack, holding the grab. `Cancel`: the door answers 0, the
  title keeps its star, the wire and `tb_bandgap~.sch` are there, and the Command window's last
  line is the sentence. The NEXT File > `Quit Xschem` asks again; `No` ends xschem, exit 0, the
  saved file as it was.
- Session 2 on the code before (`logs/b2_1366.txt`, the same log): xschem ended at the replay,
  exit 0, no box; `tb_bandgap~.sch` left beside the cell. The card's "Today", in the user's form.
- Not driven: the chooser of Tools > `Replay action log...` (it holds the display; the door's
  proc is given the file), the pointer and the keyboard by hand (the form's `OK` and the menu
  entry are invoked), ASE-L launched.

## Gaps I know of

- A device NAMED with digits only could mislead `slickprop::do_apply`'s read of the instance's
  own cell (`xschem getprop instance <index>` takes a name or an index); not measured.
- The look cards of the page (`/home/analog/opx_spike/rulings_1915/try_cards12.json`, read
  only) say of the whole log "given again it closes xschem": see Join.
- `test_apply_properties_readonly` (not registered) was not run: it leaves `Q1~.sch` beside a
  tracked cell (the eleventh round's reader, F12).

## Decisions that are the user's

(After the repair pass; the driver's rulings R8 and R9 of `/home/analog/gbs15/R12/rulings12_C1.md`.)

Issue 2168:
1. CONFIRM (2168-1): a replayed form line that cannot find its own instance (no instance under
   its number, or a device of a third name there) stops the replay and says so. Alternative: go
   on and say a count at the end. Steps: `## Cards`.
2. OPEN (2168-2), older: the line names the device by a number of one session. Options: `name`
   (find the device by the name in the line's old text when the number fails, where exactly one
   device has that name), `leave`. Not built. The driver's recommendation: `build`, second
   batch. It would also end the stop of an earlier line of a device met again after
   its later rename (an edit, then a rename, the log given a second time: measured, row I8;
   the code before the round replayed it to the session's end): issue 2168, Limits.
3. CONFIRM (2168-3): the command no longer reads the form's box `No change properties`. Steps:
   `## Cards`.

Issue 2169:
1. OPEN (2169-1): `replay_action_log <file>` typed in the Command window, and `source`, still
   end xschem at a quit line unasked (the card names one door). Options: `ask`, `leave`. Not
   built. The driver's recommendation: `build` (`ask`), second batch.
2. CONFIRM (2169-2): a typed `exit` that is a line of the replayed file is taken for a quit
   line (after the repair: a timer's, a binding's or a proc's `exit` is not). Steps: `## Cards`.
3. CONFIRM (2169-3): with several tabs or windows the quit line is a Quit of the whole session.
   Steps: `## Cards`.

`rule 1619` stays open; nothing of it is decided here (COMMON point 76, below).

Older things beside the item, NOT built here (the second reader's F9), one open card each:
- OPEN, item B's ground: with a property form up and an edit unsaved, File > `Quit Xschem` asks
  nothing, closes nothing and says nothing (`ask_save` returns at once when `.dialog` is there,
  and the form is `.dialog`). Options: `ask` (Quit gives the form up or says why it waits),
  `leave`.
- OPEN, item D's ground (the driver adds it to D's brief): a File > `Quit Xschem` answered
  `Cancel` leaves the live line `quit_xschem` in the session's own log. Options: `comment` (the
  log holds a comment for a Quit that was not carried out), `leave`.
- OPEN, LOW, the driver's recommendation `leave`: after the questions of a Quit with two
  separate windows, answered `No` then `Cancel`, the other window is the current one.
- OPEN, LOW, the driver's recommendation `leave`: in a fresh xschem a replayed form line writes
  `can't read "user_wants_copy_cell": no such variable` on the terminal and goes on.

## COMMON point 76

Searched before building: `tests/headless/owed.sh show` (read only): `rule 1619` is open ("menu
wording, and whether Replay action log should run into the CURRENT session ... or a fresh
one"); issue 1619's Open list (5 items) and issue 2106's Open list (2 items) read whole.
Nothing I built settles any of them: the door's wording, its session, its undo steps and its
half-applied state are as they were; Quit without a display is as it was. No ruling marked
DELEGATED was built. Choices of mine that no card names are the three CONFIRM cards above.

## Findings

### F1 MEDIUM, older, on the item's road; partly cured, the rest is card 2168-2
The form's line names its instance by a number that holds for one session. Cured at the door
only so far as "says so and changes nothing" (rows I1, I1b, I2). The root (the number) stays.

### F2 older crash, cured on the command's road
`xschem apply_properties` with the Tcl variable `symbol` unset ended xschem (signal 11). Row Z1.

### F3 LOW, older, not cured (the form's own ground, B's)
A form whose Symbol field was emptied leaves the device with no symbol at `OK` (by reading; the
command with an empty cell word does the same, measured, `p1/s_g12c.out`; `u` gives it back).

### F4 LOW, older, tests
- `tests/headless/test_readonly_guard.sh` and, on the display arm, `test_edit_vi_prop_readonly`
  (not registered) leave `xschem_library/examples/Q1~.sch` (ignored by git, so `git status`
  does not show it). My runs left one at 05:02:47 and one at 05:16:44; I removed both. Not
  measured on the code before (the run would write that file there).
- `tests/headless/test_action_replay.sh` (not registered) is red on the code before and after
  alike: `FAIL: log missing placed instance` (`suites/test_action_replay.sh.before.out`).
- `test_action_log_dispatch` (not registered) gives `NORESULT` without the session log on both
  arms and passes with `--logdir`.

### F5 LOW, older, not cured
In a fresh xschem a replayed form line writes `can't read "user_wants_copy_cell": no such
variable` on the terminal (the command still reads that variable) and goes on.

## Join

**The session log (items D, E, G; batch 2's item R)**
- E owns `xschem exit` without a display and edits the same `exit` branch of `scheduler()`. My
  lines there: one block at the head of the branch, right after the loop that reads the words
  (it starts `if(force && closewindow) {` and calls `::replay_quit_line [info level]`), and one
  line in EACH of the two arms that end the process, between
  `log_action("xschem exit closewindow force");` and the `my_snprintf(s, S(s), "exit %s", ...)`:
  `tcleval("catch {set ::replay_quit(asking) 1}");`. Keep both: without the second, a line
  without `force` is asked twice (row T4), and a Quit pressed by hand during a replay too.
- (repair pass, R1) Without a display the quit line is no longer asked about, so no row of
  2169 reads what Quit does there: if E makes a Quit without a display answer differently
  (issue 2106, Open 1), rows W1, W2 and N1 to N6 hold either way.
- **THE TRAP WITH E'S HUNK (repair pass, R7; measured by the second reader,
  `/home/analog/gbs15/R12/Cv/join/`).** E's block headed `ISSUE 2173` belongs in the `else` of
  the TABBED arm of the `exit` branch, before `clear_schematic(0, 0);`. The two arms read alike
  line for line and my lines move them down, so `patch` of E's diff onto this `src/scheduler.c`
  answers 0 with NO word and puts E's block into the NON-tabbed arm. The merge is three-way
  (`git apply -3`, or a cherry-pick), and after it:
  `/usr/bin/grep -n 'ISSUE 2173\|/\* tabbed interface \*/\|replay_quit(asking)' src/scheduler.c`
  must list, in this order: one `replay_quit(asking)` line, the comment `tabbed interface`, the
  second `replay_quit(asking)` line, then `ISSUE 2173`. E's change is `xschem exit` with neither
  `closewindow` nor `force`, mine is the line with both: they do not meet in behaviour.
- The `exit` branch sets the global `::replay_quit(asking)` to 1 before EVERY end of the
  process, replay or not (harmless; a name a fence of a neighbour may meet). New globals of
  the repair pass: the list `::replay_quit_files`, the proc `replay_quit_of_file`;
  `replay_quit_arm` takes the file's path; `replay_quit_say` is gone.
- R owns the replay's run lines and will add to the END of `replay_action_log_run` (a count of
  refused run lines). My lines there are the three that replace the `if {[catch {replay_action_log
  $path} res]} {` head and the `if {$stopped} {...}` block; a count said at the end belongs after
  `replay_quit_disarm`, and is not said when `$stopped`.
- D owns the lines the doors write. I changed ONE written line: the form's
  (`slickprop::do_apply`, through `slickprop::log_apply`): it gains a last word, the cell, only
  when the form changed the cell, and holds the old text twice when `No change properties` is
  ticked. A row of D's or B's that pins that line's word count for a cell change needs 8.
- G: no shared proc. A replay that ends at a quit line now runs Quit's give-up of a thing in
  hand (issue 2113) where it ended xschem before.
- The older look cards (`/home/analog/opx_spike/rulings_1915/try_cards12.json`, read only;
  the driver changes the page): 3 sentences in 2 cards say that the whole log given again
  closes xschem (repair pass, R5; the first pass said 4 places). The new words:
  1. card `look-a-copy-on-the-pointer-given-up-by-u-is-a-comment-in-the-session-log`, its
     "today" text, the bracket "(the whole log ends with the Quit's own line, and given again
     it closes xschem)" becomes: "(the whole log ends with the Quit's own line; given again
     through Tools > `Replay action log...` that line asks about unsaved edits as File > `Quit
     Xschem` does, and ends xschem when there are none or you answer `Yes` or `No`)".
  2. the same card, step 2, the bracket "(the Quit writes a last line of its own into the log,
     `xschem exit closewindow force`, and a log given again with that line closes xschem when
     it gets there)" becomes: "(the Quit writes a last line of its own into the log, `xschem
     exit closewindow force`; a log given again through Tools > `Replay action log...` asks at
     that line about unsaved edits as File > `Quit Xschem` does, and ends xschem when there
     are none or you answer `Yes` or `No`)".
  3. card `look-the-session-log-says-that-the-cells-own-schematic-was-taken-and-the-pick-of-results-select`,
     step 2, the bracket "(the Quit writes its own last line into the log, and a log given
     again with it closes xschem)" becomes: "(the Quit writes its own last line into the log;
     a log given again through Tools > `Replay action log...` asks at that line about unsaved
     edits as File > `Quit Xschem` does, and ends xschem when there are none or you answer
     `Yes` or `No`)".
  The steps themselves hold as written (they copy the log before the Quit).

**The property forms in `src/editprop.c` (items B, D)**
- `apply_symbol_prop()` and `apply_instance_properties()` have one more LAST argument,
  `const char *cell`. A call a neighbour adds: `NULL` to `apply_symbol_prop()` means "read the
  variables as before" (only the editor that waits for its form does that); every call through
  `apply_instance_properties()` hands a cell or `NULL` for "the instance's own".
- `slickprop::do_apply`: I added the lines around its one `xschem apply_properties` call
  (`cellnamed`, `newprop`) and replaced the `slickprop::log_apply [list ...]` call by `set line
  ...` / `lappend` / `slickprop::log_apply $line`. B's `slickprop::maybe_apply_then` and
  `on_selection_changed` come through `do_apply`, so their applies carry the rule with no change.
  Row for the join: an apply made by B's road, its line replayed, keeps the cell.
- No test stand-in of `apply_instance_properties` or of the changed procs exists in `tests/`
  (grep); suites that name `editprop.c` read it as text only.
- `tests/property_form/body.tcl` (not registered; run through `tests/property_form/wrap.tcl`)
  calls `xschem apply_properties` 8 times inside the form's own session (the second reader's
  count): a neighbour who changes the command's words or the form's line reads it too.
- A seventh word of `xschem apply_properties` given by a script is now a cell (before, it was
  ignored). Under the ticked box with a changed cell the form's logged line holds the old text
  twice and the cell (before, the typed text): a row of B's or D's that pins that line needs
  the old text twice.

**Shared lists**
- `tests/run_regression.tcl`: two lines in each list, before `test_no_untitled_litter`.
- `src/startup_quiz_bank.tcl`: two questions (`replay-form-ok-keeps-the-cell`, a myth, false;
  `replay-quit-line-asks`, shipped, true) under the topic `{Replaying the session log}`, which
  now holds 5 of 6: ONE more fits. `info complete` of the bank says 1. The proofs quote
  `if {$cellnamed} { lappend line $symbol }`, `argc > 7 ? argv[7] : NULL`, `replay_quit_arm` and
  `::replay_quit_line [info level]`, each a piece of a line that is mine alone.

## What the driver must decide

1. Card 2168-1 and finding F1: keep the stop at the door for a form line that finds no instance
   (built on the brief's sentence, beyond the card's words), or take it out (one block in the
   `apply_properties` branch, rows I1, I1b, I2).
2. Card 2168-3: keep the cure of the ticked box `No change properties` (a sibling of the same
   cause), or take it out (two lines in `slickprop::do_apply`, one in `apply_symbol_prop()`,
   rows S1, F6, F7).
3. Card 2169-3: several tabs or windows at the quit line: a Quit of the whole session (built).
4. Card 2169-2: the stand-in for `::exit` while the door runs a file (a typed `exit`).
5. A look debt for the user's eyes: the box at a replayed quit line (the LOOK card of `##
   Cards`), and the new words for the 3 sentences in 2 older look cards (Join). I added
   nothing to the owed ledger.

## Files changed (`git status --short` in the copy)

```
 M src/editprop.c
 M src/property_form.tcl
 M src/scheduler.c
 M src/startup_quiz_bank.tcl
 M src/xschem.h
 M src/xschem.tcl
 M tests/run_regression.tcl
?? doc/claude/issues/2168-a-replayed-line-of-a-property-forms-ok-keeps-the-devices-own-cell.md
?? doc/claude/issues/2169-a-quit-line-met-by-the-replay-of-the-session-log-asks-as-quit-does.md
?? doc/claude/left_1915_batch/receipts/R12-C-fix.md
?? tests/headless/test_replayed_form_line_keeps_cell_2168.tcl
?? tests/headless/test_replayed_quit_line_asks_2169.tcl
```

## What I ran, one suite at a time behind the guard (the last run of each, per arm)

`run_suites.sh` with `env -u DISPLAY AUDIT_DISPLAY=private`, `AUDIT_SCREEN=1920x1080x24`;
verdict lines in `/home/analog/gbs15/R12/C/suites/{nogui,display,logdir}.txt`, each suite's
output beside them. The figure is the suite's check count; "skip lines" counts its `skip:`
lines on that arm.

| suite (`test_` left off) | `--nogui` | the display | `--logdir` |
|---|---|---|---|
| replayed_form_line_keeps_cell_2168 | PASS 13, skip lines 2 | PASS 21, skip lines 1 | PASS 23 |
| replayed_quit_line_asks_2169 | PASS 15, skip lines 1 | PASS 19, skip lines 1 | PASS 19, skip lines 1 |
| replay_door_1619 | PASS 63 | PASS 65 | PASS 65 |
| thing_in_hand_given_up_by_u_2117 | PASS 2, skip lines 1 | PASS 2, skip lines 1 | PASS 36 |
| quit_asks_first_1978 | PASS 23, skip lines 1 | PASS 38 | PASS 38 |
| quit_asks_again_1998 | PASS 11, skip lines 1 | PASS 34 | PASS 34 |
| count_correction_said_2154 | PASS 17, skip lines 3 | PASS 30, skip lines 1 | PASS 32 |
| action_log_dispatch | NORESULT | NORESULT | PASS |
| typed_reload_and_clear_ask_2029 | PASS 11, skip lines 6 | PASS 57, skip lines 1 | PASS 71 |
| no_at_a_save_writes_autosave_2098 | PASS 2, skip lines 2 | PASS 29, skip lines 2 | PASS 38 |
| save_asks_after_another_tabs_save_2096 | PASS 4, skip lines 3 | PASS 75, skip lines 1 | PASS 84, skip lines 1 |
| way_down_while_a_point_runs_2103 | PASS 9, skip lines 2 | PASS 14, skip lines 1 | PASS 16 |
| run_key_log_line_2125 | PASS 1, skip lines 1 | PASS 1, skip lines 1 | PASS 16 |
| yes_on_never_saved_sheet_opens_save_as_2032 | PASS 2, skip lines 1 | PASS 80, skip lines 1 | PASS 91 |
| setprop_not_taken_said_2062 | PASS 25, skip lines 1 | PASS 26, skip lines 1 | PASS 27 |
| unworked_text_said_1972 | PASS 15, skip lines 3 | PASS 18 | PASS 18 |
| sky130_geometry_guards | PASS, skip lines 1 | PASS | not run |
| pin_rename_propagate | PASS | PASS | not run |
| device_limits | PASS 31, skip lines 1 | PASS 43 | PASS 43 |
| edit_vi_prop_readonly | PASS, skip lines 3 | PASS | not run |
| perform_action_reset_inst_prop | PASS | PASS | not run |
| shape_setprop_log | SKIP | PASS | PASS |
| selflog_output | SKIP | PASS 90 | PASS 90 |
| key_mark_own_window_2078 | PASS 0, skip lines 30 | PASS 36 | PASS 36 |
| editprop_preserve | SKIP | PASS | not run |
| sky130_res_series | PASS 23, skip lines 1 | PASS 34 | not run |
| add_wire_label | PASS 234 | PASS 223 | not run |
| quit_without_display_2106 | PASS 13 | PASS 7, skip lines 3 | PASS 7, skip lines 3 |
| close_button_quits_1997 | PASS 0, skip lines 1 | PASS 15 | PASS 15 |
| quit_second_press_2051 | PASS 0, skip lines 1 | PASS 17 | PASS 17 |
| ase_simchoice_1395 | PASS 31 | PASS 31 | not run |
| fluid_capture_1817 | PASS, skip lines 1 | PASS | not run |
| selflog_grep_guard | PASS 391 | PASS 391 | not run |
| issue_stamp | PASS 102 | PASS 102 | not run |
| home_isolation | PASS 123 | PASS 123 | not run |
| startup_quiz | PASS 641 | PASS 726 | not run |
| ase_saved_results_1705 | PASS 79 | PASS 92 | not run |
| registered_banner_1626 | PASS 10 | PASS 10 | not run |
| no_untitled_litter | PASS 21, skip lines 1 | PASS 21, skip lines 1 | PASS 21, skip lines 1 |

Standalone shell suites (once each, the display arm of their own launcher): `test_action_log.sh`
`RESULT: ALL PASS`; `test_readonly_guard.sh` `RESULT: PASS` (and F4's file); `test_action_replay.sh`
`RESULT: 1 FAILED`, the same on the code before (F4). `tclsh tests/headless/issue_stamp.tcl`:
`ISSUE-STAMP: ok (0 problems)`.

Every suite of the table was run on all three arms after the build of 05:07:30, the fences
last; that pass met one red of my own, row A15 of `test_startup_quiz` (the proof of
`replay-quit-line-asks` quoted a C line as it read before the level rule): the proof was
corrected and the suite run again, green. Two small changes came after it: one line of Tcl
(05:26, a `catch` in `replay_quit_line` that named a variable it did not use) and the last
build (05:28:42: the instance check of the `apply_properties` branch looks at lines of the file
only). After the last build: the 2168 suite on the three arms; `replay_door_1619`,
`count_correction_said_2154`, `setprop_not_taken_said_2062`, `selflog_output`,
`thing_in_hand_given_up_by_u_2117` on the display and `--logdir`; `device_limits`,
`unworked_text_said_1972`, `key_mark_own_window_2078`, `sky130_res_series`, `add_wire_label`
on the display; and on `--nogui`, last, the fences `startup_quiz`, `home_isolation`,
`issue_stamp`, `registered_banner_1626`, `ase_saved_results_1705`, `fluid_capture_1817`,
`no_untitled_litter` with `replay_door_1619`, `count_correction_said_2154`, `device_limits`,
`unworked_text_said_1972`, `sky130_geometry_guards`, `pin_rename_propagate`. All green; the
table holds each suite's last figures. The 2169 suite's last run on the three arms is of 05:27
(after the Tcl line; the last build does not touch its code).

## About my own runs

- Waited at the guard: 0 s (it never printed a wait; the load stayed under 14).
- No `kill`, no run ended at its `timeout`, never two process trees at once.
- My first measurement of card 2 on the code before was wrong: the session's log held an
  `xschem save` line, so the replay saved the edit before the quit line. Redone with a session
  that saves nothing; the figures in the issue file are of the second measurement.
- A hole of my own first cut, repaired: the forced end that File > `Quit Xschem` itself runs
  came through the new question again when that Quit was not started by the replay's quit line
  (a line `quit_xschem` in the file; a Quit pressed by hand while a replayed line waits): asked
  twice. Now the line's caller is read (`info level`): only a line of the file asks. Row Q14.
- One call of the final pass was moved to the background by the harness after 180 s; I
  started nothing else until it had ended.
- The rehearsal's sessions wrote their logs where the user's settings put them
  (`/tmp/Xschem.log.7`, `/tmp/Xschem.log.8`, names the product rotates); the copies I read are
  in `reh/logs/`. The throwaway HOME (84K of settings and one bench folder) is in my folder.
- The 2168 suite run on the code before ends in a crash there (row Z1), so its scratch folder
  `tests/headless/.scratch/_replayed_form_line_2168_<pid>` stays in MY copy (the suite file is
  mine); I removed the one the last such run left. A reader who runs the suite on the code
  before will leave one too.
- `/home/analog/g11z` was started only through its own `tests/headless/gated_xschem.sh` and
  `test_action_replay.sh`, and once by the rehearsal's start lines; nothing is written in it (`git status --short` empty, no `*~.sch`).
- Papers closed 05:33 (by `date`), 66 minutes after the start; the time was not used up.

## Repair pass

11 December 2026, 06:12 to 06:55 by `date` (43 of the 80 minutes; waited at the guard: none seen; the guard's own lines of the two background chains were not kept, their time stamps show no gap).
The driver's rulings R1 to R9 (`/home/analog/gbs15/R12/rulings12_C1.md`) on the second reader's
report (`/home/analog/gbs15/driver/verify12_C1.md`). Where a section above says otherwise,
this section holds. Probes and logs of the pass: `/home/analog/gbs15/R12/C/r/`.

### What changed, ruling by ruling

- **R1 (F1 HIGH): built.** `replay_quit_line` answers nothing where no box can come up (no
  display, or no Tk): the quit line runs as written and xschem ends at it, as on the code
  before. No run stands; `invalid command name "winfo"` is not said; nothing is written on the
  terminal. Measured in a second xschem, the same on `/home/analog/g11z` and here (rows N1 to
  N6): status 0 and nothing after the quit line, without `-q` and with it, with an unsaved
  edit and without, a typed `exit` line. THE AUTOSAVE FILE of an unsaved edit is LEFT beside
  the cell at that end (`tb~.sch`), the saved file as it was: as the code before left it
  (issue 2169, "Without a display" and Limits). With the edit in another tab the line closes
  the tab in front by force, the other tab stands with its edit, the lines after the quit line
  run and the door answers 1: as before (row N6, equal on both trees).
- **R2 (F2 MEDIUM): built.** The `apply_properties` branch of `scheduler()` stops a line of
  the door's file when its number is no instance of the sheet, or when the device under the
  number has a THIRD name (neither the name in the line's old text nor the name in its new
  text). It lets pass a device that has the old text's name or the new text's name, and a line
  whose old text holds no name. The sentence of the third-name stop now names what the sheet
  has: `... the instance of this line (R1, number 3) is not the device this sheet has under
  that number (R2); the line changed nothing. The numbers are those of the session that wrote
  the log: replay it in an xschem started the same way` (the first pass said `is another
  instance on this sheet`, which is not true of a device renamed since). Rows I5 (a rename's
  line given three times, the lines after it applied), I6 (no name in the old text), I7 and
  I7b (the stops that stay, both sentences), P2 (the sheet as the session saved it, in a
  second xschem).
- **R3 (F3 MEDIUM): built.** New proc `replay_quit_of_file`: the first frame below this
  item's own (`info frame`) must be a command of a sourced file whose file is one the door is
  running (`replay_quit_files`, pushed by `replay_quit_arm <path>`, popped by
  `replay_quit_disarm`). Otherwise `replay_quit_line` answers nothing and the stand-in runs the
  real command with its words. Measured in a second xschem on the display (rows X1, X2): a
  timer's `exit 124` while a line of the door's file waits ends xschem with 124, no box, with
  an unsaved edit too. The same rule covers an `xschem exit closewindow force` run by a timer
  (the branch's call comes through `replay_quit_line`; row X5). The real command is back on
  every way out: rows Q4 (after `Cancel`), Q15 (a file that gives a file to the door, both
  quit lines cancelled), W1, X4 (the process's own `exit 7` ends it with 7). The reader's
  shapes of a line that raises, an inner file that raises and a file that is not there have
  no row of their own; `replay_quit_disarm` runs on those ways as in the first pass.
  What `info frame` says here, measured (`r/fr.out`): under `uplevel #0 source` every line of
  the file carries `proc ::replay_action_log`, so the frame's `proc` entry cannot tell a line
  from a proc's body; the rule reads `type` and `file` only. A proc DEFINED IN the replayed
  file that runs `exit` therefore counts as a line of the file (issue 2169, Limits).
- **R4 (F4 MEDIUM): built.** `replay_quit_say` is gone; the quit sentence goes through
  `ciw_echo` under `catch`, as the door's other outcomes do. Without a display neither new
  sentence is written; the door's answer 0 tells a script. One line in each issue's Limits
  says that issue 1619's Open 4 stays the user's.
- **R5 (F5, F6): done.** The tip `replay-form-ok-keeps-the-cell` now ends "In a log written
  before, the line of an OK that left the cell alone replays right too."; the receipt's
  sentence under "What is built" says the same and names the two kinds of older line that do
  not; issue 2168's Limits hold both. Issue 2169's Limit about a typed line in one tab is
  corrected (a tab's close writes `xschem new_schematic destroy <tab>`, no quit line). The new
  words for the 3 sentences in 2 older look cards: `## Join`.
- **R6 (F7): built.** Rows in a second xschem: P1, P2 (2168: the sheet read there), N1 to N6
  and X1 to X4 (2169: the end of the process and its status; X3 the real box answered `No`
  ends the process at the quit line; X4 answered `Cancel` the process goes on and its own
  `exit 7` ends it with 7). Every child runs under `timeout 60`; N1, X1, X2 and X5 also read
  the time the child took, so a stall is a red. `## Cards` holds the typed steps (a LOOK card and
  four CONFIRM cards), each done once as written at 1366x768 in the user's form: below.
- **R7: done.** `## Join` holds the trap with item E's hunk, the reader's grep, the global
  `::replay_quit(asking)` set at every end, and `tests/property_form/body.tcl`.
- **R8, R9: done** (`## Decisions that are the user's`): four CONFIRM cards, two OPEN cards
  with the driver's recommendation `build` for the second batch, four older open cards of one
  line each; `rule 1619` stays open. Nothing was added to the owed ledger.

### Not done, and what I know is still open

- THE CHOOSER of Tools > `Replay action log...` was not driven in the rehearsal: the cards'
  steps ran with the door's proc given the file (`## Cards`, the two things not done as
  written). R6 asks for the steps as written; this part is open for the closing reader.
- I did not rebuild the first pass's code: rows N1 to N6, I5, I6, P2 hold shapes that were red
  on the first pass by the second reader's runs (`N5`, `T1`, `T3`, `M1`), not by a run of
  mine. My own controls: X1 and X2 (below).
- A stop that R2's words do not reach (by reading the rule, not measured): an EARLIER line of
  a log met again after a LATER rename of the same device (an edit, then a rename; the log
  given a second time, or to the sheet as saved) meets a third name and stops, and the
  sentence names the device the sheet has under the number. Finding the device by name is
  card 2168-2 (OPEN). Issue 2168, Limits.
- Not measured: a proc defined in the replayed file that runs `exit` (it counts as a line of
  the file); a key binding's `exit` during a replay's wait (by reading it is an `eval` frame,
  like the timer's); a log given by a relative path or through a link (`file normalize` on
  both sides, by reading).
- The cards' steps were run at 1366x768 only in this pass (the ruling names that size; the
  first pass ran the box at 1920x1080 too).
- `rule 1619` and issue 1619's Open 4 are not decided; nothing was added to the owed ledger.

### Rows added or changed, and how each was seen red

- 2169, N1 to N6 (both arms; a second xschem without a display): green on the code before
  and here (they hold "as written"). Red on the FIRST PASS's code by the second reader's run
  `N5_after_noq_logedit` (status 124 after its `timeout`); I did not rebuild the first pass to
  see it myself.
- 2169, X1 to X4 (the display arm; a second xschem on the suite's display): X3 and X4 red
  while `replay_quit_of_file` answered 0 for every line (my first cut of it: the box never
  came); X1 and X2 red in a control run with `replay_quit_of_file` answering 1 for everybody
  (the first pass's rule: every `exit` asks): `r/ctl_test_replayed_quit_line_asks_2169.display.out`.
  The tree's file was put back after the control (md5 equal).
- 2169, Q15 and X5: added after that control and not run on other code. Q15 asks, so by
  reading it is red on the code before as Q2 is; X5 holds "as written", so by reading it is
  green on the code before and red under the first pass's rule (the timer's line is at the
  top level).
- 2169, W1 and W2 (without a display; the stand-ins): replace the first pass's W1, which read
  the door's 0 and the line on stderr. Rows Q2 to Q10 now run on a display only (a `skip:`
  line names them on the other arm): without a display nothing is asked.
- 2168, I5, I6: red on the code before only for the cell (`{}` in place of `devices/res`);
  the false stops they hold were the first pass's (the reader's `T3_after_twice`,
  `M1_after_macro`); not rebuilt. I7: red on the code before (group I ends there with `xschem
  getprop: instance not found:R2`: the line edited the other device). I7b: the display.
- 2168, P1, P2: red on the code before (`{R1 2k {} missing}`: the devices have no symbol in
  the fresh xschem; P2 lost R1). P2 on the first pass: the reader's `T1_after_saved_rename`.

### Runs (each behind the guard, one at a time; the last run of each)

- `make -C src` (niced, serial): rc 0, twice (06:17 after R1, R3 and R2; 06:26 after the
  sentence); no new warning in `scheduler.c`.
- The two suites, checks on `--nogui` / the display / `--logdir` / the display at 1366x768:
  `test_replayed_form_line_keeps_cell_2168` 18 / 27 / 29 / 27 (first pass: 13 / 21 / 23);
  `test_replayed_quit_line_asks_2169` 13 / 31 / 31 / 31 (first pass: 15 / 19 / 19). All PASS.
  `skip:` lines: 2168 3 / 1 / 0; 2169 3 / 0 / 0 (the questions, X and T without a display).
- On the code before (`/home/analog/g11z`, `--nogui`, its own binary with my suites): 2169
  N1 to N5 green and N6's value equal to this tree's (the rows hold "as before"); 2168 red K1
  K3 K4 K6 S1 I1 I2 I5 I6, group I ends at I7, P1 P2, then `FATAL: signal 11` at Z1 (its
  scratch folder, left in my copy by that death, removed).
- Control (`r/ctl_*.out`): `replay_quit_of_file` answering 1 for everybody: 2 FAILED (X1,
  X2) of 29 on the display; the file put back, md5 equal.
- The family and the fences, 51 suites, each on the display arm and on `--nogui`
  (`r/fam_display.txt`, `r/fam_nogui.txt`, 06:27 to 06:36, after the last change of `src/`
  but for the tip's sentence): the display 50 PASS; `--nogui` 45 PASS, 5 SKIP (suites that
  need a display). The one that is not PASS: `test_action_log_dispatch` NORESULT without the
  session log on both arms, PASS with `--logdir` (older, not registered, the same on the code
  before: first pass and the second reader). The 51 are the first pass's table and the second
  reader's 14: `prop_form_name_scope_1789`, `prop_form_readonly`, `count_ceiling_2153`,
  `form_frame_in_view_2155`, `more_sentences_in_status_line_1988`,
  `window_opens_inside_screen_1955`, `ase_log_last_line_names_the_door_2014`,
  `file_doors_ask_1959`, `close_other_window_1720`, `given_up_leaves_no_step_1977`,
  `netlist_holds_window_1924`, `ase_run_asks_at_close_1979`,
  `ase_campaign_form_and_close_1966`, `level_file_of_another_session_1999` (all PASS on the
  display arm; on `--nogui` PASS or SKIP as each is built).
- After the last change of any file (`r/final_*.txt`, 06:48 to 06:52), all PASS:
  `test_startup_quiz` 641 (`--nogui`) / 726 (the display); `test_issue_stamp` 102 / 102;
  `test_home_isolation` 123 / 123; `test_registered_banner_1626` 10; `test_no_untitled_litter`
  21 / 21; `test_quit_without_display_2106` 13; `test_replay_door_1619` 63 / 65 / 65
  (`--logdir`); `test_action_log_dispatch` PASS with `--logdir`.
- After a last change of one comment line in the 2169 suite (06:55): 13 / 31 / 31, PASS.
- `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)` (again after the last
  change of an issue file); `info complete` of the quiz bank: 1.
- After the runs: `git status --short` 12 entries, the first pass's; nothing in
  `tests/headless/.scratch`; no autosave file in `xschem_library` or `sky130A` (one `Q1~.sch`,
  left in `xschem_library/examples` by an older suite on the display arm during the family
  run, removed from my copy); `/home/analog/g11z` clean.
- No `kill`. Six of my runs ended at their own `timeout`: the probe `r/fr.tcl` (100 s: my
  stand-in in it raised inside the timer's `exit`), four tries of the look card with the
  chooser (150 s, then 70 s each) and one try of card 2168-1 through File > `Reload` (70 s).
  One process tree at a time; the two chains of suites ran in the background, one after the
  other, and nothing else was started until each had ended.

### In the user's form, the cards as written (1366x768)

Eight sessions, `/home/analog/gbs15/R12/C/reh/logs/t_*.txt` (the start lines as typed, a copy
of the user's settings, the Tip of the day closed by its `Close`):
- `t_rec_form`: Edit Properties on `V1`, `0.1`, `OK`; File > `Quit Xschem`, `No`: the log's last
  line is `xschem exit closewindow force`. `t_rec_exit`: `exit` typed in the Command window:
  the log's last line is `exit`.
- `t_look` (the LOOK card): a wire; the log given to the door: ONE box `Ask Save`,
  406x130+624+369 on 1366x768, whole in view, `Yes`, `Cancel`, `No` each in view; `Cancel`: the
  door answers 0, the title keeps its star, `V1` reads `0.1`, the sentence is in the Command
  window; again, `No`: xschem ends with 0, the saved file as it was.
- `t_c2168_1`: `V1` deleted; the door answers 0, no box, the two lines in the Command window
  (the sentence names `V1, number 5` and says the number is not on the sheet).
- `t_c2168_3`: the box ticked, `0.5`, `OK`: `V1` keeps `0`; the log given to the door: `V1`
  reads `0.1`; the box at the quit line, `Cancel`.
- `t_c2169_2`: the log that ends in `exit`: the same box, `Cancel` stays, `No` ends.
- `t_c2169_3`: a wire, File > `Create new window/tab`, the bench's tab in front: the box,
  `Cancel`: both tabs stand; again, `No`: xschem ends.
- `t_chooser`: `tk_getOpenFile` as the door calls it, by the probe: up whole, cancelled.

### What changed that no ruling asked for

1. The sentence of the third-name stop has new words (R2 asks that it be true; the words
   are mine): `... is not the device this sheet has under that number (<its name>)`.
2. The frame rule sits in `replay_quit_line`, so it also holds for the `exit` branch's own
   call: an `xschem exit closewindow force` run by a timer while a line of the door's file
   waits runs as written (row X5). R3 names the stand-in only.
3. Rows Q2 to Q10 of 2169 run on a display only now (a consequence of R1); row Q15 (a file
   that gives a file to the door: one question per quit line) is new.
4. `replay_quit_arm` takes the file's path; the global list `replay_quit_files` and the proc
   `replay_quit_of_file` are new; `replay_quit_say` is gone.
5. In my folder, not the tree: `reh/run.sh` takes its `timeout` from `RTMO` (default 150).
Before against after, for a user: nothing beyond the rulings. `git status --short` holds the
same 12 entries as at the first hand-back.

### What the closing reader should press

1. THE CHOOSER: Tools > `Replay action log...` in the user's form (the Library Manager up),
   on this code and on the code before: does the chooser come up and take the name. My probe
   could not drive it and I do not know why (`## Cards`); the cards' steps depend on it.
2. R1: without a display and WITHOUT `-q`, a script that ends after the door (the reader's
   `N5` shape): it must end at once with 0 on both trees; the edit in another tab (`N7`).
3. R2: the reader's `T1`, `T3`, `M1` pass and `S1` to `S3` still stop; then an edit BEFORE a
   rename of the same device, the log given twice: it stops at the edit (Limits): is the
   sentence there acceptable until card 2168-2.
4. R3: the reader's `W1`, `W3` (124, no box); a key bound to `exit` pressed while a line of
   the replay waits; `E1` to `E6` again (the real `exit` back); `X1` (`exit 3` as a line of
   the file still ends 0: Limits).
5. R4: nothing on the terminal without a display at either stop (`p3/stop_after`).
6. The join with E: the three-way merge and the grep of `## Join`.
7. The LOOK card by hand at 1366x768: the box and its three buttons.

## Last small pass

11 December 2026, 07:43 to 07:54 by `date` (11 of the 50 minutes). The driver's rulings L1 to
L7 (`/home/analog/gbs15/R12/rulings12_Cc.md`) on the closing reader's report
(`/home/analog/gbs15/driver/verify12_Cc.md`). Where a section above says otherwise, this
section holds. Probes and logs of the pass: `/home/analog/gbs15/R12/C/rc/` (the reader's
rehearsal launcher, copied, on my own throwaway HOME) and `/home/analog/gbs15/R12/C/l/`.

- **L1: built.** The stop for an earlier line of a device met again after its later rename
  STAYS (no pre-scan, no memory of names). Its sentence now states only what is measured:
  `... the instance of this line (R1, number 5): the device this sheet has under that number
  is named R9, and the replay cannot tell whether it is the same device; the line changed
  nothing and the replay stopped here. The numbers are those of the session that wrote the
  log: replay it in an xschem started the same way`. Rows I8 (the reader's `ER_second`: an
  edit, then its rename, the log given twice: the door answers 1, then 0; the stopped line
  changed nothing) and I8b (the sentence, on a display). Issue 2168's Limits say measured,
  with "the code before the round replayed it to the session's end"; open card 2168-2 names
  the shape (the issue's Open 2 and `## Decisions`).
- **L2: built.** In the `apply_properties` branch of `scheduler()`, when the device under the
  line's number does not have the old text's name and a device of that name stands under
  ANOTHER number, the line stops and changes nothing; this is looked at BEFORE the pass for
  the new text's name. The sentence: `... the instance of this line (R1, number 5) stands
  under number 4 in this sheet, and the device under number 5 is named R2; the line changed
  nothing and the replay stopped here. The numbers ...`. Rows I9 (the reader's
  `AN_other_device_has_new_name`: the door answers 0, R2 keeps its value, R1 untouched) and
  I9b (the sentence); the two passes of the first rulings still pass (P2 the saved sheet, I5
  the same log three times with no device of the old name left). Rows I2 and the second half
  of I7b now meet this stop or the third-name one: I7's third-name line was given an old name
  that is on no device (R7), so that it still holds the third-name stop. Issue 2168's Limits
  say what is left (a device placed later takes the freed name: a false stop at the rename's
  line, nothing changed).
- **L3: tried, taken out, an OPEN card.** One line, `update idletasks` in `replay_quit_line`
  just before the question (reached only on a display and for a line of the file). Measured
  in the user's form at 1366x768 with the reader's launcher: before the line the keyboard at
  the box is in `.libmgr.pw.lib.lb` (2 boxes, `rc/logs/look_b0.txt`); with the line the same
  (2 boxes, `rc/logs/look_t1.txt`). Not in the box, so the line is out again (`src/xschem.tcl`
  is as the repair pass left it) and 1920x1080 was not run with it. `ask_save` was not
  touched. The OPEN card is in `## Cards` and the LOOK card says to answer by a click; issue
  2169 is not changed for it (the ruling names a sentence there only if the line is kept). Four more boxes without the line (`look_c_1366`, `look_c_1920`):
  the keyboard is in the Library Manager's list at every one, the box takes the click.
- **L4: done, both seen to work with generated events.** (a) The cards say to move the window
  `Library Manager` aside or to close it before each Tools > `Replay action log...`. I closed
  it by its title bar's button before both choosers of the LOOK card, at 1366x768 and
  1920x1080: both choosers come up whole in view, under nothing, the keyboard in `File
  name:`. (b) The key `w`: it is bound to nothing of its own in the user's settings (the
  Cadence-style set changes `infix_interface` to 0: `w` arms the wire and the first click
  starts it). A generated `w` left `ui_state` 0 because the SHEET did not have the keyboard:
  after the start it is in the Library Manager's list (`rc/logs/wdiag.txt`, `wdiag2.txt`: the
  pointer moved over the sheet is not enough; the sheet given the keyboard, as a click on it
  does, is). I wrote the step as it works: click an empty place of the sheet, `w`, a click, a
  second click, `Esc`; seen in the LOOK card's runs at both sizes (wires 11 to 12) and with
  Tools > `Insert wire`. Not seen: real key presses.
- **L5: done.** Issue 2169's Limits hold the three measured shapes, one line each, and say
  that the proc of the file is measured.
- **L6: done.** `## Join`: sentences 2 and 3 say "through Tools > `Replay action log...`".
  `## Cards` names the cause of my four failed tries at the chooser (my probe's `proc menu`
  replaced Tk's `menu`) and the box `Alert` of File > `Reload`.
- **L7: done, nothing built.** Three OPEN cards in `## Cards` (a session that ends at a
  replayed quit line writes no end into its own log; `replay_action_log_dialog` swallows the
  chooser's errors; the chooser's filter `*.log` hides the session logs), recommendation
  `build` in the session-log item of the next batch.

Runs of this pass, each behind the guard, one at a time, all PASS (`l/last_*.txt`):
`make -C src` rc 0, no new warning in `scheduler.c`. Checks on `--nogui` / the display /
`--logdir`: `test_replayed_form_line_keeps_cell_2168` 20 / 31 / 33;
`test_replayed_quit_line_asks_2169` 13 / 31 / 31; `test_replay_door_1619` 63 / 65 / 65;
`test_quit_without_display_2106` 13; `test_startup_quiz` 641 / 726; `test_issue_stamp`
102 / 102 (`--nogui` / the display); `tclsh tests/headless/issue_stamp.tcl`: `ISSUE-STAMP: ok (0 problems)`.
Red first: on the code before (`/home/analog/g11z`, `--nogui`) group I of 2168 ends at I7,
before I8 and I9; from a control copy without I7 (`l/s2168_control_i8i9.tcl`, its own binary)
I8 and I9 are both red there: the second replay answers 1, and the rename's line answers 1
and edits the device under the number. On the repair pass's code I9's shape passed with no
word (the closing reader's F2) and I8b's sentence was the other one; not rebuilt.
The closing reader's probe `/home/analog/gbs15/R12/Cv/c2/c4.tcl` run on my copy, on a display
(`l/c4_a.out`): `T1_saved_rename`, `T3_first`, `T3_second`, `M1_macro_no_name`, `ER_first`,
`RR_first`, `NN_...` answer 1; `S1_loaded_twice` 0 (not on the sheet); `S2_third_name` 0, now
with the sentence of L2 (R1 stands under another number of that sheet); `ER_second`,
`ER2_saved_sheet`, `RR_second` 0 with the sentence of L1; `AN_other_device_has_new_name` 0
with the sentence of L2, nothing modified.
Changed that no ruling names: nothing in `src/` beyond L1 and L2 (the comment of the branch
with them). In the 2168 suite, rows I7 and I7b were reworded (above). `git status --short`:
the same 12 entries. No `kill`; no run of this pass ended at a `timeout`. Removed from my
copy: three scratch folders left by the code before's death at Z1 (one per run on it); from
my throwaway HOME: one `tb_bandgap~.sch` left by my `w` probe.
