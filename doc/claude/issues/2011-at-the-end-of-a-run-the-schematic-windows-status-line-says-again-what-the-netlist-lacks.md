# 2011 — At the end of a run the schematic window's status line says again what the netlist lacks

**STAMP:** `v1 claim=fixed tree=bf872871b stamped=2026-12-08 fix=taken open=4`

Item X of the ninth round of the batch `doc/claude/left_1915_batch/`: one card of the batch's
decision page, answered by the user on the morning of 2026-12-08
(`netlist-lacks-short-form-gone-at-the-end-of-a-run`, option `again`; issue 1989, Limits).
The receipt is `doc/claude/left_1915_batch/receipts/R9-X-fix.md`; the probes and logs are in
`/home/analog/gbs15/R9/X/`. This file describes the last state.

## What a user did and saw

A netlist lacks a device (issue 1989: a sky130 resistor whose `ns` has a brace without its
partner; issue 2012: a device whose line's script fails). When the netlist is written
(`Netlist and Run`, the run key) the schematic window's status line says a short form:
`The netlist lacks R12: stray { or } in ns (see the Command window)`
The editor holds a line a few seconds and the next move of the pointer in the sheet takes
it. So at the end of the run the line read the pointer's place again
(`mouse = 580 -780 - selected: 0 path: .`), and after `Run` of an earlier netlist it had never
been there. At the end of a run the ASE-L session window's line and the last lines of the
Simulation Log say it; in the user's window places those can lie partly under the Waveforms
window, and after the run key the window in front of the user is the schematic window.

Measured on the code before this issue in the user's start
(`/home/analog/gbs15/R8/Xv/logs/q14b.txt`, lines `K`; the suite's rows on that code).

## What it does now

**At the end of a run the short form is said again in the schematic window's status line**:
after `Netlist and Run`, after the run key, and after `Run` of an earlier netlist (where it
is then said for the first time). In the user's start, 1920x1080
(`/home/analog/gbs15/R9/X/logs/r2.txt`): 6 s after `Netlist and Run` the pointer moved in the
sheet and the line read `mouse = 580 -780 - selected: 0 path: .`; at the end of the run it
read `The netlist lacks R12: stray { or } in ns (see the Command window)` again.

- **What is said**: this session's netlist file is asked at that moment (issue 1989: the
  comment travels with the file), and the short form is its answer: one line, with a count
  for several devices
  (`The netlist lacks 2 devices: stray { or } in a value of each (see the Command window)`).
  A netlist that holds every device says nothing: after the cure and the next
  `Netlist and Run` the end of the run leaves the status line alone.
- **Every end**: a run that ended well, one that failed and one ended with Simulation >
  `Stop` (the netlist lacks the device all the same). The status word of the session window
  stays the run's.
- **Where**: the status line of the window that holds the design, **whichever window the
  editor is on then**. At the end of a run the editor is on the Waveforms window (the run
  plots into it); the line is written in the design's window all the same, and the
  Waveforms window's own status line is not touched.
- **With tabs, the design's tab not in view**: the schematic window has ONE status label for
  all its tabs, and it belongs to the tab in view. A tab in view that is another sheet keeps
  its label, its held sentence and its gesture's readout. The line goes into the design
  tab's own record, and the label says it, held anew, when the design's tab comes in front
  (a click on its tab). It never goes up through another tab: a netlist of that other tab
  cannot take it down. After a run that ENDED WELL this state does not last to the line:
  the refresh of the design's annotation at the run's end (issue 0684) brings the design's
  tab in front first, so the label is the design's by then and says the line; a run that
  failed or was stopped leaves the other tab in front.
- **How long it stands**: the editor's own rule for a line it wants read (issue 1970). It is
  held a few seconds against the pointer's readout; after that the next move of the pointer
  in the sheet takes it, and so does a click or the next thing the editor says there.
  Measured: a move of the pointer right after the end left it; a move 6 s later took it.
- **It goes when it has stopped being true**: a netlist asked from that window that holds
  every device (the cure followed, then `Netlist and Run` or Netlist > `Recreate`) takes down
  a short form the status line still reads, with the pointer still; a line of other words is
  left alone. Measured in the user's start before this was built
  (`/home/analog/gbs15/R9/X/logs/r3.txt`, line `B`): after the cure and `Recreate` the line
  over the session window's status bar was down and the schematic window still read
  `The netlist lacks R12: ...`.
- **Never over a newer sentence**: a line the editor still holds in that status line when
  the run ends (said in the last seconds, not released by a click) that reads otherwise is
  left standing, and the short form is not written. The session window's line and the
  Simulation Log say it as before.
- **Nor while something is in hand** in the design's window: a move, a copy, a wire or a
  shape being drawn, a symbol or a text being placed, a selection box, a verb that waits for
  its object. The status line is then that gesture's readout and prompt, and the short form
  is not written.
- **Two session windows on the same bench**: the end of a run of one says the line once in
  the schematic window; the other session window keeps its line over its status bar.
- **`(see the Command window)` holds**: at the netlist the whole sentence is there; `Run` of
  an earlier netlist says it there too (issue 1989).

## Limits

- **`Re-run Point` and a campaign** do not say it in the schematic window at their end: the
  Campaign form's note and the line above the Campaign Results table say it there (issue
  1989).
