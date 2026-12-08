# 1970 — A notice over the ASE-L status bar is said in the Simulation Log too; a refusal of a key or menu entry of the schematic window is said in its status line too

**STAMP:** `v1 claim=partial tree=ec5d5d852 stamped=2026-12-07 fix=partial open=8`

Item N of the seventh round of the batch `doc/claude/left_1915_batch/`: two cards the user
answered on the evening of 2026-12-07 (issue 1949, Open 3; issue 1947, Open 4). Built in two
passes (a first cut, and a repair pass after the second reader,
`/home/analog/gbs15/driver/verify7_N.md`). The receipt is
`doc/claude/left_1915_batch/receipts/R7-N-fix.md`; the probes and their logs are in
`/home/analog/gbs15/R7/N/`. The suite is
`tests/headless/test_notice_in_log_and_status_field_1970.tcl`.

**The second card is built for the doors named below, not for every sentence** that is said
in the Command window alone: see Open 1.

## What a user did and saw

1. After Simulation > `Netlist and Run` (or `Run`) on a bench that plots, the Waveforms
   window and the Simulation Log come up over the ASE-L window, and a notice over its status
   bar (a netlist without its device OP save cards, the co-simulation supply, a `Run` without
   an edit) is mostly under them.
2. Tools > `OP Analyzer` of the schematic window with no transistor selected answers in the
   Command window alone; in the user's layout that window lies wholly under the schematic
   window, whose own status line stayed empty.

Seen on the code before this change with the suite's rows L2 and F1, and in the user's form
at 1366x768 (`/home/analog/gbs15/R7/N/reh/logs/today_1366.txt`): after Tools > `OP Analyzer`
the status line read `mouse = 690 -880 - selected: 0 path: .`, the Command window was told
the sentence and lay wholly under the schematic window.

## The user's choices

1. "The sentence is said in the Simulation Log too. The log is one of the windows that come
   up in front, and the plots stay in view."
2. "The schematic window's own status field says it too. The Command window keeps the line
   as the record."

## What it does now

**1. The Simulation Log says the notice** (`ase::ui::log_notice`, called by
`ase::ui::run_started` and `ase::ui::run_finished`; `ase::ui::log_notice_again`, called by
`ase::ui::show_log`). Copied from a run of the suite:

> --- ASE-L about this run (not simulator output; not in the log file) ---
> ase: 'bench.sch' was edited after the netlist was written and is not saved: Run simulates
> the netlist as it was written then. To simulate the sheet as it stands, press Netlist and
> Run.

- *Which sentences:* every sentence of the notice that stands over the status bar (issues
  1938, 1949, 1950, 1969), as it stands there. A refusal's sentence is not said in the log.
- *When the run starts* the log has just been emptied and the notice is its first lines.
  **They are the record of that run and stay**: a File > `Save` while the run goes on takes
  the line over the status bar down (as confirmed for issue 1950) and leaves these lines.
- *When the run ends* the notice the run was started with is said again at the END of the
  log, which is what is in view, with every sentence that stands then and was not among
  them. A run with no notice has none.
- *The log window closed and opened again* (Simulation > `Log`) shows the same lines: during
  the run the first lines; after it the first and the last, when the log file it is filled
  from is not newer than that run's end.
- In the user's form at 1366x768 with the real simulator (`reh/logs/m1_1366.txt`, a scratch
  copy of the workarea): `Run` with `V4` deleted and not saved, File > `Save` while the run
  goes on: the line over the bar goes, the log's first two lines stay; after the run
  (`Status: Ready`, no line) the log starts and ends with the notice; closed and opened
  again with Simulation > `Log`, it starts and ends with the notice.
- *Where:* the Simulation Log WINDOW only, never a log file on the disk. Nothing that reads a
  log file sees the lines, and an older log reads as it did.
- The simulator's lines are not wrapped in that window; the notice's lines are.
- In the user's form after a run that plots (`reh/logs/n1_1920.txt`, `reh/logs/n1_1366.txt`,
  the first cut): at 1920x1080 the Simulation Log (857x484 at +1061+558) is under no window
  and ends with the notice, while the line over the status bar is 92 % under the Waveforms
  window.

