# 1780 — the Waveform Viewer cannot draw a new result beside the one it shows

**STAMP:** `v1 claim=fixed tree=b308680e8 stamped=2026-11-26 fix=taken open=7 by=driver-1780`

Asked for by the user on 2026-11-26 and built the same day: Alt-Shift-P in the Waveform
Viewer draws the result in view beside what each waveform shows, and Results > Select in
ASE-L no longer plots. An independent review found 32 defects, 24 of them distinct, a second
pass on the repaired code 18 more, 14 distinct, and a last check on the code that went to
the gate four more; they are listed under "The review" with what was done about each. The
user ruled the builder's fifth choice the same day: a Direct Plot leaves every waveform
where it is (section "The fifth choice, ruled"); a review of that change found nine things,
fixed or recorded under "The review of the fifth choice". That work was done in another
clone of this tree and brought here, where it was reviewed once more ("Brought into this
tree"). Seven things are open, listed under "Open".

## What the user wrote

> add support for Alt-Shift-P in Waveform Viewer which will plot the latest waveforms from
> currently loaded (note that when a simulation completes, it becomes the de-factor
> currently loaded sim - but in OVERLAY mode. Meaning - if user did a sim and then loaded a
> saved sim result, that one is the currently-loaded sim, but, after that, pressing
> netlist-and-run to generate a new sim result means that one IS the currently-loaded sim).
> Naturally, this only makes sense for the case that the user had turned OFF auto-plot of
> waveforms upon sim completion. If that is not the case and Waveform Viewer already has
> latest sim results for ALL shown waveforms, then she gets a Pop Up saying latest already
> shown because of (specify where in Menu the option is located) auto-plot. Overlay means
> that, in each strip, the new version of the waveform will be plotted in a slightly
> different color.

## What was asked back, and the answers

Three questions were put before anything was built (2026-11-26).

1. **Pressed again after another run: every version, or the last two?** Answer: every
   version. Each press adds the newest in a further step of the colour; Ctrl-R goes back to
   one.
2. **Only the waveforms in the viewer, or ASE-L's ticked outputs that are not shown too?**
   Answer: the waveforms shown only.
3. **Results > Select redraws every waveform from the selected result at once, so the key
   would find nothing to overlay after a select. Leave it, or keep the plots when Auto Plot
   is off?** Answer, in the user's words: "I didn't know about this. Selecting a simulation
   result using Results > Select should NOT automatically plot waveforms. That should only
   happen after a sim finishes with auto-plot option ticked. Thanks for notifying. Update as
   I say. Selecting should not plot. If user selects a saved result, she must also press
   plot button to have new results plotted. Alt-Shift-P then overlays the saved result on
   it, and Ctrl-R replaces with it - "it" being new just selected result".

## What was built

Spec: `doc/claude/specs/waveform_viewer.md`, "Overlay Latest". FAQ Q112. Guide:
`doc/waveform_viewer_guide.html`, the row of Alt-Shift-P in §9.1.

- **The key.** Alt-Shift-P on the viewer's `WaveViewer` bind tag
  (`wviewer::install_default_binds`), the same chord with Caps Lock on, and **File >
  Overlay Latest** showing it.
- **What it overlays** is what Ctrl-R reads (`wviewer::reload_source`): the result the
  window's ASE-L session has in view. A finished run puts the latest run in view; a saved
  result, or a file picked by path, chosen with Results > Select stays in view until the
  next run.
- **What it does** (`wviewer::overlay_latest`). When the viewer's data is not that result,
  every trace that has data is kept on what it shows and the result is read. Then every
  waveform none of whose versions follows the result gets a new trace in its strip that
  shows it, in the same layer and a shade. One undo step, one sentence, one replayable log
  line.
- **The shade** is part of the trace's colour token on the strip (`4+40`): `draw_graph()`
  reads it and `graph_shade()` paints the trace that far towards white or black. The
  shades of the first, second, ... later version are the rc variable
  `wviewer_overlay_shades` (default `40 -35 65 -60`; commented out in
  `src/cadence_style_rc`).
- **Which version is which.** The earlier versions' legend names end in the time their
  data was written, in the day too when it is not today's, or in the name a saved result
  was saved under; the cursor read-out and the Delete dialog name them the same way.
- **The versions stay on their data** when a door that knows nothing of them loads (a
  finished run under Append). A Direct Plot after another run leaves every waveform on
  its data since the user's ruling of the fifth choice ("The fifth choice, ruled").
- **Back to one version of each**: Ctrl-R, ASE-L's plot button, a saved state, and a model
  that comes back out of the undo history after its kept data is gone. The trace that
  stays is drawn in its layer's own colour.
- **The pop-up** (`wviewer::notice`), a small window that is not modal, when there is
  nothing to overlay: every waveform is on the result (it names Results > Auto Plot
  Outputs After Simulation when a finished run's plot is why), no waveform is plotted, or
  the result's file holds none of the analysis the waveforms show.
- **Results > Select plots nothing** (`ase::ui::rsel_commit`). The waveforms are pinned to
  the data they show before the selected result becomes current, ASE-L's own traces
  included; the dialog's status and the CIW name the gestures that bring the selected
  result in.

## Found on the way

- **`expr` hands `+40` back as 40.** The shade of a later version was written without its
  sign, which `draw_graph()` reads as no shade. Found by the suite's first run; the sign is
  put on outside `expr` (row `OP1`).
- **A parameter named like a local.** `wviewer::hold_manual` has a local `all`; the new
  argument of that name was overwritten by it and every key press ended in a background
  error. The argument is `every` (row `OV2`).
- **The bold trace moved to the wrong trace after Ctrl-R.** Taking a later version out
  renumbers the traces after it in the model, and the fold of the load that follows read
  the strips' old numbers back over it. The strips are folded before a version goes and
  rebuilt at once after (`wviewer::unpin_and_tidy`; row `OV16`, found when the row was
  written).
- **Two quiz proofs named lines that moved** (`ase-replace-keeps-hand-plots`: the legend
  cue's format is in `wviewer::when_text` now; `wave-reload-ctrl-r`: its explanation said
  no trace is removed). Both follow.
- **The number.** The work began as issue 1773, the number both this clone's pointer and
  `~/private/xschem-private`'s read that morning. A worktree of that clone took 1773 an
  hour later, before anything was recorded here; the review found it (P5), and the work
  was renumbered to 1780 before it was committed, leaving 1774 to 1779 to that clone
  (`NUMBERING.md`).

## The review

Three reviewers read the change with one lens each (which data a trace shows; what the
user gets against their words; the painter, the rest of the tree and the rows), ran their
own scenarios in copies of the tree, and a second agent tried to reproduce every finding.
**32 findings, all 32 confirmed, 24 distinct.** 22 were repaired or answered (D4 in part),
each behaviour with a row; U7 is left as it is and said in the guide; P9 is not this change. Ids are the reviewers' (D data, U user, P painter).

| finding | what was wrong | what was done | rows |
|---|---|---|---|
| D1, U2 | going back and forth between a saved result and the last run gave a waveform the same data a second time, in another shade, at every round | a waveform with ANY version that follows the result gets none (only the latest version was asked); a kept version on the very data loaded again loses its pin, whichever version it is; the dialog says the waveforms stayed only when one of them does not show the selected result | `OP3`, `OV18` |
| D2 | a file picked by path in Results > Select could be shown by none of the three gestures the dialog named: before this issue the select itself drew it | the dialog notes the file and the analysis of the row it selected, and Ctrl-R and Alt-Shift-P read that until the next run; the sentence names the plot button only where the plot button reads the selected result | `OV19` |
| U1, D5, P3, U5 | another analysis: a false sentence ("the waveforms are of the ac analysis" over transient ones), an overlay refused though the file held the analysis shown, a saved transient that Ctrl-R read "as its ac analysis" | the analysis the waveforms show decides how the result's file is read; Ctrl-R reads a selected row as its own analysis; the one sentence left is said when the file holds none of the analysis shown | `OV12`, `OV20` |
| D3 | a finished run of another analysis took the pins off and left each waveform as one curve drawn twice, which Ctrl-R and the plot button never removed | the later versions go where the pins come off, and Ctrl-R and the plot button look for them with nothing kept too | `OV16`, `OV21` |
| D4 | a Direct Plot after another run moved the version that followed the result to the new data: the run it was drawn from was gone | a load made by any door keeps the versions on their data first; a waveform with ONE version follows such a load as before (left: "Known, and left"). Since the ruling of the fifth choice a Direct Plot keeps every waveform ("The fifth choice, ruled") | `OV22`, `OV30` |
| D6 | each Results > Select round trip left one more copy of a result in memory, named by no trace | the kept copies no trace names are unloaded, and the selected database stays current | `OV18` |
| D7 | a pasted copy of a later version kept its family number: where it landed it counted as a version of another waveform, and Ctrl-R deleted it | a pasted copy carries no mark | `OV21` |
| D8, P4, U6 | a later version left alone (its first trace deleted, or moved to another strip) kept its shade for good, into saved states | a trace that is the only version of its waveform in its strip and is not kept is an ordinary trace again | `OP4`, `OV21` |
| D9 | after a read that failed, a kept version's legend said `@earlier`, so two versions had one name; a trace of a file loaded beside the result was given the result's time | a kept trace's time is read from what was noted of its own database at its load | `OV23` |
| D10 | the scripting door `wviewer::display_raw` noted a file's state when the engine had only switched to its copy in memory: the key then said the latest result was shown over older data | it notes only what the engine read | `OV23` |
| D11, P8, U12 | arms of the new code that no row ran; one of them read the result, pinned a trace and logged nothing; an undo point was taken in a tab the press did not change | rows for them; a press that read is logged; the undo point is taken when the tab shown gains a version. Still run by hand only: listed under "Not checked" | `OV23`, `OV25` |
| P1 | a white trace's later version was painted white: a shade towards white of white | a colour with no room that way goes the other way | `OV24` |
| P2 | the cursor read-out bar and the Delete dialog named every version of a waveform alike | both carry the legend's cue | `OV23`; `GG18` of `test_ase_plot_difference_1727` |
| P5 | the issue number was taken by another checkout | renumbered to 1780 ("Found on the way") | |
| P6 | two rows turned on the clock (a suite started just before midnight); two runs of an earlier day within a minute had one legend name | the rows take both forms of the cue; the form for another day carries seconds | `OP5` |
| P7 | a row about "no shade left in the layer" could not fail | the row is gone; the pixel rows that follow it are the fence (breaks `c2`, `c5`) | `OV5`, `OV7` |
| P9 | two reds in neighbouring suites | not this change: `test_wave_sigbrowser_keys` (not registered) is red at the commit before on rows BK22, BK29 and BK31; the red of `test_selection_dim_1769` in one reviewer's batch of 22 suites on one display did not happen again in the second reviewer's | |
| U3 | the pop-up blamed Auto Plot when a reload or the plot button was why the waveforms were current, and called a selected saved result "the latest" | it blames the option only when a finished run's plot put the data there and the option is still ticked; a result chosen in the dialog is "the result in view" | `OV25` |
| U4 | the pop-up took the keyboard, and swallowed the Ctrl-R its own sentence recommends | it asks for no focus; typed on it, Ctrl-R and Alt-Shift-P do what they do in the viewer, any other key closes it | `OV25` |
| U7 | after a select, a finished run under Append leaves the kept traces on the data they show, against the guide's sentence | the guide and the spec say so (left: "Known, and left") | |
| U8 | a select drew a trace that had had no data, under a sentence that said nothing moved | every trace that named no database is pinned, one with nothing to show too | `OV25` |
| U9 | five sentences in the guide, a quiz explanation, two specs and a comment that the code did not make true | corrected | |
| U10 | Reload's sentence counted, as "showing the result again", traces it then took out | it counts the ones that stay | `OV7` |
| U11 | row GH2 of `test_wave_grid` did not see a default bound through a variable | row `GH2b` names the two such places; the Caps Lock form is bound only while the key is the overlay's | `GH2b`, `OV1` |

### The second pass, on the repaired code

One agent ran every finding of the first review again on the repaired tree; another read
what the repairs changed and attacked it; a third and a fourth reproduced what the two
reported. **The first review's 32: gone, or left as documented, except where the table
below says otherwise. 18 new findings, all confirmed, 14 distinct**: nine of them in what
the repairs had added, three that had been there since the first build (R3/X7, R4, X9),
two about records (R6, R8). All 14 were dealt with.

| finding | what was wrong | what was done | rows |
|---|---|---|---|
| R1 | after a saved result of another analysis was selected, the plot button drew ASE-L's row as a sliver on the old axis and left the hand trace behind; the small window promised the plot button and named the saved result by the run's file name | the plot button reads a selected saved result or last run as the analysis of the row the dialog chose; the window names the saved result and promises Ctrl-R alone | `OV27` |
| R2, X4 | after a select round trip `u` brought a trace back on other data: the kept copy its model was pinned to had been unloaded (by the repair of D6), and kept again under a new name | a copy the undo history is pinned to is not unloaded, and a file state that is kept again gets the kept name it had (taken out once as unreachable and put back: finding L3) | `OV18`, `OV26`, `OV29` |
| R3, X7 | after a select, a file typed into the viewer's Location bar moved no waveform | the bar takes the pins off before it loads and puts them back when the engine refuses the file | `OV26` |
| R4 | the dialog's Loaded list had a row for the kept copy, and selecting it said "No such result file '...@held1'" | a kept copy is no row of that list | `OV26` |
| R5, X5 | the three gestures disagreed on the analysis: after the key drew a new AC run beside an AC waveform, Ctrl-R put the transient on that strip; after the plot button, the row the dialog had chosen still ruled Ctrl-R | Ctrl-R reads the analysis the waveforms show unless the dialog chose the row; the plot button reads the row the dialog chose | `OV20`, `OV27` |
| R6 | arms of the new code no row ran | rows for the two sentences about another analysis and for the dialog's note; the rest is listed under "Not checked" | `OP6`, `OV27` |
| R7, X6 | a black trace's first and fourth later versions were one grey: the repair of P1 used one amount for both ends | 20 less far when the shade was towards white, 20 further when it was towards black | `OV24` |
| R8 | the change had no issue file and no entry in the owed ledger | this file; a rule and a look entry | |
| X1 | after a select round trip the Signal Browser plotted a signal from another database than the one its header named: its list was read before the kept copy was named or unloaded | it is read again after | `OV26` |
| X2 | Tab typed on the small window raised a background error: Tk's own Tab binding ran on the window that had just been destroyed | every key binding of the window ends the event there | `OV25` |
| X3 | a later version of ASE-L's row in a tab or subwindow that was not the target moved to the new run at a finished run under Replace, when a trace made by hand stood in the window | that run's keep covers every version of a waveform | `OV28` |
| X8 | the small window blamed Auto Plot after a Direct Plot had moved the waveforms | a Direct Plot and a Plot Difference say that they loaded | `OV28` |
| X9 | a trace kept on the run that was then saved got the saved copy as a second, identical curve | a saved copy of the kept result counts as the same data | `OV17`, `OV28` |
| X10 | four sentences in the guide and three specs | corrected | |

### The last check, on the code that went to the gate

While the full regression ran on the repaired tree, one agent ran the second pass's 18
findings again and attacked what its repairs had added, in a copy of its own. **The 18:
gone. Four new findings**, each run again by the builder with the agent's own script
before and after its repair, and each with a row. The regression was then run a second
time, on the tree as committed.

| finding | what was wrong | what was done | rows |
|---|---|---|---|
| L1 | Ctrl-R no longer brought the waveforms to a run of another analysis (AC waveforms; the session's analyses changed and the new file holds a transient alone): the read was refused and nothing moved, under a small window that says "Ctrl-R replaces the waveforms with that result". The repair of R5/X5 had left no way back to the analysis ASE-L names | when the file holds none of the analysis shown, Ctrl-R reads it as the analysis ASE-L names | `OV29` |
| L2 | a finished run under Replace fitted the X window of ASE-L's strip again when its row had versions, against the ruling of issue 1733. The repair of X3 pins every version before the view is read, so the row that came back shared no trace with the strip that was zoomed; with no trace made by hand in the window the zoom had been lost since the first review's repairs | the view on screen and the stored views are matched with ASE-L's kept traces named as before the pin (`wviewer::recs_owned_plain`); the same holds for a row kept by Results > Select | `OP7`, `OV29` |
| L3 | after a reload between two selects, `u` turned a kept waveform into the saved result, with no cue. The code that gives a file state kept again the kept name it had (`wviewer::held_name_new`, the repair of R2/X4) had been taken out an hour before as unreachable, because break `m2` turned no row red: the sweep spares the copies the undo history names, but a load drops them | the code is back, with the rows that reach it at two of its three callers | `OV29` |
| L4 | the Super key, AltGr, Hyper and Scroll Lock typed alone closed the small window, against "a modifier alone does nothing" | one test for a modifier or a lock key (`wviewer::key_is_modifier`) | `OP7`, `OV29` |

The second run of the neighbouring suites then caught the repair of L2 itself: its line
stood inside a block that row `GX9` of `test_wave_grid` reads as text, and was moved below
it.

## Rows

`tests/headless/test_wave_overlay_latest_1780.tcl`, registered in `hcases` and `dcases`.
How many checks each arm runs is the suite's own `RESULT:` line (62 without a display and
276 with one at `b308680e8`; 77 and 356 with the ruling of the fifth choice, its
review and the repairs made here, measured on 2026-11-26).

| band | what it holds |
|---|---|
| OP1 | the shades: the default list, an rc list, a list that is no list |
| OP2 | a trace's shade rides its colour token on the strip, and only a shade the engine reads |
| OP3 | which waveforms get a later version: one with every version kept; none when a version follows the result; the pin off when the kept data is the data loaded again; another analysis, a net the result lacks, an expression, a file of its own, ASE-L's own trace, the family numbers |
| OP4 | the later versions go when every version shows the same data; a trace left alone is an ordinary trace again; what is saved holds none |
| OP5 | the legend cue: a saved result by its name, another day by its date and time |
| OP6 | what the dialog chose last, while it is the session's selection; which gestures the dialog names |
| OP7 | which keys are a modifier or a lock key; ASE-L's kept traces named as before the pin, for the matching of a view |
| OV1 | the key, its Caps Lock form (which follows the key), the menu entry |
| OV2 | after a run that plotted nothing: a real Alt-Shift-P adds the new run beside the old one in every strip, in a shade; one undo step, one sentence, one log line |
| OV3 | pressed again with nothing new: the small window, nothing changed, nothing logged |
| OV4 | another run and the key again: three versions |
| OV5 | the screen: the layer's own colour and both shades are painted, by pixel count |
| OV6 | `u` and `U` across the last press |
| OV7 | Ctrl-R goes back to one version of each, in its own colour; its sentence; `u` after it |
| OV8 | after a finished run that plotted: only the trace made by hand gets a version; the window names ASE-L's menu entry; one window, Return and Escape |
| OV9 | ASE-L's plot button after an overlay: one version of each |
| OV10 | Results > Select plots nothing and keeps the zoom; the status sentence; Alt-Shift-P overlays the saved result; Ctrl-R replaces with it |
| OV11 | selecting the result the plots show again takes the pins off |
| OV12 | a file that holds none of the analysis shown; no waveform; a live run; a read that fails; the file as it was read; no file; no window |
| OV13 | a zoom is kept; an expression gets its version; a net the result lacks is left and counted |
| OV14 | a second tab gets its versions; a saved state holds one version; Ctrl-R in one tab tidies the other |
| OV15 | the doors that read a file into the viewer by hand: the key knows what they read |
| OV16 | the trace highlight and the bold trace follow their trace when a version before it goes, with something kept and with nothing kept |
| OV17 | another file with the result's time and size is not the result |
| OV18 | back and forth between a saved result and the last run adds nothing twice and leaves no copy in memory |
| OV19 | a file picked by path in the dialog is what the keys read, until the next run |
| OV20 | the analysis the waveforms show decides how the result is read; the row the dialog chose; a saved transient under a session that plots AC |
| OV21 | a later version left alone; a pasted version; a finished run of another analysis |
| OV22 | a Direct Plot after another run leaves every waveform on its data (the ruling of the fifth choice); a load that keeps the versions alone (`wviewer::attach_raw`, the load of a finished run's plot under Append) leaves the versions on their data, also when it reads nothing, and a waveform with one version follows it |
| OV23 | the legend cue after a failed read; the read-out and the Delete dialog; a failed Ctrl-R with versions; a press that only read; the undo point; a file loaded beside the result; the scripting door |
| OV24 | a colour with no room towards white or black |
| OV25 | what the small window blames; its keyboard, Tab included; a trace with no data at a select |
| OV26 | `u` after a select round trip; the dialog's Loaded list; the Signal Browser; the viewer's Location bar after a select |
| OV27 | Ctrl-R, the key and the plot button read one analysis; the row the dialog chose against the analysis shown; a window that shows two; a saved result of another analysis |
| OV28 | a version in a tab that is not shown at a finished run under Replace; who is blamed after a Direct Plot; a saved copy of the kept run |
| OV29 | Ctrl-R when the file holds none of the analysis shown, and who loaded after it; the zoom and the ranges of ASE-L's strips across a finished run under Replace, for rows with versions and a row kept by a select; `u` after a reload between two selects; the kept name of a saved result kept twice; the Super key and AltGr on the small window |
| OP8 | (both arms) whether a plot sent from the schematic keeps the waveforms before it reads (`wviewer::plot_keep_wanted`), and the two procs' arguments |
| OV30 | the user's own scenario of the fifth choice: OUT and IN from run 1, Auto Plot off, run 2, a Direct Plot of VB; a zoom kept across it; the cue; one undo step, `u` and `U`; Alt-Shift-P; Ctrl-R; the viewer on the latest run already, after a select of the last run too; an empty viewer; a read that finds nothing; another analysis; no run yet, with nothing loaded (the trace queued, then brought to the run by the plot button) and with a file loaded by hand; the difference of two nets |
| OV31 | the same by the real gesture: `src/cadence_style_rc`'s Ctrl-4 on the design canvas, a real click on a wire, ESC; a real `u` on the viewer |
| OP9 | (both arms) the pure halves of the review of the fifth choice and of the repairs made here: the analysis a read brings; a kept trace read as a trace of the data in view, also for a path the node grammar cannot carry; the view of a marked strip; the undo steps pinned as the model, also a step pinned to a copy that is gone |
| OV32 | the review of the fifth choice: the zoom a fresh strip joins and the Y of a kept strip; a re-run whose file has the same time and size; `u` past the keep and a load after it; a session that names no analysis |
| OV33 | the repairs made when the change was brought into this tree: `u` past a second keep; a results directory with a space in its name; a load by hand, which is not timed; the records a closed window and a closed session leave |

Other suites that moved with it: `test_wave_grid` (`GH0`: 23 keys, 18 accelerators;
`GH2b`; the census of rebuild sites `GX1`/`GX4` holds `overlay_latest` and
`unpin_and_tidy`; the census of data loaders `GZP33` holds `held_sweep`),
`test_wave_sigbrowser` (`BT09`), `test_wave_reload_1766` (`RL1`: Overlay Latest stands
between Reload and the separator), `test_ase_replace_keeps_1765` (`RK19`: a time is
unknown only for data of which nothing was noted), `test_ase_plot_difference_1727`
(`GG18`: the read-out bar names a kept difference with its time), `test_startup_quiz` (the
two proofs above, and the new question `wave-overlay-latest`), and two suites the
regression does not run, `test_wave_sigbrowser_i12` (`BX13`) and
`test_wave_sigbrowser_keys` (`BK10`). The ruling of the fifth choice moved
`test_ase_plot_outputs` (`PV2`, and its review `PV4`), `test_ase_plot_difference_1727` (`GS3`, `GJ1`, `GJ3`,
`GG8`) and `test_ase_cosim` (`WV9`, not registered): "The fifth choice, ruled".

## Breaks

Each is one change to the code, run in a copy of the tree against this suite on both
arms, the binary rebuilt for a change in C (2026-11-26, on the code as committed).
**152 breaks, 152 turn at least one row red.** The table was made four times. Before the
review: 78 breaks, three turned no row red, and `OV15`, `OV16` and `OV17` were tightened
for them. After the first review's repairs: 120; four turned none (`t25`, `t45`, `n5`,
`n17`) and each got a row (in `OV25`, `OV16`, `OV16`, `OV20`). After the second pass's
repairs: 135, and a 136th, `m2`, that turned none; the code it broke was taken out as
unreachable, which was wrong (finding L3). On the code as committed, after the last
check: the 135 (four of them rewritten for the changed text), `m2` again and 16 for the
last repairs, all run again. Two turned none at first: `p4`, which got the two-row case
of `OV29`, and `m6`, which the repair of L1 had masked in the row that used to catch it
(a file that holds one analysis) and which got a row in `OV27` on a file that holds
both. The table below is that last run, made at `b308680e8`, before the ruling of the
fifth choice; the breaks of that ruling's change are in "The fifth choice, ruled".

| | what was broken | rows that turn red |
|---|---|---|
| c1 | the painter does not read a shade off a colour token | OV5, OV6 |
| c2 | the shade is not taken out when its node is drawn | OV7 |
| c3 | a shade below zero goes towards white too | OV5, OV24 |
| c4 | taking a shade out leaves it in the colour table | OV5, OV6, OV24 |
| c5 | taking a shade out leaves it in the layer GC | OV7, OV21 |
| c6 | the shade is not put into the layer GC, so the curve keeps the own colour | OV5 |
| c7 | the amount of the shade is ignored | OV5, OV24 |
| c8 | a colour with no room towards white keeps a shade that cannot be seen | OV24 |
| c9 | one amount for both ends: a black trace has one grey for two versions | OV24 |
| t1 | the strip does not carry the shade | OP2, OV5, OV6, OV21 |
| t2 | a shade above zero is written without its sign | OP1, OP3, OV2, OV4, OV5, OV6, OV8, OV10, OV14, OV16, OV18, OV19, OV20, OV21, OV23, OV25, OV28, OV29, OV15 |
| t3 | the reader's fallback is another list than the declared default | OP1 |
| t4 | a zero or a percent past 95 in the rc list is taken | OP1 |
| t5 | any shade word is written to the strip | OP2 |
| t7 | a later version carries no shade | OP3, OV2, OV4, OV5, OV6, OV8, OV10, OV14, OV16, OV18, OV19, OV20, OV21, OV23, OV25, OV28, OV29, OV15 |
| t8 | the first trace takes no family mark | OP3, OV3, OV4, OV6, OV7, OV8, OV9, OV10, OV11, OV14, OV16, OV18, OV19, OV20, OV21, OV22, OV23, OV25, OV27, OV29 |
| t11 | a trace of a net the result lacks gets a version | OP3, OV13, OV23 |
| t12 | the later version is put first in its strip, not last | OP3, OV2, OV4, OV6, OV8, OV10, OV13, OV14, OV16, OV18, OV19, OV20, OV21, OV22, OV23, OV25, OV28, OV29, OV15 |
| t15 | family numbers start again at 1 | OP3 |
| t16 | nothing is kept before the result is read | OV2, OV4, OV5, OV6, OV7, OV13, OV14, OV16, OV20, OV21, OV22, OV23, OV25, OV27, OV28, OV29, OV15 |
| t17 | only the traces made by hand are kept before the result is read | OV2, OV4, OV6, OV7, OV13, OV14, OV16, OV20, OV21, OV23, OV25, OV28, OV29 |
| t19 | the overlay is not logged | OV2, OV8 |
| t20 | an expression's later version is not computed | OV13 |
| t21 | the rebuild after the versions fits every strip again | OV13 |
| t22 | the small window never opens | OV3, OV8, OV11, OV12, OV18, OV23, OV25, OV27, OV28, OV29, OV15 |
| t23 | the small window's sentence does not go to the CIW | OV3 |
| t26 | the key reads while a run is live | OV12 |
| t29 | an empty window is not told from one with waveforms | OV12 |
| t30 | Alt-Shift-P is not bound | OV1, OV2, OV3, OV4, OV5, OV6, OV7, OV8, OV10, OV11, OV12, OV13, OV14, OV16, OV18, OV19, OV20, OV21, OV22, OV23, OV25, OV27, OV28, OV29, OV17, OV15 |
| t31 | the Caps Lock form of the chord is not bound | OV1 |
| t32 | the key travels on to the tags below | OV1 |
| t33 | the File menu has no Overlay Latest | OV1, OV8 |
| t33b | the menu entry shows no key | OV1 |
| t34 | the versions are added to the tab shown only | OV14, OV23 |
| t36 | the latest version stays and the first trace goes | OP4, OV7, OV27 |
| t37 | a version still kept on an earlier result goes too | OP4, OV6, OV7, OV18 |
| t38 | the first trace keeps its family mark when it is alone again | OP4, OV7, OV9, OV14, OV16, OV21 |
| t39 | a saved state keeps the later versions | OP4, OV14 |
| t40 | the snapshot is not written through saved_graphs | OP4, OV14 |
| t41 | the tab records are not written through saved_graphs | OP4, OV14 |
| t42 | a model out of the undo history keeps versions that show the same data | OV7 |
| t43 | the tabs that are not shown keep their later versions | OV14 |
| t44 | the trace highlights do not follow their traces | OV16 |
| t47 | Reload's sentence does not count the versions taken out | OV7, OV27 |
| t48 | a trace kept on a saved result does not say its name | OP5, OV11, OV18 |
| t49 | data of another day says the time of day only | OP5 |
| t50 | a saved name the strip cannot carry is used all the same | OP5 |
| t52 | nothing is read before the select | OV10, OV11, OV18, OV19, OV20, OV25, OV26, OV27, OV28, OV29 |
| t53 | the select's rebuild fits every strip again | OV10 |
| t56 | nothing is noted of the database the select made current | OV11, OV18, OV26, OV17 |
| t59 | the select keeps even when the data in view did not move | OV11 |
| t60 | the kept name does not take the note of its database with it (select) | OV11, OV18, OV20, OV26, OV17 |
| t61 | a load does not note what it read | OV3, OV8, OV12, OV18, OV20, OV23, OV25, OV26, OV28, OV29, OV17 |
| t62 | the kept name does not take the note of its database with it (the key) | OV12, OV28, OV17 |
| t63 | a name given back does not take its note back | OV12 |
| t64 | the file written again is taken for the data shown | OV2, OV4, OV5, OV6, OV7, OV12, OV13, OV14, OV16, OV20, OV21, OV22, OV23, OV25, OV27, OV28, OV29, OV15 |
| t65 | another file with the same time and size is taken for the data shown | OV17 |
| t66 | a restore does not note what it read | OV15 |
| t67 | the Location bar does not note what it read | OV15 |
| t6 | a later version carries no version number | OP3, OV2, OV4, OV5, OV6, OV8, OV10, OV13, OV14, OV16, OV18, OV19, OV21, OV22, OV23, OV25, OV28, OV29, OV15 |
| t9 | a version kept on the very data loaded again is not unpinned: the waveform gets that data twice | OP3, OV20, OV17 |
| t10 | a trace kept on another analysis gets a version | OP3, OV27 |
| t13 | the first version counts as the latest | OP3, OV4, OV5, OV8, OV22, OV23, OV25 |
| t14 | a trace of a file that is not loaded any more gets a version | OP3, OV23 |
| t18 | the versions are no undo step | OV2, OV6 |
| t24 | the window never names ASE-L's option | OV8, OV25 |
| t25 | the window names ASE-L's option whatever it is set to | OV25 |
| t27 | the result is read as the analysis ASE-L names, whatever the waveforms show | OV12, OV20, OV27, OV29 |
| t28 | a read that found nothing is taken for one that read | OV12, OV27, OV29 |
| t35 | Ctrl-R and the plot button leave the later versions in | OV7, OV9, OV10, OV11, OV14, OV16, OV19, OV21, OV27, OV29 |
| t45 | the strips are not folded before the later versions go | OV16 |
| t46 | the strips are not rebuilt when the later versions go | OV16 |
| t51 | the select does not keep the plots (it plots, as before) | OV10, OV11, OV18, OV19, OV20, OV25, OV26, OV27, OV28, OV29 |
| t57 | a trace kept on the data just selected again stays kept | OV11, OV18, OV26, OV17 |
| t54 | the dialog's status does not say the waveforms stayed | OV10, OV18, OV19, OV20, OV25 |
| t55 | the CIW does not say the waveforms stayed | OV10 |
| t58 | the select keeps the traces made by hand only (ASE-L's own follow) | OV10, OV11, OV18, OV19, OV20, OV26, OV27, OV28, OV29 |
| t68 | the scripting door notes the file even when the engine did not read it | OV23 |
| t68b | the scripting door never notes what it read | OV15 |
| t69 | a keep of every trace leaves ASE-L's own out | OV2, OV4, OV6, OV7, OV10, OV11, OV13, OV14, OV16, OV18, OV19, OV20, OV21, OV23, OV25, OV26, OV27, OV28, OV29 |
| t70 | a keep of the versions alone pins every trace | OV22 |
| n1 | only the latest version is asked whether it follows the result | OP3, OV18, OV19, OV20, OV21, OV22, OV23, OV25, OV26, OV27, OV28, OV29, OV17, OV15 |
| n2 | only the latest version is asked whether its data is the data loaded again | OP3 |
| n3 | a later version left alone keeps its marks and its shade | OP4, OV21 |
| n4 | a kept version left alone loses its marks | OP4 |
| n5 | with nothing kept, Ctrl-R and the plot button leave versions that show the same data | OV16 |
| n6 | a finished run of another analysis leaves each waveform drawn twice | OV21 |
| n7 | a load made by another door moves the version that follows the result | OV22 |
| n8 | the keep made at a load is not settled | OV22 |
| n9 | a kept version's time is the window's, not its own data's | OV23 |
| n10 | a select pins only the traces that have data: an empty one is plotted by it | OV25 |
| n12 | the kept copies no trace names are left in memory | OV18, OV26 |
| n13 | unloading a kept copy leaves another database current | OV11, OV18, OV26 |
| n14 | the dialog does not note what it chose | OV18, OV19, OV20, OV27 |
| n15 | the viewer's keys do not read a file picked by path | OP6, OV19 |
| n16 | the viewer's keys read the session's analysis, not the selected row's | OP6, OV20, OV27 |
| n17 | a new run does not forget what the dialog chose | OP6, OV20, OV27 |
| n18 | the dialog names Alt-Shift-P for a result of another analysis than the waveforms | OP6, OV20 |
| n18b | the dialog names the plot button for a file picked by path | OP6, OV19 |
| n19 | the dialog says the waveforms stayed when every one of them shows the selected result | OV11, OV18 |
| n20 | the small window swallows Ctrl-R | OV25 |
| n21 | the small window swallows Alt-Shift-P | OV25 |
| n24 | the window blames ASE-L's option whoever put the data there | OV25, OV28, OV29 |
| n25 | the window calls a result chosen in the dialog the latest | OV11, OV18, OV25, OV27 |
| n26 | a finished run's plot is not recorded as the one that loaded | OV8, OV25 |
| n28 | a pasted copy keeps the version marks | OV21 |
| n29 | the cursor read-out names every version alike | OV23 |
| n30 | the Delete dialog names every version alike | OV23 |
| n31 | the Caps Lock form is bound whatever the key itself does | OV1 |
| n33 | a press that read the result and added nothing is not logged | OV23 |
| n34 | an undo point is taken in a tab the press did not change | OV23 |
| n35 | Reload's sentence counts the traces it takes out | OV7 |
| n36 | data of another day says no seconds | OP5 |
| n37 | a reload that read nothing does not put the trace highlights back | OV23 |
| n38 | the small window of the press before outlives the next press | OV25 |
| n40 | a file loaded beside the result is given the result's time | OV23 |
| n44 | the strips are not folded before the record a failed load is undone from | OV23 |
| n45 | the analysis a kept trace shows is not counted among the ones the window shows | OV20, OV27 |
| m3 | a kept copy the undo history is pinned to is unloaded | OV26 |
| m5 | Ctrl-R reads the analysis the session plots, whatever the waveforms show | OV27 |
| m6 | Ctrl-R second-guesses the analysis of the row the dialog chose | OV27 |
| m7 | a file typed into the viewer's Location bar leaves the pins on | OV26 |
| m8 | a file the engine refuses there leaves the pins off | OV26 |
| m9 | a saved copy of the run a trace is kept on counts as other data | OV28, OV17 |
| m11 | a finished run's keep leaves the versions of ASE-L's rows out | OV28 |
| m12 | the plot button reads a selected row as the analysis the session plots | OV27 |
| m13 | a Direct Plot does not say that it loaded | OV28 |
| m14 | the dialog's Loaded list has a row for the kept copy | OV26 |
| m15 | the Signal Browser is not told that a database was renamed or unloaded | OV26 |
| m17 | the small window names a saved result by its file | OV12, OV27 |
| m18 | nothing says that the analysis is the dialog's row's | OP6, OV27 |
| n22 | a key typed on the small window does not close it | OV8, OV25, OV29 |
| n23 | a modifier alone closes the small window | OV25, OV29 |
| n27 | a reload is not recorded as the one that loaded | OV25 |
| m1 | Tk's own Tab binding runs on the small window after it is gone | OV25, OV26, OV27, OV28, OV29, OV17, OV15 |
| m2 | a file state that is kept again gets a new name: `u` finds its data gone | OV29 |
| p1 | Ctrl-R does not read the result as the analysis ASE-L names when the file holds none of the analysis shown | OV29 |
| p2 | the second read of Ctrl-R asks for the analysis shown again | OV29 |
| p3 | the view on screen is matched with ASE-L's kept traces as they are pinned | OV29 |
| p4 | the stored views are matched with ASE-L's kept traces as they are pinned | OV29 |
| p5 | a kept row named as before the pin is not marked: its strip can count as the same strip | OP7, OV29 |
| p6 | a kept trace made by hand is named as before the pin too | OP7 |
| p7 | ASE-L's trace that is not kept is marked too | OP7 |
| p8 | the range of strip records is ignored | OP7 |
| p9 | Results > Select keeps a file state under a new name every time | OV29 |
| p10 | the overlay and a finished run keep the data in view under a new name every time | OV29 |
| p11 | a kept name that is still loaded is given again | OV18 |
| p12 | the second read of Ctrl-R is not recorded as the one that loaded | OV29 |
| p13 | the Super and Hyper keys are no modifiers | OP7, OV29 |
| p14 | AltGr and the group keys are no modifiers | OP7, OV29 |
| p15 | the lock keys are no modifiers | OP7 |
| p16 | Mode_switch and the compose key are no modifiers | OP7 |

## The fifth choice, ruled (2026-11-26)

The question and the user's answer are quoted in the fifth of "The builder's choices"
below: a Direct Plot after another run leaves the waveforms already in the viewer on the
run they show. Built the same day in another clone of this tree, on `b308680e8` as that
clone carries it, and brought here afterwards ("Brought into this tree").

### What was built

- **`ase::ui::dp_finish`** asks `wviewer::plot_keep` before it reads the session's result
  (`ase::last_rawfile`, which follows the result in view). When the data the viewer's
  context has current is not that result as it stands on disk, every trace that has data
  there is kept on what it shows, in every tab, ASE-L's own rows and the versions of a
  waveform included (`wviewer::hold_manual` with `every` 1, the keep Alt-Shift-P makes;
  their legend names end in the time of their data, `wviewer::held_cue`). The result is
  read (`wviewer::attach_raw`, whose own keep of the versions then stands aside) and only
  the nets picked are drawn from it. A read that finds nothing takes the keep back
  (`wviewer::hold_settle`): the waveforms are as they were.
- **Nothing is kept** (`wviewer::plot_keep_wanted`, a pure proc fenced on both arms) when
  the data in view is the result as it stands (`wviewer::shows_result`, also after a
  select of the last run, which drops the window's record of its last read), when nothing
  is loaded, or when the read brings another analysis than the data in view is of (choice
  17). A viewer with no trace that has data, and a Direct Plot with no run yet, keep
  nothing either. Each of those behaves exactly as before the ruling: no pin, no cue.
- **One undo step** for a plot that kept, taken after the keep and before the nets land
  (choice 18): `u` takes the picked nets out and leaves the waveforms on what they show.
- **Then**: Alt-Shift-P draws the new result beside each kept waveform and beside none of
  the nets just picked; Ctrl-R and ASE-L's plot button take the pins off and bring every
  waveform to the result in view, one trace of each; after a Direct Plot or a difference
  the small window of Alt-Shift-P blames no option, for the load is recorded as made by hand
  (`wviewer::data_from`; row X8, `OV28`).
- **`ase::ui::pd_finish`** (the difference of two nets, Alt-Shift-D) reads the same result
  through the same load and lands where a Direct Plot lands, and keeps the waveforms the
  same way (choice 16).
- The zoom rules of issue 1733 and the Replace rule of issue 1765 are untouched: a strip
  whose traces are kept shows the data it showed, and keeps a zoom on it (`OV30`).

### Every door that loads a result into the viewer, and what it does now

| door | code | now |
|---|---|---|
| Direct Plot: Results > Direct Plot, Ctrl-4 in the Cadence profile; ESC ends it | `ase::ui::dp_finish` | **changed**: the waveforms already in the viewer stay on what they show; only the nets picked come from the new result; one undo step when it kept |
| Plot Difference from the schematic: Alt-Shift-D in the Cadence profile | `ase::ui::pd_finish` | **changed** (choice 16): the same |
| ASE-L's plot button `~` | `ase::ui::plot_outputs`, `ase::ui::auto_plot` (not a run) | unchanged: every pin off (`wviewer::hold_release`), every waveform on the result in view, one trace of each |
| A finished run's plot (Results > Auto Plot Outputs After Simulation) | `ase::ui::auto_plot` (a run) | unchanged: under Replace the plots made by hand stay on the run they show (issue 1765); under Append, New SubWin and New Win the versions and every kept waveform stay, and a waveform with one version that follows the result moves (`wviewer::attach_raw`'s own keep) |
| Ctrl-R, File > Reload | `wviewer::reload` | unchanged: every pin off, every waveform on the result |
| Alt-Shift-P, File > Overlay Latest | `wviewer::overlay_latest` | unchanged |
| Results > Select | `ase::ui::rsel_commit` | unchanged: plots nothing, pins every trace to what it shows |
| The viewer's Location bar | `wviewer::rawbar_load` | unchanged (choice 14): the pins off, the file loaded into every waveform |
| The Calculator's Plot | `calc::plot_in_token` | unchanged: reads no file into the viewer, plots on the data the viewer has |
| The schematic's Waves menu | `src/xschem.tcl` | unchanged: loads in the context it is used in, and takes no note ("Known, and left") |
| A saved state restored | `wviewer::restore` | unchanged |
| The scripting door | `wviewer::display_raw` | unchanged |

### Rows

- `test_wave_overlay_latest_1780`: `OP8` (both arms), `OV30` and `OV31` are new. `OV22`'s
  first two checks changed to the ruling (v(a), a waveform with one version on run 2,
  stays there when a Direct Plot reads run 3, and Alt-Shift-P then gives it a version;
  they asserted it moved to run 3), its last check likewise, and a new check before the
  failing read keeps the attach door's own rule fenced (a waveform with one version
  follows `wviewer::attach_raw`, the versions stay). `OV28`'s X8 row changed: the Direct
  Plot now leaves ASE-L's row on run 2, so Alt-Shift-P draws run 3 beside it, and the
  window that says nothing is newer is reached by a second press; it still blames no
  option.
- Rows elsewhere that the ruling made wrong, each repaired so it measures what it was
  written for:
  - `test_ase_plot_outputs` `PV2` (seven checks failed): issue 1733's rules for new data
    were driven by an empty Direct Plot after each rewrite of the results file, which now
    keeps every trace on the data it shows; the rewritten file is read by
    `wviewer::attach_raw` itself, the load of a finished run's plot under Append (the
    control check's expected answer of that call is 1, where `dp_finish` answered
    nothing). `PV4`'s Direct Plots hold for the right reason (a hand load notes the file,
    so nothing is kept; a raw read straight into the context leaves the traces on that
    data).
  - `test_ase_plot_difference_1727` (seven checks failed): `GS3` now asserts that the
    differences plotted before a run stay on the first run, kept, and the new one reads the
    second (choice 16); `GJ1` is two checks, the Direct Plot leaving both differences on
    the first run and a real Ctrl-R then evaluating them again on the second (issue
    1734's re-evaluation, reached by the door that still moves every trace); `GJ3` and
    `GG8` reach their load by a real Ctrl-R (`vreload`), and `GJ4`, `GJ5`, `GG9` were red
    only behind those and pass unchanged (`GJ5`'s name now says why the empty difference
    follows the read: a trace with nothing to show is kept on no run).
  - `test_ase_cosim` `WV9` (not registered): the pin that each call site hands the
    session's VCDs to `wviewer::attach_raw` read `dp_finish`'s call with the reader
    inline; `dp_finish` reads them once into `vcds` now, as `ase::ui::auto_plot` does,
    and the pin reads each proc's own text.

### Breaks

Each is one change to the code as the ruling was first built, made in a scratch copy of the tree and
checked to have applied exactly once, run against `test_wave_overlay_latest_1780` on the
display arm with an action log open (as the regression's display arm runs it) and on the
arm without a display, then undone (2026-11-26). **18 breaks, 18 turn at least one counted
row red on the display arm; the four on the pure decision turn `OP8` red on the arm
without a display too.** The rows named are the ones that turned red.

| | what was broken | rows that turn red |
|---|---|---|
| s1 | `dp_finish` keeps nothing before it reads | OV22, OV28, OV30, OV31 |
| s2 | `dp_finish` never settles the keep | OV22, OV30 |
| s3 | `dp_finish` counts a keep that a failed read took back as kept (an undo step for nothing) | OV30 |
| s4 | `dp_finish` takes no undo point | OV30, OV31 |
| s5 | `dp_finish` takes its undo point before the keep, not after | OV30, OV31 |
| s6 | `plot_keep_wanted` ignores that the data in view is the result | OP8 (both arms), OV30 |
| s7 | `plot_keep_wanted` keeps before another analysis too | OP8 (both arms), OV30 |
| s8 | `plot_keep_wanted` keeps with nothing loaded | OP8 (both arms) |
| s9 | `plot_keep` keeps the traces made by hand only (ASE-L's own rows follow) | OV28, OV30, OV31 |
| s10 | `plot_keep` answers that nothing was kept | OV22, OV30, OV31 |
| s11 | `plot_keep` never asks whether the data in view is the result | OV30 (the select of the last run) |
| s12 | `pd_finish` keeps nothing before it reads | OV30 |
| s13 | `pd_finish` takes no undo point | OV30 |
| s14 | `pd_finish` never settles the keep after a read | OV30 |
| s15 | `plot_keep_wanted` counts an analysis one side does not name as another | OP8 (both arms) |
| s16 | `dp_finish` does not say that it loaded (the old break m13) | OV28 |
| s17 | `wviewer::attach_raw` keeps no version at a load by another door (the old break n7) | OV22 |
| s18 | the keep of the versions alone pins every trace (the old break t70) | OV22 |

`s8` reddens `OP8` alone: with nothing loaded `wviewer::hold_manual` finds no trace with
data to keep either, so the act cannot show it. `s11` is caught by the select of the last
run alone: right after a read the window's record of that read answers "the same data" in
`wviewer::hold_manual` too, and only a select, which drops that record, leaves
`wviewer::shows_result` the one that knows (the row was added for that). The two rows of
`test_ase_plot_difference_1727` the ruling rewrote catch their breaks too, on the display
arm with an action log: `s1` reddens `GJ1`, `s12` reddens `GS3`.

### Runs

The builder ran every suite that reads the changed procs in the other clone, before and
after the change, with the same verdicts on both sides. Those lists name that clone's
commits and are not carried; what was run in this tree is under "Brought into this tree".

The 18 breaks above are the ones that were built; they are not every line of the change.
The review of the fifth choice found lines that no row can tell from their absence
("Known, and left").

## The review of the fifth choice (2026-11-26)

A review of the ruling's change, made in the clone that built it, reproduced nine
findings. Each was read again in the code; the real ones are fixed, each with a counted row
that is red on the code before the fix (the suite of the fix run against the procs as the
ruling was first built: the signature check of `OP8`, every check of `OP9` and the checks of
`OV32` that drive the fixes red on
the display arm with an action log, and `OP8`'s signature check and the checks of `OP9`
red on the arm without a display too). The ruling itself is unchanged: *"Stay on run 1 -- Direct Plot adds only the
net you clicked. OUT and IN keep showing run 1, with names like OUT@14:02:11. Alt-Shift-P
can then overlay run 2 on them, and Ctrl-R moves everything to run 2."*

| | the finding | verdict, read in the code | what was done | rows |
|---|---|---|---|---|
| R1 | A Direct Plot after another run into a window zoomed in X brought the new net's strip up at the full sweep, while the kept strips stayed zoomed: the user's report of 2026-11-16 (*"the zoom level when the Ctrl-4 sends a plot does not match the prevailing zoom level"*) was back | real: `wviewer::view_align` gives a fresh strip a neighbour's X window only when `wviewer::x_same` holds, and that compares the database each trace names; the kept traces name `<raw>@held1`, the new one the current database | `wviewer::view_keep` reads a trace kept on an earlier run of the data now current (its kept name is that database's path and analysis) as a trace of that data before it asks `view_align` (`wviewer::x_kept_resolve`, pure); the data is read only when a trace is kept. A trace kept on another file or analysis gives nothing (choice 21) | `OV32` (a), `OP9` |
| R2 | A re-run whose results file has the same whole-second time and size as the one in view kept nothing: the waveforms followed the new run | real: `wviewer::shows_result` and `wviewer::attach_is_same` know a file state by `{mtime size}`, and a re-run of one bench can write a file of the same size | `ase::ui::run_finished` records when a run finished well; `wviewer::attach_raw` records when it read (`wviewer::read_ms`); `ase::ui::run_after_read` compares the two, and a Direct Plot and a difference pass the answer to `wviewer::plot_keep` (`newer`), which then forgets what the window noted of the data in view (`wviewer::result_rewritten`) before it asks; `ase::ui::pd_shown` yields to it. A load by hand is not timed, so after one the file state alone decides (choice 19) | `OV32` (b) |
| R3 | The keep refitted the Y of strips whose data did not change: a kept strip's Y jumped at the Direct Plot, and `u` did not put it back | real: the keep renames the current database before the read, so the read is new data and `wviewer::view_new_data` fitted every axis nobody moved, on the kept strips too | a keep made by `wviewer::plot_keep` leaves a mark that the load after it reads and drops (`wviewer::attach_raw`); that load marks each strip whose every trace is kept (`wviewer::view_mark_held`, pure), and `wviewer::view_new_data` hands a marked strip back as it is: a load never reads a kept database again, so it keeps its whole view, as a strip on the same data does. Only that load: the first draft carried every all-kept strip at every load, which changed issue 1765's finished run under Replace too (rows `RK13` of `test_ase_replace_keeps_1765` and `RL12` of `test_wave_reload_1766` turned red), so it was narrowed to the ruling's two doors (Open 7) | `OV32` (a), `OP9` |
| R4 | `u` past the keep brought the kept waveforms back as traces that follow the result, so they drew the new run, and after a later load `U` could not bring the earlier run back | real: the undo steps older than the keep held plain traces | `wviewer::plot_keep` pins the undo history of every tab as the model after a keep (`wviewer::hist_pin`, over the names `wviewer::hold_manual` pinned to; `wviewer::hist_pin_stack`, pure): an older step comes back on the data it drew just before the Direct Plot (choice 20). For the Direct Plot and the difference only (Open 5). A step pinned at an earlier keep to a copy since dropped was passed over: repaired when the change was brought into this tree (B1) | `OV32` (c), `OP9` |
| R5 | Each Direct Plot after a run keeps one more copy of a result in memory, released only by Ctrl-R or `~` (a file typed into the Location bar takes the pins off and leaves the copies loaded until one of those) | real, and what the ruling asks: each Direct Plot pins the nets picked at the run before it | recorded ("Known, and left") | none |
| R6 | The legend cue of a trace kept on a file loaded by hand names only a time, which can read the same as the session's own run | real (the area of choice 9) | the user's question (Open 4); not changed, for the cue is every door's | none |
| R7 | When the engine picks the analysis (the session enables none the viewer plots), a Direct Plot kept transient waveforms beside a net drawn from AC, and `OP8`'s third check fenced that | real: `wviewer::plot_keep_wanted` was asked about `{}` | `wviewer::plot_keep` asks about the analysis the read brings: the one it names, else the first in the file, which the engine reads (`wviewer::plot_read_type` over `calc::raw_analyses`); choice 17 holds then too. `OP8`'s third check now says what `{}` means: a read whose analysis cannot be told before it, which `wviewer::hold_settle` settles | `OV32` (d), `OP9` |
| R8 | Six lines of the change can be broken without reddening a counted row, one of them declared | real | the code says so beside each, and the sentence in "Known, and left" names them all | none |
| R9 | `WV9`, the only fence on `dp_finish` reading the session's VCDs once, sits in `test_ase_cosim`, which no list registers | real, and older than this change | not changed: the suite was unregistered before this issue, here as in the clone that found it | none |

### What a door does now

The doors of "Every door that loads a result into the viewer" are as that table says, but
for the two the ruling is about: a Direct Plot and a difference also keep the waveforms
after a run that finished since the viewer read, whatever the file's time and size, ask
about the analysis the read brings when the session names none, pin the undo history with
the model, and a strip of a net picked then joins the X window the kept strips show. Two
records were added in code that other doors share, and nothing but those two reads them:
`ase::ui::run_finished` notes when a run finished well (the finished run's own plot is as it
was), and `wviewer::attach_raw` notes when it read (`wviewer::attach_forget` drops it with
the rest of the window's record of its last read). `wviewer::view_keep` and
`wviewer::view_new_data` are every rebuild's: the first changes only when a trace is kept,
the second only for a strip the load after a Direct Plot's or a difference's keep marked
(a finished run's plot, the keep of the versions alone under Append, and every other load
leave no mark, and their strips are judged as before).

### Rows

`test_wave_overlay_latest_1780`: `OP9` (both arms) and `OV32` are new; `OP8`'s signature
check names `plot_keep`'s new `newer` and its default, and its third check is renamed (R7).
`OV32` is placed before `OV31`, which stays last. Its bands:
- (a) both strips zoomed in X by one zoom (the X link), run 2, a Direct Plot of VB: VB's
  strip at the kept strips' window; the kept strips' X and Y exactly as before; a real `u`
  leaves them so; then run 3 and a load by another door (`wviewer::attach_raw`, as a
  finished run's plot under Append loads): OUT stays on run 1 and its Y is fitted over the
  zoomed X as before the review (the mark the keep left was that Direct Plot's load's
  alone);
- (b) run 2 written with run 1's time and size (the fixture asserts one file state): with no
  finished run on record the file state alone decides (the control); run 3 likewise and a
  finished run (`ase::ui::run_finished` with exit 0): the Direct Plot keeps OUT and IN on run
  2, and a real Alt-Shift-P then adds run 3 beside them; after Ctrl-R, run 4 likewise: the
  difference of two nets keeps the three waveforms and is read from run 4;
- (c) an undo step taken by a new strip, run 2, a Direct Plot: two real `u` leave OUT and IN
  on run 1, kept, with the cue; a load (`wviewer::attach_raw`, as a finished run's plot
  under Append loads), two real `U`: VB back on run 2, OUT and IN still on run 1;
- (d) a session that enables no analysis, a results file of AC alone, a transient in view:
  the Direct Plot keeps nothing and the waveforms follow the read.

A row elsewhere that the fix made wrong, repaired so it measures what it was written for:
`test_ase_plot_outputs` `PV4`'s last check (issue 1733's rule for new data after a raw
read straight into the viewer's context) drove a Direct Plot, which since the ruling keeps
v(a) on the data it shows, and since R3 keeps that strip's whole view: its Y is no longer
fitted again. The load is now made by `wviewer::attach_raw` itself (the load of a finished
run's plot under Append), where the traces follow the read and the rule is what it was.

### Breaks

Each is one change to the fixed code, applied by a script that refuses a change that does
not apply exactly once, run against `test_wave_overlay_latest_1780` without a display and on
the private display with an action log, and undone by copying the file back (both files
compared byte for byte with their copies at the end), 2026-11-26, on the code that was
committed (after R3 was narrowed to the ruling's doors). **20 breaks, 20 turn at least one
counted row red on the display arm; the five on pure procs turn `OP9` red on the arm
without a display too.** `S20` turned nothing red until the last check of `OV32` (a) was
added; that check also rejects the first draft of R3 (every all-kept strip carried at every
load), whose effect on a later load is S20's. The whole suite of the fix, run against the
procs as the ruling was first built, on the display arm with an action log, is red on 21
checks: the signature check of `OP8`, every check of `OP9`, and eleven of `OV32`, which are
all but its four checks for a background error, the check of the later load in (a), which
guards the mark and holds on code that has none, and its fixtures other than the second of
(b), which asks `ase::ui::run_after_read` (10 of the 21 are red on the arm without a
display: `OP9`'s and the signature check of `OP8`). Measured again in this tree.

| | what was broken | rows that turn red |
|---|---|---|
| S1 | `view_keep` does not resolve kept traces | OV32 (a) |
| S2 | `view_new_data` judges a marked strip as new data | OP9 (both arms), OV32 (a) |
| S3 | `plot_keep` asks about the analysis the plot names, not the one the read brings | OV32 (d) |
| S4 | `plot_keep` does not pin the undo history | OV32 (c) |
| S5 | `plot_keep` does not forget the file state after a finished run | OV32 (b) |
| S6 | `dp_finish` does not ask whether a run finished since the read | OV32 (b) |
| S7 | `pd_finish` does not ask it | OV32 (b, the difference) |
| S8 | `run_finished` records no finish | OV32 (b) |
| S9 | `hold_manual` leaves no record of its pins | OV32 (c) |
| S10 | `attach_raw` records no read | OV32 (b) |
| S11 | `run_after_read` reads the clock with `string is integer`, which a clock in milliseconds overflows (the first draft did) | OV32 (b) |
| S12 | `result_rewritten` leaves the record of the last read as it was | OV32 (b) |
| S13 | `result_rewritten` leaves the noted file state | OV32 (b) |
| S14 | `plot_read_type` answers none when the read names none | OP9 (both arms), OV32 (d) |
| S15 | `x_kept_resolve` leaves kept traces as they are | OP9 (both arms), OV32 (a) |
| S16 | `hist_pin_stack` pins nothing | OP9 (both arms), OV32 (c) |
| S17 | `attach_raw` does not mark the strips the keep made | OV32 (a) |
| S18 | `plot_keep` leaves no mark | OV32 (a) |
| S19 | `view_mark_held` marks nothing | OP9 (both arms), OV32 (a) |
| S20 | `attach_raw` does not drop the mark, so it reaches every later load | OV32 (a, the later load) |

### Runs

The suites the builder of the fifth choice ran and seven more that read code the fix
changed were run in the other clone before and after the fix, with the same verdicts on
both sides. A first pass of the fix (R3 as first drafted) turned three rows red on the
display arm that were green before it: `RK13` of `test_ase_replace_keeps_1765`, `RL12` of
`test_wave_reload_1766` and the last check of `PV4` of `test_ase_plot_outputs`. The first
two led to R3's narrowing (Open 7), the third to `PV4`'s repair ("Rows" above). What was
run in this tree is under "Brought into this tree".

## Brought into this tree (2026-11-26)

The ruling was given, built and reviewed in another clone of this tree, on top of this
tree's commit `b308680e8` as that clone carries it. The two sections above are that work's
own record: what was built, the review's nine findings and what was done about each, and
the two tables of breaks as they were measured there. It was brought here as one change on
`b308680e8`:

- **Taken**: the change to `src/ase_window.tcl` and `src/wave_viewer.tcl`, the rows of
  `test_wave_overlay_latest_1780` and of the three suites the ruling moved, and the texts
  (the two specs, FAQ Q112, the viewer's guide), merged three ways onto this tree's files.
  Two places did not merge by themselves: this file's stamp, and the end of
  `wviewer::view_keep`, where the two trees' calls differ; this tree's call is kept, with
  the one argument the change needs.
- **Left out**: that clone's own records: rows of its tables that do not apply here, and
  its lists of runs, which name its commits.
- **Added here**: a tip-of-the-day question on the ruling (`direct-plot-keeps-waveforms`
  in `src/startup_quiz_bank.tcl`), and the repairs below.

### The review made here

Before the gate the change was read again in this tree by four reviewers, each from one
side (what it publishes, the code against this tree's own procs, the gestures driven on a
private display, every sentence it adds), and each finding was handed to a second reader
who tried to refute it. 27 findings; 24 were upheld, 21 of them distinct. The three not
upheld: two sentences of this section that say what was left out (they name nothing; their
wording was made shorter all the same), and a wish for a sentence in the CIW when a plot
keeps the waveforms (the ruling asks for the names only; not built).

The repairs were then read once more, by one reviewer and a second reader who tried to
refute each finding: seven findings, all upheld (B10 to B14).

| | the finding | what was done | rows |
|---|---|---|---|
| B1 | Run, Direct Plot, Ctrl-R, run, Direct Plot, `u`, `u`: the second `u` brought OUT and IN back on the newest run with no cue. The step the first Direct Plot took named the copy Ctrl-R dropped, and the second keep passed it over (`wviewer::hist_pin` pinned only traces that name no database). The same after a read that reads nothing with a finished run on record | `wviewer::hist_pin` first makes plain every trace of the history that names a kept copy not loaded any more (`wviewer::held_plain`, the rule `wviewer::state_apply` applies when a step comes back) and then pins it with the rest (`wviewer::hist_pin_stack`'s `loaded`): the step comes back on the data in view just before the keep | `OP9`, `OV33` (a) |
| B2 | In a results directory with a space in its name (a path the node grammar cannot carry) the net picked came up at the full sweep beside strips zoomed in X: `wviewer::x_kept_resolve` compared the kept name, which spells such a path with `_`, with the path as it is | the path is compared as `wviewer::held_name` spells it | `OP9`, `OV33` (b) |
| B3 | A closed viewer left the time of its last read and the names its last keep pinned to, and a closed session the time its last run finished. No wrong keep came of it (a viewer opened again has no data) | `wviewer::forget` and `ase::ui::close` drop them | `OV33` (d) |
| B4 | A Direct Plot that finds every trace on screen kept already keeps nothing, pins no history and takes no undo point; a step that holds a trace following the result then comes back on the result read since | recorded (Open 5): the names stay truthful, and the hole is the one Open 5 asks about for the other doors | none |
| B5 | A Direct Plot from a run that ends before the window the kept strips show draws an empty strip | recorded ("Known, and left"). A repair was tried, the window kept only where the picked net's own data reaches it, and taken out again: the strips of a subwindow share their X and the engine's fit is the union over them, so the strip cannot be fitted alone | none |
| B6 | After `u` and `U` the Y of every strip counts as moved, so Alt-Shift-P and Ctrl-R no longer fit it. Older than this issue | recorded ("Known, and left") | none |
| B7 | Sentences that were untrue or stale: the guide's sentence on what `u` brings back after a Direct Plot, and its two sentences that gave the legend time without saying the run plotted nothing; FAQ Q112 and three more texts on what a finished run under Append moves; Open 3 (the picked nets do not stay after `u`); the Location bar among the doors that release the kept copies; what the small window says after a Direct Plot; which checks are red on the code before the review's fix; choice 19's row; three lists and comments the ruling left behind; "changes nothing" for an undo step that takes out an empty strip | each corrected; choice 19 has a row now (`OV33` (c)); the comment the review of the fifth choice said was beside every line no row can tell was missing beside one, and is there now | `OV33` (c) |
| B8 | Since the pin of the undo history no row can tell whether `ase::ui::dp_finish` takes its undo point before or after the keep, and the comment beside it said what such a point "would" do | the comment and choice 18 say what the code does; "Known, and left" names the line | none |
| B9 | The proof of the new tip-of-the-day question had no clause for two things its explanation says | two clauses added (the undo point, the legend cue) | `test_startup_quiz` |
| B10 | (the second reading, of the repairs) A step's expression trace was pinned by its vector's name alone. The viewer names computed vectors itself, and a name a deleted trace left free is taken by the next expression: a difference deleted, Ctrl-R, another difference, a run, a Direct Plot, `u`, `u` brought the first difference back drawing the second one's numbers under its own name and a run's time. B1's repair added a route to it; the name-alone pin was in the change as it came | `wviewer::hist_pin_stack` leaves such a trace as it is when the window's record says its vector holds another postfix (`wviewer::hist_pin_own`, pure, over `wviewer::expr_note`'s record); it is evaluated when it comes back, on the data in view | `OP9`, `OV33` (e) |
| B11 | No row told a pin to a copy that is still loaded from one made plain and pinned again: with every pin made plain the whole suite stayed green, and `u` `u` showed run 2 where run 1 was kept | rows added: a third trace in `OP9`'s check, on a copy that is loaded and is not the keep's own, and the act with no Ctrl-R between the two Direct Plots | `OP9`, `OV33` (a) |
| B12 | Two results files whose paths differ only in characters the node grammar cannot carry spell the same in a kept name, so a strip kept on the one gives its X window to a net picked from the other; B2's repair added one direction of it | recorded (choice 21, the spec): the X window of a fresh strip alone, and it needs such a pair of directories with a file of one name in each | none |
| B13 | A step pinned again at a keep (B1) no longer follows a saved result that is kept again later under its old name: it comes back plain on the result in view, where it came back on the saved result before B1 | recorded (choice 20): a dozen gestures deep, the names stay truthful, and B1's own case is the nearer one | none |
| B14 | A run that ended after its session was closed put the session's run time back (B3 dropped it at the close); the guide's corrected sentence on what `u` brings back held only while the kept data still holds the trace; the line of `wviewer::forget` that dropped the mark a plot leaves could not be reached (the load on the next line of the plot reads and drops it) | `ase::ui::run_finished` records a finish only for a session that exists; the guide says the condition; the line is taken out | `OV33` (d) |

### What was run here

On the code of this commit, in a clone at a short path (`~/ob35`), 2026-11-26:

- `test_wave_overlay_latest_1780` passes with 77 checks without a display and 356 with
  one. Run against the code as it was brought over, the rows of the first repairs are red
  (3 checks without a display, 6 with one); run against the code after those repairs, the
  rows of the second reading are (2 and 4).
- Breaks, each one edit that applies exactly once, the suite on both arms, the file put
  back and compared with the clone's: the 38 of the two tables above, the five older ones
  whose only rows the ruling rewrote (`t70`, `n7`, `n8`, `m11`, `m13`), and the 13 below on
  the repairs made here. 56 of 56 turn a counted row red on the display arm, 14 of them
  without a display too. `s5` is red on one check of `OV30` alone, for the reason "Known,
  and left" gives; a variant of it that changes the order and nothing else turns nothing
  red on either arm, which is how the order was found to be beyond the rows. Two more that
  turn nothing red are declared under "Not checked" (the redo stack, a tab not shown).

  | | what was broken | rows that turn red |
  |---|---|---|
  | b1 | `hist_pin_stack` leaves a step pinned to a copy that is gone as it is | OP9 (both arms), OV33 |
  | b2 | `hist_pin` never learns which kept copies are loaded | OV33 |
  | b3 | `x_kept_resolve` compares the kept name with the path as it is | OP9 (both arms), OV33 |
  | b4 | `forget` leaves the time of the last read | OV33 |
  | b5 | `forget` leaves the names the last keep pinned to | OV33 |
  | b6 | `ase::ui::close` leaves the time the last run finished | OV33 |
  | b7 | `attach_forget` keeps the time of the read, so a load by hand stays timed | OV33 |
  | b8 | `hist_pin` asks for the vectors before the pins to copies that are gone are off | OV33 |
  | b10 | `hist_pin_stack` makes every pin of a step plain, the copy loaded or not, and pins it again | OP9 (both arms), OV33 |
  | c1 | `hist_pin_stack` pins an expression trace by its vector's name alone | OP9 (both arms), OV33 |
  | c2 | `hist_pin` hands on no record of what the computed vectors hold | OV33 |
  | c3 | `run_finished` records a finish for a session that was closed | OV33 |
  | c4 | `hist_pin_own` leaves every expression trace on record unpinned, its own postfix or not | OP9 (both arms) |

- The suites the change touches and their neighbours, on both arms, on the code as it was
  brought over (before the repairs): `test_wave_overlay_latest_1780`,
  `test_ase_plot_outputs`, `test_ase_plot_difference_1727`, `test_ase_cosim`,
  `test_wave_reload_1766`, `test_ase_replace_keeps_1765`, `test_results_dialog`,
  `test_wave_viewer`, `test_wave_grid`, `test_wave_subwindows`, `test_wave_sigbrowser`,
  `test_wave_expr_reattach_1734`, `test_ase_plot`, `test_ase_window`, `test_wave_modes`,
  `test_wave_crossdb_trace`, `test_wave_clear_all`, `test_ase_core`,
  `test_ase_saved_results_1705`: every verdict a pass. After the repairs the full
  regression ran them again, but for `test_ase_cosim`, which no list registers; it passes
  alone on both arms.
- The full regression (`T1_DISPLAY=private`), alone in its tree, on this commit as it stood before
  this section was filled in (this file alone differs): `cases=258 blocks=257
  counted_failures=0 skips=116`, and no line of its output names another run live in the
  tree. The same figures after the first repairs, before the second reading.
  The skipped rows are those of the run at `b308680e8` but for this suite's own line, which
  names `OV33` now.
- The two scanners the other clone uses for what goes public (names of what is its own,
  and every word new to this tree), on this commit, with that clone's own series as the
  control: no hit, and the new words are this change's identifiers.

Not run here: anything on a real screen and keyboard, and a real simulator run between two
presses (the fixtures write the results files and call the run's callback).

## The builder's choices (not ruled by the user, except the fifth)

1. **Which trace takes the shade, and the shades.** The trace that is there keeps its
   colour and the new one takes the shade, as the request says. The shades go 40 % towards
   white, 35 % towards black, 65 % towards white, 60 % towards black, then again. So with
   three versions the newest is the darker one. `wviewer_overlay_shades` changes the list.
2. **A waveform that already has a trace on the result gets none.** Going back and forth
   between two results adds nothing twice.
3. **The pop-up is a small window that is not modal** (the tree has no modal message
   boxes: a grab stops every test that presses a key), it closes on any key, and it names
   the Auto Plot option only when a finished run's plot is why the waveforms are current.
4. **Ctrl-R and the plot button take the later versions out**, and a saved state holds
   one trace of each waveform: the earlier results live in memory only.
5. **RULED by the user, 2026-11-26: a Direct Plot leaves every waveform where it is.**
   The builder's choice was: the versions stay when another door loads and a waveform with
   one version follows; a Direct Plot made after another run moved the waveforms with a
   single trace to the new result. Asked with AskUserQuestion:
   > Direct Plot (Ctrl-4) after a second run: should the waveforms already in the viewer
   > switch to the new run? Example: the viewer shows OUT and IN from run 1 (Auto Plot
   > off). You run again, then Direct Plot the net VB. Today OUT and IN silently switch to
   > run 2 along with VB, so the run-1 curves are gone and Alt-Shift-P then has nothing to
   > overlay. The other way, Direct Plot adds VB from run 2 and leaves OUT and IN on run 1,
   > with the run time in their names, the way Results > Select now behaves. Either way, a
   > waveform that already has overlay copies from Alt-Shift-P stays where it is.

   Answered **"Stay on run 1"**:
   > Direct Plot adds only the net you clicked. OUT and IN keep showing run 1, with names
   > like OUT@14:02:11. Alt-Shift-P can then overlay run 2 on them, and Ctrl-R moves
   > everything to run 2.

   Built the same day; what was built and run is "The fifth choice, ruled". A load made by a
   door that knows nothing of versions (a finished run under Append) still keeps the
   versions alone, and a waveform with one version follows it.
6. **Results > Select keeps ASE-L's own rows too**, not only the traces made by hand, and
   a trace that had no data stays empty.
7. **A file picked by path in the dialog** is read by Ctrl-R and Alt-Shift-P until the
   next run; the plot button plots the session's own result, as it always did.
8. **The analysis the waveforms show decides how the result's file is read.** An AC plot
   beside a session that plots its transient gets the new run's AC analysis.
9. **The legend cue**: a saved result's name, the day for data of another day; the cursor
   read-out and the Delete dialog carry it too, for the traces a finished run keeps (issue
   1765) as well.
10. **A File menu entry was added**, which the request did not ask for.
11. **Refused while a run of the session is live**, on Ctrl-R's terms.
12. **After a select, a finished run under Append, New SubWin or New Win** leaves the
    kept traces on the data they show.
13. **One analysis for the three gestures.** Ctrl-R, like the key, reads the analysis the
    waveforms show when they are all of another one than the session plots, unless the
    dialog chose the row; the plot button reads a saved result or the last run as the row
    the dialog chose. (Before, Ctrl-R and the plot button always read the analysis the
    session plots.)
14. **A file typed into the viewer's Location bar is loaded into every waveform**, the
    ones a finished run had kept on an earlier run included (issue 1765 left those where
    they were at such a load).
15. **A saved result is the same data as the run it was saved from**, told by the file's
    name, time and size: a trace kept on that run gets no second curve of it.

The choices made when the fifth was built (2026-11-26, not ruled):

16. **The difference of two nets picked on the schematic keeps the waveforms too.**
    `ase::ui::pd_finish` reads the session's result through the same load as a Direct Plot
    (`wviewer::attach_raw`, then `wviewer::data_from_read ... hand`) and lands where a
    Direct Plot lands (`ase::ui::dp_dest`, always `append`), so it asks `wviewer::plot_keep` as `ase::ui::dp_finish` does: after
    another run the waveforms already in the viewer stay on what they show and only the
    difference is drawn from the new result, one undo step. The ruling named Direct Plot
    only; the other way, the difference would move every waveform with a single trace to the
    new result, as a Direct Plot did before the ruling.
17. **Another analysis keeps nothing.** A Direct Plot or a difference that reads another
    analysis than the data in view is of (the session now runs AC, the waveforms show a
    transient) moves the waveforms to it as before the ruling (`wviewer::plot_keep_wanted`),
    for a transient kept beside an AC trace would put seconds and hertz on one X window:
    the rule of issue 1765's keep at a finished run, and of Alt-Shift-P, which refuses
    another analysis. The other way, they would stay on the transient, kept, beside nets of
    another analysis in the same window. Since the review (R7) this holds when the session
    names no analysis too: the analysis asked about is the one the read brings, the first in
    the file.
18. **The undo step is taken only by a plot that kept**, after the keep and before the nets
    land, so `u` takes the picked nets out and leaves the waveforms on what they show. A
    Direct Plot that keeps nothing takes no undo step, as before this issue (see Open 3). An
    undo point before the keep would bring back, at `u`, traces that name no database, and
    they would draw the new result. (So it was when the choice was made. Since choice 20
    pins the undo history such a point comes back kept all the same, and no row can tell
    the order: "Known, and left".)

The choices made when the review of the fifth was fixed (2026-11-26, not ruled):

19. **A finished run, not the file, says the result is new** (R2). A run of the session that
    finished well after the viewer last read makes the results file a new result for a
    Direct Plot and a difference, whatever its time and size say. A load made by hand (the
    Location bar, Results > Select) is not timed, so after one the file state alone decides,
    as before (row `OV33`, a load by the Location bar). Only the two plots sent from the schematic ask;
    the other doors are as the ruling left them (Open 6). The other way would be a count of
    results that every door compares, which changes what every door calls the same data.
20. **The undo history is pinned with the model** (R4). After a Direct Plot or a difference
    that kept, every undo and redo step of every tab names the same kept data as the model:
    an older step comes back on the data it would have drawn just before the plot, not on
    the result read since. A step whose kept data is gone by the time it comes back (Ctrl-R
    dropped it) comes back plain, as issue 1765's steps do (`wviewer::state_apply`, read in
    the code; no row drives it after this change). A step that an earlier keep pinned to a
    copy since dropped is made plain and pinned again at the next keep, to the data in view
    just before it (repaired when the change was brought into this tree, B1; rows `OP9`,
    `OV33`).
    An expression trace of such a step is pinned only when the vector of its name still
    holds its own postfix (B10); otherwise it comes back plain and is evaluated on the data
    in view. A step pinned again this way no longer follows a saved result or a file loaded
    by hand that is kept again later under its old name (`wviewer::held_name_new`): it comes
    back plain on the result in view, under a truthful name (B13). The other way, `u` past the keep
    showed the new run and a later load lost the earlier one for good.
21. **A fresh strip joins the window of a strip kept on an earlier run of the same data**
    (R1), the results file and analysis now current; a strip kept on another file (a file
    loaded by hand, a saved result) or another analysis gives it nothing, as before. A strip
    whose every trace a Direct Plot or a difference kept keeps its whole view at the load
    that follows (R3); a strip a finished run's plot kept does not (Open 7). The path of the
    results file is compared as its kept name spells it (a directory with a space in its
    name; repaired here, B2; rows `OP9`, `OV33`). The window is taken whether or not the new
    run's sweep reaches it ("Known, and left"). One exception to "another file gives it
    nothing": two results files whose paths differ only in characters the node grammar
    cannot carry (`my sims` and `my_sims`) spell the same in a kept name, and a strip kept on
    the one gives its window to a net picked from the other (B12).

## Open

1. The user's ruling on the choices above. The fifth is answered (ruled 2026-11-26, "Stay
   on run 1", and built: "The fifth choice, ruled"); the others are not, nor the three made
   when the fifth was built (16 to 18), nor the three made when its review was fixed (19
   to 21).
2. The user's own look, on their screen and keyboard: whether Alt-Shift-P reaches the
   viewer through their X server, and whether the shades read as "slightly different" on
   their colours (owed look `overlay_latest_1780`).
3. Whether every Direct Plot should be one undo step. One that keeps the waveforms is
   (choice 18); one that keeps nothing (the viewer shows the latest result, an empty viewer,
   no run yet, another analysis) is still none, as before this issue, so `u` after it takes
   back the step before it and the picked nets with it (the snapshot it puts back was taken
   before they were plotted), and `U` brings them back. Two Direct Plots after one run are
   one `u`.
4. The legend cue of a trace kept on a file loaded by hand (the viewer's Location bar)
   names only the time of its data, and that can read the same as the session's own run:
   the review kept `v(out)@17:05:17` from such a file beside a session whose run was
   written at 17:05:17. Should a kept file that is neither the session's results nor a
   result saved in ASE-L be named by its file (`v(out)@f12foo`) instead? It is the area of
   choice 9 and the cue of every door that keeps, so it was not changed (the review, R6).
5. `u` past the keep of Alt-Shift-P or of Results > Select: is the undo history to be pinned
   there too? A Direct Plot and a difference pin it since the review (choice 20); the other
   two doors that keep every trace were not changed, so an older step still comes back
   there as traces that follow the result in view (the review found the hole at the Direct
   Plot, R4; the mechanism is the same). The same hole is left at a Direct Plot that finds
   every trace on screen kept already (the net picked by the Direct Plot before it was
   taken back by `u` or deleted, then another run): it keeps nothing, so it pins no history
   and takes no undo point, and a step that holds a trace following the result comes back,
   at `u` or `U`, on the result read since, under a plain name (found when the change was
   brought into this tree, B4).
6. A finished run whose results file has the time and size of the run in view: should the
   other doors tell it from that run too? A Direct Plot and a difference do since the
   review (choice 19). Alt-Shift-P right after such a run calls the data in view the result,
   and a finished run's plot calls it the same data (`wviewer::attach_is_same`: under
   Replace issue 1765's keep of the hand plots then keeps nothing, and issue 1733's zoom
   rule reads it as the same data). Read in the code; no row.
7. A strip of hand plots that a finished run's plot under Replace keeps on the run before
   it (issue 1765), zoomed in X, has its Y, which nobody moved, fitted again over the zoomed
   X at that run, though its data did not change: rows `RK13` of
   `test_ase_replace_keeps_1765` and `RL12` of `test_wave_reload_1766` assert that Y as
   their fixture. A Direct Plot and a difference no longer do it to the strips they keep
   (the review, R3). Should a finished run's plot keep the view of the strips it keeps too?
   The first draft of the fix did it for every load and turned those two rows red; it was
   narrowed to the ruling's doors.

## Known, and left

- A waveform with one version follows a load made by a door that knows nothing of
  versions (a finished run under Append). A Direct Plot is no such door since the ruling
  of the fifth choice, and a waveform a Direct Plot or a select left on an earlier run is
  kept: it stays at such a load too.
- A Direct Plot that keeps the waveforms and whose every picked net then fails to plot
  leaves an undo step that changes no waveform: it takes out the empty strip the failed
  plot left (choice 18).
- A difference of two nets that keeps the waveforms and is then refused by the
  Calculator's translator, and a Direct Plot that keeps them with nothing picked (ESC at
  once), leave the waveforms kept and the new result loaded, with no undo step.
- After a select, a finished run under Append, New SubWin or New Win leaves the kept
  traces (choice 12).
- A database the engine loaded by a door that takes no note (the schematic's Waves menu
  in a viewer context) is read again by the key even when it is the result, and the
  versions then show the same data twice.
- Two results written within one second with the same size are one file state, and a
  re-run of one bench can write a file of the same size (the review measured one bench at
  four amplitudes: one size), and then the second is the limit. A Direct Plot and a
  difference tell such a run by its finish (choice 19); the other doors do not (Open 6).
- Each Direct Plot or difference that keeps holds one more copy of a result in memory, for
  the ruling keeps the waveforms on the run before it; Ctrl-R or `~` releases them all,
  and a file typed into the Location bar takes the pins off but leaves the copies loaded
  until one of those. Nothing says how many are held. The review measured
  it on 2026-11-26 with a large results file: the memory grew by about one copy per cycle
  of a run and a Direct Plot, and came back after Ctrl-R (R5).
- The lines no row can tell from their absence, each said so in the code beside it: the
  fold (`wviewer::capture_live_view_state`) before the undo point of `ase::ui::dp_finish`
  and of `ase::ui::pd_finish` (`wviewer::attach_raw` has just rebuilt), the guard of
  `wviewer::plot_keep` on a missing file (`wviewer::hold_manual` repeats it), the clause of
  `wviewer::plot_keep` that counts a rename with no pin as a keep (no fixture renames
  without pinning), `ase::ui::pd_finish`'s settle after a read that found nothing (its
  check of the file's analyses before the read leaves that almost unreachable), and its
  settle when `wviewer::attach_raw` refuses (below, "Not checked"). The review named these
  (R8); the tables of breaks name only the breaks that were built. One more since the pin
  of the undo history (R4): whether `ase::ui::dp_finish` takes its undo point before or
  after the keep. A point taken before it is pinned with the model and comes back kept all
  the same; break `s5` turns a row red only because the point it moves is then taken
  whether or not the plot keeps (measured when the change was brought into this tree).
- A Direct Plot from a run whose sweep does not reach the window the kept strips show (a
  shorter re-run, into a window zoomed past its end) draws the picked net's strip empty:
  the strip joins that window (choice 21), and the strips of a subwindow share their X, so
  the engine's fit is the union over them and one strip is not fitted alone. `f` fits them
  all. Before the ruling every trace followed the read and such a window was fitted again
  (found when the change was brought into this tree, B5).
- After a redo (`U`) the Y of every strip counts as moved, so Alt-Shift-P and Ctrl-R leave
  it and a new run can be drawn outside the window until `f`. Older than this issue (the
  redo folds the ranges on screen into the model, `wviewer::history_step`, with a Direct
  Plot or without); the ruling's own sequence reaches it, since a Direct Plot that kept
  is an undo step (B6).
- A tab that is not shown and loses its later versions (Ctrl-R) loses its trace
  highlights.
- `u` takes back the versions of the tab shown; the versions the same press added to
  another tab stay until Ctrl-R.
- A viewer with no data loaded at all has nothing to keep its traces on, so a select made
  then draws them.
- `test_wave_sigbrowser_keys` (not registered) is red on rows BK22, BK29 and BK31, at the
  commit before this change as well.
- A key the keymap gives no name closes the small window like any other key.

## Not checked

- The kept name of a file state kept again (`wviewer::held_name_new`) at its third
  caller, the keep of a database a trace names itself (a digital database attached with a
  run): no row.

- The user's own screen and keyboard. Every run here was on a hidden display under openbox.
- A real simulator run between two presses: the rows write the results file themselves.
- No row drives a rainbow graph, a digital (VCD) database, a visual that is not TrueColor,
  or a shade under the editor's selection dimming; the first review ran the first three and
  the last by hand and found nothing.
- The arm of `wviewer::select_keep_post` for a database that is already a kept one, the
  two returns of `wviewer::overlay_latest` for a refused context switch, a marker on a
  version that goes, and the small window without Tk: no row. (What a Plot Difference says
  about who loaded has a row since the fifth choice was built: `OV30`.)
- From the fifth choice's change: `ase::ui::pd_finish` taking its keep back when the
  viewer cannot be switched to the results (`wviewer::attach_raw` refused, as while a
  command holds the context), `wviewer::plot_keep`'s refused context switch, and a keep
  of a trace that names a digital (VCD) database at a Direct Plot: no row.
- From the review's fixes: `wviewer::hist_pin` on the undo steps of a tab that is not
  shown, and on a step whose trace names no database and whose vector the kept data lacks
  (the pure half, `wviewer::hist_pin_stack`, has `OP9`); `wviewer::result_rewritten`'s two
  refusals (the data in view is kept already, or read from another file); a strip that
  `wviewer::view_keep_subwin` rebuilds beside kept strips (ASE-L's plot under Replace,
  issue 1765), which was not changed: no row.
- From the repairs made when the change was brought into this tree: `wviewer::hist_pin`
  taking the pins to a copy that is gone off the redo stack and off the steps of a tab that
  is not shown, and the sequence of two keeps through the difference of two nets: no row.
  No real run was made in a directory with a space in its name (the fixture writes the
  file).
- The Windows build.