- **A design that no window holds** (its window was closed while the run went on) has no
  status line to say it in.
- **A newer sentence that is no longer held** (older than the editor's hold, with the
  pointer still) is replaced by the short form, as by anything the editor says next.
- **In the user's saved window place the schematic window's status line lies below the
  screen's edge** on the screens the rehearsal used (1920x1080 and 1366x768, under openbox;
  its own card, left by the user's answer). The line is said there all the same: the
  rehearsal read the label's text, and did not see it in view.
- **The engine's command** `xschem statusmsg -hold` has two new words for this, `-polite`
  (leave a held line of other words, and a gesture under way) and `-win <path>` (the status
  line of that window or tab, whichever the editor is on; a tab that is not in view gets
  its record alone and the label when it comes in front); without them it does and answers
  what it did. With one of them and no text the line is a blank: a polite blank, or a blank
  addressed to that window (before, the words `-polite` or `-win` were the text; no caller
  in the tree passed them).
- **A line owed to a tab is painted only if the tab's record still reads it** when the tab
  comes in front: at a switch to the tab (a click on it, the editor's own switch) and when
  the tab that was in view is closed and this one takes its place (row T3).
- **At the end of a run that ended well the design's tab is brought in front** by the
  refresh of the annotation (older, issue 0684: `ase::ui::annot_refresh_after_run` goes to
  the design's tab and back to where the editor was). With the editor on the Waveforms
  window the schematic window then shows the design, whatever tab the user had in view,
  with a gesture begun there left in that tab. Not changed here: its own card.
- Driven in the user's start with the simulator at 1920x1080 and at 1366x768: `Netlist and
  Run`, `Run`, the run key, a newer sentence held at the end, two session windows. The
  design's tab not in view is held by the suite's rows T1a, T1b, T1c and T2 (a tab in view
  with a held sentence, with a move in hand; a run that ended well; the editor on the other
  tab and that tab's own netlist) and was driven in the user's start with a wire in hand in
  another tab, for a run that ended well and for one ended with Simulation > `Stop`
  (`/home/analog/gbs15/R9/X/logs/r5.txt`). Not driven: a campaign under way, a run
  directory that cannot be written, the session window minimized at the end.

## Open (the user's to decide)

1. **A newer sentence that the editor still holds wins, and so does a gesture under way; the
   short form is then not said at all in the schematic window** for that run. The other way:
   say it when that sentence's hold is over or the gesture has ended (a timer).
2. **Every end says it** (also a run that failed or was stopped). The other way: only a run
   that ended well, where nothing else tells that the result is of another circuit.
3. **`Re-run Point` and a campaign's end** are not doors of this line (Limits). The other
   way: the same line at their end.
4. **With the design in a tab that is not in view**, the line waits in the design tab's
   record and the label says it when that tab comes in front (the driver's ruling on the
   second reader's finding). The other way that was built first: the window's one label
   says it at once, over the other tab's line.