**2. The schematic window's status line says it** (`xschem::field_say`: `xschem statusmsg
-hold`, the line File > Save on a read-only sheet and the refused way down use). The Command
window is told the whole sentence, once, as before; the status line of the schematic window
gets a short form with the way out first:

| door, pressed in the schematic window | status line |
|---|---|
| Tools > `OP Analyzer`, key 7, nothing (or more than one object) selected | `Select one transistor, then press 7 (OP Analyzer)` |
| the same on a device it cannot open on | `OP Analyzer did not open: ` and the Command window's reason |
| the notes the OP Analyzer says when it opens | `OP Analyzer opened; note: ` and the note |
| the OP Analyzer's `Apply to sheet` | `u on the sheet takes it back: <instance> now has <values> (OP Analyzer, Apply to sheet)` |
| a Results window key with more than one object selected | `Select exactly one device, or nothing, then press the key again (Results window)` |
| the same on an object that is no device | `Select one device instance, or nothing, then press the key again (Results window)` |
| a Results window key with nothing selected (its pick mode) | `Click a device; ESC ends (Results window)` |
| a click on no device in that mode | `Click a device body or press ESC (no device there)` |
| a click that cannot be resolved in that mode | `Press ESC: a click cannot be resolved in this build` |
| the toggle of the view on a cell with no symbol view | `Make a symbol view first: there is none for <cell> (toggle view)` |
| the same on an untitled sheet | `Open a real schematic or symbol first (toggle view)` |
| make symbol on a sheet with no file | `File > Save as first, then make the symbol (this sheet has no file yet)` |

In the user's form, at 1366x768 and at 1920x1080, the status line's label is 874 px wide and
the first short form needs 340 px; the Command window was mapped and wholly under the
schematic window both times. With the Command window closed by hand
(`reh/logs/n2_1366.txt`): the status line reads the short form; the red field at the right
of the status bar keeps what it said before this issue (the first 25 letters of the
sentence).

In the pick mode the status line is narrower (the second reader measured 411 px of the
874): the three short forms of that mode are written to be whole in it, and the pick mode's
line is taken down when the mode ends (ESC, or a device picked), if it still stands
(`rdw::_field_down`, row F6).

The line is given to the status line once, when the door is pressed, never at a redraw. The
editor's own rule takes it down: it is held against the pointer's readout for a moment, the
next click releases it, and what the editor says next stands in its place (a newer held line
replaces an older one; each whole sentence is in the Command window).

## Limits

- The lines in the log are the record of the run. An edit or a save during the run or after
  it moves the line over the status bar and not the lines in the log.
- A log window opened again after the run shows the lines only over the log file of that
  run (a file written since is another run's).
- After a File > `Save` during a run the END of the log says the notice again in the present
  tense (`... was edited after the netlist was written and is not saved ...`), though the
  sheet is saved by then; and a log opened again after the next netlist still shows both.
  The head line says `about this run`; nothing is lost by pressing Save or `Netlist and Run`
  once more (the second reader's P5).
- A campaign's points and `Re-run Point` do not write the lines.
- The status line is one label that cuts what does not fit at its end. The sentences that
  carry a reason, a note or a list of values (rows 2 to 4 of the table) can be longer than
  the label, and what is cut is their end. Only the first short form was measured in the
  user's form.
- Driven by pressing the real door: the OP Analyzer's menu entry and key 7. The rows for the
  Results window key, the toggle of the view and make symbol call the proc the key or the
  entry calls. The OP Analyzer's notes and `Apply to sheet`, and the three sentences of the
  Results window's pick mode, were not driven at all (read from the code).

## Open

1. **Other sentences said in the Command window alone, not done**: the way down's refusals
   (`hi_descend: no views found for ...`, `no view "..." for ...`, `cannot descend into ...`,
   `could not open a new window/tab`), the property form's `master unchanged` sentences,
   `Create device OP .save file: ...`, the Waveform Viewer's own (`ciw_echo` in
   `src/wave_viewer.tcl`), and ASE-L's notes said through `ase::echo`. Which of them should
   get the status line?
2. **At 1366x768 the notice in the log is read from about its 24th column** after a run that
   plots: the Waveforms window lies over the log's left 236 px (the second reader's picture
   `/home/analog/gbs15/R7/Nv/reh/logs/n3_1366_S8.png`). In view: the cure; under the plots:
   whose words they are and the subject. The stacking is the product's as it was. Should
   the log be placed clear of the plots, or the notice's lines be set in from the left?
3. The OP Analyzer's notes when it opens: with several notes the status line holds the last
   one; its own window is then in front. Keep, or leave the notes to the Command window?
4. Should the notice in the log follow the line over the status bar instead of staying as
   the record of the run (built: it stays)?
5. Should a campaign's points say the notice in the log?
6. A log window opened again after the run shows the run's notice also when the line over
   the bar has gone since (the record of the run). Show it only while the line stands?
7. The view toggle's short form names `Make a symbol view first` without the menu entry that
   makes one. Name the entry?
8. The tip-of-the-day question about the status line was extended, not multiplied (one
   question for all the doors of the table).
